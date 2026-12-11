# Shan Standard

Scope: IBus direct table and standalone XKB layout. Sources in `scripts/shn/`; guide in `dev/keyboards/ibus/shn/`.

## Sources

- Fixed-output authority: Ours-Uni-Team [OU-Shan.kms](https://github.com/kokoye2007/keymagic-keyboards/blob/1b00a0fb251c916c1f60c11c00a8db19eb8a488d/Ours/OU-Shan.kms) at `1b00a0fb251c916c1f60c11c00a8db19eb8a488d`; local SHA-256 `c51dbc16fd45c32bc7c5c5571d6204cb3e554931e22b7f0e7b58355057125155`. Credit is retained in the table metadata. No upstream license grant was found, so only derived mappings, provenance, and hashes are recorded.
- XKB port source: system xkeyboard-config `mm(shn)` (stock SHA-256 `e6d26776976ddf29e08f7f661302aa78f9c7a98e961967c7989ce2eae9ac8d92`), with the digit, Shift+H and Shift+K changes below. The patched `symbols/mm` in the upstream branch is SHA-256 `2a64e7569e62e850a0f5c38f99f1e647f32594632c99e369fd8b856c0b113c30`.
- Historical comparator: `keymagic/tables/shn-standard.db`, SHA-256 `64f81bb42ebbbf35b39670523f6f728740508ce8a0c5ce0ba29bf6d620a8e3ee`; not the authority.

## Mapping decisions

Letters follow OU-Shan. The repository's XKB port now applies the same three
deviations from upstream `mm(shn)`, so both agree apart from Shift+F:

- **Digit row** — `0`–`9` emit Shan digits `U+1090`–`U+1099`. Upstream keeps ASCII
  digits and only exposes Shan digits behind OU-Shan's grave prefix. Rationale:
  Shan has its own digit set; typing a number should produce the Shan digit.
- **Shift+H** — `U+1036` MYANMAR SIGN ANUSVARA, not upstream's `U+1037`
  MYANMAR SIGN DOT BELOW. Shan uses anusvara here; the upstream port carried the
  Burmese dot-below.
- **Shift+K** — `U+A9E6` MYANMAR MODIFIER LETTER SHAN REDUPLICATION, not
  upstream's `U+1012` MYANMAR LETTER DA. `U+1012` is a Burmese consonant with no
  Shan role; the upstream value was wrong.

Shift+F (`U+1082 U+103A`) stays IBus-only: one XKB keysym cannot emit two code
points.

The digit row is a deliberate override of both sources: `0`–`9` emit Shan digits `U+1090`–`U+1099`. OU-Shan and XKB keep ASCII digits; OU-Shan exposes Shan digits only through its grave-prefix state.

`a` and `s` emit `U+1031` and `U+1084` directly instead of OU-Shan's temporary `U+200B` prefixes, avoiding invisible characters.

Deferred: grave/backtick prefix sequences, mark reordering, autocorrection, smart Backspace. The direct table has no prefix state. Space and unmapped keys pass through.

## Verification

Fixture `dev/tools/shn_fixture.py` transcribes the fixed rules independently, applies the ten digit overrides, and excludes the grave trigger.

| Check | Result |
|---|---|
| KMS | 97 rule occurrences, 93 unique bindings, 4 duplicates; all match the fixture |
| Our XKB `shn` | 93/93 bindings match this table exactly (verified by `dev/tools/compare-shn-sources.py` after the digit/H/K changes) |
| Comparator DB (upstream `mm(shn)` snapshot) | 76 single-key rows, 64 exact, 12 differences: H, t, digits — expected, since this table deviates on digits, H and K |
| Private IBus | 93/93 rows and commits exact; Space and grave pass through; 95/95 releases clean |
| Layout PNG | 1600×1380, title **Shan Standard**, 94 keycaps plus Shift+F validated |

## Standalone XKB

`scripts/shn/xkb/shn` ports system `mm(shn)` and applies the digit, Shift+H and Shift+K changes above. `dev/xkb/symbols/shn` links to it and `dev/tools/audit-108.py` includes it with the four Karen/Pa'O layouts. The XKB port applies the digit, Shift+H and Shift+K changes listed above, so only Shift+F differs from the IBus table.

## Commands

```sh
/usr/bin/python3 dev/tools/test-shan-installer.py
/usr/bin/python3 dev/tools/test-western-pwo-ibus.py --layout shn
/usr/bin/python3 dev/tools/render-western-pwo-ibus.py --layout shn
/usr/bin/python3 dev/tools/render-shan-typing.py
/usr/bin/python3 dev/tools/compare-shn-sources.py OU-Shan.kms /usr/share/X11/xkb/symbols/mm shn-standard.db
python3 dev/tools/audit-108.py --check
```

Tests use temporary HOME/XDG directories, a private display, and a private session bus. The comparator opens SQLite read-only. Native-speaker review and live desktop testing remain pending.
