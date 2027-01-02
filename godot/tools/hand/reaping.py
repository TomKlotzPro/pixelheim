"""The reaping at the end of the afternoon (features/trade_fields/reaping_screen.gd): the country behind the wheat, the wheat that
stands before it and hides it, what lies down at each swing, the scythe, and Bram at the end of the row.

python -B reaping.py [folder]: draws reaping_field.png, reaping.png and .json again from nothing, in assets/world/."""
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
SUN = (74, 46)
FOOT, TALL = 178, 88                                                       # where the wheat stands, and how high
SKY = 'fff9e0 fff0bf fee0a0 f6ca90 e3b08e c79792 a2879d 80789c'.split()
WHEAT = 'fff4c2 fddc88 eeb957 d09342 a66b3c 794a39 50333a 33222f'.split()
GROUND = 'f8d996 e6bb72 cc9a58 a9784a 825843 5e413f 41303a'.split()
LEAF = 'd9cb6c a3a552 73844a 506a47 395046 283943'.split()
WALLS, TILES, SLATE = 'fdebc4 e8c69a b8937f 836a70'.split(), 'f4a060 cf6f44 99493c 66343b'.split(), 'b6b6c2 868aa2 5d6180 42445f'.split()


def rising(y0, *waves, x0=0, x1=W):
    """Ground that rolls: everything under a line of a few waves."""
    return {(x, y) for x in range(x0, x1) for y in range(y0 - 40, 130) if y > y0 - sum(h * math.sin(x / w + o) for h, w, o in waves)}


def house(l, x, foot, w, h, roof=TILES, gable=False, smoke=False):
    """One of the village's, a mile off: a lit wall, a roof with its light on the left, a window where somebody is in."""
    wall = box(x, foot - h, w, h); rise = max(4, round(w * .5)); top = foot - h
    r = poly((x - 1.5, top), (x + w / 2, top - rise), (x + w + 1.5, top)) if gable else poly((x - 2, top + 1), (x + 2, top - rise), (x + w - 2, top - rise), (x + w + 2, top + 1))
    if smoke:
        c = box(x + w - 6, top - rise - 3, 3, 6); l.put(near(c), SLATE[3]); l.put(c, WALLS[2])
        for k in range(16): l.tint(oval(x + w - 4 + k * .9 + 2 * math.sin(k / 3), top - rise - 6 - k * 1.7, 1 + k * .18, 1.2), 'fff3d2', .42)
    l.put(near(wall | r), LEAF[5]); l.tone(wall, WALLS, lambda a, b: .3 + (a - x) / w * 1.9); l.tone(r, roof, lambda a, b: .2 + (a - x) / w * 2.1 + (b - top + rise) / rise * .5, .7, (4, 1), x); l.put(edge(r, 0, 1) & wall, roof[3])
    for a in range(x + 3, x + w - 3, 5): l.put(box(a, foot - h + 2, 2, 2 if h < 9 else 3), 'ffe28a' if rnd(a, x, 3) > .35 else SLATE[3])


def tree(l, x, foot, r, seed):
    m = set()
    for k in range(7): m |= oval(x + (rnd(k, seed) - .5) * r * 1.5, foot - r * (.5 + rnd(k, seed, 2) * .9), r * .62, r * .55)
    l.put(near(m), LEAF[5]); l.tone(m, LEAF, lambda a, b: 1.6 + (a - x) / r * 1.3 + (b - foot + r) / r * 1.1, 1.0, (4, 2), seed); l.runs(m, 2)


def stook(l, x, foot, h):
    """Sheaves leaning on each other, and the shade they throw away from the sun."""
    l.tint(poly((x, foot), (x + h * .5, foot - 1), (x + h * 2.1, foot + h * .3), (x + h * .9, foot + h * .34)), '5b3a48', .45)
    feet = poly((x - h * .5, foot), (x - h * .15, foot - h * .62), (x + h * .15, foot - h * .62), (x + h * .5, foot)); fan = poly((x - h * .15, foot - h * .6), (x - h * .42, foot - h * .9), (x - h * .16, foot - h * 1.06), (x + h * .1, foot - h * 1.1), (x + h * .44, foot - h * .88), (x + h * .15, foot - h * .6)); m = feet | fan; tops = set()
    for k in range(-2, 3): tops |= stroke([(x + k * h * .09, foot - h * .8), (x + k * h * .22, foot - h * 1.16 + abs(k) * h * .07)])
    l.put(near(m | tops), WHEAT[5]); l.put(tops, WHEAT[1]); l.tone(m, WHEAT, lambda a, b: .7 + (a - x + h * .4) / h * 3.4 + (.7 if b > foot - h * .5 else 0), 1.3, (1.1, 5), int(x)); l.put(box(x - h * .16, foot - h * .64, max(2, h * .34), 1), WHEAT[6], m); l.put(tops & m, WHEAT[1])


def stubble(l, y0, y1, seed=0):
    """What a scythe leaves: short stalks in rows, each with the sun on it and its own small shade."""
    y = y0
    while y < y1:
        d = (y - 118) / 122; step = 2.2 + 4.4 * d; high = 1 + 6 * d; x = rnd(int(y), 1, seed) * 6
        while x < W:
            if rnd(int(x), int(y), seed) > .24 - .1 * d:
                a = (int(x), int(y + rnd(int(x), int(y), 4) * 3 * d)); tip = (a[0] + round((rnd(a[0], a[1], 5) - .5) * 2 * d), int(a[1] - high * (.7 + .5 * rnd(a[0], a[1], 6)))); far = math.hypot((x - SUN[0]) / 330, 0)
                l.put(stroke([(a[0] + 1, a[1]), (a[0] + 2 + 3 * d, a[1] + 1)]), GROUND[min(6, int(3.4 + far * 1.4))])
                l.put(stroke([a, tip]), WHEAT[min(5, int(1.6 + far * 1.7 + rnd(a[0], a[1], 7)))]); l.put({tip}, WHEAT[min(3, int(.3 + far * 1.5))])
            x += step * (.7 + .6 * rnd(int(x), int(y), 2))
        y += 2.4 + 6.5 * d


def field():
    """All that the wheat hides: the sun going down, the hills, the village at home under its smoke, and what Bram cut this morning."""
    l = Layer(W, H); sky = box(0, 0, W, 130); l.tone(sky, SKY, lambda x, y: math.hypot((x - SUN[0]) / 205, (y - SUN[1] - 14) / 92) * 4.1 - .3, 1.0, (58, 3), 3); l.runs(sky, 10)
    for x, y, w, k in ((204, 33, 74, 5), (268, 20, 54, 4), (338, 50, 82, 5), (18, 16, 46, 4), (410, 27, 44, 4), (160, 56, 38, 3)):
        m = oval(x, y, w, k * .5) | oval(x - w * .28, y - k * .4, w * .42, k * .6) | oval(x + w * .36, y + k * .3, w * .4, k * .5); d = abs(x - SUN[0]) / 130; l.put(m, SKY[min(6, int(1.6 + d))]); l.put(shift(m, 0, -1) & m - shift(m, 0, 2), SKY[max(0, min(4, int(d)))]); l.runs(m, 7)
    disc = oval(*SUN, 12, 12); l.put(oval(*SUN, 16, 16), SKY[0]); l.put(disc, 'fffdf2')
    far = rising(94, (10, 46, .6), (4, 17, 2)); l.tone(far, 'd9ae98 c39a98 a98898 92799a'.split(), lambda x, y: .2 + abs(x - SUN[0]) / 120 + (y - 90) / 40, .7, (26, 3), 5); l.put(edge(far, 0, -1), 'f3cfa0')
    mid = rising(103, (7, 38, 3.2), (3, 13, 1)); l.tone(mid, 'c8a77c a88d78 877874 6c6474'.split(), lambda x, y: .2 + abs(x - SUN[0]) / 110 + (y - 98) / 30, .8, (20, 3), 6); l.put(edge(mid, 0, -1), 'efcb8a')
    g = {(x, y) for x in range(W) for y in range(112, H) if y > 118 - 3 * math.sin(x / 60 + .5)}; l.tone(g, GROUND, lambda x, y: .4 + math.hypot((x - SUN[0]) / 260, (y - 122) / 92) * 2.1, 1.1, (30, 3), 7); l.runs(g, 5)
    for x, r, s in ((18, 9, 1), (34, 11, 2), (222, 10, 3), (239, 13, 4), (258, 9, 5), (300, 12, 6), (322, 9, 7), (350, 13, 8), (384, 11, 9), (410, 14, 10)): tree(l, x, 120, r, s)
    spire = poly((166, 84), (170.5, 66), (175, 84)); tower = box(166, 84, 9, 32); l.put(near(tower | spire), LEAF[5]); l.tone(tower, WALLS, lambda a, b: .2 + (a - 166) / 4); l.tone(spire, SLATE, lambda a, b: .2 + (a - 168) / 2.6); l.put(box(169, 92, 3, 4), 'ffe28a'); l.put(box(165, 100, 11, 1), WALLS[3]); l.put({(170, 64), (170, 65), (171, 63)}, SLATE[3])
    for a in ((60, 118, 15, 8, TILES, False, False), (78, 117, 11, 9, SLATE, True, False), (92, 119, 18, 9, TILES, False, True), (112, 117, 12, 11, TILES, True, False), (126, 119, 20, 9, SLATE, False, False), (148, 118, 15, 12, TILES, True, True), (178, 119, 21, 10, TILES, False, False), (202, 118, 13, 9, SLATE, True, False)): house(l, *a)
    for x, r, s in ((72, 5, 21), (108, 6, 22), (144, 5, 23), (200, 6, 24), (52, 6, 25)): tree(l, x, 121, r, s)
    hedge = {(x, y) for x in range(W) for y in range(118, 126) if y > 121 - 1.6 * math.sin(x / 9) - 1.2 * math.sin(x / 3.7)} & g; l.tone(hedge, LEAF, lambda x, y: 1.5 + abs(x - SUN[0]) / 190 + (y - 120) / 3, .8, (5, 2), 9); l.put(edge(hedge, 0, -1), LEAF[0])
    stubble(l, 128, 236, 2)
    for x, y, h in ((48, 136, 9), (96, 138, 10), (150, 137, 10), (208, 139, 10), (272, 138, 10), (338, 139, 10), (28, 150, 14), (120, 152, 15), (230, 153, 15), (330, 152, 15)): stook(l, x, y, h)
    return l


def ear(l, x, y, lean, tone, size=1.0, clear=True):
    """One ear, its head a little bent by what it holds; in front, its grains and its beard in the light."""
    n = 9 * size; tip = (x + lean * n * .8 + 1.4, y - n + abs(lean) * n * .5); mid = (x + lean * n * .3, y - n * .55); m = brush([(x, y), mid, tip], 2.2 * size, 3.4 * size, 1.4); c = lambda k: WHEAT[max(0, min(7, tone + k))]
    for a in (-.8, 0, .7) if clear else (.1,): l.put(stroke([mid, (tip[0] + a * 5 + lean * 4, tip[1] - 4 + abs(a) * 2)]), c(-1))
    l.put(edge(m, 2, 0) & shift(m, 1, 0), c(1)); l.put(m, c(0)); l.put(edge(m, 1, 0) | edge(m, 0, 1), c(2)); l.put(edge(m, -1, 0), c(-1))
    if clear: l.put({q for q in m if (q[1] * 2 + q[0]) % 6 == 0} - edge(m, -1, 0), c(2))


def wheat(l, x0, x1, lean=0.0, seed=0, lit=0.0, tall=TALL, foot=FOOT):
    """What stands, from `x0` to `x1`: five ranks, the far ones in the sun, the near ones with the light coming through them. `lit`, how much
    of the low sun reaches the side that has been opened; `lean`, where the wind or the scythe has it."""
    bend = lambda x, h: x + lean * h * (.35 + .65 * h / tall)
    for rank in range(5):
        ft, top = foot - (4 - rank) * 2.4, tall * (1.0 - rank * .085); x = x0 + rnd(rank, 3, seed) * 3
        body = [(bend(x0 + a * (x1 - x0), 0) + 0, ft) for a in (0, 1)]; m = poly((x0, ft), (bend(x0, top * .5), ft - top * .5), (bend(x0, top * .86), ft - top * .86), (bend(x1, top * .86), ft - top * .86), (bend(x1, top * .5), ft - top * .5), (x1, ft))
        l.tone(m, WHEAT, lambda a, b: 2.4 + rank * .35 + (b - ft + top) / top * 2.6 - max(0, 1 - (a - x0) / 26) * lit, 1.5, (1.6, 17), seed + rank); stalks = []
        while x < x1:
            j = rnd(int(x * 3), rank, seed); h = top * (.93 + .12 * j); tone = min(6, max(0, int(1.5 + rank * .36 + 1.3 * rnd(int(x * 3), rank, seed + 4) - max(0, 1 - (x - x0) / 20) * lit)))
            stalks.append((x, h, tone, (j - .4) * .5 + lean)); x += (3.4, 3.6, 4, 5, 6.4)[rank] * (.75 + .5 * rnd(int(x * 3), rank, seed + 1))
        for x, h, tone, nod in stalks: l.put(stroke([(x, ft), (bend(x, h * .5), ft - h * .5), (bend(x, h), ft - h)]), WHEAT[min(6, tone + 1 + (rank < 3))])
        for x, h, tone, nod in stalks: ear(l, bend(x, h), ft - h + 2, nod, tone, (.8, .9, 1.0, 1.2, 1.42)[rank], rank > 2)
    return l


def laid(l, x, y, seed=0, long_=64):
    """What one swing lays down: ears to the left, over the last one's feet, and its shade on the stubble."""
    l.tint(poly((x - 4, y + 9), (x + long_ - 2, y + 7), (x + long_ + 6, y + 13), (x + 2, y + 15)), '4a2f42', .5); rows = 15
    under_ = poly((x + 8, y - 6), (x + long_ - 2, y - 7), (x + long_, y + 8), (x + 4, y + 10)); l.ink(under_, WHEAT[4], WHEAT[6]); l.tone(under_, WHEAT, lambda a, b: 2.3 + (b - y + 6) / 6, 1.2, (16, 1.3), seed)
    for k in range(rows):
        t = k / (rows - 1); j = rnd(k, 5, seed); ya = y - 9 + t * 18; a = (x + 12 - 8 * t + j * 8, ya + 1 + (j - .5) * 3); b = (x + long_ - 4 + j * 6, y - 6 + t * 13); tone = min(5, int(.7 + t * 3.1 + rnd(k, 6, seed) * 1.1))
        l.put(stroke([a, ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2 - 2.4 + t * 2), b]), WHEAT[tone]); l.put(stroke([(a[0], a[1] + 1), ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2 - 1.4 + t * 2)]), WHEAT[min(6, tone + 2)])
        m = brush([a, (a[0] - 5, a[1] + .4), (a[0] - 10, a[1] + 2 + t)], 2, 3.6, 1.4); l.put(near(m), WHEAT[6]) if k > 2 else None; l.put(m, WHEAT[tone]); l.put(edge(m, 0, -1), WHEAT[max(0, tone - 1)]); l.put(edge(m, 0, 1), WHEAT[min(6, tone + 2)])
        for q in (-2, 1): l.put(stroke([(a[0] - 8, a[1] + 1), (a[0] - 15, a[1] + 2 + q)]), WHEAT[max(0, tone - 1)])


FLAT, REACH = .56, 128


def scythe(l, at, deg):
    """The scythe at one moment of its swing, `deg` from straight ahead (the right is more than 0): it turns about whoever holds it, along the
    ground, seen as we see the ground. `at`, where it bites."""
    a = math.radians(deg); px, py = at[0], at[1] + REACH * FLAT; go = lambda t, n: (px + REACH * math.sin(a) - math.cos(a) * t + math.sin(a) * n, py - (REACH * math.cos(a) + math.sin(a) * t + math.cos(a) * n) * FLAT)
    long_ = 112; wide = lambda s: 15 * (1 - s) ** .55 * (.62 + .38 * min(1, s * 6)); bow = lambda s: 15 * s * (1 - s) * 1.5 - 20 * s * s
    outer = [go(long_ * s, bow(s) + wide(s) / 2) for s in [i / 14 for i in range(15)]]; inner = [go(long_ * s, bow(s) - wide(s) / 2) for s in [i / 14 for i in range(14, -1, -1)]]
    l.tint(shift(poly(*outer, *inner), 3, 5), '3a2338', .5); m = poly(*outer, *inner); l.ink(m, STEEL[2], LINE); mid = [go(long_ * s, bow(s) + wide(s) * .12) for s in [i / 14 for i in range(15)]]
    back = poly(*outer, *reversed(mid)) & m; l.tone(back, STEEL, lambda x, y: 2.6 + (x - px) / 90, .8, (12, 2), 3); l.put(edge(m, 0, 1), 'fff3cf'); l.put(edge(m, 0, -1), STEEL[1]); l.put({q for q in edge(m, 0, 1) if 0 < (q[0] - go(long_ * .42, 0)[0]) < 22}, 'ffffff')
    heel = go(-3, 0); end = (px + 70 + 64 * math.sin(a), 262); bend = ((heel[0] * .55 + end[0] * .45) + 10, heel[1] * .6 + end[1] * .4 - 4)
    pole = brush([heel, bend, end], 5.4, 6, 6.6); ring = brush([go(4, -2), go(-6, 2)], 8, 7); l.ink(pole, OAK[1], LINE); l.tone(pole, OAK, lambda x, y: 1.2 + noise(x / 3, y / 9, 2) * 1.6, .3); l.put(edge(pole, -1, 0) | edge(pole, 0, -1), OAK[0]); l.put(edge(pole, 1, 0), OAK[4]); l.ink(ring, STEEL[3], LINE); l.put(edge(ring, -1, 0), STEEL[1])
    t = lambda k: curve([heel, bend, end], False, 30)[int(k * (len(curve([heel, bend, end], False, 30)) - 1))]
    hx, hy = t(.5); nib = brush([(hx, hy), (hx + 2, hy - 11)], 4.4, 4.4); l.ink(nib, OAK[1], LINE); l.put(edge(nib, -1, 0), OAK[0]); sleeve(l, (hx + 7, hy - 4), (hx + 34, hy + 8), (hx + 62, hy + 30), (hx + 84, hy + 70)); glove(l, hx + 2, hy - 6, 24)


# ---- Bram ------------------------------------------------------------------------

def his_head(s, look):
    """Bram's, as in his portrait (portraits/portraits.py), on whoever's shoulders `s` has drawn."""
    T, J = s.T, S.JET
    s.ear(); s.face(1); s.eyes({'calm': 'tired'}.get(look, look), '4a2f28'); s.nose(.2, .2, 0, 1.2); s.brows(J, w=2.4)
    s.on(J, [(-12.4, 1.6), (-12.6, 8), (-9.4, 16), (-3, 20), (3, 19.6), (6, 15.6), (6.6, 10), (4.6, 10.6), (1, 10.6), (-3, 11.4), (-5.6, 13.4), (-8.4, 10.6), (-10, 5), (-10.8, 1.6)], lit=[[(-10, 11), (-7, 14.4), (-4, 17), (-7, 16.4)]], lines=[(3, 2, (-10, 14), (-4, 18.6), (3, 18)), (0, 1, (-11.4, 5), (-11, 9), (-9.4, 12))], cast=False, ink=s.S[4])
    s.mouth('wry', .55); s.put(S.brush(T([(-4.4, 12.2), (.6, 10.6), (5.4, 11.8)]), 1, 2, 1), J[1], s.f); s.put(S.stroke(T([(-3, 11.4), (.4, 10.4)])), J[0], s.f)
    s.on(J, [(-11.8, 4, 1), (-13.8, 0), (-14.4, -7), (-10.6, -13.4), (-3, -16.4), (4, -14.8), (8.6, -9.6), (8.4, -4, 1), (6.4, -7.4), (1, -8.6), (-5, -8), (-9.4, -5.4), (-10.6, 0, 1)], [[(4, -13), (9, -8), (8, -4), (4, -8)]], [[(-10, -11), (-4, -14.4), (0, -14), (-6, -11.4), (-10.6, -7)]], [(3, 1, (-8, -7), (-4, -9.4), (1, -10)), (3, 1, (-12, -4), (-10.4, -8), (-7, -10.6))])


def bram(look='calm'):
    """From the belt up, both hands over the end of his rake and his chin not far from them: it's the end of the day, and it's going well without him."""
    P.N = S.N = 128; s = S.Sitter('brown', (42, 30), 6, jaw=1.2, chin=.6); C = S.BLUE
    s.cel([(33, 51), (20, 54), (10, 62), (5, 78), (4, 102), (6, 128, 1), (84, 128, 1), (86, 104), (84, 82), (78, 66), (64, 56), (48, 52)], C, [[(60, 54), (76, 62), (86, 82), (88, 130), (70, 130), (64, 88)]], [[(13, 62), (23, 56), (28, 58), (16, 68), (10, 84), (7, 92), (7, 76)]],
          [(2, 3.4, (24, 62), (20, 82), (22, 110)), (3, 1.4, (23, 70), (20, 92), (22, 120)), (2, 2.8, (42, 68), (38, 92), (40, 122)), (0, 2, (33, 62), (30, 84), (31, 114)), (3, 2.4, (62, 66), (62, 90), (66, 118))])
    s.neck(1.4); s.cel([(25, 50, 1), (32, 55), (40, 59, 1), (50, 56), (56, 52, 1), (59, 56), (50, 62.6), (41, 66, 1), (31, 61), (21, 54.6)], C, lines=[(2, 2, (27, 55), (34, 60), (41, 63))])
    s.cel([(6, 112, 1), (85, 112, 1), (85, 119, 1), (6, 119, 1)], S.LEATHER, edge=(1, 1)); s.cel([(38, 110.4, 1), (48, 110.4, 1), (48, 120.6, 1), (38, 120.6, 1)], S.BRASS, edge=(1, 1))
    his_head(s, look)
    # the rake, his two arms over it
    s.cel(S.brush([(72, 64), (70, 96), (69, 130)], 5, 5, 5), S.WOOD, edge=(1, 1))
    s.cel(S.brush([(80, 74), (90, 94), (76, 82)], 17, 15, 12), C, lines=[(2, 2, (84, 82), (88, 92), (84, 94))], edge=(1, 2)); s.hand('fist', 64, 61)
    s.cel(S.brush([(15, 72), (22, 98), (56, 80)], 18, 17, 13), C, lines=[(2, 2, (18, 84), (28, 96), (48, 88)), (3, 1.4, (20, 90), (30, 98), (44, 92))], edge=(1, 2)); s.cel(S.brush([(54, 81), (58, 78), (62, 76)], 9, 9, 8), s.S, edge=(1, 2)); s.hand('fist', 60, 66)
    return s.image()


def evening(im):
    """The low sun on somebody, from behind and the left: a line of it on what looks that way, and a breath of it beside."""
    out = im.copy(); d, e = im.load(), out.load(); solid = lambda x, y: 0 <= x < im.width and 0 <= y < im.height and d[x, y][3]
    for y in range(im.height):
        for x in range(im.width):
            if not solid(x, y) or sum(d[x, y][:3]) < 110: continue
            n = next((k for k in range(1, 6) if not solid(x - k, y - k // 2)), 9); k = (0, .78, .52, .22, .12, .06)[n] if n < 6 else 0; e[x, y] = tuple(round(a * (1 - k) + b * k) for a, b in zip(d[x, y][:3], (255, 226, 150))) + (255,)
    return out


LARK = {'up': """
.a.....a.
.aa...aa.
..abbba..
...bbbc..
....b....""", 'down': """
....b....
..abbbc..
.aabbba..
aa....aa.
a......a."""}


def lark(l, x, y, way): l.stamp(x, y, LARK[way], {'a': 'b98a5c', 'b': '6e4a40', 'c': 'e8c792'})


def mock(out):
    """How it looks at the sixth swing."""
    l = field(); cut = 150
    for k in range(6): laid(l, -14 + k * 30, 194, k)
    wheat(l, cut, W + 10, .0, 5, 1.6); wheat(l, cut - 16, cut + 12, -.62, 8, 1.8, TALL * .94)
    scythe(l, (cut + 4, 184), 4); lark(l, 232, 70, 'up'); lark(l, 262, 52, 'down'); lark(l, 222, 44, 'up'); im = l.image(); b = evening(bram()); im.alpha_composite(b, (318, 112)); im.save(out); return im


if __name__ == '__main__':
    mock(sys.argv[1])
