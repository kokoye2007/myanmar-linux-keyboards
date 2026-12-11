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
| Tag `xkb-v*` | `test`, `build-xkb`, `release-xkb` |
| Tag `ibus-v*` | `test`, `build-ibus`, `release-ibus` |
| Pull request touching `installers/unofficial/**` | `test` (plus builds) |
| Manual (`workflow_dispatch`) | same as a branch push |

Both release jobs are guarded with `startsWith(github.ref, 'refs/tags/xkb-v')`
and `refs/tags/ibus-v`, so a tag only ever publishes its own stream.

## The jobs

### `test` — runs first, gates everything

1. **Shellcheck** over every shell script in `installers/unofficial/`.
2. **XKB installer regression** — `tests/test-installer.sh`: fake-root install,
   backup, variants, Shan digits, XML validity, idempotency, restore.
3. **XKB Debian lifecycle** — `tests/test-deb.sh`: `preinst`/`postinst`/`prerm`/
   `postrm` phases against a fake root.
4. **IBus staging** — `ibus/tests/test-ibus.sh`: five compiled tables, three
   icons, component XML, engine files, table metadata, no XKB path collision.
5. **Bootstrap regression** — `tests/test-bootstrap.sh`: end-to-end against a
   local HTTP server and a fake root.

Dependencies installed: `libxml2-utils`, `shellcheck`, `ibus-table`, `python3`.

### `build-xkb` / `build-ibus`

Read the stream's `VERSION`, then build:

| Step | Script | Output |
|---|---|---|
| Debian | `…/debian/build-deb.sh` | `myanmar-<stream>-unofficial_<v>_all.deb` |
| RPM | `…/rpm/build-rpm.sh` | `myanmar-<stream>-unofficial-<v>-1.noarch.rpm` |
| Arch | inlined in the workflow | `myanmar-<stream>-arch-<v>.tar.gz` |
| Checksums | `sha256sum` | `SHA256SUMS.<stream>` |

Each job uploads an artifact named `<stream>-packages-<sha>`. RPM builds use
`--dbpath` into a private directory so they work unprivileged.

The Arch package is a **source** tarball: it carries the PKGBUILD plus inputs,
and the user runs `makepkg`. `makepkg` only exists on Arch, so CI cannot build
the package itself — it verifies the tarball contents and PKGBUILD syntax.

### `release-xkb` / `release-ibus`

1. Verify the tag matches the stream's `VERSION` (fails the run on mismatch).
2. Download that stream's build artifact.
3. Publish a GitHub release with the packages and checksums
   (`softprops/action-gh-release`, `fail_on_unmatched_files: true`).

## Release notes content

Each release body comes from a checked-in file, so the keyboard list is always
current:

| Stream | Body source |
|---|---|
| XKB | `docs/release-notes/xkb.md` |
| IBus | `docs/release-notes/ibus.md` |

The `release-*` jobs compose the body from that file and append the generated
changelog. When you add, rename, or drop a keyboard, update:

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

Wait for the `main` run to go green. The builds run but do not publish.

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
prefix). A mismatch fails `release-*` with a clear message.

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
| Bootstrap 404 | Artifact name drifted from `package_name()` | Update both, release a new version |
| `rpmbuild` permission error | Missing `--dbpath` | Use the shipped build script |
| IBus job fails on `ibus-table-createdb` | Missing `ibus-table` | It is installed in the job; check the step |
| Artifact missing from release | `fail_on_unmatched_files` | Check the build job output names |
| Arch tarball has wrong `pkgver` | `sed` did not match | Check the `pkgver=` line in the PKGBUILD |

## Known gaps

- RPM and Arch packages are built but not installed on their native distros in CI.
- The Arch package cannot be built in CI (`makepkg` is Arch-only); only contents
  and syntax are checked.
- Debian and RPM lack an upgrade hook to re-apply the XKB patch after a distro
  upgrade; Arch has a pacman hook.
