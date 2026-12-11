Unofficial IBus engines for Karen, Pa'o and Shan.

## Included keyboards

Selected in the input-method picker or with `ibus engine <name>`.

| ISO 639-3 | Language | Keyboard name | IBus engine |
|---|---|---|---|
| `kjp` | Pwo Eastern Karen | Eastern Pwo Karen | `table:eastern-pwo-karen` |
| `ksw` | S'gaw Karen | Sgaw Karen | `table:sgaw-karen` |
| `pwo` | Pwo Western Karen | Western Pwo Karen | `table:western-pwo-karen` |
| `pwo` | Pwo Western Karen | Western Pwo Karen (contextual) | `western-pwo-context` |
| `blk` | Pa'o Karen | Pa'O | `table:pao-karen` |
| `shn` | Shan | Shan Standard | `table:shan-standard` |
| `ctd` | Tedim Chin (Pau Cin Hau) | Chin (Pau Cin Hau) | `table:ctd` |

The contextual engine reorders pending Western Pwo marks before commit; the
direct table keeps typed order.

## Packages

| Distribution | File |
|---|---|
| Debian / Ubuntu | `myanmar-ibus-unofficial_<version>_all.deb` |
| Fedora / RHEL | `myanmar-ibus-unofficial-<version>-1.noarch.rpm` |
| Arch Linux | `myanmar-ibus-arch-<version>.tar.gz` (extract, `makepkg -si`) |

Verify with `sha256sum -c SHA256SUMS.ibus` before installing.

## Install

```sh
curl -fsSL https://raw.githubusercontent.com/kokoye2007/myanmar-linux-keyboards/main/installers/unofficial/bootstrap.sh | sudo sh -s -- --ibus
```

Or install the package directly with `apt`, `dnf`, or `pacman -U`. Then start a
fresh IBus session and pick an engine, or run `ibus engine table:shan-standard`.

## Notes

- The tables emit fixed single-key output; they do not reorder text.
- The contextual engine needs `python3-gi` and `gir1.2-ibus-1.0`.
- **Unofficial:** these engines are not part of the distribution's IBus packages.

Full list and activation details: `docs/KEYBOARDS.md`.
