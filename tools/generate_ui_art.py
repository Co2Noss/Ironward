"""Generate custom forged-iron + emerald UI art textures for Ironward.

Produces uncompressed 32-bit RGBA .tga files with power-of-two dimensions in
Ironward/Media/UI/ for WoW Retail BackdropTemplate frames, buttons, tabs, and headers.

WoW BackdropTemplate edgeFile 8-slice strip layout (128x16, eight 16x16 tiles):
  0: Left edge   (outer on left, inner on right, tiles vertically)
  1: Right edge  (inner on left, outer on right, tiles vertically)
  2: Top edge    (rotated 90 deg by WoW: left=outer/top, right=inner/bottom)
  3: Bottom edge (rotated 90 deg by WoW: left=inner/top, right=outer/bottom)
  4: Top-Left corner
  5: Top-Right corner
  6: Bottom-Left corner
  7: Bottom-Right corner
"""

import math
import os
import random

from PIL import Image

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
OUT_DIR = os.path.join(ROOT, "Ironward", "Media", "UI")

# Ironward forged-iron + emerald palette (aligned with Ironward/Lua/Theme.lua)
IRON_VOID = (10, 14, 18)
IRON_DARK = (19, 26, 31)
IRON_MID = (32, 44, 53)
IRON_STEEL = (54, 70, 82)
IRON_LIGHT = (88, 108, 122)
IRON_SPEC = (124, 146, 160)

EMERALD_DEEP = (18, 76, 44)
EMERALD_MID = (34, 150, 80)
EMERALD_BRIGHT = (46, 207, 106)
EMERALD_GLOW = (94, 242, 148)


def clamp(v, lo=0, hi=255):
    return max(lo, min(hi, int(round(v))))


def lerp_rgb(a, b, t):
    return (
        clamp(a[0] + (b[0] - a[0]) * t),
        clamp(a[1] + (b[1] - a[1]) * t),
        clamp(a[2] + (b[2] - a[2]) * t),
    )


def save_tga(img, name):
    """Save an RGBA image as an uncompressed 32-bit TGA."""
    os.makedirs(OUT_DIR, exist_ok=True)
    rgba = img.convert("RGBA")
    w, h = rgba.size
    assert (w & (w - 1)) == 0 and (h & (h - 1)) == 0, f"{name}: non-POT {w}x{h}"
    dest = os.path.join(OUT_DIR, name)
    rgba.save(dest, format="TGA", compression=None)
    return dest


def make_tileable_iron(size, base_rgb, grain_amp, hammer_amp, seed):
    """Generate a seamlessly tileable dark hammered-iron texture."""
    rng = random.Random(seed)
    img = Image.new("RGBA", (size, size))
    px = img.load()

    # Periodic hammered dimple centers (wrapped toroidally)
    dimples = []
    num_dimples = max(12, (size // 32) * 8)
    for _ in range(num_dimples):
        dimples.append((
            rng.uniform(0, size),
            rng.uniform(0, size),
            rng.uniform(size * 0.08, size * 0.18),
            rng.uniform(-1.0, 1.0),
        ))

    two_pi = 2.0 * math.pi
    for y in range(size):
        ny = y / size
        # Subtle periodic brushed-metal horizontal streak
        streak = (
            math.sin(ny * two_pi * 6.0 + 0.4) * 0.4
            + math.sin(ny * two_pi * 19.0 + 1.7) * 0.35
            + math.sin(ny * two_pi * 37.0 + 2.9) * 0.25
        )
        for x in range(size):
            nx = x / size
            # Hammered dimple field (toroidal distance)
            h_val = 0.0
            for cx, cy, rad, sign in dimples:
                dx = abs(x - cx)
                dy = abs(y - cy)
                if dx > size * 0.5:
                    dx = size - dx
                if dy > size * 0.5:
                    dy = size - dy
                d2 = dx * dx + dy * dy
                r2 = rad * rad
                if d2 < r2:
                    t = 1.0 - d2 / r2
                    h_val += sign * t * t

            # Fine periodic micro-grain
            grain = (
                math.sin((nx * 13.0 + ny * 7.0) * two_pi) * 0.35
                + math.cos((nx * 29.0 - ny * 17.0) * two_pi) * 0.35
                + rng.uniform(-0.6, 0.6)
            )

            delta = h_val * hammer_amp + streak * (grain_amp * 0.45) + grain * grain_amp
            r = clamp(base_rgb[0] + delta * 0.85)
            g = clamp(base_rgb[1] + delta * 0.95)
            b = clamp(base_rgb[2] + delta * 1.05)
            px[x, y] = (r, g, b, 255)

    return img


def build_edge_strip(profile, corner_rivet=None, accent_rgb=None):
    """Build a 128x16 WoW BackdropTemplate 8-slice edgeFile strip.

    profile: list of 16 (r, g, b, a) tuples from outer edge (0) to inner edge (15).
    corner_rivet: optional (r, g, b) rivet body color; the rivet's top-left pixel
        is always IRON_SPEC so every rivet reads as lit from the top-left.
    accent_rgb: optional (r, g, b) corner inlay line.
    """
    S = 16
    strip = Image.new("RGBA", (S * 8, S), (0, 0, 0, 0))
    px = strip.load()

    # Slice 0: Left edge (x=0 outer -> x=15 inner)
    for y in range(S):
        for x in range(S):
            px[0 * S + x, y] = profile[x]

    # Slice 1: Right edge (x=0 inner -> x=15 outer)
    for y in range(S):
        for x in range(S):
            px[1 * S + x, y] = profile[S - 1 - x]

    # Slice 2: Top edge (WoW rotates 90 deg: x=0 outer/top -> x=15 inner/bottom)
    for y in range(S):
        for x in range(S):
            px[2 * S + x, y] = profile[x]

    # Slice 3: Bottom edge (WoW rotates 90 deg: x=0 inner/top -> x=15 outer/bottom)
    for y in range(S):
        for x in range(S):
            px[3 * S + x, y] = profile[S - 1 - x]

    # Corners (Slices 4..7): mitered profile using min distance to outer edges
    def draw_corner(slice_idx, flip_x, flip_y):
        ox = slice_idx * S
        for y in range(S):
            for x in range(S):
                dx = (S - 1 - x) if flip_x else x
                dy = (S - 1 - y) if flip_y else y
                d = min(dx, dy)
                if dx == 0 and dy == 0:
                    px[ox + x, y] = (0, 0, 0, 0)
                else:
                    px[ox + x, y] = profile[d]

        # Forged corner rivet: 2x2 body at (3..4, 3..4) with a lit top-left
        # pixel and a shadow on the bottom-right, plus an optional inlay.
        if corner_rivet is not None:
            for y in range(S):
                for x in range(S):
                    dx = (S - 1 - x) if flip_x else x
                    dy = (S - 1 - y) if flip_y else y
                    if (dx, dy) == (3, 3):
                        px[ox + x, y] = (*IRON_SPEC, 255)
                    elif (dx, dy) in ((4, 3), (3, 4), (4, 4)):
                        px[ox + x, y] = (*corner_rivet, 255)
                    elif (dx, dy) in ((5, 4), (4, 5)):
                        px[ox + x, y] = (*IRON_VOID, 255)
                    elif accent_rgb is not None and (dx, dy) in ((2, 6), (6, 2)):
                        px[ox + x, y] = (*accent_rgb, 255)

    draw_corner(4, False, False)  # TL
    draw_corner(5, True, False)   # TR
    draw_corner(6, False, True)   # BL
    draw_corner(7, True, True)    # BR

    return strip


def make_window_border():
    """Beveled forged-iron outer window border with a lit top edge and emerald inlay."""
    profile = [(0, 0, 0, 0)] * 16
    profile[0] = (*IRON_VOID, 255)
    profile[1] = (*IRON_LIGHT, 255)
    profile[2] = (*IRON_STEEL, 255)
    profile[3] = (*IRON_MID, 255)
    profile[4] = (*IRON_DARK, 255)
    profile[5] = (*EMERALD_MID, 255)
    profile[6] = (*IRON_DARK, 255)
    profile[7] = (*IRON_VOID, 220)
    profile[8] = (*IRON_VOID, 90)
    return build_edge_strip(profile, corner_rivet=IRON_SPEC, accent_rgb=EMERALD_BRIGHT)


def make_panel_border():
    """Thinner recessed forged-iron border for inner panels and scroll areas."""
    profile = [(0, 0, 0, 0)] * 16
    profile[0] = (*IRON_VOID, 255)
    profile[1] = (*IRON_LIGHT, 255)
    profile[2] = (*IRON_STEEL, 255)
    profile[3] = (*IRON_MID, 255)
    profile[4] = (*IRON_VOID, 160)
    return build_edge_strip(profile, corner_rivet=IRON_LIGHT, accent_rgb=None)


def make_hud_border():
    """Compact forged-iron HUD border with a bright emerald edge highlight."""
    profile = [(0, 0, 0, 0)] * 16
    profile[0] = (*IRON_VOID, 255)
    profile[1] = (*EMERALD_BRIGHT, 255)
    profile[2] = (*IRON_STEEL, 255)
    profile[3] = (*IRON_MID, 255)
    profile[4] = (*IRON_VOID, 180)
    return build_edge_strip(profile, corner_rivet=EMERALD_GLOW, accent_rgb=EMERALD_BRIGHT)


def make_toast_border():
    """Forged-iron achievement toast border with a glowing emerald outer edge."""
    profile = [(0, 0, 0, 0)] * 16
    profile[0] = (*IRON_VOID, 255)
    profile[1] = (*EMERALD_GLOW, 255)
    profile[2] = (*EMERALD_BRIGHT, 255)
    profile[3] = (*EMERALD_DEEP, 255)
    profile[4] = (*IRON_MID, 255)
    profile[5] = (*IRON_STEEL, 255)
    profile[6] = (*IRON_VOID, 200)
    return build_edge_strip(profile, corner_rivet=IRON_SPEC, accent_rgb=EMERALD_GLOW)


def make_header_bar(noise=None):
    """256x32 forged-iron title bar: hammered face, riveted ends, emerald hairlines."""
    w, h = 256, 32
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    px = img.load()
    npx = noise.load() if noise is not None else None
    nw, nh = noise.size if noise is not None else (1, 1)
    for y in range(h):
        ny = y / (h - 1)
        if y == 0:
            row_rgb = IRON_VOID
            alpha = 255
        elif y == 1:
            row_rgb = EMERALD_MID
            alpha = 230
        elif y == h - 2:
            row_rgb = EMERALD_BRIGHT
            alpha = 255
        elif y == h - 1:
            row_rgb = IRON_VOID
            alpha = 255
        else:
            # Brushed iron gradient, brighter near the top third
            t = 1.0 - abs(ny - 0.35) * 1.4
            t = max(0.0, min(1.0, t))
            row_rgb = lerp_rgb(IRON_DARK, IRON_MID, t * 0.85)
            alpha = 248

        for x in range(w):
            nx = abs((x / (w - 1)) * 2.0 - 1.0)
            boost = (1.0 - nx * nx) * 8.0
            if y in (1, h - 2):
                # Emerald hairline glows brighter toward the center
                em = lerp_rgb(EMERALD_DEEP, EMERALD_BRIGHT if y == h - 2 else EMERALD_MID, 1.0 - nx * 0.65)
                px[x, y] = (*em, alpha)
            else:
                hammer = (npx[x % nw, y % nh][0] - 128) * 0.45 if npx is not None else 0.0
                px[x, y] = (
                    clamp(row_rgb[0] + boost * 0.7 + hammer * 0.85),
                    clamp(row_rgb[1] + boost * 0.9 + hammer * 0.95),
                    clamp(row_rgb[2] + boost * 1.0 + hammer * 1.05),
                    alpha,
                )

    # Riveted ends: 2x2 rivets, lit top-left pixel, shadowed bottom-right.
    for cx in (10, w - 12):
        for dy in range(2):
            for dx in range(2):
                color = IRON_SPEC if (dx, dy) == (0, 0) else IRON_LIGHT
                px[cx + dx, 12 + dy] = (*color, 255)
        px[cx + 2, 13] = (*IRON_VOID, 255)
        px[cx + 1, 14] = (*IRON_VOID, 255)
    return img


def make_beveled_button(top_rgb, bot_rgb, border_rgb, highlight_rgb, accent_bar=None, noise=None):
    """256x64 forged-iron button: hammered face, lit top bevel, dark inner shadow."""
    w, h = 256, 64
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    px = img.load()
    npx = noise.load() if noise is not None else None
    nw, nh = noise.size if noise is not None else (1, 1)
    for y in range(h):
        ny = y / (h - 1)
        base = lerp_rgb(top_rgb, bot_rgb, ny)
        for x in range(w):
            # Cut 1px outer corners for clean forged bevel
            if (x == 0 or x == w - 1) and (y == 0 or y == h - 1):
                px[x, y] = (0, 0, 0, 0)
                continue
            if x == 0 or x == w - 1 or y == 0 or y == h - 1:
                px[x, y] = (*IRON_VOID, 255)
            elif x == 1 or x == w - 2 or y == 1 or y == h - 2:
                px[x, y] = (*border_rgb, 255)
            elif y == 2 and 2 <= x <= w - 3:
                px[x, y] = (*highlight_rgb, 255)
            elif y == 3 and 2 <= x <= w - 3:
                px[x, y] = (*lerp_rgb(base, highlight_rgb, 0.35), 255)
            elif y == h - 3 and 2 <= x <= w - 3:
                px[x, y] = (*IRON_VOID, 235)
            elif accent_bar is not None and (x == 2 or x == 3) and 4 <= y <= h - 5:
                px[x, y] = (*accent_bar, 255)
            else:
                # Horizontal sheen plus hammered face
                nx = abs((x / (w - 1)) * 2.0 - 1.0)
                sheen = (1.0 - nx * nx) * 6.0
                hammer = (npx[x % nw, y % nh][0] - 128) * 0.45 if npx is not None else 0.0
                px[x, y] = (
                    clamp(base[0] + sheen * 0.7 + hammer * 0.85),
                    clamp(base[1] + sheen * 0.9 + hammer * 0.95),
                    clamp(base[2] + sheen * 1.0 + hammer * 1.05),
                    250,
                )
    return img


def make_tab(active, noise=None):
    """256x64 forged-iron tab with a glowing emerald active indicator."""
    w, h = 256, 64
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    px = img.load()
    npx = noise.load() if noise is not None else None
    nw, nh = noise.size if noise is not None else (1, 1)

    if active:
        top_rgb = (30, 56, 48)
        bot_rgb = (18, 30, 34)
        border_rgb = EMERALD_MID
        top_glow = EMERALD_GLOW
    else:
        top_rgb = (24, 34, 41)
        bot_rgb = (14, 20, 25)
        border_rgb = IRON_STEEL
        top_glow = IRON_LIGHT

    for y in range(h):
        ny = y / (h - 1)
        base = lerp_rgb(top_rgb, bot_rgb, ny)
        for x in range(w):
            # Rounded top corners (2px chamfer)
            if (y == 0 and (x < 2 or x > w - 3)) or (y == 1 and (x == 0 or x == w - 1)):
                px[x, y] = (0, 0, 0, 0)
                continue
            if x == 0 or x == w - 1 or y == 0:
                px[x, y] = (*IRON_VOID, 255)
            elif y == h - 1:
                px[x, y] = (*(EMERALD_BRIGHT if active else IRON_VOID), 255)
            elif x == 1 or x == w - 2 or y == 1:
                px[x, y] = (*border_rgb, 255)
            elif y == 2 and 2 <= x <= w - 3:
                px[x, y] = (*top_glow, 255)
            elif active and y >= h - 4 and 2 <= x <= w - 3:
                # Glowing emerald bottom indicator bar
                nx = abs((x / (w - 1)) * 2.0 - 1.0)
                glow = lerp_rgb(EMERALD_MID, EMERALD_GLOW, 1.0 - nx * 0.6)
                px[x, y] = (*glow, 255)
            else:
                hammer = (npx[x % nw, y % nh][0] - 128) * 0.35 if npx is not None else 0.0
                px[x, y] = (
                    clamp(base[0] + hammer * 0.85),
                    clamp(base[1] + hammer * 0.95),
                    clamp(base[2] + hammer * 1.05),
                    250 if active else 235,
                )
    return img


def main():
    # Shared hammered-iron noise for header, buttons, and tabs (tiled by modulo).
    iron_noise = make_tileable_iron(128, (128, 128, 128), grain_amp=5.0, hammer_amp=12.0, seed=404)
    assets = [
        ("window_border.tga", make_window_border()),
        ("window_bg.tga", make_tileable_iron(256, IRON_DARK, grain_amp=6.0, hammer_amp=13.0, seed=101)),
        ("panel_border.tga", make_panel_border()),
        ("panel_bg.tga", make_tileable_iron(128, (14, 20, 24), grain_amp=4.0, hammer_amp=9.0, seed=202)),
        ("header_bar.tga", make_header_bar(noise=iron_noise)),
        ("button_normal.tga", make_beveled_button(IRON_MID, IRON_DARK, IRON_STEEL, IRON_LIGHT, noise=iron_noise)),
        ("button_hover.tga", make_beveled_button((38, 56, 62), (22, 34, 40), EMERALD_MID, EMERALD_BRIGHT, noise=iron_noise)),
        ("button_accent.tga", make_beveled_button(EMERALD_MID, EMERALD_DEEP, EMERALD_BRIGHT, EMERALD_GLOW, accent_bar=EMERALD_GLOW, noise=iron_noise)),
        ("tab_inactive.tga", make_tab(active=False, noise=iron_noise)),
        ("tab_active.tga", make_tab(active=True, noise=iron_noise)),
        ("toast_border.tga", make_toast_border()),
        ("hud_border.tga", make_hud_border()),
    ]

    for name, img in assets:
        dest = save_tga(img, name)
        size_bytes = os.path.getsize(dest)
        w, h = img.size
        print(f"wrote {name:20s} {w:3d}x{h:<3d} {size_bytes:7d} bytes")


if __name__ == "__main__":
    main()
