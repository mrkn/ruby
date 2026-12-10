#!/bin/sh
# sh build.sh REPOSITORY WORK_DIR {gay|schubfach|pr18373|fpfmt|zmij|fpconv|native-*} [configure options...]
set -eu
repo=$(cd "$1" && pwd)
work=$(cd "$2" && pwd)
name=$3
shift 3
here=$(cd "$(dirname "$0")" && pwd)
base=5ed82456e0ed78c23911a476b886ef061f2f2a97
zmij=0276b079d6fcc16e2a9292d0afcfa4ebcfbabc4c
stack_formatter=db0574681652ca5a7423ea6ef7df1b22b2e136b5
parser=e7d56f364c
schubfach=97502a2f837460d1fcfe17e642fd3a50916ae40f
pr18373=f4e0139b758c4fe67ef4cd20e1fc1c00ef6515ce
fpfmt=dfb5c582b9cdb176179fe5e88989b429a4646c94
src=$work/src-$name
build=$work/build-$name
case $name in
    gay|schubfach|pr18373|fpfmt) revision=$base ;;
    zmij) revision=$zmij ;;
    fpconv) revision=4ebb8e1803e94f1ea274d289c2988516d01433cf ;;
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

# Both PRs replace Float#to_s. Undo #20561's change to that method before
# applying the original PR diff to the shared base.
case $name in
    schubfach|fpfmt) apply_changes "$stack_formatter" "$stack_formatter^" numeric.c ;;
esac

case $name in
    schubfach)
        apply_changes 1e71e987c206d5d77bf37e883aaa6262747b2458 "$schubfach" \
            common.mk depend float_conv.c float_conv_table.h internal/float_conv.h \
            numeric.c marshal.c tool/mk_float_conv_table.rb
        ;;
    fpfmt)
        apply_changes 9e7be751113d7486b00b18200ea1046ef59adc9c "$fpfmt" \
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
    gay|schubfach)
        apply_changes "$parser^" "$parser" \
            missing/dtoa.c missing/strtod_uscale.c missing/fpfmt_pow10.h util.c
        ;;
    pr18373|fpfmt)
        apply_changes "$parser^" "$parser" missing/strtod_uscale.c missing/fpfmt_pow10.h
        git apply --unidiff-zero "$here/shared-strtod.patch"
        ;;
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
