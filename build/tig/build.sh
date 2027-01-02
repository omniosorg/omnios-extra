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

# Copyright 2022 Martin Samuelsson
# Copyright 2026 OmniOS Community Edition (OmniOSce) Association.

. ../../lib/build.sh

PROG=tig
VER=2.6.1
PKG=ooce/application/tig
SUMMARY="Tig: text-mode interface for Git"
DESC="Tig is an ncurses-based text-mode interface for git. "
DESC+="It functions mainly as a Git repository browser, but can "
DESC+="also assist in staging changes for commit at chunk level "
DESC+="and act as a pager for output from various Git commands."

OPREFIX=$PREFIX
PREFIX+=/$PROG

set_arch 64
test_relver '>=' 151061 && set_clangver
set_cstandard gnu17

XFORM_ARGS="
    -DOPREFIX=${OPREFIX#/}
    -DPREFIX=${PREFIX#/}
    -DPROG=$PROG
    -DPKGROOT=$PROG
"

MAKE_INSTALL_TARGET+=" install-doc-man"

init
download_source $PROG $PROG $VER
patch_source
prep_build
build
make_package
clean_up

# Vim hints
# vim:ts=4:sw=4:et:fdm=marker
