# Install keyboard layouts

Choose `kjp` (Eastern Pwo Karen), `ksw` (Sgaw Karen, Kawthoolei), `pwo` (Western Pwo Karen), or `blk` (Pa'O). These are layout names, not variants of `mm`. The separate legacy `mm` and IBus installers are not prerequisites.

## Check prerequisites

The CLI needs Bash, GNU coreutils and the system XKB data. On a Linux desktop the first two are usually already installed. Choose the XKB data command for your distribution; the last two columns are optional packages, installed with the same package manager.

| Distribution | XKB data | GUI only | X11 testing (`setxkbmap`) |
| --- | --- | --- | --- |
| Debian / Ubuntu | `sudo apt install xkb-data` | `zenity` | `x11-xkb-utils` |
| Fedora | `sudo dnf install xkeyboard-config` | `zenity` | Use the provider lookup below |
| RHEL / Rocky Linux | `sudo dnf install xkeyboard-config` | `zenity` | Use the provider lookup below |
| Arch Linux | `sudo pacman -S --needed xkeyboard-config` | `zenity` | `xorg-setxkbmap` |

Package splits and enabled repositories vary by release. On RPM systems use `dnf provides '*/setxkbmap'` to find the provider if needed. GNOME setup additionally needs `gsettings`, the GNOME desktop schemas and access to your logged-in session.

The installer always writes to `/usr/share/X11/xkb/symbols`. Before installing, check that `ls /usr/share/X11/xkb/symbols/us` finds the distribution's US layout there. If not, locate the active symbols directory using the distribution's package file list. The installer does not discover an alternate XKB root; creating an unused directory will not enable the layouts.

## Install

From the repository root, choose **one** command:

```sh
sudo ./installers/xkb/install-standalone-xkb.sh                          # terminal menu
sudo ./installers/xkb/install-standalone-xkb.sh --no-interactive ksw blk # files only
sudo ./installers/xkb/install-standalone-xkb.sh --no-interactive --all   # all four
sudo ./installers/xkb/install-standalone-xkb-gui.sh                      # Zenity checklist
```

Run the GUI from a terminal in your graphical session. Check the layouts you want, then choose **Set up now**, **Test now** (X11 only), or **Skip**. Skip leaves the files installed without changing your desktop. Both installers replace any same-named symbol files; back up local customizations first. Neither edits `symbols/mm` or `rules/evdev.xml`.

## Select a layout

**GNOME (X11 or Wayland):** Keep a working input source in Settings > Keyboard > Input Sources (Region & Language on older releases). Choose **Set up now** during installation, or run this from your own GNOME terminal:

```sh
sudo ./installers/xkb/install-standalone-xkb.sh --desktop ksw
gsettings get org.gnome.desktop.input-sources sources
```

Look for `('xkb', 'ksw')` alongside your existing sources. Switch with the input indicator or your configured shortcut and type in a text editor. Omit `--shortcut` to keep your bindings. To change them, add `--shortcut super` (Super+Space forward, Shift+Super+Space backward), `--shortcut alt` (Alt+Shift), or `--shortcut ctrl` (Ctrl+Alt). The latter two replace existing XKB group-toggle options.

**X11 temporary test:** As your desktop user, note your current layout with `setxkbmap -query`, then run `setxkbmap -layout ksw`. Switch back using your desktop input selector. **Wayland:** Use your compositor's input settings, not `setxkbmap`. Outside GNOME, specify the code directly if the compositor supports it. A picker that lists only registered layouts may not offer these names.

## Remove

Switch to a working layout first. Remove the unwanted source in GNOME Settings or your compositor configuration, then remove its system file:

```sh
sudo ./installers/xkb/install-standalone-xkb.sh --uninstall ksw
```

With no codes, `--uninstall` removes all four named files. It does not undo desktop settings or restore overwritten files or shortcuts.

## Stage without installing

Use a fresh writable directory, without `sudo`, to inspect the files for packaging. A nonempty `DESTDIR` prefixes the fixed path and skips desktop setup and testing:

```sh
stage=$(mktemp -d) || exit 1
DESTDIR="$stage" ./installers/xkb/install-standalone-xkb.sh --no-interactive --all
ls "$stage/usr/share/X11/xkb/symbols"
DESTDIR="$stage" ./installers/xkb/install-standalone-xkb.sh --uninstall
```

Expect `blk`, `kjp`, `ksw` and `pwo` before removal. See [Troubleshooting](troubleshooting.md) if installed files are not usable in your session.

## Western Pwo IBus

From the repository root, install **both** IBus modes with the following command, or replace `--all` with `--table` (immediate commits) or `--context` (KeyMagic-style mark ordering). The table needs `ibus-table` and its `ibus-table-createdb` compiler. The contextual engine needs IBus and `/usr/bin/python3` with PyGObject and IBus 1.0 introspection.

```sh
sudo ./installers/ibus/install-western-pwo-ibus.sh --all
```

The installer writes system files only. It does not restart IBus, change your selected input method, or install an XKB layout. Save your work and start a new desktop session if your running IBus daemon has not discovered the new engines. Then, as your **desktop user**, select one:

```sh
ibus engine table:western-pwo-karen    # direct table
ibus engine western-pwo-context        # reorder pending marks
```

Switch away before removal. `sudo ./installers/ibus/install-western-pwo-ibus.sh --uninstall --context` removes only the contextual engine; omit `--context` to remove both. These commands replace or remove the named system files; back up any customized copy first. For packaging, prefix the install or uninstall command with `DESTDIR="$stage"` and omit `sudo`. See the [typing guide](../dev/keyboards/ibus/pwo/README.md) for test keystrokes.
