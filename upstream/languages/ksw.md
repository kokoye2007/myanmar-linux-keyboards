# S'gaw Karen (`ksw`)

| Field | Value |
|---|---|
| Layout code | `ksw` (new variant of `mm`) |
| ISO 639-3 | [`ksw`](https://iso639-3.sil.org/code/ksw) |
| Script | Myanmar (Karen) |
| Region | Myanmar (MM) |
| Status | new variant |
| Symbol block | `symbols/mm` → `xkb_symbols "ksw"` |
| Registry entry | `rules/base.xml` → `<variant><name>ksw</name>` |

## ISO 639-3

- Code: [`ksw`](https://iso639-3.sil.org/code/ksw)
- Official name: S'gaw Karen
- Inverted name: Karen, S'gaw
- `iso639.csv` row: `S'gaw Karen,,ksw,`

## Screenshots

- Layout (all layers): ![Sgaw Karen layout](../../dev/keyboards/ibus/ksw/layout.png)
- Preview and guide: `dev/keyboards/ksw.md`.

## Adopted keyboard sources

- `Sgaw-Kawthoolei_ksw.kms` in this repository:
  `scripts/karen/sgaw/keymagic/Sgaw-Kawthoolei_ksw.kms`
- One-page preview: `dev/keyboards/one-page/ksw.png`
- Difference from KeyMagic: XKB maps single keys only; dot/asat shortcuts and
  ordering rules are omitted.

## Key mapping summary

| Physical key | Output | Notes |
|---|---|---|
| `1`–`9`, `0` | Myanmar digits U+1041–U+1049, U+1040 | |
| Shift+7 | `ရ` (U+101B) | |
| Shift+8 | `ဂ` (U+1002) | |
| A | `ဒ` (U+1012) | Shift+A is `VoidSymbol` |
| Period | `ၣ` (U+1063) | |
| Space | space | |

## Testing

- [x] `ninja -C build`
- [x] `xmllint --noout --dtdvalid rules/xkb.dtd rules/base.xml`
- [x] `meson test -C build` (`verify-group-names` passes)
- [x] `xkbcomp` compiles `mm(ksw)` with zero errors
- [ ] `xkbcli compile-keymap --layout mm --variant ksw` (xkbcli not installed locally)
- [ ] Typed into GTK and Qt; verified code points
- [ ] Screenshot committed and linked above

## Request checklist

- [ ] Issue opened and scope agreed
- [x] Diff limited to `symbols/mm`, `rules/base.xml`, `docs/iso639.csv`,
      and one `changes/layouts/*.feature.md`
- [x] Group name `S'gaw Karen` matches registry description (apostrophe included)
- [ ] `iso639.csv` French column filled or left blank consistently
- [ ] Signed-off-by present on the commit
- [ ] `xkbcli` result and distro/session noted in the MR

## Notes for reviewers

The group name must include the apostrophe (`S'gaw Karen`) to match the
`verify-group-names` test. Several Shift positions are intentionally
`VoidSymbol`; the guide documents them.
