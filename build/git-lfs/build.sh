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
# Copyright 2026 RackTop Systems, Inc.

. ../../lib/build.sh

PROG=git-lfs
VER=3.8.1
PKG=ooce/developer/git-lfs
SUMMARY="Git extension for versioning large files"
DESC="Git Large File Storage (LFS) replaces large files such as audio "
DESC+="samples, videos, datasets, and graphics with text pointers inside Git, "
DESC+="while storing the file contents on a remote server."

BUILD_DEPENDS_IPS="
    ooce/text/asciidoctor
"
RUN_DEPENDS_IPS="developer/versioning/git"

set_arch 64
set_gover

# The source archive is not a git checkout; stop the Makefile from trying to
# derive these from git.
MAKE_ARGS="VERSION=v$VER GIT_LFS_SHA= VENDOR=OmniOS"
MAKE_TARGET="bin/$PROG man"

pre_configure() { false; }

make_install() {
    install_go bin/$PROG

    for s in 1 5 7; do
        logcmd $MKDIR -p $DESTDIR$PREFIX/share/man/man$s \
            || logerr "mkdir failed"
        logcmd $CP man/man$s/*.$s $DESTDIR$PREFIX/share/man/man$s/ \
            || logerr "Failed to install man$s pages"
    done

    typeset bcdir=$DESTDIR$PREFIX/share/bash-completion/completions
    logcmd $MKDIR -p $bcdir || logerr "mkdir failed"
    logcmd -p $DESTDIR$PREFIX/bin/$PROG completion bash > $bcdir/$PROG \
        || logerr "Failed to generate bash completion"
}

init
download_source $PROG v$VER
patch_source
prep_build
build -noctf
make_package
clean_up

# Vim hints
# vim:ts=4:sw=4:et:fdm=marker
