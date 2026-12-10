# Eastern Pwo Karen (`kjp`)

| Field | Value |
|---|---|
| Layout code | `kjp` (new variant of `mm`) |
| ISO 639-3 | [`kjp`](https://iso639-3.sil.org/code/kjp) |
| Script | Myanmar (Karen) |
| Region | Myanmar (MM) |
| Status | new variant |
| Symbol block | `symbols/mm` → `xkb_symbols "kjp"` |
| Registry entry | `rules/base.xml` → `<variant><name>kjp</name>` |

## ISO 639-3

- Code: [`kjp`](https://iso639-3.sil.org/code/kjp)
- Official name: Pwo Eastern Karen
- Inverted name: Karen, Pwo Eastern
- `iso639.csv` row: `Pwo Eastern Karen,,kjp,`

## Screenshots

- Layout (all layers): ![Eastern Pwo Karen layout](../../dev/keyboards/ibus/kjp/layout.png)
- Typing check (real text field): ![Eastern Pwo Karen typing](../../dev/keyboards/ibus/kjp/typing.png)
- Preview and guide: `dev/keyboards/kjp.md`.

## Adopted keyboard sources

- `Eastern-Pwo_kjp.kms` in this repository:
  `scripts/karen/eastern-pwo/keymagic/Eastern-Pwo_kjp.kms`
- One-page preview: `dev/keyboards/one-page/kjp.png`
- Difference from KeyMagic: XKB maps single keys only; KeyMagic reordering and
  smart Backspace are not representable and are omitted.

## Key mapping summary

| Physical key | Output | Notes |
|---|---|---|
| `1`–`9`, `0` | Myanmar digits U+1041–U+1049, U+1040 | |
| Shift+7 | `&` (U+0026) | |
| Shift+Y | `ရ` (U+101B) | |
| Shift+P | `ဏ` (U+100F) | |
| Space | space | |

## Testing

- [x] `ninja -C build`
- [x] `xmllint --noout --dtdvalid rules/xkb.dtd rules/base.xml`
- [x] `meson test -C build` (`verify-group-names` passes)
- [x] `xkbcomp` compiles `mm(kjp)` with zero errors
- [ ] `xkbcli compile-keymap --layout mm --variant kjp` (xkbcli not installed locally)
- [ ] Typed into GTK and Qt; verified code points
- [ ] Screenshot committed and linked above

## Request checklist

- [ ] Issue opened and scope agreed
- [x] Diff limited to `symbols/mm`, `rules/base.xml`, `docs/iso639.csv`,
      and one `changes/layouts/*.feature.md`
- [x] Group name `Eastern Pwo Karen` matches registry description
- [ ] `iso639.csv` French column filled or left blank consistently
- [ ] Signed-off-by present on the commit
- [ ] `xkbcli` result and distro/session noted in the MR

## Notes for reviewers

Continues the existing Myanmar-family variants under `mm`. The layout is on US
physical keys with `include "us(basic)"` for untouched positions. Contextual
reordering from KeyMagic is intentionally out of scope for XKB.
