# Plan: separate XKB and IBus releases

Status: implemented. This file records the plan, the research behind it, and the
bugs it fixed.

## Goal

Publish two independent release streams from CI on tag:

- **XKB** — patches `symbols/mm` and `rules/*.xml` (Karen, Pa'o, Shan digits).
  Tag `xkb-v<version>`, version in `installers/unofficial/VERSION`.
- **IBus** — installs engines under `ibus-table/` and `ibus/component/`.
  Tag `ibus-v<version>`, version in `installers/unofficial/ibus/VERSION`.

A single bootstrap script installs either or both, without a git clone.

## Decisions

| Question | Decision |
|---|---|
| Tag scheme | `xkb-v*` and `ibus-v*`, separate CI jobs |
| Existing `v1.0.0` | retagged to `xkb-v1.0.0` |
| IBus version | independent, starts at `1.0.0` |
| Arch IBus package | option B: ship source `.txt`, compile at build time |
| Label scope | user-facing only; CHANGELOG history left alone |

## Bugs found and fixed

### BUG-1 (high) — bootstrap could not download packages
`latest_version` returned `v1.0.0`, but artifact names use the bare version, so
the bootstrap requested `…/download/v1.0.0/myanmar-xkb-unofficial_v1.0.0_all.deb`,
which does not exist. Fixed by resolving the tag and deriving the asset version
separately (`asset_version` strips `xkb-v`/`ibus-v`).

### BUG-2 (medium) — rpmbuild needed a writable /var/lib/rpm
Unprivileged and CI builds failed. Both `build-rpm.sh` scripts now pass
`--dbpath "$topdir/rpmdb"`.

### BUG-3 (medium) — one version and tag namespace for two products
Split into `xkb-v*` / `ibus-v*` with independent `VERSION` files and CI jobs.

### BUG-4 (high) — IBus RPM could never build
The source tarball contained only `build-ibus.sh`, which resolves sources three
directories up; inside rpmbuild that is `/`. The RPM now pre-stages the tree on
the build host (`DESTDIR=… build-ibus.sh`) and ships the compiled result, matching
the Debian package.

## Research notes

- **IBus DB version compatibility.** `ibus-table`'s `tabsqlitedb.py` enforces
  `DATABASE_VERSION` only for *user* databases, not system tables. A prebuilt
  `.db` would therefore usually load, but option B (compile at build time) removes
  the risk entirely and matches how the XKB Arch tarball is built locally.
- **No file collision between packages.** XKB owns `symbols/` and `rules/`; IBus
  owns `ibus-table/` and `ibus/component/`. Both can be installed together; the
  IBus test asserts it stages no `X11/` paths.
- **IBus needs no install-time scripting.** Unlike the XKB patch, it only adds
  files to directories nobody else owns, so no `.INSTALL` hooks and no backups.

## Artifacts per release

| Stream | Debian | RPM | Arch |
|---|---|---|---|
| XKB | `myanmar-xkb-unofficial_<v>_all.deb` | `myanmar-xkb-unofficial-<v>-1.noarch.rpm` | `myanmar-xkb-arch-<v>.tar.gz` |
| IBus | `myanmar-ibus-unofficial_<v>_all.deb` | `myanmar-ibus-unofficial-<v>-1.noarch.rpm` | `myanmar-ibus-arch-<v>.tar.gz` |

Checksums: `SHA256SUMS.xkb`, `SHA256SUMS.ibus`.

## Verification

- `test-installer.sh`, `test-deb.sh` — XKB fake-root install and Debian lifecycle.
- `ibus/tests/test-ibus.sh` — five tables, three icons, component XML, engine
  files, metadata, no XKB path collision.
- `test-bootstrap.sh` — bootstrap end-to-end against a local HTTP server.
- Local CI simulation builds both `.deb` and `.rpm` for both streams.

## Remaining gaps

- RPM and Arch packages are built but not installed on native distros.
- The IBus Arch package cannot be built in CI (`makepkg` is Arch-only); the CI
  job verifies the tarball contents and PKGBUILD syntax.
- Debian and RPM still need an upgrade hook to re-apply the XKB patch after a
  distro upgrade; Arch has one.
