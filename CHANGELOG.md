# Changelog

Notable changes to the keyboards and installers are recorded here.

## Unreleased

- Added Mizo (ISO 639-3 `lus`) as XKB variant `mm(lus)`. US QWERTY on levels 1–2;
  AltGr adds ṭ/Ṭ, the circumflex vowels, and ₹ on AltGr+4. XKB-only.

- Added Pau Cin Hau (Tedim Chin, ISO 639-3 `ctd`) as XKB variant `mm(ctd)` and
  IBus engine `table:ctd`, ported from the MIT-licensed Keyman keyboard.

- Release notes now list every keyboard with its ISO 639-3 code, language, and
  name, generated from `docs/KEYBOARDS.md` and `docs/release-notes/`.
- README documents the binary packages (`.deb`, `.rpm`, Arch tarball) and the
  ISO codes for each keyboard.

- The terminal installer accepts menu numbers, codes, and keyboard names, including mixed selections.
- Shan Standard (`shn`) is available in the CLI and Zenity IBus selectors as choice 6, with 93 OU-Shan fixed mappings. The language installer accepts `shan` and `shn`; contextual KeyMagic rules are not implemented.
- The Shan digit row now types Shan digits U+1090–U+1099 on `0`–`9`, a deliberate departure from OU-Shan and XKB, which keep ASCII digits.
- Added a verified GTK typing screenshot and capture script for Shan Standard.
- Added a standalone Shan XKB layout (`shn`), ported from system `mm(shn)` with Shan digits U+1090–U+1099, to the shared and XKB-only installers, the 108-key audit, and `./run`.
- Included Shan knowledge notes, source comparison, typing guide, regression tests, rendering tools and the **Shan Standard** keyboard PNG on `main`.
- `main` now includes the complete `dev/` asset set for all languages: keyboard guides and previews, XKB audit exports and aliases, IBus regression and rendering tools, and per-language knowledge notes. Shan is included in the guides and knowledge index.

### Removed

- Removed legacy Karen `mm` XKB variants, their `*-layout` files, and the legacy installer. Use the standalone XKB installer for `kjp`, `ksw`, `pwo`, and `blk`.

### Changed

- Restored the README layout comparison, previews, and typing examples. Rewrote the installation, user, troubleshooting, and developer guides for the shipped layouts.

- Consolidated the installer on `main` and development assets on `dev`; updated the README with CLI and Zenity installation instructions.

- Renamed layout group names to remove the `(KeyMagic)` suffix: Eastern Pwo
  Karen, Sgaw Karen (Kawthoolei), Western Pwo Karen, and Pa'O.
- Added layout credit for Khun Htetz Naing to the Western Pwo Karen XKB file.

### Fixed

- Rebuilt the Eastern Pwo `.km2` from the corrected `.kms` and verified Shift+Y, Shift+7, Shift+P, and Shift+R in the KeyMagic runtime.

- Aligned the Eastern Pwo KeyMagic source and direct IBus table with standalone XKB on Shift+Y (`ရ`, U+101B), Shift+7 (`&`, U+0026), and Shift+P (`ဏ`, U+100F). Unshifted P remains `စ` (U+1005).

- Restored Pa'O Shift+R to `၎` (U+104E), slash to `/`, and Shift+slash to `?`,
  matching the original Pa'O XKB layout.

### Added

- `./run` and `./run -g` share input-method and keyboard menus with language-specific examples. They install selected standalone XKB layouts, direct Karen IBus tables, or the Western Pwo contextual engine without switching the active input source.
- Added the Pa'O direct IBus table to the shared installer menu. Its fixed key outputs have no AltGr layer; use XKB for Pa'O Right Alt+digits.
- Added activation instructions and a shared Eastern Pwo typing check for standalone XKB and direct IBus.
- Updated the retained TUI XKB entry point to invoke the standalone installer.
- Clarified KeyMagic source links and tested CLI and Zenity launcher coverage for Pa'O IBus selection.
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
