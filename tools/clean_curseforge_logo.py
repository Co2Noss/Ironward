"""Knock out flat canvas gray from the Ironward logo into a transparent PNG."""

from __future__ import annotations

import math
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
ASSETS = Path(
	r"C:\Users\Co2No\.grok\agent-host-daemon\projects\C-Users-Co2No-Ironward\assets"
)
OUT_DIR = ROOT / "docs"


def is_canvas_gray(r: int, g: int, b: int, br: float, bg: float, bb: float) -> bool:
	dr, dg, db = abs(r - br), abs(g - bg), abs(b - bb)
	# Flat near-gray canvas; keep textured metal even when dark.
	chroma = max(abs(r - g), abs(g - b), abs(r - b))
	return dr < 30 and dg < 30 and db < 30 and chroma < 16


def is_studio_green_bloom(r: int, g: int, b: int) -> bool:
	"""Soft green spill on the flat plate outside the seal — not emerald gem / vines."""
	if g < 55:
		return False
	gap = g - max(r, b)
	return gap >= 10 and r < 120 and b < 120


def knockout(path: Path, out_path: Path, size: int = 1024) -> Path:
	im = Image.open(path).convert("RGBA")
	w, h = im.size
	samples = [
		im.getpixel((2, 2)),
		im.getpixel((w - 3, 2)),
		im.getpixel((2, h - 3)),
		im.getpixel((w - 3, h - 3)),
	]
	br = sum(p[0] for p in samples) / 4
	bg = sum(p[1] for p in samples) / 4
	bb = sum(p[2] for p in samples) / 4
	px = im.load()
	cx, cy = w / 2, h / 2
	half = min(w, h) / 2
	# Knock out plate/bloom outside the seal; never crop arched title or banner.
	bloom_radius = half * 0.82

	for y in range(h):
		for x in range(w):
			r, g, b, a = px[x, y]
			dist = math.hypot(x - cx, y - cy)
			if is_canvas_gray(r, g, b, br, bg, bb):
				px[x, y] = (0, 0, 0, 0)
				continue
			if dist > bloom_radius and is_studio_green_bloom(r, g, b):
				px[x, y] = (0, 0, 0, 0)

	bbox = im.getbbox()
	if bbox:
		im = im.crop(bbox)

	side = max(im.size)
	pad = max(8, int(side * 0.10))
	canvas = Image.new("RGBA", (side + pad * 2, side + pad * 2), (0, 0, 0, 0))
	ox = (canvas.size[0] - im.size[0]) // 2
	oy = (canvas.size[1] - im.size[1]) // 2
	canvas.paste(im, (ox, oy), im)
	canvas = canvas.resize((size, size), Image.Resampling.LANCZOS)
	out_path.parent.mkdir(parents=True, exist_ok=True)
	canvas.save(out_path, "PNG")
	return out_path


def main() -> None:
	candidates = [
		ASSETS
		/ "Gemini_Generated_Image_sz6tvtsz6tvtsz6t-4ac343e3-50dc-4c64-9d2c-af6680b1e7ea.jpg",
		ASSETS / "Gemini_Generated_Image_qzgm5cqzgm5cqzgm-3c55fe78-d4b0-420f-a443-c4efeac8c4ea.jpg",
		ASSETS / "ironward-curseforge-logo.jpg",
		ASSETS / "Gemini_Generated_Image_qzgm5cqzgm5cqzgm-934c24fe-7eb0-4ccd-a014-0a94493043c4.jpg",
	]
	source = next((path for path in candidates if path.exists()), None)
	if source is None:
		raise SystemExit("No Ironward logo source found in assets/")
	primary = OUT_DIR / "ironward-curseforge-logo.png"
	icon = OUT_DIR / "ironward-curseforge-icon-512.png"
	site = ROOT / "site" / "assets"
	knockout(source, primary, 1024)
	Image.open(primary).resize((512, 512), Image.Resampling.LANCZOS).save(icon)
	site.mkdir(parents=True, exist_ok=True)
	logo = Image.open(primary).convert("RGBA")
	logo.save(site / "logo.png", "PNG")
	logo.resize((128, 128), Image.Resampling.LANCZOS).save(site / "favicon.png", "PNG")
	logo.resize((64, 64), Image.Resampling.LANCZOS).save(site / "icon-64.png", "PNG")
	print("source", source)
	print("wrote", primary, Image.open(primary).size, Image.open(primary).mode)
	print("wrote", icon)
	print("wrote", site / "logo.png")


if __name__ == "__main__":
	main()
