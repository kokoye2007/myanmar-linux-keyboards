# Troubleshooting standalone XKB layouts

## Installed, but not in the picker

The standalone installer copies symbols but does not register layout names in `evdev.xml`. An absent picker entry does not prove the install failed. From your desktop terminal, check the session type and the file for your chosen code (here `ksw`):

```sh
printf 'Session: %s\n' "${XDG_SESSION_TYPE:-unknown}"
ls -l /usr/share/X11/xkb/symbols/ksw
```

If the file is missing, check whether you selected that code or installed under `DESTDIR`. Staged files are not active. If the file exists, confirm that the desktop uses this XKB data path. See the [standalone XKB prerequisites](installation.md#standalone-xkb-prerequisites).

## Layout does not switch

- **GNOME:** Run `gsettings get org.gnome.desktop.input-sources sources` as the logged-in user, not with `sudo`. If `('xkb', 'ksw')` is missing, use the [GNOME setup command](installation.md#select-a-layout). If the source list is empty, add a working standard layout in Settings before retrying. If the entry exists, select it via the input indicator first; if that works, check your switching shortcut rather than reinstalling.
- **X11:** Run `setxkbmap -layout ksw` in the graphical session as your user. Use the standalone code, not `mm` with a variant. If the command is missing, see the distribution package table in the installation guide. If it cannot open a display, check that this is a local desktop terminal, not SSH or a text console.
- **Wayland:** The compositor owns the native keymap. A `DISPLAY` value or a successful `setxkbmap` invocation can refer to Xwayland, not native applications. Select the source in GNOME or configure the layout code in your compositor and test in a native text editor.

## GUI or desktop setup fails

If Zenity is missing or cannot open a window under `sudo`, use the terminal installer with `--no-interactive` and a layout code. Do not relax display access controls. If `gsettings` reports a schema or session-bus error, verify the files separately: desktop setup follows the copy step and may fail even when the files are installed. Retry GNOME setup from the intended user's GNOME terminal, not a root login.

## Text shows boxes

Type in a second application. If the same characters appear as boxes, check for a Unicode font covering the language, such as Noto Sans Myanmar. With fontconfig installed, `fc-list :lang=my family` lists fonts advertising Burmese coverage; this is a starting point, not proof every Karen or Pa'O character is covered. A font changes rendering, not which characters a key produces.

If you report a problem, include the distribution and release, desktop, session type, layout code, exact command and error, and whether the symbol file exists. Note whether it fails in all applications or just one.
