"""Strip white plates from achievement badges and force circular alpha."""

from PIL import Image, ImageDraw, ImageChops
import os

OUT = os.path.join(os.path.abspath(os.path.join(os.path.dirname(__file__), "..")), "Ironward", "Media", "Achievements")


def clean(im):
	im = im.convert("RGBA")
	w, h = im.size
	px = im.load()
	for y in range(h):
		for x in range(w):
			r, g, b, a = px[x, y]
			if a < 10:
				px[x, y] = (0, 0, 0, 0)
				continue
			# Paper-white / light gray generator plates → transparent.
			if r >= 210 and g >= 210 and b >= 210:
				px[x, y] = (0, 0, 0, 0)
				continue
			# Opaque near-black padding → transparent.
			if r <= 18 and g <= 18 and b <= 18:
				px[x, y] = (0, 0, 0, 0)

	mask = Image.new("L", (w, h), 0)
	inset = max(2, int(min(w, h) * 0.02))
	ImageDraw.Draw(mask).ellipse((inset, inset, w - 1 - inset, h - 1 - inset), fill=255)
	r, g, b, a = im.split()
	a = ImageChops.multiply(a, mask)
	return Image.merge("RGBA", (r, g, b, a))


def main():
	for name in sorted(os.listdir(OUT)):
		if not name.endswith(".png"):
			continue
		path = os.path.join(OUT, name)
		fixed = clean(Image.open(path))
		fixed.save(path)
		fixed.save(os.path.join(OUT, name[:-4] + ".tga"))
		white = 0
		for r, g, b, a in fixed.getdata():
			if a > 10 and r >= 210 and g >= 210 and b >= 210:
				white += 1
		print(f"{name}: remaining whiteish={white}")


if __name__ == "__main__":
	main()
