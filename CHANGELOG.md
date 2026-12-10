# Changelog

All notable changes to the standalone XKB layouts are recorded here.

## Unreleased

### Changed

- Collected Western Pwo IBus research in `.knowledge/ibus/` and linked the research, regression tests, and typing guide from the developer guide.

- Removed the superseded Karen PNG, SVG, and PDF diagrams from `dev/keyboards/`. The current one-page PNG/JPG guides and their Tecla screenshot inputs remain available.

- Restored the README layout comparison, previews, and typing examples. Rewrote the installation, user, troubleshooting, and developer guides for the shipped layouts.

- Clarified the Pa'O preview guide: the PNG and JPG show Normal, Shift, and AltGr on one page. Tecla's fourth level (Shift+AltGr) has no assigned number-row output. No key mappings or images changed in this check.

- Consolidated the installer on `main` and development assets on `dev`; updated the README with CLI and Zenity installation instructions.

- Renamed layout group names to remove the `(KeyMagic)` suffix: Eastern Pwo
  Karen, Sgaw Karen (Kawthoolei), Western Pwo Karen, and Pa'O.
- Added layout credit for Khun Htetz Naing to the Western Pwo Karen XKB file.

### Fixed

- Aligned Western Pwo IBus fixed-key outputs with the versioned KeyMagic source, including seven multi-character bindings. Added a private-session regression test.

- Eastern Pwo (`kjp`) Shift+P types `ဏ` (U+100F); unshifted P remains `စ` (U+1005).
- Refreshed Tecla captures and printable layout sheets to use the current XKB group names.

- Restored Pa'O Shift+R to `၎` (U+104E), slash to `/`, and Shift+slash to `?`,
  matching the original Pa'O XKB layout.

### Added

- Added a Western Pwo IBus installer with separate table and contextual modes, persistent IBus component discovery, selective uninstall, and `DESTDIR` staging.

- Added the Western Pwo IBus layout sheet, a GTK typing screenshot, and a guide to single-key combinations and contextual reordering.

- Added an opt-in Western Pwo IBus engine for contextual mark ordering, with tests separate from the immediate-commit table.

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
