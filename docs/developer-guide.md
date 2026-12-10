# Developer Guide

## Choose the source

Work from the `myanmar-linux-keyboards` repository root, not the enclosing keyboard collection. The standalone installer ships these five files:

| Layout | Runtime source |
| --- | --- |
| Eastern Pwo Karen | [`kjp`](../scripts/karen/eastern-pwo/xkb/kjp) |
| Sgaw Karen / Kawthoolei | [`ksw`](../scripts/karen/sgaw/xkb/ksw) |
| Western Pwo Karen | [`pwo`](../scripts/karen/western-pwo/xkb/pwo) |
| Pa'O | [`blk`](../scripts/karen/pa-o/xkb/blk) |
| Shan Standard | [`shn`](../scripts/shn/xkb/shn) |

Scope a mapping fix to the affected language's `xkb/<code>` file. `ibus-table/` definitions and `keymagic/` rules serve separate input methods. For an installation change, start with the [shared XKB installer functions](../installers/xkb/lib-xkb-common.sh) used by the [CLI](../installers/xkb/install-standalone-xkb.sh) and [Zenity frontend](../installers/xkb/install-standalone-xkb-gui.sh).

## Verify a mapping

1. Identify the physical key, modifier and expected Unicode code point. For example, standalone Eastern Pwo `<AD10>` must retain U+1005 on level 1 and produce U+100F on Shift.
2. From the repository root, run `python3 dev/tools/audit-108.py --check`. It compiles all five layouts through `dev/xkb/symbols/` and compares the two [audit exports](../dev/audit). It needs Python 3.10+, libxkbcommon and system XKB data, not a running desktop.
3. For an intentional output change, run `python3 dev/tools/audit-108.py` to regenerate the exports. Inspect the affected rows in `positions.tsv` and the direct-stroke coverage in `reachability.tsv`, then rerun `--check`. Update the affected [keyboard preview](../dev/keyboards) and have a language reviewer confirm the mapping.
4. Reviewed runtime files and installer or documentation changes are promoted to `main`, which also carries the language guides, previews, `dev/xkb/` aliases, audit exports, knowledge notes and supporting tools. Keep experimental work on `dev` until it has been reviewed.

## Check the installer on `main`

Run this Bash smoke test from the repository root. `DESTDIR` stages the layout files without root privileges or changes to desktop settings. `cmp` checks the installed bytes, not just the filenames.

```bash
(
  set -eu
  export DESTDIR="$(mktemp -d)"
  trap 'rmdir "$DESTDIR/usr/share/X11/xkb/symbols" "$DESTDIR/usr/share/X11/xkb" "$DESTDIR/usr/share/X11" "$DESTDIR/usr/share" "$DESTDIR/usr" "$DESTDIR"' EXIT
  installer=./installers/xkb/install-standalone-xkb.sh
  "$installer" --all --no-interactive
  symbols="$DESTDIR/usr/share/X11/xkb/symbols"
  for source in scripts/karen/{eastern-pwo/xkb/kjp,sgaw/xkb/ksw,western-pwo/xkb/pwo,pa-o/xkb/blk}; do
    cmp "$source" "$symbols/${source##*/}"
  done
  "$installer" --uninstall
  for code in kjp ksw pwo blk; do test ! -e "$symbols/$code"; done
)
```

Staging does not test font rendering or desktop switching. For a live check, install the affected layout in a test session and try the [user guide examples](user-guide.md). Record user-visible changes in the [changelog](../CHANGELOG.md) under **Unreleased** and unresolved decisions in [TODO](../TODO.md). See [CONTRIBUTING.md](../CONTRIBUTING.md) for new-language requirements.

## Shan Standard IBus on `main`

The [Shan table](../scripts/shn/ibus-table/shan-standard.txt) is offered as `shn` in the CLI and Zenity IBus menus. In the terminal, choose `2`, then `6`, `shn`, or `Shan Standard`; the language installer accepts `shan` and `shn`. Its [typing guide](../dev/keyboards/ibus/shn/README.md), [preview](../dev/keyboards/ibus/shn/layout.png), [knowledge index](../.knowledge/_index.yaml), source comparison and tests are included in this branch.

Run these from the repository root. The installer suite needs Python 3.10+ and `ibus-table-createdb`; the private runtime test additionally needs `/usr/bin/python3` with GI/IBus, Xvfb, xauth, and dbus-run-session. Rendering needs Inkscape and Noto Sans Myanmar.

```sh
/usr/bin/python3 dev/tools/test-shan-installer.py
/usr/bin/python3 dev/tools/test-western-pwo-ibus.py --layout shn
/usr/bin/python3 dev/tools/render-western-pwo-ibus.py --layout shn
/usr/bin/python3 dev/tools/render-shan-typing.py
bash installers/tests/test-runtime.sh
```

The staging suite checks CLI codes, menu numbers, names, mixed selections and Zenity arguments using real compiled databases. It checks all 93 mappings and engine metadata and exercises cancellation, compiler failure and the existing Western Pwo contextual choice. The runtime test activates an isolated engine under temporary HOME/XDG directories and a private display and session bus. Neither test changes the active desktop keyboard.

`render-shan-typing.py` captures the GTK typing screenshot used in the guide. It asserts the committed text before writing the image, so a failing mapping does not produce a misleading screenshot.
