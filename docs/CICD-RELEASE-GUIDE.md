# CI/CD and release guide

How the unofficial XKB and IBus packages are built, tested, and published.
Everything runs in GitHub Actions from
[`.github/workflows/unofficial-installers.yml`](../.github/workflows/unofficial-installers.yml).

## Two independent streams

| | XKB | IBus |
|---|---|---|
| What | patches `symbols/mm` + `rules/*.xml` | installs `ibus-table/` + `ibus/component/` |
| Version file | `installers/unofficial/VERSION` | `installers/unofficial/ibus/VERSION` |
| Tag | `xkb-v<version>` | `ibus-v<version>` |
| Artifact prefix | `myanmar-xkb-*` | `myanmar-ibus-*` |
| Checksums | `SHA256SUMS.xkb` | `SHA256SUMS.ibus` |

The streams are versioned separately: you can ship `xkb-v1.1.0` while IBus stays
at `ibus-v1.0.0`.

## When CI runs

| Trigger | Jobs |
|---|---|
| Push to `main` | `test`, `build-xkb`, `build-ibus` (no release) |
| Tag `xkb-v*` | `test`, `build-xkb`, `release-xkb` (`build-ibus` is skipped) |
| Tag `ibus-v*` | `test`, `build-ibus`, `release-ibus` (`build-xkb` is skipped) |
| Pull request touching a watched path (below) | `test`, `build-xkb`, `build-ibus` |
| Manual (`workflow_dispatch`) | same as a branch push |

Pull requests are watched for changes to `installers/unofficial/**`,
`scripts/**`, `icons/**`, `docs/release-notes/**`, `docs/KEYBOARDS.md`, and the
workflow file itself.

Each build job is skipped on the other stream's tag via an `if:` on the job, and
each release job only needs its own build, so the `needs:` chain still resolves.
Both release jobs are guarded with `startsWith(github.ref, 'refs/tags/xkb-v')`
and `refs/tags/ibus-v`, so a tag only ever publishes its own stream.

Runs are grouped per ref. A newer push cancels an in-progress run on the same
branch or PR, but runs for tags are never cancelled: a cancelled release is worse
than a slow one.

## Permissions and supply chain

- The workflow default is `permissions: contents: read`. Only `release-xkb` and
  `release-ibus` get `contents: write`; test and build jobs cannot write to the
  repository or create releases.
- Every action is pinned to a full commit SHA with a trailing `# vX.Y.Z` comment
  (`actions/checkout`, `actions/upload-artifact`, `actions/download-artifact`,
  `softprops/action-gh-release`). Tags can be moved; SHAs cannot.
- `.github/dependabot.yml` enables weekly `github-actions` updates, which open PRs
  that bump the SHA and the version comment together. Review them like any
  dependency change.
- Releases are cut from `main` only (see `release-xkb` / `release-ibus` below).

## The jobs

### `test` — runs first, gates everything

1. **Shellcheck** (`shellcheck -x -P installers/unofficial`) over every tracked
   shell script under `installers/unofficial/`, found with `git ls-files` rather
   than a hand-kept list: all `*.sh`, extensionless files with a shell shebang
   (`debian/DEBIAN/{preinst,postinst,prerm,postrm}`, `arch/hook/myanmar-xkb-reapply`,
   and the IBus equivalents), and the Arch `*.install` files (checked as bash).
   A new script is covered automatically.
2. **XKB installer regression** — `tests/test-installer.sh`: fake-root install,
   backup, variants, Shan digits, XML validity, idempotency, restore.
3. **XKB Debian lifecycle** — `tests/test-deb.sh`: `preinst`/`postinst`/`prerm`/
   `postrm` phases against a fake root.
4. **IBus staging** — `ibus/tests/test-ibus.sh`: six compiled tables, four
   icons, component XML, engine files, table metadata, no XKB path collision.
5. **Bootstrap regression** — `tests/test-bootstrap.sh`: end-to-end against a
   local HTTP server and a fake root, including checksum verification.
6. **XKB payload** — `tests/test-payload.sh`: checks the generated payload files.
7. **IBus packages** — `ibus/tests/test-ibus-packages.sh`: checks the IBus
   package definitions (needs `rpm` and `ibus-table`).

Dependencies installed: `libxml2-utils`, `shellcheck`, `ibus-table`, `python3`, `rpm`.

### `build-xkb` / `build-ibus`

Read the stream's `VERSION`, then build:

| Step | Script | Output |
|---|---|---|
| Debian | `…/debian/build-deb.sh` | `myanmar-<stream>-unofficial_<v>_all.deb` |
| RPM | `…/rpm/build-rpm.sh` | `myanmar-<stream>-unofficial-<v>-1.noarch.rpm` |
| Arch | `…/arch/build-pkg.sh --source-tarball` (run from `dist/`) | `myanmar-<stream>-arch-<v>.tar.gz` |
| Checksums | `sha256sum` | `SHA256SUMS.<stream>` |

Each job uploads an artifact named `<stream>-packages-<sha>`. RPM builds use
`--dbpath` into a private directory so they work unprivileged.

The Arch package is a **source** tarball: it carries the PKGBUILD plus inputs,
and the user runs `makepkg`. `makepkg` only exists on Arch, so CI cannot build
the package itself. Instead, `build-pkg.sh --source-tarball` assembles the
tarball and verifies that every source listed in the PKGBUILD is present, so a
missing input fails the build rather than the user's `makepkg`. The XKB script is
`installers/unofficial/arch/build-pkg.sh`; the IBus one is
`installers/unofficial/ibus/arch/build-pkg.sh`.

On a tag, only the released stream's build job runs (see "When CI runs").

### `release-xkb` / `release-ibus`

1. Check out with full history (`fetch-depth: 0`) and fail unless the tagged
   commit is an ancestor of `origin/main`
   (`git merge-base --is-ancestor "$GITHUB_SHA" origin/main`). A tag on an
   unmerged branch cannot publish.
2. Validate the stream's `VERSION` against `^[0-9]+\.[0-9]+\.[0-9]+$` and verify
   the tag matches it (fails the run on either problem).
3. Download that stream's build artifact.
4. Publish a GitHub release with the packages and checksums
   (`softprops/action-gh-release`, `fail_on_unmatched_files: true`). These are the
   only jobs with `contents: write`.

## Release notes content

Each release body comes from a checked-in file, so the keyboard list is always
current:

| Stream | Body source |
|---|---|
| XKB | `docs/release-notes/xkb.md` |
| IBus | `docs/release-notes/ibus.md` |

The `release-*` jobs use that file as the release body and GitHub appends its
generated changelog (`generate_release_notes: true`). When you add, rename, or drop a keyboard, update:

1. `docs/KEYBOARDS.md` — the canonical ISO code / language / name table.
2. `docs/release-notes/xkb.md` and/or `docs/release-notes/ibus.md`.
3. `installers/xkb/lib-xkb-common.sh` (`xkb_names`, `xkb_sources`) for XKB.
4. `installers/unofficial/ibus/build-ibus.sh` and the IBus PKGBUILD for IBus.

A keyboard missing from the release body is a sign one of those four drifted.

## Making a release

### 1. Bump the version

```sh
# XKB
echo 1.1.0 > installers/unofficial/VERSION

# IBus
echo 1.1.0 > installers/unofficial/ibus/VERSION
```

If the payload changed, regenerate it from the xkeyboard-config commit and record
provenance:

```sh
installers/unofficial/tools/generate-payload.sh /path/to/xkeyboard-config <ref>
```

### 2. Update the changelog

Add an entry under `## Unreleased` in `CHANGELOG.md`.

### 3. Verify locally before tagging

```sh
bash installers/unofficial/tests/test-installer.sh
bash installers/unofficial/tests/test-deb.sh
bash installers/unofficial/ibus/tests/test-ibus.sh
bash installers/unofficial/tests/test-bootstrap.sh
bash installers/unofficial/tests/test-payload.sh
bash installers/unofficial/ibus/tests/test-ibus-packages.sh
```

Optionally build the packages yourself:

```sh
cd /tmp && mkdir dist && cd dist
$REPO/installers/unofficial/debian/build-deb.sh
$REPO/installers/unofficial/rpm/build-rpm.sh
$REPO/installers/unofficial/ibus/debian/build-deb.sh
$REPO/installers/unofficial/ibus/rpm/build-rpm.sh
```

### 4. Commit and push to main

```sh
git add -A && git commit -m "Release xkb 1.1.0" && git push origin main
```

Merge to `main` and wait for the `main` run to go green. The builds run but do
not publish. Release tags must point at a commit already on `main`; the release
job refuses anything else.

### 5. Tag and push

```sh
git tag -a xkb-v1.1.0 -m "XKB v1.1.0"
git push origin xkb-v1.1.0
```

Or for IBus:

```sh
git tag -a ibus-v1.1.0 -m "IBus v1.1.0"
git push origin ibus-v1.1.0
```

The tag must match the `VERSION` file exactly (without the `xkb-v`/`ibus-v`
prefix), and `VERSION` must be `MAJOR.MINOR.PATCH`. A mismatch, a malformed
version, or a tag off `main` fails `release-*` with a clear message.

### 6. Verify the release

```sh
gh release view xkb-v1.1.0 --json assets --jq '.assets[].name'
gh release download xkb-v1.1.0 -D /tmp/rel && (cd /tmp/rel && sha256sum -c SHA256SUMS.xkb)
```

The bootstrap picks up the newest tag per stream automatically:

```sh
installers/unofficial/bootstrap.sh --dry-run --yes
```

## What the bootstrap expects

`bootstrap.sh` lists releases via the GitHub API, keeps the newest tag matching
`xkb-v*` or `ibus-v*`, strips the prefix to get the asset version, and builds:

```text
https://github.com/<repo>/releases/download/<tag>/<package>
```

| Stream | Debian | RPM |
|---|---|---|
| XKB | `myanmar-xkb-unofficial_<v>_all.deb` | `myanmar-xkb-unofficial-<v>-1.noarch.rpm` |
| IBus | `myanmar-ibus-unofficial_<v>_all.deb` | `myanmar-ibus-unofficial-<v>-1.noarch.rpm` |

Before installing anything, the bootstrap downloads `SHA256SUMS.<stream>` from the
same tag, verifies each downloaded package against it, and aborts on a mismatch.
This is why `SHA256SUMS.xkb` and `SHA256SUMS.ibus` must stay in the release
assets.

**If you rename an artifact, update `package_name()` in `bootstrap.sh` and the
`sha256sum` lines in the workflow together.** A mismatch means the one-liner
installer downloads a 404 (this was bug BUG-1; see
[`plan-xkb-ibus-releases.md`](ref/plan-xkb-ibus-releases.md)).

## Rolling back a bad release

1. Delete the release and tag:

   ```sh
   gh release delete xkb-v1.1.0 --yes
   git push origin --delete xkb-v1.1.0
   git tag -d xkb-v1.1.0
   ```

2. Fix the code, bump to a new patch version, and release again.

Do **not** move an existing tag: users who already downloaded it keep stale
checksums. Always publish a new version.

## Adding a new artifact type

1. Build it in the relevant `build-*` job and add it to the upload `path:`.
2. Add it to the `sha256sum` line.
3. Add it to the release job's `files:` list.
4. If the bootstrap should install it, extend `package_name()` and
   `install_package()`.

## Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `release-*` fails "tag … != VERSION" | Tag and VERSION disagree | Delete tag, align VERSION, re-tag |
| `release-*` fails "not reachable from origin/main" | Tag points at a commit not on `main` | Merge to `main`, delete the tag, re-tag on `main` |
| `release-*` fails "not MAJOR.MINOR.PATCH" | Malformed `VERSION` file | Fix `VERSION` (e.g. `1.1.0`), re-tag |
| Bootstrap aborts on checksum mismatch | Asset differs from `SHA256SUMS.<stream>` | Re-download; if persistent, publish a new version |
| Bootstrap 404 | Artifact name drifted from `package_name()` | Update both, release a new version |
| `rpmbuild` permission error | Missing `--dbpath` | Use the shipped build script |
| IBus job fails on `ibus-table-createdb` | Missing `ibus-table` | It is installed in the job; check the step |
| Artifact missing from release | `fail_on_unmatched_files` | Check the build job output names |
| Arch tarball build fails on a missing source | A PKGBUILD source is absent from the repo | Add the file or fix the PKGBUILD `source=` list |
| Arch tarball has wrong `pkgver` | `build-pkg.sh` did not rewrite it | Check the `pkgver=` line in the PKGBUILD |

## Known gaps

- RPM and Arch packages are built but not installed on their native distros in CI.
- The Arch package cannot be built in CI (`makepkg` is Arch-only); only the
  presence of every PKGBUILD source is checked.
- The re-apply paths after a distro XKB upgrade (Debian dpkg trigger, RPM
  `%transfiletriggerin`, Arch pacman hook) are exercised in CI only for Debian,
  through `test-deb.sh`; the RPM and Arch paths are not run natively.
