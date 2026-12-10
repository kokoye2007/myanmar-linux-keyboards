# XKB basics for contributors

XKB maps a physical key plus modifier state to a keysym, then to text. There is
no editable buffer, so a layout cannot rewrite text already emitted. That is why
KeyMagic reordering rules cannot be expressed in XKB.

## Repository layout

An xkeyboard-config checkout has these directories:

```text
symbols/<layout>     key mappings, one or more xkb_symbols "variant" blocks
rules/base.xml.in    layout/variant registry (source of truth for pickers)
rules/base.lst       generated from base.xml.in by xml2lst.pl (do not hand-edit)
rules/base           generated rules; maps layout/variant to symbols
rules/evdev.xml      installed copy produced from base.xml.in
rules/evdev.lst      installed copy produced from base.lst
rules/evdev          installed rules file
types/, compat/, keycodes/   shared building blocks
```

On an installed system these appear under `/usr/share/X11/xkb/`. The compiled
`evdev`, `evdev.xml`, and `evdev.lst` are generated at build time; you edit the
`*.xml.in` source and the `symbols/` files, not the generated output.

## Naming system

- A **layout** is a top-level language/region, e.g. `mm` (Burmese). Its file is
  `symbols/mm`.
- A **variant** is a named block inside that file: `xkb_symbols "shn" { ... }`.
  Users select it as `mm(shn)`.
- The variant name in `symbols/<layout>` must match the `<name>` in the
  `<variantList>` of `rules/base.xml.in`.
- `default` is the block used when no variant is given. A file may also provide
  `basic` as an alias of `default` for tools that request it.

A new *language* means a new `symbols/<code>` file plus a `<layout>` entry.
A new *variant of an existing language* only needs a new block in the existing
`symbols/<layout>` and a `<variant>` entry. For example `mm` currently has
`zawgyi`, `mnw`, `mnw-a1`, `shn`, and `zgt`.

## Writing a key

```c
// symbols/shn
default partial alphanumeric_keys
xkb_symbols "default" {
    name[Group1] = "Shan Standard";

    key <AE01> { [ U1091, exclam ] };      // level 1, level 2 (Shift)
    key <AD01> { [ U1078, UAA61, q, Q ] }; // levels 1-4 (Shift/AltGr depend on types)
    key <AC10> { [ U1088, U1038, semicolon, colon ] };

    key <SPCE> { [ space, VoidSymbol ] };   // Space emits space; Shift+Space nothing
};

partial alphanumeric_keys
xkb_symbols "basic" { include "shn(default)" };
```

- `<AE01>`…`<AE12>` are the digit row, `<AD01>`… the top letter row, `<AC..>`
  the home row, `<AB..>` the bottom row, `<TLDE>` grave, `<BKSL>` backslash.
  Names describe physical keys, not letters printed on them.
- `UXXXX` is a Unicode keysym; `exclam`, `q`, `semicolon` are named keysyms.
  Prefer `UXXXX` for anything outside ASCII.
- Levels: level 1 = Normal, 2 = Shift, 3 = AltGr, 4 = Shift+AltGr. A key line
  may list fewer symbols than levels; the rest inherit or are empty.
- `VoidSymbol` means "no output" at that level. An omitted key falls through to
  the included layout, typically `us(basic)`.

## How a variant behaves in the picker

`rules/base.xml.in` is the registry. A minimal variant entry:

```xml
<variant>
  <configItem>
    <name>shn</name>
    <!-- Keyboard indicator for Shan layouts -->
    <shortDescription>shn</shortDescription>
    <_description>Shan</_description>
    <languageList>
      <iso639Id>shn</iso639Id>
      <iso639Id>eng</iso639Id>
    </languageList>
  </configItem>
</variant>
```

`_description`/`_shortDescription` are translatable; the build strips the leading
underscore into `description`/`shortDescription` in the installed XML.

## Rules files, briefly

`rules/base` (and its installed alias `evdev`) map `layout(variant)` to a symbols
include and to keycodes/types/compat defaults. You only touch `rules/` for a new
top-level layout that needs a special model or option mapping; a new variant of
an existing layout is found automatically through `symbols/<layout>` and the XML
registry. See [testing.md](testing.md) before editing generated files.
