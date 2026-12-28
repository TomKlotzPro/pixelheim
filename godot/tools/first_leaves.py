"""The leaves of the trees on the book's first page and in the saves: a crown
in a few great clumps lit from the upper left, quiet in their shade, single
leaves drawn where the light falls. The leaves' shapes and colours are the
classes' own (book_art.KINDS).
"""
import math
import random

import numpy as np
from PIL import Image

from book_art import KINDS, TALL, WIDE

LIGHT = (-0.52, -0.68, 0.52)
# The clumps of a crown: where in it (its middle 0, its edge 1) and how big a
# part of its height, the ones behind first.
YOUNG = ((-0.02, -0.56, 0.4), (-0.5, -0.32, 0.44), (0.46, -0.36, 0.44), (-0.46, 0.2, 0.4), (0.02, -0.06, 0.5), (0.5, 0.14, 0.42), (-0.12, 0.5, 0.36), (0.34, 0.54, 0.34))
GROWN = ((-0.1, -0.5, 0.44), (0.32, -0.46, 0.46), (-0.48, -0.36, 0.46), (0.66, -0.2, 0.44), (-0.74, 0.04, 0.38), (0.08, -0.1, 0.52), (-0.32, 0.06, 0.48), (0.46, 0.1, 0.46), (0.76, 0.28, 0.34),
         (-0.62, 0.44, 0.36), (-0.12, 0.46, 0.38), (0.28, 0.48, 0.34))
# A leaf of each cut; turned over, every other one.
LEAF = {
    "round": (".##.", "####", "###.", "#..."),
    "cloud": (".#.", "###", ".#."),
    "puff": (".###", "####", "##.."),
    "needle": ("#..#.", ".##..", ".##.#", "...#."),
    "maple": ("..#..", "#.#.#", "#####", ".###.", "..#.."),
    "willow": ("#..", "##.", ".#.", ".##", "..#", "..#"),
    "wisps": ("##..", ".###", "..#."),
}


def _mixed(a, b, k):
    return tuple(round(x + (y - x) * k) for x, y in zip(a, b))


def _clumpy(wide, tall, seed):
    """Smooth lumps between 0 and 1, `wide` by `tall` pixels each."""
    rnd = np.random.RandomState(seed)
    grid = rnd.rand(int(TALL / tall) + 3, int(WIDE / wide) + 3)
    ys, xs = np.arange(TALL) / tall, np.arange(WIDE) / wide
    y0, x0 = ys.astype(int), xs.astype(int)
    fy, fx = (ys - y0)[:, None], (xs - x0)[None]
    fy, fx = fy * fy * (3 - 2 * fy), fx * fx * (3 - 2 * fx)
    a, b = grid[y0][:, x0], grid[y0][:, x0 + 1]
    c, d = grid[y0 + 1][:, x0], grid[y0 + 1][:, x0 + 1]
    return (a * (1 - fx) + b * fx) * (1 - fy) + (c * (1 - fx) + d * fx) * fy


def clumps_of(shape, middle, reach):
    wide = 1.35 if reach[0] > reach[1] * 1.3 else 1.0
    return [(middle[0] + x * reach[0], middle[1] + y * reach[1], r * reach[1] * wide, r * reach[1]) for x, y, r in shape]


def foliage(img: Image.Image, role: str, clumps: list, seed: int, box: tuple = None) -> None:
    """The clumps [(x, y, half width, half height)] painted over `img`. `box`:
    fill that box, no edge drawn round it."""
    kind, rnd = KINDS[role], random.Random(seed)
    cut = kind["cut"]
    if cut == "wisps" and box is None:
        # The dead tree keeps but tufts, its boughs bare between them.
        clumps = [(x, y, rx * 0.74, ry * 0.74) for x, y, rx, ry in clumps]
    leaf = np.array([[c == "#" for c in row] for row in LEAF[cut]])
    out = np.asarray(img).copy()
    under = np.zeros((TALL, WIDE), bool)
    room = np.ones((TALL, WIDE), bool)
    if box:
        room[:] = False
        room[box[1]:box[3], box[0]:box[2]] = True
    ys, xs = np.mgrid[0:TALL, 0:WIDE]
    lumps, wide_lumps = _clumpy(6, 4, seed), _clumpy(11, 8, seed + 1)
    # One colour for the tree, a second and a third for some of its clumps.
    first, second, third = (kind["leaves"][i] for i in sorted(range(4), key=lambda i: -kind["pick"].count(i))[:3])
    patches = _clumpy(34, 26, seed + 2)
    table = np.array([[(*t, 255) for t in (_mixed(h[0], (255, 250, 214), 0.25), *h, _mixed(h[3], kind["line"], 0.55))] for h in (first, second, third)], np.uint8)
    left, right = min(c[0] - c[2] for c in clumps), max(c[0] + c[2] for c in clumps)
    top, foot = min(c[1] - c[3] for c in clumps), max(c[1] + c[3] for c in clumps)
    # The whole crown's own light: its top left in the sun, its foot in shade.
    turn = ((xs - (left + right) / 2) / (right - left) * 0.9 + (ys - (top + foot) / 2) / (foot - top) * 2.2) if box is None else (ys - ys) * 1.0

    def stamp(shape, x, y, by, on=None):
        """A leaf in the tone of where it lies, `by` lighter or darker."""
        # `hue` and `level` are the clump's at hand.
        h, w = shape.shape
        iy, ix = min(TALL - 1, max(0, round(y))), min(WIDE - 1, max(0, round(x)))
        tone = table[hue, max(0, min(5, int(math.floor(level[iy, ix] + by))))]
        x, y = round(x) - w // 2, round(y) - h // 2
        if x < 0 or y < 0 or x + w > WIDE or y + h > TALL:
            return
        m = shape & room[y:y + h, x:x + w]
        if on is not None:
            m = m & on[y:y + h, x:x + w]
        out[y:y + h, x:x + w][m] = tone
        under[y:y + h, x:x + w] |= m

    for n, (cx, cy, rx, ry) in enumerate(clumps):
        d = ((xs - cx) / rx) ** 2 + ((ys - cy) / ry) ** 2
        lit = (xs - cx) / rx * LIGHT[0] + (ys - cy) / ry * LIGHT[1] + np.sqrt(np.clip(1 - d, 0, 1)) * LIGHT[2]
        level = 3.35 - lit * 2.2 + turn + (lumps - 0.5) * 1.3
        here = patches[min(TALL - 1, max(0, round(cy))), min(WIDE - 1, max(0, round(cx)))]
        hue = 2 if here > 0.68 else 1 if here < 0.36 else 0
        shape = d + (wide_lumps - 0.5) * 1.1 < 0.9
        # What it stands before lies in its shade.
        shade = under & room & ((((xs - cx - 1) / (rx + 2.4)) ** 2 + ((ys - cy - 2) / (ry + 2.6)) ** 2) + (wide_lumps - 0.5) * 1.1 < 0.95)
        out[shade] = table[hue, 5]
        m = shape & room
        out[m] = table[hue][np.clip(np.floor(level), 1, 5).astype(int)][m]
        under |= m

        # Its edge, leaf by leaf.
        edge = m & ~(np.roll(m, 1, 0) & np.roll(m, -1, 0) & np.roll(m, 1, 1) & np.roll(m, -1, 1))
        for y, x in np.argwhere(edge):
            if rnd.random() < 0.34:
                stamp(leaf if rnd.random() < 0.5 else leaf[:, ::-1], x, y, 0)
        # The leaves one can tell apart: many in the light, few in the shade.
        for _ in range(int(rx * ry / 5.0)):
            a, k = rnd.random() * 2 * math.pi, rnd.random() ** 0.5
            x, y = cx + math.cos(a) * rx * k, cy + math.sin(a) * ry * k
            iy, ix = min(TALL - 1, max(0, round(y))), min(WIDE - 1, max(0, round(x)))
            if not m[iy, ix] or rnd.random() > (1.0 if level[iy, ix] < 3 else 0.4 if level[iy, ix] < 4.4 else 0.1):
                continue
            one = leaf if rnd.random() < 0.5 else leaf[:, ::-1]
            stamp(one, x + 1, y + 1, 1, under)
            stamp(one, x, y, -1, under)
    if box is None:
        # The pen goes round the whole crown once.
        edge = np.zeros_like(under)
        for sy, sx in ((0, 1), (0, -1), (1, 0), (-1, 0)):
            edge |= np.roll(under, (sy, sx), (0, 1))
        out[edge & ~under] = (*kind["line"], 255)
    img.paste(Image.fromarray(out, "RGBA"))
