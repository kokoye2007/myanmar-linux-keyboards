# Eastern Pwo Karen IBus typing guide

Select **EasternPwoKaren** in IBus and use US physical key positions. The layout shows the Normal and Shift layers. Blue keys have table entries, and gray keys show US pass-through. Space also passes through. A dotted circle makes a leading combining mark visible on the sheet and is omitted from the typed output.

![Eastern Pwo Karen IBus layout showing the Normal and Shift layers.](layout.png)

## Shift bindings

Each mapped key commits one code point. These bindings match the [KeyMagic source](../../../../scripts/karen/eastern-pwo/keymagic/Eastern-Pwo_kjp.kms) and [standalone XKB layout](../../kjp.md):

| US key | Output | Code point |
|---|---|---|
| Shift+Y | ရ | `U+101B` |
| Shift+7 | `&` | `U+0026` |
| Shift+P | ဏ | `U+100F` |
| Shift+R | ◌ၟ | `U+105F` |

![GTK text field showing ရ & ဏ after typing Shift+Y, Space, Shift+7, Space, Shift+P with Eastern Pwo IBus.](typing.png)

## Limits of the IBus table

The table commits each mapped key directly and preserves the order typed. Type `u`, `d`, `k` for `ကို` (`U+1000 U+102D U+102F`). Typing `u`, `k`, `d` instead gives `U+1000 U+102F U+102D`. KeyMagic's contextual rules for vowel ordering, medial ordering, and E-vowel positioning are outside the table's scope. The shortcut and abbreviation examples in the KeyMagic source are commented out.

Regenerate the image from the repository root with `python3 dev/tools/render-western-pwo-ibus.py --layout kjp`. The renderer uses Inkscape and Noto Sans Myanmar. [IBus table source](../../../../scripts/karen/eastern-pwo/ibus-table/eastern-pwo-karen.txt)
