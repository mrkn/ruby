#!/bin/sh
set -eu
cd "$(dirname "$0")/../../.."
dtoa_root=$(pwd)
dtoa_result_dir="$dtoa_root/benchmark/dtoa_results/2026-11-10-paths"
dtoa_driver_ruby=${RUBY_DTOA_DRIVER_RUBY-/Users/mrkn/.rbenv/versions/4.0.5/bin/ruby}
export LC_ALL=C
unset RUBYOPT RUBYLIB RUBY_DTOA_INCLUDE_FUSED

RUBY_DTOA_RESULT="$dtoa_result_dir/same_binary.json" "$dtoa_driver_ruby" \
  -Ibenchmark/benchmark-driver/lib -Ibenchmark/lib \
  benchmark/benchmark-driver/exe/benchmark-driver benchmark/dtoa_paths.yml \
  --output=dtoa_json --repeat-count=7 --repeat-result=median \
  --executables="bench::$dtoa_root/build-benchmark/ruby --disable-gems -I$dtoa_root/lib -I$dtoa_root/build-benchmark/.ext/common -I$dtoa_root/build-benchmark/.ext/arm64-darwin25 -I$dtoa_root/benchmark/lib" \
  > "$dtoa_result_dir/same_binary.log" 2>&1

RUBY_DTOA_PAIRED_RESULT="$dtoa_result_dir/paired.json" \
  build-benchmark/ruby --disable-gems -Ilib -Ibuild-benchmark/.ext/common \
  -Ibuild-benchmark/.ext/arm64-darwin25 -Ibenchmark/lib \
  benchmark/dtoa_paths_paired.rb 12 4 > "$dtoa_result_dir/paired.log" 2>&1
