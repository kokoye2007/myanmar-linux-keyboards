"""Render the Pa'O direct table on a US keyboard, without an IBus session."""

from pathlib import Path
from unicodedata import category

from PIL import Image, ImageDraw, ImageFont, features

HERE = Path(__file__).resolve().parent
TABLE = HERE.parents[3] / "scripts/karen/pa-o/ibus-table/pao-karen.txt"
BASE = ("`1234567890-=", "qwertyuiop[]\\", "asdfghjkl;'", "zxcvbnm,./")
SHIFT = ('~!@#$%^&*()_+', 'QWERTYUIOP{}|', 'ASDFGHJKL:"', 'ZXCVBNM<>?')


def read_table() -> dict[str, str]:
    lines = TABLE.read_text(encoding="utf-8").splitlines()
    start = lines.index("BEGIN_TABLE") + 1
    mappings = {}
    for line in lines[start:lines.index("END_TABLE", start)]:
        if not line.strip() or line.startswith("###"):
            continue
        key, output, _ = line.split("\t")
        if key in mappings or not output or key not in set("".join(BASE + SHIFT)):
            raise ValueError(f"Unexpected table row: {line!r}")
        mappings[key] = output
    if not mappings:
        raise ValueError("Empty Pa'O mapping table")
    return mappings


def render() -> None:
    mappings = read_table()
    if not features.check("raqm"):
        raise RuntimeError("Pillow needs libraqm for Myanmar text shaping")
    latin = ImageFont.truetype("DejaVuSans.ttf", 19)
    myanmar = ImageFont.truetype("NotoSansMyanmar-Regular.ttf", 36)
    image = Image.new("RGB", (1480, 1010), "#f4f6f5")
    draw = ImageDraw.Draw(image)
    draw.text((32, 18), "Pa'O Karen  /  IBus direct table", font=latin.font_variant(size=36), fill="#163835")
    draw.text((32, 72), "Small: US input key     Large: output     Dotted circle: mark carrier only     Gray key: no table entry", font=latin, fill="#385854")
    for panel, (title, rows) in enumerate((("Base", BASE), ("Shift", SHIFT))):
        top = 125 + panel * 442
        draw.text((32, top), title, font=latin.font_variant(size=26), fill="#205954")
        for row, keys in enumerate(rows):
            y = top + 46 + row * 94
            for col, key in enumerate(keys):
                x = (32, 84, 110, 162)[row] + 104 * col
                output = mappings.get(key)
                draw.rounded_rectangle((x, y, x + 98, y + 88), radius=6,
                                       fill="white" if output else "#d8dfdd", outline="#b7c6c3")
                draw.text((x + 7, y + 4), key, font=latin, fill="#4c6662")
                if output is None:
                    continue
                text = ("\u25cc" if category(output[0]).startswith("M") else "") + output
                font = latin.font_variant(size=36) if text.isascii() else myanmar
                left, upper, right, lower = font.getbbox(text)
                draw.text((x + (98 - right - left) // 2, y + 54 - (upper + lower) // 2),
                          text, font=font, fill="#142e2b")
    image.save(HERE / "layout.png")


if __name__ == "__main__":
    render()
