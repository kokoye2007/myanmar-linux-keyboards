# TODO

## IBus

- [x] Install and remove the Western Pwo IBus table and contextual component independently; verify in staging and a private IBus session.

- [x] File Western Pwo research under `.knowledge/` and document the test and rendering commands in the developer guide.

- [x] Publish a local Western Pwo IBus keyboard sheet and explain the seven combined outputs with a verified typing screenshot.

- [x] Diff Western Pwo fixed bindings against KeyMagic, review the plan independently, and verify compiled rows and engine commits.
- [x] Adopt the ten Western Pwo ordering pairs in a separate contextual engine and verify the seven combined-key outputs against KeyMagic.
- [ ] Validate the contextual engine's editing, focus changes and font rendering in desktop applications before release.
- [ ] Audit the remaining language tables separately; do not assume Western Pwo rules apply to them.

## Documentation

- [x] Remove superseded keyboard exports and verify that the current one-page guides still rebuild.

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

- [x] Correct standalone Eastern Pwo Shift+P to `ဏ` (U+100F) and refresh the keyboard previews.
- [x] Verify that each one-page PNG and JPG shows the same layout revision.
- [x] Check Pa'O Shift+AltGr on the digit row and explain why the sheet shows three panels.

- [ ] Decide whether Shift+Space should stay blank in Pa'O.
- [ ] Decide whether Pa'O minus should stay `U+2212` or use ASCII `-`.
- [ ] Decide whether to restore any of the old `mm` third/fourth levels.
- [ ] Review Sgaw Shift positions that now produce no text.
- [ ] Add Western Pwo credit to user-facing documentation as well as the source.
