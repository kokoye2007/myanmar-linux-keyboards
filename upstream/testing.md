# Testing an XKB layout locally

Test in three layers: compile the symbols alone, compile a full keymap, then
type in a real client. Keep a stock layout working so you can always switch back.

## 1. Compile a single symbols file

`xkbcomp` resolves includes through a `symbols/` directory, so keep the file there
and point `-I` at its parent:

```sh
mkdir -p work/symbols && cp symbols/shn work/symbols/
xkbcomp -w 10 -xkb -Iwork -I/usr/share/X11/xkb work/symbols/shn /tmp/shn.xkb
```

Exit status 0 and no `Error:` lines means the symbols parse. `-w 10` fails on
warnings while developing. A frequent failure is `Can't find file "shn" for
symbols include` — it means `shn` is not under an include root's `symbols/` dir.

## 2. Compile a full keymap and inspect keys

Build a keymap that includes the variant, then print resolved keysyms:

```sh
cat > work/shn.map <<'EOF'
xkb_keymap {
  xkb_keycodes { include "evdev+aliases(qwerty)" };
  xkb_types    { include "complete" };
  xkb_compat   { include "complete" };
  xkb_symbols  { include "pc+shn(default)+inet(evdev)" };
};
EOF

# -xkb dumps text; grep the sampled keys
xkbcomp -xkb -Iwork -I/usr/share/X11/xkb work/shn.map work/out.xkb
grep -A3 'key <AE01>\|key <AC04>\|key <AC08>' work/out.xkb
```

Expected, verified on this repo:

```text
key <AE01> { [ U1091, exclam ] };                      # 1 -> Shan digit 1
symbols[Group1]= [ U103A, U1082, f, F ]                # F: asat / medial wa
symbols[Group1]= [ U102F, U1012, k, K ]                # K: U / kha
```

This catches wrong key names and missing levels before you install anything.
Without `-xkb`, `xkbcomp` writes a binary keymap and `grep` reports it as a
binary file.

## 3. Load it in an X session

Use a private X server so the desktop is untouched:

```sh
Xvfb :99 -screen 0 1024x768x24 &
DISPLAY=:99 setxkbmap -layout shn
DISPLAY=:99 xkbcomp -xkb :99 -        # dump the active keymap
DISPLAY=:99 xdotool type '1234567890'  # inspect what a client receives
```

Or test a variant in place, then revert:

```sh
setxkbmap -layout mm -variant shan-standard
setxkbmap -layout us            # revert
```

Wayland compositors ignore `setxkbmap`; test there with the desktop's own input
settings.

## 4. Run the repository audit

The project's own audit compiles all shipped layouts through `dev/xkb/symbols`
and diffs resolved output against checked-in exports:

```sh
python3 dev/tools/audit-108.py --check   # fails if output drifted
python3 dev/tools/audit-108.py           # regenerate dev/audit/*.tsv
```

Inspect `dev/audit/positions.tsv` for `shn` rows and `reachability.tsv` for text
coverage. Both files are committed, so `--check` is the regression test.

## 5. Regenerate registry files if you edited `.xml.in`

After changing `rules/base.xml.in`, rebuild `base.lst` and `evdev.*`:

```sh
cd rules
perl xml2lst.pl < base.xml.in > base.lst
HDR=./HDR ./merge.sh evdev $(grep -o 'evdev[^ ]*\.part' Makefile.am)
cp base.xml.in evdev.xml.in ; cp evdev.xml.in evdev.xml
```

Prefer running the upstream build (`meson setup build && meson compile -C build`)
when working inside a real checkout; the snippets above are for a quick local
loop.

## 6. Test the real text output

Resolved keysyms are necessary but not sufficient. Type into a GTK and a Qt
application and confirm the Unicode code points, not just the glyph:

```sh
DISPLAY=:99 xdotool type --delay 120 '1234567890'
# Copy from the app and check: python3 -c 'print([hex(ord(c)) for c in "...")]'
```

Check combining marks render next to a consonant, and that Space and Shift+Space
behave (our layout makes Shift+Space empty with `VoidSymbol`).

## Reporting results

Record: xkeyboard-config version, distro, X11 vs Wayland, the code points typed
for each digit, and any warning from `xkbcomp`. Paste the `xkbcomp` warning text
in the upstream issue if compilation is not clean.
