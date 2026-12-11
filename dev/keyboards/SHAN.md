# Shan Standard (`shn`)

Shan Standard ships as both a standalone XKB layout and a direct IBus table.

![Shan Standard Normal and Shift layers.](ibus/shn/layout.png)

Source: [`scripts/shn/xkb/shn`](../../scripts/shn/xkb/shn) (XKB) and
[`scripts/shn/ibus-table/shan-standard.txt`](../../scripts/shn/ibus-table/shan-standard.txt)
(IBus). XKB alias: [`dev/xkb/symbols/shn`](../xkb/symbols/shn). Typing guide:
[IBus guide](ibus/shn/README.md).

## XKB (`shn`)

Ported from the system xkeyboard-config `mm(shn)` variant. Letters and Shift
match `mm(shn)`; the digit row is changed to Shan digits.

| Physical key | Output |
|---|---|
| `1`…`9`, `0` | Shan digits `U+1091`…`U+1099`, `U+1090` |
| Shift+digit | ASCII `! @ # $ % ^ & * ( )` |
| Shift+F | `U+1082` |
| Space / Shift+Space | space / nothing |

Install and test:

```sh
sudo ./installers/xkb/install-standalone-xkb.sh shn
setxkbmap -layout shn          # X11 test
```

In `./run`, choose `1` (XKB), then `5`. The layout needs no IBus and leaves the
system `mm` keyboard untouched. Remove it with
`sudo ./installers/xkb/install-standalone-xkb.sh --uninstall shn`.

## IBus

The IBus table follows Ours-Uni-Team's OU-Shan layout, with the same Shan
digit row.

Install with `./run` (choose `2`, then `6`) or
`bash installers/install-specific.sh shan`. See the
[IBus typing guide](ibus/shn/README.md) for typing order, the verified
screenshot, and limitations (no contextual reordering or smart Backspace).

## Deviations from upstream `mm(shn)`

Both the XKB layout and the IBus table in this repository change three mappings
from the xkeyboard-config `mm(shn)` variant. Each is deliberate.

| US key | Ours | Upstream `mm(shn)` | Why |
|---|---|---|---|
| `0`–`9` | Shan digits `U+1090`–`U+1099` | ASCII `0`–`9` | Shan has its own digits. OU-Shan exposes them only behind a grave prefix; typing a number should give the Shan digit directly. |
| Shift+H | `U+1036` ံ | `U+1037` ့ | `U+1036` is MYANMAR SIGN ANUSVARA; `U+1037` is MYANMAR SIGN DOT BELOW. Shan uses anusvara here. |
| Shift+K | `U+A9E6` ꧦ | `U+1012` ဒ | `U+A9E6` is MYANMAR MODIFIER LETTER SHAN REDUPLICATION. `U+1012` is MYANMAR LETTER DA, a Burmese consonant; upstream had it wrong. |

The only remaining IBus/XKB difference is Shift+F (`U+1082 U+103A`), a
two-code-point output that one XKB keysym cannot represent.

## Notes

- The digit row is a deliberate override: upstream `mm(shn)` keeps ASCII digits.
  The proposal to change this upstream is on the `upstream-request` branch
  (`upstream/adding-a-variant.md`).
- Research, source hashes, and verified counts:
  [`.knowledge/shn/ibus/RESEARCH.md`](../../.knowledge/shn/ibus/RESEARCH.md).
