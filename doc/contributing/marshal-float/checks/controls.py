"""Mutation controls for the current writer, scanner and historical suffix."""
import argparse
import hashlib
import json
from pathlib import Path

from ir_common import function
from proof_runtime import ContractMismatch
import legacy_tail_ir
import reader_scan_ir
import writer_span_ir


def check_mutation(ir, name, before, after, verify):
    match = function(ir, name)
    original = match.group()
    count = original.count(before)
    if not before or count != 1 or before == after:
        raise ValueError(f"{name}: expected one effective edit, found {count} occurrences of {before!r}")
    changed = original.replace(before, after, 1)
    mutant = ir[:match.start()] + changed + ir[match.end():]
    verify(ir)
    try:
        verify(mutant)
    except ContractMismatch as rejection:
        return {
            "function": name,
            "original": before,
            "replacement": after,
            "original_function_sha256": hashlib.sha256(original.encode()).hexdigest(),
            "mutated_function_sha256": hashlib.sha256(changed.encode()).hexdigest(),
            "rejection": type(rejection).__name__,
        }
    raise ValueError(f"{name}: verifier accepted the change from {before!r} to {after!r}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("adapter", "observer", "reader", "marshal", "out"):
        parser.add_argument("--" + name, type=Path, required=True)
    parser.add_argument("--base", type=Path)
    args = parser.parse_args()
    adapter, observer, reader, marshal = (p.read_text() for p in (args.adapter, args.observer, args.reader, args.marshal))
    results = {}

    def run(label, ir, function_name, before, after, verify):
        results[label] = check_mutation(ir, function_name, before, after, verify)

    def writer(ir):
        return writer_span_ir.verify(ir, observer)

    run('swap_17th_digit_branch', adapter, 'ruby_zmij_shortest_digits',
        'br i1 %182, label %217, label %214', 'br i1 %182, label %214, label %217', writer)
    run('change_decpt_by_one', adapter, 'ruby_zmij_shortest_digits',
        '%240 = add i32 %184, 17', '%240 = add i32 %184, 16', writer)
    run('drop_fractional_decimal_adjustment', reader, 'ruby_strtod',
        '%114 = add i64 %94, -1', '%114 = add i64 %94, 0', reader_scan_ir.verify)
    run('return_wrong_end_pointer', reader, 'ruby_strtod',
        'store ptr %218, ptr %1', 'store ptr %0, ptr %1', reader_scan_ir.verify)
    run('reverse_mantissa_byte_offset', marshal, 'load_mantissa',
        '%40 = getelementptr i8, ptr %38, i64 1', '%40 = getelementptr i8, ptr %38, i64 0', legacy_tail_ir.load_check)
    if args.base:
        import gay_primitives_ir as helpers
        import historical_fixed
        import old_grid_ir, old_heap_ir, old_initial_ir, old_ratio_ir, old_scan_ir, old_site_ir

        old = args.base.read_text()
        ref = helpers.reference_ir()
        run('skip_one_word_on_copy', old, 'lshift',
            '%73 = getelementptr i8, ptr %71, i64 4', '%73 = getelementptr i8, ptr %71, i64 8',
            lambda ir: helpers.bridge(ref, ir, 'lshift'))
        run('do_not_flush_pending_zeros', old, 'ruby_strtod',
            '%277 = add i32 %271, %265', '%277 = add i32 %271, 0',
            lambda ir: old_scan_ir.step_contract(helpers.cfg(ir, 'ruby_strtod')))
        run('incorrect_scale_floor', old, 'ruby_strtod',
            '%565 = sub nsw i32 107, %564', '%565 = sub nsw i32 106, %564', old_grid_ir.verify)
        run('shift_wrong_bigint', old, 'ruby_strtod',
            '@lshift(ptr noundef nonnull %744, i32 noundef %723)',
            '@lshift(ptr noundef nonnull %744, i32 noundef %724)', old_heap_ir.check)
        run('swap_multiword_order', old, 'ruby_strtod',
            'br i1 %783, label %790, label %898', 'br i1 %783, label %898, label %790',
            lambda ir: old_ratio_ir.comparator(helpers.cfg(ir, 'ruby_strtod')))
        run('use_previous_candidate_at_back_edge', old, 'ruby_strtod',
            '%684 = phi double [ %595, %668 ], [ %1176, %1175 ]',
            '%684 = phi double [ %595, %668 ], [ %595, %1175 ]', old_site_ir.check)
        run('change_initial_decimal_shift', old, 'ruby_strtod',
            '%456 = add i32 %402, %455', '%456 = sub i32 %402, %455',
            lambda ir: old_initial_ir.factors(helpers.cfg(ir, 'ruby_strtod'), -287))
        run('double_decimal_exponent_of_discarded_zero', reader, 'ruby_strtod',
            '%60 = add i64 %44, 1', '%60 = add i64 %44, 2', lambda ir: historical_fixed.scans(old, ir))
        run('initial_approximation_uses_eighteen_digits', old, 'ruby_strtod',
            '@llvm.smin.i32(i32 %321, i32 17)', '@llvm.smin.i32(i32 %321, i32 18)',
            lambda ir: historical_fixed.scans(ir, reader))
    args.out.write_text(json.dumps(results, indent=2) + '\n')
    print(f"Applied and detected {len(results)} mutations.")


if __name__ == '__main__':
    main()
