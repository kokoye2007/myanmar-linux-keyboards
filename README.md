# Myanmar Linux Keyboards

Install standalone XKB layouts for Eastern Pwo Karen (`kjp`), Sgaw Kawthoolei
(`ksw`), Western Pwo Karen (`pwo`), and Pa'O (`blk`). They do not require IBus,
KeyMagic, or a custom Compose file. Pa'O includes a Right Alt layer for digits.
The standalone installer does not replace your existing `mm` variants.

## Install

From the repository root, choose **one** of these commands:

```sh
sudo ./installers/xkb/install-standalone-xkb.sh          # Terminal menu
sudo ./installers/xkb/install-standalone-xkb.sh ksw blk  # Install by code
sudo ./installers/xkb/install-standalone-xkb-gui.sh      # Graphical checklist (requires Zenity)
```

Use `--all` to install all four layouts, or `--uninstall ksw` to remove one.
After installation, you can add the layouts to your GNOME input sources and
choose a switching shortcut, test on X11, or skip desktop changes. The installer
does not register layouts in `evdev.xml`; desktop pickers may not list them.
On X11, select an installed layout directly with `setxkbmap -layout ksw`.

See the [installation guide](docs/installation.md) for more options, including
the separate legacy `mm` variant and IBus installers.

## Branches

- **`main`**: installable layouts, installers, and user documentation.
- **[`dev`](https://github.com/kokoye2007/myanmar-linux-keyboards/tree/dev)**:
  ongoing development, [keyboard previews](https://github.com/kokoye2007/myanmar-linux-keyboards/tree/dev/dev/keyboards),
  and the [108-key audit](https://github.com/kokoye2007/myanmar-linux-keyboards/tree/dev/dev/audit).
  Promote runtime changes to `main` without merging research assets.

Track changes in [CHANGELOG.md](CHANGELOG.md) and planned work in [TODO.md](TODO.md).
See [CONTRIBUTING.md](CONTRIBUTING.md) and [LICENSE](LICENSE) for contributions and licensing.
