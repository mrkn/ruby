#!/bin/sh
set -eu
cd "$(dirname "$0")/../../.."
dtoa_root=$(pwd)
dtoa_result_dir="$dtoa_root/benchmark/dtoa_results/2026-11-10"
dtoa_pr_root=/Users/mrkn/.codex/worktrees/ruby-pr19309/ruby
dtoa_driver_ruby=/Users/mrkn/.rbenv/versions/4.0.5/bin/ruby
export LC_ALL=C
unset RUBYOPT RUBYLIB

dtoa_bench="bench::$dtoa_root/build-benchmark/ruby --disable-gems -I$dtoa_root/lib -I$dtoa_root/build-benchmark/.ext/common -I$dtoa_root/build-benchmark/.ext/arm64-darwin25 -I$dtoa_root/benchmark/lib"
dtoa_master="master::$dtoa_root/build-master/ruby --disable-gems -I$dtoa_root/lib -I$dtoa_root/build-master/.ext/common -I$dtoa_root/build-master/.ext/arm64-darwin25 -I$dtoa_root/benchmark/lib"
dtoa_zmij="zmij::$dtoa_root/build-zmij/ruby --disable-gems -I$dtoa_root/lib -I$dtoa_root/build-zmij/.ext/common -I$dtoa_root/build-zmij/.ext/arm64-darwin25 -I$dtoa_root/benchmark/lib"
dtoa_pr="pr19309::$dtoa_pr_root/build-pr19309/ruby --disable-gems -I$dtoa_pr_root/lib -I$dtoa_pr_root/build-pr19309/.ext/common -I$dtoa_pr_root/build-pr19309/.ext/arm64-darwin25 -I$dtoa_root/benchmark/lib"

if [ "${1-}" = "--g50" ]; then
  RUBY_DTOA_RESULT="$dtoa_result_dir/public_g50.json" "$dtoa_driver_ruby" \
    -Ibenchmark/benchmark-driver/lib -Ibenchmark/lib \
    benchmark/benchmark-driver/exe/benchmark-driver benchmark/dtoa_public.yml \
    --output=dtoa_json --run-duration=3 --repeat-count=7 --repeat-result=median \
    --filter='^sprintf_g50$' --executables="$dtoa_master;$dtoa_zmij;$dtoa_pr" \
    > "$dtoa_result_dir/public_g50.log" 2>&1
  "$dtoa_driver_ruby" "$dtoa_result_dir/merge_public.rb" "$dtoa_result_dir"
  exit 0
fi

if [ "${1-}" != "--resume" ]; then
RUBY_DTOA_RESULT="$dtoa_result_dir/algorithms_digits.json" "$dtoa_driver_ruby" \
  -Ibenchmark/benchmark-driver/lib -Ibenchmark/lib \
  benchmark/benchmark-driver/exe/benchmark-driver benchmark/dtoa_algorithms.yml \
  --output=dtoa_json --run-duration=0.5 --repeat-count=5 --repeat-result=median \
  --filter='_d[0-9][0-9]$' --executables="$dtoa_bench" > "$dtoa_result_dir/algorithms_digits.log" 2>&1

fi

RUBY_DTOA_RESULT="$dtoa_result_dir/algorithms_mixed.json" "$dtoa_driver_ruby" \
  -Ibenchmark/benchmark-driver/lib -Ibenchmark/lib \
  benchmark/benchmark-driver/exe/benchmark-driver benchmark/dtoa_algorithms.yml \
  --output=dtoa_json --run-duration=3 --repeat-count=5 --repeat-result=median \
  --filter='_mixed$' --executables="$dtoa_bench" > "$dtoa_result_dir/algorithms_mixed.log" 2>&1

"$dtoa_driver_ruby" "$dtoa_result_dir/merge_algorithms.rb" "$dtoa_result_dir"

RUBY_DTOA_RESULT="$dtoa_result_dir/precision.json" "$dtoa_driver_ruby" \
  -Ibenchmark/benchmark-driver/lib -Ibenchmark/lib \
  benchmark/benchmark-driver/exe/benchmark-driver benchmark/dtoa_precision.yml \
  --output=dtoa_json --run-duration=0.5 --repeat-count=5 --repeat-result=median \
  --executables="$dtoa_bench" > "$dtoa_result_dir/precision.log" 2>&1

RUBY_DTOA_RESULT="$dtoa_result_dir/public.json" "$dtoa_driver_ruby" \
  -Ibenchmark/benchmark-driver/lib -Ibenchmark/lib \
  benchmark/benchmark-driver/exe/benchmark-driver benchmark/dtoa_public.yml \
  --output=dtoa_json --run-duration=3 --repeat-count=7 --repeat-result=median \
  --executables="$dtoa_master;$dtoa_zmij;$dtoa_pr" > "$dtoa_result_dir/public.log" 2>&1

RUBY_DTOA_RESULT="$dtoa_result_dir/json.json" "$dtoa_driver_ruby" \
  -Ibenchmark/benchmark-driver/lib -Ibenchmark/lib \
  benchmark/benchmark-driver/exe/benchmark-driver benchmark/dtoa_json.yml \
  --output=dtoa_json --run-duration=1 --repeat-count=7 --repeat-result=median \
  --executables="$dtoa_master" > "$dtoa_result_dir/json.log" 2>&1
