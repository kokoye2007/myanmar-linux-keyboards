# Shan Standard IBus typing guide

**Shan Standard** uses US physical key positions and commits each mapped key immediately. The layout follows the fixed key outputs in Ours-Uni-Team's OU-Shan Standard keyboard. It is not the Ayar layout.

![Shan Standard Normal and Shift layers, with the Shift+F combined output.](layout.png)

Blue keys have table entries; gray keys pass through. A dotted circle supports combining signs on the sheet only and is never typed. Space and backtick pass through; Shift+backtick emits a literal tilde. The digit row types Shan digits: `0` through `9` produce U+1090 through U+1099.

## Standalone XKB

A standalone XKB layout is also available as `shn`; install it with `sudo ./installers/xkb/install-standalone-xkb.sh shn` or select `1` (XKB) then `5` in `./run`. It is ported from the system `mm(shn)` variant with the digit row changed to Shan digits U+1090–U+1099.

## Deviations from upstream `mm(shn)`

This table follows Ours-Uni-Team's OU-Shan layout. Three mappings differ from
the XKB variant shipped with xkeyboard-config; each is deliberate.

| US key | This table | Upstream `mm(shn)` | Why |
|---|---|---|---|
| `0`–`9` | Shan digits `U+1090`–`U+1099` | ASCII `0`–`9` | Shan has its own digits (MYANMAR SHAN DIGIT ZERO…NINE). OU-Shan only exposes them behind its grave prefix (`\` then digit); a Shan user typing a number expects the Shan digit directly, so the table puts them on the base digit row. |
| Shift+H | `U+1036` ံ | `U+1037` ့ | `U+1036` is MYANMAR SIGN ANUSVARA, `U+1037` is MYANMAR SIGN DOT BELOW. OU-Shan maps Shift+H to anusvara, which is the mark Shan uses here. The XKB port carried the Burmese dot-below by accident. |
| Shift+K | `U+A9E6` ꧦ | `U+1012` ဒ | `U+A9E6` is MYANMAR MODIFIER LETTER SHAN REDUPLICATION, a Shan-specific character. `U+1012` is MYANMAR LETTER DA, a Burmese consonant with no Shan role; upstream `mm(shn)` had it wrong. |

The standalone XKB layout in this repository applies the same three changes, so
`mm(shn)` from our installer and the IBus table now agree.

Shift+F (`U+1082 U+103A`) is the one remaining difference: it emits two code
points, which a single XKB keysym cannot express.

## Typing check

![GTK text entry showing Shan digits 1-0, then u a, then Shift+F with Shan Standard IBus active.](typing.png)

The screenshot shows a real GTK text entry with `table:shan-standard` active. Typing `1234567890`, Space, `ua`, Space, Shift+F produced `႑႒႓႔႕႖႗႘႙႐ ၵေ ႂ်` (`U+1091`–`U+1099`, `U+1090`, space, `U+1075 U+1031`, space, `U+1082 U+103A`). To reproduce it in an isolated Xvfb/IBus session, run:

```sh
/usr/bin/python3 dev/tools/render-shan-typing.py
```

The script compiles a private database, activates the engine, asserts the committed text, and then writes `typing.png`. It needs `/usr/bin/python3` with GI (IBus and GTK 3), `ibus-table`, `xvfb-run`, `xauth`, `dbus-run-session`, `xdotool`, a window manager (`metacity`), and ImageMagick. It does not install anything or touch the live desktop.

## Typing order

Type `u`, then `a` for U+1075 U+1031. Typing `a`, then `u` produces U+1031 U+1075 instead: the table does not reorder vowels. Similarly, `u`, `s` produces U+1075 U+1084. Neither `a` nor `s` inserts OU-Shan's temporary U+200B marker.

Backtick sequences for additional letters and digits, contextual mark reordering, autocorrection and smart Backspace are deferred. Backspace is handled by the application after text has been committed; Shift+F is not promised to delete as one unit. There are no AltGr layers in this table.

## Install and verify

From the repository root, run `./run` and choose `2` (IBus), then `6`, `shn`, or `Shan Standard`. In `./run -g`, select **Shan Standard** under IBus. The direct language entry point is `bash installers/install-specific.sh shan`. The installer writes the compiled table without switching your active input source. In a fresh IBus-enabled desktop session, select **Shan Standard** or run `ibus engine table:shan-standard`.

To compile without installing, use a chosen output directory:

```sh
ibus-table-createdb -n /tmp/shan-standard.db -s scripts/shn/ibus-table/shan-standard.txt
```

The engine name for that database is `table:shan-standard`. Compilation alone does not register or activate it. These commands test the engine in a private session, check temporary staged installations, and rebuild the preview:

```sh
/usr/bin/python3 dev/tools/test-western-pwo-ibus.py --layout shn
/usr/bin/python3 dev/tools/test-shan-installer.py
/usr/bin/python3 dev/tools/render-western-pwo-ibus.py --layout shn
```

[Table source](../../../../scripts/shn/ibus-table/shan-standard.txt) | [Source comparison, provenance and limitations](../../../../.knowledge/shn/ibus/RESEARCH.md)
