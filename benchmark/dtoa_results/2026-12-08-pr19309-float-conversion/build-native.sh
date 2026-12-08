#!/bin/sh
# macOS arm64. REPO must contain the pinned upstream and local Git objects.
set -eu
repo=$1
work=$2
: "${BASERUBY:=$(command -v ruby)}"
while read -r name rev; do
    src=$work/src-$name
    build=$work/build-$name
    mkdir "$src" "$build"
    git -C "$repo" archive -o "$work/$name.tar" "$rev"
    tar xf "$work/$name.tar" -C "$src"
    (cd "$src" && sh autogen.sh -i)
    (cd "$build" &&
        # The older configure detects the SDK's pipe2, which macOS 26 lacks.
        if [ "$name" = pr18373 ]; then export ac_cv_func_pipe2=no; fi &&
        "$src/configure" --with-baseruby="$BASERUBY" --disable-install-doc --disable-yjit \
            --disable-zjit --disable-dtrace --with-openssl-dir=/opt/homebrew/opt/openssl@3 \
            --with-libyaml-dir=/opt/homebrew/opt/libyaml --with-gmp-dir=/opt/homebrew/opt/gmp \
            'CC=clang -std=c99' ac_cv_prog_cc_c23=no ac_cv_prog_cc_c11=no &&
        make -j8 ruby)
done <<'REVISIONS'
master 488d853ac584c483d3b0782d74c521ad0569b819
pr19309 97502a2f837460d1fcfe17e642fd3a50916ae40f
pr18373 f4e0139b758c4fe67ef4cd20e1fc1c00ef6515ce
pr20557 dfb5c582b9cdb176179fe5e88989b429a4646c94
zmij 2e3f8713756675157591b55498d85c9eb9f02465
REVISIONS
