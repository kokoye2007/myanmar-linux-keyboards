#!/usr/bin/env bash
set -euo pipefail

# Install standalone Karen, Pa'O, and Shan XKB layouts.
# Usage:
#   sudo ./install-standalone-xkb.sh                # interactive selection
#   sudo ./install-standalone-xkb.sh ksw            # install one layout
#   sudo ./install-standalone-xkb.sh kjp pwo blk    # install several
#   sudo ./install-standalone-xkb.sh --all          # install all five
#   sudo ./install-standalone-xkb.sh --uninstall [code...]
#
# Options:
#   --desktop          Add installed layouts to the current GNOME input sources.
#   --shortcut NAME    Set switch shortcut: super/alt/ctrl.
#   --test             Temporarily apply a selected layout with setxkbmap.
#   --no-interactive   Install without prompting.
#
# DESTDIR=/staging/root stages the symbol files for packaging tests.
# A graphical front-end is available as install-standalone-xkb-gui.sh.

self=$(realpath -- "$0")
# shellcheck source=lib-xkb-common.sh
. "$(dirname -- "$self")/lib-xkb-common.sh"
codes=("${xkb_codes[@]}")
declare -A names=()
for code in "${xkb_codes[@]}"; do names[$code]=${xkb_names[$code]}; done

usage() {
    cat <<'EOF'
Usage:
  sudo ./install-standalone-xkb.sh                # interactive selection
  sudo ./install-standalone-xkb.sh ksw            # install one layout
  sudo ./install-standalone-xkb.sh kjp pwo blk    # install several
  sudo ./install-standalone-xkb.sh --all          # install all five
  sudo ./install-standalone-xkb.sh --uninstall [code...]

Options:
  --desktop          Add installed layouts to the current GNOME input sources.
  --shortcut NAME    Switch shortcut: super, alt or ctrl.
  --test             Temporarily apply a selected layout with setxkbmap.
  --no-interactive   Install the named layouts without prompting.

Layouts: kjp, ksw, pwo, blk, shn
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
            if ! xkb_valid_code "$1"; then
                printf 'Unknown layout code: %s\n' "$1" >&2
                exit 2
            fi
            select_codes+=("$1")
            ;;
    esac
    shift
done

xkb_compute_paths "$self"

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
    printf 'Choice [1-%d/a]: ' "${#codes[@]}"
    read -r choice
    case "$choice" in
        a|A|all) select_codes=("${codes[@]}") ;;
        *)
            if [[ $choice =~ ^[0-9]+$ ]] && (( choice >= 1 && choice <= ${#codes[@]} )); then
                select_codes=("${codes[$((choice - 1))]}")
            elif xkb_valid_code "$choice"; then
                select_codes=("$choice")
            else
                printf 'Invalid choice: %s\n' "$choice" >&2; exit 2
            fi
            ;;
    esac
fi

mapfile -t select_codes < <(xkb_dedupe "${select_codes[@]}")

if $uninstall; then
    xkb_remove "${select_codes[@]}"
    printf 'Removed standalone XKB layouts: %s\n' "${select_codes[*]}"
    exit 0
fi

xkb_install "${select_codes[@]}"
printf 'Installed standalone XKB layouts: %s\n' "${select_codes[*]}"

if [ -n "${DESTDIR:-}" ]; then
    exit 0
fi

for code in "${select_codes[@]}"; do
    printf '  setxkbmap -layout %s\n' "$code"
done

# Non-interactive flags still work; otherwise ask after a real install.
if $desktop; then xkb_add_input_sources "${select_codes[@]}"; fi
if [ -n "$shortcut" ]; then xkb_set_shortcut "$shortcut"; fi
if $test_now; then xkb_test_layouts "${select_codes[@]}"; fi

if $interactive && [ -t 0 ] && ! $desktop && [ -z "$shortcut" ] && ! $test_now; then
    if xkb_desktop_available; then
        printf '%s\n' '' 'Set up this keyboard in your desktop now, test it, or skip?'
        printf '%s\n' '  1) Set up now (add input source and choose shortcut)' '  2) Test now (apply with setxkbmap)' '  3) Skip'
        printf 'Choice [1-3]: '
        if read -r action; then
            case "$action" in
                1)
                    xkb_add_input_sources "${select_codes[@]}"
                    printf '%s\n' '' 'Choose the layout switch shortcut:'
                    printf '%s\n' \
                        '  1) Super (Win) + Space   [GNOME default, Windows 11 default]' \
                        '  2) Alt + Shift           [classic Windows, common in KDE]' \
                        '  3) Ctrl + Alt            [common on some Linux desktops]' \
                        '  4) Keep current' \
                        '  5) Skip / cancel'
                    printf 'Choice [1-5]: '
                    if read -r pick; then
                        case "$pick" in
                            1) xkb_set_shortcut super ;;
                            2) xkb_set_shortcut alt ;;
                            3) xkb_set_shortcut ctrl ;;
                            4) printf '%s\n' 'Keeping current shortcut.' ;;
                            *) printf '%s\n' 'Skipped.' ;;
                        esac
                    fi
                    ;;
                2) xkb_test_layouts "${select_codes[@]}" ;;
                *) : ;;
            esac
        fi
    else
        printf '%s\n' '' 'No desktop session detected. To test now, run:'
        printf '  setxkbmap -layout %s\n' "${select_codes[0]}"
    fi
fi
