#!/bin/sh
# Shared body for the Debian prerm and postinst scripts (installed as
# /usr/share/myanmar-xkb/debian-maintscript.sh). Sourced with PHASE=prerm|postinst
# and ACTION set to the real maintainer-script $1.
#
# preinst and postrm are self-contained: they never source the library, because
# dpkg has already removed it by the time postrm runs.
set -eu

XKB_ROOT=${XKB_ROOT:-}
LIBDIR=${XKB_ROOT%/}/usr/share/myanmar-xkb
export XKB_ROOT
payload=$LIBDIR/payload

if [ ! -f "$LIBDIR/lib-myanmar-xkb.sh" ]; then
    echo "myanmar-xkb: library missing; reinstall myanmar-xkb-unofficial" >&2
    echo "myanmar-xkb: to recover the stock layout: apt-get install --reinstall xkb-data" >&2
    # Never block removal/upgrade; only a failed configure is an error.
    [ "${PHASE:-}" = postinst ] && [ "${ACTION:-}" = configure ] && exit 1
    exit 0
fi
# shellcheck source=lib-myanmar-xkb.sh
. "$LIBDIR/lib-myanmar-xkb.sh"

case ${PHASE:-}:${ACTION:-} in
    prerm:remove|prerm:deconfigure)
        # Restore while the library is still installed. Never fails.
        safe_restore "$payload"
        ;;
    prerm:upgrade|prerm:failed-upgrade)
        # Keep the patch: the new postinst re-applies it idempotently.
        ;;
    postinst:configure)
        load_variants "$payload" || exit 1
        backup_all || { log "backup failed; refusing to patch"; exit 1; }
        patch_xkb "$payload" || { log "patching XKB failed"; exit 1; }
        ;;
    postinst:triggered)
        # xkb-data (or anything else) replaced files under /usr/share/X11/xkb.
        # patch_xkb refreshes the now-stale backups, then re-applies. Never
        # fail here: a failed trigger would leave dpkg with pending triggers.
        patch_xkb "$payload" \
            || log "could not re-apply after an xkb-data update; run: dpkg-reconfigure myanmar-xkb-unofficial"
        ;;
    postinst:abort-upgrade|postinst:abort-remove|postinst:abort-deconfigure)
        # A removal/upgrade was rolled back: put the patch back.
        patch_xkb "$payload" || log "could not re-apply the patch after abort"
        ;;
    *)
        log "nothing to do for ${PHASE:-?} ${ACTION:-}"
        ;;
esac
exit 0
