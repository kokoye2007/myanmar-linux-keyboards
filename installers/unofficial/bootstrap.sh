#!/bin/sh
# One-line installer for the Myanmar XKB layouts and IBus engines.
#
#   curl -fsSL https://raw.githubusercontent.com/kokoye2007/myanmar-linux-keyboards/main/installers/unofficial/bootstrap.sh | sudo sh
#
# Detects the distribution, then installs the native package for each requested
# stream (XKB and/or IBus). Falls back to patching files directly when no package
# is available. No git clone.
#
# Options (pass after `sh -s --`):
#   --xkb           install only the XKB layouts
#   --ibus          install only the IBus engines
#   --both          install both (default)
#   --uninstall     restore the original XKB files and remove the engines
#   --source        patch/copy files directly instead of using packages
#   --dry-run       print what would happen, change nothing
#   --yes           do not prompt
#   --xkb-version V     XKB release tag or version (default: latest)
#   --ibus-version V    IBus release tag or version (default: latest)
#   --version V         set both streams to V
#
# Env:
#   MYANMAR_XKB_REPO   owner/repo (default kokoye2007/myanmar-linux-keyboards)
#   MYANMAR_XKB_REF    git ref for raw scripts (default main)

set -eu

REPO=${MYANMAR_XKB_REPO:-kokoye2007/myanmar-linux-keyboards}
REF=${MYANMAR_XKB_REF:-main}
RAW="https://raw.githubusercontent.com/$REPO/$REF"
RELEASE_API="https://api.github.com/repos/$REPO/releases"

WANT_XKB=xkb-vlatest
WANT_IBUS=ibus-vlatest
STREAM=both
UNINSTALL=false
SOURCE=false
DRY=false
ASSUME_YES=false

while [ $# -gt 0 ]; do
    case $1 in
        --xkb) STREAM=xkb ;;
        --ibus) STREAM=ibus ;;
        --both) STREAM=both ;;
        --uninstall) UNINSTALL=true ;;
        --source) SOURCE=true ;;
        --dry-run) DRY=true ;;
        --yes|-y) ASSUME_YES=true ;;
        --xkb-version) shift; WANT_XKB=${1:?missing value} ;;
        --xkb-version=*) WANT_XKB=${1#*=} ;;
        --ibus-version) shift; WANT_IBUS=${1:?missing value} ;;
        --ibus-version=*) WANT_IBUS=${1#*=} ;;
        --version) shift; WANT_XKB=$1; WANT_IBUS=$1 ;;
        --version=*) WANT_XKB=${1#*=}; WANT_IBUS=${1#*=} ;;
        -h|--help) sed -n '2,26p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
        *) echo "unknown option: $1" >&2; exit 2 ;;
    esac
    shift
done

say() { printf '%s\n' "$*"; }
err() { printf 'error: %s\n' "$*" >&2; }

# --- platform -----------------------------------------------------------------

os_id() {
    if [ -r /etc/os-release ]; then
        # shellcheck disable=SC1091
        (. /etc/os-release; printf '%s' "${ID:-unknown}")
    else
        printf 'unknown'
    fi
}
os_like() {
    if [ -r /etc/os-release ]; then
        # shellcheck disable=SC1091
        (. /etc/os-release; printf '%s' "${ID_LIKE:-}")
    else
        printf ''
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
family() {
    id=$(os_id); like=$(os_like)
    case "$id $like" in
        *debian*|*ubuntu*|*linuxmint*|*pop*|*elementary*|*kali*|*raspbian*|*devuan*) echo deb ;;
        *fedora*|*rhel*|*centos*|*rocky*|*almalinux*|*ol*|*amzn*|*opensuse*|*suse*|*mageia*) echo rpm ;;
        *arch*|*manjaro*|*endeavouros*|*garuda*) echo pacman ;;
        *) echo unknown ;;
    esac
}
arch() { uname -m; }

need_root() {
    [ "$(id -u)" -eq 0 ] || { err "run as root: sudo sh"; exit 1; }
}

require_cmd() {
    command -v "$1" >/dev/null 2>&1 || { err "missing command: $1"; exit 1; }
}

# --- release helpers ----------------------------------------------------------

fetch() {
    # fetch <url> <dest>
    if command -v curl >/dev/null 2>&1; then
        curl -fsSL --retry 3 -o "$2" "$1"
    elif command -v wget >/dev/null 2>&1; then
        wget -qO "$2" "$1"
    else
        err "need curl or wget"; exit 1
    fi
}

# latest_tag <stream> -> newest tag for that stream (xkb-v… or ibus-v…), or empty
latest_tag() {
    stream=$1
    tmp=$(mktemp)
    if ! fetch "$RELEASE_API?per_page=100" "$tmp" 2>/dev/null; then
        rm -f "$tmp"; return 0
    fi
    # Collect tag_name values and keep the newest for this stream. Releases are
    # returned newest-first, so the first match wins.
    sed -n 's/.*"tag_name"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' "$tmp" \
        | grep "^${stream}-v" | head -1
    rm -f "$tmp"
}

# asset_version <tag> -> the bare version used in artifact filenames.
# Tags look like xkb-v1.0.0; artifacts are myanmar-xkb-unofficial_1.0.0_all.deb.
asset_version() {
    printf '%s' "${1#*-v}"
}

# resolve_tag <stream> <want>
#   want is "latest", a bare version "1.0.0", or a full tag "xkb-v1.0.0".
#   Prints the full tag; empty if it cannot be resolved.
resolve_tag() {
    stream=$1 want=$2
    case $want in
        latest|*-vlatest) latest_tag "$stream" ;;
        "${stream}"-v*) printf '%s' "$want" ;;
        *) printf '%s-v%s' "$stream" "$want" ;;
    esac
}

# --- installers ---------------------------------------------------------------

fetch_tree() {
    # fetch_tree <dest-dir> <relative-path...>
    dest=$1; shift
    for rel in "$@"; do
        mkdir -p "$dest/$(dirname "$rel")"
        fetch "$RAW/installers/unofficial/$rel" "$dest/$rel" \
            || { err "could not fetch $rel"; return 1; }
    done
}

install_xkb_source() {
    if [ "$DRY" = true ]; then
        say "would fetch install-xkb-system.sh and patch the XKB files"
        return 0
    fi
    say "Installing XKB layouts by patching the system files..."
    tmp=$(mktemp -d)
    trap 'rm -rf -- "$tmp"' EXIT
    fetch_tree "$tmp" install-xkb-system.sh lib-myanmar-xkb.sh \
        payload/symbols-variants.txt payload/variants.xml payload/variants.lst \
        || exit 1
    chmod +x "$tmp/install-xkb-system.sh"
    if [ -n "${XKB_ROOT:-}" ]; then export XKB_ROOT; fi
    sh "$tmp/install-xkb-system.sh" "$@" || { err "XKB source install failed"; exit 1; }
}

install_ibus_source() {
    if [ "$DRY" = true ]; then
        say "would fetch the IBus engines and install them"
        return 0
    fi
    say "Installing IBus engines from source..."
    tmp=$(mktemp -d)
    trap 'rm -rf -- "$tmp"' EXIT
    fetch_tree "$tmp" ibus/install-ibus-system.sh ibus/build-ibus.sh || exit 1
    # build-ibus.sh expects to live at installers/unofficial/ibus/ inside a tree
    # that also has scripts/ and icons/; the system installer fetches those.
    chmod +x "$tmp/ibus/install-ibus-system.sh"
    if [ -n "${XKB_ROOT:-}" ]; then export XKB_ROOT; fi
    sh "$tmp/ibus/install-ibus-system.sh" "$@" || { err "IBus source install failed"; exit 1; }
}

# package_name <stream> <family> <version>
package_name() {
    stream=$1 fam=$2 ver=$3
    case $stream/$fam in
        xkb/deb) printf 'myanmar-xkb-unofficial_%s_all.deb' "$ver" ;;
        xkb/rpm) printf 'myanmar-xkb-unofficial-%s-1.noarch.rpm' "$ver" ;;
        ibus/deb) printf 'myanmar-ibus-unofficial_%s_all.deb' "$ver" ;;
        ibus/rpm) printf 'myanmar-ibus-unofficial-%s-1.noarch.rpm' "$ver" ;;
        *) return 1 ;;
    esac
}

install_package() {
    stream=$1 fam=$2 tag=$3
    ver=$(asset_version "$tag")
    pkg=$(package_name "$stream" "$fam" "$ver") || return 1
    url="https://github.com/$REPO/releases/download/$tag/$pkg"
    say "  downloading $pkg from $tag"
    if [ "$DRY" = true ]; then
        say "  would install: $url"
        return 0
    fi
    tmp=$(mktemp -d); trap 'rm -rf -- "$tmp"' EXIT
    fetch "$url" "$tmp/$pkg" || { err "no $stream package for $tag"; return 1; }
    case $fam in
        deb) apt-get install -y "$tmp/$pkg" ;;
        rpm)
            if command -v dnf >/dev/null 2>&1; then dnf install -y "$tmp/$pkg"
            else yum install -y "$tmp/$pkg"; fi ;;
    esac
}

install_stream() {
    stream=$1 want=$2
    if [ "$SOURCE" = true ]; then
        if [ "$stream" = xkb ]; then install_xkb_source; else install_ibus_source; fi
        return
    fi
    tag=$(resolve_tag "$stream" "$want")
    if [ -z "$tag" ]; then
        say "  no $stream release found; falling back to source install"
        if [ "$stream" = xkb ]; then install_xkb_source; else install_ibus_source; fi
        return
    fi
    fam=$(family)
    case $stream/$fam in
        xkb/pacman)
            say "  Arch has no XKB repository; patching files."
            install_xkb_source; return ;;
        ibus/pacman)
            say "  Arch has no IBus repository; installing from source."
            install_ibus_source; return ;;
        */unknown)
            say "  unknown distribution; installing $stream from source."
            if [ "$stream" = xkb ]; then install_xkb_source; else install_ibus_source; fi
            return ;;
    esac
    install_package "$stream" "$fam" "$tag" \
        || { say "  package install failed; trying source"; \
             if [ "$stream" = xkb ]; then install_xkb_source; else install_ibus_source; fi; }
}

# --- main ---------------------------------------------------------------------

main() {
    fam=$(family); id=$(os_id); ver=$(os_version); a=$(arch)
    say "Myanmar keyboards installer"
    say "  distribution: $id $ver ($fam, $a)"
    say "  streams:      $STREAM"
    say "  source:       $REPO @ $REF"

    if [ "$UNINSTALL" = true ]; then
        if [ -z "${XKB_ROOT:-}" ]; then need_root; fi
        case $STREAM in
            xkb) install_xkb_source --uninstall ;;
            ibus) install_ibus_source --uninstall ;;
            both)
                install_ibus_source --uninstall || true
                install_xkb_source --uninstall ;;
        esac
        return
    fi

    if [ "$DRY" = true ]; then
        say "  mode: dry run (no changes)"
    elif [ "$ASSUME_YES" != true ]; then
        printf 'Continue? [y/N] '
        read -r ans || ans=n
        case $ans in y|Y|yes|YES) : ;; *) say 'aborted'; exit 1 ;; esac
    fi

    if [ "$DRY" != true ] && [ -z "${XKB_ROOT:-}" ]; then need_root; fi
    require_cmd mktemp

    case $STREAM in
        xkb) install_stream xkb "$WANT_XKB" ;;
        ibus) install_stream ibus "$WANT_IBUS" ;;
        both)
            install_stream xkb "$WANT_XKB"
            install_stream ibus "$WANT_IBUS" ;;
    esac
    say "Done."
}

main
