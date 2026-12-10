# Western Pwo IBus: key mappings and contextual ordering

Scope: direct table parity, optional contextual-engine research, and isolated
IBus verification. Runtime sources live in `scripts/karen/western-pwo/`.

## Scope and baseline

Use the [versioned KeyMagic rules](../../scripts/karen/western-pwo/keymagic/Western-Pwo_pwo.kms) as the reference, not the XKB port: a table entry can commit several real Unicode characters at once. The sibling KeyMagic source identified in the workspace research index differs only in its icon header. The separate prebuilt Pwo database in that workspace is a different table, not a build artifact of this source.

At `525e8c9`, the table had 71 rows: 50 matched the KMS output and 21 differed. Another 22 fixed KMS inputs had no row (including Space). The baseline runtime therefore committed some wrong text even though the database compiled successfully.

## Implementation and verification plan

1. Compare each active virtual-key rule, including Shift and punctuation, by Unicode sequence in source order. Ignore comments and unused declarations.
2. Build the [table](../../scripts/karen/western-pwo/ibus-table/western-pwo-karen.txt) and compare its SQLite phrase rows with that independent reference. Use direct single-key input, no private-use symbols, and literal output strings.
3. Exercise each press and release in an isolated IBus session. Expect 92 immediate single commits and one unhandled Space, not a selection list or an extra release commit.

| US input | Expected text | Why check it |
|---|---|---|
| `]`, `}` (Shift+right bracket) | `ှူ`, `ှု` | Two-code-point outputs; neither should be truncated |
| `M` (Shift+M) | `ရွှ့` | Four code points in order |
| `#`, `=` | `{`, `=` | Table comment and definition parser edge cases |
| `?`, `*` | `။`, `*` | ASCII punctuation must not trigger wildcard lookup |

DeepSeek V4 Pro independently reviewed the baseline and identified the parser and wildcard cases above. Its review was not a runtime test. To reproduce the engine test, run `/usr/bin/python3 dev/tools/test-western-pwo-ibus.py` from the repository root. Dependencies are listed in the script. The test uses temporary user data, Xvfb and a private D-Bus session; it does not change desktop settings.

## Contextual input and combined keys

The direct table does not reorder earlier text. The separate [contextual engine](../../scripts/karen/western-pwo/ibus-context/README.md) uses the same mappings, holds pending marks in IBus preedit, and applies the ten order-changing pairs there. This changes Unicode order, not font shaping. The complete set of fixed multi-code-point bindings compared with KeyMagic is:

| US physical input | Output | Unicode sequence (hex) |
|---|---|---|
| F (unshifted) | `ွှ` | `103D 103E` |
| Shift+N | `ွ့` | `103D 1037` |
| Shift+M | `ရွှ့` | `101B 103D 103E 1037` |
| Right bracket | `ှူ` | `103E 1030` |
| Shift+right bracket | `ှု` | `103E 102F` |
| Shift+comma | `ရှု` | `101B 103E 102F` |
| Shift+period | `ရှူ` | `101B 103E 1030` |

Run `/usr/bin/python3 dev/tools/test-western-pwo-context-ibus.py` for the contextual regression. It checks all ten swaps and eleven unchanged sequences, and tests the six reachable swaps through IBus. The four swaps starting with `U+1031` are fixture-only: no fixed Western Pwo key emits that vowel. Physical keyboard translation, complete KeyMagic smart-backspace semantics, and editing already committed text are not covered. Test in a desktop application before release.
