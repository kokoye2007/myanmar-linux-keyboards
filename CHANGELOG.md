# Changelog

## Unreleased

### Added

- Added the Eastern Pwo IBus layout image, typing guide, and KeyMagic comparison.

- Western Pwo IBus direct table corrected against KeyMagic fixed bindings, with
  isolated IBus regression tests.
- Optional Western Pwo contextual IBus engine for pending-mark ordering, with
  isolated reorder and composition tests.
- Western Pwo IBus layout sheet and typing guide documenting combined outputs.
- Sgaw IBus layout sheet, typing guide, and KeyMagic mapping research.

### Fixed

- Aligned Eastern Pwo IBus fixed outputs with KeyMagic, including Shift+Y's two-code-point output and Shift+R to U+105F.

- Sgaw unshifted `n` now emits `ဉ` (`U+1009`) as specified by its active
  KeyMagic rule.
- Sgaw `<` and `>` are valid inputs, matching existing table rows.
