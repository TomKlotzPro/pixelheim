"""The ewe (features/trade_fields/shearing_screen.gd): couched on straw in the barn's half light, her fleece as far as it has come off
along the back's line, what lies before her all in one piece, the shears; and up again, half her size, looking at something else.

python -B shearing.py [folder]: draws shearing_barn.png, shearing.png and .json again from nothing, in assets/world/."""
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[0:0] = [HERE + '/../portraits', HERE + '/../opening']  # before this folder: its kit.py is another
import kit as P
import sitter as S
from brushes import *
from hands_forge import LINE, OAK, STEEL, WORLD, pack
from mine_things import glove, sleeve

W, H = 427, 240
WOOL = 'fffbf2 f8ecd9 e9d5bf d0b8a8 ab9491 82707f 5d4e67 403551'.split()
SKIN = 'fff1de f8e0c7 eac8ab d2a890 ae8079 82626d 5b4359 3d2d45'.split()
FACE = 'c9a086 a07866 795650 573c42 3d2a36 2a1c2b'.split()
STRAW = 'ffebac f4cb70 d6a04c aa733c 7c4e37 53353a'.split()
LIGHT = (-.42, -.66, .62)
BACK = heights([(90, 122), (99, 103), (116, 92), (136, 87), (165, 91), (200, 94), (235, 92), (262, 87), (284, 89), (302, 99), (316, 112)])
BLOWS = (12, 38, 66, 130)                                                  # how far under her back each long blow goes


def back(x): return BACK[max(90, min(316, int(x)))]


def up(l, m, k, cols=OAK):
    """The same matter, `k` steps nearer the light."""
    at = {c: i for i, c in enumerate(cols)}
    for q in m:
        if l.px.get(q) in at: l.px[q] = cols[max(0, at[l.px[q]] - k)]


def barn():
    """Boards, and the evening through every gap between them."""
    l = Layer(W, H); gaps = (17, 66, 139, 207, 262, 331, 389); warm = lambda x, y: math.hypot((x - 150) / 250, (y - 128) / 118)
    x = -6
    while x < W:
        w = 22 + int(rnd(x, 3) * 13); b = box(x, 0, w, 72); l.tone(b, OAK, lambda a, c: 4.0 + a / 300 + (1 - c / 72) * .9 + (rnd(x, 5) - .5) * .8, 1.1, (2, 19), x + 9); l.put(box(x, 0, 1, 72), OAK[6]); x += w
    for n, g in enumerate(gaps):
        for d, k in ((0, 1), (1, .5), (-1, .42), (2, .22), (-2, .2), (3, .1), (-3, .1)): l.tint(box(g + d, 0, 1, 66), 'ffe9a8' if not d else 'e08a46', k * (1 - g / 900))
    y, j = 64, 0
    for high in (11, 14, 17, 21, 26, 31, 38, 44):                          # the floor, its boards broader as they come
        b = box(0, y, W, high); l.tone(b, OAK, lambda a, c: 1.3 + warm(a, c) * 2.3 + (rnd(j, 2) - .5) * .7, 1.5, (34, 2), j + 4); l.runs(b, 6); l.put(box(0, y, W, 1), OAK[5]); l.put(box(0, y + 1, W, 1), OAK[2 if high > 15 else 3], None)
        k = int(rnd(j, 8) * 150)
        while k < W: l.put(box(k, y, 1, high), OAK[5]); l.put({(k - 4, y + high // 2), (k + 4, y + high // 2)}, OAK[6]); k += 130 + int(rnd(k, j) * 90)
        y += high; j += 1
    for n, g in enumerate(gaps[:5]):                                       # and where the evening lies on it
        wide = (15, 9, 13, 8, 10)[n]; m = poly((g + 10, 66), (g + 10 + wide * .5, 66), (g + 10 + wide * 1.9 + 200, 240), (g + 10 + 182, 240)); up(l, m, 1); up(l, edge(m, -1, 0) | edge(m, -2, 0), 1)
    for i in range(420):                                                   # straw: a bed of it, then here and there
        a = rnd(i, 1) * math.tau; r = math.sqrt(rnd(i, 2)) if i < 330 else 1 + rnd(i, 2) * .8; x, y = 206 + math.cos(a) * r * 190, 186 + math.sin(a) * r * 42; t = rnd(i, 3) * math.pi; n = 5 + 9 * rnd(i, 4)
        if y > 72: s = stroke([(x, y), (x + math.cos(t) * n * .5, y + math.sin(t) * n * .24 - 1), (x + math.cos(t) * n, y + math.sin(t) * n * .4)]); l.put(shift(s, 1, 1), OAK[4]); l.put(s, STRAW[min(4, int(warm(x, y) * 1.9 + rnd(i, 5) * 1.6))])
    return l


def hurdle(l):
    """What keeps her in, and him up."""
    for x in (-3, 122, 250, 372): m = box(x, 57, 8, 40); l.ink(m, OAK[3], LINE); l.tone(m, OAK, lambda a, b: 2.3 + (a - x) / 4 + x / 400, .6, (2, 12), x); l.runs(m, 3, True)
    for y, h in ((63, 7), (82, 6)):
        m = box(0, y, W, h); l.ink(m, OAK[3], LINE); l.tone(m, OAK, lambda a, b: 1.5 + (b - y) / h * 1.7 + a / 260, 1.1, (30, 2), y); l.runs(m, 5); l.put(box(0, y, 230, 1), OAK[0])


# ---- her -------------------------------------------------------------------------

def locks(l, m, f, seed, cols=WOOL, size=6.0, over=None):
    """Wool as it hangs: lock over lock, each bent its own way, lit on its left and dark where the next one starts."""
    over = m if over is None else over; xs, ys = [q[0] for q in m], [q[1] for q in m]; rows = list(range(min(ys) - 4, max(ys) + 6, max(3, int(size * .8))))
    for j, y in reversed(list(enumerate(rows))):
        x = min(xs) - 4 - rnd(j, 1, seed) * size
        while x < max(xs) + 4:
            i = int(x * 2); k = .72 + .62 * rnd(i, j, seed + 2); cx, cy = x, y + (rnd(i, j, seed + 1) - .5) * size * .9; x += size * (.85 + .5 * rnd(i, j, seed + 5))
            if (int(cx), int(cy)) not in m: continue
            d = 1 if rnd(i, j, seed + 4) > .42 else -1; z = size * k; o = brush([(cx + d * z * .1, cy - z * .9), (cx + d * z * .45, cy - z * .1), (cx - d * z * .25, cy + z * .95)], z * 1.1, z * 1.25, z * .3) & over; t = f(cx, cy) + (rnd(i, j, seed + 3) - .5) * .9; c = lambda n: cols[max(0, min(len(cols) - 1, int(t + n)))]
            l.put(o, c(0)); l.put(o - shift(o, -2, -1), c(1)); l.put(edge(o, 1, 0) | edge(o, 0, 1), c(2)); l.put(edge(o, -1, 0) - edge(o, 1, 0), c(-1))


TORSO = fill([(91, 122), (99, 103), (116, 92), (136, 87), (165, 91), (200, 94), (235, 92), (262, 87), (284, 89), (302, 101), (309, 126), (304, 154), (288, 177), (250, 190), (200, 194), (150, 192), (112, 186), (94, 166), (88, 143)])
FULL = fill([(76, 130), (83, 105), (102, 85), (134, 74), (166, 78), (200, 81), (236, 78), (264, 73), (292, 77), (316, 95), (324, 126), (316, 158), (296, 184), (252, 199), (200, 203), (150, 201), (106, 195), (82, 172), (74, 149)])
DOWN, UP = ((288, 118), (322, 130), (350, 146)), ((288, 112), (312, 98), (328, 76))


def form(x, y): return .2 + (1 - ball(198, 146, 122, 64, LIGHT)(x, y)) * 2.9


def body(l):
    """Under it all: ribs one could count, a hip, and the marks the shears leave side by side."""
    l.ink(TORSO, SKIN[2], LINE); thigh, shoulder = oval(130, 148, 38, 42) & TORSO, oval(276, 136, 30, 44) & TORSO; t, s = ball(130, 146, 42, 46, LIGHT), ball(276, 134, 36, 50, LIGHT)
    f = lambda x, y: (form(x, y) + .3 + (1 - t(x, y)) * 2.9) / 2 if (x, y) in thigh else (form(x, y) + .3 + (1 - s(x, y)) * 2.9) / 2 if (x, y) in shoulder else form(x, y) + .35
    l.tone(TORSO, SKIN, f, .5, (16, 3), 2); ribs = set()
    for i in range(7): ribs |= brush([(172 + i * 12, 106), (165 + i * 12, 132), (175 + i * 12, 162)], .6, 3, .8)
    l.tone(ribs & TORSO - thigh - shoulder, SKIN, lambda x, y: f(x, y) + .75); marks = {(x, y) for x, y in TORSO if (y - back(x) - (x // 40) % 2) % 8 == 0 and noise(x / 9, y / 3, 4) > .36}; l.tone(marks, SKIN, lambda x, y: f(x, y) + .6)
    for m in (thigh, shoulder): l.tone((edge(m, 1, 0) | edge(m, 1, 1)) & TORSO - edge(TORSO, 1, 0), SKIN, lambda x, y: f(x, y) + 1)
    l.put(edge(TORSO, 0, -1) & {q for q in TORSO if q[0] < 250}, SKIN[0]); tail = brush([(95, 112), (86, 120), (84, 133)], 9, 8, 5); l.ink(tail, SKIN[3], LINE); l.put(edge(tail, -1, 0), SKIN[1])


def legs(l):
    for pts, w in ((((118, 178), (138, 196), (172, 198)), (18, 11, 9)), (((274, 172), (296, 181), (313, 190)), (18, 13, 10)), (((312, 193), (294, 197), (276, 199)), (9, 9, 8))):
        m = brush(pts, *w); l.ink(m, FACE[2], LINE); l.tone(m, FACE, lambda x, y: 1.6 + (y - 178) / 14, .6, (7, 2), 3); l.put(edge(m, 0, -1), FACE[0]); x, y = pts[-1]; d = 1 if x < 200 else -1; h = poly((x, y - 5), (x + 9 * d, y - 4), (x + 12 * d, y + 5), (x - 1 * d, y + 5)); l.ink(h, '4a3a44', LINE); l.put(edge(h, 0, -1), '8b7476')


def neck(l, way, woolly):
    m = brush(way, *((66, 50, 34) if woolly else (50, 33, 26)));
    if woolly: l.put(near(m), LINE); l.put(m, WOOL[2]); locks(l, m, lambda x, y: form(x, y) * .8 + .3 + max(0, (x - 300) / 60), 31)
    else: l.ink(m, SKIN[2], LINE); l.tone(m, SKIN, lambda x, y: 1 + (y - 92) / 34 + (x - 300) / 60, .6, (9, 3), 5); l.put(edge(m, 0, -1), SKIN[0])
    return m


def head(l, at, deg, ear=0, eye='rests'):
    """Long, dark and grown: the bridge of her nose in the light, a small eye that has seen barns before. `ear`, how far back it goes."""
    T = lambda *pts: turn(list(pts), deg, at); far = fill(T((-6, -14), (2, -25), (11, -30), (13, -24), (6, -12))); l.ink(far, FACE[3], LINE)
    m = fill(T((-20, -6), (-12, -16), (2, -17), (16, -10), (32, -2), (42, 6), (44, 13), (38, 18), (26, 17), (10, 18), (-6, 20), (-18, 12))); l.ink(m, FACE[2], LINE); inv = lambda x, y: turn([(x - at[0], y - at[1])], -deg, (0, 0))[0]
    def f(x, y): a, b = inv(x, y); return .9 + (b + 14 - max(0, a - 6) * .32) / 11 + max(0, -a - 6) / 16
    l.tone(m, FACE, f, .5, (8, 3), 3); l.runs(m, 2); l.put(stroke(T((-4, 16), (8, 12), (18, 12))), FACE[4], m); l.put(stroke(T((-6, -15), (8, -13), (24, -5), (38, 3))), FACE[0], m)
    l.put(fill(T((36, 5), (43, 8), (43, 13), (38, 12))), FACE[3], m); l.put(stroke(T((38, 8), (41, 10))), LINE, m); l.put(stroke(T((42, 14), (36, 14.5), (27, 13))), LINE, m)
    ex, ey = T((8, -5))[0]; ex, ey = int(ex), int(ey); l.put(box(ex - 4, ey - 3, 9, 7) - {(ex - 4, ey - 3), (ex + 4, ey - 3), (ex - 4, ey + 3), (ex + 4, ey + 3)}, FACE[3], m)
    if eye == 'rests': l.put({(ex - 3, ey), (ex - 2, ey + 1), (ex - 1, ey + 1), (ex, ey + 1), (ex + 1, ey + 1), (ex + 2, ey + 1), (ex + 3, ey)}, LINE); l.put(box(ex - 2, ey - 1, 5, 1), FACE[1])
    else: l.put(box(ex - 2, ey - 1, 5, 3) | {(ex - 3, ey), (ex + 3, ey)}, LINE); l.put({(ex - 1, ey - 1)}, 'f6e2c0'); l.put(box(ex - 3, ey - 3, 6, 1), FACE[1])
    e = fill(T((-10, -11), (-20 - ear * 3, -17 - ear), (-33 - ear, -14 + ear * 5), (-36, -7 + ear * 7), (-24, -4 + ear * 3), (-12, -4))); l.ink(e, FACE[1], LINE); l.tone(e, FACE, lambda x, y: 1 + (y - at[1] + 14) / 7, .4, (6, 2), 4); l.put(edge(e, 0, -1), FACE[0]); return m


def cut(x, k): return back(x) + BLOWS[k - 1] if k else -99


def puff(l, x, y, r, on=None):
    """A head of wool where it was cut: the cleanest of it."""
    o = oval(x, y, r, r * .84); l.put(near(o), WOOL[5], on) if on else None; l.put(o, WOOL[0]); l.put(o - shift(o, -2, -2), WOOL[1]); l.put(o - shift(o, -1, -1), WOOL[3]); l.put(stroke([(x - r * .5, y + 1), (x - r * .1, y - r * .4), (x + r * .4, y)]), WOOL[2], o); return o


def coat(l, k, x0=0, x1=W):
    """What is still on her once `k` long blows have gone by, from `x0` to `x1`."""
    m = {(x, y) for x, y in FULL if x0 <= x < x1 and y > cut(x, k)}
    if not m: return m
    for x, y in {q for q in near(FULL) if x0 + 4 < q[0] < x1 - 4 and q[1] > cut(q[0], k) + 6}:
        if (x * 7 + y * 3) % 9 == 0: m |= {q for q in oval(x, y, 5, 4) if q[1] > cut(q[0], k)}
    l.put({q for q in near(m) if x0 <= q[0] < x1}, LINE); l.put(m, WOOL[3]); locks(l, m, lambda x, y: form(x, y) + .2, 3 + k)
    if k:
        for i, x in enumerate(range(max(x0, 80), min(x1, 320), 8)): puff(l, x + 4, cut(x, k) + (i % 3) - 1, 5.6 + (i * 7 % 3) * .8, TORSO - m)
    return m


def turning(l, x, k):
    """Where the blade is, the fleece goes over: what it has freed hangs out towards us."""
    a, b = cut(x, k - 1) if k > 1 else back(x) - 12, cut(x, k); n = max(4, int((b - a) / 5))
    for i in range(n + 1): t = i / n; puff(l, x + 3 - 7 * math.sin(t * math.pi) + (i % 2) * 3, a + (b - a) * t, 7.4 - abs(t - .5) * 3, TORSO)


def cloud(l, at, wide, high, seed=5):
    """What has come off, all in one piece, and lies there as if it weighed nothing."""
    cx, foot = at; l.tint(oval(cx + 8, foot - 3, wide * 1.06, 8), '2c1a30', .55); balls = []
    for row, (n, lift, size) in enumerate(((4, .52, .56), (5, .26, .5), (6, .02, .4))):
        for i in range(n):
            t = (i + .5 + (rnd(i, row, seed) - .5) * .5) / n * 2 - 1; r = high * size * (.8 + .35 * rnd(i, row, seed + 1)); balls.append((cx + t * (wide * (1 - lift * .55) - r), foot - r * .82 - high * lift * (1 - t * t * .6), r * 1.25, r))
    l.put(near(set().union(*(oval(*b) for b in balls))) , LINE)
    for n, (x, y, rx, ry) in enumerate(balls):
        o = {q for q in oval(x, y, rx, ry) if q[1] <= foot}; b = ball(x, y, rx, ry, LIGHT); low = lambda p, q: max(0, (q - foot + high * .5) / high) * 2.3 + max(0, (p - cx) / wide) * .9
        l.put(o, WOOL[2]); locks(l, o, lambda p, q: -.1 + (1 - b(p, q)) * 2.5 + low(p, q), seed + n * 3, size=5.2)


def standing(l):
    """Up again: all the sheep there is, and she is looking at something else."""
    l.tint(oval(206, 205, 106, 9), '2c1a30', .5)
    for x, dark in ((156, 1), (246, 1)):
        hind = x < 200; m = brush([(x, 112), (x + 4, 142), (x - 8, 164), (x - 3, 198)], 36, 20, 10, 8) if hind else brush([(x, 120), (x - 1, 150), (x + 1, 174), (x - 1, 198)], 24, 14, 9, 8); l.ink(m, SKIN[4], LINE); l.tone(m, SKIN, lambda a, b: 3.6 + (b - 120) / 60, .5, (3, 8), x); low = {q for q in m if q[1] > 158}; l.tone(low, FACE, lambda a, b: 3 + (a - x) / 8); l.ink(box(x - 8, 197, 11, 6), '33262f', LINE)
    t = fill([(112, 100), (120, 84), (142, 77), (176, 82), (212, 84), (246, 79), (270, 78), (286, 88), (291, 108), (283, 131), (262, 143), (228, 144), (190, 138), (160, 131), (136, 134), (118, 126), (111, 113)]); l.ink(t, SKIN[2], LINE)
    g = ball(200, 112, 98, 36, LIGHT); f = lambda x, y: .4 + (1 - g(x, y)) * 2.9; l.tone(t, SKIN, f, .5, (16, 3), 2); ribs = set()
    for i in range(8): ribs |= brush([(176 + i * 11, 90), (169 + i * 11, 108), (178 + i * 11, 130)], .6, 3, .8)
    l.tone(ribs & t, SKIN, lambda x, y: f(x, y) + .8); marks = {(x, y) for x, y in t if (y - 80 + 3 * math.sin(x / 24)) % 8 < 1 and noise(x / 9, y / 3, 4) > .36}; l.tone(marks, SKIN, lambda x, y: f(x, y) + .6); l.put(edge(t, 0, -1), SKIN[0])
    for pts, w, x in ((((136, 108), (142, 138), (126, 164), (133, 202)), (48, 25, 11, 9), 130), (((266, 112), (264, 148), (266, 176), (263, 202)), (36, 16, 10, 9), 264)):
        m = brush(pts, *w); new = m - t; l.put(near(m) - t - m, LINE); l.tone(m, SKIN, lambda a, b: 1.0 + (a - x + 14) / 17 + max(0, (b - 104) / 62), .5, (4, 9), x); l.put(edge(m, 1, 0) & t, SKIN[4]); low = {q for q in m if q[1] > 160 + (q[0] % 3)}; l.tone(low, FACE, lambda a, b: 1.4 + (a - x) / 5, .5, (2, 9), x); l.put(edge(low, -1, 0), FACE[0]); h = poly((x - 3, 200), (x + 7, 200), (x + 9, 208), (x - 5, 208)); l.ink(h, '4a3a44', LINE); l.put(edge(h, 0, -1), '8b7476')
    tail = brush([(115, 96), (106, 104), (106, 120)], 9, 8, 5); l.ink(tail, SKIN[3], LINE); l.put(edge(tail, -1, 0), SKIN[1])
    n = brush([(270, 102), (290, 86), (305, 66)], 48, 33, 26); l.put(near(n) - t, LINE); l.tone(n, SKIN, lambda x, y: .7 + (x - 282 + (y - 78) * .6) / 15, .6, (4, 7), 5); l.put(edge(n, -1, 0) - t, SKIN[0])
    # the back of her head, one ear our way, and her nose where we aren't
    M = lambda *q: [(x - 3, y + 13) for x, y in q]
    far = fill(M((326, 33), (337, 22), (346, 21), (344, 29), (334, 39))); l.ink(far, FACE[3], LINE); m = fill(M((301, 44), (308, 30), (322, 27), (335, 33), (350, 39), (362, 45), (366, 53), (360, 60), (344, 62), (328, 67), (311, 66), (302, 56))); l.ink(m, FACE[2], LINE); l.tone(m, FACE, lambda x, y: .8 + (y - 43) / 14 + (x - 317) / 50, .5, (7, 3), 6); l.runs(m, 2); l.put(stroke(M((308, 31), (322, 28), (336, 34), (352, 41))), FACE[0], m)
    l.put(stroke(M((337, 45), (341, 47), (345, 46))), LINE, m); l.put(stroke(M((338, 43), (342, 44), (346, 44))), FACE[1], m); l.put({M((361, 50))[0], M((362, 51))[0]}, LINE); l.put(stroke(M((362, 58), (352, 58), (345, 57))), FACE[4], m)
    e = fill(M((312, 40), (300, 37), (288, 41), (283, 49), (294, 51), (309, 49))); l.ink(e, FACE[1], LINE); l.tone(e, FACE, lambda x, y: 1 + (y - 51) / 6, .4, (6, 2), 4); l.put(edge(e, 0, -1), FACE[0])


def shears(n):
    """One piece of steel bent round on itself, the two points at work; ours is the fist that closes it. Its foot is the points."""
    l = Layer(190, 190); tx, ty = 177, 30; wide = (16, 9, 2)[n]
    sleeve(l, (100, 54), (84, 84), (60, 128), (34, 200))
    bow = brush([(115, 24), (93, 20), (85, 36), (93, 52), (115, 50)], 5, 5, 5); l.ink(bow, STEEL[2], LINE); l.tone(bow, STEEL, lambda x, y: 1 + (y - 20) / 11, .4, (4, 2), 1)
    for side in (1, -1):
        y0 = ty + side * wide * .5; heel = 36 + side * (wide * .55 + 3)
        b = poly((tx, y0), (tx - 30, y0 + (heel - y0) * .5 - side * 6), (115, heel - 6), (111, heel + 5), (tx - 24, y0 + (heel - y0) * .5 + side * 2 + 3)); l.ink(b, STEEL[1], LINE); l.tone(b, STEEL, lambda x, y: .6 + (y - heel + 8) / 6 + (x < 127) * 1, .5, (12, 2), 3 + side); l.put(edge(b, 0, -1), STEEL[0])
    glove(l, 105, 40, -8); return l.image()


# ---- Bram ------------------------------------------------------------------------

def bram(look='calm'):
    """Over the hurdle, on both his arms. He has found where it holds him best."""
    from reaping import his_head
    P.N = S.N = 128; s = S.Sitter('brown', (44, 31), 9, jaw=1.2, chin=.6); C = S.BLUE
    s.cel([(33, 50), (18, 52), (8, 59), (4, 72, 1), (90, 72, 1), (85, 60), (68, 52), (50, 50)], C, [[(62, 50), (78, 56), (92, 72), (68, 72)]], [[(12, 58), (22, 53), (30, 54), (16, 63), (8, 70), (7, 66)]], [(2, 3, (26, 58), (22, 66), (22, 72))])
    s.neck(1.4); s.cel([(27, 50, 1), (34, 54), (42, 57, 1), (52, 55), (58, 51, 1), (62, 55), (52, 60), (43, 63, 1), (33, 59), (22, 54)], C, lines=[(2, 2, (29, 54), (36, 58), (43, 60))]); his_head(s, look)
    s.cel(S.brush([(87, 62), (76, 73), (42, 70)], 17, 15, 11), C, lines=[(2, 2, (82, 72), (68, 77), (54, 74))], edge=(1, 2)); s.cel(S.brush([(44, 70), (38, 69), (32, 68)], 9, 9, 8), s.S, edge=(1, 2))
    s.cel(S.brush([(7, 62), (22, 77), (58, 71)], 18, 16, 12), C, lines=[(2, 2, (14, 72), (28, 81), (48, 76)), (3, 1.4, (18, 77), (32, 82), (46, 78))], edge=(1, 2)); s.cel(S.brush([(57, 71), (63, 69), (69, 68)], 9, 9, 8), s.S, edge=(1, 2)); s.hand('fist', 64, 62)
    return s.image()


def mock(out):
    """The second long blow, half way; and after the last."""
    l = barn(); back_ = l.image(); rail = Layer(W, H); hurdle(rail); ours = []
    for look in ('low', 'glad'): i = back_.copy(); i.alpha_composite(bram(look), (26, 0), (0, 8)); i.alpha_composite(rail.image()); ours.append(i)
    l = Layer(W, H); at = 222; neck(l, DOWN, True); legs(l); body(l); coat(l, 1, at, W); coat(l, 2, 0, at); turning(l, at, 2); head(l, (362, 148), 16); cloud(l, (206, 228), 78, 27)
    a = ours[0]; a.alpha_composite(l.image()); a.alpha_composite(shears(1), (at - 177 + 4, int(cut(at, 2)) - 30))
    l = Layer(W, H); l.at = (-26, 0); standing(l); s2 = l.image(); l = Layer(W, H); cloud(l, (128, 228), 88, 46); b = ours[1]; b.alpha_composite(s2); b.alpha_composite(l.image())
    im = Image.new('RGBA', (W * 2, H)); im.paste(a, (0, 0)); im.paste(b, (W, 0)); im.save(out)


if __name__ == '__main__':
    mock(sys.argv[1])
