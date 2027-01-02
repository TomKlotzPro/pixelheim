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

W, H = 427, 240
SUN = (74, 46)
FOOT, TALL = 171, 93                                                       # where the wheat stands, and how high
HAZE = 'fbdca4'                                                            # the evening between here and there
SKY = 'fff9e0 fff0bf fee0a0 f6ca90 e3b08e c79792 a2879d 80789c'.split()
WHEAT = 'fff4c2 fddc88 eeb957 d09342 a66b3c 794a39 50333a 33222f'.split()
GROUND = 'f8d996 e6bb72 cc9a58 a9784a 825843 5e413f 41303a'.split()
LEAF = 'd9cb6c a3a552 73844a 506a47 395046 283943'.split()
WALLS, TILES, SLATE = 'fdebc4 e8c69a b8937f 836a70'.split(), 'f4a060 cf6f44 99493c 66343b'.split(), 'b6b6c2 868aa2 5d6180 42445f'.split()


def rising(y0, *waves, x0=0, x1=W):
    """Ground that rolls: everything under a line of a few waves."""
    return {(x, y) for x in range(x0, x1) for y in range(y0 - 40, 130) if y > y0 - sum(h * math.sin(x / w + o) for h, w, o in waves)}


def far(cols, k): return [mix(c, HAZE, k) for c in cols]


def house(l, x, foot, w, h, roof=TILES, gable=False, smoke=False, k=.3):
    """One of the village's, a mile off: no line round it at that distance, only a wall in the sun, a roof, and a window where somebody is in."""
    wall = box(x, foot - h, w, h); rise = max(4, round(w * .5)); top = foot - h; walls, roof = far(WALLS, k * .6), far(roof, k)
    r = poly((x - 1.5, top), (x + w / 2, top - rise), (x + w + 1.5, top)) if gable else poly((x - 2, top + 1), (x + 2, top - rise), (x + w - 2, top - rise), (x + w + 2, top + 1))
    if smoke:
        l.put(box(x + w - 6, top - rise - 3, 3, 6), walls[2])
        for n in range(9): l.tint(oval(x + w - 4 + n * 1.3 + 2 * math.sin(n / 2), top - rise - 5 - n * 1.2, 1.2 + n * .22, 1.2), 'fff6dc', .5)
    l.tone(wall, walls, lambda a, b: .2 + (a - x) / w * 2.4); l.tone(r, roof, lambda a, b: .2 + (a - x) / w * 2.3 + (b - top + rise) / rise * .5, .7, (4, 1), x); l.put(edge(r, -1, 0) | edge(r, 0, -1) & {q for q in r if q[0] < x + w * .5}, roof[0]); l.put({(a, top) for a in range(x, x + w)} & wall, walls[3])
    for a in range(x + 3, x + w - 3, 5): l.put(box(a, foot - h + 2, 2, 2 if h < 9 else 3), 'fff6c0' if rnd(a, x, 3) > .4 else far(SLATE, k)[3])


def castle(l, x, foot, k=.24):
    """Theirs, on its rise over the roofs: the last of the wheat hides it, and then it stands there in the sun."""
    stone, slate = far('fff2d2 efd3ab c69c8c 94768a'.split(), k * .5), far(SLATE, k)
    def tower(a, w, h, cone): t = box(a, foot - h, w, h); l.tone(t, stone, lambda p, q: .1 + (p - a) / w * 2.7); [l.put(box(a + n, foot - h - 2, 2, 2), stone[0 if n < w / 2 else 2]) for n in range(-1, w + 1, 3)]; c = poly((a - 1.5, foot - h - 2), (a + w / 2, foot - h - 2 - cone), (a + w + 1.5, foot - h - 2)); l.tone(c, slate, lambda p, q: .1 + (p - a) / w * 2.4); l.put(edge(c, -1, 0), slate[0]); l.put(box(a + w // 2 - 1, foot - h + 4, 2, 3), 'fff6c0')
    l.tone({(p, q) for p in range(x - 26, x + 32) for q in range(foot - 5, foot + 4) if q > foot - 4 * math.cos((p - x - 3) / 20)}, far(LEAF[:4], k + .12), lambda p, q: .6 + (p - x + 26) / 26, .8, (5, 2), 3)
    wall = box(x - 15, foot - 9, 36, 9); l.tone(wall, stone, lambda p, q: .6 + (p - x + 15) / 17, .5, (5, 2), 4); [l.put(box(p, foot - 11, 2, 2), stone[0 if p < x else 1]) for p in range(x - 15, x + 21, 4)]; l.put(box(x + 1, foot - 6, 4, 6), stone[3])
    tower(x - 18, 7, 13, 6); tower(x + 16, 8, 14, 6); tower(x - 3, 9, 18, 8); flag = x + 1; l.put(box(flag, foot - 31, 1, 4), slate[3]); l.put(box(flag + 1, foot - 31, 5, 2) | {(flag + 1, foot - 29), (flag + 2, foot - 29)}, far(['d2483c'], k)[0])


def tree(l, x, foot, r, seed, k=.3):
    m = set(); cols = far(LEAF, k)
    for n in range(7): m |= oval(x + (rnd(n, seed) - .5) * r * 1.5, foot - r * (.5 + rnd(n, seed, 2) * .9), r * .62, r * .55)
    l.tone(m, cols, lambda a, b: 1.1 + (a - x) / r * 1.4 + (b - foot + r) / r * 1.2, 1.0, (4, 2), seed); l.runs(m, 2); l.put((edge(m, -1, 0) | edge(m, 0, -1)) & {q for q in m if q[0] < x + r * .3}, cols[0])


def stook(l, x, foot, h):
    """Sheaves leaning on each other, and the shade they throw away from the sun."""
    l.tint(poly((x, foot), (x + h * .5, foot - 1), (x + h * 2.1, foot + h * .3), (x + h * .9, foot + h * .34)), '7a4c48', .4)
    feet = poly((x - h * .5, foot), (x - h * .15, foot - h * .62), (x + h * .15, foot - h * .62), (x + h * .5, foot)); fan = poly((x - h * .15, foot - h * .6), (x - h * .42, foot - h * .9), (x - h * .16, foot - h * 1.06), (x + h * .1, foot - h * 1.1), (x + h * .44, foot - h * .88), (x + h * .15, foot - h * .6)); m = feet | fan; tops = set()
    for k in range(-2, 3): tops |= stroke([(x + k * h * .09, foot - h * .8), (x + k * h * .22, foot - h * 1.16 + abs(k) * h * .07)])
    l.put(near(m | tops), WHEAT[4 if h > 12 else 3]); l.put(tops, WHEAT[1]); l.tone(m, WHEAT, lambda a, b: .7 + (a - x + h * .4) / h * 3.4 + (.7 if b > foot - h * .5 else 0), 1.3, (1.1, 5), int(x)); l.put(box(x - h * .16, foot - h * .64, max(2, h * .34), 1), WHEAT[6], m); l.put(tops & m, WHEAT[1])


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
    for y0, waves, cols in ((96, ((9, 46, .6), (4, 17, 2)), 'eebf98 dfb09a cba0a0'), (102, ((8, 39, 3.2), (3, 13, 1)), 'e9bd88 d3a688 b8939a'), (109, ((5, 31, 5.2), (2, 11, 2)), 'd9bb7c c0a477 9f8d7c')):
        m = rising(y0, *waves); l.tone(m, cols.split(), lambda x, y: .1 + abs(x - SUN[0]) / 170 - (y - y0) / 30, .8, (26, 3), y0); l.runs(m, 5); l.put(edge(m, 0, -1), 'ffe2ac')
    g = {(x, y) for x in range(W) for y in range(108, H) if y > 117 - 3 * math.sin(x / 60 + .5)}; l.tone(g, GROUND, lambda x, y: .3 + math.hypot((x - SUN[0]) / 260, (y - 122) / 92) * 2.1, 1.1, (30, 3), 7); l.runs(g, 5)
    water = {(x, y) for x in range(-4, 206) for y in range(112, 130) if abs(y - 120.5 - 2.2 * math.sin(x / 27 + 1)) < 1.5 + abs(x - 90) / 170}; l.put(near(water) & shift(water, 0, 1), 'c9a070'); l.tone(water, 'fffbe2 ffeeb4 f6cf92 dcb294'.split(), lambda x, y: abs(x - SUN[0]) / 52, .9, (9, 1), 12)
    for x, r, s in ((10, 8, 1), (24, 10, 2), (39, 7, 3), (104, 6, 4), (116, 8, 5), (131, 7, 6), (168, 9, 7), (182, 7, 8), (336, 11, 9), (354, 13, 10), (382, 11, 11), (408, 14, 12)): tree(l, x, 117, r, s, .42)
    castle(l, 268, 108)
    for a in ((214, 119, 16, 8, TILES, False, False), (236, 118, 11, 9, SLATE, True, False), (250, 120, 18, 8, TILES, False, True), (272, 119, 12, 10, TILES, True, False), (287, 121, 20, 8, SLATE, False, False), (310, 120, 14, 10, TILES, True, True), (200, 121, 11, 8, TILES, True, False)): house(l, *a)
    for x, r, s in ((230, 5, 21), (246, 5, 22), (284, 5, 23), (307, 6, 24), (194, 6, 25), (326, 6, 26)): tree(l, x, 122, r, s, .3)
    hedge = {(x, y) for x in range(W) for y in range(118, 128) if y > 123 - 1.6 * math.sin(x / 9) - 1.2 * math.sin(x / 3.7)} & g - water; l.tone(hedge, far(LEAF, .26), lambda x, y: .9 + abs(x - SUN[0]) / 200 + (y - 122) / 3, .8, (5, 2), 9); l.put(edge(hedge, 0, -1), far(LEAF, .2)[0])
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
    for x in range(int(x0), int(x1) + 6):                                  # the crowd of it, which hides what is beyond
        h = tall * (.9 + .07 * noise(x / 2.2, 1, seed)); l.tone({(int(bend(x, v)), int(foot - 9 - v)) for v in range(int(tall * .55), int(h))}, WHEAT, lambda a, b: 1.3 + (1 if rnd(x, 0, 3) > .5 else 0) + (foot - 9 - b < tall * .7) * .7 - max(0, 1 - (x - x0) / 22) * lit * .6, .9, (1, 7), seed)
    for rank in range(5):
        ft, top = foot - (4 - rank) * 2.4, tall * (1.0 - rank * .085); x = x0 + rnd(rank, 3, seed) * 3
        r = x1 + (5 if rank < 2 else 0); m = poly((x0, ft), (bend(x0, top * .5), ft - top * .5), (bend(x0, top * .86), ft - top * .86), (bend(r, top * .86), ft - top * .86), (bend(r, top * .5), ft - top * .5), (r, ft))
        l.tone(m, WHEAT, lambda a, b: 2.4 + rank * .35 + (b - ft + top) / top * 2.6 - max(0, 1 - (a - x0) / 26) * lit, 1.5, (1.6, 17), seed + rank); stalks = []
        while x < x1:
            j = rnd(int(x * 3), rank, seed); h = top * (.93 + .12 * j); tone = min(6, max(0, int(1.5 + rank * .36 + 1.3 * rnd(int(x * 3), rank, seed + 4) - max(0, 1 - (x - x0) / 20) * lit)))
            stalks.append((x, h, tone, (j - .4) * .5 + lean)); x += (3.4, 3.6, 4, 5, 6.4)[rank] * (.75 + .5 * rnd(int(x * 3), rank, seed + 1))
        for x, h, tone, nod in stalks: l.put(stroke([(x, ft), (bend(x, h * .5), ft - h * .5), (bend(x, h), ft - h)]), WHEAT[min(6, tone + 1 + (rank < 3))])
        for x, h, tone, nod in stalks: ear(l, bend(x, h), ft - h + 2, nod, tone, (.8, .9, 1.0, 1.2, 1.42)[rank], rank > 2)
    return l


def tuft(l, x, lean=0.0):
    """The one left standing: tied by nothing, it opens as it goes up."""
    high = TALL * .9; spread = lambda u, v: x + u * (6 + 9 * v) + lean * v * high * v; m = poly(*[(spread(-1, v / 6), FOOT - v / 6 * high * .8) for v in range(7)], *[(spread(1, v / 6), FOOT - v / 6 * high * .8) for v in range(6, -1, -1)]); l.tone(m, WHEAT, lambda a, b: 2.2 + (b - FOOT + high) / high * 2.6 + (a - x) / 16, 1.4, (1.5, 15), 5); stalks = []
    for k in range(26): u = rnd(k, 2, 31) * 2 - 1; stalks.append((u, high * (.7 + .3 * rnd(k, 3, 31)), min(5, max(0, int(1.4 + u * 1.3 + rnd(k, 4, 31) * 1.6)))))
    for u, h, t in stalks: l.put(stroke([(spread(u * .8, 0), FOOT - rnd(int(u * 90), 1) * 2), (spread(u, .5), FOOT - h * .5), (spread(u, h / high), FOOT - h)]), WHEAT[min(6, t + 1)])
    for u, h, t in sorted(stalks, key=lambda q: -q[1]): ear(l, spread(u, h / high), FOOT - h + 2, u * .5 + lean, t, 1.15, True)


def laid(l, x, y, seed=0, long_=64):
    """What one swing lays down: ears to the left, over the last one's feet, and its shade on the stubble."""
    l.tint(poly((x - 4, y + 9), (x + long_ - 2, y + 7), (x + long_ + 6, y + 13), (x + 2, y + 15)), '4a2f42', .5); rows = 15
    under_ = poly((x + 8, y - 6), (x + long_ - 2, y - 7), (x + long_, y + 8), (x + 4, y + 10)); l.ink(under_, WHEAT[4], WHEAT[6]); l.tone(under_, WHEAT, lambda a, b: 2.3 + (b - y + 6) / 6, 1.2, (16, 1.3), seed)
    for k in range(rows):
        t = k / (rows - 1); j = rnd(k, 5, seed); ya = y - 9 + t * 18; a = (x + 12 - 8 * t + j * 8, ya + 1 + (j - .5) * 3); b = (x + long_ - 4 + j * 6, y - 6 + t * 13); tone = min(5, int(.7 + t * 3.1 + rnd(k, 6, seed) * 1.1))
        l.put(stroke([a, ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2 - 2.4 + t * 2), b]), WHEAT[tone]); l.put(stroke([(a[0], a[1] + 1), ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2 - 1.4 + t * 2)]), WHEAT[min(6, tone + 2)])
        m = brush([a, (a[0] - 5, a[1] + .4), (a[0] - 10, a[1] + 2 + t)], 2, 3.6, 1.4); l.put(shift(m, 0, 1) | shift(m, -1, 1), WHEAT[5 if k > 5 else 4]); l.put(m, WHEAT[tone]); l.put(edge(m, 0, -1), WHEAT[max(0, tone - 1)]); l.put(edge(m, 0, 1), WHEAT[min(6, tone + 2)])
        for q in (-2, 1): l.put(stroke([(a[0] - 8, a[1] + 1), (a[0] - 15, a[1] + 2 + q)]), WHEAT[max(0, tone - 1)])


FLAT, REACH = .56, 128
# An arm of theirs is drawn in these, that nothing else is ever painted in, and worn in its own (worn.gdshader, GestureScreen.ARM_TONES).
CLOTH, SKIN = 'f8ac8d e1796a c35056 8b354d 571b3f'.split(), 'ffe3c2 f6c495 dc9566 b0624c 7a3845'.split()
SUNWARD = (-.56, -.62, .55)


def arm(l, *pts, wide=(15, 22, 31, 40)):
    """A sleeve of theirs, from the wrist to us: round, the evening along the top of it, and folded where the elbow pulls."""
    t = tube(pts, *wide); m = set(t); l.ink(m, CLOTH[2], LINE); f = lambda x, y: .8 + (1 - lit(t[x, y], SUNWARD)) * 2.15; l.tone(m, CLOTH, f, .5, (8, 3), int(pts[0][0])); l.runs(m, 3)
    for at_, way in ((.15, 1), (.33, -1), (.53, 1)):                       # creases, from under the arm and dying out on top of it
        d = lambda a, s_: a - at_ - way * .07 * (s_ - .2); deep = {q for q, (a, s_, _) in t.items() if -.3 < s_ < .97 and abs(d(a, s_)) < .004 + .016 * (s_ + .3)}; l.tone(deep, CLOTH, lambda x, y: f(x, y) + 1.2); l.tone({q for q, (a, s_, _) in t.items() if -.3 < s_ < .8 and q not in deep and 0 < -d(a, s_) - .004 - .016 * (s_ + .3) < .022}, CLOTH, lambda x, y: f(x, y) - .8)
    cuff = {q for q, (a, s, _) in t.items() if a < .075}; l.tone(cuff, CLOTH, lambda x, y: f(x, y) - .5); l.put({q for q, (a, s, _) in t.items() if .075 <= a < .1}, CLOTH[3]); l.put((edge(m, 0, -1) | edge(m, -1, -1)) - cuff, CLOTH[0]); return m


def hand(l, x, y, deg, flip=1, z=1):
    """Closed on the wood: the back of it to the sky, four fingers over and the thumb along. `flip` -1, the left one; `z` times as near."""
    T = lambda *q: turn([(a * flip * z, b * z) for a, b in q], deg, (x, y)); back_ = fill(T((-2, -9), (6, -10.4), (13, -7), (15, 0), (11, 7.4), (3, 9), (-3, 7))); l.ink(back_, SKIN[2], LINE); l.tone(back_, SKIN, lambda a, b: 1.1 + (b - y + 8 * z) / 8 / z + (a - x) * .03 / z, .5, (5, 2), 2); l.put(edge(back_, 0, -1), SKIN[0])
    for i in range(4):
        v = -6.6 + i * 4.3; r = brush(T((2.4, v), (-4.4, v - .5), (-7.6, v + 1.8)), 5 * z, 5 * z, 4 * z); l.ink(r, SKIN[1 if i < 2 else 2], SKIN[4]); l.put(edge(r, 0, 1), SKIN[3]); l.put(edge(r, 0, -1) - edge(r, 0, 1), SKIN[0 if i < 2 else 1]); l.put({(round(a), round(b)) for a, b in T((1, v - .4))}, SKIN[3])
    th = brush(T((7, -8), (0, -11.4), (-6.6, -10.6)), 5.6 * z, 5 * z, 3.6 * z); l.ink(th, SKIN[1], SKIN[4]); l.put(edge(th, 0, -1), SKIN[0]); l.put(edge(th, 0, 1), SKIN[3])


def scythe(l, at, deg):
    """The scythe at one moment of its swing, `deg` from straight ahead (the right is more than 0): it turns about whoever holds it, along the
    ground, seen as we see the ground, and their two hands on it. `at`, where it bites."""
    a = math.radians(deg); px, py = at[0], at[1] + REACH * FLAT; go = lambda t, n: (px + REACH * math.sin(a) - math.cos(a) * t + math.sin(a) * n, py - (REACH * math.cos(a) + math.sin(a) * t + math.cos(a) * n) * FLAT)
    long_ = 112; wide = lambda s: 15 * (1 - s) ** .55 * (.62 + .38 * min(1, s * 6)); bow = lambda s: 15 * s * (1 - s) * 1.5 - 20 * s * s
    outer = [go(long_ * s, bow(s) + wide(s) / 2) for s in [i / 14 for i in range(15)]]; inner = [go(long_ * s, bow(s) - wide(s) / 2) for s in [i / 14 for i in range(14, -1, -1)]]
    m = poly(*outer, *inner); l.ink(m, STEEL[2], LINE); mid = [go(long_ * s, bow(s) + wide(s) * .12) for s in [i / 14 for i in range(15)]]
    back_ = poly(*outer, *reversed(mid)) & m; l.tone(back_, STEEL, lambda x, y: 2.6 + (x - px) / 90, .8, (12, 2), 3); l.put(edge(m, 0, 1), 'fff3cf'); l.put(edge(m, 0, -1), STEEL[1]); l.put({q for q in edge(m, 0, 1) if 0 < (q[0] - go(long_ * .42, 0)[0]) < 22}, 'ffffff')
    heel = go(-3, 0); end = (px + 36 + 34 * math.sin(a), 239); bend = ((heel[0] + end[0]) / 2 + 9, (heel[1] + end[1]) / 2 - 7); line = curve([heel, bend, end], False, 40); t = lambda k: line[int(k * (len(line) - 1))]; way = math.degrees(math.atan2(end[1] - heel[1], end[0] - heel[0]))
    (lx, ly), (rx, ry) = t(.86), t(.46); arm(l, (lx - 12, ly + 6), (lx - 34, ly + 14), (lx - 66, ly + 30), (lx - 104, ly + 54))
    pole = brush([heel, bend, end], 5.4, 6, 6.6); ring = brush([go(4, -2), go(-1, 0), go(-6, 2)], 8, 8, 7); l.ink(pole, OAK[1], LINE); l.tone(pole, OAK, lambda x, y: 1.2 + noise(x / 3, y / 9, 2) * 1.6, .3); l.put(edge(pole, 0, -1), OAK[0]); l.put(edge(pole, 0, 1), OAK[4]); l.ink(ring, STEEL[3], LINE); l.put(edge(ring, -1, 0), STEEL[1])
    arm(l, (rx + 15, ry - 4), (rx + 42, ry + 3), (rx + 80, ry + 24), (rx + 118, ry + 58)); hand(l, rx + 1, ry - 2, way * .25 - 8); hand(l, lx - 1, ly, way * .25 + 6, -1)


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
    s.cel(S.brush([(77, 90), (70, 84), (64, 80)], 9, 9, 8), s.S, edge=(1, 2)); s.cel(S.brush([(80, 70), (93, 90), (76, 92)], 17, 15, 12), C, lines=[(2, 2, (86, 78), (91, 88), (84, 95)), (3, 1.4, (88, 84), (88, 93), (80, 95))], edge=(1, 2)); s.hand('fist', 64, 75)
    s.cel(S.brush([(15, 72), (22, 98), (52, 80)], 18, 17, 12), C, lines=[(2, 2, (18, 84), (28, 96), (46, 88)), (3, 1.4, (20, 90), (30, 98), (42, 91))], edge=(1, 2)); s.cel(S.brush([(51, 80), (58, 75), (64, 71)], 9, 9, 8), s.S, edge=(1, 2)); s.hand('fist', 62, 62)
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


STEP = 30                                                                  # how much of the row one swing takes
ANGLES = range(45, -46, -9)


def part(draw, x0, x1, y0, y1):
    """A piece of the picture, drawn where it will lie, and its foot there."""
    l = Layer(x1 - x0, y1 - y0, (x0, y0)); draw(l); return l.image()


def pieces():
    high = FOOT - TALL - 16; foot = (14, FOOT - high)
    stand = [part(lambda l: wheat(l, k * STEP, (k + 1) * STEP, lean, 5), k * STEP - 14, (k + 1) * STEP + 22, high, FOOT + 3) for k in range(4) for lean in (-.035, 0, .035)]
    side = [part(lambda l: wheat(l, 0, 13, lean, 9, 2.1, TALL * .97), -14, 40, high, FOOT + 3) for lean in (-.035, 0, .035)]
    falls = [part(lambda l: wheat(l, 0, 28, lean, 8, 1.8, TALL * tall), -96, 40, high, FOOT + 3) for lean, tall in ((-.24, .98), (-.58, .88), (-1.02, .66))]
    one = [part(lambda l: tuft(l, 14, lean), -14, 52, high, FOOT + 3) for lean in (-.05, 0, .05)]
    down = [part(lambda l: laid(l, 0, 194, k), -18, 76, 178, 212) for k in range(3)]; birds = []
    for way in LARK: l = Layer(11, 7); lark(l, 1, 1, way); birds.append(l.image())
    swing = {'scythe_%d' % k: ([part(lambda l: scythe(l, (0, 177), deg), -210, 250, 130, 240)], (210, 47)) for k, deg in enumerate(ANGLES)}
    return {**swing, 'wheat': (stand, foot), 'side': (side, foot), 'falls': (falls, (96, foot[1])), 'tuft': (one, foot), 'laid': (down, (18, 16)), 'lark': (birds, (5, 3)), 'bram': ([evening(bram(k)) for k in ('calm', 'glad', 'side')], (0, 0))}


def mock(out):
    """How it looks after so many swings, without the game."""
    shots = []
    for n in (0, 5, 9, 11):
        l = field(); cut = n * STEP; [laid(l, -14 + k * 30, 190, k) for k in range(n)]
        if n < 11: wheat(l, cut, W + 10, .0, 5, 1.6)
        if 0 < n < 11: wheat(l, cut - 16, cut + 12, -.62, 8, 1.8, TALL * .94)
        im = l.image(); b = evening(bram('glad' if n == 11 else 'calm')); im.alpha_composite(b, (318, 112))
        if n < 11: s = Layer(W, H); scythe(s, (cut + 4, 177), (0, 4, -30, 0)[len(shots)]); im.alpha_composite(s.image())
        shots.append(im)
    sheet_ = Image.new('RGBA', (W * 2, H * 2)); [sheet_.paste(im, (k % 2 * W, k // 2 * H)) for k, im in enumerate(shots)]; sheet_.save(out)


def main(folder=WORLD):
    field().image().convert('RGB').save(os.path.join(folder, 'reaping_field.png'), optimize=True); pack('reaping', pieces(), folder, 2000)


if __name__ == '__main__':
    mock(sys.argv[2]) if '--mock' in sys.argv else main(*sys.argv[1:2])
