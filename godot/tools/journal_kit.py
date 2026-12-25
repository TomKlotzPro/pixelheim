"""The courier's field book: paper, pen and wash for journal_art.py. One art
pixel is three on the canvas. Reads map_ink.py (the map's stamps) and nothing
else: no picture, no font."""
import importlib.util
import math
import random
import os
import sys

sys.dont_write_bytecode = True
from PIL import Image, ImageChops, ImageDraw

_here = os.path.dirname(os.path.abspath(__file__))
if not os.path.exists(_here + "/map_ink.py"):  # until both scripts live in godot/tools
    _here = os.path.expanduser("~/playground/pixelheim/godot/tools")
_spec = importlib.util.spec_from_file_location("map_ink", _here + "/map_ink.py")
map_ink = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(map_ink)
sys.dont_write_bytecode = True
S, W, H = 3, 427, 240


def hx(code):
    return tuple(int(code[i:i + 2], 16) for i in (0, 2, 4))


INK, FADED, LAMP, NIGHT = hx("3a2414"), hx("7d5f3e"), hx("b03a1e"), hx("1c120a")
GAIN = hx("2f6b22")
PENCIL, PENCIL_LT = hx("a98f68"), hx("c9b288")
PAPER = [hx(c) for c in ("f6e8c3", "f1e0b5", "ead6a6", "dfc692", "cfb079", "b28f5a", "8d6a3f")]
BRASS = [hx(c) for c in ("f6dc8a", "d9a441", "8a6420")]


# Masks: a page-sized L image, 255 where it is.
def blank():
    return Image.new("L", (W, H), 0)


def shift(m, dx, dy):
    out = blank()
    out.paste(m, (dx, dy))
    return out


AND, OR, SUB = ImageChops.darker, ImageChops.lighter, ImageChops.subtract


def grow(m, n=1):
    for _ in range(n):
        m = OR(OR(OR(OR(m, shift(m, 1, 0)), shift(m, -1, 0)), shift(m, 0, 1)), shift(m, 0, -1))
    return m


def shrink(m, n=1):
    return ImageChops.invert(grow(ImageChops.invert(m), n))


def poly(points):
    m = blank()
    ImageDraw.Draw(m).polygon([(round(x), round(y)) for x, y in points], fill=255, outline=255)
    return m


def disc(cx, cy, r, ry=None):
    m, ry = blank(), ry or r
    px = m.load()
    for y in range(max(0, int(cy - ry - 1)), min(H, int(cy + ry + 2))):
        for x in range(max(0, int(cx - r - 1)), min(W, int(cx + r + 2))):
            if ((x - cx) / r) ** 2 + ((y - cy) / ry) ** 2 <= 1.0:
                px[x, y] = 255
    return m


def spline(pts, n=10, closed=False):
    """Catmull-Rom through points of any dimension."""
    out, k = [], len(pts)
    at = (lambda i: pts[i % k]) if closed else (lambda i: pts[max(0, min(k - 1, i))])
    for i in range(k if closed else k - 1):
        a, b, c, d = at(i - 1), at(i), at(i + 1), at(i + 2)
        for s in range(n):
            t = s / n
            out.append(tuple(0.5 * (2 * q + (r - p) * t + (2 * p - 5 * q + 4 * r - u) * t * t + (3 * q - p - 3 * r + u) * t ** 3)
                             for p, q, r, u in zip(a, b, c, d)))
    if not closed:
        out.append(tuple(pts[-1]))
    return out


def blob(pts, n=8):
    return poly(spline(pts, n, True))


def limb(pts, n=14):
    """A tapering stroke: points (x, y, radius)."""
    m = blank()
    d = ImageDraw.Draw(m)
    for x, y, r in spline(pts, n):
        if r < 0.8:
            d.point((round(x), round(y)), fill=255)
        else:
            d.ellipse([round(x - r), round(y - r), round(x + r), round(y + r)], fill=255)
    return m


def noise(scale, seed):
    """Smooth noise over the page, 0..255."""
    rnd = random.Random(seed)
    w, h = int(W / scale) + 3, int(H / scale) + 3
    small = Image.new("L", (w, h))
    small.putdata([rnd.randrange(256) for _ in range(w * h)])
    return small.resize((int(w * scale), int(h * scale)), Image.BICUBIC).crop((0, 0, W, H))


def over(img, level):
    return img.point(lambda v: 255 if v > level else 0)


def put(img, m, color):
    img.paste(color, (0, 0, W, H), m)


def wash(img, m, color, k):
    """Colour let into the paper: `k` of it."""
    img.paste(color, (0, 0, W, H), m.point(lambda v: int(v * k)))


def mix(a, b, t):
    return tuple(round(p + (q - p) * t) for p, q in zip(a, b))


def cel(img, m, tones, turn=3, edge=True):
    """A shape in four tones: lit top left, shaded low right."""
    put(img, m, tones[1])
    put(img, SUB(m, shift(m, -turn, -turn)), tones[2])
    if edge:
        put(img, SUB(m, shift(m, -1, -1)), tones[3])
    lit = SUB(shift(m, 1, 1), shift(m, turn, turn))
    put(img, AND(lit, m), tones[0])


def pen(img, m, color=INK):
    put(img, SUB(grow(m), m), color)


def part(img, m, tones, turn=3, line=INK, heavy=False):
    """A piece inked round, then washed."""
    if heavy:
        put(img, shift(grow(m), 1, 1), line)
    pen(img, m, line)
    cel(img, m, tones, turn)


def hatch(img, m, color=INK, step=4, slope=1):
    px, mp = img.load(), m.load()
    box = m.getbbox()
    if box:
        for y in range(box[1], box[3]):
            for x in range(box[0], box[2]):
                if mp[x, y] and (x + slope * y) % step == 0:
                    px[x, y] = color


def stroke(img, pts, color, gap=0, dash=0, n=12):
    """A one-pixel pen line along a spline, dashed `dash` on, `gap` off."""
    line, last = [], None
    pts = spline(pts, n) if len(pts) > 2 else pts
    for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
        steps = max(1, round(max(abs(x1 - x0), abs(y1 - y0))))
        for i in range(steps + 1):
            p = (round(x0 + (x1 - x0) * i / steps), round(y0 + (y1 - y0) * i / steps))
            if p != last:
                line.append(p)
                last = p
    px = img.load()
    for i, (x, y) in enumerate(line):
        if (not gap or i % (dash + gap) < dash) and 0 <= x < W and 0 <= y < H:
            px[x, y] = color
    return line


def ring(cx, cy, r):
    """The pixels of a circle one pixel thick, in order round it."""
    seen, out = set(), []
    n = max(16, int(r * 14))
    for i in range(n):
        a = -math.pi / 2 + 2 * math.pi * i / n
        p = (round(cx + r * math.cos(a)), round(cy + r * math.sin(a)))
        if p not in seen:
            seen.add(p)
            out.append(p)
    return out


def dots(img, points, color, dash=1, gap=0):
    px = img.load()
    for i, (x, y) in enumerate(points):
        if (not gap or i % (dash + gap) < dash) and 0 <= x < W and 0 <= y < H:
            px[x, y] = color


# Small drawings, a letter a pixel.
LETTERS = {
    "K": INK, "k": hx("6b4a2c"), "W": hx("fffaea"), "w": hx("e2cfa2"), "P": hx("f1e0b5"),
    "R": LAMP, "r": hx("d8623e"), "q": hx("7c2414"), "Y": hx("f6dc8a"), "y": hx("d9a441"), "z": hx("a06a24"),
    "T": hx("b47c44"), "t": hx("8c5a2e"), "u": hx("5e3b1d"),
    "G": hx("8fae52"), "g": hx("5f8440"), "h": hx("c3d27c"), "d": hx("3f6236"),
    "B": hx("6d93a8"), "b": hx("3f5f7c"), "c": hx("b4d0d6"), "N": hx("1f2638"), "n": hx("4a5878"),
    "p": hx("e9a9a0"), "v": hx("8a5fb8"), "V": hx("bfa0de"), "M": hx("d6d8de"), "m": hx("9aa0b2"), "D": hx("626880"),
}


def sprite(rows, line=None):
    rows = rows.strip("\n").split("\n")
    art = Image.new("RGBA", (max(map(len, rows)) + 2, len(rows) + 2), (0, 0, 0, 0))
    px = art.load()
    for y, row in enumerate(rows):
        for x, c in enumerate(row):
            if c != ".":
                px[x + 1, y + 1] = LETTERS[c] + (255,)
    if line:
        solid = [(x, y) for y in range(art.height) for x in range(art.width) if px[x, y][3]]
        for x, y in solid:
            for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                if not px[x + i, y + j][3]:
                    px[x + i, y + j] = line + (255,)
    return art


def stamp(img, art, x, y, flip=False, middle=True):
    if flip:
        art = art.transpose(Image.FLIP_LEFT_RIGHT)
    if middle:
        x, y = round(x - art.width / 2), round(y - art.height / 2)
    img.paste(art.convert("RGB"), (round(x), round(y)), art.getchannel("A"))


def pencilled(art, dark=PENCIL, pale=PENCIL_LT):
    """An icon as it is before the ink: its outline and its darks."""
    out = Image.new("RGBA", art.size, (0, 0, 0, 0))
    a, o = art.load(), out.load()
    for y in range(art.height):
        for x in range(art.width):
            if a[x, y][3] < 128:
                continue
            rim = any(not (0 <= x + i < art.width and 0 <= y + j < art.height) or a[x + i, y + j][3] < 128
                      for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1)))
            lum = sum(a[x, y][:3]) / 3
            if rim:
                o[x, y] = dark + (255,)
            elif lum < 110:
                o[x, y] = (dark if (x + y) % 2 else pale) + (255,)
            elif lum < 170 and (x + y) % 3 == 0:
                o[x, y] = pale + (255,)
    return out


LEAF = """
...h...
..hGg..
.hGgGg.
..hgg..
hGGgGGg
.hGgGg.
..hgg..
.GGgGg.
..hgg..
...g...
...u...
"""
# The book.
LEFT, TOP, RIGHT, FOOT, FOLD = 12, 7, 414, 211, 213


def paper_tones(seed=3):
    """The sheet's tones, as steps of PAPER: mottled, worn at the edges,
    turning into the fold."""
    a, b, c = noise(46, seed), noise(17, seed + 1), noise(4, seed + 2)
    pa, pb, pc = a.load(), b.load(), c.load()
    img = Image.new("RGB", (W, H))
    px = img.load()
    for y in range(H):
        for x in range(W):
            dark = 0.9 + (pa[x, y] - 128) / 128 * 0.75 + (pb[x, y] - 128) / 128 * 0.45 + (pc[x, y] - 128) / 128 * 0.22
            edge = min(x - LEFT, RIGHT - x, y - TOP, FOOT - y)
            worn = 9 + (pb[x, y] - 128) / 128 * 7
            if edge < worn:
                dark += (1 - edge / max(1, worn)) * 1.5
            f = x - FOLD
            if f <= 0:
                dark += max(0, 1 + f / 17) ** 1.6 * 3.0
            else:
                dark += max(0, 1 - f / 9) ** 1.4 * 3.4 - (0.5 if 11 < f < 26 else 0)
            px[x, y] = PAPER[max(0, min(5, int(dark)))]
    return img


def page_top(x):
    """How far a page's edge dips toward the fold, px."""
    f = abs(x - FOLD)
    return round(3.2 * math.exp(-f / 10.0))


def table():
    """The desk under the book, by lamplight: stepped down to the corners."""
    img = Image.new("RGB", (W, H), hx("23160c"))
    d = ImageDraw.Draw(img)
    rnd = random.Random(5)
    tones = [hx(c) for c in ("3a2616", "33210f", "2b1b0d", "22150a", "1a1008", "140c06")]
    grain, px = noise(9, 71).resize((W, H)), img.load()
    n = noise(6, 72).load()
    stretch = noise(5, 73).resize((W * 6, H), Image.BICUBIC).crop((0, 0, W, H)).load()
    for y in range(H):
        for x in range(W):
            far = math.hypot((x - 214) / 250.0, (y - 150) / 105.0)
            step = far * 3.0 + (n[x, y] - 128) / 400.0 + (0.8 if stretch[x, y] > 172 else 0)
            px[x, y] = tones[max(0, min(5, int(step)))]
    for y in (12, 60, 108, 156, 204, 232):  # the boards
        for x in range(W):
            px[x, y] = tones[5]
            if y + 1 < H:
                px[x, y + 1] = mix(px[x, y + 1], tones[0], 0.5)
    return img


BOTTLE = """
....KKKKKK....
....KTTttK....
....KTtttK....
.....KKKK.....
...KKcBBBKK...
..KcWcccBBbK..
..KcWccBBBbK..
..KcnnnnnNbK..
..KcnnNNNNbK..
..KcnNNNNNbK..
..KBnNNNNNbK..
..KBNNNNNNbK..
...KKKKKKKK...
"""


def desk_things(img):
    """An ink bottle and a quill by the book's foot; a letter to carry."""
    shade = OR(disc(31, 236, 11, 3), poly([(369, 224), (404, 221), (408, 238), (372, 240)]))
    put(img, shift(shade, 1, 2), hx("0d0703"))
    quill = limb([(46, 235, 0.8), (54, 232, 1.8), (66, 229, 3.2), (80, 226, 3.4), (92, 225, 1.8), (98, 226, 0.7)])
    put(img, shift(grow(quill), 1, 2), hx("0d0703"))
    part(img, quill, [hx(c) for c in ("fff6df", "e4d3ab", "bfa478", "8d7048")], 2, NIGHT)
    stroke(img, [(38, 237), (54, 232), (72, 228), (96, 226)], hx("8d7048"))
    for x, y in ((62, 227), (70, 224), (78, 231), (86, 228)):
        dots(img, [(x, y), (x + 1, y)], NIGHT)
    stamp(img, sprite(BOTTLE, hx("4a3220")), 26, 229)
    letter = poly([(371, 223), (402, 220), (405, 236), (373, 239)])
    part(img, letter, [hx(c) for c in ("fffaea", "ecdab0", "c9b07c", "9a7c4c")], 2, NIGHT)
    stroke(img, [(371, 223), (389, 231)], hx("9a7c4c"))
    stroke(img, [(389, 231), (402, 220)], hx("9a7c4c"))
    part(img, disc(389, 230, 3.2), [hx("e2734f"), LAMP, hx("7c2414"), hx("561911")], 1, NIGHT)


def book():
    """The desk and the open book on it: (picture, its clean paper, the
    pages' mask)."""
    img = table()
    d = ImageDraw.Draw(img)
    cover = blank()
    ImageDraw.Draw(cover).rounded_rectangle([LEFT - 6, TOP - 2, RIGHT + 6, FOOT + 6], 4, fill=255)
    put(img, shift(grow(cover, 2), 2, 4), hx("120a05"))
    put(img, grow(cover), NIGHT)
    cel(img, cover, [hx("a4683a"), hx("7c4a26"), hx("5c3418"), hx("40230f")], 2)
    pages = blank()
    mp = pages.load()
    for x in range(LEFT, RIGHT + 1):
        for y in range(TOP + page_top(x), FOOT + 1 + page_top(x) // 2):
            mp[x, y] = 255
    # The leaves under: their edges stepped out at the sides and the foot.
    for i, tone in ((3, PAPER[5]), (2, PAPER[3]), (1, PAPER[4])):
        under = blank()
        up = under.load()
        for x in range(LEFT - i, RIGHT + i + 1):
            for y in range(TOP + 1 + page_top(x), FOOT + 1 + i + page_top(x) // 2):
                if 0 <= x < W and 0 <= y < H:
                    up[x, y] = 255
        put(img, under, tone)
    put(img, SUB(grow(pages), pages), hx("7a5a34"))
    clean = paper_tones()
    img.paste(clean, (0, 0), pages)
    # The fold: the thread down it.
    px = img.load()
    for y in range(TOP + page_top(FOLD), FOOT + 1 + page_top(FOLD) // 2):
        px[FOLD, y] = hx("7d5a34")
    desk_things(img)
    return img, clean, pages


def fold(img, pages):
    """The fold's shade over whatever is drawn across it."""
    px, mp = img.load(), pages.load()
    for dx, k in ((0, 0.62), (-1, 0.34), (1, 0.30), (-2, 0.2), (2, 0.14), (-3, 0.2), (-4, 0.12), (-5, 0.12), (-6, 0.06), (-7, 0.06)):
        for y in range(H):
            if mp[FOLD + dx, y]:
                px[FOLD + dx, y] = mix(px[FOLD + dx, y], hx("5a3a1c"), k)
