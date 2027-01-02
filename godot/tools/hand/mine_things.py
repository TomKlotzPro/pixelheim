"""What one opens a face of rock with (features/trade_mine/mine_screen.gd), and who stands by: Garrick, the small hammer that asks and
the big one that answers, the wedges, the ore as it shows on each rock, and what slept inside.

python -B mine_things.py [folder]: draws mine_things.png and .json again from nothing, in assets/world/. The rock itself is
mine_faces.py's, and the faces as they stand in the world mine_places.py's."""
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[0:0] = [HERE + '/../portraits', HERE + '/../opening']  # before this folder: its kit.py is another
import kit as P
import sitter as S
from brushes import *
from PIL import Image
from hands_forge import dusk, pack, rgb, WORLD

LINE = '1c1228'
IRON, WOOD, LEATHER, WINE, RED, BRASS, ASH, JET, COAL = S.IRON, S.WOOD, S.LEATHER, S.WINE, S.RED, S.BRASS, S.ASH, S.JET, S.COAL
GLOVE = 'dba063 a86c40 74483a 482e33 24172a'.split()
CHALK, CHALKED = 'e6ddcf', '9a919f'
N = 128


# ---- Garrick ---------------------------------------------------------------------

def garrick(look='side', hand=False):
    """As in his portrait, from the belt up, by the rock's near end: the coat he used to count days on, and his own pick."""
    P.N = S.N = N
    s = S.Sitter('tan', (40, 34), jaw=2, chin=1.2, ridge=.6); T = s.T; C = WINE
    s.cel(S.brush([(80, 128), (80, 84), (79.6, 30)], 4.6, 4.6, 4.4), WOOD, edge=(1, 1)); s.cel([(62, 41, 1), (67, 32), (75, 27), (84, 27.4), (89.6, 32), (90, 36, 1), (83, 33.4), (75, 33.4), (68, 36.6)], IRON, [[(78, 30), (90, 33), (89, 37), (76, 33)]]); s.cel([(75.4, 25.6, 1), (84.4, 25.6, 1), (84.4, 35.4, 1), (75.4, 35.4, 1)], IRON)
    s.cel([(33, 55), (20, 58), (9, 66), (4, 82), (3, 104), (5, 128, 1), (76, 128, 1), (78, 106), (77, 84), (72, 68), (61, 59), (48, 55)], C, [[(58, 57), (72, 64), (80, 84), (80, 130), (64, 130), (60, 86)]], [[(14, 64), (24, 59), (28, 61), (16, 70), (10, 86), (6, 92), (6, 78)]],
          [(2, 3.4, (22, 66), (18, 84), (20, 110)), (3, 1.4, (21, 72), (18, 92), (20, 116)), (2, 2.6, (40, 70), (37, 92), (39, 120)), (0, 2, (31, 66), (28, 86), (29, 112)), (3, 2.4, (59, 66), (58, 88), (62, 116)), (3, 1.6, (48, 74), (46, 96), (48, 122))])
    s.neck(1.6); s.cel([(25, 56, 1), (32, 60), (40, 63, 1), (48, 60.6), (53.4, 57, 1), (55, 60), (48, 65.6), (40.6, 68, 1), (31, 64.6), (22, 59.4)], C, lines=[(2, 2, (27, 60), (34, 64), (40, 66))])
    s.cel([(5, 112, 1), (77, 112, 1), (77, 119, 1), (5, 119, 1)], LEATHER, edge=(1, 1)); s.cel([(36, 110.4, 1), (46, 110.4, 1), (46, 120.6, 1), (36, 120.6, 1)], BRASS, edge=(1, 1)); s.put(S.stroke([(38.5, 113), (43.5, 113)]) | S.stroke([(38.5, 118), (43.5, 118)]), BRASS[3])
    s.ear(); s.face(2); s.shaved(.42); up = look == 'up'
    s.eyes(look, '4a3a34'); s.nose(.4, .8, .5, 1)
    if up: s.brows(ASH, ((-10.6, -5), (-6.4, -7.4), (-2, -5.6)), ((1.8, -6.4), (4.6, -8), (7.6, -6)), 3)
    else: s.brows(ASH, w=3)
    if up: s.put(S.fill(T([(-3, 15), (3.6, 15), (3, 18.6), (-2, 18.8)])), '3a1826', s.f); s.put(S.stroke(T([(-2, 15.4), (2.8, 15.4)])), 'e8dac6', s.f)
    s.on(COAL, [(1.4, 9.4), (-3, 10.2), (-7.6, 13.6), (-10, 18.6, 1), (-5.4, 17.4), (-1, 14.6), (1.6, 13.6, 1), (4.4, 14.8), (7.6, 17.4, 1), (7.4, 12.6), (4.4, 10)], lit=[[(0, 10.4), (-4, 11.6), (-7, 14.6), (-3, 13)]], lines=[(3, 1, (.4, 12), (-4, 14.6), (-8, 17.4)), (3, 1, (2.4, 11.4), (5, 13.4), (6.6, 15.6))])
    if not up: s.put(S.stroke(T([(-1, 15.6), (3.4, 15.4)])), s.S[4])
    h = s.on(JET, [(-12, 4, 1), (-14.4, -1), (-14.8, -8), (-12.6, -12, 1), (-11, -15.4, 1), (-7.6, -14.4), (-5, -17.6, 1), (-1.6, -15.4), (2, -17, 1), (4.4, -13.8), (7.4, -14, 1), (8.4, -8), (8, -4, 1), (5, -8.4), (0, -8), (-4, -9.6), (-8.4, -7), (-10.4, -2), (-10.8, 3, 1)], [[(3, -14), (9, -12), (8, -4), (4, -9)]],
             lines=[(0, 2, (-12.4, -6), (-10, -11), (-5, -14)), (3, 1, (-8, -8), (-6, -12), (-4, -15)), (3, 1, (0, -9), (0, -12), (2, -15)), (3, 1, (-11.6, -2), (-11.6, -7), (-9, -11))]); s.put(S.stroke(T([(-12.4, -1), (-11.4, 3)])) | S.stroke(T([(-13, -3), (-12, 1)])), ASH[1], h)
    for x in (20, 23.4, 26.8, 30.2): s.put(S.stroke([(x + .5, 76), (x - .5, 83)]), 'ead9c6')
    s.put(S.stroke([(16, 81.4), (24, 79.6), (33, 76.8)]), 'ead9c6')
    # the arm that has the pick, its elbow on his belt
    s.cel(S.brush([(70, 70), (82, 92), (80, 76)], 16, 15, 12), C, lines=[(2, 2, (74, 78), (80, 90), (84, 88))], edge=(1, 2)); s.hand('grip', 75, 62)
    if hand:                                                               # and the other, when the roof speaks: flat, and down
        s.cel(S.brush([(14, 74), (16, 96), (44, 92)], 18, 17, 13), C, lines=[(2, 2, (18, 84), (24, 96), (40, 96))], edge=(1, 2)); s.spread(54, 90, ((12, -7), (14, -2.4), (13.4, 2.2), (11, 6.4)), 3.6); s.lock(3.8, s.S, (50, 88), (53, 82), (56, 79), ink=s.S[4])
    return s.image()


def by_lamp(im):
    """The same with the lamp on the rock beside him: what looks that way takes it, in three flat steps."""
    out = im.copy(); d, e = im.load(), out.load()
    for y in range(im.height):
        for x in range(im.width):
            p = d[x, y]
            if not p[3] or sum(p[:3]) < 150: continue
            n = (0, .12, .26, .38)[min(3, int(max(0, (x - 18) / 62) * 4))]; light = (255, 190, 112) if sum(p[:3]) > 330 else (206, 104, 66)
            e[x, y] = tuple(round(min(255, a * (1 + n * .3) * (1 - n) + b * n)) for a, b in zip(p[:3], light)) + (255,)
    return out


# ---- the hammers -----------------------------------------------------------------

def glove(l, x, y, deg=0):
    """A fist in a glove round a shaft that goes through it: every courier's, whoever they are."""
    m = poly(*turn([(-6, -5), (5, -6), (7, -2), (6.4, 5), (-4, 6), (-7, 1)], deg, (x, y))); l.ink(m, GLOVE[1], LINE); l.put(edge(m, -1, 0) | edge(m, 0, -1), GLOVE[0]); l.put(edge(m, 1, 0) | edge(m, 0, 1), GLOVE[2])
    for i in (-2.4, .8, 4): a, b = turn([(-5.4, i), (1.6, i - .8)], deg, (x, y)); l.put(stroke([a, b]), GLOVE[3], m)
    return m


def head(l, at, deg, long_, thick, k=0):
    """A block of iron across its shaft's end, its two faces worn bright."""
    T = lambda q: turn([q], deg, at)[0]; a, b = long_ / 2, thick / 2
    m = poly(*[T(q) for q in ((-a, -b + 1), (-a + 2, -b), (a - 2, -b), (a, -b + 1), (a, b - 1), (a - 2, b), (-a + 2, b), (-a, b - 1))]); l.ink(m, IRON[2], LINE)
    inv = lambda x, y: turn([(x - at[0], y - at[1])], -deg, (0, 0))[0]
    l.tone(m, [IRON[0], IRON[1], 'a09eb0', IRON[2], '5f5d76', IRON[3]], lambda x, y: 2.2 + inv(x, y)[1] / b * 1.5 + inv(x, y)[0] / a * .6, .7, (6, 2), 9 + k); l.tidy(m)
    for i in (-a + 3, a - 3): l.put(poly(*[T(q) for q in ((i - .6, -b), (i + .6, -b), (i + .6, b), (i - .6, b))]), IRON[3], m)
    l.put({q for q in m if (q[0] - 1, q[1] - 1) not in m and (q[0], q[1] - 1) not in m}, IRON[0]); return m


def rod(l, a, b, w, cols):
    """A straight shaft, lit along the side it has to the lamp."""
    k = math.hypot(b[0] - a[0], b[1] - a[1]); nx, ny = -(b[1] - a[1]) / k, (b[0] - a[0]) / k; nx, ny = (nx, ny) if nx + ny > 0 else (-nx, -ny)
    m = brush([a, b], w, w * .94, w * 1.1); l.ink(m, cols[1], LINE); across = lambda x, y: ((x + .5 - a[0]) * nx + (y + .5 - a[1]) * ny) / (w / 2)
    l.tone(m, [cols[0], cols[1], cols[1], cols[2]], lambda x, y: (across(x, y) + 1) * 2); return m


SLEEVE = '3a2b45 2b1f37 21172c 170f21'.split()


def sleeve(l, *pts):
    """Our own arm, between us and the lamp: all dark, one line of light along it, and broader as it comes to us."""
    m = brush(pts, 12, 21, 33, 44); l.ink(m, SLEEVE[1], SLEEVE[3]); left = lambda i: {q for q in m if (q[0] - i, q[1] - (i > 2)) not in m}
    l.put(left(7), SLEEVE[0]); l.put({q for q in m if (q[0] + 6, q[1]) not in m}, SLEEVE[2]); top = pts[0][1]; l.put({q for q in left(1) if q[1] < top + 150}, '7a5040'); l.put({q for q in left(1) if q[1] < top + 62}, 'cf935a')
    (x, y) = pts[1]
    for i, n in ((-12, 7), (0, 10), (9, 8)): l.put(stroke([(x - n, y + i + 4), (x - 1, y + i), (x + n * .6, y + i + 1)]), SLEEVE[2], m)


def hammer():
    """The small one, that asks: held off, drawn back, and on the rock. Its face touches at its foot."""
    out = []
    for deg, off in ((16, (9, -5)), (44, (17, -13)), (0, (0, 0))):
        l = Layer(146, 250); px, py = 30, 30; cx, cy = px + off[0], py + off[1]; way = 38 + deg * .9
        ux, uy = math.cos(math.radians(way)), math.sin(math.radians(way)); sx, sy = cx + 5, cy + 1; gx, gy = sx + ux * 25, sy + uy * 25
        sleeve(l, (gx + 5, gy + 6), (gx + 21, gy + 40), (gx + 42, gy + 100), (gx + 58, gy + 200)); rod(l, (sx - ux * 3, sy - uy * 3), (sx + ux * 34, sy + uy * 34), 3.6, WOOD)
        head(l, (sx - .5, sy), way - 90, 13, 7); glove(l, gx, gy, way - 20); out.append(l.image())
    return out


LIFTS = 6                                                                  # how many pictures from the wedge to over the head


def sledge():
    """The big one: on the wedge, then up, a step a picture. What strikes is its face, at its foot."""
    out = []
    for i in range(LIFTS):
        l = Layer(222, 322); hub = (148, 180); (hx, hy), (ax, ay), (bx, by), end = turn([(-82, -65), (-22, -14), (-44, -32), (8, 8)], i * 13.5, hub); deg = math.degrees(math.atan2(hub[1] - hy, hub[0] - hx))
        sleeve(l, (bx + 5, by + 6), (bx + 30, by + 44), (bx + 42, by + 104), (bx + 50, by + 240)); rod(l, (hx, hy), end, 5.4, WOOD); head(l, (hx, hy), deg - 90, 32, 17, 3); glove(l, bx, by, deg)
        sleeve(l, (ax + 4, ay + 6), (ax + 16, ay + 44), (ax + 30, ay + 104), (ax + 40, ay + 240)); rod(l, ((ax + bx) / 2, (ay + by) / 2), end, 5.4, WOOD); glove(l, ax, ay, deg); out.append(l.image())
    return out


def wedge(size, lit, home=False):
    """A wedge in the crack, of iron dark enough for its rings of white paint to be counted at a glance, as many as the blow it wants, the first `lit` of them alight. Driven home, its head alone is left."""
    l = Layer(40, 40); long_, wide = (0, 13, 18, 23)[size], (0, 7, 9, 11)[size]; x, y = 12, 30
    out = (.5, -.86); a, b = (x, y), (x + out[0] * long_, y + out[1] * long_)
    if home: a = (x - out[0] * 2, y - out[1] * 2); b = (x + out[0] * 3, y + out[1] * 3)
    nx, ny = -out[1], out[0]; w0, w1 = (wide * .22, wide * .5) if not home else (wide * .46, wide * .5)
    m = poly((a[0] - nx * w0, a[1] - ny * w0), (b[0] - nx * w1, b[1] - ny * w1), (b[0] + nx * w1, b[1] + ny * w1), (a[0] + nx * w0, a[1] + ny * w0)); l.ink(m, IRON[2], LINE)
    far = lambda q: ((q[0] + .5 - x) * nx + (q[1] + .5 - y) * ny) / wide
    l.tone(m, ['7f7c98', '5f5d76', '46445c', '332f47'], lambda p, q: 1.4 + far((p, q)) * 2.6); cap = oval(b[0], b[1], wide * .62, wide * .44); l.ink(cap, IRON[1], LINE); l.put({q for q in cap if (q[0] - 1, q[1] - 1) not in cap}, IRON[0]); l.put({q for q in cap if (q[0] + 1, q[1] + 1) not in cap}, IRON[2])
    if not home:
        for i in range(size):
            k = (0, 5, 4, 3.4)[size] + 5 * i; band = {q for q in m if 0 <= (q[0] + .5 - x) * out[0] + (q[1] + .5 - y) * out[1] - k < 2.8}; l.put(band, 'ffc24e' if i < lit else 'fffaf0'); l.put({q for q in band if far(q) > .2}, 'ee7a2c' if i < lit else 'd8cfd6')
    return l.image()


def marks():
    """What stays of a tap: a ring of chalk where it rang, a bruise where it didn't."""
    ring = Layer(20, 18); m = oval(10, 9, 7.6, 6.4) - oval(10.4, 9.2, 6.2, 5); m = {q for q in m if not (q[0] > 12 and q[1] < 6)}
    for q in m: ring.put({q}, CHALKED if noise(q[0] / 2.6, q[1] / 2.6, 5) < .34 else CHALK)
    ring.put(stroke([(13, 4), (16, 1.4)]), CHALK)
    bruise = Layer(8, 6); bruise.put({(2, 2), (3, 1), (4, 1), (5, 2), (4, 3), (3, 3)}, 'a89a9c'); bruise.put({(3, 2), (4, 2)}, 'd8cabe'); return ring.image(), bruise.image()


# ---- what shows on the rock --------------------------------------------------------

def nugget(l, x, y, r, cols, seed, k=7):
    """A lump with planes: lit from the upper left, a glint on its shoulder."""
    pts = [(x + math.cos(a) * r * (.8 + .4 * rnd(i, 1, seed)), y + math.sin(a) * r * (.72 + .36 * rnd(i, 2, seed))) for i in range(k) for a in [i * math.tau / k + rnd(seed, 3)]]; m = poly(*pts); l.ink(m, cols[2], LINE)
    for i in range(k):
        (a, b), (c, d) = pts[i], pts[(i + 1) % k]; side = poly((x - r * .12, y - r * .14), (a, b), (c, d)) & m; mx, my = (a + c) / 2 - x, (b + d) / 2 - y; l.put(side, cols[max(0, min(len(cols) - 1, round(2 + (mx * .6 + my * .8) / r * 2)))])
    l.put({(round(x - r * .4), round(y - r * .45)), (round(x - r * .4) + 1, round(y - r * .45))}, 'ffffff' if r > 3 else cols[0]); return m


METAL, HOT, GLASS, COALS = 'd6d8ec 9a9cc0 64668e 403f64 2a2848'.split(), 'fff0b0 ffc24e f5822f b93d2d 6a2230'.split(), 'e4f6dc 9ad8b4 56a68a 2f6e68 1d4650'.split(), 'e8e2ff a49ce0 6a62b8 413a84 282254'.split()


def ore(name):
    """What shows of it at the seam's end, set in the rock."""
    l = Layer(40, 30)
    if name in ('blackiron', 'black_seam', 'ember'):
        cols = {'blackiron': METAL, 'black_seam': COALS, 'ember': HOT}[name]
        for i, (x, y, r) in enumerate(((12, 17, 6.4), (23, 13, 5), (21, 21, 3.8), (31, 18, 4.2), (7, 10, 2.8), (30, 9, 2.4))): nugget(l, x, y, r, cols, 11 + i + len(name), 6)
    elif name == 'old_steel':                                              # a blade's end, a boss and some rings: what the wall was mended with
        b = poly((5, 24), (26, 6), (32, 4), (30, 10), (9, 27)); l.ink(b, IRON[2], LINE); l.put({q for q in b if (q[0] - 1, q[1] - 1) not in b}, IRON[0]); l.put({q for q in b if (q[0] + 1, q[1] + 1) not in b}, '5f5d76')
        for x, y in ((12, 21), (13, 20), (18, 16), (22, 12), (23, 12), (17, 17)): l.put({(x, y), (x + 1, y)}, 'b06640')
        for x, y in ((25, 20), (30, 22), (28, 17), (33, 18)): o = oval(x, y, 2.8, 2.5) - oval(x, y, 1.4, 1.2); l.ink(o, IRON[1], LINE); l.put({q for q in o if q[1] > y}, IRON[3])
    elif name == 'ice':                                                    # a lily, open, as it was
        for i in range(6): a = i * math.tau / 6 + .3; tip = (20 + math.cos(a) * 11, 15 + math.sin(a) * 8.6); p = fill([(20, 15, 1), (20 + math.cos(a + .5) * 6.4, 15 + math.sin(a + .5) * 5), (*tip, 1), (20 + math.cos(a - .5) * 6.4, 15 + math.sin(a - .5) * 5)]); l.ink(p, 'cfe8f0' if i % 2 else 'e8f6f4', '3c6c96'); l.put(stroke([(20, 15), ((20 + tip[0]) / 2, (15 + tip[1]) / 2)]), '9cc8dc', p)
        l.put(oval(20, 15, 2.6, 2.2), 'f6dc8e'); l.put({(19, 14), (20, 14)}, 'fff6d0')
    else:
        for i, (x, y, r) in enumerate(((10, 17, 5), (20, 12, 4.4), (27, 20, 5.2), (34, 12, 3.2))): nugget(l, x, y, r, GLASS, 31 + i, 7)
        o = oval(18.5, 21, 3.4, 3.4); l.ink(o, 'e9e2ea', LINE); l.put({q for q in o if q[0] + q[1] > 40}, 'b9a9c6'); l.put({(17, 19), (18, 19), (17, 20)}, 'ffffff')
    return l.image()


# ---- what slept in it --------------------------------------------------------------

def slab(l, cols, seed=1):
    """A split stone, its clean side to us."""
    m = poly((6, 12), (16, 5), (34, 4), (49, 9), (53, 24), (46, 37), (26, 41), (9, 35), (3, 24)); l.ink(shift(m, 0, 3) | m, cols[3], LINE); l.tone(m, cols[:3], lambda x, y: .3 + (x + y) / 52, 1.1, (9, 3), seed); l.tidy(m); l.put(edge(m, 0, -1) | edge(m, -1, 0), cols[0]); return m


def find(name):
    l = Layer(56, 48); STONE = 'c9a888 a3826e 7d6158 4b3a46'.split()
    if name == 'fern':
        m = slab(l, STONE, 4); stem = [(28, 38), (27, 26), (30, 14), (36, 8)]; l.put(stroke(stem), '3d2c3a', m)
        for i in range(8):
            t = .1 + i * .105; k = int(t * 40); q = curve([(p[0], p[1]) for p in stem], False, 24); x, y = q[min(len(q) - 1, int(t * len(q)))]; n = 14 * (1 - t) ** .8 + 2
            for w in (-1, 1): leaf = brush([(x, y), (x + w * n * .6, y - n * .22), (x + w * n, y - n * .1)], 1.6, 3.2, .8); l.put(leaf, '4a3542', m); l.put(stroke([(x, y), (x + w * n, y - n * .16)]), '2e2036', m)
    elif name == 'geode':
        m = oval(28, 24, 22, 18); m = {q for q in m if not (q[0] > 44 and q[1] < 12)}; l.ink(m, '7d6158', LINE); l.tone(m, ['b8977c', '8f7264', '6a5250', '4b3a46'], lambda x, y: 1 + (x - 20) / 22 + (y - 22) / 18, .9, (5, 3), 6); l.tidy(m)
        hole = poly((14, 20), (22, 11), (35, 10), (44, 19), (42, 32), (30, 38), (17, 33)); l.ink(hole, '5a3f86', 'e9ddf2')
        for i in range(13): a = i * math.tau / 13; x, y = 29 + math.cos(a) * 12.4, 24 + math.sin(a) * 11.4; p = poly((x + math.sin(a) * 3.4, y - math.cos(a) * 3.4), (x - math.sin(a) * 3.4, y + math.cos(a) * 3.4), (29 + math.cos(a + .2) * 4, 24 + math.sin(a + .2) * 3.6)) & hole; l.put(p, ('d9bff0', 'a981d6', '7f5cb4', 'c29de6')[i % 4]); l.put(stroke([(x, y), (29 + math.cos(a + .2) * 4, 24 + math.sin(a + .2) * 3.6)]), 'f3e6ff' if i % 3 == 0 else '6a489c', hole)
        l.put(oval(29, 24, 3.4, 3), '3a2560')
    elif name == 'button':
        m = oval(28, 24, 15, 15); l.ink(m, BRASS[1], LINE); l.tone(m, BRASS[:3], lambda x, y: .9 + (x + y - 52) / 17, .5, (5, 3), 2); l.put(oval(28, 24, 11.6, 11.6) - oval(28, 24, 10.4, 10.4), BRASS[2]); l.put({q for q in m if (q[0] - 1, q[1] - 1) not in m}, BRASS[0])
        for x, y in ((24.5, 20.5), (31.5, 20.5), (24.5, 27.5), (31.5, 27.5)): l.ink(oval(x, y, 1.8, 1.8), '2a1a2c', BRASS[2])
        l.put(stroke([(25, 21), (31, 27), (36, 36), (33, 42)]), 'b9a58e'); l.put(stroke([(31, 21), (25, 27)]), 'd8c8ae')                # a bit of thread still holds
    elif name == 'lamp':
        for y, w, h, c in ((38, 26, 5, 1), (12, 22, 5, 1)): b = box(28 - w // 2, y, w, h); l.ink(b, BRASS[c], LINE); l.put(edge(b, 0, -1), BRASS[0]); l.put(edge(b, 0, 1) | edge(b, 1, 0), BRASS[2])
        g = box(19, 17, 18, 21); l.ink(g, '4a5a70', LINE); l.tone(g, ['93a4b0', '64788c', '46566e', '33405a'], lambda x, y: (x - 17) / 6 + (y - 17) / 20, .8, (2, 7), 5)
        for x in (19, 27, 36): l.put(box(x, 17, 1, 21), BRASS[2])
        l.put(box(25, 33, 6, 5), BRASS[3]); l.put({(27, 32), (28, 31)}, '2a1a2c'); h = brush([(19, 12), (21, 4), (28, 2), (35, 4), (37, 12)], 1.8, 1.8, 1.8); l.ink(h, BRASS[1], LINE); l.put({(23, 22), (23, 23), (22, 24), (22, 25)}, 'dfe8ea')
        for x, y in ((21, 41), (33, 14), (34, 14), (26, 40), (18, 15)): l.put({(x, y)}, '6f8c70')                                     # green with the wait
    elif name == 'shell':
        m = slab(l, 'b9b296 918f80 6c6f70 42465a'.split(), 9)
        for i in range(150): t = i / 150; a = t * 15.5 + .4; r = 2 + 13.5 * t ** 1.25; x, y = 28 + math.cos(a) * r, 23 + math.sin(a) * r * .92; d = oval(x, y, 1 + 3.2 * t, 1 + 3 * t); l.put(d, ('dccfae', 'bca888')[int(a * 2.2) % 2], m)
        for i in range(150): t = i / 150; a = t * 15.5 + .4; r = 2 + 13.5 * t ** 1.25 + 1.5 + 3 * t; x, y = 28 + math.cos(a) * r, 23 + math.sin(a) * r * .92; l.put({(math.floor(x), math.floor(y))}, '4d4050', m)
    elif name == 'beetle':
        m = poly((10, 8), (30, 4), (48, 12), (50, 32), (36, 43), (14, 40), (5, 24)); l.ink(m, '8ec4dc', '2c5a86'); l.tone(m, 'dff4f6 b4dcea 8ec4dc 6aa4c8'.split(), lambda x, y: .6 + (x + y) / 42 + (1 if (x - y) % 29 < 4 else 0) * -.9, .8, (7, 2), 3); l.tidy(m)
        for a, b, c in (((20, 20), (14, 16), (11, 18)), ((19, 25), (13, 26), (10, 30)), ((22, 30), (17, 34), (17, 38)), ((35, 18), (40, 13), (44, 15)), ((37, 24), (43, 23), (46, 27)), ((35, 29), (40, 33), (40, 37))): l.put(stroke([a, b, c]), '26304e')
        b = oval(28, 25, 9, 7.6); l.ink(b, '3a4a86', '1c1e3a'); l.tone(b, '8f9ae0 5a68b4 3a4a86 2a3264'.split(), lambda x, y: .9 + (x + y - 50) / 8); l.put(stroke([(21, 21), (34, 29)]), '1c1e3a', b); h = oval(20.4, 20, 3.6, 3.4); l.ink(h, '2a3264', '1c1e3a'); l.put(stroke([(18, 18), (15, 12)]) | stroke([(20, 17), (20, 11)]), '1c1e3a')
    elif name == 'spoon':
        b = fill([(12, 9), (20, 6), (25, 12), (22, 20), (15, 21), (10, 16)]); h = brush([(21, 18), (29, 24), (31, 32), (40, 36), (47, 34)], 3, 3, 3, 4.6); l.ink(h | b, IRON[1], LINE); l.put({q for q in h | b if (q[0] - 1, q[1] - 1) not in h | b}, IRON[0]); l.put({q for q in h | b if (q[0] + 1, q[1] + 1) not in h | b}, IRON[2])
        d = fill([(13, 11), (19, 9), (22, 13), (20, 18), (15, 18), (12, 15)]); l.put(d, IRON[2]); l.put({q for q in d if (q[0] - 1, q[1] - 1) not in d}, IRON[3]); l.put({(17, 15), (18, 15), (19, 14)}, IRON[0])
        for x, y in ((30, 27), (30, 28), (36, 35), (24, 20), (12, 17)): l.put({(x, y), (x + 1, y)}, 'b06640')
    else:
        m = fill([(28, 4, 1), (34, 14), (40, 26), (36, 38), (28, 42), (19, 38), (16, 27), (22, 14)]); l.ink(m, '2c2244', '120a20'); l.tone(m, '7a6a9c 463a68 2c2244 1c1430'.split(), lambda x, y: 1.2 + (x - 26) / 12 + (y - 24) / 20, .7, (3, 6), 8); l.tidy(m)
        l.put(brush([(22, 20), (20, 27), (22, 34)], 1, 2.6, 1), 'efe6ff', m); l.put(brush([(35, 24), (35, 32), (30, 38)], 1, 3.6, 1), 'e0682c', m); l.put(brush([(36, 26), (35, 32), (32, 36)], .6, 1.6, .6), 'ffc24e', m)
    return l.image()


def small(im, drawn=False):
    """The same half as big, for its page of the notebook: of each four pixels the one most of them are, the lightest if none is (the
    darkest for what is `drawn` in lines), and its own line round it again, in the middle of its 28."""
    d = im.load(); on = {(x, y) for x in range(im.width) for y in range(im.height) if d[x, y][3]}
    on -= edge(on, 1, 0) | edge(on, -1, 0) | edge(on, 0, 1) | edge(on, 0, -1); ox, oy = min(x for x, _ in on), min(y for _, y in on); wide, tall = (max(x for x, _ in on) - ox) // 2, (max(y for _, y in on) - oy) // 2; here = {}
    for x in range(26):
        for y in range(26):
            four = [d[q][:3] for q in ((ox + 2 * x + i, oy + 2 * y + j) for i in (0, 1) for j in (0, 1)) if q in on]
            if len(four) > 1: here[x + (27 - wide) // 2, y + (27 - tall) // 2] = '%02x%02x%02x' % max(four, key=lambda c: (-sum(c) if drawn else four.count(c), sum(c)))
    l = Layer(28, 28); l.ink(set(here), IRON[2], LINE)
    for q, c in here.items(): l.put({q}, c)
    return l.image()


def tool(step):
    """One's own hammer, at each step: a mended one, a good one, and one with a mark on it."""
    l = Layer(32, 32); shaft = brush([(7, 27), (21, 11)], 3.6, 3, 3); l.ink(shaft, WOOD[1], LINE); l.put(edge(shaft, -1, 0), WOOD[0]); l.put(edge(shaft, 1, 0), WOOD[2]); head(l, (21, 11), 40, 17, 9, step)
    if step == 1: b = {q for q in shaft if 13 <= q[1] - q[0] * .1 < 18}; l.put(b, 'c9b08c'); l.put({q for q in b if q[1] % 2}, '8f7458')                 # bound with string where it split
    if step == 2: b = {q for q in shaft if 19 <= q[1] < 26}; l.put(b, LEATHER[2]); l.put({q for q in b if (q[0] + q[1]) % 3 == 0}, LEATHER[0])           # wrapped for one's own hand
    if step == 3: b = {q for q in shaft if 19 <= q[1] < 26}; l.put(b, RED[1]); l.put({q for q in b if (q[0] + q[1]) % 3 == 0}, RED[3]); l.put({(20, 10), (21, 10), (22, 11), (21, 12), (20, 12)}, BRASS[0]); l.put(edge(shaft, -1, 0) - b, BRASS[0])
    return l.image()


def brim():
    """The rim of one's own helmet, over the picture: one has stepped back, or not."""
    l = Layer(427, 44); m = {(x, y) for x in range(427) for y in range(44) if y < 30 - 21 * ((x - 213) / 213) ** 2 + 2 * noise(x / 40, 1, 3)}; l.put(m, LEATHER[3]); l.tone(m, ['8c5a3c', '684036', '4a2d31', '38232c', '291a25'], lambda x, y: 3.9 - (y - (8 - 21 * ((x - 213) / 213) ** 2)) / 7, .8, (16, 3), 4); rim = {q for q in m if (q[0], q[1] + 4) not in m}; l.put(rim, '7a4c38'); l.put(edge(m, 0, 1), LINE); l.put({q for q in rim if (q[0], q[1] + 3) in m}, 'a86c48')
    for x in range(8, 427, 12): y = max(q for p, q in m if p == x) - 7; l.put(box(x, y, 5, 1), 'c9a06c')
    return l.image()


ROCKS = ['blackiron', 'old_steel', 'ember', 'ice', 'sea', 'black_seam']
FINDS = ['fern', 'geode', 'button', 'lamp', 'shell', 'beetle', 'spoon', 'tear']
LOOKS = [('side', False), ('stern', False), ('up', True), ('shut', False), ('smile', False)]   # at the rock, at you, at the roof, a wince, pleased


def close():
    him = [garrick(*q) for q in LOOKS]; ring, bruise = marks()
    out = {'garrick': ([dusk(i, .3) for i in him], (0, 0)), 'garrick_lit': ([by_lamp(i) for i in him], (0, 0)), 'hammer': (hammer(), (30, 30)), 'sledge': (sledge(), (56, 128)), 'chalk': ([ring], (10, 9)), 'bruise': ([bruise], (4, 2)), 'brim': ([brim()], (0, 0))}
    for i in (1, 2, 3): out['wedge_%d' % i] = ([wedge(i, n) for n in range(i + 1)] + [wedge(i, 0, True)], (12, 30)); out['tool_%d' % i] = ([tool(i)], (16, 16))
    for n in ROCKS: im = ore(n); out['ore_' + n] = ([dusk(im, .55), im], (20, 15)); out['small_' + n] = ([small(im)], (14, 14))
    for n in FINDS: im = find(n); out['find_' + n] = ([im], (28, 24)); out['small_' + n] = ([small(im, n in ('fern', 'shell'))], (14, 14))
    return out


if __name__ == '__main__':
    folder = sys.argv[1] if len(sys.argv) > 1 else WORLD
    pack('mine_things', close(), folder, 1400)
