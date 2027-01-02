#!/usr/bin/env python3
"""The hero of the courier's book (the pack, the Stats page, the saves), big, in layers that follow the gear worn,
painted in the hand of the chapters' plates (tools/plates/): a grown person five heads tall, turned to the right, one
hand on their weapon. Every pixel is drawn here, none taken from a sheet; the shapes and the colours answer the world's
hero by the same names.

One art pixel is one pixel, told where it stands on the 427x240 page. The light comes from the upper right (LAMP), the
moon from the left (MOON). What an item's colour dyes is drawn in METAL and split off by those
very tones, so no other part may use them. Needs Pillow. Run from godot/: python3 tools/doll_art.py [folder]
"""
import json
import math
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.append(os.path.join(HERE, "opening"))
from paint import Pic, box, brush, curve, edge, fill, mix, near, oval, poly, shift, stroke  # noqa: E402

W, H = 214, 160
INK, LAMP, MOON = "2a1a26", "ffd98c", "c3d0ec"


def ramp(codes):
    """Four tones, lit to darkest: the lights go to yellow, the shades to plum."""
    return codes.split()


METAL = ramp("fffdf6 dcdae0 a9a6b6 716c82")
# The hero's skin and their hair, as drawn here and as the game may swap them, tone for tone (`swaps`), by the names the
# world's hero has them under (tools/hand/hero.py's `swap`). A skin: the face, the neck in the jaw's shade, the lips, the
# lids shut, and what a hat's shade turns it to.
SKINS = {
    "skin": [ramp("ffe2b8 efb988 cc8a64 94554c"), ramp("cc8a64 a8664f 7c4644 5a3340"), "d98a70", "b5765a", "5a3340"],
    "tan": [ramp("f4c690 d19560 a86a48 743e3a"), ramp("a86a48 8a5040 653638 482634"), "bb6a56", "985e44", "4a2834"],
    "umber": [ramp("d6a06a a9714a 82503c 573032"), ramp("82503c 6a3c34 4c2a2e 361e2a"), "a05a4e", "7a4838", "36202c"],
    "cocoa": [ramp("aa7850 7c5038 5d3a30 3c2229"), ramp("5d3a30 4a2c29 362026 281825"), "7e4842", "56352c", "281824"],
}
HAIRS = {
    "chestnut": ramp("c08a58 87553a 5e3934 3c2530"), "hair": ramp("f2a45c c8622e 8e3a2a 57242c"), "jet": ramp("7b7690 474159 2f2a42 1f1a2e"),
    "straw": ramp("fbe29a d9aa57 a07443 694838"), "silver": ramp("f8f7f8 cbcad8 9693ae 625e7e"),
}
SKIN, NECK_SKIN, LIPS, LIDS, SHADE = SKINS["skin"]
HAIR = HAIRS["chestnut"]
# How they wear it, by hero.py's names (HAIR): the first is the one drawn when nobody chose.
CUTS = ["tousled", "braid", "curls", "bun"]
CUT = CUTS[0]
LINEN = ramp("fff6e0 e8dac6 bcabac 87798c")
MOSS = ramp("b7a56c 7d7049 585144 38333c")
EARTH = ramp("a98f78 75604f 514142 352b36")
LEATHER = ramp("d79c60 96603c 684036 41282f")
# The cloth of their scarf and of their cloak: the red it is drawn in, and what it is dyed (the country's cloths, kit.py's
# DYES), each in the four reds there are: the scarf's, the crown's mantle's, a knight's and the crown's guard's. Where the
# lamp makes one tone of two reds' shades, they are dyed alike.
CLOTHS = {
    "red": [ramp("ee6a46 c0392f 8a2636 521a30"), ramp("e4603f b42f30 7e2236 4a1830"), ramp("dc6a6c a03040 722238 481830"), ramp("e8705a bc3640 84263a 501a30")],
    "blue": [ramp("86b4de 4273b0 2d4c8a 1e2a5c"), ramp("7aa8d6 3a68a6 28447e 1a2452"), ramp("8fb2da 4a70a6 28447e 1a2452"), ramp("8ab4dc 4270ae 2d4c8a 1e2a5c")],
    "green": [ramp("93b65c 4c8247 2c5d48 1b3a40"), ramp("86aa54 437640 275440 173438"), ramp("9ab468 547e4c 275440 173438"), ramp("94b460 4c7e48 2c5d48 1b3a40")],
    "plum": [ramp("b88cc0 7a4c84 532c62 33193f"), ramp("ac80b6 6e4278 482656 2c1638"), ramp("b690ba 7c5484 482656 2c1638"), ramp("b88ebe 7a4e82 532c62 33193f")],
}
RED, VELVET, GULES, GUARD = (list(tones) for tones in CLOTHS["red"])
BRASS = ramp("ffe6a0 d9a441 96663a 5a3a30")
PAGE = ramp("fffaea f6e8c4 d8bd8c b99a6c")
WOOD = ramp("d8a670 9c6c46 6e4838 452e30")
IRON = ramp("eceaf0 b4b3c0 7f7d92 4c4862")
SLATE = ramp("98a0b6 626a84 464a62 30304a")
WOVEN, BOUND = ramp("e8de98 c9c270 a39c54 7b7643 555039"), ramp("dfac7b bd8356 97603f 6d3c40")
TEAL = ramp("86c4c4 3f8389 2b5a66 1f3a48")
COPPER = ramp("e0a070 a8623e 74402f 4a2a2a")
GREEN = ramp("a2b878 66814e 47603e 2f4032")
VIOLET = ramp("a99bd2 6d5c9e 4b3f74 2f294d")
ICE = ramp("a4c4e4 6890c0 4a6a98 33486e")
QUILL = ramp("fffdf2 e8dfd0 bdb0ac 84788a")
SHADOW = ramp("8a7ca4 57496c 3c3250 272038")
OCHRE = ramp("e6c284 b98c4a 86613e 563f36")


# The brush.
def cel(p, m, tones, light=(1, -1), turn=2):
    return p.cel(m, tones, light, turn, INK)


def folds(p, m, tones, *lines):
    """Strokes thin at both ends on `m`: (tone, how thick, its points)."""
    for tone, w, *pts in lines:
        p.put(brush(pts, 0, w, 0), tones[tone], m)


def line(p, pts, c, on=None):
    p.put(stroke(pts), c, on)


def finish(p, lamp=.5, moon=.35):
    """The lamp along what looks right, the moon along what looks left, and one line round it all, which lets go in the
    lamp's light as the plates' does."""
    whole = set(p.px)
    for x, y in whole:
        c = p.px[x, y]
        if c != INK and (x + 1, y) not in whole:
            p.px[x, y] = mix(c, LAMP, lamp)
        elif c != INK and (x - 1, y) not in whole:
            p.px[x, y] = mix(c, MOON, moon)
    p.outline(INK)
    for x, y in near(whole):
        if (x - 1, y) in whole and p.px[x - 1, y] != INK and (x + 1, y) not in whole and (x, y + 1) not in whole:
            p.px[x, y] = mix(INK, p.px[x - 1, y], .3)
    return p


def sheet():
    return Pic(W, H)


def painted(paint, *args, **more):
    p = sheet()
    paint(p, *args, **more)
    return finish(p)


def moved(pts, dx, dy):
    return [(q[0] + dx, q[1] + dy, *q[2:]) for q in pts]


# The body under it all. The near arm comes down to the weapon, the far one is bent and holds something out.
ARM, FAR = [(101, 59), (90, 74), (87, 87)], [(125, 59), (135, 76), (146, 78)]
NECK = fill([(103, 43), (102, 49), (107, 54.6), (115, 57), (124, 54), (127, 48.6), (125, 44), (115, 40)])
FAR_LEG = fill([(113, 90, 1), (127, 88, 1), (130, 100), (133, 113), (133, 121), (130.6, 131), (130, 147, 1), (121, 147, 1), (121, 134), (120.6, 121), (117, 108)])
NEAR_LEG = fill([(98, 90, 1), (118, 90, 1), (118, 102), (114.6, 114), (113, 124), (111, 134), (110.6, 148, 1), (100, 148, 1), (100, 137), (99.6, 124), (98, 110), (97, 99)])


def legs(p, tones):
    cel(p, FAR_LEG, tones[1:] + tones[-1:], (1, -.4), 3)
    folds(p, FAR_LEG, tones, (1, 2, (127, 94), (130, 108), (130, 119)), (3, 1.5, (121, 122), (126, 125), (130, 123)),
          (3, 1.4, (121, 140), (126, 142), (129, 139)), (3, 1.3, (122, 133), (125, 134), (128, 132)))
    cel(p, NEAR_LEG, tones, (1, -.3), 4)
    folds(p, NEAR_LEG, tones, (3, 1.7, (99, 101), (107, 104), (116, 99)), (2, 2.6, (113, 101), (109, 111), (108, 121)),
          (3, 1.5, (100, 122), (106, 125), (112, 121)), (2, 1.8, (101, 128), (107, 130), (111, 127)), (3, 1.5, (101, 141), (106, 143), (110, 140)),
          (0, 1.7, (115, 104), (112, 113), (111, 120)), (0, 1.3, (110, 128), (109.6, 134), (109.6, 139)))


def greaves(p, tones, rim=None):
    """Plate on the shins, a cop on each knee."""
    legs(p, ramp("8d8797 5f5a6c 454154 2e2a3c"))
    for m, x, y in ((FAR_LEG, 126, 119), (NEAR_LEG, 106, 121)):
        shin = {q for q in m if q[1] > y}
        p.part(shin, tones[1], INK)
        p.put({q for q in shin if (q[0] - 4, q[1]) not in shin}, tones[2])
        p.put({q for q in shin if (q[0] + 2, q[1]) not in shin}, tones[0])
        k = cel(p, fill([(x - 7, y - 3, 1), (x - 2, y - 6), (x + 6, y - 4, 1), (x + 6.6, y + 1, 1), (x + 1, y + 7, 1), (x - 6, y + 2, 1)]), tones, turn=1)
        p.put({q for q in k if q[0] < x}, tones[2])
        line(p, [(x, y - 6), (x + 1, y + 6)], tones[3], k)
        line(p, [(x + 1, y - 6), (x + 2, y + 5)], tones[0], k)
        p.put({q for q in k if (q[0], q[1] + 1) not in k or (q[0] - 1, q[1] + 1) not in k}, (rim or tones)[1])


def shoe(p, dx, dy, tones, tall=False):
    at = lambda *q: moved(q, dx, dy)
    if tall:
        shaft = cel(p, fill(at((97.6, 127, 1), (113.6, 126, 1), (112.6, 136), (111.6, 147, 1), (99.4, 147, 1), (99, 137))), tones, (1, -.4), 3)
        folds(p, shaft, tones, (3, 1.5, (100, 140), (106, 142.4), (111, 139)), (2, 1.6, (100, 135), (106, 137), (112, 134)))
        cel(p, fill(at((97, 125, 1), (106, 127), (114.4, 124, 1), (114, 130, 1), (106, 132.6), (97.4, 131, 1))), tones, turn=2)
    f = cel(p, fill(at((99.6, 145, 1), (110.8, 144, 1), (111.8, 148.6), (116, 151.6), (119.6, 154), (119, 157, 1), (99.6, 157, 1), (98.4, 152))), tones, turn=3)
    p.put({q for q in f if q[1] >= 156 + dy}, INK if not tall else tones[3])
    p.put({q for q in f if q[1] == 155 + dy}, tones[3])
    line(p, at((100, 148.4), (106, 149), (111, 147.4)), tones[3], f)
    if tall:
        folds(p, f, tones, (0, 1.6, *at((108, 150), (112, 151.4), (116, 153))))
    else:
        line(p, at((107, 150), (112, 149.4)), PAGE[2], f)
        line(p, at((108.6, 152), (114, 151.4)), PAGE[2], f)


def feet(p, tones, tall=False):
    shoe(p, 21, -2, tones, tall)
    shoe(p, 0, 0, tones, tall)


def hands(p, tones, cuffs=False):
    if cuffs:
        cel(p, fill([(82, 79, 1), (96, 79, 1), (93, 88, 1), (83, 88, 1)]), tones, turn=2)
        cel(p, fill([(136, 71, 1), (146, 74, 1), (146, 81, 1), (135, 83.6, 1)]), tones, turn=2)
    m = cel(p, fill([(83.6, 88), (91.6, 88), (93, 92), (91.6, 98), (88, 99.6), (84, 98), (82, 93)]), tones)
    for y in (91.6, 94.6):
        line(p, [(88, y), (92.6, y + .3)], tones[2] if tones is SKIN else tones[3], m)
    line(p, [(84, 90), (86, 93), (86, 96)], tones[2], m)
    f = cel(p, fill([(145, 74), (150, 72.6), (154, 75), (153.6, 80), (148, 82.4), (144, 80)]), tones)
    for y in (76, 78.4):
        line(p, [(149.6, y), (153.6, y - .6)], tones[2] if tones is SKIN else tones[3], f)


# The scarf, which is red whatever they wear, and the bag.
def scarf(p):
    m = cel(p, NECK, RED)
    folds(p, m, RED, (3, 1.4, (103, 47), (112, 52.6), (125.6, 48.6)), (0, 1.5, (107, 50), (115, 54), (123, 51.6)), (2, 1.6, (105, 51), (113, 56), (120, 55)))


def tail(p):
    """Its two ends, on the wind."""
    b = cel(p, fill([(106, 45), (96, 48), (87, 53), (77, 54), (67, 50), (58, 51, 1), (61, 54), (56, 57, 1), (66, 59), (77, 62), (89, 60), (99, 54), (107, 52)]), RED[1:] + RED[3:])
    folds(p, b, RED, (3, 1.2, (100, 51), (88, 57), (72, 56)))
    a = cel(p, fill([(108, 42), (98, 41), (89, 43), (80, 41), (71, 34), (59, 31, 1), (62, 35), (55, 37, 1), (58, 40), (55, 42, 1), (66, 43), (76, 50), (88, 53), (99, 49), (108, 50)]), RED, turn=3)
    folds(p, a, RED, (3, 1.5, (104, 46), (90, 48.6), (76, 44), (62, 38)), (0, 2, (104, 43), (92, 45), (81, 43)), (2, 1.5, (72, 38), (80, 45), (90, 51)), (0, 1.2, (72, 37), (66, 34), (62, 33)))


def satchel(p):
    cel(p, brush([(127, 53), (113, 72), (98, 91)], 3.6, 3.6, 3.6) - NECK - near(NECK), LEATHER, turn=1)
    e = p.part(poly((93, 91), (104, 88), (106, 100), (95, 102)), PAGE[1], INK)
    line(p, [(93, 91), (99.6, 95), (104, 88)], PAGE[3], e)
    p.put(box(99, 95, 2, 2), RED[1])
    cel(p, fill([(89, 95, 1), (108.6, 94, 1), (110, 108), (107.6, 113), (92, 114), (88.6, 110)]), LEATHER[1:] + LEATHER[3:], turn=3)
    f = cel(p, fill([(88, 94.4, 1), (109.4, 93.4, 1), (109.6, 101), (105, 105.4), (98.6, 107), (92, 105.6), (88, 101.6)]), LEATHER, turn=3)
    p.put({q for q in stroke([(90, 102), (98.6, 105), (107.6, 101)]) if q[0] % 3}, LEATHER[0], f)
    folds(p, f, LEATHER, (0, 1.4, (93, 97), (99, 98.4), (105, 96)))
    k = p.part(box(97, 104, 4, 5), BRASS[1], INK)
    p.put(edge(k, 0, -1), BRASS[0])
    p.put(box(98, 106, 2, 1), BRASS[3])


# The head: one face under every hat.
FACE = fill([(108, 26), (107, 35), (108.6, 40.6), (113, 44.6), (117.6, 47), (121.4, 46.4), (123.2, 43.4), (123.6, 40), (126, 38.4, 1), (124.2, 33.6), (124.6, 31.4), (124, 26), (117, 22)])
NEAR_EYE, FAR_EYE = [(113, 34), (114, 33), (115, 33), (116, 33), (117, 33), (118, 33)], [(122, 33), (123, 33)]


def eyes(p, white="f8ecdc", low=0):
    """`low`: how much lower, under a brow that would hide them."""
    p.put(moved(NEAR_EYE + FAR_EYE, 0, low), INK)
    p.put(moved([(114, 34), (115, 34), (118, 34), (122, 34)], 0, low), white)
    p.put(moved([(116, 34), (116, 35), (123, 34)], 0, low), "4a2a24")
    p.put([(117, 34 + low)], INK)


def face(p, brows=True):
    neck = cel(p, fill([(107, 37), (118, 42), (119, 50), (107, 50)]), NECK_SKIN, turn=3)
    f = p.part(FACE, SKIN[1], INK)
    p.put(near(FACE) & neck, NECK_SKIN[2])  # the jaw's shade, no line
    p.put(fill([(106, 28), (109, 34), (111.6, 39), (116, 43.6), (121, 46.6), (118, 48), (111, 46), (105, 40)]), SKIN[2], f)
    p.put(fill([(118, 24), (124.4, 25), (124.6, 30), (119.6, 30)]) | fill([(119, 37.4), (123, 36.6), (123.6, 39), (120, 40)]), SKIN[0], f)
    p.put(box(113, 32, 12, 1) | {(113, 33), (119, 33), (120, 33), (124, 33)}, SKIN[2], f)  # the brow's shadow
    if brows:
        p.put({(112, 32), (113, 31), (118, 31)} | box(114, 30, 4, 1) | box(122, 30, 3, 1), HAIR[2], f)
        p.put(box(114, 31, 4, 1) | box(122, 31, 2, 1), HAIR[3], f)
    eyes(p)
    p.put([(114, 35), (115, 36), (116, 36), (117, 36), (118, 35), (120, 34), (121, 35), (121, 36), (121, 37), (121, 38), (119, 45), (120, 45), (121, 45)], SKIN[2])
    p.put([(122, 35), (123, 36), (123, 37), (124, 37), (124, 38), (125, 38)], SKIN[0])
    p.put([(122, 39), (123, 39), (124, 39), (117, 42), (118, 43), (119, 43), (120, 43), (121, 43), (122, 42)], SKIN[3])
    p.put(box(119, 44, 3, 1), LIPS)
    return f


def lids(p):
    """Both eyes shut, for a blink: laid over any head."""
    p.put(NEAR_EYE + FAR_EYE + [(x, 34) for x in (114, 115, 116, 117, 118, 122, 123)], LIDS)
    p.put([(113, 34), (114, 35), (115, 35), (116, 35), (117, 35), (118, 35), (122, 35), (123, 35)], INK)


def shaded(p, m, by=.42):
    """The shade a hat throws on the face."""
    for q in m:
        if q in p.px and p.px[q] != INK:
            p.px[q] = mix(p.px[q], SHADE, by)


def ear(p):
    p.part(fill([(106.4, 33), (109, 32.6), (110.4, 35), (109.6, 39), (107.6, 40)]), SKIN[1], INK)
    p.put([(108, 35), (108, 36), (109, 37)], SKIN[3])


# Their hair, in the cut they chose (CUT): the whole of it on a bare head, and what a hat leaves out: `nape` behind the
# face, `locks` before the ear.
def nape(p):
    if CUT == "tousled":  # let go by the wind
        m = cel(p, fill([(112, 24), (104, 27), (101, 33), (95, 34.6, 1), (99, 37), (92.6, 40, 1), (100, 41), (96, 45.6, 1), (104, 44), (110, 41), (111, 32)]), HAIR[1:] + HAIR[3:])
        folds(p, m, HAIR, (1, 1.8, (106, 30), (102, 36), (95, 39.6)), (1, 1.4, (107, 36), (103, 41), (98, 44.6)))
    elif CUT == "bun":  # wound low, clear of the brim
        bare_nape(p)
        knot(p, 98, 38, 5.4)


def locks(p):
    if CUT == "tousled":
        m = cel(p, fill([(101, 26), (111.6, 26), (110.6, 31), (109.4, 35.6, 1), (107.6, 32), (103, 33), (95.6, 34.6, 1), (99.6, 30)]), HAIR)
        folds(p, m, HAIR, (3, 1.3, (108, 27), (103, 30), (97, 33.6)))
    elif CUT == "curls":
        curls(p, 25)
    else:
        up = CUT == "bun"
        foot = [(104.6, 37.4), (101.4, 38.6), (99, 35)] if up else [(107.4, 42), (103.4, 41.6), (99.8, 35.4)]
        m = cel(p, fill([(99, 27), (111.6, 25), (109.8, 31.4, 1), (106.4, 32.4), (106.2, 36), *foot]), HAIR, turn=1)
        folds(p, m, HAIR, *([(3, 1.3, (109, 28.6), (104.6, 31), (101, 36))] if up else [(3, 1.3, (109, 28.6), (105, 32), (104.8, 40)), (3, 1.2, (103.6, 27), (102, 33), (102.6, 39))]))
        strand(p)
        if up:
            band(p, (100.4, 33.6), (102.6, 36), (103.4, 39.4))


def head_bare(p):
    if CUT == "tousled":
        swept(p)
    elif CUT == "curls":
        face(p)
        curls(p)
    else:
        if CUT == "bun":
            bare_nape(p)
            knot(p, 100.4, 14, 6)
        face(p)
        ear(p)
        drawn_back(p, CUT == "bun")
        strand(p)
        if CUT == "bun":
            band(p, (101.4, 21), (104, 18.4), (107, 16.4))


def swept(p):
    """Hair brushed back by the road, a lock of it over the brow."""
    nape(p)
    face(p)
    ear(p)
    h = p.part(fill([(124.6, 27.6), (126, 23), (123.6, 18.4), (118, 15), (111, 14.6), (104.6, 17), (101, 21.6), (94.4, 22.4, 1), (99, 26), (92, 29.4, 1), (98.6, 31), (94, 35.6, 1), (101.6, 35), (105.6, 33.4), (108, 30.6), (109, 34.6, 1), (111, 30.4),
                    (112.4, 26), (117, 23), (121, 23.6), (122.6, 26)]), HAIR[1], INK)
    folds(p, h, HAIR, (2, 3.4, (120, 21), (111, 21.6), (105, 27), (96, 33)), (0, 2.4, (122, 18.6), (114, 16.6), (106, 20), (97, 23.4)), (0, 1.9, (119, 21), (110, 23), (104, 29), (98, 30)), (3, 1.5, (123, 21), (113, 19.4), (105, 24), (95, 28.6)),
          (3, 1.5, (113, 25), (108, 28), (102, 33)), (0, 1.2, (112, 26), (110.6, 29), (109.4, 32)))
    lock = p.part(brush([(116, 21), (121, 23), (122.4, 26), (120.6, 29.6)], 3, 3.4, 1), HAIR[1], INK)
    folds(p, lock, HAIR, (0, 1.6, (117, 21), (121, 23), (122, 26)))
    p.put({q for q in near(lock) if q in h}, HAIR[3])


def drawn_back(p, up):
    """Smooth from the brow to the nape, or `up` to a knot."""
    foot = [(105.4, 38.4), (108, 37.6)] if up else [(103.6, 41.6), (107.6, 42)]
    h = p.part(fill([(122.8, 26.4, 1), (125.6, 22.4), (123, 17.4), (117, 14), (110, 13.2), (103.4, 15.8), (99, 21.4), (98, 28), (99.8, 35), *foot,
                     (106.4, 36.4), (106.2, 32.6), (109.6, 31.6, 1), (110.8, 27.4), (114.6, 23.6), (119.4, 23)]), HAIR[1], INK)
    if up:
        folds(p, h, HAIR, (2, 4, (121, 22), (112, 21), (106, 25), (103, 33)), (0, 2.6, (123.6, 20), (116, 16), (108, 15.6), (103, 18)), (3, 1.3, (121, 21.6), (112, 19), (103.6, 19)),
              (3, 1.3, (111, 26), (106, 23.4), (102, 20.6)), (3, 1.3, (106, 36), (102.6, 30), (101, 23)), (0, 1.6, (108.6, 28.6), (104.4, 26), (101.8, 22.6)), (0, 1.3, (103, 35), (100.6, 30), (100, 25)))
    else:
        folds(p, h, HAIR, (2, 4, (121, 22), (111, 21), (105, 28), (104.6, 39)), (0, 2.6, (123.6, 20), (115, 16), (107, 17), (101.6, 24)), (3, 1.3, (121, 21.4), (111, 18.6), (103.6, 24), (102, 36)),
              (3, 1.3, (110.6, 27), (106.6, 29.6), (105, 34), (106, 40)), (0, 1.6, (113, 22.4), (107, 24.4), (103.6, 31), (103.4, 38)), (3, 1.2, (118.6, 14.8), (116.6, 17), (118, 20)))


def strand(p):
    """A lock that got away, before the ear."""
    m = p.part(brush([(112, 25.6), (110.2, 30), (110.8, 35), (109.4, 39.4)], 2.2, 2, .8), HAIR[1], INK)
    p.put(edge(m, 1, 0), HAIR[0])


def band(p, *pts):
    """The ribbon that holds it."""
    b = p.part(brush(pts, 2.4, 2.6, 2.4), TEAL[1], INK)
    p.put(edge(b, 1, -1), TEAL[0])


def bare_nape(p):
    """The back of the neck, with the hair up."""
    cel(p, fill([(103, 34), (118, 42), (119, 50), (104.4, 50), (104.6, 42)]), NECK_SKIN, turn=3)
    line(p, [(104.4, 38), (102, 41), (101.6, 44)], HAIR[2])


def knot(p, x, y, r):
    """Hair wound on itself."""
    m = cel(p, oval(x, y, r, r * .95), HAIR)
    line(p, [(x - r * .5, y + r * .5), (x - r * .55, y - r * .3), (x + r * .1, y - r * .55), (x + r * .5, y), (x, y + r * .3)], HAIR[3], m)
    line(p, [(x + r * .1, y - r * .85), (x + r * .75, y - r * .35)], HAIR[0], m)


CURLS = [(122.4, 20.6, 2.8), (119.4, 16.2, 3), (115, 12.8, 3.1), (109.6, 11.4, 3.2), (104.2, 12.6, 3.2), (119, 21.8, 2.8), (115, 17.6, 3), (110, 15.8, 3.1), (99.6, 15.8, 3.2), (105, 17.4, 3.1), (114, 22.2, 2.9), (109.4, 20.8, 3.1),
         (96.6, 20.2, 3.2), (101.2, 20.8, 3.1), (105, 23.8, 3.1), (110.2, 25.8, 2.8), (95.2, 25.4, 3.2), (100, 26, 3.2), (105.4, 29, 3), (109.2, 30.8, 2.7), (95.4, 30.8, 3.2), (100.6, 31.4, 3.2), (105.4, 34, 2.9), (97.4, 35.8, 3.2),
         (102.4, 36.6, 3), (107.6, 36, 2.4), (101, 40.4, 2.9), (105.4, 40, 2.7)]


def curls(p, top=0):
    """Tight curls, round the head like a cloud, each with its own light over the shade of the one before; from `top` down."""
    shown = [c for c in CURLS if c[1] > top]
    m = p.part(set().union(*[oval(x, y, r + 1, r + 1) for x, y, r in shown]) - fill([(112, 29), (113.4, 26.4), (118, 25.6), (127, 25.6, 1), (127, 50, 1), (112, 50, 1), (110, 36)]), HAIR[2], INK)
    for x, y, r in shown:
        lit = (x - 108) / 15 * .55 - (y - 25) / 15 * .85  # how much of the light it has
        tones = (HAIR[0], HAIR[1], HAIR[2]) if lit > .1 else (HAIR[0], HAIR[1], HAIR[3]) if lit > -.35 else (HAIR[1], HAIR[2], HAIR[3])
        c = oval(x, y, r, r) & m
        p.put(near(c) & m, tones[2])
        p.put(c, tones[1])
        p.put({q for q in c - shift(c, -1, 1) if (q[0] + .5 - x) - (q[1] + .5 - y) > r * .8}, tones[0])
        p.put({(math.floor(x) - 1, math.floor(y)), (math.floor(x), math.floor(y) + 1)}, tones[2], c)  # it turns in on itself


def plait(p, under=False):
    """A braid over the near shoulder, tied with a ribbon; `under` a helm or a hood it starts lower."""
    path = curve([(101, 47), (99.6, 53), (100, 60), (102.4, 67), (104.6, 74), (105, 80)] if under else [(103, 41), (100, 48), (99.6, 57), (102, 66), (104.6, 74), (105, 80)], False, 24)
    turns = 7 if under else 9
    for i in range(turns):
        t = i / turns
        (x, y), r, s = path[round(t * (len(path) - 1))], 4.6 - 1.7 * t, -1 if i % 2 else 1
        m = p.part(brush([(x + s * r * .8, y - r * .8), (x + s * r * .5, y + r * .5), (x - s * r * .5, y + r * 1.3)], r, r * 1.5, r * .7), HAIR[1], HAIR[3])
        p.put({q for q in m if (q[0] - 1, q[1] + 1) not in m or (q[0] - 1, q[1]) not in m}, HAIR[2])
        p.put({q for q in m if (q[0] + 1, q[1] - 1) not in m and ((q[0] + 1, q[1]) not in m or (q[0], q[1] - 1) not in m)}, HAIR[0])
    x, y = path[-1]
    cel(p, brush([(x, y + 1), (x - .6, y + 6), (x + 1.4, y + 11)], 4.6, 4.6, 1), HAIR, turn=1)
    b = p.part(poly((x - 3, y - 1), (x + 3, y - 1.6), (x + 3, y + 1.6), (x - 3, y + 2)), TEAL[1], INK)
    p.put(edge(b, 0, -1), TEAL[0])
    p.put(edge(b, 0, 1), TEAL[2])


def feather(p, pts, w=7):
    """From the band outward, its vane parted here and there."""
    m = p.part(brush(pts, 1.6, w, 1.4), QUILL[1], INK)
    (x0, y0), (x1, y1) = pts[len(pts) // 2], pts[-1]
    folds(p, m, QUILL, (2, 2.2, *moved(pts, .8, 1.6)))
    line(p, pts, QUILL[3], m)
    for t in (.2, .5, .8):  # the vane, parted
        x, y = x0 + (x1 - x0) * t, y0 + (y1 - y0) * t
        line(p, [(x, y), (x + 2.6, y + 3.4)], INK, m)


def head_cap(p, tones):
    """A huntsman's felt hat, its brim to a point before, a gull's quill laid back in the band."""
    nape(p)
    f = face(p)
    ear(p)
    locks(p)
    shaded(p, {q for q in f if q[1] < 33 - (q[0] - 108) * .08})
    crown = cel(p, fill([(100.6, 28), (100, 20), (104, 13), (110, 10.6), (115, 12.6), (121, 11.4), (126, 16), (127, 25), (114, 30)]), tones, (1, -.8), 4)
    folds(p, crown, tones, (3, 1.8, (107, 12), (114, 16), (121, 13)), (2, 2.6, (105, 16), (105, 22), (108, 27)), (0, 1.6, (119, 14), (123, 18), (124, 23)))
    band = {q for q in crown if q[1] > 23 - (q[0] - 100) * .06}
    p.put(band, tones[3])
    p.put({q for q in band if (q[0], q[1] - 1) not in band}, BRASS[2])
    feather(p, [(106, 25), (95, 16), (82, 11), (70, 13)], 8)
    b = cel(p, fill([(91, 28, 1), (97, 25), (108, 25.6), (122, 24), (131, 23), (140, 26, 1), (131, 29), (121, 30.4), (108, 33), (98, 33)]), tones, turn=2)
    folds(p, b, tones, (0, 1.6, (112, 27.6), (124, 26), (136, 26)), (3, 1.5, (95, 29.6), (106, 31), (120, 29)))
    k = p.part(oval(119, 24, 2.8, 2.8), BRASS[1], INK)
    p.put(oval(119, 24, 1.2, 1.2), BRASS[3], k)


def crest(p, tones):
    """Horsehair, standing and then falling back."""
    m = p.part(fill([(119, 13), (117, 8.4), (108, 7.4), (97, 8.8), (88, 14), (83, 23), (81, 34, 1), (87, 28), (86, 36, 1), (92, 27), (92.6, 32, 1), (98, 22), (106, 16), (114, 15)]), tones[1], INK)
    folds(p, m, tones, (2, 4, (112, 13), (98, 15), (89, 25), (85, 33)), (0, 2.4, (117, 9), (105, 8.6), (93, 13), (86, 23)), (3, 1.4, (114, 12), (101, 12), (91, 20), (86, 30)), (3, 1.4, (108, 15), (97, 19), (92, 28)), (0, 1.3, (110, 11), (99, 13), (91, 22)))


def head_guard(p, shell, plume, gem=None):
    """An open helm: a skull, a brow, a hinged cheek piece, lames over the nape."""
    f = face(p)
    shaded(p, {q for q in f if q[1] < 34})
    eyes(p, "e4cdb8")
    if plume:
        crest(p, plume)
    for i in (2, 1, 0):  # the nape's lames, one under the other
        m = cel(p, poly((98 - i, 29 + i * 4.4), (108, 29 + i * 4.4), (108, 35.4 + i * 4.4), (103, 36.4 + i * 4.4), (95 - i, 35.4 + i * 4.4)), shell[1:] + shell[3:], turn=1)
        p.put({q for q in m if (q[0], q[1] + 2) not in m}, shell[1])
    dome = cel(p, fill([(98.6, 30), (98, 22), (102.6, 14.6), (110, 11), (118, 12), (124.6, 17), (127, 24), (127, 29), (113, 32)]), shell, (1, -.8), 4)
    p.put(fill([(98, 31, 1), (98, 21), (103, 14), (107, 13), (104, 22), (106, 32, 1)]), shell[2], dome)
    folds(p, dome, shell, (0, 2.6, (120, 15), (123, 20), (123, 27)), (3, 1.4, (115, 12), (114, 20), (113, 30)), (0, 1.2, (117, 13), (116, 20), (115, 29)), (3, 1.2, (101, 20), (102, 25), (103, 30)))
    if gem:  # Greyhold's closes on the face: a slit to see by, another to breathe by
        p.put({q for q in f if q[1] > 31}, "1e1622")
        far = cel(p, fill([(123.6, 38, 1), (128, 37, 1), (127.6, 43), (123.6, 49, 1)]), shell[1:] + shell[3:], turn=1)
        p.put(edge(far, -1, 0), shell[1])
        plate = cel(p, fill([(103, 30, 1), (110.6, 31, 1), (111.4, 37.6, 1), (119.6, 38.4, 1), (120, 50, 1), (113, 49.6), (106.6, 45.6), (103.4, 39)]), shell, (1, -.4), 3)
        p.put({q for q in plate if (q[0], q[1] - 1) not in plate or (q[0] + 1, q[1]) not in plate}, shell[0])
        folds(p, plate, shell, (2, 3, (105, 34), (106, 41), (112, 47)), (3, 1.2, (110, 40), (112, 44), (116, 47)))
        p.put([(113, 42), (116, 43), (114, 45), (117, 46)], shell[3], plate)
    else:
        cheek = cel(p, poly((104, 30), (112, 30), (111.6, 35), (113, 40), (117, 44.6), (113.6, 47), (107.6, 43.6), (104.6, 38)), shell[1:] + shell[3:], turn=1)
        p.put({q for q in cheek if (q[0] + 1, q[1]) not in cheek or (q[0] + 1, q[1] - 1) not in cheek}, shell[0])
        line(p, [(106.6, 33), (107, 38), (110, 42), (113, 44.6)], shell[3], cheek)
        p.put(box(108, 34, 2, 2), BRASS[1])
    brow = cel(p, brush([(97.6, 30), (111, 31.6), (128.6, 28.6)], 4, 4.6, 4), shell, turn=1)
    for x, y in ((101, 30), (106, 31), (122, 30)):
        p.put([(x, y)], shell[3], brow)
    if gem:
        eyes(p, "cdb8a8", 2)
        p.put([(113, 36), (114, 35), (122, 35)], "1e1622")
        g = p.part(poly((116, 26), (119, 30), (116.6, 34.6), (113.6, 30)), gem[1], INK)
        p.put({q for q in g if q[0] > 116}, gem[0])
        p.put([(115, 32), (116, 33)], gem[2], g)


def scales(m, x0=60, step=5):
    """Rows of scales, their lower edges."""
    out = set()
    for row, y in enumerate(range(8, 156, 4)):
        for x in range(x0 + (row % 2) * 2, 180, step):
            out |= {(x, y), (x + 1, y + 1), (x + 2, y + 1), (x + 3, y)}
    return out & m


def horn(p, pts, w, tones, glow=None):
    m = cel(p, brush(pts, *w), tones, turn=2)
    way = curve(pts, False, 12)
    for i in range(3, int(len(way) * .7), 4):  # its rings, on the shaded side
        (x, y), (u, v) = way[i], way[i + 1]
        k = 5 / (math.hypot(u - x, v - y) or 1)
        line(p, [(x, y), (x - abs(v - y) * k, y + abs(u - x) * k)], tones[3], m)
    if glow:
        x, y = pts[-1]
        p.put({q for q in m if math.dist(q, (x, y)) < 9}, glow[1])
        p.put({q for q in m if math.dist(q, (x, y)) < 5}, glow[0])


def head_horned(p, shell, band, bone, scaled=False, glow=None):
    """A visor made of a dragon's brow: only the mouth is out of its shade."""
    face(p, False)
    horn(p, [(122, 20), (131, 19), (138, 14), (140, 8.4)], (6, 5, 1.4), bone, glow)
    guard = cel(p, fill([(99, 26), (108, 28), (108, 42), (103, 46), (95, 48, 1), (96, 42), (99, 36)]), shell[1:] + shell[3:], turn=2)
    folds(p, guard, shell, (3, 1.4, (98, 39), (102, 40.6), (107, 38)), (2, 1.4, (99, 33), (103, 34), (107, 32)))
    dome = cel(p, fill([(98.6, 29), (98, 22), (102.6, 14.6), (110, 11), (118, 12), (124.6, 17), (127, 25), (113, 31)]), shell, (1, -.8), 4)
    if scaled:
        p.put(scales(dome, 61), shell[3])
        p.put(shift(scales(dome, 61), 0, -1) & {q for q in dome if q[0] > 111}, shell[0])
    else:
        folds(p, dome, shell, (3, 1.4, (113, 12), (112, 20), (112, 30)), (0, 2, (119, 15), (122, 20), (122, 26)), (2, 2.4, (105, 14), (102, 21), (103, 28)))
    if glow and not scaled:
        for c in ([(104, 25), (107, 21), (106, 17), (109, 14)], [(118, 24), (120, 20), (118.6, 17)]):
            line(p, c, glow[1], dome)
    if glow:  # shut to the chin
        chin = cel(p, fill([(104.6, 36, 1), (116, 38), (129, 35, 1), (128.6, 42), (123, 49, 1), (113, 49), (106, 44)]), shell, (1, -.4), 3)
        folds(p, chin, shell, (2, 3, (107, 40), (111, 45), (117, 47)))
        line(p, [(123, 38), (122.6, 48)], shell[0], chin)
        line(p, [(122, 38), (121.6, 48)], shell[3], chin)
        for x, y in ((112, 42), (115, 43), (118, 43), (125, 42)):
            p.put(box(x, y, 1, 2), shell[3], chin)
    # the visor, its slit, and the eyes in it
    v = cel(p, fill([(103, 28, 1), (113, 27), (125, 25, 1), (130.6, 30), (133, 37, 1), (127.6, 38.6), (122, 40, 1), (117, 38), (110, 41, 1), (104.6, 38)]), shell, turn=2)
    p.put(fill([(111, 33, 1), (118, 31.6), (126, 31.6, 1), (126, 35.6, 1), (118, 36.4), (111.6, 36, 1)]), "1e1622", v)
    eyes(p, "cdb8a8")
    p.put([(113, 34), (114, 33), (122, 33)], "1e1622")
    r = cel(p, fill([(108, 13), (112.6, 10.4), (117, 12), (122, 19), (128, 27), (133.6, 37, 1), (126.6, 33), (119.6, 28.6), (113, 22)]), band, turn=1)
    p.put({(118, 20), (123, 26), (113, 14)}, band[3], r)
    folds(p, v, shell, (0, 1.4, (106, 30), (113, 29.6), (120, 29)))
    horn(p, [(106, 25), (94, 25), (86, 18), (84, 9)], (9, 7, 1.4), bone, glow)


def head_wolf(p, tones):
    """Old Greymaw's head, worn as a hood. He could be asleep."""
    far = cel(p, fill([(116, 13), (120, 6.6, 1), (124, 15)]), tones[1:] + tones[3:], turn=1)
    p.put(shift(far, 0, 3) & far, "5e444a")
    cowl = p.part(fill([(112, 20), (102, 22), (97.6, 31), (98, 40), (93, 47, 1), (98.6, 47), (94, 54, 1), (102, 53), (103, 58.6, 1), (109, 54), (114, 58, 1), (118, 52), (125, 52.6, 1), (124, 48), (117, 48), (111, 44), (109.6, 36), (112, 28)]), tones[1], INK)
    folds(p, cowl, tones, (2, 4, (102, 26), (100, 38), (103, 50)), (3, 1.5, (105, 28), (103, 40), (107, 52)), (3, 1.4, (100, 33), (98, 42), (97, 49)), (0, 1.7, (109, 32), (108, 40), (113, 50)), (0, 1.3, (101, 41), (99, 48), (97, 52)))
    f = face(p, False)
    shaded(p, {q for q in f if q[1] < 34})
    eyes(p, "e4cdb8")
    rim = p.part(fill([(112, 24), (108.6, 32), (109, 40), (113, 46), (119, 50, 1), (112, 50), (105.6, 43), (104.6, 32), (107, 24)]), tones[0], INK)
    folds(p, rim, tones, (2, 1.6, (106, 30), (106.6, 40), (112, 48)))
    head = p.part(fill([(98, 30, 1), (99, 21), (104, 13), (112, 10.6), (119, 13), (126, 17.6), (134, 19.6), (140, 23), (139, 27.6), (131, 28.6), (121, 28), (111, 30)]), tones[1], INK)
    folds(p, head, tones, (0, 4, (112, 13), (122, 18), (134, 22)), (2, 4, (101, 21), (105, 27), (117, 27)), (3, 1.4, (106, 15), (103, 21), (102, 28)), (3, 1.3, (110, 21), (108, 25), (109, 29)), (2, 1.6, (124, 24), (131, 26), (138, 26)), (0, 1.3, (107, 18), (106, 22), (107, 26)))
    line(p, [(119, 19.6), (122, 21), (125.6, 20)], INK)  # his eye, shut
    line(p, [(118, 17), (121, 17), (124, 18)], tones[2])
    cel(p, oval(138, 21.6, 2.8, 2.4), ramp("8a7a80 463a42 2e2530 1c1520"), turn=1)
    line(p, [(122, 27.6), (130, 26.6), (137, 25.6)], tones[3])
    for x in (124, 128, 133):
        p.part(poly((x, 28), (x + 2.6, 28), (x + 1.2, 32)), PAGE[1], INK)
    e = cel(p, fill([(101, 17), (100, 6.6, 1), (106, 8), (110.6, 14.6), (106, 17)]), tones, turn=1)
    p.put(fill([(103, 15), (102, 9, 1), (107, 14)]), "6e525a", e)


def head_oilskin(p, tones):
    """Waxed sailcloth, its peak fallen back, bound with rope."""
    f = face(p)
    hood = fill([(123, 19, 1), (116, 13), (107, 12.6), (98, 15), (90, 12), (82, 6, 1), (83, 13), (90, 20), (97, 27), (97, 38), (94.6, 50, 1), (101, 55), (112, 58), (123, 56.6, 1), (118, 50), (111.6, 44), (109, 36), (111.6, 28), (117, 24.4), (125.6, 25.6, 1)])
    shaded(p, {q for q in f if q[1] < 31 or q[0] < 112})
    m = cel(p, hood, tones, (1, -.8), 4)
    folds(p, m, tones, (2, 5, (104, 18), (101, 32), (103, 50)), (3, 1.6, (96, 18), (104, 20), (106, 30)), (3, 1.5, (100, 30), (99, 42), (99, 51)), (3, 1.4, (107, 40), (107, 49), (113, 56)), (0, 2, (120, 18), (110, 16.6), (101, 18)), (0, 1.5, (104, 33), (103, 42), (105, 51)))
    roll = cel(p, brush([(125, 22.6), (113, 25), (107.6, 35), (110.6, 44), (119, 51)], 4.4, 4.4, 4), tones, turn=1)
    p.put({q for q in stroke([(124, 22.6), (113, 25), (107.6, 35), (110.6, 44), (119, 51)]) if sum(q) % 3}, PAGE[1], roll)
    for x, y in ((112, 15), (117, 17), (102, 25)):  # rain that would not stay
        p.put([(x, y), (x, y + 1)], "e4f0fa")
    p.cel(oval(120, 21.6, 2.6, 2.6), BRASS, (1, -1), 1, INK)


def antler(p, beam, tines, tones):
    """A young stag's: a beam, and what points up from it."""
    m = brush(beam, 5, 4.4, 1.6).union(*(brush(t, 3.4, 2.8, 1.2) for t in tines))
    cel(p, m, tones, turn=1)


def head_stag(p, tones, bone):
    """A deep hood, its edge cut as leaves are, and the antlers a stag had done with."""
    f = face(p)
    antler(p, [(120, 15), (129, 15), (137, 12.6), (141, 7.6)], [[(130, 15), (131.6, 7.6)]], bone[1:] + bone[3:])
    hood = fill([(123, 19, 1), (118, 12.6), (110, 9.6), (102, 13), (97, 21), (95.6, 32), (95, 42), (89, 51, 1), (95, 51), (92, 58, 1), (99, 56), (101, 62, 1), (106, 57), (111, 62, 1), (115, 57), (122, 60, 1), (123, 55), (118, 50), (111.6, 44), (109, 36), (111, 28.6), (117, 24.4), (126, 25.6, 1)])
    shaded(p, {q for q in f if q[1] < 31 or q[0] < 112})
    m = cel(p, hood, tones, (1, -.8), 4)
    folds(p, m, tones, (2, 5, (103, 17), (99, 32), (101, 48)), (3, 1.6, (109, 11), (104, 20), (103, 30)), (0, 2, (120, 17), (112, 13.6), (106, 14)))
    for x, y, d in ((99, 20, 9), (105, 25, 9), (97, 31, 9), (103, 36, 9), (98, 42, 8), (105, 46, 8), (112, 50, 6)):  # its leaves, each with its vein
        leaf = fill([(x - 3.4, y), (x, y - 2.4), (x + 3.4, y), (x + 2.6, y + d * .6), (x, y + d, 1), (x - 2.6, y + d * .6)]) & m
        p.put(near(leaf) & m, tones[3])
        p.put(leaf, tones[1])
        p.put({q for q in leaf if q[0] < x}, tones[2])
        line(p, [(x + 1, y - 1), (x + 1, y + d * .6)], tones[0], leaf)
    rim = cel(p, brush([(125, 22.6), (114, 24.6), (108.6, 34), (111, 43), (119, 50.6)], 3.4, 3.4, 3), tones, turn=1)
    p.put({q for q in rim if (q[0] + 1, q[1]) not in rim}, tones[3])
    antler(p, [(105, 18), (95, 18), (86, 14), (81, 7.6)], [[(95, 17), (95.6, 7.6)]], bone)


REED = ramp("e6d68c b3a052 6f6a3a 3c3f34")
FROG = ramp("c8e07a 7cae48 41743c 244636")


def bulrush(p, foot, head, wide=4.4):
    """A reed and its brown head, the tip bare."""
    cel(p, brush([foot, head], 1.8, 1.8, 1.4), REED, turn=1)
    x, y = head
    way = math.atan2(y - foot[1], x - foot[0])
    cel(p, brush([(x - math.cos(way) * 9, y - math.sin(way) * 9), (x - math.cos(way) * 2, y - math.sin(way) * 2)], wide, wide, wide - 1), ramp("a8704a 6f4436 48293a 2c1c2c"), turn=1)


def head_fen(p, tones):
    """Soft felt gone to moss, its brim given up on both sides; a bulrush in the band, and a frog with seniority."""
    nape(p)
    f = face(p)
    ear(p)
    locks(p)
    shaded(p, {q for q in f if q[1] < 32})
    bulrush(p, (104, 26), (91, 3))
    crown = cel(p, fill([(99, 30), (98, 22), (94, 19), (89, 21.6), (85, 17), (90, 10), (100, 5), (111, 4), (121, 7), (127, 15), (129, 27), (114, 32)]), tones, (1, -.8), 4)
    folds(p, crown, tones, (3, 1.8, (91, 17), (98, 14), (107, 15)), (2, 3, (101, 18), (102, 24), (105, 29)), (0, 1.8, (108, 7), (118, 10), (124, 18)), (3, 1.4, (112, 12), (118, 16), (121, 22)))
    band = {q for q in crown if 22 < q[1] + (q[0] - 99) * .05 < 27 and q[0] > 97}
    p.put(near(band) & crown, tones[3])
    for x, y in band:  # plaited
        p.put({(x, y)}, REED[(x + y) // 2 % 3])
    b = cel(p, fill([(69, 52, 1), (70, 42), (78, 33), (92, 26.6), (108, 25), (124, 22.8), (140, 24), (152, 32), (158, 44, 1), (150, 39), (139, 32.6), (126, 28.8), (112, 31), (98, 34), (87, 40), (78, 48)]), tones, (1, -.6), 4)
    folds(p, b, tones, (0, 1.8, (112, 27), (128, 25.2), (142, 28), (152, 36)), (2, 3, (76, 43), (86, 34), (100, 29.6)), (3, 1.4, (84, 39), (96, 32.6), (110, 30)))
    for x, y in ((89, 33), (97, 30), (146, 30)):  # where the moss has it
        p.put(oval(x, y, 3, 1.4), ramp("8fa858 5c7a44 3a5a3e 243c34")[1], b)
    for x, y, rx, ry in ((133.4, 25.4, 2.6, 2), (137, 22.6, 5.4, 3.8), (142, 19.8, 3.8, 3.2)):  # who lives there
        cel(p, oval(x, y, rx, ry), FROG, turn=1)
    p.put(oval(136, 24.4, 3, 1.4), FROG[1])
    p.put(oval(143, 17.4, 1.5, 1.5), FROG[0])
    p.put(box(143, 17, 2, 1), INK)


PLUMES = ramp("e2cdb0 a48a7e 6c5663 41324a")


def plume(p, foot, tip, wide, on=None):
    """One feather, barred, its end pale."""
    m = brush([foot, ((foot[0] + tip[0]) / 2, (foot[1] + tip[1]) / 2), tip], wide * .7, wide, wide * .24)
    cel(p, m, PLUMES[1:] + PLUMES[3:], turn=1)
    (x0, y0), (x1, y1) = foot, tip
    for at in (.45, .7):
        bar = oval(x0 + (x1 - x0) * at, y0 + (y1 - y0) * at, wide * .8, 1)
        p.put(bar & m, PLUMES[3])
    p.put({q for q in m if math.dist(q, tip) < wide * .5}, PLUMES[0])
    line(p, [foot, (x0 + (x1 - x0) * .85, y0 + (y1 - y0) * .85)], PLUMES[0], m)


def head_nightjar(p, tones):
    """A hood whose brim comes down like a beak, two feathers behind the ear, a cloth tied over the mouth."""
    f = face(p)
    for foot, tip in (((100, 26), (78, 9)), ((99, 30), (74, 20)), ((99, 34), (77, 31))):
        plume(p, foot, tip, 5)
    shaded(p, {q for q in f if q[1] < 32 or q[0] < 112})
    wine = ramp("c45a68 8c3350 5e2440 3a1830")
    cloth = cel(p, fill([(107, 37), (117, 39), (127, 37.4), (130.6, 42), (127, 49), (120, 55), (110, 54), (105, 46)]), wine, (1, -.6), 3)
    folds(p, cloth, wine, (3, 1.4, (107, 42), (112, 46), (114, 53)), (3, 1.4, (116, 41), (118, 47), (118, 54)), (0, 1.4, (121, 40), (123, 46), (122, 51)))
    hood = fill([(134, 33, 1), (132, 25), (127, 17), (118, 10.6), (108, 9), (99, 13), (94, 22), (94, 34), (93, 44), (87, 54, 1), (94, 57), (103, 60), (113, 60, 1), (113, 55), (107, 48), (106, 38), (109, 30), (117, 27), (126, 28.4)])
    m = cel(p, hood, tones, (1, -.8), 4)
    folds(p, m, tones, (2, 5, (100, 20), (97, 33), (98, 48)), (3, 1.6, (107, 11), (101, 20), (100, 31)), (3, 1.4, (102, 38), (101, 47), (104, 57)), (0, 2.2, (110, 11.6), (121, 15.6), (129, 25)), (3, 1.4, (108, 24), (119, 21), (130, 29)))


FORGED = ramp("e98a58 b04a3c 74303c 432038")
HOT = ramp("ffe9a0 fbb440 ea7a2e a8402e")


def seam(p, way, on=None):
    """Where the forge still shows between two plates."""
    p.put(brush(way, 2.6, 2.6, 2.6), HOT[2], on)
    p.put(brush(way, 1.2, 1.2, 1.2), HOT[1], on)
    p.put({q for q in stroke(way) if q[0] % 5 == 0}, HOT[0], on)


def head_forged(p, shell):
    """Shut to the chin, and down the middle of it a comb of thin plates that is still hot."""
    face(p, False)
    comb = fill([(126, 20), (128, 11, 1), (122, 7), (121, 4, 1), (113, 2.6), (111, 4.6, 1), (106, 2.6), (97, 5), (95.6, 7.6, 1), (89, 9), (85, 17), (86, 19.6, 1), (83, 26), (87, 34, 1), (94, 34), (98, 24), (104, 16), (112, 12.6), (120, 14)])
    m = cel(p, comb, HOT[1:] + HOT[3:], (1, -1), 3)
    for a, b in (((121, 14), (122, 4)), ((114, 12), (113, 1)), ((107, 14), (103, 2)), ((102, 18), (94, 6)), ((98, 24), (86, 13)), ((95, 30), (83, 24))):  # one plate over the next
        line(p, [a, b], HOT[3], m)
        line(p, [(a[0] + 1, a[1]), (b[0] + 1, b[1])], HOT[1], m)
    p.put({q for q in m if (q[0], q[1] - 1) not in m or (q[0], q[1] - 2) not in m}, HOT[0])
    nape = cel(p, fill([(98, 27), (108, 28), (108, 42), (104, 47), (96, 52, 1), (92, 50, 1), (96, 42), (98, 36)]), shell[1:] + shell[3:], turn=2)
    seam(p, [(97, 41), (102, 42.6), (108, 41)], nape)
    dome = cel(p, fill([(98, 30), (98, 22), (102.6, 15), (110, 11.6), (118, 12.6), (124.6, 17.4), (127.6, 25), (113, 32)]), shell, (1, -.8), 4)
    folds(p, dome, shell, (3, 1.4, (113, 12), (112, 20), (112, 30)), (0, 2, (119, 15), (122, 20), (122, 26)), (2, 2.4, (105, 14), (102, 21), (103, 28)))
    chin = cel(p, fill([(104.6, 34, 1), (116, 38), (130, 34, 1), (130, 43), (125, 51, 1), (114, 52), (106, 46)]), shell, (1, -.4), 3)
    folds(p, chin, shell, (2, 3, (107, 40), (111, 46), (117, 49)))
    line(p, [(124, 38), (123.6, 50)], shell[0], chin)
    line(p, [(123, 38), (122.6, 50)], shell[3], chin)
    for x, y in ((111, 42), (114, 43), (117, 44)):
        p.put(box(x, y, 1, 3), shell[3], chin)
    v = cel(p, fill([(102, 28, 1), (113, 28), (126, 24.6, 1), (134, 28, 1), (131, 38.6, 1), (122, 40, 1), (117, 38.6), (110, 41, 1), (104, 38)]), shell, turn=2)
    p.put(fill([(110, 33, 1), (118, 31.6), (128, 31, 1), (128, 35, 1), (118, 36.4), (110.6, 36, 1)]), "1e1622", v)
    eyes(p, "cdb8a8")
    p.put([(113, 34), (114, 33), (122, 33)], "1e1622")
    folds(p, v, shell, (0, 1.6, (104, 30), (114, 30), (126, 27), (133, 29)))
    for x, y in ((105, 33), (106, 37)):
        p.put([(x, y)], shell[0], v)


def head_brakeman(p, tones):
    """A railwayman's cap, its wheel in brass."""
    nape(p)
    f = face(p)
    ear(p)
    locks(p)
    shaded(p, {q for q in f if q[1] < 33})
    crown = cel(p, fill([(101, 28), (96, 21), (98.6, 15), (108, 11.6), (120, 10.6), (129, 14), (131, 19.6), (126, 26), (113, 29)]), tones, (1, -.9), 4)
    folds(p, crown, tones, (3, 1.6, (100, 17), (112, 16), (127, 15)), (2, 2.8, (100, 19), (103, 24), (107, 28)), (0, 1.8, (112, 13), (121, 12.6), (127, 15)), (3, 1.3, (106, 18), (106, 23), (107, 28)))
    band = cel(p, brush([(101, 28.6), (113, 29.4), (126.4, 26)], 5, 5, 5), ramp("6a5c66 40363f 2c2530 1e1824"), turn=1)
    line(p, [(101, 27.6), (113, 28), (126, 24.6)], BRASS[1], band)
    v = cel(p, fill([(111, 31.6, 1), (119, 29.6), (127, 27.4), (136, 31.4, 1), (131, 33.6), (121, 32.6), (112, 33.6, 1)]), ramp("9a8c98 4a3f4c 2e2733 1e1824"), turn=1)
    folds(p, v, ["d8ccd4"], (0, 1.3, (120, 30.6), (126, 29.4), (132, 31)))
    w = p.part(oval(120.6, 20.6, 4.2, 4.2), BRASS[1], INK)
    p.put(oval(120.6, 20.6, 2.8, 2.8), BRASS[3], w)
    p.put({(120, y) for y in range(17, 25)} | {(x, 20) for x in range(117, 125)}, BRASS[0], w)


def head_airy(p, tones):
    """The huntsman's who had been bowing: a tall felt crown, and the arrow still in it, in before and out behind."""
    nape(p)
    f = face(p)
    ear(p)
    locks(p)
    shaded(p, {q for q in f if q[1] < 33})
    cel(p, brush([(72, 20.6), (104, 18.6)], 2.6, 2.6, 2.6), WOOD, turn=1)
    cel(p, brush([(122, 17.6), (150, 15.6)], 2.6, 2.6, 2.6), WOOD, turn=1)
    cel(p, fill([(62, 21.4, 1), (75, 15.6, 1), (72.6, 20.6), (76, 25.6, 1)]), IRON, turn=1)
    for up in (-1, 1):
        vane = cel(p, fill([(138, 16.4, 1), (144, 16 + up * 6.4, 1), (157, 15 + up * 6.4, 1), (151, 15.4, 1)]), QUILL, turn=1)
        for x in (145, 150):
            line(p, [(x, 15.8 + up), (x + 3, 15.6 + up * 7)], QUILL[3], vane)
    crown = cel(p, fill([(101, 29), (100, 20), (101, 12), (106, 8), (116, 6.6), (124, 9.6), (127, 18), (127.6, 26), (114, 30)]), tones, (1, -.8), 4)
    folds(p, crown, tones, (3, 1.8, (106, 9.6), (114, 13), (121, 10.6)), (2, 2.6, (104, 13), (104, 19), (106, 26)), (0, 1.6, (119, 11), (123, 16), (124, 21)))
    for x, y in ((102.6, 18.8), (124.8, 17.6)):
        p.put(oval(x, y, 2, 2.6), INK, crown)
    band = {q for q in crown if q[1] > 23 - (q[0] - 100) * .06}
    p.put(band, RED[1])
    p.put({q for q in band if (q[0], q[1] - 1) not in band}, RED[0])
    b = cel(p, fill([(85, 28.6), (97, 25.6), (112, 26.4), (128, 23.8), (144, 24.6), (139, 29), (126, 31), (112, 33.6), (96, 33)]), tones, turn=2)
    folds(p, b, tones, (0, 1.6, (112, 27.8), (126, 26), (138, 26)), (3, 1.5, (91, 30), (106, 31.4), (122, 29.4)))


def head_plumed(p, shell, plume):
    """The guard's open helm in the crown's colours: a gold brow, and a plume that has room behind it."""
    m = p.part(fill([(119, 13), (116, 7.4), (104, 6.6), (90, 8), (79, 14), (72, 24), (68, 39, 1), (75, 32), (75, 43, 1), (82, 33), (83, 40, 1), (90, 28), (99, 19), (108, 15)]), plume[1], INK)
    folds(p, m, plume, (2, 4, (110, 13), (92, 16), (81, 27), (76, 38)), (0, 2.6, (114, 8.6), (98, 8), (84, 13), (74, 25)), (3, 1.4, (108, 11.6), (92, 13), (80, 22), (73, 34)), (3, 1.4, (104, 15), (91, 20), (83, 31)), (0, 1.3, (106, 10), (92, 11), (80, 19)))
    kept = dict(p.px)
    head_guard(p, shell, plume)
    p.px.update({q: c for q, c in kept.items() if q[0] < 97})
    b = cel(p, brush([(97.6, 30), (111, 31.6), (128.6, 28.6)], 4, 4.6, 4), BRASS, turn=1)
    p.put([(104, 30), (122, 29)], BRASS[3], b)
    ridge = brush([(114, 12), (117, 20), (116.6, 28)], 2, 2.6, 2.6)
    p.put(ridge, BRASS[1], set(p.px))
    p.put({q for q in ridge if (q[0] - 1, q[1]) not in ridge}, BRASS[0])


def head_circlet(p, down):
    """A hoop of gold with the sun on it, a wing laid back from each temple; their own hair stands in it."""
    for pts, w in (([(121, 21), (125, 13), (124, 4)], (4, 5, 1.4)), ([(123, 22), (129, 16), (131, 8)], (4, 4.4, 1.4))):
        cel(p, brush(pts, *w), down[1:] + down[3:], turn=1)
    head_bare(p)
    b = cel(p, brush([(97.6, 24), (111, 27), (129, 22.6)], 3, 3.4, 3), BRASS, turn=1)
    p.put([(104, 25), (110, 26)], BRASS[0], b)
    gem = p.part(oval(125, 23, 3, 3.4), "f4cc50", INK)
    p.put(oval(124.4, 22, 1.4, 1.6), "fff6c0", gem)
    for pts, w in (([(108, 29), (98, 28), (88, 27)], (6, 5.4, 1.6)), ([(108, 26), (95, 22), (82, 19)], (7, 6.4, 1.6)), ([(109, 23), (96, 14), (80, 7)], (8, 7.4, 1.6))):  # its feathers, the longest over the rest
        m = cel(p, brush(pts, *w), down, turn=2)
        (x0, y0), (x1, y1), (x2, y2) = pts
        line(p, [(x0 - 4, y0 + .6), (x1, y1 + 1), (x2 + 5, y2 + 1.6)], down[2], m)
    p.put(oval(108, 25.6, 2.2, 2.4), BRASS[1])
    p.put([(107, 24), (108, 24), (107, 25)], BRASS[0])


def head_swept(p, shell, band, bone):
    """Open like the guard's, every piece of it a scale of his; two horns laid back out of the wind."""
    horn(p, [(119, 16), (112, 10), (101, 5.6), (89, 6)], (6, 5, 1.4), bone)
    head_guard(p, shell, None)
    dome = fill([(98.6, 30), (98, 22), (102.6, 14.6), (110, 11), (118, 12), (124.6, 17), (127, 24), (127, 29), (113, 32)])
    p.put(scales(dome, 61), shell[3])
    p.put(shift(scales(dome, 61), 0, -1) & {q for q in dome if q[0] > 111}, shell[0])
    b = cel(p, brush([(97.6, 30), (111, 31.6), (128.6, 28.6)], 4, 4.6, 4), band, turn=1)
    p.put([(104, 30), (122, 29)], band[3], b)
    horn(p, [(111, 25), (98, 24), (84, 18), (72, 7)], (10, 7.4, 1.4), bone)


def head_star(p, tones):
    """Tall, soft, and nothing in it: it fell back over, and a star has gone with the tip."""
    nape(p)
    f = face(p)
    ear(p)
    locks(p)
    shaded(p, {q for q in f if q[1] < 33})
    crown = cel(p, fill([(100, 29), (102, 21), (99.6, 15.4), (93, 13.4), (86, 16), (81, 23), (76.6, 28, 1), (76, 19), (81, 11), (91, 7), (105, 7), (116, 11), (124, 19), (128, 26), (114, 30)]), tones, (1, -.8), 4)
    folds(p, crown, tones, (3, 1.8, (104, 10), (110, 17), (111, 24)), (2, 2.6, (98, 9), (106, 14), (105, 25)), (3, 1.6, (92, 8), (87, 12), (81, 20)), (0, 1.8, (112, 11), (119, 17), (123, 23)), (0, 1.3, (98, 8), (89, 9), (82, 14)))
    band = {q for q in crown if q[1] > 23 - (q[0] - 100) * .06 and q[0] > 96}
    p.put(band, BRASS[1])
    p.put({q for q in band if (q[0], q[1] - 1) not in band}, BRASS[0])
    b = cel(p, fill([(83, 28), (96, 25.6), (112, 26.6), (129, 23.6), (146, 25), (140, 29.4), (127, 31), (112, 33.6), (95, 33)]), tones, turn=2)
    folds(p, b, tones, (0, 1.6, (112, 28), (127, 26), (140, 26.4)), (3, 1.5, (90, 30), (105, 31.6), (122, 29.4)))
    star(p, 117, 17, BRASS[0], 2)
    star(p, 77, 28, BRASS[0])
    p.put({(108, 12), (92, 11), (103, 20)}, BRASS[0], crown)


def head_nightcap(p, tones):
    """Rolf's: knitted, long, and it falls where it likes."""
    nape(p)
    face(p)
    ear(p)
    locks(p)
    wool = ramp("f2e8f4 cdb9dc 9c84b8 6a5688")
    fall = cel(p, brush([(108, 15), (95, 15), (89, 25), (90, 39)], 13, 12, 5), tones, (1, -.8), 4)
    folds(p, fall, tones, (3, 1.5, (103, 13), (95, 20), (92, 33)), (0, 1.6, (101, 10), (91, 16), (88, 26)))
    cap = cel(p, fill([(100, 28), (99, 19), (104, 12), (113, 10), (121, 13), (126, 20), (126.6, 26), (113, 30)]), tones, (1, -.8), 4)
    for y in (15, 20):  # its rings
        for on, c in ((cap, [(100, y + 2), (112, y), (125, y + 1)]), (fall, [(84, y + 10), (90, y + 8), (99, y + 9)])):
            p.put({q for q in stroke(c) if q[0] % 3}, wool[2], on)
            p.put({q for q in stroke(moved(c, 0, 1)) if q[0] % 3}, tones[3], on)
    cuff = cel(p, brush([(99, 28.6), (112, 30), (127, 26)], 6, 6.4, 6), wool, turn=2)
    for x in range(100, 128, 3):
        line(p, [(x, 24), (x + .6, 34)], wool[2], cuff)
    cel(p, oval(90, 42, 4.8, 4.8), ramp("ffffff ece2ec c0b2c8 8c7e9c"), turn=2)
    p.put([(88, 41), (91, 43), (90, 40)], "c0b2c8")


def head_crown(p):
    """The village's: a hoop of brass off the inn's old pot, and on it what each of them gave: Sela's spoon, a bit of Vex's
    glass, the courier's own seal, Bram's button, a bell of Wren's. Their hair stands in it."""
    head_bare(p)
    tips = [(99.6, 12.6), (106.2, 10), (113.2, 7), (120.2, 8.6), (126.6, 11)]
    dips = [(103.2, 20.6), (109.8, 21.6), (116.8, 20.8), (123.4, 18.4)]
    zigzag = [q for pair in zip(tips, dips + [(129, 19)]) for q in ((*pair[0], 1), (*pair[1], 1))]
    c = cel(p, fill([(98, 22, 1), *zigzag, (128.4, 25, 1), (121, 28.4), (112, 30), (104, 29.4), (98.6, 27.6, 1)]), BRASS, (1, -.7), 3)
    for (x, y), (a, b) in zip(tips, dips + [(129, 19)]):  # each point's own light, and its shade
        line(p, [(x + .8, y + 3), (a - .8, b - .4)], BRASS[0], c)
        line(p, [(x - .6, y + 3), (x - 2, b)], BRASS[2], c)
    line(p, [(98, 23.4), (105, 25.4), (113, 25.8), (121, 24.2), (128.6, 21)], BRASS[3], c)
    line(p, [(98, 24.4), (105, 26.4), (113, 26.8), (121, 25.2), (128.6, 22)], BRASS[0], c)
    line(p, [(98.6, 27), (105, 28.6), (113, 29), (121, 27.4), (128, 24.4)], BRASS[2], c)
    spoon = p.part(oval(99.6, 11.4, 2.3, 3.2), IRON[1], INK)
    p.put(oval(100.2, 10.6, 1.2, 1.6), IRON[0], spoon)
    glass = p.part(fill([(106.2, 5, 1), (108.6, 8.6, 1), (106.2, 12, 1), (103.8, 8.6, 1)]), "5fa05a", INK)
    p.put({(106, 7), (107, 8), (107, 9)}, "c4ec9c", glass)
    p.put({(105, 9), (105, 10), (106, 11)}, "2f6a4c", glass)
    button = p.part(oval(120.2, 7.2, 2.6, 2.6), "5588c4", INK)
    p.put(oval(120.8, 6.4, 1.4, 1.2), "9cc8ea", button)
    p.put({(119, 8), (121, 8)}, "26365e", button)
    bell = p.part(oval(126.8, 9.8, 2.4, 2.6), COPPER[0], INK)
    p.put({(125, 10), (125, 11), (126, 12)}, COPPER[1], bell)
    p.put({(127, 11), (127, 12)}, COPPER[3], bell)
    seal = p.part(oval(113.4, 21.6, 3.4, 3.4), RED[1], INK)
    p.put(oval(114, 20.8, 2, 1.8), RED[0], seal)
    p.put({(112, 23), (113, 24), (114, 24)}, RED[2], seal)
    p.put(box(113, 7, 1, 2), "fffaea", c)


def flake(p, x, y, c):
    p.put([(x, y), (x, y - 2), (x, y + 2), (x - 2, y), (x + 2, y), (x - 1, y - 1), (x + 1, y + 1), (x + 1, y - 1), (x - 1, y + 1)], c)


def star(p, x, y, c, r=1):
    p.put({(x + d, y) for d in range(-r, r + 1)} | {(x, y + d) for d in range(-r, r + 1)}, c)


def head_fur(p, tones, lining):
    """Yeti fur, lined with lily-woven cloth, its tip bent by the cold, an icicle on it."""
    f = face(p)
    shaded(p, {q for q in f if q[1] < 31 or q[0] < 112})
    p.part(poly((77, 27), (81.6, 26), (79.6, 35)), "d8f0fc", INK)
    hood = fill([(124, 20, 1), (118, 12), (108, 8), (97, 7), (87, 9), (80, 16), (77, 28, 1), (82, 27, 1), (86, 21), (92, 19), (96.6, 24), (96, 34), (93, 44), (89, 52, 1), (94, 53), (93, 58, 1), (99, 56.6), (103, 61, 1), (109, 58), (115, 61, 1), (119, 57), (125, 57, 1), (118, 50), (111, 44), (108, 36), (111, 28), (117, 24), (125, 25, 1)])
    m = cel(p, hood, tones, (1, -.8), 4)
    folds(p, m, tones, (2, 5, (105, 14), (101, 30), (101, 48)), (2, 2.6, (95, 12), (86, 14), (80, 24)), (3, 1.4, (99, 20), (100, 30), (98, 42)), (3, 1.4, (106, 34), (104, 46), (106, 56)),
          (0, 2.2, (117, 15), (108, 11), (97, 10)), (0, 1.6, (107, 20), (104, 30), (105, 38)), (0, 1.4, (97, 44), (96, 50), (97, 55)), (3, 1.2, (110, 14), (105, 17), (103, 23)), (0, 1.5, (110, 47), (111, 52), (114, 57)))
    inside = brush([(125, 25), (116, 26.6), (111.6, 34), (113, 42), (119, 48)], 4, 4.6, 4)
    p.part(inside, lining[1], INK)
    p.put(shift(inside, -2, 0) & inside, lining[2])
    ruff(p, [(122, 21), (115, 22), (109.6, 27), (107, 34), (108.6, 41), (113, 47), (119, 52)])


# What is worn. Each body is four layers: `wind` (cloak and scarf's ends, all that the wind moves), `back` (legs), its
# own (torso, far arm, scarf) and `arm` (the near one, over the weapon's haft).
CHEST = [(102, 50), (98, 57), (98, 67), (101, 78), (99, 90), (96.4, 101, 1), (105, 103.6), (117, 103), (131, 100, 1), (128, 89), (126, 78), (130.6, 67), (130, 57), (124, 50), (113, 48)]


def far_arm(p, tones, w=(11, 10.5, 7)):
    s = cel(p, brush(FAR, *w), tones, (1, -.6), 3)
    folds(p, s, tones, (2, 2.4, (126, 62), (131, 73), (137, 80)), (3, 1.4, (130, 72), (134, 77), (133, 82)), (3, 1.2, (139, 75), (140, 79), (139, 82)), (0, 1.4, (131, 62), (135, 70), (141, 74)))
    return s


def near_arm(p, tones, w=(12.4, 11.4, 7.4), cuff=None):
    m = cel(p, brush(ARM, *w), tones, (1, -.6), 3)
    folds(p, m, tones, (2, 3.4, (96, 60), (90, 69), (86, 78)), (3, 1.5, (87, 71), (91, 76.6), (96, 76)), (3, 1.4, (85, 78), (89, 81), (93, 78.6)), (3, 1.2, (100, 66), (97, 71), (96, 75)),
          (0, 1.9, (104, 59), (100, 66), (96, 72)), (0, 1.4, (93, 79), (92, 82), (91, 84)))
    if cuff:
        cel(p, fill([(83, 84.4, 1), (92, 84.4, 1), (92.4, 89, 1), (83.6, 89.4, 1)]), cuff, turn=1)
    return m


def trunk(p, tones, pts=CHEST):
    """The chest and what falls from it to the thighs: its far side in the light."""
    chest = fill(pts)
    cel(p, chest, tones, (1, -.7), 5)
    p.put(fill([(97, 57), (106, 55), (106, 68), (109, 79), (105, 92), (107, 104), (94, 103, 1), (98, 90), (100, 78), (96, 67)]), tones[2], chest)
    folds(p, chest, tones, (3, 1.6, (121, 77), (120, 88), (123, 103)), (3, 1.6, (104, 86), (102, 94), (100, 103)), (3, 1.4, (112, 87), (111, 94), (110, 103)), (0, 1.6, (128, 58), (127, 68), (124, 76)),
          (0, 1.6, (125, 87), (127, 93), (129, 99)), (0, 1.5, (115, 88), (116, 95), (116, 102)), (1, 2, (108, 88), (107, 95), (106, 102)), (3, 1.3, (99, 70), (103, 74), (108, 75)), (2, 1.5, (112, 72), (117, 75), (120, 75)))
    return chest


def belt(p, tones=LEATHER, buckle=True):
    b = cel(p, fill([(100, 78.6, 1), (113, 81), (126, 78, 1), (127, 83, 1), (113, 86), (100, 84, 1)]), tones, turn=1)
    line(p, [(102, 83), (113, 85), (124, 82)], tones[3], b)
    if buckle:
        k = p.part(box(118, 79, 6, 7), BRASS[1], INK)
        p.put(box(120, 81, 2, 3), tones[3])
        p.put(edge(k, 0, -1), BRASS[0])
        p.put(edge(k, 0, 1), BRASS[2])


def shirt(p, chest, tones, dark):
    """The linen at the neck of what is worn over it."""
    v = fill([(112, 50, 1), (124, 50, 1), (123, 57), (117.6, 69, 1), (113.6, 60)]) & chest
    p.put(near(v) & chest, dark)
    p.put(v, tones[1])
    p.put({q for q in v if (q[0] - 2, q[1]) not in v}, tones[2])
    line(p, [(119, 58), (118, 65)], tones[2], v)


def four(back, body, arm, wind=tail):
    """The four layers, each finished."""
    return [painted(lambda p, f=f: f(p)) for f in (wind, back, body, arm)]


def plain():
    """What they left home in."""
    def body(p):
        far_arm(p, LINEN)
        chest = trunk(p, MOSS)
        shirt(p, chest, LINEN, MOSS[3])
        for y in (90, 95):
            p.put(box(125, y, 2, 1), BRASS[1])
        belt(p)
        scarf(p)
    return four(lambda p: legs(p, EARTH), body, lambda p: near_arm(p, LINEN, cuff=LINEN))


# What each of the seven left home in: the same clothes the small hero wears (tools/hand/hero.py, classes()).
RUST, SKY = ramp("eaa86a b56c42 7e4438 4c2a30"), ramp("8fbce6 4f80be 345690 23335f")
PLUM, GOLDEN = ramp("8f78b8 5a4688 3e2f62 281d40"), ramp("ffe796 e6b444 a87236 643f30")
FOREST, ARMING = ramp("8fb474 47724e 2f5444 213a38"), ramp("93a4bc 5f7492 435470 2c3750")
ASHEN, WOOL = ramp("8f8798 5d5468 443c50 2c2536"), ramp("fff9ea f0e2c8 cbb8a8 948090")
SEAMS = [(103, 101), (107, 106), (112, 111), (117, 117), (122, 123), (127, 129)]


def seams(p, m, tones, top=52, low=104):
    """Quilting: a dark seam down the cloth every few pixels, the swell beside it in the light."""
    for a, b in SEAMS:
        way = [(a, top), (a + .4, (top + low) / 2), (b, low)]
        line(p, way, tones[3], m)
        line(p, moved(way, 1, 0), tones[0] if a > 108 else tones[1], m)


def skirts(p, m, tones, low):
    """The folds of what falls from the waist to the knee, on `m`."""
    folds(p, m, tones, (2, 4, (101, 86), (97, 104), (94, low)), (3, 1.7, (106, 88), (103, 104), (101, low)), (3, 1.7, (112, 90), (111, 106), (110, low)), (0, 1.8, (115, 88), (115, 104), (115, low)),
          (3, 1.7, (122, 88), (125, 104), (127, low)), (0, 1.9, (127, 87), (131, 103), (134, low - 2)))


KNEE = [(101, 78), (98, 90), (94, 106), (90, 121, 1), (101, 125), (115, 124), (128, 125), (138, 120, 1), (133, 100), (126, 78)]


def quilted():
    """A soldier's quilted coat, a cap of leather on the shoulder that has been hit most."""
    def body(p):
        s = far_arm(p, RUST, (11.6, 11, 8))
        for pts in ([(127, 57), (134, 69), (145, 74)], [(123, 61), (130, 74), (140, 80)]):
            line(p, pts, RUST[3], s)
        bracer(p, LEATHER, True)
        chest = trunk(p, RUST)
        seams(p, chest, RUST)
        p.put({q for q in chest if (q[0], q[1] + 3) not in chest and q[1] > 90}, LEATHER[2])
        shirt(p, chest, LINEN, RUST[3])
        for y in (58, 63, 68):  # its ties
            line(p, [(112.6, y), (123, y + .6)], LEATHER[1], chest)
        cel(p, fill([(99.6, 77, 1), (113, 80), (126.6, 77, 1), (127.4, 84, 1), (113, 87), (99.6, 85, 1)]), LEATHER, turn=1)
        belt(p, LEATHER)
        scarf(p)

    def arm(p):
        s = near_arm(p, RUST, (13, 12, 8))
        for pts in ([(104, 57), (94, 73), (89, 86)], [(98, 56), (89, 71), (85, 83)]):
            line(p, pts, RUST[3], s)
            line(p, moved(pts, 1, 0), RUST[0], s)
        bracer(p, LEATHER)
        pauldron(p, LEATHER, BRASS, 2)
    return four(lambda p: legs(p, ramp("727c9c 4c5676 363d58 24283e")), body, arm)


def student():
    """A long coat with ink on its cuff, and a hem that has met its owner's homework."""
    front = [(102, 50), (98, 57), (98, 67), (101, 78), (97, 92), (92, 110), (88, 123, 1), (99, 127), (109, 126, 1), (111, 104), (112, 84), (111, 66), (108, 52)]
    other = [(124, 50), (130, 57), (131, 67), (127, 78), (133, 98), (139, 120, 1), (131, 124), (125, 123, 1), (122, 102), (120.6, 84), (122, 68), (123, 58)]

    def singed(m):
        """What a small fire leaves of a hem."""
        for x, y, w, h in ((91, 127, 2.6, 7), (98, 129, 2, 6), (105, 129, 2.6, 9), (128, 126, 2.4, 8), (135, 125, 2, 6)):
            m = m - poly((x - w, y), (x + w, y), (x, y - h))
        return m

    def burnt(p, m):
        low = {q for q in m if q[1] > 108 and any((q[0] + i, q[1] + j) not in m for i, j in ((0, 1), (0, 2), (0, 3)))}
        p.put(near(low) & m, "5a4450")
        p.put(low, "2e2434")
        p.put({q for q in low if (q[0], q[1] - 1) not in low and q[0] % 5 == 1}, "f09040")
        p.put({q for q in low if (q[0], q[1] - 1) not in low and q[0] % 10 == 6}, "ffd98c")

    def back(p):
        cel(p, singed(fill([(100, 78), (95, 100), (90, 122, 1), (104, 126), (118, 123), (130, 125), (137, 119, 1), (130, 96), (126, 78)])), SKY[2:] + SKY[3:] * 2, turn=2)
        legs(p, EARTH)

    def body(p):
        far_arm(p, SKY, (12, 11.4, 9))
        cel(p, fill([(136, 70, 1), (146, 72.6, 1), (146, 82, 1), (134, 84.6, 1)]), LINEN, turn=2)
        chest = cel(p, fill([(104, 50), (104, 66), (106, 80, 1), (114, 83), (123, 80, 1), (127, 66), (126, 50)]), WOOL, (1, -.6), 4)
        folds(p, chest, WOOL, (3, 1.3, (116, 62), (116, 72), (115, 81)), (2, 2, (111, 60), (112, 70), (111, 80)))
        for y in (62, 68, 74):
            p.put([(118, y)], BRASS[2])
        cel(p, brush([(105, 80), (114, 83.4), (124, 80)], 5, 5, 5), PLUM, turn=1)
        for pts, way in ((other, (1, -.4)), (front, (1, -.6))):
            m = cel(p, singed(fill(pts)), SKY, way, 4)
            folds(p, m, SKY, (2, 4, (100, 58), (103, 74), (96, 108)), (3, 1.8, (105, 72), (104, 96), (99, 122)), (0, 1.8, (109, 86), (108, 104), (106, 120)), (3, 1.6, (126, 86), (129, 104), (131, 120)), (0, 1.8, (130, 88), (134, 104), (136, 117)),
                  (0, 1.5, (129, 58), (129, 67), (126, 76)), (3, 1.3, (99, 70), (103, 74), (108, 75)))
            burnt(p, m)
        for c in ([(108, 50, 1), (102, 52), (106, 62), (111.6, 71, 1), (112, 60)], [(124, 50, 1), (130, 52), (127.6, 62), (122.4, 70, 1), (122, 60)]):  # lapels
            cel(p, fill(c), SKY, turn=2)
        scarf(p)

    def arm(p):
        near_arm(p, SKY, (13, 12, 9))
        c = cel(p, fill([(82, 79, 1), (95.6, 80, 1), (94, 89, 1), (82, 89.4, 1)]), LINEN, turn=2)
        p.put({(86, 84), (87, 84), (87, 85), (89, 82), (84, 86)}, SKY[3], c)
    return four(back, body, arm)


def sneak():
    """Nothing that shines, nothing that flaps, and a strap of small knives."""
    def body(p):
        s = far_arm(p, ramp("c4c0cc 928d9e 6c6678 48425a"))
        p.put({q for q in s if (q[0] - q[1]) % 5 == 0 and q[0] > 134}, LINEN[3])
        chest = trunk(p, ASHEN)
        shirt(p, chest, ramp("c4c0cc 928d9e 6c6678 48425a"), ASHEN[3])
        for a in ((103, 88), (118, 89)):  # two pockets, buttoned
            k = p.part(poly(a, (a[0] + 7, a[1] + .6), (a[0] + 7, a[1] + 8), (a[0], a[1] + 7.4)) & chest, ASHEN[1], ASHEN[3])
            p.put(edge(k, 0, -1), ASHEN[0])
            p.put(box(a[0] + 3, a[1] + 2, 2, 1), BRASS[1])
        strap = cel(p, brush([(102, 53), (113, 67), (127, 82)], 5, 5, 5) & chest, LEATHER, turn=1)
        for x, y in ((106, 58), (112, 65), (118, 72)):  # hilts out, points down the strap
            b = p.part(brush([(x, y), (x + 1.6, y + 7)], 2.4, 2.4, 1), IRON[1], INK)
            p.put({q for q in b if q[0] > x}, IRON[2])
            p.part(box(x - 1, y - 3, 3, 3), LEATHER[3], INK)
        line(p, [(104, 54), (114, 66), (126, 80)], LEATHER[0], strap)
        belt(p, LEATHER)
        scarf(p)

    def arm(p):
        s = near_arm(p, ramp("c4c0cc 928d9e 6c6678 48425a"))
        wrap = cel(p, fill([(83, 74, 1), (95.6, 76, 1), (92.6, 89, 1), (83, 89, 1)]), LINEN, (1, -.4), 3)
        for y in (77, 80, 83, 86):
            line(p, [(82, y), (96, y + 3)], LINEN[3], wrap)
        p.put(near(wrap) & s, ASHEN[3])
    return four(lambda p: legs(p, ramp("6e687e 474058 322c42 211d2e")), body, arm)


def shepherd():
    """Undyed wool to the knee, a fleece over it, a rope round it. It smells of sheep and of clean bandages."""
    def back(p):
        cel(p, fill([(101, 80), (96, 104), (91, 122, 1), (104, 124), (120, 122), (131, 124), (137, 119, 1), (127, 80)]), WOOL[2:] + WOOL[3:] * 2, turn=2)
        legs(p, EARTH)

    def body(p):
        far_arm(p, WOOL, (12.4, 12, 9.6))
        cel(p, fill([(137, 70.6, 1), (147, 73, 1), (147, 82.6, 1), (136, 85, 1)]), BRASS, turn=1)
        s = cel(p, fill(KNEE), WOOL, (1, -.5), 5)
        skirts(p, s, WOOL, 122)
        hem = {q for q in s if (q[0], q[1] + 4) not in s and q[1] > 108}
        p.put(hem, BRASS[1])
        p.put({q for q in hem if q[0] < 100}, BRASS[2])
        p.put({q for q in s - hem if (q[0], q[1] + 1) in hem}, WOOL[3])
        chest = trunk(p, WOOL, CHEST[:3] + [(101, 78), (100, 84, 1), (113, 87), (127, 84, 1)] + CHEST[-5:])
        hide = {q for q in chest if q[0] < 112 or q[0] > 121} & fill([(97, 48), (96, 68), (99, 79, 1), (113, 80), (130, 79, 1), (133, 60), (126, 48)])
        cel(p, hide, DEER, (1, -.7), 4)
        fleece(p, [(111, 56), (111, 62), (111, 68), (110, 74), (122, 56), (122, 62), (122, 68), (121, 74), (105, 79), (100, 78), (126, 78)], 2.8)
        rope = cel(p, brush([(100, 82), (113, 85), (127, 81.6)], 4, 4, 4), BRASS, turn=1)
        p.put({q for q in rope if (q[0] + q[1]) % 4 == 0}, BRASS[3])
        for c in ([(119, 85), (117, 94), (118, 102)], [(121, 85), (123, 92), (122, 98)]):
            m = cel(p, brush(c, 2.6, 2.6, 3.4), BRASS, turn=1)
            p.put({q for q in m if (q[0] + q[1]) % 4 == 0}, BRASS[3])
        cel(p, oval(120, 84, 3, 3), BRASS, turn=1)
        fleece(p, [(128, 52), (132, 56), (134, 61)], 4)
        scarf(p)

    def arm(p):
        near_arm(p, WOOL, (13.4, 12.6, 10))
        cel(p, fill([(81, 82, 1), (95.6, 83, 1), (94, 90, 1), (81, 90.4, 1)]), BRASS, turn=1)
        fleece(p, [(107, 53), (101, 52), (96, 55), (92, 60), (89, 65), (95, 65), (101, 62)], 4.6)
    return four(back, body, arm)


def fleece(p, spots, r):
    """Wool as it grows: knots of it, each with its own light."""
    tones = ramp("fffdf4 eee4d2 c4b4a6 8e7c86")
    m = set().union(*(oval(x, y, r, r * .92) for x, y in spots))
    cel(p, m, tones, turn=2)
    for i, (x, y) in enumerate(spots):
        p.put(stroke([(x - r * .5, y + r * .5), (x + r * .2, y + r * .7), (x + r * .7, y)]), tones[2], m)
        p.put([(round(x + r * .2), round(y - r * .5)), (round(x + r * .5), round(y - r * .3))], tones[0], m)


def forester():
    """Leaf green, laced, and a hood's worth of shoulders."""
    def body(p):
        far_arm(p, LINEN)
        bracer(p, LEATHER, True)
        chest = trunk(p, FOREST)
        p.put({q for q in stroke([(97, 100), (105, 102), (117, 101), (130, 98)]) if q[0] % 3}, FOREST[0], chest)
        shirt(p, chest, LINEN, FOREST[3])
        for y in (59, 64, 69):  # laced
            line(p, [(113.6, y), (122, y + 3)], PAGE[2], chest)
            line(p, [(122, y), (113.6, y + 3)], PAGE[1], chest)
        for y in (90, 95):
            p.put(box(125, y, 2, 1), BRASS[1])
        belt(p)
        cape(p, ramp("a8c470 5c8a48 3f6442 294238"))
        leaf = p.part(fill([(121, 57, 1), (126, 53), (132, 55, 1), (128, 60)]), BRASS[1], INK)
        line(p, [(122, 57), (131, 55.4)], BRASS[3], leaf)
        scarf(p)

    def arm(p):
        near_arm(p, LINEN)
        bracer(p, LEATHER)
        cape(p, ramp("a8c470 5c8a48 3f6442 294238"), False)
    return four(lambda p: legs(p, ramp("b08a68 7c5a48 583e3e 392a30")), body, arm)


def oathtaker():
    """A padded coat for the road, and over it a tabard in the colour of morning."""
    def body(p):
        s = far_arm(p, ARMING, (11.6, 11, 8))
        for pts in ([(127, 57), (134, 69), (145, 74)], [(123, 61), (130, 74), (140, 80)]):
            line(p, pts, ARMING[3], s)
        bracer(p, LEATHER, True)
        chest = trunk(p, ARMING)
        seams(p, chest, ARMING)
        t = cel(p, fill([(108, 51, 1), (124, 51, 1), (125, 64), (123, 80), (126, 100), (129, 118, 1), (118, 121, 1), (107, 118, 1), (109, 98), (110, 80), (107, 64)]), GOLDEN, (1, -.6), 4)
        band = fill([(113, 50, 1), (119, 50, 1), (119.6, 80), (121, 124, 1), (114, 124, 1), (114, 80)]) & t
        p.put(near(band) & t, GOLDEN[2])
        p.put(band, WOOL[1])
        p.put({q for q in band if (q[0] - 2, q[1]) not in band}, WOOL[2])
        folds(p, t, GOLDEN, (3, 1.5, (110, 88), (109, 104), (109, 118)), (0, 1.6, (123, 88), (125, 102), (126, 115)))
        folds(p, band, WOOL, (3, 1.3, (116, 88), (115.4, 104), (115, 120)), (0, 1.4, (119, 90), (119, 104), (119.6, 118)))
        hem = {q for q in t if (q[0], q[1] + 3) not in t and q[1] > 100}
        p.put(hem, GOLDEN[2])
        belt(p)
        cape(p, GOLDEN)
        scarf(p)

    def arm(p):
        s = near_arm(p, ARMING, (13, 12, 8))
        for pts in ([(104, 57), (94, 73), (89, 86)], [(98, 56), (89, 71), (85, 83)]):
            line(p, pts, ARMING[3], s)
            line(p, moved(pts, 1, 0), ARMING[0], s)
        bracer(p, LEATHER)
        cape(p, GOLDEN, False)
    return four(lambda p: legs(p, ramp("727c9c 4c5676 363d58 24283e")), body, arm)


def mourner():
    """Buttoned to the chin in bone, its hem worn to threads. Black, they said, was too cheerful."""
    def ends(m):
        for x, y, w, h in ((93, 126, 2.4, 8), (99, 128, 2.4, 11), (106, 128, 2.2, 7), (113, 128, 2.6, 12), (121, 128, 2.2, 8), (128, 127, 2.4, 11), (135, 124, 2, 7)):
            m = m - poly((x - w, y), (x + w, y), (x + .6, y - h))
        return m

    def back(p):
        cel(p, ends(fill([(101, 80), (96, 104), (91, 124, 1), (104, 127), (120, 125), (131, 127), (137, 121, 1), (127, 80)])), PLUM[2:] + PLUM[3:] * 2, turn=2)
        legs(p, ramp("6a6480 45405a 312c42 201c2e"))

    def body(p):
        far_arm(p, PLUM, (12, 11.6, 10))
        s = cel(p, ends(fill(KNEE)), PLUM, (1, -.5), 5)
        skirts(p, s, PLUM, 120)
        chest = cel(p, fill([(102, 50), (98, 57), (98, 67), (101, 79, 1), (113, 82), (127, 79, 1), (131, 67), (130, 57), (124, 50), (113, 48)]), PLUM, (1, -.7), 5)
        folds(p, chest, PLUM, (2, 5, (102, 56), (103, 68), (105, 78)), (0, 1.8, (128, 58), (128, 68), (125, 76)), (3, 1.4, (99, 70), (104, 74), (109, 75)))
        way = [(119, 54), (119, 80), (120, 100), (122, 123)]
        for m in (chest, s):
            line(p, way, PLUM[3], m)
            line(p, moved(way, 1, 0), PLUM[0], m)
        for y in (60, 66, 72, 91, 98):  # small bones, each through its loop
            line(p, [(114, y), (118, y)], PLUM[3], chest | s)
            b = p.part(box(117, y - 1, 5, 2), PAGE[0], INK)
            p.put({q for q in b if q[1] == y}, PAGE[2])
        belt(p, ramp("7a7490 4c465e 342f44 221e30"))
        cel(p, fill([(101, 46, 1), (97, 51), (99, 57), (107, 60), (113, 56), (106, 51)]), PLUM, turn=2)
        cel(p, fill([(127, 46, 1), (132, 51), (130, 58), (124, 60), (121, 56), (125, 51)]), PLUM, turn=2)
        scarf(p)

    def arm(p):
        near_arm(p, PLUM, (13, 12.6, 10))
        c = cel(p, fill([(80.6, 78, 1), (96, 79.6, 1), (94.6, 90, 1), (80.6, 90, 1)]), ramp("a892cc 6f5a98 4c3a72 33264e"), turn=2)
        for y in (82, 86):
            p.put(box(91, y, 2, 1), PAGE[1], c)
    return four(back, body, arm)


def cloak(p, tones, torn=False, sewn=None):
    """Off the shoulders and out on the wind, over the scarf's ends. `sewn(p, m)`: what is sewn on it."""
    pts = [(102, 50), (92, 58), (84, 74), (74, 96), (62, 116), (49, 131, 1), (57, 136), (62, 144, 1), (74, 141), (82, 149, 1), (95, 145), (106, 150, 1), (120, 145), (134, 149, 1), (138, 122), (135, 90), (130, 62), (124, 50)]
    m = fill(pts)
    if torn:
        for x, y, w, h in ((57, 140, 3, 9), (68, 147, 3, 13), (79, 151, 2.6, 9), (90, 151, 3, 15), (101, 152, 2.6, 11), (114, 151, 3, 12), (128, 151, 2.6, 9)):
            m -= poly((x - w, y), (x + w, y), (x + 1, y - h))
    cel(p, m, tones, (1, -.6), 5)
    folds(p, m, tones, (2, 7, (96, 62), (86, 92), (74, 126)), (3, 2, (98, 60), (88, 94), (70, 138)), (3, 2, (95, 78), (90, 108), (86, 144)), (0, 2.6, (92, 62), (78, 92), (60, 124)), (3, 1.8, (84, 84), (72, 108), (58, 130)),
          (0, 2.2, (97, 92), (94, 118), (94, 140)), (3, 2, (128, 70), (134, 104), (131, 142)), (0, 1.8, (132, 80), (136, 104), (135, 130)), (2, 5, (112, 100), (114, 122), (114, 146)))
    if tones is SHADOW:  # stars, few and far
        for x, y in ((73, 122), (84, 134), (81, 106), (92, 122), (66, 132)):
            star(p, x, y, "d8c8f4", x % 2)
    elif tones is OCHRE:  # a patch, sewn by someone in a hurry
        patch = p.part(poly((76, 118), (85, 116), (87, 126), (78, 128)) & m, tones[2], tones[3])
        p.put({q for q in near(patch) if sum(q) % 3 == 0}, PAGE[1], m)
    if sewn:
        sewn(p, m)
    tail(p)


def cape(p, tones, far=True, points=False):
    """What of a cloak lies over a shoulder, on the body (`far`) or on the arm."""
    if far:
        m = cel(p, fill([(103, 50), (100, 57), (106, 60), (115, 59), (124, 61), (133, 66, 1), (133, 58), (126, 50)]), tones, turn=3)
        folds(p, m, tones, (3, 1.5, (110, 54), (116, 57), (126, 58)), (0, 1.6, (120, 56), (127, 56), (131, 62)))
    else:
        pts = [(109, 51), (101, 49.6), (93.6, 53.6), (88, 62), (82.6, 76, 1), (90, 73), (96, 68.6), (103, 65.6), (108.6, 60, 1)]
        m = fill(pts) if not points else fill([(109, 51), (101, 49.6), (93.6, 53.6), (88, 62), (81, 74, 1), (88, 70), (88, 78, 1), (94, 70), (97, 75, 1), (101, 67), (106, 70, 1), (108.6, 60, 1)])
        cel(p, m, tones, turn=3)
        folds(p, m, tones, (2, 4, (100, 51), (92, 58), (86, 71)), (3, 1.6, (103, 51), (95, 59), (89, 72)), (3, 1.4, (107, 53), (102, 59), (98, 67)), (0, 1.7, (105, 51.6), (99, 58), (94, 68)))


def clasp(p, x, y, tones=BRASS, r=2.8):
    cel(p, oval(x, y, r, r), tones, turn=1)


def pauldron(p, tones, rim, lames=1, far=False):
    """A shoulder's plate, ridged where a blade would slide off, or several one over the other."""
    for i in reversed(range(lames)):
        k = i * 4.2
        if far:
            m = fill([(121, 51 + k), (127, 50 + k), (133 + k * .3, 55 + k), (136 + k * .3, 64 + k, 1), (128, 62.6 + k), (121, 59 + k)])
            ridge = [(124, 50 + k), (129, 54 + k), (131, 63 + k)]
        else:
            m = fill([(109, 52 + k), (102, 49.4 + k), (95 - k * .4, 52.6 + k), (90 - k * .4, 59 + k), (87.6 - k * .4, 67 + k, 1), (97 - k * .4, 68.4 + k), (107 - k * .5, 64 + k, 1)])
            ridge = [(103, 49 + k), (97 - k * .4, 57 + k), (95 - k * .4, 68 + k)]
        cel(p, m, tones, turn=3 if not i else 1)
        if not i:
            p.put({q for q in m if (q[0] - ridge[1][0]) * 2 + (ridge[1][1] - q[1]) * .5 < 0}, tones[2])
            line(p, ridge, tones[3], m)
            line(p, moved(ridge, 1, 0), tones[0], m)
        p.put({q for q in m if (q[0], q[1] + 1) not in m or (q[0] - 1, q[1] + 1) not in m}, rim[1])


def bracer(p, tones, far=False):
    if far:
        m = cel(p, fill([(135, 71, 1), (145, 74, 1), (145, 81.6, 1), (134, 84, 1)]), tones, turn=2)
        line(p, [(139, 73), (139, 82)], tones[3], m)
    else:
        m = cel(p, fill([(83, 74, 1), (96, 76, 1), (92.4, 89, 1), (83, 89, 1)]), tones, (1, -.4), 3)
        for y in (78, 84):
            line(p, [(83, y), (95, y + 1)], tones[3], m)


def jerkin(hide, cloth=None, linen=LINEN, trousers=EARTH, torn=False, points=False, touch=None):
    """Laced leather; a cloak over it, or shoulders of the same hide."""
    def body(p):
        far_arm(p, linen)
        bracer(p, hide, True)
        chest = trunk(p, hide)
        p.put({q for q in stroke([(97, 100), (105, 102), (117, 101), (130, 98)]) if q[0] % 3}, hide[0], chest)
        shirt(p, chest, linen, hide[3])
        for y in (62, 66, 70):
            line(p, [(117.6, y), (124, y + 1.4)], PAGE[2], chest)
        if not cloth:
            for x, y in ((103, 60), (108, 64), (104, 70), (110, 74), (128, 62), (127, 70), (103, 96), (109, 97), (116, 97), (127, 95)):
                p.put([(x, y)], BRASS[1])
                p.put([(x, y + 1)], hide[3])
        belt(p, LEATHER if hide is not LEATHER else WOOD)
        cape(p, cloth, points=points) if cloth else pauldron(p, hide, hide, far=True)
        scarf(p)
        if touch:
            touch(p)

    def arm(p):
        near_arm(p, linen)
        bracer(p, hide)
        cape(p, cloth, False, points) if cloth else pauldron(p, hide, hide, 2)
    return four(lambda p: legs(p, trousers), body, arm, (lambda p: cloak(p, cloth, torn)) if cloth else tail)


FERN = ramp("8aac5e 4a7845 2d553e 1c3530")


def leaves(p, m):
    """Sewn in rows from the hem up, one or two of them turned."""
    for row, y in enumerate(range(142, 52, -8)):
        for x in range(44 + row % 2 * 4, 142, 8):
            leaf = fill([(x - 4, y - 5), (x, y - 7), (x + 4, y - 5), (x + 3.4, y + 1), (x - 1, y + 7, 1), (x - 4, y + 1)]) & m
            tones = OCHRE if (row * 5 + x // 8 * 3) % 11 == 0 else FERN
            p.put(near(leaf) & m, tones[3])
            p.put(leaf, tones[1])
            p.put({q for q in leaf if q[0] < x or q[0] < 84 + row}, tones[2])
            line(p, [(x + 1, y - 5), (x, y + 3)], tones[0] if x > 70 else tones[1], leaf)


def bark(p, far=False):
    """A slab of it on a shoulder, broken off above."""
    tones = ramp("c09a72 8a6248 5d4038 3a2a30")
    pts = [(121, 58, 1), (121, 51, 1), (124, 47, 1), (127, 50, 1), (131, 45, 1), (133, 52, 1), (137, 51, 1), (139, 60), (137, 68, 1), (130, 66), (123, 64, 1)] if far else \
        [(110, 52, 1), (107, 49, 1), (103, 44, 1), (101, 48, 1), (96, 43, 1), (94, 50, 1), (88, 49, 1), (86, 60), (84, 73, 1), (91, 71), (97, 74, 1), (103, 69), (109, 67, 1)]
    m = cel(p, fill(pts), tones, turn=3)
    grain = [[(126, 51), (127, 58), (126, 64)], [(131, 49), (132, 58), (131, 66)]] if far else [[(90, 51), (90, 60), (88, 71)], [(96, 47), (96, 58), (94, 72)], [(102, 48), (102, 58), (100, 70)], [(106, 52), (106, 60), (105, 67)]]
    for way in grain:
        line(p, way, tones[3], m)
        line(p, moved(way, 1, 0), tones[0], m)
    moss = {q for q in m if (q[0], q[1] + 3) not in m and (q[0] * 7) % 5 < 3}
    p.put(moss, FERN[1])


def stalker():
    """The deep wood's: soft hide, a cloak sewn of leaves, bark on the shoulders."""
    hide = ramp("b08a62 7c5a44 553c38 362830")

    def body(p):
        far_arm(p, hide)
        bracer(p, hide, True)
        chest = trunk(p, FERN)
        shirt(p, chest, hide, FERN[3])
        for y in (62, 67):  # a peg through a loop
            line(p, [(114, y), (122, y)], PAGE[2], chest)
        for x, y, d in ((104, 87, 13), (111, 88, 14), (118, 87, 13), (125, 85, 13)):  # big ones at the belt
            leaf = p.part(fill([(x - 4, y), (x + 4, y - 1), (x + 4, y + d * .5), (x, y + d, 1), (x - 4, y + d * .5)]), FERN[1], INK)
            p.put({q for q in leaf if q[0] < x}, FERN[2])
            line(p, [(x + 1, y), (x, y + d - 4)], FERN[0], leaf)
        belt(p)
        bark(p, True)
        scarf(p)

    def arm(p):
        near_arm(p, hide)
        bracer(p, hide)
        bark(p)
    return four(lambda p: legs(p, EARTH), body, arm, lambda p: cloak(p, FERN, sewn=leaves))


def reeds(p, near_side):
    """A cape of them, cut in the fen: two rows falling over the shoulders, no two the same length."""
    for row, (n, long) in enumerate(((27, 27), (23, 14))):  # the lower row first, the upper over it
        ways = [(math.radians(-14 + 208 * i / (n - 1)), i) for i in range(n)]
        for a, i in sorted(ways, key=lambda w: math.sin(w[0])):
            c, s = math.cos(a), math.sin(a)
            if (c < -.34) != near_side:
                continue
            drop = long + (0, 4, 1, 6, 2)[i * 2 % 5]
            way = [(114 + 11 * c, 53 + 5 * s), (114 + 25 * c, 57 + 8 * s), (114 + 31 * c, 58 + drop * .55 + 9 * s), (114 + 32 * c, 58 + drop + 9 * s)]
            cel(p, brush(way, 3, 3.8, 1) - NECK - near(NECK), REED if (i + row) % 3 == 0 and row else REED[1:] + REED[3:], turn=1)


def touch_fen(p):
    """Lights in the hem that nobody sewed there."""
    for x, y, r in ((97, 138, 1.8), (105, 128, 1.2), (110, 143, 1.6), (131, 141, 1.8), (135, 130, 1.2), (128, 121, 1)):
        p.put(oval(x, y, r + 1.4, r + 1.4), "5f8a4a")
        p.put(oval(x, y, r, r), "dff0a0")


def nightjar():
    """Midnight leather, strapped across, and a mantle of barred feathers over both shoulders."""
    hide = ramp("667ca6 384774 252d54 181b38")
    jet = ramp("565070 383450 262238 181526")

    def body(p):
        far_arm(p, jet)
        bracer(p, hide, True)
        chest = trunk(p, hide)
        shirt(p, chest, jet, hide[3])
        for way in ([(101, 60), (113, 74), (128, 90)], [(131, 62), (118, 76), (104, 92)]):  # its straps
            strap = cel(p, brush(way, 4, 4, 4) & chest, jet, turn=1)
            p.put({q for q in stroke(way) if q[0] % 4 == 0}, IRON[0], strap)
        clasp(p, 116.6, 77, IRON, 3)
        belt(p)
        for foot, tip in (((137, 60), (148, 82)), ((133, 58), (141, 87)), ((128, 57), (133, 88)), ((136, 55), (150, 70)), ((131, 53), (142, 73)), ((126, 53), (132, 74)), ((132, 50), (143, 60)), ((127, 49), (133, 62))):
            plume(p, foot, tip, 7)
        scarf(p)

    def arm(p):
        near_arm(p, jet)
        bracer(p, hide)
        for foot, tip in (((108, 60), (106, 84)), ((104, 60), (99, 94)), ((99, 60), (91, 103)), ((94, 60), (83, 108)), ((90, 58), (76, 104)), ((87, 56), (72, 92))):
            plume(p, foot, tip, 7.4)
        for foot, tip in (((109, 52), (107, 71)), ((103, 50), (99, 76)), ((97, 50), (90, 78)), ((92, 52), (81, 76)), ((89, 54), (76, 68))):
            plume(p, foot, tip, 7.4)
        for foot, tip in (((108, 48), (107, 58)), ((103, 46), (100, 61)), ((97, 46), (91, 62)), ((93, 49), (84, 60))):
            plume(p, foot, tip, 6.6)
    return four(lambda p: legs(p, jet), body, arm)


def broad(p, far=False):
    """A shoulder of three plates, the upper drawn out to a point, half as broad again as whoever is under it."""
    upper = [(120, 51), (126, 46), (132, 46), (139, 44.6), (148, 38, 1), (147, 49), (144, 61, 1), (133, 62.6), (122, 59)] if far else [(112, 52), (104, 46), (96, 43.6), (88, 45), (81, 43.4), (70, 36, 1), (73.4, 48), (76, 58), (78, 67, 1), (88, 69), (101, 67), (111, 61, 1)]
    lames = [[(124, 66), (133, 70), (142, 69), (140, 79, 1), (133, 80), (126, 75, 1)], [(122, 58), (133, 61), (145, 59), (143, 71, 1), (133, 73), (124, 68, 1)]] if far else \
        [[(79, 74), (88, 78), (98, 76), (105, 70), (102, 80), (95, 85), (87, 87), (80.6, 85, 1)], [(76, 64), (88, 67), (101, 65), (110, 60), (107, 71), (98, 77), (88, 79), (78, 77, 1)]]
    hot = [[(124, 71), (133, 73.6), (143, 72)], [(122, 60.6), (133, 63.4), (145, 62)]] if far else [[(77.6, 78), (88, 80.4), (98, 78), (107, 72)], [(75.6, 68), (88, 70.6), (101, 68.4), (110, 62.4)]]
    for lame, way in zip(lames, hot):
        cel(p, fill(lame), FORGED, turn=2)
        seam(p, way)
    m = cel(p, fill(upper), FORGED, (1, -.8), 4)
    if far:
        folds(p, m, FORGED, (0, 1.8, (127, 49), (135, 48.4), (143, 43.6)), (3, 1.4, (134, 47), (136, 54), (136, 61)), (2, 2.4, (122, 54), (124, 59)))
    else:
        folds(p, m, FORGED, (0, 2.2, (83, 46), (94, 46.4), (103, 48.6), (109, 55)), (2, 4, (76, 47), (80, 57), (82, 65)), (3, 1.4, (75, 40), (85, 48), (91, 58), (92, 68)))


def forged():
    """Copper-red plate with the forge still in its seams, and shoulders one has to turn at a door."""
    def body(p):
        far_arm(p, FORGED, (11.6, 11, 8))
        bracer(p, FORGED, True)
        skirt = cel(p, fill([(101, 78), (99, 90), (96, 104, 1), (106, 107), (118, 106), (133, 102, 1), (129, 89), (126, 78)]), FORGED, (1, -.6), 4)
        line(p, [(114, 86), (114, 106)], FORGED[3], skirt)
        for way in ([(98, 92), (112, 95), (129, 91)], [(97, 99), (112, 102), (131, 97)]):  # tassets
            line(p, way, FORGED[3], skirt)
            line(p, moved(way, 0, 1), FORGED[0], skirt)
        chest = cel(p, fill([(102, 50), (97.6, 57), (98, 67), (102, 79, 1), (113, 82), (126, 79, 1), (131.6, 67), (130.6, 57), (124, 50), (113, 48)]), FORGED, (1, -.7), 5)
        folds(p, chest, FORGED, (2, 5, (101, 56), (103, 67), (107, 77)), (0, 3.4, (126, 60), (127, 67), (123, 74)))
        line(p, [(119, 62), (120, 70), (117, 80)], FORGED[3], chest)
        line(p, [(120, 62), (121, 70), (118, 80)], FORGED[0], chest)
        p.put(brush([(101, 56), (110, 63), (120, 64), (131, 57)], 3, 4.4, 3), HOT[3], chest)  # at the throat, where the neck piece meets the breast
        p.put(brush([(101, 56), (110, 63), (120, 64), (131, 57)], 1.6, 2.8, 1.6), HOT[2], chest)
        p.put(brush([(106, 60), (111, 63), (120, 63.6), (127, 60)], 1, 1.4, 1), HOT[0], chest)
        belt(p)
        broad(p, True)
        scarf(p)

    def arm(p):
        near_arm(p, FORGED, (12.8, 11.8, 8.4))
        bracer(p, FORGED)
        broad(p)
    return four(lambda p: greaves(p, FORGED, FORGED[1:] + FORGED[3:]), body, arm)


def touch_cow(p):
    """It smells of adventure: one patch still has the cow's own coat."""
    patch = p.part(poly((118, 88), (127, 86), (128.4, 96), (119, 98)), PAGE[1], DEER[3])
    p.put(fill([(121, 88), (125, 87), (124, 91), (121, 92)]) | fill([(124, 93), (128, 91), (128, 96), (125, 96)]), "3a3040", patch)
    p.put({q for q in near(near(patch) | patch) if sum(q) % 3 == 0}, PAGE[2])


def touch_traveler(p):
    clasp(p, 127, 57)


def touch_shadow(p):
    clasp(p, 127, 57, ramp("e6d8fa a98ad8 6f529c 44345e"))


def touch_ranger(p):
    leaf = p.part(fill([(121, 57, 1), (126, 53), (132, 55, 1), (128, 60)]), GREEN[0], INK)
    line(p, [(122, 57), (131, 55.4)], GREEN[2], leaf)


def oilcoat(tones):
    """Waxed sailcloth to the knee, buttoned twice over."""
    skirt = [(101, 78), (97, 92), (92, 112), (89, 124, 1), (100, 127), (116, 125, 1), (120, 124, 1), (130, 125), (139, 121, 1), (134, 100), (127, 78)]

    def back(p):
        legs(p, ramp("8d8890 5f5a66 454150 2e2a3a"))

    def body(p):
        far_arm(p, tones, (12, 11.4, 9))
        s = cel(p, fill(skirt), tones, (1, -.5), 5)
        folds(p, s, tones, (3, 2, (104, 84), (100, 104), (96, 124)), (2, 4, (110, 86), (107, 106), (106, 124)), (0, 1.8, (115, 88), (113, 106), (111, 121)), (3, 1.8, (124, 88), (128, 106), (130, 120)), (0, 2, (128, 88), (133, 104), (136, 117)))
        flap = {q for q in s if q[0] < 119 - (q[1] - 80) * .02}
        p.put(near(flap) & s, tones[3])  # one side over the other
        p.put({q for q in near(near(flap)) & s if q not in flap}, tones[2])
        p.put({q for q in stroke([(91, 121), (101, 124), (117, 122)]) | stroke([(121, 121.6), (130, 122), (137, 118)]) if q[0] % 3}, PAGE[2], s)
        chest = cel(p, fill([(102, 50), (98, 57), (98, 67), (101, 79, 1), (113, 82), (127, 79, 1), (131, 67), (130, 57), (124, 50), (113, 48)]), tones, (1, -.7), 5)
        folds(p, chest, tones, (2, 5, (102, 56), (103, 68), (105, 78)), (0, 1.8, (128, 58), (128, 68), (125, 76)), (3, 1.4, (99, 70), (104, 74), (109, 75)))
        line(p, [(119, 54), (119, 80)], tones[3], chest)
        line(p, [(120, 54), (120, 80)], tones[0], chest)
        for x in (113, 125):
            for y in (63, 71):
                clasp(p, x, y, r=1.9)
        belt(p, ramp("96745a 654a3e 453238 2c212c"))
        for c in ([(118, 52, 1), (105, 50, 1), (103, 58), (110, 66, 1), (116, 60)], [(121, 52, 1), (129, 50, 1), (131, 58), (126, 64, 1), (122, 59)]):
            cel(p, fill(c), tones, turn=2)
        scarf(p)

    def arm(p):
        near_arm(p, tones, (13, 12, 9))
        cel(p, fill([(82, 80, 1), (95, 80, 1), (94, 89, 1), (82, 89.6, 1)]), tones, turn=2)
    return four(back, body, arm)


def train(p, tones):
    """The back of a robe, trailing."""
    m = cel(p, fill([(100, 70), (90, 104), (74, 138), (70, 149, 1), (84, 150), (100, 148), (120, 100), (124, 70)]), tones[2:] + tones[3:] * 2, turn=3)
    folds(p, m, tones, (3, 1.8, (94, 104), (86, 126), (78, 148)))


def far_sleeve(p, tones, trim):
    s = cel(p, fill([(122, 52), (131, 56), (137, 68), (147, 72), (147, 84), (142, 97), (134, 102, 1), (130, 88), (124, 74)]), tones, (1, -.6), 4)
    folds(p, s, tones, (2, 3, (128, 66), (133, 80), (134, 96)), (3, 1.5, (132, 68), (138, 80), (138, 94)), (0, 1.6, (133, 60), (139, 70), (145, 75)))
    p.put({q for q in s if (q[0] + 2, q[1] + 1) not in s and q[1] > 72}, trim[1])


def sleeve_end(p, s, tones):
    """The near sleeve is wide: one sees into it, round their wrist."""
    p.part(fill([(82, 86), (93, 86), (95, 92), (92, 99), (84, 101), (80, 95)]) & s, tones[3], INK)


def robe(tones, trim, sash, touch, fur=False, over=None):
    """To the ground, wide sleeves, a band down the front. `over`: what falls over its shoulders."""
    gown = [(102, 50), (98, 58), (99, 68), (102, 78), (98, 98), (92, 122), (86, 148, 1), (98, 152), (112, 150), (128, 153), (143, 149, 1), (138, 124), (131, 98), (126, 78), (130.6, 67), (130, 57), (124, 50), (113, 48)]

    def back(p):
        train(p, tones)

    def body(p):
        far_sleeve(p, tones, trim)
        g = cel(p, fill(gown), tones, (1, -.6), 5)
        p.put(fill([(97, 57), (106, 55), (107, 78), (103, 104), (98, 130), (96, 152, 1), (82, 150, 1), (92, 116), (99, 84), (96, 68)]), tones[2], g)
        folds(p, g, tones, (3, 2, (106, 88), (102, 118), (97, 150)), (3, 2, (113, 90), (111, 122), (109, 150)), (2, 5, (109, 92), (106, 122), (103, 150)), (0, 2, (116, 90), (116, 122), (115, 148)), (3, 2, (123, 88), (129, 118), (132, 151)),
              (0, 2.2, (127, 88), (134, 118), (139, 146)), (0, 1.6, (128, 58), (127, 68), (124, 76)), (3, 1.3, (99, 70), (103, 74), (108, 75)))
        hem = {q for q in g if (q[0], q[1] + 5) not in g and q[1] > 130}
        p.put(hem, trim[1])
        p.put({q for q in hem if (q[0] - 3, q[1]) not in g or q[0] < 104}, trim[2])
        p.put({q for q in g - hem if (q[0], q[1] + 1) in hem}, tones[3])
        b = brush([(121, 54), (119, 78), (121, 112), (123, 152)], 5, 5, 7) & g
        p.put(near(b) & g, tones[3])
        p.put(b, trim[1])
        p.put({q for q in b if (q[0] - 2, q[1]) not in b}, trim[2])
        belt(p, sash, False)
        for c, k in (([(119, 84), (117, 96), (115, 108)], (4, 5, 4)), ([(121, 84), (123, 94), (122, 103)], (4, 4.6, 4))):
            cel(p, brush(c, *k), sash, turn=1)
        clasp(p, 120, 82.6, sash, 3.4)
        if fur:
            ruff(p, [(104, 55), (111, 59), (119, 60), (127, 57), (132, 53)])
        else:
            cape(p, tones)
        if over:
            over(p, False)
        scarf(p)
        touch(p)

    def arm(p):
        s = cel(p, fill([(108, 52), (99, 50.6), (92, 58), (84, 73), (78, 88), (76, 100), (80, 108, 1), (91, 104), (98, 92), (100, 78), (106, 66)]), tones, (1, -.6), 5)
        folds(p, s, tones, (2, 4, (97, 58), (89, 74), (84, 98)), (3, 1.8, (94, 68), (90, 84), (87, 104)), (0, 2.2, (103, 58), (99, 72), (95, 92)), (3, 1.4, (88, 74), (92, 79), (98, 78)))
        cuff = {q for q in s if (q[0], q[1] + 4) not in s and q[1] > 90}
        p.put(cuff, trim[1])
        p.put({q for q in cuff if q[0] < 84}, trim[2])
        p.put({q for q in s - cuff if (q[0], q[1] + 1) in cuff}, tones[3])
        sleeve_end(p, s, tones)
        if fur:
            ruff(p, [(107, 54), (100, 54), (95, 59), (92, 66)])
        if over:
            over(p, True)
    return four(back, body, arm)


def ermine(p, pts, tails):
    """Winter fur over a shoulder, its foot in tufts, black tails hanging along it."""
    m = fill(pts)
    foot = [(x, y) for x, y in m if (x, y + 1) not in m and x % 4 == 0]
    m |= set().union(*(poly((x - 2, y - 1), (x + 2, y - 1), (x - 1, y + 3)) for x, y in foot))
    cel(p, m, WOOL, (1, -.7), 4)
    for x, y in ((q[0], q[1] - 6) for q in tails):  # the lie of the hair, above each
        line(p, [(x, y - 2), (x - 1, y + 1)], WOOL[2], m)
        line(p, [(x + 3, y - 4), (x + 2, y - 2)], WOOL[0], m)
    for x, y in tails:
        p.put(brush([(x + .4, y - 3), (x, y), (x - .6, y + 3)], 1, 2.4, 0), "33293c")


# The crown's mantle: what of it is behind them, and what falls over the near arm.
MANTLE = [(102, 50), (90, 58), (80, 76), (69, 100), (56, 122), (42, 138, 1), (52, 142), (64, 146), (78, 149), (94, 151), (110, 152), (126, 152), (142, 149, 1), (143, 122), (139, 90), (132, 62), (124, 50)]
OVER_ARM = [(107, 52), (98, 51), (89, 57), (80, 73), (73, 94), (66, 118), (57, 143, 1), (68, 147), (81, 149, 1), (83, 122), (87, 96), (95, 78), (104, 66)]


def royal(gown):
    """The crown's mantle, by the village's weaver: red cloth to the heels, a gold hem, winter fur over the shoulders. Under it a
    blue tunic and a courier's trousers, or a gown to the ground; and on the hem, already, the road's mud."""
    cloth, blue = VELVET, ramp("7c96d0 3f5aa4 2c3f7e 1e2856")

    def trimmed(p, m, deep=4):
        """Gold along the foot of `m`."""
        gold = {q for q in m if (q[0], q[1] + deep) not in m and q[1] > 90}
        p.put({q for q in m - gold if (q[0], q[1] + 1) in gold}, cloth[3])
        p.put(gold, BRASS[1])
        p.put({q for q in gold if (q[0], q[1] - 1) not in gold}, BRASS[0])
        p.put({q for q in gold if (q[0], q[1] + 1) not in gold}, BRASS[2])
        return gold

    def muddy(p, gold, *spots):
        for x, y, r in spots:
            p.put(oval(x, y, r, r * .7), "6e4a3c", gold)

    def wind(p):
        m = fill(MANTLE)
        cel(p, m, cloth, (1, -.6), 5)
        folds(p, m, cloth, (2, 8, (96, 62), (84, 94), (66, 138)), (3, 2.2, (97, 62), (84, 104), (60, 166)), (3, 2.2, (93, 82), (88, 118), (80, 172)), (0, 2.6, (90, 64), (75, 96), (46, 152)),
              (3, 2, (82, 84), (69, 112), (44, 158)), (0, 2.2, (95, 94), (92, 130), (92, 172)), (2, 5, (112, 100), (114, 124), (114, 150)))
        line(p, [(133, 84), (136, 108), (136, 150)], cloth[3], m)
        line(p, [(134, 84), (137, 108), (137, 150)], cloth[0], m)
        muddy(p, trimmed(p, m), (55, 142, 3), (62, 146, 2), (134, 151, 3.4), (128, 151, 2))

    def body(p):
        far_arm(p, blue)
        bracer(p, BRASS, True)
        chest = trunk(p, blue)
        band = fill([(120, 50, 1), (124, 50, 1), (122.6, 66), (121, 80, 1), (117.6, 80, 1), (118.6, 66)])
        if gown:
            chest |= cel(p, fill([(101, 80), (98, 98), (92, 122), (87, 147, 1), (99, 151), (112, 149), (127, 152), (140, 148, 1), (136, 124), (131, 98), (126, 80)]), blue, (1, -.6), 5)
            folds(p, {q for q in chest if q[1] > 84}, blue, (2, 5, (104, 86), (99, 118), (94, 148)), (3, 2.2, (108, 88), (103, 124), (98, 176)), (3, 2.2, (114, 90), (112, 126), (110, 176)), (3, 2.2, (124, 88), (130, 122), (134, 176)), (0, 2.2, (128, 88), (134, 118), (138, 147)))
            band |= fill([(118, 84, 1), (121.6, 84, 1), (124, 118), (126, 154, 1), (118.6, 154, 1), (118.6, 118)])
        hem = trimmed(p, chest, 5 if gown else 3)
        p.put(near(band) & chest - hem, blue[3])
        p.put(band & chest, BRASS[1])
        p.put({q for q in band & chest if (q[0] + 1, q[1]) not in band}, BRASS[0])
        p.put({q for q in band & chest if (q[0] - 1, q[1]) not in band}, BRASS[2])
        if gown:
            muddy(p, hem, (94, 149, 3), (101, 150, 2))
        belt(p, BRASS, False)
        p.put(oval(119, 81.6, 1.8, 1.8), RED[1], cel(p, oval(118.6, 82, 4, 4), BRASS, turn=1))
        ermine(p, [(102, 46), (101, 55), (106, 63), (115, 67), (124, 67), (132, 65), (138, 62), (135, 54), (129, 48), (124, 46.4), (114, 51)], [(107, 64), (114, 68), (121, 69), (128, 67), (134, 64)])

    def arm(p):
        near_arm(p, blue)
        bracer(p, BRASS)
        m = cel(p, fill(OVER_ARM), cloth, (1, -.6), 5)
        line(p, [(94, 74), (84, 96), (78, 120), (75, 150)], cloth[3], m)
        folds(p, m, cloth, (2, 4, (95, 58), (84, 80), (74, 112), (68, 144)), (0, 2.2, (103, 60), (92, 78), (84, 100), (81, 128)), (3, 2, (88, 68), (76, 98), (56, 160)))
        muddy(p, trimmed(p, m), (62, 146, 2.4))
        ermine(p, [(111, 50), (103, 46.4), (95, 49), (88, 55), (83, 64), (81, 70), (89, 73), (98, 72), (106, 67), (110, 60)], [(85, 71), (91, 74), (98, 72), (104, 68)])
        clasp(p, 111, 57, r=3.2)
    return four(lambda p: legs(p, EARTH), body, arm, wind)


def ruff(p, spots):
    """Fur, in tufts."""
    white = ramp("ffffff e6ecf2 b8c8d8 8296b0")
    m = set().union(*(oval(x, y, 5, 4.4) for x, y in spots))
    m |= set().union(*(poly((x - 2, y + 2), (x + 2, y + 2), (x - 1.4, y + 7)) for x, y in spots))
    cel(p, m, white, turn=2)
    for x, y in spots:
        line(p, [(x - 2, y), (x - 1, y + 2)], white[2], m)
        line(p, [(x + 2, y - 1), (x + 2, y + 1)], white[2], m)


def touch_stars(p):
    for x, y in ((101, 116), (109, 132), (133, 128), (128, 104), (99, 138), (114, 112), (139, 86), (131, 70)):
        star(p, x, y, BRASS[0])
    p.put(oval(126.6, 66, 3, 3) - oval(128, 65, 2.8, 2.8), BRASS[0])


def touch_night(p):
    """Paler towards the foot, as the sky is, and more in it than one first counts."""
    for x, y in ((102, 112), (133, 130), (113, 96), (139, 84)):
        star(p, x, y, BRASS[0], 2)
    for x, y in ((98, 136), (110, 128), (129, 106), (104, 143), (136, 142), (131, 68)):
        star(p, x, y, BRASS[1])
    p.put({(106, 104), (114, 118), (96, 122), (127, 118), (132, 94), (115, 140), (142, 92), (128, 140)}, BRASS[0])
    clasp(p, 126, 57)


def touch_frost(p):
    for x, y in ((102, 114), (110, 134), (133, 132), (128, 106), (98, 136), (127, 68)):
        flake(p, x, y, ICE[1])


def touch_silk(p):
    for x, y in ((103, 112), (109, 128), (133, 124), (128, 104), (99, 134), (126, 68)):
        p.put({(x, y), (x + 1, y - 1), (x + 2, y), (x + 1, y + 1)}, "fffdff")


def touch_nobody(p):
    """There's a spoon in the pocket."""
    clasp(p, 127, 57, IRON)
    cel(p, brush([(124, 85), (124.6, 92)], 1.8, 1.8, 1.8), IRON, turn=1)
    cel(p, oval(123.6, 82, 2.6, 3.4), IRON, turn=1)
    k = cel(p, poly((117, 89.6), (128, 88), (129, 97), (118.6, 99)), ramp("6cbcac 2f7a70 20544f 173a3e"), turn=1)
    p.put({q for q in stroke([(118, 91.4), (128, 90)]) if q[0] % 3}, BRASS[1], k)


def mail(m, step=4):
    """Its rings, told by a few."""
    return {(x, y) for x, y in m if y % 2 == 0 and (x + y) % step == 0}


def hauberk(cloth, badge, over=None):
    """Mail to the thighs, a surcoat over it."""
    def body(p):
        s = far_arm(p, IRON)
        p.put(mail(s), IRON[3])
        bracer(p, IRON, True)
        chest = trunk(p, IRON)
        p.put(mail(chest), IRON[3])
        coat = cel(p, fill([(106, 50, 1), (125, 50, 1), (126.6, 62), (124, 78), (127, 96), (129, 112, 1), (120, 108), (112, 113, 1), (102, 109, 1), (105, 94), (107, 78), (104, 62)]), cloth, (1, -.6), 4)
        folds(p, coat, cloth, (3, 1.7, (112, 86), (110, 98), (109, 111)), (3, 1.5, (121, 87), (122, 97), (124, 108)), (2, 3, (107, 54), (108, 68), (110, 78)), (0, 1.7, (124, 56), (123, 66), (121, 76)), (0, 1.6, (117, 88), (117, 98), (117, 108)))
        badge(p)
        belt(p)
        if over:
            cape(p, over)
            clasp(p, 127, 57)
        else:
            pauldron(p, IRON, IRON, far=True)
        scarf(p)

    def arm(p):
        s = near_arm(p, IRON)
        p.put(mail(s), IRON[3])
        bracer(p, IRON)
        cape(p, over, False) if over else pauldron(p, IRON, IRON, 2)
    return four(lambda p: legs(p, ramp("8d8890 5f5a66 454150 2e2a3a")), body, arm, (lambda p: cloak(p, over)) if over else tail)


def badge_tower(p):
    p.put(box(119, 66, 5, 8) | box(118, 64, 2, 3) | box(121, 64, 1, 3) | box(123, 64, 2, 3), PAGE[1])
    p.put(box(121, 71, 1, 3), SLATE[3])


def badge_resigned(p):
    """The letter that ended a career, pinned to the chest."""
    e = p.part(poly((107, 61), (122, 59.6), (123, 71), (108, 73)), PAGE[1], INK)
    p.put(edge(e, 0, 1) | edge(e, 1, 0), PAGE[2])
    line(p, [(108, 62), (115.6, 67.6), (122, 60.6)], PAGE[3], e)
    p.put(oval(115.6, 68, 2, 2), RED[1])
    p.put(box(115, 66, 1, 1), RED[0])


def plate(tones, rim, over, touch, scaled=False, torn=False):
    """A breastplate over its skirt, and a cloak behind."""
    def body(p):
        s = far_arm(p, tones, (11.6, 11, 8))
        bracer(p, tones, True)
        skirt = cel(p, fill([(101, 78), (99, 90), (96, 104, 1), (106, 107), (118, 106), (133, 102, 1), (129, 89), (126, 78)]), tones, (1, -.6), 4)
        if scaled:
            p.put(scales(skirt | s), tones[3])
        else:
            for c in ([(98, 92), (112, 95), (129, 91)], [(97, 99), (112, 102), (131, 97)]):  # tassets
                line(p, c, tones[3], skirt)
                line(p, moved(c, 0, 1), tones[0], skirt)
            line(p, [(114, 86), (114, 106)], tones[3], skirt)
        chest = cel(p, fill([(102, 50), (97.6, 57), (98, 67), (102, 79, 1), (113, 82), (126, 79, 1), (131.6, 67), (130.6, 57), (124, 50), (113, 48)]), tones, (1, -.7), 5)
        folds(p, chest, tones, (2, 5, (101, 56), (103, 67), (107, 77)), (0, 3.4, (126, 58), (127, 66), (123, 73)))
        if scaled:
            p.put(scales(chest), tones[3])
            p.put(shift(scales(chest), 0, -1) & {q for q in chest if q[0] > 114}, tones[0])
        else:
            line(p, [(118, 52), (120, 66), (117, 80)], tones[3], chest)
            line(p, [(119, 52), (121, 66), (118, 80)], tones[0], chest)
            line(p, [(100, 72), (109, 76), (116, 76), (127, 72)], tones[3], chest)
        belt(p)
        pauldron(p, tones, rim, far=True)
        touch(p)
        scarf(p)

    def arm(p):
        s = near_arm(p, tones, (12.8, 11.8, 8.4))
        if scaled:
            p.put(scales(s), tones[3])
        bracer(p, tones)
        pauldron(p, tones, rim, 2)
        if touch is touch_ember:
            line(p, [(96, 60), (99, 57), (98, 54), (102, 52)], "f09040")
    return four(lambda p: legs(p, tones) if scaled else greaves(p, tones, rim), body, arm, lambda p: cloak(p, over, torn))


def touch_none(p):
    pass


def touch_gilded(p):
    """The city's shield, on the breast."""
    m = p.part(fill([(119, 62, 1), (127, 61, 1), (127, 67), (123, 73.6, 1), (119, 68)]), "4a62a4", INK)
    p.put({q for q in m if q[0] > 122}, "6f8cd0")
    star(p, 123, 66, BRASS[0])


def touch_crown(p):
    """The crown's own, small and plain on the breast."""
    m = p.part(poly((117, 60), (120, 65), (122.6, 58.6), (125.6, 64.6), (128, 59.4), (127.6, 71), (118, 71.6)), BRASS[1], INK)
    p.put({q for q in m if (q[0] - 1, q[1]) not in m or (q[0], q[1] - 1) not in m}, BRASS[0])
    p.put(box(118, 69, 10, 2), BRASS[2], m)


def touch_dawn(p):
    """Half a sun, coming up over the breast."""
    m = p.part({q for q in oval(122.6, 70, 6.4, 7.4) if q[1] < 70}, BRASS[1], INK)
    p.put({q for q in oval(121, 69, 4, 5) if q[1] < 70}, BRASS[0], m)
    line(p, [(115, 71), (130, 70)], BRASS[2])


def touch_ember(p):
    for c in ([(103, 58), (107, 62), (106, 67), (110, 72)], [(107, 62), (111, 60)], [(124, 74), (127, 68), (125, 62), (128, 58)], [(104, 92), (108, 97), (107, 103)]):
        line(p, c, "e07030")
    p.put([(107, 62), (106, 67), (127, 68), (108, 97)], "ffd98c")


def guard(tones, over, badge, rim=BRASS):
    """Everything twice as thick: three lames a shoulder, a tabard, a gorget."""
    def body(p):
        far_arm(p, tones, (12.6, 12, 9))
        bracer(p, tones, True)
        for y, w in ((97, 21), (90, 19)):
            cel(p, fill([(115 - w, y - 8, 1), (114 + w * .8, y - 9, 1), (115 + w * .9, y + 6, 1), (115, y + 10), (115 - w, y + 8, 1)]), tones, (1, -.6), 3)
        chest = cel(p, fill([(101, 50), (95.6, 57), (96, 68), (100, 80, 1), (113, 84), (128, 80, 1), (133, 67), (132, 56), (124, 49), (113, 47)]), tones, (1, -.7), 5)
        folds(p, chest, tones, (2, 5, (100, 56), (102, 67), (106, 78)), (0, 3.4, (128, 58), (129, 66), (126, 74)))
        t = cel(p, fill([(108, 52, 1), (124, 52, 1), (124.6, 66), (123, 82), (125, 100), (127, 122, 1), (117, 127, 1), (107, 123, 1), (109, 100), (110, 82), (107, 66)]), over, (1, -.6), 4)
        folds(p, t, over, (3, 1.7, (114, 88), (112, 104), (111, 122)), (0, 1.7, (121, 88), (122, 104), (123, 118)), (2, 2.6, (109, 56), (110, 68), (112, 80)))
        inner = {q for q in t if all((q[0] + a, q[1] + b) in t for a, b in ((2, 0), (-2, 0), (0, 2)))}
        p.put({q for q in near(inner) & t if q[1] > 84}, rim[1])
        badge(p)
        belt(p)
        pauldron(p, tones, rim, 2, True)
        g = cel(p, fill([(101, 47), (103, 55), (113, 60), (124, 57), (129, 49), (124, 45), (112, 43)]), tones, turn=2)
        p.put({q for q in g if (q[0], q[1] + 2) not in g}, rim[1])
        scarf(p)

    def arm(p):
        near_arm(p, tones, (13.4, 12.4, 9))
        bracer(p, tones)
        pauldron(p, tones, rim, 3)
    return four(lambda p: greaves(p, tones, rim), body, arm, lambda p: cloak(p, over))


def badge_rune(p):
    for x, y, marks in ((116, 68, (((-2, -4), (-2, 5)), ((2, -4), (2, 5)), ((-2, -1), (2, 2)))), (117, 107, (((-1, -7), (-1, 8)), ((-1, -2), (4, -7)), ((-1, 3), (4, -2))))):
        rune = set().union(*(stroke([(x + a, y + b), (x + c, y + d)]) for (a, b), (c, d) in marks))
        p.put(near(rune), VIOLET[0])
        p.put(rune, "f6efff")


def badge_lantern(p):
    """Greyhold's lamp."""
    m = p.part(poly((113, 100), (121, 100), (122, 112), (112, 112)), "ffd878", INK)
    p.put(oval(117, 107, 2.4, 3.6), "fff6cc", m)
    p.part(box(112, 97, 10, 2), BRASS[1], INK)
    p.put(stroke([(114, 96), (117, 93), (120, 96)]), INK)


def badge_crown(p):
    """The crown's own."""
    m = p.part(poly((110, 97), (113.6, 103), (117, 95), (120.6, 103), (124, 97), (123, 111), (111, 111)), BRASS[1], INK)
    p.put(box(111, 108, 13, 1), BRASS[3], m)
    p.put(edge(m, 1, -1), BRASS[0])
    p.put(box(117, 104, 1, 2), RED[0])


# Weapons: at rest under the near hand, which is closed round them at (87, 93).
def rod(p, pts, w, tones=WOOD):
    m = cel(p, brush(pts, *w), tones, turn=1)
    return m


def sword(p):
    m = p.part(poly((82.6, 102), (90, 102), (88, 146), (85.4, 156.6), (82.8, 146)), METAL[1], INK)
    p.put({q for q in m if q[0] < 85}, METAL[2])
    line(p, [(86, 103), (85.6, 144)], METAL[3], m)
    p.put(edge(m, 1, 0), METAL[0])
    line(p, [(87.6, 108), (87.4, 122)], METAL[0], m)
    cel(p, brush([(77, 100), (86, 101.6), (96, 99)], 3, 4, 3), BRASS, turn=1)
    p.put(oval(86.4, 101.4, 1.6, 1.4), BRASS[0])
    rod(p, [(87.6, 82), (87, 99)], (3, 3, 3), LEATHER)
    cel(p, oval(88, 80.4, 3.2, 3.2), BRASS, turn=1)


def dagger(p):
    m = p.part(fill([(83, 102, 1), (90, 102, 1), (90.6, 112), (88, 122), (83.6, 131, 1), (83, 118)]), METAL[1], INK)
    p.put({q for q in m if (q[0] - 3, q[1]) not in m}, METAL[2])
    p.put(edge(m, 1, 0), METAL[0])
    line(p, [(86.6, 103), (86.6, 116)], METAL[3], m)
    cel(p, brush([(80, 100.6), (87, 101.4), (94, 100)], 2.6, 3.4, 2.6), BRASS, turn=1)
    rod(p, [(87.6, 85), (87, 99)], (3, 3, 3), LEATHER)
    cel(p, oval(88, 84, 2.6, 2.6), BRASS, turn=1)


def axe(p):
    """Its head on the ground, both their weights on the haft."""
    rod(p, [(88.6, 80), (86, 112), (83, 154)], (3.4, 3.4, 3.6))
    cel(p, oval(88.8, 79.6, 2.6, 2.6), BRASS, turn=1)
    b = cel(p, fill([(84, 135, 1), (76, 134), (67, 126, 1), (61.6, 134), (60, 143), (62, 151), (67, 157, 1), (75, 149), (83, 147, 1)]), METAL, turn=3)
    p.put({q for q in b if (q[0] - 3, q[1]) not in b}, METAL[0])
    p.put({q for q in b if (q[0] - 3, q[1]) in b and (q[0] - 4, q[1]) not in b}, METAL[3])
    cel(p, poly((86, 136), (93, 139), (86, 146)), METAL, turn=1)
    c = cel(p, poly((81, 133), (87, 133), (86, 149), (80, 149)), BRASS, turn=1)
    line(p, [(81, 141), (87, 141)], BRASS[3], c)


def hammer(p):
    rod(p, [(88.6, 80), (86, 112), (83, 150)], (3.4, 3.4, 3.6))
    cel(p, oval(88.8, 79.6, 2.6, 2.6), BRASS, turn=1)
    b = cel(p, fill([(66, 137, 1), (97, 135, 1), (98, 154, 1), (67, 157, 1)]), METAL, turn=4)
    for x in (72, 91):
        line(p, [(x, 136), (x + .6, 157)], METAL[3], b)
        line(p, [(x + 1, 136), (x + 1.6, 157)], METAL[0], b)
    c = cel(p, poly((78, 134), (87, 133.4), (87.6, 157), (78.6, 157.6)), BRASS, turn=1)
    p.put(box(81, 144, 4, 4), BRASS[3], c)


def bow(p):
    line(p, [(77, 43), (75, 92), (75, 143)], PAGE[2])
    m = cel(p, brush([(77, 41), (86, 58), (89.4, 78), (88, 93)], 2.4, 4.4, 4.6) | brush([(88, 93), (88.6, 110), (84, 128), (74, 145)], 4.6, 4.4, 2.4), METAL, turn=1)
    p.put({q for q in m if (q[0] - 1, q[1]) not in m}, WOOD[2])
    for c in ([(77, 42), (73, 39)], [(74, 144), (70, 147)]):
        cel(p, brush(c, 2.6, 2.6, 1.6), METAL, turn=1)
    for y in (83, 102):
        p.put({q for q in m if y <= q[1] < y + 2}, BRASS[1])
    p.part(brush([(88, 86), (88, 100)], 5, 5, 5), LEATHER[1], INK)


def staff(p):
    m = rod(p, [(93, 157), (88, 100), (84.6, 60), (82, 34)], (3.4, 3.4, 4))
    line(p, [(90, 128), (88.6, 112)], WOOD[3], m)
    cel(p, brush([(93, 152), (93.4, 157)], 4, 4, 4), METAL, turn=1)
    c = p.part(poly((81, 32), (76.6, 24), (78, 16), (81.6, 8), (85.6, 16), (86, 24)), METAL[1], INK)
    p.put(poly((81, 32), (76.6, 24), (78, 16), (81.6, 8), (81, 20)) & c, METAL[2])
    p.put(poly((81.6, 8), (85.6, 16), (82, 20)) & c, METAL[0])
    line(p, [(81.6, 9), (81, 20), (81, 31)], METAL[3], c)
    for q in ([(82, 36), (76, 33), (72.6, 26), (74.6, 19)], [(82.6, 36), (88, 31), (90, 24), (88, 18)]):  # a root holds it
        rod(p, q, (3.6, 3, 1.4))
    rod(p, [(84, 54), (89, 50), (92, 45)], (2.6, 2, 1.2))
    cel(p, brush([(80, 38), (85.6, 37)], 3, 3, 3), METAL, turn=1)


def wand(p):
    rod(p, [(91.6, 104), (86, 90), (73, 65)], (4, 3.2, 2.4))
    cel(p, oval(91.8, 105, 2.6, 2.6), BRASS, turn=1)
    x, y = 69, 56
    tips = [(x + math.sin(math.radians(i * 36 - 14)) * (9.6 if i % 2 == 0 else 4), y - math.cos(math.radians(i * 36 - 14)) * (9.6 if i % 2 == 0 else 4)) for i in range(10)]
    s = p.part(poly(*tips), METAL[1], INK)
    for i in range(10):  # five points, a lit side and a dark one each
        p.put(poly((x, y), tips[i], tips[(i + 1) % 10]) & s, METAL[(0, 1, 1, 2, 2, 3, 2, 2, 1, 1)[i]])
    p.put(oval(x + .4, y + .4, 1.6, 1.6), METAL[0])
    cel(p, brush([(74, 67), (72.4, 64)], 3.4, 3.4, 3.4), BRASS, turn=1)


def greatsword(p):
    """Up on the shoulder: on the ground it would come to their chin."""
    rod(p, [(93.6, 113), (87, 93), (84, 84)], (3.4, 3.4, 3.4), LEATHER)
    for y in (99, 104, 109):
        line(p, [(86, y), (94, y - 2)], LEATHER[3], brush([(93.6, 113), (87, 93)], 3.4, 3.4, 3.4))
    cel(p, oval(94.4, 115.4, 3.6, 3.6), BRASS, turn=1)
    m = p.part(poly((80, 84), (88.6, 81), (68, 14), (59.6, 3), (59.4, 17)), METAL[1], INK)
    p.put(poly((80, 84), (84.4, 82.6), (63.6, 15.6), (59.6, 3), (59.4, 17)) & m, METAL[2])
    p.put(edge(m, 1, 0), METAL[0])
    line(p, [(83.6, 79), (67.6, 28)], METAL[3], m)
    line(p, [(84.6, 79), (68.6, 28)], METAL[0], m)
    cel(p, brush([(71, 88.6), (84, 84), (97, 79.6)], 3, 4.4, 3), BRASS, turn=1)
    for q in ((71, 88.6), (97, 79.6)):
        cel(p, oval(*q, 2.2, 2.2), BRASS, turn=1)
    p.put(oval(84.4, 83.6, 1.6, 1.4), BRASS[0])


def spear(p):
    m = rod(p, [(93, 157), (88, 100), (81, 30)], (3.4, 3.4, 3.2))
    line(p, [(90, 128), (88.6, 112)], WOOD[3], m)
    cel(p, brush([(93, 151), (93.4, 157)], 3.6, 3.8, 3), METAL, turn=1)
    for x, y in ((77, 47), (81, 50), (85, 48)):  # its tassel
        p.part(brush([(82.4, 38), (x + 1, 42), (x, y)], 2.4, 3.4, 1), RED[1], INK)
        line(p, [(82.4, 39), (x + 1, 45)], RED[0])
    cel(p, brush([(79.6, 37.4), (85.4, 36.4)], 3.4, 3.4, 3.4), BRASS, turn=1)
    c = p.part(fill([(81, 34, 1), (75.4, 23), (76, 17), (78.4, 3, 1), (84.6, 16), (85.4, 22), (84, 33.6, 1)]), METAL[1], INK)
    p.put(poly((82, 35), (74, 23), (75, 16), (78.4, 3)) & c, METAL[2])
    p.put(edge(c, 1, 0), METAL[0])
    line(p, [(78.8, 7), (82, 33)], METAL[3], c)


def mace(p):
    """Its head on the ground: a plate to each side, two seen aslant, and the front one by its edge."""
    rod(p, [(88.6, 80), (86, 112), (84.4, 127)], (3.4, 3.4, 3.6))
    cel(p, oval(88.8, 79.6, 2.6, 2.6), BRASS, turn=1)
    for y in (102, 107, 112):
        line(p, [(84, y), (90, y - 1.4)], WOOD[3])
    for tone, *pts in ((2, (81, 128), (75, 131), (67.4, 140), (69, 145.6), (75.6, 147.6), (78, 153), (82, 155)), (1, (86, 128), (92.4, 130), (100, 139), (98.8, 144), (92, 146.4), (90, 152), (86, 155)),
                       (3, (82, 129), (78, 132), (73.4, 140), (74.4, 144), (79, 147), (80, 153), (83, 155)), (2, (86, 129), (90, 131), (94.6, 139), (93.6, 143), (89.4, 146), (88, 152), (85, 155))):
        m = p.part(poly(*pts), METAL[tone], INK)
        p.put(edge(m, 0, -1), METAL[tone - 1])
    m = p.part(poly((81.4, 128), (86.4, 127.6), (87, 147), (84.4, 158), (82, 147)), METAL[1], INK)
    p.put(edge(m, 1, 0), METAL[0])
    p.put(edge(m, -1, 0), METAL[2])
    cel(p, brush([(79.4, 127), (90, 126)], 3.6, 4, 3.6), BRASS, turn=1)


def rapier(p):
    m = p.part(poly((85, 103), (88.6, 103), (82.6, 157), (81.4, 157)), METAL[1], INK)
    p.put(edge(m, 1, 0), METAL[0])
    p.put(edge(m, -1, 0), METAL[2])
    cel(p, brush([(76, 97.6), (86, 101), (97, 99.6)], 2, 2.8, 2), BRASS, turn=1)
    for pts in ([(97, 99.6), (99, 91), (95.6, 83), (89, 80)], [(94, 100), (94.6, 92), (90, 87)]):  # the basket round the knuckles
        cel(p, brush(pts, 1.8, 2, 1.8), BRASS, turn=1)
    cel(p, fill([(80, 101, 1), (86.6, 99.6), (93.6, 101, 1), (91, 105.6), (87, 107, 1), (82.6, 105.6)]), BRASS, turn=2)
    rod(p, [(88, 83), (87, 98)], (2.8, 3, 3), RED)
    cel(p, oval(88.4, 80.4, 2.8, 2.8), BRASS, turn=1)


def scythe(p):
    m = rod(p, [(94, 157), (88, 100), (84, 58), (84, 17)], (3.4, 3.6, 3.4))
    line(p, [(90.4, 128), (88.6, 112)], WOOD[3], m)
    cel(p, brush([(93.4, 152), (94, 157)], 3.8, 3.8, 3.4), METAL, turn=1)
    rod(p, [(86, 76), (79, 74.6)], (3, 3, 3))
    c = p.part(fill([(86, 14, 1), (75, 8), (61, 8.4), (50, 16), (43, 30, 1), (53, 22.6), (63, 18.6), (74, 18.4), (86, 23, 1)]), METAL[1], INK)
    p.put({q for q in c if (q[0], q[1] - 4) not in c}, METAL[2])
    p.put({q for q in c if (q[0], q[1] + 2) not in c}, METAL[0])
    line(p, [(84, 17), (74, 13), (62, 13), (53, 18.6)], METAL[3], c)
    cel(p, brush([(83.6, 11), (84, 25)], 4.6, 4.6, 4.6), BRASS, turn=1)


def crossbow(p):
    """Its nose to the ground, unspanned: the string lies home."""
    line(p, [(65, 122), (84.6, 124), (103, 119)], PAGE[2])
    rod(p, [(89.6, 78), (87.4, 92), (86, 112), (84.4, 142)], (5.4, 4, 4.4))
    line(p, [(86.8, 104), (85.4, 134)], WOOD[3])
    c = p.part(brush([(84.4, 142), (84, 149)], 7, 7, 7) - brush([(84.4, 143), (84.2, 148)], 3.4, 3.4, 3.4), IRON[2], INK)  # the stirrup, for a foot
    p.put(edge(c, 1, 0), IRON[1])
    m = cel(p, brush([(64, 121), (71, 131), (84.8, 137)], 2.6, 4.4, 5.4) | brush([(84.8, 137), (98, 128), (104, 118)], 5.4, 4.4, 2.6), METAL, turn=2)
    p.put({q for q in m if (q[0], q[1] + 1) not in m}, METAL[0])
    cel(p, box(82, 132, 6, 8), BRASS, turn=1)
    cel(p, box(84, 114, 4, 5), IRON, turn=1)
    p.part(brush([(88, 86), (87, 99)], 5, 5, 5), LEATHER[1], INK)
    p.part(brush([(91, 107), (89.4, 114)], 1.8, 1.8, 1.6), IRON[2], INK)


def sparks(p):
    for a, b, r in ((57, 45, 2), (81, 48, 1), (56, 63, 1), (75, 42, 1)):
        star(p, a, b, METAL[0], r)


# Shields, on the far arm; what isn't METAL keeps its own colour.
def crest_letter(p, x, y, on):
    """The courier's own sign, a sealed letter, worn by the road."""
    m = p.part(poly((x - 7, y - 4.6), (x + 7, y - 5.6), (x + 7, y + 4.4), (x - 7, y + 5.4)) & on, PAGE[1], INK)
    line(p, [(x - 7, y - 4), (x, y + 1), (x + 7, y - 5)], PAGE[3], m)
    p.put(box(x - 1, y, 3, 2), RED[1], m)
    p.put(edge(m, 0, 1), PAGE[2])
    p.put([(x - 5, y + 2), (x + 4, y - 3), (x + 5, y + 2)], PAGE[2], m)


def faced(p, outer, rim=3):
    """A rim, and the face in it."""
    cel(p, outer, METAL, turn=2)
    inner = {q for q in outer if all((q[0] + a, q[1] + b) in outer for a, b in ((rim, 0), (-rim, 0), (0, rim), (0, -rim)))}
    p.put(near(inner), INK, outer)
    p.put(inner, METAL[1])
    return inner


def rivets(p, spots):
    for x, y in spots:
        p.put([(x, y)], METAL[0])
        p.put([(x, y + 1), (x - 1, y + 1)], METAL[3])


def kite(p):
    m = faced(p, fill([(133, 69, 1), (142, 67), (150, 63.6), (158, 66), (167, 67, 1), (168, 84), (163, 104), (152, 124, 1), (139, 106), (133, 86)]))
    p.put({q for q in m if q[0] < 150}, METAL[2])
    p.put({q for q in m if (q[0] - 3, q[1]) not in m}, METAL[3])
    line(p, [(150, 66), (151, 96), (152, 122)], INK, m)
    line(p, [(151, 66), (152, 96), (153, 118)], METAL[0], m)
    for c in ([(156, 100), (160, 95)], [(158, 104), (161, 100)], [(140, 98), (144, 102)]):
        line(p, c, METAL[3], m)
    rivets(p, ((135, 72), (150, 66), (165, 70), (134, 86), (166, 86), (141, 107), (161, 105), (152, 121)))
    crest_letter(p, 151, 84, m)


def tower(p):
    m = faced(p, fill([(132, 66, 1), (141, 62), (150, 60.6), (160, 61.4), (168, 65, 1), (169, 96), (167, 128, 1), (158, 131), (149, 132), (140, 131), (133, 128, 1), (131, 96)]))
    p.put({q for q in m if (q[0] - 5, q[1]) not in m}, METAL[2])
    for x in (142, 151, 160):
        line(p, [(x, 60), (x, 132)], METAL[3], m)
        line(p, [(x + 1, 60), (x + 1, 132)], METAL[0], m)
    for y in (74, 116):  # two bands of iron
        b = {q for q in m if y <= q[1] < y + 6}
        p.put(near(b) & m, INK)
        p.put(b, METAL[1])
        p.put({q for q in b if q[1] == y}, METAL[0])
        p.put({q for q in b if q[1] > y + 4}, METAL[3])
        rivets(p, ((139, y + 2), (150, y + 2), (162, y + 2)))
    for c in ([(146, 104), (149, 109)], [(154, 86), (158, 84)], [(137, 88), (139, 93)]):
        line(p, c, METAL[3], m)
    crest_letter(p, 151, 97, m)


def buckler(p):
    m = faced(p, oval(151, 85, 16, 18), 2)
    p.put({q for q in m if (q[0] - 5, q[1] + 3) not in m}, METAL[2])
    for x in (142, 148, 155, 161):  # planks
        line(p, [(x, 66), (x, 104)], METAL[3], m)
        line(p, [(x + 1, 66), (x + 1, 104)], METAL[0], m)
    rivets(p, [(round(151 + 14.4 * math.cos(math.radians(a))), round(85 + 16.4 * math.sin(math.radians(a)))) for a in range(22, 382, 45)])
    b = cel(p, oval(151.6, 85, 6.4, 7), RED, turn=2)
    p.put({q for q in stroke([(148, 83), (151.6, 87), (155.6, 82)])}, RED[3], b)


def reed(p):
    """Marsh reeds over and under on a hoop, lashed to it at four points: the hero's own, as
    tools/hand/icons_shields.py has it in the pack."""
    hoop, m = cel(p, oval(151, 85, 17, 19), BOUND, turn=2), oval(151, 85, 13.4, 15.4)
    p.put(near(m), INK, hoop)
    for x, y in m:
        across = ((x - 137) // 5 + (y - 69) // 5) % 2
        along, end = ((y - 69) % 5, (x - 137) % 5) if across else ((x - 137) % 5, (y - 69) % 5)
        p.put({(x, y)}, WOVEN[min((0, 1, 1, 2, 4)[along] + (end == 4) + ((x - 6, y + 4) not in m), 4)])
    for a in (45, 135, 225, 315):
        lash = oval(151 + 15.4 * math.cos(math.radians(a)), 85 + 17.2 * math.sin(math.radians(a)), 2.4, 2.4) & hoop
        p.put(near(lash) & hoop, INK)
        p.put(lash, WOVEN[0 if a > 180 else 1])


def round_shield(p):
    """Planks in an iron hoop, and a boss over the fist."""
    outer = oval(151, 86, 20, 21)
    m = faced(p, outer, 3)
    p.put(m, WOOD[1])
    p.put({q for q in m if (q[0] - 6, q[1] + 3) not in m}, WOOD[2])
    for x in (138, 145, 151, 158, 164):
        line(p, [(x, 62), (x, 110)], WOOD[3], m)
        line(p, [(x + 1, 62), (x + 1, 110)], WOOD[0], m)
    for c in ([(141, 78), (141, 84)], [(161, 92), (161, 99)], [(148, 101), (148, 104)], [(155, 68), (155, 72)]):
        line(p, c, WOOD[3], m)
    rivets(p, [(round(151 + 18.2 * math.cos(math.radians(a))), round(86 + 19.2 * math.sin(math.radians(a)))) for a in range(22, 382, 45)])
    cel(p, oval(151.6, 86, 8, 8.6), METAL, turn=3)
    cel(p, oval(152, 85.4, 4.6, 5), METAL, turn=2)


def heater(p):
    """A knight's, its chief painted in somebody's colours."""
    m = faced(p, fill([(133, 65, 1), (151, 63.6), (169, 65, 1), (169, 85), (164, 102), (151.4, 120, 1), (138, 102), (133, 85)]), 2)
    p.put({q for q in m if q[0] < 151}, METAL[2])
    p.put({q for q in m if (q[0] - 3, q[1]) not in m}, METAL[3])
    for c in ([(143, 96), (147, 102)], [(158, 92), (161, 87)]):
        line(p, c, METAL[3], m)
    chief = {q for q in m if q[1] < 81}
    p.put(chief, RED[1])
    p.put({q for q in chief if q[0] < 151}, RED[2])
    p.put({q for q in chief if q[1] < 68 and q[0] >= 151}, RED[0])
    bar = {q for q in m if 81 <= q[1] < 85}
    p.put(near(bar) & m, INK)
    p.put(bar, BRASS[1])
    p.put({q for q in bar if q[1] == 81}, BRASS[0])
    p.put({q for q in bar if q[0] < 151 and q[1] > 82}, BRASS[2])
    rivets(p, ((135, 67), (151, 65), (167, 67), (134, 84), (168, 84), (142, 107), (160, 107), (151, 118)))


def tome(p):
    """Open on their hand, its boards worn at the corners."""
    b = cel(p, fill([(127, 66, 1), (140, 64), (150, 68, 1), (161, 62), (175, 61, 1), (177, 88, 1), (164, 90), (152, 96, 1), (141, 92), (128, 93, 1)]), METAL, turn=2)
    for q in (((127, 66), (133, 65), (127.4, 72)), ((175, 61), (169, 61.4), (175.6, 67)), ((128, 93), (128, 87), (134, 92.4)), ((177, 88), (176.6, 82), (171, 88.6))):
        p.put(poly(*q) & b, BRASS[1])
    for pts, tone in (([(130, 62, 1), (141, 60.4), (150, 65, 1), (151, 91.6, 1), (142, 87.6), (131, 88.6, 1)], 2), ([(150, 65, 1), (160, 58.6), (172, 57.6, 1), (173.6, 84, 1), (162, 85.6), (151, 91.6, 1)], 1)):
        m = p.part(fill(pts), PAGE[tone - 1], INK)
        p.put({q for q in m if (q[0], q[1] + 2) not in m}, PAGE[2])
        p.put({q for q in m if abs(q[0] - 150.5) < 2}, PAGE[2])
    for y in range(4):  # what is written: lines, and a drawing nobody should try at home
        line(p, [(133, 67 + 5 * y), (141, 65.6 + 5 * y), (147, 68.4 + 5 * y)], PAGE[3])
    for y in (3, 4):
        line(p, [(154, 68.4 + 5 * y), (161, 64.4 + 5 * y), (170, 63.4 + 5 * y)], PAGE[3])
    p.put(oval(162.4, 70, 5, 5) - oval(162.4, 70, 3.8, 3.8), PAGE[3])
    p.put(oval(162.4, 70, 1.4, 1.4), PAGE[3])
    p.part(brush([(151, 90), (152.4, 97), (151, 104)], 2.4, 2.6, 2.2), RED[1], INK)


def mantle(p):
    """Moss and scale, thrown over the arm that turns the blow aside."""
    m = cel(p, fill([(131, 74, 1), (140, 70), (150, 69), (159, 74, 1), (162, 92), (166, 110), (171, 125, 1), (163, 121), (160, 131, 1), (153, 123), (147, 134, 1), (141, 123), (133, 129, 1), (132, 108), (129, 90)]), METAL, (1, -.5), 4)
    p.put(scales({q for q in m if q[1] > 82}), METAL[3])
    folds(p, m, METAL, (2, 3.6, (139, 78), (140, 100), (137, 122)), (3, 1.8, (148, 78), (151, 100), (150, 122)), (0, 2.2, (155, 80), (159, 102), (164, 118)), (0, 1.6, (143, 80), (145, 104), (145, 124)))
    moss = brush([(130, 77), (139, 71), (150, 70), (160, 76)], 6, 9, 6)
    for x, y, d in ((133, 78, 7), (138, 77, 10), (144, 76, 7), (149, 76, 11), (155, 77, 8), (159, 78, 9)):
        moss |= poly((x - 2, y), (x + 2, y), (x + .6, y + d))
    cel(p, moss, GREEN, turn=2)
    p.put({q for q in moss if (q[0] * 5 + q[1] * 3) % 11 == 0}, GREEN[2])


def orb(p):
    """A ball of cold light over the hand, a storm the size of a plum in it."""
    b = cel(p, oval(151, 60, 10, 10), METAL, turn=3)
    p.put(oval(153, 57, 6, 6), METAL[1], b)
    for c in ([(143, 62), (148, 66), (154, 65), (158, 60), (156, 55), (151, 54), (147, 58), (150, 61), (153, 60)],):
        line(p, moved(c, 0, 1), METAL[2], b)
        line(p, c, METAL[0], b)


def orb_mark(p):
    p.put(brush([(154, 53), (157, 55), (158, 58)], 1, 2, 1), "ffffff")
    for x, y, r in ((165, 49, 2), (138, 50, 1), (167, 65, 1), (136, 66, 1), (150, 44, 1)):
        star(p, x, y, "fffef8", r)


def lamp(p):
    """The lamp left on: black iron, hung by its ring from the fist."""
    cel(p, oval(150, 84, 5, 5) - oval(150, 84, 2.4, 2.4), METAL)
    cel(p, box(143, 95, 15, 17), METAL[2:] + METAL[3:] * 2)
    cel(p, poly((147, 88), (154, 88), (160, 95), (141, 95)), METAL)
    cel(p, poly((142, 111), (159, 111), (161, 116), (140, 116)), METAL)
    p.put(box(143, 96, 2, 15) | box(156, 96, 2, 15), METAL[1])


def jar(p):
    """A pickling jar by a loop of string, a cloth tied over its mouth."""
    cel(p, brush([(144, 92), (146, 82), (151, 79), (156, 82), (158, 92)], 1.8, 1.8, 1.8), METAL, turn=1)
    cel(p, fill([(141, 97), (138, 102), (138, 114), (142, 119), (160, 119), (164, 114), (164, 102), (161, 97)]), METAL[1:] + METAL[3:], turn=2)
    p.put(brush([(141, 102), (141, 113)], 1.6, 1.8, 1.4), METAL[0])
    cel(p, fill([(139, 99, 1), (141, 91), (151, 88.6), (161, 91), (163, 99, 1), (157, 97), (151, 99), (145, 97)]), METAL, turn=2)
    p.put(brush([(141, 93.6), (151, 95), (161, 93.6)], 1.4, 1.4, 1.4), METAL[3])


def jar_mark(p):
    """What moved into it."""
    p.put(fill([(144, 101), (141, 104), (141, 113), (144, 117), (158, 117), (161, 113), (161, 104), (158, 101)]), "16323a")
    for r, tone in ((7.4, "1f5049"), (5.4, "39785a"), (4, "a8ca74"), (2.4, "f4fad8")):
        p.put(oval(151, 109, r, r * .94), tone)
    for x, y in ((144.4, 104), (157.6, 113.6), (158, 104.6)):
        p.put(oval(x, y, .9, .9), "a8ca74")


def lamp_mark(p):
    """Its flame, which nobody lit, blue behind the glass."""
    glass = box(145, 96, 11, 15)
    p.put(glass, "22405e")
    p.put(oval(150, 104, 5, 7) & glass, "3d7fa6")
    p.put(poly((150.4, 97), (154, 104), (153, 109), (147.6, 109), (146.6, 104)), "7fd0e4")
    p.put(poly((150.4, 101), (152.4, 105.4), (151.6, 109), (149, 109), (148.6, 105)), "f0ffff")
    p.put({(146, y) for y in range(98, 103)}, "b9e9f4")


def letter(p):
    m = p.part(poly((147, 64), (166, 60), (169, 71.6), (150, 75.6)), PAGE[1], INK)
    line(p, [(147, 64), (158.6, 69.4), (166, 60)], PAGE[3], m)
    p.put(box(158, 69, 2, 2), RED[1])
    p.put(edge(m, 0, 1) | edge(m, -1, 0), PAGE[2])


def door(p):
    """The door of a furnace, with the fire still behind its two slits."""
    m = faced(p, fill([(131.6, 65, 1), (141, 63), (150, 62.4), (160, 63), (168.4, 65, 1), (169, 96), (168.4, 128, 1), (150, 130), (131.6, 128, 1), (131, 96)]))
    p.put({q for q in m if (q[0] - 6, q[1]) not in m}, METAL[2])
    p.put({q for q in m if (q[0] + 4, q[1]) not in m}, METAL[3])
    for y in (75, 91):
        p.put(box(137, y - 1, 26, 1) | box(137, y - 1, 1, 11), METAL[3], m)
        p.put(box(137, y + 10, 27, 1) | box(163, y, 1, 11), METAL[0], m)
        p.put(box(138, y, 25, 10), INK)
        p.put(box(140, y + 2, 21, 6), HOT[3])
        p.put(box(140, y + 3, 20, 4), HOT[2])
        p.put(box(141, y + 4, 15, 2), HOT[1])
        p.put(box(142 + y // 20, y + 4, 6, 1), HOT[0])
    p.part(box(143, 111, 17, 5), METAL[1], INK)  # the latch
    p.put(box(143, 115, 17, 1), METAL[3])
    p.part(oval(146, 113, 3.4, 4), METAL[0], INK)
    rivets(p, ((135, 69), (150, 67), (165, 69), (135, 122), (150, 125), (165, 122)))


WEAPONS = {"sword": sword, "axe": axe, "hammer": hammer, "dagger": dagger, "bow": bow, "staff": staff, "wand": wand,
           "greatsword": greatsword, "spear": spear, "mace": mace, "rapier": rapier, "scythe": scythe, "crossbow": crossbow}
SHIELDS = {"buckler": buckler, "reed": reed, "kite": kite, "tower": tower, "round": round_shield, "heater": heater, "tome": tome, "door": door, "mantle": mantle}
JADE, BLACK = ramp("b4dcb4 639c78 3f6c5e 284450"), ramp("9096aa 575c6e 3c3e50 272638")
STEEL, NIGHT = ramp("dfe8f2 9db0c8 6c7f9c 455270"), ramp("8f9fd0 4a5d98 344070 22294e")
FROST, SILK = ramp("fbfdff d6e3ee a8bdd4 7a90b0"), ramp("f0ecf8 c2b8de 958abc 645a8c")
ENAMEL = ramp("fffcf2 f0e2cc c2ac9e 84707a")
BRIGHT = ramp("fefcfa dcdce8 a6a8bc 6a6c86")
STARRY = ramp("7d8fd6 39488f 272f68 191b46")
SAIL, DEER = ramp("98bcd8 5482aa 3a5c82 283c5c"), ramp("cf9a5c 96653e 694434 42292c")
HEADS = {
    "Human-Worker-Red": (head_bare,),
    "Archer-Leather": (head_cap, DEER),
    "Guard-Iron": (head_guard, IRON, ramp("d8a468 a06c40 704634 482c2e")),
    "Warrior-Wyrm": (head_horned, JADE, ramp("d8f0c8 8cc49a 578a74 335a58"), ramp("fff0c4 dcb878 a47c58 684a48"), True),
    "Archer-Greymaw": (head_wolf, ramp("dcdce2 9c9ca8 6e6c7e 464358")),
    "Archer-Oilskin": (head_oilskin, SAIL),
    "Warrior-Blackiron": (head_horned, BLACK, ramp("b2b6c4 7a7e92 545668 383a4c"), ramp("d08a5c 8a4e38 5c3230 3a2028"), False, ("ffe08a", "f09040")),
    "Guard-Warden": (head_guard, STEEL, TEAL, ramp("d8fff6 62c8c4 34888e 1f5a66")),
    "Mage-Frost": (head_fur, FROST, ICE),
    "Mage-Star": (head_star, STARRY),
    "Guard-Dawn": (head_circlet, ENAMEL),
    "Warrior-Dragon": (head_swept, JADE, COPPER, ramp("fff0c4 dcb878 a47c58 684a48")),
    "Guard-Crown": (head_plumed, BRIGHT, ramp("f8906a cc3c3c 922a3a 561b32")),
    "Archer-Brakeman": (head_brakeman, ramp("e87a64 b83c34 822838 501c30")),
    "Archer-Purple": (head_nightcap, ramp("ac8abc 785490 533a68 362646")),
    "Archer-Airy": (head_airy, ramp("a8b468 6f8048 4c5e3c 2e3c34")),
    "Wild-Stag": (head_stag, FERN, ramp("fff4d8 dcc7a0 a58c78 685260")),
    "Wild-Ember": (head_forged, FORGED),
    "Wild-Bird": (head_nightjar, ramp("6c82ac 3c4c7c 283158 1a1d3c")),
    "Wild-Fen": (head_fen, ramp("b9b07c 8a8458 5d5d48 383c3c")),
    "Own-Crown": (head_crown,),
}
BODIES = {
    "Human-Worker-Red": (plain,),
    "Own-Warrior": (quilted,),
    "Own-Mage": (student,),
    "Own-Rogue": (sneak,),
    "Own-Cleric": (shepherd,),
    "Own-Ranger": (forester,),
    "Own-Paladin": (oathtaker,),
    "Own-Necromancer": (mourner,),
    "Archer-Leather": (jerkin, DEER, None, LINEN, EARTH, False, False, touch_cow),
    "Archer-Traveler": (jerkin, LEATHER, OCHRE, LINEN, EARTH, False, False, touch_traveler),
    "Archer-Shadow": (jerkin, ramp("7a7090 4c4560 342e46 221d30"), SHADOW, ramp("8d86a0 5e5872 423c56 2c2740"), ramp("6a6480 45405a 312c42 201c2e"), True, True, touch_shadow),
    "Archer-Oilskin": (oilcoat, SAIL),
    "Archer-Ranger": (jerkin, ramp("bd9a68 86683f 5c4736 3a2d30"), GREEN, ramp("ece4c4 c4b896 968a7c 675e62"), EARTH, False, True, touch_ranger),
    "Mage-Midnight": (robe, NIGHT, BRASS, BRASS, touch_stars),
    "Mage-Star": (robe, STARRY, BRASS, VIOLET, touch_night),
    "Mage-Frost": (robe, FROST, ICE, ICE, touch_frost, True),
    "Mage-Silk": (robe, SILK, ramp("ffffff e2e4ee b0b4ca 777c98"), ramp("a596cc 74649c 524674 362e52"), touch_silk),
    "Mage-Cyan": (jerkin, SLATE, ramp("90d4c4 46a096 2c6c70 1f4552"), ramp("86c4c4 3f8389 2b5a66 1f3a48"), EARTH, False, False, touch_nobody),
    "Soldier-Iron": (hauberk, SLATE, badge_tower),
    "Soldier-Blue": (hauberk, ramp("86aae0 4668b4 304788 212c5c"), badge_resigned, ramp("6c8cc8 38549a 283a74 1c2450")),
    "Warrior-Scaled": (plate, JADE, ramp("f0c698 bf8656 865840 563634"), COPPER, touch_none, True),
    "Warrior-Gilded": (plate, ramp("fbf8f2 d2d0da 9c98ac 646079"), BRASS, NIGHT, touch_gilded),
    "Guard-Dawn": (plate, ENAMEL, BRASS, ramp("fdec94 f0c24a c88a34 885030"), touch_dawn),
    "Guard-Crown": (plate, BRIGHT, BRASS, GUARD, touch_crown),
    "Warrior-Blackiron": (plate, BLACK, ramp("ffc87c d07838 8c4a2c 542a24"), ramp("b4583e 7c3228 522026 301620"), touch_ember, False, True),
    "Guard-Runic": (guard, ramp("cfd0e2 9092ae 626482 40405c"), VIOLET, badge_rune, ramp("efe6ff b79ae8 8464b8 543c7c")),
    "Guard-Warden": (guard, STEEL, TEAL, badge_lantern),
    "Wild-Stag": (stalker,),
    "Wild-Ember": (forged,),
    "Wild-Bird": (nightjar,),
    "Wild-Fen": (robe, ramp("6f8f5c 45664c 2c4a42 1b3036"), REED[1:] + REED[3:], REED, touch_fen, False, reeds),
    "Own-Mantle": (royal, False),
    "Own-Gown": (royal, True),
    "Guard-Knight": (guard, ramp("fcf9f4 d0cdd5 9b97a9 635f77"), GULES, badge_crown),
}


# One's own cloak (hero.json has the small one): the cloth, and on other sheets what is of the other cloth, its lining's edge and its
# hem, and the emblem in thread. Over the shoulders too, but for who has plates there.
THREAD = {
    "letter": ["yYYYYYYYy", "YyYYYYYyY", "YYyYYYyYY", "YYYyYyYYY", "YYYYyYYYY", "YYYYYYYYY", "ddddddddd"],
    "crown": ["..Y...Y..", "Y.YY.YY.Y", "YYYYYYYYY", "yYYYYYYYy", ".yyyyyyy.", ".........", ".ddddddd."],
    "flame": ["....Y....", "...YY....", "...YYY...", "..YYYY.Y.", ".YYYyYYY.", ".YYyyyYY.", ".YYyyyYYd", "..YYyYYd.", "...dddd.."],
    "tower": ["YY.YYY.yd", "YY.YYY.yd", "YYYYYYyyd", ".YYYYyyd.", ".YYddyyd.", ".YYddyyd.", ".YYYYyyd.", ".YYYYyyd.", "YYYYYyyyd"],
    "feather": ["......YYy", "....YYYyy", "...YYYyyy", "..YYYyYy.", ".YYYyYYy.", ".YYyYYy..", ".YyYYy...", "..dyy....", ".d.......", "d........"],
}


def own_hem(m, deep=4):
    return {q for q in m if (q[0], q[1] + deep) not in m and q[1] > 90}


def own_cloak(p):
    cloak(p, VELVET)


def own_trim(p):
    """What of it is of the other cloth: the hem, its light edge, and the far side, where one sees the lining."""
    q = sheet()
    cloak(q, VELVET)
    whole = sheet()
    tail(whole)
    m = {xy for xy in q.px if xy not in whole.px}
    hem = own_hem(m, 5)
    p.put(hem, VELVET[1])
    p.put({(x, y) for x, y in hem if (x, y - 1) not in hem}, VELVET[0])
    p.put({(x, y) for x, y in hem if (x, y + 2) not in hem}, VELVET[2])


def own_thread(p, name):
    at = {(73 + i - j // 4, 112 + j): ch for j, row in enumerate(THREAD[name]) for i, ch in enumerate(row) if ch != "."}
    p.put(near(set(at)), VELVET[3])
    for spot, ch in at.items():
        p.put({spot}, BRASS["Yyd".index(ch)])


def own_layers():
    out = {"cloak/own_wind": painted(own_cloak).image(), "cloak/own_trim_wind": bare(own_trim), "cloak/own_cape": painted(own_cape).image(),
           "cloak/own_cape_arm": painted(own_cape, False).image()}
    return {**out, **{"cloak/%s_wind" % name: bare(own_thread, name) for name in THREAD}}


def plated():
    """Whose shoulders one's own cloak leaves as they are."""
    return [name for name, (make, *_) in BODIES.items() if make in (plate, guard)]


def own_cape(p, far=True):
    cape(p, VELVET, far)
    if not far:
        clasp(p, 109, 55)


# The files.
def split(p):
    """What the item's colour dyes, and the rest."""
    dyed, rest = sheet(), sheet()
    dyed.px = {q: c for q, c in p.px.items() if c in METAL}
    rest.px = {q: c for q, c in p.px.items() if c not in METAL}
    return dyed.image(), rest.image()


def held(paint, over=None):
    """A thing whose metal is dyed: no light of ours laid over it but its own. `over`: what has no line round it."""
    p = sheet()
    paint(p)
    p.outline(INK)
    if over:
        over(p)
    return p


def bare(paint, *args):
    """Laid over another layer: no line round it."""
    p = sheet()
    paint(p, *args)
    return p.image()


# The hats that let hair out; from under the others only a braid finds its way.
HAIR_SHOWS = ["Human-Worker-Red", "Archer-Leather", "Archer-Brakeman", "Archer-Purple", "Archer-Airy", "Mage-Star", "Wild-Fen", "Guard-Dawn", "Own-Crown"]


def heads():
    """Every hat over every cut; a cut that shows under it has a drawing of its own, `<hat>_<cut>`."""
    global CUT
    out = {}
    for name, (paint, *look) in HEADS.items():
        shows = name in HAIR_SHOWS
        for CUT in CUTS if shows else CUTS[:2]:
            def whole(p):
                if CUT == "braid" and not shows:
                    plait(p, True)
                paint(p, *look)
                if CUT == "braid" and shows:
                    plait(p)
            out["head/" + name + ("" if CUT == CUTS[0] else "_" + CUT)] = painted(whole).image()
    CUT = CUTS[0]
    return out


def bare_skin():
    """What else of them shows whatever they wear."""
    return {"blink": bare(lids), "hands/bare": painted(hands, SKIN).image()}


def dyes(art, cut=lambda art, other: (art, other)):
    """What each tone of `art`'s heads and hands turns to in another skin or hair, and of its bodies and its bag in another
    cloth: {"skin": {"tan": {from: to}}, "hair": ..., "cloth": ...}.
    `cut`: what is made of a drawing, and of itself in other colours, before they are compared (first_art.py)."""
    out = {"skin": {}, "hair": {}, "cloth": {}}
    for kind, name in [("skin", n) for n in list(SKINS)[1:]] + [("hair", n) for n in list(HAIRS)[1:]] + [("cloth", n) for n in list(CLOTHS)[1:]]:
        put_on(**{kind: name})
        out[kind][name] = paired([cut(art[layer], other) for layer, other in (clothes() if kind == "cloth" else {**heads(), **bare_skin()}).items()])
    put_on()
    return out


def put_on(skin="skin", hair="chestnut", cloth="red"):
    global SKIN, NECK_SKIN, LIPS, LIDS, SHADE, HAIR
    SKIN, NECK_SKIN, LIPS, LIDS, SHADE = SKINS[skin]
    HAIR = HAIRS[hair]
    for red, tones in zip((RED, VELVET, GULES, GUARD), CLOTHS[cloth]):
        red[:] = tones


def paired(pictures):
    """The tones of the first of each pair that are others in the second. A tone must turn to one only, or to two no eye can
    tell apart."""
    into = {}
    for a, b in pictures:
        for p, q in zip(a.getdata(), b.getdata()):
            if p[3] and max(abs(i - j) for i, j in zip(into.setdefault(p[:3], q[:3]), q)) > 4:
                sys.exit("%02x%02x%02x is both %02x%02x%02x and %02x%02x%02x" % (*p[:3], *into[p[:3]], *q[:3]))
    return {"%02x%02x%02x" % p: "%02x%02x%02x" % q for p, q in into.items() if p != q}


def clothes():
    """What of them their own cloth shows on."""
    out = {"satchel": painted(satchel).image()}
    for name, (make, *look) in BODIES.items():
        for end, p in zip(("_wind", "_back", "", "_arm"), make(*look)):
            out["body/" + name + end] = p.image()
    return {**out, **own_layers()}


def layers():
    out = {**bare_skin(), **heads(), **clothes(), "shield/none_held": held(letter).image(),
           "shield/orb_held": held(orb).image(), "shield/orb_mark": bare(orb_mark),
           "shield/lamp_held": held(lamp).image(), "shield/lamp_mark": bare(lamp_mark),
           "shield/jar_held": held(jar).image(), "shield/jar_mark": bare(jar_mark), "hands/glove": held(lambda p: hands(p, METAL, True)).image(),
           "feet/plain": painted(feet, LEATHER).image(), "feet/boot": held(lambda p: feet(p, METAL, True)).image()}
    for name, paint in WEAPONS.items():
        out["weapon/%s_metal" % name], out["weapon/%s_rest" % name] = split(held(paint, sparks if name == "wand" else None))
    for name, paint in SHIELDS.items():
        dyed, kept = split(held(paint))
        out.update({"shield/" + name: dyed} if dyed.getbbox() else {})  # the reeds keep their own colour
        out["shield/%s_mark" % name] = kept
    return out


ABOUT = ("The hero of the Stats page (tools/doll_art.py). `order`: the layers from back to front, one that isn't in `at` "
         "isn't drawn; {head} and {body} are the names of the helmets' and armours' looks, {weapon} the item's sprite, {shield} its "
         "shape, 'none' with nothing worn, {hands} bare or glove, {feet} plain or boot. `tint`: the slot whose item's "
         "tint, lightened by `lighten`, is the layer's modulate. `at`: a layer's top left corner on the 427x240 page. "
         "`leads`: where the lines of the page's notes end, by what is worn. Not in the order: 'blink', both eyes shut, "
         "for a moment over any head. The body's '_wind' layer is all that moves in the wind: cloak and scarf's ends; {cloak}, {emblem} "
         "and {cape}: one's own cloak, in its place, what is sewn on it, and its shoulders but for who has plates there ('plated'). "
         "A head has a drawing more, '_braid', '_curls' or '_bun', for each haircut that shows under it. `dyes`: what each tone "
         "of the heads, the bare hands and the blink turns to in another skin or hair, and of the bodies and the bag in another cloth. `stand`: the `order` and the `at` of the "
         "same clothes on an armour stand, nobody in them (tools/doll_stand.py).")
ORDER = [
    {"layer": "body/{body}_wind"},
    {"layer": "cloak/{cloak}_wind"},
    {"layer": "cloak/{cloak}_trim_wind"},
    {"layer": "cloak/{emblem}_wind"},
    {"layer": "body/{body}_back"},
    {"layer": "feet/{feet}", "tint": "feet", "lighten": 0.22},
    {"layer": "body/{body}"},
    {"layer": "cloak/{cape}_cape"},
    {"layer": "satchel"},
    {"layer": "weapon/{weapon}_rest"},
    {"layer": "weapon/{weapon}_metal", "tint": "weapon", "lighten": 0.18},
    {"layer": "body/{body}_arm"},
    {"layer": "cloak/{cape}_cape_arm"},
    {"layer": "shield/{shield}_held", "tint": "offhand", "lighten": 0.2},
    {"layer": "hands/{hands}", "tint": "hands", "lighten": 0.22},
    {"layer": "shield/{shield}", "tint": "offhand", "lighten": 0.2},
    {"layer": "shield/{shield}_mark"},
    {"layer": "head/{head}"},
]


def nearest(img, x, y):
    """The drawn pixel nearest a point of the page."""
    px = img.load()
    return list(min(((i, j) for j in range(H) for i in range(W) if px[i, j][3]), key=lambda p: math.dist(p, (x, y))))


def leads(art):
    """Where the page's three notes point: the weapon, the shield, the bag. The
    ink is asked, not the colour: a wand's sparks are no wand."""
    attack = {n: nearest(art["weapon/%s_rest" % n], 40, 100) for n in WEAPONS}
    armour = {n: nearest(art["shield/%s_mark" % n], 176, 84) for n in SHIELDS}
    attack["none"], armour["none"] = nearest(art["hands/bare"], 40, 80), nearest(art["hands/bare"], 180, 100)
    for n in ("orb", "lamp", "jar"):
        armour[n] = nearest(art["shield/%s_held" % n], 176, 84)
    return {"attack": attack, "armour": armour, "load": nearest(art["satchel"], 58, 131)}


def undrawn(art):
    """The helmets and armours HeroDoll names that have no drawing here."""
    source = os.path.join(HERE, "../scripts/hero_doll.gd")
    if not os.path.exists(source):
        return []
    text = open(source, encoding="utf-8").read()
    table = lambda name: re.findall(r'"([A-Z][\w-]+)"', text.split("const %s := " % name)[1].split("\n}" if name != "PLAIN" else "\n")[0])
    wanted = ["head/" + n for n in table("HEADS") + table("PLAIN")] + ["body/" + n for n in table("BODIES") + table("OWN") + table("PLAIN")]
    wanted += ["stand/head/" + n for n in table("HEADS")] + ["stand/body/" + n for n in table("BODIES")]
    return [n for n in wanted if n not in art]


def main(folder):
    import doll_stand  # it paints with this file's brushes
    art, stand = layers(), doll_stand.layers()
    if undrawn({**art, **stand}):
        sys.exit("no drawing for " + ", ".join(undrawn({**art, **stand})))
    at, on_stand = {}, {}
    for places, pictures in ((at, art), (on_stand, stand)):
        for name, img in pictures.items():
            corner = img.getbbox()
            path = os.path.join(folder, name + ".png")
            os.makedirs(os.path.dirname(path), exist_ok=True)
            img.crop(corner).save(path)
            places[name] = list(corner[:2])
    on_stand.update(doll_stand.leant(at, art))
    with open(os.path.join(folder, "doll.json"), "w") as out:
        json.dump({"about": ABOUT, "order": ORDER, "at": at, "leads": leads(art), "dyes": dyes(art), "plated": plated(), "stand": {"order": doll_stand.ORDER, "at": on_stand}}, out, indent=1)


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "assets/ui/book/doll")
