# Eastern Pwo Karen IBus mapping research

The baseline compiled 88 rows. Of the 92 expected non-Space rules, 87 matched the versioned KeyMagic source then in the repository. The table now covers all 92. Corrections include unshifted `n` (`U+100A`), the malformed Shift+R row, and the missing literal `=`, backslash, and vertical bar rows. Fullwidth wildcard settings keep ASCII `?` and `*` available as inputs. Space, backtick, and tilde pass through.

The sibling KeyMagic checkout gives Shift+R `U+105F`, as does standalone XKB. The older versioned `.kms` gave `U+1082`. The checked-in fixed rule and IBus table now use `U+105F`. The checked-in `.km2` was not regenerated and may reflect a different revision. Shift+Y is the sole fixed multi-code-point output (`U+102B U+1032`). IBus keeps KeyMagic's Shift+P `U+106E` and Shift+7 `U+101B`. [Typing guide](../../dev/keyboards/ibus/kjp/README.md)

The two `.kms` revisions also differ in contextual rules. This pass covers the direct table. Contextual reorder and substitution rules require a separate source comparison and an engine that can hold pending text.

Run `/usr/bin/python3 dev/tools/test-western-pwo-ibus.py --layout kjp` to check compiled rows and commits in a private IBus session. Regenerate the layout with `python3 dev/tools/render-western-pwo-ibus.py --layout kjp`.
