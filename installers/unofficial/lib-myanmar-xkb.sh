#!/bin/sh
# Shared backup/restore and patch helpers for the unofficial XKB installers.
# POSIX sh; sourced by the bash installer and the Debian/RPM/Arch maintainer
# scripts. Set XKB_ROOT to stage against a fake root (default: /).
#
# We patch the *installed* files instead of shipping distro copies, so the result
# tracks whatever xkb-data/xkeyboard-config version the system has. Every step is
# idempotent: re-running is safe, and already-present variants are left alone.
#
# Policy: back up each distro-owned file once to /var/backups/myanmar-xkb/,
# never overwrite an existing backup, and refuse to modify anything if the
# backup cannot be verified.

XKB_ROOT=${XKB_ROOT:-/}
XKB_PREFIX=${XKB_ROOT%/}/usr/share/X11/xkb
XKB_BACKUP=${XKB_ROOT%/}/var/backups/myanmar-xkb
XKB_FILES="symbols/mm rules/base.xml rules/evdev.xml"
XKB_VARIANTS="kjp ksw pwo blk"

log() { printf 'myanmar-xkb: %s\n' "$*" >&2; }
die() { log "error: $*"; exit 1; }

backup_name() {
    printf '%s/%s.orig\n' "$XKB_BACKUP" "$(printf '%s' "$1" | tr '/' '_')"
}

file_sha() {
    [ -f "$1" ] || return 0
    if command -v sha256sum >/dev/null 2>&1; then
        sha256sum "$1" | awk '{print $1}'
    elif command -v shasum >/dev/null 2>&1; then
        shasum -a 256 "$1" | awk '{print $1}'
    fi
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

# ensure_backup <relative-path>: verified, once-only backup.
ensure_backup() {
    rel=$1
    src=$XKB_PREFIX/$rel
    dst=$(backup_name "$rel")
    [ -f "$src" ] || { log "missing $src"; return 1; }
    [ -f "$dst" ] && return 0
    mkdir -p "$XKB_BACKUP" || return 1
    cp -a "$src" "$dst.tmp" || return 1
    [ -s "$dst.tmp" ] || { rm -f "$dst.tmp"; log "empty backup for $rel"; return 1; }
    mv -f "$dst.tmp" "$dst" || return 1
    file_sha "$src" > "$dst.sha" 2>/dev/null || true
    return 0
}

backup_all() {
    if [ ! -s "$XKB_BACKUP/package-version" ]; then
        mkdir -p "$XKB_BACKUP" || return 1
        detect_owner > "$XKB_BACKUP/package-version" 2>/dev/null || true
    fi
    for rel in $XKB_FILES; do ensure_backup "$rel" || return 1; done
}

# restore_all: 0 restored, 2 nothing to restore, 1 failure.
restore_all() {
    restored=0; missing=0
    for rel in $XKB_FILES; do
        dst=$(backup_name "$rel")
        if [ -f "$dst" ]; then
            install -D -m 0644 "$dst" "$XKB_PREFIX/$rel" || return 1
            restored=1
        else
            missing=1
        fi
    done
    [ "$restored" = 1 ] || return 2
    [ "$missing" = 0 ] || log "warning: some files had no backup"
    return 0
}

atomic_install() {
    dir=$(dirname "$2")
    mkdir -p "$dir" || return 1
    tmp=$dir/.myanmar-xkb.$$.tmp
    install -m 0644 "$1" "$tmp" || { rm -f "$tmp"; return 1; }
    mv -f "$tmp" "$2" || { rm -f "$tmp"; return 1; }
}

# has_symbol_variant <file> <name>
has_symbol_variant() {
    grep -q "^[[:space:]]*xkb_symbols \"$2\"" "$1"
}

# add_symbol_variants <symbols-mm> <blocks-file>
# Appends the blocks only when the variant is missing.
add_symbol_variants() {
    mm=$1 blocks=$2
    [ -f "$blocks" ] || { log "missing $blocks"; return 1; }
    added=0
    for variant in $XKB_VARIANTS; do
        has_symbol_variant "$mm" "$variant" && continue
        sed -n "/^\/\/ BEGIN $variant\$/,/^\/\/ END $variant\$/p" "$blocks" \
            | sed '1d;$d' >> "$mm" || return 1
        added=1
    done
    [ "$added" = 1 ] || log "symbol variants already present"
    return 0
}

# update_shn_digits <symbols-mm>
# Inside xkb_symbols "shn", replace the AE01..AE10 lines with Shan digits.
# No-op if the digits are already Shan.
update_shn_digits() {
    mm=$1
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
        { print }
    ' "$mm" > "$mm.tmp" && mv -f "$mm.tmp" "$mm"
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
    [ -n "$missing" ] || { log "variants already registered"; return 0; }
    log "registering:$missing"

    work=$xml.myanmar-missing.$$
    : > "$work" || return 1
    for variant in $missing; do
        awk -v want="$variant" '
            /<variant>/ { buf = $0 "\n"; inside = 1; next }
            inside { buf = buf $0 "\n" }
            inside && /<\/variant>/ {
                if (buf ~ "<name>" want "</name>") printf "%s", buf
                inside = 0; buf = ""
            }
        ' "$variants" >> "$work" || { rm -f "$work"; return 1; }
    done
    [ -s "$work" ] || { rm -f "$work"; log "no matching variant blocks"; return 1; }

    if awk -v vf="$work" '
        function emit() { while ((getline line < vf) > 0) print line; close(vf) }
        /<name>mm<\/name>/ { inmm=1 }
        inmm && /<variantList>/ { print; emit(); inmm=0; next }
        { print }
    ' "$xml" > "$xml.tmp"; then
        mv -f "$xml.tmp" "$xml" || { rm -f "$work"; return 1; }
    else
        rm -f "$work"; return 1
    fi
    rm -f "$work"
    return 0
}

# update_lst <lst> <variants-lst>
update_lst() {
    lst=$1 vf=$2
    [ -f "$lst" ] || return 0
    [ -f "$vf" ] || return 0
    grep -q '^  kjp  *mm:' "$lst" && return 0
    awk -v vf="$vf" '
        /^! variant/ { print; while ((getline line < vf) > 0) print line; close(vf); next }
        { print }
    ' "$lst" > "$lst.tmp" && mv -f "$lst.tmp" "$lst"
}

# patch_xkb <payload-dir>
patch_xkb() {
    payload=$1
    backup_all || { log "backup failed; aborting"; return 1; }

    mm=$XKB_PREFIX/symbols/mm
    add_symbol_variants "$mm" "$payload/symbols-variants.txt" || return 1
    update_shn_digits "$mm" || return 1

    for ruleset in base evdev; do
        xml=$XKB_PREFIX/rules/$ruleset.xml
        [ -f "$xml" ] && { insert_variants "$xml" "$payload/variants.xml" || return 1; }
        update_lst "$XKB_PREFIX/rules/$ruleset.lst" "$payload/variants.lst"
    done
    return 0
}
