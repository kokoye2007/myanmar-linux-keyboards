#!/usr/bin/python3
"""Exercise Shan installer entry points using real databases in temporary staging."""

import os
from pathlib import Path
import sqlite3
import subprocess
import tempfile
import unittest

from shn_fixture import fixed_outputs


ROOT = Path(__file__).resolve().parents[2]


class ShanInstallerTests(unittest.TestCase):
    def setUp(self):
        temporary = tempfile.TemporaryDirectory(prefix='shan-installer-')
        self.addCleanup(temporary.cleanup)
        self.directory = Path(temporary.name)
        self.stage = self.directory / 'staged root'
        self.bin = self.directory / 'bin'
        self.bin.mkdir()
        self.env = {**os.environ, 'DESTDIR': str(self.stage),
                    'PATH': str(self.bin) + ':/usr/bin:/bin', 'LC_ALL': 'C.UTF-8'}

    def invoke(self, *args, answer='ibus\nshn\n', success=True):
        result = subprocess.run(['bash', str(ROOT / args[0]), *args[1:]],
                                input=answer, text=True, capture_output=True,
                                cwd=self.directory, env=self.env, timeout=30)
        if success:
            self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        else:
            self.assertNotEqual(result.returncode, 0, result.stdout + result.stderr)
        return result

    def assert_shan_database(self):
        database = self.stage / 'usr/share/ibus-table/tables/shan-standard.db'
        self.assertTrue(database.is_file(), 'Shan database was not installed')
        with sqlite3.connect(database.resolve().as_uri() + '?mode=ro', uri=True) as db:
            rows = db.execute('SELECT tabkeys, phrase FROM phrases').fetchall()
            metadata = dict(db.execute('SELECT attr, val FROM ime'))
        expected = {key: value for key, (_, value) in fixed_outputs().items() if key != ' '}
        self.assertEqual(len(rows), len(expected))
        self.assertEqual(dict(rows), expected)
        self.assertEqual(metadata['name'], 'Shan Standard')
        self.assertEqual(metadata['languages'], 'shn')
        self.assertEqual(metadata['layout'], 'us')

    def test_cli_installs_shan(self):
        result = self.invoke('run')
        self.assertIn('Shan Standard (direct table)', result.stdout)
        self.assertIn('Installed ibus keyboards: shn', result.stdout)
        self.assert_shan_database()

    def test_shan_accepts_menu_number_and_name(self):
        for answer in ('2\n6\n', 'ibus\nShan Standard\n',
                       'IBus input method\nShan Standard (direct table)\n'):
            with self.subTest(answer=answer):
                self.invoke('run', answer=answer)
                self.assert_shan_database()

    def test_mixed_number_and_name_selection(self):
        self.invoke('run', answer='2\n1 Shan Standard 6\n')
        self.assert_shan_database()
        tables = self.stage / 'usr/share/ibus-table/tables'
        self.assertEqual({path.name for path in tables.iterdir()},
                         {'eastern-pwo-karen.db', 'shan-standard.db'})

    def test_existing_contextual_choice_remains_five(self):
        self.invoke('run', answer='2\n5\n')
        component = self.stage / 'usr/share/ibus/component/western-pwo-context.xml'
        self.assertTrue(component.is_file())
        self.assertFalse((self.stage / 'usr/share/ibus-table/tables/shan-standard.db').exists())

    def test_mixed_selection_deduplicates_shan(self):
        self.invoke('run', answer='ibus\nkjp shn shn\n')
        self.assert_shan_database()
        tables = self.stage / 'usr/share/ibus-table/tables'
        self.assertEqual({path.name for path in tables.iterdir()},
                         {'eastern-pwo-karen.db', 'shan-standard.db'})
        self.assertTrue((self.stage / 'usr/share/ibus-table/icons/kjp.png').is_file())

    def test_gui_installs_shan(self):
        zenity = self.bin / 'zenity'
        zenity.write_text('''#!/usr/bin/python3
import sys
if '--radiolist' in sys.argv:
    print('ibus')
elif '--checklist' in sys.argv:
    assert 'shn' in sys.argv
    assert 'Shan Standard (direct table)' in sys.argv
    print('shn')
elif '--info' not in sys.argv:
    sys.exit(2)
''')
        zenity.chmod(0o755)
        self.invoke('run', '--gui', answer='')
        self.assert_shan_database()

    def test_language_installer_installs_shan(self):
        for language in ('shan', 'shn'):
            with self.subTest(language=language):
                self.invoke('installers/install-specific.sh', language, answer='')
                self.assert_shan_database()

    def test_cancel_does_not_install(self):
        self.invoke('run', answer='ibus\ncancel\n')
        self.assertFalse(self.stage.exists())

    def test_shan_is_offered_as_standalone_xkb(self):
        result = self.invoke('run', answer='xkb\nshn\n')
        symbols = self.stage / 'usr/share/X11/xkb/symbols/shn'
        self.assertTrue(symbols.is_file(), 'Shan XKB symbols were not installed')
        self.assertIn('5) shn', result.stdout)
        text = symbols.read_text(encoding='utf-8')
        self.assertIn('name[Group1] = "Shan Standard"', text)
        rows = {}
        for line in text.splitlines():
            if line.strip().startswith('key <AE') or line.strip().startswith('key <AC04'):
                position = line.split('<')[1].split('>')[0]
                rows[position] = line
        for key, position in [('1', 'AE01'), ('2', 'AE02'), ('9', 'AE09'), ('0', 'AE10')]:
            expected = f'U{0x1090 + int(key):04X}'
            self.assertIn(expected, rows[position], (key, rows[position]))
        self.assertIn('U1082', rows['AC04'])

    def test_failed_compilation_does_not_install(self):
        compiler = self.bin / 'ibus-table-createdb'
        compiler.write_text('#!/bin/sh\nexit 1\n')
        compiler.chmod(0o755)
        self.invoke('run', success=False)
        self.assertFalse(self.stage.exists())


if __name__ == '__main__':
    unittest.main()
