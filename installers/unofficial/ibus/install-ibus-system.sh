#!/bin/sh
# Install the IBus engines system-wide from fetched sources.
#
# Fetches the table sources and icons, compiles the direct tables, and installs
# the contextual engine. No packages, no repository. Backs up nothing and
# overwrites any same-named table already under /usr/share/ibus-table/tables
# (a note is logged); the .deb/.rpm packages back up unowned files instead.
#
# Usage:
#   install-ibus-system.sh              # install
#   install-ibus-system.sh --uninstall  # remove the engines we installed
#   XKB_ROOT=DIR install-ibus-system.sh # stage against a fake root
#
# Env:
#   MYANMAR_XKB_REPO   owner/repo (default kokoye2007/myanmar-linux-keyboards)
#   MYANMAR_XKB_REF    git ref (default main)

set -eu

REPO=${MYANMAR_XKB_REPO:-kokoye2007/myanmar-linux-keyboards}
REF=${MYANMAR_XKB_REF:-main}
RAW="https://raw.githubusercontent.com/$REPO/$REF"

root=${XKB_ROOT:-}
share=${root%/}/usr/share
tables=$share/ibus-table/tables
icons=$share/ibus-table/icons
comp=$share/ibus/component
ctx=$share/myanmar-linux-keyboards/western-pwo

log() { printf 'myanmar-ibus: %s\n' "$*" >&2; }
die() { log "error: $*"; exit 1; }

fetch() {
    if command -v curl >/dev/null 2>&1; then
        curl -fsSL --retry 3 -o "$2" "$1"
    elif command -v wget >/dev/null 2>&1; then
        wget -qO "$2" "$1"
    else
        die "need curl or wget"
    fi
}

uninstall=false
case ${1:-} in
    --uninstall) uninstall=true ;;
    -h|--help) sed -n '2,18p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    '') : ;;
    *) die "unknown option: $1" ;;
esac

# name:repo-path pairs: the single list of shipped tables. Table names and the
# uninstall set are both derived from it.
tables_list="
eastern-pwo-karen:scripts/karen/eastern-pwo/ibus-table/eastern-pwo-karen.txt
sgaw-karen:scripts/karen/sgaw/ibus-table/sgaw-karen.txt
western-pwo-karen:scripts/karen/western-pwo/ibus-table/western-pwo-karen.txt
pao-karen:scripts/karen/pa-o/ibus-table/pao-karen.txt
shan-standard:scripts/shn/ibus-table/shan-standard.txt
ctd:scripts/pau-cin-hau/ibus-table/ctd.txt
"
# Icons we ship (Shan and Pa'O use the stock ibus-table icon).
icons_list="kjp ksw pwo ctd"

refresh_cache() {
    # Only meaningful against the real system; failure is never fatal.
    [ -z "$root" ] || return 0
    if command -v ibus >/dev/null 2>&1; then
        ibus write-cache --system >/dev/null 2>&1 || true
    fi
}

if [ "$uninstall" = true ]; then
    count=0
    for spec in $tables_list; do
        rm -f -- "$tables/${spec%%:*}.db" 2>/dev/null || true
        count=$((count + 1))
    done
    rm -f -- "$comp/western-pwo-context.xml" 2>/dev/null || true
    rm -rf -- "$ctx" 2>/dev/null || true
    # Remove icons only once none of our tables remain.
    remaining=false
    for spec in $tables_list; do
        [ ! -e "$tables/${spec%%:*}.db" ] || remaining=true
    done
    if [ "$remaining" = false ]; then
        for icon in $icons_list; do
            rm -f -- "$icons/$icon.png" 2>/dev/null || true
        done
    fi
    refresh_cache
    log "removed $count IBus tables and the contextual engine"
    log "run 'ibus restart' to drop them from the running session"
    exit 0
fi

command -v ibus-table-createdb >/dev/null 2>&1 \
    || die "missing ibus-table-createdb; install the ibus-table package first"

tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT

for spec in $tables_list; do
    name=${spec%%:*}; rel=${spec#*:}
    fetch "$RAW/$rel" "$tmp/$name.txt" || die "could not fetch $rel"
    ( cd "$tmp" && ibus-table-createdb -n "$name.db" -s "$name.txt" ) \
        || die "could not compile $name"
done

mkdir -p "$tables" "$icons" "$comp" "$ctx/ibus-context" "$ctx/ibus-table"
count=0
for spec in $tables_list; do
    name=${spec%%:*}
    if [ -e "$tables/$name.db" ]; then
        log "note: replacing existing $tables/$name.db (not backed up)"
    fi
    install -m 0644 "$tmp/$name.db" "$tables/$name.db"
    count=$((count + 1))
done

for icon in $icons_list; do
    fetch "$RAW/icons/$icon.png" "$tmp/$icon.png" || die "could not fetch $icon.png"
    install -m 0644 "$tmp/$icon.png" "$icons/$icon.png"
done

fetch "$RAW/scripts/karen/western-pwo/ibus-context/western_pwo.py" "$tmp/western_pwo.py" \
    || die "could not fetch contextual engine"
fetch "$RAW/scripts/karen/western-pwo/ibus-context/western-pwo-context.xml" "$tmp/ctx.xml" \
    || die "could not fetch component XML"
install -m 0755 "$tmp/western_pwo.py" "$ctx/ibus-context/western_pwo.py"
install -m 0644 "$tmp/western-pwo-karen.txt" "$ctx/ibus-table/western-pwo-karen.txt"
install -m 0644 "$tmp/ctx.xml" "$comp/western-pwo-context.xml"

refresh_cache
log "installed $count IBus tables and the Western Pwo contextual engine"
log "run 'ibus restart', then pick an engine (e.g. 'Shan Standard')"
