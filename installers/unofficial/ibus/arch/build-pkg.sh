#!/bin/sh
# Build the Arch package for the IBus engines. Requires makepkg (base-devel).
# The source .txt tables are compiled during the build, not shipped prebuilt.
set -eu
here=$(readlink -f -- "$(dirname -- "$0")")
root=$(dirname -- "$(dirname -- "$(dirname -- "$here")")")   # repo root
unofficial=$(dirname -- "$(dirname -- "$here")")             # installers/unofficial
version=$(cat "$unofficial/ibus/VERSION")

work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
cp "$here/PKGBUILD" "$work/"
sed -i "s/^pkgver=.*/pkgver=$version/" "$work/PKGBUILD"
cp "$root/scripts/karen/eastern-pwo/ibus-table/eastern-pwo-karen.txt" \
   "$root/scripts/karen/sgaw/ibus-table/sgaw-karen.txt" \
   "$root/scripts/karen/western-pwo/ibus-table/western-pwo-karen.txt" \
   "$root/scripts/karen/pa-o/ibus-table/pao-karen.txt" \
   "$root/scripts/shn/ibus-table/shan-standard.txt" \
   "$root/scripts/pau-cin-hau/ibus-table/ctd.txt" \
   "$root/icons/kjp.png" "$root/icons/ksw.png" "$root/icons/pwo.png" "$root/icons/ctd.png" \
   "$root/scripts/karen/western-pwo/ibus-context/western_pwo.py" \
   "$root/scripts/karen/western-pwo/ibus-context/western-pwo-context.xml" \
   "$work/"
cd "$work"
makepkg --force --nodeps
cp ./*.pkg.tar.* "$OLDPWD/"
printf 'built %s\n' "$OLDPWD"
