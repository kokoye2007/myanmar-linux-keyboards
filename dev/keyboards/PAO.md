# Pa'O (`blk`)

![One-page Pa'O keyboard reference with three Tecla panels: Normal, Shift, and AltGr.](one-page/blk.png)

[Open the JPG version](one-page/blk.jpg).

Read the panels from top to bottom. Physical `2` produces Myanmar digit two (U+1042) on Normal, `ၒ` (U+1052) on Shift, and Pa'O digit two (U+116D2) on Right Alt (AltGr). Tecla can also show level 4 (Shift+AltGr), but all ten number-row keys select `NoSymbol` there. The sheet omits that level. Pa'O digits U+116D0–U+116D9 require a font that covers that range.

Shift+R types `၎` (U+104E). The slash key types `/`, and Shift+slash types `?`, matching the [original Pa'O XKB layout](https://github.com/KhunHtetzNaing/Ubuntu-PaOh-Keyboard/blob/main/pao). Shift+Space produces no text. Plain minus produces U+2212 and Shift+minus produces underscore. Context-sensitive reordering, double-tap conversions and smart backspace require an input method.

Shift+R restores the original XKB single-character output, not the full KeyMagic `၎င်း` sequence. The former sequence is still typeable as Shift+R, I, F, semicolon.

Source: [`scripts/karen/pa-o/xkb/blk`](../../scripts/karen/pa-o/xkb/blk). XKB alias: [`dev/xkb/symbols/blk`](../../dev/xkb/symbols/blk).
