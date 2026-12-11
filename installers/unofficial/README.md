# Unofficial system-wide XKB installers

These install the Karen, Pa'o, and Shan variants system-wide by patching the
installed XKB files, for systems where waiting for an upstream release is not
practical. Design and backup policy: [REF-unofficial-installer.md](../../REF-unofficial-installer.md).

> **Unofficial.** These tools modify files owned by `xkb-data` (Debian/Ubuntu)
> or `xkeyboard-config` (Fedora/RHEL/Arch). A distro update overwrites the patch;
> re-run the installer or the package after upgrades. Prefer the upstream request
> in [`upstream/`](../../upstream/README.md) once accepted.

## What gets patched

| File | Change |
|---|---|
| `symbols/mm` | Append `kjp`, `ksw`, `pwo`, `blk`; set `shn` digits to U+1090–U+1099 |
| `rules/base.xml` | Add the four `<variant>` entries under `mm` |
| `rules/evdev.xml` | Same |
| `rules/base.lst`, `rules/evdev.lst` | Add the four `mm:` lines |

Originals are copied once to `/var/backups/myanmar-xkb/` as `*.orig` and never
overwritten, so a second install cannot destroy the pristine file. The patch is
applied in place and is idempotent: already-present variants are skipped.

## One-line install

```sh
curl -fsSL https://raw.githubusercontent.com/kokoye2007/myanmar-linux-keyboards/unofficial-installer/installers/unofficial/bootstrap.sh | sudo sh
```

Detects the distribution and version, installs the `.deb` or `.rpm` from the
latest release, and falls back to the file patcher on Arch or unknown systems.
No git clone. Options after `sh -s --`: `--source`, `--version V`, `--dry-run`,
`--yes`, `--uninstall`. User documentation: [docs/unofficial-install.rst](../../docs/unofficial-install.rst).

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

Maintainer scripts: `preinst` backs up (aborts on failure), `postinst` patches,
`prerm` removes the patched files, `postrm` restores or advises
`apt-get install --reinstall xkb-data`. All phases honour `XKB_ROOT` so the test
suite can drive them without touching the system.

## Fedora / RHEL

```sh
cd installers/unofficial/rpm
./build-rpm.sh                            # writes rpmbuild/RPMS/noarch/*.rpm
sudo dnf install ./rpmbuild/RPMS/noarch/myanmar-xkb-unofficial-*.rpm
sudo dnf remove myanmar-xkb-unofficial
```

Spec hooks: `%pre` backup, `%post` patch, `%preun` remove files on final erase,
`%postun` restore or advise `dnf reinstall xkeyboard-config`.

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

`.INSTALL` hooks: `pre_install`/`pre_upgrade` backup, `post_install`/
`post_upgrade` patch, `pre_remove` delete files, `post_remove` restore or advise
`pacman -S xkeyboard-config`.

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
bash installers/unofficial/tests/test-installer.sh   # bash, fake root
bash installers/unofficial/tests/test-deb.sh         # .deb maintainer phases
```

Both build against synthetic XKB files under a temporary root and assert:
backup exists, variants and digits applied, XML valid, re-install is idempotent,
removal restores the original hash, and a missing backup is handled. The Arch
hook helper is exercised the same way (apply, simulate an upgrade overwrite,
re-apply, confirm the backup stayed pristine). The RPM and Arch packages are
built and syntax-checked; they are not installed here.

## Requirements

- Debian build: `dpkg-deb`
- RPM build: `rpmbuild`
- Arch build: `makepkg` (Arch only); no repo tooling needed
- Tests: `xmllint`, `sha256sum`

## Limitations

- A distro upgrade replaces the patched files. On Arch the shipped pacman hook
  re-applies them; Debian and RPM still need the installer or package re-run.
- The packages do not own the XKB files, so removal restores from our backup
  rather than from the package manager.
- `xkbcomp`/`xkbcli` behaviour on Wayland depends on the compositor; test with
  the desktop's own input settings.
