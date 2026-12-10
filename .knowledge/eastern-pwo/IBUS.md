# Eastern Pwo Karen IBus

Scope: direct table and Shift mappings. Sources in `scripts/karen/eastern-pwo/`; guide in `dev/keyboards/ibus/kjp/`.

The table covers all 92 non-Space fixed rules from the versioned KeyMagic source. Corrections: unshifted `n` (`U+100A`), malformed Shift+R, and missing literal `=`, `\`, `|`. Fullwidth wildcard settings keep ASCII `?` and `*` as inputs. Space, backtick, and tilde pass through.

Shift bindings: Shift+Y `U+101B`, Shift+7 `U+0026`, Shift+P `U+100F`, Shift+R `U+105F`. All 92 rows emit one code point. The `.km2` was rebuilt with `kms2km2` and the four Shift bindings verified in the KeyMagic runtime.

Contextual reorder/substitution rules are out of scope; they need an engine that holds pending text.

```sh
/usr/bin/python3 dev/tools/test-western-pwo-ibus.py --layout kjp
python3 dev/tools/render-western-pwo-ibus.py --layout kjp
```

Verified: 92 exact commits, 95 clean releases. GTK entry typing Shift+Y, Space, Shift+7, Space, Shift+P produced `ရ & ဏ` ([screenshot](../../dev/keyboards/ibus/kjp/typing.png)). Installed database passed `quick_check`.
