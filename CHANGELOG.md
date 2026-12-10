# Changelog

Notable changes to the keyboards and installers are recorded here.

## Unreleased

### Changed

- Restored the README layout comparison, previews, and typing examples. Rewrote the installation, user, troubleshooting, and developer guides for the shipped layouts.

- Consolidated the installer on `main` and development assets on `dev`; updated the README with CLI and Zenity installation instructions.

- Renamed layout group names to remove the `(KeyMagic)` suffix: Eastern Pwo
  Karen, Sgaw Karen (Kawthoolei), Western Pwo Karen, and Pa'O.
- Added layout credit for Khun Htetz Naing to the Western Pwo Karen XKB file.

### Fixed

- Eastern Pwo (`kjp`) Shift+P types `ဏ` (U+100F); unshifted P remains `စ` (U+1005).

- Restored Pa'O Shift+R to `၎` (U+104E), slash to `/`, and Shift+slash to `?`,
  matching the original Pa'O XKB layout.

### Added

- `./run` and `./run -g` share input-method and keyboard menus with language-specific examples. They install selected standalone XKB layouts, direct Karen IBus tables, or the Western Pwo contextual engine without switching the active input source.
- Added activation instructions and an Eastern Pwo Shift+P / Shift+Y check to distinguish standalone XKB from direct IBus.
- Standalone installer for `kjp`, `ksw`, `pwo`, and `blk`, including
  `--uninstall` and `DESTDIR` staging support.
- Interactive layout selection (`1-4` or `a`) and direct installation by code
  (`install-standalone-xkb.sh ksw`).
- Post-install prompt to set up the desktop now, test the layout now, or skip.
- Optional GNOME integration: `--desktop` adds installed layouts to the current
  input sources, and `--shortcut` sets the switch key. Shortcut menu offers
  Super+Space, Alt+Shift, Ctrl+Alt, or keep current.
- `--test` applies a layout immediately with `setxkbmap`.
- Pure XKB layout sources for the four layouts, with no Compose dependency.
- 108-position audit, printable layout sheets, and one-page Tecla previews in
  PNG and JPG.
