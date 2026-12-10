# Karen KeyMagic XKB ports

These XKB variants map the single-character outputs from the corresponding
KeyMagic `.kms` files. Unspecified keys fall through to the included US layout.
Where KeyMagic emits a sequence, plain XKB either types its first character
at the five base positions noted below or selects `VoidSymbol` and types nothing.
Neither case falls back to US or emits a private-use placeholder. Key names refer to physical US keys.
There is no AltGr layer in these sources. Ctrl+Alt handling, key interception
and smart backspace are engine settings, not XKB bindings. Backspace remains
application-defined. Variable declarations alone do not assign keys.

## Eastern Pwo Karen (`kjp`)

[`kjp`](../xkb/symbols/kjp) maps Myanmar digits and the shifted digit row; all base and shifted
QWERTY letter bindings; the source punctuation keys including brackets,
semicolon, apostrophe, comma, period, slash, backslash, minus and equals; and
space. Shift+Y (`AD06`) types `ရ` (U+101B); Shift+7 (`AE07`) types `&` (U+0026).

The source's diacritic reordering, vowel/medial ordering and consonant-specific
autocorrections (source rules following the direct bindings) are stateful
KeyMagic transformations. XKB symbols cannot rewrite already emitted text.

## Sgaw Karen / Kawthoolei (`ksw`)

[`ksw`](../xkb/symbols/ksw) maps Myanmar digits (only Shift-7 and Shift-8 have overrides), base and
shifted letter bindings, every explicitly assigned punctuation key and space.
Unshifted A (`AC01`) types `ဒ` (`U+1012`), M (`AB07`) types `ၥ` (`U+1065`),
and period (`AB09`) types `ၣ` (`U+1063`). Shift types nothing on all three.
Shift also types nothing on E (`AD03`), T (`AD05`), Y (`AD06`), U (`AD07`),
O (`AD09`), L (`AC09`), semicolon (`AC10`), V (`AB04`) and B (`AB05`).
The source's special dot/asat keyboard shortcuts and medial,
diacritic, and e-vowel ordering rules depend on typed context and are not
emulated by a static XKB keymap. Commented examples and commented shortcut
templates in the source are not active rules and are not included.

## Western Pwo Karen (`pwo`)

[`pwo`](../xkb/symbols/pwo) maps Myanmar digits and the shifted digit row; base and shifted
letter bindings; all explicitly assigned punctuation keys and space. Unshifted
right bracket (`AD12`) types `ှ` (`U+103E`), and F (`AC04`) types `ွ` (`U+103D`).
Shift+F still types `ၠ` (`U+1060`). Shift types nothing on right bracket,
N (`AB06`), M (`AB07`), comma (`AB08`) and period (`AB09`).
The source's diacritic and medial ordering, e-vowel placement, tone/asat
sequences, and autocorrection rules are context-sensitive KeyMagic rules and
cannot be implemented by static XKB symbols. Commented shortcut templates are inactive.

## Limitations

XKB symbols select an output for a key and modifier state; they do not maintain
an editable text buffer. Therefore source rules that inspect or replace a
previously emitted Unicode sequence cannot be preserved in this port. No
substitute character is emitted for those rules. The unchanged source rules
are described above so this limitation is explicit.
