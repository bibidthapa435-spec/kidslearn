"""Draws the app icon: a smiling star over the Himalaya.

Run from the project folder: python tool/make_icon.py (needs Pillow).
"""
import math
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter

S = 1728  # Four times the largest size, then made smaller for smooth edges.
RES = Path("android/app/src/main/res")


def gradient(size, top, bottom):
    column = Image.new("RGB", (1, size))
    for y in range(size):
        t = y / (size - 1)
        column.putpixel((0, y), tuple(round(a + (b - a) * t) for a, b in zip(top, bottom)))
    return column.resize((size, size))


def at(*points):
    return [(x * S, y * S) for x, y in points]


def scene():
    image = gradient(S, (42, 160, 252), (190, 232, 255))
    d = ImageDraw.Draw(image)
    for x, y, blue in ((0.27, 0.34, (126, 163, 214)), (0.76, 0.3, (112, 150, 204))):
        d.polygon(at((x - 0.33, y + 0.5), (x, y), (x + 0.33, y + 0.5)), fill=blue)
        snow = ((0, 0), (0.092, 0.14), (0.045, 0.115), (0, 0.17), (-0.045, 0.115), (-0.092, 0.14))
        d.polygon(at(*((x + dx, y + dy) for dx, dy in snow)), fill="white")
    d.ellipse([-0.5 * S, 0.66 * S, 0.8 * S, 1.6 * S], fill=(120, 200, 80))
    d.ellipse([0.25 * S, 0.7 * S, 1.6 * S, 1.7 * S], fill=(88, 178, 66))
    return image


def star_mask(radius, rounding):
    """A star with soft points, as a blurred shape cut at half strength."""
    mask = Image.new("L", (S, S), 0)
    points = []
    for i in range(10):
        r = radius if i % 2 == 0 else radius * 0.58
        angle = -math.pi / 2 + i * math.pi / 5
        points.append((S / 2 + r * S * math.cos(angle), 0.515 * S + r * S * math.sin(angle)))
    ImageDraw.Draw(mask).polygon(points, fill=255)
    soft = mask.filter(ImageFilter.GaussianBlur(rounding * S))
    return soft.point(lambda v: max(0, min(255, (v - 112) * 16)))


def face(d, ink, cheeks):
    for x in (0.43, 0.57):
        d.ellipse([(x - 0.024) * S, 0.465 * S, (x + 0.024) * S, 0.535 * S], fill=ink)
        if cheeks:
            d.ellipse([(x - 0.006) * S, 0.474 * S, (x + 0.014) * S, 0.494 * S], fill="white")
    d.chord([0.445 * S, 0.49 * S, 0.555 * S, 0.605 * S], 15, 165, fill=ink)
    if cheeks:
        for x in (0.37, 0.63):
            d.ellipse([(x - 0.026) * S, 0.54 * S, (x + 0.026) * S, 0.578 * S], fill=(255, 150, 110))


def star():
    image = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    edge, body = star_mask(0.345, 0.022), star_mask(0.305, 0.02)
    shadow = ImageChops.offset(edge, 0, int(0.014 * S)).filter(ImageFilter.GaussianBlur(0.012 * S))
    image.paste((20, 60, 110), (0, 0), shadow.point(lambda v: v * 90 // 255))
    white = Image.new("RGBA", (S, S), "white")
    white.putalpha(edge)
    gold = gradient(S, (255, 236, 110), (255, 164, 20)).convert("RGBA")
    gold.putalpha(body)
    image = Image.alpha_composite(Image.alpha_composite(image, white), gold)
    face(ImageDraw.Draw(image), (88, 44, 12), cheeks=True)
    return smaller(image)


def smaller(image):
    """Inside the circle that every phone's icon shape keeps."""
    size = round(S * 0.84)
    result = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    gap = (S - size) // 2
    result.paste(image.resize((size, size), Image.LANCZOS), (gap, gap))
    return result


def silhouette():
    """One colour, for phones that tint every icon to match the wallpaper."""
    mask = star_mask(0.33, 0.02)
    face(ImageDraw.Draw(mask), 0, cheeks=False)
    image = Image.new("RGBA", (S, S), (0, 0, 0, 255))
    image.putalpha(mask)
    return smaller(image)


def save(image, path, size):
    path.parent.mkdir(parents=True, exist_ok=True)
    image.resize((size, size), Image.LANCZOS).save(path, optimize=True)


def main():
    back, front = scene(), star()
    save(back, RES / "mipmap-xxxhdpi/ic_launcher_background.png", 432)
    save(front, RES / "mipmap-xxxhdpi/ic_launcher_foreground.png", 432)
    save(silhouette(), RES / "mipmap-xxxhdpi/ic_launcher_monochrome.png", 432)

    whole = Image.alpha_composite(back.convert("RGBA"), front)
    # What a phone shows is the middle two thirds.
    middle = whole.crop([S // 6, S // 6, S - S // 6, S - S // 6])
    corners = Image.new("L", middle.size, 0)
    ImageDraw.Draw(corners).rounded_rectangle([0, 0, *middle.size], middle.width * 0.22, fill=255)
    rounded = middle.copy()
    rounded.putalpha(corners)
    for name, size in (("mdpi", 48), ("hdpi", 72), ("xhdpi", 96), ("xxhdpi", 144), ("xxxhdpi", 192)):
        save(rounded, RES / f"mipmap-{name}/ic_launcher.png", size)
    save(rounded, Path("assets/images/logo.png"), 512)
    web = Path("web")
    save(rounded, web / "favicon.png", 48)
    for size in (192, 512):
        save(rounded, web / f"icons/Icon-{size}.png", size)
        save(whole.convert("RGB"), web / f"icons/Icon-maskable-{size}.png", size)
    return rounded


if __name__ == "__main__":
    main()
