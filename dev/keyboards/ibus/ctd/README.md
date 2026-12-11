# Chin (Pau Cin Hau) IBus engine

`table:ctd` — a direct IBus table for the Pau Cin Hau script (Tedim Chin),
Unicode U+11AC0–U+11AF8, on US physical keys.

![Pau Cin Hau reference](../../one-page/ctd.png)

## Install and activate

```sh
./run            # choose ibus, then ctd
```

Or install the release package, then start a fresh IBus session and select
**Chin (Pau Cin Hau)**, or run:

```sh
ibus engine table:ctd
```

## Verify

Compile and inspect the table without installing:

```sh
ibus-table-createdb -n /tmp/ctd.db -s scripts/pau-cin-hau/ibus-table/ctd.txt
```

The private-session test checks every row against the Keyman source:

```sh
bash installers/unofficial/ibus/tests/test-ibus.sh
```

## Typing

| Key | Normal | Shift |
|---|---|---|
| `p` | 𑫀 | 𑫑 |
| `a` | 𑫕 | 𑫜 |
| `;` | `;` | 𑫮 |
| `,` | `,` | 𑫰 |

Digits and most punctuation stay ASCII. There are no dead keys and no contextual
rules, so typed order is preserved exactly.

## Font

Install `fonts-noto-core` (Debian/Ubuntu) or a font covering U+11AC0–U+11AF8.
Without it the characters render as boxes.

## Source

Ported from the MIT-licensed Keyman keyboard
[`pau_cin_hau`](https://github.com/keymanapp/keyboards/tree/master/release/p/pau_cin_hau).
Keymap reference: [Keyman help](https://help.keyman.com/keyboard/pau_cin_hau/current-version).
