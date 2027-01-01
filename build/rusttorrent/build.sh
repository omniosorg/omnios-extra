#!/usr/bin/bash
#
# {{{ CDDL HEADER
#
# This file and its contents are supplied under the terms of the
# Common Development and Distribution License ("CDDL"), version 1.0.
# You may only use this file in accordance with the terms of version
# 1.0 of the CDDL.
#
# A full copy of the text of the CDDL should have accompanied this
# source. A copy of the CDDL is also available via the Internet at
# http://www.illumos.org/license/CDDL.
# }}}

# Copyright 2026 OmniOS Community Edition (OmniOSce) Association.

. ../../lib/build.sh

PROG=rusttorrent
# IPS versions are numeric only, so the beta suffix lives in VERHUMAN
VER=0.2.0
VERHUMAN=$VER
PKG=ooce/application/rusttorrent
SUMMARY="BitTorrent client and server"
DESC="A BitTorrent client written in Rust, with a web UI and a "
DESC+="qBittorrent-compatible API"

set_arch 64

BUILD_DEPENDS_IPS="ooce/developer/rust"
RUN_DEPENDS_IPS="ooce/multimedia/mediasrv-common"

SKIP_SSP_CHECK=1
# rust's std links libpthread and librt (via -lposix4/-lrt) on illumos
SKIP_RTIME_CHECK=1
# sha2, zlib-rs and aws-lc check the CPU at runtime before using BMI
BMI_EXPECTED=1

# the web UI is built with npm by librtbit's build script
set_nodever
# rolldown and tailwind have no native sunos builds; this makes npm install
# their WASM builds. patches/webui-wasm.patch does the same for lightningcss.
export npm_config_cpu=wasm32

XFORM_ARGS="
    -DPREFIX=${PREFIX#/}
    -DPROG=$PROG
"

# crates.io dependencies that need illumos fixes, patched from
# patches/<crate>-<version>.patch; drop each once upstream has a fix
ILLUMOS_CRATES="
    dontfrag-1.0.2
    librqbit-dualstack-sockets-0.7.0
    network-interface-2.0.5
"

prep_crates() {
    pushd $TMPDIR/$BUILDDIR >/dev/null

    logcmd $CARGO fetch || logerr "cargo fetch failed"

    typeset crate name
    typeset -a src

    printf '\n[patch.crates-io]\n' >> Cargo.toml
    for crate in $ILLUMOS_CRATES; do
        name=${crate%-*}
        src=(${CARGO_HOME:-$HOME/.cargo}/registry/src/*/$crate)
        [ -d "${src[0]}" ] || logerr "$crate not found in the cargo registry"
        logcmd $MKDIR -p illumos-crates || logerr "mkdir failed"
        logcmd $RSYNC -a --delete ${src[0]}/ illumos-crates/$name/ \
            || logerr "copying $crate failed"
        pushd illumos-crates/$name >/dev/null
        patch_file patches $crate.patch
        popd >/dev/null
        echo "$name = { path = \"illumos-crates/$name\" }" >> Cargo.toml
    done

    popd >/dev/null
}

init
clone_github_source $PROG \
    "$GITHUB/TheDancingDeveloper-org/rustTorrent" v$VERHUMAN
append_builddir $PROG
patch_source
prep_crates
prep_build
# upstream asks for rust 1.101 but builds with 1.100; drop the flag once
# ooce/developer/rust catches up
build_rust --ignore-rust-version
install_rust rtbit
strip_install
install_smf ooce $PROG.xml
make_package
clean_up

# Vim hints
# vim:ts=4:sw=4:et:fdm=marker
