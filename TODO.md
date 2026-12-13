# TODO

- [x] Support numbered and named selections at both terminal installer prompts.

## Documentation

- [x] Include the complete all-language `dev/` asset set and per-language knowledge notes on `main`; add Shan to the guides and knowledge index.
- [x] Document the shared `./run` and `./run -g` menus, activation after install, and the Eastern Pwo typing check for standalone XKB and direct IBus.
- [ ] Verify picker discovery and typing in a live IBus session for the three direct tables and the Western Pwo contextual engine.
- [ ] Verify Pa'O direct table picker discovery and typing in a live IBus session.
- [x] Test Pa'O direct IBus staging from both CLI and Zenity launcher paths.
- [x] Compare the old and new README and update the guides against the shipped installers and symbol files.

## Installer

### Unofficial system-wide installer

Design: [unofficial-installer-design.md](docs/ref/unofficial-installer-design.md). Modifies
distro-owned XKB files; must back up before touching anything.

- [x] Bash installer: `--root` staging, backup check, atomic replace, `--uninstall` restore.
- [x] Debian package: `preinst` backup, `postinst` replace, `prerm` delete, `postrm` restore or reinstall `xkb-data`.
- [x] RPM package: `%pre` backup, `%post` replace, `%preun` delete, `%postun` restore or reinstall `xkeyboard-config`.
- [x] Arch `PKGBUILD` + `.INSTALL` hooks and pacman hook (no repo: local build only).
- [x] Tests: fake-root install/remove, backup idempotency, missing-backup fallback, XML + `xkbcomp` validation.
- [x] Document upgrade behaviour (distro update overwrites patched files).
- [x] Arch pacman hook re-applies the patch after xkeyboard-config upgrades.
- [x] Add apt/dnf hooks so Debian and RPM upgrades re-apply the patch automatically (dpkg trigger, RPM file trigger).
- [ ] Test the RPM and Arch packages on their native distros (built and syntax-checked only).
- [x] Audit fixes (see docs/ref/unofficial-installer-audit.md): prerm/postrm restore swap, atomic symbol append, backup sha verification, `$1` phase dispatch and purge handling, third-party modification detection.
- [x] Ship `ctd` and `lus` in the XKB package; back up and restore `base.lst`/`evdev.lst`.
- [x] Fix IBus `.deb` version, Arch IBus tarball contents and checksum count.
- [x] Bootstrap: verify SHA256SUMS, pin source fallback to the release tag, fail on API errors.
- [x] CI: least-privilege permissions, SHA-pinned actions, main-only releases, full shellcheck.
- [ ] Release the fixes as `xkb-v1.0.6` and `ibus-v1.0.3`.
- [x] Add apt/dnf upgrade hooks (Arch hook done) — release blocker per docs/ref/unofficial-installer-plan-review.md.
- [ ] Test the RPM file trigger and the Arch pacman hook on native Fedora and Arch.
- [x] Record payload provenance (xkeyboard-config commit hash) and single-source the package version.
- [x] One-line bootstrap installer with OS/version detection and package fallback.
- [x] GitHub Actions: shellcheck, three regressions, build deb/rpm, attach to release.
- [x] RST user install guide (`docs/unofficial-install.rst`).
- [x] Publish tagged releases so the bootstrap can fetch packages (xkb-v1.0.0, ibus-v1.0.0).
- [x] Fix bootstrap tag/asset mismatch (BUG-1), rpmbuild dbpath (BUG-2), IBus RPM staging (BUG-4).
- [x] Split releases into independent XKB and IBus streams (BUG-3); see docs/ref/plan-xkb-ibus-releases.md.
- [x] IBus packaging: deb, rpm, Arch source PKGBUILD, staging test.
- [x] Bootstrap `--xkb` / `--ibus` / `--both`.

- [x] Add a layout selector for the terminal (interactive menu or layout codes).
- [x] Add optional GNOME input-source addition (`--desktop`).
- [x] Add optional GNOME switch-input-source shortcut (`--shortcut KEYS`).
- [ ] Add keycode inspection support.
- [x] Add a Zenity-based installer interface.
- [ ] Add a "Show keyboard layout" preview menu (tecla); Zenity GUI and CLI
      should both offer it after install.
- [ ] Register standalone layouts in `evdev.xml` and `evdev.lst` while
      preserving existing comments and creating backups.
- [ ] Confirm behavior on Wayland-only sessions.
- [x] Remove legacy `mm` XKB installer and layout sources from the release; use standalone XKB from retained XKB entry points.

## Layouts

- [x] Verify the rebuilt Eastern Pwo KeyMagic binary and compiled IBus table against the standalone XKB Shift bindings.
- [ ] Confirm the updated Eastern Pwo IBus table is selected and types `ရ & ဏ` in the logged-in desktop session.

- [x] Align Eastern Pwo Shift+Y (`ရ`), Shift+7 (`&`), and Shift+P (`ဏ`) across standalone XKB, the KeyMagic source, and direct IBus.

- [ ] Decide whether Shift+Space should stay blank in Pa'O.
- [ ] Decide whether Pa'O minus should stay `U+2212` or use ASCII `-`.
- [ ] Decide whether to restore any of the old `mm` third/fourth levels.
- [ ] Review Sgaw Shift positions that now produce no text.
- [ ] Add Western Pwo credit to user-facing documentation as well as the source.

## Shan Standard IBus

- [x] Add the 93 OU-Shan direct mappings with Ours-Uni-Team credit and omit temporary U+200B from a/s.
- [x] Map the Shan digit row `0`–`9` to U+1090–U+1099, overriding OU-Shan and XKB ASCII digits.
- [x] Include Shan in the CLI and Zenity selector as choice 6; support its code and name and retain existing menu numbers.
- [x] Route `install-specific.sh shan` and `shn` to the shared IBus installer.
- [x] Include knowledge notes, source comparison, typing guide, tests, renderer and the Shan Standard PNG on `main`.
- [x] Verify compiled mappings and metadata, private IBus commits and releases, and staged selector and installer behavior.
- [ ] Validate picker discovery, typing and font rendering in live desktop applications with native speakers.
- [ ] Implement and test backtick shortcuts, contextual reordering and smart Backspace if needed.
- [ ] Resolve upstream licensing before redistributing OU-Shan source files or binaries.
