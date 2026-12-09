#!/usr/bin/env python3
"""Render keyboard sheets directly from XKB symbols files."""

import re
import argparse
import unicodedata
from pathlib import Path
from xml.sax.saxutils import escape

ROOT = Path(__file__).resolve().parents[2]
SYMBOLS = ROOT / "dev" / "xkb" / "symbols"
OUT = ROOT / "dev" / "keyboards"
FONT = "Noto Sans Myanmar"

ROWS = [
    [("`", "TLDE"), ("1", "AE01"), ("2", "AE02"), ("3", "AE03"), ("4", "AE04"), ("5", "AE05"), ("6", "AE06"), ("7", "AE07"), ("8", "AE08"), ("9", "AE09"), ("0", "AE10"), ("-", "AE11"), ("=", "AE12"), ("Backspace", None)],
    [("Tab", None), ("q", "AD01"), ("w", "AD02"), ("e", "AD03"), ("r", "AD04"), ("t", "AD05"), ("y", "AD06"), ("u", "AD07"), ("i", "AD08"), ("o", "AD09"), ("p", "AD10"), ("[", "AD11"), ("]", "AD12"), ("\\", "BKSL")],
    [("Caps", None), ("a", "AC01"), ("s", "AC02"), ("d", "AC03"), ("f", "AC04"), ("g", "AC05"), ("h", "AC06"), ("j", "AC07"), ("k", "AC08"), ("l", "AC09"), (";", "AC10"), ("'", "AC11"), ("Enter", None)],
    [("Shift", None), ("z", "AB01"), ("x", "AB02"), ("c", "AB03"), ("v", "AB04"), ("b", "AB05"), ("n", "AB06"), ("m", "AB07"), (",", "AB08"), (".", "AB09"), ("/", "AB10"), ("Shift", None)],
    [("Ctrl", None), ("Super", None), ("Alt", None), ("Space", None), ("Alt", None), ("Super", None), ("Menu", None), ("Ctrl", None)],
]

LAYOUTS = {
    "kjp": "Eastern Pwo Karen",
    "ksw": "Sgaw Karen (Kawthoolei)",
    "pwo": "Western Pwo Karen",
}

# All three maps include us(basic) before their own bindings.
US_SHIFT = dict(zip("`1234567890-=[]\\;',./", '~!@#$%^&*()_+{}|:"<>?'))

ASCII = {
    "VoidSymbol": "",
    "space": "Space", "exclam": "!", "quotedbl": '"', "numbersign": "#",
    "dollar": "$", "percent": "%", "ampersand": "&", "apostrophe": "'",
    "parenleft": "(", "parenright": ")", "asterisk": "*", "plus": "+",
    "comma": ",", "minus": "-", "period": ".", "slash": "/", "colon": ":",
    "semicolon": ";", "less": "<", "equal": "=", "greater": ">", "question": "?",
    "at": "@", "bracketleft": "[", "backslash": "\\", "bracketright": "]",
    "asciicircum": "^", "underscore": "_", "grave": "`", "braceleft": "{",
    "bar": "|", "braceright": "}", "asciitilde": "~", "U2606": "☆",
}


def keymap(code):
    source = (SYMBOLS / code).read_text(encoding="utf-8")
    result = {}
    for key, body in re.findall(r"key\s+<([A-Z0-9]+)>\s*\{\s*\[([^\]]+)\]", source):
        values = []
        for symbol in body.split(",")[:2]:
            symbol = symbol.strip()
            if re.fullmatch(r"U[0-9a-fA-F]+", symbol):
                char = chr(int(symbol[1:], 16))
                if unicodedata.category(char) == "Co":
                    raise ValueError(f"{code} <{key}> still binds private-use {symbol}")
                values.append(char)
            else:
                values.append(ASCII.get(symbol, symbol))
        result[key] = values
    return result


def svg_for(code, title):
    mapping = keymap(code)
    width, height = 1800, 900
    out = [f'<svg xmlns="http://www.w3.org/2000/svg" width="{width}" height="{height}" viewBox="0 0 {width} {height}">', '<rect width="100%" height="100%" fill="#10151c"/>']
    out.append(f'<text x="70" y="68" fill="#f5f7fa" font-family="sans-serif" font-size="38" font-weight="700">{escape(title)}</text>')
    out.append('<text x="70" y="108" fill="#9da9b6" font-family="sans-serif" font-size="18">KeyMagic XKB port · center = unshifted · upper right = Shift</text>')
    y = 150
    for row_index, row in enumerate(ROWS):
        x = 70 + (30 if row_index in (1, 3) else 0)
        for label, code_name in row:
            w = 102 if len(label) == 1 else (165 if label in ("Backspace", "Caps", "Enter", "Shift") else (270 if label == "Space" else 115))
            out.append(f'<rect x="{x}" y="{y}" width="{w - 8}" height="105" rx="10" fill="#1d2936" stroke="#3f5162" stroke-width="2"/>')
            if code_name:
                outputs = mapping.get(code_name, [label, US_SHIFT.get(label, label.upper())])
                base = outputs[0] if outputs else ""
                shifted = outputs[1] if len(outputs) > 1 else ""
                out.append(f'<text x="{x + 13}" y="{y + 25}" fill="#91a4b5" font-family="sans-serif" font-size="16">{escape(label)}</text>')
                out.append(f'<text x="{x + (w - 8) / 2}" y="{y + 72}" text-anchor="middle" fill="#f6f8fa" font-family="{FONT}" font-size="29">{escape(base)}</text>')
                out.append(f'<text x="{x + w - 18}" y="{y + 25}" text-anchor="end" fill="#cfdae3" font-family="{FONT}" font-size="20">{escape(shifted)}</text>')
            else:
                out.append(f'<text x="{x + (w - 8) / 2}" y="{y + 63}" text-anchor="middle" fill="#aebbc7" font-family="sans-serif" font-size="18">{escape(label)}</text>')
            x += w
        y += 125
    out.append('<text x="70" y="760" fill="#d3dde5" font-family="sans-serif" font-size="19">Blank output = no character at that level. Unchanged keys use the US layout.</text>')
    out.append(f'<text x="70" y="800" fill="#9da9b6" font-family="sans-serif" font-size="16">Source: {(SYMBOLS / code).relative_to(ROOT).as_posix()}</text>')
    out.append('</svg>')
    return "\n".join(out)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--one-page", action="store_true", help="rebuild one-page PNG and JPEG references from Tecla screenshots")
    args = parser.parse_args()
    OUT.mkdir(parents=True, exist_ok=True)
    if args.one_page:
        from PIL import Image
        from PIL import ImageDraw, ImageFont

        def font(size, *names):
            for filename in names:
                try:
                    return ImageFont.truetype(filename, size)
                except OSError:
                    continue
            return ImageFont.load_default(size=size)

        title_font = font(42, "DejaVuSerif.ttf", "LiberationSerif-Regular.ttf", "Georgia.ttf")
        level_font = font(23, "DejaVuSans-Bold.ttf", "LiberationSans-Bold.ttf", "Arial Bold.ttf")
        label_font = font(16, "DejaVuSans.ttf", "LiberationSans-Regular.ttf", "Arial.ttf")
        pages = {
            **{code: (name, [
                ("Normal", f"{code}-tecla-normal.png"),
                ("Shift", f"{code}-tecla-shift.png"),
            ]) for code, name in LAYOUTS.items()},
            "blk": ("Pa'O", [
                ("Normal", "blk-normal.png"),
                ("Shift", "blk-shift.png"),
                ("AltGr", "blk-altgr.png"),
            ]),
        }
        one_page = OUT / "one-page"
        one_page.mkdir(parents=True, exist_ok=True)
        for code, (name, layers) in pages.items():
            page = Image.new("RGB", (880, 144 + len(layers) * 480), "#fbf9f5")
            draw = ImageDraw.Draw(page)
            ink, muted = "#302b26", "#695846"
            draw.text((40, 34), "KEYBOARD REFERENCE   /   XKB", font=label_font, fill=muted, anchor="lm")
            draw.text((840, 34), f"LAYOUT   /   {code}", font=label_font, fill=muted, anchor="rm")
            draw.text((40, 84), name, font=title_font, fill=ink, anchor="lm")
            hints = {"Normal": "No modifier", "Shift": "Hold Shift", "AltGr": "Hold Right Alt for digits"}
            for index, (label, filename) in enumerate(layers):
                y = 132 + index * 480
                draw.line((40, y, 839, y), fill="#bfb5a9")
                draw.text((40, y + 30), f"{index + 1:02}", font=label_font, fill=muted, anchor="lm")
                draw.text((80, y + 30), label, font=level_font, fill=ink, anchor="lm")
                draw.text((840, y + 30), hints[label], font=label_font, fill=muted, anchor="rm")
                with Image.open(OUT / filename) as screenshot:
                    screenshot = screenshot.convert("RGB")
                    if screenshot.size != (800, 400):
                        raise ValueError(f"unexpected Tecla screenshot size: {filename}")
                    page.paste(screenshot, (40, y + 56))
            page.save(one_page / f"{code}.png", optimize=True)
            page.save(one_page / f"{code}.jpg", quality=96, subsampling=0, optimize=True)
        return

    sheets = {code: svg_for(code, title) for code, title in LAYOUTS.items()}
    for code, sheet in sheets.items():
        (OUT / f"{code}.svg").write_text(sheet, encoding="utf-8")


if __name__ == "__main__":
    main()
