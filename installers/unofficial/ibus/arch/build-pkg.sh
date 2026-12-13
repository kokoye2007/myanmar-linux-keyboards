#!/usr/bin/env bash
# Build the Arch package for the IBus engines.
#
#   build-pkg.sh                  run makepkg (needs base-devel), copy the package here
#   build-pkg.sh --source-tarball write myanmar-ibus-arch-<VERSION>.tar.gz here
#                                 without makepkg (for CI); top dir myanmar-ibus-arch/
#
# The source .txt tables are compiled during the build, not shipped prebuilt.
# shellcheck disable=SC2154  # PKGBUILD variables come from sourcing it
set -euo pipefail
here=$(readlink -f -- "$(dirname -- "$0")")
unofficial=$(dirname -- "$(dirname -- "$here")")             # installers/unofficial
root=$(dirname -- "$(dirname -- "$unofficial")")             # repo root
version=$(cat "$unofficial/ibus/VERSION")
outdir=$PWD

mode=build
case ${1:-} in
    --source-tarball) mode=tarball ;;
    '') : ;;
    *) echo "usage: $0 [--source-tarball]" >&2; exit 2 ;;
esac

# Every file the PKGBUILD lists in source=(), copied next to the PKGBUILD.
stage_dir() {
    local d=$1 f
    cp "$here/PKGBUILD" "$here/myanmar-ibus-unofficial.install" "$d/"
    sed -i "s/^pkgver=.*/pkgver=$version/" "$d/PKGBUILD"
    for f in \
        scripts/karen/eastern-pwo/ibus-table/eastern-pwo-karen.txt \
        scripts/karen/sgaw/ibus-table/sgaw-karen.txt \
        scripts/karen/western-pwo/ibus-table/western-pwo-karen.txt \
        scripts/karen/pa-o/ibus-table/pao-karen.txt \
        scripts/shn/ibus-table/shan-standard.txt \
        scripts/pau-cin-hau/ibus-table/ctd.txt \
        icons/kjp.png icons/ksw.png icons/pwo.png icons/ctd.png \
        scripts/karen/western-pwo/ibus-context/western_pwo.py \
        scripts/karen/western-pwo/ibus-context/western-pwo-context.xml
    do
        [ -f "$root/$f" ] || { echo "missing $root/$f" >&2; exit 1; }
        cp -- "$root/$f" "$d/"
    done
}

# Fail unless every source exists and the checksum count matches.
# pkgver, source, sha256sums and install come from the sourced PKGBUILD.
# shellcheck disable=SC1091,SC2154
verify_dir() {
    local d=$1
    (
        cd "$d"
        . ./PKGBUILD
        [ "$pkgver" = "$version" ] || { echo "pkgver $pkgver != $version" >&2; exit 1; }
        [ "${#source[@]}" -eq "${#sha256sums[@]}" ] \
            || { echo "source=${#source[@]} but sha256sums=${#sha256sums[@]}" >&2; exit 1; }
        for s in "${source[@]}"; do
            [ -f "$s" ] || { echo "PKGBUILD source missing: $s" >&2; exit 1; }
        done
        [ -z "${install:-}" ] || [ -f "$install" ] \
            || { echo "install file missing: $install" >&2; exit 1; }
    )
}

work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT

if [ "$mode" = tarball ]; then
    top=$work/myanmar-ibus-arch
    mkdir -p "$top"
    stage_dir "$top"
    verify_dir "$top"
    out=$outdir/myanmar-ibus-arch-$version.tar.gz
    tar --sort=name --owner=0 --group=0 --numeric-owner -C "$work" -czf "$out" myanmar-ibus-arch
    printf 'wrote %s\n' "$out"
    exit 0
fi

stage_dir "$work"
verify_dir "$work"
cd "$work"
makepkg --force --nodeps
cp ./*.pkg.tar.* "$outdir/"
printf 'built package(s) in %s\n' "$outdir"
