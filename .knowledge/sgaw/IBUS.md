# Sgaw Karen IBus mapping research

Scope: direct IBus table and fixed-key comparison. Related fixed layout files
live in `scripts/karen/sgaw/`; its guide is under `dev/keyboards/ibus/ksw/`.

The Sgaw table is compared with the active fixed-key rules in `scripts/karen/sgaw/keymagic/Sgaw-Kawthoolei_ksw.kms`. The source defines 76 fixed bindings including Space: 61 single-code-point outputs and 15 outputs containing multiple code points.

The corrected table has 75 rows. Space passes through to the application. Every other fixed row matches the KMS output and the isolated IBus test commits it exactly. The table test covers physical US keysyms, not XKB translation or desktop settings:

```sh
/usr/bin/python3 dev/tools/test-western-pwo-ibus.py --layout ksw
```

The 15 combined outputs are:

| Input | Unicode sequence |
|---|---|
| `a` | `1012 103A` |
| `m` | `1065 103A` |
| `.` | `1063 103A` |
| `A` | `1019 103A` |
| `B` | `103E 1037` |
| `E` | `1062 1062 103A` |
| `L` | `101C 102E 1064` |
| `M` | `1014 1037 1063 103A` |
| `O` | `103E 102F` |
| `T` | `1062 1065 103A` |
| `U` | `103D 1037` |
| `V` | `103B 1037` |
| `Y` | `1062 1063 103A` |
| `:` | `1012 102E 1038` |
| `>` | `1062 103A` |

The KMS also has 10 order-changing rules and 5 contextual `f` rules. The direct table does not rewrite earlier committed text. This branch does not add a Sgaw contextual engine yet. The table accepts `<` and `>` as input after adding them to `VALID_INPUT_CHARS`; `*` remains a literal Sgaw input and needs separate wildcard testing if the table configuration changes.

## Local GTK test

Recheck: the installed database passed SQLite `quick_check` and contains `n` → `ဉ`, `<` → `,`, and `>` → `ၢ်`. GNOME still lists `table:sgaw-karen`. The isolated regression passed again with 75 exact commits and 20 pass-through keys. English was the active input source during the live-session check.

The tested database was installed at `/usr/share/ibus-table/tables/sgaw-karen.db`. The previous database was backed up as `sgaw-karen.db.~1~` in the same directory. IBus lists `table:sgaw-karen` as `SgawKaren`, and GNOME Input Sources includes it. The live desktop test starts by selecting `SgawKaren` from the input menu.

On the local system, commit `283c703` passed 100 checks in a GTK 3.24.52 text entry with IBus `1.5.34~rc2-1ubuntu0.1` and ibus-table `1.17.16-1build1`. A private X11 session with a US keymap exercised all 75 mappings, 20 printable passthroughs, and five typing and editing sequences. Unshifted `u k d` preserved `U+1000 U+102F U+102D`, while `u d k` preserved `U+1000 U+102D U+102F`. The test also verified combined outputs on Shift+M and Shift+L, cursor movement, Backspace, Escape, and Return.
