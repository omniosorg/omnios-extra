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

PROG=cracklib
VER=2.10.4
PKG=ooce/library/cracklib
SUMMARY="cracklib"
DESC="CrackLib Library and Dictionaries"

OPREFIX=$PREFIX
PREFIX+="/$PROG"

set_standard XPG6

CONFIGURE_OPTS="
    --prefix=$PREFIX
    --includedir=$OPREFIX/include
    --datarootdir=$OPREFIX/share
    --disable-static
    --without-python
"
for arch in $BUILDARCH; do
    CONFIGURE_OPTS[$arch]="
        --libdir=$OPREFIX/${LIBDIRS[$arch]}
    "
done

init
download_source $PROG $PROG $VER
patch_source
prep_build autoconf -autoreconf
build
make_package
clean_up

# Vim hints
# vim:ts=4:sw=4:et:fdm=marker
