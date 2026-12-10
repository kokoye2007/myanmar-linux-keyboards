# Upstream submission: Karen and Pa'O variants, Shan digits

Saved record of the change prepared in a local xkeyboard-config checkout
(`xkeyboard-config/`, branch `master`). Use this as the merge-request
description; export the diff separately with `git diff > myanmar.patch`.

## Summary

- Add new variants to `symbols/mm`:
  - `kjp` — Eastern Pwo Karen (ISO 639-3: `kjp`)
  - `pwo` — Western Pwo Karen (ISO 639-3: `pwo`)
  - `ksw` — S'gaw Karen (ISO 639-3: `ksw`)
  - `blk` — Pa'O (ISO 639-3: `blk`)
- Update `shn` (Shan): digit keys `<AE01>`–`<AE10>` now emit Shan digits
  U+1091…U+1099, U+1090 instead of ASCII `1`–`0`.
- Register the four new variants under the `mm` layout in `rules/base.xml`.
- Add ISO 639 metadata to `docs/iso639.csv` (blank French column, matching recent entries).
- Add a changelog fragment `changes/layouts/+myanmar-karen-pao.feature.md`.

## Files changed

| File | Change |
|---|---|
| `symbols/mm` | Four new `xkb_symbols` variants; `shn` digit row updated |
| `rules/base.xml` | `<variant>` entries `kjp`, `pwo`, `ksw`, `blk` under `mm` |
| `docs/iso639.csv` | Four ISO 639-3 rows with official inverted names |
| `changes/layouts/+myanmar-karen-pao.feature.md` | towncrier feature fragment |

Generated `build/rules/evdev.xml` and `build/rules/evdev.lst` pick up the new
variants automatically; they are not edited by hand.

## References and standards

- [ISO 639-3 `kjp`](https://iso639-3.sil.org/code/kjp) — Pwo Eastern Karen
- [ISO 639-3 `pwo`](https://iso639-3.sil.org/code/pwo) — Pwo Western Karen
- [ISO 639-3 `ksw`](https://iso639-3.sil.org/code/ksw) — S'gaw Karen
- [ISO 639-3 `blk`](https://iso639-3.sil.org/code/blk) — Pa'o Karen
- [ISO 639-3 `shn`](https://iso639-3.sil.org/code/shn) — Shan
- Shan digits: Unicode U+1090–U+1099 (MYANMAR SHAN DIGIT ZERO…NINE)
- Existing upstream `mm(shn)` variant and the community OU-Shan layout; the
  digit change is a deliberate departure from ASCII digits.
- Screenshots: [`dev/keyboards/ibus/shn/layout.png`](../dev/keyboards/ibus/shn/layout.png)
  and [`dev/keyboards/ibus/shn/typing.png`](../dev/keyboards/ibus/shn/typing.png).
  Karen and Pa'O previews: [`dev/keyboards/README.md`](../dev/keyboards/README.md).

## Testing

- `ninja -C build` builds cleanly.
- `xmllint --noout --dtdvalid rules/xkb.dtd rules/base.xml` passes.
- `meson test -C build` passes (`verify-group-names`).
- Each variant compiles with `xkbcomp` through
  `xkb_symbols { include "pc+mm(<variant>)+inet(evdev)" }`, zero errors.
- Resolved keys checked, for example `mm(shn)` `<AE01>` → `U1091`,
  `mm(blk)` `<AE02>` → `U1042 U1052 U116D2`.

> Note: the local build directory was configured with Meson 1.10.1, so run
> `/usr/bin/meson test -C build`; a newer `meson` refuses the directory.
> `xkbcli` was not installed locally; `xkbcomp` was used instead. Run
> `xkbcli compile-keymap --layout mm --variant <variant>` before submitting.

## Reviewer notes

- `mm` already carries several Myanmar-family variants (`zawgyi`, `mnw`,
  `mnw-a1`, `shn`, `zgt`, `mara`); these four continue that pattern.
- `ksw` group name and registry description must match exactly (`S'gaw Karen`);
  the group-name test enforces this.
- `blk` uses `include "level3(ralt_switch)"` for Pa'O digits on Right Alt.
- The `shn` digit change alters existing users' output; mention it explicitly
  in the issue and consider a separate variant name if maintainers prefer.
