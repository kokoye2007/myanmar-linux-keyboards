# Developer Guide

## Choose the source

Work from the `myanmar-linux-keyboards` repository root, not the enclosing keyboard collection. The standalone installer ships these four files:

| Layout | Runtime source |
| --- | --- |
| Eastern Pwo Karen | [`kjp`](../scripts/karen/eastern-pwo/xkb/kjp) |
| Sgaw Karen / Kawthoolei | [`ksw`](../scripts/karen/sgaw/xkb/ksw) |
| Western Pwo Karen | [`pwo`](../scripts/karen/western-pwo/xkb/pwo) |
| Pa'O | [`blk`](../scripts/karen/pa-o/xkb/blk) |

Scope a mapping fix to the affected language's `xkb/<code>` file. The [legacy `mm` bundle](../scripts/karen/xkb/mm-karen-layouts), `*-layout` files, `ibus-table/` definitions and `keymagic/` rules are not inputs to the standalone installer. Change them only when that input method is in scope. For an installation change, start with the [shared XKB installer functions](../installers/xkb/lib-xkb-common.sh) used by the [CLI](../installers/xkb/install-standalone-xkb.sh) and [Zenity frontend](../installers/xkb/install-standalone-xkb-gui.sh).

## Verify a mapping on `dev`

1. Identify the physical key, modifier and expected Unicode code point. For example, standalone Eastern Pwo `<AD10>` must retain U+1005 on level 1 and produce U+100F on Shift; legacy `mm(kjp)` deliberately differs.
2. From the **`dev` worktree root**, run `python3 dev/tools/audit-108.py --check`. It compiles all four layouts through `dev/xkb/symbols/` and compares the two [audit exports](https://github.com/kokoye2007/myanmar-linux-keyboards/tree/dev/dev/audit). It needs Python 3.10+, libxkbcommon and system XKB data, not a running desktop.
3. For an intentional output change, run `python3 dev/tools/audit-108.py` on `dev` to regenerate the exports. Inspect the affected rows in `positions.tsv` and the direct-stroke coverage in `reachability.tsv`, then rerun `--check`. Update the affected [keyboard preview](https://github.com/kokoye2007/myanmar-linux-keyboards/tree/dev/dev/keyboards) and have a language reviewer confirm the mapping.
4. Promote only the reviewed runtime files and relevant installer or documentation changes to `main`. Keep `dev/tools/`, `dev/xkb/`, audit exports and preview assets on `dev`; the audit command is not available in a `main` checkout.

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

## Western Pwo IBus resources

For the mapping comparison and verified limitations, see [Western Pwo IBus research](../.knowledge/western-pwo/IBUS.md). Per-language research is organized under `.knowledge/<language>/`. For end users, see the [typing guide](../dev/keyboards/ibus/pwo/README.md). From the repository root:

```sh
/usr/bin/python3 dev/tools/test-western-pwo-ibus.py
/usr/bin/python3 dev/tools/test-western-pwo-context-ibus.py
python3 dev/tools/render-western-pwo-ibus.py
```
