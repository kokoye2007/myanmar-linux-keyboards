#!/usr/bin/env bash
# Fake-root regression for the unofficial XKB installer. Never touches the real
# XKB tree. Verifies backup, idempotency, patched output, and restore.
set -euo pipefail

repo=$(realpath -- "$(dirname -- "$0")/../../..")
installer=$repo/installers/unofficial/install-xkb-system.sh
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
root=$tmp/root
xkb=$root/usr/share/X11/xkb
backup=$root/var/backups/myanmar-xkb
mkdir -p "$xkb/symbols" "$xkb/rules"

# Synthetic installed files with the pieces the patcher targets.
cat > "$xkb/symbols/mm" <<'EOF'
partial alphanumeric_keys
xkb_symbols "shn" {
    name[Group1]= "Shan";
    key <AE01> {[          1,      exclam  ]};
    key <AE10> {[          0,  parenright  ]};
    key <AD01> {[      U1078,      UAA61,          q,       Q  ]};
};
EOF
cat > "$xkb/rules/base.xml" <<'EOF'
<layout>
  <configItem>
    <name>mm</name>
    <description>Burmese</description>
  </configItem>
  <variantList>
    <variant>
      <configItem>
        <name>shn</name>
        <description>Shan</description>
      </configItem>
    </variant>
  </variantList>
</layout>
EOF
cp "$xkb/rules/base.xml" "$xkb/rules/evdev.xml"
printf '! variant\n  shn             mm: Shan\n' > "$xkb/rules/base.lst"
cp "$xkb/rules/base.lst" "$xkb/rules/evdev.lst"

orig_mm=$(sha256sum "$xkb/symbols/mm" | awk '{print $1}')

# --- install ---
"$installer" --root "$root"

[ -f "$backup/symbols_mm.orig" ] || { echo 'missing mm backup'; exit 1; }
[ -f "$backup/rules_base.xml.orig" ] || { echo 'missing base.xml backup'; exit 1; }
[ "$(sha256sum "$backup/symbols_mm.orig" | awk '{print $1}')" = "$orig_mm" ] \
    || { echo 'backup is not the original'; exit 1; }

for v in kjp ksw pwo blk; do
    grep -q "xkb_symbols \"$v\"" "$xkb/symbols/mm" || { echo "missing variant $v"; exit 1; }
    grep -q "<name>$v</name>" "$xkb/rules/base.xml" || { echo "missing xml $v"; exit 1; }
    grep -q "<name>$v</name>" "$xkb/rules/evdev.xml" || { echo "missing evdev $v"; exit 1; }
    grep -q "  $v .*mm:" "$xkb/rules/base.lst" || { echo "missing lst $v"; exit 1; }
done

grep -q 'key <AE01> {\[ U1091, exclam \]};' "$xkb/symbols/mm" \
    || { echo 'shn digit 1 not updated'; exit 1; }
grep -q 'key <AE10> {\[ U1090, parenright \]};' "$xkb/symbols/mm" \
    || { echo 'shn digit 0 not updated'; exit 1; }
xmllint --noout "$xkb/rules/base.xml" || { echo 'base.xml invalid'; exit 1; }

# --- idempotent re-install ---
patched=$(sha256sum "$xkb/symbols/mm" | awk '{print $1}')
"$installer" --root "$root"
[ "$(sha256sum "$xkb/symbols/mm" | awk '{print $1}')" = "$patched" ] \
    || { echo 're-install changed the file'; exit 1; }
[ "$(grep -c 'xkb_symbols "kjp"' "$xkb/symbols/mm")" = 1 ] \
    || { echo 'duplicate variant added'; exit 1; }

# --- uninstall ---
"$installer" --root "$root" --uninstall
[ "$(sha256sum "$xkb/symbols/mm" | awk '{print $1}')" = "$orig_mm" ] \
    || { echo 'mm not restored'; exit 1; }
if grep -q 'xkb_symbols "kjp"' "$xkb/symbols/mm"; then
    echo 'variant still present after uninstall'; exit 1
fi

# --- uninstall twice: no backups -> actionable error ---
rm -rf -- "$backup"
if "$installer" --root "$root" --uninstall 2>/dev/null; then
    echo 'uninstall without backup should fail'; exit 1
fi

printf '%s\n' 'Unofficial installer regression passed.'
