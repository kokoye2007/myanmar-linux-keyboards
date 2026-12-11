# REF: unofficial system-wide installer

Status: **planned, not implemented.** Reference design for shipping the Karen,
Pa'O, and Shan layouts by patching the system XKB files, for users who cannot
wait for an upstream release.

> These packages modify files owned by `xkb-data` (Debian/Ubuntu),
> `xkeyboard-config` (Fedora/RHEL), or `xkeyboard-config` (Arch). They are
> **unofficial** and will conflict with the distribution package. Always back up
> the originals first and restore them on removal. Prefer the upstream request in
> [`upstream/`](../upstream/README.md) once it is accepted.

## Files touched

| File | Change |
|---|---|
| `/usr/share/X11/xkb/symbols/mm` | Append `kjp`, `ksw`, `pwo`, `blk` variants; update `shn` digit row |
| `/usr/share/X11/xkb/rules/base.xml` | Add the four `<variant>` entries under `mm` |
| `/usr/share/X11/xkb/rules/evdev.xml` | Same as `base.xml` (usually identical on disk) |
| `/usr/share/X11/xkb/rules/base.lst`, `evdev.lst` | Optional: add `mm: <name>` lines so `setxkbmap -variant` lists them |

Source of truth: the patch produced from `/home/kokoye2007/projects/git/cldr_myanmar/xkeyboard-config`
(see `upstream/submission.md`). Generate it with `git diff > myanmar-xkb.patch`.

## Backup policy (all installers)

- Back up to a fixed, predictable location: `/var/backups/myanmar-xkb/`.
- One backup per file, created only if absent, so a second install does not
  overwrite the pristine original:
  - `symbols/mm` → `/var/backups/myanmar-xkb/mm.orig`
  - `rules/base.xml` → `/var/backups/myanmar-xkb/base.xml.orig`
  - `rules/evdev.xml` → `/var/backups/myanmar-xkb/evdev.xml.orig`
  - `rules/base.lst`, `rules/evdev.lst` → `*.lst.orig`
- Record the owning package version at backup time in
  `/var/backups/myanmar-xkb/package-version` (e.g. `xkb-data 2.46-2`).
- Verify the backup is readable and non-empty before modifying anything. Abort
  if a backup cannot be written.
- Use `cp -a` to preserve mode and timestamps. No checksum sidecars: the backup
  is a plain file copy, kept simple. Restore always succeeds because `cp -a`
  verified readability at backup time.

## 1. Bash installer

Script: `installers/unofficial/install-xkb-system.sh` (to be written).

Flow:

1. Require root (`EUID 0`), or a `--root DIR` staging root for testing.
2. Detect the distro owner of `symbols/mm` (`dpkg -S`, `rpm -qf`, or `pacman -Qo`).
3. **Backup check:** if `/var/backups/myanmar-xkb/mm.orig` is missing, create all
   backups. If present, keep the existing originals (idempotent).
4. Validate the patch applies (`patch --dry-run`) or the files are unmodified
   since the recorded hash; abort on a conflicting third-party change.
5. Install the new `symbols/mm`, `base.xml`, `evdev.xml`, and `.lst` files
   atomically (`install` to a temp file in the same dir, then `mv`).
6. Print what changed and how to remove: `install-xkb-system.sh --uninstall`.

Uninstall:

1. If backups exist, restore them atomically.
2. If no backup exists, refuse and instruct the user to reinstall the distro
   package (`apt install --reinstall xkb-data`, `dnf reinstall
   xkeyboard-config`, `pacman -S xkeyboard-config`).

## 2. Debian package (`.deb`)

Build with `dpkg-deb --build`, depends on `xkb-data`.

| Script | Action |
|---|---|
| `preinst` | If `$1 = install` or `upgrade`: create `/var/backups/myanmar-xkb/` and back up any file not yet backed up. Abort (`exit 1`) if the backup fails. |
| `postinst` | Replace `symbols/mm`, `rules/base.xml`, `rules/evdev.xml`, and `.lst` files. |
| `prerm` | Remove the patched `symbols/mm` and `rules/evdev.xml` (and `base.xml`, `.lst`). Do not delete the backups. |
| `postrm` | If backups exist, restore them. If not, reinstall the distro package: `apt-get install --reinstall -y xkb-data` (guard against running inside `apt` to avoid a lock deadlock; defer with `dpkg --configure -a` or document a manual step). |

Maintainer-script notes:

- Guard every `dpkg` call with `command -v` and `$1` phase checks.
- Use `set -e` and log to stderr with a `myanmar-xkb:` prefix.
- Mark the package `Conflicts: xkb-data (<< tested-version)` only if strictly
  needed; otherwise a version range is safer than a hard conflict.
- `postrm` must not fail the removal if restore is impossible; print instructions
  and exit 0.

## 3. RPM package

Build with `rpmbuild`, `Requires: xkeyboard-config`.

- `%pre` — back up unbacked files to `/var/backups/myanmar-xkb/`; `%{error:...}`
  and exit on failure.
- `%post` — install the patched files.
- `%preun` — remove patched files (only on final erase: `$1 = 0`).
- `%postun` — restore backups; if none, `dnf reinstall xkeyboard-config`.
- Add `%config(noreplace)` only if the files were ours; because they belong to
  another package, use explicit backup/restore instead and list them with
  `%ghost` to avoid rpm owning them twice.

## 4. Arch package / repo

- `PKGBUILD` with `depends=('xkeyboard-config')`, `conflicts=('xkeyboard-config')`
  only if replacing the file owner (usually not needed).
- `.INSTALL` hooks: `pre_install`/`pre_upgrade` back up; `post_install`/
  `post_upgrade` install; `pre_remove` remove patched files; `post_remove`
  restore or reinstall.
- No repository and no AUR package. Patching another package's files violates
  Arch packaging rules, so the package is built and installed locally with
  `pacman -U`. Ship a pacman hook instead so `xkeyboard-config` upgrades
  re-apply the patch.
- Warn that a `xkeyboard-config` upgrade overwrites the patched files; a
  `pacman` hook or a re-run of the installer is required after upgrades.

## Testing (no system changes)

- Build and install into a fake root: `--root "$tmp"` for the bash installer,
  `dpkg-deb -x`, `rpm2cpio | cpio -id`, and `pacman -Qip` inspection.
- Assert: backup exists after install; originals restored after remove; removing
  twice is safe; a missing backup triggers the reinstall path.
- Validate XML after install: `xmllint --noout --dtdvalid xkb.dtd rules/base.xml`.
- Compile: `setxkbmap -layout mm -variant kjp` and `xkbcomp -xkb $DISPLAY -`.

## Open questions

- Whether to ship `.lst` changes at all; many desktops read the XML only.
- How to survive distro upgrades that replace the patched files (hook vs.
  documented re-run).
- Whether to publish one package per distro family or a single tarball installer.
