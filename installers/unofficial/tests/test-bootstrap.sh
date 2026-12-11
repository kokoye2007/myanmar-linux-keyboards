#!/usr/bin/env bash
# Exercise bootstrap.sh end-to-end against a local HTTP server and a fake root.
# Verifies platform detection, fetch, patch, backup, and dry-run behaviour.
set -euo pipefail

repo=$(realpath -- "$(dirname -- "$0")/../../..")
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"; [ -n "${srv:-}" ] && kill "$srv" 2>/dev/null || true' EXIT

# Serve the installer files the bootstrap would fetch from GitHub.
mkdir -p "$tmp/srv/installers/unofficial/payload"
cp "$repo/installers/unofficial/install-xkb-system.sh" \
   "$repo/installers/unofficial/lib-myanmar-xkb.sh" "$tmp/srv/installers/unofficial/"
cp "$repo/installers/unofficial/payload/"* "$tmp/srv/installers/unofficial/payload/"
# IBus stream: serve the installer and the raw sources it fetches.
mkdir -p "$tmp/srv/installers/unofficial/ibus"
cp "$repo/installers/unofficial/ibus/install-ibus-system.sh" \
   "$repo/installers/unofficial/ibus/build-ibus.sh" "$tmp/srv/installers/unofficial/ibus/"
for d in scripts icons; do cp -r "$repo/$d" "$tmp/srv/"; done
port=$(( (RANDOM % 20000) + 20000 ))
( cd "$tmp/srv" && exec python3 -m http.server "$port" >/dev/null 2>&1 ) &
srv=$!
sleep 1

sed "s|https://raw.githubusercontent.com/\$REPO/\$REF|http://127.0.0.1:$port|" \
    "$repo/installers/unofficial/bootstrap.sh" > "$tmp/bootstrap.sh"

root=$tmp/root
mkdir -p "$root/usr/share/X11/xkb/symbols" "$root/usr/share/X11/xkb/rules"
cp /usr/share/X11/xkb/symbols/mm "$root/usr/share/X11/xkb/symbols/mm"
cp /usr/share/X11/xkb/rules/base.xml /usr/share/X11/xkb/rules/evdev.xml \
   "$root/usr/share/X11/xkb/rules/"
orig=$(sha256sum "$root/usr/share/X11/xkb/symbols/mm" | awk '{print $1}')

# Dry run changes nothing.
XKB_ROOT=$root sh "$tmp/bootstrap.sh" --xkb --dry-run --yes >"$tmp/dry" 2>&1
grep -q 'mode: dry run' "$tmp/dry" || { echo 'dry run not reported'; exit 1; }
[ "$(sha256sum "$root/usr/share/X11/xkb/symbols/mm" | awk '{print $1}')" = "$orig" ] \
    || { echo 'dry run modified files'; exit 1; }

# Source install.
XKB_ROOT=$root sh "$tmp/bootstrap.sh" --xkb --source --yes >"$tmp/out" 2>&1 \
    || { cat "$tmp/out"; exit 1; }
grep -q 'distribution: ' "$tmp/out" || { echo 'no platform line'; exit 1; }
for v in kjp ksw pwo blk; do
    grep -q "xkb_symbols \"$v\"" "$root/usr/share/X11/xkb/symbols/mm" \
        || { echo "missing $v"; exit 1; }
done
[ -f "$root/var/backups/myanmar-xkb/symbols_mm.orig" ] || { echo 'no backup'; exit 1; }

# Uninstall restores.
XKB_ROOT=$root sh "$tmp/bootstrap.sh" --xkb --uninstall --yes >"$tmp/out2" 2>&1 \
    || { cat "$tmp/out2"; exit 1; }
[ "$(sha256sum "$root/usr/share/X11/xkb/symbols/mm" | awk '{print $1}')" = "$orig" ] \
    || { echo 'uninstall did not restore'; exit 1; }

printf '%s\n' 'Bootstrap regression passed.'
