# Karen keyboard exports

| Tecla preview | All levels on one page | Normal | Shift | Right Alt |
|---|---|---|---|---|
| Eastern Pwo | [kjp.png](one-page/kjp.png) | [Normal](kjp-tecla-normal.png) | [Shift](kjp-tecla-shift.png) | |
| Sgaw | [ksw.png](one-page/ksw.png) | [Normal](ksw-tecla-normal.png) | [Shift](ksw-tecla-shift.png) | |
| Western Pwo | [pwo.png](one-page/pwo.png) | [Normal](pwo-tecla-normal.png) | [Shift](pwo-tecla-shift.png) | |
| Pa'O | [blk.png](one-page/blk.png) | [Normal](blk-normal.png) | [Shift](blk-shift.png) | [Digits](blk-altgr.png) |

These sheets show four KeyMagic-derived XKB layouts. Each key shows the unshifted character in the center and the shifted character in the upper-right corner.

Rebuild the four one-page Tecla previews from their existing screenshots with `python3 tools/render-karen-layouts.py --one-page`. This optional mode requires Pillow; the default command continues to generate only the three SVG layout sheets.

- [Eastern Pwo (`kjp`) guide](kjp.md) · [PNG](kjp.png) · [PDF](kjp.pdf)
- [Sgaw Kawthoolei (`ksw`) guide](ksw.md) · [PNG](ksw.png) · [PDF](ksw.pdf)
- [Western Pwo (`pwo`) guide](pwo.md) · [PNG](pwo.png) · [PDF](pwo.pdf)

The upper-left label identifies the physical US key, not its output. A blank denotes `VoidSymbol`. Keys not overridden by the Karen map retain both US levels, including punctuation. These pure XKB sheets do not show KeyMagic multi-character outputs or contextual rewrites.
