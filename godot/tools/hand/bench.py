"""The bench and the wall behind it (features/trades/bench_screen.gd): where what one knows how to make hangs, and where it is chosen.

python -B bench.py [folder]: draws it all again, in assets/world/: bench_wall.png (a length of the smithy's wall that follows
itself), bench_planks.png (the one at home), bench_top.png (the bench, from wall to edge), bench.png and .json (nails, posts, the grips, the baths, the small things).
python -B bench.py look OUT.png lays a screen of it together, as the game does."""
import json
import math
import os
import sys

from hands_forge import (CHALK, CHALKED, EMBER, LINE, OAK, STEEL, WALL, WORLD, Layer, Image, box, brush, edge, fill, grown, mix, near, noise, oval, pack, poly, rgb, rnd, shift)

LONG, HIGH = 430, 118                                                     # the wall's length before it comes round, and the bench's back edge
W, H = 427, 240
EDGE, UNDER = 213, 225                                                    # where the top turns down, and where it stops
HIDE = '8a5a48 6d4440 52333a 3c2632 2a1c2b'.split()
PAPER = 'fbf1d6 f1e0b8 dcc391 b89a68 8a6c4c'.split()
CHALKBOARD = '565b76 42465f 34374d 282a3d'.split()
BRASS = 'ffe9a0 f2c14e c98a34 8a5a2c 54362a'.split()


# ---- the wall --------------------------------------------------------------------

def laid(l, y0, y1, f, seed, high=(13, 18), wide=(22, 42)):
    """Laid stone that comes round after LONG: each course is as long as the wall, wherever its first stone begins."""
    y, j = y0, 0
    while y < y1:
        h = min(high[0] + int(rnd(j, 1, seed) * (high[1] - high[0] + 1)), y1 - y); x = start = int(rnd(j, 2, seed) * wide[1])
        if y1 - y - h < 7: h = y1 - y
        while x < start + LONG:
            w = wide[0] + int(rnd(x, j, seed) * (wide[1] - wide[0])); left = start + LONG - x
            if left - w < wide[0]: w = left if left <= wide[1] else left // 2
            own = (rnd(x, j, seed + 5) - .5) * 1.3
            s = box(x + 1, y + 1, w - 1, h - 1) - {(x + 1, y + 1), (x + w - 1, y + 1), (x + 1, y + h - 1), (x + w - 1, y + h - 1)}
            l.tone(s, WALL, lambda a, b: f(a, b) + own, .9, (9, 3), seed + j); l.runs(s, 3); l.tidy(s)
            l.tone(edge(s, -1, 0) | edge(s, 0, -1), WALL, lambda a, b: f(a, b) + own - .8); l.tone(edge(s, 0, 1) | edge(s, 1, 0), WALL, lambda a, b: f(a, b) + own + .9)
            x += w
        y += h; j += 1


def wall():
    l = Layer(LONG * 2, HIGH); l.put(box(0, 0, LONG * 2, HIGH), WALL[7])
    laid(l, 9, HIGH, lambda x, y: 4.7 + (y > 96) * .6 + (y < 18) * 1.2, 23)
    b = box(0, 0, LONG * 2, 10); l.put(b, OAK[4]); l.tone(b, OAK, lambda x, y: 3.1 + (y > 7) * 1.2, 1.5, (26, 2), 5); l.runs(b, 5)
    im = l.image().crop((0, 0, LONG, HIGH)); over = l.image().crop((LONG, 0, LONG * 2, HIGH)); d, o = im.load(), over.load(); dark = rgb(WALL[7]) + (255,)
    for y in range(10, HIGH):                                              # what runs past the end comes in at the beginning
        for x in range(LONG):
            if d[x, y] == dark and o[x, y] != dark: d[x, y] = o[x, y]
    for x in range(LONG):
        d[x, 9] = rgb(OAK[6]) + (255,); d[x, 10] = rgb(WALL[7]) + (255,)
        for k in range(10): d[x, k] = d[x if x > 24 else LONG - 1 - x, k] if k < 9 else d[x, k]
    return im


def planks():
    """The same wall at home, and wherever one doesn't work with fire: boards on end."""
    l = Layer(LONG, HIGH); l.put(box(0, 0, LONG, HIGH), OAK[6]); x = 0; i = 0
    while x < LONG:
        w = min(LONG - x, 17 + int(rnd(i, 3, 11) * 12)); w = LONG - x if LONG - x - w < 14 else w; m = box(x, 9, w - 1, HIGH - 9)
        l.tone(m, OAK, lambda a, b: 4.3 + (rnd(i, 1, 11) - .5) * .9 + (b < 18) * .7 + (b > 98) * .5, 1.3, (2, 22), 90 + i); l.runs(m, 5, True); l.tidy(m); l.put({q for q in m if q[0] == x}, OAK[4]); l.put({q for q in m if q[0] == x + w - 2}, OAK[6])
        for y in (24, 101): l.put({(x + w // 2, y)}, LINE); l.put({(x + w // 2, y - 1)}, OAK[2])
        x += w; i += 1
    b = box(0, 0, LONG, 9); l.tone(b, OAK, lambda a, c: 3.1 + (c > 6) * 1.2, 1.5, (26, 2), 5); l.runs(b, 5); l.put(box(0, 9, LONG, 1), OAK[6]); return l.image()


def post():
    """What one stretch of the wall ends on: a stud of the old frame, its pegs driven twice."""
    l = Layer(11, HIGH); m = box(1, 9, 9, HIGH - 9); l.ink(m, OAK[3], LINE); l.tone(m, OAK, lambda x, y: 2.7 + (x - 2) / 5 + (y > 100) * .6, 1.3, (2, 17), 31); l.runs(m, 4, True); l.put(edge(m, -1, 0), OAK[2]); l.put(edge(m, 1, 0), OAK[5])
    for y in (17, 21, 104): l.put(box(5, y, 2, 2), OAK[5]); l.put({(5, y)}, OAK[1])
    return l.image()


def nail():
    l = Layer(7, 7); l.stamp(0, 0, '''
.ooo...
oaabo..
oabco..
.obcoo.
..obbo.
..oobo.
...oo..''', {'o': LINE, 'a': STEEL[1], 'b': STEEL[3], 'c': STEEL[4]}); return l.image()


def shelf():
    """A plank on its two irons, for what stands and doesn't hang."""
    l = Layer(96, 11); m = box(1, 1, 94, 5); l.ink(m, OAK[2], LINE); l.tone(m, OAK, lambda x, y: 1.6 + (y > 2) * 1.2, 1.2, (20, 2), 8); l.runs(m, 5); l.put(edge(m, 0, -1), OAK[1]); l.put({q for q in m if q[1] == 5}, OAK[4])
    for x in (14, 78): b = box(x, 6, 3, 4); l.ink(b, STEEL[4], LINE, None); l.put(edge(b, -1, 0), STEEL[3])
    return l.image()


# ---- the bench -------------------------------------------------------------------

def top():
    l = Layer(W, H - HIGH, (0, HIGH)); l.put(box(0, HIGH, W, H - HIGH), '120c1a')
    warm = lambda x, y: math.hypot((x - 40) / 330, (y - 176) / 120)
    y = HIGH + 2
    for i, h in enumerate((17, 21, 25, 30)):                               # four boards, wider as they come to us
        m = box(0, y, W, h) ; l.put(m, OAK[2]); off = rnd(i, 4, 7) * 300
        l.tone(m, OAK, lambda a, b: .95 + warm(a, b) * 1.5 + (rnd(i, 1, 7) - .5) * .7, 1.5, (30, 2.2), 60 + i); l.runs(m, 6); l.tidy(m)
        for k in range(3):                                                # a knot, and the grain that goes round it
            a, b = (off + k * 167) % W, y + h * (.3 + .4 * rnd(i, k, 9))
            if rnd(i, k, 10) > .45: o = oval(a, b, 5, 2.2) & m; l.put(o, OAK[3]); l.put(oval(a, b, 2.4, 1) & m, OAK[4])
        l.tone({q for q in m if q[1] == y}, OAK, lambda a, b: .2 + warm(a, b) * 1.4); l.put({q for q in m if q[1] == y + h - 1}, OAK[4])
        y += h
    l.put(box(0, HIGH, W, 1), LINE); l.put(box(0, HIGH + 1, W, 1), OAK[5])
    for a, b, n in ((262, 130, 16), (150, 150, 9), (338, 166, 13), (70, 205, 12), (206, 200, 18), (388, 144, 10)): l.put(box(a, b, n, 1), OAK[3]); l.put(box(a + 1, b + 1, n - 2, 1), OAK[0])     # where a saw went too far
    f = box(0, EDGE, W, UNDER - EDGE); l.tone(f, OAK, lambda a, b: 2.5 + warm(a, 213) * 1.2 + (b - EDGE) / 9, 1.4, (26, 2), 77); l.runs(f, 6); l.put(box(0, EDGE, W, 1), OAK[0]); l.tone(box(0, EDGE, W, 1), OAK, lambda a, b: -.1 + warm(a, b) * 1.1); l.put(box(0, UNDER - 1, W, 1), OAK[6])
    for a in (26, 148, 282, 404): o = oval(a, EDGE + 6, 2.2, 2.2); l.ink(o, STEEL[4], OAK[5]); l.put({(a - 1, EDGE + 5)}, STEEL[2])
    d = box(0, UNDER, W, H - UNDER); l.tone(d, ['241a28', '1c1422', '160f1c', '120c1a'], lambda a, b: (b - UNDER) / 4)
    return l.image()


def hide():
    """The old apron what is made is laid on."""
    l = Layer(82, 72); m = fill([(5, 9), (22, 4), (44, 6), (68, 3), (77, 8), (75, 30), (78, 52), (74, 66), (52, 64), (30, 68), (8, 65), (4, 44), (7, 26)]); l.ink(m, HIDE[2], LINE)
    l.tone(m, HIDE, lambda x, y: 1.5 + math.hypot((x - 34) / 40, (y - 30) / 34) * 1.2, .9, (9, 4), 12); l.runs(m, 3); l.tidy(m); l.put(edge(m, 0, -1) | edge(m, -1, 0), HIDE[0])
    inner = m
    for _ in range(3): inner = inner - edge(inner, 1, 0) - edge(inner, -1, 0) - edge(inner, 0, 1) - edge(inner, 0, -1)
    seam = {q for q in inner if near({q}) - inner}; l.put({q for q in seam if (q[0] + q[1]) % 4 < 2}, HIDE[0]); return l.image()


def slip():
    """The paper what it is stands on: a smith's own, thumbed at the corner."""
    w, h = 188, 50; l = Layer(w, h); m = poly((2, 3), (w - 3, 1), (w - 2, h - 9), (w - 10, h - 2), (1, h - 3)); l.ink(m, PAPER[1], LINE); l.put({q for q in m if q[1] > h - 7}, mix(PAPER[1], PAPER[2], .5)); l.put({q for q in m if q[1] < 8}, mix(PAPER[0], PAPER[1], .5)); l.put(edge(m, 0, 1) | edge(m, 1, 0), PAPER[3]); l.put(edge(m, 0, -1) | edge(m, -1, 0), 'fff8e4')
    for x, y, n in ((120, 12, 9), (30, 38, 13), (158, 33, 6)): l.put(box(x, y, n, 1), PAPER[2])
    fold = poly((w - 2, h - 9), (w - 10, h - 2), (w - 10, h - 9)); l.put(fold, PAPER[2]); l.put(edge(fold, 0, -1), PAPER[3]); return l.image()


def slate():
    """A school slate laid flat: what it takes is put on it, and what is lacking is drawn there in chalk."""
    w, h = 188, 35; l = Layer(w, h); f = box(1, 1, w - 2, h - 2); l.ink(f, OAK[3], LINE); l.tone(f, OAK, lambda x, y: 2.5 + x / 150 + (y > 28) * .5, 1.2, (20, 2), 14); l.runs(f, 4); l.put(edge(f, 0, -1) | edge(f, -1, 0), OAK[1]); l.put(edge(f, 0, 1) | edge(f, 1, 0), OAK[5])
    m = box(5, 5, w - 10, h - 10); l.ink(m, CHALKBOARD[1], OAK[6]); l.tone(m, CHALKBOARD, lambda x, y: 1.2 + (y - 5) / 26 + x / 240, 1.0, (26, 3), 61); l.runs(m, 6); l.put(edge(m, 0, -1), CHALKBOARD[-1])
    for x, y in ((3, 3), (w - 4, 3), (3, h - 4), (w - 4, h - 4)): l.put({(x, y)}, OAK[6])
    return l.image()


# ---- what one chooses --------------------------------------------------------------

def tone3(l, m, c, line=LINE): l.ink(m, c[1], line); l.put(edge(m, -1, 0) | edge(m, 0, -1), c[0]); l.put(edge(m, 1, 0) | edge(m, 0, 1), c[2])


def grip(kind):
    """A length of grip, wound: each in its own stuff, told apart by how it is wound as much as by its colour."""
    wound = {'strength': ('b86a4c', '8e4636', '64302e'), 'intelligence': ('7f8fd0', '515fa6', '353d78'), 'dexterity': ('a8b56a', '74853f', '4a5a30'), 'defense': ('cfc9d6', '8d8aa2', '57546e'), 'endurance': ('e6d3a4', 'b9975f', '83633f')}[kind]
    l = Layer(28, 20); m = brush([(5, 14.4), (14, 10), (23, 5.6)], 7.4, 8.8, 7.4); tone3(l, m, wound); dark = mix(wound[2], '1c1228', .35)
    if kind == 'strength':                                                 # ox-hide, riveted
        for x, y in ((8, 12), (13, 10), (18, 7)): l.put({(x, y), (x + 1, y), (x, y + 1), (x + 1, y + 1)}, BRASS[1]); l.put({(x, y)}, BRASS[0])
    else:
        step, lean = {'intelligence': (4, .9), 'dexterity': (6, .9), 'defense': (2.5, .15), 'endurance': (7, .2)}[kind]
        lines = {(x, y) for x, y in m if ((x + (y - 10) * lean + y * .35) % step) < 1}; l.put(lines, dark)
        if kind == 'dexterity': l.put({(x, y) for x, y in m if ((x - (y - 10) * 1.5) % step) < 1}, dark)
        if kind == 'intelligence': l.put({(x, y) for x, y in lines if (x + y) % 3 == 0}, 'dfe6ff')
    for x, y, r in ((4.5, 14.6, 4), (23.6, 5.2, 3.2)): o = oval(x, y, r, r); tone3(l, o, (BRASS[0], BRASS[1], BRASS[3]))
    return l.image()


def bath(kind):
    """A small tub of what it is drowned in."""
    wet = {'keen': ('dff6ff', '8fd0ea', '4b8fb8'), 'fleet': ('f8f0c0', 'd9c65c', '9a8a34'), 'leech': ('e06a6a', 'a02f45', '5e1c36'), 'packmule': ('e8b878', 'a8683a', '6a3e2c'), 'finisher': ('8a7fb0', '4a3f72', '241f42')}[kind]
    l = Layer(28, 24); cx = 14; body = poly((2.6, 9), (25.4, 9), (23.2, 22.6), (4.8, 22.6)); l.ink(body, OAK[2], LINE)
    for i in range(5): st = {q for q in body if 2 + i * 4.8 <= q[0] - (q[1] - 9) * (.5 - i / 4) * .3 < 6.8 + i * 4.8}; l.tone(st, OAK, lambda x, y: 1.2 + i * .42 + (y > 19) * .5, .8, (2, 9), 20 + i); l.put(edge(st, 1, 0), OAK[4])
    for y in (14, 19): h = {q for q in body if q[1] == y}; l.tone(h, STEEL, lambda x, b: 2 + x / 12)
    rim = oval(cx, 8, 12.4, 5); l.ink(rim, OAK[1], LINE); w = oval(cx, 8, 10, 3.2); l.put(near(w), OAK[5]); l.put(w, wet[1]); l.put({q for q in w if q[1] < 6}, wet[2])
    if kind == 'keen': l.put(box(8, 8, 5, 1) | box(16, 9, 4, 1), wet[0])
    elif kind == 'fleet':                                                  # a feather on the oil
        l.put(brush([(8, 10), (13, 7), (20, 5.4)], 1, 2.8, 1), 'fffbe8'); l.put({(x, round(9.6 - (x - 9) * .3)) for x in range(9, 20)}, wet[2])
    elif kind == 'leech': l.put(box(8, 8, 7, 1), wet[0]); l.put({(18, 7), (19, 7), (11, 6)}, wet[0])
    elif kind == 'packmule':                                               # the froth on the ale
        for x, y in ((8, 7), (11, 6.4), (14, 7), (18, 7), (16, 8.6), (10, 9)): l.put(oval(x, y, 2, 1.4) & w, 'fff0d0')
    else: l.put({(11, 7), (17, 9), (8, 8), (20, 7), (14, 10)}, 'f2ecff'); l.put(box(12, 9, 3, 1), wet[0])
    return l.image()


def hers():
    """What hangs where nothing is yet: her own tools, on their rail."""
    l = Layer(92, 88); rail = box(2, 3, 88, 5); l.ink(rail, OAK[3], LINE); l.tone(rail, OAK, lambda x, y: 2.4 + (y > 5) * 1.1, 1.2, (18, 2), 3); l.runs(rail, 5); l.put(edge(rail, 0, -1), OAK[2])
    for x in (16, 44, 71): l.put(box(x, 8, 2, 4), LINE); l.put(box(x, 8, 1, 3), STEEL[2])
    for side in (-1, 1):                                                   # the tongs: two long arms crossed at their rivet
        m = brush([(17 + side * 4.5, 13), (17 + side * 5, 40), (17 - side * .5, 56), (17 - side * 5.5, 66), (17 - side * 1.6, 78)], 2.6, 2.8, 3.4, 3.6, 3); l.ink(m, STEEL[4], LINE); l.put(edge(m, -1, 0), STEEL[2]); l.put(edge(m, 1, 0), STEEL[6])
    o = oval(17, 56.5, 2.6, 2.6); l.ink(o, STEEL[3], LINE); l.put({(16, 55)}, STEEL[1])
    shaft = box(43, 11, 4, 52); l.ink(shaft, OAK[2], LINE); l.put(edge(shaft, -1, 0), OAK[1]); l.put(edge(shaft, 1, 0), OAK[4])                          # a hammer, head down
    head = poly((33, 62), (55, 62), (57, 65), (57, 73), (55, 76), (33, 76)); l.ink(head, STEEL[4], LINE); l.tone(head, STEEL, lambda x, y: 2.6 + (y - 62) / 6 + (x - 33) / 30, .6, (8, 2), 9); l.put(edge(head, 0, -1), STEEL[2])
    shaft = box(71, 11, 3, 40); l.ink(shaft, OAK[3], LINE); l.put(edge(shaft, -1, 0), OAK[2])                                                             # and the small one
    head = poly((64, 50), (80, 50), (83, 54), (80, 58), (64, 58)); l.ink(head, STEEL[4], LINE); l.put(edge(head, 0, -1) | edge(head, -1, 0), STEEL[2]); l.put(edge(head, 0, 1), STEEL[6]); return l.image()


def hers_joinery():
    """Gudrun's, on a rail that is level: a saw in its frame, her mallet, and the string."""
    l = Layer(92, 88); rail = box(2, 3, 88, 5); l.ink(rail, OAK[3], LINE); l.tone(rail, OAK, lambda x, y: 2.4 + (y > 5) * 1.1, 1.2, (18, 2), 3); l.runs(rail, 5); l.put(edge(rail, 0, -1), OAK[2])
    for x in (22, 56, 78): l.put(box(x, 8, 2, 4), LINE); l.put(box(x, 8, 1, 3), STEEL[2])
    for m in (brush([(7, 14), (5, 38), (7, 62)], 3, 3.4, 3), brush([(39, 14), (41, 38), (39, 62)], 3, 3.4, 3), box(7, 36, 32, 4)): l.ink(m, OAK[2], LINE); l.put(edge(m, -1, 0) | edge(m, 0, -1), OAK[1]); l.put(edge(m, 1, 0) | edge(m, 0, 1), OAK[4])
    blade = box(7, 59, 33, 5); l.ink(blade, STEEL[3], LINE); l.put(edge(blade, 0, -1), STEEL[1]); l.put({(x, 64) for x in range(8, 39, 2)}, STEEL[4]); l.put({(x, 15 + x % 2) for x in range(9, 38)}, 'd9a860'); stick = box(22, 15, 2, 19); l.ink(stick, OAK[3], LINE)                                                                # its string, and the stick that winds it
    shaft = box(55, 11, 4, 42); l.ink(shaft, OAK[2], LINE); l.put(edge(shaft, -1, 0), OAK[1]); l.put(edge(shaft, 1, 0), OAK[4])
    head = poly((46, 50), (68, 50), (70, 53), (70, 66), (68, 69), (46, 69), (44, 66), (44, 53)); l.ink(head, OAK[2], LINE); l.tone(head, OAK, lambda x, y: 1.4 + (y - 50) / 9 + (x - 44) / 30, .8, (9, 2), 9); l.put(edge(head, 0, -1), OAK[0]); l.put(edge(head, 0, 1), OAK[5]); l.put(oval(49, 59, 1.6, 4), OAK[3])
    l.put(box(78, 12, 1, 56), 'f1e0b8'); bob = poly((74.5, 69), (82.5, 69), (82.5, 73), (78.5, 82), (74.5, 73)); l.ink(bob, BRASS[1], LINE); l.put(edge(bob, -1, 0), BRASS[0]); l.put(edge(bob, 1, 0), BRASS[3]); l.put(box(75, 71, 7, 1), BRASS[2])
    return l.image()


VIAL = 'e6d8f4 a88cd0 6c529c 46346e 2c2048'.split()


def hers_alchemy():
    """Vex's, on a rail she has singed: her sieve, what the cauldron left of a spoon, and a bottle that is better up there."""
    l = Layer(92, 88); rail = box(2, 3, 88, 5); l.ink(rail, OAK[3], LINE); l.tone(rail, OAK, lambda x, y: 2.4 + (y > 5) * 1.1 + 2.2 * max(0, 1 - abs(x - 47) / 14), 1.2, (18, 2), 3); l.runs(rail, 5); l.put({q for q in edge(rail, 0, -1) if abs(q[0] - 47) > 12}, OAK[2])
    for x in (18, 46, 74): l.put(box(x, 8, 2, 4), LINE); l.put(box(x, 8, 1, 3), STEEL[2])
    shaft = box(17, 11, 4, 32); l.ink(shaft, OAK[2], LINE); l.put(edge(shaft, -1, 0), OAK[1]); l.put(edge(shaft, 1, 0), OAK[4])
    hoop = oval(19, 56, 15, 15); mesh = oval(19, 56, 11.4, 11.4); l.ink(hoop, BRASS[2], LINE); l.put(edge(hoop, -1, 0) | edge(hoop, 0, -1), BRASS[0]); l.put(edge(hoop, 1, 0) | edge(hoop, 0, 1), BRASS[3]); l.put(grown(mesh, 1) - mesh, BRASS[4])
    l.put(mesh, WALL[6]); l.put({q for q in mesh if (q[0] + q[1]) % 4 == 0 or (q[0] - q[1]) % 4 == 0}, BRASS[3]); l.put({q for q in mesh if (q[0] + q[1]) % 4 == 0 and q[0] + q[1] < 70}, BRASS[2])
    stub = box(45, 11, 4, 29) | {(45, 40), (46, 40), (46, 41), (48, 40), (48, 41), (48, 42)}; l.ink(stub, OAK[2], LINE); l.put(edge(stub, -1, 0), OAK[1]); l.put(edge(stub, 1, 0), OAK[4]); l.tone({q for q in stub if q[1] > 31}, OAK, lambda x, y: 3.4 + (y - 31) / 3, .8, (3, 2), 7); l.put({(46, 39), (48, 41)}, EMBER[3])
    l.put(box(74, 12, 1, 22), PAPER[1]); cork = box(71, 32, 7, 5); l.ink(cork, OAK[1], LINE); l.put(edge(cork, -1, 0), OAK[0]); l.put(edge(cork, 1, 0), OAK[2])
    glass = box(71, 37, 7, 6) | poly((71, 42), (78, 42), (84, 52), (86, 62), (82, 69), (67, 69), (63, 62), (65, 52)); l.ink(glass, VIAL[2], LINE); l.tone(glass, VIAL, lambda x, y: 1.2 + (x - 64) / 9 + (y > 54) * .7, .5, (6, 4), 11); l.put({q for q in glass if q[1] == 53}, VIAL[0]); l.put(box(67, 52, 2, 9), VIAL[0]); l.put(edge(glass, 1, 0), VIAL[4])
    tag = poly((70, 57), (81, 56), (82, 64), (71, 65)); l.ink(tag, PAPER[1], LINE); l.put(edge(tag, 0, -1), PAPER[0]); l.put(box(73, 59, 6, 1) | box(73, 62, 4, 1), PAPER[4])
    return l.image()


def hers_sewing():
    """Mira's: the good scissors, two hanks not dry yet, her tape, and a small boy's outline cut in paper."""
    import sewing
    l = Layer(92, 88); rail = box(2, 3, 88, 5); l.ink(rail, OAK[3], LINE); l.tone(rail, OAK, lambda x, y: 2.4 + (y > 5) * 1.1, 1.2, (18, 2), 3); l.runs(rail, 5); l.put(edge(rail, 0, -1), OAK[2])
    sewing.hank(l, 12, 8, 'blue', 0); sewing.hank(l, 34, 8, 'plum', 1)
    l.put(box(58, 8, 2, 4), LINE); l.put(box(58, 8, 1, 3), STEEL[2])
    for side in (1, -1):
        ring = oval(58.5 + 6 * side, 19, 6, 7) - oval(58.5 + 6 * side, 19, 3, 4); l.ink(ring, 'a0433c', LINE); l.put({q for q in ring if (q[0] - 1, q[1] - 1) not in ring}, 'cf6a50')
        blade = poly((58.5 - 1 * side, 26), (58.5 + 4 * side, 28), (58.5 - 2 * side, 62), (58.5 - 3.4 * side, 62)); l.ink(blade, STEEL[1 if side > 0 else 2], LINE); l.put(edge(blade, -1, 0), STEEL[0])
    l.ink(oval(58.5, 34, 2, 2), STEEL[0], LINE)
    p = poly((73, 14), (86, 14), (89, 32), (84, 31), (84, 46), (75, 46), (75, 31), (70, 32)); l.ink(p, 'd9c49c', LINE); l.put(edge(p, -1, 0) | edge(p, 0, -1), 'f1e0b8'); l.put(edge(p, 1, 0) | edge(p, 0, 1), 'a98a70'); l.put({(x, 15 + (y * 3) % 30) for x in (77, 82) for y in range(10)} & p, '7c6258'); l.put(box(79, 10, 2, 5), LINE)
    tape = brush([(70, 52), (76, 60), (84, 58), (87, 68), (80, 80), (72, 74)], 4, 4, 4, 4, 4); l.ink(tape, 'e0b85a', LINE); l.put({q for q in tape if (q[0] + q[1]) % 5 == 0}, '7a4e34')
    return l.image()


CLAY = 'd9b08a b4846a 8c5e54 644044 41283a'.split()


def rub(kind):
    """A pot of what wood is rubbed with, and the rag it is done with."""
    wet = {'keen': ('fff0a8', 'f0c452', 'a87a2c'), 'fleet': ('fff6cc', 'f0d67e', 'b8933c'), 'leech': ('ee7a68', 'b43a44', '6a1e38'), 'packmule': ('8a5a4a', '4e2e34', '2a1a26'), 'finisher': ('6a668e', '343050', '18142c')}[kind]
    l = Layer(28, 24); rag = brush([(4, 20), (9, 21), (8, 18)], 2, 3.4, 2); l.ink(rag, wet[1], LINE); l.put(edge(rag, 0, -1), wet[0]); l.put(edge(rag, 0, 1), wet[2])
    body = poly((8, 9), (22, 9), (24, 14), (22, 22), (9, 22), (7, 14)); l.ink(body, CLAY[2], LINE); l.tone(body, CLAY, lambda x, y: .9 + (x - 7) / 6 + (y > 19) * .6, .5, (9, 4), 12); l.put({q for q in body if q[1] in (12, 13)}, CLAY[1]); l.put({q for q in body if q[1] == 12 and q[0] < 15}, CLAY[0])
    rim = oval(15, 8, 8, 3.4); l.ink(rim, CLAY[1], LINE); w = oval(15, 8, 6, 2.2); l.put(w, wet[1]); l.put({q for q in w if q[1] < 7}, wet[2]); l.put(box(11, 8, 4, 1), wet[0]); l.put(edge(rim, 0, -1), CLAY[0])
    drip = box(19, 10, 2, 3 + len(kind) % 3); l.put(drip, wet[1]); l.put({(19, 10)}, wet[0])
    if kind == 'fleet': cake = poly((11, 4), (18, 3), (19, 7), (12, 8)); l.ink(cake, wet[1], LINE); l.put(edge(cake, 0, -1), wet[0]); l.put({(14, 5), (16, 6)}, wet[2])                                                                                                                     # the wax is a cake
    else: handle = brush([(18, 8), (22, 1)], 1.8, 1.8); l.ink(handle, OAK[1], LINE); l.put(edge(handle, 1, 0), OAK[3])
    return l.image()


def further(way):
    """There is more of the wall that way, in chalk."""
    l = Layer(9, 17); pts = [(6, 2), (2, 8), (6, 14)] if way < 0 else [(2, 2), (6, 8), (2, 14)]
    for d in (0, 1): l.put({(round(a + (b - a) * t / 12) + d, round(c + (e - c) * t / 12)) for (a, c), (b, e) in zip(pts, pts[1:]) for t in range(13)}, 'ffe2a0' if d == 0 else 'd9a860')
    return l.image()


def plate():
    """The brass a name is cut in, two rivets in it."""
    w, h = 150, 20; l = Layer(w, h); m = box(2, 1, w - 4, h - 2) | box(1, 2, w - 2, h - 4); l.ink(m, BRASS[1], LINE); l.put({q for q in m if q[1] > h - 7}, mix(BRASS[1], BRASS[2], .45)); l.put({q for q in m if q[1] < 4}, BRASS[0]); l.put(edge(m, 0, 1), BRASS[3]); l.put(edge(m, 1, 0), BRASS[2])
    l.put({(x + d, y) for x in (30, 92) for y in range(4, h - 5) for d in range(7) if (x + d + y) % 3 == 0 and 2 < d < 6}, BRASS[0])
    for x in (7, w - 8): o = oval(x, h / 2, 2.2, 2.2); l.ink(o, BRASS[2], BRASS[3]); l.put({(x - 1, h // 2 - 1)}, 'fff8d8')
    return l.image()


def ring(w=38, h=38):
    """The chalk run round the place one's hand is at, by somebody in no hurry: it doesn't quite close."""
    l = Layer(w, h); cx, cy = w / 2 - .5, h / 2 - .5
    for a in range(0, 345, 2):
        t = math.radians(a - 60); r = .9 + math.sin(t * 3) * .03 + a / 345 * .06; l.put({(round(cx + math.cos(t) * r * cx), round(cy + math.sin(t) * r * cy))}, 'ffe2a0' if noise(a / 21, 1, 5) > .3 else 'd9a860')
    return l.image()


def mark():
    """A maker's mark, struck in gold: one of these was superb."""
    l = Layer(9, 9); l.stamp(0, 0, '''
...o.....
..oao....
.oaabooo.
oaabbbbco
.obbbbco.
..obbbo..
.obbobco.
.obo.oco.
..o...o..''', {'o': '54362a', 'a': BRASS[0], 'b': BRASS[1], 'c': BRASS[2]}); return l.image()


def light():
    """Where the lamp falls on the wall: seven flat rings, laid over by adding."""
    im = Image.new('RGBA', (170, 130)); d = im.load()
    for y in range(130):
        for x in range(170):
            q = math.hypot((x - 84.5) / 84, (y - 64.5) / 64); n = 7 - int(q * 7) if q < 1 else 0
            if n: d[x, y] = (255, 158, 74, (0, 6, 13, 21, 31, 43, 56, 68)[n])
    return im


def pieces():
    out = {'post': ([post()], (5, HIGH - 1)), 'nail': ([nail()], (2, 2)), 'shelf': ([shelf()], (48, 1)), 'hide': ([hide()], (41, 36)), 'slip': ([slip()], (0, 0)), 'ring': ([ring()], (18, 18)), 'ring_low': ([ring(31, 27)], (15, 13)), 'mark': ([mark()], (4, 4)), 'plate': ([plate()], (75, 10)), 'slate': ([slate()], (0, 0)), 'light': ([light()], (85, 65)), 'hers': ([hers()], (46, 0)), 'hers_joinery': ([hers_joinery()], (46, 0)), 'further_left': ([further(-1)], (4, 8)), 'further_right': ([further(1)], (4, 8))}
    out['hers_alchemy'] = ([hers_alchemy()], (46, 0))
    out['hers_sewing'] = ([hers_sewing()], (46, 0))
    for i, kind in enumerate(('strength', 'intelligence', 'dexterity', 'defense', 'endurance')): out['grip_' + kind] = ([grip(kind)], (14, 10))
    for kind in ('keen', 'fleet', 'leech', 'packmule', 'finisher'): out['bath_' + kind] = ([bath(kind)], (14, 12)); out['rub_' + kind] = ([rub(kind)], (14, 12))
    return out


# ---- a look at it ------------------------------------------------------------------

def twice(im):
    """An icon twice as large, its slants kept: each pixel four, a corner taken by the two neighbours that agree."""
    w, h = im.size; d = im.load(); out = Image.new('RGBA', (w * 2, h * 2)); o = out.load(); at = lambda x, y: d[x, y] if 0 <= x < w and 0 <= y < h else (0, 0, 0, 0)
    for y in range(h):
        for x in range(w):
            p, a, b, c, e = d[x, y], at(x, y - 1), at(x + 1, y), at(x - 1, y), at(x, y + 1)
            o[x * 2, y * 2] = a if c == a and c != e and a != b else p; o[x * 2 + 1, y * 2] = b if a == b and a != c and b != e else p
            o[x * 2, y * 2 + 1] = c if e == c and e != b and c != a else p; o[x * 2 + 1, y * 2 + 1] = e if b == e and b != a and e != c else p
    return out


def look(out):
    here = os.path.dirname(os.path.abspath(__file__)); icons = here + '/../../assets/ui/icons/'; lies = json.load(open(icons + 'icons.json')); big = Image.open(icons + 'large.png').convert('RGBA'); tiny = Image.open(icons + 'small.png').convert('RGBA')
    icon = lambda n: big.crop((lies['large'][n][0] * 28, lies['large'][n][1] * 28, lies['large'][n][0] * 28 + 28, lies['large'][n][1] * 28 + 28)); little = lambda n: tiny.crop((lies['items'][n][0] * 16, lies['items'][n][1] * 16, lies['items'][n][0] * 16 + 16, lies['items'][n][1] * 16 + 16))
    im = Image.new('RGBA', (W, H)); im.paste(wall(), (0, 0)); im.paste(top(), (0, HIGH)); p = {k: v[0][0] for k, v in pieces().items()}
    def put(what, x, y): im.alpha_composite(what, (x, y)) if x >= 0 else im.alpha_composite(what.crop((-x, 0, what.width, what.height)), (0, y))
    def chalk(i):
        d = i.load(); c = Image.new('RGBA', i.size); o = c.load(); at = lambda x, y: 0 <= x < i.width and 0 <= y < i.height and d[x, y][3] > 0
        for y in range(i.height):
            for x in range(i.width):
                if at(x, y) and not (at(x - 1, y) and at(x + 1, y) and at(x, y - 1) and at(x, y + 1)): o[x, y] = rgb(CHALKED if noise(x / 5, y / 5, 80) < .34 else CHALK) + (255,)
        return c
    sets = [('blackiron', ['blackiron_helm', 'blackiron_bulwark', 'blackiron_plate', 'blackiron_gauntlets', 'blackiron_sabatons'], True), ('warden', ['warden_helm', 'warden_kite', 'warden_hauberk', 'warden_gloves', 'warden_boots'], True), ('dawn', ['dawnwatch_circlet', 'dawnwatch_shield', 'dawnwatch_mail', 'dawnwatch_gauntlets', 'dawnwatch_boots'], False)]
    places = [(34, 13), (3, 43), (34, 43), (65, 43), (34, 73)]
    loose = ['iron_helm', 'smith_gauntlets', 'beast_cleaver', 'tidecutter', 'blackiron_axe', 'warden_longsword', 'wyrmfang_dagger', 'long_watch', 'hildas_long_evening']
    x = 4
    for i, n in enumerate(loose): a, b = x + 3 + i % 3 * 31, 13 + i // 3 * 30; put(p['nail'], a + 11, b - 2); put(icon(n) if i < 6 else chalk(icon(n)), a, b)
    x += 103; put(p['post'], x - 5, 0)
    for name, five, known in sets:
        for n, (a, b) in zip(five, places): put(p['nail'], x + 5 + a + 11, b - 2); put(icon(n) if known else chalk(icon(n)), x + 5 + a, b)
        x += 106; put(p['post'], x - 5, 0)
    put(p['hide'], 8, 130); put(twice(icon('warden_longsword')), 20, 138); put(p['slip'], 94, 122)
    a = 100
    for n, k in (('old_steel', 4), ('blackiron_ore', 2)):
        for i in range(k): put(little(n) if (n, i) != ('blackiron_ore', 1) else chalk(little(n)), a, 180 + (i % 2) * 5); a += 11
        a += 12
    for i, k in enumerate(('strength', 'intelligence', 'dexterity', 'defense', 'endurance')): put(p['grip_' + k], 284 + i * 28, 124)
    for i, k in enumerate(('keen', 'fleet', 'leech', 'packmule', 'finisher')): put(p['bath_' + k], 284 + i * 28, 164)
    if len(sys.argv) > 3: im.paste(planks(), (0, 0)); put(p['hers'], 120, 9); put(p['further_right'], 414, 50)
    im.resize((W * 3, H * 3), 0).convert('RGB').save(out)


if __name__ == '__main__':
    if sys.argv[1:2] == ['look']: look(sys.argv[2]); sys.exit()
    folder = sys.argv[1] if len(sys.argv) > 1 else WORLD
    wall().convert('RGB').save(os.path.join(folder, 'bench_wall.png'), optimize=True); planks().convert('RGB').save(os.path.join(folder, 'bench_planks.png'), optimize=True); top().convert('RGB').save(os.path.join(folder, 'bench_top.png'), optimize=True)
    pack('bench', pieces(), folder)
