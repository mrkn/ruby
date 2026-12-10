# Validation and TDD evidence

Saved logs retain command output with trailing whitespace normalized.

The replacement branch is `codex/replace-dtoa-with-zmij` at
`0e3f33e2f5d0d53dec437c76ce05f2dfcc485b50`, based on master
`f1c7762d0b4cb3cccbc754f6c5015791bf2a0547`. No PR was created or pushed.
The original checkout was kept on master and its files were not changed.

The user selected exact binary-value rounding for precision formatting, even
where it differs from Gay dtoa's quick path. The intentional examples are
`%.2f` of 5.015 (`5.02` -> `5.01`) and 5.025 (`5.02` -> `5.03`).

1. Red: change the precision expectations and add the digit-interface tests
   before implementing the replacement. On the master binary,
   `make test-all TESTS='../test/ruby/test_sprintf.rb --name=/test_float_prec/'`
   failed with expected `5.01`, actual `5.02`. The new digit-interface tests
   also failed because the method was not yet implemented. The saved
   outputs are `tdd-red-rounding.log` and `tdd-red-digits.log`.
2. Green: vendor the pinned C implementation, adapt its output to Ruby's
   digit/decimal-point interface, and switch Float, Marshal and sprintf callers.
   The initial targeted run passed 37 tests / 37,774 assertions. Float, Marshal,
   sprintf combinations and Float extension tests passed 797 tests / 28,094
   assertions. These test groups overlap with the full core suite below.
3. Refactor: use distinct integration filenames to avoid collisions with
   `missing/dtoa.c`, and isolate vendor symbol renaming in `internal/zmij.h`.
   The symbol check first caught 12 vendor entry points without a Ruby prefix;
   after the namespace fix, `make test` passed 2,147 bootstrap tests, basic
   tests, and the global symbol check. See `bootstrap.log`.

The namespace fix was tested in the working tree before committing it as
`0e3f33e2f5`; those test logs still embed the parent revision `d89b58e9d1`.
The committed replacement binary was rebuilt afterward for timing.
The final replacement code passed the full `test/ruby` suite: 11,358 tests,
5,480,452 assertions, zero failures/errors and 83 skips (`ruby-core-tests.log`).
Float and Kernel#sprintf specs passed 433 examples / 1,880 expectations
(`ruby-spec.log`). No Linux, Windows, x86 or non-binary64 build was run.
Unused dtoa modes, negative precision in mode 3, and non-binary64 targets retain
the original implementation. `missing/dtoa.c` is preserved unchanged.

A standalone C99 adapter/vendor harness under AddressSanitizer and
UndefinedBehaviorSanitizer checked 33,297 conversions, including zero signs,
minimum subnormal, DBL_MIN/MAX and precision INT_MAX. Shortest values were
checked for bitwise round trip; precision values were compared to libc's
rounded numerical results. It found no sanitizer errors (`sanitizers.log`).
This covers the adapter and vendor conversion code, not a sanitizer build of
the whole Ruby interpreter. The harness is retained as `sanitizer_harness.c`.
From the source root on this machine, reproduce it with:

```sh
clang -O1 -g -std=c99 -fsanitize=address,undefined -fno-omit-frame-pointer \
  -Ibuild-master -Ibuild-master/.ext/include/arm64-darwin25 -Iinclude -I. \
  benchmark/dtoa_results/2026-11-10/sanitizer_harness.c float_zmij.c \
  -o /tmp/ruby-dtoa-sanitizer
/tmp/ruby-dtoa-sanitizer
```


For a fixed LCG seed, the master, replacement and original PR executables
produced identical `to_s` and Marshal bytes for 99,968 finite values, including
boundary cases. Each value also round-tripped with its zero sign preserved.
The reproducer is `roundtrip.rb`; run it with each built Ruby and compare
its stdout. The SHA-256 of each complete output was
`394c6ca1dd4dd621fd5cf02bb2389ffe404a32d9eb62200a0be483a327d3ad09`.

PR #19309 was checked out, unmodified, at
`3bb2186c3ac9916c11a042c126c9e3825eaceec9` in the separate PR worktree.
Its Float, Rational, sprintf, sprintf combinations and Marshal tests passed
488 tests / 82,519 assertions, with one skip (`pr19309-tests.log`). Its table
synchronization test passed one test / four assertions (`pr19309-tables.log`).

The comparison helper passed three tests / 59 assertions, including negative
zero, boundary round trips, deterministic finite datasets and invalid inputs
(`benchmark-helper-tests.log`). The final four-backend verifier checked
1,801,866 values per backend, including all digit-reduced pools, random binary64
values and powers-of-ten boundaries. It required finite decimal syntax and
bitwise round trip; Gay/Schubfach text had to equal Ruby output, and fpconv text
had to equal json.gem 3.1.0 output. See `verification.json`. This sample does not
prove correctness for all binary64 bit patterns or shortestness of fpconv.

Build configuration on all three revisions used the installed Ruby 4.0.5 as
baseruby, Apple Clang 21, `-O3 -fno-fast-math`, disabled YJIT/ZJIT, and identical
OpenSSL 3.6/libyaml/GMP locations. No development prerequisites had to be
installed. The system Ruby 2.6 was bypassed. gperf 3.0.3 is older than the
recommended 3.1, but no gperf-generated inputs were changed. The standard make
target downloaded benchmark_driver v0.16.3 locally; no system gem was installed.
