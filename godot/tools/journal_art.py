#!/usr/bin/env python3
"""The courier's field book, the pages of the round: every layer the Journal,
Maren's letters and the rise in rank are made of, drawn in code. Our own art,
CC0 like the rest of the repo's code, by the hand that drew the map and the
book (journal_kit.py: the page, the washes, the pen; map_ink.py: the map's stamps).

One pixel here is three on the canvas, on a page of 427 by 240. Each layer is
a PNG cropped to what is drawn on it; journal.json, letters.json and
rankup.json say where it lies: "places" the top left corner of what has one
place, "stamps" the pixel of what is stamped on a mark that stands on the mark,
"strips" the size and number of the frames side by side in a picture, "slices"
the borders [left, top, right, bottom] that keep their size when a piece is
stretched (the rest is tiled), "marks" the boxes [x, y, w, h] and middles
[x, y] the game writes and stamps on.

Run from godot/: python3 tools/journal_art.py OUT (needs Pillow).
"""
import json
import math
import os
import random
import re
import sys

from journal_kit import *

BRASS4 = BRASS + [hx("5e3b1d")]
LETTERS.update({"a": hx("e8a05c"), "A": hx("c4702f"), "e": hx("8a451c")})  # the squirrel
RED = [hx(c) for c in ("dd7150", "b6432b", "832a1e", "561911")]
LINEN = [hx(c) for c in ("f1dfae", "dcc391", "b99a62", "8d6a3f")]
PAGE = [hx(c) for c in ("fffaea", "f3e2b8", "d8bd84", "a8854e")]
WOOD = [hx(c) for c in ("d9a86a", "a8733e", "754b26", "4c2f17")]
STEEL = [hx(c) for c in ("f4f3ec", "c3c4cc", "8f93a6", "5d6278")]
LEATHER = [hx(c) for c in ("c9925a", "966238", "6a4024", "452714")]
SEA = hx("3f5f7c")
ROCK = [hx(c) for c in ("ecdabb", "c9ab82", "93734f", "5e4530")]
GRASS = [hx(c) for c in ("c3d27c", "9ab35c", "6d8a48", "466236")]
ROOF = [hx(c) for c in ("e58a62", "bf5434", "8a3322", "5c1f16")]
THATCH = [hx(c) for c in ("f6dc8a", "d9a95a", "a87a3a", "754f24")]
WALL = [hx(c) for c in ("fffaea", "f0dfba", "cfb488", "a08660")]
OLD = [hx(c) for c in ("fdf3d4", "f3e0b0", "dcc083", "b8945a")]
SUN = [hx(c) for c in ("fff0b8", "f6cf6e", "e0a545", "a8702a")]
MX, MY = 213, 58  # the hero's middle as they rise: over the fold, where a pop-up stands

BOW = """
.KKK...KKK.
KRrRK.KrRRK
KRKRRKRRKRK
KRRRRrRRRRK
.KKKRRRKKK.
..KRRKRRK..
.KRRK.KRRK.
.KRK...KRK.
.KK.....KK.
"""
COIN = """
..KKK..
.KWYyK.
KWYzYyK
KYYzYyK
KYYzyyK
.KyyyK.
..KKK..
"""
HOUSE = """
.....K.....
....KKK.K..
...KKKKKK..
..KKKKKKK..
.KKKKKKKKK.
KKKKKKKKKKK
..KK...KK..
..KK...KK..
..KK...KK..
"""
FISH = """
....KKKK....K
..KKKKKKK..KK
.KK.KKKKKKKKK
KKKKKKKKKKKKK
.KKKKKKKKK.KK
..KKKKKKK..KK
....KKKK....K
"""
PICK = """
..KKKKK..
KKK.K.KKK
KK..K..KK
K...K...K
....K....
....K....
....K....
....K....
"""
DRAGON = """
................KK............
..............KKrRK...........
.............KrrRRRKK.........
......K.K...KrRRKRRRRKK.......
.....KYKYK.KrRRKRRRKRRRKK.....
....KRRRRKKrRRKRRRKRRRRRRK....
...KrRRRRRKRRRKRRRKRRRRRRqK...
..KrRRRRRRKRRRRKRRRKRRRRRqqK..
.KRRRKKRRRKRRRRRRRRRRRRRRRqK..
KKRRRRRRRRRKRRRRRRRRRRRRRRqqK.
KRRRRRRRRRRKKRRRRRqqqqRRRRRqK.
KKRRRRRRqqKKKKRRRKKKKKKRRRRqK.
..KKKKKKKKRRRKKKK.....KRRRqqK.
.........KKKK.........KRRRqK..
.....................KRRRqK...
....................KRRqqK....
...................KRRqKK.....
...................KRRqK......
....................KRRqKK....
.....................KKRRrK...
.......................KKK....
"""
ZED = "KKKK\n...K\n..K.\n.K..\nKKKK"
GOAL = "...K...\n..KYK..\n.KWYyK.\nKYYyyzK\n.KyyzK.\n..KzK..\n...K..."
POST = """
KKKKKKKKKKK
KWWWWWWWWWK
KWwWWWWWwWK
KWWwWWWwWWK
KWWWwRwWWWK
KWWWRRRWWWK
KWWWWWWWWwK
KKKKKKKKKKK
"""
SQUIRREL = """
...........KKKKK...
..........KaaaaaK..
..K.K....KaaAAAAaK.
.KaKaK..KaaAAAAAAK.
.KaaaaK.KaAAKKAAAK.
KaaKaaaKKAAK..KAAK.
KKaaaaaAKKK...KAAK.
.KWaaaaAAKK..KAAeK.
..KWWaaaAAAKKAAeK..
.KKWWWaaaAAAAAAeK..
KaaaKWWaaAAAAAeK...
.KKKKWWaaaAAAAeK...
....KWWaaaAAAeK....
....KWaaaAAAeeK....
...KaaaaKKAAeKK....
...KKKKKKKKKKKK....
"""
THREE = """
..KKKKKK..
.KKKKKKKK.
KKK...KKKK
.......KKK
......KKKK
..KKKKKK..
..KKKKKK..
......KKKK
.......KKK
KKK...KKKK
.KKKKKKKK.
..KKKKKK..
"""


def lay(img, art, x, y):
    img.paste(art.convert("RGB"), (round(x), round(y)), art.getchannel("A").point(lambda v: 255 if v > 90 else 0))


def tinted(art, tint):
    """A stamp of the map, its whites washed."""
    out = art.copy()
    px = out.load()
    for y in range(out.height):
        for x in range(out.width):
            r, g, b, a = px[x, y]
            if a and min(r, g, b) > 120 and max(r, g, b) - min(r, g, b) < 60:
                px[x, y] = tuple(v * w // 255 for v, w in zip((r, g, b), tint)) + (a,)
    return out


def thread(img, pts, n=20):
    """The red thread, over its own shadow."""
    stroke(img, [(x + 1, y + 2) for x, y in pts], hx("c4a26c"), n=n)
    stroke(img, pts, LAMP, n=n)


def paper(img, x0, y0, x1, y1, seed=7, torn=False):
    """A clean slip laid on the page."""
    m = blank()
    ImageDraw.Draw(m).rectangle([x0, y0, x1, y1], fill=255)
    if torn:
        rnd, px = random.Random(seed), m.load()
        for x in range(x0, x1 + 1):
            for k in range(rnd.choice((0, 0, 1, 1, 2))):
                px[x, y1 - k] = 0
    put(img, shift(m, 2, 2), hx("b99a62"))
    put(img, shift(m, 1, 1), hx("8d6a3f"))
    put(img, m, hx("fbf3da"))
    put(img, AND(m, over(noise(20, seed), 150)), hx("f8edcc"))
    put(img, SUB(m, shrink(m)), hx("c9ab74"))
    return m


def corners(img, x0, y0, x1, y1, which="abcd", n=11):
    for k, cx, cy, sx, sy in (("a", x0, y0, 1, 1), ("b", x1, y0, -1, 1), ("c", x0, y1, 1, -1), ("d", x1, y1, -1, -1)):
        if k in which:
            tri = poly([(cx - sx * 2, cy - sy * 2), (cx + sx * n, cy - sy * 2), (cx - sx * 2, cy + sy * n)])
            put(img, shift(tri, 1, 1), hx("a88656"))
            pen(img, tri, hx("5e3b1d"))
            cel(img, tri, [hx("d0a468"), hx("b98a50"), hx("9a6e3c"), hx("7c5630")], 2)


def card(img, x0, y0, x1, y1, which="bcd", seed=7):
    m = blank()
    d = ImageDraw.Draw(img)
    ImageDraw.Draw(m).rectangle([x0, y0, x1, y1], fill=255)
    put(img, shift(m, 2, 2), hx("a88656"))
    put(img, shift(m, 1, 1), hx("8d6a3f"))
    put(img, m, hx("fbf3da"))
    put(img, AND(m, over(noise(20, seed), 150)), hx("f8edcc"))
    d.rectangle([x0, y0, x1, y1], outline=hx("9a7a4a"))
    d.rectangle([x0 + 3, y0 + 3, x1 - 3, y1 - 3], outline=hx("d8c08c"))
    corners(img, x0, y0, x1, y1, which)


def wax(img, x, y):
    """Maren's seal, whole: nobody has read this one."""
    m = OR(OR(disc(x, y, 5.7), disc(x - 3.4, y + 2.6, 3.6)), OR(disc(x + 3, y + 3.2, 3.4), disc(x + 3.4, y - 2.8, 3.2)))
    put(img, shift(grow(m), 1, 1), hx("b99a62"))
    part(img, m, [hx("e2734f"), LAMP, hx("8a2816"), hx("641a10")], 2, hx("4a160e"))
    dots(img, ring(x, y, 4.2), hx("8a2816"))
    m_ = ["K...K", "KK.KK", "K.K.K", "K...K"]
    for dy, tone in ((1, hx("7c2414")), (0, hx("f0906c"))):
        dots(img, [(round(x) - 2 + i, round(y) - 2 + j + dy) for j, row in enumerate(m_) for i, k in enumerate(row) if k == "K"], tone)


def coin(img, x, y):
    lay(img, sprite(COIN), round(x) - 4, round(y) - 4)


def tick(img, x, y, c=GAIN):
    for dx in (0, 1):
        stroke(img, [(x + dx, y), (x + 2 + dx, y + 2), (x + 7 + dx, y - 4)], c)


def postmark(img, x, y, emblem, ink=LAMP, r=12, k=0.72, seed=9, clear=None):
    """A place's mark, struck a little dry."""
    m = blank()
    for rr in (r, r + 0.8) + ((r - 2.6,) if r > 10.5 else ()):
        dots(m, ring(x, y, rr), 255)
    rows = emblem.strip("\n").split("\n")
    w, h = max(map(len, rows)), len(rows)
    for yy, row in enumerate(rows):
        for xx, c in enumerate(row):
            if c != ".":
                m.putpixel((round(x - w / 2) + xx, round(y - h / 2) + yy), 255)
    if clear is not None:
        wash(img, disc(x, y, r + 1), hx("f8edcc"), 0.62)
    # The rings wear, the emblem always takes.
    wash(img, AND(m, OR(over(noise(2.6, seed), 34), disc(x, y, 7))), ink, k)


def house(img, x, y, w, h, roof, rise=9, lit=True):
    """A timbered house, its foot's middle at x, y."""
    body = poly([(x - w / 2, y - h), (x + w / 2, y - h), (x + w / 2, y), (x - w / 2, y)])
    part(img, body, WALL, 3, INK, True)
    for dx in (-w / 2 + 1, w / 2 - 1):
        stroke(img, [(x + dx, y - h), (x + dx, y - 1)], WOOD[2])
    stroke(img, [(x - w / 2, y - h / 2), (x + w / 2, y - h / 2)], WOOD[2])
    d = ImageDraw.Draw(img)
    d.rectangle([x - 2, y - 6, x + 1, y], fill=WOOD[3])
    for dx in (-w / 2 + 4, w / 2 - 6):
        d.rectangle([round(x + dx), y - h + 2, round(x + dx) + 2, y - h + 4], fill=hx("f6dc8a") if lit else hx("5a4630"), outline=INK)
    top = poly([(x - w / 2 - 3, y - h + 1), (x - w / 2 + 2, y - h - rise), (x + w / 2 - 2, y - h - rise), (x + w / 2 + 3, y - h + 1)])
    part(img, top, roof, 2, INK, True)
    for k in range(3, rise, 3):
        stroke(img, [(x - w / 2 + 1, y - h - rise + k), (x + w / 2 - 1, y - h - rise + k)], roof[2], 1, 3)


def pixelheim(img):
    """Where the round begins: rising again out of its ashes."""
    wash(img, AND(blob([(20, 203), (28, 184), (48, 174), (76, 178), (94, 194), (88, 208), (50, 210), (24, 209)]), over(noise(9, 21), 78)), hx("aec27c"), 0.8)
    house(img, 45, 197, 19, 11, THATCH)
    house(img, 70, 202, 21, 12, ROOF)
    # Bram's crew has not finished this roof.
    for dx in (0, 5):
        stroke(img, [(80 + dx, 206), (72 + dx, 181)], WOOD[3])
        stroke(img, [(81 + dx, 206), (73 + dx, 181)], WOOD[0])
    for k in range(6):
        stroke(img, [(80 - k * 1.3, 203 - k * 4), (85 - k * 1.3, 203 - k * 4)], WOOD[2])


def saltmere(img):
    """The harbour under its light."""
    sea = AND(blob([(112, 206), (122, 194), (146, 190), (176, 192), (206, 184), (212, 196), (211, 210), (150, 211), (118, 211)]), over(noise(10, 51), 40))
    wash(img, sea, hx("7fb0b8"), 0.85)
    wash(img, AND(sea, over(noise(7, 52), 138)), hx("5f93a6"), 0.7)
    for i in range(16):
        rnd = random.Random(i * 7)
        x, y = rnd.randrange(120, 200), rnd.randrange(194, 208)
        stroke(img, [(x, y), (x + 2, y - 1), (x + 5, y)], hx("d9ebe6") if i % 2 else SEA)
    cliff = blob([(170, 200), (170, 188), (176, 180), (190, 177), (208, 178), (213, 186), (212, 203), (192, 205)], 6)
    part(img, cliff, ROCK, 4, INK, True)
    wash(img, AND(cliff, poly([(166, 174), (214, 174), (214, 184), (168, 186)])), hx("9ab35c"), 0.9)
    stroke(img, [(180, 192), (184, 198), (183, 203)], ROCK[3])
    stroke(img, [(198, 190), (201, 197)], ROCK[3])
    put(img, disc(192.5, 156, 10), hx("fbe9ae"))
    tower = poly([(187, 181), (189, 161), (196, 161), (198, 181)])
    part(img, tower, [hx("fffdf2"), hx("f4ead2"), hx("d3bf98"), hx("a08660")], 3, INK, True)
    for y0, y1 in ((165, 169), (174, 178)):
        put(img, AND(tower, poly([(180, y0), (204, y0 + 1), (204, y1 + 1), (180, y1)])), ROOF[1])
        put(img, AND(AND(tower, poly([(194, y0), (204, y0 + 1), (204, y1 + 1), (194, y1)])), tower), ROOF[2])
    lamp = poly([(189, 155), (196, 155), (196, 161), (189, 161)])
    part(img, lamp, [hx("fffdf0"), hx("ffe89a"), hx("eebb52"), hx("b97a24")], 2)
    part(img, poly([(187, 155), (192, 150), (193, 150), (198, 155)]), ROOF, 2)
    lay(img, map_ink.drawn(map_ink.SHIPS[0]), 146, 186)


def hill(img, x, y, home=False):
    """The mine's mouth, `x, y` its sill; somebody at `home` in it till the chapter is done."""
    rock = blob([(x - 46, y + 3), (x - 45, y - 14), (x - 36, y - 26), (x - 27, y - 34), (x - 16, y - 45), (x - 2, y - 49), (x + 12, y - 46),
                 (x + 22, y - 37), (x + 34, y - 30), (x + 42, y - 16), (x + 46, y + 3), (x, y + 6)], 7)
    part(img, rock, ROCK, 6, INK, True)
    inside = shrink(rock, 2)
    turf = AND(SUB(rock, shift(rock, 1, 7)), over(noise(4, 64), 60))
    put(img, AND(turf, shrink(rock)), GRASS[1])
    put(img, AND(SUB(rock, shift(rock, 1, 4)), AND(over(noise(3, 65), 118), shrink(rock))), GRASS[0])
    for pts in ([(-36, -18), (-32, -10), (-34, -3)], [(-24, -30), (-20, -22), (-22, -15)], [(26, -28), (30, -18), (28, -8)], [(37, -14), (38, -5)], [(6, -45), (11, -39)]):
        stroke(img, [(x + a, y + b) for a, b in pts], ROCK[3])
        stroke(img, [(x + a - 1, y + b) for a, b in pts], ROCK[0], 2, 5)
    hatch(img, AND(SUB(rock, shift(rock, -12, -6)), inside), ROCK[3], 4)
    for dx, dy in ((-40, 0), (40, 1), (33, -31), (-30, -34)):
        lay(img, tinted(map_ink.drawn(map_ink.PINES[(dx + dy) % 3]), hx("a9c983")), x + dx - 3, y + dy - 10)
    # The adit: black, or lit once it is safe.
    mouth = poly([(x - 17, y + 2), (x - 17, y - 22), (x - 12, y - 29), (x + 12, y - 29), (x + 17, y - 22), (x + 17, y + 2)])
    put(img, grow(mouth), INK)
    put(img, mouth, hx("170d08"))
    put(img, AND(mouth, poly([(x - 17, y + 2), (x - 17, y - 24), (x - 13, y - 20), (x - 11, y + 2)])), hx("5a3a20"))
    put(img, AND(mouth, poly([(x + 17, y + 2), (x + 17, y - 24), (x + 14, y - 20), (x + 13, y + 2)])), hx("35210f"))
    if home:
        back = OR(blob([(x - 9, y - 1), (x - 9, y - 9), (x - 6, y - 17), (x, y - 20), (x + 6, y - 17), (x + 9, y - 9), (x + 9, y - 1)]), poly([(x - 8, y - 14), (x - 11, y - 23), (x - 4, y - 18)]))
        back = AND(OR(back, poly([(x + 8, y - 14), (x + 11, y - 23), (x + 4, y - 18)])), mouth)
        put(img, back, hx("3a2016"))
        put(img, SUB(back, shift(back, 1, 1)), hx("6a3820"))
        for side in (-1, 1):
            eye = poly([(x + side * 1.6, y - 11), (x + side * 7, y - 14), (x + side * 6, y - 10), (x + side * 2.4, y - 9)])
            put(img, eye, hx("ffcf4a"))
            put(img, AND(eye, disc(x + side * 4, y - 11, 1.2)), hx("c23b18"))
        # What it sits on, and will not give up.
        ingot = poly([(x - 7, y + 1), (x - 5, y - 4), (x + 5, y - 4), (x + 7, y + 1)])
        part(img, ingot, [hx("9aa0b8"), hx("5a6078"), hx("343a50"), hx("1f2638")], 1, hx("0d0703"))
        dots(img, [(x - 4 + i * 2, y - 2) for i in range(5)], hx("ffe7a0"))
    else:
        put(img, AND(disc(x, y - 6, 12, 14), mouth), hx("6a3f1c"))
        put(img, AND(disc(x, y - 6, 8, 10), mouth), hx("b9782f"))
        part(img, poly([(x - 2, y - 11), (x + 2, y - 11), (x + 3, y - 4), (x - 3, y - 4)]), [hx("fffdf0"), hx("ffe07a"), hx("eebb52"), hx("b97a24")], 1)
    # Its timbers, its lamp.
    for side in (-1, 1):
        post = poly([(x + side * 17, y + 3), (x + side * 16, y - 27), (x + side * 21, y - 27), (x + side * 23, y + 3)])
        part(img, post, WOOD, 2, INK, True)
        stroke(img, [(x + side * 19, y - 24), (x + side * 20, y)], WOOD[2], 2, 5)
    beam = poly([(x - 25, y - 33), (x + 25, y - 34), (x + 26, y - 27), (x - 24, y - 26)])
    part(img, beam, WOOD, 2, INK, True)
    stroke(img, [(x - 20, y - 30), (x + 20, y - 31)], WOOD[2], 3, 9)
    for dx in (-19, 19):
        put(img, disc(x + dx, y - 30, 1.2), INK)
    put(img, disc(x - 28, y - 18, 7), hx("fbe6a0"))
    stroke(img, [(x - 24, y - 27), (x - 28, y - 25), (x - 28, y - 22)], INK)
    part(img, poly([(x - 30, y - 21), (x - 26, y - 21), (x - 25, y - 15), (x - 31, y - 15)]), [hx("fffdf0"), hx("ffe07a"), hx("eebb52"), hx("b97a24")], 1)
    # The rails, and a cart somebody left in a hurry.
    for a, b in ((-7, -14), (7, 12)):
        stroke(img, [(x + a, y + 2), (x + b, y + 11)], INK)
        stroke(img, [(x + a + 1, y + 2), (x + b + 1, y + 11)], STEEL[2])
    for k in range(3):
        stroke(img, [(x - 10 - k * 2, y + 4 + k * 3), (x + 10 + k * 1.6, y + 4 + k * 3)], WOOD[3])


def cart(img, x, y):
    for dx in (-5, 5):
        part(img, disc(x + dx, y + 1, 2.6), STEEL, 1)
    ore = OR(OR(disc(x - 4, y - 9, 3.4), disc(x + 1, y - 11, 4)), disc(x + 6, y - 9, 3))
    part(img, ore, [hx("8d94ac"), hx("4a5068"), hx("2c3044"), hx("1a1c2a")], 2)
    part(img, poly([(x - 10, y - 9), (x + 11, y - 9), (x + 8, y), (x - 7, y)]), [hx("d08a5a"), hx("9c5a38"), hx("6c3822"), hx("46210f")], 2, INK, True)
    stroke(img, [(x - 8, y - 5), (x + 9, y - 5)], hx("46210f"))


def road(img, pts, walked):
    """The map's road: made up where it's walked, two lines of pencil past it."""
    lane = limb([(x, y, 2.2) for x, y in pts], 24)
    edge = SUB(grow(lane), lane)
    if walked:
        put(img, shift(grow(lane), 0, 1), hx("b99a62"))
        put(img, AND(edge, over(noise(3, 31), 50)), INK)
        put(img, lane, hx("fbeecb"))
        stroke(img, pts, LAMP, 3, 3, n=20)
    else:
        put(img, lane, hx("f6e8c3"))
        put(img, AND(edge, over(noise(3, 32), 66)), hx("bda47a"))
        stroke(img, pts, PENCIL_LT, 5, 2, n=20)


def sketch(img, art, x, y, dark=(132, 104, 63), pale=PENCIL_LT):
    """A place not reached: the map's stamp as it was before the ink."""
    m = Image.new("L", (W, H), 0)
    m.paste(art.getchannel("A").point(lambda v: 255 if v > 90 else 0), (x, y))
    wash(img, m, hx("f8ebc8"), 0.92)
    lay(img, pencilled(art, dark, pale), x, y)


def loop(img, x, y, w):
    """The red pen, once round what is chosen."""
    cx, rx, ry = x + w / 2, w / 2 + 1.5, 6.6
    pts = []
    for i in range(0, 392, 4):
        a = math.radians(i - 100)
        c, s_ = math.cos(a), math.sin(a)
        grow_ = 1 + i / 392 * 0.05
        pts.append((cx + rx * grow_ * math.copysign(abs(c) ** 0.62, c), y + 0.4 + ry * (grow_ + i / 392 * 0.12) * math.copysign(abs(s_) ** 0.8, s_)))
    stroke(img, pts, LAMP, n=2)


def waves(img, x, y, ink, w=26):
    """The post's own cancelling, over the stamp."""
    m = blank()
    for k in range(4):
        stroke(m, [(x + i, y + k * 3 + (1 if (i // 3) % 2 else 0)) for i in range(0, w, 3)], 255)
    wash(img, AND(m, over(noise(2.2, 17), 60)), ink, 0.8)


def tin(img, y):
    """The box from under the hearthstone, black with soot."""
    x0, x1 = 18, 201
    back = blank()
    ImageDraw.Draw(back).rounded_rectangle([x0, y, x1, 208], 5, fill=255)
    put(img, shift(grow(back), 2, 3), hx("a88656"))
    pen(img, back, hx("120c10"))
    put(img, shift(grow(back), 1, 1), hx("120c10"))
    cel(img, back, [hx("8f8580"), hx("5d5558"), hx("45404a"), hx("2b2530")], 3)
    # The fire took it from below: soot, thicker as it goes down.
    rnd = random.Random(4)
    broad, fine, px, mp = noise(17, 91).load(), noise(5, 92).load(), img.load(), shrink(back).load()
    for yy in range(y, 209):
        for x in range(x0, x1 + 1):
            if mp[x, yy]:
                deep = (yy - y - 6) / 34 + (broad[x, yy] - 128) / 210 + (fine[x, yy] - 128) / 620
                if deep > 0.42:
                    px[x, yy] = hx("4d464e") if deep < 0.68 else hx("3a343e") if deep < 0.98 else hx("28222c")
    for rx, ry, r in ((34, 178, 3), (39, 181, 2), (181, 174, 3), (186, 176, 2), (52, 172, 1.4), (171, 196, 1.6)):
        put(img, disc(rx, ry, r), hx("7c4a34"))
        put(img, disc(rx - 0.6, ry - 0.6, r * 0.5), hx("9a6244"))
    rim = poly([(x0 - 2, y - 1), (x1 + 2, y - 1), (x1 + 2, y + 4), (x0 - 2, y + 4)])
    part(img, rim, [hx("b8ada4"), hx("7c7276"), hx("4e4852"), hx("2b2530")], 1, hx("120c10"))
    stroke(img, [(x0, y), (x1, y)], hx("ddd2c6"))
    # What it held before: its own picture, one end gone in the fire.
    cx = (x0 + x1) // 2
    plate = disc(cx, y + 24, 44, 14)
    pen(img, plate, hx("120c10"))
    cel(img, plate, [hx("e8bc58"), hx("a87a2c"), hx("7a5820"), hx("4a3616")], 1)
    face_ = shrink(plate, 3)
    pen(img, face_, hx("5e4418"))
    put(img, face_, hx("a8402c"))
    put(img, SUB(face_, shift(face_, -3, -2)), hx("7e2c20"))
    burnt = AND(plate, over(shift(noise(9, 98), 0, 0), 118))
    burnt = AND(burnt, OR(disc(cx + 40, y + 36, 24, 16), disc(cx - 42, y + 38, 14, 10)))
    put(img, burnt, hx("26202a"))
    for sx in (x0 + 7, x1 - 7):
        for yy in (y + 10, 202):
            put(img, disc(sx, yy, 1.6), hx("120c10"))
            img.putpixel((sx, yy), hx("b8ada4"))
    for k in range(60):
        x, yy = rnd.randrange(14, 206), rnd.randrange(207, 211)
        dots(img, [(x, yy), (x + 1, yy)], rnd.choice((hx("8a7c70"), hx("5d5558"), hx("b0a08c"))))


def sheet(img, x0, y0, x1, y1, seed):
    """Her letter: folded in four for fifty years, one corner singed."""
    rnd = random.Random(seed)
    edge = [(x0, y0), (x1, y0), (x1, y1 - 7), (x1 - 3, y1 - 5), (x1 - 3, y1 - 3), (x1 - 7, y1), (x0, y1)]
    m = poly(edge)
    put(img, shift(m, 2, 3), hx("b99a62"))
    put(img, shift(m, 1, 1), hx("8d6a3f"))
    put(img, m, hx("fcf2d2"))
    wash(img, AND(m, over(noise(24, seed), 140)), hx("f3e0b0"), 0.7)
    mx, my = (x0 + x1) // 2, (y0 + y1) // 2
    for a, b in (((x0, my), (x1, my)), ((mx, y0), (mx, y1))):
        stroke(img, [a, b], hx("e9d6a4"))
        stroke(img, [(a[0] + (a[0] == b[0]), a[1] + (a[1] == b[1])), (b[0] + (a[0] == b[0]), b[1] + (a[1] == b[1]))], hx("fffbea"))
    put(img, SUB(m, shrink(m)), hx("c9ab74"))
    for k, tone, amount in ((17, hx("d9b06a"), 0.5), (13.5, hx("a8713a"), 0.65), (10, hx("3a2414"), 1)):
        wash(img, AND(m, disc(x1 - 1, y1, k, k * 0.8)), tone, amount)
    return m


def rays(img, pages):
    """The light, over both pages and out onto the table, in flat steps."""
    cx, cy, n = MX, MY + 18, 22
    beams, broad = blank(), blank()
    for i in range(n):
        a = 2 * math.pi * (i + 0.5) / n
        for m, half in ((beams, 0.05), (broad, 0.1)):
            ImageDraw.Draw(m).polygon([(cx, cy)] + [(cx + 420 * math.cos(a + s * half), cy + 420 * math.sin(a + s * half)) for s in (-1, 1)], fill=255)
    wash(img, AND(pages, disc(cx, cy, 175, 118)), hx("fbe3a4"), 0.45)
    wash(img, AND(pages, disc(cx, cy, 132, 98)), hx("fdeebb"), 0.5)
    wash(img, AND(broad, pages), hx("f5c566"), 0.5)
    wash(img, AND(beams, pages), hx("fdf0c4"), 0.8)
    far = AND(pages, SUB(Image.new("L", (W, H), 255), disc(cx, cy, 175, 118)))
    wash(img, AND(far, SUB(broad, beams)), hx("d99a4a"), 0.3)
    out = Image.new("L", (W, H), 255)
    out = SUB(out, grow(pages, 9))
    wash(img, out, hx("e09a4c"), 0.1)
    wash(img, AND(broad, out), hx("f2b36a"), 0.14)
    wash(img, AND(beams, out), hx("ffd98a"), 0.16)
    desk_things(img)


def cutout(art, img, lift=(5, 4), rim=2, shade="c8a160"):
    """A piece cut out of white card and stood on the page: (its picture,
    where it is)."""
    m = Image.new("L", (W, H), 0)
    a, px = m.load(), art.load()
    for y in range(H):
        for x in range(W):
            if px[x, y] != (255, 0, 255):
                a[x, y] = 255
    # No holes the size of a pinprick in the card.
    border = shrink(grow(m, rim + 3), 3)
    put(img, shift(grow(border), *lift), hx(shade))
    put(img, shift(grow(border), max(1, lift[0] - 3), max(1, lift[1] - 2)), hx("a87c40"))
    put(img, grow(border), hx("6a4a22"))
    put(img, border, hx("fffaea"))
    put(img, SUB(border, shift(border, -1, -1)), hx("dcc391"))
    img.paste(art, (0, 0), m)
    return m


def sunburst(img, k=1.0):
    """The gold paper sun that stands up first, behind; `k`, how far."""
    cx, cy = MX, MY + 8
    def star(r0, r1, n=26, turn=0.0):
        return poly([(cx + (r1 if i % 2 else r0) * math.cos(math.pi * i / n + turn), cy + (r1 if i % 2 else r0) * math.sin(math.pi * i / n + turn)) for i in range(2 * n)])
    outer = star(60 * k, 73 * k)
    put(img, shift(grow(outer), 5, 5), hx("cda159"))
    part(img, outer, [hx("ffe7a0"), hx("f0b850"), hx("cc8a34"), hx("8a5a20")], 2, hx("6a4216"))
    inner = star(56 * k, 65 * k, 26, math.pi / 26)
    pen(img, inner, hx("a8702a"))
    cel(img, inner, SUN, 2)
    ground = disc(cx, cy, 54 * k)
    pen(img, ground, hx("8a5a20"))
    put(img, ground, hx("fbe3a4"))
    for r, c in ((46, "fcebb8"), (36, "fdf3cf"), (26, "fff9e2")):
        put(img, disc(cx, cy, r * k), hx(c))
    dots(img, ring(cx, cy, 50 * k), hx("c08a3e"), 5, 3)


class Layers:
    """What a function draws on a page, kept apart from the page: a PNG cropped
    to it, and its line in the page's json."""

    def __init__(self, out, page):
        self.out, self.page = out, page
        self.doc = {"scale": S, "page": [W, H], "places": {}, "stamps": {}, "strips": {}, "slices": {}, "marks": {}}

    def _cut(self, draw, under):
        img = under.copy()
        draw(img)
        r, g, b = ImageChops.difference(img, under).split()
        mask = OR(OR(r, g), b).point(lambda v: 255 if v else 0)
        px = mask.load()  # a pixel that came out the paper's own colour is still drawn
        for y in range(1, H - 1):
            for x in range(1, W - 1):
                if not px[x, y] and px[x - 1, y] and px[x + 1, y] and px[x, y - 1] and px[x, y + 1]:
                    px[x, y] = 255
        art = img.convert("RGBA")
        art.putalpha(mask)
        return art, mask.getbbox()

    def _save(self, name, art):
        path = os.path.join(self.out, name + ".png")
        os.makedirs(os.path.dirname(path), exist_ok=True)
        art.save(path, optimize=True)
        return name + ".png"

    def lay(self, name, draw, under=None, slices=None):
        """A layer with one place on the page."""
        art, box = self._cut(draw, under or CLEAN)
        key = self._save(name, art.crop(box))
        self.doc["places"][key] = list(box[:2])
        if slices:
            self.doc["slices"][key] = slices
        return art

    def stamp(self, name, draw, at, slices=None):
        """A layer that is stamped: `at`, its pixel that stands on the mark."""
        art, box = self._cut(draw, FLAT)
        key = self._save(name, art.crop(box))
        self.doc["stamps"][key] = [round(at[0]) - box[0], round(at[1]) - box[1]]
        if slices:
            self.doc["slices"][key] = slices

    def strip(self, name, draws, at=None):
        """Frames side by side; stamped if `at`, else in its place."""
        cuts = [self._cut(d, FLAT if at else CLEAN) for d in draws]
        boxes = [b for _, b in cuts if b]
        box = (min(b[0] for b in boxes), min(b[1] for b in boxes), max(b[2] for b in boxes), max(b[3] for b in boxes))
        w, h = box[2] - box[0], box[3] - box[1]
        out = Image.new("RGBA", (w * len(cuts), h))
        for i, (art, _) in enumerate(cuts):
            out.paste(art.crop(box), (w * i, 0))
        key = self._save(name, out)
        self.doc["strips"][key] = [w, h, len(cuts)]
        if at:
            self.doc["stamps"][key] = [round(at[0]) - box[0], round(at[1]) - box[1]]
        else:
            self.doc["places"][key] = list(box[:2])

    def save(self, marks):
        self.doc["marks"] = marks
        with open(os.path.join(self.out, self.page + ".json"), "w") as f:
            f.write(re.sub(r"\[\s+([^\[\]{}]*?)\s+\]", lambda m: "[" + re.sub(r"\s*\n\s*", " ", m.group(1)) + "]", json.dumps(self.doc, indent=1, ensure_ascii=False)) + "\n")


def glyphs(img, rows, x, y, ink):
    """A little drawing in one ink, its middle at x, y."""
    rows = rows.strip("\n").split("\n")
    w = max(map(len, rows))
    dots(img, [(round(x - w / 2) + i, round(y - len(rows) / 2) + j) for j, row in enumerate(rows) for i, c in enumerate(row) if c != "."], ink)


# --- shared by the pages -----------------------------------------------------

def tab(img, x0, x1, foot, tones, edge):
    """A tab of the book: a ribbon hung over the head of the page."""
    m = poly([(x0, 4), (x1, 4), (x1, foot), (x1 - 9, foot - 3), (x0 + 9, foot - 3), (x0, foot)])
    put(img, shift(m, 2, 2), hx("b99a62"))
    part(img, m, tones, 1, edge)
    put(img, AND(m, poly([(x0, 4), (x1, 4), (x1, 6), (x0, 6)])), tones[2])
    ImageDraw.Draw(img).line([x0, 7, x1, 7], fill=tones[0])
    if tones is RED:  # beside a word in ink, the linen's stitches read as a colon
        for y in range(9, foot - 2, 2):
            for xx in (x0 + 2, x1 - 2):
                img.putpixel((xx, y), tones[0])


def frame(img, sky):
    """A portrait's card, its window at 40, 40 and empty: the face is the
    game's, 64 by 64, laid on this sky."""
    x, y = 40, 40
    m = poly([(x - 2, y - 2), (x + 65, y - 2), (x + 65, y + 65), (x - 2, y + 65)])
    put(img, shift(m, 2, 2), hx("a88656"))
    put(img, m, hx("8d6a3f"))
    put(img, shrink(m), hx("fffaea"))
    pic = poly([(x, y), (x + 63, y), (x + 63, y + 63), (x, y + 63)])
    put(img, pic, hx("ecd6a0"))
    wash(img, AND(disc(x + 31, y + 30, 29), pic), hx(sky), 0.6)
    wash(img, AND(disc(x + 31, y + 30, 23), pic), hx("fbe3a4"), 0.6)
    dots(img, [p for p in ring(x + 31, y + 30, 29) if x <= p[0] <= x + 63 and y <= p[1] <= y + 63], hx("c39a58"), 5, 2)


def postage(img, x, y, coin_=True):
    """A stamp: what a letter pays, the number written by the game."""
    w = h = 17
    m = poly([(x, y), (x + w, y), (x + w, y + h), (x, y + h)])
    px = m.load()
    for i in range(0, w + 1, 2):
        px[x + i, y] = px[x + i, y + h] = px[x, y + i] = px[x + w, y + i] = 0
    put(img, shift(m, 1, 1), hx("b99a62"))
    put(img, m, hx("fffdf2"))
    ImageDraw.Draw(img).rectangle([x + 2, y + 2, x + w - 2, y + h - 2], fill=hx("c9553a"), outline=hx("a33a22"))
    if coin_:
        coin(img, x + 9, y + 6)


def lit_row(img):
    m = blank()
    ImageDraw.Draw(m).rounded_rectangle([219, 53, 410, 67], 3, fill=255)
    wash(img, AND(m, over(noise(5, 88), 30)), hx("fff8e2"), 0.95)


def shared(page):
    """The pieces my pages have in common; each page's json has their lines."""
    page.stamp("shared/ribbon_tab", lambda i: tab(i, 40, 80, 17, LINEN, hx("7a5a34")), (40, 4), [10, 0, 12, 0])
    page.stamp("shared/ribbon_tab_open", lambda i: tab(i, 40, 80, 21, RED, INK), (40, 4), [10, 0, 12, 0])
    page.stamp("shared/slip", lambda i: paper(i, 40, 40, 110, 80, 7, True), (40, 40), [6, 6, 8, 8])
    page.stamp("shared/lit_row", lit_row, (219, 60))
    page.stamp("shared/pen_ring", lambda i: loop(i, 40, 60, 52), (40, 60), [27, 0, 27, 0])
    page.stamp("shared/heading_rule", lambda i: ImageDraw.Draw(i).line([40, 60, 71, 60], fill=hx("d2b987")), (40, 60), [1, 0, 1, 0])
    page.stamp("shared/tick", lambda i: tick(i, 40, 60), (40, 60))
    page.stamp("shared/more_below", lambda i: dots(i, [(38, 60), (39, 61), (40, 62), (41, 61), (42, 60)], FADED), (40, 61))
    page.stamp("shared/more_above", lambda i: dots(i, [(38, 62), (39, 61), (40, 60), (41, 61), (42, 62)], FADED), (40, 61))
    page.stamp("shared/bow", lambda i: lay(i, sprite(BOW), 40, 40), (46, 45))
    page.stamp("shared/frame", lambda i: frame(i, "f0c877"), (40, 40))
    page.stamp("shared/postage", lambda i: postage(i, 40, 40), (40, 40))


# --- the journal ---------------------------------------------------------------

STOPS = ("pixelheim", "saltmere", "blackiron", "greyhold", "frostgate", "mountain")
FIRM = (132, 104, 63)
TOWER = "..#.#.#.#..\n..#######..\n...#####...\n...#####...\n...##.##...\n...##.##...\n...#####...\n...#####...\n..#######..\n..###.###..\n..###.###.."
FLAKE = ".....#.....\n.#...#...#.\n..#..#..#..\n...#.#.#...\n....###....\n###########\n....###....\n...#.#.#...\n..#..#..#..\n.#...#...#.\n.....#....."
ANVIL = "......#....\n.....#.#...\n......#....\n##########.\n..########.\n....####...\n....####...\n...######..\n..########."
SIGN = ".....#.....\n.#######...\n.########..\n.#######...\n.....#.....\n...######..\n..#######..\n...######..\n.....#.....\n.....#.....\n....###...."
REED = "...#.......\n..###..#...\n..###.###..\n..###.###..\n...#..###..\n...#...#...\n#..#...#..#\n.#.#...#.#.\n..##...##..\n...#...#...\n##.##.##.##"
PINE = ".....#.....\n....###....\n...#####...\n....###....\n...#####...\n..#######..\n...#####...\n..#######..\n.#########.\n.....#.....\n....###...."
FAINT, BLUE, PLUM, OCHRE = hx("7d5f3e"), hx("2f5273"), hx("6e2d8c"), hx("8a6420")
# A place's postmark: its emblem and its ink (post.json's `book`).
POSTED = {"town": (HOUSE, LAMP), "saltmere": (FISH, BLUE), "overworld": (SIGN, OCHRE), "mirefen": (REED, PLUM), "deepwood": (PINE, hx("5e3b1d")),
          "blackiron": (PICK, INK), "greyhold": (TOWER, FAINT), "frostgate": (FLAKE, BLUE), "morvax_forge": (ANVIL, LAMP)}
# The reign's own (JournalReign), beside the places': struck small, one a line.
REIGN = {
    "crowned": (".....#.....\n#....#....#\n##..###..##\n###.###.###\n###########\n.#########.\n...........\n.#########.", LAMP),
    "court": ("..#.....#..\n..#######..\n..##...##..\n..##.#.##..\n..##...##..\n..#######..\n.#########.\n.#.......#.\n.#########.\n..##...##..\n..##...##..", PLUM),
    "camp": (".....###...\n.....####..\n.....#.....\n....###....\n...#####...\n...##.##...\n..###.###..\n..##...##..\n.###...###.\n###########", hx("5e3b1d")),
    "guard": ("###########\n#####.#####\n#####.#####\n#####.#####\n#.........#\n#####.#####\n#####.#####\n.####.####.\n.####.####.\n..###.###..\n....#.#....", BLUE),
    "work": (".########..\n##########.\n##########.\n.########..\n....##.....\n....##.....\n....##.....\n....##.....\n....##.....\n....##.....\n....##.....", OCHRE),
    "country": ("###########\n.#########.\n.##.#.#.##.\n.##.....##.\n.##.....##.\n.#########.\n.#########.\n.####.####.\n.###...###.\n.##.....##.", LAMP),
}
STRUCK = {"pixelheim": ("town", 26, 187, 0.9), "saltmere": ("saltmere", 195, 194, 0.95), "blackiron": ("blackiron", 111, 111, 0.85),
          "greyhold": ("greyhold", 181, 134, 0.9), "frostgate": ("frostgate", 70, 75, 0.9), "mountain": ("morvax_forge", 128, 77, 0.9)}
GLOW = {"pixelheim": (56, 191, 44, 24), "saltmere": (190, 172, 28, 34), "blackiron": (62, 124, 52, 36), "greyhold": (177, 102, 36, 26),
        "frostgate": (40, 80, 30, 24), "mountain": (172, 74, 42, 30)}
ROADS = [[(84, 207), (100, 209), (120, 207), (136, 200)], [(136, 200), (150, 188), (159, 177), (155, 166), (138, 160), (118, 158), (98, 156), (84, 155)],
         [(104, 153), (120, 149), (134, 138), (146, 124), (160, 118), (176, 120)], [(160, 112), (142, 100), (122, 93), (92, 91), (62, 93), (44, 91)],
         [(40, 64), (50, 54), (78, 49), (112, 50), (136, 58), (150, 72), (166, 78)]]
THREADS = {"pixelheim": [(62, 13), (54, 30), (16, 46), (15, 110), (15, 160), (24, 180), (36, 186)], "blackiron": [(62, 13), (54, 30), (15, 46), (15, 100), (22, 114), (37, 118)],
           "frostgate": [(62, 13), (54, 28), (24, 40), (17, 54), (20, 68), (28, 75)], "saltmere": [(206, 13), (211, 34), (210, 90), (211, 140), (206, 154), (197, 158)],
           "greyhold": [(206, 13), (211, 34), (210, 70), (208, 92), (198, 99)], "mountain": [(206, 13), (211, 28), (210, 54), (203, 70), (191, 77)]}
FLYING = """
...........KK............KK...
..........KrRK..........KrRK..
.........KrRRRK........KrRRK..
........KrRKRRRK......KrRRRK..
..KK....KRRKRRRRK....KrRKRK...
.KYRKK..KRK.KRKRRKKKKrRRKRK...
KRRKRRKKKRK.KRRKRRRRRRRRRK....
KRRRRRRRRRRKKRRRRRRRRRRRK.....
.KKKKRRRRRRRRRRRRRRRRRRRRKK...
.....KKRRRRRRRRRRRRRRqqRRRRKK.
.......KKqqqqRRRRqqqqKKKKKRRqK
.........KKKKKqqKKKKK.....KKK.
............KqK.KqK...........
............KKK.KKK...........
"""


def outline(stop):
    """A stop as it is painted: (its picture, where it lies)."""
    if stop == "greyhold":
        return map_ink.keep(), 156, 84
    if stop == "frostgate":
        return map_ink.dome(), 26, 66
    if stop == "mountain":
        return map_ink.peak(58, 32, 9), 143, 58
    return None


def around(img, stop, painted):
    """The pines a place stands among."""
    for i, x, y in {"frostgate": ((0, 17, 91), (1, 22, 94), (2, 52, 93)), "greyhold": ((0, 199, 118), (1, 149, 119))}.get(stop, ()):
        tree = map_ink.drawn(map_ink.PINES[i])
        if painted:
            lay(img, tinted(tree, hx("a9c983")), x, y - 11)
        else:
            sketch(img, tree, x, y - 11, PENCIL)


def painted(img, stop, home=False):
    if stop == "pixelheim":
        pixelheim(img)
    elif stop == "saltmere":
        saltmere(img)
    elif stop == "blackiron":
        hill(img, 62, 146, home)
        cart(img, 103, 153)
    else:
        lay(img, *outline(stop))
        around(img, stop, True)


def night(img):
    """Pixelheim on the Night of Bells: the one hour of the round that isn't day."""
    sky = AND(blob([(13, 192), (18, 176), (42, 170), (80, 170), (103, 178), (107, 198), (98, 211), (16, 211)]), PAGES)
    was = img.copy()
    pixelheim(img)
    r, g, b = ImageChops.difference(img, was).split()
    m, px = OR(sky, OR(OR(r, g), b).point(lambda v: 255 if v else 0)).load(), img.load()
    for y in range(H):
        for x in range(W):
            if m[x, y]:
                c = px[x, y]
                px[x, y] = tuple(int(v * k) for v, k in zip(c, (0.36, 0.43, 0.68)))
    for x, y in ((39, 188), (49, 188), (63, 192), (74, 192)):  # somebody is up, everywhere
        ImageDraw.Draw(img).rectangle([x, y, x + 2, y + 2], fill=hx("ffdf8a"))
    dots(img, [(24, 178), (31, 173), (55, 173), (88, 174), (98, 184), (17, 190), (95, 176)], hx("ffe89a"))


def lanterns(img):
    """The five on the square, lit."""
    for x, y in ((29, 205), (40, 208), (56, 209), (84, 208), (92, 200)):
        put(img, disc(x, y - 6, 3.6), hx("ffdf8a"))
        stroke(img, [(x, y - 4), (x, y)], INK)
        part(img, poly([(x - 1, y - 8), (x + 1, y - 8), (x + 1, y - 5), (x - 1, y - 5)]), [hx("fffdf0"), hx("ffe07a"), hx("eebb52"), hx("b97a24")], 1)


def fountain(img):
    """Where Morvax waits with his one question."""
    part(img, disc(36, 207, 8, 3), STEEL, 1, INK)
    put(img, disc(36, 206.5, 6, 1.8), hx("8fc0cc"))
    part(img, poly([(35, 199), (37, 199), (38, 207), (34, 207)]), STEEL, 1)
    dots(img, [(33, 201), (39, 201), (32, 203), (40, 203), (36, 197)], hx("d9ebe6"))
    lay(img, sprite("..KKK..\n.KnnnK.\n.KNppK.\nKnnNNnK\nKnnnnnK\nKnnnnnK\nKNnnnNK\nKKKKKKK"), 46, 200)


def lamp_gate(img, lit=True):
    """The first lamp, back on Pixelheim's gate."""
    x, y = 94, 208
    if lit:
        wash(img, AND(disc(x, y - 15, 15, 13), over(noise(3, 5), 30)), hx("ffe48e"), 0.85)
    for dx in (-8, 8):
        part(img, poly([(x + dx - 1, y - 19), (x + dx + 1, y - 19), (x + dx + 1, y), (x + dx - 1, y)]), WOOD, 1, INK)
    part(img, poly([(x - 11, y - 22), (x + 11, y - 22), (x + 11, y - 19), (x - 11, y - 19)]), WOOD, 1, INK, True)
    stroke(img, [(x, y - 19), (x, y - 17)], INK)
    part(img, poly([(x - 3, y - 14), (x, y - 17), (x + 3, y - 14), (x + 3, y - 8), (x - 3, y - 8)]), [hx("fffdf0"), hx("ffe07a"), hx("eebb52"), hx("b97a24")] if lit else BRASS4, 1)


def vault_door(img):
    """The door under the summit."""
    put(img, disc(172, 82, 9, 8), hx("fbe3a4"))
    part(img, poly([(168, 88), (168, 80), (170, 77), (174, 77), (176, 80), (176, 88)]), [hx("fff0b8"), hx("f2c14e"), hx("c98a34"), hx("8a5a20")], 1, INK)
    stroke(img, [(172, 78), (172, 88)], INK)


def satchel(img, x, y, held):
    """What is still to carry: as many letters stand out of it."""
    put(img, AND(disc(x + 17, y + 33, 20, 3), over(noise(3, 5), 40)), hx("cfb079"))
    part(img, limb([(x + 4, y + 13, 1.6), (x + 1, y + 2, 1.6), (x + 9, y - 6, 1.6), (x + 24, y - 6, 1.6), (x + 33, y + 2, 1.6), (x + 30, y + 13, 1.6)]), LEATHER, 1, INK)
    for dx, dy, tilt in ((15, -2, 1), (6, 1, -1), (11, -5, 0), (19, 2, 1))[:held][::-1]:
        part(img, poly([(x + dx, y + dy + 1), (x + dx + 11, y + dy + tilt), (x + dx + 11, y + 14), (x + dx, y + 14)]), PAGE, 1)
        put(img, disc(x + dx + 5.5, y + dy + 4.5, 1.4), LAMP)
    part(img, poly([(x + 3, y + 10), (x + 31, y + 10), (x + 32, y + 31), (x + 29, y + 34), (x + 5, y + 34), (x + 2, y + 31)]), LEATHER, 3, INK, True)
    flap = poly([(x + 1, y + 9), (x + 33, y + 9), (x + 33, y + 17), (x + 27, y + 22), (x + 17, y + 25), (x + 7, y + 22), (x + 1, y + 17)])
    put(img, shift(flap, 0, 2), LEATHER[3])
    part(img, flap, [hx("dcab72"), hx("b07a48"), hx("7f5230"), hx("553319")], 2, INK)
    stroke(img, [(x + 4, y + 16), (x + 9, y + 20), (x + 17, y + 22), (x + 25, y + 20), (x + 30, y + 16)], hx("e6c08c"), 1, 2)
    part(img, disc(x + 17, y + 24, 2.6), BRASS4, 1)


def envelope(img, x, y, w=70, h=23):
    m = poly([(x, y), (x + w, y), (x + w, y + h), (x, y + h)])
    put(img, shift(m, 2, 2), hx("a88656"))
    put(img, shift(m, 1, 1), hx("7a5a34"))
    pen(img, m, hx("5e3b1d"))
    cel(img, m, [hx("fffdf2"), hx("fbf0d2"), hx("e4cd9a"), hx("c9ab74")], 1)


def post_box(img, up):
    """The post box on the square, its flag up when there is post in it."""
    x, y = 60, 90
    put(img, disc(x + 1, y + 1, 15, 3), hx("d9c08c"))
    part(img, poly([(x - 3, y - 22), (x + 3, y - 22), (x + 3, y), (x - 3, y)]), WOOD, 2, INK, True)
    part(img, poly([(x - 14, y - 22), (x - 14, y - 38), (x - 9, y - 45), (x + 9, y - 45), (x + 14, y - 38), (x + 14, y - 22)]), RED, 3, INK, True)
    ImageDraw.Draw(img).rectangle([x - 8, y - 38, x + 8, y - 35], fill=hx("2a120c"), outline=hx("561911"))
    if up:
        part(img, poly([(x - 6, y - 41), (x + 5, y - 42), (x + 6, y - 36), (x - 5, y - 36)]), PAGE, 1)
        ImageDraw.Draw(img).line([x - 8, y - 35, x + 8, y - 35], fill=hx("561911"))
    glyphs(img, HOUSE, x, y - 28, hx("f7dfa8"))
    top = y - 48 if up else y - 34
    stroke(img, [(x + 16, y - 32), (x + 16, top)] if up else [(x + 16, y - 32), (x + 25, y - 32)], INK)
    stroke(img, [(x + 17, y - 32), (x + 17, top)] if up else [(x + 16, y - 31), (x + 25, y - 31)], BRASS[1])
    part(img, poly([(x + 17, top), (x + 25, top + 3), (x + 17, top + 6)] if up else [(x + 21, y - 31), (x + 27, y - 31), (x + 24, y - 23)]), [hx("f6dc8a"), hx("e0a545"), hx("a8702a"), hx("704716")], 1)


def piece(img, kind):
    """A piece of post, small: a letter, a folded note, a parcel."""
    if kind == "letter":
        part(img, poly([(40, 40), (53, 40), (53, 49), (40, 49)]), PAGE, 1)
        stroke(img, [(41, 41), (46, 45), (47, 45), (52, 41)], hx("a8854e"))
        put(img, disc(46.5, 45.5, 1.5), LAMP)
    elif kind == "note":
        part(img, poly([(41, 40), (50, 40), (53, 43), (53, 50), (41, 50)]), PAGE, 1)
        for y in (43, 45, 47):
            stroke(img, [(43, y), (50, y)], hx("a8854e"))
    else:
        part(img, poly([(40, 41), (53, 41), (53, 50), (40, 50)]), [hx("d9b47c"), hx("b98a50"), hx("8d6236"), hx("5e3b1d")], 1)
        stroke(img, [(46, 41), (46, 50)], LAMP)
        stroke(img, [(41, 45), (52, 45)], LAMP)
        dots(img, [(44, 39), (45, 40), (47, 40), (48, 39)], LAMP)


def cover(img, kind):
    """A piece of the post from its front, as large as the page leaves it: the
    game writes its name and place on it, and stamps where it set out from."""
    x0, y0, x1, y1 = 40, 40, 194, 118
    draw = ImageDraw.Draw(img)
    if kind == "parcel":
        paper = [hx(c) for c in ("dcb680", "c69a5f", "9c7040", "6a4523")]
        m = poly([(x0, y0 + 2), (x0 + 3, y0), (x1 - 2, y0), (x1, y0 + 3), (x1, y1 - 2), (x1 - 3, y1), (x0 + 2, y1), (x0, y1 - 3)])
        put(img, shift(m, 3, 4), hx("a88656"))
        pen(img, m, hx("4c2f17"))
        cel(img, m, paper, 3)
        wash(img, AND(m, over(noise(9, 31), 148)), paper[0], 0.5)
        # Its paper folded in at the ends, and creased where it was folded before.
        for a, b, mid in ((x0, y0, 1), (x0, y1, -1)):
            stroke(img, [(a + 1, b), (a + 19, b + 19 * mid)], paper[2])
            stroke(img, [(a + 1, b + mid), (a + 18, b + 19 * mid)], paper[0])
        for a, b, mid in ((x1, y0, 1), (x1, y1, -1)):
            stroke(img, [(a - 1, b), (a - 19, b + 19 * mid)], paper[2])
        for y in (y0 + 24, y0 + 53):
            stroke(img, [(x0 + 22, y), (x0 + 60, y + 1)], paper[2], 5, 9)
        # The string, over and under, its knot and two loops.
        cross_x, cross_y = x0 + 34, y0 + 39
        for dx, tone in ((0, LAMP), (1, hx("8a2816"))):
            draw.line([cross_x + dx, y0, cross_x + dx, y1], fill=tone)
            draw.line([x0, cross_y + dx, x1, cross_y + dx], fill=tone)
        for sx in (-1, 1):
            loop_ = [(cross_x, cross_y), (cross_x + 6 * sx, cross_y - 9), (cross_x + 14 * sx, cross_y - 10), (cross_x + 12 * sx, cross_y - 3), (cross_x, cross_y)]
            stroke(img, spline(loop_), hx("8a2816"))
            stroke(img, [(px, py - 1) for px, py in spline(loop_)], LAMP)
            stroke(img, spline([(cross_x, cross_y), (cross_x + 5 * sx, cross_y + 9), (cross_x + 8 * sx, cross_y + 15)]), LAMP)
        part(img, disc(cross_x + 0.5, cross_y, 2.6), RED, 1, hx("561911"))
        # The label it is addressed on.
        tag = poly([(x0 + 56, y0 + 16), (x1 - 9, y0 + 14), (x1 - 8, y1 - 15), (x0 + 57, y1 - 13)])
        put(img, shift(tag, 1, 2), paper[3])
        pen(img, tag, hx("6a4523"))
        cel(img, tag, PAGE, 1)
    elif kind == "note":
        m = poly([(x0 + 14, y0 + 2), (x1 - 30, y0), (x1 - 14, y0 + 16), (x1 - 15, y1 - 2), (x0 + 15, y1)])
        put(img, shift(m, 3, 4), hx("b99a62"))
        pen(img, m, hx("5e3b1d"))
        cel(img, m, PAGE, 2)
        # Folded in three, one corner turned down.
        for y in (y0 + 27, y0 + 53):
            draw.line([x0 + 15, y, x1 - 16, y], fill=PAGE[2])
            draw.line([x0 + 15, y + 1, x1 - 16, y + 1], fill=hx("fffdf4"))
        part(img, poly([(x1 - 30, y0), (x1 - 14, y0 + 16), (x1 - 29, y0 + 15)]), [hx("f3e2b8"), hx("dcc391"), hx("b99a62"), hx("8d6a3f")], 1, hx("8d6a3f"))
        wash(img, AND(m, AND(disc(x0 + 26, y1 - 9, 15, 11), over(noise(5, 12), 120))), hx("e3c98e"), 0.8)
    else:
        m = poly([(x0, y0), (x1, y0), (x1, y1), (x0, y1)])
        put(img, shift(m, 3, 4), hx("b99a62"))
        pen(img, m, hx("5e3b1d"))
        cel(img, m, OLD, 3)
        # The flap's fold shows through, its corners are worn with travelling.
        stroke(img, [(x0 + 2, y0 + 2), (x0 + 62, y0 + 30), (x0 + 92, y0 + 30), (x1 - 2, y0 + 2)], OLD[2], 3, 7)
        for cx_, cy_, r_ in ((x0, y1, 11), (x1, y1, 7), (x0, y0, 5)):
            wash(img, AND(m, AND(disc(cx_, cy_, r_), over(noise(3, int(cx_ + cy_)), 96))), hx("cfa768"), 0.75)
        # Its stamp: our squirrel's red, the coin of what it paid.
        x, y, w, h = x1 - 27, y0 + 7, 19, 23
        paid = poly([(x, y), (x + w, y), (x + w, y + h), (x, y + h)])
        px = paid.load()
        for i in range(0, w + 1, 2):
            px[x + i, y] = px[x + i, y + h] = 0
        for i in range(0, h + 1, 2):
            px[x, y + i] = px[x + w, y + i] = 0
        put(img, shift(paid, 1, 1), hx("b8945a"))
        put(img, paid, hx("fffdf2"))
        draw.rectangle([x + 2, y + 2, x + w - 2, y + h - 2], fill=hx("c9553a"), outline=hx("a33a22"))
        glyphs(img, HOUSE, x + 10, y + 12, hx("f7dfa8"))


def big_mark(img, place, struck=True):
    """A page of the courier's album: the place's mark, or the ring that waits."""
    x, y = 60, 60
    if not struck:
        dots(img, ring(x, y, 17), hx("c3a878"), 4, 3)
        dots(img, ring(x, y, 13), hx("d6c096"), 3, 2)
        return
    rows, ink = POSTED[place]
    m = blank()
    for r in (17, 17.8, 13.4):
        dots(m, ring(x, y, r), 255)
    glyphs(m, rows, x, y, 255)
    for k in range(3):
        stroke(m, [(x + 19 + i, y - 5 + k * 5 + (1 if (i // 3) % 2 else 0)) for i in range(0, 16, 3)], 255)
    wash(img, AND(m, OR(over(noise(2.6, sum(map(ord, place))), 34), disc(x, y, 8))), ink, 0.88)


# --- who needs the courier -------------------------------------------------------

# The sky behind a face on its stamp, by where they live: the sky, its edge, the sun.
SKIES = {"town": ("ecd6a0", "c39a58", "fbe3a4"), "saltmere": ("a9c6cc", "5f88a0", "d8e6dc"), "overworld": ("cbd3a0", "93a462", "eaebc0"), "mirefen": ("b9b6c6", "7d7496", "dcd6dc"),
         "deepwood": ("a9ba92", "688258", "d6dcb4"), "blackiron": ("d2b494", "96704a", "efd6b0"), "greyhold": ("c2bcc0", "857d8c", "e4dcd4"), "frostgate": ("c6d9dd", "87a7b4", "eef2e6"), "morvax_forge": ("dfae86", "a5603c", "f7d29c")}


def face_stamp(img, place):
    """Somebody who needs the courier, on a stamp of their place's: its window at 42, 42, 32 by 32, is the game's to put their face in."""
    sky, edge, sun = (hx(c) for c in SKIES[place])
    m = poly([(40, 40), (75, 40), (75, 75), (40, 75)])
    px = m.load()
    for i in range(1, 35, 3):  # its teeth, all round
        for x, y in ((40 + i, 40), (40 + i, 75), (40, 40 + i), (75, 40 + i)):
            px[x, y] = 0
    put(img, shift(m, 1, 1), hx("b99a62"))
    put(img, m, hx("fffdf2"))
    pane = poly([(42, 42), (73, 42), (73, 73), (42, 73)])
    put(img, pane, sky)
    put(img, AND(disc(57, 58, 14.5), pane), sun)
    put(img, SUB(pane, shrink(pane)), edge)


NOTE = """
.KKKKKKKKKK
KWWWWWWWWPK
KWWWWWWWPPK
KwwwRRRwwwK
KWWWRRqWPPK
KWPPqqqPPwK
KPPPPPPPwwK
KKKKKKKKKK.
"""


def thank(img, n):
    """`n` notes of thanks, each folded in three and shut with a dot of wax."""
    for k in range(n):
        lay(img, sprite(NOTE), 40 + 5 * k, 42 - 2 * k)



# --- the ladder --------------------------------------------------------------------

# What goes with each name on its rung, the lowest first: the satchel they came with, what the mayor hands over (tools/hand/named.py), a crown, a flag.
HUNG = ["""
....TTTTT....
...T.....T...
..T.......T..
.tTTTTTTTTTt.
tTTTTTTTTTTTt
tTTTTTTTTTTtu
tTtttttttttTu
ttuTTyyyTTutu
ttTuuyyyuuttu
ttttttytttttu
tttttttttttuu
tttttttttttuu
.uuuuuuuuuuu.
""", """
WWWWWWWWWw.
WWWWWWWWWww
WWkkWkkkWPw
WWWWWWWWWPw
WRRRRRRRRRw
WWkkkkWkWPw
WRRRRRRRRRw
WWWWWWWWWPw
WWkWkkWkkPw
WWkkkkWkWPw
WWWWWWWWPPw
wwwwwwwwwww
""", """
...YYy...
..Yy.yy..
..Y...z..
..Yy..z..
.R.yyzz..
RR..yz...
R...yz...
Rq..yz...
RR..yz...
.q..yzzz.
....yz...
....yzzz.
....zz.z.
""", """
...RRRRR...
..R.....R..
..R.....R..
...R...R...
....R.q....
.....Y.....
..YYYyyyzzz
.YyyyyyyyzT
.YyKKz.zzzz
.YyKz......
.yyzzz.....
..zzz......
""", """
..WWWWWWWWWWWw..
..WWkWWWWWkWWw..
..WkkkWkWkkkWw..
..WkkkkkkkkkWw..
qRRRRRRRRRRRRyy.
RrRRRRttuRRRRyyq
RrRRRRttuRRRRRRq
RrRRRyYyzRRRRRRq
RrRRRyyzzRRRRRRq
RrRRRRttuRRRRRRq
RrRRRRttuRRRRyyq
RrRRRRttuRRRRyzq
RWPPPPPPPPPPPPw.
.wwwwwwwwwwwwwq.
""", """
......Y......
.Y...YRy...y.
.yY...y...yy.
.yyY.Yyy.yyz.
.yyyYyyyyyyz.
.yyyyyyyyyyz.
.YYYYYYYYYyy.
.yRRyyBByyRq.
.yyyyyyyyyyz.
..zzzzzzzzz..
""", """
yy............
TTRRR.....RRR.
TtRrrRRRRRRRRq
TtRrRRRRRRRRRq
TtRrRyRyRyRRRq
TtRRRyyyyyRRqq
TtRRRyyyyyRRq.
TtRRRRRRRRRqq.
TtRqqqRRRqqq..
Tt...qqqq.....
Tt............
Tt............
Tt............
Tt............
"""]
# What each name lets them do, in the order of town.json's `powers`.
MAY = {"house": """
......RR.tt
....RRrrRtt
..RRrrrrrRR
RRrrrrrrrrR
RRRRRRRRRRR
.WWWWWWWWw.
.WttWWyyWw.
.WttWWyyWw.
.WttWWWWPw.
.WttWWPPPw.
""", "hands": """
.mmmmmmm...
mMMMMMMMm..
MMMMMMMMmD.
mMMMTTMm.D.
.DDDTtDD...
....Ttu....
....Ttu....
....Ttu....
....Ttu....
....Ttu....
....uuu....
""", "share": """
...T..T....
....tTt....
...yyyyy...
...TTTTt...
..TTTTTtt..
.TTTTTTTtt.
TTTyYyTTTtu
TTTyyzTTttu
TTTTTTTtttu
.tttttttuu.
..uuuuuuu..
""", "quarrels": """
.....y.....
.yyyyYyyyy.
yy...y...yy
y.y..y..y.y
yyy..y..y.y
.z...y..yyy
.....y...z.
.....y.....
....yyy....
..zzzzzzz..
""", "guard": """
MMMMMMMMMMM
MBBBBBBByYD
MBBBBBByYyD
MBBBBByYybD
MBBBByYybbD
MBBByYybbbD
MBByYybbbbD
.MyYybbbbD.
.MYybbbbbD.
..MMbbbDD..
....MMD....
""", "camps": """
......t....
......tRRR.
......tRR..
.....WPt...
....WWPPw..
....WPkPw..
...WWPkkPw.
...WPkkkPw.
..WWPkkkPPw
..WPPkkkkPw
.WWPPkkkkPP
""", "company": """
MM.......MM
MMM.....MMM
.MMM...MMm.
..MMM.MMm..
...MMMMm...
....MMm....
.y.mMMMm.z.
.yyMm.mMzz.
..yy...zz..
.tt.y.z.uu.
tt.......uu
""", "works": """
......mmM..
.....mMM...
....TMM....
...Tt......
..Tt.......
RRrqRRrqRRr
RRRqRRRqRRR
rqRRrqRRrqR
RqRRRqRRRqR
RRrqRRrqRRr
qqqqqqqqqqq
""", "castle": """
.RR.....RR.
.RRR....RRR
.t......t..
M.M.M.M.M.M
MMMmMMMmMMm
MnMmMMMmMnD
MMMmMMMmMMD
MMMmMtMmMMD
MMMmttumMMD
MMMmttumMMD
""", "court": """
..Y.....y..
..yYYYYyz..
..yRrRRqz..
..yRrRRqz..
..yRRRRqz..
..yRRRqqz..
YYyRRRRqzyy
y.rrrRRRq.z
yyRRRRRRqzz
.yyyyyyyyz.
.y.......z.
""", "places": """
....t......
....tGGG...
....tGG....
..RR....BB.
.RrRR..BcBB
RRrRRRBBcBB
.WWWWw.WWWw
.WttWw.WttP
.WttWw.WttP
.WttWw.WttP
""", "army": """
M....M....M
t....t....t
tRRR.tRRR.t
tRRq.tRRq.t
tRRRqtRRRqt
tRq..tRq..t
t.q..t.q..t
t....t....t
t....t....t
u....u....u
"""}


def ladder(img):
    """Up the page's side, the ground under it: a rung bound in red for every name, and a plain one between."""
    put(img, shift(OR(disc(35, 208, 15, 2), disc(30, 208, 8, 2)), 1, 0), hx("d8c48e"))
    for x in (17, 22, 48, 52):
        stroke(img, [(x, 208), (x - 1, 205)], GRASS[2])
        stroke(img, [(x + 2, 208), (x + 3, 206)], GRASS[1])
    for n in range(14):
        rung = limb([(25, 200.4 - 13 * n, 1.5), (35, 200.8 - 13 * n, 1.5), (45, 200.4 - 13 * n, 1.5)])
        part(img, rung, WOOD, 2)
    for x, lean in ((25, 1), (45, -1)):
        part(img, limb([(x, 208, 2.2), (x + 0.5 * lean, 150, 2), (x, 90, 1.9), (x + 0.6 * lean, 29, 1.7)]), WOOD, 2)
        for y in (190, 161, 131, 99, 73, 41):
            stroke(img, [(x, y), (x, y + 6)], WOOD[2])
    for n in range(7):
        y = 200 - 26 * n
        for x in (25, 45):
            for k, tone in ((-2, hx("d8623e")), (0, LAMP), (2, hx("7c2414"))):
                stroke(img, [(x - 2, y + k + 1), (x + 2, y + k - 1)], tone)


def journal(out):
    page = Layers(out, "journal")
    shared(page)
    for stop in STOPS:
        cx, cy, rx, ry = GLOW[stop]
        page.lay("journal/glow_" + stop, lambda i: wash(i, AND(AND(disc(cx, cy, rx, ry), over(noise(9, 63), 60)), PAGES), hx("f6dc9a"), 0.75))
        art = page.lay("journal/" + stop, lambda i: painted(i, stop))
        if stop != "pixelheim":
            shape = outline(stop) or (art, 0, 0)
            page.lay("journal/%s_pencil" % stop, lambda i: (sketch(i, *shape, PENCIL if stop == "mountain" else FIRM, hx("dac69b") if stop == "mountain" else PENCIL_LT), around(i, stop, False)))
        place, x, y, k = STRUCK[stop]
        page.lay("journal/mark_" + stop, lambda i: postmark(i, x, y, POSTED[place][0].replace("#", "K"), POSTED[place][1], 11, k, 9 + STOPS.index(stop)))
        page.lay("journal/thread_" + stop, lambda i: thread(i, THREADS[stop]))
    page.lay("journal/blackiron_home", lambda i: painted(i, "blackiron", True))
    page.lay("journal/road_1", lambda i: road(i, ROADS[0], True))
    page.lay("journal/road_2", lambda i: road(i, ROADS[0] + ROADS[1][1:], True))
    for n in range(5):
        page.lay("journal/road_%d_pencil" % (n + 1), lambda i: road(i, ROADS[n], False))
        if n > 1:
            page.lay("journal/road_%d" % (n + 1), lambda i: road(i, ROADS[n], True))
    page.lay("journal/thread_rows", lambda i: thread(i, [(206, 13), (212, 17), (217, 24), (218, 32)]))
    page.stamp("journal/thread_fall", lambda i: (stroke(i, [(41, 40), (41, 47)], hx("c4a26c")), stroke(i, [(40, 40), (40, 47)], LAMP)), (40, 40), [0, 1, 0, 1])
    page.lay("journal/pixelheim_night", night)
    page.lay("journal/lanterns", lanterns)
    page.lay("journal/fountain", fountain)
    page.lay("journal/first_lamp", lamp_gate)
    page.lay("journal/first_lamp_pencil", lambda i: sketch(i, _alone(lambda j: lamp_gate(j, False)), 0, 0))
    page.lay("journal/vault_door", vault_door)
    page.stamp("journal/dragon", lambda i: lay(i, sprite(DRAGON), 40, 40), (56, 53))
    page.stamp("journal/dragon_flying", lambda i: lay(i, sprite(FLYING), 40, 40), (56, 50))
    small, big = "KKK\n..K\n.K.\nKKK", ZED
    zed = lambda *at: lambda i: [glyphs(i, z, x, y, hx("6a4a2a")) for z, x, y in at]
    page.strip("journal/zzz", [zed((small, 52, 66)), zed((small, 51, 65), (big, 45, 61)), zed((small, 52, 66), (big, 44, 59))], (70, 72))
    page.strip("journal/satchel", [lambda i, n=n: satchel(i, 108, 176, n) for n in range(5)], (108, 176))
    page.stamp("journal/envelope", lambda i: envelope(i, 40, 40), (40, 40), [4, 4, 6, 6])
    for name in ("ink", "pencil"):
        def tally_(i, k):
            pts = [(41 + (0, 1, 0, 0, 1)[k], 40), (40 + (0, 1, 0, 0, 1)[k], 44), (40 + (0, 1, 0, 0, 1)[k], 47)]
            if name == "ink":
                stroke(i, pts, INK)
                stroke(i, [(a + 1, b) for a, b in pts], INK)
            else:
                stroke(i, pts, PENCIL, 1, 2)
        page.strip("journal/tally_" + name, [lambda i, k=k: tally_(i, k) for k in range(5)], (40, 44))
    page.stamp("journal/bounty", lambda i: stamp(i, map_ink.drawn(map_ink.MARKS[3]), 60, 60), (60, 60))
    page.stamp("journal/place", lambda i: lay(i, sprite(GOAL), 40, 40), (44, 44))
    page.lay("journal/card", lambda i: card(i, 219, 143, 410, 209, "bd"))
    page.lay("journal/card_large", lambda i: card(i, 219, 123, 410, 209, "bd"))
    page.strip("journal/post_box", [lambda i: post_box(i, False), lambda i: post_box(i, True)], (60, 90))
    for kind in ("letter", "note", "parcel"):
        page.stamp("journal/post_" + kind, lambda i: piece(i, kind), (46, 45))
        page.stamp("journal/cover_" + kind, lambda i: cover(i, kind), (40, 40))
    for place in POSTED:
        page.stamp("journal/album_" + place, lambda i: big_mark(i, place), (60, 60))
    for name, (rows, ink) in {**REIGN, **{place: POSTED[place] for place in ("saltmere", "blackiron", "mirefen", "greyhold", "frostgate")}}.items():
        page.stamp("journal/reign_" + name, lambda i: postmark(i, 60, 60, rows.replace("#", "K"), ink, 8.4, 0.92, 9 + len(name)), (60, 60))
    page.stamp("journal/album_empty", lambda i: big_mark(i, "", False), (60, 60))
    page.stamp("journal/album_chosen", lambda i: stroke(i, [(60 + (20.5 + a / 200) * math.cos(math.radians(a - 100)), 60 + (19.5 + a / 200) * math.sin(math.radians(a - 100))) for a in range(0, 396, 6)], LAMP, n=3), (60, 60))
    for place in SKIES:
        page.stamp("journal/face_" + place, lambda i: face_stamp(i, place), (42, 42))
    page.stamp("journal/person_lit", lambda i: wash(i, AND(poly([(41, 40), (226, 40), (228, 42), (228, 74), (226, 76), (41, 76), (39, 74), (39, 42)]), over(noise(5, 88), 30)), hx("fff8e2"), 0.95), (40, 40), [6, 6, 6, 6])
    page.stamp("journal/over_leaf", lambda i: dots(i, [(40, 57), (41, 58), (42, 59), (43, 60), (42, 61), (41, 62), (40, 63)], FADED), (43, 60))
    page.stamp("journal/back_leaf", lambda i: dots(i, [(43, 57), (42, 58), (41, 59), (40, 60), (41, 61), (42, 62), (43, 63)], FADED), (40, 60))
    page.strip("journal/thanks", [lambda i, n=n: thank(i, n) for n in (1, 2, 3)], (40, 46))
    page.stamp("journal/coin", lambda i: coin(i, 44, 44), (40, 44))
    page.lay("journal/ladder", ladder)
    page.lay("journal/ladder_pencil", lambda i: sketch(i, _alone(ladder), 0, 0, PENCIL, PENCIL_LT))
    page.strip("journal/hung", [lambda i, art=art: stamp(i, sprite(art, INK), 60, 60) for art in HUNG], (60, 60))
    page.strip("journal/hung_pencil", [lambda i, art=art: stamp(i, pencilled(sprite(art, INK)), 60, 60) for art in HUNG], (60, 60))
    page.strip("journal/may", [lambda i, art=art: stamp(i, sprite(art, INK), 60, 60) for art in MAY.values()], (60, 60))
    page.strip("journal/may_pencil", [lambda i, art=art: stamp(i, pencilled(sprite(art, INK)), 60, 60) for art in MAY.values()], (60, 60))
    page.save(JOURNAL)


def _alone(draw):
    """A drawing on nothing, for the pencil."""
    img = FLAT.copy()
    draw(img)
    art = img.convert("RGBA")
    r, g, b = ImageChops.difference(img, FLAT).split()
    art.putalpha(OR(OR(r, g), b).point(lambda v: 255 if v else 0))
    return art


def chapter(n):
    """What the map shows in chapter `n`: its layers from back to front, where
    the courier stands, what the thread is tied to, whose letters lie on it."""
    at = ("pixelheim", "saltmere", "blackiron", "greyhold", "frostgate", "mountain", "pixelheim", "pixelheim", "mountain")[n - 1]
    done = min(n, 6)
    name = lambda i: STOPS[i] + ("" if i < done else "_pencil")
    roads = ["road_2"] if n > 2 else ["road_1" + ("" if n > 1 else "_pencil"), "road_2_pencil"]
    roads += ["road_%d%s" % (i, "" if n > i else "_pencil") for i in (3, 4, 5)]
    layers = [] if n == 7 else ["glow_" + at]
    layers += [name(5), "pixelheim_night" if n == 7 else "pixelheim", name(1)] + roads + [name(3), name(4), "blackiron_home" if n == 3 else name(2)]
    layers += {7: ["lanterns"], 8: ["fountain"], 9: ["vault_door", "first_lamp_pencil"]}.get(n, [])
    walked = STOPS[: min(n - 1, 6)]
    return {"layers": ["journal/%s.png" % l for l in layers], "marks": ["journal/mark_%s.png" % s for s in walked], "stop": at,
            "letters": [["letter_wenna", "letter_pell", "letter_hale", "letter_aske"], ["letter_pell", "letter_hale", "letter_aske"], ["letter_hale", "letter_aske"], ["letter_aske"], ["letter_morvax"]][n - 2] if 2 <= n <= 6 else [],
            "dragon": ["journal/dragon.png", [172, 58]] if n < 7 else ["journal/dragon_flying.png", [62, 176]] if n == 7 else ["journal/dragon.png", [66, 182]],
            "zzz": [172, 58] if n < 7 else [66, 182] if n > 7 else None}


JOURNAL = {
    "title": [19, 11, 40, 14],
    "tabs": {"right": 410, "top": 4, "gap": 2, "pad": 5, "size": 18, "middle": 11, "middle_open": 12, "touch": 17},
    "slip": {"box": [60, 11, 148, 28], "step_lines": 1, "line": 8, "kind": [68, 14, 80, 8], "following": [148, 14, 56, 8], "step": [68, 22, 136, 8], "place": [77, 30, 127, 8], "diamond": [70, 34], "pin_left": [62, 13], "pin_right": [206, 13]},
    "label": [20, 161, 112, 8],
    "satchel": [108, 176],
    "stops": {"pixelheim": {"courier": [88, 206], "bow": [36, 187]}, "saltmere": {"courier": [178, 182], "bow": [196, 159]}, "blackiron": {"courier": [88, 160], "bow": [37, 119]},
              "greyhold": {"courier": [178, 118], "bow": [197, 100]}, "frostgate": {"courier": [46, 95], "bow": [28, 76]}, "mountain": {"courier": [160, 90], "bow": [190, 78]}},
    "letters": {"envelope": [70, 23], "name": [4, 4, 46, 8], "place": [4, 12, 46, 8], "postage": [50, 3], "price": [59, 15],
                "at": {"letter_wenna": [116, 143], "letter_pell": [32, 90], "letter_hale": [134, 119], "letter_aske": [58, 62], "letter_morvax": [85, 60]}},
    "chapters": {str(n): chapter(n) for n in range(1, 10)},
    "chapter_9_done": {"swap": {"journal/first_lamp_pencil.png": "journal/first_lamp.png", "journal/glow_mountain.png": "journal/glow_pixelheim.png"}, "stop": "pixelheim", "courier": [78, 209]},
    "list": {"window": [219, 23, 192, 114], "row": 15, "heading": 12, "rows": 7, "name": [7, 3, 100, 9], "name_sizes": [20, 19, 18, 17, 16], "name_lines_at_16": 2, "count": [111, 3], "tally": [112, 7], "tally_step": 4, "tally_most": 5, "number": [136, 3, 24, 9],
             "pay": [140, 3, 49, 9], "bow": [0, 7], "ring": [3, 7], "more": [318, 139], "more_up": [318, 23], "thread_x": 218, "empty": [226, 40, 176, 40]},
    "card": {"box": [219, 143, 192, 67], "face": [223, 144], "title": [296, 147, 98, 10], "from": [296, 156, 108, 8], "words": [296, 165, 108, 28], "words_sizes": [18, 17, 16], "without_face": {"x": 226, "w": 176, "pays_right": [394, 200]}, "pays": "after the words", "key": [296, 195, 11, 11], "act": [309, 196, 90, 9]},
    "large": {"scale": 1.35, "tabs": {"size": 22, "pad": 4}, "slip": {"line": 11, "kind_line": 10}, "label": None, "letters": {"name": [4, 7, 46, 10], "place": None},
              "list": {"window": [219, 23, 192, 94], "more": [318, 119], "row": 20, "heading": 16, "rows": 4, "pay": None, "name": [7, 5, 116, 10], "count": [126, 5], "tally": [128, 10], "number": [150, 5, 40, 10]},
              "dragon": [180, 82], "card": {"picture": "journal/card_large.png", "box": [219, 123, 192, 87], "face": None, "title": [226, 126, 166, 11.5], "from": [226, 137.5, 176, 8.9], "words": [226, 146.4, 176, 48], "words_sizes": [18, 17, 16], "line": 8.9, "pays": "after the words", "key": [226, 196, 11, 11], "act": [239, 196, 90, 11]}},
    "post": {"box": [38, 82], "said": [67, 40, 137, 40], "list": {"window": [19, 88, 187, 120], "row": 15, "heading": 12, "rows": 8, "piece": [8, 7], "name": [22, 3, 144, 9], "ring": [18, 7], "state": [186, 7]},
             "face": [223, 27], "sheet": [286, 25, 124, 70], "sheet_words": [296, 32, 106, 56], "addressed": [222, 101, 186, 10], "thread": [222, 111, 186, 8], "said_heading": [222, 122, 186, 8], "said_words": [222, 131, 186, 74]},
    "postmarks": {"count": [80, 14, 126, 8], "grid": [19, 28], "cell": [62, 60], "columns": 3, "rows": 3, "mark": [27, 22], "ring": [27, 22], "name": [0, 43, 60, 16],
                  "mark_at": [246, 52], "place": [290, 36, 118, 12], "dated": [290, 50, 118, 16], "post_for": [222, 82, 186, 16], "kept": [222, 102, 186, 34], "delivered": [222, 140, 186, 66]},
    "feats": {"columns": [[19, 30], [219, 28]], "size": [187, 36], "rows": 5, "medal": [1, 3], "name": [32, 3, 118, 9], "count": [154, 3, 32, 9], "line": [32, 12, 154, 14], "brings": [32, 26, 154, 8], "large": {"rows": 4, "size": [187, 45], "name": [32, 1, 114, 10], "count": [146, 1, 40, 10], "line": [32, 12, 154, 18]}},
    "people": {"columns": [[19, 27], [222, 27]], "foot": 199, "heading": 11, "gap": 2, "row": 37, "face": [11, 13, 32, 32], "hats": {"keeper": 19, "alchemist": 19, "hermit": 19, "mayor": 18, "snikt": 18}, "pane": [2, 2], "bow": [3, 2], "pays": 7, "name": [44, 7], "says": [44, 17], "ring": [37, 7], "legend": 205,
               "over": [407, 205], "back": [19, 205], "skies": {"town": "town", "saltmere": "saltmere", "overworld": "overworld", "mirefen": "mirefen", "deepwood": "deepwood", "blackiron": "blackiron", "greyhold": "greyhold", "frostgate": "frostgate", "mountain_road": "morvax_forge"},
               "empty": {"satchel": [96, 90], "words": [30, 136, 164, 30]}, "large": {"heading": 14, "row": 45, "pays": 8, "name": [44, 8], "says": [44, 18], "ring": [37, 8]}},
    "ladder": {"rung": [35, 200], "row": 26, "hung": [63, -5], "name": [78, -11.5], "may": 1, "under": 4, "card": [222, 31], "line": 10, "thanks": [222, 144], "notes": 5,
               "large": {"line": 12, "thanks": [222, 152], "notes": 3}},
    "reign": {"columns": [[19, 30], [219, 28]], "size": [187, 20], "rows": 9, "stamp": [10, 9], "name": [23, 1.5, 128, 9], "day": [152, 1.5, 34, 9], "line": [23, 9.5, 163, 8], "large": {"rows": 6, "size": [187, 30], "stamp": [10, 12], "name": [23, 2, 118, 10], "day": [140, 3, 46, 10], "line": [23, 13, 163, 10]}},
    "nights": {"heading": [19, 33], "first": [19, 44], "row": 50, "stamp": [7, 5], "name": [50, 9, 130], "picture": [235, 30], "under": [235, 146, 172, 0],
               "cut": {"march": [103, 2], "sit": [38, 74], "hold": [74, 8]}, "on_the_tin": [162, 173]},
}


# --- the letters -----------------------------------------------------------------

LEAN, TILT = (0, 14, -5, 4, -2), (1, -1, 1, 0, -1)


def letter(img, i, on):
    """One of Maren's five, standing in the tin."""
    x, y, w = 28 + LEAN[i], 34 + i * 26, 158
    m = poly([(x, y + TILT[i]), (x + w, y - TILT[i]), (x + w + 1, 176), (x + 1, 176)])
    if on:
        put(img, grow(m, 3), hx("f8e8ae"))
        put(img, grow(m, 2), hx("fff3cf"))
    put(img, shift(m, 2, -1), hx("a88656"))
    pen(img, m, LAMP if on else hx("5e3b1d"))
    tones = OLD if i < 4 else [hx(c) for c in ("f0e2bd", "dfcb98", "c4a86c", "967444")]
    cel(img, m, tones, 1)
    for cx_, cy_, r_ in {0: ((x + w, y, 15),), 1: ((x, y, 9),), 2: ((x, y, 14),), 3: ((x + w, y, 10), (x, y, 5)), 4: ((x + w, y, 18), (x, y, 9))}[i]:
        rough = noise(4, 40 + i)
        for k, tone, amount in ((1.0, hx("c99a52"), 0.55), (0.7, hx("8a5a2c"), 0.75), (0.45, hx("3a2414"), 1)):
            bite = AND(disc(cx_, cy_, r_ * k * 1.15, r_ * k * 0.9), over(rough, 110)) if k > 0.6 else blank()
            wash(img, AND(m, OR(bite, disc(cx_, cy_, r_ * k, r_ * k * 0.75))), tone, amount)
    stroke(img, [(x + 2, y + TILT[i] + 1), (x + w / 2, y + 40), (x + w - 2, y - TILT[i] + 1)], tones[2])
    clear = poly([(x + 6, y + 3), (x + 104, y + 3), (x + 104, y + 21), (x + 6, y + 21)])
    put(img, AND(clear, m), tones[1])


def cancelled(img, i):
    """The place's mark over the stamp: delivered."""
    rows, ink = POSTED[("saltmere", "blackiron", "greyhold", "frostgate", "morvax_forge")[i]]
    postmark(img, 47, 52, rows.replace("#", "K"), ink, 10, 0.85, 12 + i)
    waves(img, 58, 47, ink, 13)


def sealed(img):
    """A letter nobody has read, and the courier won't either."""
    x0, y0, x1, y1 = 246, 40, 384, 122
    m = poly([(x0, y0), (x1, y0), (x1, y1), (x0, y1)])
    put(img, shift(m, 3, 4), hx("b99a62"))
    pen(img, m, hx("5e3b1d"))
    cel(img, m, OLD, 3)
    mid = (x0 + x1) // 2
    stroke(img, [(x0, y1), (mid - 12, y0 + 40)], OLD[2])
    stroke(img, [(x1, y1), (mid + 12, y0 + 40)], OLD[2])
    flap = poly([(x0 + 1, y0 + 1), (x1 - 1, y0 + 1), (mid + 6, y0 + 50), (mid - 6, y0 + 50)])
    put(img, AND(shift(flap, 0, 3), m), OLD[2])
    part(img, flap, OLD, 2, hx("8d6a3f"))
    for k, tone, amount in ((26, hx("d9b06a"), 0.5), (20, hx("a8713a"), 0.65), (13, hx("3a2414"), 1)):
        wash(img, AND(m, disc(x1, y0, k, k * 0.8)), tone, amount)
    seal = OR(OR(disc(mid, y0 + 48, 13), disc(mid - 8, y0 + 54, 8)), OR(disc(mid + 7, y0 + 55, 7), disc(mid + 8, y0 + 42, 7)))
    put(img, shift(grow(seal), 2, 2), hx("b99a62"))
    part(img, seal, [hx("e2734f"), LAMP, hx("8a2816"), hx("641a10")], 3, hx("4a160e"), True)
    dots(img, ring(mid, y0 + 48, 9.5), hx("7c2414"))
    for dy, tone in ((1, hx("7c2414")), (0, hx("f0906c"))):
        for a, b in (((-5, 5), (-5, -5)), ((-5, -5), (0, 1)), ((0, 1), (5, -5)), ((5, -5), (5, 5))):
            for w in (0, 1):
                stroke(img, [(mid + a[0] + w, y0 + 48 + a[1] + dy), (mid + b[0] + w, y0 + 48 + b[1] + dy)], tone)


def letters(out):
    page = Layers(out, "letters")
    shared(page)
    for i in range(5):
        page.lay("letters/letter_%d" % (i + 1), lambda im: letter(im, i, False))
        page.lay("letters/letter_%d_lit" % (i + 1), lambda im: letter(im, i, True))
        page.stamp("letters/cancel_%d" % (i + 1), lambda im: cancelled(im, i), (60, 40))
        x, y = 28 + LEAN[i] + 156, 37 + i * 26
        way_ = [(x, y), (204, y + 2), (213, y), (221, 32)] if i == 0 else [(x, y), (206, y - 5), (212, (y + 40) / 2), (214, 42), (221, 32)]
        page.lay("letters/thread_%d" % (i + 1), lambda im: thread(im, way_))
    page.lay("letters/tin", lambda im: tin(im, 164))
    page.stamp("letters/wax", lambda im: wax(im, 60, 60), (60, 60))
    page.stamp("letters/sheet", lambda im: sheet(im, 40, 40, 164, 170, 61), (40, 40), [8, 36, 8, 20])
    page.stamp("letters/frame_lilac", lambda im: frame(im, "c9b2e2"), (40, 40))
    page.stamp("letters/flourish", lambda im: stroke(im, [(40, 45), (52, 44), (62, 45), (72, 43), (66, 46), (56, 46)], LAMP), (68, 40))
    page.lay("letters/sealed", sealed)
    page.save({
        "title": [19, 11, 40, 14], "count": [80, 14, 126, 8], "tabs": JOURNAL["tabs"],
        "letters": [{"touch": [28 + LEAN[i], 34 + i * 26, 158, 26], "name": [37 + LEAN[i], 38 + i * 26, 96, 9], "state": [37 + LEAN[i], 47 + i * 26, 96, 8], "tick": [37 + LEAN[i], 51 + i * 26],
                     "postage": [164 + LEAN[i], 37 + i * 26], "price": [173 + LEAN[i], 49 + i * 26], "seal": [152 + LEAN[i], 46 + i * 26], "pin": [184 + LEAN[i], 37 + i * 26]} for i in range(5)],
        "pulls": 2, "tin_plate": [84, 181, 52, 14],
        "maren": [223, 27], "sheet": [286, 25, 124, 70], "sheet_words": [296, 30, 107, 40], "line": 8, "signature": [392, 6], "sheet_foot": 14,
        "answered": [222, 104, 186, 8], "answer": [222, 113, 186, 94], "answerer": [345, 145], "answer_beside": 118, "answer_line": 7,
        "sealed": {"heading": [222, 132, 186, 10], "words": [222, 144, 186, 40], "note": [222, 186, 186, 16]},
        "empty": {"satchel": [96, 90], "words": [30, 136, 164, 30]},
        "large": {"scale": 1.35, "name_only": True, "pages": ["letter", "answer"], "sheet": [286, 25, 124, 180], "sheet_words": [294, 33, 110, 150], "line": 10, "answerer": [223, 27], "answered": [296, 30, 112, 30], "answer_beside": [296, 112], "answer": [222, 95, 186, 114], "answer_line": 9.2},
    })


# --- the rise in rank --------------------------------------------------------------

DIGITS = {3: THREE, 2: "\n..KKKKKK..\n.KKKKKKKK.\nKKK...KKKK\n.......KKK\n......KKKK\n.....KKKK.\n...KKKKK..\n..KKKK....\n.KKKK.....\nKKKK......\nKKKKKKKKKK\nKKKKKKKKKK",
          4: "\n......KKKK\n.....KKKKK\n....KKKKKK\n...KKK.KKK\n..KKK..KKK\n.KKK...KKK\nKKK....KKK\nKKKKKKKKKKK\nKKKKKKKKKKK\n.......KKK\n.......KKK\n.......KKK",
          5: "\nKKKKKKKKKK\nKKKKKKKKKK\nKKK.......\nKKK.......\nKKKKKKKK..\nKKKKKKKKK.\n......KKKK\n.......KKK\n.......KKK\nKKK...KKKK\n.KKKKKKKK.\n..KKKKKK.."}
CROWN = "K.K.K\nKYKYK\nKYRYK\nKKKKK"
HEART = "\n.KKK.KKK.\nKrRRKRRRK\nKWRRRRRqK\nKRRRRRRqK\nKRRRRRqqK\n.KRRRRqK.\n..KRRqK..\n...KqK...\n....K...."
BOLT = "\n....KKKK.\n...KWYYK.\n..KWYYK..\n.KWYYKKK.\nKYYYYYYK.\n.KKKYYK..\n..KYYK...\n.KYyK....\n.KyK.....\n.KK......"
HALVES = (54, 66, 84, 102, 122)


def rank_mark(img, n):
    cx, cy, r = 324, 48, 22
    m = blank()
    for rr in (r, r + 0.8, r + 1.6, r - 4):
        dots(m, ring(cx, cy, rr), 255)
    glyphs(m, DIGITS[n], cx, cy - 5, 255)
    for i in range(5):
        glyphs(m, ".KKK.\nKKKKK\nKKKKK\nKKKKK\n.KKK." if i < n else ".KKK.\nK...K\nK...K\nK...K\n.KKK.", cx - 11.5 + i * 6, cy + 7.5, 255)
    wash(img, AND(m, over(noise(2.4, 9), 26)), LAMP, 0.9)
    for dx, dy, rr in ((27, 12, 1.6), (30, 17, 0.9), (-26, 13, 1.2), (-29, 8, 0.7), (8, 28, 1.1), (27, -11, 0.8), (-12, 27, 0.8)):
        put(img, disc(cx + dx, cy + dy, rr), LAMP)


def hand_stamp(img, flick, crown):
    """The Post's stamp, and who has just used it."""
    art = Image.new("RGB", (W, H), (255, 0, 255))
    sx, sy = 377, 74
    part(art, poly([(sx - 17, sy), (sx + 17, sy), (sx + 17, sy + 3), (sx - 17, sy + 3)]), [hx("d8623e"), hx("9c2c1a"), hx("7c2414"), hx("561911")], 1)
    part(art, poly([(sx - 17, sy), (sx + 17, sy), (sx + 14, sy - 8), (sx - 14, sy - 8)]), WOOD, 3, INK, True)
    part(art, poly([(sx - 6, sy - 8), (sx - 3, sy - 16), (sx + 3, sy - 16), (sx + 6, sy - 8)]), WOOD, 2)
    part(art, disc(sx, sy - 19, 9, 6), WOOD, 2, INK, True)
    rows = SQUIRREL.strip("\n").split("\n")
    if flick:  # the tail, a pixel further out and down
        rows = [rows[0][:8].ljust(20, ".")] + [rows[j][:8] + "." * 1 + rows[max(0, j - 1)][8:] if j < 9 else rows[j] for j in range(1, len(rows))]
    lay(art, sprite("\n".join(rows)), sx - 10, sy - 40)
    if crown:
        lay(art, sprite(CROWN), sx - 10, sy - 42)
    cutout(art, img, (4, 3))


def prints(img):
    """It walked through the wet ink on its way back."""
    for i, (x, y) in enumerate(((309, 84), (318, 79), (327, 85), (336, 80), (345, 85))):
        dots(img, [(x + a, y + b) for b, row in enumerate(("..K..", "KK..K", "KKK..", "KK..K", "..K..")) for a, k in enumerate(row) if k == "K"], mix(hx("9c2c1a"), hx("eab87c"), i * 0.12))


def board(side, h):
    """A way's tab out of the book's edge, and its point; the one way on lies across the middle (side 0), a point at either end."""
    y0, y1, mid = 93, 93 + h, 93 + h / 2
    a, b, s = {-1: (19, 158, 1), 0: (63, 363, 1), 1: (407, 268, -1)}[side]
    points = [poly([(a, mid), (a + s * 9, y0), (a + s * 9, y1)])] + ([poly([(b, mid), (b - 9, y0), (b - 9, y1)])] if side == 0 else [])
    return poly([(a, mid), (a + s * 9, y0)] + ([(b - 9, y0), (b, mid), (b - 9, y1)] if side == 0 else [(b, y0), (b, y1)]) + [(a + s * 9, y1)]), points


def way(img, side, on, h):
    """A way to walk: a tab that slides out of the book, and points."""
    m = board(side, h)[0]
    if on:
        put(img, grow(m, 4), hx("fbe9ae"))
        put(img, grow(m, 2), hx("fff6d8"))
    put(img, shift(grow(m), 3, 4), hx("c49a58"))
    pen(img, m, LAMP if on else hx("7a5a34"))
    put(img, m, hx("fdf6df") if on else hx("ead7a8"))
    put(img, SUB(m, shift(m, -1, -1)), hx("d8bd84") if on else hx("cbb07c"))
    inner = shrink(m, 3)
    put(img, SUB(inner, shrink(inner)), hx("e2c98f") if on else hx("d8c08c"))


def tip(img, side, h):
    """The points of a way's tab alone, white: its path dyes them (SkillsScreen's tints)."""
    for m in board(side, h)[1]:
        put(img, m, hx("ffffff"))
        put(img, AND(SUB(m, shift(m, -1, -1)), m), hx("b4b4b4"))


def rim(img):
    """The rim round a skill a way opens, its bowl the book's own (bowl_known)."""
    m = disc(60, 60, 10)
    put(img, shift(grow(m), 1, 2), hx("c49a58"))
    pen(img, m, INK)
    put(img, m, hx("f2c14e"))
    put(img, SUB(m, shift(m, -2, -2)), hx("b0762c"))
    put(img, disc(60, 60, 8.5), INK)


def ribbon(img, half):
    """The ribbon the new rank is written on, `half` its width."""
    y, h, cx = 150, 22, MX
    for side in (-1, 1):
        tail = poly([(cx + side * (half - 9), y + 7), (cx + side * (half + 24), y + 5), (cx + side * (half + 15), y + 15), (cx + side * (half + 25), y + 27), (cx + side * (half - 9), y + h + 4)])
        put(img, shift(tail, 3, 4), hx("c49a58"))
        part(img, tail, [hx("d8623e"), hx("a5321f"), hx("7c2414"), hx("561911")], 3, INK)
        part(img, poly([(cx + side * (half - 9), y + h - 1), (cx + side * (half + 1), y + h - 1), (cx + side * (half - 9), y + h + 4)]), [hx("561911"), hx("561911"), hx("3a100a"), hx("3a100a")], 1, INK)
    top = [(x, y + 3 * ((x - cx) / half) ** 2 - 3) for x in range(cx - half, cx + half + 1, 4)]
    m = poly(top + [(x, yy + h) for x, yy in reversed(top)])
    put(img, shift(m, 3, 5), hx("c49a58"))
    part(img, m, RED, 3, INK, True)
    put(img, SUB(shrink(m, 2), shrink(m, 3)), hx("f2b36a"))


def flying(img, rows, line, turn):
    art = sprite(rows, line).rotate(turn, Image.NEAREST, expand=True)
    dark = Image.new("RGBA", art.size, hx("cda159") + (255,))
    dark.putalpha(art.getchannel("A"))
    stamp(img, dark, 63, 64)
    stamp(img, art, 60, 60)


def sparks(img, k):
    rnd = random.Random(12)
    for n in range(64):
        a, r = rnd.random() * 2 * math.pi, rnd.uniform(80, 200)
        x, y = round(MX + r * math.cos(a)), round(MY + 14 + r * 0.6 * math.sin(a))
        tone, big = rnd.choice((hx("fffdf0"), hx("ffe07a"), hx("ff8a5c"))), rnd.random() < 0.4
        if 14 < x < 412 and 10 < y < 206 and not (300 < x < 356 and 74 < y < 94) and n % 2 == k:
            dots(img, [(x, y)] + ([(x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)] if big else []), tone)


def gem(img, r=1.0):
    pts = [(60 + q * math.cos(math.radians(-90 + i * 36)), 60 + q * math.sin(math.radians(-90 + i * 36))) for i, q in enumerate([6.5, 2.9] * 5)]
    part(img, poly(pts), [hx("fff0b8"), hx("f2c14e"), hx("c98a34"), hx("8a5a20")], 1)


def rankup(out):
    page = Layers(out, "rankup")
    page.stamp("shared/slip", lambda i: paper(i, 40, 40, 110, 80, 7, True), (40, 40), [6, 6, 8, 8])
    light = DESK.copy()
    rays(light, PAGES)
    fold(light, PAGES)
    page._save("rankup/light", light)
    page.doc["places"]["rankup/light.png"] = [0, 0]
    for n, k in enumerate((0.5, 0.82, 1), 1):
        page.lay("rankup/sun_%d" % n, lambda i: sunburst(i, k), light)
    for side, name in ((-1, "left"), (1, "right")):
        for on in (False, True):
            page.stamp("rankup/way_%s%s" % (name, "_lit" if on else ""), lambda i: way(i, side, on, 64), (19 if side < 0 else 268, 93))
        page.stamp("rankup/tip_" + name, lambda i: tip(i, side, 64), (19 if side < 0 else 268, 93))
    page.stamp("rankup/way_alone_lit", lambda i: way(i, 0, True, 38), (63, 93))
    page.stamp("rankup/tip_alone", lambda i: tip(i, 0, 38), (63, 93))
    page.stamp("rankup/rim", rim, (60, 60))
    for n, k in ((1, "flag"), (2, "flag_pale")):
        page.stamp("rankup/" + k, lambda i: lay(i, map_ink.drawn(map_ink.MARKS[n]), 40, 40), (40, 40))
    for half in HALVES:
        page.stamp("rankup/ribbon_%d" % half, lambda i: ribbon(i, half), (MX, 150))

    def tag(img):
        m = poly([(40, 176), (100, 176), (96, 189), (44, 189)])
        put(img, shift(m, 2, 3), hx("c49a58"))
        pen(img, m, hx("8d6a3f"))
        put(img, m, hx("fdf6df"))
    page.stamp("rankup/tag", tag, (40, 176), [7, 0, 9, 0])
    for n in range(2, 6):
        page.lay("rankup/mark_%d" % n, lambda i: rank_mark(i, n), light)
    page.strip("rankup/hand_stamp", [lambda i: hand_stamp(i, False, False), lambda i: hand_stamp(i, True, False)], (377, 77))
    page.strip("rankup/hand_stamp_last", [lambda i: hand_stamp(i, False, True), lambda i: hand_stamp(i, True, True)], (377, 77))
    page.stamp("rankup/prints", prints, (309, 79))
    page.strip("rankup/post_flying", [lambda i, a=a: flying(i, POST, None, a) for a in (24, -14, 60, -32)], (60, 60))
    page.strip("rankup/leaf_flying", [lambda i, a=a: flying(i, LEAF, INK, a) for a in (40, -50, 65, 15)], (60, 60))
    page.strip("rankup/sparks", [lambda i: sparks(i, 0), lambda i: sparks(i, 1)])
    page.stamp("rankup/heart", lambda i: stamp(i, sprite(HEART), 60, 60), (60, 60))
    page.stamp("rankup/bolt", lambda i: stamp(i, sprite(BOLT), 60, 60), (60, 60))
    page.stamp("rankup/star", gem, (60, 60))
    page.save({
        "hero": {"doll_offset": [101, -2], "rim": {"card": "fffaea", "grow": 5, "shrink": 3, "fill_holes": True, "shade": "dcc391", "line": "6a4a22", "shadows": [["c8a160", [5, 4]], ["a87c40", [2, 2]]]}},
        "ribbon": {"at": [MX, 150], "halves": list(HALVES), "middle": 159, "size": 46, "smallest": 34},
        "tag": {"box": [MX, 176, 0, 13], "middle": 183, "pad": 6},
        "order": {"box": [20, 13, 102, 34], "words": [26, 19, 94, 24], "line": 7.2, "pin": [71, 13]},
        "stamp": [377, 77], "prints": [309, 79],
        # The ways' boards by how many there are, their corners; what lies on
        # one is measured down from its corner. One alone lies across the
        # middle, and what was there makes room (`alone`): the ribbon goes up
        # so much, the tag under the stamp, the gains down the page's two sides.
        "ways": {"at": {"1": [[63, 169]], "2": [[14, 88], [273, 88]], "4": [[14, 12], [273, 12], [14, 82], [273, 82]]},
                 "size": {"left": [139, 64], "right": [139, 64], "alone": [300, 38]},
                 "flag": {"left": [26, 2], "right": [289, 2], "alone": [79, 3]}, "name": {"left": [40, 3, 101, 12], "right": [303, 3, 98, 12], "alone": [95, 4, 153, 12]},
                 "words": {"left": [27, 17, 114], "right": [287, 17, 113], "alone": [80, 17, 168]},
                 "skills": {"left": [46, 84, 122], "right": [306, 344, 382], "alone": [265]}, "picture": {"left": 41, "right": 41, "alone": 19}, "said": 57, "room": 37, "beside": 14, "line": 6.8},
        "gains": {"middle": 200, "left_ends": MX - 14, "right_starts": MX + 14, "icon": 7, "word": 18, "gap": 11, "size": 20},
        "alone": {"ribbon_up": 12, "tag": [347, 99], "gains": {"left": 24, "right": 290, "rows": [120, 136]}},
        "flying": {"post": [[146, 24, 0], [128, 62, 1], [62, 78, 2], [286, 22, 1], [404, 84, 0], [100, 70, 3]], "leaf": [[136, 42, 0], [292, 60, 1], [24, 82, 2], [276, 12, 3]]},
        "large": {"scale": 1.35, "with_ways": {"mark_up": 10, "hand_stamp": None, "prints": None, "flying_above": 60}, "gains_size": 24, "order": None},
    })


def check(out, name):
    """Every name of the json is a picture, whole and on the page; every row holds a finger."""
    doc = json.load(open(os.path.join(out, name + ".json")))
    for key in ("places", "stamps", "strips", "slices"):
        for layer, v in doc[key].items():
            size = Image.open(os.path.join(out, layer)).size
            if key == "places":
                assert 0 <= v[0] and 0 <= v[1] and v[1] + size[1] <= H, layer
            if key == "strips":
                assert size == (v[0] * v[2], v[1]), layer
            if key == "slices":
                assert v[0] + v[2] < size[0] and v[1] + v[3] < size[1], layer
    if name == "journal":
        for n, ch in doc["marks"]["chapters"].items():
            assert all(l in doc["places"] for l in ch["layers"] + ch["marks"]), n
        assert min(doc["marks"][k]["row"] for k in ("list",)) * S >= 44


if __name__ == "__main__":
    OUT_DIR = sys.argv[1]
    DESK, _, PAGES = book()
    CLEAN = DESK.copy()
    FLAT = Image.new("RGB", (W, H), PAPER[0])
    for page_ in (journal, letters, rankup):
        page_(OUT_DIR)
        check(OUT_DIR, page_.__name__)
