#!/usr/bin/env bash
set -euo pipefail

usage() {
    echo "Usage: $0 <meson-build-dir> [output-deb]"
    echo "Example: $0 build"
    exit 1
}

if [[ $# -lt 1 || $# -gt 2 ]]; then
    usage
fi

builddir=$1
if [[ ! -d "$builddir" ]]; then
    echo "Error: Build directory '$builddir' does not exist." >&2
    exit 1
fi

if [[ $# -eq 2 ]]; then
    output_deb=$2
else
    output_deb=""
fi

if ! command -v meson >/dev/null 2>&1; then
    echo "Error: meson is required to build the package." >&2
    exit 1
fi

if ! command -v fakeroot >/dev/null 2>&1; then
    echo "Error: fakeroot is required to build the Debian package." >&2
    exit 1
fi

version=$(meson introspect "$builddir" --projectinfo | python3 -c 'import json,sys; print(json.load(sys.stdin)["version"])')
if [[ -z "$version" ]]; then
    echo "Error: Unable to determine project version from Meson." >&2
    exit 1
fi

arch="$(dpkg --print-architecture 2>/dev/null || true)"
if [[ -z "$arch" ]]; then
    arch="$(uname -m)"
fi

pkgdir=$(mktemp -d)
trap 'rm -rf "$pkgdir"' EXIT

meson install -C "$builddir" --destdir "$pkgdir"

mkdir -p "$pkgdir/DEBIAN"
cat > "$pkgdir/DEBIAN/control" <<EOF
Package: buffybox
Version: $version
Section: utils
Priority: optional
Architecture: $arch
Maintainer: t3gemstone <dev@t3gemstone.org>
Depends: libc6, libinput10, libudev1, libxkbcommon0, systemd
Description: Buffybox utilities for buffyboard and unl0kr.
 Buffyboard and unl0kr tools with systemd unit files.
EOF

if [[ -z "$output_deb" ]]; then
    output_deb="$builddir/buffybox_${version}_${arch}.deb"
fi

mkdir -p "$(dirname "$output_deb")"

fakeroot dpkg-deb --build "$pkgdir" "$output_deb"

echo "Created Debian package: $output_deb"
