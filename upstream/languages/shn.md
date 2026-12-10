# Shan Standard (`shn`)

| Field | Value |
|---|---|
| Layout code | `shn` (existing variant of `mm`, digit row updated) |
| ISO 639-3 | [`shn`](https://iso639-3.sil.org/code/shn) |
| Script | Myanmar (Shan) |
| Region | Myanmar (MM) |
| Status | update to existing variant |
| Symbol block | `symbols/mm` → `xkb_symbols "shn"` |
| Registry entry | `rules/base.xml` → `<variant><name>shn</name>` (already present) |

## ISO 639-3

- Code: [`shn`](https://iso639-3.sil.org/code/shn)
- Official name: Shan
- Inverted name: Shan
- `iso639.csv` row: `Shan,chan,shn,` (already present)

## Screenshots

- Layout (all layers): ![Shan Standard layout](../../dev/keyboards/ibus/shn/layout.png)
- Typing check (real text field): ![Shan Standard typing](../../dev/keyboards/ibus/shn/typing.png)
- Produced by `dev/tools/render-shan-typing.py`, which asserts the committed
  text before writing the image.

## Adopted keyboard sources

- Ours-Uni-Team `OU-Shan.kms`, commit `1b00a0fb251c916c1f60c11c00a8db19eb8a488d`:
  <https://github.com/kokoye2007/keymagic-keyboards/blob/1b00a0fb251c916c1f60c11c00a8db19eb8a488d/Ours/OU-Shan.kms>
- Existing upstream `mm(shn)` variant (ASCII digits).
- Difference from both: the digit row emits Shan digits U+1090–U+1099.

## Key mapping summary

| Physical key | Output | Notes |
|---|---|---|
| `1`…`9`, `0` | U+1091…U+1099, U+1090 | Shan digits; **changed from ASCII** |
| Shift+digit | `! @ # $ % ^ & * ( )` | unchanged |
| Space / Shift+Space | space / nothing | |
| Shift+F | `U+1082` | IBus table emits `U+1082 U+103A` |
| Shift+H | `U+1037` | IBus table emits `U+1036` |
| Shift+K | `U+1012` | IBus table emits `U+A9E6` |

The three Shift differences come from following upstream `mm(shn)` for XKB while
the IBus table follows OU-Shan. See `dev/keyboards/SHAN.md`.

## Testing

- [x] `ninja -C build`
- [x] `xmllint --noout --dtdvalid rules/xkb.dtd rules/base.xml`
- [x] `meson test -C build` (`verify-group-names` passes)
- [x] `xkbcomp` compiles `mm(shn)` with zero errors; `<AE01>` → `U1091`
- [ ] `xkbcli compile-keymap --layout mm --variant shn` (xkbcli not installed locally)
- [x] Typed into GTK; verified code points
- [x] Screenshot committed and linked above

## Request checklist

- [ ] Issue opened and scope agreed (digit change affects existing users)
- [x] Diff limited to `symbols/mm`, `rules/base.xml`, `docs/iso639.csv`,
      and one `changes/layouts/*.feature.md`
- [x] Group name `Shan` matches registry description
- [ ] `iso639.csv` French column (`chan`) already present
- [ ] Signed-off-by present on the commit
- [ ] `xkbcli` result and distro/session noted in the MR

## Notes for reviewers

Changing `mm(shn)` digits alters what current users type. If maintainers prefer,
the same mapping can ship as a new variant (for example `mm(shan-standard)`)
leaving `mm(shn)` unchanged. Shan digits are U+1090–U+1099 (MYANMAR SHAN DIGIT
ZERO…NINE). Native-speaker review of the digit choice is requested.
