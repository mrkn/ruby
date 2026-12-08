"""Compare public Marshal.dump throughput for two interpreters in six alternating pairs."""
from pathlib import Path
import csv
import os
import subprocess
import sys

old_ruby, new_ruby, workloads, output = map(Path, sys.argv[1:])
env = {k: v for k, v in os.environ.items()
       if k not in ('RUBYOPT', 'RUBYLIB', 'DTOA_SUITE_BACKEND')
       and not k.startswith(('RUBY_GC_', 'RUBY_YJIT_', 'RUBY_ZJIT_'))}
versions = [('before', old_ruby.resolve()), ('after', new_ruby.resolve())]
jobs = {'marshal_dump_unit', 'marshal_dump_integral'}
with output.open('x', newline='') as stream:
    writer = csv.writer(stream, lineterminator='\n')
    writer.writerow(('round', 'order', 'version', 'workload', 'values', 'seconds'))
    for pair in range(6):
        order = versions if pair % 2 == 0 else versions[::-1]
        for position, (version, ruby) in enumerate(order, 1):
            rows = subprocess.check_output(
                [ruby, '--disable-gems', workloads.resolve(), 'zmij'], env=env, text=True)
            seen = set()
            for job, count, elapsed in csv.reader(rows.splitlines()):
                if job in jobs:
                    writer.writerow((pair + 1, position, version, job, count, elapsed))
                    seen.add(job)
            assert seen == jobs
        stream.flush()
