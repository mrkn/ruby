"""Interleave both common normalization routines, with a new process per sample."""
from pathlib import Path
import json
import subprocess
import sys
base, grouped, pool, dest = (Path(p).resolve() for p in sys.argv[1:5])
ruby = sys.argv[5:]
here = Path(__file__).resolve().parent
with dest.open('x') as file:
    for r in range(7):
        order = list(range(3))
        order = order[r%3:] + order[:r%3]
        if r%2: order.reverse()
        for i in order:
            variants = [('digit',base),('grouped',grouped)]
            if (r+i)%2: variants.reverse()
            for label, bundle in variants:
                rec = json.loads(subprocess.check_output([*ruby,here/'normalization.rb',bundle,pool,str(r+1),str(i)]))
                assert rec['cpu_seconds'] >= 1 and rec['values'] == 1700000*rec['passes']
                rec['normalization'] = label
                file.write(json.dumps(rec)+'\n')
                file.flush()
