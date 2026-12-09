#!/usr/bin/env bash
set -euo pipefail

# Install standalone Karen and Pa'O XKB layouts.
# Usage:
#   sudo ./install-standalone-xkb.sh                # interactive selection
#   sudo ./install-standalone-xkb.sh ksw            # install one layout
#   sudo ./install-standalone-xkb.sh kjp pwo blk    # install several
#   sudo ./install-standalone-xkb.sh --all          # install all four
#   sudo ./install-standalone-xkb.sh --uninstall [code...]
#
# Options:
#   --desktop          Add installed layouts to the current GNOME input sources.
#   --shortcut NAME    Set switch shortcut: super/alt/ctrl/custom.
#   --test             Temporarily apply a selected layout with setxkbmap.
#   --no-interactive   Install without prompting.
#
# DESTDIR=/staging/root stages the symbol files for packaging tests.

codes=(kjp ksw pwo blk)
declare -A names=(
    [kjp]='Eastern Pwo Karen'
    [ksw]='Sgaw Karen (Kawthoolei)'
    [pwo]='Western Pwo Karen'
    [blk]="Pa'O"
)
declare -A sources=(
    [kjp]='eastern-pwo/xkb/kjp'
    [ksw]='sgaw/xkb/ksw'
    [pwo]='western-pwo/xkb/pwo'
    [blk]='pa-o/xkb/blk'
)

usage() {
    cat <<'EOF'
Usage:
  sudo ./install-standalone-xkb.sh                # interactive selection
  sudo ./install-standalone-xkb.sh ksw            # install one layout
  sudo ./install-standalone-xkb.sh kjp pwo blk    # install several
  sudo ./install-standalone-xkb.sh --all          # install all four
  sudo ./install-standalone-xkb.sh --uninstall [code...]

Options:
  --desktop          Add installed layouts to the current GNOME input sources.
  --shortcut NAME    Switch shortcut: super, alt, ctrl or custom.
  --test             Temporarily apply a selected layout with setxkbmap.
  --no-interactive   Install the named layouts without prompting.

Layouts: kjp, ksw, pwo, blk
DESTDIR=/staging/root stages the symbol files for packaging tests.
EOF
}

select_codes=()
uninstall=false
desktop=false
shortcut=''
test_now=false
interactive=true

while [ "$#" -gt 0 ]; do
    case "$1" in
        --help|-h) usage; exit 0 ;;
        --all) select_codes=("${codes[@]}") ;;
        --uninstall) uninstall=true ;;
        --desktop) desktop=true ;;
        --test) test_now=true ;;
        --shortcut) shift; shortcut=${1:?missing shortcut value} ;;
        --shortcut=*) shortcut=${1#*=} ;;
        --no-interactive) interactive=false ;;
        -*)
            printf 'Unknown option: %s\n' "$1" >&2
            usage >&2
            exit 2
            ;;
        *)
            if [[ -z "${names[$1]-}" ]]; then
                printf 'Unknown layout code: %s\n' "$1" >&2
                exit 2
            fi
            select_codes+=("$1")
            ;;
    esac
    shift
done

root=${DESTDIR:-}
symbols=$root/usr/share/X11/xkb/symbols
src=$(dirname -- "$(realpath -- "$0")")/../../scripts/karen

if $uninstall && [ "${#select_codes[@]}" -eq 0 ]; then
    select_codes=("${codes[@]}")
fi

if [ "${#select_codes[@]}" -eq 0 ]; then
    if ! $interactive; then
        printf '%s\n' 'No layout selected. Use a code, --all, or run interactively.' >&2
        usage >&2
        exit 2
    fi
    printf '%s\n' 'Select a keyboard layout to install:'
    for i in "${!codes[@]}"; do
        printf '  %d) %s (%s)\n' "$((i + 1))" "${names[${codes[$i]}]}" "${codes[$i]}"
    done
    printf '  a) all\n'
    printf 'Choice [1-4/a]: '
    read -r choice
    case "$choice" in
        a|A|all) select_codes=("${codes[@]}") ;;
        1|2|3|4) select_codes=("${codes[$((choice - 1))]}") ;;
        kjp|ksw|pwo|blk) select_codes=("$choice") ;;
        *) printf 'Invalid choice: %s\n' "$choice" >&2; exit 2 ;;
    esac
fi

# Deduplicate while preserving order.
unique=()
for code in "${select_codes[@]}"; do
    [[ " ${unique[*]-} " == *" $code "* ]] || unique+=("$code")
done
select_codes=("${unique[@]}")

if $uninstall; then
    for code in "${select_codes[@]}"; do
        rm -f -- "$symbols/$code" 2>/dev/null || true
    done
    printf 'Removed standalone XKB layouts: %s\n' "${select_codes[*]}"
    exit 0
fi

files=()
for code in "${select_codes[@]}"; do
    file=$src/${sources[$code]}
    if [ ! -f "$file" ] || [ ! -r "$file" ]; then
        printf 'Missing or unreadable XKB symbols: %s\n' "$file" >&2
        exit 1
    fi
    files+=("$file")
done

install -d -- "$symbols"
install -m 0644 -t "$symbols" -- "${files[@]}"
printf 'Installed standalone XKB layouts: %s\n' "${select_codes[*]}"

if [ -n "${DESTDIR:-}" ]; then
    exit 0
fi

for code in "${select_codes[@]}"; do
    printf '  setxkbmap -layout %s\n' "$code"
done

run_as_user() {
    if [ "$(id -u)" -eq 0 ] && [ -n "${SUDO_USER:-}" ]; then
        sudo -u "$SUDO_USER" -- "$@"
    else
        "$@"
    fi
}

desktop_available() {
    [ -n "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ] && command -v gsettings >/dev/null 2>&1
}

add_input_sources() {
    local current add='' code new
    current=$(run_as_user gsettings get org.gnome.desktop.input-sources sources)
    [[ -n "$current" ]] || current='[]'
    for code in "$@"; do
        [[ "$current" == *"('xkb', '$code')"* ]] || add+=", ('xkb', '$code')"
    done
    if [ -n "$add" ]; then
        new=${current%]}${add}]
        run_as_user gsettings set org.gnome.desktop.input-sources sources "$new"
        printf 'Added to GNOME input sources: %s\n' "$*"
    else
        printf '%s\n' 'Selected layouts are already in GNOME input sources.'
    fi
}

set_xkb_option() {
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

set_shortcut() {
    local name=$1 key value
    case "$name" in
        super)
            run_as_user gsettings set org.gnome.desktop.wm.keybindings switch-input-source "['<Super>space']"
            run_as_user gsettings set org.gnome.desktop.wm.keybindings switch-input-source-backward "['<Shift><Super>space']"
            printf '%s\n' 'Shortcut set: Super + Space (and Shift + Super + Space backward).'
            ;;
        alt)
            set_xkb_option grp:alt_shift_toggle
            printf '%s\n' 'Shortcut set: Alt + Shift (XKB group toggle).'
            ;;
        ctrl)
            set_xkb_option grp:ctrl_alt_toggle
            printf '%s\n' 'Shortcut set: Ctrl + Alt (XKB group toggle).'
            ;;
        custom)
            printf 'Enter a GNOME keybinding, e.g. <Super>space or <Control><Shift>k: '
            if ! read -r value || [ -z "$value" ]; then
                printf '%s\n' 'No value entered; shortcut unchanged.' >&2
                return
            fi
            run_as_user gsettings set org.gnome.desktop.wm.keybindings switch-input-source "['$value']"
            printf 'Shortcut set: %s\n' "$value"
            ;;
        '') return ;;
        *)
            printf 'Unknown shortcut: %s (use super, alt, ctrl or custom)\n' "$name" >&2
            return 2
            ;;
    esac
}

choose_shortcut() {
    local pick
    printf '%s\n' '' 'Choose the layout switch shortcut:'
    printf '%s\n' \
        '  1) Super (Win) + Space   [GNOME default, Windows 11 default]' \
        '  2) Alt + Shift           [classic Windows, common in KDE]' \
        '  3) Ctrl + Alt            [common on some Linux desktops]' \
        '  4) Custom combination' \
        '  5) Keep current'
    printf 'Choice [1-5]: '
    read -r pick || pick=5
    case "$pick" in
        1) set_shortcut super ;;
        2) set_shortcut alt ;;
        3) set_shortcut ctrl ;;
        4) set_shortcut custom ;;
        *) printf '%s\n' 'Keeping current shortcut.' ;;
    esac
}

test_layouts() {
    if ! command -v setxkbmap >/dev/null 2>&1; then
        printf '%s\n' 'setxkbmap not found; install x11-xkb-utils to test.' >&2
        return
    fi
    for code in "$@"; do
        if ! setxkbmap -layout "$code" 2>/dev/null; then
            printf 'Could not apply %s now (common on Wayland); it will work after login.\n' "$code" >&2
        else
            printf 'Applied %s for testing. Revert with: setxkbmap us\n' "$code"
        fi
    done
}

# Non-interactive flags still work; otherwise ask after a real install.
if $desktop; then add_input_sources "${select_codes[@]}"; fi
if [ -n "$shortcut" ]; then set_shortcut "$shortcut"; fi
if $test_now; then test_layouts "${select_codes[@]}"; fi

if $interactive && [ -t 0 ] && ! $desktop && [ -z "$shortcut" ] && ! $test_now; then
    if desktop_available; then
        printf '%s\n' '' 'Set up this keyboard in your desktop now, test it, or skip?'
        printf '%s\n' '  1) Set up now (add input source and choose shortcut)' '  2) Test now (apply with setxkbmap)' '  3) Skip'
        printf 'Choice [1-3]: '
        if read -r action; then
            case "$action" in
                1)
                    add_input_sources "${select_codes[@]}"
                    choose_shortcut
                    ;;
                2) test_layouts "${select_codes[@]}" ;;
                *) : ;;
            esac
        fi
    else
        printf '%s\n' '' 'No desktop session detected. To test now, run:'
        printf '  setxkbmap -layout %s\n' "${select_codes[0]}"
    fi
fi
