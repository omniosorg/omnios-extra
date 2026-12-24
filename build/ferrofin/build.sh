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

PROG=ferrofin
VER=1.6.1
PKG=ooce/application/ferrofin
SUMMARY="$PROG"
DESC="$PROG - a Jellyfin-compatible media server written in Rust"

# The jellyfin-web release this Ferrofin release is built and tested with:
# JELLYFIN_WEB_VERSION in Ferrofin's Dockerfile.
WEBVER=12.4

set_arch 64
SKIP_SSP_CHECK=1

BUILD_DEPENDS_IPS="
    ooce/developer/cmake
    ooce/developer/rust
    ooce/library/libjpeg-turbo
"

RUN_DEPENDS_IPS="
    ooce/multimedia/mediasrv-common
    ooce/multimedia/ffmpeg
    ooce/application/jellyfin-web
    =ooce/application/jellyfin-web@$WEBVER
"

OPREFIX=$PREFIX
PREFIX+="/$PROG"

XFORM_ARGS="
    -DPREFIX=${PREFIX#/}
    -DOPREFIX=${OPREFIX#/}
    -DPROG=$PROG
"

pre_build() {
    typeset arch=$1

    # Link the packaged libjpeg-turbo, instead of the static one that
    # Ferrofin's scripts/libjpeg-turbo.sh downloads and builds.
    export TURBOJPEG_LIB_DIR=${SYSROOT[$arch]}$OOCEOPT/${LIBDIRS[$arch]}
    export TURBOJPEG_DYNAMIC=1
    export RUSTFLAGS+=" -C link-arg=-R$OOCEOPT/${LIBDIRS[$arch]}"
}

init
clone_github_source $PROG "$GITHUB/mangoleaf/$PROG" v$VER
append_builddir $PROG
patch_source
prep_build
build_rust --locked -p $PROG-server
install_rust $PROG-server
strip_install
install_smf ooce $PROG.xml
make_package
clean_up

# Vim hints
# vim:ts=4:sw=4:et:fdm=marker
