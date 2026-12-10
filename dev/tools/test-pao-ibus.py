#!/usr/bin/python3
"""Test the Pa'O table in a private IBus session.

Run from any directory with /usr/bin/python3 dev/tools/test-pao-ibus.py.
Needs ibus-table (including createdb), python3-gi, Xvfb, xauth and dbus-run-
session. Nothing is installed. Expectations come from the committed XKB map
with documented PaOStandard direct-output overrides. Slash and question mark
are intentional passthrough. The optional KeyMagic probe checks isolated presses.
Append
--keymagic /path/to/PaOStandard.kms /path/to/kms2km2 /path/to/libkeymagic_core.so
to compare isolated presses (not contextual rewrites or Alt digits).
"""

import argparse
import ctypes as C
import os
from pathlib import Path
import re
import sqlite3
import subprocess
import sys
import tempfile
import time


ROOT = Path(__file__).resolve().parents[2]
TABLE = ROOT / 'scripts/karen/pa-o/ibus-table/pao-karen.txt'
LAYOUT = ROOT / 'scripts/karen/pa-o/xkb/blk'
US_KEYS = {
    'TLDE': '`~', 'AE01': '1!', 'AE02': '2@', 'AE03': '3#', 'AE04': '4$',
    'AE05': '5%', 'AE06': '6^', 'AE07': '7&', 'AE08': '8*', 'AE09': '9(',
    'AE10': '0)', 'AE11': '-_', 'AE12': '=+', 'AD01': 'qQ', 'AD02': 'wW',
    'AD03': 'eE', 'AD04': 'rR', 'AD05': 'tT', 'AD06': 'yY', 'AD07': 'uU',
    'AD08': 'iI', 'AD09': 'oO', 'AD10': 'pP', 'AD11': '[{', 'AD12': ']}',
    'BKSL': '\\|', 'AC01': 'aA', 'AC02': 'sS', 'AC03': 'dD', 'AC04': 'fF',
    'AC05': 'gG', 'AC06': 'hH', 'AC07': 'jJ', 'AC08': 'kK', 'AC09': 'lL',
    'AC10': ';:', 'AC11': "'\"", 'AB01': 'zZ', 'AB02': 'xX', 'AB03': 'cC',
    'AB04': 'vV', 'AB05': 'bB', 'AB06': 'nN', 'AB07': 'mM', 'AB08': ',<',
    'AB09': '.>', 'AB10': '/?',
}


def fixed_expectations():
    """Read the direct-output oracle: XKB levels plus documented KMS overrides."""
    source = subprocess.check_output(['git', 'show', 'HEAD:' + str(LAYOUT.relative_to(ROOT))],
                                     cwd=ROOT, text=True)
    names = dict(asterisk='*', slash='/', question='?', equal='=', plus='+',
                 underscore='_', apostrophe="'", quotedbl='"', parenleft='(', parenright=')')
    rules = {' ': (False, None)}
    for code, plain, shifted in re.findall(r'key <(\w+)>\s*\{\s*\[\s*(\w+),\s*(\w+)', source):
        if code == 'SPCE':
            continue
        for level, symbol in enumerate((plain, shifted)):
            value = chr(int(symbol[1:], 16)) if symbol.startswith('U') else names[symbol]
            rules[US_KEYS[code][level]] = (bool(level), value)
    if set(rules) != set(map(chr, range(32, 127))):
        raise ValueError('Incomplete printable XKB oracle')
    rules.update({
        'R': (True, '\u104e\u1004\u103a\u1038'),
        'a': (False, '\u1031'),
        'm': (False, '\u102c'),
        ':': (True, '\u1002'),
        'F': (True, '\u1039'),
        'J': (True, '\u1032'),
        '/': (False, None),
        '?': (True, None),
    })
    return rules


def keymagic_outputs(kms, compiler, library):
    km2 = Path.cwd() / 'pao.km2'
    subprocess.run([compiler, kms, km2], check=True)
    lib = C.CDLL(library)
    ptr, num = C.c_void_p, C.c_int

    class Output(C.Structure):
        _fields_ = [('action', num), ('text', ptr), ('deleted', num),
                    ('composition', ptr), ('processed', num)]

    lib.keymagic_engine_new.restype = ptr
    lib.keymagic_engine_load_keyboard.argtypes = [ptr, C.c_char_p]
    lib.keymagic_engine_reset.argtypes = [ptr]
    lib.keymagic_engine_process_key_test_win.argtypes = [ptr, num, C.c_char, num, num,
                                                         num, num, C.POINTER(Output)]
    lib.keymagic_free_string.argtypes = [ptr]
    lib.keymagic_free_string.restype = None
    lib.keymagic_engine_free.argtypes = [ptr]
    lib.keymagic_engine_free.restype = None
    engine = lib.keymagic_engine_new()
    result = {}
    try:
        if lib.keymagic_engine_load_keyboard(engine, bytes(km2)):
            raise ValueError('Failed to load freshly compiled PaO keyboard')
        oem = {'AC10': 0xba, 'AE12': 0xbb, 'AB08': 0xbc, 'AE11': 0xbd,
               'AB09': 0xbe, 'AB10': 0xbf, 'TLDE': 0xc0, 'AD11': 0xdb,
               'BKSL': 0xdc, 'AD12': 0xdd, 'AC11': 0xde}
        for code, levels in US_KEYS.items():
            vk = oem.get(code, ord(levels[0].upper()))
            for shift, key in enumerate(levels):
                lib.keymagic_engine_reset(engine)
                out = Output()
                if lib.keymagic_engine_process_key_test_win(engine, vk, key.encode(), shift,
                                                            0, 0, 0, C.byref(out)):
                    raise RuntimeError(f'KeyMagic failed on {key!r}')
                try:
                    if out.deleted or out.action not in (0, 1):
                        raise RuntimeError(f'Unexpected isolated KeyMagic action on {key!r}')
                    result[key] = (bool(out.processed),
                                   [C.string_at(out.text).decode()] if out.text else [])
                finally:
                    lib.keymagic_free_string(out.text)
                    lib.keymagic_free_string(out.composition)
        lib.keymagic_engine_reset(engine)
        out = Output()
        lib.keymagic_engine_process_key_test_win(engine, 0x20, b' ', 0, 0, 0, 0,
                                                 C.byref(out))
        result[' '] = (bool(out.processed), [C.string_at(out.text).decode()] if out.text else [])
        lib.keymagic_free_string(out.text)
        lib.keymagic_free_string(out.composition)
    finally:
        lib.keymagic_engine_free(engine)
    return result


def exercise(*keymagic):
    import gi
    gi.require_version('IBus', '1.0')
    from gi.repository import GLib, IBus

    rules = fixed_expectations()
    km = keymagic_outputs(*keymagic) if keymagic else {}
    if not TABLE.is_file():
        raise FileNotFoundError(f'PaO table not found: {TABLE}')
    db = Path.cwd() / (Path.cwd().name + '.db')
    subprocess.run(['ibus-table-createdb', '-n', str(db), '-s', str(TABLE)], check=True)
    with sqlite3.connect(db) as conn:
        rows = conn.execute('SELECT tabkeys, phrase FROM phrases').fetchall()
    failures = []
    table_rows = {}
    source = TABLE.read_text(encoding='utf-8')
    data = source.split('BEGIN_TABLE\n', 1)[1].split('END_TABLE', 1)[0]
    for line in data.splitlines():
        if not line or line.startswith('###'):
            continue
        key, phrase, _ = line.split('\t')
        if key in table_rows:
            failures.append(f'Table duplicate input: {key!r}')
        table_rows[key] = phrase
    expected_rows = {key: expected for key, (_, expected) in rules.items() if expected is not None}
    if table_rows != expected_rows:
        failures.append('Literal table rows differ from the independent direct-output oracle')
    db_by_key = {}
    for key, phrase in rows:
        db_by_key.setdefault(key, []).append(phrase)
    for key, expected in expected_rows.items():
        if db_by_key.get(key) != [expected]:
            failures.append(f'DB {key!r}: expected {[expected]!a}, got {db_by_key.get(key)!a}')
    extras = set(db_by_key) - expected_rows.keys()
    if extras:
        failures.append(f'DB unexpected inputs: {sorted(extras)!r}')

    for directory in (Path(os.environ['XDG_DATA_HOME']) / 'ibus-table/byo-tables',
                      Path.home() / '.ibus/byo-tables'):
        directory.mkdir(parents=True)
        (directory / db.name).symlink_to(db)

    daemon = subprocess.Popen(['ibus-daemon', '--panel=disable', '--config=disable',
                               '--emoji-extension=disable', '--cache=none'])
    try:
        IBus.init()
        bus = IBus.Bus()
        context = GLib.MainContext.default()

        def dispatch():
            while context.pending():
                context.iteration(False)

        deadline = time.monotonic() + 10
        while not bus.is_connected():
            if daemon.poll() is not None or time.monotonic() >= deadline:
                raise RuntimeError('Private IBus daemon did not become ready')
            time.sleep(0.02)
            dispatch()
        ic = bus.create_input_context('pao-regression')
        commits = []
        ic.connect('commit-text', lambda _, text: commits.append(text.get_text()))
        ic.set_capabilities(IBus.Capabilite.FOCUS | IBus.Capabilite.PREEDIT_TEXT)
        ic.focus_in()
        name = 'table:' + db.stem
        if not bus.set_global_engine(name) or ic.get_engine().get_name() != name:
            raise RuntimeError(f'Failed to activate {name}')

        exact = passthrough = release_count = km_diffs = text_diffs = 0
        probed = 0
        for key, (shift, expected) in sorted(rules.items()):
            if km:
                raw = [] if key in '/?' else [expected if expected is not None else key]
                if key == 'a':
                    raw = ['\u200a\u1031']
                if km[key] != (True, raw):
                    failures.append(f'KMS {key!r}: expected isolated output {raw!a}, got {km[key]!a}')
            keyval = ord(key)
            for release in (False, True):
                commits.clear()
                state = int(IBus.ModifierType.SHIFT_MASK) if shift else 0
                if release:
                    state |= int(IBus.ModifierType.RELEASE_MASK)
                handled = ic.process_key_event(keyval, 0, state)
                ic.get_engine()
                dispatch()
                if km and not release and km[key] != (handled, commits):
                    km_handled, km_text = km[key]
                    km_diffs += 1
                    text_diffs += (''.join(km_text) if km_handled else key) != (
                        ''.join(commits) if handled else key)
                    print(f'{key!r}: KMS handled={km_handled} inserts={km_text!a}; '
                          f'IBus handled={handled} commits={commits!a}')
                if release:
                    if handled or commits:
                        failures.append(f'release {key!r}: handled={handled}, commits={commits!r}')
                    else:
                        release_count += 1
                elif expected is None:
                    if handled or commits:
                        failures.append(f'press {key!r}: expected passthrough, handled={handled}, commits={commits!a}')
                    else:
                        passthrough += 1
                elif not handled or commits != [expected]:
                    failures.append(f'press {key!r}: expected {expected!a}, handled={handled}, commits={commits!a}')
                else:
                    exact += 1
                if not release:
                    probed += 1
        if failures:
            print('\n'.join(failures))
        if km:
            print(f'KeyMagic: {95-km_diffs}/95 exact events, {95-text_diffs}/95 equal text outputs')
        print(f'{"FAIL" if failures else "PASS"}: {len(rules) - 1} normal/shift levels + space, '
              f'{len(table_rows)} literal table rows, {len(rows)} DB rows, '
              f'{exact}/{len(expected_rows)} exact fixed commits, {passthrough} passthrough presses, '
              f'{release_count}/{probed} clean releases')
        if failures:
            raise SystemExit(1)
    finally:
        daemon.terminate()
        daemon.wait(timeout=5)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--keymagic', nargs=3, type=Path, metavar=('KMS', 'COMPILER', 'LIBRARY'))
    tools = [path.resolve() for path in parser.parse_args().keymagic or []]
    with tempfile.TemporaryDirectory(prefix='pao-ibus-test-') as tmp:
        env = {'PATH': '/usr/bin:/bin', 'LC_ALL': 'C.UTF-8', 'TMPDIR': tmp,
               'GSETTINGS_BACKEND': 'memory', 'NO_AT_BRIDGE': '1'}
        for var in ('HOME', 'XDG_CONFIG_HOME', 'XDG_DATA_HOME', 'XDG_CACHE_HOME',
                    'XDG_STATE_HOME', 'XDG_RUNTIME_DIR'):
            directory = Path(tmp) / var.lower()
            directory.mkdir(mode=0o700)
            env[var] = str(directory)
        command = ['xvfb-run', '-a', 'dbus-run-session', '--', '/usr/bin/python3',
                   '-c', 'import runpy,sys; runpy.run_path(sys.argv[1])["exercise"](*sys.argv[2:])',
                   str(Path(__file__).resolve()), *tools]
        run = subprocess.run(command, cwd=tmp, env=env, capture_output=True,
                             text=True, timeout=90)
        print(run.stdout, end='')
        if run.returncode and 'FAIL:' not in run.stdout:
            sys.stderr.write(run.stderr)
        return run.returncode


if __name__ == '__main__':
    sys.exit(main())
