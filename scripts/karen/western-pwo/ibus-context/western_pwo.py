#!/usr/bin/python3
"""Opt-in Western Pwo contextual IBus engine."""

from __future__ import annotations

import argparse
from pathlib import Path

import gi

gi.require_version('IBus', '1.0')
from gi.repository import GLib, IBus


HERE = Path(__file__).resolve().parent
TABLE = HERE.parent / 'ibus-table' / 'western-pwo-karen.txt'
ENGINE_NAME = 'western-pwo-context'
COMPONENT_NAME = 'org.myanmar.linuxkeyboards.WesternPwoContext'
MAX_PREEDIT = 16
RULES = (
    ('\u102f\u102d', '\u102d\u102f'), ('\u1030\u102d', '\u102d\u1030'),
    ('\u103d\u103b', '\u103b\u103d'), ('\u103e\u103b', '\u103b\u103e'),
    ('\u103e\u103c', '\u103c\u103e'), ('\u103d\u103c', '\u103c\u103d'),
    ('\u1031\u103b', '\u103b\u1031'), ('\u1031\u103c', '\u103c\u1031'),
    ('\u1031\u103d', '\u103d\u1031'), ('\u1031\u103e', '\u103e\u1031'),
)
MARKS = frozenset('\u102d\u102f\u1030\u1031\u103b\u103c\u103d\u103e')


def reorder(text: str) -> str:
    """Apply the ten active, non-identity pair ordering rules to text."""
    while True:
        ordered = text
        for source, target in RULES:
            ordered = ordered.replace(source, target)
        if ordered == text:
            return text
        text = ordered


def load_mapping() -> dict[str, str]:
    mapping: dict[str, str] = {}
    in_table = False
    for line_number, line in enumerate(TABLE.read_text(encoding='utf-8').splitlines(), 1):
        if line.strip() == 'BEGIN_TABLE':
            in_table = True
            continue
        if line.strip() == 'END_TABLE':
            break
        if not in_table or not line.strip() or line.lstrip().startswith('###'):
            continue
        fields = line.split('\t')
        if len(fields) < 2 or len(fields[0]) != 1 or fields[0] in mapping:
            raise ValueError(f'{TABLE}:{line_number}: invalid fixed mapping')
        mapping[fields[0]] = fields[1]
    if not mapping:
        raise ValueError(f'No fixed mappings found in {TABLE}')
    return mapping


class WesternPwoEngine(IBus.Engine):
    __gtype_name__ = 'WesternPwoContextEngine'

    def __init__(self, **kwargs):
        super().__init__(**kwargs)
        self.mapping = load_mapping()
        self.pending = ''

    def _set_preedit(self) -> None:
        text = IBus.Text.new_from_string(self.pending)
        self.update_preedit_text_with_mode(text, len(self.pending), bool(self.pending),
                                           IBus.PreeditFocusMode.COMMIT)

    def _commit(self, text: str) -> None:
        if text:
            self.commit_text(IBus.Text.new_from_string(text))

    def _flush(self) -> None:
        if self.pending:
            text, self.pending = self.pending, ''
            self._set_preedit()
            self._commit(text)

    def do_reset(self) -> None:
        self.pending = ''
        self._set_preedit()

    def do_focus_out(self) -> None:
        # IBus owns focus-out commit; do not send text to the next field.
        self.do_reset()

    do_disable = do_reset

    def do_process_key_event(self, keyval: int, keycode: int, state: int) -> bool:
        if state & int(IBus.ModifierType.RELEASE_MASK):
            return False
        if keyval in (IBus.KEY_Shift_L, IBus.KEY_Shift_R):
            return False
        modifier_mask = int(IBus.ModifierType.CONTROL_MASK | IBus.ModifierType.MOD1_MASK |
                            IBus.ModifierType.MOD3_MASK | IBus.ModifierType.MOD4_MASK | IBus.ModifierType.MOD5_MASK |
                            IBus.ModifierType.SUPER_MASK | IBus.ModifierType.HYPER_MASK |
                            IBus.ModifierType.META_MASK)
        if state & modifier_mask:
            self._flush()
            return False
        if keyval == IBus.KEY_BackSpace:
            if self.pending:
                self.pending = self.pending[:-1]
                self._set_preedit()
                return True
            return False
        char = chr(keyval) if 32 <= keyval <= 126 else ''
        if char.isalpha():
            char = char.upper() if state & IBus.ModifierType.SHIFT_MASK else char.lower()
        output = self.mapping.get(char)
        if output is None:
            self._flush()
            return False

        committed = ''
        for mark in output:
            if mark in MARKS:
                ordered = reorder(self.pending + mark)
                committed += ordered[:-MAX_PREEDIT]
                self.pending = ordered[-MAX_PREEDIT:]
            else:
                committed += self.pending + mark
                self.pending = ''
        self._commit(committed)
        self._set_preedit()
        return True


def run(ibus: bool) -> None:
    IBus.init()
    bus = IBus.Bus()
    if not bus.is_connected():
        raise RuntimeError('Cannot connect to the session IBus daemon')
    factory = IBus.Factory.new(bus.get_connection())
    factory.add_engine(ENGINE_NAME, WesternPwoEngine.__gtype__)
    if ibus:
        reply = bus.request_name(COMPONENT_NAME, IBus.BusNameFlag.DO_NOT_QUEUE)
        if reply != IBus.BusRequestNameReply.PRIMARY_OWNER:
            raise RuntimeError(f'Could not own IBus component name {COMPONENT_NAME}')
    else:
        component = IBus.Component.new(COMPONENT_NAME,
            'Standalone Western Pwo Karen contextual keyboard', '1.0', 'MIT',
            'Myanmar Linux Keyboards', '', '', '')
        component.add_engine(IBus.EngineDesc.new(ENGINE_NAME, 'Western Pwo Karen (contextual)',
                             'Western Pwo Karen with mark ordering', 'pwo', 'MIT',
                             'Myanmar Linux Keyboards', '', 'us'))
        if not bus.register_component(component):
            raise RuntimeError('IBus refused component registration')
    loop = GLib.MainLoop()
    bus.connect('disconnected', lambda *_: loop.quit())
    loop.run()


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument('--register', action='store_true', help='register a transient engine')
    mode.add_argument('--ibus', action='store_true', help='serve the installed IBus component')
    args = parser.parse_args()
    try:
        run(args.ibus)
    except (OSError, RuntimeError, ValueError) as error:
        raise SystemExit(str(error)) from error
