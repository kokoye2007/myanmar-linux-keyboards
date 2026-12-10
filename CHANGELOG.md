# Changelog

All notable changes to the standalone XKB layouts and IBus keyboards are recorded here.

## Unreleased

- The CLI and Zenity IBus menus now install the Pa'O (`blk`) direct table. Use standalone XKB for Pa'O Right Alt+digits.
- Removed the legacy Karen `mm` installer, bundle and layout copies. Retained XKB entry points use the standalone installer.

### Added

- Refreshed the Eastern Pwo IBus layout sheet and added a GTK screenshot of the corrected Shift keys producing `ရ & ဏ`.
- Added the Eastern Pwo IBus layout image, typing guide, and KeyMagic comparison.
- Western Pwo IBus direct table corrected against KeyMagic fixed bindings, with isolated IBus regression tests.
- Optional Western Pwo contextual IBus engine for pending-mark ordering, with isolated reorder and composition tests.
- Western Pwo IBus layout sheet and typing guide documenting combined outputs.
- Sgaw IBus layout sheet, typing guide, and KeyMagic mapping research.
- Added a Western Pwo IBus installer with separate table and contextual modes, persistent IBus component discovery, selective uninstall, and `DESTDIR` staging.
- Added a Western Pwo IBus layout sheet, GTK typing screenshot, and guide to single-key combinations and contextual reordering.
- Added an opt-in Western Pwo IBus engine for contextual mark ordering, with tests separate from the immediate-commit table.
- Pa'O Standard direct IBus table, layout guide, and private-session regression test. Shift+R emits the full KeyMagic sequence without requiring Compose.
- Shared CLI/Zenity installer with separate XKB and IBus keyboard choices.
- Standalone installer for `kjp`, `ksw`, `pwo`, and `blk`, including `--uninstall` and `DESTDIR` staging support.
- Interactive layout selection (`1-4` or `a`) and direct installation by code (`install-standalone-xkb.sh ksw`).
- Post-install prompt to set up the desktop now, test the layout now, or skip.
- Optional GNOME integration: `--desktop` adds installed layouts to the current input sources, and `--shortcut` sets the switch key. Shortcut menu offers Super+Space, Alt+Shift, Ctrl+Alt, or keep current.
- `--test` applies a layout immediately with `setxkbmap`.
- Pure XKB layout sources for the four layouts, with no Compose dependency.
- 108-position audit, printable layout sheets, and one-page Tecla previews in PNG and JPG.
- `./run` and `./run -g` share input-method and keyboard menus with language-specific examples. They install selected standalone XKB layouts, direct Karen IBus tables, or the Western Pwo contextual engine without switching the active input source.
- Added activation instructions and a shared Eastern Pwo typing check for standalone XKB and direct IBus.

### Changed

- Standardized the Pa'O direct IBus display name and preview title as “Pa'O”.

- Organized IBus research by keyboard under `.knowledge/<language>/` and linked research, regressions, and typing guides from the developer guide.
- Removed superseded Karen PNG, SVG, and PDF diagrams from `dev/keyboards/`. Current one-page PNG/JPG guides and Tecla screenshot inputs remain available.
- Restored the README layout comparison, previews, and typing examples. Rewrote installation, user, troubleshooting, and developer guides for the shipped layouts.
- Clarified the Pa'O preview guide: PNG and JPG show Normal, Shift, and AltGr on one page. Tecla's fourth level (Shift+AltGr) has no assigned number-row output. No key mappings or images changed in this check.
- Consolidated the installer on `main` and development assets on `dev`; updated the README with CLI and Zenity installation instructions.
- Renamed layout group names to remove the `(KeyMagic)` suffix: Eastern Pwo Karen, Sgaw Karen (Kawthoolei), Western Pwo Karen, and Pa'O.
- Added layout credit for Khun Htetz Naing to the Western Pwo Karen XKB file.
- Moved research under `.knowledge/<language>/<keyboard>/`, runtime files under `scripts/karen/<keyboard>/<method>/`, and generated previews under `dev/`.
- Consolidated the IBus feature branches onto `dev`; only reviewed runtime installers, sources, and user documentation should be promoted to `main`.
- The launcher prepares selected files before requesting authorization, supports staging with `DESTDIR`, and does not switch the active input source or restart IBus.
- Pa'O direct table maps `a` to U+1031 without KeyMagic's temporary U+200A filler; `/` and `?` pass through and Pa'O digits remain XKB-only.

### Fixed

- Rebuilt the Eastern Pwo KeyMagic `.km2` so users loading the binary get the corrected Shift bindings, including Shift+R (`U+105F`).
- Updated Eastern Pwo IBus and KeyMagic source: Shift+Y types ရ (`U+101B`), Shift+7 types `&` (`U+0026`), and Shift+P types ဏ (`U+100F`). Shift+R remains U+105F.
- Sgaw unshifted `n` now emits `ဉ` (`U+1009`) as specified by its active KeyMagic rule.
- Sgaw `<` and `>` are valid inputs, matching existing table rows.
- Aligned Western Pwo IBus fixed-key outputs with the versioned KeyMagic source, including seven multi-character bindings. Added a private-session regression test.
- Eastern Pwo (`kjp`) Shift+P types `ဏ` (U+100F); unshifted P remains `စ` (U+1005).
- Refreshed Tecla captures and printable layout sheets to use the current XKB group names.
- Restored Pa'O Shift+R to `၎` (U+104E), slash to `/`, and Shift+slash to `?`, matching the original Pa'O XKB layout.
- Aligned Eastern Pwo IBus, KeyMagic, and standalone XKB outputs: Shift+Y → `ရ`, Shift+7 → `&`, Shift+P → `ဏ`; rebuilt the `.km2` to match.
- Aligned fixed Sgaw and Western Pwo IBus table outputs with active KeyMagic rules and verified compiled rows and IBus commits.
- Restored Pa'O direct IBus Shift+R to the original four-codepoint `၎င်း` sequence; direct output preserves the KeyMagic result without Compose.
