# Myanmar Linux Keyboards

Type Karen, Pa'O, and Shan on Linux. Five keyboards, each available as a system
XKB layout or an IBus engine — install from a package, no git clone needed.

## Install

```sh
curl -fsSL https://raw.githubusercontent.com/kokoye2007/myanmar-linux-keyboards/main/installers/unofficial/bootstrap.sh | sudo sh
```

The script detects your distribution and version, asks for confirmation, then
installs the right packages. To install only one kind:

```sh
# layouts only
curl -fsSL https://raw.githubusercontent.com/kokoye2007/myanmar-linux-keyboards/main/installers/unofficial/bootstrap.sh | sudo sh -s -- --xkb

# IBus engines only
curl -fsSL https://raw.githubusercontent.com/kokoye2007/myanmar-linux-keyboards/main/installers/unofficial/bootstrap.sh | sudo sh -s -- --ibus
```

Other options after `sh -s --`: `--dry-run`, `--yes`, `--uninstall`,
`--xkb-version V`, `--ibus-version V`.

## XKB or IBus?

| | XKB layout | IBus engine |
|---|---|---|
| What it is | A system keyboard layout | An input-method engine |
| How it types | One key → one character | One key → one or more characters |
| Needs | Nothing extra | IBus running in your session |
| Choose it if | You want it in your desktop's keyboard list | You want combined output or the contextual Western Pwo engine |

Most people want **both** — the default install does that. They do not conflict.

## Keyboards

| ISO 639-3 | Language | Keyboard | Available as |
|---|---|---|---|
| `kjp` | Pwo Eastern Karen | Eastern Pwo Karen | XKB + IBus |
| `ksw` | S'gaw Karen | Sgaw Karen (Kawthoolei) | XKB + IBus |
| `pwo` | Pwo Western Karen | Western Pwo Karen | XKB + IBus + contextual |
| `blk` | Pa'o Karen | Pa'O | XKB + IBus |
| `shn` | Shan | Shan Standard | XKB + IBus |
| `ctd` | Tedim Chin (Pau Cin Hau) | Chin (Pau Cin Hau) | XKB + IBus |
| `lus` | Mizo (Lushai) | Mizo | XKB only |

<details>
<summary><b>Eastern Pwo Karen</b> (<code>kjp</code>) — layout and keys</summary>

![Eastern Pwo Karen layout](dev/keyboards/one-page/kjp.png)

Shift+Y → ရ · Shift+7 → & · Shift+P → ဏ

[Layout guide](dev/keyboards/kjp.md) · [IBus guide](dev/keyboards/ibus/kjp/README.md)

</details>

<details>
<summary><b>Sgaw Karen (Kawthoolei)</b> (<code>ksw</code>) — layout and keys</summary>

![Sgaw Karen layout](dev/keyboards/one-page/ksw.png)

Period → ၣ (tone mark Hathi)

[Layout guide](dev/keyboards/ksw.md) · [IBus guide](dev/keyboards/ibus/ksw/README.md)

</details>

<details>
<summary><b>Western Pwo Karen</b> (<code>pwo</code>) — layout and keys</summary>

![Western Pwo Karen layout](dev/keyboards/one-page/pwo.png)

Type `]` then `k` for ှု · Shift+] types ှု in one press (IBus)

[Layout guide](dev/keyboards/pwo.md) · [IBus guide](dev/keyboards/ibus/pwo/README.md)

</details>

<details>
<summary><b>Pa'O</b> (<code>blk</code>) — layout and keys</summary>

![Pa'O layout](dev/keyboards/one-page/blk.png)

Right Alt+2 → Pa'O digit two (U+116D2) · Shift+R → ၎

[Layout guide](dev/keyboards/PAO.md) · [IBus guide](dev/keyboards/ibus/blk/README.md)

</details>

<details>
<summary><b>Mizo</b> (<code>lus</code>) — layout and keys</summary>

![Mizo layout](dev/keyboards/one-page/lus.png)

US QWERTY; AltGr adds ṭ Ṭ (U+1E6D/U+1E6C), â ê î ô û and capitals, and ₹ on AltGr+4.
XKB only — no IBus engine.

[Layout guide](dev/keyboards/LUS.md)

</details>

<details>
<summary><b>Chin (Pau Cin Hau)</b> (<code>ctd</code>) — layout and keys</summary>

![Chin (Pau Cin Hau) layout](dev/keyboards/ibus/ctd/layout.png)

Pau Cin Hau script on US physical keys, Unicode U+11AC0–U+11AF8. Needs a font
that covers the range (`fonts-noto-core`).

`p` → 𑫀 · `P` → 𑫑 · `a` → 𑫕 · `A` → 𑫜

[Layout guide](dev/keyboards/CTD.md) · [IBus guide](dev/keyboards/ibus/ctd/README.md)

</details>

<details>
<summary><b>Shan Standard</b> (<code>shn</code>) — layout and keys</summary>

![Shan Standard layout](dev/keyboards/ibus/shn/layout.png)

Digit row → Shan digits U+1090–U+1099 · Shift+F → U+1082 U+103A (IBus)

[Layout guide](dev/keyboards/SHAN.md) · [IBus guide](dev/keyboards/ibus/shn/README.md)

</details>

## After installing

Installing does not switch your keyboard.

**XKB** — add the layout in your desktop's keyboard settings, or run:

```sh
setxkbmap -layout mm -variant kjp    # or ksw, pwo, blk, shn, ctd, lus
```

**IBus** — start a fresh IBus session, then pick the engine in your input-method
menu, or run:

```sh
ibus engine table:shan-standard
```

## Remove

```sh
curl -fsSL https://raw.githubusercontent.com/kokoye2007/myanmar-linux-keyboards/main/installers/unofficial/bootstrap.sh | sudo sh -s -- --uninstall
```

## Troubleshooting

- Layout installed but not in the picker: log out and back in.
- `setxkbmap` does nothing: you are on Wayland; use the desktop's settings.
- Text shows boxes: install a font that covers the script.

More in the [troubleshooting guide](docs/troubleshooting.md).

## Documentation

- [Installation guide](docs/unofficial-install.rst) — packages, manual install, verification.
- [Keyboard list](docs/KEYBOARDS.md) — ISO codes, engine names, per-keyboard notes.
- [User guide](docs/user-guide.md) — select a layout and check its output.
- [CI/CD and release guide](docs/CICD-RELEASE-GUIDE.md) — how packages are built and released.
- [Developer guide](docs/developer-guide.md) — build from source, run the tests and audit.
- [Reference material](docs/ref/README.md) — design notes, audits, release plans.
- Upstream guide (branch `upstream-request`) — proposing layouts to xkeyboard-config.

Building from source is only needed for development; see the
[developer guide](docs/developer-guide.md).

## Credits

Western Pwo layout credit: [Khun Htetz Naing](https://github.com/KhunHtetzNaing).
Shan mappings follow Ours-Uni-Team's OU-Shan layout. Native-speaker feedback is
welcome: [report a mapping issue](https://github.com/kokoye2007/myanmar-linux-keyboards/issues)
with the keyboard code, physical key, modifier, and expected character.

See [contributing](CONTRIBUTING.md), [changes](CHANGELOG.md),
[planned work](TODO.md), and the [MIT license](LICENSE).
