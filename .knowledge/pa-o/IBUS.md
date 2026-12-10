# Pa'O IBus reference

Scope: PaOStandard fixed-output comparison and direct-table differences. Runtime
table source lives in `scripts/karen/pa-o/`; the diagram and typing guide live
in `dev/keyboards/ibus/blk/`.

Reference: [PaOStandard.kms](https://github.com/kokoye2007/keymagic-keyboards/blob/43289c7c20ee79a8f93ee3698040d34f4338164c/PaOh/PaOStandard.kms). The older `PaOh.kms` and the mobile layout are not the standard desktop layout. The local draft table contained only ten Myanmar digits.

The direct table covers normal and Shift on the US printable keyboard. Shift+R commits `၎င်း` as four code points, unlike standalone XKB's single `၎`. The KeyMagic runtime confirms Shift+minus produces underscore despite a later conflicting literal-minus rule. Intentional differences: no U+200A preedit filler in saved text, `/` and `?` pass through instead of being consumed, and Space passes through rather than producing an engine commit. Alt+digit events, numpad-specific handling and historical text rewrites are outside this table's scope.

The Pa'O table compiled to 92 rows, passed SQLite `quick_check`, and the private IBus regression verified 92 exact commits plus passthrough for Space, `/`, and `?`. Compared with standalone XKB, PaOStandard maps Shift+R to `၎င်း` and `a` to `U+200A U+1031`; the direct table intentionally omits the hair-space filler. Runtime comparison against freshly compiled `PaOStandard.kms` confirmed these outputs. IBus passes Space, `/`, and `?` through to the application, whereas KeyMagic consumes the punctuation and Space events. **Alt+digit Pa'O digits are not provided by this IBus table**; use XKB for those.

From the repository root run `/usr/bin/python3 dev/tools/test-pao-ibus.py`. The `--keymagic` option compares isolated KeyMagic key presses. See the [layout and typing guide](../../dev/keyboards/ibus/blk/README.md).
