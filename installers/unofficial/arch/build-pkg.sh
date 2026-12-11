#!/bin/sh
# Build the Arch package. Requires base-devel (makepkg) on Arch.
set -eu
here=$(readlink -f -- "$(dirname -- "$0")")
root=$(dirname -- "$here")
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
cp "$here/PKGBUILD" "$here/myanmar-xkb-unofficial.install" "$work/"
sed -i "s/^pkgver=.*/pkgver=$(cat "$root/VERSION")/" "$work/PKGBUILD"
cp "$root/lib-myanmar-xkb.sh" "$root/payload/symbols-variants.txt" \
   "$root/payload/variants.xml" "$root/payload/variants.lst" "$work/"
mkdir -p "$work/hook"
cp "$here/hook/myanmar-xkb.hook" "$here/hook/myanmar-xkb-reapply" "$work/hook/"
cd "$work"
makepkg --force --nodeps
cp ./*.pkg.tar.* "$OLDPWD/"
printf 'built %s\n' "$OLDPWD"
