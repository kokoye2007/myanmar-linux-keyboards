# Shan Standard

Scope: IBus direct table and standalone XKB layout. Sources in `scripts/shn/`; guide in `dev/keyboards/ibus/shn/`.

## Sources

- Fixed-output authority: Ours-Uni-Team [OU-Shan.kms](https://github.com/kokoye2007/keymagic-keyboards/blob/1b00a0fb251c916c1f60c11c00a8db19eb8a488d/Ours/OU-Shan.kms) at `1b00a0fb251c916c1f60c11c00a8db19eb8a488d`; local SHA-256 `c51dbc16fd45c32bc7c5c5571d6204cb3e554931e22b7f0e7b58355057125155`. Credit is retained in the table metadata. No upstream license grant was found, so only derived mappings, provenance, and hashes are recorded.
- XKB port source: system xkeyboard-config `mm(shn)`; SHA-256 `e6d26776976ddf29e08f7f661302aa78f9c7a98e961967c7989ce2eae9ac8d92`.
- Historical comparator: `keymagic/tables/shn-standard.db`, SHA-256 `64f81bb42ebbbf35b39670523f6f728740508ce8a0c5ce0ba29bf6d620a8e3ee`; not the authority.

## Mapping decisions

Letters follow OU-Shan, which agrees with `mm(shn)` except two keys where OU-Shan wins: Shift+F `U+1082 U+103A` and Shift+K `U+A9E6` (XKB: `U+1082`, `U+1012`). Shift+H is `U+1036` in both.

The digit row is a deliberate override of both sources: `0`–`9` emit Shan digits `U+1090`–`U+1099`. OU-Shan and XKB keep ASCII digits; OU-Shan exposes Shan digits only through its grave-prefix state.

`a` and `s` emit `U+1031` and `U+1084` directly instead of OU-Shan's temporary `U+200B` prefixes, avoiding invisible characters.

Deferred: grave/backtick prefix sequences, mark reordering, autocorrection, smart Backspace. The direct table has no prefix state. Space and unmapped keys pass through.

## Verification

Fixture `dev/tools/shn_fixture.py` transcribes the fixed rules independently, applies the ten digit overrides, and excludes the grave trigger.

| Check | Result |
|---|---|
| KMS | 97 rule occurrences, 93 unique bindings, 4 duplicates; all match the fixture |
| XKB `mm(shn)` | 93 shared bindings, 80 exact, 13 differences: F, H, K, digits |
| Comparator DB | 76 single-key rows, 64 exact, 12 differences: H, t, digits |
| Private IBus | 93/93 rows and commits exact; Space and grave pass through; 95/95 releases clean |
| Layout PNG | 1600×1380, title **Shan Standard**, 94 keycaps plus Shift+F validated |

## Standalone XKB

`scripts/shn/xkb/shn` ports system `mm(shn)` and changes only the digit row to `U+1090`–`U+1099`. `dev/xkb/symbols/shn` links to it and `dev/tools/audit-108.py` includes it with the four Karen/Pa'O layouts. Because the source is `mm(shn)`, Shift+F and Shift+K differ from the IBus table as listed above; Shift+H now matches.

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
