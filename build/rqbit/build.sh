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

PROG=rqbit
VER=9.1.0
PKG=ooce/application/rqbit
SUMMARY="BitTorrent client and server"
DESC="A BitTorrent client written in Rust, with an HTTP API and a web UI"

set_arch 64

BUILD_DEPENDS_IPS="ooce/developer/rust"
RUN_DEPENDS_IPS="ooce/multimedia/mediasrv-common"

# LICENSE is the short Apache 2.0 notice, not the full licence text
SKIP_LICENCES=Apache2
SKIP_SSP_CHECK=1
# rust's std links libpthread and librt (via -lposix4/-lrt) on illumos
SKIP_RTIME_CHECK=1

# the web UI is built with npm by librqbit's build script
set_nodever
# rollup and lightningcss have no native sunos builds; patches/webui-wasm.patch
# overrides them with their WASM builds, which npm only honours without the
# lock file
export npm_config_package_lock=false

XFORM_ARGS="
    -DPREFIX=${PREFIX#/}
    -DPROG=$PROG
"

# crates.io dependencies that need illumos fixes, patched from
# patches/<crate>-<version>.patch; drop each once upstream has a fix
ILLUMOS_CRATES="
    dontfrag-1.0.1
    librqbit-dualstack-sockets-0.7.0
    mdns-sd-0.21.6
    network-interface-2.0.5
"

prep_crates() {
    pushd $TMPDIR/$BUILDDIR >/dev/null

    # mdns-sd needs socket-pktinfo 0.4.3 or later on illumos
    logcmd $CARGO update -p socket-pktinfo --precise 0.4.3 \
        || logerr "cargo update failed"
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
clone_github_source $PROG "$GITHUB/ikatson/$PROG" v$VER
append_builddir $PROG
patch_source
prep_crates
prep_build
build_rust
install_rust
strip_install
install_smf ooce $PROG.xml
make_package
clean_up

# Vim hints
# vim:ts=4:sw=4:et:fdm=marker
