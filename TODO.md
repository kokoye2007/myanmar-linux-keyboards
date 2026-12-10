# TODO

- [x] Support numbered and named selections at both terminal installer prompts.

## Documentation

- [x] Document the shared `./run` and `./run -g` menus, activation after install, and the Eastern Pwo typing check for standalone XKB and direct IBus.
- [ ] Verify picker discovery and typing in a live IBus session for the three direct tables and the Western Pwo contextual engine.
- [ ] Verify Pa'O direct table picker discovery and typing in a live IBus session.
- [x] Test Pa'O direct IBus staging from both CLI and Zenity launcher paths.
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
- [x] Remove legacy `mm` XKB installer and layout sources from the release; use standalone XKB from retained XKB entry points.

## Layouts

- [x] Verify the rebuilt Eastern Pwo KeyMagic binary and compiled IBus table against the standalone XKB Shift bindings.
- [ ] Confirm the updated Eastern Pwo IBus table is selected and types `ရ & ဏ` in the logged-in desktop session.

- [x] Align Eastern Pwo Shift+Y (`ရ`), Shift+7 (`&`), and Shift+P (`ဏ`) across standalone XKB, the KeyMagic source, and direct IBus.

- [ ] Decide whether Shift+Space should stay blank in Pa'O.
- [ ] Decide whether Pa'O minus should stay `U+2212` or use ASCII `-`.
- [ ] Decide whether to restore any of the old `mm` third/fourth levels.
- [ ] Review Sgaw Shift positions that now produce no text.
- [ ] Add Western Pwo credit to user-facing documentation as well as the source.
