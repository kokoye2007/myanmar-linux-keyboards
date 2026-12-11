# Keyboard Guides

IBus guides are available for [Eastern Pwo Karen](ibus/kjp/README.md), [Western Pwo Karen](ibus/pwo/README.md), [Sgaw Karen (Kawthoolei)](ibus/ksw/README.md), [Pa'O](ibus/blk/README.md), [Shan Standard](ibus/shn/README.md), and [Chin (Pau Cin Hau)](ibus/ctd/README.md).

Five standalone XKB layouts are available for Karen, Pa'O and Shan. The one-page previews show the direct output for each physical key across the layout's levels. Shan Standard also has an IBus table and its own two-layer preview in `ibus/shn/`.

| Language | Code | Guide | Preview PNG | JPG |
|---|---|---|---|---|
| Eastern Pwo Karen | `kjp` | [Guide](kjp.md) | [PNG](one-page/kjp.png) | [JPG](one-page/kjp.jpg) |
| Western Pwo Karen | `pwo` | [Guide](pwo.md) | [PNG](one-page/pwo.png) | [JPG](one-page/pwo.jpg) |
| Sgaw Karen / Kawthoolei | `ksw` | [Guide](ksw.md) | [PNG](one-page/ksw.png) | [JPG](one-page/ksw.jpg) |
| Pa'O | `blk` | [Guide](PAO.md) | [PNG](one-page/blk.png) | [JPG](one-page/blk.jpg) |
| Shan Standard | `shn` | [Guide](SHAN.md) · [IBus](ibus/shn/README.md) | [PNG](ibus/shn/layout.png) | — |
| Chin (Pau Cin Hau) | `ctd` | [Guide](CTD.md) · [IBus](ibus/ctd/README.md) | [PNG](one-page/ctd.png) | [JPG](one-page/ctd.jpg) |
| Mizo (Lushai) | `lus` | [Guide](LUS.md) | [PNG](one-page/lus.png) | [JPG](one-page/lus.jpg) |

Read the Tecla panels from top to bottom: Normal, Shift, and, for Pa'O, AltGr. The individual screenshots beside this README are the inputs to the one-page guides. Rebuild the PNG and JPG versions from the repository root with `python3 dev/tools/render-karen-layouts.py --one-page`. Rebuild the Shan IBus preview with `python3 dev/tools/render-western-pwo-ibus.py --layout shn`.

These pages document plain XKB output, except Shan, which documents direct IBus output. They do not represent KeyMagic sequences, contextual reordering, autocorrection, or other input-method behavior. Source maps are linked from each guide under `scripts/`; their XKB-visible aliases are in `dev/xkb/symbols/`.
