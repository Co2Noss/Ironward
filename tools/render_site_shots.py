"""Fake Ironward UI screenshots for the site. Demo names only.

Method (reuse for another addon):
1. Define palette + layout sizes (panel, text, accents).
2. Draw rounded panels / rows / buttons with ImageDraw.
3. Composite real addon art (logo, ruleset badges, achievement icons) with alpha_composite.
4. Use demo names/copy only.
5. Export PNG to screenshots/ and site/assets/.
"""

from __future__ import annotations

from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[1]
MEDIA = ROOT / "Ironward" / "Media"
SITE = ROOT / "site" / "assets"
SHOTS = ROOT / "screenshots"
FONTS = Path(r"C:\Windows\Fonts")

# Ironward dark theme (site + in-game emerald look).
BG = (10, 13, 16, 255)
PANEL = (19, 26, 31, 255)
PANEL_2 = (15, 21, 25, 255)
ROW = (22, 30, 36, 255)
FIELD = (12, 18, 22, 255)
EDGE = (46, 207, 106, 255)
EDGE_SOFT = (34, 48, 58, 255)
TEXT = (230, 236, 239, 255)
MUTED = (147, 163, 173, 255)
GOLD = (230, 191, 111, 255)
OK = (78, 242, 132, 255)
YELLOW = (255, 210, 74, 255)
RED = (255, 90, 82, 255)


def font(size: int, bold: bool = False) -> ImageFont.FreeTypeFont:
	name = "segoeuib.ttf" if bold else "segoeui.ttf"
	return ImageFont.truetype(str(FONTS / name), size)


def load_rgba(path: Path, size: int | None = None) -> Image.Image:
	image = Image.open(path).convert("RGBA")
	if size is not None:
		image = image.resize((size, size), Image.Resampling.LANCZOS)
	return image


def logo(size: int) -> Image.Image:
	return load_rgba(SITE / "logo.png", size)


def ruleset_logo(key: str, size: int) -> Image.Image:
	# Prefer TGA (in-game), fall back to site feat art when needed.
	candidates = [
		MEDIA / "Logos" / f"Logo{key}.tga",
		MEDIA / "Logos" / f"Logo{key}.png",
	]
	for path in candidates:
		if path.exists():
			return load_rgba(path, size)
	return logo(size)


def achievement(name: str, size: int) -> Image.Image:
	for ext in (".png", ".tga"):
		path = MEDIA / "Achievements" / f"{name}{ext}"
		if path.exists():
			return load_rgba(path, size)
	raise FileNotFoundError(name)


def paste(base: Image.Image, image: Image.Image, xy: tuple[int, int]) -> None:
	base.alpha_composite(image, xy)


def rr(draw: ImageDraw.ImageDraw, box, radius, fill, outline=None, width: int = 1) -> None:
	draw.rounded_rectangle(box, radius=radius, fill=fill, outline=outline, width=width)


def label(draw: ImageDraw.ImageDraw, xy, text: str, face, fill) -> None:
	draw.text(xy, text, font=face, fill=fill)


def btn(draw: ImageDraw.ImageDraw, box, text: str, face, *, accent: bool = False) -> None:
	fill = (36, 28, 14, 255) if accent else FIELD
	outline = GOLD if accent else EDGE_SOFT
	rr(draw, box, 7, fill, outline, 1)
	tw = draw.textlength(text, font=face)
	x = box[0] + (box[2] - box[0] - tw) / 2
	y = box[1] + (box[3] - box[1] - face.size) / 2 - 1
	label(draw, (x, y), text, face, GOLD if accent else TEXT)


def pill(draw: ImageDraw.ImageDraw, xy, text: str, face, color) -> None:
	pad_x, pad_y = 8, 3
	tw = draw.textlength(text, font=face)
	box = (xy[0], xy[1], xy[0] + tw + pad_x * 2, xy[1] + face.size + pad_y * 2)
	rr(draw, box, 999, (*color[:3], 36), color, 1)
	label(draw, (xy[0] + pad_x, xy[1] + pad_y - 1), text, face, color)


def hub_overview() -> Image.Image:
	w, h = 1280, 760
	image = Image.new("RGBA", (w, h), BG)
	draw = ImageDraw.Draw(image)

	# Floating status dashboard (left).
	hx, hy, hw, hh = 36, 70, 280, 168
	rr(draw, (hx, hy, hx + hw, hy + hh), 10, PANEL, EDGE, 2)
	draw.rectangle((hx + 1, hy + 1, hx + 5, hy + hh - 1), fill=OK)
	paste(image, ruleset_logo("Greenman", 34), (hx + 16, hy + 14))
	label(draw, (hx + 60, hy + 16), "Green Man", font(16, True), TEXT)
	pill(draw, (hx + 188, hy + 16), "OK", font(12, True), OK)
	label(draw, (hx + 60, hy + 42), "Level 42", font(13), MUTED)
	label(draw, (hx + 16, hy + 78), "• No active warnings", font(12), OK)
	label(draw, (hx + 16, hy + 100), "• Green required by 20 — met", font(12), MUTED)
	label(draw, (hx + 16, hy + 122), "• Challenge locked for this toon", font(12), MUTED)
	label(draw, (hx + 16, hy + hh - 28), "Draggable  |  Click: hub", font(11), MUTED)

	# Main hub.
	mx, my, mw, mh = 340, 36, 900, 690
	rr(draw, (mx, my, mx + mw, my + mh), 14, PANEL, EDGE_SOFT, 2)
	paste(image, logo(48), (mx + 18, my + 14))
	label(draw, (mx + 78, my + 16), "IRONWARD CHALLENGE GUARD", font(18, True), TEXT)
	label(draw, (mx + 78, my + 42), "CHALLENGE GUARD", font(12), GOLD)
	pill(draw, (mx + mw - 188, my + 20), "OK", font(12, True), OK)
	label(draw, (mx + mw - 148, my + 22), "Green Man  |  Level 42", font(13), TEXT)

	# Tabs
	tabs = [
		("Overview & Log", True),
		("Gear Upgrades", False),
		("Achievements", False),
		("Characters", False),
		("Changes", False),
		("Rules & Settings", False),
	]
	tx = mx + 18
	ty = my + 72
	for name, active in tabs:
		tw = int(draw.textlength(name, font=font(12, active))) + 20
		rr(draw, (tx, ty, tx + tw, ty + 28), 6, ROW if active else FIELD, EDGE if active else EDGE_SOFT, 1)
		label(draw, (tx + 10, ty + 6), name, font(12, active), TEXT if active else MUTED)
		tx += tw + 6

	# Content panels
	left = mx + 18
	top = ty + 44
	rr(draw, (left, top, left + 420, top + 210), 10, PANEL_2, EDGE_SOFT, 1)
	label(draw, (left + 14, top + 12), "ACTIVE CHALLENGE", font(11, True), MUTED)
	paste(image, ruleset_logo("Greenman", 40), (left + 14, top + 40))
	label(draw, (left + 66, top + 42), "Green Man", font(16, True), TEXT)
	pill(draw, (left + 66, top + 68), "OK", font(11, True), OK)
	label(draw, (left + 14, top + 108), "Solo green run. Green or lower, no gems/", font(12), MUTED)
	label(draw, (left + 14, top + 128), "enchants. All green by 20. No groups,", font(12), MUTED)
	label(draw, (left + 14, top + 148), "dungeons, raids, delves, or BGs.", font(12), MUTED)
	label(draw, (left + 14, top + 178), "Locked for this character.", font(12), GOLD)

	rr(draw, (left + 436, top, left + 864, top + 210), 10, PANEL_2, EDGE_SOFT, 1)
	label(draw, (left + 450, top + 12), "CHARACTER", font(11, True), MUTED)
	label(draw, (left + 450, top + 42), "Level: 42    Deaths: 0    Kills: 318", font(13), TEXT)
	label(draw, (left + 450, top + 68), "Greens equipped: 6    Warnings: 0", font(13), TEXT)
	label(draw, (left + 450, top + 94), "Achievements: 18 / 99", font(13), TEXT)
	label(draw, (left + 450, top + 128), "Weakest slot: Wrist (ilvl 41)", font(12), MUTED)
	label(draw, (left + 450, top + 152), "Profile rule: Uncommon quality cap", font(12), MUTED)
	label(draw, (left + 450, top + 172), "  |  green required by 20", font(12), MUTED)

	# Activity log + control
	rr(draw, (left, top + 226, left + 560, top + 520), 10, PANEL_2, EDGE_SOFT, 1)
	label(draw, (left + 14, top + 238), "ACTIVITY LOG", font(11, True), MUTED)
	logs = [
		("[green] Achievement earned: Touch of Emerald", OK),
		("[green] Achievement earned: Green Man: Level 40", OK),
		("[yellow] Challenge locked: Green Man.", YELLOW),
		("[green] First green equipped before level 20.", OK),
		("[yellow] Rescan: kit clean for Green Man.", YELLOW),
	]
	ly = top + 268
	for line, color in logs:
		label(draw, (left + 14, ly), "12/06 16:40  " + line, font(12), color)
		ly += 26

	rr(draw, (left + 576, top + 226, left + 864, top + 520), 10, PANEL_2, EDGE_SOFT, 1)
	label(draw, (left + 590, top + 238), "CONTROL", font(11, True), MUTED)
	btn(draw, (left + 590, top + 280, left + 760, top + 310), "Refresh scan", font(13))
	btn(draw, (left + 590, top + 322, left + 730, top + 352), "Clear log", font(13))
	btn(draw, (left + 590, top + 364, left + 780, top + 394), "WoW Challenges", font(13), accent=True)
	label(draw, (left + 590, top + 420), "From level 10, register on", font(12), MUTED)
	label(draw, (left + 590, top + 440), "wowchallenges.com for the", font(12), MUTED)
	label(draw, (left + 590, top + 460), "community leaderboard.", font(12), MUTED)

	return image


def challenge_picker() -> Image.Image:
	w, h = 1100, 820
	image = Image.new("RGBA", (w, h), BG)
	draw = ImageDraw.Draw(image)

	px, py, pw, ph = 120, 40, 860, 740
	rr(draw, (px, py, px + pw, py + ph), 14, PANEL, EDGE_SOFT, 2)
	paste(image, logo(56), (px + 18, py + 12))
	label(draw, (px + 88, py + 18), "CHOOSE YOUR CHALLENGE", font(20, True), TEXT)
	label(draw, (px + 88, py + 48), "Above level 20, Lock needs a clean rules check for the selected preset.", font(13), MUTED)

	rows = [
		("Ironman", "Iron Man", False),
		("Ironteam", "Iron Team", False),
		("Greenman", "Green Man", True),
		("Greenteam", "Green Team", False),
		("Tinman", "Tin Man", False),
		("Pacifist", "Pacifist", False),
		("Workingman", "Working Man", False),
		("Bloodthirsty", "Bloodthirsty", False),
		("Bloodteam", "Blood Team", False),
	]
	list_y = py + 90
	rr(draw, (px + 24, list_y, px + pw - 24, list_y + 34 * len(rows) + 16), 10, PANEL_2, EDGE_SOFT, 1)
	y = list_y + 10
	for key, name, selected in rows:
		box = (px + 36, y, px + pw - 36, y + 28)
		rr(draw, box, 6, ROW if selected else FIELD, EDGE if selected else EDGE_SOFT, 1)
		paste(image, ruleset_logo(key, 20), (box[0] + 8, box[1] + 4))
		label(draw, (box[0] + 36, box[1] + 5), name, font(13, selected), TEXT)
		y += 34

	desc_y = list_y + 34 * len(rows) + 32
	label(draw, (px + 28, desc_y), "Solo green run. Green or lower, no gems/enchants, all green by 20.", font(13), MUTED)
	label(draw, (px + 28, desc_y + 22), "No groups, dungeons, raids, delves, BGs, professions, food buffs, or potions.", font(13), MUTED)

	label(draw, (px + 28, desc_y + 58), "Ready to lock — this character passes Green Man rules.", font(13, True), OK)
	label(draw, (px + 28, desc_y + 84), "Above level 20, your character must pass all active rules for the", font(12), MUTED)
	label(draw, (px + 28, desc_y + 104), "selected challenge before you can lock it.", font(12), MUTED)

	btn(draw, (px + 28, py + ph - 56, px + 200, py + ph - 24), "Lock challenge", font(14, True), accent=True)
	btn(draw, (px + 212, py + ph - 56, px + 308, py + ph - 24), "Rescan", font(14))
	btn(draw, (px + pw - 168, py + ph - 56, px + pw - 28, py + ph - 24), "Decide later", font(14))
	return image


def achievements_tab() -> Image.Image:
	w, h = 1180, 720
	image = Image.new("RGBA", (w, h), BG)
	draw = ImageDraw.Draw(image)

	mx, my, mw, mh = 40, 30, 1100, 660
	rr(draw, (mx, my, mx + mw, my + mh), 14, PANEL, EDGE_SOFT, 2)
	paste(image, logo(42), (mx + 18, my + 14))
	label(draw, (mx + 72, my + 18), "IRONWARD", font(18, True), TEXT)
	label(draw, (mx + 72, my + 42), "Achievements  ·  My challenge", font(13), MUTED)
	label(draw, (mx + mw - 160, my + 24), "18 / 99 earned", font(13), GOLD)

	filters = ["All", "Earned", "Unearned", "My challenge", "Rescan"]
	fx = mx + 18
	for index, name in enumerate(filters):
		active = name == "My challenge"
		tw = int(draw.textlength(name, font=font(12, active))) + 18
		rr(draw, (fx, my + 72, fx + tw, my + 98), 6, ROW if active else FIELD, EDGE if active else EDGE_SOFT, 1)
		label(draw, (fx + 9, my + 78), name, font(12, active), TEXT if active else MUTED)
		fx += tw + 6

	entries = [
		("touch_of_emerald", "Touch of Emerald", "Green Man", "Equip your first Uncommon before level 20.", True, "1 / 1"),
		("minimalist_challenger", "Minimalist Challenger", "Green Man", "Reach level 40 with 3 or fewer greens equipped.", True, "40 / 40"),
		("Greenman", "Green Man: Level 40", "Green Man", "Reach level 40 on a Green Man character.", True, "40 / 40"),
		("Greenman", "Green Man: Level 50", "Green Man", "Reach level 50 on a Green Man character.", False, "42 / 50"),
		("tempered_at_sixty", "Tempered at Sixty", "Legacy", "Reach level 60 on any challenge profile.", False, "42 / 60"),
	]
	y = my + 120
	for icon_key, title, category, desc, earned, progress in entries:
		rr(draw, (mx + 18, y, mx + mw - 18, y + 88), 10, PANEL_2, EDGE if earned else EDGE_SOFT, 1)
		try:
			if icon_key in ("Greenman", "Ironman"):
				icon = ruleset_logo(icon_key, 56)
			else:
				icon = achievement(icon_key, 56)
			paste(image, icon, (mx + 34, y + 16))
		except FileNotFoundError:
			rr(draw, (mx + 34, y + 16, mx + 90, y + 72), 8, FIELD, EDGE_SOFT, 1)
		label(draw, (mx + 110, y + 14), title, font(15, True), TEXT)
		label(draw, (mx + 110, y + 38), category + "  ·  " + desc, font(12), MUTED)
		status = "Earned" if earned else "Unearned"
		color = OK if earned else MUTED
		label(draw, (mx + mw - 210, y + 18), status, font(13, True), color)
		label(draw, (mx + mw - 210, y + 44), progress, font(12), MUTED)
		# Progress bar
		bx0, bx1 = mx + 110, mx + mw - 230
		by0, by1 = y + 64, y + 72
		rr(draw, (bx0, by0, bx1, by1), 4, FIELD, EDGE_SOFT, 1)
		cur, total = [int(part.strip()) for part in progress.split("/")]
		fill_w = int((bx1 - bx0 - 2) * min(1.0, cur / max(1, total)))
		if fill_w > 0:
			rr(draw, (bx0 + 1, by0 + 1, bx0 + 1 + fill_w, by1 - 1), 3, EDGE if earned else GOLD, None, 0)
		y += 100

	return image


def status_hud() -> Image.Image:
	w, h = 640, 280
	image = Image.new("RGBA", (w, h), (0, 0, 0, 0))
	draw = ImageDraw.Draw(image)
	rr(draw, (20, 20, w - 20, h - 20), 12, PANEL, EDGE, 2)
	draw.rectangle((21, 21, 26, h - 21), fill=YELLOW)
	paste(image, ruleset_logo("Ironteam", 42), (40, 40))
	label(draw, (96, 42), "Iron Team", font(18, True), TEXT)
	pill(draw, (96, 72), "WARN", font(12, True), YELLOW)
	label(draw, (96, 100), "Level 28", font(14), MUTED)
	label(draw, (40, 140), "• Food buff active — not allowed on Iron Team", font(13), YELLOW)
	label(draw, (40, 164), "• Leave the buff or strip before a clean rescan", font(13), MUTED)
	label(draw, (40, h - 52), "Draggable  |  Click: hub  |  Right-click: settings", font(12), MUTED)
	return image


def toast_card() -> Image.Image:
	w, h = 720, 220
	image = Image.new("RGBA", (w, h), (0, 0, 0, 0))
	draw = ImageDraw.Draw(image)
	rr(draw, (24, 24, w - 24, h - 24), 14, PANEL, GOLD, 2)
	paste(image, achievement("first_steps_in_iron", 96), (48, 52))
	label(draw, (168, 56), "ACHIEVEMENT EARNED", font(12, True), GOLD)
	label(draw, (168, 84), "First Steps in Iron", font(22, True), TEXT)
	label(draw, (168, 124), "Reach level 10 with zero rule violations.", font(14), MUTED)
	label(draw, (168, 154), "Iron Man  ·  +10 points", font(13), OK)
	return image


def main() -> None:
	SITE.mkdir(parents=True, exist_ok=True)
	SHOTS.mkdir(parents=True, exist_ok=True)
	images = {
		"hub-overview.png": hub_overview(),
		"challenge-picker.png": challenge_picker(),
		"achievements.png": achievements_tab(),
		"status-hud.png": status_hud(),
		"toast.png": toast_card(),
	}
	for name, image in images.items():
		image.save(SITE / name)
		image.save(SHOTS / name)
		print(name, image.size)


if __name__ == "__main__":
	main()
