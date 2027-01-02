"""The ewe (features/trade_fields/shearing_screen.gd), seen from as close as one holds her: her back from one edge of the picture to the
other, the wool on it and the skin under it, the roll the fleece makes as it goes over, her head at rest and listening, the shears in our
hand; and behind the hurdle, on both his arms, Bram.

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
from reaping import arm, hand, his_head, part

W, H = 427, 240
WOOL = 'fffbf2 f8ecd9 e9d5bf d0b8a8 ab9491 82707f 5d4e67 403551'.split()
SKIN = 'fff1de f8e0c7 eac8ab d2a890 ae8079 82626d 5b4359 3d2d45'.split()
FACE = 'c9a086 a07866 795650 573c42 3d2a36 2a1c2b'.split()
STRAW = 'ffebac f4cb70 d6a04c aa733c 7c4e37 53353a'.split()
LIGHT = (-.42, -.66, .62)
RAIL = 55                                                                  # the top of what Bram leans on
THIN = 27                                                                  # how much of her height was wool


def ridge(x):
    """Her back, as far as it is wool (shearing_screen.gd counts from the same line)."""
    return 80 + 34 * ((x - 150) / 180) ** 2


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


def hurdle(l):
    """What keeps her in, and him up."""
    for x in (-3, 122, 250, 372): m = box(x, RAIL - 6, 8, 60); l.ink(m, OAK[3], LINE); l.tone(m, OAK, lambda a, b: 2.3 + (a - x) / 4 + x / 400, .6, (2, 12), x); l.runs(m, 3, True)
    for y, h in ((RAIL, 8), (RAIL + 21, 7)):
        m = box(0, y, W, h); l.ink(m, OAK[3], LINE); l.tone(m, OAK, lambda a, b: 1.5 + (b - y) / h * 1.7 + a / 260, 1.1, (30, 2), y); l.runs(m, 5); l.put(box(0, y, 230, 1), OAK[0])


def bed(l):
    """The straw her chin is on."""
    for i in range(260):
        x, y = 318 + rnd(i, 1) * 118, 196 + rnd(i, 2) ** .6 * 46; t = rnd(i, 3) * math.pi; n = 9 + 13 * rnd(i, 4); s = stroke([(x, y), (x + math.cos(t) * n * .5, y + math.sin(t) * n * .24 - 2), (x + math.cos(t) * n, y + math.sin(t) * n * .4)]); l.put(shift(s, 1, 1), OAK[5]); l.put(s, STRAW[min(5, int((y - 190) / 26 + (x - 318) / 90 + rnd(i, 5) * 1.5))])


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
            if size > 8:
                for v in (-.32, .2): l.put(stroke([(cx + d * z * (.1 + v), cy - z * .8), (cx + d * z * (.42 + v), cy - z * .25), (cx + d * z * (.1 + v), cy + z * .2), (cx + d * z * (v - .1), cy + z * .8)]) & o, c(1 if v < 0 else -1))


def side(drop):
    """All of her there is in the picture, `drop` below where the wool's top was."""
    return {(x, y) for x in range(0, 346) for y in range(round(ridge(x) + drop * min(1, (346 - x) / 120)), H) if x < 346 - max(0, y - 176) * .55}


def evening(l, m):
    """What comes between the boards behind, and lies down across her."""
    for x, wide in ((26, 20), (126, 32), (236, 17)):
        band = poly((x, 74), (x + wide, 74), (x + wide + 128, H), (x + 118, H)) & m; l.tint(band, 'ffbe4e', .26); l.tint({q for q in band if q[1] < 150}, 'ffe39a', .2)


def wool(l):
    m = side(0)
    for x in range(-4, 344, 7): m |= {q for q in oval(x, ridge(x) + 2, 6 + 3 * rnd(x, 1), 6) if 0 <= q[0] < W}
    l.put(near(m), LINE); l.put(m, WOOL[3]); locks(l, m, lambda x, y: .1 + (y - ridge(x)) / 46 + max(0, x - 210) / 150, 3, size=9.5); evening(l, m)


def bare(l):
    """What was under it: short, clean and warm, in the long marks the blades leave side by side."""
    m = side(THIN); l.ink(m, SKIN[2], LINE); down = lambda x, y: y - ridge(x) - THIN; f = lambda x, y: .1 + down(x, y) / 52 + max(0, x - 200) / 150 + (noise(x / 26, y / 22, 6) - .5) * .9
    l.tone(m, SKIN, f, .45, (22, 3), 2); mark = {(x, y) for x, y in m if (down(x, y) + 2.4 * math.sin(x / 31)) % 11 < 1.2 and noise(x / 13, y / 5, 4) > .3}; l.tone(mark, SKIN, lambda x, y: f(x, y) + .8); l.tone(shift(mark, 0, 1) & m - mark, SKIN, lambda x, y: f(x, y) - .7)
    l.put(edge(m, 0, -1), SKIN[0]); evening(l, m)


def rolled(l, m, f, seed):
    """Her fleece where it goes over, its clean side out: soft, with one dark line under it and no more."""
    l.put(shift(m, 0, 1) | shift(m, 1, 1), WOOL[6]); l.put(near(m) & {q for q in near(m) if (q[0], q[1] + 1) in m}, WOOL[4]); l.put(m, WOOL[1]); locks(l, m, f, seed, WOOL, 6.5)


def lip(l):
    """Along all of her, the middle of it on the row 14."""
    for x in range(0, 352): l.tint(box(x, 22, 1, 8 - x % 2), '2c1a30', .3)
    m = set()
    for i in range(44): m |= oval(-4 + i * 8.4, 13 + (rnd(i, 1, 2) - .5) * 5, 8 + 3 * rnd(i, 2, 2), 7.5 + 2.5 * rnd(i, 3, 2))
    rolled(l, {q for q in m if 0 <= q[0] < 352}, lambda x, y: -.5 + (y - 5) / 9, 7)


def curl(l):
    """What the blades have just freed, hanging over towards us. Its foot is where they are."""
    l.tint(brush([(10, -28), (26, 4), (14, 46)], 14, 34, 18), '2c1a30', .28); m = brush([(-2, -34), (17, -14), (14, 14), (-4, 40)], 15, 25, 28, 13)
    for i in range(9): a = i / 8; m |= oval(2 + 17 * math.sin(a * 2.9), -32 + 70 * a, 9 + 4 * math.sin(a * math.pi), 8)
    rolled(l, m, lambda x, y: -.3 + (x + 8) / 15 + max(0, y - 16) / 22, 11)


def ruff(l):
    """Nobody has asked her for what is round her neck."""
    m = fill([(300, 104), (322, 101), (348, 110), (372, 128), (388, 152), (390, 186), (378, 214), (366, 246), (280, 246), (276, 200), (284, 150)])
    for i in range(16): m |= oval(281 + 5 * math.sin(i * 1.9) + (1 - math.sin(i / 15 * math.pi)) * 9, 106 + i * 9, 10 + 3 * rnd(i, 1, 9), 8)
    m = {q for q in m if q[1] < H}; left = {q for q in m if q[0] < 300}
    for k in range(5): l.tint(shift(left, -1 - k, 1) - m, '5b3a40', .16)
    l.put({q for q in near(m) if q[0] > 300 or q[1] < 108}, LINE); l.put({q for q in near(m) if q[0] <= 300 and q[1] >= 108}, WOOL[5]); l.put(m, WOOL[2]); locks(l, m, lambda x, y: -.1 + (y - 104) / 52 + max(0, x - 322) / 34, 31, size=9.5); evening(l, m)


def head(l, look):
    """Long, dark and grown, her chin on the straw: the bridge of her nose in the light, a small eye that has seen barns before."""
    at, z, deg = (354, 168), 1.62, {'rests': 19, 'hears': 15, 'looks': 5, 'minds': 1}[look]; ear = {'rests': 1.0, 'hears': -.8, 'looks': -1.6, 'minds': 2.0}[look]
    T = lambda *pts: turn([(x * z, y * z) for x, y in pts], deg, at); inv = lambda x, y: [v / z for v in turn([(x - at[0], y - at[1])], -deg, (0, 0))[0]]
    far = fill(T((-6, -14), (1, -24 + ear * 2), (10, -29 + ear * 3), (13, -23), (6, -12))); l.ink(far, FACE[3], LINE)
    m = fill(T((-20, -6), (-12, -16), (2, -17), (16, -10), (32, -2), (42, 6), (44, 13), (38, 18), (26, 17), (10, 18), (-6, 20), (-18, 12))); l.ink(m, FACE[2], LINE)
    def f(x, y): a, b = inv(x, y); return .8 + (b + 14 - max(0, a - 6) * .32) / 11 + max(0, -a - 6) / 16 + (noise(x / 5, y / 4, 3) - .5) * .5
    l.tone(m, FACE, f, .5, (8, 3), 3); l.runs(m, 3)
    jaw = brush(T((-8, 15), (4, 10), (18, 11)), 1, 3, 1) & m; l.tone(jaw, FACE, lambda x, y: f(x, y) + 1); bridge = brush(T((-5, -14), (9, -12), (25, -4), (38, 4)), 2, 4, 3) & m; l.tone(bridge, FACE, lambda x, y: f(x, y) - 1.2, .4); l.put(edge(m, 0, -1), FACE[0])
    nose = fill(T((35, 4), (43, 7.5), (44, 13), (38, 13))) & m; l.tone(nose, FACE, lambda x, y: 3.1 + (y - at[1]) / 60); l.put(stroke(T((38, 8), (40, 9), (41.5, 11))) | shift(stroke(T((38, 8), (40, 9))), 0, 1), LINE, m); l.put(stroke(T((43, 14.5), (36, 14.5), (27, 12.5))), LINE, m); l.put(shift(stroke(T((36, 14.5), (27, 12.5))), 0, 1), FACE[1], m)
    ex, ey = [round(v) for v in T((8, -4.5))[0]]; lid = lambda o, c: l.put({(ex + a, ey + b) for a, b in o}, c, m); pit = {(a, b) for a in range(-7, 8) for b in range(-5, 6) if (a / 7.5) ** 2 + (b / 5.5) ** 2 < 1}; lid(pit, FACE[3]); lid({(a, b) for a, b in pit if b < -2}, FACE[2])
    if look in ('rests', 'hears'): lid({(a, round(2 - (a / 6) ** 2 * 3)) for a in range(-6, 7)}, LINE); lid({(a, round(1 - (a / 6) ** 2 * 3)) for a in range(-4, 5)}, FACE[1]); lid({(-7, 0), (-7, 1), (7, 0)}, LINE)
    else:
        ball_ = {(a, b) for a in range(-5, 6) for b in range(-3, 4) if (a / 5.6) ** 2 + (b / 3.6) ** 2 < 1}; lid(ball_, LINE); lid({(a, b) for a, b in ball_ if b > 0 and abs(a) < 4}, '4a2c2c'); lid({(-2, -1), (-1, -1)}, 'f6e2c0'); top = -2 if look == 'looks' else 0
        lid({(a, b) for a, b in pit if b < top and abs(a) < 7}, FACE[2]); lid({(a, top) for a in range(-6, 7)}, LINE); lid({(a, top - 1) for a in range(-4, 5)}, FACE[1])
    e = fill(T((-9, -11), (-18, -17 + ear * 3), (-31, -17 + ear * 8), (-37, -9 + ear * 11), (-25, -4 + ear * 5), (-11, -3))); l.ink(e, FACE[1], LINE); l.tone(e, FACE, lambda x, y: .9 + (y - min(b for _, b in e)) / 15, .4, (7, 2), 4); within = brush(T((-13, -8), (-22, -10 + ear * 4), (-31, -10 + ear * 8)), 2, 6, 2) & e; l.tone(within, SKIN, lambda x, y: 3.4 + (x % 3) * .3, .3); l.put(edge(e, 0, -1), FACE[0])


def shears(n):
    """One piece of steel bent round on itself: two blades, and behind the hand the bow that opens them again. Its foot is the points."""
    l = Layer(250, 230); tx, ty, tilt, wide = 236, 46, math.radians(10), (24, 12, 2)[n]; at = lambda u, v: (tx - u * math.cos(tilt) - v * math.sin(tilt), ty + u * math.sin(tilt) + v * math.cos(tilt)); hx, hy = at(114, 0)
    arm(l, (hx - 9, hy + 22), (hx - 24, hy + 58), (hx - 50, hy + 106), (hx - 76, hy + 184), wide=(25, 34, 46, 56))
    bow = brush([at(122, 10), at(146, 15), at(166, 9), at(170, 0), at(166, -9), at(146, -15), at(122, -10)], 6, 7, 8, 7, 6); l.ink(bow, STEEL[2], LINE); l.tone(bow, STEEL, lambda x, y: 1 + (y - hy + 12) / 9, .5, (4, 2), 1); l.put(edge(bow, 0, -1), STEEL[0])
    for s in (-1, 1):
        o = wide * .5; shank = brush([at(70, s * (o * .55 + 8)), at(96, s * (o * .4 + 9)), at(126, s * 11)], 9, 7, 6); l.ink(shank, STEEL[2], LINE); l.tone(shank, STEEL, lambda x, y: 1.4 + s * .7 + (y - hy + 8) / 12, .5, (6, 2), 2)
        b = poly(at(0, s * o), at(18, s * (o * .9 + 6)), at(46, s * (o * .72 + 12)), at(74, s * (o * .55 + 15)), at(78, s * (o * .5 + 9)), at(74, s * (o * .5 + 1))); l.ink(b, STEEL[2], LINE); l.tone(b, STEEL, lambda x, y: 1.2 + (s + 1) * .8 + (tx - x) / 90, .6, (14, 2), 3 + s)
        keen = stroke([at(1, s * o), at(74, s * (o * .5 + 2))]); l.put((keen | shift(keen, 0, -s if s < 0 else 1)) & b, STEEL[0]); l.put(stroke([at(12, s * (o * .9 + 3)), at(72, s * (o * .55 + 10))]) & b, STEEL[3])
    hand(l, hx, hy, 110, 1, 1.7); return l.image()


# ---- Bram ------------------------------------------------------------------------

def bram(look='calm'):
    """Over the hurdle, one arm on the other. He has found where it holds him best."""
    P.N = S.N = 128; s = S.Sitter('brown', (52, 31), 9, jaw=1.2, chin=.6); C = S.BLUE
    s.cel([(41, 50), (24, 53), (13, 60), (8, 80, 1), (98, 80, 1), (93, 61), (76, 52), (58, 50)], C, [[(70, 50), (86, 56), (98, 72), (76, 72)]], [[(18, 59), (29, 54), (38, 55), (22, 64), (14, 71), (13, 67)]], [(2, 3, (34, 58), (30, 66), (30, 72))])
    s.neck(1.4); s.cel([(35, 50, 1), (42, 54), (50, 57, 1), (60, 55), (66, 51, 1), (70, 55), (60, 60), (51, 63, 1), (41, 59), (30, 54)], C, lines=[(2, 2, (37, 54), (44, 58), (51, 60))]); his_head(s, look); im = s.image(); body = im.crop((0, 0, 128, 70)); s = S.Sitter('brown', (52, 31), 9, jaw=1.2, chin=.6)
    for pts, w, palm, folds in ((((96, 72), (72, 74), (44, 72)), (16, 15, 12), ((42, 72), (35, 72), (27, 73)), ((88, 75), (74, 79), (58, 76))), (((10, 78), (36, 82), (66, 79)), (18, 16, 13), ((68, 79), (76, 78), (84, 77)), ((18, 82), (34, 86), (52, 83)))):
        s.cel(S.brush(list(palm), 11, 11, 7), s.S, edge=(1, 2)); d = 1 if palm[2][0] > palm[0][0] else -1
        for k in range(3): x, y = palm[1]; s.cel(S.brush([(x + 2 * d, y - 3.4 + k * 3.2), (x + 6 * d, y - 3 + k * 3.2), (x + (10 - k) * d, y - 2 + k * 3)], 3, 3, 2.4), s.S, edge=(1, 1))
        s.cel(S.brush(list(pts), *w), C, lines=[(2, 2, *folds)], edge=(1, 2))
    arms = s.image(); out = Image.new('RGBA', arms.size); out.alpha_composite(body); out.alpha_composite(arms); return out


def cloud(l, at, wide, high, seed=5):
    """What has come off, all in one piece, and lies there as if it weighed nothing."""
    cx, foot = at; l.tint(oval(cx + 8, foot - 3, wide * 1.06, 8), '2c1a30', .55); balls = []
    for row, (n, lift, size) in enumerate(((4, .52, .56), (5, .26, .5), (6, .02, .4))):
        for i in range(n):
            t = (i + .5 + (rnd(i, row, seed) - .5) * .5) / n * 2 - 1; r = high * size * (.8 + .35 * rnd(i, row, seed + 1)); balls.append((cx + t * (wide * (1 - lift * .55) - r), foot - r * .82 - high * lift * (1 - t * t * .6), r * 1.25, r))
    l.put(near(set().union(*(oval(*b) for b in balls))) , LINE)
    for n, (x, y, rx, ry) in enumerate(balls):
        o = {q for q in oval(x, y, rx, ry) if q[1] <= foot}; b = ball(x, y, rx, ry, LIGHT); low = lambda p, q: max(0, (q - foot + high * .5) / high) * 2.3 + max(0, (p - cx) / wide) * .9
        l.put(o, WOOL[1]); locks(l, o, lambda p, q: -.6 + (1 - b(p, q)) * 2.1 + low(p, q) * .8, seed + n * 3, size=8.5)


def pieces():
    flat = lambda draw: ([part(draw, 0, W, 0, H)], (0, 0)); roll = Layer(W, 32); lip(roll); over = Layer(70, 96, (-30, -40)); curl(over); heap = Layer(280, 130, (0, 0)); cloud(heap, (140, 122), 112, 58)
    return {'bare': flat(bare), 'wool': flat(wool), 'lip': ([roll.image()], (0, 0)), 'curl': ([over.image()], (30, 40)), 'ruff': flat(ruff), 'head': ([part(lambda l: head(l, k), 280, W, 90, H) for k in ('rests', 'hears', 'looks', 'minds')], (-280, -90)),
            'shears': ([shears(n) for n in range(3)], (236, 46)), 'cloud': ([heap.image()], (140, 122)), 'bram': ([bram(k) for k in ('calm', 'glad', 'side')], (0, 70 - RAIL))}


def main(folder=WORLD):
    l = barn(); hurdle(l); bed(l); l.image().convert('RGB').save(os.path.join(folder, 'shearing_barn.png'), optimize=True); pack('shearing', pieces(), folder, 2000, {'head': {'over': True}})


if __name__ == '__main__':
    main(*sys.argv[1:2])
