#!/bin/sh
# Shared maintainer-script body for the Debian package. Sourced by preinst,
# postinst, prerm, and postrm. Expects DPKG_MAINTSCRIPT_PACKAGE-style $1 phase.
set -eu

XKB_ROOT=${XKB_ROOT:-}
LIBDIR=${XKB_ROOT%/}/usr/share/myanmar-xkb
export XKB_ROOT
# shellcheck source=lib-myanmar-xkb.sh
. "$LIBDIR/lib-myanmar-xkb.sh"

payload=$LIBDIR/payload

case ${PHASE:-} in
    backup)
        backup_all || { log "backup failed; refusing to install"; exit 1; }
        ;;
    patch)
        patch_xkb "$payload" || { log "patching XKB failed"; exit 1; }
        ;;
    remove-files)
        # prerm: drop the patched files so the package no longer provides them.
        # The backups stay in place for postrm.
        for rel in $XKB_FILES; do
            rm -f -- "$XKB_PREFIX/$rel" 2>/dev/null || true
        done
        ;;
    restore)
        # postrm: restore originals, or tell the user how to reinstall.
        if restore_all; then
            log "restored original XKB files"
        else
            rc=$?
            if [ "$rc" = 2 ]; then
                log "no backups found; reinstall the distro package:"
                log "  apt-get install --reinstall xkb-data"
                log "  dnf reinstall xkeyboard-config"
                log "  pacman -S xkeyboard-config"
            else
                log "restore failed; reinstall xkb-data to recover"
            fi
        fi
        ;;
    *)
        log "unknown phase: ${PHASE:-unset}"; exit 1 ;;
esac
