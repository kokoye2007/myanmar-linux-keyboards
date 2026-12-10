# Changelog

## Unreleased

### Added

- Recorded the local Sgaw IBus installation and recheck in `.knowledge/ibus/IBUS-SGAW.md`.

- Western Pwo IBus direct table corrected against KeyMagic fixed bindings, with
  isolated IBus regression tests.
- Optional Western Pwo contextual IBus engine for pending-mark ordering, with
  isolated reorder and composition tests.
- Western Pwo IBus layout sheet and typing guide documenting combined outputs.
- Sgaw IBus layout sheet, typing guide, and KeyMagic mapping research.

### Fixed

- Sgaw unshifted `n` now emits `ဉ` (`U+1009`) as specified by its active
  KeyMagic rule.
- Sgaw `<` and `>` are valid inputs, matching existing table rows.
