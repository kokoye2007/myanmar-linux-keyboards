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

The IBus table follows Ours-Uni-Team's OU-Shan fixed outputs, with the same Shan
digit row. It differs from the XKB port at three Shift keys:

| Key | IBus | XKB `mm(shn)` |
|---|---|---|
| Shift+F | `U+1082 U+103A` | `U+1082` |
| Shift+H | `U+1036` | `U+1037` |
| Shift+K | `U+A9E6` | `U+1012` |

Install with `./run` (choose `2`, then `6`) or
`bash installers/install-specific.sh shan`. See the
[IBus typing guide](ibus/shn/README.md) for typing order, the verified
screenshot, and limitations (no contextual reordering or smart Backspace).

## Notes

- The digit row is a deliberate override: upstream `mm(shn)` keeps ASCII digits.
  See [upstream/adding-a-variant.md](../../upstream/adding-a-variant.md) for the
  proposal to change this upstream.
- Research, source hashes, and verified counts:
  [`.knowledge/shn/ibus/RESEARCH.md`](../../.knowledge/shn/ibus/RESEARCH.md).
