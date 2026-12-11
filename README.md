# Myanmar Linux Keyboards

Type Eastern Pwo Karen, Sgaw Karen, Western Pwo Karen, Pa'O, and Shan Standard on Linux with standalone XKB layouts, or choose IBus direct tables for the same five languages. The XKB layouts work without IBus, KeyMagic, or a custom Compose file and leave the system's Burmese (`mm`) keyboard intact.

## Choose your keyboard

The examples and previews below are for standalone XKB on physical US key positions. Pa'O also has an AltGr layer for its digits. Shan Standard types Shan digits U+1090–U+1099 on the digit row.

| Keyboard | Install code | Try this key | One-page preview |
|---|---|---|---|
| Eastern Pwo Karen | `kjp` | Shift+Y → `ရ`; Shift+7 → `&`; Shift+P → `ဏ` | [View layout](https://github.com/kokoye2007/myanmar-linux-keyboards/blob/dev/dev/keyboards/one-page/kjp.png) |
| Sgaw Karen (Kawthoolei) | `ksw` | Period → `ၣ` (Sgaw Karen tone mark Hathi) | [View layout](https://github.com/kokoye2007/myanmar-linux-keyboards/blob/dev/dev/keyboards/one-page/ksw.png) |
| Western Pwo Karen | `pwo` | Type `]` then `k` for `ှု` (medial Ha + vowel U) | [View layout](https://github.com/kokoye2007/myanmar-linux-keyboards/blob/dev/dev/keyboards/one-page/pwo.png) |
| Pa'O | `blk` | Right Alt+2 → Pa'O digit two (`U+116D2`); Shift+R → `၎` | [View layout](https://github.com/kokoye2007/myanmar-linux-keyboards/blob/dev/dev/keyboards/one-page/blk.png) |
| Shan Standard | `shn` | Digit row → Shan digits `U+1090`–`U+1099`; Shift+F → `U+1082 U+103A` (IBus) | [View layout](dev/keyboards/ibus/shn/layout.png) |

## Install from packages

No git clone needed. Each release ships native packages and a one-line
installer that detects your distribution.

```sh
curl -fsSL https://raw.githubusercontent.com/kokoye2007/myanmar-linux-keyboards/main/installers/unofficial/bootstrap.sh | sudo sh
```

The script prints your distribution and version, asks for confirmation, then
installs the right package. Pass options after `sh -s --`:
`--source` (patch files instead of using a package), `--version V`,
`--dry-run`, `--yes`, `--uninstall`.

| Distribution | Package | Install manually |
|---|---|---|
| Debian / Ubuntu | `myanmar-xkb-unofficial_<version>_all.deb` | `sudo apt install ./myanmar-xkb-unofficial_1.0.0_all.deb` |
| Fedora / RHEL | `myanmar-xkb-unofficial-<version>-1.noarch.rpm` | `sudo dnf install ./myanmar-xkb-unofficial-1.0.0-1.noarch.rpm` |
| Arch Linux | `myanmar-xkb-arch-<version>.tar.gz` | extract, then `makepkg -si` in the directory |
| Any (source) | — | `sudo sh bootstrap.sh --source` |

Packages are attached to [releases](https://github.com/kokoye2007/myanmar-linux-keyboards/releases)
with a `SHA256SUMS` file. Verify before installing:

```sh
sha256sum -c SHA256SUMS
```

> **Unofficial.** These packages modify files owned by `xkb-data` /
> `xkeyboard-config`. A distribution upgrade replaces them; Arch re-applies via a
> pacman hook, Debian and RPM need the installer re-run. The permanent fix is the
> upstream request in [`upstream/`](upstream/README.md).

Full guide: [docs/unofficial-install.rst](docs/unofficial-install.rst).

## Quick start

```sh
git clone https://github.com/kokoye2007/myanmar-linux-keyboards.git
cd myanmar-linux-keyboards
./run
```

Run `./run` in a terminal or `./run -g` for Zenity. In the terminal, choose `1` or `xkb` for XKB, or `2` or `ibus` for IBus. At the keyboard prompt, enter menu numbers, codes, or names separated by spaces (for example, `1 Pa'O`). Start as your desktop user; authorization is requested only to install system files.

For Shan Standard, choose `1` (XKB) then `5` for the standalone layout, or `2` (IBus) then `6` for the direct table. See the [Shan installation notes](docs/installation.md#shan-standard-ibus), [typing guide](dev/keyboards/ibus/shn/README.md), and [layout preview](dev/keyboards/ibus/shn/layout.png).

**Installing does not switch keyboards.** For XKB, select the layout in your desktop session; for IBus, start a fresh IBus session and select the installed engine. The [installation guide](docs/installation.md) covers activation, picker limitations, and the separate XKB installer with its optional desktop setup prompt.

## Which input method?

| Method | When to use it |
|---|---|
| **Standalone XKB** (`kjp`, `ksw`, `pwo`, `blk`, `shn`) | Use the layouts pictured above. A key selects a symbol; XKB does not reorder earlier text or expand KeyMagic shortcuts. Shan Standard XKB types Shan digits U+1090–U+1099 on the digit row. |
| **Direct IBus tables** (`kjp`, `ksw`, `pwo`, `blk`, `shn`) | Fixed output per key, sometimes several characters. Sgaw Shift+M types `န့ၣ်`; Western Pwo Shift+] types `ှု`; Pa'O Shift+R types `၎င်း`; Shan Shift+F types U+1082 U+103A and its digit row types U+1090–U+1099. Pa'O direct input has no AltGr layer; use the XKB layout for Right Alt+digits. |
| **Contextual IBus** (`pwo-context`) | Uses the Western Pwo table keys but reorders certain pending vowel and medial marks. It does not rewrite committed text. |
| **KeyMagic** | Separate sources remain in the [language folders](scripts/karen/); neither launcher backend installs [KeyMagic](https://keymagic.net). |

## Guides and development

- [User guide](docs/user-guide.md): select a layout and check its output with sample keystrokes.
- [Troubleshooting](docs/troubleshooting.md): distinguish a missing layout, the wrong input source, and a missing font glyph.
- [Developer guide](docs/developer-guide.md): find the symbol files, test installation without changing your desktop, and run the layout audit.
- [Upstream guide](upstream/README.md): learn XKB naming and rules, test a layout, and propose it to xkeyboard-config.
- [`main`](https://github.com/kokoye2007/myanmar-linux-keyboards/tree/main) contains installers, runtime sources, user guides, all language [previews and guides](dev/keyboards/README.md), [knowledge notes](.knowledge/_index.yaml), rendering tools, and the 108-key audit. The [`dev`](https://github.com/kokoye2007/myanmar-linux-keyboards/tree/dev) branch remains available for development.

Western Pwo layout credit: [Khun Htetz Naing](https://github.com/KhunHtetzNaing). Native-speaker feedback is welcome: [report a mapping issue](https://github.com/kokoye2007/myanmar-linux-keyboards/issues) with the layout code, physical key, modifier, and expected character. See [contributing](CONTRIBUTING.md), [changes](CHANGELOG.md), [planned work](TODO.md), and the [MIT license](LICENSE).
