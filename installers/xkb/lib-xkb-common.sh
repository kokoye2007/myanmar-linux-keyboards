#!/usr/bin/env bash
# Shared logic for the standalone XKB installers (CLI and Zenity GUI).
# Source this file; do not execute it directly.

xkb_codes=(kjp ksw pwo blk shn ctd lus)
declare -gA xkb_names=(
    [kjp]='Eastern Pwo Karen'
    [ksw]='Sgaw Karen (Kawthoolei)'
    [pwo]='Western Pwo Karen'
    [blk]="Pa'O"
    [shn]='Shan Standard'
    [ctd]='Chin (Pau Cin Hau)'
    [lus]='Mizo'
)
declare -gA xkb_sources=(
    [kjp]='karen/eastern-pwo/xkb/kjp'
    [ksw]='karen/sgaw/xkb/ksw'
    [pwo]='karen/western-pwo/xkb/pwo'
    [blk]='karen/pa-o/xkb/blk'
    [shn]='shn/xkb/shn'
    [ctd]='pau-cin-hau/xkb/ctd'
    [lus]='mizo/xkb/lus'
)
XKB_SRC=''
XKB_SYMBOLS=''

# xkb_compute_paths <script-path>  -> sets XKB_SRC and XKB_SYMBOLS.
xkb_compute_paths() {
    local script=$1 root=${DESTDIR:-}
    XKB_SRC=$(dirname -- "$(realpath -- "$script")")/../../scripts
    XKB_SYMBOLS=$root/usr/share/X11/xkb/symbols
}

xkb_valid_code() {
    [ -n "${xkb_names[$1]-}" ]
}

# xkb_dedupe <code...>  -> prints codes once, preserving order.
xkb_dedupe() {
    local code seen=''
    for code in "$@"; do
        [[ " $seen " == *" $code "* ]] && continue
        seen+=" $code"
        printf '%s\n' "$code"
    done
}

xkb_install() {
    local code file files=()
    for code in "$@"; do
        file=$XKB_SRC/${xkb_sources[$code]}
        if [ ! -f "$file" ] || [ ! -r "$file" ]; then
            printf 'Missing or unreadable XKB symbols: %s\n' "$file" >&2
            return 1
        fi
        files+=("$file")
    done
    install -d -- "$XKB_SYMBOLS"
    install -m 0644 -t "$XKB_SYMBOLS" -- "${files[@]}"
}

xkb_remove() {
    local code
    for code in "$@"; do
        rm -f -- "$XKB_SYMBOLS/$code" 2>/dev/null || true
    done
}

xkb_installed() {
    [ -f "$XKB_SYMBOLS/$1" ]
}

run_as_user() {
    if [ "$(id -u)" -eq 0 ] && [ -n "${SUDO_USER:-}" ]; then
        sudo -u "$SUDO_USER" -- "$@"
    else
        "$@"
    fi
}

xkb_desktop_available() {
    { [ -n "${DISPLAY:-}" ] || [ -n "${WAYLAND_DISPLAY:-}" ]; } \
        && command -v gsettings >/dev/null 2>&1
}

xkb_add_input_sources() {
    local current add='' code new
    current=$(run_as_user gsettings get org.gnome.desktop.input-sources sources)
    [[ -n "$current" ]] || current='[]'
    for code in "$@"; do
        [[ "$current" == *"('xkb', '$code')"* ]] || add+=", ('xkb', '$code')"
    done
    if [ -z "$add" ]; then
        printf '%s\n' 'Selected layouts are already in GNOME input sources.'
        return
    fi
    new=${current%]}${add}]
    run_as_user gsettings set org.gnome.desktop.input-sources sources "$new"
    printf 'Added to GNOME input sources: %s\n' "$*"
}

xkb_set_option() {
    local want=$1 current opts new='' opt
    current=$(run_as_user gsettings get org.gnome.desktop.input-sources xkb-options)
    current=${current#@as }
    current=${current#[}
    current=${current%]}
    IFS=',' read -r -a opts <<< "$current"
    for opt in "${opts[@]}"; do
        opt=$(printf '%s' "$opt" | tr -d " '\"")
        [ -z "$opt" ] && continue
        case "$opt" in
            grp:*_toggle) continue ;;
        esac
        new+="${new:+, }'$opt'"
    done
    new+="${new:+, }'$want'"
    run_as_user gsettings set org.gnome.desktop.input-sources xkb-options "[$new]"
}

# xkb_set_shortcut super|alt|ctrl
xkb_set_shortcut() {
    case "$1" in
        super)
            run_as_user gsettings set org.gnome.desktop.wm.keybindings switch-input-source "['<Super>space']"
            run_as_user gsettings set org.gnome.desktop.wm.keybindings switch-input-source-backward "['<Shift><Super>space']"
            printf '%s\n' 'Shortcut set: Super + Space (and Shift + Super + Space backward).'
            ;;
        alt)
            xkb_set_option grp:alt_shift_toggle
            printf '%s\n' 'Shortcut set: Alt + Shift (XKB group toggle).'
            ;;
        ctrl)
            xkb_set_option grp:ctrl_alt_toggle
            printf '%s\n' 'Shortcut set: Ctrl + Alt (XKB group toggle).'
            ;;
        *) printf 'Unknown shortcut: %s\n' "$1" >&2; return 2 ;;
    esac
}

xkb_test_layouts() {
    local code
    if ! command -v setxkbmap >/dev/null 2>&1; then
        printf '%s\n' 'setxkbmap not found; install x11-xkb-utils to test.' >&2
        return 1
    fi
    for code in "$@"; do
        if setxkbmap -layout "$code" 2>/dev/null; then
            printf 'Applied %s for testing. Revert with: setxkbmap us\n' "$code"
        else
            printf 'Could not apply %s now (common on Wayland); it will work after login.\n' "$code" >&2
        fi
    done
}
