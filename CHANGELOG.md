# Changelog

Notable changes to the keyboards and installers are recorded here.

## Unreleased

- Added a Pa'O Standard direct IBus table, layout guide, and private-session regression test. Shift+R emits the full KeyMagic sequence without requiring Compose.
- The direct table maps `a` to U+1031 without KeyMagic's temporary U+200A filler; `/` and `?` pass through and Pa'O digits remain XKB-only.

### Changed


- Removed the superseded Karen PNG, SVG, and PDF diagrams from `dev/keyboards/`. The current one-page PNG/JPG guides and their Tecla screenshot inputs remain available.

- Restored the README layout comparison, previews, and typing examples. Rewrote the installation, user, troubleshooting, and developer guides for the shipped layouts.

- Clarified the Pa'O preview guide: the PNG and JPG show Normal, Shift, and AltGr on one page. Tecla's fourth level (Shift+AltGr) has no assigned number-row output. No key mappings or images changed in this check.


- Consolidated the installer on `main` and development assets on `dev`; updated the README with CLI and Zenity installation instructions.

- Renamed layout group names to remove the `(KeyMagic)` suffix: Eastern Pwo
  Karen, Sgaw Karen (Kawthoolei), Western Pwo Karen, and Pa'O.
- Added layout credit for Khun Htetz Naing to the Western Pwo Karen XKB file.

### Fixed

- Rebuilt the Eastern Pwo `.km2` from the corrected `.kms` and verified Shift+Y, Shift+7, Shift+P, and Shift+R in the KeyMagic runtime.

- Aligned the Eastern Pwo KeyMagic source and direct IBus table with standalone XKB on Shift+Y (`ရ`, U+101B), Shift+7 (`&`, U+0026), and Shift+P (`ဏ`, U+100F). Unshifted P remains `စ` (U+1005); legacy `mm(kjp)` is unchanged.

- Refreshed Tecla captures and printable layout sheets to use the current XKB group names.


- Restored Pa'O Shift+R to `၎` (U+104E), slash to `/`, and Shift+slash to `?`,
  matching the original Pa'O XKB layout.

### Added

- `./run` and `./run -g` share input-method and keyboard menus with language-specific examples. They install selected standalone XKB layouts, direct Karen IBus tables, or the Western Pwo contextual engine without switching the active input source.
- Added activation instructions and a shared Eastern Pwo typing check for standalone XKB and direct IBus.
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
