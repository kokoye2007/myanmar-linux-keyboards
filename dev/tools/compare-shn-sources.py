#!/usr/bin/python3
"""Read-only comparison of the independent fixture with local source snapshots."""
import argparse
import hashlib
from pathlib import Path
import re
import sqlite3

from shn_fixture import fixed_outputs

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('kms', type=Path)
parser.add_argument('xkb', type=Path)
parser.add_argument('database', type=Path)
args = parser.parse_args()
expected = {k: v for k, (_, v) in fixed_outputs().items()}
oem = dict(OEM_MINUS='-_', OEM_PLUS='=+', QUESTION='/?', LBRACKET='[{',
           RBRACKET=']}', BACKSLASH='\\|', QUOTE="'\"", OEM_COMMA=',<',
           OEM_PERIOD='.>', OEM_3='`~', COLON=';:')
rules = {}
duplicates = 0
for line in args.kms.read_text().splitlines():
    match = re.fullmatch(r'<([^>]+)>\s*=>\s*(U[0-9a-fA-F]+(?:\s*\+\s*U[0-9a-fA-F]+)*)',
                         line.partition('//')[0].strip())
    if not match:
        continue
    tokens = [t.strip().removeprefix('VK_') for t in match[1].split('&')]
    shift = 'SHIFT' in tokens
    tokens = [t for t in tokens if t != 'SHIFT']
    assert len(tokens) == 1, tokens
    vk = tokens[0]
    if vk.startswith('KEY_'):
        key = vk[-1].lower()
        if shift:
            key = ')!@#$%^&*('[int(key)] if key.isdigit() else key.upper()
    else:
        key = oem[vk][shift]
    value = ''.join(chr(int(p, 16)) for p in re.findall(r'U([0-9a-fA-F]+)', match[2]))
    if key in rules:
        assert rules[key] == value
        duplicates += 1
    rules[key] = value
assert rules['a'] == '\u200b\u1031' and rules['s'] == '\u200b\u1084'
rules['a'], rules['s'] = '\u1031', '\u1084'
# Shan digits are a deliberate table decision; OU-Shan and XKB keep ASCII digits.
for digit in '0123456789':
    assert rules[digit] == digit
    rules[digit] = chr(0x1090 + int(digit))
assert rules == {k: v for k, v in expected.items() if k != ' '}
print(f'KMS: {len(rules)} unique Unicode direct bindings, {duplicates} identical duplicates; '
      '2 temporary-prefix omissions and 10 Shan-digit overrides; Space literal separately passed through')
block = args.xkb.read_text().split('xkb_symbols "shn" {', 1)[1].split('\n};', 1)[0]
positions = {'TLDE': '`~', 'BKSL': '\\|'}
for prefix, normal, shifted in [('AE', '1234567890-=', '!@#$%^&*()_+'),
                                ('AD', 'qwertyuiop[]', 'QWERTYUIOP{}'),
                                ('AC', "asdfghjkl;'", 'ASDFGHJKL:"'),
                                ('AB', 'zxcvbnm,./', 'ZXCVBNM<>?')]:
    positions.update({f'{prefix}{i:02}': a+b for i, (a,b) in enumerate(zip(normal, shifted), 1)})
import gi
gi.require_version('IBus', '1.0')
from gi.repository import IBus
xkb = {}
for pos, symbols in re.findall(r'key <(\w+)>\s*\{\[([^]]+)\]', block):
    for key, sym in zip(positions[pos], symbols.split(',')[:2]):
        sym = sym.strip()
        xkb[key] = chr(int(sym[1:], 16)) if re.fullmatch(r'U[0-9A-F]+', sym) else IBus.keyval_to_unicode(IBus.keyval_from_name(sym))
common = expected.keys() & xkb.keys()
diff = sorted(k for k in common if expected[k] != xkb[k])
assert diff == sorted(['F', 'H', 'K', *'0123456789']), diff
print(f'XKB: {len(xkb)} Normal/Shift positions; {len(common)} common, '
      f'{len(common)-len(diff)} exact, differences={diff}; grave is deferred, Space inherited')
with sqlite3.connect(args.database.resolve().as_uri() + '?mode=ro', uri=True) as conn:
    rows = conn.execute('SELECT tabkeys, phrase FROM phrases').fetchall()
direct = {k: v for k, v in rows if len(k) == 1}
common = expected.keys() & direct.keys()
diff = sorted(k for k in common if expected[k] != direct[k])
assert diff == sorted(['H', 't', *'0123456789']), diff
print(f'Comparator: {len(rows)} total rows, {len(direct)} unique single-key rows; '
      f'{len(common)} common, {len(common)-len(diff)} exact, differences={diff}; '
      f'{len(expected.keys()-direct.keys())} fixture-only keys')
for p in (args.kms, args.xkb, args.database):
    print(hashlib.sha256(p.read_bytes()).hexdigest(), p)
