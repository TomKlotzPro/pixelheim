"""A piece of wood worked by hand at Gudrun's bench (features/trade_joinery/joinery_screen.gd): the shed, whose boards lean and whose
string doesn't; herself from the waist up; a plank of each wood, rough, once planed and clean; the plane and the shaving that curls
out of it, the narrow saw, the mallet; the three tenons and the mortise, as joinery.json cuts them.

python -B joinery.py [folder]: draws joinery_wall.png, joinery_bench.png, joinery.png and .json again from nothing, in assets/world/.
python -B joinery.py look OUT.png lays three moments of it together."""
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
from hands_forge import LINE, OAK, STEEL, WORLD, pack, rgb
from mine_things import glove, rod, sleeve

W, H = 427, 240
BACK, EDGE, UNDER = 112, 214, 226                                         # the bench: its far edge, where it turns down, where it stops
LONG, WIDE, THICK = 290, 40, 7                                            # a plank: its face as one sees it, and its near edge
LAMP = (16, 36)
WOODS = {'ash': 'fdf0ca f2dca6 e3c488 c8a064 94704a'.split(), 'oak': 'f0cc90 deae6c c68f54 9c6b40 6c4636'.split(),
         'fir': 'ffe4ac f7ca88 e5aa68 c0814a 8a5a3c'.split(), 'yew': 'f8b78a e6905e cd6c44 a14c38 6c3130'.split()}
BEECH = 'f0b684 cf8a5c a06347 6e4239 472d35'.split()
CELL = 13                                                                 # a third of a tenon, and of its mortise
TABLE = json.load(open(HERE + '/../../assets/data/joinery.json', encoding='utf-8'))


def far(x, y): return math.hypot((x - LAMP[0]) / 190, (y - LAMP[1]) / 120)


# ---- the shed --------------------------------------------------------------------

def wall():
    """Its boards lean, all of them, by as much as half the village does."""
    l = Layer(W, BACK + 2); l.put(box(0, 0, W, BACK + 2), OAK[6]); x = -14; i = 0
    while x < W + 4:
        w = 19 + int(rnd(i, 3, 41) * 13); m = {(a, b) for a in range(max(0, x), min(W, x + w + 9)) for b in range(8, BACK + 2) if x <= a - b * .06 < x + w - 1}
        own = (rnd(i, 1, 41) - .5) * .8; l.tone(m, OAK, lambda a, b: 2.0 + far(a, b) * 1.5 + own + (b < 16) * .8, 1.3, (2, 24), 190 + i); l.runs(m, 5, True); l.tidy(m); l.tone(edge(m, -1, 0), OAK, lambda a, b: 1.3 + far(a, b) * 1.5); l.tone(edge(m, 1, 0), OAK, lambda a, b: 3.5 + far(a, b) * 1.3)
        for y in (22, 103): a = round(x + w / 2 + y * .06); l.put({(a, y)}, LINE); l.tone({(a, y - 1)}, OAK, lambda p, q: .9 + far(p, q) * 1.2)
        if i % 4 == 2: a, b = x + w / 2 + 3, 40 + rnd(i, 5, 41) * 34; l.tone(oval(a, b, 3.4, 4.6) & m, OAK, lambda p, q: 3.4 + far(p, q) * 1.2); l.tone(oval(a, b, 1.6, 2.4) & m, OAK, lambda p, q: 4.6 + far(p, q))
        x += w; i += 1
    b = box(0, 0, W, 8); l.tone(b, OAK, lambda a, c: 2.0 + far(a, c) * 1.3 + (c > 5) * 1.1, 1.5, (26, 2), 5); l.runs(b, 5); l.put(box(0, 8, W, 1), LINE)
    lantern(l); hung(l); stack(l); return l.image()


def lantern(l):
    """What it is all seen by. It hangs straight as well."""
    for r, k in ((44, .10), (30, .14), (18, .2)): l.tint(oval(LAMP[0], LAMP[1], r, r * .92) & set(l.px), 'ffb45a', k)
    x, y = LAMP; l.put(box(x, 8, 1, y - 20), LINE); cap = poly((x - 5, y - 9), (x + 5, y - 9), (x + 2, y - 13), (x - 2, y - 13)); l.ink(cap, STEEL[4], LINE); l.put(edge(cap, 0, -1), STEEL[2])
    g = box(x - 5, y - 8, 11, 14); l.ink(g, 'ffcf6a', LINE); l.put(oval(x + .5, y - .5, 3.4, 5), 'fff0b4'); l.put(oval(x + .5, y + .5, 1.6, 3), 'fffdf0'); l.put({(x - 5, b) for b in range(y - 8, y + 6)} | {(x + 5, b) for b in range(y - 8, y + 6)}, STEEL[4]); foot = box(x - 6, y + 6, 13, 3); l.ink(foot, STEEL[4], LINE); l.put(edge(foot, 0, -1), STEEL[2])


def hung(l):
    """Her own, on their rail; the rail is level."""
    dim = lambda m, cols, off=0: l.tone(m, cols, lambda a, b: off + .5 + far(a, b) * 1.15)
    def thing(m, cols, off=0): l.put(near(m), LINE); dim(m, cols, off + 1); dim(edge(m, -1, 0) | edge(m, 0, -1), cols, off); dim(edge(m, 1, 0) | edge(m, 0, 1), cols, off + 2)
    rail = box(196, 50, 128, 4); thing(rail, OAK)
    for x in (208, 236, 254, 268, 300): l.put(box(x, 54, 2, 3), LINE)
    bow = (brush([(203, 62), (202, 78), (203, 94)], 2.6, 2.6, 2.6) | brush([(227, 62), (228, 78), (227, 94)], 2.6, 2.6, 2.6) | box(203, 76, 24, 3)); thing(bow, OAK, -.4); thing(box(204, 92, 23, 3), STEEL); l.put({(x, 95) for x in range(204, 227, 2)}, LINE); l.put({(x, 62) for x in range(205, 226)}, 'b9975f')                    # a frame saw, its string wound
    for x, n in ((237, 20), (255, 24)): thing(box(x - 1, 57, 4, 10), OAK, -.6); thing(box(x - 1, 68, 4, n), STEEL); l.put(box(x - 1, 66, 4, 1), LINE)                                                                                                                                                                 # two chisels
    thing(box(267, 57, 4, 28), OAK, -.5); thing(box(271, 80, 20, 5), STEEL)                                                                                                                                                                                                                                                          # a square
    thing(brush([(301, 58), (301, 66), (311, 70), (311, 80), (301, 84), (301, 98)], 3, 3, 3, 3, 3, 2), STEEL); thing(oval(301, 60, 4.4, 3), OAK, -.6); thing(box(308, 71, 6, 8), OAK, -.6)                                                                                                                                          # and a brace


def stack(l):
    """What the cart brought: an end of each wood."""
    for row, (y, many, x0) in enumerate(((103, 5, 338), (88, 4, 347), (73, 2, 365))):
        for i in range(many):
            kind = ('oak', 'ash', 'fir', 'yew')[(i * 3 + row) % 4]; cols = WOODS[kind]; x = x0 + i * 18 + int(rnd(i, row, 3) * 3); r = 8.4 + rnd(i, row, 4); bark = oval(x, y, r, r * .92); l.ink(bark, OAK[4], LINE); l.tone(bark, OAK, lambda a, b: 3.2 + (a - x + b - y) / 9)
            f = oval(x, y, r - 1.8, (r - 1.8) * .92); l.tone(f, cols, lambda a, b: 1.4 + far(a, b) * .7 + (a - x + b - y) / 16); ring = oval(x, y, r - 4, (r - 4) * .92) - oval(x, y, r - 5, (r - 5) * .92); l.tone(ring, cols, lambda a, b: 2.3 + far(a, b) * .7); l.tone(oval(x, y, 1.2, 1.2), cols, lambda a, b: 3.2)


def bench():
    l = Layer(W, H - BACK, (0, BACK)); l.put(box(0, BACK, W, H - BACK), '120c1a'); y = BACK + 2
    for i, h in enumerate((17, 23, 28, 34)):
        m = box(0, y, W, h); off = rnd(i, 4, 7) * 300; l.tone(m, OAK, lambda a, b: 1.7 + far(a, b - 60) * .95 + (rnd(i, 1, 17) - .5) * .5, 1.4, (30, 2.2), 160 + i); l.runs(m, 6); l.tidy(m)
        for k in range(3):
            a, b = (off + k * 167) % W, y + h * (.3 + .4 * rnd(i, k, 9))
            if rnd(i, k, 10) > .45: l.put(oval(a, b, 5, 2.2) & m, OAK[4]); l.put(oval(a, b, 2.4, 1) & m, OAK[5])
        l.tone({q for q in m if q[1] == y}, OAK, lambda a, b: 1.0 + far(a, b - 60) * .9); l.put({q for q in m if q[1] == y + h - 1}, OAK[5]); y += h
    l.put(box(0, BACK, W, 1), LINE); l.put(box(0, BACK + 1, W, 1), OAK[5])
    for a in (60, 128, 196, 264, 332, 400): o = oval(a, 196, 3.4, 2); l.put(o, OAK[6]); l.put({q for q in o if (q[0], q[1] + 1) not in o}, OAK[1])                     # where its pegs go
    for a, b, n in ((26, 150, 16), (40, 184, 11), (300, 186, 15), (214, 203, 12), (86, 128, 9), (380, 204, 10)): l.put(box(a, b, n, 1), OAK[4]); l.put(box(a + 1, b + 1, n - 2, 1), OAK[1])
    f = box(0, EDGE, W, UNDER - EDGE); l.tone(f, OAK, lambda a, b: 2.7 + far(a, 130) * .9 + (b - EDGE) / 8, 1.4, (26, 2), 77); l.runs(f, 6); l.tone(box(0, EDGE, W, 1), OAK, lambda a, b: .5 + far(a, 130) * .8); l.put(box(0, UNDER - 1, W, 1), OAK[6])
    for a in (26, 148, 282, 404): o = oval(a, EDGE + 6, 2.2, 2.2); l.ink(o, STEEL[4], OAK[5]); l.put({(a - 1, EDGE + 5)}, STEEL[2])
    l.tone(box(0, UNDER, W, H - UNDER), ['241a28', '1c1422', '160f1c', '120c1a'], lambda a, b: (b - UNDER) / 4)
    for k, (a, b) in enumerate(((52, 207), (92, 211), (178, 208), (246, 210), (362, 209), (20, 202))): curl(l, a, b, k)
    return l.image()


def curl(l, x, y, k, cols=None):
    """A shaving that has been lying there for a while."""
    cols = cols or WOODS[('ash', 'oak', 'fir', 'yew')[k % 4]]; r = 4 + k % 3; o = oval(x, y, r + 1.6, r * .7); l.ink(o, cols[2], OAK[5]); l.put({q for q in o if q[1] < y - r * .2}, cols[1]); hole = oval(x + .6, y + .4, r - .8, r * .32); l.put(hole, OAK[5]); l.put(stroke([(x + r, y), (x + r + 4, y + 2), (x + r + 7, y + 1)]), cols[1])


# ---- Gudrun ----------------------------------------------------------------------

def gudrun(look='low', says='set', lowered=False):
    """As in her portrait, from the belt up: the string is straight, and she would like you to look at it."""
    P.N = S.N = 128; s = S.Sitter('tan', (46, 42), 3, jaw=1.6, chin=.6, cheek=.5, ridge=.4); HAIR, R = S.ASH, S.T4('d08a68 9a4c44 6c3340 451f38')
    m = lambda *q: [(a + 20, b + 15, *c) for a, b, *c in q]
    s.cel([(39, 62), (26, 65), (17, 72), (13, 86), (12, 108), (13, 128, 1), (84, 128, 1), (84, 104), (86, 88), (82, 73), (72, 65), (56, 61)], R, [[(66, 62), (80, 70), (88, 86), (88, 130), (72, 130), (69, 88)]], [[(22, 70), (32, 65), (36, 67), (24, 76), (18, 92), (14, 98), (14, 84)]],
          [(2, 3.4, (31, 72), (26, 90), (28, 116)), (3, 1.4, (29, 80), (26, 98), (28, 120)), (2, 2.4, (70, 76), (72, 92), (70, 118)), (0, 2, (38, 72), (35, 90), (36, 112))])
    s.neck(.8)
    s.cel(m((13, 50, 1), (18, 48.6, 1), (20, 58, 1), (35, 58, 1), (38, 48.6, 1), (43, 50, 1), (46, 74), (49, 113, 1), (9, 113, 1), (11, 74)), S.LEATHER, [[(57, 72), (64, 64), (70, 128), (58, 128)]], lines=[(0, 1, (41, 75), (52, 75)), (2, 2, (40, 84), (38, 100), (39, 122)), (3, 1.4, (50, 88), (52, 104), (50, 124)), (3, 1, (42, 79), (53, 79))])
    s.cel([(34, 96, 1), (57, 96, 1), (56, 112), (35, 112)], S.LEATHER, lines=[(0, 1, (35, 97.6), (56, 97.6))], edge=(1, 1)); s.put(S.stroke([(45, 99), (45, 110)]), S.LEATHER[2])                                                                                                                              # its pocket, and what is in it
    for x, c in ((39, S.WOOD), (50, S.IRON)): s.cel(S.brush([(x, 97), (x + .6, 88)], 2.8, 2.8, 2.8), c, edge=(1, 0))
    s.cel(m((16, 45.6, 1), (21, 50.6), (27, 53), (33, 50.6), (37, 46.4, 1), (39.6, 49.4), (34, 55), (27, 57.6), (20, 55), (13.4, 49.6)), R, edge=(1, 1))
    s.on(HAIR, [(-10, -5), (-14.6, -1), (-14.6, 6), (-11.6, 9, 1), (-9, 5), (-8.6, -2)], lines=[(3, 1, (-12, -2), (-12.6, 5))], cast=False); s.ear(ring=S.BRASS[1]); s.face(3); s.eyes(look, '5a7a8a'); s.nose(.4, .6, .4, .6); s.brows(S.ASH[1:] + [S.ASH[3]], w=2.4); s.mouth(says, .4)
    for i, (x, y) in enumerate(((32.4, 55), (31, 59.6), (32, 64.2), (31, 68.8), (32, 73.4), (31, 78))): s.lock(5, HAIR, (x - 2.4, y - 2), (x, y), (x + 2.6, y + 3), ink=S.INK if i % 2 else HAIR[3])
    s.cel(S.brush([(29.4, 81.6), (34.6, 81.6)], 2.6, 2.6, 2.6), S.OCHRE, edge=(1, 0))
    s.on(HAIR, [(-11.6, 5, 1), (-15, 1), (-16, -7), (-12.6, -14), (-4, -18), (4.6, -16.6), (9.6, -11), (9.4, -4, 1), (6, -8), (1.4, -10.4, 1), (-4, -8.4), (-9, -4.6), (-10.6, 0)], [[(3, -18), (10.4, -11), (9.4, -3), (5, -8), (1.6, -11)]],
         lines=[(0, 2, (-13.6, -5), (-10.6, -11.6), (-4, -15)), (3, 1, (-13, 2), (-12, -5), (-4, -11), (1, -11.6)), (3, 1, (-13.6, -2), (-10, -10), (-1, -14)), (3, 1, (2, -11), (5, -12.4), (7.6, -10))])
    # the hand on the bench, its sleeve rolled
    s.cel(S.brush([(20, 76), (12, 96), (22, 116)], 15, 14, 11), R, lines=[(2, 2, (16, 84), (13, 96), (18, 108))], edge=(1, 2))
    # the one that holds the string up
    up = 20 if lowered else 0
    s.cel(S.brush([(92, 74 + up * .3), (86, 54 + up), (80, 28 + up)], 9.6, 9, 6.4), s.S, edge=(1, 2)); s.cel([(72, 66), (80, 58 + up * .6), (90, 57 + up * .6), (97, 66 + up * .4), (96, 84), (84, 92), (74, 86)], R, lines=[(3, 1, (79, 62 + up * .5), (77, 72), (80, 84)), (2, 2, (88, 62 + up * .5), (88, 74), (84, 86))], edge=(1, 1))
    x, y = 72, 22 + up; s.put({(a, b) for a in (x - 1, x + 1) for b in range(y + 8, y + 52 - up)}, S.INK); s.put({(x, b) for b in range(y + 8, y + 52 - up)}, S.LINEN[0]); k = y + 50 - up
    s.cel([(x - 2.4, k, 1), (x + 2.6, k, 1), (x + 5, k + 5), (x + 3, k + 10), (x + .4, k + 16, 1), (x - 2.4, k + 10), (x - 4.2, k + 5)], S.BRASS, [[(x + 1, k), (x + 6, k + 5), (x + .4, k + 16)]], lines=[(3, 1, (x - 3, k + 5), (x + 4, k + 5))]); s.hand('grip', x - 4, y - 2)
    return s.image()


# ---- the wood --------------------------------------------------------------------

def plank(kind, state):
    """Rough from the saw, once under the plane, and clean."""
    cols = WOODS[kind]; l = Layer(LONG, WIDE + THICK); face, side = box(0, 0, LONG, WIDE), box(0, WIDE, LONG, THICK); k = (.5, .2, 0)[state]; cols = [mix(c, '64505c', k) for c in cols]; seed = 300 + len(kind) + ord(kind[0])
    l.tone(face, cols, lambda x, y: .75 + x / LONG * .9 + (.55, .2, 0)[state], (2.6, 1.9, 1.5)[state], ((9, 2), (22, 2), (36, 2.2))[state], seed + state); l.runs(face, (3, 5, 8)[state]); l.tidy(face)
    if state == 0:                                                        # the teeth of the big saw, all along
        for x in range(5, LONG, 7): a = x + int(rnd(x, 1, 5) * 3); l.put({(a + b // 9, b) for b in range(2, WIDE - 1) if rnd(a, b // 5, 6) > .42}, cols[3])
    if state == 2:                                                        # the grain: one long flame of it
        for n in range(4):
            l.put({(x, round(WIDE * .5 + s * (3 + n * 4.2) * (1 + .5 * math.sin(x / 70 + n * .3 + seed)) * min(1, (x - 14 - n * 24) / 40) ** .5)) for s in (-1, 1) for x in range(15 + n * 24, LONG) if rnd(x // 13, n, seed) > .2} & face, cols[2])
    l.put(box(0, 0, LONG, 1), cols[0]); l.put(box(0, 0, 1, WIDE), cols[0])
    l.tone(side, cols, lambda x, y: 2.5 + x / LONG * .8 + (y > WIDE + 4) * .5, 1.2, (24, 2), seed + 9); l.runs(side, 6); l.put(box(0, WIDE, LONG, 1), cols[0] if state else cols[1]); return l.image()


def knot(kind):
    cols = WOODS[kind]; l = Layer(25, 17); c = (12, 8)
    for r, t in ((1, 2), (.78, 3), (.6, 2), (.44, 4)): l.put(oval(c[0] + .5, c[1] + .5, 11 * r, 7.4 * r), cols[t])
    l.put(oval(c[0] + .5, c[1] + .5, 3.2, 2.2), mix(cols[4], LINE, .55)); l.put(stroke([(5, 5), (9, 2), (15, 2)]), cols[1]); l.put({(11, 7), (12, 7)}, cols[3]); return l.image()


def torn(kind):
    """Where the blade dug in instead of going over."""
    cols = WOODS[kind]; l = Layer(31, 21); m = poly((3, 9), (9, 4), (15, 6), (22, 2), (28, 8), (25, 15), (17, 14), (11, 18), (5, 15)); l.put(m, cols[4]); l.put(edge(m, 0, -1) | edge(m, -1, 0), LINE); l.put(edge(m, 0, 1), cols[0])
    for a, b, c, d in ((6, 11, 13, 8), (13, 13, 22, 9), (17, 6, 25, 7)): l.put(stroke([(a, b), (c, d)]), cols[2])
    return l.image()


def ribbon(kind, n):
    """What comes out of a plane that doesn't stop: half a turn more a picture, loose, its two sides told apart. Its foot is the plane's mouth."""
    cols = WOODS[kind]; l = Layer(104, 92); ax, ay = 84, 86; turns = (n + 1) * .5; bands = []
    def at(t):
        r = 11 * min(1, .3 + t * .55); a = t * math.tau; k = t * 21 - t * t * 1.5; lean = -1.84 - t * .07; way = (math.cos(lean), math.sin(lean)); side = math.sin(a) * r
        return ax + way[0] * k - way[1] * side, ay + way[1] * k + way[0] * side, way
    for half in range(int(turns * 2) + 1):
        q = [at(i / 32) for i in range(max(0, half * 16 - 8), min(int(turns * 32), half * 16 + 8) + 1)]
        if len(q) > 1: bands.append((half % 2, q))
    for back in (1, 0):
        for _, q in (b for b in bands if b[0] == back):
            m = set().union(*[raster([p[:2], r[:2]], 5, lambda d, f, S, p=p, r=r: d.polygon([f(p[0] - p[2][0] * 3.2, p[1] - p[2][1] * 3.2), f(p[0] + p[2][0] * 3.2, p[1] + p[2][1] * 3.2), f(r[0] + r[2][0] * 3.2, r[1] + r[2][1] * 3.2), f(r[0] - r[2][0] * 3.2, r[1] - r[2][1] * 3.2)], fill=255)) for p, r in zip(q, q[1:])])
            l.ink(m, cols[3] if back else cols[1], cols[4]); l.put({p for p in m if (p[0], p[1] - 1) not in m}, cols[2] if back else cols[0])
            if not back: l.put({p for p in m if (p[0] + 2, p[1]) not in m}, cols[2])
    return l.image()


def shaving(kind, k):
    l = Layer(26, 14); curl(l, 9, 7, k + 1, WOODS[kind]); return l.image()


# ---- what the hero holds ---------------------------------------------------------

def plane(eased=False):
    """Pushed from left to right; its foot is its mouth. Both arms trail behind it, so that what comes is seen."""
    l = Layer(190, 210); x, y = 128, 64; lean = -2 if eased else 0
    sleeve(l, (x - 32, y - 20), (x - 50, y + 12), (x - 76, y + 62), (x - 92, y + 150))
    side = poly((x - 44, y - 13), (x + 24, y - 13), (x + 27, y - 9), (x + 26, y + 1), (x - 44, y + 1)); top = poly((x - 44, y - 13), (x - 39, y - 19), (x + 29, y - 19), (x + 24, y - 13)); l.ink(side | top, BEECH[2], LINE); l.tone(side, BEECH, lambda a, b: 1.4 + (b - y + 13) / 9 + (a - x + 44) / 90, 1.1, (20, 2), 7); l.runs(side, 5); l.tone(top, BEECH, lambda a, b: .4 + (a - x + 44) / 80, 1, (18, 2), 8); l.put({q for q in side if (q[0], q[1] - 1) in top}, BEECH[0])
    l.put(box(x - 44, y, 70, 1), BEECH[4]); l.put(box(x - 1, y - 2, 4, 3), LINE)                                                                       # its mouth
    for a in (x - 40, x + 21): l.put(box(a, y - 8, 2, 2), BEECH[4]); l.put({(a, y - 8)}, BEECH[0])
    blade = poly((x - 3, y - 15), (x + 3, y - 15), (x - 9, y - 34), (x - 15, y - 31)); l.ink(blade, STEEL[2], LINE); l.put(edge(blade, -1, 0) | edge(blade, 0, -1), STEEL[0]); wedge = poly((x - 6, y - 15), (x - 2, y - 15), (x - 10, y - 27), (x - 14, y - 25)); l.ink(wedge, BEECH[1], LINE)
    tote = brush([(x - 30, y - 17), (x - 33, y - 26), (x - 27, y - 32)], 6, 5.4, 5); l.ink(tote, BEECH[2], LINE); glove(l, x - 31, y - 25 + lean, -14)
    sleeve(l, (x + 11, y - 22 + lean), (x - 4, y + 8), (x - 26, y + 60), (x - 40, y + 150)); knob = oval(x + 15, y - 22, 4.6, 4.4) | box(x + 13, y - 20, 5, 4); l.ink(knob, BEECH[1], LINE); glove(l, x + 13, y - 24 + lean, 8); return l.image()


def saw():
    """The narrow one, for what isn't straight. Its foot is where it cuts; the arm stays on the side already cut."""
    l = Layer(130, 230); x, y = 104, 60; sleeve(l, (x - 26, y - 34), (x - 46, y), (x - 66, y + 60), (x - 78, y + 160))
    blade = poly((x - 1, y + 5), (x + 2, y + 3), (x - 12, y - 33), (x - 21, y - 29)); l.ink(blade, STEEL[2], LINE); l.tone(blade, STEEL, lambda a, b: 1.2 + (y - b) / 26, .8, (3, 8), 4)
    t = {q for q in blade if (q[0] + 1, q[1]) not in blade}; l.put(t, STEEL[0]); l.put({(a + 1, b) for a, b in t if b % 3 == 0}, STEEL[1]); l.put({(a + 1, b) for a, b in t if b % 3}, LINE)
    grip = brush([(x - 14, y - 32), (x - 22, y - 38), (x - 31, y - 34), (x - 30, y - 26)], 7, 7, 6, 5); l.ink(grip, BEECH[1], LINE); l.put(edge(grip, 0, -1) | edge(grip, -1, 0), BEECH[0]); l.put(edge(grip, 0, 1), BEECH[3]); glove(l, x - 25, y - 35, 24); return l.image()


def mallet():
    """Lifted, and on it. Its foot is its face."""
    out = []
    for deg, (hx, hy) in ((-38, (64, 30)), (0, (50, 62))):
        l = Layer(170, 230); T_ = lambda *q: turn([q], deg, (hx, hy))[0]; end, hold = T_(62, 20), T_(44, 14)
        sleeve(l, (hold[0] + 5, hold[1] + 6), (hold[0] + 22, hold[1] + 42), (hold[0] + 36, hold[1] + 100), (hold[0] + 46, hold[1] + 190)); rod(l, T_(4, 2), end, 5, S.WOOD)
        b = poly(T_(-13, -15), T_(13, -15), T_(15, 13), T_(-15, 13)); l.ink(b, BEECH[1], LINE); l.tone(b, BEECH, lambda a, c: .9 + (a - hx) / 20 + (c - hy) / 16, 1.1, (3, 10), 21); l.runs(b, 3); l.tidy(b); l.put(edge(b, 0, -1) | edge(b, -1, 0), BEECH[0]); l.put(edge(b, 0, 1) | edge(b, 1, 0), BEECH[3]); glove(l, hold[0], hold[1], 16 + deg); out.append(l.image())
    return out


# ---- the joint -------------------------------------------------------------------

def turned(rows, n):
    """A quarter more each time, as Joinery.turned has it."""
    for _ in range(n): rows = [''.join(rows[2 - y][x] for y in range(3)) for x in range(3)]
    return rows
def mirrored(rows): return [r[::-1] for r in rows]
def cells(rows, x, y): return {q for j, r in enumerate(rows) for i, c in enumerate(r) if c == '#' for q in box(x + i * CELL, y + j * CELL, CELL, CELL)}


def tenon(rows):
    """From above, its end grain up. What stands under it is the same again, darker (JoineryScreen)."""
    l = Layer(3 * CELL + 2, 3 * CELL + 2); m = cells(rows, 1, 1); cols = WOODS['ash']; l.ink(m, cols[1], LINE); l.tone(m, cols, lambda a, b: .6 + (a + b) / 52 + (.9 if int(math.hypot(a + 16, b + 22) / 3.4) % 2 else 0), .5, (4, 4), 11); l.tidy(m); l.put(edge(m, -1, 0) | edge(m, 0, -1), cols[0]); l.put(edge(m, 1, 0) | edge(m, 0, 1), cols[2]); return l.image()


POST = (96, 62, 11)


def mortise(rows):
    """The piece it goes in, its hole cut: one sees its far side and no floor."""
    w, h, t = POST; cols = WOODS['oak']; l = Layer(w + 2, h + t + 2); f, side = box(1, 1, w, h), box(1, h + 1, w, t); l.ink(f | side, cols[1], LINE); l.tone(f, cols, lambda a, b: .9 + a / w * .7, 1.5, (26, 2.2), 31); l.runs(f, 6); l.tidy(f); l.tone(side, cols, lambda a, b: 2.6 + a / w * .5, 1.1, (20, 2), 33); l.runs(side, 5); l.put(box(1, 1, w, 1) | box(1, 1, 1, h) | box(1, h + 1, w, 1), cols[0])
    m = cells(rows, 1 + (w - 3 * CELL) // 2, 1 + (h - 3 * CELL) // 2); l.put(near(m), cols[3]); l.put(m, '1c1228'); deep = {(a, b) for a, b in m if (a, b - 7) not in m}; l.tone(deep, cols, lambda a, b: 3.1, .9, (2, 6), 35); l.put(edge(m, 0, -1), cols[4]); l.put({(a, b + 1) for a, b in m if (a, b + 1) not in m} | {(a + 1, b) for a, b in m if (a + 1, b) not in m}, cols[0]); return l.image()


LOOKS = [('low', 'set', False), ('stern', 'set', False), ('up', 'calm', False), ('shut', 'down', False), ('smile', 'smile', True)]   # at the wood, at you, at the shaving, a wince, pleased


def pieces():
    out = {'gudrun': ([gudrun(*q) for q in LOOKS], (0, 0)), 'plane': ([plane(), plane(True)], (128, 64)), 'saw': ([saw()], (104, 60)), 'mallet': (mallet(), (50, 76))}
    for kind in WOODS:
        out['plank_' + kind] = ([plank(kind, i) for i in range(3)], (0, 0)); out['knot_' + kind] = ([knot(kind)], (12, 8)); out['torn_' + kind] = ([torn(kind)], (15, 10)); out['ribbon_' + kind] = ([ribbon(kind, i) for i in range(8)], (84, 86)); out['shaving_' + kind] = ([shaving(kind, i) for i in range(3)], (9, 9))
    for name, rows in TABLE['joints'].items():
        out['mortise_' + name] = ([mortise(turned(rows, i)) for i in range(4)], (POST[0] // 2 + 1, POST[1] // 2 + 1)); mid = 3 * CELL // 2 + 1
        out['tenon_' + name] = ([tenon(turned(rows, i)) for i in range(4)], (mid, mid)); out['tenon_%s_mirrored' % name] = ([tenon(turned(mirrored(rows), i)) for i in range(4)], (mid, mid))
    return out


def look(out):
    p = pieces(); shots = []
    def put(im, what, frame, x, y, tint=None):
        pic, foot = p[what][0][frame], p[what][1]
        if tint: pic = Image.merge('RGBA', [c.point(lambda v, t=t: int(v * t)) for c, t in zip(pic.split(), (*tint, 1))])
        x, y = x - foot[0], y - foot[1]; im.alpha_composite(pic.crop((max(0, -x), max(0, -y), pic.width, pic.height)), (max(0, x), max(0, y)))
    base = Image.new('RGBA', (W, H)); base.paste(wall(), (0, 0))
    def scene(who):
        im = base.copy(); put(im, 'gudrun', who, -6, -6); im.paste(bench(), (0, BACK)); return im
    a = scene(2); r = p['plank_ash'][0]; X, Y, c = 118, 128, 250; a.alpha_composite(r[2].crop((0, 0, c - X, 47)), (X, Y)); a.alpha_composite(r[0].crop((c - X, 0, 290, 47)), (c, Y)); [put(a, 'knot_ash', 0, X + int(290 * k), Y + 20) for k in (.34, .74)]; put(a, 'ribbon_ash', 6, c + 2, Y + 4); put(a, 'plane', 0, c, Y + 22); shots.append(a)
    b = scene(0); b.alpha_composite(p['plank_yew'][0][2], (X, Y)); put(b, 'saw', 0, 240, Y + 24); shots.append(b)
    d = scene(4); put(d, 'mortise_ef', 1, 176, 158); [(put(d, n, t, x, y + 9, (.6, .47, .5)), put(d, n, t, x, y)) for n, t, x, y in (('tenon_ef', 0, 262, 150), ('tenon_ef_mirrored', 2, 320, 150), ('tenon_el', 1, 378, 150))]; put(d, 'mallet', 0, 200, 140); shots.append(d)
    sheet = Image.new('RGBA', (W * 2, H * 4)); [sheet.paste(s.resize((W * 2, H * 2), 0), ((0, i * H * 2)) if i < 2 else (0, 0)) for i, s in enumerate(shots[:2])]
    sheet.convert('RGB').save(out); shots[2].resize((W * 2, H * 2), 0).convert('RGB').save(out.replace('.png', '_3.png'))


if __name__ == '__main__':
    if sys.argv[1:2] == ['look']: look(sys.argv[2]); sys.exit()
    folder = sys.argv[1] if len(sys.argv) > 1 else WORLD
    wall().convert('RGB').save(os.path.join(folder, 'joinery_wall.png'), optimize=True); bench().convert('RGB').save(os.path.join(folder, 'joinery_bench.png'), optimize=True); pack('joinery', pieces(), folder, 1400)
