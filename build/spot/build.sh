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

PROG=spot
VER=1.22.0
PKG=ooce/util/spot
SUMMARY="Command and script execution tool over SSH"
DESC="Agentless deployment automation tool that runs commands and scripts \
over SSH from playbooks"

set_arch amd64
# spot 1.21.0 requires Go >= 1.27 (go.mod: go 1.27.0)
set_gover 1.27

build() {
    pushd $TMPDIR/$BUILDDIR > /dev/null

    logmsg "Building $PROG"
    # pure Go, no cgo, so no C compiler is needed
    export CGO_ENABLED=0
    typeset ldflags="-X main.revision=v$VER"

    logcmd go build -ldflags "$ldflags" -o $PROG ./cmd/spot \
        || logerr "Unable to build $PROG"
    logcmd go build -ldflags "$ldflags" -o $PROG-secrets ./cmd/secrets \
        || logerr "Unable to build $PROG-secrets"

    popd > /dev/null
}

init
clone_go_source $PROG umputun v$VER
patch_source
prep_build
build
install_go $PROG
logcmd /usr/bin/install -m 0755 $TMPDIR/$BUILDDIR/$PROG-secrets \
    $DESTDIR/$PREFIX/bin/$PROG-secrets || logerr "Unable to install $PROG-secrets"
make_package
clean_up

# Vim hints
# vim:ts=4:sw=4:et:fdm=marker
