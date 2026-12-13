#!/usr/bin/env bash
# Payload consistency: variants.lst, variants.xml and symbols-variants.txt must
# describe the same set of variants, each with a real xkb_symbols block, and the
# XML must be well-formed.
set -euo pipefail

repo=$(realpath -- "$(dirname -- "$0")/../../..")
payload=$repo/installers/unofficial/payload
fail=0
err() { echo "FAIL: $*" >&2; fail=1; }

lst_names=$(awk 'NF && $1 !~ /^[!#]/ {print $1}' "$payload/variants.lst" | sort -u)
xml_names=$(sed -n 's/.*<name>\([^<]*\)<\/name>.*/\1/p' "$payload/variants.xml" | sort -u)
sym_names=$(sed -n 's/^\/\/ BEGIN \(.*\)$/\1/p' "$payload/symbols-variants.txt" | sort -u)
end_names=$(sed -n 's/^\/\/ END \(.*\)$/\1/p' "$payload/symbols-variants.txt" | sort -u)

[ -n "$lst_names" ] || err 'variants.lst is empty'
[ "$lst_names" = "$xml_names" ] || err "lst (${lst_names//$'\n'/ }) != xml (${xml_names//$'\n'/ })"
[ "$lst_names" = "$sym_names" ] || err "lst (${lst_names//$'\n'/ }) != symbols (${sym_names//$'\n'/ })"
[ "$sym_names" = "$end_names" ] || err 'BEGIN/END markers do not pair up'

for v in $sym_names; do
    block=$(sed -n "/^\/\/ BEGIN $v\$/,/^\/\/ END $v\$/p" "$payload/symbols-variants.txt")
    grep -q "^[[:space:]]*xkb_symbols \"$v\"" <<<"$block" || err "no xkb_symbols \"$v\" in its block"
done

tmp=$(mktemp)
trap 'rm -f -- "$tmp"' EXIT
{ echo '<root>'; cat "$payload/variants.xml"; echo '</root>'; } > "$tmp"
xmllint --noout "$tmp" || err 'variants.xml does not parse'

[ "$fail" = 0 ] || exit 1
printf 'Payload consistency passed (%s variants).\n' "$(wc -w <<<"$lst_names")"
