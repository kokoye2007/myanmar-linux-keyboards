#!/bin/sh
# Regenerate the payload from the local xkeyboard-config checkout.
# Usage: generate-payload.sh /path/to/xkeyboard-config [commit-ish]
set -eu
# After regenerating, run tests/test-payload.sh: the installers derive the variant
# list from the first column of payload/variants.lst, so lst, xml and symbols must agree.

xkc=${1:?usage: generate-payload.sh /path/to/xkeyboard-config [commit-ish]}
ref=${2:-HEAD}
here=$(dirname -- "$(readlink -f -- "$0")")
root=$(dirname -- "$here")   # installers/unofficial

work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
git -C "$xkc" show "$ref:symbols/mm" > "$work/mm"

emit_block() {
    name=$1
    printf '// BEGIN %s\n\n' "$name"
    start=$(grep -n "xkb_symbols \"$name\"" "$work/mm" | head -1 | cut -d: -f1)
    [ -n "$start" ] || { echo "variant $name not found" >&2; exit 1; }
    # back up to the preceding 'partial' line
    pstart=$(awk -v s="$start" 'NR<s && /^partial/{l=NR} END{print l}' "$work/mm")
    end=$(awk -v s="$start" 'NR>s && /^};/{print NR; exit}' "$work/mm")
    sed -n "${pstart},${end}p" "$work/mm"
    printf '\n// END %s\n' "$name"
}

{
    emit_block kjp
    printf '\n'
    emit_block ksw
    printf '\n'
    emit_block pwo
    printf '\n'
    emit_block blk
    printf '\n'
    emit_block ctd
    printf '\n'
    emit_block lus
} > "$root/payload/symbols-variants.txt"

cat > "$root/payload/variants.xml" <<'XML'
        <variant>
          <configItem>
            <name>kjp</name>
            <!-- Keyboard indicator for Karen layouts -->
            <shortDescription>kjp</shortDescription>
            <description>Eastern Pwo Karen</description>
            <languageList>
              <iso639Id>kjp</iso639Id>
            </languageList>
          </configItem>
        </variant>
        <variant>
          <configItem>
            <name>pwo</name>
            <!-- Keyboard indicator for Karen layouts -->
            <shortDescription>pwo</shortDescription>
            <description>Western Pwo Karen</description>
            <languageList>
              <iso639Id>pwo</iso639Id>
            </languageList>
          </configItem>
        </variant>
        <variant>
          <configItem>
            <name>ksw</name>
            <!-- Keyboard indicator for Karen layouts -->
            <shortDescription>ksw</shortDescription>
            <description>S'gaw Karen</description>
            <languageList>
              <iso639Id>ksw</iso639Id>
            </languageList>
          </configItem>
        </variant>
        <variant>
          <configItem>
            <name>blk</name>
            <!-- Keyboard indicator for Pa'O layouts -->
            <shortDescription>blk</shortDescription>
            <description>Pa'O</description>
            <languageList>
              <iso639Id>blk</iso639Id>
            </languageList>
          </configItem>
        </variant>
        <variant>
          <configItem>
            <name>ctd</name>
            <!-- Keyboard indicator for Chin layouts -->
            <shortDescription>ctd</shortDescription>
            <description>Chin (Pau Cin Hau)</description>
            <languageList>
              <iso639Id>ctd</iso639Id>
            </languageList>
          </configItem>
        </variant>
        <variant>
          <configItem>
            <name>lus</name>
            <!-- Keyboard indicator for Mizo layouts -->
            <shortDescription>lus</shortDescription>
            <description>Mizo</description>
            <languageList>
              <iso639Id>lus</iso639Id>
            </languageList>
          </configItem>
        </variant>
XML

cat > "$root/payload/variants.lst" <<'LST'
  kjp             mm: Eastern Pwo Karen
  pwo             mm: Western Pwo Karen
  ksw             mm: S'gaw Karen
  blk             mm: Pa'O
  ctd             mm: Chin (Pau Cin Hau)
  lus             mm: Mizo
LST

commit=$(git -C "$xkc" rev-parse --short "$ref")
printf 'xkeyboard-config commit %s (branch %s). Payload files generated from that
commit; see installers/unofficial/PAYLOAD-SOURCE.
' \
    "$commit" "$(git -C "$xkc" rev-parse --abbrev-ref "$ref")" > "$root/PAYLOAD-SOURCE"
printf 'payload regenerated from %s\n' "$commit"
