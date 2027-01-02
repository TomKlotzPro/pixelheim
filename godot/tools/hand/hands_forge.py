"""A hand lent at the forge (features/hands/forge_screen.gd): one iron from the fire to the trough, seen from the near side of the
anvil, with Hilda on the far side of it.

python -B hands_forge.py [folder]: draws it all again from nothing, in assets/world/: hands_forge_room.png (the smithy), hands_forge_ruin.png (what stands of it before it is built up again),
hands_forge.png and .json (Hilda, the anvil, the hammers, the fire, what was made, its chalk), hands_irons.png and .json (each iron
after each blow: no colour, but in red how light each pixel is and in green how soon it cools), hands_heats.png (what colour a tone
has at each heat, a row a heat: iron.gdshader reads one through the other)."""
import json
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[0:0] = [HERE + '/../portraits', HERE + '/../opening']  # before this folder: its kit.py is another
import kit as P
import sitter as S
from brushes import *
from PIL import Image

W, H = 427, 240
WORLD = os.path.normpath(HERE + '/../../assets/world')
LINE = '1c1228'
FIRE, ANVIL, TROUGH = (66, 117), (230, 167), (372, 172)                  # where the iron lies: its middle
WALL = 'd0905f a86c52 80524d 604149 4a3547 392b43 2c223b 211b31'.split()
STEEL = 'fbf3ea cfc9d6 a19cb6 777394 575374 3e3b59 2b2944 1d1b32'.split()
OAK = 'e0a468 ad7449 80523f 5c3b3b 432c38 302233 241b2d'.split()
WATER = '9fd0cc 5f9fae 356f8c 234a6e 1a3254 13223f'.split()
EMBER = 'fff6c8 ffd868 ffa93c ee7a2c c44e2b 8a2f30 561f33 33162c'.split()
CHALK, CHALKED = 'ded6cc', '948c9a'


def glow(x, y, k=1.0):
    """How far a place lies from the hearth's light: 0 in it, past 2 out of it."""
    return math.hypot((x - 66) / (150 * k), (y - 104) / (112 * k))


# ---- the smithy ------------------------------------------------------------------

def courses(l, m, y0, y1, f, seed, high=(13, 18), wide=(20, 40), top=None):
    """Laid stone over `m`: no two of one size, each lit on the side it has to the fire. `top`, how high it still stands at an x: the stones
    over it have fallen. What stands is given back."""
    y, j, stands = y0, 0, set()
    while y < y1:
        h = high[0] + int(rnd(j, 1, seed) * (high[1] - high[0] + 1)); x = -int(rnd(j, 2, seed) * wide[1])
        while x < W:
            w = wide[0] + int(rnd(x, j, seed) * (wide[1] - wide[0])); own = (rnd(x, j, seed + 5) - .5) * 1.5
            if top:
                if y + h / 2 < top(x + w / 2): x += w; continue
                stands |= l.put(box(x, y, w, h) & m, WALL[7])
            stone = (box(x + 1, y + 1, w - 1, h - 1) - {(x + 1, y + 1), (x + w - 1, y + 1), (x + 1, y + h - 1), (x + w - 1, y + h - 1)}) & m
            l.tone(stone, WALL, lambda a, b: f(a, b) + own, .9, (9, 3), seed + j)
            l.tone(edge(stone, -1 if x > 66 else 1, 0) | (edge(stone, 0, 1) if y < 100 else edge(stone, 0, -1)), WALL, lambda a, b: f(a, b) + own - 1)
            x += w
        y += h; j += 1
    return stands


def room():
    l = Layer(W, H)
    m = box(0, 0, W, H); l.put(m, WALL[7])
    courses(l, m, 12, 212, lambda x, y: .9 + glow(x, y) * 3.1, 3); l.tidy(m)
    floor(l, m); beam(l); hearth(l); colours(l); slate(l)
    return l


# What the fire left in the air, from overhead down to the hills.
HAZE = '5b5f86 737098 9083a4 ae98a8 ccafa6 e5c8a5 f5deb2'.split()


SHOOT = '''
.ll...
.gll.l
..g.lg
..Ggg.
...G..
...G..
...G..
...G..'''


def ruin():
    """The same corner before it is built up again: a fire between what stands of the hearth, half a wall, the one beam that held, and the morning."""
    l = Layer(W, H); m = box(0, 0, W, H)
    l.tone(m, HAZE, lambda x, y: (y - 12) / 13 + (x - 150) / 190, 1.3, (44, 3), 71); l.runs(m, 9)
    sun = oval(262, 41, 9, 9); l.put(sun, 'fff4d2'); l.put({q for q in sun if q[1] in (43, 46, 47)}, HAZE[6])
    hills = {(x, y) for x in range(W) for y in range(60, 130) if y > 78 - 9 * math.sin(x / 31 + 1) - 5 * math.sin(x / 11)}; l.put(hills, '8b7f9e'); l.put(edge(hills, 0, -1), 'a595a8')
    near_by = {(x, y) for x in range(W) for y in range(60, 130) if y > 92 - 5 * math.sin(x / 17 + 2) - 3 * math.sin(x / 5)}; l.put(near_by, '62597f')
    for a, b in (((316, 62), (316, 30)), ((404, 62), (404, 34)), ((310, 38), (360, 13)), ((360, 13), (412, 40)), ((338, 25), (338, 58)), ((382, 26), (382, 44))):   # a neighbour's roof, what held
        l.put(brush([a, b], 3), '4b4366')
    wall = [(0, 52), (132, 52), (150, 44), (206, 48), (216, 66), (244, 88), (270, 106), (306, 112), (340, 98), (372, 110), (430, 100)]
    def top(x): return next(a[1] + (b[1] - a[1]) * (x - a[0]) / (b[0] - a[0]) for a, b in zip(wall, wall[1:]) if x < b[0] or b is wall[-1])
    stands = courses(l, m, 12, 212, lambda x, y: .9 + glow(x, y) * 3.1, 3, top=top); l.tidy(stands); l.put(near(stands), LINE)
    l.put(edge(stands, 0, -1), mix(WALL[2], HAZE[5], .4))
    l.stamp(196, 38, SHOOT, {'g': '6f9a52', 'G': '456f45', 'l': 'b4cc6e'})
    l.put(box(0, 206, W, 34), WALL[7]); floor(l, m)
    post = box(417, 12, 9, 200); l.ink(post, OAK[4], LINE); l.tone(post, OAK, lambda x, y: 3 + (x - 417) / 4, 1.3, (2, 17), 31); l.runs(post, 4, True)
    beam(l); l.tint({q for q in box(120, 0, W, 13) if noise(q[0] / 30, q[1] / 5, 7) > .5}, LINE, .4)
    hearth(l, lambda x: 12 if 34 < x < 94 else 40); colours(l); slate(l)
    return l


def floor(l, m):
    for y0, y1 in ((208, 224), (225, 240)):                                # what shows of it
        for i in range(-1, 9): k = i * 52 + (y0 % 2) * 24 + 11; s = box(k, y0, 50, y1 - y0) & m; l.tone(s, WALL, lambda x, y: 1.8 + glow(x, y + 30) * 2.3 + (rnd(i, y0, 8) - .5), .8, (11, 3), 9)


def beam(l):
    """What the made things hang from."""
    b = box(0, 0, W, 13); l.ink(b, OAK[4]); l.tone(b, OAK, lambda x, y: 2.6 + glow(x, 40) * 1.3 + (y > 9) * .9, 1.6, (26, 2), 5); l.runs(b, 5); l.put(edge(b, 0, 1), OAK[6]); l.put({q for q in b if q[1] == 12 and q[0] < 250}, OAK[2])


def hearth(l, top=None):
    hood = poly((14, 0), (112, 0), (134, 66), (-6, 66))
    if not top: l.ink(hood, WALL[5])
    hood = courses(l, hood, 0, 66, lambda x, y: 5.4 - y / 24 + abs(x - 52) / 70, 11, (14, 17), (22, 38), top) or hood; l.put(edge(hood, 1, 0), WALL[6])
    if top: l.put(near(hood), LINE); l.put(edge(hood, 0, -1), mix(WALL[2], HAZE[4], .3))
    mantel = box(-2, 62, 140, 12); l.ink(mantel, OAK[3]); l.tone(mantel, OAK, lambda x, y: 2.1 + (y - 62) / 5 + abs(x - 60) / 60, 1.5, (20, 2), 6); l.put({q for q in mantel if q[1] == 73}, EMBER[3]); l.put({q for q in mantel if q[1] == 62 and 20 < q[0] < 128}, OAK[1])
    mouth = fill([(4, 74, 1), (128, 74, 1), (128, 128, 1), (4, 128, 1)]); l.ink(mouth, EMBER[6])
    l.tone(mouth, EMBER, lambda x, y: 3.1 + math.hypot((x - 66) / 62, (y - 122) / 42) * 3.1, .8, (8, 3), 4); l.runs(mouth, 3); l.tidy(mouth)
    for y, x0 in ((84, 20), (84, 62), (84, 104), (94, 40), (94, 84), (104, 14), (104, 118)):   # its back wall's courses, seen in the glare
        l.tint(box(x0 - 16, y, 32, 1) & mouth, EMBER[7], .45)
    bed = fill([(4, 130, 1), (4, 118), (24, 113), (66, 111), (106, 113), (128, 119), (128, 130, 1)]); coals(l, bed, 0)
    slab = box(-2, 128, 138, 9); l.ink(slab, WALL[2]); l.tone(slab, WALL, lambda x, y: -.2 + (y - 128) / 4 + abs(x - 66) / 62, .7, (12, 2), 3); l.put({q for q in slab if q[1] == 128}, 'ffc27a')
    front = box(-2, 137, 134, 103); l.ink(front, WALL[5]); courses(l, front, 138, 240, lambda x, y: 3.5 + (y - 137) / 70 + abs(x - 66) / 90, 21, (11, 15), (18, 32)); l.put({q for q in front if q[1] in (137, 138)}, WALL[6])
    hole = fill([(44, 226, 1), (44, 206), (52, 196), (66, 193), (80, 196), (88, 206), (88, 226, 1)]); l.tone({q for q in grown(hole, 5) - hole if q[1] < 227}, WALL, lambda x, y: 3.4 + (rnd(int(math.atan2(y - 212, x - 66) * 3.2), 1, 4) - .5) * 1.6); l.ink(hole, EMBER[6])
    l.tone(hole, EMBER, lambda x, y: 4.2 + (226 - y) / 12, .9, (6, 2), 8); l.put(box(46, 224, 41, 2), EMBER[3])


def grown(m, n):
    for _ in range(n): m = m | near(m)
    return m


def coals(l, m, frame, seed=0):
    """Live coal: lumps, white where the air gets at it, black on their heads, and never the same twice."""
    lumps = []
    for i in range(70):
        x, y = 2 + rnd(i, 1, 30 + seed) * 126, 112 + rnd(i, 2, 30 + seed) * 20; lumps.append((x, y, 3 + rnd(i, 3, 30) * 3.5, i))
    l.put(m, EMBER[1])
    for x, y, r, i in sorted(lumps, key=lambda q: q[1]):
        s = oval(x, y, r * 1.25, r) & m; beat = .5 + .5 * math.sin(frame * 1.571 + i * 2.1)
        l.tone(s, EMBER, lambda a, b: 2.3 + ((b - y) / r * -1.6) + (1.2 if i % 3 == 0 else 0) - beat * .9, .5, (2, 2), i)
        l.put(edge(s, 0, 1), EMBER[1])


# Six irons on a board, each as it is at its heat (HEATS), and under two of them what it is good for. Nobody has to be told.
TAGS = ['59556e', '8a383b', 'cf4232', 'f5822f', 'ffc652', 'fff3c4']
BOARD = (133, 58)


def colours(l):
    x0, y0 = BOARD
    b = box(x0, y0, 70, 36) - {(x0, y0), (x0 + 69, y0), (x0, y0 + 35), (x0 + 69, y0 + 35)}; l.ink(b, OAK[2], LINE); l.tone(b, OAK, lambda x, y: 1.9 + (x - x0) / 50 + (y > y0 + 32) * .9, 1.4, (16, 2), 14); l.runs(b, 4); l.put(edge(b, 0, -1), OAK[1]); l.put({(x0 + 34, y) for y in range(y0 - 5, y0)}, '6a5a6a')
    for i, c in enumerate(TAGS):
        x = x0 + 4 + i * 11; t = box(x, y0 + 5, 8, 11) - {(x, y0 + 5), (x + 7, y0 + 5), (x, y0 + 15), (x + 7, y0 + 15)}; l.ink(t, c, LINE); l.put(edge(t, 0, -1) | edge(t, -1, 0), mix(c, 'ffffff', .28)); l.put(edge(t, 0, 1), mix(c, '2a1030', .35)); l.put({(x + 3, y0 + 7), (x + 4, y0 + 7)}, LINE)
    l.stamp(x0 + 26, y0 + 20, DROP, {'c': CHALK}); l.stamp(x0 + 47, y0 + 20, MAUL, {'c': CHALK})


DROP = '''
...cc...
...cc...
..c..c..
.c....c.
.c....c.
c......c
c.c....c
c..c...c
.c....c.
..cccc..'''
MAUL = '''
.ccccccc..
.c.....cc.
.c.....cc.
.ccccccc..
...cc.....
...cc.....
...cc.....
...cc.....
...cc.....
...cc.....'''
SLATE = (290, 56, 126, 66)


def slate(l):
    """Where the day's order is drawn in chalk (chalk() draws it)."""
    x, y, w, h = SLATE
    f = box(x, y, w, h); l.ink(f, OAK[3], LINE); l.tone(f, OAK, lambda a, b: 2.7 + (a - x) / 130 + (b > y + h - 3), 1.3, (18, 2), 15); l.put(edge(f, 0, -1) | edge(f, -1, 0), OAK[2])
    s = box(x + 4, y + 4, w - 8, h - 8); l.ink(s, '2a2a46', LINE); l.tone(s, ['3a3a5c', '323252', '2a2a46', '25243e'], lambda a, b: 1.5, 2.2, (22, 6), 16); l.runs(s, 6)


def front():
    """What stands before Hilda: the anvil, and the trough."""
    l = Layer(W, H)
    # the anvil: her side of it in the dark, its face worn bright
    foot = fill([(178, 200, 1), (290, 200, 1), (280, 207), (270, 217), (274, 229), (296, 242, 1), (166, 242, 1), (188, 229), (192, 217), (186, 207)]); l.ink(foot, STEEL[5], LINE); l.tone(foot, STEEL, lambda x, y: 4.1 + (x - 180) / 46 - (y > 226) * .7 + (y < 205) * 1.6, .8, (9, 3), 30); l.tidy(foot); l.tone(edge(foot, -1, 0), STEEL, lambda x, y: 3.2); l.put({q for q in edge(foot, 1, 0)}, '3a4a72')
    horn = fill([(170, 149, 1), (150, 150), (126, 155), (106, 164), (118, 171), (138, 184), (162, 200, 1), (170, 200, 1)]); l.ink(horn, STEEL[3], LINE)
    l.tone(horn, STEEL, lambda x, y: 1.7 + (y - 152 - (168 - x) * .17) / 9.5, .7, (10, 2), 31); l.tidy(horn); l.put(edge(horn, 0, -1), STEEL[1])
    side = poly((158, 186), (308, 186), (305, 201), (164, 201)); l.ink(side, STEEL[4], LINE); l.tone(side, STEEL, lambda x, y: 3.1 + (y - 186) / 9 + (x - 158) / 110, .9, (12, 2), 32)
    face = poly((166, 148), (300, 148), (308, 186), (158, 186)); l.put(near(face), LINE); l.tone(face, STEEL, lambda x, y: 2.1 + (x - 160) / 105 + (y < 151) * .8, 1.3, (24, 2), 33); l.runs(face, 5); l.tidy(face)
    l.put({q for q in face if q[1] in (185, 186)}, STEEL[1]); l.put({q for q in edge(face, -1, 0)}, STEEL[1])
    for a, b, n in ((178, 186, 4), (219, 185, 3), (262, 186, 6), (290, 185, 3)): l.put(box(a, b, n, 1), STEEL[3])      # where a blow once missed
    l.ink(box(288, 153, 7, 6), STEEL[7], STEEL[4]); l.put(box(288, 159, 7, 1), STEEL[1])
    # the trough: half a barrel that has drunk more iron than wine
    cx, cy = 372, 182; body = fill([(317, 182, 1), (427, 182, 1), (427, 241, 1), (326, 241, 1)]); l.ink(body, OAK[3], LINE)
    for i in range(12):
        a = 317 + i * 9.6; st = {q for q in body if a <= q[0] - (q[1] - 182) * .15 * (1 - i / 6) < a + 9.6}; l.tone(st, OAK, lambda x, y: 1.5 + abs(x - 338) / 26 + (rnd(i, 3, 2) - .5) * .9 + (y > 228) * .5, 1.1, (2, 14), 40 + i); l.put(edge(st, 1, 0), OAK[5])
    for y in (203, 226):
        h = {(x, yy) for x, yy in body if 0 <= yy - y - round(((x - cx) / 54) ** 2 * -4) < 5}; l.put(near(h) & body, OAK[6]); l.tone(h, STEEL, lambda x, yy: 2.6 + abs(x - 340) / 20, .7, (6, 2), 50)
    rim = oval(cx, cy, 56, 13); l.ink(rim, OAK[2], LINE); l.tone(rim, OAK, lambda x, y: .9 + (x - 316) / 42 + (y > cy) * .4, .9, (9, 2), 52)
    w = oval(cx, cy + .5, 50, 9.6); l.put(near(w), OAK[6]); l.tone(w, WATER, lambda x, y: 3.9 - (y - cy + 9) / 9 + (x - cx) / 60, 2.0, (17, 1.6), 53); l.runs(w, 4)
    l.put({q for q in box(330, 180, 20, 1) | box(336, 184, 14, 1) | box(326, 183, 7, 1)}, 'c9783f'); l.put(box(334, 181, 9, 1), 'f2a85c')
    return l


def water(kind):
    """The trough's water with something in it (the bench's baths, bench.py's `bath`), to lie over it."""
    wet = {'fleet': 'f8f0c0 e6d98a c9b44e 9a8434 6a5a34 40382e', 'leech': 'd06a62 a8384a 7e2340 561a38 381430 220e26', 'packmule': 'f4dcae d09a58 a06c3a 70482e 4a3030 2c2028', 'finisher': '8a82c0 544a86 372f62 251f48 181434 0e0c22'}[kind].split()
    l = Layer(104, 24, (320, 171)); cx, cy = 372, 182.5; w = oval(cx, cy, 50, 9.6); l.tone(w, wet, lambda x, y: 3.9 - (y - cy + 9) / 9 + (x - cx) / 60, 2.0, (17, 1.6), 53); l.runs(w, 4)
    l.put({q for q in box(330, 180, 20, 1) | box(336, 184, 14, 1) | box(326, 183, 7, 1)}, 'c9783f'); l.put(box(334, 181, 9, 1), 'f2a85c')
    if kind == 'finisher': l.put({(350, 178), (362, 186), (381, 179), (394, 184), (376, 188), (409, 181), (345, 187)}, 'f2ecff')
    if kind == 'packmule':
        for x, y in ((395, 178), (402, 180), (408, 183), (398, 183), (390, 176)): l.put(oval(x, y, 4, 2) & w, 'fff0d0')
    return l.image()


# ---- Hilda -----------------------------------------------------------------------

AT, N = (168, 44), 128                                                    # where her picture stands, and how big it is
FAIR, COAL, LEATHER, IRON, COPPER, WOOD = S.SKINS['fair'], S.COAL, S.LEATHER, S.IRON, S.COPPER, S.WOOD


def hilda(look='low', says='set'):
    """Herself, as in her portrait, from the waist up; her hammer arm is arm()'s."""
    P.N = S.N = N
    s = S.Sitter('fair', (64, 33), 4, jaw=1, chin=.6, ridge=.2); H_ = COPPER
    # the arm she leans on the heel with, its sleeve rolled
    s.cel(S.brush([(88, 63), (101, 78), (105, 90)], 17, 15, 12), COAL, edge=(0, 2)); s.cel(S.brush([(104, 89), (110, 97), (113, 104)], 9.6, 9, 7.6), FAIR, ink=FAIR[4]); s.cel(S.brush([(99, 87), (109, 91)], 6, 6.4, 6), COAL, edge=(1, 1)); s.hand('fist', 106, 99)
    s.cel([(52, 53), (42, 56), (35, 62), (33, 76), (36, 94), (38, 124, 1), (96, 124, 1), (96, 94), (98, 76), (94, 63), (82, 57), (70, 53)], COAL, [[(78, 54), (92, 60), (100, 72), (100, 126), (86, 126), (80, 80)]], [[(38, 60), (46, 56), (49, 58), (41, 66), (37, 78), (35, 74)]],
          [(3, 2, (48, 62), (44, 74), (46, 92)), (3, 1.6, (88, 66), (86, 80), (89, 98))])
    s.neck(.6)
    s.cel([(50, 55, 1), (56, 63), (73, 63), (79, 56, 1), (83, 60), (85, 76), (90, 124, 1), (41, 124, 1), (44, 76), (47, 61)], LEATHER, [[(74, 60), (84, 57), (88, 90), (92, 126), (74, 126), (78, 86)]], [[(48, 62), (52, 60), (54, 74), (50, 92), (47, 90)]],
          lines=[(2, 2, (60, 66), (58, 82), (60, 100)), (3, 1.4, (66, 72), (67, 86), (65, 104)), (0, 1, (53, 70), (51, 84), (52, 100))])
    s.cel([(45, 92, 1), (88, 92, 1), (89, 97, 1), (45, 97, 1)], S.BROWN, edge=(1, 1))                                                   # its string, twice round
    s.face(1); s.eyes(look, '4a6a78'); s.nose(0, .2, .2, .4)
    s.brows(H_, ((-10.4, -3.2), (-6.4, -4.8), (-2, -3.6)), ((1.8, -3.8), (4.4, -4.8), (7.2, -3.4)), 2); s.mouth(says, .5); s.put({s.dot(*q) for q in ((-9, 6), (-8, 6), (-8, 7), (-7, 7), (5, 8))}, FAIR[3], s.f)
    s.cel([(49.6, 12), (59, 7.4), (71, 9), (78, 16), (77, 22, 1), (71, 15), (62, 13), (54, 15)], S.RED, [[(67, 11), (77, 16), (77, 21), (69, 15)]], lines=[(3, 1, (56, 14), (57, 10)), (3, 1, (62, 13), (64, 9)), (3, 1, (68, 14), (71, 10)), (3, 1, (73, 17), (76, 14))])
    h = s.on(IRON, [(-13.6, 11, 1), (-15.4, 0), (-13.4, -11), (-6, -18), (2, -18.6), (8.6, -13), (10, -4), (9.4, 4, 1), (7.2, 1), (6.6, -4.4, 1), (-9.6, -4.4, 1), (-10.4, 4), (-9.4, 12, 1)], [[(2, -19), (10, -12), (10, 4), (6, -4), (4, -10)]], [[(-11, -10), (-7, -15), (-5, -14), (-9, -6)]], [(3, 1, (-13.6, -5), (-2, -7), (9.6, -5)), (3, 1, (-1, -18), (-1.6, -12), (-1.6, -7))])
    s.put({s.dot(*q) for q in ((-12, -2.6), (-8, -5.6), (-3, -5.6), (3, -5.6), (7, -5), (-12.6, 4), (-11.6, 8))}, IRON[0], h)
    for x, y in ((80, 47), (82, 52), (82.6, 57.4), (81.6, 63), (79.6, 68)): s.lock(5.6, H_, (x - 3, y - 2), (x + 1, y), (x + 2.4, y + 4)); s.lock(4.6, H_, (x + 3.4, y - 1), (x + .4, y + 2), (x - 1.6, y + 4))
    return s.image()


SHOULDER, UPPER, FORE = (212, 111), 27, 27


def arm(hand, head, dark=0):
    """Her hammer arm: the hand at `hand`, the head of the hammer at `head`, both in the room's pixels."""
    l = Layer(N, N, AT)
    sx, sy = SHOULDER; hx, hy = hand; d = min(math.hypot(hx - sx, hy - sy), UPPER + FORE - 1); a = math.atan2(hy - sy, hx - sx); b = math.acos(max(-1, min(1, (UPPER ** 2 + d * d - FORE ** 2) / (2 * UPPER * d))))
    ex, ey = sx + math.cos(a + b) * UPPER, sy + math.sin(a + b) * UPPER                                                                  # the elbow, out on her right
    L = (-.55, .25, .79)
    # the hammer behind the hand
    (qx, qy), k = head, math.hypot(head[0] - hx, head[1] - hy); ux, uy = (qx - hx) / k, (qy - hy) / k
    shaft = brush([(hx - ux * 9, hy - uy * 9), (qx, qy)], 3.6, 3.6); l.ink(shaft, WOOD[1], LINE); l.put(edge(shaft, -1, 0), WOOD[0]); l.put(edge(shaft, 1, 0), WOOD[2])
    block = poly(*[(qx + ux * i - uy * j, qy + uy * i + ux * j) for i, j in ((-4, -8), (4, -8), (4, 5), (1.5, 9), (-1.5, 9), (-4, 5))]); l.ink(block, IRON[2], LINE); l.put({q for q in block if (q[0] - 1, q[1] - 1) not in block or (q[0], q[1] - 1) not in block}, IRON[0]); l.put({q for q in block if (q[0] + 1, q[1] + 1) in block and (q[0] - 2, q[1] - 2) in block}, IRON[1]); l.put(edge(block, 0, 1), IRON[3])
    t = tube([(ex, ey), ((ex + hx) / 2, (ey + hy) / 2), (hx, hy)], 10.5, 11, 8); m = set(t); l.put(near(m), FAIR[4]); l.tone(m, FAIR[:4], lambda x, y: .35 + (1 - lit(t[x, y], L)) * 2.3); l.tidy(m)
    t = tube([(sx, sy), ((sx + ex) / 2 - 1, (sy + ey) / 2), (ex, ey), (ex + (hx - ex) * .2, ey + (hy - ey) * .2)], 15, 17, 16, 14); m = set(t); l.put(near(m), LINE); l.tone(m, COAL, lambda x, y: .35 + (1 - lit(t[x, y], L)) * 2.5, .5, (4, 4), 3); l.tidy(m)
    cx, cy = ex + (hx - ex) * .26, ey + (hy - ey) * .26; t = tube([(cx - (hx - ex) * .07, cy - (hy - ey) * .07), (cx + (hx - ex) * .07, cy + (hy - ey) * .07)], 15.5, 15.5); m = set(t); l.put(near(m), LINE); l.tone(m, COAL, lambda x, y: -.1 + (1 - lit(t[x, y], L)) * 2.3); l.tidy(m)
    grip = ['..eeeee...', '.eaabbbee.', 'eabbbbbcce', 'ebeeeeebce', 'eaabbbdcce', 'ebdddddbce', 'eaabbbdcce', 'ebdddddcce', '.eabbbdce.', '..edddcce.', '...eeeee..']
    l.stamp(round(hx) - 5, round(hy) - 5, '\n'.join(grip), dict(zip('abcde', FAIR)))
    return l.image()


def warmed(im, top, foot):
    """The same, as the hot iron lights it from under: three flat steps of it, strongest low down and on what looks at it."""
    out = im.copy(); d, e = im.load(), out.load()
    for y in range(im.height):
        k = max(0, min(1, (y - top) / (foot - top)))
        for x in range(im.width):
            p = d[x, y]
            if not p[3] or sum(p[:3]) < 150: continue
            n = (.10, .2, .32, .44)[min(3, int(k * 4))]; light = (255, 176, 92) if sum(p[:3]) > 330 else (214, 96, 62)
            e[x, y] = tuple(round(min(255, a * (1 + n * .25) * (1 - n) + b * n)) for a, b in zip(p[:3], light)) + (255,)
    return out


def dusk(im, k=.24):
    """What the smithy's dark takes of it when nothing glows near."""
    out = im.copy(); e = out.load()
    for y in range(im.height):
        for x in range(im.width):
            p = e[x, y]
            if p[3]: e[x, y] = tuple(round(a * (1 - k) + b * k) for a, b in zip(p[:3], (40, 24, 58))) + (255,)
    return out


PLACES = (-34, 0, 34)                                                     # where a blow may fall, from the iron's middle
REST = ((201, 138), (216, 124))


def arms():
    """At rest, then over each place of the iron: lifted, and on it."""
    out = [arm(*REST)]
    for x in PLACES:
        x += ANVIL[0]; out += [arm((x - 17, 126), (x - 6, 110)) if x > 200 else arm((x - 20, 127), (x - 1, 134)), arm((x - 15, 138), (x - 2, 154))]   # (over the near end it stays low: her sleeve would hide it)
    return out


# ---- what the hero holds ---------------------------------------------------------

def sledge():
    """The second hammer: hung over a place, drawn back, and on the iron. Its face lands at the middle of its foot."""
    out = []
    for (hx, hy), (tx, ty), deg in (((40, 34), (104, 150), -10), ((62, 20), (128, 128), -34), ((38, 62), (108, 158), 0)):
        l = Layer(130, 130)
        s = brush([(hx + 3, hy), ((hx + tx) / 2 + 3, (hy + ty) / 2), (tx, ty)], 6, 5.6, 7); l.ink(s, WOOD[1], LINE); l.put(edge(s, -1, 0), WOOD[0]); l.put(edge(s, 1, 0) | edge(s, 0, 1), WOOD[2])
        T_ = lambda q: turn([q], deg, (hx, hy))[0]
        b = poly(*[T_(q) for q in ((-15, -10), (15, -10), (17, -7), (17, 7), (15, 10), (-15, 10), (-17, 7), (-17, -7))]); l.ink(b, IRON[2], LINE); l.tone(b, [IRON[0], IRON[1], IRON[2], '5f5d76', IRON[3]], lambda x, y: 1.3 + (y - hy) / 7 + (x - hx) / 24, .9, (7, 2), 60); l.tidy(b)
        l.put(edge(b, 0, -1), IRON[0]); l.put(edge(b, 0, 1), '3b3852')
        for i in (-11, 11): l.put(poly(*[T_(q) for q in ((i - .5, -9), (i + .5, -9), (i + .5, 9), (i - .5, 9))]), IRON[3])
        w = poly(*[T_(q) for q in ((-3, -11), (5, -11), (5, -8), (-3, -8))]); l.ink(w, WOOD[1], LINE)
        out.append(l.image())
    return out


def tongs():
    """Their jaws at the iron's near end, their reins off down to the left."""
    l = Layer(96, 110)
    for a, b, k in (([(92, 15), (80, 14), (70, 20), (56, 40), (34, 74), (4, 116)], 4.4, 2), ([(93, 21), (80, 24), (72, 27), (64, 46), (48, 80), (26, 118)], 4.4, 1)):
        m = brush(a, b - 1, b + 1.4, b, b, b); l.ink(m, IRON[k], LINE); l.put(edge(m, -1, 0) | edge(m, 0, -1), IRON[k - 1]); l.put(edge(m, 1, 0), IRON[3])
    r = oval(71, 23, 4, 4); l.ink(r, IRON[1], LINE); l.put(oval(70.4, 22.4, 1.6, 1.6), IRON[0])
    return l.image()


# ---- the irons -------------------------------------------------------------------

LONG, DEEP = 120, 50                                                      # an iron's picture on the anvil; standing up it is LONG x 64
FLAT = .72                                                                # how much of its height one sees of what lies there
BAR = (46, 4.6)


def spline(pts):
    """A value along 0..1 from a few of them: [(where, value), ...]."""
    def f(s):
        for (a, u), (b, v) in zip(pts, pts[1:]):
            if s <= b: t = (s - a) / (b - a or 1); t = t * t * (3 - 2 * t); return u * (1 - t) + v * t
        return pts[-1][1]
    return f


TURN, ROUND = 146, 112                                                  # how far round each side of a horseshoe goes from its toe, and how long it is


def bent(go, n=64):
    """A bar bent both ways from its middle, as far along it as it has been struck: a horseshoe's line, heel to heel, its toe to us."""
    long_ = sum(go(i / n) for i in range(n + 1)) / (n + 1); step = (2 * BAR[0] * (1 - long_) + ROUND * long_) / n; out = {n // 2: (0, 0)}
    for side in (1, -1):
        x = y = a = 0
        for i in range(1, n // 2 + 1):
            s = .5 + side * i / n; a += math.radians(TURN) / (n / 2) * go(s) * (1.25 if i < n * .2 else .8 if i < n * .4 else 1.05); x += math.cos(a) * step * side; y -= math.sin(a) * step; out[n // 2 + side * i] = (x, y)
    low = min(y for x, y in out.values()) / 2
    return [(out[i][0], out[i][1] - low) for i in range(n + 1)]


# The cock on the roof: how high it goes and how low, from its beak to its tail; COCKS_CUTS takes the rest out of that.
COCK = [(-47, -13, -11), (-41, -17, -10), (-38, -20, -9), (-36, -26, -5), (-33, -28, -1), (-29, -28, 0), (-26, -27, 3), (-23, -22, 7), (-20, -14, 10), (-15, -7, 14), (-8, -3, 16), (0, -2, 17), (7, -5, 16), (12, -12, 13), (16, -21, 11), (21, -27, 9), (28, -29, 8), (35, -28, 8), (41, -23, 8), (45, -15, 8), (48, -4, 6)]
COCKS_CUTS = [[(-16, 1), (-4, 8), (9, 5), (17, -3), (17, 0), (9, 8), (-4, 11)], [(50, -14), (40, -19), (27, -17), (18, -8), (27, -13), (40, -14), (50, -8)], [(50, -3), (40, -8), (29, -6), (20, 1), (29, -2), (40, -3), (50, 3)],
              [(-36, -30), (-34, -23), (-32, -30)], [(-31, -30), (-29, -23), (-27, -30)], [(-39, -9), (-36, -12), (-34, -3), (-39, -2)]]


def col(i):
    pts = [((q[0] + 47) / 95, q[i]) for q in COCK]
    def f(s):
        for (a, u), (b, v) in zip(pts, pts[1:]):
            if s <= b: return u + (v - u) * (s - a) / (b - a)
        return pts[-1][1]
    return f


# Each: its middle line and half its width along it, 0 at the tongs; what is punched through it, and the last blows that do it; the places struck.
IRONS = {
    'hinge': dict(line=lambda s: (-50 + 102 * s, 0), half=spline([(0, 7), (.06, 9), (.12, 8), (.16, 6), (.2, 8), (.7, 4.2), (.78, 3.4), (.84, 8), (.9, 9), (.96, 4), (1, .6)]),
                  holes=[(-44, 0, 3.6), (-20, 0, 2), (2, 0, 2), (22, 0, 1.8)], blows=[1, 0, 0, 2, 2, 1, 0, 2, 1, 2]),
    'horseshoe': dict(bend=True, line=lambda s: bent(lambda _: 1)[round(s * 64)], half=spline([(0, 4.4), (.05, 6), (.3, 6.8), (.5, 8), (.7, 6.8), (.95, 6), (1, 4.4)]),
                      holes=[(*bent(lambda _: 1)[i], 1.4) for i in (9, 16, 23, 41, 48, 55)], blows=[1, 0, 2, 0, 2, 1, 0, 2, 0, 2]),
    'scythe': dict(line=lambda s: (-52 + 106 * s, 15 - 34 * math.sin(math.pi * min(1, max(0, s * .92 + .02))) ** .9 + 12 * s * s), half=spline([(0, 3), (.05, 3.4), (.1, 4), (.14, 9), (.3, 9.4), (.6, 7.4), (.85, 4), (1, .5)]),
                   holes=[], rib=True, blows=[0, 1, 2, 2, 1, 0, 1, 2, 2, 1, 0, 2]),
    'clapper': dict(line=lambda s: (-50 + 102 * s, 0), half=spline([(0, 6), (.05, 9), (.11, 9), (.16, 4.4), (.2, 3.4), (.55, 4), (.66, 6), (.74, 13), (.8, 15), (.86, 13), (.91, 5), (.95, 4.4), (1, 3)]),
                    holes=[(-42, 0, 4.4)], blows=[0, 0, 1, 2, 1, 2, 2, 0, 1, 2, 1, 2]),
    'weathercock': dict(line=lambda s: (col(0)(s), (col(1)(s) + col(2)(s)) / 2), half=lambda s: max(.6, (col(2)(s) - col(1)(s)) / 2), upright=True,
                        holes=[(-34, -17, 1.3)], cuts=COCKS_CUTS, rod=True,
                        blows=[1, 1, 2, 0, 2, 1, 0, 2, 0, 1, 2, 2, 0, 1]),
}
DAILY = list(IRONS)                                                       # what hangs on her beam, and lies in her window


def standing(wide, top, foot):
    """A shape seen from the front, from its height and its foot along it."""
    return dict(upright=True, line=lambda s: (wide * (2 * s - 1), (top(s) + foot(s)) / 2), half=lambda s: max(.6, (foot(s) - top(s)) / 2))


# What a smith's own pieces begin with (trades.json's `irons`): a blade, a helm's shell, the iron of a shield...
IRONS.update({
    'blade': dict(line=lambda s: (-54 + 109 * s, 0), half=spline([(0, 2.4), (.14, 2.6), (.17, 9), (.24, 8), (.7, 7), (.9, 5.4), (1, .5)]), holes=[], rib=True, blows=[1, 2, 0, 1, 2, 2, 1, 0, 1, 2, 0, 2]),
    'axehead': dict(line=lambda s: (-46 + 86 * s, 2 + 3 * s * s), half=spline([(0, 11), (.06, 12.4), (.3, 9), (.5, 11), (.76, 19), (.95, 29), (1, 26)]), holes=[(-30, 2, 5.6)], rib=True, blows=[0, 2, 2, 1, 2, 0, 2, 1, 2, 2]),
    'spearhead': dict(line=lambda s: (-50 + 104 * s, 0), half=spline([(0, 5.4), (.2, 5.8), (.3, 3.6), (.37, 4.4), (.5, 14), (.58, 15), (.8, 8.4), (1, .5)]), holes=[(-42, 0, 1.8)], blows=[0, 2, 1, 2, 0, 1, 2, 1, 2, 2]),
    'ploughshare': dict(line=lambda s: (-48 + 100 * s, -9 + 18 * s), half=spline([(0, 12), (.06, 14), (.4, 17), (.7, 11), (1, .7)]), holes=[(-36, -6, 2.6), (-16, -3, 2.6)], rib=True, blows=[0, 1, 1, 2, 2, 0, 1, 2, 1, 2]),
    'helm': dict(**standing(40, lambda s: 2 - 31 * math.sin(math.pi * (.07 + .86 * s)) ** .72, lambda s: 15 + 3 * math.sin(math.pi * s)), holes=[(-31, 2, 1.5), (31, 2, 1.5)], cuts=[[(-23, -3), (23, -3), (20, 3), (5, 4), (4, 22), (-4, 22), (-5, 4), (-20, 3)]], blows=[1, 1, 0, 2, 1, 0, 2, 1, 2, 0, 1, 1]),
    'cuff': dict(line=lambda s: (-46 + 92 * s, 0), half=spline([(0, 17), (.05, 18), (.45, 11), (.6, 12), (.94, 21), (1, 20)]), holes=[(-41, -11, 1.7), (-41, 11, 1.7), (-14, -7, 1.5), (-14, 7, 1.5), (40, -14, 1.7), (40, 14, 1.7)], blows=[1, 0, 2, 1, 1, 0, 2, 2, 0, 1]),
    'plate': dict(**standing(38, spline([(0, -10), (.08, -14), (.2, -28), (.34, -28), (.5, -17), (.66, -28), (.8, -28), (.92, -14), (1, -10)]), spline([(0, 15), (.12, 21), (.5, 27), (.88, 21), (1, 15)])), holes=[(-31, 12, 1.5), (31, 12, 1.5), (-18, -22, 1.5), (18, -22, 1.5)], blows=[1, 0, 2, 1, 1, 0, 2, 1, 0, 2, 1, 1]),
    'boss': dict(line=lambda s: (-32 + 64 * s, 0), half=lambda s: 30 * max(.002, 1 - (2 * s - 1) ** 2) ** .5, holes=[(24 * math.cos(a), 24 * math.sin(a), 1.6) for a in (.5, 1.57, 2.64, 3.64, 4.71, 5.78)], blows=[1, 0, 2, 1, 0, 2, 1, 1, 0, 2, 1]),
    'band': dict(line=lambda s: (-52 + 104 * s, 0), half=spline([(0, 6), (.05, 8), (.5, 6.4), (.95, 8), (1, 6)]), holes=[(x, 0, 1.9) for x in (-43, -22, 0, 22, 43)], blows=[1, 0, 2, 0, 2, 1, 0, 2]),
    'buckle': dict(line=lambda s: (-32 + 64 * s, 0), half=spline([(0, 18), (.08, 23), (.92, 23), (1, 18)]), holes=[], cuts=[[(-20, -14), (22, -14), (22, -3), (-20, -3)], [(-20, 3), (22, 3), (22, 14), (-20, 14)]], blows=[1, 0, 2, 1, 0, 2, 1, 2]),
})


def moved(blows, done):
    """How far each part of the iron has come after `done` blows: where it is struck, it gives."""
    bump = lambda s, k: math.exp(-((s - (.17, .5, .83)[k]) / .17) ** 2) + .012
    return lambda s: sum(bump(s, k) for k in blows[:done]) / sum(bump(s, k) for k in blows)


def outline(it, done, n=64):
    """The iron's edge after so many blows, lying from left to right round its middle: the near side of its line, then back along the far one."""
    go = moved(it['blows'], done) if done < len(it['blows']) else lambda s: 1
    line, half, top, foot = it['line'], it['half'], [], []
    fresh = it['blows'][max(0, done - 2):done] if done < len(it['blows']) else []
    swell = lambda s: sum((1.4, 3)[i + 2 - len(fresh)] * math.exp(-((s - (.2, .5, .8)[k]) / .085) ** 2) for i, k in enumerate(fresh))     # the metal spreads under the last two blows
    if it.get('bend'):                                                     # bent where it is struck, and drawn wide there
        pts = bent(go, n)
        for i, (x, y) in enumerate(pts):
            s = i / n; (p, q), (u, v) = pts[max(0, i - 1)], pts[min(n, i + 1)]; k = math.hypot(u - p, v - q) or 1; h = BAR[1] * (1 - go(s)) + half(s) * go(s); nx, ny = (v - q) / k, -(u - p) / k
            top.append((x + nx * h, y + ny * h)); foot.append((x - nx * h, y - ny * h))
        return top + foot[::-1]
    for i in range(n + 1):
        s = i / n; g = go(s); (x, y), (u, v) = line(s), line(min(1, s + .01)); (p, q) = line(max(0, s - .01)); k = math.hypot(u - p, v - q) or 1
        nx, ny = (0, -1) if it.get('upright') else ((v - q) / k, -(u - p) / k)
        h = BAR[1] * (1 - g) + half(s) * g + swell(s); x, y = (-BAR[0] + 2 * BAR[0] * s) * (1 - g) + x * g, y * g; nx, ny = nx * g, -(1 - g) + ny * g
        top.append((x + nx * h, y + ny * h)); foot.append((x - nx * h, y - ny * h))
    return top + foot[::-1]


def iron(name, done):
    """An iron as it lies on the anvil after so many blows: a tone and how soon it cools, for each pixel."""
    it = IRONS[name]; last = len(it['blows']); mid = (LONG / 2, DEEP / 2)
    put = lambda q: (mid[0] + q[0], mid[1] + q[1] * FLAT)
    m = poly(*[put(q) for q in outline(it, done)]); deep = 3; under_ = set().union(*[shift(m, 0, i) for i in range(1, deep + 1)]) - m
    left = last - done
    holes = set()
    if left < 3:
        for x, y, r in it['holes'][:len(it['holes']) if left < 2 else len(it['holes']) // 2 + 1]: cx, cy = put((x, y)); holes |= oval(cx, cy, r + .3, (r + .3) * .8)
    for i, cut in enumerate(it.get('cuts', [])):
        if left <= (4, 3, 2, 1, 1, 1)[i]: holes |= poly(*[put(q) for q in cut])
    if it.get('rod') and left < 5: r = box(round(mid[0]) - 3, round(mid[1] + 14 * FLAT), 4, 9 - left); m |= r; under_ |= set().union(*[shift(r, 0, i) for i in range(1, deep + 1)]) - m
    holes &= m; tone, cool = {}, {}
    depth, ring, k = {}, m - holes, 0
    while ring: e = {q for q in ring if near({q}) - ring}; depth.update(dict.fromkeys(e, k)); ring = ring - e; k += 1
    for q in under_: tone[q] = 1
    for q in edge(under_, 0, 1): tone[q] = 0
    for (x, y), d in depth.items():
        t = 3
        if d == 0 and ((x - 1, y) not in m or (x, y - 1) not in m): t = 5
        elif d == 0 and ((x + 1, y) not in m): t = 2
        elif d == 1 and ((x, y - 2) not in m): t = 4
        if (x, y - 1) in holes: t = 5
        tone[x, y] = t
    for q in holes: tone[q] = 0
    # the last blows' faces: a flat each, lit on one side
    for i, k_ in list(enumerate(it['blows'][:done]))[-7:]:
        a = mid[0] + PLACES[k_] * (.7 if it.get('bend') else 1) + (rnd(i, 1, 5) - .5) * 22; ys = [y for x, y in depth if x == round(a)]; b = (sum(ys) / len(ys) if ys else mid[1]) + (rnd(i, 2, 5) - .5) * 7; f = oval(a, b, 5.4, 3) & {q for q, d in depth.items() if d > 0}
        for q in f: tone[q] = 4 if (q[0] - 1, q[1] - 1) in f or (q[0], q[1] + 1) in f else 3
        for q in edge(f, 1, 1): tone[q] = 2
    if it.get('rib'):                                                     # a blade's back, left thick, and its edge drawn thin
        for (x, y), d in depth.items():
            if (x, y + 3) not in m and left < 6 and x > 24: tone[x, y] = 5 if d == 0 else 4
    for (x, y), t in tone.items(): cool[x, y] = min(3, int((x < 20) * 1.2 + (x < 12) * 1 + abs(x - mid[0] - 6) / 34 + (depth.get((x, y), 0) < 1) * .8 + ((x, y) in under_) * .6))
    line = near(set(tone)); im = Image.new('RGBA', (LONG, DEEP)); d = im.load()
    for x, y in line:
        if 0 <= x < LONG and 0 <= y < DEEP: d[x, y] = (7 * 32, 0, 0, 255)
    for (x, y), t in tone.items():
        if 0 <= x < LONG and 0 <= y < DEEP: d[x, y] = (t * 32, cool[x, y] * 64, 0, 255)
    return im


def grip(im):
    """Where the tongs have an iron: the end of it that lies to the left."""
    d = im.load(); x = min(i for i in range(im.width) for j in range(im.height) if d[i, j][3]) + 1; ys = [j for j in range(im.height) for i in (x, x + 1, x + 2) if d[i, j][3]]
    return [x + 4, round(sum(ys) / len(ys))]


# What a tone (0 the deepest to 5 the lightest; 7 the line round it) is at each heat: black, a dull red, cherry, orange, straw, white, and burning.
HEATS = ['1d1b31 2f2c44 46435c 625f78 7f7d93 a5a3b4', '27172c 46202f 682a33 84363a 9a463f b95d4a', '4a1630 7f2232 b02f32 cf4232 e65b38 f58453', '7a2330 b93d2d e1602b f5822f ffa243 ffc46c',
         '9c3a2a d9702a f9a53a ffc652 ffdc78 fff0ae', 'c8692c f7ae45 ffda76 fff0ae fffbdc ffffff', 'f09a3c ffdc78 fff6cc ffffff ffffff ffffff']
LINES = ['141226', '1d1024', '33102a', '541a2b', '6e2a28', '8f4528', 'c2702c']


def heats():
    im = Image.new('RGBA', (8, len(HEATS)))
    for y, row in enumerate(HEATS):
        for x, c in enumerate(row.split()): im.putpixel((x, y), rgb(c) + (255,))
        for x in (6, 7): im.putpixel((x, y), rgb(LINES[y]) + (255,))
    return im


# As it is when it has cooled: a poor one, a good one, and one to sign.
DONE = [('5a4a58 473a4c 33293e 241c30', '18122a'), ('b9b6c4 8d8a9f 625f78 413e57', '1a1730'), ('f4f1ec c0c6d4 8a92ac 52587a', '1a1a38')]


def made(name, grade, k=1.0, wide=LONG, high=64, thread=False):
    """What came of it, held up (or hung by a `thread`): the poor one is a little out of true."""
    it = IRONS[name]; l = Layer(wide, high); light, line = DONE[grade]; c = light.split(); g = len(it['blows']) - (2 if grade == 0 else 0)
    off = (lambda x, y: (x, y + math.sin(x / 13) * 2.4 * k)) if grade == 0 else (lambda x, y: (x, y))
    put = lambda q: (wide / 2 + off(*q)[0] * k, high / 2 + off(*q)[1] * k)
    m = poly(*[put(q) for q in outline(it, g)])
    if it.get('rod'): a, b = put((-2, 12)); m |= box(round(a) - round(1.6 * k), round(b), max(1, round(4 * k)), round(13 * k))
    holes = set()
    for x, y, r in it['holes']: a, b = put((x, y)); holes |= oval(a, b, max(.75, r * k), max(.75, r * k))
    for cut in it.get('cuts', []) if k > .3 else []: holes |= poly(*[put(q) for q in cut])
    m -= holes
    if thread: x = round(wide / 2); y = min([b for a, b in m if a == x] or [high // 2]); l.put(box(x, 0, 1, y), '8a7468')
    l.ink(m, c[1], line)
    if k > .3:
        l.tone(m, c, lambda x, y: 1.1 + (y - high / 2) / (22 * k) * .5, 1.5 if grade < 2 else .9, (7, 3), 70 + grade); l.tidy(m)
        if it.get('rib'): thin = {(x, y) for x, y in m if (x, y + round(6 * k)) not in m and x > wide * .2}; l.put(thin, c[0]); l.put(edge(thin, 0, -1), c[2])
    l.put({q for q in edge(m, -1, 0) | edge(m, 0, -1)}, c[0]); l.put(edge(m, 1, 0) | edge(m, 0, 1), c[2 if k > .3 else 2])
    return l.image()


# As small as they hang on her wall and lie in her window: too small for the outlines above but for two.
SMALL = {
    'hinge': """
.oooooooo.....
oaaaaaaabooo..
oa.a.a.bbbbbo.
obbbbbbccooo..
.oooooooo.....""",
    'horseshoe': """
.oo...oo.
oabo.oabo
obo...obo
oao...obo
oao...obo
oabo.obco
.obbbbco.
..obcco..
...ooo...""",
    'weathercock': """
..o.o.......ooo.
.oaao.....ooaabo
oaaabo...obbboo.
.ooabbo.oabbbbbo
..oabbboobbboo..
..oabbbbbbbbbbbo
...obbbbbbbccoo.
....obbbbccoo...
.....oobcoo.....
.......obo......
.......obo......
.......ooo......"""}


def small(name, grade):
    if name not in SMALL: return made(name, grade, .17, 24, 16)
    rows = SMALL[name].strip('\n').split('\n'); l = Layer(24, 16); light, line = DONE[grade]; c = light.split()
    l.stamp((24 - len(rows[0])) // 2, (16 - len(rows)) // 2, SMALL[name].strip('\n'), {'o': line, 'a': c[0], 'b': c[1], 'c': c[2]}); return l.image()


def ready():
    """The second hammer as it waits by the anvil, on its head, and the tag on what is for sale."""
    l = Layer(18, 30); s = brush([(12, 2), (8.6, 22)], 2.6, 2.6, 3); l.ink(s, WOOD[1], LINE); l.put(edge(s, -1, 0), WOOD[0]); l.put(edge(s, 1, 0), WOOD[2])
    b = box(2, 20, 13, 8) - {(2, 20), (14, 20), (2, 27), (14, 27)}; l.ink(b, IRON[2], LINE); l.put(edge(b, 0, -1) | edge(b, -1, 0), IRON[0]); l.put(box(3, 21, 11, 2), IRON[1]); l.put(edge(b, 0, 1) | edge(b, 1, 0), IRON[3]); l.put(box(4, 21, 1, 6) | box(12, 21, 1, 6), IRON[3]); return l.image()


def tag():
    """Its price, on the cloth under it."""
    l = Layer(4, 3); l.put(box(0, 0, 4, 3), 'd9c9a8'); l.put(box(0, 0, 3, 2), 'f2e8cf'); l.put({(1, 1)}, '5a4038'); return l.image()


def cloth():
    """The red cloth behind it, over the panes."""
    l = Layer(12, 10); m = box(0, 0, 12, 10); l.tone(m, ['8e2f45', '6f2440', '541c38', '3c1630'], lambda x, y: .6 + y / 5 + (x % 4 == 2) * .8); l.put(edge(m, 0, -1), 'a94152'); return l.image()


def chalk(name, k=1.0, wide=LONG, high=64):
    """Its shape in chalk, by a hand that has drawn it before."""
    it = IRONS[name]; l = Layer(wide, high); put = lambda q: (wide / 2 + q[0] * k, high / 2 + q[1] * k); m = poly(*[put(q) for q in outline(it, len(it['blows']))])
    if it.get('rod'): a, b = put((-2, 12)); m |= box(round(a) - round(1.6 * k), round(b), max(1, round(4 * k)), round(13 * k))
    for cut in it.get('cuts', []): m -= poly(*[put(q) for q in cut])
    e = edge(m, 1, 0) | edge(m, -1, 0) | edge(m, 0, 1) | edge(m, 0, -1)
    for q in e: l.put({q}, CHALKED if noise(q[0] / 5, q[1] / 5, 80) < .34 else CHALK)
    for x, y, r in it['holes'] if k > .6 else []: a, b = put((x, y)); o = oval(a, b, r + .6, r + .6); l.put(o - {q for q in o if not near({q}) - o}, CHALKED)
    return l.image()


# ---- the fire, the cloud, the light ----------------------------------------------

def flames():
    """Behind the iron: a fire well fed, its tongues one before the other."""
    out = []
    for f in range(8):
        l = Layer(124, 50, (4, 74)); t = f / 8 * math.tau
        for k, c in ((1.0, 'd8592b'), (.8, EMBER[2]), (.56, EMBER[1]), (.3, EMBER[0])):
            for i in range(11):
                x = 11 + i * 11 + math.sin(i * 2.3) * 3.4; big = 21 + 22 * rnd(i, 1, 9) - abs(x - 66) / 6; h = big * (.74 + .26 * math.sin(t * (1 + i % 2) + i * 1.9)) * k; lean = (math.sin(t + i * 1.3) * 3.4 + (66 - x) / 22) * k; w = (4.6 + 2.6 * rnd(i, 2, 9)) * (.4 + .6 * k)
                l.put(fill([(x - w, 124, 1), (x - w * 1.05, 124 - h * .22), (x - w * .42 + lean * .2, 124 - h * .58), (x + lean, 124 - h, 1), (x + w * .36 + lean * .7, 124 - h * .62), (x + w * 1.08, 124 - h * .26), (x + w, 124, 1)]), c)
        for i in range(5):                                                   # what gets away from it
            x = 22 + i * 22 + math.sin(i * 1.7) * 6; u = (f / 8 + rnd(i, 4, 9)) % 1; y = 104 - 28 * u - 6 * rnd(i, 5, 9)
            if u < .8: l.put(oval(x + math.sin(u * 6 + i) * 2, y, 1.7 - u * 1.3, 2.4 - u * 1.8), EMBER[2] if u < .4 else 'd8592b')
        out.append(l.image())
    return out


def embers():
    """The coals that lie over the iron's near side: it is in the fire, not on it."""
    out = []
    for f in range(4):
        l = Layer(124, 22, (4, 110)); m = {q for q in fill([(4, 131, 1), (4, 124), (20, 121), (44, 124), (70, 121), (96, 124), (116, 121), (128, 124), (128, 131, 1)])}
        coals(l, m, f, 7); out.append(l.image())
    return out


def puff(r, seed):
    """A breath of steam, in three tones, its heads to the light."""
    k = math.ceil(r) * 2 + 8; l = Layer(k, k); c = k / 2; parts = [(0, 0, .62)] + [(math.cos(a) * .48, math.sin(a) * .44, .34 + .16 * rnd(i, 1, seed)) for i in range(6) for a in [i * 1.05 + rnd(i, 2, seed)]]
    m = set().union(*[oval(c + x * r, c + y * r, q * r, q * r * .92) for x, y, q in parts]); l.tone(m, ['f6f1ee', 'd9d2de', 'aea6c2', '857da3'], lambda x, y: .7 + (x - c) / r * .7 + (y - c) / r * 1.3, .8, (r / 2.4, r / 3), seed); l.runs(m, 2); l.tidy(m)
    return l.image()


def light():
    """What the iron throws round it, in four flat rings: laid over by adding (Lights' way)."""
    im = Image.new('RGBA', (220, 130)); d = im.load()
    for y in range(130):
        for x in range(220):
            q = math.hypot((x - 109.5) / 108, (y - 64.5) / 63); n = 4 - int(q * 4) if q < 1 else 0
            if n: d[x, y] = (255, 150, 60, (0, 14, 30, 50, 72)[n])
    return im


def ring():
    """The chalk run round whichever of the five irons the one in hand is like now."""
    l = Layer(14, 17); m = box(1, 1, 12, 15) - {(1, 1), (12, 1), (1, 15), (12, 15)}; l.put(m - (box(2, 2, 10, 13)), 'fff0b0'); return l.image()


# ---- the sheets ------------------------------------------------------------------

def pack(name, pieces, folder, wide=1024, more={}):
    """Many pictures in one, a clear pixel round each, and where each lies, as WorldArt reads it."""
    def clear(im): out = Image.new('RGBA', (im.width + 2, im.height + 2)); out.paste(im, (1, 1)); return out
    pieces = {k: ([clear(i) for i in ims], (foot[0] + 1, foot[1] + 1)) for k, (ims, foot) in pieces.items()}; wide += 16
    x = y = row = 0; placed, about = [], {}
    for key in sorted(pieces, key=lambda k: (-pieces[k][0][0].height, k)):
        ims, foot = pieces[key]; w, h = ims[0].size
        if x and x + w * len(ims) > wide: x, y, row = 0, y + row, 0
        if w * len(ims) > wide: raise SystemExit(key + ' is wider than a sheet')
        for i, im in enumerate(ims): placed.append((im, x + i * w, y))
        about[key] = {'at': [x, y, w, h], 'frames': len(ims), 'foot': list(foot), **more.get(key, {})}; x, row = x + w * len(ims), max(row, h)
    whole = Image.new('RGBA', (max(a + im.width for im, a, _ in placed), y + row))
    for im, a, b in placed: whole.paste(im, (a, b))
    whole.save(os.path.join(folder, name + '.png'), optimize=True)
    with open(os.path.join(folder, name + '.json'), 'w', encoding='utf-8') as out: out.write('{\n' + ',\n'.join('  %s: %s' % (json.dumps(k), json.dumps(about[k])) for k in sorted(about)) + '\n}\n')


LOOKS = [('low', 'set'), ('calm', 'set'), ('side', 'calm'), ('shut', 'set'), ('smile', 'smile')]   # at the iron, at you, at the fire, a wince, pleased


def pieces():
    body, limbs = [hilda(*q) for q in LOOKS], arms(); out = {
        'hilda': ([dusk(i) for i in body], (0, 0)), 'hilda_lit': ([warmed(i, 20, 106) for i in body], (0, 0)),
        'arm': ([dusk(i) for i in limbs], (0, 0)), 'arm_lit': ([warmed(i, 40, 112) for i in limbs], (0, 0)),
        'sledge': ([dusk(i, .2) for i in sledge()], (38, 72)), 'tongs': ([dusk(tongs(), .14)], (92, 18)), 'fire': (flames(), (0, 0)), 'embers': (embers(), (0, 0)),
        'ready': ([ready()], (8, 29)), 'tag': ([tag()], (2, 3)), 'cloth': ([cloth()], (7, 5)), 'ring': ([ring()], (0, 0))}
    for kind in ('fleet', 'leech', 'packmule', 'finisher'): out['water_' + kind] = ([water(kind)], (0, 0))
    for i, r in enumerate((5, 9, 14, 20)): im = puff(r, 90 + i); out['puff_%d' % i] = ([im], (im.width // 2, im.height // 2))
    for name in IRONS:
        out[name] = ([made(name, g) for g in range(3)], (LONG // 2, 32)); out[name + '_chalk'] = ([chalk(name)], (LONG // 2, 32))
    for name in DAILY:
        out[name + '_hung'] = ([made(name, g, .44, 54, 32, True) for g in range(3)], (27, 16)); out[name + '_want'] = ([chalk(name, .44, 54, 32)], (27, 16))
        out[name + '_small'] = ([small(name, g) for g in range(3)], (12, 8))
    return out


if __name__ == '__main__':
    folder = sys.argv[1] if len(sys.argv) > 1 else WORLD
    l = room(); im = l.image().convert('RGB'); im.save(os.path.join(folder, 'hands_forge_room.png'), optimize=True); ruin().image().convert('RGB').save(os.path.join(folder, 'hands_forge_ruin.png'), optimize=True)
    both = pieces(); both['front'] = ([front().image().crop((100, 140, W, H))], (0, 0))
    pack('hands_forge', both, folder)
    irons = {n: ([iron(n, i) for i in range(len(IRONS[n]['blows']) + 1)], (LONG // 2, DEEP // 2)) for n in IRONS}
    pack('hands_irons', irons, folder, 1840, {n: {'blows': IRONS[n]['blows'], 'grips': [[q + 1 for q in grip(i)] for i in irons[n][0]]} for n in IRONS})
    heats().save(os.path.join(folder, 'hands_heats.png'))
    light().save(os.path.join(folder, 'hands_forge_light.png'), optimize=True)
