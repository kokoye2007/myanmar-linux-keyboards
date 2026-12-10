# Eastern Pwo Karen IBus mapping research

Scope: direct IBus table and Shift mappings. Related fixed layout files live in
`scripts/karen/eastern-pwo/`; its screenshot/guide lives under `dev/keyboards/ibus/kjp/`.

The baseline compiled 88 rows. Of the 92 expected non-Space rules, 87 matched the versioned KeyMagic source then in the repository. The table now covers all 92. Corrections include unshifted `n` (`U+100A`), the malformed Shift+R row, and the missing literal `=`, backslash, and vertical bar rows. Fullwidth wildcard settings keep ASCII `?` and `*` available as inputs. Space, backtick, and tilde pass through.

The IBus table and checked-in `.kms` map Shift+Y to `U+101B`, Shift+7 to `U+0026`, and Shift+P to `U+100F`. Shift+R remains `U+105F`. All 92 table rows emit one code point each. The `.km2` was rebuilt from this source with `kms2km2` and the four Shift bindings were verified with the KeyMagic runtime. [Typing guide](../../dev/keyboards/ibus/kjp/README.md)

The two `.kms` revisions also differ in contextual rules. This pass covers the direct table. Contextual reorder and substitution rules require a separate source comparison and an engine that can hold pending text.

Run `/usr/bin/python3 dev/tools/test-western-pwo-ibus.py --layout kjp` to check compiled rows and commits in a private IBus session. Regenerate the layout with `python3 dev/tools/render-western-pwo-ibus.py --layout kjp`.

## Verification on the test machine

The private IBus regression verified 92 exact commits and 95 clean key releases. In a separate GTK entry, Shift+Y, Space, Shift+7, Space, Shift+P produced `ရ & ဏ` ([screenshot](../../dev/keyboards/ibus/kjp/typing.png)). After installation, a read-only check of `/usr/share/ibus-table/tables/eastern-pwo-karen.db` returned `ok` for SQLite `quick_check` and confirmed all four Shift mappings above. This verifies the file on disk, not which engine the logged-in desktop has selected.
