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

A binary repository is **only needed for updates**. A one-off install needs no
repo:

```sh
cd installers/unofficial/arch
./build-pkg.sh                            # requires base-devel (makepkg)
sudo pacman -U myanmar-xkb-unofficial-1.0.0-1-any.pkg.tar.zst
sudo pacman -R myanmar-xkb-unofficial
```

`.INSTALL` hooks: `pre_install`/`pre_upgrade` backup, `post_install`/
`post_upgrade` patch, `pre_remove` delete files, `post_remove` restore or advise
`pacman -S xkeyboard-config`.

### Own repository (for `pacman -S` / `-Syu` updates)

Arch has no third-party binary channel other than a repository you host. Build
the database from the package directory:

```sh
repo-add myanmar-xkb.db.tar.gz myanmar-xkb-unofficial-*.pkg.tar.zst
# repo-add also creates myanmar-xkb.db and myanmar-xkb.files*
```

Serve the directory over **HTTPS** for other machines (`file://` only works on
the same host), then add it to `/etc/pacman.conf` on the client:

```ini
[myanmar-xkb]
Server = https://example.org/myanmar-xkb/$arch
SigLevel = Required DatabaseOptional
```

`$arch` is `any` here, so the server path must contain that directory, or use an
explicit URL without `$arch`.

**Signing.** With `SigLevel = Required` the client must trust your key *before*
syncing:

```sh
# publisher
gpg --detach-sign --use-agent myanmar-xkb.db.tar.gz
gpg --detach-sign --use-agent myanmar-xkb-unofficial-*.pkg.tar.zst

# client, once
sudo pacman-key --add /path/to/pubkey.asc
sudo pacman-key --lsign-key <keyid>
sudo pacman -Sy
sudo pacman -S myanmar-xkb-unofficial
```

Without the `pacman-key` step, `Required` makes the repo unusable; use
`SigLevel = Optional TrustAll` only for local testing.

### Limits of both routes

- The package does not own the XKB files, so `xkeyboard-config` upgrades still
  overwrite the patch. A pacman hook that re-runs `patch_xkb` is required for
  this to survive updates (tracked as a release blocker).
- AUR would avoid hosting a repo, but patching files owned by another package is
  against Arch packaging guidelines and still needs rebuilding after upgrades.

## Tests

```sh
bash installers/unofficial/tests/test-installer.sh   # bash, fake root
bash installers/unofficial/tests/test-deb.sh         # .deb maintainer phases
```

Both build against synthetic XKB files under a temporary root and assert:
backup exists, variants and digits applied, XML valid, re-install is idempotent,
removal restores the original hash, and a missing backup is handled. The RPM and
Arch packages are built and syntax-checked; they are not installed here.

## Requirements

- Debian build: `dpkg-deb`
- RPM build: `rpmbuild`
- Arch build: `makepkg` (Arch only)
- Tests: `xmllint`, `sha256sum`

## Limitations

- A distro upgrade replaces the patched files; the variants disappear until the
  installer or package is re-run. No pacman/apt/dnf hook is installed.
- The packages do not own the XKB files, so removal restores from our backup
  rather than from the package manager.
- `xkbcomp`/`xkbcli` behaviour on Wayland depends on the compositor; test with
  the desktop's own input settings.
