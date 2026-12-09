#!/bin/sh
set -eu

usage() {
    printf '%s\n' "Usage: [DESTDIR=/staging/root] $0" \
        'Install standalone XKB symbols for kjp, ksw, pwo and blk.' \
        'On X11, select a layout with e.g. setxkbmap -layout kjp.'
}

if [ "$#" -eq 1 ] && [ "$1" = --help ]; then
    usage
    exit 0
elif [ "$#" -ne 0 ]; then
    usage >&2
    exit 2
fi

src=$(dirname -- "$(realpath -- "$0")")/../../scripts/karen
dest=${DESTDIR:-}/usr/share/X11/xkb/symbols
set -- "$src/eastern-pwo/xkb/kjp" "$src/sgaw/xkb/ksw" \
    "$src/western-pwo/xkb/pwo" "$src/pa-o/xkb/blk"
for file do
    if [ ! -f "$file" ] || [ ! -r "$file" ]; then
        printf 'Missing or unreadable XKB symbols: %s\n' "$file" >&2
        exit 1
    fi
done

install -d -- "$dest"
install -m 0644 -t "$dest" -- "$@"
