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

PROG=jellyfin-web
VER=12.4
PKG=ooce/application/jellyfin-web
SUMMARY="Jellyfin web client"
DESC="The prebuilt Jellyfin web client, for servers that serve it, "
DESC+="such as Ferrofin"

# The client is taken prebuilt from Jellyfin's portable server release, which
# carries it in jellyfin/jellyfin-web. Jellyfin publishes no checksum file for
# that archive, so this is the sha256 of jellyfin_$VER.tar.xz itself.
JELLYFINSHA256=759565e5adb14be77fa2a057b2e518832090fba57d729e8b2061c1e7b6089b3a

PREFIX+="/$PROG"

set_builddir jellyfin
set_mirror "https://repo.jellyfin.org/files/server/portable/stable"
set_checksum sha256 $JELLYFINSHA256

install() {
    logmsg "Installing $PROG"
    logcmd $MKDIR -p $DESTDIR$PREFIX || logerr "mkdir failed"
    logcmd $RSYNC -a $TMPDIR/$BUILDDIR/$PROG/ $DESTDIR$PREFIX/ \
        || logerr "copying $PROG failed"
}

init
download_source "v$VER/any" "jellyfin_$VER"
# The portable release has no licence file; take it from the source tag.
clone_github_source src "$GITHUB/jellyfin/$PROG" v$VER
prep_build
install
make_package
clean_up

# Vim hints
# vim:ts=4:sw=4:et:fdm=marker
