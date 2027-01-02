"""A brew at Vex's cauldron, from close by (features/trade_alchemy/brew_screen.gd): her hearth, whose ceiling has seen things; herself
from the waist up; the cauldron, what goes on in it (drawn white, the brew's own colour is laid on in the game), the flame low and high,
the spoon, with our arm and without; the jars, and what is in those of her own shelf.

python -B brewery.py [folder]: draws brewery_wall.png, brewery_table.png, brewery.png and .json again from nothing, in assets/world/.
python -B brewery.py look OUT.png lays two moments of it together."""
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[0:0] = [HERE + '/../portraits', HERE + '/../opening']  # before this folder: its kit.py is another
import kit as P
import sitter as S
from brushes import *
from PIL import Image
from hands_forge import EMBER, LINE, OAK, STEEL, WALL, WORLD, courses, pack
from mine_things import glove, rod, sleeve

W, H = 427, 240
TABLE = 168                                                               # the table's far edge
POT = (205, 104)                                                          # the middle of what is in the cauldron
HEARTH = (205, 160)
SHELVES = (58, 90, 122)                                                   # the boards the bottles found stand on
IRON = '9a93a8 6f6882 4f4a66 383450 272440 1b1830 120f22'.split()
LEAF = 'c9c77a 93a258 667f49 47603e 2f4434'.split()
WHITE = 'ffffff dedede b4b4b4 8a8a8a 606060'.split()


def far(x, y): return math.hypot((x - HEARTH[0]) / 205, (y - HEARTH[1]) / 130)


# ---- the brewery -----------------------------------------------------------------

def wall():
    l = Layer(W, TABLE + 2); m = box(0, 0, W, TABLE + 2); l.put(m, WALL[7])
    courses(l, m, 9, TABLE + 2, lambda x, y: 1.5 + far(x, y) * 2.5, 21, (14, 19), (24, 44)); l.tidy(m); l.tint(m, '2a4a58', .28)
    recess(l); beam(l); [board(l, y) for y in SHELVES]; spoons(l); return l.image()


def recess(l):
    """The hearth's mouth, black with everything that ever boiled over; the chain the cauldron hangs by."""
    arch = fill([(126, 172, 1), (126, 86), (138, 58), (168, 45), (205, 41), (242, 45), (272, 58), (284, 86), (284, 172, 1)]); ring = arch - fill([(135, 172, 1), (135, 89), (146, 66), (172, 54), (205, 50), (238, 54), (264, 66), (275, 89), (275, 172, 1)]); inner = arch - ring
    l.put(near(arch), LINE); l.tone(ring, WALL, lambda x, y: 1.2 + far(x, y) * 2.1 + (rnd(int(math.degrees(math.atan2(y - 110, x - 205)) // 17), 4, 9) - .5) * 1.1, .8, (6, 4), 31); l.tidy(ring)
    for a in range(-170, -8, 17): l.put(stroke([(205 + 70 * math.cos(math.radians(a)), 112 + 62 * math.sin(math.radians(a))), (205 + 84 * math.cos(math.radians(a)), 112 + 76 * math.sin(math.radians(a)))]) & ring, WALL[6])
    soot = '4a3440 382a3c 2a2034 1f182a 171221'.split(); l.tone(inner, soot, lambda x, y: .2 + math.hypot((x - 205) / 62, (y - 158) / 58) * 2.1, 1.1, (8, 5), 33); l.runs(inner, 4); l.tidy(inner); l.put(edge(inner, 0, -1), '120d1b'); l.put(edge(inner, -1, 0), '120d1b')
    for y in range(51, 74, 6): l.ink(oval(205.5, y + 2, 2.4, 3.4) - oval(205.5, y + 2, 1, 1.8), IRON[2 if y % 12 < 6 else 3], '120d1b')


def beam(l):
    """What she hangs to dry, under a beam she has knocked her hat on."""
    b = box(0, 0, W, 9); l.tone(b, OAK, lambda x, y: 2.4 + far(x, y) * .9 + (y > 6) * 1.0, 1.4, (26, 2), 5); l.runs(b, 5); l.put(box(0, 9, W, 1), LINE)
    for i, x in enumerate((296, 318, 341, 366, 391, 412)):
        n = 11 + int(rnd(i, 2, 8) * 7); cols = LEAF if i % 3 else 'e0b0a0 b8787c 865468 5c3b52 3c2840'.split(); l.put(box(x, 9, 1, 5), LINE)
        for k in range(5): a = (k - 2) * 2.6; q = brush([(x, 13), (x + a * .6, 13 + n * .6), (x + a, 13 + n - abs(a) * .5)], 1.4, 3.4, 2.2); l.ink(q, cols[3], LINE); l.put(edge(q, -1, 0), cols[1 if k < 3 else 2]); l.put({p for p in q if rnd(p[0], p[1], 5) > .8}, cols[2])
        l.put(box(x - 1, 13, 3, 2), OAK[1])


def board(l, y):
    b = box(287, y, 137, 4); l.ink(b, OAK[3], LINE); l.tone(b, OAK, lambda a, c: 1.6 + far(a, c) * 1.2 + (c > y + 1) * 1.2, 1.2, (22, 2), y); l.runs(b, 5); l.tint(box(287, y + 5, 137, 3) & set(l.px), LINE, .4)
    for x in (300, 410): q = poly((x, y + 4), (x + 4, y + 4), (x + 1, y + 11), (x, y + 11)); l.ink(q, OAK[4], LINE)


def spoons(l):
    """Hers, by length; one of them has been eaten."""
    for i, (x, n) in enumerate(((300, 9), (318, 13), (336, 16), (354, 9), (372, 21), (392, 14))):
        l.put(box(x, 134, 3, 2), IRON[1]); s = box(x, 137, 3, n); l.ink(s, OAK[2], LINE); l.put(edge(s, -1, 0), OAK[1])
        if i == 3: l.put({(x, 145), (x + 2, 145), (x + 1, 144)}, LINE); continue
        o = oval(x + 1.5, 137 + n + 3, 4, 4.6); l.ink(o, OAK[2], LINE); l.put(edge(o, -1, 0) | edge(o, 0, -1), OAK[1]); l.put(oval(x + 2, 137 + n + 3.6, 2, 2.6), OAK[4])


def table():
    l = Layer(W, H - TABLE, (0, TABLE)); l.put(box(0, TABLE, W, H - TABLE), LINE); y = TABLE + 2
    for i, h in enumerate((11, 14, 18, 24)):
        m = box(0, y, W, h); l.tone(m, OAK, lambda a, b: 1.5 + far(a, b - 20) * 1.15 + (rnd(i, 1, 23) - .5) * .5, 1.4, (30, 2.2), 260 + i); l.runs(m, 6); l.tidy(m); l.tone({q for q in m if q[1] == y}, OAK, lambda a, b: .8 + far(a, b - 20)); l.put({q for q in m if q[1] == y + h - 1}, OAK[5]); y += h
    for i, (a, b, r) in enumerate(((60, 183, 8), (150, 199, 11), (300, 186, 9), (388, 200, 12), (232, 181, 7))): o = oval(a, b, r, r * .42); l.tint(o - oval(a, b, r - 1.6, r * .42 - .8), LINE, .45)      # where something stood that shouldn't have
    l.put(box(0, TABLE, W, 1), LINE); return l.image()


# ---- Vex ---------------------------------------------------------------------------

def vex(look='side', says='wry', flask=0):
    """As in her portrait, from the waist up, the flask for what she won't say in her hand. She has stepped back a little."""
    P.N = S.N = 132; s = S.Sitter('fair', (48, 50), -3, jaw=-1.4, chin=1, cheek=-.6); HAIR = S.PLUM
    m = lambda *q: [(a + 20, b + 18, *c) for a, b, *c in q]
    for q in (m((17, 28), (9, 34), (6, 44)), m((16, 32), (12, 40), (12, 52)), m((17, 24), (9, 27), (4, 33)), m((38, 27), (44, 34), (43, 42)), m((38, 30), (41, 38), (39, 46))): s.lock(7, HAIR, *q)
    s.cel(m((20, 46), (9, 49), (1, 57), (-5, 72), (-7, 92), (-4, 115, 1), (62, 115, 1), (62, 90), (60, 70), (54, 56), (43, 47)), S.TEAL, [m((44, 46), (54, 56), (62, 72), (64, 116), (48, 116), (47, 72)), m((20, 44), (44, 45), (45, 53), (36, 57), (25, 54))],
          [m((8, 51), (17, 48), (20, 50), (10, 56), (2, 70), (-3, 86), (-4, 74), (1, 60))], [(2, 3.2, *m((16, 56), (10, 74), (12, 100))), (3, 1.2, *m((14, 62), (9, 82), (11, 106))), (2, 2.4, *m((28, 60), (24, 80), (26, 108))), (0, 2, *m((22, 56), (18, 74), (20, 96))), (3, 2, *m((48, 58), (46, 76), (48, 100)))])
    s.neck(-2, 23); s.cel(m((17, 50, 1), (22, 55), (28, 60, 1), (34, 56), (38, 51, 1), (41, 54), (35, 61), (28, 66, 1), (20, 61), (14, 53)), S.TEAL, edge=(1, 1), lines=[(3, 1, *m((19, 54), (24, 60), (28, 63)))])
    s.cel(m((12, 82), (30, 86), (48, 82), (49, 87), (30, 91), (11, 87)), S.LEATHER, edge=(1, 1)); s.cel(m((27, 84, 1), (33, 84, 1), (33, 92, 1), (27, 92, 1)), S.BRASS, edge=(1, 1)); s.put(S.fill(m((29, 86, 1), (31, 86, 1), (31, 90, 1), (29, 90, 1))), S.INK)
    for x, c in ((15, S.RED), (20, S.GREEN), (41, S.BLUE)): s.cel(m((x, 88, 1), (x + 4, 88, 1), (x + 4.6, 96), (x + 2, 98), (x - .6, 96)), c, edge=(1, 1)); s.cel(m((x + .6, 86, 1), (x + 3.4, 86, 1), (x + 3.4, 89, 1), (x + .6, 89, 1)), S.LINEN, edge=(1, 0))
    s.face(2); s.eyes(look, '7a5a92'); s.nose(1.2, 1.4, .6)
    lift = {'up': -1.6, 'shut': 1, 'stern': .8}.get(look, 0)
    s.brows(HAIR, ((-10.4, -3 + lift), (-6.4, -5.4 + lift), (-2, -4 + lift)), ((1.8, -5 + lift * .6), (4.6, -6.6 + lift * .6), (7.4, -4.6 + lift * .6)), 1.8); s.mouth(says, .55)
    s.on(HAIR, [(-11.4, 9, 1), (-14, 2), (-12.4, -7), (-3, -10), (7, -8), (9.4, 2, 1), (6, -3), (1.6, -5.6, 1), (-1.4, -2.4, 1), (-5, -5.6), (-9.4, -1), (-10.4, 6, 1)], lines=[(0, 1.6, (-12, -3), (-9, -6), (-4, -8)), (3, 1, (-12, 1), (-9.6, -4), (-5, -7))])
    s.cel(m((15, 23), (17, 13), (24, 6), (22, 3), (12, 7, 1), (17, 1.6), (28, 1.4), (37, 8), (42, 22)), S.TEAL, [m((28, 3), (37, 9), (42, 23), (32, 23))], lines=[(3, 1.8, *m((19, 14), (25, 11), (33, 12))), (0, 2, *m((18, 19), (20, 12), (27, 6))), (2, 2, *m((23, 18), (29, 14), (35, 15)))])
    s.cel(S.brush(m((15, 20.6), (28, 22), (41.6, 19.6)), 4, 4.4, 4), S.LEATHER, edge=(1, 1)); s.cel(m((29, 18, 1), (35, 18, 1), (35, 24, 1), (29, 24, 1)), S.IRON, edge=(1, 1)); s.put(S.fill(m((31, 20, 1), (33, 20, 1), (33, 22, 1), (31, 22, 1))), S.INK)
    b = s.cel(m((4, 27.6, 1), (13, 22.4), (22, 23.6), (30, 24.4), (39, 22.6), (47, 19, 1), (53, 21, 1), (44, 26.6), (30, 30), (14, 29.4)), S.TEAL, [m((8, 28), (20, 27), (40, 26), (51, 22), (44, 30), (20, 32))]); s.cast(b, 1); s.cast(b, 2)
    y = 20 - flask * 9; f = lambda *q: [(a + 26, c + y, *e) for a, c, *e in q]; G = S.T4('f4fbf4 cfe0dc 9fb8bc 5d6f80')
    s.cel([(76, 86), (84, 70 - flask * 6), (82, 62 + y * .4), (92, 62 + y * .4), (98, 76), (94, 96), (80, 104), (70, 98)], S.TEAL, lines=[(2, 2, (80, 72), (84, 84), (80, 96)), (3, 1, (90, 70), (92, 82), (86, 96))])
    g = s.cel(S.fill(f((50, 28, 1), (56, 28, 1), (55.6, 35), (61, 41), (60.6, 48), (55, 51), (49, 50.6), (45, 46), (46, 40), (50.4, 35))), G, edge=(1, 1)); s.put(S.fill(f((46, 42), (53, 43), (60, 41.6), (60, 47), (55, 50), (49, 49.6), (46, 46))), 'b0688c', g); s.put(S.fill(f((54, 43), (60, 42), (60, 47), (55, 50))), '86486e', g)
    s.put(S.stroke(f((46, 42), (53, 43), (59.6, 41.6))), 'dba0b4', g); s.cel(f((49, 26, 1), (57, 26, 1), (57, 29, 1), (49, 29, 1)), G, edge=(1, 1)); s.stamp(72, 47 + round(y), ['ee........ee', 'eae......ebe', 'eabe....eabe', '.eabeeeeabce', '.eabbbbbbbce', '..ebbbbbbcce', '..eebbbbccde', '....ebbbccde', '....ebbbcde.', '....ebbbcde.'], dict(zip('abcde', s.S)))
    return s.image()


LOOKS = [('side', 'wry', 0), ('calm', 'wry', 0), ('shut', 'set', 1), ('up', 'calm', 0), ('smile', 'smile', 1)]      # at the brew, at you, a wince, she has heard something, pleased


# ---- the cauldron --------------------------------------------------------------------

def pot():
    """Older than the brewery, and it has a side it boils over. Its foot is the middle of what is in it."""
    l = Layer(176, 96); cx, cy = 88, 24
    belly = fill([(cx - 66, cy - 2, 1), (cx - 71, cy + 14), (cx - 62, cy + 34), (cx - 38, cy + 48), (cx, cy + 53), (cx + 38, cy + 48), (cx + 62, cy + 34), (cx + 71, cy + 14), (cx + 66, cy - 2, 1)])
    for x in (-40, 40): leg = brush([(cx + x, cy + 40), (cx + x * 1.16, cy + 68)], 9, 5); l.ink(leg, IRON[5], LINE)
    l.ink(belly, IRON[3], LINE); light = ball(cx, cy + 12, 76, 46, (-.52, -.5, .69)); l.tone(belly, IRON, lambda x, y: 4.9 - light(x, y) * 3.4, .7, (9, 4), 3); l.runs(belly, 4); l.tidy(belly)
    under_ = {(x, y) for x, y in belly if (x, y + 7) not in belly}; l.tone(under_, 'ffb45a d8743c 93463a 5c3342 3a2842'.split(), lambda x, y: .6 + abs(x - cx) / 26 + (rnd(x // 5, y // 3, 4) - .5) * .8); l.tidy(under_)
    for a in (-44, -16, 18, 46): l.put(oval(cx + a, cy + 23 + 3 * math.cos(a / 30), 2, 2), IRON[1]); l.put({(cx + a + 1, cy + 25 + round(3 * math.cos(a / 30)))}, IRON[6])
    band = {(x, y) for x, y in belly if abs(y - (cy + 20 + 8 * math.sqrt(max(0, 1 - ((x - cx) / 74) ** 2)) - 4)) < 1.6}; l.put(band, IRON[2]); l.put(edge(band, 0, -1), IRON[1])
    rim = oval(cx, cy, 70, 17); hole = oval(cx, cy + .5, 61, 12.5); l.ink(rim, IRON[2], LINE); l.tone(rim, IRON, lambda x, y: 1.5 + (x - cx) / 62 + (y > cy) * .7, .5, (8, 3), 6); l.tidy(rim); l.put(edge(rim, 0, -1), IRON[0]); l.put(near(hole), LINE); l.tone(hole, IRON[3:], lambda x, y: 1.4 + (cy - y) / 9)
    for x in (-1, 1): ear = oval(cx + x * 74, cy + 8, 6, 8) - oval(cx + x * 74, cy + 9, 2.6, 4.2); l.ink(ear, IRON[2], LINE); l.put(edge(ear, -1, 0) | edge(ear, 0, -1), IRON[1])
    return l.image()


BREW = (57, 10.6)


def brew_in():
    """What is in it, white, for the brew's own colour to be laid on."""
    l = Layer(118, 24); l.put(oval(59, 12, *BREW), 'ffffff'); return l.image()


def rim_shade():
    """The far side's own shadow on it."""
    l = Layer(118, 24); m = oval(59, 12, *BREW); l.put(m - shift(m, 0, 3), 'ffffff'); l.put({q for q in m if (q[0] - 2, q[1]) not in m}, 'ffffff'); return l.image()


def swirl(n):
    """Where the spoon went, `n` of 8 round."""
    l = Layer(118, 24); m = oval(59, 12, BREW[0] - 2, BREW[1] - 1.6)
    for arm in range(3):
        pts = []
        for i in range(26): a = (arm / 3 + n / 24 + i / 34) * math.tau; r = .18 + i / 31; pts.append((59 + math.cos(a) * BREW[0] * r, 12 + math.sin(a) * BREW[1] * r))
        l.put((brush(pts, 1.1, 2.2, 1.2)) & m, 'ffffff')
    return l.image()


def skin():
    """It has gone to sleep: a film, and its wrinkles."""
    l = Layer(118, 24); m = oval(59, 12, BREW[0] - 1, BREW[1] - .8)
    for i, (a, b, c, d, e, f) in enumerate(((16, 9, 34, 13, 52, 8), (40, 17, 58, 13, 78, 18), (66, 7, 84, 11, 102, 8), (24, 15, 36, 18, 48, 15), (74, 14, 88, 16, 100, 13))): l.put(stroke([(a, b), (c, d), (e, f)]) & m, 'ffffff')
    return l.image()


def foam(n):
    """It is coming over the side, for a word with somebody: one soft heap, its heads in the light."""
    l = Layer(150, 62); cols = WHITE; heads = []
    for i in range(12): x = 15 + i * 10.9; heads.append((x, 21 - 7 * math.sin(math.pi * i / 11) + math.sin(n * 2.4 + i * 2.3) * 1.3, 8.4 + 3.4 * rnd(i, 1, 6)))
    heap = set().union(*[oval(x, y, r * 1.25, r * .8) for x, y, r in heads], *[oval(x, 27 - abs(x - 75) * .03, 9, 5) for x in range(16, 136, 6)])
    for x, k, w in ((31, 22, 8), (80, 30, 9), (121, 17, 7)): heap |= brush([(x, 24), (x + 1, 24 + k * .6), (x, 24 + k + n * 2)], w, w * .6, w * .8)
    l.ink(heap, cols[1], cols[3])
    for x, y, r in heads: h = oval(x, y, r * 1.25, r * .8); l.put({q for q in h if (q[0] + 2, q[1] + 2) not in h} & {q for q in heap if (q[0], q[1] + 3) in heap}, cols[2]); l.put(oval(x - r * .3, y - r * .22, r * .66, r * .34), cols[0])
    l.put({q for q in heap if (q[0] + 1, q[1]) not in heap or (q[0], q[1] + 1) not in heap}, cols[2]); l.tidy(heap); return l.image()


def bubble(r):
    l = Layer(15, 15); o = oval(7.5, 7.5, r, r); l.put(o, WHITE[1]); l.put(o - shift(o, -1, -1), WHITE[2]); l.put(near(o) if r > 2 else set(), WHITE[3]); l.put(oval(7.5 - r * .35, 7.5 - r * .4, max(.8, r * .34), max(.8, r * .3)), WHITE[0]); return l.image()


def burst():
    l = Layer(15, 15); l.put({(7 + round(5 * math.cos(a)), 7 + round(4 * math.sin(a))) for a in (.2, 1.3, 2.3, 3.4, 4.4, 5.5)}, WHITE[0]); return l.image()


def flame(high, n):
    """What the cauldron sits on: a word, or a shout. Its foot is the middle of the hearth."""
    l = Layer(170, 88); base = 82; many = 13
    for depth, (k, cols) in enumerate(((1.0, EMBER[4]), (.78, EMBER[3]), (.56, EMBER[2]), (.34, EMBER[1]))):
        for i in range(many):
            x = 14 + i * 142 / (many - 1); t = rnd(i, n, 5 + high); tall = ((26 + 34 * t) if high else (11 + 9 * t)) * k * (1.15 if abs(i - 6) > 3 and high else 1); lean = (rnd(i, n, 9) - .5) * (9 if high else 4); w = (13 if high else 9) * (k * .7 + .3)
            tongue = fill([(x - w / 2, base, 1), (x - w * .42, base - tall * .4), (x + lean, base - tall, 1), (x + w * .46, base - tall * .36), (x + w / 2, base, 1)])
            if not depth: l.put(near(tongue), EMBER[6])
            l.put(tongue, cols)
    logs = '8a5a40 5f3d3a 412a36 2b1d2c'.split()
    for a, b, c, d in ((20, 82, 92, 78), (78, 78, 152, 82)): q = brush([(a, b), (c, d)], 7, 7); l.ink(q, logs[2], LINE); l.put(edge(q, 0, -1), EMBER[3]); l.put({p for p in q if rnd(p[0] // 4, p[1], 3 + n) > .82}, EMBER[2])
    return l.image()


def light(high):
    """What it throws on the stones: the wall itself, as far as the fire reaches it. Its foot goes ten above the hearth's."""
    im = Image.new('RGBA', (300, 170)); d = im.load(); lit = wall().convert('RGBA'); w = lit.load(); k = (1, 1.35)[high]
    for y in range(170):
        for x in range(300):
            q = math.hypot((x - 150) / (110 * k), (y - 110) / (62 * k)); a = math.floor((1 - q) * (.34, .5)[high] * 9) / 9; u, v = x + 55, y + 51
            if a > 0 and u < lit.width and v < lit.height: d[x, y] = tuple(round(c + (t - c) * a) for c, t in zip(w[u, v], (255, 168, 88))) + (255,)
    return im


# ---- the spoon ---------------------------------------------------------------------------

def spoon(held):
    """Its foot is where its bowl goes in. The other hand is in a pocket."""
    l = Layer(190, 250); x, y = 60, 96; top = (x + 40, y - 74)
    if held: sleeve(l, (x + 33, y - 51), (x + 56, y - 20), (x + 82, y + 42), (x + 96, y + 150))
    rod(l, (x + 1, y - 4), top, 4.4, OAK[1:]); cap = oval(top[0], top[1], 3.4, 3.4); l.ink(cap, OAK[1], LINE); l.put({(top[0] - 1, top[1] - 1)}, OAK[0])
    if held: glove(l, x + 30, y - 55, -24)
    return l.image()


def spoon_out():
    """Out of it, and something on it that doesn't belong there. Its foot is the middle of its bowl."""
    l = Layer(190, 130); x, y = 40, 84; rod(l, (x + 8, y - 6), (x + 62, y - 62), 4.4, OAK[1:]); o = oval(x, y, 14, 7.4); l.ink(o, OAK[2], LINE); l.put(edge(o, 0, -1) | edge(o, -1, 0), OAK[0]); l.put(oval(x, y - .6, 11, 4.8), OAK[4]); l.put(oval(x + 1, y + .6, 9, 3.4), OAK[3]); return l.image()


# ---- the jars ------------------------------------------------------------------------------

JARS = [(11, 25, 0), (11.5, 21, 3.2), (10, 27, 1.2)]                       # half its width, how tall, how round


def jar(kind, part):
    """Glass, a cork, and what is in it: the glass is ours, its stuff is white and takes its colour in the game. Its foot is its base."""
    half, tall, belly = JARS[kind]; l = Layer(29, 36); cx, base = 14.5, 33; top = base - tall
    body = fill([(cx - half * .66, top + 5, 1), (cx - half - belly * .2, top + 10), (cx - half - belly * .5 + .4, base - 7), (cx - half * .84, base, 1), (cx + half * .84, base, 1), (cx + half + belly * .5 - .4, base - 7), (cx + half + belly * .2, top + 10), (cx + half * .66, top + 5, 1)])
    if part == 'stuff':
        m = {(x, y) for x, y in body if y > top + 10 + (rnd(x // 2, kind, 3) > .6)} - edge(body, 1, 0) - edge(body, -1, 0) - edge(body, 0, 1); l.put(m, WHITE[1]); l.put({q for q in m if q[0] > cx + half * .4 or q[1] > base - 4}, WHITE[2]); l.put({q for q in m if (q[0], q[1] - 1) not in m}, WHITE[0]); l.put({q for q in m if rnd(q[0] // 2, q[1] // 2, kind) > .86}, WHITE[2]); return l.image()
    if part == 'back': l.ink(body, '3d4a5c', LINE); l.put(edge(body, 1, 0) | edge(body, 0, 1), '2b3346'); return l.image()
    l.put(edge(body, -1, 0), 'cfe0dc'); l.put({(x + 1, y) for x, y in edge(body, -1, 0) if top + 9 < y < base - 9}, 'f4fbf4'); l.put(edge(body, 1, 0), '7f97a2'); lip = box(round(cx - half * .8), top + 3, round(half * 1.6), 3); l.ink(lip, '9fb8bc', LINE); l.put(edge(lip, 0, -1), 'f4fbf4'); cork = box(round(cx - half * .56), top - 1, round(half * 1.12), 4); l.ink(cork, OAK[1], LINE); l.put(edge(cork, 0, -1), OAK[0]); return l.image()


def ring():
    """Round the jar, or the bottle, under the hand."""
    l = Layer(33, 40); m = box(1, 1, 31, 38) - {(1, 1), (31, 1), (1, 38), (31, 38)}; l.put(m - box(2, 2, 29, 36), 'ffe6a0'); return l.image()


STUFF = {
    'honey': ('''
......abba....
......accb....
.....b....b...
.....accccb...
....bbbbbbbb..
....accccccb..
....bbbbbbbb..
.....accccb...
......bbbb....
....yyxxyy....
...yxxxxxxz...
...xxxxxxxz...
....zxxxzz....
......zz......''', dict(a='e0a468', b='80523f', c='ad7449', x='f0b040', y='ffe28a', z='b8742c')),
    'rainwater': ('''
..............
......aa......
......ab......
.....aabb.....
.....abbb.....
....aabbbb....
....abbbbc....
...aabbbbcc...
...wabbbbcc...
...wabbbbcc...
...bwbbbccc...
....bbbccc....
.....cccc.....
..............''', dict(a='d4f0f8', b='7cb8dc', c='4a7eae', w='ffffff')),
    'soap': ('''
..........aa..
.........a..a.
.........a..a.
..aa......aa..
.a..a.........
..aa..........
...xxxxxxxx...
..xyyyyyyyyz..
.xyyzzzzzyyzz.
.xyyyyyyyyyzz.
.xyyyyyyyyyzz.
..zzzzzzzzzz..
...zzzzzzzz...
..............''', dict(a='f4fbf4', x='fbeaf4', y='d8b0cc', z='9c7496')),
    'pepper': ('''
..............
.....aa.......
....abbc......
....bbcc.aa...
.aa..cc.abbc..
abbc....bbcc..
bbcc.aa..cc...
.cc.abbc......
....bbcc..aa..
..aa.cc..abbc.
.abbc....bbcc.
.bbcc.....cc..
..cc..........
..............''', dict(a='ee8a5c', b='b8402e', c='6c2434')),
    'soot': ('''
..............
......d.......
...d.....d....
.....aab......
....abbbc..d..
...abbbbbc....
..abbcbbbbc...
..bbbbbbcbc...
.abbbcbbbbcc..
.bbcbbbbbbcc..
.bbbbbbcbbccc.
.cbbbccbbcccc.
..cccccccccc..
..............''', dict(a='8a7c94', b='453c50', c='231c2e', d='6a5e76')),
    'feather': ('''
...........aa.
.........aaab.
.......aaabbb.
......aaabbb..
.....aaabbbc..
....aaabbbc...
....aabbbcc...
...aaabbcc....
...aabbcc.....
...abbcc......
...bcc........
..q...........
.q............
q.............''', dict(a='ffffff', b='e0d6cc', c='a89aa4', q='8a6a50')),
    'eggshell': ('''
..............
...aaaa.......
..aabbbb......
.aabbbbbc.....
.abbsbbbcc....
.abbbbbbcc....
.a.ab.b.bc....
...a...b......
......a...b...
....a.ab.bbb..
....aabbbsbc..
....abbbbbcc..
.....bbbbcc...
......cccc....''', dict(a='d4f0e4', b='9cccbc', c='5f9088', s='4f7a74')),
    'treacle': ('''
.......abba...
......abccba..
......bc..cb..
.....ab...ba..
.....bc.......
....abc.......
....xyz.......
....xyz.......
.....yz.......
.....yz.......
....xyyz......
..xxyyyyzz....
.xyyyyyyyzz...
..zzzzzzzz....''', dict(a='cfc9d6', b='8d869e', c='575374', x='b87440', y='7a4426', z='48262a')),
    'goats_beard': ('''
....gg........
...gg.........
...ggaaa......
..aaabbbaa....
..abbbbbbba...
..abbcbbcbb...
..abbcbbcbb...
...abbcbcb....
...abbcbcb....
....abbcb.....
....abbcb.....
.....abb......
.....ab.......
......b.......''', dict(a='f0ecf0', b='b4b0be', c='7c7890', g='74a850')),
}


def stuff(name):
    l = Layer(16, 16); rows, pal = STUFF[name]; l.stamp(1, 1, rows, pal); l.put(near(set(l.px)), LINE); return l.image()


def pieces():
    out = {'vex': ([vex(*q) for q in LOOKS], (0, 0)), 'pot': ([pot()], (88, 24)), 'brew': ([brew_in()], (59, 12)), 'rim_shade': ([rim_shade()], (59, 12)), 'swirl': ([swirl(i) for i in range(8)], (59, 12)), 'skin': ([skin()], (59, 12)), 'foam': ([foam(i) for i in range(2)], (75, 24)),
           'bubble': ([bubble(r) for r in (1.6, 2.6, 3.8, 5.2)] + [burst()], (7, 7)), 'flame_low': ([flame(0, i) for i in range(4)], (85, 82)), 'flame_high': ([flame(1, i) for i in range(4)], (85, 82)), 'light_low': ([light(0)], (150, 110)), 'light_high': ([light(1)], (150, 110)),
           'spoon': ([spoon(False), spoon(True)], (60, 96)), 'spoon_out': ([spoon_out()], (40, 84)), 'ring': ([ring()], (16, 37))}
    for part in ('back', 'stuff', 'glass'): out['jar_' + part] = ([jar(k, part) for k in range(3)], (14, 33))
    for name in STUFF: out['of_' + name] = ([stuff(name)], (8, 8))
    return out


def look(out):
    p = pieces(); shots = []
    def put(im, what, frame, x, y, tint=None):
        pic, foot = p[what][0][frame], p[what][1]
        if tint: pic = Image.merge('RGBA', [c.point(lambda v, t=t: int(v * t / 255)) for c, t in zip(pic.split(), (*rgb(tint), 255))])
        x, y = x - foot[0], y - foot[1]; im.alpha_composite(pic.crop((max(0, -x), max(0, -y), pic.width, pic.height)), (max(0, x), max(0, y)))
    def scene(who, col, lite, high, held):
        im = Image.new('RGBA', (W, H)); im.paste(wall(), (0, 0)); fl = 'high' if high else 'low'; put(im, 'light_' + fl, 0, 205, 161); put(im, 'vex', who, -6, 40); put(im, 'flame_' + fl, 0, 205, 171); put(im, 'pot', 0, *POT); put(im, 'brew', 0, *POT, col); put(im, 'swirl', 3, *POT, lite); put(im, 'rim_shade', 0, *POT, mix(col, LINE, .5))
        for i, (x, y, c) in enumerate(((180, 100, 'f0b040'), (222, 106, 'f0b040'), (205, 98, 'f0b040'), (238, 101, col))): put(im, 'bubble', 1 + i % 3, x, y, c)
        if high: put(im, 'foam', 0, POT[0], POT[1] + 2, lite)
        else: put(im, 'spoon', held, 190, 106)
        im.paste(table(), (0, TABLE))
        for i, (n, c) in enumerate((('honey', 'f0b040'), ('rainwater', '7cb8dc'), ('soap', 'd8b0cc'), ('pepper', 'b8402e'), ('soot', '453c50'), ('feather', 'f6eee0'), ('eggshell', '9cccbc'), ('treacle', '7a4426'), ('goats_beard', 'b4b0be'))):
            x = 20 + i * 27; [put(im, 'jar_' + q, i % 3, x, 204, c if q == 'stuff' else None) for q in ('back', 'stuff', 'glass')]; put(im, 'of_' + n, 0, x + 1, 196)
        put(im, 'ring', 0, 20 + 27, 205); return im
    shots = [scene(0, 'd0424a', 'f08a88', 0, 1), scene(2, '6cae4c', 'b8e090', 1, 0)]; sheet = Image.new('RGB', (W * 3, H * 6))
    for i, s in enumerate(shots): sheet.paste(s.convert('RGB').resize((W * 3, H * 3), 0), (0, i * H * 3))
    sheet.save(out)


if __name__ == '__main__':
    if sys.argv[1:2] == ['look']: look(sys.argv[2]); sys.exit()
    folder = sys.argv[1] if len(sys.argv) > 1 else WORLD
    wall().convert('RGB').save(os.path.join(folder, 'brewery_wall.png'), optimize=True); table().convert('RGB').save(os.path.join(folder, 'brewery_table.png'), optimize=True); pack('brewery', pieces(), folder, 1400)
