"""The eight waters the great fish are met in, seen from where one holds the rod (features/trade_fishing/line_screen.gd): the river under
Pixelheim's bridge, the Deepwood's lake, the fen from Pike's ferry, the hole in Frostgate's ice, the jetty by night, the lagoon, and the
open sea from one's own boat, twice.

python -B great_waters.py [folder]: draws great_water_<id>.png again from nothing, in assets/world/.
python -B great_waters.py look OUT.png lays them together."""
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[0:0] = [HERE + '/../portraits', HERE + '/../opening']  # before this folder: its kit.py is another
from brushes import *
from PIL import Image
from hands_forge import WORLD

W, H = 427, 240
FAR = 88                                                                  # where the water begins, for most
LINE = '1c1630'
STONE = 'f0e2c8 cfc4bc a69fa8 7f7c92 5c5a78 423f60 2c2a48'.split()
FIR = '8fae5c 5d8a54 3b6a52 28504c 1c3a44 14283a'.split()
GRASS = 'e6dc7c b4c25c 7fa552 55834c 38624a 264848'.split()
OAK = 'd8b080 a98058 7c5c4a 58423f 3e2f3c 2a2034'.split()
ROOF = 'e8a070 c46f50 964a48 6c3446 482a42'.split()
REED = 'e0d284 b4a860 828450 5a6648 3c4c46 28343e'.split()
SNOW = 'fffdf4 eaf0f2 c6d6e8 9db4d6 7690c0 5670a4'.split()


def sky(l, cols, y1, seed=2, j=1.0):
    m = box(0, 0, W, y1); l.tone(m, cols, lambda x, y: y / y1 * (len(cols) - .01) + (x - 200) / 420, j, (38, 3), seed); l.runs(m, 12)


def cloud(l, cx, cy, r, cols, seed):
    m = {q for q in oval(cx, cy, r * 2.2, r * .62) | oval(cx - r * .6, cy - r * .32, r * .9, r * .62) | oval(cx + r * .8, cy - r * .12, r * .8, r * .5) if q[1] < cy + r * .36}
    l.tone(m, cols, lambda x, y: .2 + (y - cy + r * .8) / (r * .52), .5, (10, 2), seed); l.runs(m, 4)


def water(l, cols, top, seed, light=214, calm=1.0, mirror=46, dull=.34, m=None):
    """From `top` down: what stands over it upside down and torn, then the light on its back, then the depth."""
    m = m or box(0, top, W, H - top); last = len(cols) - 1
    l.tone(m, cols, lambda x, y: .5 + ((y - top) / (H - top)) ** .72 * (last - .9) + abs(x - light) / 330, 1.5 * calm, (30, 1.8), seed); l.runs(m, 8)
    over = {}
    for y in range(top, min(H, top + mirror)):
        k = y - top; slip = int((noise(y * .9, 3, seed) - .5) * (2 + k * .34)); thin = k / mirror
        for x in range(W):
            q = (x + slip + int((noise(x / 13, y * 1.1, seed + 1) - .5) * (1 + k * .2)), top - 1 - int(k * 1.25))
            if (x, y) in m and q in l.px and noise(x / 17, y * .8, seed + 2) > thin * .9: over[x, y] = mix(l.px[q], cols[min(last, 2 + int(thin * 2))], dull + thin * .4)
    l.px.update(over); l.runs(m, 4)
    for i in range(int(70 * calm)):                                          # the backs of small waves, broader as they come
        x, y = int(rnd(i, 1, seed) * (W + 30)) - 15, top + 3 + int(rnd(i, 2, seed) ** 1.25 * (H - top - 8)); k = 4 + int((y - top) / 9 * (.6 + rnd(i, 3, seed))); d = min(last, int((y - top) / (H - top) * (last - 1) + abs(x - light) / 300))
        l.put(box(x, y, k, 1), cols[max(0, d - 1)], m); l.put(box(x + k // 3, y + 1, k, 1), cols[min(last, d + 2)], m)
    return m


def reeds(l, x, foot, n, high, cols=REED, seed=1, lean=.1):
    for i in range(n):
        a = x + (rnd(i, 1, seed) - .5) * n * 2.3; h = high * (.55 + rnd(i, 2, seed) * .55); d = (rnd(i, 3, seed) - .5 + lean) * h * .42; c = cols[1 + int(rnd(i, 4, seed) * 3.4)]
        m = brush([(a, foot + rnd(i, 5, seed) * 3), (a + d * .25, foot - h * .55), (a + d, foot - h)], 2.2, 1.6, .9); l.put(shift(m, 1, 0), cols[4]); l.put(m, c)
        if i % 5 == 2: l.ink(brush([(a + d * .6, foot - h * .8), (a + d * .75, foot - h * .95)], 3, 3.4, 3), OAK[2], LINE)


def fir(l, x, foot, h, cols=FIR, k=1.0, seed=0):
    """One of a row: its boughs hang, each row over the next."""
    l.put(box(x - 1, foot - h * .12, 3, h * .12), OAK[4]); n = max(4, int(h / 9))
    for i in range(n):
        u = i / n; y = foot - h * .08 - u * h * .86; w = h * .27 * (1 - u) ** .85 + 2; d = h / n * 1.5; m = poly((x - w, y + (rnd(i, 1, seed) - .3) * 3), (x - w * .45, y - 1), (x, y + 1.5), (x + w * .5, y - 1), (x + w, y + (rnd(i, 2, seed) - .3) * 3), (x + 1.4, y - d), (x - 1.4, y - d))
        l.put(near(m), cols[-1]); l.tone(m, cols, lambda p, q: k + (p - x + w) / (2 * w) * 1.9 + (q - y + d) / d * .9, .5, (3, 2), seed + i)


def gunwale(l, seed=3):
    """The near edge of one's own boat, across the foot of the picture."""
    top = [(0, 219), (110, 226), (230, 227), (340, 222), (427, 212)]; m = under(top, 0, W, H); hs = heights(top); l.put({(x, round(hs.get(x, 226)) - 1) for x in range(W)}, LINE)
    l.tone(m, 'e0a079 bf7a58 995845 73403f 532d3c 3a2036'.split(), lambda x, y: .6 + (y - hs.get(x, 226)) / 4.2 + (x - 100) / 520, .8, (26, 1.6), seed); l.runs(m, 7)
    l.put({(x, round(hs.get(x, 226)) + 5) for x in range(W)}, '3a2036'); l.put({(x, round(hs.get(x, 226)) + 6) for x in range(W)}, 'bf7a58')
    for x in (60, 360): y = hs[x]; p = box(x - 4, round(y) - 7, 3, 9) | box(x + 4, round(y) - 8, 3, 10); l.ink(p, 'cf963c', LINE); l.put(edge(p, -1, 0), 'fff0a6')


def wagon(l, x, foot):
    """Gunnar's, where the ice let it go: its round top under snow, the stove lit in it, and its wheels in to the hubs."""
    CANVAS, WINE = 'fbe9c8 e6cda4 c8a284 977878 66526c'.split(), 'c0604c 94404a 662e44 42243a'.split()
    for i in range(26): l.tint(oval(x + 14 + i * 1.3 + 2.2 * math.sin(i * .42), foot - 47 - i * 1.1, 2.2 + i * .2, 1.7 + i * .1), 'f4f0f0', .2 - i * .006)   # what the stove says
    p = box(x + 12, foot - 44, 3, 12); l.ink(p, '5c5a78', LINE); l.ink(box(x + 11, foot - 45, 5, 2), '3a3858', LINE)
    for k in (-1, 1): l.ink(brush([(x - 20, foot - 9 + k), (x - 32, foot - 5 + k), (x - 43, foot + k)], 1.8, 1.8, 1.8), OAK[2], LINE)                    # the shafts, let down
    top = poly((x - 21, foot - 12), (x - 25, foot - 22), (x - 23, foot - 30), (x - 14, foot - 35), (x, foot - 36.5), (x + 14, foot - 35), (x + 23, foot - 30), (x + 25, foot - 22), (x + 21, foot - 12))
    l.ink(top, CANVAS[1], LINE); l.tone(top, CANVAS, lambda a, b: .5 + (b - foot + 36) / 9 + (a - x) / 36, .6, (4, 3), 3); l.runs(top, 3)
    for h in (-15, -5, 5, 15): l.put(stroke([(x + h * 1.02, foot - 13), (x + h * 1.16, foot - 24), (x + h * .9, foot - 36)]), CANVAS[3], top)
    flap = oval(x - 9, foot - 20, 4.6, 5.4) & top; l.put(flap | near(flap), CANVAS[4]); l.put(flap, 'ffcf6a'); l.put(oval(x - 9, foot - 18.6, 2.8, 3.2) & top, 'fff2b8')
    lie = {q for q in top if q[1] < foot - 30 + 3.4 * math.sin(q[0] / 4.3) * (.4 + rnd(q[0] // 7, 1, 4)) + abs(q[0] - x) * .12}; l.put(lie, SNOW[1]); l.put(edge(lie, 0, -1) | edge(lie, -1, 0), SNOW[0]); l.put(edge(lie, 0, 1), SNOW[2])
    bed = poly((x - 23, foot - 14), (x + 23, foot - 14), (x + 21, foot - 6), (x - 21, foot - 6)); l.ink(bed, WINE[1], LINE); l.put({q for q in bed if q[1] == foot - 14}, WINE[0]); l.put({q for q in bed if q[1] == foot - 10}, WINE[2]); l.put({q for q in bed if q[1] == foot - 14 and (q[0] - x) % 9 < 5}, SNOW[1])
    for cx in (x - 13, x + 13):
        cy = foot - 4; rim = oval(cx, cy, 7.4, 7.4) - oval(cx, cy, 5.4, 5.4); l.put(near(oval(cx, cy, 7.4, 7.4)), LINE); l.put(oval(cx, cy, 5.4, 5.4), WINE[3]); l.put(rim, OAK[1]); l.put(rim & edge(oval(cx, cy, 7.4, 7.4), 1, 1), OAK[3])
        for a in range(4): l.put(stroke([(cx - 5 * math.cos(a * .785), cy - 5 * math.sin(a * .785)), (cx + 5 * math.cos(a * .785), cy + 5 * math.sin(a * .785))]), OAK[1])
        l.put(oval(cx, cy, 1.6, 1.6), OAK[0])
    drift = poly((x - 50, foot + 5), (x - 36, foot + 1), (x - 24, foot), (x - 13, foot - 3), (x - 4, foot - 1), (x + 8, foot - 2), (x + 15, foot - 4), (x + 27, foot), (x + 40, foot + 5)); l.tone(drift, SNOW, lambda a, b: .3 + (b - foot + 3) / 6, .6, (9, 2), 5); l.put(edge(drift, 0, -1), SNOW[0])
    l.ink(box(x - 25, foot - 15, 3, 4), 'ffe28c', LINE); [l.tint(oval(x - 24, foot - 13, r, r), 'ffcf7a', k) for r, k in ((9, .12), (5, .2))]                 # and the lantern, in front


# ---- the eight -------------------------------------------------------------------

def river():
    """Early. The bridge on the left, its pile in the water: he goes for it every time."""
    l = Layer(W, H); sky(l, 'bcd6d8 d6e2d4 efe8cc fbe6b8 fdd9a0'.split(), FAR + 4); [cloud(l, *c, 'fffdf0 fbeacc f0cfae e0b8a4'.split(), i) for i, c in enumerate(((300, 26, 13), (338, 21, 9), (196, 40, 8)))]
    hill = under([(70, 74), (150, 62), (240, 70), (330, 58), (427, 64)], 60, W, FAR); l.tone(hill, 'c8d4a8 a8bf98 8aa78e 738f88'.split(), lambda x, y: .3 + (y - 58) / 10, .9, (15, 2), 5); l.runs(hill, 4)
    for x, y, w, h, c in ((176, 62, 18, 18, 1), (200, 58, 15, 22, 2), (222, 64, 22, 16, 1), (252, 56, 16, 24, 3), (274, 62, 26, 18, 1), (308, 55, 18, 25, 2), (334, 60, 24, 20, 1), (366, 54, 17, 26, 3), (390, 60, 30, 20, 1)):
        l.put(box(x, y, w, h), 'efdcc0'); l.put(box(x + w - 5, y, 5, h), 'd0b8ac'); l.put(box(x, y + 6, w, 1) if c == 2 else box(x + w // 2, y, 1, h), 'b08a78'); r = poly((x - 3, y + 1), (x + 3, y - 8), (x + w - 3, y - 8), (x + w + 3, y + 1)); l.put(r, ROOF[c]); l.put(edge(r, 0, -1), ROOF[c - 1]); l.put({q for q in r if q[0] > x + w - 4}, ROOF[c + 1])
        l.put(box(x + 4, y + 7, 3, 4) | box(x + w - 10, y + 7, 3, 4), 'f8d88a' if x % 3 else '6a6a84'); l.put(box(x + 5, y - 12, 3, 5), 'a08088')
    bank = under([(86, 80), (170, 77), (260, 80), (350, 76), (427, 78)], 80, W, FAR + 1); l.tone(bank, GRASS, lambda x, y: .8 + (y - 76) / 4, 1.2, (6, 2), 8); l.runs(bank, 2); [fir(l, x, 82, h, GRASS, 1.2, x) for x, h in ((160, 30), (242, 24), (246, 32), (424, 40))]
    m = water(l, 'f4ecc0 b8d8b8 74b2a4 418a94 2a6484 20486c 1c3456'.split(), FAR, 11, 300)
    # the bridge: one arch going off over our heads, and its pile
    far = poly((-4, 30), (64, 40), (84, 56), (92, 78), (94, FAR + 2), (70, FAR + 2), (66, 74), (50, 60), (22, 50), (-4, 48)); stones(l, far, 2.2, 6)
    pile = poly((66, 34), (112, 30), (116, 62), (118, 152), (110, 160), (70, 160), (62, 150), (64, 60)); arch = poly((-6, -6), (128, -6), (122, 14), (112, 34), (66, 40), (40, 34), (-6, 32)); stones(l, arch, .9, 31); stones(l, pile, 1.5, 17)
    l.put({q for q in pile if q[1] > 142}, '38624a'); l.put({q for q in pile if q[1] > 142 and noise(q[0] / 3, q[1] / 2, 4) > .55}, '55834c'); foot = poly((58, 156), (122, 154), (132, 166), (110, 172), (60, 172), (46, 166)); l.tone(foot, '2a6484 20486c 1c3456 162844'.split(), lambda x, y: 1 + (y - 154) / 8, 1, (12, 1.4), 9); l.runs(foot, 5); l.put(box(52, 160, 74, 1), 'f4ecc0', foot); l.put(box(60, 164, 30, 1) | box(100, 167, 26, 1), '74b2a4')
    reeds(l, 404, 238, 17, 62, seed=3, lean=-.2); reeds(l, 12, 242, 12, 50, seed=5, lean=.3); return l


def stones(l, m, k, seed):
    l.put(near(m), LINE); ys = [q[1] for q in m]; top, j, y = min(ys), 0, min(ys)
    while y < max(ys) + 1:
        h = 9 + int(rnd(j, 1, seed) * 4); x = min(q[0] for q in m) - int(rnd(j, 2, seed) * 16); i = 0
        while x < max(q[0] for q in m):
            w = 15 + int(rnd(i, j, seed) * 14); s = {q for q in m if x <= q[0] < x + w - 1 and y <= q[1] < y + h - 1}; own = (rnd(i, j, seed + 5) - .5) * 1.1
            l.tone(s, STONE, lambda a, b: k + own + (a - min(q[0] for q in m) if False else 0) + (b - y) / 12, .7, (7, 2), seed + i + j * 9); l.put(edge(s, 0, -1), STONE[max(0, int(k + own) - 1)]); l.put(edge(s, 1, 0) | edge(s, 0, 1), STONE[min(6, int(k + own) + 2)]); x += w; i += 1
        y += h; j += 1
    l.put({q for q in m if q not in l.px}, STONE[5]); [l.put({q}, STONE[min(6, int(k) + 3)]) for q in m if l.px.get(q) is None]


def lake():
    """Noon, and no sun down here. What looks like a log is a log. The other one isn't."""
    l = Layer(W, H); sky(l, 'dfe9b0 c2dba0 9cc68e 77ac80 5b9076'.split(), FAR + 4, 4)
    for row, (c, foot, hi, step) in enumerate((('a8c88c 8ab383 6f9c7c 5a8674 4c7670'.split(), 84, 62, 17), ('7fa870 5d8f68 447660 335f5a 284c52'.split(), 88, 84, 27), (FIR, 91, 104, 44))):
        for i in range(W // step + 2): fir(l, int(i * step + (rnd(i, row, 6) - .5) * step * .7), foot, hi * (.7 + rnd(i, row, 7) * .5), c, .8, i + row * 40)
    for x in (120, 250): l.tint({(a, b) for a in range(W) for b in range(FAR) if 0 < a - x - (FAR - b) * .5 < 22}, 'f6f2b4', .18)
    shore = under([(0, 84), (100, 87), (220, 84), (330, 87), (427, 83)], 0, W, FAR + 1); l.tone(shore, GRASS, lambda x, y: 2.3 + (y - 84) / 5, 1, (7, 2), 3)
    water(l, 'd8e6a0 8fb884 4f8c74 2f6a68 21505a 193c4c 142c40'.split(), FAR, 21, 190, .8, 70, .22)
    log = brush([(286, 128), (350, 140), (436, 158)], 15, 21, 27); l.ink(log, OAK[2], LINE); l.tone(log, OAK, lambda x, y: 1 + (y - 118 - (x - 286) * .2) / 6, .9, (14, 2), 6); l.runs(log, 4); end = oval(286, 128, 6, 8); l.ink(end, OAK[0], LINE); l.put(oval(286, 128, 3.4, 5), OAK[1]); l.put(oval(286, 128, 1.4, 2.4), OAK[2]); l.ink(brush([(330, 132), (336, 118), (346, 112)], 6, 4, 2), OAK[2], LINE)
    l.put({q for q in log if q[1] < 130 + (q[0] - 286) * .17 and noise(q[0] / 6, 2, 3) > .5}, GRASS[2]); l.put(box(276, 141, 40, 1) | box(330, 153, 60, 1), '8fb884')
    for x, y, r in ((34, 118, 11), (58, 124, 9), (20, 134, 13), (78, 112, 7), (52, 142, 14), (396, 110, 8), (414, 116, 9)):                            # lilies
        m = oval(x, y, r, r * .36) - poly((x, y), (x + r + 2, y - 3), (x + r + 2, y + 2)); l.put(shift(m, 1, 1), '142c40'); l.put(m, GRASS[2]); l.put(edge(m, 0, -1), GRASS[0]); l.put(edge(m, 0, 1), GRASS[4])
    for x, y in ((56, 121), (24, 130)): m = poly((x - 5, y), (x - 3, y - 6), (x, y - 3), (x + 3, y - 7), (x + 6, y)); l.ink(m, 'f8c8ce', LINE); l.put(edge(m, 0, -1), 'fff1ea')
    reeds(l, 14, 242, 15, 70, FIR, 9, .3); return l


def fen():
    """From the ferry, at the end of the day: the far landing with its lamp, and the fog coming home."""
    l = Layer(W, H); sky(l, '6a7a90 8a8f98 ab9f98 c8ac8e dcb482'.split(), FAR + 2, 6)
    for i, (x, h, d) in enumerate(((30, 60, .2), (92, 44, -.3), (330, 54, .3), (396, 66, -.2), (290, 34, .2))):
        c = '7a7f88' if h < 50 else '5d6874'; l.put(brush([(x, FAR), (x + d * 10, FAR - h * .5), (x + d * 22, FAR - h)], 5, 3.4, 1.4), c)
        for s, u in ((-1, .45), (1, .6), (-1, .78)): l.put(brush([(x + d * 20 * u, FAR - h * u), (x + d * 20 * u + s * 9, FAR - h * u - 7), (x + d * 20 * u + s * 17, FAR - h * u - 9)], 2.4, 1.6, .9), c)
    shore = under([(0, 82), (90, 85), (200, 82), (310, 85), (427, 81)], 0, W, FAR + 1); l.tone(shore, '7f8a6a 66745e 525f58 434f54'.split(), lambda x, y: .5 + (y - 81) / 3, 1, (9, 2), 3)
    for i, (y, t, k) in enumerate(((66, 9, .34), (79, 7, .42), (88, 6, .5))): l.tint({(x, b) for x in range(W) for b in range(y, y + t) if noise(x / 46, i, 8) > .3 + abs(b - y - t / 2) / t * .6}, 'e8d6bc', k)
    water(l, 'f0d8a4 b4b088 76886e 4c6860 364f56 283c4a 1e2c3c'.split(), FAR, 31, 214, .7, 30, .4)
    for i, (y, t, k) in enumerate(((104, 8, .2), (126, 9, .14))): l.tint({(x, b) for x in range(W) for b in range(y, y + t) if noise(x / 60, i, 18) > .42 + abs(b - y - t / 2) / t * .6}, 'e8d6bc', k)
    # the ferry's own end: two posts, a rope, boards
    deck = under([(0, 222), (200, 225), (427, 222)], 0, W, H); l.put({(x, 221) for x in range(W)}, LINE); l.tone(deck, OAK, lambda x, y: 1.5 + (y - 222) / 5 + (x % 53 < 2) * 2, .8, (20, 1.6), 5); l.runs(deck, 5)
    for x in (22, 398): p = box(x - 6, 168, 13, 60); l.ink(p, OAK[2], LINE); l.tone(p, OAK, lambda a, b: .8 + (a - x + 6) / 4, .6, (3, 8), x); c = oval(x + .5, 168, 7, 3); l.ink(c, OAK[0], LINE)
    rope = stroke([(28, 180), (110, 196), (214, 200), (320, 196), (392, 180)]); l.put(shift(rope, 0, 1) | shift(rope, 0, 2), OAK[4]); l.put(rope, 'd8c090'); return l


HOLE = (214, 166, 132, 50)


def ice():
    """Seen down through its own hole. The light only reaches the bottom for an hour or two."""
    l = Layer(W, H); sky(l, '8fb0d8 a9c4e0 c8d8e8 e6e6e4 f6e8d0'.split(), 60, 7)
    for i, (x, y, w) in enumerate(((60, 18, 74), (164, 8, 92), (300, 14, 84), (400, 4, 90))): m = poly((x - w, 64), (x - w * .3, y + 18), (x, y), (x + w * .24, y + 14), (x + w, 64)); l.tone(m, SNOW, lambda a, b: 1.0 + (1.9 if a > x - (b - y) * .22 + (jag(b / 6, i) - .5) * 9 else 0) + (b - y) / 60, .5, (7, 3), i); l.runs(m, 3)
    bank = under([(0, 54), (100, 60), (230, 56), (340, 60), (427, 52)], 0, W, 70); l.tone(bank, SNOW, lambda x, y: .2 + (y - 54) / 8, .8, (16, 2), 4); [fir(l, x, 62, h, 'dce8ee a8c0d4 6c8cac 4a688c 34507a'.split(), .6, x) for x, h in ((15, 40), (36, 30), (372, 44), (400, 34))]
    wagon(l, 99, 63)                                                      # clear of what is said in the middle
    floor = box(0, 66, W, H - 66); l.tone(floor, SNOW, lambda a, b: 1.3 + (b - 66) / 130 + abs(a - 190) / 420, 1.7, (40, 3), 12); l.runs(floor, 9)
    for i in range(9): a, b = rnd(i, 1, 3) * W, 74 + rnd(i, 2, 3) * 150; l.put(stroke([(a, b), (a + 22, b + 4 - 9 * rnd(i, 3, 3)), (a + 40, b + 7 - 8 * rnd(i, 4, 3))]), SNOW[3], floor)
    cx, cy, rx, ry = HOLE; ring = lambda g: {(a, b) for a in range(W) for b in range(66, H) if ((a + .5 - cx) / (rx + g + 5 * noise(a / 15, b / 9, 3))) ** 2 + ((b + .5 - cy) / (ry + g * .6 + 4 * noise(a / 15, b / 9, 4))) ** 2 <= 1}
    rim, lip, hole = ring(9), ring(3), ring(0); l.put(rim, SNOW[0]); l.put(edge(rim, 0, 1), SNOW[4]); l.tone(lip, 'b8dcea 84b8d8 5a8fc0 4070a8'.split(), lambda a, b: 2.6 - (b - cy + ry) / 40, .8, (9, 3), 5)
    deep = {q for q in hole if (q[0], q[1] - 11) in hole}; wall = hole - deep; l.tone(wall, 'a8d4e6 74a8d0 4d80b4 386498'.split(), lambda a, b: .7 + (b - cy + ry * .8) / 22, .9, (4, 7), 6); water(l, '8cc4d4 4f8eb4 346a98 264e80 1e3a68 1a2c54'.split(), cy - ry, 41, 190, .5, 1, 1, deep); l.put(edge(deep, 0, -1), 'dcf0f4')
    for a, b, r in ((66, 214, 13), (370, 208, 15), (52, 130, 8), (392, 124, 9)): m = {q for q in oval(a, b, r, r * .55)}; l.ink(m, SNOW[1], SNOW[4]); l.put({q for q in m if q[1] > b + r * .1}, SNOW[2])
    return l


def jetty():
    """Night, the lantern on its post, and the lighthouse lit again, which is not how it was that year."""
    l = Layer(W, H); sky(l, '141c40 1b2650 263464 36467a 4c5c8c'.split(), FAR + 4, 8)
    for i in range(46): x, y = int(rnd(i, 1, 9) * W), int(rnd(i, 2, 9) ** 1.4 * 74); l.put({(x, y)}, ('c8d0e8', '8f9cc4', 'fff4d8')[i % 3]); i % 11 or l.put({(x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)}, '6a78a8')
    moon = oval(300, 26, 12, 12); l.tint(oval(300, 26, 26, 24), '8a98c8', .2); l.put(moon, 'fdf3d2'); l.put({q for q in moon if (q[0] - 4, q[1] - 2) in moon and noise(q[0] / 4, q[1] / 3, 3) > .62}, 'e6d8b8')
    point = under([(0, 74), (40, 66), (84, 70), (140, 88)], 0, 144, FAR + 1); l.tone(point, '3a4870 2c3860 222c50 1a2242'.split(), lambda x, y: .5 + (y - 66) / 8, .9, (10, 2), 3); l.runs(point, 3)
    t = poly((52, 68), (64, 68), (62, 30), (54, 30)); l.put(t, '8088a8'); l.put({q for q in t if q[0] > 58}, '5c6490'); l.put(box(53, 42, 10, 6) | box(52, 57, 11, 5), '7a4a5c'); l.put(box(53, 23, 10, 8), 'ffe9a0'); l.put(box(52, 20, 12, 3) | box(51, 30, 14, 2), '2c3860'); l.tint({(x, y) for x in range(64, W) for y in range(FAR) if abs(y - 27 + (x - 64) * .03) < 2 + (x - 64) * .055}, 'ffe9a0', .13); l.tint({(x, y) for x in range(0, 53) for y in range(FAR) if abs(y - 27) < 2 + (53 - x) * .06}, 'ffe9a0', .13)
    water(l, '8fa4cc 4c6498 2f4678 223560 1a284e 141e40 101834'.split(), FAR, 51, 300, .9, 50, .2)
    for i in range(30): y = FAR + 2 + i * 3 + int(rnd(i, 3, 5) * 2); k = 3 + int(rnd(i, 1, 5) * (6 + i * .7)); l.put(box(300 - k // 2 + int((rnd(i, 2, 5) - .5) * (4 + i * .8)), y, k, 1), 'fdf3d2' if i < 16 else 'b8c0dc')
    for x, top, foot, w in ((392, 62, 238, 17), (348, 96, 176, 11)):
        p = box(x - w // 2, top, w, foot - top); l.ink(p, OAK[4], LINE); l.tone(p, 'a07858 6c5048 4a3a48 342a42 241f38'.split(), lambda a, b: .9 + (a - x + w / 2) / w * 2.6, .7, (3, 9), x); c = oval(x + .5, top, w / 2 + 1, 3); l.ink(c, OAK[2], LINE); l.put({q for q in p if q[1] > foot - 20 and noise(q[0] / 3, q[1] / 4, 2) > .4}, '2c5a58')
    board = poly((340, 100), (427, 84), (427, 96), (340, 109)); l.ink(board, OAK[3], LINE); l.put(edge(board, 0, -1), OAK[1]); x, y = 379, 74; [l.tint(oval(x, y + 6, r, r), 'ffb45a', k) for r, k in ((52, .08), (34, .12), (20, .18))]
    l.put(box(x + 3, y - 10, 8, 2), LINE); l.put(box(x, y - 9, 1, 5), LINE); g = box(x - 5, y - 3, 11, 14); l.ink(g, 'ffcf6a', LINE); l.put(oval(x + .5, y + 4, 3.4, 5), 'fff6c8'); l.ink(poly((x - 6, y - 3), (x + 6, y - 3), (x + 2, y - 7), (x - 2, y - 7)), '4c4862', LINE); return l


def lagoon():
    """The afternoon going gold. Somebody has hung up all the boots, in case."""
    l = Layer(W, H); sky(l, '9fd0dc bcdcd8 dbe6cc f6e2b0 fccf90'.split(), FAR + 2, 9); [cloud(l, *c, 'fffdf0 fbe6c4 f2c9a2 dcae9c'.split(), i) for i, c in enumerate(((90, 30, 14), (128, 24, 9), (250, 48, 8)))]
    cliff = poly((-2, 20), (44, 26), (70, 44), (96, 52), (120, 74), (140, FAR + 1), (-2, FAR + 1)); l.tone(cliff, 'f0d0a0 d2a888 a88478 7f6a74 5e5468 464460'.split(), lambda x, y: 1 + (jag(x / 11, 3) - .2) * 2.2 + (y - 30) / 50, .7, (4, 6), 3); l.runs(cliff, 2, True); l.tone({q for q in cliff if (q[0], q[1] - 5) not in cliff}, GRASS, lambda x, y: 1.2, 1, (5, 2), 4)
    far = under([(140, 84), (250, 80), (340, 84), (427, 76)], 136, W, FAR + 1); l.tone(far, 'f6e0ac e0c08c c09c80 a07f7c'.split(), lambda x, y: .4 + (y - 78) / 5, .8, (12, 2), 5)
    water(l, 'f6f0c0 a8e0c4 5cc0b4 3a9ca4 2c7892 245c80 1e4468'.split(), FAR, 61, 250, .8, 30, .4)
    for x, y, w, h in ((40, 126, 34, 20), (14, 142, 30, 24), (408, 116, 26, 16), (78, 116, 14, 7)):
        m = fill([(x - w, y + h * .5), (x - w * .7, y - h * .4), (x - w * .1, y - h * .8), (x + w * .6, y - h * .5), (x + w, y + h * .5)]); l.ink(m, 'a88478', LINE); l.tone(m, 'f0d0a0 d2a888 a88478 7f6a74 5e5468 464460'.split(), lambda a, b: .9 + (a - x + w) / w * .9 + (b - y + h) / h * .9, 1, (6, 3), x); l.runs(m, 3); l.put({q for q in m if q[1] > y + h * .1 and noise(q[0] / 4, q[1] / 3, 5) > .5}, '55834c'); l.put(box(x - w + 2, int(y + h * .5) + 1, 2 * w - 2, 1), 'f6f0c0')
    rope = stroke([(262, 62), (316, 72), (372, 66), (427, 50)]); [l.ink(box(x, y, 4, 92 - y), OAK[2], LINE) for x, y in ((260, 58), (371, 62))]; l.put(rope, 'e0c890'); hs = {x: y for x, y in rope}
    for i, x in enumerate((278, 292, 306, 322, 338, 354, 390, 406)):
        y = hs.get(x, 66) + 1; c = ('7c5c4a', '5a4a58', '9a6a48', '4c5a6c', '8a4a44', '6a5a4c', '7c5c4a', '55606a')[i]; l.put(box(x, y, 1, 3), 'e0c890'); b = box(x - 2, y + 3, 4, 7) | box(x - 2, y + 8, 7 if i % 3 else 6, 3) if i % 2 else box(x - 2, y + 3, 4, 7) | box(x - 5, y + 8, 7, 3); l.ink(b, c, LINE); l.put(edge(b, -1, 0) & box(x - 6, y, 12, 9), mix(c, 'f6e2b0', .4))
    reeds(l, 420, 240, 10, 46, GRASS, 4, -.3); return l


def sea():
    """Out of sight of land, with a swell on. It comes by in the morning."""
    l = Layer(W, H); sky(l, '7fb4d8 9cc8de bcdae0 dce8dc f4ecd0'.split(), 80, 10); [cloud(l, *c, 'ffffff f0f0ea d4dee4 b4c8d8'.split(), i) for i, c in enumerate(((70, 34, 20), (118, 24, 15), (336, 44, 17), (380, 34, 12), (230, 62, 8)))]
    cols = 'dcf4e4 92d4cc 4fa8bc 2f80a8 225f92 1c4678 18325c'.split(); water(l, cols, 78, 71, 250, 1.0, 1, 1)
    for i, (y, a) in enumerate(((96, 3), (116, 5), (144, 8), (180, 11))):       # the swell: long backs, each with its light and its shade
        for x in range(W):
            h = round(y + math.sin(x / (34 + i * 16) + i * 2.1) * a + math.sin(x / (13 + i * 5) + i) * a * .3); n = 1 + i // 2; l.put({(x, b) for b in range(h, h + n)}, cols[max(0, 1 + i // 2)] if noise(x / 12, i, 5) > .34 else cols[2 + i // 2]); l.put({(x, b) for b in range(h + n, h + n + 2 + i * 2)}, cols[min(6, 4 + i // 2)])
    for x, y in ((290, 30), (306, 38), (276, 42)): l.put(stroke([(x - 6, y - 2), (x - 2, y - 3), (x, y), (x + 2, y - 3), (x + 6, y - 2)]), 'fffdf4')
    gunwale(l); return l


def noon():
    """Flat calm. There is nothing to do out here, and somebody is doing it."""
    l = Layer(W, H); sky(l, 'b8dce0 cce6e0 e2eedc f4f2d8 fdf6dc'.split(), 84, 12); sun = oval(214, 20, 9, 9); [l.tint(oval(214, 20, r, r * .9), 'fffbe0', k) for r, k in ((44, .2), (28, .3), (17, .4))]; l.put(sun, 'ffffff')
    isle = under([(326, 84), (344, 76), (362, 70), (380, 77), (402, 84)], 326, 403, 84); l.tone(isle, 'bcd4cc a4c2c0 8eb0b6'.split(), lambda x, y: (y - 70) / 6, .5, (7, 2), 3)
    water(l, 'fffbe4 d4f0dc 9cdccc 68c0bc 469cac 347a98 285c82'.split(), 84, 81, 214, .55, 16, .3)
    for i in range(34): y = 87 + i * 4 + int(rnd(i, 3, 6) * 3); k = 6 + int(rnd(i, 1, 6) * (8 + i)); l.put(box(214 - k // 2 + int((rnd(i, 2, 6) - .5) * (10 + i * 1.6)), y, k, 1), 'fffdf0' if i < 20 else 'd4f0dc')
    gunwale(l, 8); return l


EIGHT = {'button': river, 'lodger': lake, 'passenger': fen, 'mitten': ice, 'pilot': jetty, 'cobbler': lagoon, 'needle': sea, 'sunday': noon}


def look(out, names):
    ims = [EIGHT[n]().image() for n in names]; sheet = Image.new('RGB', (W * 2, H * ((len(ims) + 1) // 2)))
    for i, im in enumerate(ims): sheet.paste(im.convert('RGB'), (i % 2 * W, i // 2 * H))
    sheet.resize((sheet.width * (2 if len(ims) < 5 else 1), sheet.height * (2 if len(ims) < 5 else 1)), 0).save(out)


if __name__ == '__main__':
    if sys.argv[1:2] == ['look']: look(sys.argv[2], sys.argv[3:] or list(EIGHT)); sys.exit()
    folder = sys.argv[1] if len(sys.argv) > 1 else WORLD
    for name, water_ in EIGHT.items(): water_().image().convert('RGB').save(os.path.join(folder, 'great_water_%s.png' % name), optimize=True)
