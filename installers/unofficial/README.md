# Unofficial system-wide XKB installers

These install the Karen, Pa'o, and Shan variants system-wide by patching the
installed XKB files, for systems where waiting for an upstream release is not
practical. Design and backup policy: [unofficial-installer-design.md](../../docs/ref/unofficial-installer-design.md).

> **Unofficial.** These tools modify files owned by `xkb-data` (Debian/Ubuntu)
> or `xkeyboard-config` (Fedora/RHEL/Arch). A distro update overwrites the patch;
> re-run the installer or the package after upgrades. Prefer the upstream request
> in the `upstream-request` branch once accepted.

## What gets patched

| File | Change |
|---|---|
| `symbols/mm` | Append every variant listed in `payload/variants.lst` (`kjp`, `pwo`, `ksw`, `blk`, `ctd`, `lus`); set `shn` digits to U+1090–U+1099 |
| `rules/base.xml` | Add the same `<variant>` entries under `mm` |
| `rules/evdev.xml` | Same |
| `rules/base.lst`, `rules/evdev.lst` | Add the `mm:` lines (optional: skipped if a distro lacks them) |

The variant list has one source, the first column of `payload/variants.lst`.
Originals (the three required files plus the optional `.lst` files) are copied to
`/var/backups/myanmar-xkb/` as `*.orig` with a `.sha256` sidecar. A second install
keeps the backup while the live file is our patched output; if the distro replaced
the file (xkb-data/xkeyboard-config upgrade) the backup is refreshed. Every write
is a temp copy plus `mv`. Restore verifies the sidecar, refuses a corrupt backup,
and leaves a distro-replaced file untouched. The patch is idempotent. Live distro
files are never deleted.

## One-line install

```sh
curl -fsSL https://raw.githubusercontent.com/kokoye2007/myanmar-linux-keyboards/main/installers/unofficial/bootstrap.sh | sudo sh
```

Detects the distribution and version, installs the `.deb` or `.rpm` from the
latest release, and falls back to the file patcher on Arch or unknown systems.
No git clone. Packages are verified against the release's `SHA256SUMS.<stream>`;
a mismatch aborts without falling back to source, as do API failures and an
explicit `--version` that does not exist. Source fallbacks are pinned to the
release tag. Options after `sh -s --`: `--source`, `--version V`,
`--xkb-version V`, `--ibus-version V`, `--dry-run`, `--yes`, `--uninstall`. User documentation: [docs/unofficial-install.rst](../../docs/unofficial-install.rst).

## Bash installer

```sh
sudo ./install-xkb-system.sh              # backup, then patch
sudo ./install-xkb-system.sh --uninstall  # restore originals
./install-xkb-system.sh --root /tmp/root  # stage against a fake root
```

If `--uninstall` finds no backup, it refuses and prints the reinstall command
for each distro. Activate with `setxkbmap -layout mm -variant kjp` (X11) or the
desktop's input settings (Wayland).

## Debian / Ubuntu

```sh
cd installers/unofficial/debian
./build-deb.sh                            # writes myanmar-xkb-unofficial_1.0.0_all.deb
sudo apt install ./myanmar-xkb-unofficial_1.0.0_all.deb
sudo apt remove myanmar-xkb-unofficial    # restores backups via postrm
```

Maintainer scripts dispatch on the real `$1`:

| Script | Action |
|---|---|
| `preinst install\|upgrade` | nothing |
| `postinst configure` | backup, then patch (install and upgrade) |
| `postinst abort-upgrade\|abort-remove\|abort-deconfigure` | re-patch |
| `prerm remove\|deconfigure` | restore originals (library still present), remove backups |
| `prerm upgrade\|failed-upgrade` | nothing; the new `postinst` re-patches |
| `postrm purge` | remove `/var/backups/myanmar-xkb`; `postrm` never sources the library |

A failed restore logs `apt-get install --reinstall xkb-data` and exits 0, so
removal is never blocked. All phases honour `XKB_ROOT` for fake-root tests.

## Fedora / RHEL

```sh
cd installers/unofficial/rpm
./build-rpm.sh                            # writes rpmbuild/RPMS/noarch/*.rpm
sudo dnf install ./rpmbuild/RPMS/noarch/myanmar-xkb-unofficial-*.rpm
sudo dnf remove myanmar-xkb-unofficial
```

Scriptlets: no `%pre`; `%post` backs up then patches (install and upgrade);
`%preun` with `$1 -eq 0` restores and removes the backups; `%postun` does nothing.
A failed restore prints `dnf reinstall xkeyboard-config` and exits 0.

## Arch Linux

There is **no repository and no AUR package** for this. Patching files owned by
`xkeyboard-config` violates the Arch packaging rules, and a third-party binary
repo for a package that overwrites another package's files is not something we
want to publish. Build and install locally instead:

```sh
cd installers/unofficial/arch
./build-pkg.sh                            # requires base-devel (makepkg)
sudo pacman -U myanmar-xkb-unofficial-1.0.0-1-any.pkg.tar.zst
sudo pacman -R myanmar-xkb-unofficial
```

`.INSTALL` hooks: `post_install`/`post_upgrade` backup then patch; `pre_remove`
restores and removes the backups (a failure prints `pacman -S xkeyboard-config`).
`post_remove` is not defined because the library is already gone by then.

`./build-pkg.sh --source-tarball` writes `myanmar-xkb-arch-<VERSION>.tar.gz` into
the current directory without makepkg (used by CI). It checks that every
`source=()` entry exists and that `sha256sums` has the same length.

### Surviving `xkeyboard-config` upgrades

The package ships a pacman hook that re-applies the patch whenever
`xkeyboard-config` is installed or upgraded:

```text
/usr/share/libalpm/hooks/myanmar-xkb.hook   ->  /usr/bin/myanmar-xkb-reapply
```

The hook runs after the transaction, re-adds any missing variants, restores the
Shan digit row, and never overwrites the pristine backup. Without it, an upgrade
silently drops the layouts until the package is reinstalled.

Because there is no repo, upgrades of **this** package are manual: rebuild with
`build-pkg.sh` and `pacman -U` the new file.

## Tests

```sh
bash installers/unofficial/tests/test-installer.sh   # bash installer, fake root
bash installers/unofficial/tests/test-deb.sh         # real .deb scripts, dpkg ordering
bash installers/unofficial/tests/test-payload.sh     # lst/xml/symbols consistency
```

All use hermetic fixtures from `tests/fixtures/` (not the host XKB tree). They
assert: every variant in mm, both XML files and both `.lst` files; originals
byte-identical after removal; backups gone after purge; idempotent re-install;
upgrade; a simulated distro upgrade restoring the new pristine file; corrupt
backups refused without blocking removal; missing optional `.lst` tolerated.
The RPM is built and its scriptlets inspected (`rpm -qp --scripts`); the Arch
source tarball is built and checked. Neither the RPM nor the Arch package is
installed natively here.

## Requirements

- Debian build: `dpkg-deb`
- RPM build: `rpmbuild`
- Arch build: `makepkg` (Arch only); no repo tooling needed
- Tests: `xmllint`, `sha256sum`, `dpkg-deb`

## Limitations

- A distro upgrade replaces the patched files. The packages re-apply them
  automatically: a dpkg trigger on `/usr/share/X11/xkb` (Debian), an RPM
  `%transfiletriggerin` on the same path, and a pacman hook (Arch). Each first
  refreshes the backup from the new distro file. Removal after such an upgrade
  restores the new distro file.
- The packages do not own the XKB files, so removal restores from our backup
  rather than from the package manager.
- `xkbcomp`/`xkbcli` behaviour on Wayland depends on the compositor; test with
  the desktop's own input settings.
