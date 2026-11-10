#!/bin/sh
set -eu
cd "$(dirname "$0")/../../.."
dtoa_root=$(pwd)
dtoa_result_dir="$dtoa_root/benchmark/dtoa_results/2026-11-10-direct-strings"
dtoa_pr_root=/Users/mrkn/.codex/worktrees/ruby-pr19309/ruby
dtoa_driver_ruby=/Users/mrkn/.rbenv/versions/4.0.5/bin/ruby
export LC_ALL=C
unset RUBYOPT RUBYLIB

# Keep these four builds separate; do not rebuild a frozen reference on this branch.
dtoa_bench="bench::$dtoa_root/build-benchmark/ruby --disable-gems -I$dtoa_root/lib -I$dtoa_root/build-benchmark/.ext/common -I$dtoa_root/build-benchmark/.ext/arm64-darwin25 -I$dtoa_root/benchmark/lib"
dtoa_master="master::$dtoa_root/build-master/ruby --disable-gems -I$dtoa_root/lib -I$dtoa_root/build-master/.ext/common -I$dtoa_root/build-master/.ext/arm64-darwin25 -I$dtoa_root/benchmark/lib"
dtoa_zmij="zmij::$dtoa_root/build-zmij/ruby --disable-gems -I$dtoa_root/lib -I$dtoa_root/build-zmij/.ext/common -I$dtoa_root/build-zmij/.ext/arm64-darwin25 -I$dtoa_root/benchmark/lib"
dtoa_pr="pr19309::$dtoa_pr_root/build-pr19309/ruby --disable-gems -I$dtoa_pr_root/lib -I$dtoa_pr_root/build-pr19309/.ext/common -I$dtoa_pr_root/build-pr19309/.ext/arm64-darwin25 -I$dtoa_root/benchmark/lib"

RUBY_DTOA_RESULT="$dtoa_result_dir/strings_digits.json" "$dtoa_driver_ruby" \
  -Ibenchmark/benchmark-driver/lib -Ibenchmark/lib \
  benchmark/benchmark-driver/exe/benchmark-driver benchmark/dtoa_strings.yml \
  --output=dtoa_json --run-duration=0.5 --repeat-count=5 --repeat-result=median \
  --filter='_d[0-9][0-9]$' --executables="$dtoa_bench" \
  > "$dtoa_result_dir/strings_digits.log" 2>&1

RUBY_DTOA_RESULT="$dtoa_result_dir/strings_mixed.json" "$dtoa_driver_ruby" \
  -Ibenchmark/benchmark-driver/lib -Ibenchmark/lib \
  benchmark/benchmark-driver/exe/benchmark-driver benchmark/dtoa_strings.yml \
  --output=dtoa_json --run-duration=3 --repeat-count=7 --repeat-result=median \
  --filter='_mixed$' --executables="$dtoa_bench" \
  > "$dtoa_result_dir/strings_mixed.log" 2>&1

RUBY_DTOA_RESULT="$dtoa_result_dir/public_to_s.json" "$dtoa_driver_ruby" \
  -Ibenchmark/benchmark-driver/lib -Ibenchmark/lib \
  benchmark/benchmark-driver/exe/benchmark-driver benchmark/dtoa_public.yml \
  --output=dtoa_json --run-duration=3 --repeat-count=7 --repeat-result=median \
  --filter='^to_s_mixed$' --executables="$dtoa_master;$dtoa_zmij;$dtoa_pr" \
  > "$dtoa_result_dir/public_to_s.log" 2>&1
