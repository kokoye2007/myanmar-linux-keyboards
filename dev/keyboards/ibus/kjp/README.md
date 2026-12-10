# Eastern Pwo Karen IBus typing guide

Select **EasternPwoKaren** in IBus and use US physical key positions. The layout shows the Normal and Shift layers. Blue keys have table entries, and gray keys show US pass-through. Space also passes through. A dotted circle makes a leading combining mark visible on the sheet and is omitted from the typed output.

![Eastern Pwo Karen IBus layout showing the Normal and Shift layers and the single multi-code-point output on Shift+Y.](layout.png)

## One key, several code points

Press `Shift+y` once to enter both code points. This is the only active physical-key rule in the original KeyMagic source that emits multiple code points. [KeyMagic source](../../../../scripts/karen/eastern-pwo/keymagic/Eastern-Pwo_kjp.kms)

| Physical US key | Output | Code points in output order |
|---|---|---|
| `Shift+y` | `ါဲ` | `U+102B U+1032` |

## Shift bindings

The IBus table and the original KeyMagic rule produce `ၮ` (`U+106E`) on `Shift+p`. Standalone XKB `kjp` produces `ဏ` (`U+100F`) on that chord. Unshifted `p` produces `စ` (`U+1005`) in both layouts. [Eastern Pwo Karen XKB guide](../../kjp.md)

Shift+R produces `ၟ` (`U+105F`) in both. Shift+7 produces `ရ` in IBus, following KeyMagic. Standalone XKB assigns `&` to Shift+7 and `ရ` to Shift+Y. [Mapping research](../../../../.knowledge/ibus/IBUS-EASTERN-PWO.md)

## Limits of the IBus table

The table commits each mapped key directly and preserves the order typed. Type `u`, `d`, `k` for `ကို` (`U+1000 U+102D U+102F`). Typing `u`, `k`, `d` instead gives `U+1000 U+102F U+102D`. KeyMagic's contextual rules for vowel ordering, medial ordering, and E-vowel positioning are outside the table's scope. The shortcut and abbreviation examples in the KeyMagic source are commented out.

Regenerate the image from the repository root with `python3 dev/tools/render-western-pwo-ibus.py --layout kjp`. The renderer uses Inkscape and Noto Sans Myanmar. [IBus table source](../../../../scripts/karen/eastern-pwo/ibus-table/eastern-pwo-karen.txt)
