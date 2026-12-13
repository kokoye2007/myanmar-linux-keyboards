#!/bin/sh
# Build myanmar-ibus-unofficial_<version>_all.deb into the current directory.
# Requires ibus-table-createdb (package: ibus-table).
# The version comes only from installers/unofficial/ibus/VERSION.
set -eu
here=$(readlink -f -- "$(dirname -- "$0")")
ibus_dir=$(dirname -- "$here")               # installers/unofficial/ibus
root=$(dirname -- "$ibus_dir")               # installers/unofficial
version=$(cat "$ibus_dir/VERSION")
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT

pkg=$work/pkg
mkdir -p "$pkg/DEBIAN"
cp "$here/DEBIAN/"* "$pkg/DEBIAN/"
chmod 0755 "$pkg/DEBIAN/preinst" "$pkg/DEBIAN/postinst" "$pkg/DEBIAN/postrm"
sed -i "s/^Version: .*/Version: $version/" "$pkg/DEBIAN/control"
grep -q "^Version: $version\$" "$pkg/DEBIAN/control" || { echo 'version stamp failed' >&2; exit 1; }

DESTDIR=$pkg "$root/ibus/build-ibus.sh" >/dev/null

out=$PWD/myanmar-ibus-unofficial_${version}_all.deb
dpkg-deb --root-owner-group --build "$pkg" "$out"
printf 'built %s\n' "$out"
