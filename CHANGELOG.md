# Changelog

## Unreleased

### Added

- Refreshed the Eastern Pwo IBus layout sheet and added a GTK screenshot of the corrected Shift keys producing `ရ & ဏ`.

- Added the Eastern Pwo IBus layout image, typing guide, and KeyMagic comparison.
||||||| 283c703
- Recorded the local Sgaw IBus installation and recheck in `.knowledge/ibus/IBUS-SGAW.md`.

- Western Pwo IBus direct table corrected against KeyMagic fixed bindings, with
  isolated IBus regression tests.
- Optional Western Pwo contextual IBus engine for pending-mark ordering, with
  isolated reorder and composition tests.
- Western Pwo IBus layout sheet and typing guide documenting combined outputs.
- Sgaw IBus layout sheet, typing guide, and KeyMagic mapping research.

### Fixed

- Rebuilt the Eastern Pwo KeyMagic `.km2` so users loading the binary get the corrected Shift bindings, including Shift+R (`U+105F`).

- Updated Eastern Pwo IBus and KeyMagic source: Shift+Y types ရ (U+101B), Shift+7 types `&` (U+0026), and Shift+P types ဏ (U+100F). Shift+R remains U+105F.

- Sgaw unshifted `n` now emits `ဉ` (`U+1009`) as specified by its active
  KeyMagic rule.
- Sgaw `<` and `>` are valid inputs, matching existing table rows.
