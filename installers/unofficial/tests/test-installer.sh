#!/usr/bin/env bash
# Fake-root regression for the unofficial XKB installer. Never touches the real
# XKB tree; uses hermetic fixtures. Verifies backup (incl. .lst), all payload
# variants, idempotency, atomic leftovers, restore, and optional .lst handling.
set -euo pipefail

repo=$(realpath -- "$(dirname -- "$0")/../../..")
unofficial=$repo/installers/unofficial
installer=$unofficial/install-xkb-system.sh
fixtures=$unofficial/tests/fixtures
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT

mapfile -t variants < <(awk 'NF && $1 !~ /^[!#]/ {print $1}' "$unofficial/payload/variants.lst")
[ "${#variants[@]}" = 6 ] || { echo "expected 6 payload variants, got ${#variants[@]}"; exit 1; }
files=(symbols/mm rules/base.xml rules/evdev.xml rules/base.lst rules/evdev.lst)
sha() { sha256sum "$1" | awk '{print $1}'; }

new_root() { # <dir>
    mkdir -p "$1/usr/share/X11"
    cp -a "$fixtures/xkb" "$1/usr/share/X11/xkb"
}

root=$tmp/root
xkb=$root/usr/share/X11/xkb
backup=$root/var/backups/myanmar-xkb
new_root "$root"
declare -A orig
for f in "${files[@]}"; do orig[$f]=$(sha "$xkb/$f"); done

# --- install ---
"$installer" --root "$root"

for f in "${files[@]}"; do
    b=$backup/$(tr / _ <<<"$f").orig
    [ -f "$b" ] || { echo "missing backup for $f"; exit 1; }
    [ "$(sha "$b")" = "${orig[$f]}" ] || { echo "backup of $f is not the original"; exit 1; }
    [ "$(cat "$b.sha256")" = "${orig[$f]}" ] || { echo "bad sha sidecar for $f"; exit 1; }
done

for v in "${variants[@]}"; do
    grep -q "xkb_symbols \"$v\"" "$xkb/symbols/mm" || { echo "missing symbols $v"; exit 1; }
    for r in base evdev; do
        grep -q "<name>$v</name>" "$xkb/rules/$r.xml" || { echo "missing $r.xml $v"; exit 1; }
        grep -q "^  $v  *mm:" "$xkb/rules/$r.lst" || { echo "missing $r.lst $v"; exit 1; }
    done
done
grep -q 'key <AE01> {\[ U1091, exclam \]};' "$xkb/symbols/mm" || { echo 'shn digit 1 not updated'; exit 1; }
grep -q 'key <AE10> {\[ U1090, parenright \]};' "$xkb/symbols/mm" || { echo 'shn digit 0 not updated'; exit 1; }
xmllint --noout "$xkb/rules/base.xml" "$xkb/rules/evdev.xml" || { echo 'xml invalid'; exit 1; }
# the other layout must be untouched
[ "$(grep -c '<name>kjp</name>' "$xkb/rules/base.xml")" = 1 ] || { echo 'kjp duplicated in xml'; exit 1; }
if find "$xkb" -name '*.tmp' -o -name '*myanmar-*' | grep -q .; then
    echo 'temp files left behind'; exit 1
fi

# --- idempotent re-install ---
declare -A patched
for f in "${files[@]}"; do patched[$f]=$(sha "$xkb/$f"); done
"$installer" --root "$root"
for f in "${files[@]}"; do
    [ "$(sha "$xkb/$f")" = "${patched[$f]}" ] || { echo "re-install changed $f"; exit 1; }
    [ "$(sha "$backup/$(tr / _ <<<"$f").orig")" = "${orig[$f]}" ] \
        || { echo "re-install replaced the backup of $f"; exit 1; }
done
[ "$(grep -c 'xkb_symbols "kjp"' "$xkb/symbols/mm")" = 1 ] || { echo 'duplicate variant added'; exit 1; }

# --- uninstall restores every file, .lst included ---
"$installer" --root "$root" --uninstall
for f in "${files[@]}"; do
    [ "$(sha "$xkb/$f")" = "${orig[$f]}" ] || { echo "$f not restored"; exit 1; }
done
[ ! -d "$backup" ] || { echo 'backup dir kept after uninstall'; exit 1; }

# --- uninstall again: no backups -> actionable error ---
if "$installer" --root "$root" --uninstall 2>/dev/null; then
    echo 'uninstall without backup should fail'; exit 1
fi

# --- optional .lst files absent: skipped cleanly ---
root2=$tmp/root2
new_root "$root2"
rm -f "$root2/usr/share/X11/xkb/rules/base.lst" "$root2/usr/share/X11/xkb/rules/evdev.lst"
"$installer" --root "$root2"
grep -q "xkb_symbols \"${variants[0]}\"" "$root2/usr/share/X11/xkb/symbols/mm" \
    || { echo 'install without .lst failed to patch'; exit 1; }
"$installer" --root "$root2" --uninstall
[ "$(sha "$root2/usr/share/X11/xkb/symbols/mm")" = "${orig[symbols/mm]}" ] \
    || { echo 'restore without .lst failed'; exit 1; }

# --- required file missing: install fails and changes nothing ---
root3=$tmp/root3
new_root "$root3"
rm -f "$root3/usr/share/X11/xkb/rules/evdev.xml"
if "$installer" --root "$root3" 2>/dev/null; then echo 'install with missing evdev.xml should fail'; exit 1; fi
[ "$(sha "$root3/usr/share/X11/xkb/symbols/mm")" = "${orig[symbols/mm]}" ] \
    || { echo 'failed install modified mm'; exit 1; }

# --- corrupt backup is refused at restore ---
root4=$tmp/root4
new_root "$root4"
"$installer" --root "$root4"
echo corrupt > "$root4/var/backups/myanmar-xkb/symbols_mm.orig"
if "$installer" --root "$root4" --uninstall 2>/dev/null; then echo 'corrupt backup was restored'; exit 1; fi
grep -q "xkb_symbols \"${variants[0]}\"" "$root4/usr/share/X11/xkb/symbols/mm" \
    || { echo 'live mm changed despite corrupt backup'; exit 1; }

printf '%s\n' 'Unofficial installer regression passed.'
