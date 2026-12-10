#!/usr/bin/env bash
set -euo pipefail

# Graphical installer for the standalone Karen, Pa'O, and Shan XKB layouts.
# Uses the same logic as install-standalone-xkb.sh through lib-xkb-common.sh.
# Run with sudo (or as root):  sudo ./install-standalone-xkb-gui.sh
# The dialogs are shown to the invoking desktop user.

self=$(realpath -- "$0")
# shellcheck source=lib-xkb-common.sh
. "$(dirname -- "$self")/lib-xkb-common.sh"

if ! command -v zenity >/dev/null 2>&1; then
    printf '%s\n' 'Zenity is required for the GUI. Install the "zenity" package.' >&2
    exit 1
fi

# Show dialogs on the real user's display even when launched with sudo and no
# display variables are inherited.
if [ "$(id -u)" -eq 0 ] && [ -n "${SUDO_USER:-}" ] && [ -z "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ]; then
    export DISPLAY=:0
fi

title='Myanmar XKB Layout Installer'
xkb_compute_paths "$self"

if [ "$(id -u)" -ne 0 ] && [ -z "${DESTDIR:-}" ]; then
    zenity --error --title="$title" \
        --text='Please run this installer with sudo.'
    exit 1
fi

# 1. Build the selection list, showing what is already installed.
declare -A installed=()
for code in "${xkb_codes[@]}"; do
    xkb_installed "$code" && installed[$code]=1
done

list_args=()
for code in "${xkb_codes[@]}"; do
    state='not installed'
    [ -n "${installed[$code]-}" ] && state='installed'
    list_args+=("FALSE" "$code" "${xkb_names[$code]}  ($state)")
done

selection=$(zenity --list --checklist --title="$title" \
    --text='Select the keyboard layouts to install:' \
    --column='Install' --column='Code' --column='Layout' \
    --print-column=2 --separator='|' \
    --width=560 --height=340 \
    "${list_args[@]}") || { printf '%s\n' 'Cancelled.'; exit 0; }

if [ -z "$selection" ]; then
    zenity --info --title="$title" --text='No layout selected.'
    exit 0
fi

# Zenity returns pipe-separated codes like: kjp|pwo
IFS='|' read -r -a chosen <<< "$selection"
mapfile -t chosen < <(xkb_dedupe "${chosen[@]}")

if ! xkb_install "${chosen[@]}"; then
    zenity --error --title="$title" --text='Installation failed. Check the paths and permissions.'
    exit 1
fi

summary="Installed: ${chosen[*]}"
printf '%s\n' "$summary"

if [ -n "${DESTDIR:-}" ]; then
    zenity --info --title="$title" --text="$summary"
    exit 0
fi

# 2. After install, ask set up / test / skip.
action=$(zenity --list --radiolist --title="$title" \
    --text="<b>$summary</b>

Set up this keyboard in your desktop now, test it, or skip?" \
    --column='' --column='Action' \
    TRUE 'Set up now' FALSE 'Test now' FALSE 'Skip' \
    --width=520 --height=280) || action='Skip'

case "$action" in
    'Set up now')
        if ! xkb_desktop_available; then
            zenity --warning --title="$title" \
                --text='No desktop session detected. Run: setxkbmap -layout '"${chosen[0]}"
            exit 0
        fi
        out=$(xkb_add_input_sources "${chosen[@]}" 2>&1)
        # 3. Shortcut menu (most common first).
        shortcut_choice=$(zenity --list --radiolist --title="$title" \
            --text="<b>$out</b>

Choose the layout switch shortcut:" \
            --column='' --column='Shortcut' --column='Notes' \
            TRUE 'Super + Space (Win)' 'GNOME default, Windows 11 default' \
            FALSE 'Alt + Shift' 'classic Windows, common in KDE' \
            FALSE 'Ctrl + Alt' 'common on some Linux desktops' \
            FALSE 'Keep current' '' \
            FALSE 'Skip / cancel' '' \
            --width=620 --height=340) || shortcut_choice='Skip / cancel'

        case "$shortcut_choice" in
            'Super + Space (Win)') result=$(xkb_set_shortcut super 2>&1) ;;
            'Alt + Shift') result=$(xkb_set_shortcut alt 2>&1) ;;
            'Ctrl + Alt') result=$(xkb_set_shortcut ctrl 2>&1) ;;
            'Keep current') result='Keeping current shortcut.' ;;
            *) result='Skipped shortcut setup.' ;;
        esac
        zenity --info --title="$title" --text="$out

$result"
        ;;
    'Test now')
        result=$(xkb_test_layouts "${chosen[@]}" 2>&1) || true
        zenity --info --title="$title" --text="$result"
        ;;
    *)
        zenity --info --title="$title" --text="$summary"
        ;;
esac
