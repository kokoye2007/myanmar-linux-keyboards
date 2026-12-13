#!/bin/sh
# Shared backup/restore and patch helpers for the unofficial XKB installers.
# POSIX sh; sourced by the bash installer and the Debian/RPM/Arch maintainer
# scripts. Set XKB_ROOT to stage against a fake root (default: /).
#
# We patch the *installed* files instead of shipping distro copies, so the result
# tracks whatever xkb-data/xkeyboard-config version the system has. Every step is
# idempotent: re-running is safe, and already-present variants are left alone.
#
# Policy:
#  - distro-owned files are never deleted, only patched in place or restored;
#  - each file is backed up to /var/backups/myanmar-xkb/ with a .sha256 sidecar;
#  - if the distro replaced a file after our patch, the backup is refreshed;
#  - every write goes through a temp copy in the same directory plus mv;
#  - restore verifies the sidecar and refuses a corrupt backup.

XKB_ROOT=${XKB_ROOT:-/}
XKB_PREFIX=${XKB_ROOT%/}/usr/share/X11/xkb
XKB_BACKUP=${XKB_ROOT%/}/var/backups/myanmar-xkb
# Required files must exist; optional ones are skipped when a distro lacks them.
XKB_FILES="symbols/mm rules/base.xml rules/evdev.xml"
XKB_OPTIONAL_FILES="rules/base.lst rules/evdev.lst"
# Single source of truth: first column of payload/variants.lst (see load_variants).
XKB_VARIANTS=${XKB_VARIANTS:-}

log() { printf 'myanmar-xkb: %s\n' "$*" >&2; }
die() { log "error: $*"; exit 1; }

backup_name() {
    printf '%s/%s.orig\n' "$XKB_BACKUP" "$(printf '%s' "$1" | tr '/' '_')"
}

sha_of() { sha256sum "$1" | awk '{print $1}'; }

# write_sha <file> <sidecar>: atomically record the sha256 of <file>.
write_sha() {
    _ws_tmp=$2.tmp.$$
    if sha_of "$1" > "$_ws_tmp" && mv -f "$_ws_tmp" "$2"; then return 0; fi
    rm -f "$_ws_tmp"
    return 1
}

# load_variants <payload-dir>: XKB_VARIANTS from the first column of variants.lst.
load_variants() {
    _lv_file=$1/variants.lst
    [ -f "$_lv_file" ] || { log "missing $_lv_file"; return 1; }
    XKB_VARIANTS=$(awk 'NF && $1 !~ /^[!#]/ {print $1}' "$_lv_file" | tr '\n' ' ')
    XKB_VARIANTS=${XKB_VARIANTS% }
    [ -n "$XKB_VARIANTS" ] || { log "no variants in $_lv_file"; return 1; }
}

detect_owner() {
    target=$XKB_PREFIX/symbols/mm
    if command -v dpkg >/dev/null 2>&1; then
        dpkg -S "$target" 2>/dev/null | sed 's/:.*//'
    elif command -v rpm >/dev/null 2>&1; then
        rpm -qf "$target" 2>/dev/null
    elif command -v pacman >/dev/null 2>&1; then
        pacman -Qo "$target" 2>/dev/null | awk '{print $5}'
    fi
}

# has_symbol_variant <file> <name>
has_symbol_variant() {
    grep -q "^[[:space:]]*xkb_symbols \"$2\"" "$1"
}

# has_markers <rel> <file>: does <file> carry any of our variants?
has_markers() {
    for _hm_v in $XKB_VARIANTS; do
        case $1 in
            symbols/*) has_symbol_variant "$2" "$_hm_v" && return 0 ;;
            *.xml) grep -q "<name>$_hm_v</name>" "$2" && return 0 ;;
            *.lst) grep -q "^  $_hm_v  *mm:" "$2" && return 0 ;;
        esac
    done
    return 1
}

# is_patched <rel> <file>: is the live file our patched output? True when it
# matches the recorded patched-sha, or when it carries any of our variants.
# The marker check matters: a patch run interrupted after writing a file but
# before record_patched leaves a stale sidecar, and treating that file as
# "replaced by the distro" would overwrite the original backup with patched
# content. Keeping the existing backup is the safe choice when in doubt.
is_patched() {
    _ip_side=$(backup_name "$1").patched.sha256
    if [ -f "$_ip_side" ] && [ "$(cat "$_ip_side")" = "$(sha_of "$2")" ]; then
        return 0
    fi
    has_markers "$1" "$2"
}

# backup_valid <rel>: backup exists and matches its sidecar (no sidecar: legacy, ok).
backup_valid() {
    _bv_dst=$(backup_name "$1")
    [ -f "$_bv_dst" ] || return 1
    [ -f "$_bv_dst.sha256" ] || return 0
    [ "$(cat "$_bv_dst.sha256")" = "$(sha_of "$_bv_dst")" ]
}

# copy_atomic <src> <dest>: same-directory temp copy then mv; temp removed on failure.
copy_atomic() {
    _ca_tmp=$2.myanmar-xkb.$$.tmp
    mkdir -p "$(dirname "$2")" || return 1
    cp -p "$1" "$_ca_tmp" || { rm -f "$_ca_tmp"; return 1; }
    mv -f "$_ca_tmp" "$2" || { rm -f "$_ca_tmp"; return 1; }
}

# ensure_backup <rel> [required|optional]
#  - no backup yet: create one (+ sidecar);
#  - backup exists, live is ours or identical: keep it;
#  - backup exists, live is not ours and differs: the distro replaced it, refresh;
#  - live missing: heal from a valid backup, else fail only if required.
ensure_backup() {
    _eb_rel=$1 _eb_req=${2:-required}
    _eb_src=$XKB_PREFIX/$_eb_rel
    _eb_dst=$(backup_name "$_eb_rel")
    if [ ! -f "$_eb_src" ]; then
        if backup_valid "$_eb_rel"; then
            log "live $_eb_rel is missing; healing it from the backup"
            copy_atomic "$_eb_dst" "$_eb_src"
            return
        fi
        [ "$_eb_req" = optional ] && return 0
        log "missing $_eb_src"
        return 1
    fi
    mkdir -p "$XKB_BACKUP" || return 1
    if [ -f "$_eb_dst" ]; then
        if [ "$(sha_of "$_eb_src")" = "$(sha_of "$_eb_dst")" ]; then
            [ -f "$_eb_dst.sha256" ] || write_sha "$_eb_dst" "$_eb_dst.sha256"
            return 0
        fi
        if is_patched "$_eb_rel" "$_eb_src"; then
            [ -f "$_eb_dst.sha256" ] || write_sha "$_eb_dst" "$_eb_dst.sha256"
            return 0
        fi
        log "$_eb_rel was replaced by the distro; refreshing its backup"
        rm -f "$_eb_dst.patched.sha256"
    fi
    _eb_tmp=$_eb_dst.tmp.$$
    cp -p "$_eb_src" "$_eb_tmp" || { rm -f "$_eb_tmp"; return 1; }
    [ -s "$_eb_tmp" ] || { rm -f "$_eb_tmp"; log "empty backup for $_eb_rel"; return 1; }
    mv -f "$_eb_tmp" "$_eb_dst" || { rm -f "$_eb_tmp"; return 1; }
    write_sha "$_eb_dst" "$_eb_dst.sha256"
}

# backup_all: needs XKB_VARIANTS (call load_variants first) to recognise our patch.
backup_all() {
    mkdir -p "$XKB_BACKUP" || return 1
    _ba_owner=$(detect_owner 2>/dev/null || true)
    [ -z "$_ba_owner" ] || printf '%s\n' "$_ba_owner" > "$XKB_BACKUP/package-version"
    for _ba_rel in $XKB_FILES; do ensure_backup "$_ba_rel" required || return 1; done
    for _ba_rel in $XKB_OPTIONAL_FILES; do ensure_backup "$_ba_rel" optional || return 1; done
}

# restore_one <rel>: 0 restored/nothing to do, 1 refused or failed, 2 no backup.
restore_one() {
    _ro_rel=$1
    _ro_dst=$(backup_name "$_ro_rel")
    _ro_live=$XKB_PREFIX/$_ro_rel
    [ -f "$_ro_dst" ] || return 2
    if [ -f "$_ro_dst.sha256" ] && [ "$(cat "$_ro_dst.sha256")" != "$(sha_of "$_ro_dst")" ]; then
        log "backup of $_ro_rel failed its sha256 check; refusing to restore it"
        return 1
    fi
    if [ -f "$_ro_live" ]; then
        [ "$(sha_of "$_ro_live")" = "$(sha_of "$_ro_dst")" ] && return 0
        if ! is_patched "$_ro_rel" "$_ro_live"; then
            log "$_ro_rel is not our patched copy (distro update?); leaving it as is"
            return 0
        fi
    fi
    copy_atomic "$_ro_dst" "$_ro_live" || { log "could not restore $_ro_rel"; return 1; }
    rm -f "$_ro_dst.patched.sha256"
}

# restore_all [payload-dir]: 0 ok, 2 no backups at all, 1 any file failed.
restore_all() {
    [ -z "${1:-}" ] || load_variants "$1" || true
    _ra_seen=0 _ra_fail=0
    for _ra_rel in $XKB_FILES $XKB_OPTIONAL_FILES; do
        if restore_one "$_ra_rel"; then _ra_rc=0; else _ra_rc=$?; fi
        case $_ra_rc in
            0) _ra_seen=1 ;;
            2) ;;
            *) _ra_seen=1; _ra_fail=1 ;;
        esac
    done
    [ "$_ra_seen" = 1 ] || return 2
    [ "$_ra_fail" = 0 ]
}

remove_backups() { rm -rf -- "$XKB_BACKUP"; }

# safe_restore [payload-dir]: package-removal restore. Never fails: on problems
# it logs a reinstall hint and keeps the backups. Removes backups only on success.
safe_restore() {
    if restore_all "${1:-}"; then _sr_rc=0; else _sr_rc=$?; fi
    case $_sr_rc in
        0) remove_backups; log "restored original XKB files" ;;
        2) log "no backups found; run: $(reinstall_hint)" ;;
        *) log "restore incomplete; backups kept in $XKB_BACKUP"
           log "to recover, run: $(reinstall_hint)" ;;
    esac
    return 0
}

# add_symbol_variants <symbols-mm> <blocks-file>
# Appends the missing blocks via a temp copy, then mv.
add_symbol_variants() {
    _as_mm=$1 _as_blocks=$2
    [ -f "$_as_blocks" ] || { log "missing $_as_blocks"; return 1; }
    _as_tmp=$_as_mm.myanmar-xkb.$$.tmp
    cp -p "$_as_mm" "$_as_tmp" || { rm -f "$_as_tmp"; return 1; }
    _as_added=0
    for _as_v in $XKB_VARIANTS; do
        has_symbol_variant "$_as_mm" "$_as_v" && continue
        [ -z "$(tail -c1 "$_as_tmp")" ] || printf '\n' >> "$_as_tmp"
        sed -n "/^\/\/ BEGIN $_as_v\$/,/^\/\/ END $_as_v\$/p" "$_as_blocks" \
            | sed '1d;$d' >> "$_as_tmp" || { rm -f "$_as_tmp"; return 1; }
        has_symbol_variant "$_as_tmp" "$_as_v" \
            || { log "no symbols block for $_as_v in $_as_blocks"; rm -f "$_as_tmp"; return 1; }
        _as_added=1
    done
    if [ "$_as_added" = 1 ]; then
        mv -f "$_as_tmp" "$_as_mm" || { rm -f "$_as_tmp"; return 1; }
    else
        rm -f "$_as_tmp"
        log "symbol variants already present"
    fi
}

# update_shn <symbols-mm>
# Inside xkb_symbols "shn": replace the AE01..AE10 lines with Shan digits, and
# set Shift+H (AC06) to U+1036 and Shift+K (AC08) to U+A9E6 so they match the
# IBus table. No-op if already applied.
update_shn() {
    mm=$1
    _us_tmp=$mm.myanmar-xkb.$$.tmp
    awk '
        BEGIN {
            digit[1]="U1091"; digit[2]="U1092"; digit[3]="U1093"; digit[4]="U1094"
            digit[5]="U1095"; digit[6]="U1096"; digit[7]="U1097"; digit[8]="U1098"
            digit[9]="U1099"; digit[10]="U1090"
            shift[1]="exclam"; shift[2]="at"; shift[3]="numbersign"
            shift[4]="dollar"; shift[5]="percent"; shift[6]="asciicircum"
            shift[7]="ampersand"; shift[8]="asterisk"; shift[9]="parenleft"
            shift[10]="parenright"
        }
        /xkb_symbols[[:space:]]+"shn"/ { inshn=1 }
        inshn && /^};/ { inshn=0 }
        inshn && match($0, /key <AE(01|02|03|04|05|06|07|08|09|10)>/) {
            pos = substr($0, RSTART, RLENGTH)
            sub(/.*<AE/, "", pos); sub(/>.*/, "", pos)
            n = pos + 0
            printf "    key <AE%02d> {[ %s, %s ]};\n", n, digit[n], shift[n]
            next
        }
        inshn && /key <AC06>/ {
            print "    key <AC06> {[ U1089, U1036, h, H ]};"
            next
        }
        inshn && /key <AC08>/ {
            print "    key <AC08> {[ U102F, UA9E6, k, K ]};"
            next
        }
        { print }
    ' "$mm" > "$_us_tmp" || { rm -f "$_us_tmp"; return 1; }
    if cmp -s "$mm" "$_us_tmp"; then
        rm -f "$_us_tmp"
    else
        chmod --reference="$mm" "$_us_tmp" 2>/dev/null || true
        mv -f "$_us_tmp" "$mm" || { rm -f "$_us_tmp"; return 1; }
    fi
}

# insert_variants <xml> <variants-file>: insert only the variants that are
# missing, so a partial tree (or a distro upgrade that kept one) is completed.
insert_variants() {
    xml=$1 variants=$2
    [ -f "$variants" ] || { log "missing $variants"; return 1; }
    missing=
    for variant in $XKB_VARIANTS; do
        grep -q "<name>$variant</name>" "$xml" || missing="$missing $variant"
    done
    [ -n "$missing" ] || { log "variants already registered in $(basename "$xml")"; return 0; }
    log "registering in $(basename "$xml"):$missing"

    work=$xml.myanmar-missing.$$
    out=$xml.myanmar-xkb.$$.tmp
    : > "$work" || return 1
    for variant in $missing; do
        awk -v want="$variant" '
            /<variant>/ { buf = $0 "\n"; inside = 1; next }
            inside { buf = buf $0 "\n" }
            inside && /<\/variant>/ {
                if (buf ~ "<name>" want "</name>") printf "%s", buf
                inside = 0; buf = ""
            }
        ' "$variants" >> "$work" || { rm -f "$work" "$out"; return 1; }
    done
    [ -s "$work" ] || { rm -f "$work"; log "no matching variant blocks"; return 1; }

    awk -v vf="$work" '
        function emit() { while ((getline line < vf) > 0) print line; close(vf) }
        /<name>mm<\/name>/ { inmm=1 }
        inmm && /<variantList>/ { print; emit(); inmm=0; next }
        { print }
    ' "$xml" > "$out" || { rm -f "$work" "$out"; return 1; }
    rm -f "$work"
    chmod --reference="$xml" "$out" 2>/dev/null || true
    mv -f "$out" "$xml" || { rm -f "$out"; return 1; }
}

# update_lst <lst> <variants-lst>: add the missing lines after "! variant".
update_lst() {
    lst=$1 vf=$2
    [ -f "$lst" ] || return 0
    [ -f "$vf" ] || return 0
    work=$lst.myanmar-missing.$$
    out=$lst.myanmar-xkb.$$.tmp
    : > "$work" || return 1
    for variant in $XKB_VARIANTS; do
        grep -q "^  $variant  *mm:" "$lst" && continue
        grep "^  $variant  *mm:" "$vf" >> "$work"
    done
    if [ ! -s "$work" ]; then rm -f "$work"; return 0; fi
    awk -v vf="$work" '
        /^! variant/ { print; while ((getline line < vf) > 0) print line; close(vf); next }
        { print }
    ' "$lst" > "$out" || { rm -f "$work" "$out"; return 1; }
    rm -f "$work"
    chmod --reference="$lst" "$out" 2>/dev/null || true
    mv -f "$out" "$lst" || { rm -f "$out"; return 1; }
}

# record_patched: remember the sha of each patched file so later runs can tell
# our output from a distro-replaced file.
record_patched() {
    for _rp_rel in $XKB_FILES $XKB_OPTIONAL_FILES; do
        [ -f "$XKB_PREFIX/$_rp_rel" ] || continue
        write_sha "$XKB_PREFIX/$_rp_rel" "$(backup_name "$_rp_rel").patched.sha256" || return 1
    done
}

# patch_xkb <payload-dir>
patch_xkb() {
    payload=$1
    load_variants "$payload" || return 1
    backup_all || { log "backup failed; aborting"; return 1; }

    # Each write is atomic, so after a failure every file is either untouched or
    # fully patched. Record that state anyway, so the next run does not mistake
    # our partial output for a distro replacement.
    mm=$XKB_PREFIX/symbols/mm
    add_symbol_variants "$mm" "$payload/symbols-variants.txt" || { record_patched; return 1; }
    update_shn "$mm" || { record_patched; return 1; }

    for ruleset in base evdev; do
        xml=$XKB_PREFIX/rules/$ruleset.xml
        insert_variants "$xml" "$payload/variants.xml" || { record_patched; return 1; }
        update_lst "$XKB_PREFIX/rules/$ruleset.lst" "$payload/variants.lst" || { record_patched; return 1; }
    done
    record_patched || return 1
    return 0
}

# --- platform detection -------------------------------------------------------

# os_id -> lowercase distro id from /etc/os-release, or "unknown"
os_id() {
    if [ -r /etc/os-release ]; then
        # shellcheck disable=SC1091
        (. /etc/os-release; printf '%s' "${ID:-unknown}")
    elif [ -r /etc/lsb-release ]; then
        # shellcheck disable=SC1091
        (. /etc/lsb-release; printf '%s' "${DISTRIB_ID:-unknown}" | tr '[:upper:]' '[:lower:]')
    else
        printf 'unknown'
    fi
}

os_like() {
    if [ -r /etc/os-release ]; then
        # shellcheck disable=SC1091
        (. /etc/os-release; printf '%s' "${ID_LIKE:-}")
    fi
}

os_version() {
    if [ -r /etc/os-release ]; then
        # shellcheck disable=SC1091
        (. /etc/os-release; printf '%s' "${VERSION_ID:-unknown}")
    else
        printf 'unknown'
    fi
}

# package_family -> deb | rpm | pacman | unknown
package_family() {
    id=$(os_id); like=$(os_like)
    case "$id $like" in
        *debian*|*ubuntu*|*linuxmint*|*pop*|*elementary*|*kali*|*raspbian*|*devuan*) printf deb ;;
        *fedora*|*rhel*|*centos*|*rocky*|*almalinux*|*ol*|*amzn*|*opensuse*|*suse*|*mageia*) printf rpm ;;
        *arch*|*manjaro*|*endeavouros*|*garuda*) printf pacman ;;
        *)
            if command -v dpkg >/dev/null 2>&1; then printf deb
            elif command -v rpm >/dev/null 2>&1; then printf rpm
            elif command -v pacman >/dev/null 2>&1; then printf pacman
            else printf unknown
            fi ;;
    esac
}

# xkb_package -> owning distro package name for symbols/mm
xkb_package() {
    case $(package_family) in
        deb) printf xkb-data ;;
        rpm|pacman) printf xkeyboard-config ;;
        *) printf xkb-data ;;
    esac
}

reinstall_hint() {
    pkg=$(xkb_package)
    case $(package_family) in
        deb) printf 'apt-get install --reinstall %s' "$pkg" ;;
        rpm) printf 'dnf reinstall %s' "$pkg" ;;
        pacman) printf 'pacman -S %s' "$pkg" ;;
        *) printf 'reinstall %s with your package manager' "$pkg" ;;
    esac
}

# preflight -> prints platform info; returns 1 if XKB tree is missing or the
# package family is unsupported.
preflight() {
    id=$(os_id); ver=$(os_version); fam=$(package_family)
    log "platform: ${id} ${ver} (${fam})"
    if [ ! -d "$XKB_PREFIX" ]; then
        log "missing XKB tree: $XKB_PREFIX"
        log "install it first: $(reinstall_hint)"
        return 1
    fi
    for f in $XKB_FILES; do
        if [ ! -f "$XKB_PREFIX/$f" ]; then
            log "missing $XKB_PREFIX/$f"
            log "install it first: $(reinstall_hint)"
            return 1
        fi
    done
    case $fam in
        deb|rpm|pacman) : ;;
        *) log "unrecognised distribution; generic file patching will be used" ;;
    esac
    return 0
}
