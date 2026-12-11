# Upstreaming a keyboard layout to xkeyboard-config

This folder is a working guide for proposing our layouts (Shan `shn`, and later
others) to the upstream [xkeyboard-config](https://gitlab.freedesktop.org/xkeyboard-config/xkeyboard-config)
project so they ship with every Linux distribution instead of being installed
by hand.

## Read in this order

1. [xkb-basics.md](xkb-basics.md) — the files, naming system, and how keys and
   levels are written.
2. [adding-a-variant.md](adding-a-variant.md) — choose "new variant" vs "new
   layout", with a step-by-step recipe for Shan.
3. [testing.md](testing.md) — build and test a layout locally before submitting.
4. [request.md](request.md) — the issue and merge-request text, plus the review
   checklist maintainers apply.
5. [templates/new-keyboard.md](templates/new-keyboard.md) — the full checklist
   for adopting or adding a keyboard. See [languages/](languages/) for filled
   examples and [submission.md](submission.md) for the current MR.

## Why upstream

A layout that lives upstream is maintained with the rest of XKB, appears in every
desktop picker without `evdev.xml` edits, and needs no side-loaded symbols file.
Our installer remains useful for immediate use, but upstream is the long-term
home.

## Files in this folder

- `README.md` (this file) — orientation and reading order.
- `xkb-basics.md` — repository layout, naming, key/level syntax, XML registry.
- `adding-a-variant.md` — variant vs layout, step-by-step Shan recipe, checklist.
- `testing.md` — compile, load, audit, regenerate registry, verify text output.
- `request.md` — issue and MR text, reviewer checklist, DCO sign-off.
- `submission.md` — the prepared Karen/Pa'O/Shan merge-request description.
- `templates/new-keyboard.md` — full requirements template for adopting or
  adding a keyboard (identity, sources, popularity, artifacts, testing, MR).
- `templates/language.md` — shorter per-language submission template.
- `languages/{kjp,pwo,ksw,blk,shn}.md` — filled-in entries for each layout.

## Current candidate

Shan Standard: upstream `symbols/mm` already has an `mm(shn)` variant that keeps
ASCII digits. Our proposal adds Shan digits `U+1090`–`U+1099` on the digit row.
Two forms are possible:

- **Modify the existing variant** (`mm(shn)`): change its digit row in place.
  Smallest diff, but it changes what current `mm(shn)` users type.
- **Add a new variant** (for example `mm(shan-standard)`): leaves `mm(shn)` as-is
  and adds the Shan-digit behaviour under a new name. Safest default.
- **Add a separate layout** (`shn`): a top-level language layout with its own
  `symbols/shn` file and `<layout>` entry.

See [adding-a-variant.md](adding-a-variant.md) for the trade-offs. Because a
digit change alters existing users' output, open an issue before choosing.
