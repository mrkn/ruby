#!/bin/sh
# sh build.sh REPOSITORY WORK_DIR {gay|schubfach|pr18373|fpfmt|zmij|fpconv|native-*} [configure options...]
set -eu
repo=$(cd "$1" && pwd)
work=$(cd "$2" && pwd)
name=$3
shift 3
here=$(cd "$(dirname "$0")" && pwd)
base=86ff446e403d112211e268848875e851044ab21f
zmij=65150b8c00e1027762e8762b44251fb95b677e69
stack_formatter=db0574681652ca5a7423ea6ef7df1b22b2e136b5
parser_integration=dab24cf1b4bb19a30f60cd67a1f9a974bc112438
schubfach=97502a2f837460d1fcfe17e642fd3a50916ae40f
pr18373=f4e0139b758c4fe67ef4cd20e1fc1c00ef6515ce
fpfmt=d183101cce72a095f0151d314754af7348e0a960
src=$work/src-$name
build=$work/build-$name
case $name in
    gay|schubfach|pr18373|fpfmt) revision=$base ;;
    zmij) revision=$zmij ;;
    fpconv) revision=33a2d2f8cd6271f20890928ecdb7cd163d765bff ;;
    native-master) revision=$base ;;
    native-pr19309) revision=$schubfach ;;
    native-pr18373) revision=$pr18373; export ac_cv_func_pipe2=no ;;
    native-pr20557) revision=$fpfmt ;;
    native-zmij) revision=$zmij ;;
    *) echo "unknown build: $name" >&2; exit 1 ;;
esac
mkdir "$src" "$build"
git -C "$repo" archive -o "$work/$name.tar" "$revision"
tar xf "$work/$name.tar" -C "$src"
cd "$src"
export GIT_CEILING_DIRECTORIES="$work"

apply_changes() {
    old=$1 new=$2
    shift 2
    git -C "$repo" diff --no-ext-diff --binary "$old" "$new" -- "$@" > "$build/change.patch"
    git apply "$build/change.patch"
}

case $name in
    schubfach)
        # This PR predates #20561's stack formatter.
        apply_changes "$stack_formatter" "$stack_formatter^" numeric.c
        apply_changes 1e71e987c206d5d77bf37e883aaa6262747b2458 "$schubfach" \
            common.mk depend float_conv.c float_conv_table.h internal/float_conv.h \
            numeric.c marshal.c tool/mk_float_conv_table.rb
        ;;
    fpfmt)
        apply_changes e8415313f5b5fe9aeb9eb11d010b19a374d3173e "$fpfmt" \
            fpfmt.c fpfmt_pow10.h internal/util.h marshal.c numeric.c util.c \
            vsnprintf.c tool/gen-fpfmt-pow10.rb
        ;;
    pr18373)
        apply_changes f7f375748850a908fb06dc185c7e62afad89cd9c "$pr18373" \
            missing/fpfmt.c missing/pow10.h util.c
        ;;
esac

# The common parser is the production #20557 parser already used by Żmij.
# #18373 supplies an allocator-compatible dtoa and needs no Marshal changes.
case $name in
    gay|schubfach|pr18373|fpfmt)
        for file in missing/strtod_uscale.c missing/fpfmt_pow10.h; do
            git -C "$repo" show "$zmij:$file" > "$file"
        done
        ;;
esac
case $name in
    gay|schubfach) apply_changes "$parser_integration^" "$parser_integration" missing/dtoa.c util.c ;;
    pr18373|fpfmt) git apply --unidiff-zero "$here/shared-strtod.patch" ;;
esac

sh autogen.sh -i
cd "$build"
"$src/configure" --with-baseruby="${BASERUBY:-$(command -v ruby)}" \
    --disable-install-doc --disable-yjit --disable-zjit --disable-dtrace \
    "$@" 'CC=clang -std=c99' ac_cv_prog_cc_c23=no ac_cv_prog_cc_c11=no
make -j"${JOBS:-8}" ruby
if [ "$name" = fpconv ]; then
    make -j"${JOBS:-8}" ext/configure-ext.mk HAVE_BASERUBY=no
    make -f ext/configure-ext.mk srcdir="$src" ext/-test-/exts.mk
    make -j"${JOBS:-8}" -C ext/-test-/float
fi
