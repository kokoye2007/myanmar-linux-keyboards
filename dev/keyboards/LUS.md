# Mizo (Lushai) (`lus`)

Mizo on US physical keys, Unicode Latin Extended Additional. Ships as XKB variant
`mm(lus)`. There is no IBus engine: Mizo needs only extra letters, which the
AltGr layer provides.

| Field | Value |
|---|---|
| ISO 639-3 | [`lus`](https://iso639-3.sil.org/code/lus) — Mizo (Lushai) |
| Script | Latin |
| Region | India (MZ), Myanmar (MM) |
| Menu name | Mizo |
| Levels | Normal, Shift, AltGr, Shift+AltGr |

![Mizo layout](one-page/lus.png)

## Mapping

Normal and Shift are standard US QWERTY. AltGr (Right Alt) and Shift+AltGr add:

| Key | AltGr | Shift+AltGr |
|---|---|---|
| `a` | â U+00E2 | Â U+00C2 |
| `e` | ê U+00EA | Ê U+00CA |
| `i` | î U+00EE | Î U+00CE |
| `o` | ô U+00F4 | Ô U+00D4 |
| `u` | û U+00FB | Û U+00DB |
| `t` | ṭ U+1E6D | Ṭ U+1E6C |
| `4` | ₹ U+20B9 | ₹ U+20B9 |

All other AltGr levels are `VoidSymbol` (no output).

## Install

```sh
sudo ./installers/xkb/install-standalone-xkb.sh lus
setxkbmap -layout mm -variant lus
```

In `./run`, choose `1` (XKB), then `7` or `lus`. On Wayland use the desktop's
input settings.

## Notes

- AltGr is mapped to Right Alt via `include "level3(ralt_switch)"`.
- The source community keyboard adds ṅ/Ṅ as well; this port implements the
  letters requested for the Linux layout (ṭ and the circumflex vowels).
- No dead keys, no reordering.
