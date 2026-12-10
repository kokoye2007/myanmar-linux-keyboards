# Myanmar Linux Keyboards

Type Eastern Pwo Karen, Sgaw Karen, Western Pwo Karen, and Pa'O on Linux with standalone XKB layouts, or choose IBus for the Karen languages and Pa'O direct table. The XKB layouts work without IBus, KeyMagic, or a custom Compose file and leave the system's Burmese (`mm`) keyboard intact.

## Choose your keyboard

The examples and previews below are for standalone XKB on physical US key positions. Pa'O also has an AltGr layer for its digits.

| Keyboard | Install code | Try this key | One-page preview |
|---|---|---|---|
| Eastern Pwo Karen | `kjp` | Shift+Y → `ရ`; Shift+7 → `&`; Shift+P → `ဏ` | [View layout](https://github.com/kokoye2007/myanmar-linux-keyboards/blob/dev/dev/keyboards/one-page/kjp.png) |
| Sgaw Karen (Kawthoolei) | `ksw` | Period → `ၣ` (Sgaw Karen tone mark Hathi) | [View layout](https://github.com/kokoye2007/myanmar-linux-keyboards/blob/dev/dev/keyboards/one-page/ksw.png) |
| Western Pwo Karen | `pwo` | Type `]` then `k` for `ှု` (medial Ha + vowel U) | [View layout](https://github.com/kokoye2007/myanmar-linux-keyboards/blob/dev/dev/keyboards/one-page/pwo.png) |
| Pa'O | `blk` | Right Alt+2 → Pa'O digit two (`U+116D2`); Shift+R → `၎` | [View layout](https://github.com/kokoye2007/myanmar-linux-keyboards/blob/dev/dev/keyboards/one-page/blk.png) |

## Quick start

```sh
git clone https://github.com/kokoye2007/myanmar-linux-keyboards.git
cd myanmar-linux-keyboards
./run
```

Run `./run` in a terminal or `./run -g` for Zenity. Both menus explain the same choices: select `xkb` or `ibus`, then one or more keyboard codes (space-separated in the terminal). Start as your desktop user; authorization is requested only to install system files.

**Installing does not switch keyboards.** For XKB, select the layout in your desktop session; for IBus, start a fresh IBus session and select the installed engine. The [installation guide](docs/installation.md) covers activation, picker limitations, and the separate XKB installer with its optional desktop setup prompt.

## Which input method?

For Western Pwo **IBus** (fixed multi-character output or contextual mark ordering), use the [shared installer](docs/installation.md#interactive-installer) or the [Western Pwo IBus installer](docs/installation.md#western-pwo-ibus). See the [Western Pwo IBus typing guide](dev/keyboards/ibus/pwo/README.md). For Pa'O direct IBus, see its [typing guide](dev/keyboards/ibus/blk/README.md).

| Method | When to use it |
|---|---|
| **Standalone XKB** (`kjp`, `ksw`, `pwo`, `blk`) | Use the layouts pictured above. A key selects a symbol; XKB does not reorder earlier text or expand KeyMagic shortcuts. |
| **Legacy XKB** (`mm` variants) | Keep an existing Karen layout under Burmese, such as `mm(kjp)`. Its bindings differ: for example, legacy Eastern Pwo Shift+P types `ၮ`, not `ဏ`. |
| **Direct IBus tables** (`kjp`, `ksw`, `pwo`, `blk`) | Eastern Pwo matches the three `kjp` examples above. One key can produce several characters in other tables: Sgaw Shift+M types `န့ၣ်`; Western Pwo Shift+] types `ှု`; Pa'O Shift+R emits `၎င်း`. Pa'O digits remain XKB-only. |
| **Contextual IBus** (`pwo-context`) | Uses the Western Pwo table keys but reorders certain pending vowel and medial marks. It does not rewrite committed text. |
| **KeyMagic** | Separate sources remain in the [language folders](scripts/karen/); neither launcher backend installs KeyMagic. |

## Guides and development

- [User guide](docs/user-guide.md): select a layout and check its output with sample keystrokes.
- [Troubleshooting](docs/troubleshooting.md): distinguish a missing layout, the wrong input source, and a missing font glyph.
- [Developer guide](docs/developer-guide.md): find the symbol files, test installation without changing your desktop, and run the layout audit.
- [`main`](https://github.com/kokoye2007/myanmar-linux-keyboards/tree/main) contains installable XKB and IBus runtimes, the shared CLI/Zenity installer, and user guides. [`dev`](https://github.com/kokoye2007/myanmar-linux-keyboards/tree/dev) carries audits, research, IBus screenshots, rendering tools, and keyboard previews under `dev/`.

Western Pwo layout credit: [Khun Htetz Naing](https://github.com/KhunHtetzNaing). Native-speaker feedback is welcome: [report a mapping issue](https://github.com/kokoye2007/myanmar-linux-keyboards/issues) with the layout code, physical key, modifier, and expected character. See [contributing](CONTRIBUTING.md), [changes](CHANGELOG.md), [planned work](TODO.md), and the [MIT license](LICENSE).
