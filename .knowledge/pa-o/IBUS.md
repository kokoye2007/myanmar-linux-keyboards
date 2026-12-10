# Pa'O IBus

Scope: PaOStandard fixed-output comparison and direct-table differences. Sources in `scripts/karen/pa-o/`; guide in `dev/keyboards/ibus/blk/`.

Reference: [PaOStandard.kms](https://github.com/kokoye2007/keymagic-keyboards/blob/43289c7c20ee79a8f93ee3698040d34f4338164c/PaOh/PaOStandard.kms). The older `PaOh.kms` and the mobile layout are not the desktop standard. The local draft had only ten Myanmar digits.

The direct table covers Normal and Shift on the US printable keyboard. Shift+R commits `၎င်း` (four code points), unlike standalone XKB's single `၎`. Shift+minus produces underscore despite a later conflicting literal-minus rule.

Intentional differences: no `U+200A` preedit filler, `/` and `?` pass through instead of being consumed, Space passes through instead of committing. Alt+digits, numpad handling, and historical text rewrites are out of scope; **use XKB for Pa'O digits**.

Verified: 92 rows, `quick_check` passed, 92 exact commits plus passthrough for Space, `/`, `?`.

```sh
/usr/bin/python3 dev/tools/test-pao-ibus.py   # --keymagic compares isolated key presses
```
