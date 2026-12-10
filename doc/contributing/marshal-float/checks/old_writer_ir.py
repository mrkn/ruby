"""Replay the archived dtoa initialization, digit, bigint and low-word contracts."""
import argparse
from concurrent.futures import ThreadPoolExecutor
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess

from gay_primitives_ir import reference_ir
from ir_common import blocks, function
from old_writer import cache, comparisons, difference, digit, headers, initial, low_word, lshift, multiplier, product
from provenance import SOURCE


def check(actual, expected, label):
    if actual != expected:
        raise ValueError(f"{label}: expected {expected!r}, got {actual!r}")


def saved_inputs(receipt):
    history = SOURCE / 'reference/history'
    for name, digest in receipt['prior_reports'].items():
        check(hashlib.sha256((history / name).read_bytes()).hexdigest(), digest, name)
    origin = json.loads((SOURCE / 'reference/source.json').read_text())
    bigint = json.loads((history / 'c-proof/bigint/evidence/result.json').read_text())
    check(origin['original_bitcode_sha256'], receipt['bitcode']['gay'], 'source bitcode')
    check(bigint['old_bitcode'], receipt['bitcode']['gay'], 'bigint bitcode')
    return bigint['checks']


def numerics(ir, receipt, bigint, out):
    def obligations(label, vc, expected):
        check(len(vc.names), expected['unsat'], label)
        (out / (label + '.log')).write_text('\n'.join(vc.names) + '\n')
        return len(vc.names)

    first = initial.check(ir)
    counts = {'initial': obligations('initial', first, receipt['initial'])}
    check(sorted(first.visited, key=int), receipt['initial']['visited_basic_blocks'], 'initial blocks')
    for shared in (False, True):
        name = 'shared' if shared else 'distinct'
        vc, exits, edges = digit.check(ir, selector_shared=shared)
        saved = receipt['selector'][name]
        counts[name] = obligations(name, vc, saved)
        check(exits, saved['exit_paths'], name + ' exits')
        check(edges, saved['backedge_ownership_cases'], name + ' back edge')
        for block, count in saved['carry_exits_through_disposal'].items():
            check(sum(n.endswith('/return-cut-carry-' + block) for n in vc.names), count, name + ' disposal ' + block)

    for label, symbol, entry, verify in [('shift', 'lshift', '2', lshift.check_shift),
                                         ('diff', 'diff', '2', difference.prove),
                                         ('ten', 'multadd', '3', multiplier.prove),
                                         ('product', 'mult', '2', product.prove)]:
        vc = verify(blocks(function(ir, symbol)[1], entry))
        counts[label] = obligations(label, vc, bigint[label])
    counts['header'] = obligations('header', headers.check(ir), bigint['header'])
    transitions, visited = cache.check(ir)
    check(transitions, bigint['cache']['cases'], 'pow5mult transitions')
    check(visited, bigint['cache']['reachable_blocks'], 'pow5mult blocks')
    return {'unsat': counts, 'cache_transitions': transitions}


def run_saw(ir, receipt, bigint, saw, out):
    env = os.environ | {'PATH': str(saw.parent) + os.pathsep + os.environ['PATH']}
    results = []
    for n in range(1, 26):
        d = out / f'low-{n}'
        d.mkdir(exist_ok=True)
        ref = low_word.reference(n).encode()
        (d / 'Reference.cry').write_bytes(ref)
        results.append({'width': n, 'contract_sha256': hashlib.sha256(ref).hexdigest()})
        prefix = ('import "Reference.cry";\n'
                  f'prove_print bitwuzla {{{{ \\(x:[{n}][32]) (s:[{n}][32]) -> ')
        passed = 'Checked physical low word'
        script = (prefix + '((reference x s).1 == 0) ==> (((reference x s).2 @ 0) == 0) }};\n'
                  + f'print "{passed}";\n')
        (d / 'low.saw').write_text(script)
        with (d / 'low.log').open('w') as log:
            subprocess.run([saw, 'low.saw'], cwd=d, env=env, stdout=log, stderr=subprocess.STDOUT, check=True)
        check((d / 'low.log').read_text().splitlines().count(passed), 1, f'low word at width {n}')
        if n == 1:
            # Division of equal positive words leaves a zero remainder. The opposite claim must fail.
            negative = (prefix + '((s @ 0 == 0x08000000) && (x @ 0 == s @ 0) && ((reference x s).1 == 0))'
                        ' ==> (((reference x s).2 @ 0) != 0) }};\n')
            (d / 'negative.saw').write_text(negative)
            failure = subprocess.run([saw, 'negative.saw'], cwd=d, env=env, stdout=subprocess.PIPE,
                                     stderr=subprocess.STDOUT, text=True)
            (d / 'negative.log').write_text(failure.stdout)
            model = failure.stdout.partition('Invalid:')[2]
            witness = dict(re.findall(r'\b([xs])\s*=\s*\[(\d+)\]', model))
            if failure.returncode == 0 or witness != {'x': '134217728', 's': '134217728'}:
                raise ValueError('SAW did not report the expected counterexample to the low-word contract')
    check(results, receipt['quorem_zero']['equal_word_counts'], 'low-word contracts')

    comparisons.make(ir, out)
    with ThreadPoolExecutor(max_workers=3) as pool:
        widths = list(pool.map(comparisons.run_width, [(out, n, saw, env) for n in range(129)]))
    check(widths[1:], bigint['complete']['equal_word_lengths'], 'comparison widths')
    count = len(widths) * len(comparisons.NAMES)
    check(count, bigint['complete']['contracts'], 'comparison contracts')
    return {'low_word_widths': len(results), 'comparison_contracts': count}


def main():
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument('--out', type=Path, required=True)
    cli.add_argument('--saw', type=Path, help='also check word comparisons and the Cryptol low-word property')
    args = cli.parse_args()
    out = args.out.resolve()
    out.mkdir(parents=True, exist_ok=True)
    receipt = json.loads((SOURCE / 'evidence/writer-contracts.json').read_text())
    bigint = saved_inputs(receipt)
    ir = reference_ir()
    result = numerics(ir, receipt, bigint, out)
    if args.saw:
        result['saw'] = run_saw(ir, receipt, bigint, args.saw.resolve(), out)
    (out / 'result.json').write_text(json.dumps(result, indent=2) + '\n')
    print(json.dumps(result))


if __name__ == '__main__':
    main()
