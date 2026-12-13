#!/bin/sh
# Build the Arch package.
#   build-pkg.sh                  run makepkg (needs base-devel on Arch)
#   build-pkg.sh --source-tarball write myanmar-xkb-arch-<VERSION>.tar.gz into the
#                                 current directory without makepkg (for CI)
set -eu
here=$(readlink -f -- "$(dirname -- "$0")")
root=$(dirname -- "$here")
version=$(cat "$root/VERSION")
mode=makepkg
case ${1:-} in
    '') ;;
    --source-tarball) mode=tarball ;;
    *) echo "usage: $0 [--source-tarball]" >&2; exit 2 ;;
esac
outdir=$PWD
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT

stage=$work/myanmar-xkb-arch
mkdir -p "$stage/hook"
cp "$here/PKGBUILD" "$here/myanmar-xkb-unofficial.install" "$stage/"
sed -i "s/^pkgver=.*/pkgver=$version/" "$stage/PKGBUILD"
cp "$root/lib-myanmar-xkb.sh" "$root/payload/symbols-variants.txt" \
   "$root/payload/variants.xml" "$root/payload/variants.lst" "$stage/"
cp -p "$here/hook/myanmar-xkb.hook" "$here/hook/myanmar-xkb-reapply" "$stage/hook/"

# array_items <name> <file>: quoted words of a one-line or wrapped NAME=( ... ) array.
array_items() {
    awk -v n="$1" '
        $0 ~ "^" n "=\\(" { f = 1 }
        f { print }
        f && /\)/ { exit }
    ' "$2" | grep -oE "\"[^\"]*\"|'[^']*'" | sed "s/^[\"']//; s/[\"']\$//"
}

verify_stage() {
    pkgbuild=$stage/PKGBUILD
    sources=$(array_items source "$pkgbuild")
    [ -n "$sources" ] || { echo 'PKGBUILD has no source=() entries' >&2; return 1; }
    nsrc=$(printf '%s\n' "$sources" | wc -l)
    nsum=$(array_items sha256sums "$pkgbuild" | wc -l)
    [ "$nsrc" -eq "$nsum" ] \
        || { echo "sha256sums has $nsum entries but source has $nsrc" >&2; return 1; }
    printf '%s\n' "$sources" | while IFS= read -r s; do
        [ -f "$stage/$s" ] || { echo "source entry missing from stage: $s" >&2; exit 1; }
    done || return 1
    inst=$(sed -n 's/^install=//p' "$pkgbuild" | tr -d "\"'")
    [ -z "$inst" ] || [ -f "$stage/$inst" ] \
        || { echo "install file missing from stage: $inst" >&2; return 1; }
}

verify_stage || exit 1

if [ "$mode" = tarball ]; then
    out=$outdir/myanmar-xkb-arch-$version.tar.gz
    tar -C "$work" --owner=0 --group=0 --numeric-owner -czf "$out" myanmar-xkb-arch
    printf 'built %s\n' "$out"
    exit 0
fi

cd "$stage"
makepkg --force --nodeps
cp ./*.pkg.tar.* "$outdir/"
printf 'built %s\n' "$outdir"
