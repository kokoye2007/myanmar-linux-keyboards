# User Guide

## Select a layout

After [installing the standalone layouts](installation.md), select the language from your desktop input-source menu. On GNOME, the installer's **Set up now** option adds the selected sources; use Super+Space unless you chose a different shortcut. The installer does not register the layouts in `evdev.xml`, so searching the desktop picker by name may not find them.

On X11, `setxkbmap -layout kjp` selects Eastern Pwo for the current session. Substitute `ksw`, `pwo`, or `blk` for the other layouts. On Wayland, use the desktop's input-source controls instead of `setxkbmap`.

## Try the keys

Open a plain text editor. The key names below refer to **physical US keyboard positions**. Hold Shift or Right Alt while pressing the indicated key.

| Standalone layout and source | Try this | Expected output |
| --- | --- | --- |
| [Eastern Pwo Karen (`kjp`)](../scripts/karen/eastern-pwo/xkb/kjp) | P, then Shift+P | `စ` (U+1005), then `ဏ` (U+100F) |
| [Sgaw Karen / Kawthoolei (`ksw`)](../scripts/karen/sgaw/xkb/ksw) | A, then Shift+A | `ဒ` (U+1012), then no text. Shift+A is explicitly blank. |
| [Western Pwo Karen (`pwo`)](../scripts/karen/western-pwo/xkb/pwo) | P, then Shift+P | `စ` (U+1005), then `ၨ` (U+1068). Layout credit: Khun Htetz Naing. |
| [Pa'O (`blk`)](../scripts/karen/pa-o/xkb/blk) | Top-row 1, then Right Alt+1 | Myanmar digit `၁` (U+1041), then Pa'O digit one (U+116D1). Right Alt (AltGr) with top-row 0 through 9 gives U+116D0 through U+116D9. |

See the [keyboard previews on `dev`](https://github.com/kokoye2007/myanmar-linux-keyboards/tree/dev/dev/keyboards) for the full layouts. If a Pa'O digit looks like a box, check the code point before changing layouts: the font may not cover the digit.

## Shan Standard IBus

In `./run`, select `2` (IBus), then `6`, `shn`, or `Shan Standard`. After installation, start a fresh IBus-enabled session and select **Shan Standard**, or run `ibus engine table:shan-standard`. Type `u`, then `a` to enter U+1075 U+1031; Shift+F enters U+1082 U+103A. The digit row types Shan digits U+1090 through U+1099. The table commits each key immediately, so type consonants before vowels. KeyMagic backtick shortcuts and contextual reordering are not implemented. See the [Shan typing guide and preview](../dev/keyboards/ibus/shn/README.md) for all mappings and the differences from XKB.

## If the output differs

For Eastern Pwo, standalone XKB and direct IBus both give `ရ` (Shift+Y), `&` (Shift+7), and `ဏ` (Shift+P). These keys cannot tell you which of those two input sources is active; check your desktop input indicator.

Standalone XKB maps keys directly; it does not run a custom Compose file, expand KeyMagic sequences, or look up IBus table entries. If you expect those input-method features, select the corresponding engine instead. The [108-key audit on `dev`](https://github.com/kokoye2007/myanmar-linux-keyboards/tree/dev/dev/audit) records direct XKB output only.
