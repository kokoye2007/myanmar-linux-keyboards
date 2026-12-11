#!/usr/bin/env bash
set -euo pipefail
repo=$(realpath -- "$(dirname -- "$0")/../..")
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
export DESTDIR="$tmp/staged root" PATH="$tmp/bin:$PATH" CALLS="$tmp/forbidden"
mkdir -p "$tmp/bin" "$tmp/temp files"
export TMPDIR="$tmp/temp files"
for cmd in pkexec sudo ibus ibus-daemon pkill gsettings setxkbmap; do
    # shellcheck disable=SC2016 # CALLS is expanded by the stub.
    printf '#!/bin/sh\ntouch "$CALLS"\nexit 99\n' > "$tmp/bin/$cmd"
done
cat > "$tmp/bin/zenity" <<'STUB'
#!/usr/bin/env bash
case " $* " in
    *' --info '*|*' --error '*) exit 0 ;;
esac
[[ $1 == --list ]] || exit 2
IFS= read -r answer || exit 1
[[ $answer != cancel ]] || exit 1
printf '%s\n' "$answer"
STUB
chmod +x "$tmp/bin/"*
ln -s "$repo" "$tmp/release tree"
run="$tmp/release tree/run"
for ui in cli gui; do
    args=(); [[ $ui == cli ]] || args=(-g)
    for choice in ibus:blk xkb:kjp xkb:ksw xkb:pwo xkb:blk xkb:shn xkb:ctd xkb:lus ibus:kjp ibus:ksw ibus:pwo ibus:pwo-context ibus:shn ibus:ctd; do
        backend=${choice%:*}; code=${choice#*:}
        rm -rf -- "$DESTDIR"
        printf '%s\n' "$backend" "$code" | "$run" "${args[@]}"
        share=$DESTDIR/usr/share
        if [[ $backend == xkb ]]; then
            expected=("X11/xkb/symbols/$code")
            if [[ $code == ctd ]]; then
                grep -q 'U11AD5' "$share/${expected[0]}"
                grep -q 'Chin (Pau Cin Hau)' "$share/${expected[0]}"
            fi
            if [[ $code == lus ]]; then
                grep -q 'U1E6D' "$share/${expected[0]}"
                grep -q 'U00E2' "$share/${expected[0]}"
                grep -q 'U20B9' "$share/${expected[0]}"
                grep -q 'Mizo' "$share/${expected[0]}"
            fi
            if [[ $code == shn ]]; then
                grep -q 'U1091' "$share/${expected[0]}"
                grep -q 'U1090' "$share/${expected[0]}"
                grep -q 'Shan Standard' "$share/${expected[0]}"
            fi
        elif [[ $code == blk ]]; then
            expected=(ibus-table/tables/pao-karen.db)
            python3 - "$share/${expected[0]}" <<'PY'
import sqlite3
import sys

with sqlite3.connect(sys.argv[1]) as db:
    rows = db.execute('SELECT tabkeys, phrase FROM phrases').fetchall()
    meta = dict(db.execute('SELECT attr, val FROM ime'))
assert len(rows) == len(dict(rows)) == 92
mapping = dict(rows)
assert not set(' /?') & mapping.keys()
for key, value in {'R': '၎င်း', '#': 'ဋ', '2': '၂', 'a': 'ေ', ',': 'ꩻ'}.items():
    assert mapping[key] == value, (key, mapping[key])
assert meta['name'] == "Pa'O" and meta['icon'] == 'ibus-table.png'
PY
        elif [[ $code == shn ]]; then
            expected=(ibus-table/tables/shan-standard.db)
            python3 - "$share/${expected[0]}" "$repo/dev/tools/shn_fixture.py" <<'PY'
import runpy
import sqlite3
import sys

expected = {key: value for key, (_, value) in runpy.run_path(sys.argv[2])['fixed_outputs']().items()
            if key != ' '}
with sqlite3.connect(sys.argv[1]) as db:
    rows = db.execute('SELECT tabkeys, phrase FROM phrases').fetchall()
    meta = dict(db.execute('SELECT attr, val FROM ime'))
assert len(rows) == len(expected) == 93
assert dict(rows) == expected
assert meta['name'] == 'Shan Standard' and meta['languages'] == 'shn' and meta['layout'] == 'us'
PY
        elif [[ $code == ctd ]]; then
            expected=(ibus-table/tables/ctd.db ibus-table/icons/ctd.png)
            python3 - "$share/${expected[0]}" <<'PY'
import sqlite3
import sys

with sqlite3.connect(sys.argv[1]) as db:
    rows = dict(db.execute('SELECT tabkeys, phrase FROM phrases'))
    meta = dict(db.execute('SELECT attr, val FROM ime'))
assert len(rows) == 94, len(rows)
assert rows['a'] == '\U00011AD5' and rows['A'] == '\U00011ADC'
assert rows['p'] == '\U00011AC0' and rows['P'] == '\U00011AD1'
assert meta['name'] == 'Chin (Pau Cin Hau)' and meta['languages'] == 'ctd'
PY
        elif [[ $code == pwo-context ]]; then
            expected=(ibus/component/western-pwo-context.xml ibus-table/icons/pwo.png
                myanmar-linux-keyboards/western-pwo/{ibus-context/western_pwo.py,ibus-table/western-pwo-karen.txt})
            [[ -x $share/${expected[2]} ]]
        else
            case $code in kjp) name=eastern-pwo-karen;; ksw) name=sgaw-karen;; pwo) name=western-pwo-karen;; esac
            expected=("ibus-table/tables/$name.db" "ibus-table/icons/$code.png")
            if [[ $code == kjp ]]; then
                python3 - "$share/${expected[0]}" <<'PY'
import sqlite3
import sys

with sqlite3.connect(sys.argv[1]) as db:
    rows = db.execute('SELECT tabkeys, phrase FROM phrases').fetchall()
assert len(rows) == len(dict(rows)) == 92
for key, value in {'Y': '\u101b', '&': '&', 'P': '\u100f', 'R': '\u105f'}.items():
    assert dict(rows)[key] == value, (key, dict(rows)[key], value)
PY
            elif [[ $code == ksw ]]; then
                python3 - "$share/${expected[0]}" <<'PY'
import sqlite3
import sys

with sqlite3.connect(sys.argv[1]) as db:
    rows = dict(db.execute('SELECT tabkeys, phrase FROM phrases').fetchall())
assert len(rows) == 75
assert rows['n'] == '\u1009'
PY
            fi
        fi
        for file in "${expected[@]}"; do [[ -s $share/$file ]]; done
        [[ $(find "$share" -type f | wc -l) -eq ${#expected[@]} ]]
    done
    rm -rf -- "$DESTDIR"
    if printf 'ibus\nkjp unknown\n' | "$run" "${args[@]}"; then exit 1; fi
    printf 'ibus\ncancel\n' | "$run" "${args[@]}"
    [[ ! -e $DESTDIR ]]
    printf 'xkb\nkjp ksw\n' | "$run" "${args[@]}"
    [[ -s $DESTDIR/usr/share/X11/xkb/symbols/kjp && -s $DESTDIR/usr/share/X11/xkb/symbols/ksw ]]
done
rm -rf -- "$DESTDIR"
printf "1\n1 Pa'O\n" | "$run" > "$tmp/menu"
grep -Fq '1) xkb' "$tmp/menu"
[[ -s $DESTDIR/usr/share/X11/xkb/symbols/kjp && -s $DESTDIR/usr/share/X11/xkb/symbols/blk ]]
rm -rf -- "$DESTDIR"
printf 'IBus input method\nEastern Pwo Karen (direct table) Sgaw Karen (Kawthoolei) 5\n' | "$run" >/dev/null
[[ -s $DESTDIR/usr/share/ibus-table/tables/sgaw-karen.db ]]
[[ -s $DESTDIR/usr/share/ibus-table/tables/eastern-pwo-karen.db && -s $DESTDIR/usr/share/ibus/component/western-pwo-context.xml ]]
rm -rf -- "$DESTDIR"
printf '2\n6 Shan Standard shn\n' | "$run" > "$tmp/menu"
grep -Fq '6) shn' "$tmp/menu"
[[ -s $DESTDIR/usr/share/ibus-table/tables/shan-standard.db ]]
[[ $(find "$DESTDIR" -type f | wc -l) -eq 1 ]]
rm -rf -- "$DESTDIR"
printf '2\n7 Chin (Pau Cin Hau) (direct table)\n' | "$run" > "$tmp/menu"
grep -Fq '7) ctd' "$tmp/menu"
[[ -s $DESTDIR/usr/share/ibus-table/tables/ctd.db ]]
[[ -s $DESTDIR/usr/share/ibus-table/icons/ctd.png ]]
rm -rf -- "$DESTDIR"
if printf '1\n8\n' | "$run"; then exit 1; fi
[[ ! -e $DESTDIR ]]
printf '#!/bin/sh\nexit 1\n' > "$tmp/bin/ibus-table-createdb"
chmod +x "$tmp/bin/ibus-table-createdb"
rm -rf -- "$DESTDIR"
if printf 'ibus\nkjp\n' | "$run" --gui; then exit 1; fi
[[ ! -e $DESTDIR ]]
[[ ! -e $CALLS ]]
printf '%s\n' 'Runtime installer regression passed.'
