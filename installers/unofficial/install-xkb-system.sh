#!/bin/sh
# Unofficial system-wide installer for the Myanmar-family XKB variants.
#
# Patches the installed xkeyboard-config files so `setxkbmap -layout mm
# -variant <name>` works for every variant in
# payload/variants.lst (and shn) without waiting for an upstream release.
# Backs up the originals first and restores them on --uninstall.
#
# Usage:
#   sudo ./install-xkb-system.sh              # install (backs up first)
#   sudo ./install-xkb-system.sh --uninstall  # restore the backups
#   ./install-xkb-system.sh --root DIR        # stage against a fake root
#
# Env: XKB_ROOT overrides the root (same as --root).

set -eu

self=$(readlink -f -- "$0")
here=$(dirname -- "$self")
payload=$here/payload
uninstall=false

usage() {
    sed -n '2,14p' "$self" | sed 's/^# \{0,1\}//'
}

while [ $# -gt 0 ]; do
    case $1 in
        --uninstall) uninstall=true ;;
        --root) shift; [ $# -gt 0 ] || { echo 'missing --root value' >&2; exit 2; }
                XKB_ROOT=$1 ;;
        --root=*) XKB_ROOT=${1#*=} ;;
        -h|--help) usage; exit 0 ;;
        *) echo "unknown option: $1" >&2; usage >&2; exit 2 ;;
    esac
    shift
done

[ -n "${XKB_ROOT:-}" ] && export XKB_ROOT
# shellcheck source=lib-myanmar-xkb.sh
. "$here/lib-myanmar-xkb.sh"

if [ "${XKB_ROOT%/}" != "" ] && [ ! -d "${XKB_ROOT%/}/usr/share/X11/xkb" ]; then
    die "no XKB tree under ${XKB_ROOT%/}; point --root at a staged root"
fi

# Platform check before touching anything: we need the XKB files and a known
# package family to give correct recovery advice.
if [ "$uninstall" != true ]; then
    preflight || die "preflight failed; nothing was changed"
fi

if [ "$uninstall" = true ]; then
    load_variants "$payload" || true
    if restore_all; then
        remove_backups
        log "restored original XKB files"
    else
        rc=$?
        if [ "$rc" = 2 ]; then
            log "no backups found; reinstall the distro package instead:"
            log "  $(reinstall_hint)"
            exit 1
        fi
        die "restore failed"
    fi
    exit 0
fi

if [ "${XKB_ROOT%/}" = "" ] && [ "$(id -u)" -ne 0 ]; then
    die "run as root (sudo), or use --root DIR to stage"
fi

patch_xkb "$payload" || die "patch failed"
log "installed variants: $XKB_VARIANTS and updated mm(shn) digits"
log "activate with: setxkbmap -layout mm -variant kjp"
log "restore with:  $0 --uninstall"
