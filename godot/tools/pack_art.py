#!/usr/bin/env python3
"""The courier's field book: every layer of the Pack (an album of stamps), of
an armour stand (the same album, open at the armoury's), of the jewel case
(hand/jewel_page.py's casket laid on it) and of the Shop (a stall set up
across the book), drawn in code with book_art.py's pen. Our own
art, CC0 like the rest of the repo's code: things' icons, faces, the hero and
what hangs on the stand are laid on by the game.

A layer is a PNG cropped to what is drawn on it, in pack/, stand/, jewels/, shop/
or, what all of them lay, shared/. Each page's json says where they go: "places" the top
left corner of what has one place, "stamps" the pixel of a layer that stands on
the mark it is stamped on, "strips" the size and number of the frames that lie
side by side in one picture, "slices" the edges (left, top, right, bottom) of a
picture that stretches between them, "marks" the page's middles [x, y], its
boxes [x, y, wide, tall] and the size its words are written in, on the canvas.
A word stands in the middle of its box's height.

Run from godot/: python3 tools/pack_art.py [OUT] (needs Pillow, and numpy for the case).
"""
import json
import math
import os
import random
import sys

from PIL import Image, ImageFilter

sys.path.insert(1, os.path.join(os.path.dirname(os.path.abspath(__file__)), "hand"))
from book_art import (AND, BRASS, FADED, INK, KRAFT, LAMP, NIGHT, OR, PENCIL, PENCIL_PALE, SUB, blank, blob, box_of, cel, disc, dots,
                      grow, hatch, hx, limb, line_of, mix, noise, over, part, peak, pen, poly, put, rag, ramp, ring, sheet, shift, sprite, stamp, stroke, wash)

OUT = "assets/ui/book"
MIN = ImageFilter.MinFilter(3)
GAIN, SOFT, SHADE = ramp("2f6b22 7a5a34 a88656")
SILK = ramp("e08460 b6432b 8c2f1f 561911")
CLOAK = ramp("dd7150 b6432b 832a1e 561911")
LEATHER = ramp("c9925a 966238 6a4024 452714")
PAGE = ramp("fffaea f3e2b8 d8bd84 a8854e")
WOOD = ramp("d9a86a b07c46 8a5c32 5e3b1d")
FUR = ramp("f4c27a dd9446 b46a2a 7c4418")
# A kind's own ink, pale, middle and dark: its tab, its stamp, its picture.
KINDS = {
    "all": ramp("f3e2b8 d8bd84 8d6a3f"), "weapons": ramp("efb79c d98a6a 93432c"), "apparel": ramp("bcd0dc 8dadc2 456782"),
    "potions": ramp("e6bccb cc8fa6 87476a"), "food": ramp("f2d78f dcb055 95682a"), "misc": ramp("ccd8a0 a2b56e 5d7439"),
    "quest": ramp("cdc6e6 9d92c9 564b86"), "craft": ramp("e4c8a2 c49c6e 7c5630"),
}
EDGES = {"common": "fffaea", "fine": "bcd6ee", "epic": "dcc2ec", "unique": "f0c074"}  # a stamp's paper, by its rank
AWNINGS = {"red": CLOAK, "blue": ramp("8dadc2 4f738e 34516a 1f3345"), "green": ramp("a9bf7c 5f8440 3f6236 26401f"), "ochre": ramp("f2d78f cf963a 95682a 5e3b1d")}

# What is delivered, for the page being drawn.
PLACES: dict = {}
STAMPS: dict = {}
STRIPS: dict = {}
SLICES: dict = {}
AT = (200, 100)  # where what is stamped is drawn, clear of the sheet's edges


def lay(name: str, paint, at: tuple = None, frames: int = 1, edges: list = None) -> None:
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
    name += ".png"
    path = os.path.join(OUT, name)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    out.save(path, optimize=True)
    if at:
        STAMPS[name] = [at[0] - x0, at[1] - y0]
    else:
        PLACES[name] = [x0, y0]
    if frames > 1:
        STRIPS[name] = [x1 - x0, y1 - y0, frames]
    if edges:
        SLICES[name] = edges


def drawing(rows: str, line=None):
    """A thing drawn by hand, its middle on the mark."""
    return lambda img: stamp(img, sprite(rows, line), *AT)


# Stamps, tabs and marks: what both pages lay.
SATCHEL = """
....KKKKKK....
...KtKKKKtK...
..KtK....KtK..
..KKKKKKKKKK..
.KTTTTTTTTTtK.
KTTTTTTTTTTttK
KTtTTTTTTTTttK
KTTtttTTttttuK
KTTTTTYYttttuK
KTTTTTyztttuuK
KTTTTttttttuuK
KTTTtttttttuuK
.KtttttttuuuK.
..KKKKKKKKKK..
"""
COIN = """
..KKKK..
.KYYYyK.
KYWyyyzK
KYyzzyzK
KYyzzyzK
KYyyyyzK
.KyzzzK.
..KKKK..
"""
MINI_COIN = """
.KKK.
KWYyK
KYyzK
KyzzK
.KKK.
"""
KETTLE = """
..KKK..
..K.K..
.KKKKK.
KmmDDDK
KmDDDDK
KDDDDDK
.KKKKK.
"""
CRATE = """
...KK....KK...
..KWWK..KMMK..
..KWwKKKKMmK..
KKKKKKKKKKKKKK
KTTTTTTTTTTTtK
KuuuuuuuuuuuuK
KTTtTTTTTTTTtK
KTTTTTTTtTTTtK
KuuuuuuuuuuuuK
KTTTTTtTTTTttK
KTTTTTTTTTtttK
KKKKKKKKKKKKKK
"""
# Two goods every shelf has, which the world's tiles draw too small to read.
TICK = """
......K
.....KK
K...KK.
KK.KK..
.KKK...
..K....
"""
BETTER = """
...K...
..KKK..
.KKKKK.
KKKKKKK
..KKK..
..KKK..
..KKK..
"""
SAME = """
KKKKKKK
KKKKKKK
.......
KKKKKKK
KKKKKKK
"""


def tab(img, kind: str) -> None:
    """An index tab glued to the top of the page. "on" is the red ribbon on
    the chosen one, "none" the pencilled one that has nothing behind it."""
    (x, _), w = AT, 27
    top, foot = (1, 31) if kind == "on" else (3, 27)
    cut = [(x + (w - 1) / 2, foot - 5)] if kind == "on" else []
    m = poly([(x, foot), (x, top + 2), (x + 2, top), (x + w - 3, top), (x + w - 1, top + 2), (x + w - 1, foot)] + cut)
    if kind == "none":
        put(img, m, hx("f1e0b5"))
        edge = SUB(m, m.filter(MIN)).load()
        dots(img, [(px, py) for py in range(top, foot + 1) for px in range(x, x + w) if edge[px, py] and (px + py) % 4 < 2], PENCIL)
        return
    put(img, shift(grow(m), 1, 1), hx("9a7a4a"))
    if kind == "on":
        part(img, m, SILK, 2)
        for px in (x + 1, x + w - 2):
            stroke(img, [(px, top + 3), (px, foot - 3)], SILK[0], 2, 1)
    else:
        lit, mid, _ = KINDS[kind]
        part(img, m, [mix(lit, (255, 252, 240), 0.55), mix(lit, (255, 248, 225), 0.25), lit, mid], 2, SOFT)
        put(img, AND(m, box_of(x, top, x + w, top + 1)), mid)


def teeth(x: int, y: int, w: int, h: int, step: int = 0, r: float = 0) -> Image.Image:
    """A stamp's paper, torn along its holes: `step` apart, `r` wide, or a
    pixel each on a small one."""
    m = box_of(x, y, x + w - 1, y + h - 1)
    if not step:
        px = m.load()
        for i in range(x + 1, x + w - 1, 3):
            px[i, y] = px[i, y + h - 1] = 0
        for i in range(y + 1, y + h - 1, 3):
            px[x, i] = px[x + w - 1, i] = 0
        return m
    across = [x + (w - 1) * (i + 0.5) / round(w / step) for i in range(round(w / step))]
    down = [y + (h - 1) * (i + 0.5) / round(h / step) for i in range(round(h / step))]
    for cx, cy in [(c, e) for c in across for e in (y - 0.6, y + h - 0.4)] + [(e, c) for c in down for e in (x - 0.6, x + w - 0.4)]:
        m = SUB(m, disc(cx, cy, r))
    return m


def frame(img, m: Image.Image, color) -> None:
    """The line just inside a shape."""
    put(img, SUB(m, m.filter(MIN)), color)


def great_paper(img, rarity: str) -> None:
    """The chosen thing's own stamp, 40 by 46: its paper."""
    x, y = AT[0] - 20, AT[1] - 23
    m = teeth(x, y, 40, 46, 5, 1.5)
    put(img, shift(grow(m), 2, 2), hx("cdb27c"))
    pen(img, m, SOFT)
    put(img, m, hx(EDGES[rarity]))


def great_picture(img, kind: str) -> None:
    """What is printed on it: rays, the thing's own light, its worth's band."""
    lit, mid, dark = KINDS[kind]
    x, y, w, h = AT[0] - 20, AT[1] - 23, 40, 46
    ground = box_of(x + 3, y + 3, x + w - 4, y + h - 4)
    put(img, ground, mix(mid, lit, 0.4))
    cx, cy = x + w / 2 - 0.5, y + 19
    for i in range(0, 24, 2):
        a, b = math.radians(i * 15 - 7.5), math.radians(i * 15 + 7.5)
        put(img, AND(ground, poly([(cx, cy), (cx + 50 * math.cos(a), cy + 50 * math.sin(a)), (cx + 50 * math.cos(b), cy + 50 * math.sin(b))])), lit)
    light = disc(cx, cy, 12.4)
    put(img, disc(cx, cy, 13.4), dark)
    put(img, light, hx("fff6df"))
    put(img, SUB(light, shift(light, -3, -3)), hx("f3e2b8"))
    put(img, box_of(x + 3, y + h - 12, x + w - 4, y + h - 4), dark)
    frame(img, ground, dark)
    put(img, box_of(x + 4, y + h - 12, x + w - 5, y + h - 12), lit)


def postmark(img, r: int, k: float, long: int) -> None:
    """The post's mark, struck on what is worn: a ring, a tick, the waves."""
    (x, y), m = AT, blank()
    dots(m, ring(x, y, r) + (ring(x, y, r - 2) if r > 8 else []), 255)
    tick = sprite(TICK).getchannel("A")
    m.paste(255, (x - 4, y - 4), tick)
    for i in range(3):
        for j in range(long):
            yy = y - 4 + i * 4 + (0, 0, 1, 1)[j % 4]
            xx = round(x + (r * r - (yy - y) ** 2) ** 0.5 + 2 + j) if abs(yy - y) < r else x + 4 + j
            if xx <= x + r + long:
                m.putpixel((xx, yy), 255)
    wash(img, AND(m, over(noise(2.2, 9), 34)), INK, k)


def trend(img, which: str) -> None:
    """Against what is worn: better, worse, both, or as good."""
    x, y = AT[0] - 4, AT[1] - 4
    for name, rows, color, dx, dy in (("better", BETTER, GAIN, 0, 0), ("worse", "\n".join(reversed(BETTER.strip().split("\n"))), LAMP, 0, 0), ("same", SAME, FADED, 0, 1),
                                      ("mixed", BETTER, GAIN, -4, -2), ("mixed", "\n".join(reversed(BETTER.strip().split("\n"))), LAMP, 4, 2)):
        if name == which:
            img.paste(color + (255,), (x + dx, y + dy), sprite(rows).getchannel("A"))


def loop_way(x0: int, y0: int, x1: int, y1: int) -> list:
    """The red pen once round what is chosen: its pixels. Its end meets its
    start, or the two lie side by side as a stub over the row's name."""
    way, start = [], (x0 + min(46, (x1 - x0) * 0.6), y0)
    for cx, cy, turn in ((x1 - 5, y0 + 5, -90), (x1 - 5, y1 - 5, 0), (x0 + 5, y1 - 5, 90), (x0 + 5, y0 + 5, 180)):
        way += [(cx + 5.2 * math.cos(math.radians(turn + a)), cy + 5.2 * math.sin(math.radians(turn + a))) for a in range(0, 91, 15)]
    way = [start] + way + [start]
    return [p for a, b in zip(way, way[1:]) for p in line_of([a, b])]


def loop(name: str, box: tuple, at: tuple) -> None:
    """Drawn in four frames, whole on the last."""
    way = loop_way(*box)
    lay(name, lambda img, i: dots(img, way[:len(way) * (i + 1) // 4], LAMP), at, 4)


def pin(img) -> None:
    x, y = AT
    put(img, disc(x + 1, y + 1, 2.8), hx("5e3b1d"))
    put(img, disc(x, y, 2.9), INK)
    put(img, disc(x, y, 2), hx("d0472a"))
    dots(img, [(x - 1, y - 1)], hx("ffd2b8"))


CARD = (224, 148, 409, 209)


def card(img) -> None:
    """The card of the chosen thing, under its four paper corners."""
    x0, y0, x1, y1 = CARD
    m = box_of(*CARD)
    put(img, shift(m, 2, 2), SHADE)
    put(img, m, hx("fbf3da"))
    put(img, AND(m, over(noise(20, 7), 150)), hx("f8edcc"))
    frame(img, m, hx("9a7a4a"))
    frame(img, box_of(x0 + 3, y0 + 3, x1 - 3, y1 - 3), hx("d8c08c"))
    for cx, cy, sx, sy in ((x0, y0, 1, 1), (x1, y1, -1, -1), (x1, y0, -1, 1), (x0, y1, 1, -1)):
        corner = poly([(cx - sx * 2, cy - sy * 2), (cx + sx * 11, cy - sy * 2), (cx - sx * 2, cy + sy * 11)])
        put(img, shift(corner, 1, 1), SHADE)
        pen(img, corner, hx("5e3b1d"))
        cel(img, corner, KRAFT, 2)


def purse(img) -> None:
    """The gold by the title: a drawstring purse."""
    x, y = AT
    part(img, blob([(x - 2, y - 5), (x - 7, y + 1), (x - 7, y + 6), (x, y + 8), (x + 7, y + 6), (x + 7, y + 1), (x + 2, y - 5)], 6), LEATHER, 2)
    part(img, poly([(x - 4, y - 9), (x + 4, y - 9), (x + 2, y - 5), (x - 2, y - 5)]), LEATHER, 1)
    stroke(img, [(x - 3, y - 5), (x + 3, y - 5)], LAMP)
    stamp(img, sprite(MINI_COIN), x + 6.5, y + 6.5)


def satchel(img, cx: int, y: int, fat: float) -> None:
    """The satchel hung at cx, y, fuller as `fat` grows to 1; over it, its
    letters slide out."""
    w, h = 9 + 5 * fat, 13 + 3 * fat
    for side in (-1, 1):
        stroke(img, [(cx, y), (cx + side * (w - 2), y + 8)], hx("5e3b1d"))
        stroke(img, [(cx, y + 1), (cx + side * (w - 3), y + 8)], LEATHER[1])
    top = y + 8
    letters = [(-6, -3), (3, -4), (-1, -2)] + ([(-13, -2), (10, -6), (12, 0), (-4, -8)] if fat > 1 else [])
    for dx, dy in letters:
        part(img, poly([(cx + dx - 4, top + dy), (cx + dx + 5, top + dy - 1), (cx + dx + 5, top + 8), (cx + dx - 4, top + 8)]), PAGE, 2)
    put(img, disc(cx + 4, top - 0.5, 1.5), LAMP)
    bag = blob([(cx - w, top + 1), (cx - w - 1, top + h - 4), (cx - w + 3, top + h), (cx + w - 3, top + h), (cx + w + 1, top + h - 4), (cx + w, top + 1), (cx, top)], 6)
    part(img, bag, LEATHER, 3, INK, True)
    flap = blob([(cx - w - 1, top), (cx - w, top + h * 0.5), (cx, top + h * 0.72), (cx + w, top + h * 0.5), (cx + w + 1, top), (cx, top - 1)], 6)
    part(img, flap, ramp("dba566 ad7440 7c4e2a 553218"), 3)
    part(img, disc(cx, top + h * 0.66, 2.3), BRASS, 1)


MOTH = ("""
.kk...kk.
kwwk.kwwk
kwKwkwKwk
.kwwKwwk.
..kwKwk..
.kwwKwwk.
..kk.kk..
""", """
...k.k...
..kwkwk..
..kwKwk..
..kwKwk..
...kKk...
...kKk...
....k....
""")


def moth(img, i: int) -> None:
    """All that was in it, on its way out."""
    x, y = 345 + (0, 5, 11, 6)[i], 68 - (0, 5, 2, -3)[i]
    dots(img, line_of([(327, 86), (336, 80), (333, 74), (x - 6, y + 4)]), PENCIL, 1, 2)
    stamp(img, sprite(MOTH[i % 2]), x, y)


def nothing(img) -> None:
    """An empty pack, its flap thrown back: a pencil drawing."""
    for dy, color in ((2, PENCIL_PALE), (0, PENCIL)):
        stroke(img, [(289, 97 + dy), (277, 100 + dy), (272, 110 + dy), (281, 117 + dy), (298, 119 + dy)], color)
    flap = blob([(293, 91), (290, 78), (297, 67), (314, 64), (331, 67), (338, 78), (335, 91)], 6)
    body = blob([(289, 91), (286, 105), (291, 115), (314, 117), (337, 115), (342, 105), (339, 91)], 6)
    mouth = disc(314, 91, 26, 4.6)
    for m, color, shade in ((flap, "f1e0b5", shift(flap, -5, 0)), (body, "ecd9ab", shift(body, -5, -4)), (mouth, "cfb079", None)):
        put(img, m, hx(color))
        hatch(img, SUB(m, shade) if shade else m, PENCIL_PALE if shade else PENCIL, 3)
        frame(img, m, PENCIL)
    for seam in ([(296, 84), (294, 77), (300, 70), (314, 67), (328, 70), (334, 77), (332, 84)], [(293, 99), (291, 106), (295, 112), (314, 113), (333, 112), (337, 106), (335, 99)]):
        stroke(img, seam, PENCIL, 2, 2)
    for m in (disc(314, 73, 2.6), box_of(312, 97, 316, 105)):
        put(img, m, hx("dcc79c"))
        frame(img, m, PENCIL)


def shared() -> None:
    for kind in list(KINDS) + ["on", "none"]:
        lay("shared/tab_" + kind, lambda img: tab(img, kind), (AT[0], 3))
    for rarity in EDGES:
        lay("shared/stamp_" + rarity, lambda img: great_paper(img, rarity), AT)
    for kind in KINDS:
        lay("shared/picture_" + kind, lambda img: great_picture(img, kind), AT)
    lay("shared/postmark", lambda img: postmark(img, 6, 0.62, 11), (AT[0] + 3, AT[1]))
    lay("shared/postmark_great", lambda img: postmark(img, 9, 0.8, 24), AT)
    for which in ("better", "worse", "mixed", "same"):
        lay("shared/" + which, lambda img: trend(img, which), AT)
    for which, color in (("better", GAIN), ("worse", LAMP)):
        lay("shared/to_" + which, lambda img: dots(img, [(AT[0] + i, AT[1]) for i in range(6)] + [(AT[0] + i, AT[1] + j) for i, j in ((4, -1), (4, 1), (3, -2), (3, 2))], color), AT)
    lay("shared/can", drawing(TICK), AT)
    lay("shared/cannot", lambda img: dots(img, ring(*AT, 3), PENCIL, 2, 1), AT)
    for name, tall in (("", 17), ("_large", 20)):
        lay("shared/row_light" + name, lambda img: wash(img, AND(box_of(219, 57, 409, 57 + tall), rag(33, 40, 9)), hx("fff6cf"), 0.9), (219, 58))
        loop("shared/row_loop" + name, (218, 57, 410, 57 + tall), (219, 58))
    lay("shared/row_line", lambda img: dots(img, [(x, 100) for x in range(222, 407)], PENCIL_PALE, 2, 2), (222, 100))
    lay("shared/thread", lambda img: stroke(img, [(217, 42), (216, 62), (217, 84), (216, 106), (217, 126), (219, 142), (227, 151)], LAMP))
    lay("shared/pin", pin, AT)
    lay("shared/card", card)
    lay("shared/card_line", lambda img: put(img, box_of(285, 190, 400, 190), hx("d8c08c")))
    lay("shared/more", lambda img: stamp(img, sprite("RR...RR\n.RR.RR.\n..RRR..\n...R..."), *AT), AT)
    lay("shared/scroll", lambda img: put(img, box_of(412, 44, 412, 144), PENCIL))
    lay("shared/scroll_thumb", lambda img: part(img, box_of(AT[0], AT[1], AT[0] + 2, AT[1] + 16), BRASS, 1), AT)
    lay("shared/purse", purse, AT)
    lay("shared/satchel", drawing(SATCHEL), AT)
    lay("shared/coin", drawing(COIN), AT)
    lay("shared/coin_small", drawing(MINI_COIN), AT)
    lay("shared/weight", drawing(KETTLE), AT)
    lay("shared/nothing", nothing)
    lay("shared/moth", moth, None, 4)
    for name, paper in (("label", "f3e4bd"), ("label_on", "fffaea")):
        lay("shared/" + name, lambda img: label(img, paper), AT, 1, [3, 3, 4, 4])


def label(img, paper: str) -> None:
    """A name's paper strip, nailed at its two ends."""
    x, y = AT
    m = box_of(x, y, x + 20, y + 14)
    put(img, shift(m, 1, 1), hx("8f6637"))
    put(img, m, hx(paper))
    put(img, box_of(x, y, x + 20, y), hx("fffaea"))
    dots(img, [(x + 1, y + 1), (x + 19, y + 1)], INK)


# The pack.
SLOTS = {"head": """
....oooooo....
..oo------oo..
.o----------o.
.o-........-o.
o-..........-o
o-..oooooo..-o
o-.o......o.-o
o-.o.oooo.o.-o
o--o......o--o
o--o......o--o
.o-o......o-o.
.ooo......ooo.
""", "neck": """
o............o
o............o
.o..........o.
.o..........o.
..o........o..
...o......o...
....oo..oo....
......oo......
.....o--o.....
....o-oo-o....
....o-oo-o....
....o----o....
.....o--o.....
......oo......
""", "body": """
..ooo....ooo..
.o--ooooo.--o.
o--........--o
o-..........-o
oo.o......o.oo
.ooo......ooo.
...o..oo..o...
...o..oo..o...
...o-....-o...
...o-....-o...
...o------o...
...oooooooo...
""", "hands": """
....oo.oo.....
...o-oo-ooo...
...o-oo-oo-o..
...o-oo-oo-o..
.o.o-oo-oo-o..
o-oo-......o..
o--o.......o..
.o-........o..
..o-......o...
...oooooooo...
...o------o...
...oooooooo...
""", "feet": """
...ooooooo....
...o-----o....
...ooooooo....
....o-...o....
....o-...o....
....o-...o....
....o-...ooo..
....o-......o.
...o-........o
...o---------o
...ooooooooooo
...ooo....ooo.
""", "weapon": """
...........ooo
..........o--o
.........o--o.
........o--o..
.......o--o...
......o--o....
.oo..o--o.....
.o-oo--o......
..o-o-o.......
...o-oo.......
..o-o-oo......
.o-o.ooo......
o-o...........
.o............
""", "offhand": """
oooooooooooooo
o------------o
o-....oo....-o
o-....oo....-o
o-..oooooo..-o
o-..oooooo..-o
o-....oo....-o
.o-...oo...-o.
.o-...oo...-o.
..o-......-o..
...o-....-o...
....o-..-o....
.....oooo.....
""", "ring": """
.....oooo.....
....o-oo-o....
....o-oo-o....
.....oooo.....
...oo----oo...
..o--oooo--o..
.o-oo....oo-o.
.o-o......o-o.
.o-o......o-o.
.o-oo....oo-o.
..o--oooo--o..
...oo----oo...
.....oooo.....
"""}


def largest(img) -> tuple:
    """The album's largest stamp, its paper: where what is printed on it goes."""
    x, y, w, h = 47, 26, 130, 133
    m = teeth(x, y, w, h, 7, 2.3)
    put(img, shift(grow(m), 2, 2), hx("cdb27c"))
    pen(img, m, SOFT)
    put(img, m, hx("fffaea"))
    return x + 5, y + 5, x + w - 6, y + h - 6


def country(img) -> None:
    """The courier's own stamp, with the country they walk on it: the hero
    stands on its grass, and out of it."""
    pane = box_of(*largest(img))
    put(img, pane, hx("c9dcd4"))
    put(img, AND(pane, over(Image.blend(noise(30, 61), noise(9, 62), 0.3), 134)), hx("b7d0c9"))
    cx, cy = 112, 64
    for i in range(0, 32, 2):  # the morning behind them
        a, b = math.radians(i * 11.25 - 5.6), math.radians(i * 11.25 + 5.6)
        wash(img, AND(pane, poly([(cx, cy), (cx + 130 * math.cos(a), cy + 130 * math.sin(a)), (cx + 130 * math.cos(b), cy + 130 * math.sin(b))])), hx("f7ecc6"), 0.55)
    wash(img, AND(pane, disc(cx, cy, 45)), hx("f9e3a0"), 0.75)
    for wide, tall, seed, px in ((40, 30, 3, 44), (34, 22, 11, 68), (44, 34, 7, 142), (30, 20, 2, 126)):
        far = sheet()
        far.paste(peak(wide, tall, seed), (px, 126 - tall))
        pale = Image.blend(far.convert("RGB"), Image.new("RGB", far.size, hx("b7cfc6")), 0.5)
        img.paste(pale, (0, 0), AND(over(far.getchannel("A"), 254), pane))
    hill = AND(pane, poly([(46, 126), (70, 121), (112, 124), (150, 120), (180, 125), (180, 160), (46, 160)]))
    put(img, hill, hx("a9bf7c"))
    put(img, AND(hill, over(noise(9, 44), 140)), hx("93ad68"))
    grass = sheet()
    shade = AND(disc(118, 155, 58, 5), over(noise(5, 17), 80))
    put(grass, shade, hx("7d8a52"))
    hatch(grass, shade, hx("3f4a2a"), 3)
    rnd = random.Random(4)
    for _ in range(40):
        gx, gy = 112 + rnd.randrange(-66, 72), 157 + rnd.randrange(-2, 4)
        stroke(grass, [(gx, gy), (gx + rnd.choice((-1, 0, 1)), gy - rnd.randrange(2, 6))], rnd.choice((hx("5f8440"), hx("3f6236"), INK)))
    img.paste(grass, (0, 0), AND(grass.getchannel("A"), pane))
    frame(img, pane, hx("5d7c78"))


def place(img, kind: str) -> None:
    """A thing worn: its stamp, 22 by 22, stuck on its place."""
    lit, mid, _ = KINDS[kind]
    x, y = AT[0] - 11, AT[1] - 11
    m = teeth(x, y, 22, 22)
    put(img, shift(grow(m), 1, 1), SHADE)
    pen(img, m, SOFT)
    put(img, m, hx("fffaea"))
    ground = box_of(x + 2, y + 2, x + 19, y + 19)
    put(img, ground, lit)
    put(img, AND(ground, poly([(x + 2, y + 19), (x + 19, y + 2), (x + 19, y + 19)])), mix(lit, mid, 0.45))
    frame(img, ground, mid)


def bare(img, slot: str) -> None:
    """A place with nothing worn: the album's pencilled frame, and a sketch
    of what goes there."""
    x, y = AT[0] - 11, AT[1] - 11
    wash(img, box_of(x, y, x + 21, y + 21), hx("fbf0cf"), 0.55)
    dots(img, [(x + i, y) for i in range(22)] + [(x + 21, y + i) for i in range(1, 22)] + [(x + 21 - i, y + 21) for i in range(1, 22)] + [(x, y + 21 - i) for i in range(1, 21)], PENCIL, 2, 2)
    rows = SLOTS[slot].strip("\n").split("\n")
    top = y + 11 - (len(rows) + 1) // 2
    for letter, color in (("o", PENCIL), ("-", hx("dcc79c"))):
        dots(img, [(x + 4 + i, top + j) for j, row in enumerate(rows) for i, c in enumerate(row) if c == letter], color)


BEAM = (116, 174, 204, 178)


RUN = 194  # where a full load hangs; past it, the red end


def beam(img, full: bool) -> None:
    """The load: the post's letter balance; `full`, its brass, for the game to
    cut at the runner."""
    x0, y0, x1, y1 = BEAM
    m = box_of(*BEAM)
    if full:
        put(img, m, BRASS[1])
        put(img, box_of(x0, y0, x1, y0), BRASS[0])
        put(img, box_of(x0, y1, x1, y1), BRASS[2])
    else:
        nail = (x0 + 14, y0 - 11)
        for side in (-7, 7):
            stroke(img, [nail, (nail[0] + side, y0 - 1)], INK)
        put(img, disc(*nail, 2.4), INK)
        put(img, disc(*nail, 1.3), BRASS[0])
        put(img, shift(grow(m), 1, 1), SHADE)
        pen(img, m)
        put(img, m, hx("e6d3a0"))
    for i in range(1, 10):
        x = round(x0 + (RUN - x0) * i / 10)
        put(img, box_of(x, y0 + (1 if i % 5 == 0 else 2), x, y0 + 3), INK if full else FADED)
    put(img, box_of(RUN + 2, y0, x1, y1), LAMP)
    if not full:
        put(img, box_of(x0 + 2, y0 + 5, x0 + 2, y0 + 8), INK)
        part(img, OR(disc(x0 + 2, y0 + 12, 3.4), box_of(x0, y0 + 8, x0 + 4, y0 + 10)), BRASS, 2)


def tipped(img) -> None:
    """The beam under more than the hero can carry: down at its red end."""
    whole, brass = sheet(), sheet()
    beam(whole, False)
    beam(brass, True)
    whole.alpha_composite(brass)
    for x in range(110, 210):
        img.alpha_composite(whole.crop((x, 160, x + 1, 173)), (x, 160))  # the nail and its strings stay
        img.alpha_composite(whole.crop((x, 173, x + 1, 200)), (x, 173 + round((x - 130) / 12)))


def runner(img) -> None:
    x, y = AT
    put(img, box_of(x - 2, y - 2, x + 2, y + 6), INK)
    put(img, box_of(x - 1, y - 1, x + 1, y + 5), BRASS[0])


FULLNESS = (0.1, 0.35, 0.63, 0.9, 1.2)


def places() -> None:
    """What goes round the hero, and round an armour stand."""
    for kind in ("weapons", "apparel"):
        lay("pack/place_" + kind, lambda img: place(img, kind), AT)
    for slot in SLOTS:
        lay("pack/bare_" + slot, lambda img: bare(img, slot), AT)


def pack() -> None:
    lay("pack/country", country)
    places()
    lay("pack/beam", lambda img: beam(img, False))
    lay("pack/beam_full", lambda img: beam(img, True))
    lay("pack/beam_over", tipped)
    lay("pack/runner", runner, AT)
    for i, fat in enumerate(FULLNESS):
        lay("pack/satchel_%d" % (i + 1), lambda img: satchel(img, *AT, fat), AT)


# An armour stand.
STONE = ramp("fbe7b4 ecca94 cfa680 a98474 80676c 5b4c5f 3f3650")
BOARDS = ramp("d9a06a b07a52 855846 5c3e40 3d2c3a")
CLOTH = ramp("c9523a a03a30 75282c 4e1c28")
IRON = ramp("8d8fa6 555a74 343650 211f34")
FLAMES = ((66, 59), (158, 59))


def candle(img, x: int, y: int, way: int) -> None:
    """On an iron arm out of the wall, `y` where its flame stands."""
    part(img, box_of(x - way * 9 - 1, y + 12, x - way * 9 + 1, y + 23), IRON, 1, NIGHT)
    for dy, color in ((1, NIGHT), (0, IRON[1])):
        stroke(img, [(x - way * 8, y + 20 + dy), (x - way * 4, y + 21 + dy), (x, y + 18 + dy), (x, y + 15 + dy)], color)
    part(img, box_of(x - 4, y + 13, x + 4, y + 14), IRON, 1, NIGHT)
    part(img, box_of(x - 2, y + 5, x + 2, y + 12), [hx("fff6df"), hx("f6e2b4"), hx("d9b684"), hx("b48c64")], 1, hx("6a4636"))
    dots(img, [(x - 3, y + 7), (x - 3, y + 8), (x - 3, y + 9)], hx("f6e2b4"))
    for dy, row in enumerate(("..o..", "..o..", ".oo..", ".oyo.", "oyyo.", "oywyo", "oywyo", ".owo.")):
        for dx, letter in enumerate(row):
            if letter != ".":
                dots(img, [(x + dx - 2, y - 4 + dy)], {"o": hx("f0943a"), "y": hx("ffdc82"), "w": hx("fffbe6")}[letter])


def armoury(img) -> None:
    """The stand's own stamp: the castle's stone by candlelight, and the red
    cloth its armour is shown on."""
    x0, y0, x1, y1 = largest(img)
    pane, foot, grain = box_of(x0, y0, x1, y1), 131, noise(17, 73).load()
    rnd, px = random.Random(12), img.load()
    # How far from the light: the two flames', and what they throw together.
    def dusk(x: int, y: int) -> float:
        near = min(math.hypot(x - fx, y - fy) / 13 for fx, fy in FLAMES)
        return min(near, 0.9 + math.hypot((x - 112) / 1.25, y - 76) / 24) + (grain[x, y] - 128) / 210
    y, course = y0 - 4, 0
    while y <= foot:
        x, tall = x0 - rnd.randrange(4, 20), 13
        while x <= x1:
            wide, tone = rnd.randrange(17, 30), rnd.choice((-0.25, 0, 0, 0.3))
            for j in range(max(y, y0), min(y + tall, foot + 1)):
                for i in range(max(x, x0), min(x + wide, x1 + 1)):
                    corner = (i - x, j - y) in ((1, 1), (wide - 1, 1), (1, tall - 1), (wide - 1, tall - 1))
                    joint = i == x or j == y or corner
                    lit = -0.5 if j == y + 1 or i == x + 1 else 0.45 if j == y + tall - 1 else 0
                    step = dusk(i, j) + tone + (1.5 if joint else lit)
                    px[i, j] = STONE[max(0, min(6, int(step)))] + (255,)
            x += wide
        y, course = y + tall, course + 1
    # The floor's boards, and the cloth on them.
    floor = box_of(x0, foot, x1, y1)
    for j in range(foot, y1 + 1):
        row = (j - foot - 2) // 5
        for i in range(x0, x1 + 1):
            joint = (j - foot - 2) % 5 == 0 or (i + row * 37) % 41 == 0
            step = 0.6 + math.hypot((i - 112) / 1.5, (j - 143) * 1.4) / 18 + (grain[i, j] - 128) / 260 + (1.2 if joint else 0)
            px[i, j] = BOARDS[max(0, min(4, int(step)))] + (255,)
    put(img, box_of(x0, foot - 3, x1, foot), STONE[4])
    put(img, box_of(x0, foot - 3, x1, foot - 3), STONE[2])
    put(img, box_of(x0, foot + 1, x1, foot + 1), BOARDS[4])
    cloth = AND(poly([(66, 140), (158, 140), (170, y1 + 1), (54, y1 + 1)]), pane)
    put(img, AND(shift(grow(cloth), 0, 1), floor), BOARDS[4])
    put(img, cloth, CLOTH[1])
    put(img, AND(cloth, disc(112, 143, 42, 8)), CLOTH[0])
    put(img, AND(cloth, box_of(x0, y1 - 1, x1, y1)), CLOTH[2])
    for a, b in (((68, 142), (57, y1)), ((156, 142), (167, y1)), ((68, 142), (156, 142))):
        dots(img, line_of([a, b]), BRASS[1])
    put(img, AND(cloth, disc(112, 153, 36.5, 6.5)), CLOTH[2])
    for (x, y), way in zip(FLAMES, (1, -1)):
        candle(img, x, y, way)
    frame(img, pane, hx("5a4650"))


def stand() -> None:
    lay("stand/armoury", armoury)
    places()


# The jewel case.
def jewels() -> None:
    import jewel_page
    case = jewel_page.case().image()
    lay("jewels/case", lambda img: img.paste(case, jewel_page.AT))


def jewel_marks() -> dict:
    """A stand's, but for the left-hand page: a place for each jewel, and what
    is said on the casket's own front."""
    import jewel_page
    marks = stand_marks()
    del marks["whole"], marks["large"]["whole"]
    marks["places"] = jewel_page.beds()
    marks["over"]["figure"] = [*jewel_page.AT, jewel_page.W, jewel_page.H]
    marks["news"] = {"words": words(111, 207.6, 176, [18, 16], "center", 2, 19), "strip": {"top": 202, "tall": [11, 18], "wider": 8}}
    marks["large"]["news"] = {"words": words(111, 207.6, 176, [24, 21, 18], "center", 2, 24), "strip": {"top": 201, "tall": [12, 20], "wider": 8}}
    return marks


# The shop.
DEED = """
.KKKKKKKKKK...
KPPPPPPPPPwK..
KPkkkkkkPPwK..
KPPPPPPPPPwK..
KPkkkkkPPPwK..
KPPPPPPPPPwK..
KPkkkkkkkPwK..
KPPPPPPPPPwK..
KPkkkkPPRRRK..
KPPPPPPRRrRR..
KPPPPPPRRRRR..
KKKKKKKKRRRK..
........qRq...
"""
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
ROSETTE = """
..R.R..
.RrRrR.
RrYYYrR
.RYWYR.
RrYYYrR
.RrRrR.
.qR.Rq.
.q...q.
"""
AGAIN = """
..KK....
.KK.....
KKKKKK..
.KK...K.
..KK...K
.......K
......K.
...KKK..
"""
HERBS = """
....u....
...uuu...
..gGuGg..
.gGgGgGg.
gGhGgGhGg
.GgGhGgG.
gGhGgGhGg
.gGgGgGg.
..gGhGg..
...gGg...
....g....
"""
SHOE = """
.nMn..nDn.
.nMn..nDn.
nMmn..nmDn
nMn....nDn
nMn....nDn
nMmn..nmDn
.nMmmmmDn.
..nMmmDn..
...nnnn...
"""
FLASK = """
...KKKK..
...KTtK..
....KK...
...KccK..
...KcBK..
..KcVvBK.
.KcVVvvBK
KcVVvVvvvK
KcVvvvvVvK
.KVvvvvvK.
..KKKKKK..
"""


def back(img) -> None:
    """The wall and the posts the keeper stands between."""
    inside = box_of(132, 14, 202, 74)
    put(img, inside, hx("c69c62"))
    put(img, AND(inside, over(noise(14, 51), 120)), hx("bb8f56"))
    put(img, AND(inside, disc(168, 44, 34)), hx("d9b277"))
    put(img, AND(inside, disc(168, 44, 26)), hx("e8c98e"))
    for x in (132, 202):
        part(img, box_of(x - 1, 20, x + 1, 76), WOOD, 1)


def hung(img, rows: str) -> None:
    """What a keeper hangs under their awning."""
    stroke(img, [(195, 18), (195, 29)], hx("5e3b1d"))
    stamp(img, sprite(rows, None if rows is FLASK else hx("33401f") if rows is HERBS else hx("1f2638")), 195, 34)


def awning(img, tones: list) -> None:
    for i in range(13):
        x = 129 + i * 6
        m = OR(poly([(x + 1, 9), (x + 6, 9), (x + 6, 18), (x + 1, 18)]), disc(x + 3.5, 18, 2.6, 3))
        put(img, shift(m, 1, 2), hx("7a5230"))
        part(img, m, PAGE if i % 2 else tones, 2)
    part(img, box_of(128, 8, 209, 10), WOOD, 1)


SHELVES = [99, 140, 181]


def stall(img) -> None:
    """The counter across the page, and the cabinet under it."""
    counter = box_of(15, 75, 208, 79)
    put(img, shift(grow(counter), 0, 2), hx("7a5230"))
    part(img, counter, WOOD, 2)
    put(img, box_of(17, 76, 206, 76), WOOD[0])
    inside = box_of(15, 80, 208, 208)
    put(img, inside, hx("c69c62"))
    put(img, AND(inside, over(noise(14, 51), 124)), hx("bd9259"))
    for x in range(30, 208, 15):
        put(img, box_of(x, 80, x, 204), hx("ab7f49"))
        put(img, box_of(x + 1, 80, x + 1, 204), hx("cfa76c"))
    put(img, box_of(15, 80, 208, 82), hx("8f6637"))
    put(img, box_of(15, 83, 208, 83), hx("ab7f49"))
    for x in (15, 206):
        part(img, box_of(x, 80, x + 2, 208), WOOD, 1)
    part(img, box_of(14, 203, 209, 208), WOOD, 2)
    for y in SHELVES:
        put(img, box_of(18, y + 4, 205, y + 6), hx("8f6637"))
        put(img, box_of(18, y + 7, 205, y + 7), hx("ab7f49"))
        part(img, box_of(16, y, 207, y + 3), WOOD, 2)
        put(img, box_of(18, y + 1, 205, y + 1), WOOD[0])
        rnd = random.Random(y)
        for _ in range(9):
            x = rnd.randrange(20, 190)
            put(img, box_of(x, y + 2, x + rnd.randrange(5, 15), y + 2), WOOD[3])


def bubble(img, tail: bool) -> None:
    """What the keeper says: it grows down, and its tail stays by their mouth."""
    m = poly([(123, 39), (136, 47), (123, 46)]) if tail else box_of(18, 27, 125, 55, 4)
    put(img, shift(m, 1, 2), hx("cdb27c"))
    pen(img, m)
    put(img, m, hx("fffaea"))
    if tail:
        img.paste((0, 0, 0, 0), (0, 0, 126, 240))


def money(img) -> None:
    """The hero's purse, set down on the counter."""
    x, y = 34, 74
    put(img, disc(x + 5, y + 0.5, 17, 1.6), hx("8a5c32"))
    part(img, blob([(x - 3, y - 10), (x - 9, y - 5), (x - 9, y), (x, y + 1), (x + 9, y), (x + 9, y - 5), (x + 3, y - 10)], 6), LEATHER, 3, INK, True)
    part(img, poly([(x - 5, y - 15), (x - 1, y - 14), (x + 2, y - 15), (x + 5, y - 14), (x + 2, y - 10), (x - 2, y - 10)]), LEATHER, 1)
    stroke(img, [(x - 4, y - 10), (x + 4, y - 10)], LAMP)
    for dx, dy in ((13, -3), (19, -3), (15, -7)):
        stamp(img, sprite(COIN), x + dx, y + dy)


def niche(img, half: int, tall: int) -> None:
    """The lamp behind the chosen thing."""
    (x, y), m = AT, box_of(AT[0] - half, AT[1] - tall, AT[0] + half, AT[1] - 2)
    put(img, m, hx("f6e2ac"))
    put(img, AND(m, disc(x - 12, y - 8, 12)), hx("fff6cf"))


def tag(img) -> None:
    """A price's paper, tied to the thing on its left."""
    x, y = AT
    m = poly([(x + 2, y), (x + 20, y), (x + 20, y + 8), (x + 2, y + 8), (x, y + 6), (x, y + 2)])
    stroke(img, [(x + 1, y + 4), (x - 2, y + 1), (x - 5, y + 2)], hx("5e3b1d"))
    put(img, shift(grow(m), 1, 1), hx("8f6637"))
    pen(img, m)
    put(img, m, hx("fffaea"))


def sketch(img) -> None:
    """The sheet with only a drawing of what the purse can't reach."""
    m = box_of(AT[0] - 1, AT[1] - 1, AT[0] + 16, AT[1] + 15)
    put(img, shift(m, 1, 1), hx("8f6637"))
    pen(img, m, SOFT)
    put(img, m, hx("f3e4bd"))


def cat(img, i: int) -> None:
    """Asleep in the place nobody has bought anything for yet."""
    x, y = 170, SHELVES[2]
    breath = (0, 1, 1, 0)[i]
    part(img, limb([(x + 9, y - 3, 2), (x + 13, y - 5, 2), (x + 11, y - 2, 1.8), (x + 2, y - 1.4, 1.6)]), FUR, 1)
    part(img, OR(disc(x, y - 5 - breath * 0.5, 11, 6 + breath * 0.5), box_of(x - 9, y - 4, x + 9, y - 1)), FUR, 3)
    for k in (0, 4, 8):
        stroke(img, [(x + k - 1, y - 11 - breath + k // 4), (x + k + 1, y - 7)], FUR[3])
    for ex in (-13, -6):
        tip = 1 if i == 2 and ex == -6 else 0  # an ear that heard a purse
        part(img, poly([(x + ex - 1, y - 6), (x + ex + 1 + tip, y - 11 + tip), (x + ex + 3, y - 7)]), FUR, 1)
    part(img, disc(x - 9, y - 4.5, 5.6, 4.4), FUR, 2)
    for ex in (-13, -8):
        dots(img, [(x + ex, y - 4), (x + ex + 1, y - 3), (x + ex + 2, y - 4)], INK)
    dots(img, [(x - 9, y - 2)], hx("c25a4a"))
    stroke(img, [(x - 3, y - 1), (x + 9, y - 1)], FUR[0])
    for dx, dy in ((-5, -14), (0, -17)):  # no higher: the loop above ends there
        dx, dy = dx + i % 2, dy - i // 2
        dots(img, [(x + dx + a, y + dy + b) for a, b in ((0, 0), (1, 0), (2, 0), (1, 1), (0, 2), (1, 2), (2, 2))], hx("fff6df"))
    img.paste((0, 0, 0, 0), (0, y, 427, 240))  # it lies on the board, not in it


def makes(img) -> None:
    """The red pen, from what a thing takes to what comes out."""
    for dx, dy in ((0, 0), (1, 0), (0, 1), (1, 1)):
        for way in ([(33, 124), (35, 130), (44, 133), (60, 133), (79, 131)], [(74, 127), (79, 131), (75, 135)]):
            stroke(img, [(x + dx, y + dy) for x, y in way], LAMP)


ANVIL = """
..........KKKK..........
..........KTtK..........
...KKKKKKKKTtKKKKKKKK...
KKKMMMMMMYYYYRrmmmmmDK..
KmmmmmmmmyyyyqrmmmmDDK..
.KKmmmmmmmmmmmmmmmDDK...
...KKmmmmmmmmmmDDDKK....
.....KKKmmmmmDKKK.......
........KmmmDK..........
.......KmmmmDDK.........
.....KKmmmmmDDDKK.......
.....KMmmmmmmDDDK.......
.....KKKKKKKKKKKK.......
"""


def anvil(img) -> None:
    stamp(img, sprite(ANVIL), 60, SHELVES[2] - 7)


def cauldron(img, i: int) -> None:
    """On its coals, and never quite still."""
    x, y = 60, SHELVES[2]
    for dx, tall in ((-8, 3), (-3, 5), (3, 4), (8, 3)):
        part(img, poly([(x + dx - 2, y - 1), (x + dx, y - 1 - tall - (i + dx) % 2), (x + dx + 2, y - 1)]), ramp("f6dc8a e0934e d8623e b03a1e"), 1, hx("7c2414"))
    part(img, AND(disc(x, y - 9, 12, 8), box_of(x - 13, y - 13, x + 13, y)), ramp("9aa0b2 4a5878 2f3a54 1f2638"), 3)
    part(img, disc(x, y - 13, 12, 2.6), ramp("8f93a6 4a5878 2f3a54 1f2638"), 1)
    put(img, disc(x, y - 13, 10, 1.6), hx("8a5fb8"))
    put(img, disc(x - 3 + i, y - 13, 4, 1), hx("bfa0de"))
    for k, (dx, dy) in enumerate(((-5, -16), (3, -18), (7, -15))):
        bx, by = x + dx, y + dy - (i + k) % 3 * 2
        dots(img, [(bx, by - 1), (bx + 1, by), (bx, by + 1), (bx - 1, by)], hx("6a4a94"))
        dots(img, [(bx, by)], hx("e6d6f6"))


def shop() -> None:
    lay("shop/back", back)
    for name, rows in (("herbs", HERBS), ("shoe", SHOE), ("flask", FLASK)):
        lay("shop/hung_" + name, lambda img: hung(img, rows))
    for name, tones in AWNINGS.items():
        lay("shop/awning_" + name, lambda img: awning(img, tones))
    lay("shop/stall", stall)
    lay("shop/bubble", lambda img: bubble(img, False), None, 1, [6, 6, 7, 8])
    lay("shop/bubble_tail", lambda img: bubble(img, True))
    lay("shop/money", money)
    for name, half, tall in (("", 23, 18), ("_large", 30, 16)):  # the larger strips above reach lower
        lay("shop/light" + name, lambda img: niche(img, half, tall), AT)
    lay("shop/tag", tag, AT, 1, [9, 4, 4, 5])
    lay("shop/sketch", sketch, AT)
    lay("shop/shade", lambda img: put(img, disc(AT[0], AT[1] - 1, 8, 1.2), hx("8f6637")), AT)
    lay("shop/shade_pile", lambda img: put(img, disc(AT[0] + 1.5, AT[1] - 1, 9.5, 1.2), hx("8f6637")), AT)
    for lines in (1, 2):
        loop("shop/loop_%d" % lines, (AT[0] - 25, AT[1] - 20, AT[0] + 25, AT[1] + 10 + 6 * lines), AT)
        loop("shop/loop_large_%d" % lines, (AT[0] - 31, AT[1] - 17, AT[0] + 31, AT[1] + 9 + 7 * lines + lines // 2), AT)
    # Along the board, over the fold, and by the margin to the card's pin.
    for i, way in enumerate(([(213, 100), (216, 106), (217, 126), (219, 142), (227, 151)], [(213, 141), (221, 144), (227, 151)], [(213, 182), (217, 174), (218, 160), (227, 152)])):
        y = SHELVES[i] + 2
        lay("shop/thread_%d" % (i + 1), lambda img: dots(img, line_of([(60, y), (207, y)]) + line_of([(207, y)] + way), LAMP))
    lay("shop/cat", cat, None, 4)
    lay("shop/junk", drawing(CRATE), AT)
    lay("shop/deed", drawing(DEED), AT)
    lay("shop/own", drawing(LEAF, hx("33401f")), AT)
    lay("shop/pick", drawing(ROSETTE), AT)
    lay("shop/again", drawing(AGAIN), AT)
    # On the face of the shelves' foot, six pixels high: a peg hole for each shelf, a brass peg in the one seen.
    lay("shop/pip", lambda img: part(img, disc(*AT, 1.5), [WOOD[3]] * 4, 1), AT)
    lay("shop/pip_on", lambda img: part(img, disc(*AT, 1.5), BRASS, 1), AT)
    lay("shop/more", drawing("RRRRR\n.RRR.\n..R..", None), AT)
    lay("shop/makes", makes)
    lay("shop/plus", drawing("..K..\n..K..\nKKKKK\n..K..\n..K..", None), AT)
    lay("shop/anvil", anvil)
    lay("shop/cauldron", cauldron, None, 3)
    lay("shop/satchel", lambda img: satchel(img, *AT, 0.6), AT)


def third(y: float):
    """The nearest of the canvas's pixels, three to one of ours."""
    n = round(y * 3)
    return n // 3 if n % 3 == 0 else round(n / 3, 3)


# Where the pages' words stand.
def words(x: float, middle: float, wide: int, size, align: str = "left", lines: int = 1, pitch: int = 0) -> dict:
    """The box Book.write fills, `size` tall (or the first of a list that
    fits), so that its small letters' middle stands at `middle`. Counts on
    Alegreya's line as the game trims it (UiStyle.TRIM)."""
    px = size[0] if isinstance(size, list) else size
    trim = (4, 5) if px >= 24 else (3, 4)
    rise = math.ceil(px * 1.011) - trim[0] - px / 4
    tall = math.ceil(px * 1.011) + math.ceil(px * 0.353) - sum(trim) + pitch * (lines - 1)
    left, top = {"left": x, "center": x - wide / 2, "right": x - wide}[align], third(middle - rise / 3)
    out = {"box": [round(left), top, wide, math.ceil(tall / 3)], "size": size, "align": align}
    if lines > 1:
        out.update(lines=lines, pitch=pitch)
    return out


TABS = [219 + round(27.4 * i) for i in range(7)]
# The pack has one more, each as wide as its word asks: a corner, how wide.
PACK_TABS = [[219, 18], [237, 26], [263, 24], [287, 24], [311, 24], [335, 24], [359, 24], [383, 26]]
KEYS = [101, 224, 320, 11]


def common_marks() -> dict:
    """What both pages have: the tabs, the list's scroll, the card. A tab's
    and a row's own marks are counted from its corner."""
    x0, y0, x1, y1 = CARD
    return {
        "tabs": {"at": [[x, 3] for x in TABS], "box": [0, 0, 27, 24], "icon": [[13, 11], [11, 11], [9, 11]], "count": [None, words(19, 11, 8, 17), words(18, 11, 8, 17)], "word": words(13.5, 21.5, 27, 16, "center"), "on": -2},
        "scroll": {"from": [411, 45], "to": [411, 127]}, "pin": [228, 152],
        "nothing": words(314, 129, 160, 20, "center", 2, 24),
        "card": {
            "box": [x0, y0, x1 - x0 + 1, y1 - y0 + 1], "stamp": [256, 176], "icon": [256, 172], "worth": words(260, 191.4, 30, 20, "center"), "coin": [-5, 191], "postmark": [241, 161],
            "name": words(285, 157.6, 114, [30, 26, 22]), "name_long": words(285, 156.4, 114, 21, "left", 2, 22), "long": 5,
            "line": words(285, 166, 116, [17, 16]), "words": words(285, 173.4, 116, 18, "left", 3, 19), "more": [404, 190],
            "label": words(285, 194.4, 60, 17), "number": words(285, 202, 60, 21), "to": [3, 201], "then": 11.5, "gap": 9, "button": words(401, 199, 62, 20, "right"), "key": [-13, 193], "touch": [345, 189, 60, 20],
        },
        "keys": KEYS,
    }


def large_card() -> dict:
    """Large reading text: the stamp gives its room to the words."""
    return {"name": words(238, 157.6, 160, [30, 26, 22]), "name_long": words(238, 156.4, 160, 22, "left", 2, 22), "long": 5, "line": words(238, 166.6, 160, [23, 20]), "words": words(238, 175.6, 160, 24, "left", 2, 25), "more": [403, 186],
            "label": words(238, 193.4, 60, 23), "number": words(238, 203, 60, 28), "to": [3, 201], "then": 11.5, "gap": 9, "button": words(401, 200, 70, [27, 24, 20], "right")}


def pack_marks() -> dict:
    rows = [42 + 25 * i for i in range(5)]
    marks = common_marks()
    marks["tabs"]["at"] = [[x, 3, wide] for x, wide in PACK_TABS]
    marks.update({
        "title": words(19, 19, 90, 30), "purse": {"number": words(206, 19, 66, 24, "right"), "bag": [-11, 19]}, "level": words(55, 143.6, 30, 24),
        "places": {slot: [28 if i < 5 else 197, rows[i % 5]] for i, slot in enumerate(("head", "neck", "body", "hands", "feet", "weapon", "offhand", "ring1", "ring2"))},
        # Where what is carried off the list may be let go, and off the figure.
        "over": {"figure": [14, 24, 196, 138], "list": [216, 10, 198, 202]},
        "attack": {"icon": [26, 171], "words": words(37, 165.6, 24, 18), "number": words(37, 174, 24, 30)},
        "armor": {"icon": [70, 171], "words": words(81, 165.6, 32, 18), "number": words(81, 174, 24, 30)},
        "stats": {stat: {"words": words(x, 189, 28, 17), "number": words(x, 197, 28, 22), "plus": words(x, 197, 14, 18)} for stat, x in (("strength", 19), ("intelligence", 50), ("dexterity", 79))},
        "load": {"beam": [BEAM[0], BEAM[1]], "run": [BEAM[0], RUN], "fullness": [0.25, 0.5, 0.75, 1.0], "over": [197, BEAM[1] + 6], "satchel": 5,
                 "words": words(116, 197, 40, 18), "number": words(116, 205, 40, 22), "words_light": words(206, 197, 40, 18, "right"), "number_light": words(206, 205, 40, 22, "right")},
        "news": {"words": words(112, 148, 120, [18, 16], "center", 2, 19), "strip": {"top": 143, "tall": [11, 18], "wider": 8}},
        "order": {"key": [249, 31], "words": words(262, 36, 106, 16), "touch": [246, 28, 122, 15]}, "heads": {"weight": [373, 37], "worth": [401, 37]},
        "list": {"at": [219, 43], "step": 17, "rows": 6, "wide": 190, "icon": [11, 8], "name": words(22, 4.6, 94, 19), "name_free": words(22, 4.6, 104, 19), "many": words(24, 4.6, 14, 18), "line": words(22, 11.6, 94, [17, 16]), "needs": words(22, 11.6, 140, [17, 16]), "alone": third(3.8), "mark": [128, 8], "can": [180, 8],
                 "weight": words(158, 8.4, 18, 18, "right"), "worth": words(186, 8.4, 28, 19, "right"), "rule": [3, 16]},
        "large": {
            "list": {"at": [219, 43], "step": 20, "rows": 5, "wide": 190, "icon": [11, 10], "name": words(22, 5.6, 94, [26, 23, 20]), "name_free": words(22, 5.6, 104, [26, 23, 20]), "many": words(24, 5.6, 14, 24), "line": words(22, 14, 94, [23, 20, 17]), "needs": words(22, 14, 140, [23, 20, 17]), "alone": third(4.4), "mark": [128, 10], "can": [180, 10],
                     "weight": words(158, 10, 18, 24, "right"), "worth": words(186, 10, 28, [26, 22], "right"), "rule": [3, 19]},
            "nothing": words(314, 130, 160, [26, 23, 20], "center", 2, 28),
            "news": {"words": words(112, 148, 124, [24, 21], "center", 2, 24), "strip": {"top": 141, "tall": [12, 20], "wider": 8}},
            "card": large_card(),
        },
    })
    return marks


def stand_marks() -> dict:
    """The pack's, but for the left-hand page: six places, and what is done
    with the whole outfit."""
    marks = pack_marks()
    for name in ("tabs", "purse", "level", "attack", "armor", "stats", "load"):
        del marks[name]
    rows = [42, 75, 109, 142]
    marks.update({
        "title": words(19, 19, 186, [30, 26, 22]),
        "places": {slot: [28 if i < 4 else 197, rows[i % 4 + (1 if i > 3 else 0)]] for i, slot in enumerate(("head", "body", "hands", "feet", "weapon", "offhand"))},
        "head": words(222, 19, 184, [20, 18]),
        "whole": {"top": 176, "tall": 17, "words": words(0, 184.4, 120, [20, 18, 16]), "pad": 6, "apart": 6, "middle": 112, "room": 194},
    })
    marks["large"]["head"] = words(222, 19, 184, [25, 22, 20])
    marks["large"]["whole"] = {"words": words(0, 184.4, 140, [25, 22, 20, 18])}
    return marks


def shop_marks() -> dict:
    marks = common_marks()
    marks["card"]["sell"] = {"lines": 2, "after": words(285, 186.4, 116, 18), "picker": words(285, 199, 60, 21), "keys": 193, "apart": 3}
    good = {"box": [-23, -20, 46, 41], "icon": 16, "pile": [3, -7], "sketch": -17, "least": 20, "edge": 26,
            "tag": {"gap": 1, "top": -11, "paper": [11, 6], "picture": 8, "coin": [5, 4], "words": words(9, 4.6, 30, 18), "plain": 4},
            "name": words(0.5, 10.4, 37, 16, "center", 2, 18), "strip": {"top": 6, "tall": [10, 16], "wider": 8}, "sign": [-3, 21]}
    marks.update({
        "title": words(19, 19, 108, [30, 26, 22]), "face": [136, 12, 64, 64], "bubble": {"box": [18, 27, 108, 28], "words": words(23, 34, 98, 18, "left", 5, 21), "pad": 11, "least": 2},
        "gold": words(60, 68.6, 66, 30), "yours": {"words": words(406, 21, 60, 26, "right"), "satchel": [-20, 4], "most_tabs": 3},
        "head": {"words": words(222, 37, 150, 16), "pays": words(394, 37, 60, 16, "right"), "coin": [401, 37]},
        "shelves": {"columns": [42, 88, 135, 182], "boards": SHELVES, "goods": 10, "good": good, "pips": {"middle": [111, 205], "step": 7}},
        "bench": {"takes": [[x, SHELVES[0]] for x in (47, 111, 175)], "plus": [[79, SHELVES[0] - 9], [143, SHELVES[0] - 9]], "makes": [[111, SHELVES[1]], [172, SHELVES[1]]]},
        "list": {"at": [219, 43], "step": 17, "rows": 6, "wide": 190, "icon": [11, 8], "name": words(22, 8.4, 94, 19), "name_free": words(22, 8.4, 120, 19), "many": words(24, 8.4, 14, 18), "tag": words(159, 8.4, 60, 17, "right"), "alone": 0, "can": [180, 8],
                 "worth": words(186, 8.4, 28, 19, "right"), "rule": [3, 16]},
        "large": {
            "shelves": {"columns": [50, 111, 172], "boards": SHELVES, "goods": 8, "good": dict(good, box=[-30, -20, 60, 41], edge=32, tag=dict(good["tag"], words=words(9, 4.6, 30, 24)), name=words(0.5, 10.8, 53, 22, "center", 2, 21), strip={"top": 6, "tall": [11, 18], "wider": 8}), "pips": {"middle": [111, 205], "step": 7}},
            "bubble": {"box": [18, 27, 108, 33], "words": words(23, 35, 98, [24, 22, 20, 18], "left", 4, 25), "pad": 11, "least": 2},
            "list": {"at": [219, 43], "step": 20, "rows": 5, "wide": 190, "icon": [11, 10], "name": words(22, 5.6, 120, [26, 23, 20]), "name_free": words(22, 5.6, 120, [26, 23, 20]), "many": words(24, 5.6, 14, 24), "tag": words(22, 14, 100, [23, 20, 17]), "alone": third(4.4), "can": [180, 10],
                     "worth": words(186, 10, 28, [26, 22], "right"), "rule": [3, 19]},
            "nothing": words(314, 130, 160, [26, 23, 20], "center", 2, 28),
            "card": dict(large_card(), sell={"lines": 1, "after": words(238, 184, 160, 24), "picker": words(238, 200, 70, 28), "keys": 194, "apart": 3}),
        },
    })
    return marks


WORDS_ABOUT = """A word's mark: the `box` Book.write fills (its top in thirds, a pixel of the canvas), its `size` on the canvas (a list: the first that fits), its `align`; \
with `lines`, as many at the most, `pitch` apart on the canvas (less the font's own height, the Label's line_spacing), and past them the card pages; without, one line. An `icon` is 16 by 16 round its mark. What stands in a tab or a row is counted from its corner (`at`). \
tabs.`icon`, `count`: by the count's digits, none, one or two; `on`: how much higher the chosen tab's words and icon stand. list.`name`: beside a mark or a note, `name_free` without; `many` 2 \
past its end; `alone`: how far down the name stands in a row without its line or note; `can`: the tick of what can be made. card.`long`: how far a name on two lines (`name_long`) pushes the line \
and the words down, for a line less of them; `to`: from a number's end to the arrow, and its height; `then`: from the same end to what the number becomes; `gap`: to the next number; `key`: E's, so \
far left of the button's words; `touch`: a finger's box round both (round the other keys, 3 on each side). A `strip` is label or label_on, so much `wider` than its words, `tall` with one line or two, its middle on theirs. shared/thread is shown from the chosen row's middle \
down. `large`: what changes with Large reading text (the card has no stamp then, nor card_line). """
ABOUT = {
    "pack": "The Pack (tools/pack_art.py). " + WORDS_ABOUT + """`purse.bag` and `card.coin`: so far left of their number's left end. `stats`' plus: 1.5 past its number. load.`run`: where the runner hangs \
with nothing and with a full load; `fullness`: up to which share satchel_1 to 4 hang, `satchel` under the runner; over it, beam_over, satchel_5 and the runner at `over`; under half a load the words go \
to the right (`_light`), clear of the satchel. list.`needs`: what a recipe takes, in the Craft tab. `over`: where what is carried off the list, or off the figure, may be let go.""",
    "stand": "An armour stand (tools/pack_art.py): the pack's marks but for the left-hand page. " + WORDS_ABOUT + """whole: \
what is done with the whole outfit, slips side by side round `middle`, `pad` each side of their words and `apart`, in no more than `room`.""",
    "jewels": "The jewel case (tools/pack_art.py): an armour stand's marks but for the left-hand page. " + WORDS_ABOUT + """places: \
each jewel's middle, then its cushion [x, y, wide, tall].""",
    "shop": "The Shop (tools/pack_art.py). " + WORDS_ABOUT + """card.`sell`: how many: an arrow's key, the `picker`'s words, the other key, `apart`, and on the words' last line what the purse holds `after`. \
shelves: `goods` things to a page, a row of `columns` on each of the `boards`, and the cat in the last places. good: counted from the middle of its board's top. Its icon's lowest pixel stands on the board, whatever its height \
(`pile`: a second one behind, for loaves and such; drawn on sketch, the icon's top is at `sketch`); after a `gap` comes the tag's paper, `paper` wider than its words (with a coin, without), its picture \
`picture` wider still; icon and paper are centred together, never left of `least`. In the tag, from its mark: the coin, the words, or `plain` without a coin. `sign`: from the strip's left end. \
shop/thread_N is shown from the loop's right side, `edge`. A name is cut with an ellipsis past its two lines; the card says it whole. bench: what a craft `takes` stands where the goods of the first board \
would, what it `makes` on the second, lit. bubble: its picture is `pad` and its lines tall, `least` lines at the least, the words in their middle.""",
}


def write(page: str, marks: dict) -> None:
    """The page's json, once what it counts on is checked."""
    for name, (wide, tall, count) in STRIPS.items():
        assert Image.open(os.path.join(OUT, name)).size == (wide * count, tall), name
    for name, (left, top, right, bottom) in SLICES.items():
        wide, tall = Image.open(os.path.join(OUT, name)).size
        assert left + right < wide and top + bottom < tall, name + ": nothing left to stretch"
    for listed in (marks["list"], marks["large"]["list"]):
        assert listed["at"][1] + listed["step"] * listed["rows"] <= CARD[1] - 2, "the list runs under the card"
    book = {"about": ABOUT[page], "scale": 3, "page": [427, 240], "places": PLACES, "stamps": STAMPS, "strips": STRIPS, "slices": SLICES, "marks": marks}
    with open(os.path.join(OUT, page + ".json"), "w", encoding="utf-8") as out:
        json.dump(book, out, indent=1)
        out.write("\n")


def main() -> None:
    for page, paint, marks in (("pack", pack, pack_marks), ("stand", stand, stand_marks), ("jewels", jewels, jewel_marks), ("shop", shop, shop_marks)):
        for kept in (PLACES, STAMPS, STRIPS, SLICES):
            kept.clear()
        shared()
        paint()
        write(page, marks())


if __name__ == "__main__":
    if len(sys.argv) > 1:
        OUT = sys.argv[1]
    main()
