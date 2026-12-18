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

PROG=rrdtool
VER=1.11.0
PKG=ooce/database/rrdtool
SUMMARY="Round-Robin Database Tool"
DESC="High performance data logging and graphing system for time series data."

OPREFIX=$PREFIX
PREFIX+="/$PROG"

forgo_isaexec

XFORM_ARGS="
    -DPREFIX=${PREFIX#/}
    -DOPREFIX=${OPREFIX#/}
    -DPROG=$PROG
    -DPKGROOT=$PROG
"

CONFIGURE_OPTS="
    --with-rrd-default-font=LiberationMono-Regular
    --disable-ruby
"
CONFIGURE_OPTS[i386]+="
    --disable-perl
    --disable-python
"
CONFIGURE_OPTS[amd64]+="
    --with-tcllib=$OPREFIX/tcl/lib
"

export PYTHON

pre_configure() {
    typeset arch=$1

    LDFLAGS[$arch]+=" -Wl,-R$OPREFIX/${LIBDIRS[$arch]}"
}

init
download_source $PROG $PROG $VER
patch_source
prep_build
build
make_package
clean_up

# Vim hints
# vim:ts=4:sw=4:et:fdm=marker
