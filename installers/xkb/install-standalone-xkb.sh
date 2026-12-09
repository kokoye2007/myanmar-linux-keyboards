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
#   --desktop        Add installed layouts to the current GNOME input sources.
#   --shortcut KEYS  Set GNOME switch-input-source shortcut, e.g. '<Super>space'.
#   --no-interactive Install the named/none without prompting.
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
  --desktop        Add installed layouts to the current GNOME input sources.
  --shortcut KEYS  Set GNOME switch-input-source shortcut, e.g. '<Super>space'.
  --no-interactive Install the named/none without prompting.

Layouts: kjp, ksw, pwo, blk
DESTDIR=/staging/root stages the symbol files for packaging tests.
EOF
}

select_codes=()
uninstall=false
desktop=false
shortcut=''
interactive=true

while [ "$#" -gt 0 ]; do
    case "$1" in
        --help|-h) usage; exit 0 ;;
        --all) select_codes=("${codes[@]}") ;;
        --uninstall) uninstall=true ;;
        --desktop) desktop=true ;;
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

if [ -z "${DESTDIR:-}" ]; then
    for code in "${select_codes[@]}"; do
        printf '  setxkbmap -layout %s\n' "$code"
    done
fi

# Optional GNOME integration. Only touches the invoking user's settings when
# run through sudo, and never runs during a staged DESTDIR install.
if { $desktop || [ -n "$shortcut" ]; } && [ -z "${DESTDIR:-}" ] && [ -n "${SUDO_USER:-}" ]; then
    run_as_user() { sudo -u "$SUDO_USER" -- "$@"; }
    if ! command -v gsettings >/dev/null 2>&1; then
        printf '%s\n' 'gsettings not found; skipping GNOME integration.' >&2
    else
        if $desktop; then
            current=$(run_as_user gsettings get org.gnome.desktop.input-sources sources)
            add=''
            for code in "${select_codes[@]}"; do
                if [[ "$current" != *"('xkb', '$code')"* ]]; then
                    add+=", ('xkb', '$code')"
                fi
            done
            if [ -n "$add" ]; then
                new=${current%]}${add}]
                run_as_user gsettings set org.gnome.desktop.input-sources sources "$new"
                printf 'Added to GNOME input sources: %s\n' "${select_codes[*]}"
            else
                printf '%s\n' 'Selected layouts are already GNOME input sources.'
            fi
        fi
        if [ -n "$shortcut" ]; then
            run_as_user gsettings set org.gnome.desktop.wm.keybindings switch-input-source "['$shortcut']"
            printf 'Set switch-input-source shortcut to %s\n' "$shortcut"
        fi
    fi
fi
