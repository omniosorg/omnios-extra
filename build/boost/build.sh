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

PROG=boost
VER=1.92.0
PKG=ooce/library/boost
SUMMARY="boost"
DESC="Widely used collection of c++ libraries"

SKIP_LICENCES=bsl

OPREFIX=$PREFIX
PREFIX+="/$PROG"

VERNAME=${VER//./_}
set_builddir ${PROG}_$VERNAME

# The static libraries may be linked into shared objects
CFLAGS+=" -fPIC"
CXXFLAGS+=" -fPIC"

# Boost.Python is not built for i386 as there is no 32-bit python.
typeset -A B2_ARCH=(
    [i386]="address-model=32 --without-python"
    [amd64]="address-model=64"
)

SKIP_BUILD_ERRCHK=1

make_clean() { :; }
make_arch() { :; }

configure_arch() {
    logmsg "--- bootstrap"
    logcmd ./bootstrap.sh --with-toolset=gcc || logerr "bootstrap failed"
}

make_install() {
    typeset arch=$1
    typeset cppflags="${CPPFLAGS[0]} ${CPPFLAGS[$arch]}"
    typeset cflags="${CFLAGS[0]} ${CFLAGS[$arch]} $cppflags"
    typeset cxxflags="${CXXFLAGS[0]} ${CXXFLAGS[$arch]} $cppflags"

    logmsg "--- b2 install"
    logcmd ./b2 -j$MJOBS \
        --prefix=$DESTDIR$PREFIX \
        --libdir=$DESTDIR$PREFIX/${LIBDIRS[$arch]} \
        link=static \
        runtime-link=static \
        cflags="$cflags" \
        cxxflags="$cxxflags" \
        ${B2_ARCH[$arch]} \
        install || logerr "--- b2 install failed"
}

init
download_source $PROG ${PROG}_$VERNAME
patch_source
prep_build
build -noctf    # C++
make_package
clean_up

# Vim hints
# vim:ts=4:sw=4:et:fdm=marker
