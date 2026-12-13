Unofficial XKB layouts for Karen, Pa'o and Shan.

## Included keyboards

Selected with `setxkbmap -layout mm -variant <code>` or the desktop input settings.

| ISO 639-3 | Language | Keyboard name | Variant |
|---|---|---|---|
| `kjp` | Pwo Eastern Karen | Eastern Pwo Karen | `mm(kjp)` |
| `ksw` | S'gaw Karen | Sgaw Karen (Kawthoolei) | `mm(ksw)` |
| `pwo` | Pwo Western Karen | Western Pwo Karen | `mm(pwo)` |
| `blk` | Pa'o Karen | Pa'O | `mm(blk)` |
| `shn` | Shan | Shan Standard | `mm(shn)` |
| `ctd` | Tedim Chin (Pau Cin Hau) | Chin (Pau Cin Hau) | `mm(ctd)` |
| `lus` | Mizo (Lushai) | Mizo | `mm(lus)` |

## Upgrade from 1.0.5 and earlier

Releases xkb-v1.0.0 to xkb-v1.0.5 were withdrawn: removing those packages deleted
the patched XKB files instead of restoring the distribution originals. Install
1.0.6 over them; its removal restores the backed-up originals.

## Packages

| Distribution | File |
|---|---|
| Debian / Ubuntu | `myanmar-xkb-unofficial_<version>_all.deb` |
| Fedora / RHEL | `myanmar-xkb-unofficial-<version>-1.noarch.rpm` |
| Arch Linux | `myanmar-xkb-arch-<version>.tar.gz` (extract, `makepkg -si`) |

Verify with `sha256sum -c SHA256SUMS.xkb` before installing.

## Install

```sh
curl -fsSL https://raw.githubusercontent.com/kokoye2007/myanmar-linux-keyboards/main/installers/unofficial/bootstrap.sh | sudo sh -s -- --xkb
```

Or install the package directly with `apt`, `dnf`, or `pacman -U`.

## Notes

- Shan Standard types Shan digits U+1090–U+1099 on the number row.
- Pa'O digits U+116D0–U+116D9 are on Right Alt (level 3).
- **Unofficial:** these packages patch files owned by `xkb-data` /
  `xkeyboard-config`. A distribution upgrade replaces them; Arch re-applies via a
  pacman hook. Prefer the upstream request once accepted.

Full list and activation details: `docs/KEYBOARDS.md`.
