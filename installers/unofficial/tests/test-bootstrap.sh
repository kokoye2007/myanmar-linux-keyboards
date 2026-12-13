#!/usr/bin/env bash
# Exercise bootstrap.sh end-to-end against a local HTTP server and a fake root.
# Verifies platform detection, fetch, patch, backup, dry-run, checksum
# verification, tag pinning and the hard-failure paths.
set -euo pipefail

repo=$(realpath -- "$(dirname -- "$0")/../../..")
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"; [ -n "${srv:-}" ] && kill "$srv" 2>/dev/null || true' EXIT

# Fake GitHub: raw scripts under raw/<ref>/, release API at api/releases,
# release assets under dl/<tag>/. The server answers /api/releases with the
# status in srv/.api_status when that file exists (to simulate 403/500).
srv_root=$tmp/srv
tree=$srv_root/raw/xkb-v1.0.0/installers/unofficial
mkdir -p "$tree/payload" "$tree/ibus" "$srv_root/api" "$srv_root/dl"
cp "$repo/installers/unofficial/install-xkb-system.sh" \
   "$repo/installers/unofficial/lib-myanmar-xkb.sh" "$tree/"
cp "$repo/installers/unofficial/payload/"* "$tree/payload/"
# IBus stream: serve the installer and the raw sources it fetches.
cp "$repo/installers/unofficial/ibus/install-ibus-system.sh" \
   "$repo/installers/unofficial/ibus/build-ibus.sh" "$tree/ibus/"
for d in scripts icons; do cp -r "$repo/$d" "$srv_root/raw/xkb-v1.0.0/"; done

cat >"$tmp/server.py" <<'PY'
import http.server, os, sys
root, port = sys.argv[1], int(sys.argv[2])
class H(http.server.SimpleHTTPRequestHandler):
    def __init__(self, *a, **k):
        super().__init__(*a, directory=root, **k)
    def do_GET(self):
        flag = os.path.join(root, ".api_status")
        if self.path.startswith("/api/releases") and os.path.exists(flag):
            self.send_error(int(open(flag).read().strip()))
            return
        super().do_GET()
    def log_message(self, *a):
        pass
http.server.ThreadingHTTPServer(("127.0.0.1", port), H).serve_forever()
PY
port=$(( (RANDOM % 20000) + 20000 ))
python3 "$tmp/server.py" "$srv_root" "$port" &
srv=$!
sleep 1

# Release assets. xkb-v1.0.0: good checksum. 1.0.1: wrong checksum.
# 1.0.2: package but no SHA256SUMS.xkb. 1.0.3: sums lack the package's line.
mkpkg() { # mkpkg <ver> <sums-mode>
    d=$srv_root/dl/xkb-v$1
    mkdir -p "$d"
    f=myanmar-xkb-unofficial_$1_all.deb
    printf 'fake deb %s\n' "$1" >"$d/$f"
    case $2 in
        good) (cd "$d" && sha256sum "$f" >SHA256SUMS.xkb) ;;
        bad) printf '%s  %s\n' "$(printf 'x' | sha256sum | awk '{print $1}')" "$f" >"$d/SHA256SUMS.xkb" ;;
        noline) printf '%s  other.deb\n' "$(printf 'x' | sha256sum | awk '{print $1}')" >"$d/SHA256SUMS.xkb" ;;
        none) : ;;
    esac
}
mkpkg 1.0.0 good; mkpkg 1.0.1 bad; mkpkg 1.0.2 none; mkpkg 1.0.3 noline
releases() { # releases <tag...> -> API JSON, newest first
    { printf '['; sep=; for t in "$@"; do printf '%s{"tag_name": "%s"}' "$sep" "$t"; sep=,; done; printf ']\n'; } \
        >"$srv_root/api/releases"
}
releases xkb-v1.0.0

# Rewrite the three GitHub base URLs to the local server (plain http, so the
# https-only transport flags are not applied to them).
sed -e "s|^RAW_BASE=.*|RAW_BASE=\"http://127.0.0.1:$port/raw\"|" \
    -e "s|^RELEASE_API=.*|RELEASE_API=\"http://127.0.0.1:$port/api/releases\"|" \
    -e "s|^DOWNLOAD_BASE=.*|DOWNLOAD_BASE=\"http://127.0.0.1:$port/dl\"|" \
    "$repo/installers/unofficial/bootstrap.sh" > "$tmp/bootstrap.sh"
for k in RAW_BASE RELEASE_API DOWNLOAD_BASE; do
    grep -q "^$k=.*127.0.0.1:$port" "$tmp/bootstrap.sh" || { echo "sed did not rewrite $k"; exit 1; }
done

# Fake apt-get (logs, optionally fails) and a Debian os-release.
mkdir -p "$tmp/bin"
cat >"$tmp/bin/apt-get" <<'APT'
#!/bin/sh
echo "apt-get $*" >>"$APT_LOG"
[ -z "${FAKE_APT_FAIL:-}" ]
APT
chmod +x "$tmp/bin/apt-get"
printf 'ID=debian\nVERSION_ID=12\n' >"$tmp/os-release"
export APT_LOG=$tmp/apt.log MYANMAR_XKB_OS_RELEASE=$tmp/os-release
: >"$APT_LOG"

root=$tmp/root
mkdir -p "$root/usr/share/X11/xkb/symbols" "$root/usr/share/X11/xkb/rules"
cp /usr/share/X11/xkb/symbols/mm "$root/usr/share/X11/xkb/symbols/mm"
cp /usr/share/X11/xkb/rules/base.xml /usr/share/X11/xkb/rules/evdev.xml \
   "$root/usr/share/X11/xkb/rules/"
orig=$(sha256sum "$root/usr/share/X11/xkb/symbols/mm" | awk '{print $1}')

# Dry run changes nothing.
XKB_ROOT=$root sh "$tmp/bootstrap.sh" --xkb --dry-run --yes >"$tmp/dry" 2>&1
grep -q 'mode: dry run' "$tmp/dry" || { echo 'dry run not reported'; exit 1; }
[ "$(sha256sum "$root/usr/share/X11/xkb/symbols/mm" | awk '{print $1}')" = "$orig" ] \
    || { echo 'dry run modified files'; exit 1; }

# Source install.
XKB_ROOT=$root sh "$tmp/bootstrap.sh" --xkb --source --yes >"$tmp/out" 2>&1 \
    || { cat "$tmp/out"; exit 1; }
grep -q 'distribution: ' "$tmp/out" || { echo 'no platform line'; exit 1; }
for v in kjp ksw pwo blk; do
    grep -q "xkb_symbols \"$v\"" "$root/usr/share/X11/xkb/symbols/mm" \
        || { echo "missing $v"; exit 1; }
done
[ -f "$root/var/backups/myanmar-xkb/symbols_mm.orig" ] || { echo 'no backup'; exit 1; }

# Uninstall restores.
XKB_ROOT=$root sh "$tmp/bootstrap.sh" --xkb --uninstall --yes >"$tmp/out2" 2>&1 \
    || { cat "$tmp/out2"; exit 1; }
[ "$(sha256sum "$root/usr/share/X11/xkb/symbols/mm" | awk '{print $1}')" = "$orig" ] \
    || { echo 'uninstall did not restore'; exit 1; }

# ---- hardening cases ---------------------------------------------------------
mm=$root/usr/share/X11/xkb/symbols/mm
mm_sum() { sha256sum "$mm" | awk '{print $1}'; }
# run <out-file> <args...>: bootstrap as the fake root with fake apt-get on PATH.
run() {
    o=$1; shift
    PATH=$tmp/bin:$PATH XKB_ROOT=$root sh "$tmp/bootstrap.sh" --yes "$@" >"$o" 2>&1
}
expect_fail() { # expect_fail <name> <pattern> <args...>
    n=$1 pat=$2; shift 2
    if run "$tmp/$n.out" "$@"; then cat "$tmp/$n.out"; echo "$n: expected failure"; exit 1; fi
    grep -q -- "$pat" "$tmp/$n.out" || { cat "$tmp/$n.out"; echo "$n: missing '$pat'"; exit 1; }
    [ ! -s "$APT_LOG" ] || { cat "$APT_LOG"; echo "$n: package manager was invoked"; exit 1; }
    [ "$(mm_sum)" = "$orig" ] || { echo "$n: fell back to source install"; exit 1; }
}

# Checksum match installs via apt-get, and does not touch the XKB files.
run "$tmp/ok.out" --xkb || { cat "$tmp/ok.out"; echo 'checksum-ok install failed'; exit 1; }
grep -q 'checksum OK' "$tmp/ok.out" || { echo 'no checksum confirmation'; exit 1; }
grep -q 'apt-get install -y .*myanmar-xkb-unofficial_1.0.0_all.deb' "$APT_LOG" \
    || { echo 'package not installed'; exit 1; }
[ "$(mm_sum)" = "$orig" ] || { echo 'package path patched files'; exit 1; }
: >"$APT_LOG"

# Checksum mismatch: abort, no install, no source fallback (explicit and latest).
expect_fail mismatch 'CHECKSUM MISMATCH' --xkb --version 1.0.1
releases xkb-v1.0.1 xkb-v1.0.0
expect_fail mismatch-latest 'CHECKSUM MISMATCH' --xkb
releases xkb-v1.0.0

# SHA256SUMS missing, or present without this package's line: abort.
expect_fail nosums 'SHA256SUMS.xkb' --xkb --version 1.0.2
expect_fail noline 'no valid entry' --xkb --version 1.0.3

# Explicit version whose tag/asset does not exist: hard failure, no fallback.
expect_fail missing-tag 'no myanmar-xkb-unofficial_9.9.9\|could not download' --xkb --version 9.9.9
expect_fail missing-ibus 'could not download' --ibus --version 1.0.0

# Package install command failing stops: no source patch afterwards.
if FAKE_APT_FAIL=1 run "$tmp/aptfail.out" --xkb; then echo 'apt failure ignored'; exit 1; fi
grep -q 'no source fallback' "$tmp/aptfail.out" || { echo 'no stop message'; exit 1; }
[ "$(mm_sum)" = "$orig" ] || { echo 'source patch ran after apt failure'; exit 1; }
: >"$APT_LOG"

# API failures are errors, not "no release". 403 and 500.
for code in 403 500; do
    echo "$code" >"$srv_root/.api_status"
    expect_fail "api-$code" 'could not list releases' --xkb
    grep -q 'not a missing release' "$tmp/api-$code.out" || { echo 'api msg unclear'; exit 1; }
done
rm -f "$srv_root/.api_status"

# Invalid version strings never reach a URL.
for bad in '1.0' '1.0.0/../x' 'v1.0.0' '1.0.0;id' '../1.0.0' ''; do
    if run "$tmp/inv.out" --xkb --version "$bad"; then echo "accepted version '$bad'"; exit 1; fi
    grep -q 'invalid xkb version\|missing value' "$tmp/inv.out" || { cat "$tmp/inv.out"; echo "bad msg for '$bad'"; exit 1; }
done
[ ! -s "$APT_LOG" ] || { echo 'invalid version reached apt'; exit 1; }

# --version applies only to the selected stream: --xkb with a version that
# only XKB has must not require an IBus asset.
run "$tmp/xkbonly.out" --xkb --version 1.0.0 || { cat "$tmp/xkbonly.out"; echo 'xkb-only failed'; exit 1; }
: >"$APT_LOG"

# Source fallback is pinned to the release tag; MYANMAR_XKB_REF=main is an
# explicit opt-in that warns. With no release and no opt-in it refuses.
releases
expect_fail norelease 'MYANMAR_XKB_REF=main' --xkb --source
releases xkb-v1.0.0
mkdir -p "$srv_root/raw" && ln -s xkb-v1.0.0 "$srv_root/raw/main"
MYANMAR_XKB_REF=main run "$tmp/ref.out" --xkb --source || { cat "$tmp/ref.out"; echo 'REF=main failed'; exit 1; }
grep -q 'warning: MYANMAR_XKB_REF=main' "$tmp/ref.out" || { echo 'no REF warning'; exit 1; }
run "$tmp/uninst.out" --xkb --uninstall || { cat "$tmp/uninst.out"; exit 1; }
[ "$(mm_sum)" = "$orig" ] || { echo 'uninstall did not restore'; exit 1; }

printf '%s\n' 'Bootstrap regression passed.'
