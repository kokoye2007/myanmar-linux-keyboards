#!/usr/bin/env python3
"""Audit plain XKB, without a display, Compose, IME, or user XKB overrides."""

import argparse
import csv
import ctypes as C
import io
from collections import Counter, defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / 'dev/audit'
LAYOUTS = ('kjp', 'ksw', 'pwo', 'blk', 'shn', 'ctd', 'lus')
# Linux input-event codes, NOT XKB keycodes. Enumerate in kernel code order.
KEYS = '''ESC AE01 AE02 AE03 AE04 AE05 AE06 AE07 AE08 AE09 AE10 AE11 AE12 BKSP
TAB AD01 AD02 AD03 AD04 AD05 AD06 AD07 AD08 AD09 AD10 AD11 AD12 RTRN LCTL
AC01 AC02 AC03 AC04 AC05 AC06 AC07 AC08 AC09 AC10 AC11 TLDE LFSH BKSL
AB01 AB02 AB03 AB04 AB05 AB06 AB07 AB08 AB09 AB10 RTSH KPMU LALT SPCE CAPS
FK01 FK02 FK03 FK04 FK05 FK06 FK07 FK08 FK09 FK10 NMLK SCLK
KP7 KP8 KP9 KPSU KP4 KP5 KP6 KPAD KP1 KP2 KP3 KP0 KPDL
LSGT FK11 FK12 KPEN RCTL KPDV PRSC RALT HOME UP PGUP LEFT RGHT END DOWN
PGDN INS DELE PAUS LWIN RWIN MENU MUTE VOL- VOL+'''.split()
CODES = [*range(1, 84), 86, 87, 88, *range(96, 101), *range(102, 112),
         119, 125, 126, 127, 113, 114, 115]
assert len(set(KEYS)) == len(set(CODES)) == len(KEYS) == len(CODES) == 108

lib = C.CDLL('libxkbcommon.so.0')
P, U, S, I = C.c_void_p, C.c_uint32, C.c_char_p, C.c_int


def bind(name, result, *args):
    fn = getattr(lib, 'xkb_' + name)
    fn.restype, fn.argtypes = result, args
    return fn


context = bind('context_new', P, I)
include = bind('context_include_path_append', I, P, S)
compile_map = bind('keymap_new_from_string', P, P, S, I, I)
keyname = bind('keymap_key_get_name', S, P, U)
by_name = bind('keymap_key_by_name', U, P, S)
groups = bind('keymap_num_layouts_for_key', U, P, U)
new_state = bind('state_new', P, P)
update = bind('state_update_key', U, P, U, I)
led = bind('state_led_name_is_active', I, P, S)
level = bind('state_key_get_level', U, P, U, U)
syms = bind('state_key_get_syms', I, P, U, C.POINTER(C.POINTER(U)))
symname = bind('keysym_get_name', I, U, S, C.c_size_t)
utf = bind('state_key_get_utf8', I, P, U, S, C.c_size_t)
free_state = bind('state_unref', None, P)
free_map = bind('keymap_unref', None, P)
free_ctx = bind('context_unref', None, P)


def probe(km, state, code, pos):
    name = keyname(km, code)
    if not name:
        return '', '', '', '', 'missing-descriptor'
    name = name.decode()
    if by_name(km, pos.encode()) != code:
        raise ValueError(f'{pos}: unexpected descriptor <{name}> at {code}')
    if not groups(km, code):
        return name, '', '', '', 'unassigned'
    buf = C.create_string_buffer(256)
    selected = C.POINTER(U)()
    names = []
    for i in range(syms(state, code, C.byref(selected))):
        if not 0 < symname(selected[i], buf, len(buf)) < len(buf):
            raise ValueError(f'{pos}: cannot resolve keysym {selected[i]}')
        names.append(buf.value.decode())
    symbol = '+'.join(names) or 'NoSymbol'
    n = utf(state, code, buf, len(buf))
    assert 0 <= n < len(buf)
    text = buf.raw[:n].decode()
    if text:
        kind = 'control' if any(ord(c) < 32 or 127 <= ord(c) < 160 for c in text) else 'text'
    elif symbol in ('NoSymbol', 'VoidSymbol'):
        kind = symbol
    elif pos.startswith('FK'):
        kind = 'function'
    elif pos in 'LCTL RCTL LFSH RTSH LWIN RWIN LALT RALT CAPS NMLK'.split():
        kind = 'modifier/lock'
    elif pos in 'HOME END UP DOWN LEFT RGHT PGUP PGDN INS'.split() or symbol.startswith('KP_'):
        kind = 'navigation/edit'
    else:
        kind = 'action'
    return name, level(state, code, 0) + 1, symbol, text, kind


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--check', action='store_true', help='compare without writing')
    args = parser.parse_args()
    ctx = context(3)  # NO_DEFAULT_INCLUDES | NO_ENVIRONMENT_NAMES
    if not ctx or not include(ctx, bytes(ROOT / 'dev/xkb')) or not include(ctx, b'/usr/share/X11/xkb'):
        raise SystemExit('cannot initialize XKB include paths')
    rows = [['layout', 'position', 'evdev', 'xkb', 'descriptor', 'layer', 'numlock',
             'level', 'keysym', 'utf32', 'kind']]
    reach = defaultdict(dict)
    for layout in LAYOUTS:
        variant = 'default' if layout in ('blk', 'shn', 'ctd', 'lus') else layout
        source = f'''xkb_keymap {{ xkb_keycodes {{ include "evdev+aliases(qwerty)" }};
            xkb_types {{ include "complete" }}; xkb_compat {{ include "complete" }};
            xkb_symbols {{ include "pc(pc105)+{layout}({variant})+inet(evdev)" }}; }};'''
        km = compile_map(ctx, source.encode(), 1, 0)
        if not km:
            raise SystemExit(f'compilation failed: {layout}')
        layers = ['normal', 'shift'] + (['altgr', 'shift+altgr'] if layout in ('blk', 'lus') else [])
        for lock in (0, 1):
            for layer in layers:
                state = new_state(km)
                if lock:
                    update(state, 69 + 8, 1)
                    update(state, 69 + 8, 0)
                if 'shift' in layer:
                    update(state, 42 + 8, 1)
                if 'altgr' in layer:
                    update(state, 100 + 8, 1)
                assert led(state, b'Num Lock') == lock
                counts = Counter()
                for pos, ev in zip(KEYS, CODES, strict=True):
                    name, lvl, sym, text, kind = probe(km, state, ev + 8, pos)
                    points = ' '.join(f'U+{ord(c):04X}' for c in text)
                    rows.append([layout, pos, ev, ev + 8, name, layer, lock, lvl, sym, points, kind])
                    counts[kind] += 1
                    if kind == 'text':
                        reach[points].setdefault(layout, f'{pos}:{layer}:num{lock}')
                assert sum(counts.values()) == 108
                print(layout, layer, f'num{lock}', dict(counts))
                free_state(state)
        free_map(km)
    free_ctx(ctx)
    matrix = [['text', *LAYOUTS], *([p, *(reach[p].get(l, '-') for l in LAYOUTS)]
                                     for p in sorted(reach))]
    print('Distinct text outputs:', {l: sum(l in d for d in reach.values()) for l in LAYOUTS},
          'union', len(reach), 'intersection', sum(len(d) == len(LAYOUTS) for d in reach.values()))
    for filename, table in [('positions.tsv', rows), ('reachability.tsv', matrix)]:
        stream = io.StringIO()
        csv.writer(stream, delimiter='\t', lineterminator='\n').writerows(table)
        data = stream.getvalue().encode()
        path = OUT / filename
        if args.check:
            if path.read_bytes() != data:
                raise SystemExit(f'stale audit: {path}')
        else:
            OUT.mkdir(parents=True, exist_ok=True)
            path.write_bytes(data)


if __name__ == '__main__':
    main()
