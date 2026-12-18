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

PROG=fcgi2
VER=2.4.11
PKG=ooce/library/fcgi2
SUMMARY="FactCGI Library"
DESC="$PROG - protocol for interfacing interactive programs with a web server."

set_clangver
forgo_isaexec
set_builddir fcgi-$VER

SKIP_LICENCES=OMI

# SHELL gets overwritten with CONFIG_SHELL
export CONFIG_SHELL=$SHELL

pre_build() {
    typeset arch=$1

    LDFLAGS[$arch]+=" -Wl,-R$PREFIX/${LIBDIRS[$arch]}"
}

init
download_source $PROG fcgi $VER
patch_source
prep_build autoconf -autoreconf
build
make_package
clean_up

# Vim hints
# vim:ts=4:sw=4:et:fdm=marker
