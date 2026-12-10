# TODO

## IBus

- [x] Verify the corrected Eastern Pwo Shift keys in GTK, capture the result, and update the layout sheet.

- [x] Compare Eastern Pwo fixed mappings with KeyMagic and generate the layout and typing guide.
- [x] Pin the expected Shift+Y, Shift+7, and Shift+P outputs in the private IBus regression test.
- [ ] Test the Eastern Pwo table in a live desktop session.
- [x] Read back the installed IBus database and check the rebuilt KeyMagic binary against the four verified Shift bindings.
- [ ] Compare Eastern Pwo contextual rule revisions before adding reordering support.

- [x] Compare Western Pwo fixed mappings against KeyMagic and verify compiled
  rows and actual IBus commits.
- [x] Add a Western Pwo contextual engine for the ten mark-ordering pairs.
- [x] Add Western Pwo layout and typing guides with a verified GTK example.
- [x] Compare Sgaw fixed mappings against KeyMagic and verify IBus commits.
- [x] Add a Sgaw layout guide and combined-output table.
- [x] Verify Sgaw typing, punctuation, and editing in an isolated GTK session on the local system.
- [x] Install the tested Sgaw table locally and add it to GNOME Input Sources.
- [x] Recheck the installed database, GNOME registration, and isolated engine output.
- [ ] Validate Western Pwo contextual editing and font rendering in desktop
  applications before release.
- [ ] Audit the Pa'O IBus table separately.
- [ ] Decide whether Sgaw merits a contextual engine after desktop validation.
- [ ] Add dedicated Western Pwo and Sgaw IBus installers after the tables are
  accepted.
