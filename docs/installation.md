# Install and activate a keyboard

## Interactive installer

In the terminal, both prompts accept the displayed number, code, or name. For example, `2` then `1 4` selects Eastern Pwo and Pa'O IBus, just like `ibus` then `kjp blk`. Numbers refer to the current menu; `5` selects Western Pwo contextual input and `6` selects Shan Standard under IBus only.

From the repository root, run `./run` in a terminal or `./run -g` (`--gui`) for Zenity. Start as your desktop user, not with `sudo`. Both interfaces show the same codes, names, and typing examples. First choose one input method, then select one or more keyboards. For example, enter `ibus` at the first prompt and `pwo pwo-context` at the second to install both Western Pwo engines. In Zenity, check the two rows instead. Cancel at either menu to leave the system unchanged.

| Input method | Available keyboards | What to expect |
| --- | --- | --- |
| `xkb` | Eastern Pwo (`kjp`), Sgaw (`ksw`), Western Pwo (`pwo`), Pa'O (`blk`) | Direct symbols, no IBus. |
| `ibus`, direct table | `kjp`, `ksw`, `pwo`, Pa'O (`blk`), Shan Standard (`shn`), Chin (`ctd`) | Fixed output per key, sometimes several characters; no contextual reordering or AltGr layer. Pa'O Right Alt+digits are available in XKB. Requires IBus and `ibus-table-createdb` from `ibus-table`. |
| `ibus`, contextual | `pwo-context` only | Same Western Pwo key outputs, but certain trailing marks reorder before commit. Requires IBus, `/usr/bin/python3`, PyGObject and IBus introspection (`python3-gi` and `gir1.2-ibus-1.0` on Debian/Ubuntu). |

The launcher prepares the selected files before requesting authorization to install them. It does not add input sources, switch layouts, or restart IBus. To stage instead, use a fresh writable directory: `DESTDIR="$(mktemp -d)" ./run`. Staging does not activate a keyboard.

**Activate XKB:** On X11, for example, run `setxkbmap -layout kjp` as your desktop user. On native Wayland use your compositor settings. See the GNOME instructions below if the picker does not list an unregistered layout.

**Activate IBus:** Start a new IBus-enabled desktop session, then add the installed engine in your input-method picker and switch to it. The direct tables are named `EasternPwoKaren`, `SgawKaren`, `WestPwoKaren`, `Pa'O`, `Shan Standard`, and `Chin (Pau Cin Hau)`. For the contextual engine select **Western Pwo Karen (contextual)** or run `ibus engine western-pwo-context` in that session. Test in an IBus-aware text field.

**Eastern Pwo check:** In standalone XKB `kjp` and the direct IBus table, Shift+Y types `ရ` (U+101B), Shift+7 types `&` (U+0026), and Shift+P types `ဏ` (U+100F).

For a Western Pwo context check, type `k`, `d`, then Space: the contextual engine commits U+102D U+102F before the space, while the direct table keeps U+102F U+102D. Only pending marks are reordered, never pasted or already committed text. See the [contextual engine notes](../scripts/karen/western-pwo/ibus-context/README.md) for editing and focus behavior.

## Shan Standard XKB

The repository ships a standalone Shan layout, `shn`, ported from the system xkb-config `mm(shn)` variant. It needs no IBus and leaves `symbols/mm` untouched. The digit row types Shan digits U+1090 through U+1099, unlike `mm(shn)`, which keeps ASCII digits.

```sh
sudo ./installers/xkb/install-standalone-xkb.sh shn            # Shan only
sudo ./installers/xkb/install-standalone-xkb.sh --no-interactive shn
setxkbmap -layout shn                                          # X11 test
```

In `./run`, choose `1` (XKB), then `5`, `shn`, or `Shan Standard`. Activate it in your desktop input settings or with `setxkbmap`. Remove it with `sudo ./installers/xkb/install-standalone-xkb.sh --uninstall shn`.

## Shan Standard IBus

Run `./run` and choose `2` (IBus), then `6`, `shn`, or `Shan Standard`. The same keyboard is available in `./run -g`. To install Shan directly from the repository root, run `bash installers/install-specific.sh shan` (`shn` is also accepted). The compiled database is installed at `/usr/share/ibus-table/tables/shan-standard.db`. Prefix the command with `DESTDIR="$stage"` to stage it without changing system files.

In a fresh IBus-enabled session, select **Shan Standard** or run:

```sh
ibus engine table:shan-standard
```

The [table](../scripts/shn/ibus-table/shan-standard.txt) follows Ours-Uni-Team's [OU-Shan fixed bindings](https://github.com/kokoye2007/keymagic-keyboards/blob/1b00a0fb251c916c1f60c11c00a8db19eb8a488d/Ours/OU-Shan.kms) on US key positions. Type `u`, then `a` for U+1075 U+1031. Space and backtick pass through. Vowels commit immediately without temporary U+200B markers. Contextual reordering, backtick shortcuts and smart Backspace are not implemented.

Three mappings differ from the upstream `mm(shn)` variant, deliberately:

| US key | Ours | Upstream `mm(shn)` | Why |
| --- | --- | --- | --- |
| `0`–`9` | Shan digits U+1090–U+1099 | ASCII `0`–`9` | Shan has its own digits; OU-Shan only exposes them behind a grave prefix. |
| Shift+H | U+1036 ံ (SIGN ANUSVARA) | U+1037 ့ (SIGN DOT BELOW) | Shan uses anusvara here; the upstream port kept the Burmese dot-below. |
| Shift+K | U+A9E6 ꧦ (SHAN REDUPLICATION) | U+1012 ဒ (LETTER DA) | Shan-specific mark; `U+1012` is a Burmese consonant and was wrong upstream. |

Shift+F (U+1082 U+103A) remains IBus-only: one XKB keysym cannot emit two code
points.

See the [Shan typing guide](../dev/keyboards/ibus/shn/README.md) and [layout preview](../dev/keyboards/ibus/shn/layout.png) for both layers. The [knowledge notes](../.knowledge/shn/ibus/RESEARCH.md) record source hashes, comparisons, and verification commands.

## Standalone XKB prerequisites

The CLI needs Bash, GNU coreutils and the system XKB data. On a Linux desktop the first two are usually already installed. Choose the XKB data command for your distribution; the last two columns are optional packages, installed with the same package manager.

| Distribution | XKB data | GUI only | X11 testing (`setxkbmap`) |
| --- | --- | --- | --- |
| Debian / Ubuntu | `sudo apt install xkb-data` | `zenity` | `x11-xkb-utils` |
| Fedora | `sudo dnf install xkeyboard-config` | `zenity` | Use the provider lookup below |
| RHEL / Rocky Linux | `sudo dnf install xkeyboard-config` | `zenity` | Use the provider lookup below |
| Arch Linux | `sudo pacman -S --needed xkeyboard-config` | `zenity` | `xorg-setxkbmap` |

Package splits and enabled repositories vary by release. On RPM systems use `dnf provides '*/setxkbmap'` to find the provider if needed. GNOME setup additionally needs `gsettings`, the GNOME desktop schemas and access to your logged-in session.

The installer always writes to `/usr/share/X11/xkb/symbols`. Before installing, check that `ls /usr/share/X11/xkb/symbols/us` finds the distribution's US layout there. If not, locate the active symbols directory using the distribution's package file list. The installer does not discover an alternate XKB root; creating an unused directory will not enable the layouts.

## Standalone XKB installer

For the XKB-only installer (including its optional post-install setup prompt), choose **one** command from the repository root:

```sh
sudo ./installers/xkb/install-standalone-xkb.sh                          # terminal menu
sudo ./installers/xkb/install-standalone-xkb.sh --no-interactive ksw blk # files only
sudo ./installers/xkb/install-standalone-xkb.sh --no-interactive --all   # all five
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

With no codes, `--uninstall` removes all five named files. It does not undo desktop settings or restore overwritten files or shortcuts.

## Stage without installing

Use a fresh writable directory, without `sudo`, to inspect the files for packaging. A nonempty `DESTDIR` prefixes the fixed path and skips desktop setup and testing:

```sh
stage=$(mktemp -d) || exit 1
DESTDIR="$stage" ./installers/xkb/install-standalone-xkb.sh --no-interactive --all
ls "$stage/usr/share/X11/xkb/symbols"
DESTDIR="$stage" ./installers/xkb/install-standalone-xkb.sh --uninstall
```

Expect `blk`, `kjp`, `ksw`, `pwo` and `shn` before removal. See [Troubleshooting](troubleshooting.md) if installed files are not usable in your session.
