# Language submission template

Copy this file to `upstream/languages/<code>.md` and fill it in for each layout
before opening an upstream request. Replace `{{CODE}}` and every bracketed field.
Delete rows that do not apply; do not leave placeholders in a submitted issue.

---

## {{NAME}} (`{{CODE}}`)

| Field | Value |
|---|---|
| Layout code | `{{CODE}}` (variant of `mm`) |
| ISO 639-3 | [`{{CODE}}`](https://iso639-3.sil.org/code/{{CODE}}) |
| Script | {{SCRIPT, e.g. Myanmar / Shan}} |
| Region | {{COUNTRY}} |
| Status | {{new variant / update to existing variant}} |
| Symbol block | `symbols/mm` → `xkb_symbols "{{CODE}}"` |
| Registry entry | `rules/base.xml` → `<variant><name>{{CODE}}</name>` |

### ISO 639-3

- Code: [`{{CODE}}`](https://iso639-3.sil.org/code/{{CODE}})
- Official name: {{OFFICIAL_NAME}}
- Inverted name: {{INVERTED_NAME}}
- `iso639.csv` row: `{{INVERTED_NAME}},{{FRENCH_NAME}},{{CODE}},`

### Screenshots

- Layout (all layers):
  ![{{NAME}} layout](../{{PATH_TO_LAYOUT_PNG}})
- Typing check (real text field):
  ![{{NAME}} typing](../{{PATH_TO_TYPING_PNG}})
- How the screenshots were produced: {{script or steps, e.g.
  `dev/tools/render-shan-typing.py`}}

### Adopted keyboard sources

Link the community or vendor layouts this port follows, with a date or commit
so reviewers can check it later.

- {{Source name}}: {{URL}} ({{version/commit}})
- Reference images or keyboard chart: {{URL}}
- Notes on differences from the source: {{what you changed and why}}

### Key mapping summary

| Physical key | Output | Notes |
|---|---|---|
| `1`–`9`, `0` | {{e.g. U+1091–U+1099, U+1090}} | {{digit row}} |
| Shift+digit | {{ASCII}} | |
| Space / Shift+Space | {{space / nothing}} | |
| {{key}} | {{code point}} | {{special case}} |

### Testing

- [ ] `ninja -C build`
- [ ] `xmllint --noout --dtdvalid rules/xkb.dtd rules/base.xml`
- [ ] `meson test -C build` (`verify-group-names` passes)
- [ ] `xkbcomp` compiles `mm({{CODE}})` with zero errors
- [ ] `xkbcli compile-keymap --layout mm --variant {{CODE}}`
- [ ] Typed into GTK and Qt; verified code points, not just glyphs
- [ ] Screenshot committed and linked above

### Request checklist

- [ ] Issue opened and scope agreed
- [ ] Diff limited to `symbols/mm`, `rules/base.xml`, `docs/iso639.csv`,
      and one `changes/layouts/*.feature.md`
- [ ] Group name in `symbols/mm` matches `<description>` in `rules/base.xml`
- [ ] `iso639.csv` French column filled or left blank consistently with the file
- [ ] Signed-off-by present on the commit
- [ ] `xkbcli` result and distro/session noted in the MR

### Notes for reviewers

{{Anything maintainers should know: compatibility impact, deferred rules,
alternative variant naming, native-speaker review status.}}
