# Supported keyboards

Canonical list of the layouts and engines shipped by the unofficial packages.
Use these names and codes in release notes, documentation, and bug reports.

## XKB layouts

Selected with `setxkbmap -layout mm -variant <code>` or the desktop's input
settings. All are variants of the Burmese (`mm`) layout.

| ISO 639-3 | Language | Keyboard name | Variant |
|---|---|---|---|
| [`kjp`](https://iso639-3.sil.org/code/kjp) | Pwo Eastern Karen | Eastern Pwo Karen | `mm(kjp)` |
| [`ksw`](https://iso639-3.sil.org/code/ksw) | S'gaw Karen | Sgaw Karen (Kawthoolei) | `mm(ksw)` |
| [`pwo`](https://iso639-3.sil.org/code/pwo) | Pwo Western Karen | Western Pwo Karen | `mm(pwo)` |
| [`blk`](https://iso639-3.sil.org/code/blk) | Pa'o Karen | Pa'O | `mm(blk)` |
| [`shn`](https://iso639-3.sil.org/code/shn) | Shan | Shan Standard | `mm(shn)` |

## IBus engines

Selected in the input-method picker or with `ibus engine <name>`.

| ISO 639-3 | Language | Keyboard name | IBus engine |
|---|---|---|---|
| [`kjp`](https://iso639-3.sil.org/code/kjp) | Pwo Eastern Karen | Eastern Pwo Karen | `table:eastern-pwo-karen` |
| [`ksw`](https://iso639-3.sil.org/code/ksw) | S'gaw Karen | Sgaw Karen | `table:sgaw-karen` |
| [`pwo`](https://iso639-3.sil.org/code/pwo) | Pwo Western Karen | Western Pwo Karen | `table:western-pwo-karen` |
| [`pwo`](https://iso639-3.sil.org/code/pwo) | Pwo Western Karen | Western Pwo Karen (contextual) | `western-pwo-context` |
| [`blk`](https://iso639-3.sil.org/code/blk) | Pa'o Karen | Pa'O | `table:pao-karen` |
| [`shn`](https://iso639-3.sil.org/code/shn) | Shan | Shan Standard | `table:shan-standard` |

The contextual engine reorders pending Western Pwo marks before commit; the
direct `table:western-pwo-karen` keeps typed order.

## Notes

- Shan Standard XKB uses Shan digits U+1090–U+1099 on the number row.
- Pa'O XKB puts Pa'O digits U+116D0–U+116D9 on Right Alt (level 3).
- The IBus tables emit fixed single-key output; they do not reorder text.
- `kar` (Karen, collective) also appears in the metadata of the Karen tables.
