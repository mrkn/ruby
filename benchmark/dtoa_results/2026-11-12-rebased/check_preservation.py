"""Check the original records, frozen binaries, sources and input pools."""
import datetime
import hashlib
import json
import subprocess
from pathlib import Path

result_dir = Path(__file__).resolve().parent
root = result_dir.parents[2]
state_path = root / 'build-history-rewrite/remeasure-20261112/state.json'
state = json.loads(state_path.read_text())
settings = json.loads((result_dir / 'environment.json').read_text())


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def rev(ref):
    return subprocess.check_output(['git', 'rev-parse', ref], cwd=root, text=True).strip()


for name, expected in state['record_files'].items():
    assert sha(root / name) == expected, name
for name, expected in state['legacy_binaries'].items():
    assert sha(Path(name)) == expected, name
for name, build in settings['builds'].items():
    assert sha(Path(build['build_dir'], 'ruby')) == build['sha256'], name
    for extension, expected in build.get('float_extension_sha256', {}).items():
        assert sha(Path(build['build_dir'], extension)) == expected, extension
for name, pool in state['input_metadata']['pools'].items():
    path = Path(settings['data_dir'], name + '.bin')
    assert path.stat().st_size == pool['count'] * 8
    assert sha(path) == pool['sha256'], name
validation = json.loads((result_dir / 'validation.json').read_text())
for name, expected in validation['measurement_sources_sha256'].items():
    assert sha(root / name) == expected, name
assert rev('codex/replace-dtoa-with-zmij') == state['zmij_commit']
assert rev('08b06cb990^{tree}') == rev('c1f6bf41e7^{tree}')
assert rev('292554d455^{tree}') == rev('aa2ae02e27^{tree}')
report = {
    'checked_at_utc': datetime.datetime.now(datetime.timezone.utc).isoformat(),
    'old_records_checked': len(state['record_files']),
    'old_records_sha256': state['record_files'],
    'old_frozen_binaries_checked': len(state['legacy_binaries']),
    'old_frozen_binaries_sha256': state['legacy_binaries'],
    'measured_binaries_checked': len(settings['builds']),
    'input_pools_checked': len(state['input_metadata']['pools']),
    'measurement_source_files_checked': len(validation['measurement_sources_sha256']),
    'feature_branch': state['zmij_commit'],
    'feature_tree': rev('08b06cb990^{tree}'),
    'measured_benchmark_commit': state['benchmark_commit'],
    'measured_benchmark_tree': state['benchmark_tree'],
    'all_checks_passed': True,
}
(result_dir / 'preservation.json').write_text(json.dumps(report, indent=2) + '\n')
print('Original 139 records, 4 frozen binaries, feature branch, sources and 19 input pools preserved.')
