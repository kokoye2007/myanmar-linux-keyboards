# Shan Standard research

## Scope

Shan Standard is an immediate-commit IBus table. It follows the fixed one-key rules in Ours-Uni-Team's `OU-Shan.kms`, omitting two temporary prefixes as recorded below. XKB is a comparison source. Ayar is a different layout and is not used. This table does not reproduce KeyMagic's contextual rules.

## Sources and provenance

- XKB comparison source: `/usr/share/X11/xkb/symbols/mm`, variant `shn`, system xkeyboard-config; SHA-256 `e6d26776976ddf29e08f7f661302aa78f9c7a98e961967c7989ce2eae9ac8d92`.
- Fixed-output authority: Ours-Uni-Team, [OU-Shan.kms](https://github.com/kokoye2007/keymagic-keyboards/blob/1b00a0fb251c916c1f60c11c00a8db19eb8a488d/Ours/OU-Shan.kms), last source commit `1b00a0fb251c916c1f60c11c00a8db19eb8a488d`; local source SHA-256 `c51dbc16fd45c32bc7c5c5571d6204cb3e554931e22b7f0e7b58355057125155`. Author credit is retained in the table metadata. The inspected source repository has no root license file or README license grant, so this work records derived mappings, provenance and hashes without copying the upstream source file or binary. The comparator's LGPL metadata is not a license grant for OU-Shan.
- Read-only historical comparator: `keymagic/tables/shn-standard.db`, SHA-256 `64f81bb42ebbbf35b39670523f6f728740508ce8a0c5ce0ba29bf6d620a8e3ee`; its metadata names Naing Ye Minn and LGPL. It is not the authority for this layout.

## Mapping decision

OU-Shan's unshifted and shifted letter bindings agree with `mm(shn)` except at Shift+F, Shift+H, and Shift+K. For those three keys, the fixed OU-Shan outputs are retained: `U+1082 U+103A`, `U+1036`, and `U+A9E6`. XKB instead emits `U+1082`, `U+1037`, and `U+1012` respectively. The independent expected fixture records this chosen policy.

The digit row is a deliberate departure from both OU-Shan and XKB: `0` through `9` emit Shan digits `U+1090` through `U+1099`. OU-Shan keeps ASCII digits on the base layer and exposes Shan digits only through its grave-prefix state; XKB `mm(shn)` also keeps ASCII digits. The fixture records the requested direct digits, and the source comparator treats the ten digit keys as intentional overrides.

OU-Shan maps `a` and `s` through temporary `U+200B` prefixes to support vowel-E reordering. The table emits `U+1031` and `U+1084` directly, avoiding invisible temporary characters. The comparator database differs substantially and also uses a temporary `U+200B` on `t`; it was inspected read-only and not used to populate the table.

The grave/backtick prefix, special grave sequences, mark reordering, and context-sensitive backspace/autocorrection rules are deferred. This direct table has no prefix state and cannot implement those rules faithfully. Space and unmapped keys pass through to the application.

## Comparison method and counts

The checked-in `dev/tools/shn_fixture.py` fixture uses explicit hexadecimal code points transcribed from the fixed one-key rules in OU-Shan.kms, independently of the table's glyph rows. It removes the two temporary `U+200B` prefixes from `a` and `s`, applies the requested Shan digits `U+1090`–`U+1099` on `0`–`9`, assumes US key positions, treats Space as pass-through, and excludes the grave state trigger. `test-western-pwo-ibus.py --layout shn` compares every compiled database row against it, then exercises normal and shifted keys in a private Xvfb/IBus session. Shifted letters use uppercase keysyms and shifted punctuation uses its actual symbol keysym, both with `SHIFT_MASK`. This tests engine events, not physical XKB translation, Caps Lock, AltGr or a desktop client.

Verified counts:

- KMS: 97 Unicode direct-rule occurrences, 93 unique bindings, 4 identical duplicates. All 93 agree with the fixture after the two deliberate prefix omissions and the ten Shan-digit overrides. The literal Space rule adds a 94th fixture binding. There is one multi-code-point output, Shift+F.
- XKB: 94 Normal/Shift positions, 93 shared direct bindings, 80 exact matches and 13 differences: F, H, K, and the digit row `0`–`9`. Grave is excluded from the direct fixture; Space is inherited by XKB.
- Comparator DB: 203 rows, 76 unique single-key bindings, 64 exact matches and 12 differences: H (emits U+1037 there), t (emits U+200B U+1022), and the ten intentional digit overrides. There are 18 fixture-only keys including Space. Its other 127 rows are outside the single-key comparison.
- Private runtime: 93/93 database rows exact, 93/93 mapped presses commit exact output; Space and grave pass through; 95/95 releases are unhandled with no commits. All 95 printable ASCII presses and releases are exercised.
- Layout: generated PNG is 1600 by 1380 with the title **Shan Standard**; the renderer validates all 94 keycap labels plus the Shift+F detail against the table. Visual image review was unavailable in this session.

## Standalone XKB port

The repository also ships `scripts/shn/xkb/shn`, a standalone layout ported from the system xkb-config `mm(shn)` variant. It keeps the system letter and Shift mappings and changes the digit row to Shan digits U+1090-U+1099, matching the IBus table. `dev/xkb/symbols/shn` links to it, and `dev/tools/audit-108.py` includes `shn` alongside the four Karen and Pa'O layouts.

Because the source is the system `mm(shn)` variant rather than Ours-Uni-Team's `OU-Shan.kms`, three Shift keys differ from the IBus table: XKB Shift+F is U+1082 (IBus U+1082 U+103A), Shift+H is U+1037 (IBus U+1036), and Shift+K is U+1012 (IBus U+A9E6). These differences are deliberate and recorded in the audit exports.

## Reproduce

Run from the repository root on `main`. Requires Python 3.10+, system Python with GI/IBus, ibus-table, Xvfb, xauth, and dbus-run-session; rendering additionally needs Inkscape and Noto Sans Myanmar.

```sh
/usr/bin/python3 dev/tools/test-western-pwo-ibus.py --layout shn
/usr/bin/python3 dev/tools/test-shan-installer.py
/usr/bin/python3 dev/tools/render-western-pwo-ibus.py --layout shn
```

For a read-only source comparison, supply local copies matching the hashes above:

```sh
/usr/bin/python3 dev/tools/compare-shn-sources.py /path/to/OU-Shan.kms /usr/share/X11/xkb/symbols/mm /path/to/shn-standard.db
```

The runtime test creates temporary HOME/XDG directories, a private display and session bus, and a uniquely named engine database. It does not install anything or connect to the live desktop. The comparator opens SQLite with `mode=ro`.

The shared CLI and Zenity IBus menus offer `shn` as the sixth keyboard, and `installers/install-specific.sh` accepts `shan` or `shn`. The staging test covers real database compilation, metadata and all 93 mappings, numbered and named selection, mixed selection, cancellation, unsupported XKB selection, compiler failure and the existing fifth contextual choice. Research, the guide, preview and supporting tools are included with the runtime on `main`. Native-speaker review, live application testing and faithful contextual behavior remain future work.
