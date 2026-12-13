#!/usr/bin/env bash
# Fake-root lifecycle test for the Debian package. Builds the .deb, extracts the
# files and the real maintainer scripts, then replays dpkg's ordering with real
# $1 values against a hermetic fixture XKB tree under XKB_ROOT. Never touches
# the system.
set -euo pipefail

repo=$(realpath -- "$(dirname -- "$0")/../../..")
unofficial=$repo/installers/unofficial
fixtures=$unofficial/tests/fixtures
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT

( cd "$tmp" && "$unofficial/debian/build-deb.sh" >/dev/null )
deb=$(ls "$tmp"/myanmar-xkb-unofficial_*.deb)
pkgfiles=$tmp/pkgfiles
ctrl=$tmp/ctrl
mkdir -p "$pkgfiles"
dpkg-deb -x "$deb" "$pkgfiles"
dpkg-deb -e "$deb" "$ctrl"

mapfile -t variants < <(awk 'NF && $1 !~ /^[!#]/ {print $1}' "$unofficial/payload/variants.lst")
files=(symbols/mm rules/base.xml rules/evdev.xml rules/base.lst rules/evdev.lst)
sha() { sha256sum "$1" | awk '{print $1}'; }
fail() { echo "FAIL: $*" >&2; exit 1; }

root=$tmp/root
xkb=$root/usr/share/X11/xkb
backup=$root/var/backups/myanmar-xkb
pkgdir=$root/usr/share/myanmar-xkb
mkdir -p "$root/usr/share/X11"
cp -a "$fixtures/xkb" "$xkb"
declare -A orig
for f in "${files[@]}"; do orig[$f]=$(sha "$xkb/$f"); done

script() { # <name> <args...>: run a real maintainer script
    local name=$1; shift
    XKB_ROOT=$root sh "$ctrl/$name" "$@"
}
unpack() { rm -rf -- "$pkgdir"; cp -a "$pkgfiles/usr/." "$root/usr/"; }
dpkg_remove_files() { rm -rf -- "$pkgdir"; }  # what dpkg does between prerm and postrm

assert_patched() {
    local v r
    for v in "${variants[@]}"; do
        grep -q "xkb_symbols \"$v\"" "$xkb/symbols/mm" || fail "symbols $v missing ($1)"
        for r in base evdev; do
            grep -q "<name>$v</name>" "$xkb/rules/$r.xml" || fail "$r.xml $v missing ($1)"
            grep -q "^  $v  *mm:" "$xkb/rules/$r.lst" || fail "$r.lst $v missing ($1)"
        done
    done
    xmllint --noout "$xkb/rules/base.xml" "$xkb/rules/evdev.xml" || fail "xml invalid ($1)"
}
assert_originals() { # <label> [assoc-name]
    local f
    for f in "${files[@]}"; do
        [ -f "$xkb/$f" ] || fail "$f missing ($1)"
        [ "$(sha "$xkb/$f")" = "${orig[$f]}" ] || fail "$f not byte-identical to the original ($1)"
    done
}

# --- install: preinst install, unpack, postinst configure ---
script preinst install
unpack
script postinst configure
assert_patched install
for f in "${files[@]}"; do
    [ -f "$backup/$(tr / _ <<<"$f").orig.sha256" ] || fail "no sha sidecar for $f"
done

# --- double install is idempotent ---
declare -A patched
for f in "${files[@]}"; do patched[$f]=$(sha "$xkb/$f"); done
script preinst upgrade 1.0.4
unpack
script postinst configure 1.0.4
for f in "${files[@]}"; do
    [ "$(sha "$xkb/$f")" = "${patched[$f]}" ] || fail "second configure changed $f"
done

# --- upgrade: old prerm upgrade, unpack new, new postinst configure ---
script prerm upgrade 1.0.5
for f in "${files[@]}"; do [ -f "$xkb/$f" ] || fail "prerm upgrade deleted $f"; done
assert_patched 'after prerm upgrade'
script preinst upgrade 1.0.4
unpack
script postinst configure 1.0.4
assert_patched upgrade
for f in "${files[@]}"; do
    [ "$(sha "$backup/$(tr / _ <<<"$f").orig")" = "${orig[$f]}" ] || fail "upgrade clobbered the backup of $f"
done

# --- upgrade from a buggy old package whose prerm deleted the live files ---
rm -f "$xkb/symbols/mm" "$xkb/rules/base.xml" "$xkb/rules/evdev.xml"
script postinst configure 1.0.3
assert_patched 'heal after legacy prerm'

# --- aborted removal re-patches ---
script prerm remove
assert_originals 'prerm remove'
script postinst abort-remove
assert_patched 'abort-remove'

# --- remove: prerm remove, dpkg deletes package files, postrm remove, postrm purge ---
script prerm remove
dpkg_remove_files
[ ! -e "$pkgdir" ] || fail 'package files still present'
script postrm remove
assert_originals remove
script postrm purge
[ ! -e "$backup" ] || fail 'backup dir left after purge'
assert_originals purge

# --- distro upgrade while installed: removal restores the NEW pristine file ---
unpack; script preinst install; script postinst configure
assert_patched 'reinstall'
cp "$fixtures/xkb-new/symbols/mm" "$xkb/symbols/mm"
newsha=$(sha "$xkb/symbols/mm")
script prerm remove
dpkg_remove_files
script postrm remove
script postrm purge
[ "$(sha "$xkb/symbols/mm")" = "$newsha" ] || fail 'removal restored a stale original over the new distro file'
grep -q 'xkb_symbols "kjp"' "$xkb/symbols/mm" && fail 'variants left after removal'

# --- distro upgrade then package upgrade/re-configure refreshes the backup ---
cp -a "$fixtures/xkb/symbols/mm" "$xkb/symbols/mm"
for f in rules/base.xml rules/evdev.xml rules/base.lst rules/evdev.lst; do cp "$fixtures/xkb/$f" "$xkb/$f"; done
unpack; script postinst configure
cp "$fixtures/xkb-new/symbols/mm" "$xkb/symbols/mm"
script postinst configure
[ "$(sha "$backup/symbols_mm.orig")" = "$newsha" ] || fail 'backup not refreshed after distro replaced mm'
assert_patched 'refresh'
script prerm remove; dpkg_remove_files; script postrm remove; script postrm purge
[ "$(sha "$xkb/symbols/mm")" = "$newsha" ] || fail 'did not restore the refreshed original'

# --- corrupt backup: removal must still succeed, live files untouched ---
cp -a "$fixtures/xkb/symbols/mm" "$xkb/symbols/mm"
for f in rules/base.xml rules/evdev.xml rules/base.lst rules/evdev.lst; do cp "$fixtures/xkb/$f" "$xkb/$f"; done
unpack; script postinst configure
echo corrupt > "$backup/symbols_mm.orig"
err=$(script prerm remove 2>&1) || fail 'prerm remove must exit 0 on a corrupt backup'
grep -q 'apt-get install --reinstall xkb-data' <<<"$err" || fail 'no reinstall hint on corrupt backup'
grep -q 'xkb_symbols "kjp"' "$xkb/symbols/mm" || fail 'live mm modified despite corrupt backup'
dpkg_remove_files; script postrm remove
err=$(script postrm purge 2>&1) || fail 'postrm purge must exit 0'
[ -d "$backup" ] || fail 'purge deleted backups after a refused restore'
grep -q 'keeping' <<<"$err" || fail 'purge did not explain the kept backups'
rm -rf -- "$backup"

# --- dpkg trigger: xkb-data upgrade while installed re-applies the patch ---
cp -a "$fixtures/xkb/symbols/mm" "$xkb/symbols/mm"
for f in rules/base.xml rules/evdev.xml rules/base.lst rules/evdev.lst; do cp "$fixtures/xkb/$f" "$xkb/$f"; done
grep -q '^interest-noawait /usr/share/X11/xkb$' "$ctrl/triggers" || fail 'triggers file missing or wrong'
unpack; script postinst configure
cp "$fixtures/xkb-new/symbols/mm" "$xkb/symbols/mm"
for f in rules/base.xml rules/evdev.xml rules/base.lst rules/evdev.lst; do cp "$fixtures/xkb/$f" "$xkb/$f"; done
script postinst triggered /usr/share/X11/xkb
assert_patched 'trigger'
[ "$(sha "$backup/symbols_mm.orig")" = "$newsha" ] || fail 'trigger did not refresh the mm backup'
script prerm remove; dpkg_remove_files; script postrm remove; script postrm purge
[ "$(sha "$xkb/symbols/mm")" = "$newsha" ] || fail 'removal after trigger did not restore the new original'
[ ! -e "$backup" ] || fail 'backups left after a clean removal and purge'

# --- interrupted patch (stale patched-sha): never back up patched content ---
cp -a "$fixtures/xkb/symbols/mm" "$xkb/symbols/mm"
for f in rules/base.xml rules/evdev.xml rules/base.lst rules/evdev.lst; do cp "$fixtures/xkb/$f" "$xkb/$f"; done
unpack; script postinst configure
printf '0%.0s' $(seq 64) > "$backup/symbols_mm.orig.patched.sha256"
script postinst configure
grep -q 'xkb_symbols "kjp"' "$backup/symbols_mm.orig" && fail 'stale sidecar let patched content overwrite the backup'
script prerm remove; dpkg_remove_files; script postrm remove; script postrm purge
[ "$(sha "$xkb/symbols/mm")" = "${orig[symbols/mm]}" ] || fail 'restore after stale sidecar did not return the original'

# --- optional .lst files absent: install and removal succeed ---
rm -rf -- "$root"; mkdir -p "$root/usr/share/X11"
cp -a "$fixtures/xkb" "$xkb"; rm -f "$xkb/rules/base.lst" "$xkb/rules/evdev.lst"
unpack; script postinst configure
grep -q "xkb_symbols \"${variants[0]}\"" "$xkb/symbols/mm" || fail 'no patch without .lst'
script prerm remove
[ "$(sha "$xkb/symbols/mm")" = "${orig[symbols/mm]}" ] || fail 'restore without .lst'

# --- postrm never sources the library ---
if grep -q 'lib-myanmar-xkb' "$ctrl/postrm" "$ctrl/preinst"; then fail 'postrm/preinst reference the library'; fi

printf '%s\n' 'Debian package lifecycle regression passed.'
