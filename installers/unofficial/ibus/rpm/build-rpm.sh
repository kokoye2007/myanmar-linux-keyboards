#!/bin/sh
# Build the IBus RPM into the current directory.
#
# The .db files are compiled here, on the build host, and the staged tree is
# shipped inside the source tarball. That keeps the spec's %install trivial and
# avoids needing the repository layout inside rpmbuild.
set -eu
here=$(readlink -f -- "$(dirname -- "$0")")
root=$(dirname -- "$(dirname -- "$here")")   # installers/unofficial
version=$(cat "$root/ibus/VERSION")
name=myanmar-ibus-unofficial
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT

stage=$work/$name-$version
mkdir -p "$stage"
DESTDIR=$stage "$root/ibus/build-ibus.sh" >/dev/null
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
