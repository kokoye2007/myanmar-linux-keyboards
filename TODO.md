# TODO

## Documentation

- [x] Document the shared `./run` and `./run -g` menus, activation after install, and the Eastern Pwo typing check for XKB versus direct IBus.
- [ ] Verify picker discovery and typing in a live IBus session for the three direct tables and the Western Pwo contextual engine.
- [x] Compare the old and new README and update the guides against the shipped installers and symbol files.

## Installer

- [x] Add a layout selector for the terminal (interactive menu or layout codes).
- [x] Add optional GNOME input-source addition (`--desktop`).
- [x] Add optional GNOME switch-input-source shortcut (`--shortcut KEYS`).
- [ ] Add keycode inspection support.
- [x] Add a Zenity-based installer interface.
- [ ] Add a "Show keyboard layout" preview menu (tecla); Zenity GUI and CLI
      should both offer it after install.
- [ ] Register standalone layouts in `evdev.xml` and `evdev.lst` while
      preserving existing comments and creating backups.
- [ ] Confirm behavior on Wayland-only sessions.

## Layouts

- [x] Correct standalone Eastern Pwo Shift+P to `ဏ` (U+100F).

- [ ] Decide whether Shift+Space should stay blank in Pa'O.
- [ ] Decide whether Pa'O minus should stay `U+2212` or use ASCII `-`.
- [ ] Decide whether to restore any of the old `mm` third/fourth levels.
- [ ] Review Sgaw Shift positions that now produce no text.
- [ ] Add Western Pwo credit to user-facing documentation as well as the source.
