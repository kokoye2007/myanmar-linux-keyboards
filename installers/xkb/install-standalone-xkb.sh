#!/bin/sh
set -eu

usage() {
    printf '%s\n' \
        "Usage: [DESTDIR=/staging/root] $0 [--uninstall]" \
        'Install standalone XKB symbols for kjp, ksw, pwo and blk.' \
        'X11: setxkbmap -layout kjp' \
        'Wayland: use a session with access to the system XKB data.'
}

uninstall=false
case "${1-}" in
    --help) usage; exit 0 ;;
    --uninstall) uninstall=true ;;
    '') ;;
    *) usage >&2; exit 2 ;;
esac
[ "$#" -le 1 ] || { usage >&2; exit 2; }

root=${DESTDIR:-}
symbols=$root/usr/share/X11/xkb/symbols
rules=$root/usr/share/X11/xkb/rules
src=$(dirname -- "$(realpath -- "$0")")/../../scripts/karen
files="$src/eastern-pwo/xkb/kjp $src/sgaw/xkb/ksw
$src/western-pwo/xkb/pwo $src/pa-o/xkb/blk"

if [ "$uninstall" = true ]; then
    for code in kjp ksw pwo blk; do
        rm -f -- "$symbols/$code"
    done
    printf '%s\n' 'Removed standalone XKB symbols: kjp ksw pwo blk'
    exit 0
fi

for file in $files; do
    if [ ! -f "$file" ] || [ ! -r "$file" ]; then
        printf 'Missing or unreadable XKB symbols: %s\n' "$file" >&2
        exit 1
    fi
done

install -d -- "$symbols"
install -m 0644 -t "$symbols" -- $files
printf '%s\n' 'Installed standalone XKB symbols: kjp ksw pwo blk'

if [ -f "$rules/evdev.xml" ]; then
    printf '%s\n' \
        'Layouts are not registered in evdev.xml.' \
        'Select them directly with setxkbmap -layout kjp, -layout ksw,' \
        '-layout pwo, or -layout blk. Desktop pickers may not list them.'
fi
