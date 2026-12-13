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
#   --version V         set the version of the selected stream(s) to V
#
# A version is X.Y.Z (or a tag such as xkb-vX.Y.Z). An explicit version that
# does not exist is a hard error; it never falls back to another source.
#
# Security:
#   Packages are verified against the release's SHA256SUMS.<stream> before
#   install. A checksum failure aborts; it never falls back to source.
#   Source fallbacks are pinned to the resolved release tag, not `main`.
#   https URLs are fetched with --proto '=https' --tlsv1.2 (curl) or
#   --https-only (wget). Plain http is only possible in the test harness,
#   which rewrites the base URLs below in a copy of this file.
#
# Env:
#   MYANMAR_XKB_REPO   owner/repo (default kokoye2007/myanmar-linux-keyboards)
#   MYANMAR_XKB_REF    OPT-IN override: git ref for source scripts, e.g. main.
#                      Unpinned and unverified; a warning is printed.
#   GITHUB_TOKEN       optional; sent only to the GitHub API to avoid the
#                      60 requests/hour anonymous rate limit.

set -eu

REPO=${MYANMAR_XKB_REPO:-kokoye2007/myanmar-linux-keyboards}
REF_OVERRIDE=${MYANMAR_XKB_REF:-}
RAW_BASE="https://raw.githubusercontent.com/$REPO"
RELEASE_API="https://api.github.com/repos/$REPO/releases"
DOWNLOAD_BASE="https://github.com/$REPO/releases/download"
OS_RELEASE=${MYANMAR_XKB_OS_RELEASE:-/etc/os-release}

WANT_XKB=xkb-vlatest
WANT_IBUS=ibus-vlatest
STREAM=both
UNINSTALL=false
SOURCE=false
DRY=false
ASSUME_YES=false

# Single cleanup list (newline separated) for every temp dir we create.
CLEANUP_DIRS=
cleanup() {
    set +e
    oldifs=$IFS
    IFS='
'
    set -f
    for d in $CLEANUP_DIRS; do
        [ -n "$d" ] && rm -rf -- "$d"
    done
    set +f
    IFS=$oldifs
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM HUP

# new_tmpdir -> sets TMPD (must be called in the main shell, not in $(...)).
new_tmpdir() {
    TMPD=$(mktemp -d) || { err "mktemp failed"; exit 1; }
    CLEANUP_DIRS="$CLEANUP_DIRS
$TMPD"
}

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
        --version) shift; WANT_XKB=${1:?missing value}; WANT_IBUS=$1 ;;
        --version=*) WANT_XKB=${1#*=}; WANT_IBUS=${1#*=} ;;
        -h|--help) sed -n '2,/^$/p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
        *) printf 'unknown option: %s\n' "$1" >&2; exit 2 ;;
    esac
    shift
done

say() { printf '%s\n' "$*"; }
err() { printf 'error: %s\n' "$*" >&2; }
warn() { printf 'warning: %s\n' "$*" >&2; }

# --- platform -----------------------------------------------------------------

os_id() {
    if [ -r "$OS_RELEASE" ]; then
        # shellcheck disable=SC1090,SC1091
        (. "$OS_RELEASE"; printf '%s' "${ID:-unknown}")
    else
        printf 'unknown'
    fi
}
os_like() {
    if [ -r "$OS_RELEASE" ]; then
        # shellcheck disable=SC1090,SC1091
        (. "$OS_RELEASE"; printf '%s' "${ID_LIKE:-}")
    else
        printf ''
    fi
}
os_version() {
    if [ -r "$OS_RELEASE" ]; then
        # shellcheck disable=SC1090,SC1091
        (. "$OS_RELEASE"; printf '%s' "${VERSION_ID:-unknown}")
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

VERSION_RE='^[0-9]+\.[0-9]+\.[0-9]+$'
FETCH_NOT_FOUND=44

# fetch <url> <dest> [bearer-token]
#   Returns 0 on success, 44 when the server answered HTTP 404 (curl only), or
#   another non-zero status for any other failure. The token is only ever sent
#   by callers that pass it (the GitHub API call).
fetch() {
    f_url=$1 f_dest=$2 f_token=${3:-}
    if command -v curl >/dev/null 2>&1; then
        set -- -fsS --retry 3 -w '%{http_code}'
        case $f_url in
            https://*) set -- "$@" --proto '=https' --proto-redir '=https' --tlsv1.2 ;;
        esac
        if [ -n "$f_token" ]; then set -- "$@" -H "Authorization: Bearer $f_token"; fi
        f_rc=0
        f_code=$(curl "$@" -o "$f_dest" "$f_url") || f_rc=$?
        if [ "$f_rc" -eq 0 ]; then return 0; fi
        if [ "$f_code" = 404 ]; then return "$FETCH_NOT_FOUND"; fi
        return "$f_rc"
    elif command -v wget >/dev/null 2>&1; then
        # wget cannot distinguish 404 from other HTTP errors here; all failures
        # are reported as generic (fatal) download errors.
        set -- -q --tries=3
        case $f_url in
            https://*) set -- "$@" --https-only ;;
        esac
        if [ -n "$f_token" ]; then set -- "$@" --header="Authorization: Bearer $f_token"; fi
        wget "$@" -O "$f_dest" "$f_url"
    else
        err "need curl or wget"; exit 1
    fi
}

# load_releases -> fetches the release list once into RELEASES_FILE.
# Any API/network failure is fatal: it is NOT the same as "no release".
RELEASES_FILE=
load_releases() {
    [ -z "$RELEASES_FILE" ] || return 0
    new_tmpdir
    f=$TMPD/releases.json
    rc=0
    fetch "$RELEASE_API?per_page=100" "$f" "${GITHUB_TOKEN:-}" 2>/dev/null || rc=$?
    if [ "$rc" -ne 0 ]; then
        err "could not list releases from the GitHub API ($RELEASE_API, status $rc)."
        err "This is a network or API failure (for example the anonymous rate limit of 60 requests/hour), not a missing release."
        err "Retry later, set GITHUB_TOKEN, or pass an explicit --version X.Y.Z."
        exit 1
    fi
    RELEASES_FILE=$f
}

# latest_tag <stream> -> newest X-vN.N.N tag for that stream, or empty if the
# release list genuinely has none. Requires load_releases to have succeeded.
latest_tag() {
    grep -o '"tag_name"[[:space:]]*:[[:space:]]*"[^"]*"' "$RELEASES_FILE" \
        | sed 's/.*"\([^"]*\)"$/\1/' \
        | grep -E "^${1}-v[0-9]+\.[0-9]+\.[0-9]+\$" | head -1 || true
}

# asset_version <tag> -> the bare version used in artifact filenames.
asset_version() {
    printf '%s' "${1#*-v}"
}

is_latest() {
    case $1 in latest|*-vlatest) return 0 ;; *) return 1 ;; esac
}

# explicit_tag <stream> <want> -> prints the validated tag for an explicit
# version ("1.0.0" or "<stream>-v1.0.0"); exits 2 if the string is invalid.
explicit_tag() {
    stream=$1 want=$2
    case $want in
        "${stream}"-v*) ver=${want#*-v} ;;
        *) ver=$want ;;
    esac
    if ! printf '%s' "$ver" | grep -Eq "$VERSION_RE"; then
        err "invalid $stream version '$want' (expected X.Y.Z or ${stream}-vX.Y.Z)"
        exit 2
    fi
    printf '%s-v%s' "$stream" "$ver"
}

# check_want <stream> <want> -> reject bad input before doing anything.
check_want() {
    if is_latest "$2"; then return 0; fi
    explicit_tag "$1" "$2" >/dev/null
}

# resolve_stream_tag <stream> <want> -> sets RESOLVED_STREAM / RESOLVED_TAG.
# RESOLVED_TAG is empty only when the API answered and there is no release.
RESOLVED_STREAM=
RESOLVED_TAG=
resolve_stream_tag() {
    stream=$1 want=$2
    [ "$RESOLVED_STREAM" != "$stream" ] || return 0
    if is_latest "$want"; then
        load_releases
        RESOLVED_TAG=$(latest_tag "$stream")
    else
        RESOLVED_TAG=$(explicit_tag "$stream" "$want") || exit $?
    fi
    RESOLVED_STREAM=$stream
}

# want_for <stream>
want_for() { if [ "$1" = xkb ]; then printf '%s' "$WANT_XKB"; else printf '%s' "$WANT_IBUS"; fi; }

# --- installers ---------------------------------------------------------------

# use_source_ref <stream> -> sets SRC_REF, the ref scripts are fetched from.
# Pinned to the release tag. MYANMAR_XKB_REF is an explicit, warned override.
SRC_REF=
use_source_ref() {
    if [ -n "$REF_OVERRIDE" ]; then
        if ! printf '%s' "$REF_OVERRIDE" | grep -Eq '^[A-Za-z0-9._/-]+$'; then
            err "invalid MYANMAR_XKB_REF"; exit 2
        fi
        warn "MYANMAR_XKB_REF=$REF_OVERRIDE: running UNPINNED, unverified scripts from that ref as root."
        SRC_REF=$REF_OVERRIDE
        return 0
    fi
    resolve_stream_tag "$1" "$(want_for "$1")"
    if [ -z "$RESOLVED_TAG" ]; then
        err "no $1 release exists to pin the source install to."
        err "To install from the unreleased branch anyway (unverified), set MYANMAR_XKB_REF=main."
        exit 1
    fi
    SRC_REF=$RESOLVED_TAG
    say "  source scripts pinned to $SRC_REF"
}

fetch_tree() {
    # fetch_tree <dest-dir> <relative-path...>
    dest=$1; shift
    for rel in "$@"; do
        mkdir -p "$dest/$(dirname "$rel")"
        fetch "$RAW_BASE/$SRC_REF/installers/unofficial/$rel" "$dest/$rel" \
            || { err "could not fetch $rel at $SRC_REF"; return 1; }
    done
}

install_xkb_source() {
    if [ "$DRY" = true ]; then
        say "would fetch install-xkb-system.sh and patch the XKB files"
        return 0
    fi
    use_source_ref xkb
    say "Installing XKB layouts by patching the system files..."
    new_tmpdir; tmp=$TMPD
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
    use_source_ref ibus
    say "Installing IBus engines from source..."
    new_tmpdir; tmp=$TMPD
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

# verify_checksum <stream> <tag> <file> -> 0 only if SHA256SUMS.<stream> from
# the same release lists the file and the hash matches.
verify_checksum() {
    stream=$1 tag=$2 file=$3
    name=$(basename "$file")
    sums=$(dirname "$file")/SHA256SUMS.$stream
    fetch "$DOWNLOAD_BASE/$tag/SHA256SUMS.$stream" "$sums" \
        || { err "could not fetch SHA256SUMS.$stream for $tag; refusing to install an unverified package"; return 1; }
    expected=$(awk -v f="$name" '{n=$2; sub(/^\*/, "", n); if (n == f) { print $1; exit }}' "$sums")
    if ! printf '%s' "$expected" | grep -Eq '^[0-9A-Fa-f]{64}$'; then
        err "SHA256SUMS.$stream has no valid entry for $name; refusing to install"
        return 1
    fi
    have=$(sha256sum "$file" | awk '{print $1}')
    expected=$(printf '%s' "$expected" | tr 'A-F' 'a-f')
    if [ "$have" != "$expected" ]; then
        err "CHECKSUM MISMATCH for $name (expected $expected, got $have); aborting"
        return 1
    fi
    say "  checksum OK ($name)"
}

# install_package <stream> <family> <tag> <explicit>
#   0 installed; 10 package genuinely absent for an unpinned (latest) request,
#   caller may fall back to source; anything else is fatal.
install_package() {
    stream=$1 fam=$2 tag=$3 explicit=$4
    ver=$(asset_version "$tag")
    pkg=$(package_name "$stream" "$fam" "$ver") || return 1
    url="$DOWNLOAD_BASE/$tag/$pkg"
    say "  downloading $pkg from $tag"
    if [ "$DRY" = true ]; then
        say "  would install: $url (after verifying SHA256SUMS.$stream)"
        return 0
    fi
    require_cmd sha256sum
    new_tmpdir; tmp=$TMPD
    rc=0
    fetch "$url" "$tmp/$pkg" || rc=$?
    if [ "$rc" -eq "$FETCH_NOT_FOUND" ] && [ "$explicit" != true ]; then
        err "release $tag has no $pkg"
        return 10
    elif [ "$rc" -ne 0 ]; then
        err "could not download $pkg from $tag (status $rc)"
        return 1
    fi
    verify_checksum "$stream" "$tag" "$tmp/$pkg" || return 1
    case $fam in
        deb) apt-get install -y "$tmp/$pkg" ;;
        rpm)
            if command -v dnf >/dev/null 2>&1; then dnf install -y "$tmp/$pkg"
            else yum install -y "$tmp/$pkg"; fi ;;
    esac
}

install_source_for() {
    if [ "$1" = xkb ]; then install_xkb_source; else install_ibus_source; fi
}

install_stream() {
    stream=$1 want=$2
    if [ "$SOURCE" = true ]; then
        install_source_for "$stream"
        return
    fi
    explicit=true
    if is_latest "$want"; then explicit=false; fi
    resolve_stream_tag "$stream" "$want"
    tag=$RESOLVED_TAG
    if [ -z "$tag" ]; then
        say "  no $stream release found; falling back to source install"
        install_source_for "$stream"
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
            install_source_for "$stream"
            return ;;
    esac
    rc=0
    install_package "$stream" "$fam" "$tag" "$explicit" || rc=$?
    case $rc in
        0) ;;
        10) say "  no package for $tag; installing from source pinned to it"
            install_source_for "$stream" ;;
        *) err "$stream package install failed; stopping (no source fallback)."
           err "Check the package manager state before retrying."
           exit 1 ;;
    esac
}

# --- main ---------------------------------------------------------------------

main() {
    fam=$(family); id=$(os_id); ver=$(os_version); a=$(arch)
    case $STREAM in
        xkb) check_want xkb "$WANT_XKB" ;;
        ibus) check_want ibus "$WANT_IBUS" ;;
        both) check_want xkb "$WANT_XKB"; check_want ibus "$WANT_IBUS" ;;
    esac
    say "Myanmar keyboards installer"
    say "  distribution: $id $ver ($fam, $a)"
    say "  streams:      $STREAM"
    say "  source:       $REPO @ ${REF_OVERRIDE:-release tag}"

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
        # Under `curl ... | sudo sh` stdin is the script itself, so ask on the
        # terminal instead; with no terminal at all, require --yes.
        printf 'Continue? [y/N] '
        if [ -t 0 ]; then
            read -r ans || ans=n
        elif (: </dev/tty) 2>/dev/null; then
            read -r ans </dev/tty || ans=n
        else
            printf '\n'
            err 'no terminal to confirm on; re-run with --yes'
            exit 1
        fi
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
