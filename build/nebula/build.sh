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

PROG=nebula
PKG=ooce/network/nebula
# Upstream release, and the release of the illumos fork built on it
UPVER=1.12.0
FORKREL=5
# The package version: 1.12.0.5 sorts after every fork release of 1.12.0 and
# before upstream's next release
VER=$UPVER.$FORKREL
# The fork's release tag, cloned from GitHub; its Go modules are fetched
# during the build
SRCVER=$UPVER-illumos.$FORKREL
TAG=v$SRCVER
BUILDDIR=$PROG-$SRCVER
SUMMARY="Nebula"
DESC="A scalable overlay networking tool with a focus on performance, \
simplicity and security"

CONFIG=etc/${PREFIX#/}/$PROG

RUN_DEPENDS_IPS="driver/tuntap"

XFORM_ARGS+="
    -DPREFIX=${PREFIX#/}
    -DPROG=$PROG
    -DVERSION=$SRCVER
    -DSERVICE=$PKG
    -DCONFIG=$CONFIG
    -DGROUP=$PROG
"

set_arch 64
# go.mod asks for go 1.27.3
set_gover 1.27

build() {
    logmsg "Building 64-bit"

    pushd $TMPDIR/$BUILDDIR > /dev/null

    export CGO_ENABLED=0
    export GOOS=illumos
    # Build only from the modules clone_go_source fetched
    export GOPROXY=off

    for cmd in nebula nebula-cert; do
        logcmd go build -trimpath \
            -ldflags "-s -w -X main.Build=$SRCVER" \
            -o $cmd ./cmd/$cmd \
            || logerr "failed to build $cmd"
    done

    popd >/dev/null
}

init
# The illumos fork, https://github.com/extrowerk/nebula, until
# https://github.com/slackhq/nebula/pull/2037 is merged
clone_go_source $PROG extrowerk $TAG
# clone_github_source falls back to the default branch when it cannot check
# out the tag, so make sure the source is the tag
[ "`$GIT -C $TMPDIR/$BUILDDIR rev-parse HEAD`" = \
    "`$GIT -C $TMPDIR/$BUILDDIR rev-parse "refs/tags/$TAG^{commit}"`" ] \
    || logerr "the source is not $TAG"
patch_source
prep_build
build
install_go nebula
install_go nebula-cert nebula-cert
logcmd $MKDIR -p $DESTDIR/$CONFIG || logerr "mkdir $CONFIG failed"
logcmd $CP $TMPDIR/$BUILDDIR/examples/config.yml \
    $DESTDIR/$CONFIG/config.yml.sample || logerr "copying sample config failed"
xform files/$PROG.xml > $TMPDIR/network-$PROG.xml
install_smf ooce network-$PROG.xml
install_authattr
install_profattr
make_package
clean_up

# Vim hints
# vim:ts=4:sw=4:et:fdm=marker
