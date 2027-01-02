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

PROG=authelia
PKG=ooce/application/authelia
VER=4.39.28
SUMMARY="Single sign-on and multi-factor portal"
DESC="Authelia is an authentication and authorisation server which provides "
DESC+="two-factor authentication and single sign-on for web applications"

# Upstream's prebuilt web UI, from the same release
UISHA256=2009c5f499f92179c0b4c8a3185a8bc4f3e1666d169818d382242103c09a380f

OPREFIX=$PREFIX
PREFIX+=/$PROG

set_arch 64
set_gover 1.27
# use the packaged go, not a toolchain downloaded for go.mod
export GOTOOLCHAIN=local

XFORM_ARGS="
    -DPREFIX=${PREFIX#/}
    -DOPREFIX=${OPREFIX#/}
    -DPROG=$PROG
    -DPKGROOT=$PROG
    -DUSER=$PROG -DGROUP=$PROG
"

# The git repository only has empty placeholders for the web UI, which is
# embedded in the binary at build time.
install_ui() {
    set_mirror "$GITHUB/$PROG/$PROG/releases/download"
    set_checksum sha256 $UISHA256
    BUILDDIR=public_html \
        download_source v$VER $PROG-v$VER-public_html

    logcmd $CP -r $TMPDIR/public_html $TMPDIR/$BUILDDIR/internal/server/ \
        || logerr "Failed to copy web UI"
}

build() {
    pushd $TMPDIR/$BUILDDIR >/dev/null

    typeset utils=github.com/authelia/authelia/v4/internal/utils

    logmsg "Building 64-bit"
    # cgo is needed for sqlite
    CGO_ENABLED=1 logcmd $GO build -trimpath -ldflags "-s -w \
        -X $utils.BuildTag=v$VER -X '$utils.BuildState=tagged clean'" \
        -o $PROG ./cmd/$PROG || logerr "Build failed"

    popd >/dev/null
}

install_config() {
    logcmd $MKDIR -p $DESTDIR/etc$PREFIX || logerr "mkdir failed"
    logcmd $CP $TMPDIR/$BUILDDIR/config.template.yml $DESTDIR/etc$PREFIX/ \
        || logerr "Failed to install config template"
}

init
clone_go_source $PROG $PROG v$VER
patch_source
install_ui
prep_build
build
install_go
install_config
xform files/$PROG.xml > $TMPDIR/$PROG.xml
install_smf ooce $PROG.xml
add_notes README.install
make_package
clean_up

# Vim hints
# vim:ts=4:sw=4:et:fdm=marker
