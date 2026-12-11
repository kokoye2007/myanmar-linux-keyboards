#!/bin/sh
# Build myanmar-ibus-unofficial_<version>_all.deb into the current directory.
# Requires ibus-table-createdb (package: ibus-table).
set -eu
here=$(readlink -f -- "$(dirname -- "$0")")
root=$(dirname -- "$(dirname -- "$here")")   # installers/unofficial
version=$(cat "$root/VERSION")
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT

pkg=$work/pkg
mkdir -p "$pkg/DEBIAN"
cp "$here/DEBIAN/"* "$pkg/DEBIAN/"
sed -i "s/^Version: .*/Version: $version/" "$pkg/DEBIAN/control"

DESTDIR=$pkg "$root/ibus/build-ibus.sh" >/dev/null

out=$PWD/myanmar-ibus-unofficial_${version}_all.deb
dpkg-deb --root-owner-group --build "$pkg" "$out"
printf 'built %s\n' "$out"
