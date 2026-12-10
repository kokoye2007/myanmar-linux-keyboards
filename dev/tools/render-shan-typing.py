#!/usr/bin/python3
"""Capture the Shan Standard IBus typing screenshot in a private Xvfb/IBus session.

Requires ibus-table, /usr/bin/python3 with GI (IBus and GTK 3), xvfb-run,
xauth, dbus-run-session, xdotool and ImageMagick. Nothing is installed and the
live desktop is not touched. The captured text is asserted before the image is
written.
"""

import os
from pathlib import Path
import subprocess
import sys
import tempfile
import time


ROOT = Path(__file__).resolve().parents[2]
TABLE = ROOT / 'scripts/shn/ibus-table/shan-standard.txt'
OUT = ROOT / 'dev/keyboards/ibus/shn/typing.png'
DIGITS = '\u1091\u1092\u1093\u1094\u1095\u1096\u1097\u1098\u1099\u1090'
EXPECTED = DIGITS + ' \u1075\u1031 \u1082\u103A'

APP = r'''
import os
from pathlib import Path
import gi
gi.require_version('Gtk', '3.0')
from gi.repository import Gtk, GLib

win = Gtk.Window(title='Shan Standard')
win.set_default_size(760, 130)
box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=12)
box.set_border_width(20)
title = Gtk.Label(label='Shan Standard IBus')
title.set_xalign(0)
title.set_markup('<span size="large"><b>Shan Standard IBus</b></span>')
hint = Gtk.Label(label='Digits 1-0, then u a, then Shift+F')
hint.set_xalign(0)
entry = Gtk.Entry()
entry.set_width_chars(44)
box.pack_start(title, False, False, 0)
box.pack_start(hint, False, False, 0)
box.pack_start(entry, False, False, 0)
win.add(box)
win.connect('destroy', Gtk.main_quit)
win.show_all()
entry.grab_focus()

dump = Path(os.environ['SHN_DUMP'])
def record():
    dump.write_text(entry.get_text(), encoding='utf-8')
    return True
GLib.timeout_add(200, record)
Gtk.main()
'''


def run(*args, **kwargs):
    return subprocess.run(args, check=True, **kwargs)


def capture():
    tmp = Path(os.environ['SHN_TMP'])
    dump = Path(os.environ['SHN_DUMP'])
    app = tmp / 'app.py'
    app.write_text(APP, encoding='utf-8')

    db = tmp / 'shan-standard.db'
    run('ibus-table-createdb', '-n', str(db), '-s', str(TABLE))
    for directory in (Path(os.environ['XDG_DATA_HOME']) / 'ibus-table/byo-tables',
                      Path.home() / '.ibus/byo-tables'):
        directory.mkdir(parents=True, exist_ok=True)
        (directory / db.name).symlink_to(db)

    daemon = subprocess.Popen(['ibus-daemon', '--panel=disable', '--config=disable',
                               '--emoji-extension=disable', '--cache=none'])
    wm = subprocess.Popen(['metacity', '--sm-disable'])
    window = None
    try:
        import gi
        gi.require_version('IBus', '1.0')
        from gi.repository import GLib, IBus
        IBus.init()
        bus = IBus.Bus()
        context = GLib.MainContext.default()
        deadline = time.monotonic() + 10
        while not bus.is_connected():
            if daemon.poll() is not None or time.monotonic() >= deadline:
                raise RuntimeError('Private IBus daemon did not become ready')
            time.sleep(0.02)
            while context.pending():
                context.iteration(False)
        name = 'table:shan-standard'
        if not bus.set_global_engine(name):
            raise RuntimeError(f'Could not activate {name}')

        env = {**os.environ, 'GTK_IM_MODULE': 'ibus', 'XMODIFIERS': '@im=ibus'}
        app_process = subprocess.Popen(['/usr/bin/python3', str(app)], env=env)
        try:
            deadline = time.monotonic() + 15
            while not window:
                found = subprocess.run(['xdotool', 'search', '--name', 'Shan Standard'],
                                       capture_output=True, text=True)
                ids = found.stdout.split()
                if ids:
                    window = ids[0]
                    break
                if app_process.poll() is not None or time.monotonic() >= deadline:
                    raise RuntimeError('GTK window did not appear')
                time.sleep(0.1)
            time.sleep(0.8)
            run('xdotool', 'windowactivate', '--sync', window)
            run('xdotool', 'windowfocus', '--sync', window)
            run('xdotool', 'type', '--window', window, '--delay', '150', '1234567890')
            run('xdotool', 'key', '--window', window, 'space')
            run('xdotool', 'type', '--window', window, '--delay', '150', 'ua')
            run('xdotool', 'key', '--window', window, 'space')
            run('xdotool', 'key', '--window', window, 'shift+f')

            deadline = time.monotonic() + 10
            text = ''
            while time.monotonic() < deadline:
                text = dump.read_text(encoding='utf-8') if dump.exists() else ''
                if text == EXPECTED:
                    break
                time.sleep(0.1)
            if text != EXPECTED:
                raise RuntimeError(f'Typed text {text!r} does not match {EXPECTED!r}')
            OUT.parent.mkdir(parents=True, exist_ok=True)
            run('import', '-window', window, str(OUT))
        finally:
            app_process.terminate()
            app_process.wait(timeout=5)
    finally:
        daemon.terminate()
        daemon.wait(timeout=5)
        wm.terminate()
        wm.wait(timeout=5)
    print(f'Wrote {OUT.relative_to(ROOT)} ({OUT.stat().st_size} bytes) for {EXPECTED!r}')


if __name__ == '__main__':
    if os.environ.get('SHN_INNER') == '1':
        capture()
        raise SystemExit(0)
    with tempfile.TemporaryDirectory(prefix='shan-typing-') as tmp:
        env = {'PATH': '/usr/bin:/bin', 'LC_ALL': 'C.UTF-8', 'TMPDIR': tmp,
               'GSETTINGS_BACKEND': 'memory', 'NO_AT_BRIDGE': '1', 'SHN_TMP': tmp,
               'SHN_INNER': '1',
               'SHN_DUMP': str(Path(tmp) / 'typed.txt')}
        for var in ('HOME', 'XDG_CONFIG_HOME', 'XDG_DATA_HOME', 'XDG_CACHE_HOME',
                    'XDG_STATE_HOME', 'XDG_RUNTIME_DIR'):
            directory = Path(tmp) / var.lower()
            directory.mkdir(mode=0o700)
            env[var] = str(directory)
        result = subprocess.run(['xvfb-run', '-a', '-s', '-screen 0 1100x400x24',
                                 'dbus-run-session', '--', '/usr/bin/python3',
                                 str(Path(__file__).resolve())], env=env,
                                capture_output=True, text=True, timeout=120)
        print(result.stdout, end='')
        if result.returncode:
            sys.stderr.write(result.stderr)
        sys.exit(result.returncode)
