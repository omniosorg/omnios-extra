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

PROG=389-ds-base
VER=3.3.1
PKG=ooce/network/389-ds-base
SUMMARY="Enterprise-class LDAP Server"
DESC="Enterprise-class LDAP Server"

set_arch 64

XFORM_ARGS="
    -DPREFIX=${PREFIX#/}
    -DPROG=$PROG
    -DVER=$VER
"

BUILD_DEPENDS_IPS+="
    ooce/library/security/libsasl2
    library/nspr
    system/library/mozilla-nss
    service/security/kerberos-5
    ooce/library/openldap
    system/management/snmp/net-snmp
    library/pcre2
    library/cracklib
    ooce/database/lmdb
    ooce/library/icu4c
    ooce/developer/rust
"

# The packaged Makefile.in will install the final binary into
# $(prefix)$(sbindir) so override the fully-qualified --sbindir that comes
# in from the framework. configure does check if the argument is fully
# qualified hence the leading /
CONFIGURE_OPTS="
    --with-localrundir=/var/run
    --localstatedir=/var/opt/ooce
    --enable-debug
    --disable-dependency-tracking
"

# configure does not properly use pkg-config for these.
CFLAGS+=" -I$PREFIX/include"
LDFLAGS[amd64]+=" -L$PREFIX/lib/amd64 -R$PREFIX/lib/amd64 -lsocket"

pre_configure() {
    ./autogen.sh
}

init
download_source $PROG $VER
patch_source
prep_build
build
strip_install
install_smf application $PROG.xml
make_package
clean_up

# Vim hints
# vim:ts=4:sw=4:et:fdm=marker
