# Myanmar Linux Keyboards

Type Eastern Pwo Karen, Sgaw Karen, Western Pwo Karen, and Pa'O on a Linux desktop using standalone XKB layouts. Each layout works without IBus, KeyMagic, or a custom Compose file. You can install one without replacing the system's Burmese (`mm`) keyboard.

## Choose your keyboard

The previews show the Normal and Shift layers on physical US key positions. Pa'O also has an AltGr layer for its digits.

| Keyboard | Install code | Try this key | One-page preview |
|---|---|---|---|
| Eastern Pwo Karen | `kjp` | Shift+P → `ဏ`; Shift+Y → `ရ` | [View layout](https://github.com/kokoye2007/myanmar-linux-keyboards/blob/dev/dev/keyboards/one-page/kjp.png) |
| Sgaw Karen (Kawthoolei) | `ksw` | Period → `ၣ` (Sgaw Karen tone mark Hathi) | [View layout](https://github.com/kokoye2007/myanmar-linux-keyboards/blob/dev/dev/keyboards/one-page/ksw.png) |
| Western Pwo Karen | `pwo` | Type `]` then `k` for `ှု` (medial Ha + vowel U) | [View layout](https://github.com/kokoye2007/myanmar-linux-keyboards/blob/dev/dev/keyboards/one-page/pwo.png) |
| Pa'O | `blk` | Right Alt+2 → Pa'O digit two (`U+116D2`); Shift+R → `၎` | [View layout](https://github.com/kokoye2007/myanmar-linux-keyboards/blob/dev/dev/keyboards/one-page/blk.png) |

## Quick start

```sh
git clone https://github.com/kokoye2007/myanmar-linux-keyboards.git
cd myanmar-linux-keyboards
sudo ./installers/xkb/install-standalone-xkb.sh
```

Choose a keyboard by number or code. To skip the selection menu, pass one or more codes, for example `sudo ./installers/xkb/install-standalone-xkb.sh ksw blk`. For a graphical checklist, run `sudo ./installers/xkb/install-standalone-xkb-gui.sh` instead (requires Zenity).

**Installing is not the same as switching.** After installing, you can add the selected layouts to your existing GNOME input sources, test on X11, or skip desktop changes. On X11, `setxkbmap -layout ksw` selects Sgaw for the current session. On native Wayland, use the compositor's input settings instead. The installer does not register entries in `evdev.xml`, so a desktop picker may not list the codes. See the [installation guide](docs/installation.md) for dependencies, desktop setup, and removal.

## Which input method?

For Western Pwo **IBus** (fixed multi-character output or contextual mark ordering), use the [Western Pwo IBus installer](docs/installation.md#western-pwo-ibus). It is separate from the XKB installers above. See the [Western Pwo IBus typing guide](dev/keyboards/ibus/pwo/README.md).

| Method | When to use it |
|---|---|
| **Standalone XKB** (`kjp`, `ksw`, `pwo`, `blk`) | Use the layouts pictured above. A key selects a symbol; XKB does not reorder earlier text or expand KeyMagic shortcuts. |
| **Legacy XKB** (`mm` variants) | Keep an existing Karen layout under Burmese, such as `mm(kjp)`. Its bindings differ: for example, legacy Eastern Pwo Shift+P types `ၮ`, not `ဏ`. |
| **IBus tables and KeyMagic sources** | The [language folders](scripts/karen/) contain separate input-method resources. They are not installed by the standalone XKB installer. |

## Guides and development

- [User guide](docs/user-guide.md): select a layout and check its output with sample keystrokes.
- [Troubleshooting](docs/troubleshooting.md): distinguish a missing layout, the wrong input source, and a missing font glyph.
- [Developer guide](docs/developer-guide.md): find the symbol files, test installation without changing your desktop, and run the layout audit.
- [`main`](https://github.com/kokoye2007/myanmar-linux-keyboards/tree/main) contains installers, runtime sources, and user guides. [`dev`](https://github.com/kokoye2007/myanmar-linux-keyboards/tree/dev/dev) also carries the screenshots, rendering tools, and 108-key audit.

Western Pwo layout credit: [Khun Htetz Naing](https://github.com/KhunHtetzNaing). Native-speaker feedback is welcome: [report a mapping issue](https://github.com/kokoye2007/myanmar-linux-keyboards/issues) with the layout code, physical key, modifier, and expected character. See [contributing](CONTRIBUTING.md), [changes](CHANGELOG.md), [planned work](TODO.md), and the [MIT license](LICENSE).
