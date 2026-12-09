# Eastern Pwo Karen (`kjp`)

![Eastern Pwo keyboard map. Each key is labelled by physical US position; center shows the unshifted output and upper right shows Shift.](one-page/kjp.png)

[Open the JPG version](one-page/kjp.jpg).

In standalone XKB, P types `စ` (U+1005) and Shift+P types `ဏ` (U+100F).

The map shows two levels: the center of each key is the unshifted output, and the upper-right value is the Shift output. For example, Shift+Y produces `ရ` (U+101B), while Shift+7 produces `&` (U+0026). Myanmar digits appear on the number row. The physical key labels identify US keyboard positions, not the characters produced.

**KeyMagic comparison:** Shift+R (`AD04`) produces `ၟ` (`U+105F`), and Shift+`[` (`AD11`) produces `ၯ` (`U+106F`). The XKB map matches both. `U+1082` appears in a KeyMagic variable declaration, but it is not the active Shift+R output; the active rule explicitly emits `U+105F`.

Blank cells indicate no text output. Unmapped positions retain their US output. The source KeyMagic sequence `U+102B U+1032` remains typeable with G followed by Shift+J, but XKB does not perform contextual reordering or autocorrection.

Source: [`scripts/karen/eastern-pwo/xkb/kjp`](../../scripts/karen/eastern-pwo/xkb/kjp). XKB alias: [`dev/xkb/symbols/kjp`](../../dev/xkb/symbols/kjp). See [Eastern Pwo project notes](../../scripts/karen/eastern-pwo/README.md).
