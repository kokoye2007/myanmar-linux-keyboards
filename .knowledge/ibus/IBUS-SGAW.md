# Sgaw Karen IBus mapping research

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
