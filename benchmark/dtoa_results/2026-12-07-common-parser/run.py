"""Reproduce with the comparison-branch Ruby, its source tree, and the frozen inputs."""
from pathlib import Path
import os
import runpy
import subprocess
import sys

here = Path(__file__).resolve().parent
root = here.parents[2]
build, output = (Path(s).resolve() for s in sys.argv[1:])
pools = Path(os.getenv('RUBY_DTOA_DATA', root/'build-benchmark/dtoa-data'))
api = Path(os.getenv('RUBY_DTOA_API_DATA', root/'build-api-benchmark-20261112/data'))
output.mkdir(parents=True,exist_ok=True)
parse = output/'parse'
generate = runpy.run_path(str(here.parent/'2026-12-07-pr20557/prepare.py'))['generate']
def run(*args):
    subprocess.run(args, check=True)
arch, = (build/'.ext').glob('*-darwin*')
ruby = [build/'ruby','--disable-gems',*['-I'+str(p) for p in (root/'lib',build,build/'.ext/common',arch)]]
run(*ruby, '-r-test-/float', '-r-test-/pr20557', '-e',
    'abort "expected the comparison-branch Ruby with the common parser" unless '
    'Bug::Float.respond_to?(:dtoa_to_s) && Float("0x1.0000000000000801p0") == 1.0.next_float')
generate(parse,api)
run(sys.executable,here/'prepare.py',root,pools,output)
shortest = output/'shortest-build'
prec = output/'precision-build'
run(sys.executable,here/'build_kernel.py',root,build,shortest)
run(sys.executable,here/'build_kernel.py',root,build,prec,'precision')
run(*ruby,here/'measure.rb',shortest,pools,output,'verify',parse,api)
run(*ruby,here/'measure.rb',shortest,pools,output,'measure')
run(*ruby,here/'precision.rb',prec,pools,output)
grouped = output/'grouped-build'
run(sys.executable,here/'build_kernel.py',root,build,grouped,'grouped')
run(*ruby,here/'measure.rb',grouped,pools,output,'verify-grouped',parse,api)
run(sys.executable,here/'normalization.py',shortest,grouped,pools/'mixed.bin',output/'normalization.jsonl',*ruby)
run(sys.executable,here/'summarize.py',output)
