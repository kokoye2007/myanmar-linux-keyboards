# Pa'O (`blk`)

| Field | Value |
|---|---|
| Layout code | `blk` (new variant of `mm`) |
| ISO 639-3 | [`blk`](https://iso639-3.sil.org/code/blk) |
| Script | Myanmar (Pa'O) |
| Region | Myanmar (MM) |
| Status | new variant |
| Symbol block | `symbols/mm` → `xkb_symbols "blk"` |
| Registry entry | `rules/base.xml` → `<variant><name>blk</name>` |

## ISO 639-3

- Code: [`blk`](https://iso639-3.sil.org/code/blk)
- Official name: Pa'o Karen
- Inverted name: Karen, Pa'o
- `iso639.csv` row: `Pa'o,,blk,`

## Screenshots

- Layout (all layers): ![Pa'O layout](../../dev/keyboards/ibus/blk/layout.png)
- One-page preview: `dev/keyboards/one-page/blk.png`
- Guide: `dev/keyboards/PAO.md`.

## Adopted keyboard sources

- PaOStandard KeyMagic layout:
  <https://github.com/kokoye2007/keymagic-keyboards/blob/43289c7c20ee79a8f93ee3698040d34f4338164c/PaOh/PaOStandard.kms>
- Original Pa'O XKB layout:
  <https://github.com/KhunHtetzNaing/Ubuntu-PaOh-Keyboard/blob/main/pao>
- Difference from KeyMagic: XKB maps single keys only; Shift+R emits `၎` here,
  while the IBus table commits the full `၎င်း` sequence.

## Key mapping summary

| Physical key | Output | Notes |
|---|---|---|
| `1`–`9`, `0` | Myanmar digits U+1041–U+1049, U+1040 | Normal/Shift |
| Right Alt+`1`…`0` | Pa'O digits U+116D1…U+116D9, U+116D0 | `level3(ralt_switch)` |
| Shift+R | `၎` (U+104E) | |
| Space / Shift+Space | space / nothing | |

## Testing

- [x] `ninja -C build`
- [x] `xmllint --noout --dtdvalid rules/xkb.dtd rules/base.xml`
- [x] `meson test -C build` (`verify-group-names` passes)
- [x] `xkbcomp` compiles `mm(blk)` with zero errors; `<AE02>` → `U1042 U1052 U116D2`
- [ ] `xkbcli compile-keymap --layout mm --variant blk` (xkbcli not installed locally)
- [ ] Typed into GTK and Qt; verified code points
- [ ] Screenshot committed and linked above

## Request checklist

- [ ] Issue opened and scope agreed
- [x] Diff limited to `symbols/mm`, `rules/base.xml`, `docs/iso639.csv`,
      and one `changes/layouts/*.feature.md`
- [x] Group name `Pa'O` matches registry description
- [ ] `iso639.csv` French column filled or left blank consistently
- [ ] Signed-off-by present on the commit
- [ ] `xkbcli` result and distro/session noted in the MR

## Notes for reviewers

Pa'O digits U+116D0–U+116D9 are on level 3 via Right Alt; a font covering that
range is required. The layout credit to Khun Htetz Naing should be preserved.
