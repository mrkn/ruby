#!/bin/sh
# sh reproduce.sh RUBY_REPO EMPTY_WORK_DIR FROZEN_DTOA_DATA BENCHMARK_DRIVER
set -eu
: "${BASERUBY:?set BASERUBY to the path of Ruby 4.0.5}"
repo=$(cd "$1" && pwd)
work=$(cd "$2" && pwd)
data=$(cd "$3" && pwd)
driver=$4
extra=$(cd "$(dirname "$0")" && pwd)
prior=$repo/benchmark/dtoa_results/2026-12-08-pr19309-float-conversion
export DTOA_SUITE_DIR="$prior" BASERUBY
mkdir "$work/protocol"
sed 's/2e3f8713756675157591b55498d85c9eb9f02465/0970ec003bbb44b03448aac47dae4d29c6f80675/' "$prior/build-native.sh" > "$work/protocol/build-native.sh"
sed 's/911edb3bc874ee6bb071059fa9429fdf7b012694/eebe1920af217e2c2bbfb427ea8c07095ecf6a02/' "$prior/build-matched.py" > "$work/protocol/build-matched.py"
cp "$prior/matched_digits.c" "$work/protocol/"
sh "$work/protocol/build-native.sh" "$repo" "$work"
python3 "$work/protocol/build-matched.py" "$repo" "$work"
build=$work/build-switch
src=$work/src-switch
make -C "$build" -j8 enc
make -C "$build" -f ext/configure-ext.mk srcdir="$src" ext/json/exts.mk
make -C "$build/ext/json/parser"
make -C "$build/ext/json/generator"
"$BASERUBY" "$prior/run.rb" "$work" "$driver"
"$BASERUBY" "$extra/integral.rb" "$work" "$driver"
"$BASERUBY" "$prior/mixed.rb" "$work" "$data"
"$BASERUBY" "$extra/receivers.rb" "$work" "$data"
python3 "$repo/benchmark/dtoa_results/2026-12-07-common-parser/prepare.py" "$repo" "$data" "$work/oracles"
make -C "$build" -f GNUmakefile -f "$extra/digits.mk" compared-digits DIGIT_SRC="$extra/digits.c" DIGIT_OUT="$work"
arch=$(basename "$(ls -d "$build"/.ext/*-darwin*)")
"$build/ruby" --disable-gems -I"$build/.ext/$arch" -I"$src/lib" -I"$src/ext/json/lib" "$extra/digits.rb" "$work" "$data" "$work/oracles"
if [ "$#" -ge 5 ]; then
  "$BASERUBY" "$extra/paired.rb" "$work" "$5" "$data"
fi
(cd "$work" && python3 "$extra/check_routes.py")
