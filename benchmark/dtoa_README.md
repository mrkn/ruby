# Float-to-decimal conversion benchmarks

Start with the [public API comparison](dtoa_pr/README.md). It runs the proposed Ruby methods, disables GC during each timed interval, and reports values per second. [December 10 results on master `86ff446e40` with PR #20557 at `d183101cce`](dtoa_results/2026-12-10-master-86ff446e40/README.ja.md).

## Earlier experiments

The comparison branch builds Gay dtoa, Żmij, json.gem's fpconv (Grisu2),
Schubfach (PR #19309), and fpfmt (PR #20557) in one Ruby process. Public
`Float#to_s` uses Żmij digits and PR #20561's stack-buffer formatter. All
five use the host Ruby's uscale parser when checking round trips.

Use `benchmark/dtoa_paths.yml` to compare the zero-argument Float receivers
for Żmij and Schubfach in one interpreter. Both use the same formatter.
The benchmark prewarms the String heap and times 16 input passes per
repetition. The matched one-argument methods below use a common dispatch
and unboxing path for all five backends.
The investigation and corrected public-API results are in
[`2026-11-10-paths`](dtoa_results/2026-11-10-paths/README.ja.md).

For separate Ruby builds, use `benchmark/dtoa_public_steady.yml`, invoking the
driver once per executable. In v0.16.3 its IPS runner calibrates using only the
first executable and shares that loop count with the others. Combining master
with the faster implementations previously left the latter timing only one
input pass (about 0.22 seconds despite `--run-duration=3`). Its warmup runs in a
separate process, so it does not warm the measured process's String heap.

Sources:

* Żmij: `vitaut/zmij@4a9737df2d5d42b7ae4941c7336429bc63c330d4`, C API, MIT.
* Schubfach: `ruby/ruby` PR #19309 at
  `3bb2186c3ac9916c11a042c126c9e3825eaceec9`. The source, generated table,
  generator, and table test are copied intact. A test-extension translation
  unit renames its entry points to coexist with Ruby. Its parser is not wired
  into this branch's Ruby input conversion.
* fpfmt: `ruby/ruby` PR #20557 at `d183101cce`, including the integer path, trailing-zero removal and digit-pair writer. Its digit generator is
  local to the comparison extension.
* fpconv: `ruby/json@v3.1.0`, `ext/json/ext/vendor/fpconv.c`, unmodified, BSL-1.0.
  The copy bundled with json.gem 3.2.0 is byte-identical.
  The matched comparison calls its `grisu2` digit generator and writes those
  digits directly in Ruby notation; it does not call the JSON serializer.
* Dataset procedure: [fmtlib/dtoa-benchmark](https://github.com/fmtlib/dtoa-benchmark/blob/5c3e325f9b100d4207fbee105fbd704588dcd87e/src/benchmark.cc),
  Victor Zverovich, MIT. Its LCG, seed 0, random binary64 inputs, and libc
  `%.*g`/`strtod` digit reduction are used. Unlike that version, rounded
  infinities are rejected and resampled. The mixed pool uses Ruby's seeded
  shuffle rather than C++ `std::shuffle`; it is generated once and shared.

`benchmark/dtoa_strings.yml` exercises four one-argument C methods. Use
`benchmark/dtoa_four_way_20261113.yml` together with `benchmark/dtoa_pr20557.yml`
for the five-way comparison. Each method obtains the backend's significant
digits, feeds them to the same PR #20561 formatter as public `Float#to_s`,
and creates one US-ASCII String. All five matched methods reserve one extra
byte beyond the formatter's 24-byte maximum for an 18th Grisu2 digit. Gay's
digit allocation and free are included. The Ruby loops call literal method
names and include iteration, the result allocation and GC.

`benchmark/dtoa_strings_verify.rb` checks Ruby notation, US-ASCII and bitwise
round trips, including negative zero. It requires exact agreement between Gay,
Żmij and Schubfach, and records Grisu2 differences separately. Grisu2 can emit
longer representations or choose a different rounding-equivalent decimal;
using the same notation does not remove this algorithmic difference.

`benchmark/dtoa_algorithms.yml` retains the earlier measurement of finite-double-to-text conversion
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
built Rubies using the historical protocol. Use `dtoa_public_steady.yml` for
the corrected `Float#to_s` measurement.
The precision adapter used by `sprintf` and Marshal has not changed in this
revision. The retained `benchmark/dtoa_json.yml` measures `JSON.generate` as a
separate API; it is not an algorithm comparison through String creation.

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
  -Ibuild-benchmark/.ext/arm64-darwin25 -Ibenchmark/lib benchmark/dtoa_strings_verify.rb

# The normal Ruby make target downloads the supported benchmark-driver version.
make -C build-benchmark update-benchmark-driver
RUBY_DTOA_RESULT=/tmp/strings-digits.json \
  /Users/mrkn/.rbenv/versions/4.0.5/bin/ruby \
  -Ibenchmark/benchmark-driver/lib -Ibenchmark/lib \
  benchmark/benchmark-driver/exe/benchmark-driver benchmark/dtoa_strings.yml \
  --output=dtoa_json --run-duration=0.5 --repeat-count=5 --repeat-result=median \
  --filter='_d[0-9][0-9]$' \
  --executables="bench::build-benchmark/ruby --disable-gems -Ilib -Ibuild-benchmark/.ext/common -Ibuild-benchmark/.ext/arm64-darwin25 -Ibenchmark/lib"
```

Adjust the architecture directory and executable paths for other machines.
Use a 3-second duration and seven repetitions for the mixed jobs so Gay dtoa
receives a positive loop count; run digit jobs separately with a 0.5-second
duration and five repetitions. The corrected result directory contains a
complete `run.sh` implementing this protocol, plus the actual `Float#to_s`
check with master, Żmij and PR executables. The checked-in results include
exact executable paths and every individual repetition. Legacy C-only,
precision and JSON runs remain reproducible through the older result directory.

Rates in the raw JSON are datasets/second. Divide `1e9` by the rate and number
of values in the relevant pool to obtain ns/value. The digit pools contain
100,000 values each, the mixed pool 1,700,000, and the precision pool 1,000.
`build-benchmark/dtoa-data/metadata.json` records counts and SHA-256 hashes.
The binary datasets are generated artifacts and are not committed. Set
`RUBY_DTOA_DATA` to use another dataset directory, and `RUBY_DTOA_RESULT` to
choose the output JSON path. Timing runs must execute sequentially on an
otherwise quiet machine.

To compare real receiver calls, load `benchmark/lib/dtoa_benchmark.rb` and
call `DtoaBenchmark.use_float_to_s(backend)` in a fresh interpreter before
preparing inputs. Choose `:dtoa`, `:zmij`, `:schubfach`, `:fpconv` or `:fpfmt`.
Each selector installs a zero-argument C implementation of `Float#to_s`.
