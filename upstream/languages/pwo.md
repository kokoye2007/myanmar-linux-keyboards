# Western Pwo Karen (`pwo`)

| Field | Value |
|---|---|
| Layout code | `pwo` (new variant of `mm`) |
| ISO 639-3 | [`pwo`](https://iso639-3.sil.org/code/pwo) |
| Script | Myanmar (Karen) |
| Region | Myanmar (MM) |
| Status | new variant |
| Symbol block | `symbols/mm` → `xkb_symbols "pwo"` |
| Registry entry | `rules/base.xml` → `<variant><name>pwo</name>` |

## ISO 639-3

- Code: [`pwo`](https://iso639-3.sil.org/code/pwo)
- Official name: Pwo Western Karen
- Inverted name: Karen, Pwo Western
- `iso639.csv` row: `Pwo Western Karen,,pwo,`

## Screenshots

- Layout (all layers): ![Western Pwo Karen layout](../../dev/keyboards/ibus/pwo/layout.png)
- Typing check (real text field): ![Western Pwo Karen typing](../../dev/keyboards/ibus/pwo/typing.png)
- Preview and guide: `dev/keyboards/pwo.md`.

## Adopted keyboard sources

- `Western-Pwo_pwo.kms` in this repository:
  `scripts/karen/western-pwo/keymagic/Western-Pwo_pwo.kms`
- Layout credit: Khun Htetz Naing, <https://github.com/KhunHtetzNaing>
- Difference from KeyMagic: XKB maps single keys only; contextual ordering and
  smart Backspace are omitted.

## Key mapping summary

| Physical key | Output | Notes |
|---|---|---|
| `1`–`9`, `0` | Myanmar digits U+1041–U+1049, U+1040 | |
| Shift+7 | `ရ` (U+101B) | |
| `]` (right bracket) | `ှ` (U+103E) | |
| F | `ွ` (U+103D) | |
| Space | space | |

## Testing

- [x] `ninja -C build`
- [x] `xmllint --noout --dtdvalid rules/xkb.dtd rules/base.xml`
- [x] `meson test -C build` (`verify-group-names` passes)
- [x] `xkbcomp` compiles `mm(pwo)` with zero errors
- [ ] `xkbcli compile-keymap --layout mm --variant pwo` (xkbcli not installed locally)
- [ ] Typed into GTK and Qt; verified code points
- [ ] Screenshot committed and linked above

## Request checklist

- [ ] Issue opened and scope agreed
- [x] Diff limited to `symbols/mm`, `rules/base.xml`, `docs/iso639.csv`,
      and one `changes/layouts/*.feature.md`
- [x] Group name `Western Pwo Karen` matches registry description
- [ ] `iso639.csv` French column filled or left blank consistently
- [ ] Signed-off-by present on the commit
- [ ] `xkbcli` result and distro/session noted in the MR

## Notes for reviewers

Layout credit must be preserved in any upstream copy. Contextual reordering from
KeyMagic is intentionally out of scope for XKB.
