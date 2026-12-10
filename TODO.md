# TODO

## Release consolidation

- [x] Consolidate `dev-ibus-kjp`, `dev-ibus-ksw`, `dev-ibus-pwo`, and `dev-ibus-blk` into the combined `dev` integration worktree.
- [ ] Verify all four XKB layouts and all four direct IBus tables together.
- [ ] Open or update one runtime-only PR for `main`, excluding `.knowledge/` and generated `dev/` assets.

## IBus

- [x] Verify the corrected Eastern Pwo Shift keys in GTK, capture the result, and update the layout sheet.
- [x] Compare Eastern Pwo fixed mappings with KeyMagic and generate the layout and typing guide.
- [x] Pin expected Shift+Y, Shift+7, and Shift+P outputs in the private IBus regression test.
- [ ] Test the Eastern Pwo table in a live desktop session.
- [x] Read back the installed database and check the rebuilt KeyMagic binary against the four verified Shift bindings.
- [ ] Compare Eastern Pwo contextual rule revisions before adding reordering support.
- [x] Install and remove the Western Pwo IBus table and contextual component independently; verify in staging and a private IBus session.
- [x] File Western Pwo research under `.knowledge/` and document test and rendering commands in the developer guide.
- [x] Publish a local Western Pwo IBus keyboard sheet and explain the seven combined outputs with a verified typing screenshot.
- [x] Diff Western Pwo fixed bindings against KeyMagic, review the plan independently, and verify compiled rows and engine commits.
- [x] Adopt the ten Western Pwo ordering pairs in a separate contextual engine and verify the seven combined-key outputs against KeyMagic.
- [ ] Validate Western Pwo contextual editing, focus changes, and font rendering in desktop applications before release.
- [ ] Audit the remaining language tables separately; do not assume Western Pwo rules apply to them.
- [x] Verify Eastern Pwo fixed outputs and refreshed Shift bindings in GTK.
- [x] Verify Sgaw fixed mappings, punctuation, and local table discovery.
- [x] Verify Western Pwo fixed table and optional contextual engine.
- [x] Verify Pa'O direct table against PaOStandard fixed outputs.
- [ ] Test Eastern Pwo selection in a logged-in desktop session.
- [ ] Validate Pa'O direct-table typing and determine whether Alt+digit or contextual support is needed before general release.
- [x] Add Sgaw layout and combined-output table; verify typing, punctuation, editing, local install, GNOME registration, and isolated engine output.
- [ ] Decide whether Sgaw merits a contextual engine after desktop validation.
- [ ] Add dedicated Western Pwo and Sgaw IBus installers after the tables are accepted.

## Documentation

- [x] Remove superseded keyboard exports and verify current one-page guides still rebuild.
- [x] Compare the old and new README and update guides against shipped installers and symbol files.

## Installer

- [x] Add a layout selector for the terminal (interactive menu or layout codes).
- [x] Add optional GNOME input-source addition (`--desktop`).
- [x] Add optional GNOME switch-input-source shortcut (`--shortcut KEYS`).
- [ ] Add keycode inspection support.
- [x] Add a Zenity-based installer interface.
- [ ] Add a "Show keyboard layout" preview menu (tecla); Zenity GUI and CLI should both offer it after install.
- [ ] Register standalone layouts in `evdev.xml` and `evdev.lst` while preserving existing comments and creating backups.
- [ ] Confirm behavior on Wayland-only sessions.
- [x] Shared CLI/Zenity flow: select XKB or IBus, then keyboard code(s).
- [ ] Plan Debian/Ubuntu packaging, PPA delivery, and upstream XKB patches.

## Layouts

- [x] Correct standalone Eastern Pwo Shift+P to `ဏ` (U+100F) and refresh the keyboard previews.
- [x] Verify each one-page PNG and JPG shows the same layout revision.
- [x] Check Pa'O Shift+AltGr on the digit row and explain why the sheet shows three panels.
- [x] Eastern Pwo Shift+Y → `ရ`, Shift+7 → `&`, Shift+P → `ဏ`.
- [ ] Decide whether Shift+Space should stay blank in Pa'O.
- [ ] Decide whether Pa'O minus should stay `U+2212` or use ASCII `-`.
- [ ] Decide whether to restore any of the old `mm` third/fourth levels.
- [ ] Review Sgaw Shift positions that now produce no text.
- [ ] Add Western Pwo credit to user-facing documentation as well as the source.
