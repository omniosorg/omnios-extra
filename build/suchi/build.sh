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

. ../../lib/build.sh

PROG=suchi
VER=0.8.0
PKG=ooce/application/suchi
SUMMARY="Self-hosted document archive with OCR"
DESC="Single-binary Paperless-ngx alternative. Needs qpdf, poppler-utils "
DESC+="and tesseract in PATH (e.g. from pkgsrc)."

# suchi-v$VER-ui.tar.gz, from the release's signed SHA256SUMS
UISHA256=3a95946c93dc1f96223e712327b162ceddc59a90885f33470b28db47512c3e41

set_arch 64
set_gover 1.27

PREFIX+="/$PROG"

XFORM_ARGS="
    -DPREFIX=${PREFIX#/}
    -DPROG=$PROG
    -DUSER=$PROG
    -DGROUP=$PROG
"

build() {
    pushd $TMPDIR/$BUILDDIR > /dev/null

    logmsg "Adding prebuilt UI"
    logcmd $MKDIR -p core/ui/spa/dist || logerr "mkdir failed"
    logcmd $RSYNC -a --delete $TMPDIR/$PROG-ui/ core/ui/spa/dist/ \
        || logerr "copying UI failed"
    logcmd $MAKE ui-verify || logerr "UI does not match the source"

    logmsg "Building 64-bit"
    export CGO_ENABLED=0
    logcmd $GO build -tags=embedded_ui -trimpath \
        -ldflags="-s -w -X main.version=v$VER" \
        -o $PROG ./distro/cmd/suchi || logerr "Build failed"

    popd > /dev/null
}

init
# full clone, so the tag can be checked out
clone_github_source $PROG "$GITHUB/johnnybravo-xyz/$PROG" v$VER "" 0
append_builddir $PROG

set_mirror "$GITHUB/johnnybravo-xyz/$PROG/releases/download"
set_checksum sha256 $UISHA256
BUILDDIR=$PROG-ui download_source -nodir v$VER $PROG v$VER-ui

patch_source
prep_build
build
install_go
logcmd svccfg validate $SRCDIR/files/$PROG.xml \
    || logerr "Manifest does not pass validation"
make_package
clean_up

# Vim hints
# vim:ts=4:sw=4:et:fdm=marker
