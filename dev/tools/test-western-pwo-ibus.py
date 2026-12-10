#!/usr/bin/python3
"""Run with /usr/bin/python3 dev/tools/test-western-pwo-ibus.py [--layout pwo|ksw|kjp|shn].

Requires ibus-table (engine and createdb), python3-gi with IBus 1.0,
xvfb-run, xauth and dbus-run-session. Tests keysyms, not physical XKB events
or contextual KeyMagic rewrite rules. Nothing is installed.
"""

import argparse
import os
from pathlib import Path
import re
import sqlite3
import subprocess
import sys
import tempfile
import time


KAREN = Path(__file__).resolve().parents[2] / 'scripts/karen'
LAYOUTS = {'pwo': ('western-pwo', 'Western-Pwo_pwo'),
           'ksw': ('sgaw', 'Sgaw-Kawthoolei_ksw'),
           'kjp': ('eastern-pwo', 'Eastern-Pwo_kjp')}
OEM = {'MINUS': '-_', 'PLUS': '=+', '4': '[{', '6': ']}', '1': ';:',
       '7': "'\"", 'COMMA': ',<', 'PERIOD': '.>', '2': '/?', '5': '\\|'}


def fixed_rules(kms):
    rules = {}
    for n, line in enumerate(kms.read_text(encoding='utf-8').splitlines(), 1):
        line = line.partition('//')[0].strip()
        if not line.startswith('<'):
            continue
        line = re.sub(r'^<VK_SHIFT & (VK_\w+)>', r'<\1 & VK_SHIFT>', line)
        match = re.fullmatch(r'<VK_(\w+)( & VK_SHIFT)?>\s*=>\s*'
                             r'(U[0-9A-F]+(?:\s*\+\s*U[0-9A-F]+)*)', line)
        if not match:
            raise ValueError(f'{kms}:{n}: unsupported key rule: {line}')
        vk, shift, output = match.groups()
        if vk.startswith('OEM_'):
            key = OEM[vk[4:]][bool(shift)]
        elif vk == 'SPACE' and not shift:
            key = ' '
        elif re.fullmatch('KEY_[A-Z0-9]', vk):
            key = vk[-1].lower()
            if shift:
                key = ')!@#$%^&*('[int(key)] if key.isdigit() else key.upper()
        else:
            raise ValueError(f'{kms}:{n}: unknown virtual key {vk}')
        if key in rules:
            raise ValueError(f'{kms}:{n}: duplicate input {key!r}')
        rules[key] = (bool(shift), ''.join(chr(int(u, 16)) for u in
                                           re.findall(r'U([0-9A-F]+)', output)))
    return rules


def exercise(layout):
    import gi
    gi.require_version('IBus', '1.0')
    from gi.repository import GLib, IBus

    if layout == 'shn':
        import runpy
        fixture = Path(__file__).with_name('shn_fixture.py')
        rules = runpy.run_path(str(fixture))['fixed_outputs']()
        table = KAREN.parent / 'shn/ibus-table/shan-standard.txt'
    else:
        folder, source = LAYOUTS[layout]
        directory = KAREN / folder
        rules = fixed_rules(directory / 'keymagic' / (source + '.kms'))
        table = directory / 'ibus-table' / (folder + '-karen.txt')
    if rules.get(' ') != (False, ' ') or (layout in ('pwo', 'kjp') and not {'#', '='} <= rules.keys()):
        raise ValueError('Missing required fixed KMS bindings')
    if layout == 'kjp':
        for key, expected in {'Y': '\u101b', '&': '\u0026', 'P': '\u100f', 'R': '\u105f'}.items():
            if rules.get(key) != (True, expected):
                raise ValueError(f'Eastern Pwo shifted {key!r} must emit U+{ord(expected):04X}')
    # A unique engine name prevents a system-installed table shadowing this DB.
    db = Path.cwd() / (Path.cwd().name + '.db')
    subprocess.run(['ibus-table-createdb', '-n', db, '-s', table], check=True)
    with sqlite3.connect(db) as conn:
        rows = conn.execute('SELECT tabkeys, phrase FROM phrases').fetchall()
    failures = []
    extra_keys = {k for k, _ in rows} - (rules.keys() - {' '})
    if extra_keys:
        failures.append(f'DB unexpected inputs: {sorted(extra_keys)!r}')
    matching_rows = 0
    for key, (_, expected) in rules.items():
        if key == ' ':
            continue
        phrases = [p for k, p in rows if k == key]
        if phrases == [expected]:
            matching_rows += 1
        else:
            failures.append(f'DB {key!r}: expected {[expected]!a}, got {phrases!a}')

    # XML discovery and the runtime factory use different BYO directories.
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
        ic = bus.create_input_context(layout + '-regression')
        commits = []
        ic.connect('commit-text', lambda _, text: commits.append(text.get_text()))
        ic.set_capabilities(IBus.Capabilite.FOCUS | IBus.Capabilite.PREEDIT_TEXT)
        ic.focus_in()
        name = 'table:' + db.stem
        if not bus.set_global_engine(name) or ic.get_engine().get_name() != name:
            raise RuntimeError(f'Failed to activate {name}')

        passed_through = []
        matching_commits = 0
        clean_releases = 0
        for code in range(32, 127):
            key = chr(code)
            shift, expected = rules.get(key, (key in '~!@#$%^&*()_+{}|:"<>?', None))
            state = int(IBus.ModifierType.SHIFT_MASK) if shift else 0
            for release in (False, True):
                commits.clear()
                if release:
                    state |= int(IBus.ModifierType.RELEASE_MASK)
                handled = ic.process_key_event(ord(key), 0, state)
                # Round-trip on the same context before draining queued signals.
                ic.get_engine()
                dispatch()
                if release:
                    if handled or commits:
                        failures.append(f'release {key!r}: handled={handled}, commits={commits!r}')
                    else:
                        clean_releases += 1
                elif expected is None or key == ' ':
                    if handled or commits:
                        failures.append(f'press {key!r}: expected passthrough, '
                                        f'handled={handled}, commits={commits!a}')
                    else:
                        passed_through.append(key)
                elif not handled or commits != [expected]:
                    failures.append(f'press {key!r}: expected {expected!a}, '
                                    f'handled={handled}, commits={commits!a}')
                else:
                    matching_commits += 1
        if failures:
            print('\n'.join(failures))
        print(f'{"FAIL" if failures else "PASS"}: {len(rules)} KMS keys, {len(rows)} DB rows '
              f'({matching_rows} exact), {matching_commits} exact press commits, '
              f'passthrough={passed_through!r}, {clean_releases}/95 clean releases')
        if failures:
            raise SystemExit(1)
    finally:
        daemon.terminate()
        daemon.wait(timeout=5)


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--layout', choices=[*LAYOUTS, 'shn'], default='pwo')
    layout = parser.parse_args().layout
    with tempfile.TemporaryDirectory(prefix=layout + '-test-') as tmp:
        env = {'PATH': '/usr/bin:/bin', 'LC_ALL': 'C.UTF-8', 'TMPDIR': tmp,
               'GSETTINGS_BACKEND': 'memory', 'NO_AT_BRIDGE': '1'}
        for var in ('HOME', 'XDG_CONFIG_HOME', 'XDG_DATA_HOME', 'XDG_CACHE_HOME',
                    'XDG_STATE_HOME', 'XDG_RUNTIME_DIR'):
            directory = Path(tmp) / var.lower()
            directory.mkdir(mode=0o700)
            env[var] = str(directory)
        run = subprocess.run(['xvfb-run', '-a', 'dbus-run-session', '--', '/usr/bin/python3',
                              '-c', 'import runpy,sys; runpy.run_path(sys.argv[1])["exercise"](sys.argv[2])',
                              Path(__file__).resolve(), layout], cwd=tmp, env=env,
                             capture_output=True, text=True, timeout=90)
        print(run.stdout, end='')
        if run.returncode and not run.stdout.startswith(('DB ', 'press ', 'release ')):
            sys.stderr.write(run.stderr)
        sys.exit(run.returncode)
