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

PROG=syncthing
PKG=ooce/system/syncthing
VER=2.2.0
SUMMARY="$PROG"
DESC="Syncthing - a continuous file synchronization program."

OPREFIX=$PREFIX
PREFIX+=/$PROG

set_arch 64
set_gover

XFORM_ARGS="
    -DPREFIX=${PREFIX#/}
    -DOPREFIX=${OPREFIX#/}
    -DPROG=$PROG
    -DPKGROOT=$PROG
"

build() {
    pushd $TMPDIR/$BUILDDIR >/dev/null

    logmsg "Building 64-bit"
    BUILD_USER=build BUILD_HOST=omnios logcmd go run build.go \
        || logerr "Build failed"

    popd >/dev/null

    for f in stdiscosrv strelaysrv $PROG; do
        install_go bin/$f $f
    done

    for s in 1 5 7; do
        logcmd $MKDIR -p $DESTDIR/$PREFIX/share/man/man$s \
            || logerr "failed to create man dir"

        logcmd $CP $TMPDIR/$BUILDDIR/man/*.$s \
            $DESTDIR/$PREFIX/share/man/man$s/ || logerr "cp man failed"
    done
}

init
clone_go_source $PROG $PROG v$VER
patch_source
prep_build
build
xform files/$PROG-template.xml > $TMPDIR/$PROG.xml
install_smf ooce $PROG.xml
make_package
clean_up

# Vim hints
# vim:ts=4:sw=4:et:fdm=marker
