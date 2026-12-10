# Plain XKB 108-position audit

From the repository root, run `python3 dev/tools/audit-108.py --check` to compile the four layouts through `dev/xkb/symbols`, print per-state counts, and compare both TSVs byte for byte. Omit `--check` to regenerate the files in `dev/audit/`. Requires Python 3.10+ and Linux libxkbcommon; system XKB includes come from `/usr/share/X11/xkb`, after the repository's `dev/xkb`. Versions reported by pkg-config for this run: xkbcommon 1.13.1, xkeyboard-config 2.34. No layout installation, X server, hardware access, or desktop settings required.

## Reference

This is a chosen ISO 105-position PC with Windows and Menu keys, plus three independent consumer switches. It is not a claim that a standard 108-key device exists. The ordered names below correspond one-to-one to ascending Linux evdev codes in each range. XKB code = evdev + 8. `MENU` resolves to canonical `<COMP>` at XKB 135; it is not Linux `KEY_MENU`. Keycaps spanning multiple units count once.

| evdev (inclusive) | Reference positions |
|---|---|
| 1-14 | ESC AE01-AE12 BKSP |
| 15-29 | TAB AD01-AD12 RTRN LCTL |
| 30-43 | AC01-AC11 TLDE LFSH BKSL |
| 44-58 | AB01-AB10 RTSH KPMU LALT SPCE CAPS |
| 59-70 | FK01-FK10 NMLK SCLK |
| 71-83 | KP7 KP8 KP9 KPSU KP4 KP5 KP6 KPAD KP1 KP2 KP3 KP0 KPDL |
| 86-88 | LSGT FK11 FK12 |
| 96-100 | KPEN RCTL KPDV PRSC RALT |
| 102-111 | HOME UP PGUP LEFT RGHT END DOWN PGDN INS DELE |
| 119 | PAUS |
| 125-127 | LWIN RWIN MENU |
| 113-115 (additions) | MUTE VOL- VOL+ (KEY_MUTE, KEY_VOLUMEDOWN, KEY_VOLUMEUP) |

`pc(pc105)` supplies common symbols, not a complete inventory of hardware. The audit compiles evdev keycodes and `inet(evdev)` consumer symbols as well. It does not count virtual keys, aliases twice, or every descriptor that evdev defines. All 108 codes have descriptors and assigned groups in this build. A different build lacking a descriptor would report `missing-descriptor`, not `VoidSymbol`. A physically absent switch sends no event at all; its presence cannot be inferred from a compiled map. Fn/firmware-only keys and LEDs are not extra positions.

## Reading the exports

`positions.tsv` has one row per layout, position, and pre-keypress state. NumLock is toggled by press/release and checked by LED state. Shift means left Shift; AltGr means physical right Alt on `blk` only. CapsLock and other modifiers start off. `level` is one-based; `keysym` is the effective selection, not a guess from source column order. `utf32` lists the code points from libxkbcommon's state UTF-8 lookup, not text guaranteed to be inserted by an application.

`control` is a signaled C0/C1/DEL character, not printable text. `function`, `modifier/lock`, `navigation/edit` and `action` identify keysym-only results, not blanks or proof of a desktop side effect. `VoidSymbol` is an explicit disabled output; `NoSymbol` is an empty effective level; `unassigned` means a descriptor with no layout group. Empty UTF fields alone do not distinguish these cases.

`reachability.tsv` compares distinct non-control text outputs across all audited states. Each populated cell gives one physical witness (`position:layer:numlock`); `-` means no direct stroke in scope. This excludes Compose, IBus, Unicode entry, application shortcuts and multi-stroke composition.
