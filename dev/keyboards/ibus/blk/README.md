# Pa'O Karen (`blk`): IBus direct table

The [direct table](../../../../scripts/karen/pa-o/ibus-table/pao-karen.txt) follows the measured `PaOStandard.kms` empty-composition outputs across 47 US physical keys and their normal/Shift levels. Its 92 explicit rows use literal Unicode strings, including `#` → `ဋ` (U+100B). Fullwidth `？` and `＊` reserve wildcard behavior. Each mapped press commits its entire output immediately.

![Pa'O direct table on US keys, with the base layer above the Shift layer](layout.png)

| US key | Output |
| --- | --- |
| Shift+R | `၎င်း` in one keystroke: U+104E U+1004 U+103A U+1038. |
| A (unshifted) | `ေ` (U+1031). KeyMagic temporarily prefixes a hair space; the direct table omits it so it cannot leak into saved text. |
| M (unshifted) | `ာ` (U+102C). |
| Shift+semicolon (`:`) | `ဂ` (U+1002). |
| Shift+F | Virama `္` (U+1039). |
| Shift+J | Vowel sign `ဲ` (U+1032). |
| Comma | Pa'O Karen tone `ꩻ` (U+AA7B). Shift+comma types `၊` (U+104A). |
| Period | Rumai Palaung tone `ႏ` (U+108F), used in Pa'O. Shift+period types `။` (U+104B). |
| Slash | `/` and Shift+slash (`?`) intentionally have no table rows and pass through as US punctuation. The KMS runtime consumes both without inserting text. Space also passes through. |

The test derives expectations from the committed XKB normal/Shift map, overriding Shift+R with the full sequence. It checks the source rows, compiled database, and actual IBus commits in a private session. An optional comparison runs the original KeyMagic engine on the same keys.

The table commits direct outputs without contextual reordering. Type the base consonant before vowel E. KeyMagic temporarily inserts a hair-space before vowel E; this direct table intentionally omits that preedit-only filler so it does not become saved text. Use KeyMagic if you rely on typing vowel E first, smart backspace, or automatic correction.

The number row types Myanmar digits (`၀`–`၉`, U+1040–U+1049). **Alt+digits are unsupported in the direct table.** For Pa'O digits (U+116D0–U+116D9), switch to the existing [Pa'O XKB layout](../../../../scripts/karen/pa-o/xkb/blk) and use Right Alt (AltGr) with the number row. See the [XKB reference](../../PAO.md) for its separate layers.

## Regenerate the diagram

From the repository root, run `python3 dev/keyboards/ibus/blk/render.py`. The renderer reads `pao-karen.txt` and writes `layout.png` beside the script. It needs Pillow with libraqm support and the DejaVu Sans and Noto Sans Myanmar Regular fonts. Use the same fonts and rendering library versions for byte-identical output. Dotted circles in the diagram make combining marks visible; they are not typed.
