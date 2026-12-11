#!/bin/sh
# Build the source tarball and RPM into the current directory.
set -eu
here=$(readlink -f -- "$(dirname -- "$0")")
root=$(dirname -- "$here")
name=myanmar-xkb-unofficial
version=$(cat "$root/VERSION")
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT

stage=$work/$name-$version
mkdir -p "$stage/payload"
cp "$root/lib-myanmar-xkb.sh" "$stage/"
cp "$root/payload/"* "$stage/payload/"
tar -C "$work" -czf "$PWD/$name-$version.tar.gz" "$name-$version"

topdir=$PWD/rpmbuild
mkdir -p "$topdir/SOURCES" "$topdir/SPECS" "$topdir/BUILD" "$topdir/RPMS" "$topdir/SRPMS"
cp "$PWD/$name-$version.tar.gz" "$topdir/SOURCES/"
cp "$here/$name.spec" "$topdir/SPECS/"
# Unprivileged builds need a private rpm database; the system one lives in
# /var/lib/rpm and is not writable for an ordinary user or CI runner.
dbpath=$topdir/rpmdb
mkdir -p "$dbpath"
rpmbuild -bb --dbpath "$dbpath" --define "_topdir $topdir" \
    --define "pkgversion $version" "$topdir/SPECS/$name.spec"
printf 'built under %s/RPMS\n' "$topdir"
