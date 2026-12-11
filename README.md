# Myanmar Linux Keyboards

Type Eastern Pwo Karen, Sgaw Karen, Western Pwo Karen, Pa'O, and Shan Standard on Linux with standalone XKB layouts, or choose IBus direct tables for the same five languages. The XKB layouts work without IBus, KeyMagic, or a custom Compose file and leave the system's Burmese (`mm`) keyboard intact.

## Choose your keyboard

The examples and previews below are for standalone XKB on physical US key positions. Pa'O also has an AltGr layer for its digits. Shan Standard types Shan digits U+1090–U+1099 on the digit row.

| ISO 639-3 | Language | Keyboard name | Code | Try this key | Preview |
|---|---|---|---|---|---|
| [`kjp`](https://iso639-3.sil.org/code/kjp) | Pwo Eastern Karen | Eastern Pwo Karen | `kjp` | Shift+Y → `ရ`; Shift+7 → `&`; Shift+P → `ဏ` | [View](https://github.com/kokoye2007/myanmar-linux-keyboards/blob/dev/dev/keyboards/one-page/kjp.png) |
| [`ksw`](https://iso639-3.sil.org/code/ksw) | S'gaw Karen | Sgaw Karen (Kawthoolei) | `ksw` | Period → `ၣ` (tone mark Hathi) | [View](https://github.com/kokoye2007/myanmar-linux-keyboards/blob/dev/dev/keyboards/one-page/ksw.png) |
| [`pwo`](https://iso639-3.sil.org/code/pwo) | Pwo Western Karen | Western Pwo Karen | `pwo` | Type `]` then `k` for `ှု` | [View](https://github.com/kokoye2007/myanmar-linux-keyboards/blob/dev/dev/keyboards/one-page/pwo.png) |
| [`blk`](https://iso639-3.sil.org/code/blk) | Pa'o Karen | Pa'O | `blk` | Right Alt+2 → Pa'O digit two (`U+116D2`) | [View](https://github.com/kokoye2007/myanmar-linux-keyboards/blob/dev/dev/keyboards/one-page/blk.png) |
| [`shn`](https://iso639-3.sil.org/code/shn) | Shan | Shan Standard | `shn` | Digit row → Shan digits `U+1090`–`U+1099` | [View](dev/keyboards/ibus/shn/layout.png) |

The same five languages ship as **IBus engines** as well; see
[docs/KEYBOARDS.md](docs/KEYBOARDS.md) for the engine names.

## Install from binary packages

No git clone, no build step. Each release ships native binary packages —
`.deb`, `.rpm`, and an Arch source tarball — for two independent streams:
**XKB** (system layouts) and **IBus** (input-method engines).

Prefer the binary packages; the `--source` flag (and `./run`) is only a fallback
for unsupported distributions or for developing the layouts.

```sh
# both streams
curl -fsSL https://raw.githubusercontent.com/kokoye2007/myanmar-linux-keyboards/main/installers/unofficial/bootstrap.sh | sudo sh

# one stream only
curl -fsSL .../bootstrap.sh | sudo sh -s -- --xkb
curl -fsSL .../bootstrap.sh | sudo sh -s -- --ibus
```

The script prints your distribution and version, asks for confirmation, then
installs the right package for each stream. Options after `sh -s --`:
`--xkb`, `--ibus`, `--both` (default), `--source`, `--dry-run`, `--yes`,
`--uninstall`, `--xkb-version V`, `--ibus-version V`.

### Pick your file

| Your system | XKB package | IBus package |
|---|---|---|
| Debian / Ubuntu | `myanmar-xkb-unofficial_<v>_all.deb` | `myanmar-ibus-unofficial_<v>_all.deb` |
| Fedora / RHEL | `myanmar-xkb-unofficial-<v>-1.noarch.rpm` | `myanmar-ibus-unofficial-<v>-1.noarch.rpm` |
| Arch Linux | `myanmar-xkb-arch-<v>.tar.gz` | `myanmar-ibus-arch-<v>.tar.gz` |

Download from the [releases](https://github.com/kokoye2007/myanmar-linux-keyboards/releases)
page. XKB releases are tagged `xkb-v<version>`, IBus releases `ibus-v<version>`.

### XKB — layouts for the system keyboard

Patches `symbols/mm` and `rules/*.xml` so `setxkbmap -layout mm -variant kjp`
works. Release tag: `xkb-v<version>`.

| Distribution | Package | Install manually |
|---|---|---|
| Debian / Ubuntu | `myanmar-xkb-unofficial_<v>_all.deb` | `sudo apt install ./myanmar-xkb-unofficial_1.0.0_all.deb` |
| Fedora / RHEL | `myanmar-xkb-unofficial-<v>-1.noarch.rpm` | `sudo dnf install ./myanmar-xkb-unofficial-1.0.0-1.noarch.rpm` |
| Arch Linux | `myanmar-xkb-arch-<v>.tar.gz` | extract, `makepkg -si` |
| Any (source) | — | `sudo sh bootstrap.sh --xkb --source` |

### IBus — input-method engines

Installs the compiled tables, icons, and the Western Pwo contextual engine.
Release tag: `ibus-v<version>`.

| Distribution | Package | Install manually |
|---|---|---|
| Debian / Ubuntu | `myanmar-ibus-unofficial_<v>_all.deb` | `sudo apt install ./myanmar-ibus-unofficial_1.0.0_all.deb` |
| Fedora / RHEL | `myanmar-ibus-unofficial-<v>-1.noarch.rpm` | `sudo dnf install ./myanmar-ibus-unofficial-1.0.0-1.noarch.rpm` |
| Arch Linux | `myanmar-ibus-arch-<v>.tar.gz` | extract, `makepkg -si` (compiles tables locally) |
| Any (source) | — | `sudo sh bootstrap.sh --ibus --source` |

Each release carries a `SHA256SUMS.<stream>` file:

```sh
sha256sum -c SHA256SUMS.xkb
sha256sum -c SHA256SUMS.ibus
```

> **Unofficial.** The XKB packages modify files owned by `xkb-data` /
> `xkeyboard-config`; a distribution upgrade replaces them (Arch re-applies via a
> pacman hook). The IBus packages only add files. The permanent fix is the
> upstream request (see the `upstream-request` branch).

Full guides: [install](docs/unofficial-install.rst) ·
[keyboard list](docs/KEYBOARDS.md) ·
[CI/CD and release](docs/CICD-RELEASE-GUIDE.md).

## Build from source

Only needed for development or an unsupported distribution. End users should use
the binary packages above.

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
- Upstream guide (branch `upstream-request`): XKB naming and rules, testing, and how to propose a layout to xkeyboard-config.
- [`main`](https://github.com/kokoye2007/myanmar-linux-keyboards/tree/main) contains installers, runtime sources, user guides, all language [previews and guides](dev/keyboards/README.md), [knowledge notes](.knowledge/_index.yaml), rendering tools, and the 108-key audit. The [`dev`](https://github.com/kokoye2007/myanmar-linux-keyboards/tree/dev) branch remains available for development.

Western Pwo layout credit: [Khun Htetz Naing](https://github.com/KhunHtetzNaing). Native-speaker feedback is welcome: [report a mapping issue](https://github.com/kokoye2007/myanmar-linux-keyboards/issues) with the layout code, physical key, modifier, and expected character. See [contributing](CONTRIBUTING.md), [changes](CHANGELOG.md), [planned work](TODO.md), and the [MIT license](LICENSE).
