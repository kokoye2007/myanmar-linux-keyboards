# Western Pwo contextual IBus engine

In an IBus-enabled desktop session, run this from the **repository root**
(Debian/Ubuntu dependencies: `ibus`, `python3-gi`, `gir1.2-ibus-1.0`):

```sh
./scripts/karen/western-pwo/ibus-context/western_pwo.py --register
```

Keep that terminal open. In another terminal in the same session, run:

```sh
ibus engine western-pwo-context
```

Type `k`, `d`, Space in an IBus-aware text field: the two marks should be
U+102D U+102F, followed by the application's ordinary space. Select your
previous input method before stopping the process with Ctrl+C. Registration
is temporary; `ibus list-engine` and desktop pickers may show only installed
components. No installation, daemon restart or configuration change is needed.

## Composition and editing

- Input uses US keysyms. The sibling `ibus-table/western-pwo-karen.txt` supplies
  all fixed outputs. Shift selects the uppercase layer; Caps Lock alone does not.
- Only trailing marks involved in the ten KMS swaps stay in preedit. A key may
  contribute several codepoints: `f` then `s` produces U+103B U+103D U+103E;
  `M` ends in a nonparticipating tone mark, so its entire output commits.
  Swaps repeat until stable; identity rules never change the output. The four
  U+1031 rules work in `reorder(text)` but no fixed key emits U+1031.
- After each codepoint, at most 16 trailing marks remain editable; overflow
  commits the oldest ordered prefix. Bases, punctuation and other nonparticipating
  output commit the preceding marks. Already committed text, including pasted
  text and text across a cursor move, is never inspected or rewritten.
- Backspace removes one displayed preedit codepoint, not one original keystroke.
  With no preedit it passes through. Space, navigation, Delete, Return and
  shortcuts such as Ctrl+Backspace flush pending marks and pass through. Key
  releases and Shift by itself do not interrupt composition.
- Reset and disable clear local composition. On focus loss the engine requests
  IBus commit-on-focus-out and clears its state rather than sending a late
  commit to another field. Final display depends on the client's IBus support.
