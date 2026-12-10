# Adding a variant: the Shan case

This walks through our Shan proposal. Read [xkb-basics.md](xkb-basics.md) first.

## Decide: variant or separate layout

| Option | What it means | When to choose |
|---|---|---|
| New **variant** of `mm` | Add a `xkb_symbols "..."` block to `symbols/mm` and a `<variant>` to `rules/base.xml.in`. Selected as `mm(name)`. | Default for Shan. It is a Burmese-family layout. |
| New **layout** `shn` | New `symbols/shn` file plus a `<layout>` entry. Selected as `shn`. | Only if maintainers want Shan independent of `mm`. |

Upstream already ships `mm(shn)` with ASCII digits. Our only behavioural change
is the digit row (`0`–`9` → `U+1090`–`U+1099`). Changing an existing variant
changes what current users type, so **open an issue first** and let maintainers
decide whether it becomes:

1. a corrected `mm(shn)`, or
2. a new variant name (for example `shn` or `shan-standard`) that leaves the old
   ASCII-digit behaviour intact.

## Step 1 — start from the current upstream file

Copy the upstream `symbols/mm` and locate the `shn` block. Our port starts from
it and changes only the digit row:

```c
key <AE01> { [ U1091, exclam ] };
key <AE02> { [ U1092, at ] };
key <AE03> { [ U1093, numbersign ] };
key <AE04> { [ U1094, dollar ] };
key <AE05> { [ U1095, percent ] };
key <AE06> { [ U1096, asciicircum ] };
key <AE07> { [ U1097, ampersand ] };
key <AE08> { [ U1098, asterisk ] };
key <AE09> { [ U1099, parenleft ] };
key <AE10> { [ U1090, parenright ] };
```

Everything else (letters and Shift) is unchanged from upstream `mm(shn)`. See the
repository source [`scripts/shn/xkb/shn`](../scripts/shn/xkb/shn) for the exact
block we build and test.

## Step 2 — add or edit the symbol block

- For a **new variant**, add a complete `xkb_symbols "<name>" { ... }` block to
  `symbols/mm`, or a new `symbols/shn` file for a separate layout.
- Keep a `default` block plus `basic`/`standard` aliases if a separate file.
- Give the block a `name[Group1] = "Shan Standard";` so tools show a clear name.
- Do not rely on `include "us(basic)"` if you override the whole keyboard; for a
  variant of `mm`, include only what you do not redefine.

## Step 3 — register it in `rules/base.xml.in`

For a new variant, add inside the `mm` layout's `<variantList>`:

```xml
<variant>
  <configItem>
    <name>shan-standard</name>
    <!-- Keyboard indicator for Shan layouts -->
    <shortDescription>shn</shortDescription>
    <_description>Shan (Standard)</_description>
    <languageList>
      <iso639Id>shn</iso639Id>
      <iso639Id>eng</iso639Id>
    </languageList>
  </configItem>
</variant>
```

For a separate layout, add a `<layout>` with its own `<configItem>` and
`<variantList>`. Keep the ISO codes correct: `shn` is the Shan language code.

## Step 4 — do not hand-edit generated files

`rules/base.lst`, `rules/base`, `rules/evdev*` are produced by `merge.sh` and
`xml2lst.pl`. Edit `rules/base.xml.in` and `symbols/*`, then regenerate (see
[testing.md](testing.md)). If your change only adds a variant, the generated
rules usually pick it up from `symbols/<layout>` automatically.

## Step 5 — keep the diff minimal

A reviewer should see: one symbols block (or file), one `base.xml.in` entry, and
nothing unrelated. Do not renumber keys, reformat the file, or change other
variants.

## Checklist before submitting

- [ ] `symbols` block compiles and types the intended output (see testing).
- [ ] Digit row is Shan digits `U+1090`–`U+1099`; Shift row is ASCII.
- [ ] Variant name matches `rules/base.xml.in`.
- [ ] `shn` language codes present and correct.
- [ ] Diff touches only the symbols file and `base.xml.in`.
- [ ] Issue opened and the variant-vs-change question answered.
