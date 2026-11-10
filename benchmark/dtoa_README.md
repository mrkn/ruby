# Float-to-decimal conversion benchmarks

The comparison branch keeps Gay dtoa, Żmij, json.gem's fpconv (Grisu2), and
PR #19309's Schubfach implementation available in one Ruby process. The
production Float output remains the Żmij implementation on this branch.
The replacement branch does not contain the comparison-only APIs or imports.

Sources:

* Żmij: `vitaut/zmij@4a9737df2d5d42b7ae4941c7336429bc63c330d4`, C API, MIT.
* Schubfach: `ruby/ruby` PR #19309 at
  `3bb2186c3ac9916c11a042c126c9e3825eaceec9`. The source, generated table,
  generator, and table test are copied intact. A test-extension translation
  unit renames its entry points to coexist with Ruby. Its parser is not wired
  into this branch's Ruby input conversion.
* fpconv: `ruby/json@v3.1.0`, `ext/json/ext/vendor/fpconv.c`, unmodified, BSL-1.0.
* Dataset procedure: [fmtlib/dtoa-benchmark](https://github.com/fmtlib/dtoa-benchmark/blob/5c3e325f9b100d4207fbee105fbd704588dcd87e/src/benchmark.cc),
  Victor Zverovich, MIT. Its LCG, seed 0, random binary64 inputs, and libc
  `%.*g`/`strtod` digit reduction are used. Unlike that version, rounded
  infinities are rejected and resampled. The mixed pool uses Ruby's seeded
  shuffle rather than C++ `std::shuffle`; it is generated once and shared.

`benchmark/dtoa_algorithms.yml` times complete finite-double-to-text conversion
in C, without a Ruby call or String allocation per value. Every backend writes
into a 64-byte caller buffer. Gay's required digit allocation/free is included;
Gay and Schubfach share Ruby-style text formatting. Żmij and fpconv write their
native text directly. Text notation and trailing `.0` can differ; all results
must round-trip bit for bit. The loop checks finiteness and consumes the output
length and first/last bytes in a checksum, with a compiler memory barrier to
retain every output byte. Its cost and dispatch are included for all backends.

`benchmark/dtoa_precision.yml` compares Gay dtoa and the replacement adapter
with the same digit-returning API, modes 2 and 3, at 0, 6, 17, 50, 200 and 1000
digits. fpconv and the PR's Schubfach do not offer these precision modes.

`benchmark/dtoa_public.yml` compares actual `Float#to_s` and `sprintf` across
built Rubies. It includes Ruby iteration, String allocation, formatting and GC.
`benchmark/dtoa_json.yml` measures the public `JSON.generate` path of json.gem
3.1.0 on master, using the same mixed inputs. JSON's Ruby API overhead differs
from `Float#to_s`; the C comparison isolates that distinction.

Build each revision with the same compiler/configure arguments, disabling JITs.
Keep separate build directories. The supplied results use `build-master`,
`build-zmij`, and `build-benchmark` in this worktree, plus `build-pr19309` in the
PR worktree. PR #19309 is measured at its original head and therefore has an
older interpreter base than master; the one-process C comparison avoids that
confounder when comparing conversion code.

For a checkout built in `build-benchmark`, from the source root:

```sh
# Each command uses the same common helper and generated data directory.
build-benchmark/ruby --disable-gems -Ilib -Ibuild-benchmark/.ext/common \
  -Ibuild-benchmark/.ext/arm64-darwin25 -Ibenchmark/lib \
  benchmark/lib/dtoa_benchmark.rb
build-benchmark/ruby --disable-gems -Ilib -Ibuild-benchmark/.ext/common \
  -Ibuild-benchmark/.ext/arm64-darwin25 -Ibenchmark/lib benchmark/dtoa_verify.rb

# The normal Ruby make target downloads the supported benchmark-driver version.
make -C build-benchmark update-benchmark-driver
RUBY_DTOA_RESULT=/tmp/algorithms-digits.json \
  /Users/mrkn/.rbenv/versions/4.0.5/bin/ruby \
  -Ibenchmark/benchmark-driver/lib -Ibenchmark/lib \
  benchmark/benchmark-driver/exe/benchmark-driver benchmark/dtoa_algorithms.yml \
  --output=dtoa_json --run-duration=0.5 --repeat-count=5 --repeat-result=median \
  --filter='_d[0-9][0-9]$' \
  --executables="bench::build-benchmark/ruby --disable-gems -Ilib -Ibuild-benchmark/.ext/common -Ibuild-benchmark/.ext/arm64-darwin25 -Ibenchmark/lib"
```

Adjust the architecture directory and executable paths for other machines.
Use a 3-second duration for the mixed jobs so Gay dtoa receives a positive
loop count; run digit jobs separately with a 0.5-second duration. The result
directory contains a complete `run.sh` implementing this protocol.
Run `dtoa_precision.yml` with a 0.5-second duration. For `dtoa_public.yml`,
provide the master, Żmij and PR executables together via `--executables`, separated by
semicolons. Run `dtoa_json.yml` with master. Use `--run-duration=3` and
`--repeat-count=7` for Ruby API measurements, and a 1-second duration for JSON.
The checked-in results include exact executable paths and every individual repetition.

Rates in the raw JSON are datasets/second. Divide `1e9` by the rate and number
of values in the relevant pool to obtain ns/value. The digit pools contain
100,000 values each, the mixed pool 1,700,000, and the precision pool 1,000.
`build-benchmark/dtoa-data/metadata.json` records counts and SHA-256 hashes.
The binary datasets are generated artifacts and are not committed. Set
`RUBY_DTOA_DATA` to use another dataset directory, and `RUBY_DTOA_RESULT` to
choose the output JSON path. Timing runs must execute sequentially on an
otherwise quiet machine.
