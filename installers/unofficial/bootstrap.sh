#!/bin/sh
# One-line installer for the Myanmar XKB variants.
#
#   curl -fsSL https://raw.githubusercontent.com/kokoye2007/myanmar-linux-keyboards/unofficial-installer/installers/unofficial/bootstrap.sh | sudo sh
#
# Picks the native package for the distribution when one is available and falls
# back to patching the XKB files directly. Verifies the platform, backs up the
# originals, and never needs a git clone.
#
# Options (pass after `sh -s --`):
#   --uninstall     restore the original XKB files
#   --source        always patch files directly, even if a package exists
#   --dry-run       print what would happen, change nothing
#   --yes           do not prompt
#   --version V     install a specific release (default: latest)
#
# Env:
#   MYANMAR_XKB_REPO   owner/repo (default kokoye2007/myanmar-linux-keyboards)
#   MYANMAR_XKB_REF    git ref for raw scripts (default unofficial-installer)

set -eu

REPO=${MYANMAR_XKB_REPO:-kokoye2007/myanmar-linux-keyboards}
REF=${MYANMAR_XKB_REF:-unofficial-installer}
RAW="https://raw.githubusercontent.com/$REPO/$REF"
RELEASE_API="https://api.github.com/repos/$REPO/releases/latest"

WANT_VERSION=latest
UNINSTALL=false
SOURCE=false
DRY=false
ASSUME_YES=false

while [ $# -gt 0 ]; do
    case $1 in
        --uninstall) UNINSTALL=true ;;
        --source) SOURCE=true ;;
        --dry-run) DRY=true ;;
        --yes|-y) ASSUME_YES=true ;;
        --version) shift; WANT_VERSION=${1:?missing version} ;;
        --version=*) WANT_VERSION=${1#*=} ;;
        -h|--help) sed -n '2,22p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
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

# --- actions ------------------------------------------------------------------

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

latest_version() {
    tmp=$(mktemp)
    fetch "$RELEASE_API" "$tmp" 2>/dev/null || { rm -f "$tmp"; echo ''; return; }
    # Avoid a JSON parser dependency: first "tag_name" wins.
    sed -n 's/.*"tag_name"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' "$tmp" | head -1
    rm -f "$tmp"
}

install_source() {
    if [ "$DRY" = true ]; then
        say "would fetch install-xkb-system.sh and patch the XKB files"
        return 0
    fi
    say "Installing by patching the system XKB files..."
    tmp=$(mktemp -d)
    trap 'rm -rf -- "$tmp"' EXIT
    fetch "$RAW/installers/unofficial/install-xkb-system.sh" "$tmp/install.sh"
    mkdir -p "$tmp/payload"
    for f in lib-myanmar-xkb.sh payload/symbols-variants.txt payload/variants.xml payload/variants.lst; do
        mkdir -p "$tmp/$(dirname "$f")"
        fetch "$RAW/installers/unofficial/$f" "$tmp/$f"
    done
    chmod +x "$tmp/install.sh"
    if [ -n "${XKB_ROOT:-}" ]; then export XKB_ROOT; fi
    sh "$tmp/install.sh" "$@" || { err "source install failed"; exit 1; }
}

install_package() {
    fam=$1
    tag=$2
    case $fam in
        deb)
            pkg="myanmar-xkb-unofficial_${tag}_all.deb"
            url="https://github.com/$REPO/releases/download/$tag/$pkg"
            say "Downloading $pkg..."
            tmp=$(mktemp -d); trap 'rm -rf -- "$tmp"' EXIT
            fetch "$url" "$tmp/$pkg" || { err "no .deb for $tag; try --source"; exit 1; }
            if [ "$DRY" = true ]; then say "would run: apt-get install $tmp/$pkg"; return; fi
            apt-get install -y "$tmp/$pkg"
            ;;
        rpm)
            pkg="myanmar-xkb-unofficial-${tag}-1.noarch.rpm"
            url="https://github.com/$REPO/releases/download/$tag/$pkg"
            say "Downloading $pkg..."
            tmp=$(mktemp -d); trap 'rm -rf -- "$tmp"' EXIT
            fetch "$url" "$tmp/$pkg" || { err "no .rpm for $tag; try --source"; exit 1; }
            if [ "$DRY" = true ]; then say "would run: dnf install $tmp/$pkg"; return; fi
            if command -v dnf >/dev/null 2>&1; then dnf install -y "$tmp/$pkg"
            else yum install -y "$tmp/$pkg"; fi
            ;;
        pacman)
            say "Arch has no repository; installing by patching the XKB files."
            install_source "$@"
            ;;
        *)
            say "Unrecognised distribution; using the generic file patcher."
            install_source "$@"
            ;;
    esac
}

main() {
    fam=$(family); id=$(os_id); ver=$(os_version); a=$(arch)
    say "Myanmar XKB installer"
    say "  distribution: $id $ver ($fam, $a)"
    say "  source:       $REPO @ $REF"

    if [ "$UNINSTALL" = true ]; then
        if [ -z "${XKB_ROOT:-}" ]; then need_root; fi
        install_source --uninstall
        return
    fi

    if [ "$fam" = unknown ]; then
        say "  warning: unknown distribution; the generic patcher will be used."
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

    if [ "$SOURCE" = true ] || [ "$fam" = unknown ]; then
        install_source
        return
    fi

    tag=$WANT_VERSION
    if [ "$tag" = latest ]; then
        tag=$(latest_version)
        if [ -z "$tag" ]; then
            say "  no release found; falling back to source install"
            install_source
            return
        fi
        say "  latest release: $tag"
    fi
    if [ "$DRY" = true ]; then
        say "would download and install the $fam package for $tag"
        return 0
    fi
    install_package "$fam" "$tag"
}

main
