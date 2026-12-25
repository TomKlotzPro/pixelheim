#!/usr/bin/env python3
"""The courier's field book: every layer the Skills and Stats pages are made
of, drawn in code. Our own art, CC0 like the rest of the repo's code: ink and
wash on parchment, by the hand that drew the map.

One pixel here is three on the canvas (SCALE), on a page of 427 by 240. Each
layer is a PNG cropped to what is drawn on it; book.json says where it lies:
"places" the top left corner of what has one place, "stamps" the pixel of what
is stamped on a mark that stands on the mark, "strips" the size and number of
the frames that lie side by side in one picture, "skills" and "stats" the
pages' marks and the boxes their words are written in.

A class's tree is three pictures of one size: pencil.png the whole of it
sketched, painted.png the whole of it finished, and owner.png, which says of
each painted pixel whose it is and when it comes: red ten times the skill's
number (branch * 6 + tier + 1), 0 for what is always painted; green 0 to 255,
the order it comes in as that skill is learned.

Run from godot/: python3 tools/book_art.py [OUT] (needs Pillow).
"""
import functools
import json
import math
import os
import random
import sys

from PIL import Image, ImageChops, ImageDraw

SCALE = 3
WIDE, TALL = 427, 240
OUT = "assets/ui/book"

Color = tuple
Points = list


def hx(code: str) -> Color:
    return tuple(int(code[i:i + 2], 16) for i in (0, 2, 4))


def ramp(codes: str) -> list:
    """Tones from the lit to the darkest."""
    return [hx(code) for code in codes.split()]


INK, FADED, LAMP, NIGHT = ramp("3a2414 7d5f3e b03a1e 1c120a")
CREAM, DUSK, RIM = ramp("f3e6c4 c9b48a a8854e")
PENCIL, PENCIL_PALE, PENCIL_FIRM = ramp("a98f68 c9b288 84683f")
PAPER = ramp("f6e8c3 f1e0b5 ead6a6 dfc692 cfb079 b28f5a 8d6a3f")
BRASS = ramp("f6dc8a d9a441 8a6420 5e3b1d")
CARD = ramp("fbf3da f8edcc d8c08c 9a7a4a")
WET = ramp("8f9ac4 262a44")
KRAFT = ramp("d0a468 b98a50 9a6e3c 7c5630")

# What a hand-drawn sprite's letters stand for.
LETTERS = {
    "K": INK, "k": hx("6b4a2c"), "W": hx("fffaea"), "w": hx("e2cfa2"), "P": hx("f1e0b5"),
    "R": LAMP, "r": hx("d8623e"), "q": hx("7c2414"), "Y": hx("f6dc8a"), "y": hx("d9a441"), "z": hx("a06a24"),
    "T": hx("b47c44"), "t": hx("8c5a2e"), "u": hx("5e3b1d"),
    "G": hx("8fae52"), "g": hx("5f8440"), "h": hx("c3d27c"), "d": hx("3f6236"),
    "B": hx("6d93a8"), "b": hx("3f5f7c"), "c": hx("b4d0d6"), "N": hx("1f2638"), "n": hx("4a5878"),
    "p": hx("e9a9a0"), "v": hx("8a5fb8"), "V": hx("bfa0de"), "M": hx("d6d8de"), "m": hx("9aa0b2"), "D": hx("626880"),
    "a": hx("e0934e"), "A": hx("b8632c"), "e": hx("803c1a"), "S": hx("efc39a"), "s": hx("c98f62"),
}


# Masks: a page-sized picture, 255 where the thing is.
def blank() -> Image.Image:
    return Image.new("L", (WIDE, TALL), 0)


def sheet() -> Image.Image:
    return Image.new("RGBA", (WIDE, TALL), (0, 0, 0, 0))


def shift(m: Image.Image, dx: int, dy: int) -> Image.Image:
    out = blank()
    out.paste(m, (dx, dy))
    return out


AND, OR, SUB = ImageChops.darker, ImageChops.lighter, ImageChops.subtract


def grow(m: Image.Image, n: int = 1) -> Image.Image:
    for _ in range(n):
        m = OR(OR(OR(OR(m, shift(m, 1, 0)), shift(m, -1, 0)), shift(m, 0, 1)), shift(m, 0, -1))
    return m


def shrink(m: Image.Image, n: int = 1) -> Image.Image:
    return ImageChops.invert(grow(ImageChops.invert(m), n))


def poly(points: Points) -> Image.Image:
    m = blank()
    ImageDraw.Draw(m).polygon([(round(x), round(y)) for x, y in points], fill=255, outline=255)
    return m


def box_of(x0: int, y0: int, x1: int, y1: int, turn: int = 0) -> Image.Image:
    m = blank()
    ImageDraw.Draw(m).rounded_rectangle([x0, y0, x1, y1], turn, fill=255)
    return m


def disc(cx: float, cy: float, r: float, ry: float = 0) -> Image.Image:
    m, ry = blank(), ry or r
    px = m.load()
    for y in range(max(0, int(cy - ry - 1)), min(TALL, int(cy + ry + 2))):
        for x in range(max(0, int(cx - r - 1)), min(WIDE, int(cx + r + 2))):
            if ((x - cx) / r) ** 2 + ((y - cy) / ry) ** 2 <= 1.0:
                px[x, y] = 255
    return m


def spline(pts: Points, n: int = 10, closed: bool = False) -> Points:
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


def blob(pts: Points, n: int = 8) -> Image.Image:
    return poly(spline(pts, n, True))


def limb(pts: Points, n: int = 14) -> Image.Image:
    """A tapering stroke: points (x, y, radius)."""
    m = blank()
    d = ImageDraw.Draw(m)
    for x, y, r in spline(pts, n):
        if r < 0.8:
            d.point((round(x), round(y)), fill=255)
        else:
            d.ellipse([round(x - r), round(y - r), round(x + r), round(y + r)], fill=255)
    return m


_noises: dict = {}


def noise(scale: float, seed: int) -> Image.Image:
    """Smooth noise over the page, 0 to 255."""
    if (scale, seed) not in _noises:
        rnd = random.Random(seed)
        w, h = int(WIDE / scale) + 3, int(TALL / scale) + 3
        small = Image.new("L", (w, h))
        small.putdata([rnd.randrange(256) for _ in range(w * h)])
        _noises[(scale, seed)] = small.resize((int(w * scale), int(h * scale)), Image.BICUBIC).crop((0, 0, WIDE, TALL))
    return _noises[(scale, seed)]


def over(img: Image.Image, level: int) -> Image.Image:
    return img.point(lambda v: 255 if v > level else 0)


def rag(seed: int, level: int, scale: float = 16) -> Image.Image:
    """A wash's own edge: broad swells and a little tremble."""
    return over(Image.blend(noise(scale, seed), noise(4, seed + 1), 0.28), level)


def put(img: Image.Image, m: Image.Image, color: Color) -> None:
    img.paste(tuple(color[:3]) + (255,), (0, 0, WIDE, TALL), m)


def clear(img: Image.Image, m: Image.Image) -> None:
    img.paste((0, 0, 0, 0), (0, 0, WIDE, TALL), m)


def wash(img: Image.Image, m: Image.Image, color: Color, k: float) -> None:
    """Colour let into the paper, which shows through: `k` of it."""
    tint = Image.new("RGBA", (WIDE, TALL), tuple(color[:3]) + (0,))
    tint.putalpha(m.point(lambda v: int(v * k)))
    img.alpha_composite(tint)


def mix(a: Color, b: Color, t: float) -> Color:
    return tuple(round(p + (q - p) * t) for p, q in zip(a[:3], b[:3]))


def cel(img: Image.Image, m: Image.Image, tones: list, turn: int = 3) -> None:
    """A shape in four tones: lit top left, shaded low right."""
    put(img, m, tones[1])
    put(img, SUB(m, shift(m, -turn, -turn)), tones[2])
    put(img, SUB(m, shift(m, -1, -1)), tones[3])
    put(img, AND(SUB(shift(m, 1, 1), shift(m, turn, turn)), m), tones[0])


def pen(img: Image.Image, m: Image.Image, color: Color = INK) -> None:
    put(img, SUB(grow(m), m), color)


def part(img: Image.Image, m: Image.Image, tones: list, turn: int = 3, line: Color = INK, heavy: bool = False) -> None:
    """A piece inked round, then washed; `heavy`, a line of shade under it."""
    if heavy:
        put(img, shift(grow(m), 1, 1), line)
    pen(img, m, line)
    cel(img, m, tones, turn)


def hatch(img: Image.Image, m: Image.Image, color: Color, step: int = 4) -> None:
    px, mp, box = img.load(), m.load(), m.getbbox()
    if box:
        for y in range(box[1], box[3]):
            for x in range(box[0], box[2]):
                if mp[x, y] and (x + y) % step == 0:
                    px[x, y] = tuple(color[:3]) + (255,)


def dots(img: Image.Image, points: Points, color, dash: int = 1, gap: int = 0) -> None:
    """Pixels in order, `dash` drawn and `gap` skipped."""
    px = img.load()
    ink = color if isinstance(color, int) else tuple(color[:3]) + (255,)
    for i, (x, y) in enumerate(points):
        if (not gap or i % (dash + gap) < dash) and 0 <= x < WIDE and 0 <= y < TALL:
            px[x, y] = ink


def line_of(pts: Points, n: int = 12) -> Points:
    """The pixels of a pen line along a spline."""
    line: Points = []
    pts = spline(pts, n) if len(pts) > 2 else pts
    for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
        steps = max(1, round(max(abs(x1 - x0), abs(y1 - y0))))
        for i in range(steps + 1):
            p = (round(x0 + (x1 - x0) * i / steps), round(y0 + (y1 - y0) * i / steps))
            if not line or p != line[-1]:
                line.append(p)
    return line


def stroke(img: Image.Image, pts: Points, color, dash: int = 1, gap: int = 0) -> None:
    dots(img, line_of(pts), color, dash, gap)


def ring(cx: float, cy: float, r: float, ry: float = 0) -> Points:
    """The pixels of a circle one pixel thick, in order from its top."""
    seen, out, n = set(), [], max(16, int(r * 14))
    for i in range(n):
        a = -math.pi / 2 + 2 * math.pi * i / n
        p = (round(cx + r * math.cos(a)), round(cy + (ry or r) * math.sin(a)))
        if p not in seen:
            seen.add(p)
            out.append(p)
    return out


def sprite(rows: str, line: Color = None) -> Image.Image:
    """A thing drawn by hand, a letter a pixel, `line` inked round it."""
    lines = rows.strip("\n").split("\n")
    art = Image.new("RGBA", (max(map(len, lines)) + 2, len(lines) + 2), (0, 0, 0, 0))
    px = art.load()
    for y, row in enumerate(lines):
        for x, letter in enumerate(row):
            if letter != ".":
                px[x + 1, y + 1] = LETTERS[letter] + (255,)
    if line:
        solid = [(x, y) for y in range(art.height) for x in range(art.width) if px[x, y][3]]
        for x, y in solid:
            for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                if not px[x + i, y + j][3]:
                    px[x + i, y + j] = line + (255,)
    return art


def stamp(img: Image.Image, art: Image.Image, x: float, y: float, flip: bool = False) -> None:
    """`art`, its middle at x, y."""
    if flip:
        art = art.transpose(Image.FLIP_LEFT_RIGHT)
    x, y = math.floor(x - art.width / 2 + 0.5), math.floor(y - art.height / 2 + 0.5)
    img.paste(art, (x, y), art.getchannel("A"))


# What is delivered.
PLACES: dict = {}
STAMPS: dict = {}


def save(img: Image.Image, name: str, box: tuple = None) -> tuple:
    """Writes a layer cropped to what is drawn; its place on the page."""
    box = box or img.getchannel("A").getbbox()
    path = os.path.join(OUT, name)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    img.crop(box).save(path, optimize=True)
    return box


def lay(img: Image.Image, name: str, box: tuple = None) -> None:
    """A layer with a place of its own."""
    PLACES[name] = list(save(img, name, box)[:2])


def mark(img: Image.Image, name: str, x: int, y: int) -> None:
    """A layer stamped on marks: drawn here with the mark at x, y."""
    box = save(img, name)
    STAMPS[name] = [x - box[0], y - box[1]]


# The book and the desk.
LEFT, TOP, RIGHT, FOOT, FOLD = 12, 7, 414, 211, 213


def page_top(x: int) -> int:
    """How far a page's edge dips toward the fold."""
    return round(3.2 * math.exp(-abs(x - FOLD) / 10.0))


def paper(img: Image.Image, pages: Image.Image, seed: int = 3) -> None:
    """The pages: mottled in steps, worn at the edges, turning into the
    fold."""
    broad, mid, fine = noise(46, seed).load(), noise(17, seed + 1).load(), noise(4, seed + 2).load()
    px, mp = img.load(), pages.load()
    for y in range(TALL):
        for x in range(WIDE):
            if not mp[x, y]:
                continue
            dark = 0.9 + (broad[x, y] - 128) / 128 * 0.75 + (mid[x, y] - 128) / 128 * 0.45 + (fine[x, y] - 128) / 128 * 0.22
            edge, worn = min(x - LEFT, RIGHT - x, y - TOP, FOOT - y), 9 + (mid[x, y] - 128) / 128 * 7
            if edge < worn:
                dark += (1 - edge / max(1, worn)) * 1.5
            fold = x - FOLD
            if fold <= 0:
                dark += max(0, 1 + fold / 17) ** 1.6 * 3.0
            else:
                dark += max(0, 1 - fold / 9) ** 1.4 * 3.4 - (0.5 if 11 < fold < 26 else 0)
            px[x, y] = PAPER[max(0, min(5, int(dark)))] + (255,)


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
..KbNNNNNNbK..
...KKKKKKKK...
"""


def spread() -> Image.Image:
    """The desk by lamplight and the open book on it, its pages blank; an ink
    bottle, a quill, and a letter still to carry."""
    img = Image.new("RGBA", (WIDE, TALL), NIGHT + (255,))
    px, tones = img.load(), ramp("3a2616 33210f 2b1b0d 22150a 1a1008 140c06")
    fine = noise(6, 72).load()
    grain = noise(5, 73).resize((WIDE * 6, TALL), Image.BICUBIC).crop((0, 0, WIDE, TALL)).load()
    for y in range(TALL):
        for x in range(WIDE):
            step = math.hypot((x - 214) / 250.0, (y - 150) / 105.0) * 3.0 + (fine[x, y] - 128) / 400.0 + (0.8 if grain[x, y] > 172 else 0)
            px[x, y] = tones[max(0, min(5, int(step)))] + (255,)
    for y in (12, 60, 108, 156, 204, 232):
        for x in range(WIDE):
            px[x, y] = tones[5] + (255,)
            px[x, y + 1] = mix(px[x, y + 1], tones[0], 0.5) + (255,)
    cover = box_of(LEFT - 6, TOP - 2, RIGHT + 6, FOOT + 6, 4)
    put(img, shift(grow(cover, 2), 2, 4), hx("120a05"))
    put(img, grow(cover), NIGHT)
    cel(img, cover, ramp("a4683a 7c4a26 5c3418 40230f"), 2)
    pages = blank()
    mp = pages.load()
    for x in range(LEFT, RIGHT + 1):
        for y in range(TOP + page_top(x), FOOT + 1 + page_top(x) // 2):
            mp[x, y] = 255
    # The leaves under, stepped out at the sides and the foot.
    for out, tone in ((3, PAPER[5]), (2, PAPER[3]), (1, PAPER[4])):
        put(img, box_of(LEFT - out, TOP + 1, RIGHT + out, FOOT + out), tone)
    put(img, SUB(grow(pages), pages), hx("7a5a34"))
    paper(img, pages)
    for y in range(TOP + page_top(FOLD), FOOT + 1 + page_top(FOLD) // 2):
        px[FOLD, y] = hx("7d5a34") + (255,)
    # The things on the desk.
    shade = OR(disc(31, 236, 11, 3), poly([(369, 224), (404, 221), (408, 238), (372, 240)]))
    put(img, shift(shade, 1, 2), hx("0d0703"))
    quill = limb([(46, 235, 0.8), (54, 232, 1.8), (66, 229, 3.2), (80, 226, 3.4), (92, 225, 1.8), (98, 226, 0.7)])
    put(img, shift(grow(quill), 1, 2), hx("0d0703"))
    part(img, quill, ramp("fff6df e4d3ab bfa478 8d7048"), 2, NIGHT)
    stroke(img, [(38, 237), (54, 232), (72, 228), (96, 226)], hx("8d7048"))
    for x, y in ((62, 227), (70, 224), (78, 231), (86, 228)):
        dots(img, [(x, y), (x + 1, y)], NIGHT)
    stamp(img, sprite(BOTTLE, hx("4a3220")), 26, 229)
    letter = poly([(371, 223), (402, 220), (405, 236), (373, 239)])
    part(img, letter, ramp("fffaea ecdab0 c9b07c 9a7c4c"), 2, NIGHT)
    stroke(img, [(371, 223), (389, 231)], hx("9a7c4c"))
    stroke(img, [(389, 231), (402, 220)], hx("9a7c4c"))
    part(img, disc(389, 230, 3.2), ramp("e2734f b03a1e 7c2414 561911"), 1, NIGHT)
    return img


def fold() -> Image.Image:
    """The fold's shade, over whatever is drawn across it."""
    img = sheet()
    px = img.load()
    for dx, k in ((0, 0.62), (-1, 0.34), (1, 0.30), (-2, 0.2), (2, 0.14), (-3, 0.2), (-4, 0.12), (-5, 0.12), (-6, 0.06), (-7, 0.06)):
        for y in range(TOP + page_top(FOLD + dx), FOOT + 1):
            px[FOLD + dx, y] = hx("5a3a1c") + (round(255 * k),)
    return img


# The tree: eighteen places, by branch and tier, and the wood that joins them.
SEATS = [
    [(96, 162), (58, 155), (34, 125), (75, 118), (37, 87), (70, 76)],
    [(132, 138), (109, 105), (157, 98), (107, 67), (157, 60), (129, 32)],
    [(166, 163), (198, 147), (237, 134), (194, 109), (237, 94), (195, 69)],
]
BOUGHS = [
    [(129, 192, 7), (120, 168, 6), (104, 149, 5), (82, 140, 4.4), (58, 131, 3.8), (53, 113, 3), (55, 97, 2.4), (57, 86, 2), (70, 76, 1.4)],
    [(133, 192, 8), (133, 164, 6), (133, 140, 5), (131, 116, 4.2), (134, 100, 3.6), (130, 82, 3), (131, 68, 2.4), (131, 54, 2), (129, 34, 1.4)],
    [(137, 192, 7), (146, 168, 6), (162, 148, 5), (184, 135, 4.2), (212, 124, 3.4), (216, 112, 2.8), (217, 104, 2.4), (216, 88, 2), (196, 70, 1.4)],
]
# Where each skill's twig leaves its bough.
TWIGS = [
    [(104, 149), (74, 138), (56, 128), (54, 116), (54, 98), (57, 86)],
    [(133, 146), (131, 114), (134, 106), (130, 80), (131, 72), (131, 52)],
    [(163, 148), (186, 136), (214, 126), (216, 116), (217, 104), (214, 85)],
]
ROOTS = [[(127, 188, 6), (114, 198, 3.8), (102, 202, 2), (91, 206, 0.7)], [(140, 188, 6), (154, 198, 3.8), (167, 202, 2), (179, 206, 0.7)],
         [(129, 194, 5), (121, 203, 3), (110, 208, 0.9)], [(138, 194, 5), (147, 203, 3), (158, 208, 0.9)]]
TRUNK = [(133, 172, 11), (133, 186, 10.5), (133, 198, 12.5)]

OAK_LEAF = """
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
ACORN = """
...u...
..uTu..
.uTtTu.
uTtTtTu
uuuuuuu
.YYyyz.
.WYyyz.
.YYyyz.
..Yyz..
...z...
"""
BLOSSOM = """
..W..
.WWp.
WWYWp
.pWp.
..p..
"""
SQUIRREL = """
...........KKKK..
..........KaaaaK.
..K.K....KaaAAAaK
.KaKaK...KaAAAAAK
.KaaaaK..KAAKKAAK
KaaKaaaK..KK.KAAK
KKaaaaAK....KAAeK
.KWaaaAAKKKKAAeK.
..KWaaaAAAAAAeK..
.KuKWaaaAAAAeK...
KTtuKaaaAAAAeK...
KyyzKWaaAAAAeK...
.KzKKWaaaAAeeK...
...KaaaKKAAeK....
...KKKK.KKKK.....
"""


STAR = """
...Y...
...Y...
YYYWYyy
.YWWWy.
..YWy..
.YY.yy.
.Y...y.
"""
CRYSTAL = """
...c..
..cWB.
.cWBb.
cWBBbn
cWBBbn
.cBbn.
..Bbn.
...n..
"""
SPARK = """
..W..
..Y..
WYWYW
..Y..
..W..
"""
OWL = """
......KK.......
.....KVvK......
....KVvvvK.....
....KVYvvK.....
...KVvvvvvK....
.KKKVVVVVVKKK..
KvVVvvvvvvvvvK.
.KKKtTTTTTtKK..
..KtWWWtWWWtK..
..KtWKWtWKWtK..
..KtWWTyTWWtK..
.KtTTTTyzTTTuK.
.KtTTSTSTSTTuK.
.KtTSTSTSTStuK.
.KutTSTSTSTuuK.
..KutTTTTTtuK..
...KKuyuuyKK...
....KyK.KyK....
"""
PURSE = """
..R.R..
...R...
..TRt..
.TTTtt.
TTTYttu
TTYyYtu
TTTYttu
.tttuu.
"""
KEY = """
.Yy.
Y..z
y..z
.yz.
.y..
.yz.
.y..
.yz.
"""
MOONFLOWER = """
.W.W.
WVWVW
.WYW.
WVWVW
.W.W.
"""
RACCOON = """
..KK....KK.......
.KMmK..KmMK......
.KmMMMMMMmK...KK.
.KMMMMMMMMK..KmmK
KMKKKMMKKKMK.KDDK
KKKWKMMKWKKK.KMMK
KWKKKWWKKKWK.KDDK
.KWWWNNWWWK.KMMK.
..KKWWWWKK.KDDK..
.KmDKKKKDmKMMK...
KmDmzYYzmDmKK....
KDKzYWyyzKDK.....
.KKzYyyyzKK......
.KmDzyyzDmK......
.KDDKKKKDDK......
..KK....KK.......
"""
APPLE = """
...uGg.
..u.g..
.rRuRq.
rWrRRRq
rrRRRRq
RRRRRqq
.RRRqq.
"""
GREEN_LEAF = """
...h..
..hGg.
.hGgg.
.hGgg.
hGgGg.
.Gggd.
.Ggd..
..u...
.u....
"""
APPLE_BLOOM = """
.WW.WW.
WWWpWWw
.WpYpw.
WWpYpWw
WWw.Www
.w...w.
"""
LAMB = """
....KKK.KKK......
..KKWWWKWWWK.....
.KWWWWWWWWWWKKK..
KWWwWWWWwWWKuuuK.
KWWWWwWWWWKutttuK
KWwWWWWWWWKtWttWK
KWWWWWwWWWKtKttKK
KwWWwWWWWWwKttttK
.KwwWWWWwwRRKpKK.
..KKwwwwwKKYyK...
...KuKKKuK.KK....
...KuK.KuK.......
...KKK.KKK.......
"""
CONE = """
...u...
..tTt..
.TtTtu.
TtTtTtu
tTtTtTu
TtTtTuu
.TtTtu.
..tuu..
"""
FEATHER = """
....WM.
...WMm.
..WMRm.
..WRm..
.WMRm..
.WRmm..
.RMm...
.u.....
u......
"""
BERRIES = """
.G.g.
GgGgd
.RrR.
rRqRq
.q.q.
"""
FOX = """
.K.....K.......
KaK...KaK......
KauKKKuaK......
KaaaaaaaK......
KaKaaaKaK...KK.
KWaaaaaWK..KWWK
.KWWKWWK..KWWaK
..KWWWKK..KaaaK
..KaWWaaK.KaaaK
.KaaWWaaaKaaaAK
.KaaWWaaaKaaaAK
.KaaWaaaAKaaAK.
.KaaaaKaAKAAK..
.KuKKuKaAKKK...
.KuKKuKKKK.....
..KK.KK........
"""
SUN_BELL = """
...u...
..YYy..
.YWyyz.
.YWyyz.
.YYyyz.
YYyyyzz
KzzzzzK
...y...
"""
MAPLE = """
...r...
.r.R.r.
rRrRrRq
.rRRRq.
rRRqRRq
..RqR..
...q...
...u...
"""
DAISY = """
..W..
.WWW.
WWYyW
.WyW.
..W..
"""
TORTOISE = """
.......KRRR........
.......KRRRRR......
.......KRRR........
.......K...........
....KKKKKKK........
..KKMMMyMMMKK......
.KMMmMMyMMmMmK.KKK.
KMMmMyyyyyMmMmKhhhK
KMmMMMMyMMMMmDhhKhK
KmmDmmmymmmDmDhhhhK
.KyyyyyyyyyyzKGhKK.
..KhGKKKKKhGKKGGK..
..KGgK...KGgK.KK...
..KKKK...KKKK......
"""
SKULL = """
...u...
...u...
.WWWWw.
WWWWWww
WKKWKKw
WKKWKKw
.WWNWw.
.WwWww.
..W.w..
"""
WISP = """
...h.
.h...
.hWh.
hWWGh
hWWGg
.GGg.
"""
SPRIG = """
..h..
h.G.h
.hGg.
g.G.g
.gGg.
g.G.g
.gGg.
..u..
..u..
"""
DEAD_LEAF = """
..k..
.ktk.
ktTtk
.ktu.
.ktk.
kktuk
..u..
..u..
"""
CAT = """
.....K.....K.....
....KNK...KNK....
....KNpKKKpNK....
....KNNNNNNNK..KK
....KNhKNhKNK.KnK
....KNhKNhKNK.KNK
.....KNNpNNK..KNK
......KNNNKK.KNK.
.....KnNNNNNKKNK.
....KnNNNNNNNKNK.
....KnNNNNNNNNK..
K.K.KnNNNNNNNNK..
.KKKKnNNNNNNNNK..
K.K.KNNKNNKNNNK..
.....KKKKKKKKK...
"""


def dyed(leaf: str, into: str) -> str:
    """The same leaf in other letters: lit, middle, dark."""
    return leaf.translate(str.maketrans("hGg", into))


# Each class's tree. `cut` is how its leaves are cut, `leaves` their washes
# (lit to dark) and `pick` how often each comes, `line` the pen round them;
# then its bark, the ground, what grows among the leaves, and who lives there.
KINDS = {
    # An oak, and a squirrel with an acorn put by.
    "warrior": {
        "cut": "round", "leaves": [ramp("c9d684 9fb85c 76964a 4d6b38"), ramp("b4c871 86a852 5f8644 3f6034"),
                                   ramp("dcd98a b9bb5c 8f9848 5f6c34"), ramp("a3bd74 749a55 517a48 365537")],
        "pick": (0, 0, 1, 1, 3, 2), "line": hx("33401f"), "bark": ramp("e0bd86 b98d58 8d6539 5e3f22"),
        "turf": ramp("a9b867 7f9450 4d6236"), "grown": (ACORN, OAK_LEAF, BLOSSOM), "fallen": dyed(OAK_LEAF, "Yyz"),
        "wreath": (OAK_LEAF, (ACORN, ACORN)),
        "animal": SQUIRREL, "at": (190, 198),
    },
    # A tree of the twilight that stars settle in, and an owl who has read
    # that a hat is needed.
    "mage": {
        "cut": "puff", "leaves": [ramp("b3d3e0 7aa9c8 4f7ba4 385682"), ramp("cabfe8 9d8ed0 7265ac 4e4588"),
                                  ramp("aadcd4 6db3b0 45868e 305f6e"), ramp("e2d0f2 b9a0dc 8a6fb8 5f4b8e")],
        "pick": (0, 0, 1, 1, 2, 3), "line": hx("2b2c56"), "bark": ramp("cdb7ac 987c7c 6b545f 3f3044"),
        "turf": ramp("a6bda6 73958e 46655f"), "grown": (STAR, CRYSTAL, SPARK), "fallen": STAR,
        "wreath": (dyed(OAK_LEAF, "cBb"), (STAR, STAR)),
        "animal": OWL, "at": (192, 196),
    },
    # A willow at dusk, hung with what others have lost, and who found it.
    "rogue": {
        "cut": "willow", "leaves": [ramp("cfa3bb a4688c 784468 4e2b49"), ramp("bd93c0 8e6296 63406e 41294c"),
                                    ramp("dcab94 b4705e 854a45 582e32"), ramp("a98aa6 7b5f7c 57425a 392a3e")],
        "pick": (0, 0, 1, 1, 2, 3), "line": hx("301a2c"), "bark": ramp("b7a79a 82746e 574c4e 322a34"),
        "turf": ramp("a9ae7c 78865e 4c5b40"), "grown": (PURSE, KEY, MOONFLOWER), "fallen": KEY,
        "wreath": (dyed(GREEN_LEAF, "Vvn"), (PURSE, KEY)),
        "animal": RACCOON, "at": (192, 197),
    },
    # An apple tree in bloom, and the smallest of the flock.
    "cleric": {
        "cut": "cloud", "leaves": [ramp("fff6f2 f8d8d8 e2abb2 b87a86"), ramp("fffaec f6e6cc dcbf98 ad8a64"),
                                   ramp("ffe9e6 f2bfc2 d08f98 a06470"), ramp("d8e0a2 afc37a 829c55 5b753e")],
        "pick": (0, 0, 1, 2, 2, 3), "line": hx("74444c"), "bark": ramp("dcbb9a ad7f62 7f563f 523326"),
        "turf": ramp("b5c47c 88a05a 53703e"), "grown": (APPLE, GREEN_LEAF, APPLE_BLOOM), "fallen": APPLE,
        "wreath": (GREEN_LEAF, (APPLE_BLOOM, APPLE)),
        "animal": LAMB, "at": (193, 199),
    },
    # A fir, and a fox who has all day.
    "ranger": {
        "cut": "needle", "leaves": [ramp("a5c492 65976c 437056 2b4e41"), ramp("bacf90 7fa662 557d4e 37583b"),
                                    ramp("8fbaa6 568b7a 3a685d 264846"), ramp("d0cf8c a0a45a 717a42 4b542e")],
        "pick": (0, 0, 0, 1, 2, 2, 3), "line": hx("1d322b"), "bark": ramp("d5a07a a0684a 724530 46291c"),
        "turf": ramp("a3b26c 758c50 455c36"), "grown": (CONE, FEATHER, BERRIES), "fallen": CONE,
        "wreath": (SPRIG, (CONE, CONE)),
        "animal": FOX, "at": (191, 198),
    },
    # A golden maple on white bark, and a tortoise in full armour.
    "paladin": {
        "cut": "maple", "leaves": [ramp("ffeaa4 f3c454 d09232 98611e"), ramp("fcd688 eaa244 c47228 8c481a"),
                                   ramp("fff3ba f6d86c d6aa3c 9e7624"), ramp("f5ba7c dd8442 b05a28 7a381c")],
        "pick": (0, 0, 1, 1, 2, 3), "line": hx("5e3412"), "bark": ramp("fffaee e6dcc6 b3a48c 6e5f4e"), "ticks": True,
        "turf": ramp("bdbd6c 929a50 5c6a36"), "grown": (SUN_BELL, MAPLE, DAISY), "fallen": MAPLE,
        "wreath": (dyed(OAK_LEAF, "Yyz"), (MAPLE, SUN_BELL)),
        "animal": TORTOISE, "at": (194, 198),
    },
    # A tree that died and was told to go on, and a cat who has dined.
    "necromancer": {
        "cut": "wisps", "leaves": [ramp("c3d0a0 93a67c 697b60 465543"), ramp("c0b1cd 9080a4 66577d 443857"),
                                   ramp("d6dca8 acb672 7e884e 545c36"), ramp("a8a2b4 797488 565267 393648")],
        "pick": (0, 0, 1, 1, 2, 3), "line": hx("26202e"), "bark": ramp("ece3ce beb29b 8a7f72 4e4648"),
        "turf": ramp("a3ab86 727c68 464f48"), "grown": (SKULL, DEAD_LEAF, WISP), "fallen": SKULL,
        "wreath": (DEAD_LEAF, (SKULL, SKULL)),
        "animal": CAT, "at": (192, 198),
    },
}


def tufts(role: str) -> list:
    """The crown's tufts, [x, y, radius, seed, branch, tier]: each its
    nearest skill's. The dead tree has lost some, its skills none of all."""
    out, rnd = [], random.Random(23)
    seats = [(x, y, b, t) for b, branch in enumerate(SEATS) for t, (x, y) in enumerate(branch)]
    for row, gy in enumerate(range(15, 176, 11)):
        for gx in range(8 + (row % 2) * 7, 268, 14):
            x, y = gx + rnd.uniform(-3, 3), gy + rnd.uniform(-2, 2)
            near = min(seats, key=lambda s: math.hypot(s[0] - x, (s[1] - y) * 1.1))
            far = math.hypot(near[0] - x, (near[1] - y) * 1.1)
            dome = ((x - 134) / 121.0) ** 2 + ((y - 118) / 104.0) ** 2
            if dome > 1.02 or (y > 128 and far > 21) or y > 160 or (x < 52 and y < 40) or x < 25:
                continue
            size, seed = rnd.uniform(9, 12.5), rnd.randrange(9999)
            if KINDS[role]["cut"] == "wisps" and seed % 5 < 2 and far > 12:
                continue
            out.append((x, y, size, seed, near[2], near[3]))
    # None under the page's title, which is longer in French.
    out = [c for c in out if c[0] - c[2] * 1.1 > 84 or c[1] - c[2] * 0.8 > 25]
    out.sort(key=lambda c: c[1])
    return out


def tuft(x: float, y: float, r: float, seed: int, cut: str) -> tuple:
    """A tuft's shape, cut as its tree's leaves are, and its lobes."""
    rnd, lobes = random.Random(seed), []
    count, wide, tall = {"round": (max(7, int(r * 0.95)), 0.80, 0.66), "puff": (5, 0.62, 0.5), "cloud": (6, 0.74, 0.6), "needle": (13, 0.9, 0.62),
                         "maple": (7, 0.84, 0.72), "willow": (6, 0.7, 0.4), "wisps": (5, 0.66, 0.6)}[cut]
    turn = rnd.random()
    for i in range(count):
        a = 2 * math.pi * (i + (rnd.random() * 0.5 if cut != "needle" else turn)) / count
        size = {"round": 0.26 + 0.09 * rnd.random(), "puff": 0.48 + 0.1 * rnd.random(), "cloud": 0.36 + 0.1 * rnd.random(), "wisps": 0.24 + 0.16 * rnd.random()}.get(cut, 0.3)
        lobes.append((x + math.cos(a) * r * wide, y + math.sin(a) * r * tall, r * size))
    if cut in ("needle", "maple"):
        # Points all round, the deeper cut between two.
        spikes, out, dip = [], 1.14 if cut == "needle" else 1.16, 0.72 if cut == "needle" else 0.62
        for i in range(count * 2):
            a = 2 * math.pi * (i / 2 + turn) / count
            far = r * (dip if i % 2 else out + 0.1 * (rnd.random() - 0.5))
            spikes.append((x + math.cos(a) * far, y + math.sin(a) * far * tall / wide))
        m = poly(spikes)
    else:
        m = disc(x, y, r * wide * 1.07, r * tall * 1.1)
        d = ImageDraw.Draw(m)
        for lx, ly, lr in lobes:
            d.ellipse([round(lx - lr), round(ly - lr), round(lx + lr), round(ly + lr)], fill=255)
        if cut == "willow":
            for i in range(7):
                sx, long = x + (i - 3) * r * 0.29, r * rnd.uniform(0.75, 1.35)
                m = OR(m, limb([(sx, y, 1.6), (sx + (i - 3) * 0.4, y + long * 0.6, 1.3), (sx + (i - 3) * 0.3 + rnd.uniform(-1, 1), y + long, 0.6)], 8))
        elif cut == "wisps":
            m = SUB(m, disc(x + rnd.uniform(-3, 3), y + r * 0.7, r * 0.3, r * 0.4))
    return m, lobes, rnd


def sketched(img: Image.Image, x: float, y: float, r: float, seed: int, cut: str) -> None:
    """A tuft in pencil."""
    m = tuft(x, y, r, seed, cut)[0]
    clear(img, m)
    edge = SUB(m, shrink(m))
    put(img, AND(edge, over(noise(3, seed), 92)), PENCIL_PALE)
    put(img, AND(AND(edge, SUB(m, shift(m, -1, -1))), over(noise(4, seed + 1), 70)), PENCIL)
    hatch(img, AND(SUB(shrink(m, 2), shift(m, -4, -4)), over(noise(5, seed + 2), 100)), PENCIL_PALE, 3)


def painted(img: Image.Image, x: float, y: float, r: float, seed: int, kind: dict) -> Image.Image:
    """A tuft inked and washed; the pixels it took."""
    m, lobes, rnd = tuft(x, y, r, seed, kind["cut"])
    tones = kind["leaves"][rnd.choice(kind["pick"])]
    put(img, grow(m), kind["line"])
    put(img, m, tones[1])
    put(img, SUB(m, shift(m, -4, -4)), tones[2])
    put(img, SUB(m, shift(m, -1, -2)), tones[3])
    # The lit leaves, top left, and the pen's ticks between them.
    for lx, ly, lr in lobes:
        if (lx - x) + (ly - y) < r * 0.35:
            put(img, AND(disc(lx + 1, ly + 1, max(1.2, lr * 0.72)), m), tones[0])
    if kind["cut"] == "willow":
        for i in range(-3, 4):
            sx = x + i * r * 0.29
            stroke(img, [(sx - 1, y + rnd.uniform(0, 3)), (sx - 1 + i * 0.4, y + r * rnd.uniform(0.5, 0.8))], tones[0] if i < 1 else tones[1])
            line = blank()
            stroke(line, [(sx + 1, y), (sx + 1 + i * 0.4, y + r * 1.2)], 255)
            put(img, AND(line, m), tones[3])
        return grow(m)
    if kind["cut"] in ("needle", "maple"):
        # The ribs, from the heart to each point.
        for lx, ly, _ in lobes:
            rib = blank()
            stroke(rib, [(x, y), (lx, ly)], 255)
            put(img, AND(rib, m), tones[0] if (lx - x) + (ly - y) < 0 else tones[3])
        return grow(m)
    if kind["cut"] == "puff":
        # A curl.
        curl = [(x + r * k * math.cos(a), y + r * k * 0.8 * math.sin(a)) for k, a in ((0.52, 2.6), (0.46, 3.9), (0.42, 5.2), (0.32, 6.6), (0.2, 7.9), (0.1, 9.2))]
        stroke(img, curl, tones[3])
        return grow(m)
    for _ in range(int(r * 0.9)):
        a, k = rnd.random() * 2 * math.pi, rnd.random() ** 0.5 * r * 0.62
        tx, ty = round(x + math.cos(a) * k), round(y + math.sin(a) * k * 0.8)
        dots(img, [p for p in ((tx - 1, ty), (tx, ty + 1), (tx + 1, ty)) if m.getpixel(p)], tones[3] if (tx - x) + (ty - y) > -2 else tones[2])
    return grow(m)


@functools.lru_cache(None)
def wood() -> tuple:
    """The wood whole, the same for every tree, and whose each pixel of it
    is: {(x, y): (the skill's number or 0, when it comes)}."""
    m, samples = blank(), []
    for b, pts in enumerate(BOUGHS):
        m = OR(m, limb(pts, 22))
        way = spline(pts, 22)
        knots = [min(range(len(way)), key=lambda i: math.hypot(way[i][0] - k[0], way[i][1] - k[1])) for k in TWIGS[b]]
        for i, (x, y, r) in enumerate(way):
            tier = next((t for t, knot in enumerate(knots) if i <= knot), 5)
            first = knots[tier - 1] if tier else 0
            trunk = y > 158 or (tier == 0 and b == 1 and y > 150)
            samples.append((x, y, 0 if trunk else b * 6 + tier + 1, (i - first) / max(1, knots[tier] - first)))
        for t, (kx, ky) in enumerate(TWIGS[b]):
            x, y = SEATS[b][t]
            twig = [(kx, ky, 2.6 - t * 0.12), ((kx * 2 + x) / 3, (ky * 2 + y) / 3 - 1, 2), (x, y, 1.6)]
            m = OR(m, limb(twig))
            samples += [(sx, sy, b * 6 + t + 1, 1.0) for sx, sy, _ in spline(twig, 8)]
    for pts in ROOTS + [TRUNK]:
        m = OR(m, limb(pts))
        samples += [(x, y, 0, 0.0) for x, y, _ in spline(pts, 10)]
    solid, mine = OR(grow(m), shift(grow(m), 1, 1)).load(), {}
    sway, lift = noise(2.6, 41).load(), noise(2.2, 42).load()
    for y in range(TALL):
        for x in range(WIDE):
            if solid[x, y]:
                # A brush's edge between two stretches, not a saw's.
                bx, by = x + (sway[x, y] - 128) / 28, y + (lift[x, y] - 128) / 14
                near = min(samples, key=lambda s: (s[0] - bx) ** 2 + (s[1] - by) ** 2)
                mine[(x, y)] = (near[2], round(70 * near[3]))
    return m, mine


def bark(img: Image.Image, m: Image.Image, tones: list) -> Image.Image:
    """The wood inked along its grain; the pen's lines alone."""
    put(img, shift(grow(m), 1, 1), hx("2c1a0e"))
    pen(img, m)
    put(img, m, tones[1])
    put(img, SUB(m, shift(m, -4, -2)), tones[2])
    put(img, AND(SUB(shift(m, 1, 0), shift(m, 4, 1)), m), tones[0])
    inner, lines, rnd = shrink(m, 1), blank(), random.Random(8)
    ways = BOUGHS + ROOTS + [[(125, 168, 5), (124, 186, 5), (119, 200, 4)], [(133, 168, 5), (133, 188, 6), (133, 208, 5)], [(141, 168, 5), (143, 186, 5), (149, 200, 4)]]
    for pts in ways:
        way = spline(pts, 30)
        for side in (-0.85, -0.55, -0.2, 0.15, 0.45, 0.7, 0.9):
            on, left, track = rnd.random() < 0.5, rnd.randrange(3, 12), blank()
            for (x0, y0, r0), (x1, y1, _) in zip(way, way[1:]):
                dx, dy = x1 - x0, y1 - y0
                far = math.hypot(dx, dy) or 1
                nx, ny = -dy / far, dx / far
                if nx < 0:
                    nx, ny = -nx, -ny
                if on:
                    dots(track, [(round(x0 + nx * r0 * side), round(y0 + ny * r0 * side))], 255)
                left -= far
                if left < 0:
                    on = not on
                    left = rnd.randrange(5, 18) if on else rnd.randrange(3, 9 if side > 0 else 18)
            track = AND(track, inner)
            put(img, track, INK if side > 0.4 else tones[3] if side > -0.3 else tones[2])
            if side > -0.3:
                lines = OR(lines, track)
    # A knot.
    for r, tone in ((4.2, tones[3]), (3, tones[1]), (1.6, hx("2c1a0e"))):
        put(img, disc(127, 183, r * 0.75, r), tone)
    return lines


def turf(img: Image.Image, tones: list) -> None:
    """The grass at the foot, and the shade the tree throws on it."""
    wash(img, AND(disc(136, 206, 78, 7), rag(91, 92, 9)), tones[0], 0.85)
    shade = AND(disc(146, 207, 58, 4), rag(93, 84, 8))
    put(img, shade, tones[1])
    hatch(img, shade, tones[2], 3)
    rnd = random.Random(12)
    for _ in range(40):
        x = rnd.randrange(64, 208)
        if abs(x - 133) < 26:
            continue
        y, tone = 205 + rnd.randrange(0, 5), rnd.choice((tones[1], tones[2], tones[2]))
        for lean, tall in ((-1, 3), (0, 4), (1, 2)):
            stroke(img, [(x + lean, y), (x + lean * 2, y - tall)], tone)


def tree(role: str) -> None:
    kind = KINDS[role]
    # In pencil, the whole of it: how far the crown will come, first.
    sketch = sheet()
    dots(sketch, [p for p in ring(134, 116, 124, 106) if 10 < p[1] < 132 and (p[0] > 56 or p[1] > 60)], PENCIL_PALE, 5, 3)
    crown = tufts(role)
    for x, y, r, seed, _, _ in crown:
        sketched(sketch, x, y, r, seed, kind["cut"])
    timber, mine = wood()
    # Painted, and whose each pixel is.
    art, whose, when = sheet(), blank(), Image.new("L", (WIDE, TALL), 0)
    turf(art, kind["turf"])
    reach = {}
    for x, y, r, _, b, t in crown:
        sx, sy = SEATS[b][t]
        reach[(b, t)] = max(reach.get((b, t), 1), math.hypot(x - sx, y - sy))
    for x, y, r, seed, b, t in crown:
        took = painted(art, x, y, r, seed, kind)
        whose.paste(b * 6 + t + 1, (0, 0, WIDE, TALL), took)
        sx, sy = SEATS[b][t]
        start = 0.22 + 0.55 * math.hypot(x - sx, y - sy) / reach[(b, t)]
        px, tp, box = when.load(), took.load(), took.getbbox()
        for j in range(box[1], box[3]):
            for i in range(box[0], box[2]):
                if tp[i, j]:
                    px[i, j] = min(255, round(255 * (start + 0.2 * min(1, math.hypot(i - x, j - y) / (r + 2)))))
    # What grows among the leaves, clear of the names and the seats.
    taken = [(x - 13, y - 14, x + 13, y + 13) for branch in SEATS for x, y in branch]
    taken += [(x - 21, y + 12, x + 21, y + 27) for branch in SEATS for x, y in branch]
    solid, rnd = grow(timber, 2).load(), random.Random(5)
    things = [sprite(thing, INK) for thing in kind["grown"]]
    for turn in range(3):
        for b in range(3):
            for t in range(6):
                x, y = SEATS[b][t]
                thing = things[(b + t + turn) % 3]
                spots = [(x + i, y + j) for i in range(-28, 29, 4) for j in range(-24, 25, 4) if 15 < math.hypot(i, j) < 30]
                rnd.shuffle(spots)
                for at in spots:
                    box = (at[0] - thing.width / 2, at[1] - thing.height / 2, at[0] + thing.width / 2, at[1] + thing.height / 2)
                    corners_ = [(int(px_), int(py_)) for px_ in (box[0], at[0], box[2]) for py_ in (box[1], at[1], box[3])]
                    if any(not (20 < px_ < 262 and 10 < py_) or whose.getpixel((px_, py_)) != b * 6 + t + 1 or solid[px_, py_] for px_, py_ in corners_):
                        continue
                    if abs(at[0] - FOLD) < 9 or any(box[0] < q[2] and box[2] > q[0] and box[1] < q[3] and box[3] > q[1] for q in taken):
                        continue
                    bit = sheet()
                    stamp(bit, thing, at[0], at[1], rnd.random() < 0.5)
                    art.alpha_composite(bit)
                    m = bit.getchannel("A")
                    whose.paste(b * 6 + t + 1, (0, 0, WIDE, TALL), m)
                    when.paste(250, (0, 0, WIDE, TALL), m)
                    taken.append((box[0] - 6, box[1] - 6, box[2] + 6, box[3] + 6))
                    break
    # The wood over the leaves, each stretch its skill's.
    lines = bark(art, timber, kind["bark"])
    if kind.get("ticks"):
        # White bark, its dark slits.
        slits = blank()
        for i in range(150):
            x, y = rnd.randrange(30, 240), rnd.randrange(30, 206)
            stroke(slits, [(x, y), (x + rnd.randrange(1, 5), y)], 255)
        put(art, AND(slits, shrink(timber)), kind["bark"][3])
    for x in (101, 168):
        stamp(art, sprite(kind["fallen"], INK), x, 206)
    wp, tp = whose.load(), when.load()
    for at, (skill, order) in mine.items():
        wp[at], tp[at] = skill, order
    outline = SUB(grow(timber), timber)
    clear(sketch, grow(timber))
    put(sketch, outline, PENCIL_FIRM)
    put(sketch, AND(lines, over(noise(3, 5), 128)), PENCIL_PALE)
    box = OR(art.getchannel("A"), sketch.getchannel("A")).getbbox()
    lay(sketch, "tree/%s/pencil.png" % role, box)
    lay(art, "tree/%s/painted.png" % role, box)
    owner = Image.merge("RGB", (whose.point(lambda v: v * 10), when, blank()))
    lay(owner, "tree/%s/owner.png" % role, box)
    if kind["animal"]:
        pet = sheet()
        stamp(pet, sprite(kind["animal"]), *kind["at"])
        lay(pet, "tree/%s/animal.png" % role)


# The skill's seat, in its states, stamped on its mark.
DIGITS = (".K.|KK.|.K.|.K.|KKK", "KKK|..K|KKK|K..|KKK", "KKK|..K|.KK|..K|KKK", "K.K|K.K|KKK|..K|..K", "KKK|K..|KKK|..K|KKK",
          "KKK|K..|KKK|K.K|KKK", "KKK|..K|..K|.K.|.K.", "KKK|K.K|KKK|K.K|KKK", "KKK|K.K|KKK|..K|KKK", "KKK|K.K|K.K|K.K|KKK")
TINTS = [ramp("a8482e 7c2c1e"), ramp("56789a 38526f"), ramp("8a3a52 5e2238")]
MX, MY = 60, 60


def circled(name: str, start: float, turn: float, r0: float, r1: float, heavy: bool = False) -> None:
    """The pen's ring round the chosen one, drawn in four strokes."""
    x, y, way = MX, MY, []
    for i in range(401):
        a, r = math.radians(start + turn * i / 400), r0 + (r1 - r0) * i / 400
        p = (round(x + r * math.cos(a)), round(y + r * math.sin(a) * 0.98))
        if not way or p != way[-1]:
            way.append(p)
    for step in range(1, 5):
        img = sheet()
        dots(img, way[:len(way) * step // 4], LAMP)
        # Thicker where the pen bore down.
        if heavy and step > 1:
            dots(img, [(px + 1, py) for px, py in way[len(way) // 6:len(way) // 3]], LAMP)
        if heavy and step > 3:
            dots(img, [(px, py + 1) for px, py in way[len(way) * 5 // 9:len(way) * 3 // 4]], LAMP)
        mark(img, "%s_%d.png" % (name, step), x, y)


def medallions() -> None:
    x, y = MX, MY
    for b, (lit, dark) in enumerate(TINTS):
        for name, r, cast in (("known", 12, True), ("passive", 10.6, False)):
            img = sheet()
            wash(img, shift(disc(x, y, r + 0.6), 1, 2), hx("1f1c0c"), 0.8)
            put(img, disc(x, y, r + 0.6), INK)
            rim = disc(x, y, r - 0.6)
            cel(img, rim, ramp("f6dc8a d9a441 8a6420 6a4a16") if cast else ramp("f0dcae d8bc86 b08d58 8a6a3e"), 2)
            if cast:
                put(img, disc(x, y, r - 2.4), INK)
                for sx, sy in ((10, 0), (-10, 0), (0, 10), (0, -10)):
                    dots(img, [(x + sx, y + sy)], hx("fff3c4"))
            bowl = disc(x, y, r - 3.2 if cast else r - 2)
            put(img, bowl, lit)
            put(img, SUB(bowl, shift(bowl, -3, -3)), dark)
            put(img, SUB(bowl, shift(bowl, 1, 1)), dark)
            mark(img, "medallion_%s_%d.png" % (name, b), x, y)
        # Ready: a ring of wet ink, the wash already rising in it.
        img = sheet()
        put(img, disc(x, y, 12.4), WET[1])
        bowl = disc(x, y, 9.8)
        put(img, bowl, hx("fff8e2"))
        rising = AND(bowl, poly([(x - 14, y + 2), (x - 9, y + 1), (x - 5, y + 3), (x, y + 2), (x + 5, y), (x + 9, y + 2), (x + 14, y + 1), (x + 14, y + 14), (x - 14, y + 14)]))
        put(img, rising, lit)
        put(img, SUB(rising, shift(rising, -2, -3)), dark)
        dots(img, [p for p in ring(x, y, 11.2) if (p[0] - x) + (p[1] - y) < -9], WET[0])
        for dx, dy, r in ((9, 9, 1.6), (12, 12, 1.0), (-13, 6, 0.8), (13, -5, 0.8)):
            put(img, disc(x + dx, y + dy, r), WET[1])
        mark(img, "medallion_ready_%d.png" % b, x, y)
    # In pencil: too early, dashed; and far, dotted, the one before it unknown.
    for name, tone, dash, gap in (("locked", PENCIL_FIRM, 5, 1), ("far", PENCIL, 1, 2)):
        img = sheet()
        put(img, disc(x, y, 11.4), PAPER[0])
        dots(img, ring(x, y, 11), tone, dash, gap)
        if name == "locked":
            dots(img, ring(x, y, 9), PENCIL_PALE, 2, 3)
        mark(img, "medallion_%s.png" % name, x, y)
    img = sheet()
    for r, tone in ((22, hx("f8e8ae")), (18.6, hx("fbefc2")), (15.4, hx("fff8dd"))):
        put(img, disc(x, y, r), tone)
    mark(img, "glow_ready.png", x, y)
    img = sheet()
    stamp(img, sprite("""
.hh...hh.
hhGg.hGGg
.hGGgGGg.
..hGgGg..
....g....
....g....
""", hx("2f4a26")), x + 0.5, y - 15)
    mark(img, "bud.png", x, y)
    # The pen's ring round the chosen one, open where its name is written.
    circled("chosen", 122, 303, 15.2, 16.6, True)
    circled("camp_chosen", -86, 398, 11.4, 12.6)
    # A small key, and the letters it may bear.
    img = sheet()
    kx, ky = x + 6, y - 14
    put(img, box_of(kx, ky, kx + 8, ky + 10, 1), NIGHT)
    put(img, box_of(kx + 1, ky + 1, kx + 7, ky + 9), CREAM)
    for x0, y0, x1, y1, tone in ((kx + 1, ky + 1, kx + 7, ky + 1, hx("fffaea")), (kx + 1, ky + 1, kx + 1, ky + 7, hx("fffaea")),
                                 (kx + 1, ky + 8, kx + 7, ky + 8, DUSK), (kx + 1, ky + 9, kx + 7, ky + 9, RIM)):
        put(img, box_of(x0, y0, x1, y1), tone)
    mark(img, "keycap.png", x, y)
    img = sheet()
    for i, rows in enumerate(DIGITS):
        for j, row in enumerate(rows.split("|")):
            dots(img, [(10 + i * 4 + n, 10 + j) for n, c in enumerate(row) if c == "K"], INK)
    save(img, "digits.png", (10, 10, 50, 15))
    # Where the key would be on a skill still too early: a tag for its level.
    img = sheet()
    tag = OR(box_of(kx - 1, ky + 1, kx + 9, ky + 9, 1), poly([(kx - 1, ky + 9), (kx + 2, ky + 9), (kx - 2, ky + 12)]))
    put(img, grow(tag), PENCIL_FIRM)
    put(img, tag, PAPER[0])
    dots(img, [(kx, ky + 8), (kx + 8, ky + 8), (kx + 9, ky + 7)], PAPER[3])
    mark(img, "level_tag.png", x, y)


# The map's own hand: its inks, a peak and the stamps the climb is made of,
# copied from tools/map_ink.py so that this script stands alone.
MAP_INKS = {
    ".": (0, 0, 0, 0), "K": (58, 36, 20, 255), "s": (58, 36, 20, 70),
    "h": (255, 252, 240, 255), "l": (232, 226, 206, 255), "m": (196, 190, 172, 255),
    "d": (150, 143, 134, 255), "D": (112, 104, 100, 255), "t": (132, 92, 58, 255),
    "T": (203, 163, 112, 255), "R": (176, 58, 30, 255), "r": (216, 98, 62, 255),
    "W": (255, 250, 234, 255), "w": (226, 207, 162, 255), "N": (142, 136, 128, 255),
    "n": (190, 184, 172, 255), "G": (242, 193, 78, 255), "Y": (250, 214, 110, 255),
}


def jag(seed: int, at: float) -> float:
    """Smooth noise along a line, -1 to 1."""
    def dot(i: int) -> float:
        n = (i * 374761393 + seed * 1442695041) & 0xFFFFFFFF
        n = ((n ^ (n >> 13)) * 1274126177) & 0xFFFFFFFF
        return ((n ^ (n >> 16)) & 0xFFFF) / 32767.5 - 1.0
    i = math.floor(at)
    t = at - i
    t = t * t * (3 - 2 * t)
    return dot(i) * (1 - t) + dot(i + 1) * t


def peak(wide: int, tall: int, seed: int) -> Image.Image:
    """One mountain `wide` by `tall`."""
    art = Image.new("RGBA", (wide, tall), (0, 0, 0, 0))
    apex = wide * (0.46 + 0.07 * jag(seed, 0.5))
    # Its slopes' jags: as many up a tall one as up a small one, or it is a fir.
    rough = min(max(0.6, wide / 16.0), 2.8)
    beat = 0.42 * min(1.0, 34 / tall)
    edges = []
    for y in range(tall):
        t = y / (tall - 1)
        # Steep at the head, spreading at the foot.
        spread = 0.72 * t + 0.28 * t * t
        west = apex - apex * spread + rough * jag(seed + 1, y * beat) * min(1.0, t * 3)
        east = apex + (wide - 1 - apex) * spread + rough * jag(seed + 2, y * beat) * min(1.0, t * 3)
        ridge = apex + (wide * 0.10) * t + rough * 1.5 * jag(seed + 3, y * beat * 0.86) * min(1.0, t * 2.5)
        west = max(0, round(west))
        east = min(wide - 1, round(east))
        edges.append((west, min(max(round(ridge), west + 1), east - 1) if east - west > 2 else round(apex), east))
    pixels = art.load()
    for y, (west, ridge, east) in enumerate(edges):
        for x in range(west, east + 1):
            if x <= ridge:
                # The lit face, a little greyer toward its foot and its edge.
                tone = "h" if x > west + 1 or y < tall * 0.5 else "l"
            else:
                tone = "d" if x < east - 1 else "D"
            pixels[x, y] = MAP_INKS[tone]
    # Creases: off the ridge every few rows, down each face.
    step = max(3, round(tall / 5))
    for n, top in enumerate(range(step // 2 + 1, tall - 1, step)):
        x, y = edges[top][1], top
        run = max(2, round((tall - top) * (0.55 + 0.25 * jag(seed + 9, n))))
        for i in range(run):
            px, py = x + 1 + round(i * 0.8), y + i
            if py < tall and px < edges[py][2]:
                pixels[px, py] = MAP_INKS["D"]
        for i in range(max(2, run // 2)):
            px, py = x - 1 - round(i * 0.7), y + 1 + i
            if py < tall and px > edges[py][0]:
                pixels[px, py] = MAP_INKS["m"]
    # The pen: the slopes' lines, darker down the shaded side.
    for y, (west, ridge, east) in enumerate(edges):
        before = edges[y - 1] if y else (west, ridge, east)
        for x in range(west, max(west, before[0] - 1) + 1):
            pixels[x, y] = MAP_INKS["K"]
        for x in range(min(east, before[2] + 1), east + 1):
            pixels[x, y] = MAP_INKS["K"]
    # The foot fades into the ground, a pixel in two, then one in three.
    for x in range(wide):
        for up, keep in ((0, 3), (1, 2)):
            y = tall - 1 - up
            r, g, b, a = pixels[x, y]
            if a and (x + up) % keep:
                pixels[x, y] = (r, g, b, 90)
    return art


def drawn(rows: str) -> Image.Image:
    """A stamp drawn by hand, a letter a pixel."""
    lines = rows.strip("\n").split("\n")
    wide = max(len(line) for line in lines)
    art = Image.new("RGBA", (wide, len(lines)), (0, 0, 0, 0))
    for y, line in enumerate(lines):
        for x, letter in enumerate(line):
            art.putpixel((x, y), MAP_INKS[letter])
    return art


PINES = ["""
...K...
..KhK..
..KlK..
.KhmdK.
..KmK..
.KlmdK.
KhlmddK
.KlmdK.
KhlmmdK
KllmddK
.KKtKK.
.sstsss
""", """
...K...
..KhK..
.KhmK..
..KmdK.
.KlmK..
.KhmdK.
KhlmddK
..KmdK.
.KlmmdK
KhlmmdK
.KKtKK.
.sstsss
""", """
.......
...K...
..KhK..
..KlK..
.KhmdK.
.KlmdK.
..KmK..
.KhmmdK
KhlmmdK
KlmmddK
.KKtKK.
.sstsss
"""]
FLAG = """
...KK........
..KWRKKK.....
..KWRrrRKKK..
..KWRrRRRRRKK
..KWRRRRRRRRK
..KWRRRRRKKK.
..KWRRKKK....
..KWKK.......
..KwK........
..KwK........
..KwK........
.KKwKKs......
.KKKKKsss....
"""
FLAG_FAR = """
...KK........
..KWNKKK.....
..KWNnnNKKK..
..KWn.....NKK
..KWN......nK
..KWn..NNKKK.
..KWNnKK.....
..KWKK.......
..KwK........
..KwK........
..KwK........
.KKwKKs......
.KKKKKsss....
"""
DRAGON = """
...........K...................
..........KRK......KK..........
.........KRrRK...KKRRK.........
........KRrrRRK.KRrRRRK........
...K...KRrrRRRRKRrrRRRRK.......
..KRK..KRrRRKRRKRrRRKKRRK......
.KRRKKKRRRRRRRRRRRRK..KKK......
KRYRRRRRRRRRRRRRRRRRKK.........
.KRRRKKKRRRRRRRRRRRRRRKK....KK.
..KKK...KKrrrrRRRRKKRRRRKKKKRRK
..........KKKKKKKK..KKRRRRRRRK.
............K.K.......KKKKKKK..
............KK.KK..............
"""


# The climb.
CAMPS = {"1,a": (314, 97), "1,b": (358, 97), "2,a": (318, 72), "2,b": (355, 71), "3,a": (318, 39), "3,b": (348, 31)}
START = (335, 114)
WAYS = {
    "0_1a": [START, (327, 112), (320, 106), (314, 97)], "0_1b": [START, (346, 112), (353, 106), (358, 97)],
    "1a_2a": [(314, 97), (311, 86), (318, 72)], "1a_2b": [(314, 97), (324, 91), (336, 85), (355, 71)],
    "1b_2a": [(358, 97), (348, 91), (336, 85), (318, 72)], "1b_2b": [(358, 97), (361, 86), (355, 71)],
    "2a_3a": [(318, 72), (324, 63), (318, 57), (319, 46)], "2b_3b": [(355, 71), (347, 62), (353, 52), (347, 38)],
}
COURIER = """
...KKKK...
..KRrrRK..
.KRrRRRqK.
KKKKKKKKKK
..KSSsK...
..KSKSK...
.KRRRRqK..
KrRRtRRqK.
KrRtRRTTK.
KRtRRRTtK.
.KRRRqKKK.
.KRRqRqK..
..KtKtK...
..KKKKK...
"""


def climb() -> None:
    """The mountain, its flags, and the ways between its camps."""
    img = sheet()
    wash(img, AND(disc(336, 66, 58, 48), rag(61, 84, 24)), hx("a9cdca"), 0.4)
    wash(img, AND(disc(340, 60, 44, 34), rag(64, 128, 26)), hx("8fbcbd"), 0.28)
    snow, rock = hx("fffaf0"), hx("d9c0a4")

    def tinted(art: Image.Image, tint: Color) -> Image.Image:
        px = art.load()
        for y in range(art.height):
            for x in range(art.width):
                r, g, b, a = px[x, y]
                if a and (r, g, b) != INK:
                    tone = snow if y < art.height * 0.24 + 2 * jag(5, x * 0.7) else tint
                    px[x, y] = tuple(v * w // 255 for v, w in zip((r, g, b), tone)) + (255 if a > 90 else 120,)
        return art

    for wide, tall, seed, x, y in ((30, 30, 21, 294, 88), (34, 34, 25, 345, 87), (58, 72, 4, 294, 45), (66, 82, 9, 315, 35)):
        img.alpha_composite(tinted(peak(wide, tall, seed), rock), (x, y))
    for i, (x, y) in enumerate(((299, 120), (306, 122), (313, 120), (357, 121), (365, 122), (373, 120))):
        img.alpha_composite(tinted(drawn(PINES[i % 3]), hx("8fae6a")), (x - 3, y - 11))
    lay(img, "mountain.png")
    beast = sheet()
    beast.alpha_composite(drawn(DRAGON), (374, 45))
    lay(beast, "dragon.png")
    for name, pts in WAYS.items():
        line = line_of(pts)[6:-6] if name[0] != "0" else line_of(pts)[3:-5]
        img = sheet()
        for dx, dy in ((0, 1), (1, 0), (-1, 0), (0, -1)):
            dots(img, [(x + dx, y + dy) for x, y in line], hx("f3e2bf"), 2, 2)
        dots(img, line, INK, 2, 2)
        lay(img, "way_%s_pencil.png" % name)
        img = sheet()
        lane = blank()
        for x, y in line:
            ImageDraw.Draw(lane).rectangle([x - 1, y - 1, x + 1, y + 1], fill=255)
        put(img, AND(SUB(grow(lane), lane), over(noise(3, 31), 60)), INK)
        put(img, lane, hx("fbeecb"))
        dots(img, line, hx("8c2a14"), 2, 2)
        lay(img, "way_%s_ink.png" % name)
    # The flags: its own shape for each state.
    x, y = MX, MY
    red, grey = drawn(FLAG), drawn(FLAG_FAR)
    img = sheet()
    for r, tone in ((11.5, hx("fbefc2")), (9.9, hx("fff8dd"))):
        put(img, disc(x, y, r), tone)
    dots(img, ring(x, y, 9.4) + ring(x, y, 8.6), WET[1])
    dots(img, [p for p in ring(x, y, 9) if (p[0] - x) + (p[1] - y) < -8], WET[0])
    stamp(img, red, x + 1, y)
    mark(img, "flag_ready.png", x, y)
    img = sheet()
    stamp(img, grey, x + 3, y)
    mark(img, "flag_far.png", x, y)
    tent = """
......K......
.....KWK.....
....KWWwK....
...KWWWwwK...
..KWWWKwwwK..
.KWWWKKKwwwK.
KKKKKKKKKKKKK
"""
    img = sheet()
    stamp(img, red, x + 5, y - 3)
    stamp(img, sprite(tent), x - 2, y + 4)
    mark(img, "flag_walked.png", x, y)
    img = sheet()
    for r, tone in ((12, hx("f8e3a0")), (9, hx("fcf0c4"))):
        put(img, disc(x, y + 1, r), tone)
    stamp(img, drawn(FLAG.replace("R", "G").replace("r", "Y")), x + 5, y - 3)
    stamp(img, sprite(tent), x - 8, y + 4)
    stamp(img, sprite("""
..Y..
.YrY.
.rRr.
KtKtK
"""), x + 9, y + 6)
    mark(img, "flag_here.png", x, y)
    img = sheet()
    stamp(img, sprite(COURIER), x, y - 6)
    mark(img, "courier.png", x, y)


# The specimen card and what is pressed or pinned beside it.
CARD_BOX = (265, 130, 409, 208)


def corners(img: Image.Image, box: tuple, size: int, which: tuple) -> None:
    """Paper corners a card is tucked under."""
    x0, y0, x1, y1 = box
    for cx, cy, sx, sy in ((x0, y0, 1, 1), (x1, y0, -1, 1), (x0, y1, 1, -1), (x1, y1, -1, -1)):
        if (sx, sy) in which:
            tri = poly([(cx - sx * 2, cy - sy * 2), (cx + sx * size, cy - sy * 2), (cx - sx * 2, cy + sy * size)])
            put(img, shift(tri, 1, 1), hx("a88656"))
            pen(img, tri, hx("5e3b1d"))
            cel(img, tri, KRAFT, 2)


def slip(box: tuple, rules: tuple, tucked: tuple, size: int) -> Image.Image:
    """A card on the page: `rules` the lines ruled across it."""
    x0, y0, x1, y1 = box
    img, m = sheet(), box_of(*box)
    put(img, shift(m, 2, 2), hx("a88656"))
    put(img, shift(m, 1, 1), hx("8d6a3f"))
    put(img, m, CARD[0])
    put(img, AND(m, over(noise(20, 7), 150)), CARD[1])
    put(img, SUB(m, shrink(m)), CARD[3])
    inner = box_of(x0 + 3, y0 + 3, x1 - 3, y1 - 3)
    put(img, SUB(inner, shrink(inner)), CARD[2])
    for ax, ay, bx in rules:
        dots(img, [(x, ay) for x in range(ax, bx + 1)], CARD[2])
    corners(img, box, size, tucked)
    return img


def wreath(name: str, leaf: str, hung: tuple, line: Color) -> None:
    """Leaves round the card's picture, two fruits tied at the foot."""
    x, y, img, leaf = MX, MY, sheet(), sprite(leaf, line)
    for dx, dy, turn in ((-15, 8, 60), (-18, -1, 90), (-15, -10, 125), (15, 8, -60), (18, -1, -90), (15, -10, -125), (-8, 15, 40), (8, 15, -40)):
        stamp(img, leaf.rotate(turn, expand=True, resample=Image.NEAREST), x + dx, y + dy)
    for side, thing in zip((-1, 1), hung):
        art = sprite(thing, INK)
        stamp(img, art, x + (art.width // 2 - 1) * side, y + 18, side > 0)
    mark(img, name, x, y)


def beside() -> None:
    x0, y0, x1, _ = CARD_BOX
    lay(slip(CARD_BOX, ((x0 + 14, y0 + 58, x1 - 14),), ((-1, 1), (1, -1), (-1, -1)), 13), "card.png")
    # A stain and a wreath, where the card's picture is.
    x, y = MX, MY
    for b, (lit, _) in enumerate(TINTS):
        img = sheet()
        rnd = random.Random(b + 2)
        for far, k in ((22.5, 0.5), (16, 0.4)):
            turns = [i * math.pi / 5.5 for i in range(11)]
            drop = blob([(x + math.cos(a) * far * rnd.uniform(0.88, 1.1), y + math.sin(a) * far * 0.93 * rnd.uniform(0.88, 1.1)) for a in turns])
            wash(img, drop, mix(lit, PAPER[0], 0.4), k)
            # Where the wash dried last.
            wash(img, SUB(drop, shrink(drop)), lit, 0.35)
        mark(img, "stain_%d.png" % b, x, y)
    wreath("wreath.png", OAK_LEAF, (ACORN, ACORN), hx("33401f"))
    for role, kind in KINDS.items():
        wreath("tree/%s/wreath.png" % role, *kind["wreath"], kind["line"])
    img = sheet()
    put(img, disc(x, y, 2.4), INK)
    put(img, disc(x, y, 1.5), hx("d8623e"))
    dots(img, [(x - 1, y - 1)], hx("f6b08c"))
    mark(img, "pin.png", x, y)
    for name, art in (("acorn", sprite(ACORN, INK)), ("acorn_empty", sprite(ACORN))):
        img = sheet()
        stamp(img, art, x + 0.5, y)
        if name == "acorn_empty":
            m = img.getchannel("A")
            clear(img, m)
            put(img, SUB(grow(m), m), PENCIL)
            dots(img, [(px, y - 1) for px in range(x - 3, x + 4)], PENCIL)
            hatch(img, AND(m, box_of(x - 4, y - 6, x + 4, y - 2)), PENCIL_PALE, 3)
        mark(img, name + ".png", x, y)
    img = sheet()
    dots(img, [(x + i, y) for i in range(6)] + [(x + 4, y - 1), (x + 4, y + 1), (x + 3, y - 2), (x + 3, y + 2)], hx("2f6b22"))
    mark(img, "arrow.png", x, y)
    pressed()
    # The paper the wash is kept off behind a name: a nine-slice, four in.
    img = sheet()
    m = box_of(20, 20, 43, 28, 3)
    m = OR(shrink(m), AND(m, over(noise(2.3, 77), 118)))
    put(img, m, PAPER[1])
    save(img, "name_gap.png", (20, 20, 44, 29))


def pressed() -> None:
    """A flower pressed between the pages, under its slip of paper."""
    img, green, line = sheet(), ramp("a3bd74 749a55 517a48 365537"), hx("33401f")
    wash(img, AND(disc(237, 184, 16, 22), rag(95, 118, 9)), hx("d9c07e"), 0.6)
    stroke(img, [(229, 206), (233, 194), (234, 184), (238, 175)], hx("4d6236"))
    stroke(img, [(230, 206), (234, 194), (235, 184), (239, 175)], hx("7f9450"))
    for pts in ([(234, 192, 0.8), (241, 187, 2.4), (247, 185, 0.7)], [(232, 197, 0.8), (225, 192, 2.4), (221, 187, 0.7)], [(235, 184, 0.7), (229, 179, 1.8), (226, 175, 0.7)]):
        part(img, limb(pts), green, 2, line)
        stroke(img, [p[:2] for p in pts], green[3])
    for i in range(6):
        a = math.radians(i * 60 + 12)
        part(img, disc(239 + 5.6 * math.cos(a), 170 + 5.2 * math.sin(a), 3.7), ramp("c9b8e8 9a83cc 705a9e 4a3a72"), 2, hx("33284f"))
    part(img, disc(239, 170, 2.6), ramp("fff3c4 f2c14e a06a24 7c4c1e"), 1, hx("5e3b1d"))
    tape = poly([(222, 199), (242, 195), (243, 200), (223, 204)])
    put(img, shift(tape, 1, 1), hx("a88656"))
    pen(img, tape, hx("b28f5a"))
    cel(img, tape, ramp("fffaea f6ead0 dfc692 cfb079"), 1)
    lay(img, "pressed.png")


# The Stats page. The hero stands on HERO, the middle of the face.
HERO = (112, 60)
DIAL, DIAL_R = (316, 84), 59
STATS = {
    "strength": (-90, ramp("d9603f a5321f")), "dexterity": (-18, ramp("a8b85a 6d7f36")), "endurance": (54, ramp("eebb52 b97a24")),
    "defense": (126, ramp("9db2c4 5f7690")), "intelligence": (198, ramp("b392d6 76529c")),
}
STEPS, SHORTEST, LONGEST = 23, 19, 41
STATS_CARD = (224, 147, 409, 209)
# The weapon's tag, by the stat it asks for; the seals' first.
TAGS = {"strength": (397, 28), "dexterity": (397, 45), "intelligence": (236, 45)}
SEALS = (402, 93)


def way_of(turn: float, r: float) -> tuple:
    return (DIAL[0] + r * math.cos(math.radians(turn)), DIAL[1] + r * math.sin(math.radians(turn)))


def seat_of(stat: str) -> tuple:
    x, y = way_of(STATS[stat][0], DIAL_R + 1)
    return (round(x), round(y))


def backdrop() -> None:
    """Behind the hero: a low sun, the ranges far off, the ground."""
    x, y = HERO
    img = sheet()
    sun = disc(x, y - 2, 47)
    wash(img, AND(grow(sun, 3), over(noise(6, 15), 96)), hx("f0c877"), 0.55)
    wash(img, sun, hx("f5cf7e"), 0.72)
    wash(img, disc(x, y - 2, 37), hx("fbe3a4"), 0.7)
    dots(img, ring(x, y - 2, 47), hx("b98a4a"), 7, 2)
    for wide, tall, seed, at in ((26, 17, 3, 18), (38, 28, 11, 34), (28, 18, 8, 58), (34, 24, 15, 142), (42, 30, 7, 158), (26, 18, 2, 180)):
        art = peak(wide, tall, seed)
        px = art.load()
        for j in range(art.height):
            for i in range(art.width):
                if px[i, j][3]:
                    px[i, j] = mix(px[i, j], hx("e6d3a0"), 0.62) + (255 if px[i, j][3] == 255 else 90,)
        img.alpha_composite(art, (at, 112 - tall))
    for pts, tone, k in (([(20, 112), (50, 106), (92, 110), (140, 105), (190, 107), (206, 113)], "c9cf9c", 0.6),
                         ([(20, 124), (44, 119), (84, 124), (132, 118), (180, 122), (206, 119)], "b3c285", 0.6),
                         ([(20, 139), (60, 134), (110, 140), (160, 133), (206, 138)], "98b074", 0.6)):
        hill = poly(spline(pts, 8) + [(206, 156), (20, 156)])
        wash(img, AND(AND(hill, disc(x, y + 66, 96, 50)), over(noise(7, 60 + pts[1][1]), 34)), hx(tone), k)
    grass = AND(disc(x + 6, y + 95, 58, 5), over(noise(5, 17), 80))
    put(img, grass, hx("7d8a52"))
    hatch(img, grass, hx("3f4a2a"), 3)
    rnd = random.Random(4)
    for _ in range(40):
        gx, gy = x + rnd.randrange(-66, 72), y + 97 + rnd.randrange(-2, 4)
        stroke(img, [(gx, gy), (gx + rnd.choice((-1, 0, 1)), gy - rnd.randrange(2, 6))], rnd.choice((hx("5f8440"), hx("3f6236"), INK)))
    lay(img, "backdrop.png")


def ribbon() -> None:
    """The banderole the name is written on."""
    img, x, y = sheet(), HERO[0], 158
    for side in (-1, 1):
        part(img, poly([(x + side * 52, y + 4), (x + side * 76, y + 3), (x + side * 70, y + 10), (x + side * 77, y + 18), (x + side * 52, y + 17)]), ramp("f1dfae dcc391 b99a62 8d6a3f"))
        part(img, poly([(x + side * 52, y + 14), (x + side * 60, y + 14), (x + side * 52, y + 18)]), ramp("8d6a3f 7a5830 5e3b1d 5e3b1d"), 1)
    top = [(at, y + 2 * ((at - x) / 60.0) ** 2 - 2) for at in range(x - 60, x + 61, 6)]
    part(img, poly(top + [(at, up + 15) for at, up in reversed(top)]), ramp("fffaea f8edcc e2cfa2 b99a62"), 2, INK, True)
    lay(img, "ribbon.png")


def postmark() -> None:
    """The post's mark, struck a little dry: a letter in a ring, and the
    waves that cancel."""
    x, y, m = 184, 32, blank()
    for r in (13.8, 14.6, 11.2):
        dots(m, ring(x, y, r), 255)
    for i in range(12):
        dots(m, [(round(x + 12.6 * math.cos(i * math.pi / 6)), round(y + 12.6 * math.sin(i * math.pi / 6)))], 255)
    letter = blank()
    stroke(letter, [(x - 7, y - 5), (x + 7, y - 5), (x + 7, y + 5), (x - 7, y + 5), (x - 7, y - 5), (x, y + 1), (x + 7, y - 5)], 255)
    dots(letter, [(x - 6, y + 4), (x - 5, y + 3), (x - 4, y + 2), (x + 6, y + 4), (x + 5, y + 3), (x + 4, y + 2)], 255)
    for row in range(4):
        dots(m, [(px, round(y - 7 + row * 4.6 + 1.3 * math.sin(px / 2.6))) for px in range(x - 31, x - 15)], 255)
    img = sheet()
    wash(img, AND(m, over(noise(2.2, 9), 58)), LAMP, 0.66)
    wash(img, letter, LAMP, 0.66)
    lay(img, "postmark.png")


def dial() -> None:
    """The star's dial: a pale wash a stat, the rings its points are read
    on."""
    x, y = DIAL
    img = sheet()
    wash(img, disc(x, y, DIAL_R), hx("fbf0cf"), 0.8)
    wash(img, AND(disc(x, y, 50), rag(81, 122)), hx("f3dfae"), 0.6)
    for turn, (lit, _) in STATS.values():
        slice_ = AND(poly([(x, y)] + [way_of(turn + t, 62) for t in range(-36, 37, 6)]), disc(x, y, DIAL_R - 5))
        wash(img, AND(slice_, rag(90 + turn % 7, 66, 11)), lit, 0.17)
        wash(img, AND(slice_, rag(60 + turn % 11, 132, 14)), lit, 0.13)
    for r, tone in ((23, PENCIL_PALE), (31, PENCIL_PALE), (39, PENCIL)):
        dots(img, ring(x, y, r), tone, 2, 2)
    dots(img, ring(x, y, DIAL_R + 2), INK)
    dots(img, ring(x, y, DIAL_R - 1), FADED)
    for i in range(60):
        turn = i * 6 - 90
        stroke(img, [way_of(turn, DIAL_R - (4 if i % 6 == 0 else 2)), way_of(turn, DIAL_R + 1)], INK if i % 6 == 0 else FADED)
    for turn, _ in STATS.values():
        stroke(img, [way_of(turn, 6), way_of(turn, DIAL_R - 4)], PENCIL_PALE, 1, 2)
    lay(img, "dial.png")
    img = sheet()
    put(img, disc(x, y, 3.4), INK)
    put(img, disc(x, y, 2.2), BRASS[1])
    dots(img, [(x - 1, y - 1)], BRASS[0])
    lay(img, "star_hub.png")


def strip(frames: list, name: str) -> None:
    """Frames of one size side by side; its place is each frame's."""
    whole = blank()
    for frame in frames:
        whole = OR(whole, frame.getchannel("A"))
    box = whole.getbbox()
    wide, tall = box[2] - box[0], box[3] - box[1]
    out = Image.new("RGBA", (wide * len(frames), tall), (0, 0, 0, 0))
    for i, frame in enumerate(frames):
        out.paste(frame.crop(box), (wide * i, 0))
    out.save(os.path.join(OUT, name), optimize=True)
    PLACES[name] = [box[0], box[1]]
    STRIPS[name] = [wide, tall, len(frames)]


def star() -> None:
    """The star's five points, each in STEPS lengths, two-faced like a
    chart's rose; and where one more would take it, dotted."""
    for stat, (turn, (lit, dark)) in STATS.items():
        points, ghosts = [], []
        for step in range(STEPS):
            r = SHORTEST + float(LONGEST - SHORTEST) * step / (STEPS - 1)
            tip, left, right = way_of(turn, r), way_of(turn - 36, 12), way_of(turn + 36, 12)
            a, b = poly([DIAL, left, tip]), poly([DIAL, right, tip])
            img, whole = sheet(), OR(a, b)
            put(img, shift(grow(whole), 1, 1), hx("5e3b1d"))
            pen(img, whole)
            put(img, b, dark)
            put(img, a, lit)
            put(img, SUB(a, shift(a, 2, 2)), mix(lit, hx("fffae6"), 0.35))
            hatch(img, AND(shrink(b), over(noise(4, 31), 90)), mix(dark, INK, 0.45), 4)
            stroke(img, [DIAL, tip], INK)
            points.append(img)
            img, far, hips = sheet(), way_of(turn, r + 5), [way_of(turn + side * 34, 18) for side in (-1, 1)]
            wash(img, poly([DIAL, hips[0], far, hips[1]]), mix(lit, PAPER[0], 0.35), 0.6)
            for hip in hips:
                stroke(img, [hip, far], LAMP, 1, 2)
            ghosts.append(img)
        strip(points, "star_%s.png" % stat)
        strip(ghosts, "ghost_%s.png" % stat)


def seats() -> None:
    """The stats' seats round the dial, their glow and the pen's ring; and
    the seals of what is beyond the tree."""
    x, y = MX, MY
    for stat, (_, (_, dark)) in STATS.items():
        img = sheet()
        wash(img, shift(disc(x, y, 11), 1, 2), hx("5a3a1c"), 0.6)
        put(img, disc(x, y, 11), INK)
        cel(img, disc(x, y, 10), ramp("f6dc8a d9a441 8a6420 6a4a16"), 2)
        bowl = disc(x, y, 8.6)
        put(img, bowl, mix(dark, INK, 0.25))
        put(img, SUB(bowl, shift(bowl, -3, -3)), mix(dark, INK, 0.5))
        dots(img, ring(x, y, 8.8), INK)
        mark(img, "stat_%s.png" % stat, x, y)
    img = sheet()
    for r, tone in ((17, hx("f8e8ae")), (14.6, hx("fff3cf"))):
        put(img, disc(x, y, r), tone)
    mark(img, "stat_glow.png", x, y)
    circled("stat_chosen", -86, 397, 13.0, 14.6)
    circled("seal_chosen", -86, 396, 8.8, 10.0)
    wax = {"power": ("f0c05a c98a2c 9a6420 6a4014", """
...W...
..WWW..
.WWWWW.
...W...
..WWW..
.WWWWW.
"""), "steal": ("e2734f b03a1e 7c2414 561911", """
...W...
..WWW..
..WWW..
.WWWWW.
.WWWWW.
..WWW..
"""), "vigor": ("aab6c6 71829a 4c5b74 323e54", """
WWWWWWW
WWWWWWW
WWWWWWW
.WWWWW.
..WWW..
...W...
""")}
    for i, (name, (tones, emblem)) in enumerate(wax.items()):
        img, rnd = sheet(), random.Random(i + 3)
        rim = blob([(x + (6.7 + rnd.uniform(-0.7, 0.7)) * math.cos(k * math.pi / 5), y + (6.6 + rnd.uniform(-0.7, 0.7)) * math.sin(k * math.pi / 5)) for k in range(10)], 6)
        part(img, rim, ramp(tones), 2, INK, True)
        dots(img, ring(x, y, 5), ramp(tones)[2])
        sign = sprite(emblem)
        low = Image.new("RGBA", sign.size, ramp(tones)[3] + (255,))
        low.putalpha(sign.getchannel("A"))
        high = Image.new("RGBA", sign.size, ramp(tones)[0] + (255,))
        high.putalpha(sign.getchannel("A"))
        stamp(img, high, x + 1, y + 1)
        stamp(img, low, x, y)
        mark(img, "seal_%s.png" % name, x, y)
    # The tape the three are pressed on.
    x, y = SEALS
    img, tape = sheet(), poly([(x - 3, y - 10), (x + 3, y - 10), (x + 3, y + 45), (x, y + 41), (x - 3, y + 45)])
    part(img, tape, ramp("d9603f b03a1e 7c2414 561911"), 1, INK, True)
    lay(img, "beyond.png")


def weapon_tags() -> None:
    """The paper tag tied to the stat the weapon asks for; the game lays the
    weapon's own icon on it."""
    for stat, (x, y) in TAGS.items():
        sx, sy = seat_of(stat)
        img, side = sheet(), 1 if x > sx else -1
        far = math.hypot(sx - x, sy - y)
        edge = (round(sx + (x - sx) / far * 12), round(sy + (y - sy) / far * 12))
        thread = [(x - side * 11, y), (sx + side * 12, y)] if stat == "strength" else [(x - side * 11, y), (x - side * 14, y + 3), edge]
        tag = poly([(x - side * 13, y - 4), (x - side * 9, y - 9), (x + side * 9, y - 9), (x + side * 9, y + 9), (x - side * 9, y + 9), (x - side * 13, y + 4)])
        put(img, shift(tag, 1, 2), hx("c9ab72"))
        part(img, tag, ramp("fffaea f6e9c6 e0cb9a b99a62"), 1)
        put(img, disc(x - side * 11, y, 1.2), INK)
        stroke(img, thread, LAMP)
        lay(img, "weapon_%s.png" % stat)


def bars() -> None:
    """Health, energy and mana: a bar empty, and each full, for the game to
    cut."""
    x, y = MX, MY
    m = box_of(x, y, x + 65, y + 5, 2)
    img = sheet()
    put(img, grow(m), INK)
    put(img, m, hx("cbb07c"))
    dots(img, [(px, y) for px in range(x + 2, x + 64)], hx("a98f5c"))
    mark(img, "bar_empty.png", x, y)
    for name, tones in (("health", ramp("f0866a c23b28 8e2218")), ("energy", ramp("ffe89a eebb52 b97a24")), ("mana", ramp("a9cdf2 4a7fc4 274a86"))):
        img = sheet()
        put(img, m, tones[1])
        put(img, AND(m, box_of(x + 1, y + 1, x + 64, y + 1)), tones[0])
        put(img, AND(m, box_of(x, y + 4, x + 65, y + 5)), tones[2])
        mark(img, "bar_%s.png" % name, x, y)


def callouts() -> None:
    """The pen's lines from the numbers to what they speak of."""
    img = sheet()
    for pts in ([(34, 45), (40, 50)], [(187, 78), (176, 84), (166, 98)], [(48, 127), (58, 131), (70, 131)]):
        stroke(img, pts, INK)
        put(img, disc(*pts[-1], 1.2), INK)
    lay(img, "callouts.png")


def stats_page() -> None:
    backdrop()
    ribbon()
    postmark()
    callouts()
    bars()
    dial()
    star()
    seats()
    weapon_tags()
    x0, y0, x1, _ = STATS_CARD
    lay(slip(STATS_CARD, ((x0 + 13, y0 + 34, x1 - 13),), ((1, 1), (-1, 1), (1, -1), (-1, -1)), 11), "card_stats.png")


STRIPS: dict = {}


def stats_marks() -> dict:
    x0, y0, x1, y1 = STATS_CARD
    seats_, labels = {}, {}
    for stat in STATS:
        x, y = seat_of(stat)
        seats_[stat] = [x, y]
        left = stat in ("defense", "intelligence")
        labels[stat] = {"box": [220, y - 8, x - 13 - 220, 16] if left else [x + 13, y - 8, 412 - x - 13, 16], "align": "right" if left else "left"}
    labels["strength"]["box"] = [seats_["strength"][0] + 18, 10, 46, 16]
    return {
        "title": [19, 11, 70, 14], "hero": list(HERO), "ribbon": [HERO[0] - 56, 157, 112, 13], "rank": [HERO[0] - 84, 174, 168, 8], "class": [HERO[0] - 84, 181, 168, 7],
        "attack": {"words": [20, 34, 44, 7], "number": [20, 41, 24, 11], "align": "left"},
        "armor": {"words": [160, 66, 44, 7], "number": [180, 73, 24, 11], "align": "right"},
        "load": {"words": [20, 114, 44, 7], "number": [20, 121, 28, 10], "heavy": [20, 131, 44, 14], "align": "left"},
        "health": {"icon": [27, 199], "words": [38, 191, 34, 7], "number": [72, 191, 32, 7], "bar": [38, 200]},
        "energy": {"icon": [120, 199], "words": [131, 191, 34, 7], "number": [165, 191, 32, 7], "bar": [131, 200]},
        "points": {"words": [224, 12, 74, 8], "acorns": [229, 28], "step": [10, 0], "most": 5},
        "dial": list(DIAL), "seats": seats_, "labels": labels, "icon": [-8, -8],
        "weapon": {stat: list(at) for stat, at in TAGS.items()},
        "star": {"steps": STEPS, "shortest": SHORTEST, "longest": LONGEST},
        "card": {"box": [x0, y0, x1 - x0 + 1, y1 - y0 + 1], "name": [x0 + 13, y0 + 4, 84, 12], "button": [x0 + 98, y0 + 4, 74, 12], "words": [x0 + 13, y0 + 18, 160, 14],
                 "numbers": [[x0 + 13, y0 + 36, 50, 14], [x0 + 65, y0 + 36, 58, 14], [x0 + 125, y0 + 36, 50, 14]], "undo": [x0 + 13, y0 + 51, 160, 7]},
        "beyond": {"seals": {name: [SEALS[0], SEALS[1] + 16 * i] for i, name in enumerate(("power", "steal", "vigor"))}, "words": [380, 76, 32, 7]},
        "keys": [0, 224, 427, 11],
    }


def marks() -> dict:
    """Where everything stands and is written on the two pages, in art
    pixels: a box is [x, y, wide, tall]."""
    x0, y0, x1, y1 = CARD_BOX
    names = {"%d,%d" % (b, t): {"box": [x - 20, y + 13, 40, 13], "align": "center"} for b, branch in enumerate(SEATS) for t, (x, y) in enumerate(branch)}
    camps = {}
    for key, (x, y) in CAMPS.items():
        left = key[-1] == "a"
        near = 17 if key[0] == "1" else 13
        camps[key] = {"box": [262, y - 10, x - near - 262, 19] if left else [x + near + 2, y - 10, 412 - x - near - 2, 19], "align": "right" if left else "left"}
    return {
        "skills": {
            "medallions": {"%d,%d" % (b, t): [x, y] for b, branch in enumerate(SEATS) for t, (x, y) in enumerate(branch)},
            "icon": [-8, -8], "digit": [9, -12], "names": names,
            "camps": {key: list(at) for key, at in CAMPS.items()}, "camp_names": camps, "start": list(START),
            "title": [19, 11, 70, 14], "ascension": [268, 11, 138, 8],
            "points": {"acorns": [24, 189], "step": [10, 0], "most": 5, "words": [19, 197, 50, 8]},
            "card": {"box": [x0, y0, x1 - x0 + 1, y1 - y0 + 1], "picture": [x0 + 28, y0 + 29], "name": [x0 + 56, y0 + 6, 86, 12],
                     "kind": [x0 + 56, y0 + 17, 86, 7], "words": [x0 + 56, y0 + 25, 86, 31], "numbers": [x0 + 56, y0 + 48, 86, 8],
                     "button": [x0 + 14, y0 + 60, 117, 16]},
            "camp_card": {"picture": [x0 + 28, y0 + 26], "words": [x0 + 56, y0 + 19, 86, 25], "signature": [x0 + 12, y0 + 45, 130, 13]},
            "pin": [270, 135], "keys": [0, 224, 427, 11],
        },
        "stats": stats_marks(),
    }


def check(book: dict) -> None:
    """What the pages count on: a change that breaks it says so here."""
    seats = [tuple(at) for at in book["skills"]["medallions"].values()]
    assert all(math.hypot(x - a, y - b) >= 25 for i, (x, y) in enumerate(seats) for a, b in seats[:i]), "two medallions touch"
    for role in KINDS:
        pencil, paint, owner = (Image.open(os.path.join(OUT, "tree", role, name + ".png")) for name in ("pencil", "painted", "owner"))
        assert pencil.size == paint.size == owner.size, role
        whose = owner.getchannel("R")
        assert {n for n, count in enumerate(whose.histogram()) if count} == set(range(0, 190, 10)), role + ": a skill with nothing to grow"
        inked, owned = over(paint.getchannel("A"), 0), over(whose, 0)
        assert not SUB(owned, inked).getbbox(), role + ": a skill's pixel left unpainted"
        crown = (0, 0, paint.width, 140 - book["places"]["tree/%s/painted.png" % role][1])
        assert not SUB(inked, owned).crop(crown).getbbox(), role + ": a leaf that is no skill's shows on an empty tree"
    for name, (wide, tall, count) in book["strips"].items():
        assert Image.open(os.path.join(OUT, name)).size == (wide * count, tall), name


def main() -> None:
    lay(spread(), "spread.png")
    lay(fold(), "fold.png")
    for role in KINDS:
        tree(role)
    medallions()
    climb()
    beside()
    stats_page()
    book = {"scale": SCALE, "page": [WIDE, TALL], "places": PLACES, "stamps": STAMPS, "strips": STRIPS}
    book.update(marks())
    with open(os.path.join(OUT, "book.json"), "w", encoding="utf-8") as out:
        json.dump(book, out, indent=1)
        out.write("\n")
    check(book)


if __name__ == "__main__":
    if len(sys.argv) > 1:
        OUT = sys.argv[1]
    main()
