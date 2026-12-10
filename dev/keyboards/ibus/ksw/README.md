# Sgaw Karen (Kawthoolei) IBus typing guide

Select **SgawKaren** in IBus and use US physical key positions. The layout shows the Normal and Shift layers. Blue keys have table entries, and gray keys show US pass-through. Space also passes through. A dotted circle makes a leading combining mark visible on the sheet and is omitted from the typed output.

![Sgaw Karen IBus layout showing the Normal and Shift layers and all 15 single-key outputs that contain multiple code points.](layout.png)

## One key, several code points

Press each key or Shift chord once to enter the full sequence. These 15 outputs follow the direct physical-key rules in KeyMagic. [KeyMagic source](../../../../scripts/karen/sgaw/keymagic/Sgaw-Kawthoolei_ksw.kms)

| Physical US key | Output | Code points in output order |
|---|---|---|
| `a` | `ဒ်` | `U+1012 U+103A` |
| `m` | `ၥ်` | `U+1065 U+103A` |
| `.` | `ၣ်` | `U+1063 U+103A` |
| `Shift+e` | `ၢၢ်` | `U+1062 U+1062 U+103A` |
| `Shift+t` | `ၢၥ်` | `U+1062 U+1065 U+103A` |
| `Shift+y` | `ၢၣ်` | `U+1062 U+1063 U+103A` |
| `Shift+u` | `ွ့` | `U+103D U+1037` |
| `Shift+o` | `ှု` | `U+103E U+102F` |
| `Shift+a` | `မ်` | `U+1019 U+103A` |
| `Shift+l` | `လီၤ` | `U+101C U+102E U+1064` |
| `Shift+;` (`:`) | `ဒီး` | `U+1012 U+102E U+1038` |
| `Shift+v` | `ျ့` | `U+103B U+1037` |
| `Shift+b` | `ှ့` | `U+103E U+1037` |
| `Shift+m` | `န့ၣ်` | `U+1014 U+1037 U+1063 U+103A` |
| `Shift+.` (`>`) | `ၢ်` | `U+1062 U+103A` |

## Typing examples

- Type `u`, then `d`, then `k`, all unshifted, for `ကို` (`U+1000 U+102D U+102F`).
- Type `e`, then `h`, then `.`, all unshifted, for `န့ၣ်`. `Shift+m` enters the same four code points in one chord.
- Type `v`, then `Shift+d`, then `Shift+r` for `လီၤ`. `Shift+l` enters the same three code points in one chord.
- Type `1`, `2`, `3` without Shift for `၁၂၃`.
- Type unshifted `n` for `ဉ` (`U+1009`).

## Limits of the IBus table

The table commits one mapped key at a time and leaves code points in the order entered. For example, `u`, `k`, `d` produces `U+1000 U+102F U+102D`. To get I before U, type `u`, `d`, `k`. KeyMagic includes contextual rules for reordering vowels and medials, and the IBus table only implements the direct key mappings. Use the listed chords for combined outputs. The standalone XKB layout has its own guide. [Sgaw Karen XKB guide](../../ksw.md)

Regenerate the image from the repository root with `python3 dev/tools/render-western-pwo-ibus.py --layout ksw`. The renderer uses Inkscape and Noto Sans Myanmar. [IBus table source](../../../../scripts/karen/sgaw/ibus-table/sgaw-karen.txt)
