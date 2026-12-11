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

# boost is configured with bootstrap.sh, then built and installed with b2
CONFIGURE_CMD=./bootstrap.sh
CONFIGURE_OPTS="--with-toolset=gcc"
MAKE=./b2
MAKE_TARGET=install

# Boost.Python is not built for i386 as there is no 32-bit python.
typeset -A B2_ARCH=(
    [i386]="address-model=32 --without-python"
    [amd64]="address-model=64"
)

SKIP_BUILD_ERRCHK=1

pre_configure() {
    typeset arch=$1
    typeset cppflags="${CPPFLAGS[0]} ${CPPFLAGS[$arch]}"
    typeset cflags="${CFLAGS[0]} ${CFLAGS[$arch]} $cppflags"
    typeset cxxflags="${CXXFLAGS[0]} ${CXXFLAGS[$arch]} $cppflags"

    CONFIGURE_OPTS[$arch]="
        --prefix=$PREFIX
        --libdir=$PREFIX/${LIBDIRS[$arch]}
    "
    MAKE_ARGS="
        staging-prefix=$DESTDIR$PREFIX
        link=static
        runtime-link=static
        ${B2_ARCH[$arch]}
    "
    MAKE_ARGS_WS="
        cflags=\"$cflags\"
        cxxflags=\"$cxxflags\"
    "
}

make_install() { :; }

init
download_source $PROG ${PROG}_$VERNAME
patch_source
prep_build autoconf-like
build -noctf    # C++
make_package
clean_up

# Vim hints
# vim:ts=4:sw=4:et:fdm=marker
