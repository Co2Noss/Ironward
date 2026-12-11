"""Crop Gemini achievement badge sheets into Ironward/Media/Achievements/{id}.png.

Takes a generous cell crop (full medallion including spikes), then scales it
down onto a padded transparent canvas so the rim is never flush with the edge.
"""

from PIL import Image
import os

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
ASSETS = os.path.join(
    os.path.expanduser("~"),
    ".grok",
    "agent-host-daemon",
    "projects",
    "C-Users-Co2No-Ironward",
    "assets",
)
SHEET1 = os.path.join(ASSETS, "image-4cf3f394-b17f-44ac-a0f6-950b45d9d32c.jpg")
SHEET2 = os.path.join(ASSETS, "image-22a06040-4198-4a93-87fd-fa804d0109d8.jpg")
OUT = os.path.join(ROOT, "Ironward", "Media", "Achievements")
SIZE = 128
PAD = 12

IDS_16 = [
    "first_steps_in_iron",
    "ironclad",
    "true_iron_resolve",
    "touch_of_emerald",
    "green_thumb",
    "minimalist_challenger",
    "tin_soldier",
    "pacifist_path",
    "working_stiff",
    "bloodthirsty_veteran",
    "custom_path",
    "close_call",
    "untouched",
    "thrifty_survivor",
    "tempered_at_sixty",
    "ironward_legend",
]


def export_padded(tile, path):
    tile = tile.convert("RGBA")
    w, h = tile.size
    side = min(w, h)
    left = (w - side) // 2
    top = (h - side) // 2
    tile = tile.crop((left, top, left + side, top + side))
    inner = SIZE - PAD * 2
    tile = tile.resize((inner, inner), Image.Resampling.LANCZOS)
    canvas = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    canvas.paste(tile, (PAD, PAD))
    canvas.save(path)


def main():
    os.makedirs(OUT, exist_ok=True)
    debug = os.path.join(OUT, "_debug_cell.png")
    if os.path.exists(debug):
        os.remove(debug)

    im = Image.open(SHEET1).convert("RGB")
    w, h = im.size
    margin_x, margin_y = 20, 14
    usable_w = w - 2 * margin_x
    usable_h = h - 2 * margin_y
    cell_w = usable_w / 4
    cell_h = usable_h / 4

    for i, ach_id in enumerate(IDS_16):
        col, row = i % 4, i // 4
        # Full cell minus a short label strip — keeps spikes inside the crop.
        x0 = int(margin_x + col * cell_w)
        y0 = int(margin_y + row * cell_h)
        x1 = int(margin_x + (col + 1) * cell_w)
        y1 = int(margin_y + row * cell_h + cell_h * 0.88)
        cell = im.crop((x0, y0, x1, y1))
        export_padded(cell, os.path.join(OUT, ach_id + ".png"))
        print(ach_id, (x0, y0, x1, y1), "cell", cell.size)

    im2 = Image.open(SHEET2).convert("RGB")
    w2, h2 = im2.size
    for i, ach_id in enumerate(["seventy_strong", "eighty_unbroken"]):
        half = w2 / 2
        x0 = int(i * half + half * 0.04)
        x1 = int((i + 1) * half - half * 0.04)
        y0 = int(h2 * 0.04)
        y1 = int(h2 * 0.96)
        cell = im2.crop((x0, y0, x1, y1))
        export_padded(cell, os.path.join(OUT, ach_id + ".png"))
        print(ach_id, (x0, y0, x1, y1), "cell", cell.size)

    print("exported", len([f for f in os.listdir(OUT) if f.endswith(".png")]), "pngs")


if __name__ == "__main__":
    main()
