"""Cuts the teacher girl out of the lesson mockup, without its background.

python tool/cut_girl.py <mockup> (needs Pillow and numpy).
"""
import sys
from collections import deque

import numpy as np
from PIL import Image, ImageFilter

# Where she is in each picture, and up to where her pointing hand reaches.
POSES = {"girl_talk": (30, 640, 262, 896), "girl_sing": (545, 640, 784, 896)}


def cut(whole, box):
    image = whole.crop(box).convert("RGB")
    a = np.asarray(image).astype(int)
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    # Grass, sky, and the white bubble with its blue edge; never skin or hair.
    back = (g > r + 4) | (b > r + 4) | (a.min(axis=2) > 236)
    h, w = back.shape
    gone = np.zeros((h, w), bool)
    queue = deque(
        [(y, x) for y in range(h) for x in (0, w - 1)] + [(0, x) for x in range(w)]
    )
    while queue:
        y, x = queue.popleft()
        if 0 <= y < h and 0 <= x < w and back[y, x] and not gone[y, x]:
            gone[y, x] = True
            queue.extend([(y + 1, x), (y - 1, x), (y, x + 1), (y, x - 1)])
    # Only the largest piece is the girl.
    keep = np.asarray(Image.fromarray(np.uint8(~gone) * 255).filter(ImageFilter.MinFilter(3))) > 0
    best, seen = [], np.zeros((h, w), bool)
    for y0, x0 in zip(*np.nonzero(keep)):
        if seen[y0, x0]:
            continue
        seen[y0, x0] = True
        part, queue = [], deque([(y0, x0)])
        while queue:
            y, x = queue.popleft()
            part.append((y, x))
            for p in ((y + 1, x), (y - 1, x), (y, x + 1), (y, x - 1)):
                if 0 <= p[0] < h and 0 <= p[1] < w and keep[p] and not seen[p]:
                    seen[p] = True
                    queue.append(p)
        best = max(best, part, key=len)
    mask = np.zeros((h, w), np.uint8)
    for p in best:
        mask[p] = 255
    alpha = Image.fromarray(mask).filter(ImageFilter.GaussianBlur(0.7))
    image.putalpha(alpha)
    image = image.crop(alpha.getbbox())
    return image.resize((image.width * 2, image.height * 2), Image.LANCZOS)


if __name__ == "__main__":
    mockup = Image.open(sys.argv[1])
    for name, box in POSES.items():
        cut(mockup, box).save(f"assets/images/{name}.webp", quality=90)
