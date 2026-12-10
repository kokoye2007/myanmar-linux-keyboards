#!/usr/bin/python3
"""Regression for the opt-in Western Pwo contextual IBus engine.

Run with /usr/bin/python3 dev/tools/test-western-pwo-context-ibus.py on Linux.
Requires IBus 1.0, xvfb-run, xauth and dbus-run-session. All IBus state is
private to this test; it does not install or change the user's live settings.
"""

import importlib.util
from pathlib import Path
import subprocess
import sys
import tempfile
import time


ROOT = Path(__file__).resolve().parents[2]
ENGINE = ROOT / 'scripts/karen/western-pwo/ibus-context/western_pwo.py'
ENGINE_NAME = 'western-pwo-context'

# No fixed key emits U1031. U103E is reachable, but only in multi-mark keys.
REORDER_CASES = (
    ('diacritic u+i', '\u102f\u102d', '\u102d\u102f'),
    ('diacritic uu+i', '\u1030\u102d', '\u102d\u1030'),
    ('medial wa+ya', '\u103d\u103b', '\u103b\u103d'),
    ('medial ha+ya', '\u103e\u103b', '\u103b\u103e'),
    ('medial ha+ra', '\u103e\u103c', '\u103c\u103e'),
    ('medial wa+ra', '\u103d\u103c', '\u103c\u103d'),
    ('e-vowel+ya (fixture only)', '\u1031\u103b', '\u103b\u1031'),
    ('e-vowel+ra (fixture only)', '\u1031\u103c', '\u103c\u1031'),
    ('e-vowel+wa (fixture only)', '\u1031\u103d', '\u103d\u1031'),
    ('e-vowel+ha (fixture only)', '\u1031\u103e', '\u103e\u1031'),
    ('identity 1037+1069', '\u1037\u1069', '\u1037\u1069'),
    ('identity 1037+106a', '\u1037\u106a', '\u1037\u106a'),
    ('identity 1069+103a', '\u1069\u103a', '\u1069\u103a'),
    ('identity 106a+103a', '\u106a\u103a', '\u106a\u103a'),
    ('identity 106b+103a', '\u106b\u103a', '\u106b\u103a'),
    ('identity 106c+103a', '\u106c\u103a', '\u106c\u103a'),
    ('identity 106d+103a', '\u106d\u103a', '\u106d\u103a'),
    ('identity wa+ha', '\u103d\u103e', '\u103d\u103e'),
    ('identity ra+wa+ha', '\u101b\u103d\u103e', '\u101b\u103d\u103e'),
    ('identity ra+ha+u', '\u101b\u103e\u102f', '\u101b\u103e\u102f'),
    ('identity ra+ha+uu', '\u101b\u103e\u1030', '\u101b\u103e\u1030'),
)


def check_reorder():
    spec = importlib.util.spec_from_file_location('western_pwo_context', ENGINE)
    if spec is None or spec.loader is None:
        raise RuntimeError(f'Cannot load contextual engine at {ENGINE}')
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    failures = []
    for label, source, expected in REORDER_CASES:
        actual = module.reorder(source)
        if actual != expected:
            failures.append(f'{label}: reorder({source!r}) expected {expected!r}, got {actual!r}')
    if failures:
        raise AssertionError('\n'.join(failures))
    print(f'PASS: {len(REORDER_CASES)} exact reorder fixtures (10 pairs, 11 identity rules)')


def exercise_ibus():
    check_reorder()
    import gi
    gi.require_version('IBus', '1.0')
    from gi.repository import GLib, IBus

    daemon = subprocess.Popen(['ibus-daemon', '--panel=disable', '--config=disable',
                               '--emoji-extension=disable', '--cache=none'])
    factory = None
    try:
        IBus.init()
        bus = IBus.Bus()
        context = GLib.MainContext.default()

        def dispatch():
            while context.pending():
                context.iteration(False)

        deadline = time.monotonic() + 25
        while not bus.is_connected():
            if daemon.poll() is not None or time.monotonic() >= deadline:
                raise RuntimeError('Private IBus daemon did not become ready')
            time.sleep(0.02)
            dispatch()

        # The engine registration process owns the factory and must stay alive.
        factory = subprocess.Popen(['/usr/bin/python3', str(ENGINE), '--register'],
                                   stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)

        ic = bus.create_input_context('western-pwo-context-regression')
        preedits = []
        commits = []
        ic.connect('update-preedit-text',
                   lambda _, text, _cursor, visible: preedits.append(text.get_text() if visible else ''))
        ic.connect('commit-text', lambda _, text: commits.append(text.get_text()))
        ic.set_capabilities(IBus.Capabilite.FOCUS | IBus.Capabilite.PREEDIT_TEXT)
        ic.focus_in()

        # Dynamically registered components need not appear in list_engines().
        deadline = time.monotonic() + 25
        last_error = None
        while time.monotonic() < deadline:
            if factory.poll() is not None:
                stdout, stderr = factory.communicate()
                raise RuntimeError(f'Engine registration process exited {factory.returncode}:\n'
                                   f'{stdout}{stderr}')
            try:
                if bus.set_global_engine(ENGINE_NAME):
                    engine = ic.get_engine()
                    if engine and engine.get_name() == ENGINE_NAME:
                        break
            except GLib.Error as error:
                last_error = error
            time.sleep(0.1)
            dispatch()
        else:
            detail = f': {last_error}' if last_error else ''
            raise RuntimeError(f'IBus engine {ENGINE_NAME!r} did not appear within 25 seconds{detail}')

        def step(key, committed='', pending='', *, consumed=True):
            keyval = ord(key) if len(key) == 1 else IBus.keyval_from_name(key)
            state = int(IBus.ModifierType.SHIFT_MASK) if key in 'GMN<}>' else 0
            commits.clear()
            handled = ic.process_key_event(keyval, 0, state)
            ic.get_engine()
            dispatch()
            actual = (handled, ''.join(commits), preedits[-1] if preedits else '')
            expected = (consumed, committed, pending)
            if actual != expected:
                raise AssertionError(f'{key!r} (handled, commit, preedit): '
                                     f'expected {ascii(expected)}, got {ascii(actual)}')

        for key, prefix, suffix in (
                ('f', '', '\u103d\u103e'), ('N', '\u103d\u1037', ''),
                ('M', '\u101b\u103d\u103e\u1037', ''),
                (']', '', '\u103e\u1030'), ('}', '', '\u103e\u102f'),
                ('<', '\u101b', '\u103e\u102f'), ('>', '\u101b', '\u103e\u1030')):
            step(key, prefix, suffix)
            step(' ', suffix, consumed=False)

        for first, initial, second, ordered in (
                ('k', '\u102f', 'd', '\u102d\u102f'), ('l', '\u1030', 'd', '\u102d\u1030'),
                ('G', '\u103d', 's', '\u103b\u103d'), ('G', '\u103d', 'j', '\u103c\u103d'),
                ('f', '\u103d\u103e', 's', '\u103b\u103d\u103e'),
                ('f', '\u103d\u103e', 'j', '\u103c\u103d\u103e')):
            step(first, pending=initial)
            step(second, pending=ordered)
            step(' ', ordered, consumed=False)

        # A cursor movement or committed consonant must separate the two marks.
        step('k', pending='\u102f')
        step('Left', '\u102f', consumed=False)
        step('d', pending='\u102d')
        step('u', '\u102d\u1000')
        step('k', pending='\u102f')
        step('Return', '\u102f', consumed=False)
        print('PASS: private IBus: 7 fixed multi-character outputs, 6 reachable swaps, '
              'Space, cursor, base and Return boundaries')
    finally:
        if factory is not None:
            factory.terminate()
            factory.wait(timeout=5)
        daemon.terminate()
        daemon.wait(timeout=5)


if __name__ == '__main__':
    if not ENGINE.is_file():
        raise SystemExit(f'Contextual engine is not present yet: {ENGINE}')
    with tempfile.TemporaryDirectory(prefix='pwo-context-test-') as tmp:
        env = {'PATH': '/usr/bin:/bin', 'LC_ALL': 'C.UTF-8', 'TMPDIR': tmp,
               'GSETTINGS_BACKEND': 'memory', 'NO_AT_BRIDGE': '1', 'PYTHONDONTWRITEBYTECODE': '1'}
        for var in ('HOME', 'XDG_CONFIG_HOME', 'XDG_DATA_HOME', 'XDG_CACHE_HOME',
                    'XDG_STATE_HOME', 'XDG_RUNTIME_DIR'):
            directory = Path(tmp) / var.lower()
            directory.mkdir(mode=0o700)
            env[var] = str(directory)
        run = subprocess.run(['xvfb-run', '-a', 'dbus-run-session', '--', '/usr/bin/python3',
                              '-c', 'import runpy,sys; '
                              'runpy.run_path(sys.argv[1])["exercise_ibus"]()',
                              str(Path(__file__).resolve())], cwd=ROOT, env=env,
                             capture_output=True, text=True, timeout=90)
        print(run.stdout, end='')
        if run.returncode:
            sys.stderr.write(run.stderr)
        sys.exit(run.returncode)
