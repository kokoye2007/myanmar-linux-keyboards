#!/usr/bin/env bash
# Stage the IBus engines with build-ibus.sh and assert the tree is complete.
# Does not install anything and needs no root.
set -euo pipefail

repo=$(realpath -- "$(dirname -- "$0")/../../../..")
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT

DESTDIR=$tmp/root "$repo/installers/unofficial/ibus/build-ibus.sh" >/dev/null
share=$tmp/root/usr/share

# 1. Six compiled tables.
for name in eastern-pwo-karen sgaw-karen western-pwo-karen pao-karen shan-standard ctd; do
    [ -s "$share/ibus-table/tables/$name.db" ] || { echo "missing $name.db"; exit 1; }
done

# 2. Four icons referenced by the tables.
for icon in kjp ksw pwo ctd; do
    [ -s "$share/ibus-table/icons/$icon.png" ] || { echo "missing $icon.png"; exit 1; }
done

# 3. Component XML is well-formed and points at the engine.
xml=$share/ibus/component/western-pwo-context.xml
xmllint --noout "$xml"
grep -q '<name>western-pwo-context</name>' "$xml" || { echo 'engine name missing'; exit 1; }
grep -q 'western_pwo.py' "$xml" || { echo 'exec path missing'; exit 1; }
# The <exec> program (first word) must exist in the staged tree.
exec_cmd=$(sed -n 's:.*<exec>\([^ <]*\).*:\1:p' "$xml" | head -n1)
[ -n "$exec_cmd" ] || { echo '<exec> missing'; exit 1; }
[ -f "$tmp/root$exec_cmd" ] || { echo "exec target not staged: $exec_cmd"; exit 1; }

# 4. Contextual engine and its table are present.
[ -x "$share/myanmar-linux-keyboards/western-pwo/ibus-context/western_pwo.py" ] \
    || { echo 'engine not executable'; exit 1; }
[ -s "$share/myanmar-linux-keyboards/western-pwo/ibus-table/western-pwo-karen.txt" ] \
    || { echo 'engine table missing'; exit 1; }

# 5 and 6. Metadata checks, done in Python so no sqlite3 binary is needed.
python3 - "$share/ibus-table/tables" "$share/ibus-table/icons" <<'PY'
import os
import sqlite3
import sys

tables = sys.argv[1]
icons = sys.argv[2]
expected = {
    "eastern-pwo-karen": ("EasternPwoKaren", "kjp"),
    "sgaw-karen": ("SgawKaren", "ksw"),
    "western-pwo-karen": ("WestPwoKaren", "pwo"),
    "pao-karen": ("Pa'O", "blk"),
    "shan-standard": ("Shan Standard", "shn"),
    "ctd": ("Chin (Pau Cin Hau)", "ctd"),
}
for name, (want_name, want_lang) in expected.items():
    with sqlite3.connect(f"{tables}/{name}.db") as c:
        rows = dict(c.execute("select attr, val from ime"))
    if rows.get("name") != want_name:
        sys.exit(f"{name}: name={rows.get('name')!r} want={want_name!r}")
    if want_lang not in (rows.get("languages") or ""):
        sys.exit(f"{name}: languages={rows.get('languages')!r}")

# Every ICON must be a staged icon, or the stock ibus-table icon; UUIDs unique.
seen = {}
for name in expected:
    with sqlite3.connect(f"{tables}/{name}.db") as c:
        rows = dict(c.execute("select attr, val from ime"))
    icon = rows.get("icon") or ""
    if not icon.startswith("ibus-table.") and not os.path.isfile(f"{icons}/{icon}"):
        sys.exit(f"{name}: icon {icon!r} is not staged")
    uuid = rows.get("uuid")
    if not uuid:
        sys.exit(f"{name}: no uuid")
    if uuid in seen:
        sys.exit(f"{name}: uuid {uuid} duplicates {seen[uuid]}")
    seen[uuid] = name

with sqlite3.connect(f"{tables}/shan-standard.db") as c:
    desc = dict(c.execute("select attr, val from ime")).get("description", "")
if "(OU-Shan)" not in desc:
    sys.exit(f"Shan description not updated: {desc!r}")
print("metadata ok")
PY

# 7. No collision with the XKB package: IBus must not touch symbols/ or rules/.
[ ! -e "$share/X11" ] || { echo 'IBus staged XKB paths'; exit 1; }

printf '%s\n' 'IBus staging regression passed.'
