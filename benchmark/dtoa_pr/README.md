# Comparing Ruby float conversion PRs

[Results on master `86ff446e40` with Żmij `65150b8c00`](../dtoa_results/2026-12-10-master-86ff446e40/README.ja.md) · [All 50 workload rows](../dtoa_results/2026-12-10-master-86ff446e40/tables.md)

[Earlier results for PR #20557 at d183101cce and the updated Żmij parser](../dtoa_results/2026-12-10-pr20557-d183101cce/README.ja.md)

[Earlier results for the Żmij integer sprintf change and #20557 at dfb5c582b9](../dtoa_results/2026-12-10-sprintf-stack/README.ja.md)

[Earlier December 10 results before the sprintf change](../dtoa_results/2026-12-10-rebased-pr/README.ja.md)

The December 8 measurement used the build recipe at `86d39bd5ff`. [Marshal stack-buffer results and per-digit tables](../dtoa_results/2026-12-08-marshal-stack/README.ja.md)

[workloads.rb](workloads.rb) shows the inputs next to the Ruby expressions being timed. The first 14 jobs use the seed, random draws and expressions from [PR #19309's benchmark](../dtoa_results/2026-12-08-pr19309-float-conversion/float_conversion.yml). Each interpreter prepares its own strings for parsing and its own bytes for loading. Two additional jobs use the same integral Floats for `Marshal.dump` and `sprintf("%.3g", f)`.

[timing.rb](timing.rb) contains the full timed interval. Inputs, warmup, a full collection and disabling GC come before the start of the monotonic clock. The clock stops before GC is restored. Each timed window contains up to 32,000 conversions. The 1,000-value workloads run 32 passes per window and eight windows per sample. The mixed and digit workloads read the input file in chunks and visit each value once per sample. Throughput is the total number of values divided by the sum of the timed intervals. A round starts a fresh interpreter for each build. The build order rotates over six sequential rounds. The tables use the median in millions of values per second, and the CSV includes the minimum and maximum in values per second.

## Source and integration

The main comparison uses Ruby at `86ff446e40`, the parent of the Żmij series. That master revision includes the stack formatter from PR #20561. All six builds use the same #20557 parser source from the Żmij branch. [build.sh](build.sh) lists the original commits and the production files brought into each build. `Float#to_s`, `Marshal.dump` and `Marshal.load` are ordinary Ruby method calls. Each PR build links its own conversion code at compile time.

| Column | Conversion source | Path used by Marshal for a finite nonzero Float |
|---|---|---|
| Gay | `missing/dtoa.c` on the fixed base | Base `w_float` calls `ruby_dtoa` and frees the returned digits. |
| #19309 | `float_conv.c` at `97502a2f83` | The PR's `w_float` uses stack digits from `rb_float_shortest_digits` and retains its fallback. |
| #18373 | `missing/fpfmt.c` at `f4e0139b75` | The PR provides `ruby_dtoa` under the existing allocation contract. The base `w_float` uses it directly. |
| #20557 | `fpfmt.c` at `d183101cce` | The PR's `w_float` passes its digit buffer to `ruby_dtoa`. |
| json.gem fpconv | [json.gem Grisu2](../../missing/json-fpconv.c) via the [fpconv Ruby adapter](../../ext/-test-/float/fpconv_to_s.c) | NA. This library provides a text writer. |
| Żmij | PR branch `65150b8c00`, including the stack-buffer integer path for `sprintf` and the latest #20557 midpoint digit writer | On binary64, `w_float` passes a 17-byte stack buffer to `ruby_zmij_shortest_digits` and formats the returned digit span using Marshal's wire format. Other double formats use `ruby_dtoa`. |

Gay and #19309 include the shared parser in `util.c`. For #18373 and #20557, the build links that parser separately from the PR's combined reader and writer. Each PR keeps its own production Marshal code. The #19309 build reverses the #20561 stack formatter before applying that PR. The #20557 snapshot already includes the stack formatter in its base. [Shared parser build patch](shared-strtod.patch). Żmij is built directly from its PR branch.

For json.gem, the startup code installs `fpconv_float_to_s` as `Float#to_s`. For finite nonzero inputs, `grisu2` produces digits and an exponent. `fpconv_write_ruby` computes the decimal-point position before removing trailing zeros, then calls `rb_float_format_digits` for Ruby notation. `string_from_writer` creates the US-ASCII String. The parsing rows use these strings with the shared parser. Marshal and precision formatting are NA for this column. [Startup](fpconv.rb) · [Method selector](../../ext/-test-/float/dtoa_to_s.c) · [fpconv adapter](../../ext/-test-/float/fpconv_to_s.c) · [Ruby formatter](../../internal/float_to_s.h) · [String construction](../../ext/-test-/float/dtoa_writer.h)

The optional second comparison uses master at the Żmij series' base, the original upstream PR snapshots, and the Żmij PR tip. Each column includes that revision's Ruby runtime, reader and writer.

## Output digit counts

The supplementary rows time the same `values.each { |f| f.to_s }` in the same units. The mixed corpus contains the existing 1.7 million finite binary64 values. Before timing, [output_lengths.rb](output_lengths.rb) counts the significant digits each candidate actually prints. For example, `-120.0` has two significant digits. The sign, decimal point, exponent and positional zeros are excluded. A value enters row *n* when all six outputs have *n* significant digits. The mixed row retains the entire corpus. [run.py](run.py) records the input hash, group sizes and count outside the digit groups.

## Reproduction

Use a Ruby checkout containing the local Żmij and benchmark commits in [build.sh](build.sh), Python 3, a bootstrap Ruby, Autoconf, Clang and Make. The recorded build used macOS arm64. To obtain the three pinned upstream PRs, fetch their commits if needed.

```sh
git fetch --no-tags https://github.com/ruby/ruby.git \
    97502a2f837460d1fcfe17e642fd3a50916ae40f \
    f4e0139b758c4fe67ef4cd20e1fc1c00ef6515ce \
    d183101cce72a095f0151d314754af7348e0a960
repo=$(git rev-parse --show-toplevel)
suite=$repo/benchmark/dtoa_pr
work=$(mktemp -d)
export BASERUBY=$(command -v ruby)
for name in gay schubfach pr18373 fpfmt fpconv zmij; do
    sh "$suite/build.sh" "$repo" "$work" "$name" || exit 1
done
python3 "$suite/run.py" "$work" "$work/results"
python3 "$suite/report.py" "$work/results"
```

To include the original PR snapshots in the same run, also build `native-master`, `native-pr19309`, `native-pr18373`, `native-pr20557` and `native-zmij`, then pass `--native` to `run.py` with a fresh output directory. Pass `--mixed PATH/TO/mixed.bin` to reuse the existing corpus. By default the runner regenerates it with [the existing generator and shuffle seed](generate_mixed.rb).

The build script accepts additional configure options after the build name. The macOS native builds used `--with-openssl-dir=/opt/homebrew/opt/openssl@3`, `--with-libyaml-dir=/opt/homebrew/opt/libyaml`, and `--with-gmp-dir=/opt/homebrew/opt/gmp`.
