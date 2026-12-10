# Keyboard Guides

IBus guides are available for [Eastern Pwo Karen](ibus/kjp/README.md), [Western Pwo Karen](ibus/pwo/README.md), [Sgaw Karen (Kawthoolei)](ibus/ksw/README.md), and [Pa'O](ibus/blk/README.md).

Four standalone XKB layouts are available for Karen and Pa'O. The one-page previews show the direct output for each physical key across the layout's levels.

| Language | Code | Guide | Preview PNG | JPG |
|---|---|---|---|---|
| Eastern Pwo Karen | `kjp` | [Guide](kjp.md) | [PNG](one-page/kjp.png) | [JPG](one-page/kjp.jpg) |
| Western Pwo Karen | `pwo` | [Guide](pwo.md) | [PNG](one-page/pwo.png) | [JPG](one-page/pwo.jpg) |
| Sgaw Karen / Kawthoolei | `ksw` | [Guide](ksw.md) | [PNG](one-page/ksw.png) | [JPG](one-page/ksw.jpg) |
| Pa'O | `blk` | [Guide](PAO.md) | [PNG](one-page/blk.png) | [JPG](one-page/blk.jpg) |

Read the Tecla panels from top to bottom: Normal, Shift, and, for Pa'O, AltGr. The individual screenshots beside this README are the inputs to the one-page guides. Rebuild the PNG and JPG versions from the repository root with `python3 dev/tools/render-karen-layouts.py --one-page`.

These pages document plain XKB output. They do not represent KeyMagic sequences, contextual reordering, autocorrection, or other input-method behavior. Source maps are linked from each guide under `scripts/karen/`; their XKB-visible aliases are in `dev/xkb/symbols/`.
