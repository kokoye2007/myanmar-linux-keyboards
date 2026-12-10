#!/usr/bin/env python3
"""Generate an IBus reference PNG with Inkscape and Noto Sans Myanmar."""

import argparse
import subprocess
import tempfile
import unicodedata
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
LAYOUTS = {
    'pwo': ('Western Pwo Karen', 'western-pwo/ibus-table/western-pwo-karen.txt'),
    'ksw': ('Sgaw Karen (Kawthoolei)', 'sgaw/ibus-table/sgaw-karen.txt'),
    'kjp': ('Eastern Pwo Karen', 'eastern-pwo/ibus-table/eastern-pwo-karen.txt'),
    'shn': ('Shan Standard', 'shn/ibus-table/shan-standard.txt'),
}
ROWS = (
    ('`1234567890-=', 'qwertyuiop[]\\', "asdfghjkl;'", 'zxcvbnm,./'),
    ('~!@#$%^&*()_+', 'QWERTYUIOP{}|', 'ASDFGHJKL:"', 'ZXCVBNM<>?'),
)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--layout', choices=LAYOUTS, default='pwo')
    layout = parser.parse_args().layout
    title, filename = LAYOUTS[layout]
    table_path = ROOT / ('scripts' if layout == 'shn' else 'scripts/karen') / filename
    png = ROOT / 'dev/keyboards/ibus' / layout / 'layout.png'
    lines = table_path.read_text(encoding='utf-8').splitlines()
    table = {}
    for row in lines[lines.index('BEGIN_TABLE') + 1:lines.index('END_TABLE')]:
        if row.strip() and not row.startswith('###'):
            key, value, _frequency = row.split('\t')
            if key in table:
                raise ValueError(f'Duplicate input {key!r}')
            table[key] = value

    sequences = [k for rows in ROWS for row in rows for k in row if len(table.get(k, k)) > 1]
    extra_rows = max(0, (len(sequences) + 3) // 4 - 2)
    height = 1380 + 120 * extra_rows if sequences else 1060
    svg = ET.Element('svg', xmlns='http://www.w3.org/2000/svg', width='1600', height=str(height))

    def rect(x, y, w, h, color, radius=0):
        ET.SubElement(svg, 'rect', x=str(x), y=str(y), width=str(w), height=str(h),
                      rx=str(radius), fill=color)

    def text(x, y, label, size, color='#162e39', font='DejaVu Sans', **attrs):
        ET.SubElement(svg, 'text', x=str(x), y=str(y), fill=color,
                      attrib={'font-family': font, 'font-size': str(size), **attrs}).text = label

    def output(x, y, key, group):
        value = table.get(key, key)
        prefix = '\u25cc' if unicodedata.category(value[0]).startswith('M') else ''
        text(x, y, prefix + value, 33, font='Noto Sans Myanmar, DejaVu Sans',
             id=f'{group}-{ord(key)}', **{'text-anchor': 'middle'})

    rect(0, 0, 1600, height, '#f7f8f5')
    text(48, 58, title, 44)
    text(48, 96, 'IBus table  /  US physical keys', 23)
    text(48, 136, 'Small label: US input     Large label: output     Blue: table row     Gray: unhandled (inherits US)', 22)
    text(48, 170, 'A dotted circle supports a leading combining sign for display only; it is never typed.', 22)

    for layer, rows in enumerate(ROWS):
        top = 220 + layer * 376
        text(48, top, ('Normal', 'Shift')[layer], 30)
        for r, keys in enumerate(rows):
            y = top + 14 + 77 * r
            for col, key in enumerate(keys):
                x = 48 + (0, 52, 79, 132)[r] + col * 106
                rect(x, y, 100, 70, '#d7eaf0' if key in table else '#deded9', 6)
                text(x + 9, y + 21, key, 19, font='DejaVu Sans Mono')
                output(x + 55, y + 46, key, 'cap')

    if ' ' in table:
        raise ValueError('Space no longer passes through')
    rect(318, 927, 845, 45, '#deded9', 6)
    text(740, 957, 'Space  /  pass-through on both layers', 22, **{'text-anchor': 'middle'})
    if sequences:
        text(48, 1033, 'Single keys with multi-code-point output', 30)
    for i, key in enumerate(sequences):
        x, y = 48 + (i % 4) * 378, 1060 + (i // 4) * 120
        rect(x, y, 364, 105, '#e6ebe6', 6)
        text(x + 16, y + 36, f'US  {key}', 22, font='DejaVu Sans Mono')
        output(x + 188, y + 45, key, 'detail')
        text(x + 16, y + 84, ' '.join(f'U+{ord(c):04X}' for c in table[key]), 18,
             font='DejaVu Sans Mono')
    text(48, height - 39, f'Source: {table_path.name}  /  BEGIN_TABLE', 19)

    with tempfile.TemporaryDirectory() as tmp:
        source = Path(tmp) / 'layout.svg'
        ET.ElementTree(svg).write(source, encoding='utf-8', xml_declaration=True)
        labels = {node.get('id'): node.text for node in ET.parse(source).iter() if node.get('id')}
        expected = {}
        for code in range(33, 127):
            key = chr(code)
            value = table.get(key, key)
            label = ('\u25cc' if unicodedata.category(value[0])[0] == 'M' else '') + value
            expected[f'cap-{code}'] = label
            if len(value) > 1:
                expected[f'detail-{code}'] = label
        if labels != expected or set(table) - set(map(chr, range(33, 127))):
            raise ValueError('SVG labels do not match the printable US table')
        png.parent.mkdir(parents=True, exist_ok=True)
        subprocess.run(['inkscape', str(source), f'--export-filename={png}'], check=True)


if __name__ == '__main__':
    main()
