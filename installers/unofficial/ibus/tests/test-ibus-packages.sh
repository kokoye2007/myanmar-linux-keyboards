#!/usr/bin/env bash
# Build the .deb, .rpm and Arch source tarball in a temp dir and check version
# and contents against installers/unofficial/ibus/VERSION. Installs nothing.
set -euo pipefail

ibus=$(realpath -- "$(dirname -- "$0")/..")
version=$(cat "$ibus/VERSION")
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT

fail() { echo "FAIL: $*" >&2; exit 1; }

tables=(eastern-pwo-karen sgaw-karen western-pwo-karen pao-karen shan-standard ctd)
icons=(kjp ksw pwo ctd)
want=()
for t in "${tables[@]}"; do want+=("/usr/share/ibus-table/tables/$t.db"); done
for i in "${icons[@]}"; do want+=("/usr/share/ibus-table/icons/$i.png"); done
want+=(/usr/share/ibus/component/western-pwo-context.xml
       /usr/share/myanmar-linux-keyboards/western-pwo/ibus-context/western_pwo.py)

# Every wanted path must appear in the listing (stdin) as a whole path suffix.
check_listing() {
    local label=$1 listing=$2 p
    for p in "${want[@]}"; do
        grep -qE "[ .]${p//./\\.}( |\$)" <<<"$listing" || fail "$label: missing $p"
    done
}

# --- .deb ------------------------------------------------------------------
mkdir "$tmp/deb"
( cd "$tmp/deb" && "$ibus/debian/build-deb.sh" >/dev/null )
deb=$(ls "$tmp"/deb/*.deb)
got=$(dpkg-deb -f "$deb" Version)
[ "$got" = "$version" ] || fail "deb Version $got != $version"
check_listing deb "$(dpkg-deb -c "$deb")"
for s in preinst postinst postrm; do
    dpkg-deb -I "$deb" "$s" >/dev/null 2>&1 || fail "deb missing maintainer script $s"
done
echo "deb ok ($got)"

# --- .rpm ------------------------------------------------------------------
if command -v rpmbuild >/dev/null 2>&1; then
    mkdir "$tmp/rpm"
    ( cd "$tmp/rpm" && "$ibus/rpm/build-rpm.sh" >/dev/null )
    rpmfile=$(ls "$tmp"/rpm/rpmbuild/RPMS/*/*.rpm)
    db=$tmp/rpmdb; mkdir "$db"
    got=$(rpm --dbpath "$db" -qp --qf '%{VERSION}' "$rpmfile")
    [ "$got" = "$version" ] || fail "rpm Version $got != $version"
    check_listing rpm "$(rpm --dbpath "$db" -qlp "$rpmfile" | sed 's/^/ /')"
    for s in PREIN POSTIN POSTUN; do
        rpm --dbpath "$db" -qp --qf "%{$s}" "$rpmfile" | grep -q ibus || fail "rpm missing scriptlet $s"
    done
    echo "rpm ok ($got)"
else
    echo "SKIP: rpmbuild not found, skipping RPM checks"
fi

# --- Arch source tarball ---------------------------------------------------
mkdir "$tmp/arch"
( cd "$tmp/arch" && "$ibus/arch/build-pkg.sh" --source-tarball >/dev/null )
tarball=$tmp/arch/myanmar-ibus-arch-$version.tar.gz
[ -f "$tarball" ] || fail "arch tarball not written"
listing=$(tar -tzf "$tarball")
mkdir "$tmp/arch/x"; tar -xzf "$tarball" -C "$tmp/arch/x"
pkgb=$tmp/arch/x/myanmar-ibus-arch/PKGBUILD
[ -f "$pkgb" ] || fail "tarball has no myanmar-ibus-arch/PKGBUILD"
grep -qx "pkgver=$version" "$pkgb" || fail "PKGBUILD pkgver not $version"
srcs=$(bash -c 'cd "$1" && . ./PKGBUILD && printf "%s\n" "${source[@]}" "${install:-}"' _ "$tmp/arch/x/myanmar-ibus-arch")
n=0
while IFS= read -r s; do
    [ -n "$s" ] || continue
    grep -qx "myanmar-ibus-arch/$s" <<<"$listing" || fail "tarball missing $s"
    n=$((n + 1))
done <<<"$srcs"
[ "$n" -ge 12 ] || fail "only $n PKGBUILD entries checked"
echo "arch tarball ok ($n files)"

echo 'IBus package tests passed.'
