#!/bin/sh
# Stage the IBus engines into $DESTDIR (default: a temp dir) and print it.
# Used by the package builds and by tests. Requires ibus-table-createdb for the
# direct tables; the contextual engine is a plain Python file plus component XML.
#
# Layout of the staged tree:
#   /usr/share/ibus-table/tables/*.db      compiled direct tables
#   /usr/share/ibus-table/icons/*.png      icons referenced by the tables
#   /usr/share/ibus/component/*.xml        contextual engine registration
#   /usr/share/myanmar-linux-keyboards/…   contextual engine sources
set -eu

root=$(readlink -f -- "$(dirname -- "$0")/../../..")
dest=${DESTDIR:-}
[ -n "$dest" ] || { echo 'set DESTDIR to a staging directory' >&2; exit 2; }
share=$dest/usr/share
tables=$share/ibus-table/tables
icons=$share/ibus-table/icons
comp=$share/ibus/component
ctx=$share/myanmar-linux-keyboards/western-pwo

command -v ibus-table-createdb >/dev/null 2>&1 || {
    echo 'missing ibus-table-createdb (install ibus-table)' >&2; exit 1; }

mkdir -p "$tables" "$icons" "$comp" "$ctx/ibus-context" "$ctx/ibus-table"
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT

# name:source pairs for the direct tables.
for spec in \
    eastern-pwo-karen:scripts/karen/eastern-pwo/ibus-table/eastern-pwo-karen.txt \
    sgaw-karen:scripts/karen/sgaw/ibus-table/sgaw-karen.txt \
    western-pwo-karen:scripts/karen/western-pwo/ibus-table/western-pwo-karen.txt \
    pao-karen:scripts/karen/pa-o/ibus-table/pao-karen.txt \
    shan-standard:scripts/shn/ibus-table/shan-standard.txt \
    ctd:scripts/pau-cin-hau/ibus-table/ctd.txt
do
    name=${spec%%:*}; src=$root/${spec#*:}
    [ -f "$src" ] || { echo "missing $src" >&2; exit 1; }
    cp -- "$src" "$work/$name.txt"
    ( cd "$work" && ibus-table-createdb -n "$name.db" -s "$name.txt" )
    [ -s "$work/$name.db" ] || { echo "compiler produced no $name.db" >&2; exit 1; }
    install -m 0644 "$work/$name.db" "$tables/$name.db"
done

# Icons referenced by the tables (Shan and Pa'O use the stock icon).
for icon in kjp ksw pwo ctd; do
    install -m 0644 "$root/icons/$icon.png" "$icons/$icon.png"
done

# Western Pwo contextual engine.
install -m 0755 "$root/scripts/karen/western-pwo/ibus-context/western_pwo.py" "$ctx/ibus-context/western_pwo.py"
install -m 0644 "$root/scripts/karen/western-pwo/ibus-table/western-pwo-karen.txt" "$ctx/ibus-table/western-pwo-karen.txt"
install -m 0644 "$root/scripts/karen/western-pwo/ibus-context/western-pwo-context.xml" "$comp/western-pwo-context.xml"

printf 'staged IBus engines under %s\n' "$dest"
