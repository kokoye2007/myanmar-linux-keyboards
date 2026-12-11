# Chin (Pau Cin Hau) (`ctd`)

Pau Cin Hau script for Tedim Chin on US physical keys, Unicode U+11AC0–U+11AF8.
Ships as XKB variant `mm(ctd)` and IBus engine `table:ctd`.

| Field | Value |
|---|---|
| ISO 639-3 | [`ctd`](https://iso639-3.sil.org/code/ctd) — Tedim Chin |
| BCP-47 | `ctd-Pauc` |
| Script | Pau Cin Hau, U+11AC0–U+11AFF |
| Region | Myanmar (MM) |
| Menu name | Chin (Pau Cin Hau) |
| Source | Keyman [`pau_cin_hau`](https://github.com/keymanapp/keyboards/tree/master/release/p/pau_cin_hau) (MIT) |
| Font | Noto Sans Pau Cin Hau (`fonts-noto-core`, SIL OFL) |

## Layout

Two layers on the US key positions. The digit row and punctuation stay ASCII on
Normal; Shift selects the shifted punctuation. Letters and the semicolon/quote/
comma/period/slash keys carry the script.

| Key | Normal | Shift |
|---|---|---|
| `p` | 𑫀 U+11AC0 | 𑫑 U+11AD1 |
| `a` | 𑫕 U+11AD5 | 𑫜 U+11ADC |
| `;` | `;` | 𑫮 U+11AEE |
| `,` | `,` | 𑫰 U+11AF0 |
| `.` | `.` | 𑫯 U+11AEF |
| `/` | `/` | 𑫶 U+11AF6 |

See the [IBus guide](ibus/ctd/README.md) for the full table and how to verify.

## Install

```sh
# XKB
sudo ./installers/xkb/install-standalone-xkb.sh ctd
setxkbmap -layout mm -variant ctd
```

```sh
# IBus
sudo ./installers/install-specific.sh shan   # not applicable; use ./run
./run    # choose ibus, then ctd
```

Or install from the release packages; see the top-level README.

## Notes

- Pure direct mapping: no dead keys, no reordering. One key → one character.
- The font must cover U+11AC0–U+11AF8; otherwise text shows boxes.
- Source: Keyman `pau_cin_hau` (MIT). Mapping adapted, no upstream files copied.
