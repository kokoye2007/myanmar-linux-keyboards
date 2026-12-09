# Pa'O (`blk`)

![Pa'O keyboard map. Each key is labelled by physical US position; center shows the unshifted output, upper right shows Shift, and the third number-row output is Right Alt.](one-page/blk.png)

[Open the JPG version](one-page/blk.jpg).

On the number row, the center is the unshifted output, the upper-right value is Shift, and the third value is Right Alt (AltGr). For example, physical `2` produces Myanmar digit two (U+1042), Shift+2 produces `ၒ` (U+1052), and Right Alt+2 produces Pa'O digit two (U+116D2). Right Alt provides a third level on the digit row, not a third alphabet. Pa'O digits U+116D0–U+116D9 require a font that covers that range.

Shift+R types `၎` (U+104E). The slash key types `/`, and Shift+slash types `?`, matching the [original Pa'O XKB layout](https://github.com/KhunHtetzNaing/Ubuntu-PaOh-Keyboard/blob/main/pao). Shift+Space produces no text. Plain minus produces U+2212 and Shift+minus produces underscore. Context-sensitive reordering, double-tap conversions and smart backspace require an input method.

Shift+R restores the original XKB single-character output, not the full KeyMagic `၎င်း` sequence. The former sequence is still typeable as Shift+R, I, F, semicolon.

Source: [`scripts/karen/pa-o/xkb/blk`](../../scripts/karen/pa-o/xkb/blk). XKB alias: [`dev/xkb/symbols/blk`](../../dev/xkb/symbols/blk).
