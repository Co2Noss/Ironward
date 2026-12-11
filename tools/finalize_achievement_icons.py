"""Convert regenerated ach-*.jpg badges into padded transparent PNGs.

Keeps the full generated square (no second circular crop that clips crowns /
sword tips), knocks out the near-black backdrop, and adds padding.
"""

from PIL import Image
import os

ASSETS = os.path.join(
    os.path.expanduser("~"),
    ".grok",
    "agent-host-daemon",
    "projects",
    "C-Users-Co2No-Ironward",
    "assets",
)
OUT = os.path.join(os.path.abspath(os.path.join(os.path.dirname(__file__), "..")), "Ironward", "Media", "Achievements")
SIZE = 128
PAD = 18

IDS = [
    "first_steps_in_iron",
    "ironclad",
    "true_iron_resolve",
    "touch_of_emerald",
    "green_thumb",
    "clad_in_emerald",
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
    "seventy_strong",
    "eighty_unbroken",
    "ironward_legend",
]


def knockout_backdrop(im, dark=22, light=210):
    im = im.convert("RGBA")
    pixels = im.load()
    w, h = im.size
    for y in range(h):
        for x in range(w):
            r, g, b, a = pixels[x, y]
            if r <= dark and g <= dark and b <= dark:
                pixels[x, y] = (0, 0, 0, 0)
            elif r >= light and g >= light and b >= light:
                # Generator plates are often paper-white behind the medallion.
                pixels[x, y] = (0, 0, 0, 0)
    return im


def main():
    os.makedirs(OUT, exist_ok=True)
    for ach_id in IDS:
        src = os.path.join(ASSETS, f"ach-{ach_id}.jpg")
        if not os.path.exists(src):
            print("missing", src)
            continue
        im = Image.open(src).convert("RGBA")
        w, h = im.size
        side = min(w, h)
        left = (w - side) // 2
        top = (h - side) // 2
        im = im.crop((left, top, left + side, top + side))
        im = knockout_backdrop(im)
        inner = SIZE - PAD * 2
        im = im.resize((inner, inner), Image.Resampling.LANCZOS)
        canvas = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
        canvas.paste(im, (PAD, PAD), im)
        dest = os.path.join(OUT, ach_id + ".png")
        canvas.save(dest)
        print("wrote", os.path.basename(dest))


if __name__ == "__main__":
    main()
