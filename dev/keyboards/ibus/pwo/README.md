# Western Pwo Karen: IBus typing guide

Use this sheet for the Western Pwo **IBus** input methods, not the standalone XKB layout. Both IBus modes use the same US physical key positions and Shift layer. The **table** commits each mapped key immediately. The **contextual engine** can hold trailing marks and change their order before committing them. [Start the contextual engine](../../../../scripts/karen/western-pwo/ibus-context/README.md).

![Western Pwo IBus keyboard: Normal and Shift layers, including punctuation and keys that produce multiple characters.](layout.png)

Read the layout by physical US key position. A dotted circle makes a combining mark visible **on the sheet only**; do not type a circle. Space passes through to the application. Backtick and tilde have no explicit mapping.

## One key, several characters

Press each combination **once**. For example, `]` and `Shift+]` both start with medial Ha, but `]` ends in the long U vowel (`U+1030`) and `Shift+]` ends in the short U vowel (`U+102F`). The numbers below are Unicode code points in typing order, independent of how the font draws them.

| Physical US key | Output | Code points (hex) |
|---|---|---|
| `f` | `ွှ` | `103D 103E` |
| `Shift+n` | `ွ့` | `103D 1037` |
| `Shift+m` | `ရွှ့` | `101B 103D 103E 1037` |
| `]` | `ှူ` | `103E 1030` |
| `Shift+]` | `ှု` | `103E 102F` |
| `Shift+,` | `ရှု` | `101B 103E 102F` |
| `Shift+.` | `ရှူ` | `101B 103E 1030` |

## Several keys, reordered marks

Type `u`, then `k`, then `d` without holding Shift. Both engines map those keys to KA, vowel U, and vowel I. The **direct table** leaves them in that order (`1000 102F 102D`). The **contextual engine** places I before U (`1000 102D 102F`). Press Space or Return to finish pending marks. The application handles the Space or Return itself.

Another example: type `f`, then `s`. In the contextual engine the medial YA from `s` moves before the WA and HA from `f`, giving `103B 103D 103E`. This is a change to the Unicode text, not a change of font.

![GTK text entry showing two verified Western Pwo examples: Shift+M followed by the reordered vowel example.](typing.png)

To reproduce the screenshot, type **Shift+M → Space → u → k → d → Return** with `western-pwo-context` active. The entry contained `ရွှ့ ကို` (`101B 103D 103E 1037`, space, `1000 102D 102F`).

[KeyMagic rule comparison and verification](../../../../.knowledge/ibus/IBUS-WESTERN-PWO.md) · [Original KeyMagic source](../../../../scripts/karen/western-pwo/keymagic/Western-Pwo_pwo.kms)
