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

PROG=audiosilo
VER=2.7.1
PKG=ooce/application/audiosilo
SUMMARY="$PROG"
DESC="$PROG - self-hosted audiobook server"

set_arch 64
set_gover
set_nodever

BUILD_DEPENDS_IPS+=" ooce/developer/rust"

RUN_DEPENDS_IPS="
    ooce/multimedia/mediasrv-common
    ooce/multimedia/ffmpeg
"

OPREFIX=$PREFIX
PREFIX+="/$PROG"

XFORM_ARGS="
    -DPREFIX=${PREFIX#/}
    -DOPREFIX=${OPREFIX#/}
    -DPROG=$PROG
"

# use the go version from set_gover, not a toolchain downloaded for go.mod
export GOTOOLCHAIN=local
# pure-Go SQLite engine, as upstream's macOS and Windows builds
export CGO_ENABLED=0
# keep the module cache writable, so a rebuild can clean it
export GOFLAGS=-modcacherw

fetch_meta() {
    pushd $TMPDIR/$BUILDDIR > /dev/null

    # audiosilo-meta's git history is about 13 GB, and go clones all of it
    # to resolve the unreleased version in go.mod; fetch just that commit
    typeset mod=github.com/kodestar/audiosilo-meta
    typeset ver=`$AWK -v m=$mod '$1 == m { print $2 }' go.mod`
    logmsg "Fetching $mod $ver"
    logcmd $CURL -sfLo meta.tar.gz https://$mod/archive/${ver##*-}.tar.gz \
        || logerr "audiosilo-meta download failed"
    logcmd $MKDIR -p _meta
    logcmd $TAR -xzf meta.tar.gz --strip-components=1 -C _meta \
        || logerr "audiosilo-meta extract failed"
    logcmd go mod edit -replace $mod=./_meta || logerr "go mod edit failed"

    popd > /dev/null
}

fetch_player() {
    pushd $TMPDIR/$BUILDDIR > /dev/null

    # the web player is not part of this source; upstream's release copies it
    # from a static image published for each version and embeds it
    typeset img=kodestar/audiosilo-web
    logmsg "Fetching web player $img:$VER"
    typeset tok=`$CURL -sf "https://ghcr.io/token?scope=repository:$img:pull" \
        | sed 's/.*"token":"\([^"]*\)".*/\1/'`
    typeset layer=`$CURL -sf -H "Authorization: Bearer $tok" \
        -H "Accept: application/vnd.docker.distribution.manifest.v2+json" \
        https://ghcr.io/v2/$img/manifests/$VER \
        | $GNUBIN/grep -o 'sha256:[0-9a-f]*' | tail -1`
    [ -n "$layer" ] || logerr "web player manifest failed"
    logcmd $CURL -sfLo player.tgz -H "Authorization: Bearer $tok" \
        https://ghcr.io/v2/$img/blobs/$layer \
        || logerr "web player download failed"
    [ "sha256:`digest -a sha256 player.tgz`" = "$layer" ] \
        || logerr "web player checksum mismatch"
    logcmd $TAR -xzf player.tgz --strip-components=1 \
        -C internal/web/player web \
        || logerr "web player extract failed"

    popd > /dev/null
}

build_admin() {
    pushd $TMPDIR/$BUILDDIR/admin-ui > /dev/null

    logmsg "Building admin console"
    logcmd npm ci --no-audit --no-fund || logerr "npm ci failed"

    # rolldown ships no illumos binding; use its WASI build, found through
    # NODE_PATH. npm crashes installing it here, so the packages pinned in
    # files/wasi/package-lock.json are fetched, verified and unpacked by hand.
    typeset rd=`node -p \
        "require('./node_modules/rolldown/package.json').version"`
    grep -q "binding-wasm32-wasi-$rd.tgz" $SRCDIR/files/wasi/package-lock.json \
        || logerr "files/wasi does not match rolldown $rd, regenerate it"
    logcmd $RM -rf $TMPDIR/wasi
    logcmd $MKDIR -p $TMPDIR/wasi
    node -e '
        const l = require(process.argv[1]).packages;
        for (const [k, v] of Object.entries(l))
            if (k) console.log(k, v.resolved, v.integrity);
    ' $SRCDIR/files/wasi/package-lock.json > $TMPDIR/wasi/list
    while read dir url sum; do
        logcmd $MKDIR -p $TMPDIR/wasi/$dir
        logcmd $CURL -sfLo $TMPDIR/wasi/pkg.tgz $url \
            || logerr "$url download failed"
        [ "sha512-`openssl dgst -sha512 -binary $TMPDIR/wasi/pkg.tgz \
            | openssl base64 -A`" = "$sum" ] || logerr "$url checksum mismatch"
        logcmd $TAR -xzf $TMPDIR/wasi/pkg.tgz --strip-components=1 \
            -C $TMPDIR/wasi/$dir || logerr "$url extract failed"
    done < $TMPDIR/wasi/list
    export NODE_PATH=$TMPDIR/wasi/node_modules

    # lightningcss has neither an illumos binding nor a WASI fallback
    typeset lc=`node -p \
        "require('./node_modules/lightningcss/package.json').version"`
    logcmd $RM -rf $TMPDIR/lightningcss
    logcmd $GIT clone --depth 1 --branch v$lc \
        $GITHUB/parcel-bundler/lightningcss $TMPDIR/lightningcss \
        || logerr "lightningcss clone failed"
    pushd $TMPDIR/lightningcss > /dev/null
    logcmd $CARGO build --release -p lightningcss_node \
        || logerr "lightningcss build failed"
    popd > /dev/null
    logcmd $CP $TMPDIR/lightningcss/target/release/liblightningcss_node.so \
        node_modules/lightningcss/lightningcss.sunos-x64.node \
        || logerr "lightningcss install failed"

    logcmd npm run build || logerr "Admin console build failed"

    popd > /dev/null
}

build() {
    pushd $TMPDIR/$BUILDDIR > /dev/null

    logmsg "Building 64-bit"
    logcmd go build -trimpath -tags embedplayer -o $PROG -ldflags "-s -w \
        -X github.com/kodestar/audiosilo-server/internal/api.Version=$VER" \
        ./cmd/audiosilo || logerr "Build failed"

    popd > /dev/null
}

init
clone_github_source audiosilo-server "$GITHUB/KodeStar/audiosilo-server" v$VER
append_builddir audiosilo-server
export GOPATH=$TMPDIR/$BUILDDIR/_deps
patch_source
prep_build
fetch_meta
fetch_player
build_admin
build
install_go
install_smf ooce $PROG.xml
make_package
clean_up

# Vim hints
# vim:ts=4:sw=4:et:fdm=marker
