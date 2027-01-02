"""Cuts the pictures for Home out of its mockup, without their backgrounds.

python tool/cut_home_art.py <mockup> (needs Pillow and numpy).
"""
import sys
from collections import deque
from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter

# Each picture's place, and how far its background may stray from the colours
# found along the edge of that place.
PICTURES = {
    "owl": ((40, 76, 160, 194), 42),
    "boy": ((36, 202, 346, 493), 40),
    "book": ((48, 508, 308, 668), 26),
    "blocks": ((52, 800, 200, 932), 22),
    "palette": ((664, 820, 806, 932), 40),
    "elephant": ((70, 1048, 244, 1190), 44),
    "apple": ((360, 1046, 492, 1190), 34),
    "globe": ((626, 1046, 770, 1190), 30),
    "board": ((72, 1394, 242, 1510), 44),
    "megaphone": ((350, 1390, 504, 1518), 44),
    "pencil": ((624, 1386, 768, 1518), 40),
    "puzzle": ((24, 710, 92, 774), 34),
    "gamepad": ((20, 1296, 104, 1356), 34),
    "gift": ((384, 1618, 470, 1708), 44),
}


def cut(whole, box, far):
    image = whole.crop(box).convert("RGB")
    a = np.asarray(image).astype(int)
    h, w, _ = a.shape
    edge = np.concatenate([a[0], a[:, 0], a[:, -1], a[-1] if box[3] != 493 else a[0]])
    edge = np.unique(edge // 8, axis=0) * 8 + 4
    near = np.full((h, w), 9999.0)
    for colour in edge:
        near = np.minimum(near, np.sqrt(((a - colour) ** 2).sum(axis=2)))
    back = near < far
    gone = np.zeros((h, w), bool)
    queue = deque([(y, x) for y in range(h) for x in (0, w - 1)] + [(y, x) for x in range(w) for y in (0, h - 1)])
    while queue:
        y, x = queue.popleft()
        if 0 <= y < h and 0 <= x < w and back[y, x] and not gone[y, x]:
            gone[y, x] = True
            queue.extend([(y + 1, x), (y - 1, x), (y, x + 1), (y, x - 1)])
    keep = ~gone
    keep = np.asarray(Image.fromarray(np.uint8(keep) * 255).filter(ImageFilter.MinFilter(3))) > 0
    parts, seen = [], np.zeros((h, w), bool)
    for start in zip(*np.nonzero(keep)):
        if seen[start]:
            continue
        seen[start] = True
        part, queue = [], deque([start])
        while queue:
            y, x = queue.popleft()
            part.append((y, x))
            for p in ((y + 1, x), (y - 1, x), (y, x + 1), (y, x - 1)):
                if 0 <= p[0] < h and 0 <= p[1] < w and keep[p] and not seen[p]:
                    seen[p] = True
                    queue.append(p)
        parts.append(part)
    mask = np.zeros((h, w), np.uint8)
    for p in max(parts, key=len):
        mask[p] = 255
    alpha = Image.fromarray(mask).filter(ImageFilter.GaussianBlur(0.8))
    image.putalpha(alpha)
    image = image.crop(alpha.getbbox())
    return image.resize((image.width * 2, image.height * 2), Image.LANCZOS)


if __name__ == "__main__":
    mockup = Image.open(sys.argv[1])
    print(mockup.size)
    Path("assets/images/home").mkdir(exist_ok=True)
    for name, (box, far) in PICTURES.items():
        cut(mockup, box, far).save(f"assets/images/home/{name}.webp", quality=90)
