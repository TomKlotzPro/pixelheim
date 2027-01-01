#!/usr/bin/env python3
"""The hero's animal's own page of the courier's book (AnimalScreen): its
layers, drawn in code by the hand of book_art.py. Our own art, CC0.

The page's grid, inks and helpers are book_art.py's, beside this file. Writes
OUT/animal/*.png and OUT/animal.json, in book.json's shape: "places" a layer's
top left corner on the 427 by 240 page, "stamps" the pixel of a layer that
stands on its mark, "marks" where everything stands and is written.

home_<kind>.png is the ground each of the nine stands on, one a kind;
path_<foot>_<ink>.png the five prints that lead to its next age, whole, for the
game to cut: one a level.

Run from godot/: python3 tools/animal_art.py [OUT] (needs Pillow).
"""
import json
import math
import os
import random
import sys

from PIL import Image

import book_art as book
from book_art import (AND, CARD, FADED, FEATHER, INK, LAMP, MX, MY, OR, PAPER, PENCIL, PENCIL_PALE, SUB, TALL, WIDE, blank, blob, box_of,
                      cel, disc, dots, grow, hatch, hx, limb, line_of, mark, mix, noise, over, part, peak, pen, poly, put, rag, ramp, ring, sheet, shift,
                      shrink, slip, spline, sprite, stamp, stroke, wash)

# Where the animal stands, its feet.
X, FOOT = 112, 118
# The five prints' middles, and the ring of the age they lead to.
PRINTS = [(235, 36), (263, 31), (291, 36), (319, 31), (347, 36)]
NEXT = (389, 32)
SEATS = {"bite": (251, 79), "coat": (316, 79), "breath": (381, 79)}
BEADS = 18
CARD_BOX = (224, 161, 409, 209)
WOOD = ramp("d2a066 a87440 7a4e28 553318")
STONE = ramp("e8ddc4 c8b998 9d8c70 74634c")
LEAF = ramp("a9c26a 7d9a4a 557438 3a5228")


def lay(img: Image.Image, name: str, box: tuple = None) -> None:
    book.lay(img, "animal/%s.png" % name, box)


def stamped(img: Image.Image, name: str) -> None:
    mark(img, "animal/%s.png" % name, MX, MY)


# ---- the ground each kind stands on ------------------------------------------------

def light(img: Image.Image, x: int, y: int, r: float, tones: list) -> None:
    """A low sun or a moon, washed in, and the pen's broken line round it."""
    wash(img, AND(grow(disc(x, y, r), 3), over(noise(6, 15), 96)), tones[0], 0.55)
    wash(img, disc(x, y, r), tones[1], 0.72)
    wash(img, disc(x - r * 0.06, y, r * 0.79), tones[2], 0.7)
    dots(img, ring(x, y, r), tones[3], 7, 2)


SUN, MOON, EMBER = ramp("f0c877 f5cf7e fbe3a4 b98a4a"), ramp("b9c0dc d3d8ea f6f2e2 7d86ac"), ramp("e8a06a f0b47a f8d09a a8603a")


def airy(img: Image.Image, color: tuple, k: float, seed: int, level: int = 118, top: int = 16) -> None:
    """The sky let in round the light, in loose patches."""
    wash(img, AND(AND(disc(X, 62, 93, 50), box_of(18, top, 207, 112)), rag(seed, level, 22)), color, k)


def ranges(img: Image.Image, rows: list, k: float = 0.62, foot: int = 90, into: tuple = hx("e6d3a0")) -> None:
    """Peaks far off, (wide, tall, seed, left), the paper in them."""
    for wide, tall, seed, at in rows:
        art = peak(wide, tall, seed)
        px = art.load()
        for j in range(art.height):
            for i in range(art.width):
                if px[i, j][3]:
                    px[i, j] = mix(px[i, j], into, k) + (255 if px[i, j][3] == 255 else 90,)
        img.alpha_composite(art, (at, foot - tall))


def hills(img: Image.Image, rows: list) -> None:
    """The ground in washes from the far one to the near, each (the heights of
    its top from left to right, tone, how much of it)."""
    clip = AND(disc(X, 92, 96, 44), box_of(16, 40, 210, 125))
    for i, (tops, tone, k) in enumerate(rows):
        step = 192.0 / (len(tops) - 1)
        hill = poly(spline([(16 + step * j, top) for j, top in enumerate(tops)], 8) + [(208, 126), (16, 126)])
        wash(img, AND(AND(hill, clip), over(noise(7, 60 + i * 9 + tops[1]), 34)), hx(tone), k)


def sward(img: Image.Image, tone: str, line: str, blades: tuple, seed: int = 4, wide: int = 62, tall: tuple = (2, 6), many: int = 46) -> None:
    """What is underfoot: a worn patch hatched, and its blades."""
    grass = AND(disc(X, FOOT + 1, wide, 4.6), over(noise(5, 17 + seed), 78))
    put(img, grass, hx(tone))
    hatch(img, grass, hx(line), 3)
    rnd = random.Random(seed)
    for _ in range(many):
        x, y = X + rnd.randrange(-wide - 12, wide + 14), FOOT + rnd.randrange(0, 6)
        stroke(img, [(x, y), (x + rnd.choice((-1, 0, 1)), y - rnd.randrange(*tall))], hx(rnd.choice(blades)))


def house(img: Image.Image, x: int, foot: int, wide: int, tall: int, roof: str, walls: tuple = ("efdcae", "dcc28e")) -> None:
    """A roof of the village far off, the paper in it, somebody home."""
    wall, top = box_of(x, foot - tall, x + wide, foot), poly([(x - 2, foot - tall), (x + wide / 2, foot - tall - wide * 0.55), (x + wide + 2, foot - tall)])
    put(img, wall, hx(walls[0]))
    put(img, AND(wall, box_of(x + wide * 2 // 3, foot - tall, x + wide, foot)), hx(walls[1]))
    put(img, top, hx(roof))
    put(img, SUB(top, shift(top, 2, 1)), mix(hx(roof), PAPER[0], 0.35))
    for m in (wall, top):
        dots(img, [p for p in outline(m)], FADED)
    put(img, box_of(x + wide // 2 - 1, foot - tall + 3, x + wide // 2, foot - tall + 5), hx("f0a040"))


def outline(m: Image.Image) -> list:
    edge = SUB(grow(m), m)
    px, box = edge.load(), edge.getbbox()
    return [(x, y) for y in range(box[1], box[3]) for x in range(box[0], box[2]) if px[x, y]]


BOWL = """
.KKKKKKKKKKKK.
KssSSSSsssuuuK
KRKKKKKKKKKKqK
KRrrRRRRRRRqqK
.KRrRRRRRRqqK.
..KKKKKKKKKK..
"""


def dog(img: Image.Image) -> None:
    """The village's edge at evening, a kennel too small for what it will be."""
    light(img, 138, 58, 41, SUN)
    ranges(img, [(30, 17, 3, 20), (34, 20, 15, 168)], 0.68, 82)
    hills(img, [((84, 80, 82, 79, 83), "c9cf9c", 0.6), ((96, 92, 96, 91, 95), "b3c285", 0.6), ((110, 106, 110, 105, 109), "98b074", 0.6)])
    for x, foot, wide, tall, roof in ((150, 82, 11, 7, "c8745a"), (164, 84, 14, 9, "b9604a"), (181, 83, 10, 7, "c98a5c")):
        house(img, x, foot, wide, tall, roof)
    # The fence that leads there.
    for i in range(7):
        x = 196 - i * 11
        y = 92 + i * 1.6
        stroke(img, [(x, y), (x, y + 6 + i * 0.4)], hx("7a5a34"))
        if i < 6:
            stroke(img, [(x, y + 2), (x - 11, y + 3.6)], hx("9a7a4a"))
    sward(img, "7d8a52", "3f4a2a", ("5f8440", "3f6236", "3a2414"))
    # The kennel, its name board still blank.
    wall = box_of(27, 92, 55, 117)
    roof = poly([(22, 93), (41, 76), (60, 93), (57, 97), (41, 83), (25, 97)])
    gable = poly([(28, 93), (41, 82), (54, 93)])
    part(img, OR(wall, gable), ramp("dcae74 b98450 8d5c32 64401f"), 2, INK, True)
    for x in (34, 41, 48):
        stroke(img, [(x, 91), (x, 117)], hx("8d5c32"), 3, 2)
    door = OR(disc(41, 106, 7.4), box_of(34, 106, 48, 117))
    part(img, door, ramp("4a3020 3a2416 2c1a10 20120a"), 2)
    part(img, roof, ramp("d9705a b8503c 8a3528 5e2219"), 2, INK, True)
    stamp(img, sprite(BOWL), 186, 117)


def cat(img: Image.Image) -> None:
    """The top of a wall, by moonlight, over other people's roofs."""
    airy(img, hx("8f95c4"), 0.36, 21, 66)
    light(img, 158, 46, 25, MOON)
    for x, y in ((40, 34), (72, 26), (101, 40), (194, 76), (56, 52), (128, 24), (30, 60)):
        dots(img, [(x, y)], hx("fffbe6"))
        dots(img, [(x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)], hx("cfd2e8"))
    hills(img, [((88, 86, 88, 86, 88), "9fa3bf", 0.5)])
    for x, foot, wide, tall, roof in ((22, 104, 22, 11, "7d6f96"), (48, 106, 17, 9, "93708a"), (144, 106, 19, 10, "8a6f92"), (170, 104, 25, 12, "75698f")):
        house(img, x, foot, wide, tall, roof, ("b9b0bd", "9a91a8"))
    # A chimney that still smokes.
    part(img, box_of(184, 78, 189, 87), ramp("b08a86 8e6c70 6a4e58 4c3844"), 1)
    for x, y, r in ((189, 72, 2.4), (193, 67, 3), (191, 60, 3.6)):
        wash(img, disc(x, y, r), hx("f3ecdc"), 0.7)
    wall = poly([(18, 113)] + [(x, 112 + (x // 23) % 2) for x in range(24, 204, 6)] + [(207, 113), (207, 126), (18, 126)])
    part(img, wall, STONE, 2, INK)
    for x in range(24, 204, 19):
        stroke(img, [(x, 114), (x + (x % 3) - 1, 119)], hx("8d7c60"))
        stroke(img, [(x + 9, 120), (x + 9, 125)], hx("8d7c60"))
    dots(img, [(x, 119) for x in range(19, 207) if x % 19 not in (3, 11)], hx("8d7c60"))
    for x, side in ((24, 1), (31, 1), (198, -1)):  # ivy over the edge
        for i, (dx, dy) in enumerate(((0, 0), (3, 3), (-1, 6), (2, 9))):
            put(img, disc(x + dx * side, 112 + dy, 1.8), LEAF[2 if i % 2 else 1])
            dots(img, [(x + dx * side - 1, 111 + dy)], LEAF[0])
    wool = disc(184, 107, 5.6)
    part(img, wool, ramp("f0887a cc4c44 94302e 641e20"), 2)
    for a in (-3, 0, 3):
        stroke(img, [(180, 107 + a), (184, 104 + a), (188, 106 + a)], hx("f6a898"))
    stroke(img, [(179, 110), (170, 113), (160, 111), (150, 114), (141, 112)], hx("b83a34"))


SHIRT = """
...KKKK...KKKK...
.KKWWWWKKKWWWWKK.
KWWWWWWWWWWWWWWWK
KWWWWWWWWWWWWWwwK
KWWwWWWWWWWWWWwWK
.KKKWWWWWWWWWwKK.
...KWWWWWWWWWwK..
...KWWWWWWWWKK...
...KWWWWWWWK.....
...KWWWWWWK......
...KWWWWWWK......
...KWwWWWWWK.....
...KwwwWWWWWKK...
...KKKKKKKKKKK...
"""


def ram(img: Image.Image) -> None:
    """The high pastures, and the washing somebody left there."""
    light(img, 74, 50, 33, SUN)
    ranges(img, [(52, 38, 11, 128), (40, 30, 3, 20), (66, 52, 7, 142), (44, 28, 2, 92)], 0.5, 88)
    hills(img, [((88, 86, 90, 84, 86), "c9cf9c", 0.6), ((100, 97, 102, 95, 97), "b9c48c", 0.6), ((111, 108, 112, 106, 108), "9fb07c", 0.6)])
    ledge = blob([(20, 119), (36, 114), (70, 116), (112, 114), (154, 116), (188, 112), (205, 118), (200, 127), (112, 128), (24, 127)])
    part(img, ledge, STONE, 2, hx("74634c"))
    hatch(img, AND(shrink(ledge, 2), over(noise(8, 5), 128)), STONE[2], 4)
    sward(img, "8b9a5a", "55663a", ("6f9048", "4d6c36"), 9, 56, (2, 5), 30)
    for x in (26, 58):
        part(img, box_of(x, 80, x + 1, 117), WOOD, 1)
    stroke(img, [(27, 83), (42, 87), (58, 83)], hx("6b4a2c"))
    stamp(img, sprite(SHIRT), 43, 94)
    for x in (37, 48):
        stroke(img, [(x, 85), (x, 88)], hx("b03a1e"))
    for x, y, r in ((186, 110, 5), (194, 113, 3.4), (179, 114, 2.4)):
        part(img, disc(x, y, r, r * 0.8), STONE, 1)


def dragonet(img: Image.Image) -> None:
    """Warm ash, the shell it came out of, and the mountain it is from."""
    airy(img, hx("e08a5a"), 0.24, 33, 112)
    light(img, 120, 58, 41, EMBER)
    ranges(img, [(40, 24, 3, 20), (36, 22, 15, 168)], 0.5, 90, hx("dcb08a"))
    cone = poly([(128, 92), (150, 62), (156, 58), (164, 58), (170, 63), (194, 92)])
    wash(img, cone, hx("a8705a"), 0.75)
    wash(img, AND(cone, poly([(160, 58), (170, 62), (194, 92), (166, 92)])), hx("6d4440"), 0.5)
    stroke(img, [(128, 92), (150, 62), (156, 58), (164, 58), (170, 63), (194, 92)], hx("6d4440"))
    for path in ([(160, 59), (158, 68), (162, 76), (159, 86)], [(163, 60), (168, 70), (172, 80)]):
        stroke(img, path, hx("e0562a"))
    for x, y, r in ((162, 51, 4), (168, 45, 5.4), (176, 38, 6.6), (186, 33, 5)):
        wash(img, disc(x, y, r), hx("b79a8c"), 0.5)
    hills(img, [((92, 90, 93, 90, 92), "d8a982", 0.6), ((102, 99, 103, 98, 101), "c08a68", 0.6), ((112, 109, 113, 108, 111), "9a6a54", 0.6)])
    sward(img, "7c5548", "4a2e2a", ("6d4440", "4a2e2a", "b05a3a"), 12, 60, (1, 4), 30)
    for x, y in ((68, 121), (88, 119), (150, 121), (132, 119), (171, 118)):
        dots(img, [(x, y), (x + 1, y)], hx("ffb04a"))
        dots(img, [(x, y + 1), (x + 1, y + 1)], hx("d8502a"))
    shell = ramp("fff6e0 ecdcba c4a98a 8d7058")
    low = SUB(disc(40, 111, 11, 9.5), poly([(26, 98), (54, 98), (54, 107), (50, 111), (46, 106), (41, 111), (36, 106), (32, 111), (26, 106)]))
    part(img, low, shell, 2, INK, True)
    cap = AND(disc(60, 117, 7, 6), poly([(50, 108), (70, 108), (70, 117), (66, 114), (62, 119), (58, 114), (54, 119), (50, 116)]))
    part(img, cap, shell, 1, INK)
    for x, y in ((36, 114), (43, 117), (47, 113), (60, 113)):
        put(img, disc(x, y, 1.1), hx("c97a52"))


def fir(img: Image.Image, x: int, foot: int, tall: int, tones: list, k: float) -> None:
    """A fir in the distance, let into the paper."""
    for i in range(4):
        top, wide = foot - tall + i * tall * 0.2, tall * (0.14 + 0.075 * i)
        skirt = poly([(x, top), (x + wide, top + tall * 0.34), (x + wide * 0.4, top + tall * 0.3), (x - wide * 0.4, top + tall * 0.3), (x - wide, top + tall * 0.34)])
        wash(img, skirt, tones[1], k)
        wash(img, AND(skirt, box_of(x, 0, WIDE - 1, TALL - 1)), tones[2], k * 0.6)
        stroke(img, [(x - wide, top + tall * 0.34), (x - wide * 0.4, top + tall * 0.3), (x + wide * 0.4, top + tall * 0.3), (x + wide, top + tall * 0.34)], tones[3])
    stroke(img, [(x, foot), (x, foot - tall * 0.2)], hx("6b4a2c"))


HIVE = """
.....KK.....
...KKyyKK...
..KYyyyyzK..
.KKKKKKKKKK.
.KYyyyyyyzK.
KKKKKKKKKKKK
KYyyyKKyyyzK
KyyyKNNKyyzK
KKKKKNNKKKKK
.KyyyKKyyzK.
.KKKKKKKKKK.
..KyyyyzzK..
...KKKKKK...
"""


def bear(img: Image.Image) -> None:
    """Firs, a fallen log, and a hive that won't be there long."""
    light(img, 92, 54, 37, SUN)
    ranges(img, [(44, 30, 11, 134), (36, 22, 8, 166)], 0.6, 84)
    hills(img, [((84, 81, 85, 80, 83), "c3cb9a", 0.6), ((97, 94, 98, 93, 96), "a5b580", 0.6), ((110, 107, 111, 106, 109), "859d68", 0.6)])
    far, near = ramp("c2cfa0 94a97c 74896a 7a8a62"), ramp("8fa86a 64844c 46643c 33482c")
    for x, foot, tall in ((28, 92, 30), (44, 90, 24), (152, 90, 26), (172, 93, 32), (136, 88, 18)):
        fir(img, x, foot, tall, far, 0.75)
    fir(img, 187, 108, 54, near, 0.9)
    fir(img, 37, 110, 52, near, 0.9)
    sward(img, "6f7d4a", "3a4628", ("5f8440", "3f6236", "3a2414"), 6, 64)
    log = limb([(158, 117, 5.2), (176, 116, 5.4), (196, 114, 5.2)])
    part(img, log, WOOD, 3, INK, True)
    for y in (113, 117):
        stroke(img, [(162, y + 1), (176, y), (192, y - 1)], WOOD[2], 6, 3)
    part(img, disc(197, 114, 4, 5.4), ramp("f2d6a0 dcb478 b48a50 8a6434"), 1)
    dots(img, ring(197, 114, 2.2, 3), hx("8a6434"))
    stroke(img, [(24, 60), (40, 58), (54, 61), (61, 60)], INK)
    stroke(img, [(24, 61), (40, 59), (54, 62)], hx("7a4e28"))
    stroke(img, [(50, 62), (50, 66)], INK)
    stamp(img, sprite(HIVE), 50, 73)
    for x, y in ((64, 68), (60, 82), (40, 84)):
        dots(img, [(x, y), (x + 1, y)], hx("d9a441"))
        dots(img, [(x + 2, y)], INK)
        dots(img, [(x, y - 1)], hx("cfd8e4"))


def griffin(img: Image.Image) -> None:
    """A ledge over the sea, and the nest it no longer fits."""
    light(img, 78, 50, 32, SUN)
    sea = AND(disc(X, 92, 96, 44), box_of(16, 76, 210, 126))
    wash(img, sea, hx("a9c4cc"), 0.6)
    for y, step in ((78, 5), (82, 7), (87, 9), (93, 11)):
        dots(img, [(x, y) for x in range(24, 202) if (x + y * 3) % (step * 2) < step], hx("7fa2ae"))
    stroke(img, [(20, 76), (206, 76)], hx("7d98a4"))
    for left, right, top, seed in ((150, 205, 50, 4), (21, 42, 66, 7), (138, 148, 74, 9)):
        rnd, edge, x = random.Random(seed), [], left
        while x < right:
            edge.append((x, top + rnd.randrange(0, 9)))
            x += rnd.randrange(5, 12)
            edge.append((min(x, right), edge[-1][1] + rnd.randrange(-1, 2)))
        cliff = poly([(left - 1, 91)] + edge + [(right + 2, 91)])
        cel(img, cliff, ramp("efe0bd d8c49c b9a27a 9a845f"), 4)
        for x0, y0 in edge[1::2]:  # a crack at each step, and the shade it throws
            crack = poly([(x0, y0 + 1), (x0 + 4, y0 + 3), (x0 + 2, 90), (x0 - 1, 90)])
            wash(img, AND(crack, cliff), hx("9a845f"), 0.55)
            stroke(img, [(x0, y0 + 2), (x0 - 1, 89)], hx("8a7454"), 5, 2)
        for (x0, y0), (x1, y1) in zip(edge[::2], edge[1::2]):  # turf on top
            stroke(img, [(x0, y0), (x1, y1)], hx("8fa05c"))
            stroke(img, [(x0, y0 + 1), (x1 - 1, y1 + 1)], hx("b3c07c"))
        stroke(img, [(left - 4, 92), (right + 4, 92)], hx("fbf6e6"), 5, 2)
    for x, y, r in ((36, 40, 5), (44, 37, 7), (54, 40, 6), (120, 30, 5), (129, 27, 7), (139, 31, 5), (100, 58, 4), (108, 56, 5)):
        wash(img, AND(disc(x, y, r), box_of(0, 0, WIDE - 1, y + 2)), hx("fffaea"), 0.85)
    for x, y in ((62, 34), (70, 30), (168, 34)):  # gulls, a long way down
        stroke(img, [(x - 3, y - 1), (x - 1, y), (x, y + 1), (x + 1, y), (x + 3, y - 1)], FADED)
    ledge = blob([(20, 120), (30, 114), (66, 113), (112, 115), (160, 113), (196, 113), (206, 119), (200, 128), (112, 128), (24, 128)])
    part(img, ledge, STONE, 2, hx("74634c"))
    hatch(img, AND(shrink(ledge, 2), over(noise(8, 5), 128)), STONE[2], 4)
    nest = poly([(22, 110), (60, 108), (57, 118), (48, 121), (33, 121), (25, 118)])
    part(img, nest, WOOD, 2, INK, True)
    rnd = random.Random(8)
    for _ in range(34):
        x, y = rnd.randrange(22, 58), rnd.randrange(108, 121)
        stroke(img, [(x, y), (x + rnd.choice((-7, 7)), y + rnd.randrange(-2, 3))], rnd.choice((WOOD[0], WOOD[1], WOOD[3], hx("e4c088"))))
    for x, y in ((33, 107), (41, 106), (48, 108)):
        part(img, SUB(disc(x, y, 4, 4.4), poly([(x - 6, y - 7), (x + 6, y - 7), (x + 6, y - 2), (x + 3, y), (x, y - 3), (x - 3, y), (x - 6, y - 2)])), ramp("fffaea e6ddc4 c0b294 8e8068"), 1)
    stamp(img, sprite(FEATHER, INK), 186, 113)


def owl(img: Image.Image) -> None:
    """A bough before the moon. Nobody else is up."""
    airy(img, hx("7f88bd"), 0.42, 27, 70)
    light(img, 112, 60, 41, MOON)
    for x, y in ((40, 30), (56, 62), (62, 24), (168, 26), (182, 48), (194, 32), (174, 78), (34, 78), (150, 20)):
        dots(img, [(x, y)], hx("fffbe6"))
        dots(img, [(x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)], hx("cfd2e8"))
    far = ramp("aab2c8 8790ae 6b7496 6b7496")
    for x, foot, tall in ((62, 108, 30), (76, 110, 22), (150, 109, 26), (166, 108, 34), (182, 110, 24)):
        fir(img, x, foot, tall, far, 0.5)
    bark_ = ramp("b08a62 84603e 5c3f28 3c2819")
    trunk = poly([(17, 40), (20, 30), (22, 38), (26, 23), (29, 36), (33, 29), (35, 42), (37, 56), (34, 78), (38, 104), (46, 126), (17, 126)])
    part(img, trunk, bark_, 4, INK)
    bough = limb([(30, 104, 7), (48, 113, 6), (80, 118, 5.4), (112, 120, 5), (150, 118, 4.2), (178, 113, 3), (200, 106, 1.4)])
    part(img, bough, bark_, 3, INK)
    put(img, AND(grow(trunk), box_of(28, 100, 37, 112)), bark_[1])
    for pts in ([(23, 42), (26, 60), (23, 92), (27, 122)], [(31, 38), (30, 56), (32, 84)], [(50, 112), (82, 117), (110, 119)], [(120, 121), (150, 119), (172, 114)]):
        stroke(img, pts, bark_[2], 9, 4)
    part(img, disc(27, 72, 5.4, 8), ramp("3c2819 2c1c12 20140c 180e08"), 1, bark_[3])
    dots(img, [(25, 71), (29, 71)], hx("f6dc8a"))  # somebody is, after all
    twig = [(168, 115), (180, 121), (190, 120)]
    stroke(img, twig, INK)
    for x, y, turn in ((176, 109, 0), (188, 105, 1), (198, 103, 0), (186, 121, 1), (194, 119, 0), (64, 110, 1), (154, 112, 0)):
        leaf = blob([(x - 5, y), (x - 1, y - 3), (x + 4, y - (1 if turn else -1)), (x, y + 2)], 5)
        part(img, leaf, ramp("a8b98a 74906a 4f6c54 35483c"), 1, INK)


TOADSTOOLS = """
......KKKK.....
.....KrWRRK....
....KRRRRWqK...
....KKKKKKKK...
......KWwK.....
.KKKK.KWwK.....
KrWRqKKWwK.....
KKKKKKKWwK.....
..KWwKKWwK.....
"""


def fern(img: Image.Image, x: int, y: int, lean: int, tall: int, tones: tuple) -> None:
    stem = line_of([(x, y), (x + lean * tall * 0.25, y - tall * 0.7), (x + lean * tall * 0.75, y - tall)])
    for i, (sx, sy) in enumerate(stem):
        if i % 3 == 1:
            reach = max(1, round((1 - i / len(stem)) * tall * 0.32))
            stroke(img, [(sx, sy), (sx - reach, sy + reach // 2)], tones[1])
            stroke(img, [(sx, sy), (sx + reach, sy + reach // 2)], tones[0])
    dots(img, stem, tones[2])


def fox(img: Image.Image) -> None:
    """Birches in October. It was never here."""
    light(img, 128, 54, 37, EMBER)
    airy(img, hx("e8a24a"), 0.3, 41, 124, 14)
    hills(img, [((86, 83, 87, 82, 85), "e2c890", 0.65), ((98, 95, 99, 94, 97), "d6a866", 0.6), ((111, 108, 112, 107, 110), "b98a4e", 0.6)])
    for x in (76, 92, 148, 162):  # those far off, in the wash
        wash(img, poly([(x, 26), (x + 3, 26), (x + 4, 92), (x - 1, 92)]), hx("fbf3da"), 0.8)
        for y in range(34, 90, 11):
            dots(img, [(x + (y % 3), y), (x + 1 + (y % 3), y)], hx("a98f68"))
    for x, wide, seed in ((30, 9, 2), (186, 10, 5)):
        trunk = poly([(x, 34), (x + wide - 2, 34), (x + wide, 70), (x + wide + 2, 119), (x - 2, 119), (x, 70)])
        part(img, trunk, ramp("fffdf2 f4ead0 cdbd9c 9a8a70"), 3, INK)
        rnd = random.Random(seed)
        for y in range(38, 114, 6):
            a = x + rnd.randrange(0, wide - 3)
            stroke(img, [(a, y), (a + rnd.randrange(2, 5), y)], rnd.choice((INK, hx("6b4a2c"))))
    rnd = random.Random(3)
    gold = [hx(tone) for tone in ("b8642a", "d98a34", "e8a840", "f0c860")]
    for turn, tone in enumerate(gold):  # the dark ones first
        for x, y, wide, tall in ((36, 43, 17, 11), (186, 44, 19, 11), (55, 37, 8, 5), (166, 37, 7, 5)):
            for _ in range(round(wide * (2.2 - turn * 0.5))):
                a, far = rnd.uniform(0, 2 * math.pi), rnd.random() ** 0.6
                at = (round(x + wide * far * math.cos(a) - turn), round(y + tall * far * math.sin(a) - turn))
                if 18 <= at[0] <= 202 and at[1] >= 31:
                    put(img, poly([(at[0], at[1] + 1), (at[0] + 2, at[1]), (at[0] + 4, at[1] + 1), (at[0] + 2, at[1] + 2)]), tone)
    for _ in range(14):  # and those on their way down
        x, y = rnd.randrange(26, 200), rnd.randrange(40, 108)
        dots(img, [(x, y), (x + 1, y)], rnd.choice(gold[1:]))
    sward(img, "a8743c", "6b4020", ("c98a3c", "8a5424", "6b7a38"), 15, 62, (2, 5), 34)
    for x, lean, tall in ((54, 1, 22), (50, -1, 17), (58, 1, 13), (176, -1, 19), (180, 1, 14)):
        fern(img, x, 120, lean, tall, (hx("b8a044"), hx("8a7c34"), hx("5c5426")))
    for x, y in ((74, 121), (94, 118), (134, 121), (152, 119), (118, 122)):
        put(img, disc(x, y, 1.4, 1), hx(("e0562a", "e8a840", "c9702c")[x % 3]))
    stamp(img, sprite(TOADSTOOLS), 168, 116)


def lion(img: Image.Image) -> None:
    """Long grass, a flat stone in the sun, and it is taken."""
    light(img, 112, 58, 44, SUN)
    hills(img, [((84, 82, 85, 82, 84), "ecd28e", 0.7), ((97, 94, 98, 93, 96), "e0bc68", 0.65), ((109, 106, 110, 105, 108), "c99c4c", 0.6)])
    for x, foot, k in ((38, 84, 1.0), (184, 83, 0.8), (160, 82, 0.5)):  # the trees there are flat
        stroke(img, [(x, foot), (x - 1 * k, foot - 12 * k), (x - 8 * k, foot - 20 * k)], hx("7a5a34"))
        stroke(img, [(x, foot - 8 * k), (x + 7 * k, foot - 19 * k)], hx("7a5a34"))
        for dx, dy, r in ((-9, -22, 9), (6, -22, 11), (-1, -26, 8)):
            crown = disc(x + dx * k, foot + dy * k, r * k, 3.4 * k)
            put(img, crown, hx("a8a45a"))
            put(img, SUB(crown, shift(crown, 0, -1)), hx("7d7c40"))
    stone = blob([(34, 121), (48, 114), (84, 112), (128, 113), (172, 112), (190, 118), (186, 127), (112, 128), (40, 127)])
    part(img, stone, ramp("f4e2b8 dcc28c b0925e 7d633c"), 2, hx("7d633c"))
    hatch(img, AND(shrink(stone, 2), over(noise(8, 5), 128)), hx("b0925e"), 4)
    rnd = random.Random(11)
    tones = (hx("f0d27a"), hx("d8ac48"), hx("b58432"), hx("8a6024"))
    for side in (-1, 1):
        for _ in range(64):
            x = X + side * rnd.randrange(58, 94)
            tall = rnd.randrange(8, 26) * (0.55 + abs(x - X) / 130)
            stroke(img, [(x, 124), (x + rnd.choice((-1, 1)), 124 - tall * 0.6), (x + side * rnd.randrange(0, 4) + rnd.choice((-1, 2)), 124 - tall)], rnd.choice(tones))
    for x, y in ((28, 98), (39, 95), (196, 97), (186, 101)):  # its ears of grain
        put(img, limb([(x, y, 1.2), (x + 1, y - 5, 0.8)]), hx("f4e0a0"))


HOMES = {"dog": dog, "cat": cat, "ram": ram, "dragonet": dragonet, "bear": bear, "griffin": griffin, "owl": owl, "fox": fox, "lion": lion}


# ---- the prints that lead to its next age --------------------------------------------

PAW = """
....##...##....
...####.####...
...####.####...
...####.####...
.##.##...##.##.
####.......####
####..###..####
.###.#####.###.
....#######....
...#########...
...#########...
...#########...
....###.###....
"""
SMALL_PAW = """
..#.#..
#.#.#.#
#.....#
..###..
.#####.
.#####.
"""


def inked(rows: str, x: float, y: float, turned: bool) -> Image.Image:
    """A shape drawn by hand, upright or lying with its head to the right."""
    lines = rows.strip("\n").split("\n")
    art = Image.new("L", (max(map(len, lines)), len(lines)), 0)
    art.putdata([255 if c == "#" else 0 for line in lines for c in line.ljust(art.width, ".")])
    if turned:
        art = art.rotate(-90, expand=True)
    m = blank()
    m.paste(art, (round(x - art.width / 2), round(y - art.height / 2)))
    return m


def paw(x: float, y: float, turn: float) -> Image.Image:
    return inked(PAW, x, y, abs(turn) < 1)


def talon(x: float, y: float, turn: float) -> Image.Image:
    m = disc(x, y, 1.9)
    for way, far in ((-0.72, 7.4), (0, 8.4), (0.72, 7.4), (math.pi, 5.6)):
        tip = (x + far * math.cos(turn + way), y + far * math.sin(turn + way))
        m = OR(m, limb([(x, y, 1.5), ((x + tip[0]) / 2, (y + tip[1]) / 2, 1.3), (tip[0], tip[1], 0.5)]))
    return m


def hoof(x: float, y: float, turn: float) -> Image.Image:
    def at(along: float, across: float) -> tuple:
        return (x + along * math.cos(turn) - across * math.sin(turn), y + along * math.sin(turn) + across * math.cos(turn))
    m = blank()
    for side in (-1, 1):
        m = OR(m, blob([at(*p) for p in ((-5.6, side * 3.2), (-4.4, side * 1.2), (0, side * 1), (6.2, side * 1.6), (3.4, side * 4.6), (-1.6, side * 5.2))], 5))
    return m


def path() -> None:
    """The way on, in pencil, and the five prints on it: to come, full, and the
    one that is filling."""
    img = sheet()
    way = line_of([(218, 42)] + [(x, y + (3 if i % 2 else -3) * 0) for i, (x, y) in enumerate(PRINTS)] + [(366, 31), (NEXT[0] - 14, NEXT[1])])
    dots(img, [(x, y) for x, y in way if all(math.hypot(x - a, y - b) > 9.5 for a, b in PRINTS)], PENCIL, 2, 3)
    for x, y in ((249, 41), (277, 40), (305, 41), (333, 40), (362, 39)):  # pebbles, a blade
        dots(img, [(x, y), (x + 1, y)], PENCIL_PALE)
        dots(img, [(x + 4, y - 1)], PENCIL_PALE)
    r = 12.6
    wash(img, disc(*NEXT, r), hx("fbf0cf"), 0.85)
    dots(img, ring(*NEXT, r), PENCIL, 4, 2)
    lay(img, "path_way")
    turns = [-0.18, 0.18, -0.18, 0.18, -0.12]
    for name, foot in (("paw", paw), ("talon", talon), ("hoof", hoof)):
        pencil, ink, fill = sheet(), sheet(), sheet()
        for (x, y), turn in zip(PRINTS, turns):
            m = foot(x, y, turn)
            wash(pencil, m, hx("e2cfa2"), 0.6)
            put(pencil, SUB(m, shrink(m)), PENCIL)
            put(ink, m, hx("6b4a2c"))
            put(ink, SUB(m, shift(m, -1, -1)), INK)
            put(ink, AND(SUB(shift(m, 1, 1), shift(m, 2, 2)), m), hx("8c6a42"))
            put(fill, m, hx("e8a93a"))
            put(fill, SUB(m, shift(m, -1, -1)), hx("a8641e"))
            put(fill, AND(SUB(shift(m, 1, 1), shift(m, 2, 2)), m), hx("ffdf84"))
        for ink_name, art in (("pencil", pencil), ("ink", ink), ("fill", fill)):
            lay(art, "path_%s_%s" % (foot.__name__, ink_name), (PRINTS[0][0] - 12, 20, PRINTS[-1][0] + 13, 47))


# ---- its three qualities ------------------------------------------------------------------

GUST = """
.....cccc......
...cccWWccc....
..cc......cWc..
..c........cc..
...........cc..
cccccccccccc...
WWWWWWWWcc.....
...............
.ccccccccccc...
...WWWWWWWWcc..
............cc.
.......cc...cW.
.......ccccccc.
.........ccc...
"""
FANGS = """
.qqqqqqqqqqqq.
qrrrrrrrrrrrrq
qRRRRRRRRRRRRq
.WWWmK..KWWWm.
.WWWm.KK.WWWm.
.WWWm.pp.WWWm.
..WWm.pp.WWm..
..WWm....WWm..
..WWm....WWm..
...Wm....Wm...
...W......W...
"""


HORN = """
....SSSSSS....
..SSssssssSs..
.SssstttttssS.
.SsttSSSSttsst
SsstSssssStsst
SstSstttssttst
SstSstSstsStst
SsttSssttsStst
.SstttttssSstt
.SssssSSSssstu
..SsssssssstuN
...sssssssttN.
.....tttttuN..
"""
PLUME = """
.........WWW
.......WWwws
.....WWwWwss
....WwWwwss.
...WwWwwsst.
..WwWwwss...
..WWwwsst...
.WwwWwss....
.WwWwst.....
.Wwsst......
.uu.........
u...........
"""
FIRE = """
.....r......
.....rr.....
....rRr.....
...rRarr..r.
..rRaaRr.rr.
..raayaRrRr.
.rRayyaaRRr.
.rayyYyaaRr.
.rayYWYyaRr.
.rayYWWYaRr.
..rayWWyar..
...rayyar...
....rrrr....
"""
CLAWS = """
.....yyYy....
....yyYyyy...
...yyyyyyyy..
..yyYyYyyYyy.
.yyy.yYy.yyy.
.yyz.yyz..yyz
yyz..yyz..yyz
yyz..yyz..yyz
NNz..NNz..NNz
NN...NN....NN
N....NN....NN
N.....N.....N
"""


def quality(name: str, draw) -> None:
    img = sheet()
    draw(img)
    stamped(img, name)


def coat(img: Image.Image) -> None:
    x, y = MX, MY
    m = poly([(x - 7, y - 6), (x - 3, y - 7), (x + 3, y - 7), (x + 7, y - 6), (x + 6, y), (x + 8, y + 3), (x + 4, y + 3), (x + 4, y + 7), (x + 1, y + 4), (x - 1, y + 8), (x - 3, y + 4), (x - 6, y + 6),
              (x - 5, y + 2), (x - 8, y + 2)])
    part(img, m, ramp("f0c894 cf9860 9a6638 64401f"), 2)
    for a, b in ((-4, -4), (1, -5), (4, -2), (-2, 0), (2, 1)):
        stroke(img, [(x + a, y + b), (x + a + 1, y + b + 2)], hx("7a4e28"))


def scales(img: Image.Image) -> None:
    x, y = MX, MY
    tones = ramp("f09a6a c8583a 8e3428 5c1f1c")
    for row, count in ((2, 3), (1, 2), (0, 3)):
        for i in range(count):
            at = (x + (i - (count - 1) / 2) * 6, y - 5 + row * 5)
            m = AND(disc(*at, 3.6, 4.4), box_of(0, round(at[1]) - 2, WIDE - 1, TALL - 1))
            part(img, m, tones, 1)


def qualities() -> None:
    quality("bite", lambda img: stamp(img, sprite(FANGS, INK), MX, MY))
    quality("bite_horn", lambda img: stamp(img, sprite(HORN, INK), MX, MY))
    quality("bite_claw", lambda img: stamp(img, sprite(CLAWS, INK), MX, MY))
    quality("bite_fire", lambda img: stamp(img, sprite(FIRE, INK), MX, MY))
    quality("coat", coat)
    quality("coat_feather", lambda img: stamp(img, sprite(PLUME, INK), MX, MY))
    quality("coat_scale", scales)
    quality("breath", lambda img: stamp(img, sprite(GUST, INK), MX, MY))
    x, y = MX, MY
    img = sheet()
    dots(img, ring(x, y, BEADS), PENCIL)
    stamped(img, "cord")
    for name, rows, inks in (("bead_empty", HOLE, (PENCIL, hx("efe0b4"))), ("bead_next", HOLE, (LAMP, hx("fff0c4")))):
        img, art = sheet(), sprite(rows)
        px = art.load()
        for j in range(art.height):
            for i in range(art.width):
                if px[i, j][3]:
                    px[i, j] = inks[0 if px[i, j][:3] == INK else 1] + (255,)
        stamp(img, art, x, y)
        stamped(img, name)
    img = sheet()
    stamp(img, sprite(BEAD), x, y)
    stamped(img, "bead")
    # A treat, and the place of the one the next level brings.
    img = sheet()
    stamp(img, sprite(TREAT, INK), x, y)
    stamped(img, "treat")
    img = sheet()
    m = Image.new("L", (WIDE, TALL), 0)
    art = sprite(TREAT, INK).getchannel("A")
    m.paste(art, (x - art.width // 2, y - art.height // 2))
    wash(img, m, hx("e2cfa2"), 0.6)
    put(img, SUB(m, shrink(m)), PENCIL_PALE)
    stamped(img, "treat_empty")


TREAT = """
.WW....WW.
WwwWWWWwws
.wwwwwwww.
WwwsssswwT
.sT....sT.
"""
HOLE = """
.KKK.
KwwwK
KwwwK
KwwwK
.KKK.
"""
BEAD = """
..KKK..
.KYYaK.
KYWyaAK
KYyaaAK
KaaaAAK
.KAAeK.
..KKK..
"""


# ---- what is asked of it, those at home, the card -------------------------------------------

SMALL_TALON = """
...#...
#..#..#
.#.#.#.
..###..
...#...
...#...
..#....
"""
SMALL_HOOF = """
.##.##.
.##.##.
###.###
###.###
###.###
.##.##.
.#...#.
"""


def bullets() -> None:
    """A print before each trick: known, and to come."""
    x, y = MX, MY
    for name, rows in (("paw", SMALL_PAW), ("talon", SMALL_TALON), ("hoof", SMALL_HOOF)):
        m = inked(rows, x, y, False)
        for ink, tone in (("known", hx("6b4a2c")), ("to_come", PENCIL_PALE)):
            img = sheet()
            put(img, m, tone)
            stamped(img, "trick_%s_%s" % (name, ink))


def orders() -> None:
    """What is asked of it: the hero a dot of red wax, it a dot of ink."""
    x, y = MX, MY
    for name in ("free", "close", "back"):
        img = sheet()
        tag = box_of(x - 8, y - 5, x + 8, y + 4, 3)
        put(img, shift(grow(tag), 1, 1), hx("c9ab72"))
        part(img, tag, ramp("fffaea f6e9c6 e0cb9a b99a62"), 1)
        def one(px: float, py: float, r: float, tones: list) -> None:
            put(img, disc(px, py, r + 0.9), INK)
            put(img, disc(px, py, r), tones[1])
            dots(img, [(round(px) - 1, round(py) - 1)], tones[0])
        hero, its = ramp("f08a6a b03a1e"), ramp("c8a070 6b4a2c")
        if name == "free":
            stroke(img, [(x - 6, y + 2), (x - 3, y - 3), (x + 1, y + 2), (x + 4, y - 1)], PENCIL, 1, 1)
            one(x + 5, y - 2, 1.5, its)
        elif name == "close":
            one(x - 3, y, 1.8, hero)
            one(x + 3, y, 1.5, its)
            stroke(img, [(x + 6, y - 3), (x + 7, y), (x + 6, y + 3)], FADED)
        else:
            one(x + 4, y, 1.8, hero)
            one(x - 5, y, 1.5, its)
            stroke(img, [(x - 2, y), (x + 1, y)], FADED, 1, 1)
        stamped(img, "order_" + name)


def seats() -> None:
    """A brass seat for each of those who stay home."""
    x, y = MX, MY
    img = sheet()
    wash(img, shift(disc(x, y, 9.6), 1, 2), hx("5a3a1c"), 0.5)
    put(img, disc(x, y, 9.9), INK)
    cel(img, disc(x, y, 9), ramp("f6dc8a d9a441 8a6420 6a4a16"), 2)
    bowl = disc(x, y, 7.6)
    put(img, bowl, hx("f3dfae"))
    put(img, SUB(bowl, shift(bowl, 2, 2)), hx("d8bd84"))
    dots(img, ring(x, y, 7.8), INK)
    stamped(img, "home_seat")


def chosen() -> None:
    """The pen's round on the ground at its feet, for the little ones and the big."""
    for name, wide, tall in (("round_small", 36, 6), ("round_large", 60, 8)):
        img = sheet()
        for turn, grown in ((0.0, 0.0), (0.5, 1.4)):
            line = [(MX + (wide + grown) * math.cos(a), MY + (tall + grown) * math.sin(a)) for a in (turn + math.tau * i / 90.0 for i in range(97 if grown == 0.0 else 52))]
            stroke(img, line, LAMP)
        stamped(img, name)


def cushion() -> None:
    """Nobody yet: a cushion somebody has beaten into shape, and a bowl that
    has been filled all the same."""
    img = sheet()
    light(img, X, 62, 40, SUN)
    hills(img, [((96, 94, 97, 94, 96), "dcc898", 0.5), ((108, 106, 109, 106, 108), "cdb47c", 0.5)])
    stamp(img, sprite(BOWL), 176, 114)
    wash(img, shift(disc(X, 118, 58, 5), 2, 2), hx("7a5a34"), 0.5)
    wicker = ramp("e0b070 b9834a 8a5a30 5e3b1d")
    back, hollow = disc(X, 101, 53.4, 10.7), disc(X, 101, 47.4, 7.7)
    part(img, back, wicker, 2, INK, True)
    put(img, hollow, hx("5e3b1d"))
    pad = AND(disc(X, 103, 45.4, 7.7), OR(hollow, box_of(60, 101, 164, 112)))
    part(img, pad, ramp("ec8272 c4483e 922e2e 5c1a1e"), 2)
    dent = disc(X + 2, 104, 25, 3.6)  # whoever it was is not far
    put(img, dent, hx("922e2e"))
    put(img, SUB(dent, shift(dent, 0, -1)), hx("dc6a5e"))
    front = AND(SUB(OR(disc(X, 107, 53, 12), AND(box_of(59, 101, 165, 107), back)), disc(X, 98, 49, 12)), box_of(40, 100, 184, 121))
    part(img, front, wicker, 2, INK, True)
    weave = blank()
    for row in range(5):
        dots(weave, [(x, round(102 + row * 3.6 + 9 * math.sqrt(max(0, 1 - ((x - X) / 54.0) ** 2)) - 4)) for x in range(58, 166) if (x // 4 + row) % 2], 255)
    put(img, AND(weave, shrink(front)), wicker[2])
    # Small prints, all the way there and all the way back.
    for i in range(13):
        t = i / 12.0
        px_, py_ = 26 + 172 * t, 199 - 46 * math.sin(t * math.pi) * 0.72 - 6 * t
        m = inked(SMALL_PAW, px_, py_ + (4 if i % 2 else -4), True)
        put(img, m, PENCIL_PALE)
    lay(img, "home_nobody")


def marks() -> dict:
    x0, y0, x1, y1 = CARD_BOX
    with open(os.path.join("assets/ui/book", "book.json"), encoding="utf-8") as file:
        ribbon = json.load(file)["places"]["ribbon.png"]
    return {
        "title": [19, 11, 100, 14], "stand": [X, FOOT], "ground": [19, 12, 186, FOOT - 12], "ribbon_at": [ribbon[0], ribbon[1] - 36], "ribbon": [56, 121, 112, 13], "age": [28, 139, 168, 8],
        "treats": {"words": [130, 12, 76, 8], "last": [200, 26], "step": -13, "most": 4},
        "ages": {"middle": 112, "top": 142, "foot": 184, "alone": 196, "wide": 180}, "others": {"middle": 112, "y": 197, "step": 27, "wide": 160},
        "level": [222, 11, 84, 12], "xp": [272, 13, 98, 9], "prints": [[x - 11, 20, 23, 27] for x, _ in PRINTS], "numbers": [[x, 47] for x, _ in PRINTS], "next": list(NEXT), "next_number": [NEXT[0], 50],
        "comes": [222, 53, 188, 8],
        "seats": {name: list(at) for name, at in SEATS.items()}, "beads": BEADS,
        "tricks": {"at": [227, 121], "step": 8, "words": [234, 62], "level": [298, 26], "head": [222, 109, 100, 7]},
        "orders": {"at": [339, 122], "step": 14, "words": [351, 59], "head": [330, 109, 80, 7]},
        "nine": {"at": [252, 46], "step": [64, 46]},
        "card": {"name": [x0 + 13, y0 + 4, 92, 11], "button": [x0 + 98, y0 + 4, 74, 11], "words": [x0 + 13, y0 + 16, 160, 15], "foot": [x0 + 13, y0 + 34, 160, 9]},
    }


def main() -> None:
    if len(sys.argv) > 1:
        book.OUT = sys.argv[1]
    os.makedirs(os.path.join(book.OUT, "animal"), exist_ok=True)
    for kind, home in HOMES.items():
        img = sheet()
        home(img)
        lay(img, "home_" + kind)
    cushion()
    path()
    qualities()
    bullets()
    orders()
    seats()
    chosen()
    x0, y0, x1, _ = CARD_BOX
    lay(slip(CARD_BOX, (), ((1, 1), (-1, 1), (1, -1), (-1, -1)), 11), "card")
    img = sheet()
    dots(img, [(x, y0 + 32) for x in range(x0 + 13, x1 - 12)], CARD[2])
    lay(img, "card_rule")
    with open(os.path.join(book.OUT, "animal.json"), "w", encoding="utf-8") as out:
        json.dump({"places": book.PLACES, "stamps": book.STAMPS, "strips": {}, "marks": marks()}, out, indent=1)
        out.write("\n")


if __name__ == "__main__":
    main()
