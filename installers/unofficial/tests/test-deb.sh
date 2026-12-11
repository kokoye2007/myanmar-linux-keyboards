#!/usr/bin/env bash
# Fake-root lifecycle test for the Debian package. Builds the .deb, extracts it,
# and drives the maintainer phases through XKB_ROOT. Never touches the system.
set -euo pipefail

repo=$(realpath -- "$(dirname -- "$0")/../../..")
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT

( cd "$tmp" && "$repo/installers/unofficial/debian/build-deb.sh" >/dev/null )

root=$tmp/root
xkb=$root/usr/share/X11/xkb
backup=$root/var/backups/myanmar-xkb
mkdir -p "$xkb/symbols" "$xkb/rules"
dpkg-deb -x "$tmp"/myanmar-xkb-unofficial_*.deb "$root"
cp /usr/share/X11/xkb/symbols/mm "$xkb/symbols/mm"
cp /usr/share/X11/xkb/rules/base.xml "$xkb/rules/base.xml"
cp /usr/share/X11/xkb/rules/evdev.xml "$xkb/rules/evdev.xml"

lib=$root/usr/share/myanmar-xkb/debian-maintscript.sh
orig=$(sha256sum "$xkb/symbols/mm" | awk '{print $1}')

phase() { XKB_ROOT=$root PHASE=$1 sh "$lib"; }

phase backup
[ -f "$backup/symbols_mm.orig" ] || { echo 'backup missing'; exit 1; }

phase patch
grep -q 'xkb_symbols "kjp"' "$xkb/symbols/mm" || { echo 'kjp missing'; exit 1; }
grep -q 'key <AE01> {\[ U1091, exclam \]};' "$xkb/symbols/mm" || { echo 'digits not updated'; exit 1; }
grep -q '<name>blk</name>' "$xkb/rules/base.xml" || { echo 'xml missing blk'; exit 1; }
xmllint --noout "$xkb/rules/base.xml" || { echo 'xml invalid'; exit 1; }

phase remove-files
[ ! -e "$xkb/symbols/mm" ] || { echo 'prerm did not remove mm'; exit 1; }

phase restore
[ "$(sha256sum "$xkb/symbols/mm" | awk '{print $1}')" = "$orig" ] || { echo 'not restored'; exit 1; }
xmllint --noout "$xkb/rules/base.xml" || { echo 'restored xml invalid'; exit 1; }

# No backup -> restore reports and does not crash.
rm -rf -- "$backup"
phase restore

printf '%s\n' 'Debian package lifecycle regression passed.'
