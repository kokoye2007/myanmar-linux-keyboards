#!/bin/sh
# Build myanmar-xkb-unofficial_<version>_all.deb into the current directory.
# The package installs the shared library and payload under /usr/share/myanmar-xkb
# and patches the system XKB tree in its maintainer scripts.
set -eu

here=$(readlink -f -- "$(dirname -- "$0")")
root=$(dirname -- "$here")
version=$(cat "$root/VERSION")
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT

pkg=$work/pkg
mkdir -p "$pkg/DEBIAN" "$pkg/usr/share/myanmar-xkb/payload"

cp "$here/DEBIAN/"* "$pkg/DEBIAN/"
sed -i "s/^Version: .*/Version: $version/" "$pkg/DEBIAN/control"
cp "$root/lib-myanmar-xkb.sh" "$pkg/usr/share/myanmar-xkb/"
cp "$here/maintscript.sh" "$pkg/usr/share/myanmar-xkb/debian-maintscript.sh"
cp "$root/payload/"* "$pkg/usr/share/myanmar-xkb/payload/"
chmod 755 "$pkg/DEBIAN/preinst" "$pkg/DEBIAN/postinst" \
          "$pkg/DEBIAN/prerm" "$pkg/DEBIAN/postrm"

out=$PWD/myanmar-xkb-unofficial_${version}_all.deb
dpkg-deb --root-owner-group --build "$pkg" "$out"
printf 'built %s\n' "$out"
