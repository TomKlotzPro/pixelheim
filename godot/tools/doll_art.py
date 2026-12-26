#!/usr/bin/env python3
"""The hero of the courier's book (the Stats page), big, in layers that follow
the gear worn. Every pixel is drawn here, none taken from a sheet: the shapes
and the colours answer PunyArt's small figures, by the same names.

One art pixel is one pixel. Points are told from the middle of the face, which
stands at (CX, CY) on the 427x240 page. What an item's colour dyes is drawn in
GREY (a bow's limbs in ASH, for the bow that has no colour of its own) and
split off by those very tones, so no other part may use them.
Run from godot/: python3 tools/doll_art.py [folder]
"""
import json
import math
import os
import random
import re
import sys

from PIL import Image, ImageChops, ImageDraw

W, H, CX, CY = 214, 160, 112, 60
AND, OR, SUB = ImageChops.darker, ImageChops.lighter, ImageChops.subtract


def ramp(codes):
    """Four tones, lit to darkest."""
    return [tuple(int(c[i:i + 2], 16) for i in (0, 2, 4)) for c in codes.split()]


INK = ramp("3a2414")[0]
GREY = ramp("ffffff dcdcdc b0b0b0 7c7c7c")
ASH = ramp("fff0d2 e8cb9a bf9a68 8a6642")
STEEL = ramp("f4f3ec c3c4cc 8f93a6 5d6278")
SKIN = ramp("fbd0a0 eda86e c67a4c 94502f")
HAIR = ramp("b0703e 7d4a29 57311b 371d10")
LEATHER = ramp("c9925a 966238 6a4024 452714")
STRAP = ramp("b98048 85552f 5d381f 3d2212")
BAG = ramp("c08a52 8f5d34 653d22 432613")
FLAP = ramp("dba566 ad7440 7c4e2a 553218")
BRASS = ramp("f6dc8a d9a441 8a6420 5e3b1d")
PAGE = ramp("fffaea f3e2b8 d8bd84 a8854e")
WAX = ramp("e2734f b03a1e 7c2414 561911")
WOOD = ramp("d9a86a a8733e 754b26 4c2f17")
CLOTH = ramp("b9a46c 8f7a48 655432 443820")
RED = ramp("e0603f ba3a26 852319 58140f")
OCHRE = ramp("f7d886 e0a83f ae7527 76491a")


# Masks: an L image, 255 where the shape is.
def blank():
    return Image.new("L", (W, H), 0)


def shift(m, dx, dy):
    out = blank()
    out.paste(m, (dx, dy))
    return out


def grow(m, n=1):
    for _ in range(n):
        m = OR(OR(OR(OR(m, shift(m, 1, 0)), shift(m, -1, 0)), shift(m, 0, 1)), shift(m, 0, -1))
    return m


def shrink(m, n=1):
    return ImageChops.invert(grow(ImageChops.invert(m), n))


def poly(points):
    m = blank()
    ImageDraw.Draw(m).polygon([(round(CX + x), round(CY + y)) for x, y in points], fill=255, outline=255)
    return m


def disc(cx, cy, r, ry=None):
    r = r - 0.3 if r == int(r) else r  # a whole radius leaves four nubs
    m, ry = blank(), ry or r
    px, cx, cy = m.load(), CX + cx, CY + cy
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
    return out if closed else out + [tuple(pts[-1])]


def blob(pts, n=8):
    return poly(spline(pts, n, True))


def limb(pts, n=14):
    """A tapering stroke: points (x, y, radius)."""
    m = blank()
    n = max([n] + [int(math.dist(a[:2], b[:2])) for a, b in zip(pts, pts[1:])])
    d = ImageDraw.Draw(m)
    for x, y, r in spline(pts, n):
        x, y = CX + x, CY + y
        if r < 0.8:
            d.point((round(x), round(y)), fill=255)
        else:
            d.ellipse([round(x - r), round(y - r), round(x + r), round(y + r)], fill=255)
    return m


def flip(points):
    return [(-p[0],) + tuple(p[1:]) for p in points]


# Ink and wash.
def put(img, m, color):
    img.paste(color + (255,), (0, 0, W, H), m)


def cel(img, m, tones, turn=3):
    """A shape in four tones: lit top left, shaded low right."""
    put(img, m, tones[1])
    put(img, SUB(m, shift(m, -turn, -turn)), tones[2])
    put(img, SUB(m, shift(m, -1, -1)), tones[3])
    put(img, AND(SUB(shift(m, 1, 1), shift(m, turn, turn)), m), tones[0])


def part(img, m, tones, turn=3, heavy=False):
    """A piece inked round (`heavy`: thicker on its shaded side), then washed."""
    if heavy:
        put(img, shift(grow(m), 1, 1), INK)
    put(img, SUB(grow(m), m), INK)
    cel(img, m, tones, turn)


def hatch(img, m, color, step=3):
    put(img, AND(m, HATCH[step]), color)


HATCH = {}
for _step in (3, 4):
    HATCH[_step] = blank()
    HATCH[_step].putdata([255 if (x + y) % _step == 0 else 0 for y in range(H) for x in range(W)])


def line(pts, dash=0, gap=0, n=12):
    """A one-pixel pen line along a spline, as a mask."""
    m, last, i = blank(), None, 0
    px, pts = m.load(), spline(pts, n) if len(pts) > 2 else pts
    for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
        steps = max(1, round(max(abs(x1 - x0), abs(y1 - y0))))
        for s in range(steps + 1):
            p = (round(CX + x0 + (x1 - x0) * s / steps), round(CY + y0 + (y1 - y0) * s / steps))
            if p != last:
                if (not gap or i % (dash + gap) < dash) and 0 <= p[0] < W and 0 <= p[1] < H:
                    px[p] = 255
                last, i = p, i + 1
    return m


def draw(img, pts, color, dash=0, gap=0):
    put(img, line(pts, dash, gap), color)


def dot(img, x, y, color):
    img.putpixel((round(CX + x), round(CY + y)), color + (255,))


def stud(img, x, y, tones=BRASS, r=1.4):
    put(img, disc(x, y, r), tones[2])
    dot(img, x, y, tones[0])


# The face, the same under every hat.
def eyes(img, socket=None):
    for side in (-1, 1):
        x = side * 11
        white = disc(x, 5.8, 5.6, 4)
        if socket:
            put(img, disc(x, 5.5, 7, 5.2), socket)
        else:
            put(img, OR(shift(white, 0, -1), shift(white, side, -1)), INK)
            put(img, SUB(shift(white, 0, 1), white), SKIN[2])
        put(img, white, (255, 253, 242))
        put(img, SUB(white, shift(white, 0, 2)), (217, 216, 204))
        put(img, disc(x - side * 1.6, 5.8, 2.7, 3.4), (74, 44, 22))
        put(img, disc(x - side * 1.6, 6, 1.4, 2), (22, 12, 6))
        dot(img, x - side * 1.6 - 1, 4, (255, 255, 254))


def lids(img):
    """Both eyes shut, for a blink: laid over any head."""
    for side in (-1, 1):
        white = disc(side * 11, 5.8, 5.6, 4)
        lid = OR(white, OR(shift(white, 0, -1), shift(white, side, -1)))
        put(img, lid, SKIN[1])
        put(img, SUB(lid, shift(lid, 0, 1)), SKIN[2])
        put(img, SUB(lid, shift(lid, 0, -1)), INK)


def face(img, brows=True, ears=True):
    if ears:
        for side in (-1, 1):
            part(img, blob([(side * 20, 3), (side * 25, 3), (side * 26, 8), (side * 23, 13), (side * 19, 12)]), SKIN, 2)
            draw(img, [(side * 23, 6), (side * 22, 10)], SKIN[3])
    skull = blob([(-20, -10), (-21, 5), (-19, 16), (-13, 25), (0, 30), (13, 25), (19, 16), (21, 5), (20, -10), (0, -16)])
    part(img, skull, SKIN, 3)
    put(img, AND(disc(-13, 16, 3.8, 2.6), skull), (239, 142, 100))
    put(img, AND(disc(13, 16, 3.8, 2.6), skull), (214, 116, 76))
    # A button of a nose, a wry mouth.
    put(img, disc(0.5, 13, 2.4, 1.8), SKIN[2])
    put(img, disc(-0.2, 12.4, 1.8, 1.4), SKIN[0])
    draw(img, [(-5, 21), (0, 23.4), (6, 21), (8, 19)], (106, 44, 26))
    draw(img, [(-2, 26), (2, 26)], SKIN[2])
    eyes(img)
    if brows:
        for side in (-1, 1):
            brow = line([(side * 5, -2), (side * 11, -4), (side * 17, -2)])
            put(img, OR(brow, shift(brow, 0, 1)), HAIR[2])


def sideburns(img):
    """Hair let out at the temples, under a hat."""
    for side in (-1, 1):
        part(img, poly([(side * 19, -6), (side * 25, -4), (side * 25, 5), (side * 23, 12), (side * 21, 7), (side * 19, 3)]), HAIR, 2)


def head_plain(img):
    part(img, blob([(-24, -2), (-26, 10), (-22, 17), (0, 14), (22, 17), (26, 10), (24, -2), (0, -20)]), HAIR, 3)
    face(img)
    top = OR(poly(spline([(-26, 9), (-28, -4), (-25, -17), (-15, -27), (0, -30), (15, -27), (25, -17), (28, -4), (26, 9)], 8)
                  + [(23, 4), (20, -5), (17, -1), (11, -8), (7, -2), (-1, -9), (-6, -3), (-13, -8), (-18, 0), (-21, -3), (-23, 4)]),
             OR(limb([(2, -28, 4), (7, -34, 2.4), (13, -36, 0.7)]), limb([(-5, -28, 3.4), (-4, -34, 1.8), (-7, -37, 0.7)])))
    part(img, top, HAIR, 4, True)
    inside = shrink(top)
    for a in ([(-6, -27), (-14, -18), (-17, -6)], [(0, -26), (-6, -16), (-7, -7)], [(4, -27), (6, -16), (4, -6)], [(8, -25), (16, -16), (17, -5)], [(15, -22), (22, -12), (23, 0)], [(-13, -24), (-22, -14), (-24, 0)]):
        put(img, AND(line(a), inside), HAIR[3])
        put(img, AND(shift(line(a), -1, 0), inside), HAIR[1])
    for a in ([(-19, -17), (-12, -23), (-4, -25)], [(-21, -12), (-19, -15)], [(1, -23), (7, -22)]):
        put(img, AND(grow(line(a)), inside), HAIR[0])


def feather(img, pts, tones, tip=None):
    """From the band outward; the vane parts here and there; a gull's has a
    dark `tip`."""
    spine = spline([q[:2] for q in pts], 20)
    m = limb(pts, 20)
    for t, side in ((0.5, 1), (0.66, -1)) + (() if tip else ((0.82, 1),)):
        i = int(len(spine) * t)
        (x, y), (x1, y1) = spine[i], spine[i + 3]
        k = math.dist((x, y), (x1, y1))
        ax, ay = (x1 - x) / k, (y1 - y) / k  # along, and side on
        sx, sy = -ay * side, ax * side
        m = SUB(m, poly([(x + sx, y + sy), (x + sx * 7 + ax * 2, y + sy * 7 + ay * 2), (x + sx * 7 + ax * 4, y + sy * 7 + ay * 4)]))
    part(img, m, tones, 2)
    put(img, AND(line([q[:2] for q in pts]), OR(m, disc(*pts[0][:2], 3))), tones[3])
    if tip:
        far = AND(m, disc(*pts[-1][:2], math.dist(pts[-1][:2], spine[int(len(spine) * 0.66)])))
        cel(img, far, [tip[0], tip[1], tip[1], tip[1]], 2)


QUILL = ramp("fffdf2 ece4d0 c4b698 8d7f66")
IRON = ramp("f2f0e8 bab9bc 85879a 565a70")


def crest(img, tones):
    """A horsehair crest, standing and then falling over."""
    m = OR(limb([(0, -33, 3.4), (0, -40, 5), (7, -45, 5.4), (17, -43, 5.4), (25, -35, 4.6), (30, -25, 2.8), (33, -18, 0.9)]), limb([(12, -40, 4), (22, -33, 3.4), (26, -24, 1.6), (27, -19, 0.7)]))
    part(img, m, tones, 3, True)
    inside = shrink(m)
    for a in ([(-1, -35), (2, -43), (10, -47)], [(1, -35), (5, -41), (15, -43), (24, -33), (29, -23)], [(3, -36), (9, -39), (18, -37), (24, -26)]):
        put(img, AND(line(a), inside), tones[3])
        put(img, AND(shift(line(a), 0, -1), inside), tones[0])
    part(img, poly([(-5, -34), (5, -34), (4, -29), (-4, -29)]), BRASS, 2)


def head_guard(img, shell, plume, gem):
    """An open helm with a flared brim and cheek pieces."""
    part(img, blob([(-24, 0), (-26, 14), (-20, 24), (0, 20), (20, 24), (26, 14), (24, 0)]), [shell[1], shell[2], shell[3], shell[3]], 3, True)
    face(img, ears=False)
    crest(img, plume)
    dome = blob([(-25, -3), (-25, -12), (-19, -23), (-9, -30), (0, -31), (9, -30), (19, -23), (25, -12), (25, -3), (0, -2)])
    part(img, dome, shell, 5, True)
    ridge = poly([(-3, -32), (3, -32), (4, -10), (-4, -10)])
    part(img, AND(ridge, grow(dome)), [shell[0], shell[0], shell[1], shell[2]], 2)
    for a in ([(-13, -27), (-16, -18), (-16, -9)], [(13, -27), (16, -18), (16, -9)]):
        draw(img, a, shell[3])
        put(img, AND(shift(line(a), 1, 0), dome), shell[0])
    hatch(img, AND(SUB(dome, shift(dome, -7, -3)), shrink(dome, 2)), shell[3])
    for side in (-1, 1):
        cheek = blob([(side * 27, -2), (side * 27, 12), (side * 23, 23), (side * 18, 21), (side * 18.5, 11), (side * 20, 2)])
        part(img, cheek, shell, 2, side > 0)
        stud(img, side * 23, 13)
    brim = blob([(-35, 0), (-27, -8), (-12, -12), (0, -13), (12, -12), (27, -8), (35, 0), (26, 0), (11, -3), (0, -4), (-11, -3), (-26, 0)])
    part(img, brim, [shell[0], shell[1], shell[2], shell[3]], 3, True)
    for x, y in ((-26, -4), (-15, -7), (15, -7), (26, -4)):
        stud(img, x, y)
    if gem:
        part(img, poly([(0, -14), (4, -9), (0, -4), (-4, -9)]), gem, 2)


def head_horned(img, shell, band, horn, socket, scales, glow=None):
    """A visor from a dragon's skull: from the mock-up."""
    jaw = blob([(-17, 8), (-18, 16), (-13, 25), (0, 30), (13, 25), (18, 16), (17, 8), (0, 6)])
    part(img, jaw, SKIN, 3)
    put(img, AND(disc(-12, 18, 3.6, 2.6), jaw), (229, 138, 98))
    put(img, AND(disc(12, 18, 3.6, 2.6), jaw), (208, 112, 76))
    draw(img, [(-5, 22), (0, 24), (6, 22), (8, 20)], (106, 44, 26))
    draw(img, [(-1, 27), (3, 27)], SKIN[2])
    for side in (-1, 1):
        turn = (lambda p: p) if side > 0 else flip
        m = limb(turn([(21, -13, 6.4), (31, -15, 5.8), (40, -22, 4.6), (44, -33, 3.2), (42, -43, 1.7), (39, -49, 0.7)]), 22)
        part(img, m, horn, 3, True)
        for x, y, dx, dy in ((29, -9, 1, -11), (36, -13, -1, -10), (41, -20, -5, -7)):
            put(img, AND(line(turn([(x, y), (x + dx * 0.5 + 1, y + dy * 0.5), (x + dx, y + dy)])), shrink(m)), horn[3])
        if glow:
            tip = AND(shrink(m), poly(turn([(30, -26), (50, -26), (50, -52), (30, -52)])))
            put(img, tip, glow[1])
            put(img, AND(tip, shift(tip, side * 2, 0)), glow[0])
    dome = blob([(-26, 4), (-26, -9), (-20, -21), (-10, -28), (0, -30), (10, -28), (20, -21), (26, -9), (26, 4), (0, 8)], 10)
    part(img, dome, shell, 5, True)
    inside = shrink(dome, 2)
    if scales:
        put(img, AND(scaled(-28, 28, -26, -6, 5), inside), shell[3])
        put(img, AND(shift(scaled(-28, 28, -26, -6, 5), 0, 1), AND(inside, disc(-12, -18, 13))), shell[0])
    else:
        for a in ([(-9, -26), (-13, -18), (-12, -9)], [(9, -26), (13, -18), (12, -9)]):
            put(img, AND(line(a), inside), shell[3])
            put(img, AND(shift(line(a), 1, 0), inside), shell[0])
        for a in ([(-24, -9), (-21, -14), (-18, -12), (-15, -20)], [(15, -22), (18, -15), (16, -13), (21, -10)]):
            put(img, AND(shift(line(a), 1, 0), inside), horn[2])
            put(img, AND(line(a), inside), glow[1])
            dot(img, *a[1], glow[0])
    part(img, AND(poly([(-4, -31), (4, -31), (5, -8), (-5, -8)]), grow(dome, 2)), band, 2)
    part(img, poly([(-25, -2), (25, -2), (25, 11), (15, 14), (5, 11), (-5, 11), (-15, 14), (-25, 11)]), [shell[1], shell[2], shell[3], socket], 3)
    eyes(img, socket)
    for side in (-1, 1):
        part(img, blob([(side * 27, 0), (side * 27, 14), (side * 22, 25), (side * 16, 21), (side * 18, 12), (side * 21, 6)]), shell, 2, side > 0)
        stud(img, side * 22, 15)
    part(img, poly([(-28, -7), (-14, -10), (0, -12), (14, -10), (28, -7), (28, 1), (15, -1), (6, -1), (4, 11), (0, 15), (-4, 11), (-6, -1), (-15, -1), (-28, 1)]), band, 3, True)
    for x, y in ((-24, -4), (-15, -6), (15, -6), (24, -4), (0, -8)):
        stud(img, x, y)
    hatch(img, AND(SUB(dome, shift(dome, -7, -2)), SUB(inside, poly([(-30, -9), (30, -9), (30, 30), (-30, 30)]))), shell[3])


def scaled(x0, x1, y0, y1, gap=0):
    """Rows of overlapping scales, their lower edges."""
    m = blank()
    d = ImageDraw.Draw(m)
    for row, y in enumerate(range(y0, y1, 4)):
        for x in range(x0 + (row % 2) * 3, x1, 6):
            if abs(x) > gap or not gap:
                d.arc([CX + x - 3, CY + y - 3, CX + x + 3, CY + y + 3], 20, 160, fill=255)
    return m


def head_cap(img, tones):
    """A hunter's cap, its brim turned up to a point, a feather in it."""
    face(img)
    sideburns(img)
    part(img, blob([(-22, -8), (-22, -19), (-15, -28), (-3, -31), (6, -28), (14, -29), (21, -19), (22, -8), (0, -5)]), tones, 4, True)
    draw(img, [(-9, -28), (-3, -21), (4, -20), (6, -27)], tones[3])
    feather(img, [(-15, -11, 1.4), (-19, -23, 4), (-26, -34, 5), (-36, -42, 3.8), (-45, -45, 0.8)], QUILL)
    brim = blob([(-36, -1), (-27, -10), (-12, -14), (0, -15), (12, -14), (27, -10), (36, -1), (24, 0), (10, -3), (0, -4), (-10, -3), (-24, 0)])
    part(img, brim, [tones[0], tones[1], tones[2], tones[3]], 3, True)
    draw(img, [(-30, -3), (-20, -5), (0, -7), (20, -5), (30, -3)], tones[0], 2, 2)
    part(img, disc(0, -10, 5), IRON, 2)
    part(img, disc(0, -10, 2), LEATHER, 1)


def hood(img, tones, peak=0, fur=False):
    """A hood round the face, down to the shoulders; returns its cloth."""
    whole = blob([(-26, 25), (-30, 10), (-29, -8), (-23, -21), (-11, -29), (peak * 3, -30 - peak * 5), (12, -29), (23, -21), (29, -8), (30, 10), (26, 25), (14, 28), (0, 29), (-14, 28)])
    if fur:
        rnd = random.Random(4)
        for i in range(34):
            a = math.radians(140 + i * 260 / 33)
            x, y = 29 * math.cos(a), -1 + 28 * math.sin(a)
            whole = OR(whole, poly([(x * 0.9 - 2.5, y * 0.92), (x * 0.9 + 2.5, y * 0.92), (x * (1.05 + rnd.random() * 0.08), y * 1.05 + 3)]))
    part(img, whole, [tones[2], tones[2], tones[3], tones[3]], 3, True)
    face(img, ears=False)
    opening = blob([(-19, -4), (-20, 8), (-17, 19), (-11, 27), (0, 34), (11, 27), (17, 19), (20, 8), (19, -4), (0, -10)])
    front = SUB(whole, opening)
    part(img, front, tones, 4)
    return front


def head_wolf(img, tones):
    """Old Greymaw's own head, worn as a hood. He looks asleep."""
    for side in (-1, 1):
        ear = poly([(side * 27, -14), (side * 28, -30), (side * 25, -42), (side * 16, -35), (side * 9, -26)])
        part(img, ear, tones, 3, True)
        put(img, poly([(side * 24, -20), (side * 24, -34), (side * 16, -28)]), ramp("8a5e58")[0])
        put(img, poly([(side * 24, -20), (side * 23.5, -29), (side * 19, -25)]), ramp("5e3d3c")[0])
    front = hood(img, tones, 0, True)
    for a in ([(-25, -2), (-27, 6)], [(-24, 10), (-25, 17)], [(-20, -14), (-24, -9)], [(25, -3), (26, 5)], [(23, 9), (25, 16)], [(19, -15), (23, -10)], [(-21, 20), (-20, 25)], [(21, 19), (20, 24)], [(-6, -29), (-8, -25)], [(6, -29), (8, -25)]):
        put(img, AND(line(a), front), tones[3])
        put(img, AND(shift(line(a), -1, 0), front), tones[0])
    muzzle = blob([(-7, -27), (-10, -16), (-12, -8), (-8, -2), (0, 0), (8, -2), (12, -8), (10, -16), (7, -27), (0, -29)])
    part(img, muzzle, [ramp("f4f2ea")[0], tones[0], tones[1], tones[2]], 3, True)
    for side in (-1, 1):
        part(img, poly([(side * 11, -6), (side * 7, -4), (side * 9.5, -1)]), PAGE, 1)
        put(img, disc(side * 17, -14.5, 4.6, 3.4), tones[0])
        draw(img, [(side * 12.5, -14), (side * 17, -11.5), (side * 21.5, -14)], INK)
        for x in (14, 17, 20):
            dot(img, side * x, -11 if x == 17 else -12, INK)
    part(img, blob([(-5, -8), (0, -10), (5, -8), (3, -4), (0, -3), (-3, -4)]), ramp("7a6a68 463a3c 2c2326 1c1518"), 1)
    dot(img, -2, -8, (214, 206, 200))


def head_oilskin(img, tones):
    """Waxed sailcloth, its peak flopped over, bound in rope; a gull's feather."""
    feather(img, [(-19, -14, 1.2), (-26, -24, 3.4), (-33, -32, 4.4), (-40, -39, 3.2), (-46, -43, 0.8)], QUILL, ramp("7a7682 3a3844"))
    whole = blob([(-26, 25), (-30, 10), (-29, -8), (-23, -21), (-11, -31), (4, -37), (17, -40), (27, -36), (30, -29), (24, -27), (29, -8), (30, 10), (26, 25), (14, 28), (0, 29), (-14, 28)])
    part(img, whole, [tones[2], tones[2], tones[3], tones[3]], 3, True)
    face(img, ears=False)
    opening = blob([(-18, -4), (-19.5, 8), (-17, 19), (-11, 27), (0, 34), (11, 27), (17, 19), (19.5, 8), (18, -4), (0, -8)])
    front = SUB(whole, opening)
    part(img, front, tones, 4)
    # Creases where the peak falls, and the light on the wax.
    for a in ([(24, -27), (15, -30), (8, -27)], [(27, -33), (18, -35)], [(-26, 8), (-28, 14), (-25, 22)], [(26, 6), (28, 14), (25, 22)], [(-6, -32), (-13, -25), (-16, -18)]):
        put(img, AND(line(a), front), tones[3])
        put(img, AND(shift(line(a), 0, 1), front), tones[0])
    put(img, AND(limb([(-23, -13, 1), (-17, -21, 1.6), (-9, -27, 0.9)]), front), ramp("d6ecfa")[0])
    # The edge rolled round the face, stitched.
    roll = SUB(grow(opening, 6), opening)
    part(img, AND(AND(roll, whole), poly([(-40, -40), (40, -40), (40, 25), (-40, 25)])), [tones[0], tones[0], tones[1], tones[2]], 2)
    seam = AND(SUB(grow(opening, 3), grow(opening, 2)), front)
    put(img, AND(seam, HATCH[3]), PAGE[1])
    for x, y in ((17, -19), (24, -13), (-24, 2)):
        put(img, limb([(x, y, 0.8), (x, y + 2, 1.2)]), ramp("d6ecfa")[0])
        dot(img, x + 1, y + 3, tones[3])
    part(img, disc(0, -13, 4), BRASS, 2, True)
    draw(img, [(0, -15), (0, -11)], BRASS[3])
    draw(img, [(-2, -12), (0, -11), (2, -12)], BRASS[3])


def whole_page():
    return Image.new("L", (W, H), 255)


def head_brakeman(img, tones):
    """A railwayman's cap, signal red, the wheel on it."""
    part(img, blob([(-24, -4), (-26, 9), (-22, 16), (0, 14), (22, 16), (26, 9), (24, -4), (0, -14)]), HAIR, 3)
    face(img, brows=False)
    sideburns(img)
    feather(img, [(-17, -13, 1.4), (-23, -25, 4), (-30, -36, 5), (-40, -43, 3.8), (-49, -44, 0.8)], QUILL)
    crown = blob([(-25, -8), (-31, -19), (-24, -29), (-8, -34), (10, -34), (25, -29), (31, -19), (25, -8), (0, -5)])
    part(img, crown, tones, 5, True)
    for a in ([(-20, -30), (-19, -20), (-22, -11)], [(20, -30), (20, -20), (22, -11)]):
        draw(img, a, tones[3])
    hatch(img, AND(SUB(crown, shift(crown, -7, -3)), shrink(crown, 2)), tones[3])
    band = poly([(-25, -13), (-12, -10), (0, -9), (12, -10), (25, -13), (25, -5), (0, -1), (-25, -5)])
    part(img, band, ramp("5a4a4e 3a2e34 281e24 181116"), 2)
    draw(img, [(-24, -12), (-12, -9), (0, -8), (12, -9), (24, -12)], BRASS[1])
    visor = blob([(-24, -7), (-12, -5), (0, -4), (12, -5), (24, -7), (22, -2), (12, 0), (0, 0.6), (-12, 0), (-22, -2)])
    part(img, visor, ramp("8d8088 41353c 2a2027 181116"), 2, True)
    draw(img, [(-16, -3), (-6, -2)], ramp("c9bec4")[0])
    part(img, disc(0, -15, 6), BRASS, 2, True)
    for a in ([(0, -19), (0, -11)], [(-4, -15), (4, -15)], [(-3, -18), (3, -12)], [(3, -18), (-3, -12)]):
        draw(img, a, BRASS[3])
    part(img, disc(0, -15, 1.6), BRASS, 1)


def head_nightcap(img, tones):
    """Rolf's nightcap, its tip fallen on one side with a bobble on it."""
    face(img, brows=False)
    sideburns(img)
    cap = blob([(-24, -8), (-24, -20), (-16, -31), (-2, -37), (13, -36), (25, -28), (32, -15), (34, 0), (31, 9), (27, 9), (26, -1), (22, -10), (0, -5)])
    part(img, cap, tones, 5, True)
    inside = shrink(cap)
    wool = ramp("f4e9ff c9aee6 9c7cc4 6f5398")
    # Knitted in rings, which turn with the tip.
    for a in ([(-23, -18), (-8, -23), (8, -22), (20, -14)], [(-14, -31), (0, -29), (14, -25), (25, -14)], [(4, -37), (17, -29), (28, -14)], [(17, -34), (27, -22), (32, -12)], [(25, -3), (34, -6)], [(26, 4), (34, 2)]):
        put(img, AND(line(a, 2), inside), wool[1])
        put(img, AND(shift(line(a), 0, 2), inside), tones[3])
    hatch(img, AND(SUB(cap, shift(cap, -6, -2)), shrink(cap, 2)), tones[3])
    # Where the wool folds over.
    draw(img, [(21, -11), (25, -17), (24, -23)], tones[3])
    cuff = blob([(-27, -6), (-25, -13), (-12, -16), (0, -17), (12, -16), (25, -13), (27, -6), (13, -3), (0, -2), (-13, -3)])
    part(img, cuff, wool, 3, True)
    for x in range(-22, 25, 4):
        put(img, AND(line([(x, -15), (x * 1.04, -4)]), shrink(cuff)), wool[2])
    part(img, disc(29, 13, 7), ramp("ffffff f2ead8 cbbfa6 94866e"), 3, True)
    for x, y in ((26, 11), (30, 9), (32, 14), (28, 16)):
        dot(img, x, y, ramp("cbbfa6")[0])


def head_wizard(img, tones, band):
    """A wizard's hat, its tip bent by the cold, an icicle on it."""
    face(img)
    sideburns(img)
    cone = blob([(-22, -8), (-19, -20), (-13, -33), (-4, -43), (8, -47), (19, -43), (25, -33), (24, -26), (19, -31), (13, -34), (14, -24), (22, -8), (0, -5)])
    part(img, cone, tones, 5, True)
    part(img, poly([(22, -25), (26, -25), (24, -16)]), ramp("ffffff c9ecff 7fb8dc 4f86b0"), 1)
    for a in ([(-15, -28), (-6, -26), (2, -29)], [(12, -34), (8, -38), (2, -39)]):
        put(img, AND(line(a), shrink(cone)), tones[3])
        put(img, AND(shift(line(a), 0, 1), shrink(cone)), tones[0])
    hatch(img, AND(SUB(cone, shift(cone, -6, -2)), shrink(cone, 2)), tones[2])
    for x, y in ((-9, -33), (3, -21), (13, -41), (-14, -19)):
        flake(img, x, y, band[2])
    brim = blob([(-42, -1), (-30, -9), (-14, -13), (0, -14), (14, -13), (30, -9), (42, -1), (28, 1), (12, -3), (0, -4), (-12, -3), (-28, 1)])
    sash = AND(poly([(-24, -18), (0, -15), (24, -18), (24, -8), (-24, -8)]), grow(cone))
    part(img, sash, band, 2)
    part(img, brim, tones, 3, True)
    draw(img, [(-35, -2), (-22, -5), (0, -7), (22, -5), (35, -2)], band[1], 1, 2)
    part(img, poly([(-5, -20), (5, -20), (5, -10), (-5, -10)]), IRON, 2)
    put(img, poly([(-2, -17), (2, -17), (2, -13), (-2, -13)]), band[3])


def flake(img, x, y, color):
    for dx, dy in ((0, 0), (0, -2), (0, 2), (-2, 0), (2, 0), (-1, -1), (1, 1), (1, -1), (-1, 1)):
        dot(img, x + dx, y + dy, color)


# What is worn. Each body is four layers: `wind` (the cloak or the scarf's end,
# all that the wind moves), `back` (legs), its own (torso, off arm, scarf) and
# `arm` (the raised one, over the weapon's haft).
def legs(img, tones):
    for side in (-1, 1):
        part(img, limb([(side * 9, 62, 7), (side * 11, 74, 6.6), (side * 12, 86, 6)]), tones, 3)


def scarf(img, tones):
    m = blob([(-19, 24), (-20, 31), (-8, 36), (8, 36), (20, 31), (19, 24), (0, 27)])
    part(img, m, tones, 3)
    draw(img, [(-14, 30), (0, 32), (15, 29)], tones[3])
    return m


RAISED = [(-24, 37, 7), (-36, 48, 6.6), (-44.5, 42, 5.8)]
OFF = [(23, 37, 7), (33, 52, 6.6), (41, 49, 5.6)]


def tunic():
    wind, back, body, arm = canvas(), canvas(), canvas(), canvas()
    tail(wind, OCHRE)
    legs(back, CLOTH)
    sleeves(body, arm, RED)
    chest = blob([(-22, 29), (-25, 42), (-20, 57), (-24, 71), (-12, 75), (0, 74), (12, 75), (24, 71), (20, 57), (25, 42), (22, 29), (0, 25)])
    part(body, chest, RED, 5, True)
    hem = AND(shrink(chest), SUB(chest, shift(chest, 0, -4)))
    put(body, hem, RED[3])
    draw(body, [(-19, 70), (0, 71), (19, 70)], OCHRE[1], 3, 2)
    for a in ([(-12, 63), (-14, 70)], [(2, 64), (2, 70)], [(13, 63), (16, 69)], [(-18, 42), (-14, 48)], [(17, 44), (12, 50)]):
        draw(body, a, RED[3])
    # Laced at the neck, patched at the side.
    put(body, poly([(-4, 34), (4, 34), (0, 46)]), RED[3])
    for y in (38, 42):
        draw(body, [(-3, y), (3, y)], PAGE[1])
    patch = poly([(8, 43), (15, 42), (16, 49), (9, 50)])
    put(body, patch, OCHRE[2])
    put(body, SUB(grow(patch), patch), RED[2])
    for x, y in ((8, 42), (12, 41), (17, 45), (13, 51), (8, 47)):
        dot(body, x, y, PAGE[1])
    belt(body)
    scarf(body, OCHRE)
    draw(arm, [(-30, 39), (-35, 43)], RED[3])
    for img, a in ((arm, [(-49, 45), (-40, 38)]), (body, [(37, 43), (43, 55)])):
        put(img, AND(grow(line(a)), limb(RAISED if img is arm else OFF)), RED[0])
    return wind, back, body, arm


def belt(img, tones=LEATHER):
    part(img, poly([(-20, 55), (0, 58), (20, 55), (21, 60), (0, 63), (-21, 60)]), tones, 2)
    part(img, poly([(-4, 56), (4, 56), (4, 64), (-4, 64)]), BRASS, 2)
    put(img, poly([(-1, 59), (1, 59), (1, 61), (-1, 61)]), BRASS[3])


# Hands, feet, and the post.
def hand(img, x, y, tones, side=-1):
    """A fist round something upright: four fingers over it, the thumb up."""
    palm = blob([(x + side * 5, y - 7), (x + side * 7, y + 5), (x, y + 8), (x - side * 7, y + 5), (x - side * 6, y - 6), (x, y - 8)])
    part(img, palm, tones, 3, True)
    for i in (-3.5, 0.5, 4.5):
        draw(img, [(x + side * 7, y + i), (x - side * 1, y + i + 0.4)], tones[3])
    thumb = limb([(x - side * 5, y + 3, 2.2), (x - side * 4, y - 3, 2.4), (x - side * 1, y - 6, 1.9)])
    put(img, AND(grow(thumb), palm), tones[3])
    cel(img, thumb, tones, 2)


def hands(img, tones, cuffs):
    if cuffs:
        part(img, limb([(-41, 47, 7), (-45, 41, 6.8)]), tones, 3, True)
        part(img, limb([(36, 52, 6.8), (41, 49, 6.6)]), tones, 3, True)
    hand(img, -47, 33, tones)
    hand(img, 46, 45, tones, 1)


def feet_plain(img):
    for side in (-1, 1):
        shoe = OR(limb([(side * 12, 88, 6), (side * 12, 89, 6)]), blob([(side * 6, 86), (side * 6, 94), (side * 14, 95), (side * 22, 95), (side * 21, 90), (side * 16, 86)]))
        part(img, shoe, LEATHER, 3, True)
        for y in (86, 88):
            draw(img, [(side * 14 - 2, y), (side * 14 + 2, y)], PAGE[2])


def feet_boot(img):
    for side in (-1, 1):
        boot = OR(limb([(side * 12, 78, 6.6), (side * 12, 88, 6)]), blob([(side * 6, 84), (side * 6, 94), (side * 14, 95), (side * 23, 95), (side * 22, 89), (side * 17, 84)]))
        part(img, boot, GREY, 3, True)
        put(img, AND(boot, poly([(side * 5, 94), (side * 25, 94), (side * 25, 97), (side * 5, 97)])), GREY[3])
        draw(img, [(side * 12 - 5, 86), (side * 12, 88), (side * 12 + 5, 86)], GREY[3])
        part(img, poly([(side * 12 - 8, 75), (side * 12 + 8, 75), (side * 12 + 7, 80), (side * 12 - 7, 80)]), GREY, 2)


def satchel(img):
    strap = poly([(15, 27), (20, 29), (-19, 63), (-23, 59)])
    neck = grow(blob([(-19, 24), (-20, 31), (-8, 36), (8, 36), (20, 31), (19, 24), (0, 27)]))
    under = canvas()
    part(under, strap, STRAP, 2)
    img.paste(under, (0, 0), SUB(under.getchannel("A"), OR(neck, poly([(-20, 20), (24, 20), (24, 31), (-20, 31)]))))
    for dx, dy, tilt in ((-31, 54, 0), (-25, 52, 1)):
        part(img, poly([(dx - 6, dy), (dx + 6, dy - 2 + tilt), (dx + 7, dy + 12), (dx - 5, dy + 12)]), PAGE, 2)
    put(img, disc(-24, 56, 2), WAX[1])
    part(img, blob([(-40, 61), (-40, 78), (-36, 82), (-16, 82), (-13, 78), (-13, 61), (-26, 59)], 6), BAG, 3, True)
    part(img, blob([(-41, 60), (-40, 69), (-27, 75), (-13, 69), (-12, 60), (-26, 58)], 6), FLAP, 3)
    draw(img, [(-38, 68), (-27, 73), (-15, 68)], FLAP[3], 2, 1)
    part(img, disc(-27, 73, 2.4), BRASS, 1)


def letter(img, x, y, tilt=0):
    """A sealed letter, 20 wide."""
    at = lambda dx, dy: (x + dx - tilt * dy, y + dy + tilt * dx)
    part(img, poly([at(-10, -7), at(10, -7), at(10, 7), at(-10, 7)]), PAGE, 2)
    draw(img, [at(-10, -7), at(0, 1)], INK)
    draw(img, [at(0, 1), at(10, -7)], INK)
    put(img, disc(*at(0, 1), 2.6), WAX[3])
    put(img, disc(*at(0, 1), 1.8), WAX[1])


# Weapons: (along, across) from the raised fist, `along` toward the tip.
LEAN, UPRIGHT, HEAVY = 10.2, 6.5, 15.0


def held(points, lean=LEAN):
    c, s = -math.sin(math.radians(lean)), -math.cos(math.radians(lean))
    return [(-47 + c * a - s * b, 33 + s * a + c * b) + tuple(rest) for a, b, *rest in points]


def haft(img, low, high, wide=1.9, lean=LEAN):
    part(img, limb(held([(low, 0, wide), (high, 0, wide)], lean)), WOOD, 2)
    for a in (-13, -9, 10, 14):  # the grip's binding
        draw(img, held([(a, -2), (a + 1.5, 2)], lean), LEATHER[3])


def sword(img):
    part(img, limb(held([(-10, 0, 2), (10, 0, 2)])), LEATHER, 2)
    blade = poly(held([(11, -4.6), (62, -4.2), (74, 0), (62, 4.2), (11, 4.6)]))
    part(img, blade, GREY, 2, True)
    put(img, blade, GREY[1])
    put(img, AND(blade, poly(held([(11, 0), (74, 0), (62, 6), (11, 6)]))), GREY[2])
    put(img, SUB(blade, shift(blade, 2, 0)), GREY[0])
    put(img, AND(blade, line(held([(11, 0), (68, 0)]))), GREY[3])
    part(img, limb(held([(14, -12, 2), (11, -6, 2.2), (10.5, 0, 2.4), (11, 6, 2.2), (14, 12, 2)])), BRASS, 2, True)
    part(img, disc(*held([(-13, 0)])[0], 3.2), BRASS, 2, True)


def dagger(img):
    part(img, limb(held([(-10, 0, 2), (10, 0, 2)])), LEATHER, 2)
    blade = poly(spline(held([(11, 4), (22, 5), (33, 2.4), (45, -6)]), 8) + spline(held([(45, -6), (35, -6.4), (24, -5), (11, -3.6)]), 8))
    part(img, blade, GREY, 2, True)
    put(img, blade, GREY[1])
    put(img, AND(blade, poly(spline(held([(11, 0.6), (22, 0.6), (33, -1.6), (45, -6)]), 8) + held([(40, 8), (11, 8)]))), GREY[2])
    put(img, SUB(blade, shift(blade, 2, 0)), GREY[0])
    part(img, limb(held([(12, -7, 1.8), (10.5, 0, 2.2), (9, 7, 1.8)])), BRASS, 2, True)
    part(img, disc(*held([(-12, 0)])[0], 2.8), BRASS, 2, True)


def hammer(img):
    at = lambda points: held(points, HEAVY)
    haft(img, -36, 46, 1.9, HEAVY)
    part(img, disc(*at([(-36, 0)])[0], 2.6), BRASS, 1)
    part(img, limb(at([(49, 0, 2.4), (52, 0, 2.2)])), BRASS, 1)
    block = poly(at([(26, -15), (49, -15), (49, -10), (47, -9), (47, 9), (49, 10), (49, 15), (26, 15), (26, 10), (28, 9), (28, -9), (26, -10)]))
    part(img, block, GREY, 4, True)
    inside = shrink(block)
    for x in (-8.5, 8.5):
        band = line(at([(26, x), (49, x)]))
        put(img, AND(band, block), GREY[3])
        put(img, AND(shift(band, 1, 0), inside), GREY[0])
    part(img, disc(*at([(37.5, 0)])[0], 4.4), BRASS, 2)


def axe(img):
    at = lambda points: held(points, LEAN)
    haft(img, -36, 50, 1.9, LEAN)
    part(img, disc(*at([(-36, 0)])[0], 2.6), BRASS, 1)
    part(img, poly(at([(44, 2), (38, 13), (34, 2)])), GREY, 2, True)
    blade = poly(at([(46, 2), (47, -5)]) + spline(at([(55, -12), (47, -17), (38, -18.5), (29, -17), (21, -11.5)]), 8) + spline(at([(21, -11.5), (29, -8), (33, -4), (33, 2)]), 6))
    part(img, blade, GREY, 3, True)
    edge = AND(blade, SUB(blade, shift(blade, 4, 0)))
    put(img, edge, GREY[1])
    put(img, SUB(blade, shift(blade, 2, 0)), GREY[0])
    put(img, AND(shift(edge, 1, 0), SUB(blade, edge)), GREY[3])
    part(img, poly(at([(47, -3), (47, 3), (32, 3), (32, -3)])), BRASS, 2)
    put(img, line(at([(39.5, -2), (39.5, 2)])), BRASS[3])


def bow(img):
    at = lambda points: held(points, 13)
    arc = [(-46, 13), (-39, 10), (-24, 2), (0, -3), (24, 2), (39, 10), (46, 13)]
    draw(img, at([(-45, 12), (45, 12)]), PAGE[3])
    draw(img, at([(-45, 12.8), (45, 12.8)]), INK)
    wood = limb(at([(a, b, r) for (a, b), r in zip(arc, (1.6, 2.5, 3.2, 3, 3.2, 2.5, 1.6))]))
    part(img, wood, WOOD, 2, True)
    cel(img, AND(wood, limb(at([(a, b - 1.9, r) for (a, b), r in zip(arc, (1.3, 2, 2.6, 2.4, 2.6, 2, 1.3))]))), ASH, 2)
    for end in (-1, 1):
        part(img, limb(at([(end * 42, 11, 1.9), (end * 47, 12, 1.8), (end * 51, 9, 1)])), ASH, 1)
        part(img, limb(at([(end * 13, -2.6, 2.7), (end * 15, -2, 2.7)])), BRASS, 1)
    part(img, limb(at([(-9, -3, 2.8), (9, -3, 2.8)])), LEATHER, 2)


def staff(img):
    at = lambda points: held(points, UPRIGHT)
    haft(img, -61, 55, 2.2, UPRIGHT)
    part(img, limb(at([(-62, 0, 2.6), (-58, 0, 2.6)])), GREY, 1)
    # A crystal standing free in a root's fork.
    crystal = [(53, 0), (60, -5.4), (67, -5.8), (79, 0), (67, 5.8), (60, 5.4)]
    part(img, poly(at(crystal)), GREY, 2, True)
    for facet, tone in (([0, 1, 2], 1), ([2, 3], 0), ([3, 4], 2), ([4, 5, 0], 3)):
        put(img, poly(at([crystal[i] for i in facet] + [(64, 1)])), GREY[tone])
    put(img, line(at([(55, 0), (64, 1)])), GREY[0])
    for side in (-1, 1):
        part(img, limb(at([(49, side * 1.5, 2.4), (53, side * 6, 2.4), (59, side * 8.8, 1.9), (65, side * 9, 1.3), (69, side * 7.6, 0.8)])), WOOD, 2, True)
    part(img, limb(at([(46, 0, 3), (50, 0, 3)])), GREY, 1)
    part(img, limb(at([(30, 1, 1.6), (34, 5, 1.6), (39, 7, 0.9)])), WOOD, 1)


def wand(img):
    part(img, limb(held([(-14, 0, 2.6), (0, 0, 2.2), (26, 0, 1.6)])), WOOD, 2, True)
    part(img, disc(*held([(-15, 0)])[0], 2.8), BRASS, 1, True)
    part(img, limb(held([(24, 0, 2.6), (26, 0, 2.6)])), BRASS, 1, True)
    x, y = held([(38, 0)])[0]
    ray = lambda turn, r: (x + r * math.sin(math.radians(turn - LEAN)), y - r * math.cos(math.radians(turn - LEAN)))
    tips = [ray(i * 36, 12.5 if i % 2 == 0 else 5.6) for i in range(10)]
    star = poly(tips)
    part(img, star, GREY, 2, True)
    for i in range(10):  # five points, each with a lit side and a dark one
        put(img, AND(star, poly([(x, y), tips[i], tips[(i + 1) % 10]])), GREY[(1, 2, 2, 3, 2, 2, 1, 1, 0, 0)[i]])
    put(img, disc(x, y, 2), GREY[0])
    for a, b, r in ((50, -14, 2), (30, -15, 1), (54, 9, 1), (24, 12, 1)):
        star4(img, *map(round, held([(a, b)])[0]), GREY[0], r)
        dot(img, *map(round, held([(a, b)])[0]), GREY[1])


# Shields, on the free arm; what isn't pure grey keeps its own colour.
def riveted(img, points):
    for x, y in points:
        put(img, disc(x, y, 1.3), GREY[3])
        dot(img, x, y, GREY[0])


def board_of(img, shape, rim=3):
    """A rim lit round, a face in it; returns the face."""
    part(img, shape, [GREY[0], GREY[0], GREY[1], GREY[2]], 2, True)
    inner = shrink(shape, rim)
    put(img, SUB(grow(inner), inner), INK)
    cel(img, inner, [GREY[0], GREY[1], GREY[2], GREY[3]], 4)
    put(img, inner, GREY[1])
    put(img, AND(SUB(inner, shift(inner, 3, 2)), inner), GREY[0])
    return inner


def kite(img):
    face_ = board_of(img, blob([(23, 38), (41, 33), (59, 38), (61, 58), (55, 75), (41, 87), (27, 75), (21, 58)]))
    half = AND(face_, poly([(41, 20), (80, 20), (80, 100), (41, 100)]))
    put(img, half, GREY[2])
    put(img, SUB(half, shift(half, -3, -2)), GREY[3])
    put(img, AND(line([(41, 30), (41, 90)]), face_), INK)
    riveted(img, [(41, 35), (25, 41), (57, 41), (23, 58), (59, 58), (29, 74), (53, 74), (41, 85)])
    letter(img, 41, 58)


def tower(img):
    face_ = board_of(img, poly(spline([(21, 34), (31, 30), (41, 29), (51, 30), (61, 34)], 6) + spline([(62, 60), (60, 82), (52, 88), (41, 91), (30, 88), (22, 82), (20, 60)], 6)))
    put(img, SUB(face_, shift(face_, -4, -3)), GREY[2])
    for x in (31, 51):
        put(img, AND(line([(x, 28), (x, 92)]), face_), GREY[3])
        put(img, AND(line([(x + 1, 28), (x + 1, 92)]), face_), GREY[0])
    for y in (42, 74):  # two iron bands
        belt_ = AND(poly([(18, y), (64, y), (64, y + 5), (18, y + 5)]), face_)
        put(img, AND(grow(belt_), face_), INK)
        cel(img, belt_, GREY, 2)
        riveted(img, [(27, y + 2), (41, y + 2), (55, y + 2)])
    letter(img, 41, 59)


def buckler(img):
    round_ = disc(45, 47, 18)
    face_ = board_of(img, round_)
    put(img, SUB(face_, shift(face_, -4, -4)), GREY[2])
    for x in (36, 42, 49, 55):  # planks
        put(img, AND(line([(x, 25), (x, 70)]), face_), GREY[3])
        put(img, AND(line([(x + 1, 25), (x + 1, 70)]), face_), GREY[0])
    riveted(img, [(45 + 16 * math.cos(math.radians(a)), 47 + 16 * math.sin(math.radians(a))) for a in range(22, 382, 45)])
    part(img, disc(45, 47, 7), WAX, 2, True)
    ring_ = SUB(disc(45, 47, 4.6), disc(45, 47, 3.6))
    put(img, ring_, WAX[2])
    draw(img, [(42, 45), (45, 48), (48, 45)], WAX[3])


def orb(img):
    """A ball of cold light, in the hand; a storm the size of a plum in it."""
    ball = disc(47, 26, 12)
    part(img, ball, GREY, 4, True)
    put(img, SUB(shrink(ball), disc(44, 23, 11)), GREY[3])
    put(img, AND(disc(43, 22, 9), ball), GREY[0])
    for a in ([(38, 29), (43, 33), (50, 32), (55, 26), (53, 20), (47, 19), (43, 23), (46, 27), (50, 25)],):
        put(img, AND(grow(line(a)), ball), GREY[2])
        put(img, AND(line(a), ball), GREY[0])


def orb_mark(img):
    white = ramp("fffef8")[0]
    put(img, limb([(40, 22, 1), (43, 18, 1.5), (47, 16, 0.8)]), white)
    dot(img, 40, 26, white)
    for x, y, r in ((61, 13, 2), (33, 11, 1), (64, 27, 1), (31, 31, 1)):
        star4(img, x, y, white, r)


CLOAK = [(-20, 24), (-34, 44), (-43, 70), (-47, 89), (-28, 84), (-8, 90), (10, 84), (30, 93), (48, 85), (64, 92), (79, 80), (72, 63), (58, 45), (40, 30), (22, 24)]
MAIL = blank()
MAIL.putdata([255 if y % 2 == 0 and (x + y // 2 * 2) % 4 == 0 else 0 for y in range(H) for x in range(W)])


def cloak(img, tones, torn=False):
    """Thrown back on the wind."""
    m = blob(CLOAK)
    if torn:
        for x, y, w, h in ((-37, 91, 4, 14), (-22, 91, 3, 9), (0, 93, 4, 12), (18, 94, 3, 13), (37, 95, 4, 17), (56, 94, 4, 13), (70, 93, 3, 13)):
            m = SUB(m, poly([(x - w, y), (x + w, y), (x + 1, y - h)]))
    part(img, m, tones, 5, True)
    hatch(img, AND(SUB(m, shift(m, -10, -5)), shrink(m)), tones[3])
    for a in ([(26, 34), (38, 58), (42, 80)], [(32, 36), (48, 60), (55, 80)], [(-26, 44), (-31, 66), (-28, 80)], [(18, 60), (24, 76), (25, 86)], [(44, 38), (60, 58), (68, 82)]):
        put(img, AND(line(a), m), tones[3])
        put(img, AND(shift(line(a, 5, 9), -1, 0), m), tones[0])
    return m


def tail(img, tones):
    """A scarf's end on the wind, where no cloak flies."""
    part(img, OR(limb([(14, 29, 4), (26, 25, 4.4), (38, 15, 4.6), (49, 14, 3.6), (57, 7, 1.4)]), limb([(38, 16, 3), (50, 18, 2.6), (59, 14, 1)])), tones, 3, True)
    draw(img, [(24, 28), (38, 17), (52, 13)], tones[3])


def sleeves(body, arm, tones, mail=False):
    for img, pts in ((body, OFF), (arm, RAISED)):
        m = limb(pts)
        part(img, m, tones, 3, True)
        if mail:
            put(img, AND(MAIL, shrink(m)), tones[3])


def pauldron(img, side, tones, rim, lames=1):
    """A shoulder's plate, or several one over the other."""
    turn = (lambda p: p) if side > 0 else flip
    for i in range(lames, 0, -1):
        k = 4 * (i - 1)
        plate = blob(turn([(14, 26 + k), (26, 23 + k), (38 + k * 0.5, 30 + k), (38 + k * 0.4, 41 + k), (26, 44 + k), (17, 38 + k)]))
        part(img, plate, tones, 4, i == lames)
        inner = shrink(plate)
        put(img, SUB(inner, shift(inner, 0, -2)), rim[1])
        put(img, SUB(SUB(inner, shift(inner, 0, -2)), poly([(-60, 0), (side * 27, 0), (side * 27, 80), (-60, 80)])), rim[2])
    return plate


def mantle(img, side, tones, points=True):
    """A hood's cape over one shoulder, its edge cut in points."""
    turn = (lambda p: p) if side > 0 else flip
    edge = [(10, 40), (14, 46), (18, 41), (23, 48), (27, 42), (33, 47), (35, 39), (39, 40)] if points else [(12, 42), (20, 45), (28, 46), (36, 43)]
    m = poly(spline(turn([(37, 34), (30, 27), (20, 24), (8, 27), (8, 36)]), 6) + turn(edge))
    part(img, m, tones, 3, True)
    put(img, AND(line(turn([(x, y - 3) for x, y in edge])), shrink(m)), tones[3 if points else 0])
    draw(img, turn([(24, 28), (26, 36)]), tones[3])


def jerkin(leather, cloth, wool, shirt=ramp("f2e6c8 d6c299 a98f64 7a6440"), long=True, torn=False, points=True, touch=None):
    """A laced jerkin; a cloak and its cape, or shoulder pads without one."""
    wind, back, body, arm = canvas(), canvas(), canvas(), canvas()
    if long:
        cloak(wind, cloth, torn)
    else:
        tail(wind, wool)
    legs(back, CLOTH if leather is not cloth else ramp("a98a5c 7d6240 574229 392a19"))
    sleeves(body, arm, shirt)
    for img, pts in ((arm, [(-36, 48, 7), (-43, 43, 6.6)]), (body, [(35, 52, 7), (40, 50, 6.4)])):
        part(img, limb(pts), leather, 2)  # bracers
    chest = blob([(-21, 29), (-24, 42), (-19, 56), (-24, 70), (-13, 75), (-3, 72), (0, 70), (3, 72), (13, 75), (24, 70), (19, 56), (24, 42), (21, 29), (0, 25)])
    part(body, chest, leather, 5, True)
    inside = shrink(chest)
    for x in (-13, 13):
        put(body, AND(line([(x, 64), (x * 1.1, 75)]), inside), leather[3])
    put(body, AND(line([(-23, 67), (-12, 71), (0, 67), (12, 71), (23, 67)], 2, 2), inside), leather[0])
    draw(body, [(0, 34), (0, 72)], leather[3])
    for y in range(38, 54, 4):
        draw(body, [(-2, y), (3, y + 2)], PAGE[1])
        dot(body, -3, y, leather[3])
        dot(body, 4, y + 2, leather[3])
    if not long:
        for x, y in ((-15, 42), (-9, 46), (-15, 50), (10, 42), (16, 46), (10, 50), (-17, 68), (17, 68), (7, 68), (-7, 68)):
            stud(body, x, y)
    belt(body, STRAP if leather is not STRAP else LEATHER)
    for img, side in ((body, 1), (arm, -1)):
        if long:
            mantle(img, side, cloth, points)
        else:
            pauldron(img, side, leather, BRASS)
            for x, y in ((22, 31), (28, 29), (32, 34)):
                stud(img, side * x, y)
    scarf(body, wool)
    if touch:
        touch(wind, body, arm)
    return wind, back, body, arm


def clasp(img, x, y, tones=BRASS, r=3):
    part(img, disc(x, y, r), tones, 1)


def touch_ranger(wind, body, arm):
    leaf = blob([(12, 34), (17, 30), (24, 31), (20, 37), (14, 38)])
    part(body, leaf, ramp("d6e59a 9cbf58 64893a 3e5a25"), 2)
    draw(body, [(13, 37), (21, 32)], INK)


def touch_traveler(wind, body, arm):
    clasp(body, 14, 37)
    patch = poly([(56, 66), (65, 64), (67, 73), (58, 75)])
    put(wind, patch, LEATHER[1])
    put(wind, SUB(grow(patch), patch), LEATHER[3])
    for x, y in ((56, 63), (61, 62), (68, 68), (63, 76), (54, 70)):
        dot(wind, x, y, PAGE[1])


def touch_shadow(wind, body, arm):
    clasp(body, 14, 37, ramp("e9d6ff b48af0 7a4fc0 4b2c80"))
    for x, y in ((50, 60), (62, 72), (34, 78), (-36, 76)):
        flake(wind, x, y, ramp("7d6c99")[0]) if (x + y) % 3 == 0 else dot(wind, x, y, ramp("a78bd0")[0])


def oilcoat(tones, wool):
    """Waxed sailcloth, buttoned twice over, to the knees."""
    wind, back, body, arm = canvas(), canvas(), canvas(), canvas()
    tail(wind, wool)
    tails = blob([(-18, 54), (-28, 74), (-30, 84), (-14, 87), (0, 82), (14, 87), (32, 84), (29, 74), (18, 54)])
    part(back, tails, [tones[2], tones[2], tones[3], tones[3]], 4, True)
    legs(back, ramp("8d8a86 5f5c5c 423f42 2a282c"))
    sleeves(body, arm, tones)
    for img, pts in ((arm, [(-41, 45, 7.4), (-43, 43, 7.2)]), (body, [(37, 51, 7.4), (39, 50, 7)])):
        part(img, limb(pts), [tones[0], tones[0], tones[1], tones[2]], 2)
    coat = blob([(-22, 29), (-25, 42), (-20, 56), (-27, 72), (-29, 81), (-14, 84), (-3, 80), (2, 64), (7, 80), (17, 84), (30, 81), (27, 72), (20, 56), (25, 42), (22, 29), (0, 25)])
    part(body, coat, tones, 5, True)
    inside = shrink(coat)
    put(body, AND(line([(-27, 78), (-14, 81), (-4, 77)], 2, 2), inside), PAGE[1])
    put(body, AND(line([(8, 77), (17, 81), (28, 78)], 2, 2), inside), PAGE[1])
    draw(body, [(4, 34), (4, 56)], tones[3])
    draw(body, [(3, 34), (3, 56)], tones[0])
    for y in (41, 48, 68):
        for x in (-6, 12):
            part(body, disc(x, y, 1.8), BRASS, 1)
    belt(body, ramp("8d6a44 5f4429 412d1a 2b1d10"))
    for img, side in ((body, 1), (arm, -1)):
        mantle(img, side, tones, False)
    # A wide collar, turned down.
    for side in (-1, 1):
        part(body, poly([(side * 3, 33), (side * 20, 28), (side * 19, 38), (side * 8, 45)]), [tones[0], tones[0], tones[1], tones[2]], 2)
    scarf(body, wool)
    return wind, back, body, arm


def star4(img, x, y, color, r=2):
    for d in range(-r, r + 1):
        dot(img, x + d, y, color)
        dot(img, x, y + d, color)


def robe(tones, trim, sash, wool, touch, fur=False):
    """To the ground, wide sleeves, a band down the front."""
    wind, back, body, arm = canvas(), canvas(), canvas(), canvas()
    behind = blob([(-22, 30), (-32, 64), (-37, 85), (-18, 90), (0, 87), (18, 90), (39, 85), (33, 64), (22, 30)])
    part(back, behind, [tones[2], tones[2], tones[3], tones[3]], 4, True)
    for img, turn, pts, mouth in (
            (arm, None, [(-17, 29), (-28, 31), (-37, 36), (-49, 40), (-51, 49), (-46, 62), (-38, 66), (-30, 59), (-22, 50), (-16, 44)], [(-50, 42), (-41, 44), (-36, 54), (-38, 64), (-46, 60)]),
            (body, None, [(17, 29), (26, 34), (32, 43), (43, 48), (49, 55), (46, 67), (38, 74), (30, 68), (22, 54), (16, 44)], [(47, 56), (40, 54), (35, 62), (38, 72), (45, 66)])):
        m = blob(pts)
        part(img, m, tones, 4, True)
        cuff = AND(m, grow(blob(mouth), 3))
        part(img, cuff, trim, 2)
        part(img, blob(mouth), [tones[2], tones[3], tones[3], tones[3]], 2)
        a = [(-30, 38), (-36, 46), (-37, 52)] if img is arm else [(27, 42), (30, 52), (32, 60)]
        put(img, AND(line(a), m), tones[3])
        part(img, limb([(-39, 53, 4.4), (-45, 42, 4.6)] if img is arm else [(38, 60, 4.4), (44, 51, 4.6)]), wool, 2)
    gown = blob([(-20, 28), (-23, 43), (-18, 56), (-25, 70), (-32, 85), (-16, 89), (0, 86), (16, 89), (33, 85), (26, 70), (18, 56), (23, 43), (20, 28), (0, 25)])
    part(body, gown, tones, 5, True)
    inside = shrink(gown)
    for a in ([(-14, 62), (-20, 74), (-22, 85)], [(14, 62), (20, 74), (22, 85)], [(-10, 64), (-12, 86)], [(11, 64), (13, 86)], [(-19, 38), (-15, 46)], [(19, 38), (15, 46)]):
        put(body, AND(line(a), inside), tones[3])
        put(body, AND(shift(line(a, 6, 5), -1, 0), inside), tones[0])
    hem = AND(gown, SUB(gown, shift(gown, 0, -5)))
    put(body, AND(grow(hem), inside), INK)
    cel(body, AND(hem, inside), trim, 2)
    band = AND(poly([(-5, 28), (5, 28), (6, 60), (8, 92), (-8, 92), (-6, 60)]), inside)
    part(body, band, trim, 2)
    part(body, AND(poly([(-3, 28), (3, 28), (4, 60), (5.5, 92), (-5.5, 92), (-4, 60)]), inside), [tones[0], tones[1], tones[1], tones[2]], 2)
    part(body, poly([(-19, 54), (0, 57), (19, 54), (20, 60), (0, 63), (-20, 60)]), sash, 2)
    part(body, poly([(2, 61), (8, 60), (12, 76), (8, 79), (5, 75)]), sash, 2)
    part(body, poly([(-1, 61), (4, 61), (3, 73), (-1, 75), (-4, 71)]), sash, 2)
    clasp(body, 1, 59, BRASS, 3)
    if fur:
        for img, side in ((body, 1), (arm, -1)):
            m = blank()
            for x, y, r in ((13, 34, 5), (19, 30, 5), (26, 30, 5.4), (32, 34, 5), (34, 40, 4.4), (28, 38, 5), (20, 38, 5)):
                m = OR(m, disc(side * x, y, r))
            part(img, m, ramp("ffffff f1f4f6 c9d6e2 93a9c0"), 3, True)
            for x, y in ((17, 33), (24, 32), (30, 36), (24, 39), (18, 39)):
                draw(img, [(side * x, y), (side * (x + 2), y + 2)], ramp("a9bccf")[0])
    else:
        for img, side in ((body, 1), (arm, -1)):
            turn = (lambda p: p) if side > 0 else flip
            cape = poly(spline(turn([(37, 38), (32, 29), (20, 24), (6, 28), (4, 38)]), 6) + turn([(14, 45), (27, 46)]))
            part(img, cape, trim, 3, True)
            part(img, poly(spline(turn([(33, 36), (29, 30), (19, 26), (6, 28), (5, 35)]), 6) + turn([(14, 41), (26, 42)])), tones, 3)
    scarf(body, wool)
    touch(wind, body, arm)
    return wind, back, body, arm


def touch_stars(wind, body, arm):
    gold = BRASS[0]
    for x, y in ((-24, 80), (24, 79), (15, 69), (-16, 72)):
        star4(body, x, y, gold, 1)
    moon = SUB(disc(0, 44, 4), disc(2, 43, 3.6))
    put(body, moon, gold)
    star4(body, 0, 73, gold, 2)
    for img, x, y in ((body, 24, 35), (arm, -24, 35), (arm, -29, 47), (body, 27, 50)):
        star4(img, x, y, gold, 1)


def touch_frost(wind, body, arm):
    blue = ramp("5a87c4")[0]
    for x, y in ((-23, 77), (24, 76), (0, 44), (0, 74)):
        flake(body, x, y, blue)
    for x, y in ((-14, 71), (15, 69), (-17, 47), (17, 48)):
        star4(body, x, y, blue, 1)
    flake(arm, -29, 48, blue)


def touch_silk(wind, body, arm):
    silver = ramp("fffdff")[0]
    for a in ([(-29, 81), (-24, 78), (-19, 81), (-14, 78), (-9, 81)], [(10, 81), (15, 78), (20, 81), (25, 78), (30, 81)]):
        draw(body, a, silver)
    for y in (40, 48, 69, 77):
        star4(body, 0, y, silver, 1)
    clasp(body, 12, 37, ramp("ffffff dfe3ee a9b0c6 6f7690"))


def touch_nobody(wind, body, arm):
    """There's a spoon in the pocket."""
    spoon = OR(limb([(17, 73, 1), (19, 66, 1)]), disc(20, 62, 3, 3.6))
    part(body, spoon, STEEL, 2)
    pocket = poly([(10, 70), (23, 69), (24, 79), (12, 81)])
    part(body, pocket, ramp("3fbfa9 17806f 0e5750 083a37"), 2)
    draw(body, [(12, 73), (23, 72)], BRASS[1], 2, 1)
    clasp(body, 0, 41)


def hauberk(cloth, wool, badge, cape=None):
    """Mail to the knees, a surcoat over it."""
    wind, back, body, arm = canvas(), canvas(), canvas(), canvas()
    if cape:
        cloak(wind, cape)
    else:
        tail(wind, wool)
    legs(back, ramp("9a9488 6f695f 4c4742 302c2a"))
    sleeves(body, arm, IRON, True)
    for img, x, y in ((arm, -36, 49), (body, 32, 52)):
        part(img, disc(x, y, 5), IRON, 2)
        stud(img, x, y)
    m = blob([(-23, 29), (-25, 42), (-20, 57), (-26, 74), (-13, 78), (0, 76), (13, 78), (26, 74), (20, 57), (25, 42), (23, 29), (0, 25)])
    part(body, m, IRON, 5, True)
    put(body, AND(MAIL, shrink(m)), IRON[3])
    coat = poly(spline([(-12, 26), (-15, 42), (-13, 57), (-17, 72)], 6) + [(-17, 80), (-9, 77), (0, 82), (9, 77), (17, 80)] + spline([(17, 72), (13, 57), (15, 42), (12, 26)], 6))
    part(body, coat, cloth, 4)
    for a in ([(-9, 64), (-12, 77)], [(9, 64), (12, 77)], [(0, 65), (0, 80)]):
        draw(body, a, cloth[3])
    draw(body, [(-15, 77), (-9, 74), (0, 79), (9, 74), (15, 77)], cloth[0])
    badge(body)
    belt(body)
    for img, side in ((body, 1), (arm, -1)):
        pauldron(img, side, IRON, cloth)
        stud(img, side * 27, 32)
    scarf(body, wool)
    return wind, back, body, arm


def badge_tower(img):
    part(img, OR(poly([(-3, 69), (3, 69), (3, 76), (-3, 76)]), poly([(-4, 67), (4, 67), (4, 70), (-4, 70)])), PAGE, 1)
    for x in (-2, 2):
        dot(img, x, 67, INK)
    put(img, poly([(-1, 74), (1, 74), (1, 76), (-1, 76)]), INK)


def badge_resigned(img):
    """The letter that ended a career, pinned to the chest."""
    part(img, poly([(-1, 41), (12, 39), (13, 51), (0, 53)]), PAGE, 1)
    for y in (43, 46, 49):
        draw(img, [(2, y), (10 - (y == 49) * 4, y - 1)], PAGE[3])
    put(img, disc(5, 40, 1.4), WAX[1])


def plate(tones, rim, cape, touch, scales=False, torn=False):
    """The mock-up's: plate over a mail skirt, a cloak behind."""
    wind, back, body, arm = canvas(), canvas(), canvas(), canvas()
    cloak(wind, cape, torn)
    legs(back, tones if scales else ramp("9a9488 6f695f 4c4742 302c2a"))
    sleeves(body, arm, tones)
    for img, x, y in ((arm, -36, 49), (body, 32, 52)):
        part(img, disc(x, y, 5), tones, 2)
        stud(img, x, y, rim)
    skirt = blob([(-19, 54), (-25, 71), (-14, 76), (0, 74), (14, 76), (25, 71), (19, 54), (0, 50)])
    part(body, skirt, tones, 4)
    put(body, AND(scaled(-30, 30, 56, 78) if scales else MAIL, shrink(skirt)), tones[3])
    chest = blob([(-24, 30), (-25, 44), (-18, 57), (0, 60), (18, 57), (25, 44), (24, 30), (0, 25)])
    part(body, chest, tones, 5, True)
    if scales:
        put(body, AND(scaled(-30, 30, 30, 60), shrink(chest)), tones[3])
        put(body, AND(shift(scaled(-30, 30, 30, 60), 0, 1), AND(shrink(chest), disc(-14, 38, 9))), tones[0])
    else:
        draw(body, [(0, 28), (1, 44), (0, 58)], tones[3])
        draw(body, [(1, 28), (2, 44), (1, 58)], tones[0])
        draw(body, [(-20, 48), (-10, 53), (0, 54), (10, 53), (20, 48)], tones[3])
        draw(body, [(-19, 49), (-10, 54), (0, 55), (10, 54), (19, 49)], tones[0])
    belt(body)
    scarf(body, cape)
    for img, side in ((body, 1), (arm, -1)):
        shell = pauldron(img, side, tones, rim)
        if scales:
            put(img, AND(scaled(-45, 45, 26, 41), shrink(shell, 2)), tones[3])
        put(img, disc(side * 27, 32, 1.6), rim[0])
    touch(wind, body, arm)
    return wind, back, body, arm


def touch_none(wind, body, arm):
    pass


def touch_gilded(wind, body, arm):
    """The city's crest on the breast."""
    blue = ramp("dfe8ff 7f9cf5 3d5cd0 283d94")
    part(body, poly([(6, 40), (17, 39), (17, 46), (12, 52), (6, 47)]), [blue[1], blue[2], blue[3], blue[3]], 1)
    star4(body, 12, 45, BRASS[0], 2)
    draw(body, [(-19, 38), (-14, 36), (-12, 40), (-16, 43)], BRASS[2])
    for img, side in ((body, 1), (arm, -1)):
        part(img, poly([(side * 27, 28), (side * 30, 32), (side * 27, 36), (side * 24, 32)]), blue, 1)


def touch_ember(wind, body, arm):
    hot, glow = ramp("ffe28a ff9a34 c8501c 7c2c10")[:2]
    for a in ([(-17, 38), (-12, 41), (-13, 46), (-8, 50)], [(-12, 41), (-7, 38)], [(12, 50), (16, 45), (14, 41), (19, 37)]):
        draw(body, a, glow)
    for x, y in ((-12, 41), (14, 41), (-13, 46)):
        dot(body, x, y, hot)
    draw(arm, [(-32, 29), (-28, 34), (-31, 38)], glow)
    draw(body, [(31, 28), (28, 33), (33, 38)], glow)
    for x, y in ((-36, 78), (-22, 82), (20, 82), (41, 78), (58, 80), (69, 76), (50, 70)):
        dot(wind, x, y, glow)
        dot(wind, x + 1, y - 1, hot)


def guard(tones, cape, badge, rim=BRASS):
    """Everything twice as thick: three lames a shoulder, faulds, a tabard."""
    wind, back, body, arm = canvas(), canvas(), canvas(), canvas()
    cloak(wind, cape)
    legs(back, tones)
    for side in (-1, 1):  # knees
        part(back, disc(side * 11, 75, 6.4, 5), tones, 2)
        stud(back, side * 11, 75, rim)
    sleeves(body, arm, tones)
    for img, pts in ((arm, [(-35, 49, 7.6), (-42, 44, 7.2)]), (body, [(34, 53, 7.6), (40, 50, 7)])):
        part(img, limb(pts), tones, 3, True)
    for i, (y, w) in enumerate(((70, 27), (64, 25), (58, 23))):
        part(body, poly([(-w + 2, y - 7), (w - 2, y - 7), (w, y + 5), (w * 0.5, y + 7), (0, y + 6), (-w * 0.5, y + 7), (-w, y + 5)]), tones, 3, i == 0)
    chest = blob([(-26, 30), (-28, 44), (-21, 58), (0, 62), (21, 58), (28, 44), (26, 30), (0, 24)])
    part(body, chest, tones, 5, True)
    tabard = poly(spline([(-10, 27), (-12, 42), (-11, 58), (-13, 72)], 6) + [(-13, 82), (0, 88), (13, 82)] + spline([(13, 72), (11, 58), (12, 42), (10, 27)], 6))
    part(body, tabard, cape, 3)
    put(body, AND(SUB(shrink(tabard), shrink(tabard, 2)), poly([(-30, 40), (30, 40), (30, 95), (-30, 95)])), rim[1])
    badge(body)
    belt(body)
    part(body, blob([(-19, 24), (-20, 31), (-8, 36), (8, 36), (20, 31), (19, 24), (0, 27)]), tones, 3)
    draw(body, [(-18, 30), (-8, 34), (8, 34), (18, 30)], rim[1])
    for img, side in ((body, 1), (arm, -1)):
        pauldron(img, side, tones, rim, 3)
        stud(img, side * 27, 32, rim)
    return wind, back, body, arm


def badge_rune(img):
    glow = ramp("f7f0ff a47bef")
    for x, y, marks in ((6, 45, [((-2, -3), (-2, 4)), ((2, -3), (2, 4)), ((-2, -1), (2, 2))]), (0, 74, [((-2, -6), (-2, 7)), ((-2, -2), (4, -7)), ((-2, 3), (4, -2))])):
        rune = blank()
        for (a, b), (c, d) in marks:
            m = line([(x + a, y + b), (x + c, y + d)])
            rune = OR(rune, m)
        put(img, grow(rune), glow[1])
        put(img, rune, glow[0])


def badge_lantern(img):
    """Greyhold's lamp."""
    part(img, poly([(-4, 70), (4, 70), (5, 79), (-5, 79)]), ramp("fffbe0 ffe28a f0b040 b4742a"), 2)
    for a in ([(-4, 69), (4, 69)], [(-5, 80), (5, 80)], [(0, 70), (0, 79)], [(-2, 67), (0, 66), (2, 67)]):
        draw(img, a, INK)


def badge_crown(img):
    """The crown's own, and a star over it for good marks."""
    part(img, poly([(-6, 67), (-3, 72), (0, 65), (3, 72), (6, 67), (5, 78), (-5, 78)]), BRASS, 2)
    draw(img, [(-4, 76), (4, 76)], BRASS[3])
    dot(img, 0, 73, WAX[0])
    star4(img, 8, 46, BRASS[0], 2)


WEAPONS = {"sword": sword, "axe": axe, "hammer": hammer, "dagger": dagger, "bow": bow, "staff": staff, "wand": wand}
SHIELDS = {"buckler": buckler, "kite": kite, "tower": tower}
HEADS = {
    "Human-Worker-Red": (head_plain,),
    "Archer-Leather": (head_cap, ramp("cf9552 9a6231 6d4122 482812")),
    "Guard-Iron": (head_guard, IRON, ramp("d59a50 9a6428 6a4218 432809"), None),
    "Warrior-Wyrm": (head_horned, ramp("8fe0ae 3f9e6c 24704a 154a33"), ramp("c8f7dc 6fd6a4 3c9f78 226650"), ramp("fff0b8 e8b95c b57a34 7c4c1e"), (18, 36, 26), True),
    "Archer-Greymaw": (head_wolf, ramp("c9cad0 8d8f9a 62646f 42434d")),
    "Archer-Oilskin": (head_oilskin, ramp("7fb4de 3a72ae 275086 18315a")),
    "Warrior-Blackiron": (head_horned, ramp("9097a8 5b6071 3f4351 292c37"), ramp("b0b6c4 787e90 535868 363a47"), ramp("f2a05a b8531c 7c3210 4a1c08"), (20, 18, 24), False, ramp("ffe28a ff9a34")),
    "Guard-Warden": (head_guard, ramp("dbe6f2 95a8c0 667a96 445470"), ramp("7fd0d4 3a929c 22656f 12424b"), ramp("c9fff6 4fc4c4 2a868e 175660")),
    "Mage-Frost": (head_wizard, ramp("ffffff d5e8f7 a3c2de 7496ba"), ramp("8fb8e6 5a87c4 3d629c 27436f")),
    "Archer-Brakeman": (head_brakeman, ramp("f8786a d63a30 9c1f22 681216")),
    "Archer-Purple": (head_nightcap, ramp("b26fd0 7d3ba0 56256f 35144a")),
}
TEAL, CRIMSON, VIOLET = ramp("74c6ce 2c8590 1b5b66 113c45"), ramp("e0566a ae2438 781626 4c0d18"), ramp("a98af0 6a45c0 472c88 2c1a58")
BODIES = {
    "Human-Worker-Red": (tunic,),
    "Archer-Leather": (jerkin, ramp("cf9552 9a6231 6d4122 482812"), LEATHER, RED, ramp("e6d7a8 c0aa72 93794a 655131"), False),
    "Archer-Traveler": (jerkin, STRAP, ramp("ffdc90 e2a54a ab712d 70461a"), ramp("a9cbb0 5f9478 3f6a56 28483b"), ramp("f2e6c8 d6c299 a98f64 7a6440"), True, False, False, touch_traveler),
    "Archer-Shadow": (jerkin, ramp("6f6685 443c54 2d2739 1c1825"), ramp("7d6c99 4a3d60 322842 1e172b"), ramp("a78bd0 7556a3 4f3874 33234d"), ramp("5f5770 3d374b 2a2535 1a1722"), True, True, True, touch_shadow),
    "Archer-Oilskin": (oilcoat, ramp("7fb4de 3a72ae 275086 18315a"), OCHRE),
    "Archer-Ranger": (jerkin, ramp("bd9258 896338 5f4224 3e2a15"), ramp("9cbd72 587f45 3a5a31 243b21"), ramp("f0a05a c8662c 8f431b 5c2a10"), ramp("e3dcb4 bdb586 8f885c 635e3d"), True, False, True, touch_ranger),
    "Mage-Midnight": (robe, ramp("7d9cf0 3a55b8 28408c 182655"), BRASS, BRASS, ramp("5a76d6 2c4297 1f2f6e 141f4a"), touch_stars),
    "Mage-Frost": (robe, ramp("ffffff d5e8f7 a3c2de 7496ba"), ramp("8fb8e6 5a87c4 3d629c 27436f"), ramp("8fb8e6 5a87c4 3d629c 27436f"), ramp("8fb8e6 5a87c4 3d629c 27436f"), touch_frost, True),
    "Mage-Silk": (robe, ramp("ece7fb b9aee0 8d80bc 60558a"), ramp("ffffff dfe3ee a9b0c6 6f7690"), ramp("9d8cd0 6d5ba6 4c3e7c 322853"), ramp("9d8cd0 6d5ba6 4c3e7c 322853"), touch_silk),
    "Mage-Cyan": (robe, ramp("6fe0cc 1f9e8a 136c62 0b4642"), ramp("c9a86a 94703c 654823 422d14"), STRAP, ramp("3fbfa9 17806f 0e5750 083a37"), touch_nobody),
    "Soldier-Iron": (hauberk, ramp("9aa0b4 626880 454a60 2d3142"), RED, badge_tower),
    "Soldier-Blue": (hauberk, TEAL, OCHRE, badge_resigned, ramp("5aaab2 236e78 174b55 0e3139")),
    "Warrior-Scaled": (plate, ramp("8fe0ae 3f9e6c 24704a 154a33"), ramp("f3c79a c98a55 8f5a32 5c371b"), ramp("e39a66 b4643a 7e4124 502614"), touch_none, True),
    "Warrior-Gilded": (plate, ramp("fff0b0 e3b84e a87f2a 6d4e17"), ramp("fffbe0 fff0b0 d9a441 8a6420"), ramp("7f9cf5 3d5cd0 283d94 182559"), touch_gilded),
    "Warrior-Blackiron": (plate, ramp("9097a8 5b6071 3f4351 292c37"), ramp("ffc070 d8691c 8f3c10 552208"), ramp("b5502c 7a2c18 501b11 300f0a"), touch_ember, False, True),
    "Guard-Runic": (guard, ramp("c3c7de 8187a3 5a5f7b 3b3f56"), VIOLET, badge_rune, ramp("efe4ff c39bff 8a63d8 57389c")),
    "Guard-Warden": (guard, ramp("dbe6f2 95a8c0 667a96 445470"), TEAL, badge_lantern),
    "Guard-Knight": (guard, ramp("ffffff d6d4d3 a3a0a6 6c6976"), CRIMSON, badge_crown),
}


# The files.
def canvas():
    return Image.new("RGBA", (W, H), (0, 0, 0, 0))


def split(img):
    """What the item's colour dyes, and the rest."""
    dyed, rest = canvas(), canvas()
    px, d, r = img.load(), dyed.load(), rest.load()
    for y in range(H):
        for x in range(W):
            if px[x, y][3]:
                (d if px[x, y][:3] in GREY + ASH else r)[x, y] = px[x, y]
    return dyed, rest


def one(paint, *args):
    img = canvas()
    paint(img, *args)
    return img


def layers():
    out = {"blink": one(lids), "satchel": one(satchel), "shield/none_held": one(letter, 48, 31, -0.14),
           "shield/orb_held": one(orb), "shield/orb_mark": one(orb_mark),
           "hands/bare": one(hands, SKIN, False), "hands/glove": one(hands, GREY, True),
           "feet/plain": one(feet_plain), "feet/boot": one(feet_boot)}
    for name, paint in HEADS.items():
        out["head/" + name] = one(*paint)
    for name, (make, *looks) in BODIES.items():
        out.update(zip(["body/" + name + end for end in ("_wind", "_back", "", "_arm")], make(*looks)))
    for name, paint in WEAPONS.items():
        out["weapon/%s_metal" % name], out["weapon/%s_rest" % name] = split(one(paint))
    for name, paint in SHIELDS.items():
        out["shield/" + name], out["shield/%s_mark" % name] = split(one(paint))
    return {name: img for name, img in out.items() if img.getbbox()}


ABOUT = ("The hero of the Stats page (tools/doll_art.py). `order`: the layers from back to front, one that isn't in `at` "
         "isn't drawn; {head} and {body} are the file names of PunyArt's sheets, {weapon} the item's sprite, {shield} its "
         "shape, 'none' with nothing worn, {hands} bare or glove, {feet} plain or boot. `tint`: the slot whose item's "
         "tint, lightened by `lighten`, is the layer's modulate. `at`: a layer's top left corner on the 427x240 page. "
         "`leads`: where the lines of the page's notes end, by what is worn. Not in the order: 'blink', both eyes shut, "
         "for a moment over any head. The body's '_wind' layer is all that moves in the wind: cloak, or scarf's end.")
ORDER = [
    {"layer": "body/{body}_wind"},
    {"layer": "body/{body}_back"},
    {"layer": "feet/{feet}", "tint": "feet", "lighten": 0.22},
    {"layer": "body/{body}"},
    {"layer": "satchel"},
    {"layer": "weapon/{weapon}_rest"},
    {"layer": "weapon/{weapon}_metal", "tint": "weapon", "lighten": 0.18},
    {"layer": "body/{body}_arm"},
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
    attack = {n: nearest(art["weapon/%s_rest" % n], 40, 50) for n in WEAPONS}
    armour = {n: nearest(art["shield/%s_mark" % n], 176, 84) for n in SHIELDS}
    attack["none"], armour["none"] = nearest(art["hands/bare"], 40, 80), nearest(art["hands/bare"], 180, 100)
    armour["orb"] = nearest(art["shield/orb_held"], 176, 84)
    return {"attack": attack, "armour": armour, "load": nearest(art["satchel"], 58, 131)}


def undrawn(art):
    """The helmets and armours HeroDoll names that have no drawing here."""
    source = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../scripts/hero_doll.gd")
    if not os.path.exists(source):
        return []
    text = open(source, encoding="utf-8").read()
    table = lambda name: re.findall(r'"([A-Z][\w-]+)"', text.split("const %s := " % name)[1].split("\n}" if name != "PLAIN" else "\n")[0])
    wanted = ["head/" + n for n in table("HEADS") + table("PLAIN")] + ["body/" + n for n in table("BODIES") + table("PLAIN")]
    return [n for n in wanted if n not in art]


def main(folder):
    at, art = {}, layers()
    if undrawn(art):
        sys.exit("no drawing for " + ", ".join(undrawn(art)))
    for name, img in art.items():
        box = img.getbbox()
        path = os.path.join(folder, name + ".png")
        os.makedirs(os.path.dirname(path), exist_ok=True)
        img.crop(box).save(path)
        at[name] = list(box[:2])
    with open(os.path.join(folder, "doll.json"), "w") as out:
        json.dump({"about": ABOUT, "order": ORDER, "at": at, "leads": leads(art)}, out, indent=1)


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "assets/ui/book/doll")
