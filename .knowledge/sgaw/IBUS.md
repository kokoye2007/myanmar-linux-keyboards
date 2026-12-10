# Sgaw Karen IBus

Scope: direct table and fixed-key comparison. Sources in `scripts/karen/sgaw/`; guide in `dev/keyboards/ibus/ksw/`.

Compared with `scripts/karen/sgaw/keymagic/Sgaw-Kawthoolei_ksw.kms`: 76 fixed bindings including Space, of which 61 are single-code-point and 15 multi-code-point. The corrected table has 75 rows; Space passes through and every other fixed row matches the KMS output.

The 15 combined outputs:

| Input | Unicode |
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

The KMS also has 10 order-changing and 5 contextual `f` rules; the direct table does not rewrite committed text, and there is no Sgaw contextual engine. `<` and `>` were added to `VALID_INPUT_CHARS`; `*` remains a literal input and needs wildcard testing if that setting changes.

```sh
/usr/bin/python3 dev/tools/test-western-pwo-ibus.py --layout ksw
```

Verified: 75 exact commits, 20 passthrough keys. Installed database passed `quick_check`, contains `n` → `ဉ`, `<` → `,`, `>` → `ၢ်`, and is listed as `table:sgaw-karen` (`SgawKaren`). A GTK 3.24.52 test on commit `283c703` passed 100 checks, including combined Shift+M/Shift+L, cursor movement, Backspace, Escape, and Return.
