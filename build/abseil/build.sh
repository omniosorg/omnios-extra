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

PROG=abseil
VER=20260817.0
PKG=ooce/library/abseil
SUMMARY="abseil"
DESC="Collection of c++ libraries from google"

set_builddir $PROG-cpp-$VER

CONFIGURE_OPTS="
    -DCMAKE_BUILD_TYPE=Release
    -DCMAKE_CXX_STANDARD=17
    -DCMAKE_INSTALL_PREFIX=$PREFIX
    -DCMAKE_POSITION_INDEPENDENT_CODE=ON
"

CFLAGS[aarch64]+=" -mno-outline-atomics"
CXXFLAGS[aarch64]+=" -mno-outline-atomics -mtls-dialect=trad"

pre_configure() {
    typeset arch=$1

    CONFIGURE_OPTS[$arch]="-DCMAKE_INSTALL_LIBDIR=${LIBDIRS[$arch]}"
    true
}

init
download_source abseil $PROG-cpp-$VER
patch_source
prep_build cmake
build -noctf    # C++
make_package
clean_up

# Vim hints
# vim:ts=4:sw=4:et:fdm=marker
