#!/usr/bin/env python3
"""The courier's field book: every layer of the Codex, a bestiary kept by
someone who has to deliver letters past these animals. Drawn in code with
book_art.py's pen, its scenery with map_ink.py's. Our own art, CC0 like the
rest of the repo's code: the big beasts, the little sprites on the stamps and
the words are laid on by the game.

A layer is a PNG cropped to what is drawn on it, in codex/. codex.json says
where they go: "places" the top left corner of what has one place, "stamps" the
pixel of a layer that stands on the mark it is stamped on, "strips" the size
and number of the frames that lie side by side in one picture, "marks" the
page's middles [x, y], its boxes [x, y, wide, tall] and the size its words are
written in, on the canvas.

Run from godot/: python3 tools/codex_art.py [OUT] (needs Pillow).
"""
import itertools
import json
import math
import os
import random
import sys

from PIL import Image, ImageFilter

import map_ink
from book_art import (AND, FADED, INK, KRAFT, LAMP, NIGHT, OR, PENCIL, PENCIL_FIRM, PENCIL_PALE, SUB, blank, blob, box_of, cel, disc, dots,
                      grow, hatch, hx, limb, line_of, mix, noise, over, part, pen, poly, put, ramp, ring, sheet, shift, shrink, spline, sprite, stamp, stroke, wash)

OUT = "assets/ui/book"
MIN = ImageFilter.MinFilter(3)
SOFT, SHADE = ramp("7a5a34 a88656")
MANILA = ramp("fbf0cf f1dfae d8bd84 a8854e")

# The six families: their stamps' ink, pale, middle and dark.
FAMILIES = {
    "beasts": ramp("ccd8a0 a2b56e 5d7439"), "undead": ramp("bcd0dc 8dadc2 456782"), "greenskins": ramp("efb79c d98a6a 93432c"),
    "fireborn": ramp("f2d78f dcb055 95682a"), "constructs": ramp("c4ddd2 8fbcab 3f6f62"), "outlaws": ramp("e6bccb cc8fa6 87476a"),
}
# A seal's wax: red while it is poured, a third for each Slayer tier; gold, full.
WAX = {"wax": ramp("e2734f b03a1e 8a2816 641a10"), "gold": ramp("fbe9a8 e0ac48 a8782c 6e4a18")}

PLACES: dict = {}
STAMPS: dict = {}
STRIPS: dict = {}
AT = (200, 100)  # where what is stamped is drawn, clear of the sheet's edges


def lay(name: str, paint, at: tuple = None, frames: int = 1) -> None:
    """Paints a layer and writes it: in the place it is drawn, or to be
    stamped with `at` on its mark; its frames side by side."""
    drawn, whole = [], blank()
    for i in range(frames):
        img = sheet()
        paint(img, i) if frames > 1 else paint(img)
        drawn.append(img)
        whole = OR(whole, img.getchannel("A"))
    x0, y0, x1, y1 = whole.getbbox()
    out = Image.new("RGBA", ((x1 - x0) * frames, y1 - y0), (0, 0, 0, 0))
    for i, img in enumerate(drawn):
        out.paste(img.crop((x0, y0, x1, y1)), ((x1 - x0) * i, 0))
    name = "codex/%s.png" % name
    path = os.path.join(OUT, name)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    out.save(path, optimize=True)
    if at:
        STAMPS[name] = [at[0] - x0, at[1] - y0]
    else:
        PLACES[name] = [x0, y0]
    if frames > 1:
        STRIPS[name] = [x1 - x0, y1 - y0, frames]


def signed(m: Image.Image, rows: str, x: float, y: float) -> None:
    """A sign's pixels into a mask, its middle at x, y."""
    art = sprite(rows).getchannel("A")
    m.paste(255, (math.floor(x - art.width / 2 + 0.5), math.floor(y - art.height / 2 + 0.5)), art)


# The stamps, one a beast.
SIZE = (22, 20)


def teeth(x: int, y: int) -> Image.Image:
    (w, h), m = SIZE, box_of(x, y, x + SIZE[0] - 1, y + SIZE[1] - 1)
    px = m.load()
    for i in range(1, w - 1, 3):
        px[x + i, y] = px[x + i, y + h - 1] = 0
    for i in range(2, h - 1, 3):
        px[x, y + i] = px[x + w - 1, y + i] = 0
    return m


def met(img, family: str) -> None:
    """A beast met: its stamp, printed in its family's ink. Each hangs on the
    next by its teeth, a sheet as the post office sells them."""
    lit, mid, _ = FAMILIES[family]
    x, y = AT[0] - 11, AT[1] - 10
    m = teeth(x, y)
    put(img, shift(grow(m), 1, 1), SHADE)
    pen(img, m, SOFT)
    put(img, m, hx("fffaea"))
    ground = box_of(x + 2, y + 2, x + 19, y + 17)
    put(img, ground, lit)
    put(img, AND(ground, poly([(x + 2, y + 17), (x + 19, y + 2), (x + 19, y + 17)])), mix(lit, mid, 0.45))
    put(img, SUB(ground, ground.filter(MIN)), mid)


QUERY = """
.KKKK.
KK..KK
....KK
...KK.
..KK..
......
..KK..
..KK..
"""


def unmet(img) -> None:
    """A beast not met yet: the album's pencilled place, waiting."""
    x, y = AT[0] - 12, AT[1] - 11
    wash(img, box_of(x + 1, y + 1, x + 22, y + 20), hx("fbf0cf"), 0.5)
    # Two side by side share a line, dash on dash.
    dots(img, [(x + i, y + j) for j in (0, 21) for i in range(24) if i % 4 < 2] + [(x + i, y + j) for i in (0, 23) for j in range(22) if j % 4 < 2], PENCIL)


def query(img) -> None:
    m = blank()
    signed(m, QUERY, *AT)
    put(img, grow(m), hx("f3e4bc"))
    put(img, m, PENCIL_FIRM)


def loop_way(x0: int, y0: int, x1: int, y1: int) -> list:
    """The red pen round what is chosen, a turn and a bit: its pixels."""
    way = []
    for cx, cy, turn in ((x1 - 6, y0 + 6, -90), (x1 - 6, y1 - 6, 0), (x0 + 6, y1 - 6, 90), (x0 + 6, y0 + 6, 180)):
        way += [(cx + 6.3 * math.cos(math.radians(turn + a)), cy + 6.3 * math.sin(math.radians(turn + a))) for a in range(0, 91, 15)]
    way = [(x0 + 4, y0 + 1), (x0 + 12, y0)] + way + [(x0 + 9, y0 - 1), (x0 + 19, y0 - 1)]
    return [p for a, b in zip(way, way[1:]) for p in line_of([a, b])]


def chosen(img, i: int) -> None:
    """The chosen stamp's own light, and the pen going round it."""
    x0, y0, x1, y1 = AT[0] - 15, AT[1] - 14, AT[0] + 14, AT[1] + 13
    way = loop_way(x0, y0, x1, y1)
    if i == 3:
        light = SUB(box_of(x0 + 1, y0 + 1, x1 - 1, y1 - 1, 5), box_of(AT[0] - 12, AT[1] - 11, AT[0] + 11, AT[1] + 10))
        put(img, light, hx("fff6cf"))
    dots(img, way[:len(way) * (i + 1) // 4], LAMP)


# The seals, one a family: pencil until the wax has risen to the brim.
PAW = """
..KK.KK..
..KK.KK..
KK.....KK
KK.KKK.KK
..KKKKK..
.KKKKKKK.
.KKKKKKK.
..KK.KK..
"""
EARS = """
K.........K
KK.KKKKK.KK
.KKKKKKKKK.
..K..K..K..
..KKKKKKK..
...K.K.K...
....KKK....
"""
SKULL = """
..KKKKK..
.KKKKKKK.
.K..K..K.
.K..K..K.
.KKK.KKK.
..KKKKK..
..K.K.K..
"""
GEAR = """
...KKK...
.K.KKK.K.
..KKKKK..
KKK...KKK
KKK...KKK
KKK...KKK
..KKKKK..
.K.KKK.K.
...KKK...
"""
FLAME = """
....K....
...KK....
...KKK.K.
.K.KKKKK.
.KKKKKKK.
KKKK.KKKK
KKK..KKKK
.KK...KK.
..KK.KK..
"""
MASK = """
K.........K
KK.......KK
.KKKKKKKKK.
.K...K...K.
.KK..K..KK.
.KKKKKKKKK.
..KKK.KKK..
"""
SIGNS = {"beasts": PAW, "greenskins": EARS, "undead": SKULL, "constructs": GEAR, "fireborn": FLAME, "outlaws": MASK}


def wax(x: float, y: float, r: float) -> Image.Image:
    """A seal's wax, squeezed out unevenly."""
    m = disc(x, y, r)
    for turn, far, wide in ((200, 0.5, 0.62), (320, 0.52, 0.6), (75, 0.5, 0.62), (130, 0.55, 0.55), (15, 0.5, 0.6)):
        a = math.radians(turn)
        m = OR(m, disc(x + r * far * math.cos(a), y + r * far * math.sin(a), r * wide))
    return m


def big_sign(family: str, x: float, y: float) -> Image.Image:
    """The same signs, cut larger for the card's seal."""
    m, no = blank(), blank()
    if family == "beasts":
        m = blob([(x - 5, y + 5), (x - 3, y), (x, y - 1), (x + 3, y), (x + 5, y + 5), (x + 2, y + 6), (x, y + 5), (x - 2, y + 6)])
        for dx, dy, r in ((-6.5, -1, 1.9), (-2.7, -5, 2.1), (2.7, -5, 2.1), (6.5, -1, 1.9)):
            m = OR(m, disc(x + dx, y + dy, r, r * 1.25))
    elif family == "greenskins":
        m = OR(blob([(x - 5, y - 4), (x, y - 6), (x + 5, y - 4), (x + 4, y + 3), (x, y + 6), (x - 4, y + 3)]), poly([(x - 4, y - 3), (x - 10, y - 6), (x - 8, y), (x - 4, y + 2)]))
        m = OR(m, poly([(x + 4, y - 3), (x + 10, y - 6), (x + 8, y), (x + 4, y + 2)]))
        no = OR(OR(poly([(x - 4, y - 2), (x - 1, y), (x - 3, y + 1)]), poly([(x + 4, y - 2), (x + 1, y), (x + 3, y + 1)])), poly([(x - 2, y + 3), (x + 2, y + 3)]))
    elif family == "undead":
        m = OR(disc(x, y - 2, 6.4, 5.6), box_of(round(x - 3), round(y + 2), round(x + 3), round(y + 6)))
        no = OR(OR(disc(x - 2.8, y - 1, 1.7), disc(x + 2.8, y - 1, 1.7)), OR(poly([(x - 1, y + 5), (x - 1, y + 7)]), poly([(x + 1, y + 5), (x + 1, y + 7)])))
        no = OR(no, poly([(x, y + 1), (x, y + 2)]))
    elif family == "constructs":
        m = disc(x, y, 5.6)
        for i in range(8):
            a = i * math.pi / 4
            m = OR(m, disc(x + 6.2 * math.cos(a), y + 6.2 * math.sin(a), 1.5))
        no = disc(x, y, 2.4)
    elif family == "fireborn":
        m = blob([(x + 1, y - 8), (x + 2, y - 4), (x + 5, y - 3), (x + 6, y + 2), (x + 3, y + 7), (x - 3, y + 7), (x - 6, y + 2), (x - 5, y - 3), (x - 3, y - 1), (x - 2, y - 5)])
        no = blob([(x, y), (x + 2, y + 3), (x + 1, y + 6), (x - 1, y + 6), (x - 2, y + 3)])
    else:
        m = blob([(x - 8, y - 3), (x, y - 2), (x + 8, y - 3), (x + 7, y + 3), (x + 3, y + 4), (x, y + 1), (x - 3, y + 4), (x - 7, y + 3)])
        m = OR(m, OR(poly([(x - 8, y - 3), (x - 10, y - 7), (x - 7, y - 4)]), poly([(x + 8, y - 3), (x + 10, y - 7), (x + 7, y - 4)])))
        no = OR(disc(x - 3.6, y, 1.8, 1.3), disc(x + 3.6, y, 1.8, 1.3))
    return SUB(m, no)


LEVELS = 10  # how far a seal is poured: three steps a Slayer tier, then gold


def seal(img, level: int, family: str, big: bool) -> None:
    """Pencil at first; the wax rises in it, a third for each tier; gold, full."""
    (x, y), r = AT, 13.6 if big else 8.3
    if big:
        sign = big_sign(family, x, y)
    else:
        sign = blank()
        signed(sign, SIGNS[family], x, y)
    # It keeps inside the pencil's ring until the last tier squeezes it out.
    round_ = disc(x, y, r)
    whole = wax(x, y, r) if level == LEVELS - 1 else round_
    top = y + r + 2 - (2 * r + 3) * level / (LEVELS - 1)
    poured = AND(whole, poly([(x - 20, y + 20), (x + 20, y + 20)] + [(x + i, top + (0.6 if big else 0.3) * math.sin(i * 0.55)) for i in range(20, -21, -1)]))
    if level < LEVELS - 1:
        put(img, round_, hx("f8eece"))
        dots(img, ring(x, y, r + 0.7), PENCIL, 3, 1)
        put(img, sign, hx("d3bc8e"))
        if big:
            put(img, SUB(sign, shrink(sign)), PENCIL)
    if not level:
        return
    tones = WAX["gold" if level == LEVELS - 1 else "wax"]
    line = mix(tones[3], INK, 0.4)
    put(img, shift(grow(poured), 1, 1), SHADE)
    part(img, poured, tones, 3 if big else 2, line)
    if level < LEVELS - 1:
        # Its surface, still warm: no line above it, a shine along it.
        put(img, SUB(poured, shift(poured, 0, 1)), tones[0])
        put(img, AND(SUB(grow(poured), poured), shift(poured, 0, -1)), mix(tones[0], hx("fff0d8"), 0.45))
    face = AND(disc(x, y, r * 0.8), shift(poured, 0, 2))
    put(img, face, mix(tones[1], tones[2], 0.35))
    rim = [p for p in ring(x, y, r * 0.8) if face.getpixel(p)]
    dots(img, rim, tones[2])
    dots(img, [p for p in rim if p[0] + p[1] > x + y + r * 0.5], tones[0])
    put(img, AND(shift(sign, 0, 1), face), tones[3])
    put(img, AND(sign, face), mix(tones[0], (255, 250, 234), 0.45))


# The left page: one beast in its country.
GROUND = 129  # where every beast stands
STAND = 78  # and the middle of it, when a note hangs beside it
FRAME = (17, 38, 207, 134)


def country() -> Image.Image:
    """The picture's own edge: a wash let dry where the brush stopped."""
    x0, y0, x1, y1 = FRAME
    m, px = blank(), Image.blend(noise(15, 31), noise(4, 32), 0.35).load()
    out = m.load()
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            edge = min(x - x0, x1 - x, (y - y0) * 0.8, (y1 - y) * 1.6)
            if edge > (px[x, y] - 60) / 14:
                out[x, y] = 255
    return m


def dim(art: Image.Image, tone, k: float) -> Image.Image:
    """Far off: the drawing let into the air."""
    out = art.copy()
    px = out.load()
    for y in range(out.height):
        for x in range(out.width):
            r, g, b, a = px[x, y]
            if a:
                px[x, y] = mix((r, g, b), tone, k) + (a if a == 255 else 0,)
    return out


def planted(img, what: list, at: int, x: int, y: int, tone, k: float, inside: Image.Image, flip: bool = False) -> None:
    """One of the map's own drawings, its foot at x, y."""
    art = map_ink.drawn(what[at % len(what)]) if isinstance(what[at % len(what)], str) else what[at % len(what)]
    art = dim(art.transpose(Image.FLIP_LEFT_RIGHT) if flip else art, tone, k)
    over_ = sheet()
    over_.alpha_composite(art, (x - art.width // 2, y - art.height))
    img.alpha_composite(Image.composite(over_, sheet(), inside))


HABITATS = {
    # name: (sky, its light, the ground far to near, the grass' two inks)
    "forest": ("c3dcd2", "f8f0c0", ("bdd098", "a3bd78", "8bab60"), ("6f8c46", "3f5a2c")),
    "marsh": ("c9d3bd", "f1f0c8", ("a9bfae", "9cb08a", "7f9a72"), ("5f7f5c", "35503c")),
    "ash": ("e8c2a0", "fbe4ac", ("c4a68e", "a98d7a", "8f7566"), ("7d6353", "4a352c")),
    "coast": ("bcdce2", "fbf3cc", ("8dbccb", "ead9a8", "dfc88c"), ("b89a62", "86693c")),
    "mines": ("c2a680", "fdeab4", ("bfa47c", "ab8f6a", "957a59"), ("705840", "46331f")),
    "castle": ("d3c9da", "fbeed2", ("b9b0b0", "a69f96", "918a80"), ("6f6a62", "46423e")),
    "snow": ("bcd3e4", "fdfaf0", ("e6eef2", "dae6ee", "cbdae6"), ("9fb6ca", "5b7892")),
    "vault": ("b3a5c2", "f6e6c4", ("a397b0", "9084a0", "7d718e"), ("5f5672", "3a3348")),
    "summit": ("eab994", "fdeab0", ("cda38a", "b18a78", "95736a"), ("7c5a52", "4a322e")),
}
MIDDLE = {"summit": 108}  # the widest beast stands in the middle of its page


def fir(x: float, foot: float, tall: float, seed: int) -> Image.Image:
    m, rnd = box_of(round(x - 1), round(foot - 4), round(x + 1), round(foot)), random.Random(seed)
    rows = max(3, round(tall / 9))
    for i in range(rows):
        top, low = foot - tall + tall * 0.86 * i / rows, foot - tall * 0.12 - tall * 0.8 * (rows - 1 - i) / rows
        w = tall * 0.27 * (0.42 + 0.58 * (i + 1) / rows)
        m = OR(m, poly([(x, top), (x + w * 0.55, low - 3), (x + w + rnd.randrange(-1, 2), low), (x + w * 0.4, low - 1), (x, low + 1), (x - w * 0.4, low - 1), (x - w + rnd.randrange(-1, 2), low), (x - w * 0.55, low - 3)]))
    return m


def bare(x: float, foot: float, tall: float, lean: float) -> Image.Image:
    """A dead tree."""
    m = limb([(x, foot, 3.2), (x + lean * 0.4, foot - tall * 0.5, 2.2), (x + lean, foot - tall, 0.8)])
    for up, side, far in ((0.42, 1, 0.34), (0.6, -1, 0.3), (0.76, 1, 0.2)):
        bx, by = x + lean * up * 0.9, foot - tall * up
        m = OR(m, limb([(bx, by, 1.6), (bx + side * tall * far * 0.6, by - tall * 0.1, 1.1), (bx + side * tall * far, by - tall * 0.26, 0.6)]))
    return m


def shaded(img, m: Image.Image, inside: Image.Image, tones: list, k: float, turn: int = 3) -> None:
    """A far thing: its colour, and its side away from the light."""
    m = AND(m, inside)
    wash(img, m, tones[0], k)
    wash(img, AND(m, SUB(m, shift(m, -turn, -turn // 2))), tones[1], k)
    wash(img, SUB(m, shift(m, 1, 1)), tones[2], k * 0.8)


def scenery(img, name: str, m: Image.Image) -> None:
    """What stands between the sky and the ground."""
    rnd = random.Random(7)
    if name == "forest":
        for i, x in enumerate(range(12, 218, 13)):
            shaded(img, fir(x + rnd.randrange(-3, 4), 112, rnd.randrange(40, 62), i), m, ramp("abc9a6 98ba97 c3dab6"), 0.75)
        for i, (x, tall) in enumerate(((22, 58), (38, 44), (138, 40), (154, 54), (171, 46), (189, 62), (203, 50))):
            shaded(img, fir(x, 116, tall, 40 + i), m, ramp("7da878 648f68 a3c48e"), 0.85)
    elif name == "marsh":
        for x, tall, lean in ((28, 60, 6), (56, 40, -5), (142, 44, 7), (190, 64, -8), (168, 34, 4)):
            shaded(img, bare(x, 112, tall, lean), m, ramp("8f9f8a 74866f abb8a0"), 0.75)
        for y in range(64, 108, 9):
            wash(img, AND(m, AND(box_of(0, y, 420, y + 3), over(noise(19, y), 128))), hx("f3f3df"), 0.5)
    elif name == "ash":
        cone = poly([(118, 112), (150, 66), (155, 63), (160, 66), (164, 63), (168, 67), (206, 112)])
        shaded(img, cone, m, ramp("b08a78 966f62 c9a48e"), 0.8, 9)
        wash(img, AND(m, blob([(152, 65), (147, 54), (152, 44), (163, 42), (174, 34), (190, 36), (186, 48), (172, 54), (166, 65)])), hx("8d7468"), 0.55)
        wash(img, AND(m, poly([(154, 65), (160, 67), (166, 65), (163, 78), (159, 92), (157, 76)])), hx("e8703a"), 0.8)
        for x, tall, lean in ((24, 54, 5), (46, 38, -6), (196, 46, -5)):
            shaded(img, bare(x, 114, tall, lean), m, ramp("6f5648 58423a 8d7262"), 0.8)
        for _ in range(26):
            x, y = rnd.randrange(24, 202), rnd.randrange(46, 106)
            if m.getpixel((x, y)):
                dots(img, [(x, y)], rnd.choice(ramp("f08a3c d8562c f6c45c")))
    elif name == "coast":
        planted(img, map_ink.SHIPS, 0, 34, 99, hx("d6e6e4"), 0.25, m)
        for x, y in ((120, 56), (131, 52), (48, 60), (150, 62)):
            stroke(img, [(x - 4, y - 1), (x - 2, y - 3), (x, y), (x + 2, y - 3), (x + 4, y - 1)], hx("5e7f8c"))
        rock = SUB(blob([(166, 112), (168, 88), (176, 76), (190, 72), (202, 80), (208, 112)]), blob([(178, 114), (180, 98), (187, 92), (193, 99), (194, 114)]))
        shaded(img, rock, m, ramp("a99a86 8c7d6c c9bca4"), 0.9, 5)
    elif name == "mines":
        wash(img, AND(m, SUB(blank().point(lambda v: 255), blob([(30, 116), (34, 70), (60, 48), (104, 44), (146, 48), (172, 70), (178, 116)]))), hx("5b432e"), 0.72)
        for x in (28, 172):
            post = box_of(x, 50, x + 8, 113)
            shaded(img, post, m, ramp("9a6a3c 7a4f2a b98a54"), 0.95, 3)
        beam = poly([(18, 46), (190, 44), (190, 52), (18, 54)])
        shaded(img, beam, m, ramp("a87644 82552e c7965c"), 0.95, 3)
        wash(img, AND(m, disc(156, 70, 15)), hx("fbe3a0"), 0.5)
        wash(img, AND(m, disc(156, 70, 9)), hx("fff3c4"), 0.6)
        stroke(img, [(156, 52), (156, 64)], INK)
        part(img, box_of(153, 65, 159, 73, 1), ramp("fff3c4 f2c14e d9702e a8481c"), 1)
    elif name == "castle":
        wall = box_of(10, 66, 212, 113)
        for x in range(12, 214, 14):
            wall = OR(wall, box_of(x, 58, x + 7, 66))
        shaded(img, wall, m, ramp("bdb0bd a698a8 d8cdd8"), 0.85, 2)
        for j, y in enumerate(range(72, 113, 7)):
            dots(img, [(x, y) for x in range(18, 206) if m.getpixel((x, y))], hx("a394a6"), 9, 3)
            dots(img, [(x, y + i) for x in range(18 + (j % 2) * 7, 206, 14) for i in range(1, 6) if m.getpixel((x, y + i))], hx("a394a6"), 1, 1)
        for x in (32, 146):
            wash(img, AND(m, box_of(x, 78, x + 5, 92, 2)), hx("5d5068"), 0.8)
        flag = poly([(176, 70), (192, 70), (192, 100), (184, 94), (176, 100)])
        part(img, AND(m, flag), ramp("9a78b4 7c5a96 5e4276 432e58"), 2, hx("5a4660"))
        stamp(img, sprite("WWWWW\nWwWwW\nWWwWW\nWWWWW", None), 184.5, 82)
    elif name == "snow":
        for wide, tall, seed, x in ((78, 56, 11, 40), (66, 48, 5, 182), (50, 34, 14, 140)):
            planted(img, [map_ink.peak(wide, tall, seed)], 0, x, 110, hx("dbe8f2"), 0.52, m)
        for i, (x, tall) in enumerate(((22, 52), (40, 36), (150, 34), (186, 56), (203, 42), (168, 44))):
            f = fir(x, 116, tall, i)
            shaded(img, f, m, ramp("8fb0c0 7596ac dbe9f0"), 0.9)
            put(img, AND(AND(m, f), SUB(f, shift(f, 0, 2))), hx("fbfdff"))
        for _ in range(46):
            x, y = rnd.randrange(22, 204), rnd.randrange(42, 122)
            if m.getpixel((x, y)):
                dots(img, [(x, y)] + ([(x + 1, y), (x, y + 1), (x + 1, y + 1)] if x % 4 == 0 else []), hx("ffffff"))
    elif name == "vault":
        for x in (30, 66, 102, 138, 174, 210):
            arch = SUB(disc(x - 18, 62, 18, 16), OR(disc(x - 18, 63, 13, 12), box_of(x - 40, 63, x + 4, 90)))
            shaded(img, OR(arch, OR(box_of(x - 4, 58, x + 4, 112), OR(box_of(x - 6, 56, x + 6, 60), box_of(x - 6, 107, x + 6, 112)))), m, ramp("d3c6da ab9cb8 ece2ee"), 0.75, 4)
        for x in (48, 156, 192):
            wash(img, AND(m, disc(x, 92, 8)), hx("fbe3a0"), 0.6)
            part(img, AND(m, box_of(x - 1, 96, x + 1, 109)), ramp("fffaea f3e2b8 d8bd84 a8854e"), 1, hx("5a4c60"))
            put(img, AND(m, disc(x, 93, 1.4, 2.4)), hx("f2a03c"))
    elif name == "summit":
        for wide, tall, seed, x in ((80, 58, 5, 36), (76, 52, 14, 186), (56, 34, 9, 140), (50, 30, 3, 76)):
            planted(img, [map_ink.peak(wide, tall, seed)], 0, x, 112, hx("edc4a0"), 0.5, m)
        for x, y, w in ((40, 104, 30), (92, 107, 34), (150, 105, 32), (196, 103, 26)):
            cloud = OR(OR(disc(x, y, w * 0.4, 6), disc(x - w * 0.35, y + 3, w * 0.3, 5)), disc(x + w * 0.4, y + 3, w * 0.34, 5))
            wash(img, AND(m, cloud), hx("fdf0d4"), 0.72)
        for _ in range(30):
            x, y = rnd.randrange(24, 202), rnd.randrange(44, 104)
            if m.getpixel((x, y)):
                dots(img, [(x, y)], rnd.choice(ramp("e8703a c9b7ac f6c45c b9a69c")))


def habitat(img, name: str) -> None:
    """The country a beast roams, washed in behind it."""
    sky, light, hills, (blade, deep) = HABITATS[name]
    m, sky, mid = country(), hx(sky), MIDDLE.get(name, STAND)
    rnd = random.Random(sum(map(ord, name)))
    wash(img, m, sky, 0.85)
    wash(img, AND(m, over(Image.blend(noise(24, 41), noise(7, 42), 0.3), 138)), mix(sky, (255, 255, 250), 0.4), 0.6)
    scenery(img, name, m)
    # The light it was drawn by, in steps, so that the beast stands clear.
    for r, k in ((52, 0.3), (43, 0.36), (34, 0.42)):
        wash(img, AND(m, disc(mid, 88, r * (1.3 if name == "summit" else 1), r)), hx(light), k)
    for i, (top, tone) in enumerate(zip((104, 112, 121), hills)):
        line = [(x, top + 3 * math.sin(x / (17.0 + 6 * i) + i * 2)) for x in range(FRAME[0] - 2, FRAME[2] + 6, 6)]
        hill = AND(m, poly(line + [(FRAME[2] + 4, 140), (FRAME[0] - 2, 140)]))
        put(img, hill, hx(tone))
        wash(img, AND(hill, over(noise(9, 60 + i), 150)), mix(hx(tone), hx("fff6d8"), 0.35), 0.6)
        if i == 0 and name in ("coast", "marsh"):
            for y in (106, 109, 112):
                dots(img, [(x, y + (x // 5) % 2) for x in range(20, 204) if m.getpixel((x, y))], hx("eef6f0"), 4, 7)
    # Where it stands: grass, gravel or snow, under the pen.
    floor = AND(disc(mid, GROUND + 1, 60 if name != "summit" else 78, 5), over(noise(5, 17), 70))
    put(img, floor, hx(blade))
    hatch(img, floor, hx(deep), 3)
    for _ in range(56):
        gx, gy = mid + rnd.randrange(-66, 70), GROUND + 2 + rnd.randrange(-2, 4)
        if name in ("forest", "marsh"):
            stroke(img, [(gx, gy), (gx + rnd.choice((-1, 0, 1)), gy - rnd.randrange(2, 6))], rnd.choice((hx(blade), hx(deep), mix(hx(deep), INK, 0.5))))
        elif gy % 2:
            dots(img, [(gx, gy), (gx + 1, gy)], rnd.choice((hx(blade), hx(deep))))
    if name == "marsh":
        for x, tall in ((22, 26), (27, 34), (33, 22), (158, 24), (194, 36), (200, 28), (205, 32), (188, 22)):
            if m.getpixel((x, 126)):
                stroke(img, [(x, 130), (x, 130 - tall // 2), (x + (x % 3) - 1, 130 - tall)], hx("4a6a4a"))
                put(img, box_of(x + (x % 3) - 2, 130 - tall, x + (x % 3) - 1, 135 - tall), hx("7a4f2a"))
    near = {"forest": map_ink.FLOWERS, "ash": map_ink.BOULDERS, "coast": map_ink.BOULDERS}.get(name)
    if near:
        for x, y in ((25, 127), (146, 122), (200, 128), (164, 130)):
            planted(img, near, rnd.randrange(3), x, y, sky, 0.0, m)


def sketched(img) -> None:
    """The country of a beast nobody has seen: a pencil's first lines."""
    m = country()
    wash(img, AND(m, over(noise(14, 12), 96)), hx("fbf0cf"), 0.5)
    for i, top in enumerate((101, 111, 121)):
        line = [(x, top + 3 * math.sin(x / (17.0 + 6 * i) + i * 2)) for x in range(22, 204, 6)]
        stroke(img, line, PENCIL_PALE if i < 2 else PENCIL, 7, 3)
    for wide, tall, seed, x in ((46, 30, 11, 44), (40, 34, 5, 176), (30, 20, 14, 146)):
        art = map_ink.peak(wide, tall, seed)
        a = art.getchannel("A").load()
        rim = [(x - wide // 2 + i, 100 - tall + j) for j in range(tall) for i in range(wide) if a[i, j] == 255 and (j == 0 or i in (0, wide - 1) or not a[i, j - 1] or not a[i - 1, j] or not a[i + 1, j])]
        dots(img, [p for p in rim if m.getpixel(p)], PENCIL_PALE, 5, 1)


# Tracks: all the courier has seen of it.
PRINTS = {
    "beasts": "K.K.K\nK.K.K\n.....\n.KKK.\nKKKKK\n.KKK.", "greenskins": "K.K.K\nK.K.K\nKKKKK\n.KKK.\n..KK.\n..KK.", "undead": ".KK..\n.KK..\nKKK..\n.K...\n.....\n.KK..",
    "constructs": "KKKKK\nKKKKK\nKKKKK\nKKKKK\nKKKKK", "fireborn": "K..K..K\n.K.K.K.\n..KKK..\n...K...\n...K...", "outlaws": ".KKK.\n.KKK.\n.KKK.\n..K..\n.....\n.KKK.",
}


def tracks(img, family: str) -> None:
    way = spline([(196, 131), (176, 126), (158, 130), (140, 120), (126, 112), (142, 104), (164, 108), (184, 101), (202, 96)], 6)
    m = blank()
    gone, last = 0.0, way[0]
    side = 1
    for a, b in zip(way, way[1:]):
        gone += math.dist(a, b)
        if gone > (9 if family == "constructs" else 7):
            gone = 0
            t = math.atan2(b[1] - a[1], b[0] - a[0])
            print_ = sprite(PRINTS[family]).getchannel("A").rotate(-math.degrees(t) - 90, Image.NEAREST, expand=True)
            m.paste(255, (round(b[0] - 3.4 * side * math.sin(t) - print_.width / 2), round(b[1] + 3.4 * side * math.cos(t) - print_.height / 2)), print_)
            side = -side
    wash(img, m, hx("5e3b1d"), 0.9)


# What is stuck beside it.
# The part of the big drawing its trick speaks of: the drawing's size, the
# part's middle in it, how wide the pen goes round it, and where the line
# passes on the page when it can't go straight.
PARTS = {
    "slime": (109, 55, 76, 35, 6, (124, 57), (104, 78), (98, 106)),
    "goblin": (111, 78, 9, 71, 8, (128, 50), (104, 46), (40, 48), (16, 80)),
    "skeleton": (102, 87, 93, 81, 8),
    "wolf": (111, 79, 10, 38, 8, (128, 45), (104, 39), (56, 40), (28, 54), (20, 76)),
    "orc": (102, 88, 22, 40, 9, (128, 45), (104, 38), (56, 38), (30, 54), (30, 76)),
    "ghost": (74, 86, 66, 72, 7),
    "golem": (111, 87, 103, 80, 8),
    "troll": (110, 88, 66, 40, 7),
    "wyvern": (112, 88, 66, 85, 7),
    "boneknight": (89, 88, 17, 51, 7, (128, 45), (104, 39), (66, 38)),
    "shade": (111, 88, 97, 60, 8),
    "mimic": (112, 85, 5, 66, 8, (128, 45), (104, 39), (48, 38), (18, 54), (13, 94)),
    "imp": (110, 88, 68, 85, 7),
    "crab": (112, 88, 88, 54, 8),
    "pirate": (94, 88, 64, 72, 9),
    "pirate_gunner": (111, 88, 13, 38, 9, (128, 45), (104, 39), (66, 38)),
    "goblin_digger": (112, 80, 96, 72, 8),
    "goblin_spear": (112, 75, 8, 42, 8, (128, 46), (104, 40), (70, 40), (44, 56)),
    "turncoat": (95, 86, 40, 14, 8),
    "turncoat_bowman": (102, 88, 50, 19, 8),
    "cutthroat": (105, 83, 15, 54, 10, (128, 45), (104, 39), (56, 41), (32, 60), (26, 86)),
    "hollow_guard": (65, 88, 54, 79, 8),
    "frost_wolf": (112, 83, 8, 42, 8, (128, 45), (104, 39), (56, 40), (24, 54), (15, 76)),
    "yeti": (104, 88, 84, 78, 9),
    "wendigo": (71, 88, 46, 82, 7),
    "frost_mammoth": (112, 88, 98, 82, 8),
}


def seat(part: tuple) -> tuple:
    """Where a part of a beast lies on the page (a half rounded up, as the game does)."""
    wide, tall, x, y = part[:4]
    return math.floor(STAND - wide / 2 + 0.5) + x, GROUND + 2 - tall + y


def told(img, beast: str) -> None:
    """The red pen, from the note to the part."""
    (x, y), r, by = seat(PARTS[beast]), PARTS[beast][4], list(PARTS[beast][5:])
    last = by[-1] if by else (134, 52)
    a = math.atan2(last[1] - y, last[0] - x)
    end = (x + r * math.cos(a), y + r * math.sin(a))
    by = by or [(132, 52 + (3 if y > 60 else -1)), ((132 + end[0]) / 2 + (52 - y) * 0.1, (54 + end[1]) / 2 + (5 if y > 60 else -4))]
    way = line_of([(138, 52)] + by + [end])
    round_ = [(round(x + (r + 0.4 * math.sin(t * 2)) * math.cos(t + a)), round(y + (r - 0.6) * math.sin(t + a))) for t in [i * 0.06 for i in range(116)]]
    m = blank()
    dots(m, way + round_, 255)
    # It is read over any colour: a paler line under the red one.
    wash(img, SUB(grow(m), m), hx("fff6dc"), 0.62)
    put(img, m, LAMP)


def slip(img) -> None:
    """The note's paper, taller than any trick: the game shows as much as its
    lines need, then lays the torn foot."""
    m = box_of(138, 40, 206, 110)
    put(img, shift(m, 2, 2), SHADE)
    put(img, shift(m, 1, 1), hx("8d6a3f"))
    put(img, m, hx("fbf3da"))
    put(img, AND(m, over(noise(20, 7), 150)), hx("f8edcc"))
    put(img, SUB(m, shrink(m)), hx("c9ab74"))


def slip_foot(img) -> None:
    rnd = random.Random(11)
    m = blank()
    px = m.load()
    for x in range(138, 207):
        for y in range(100, 100 + rnd.choice((3, 3, 4, 4, 5))):
            px[x, y] = 255
    put(img, shift(m, 2, 2), SHADE)
    put(img, shift(m, 1, 1), hx("8d6a3f"))
    put(img, m, hx("fbf3da"))
    put(img, SUB(m, shift(m, 0, -1)), hx("c9ab74"))
    dots(img, [(138, y) for y in range(100, 103)] + [(206, y) for y in range(100, 103)], hx("c9ab74"))


def pin(img) -> None:
    x, y = AT
    put(img, disc(x + 1, y + 1, 2.8), hx("5e3b1d"))
    put(img, disc(x, y, 2.9), INK)
    put(img, disc(x, y, 2), hx("d0472a"))
    dots(img, [(x - 1, y - 1)], hx("ffd2b8"))


TAG = (30, 136, 187, 157)


def tag(img) -> None:
    """The name, on a parcel's tag tied to the beast's foot."""
    x0, y0, x1, y1 = TAG
    m = poly([(x0 + 7, y0), (x1 - 2, y0), (x1, y0 + 2), (x1, y1 - 2), (x1 - 2, y1), (x0 + 7, y1), (x0, y1 - 6), (x0, y0 + 6)])
    part(img, m, MANILA, 2, INK, True)
    wash(img, AND(shrink(m, 2), over(noise(18, 9), 150)), hx("fffaea"), 0.5)
    inner = shrink(m, 2)
    dots(img, line_of([(x0 + 14, y0 + 2), (x1 - 3, y0 + 2)]) + line_of([(x0 + 14, y1 - 3), (x1 - 3, y1 - 3)]), MANILA[2], 3, 2)
    y = (y0 + y1) // 2
    part(img, disc(x0 + 8, y, 4.2), KRAFT, 1, hx("7c5630"))
    put(img, disc(x0 + 8, y, 1.7), NIGHT)
    # The string: the same red thread that runs through the whole book.
    for pts in ([(x0 + 8, y), (x0 + 2, y - 3), (x0 - 5, y + 3), (x0 - 9, y - 6), (x0 - 1, y - 13), (x0 + 12, y - 17), (x0 + 22, y - 18)], [(x0 + 8, y), (x0 - 1, y + 3), (x0 - 8, y + 9), (x0 - 12, y + 6)], [(x0 + 8, y), (x0, y + 5), (x0 - 4, y + 12)]):
        stroke(img, [(a + 1, b + 1) for a, b in pts], hx("c4a26c"))
        stroke(img, pts, LAMP)


def ruled(img) -> None:
    """Under the four numbers and between them: the pencil's own columns."""
    dots(img, [(x, 187) for x in range(19, 206)], PENCIL_PALE, 3, 2)
    for x in (64, 110, 157):
        dots(img, [(x, y) for y in range(168, 184)], PENCIL_PALE, 2, 2)


HEART = """
.KKK.KKK.
KpRRKRRRK
KRRRRRRqK
KRRRRRRqK
.KRRRRqK.
..KRRqK..
...KqK...
....K....
"""
FANG = """
......KKK
.....KMMK
....KMMmK
...KMMmK.
K.KMMmK..
KKMMmK...
.KyKK....
KtKyKK...
KKK..K...
"""
GUARD = """
KKKKKKKKK
KMMMKmmmK
KMcMKBmmK
KMcMKBmmK
KMMMKmmmK
KMMMKmmDK
.KMMKmDK.
..KMKDK..
...KKK...
"""
STAR = """
....K....
...KYK...
...KYK...
KKKKYKKKK
KYYYyyyzK
.KYYyyzK.
.KYyyyzK.
KYyzKzyzK
KKKK.KKKK
"""


def number_sign(img, i: int) -> None:
    """Health, attack, defence, and what a win teaches."""
    stamp(img, sprite((HEART, FANG, GUARD, STAR)[i]), *AT)


def tally(img, i: int) -> None:
    """One to five felled, as a field book counts them: the fifth crosses."""
    x, y = AT
    for n in range(min(i + 1, 4)):
        stroke(img, [(x + n * 3 + n % 2, y), (x + n * 3, y + 5), (x + n * 3 - n % 2, y + 10)], INK)
    if i == 4:
        stroke(img, [(x - 3, y + 8), (x + 4, y + 5), (x + 12, y + 1)], LAMP)
        stroke(img, [(x - 3, y + 9), (x + 4, y + 6), (x + 12, y + 2)], LAMP)


RUNS = ("""
...RR.....
..RRRR....
.RRRRRR...
...SS..WW.
..RRRRKWW.
.RTRRR....
..TRRR....
...RRR....
..KK.KK...
.KK...K...
""", """
...RR.....
..RRRR....
.RRRRRR...
...SS.WW..
..RRRRWW..
.RTRRR....
..TRRR....
...RRR....
...KKK....
...K.KK...
""", """
...RR.....
..RRRR....
.RRRRRR...
...SS..WW.
..RRRRKWW.
.RTRRR....
..TRRR....
...RRR....
.KKK..K...
.....KK...
""", """
...RR.....
..RRRR....
.RRRRRR...
...SS.WW..
..RRRRWW..
.RTRRR....
..TRRR....
...RRR....
...KKK....
..KK.K....
""")


def runner(img, i: int) -> None:
    """The courier, for scale: always leaving, the letter held out."""
    x, y = AT
    for n, (dx, r) in enumerate(((-9, 1.6), (-13, 1.2), (-16, 0.8))):
        at = (i + n) % 4
        put(img, disc(x + dx - at * 0.7, y + 4 - (at % 2), max(0.6, r)), hx("e6d3a0"))
    stamp(img, sprite(RUNS[i], hx("561911")), x, y - (i % 2))


# Whose post office: the place's mark, struck on the page.
PLACED = {
    "forest": "....K....\n...KKK...\n..KKKKK..\n...KKK...\n..KKKKK..\n.KKKKKKK.\n..KKKKK..\n.KKKKKKK.\nKKKKKKKKK\n....K....",
    "marsh": ".K..K..K.\nKK..K.KK.\nKK.KK.KK.\nKK.KK..K.\n.K.KK..K.\n.K..K..K.\n.K..K.K..\n..K.K.K..\nKKKKKKKKK\n.KK.KK.KK",
    "ash": "....K....\n...KK....\n..KKK.K..\n..KKKKK..\n.KKK.KK..\n.KK..KKK.\n.KK...KK.\n..KK.KK..\n.........\nKKKKKKKKK",
    "coast": "....KKKK....K\n..KKKKKKK..KK\n.KK.KKKKKKKKK\nKKKKKKKKKKKKK\n.KKKKKKKKK.KK\n..KKKKKKK..KK\n....KKKK....K",
    "mines": "..KKKKK..\nKKK.K.KKK\nKK..K..KK\nK...K...K\n....K....\n....K....\n....K....\n....K....",
    "castle": "K.K.K.K.K\nKKKKKKKKK\n.KKKKKKK.\n.KK.K.KK.\n.KKKKKKK.\n.KKKKKKK.\n.KKK.KKK.\n.KK...KK.\n.KK...KK.",
    "snow": "....K....\n.K..K..K.\n..K.K.K..\n...KKK...\nKKKKKKKKK\n...KKK...\n..K.K.K..\n.K..K..K.\n....K....",
    "vault": "K...K...K\nK...K...K\nKK.KKK.KK\nKKKKKKKKK\nKKKKKKKKK\nK.K.K.K.K\nKKKKKKKKK",
    "summit": "....K....\n...KKK...\n...K.KK..\n..K...K..\n..KKK.KK.\n.KKKKKKKK\n.KKKKKKK.\nKKKKKKKKK",
    "unknown": QUERY.strip(),
}
MARKED = {"forest": "3f6236", "marsh": "4a6a5a", "ash": "b03a1e", "coast": "3f5f7c", "mines": "3a2414", "castle": "6e4a7c", "snow": "456782", "vault": "5a4a78", "summit": "b03a1e", "unknown": "7d5f3e"}


def postmark(img, name: str) -> None:
    (x, y), m = AT, blank()
    for r in (12.6, 13.4, 10.2):
        dots(m, ring(x, y, r), 255)
    signed(m, PLACED[name], x, y)
    wash(img, AND(m, over(noise(2.2, 9), 52)), hx(MARKED[name]), 0.9)  # the desktop blends in linear light, paler than here


BONES = """
.KKKKK.
KKKKKKK
K..K..K
K..K..K
KKK.KKK
.KKKKK.
.K.K.K.
"""


def wanted(img, down: bool) -> None:
    """One of its kind has a name of its own: the bounty's slip."""
    x, y = AT
    m = box_of(x, y, x + 66, y + 16)
    put(img, shift(m, 1, 1), SHADE)
    put(img, m, hx("f1dfae") if not down else hx("ead6a6"))
    put(img, SUB(m, shrink(m)), hx("a8854e"))
    k = blank()
    signed(k, BONES, x + 8, y + 8)
    put(img, k, LAMP if not down else FADED)
    if down:
        for d in (0, 1):
            stroke(img, [(x + 3 + d, y + 3), (x + 13 + d, y + 13)], LAMP)
            stroke(img, [(x + 13 + d, y + 3), (x + 3 + d, y + 13)], LAMP)


def nameless(img) -> None:
    """The tag of a beast without a name yet."""
    for x, wide in ((62, 22), (92, 30), (130, 18)):
        stroke(img, [(x, 149), (x + wide, 149)], PENCIL, 5, 2)


def mug(img) -> None:
    """Nothing to write here yet, so somebody stood a mug on it."""
    x, y = 150, 184
    for dx, dy, r, k in ((0, 0, 19, 0.5), (1, -1, 18, 0.42), (0, 0, 20, 0.24)):
        m = SUB(disc(x + dx, y + dy, r, r * 0.98), disc(x + dx, y + dy, r - 1.7, (r - 1.7) * 0.98))
        wash(img, AND(m, over(noise(7, 21 + dx), 66)), hx("8a5a2a"), k)
    wash(img, AND(disc(x, y, 17), over(noise(9, 28), 160)), hx("a8763c"), 0.16)
    for dx, dy, r in ((27, -9, 1.6), (30, -3, 1), (-25, 15, 1.4), (-29, 11, 0.8)):
        wash(img, disc(x + dx, y + dy, r), hx("8a5a2a"), 0.5)


def great_query(img) -> None:
    """Where the drawing should be."""
    x, y = AT
    m = OR(limb([(x - 10, y - 14, 2.6), (x - 7, y - 21, 3), (x + 2, y - 23, 3.2), (x + 9, y - 17, 3.2), (x + 6, y - 8, 3), (x, y - 2, 3), (x, y + 6, 2.6)]), disc(x, y + 15, 3.4))
    put(img, shift(m, 1, 1), hx("f8edcc"))
    put(img, m, hx("f8edcc"))
    dots(img, [p for p in ((i, j) for j in range(y - 30, y + 22) for i in range(x - 16, x + 16)) if m.getpixel(p) and (p[0] + p[1]) % 3], PENCIL_FIRM)
    pen(img, m, INK)


CARD = (302, 145, 407, 205)


def card(img) -> None:
    """What the chosen beast's family has taught."""
    m = box_of(*CARD)
    x0, y0, x1, y1 = CARD
    put(img, shift(m, 2, 2), SHADE)
    put(img, m, hx("fbf3da"))
    put(img, AND(m, over(noise(20, 7), 150)), hx("f8edcc"))
    put(img, SUB(m, m.filter(MIN)), hx("9a7a4a"))
    inner = box_of(x0 + 3, y0 + 3, x1 - 3, y1 - 3)
    put(img, SUB(inner, inner.filter(MIN)), hx("d8c08c"))
    for cx, cy, sx, sy in ((x1, y0, -1, 1), (x0, y1, 1, -1)):
        corner = poly([(cx - sx * 2, cy - sy * 2), (cx + sx * 10, cy - sy * 2), (cx - sx * 2, cy + sy * 10)])
        put(img, shift(corner, 1, 1), SHADE)
        pen(img, corner, hx("5e3b1d"))
        cel(img, corner, KRAFT, 2)


# Which country is painted behind a beast: by the first region it roams, or by
# the lair of the five who roam none.
COUNTRIES = {
    "forest": "forest", "deepwood": "forest", "marsh": "marsh", "mire": "marsh", "ash": "ash", "coast": "coast", "seacave": "coast", "mines": "mines", "shafts": "mines",
    "castle": "castle", "cellars": "castle", "frost": "snow", "icecave": "snow", "vault": "vault", "road": "summit",
}
LAIRS = {"dragon": "summit", "king_slime": "coast", "pirate_captain": "coast", "iron_demon": "mines", "frost_drake": "snow"}
# Where everything goes.
STEP = (23, 21)
# Each family's sheet of two rows: its left edge, its head's top, how many
# stamps a row, and how wide it may grow (then the stamps overlap).
SHEETS = {
    "beasts": (222, 13, 4, 113), "undead": (339, 13, 3, 75), "greenskins": (222, 77, 3, 74), "constructs": (300, 77, 2, 55),
    "fireborn": (357, 77, 2, 57), "outlaws": (222, 141, 3, 76),
}


def words(x: float, y: float, wide: int, size, at: str = "left", rows: int = 1, step: float = 0) -> dict:
    """A box of words: its left, middle or right end at x, its (first) line's
    middle at y."""
    return {"at": [x, y], "wide": wide, "size": size, "align": at, "rows": rows, "step": step}


def marks() -> dict:
    families = {}
    for family, (x, top, columns, room) in SHEETS.items():
        families[family] = {"at": [x + 11, top + 27], "columns": columns, "rows": 2, "room": room, "seal": [x + 8, top + 6], "name": words(x + 21, top + 3, max(33, columns * 23 - 20), [18, 17, 16]), "count": words(x + 21, top + 10, 33, 17)}
    return {
        "title": words(19, 19, 60, 30), "seen": words(55, 19.6, 40, 20),
        "roams": words(172, 25, 95, [18, 17], "right", 3, 6.6), "postmark": [191, 25],
        "beast": {"foot": [STAND, GROUND + 2], "alone": [108, GROUND + 2], "most": [112, 88]},
        "note": {"slip": [138, 40, 69, 71], "words": words(143, 48.6, 60, [19, 18], "left", 5, 7), "pin": [172, 41]},
        "told": {beast: {"drawing": part[:2], "part": part[2:4], "ring": part[4]} for beast, part in PARTS.items()},
        "countries": COUNTRIES, "lairs": LAIRS,
        "wanted": {"at": [140, 92], "step": 19, "words": words(156, 0, 48, [17, 16], "left", 2, 6)},
        "runner": {"at": [186, 123], "alone": [196, 126]},
        "name": words(114, 146.6, 138, [32, 28, 24], "center"), "kind": words(108, 163.4, 180, 18, "center"),
        "numbers": {"signs": [[23, 176], [70, 176], [117, 176], [164, 176]], "columns": [30, 77, 124, 171], "wide": 33, "label": 172, "value": 180.6, "sizes": [[17], 24]},
        "felled": {"words": words(19, 197, 62, [20]), "tally": [82, 192], "step": 15, "end": 205},
        "stamps": {"step": list(STEP), "size": list(SIZE), "foot": 7, "pane": [18, 17]}, "families": families,
        "card": {"box": list(CARD), "seal": [322, 171], "words": words(341, 175, 62, [19, 17], "left", 7, 6.5)},
        "large": {
            "title": words(19, 19, 60, 34), "seen": words(19, 30, 40, 24), "roams": words(172, 25, 112, [23, 21], "right", 3, 8), "note": words(143, 49.5, 60, [24, 22], "left", 5, 8.4), "wanted": words(156, 0, 48, [20, 18, 16], "left", 2, 6),
            "name": words(114, 146.6, 138, [40, 36, 32, 28], "center"), "kind": words(108, 164, 180, 23, "center"), "numbers": {"label": 172, "value": 181.4, "sizes": [[21, 19, 17], 28]}, "felled": words(19, 197, 70, [26, 24]),
            "family": [23, 21, 19], "count": 21, "card": words(308, 175, 94, [24, 22], "left", 7, 7.6),
        },
    }


def draw() -> None:
    for name in HABITATS:
        lay("habitat_" + name, lambda img: habitat(img, name))
        lay("postmark_" + name, lambda img: postmark(img, name), AT)
    lay("habitat_unknown", sketched)
    lay("postmark_unknown", lambda img: postmark(img, "unknown"), AT)
    for family in FAMILIES:
        lay("stamp_" + family, lambda img: met(img, family), AT)
        lay("tracks_" + family, lambda img: tracks(img, family))
        lay("seal_" + family, lambda img, i: seal(img, i, family, False), AT, LEVELS)
        lay("crest_" + family, lambda img, i: seal(img, i, family, True), AT, LEVELS)
    lay("stamp_unmet", unmet, AT)
    lay("query", query, AT)
    lay("great_query", great_query, AT)
    lay("chosen", chosen, AT, 4)
    lay("slip", slip)
    lay("slip_foot", slip_foot, (138, 100))
    lay("pin", pin, AT)
    lay("tag", tag)
    for beast in PARTS:
        lay("told_" + beast, lambda img: told(img, beast))
    lay("nameless", nameless)
    lay("mug", mug)
    lay("ruled", ruled)
    lay("tally", tally, AT, 5)
    lay("number_signs", number_sign, AT, 4)
    lay("runner", runner, AT, 4)
    lay("wanted", lambda img: wanted(img, False), AT)
    lay("wanted_down", lambda img: wanted(img, True), AT)
    lay("card", card)


def check() -> None:
    """No sheet may grow into another, the card or the page's edge."""
    sheets = [(x, top - 4, x + room, top + 27 + STEP[1] + 11) for x, top, _, room in SHEETS.values()]
    for a, b in itertools.combinations(sheets + [CARD], 2):
        assert a[2] <= b[0] or b[2] <= a[0] or a[3] <= b[1] or b[3] <= a[1], (a, b)
    assert max(s[2] for s in sheets) <= 414 and max(s[3] for s in sheets) <= 211


def main() -> None:
    check()
    draw()
    for name, (wide, tall, count) in STRIPS.items():
        assert Image.open(os.path.join(OUT, name)).size == (wide * count, tall), name
    book = {"scale": 3, "page": [427, 240], "places": PLACES, "stamps": STAMPS, "strips": STRIPS, "marks": marks()}
    with open(os.path.join(OUT, "codex.json"), "w", encoding="utf-8") as out:
        json.dump(book, out, indent=1)
        out.write("\n")


if __name__ == "__main__":
    if len(sys.argv) > 1:
        OUT = sys.argv[1]
    main()
