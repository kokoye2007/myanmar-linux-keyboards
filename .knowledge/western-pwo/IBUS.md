# Western Pwo IBus

Scope: direct-table parity, optional contextual engine, isolated verification. Sources in `scripts/karen/western-pwo/`.

## Reference and baseline

Use the [versioned KeyMagic rules](../../scripts/karen/western-pwo/keymagic/Western-Pwo_pwo.kms), not the XKB port: one table entry can commit several characters. The sibling KeyMagic source differs only in its icon header; the prebuilt Pwo database in the workspace is a different table.

At `525e8c9` the table had 71 rows: 50 matched and 21 differed, with 22 fixed KMS inputs missing (including Space). The baseline committed wrong text even though it compiled.

## Method

Compare each active virtual-key rule by Unicode sequence in source order, ignoring comments and unused declarations. Build the [table](../../scripts/karen/western-pwo/ibus-table/western-pwo-karen.txt), compare its SQLite phrase rows with the independent reference, then exercise every press and release in an isolated IBus session. Expect 92 immediate commits and one unhandled Space.

Key cases: `]`/`}` are two code points, Shift+M is four, `#`/`=` cover parser edge cases, and `?`/`*` must not trigger wildcard lookup.

## Combined fixed outputs

| US input | Output | Unicode |
|---|---|---|
| F | `ွှ` | `103D 103E` |
| Shift+N | `ွ့` | `103D 1037` |
| Shift+M | `ရွှ့` | `101B 103D 103E 1037` |
| `]` | `ှူ` | `103E 1030` |
| Shift+] | `ှု` | `103E 102F` |
| Shift+, | `ရှု` | `101B 103E 102F` |
| Shift+. | `ရှူ` | `101B 103E 1030` |

## Contextual engine

The direct table never reorders. The [contextual engine](../../scripts/karen/western-pwo/ibus-context/README.md) reuses the mappings, holds pending marks in preedit, and applies ten order-changing pairs there. It changes Unicode order, not font shaping. Four swaps starting with `U+1031` are fixture-only because no fixed key emits that vowel. Physical keyboard translation, full KeyMagic smart-backspace semantics, and editing committed text are not covered; test in a desktop application before release.

```sh
/usr/bin/python3 dev/tools/test-western-pwo-ibus.py
/usr/bin/python3 dev/tools/test-western-pwo-context-ibus.py
```

Both tests use temporary user data, Xvfb, and a private D-Bus session; they do not change desktop settings. The context test checks all ten swaps and eleven unchanged sequences.
