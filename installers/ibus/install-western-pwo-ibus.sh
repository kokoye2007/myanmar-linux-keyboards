#!/usr/bin/env bash
set -euo pipefail

usage() {
    printf '%s\n' 'Usage: install-western-pwo-ibus.sh [--table | --context | --all] [--uninstall]' \
        '  --table      Direct IBus table only (requires ibus-table-createdb to build).' \
        '  --context    Contextual Python engine only.' \
        '  --all        Both engines (default).' \
        '  --uninstall  Remove the selected engines.' \
        '  --help       Show this help.' \
        'Set DESTDIR to stage the /usr/share files under a packaging root.'
}

die() { printf 'Error: %s\n' "$*" >&2; exit 1; }

mode=
uninstall=false
for arg in "$@"; do
    case $arg in
        --table|--context|--all)
            [[ -z $mode ]] || die 'Select just one installation mode.'
            mode=${arg#--} ;;
        --uninstall) uninstall=true ;;
        --help) usage; exit 0 ;;
        *) die "Unknown option: $arg (see --help)" ;;
    esac
done
mode=${mode:-all}

root=$(realpath -m -- "${DESTDIR:-/}")
share=${root%/}/usr/share
db=$share/ibus-table/tables/western-pwo-karen.db
icon=$share/ibus-table/icons/pwo.png
payload=$share/myanmar-linux-keyboards/western-pwo
engine=ibus-context/western_pwo.py
table=ibus-table/western-pwo-karen.txt
xml=western-pwo-context.xml
component=$share/ibus/component/$xml

# Don't follow a staging-tree symlink into the host during install or removal.
for dest in "$icon" "$db" "$component" "$payload/$engine" "$payload/$table"; do
    [[ $(realpath -m -- "$dest") == "$dest" ]] || die "Symlink in destination: $dest"
done

if $uninstall; then
    if [[ $mode != context ]]; then rm -f -- "$db"; fi
    if [[ $mode != table ]]; then rm -f -- "$component" "$payload/$engine" "$payload/$table"; fi
    if [[ ! -e $db && ! -e $component ]]; then rm -f -- "$icon"; fi
    exit 0
fi

repo=$(realpath -- "$(dirname -- "${BASH_SOURCE[0]}")/../..")
src=$repo/scripts/karen/western-pwo
sources=("$repo/icons/pwo.png" "$src/$table")
if [[ $mode != table ]]; then
    sources+=("$src/$engine" "$src/ibus-context/$xml")
    if [[ $root == / ]]; then
        /usr/bin/python3 -c 'import gi; gi.require_version("IBus", "1.0"); from gi.repository import IBus' || die 'Context engine requires Python 3, PyGObject and IBus introspection.'
    fi
fi
for file in "${sources[@]}"; do
    [[ -f $file && -r $file ]] || die "Missing or unreadable source: $file"
done
command -v install >/dev/null || die 'Missing install utility.'
if [[ $mode != context ]]; then
    command -v ibus-table-createdb >/dev/null || die 'Missing ibus-table-createdb.'
    tmp=$(mktemp -d)
    trap 'rm -rf -- "$tmp"' EXIT
    # Some ibus-table-createdb wrappers split arguments containing spaces.
    cp -- "$src/$table" "$tmp/western-pwo-karen.txt"
    (cd -- "$tmp" && ibus-table-createdb -n western-pwo-karen.db -s western-pwo-karen.txt)
    [[ -s $tmp/western-pwo-karen.db ]] || die 'Table compiler produced no database.'
    install -D -T -m 0644 -- "$tmp/western-pwo-karen.db" "$db"
fi
install -D -T -m 0644 -- "$repo/icons/pwo.png" "$icon"
if [[ $mode != table ]]; then
    install -D -T -m 0755 -- "$src/$engine" "$payload/$engine"
    install -D -T -m 0644 -- "$src/$table" "$payload/$table"
    install -D -T -m 0644 -- "$src/ibus-context/$xml" "$component"
fi
