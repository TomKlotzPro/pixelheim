"""Picture 8, the ending's: the first one's roof, and the cat no longer alone on it. Below, the village lights five lanterns, and the dragon goes home over it. `python home.py` paints it into 8/."""
from paint import *
from rooftops import DUSK, GLOW, chimney, copy, gable, leave, mount, only, smoke, spill, tiles, tower
from wings import lit, round_, tube
from cast import cat
C = {**DUSK, 'fire': 'a5648c 795086 5a437c 443870'.split()}                         # the mountain is quiet
RED = 'ffc48c f2915c d8603f b03c3b 872a3b 641f3b 471a39 311434 221029'.split()      # him, light to dark: lamps under him, the last of the day in front
SKIN = 'f6ad78 e07f5c bd5450 963c4d 702c49 522243 3b1a3b 291332'.split()
GOLD = 'fff0b0 ffd078 f2a04e cc6c40 943f3e 632a3e'.split()
HORN = 'fff0d0 ecc8a0 bd9088 866478 57445f 3a2c4a'.split()
COAT = 'eab088 b57a5c 87564f 613e48 432b3e 2f2036'.split()
LEATHER = 'ffc890 c8804c 8f5340 5f3639 3c2434'.split()
SCARF = 'ff9a70 e4513f b52f3c 7c2140 521a3a'.split()
GLEAM = (.5, .56, .66)                                                              # where his light comes from
SUN = (384, 150)

def sky():
    p = Pic(); sx, sy = SUN; every = box(0, 0, W, H)
    f = lambda x, y: min(11.4, (max(0, y - 2) / 146) ** 1.3 * 9.8 * (1 - .32 * min(1, abs(x - sx) / 430)) + 2.6 * math.exp(-((x - sx) / 120) ** 2 - ((y - sy) / 30) ** 2) + (noise(x / 46, y / 3, 5) - .5) * 1.3)
    p.tone(every, C['sky'], f); p.runs(every, 9)
    for i in range(110):
        x, y = int(rnd(i, 1, 6) * W), int(rnd(i, 2, 6) ** 1.7 * 112); p.put({(x, y)}, 'fff4dc' if rnd(i, 3, 6) > .82 else 'a8a4d8' if rnd(i, 4, 6) > .4 else '6c6cb0')
        if rnd(i, 5, 6) > .93: p.put(near({(x, y)}), '8a88c8')
    for x, y, w, n, s in ((250, 112, 210, 4, 1), (330, 128, 170, 3, 2), (-30, 118, 120, 2, 3), (150, 96, 150, 3, 4), (-40, 84, 90, 2, 5), (370, 92, 130, 3, 6), (190, 138, 260, 3, 7)):  # thin clouds, lit from under
        for j in range(n):
            q = abs(j - n * .55) / n; a, b = x + w * (q * .7 + .16 * rnd(j, s)) * .8, x + w - w * (q * .7 + .16 * rnd(j, s, 2)) * .8; p.put({(i, y + j) for i in range(round(a), round(b))}, ('6a4a8c', 'b2668e', 'f29a84', 'ffc490')[min(3, j + 4 - n - (x < 0))])
    return p
def far():
    """The mountain, nobody on its shoulder."""
    p = Pic(); mount(p, 112, 48, 1.3, C, 116, 1, 215, 50, 1.0, ('a07aa6', .3))
    b = under([(0, 150), (50, 144), (110, 149), (170, 143), (240, 149), (310, 145), (380, 151), (430, 146), (480, 150)]); q = {(x, y) for x, y in b if y > 160 or noise(x / 30, y / 2.2, 6) * 1.5 > 1.5 - (y - 142) / 16}
    p.tone(q, C['mist'], lambda x, y: .4 + (y - 146) * .07, 1.5, (26, 2), 6); p.runs(b, 9); return p

# ---------------------------------------------------------------- the village
FAR = [(4 + i * 21 + int(rnd(i, 7, 2) * 8), 137 + int(rnd(i, 8, 2) * 9), 10 + int(rnd(i, 9, 2) * 4)) for i in range(23)]
MID = [(214, 154, 16, 22, 'slate', .8), (250, 150, 17, -20, 'roof', .8), (392, 150, 17, 24, 'roof', .8), (430, 156, 18, -22, 'slate', .8), (470, 152, 18, -20, 'roof', .8)]
NEAR = [(238, 174, 22, 30, 'roof', .85), (278, 180, 20, -26, 'slate', .85), (384, 178, 22, 28, 'roof', .85), (452, 176, 25, -30, 'roof', .85)]
HALL = (330, 132, 24, 22)
SQUARE = (330, 196, 46, 11)
FIVE = [(303, 196), (314, 189), (330, 187), (346, 189), (357, 196)]                 # one for each of the five
def village():
    p = Pic(); wall = 236
    for i, (x, y, w) in enumerate(FAR):
        g = p.part(poly((x - w, y + 10), (x, y), (x + w, y + 10), (x + w, wall), (x - w, wall)), C['far'][3], C['far'][5]); p.put({q for q in g if q[1] > y + 16 + noise(q[0] / 6, 1) * 5}, C['far'][4])
        r = p.part(poly((x, y - 1), (x - 15, y - 1), (x - 15 - w, y + 11), (x - w - 1, y + 11)) | poly((x - w - 1, y + 11), (x, y - 1), (x + w + 1, y + 11), (x + w - 2, y + 11), (x, y + 2), (x - w + 2, y + 11)), C['far'][2], C['far'][5]); p.put(edge(r, 0, -1), C['far'][0 if i % 3 else 1]); p.put(edge(r, 1, 0), C['far'][0])
        if i % 3 == 1: h = p.part(box(x - 12, y - 6, 4, 7), C['far'][3], C['far'][5]); p.put(edge(h, 1, 0), C['far'][1])
        p.put(box(x - 1, y + 7, 3, 4), C['far'][5])
    tower(p, C, 214, 88)
    houses(p, MID); x, y, hw, rh = HALL                                              # the hall, over its square
    gable(p, C, x, y, hw, rh, 240, 26, -3, 'slate', 2.4, 2.4, 5, 4, 9, 3, True, INK, 1); d = p.part(box(x - 5, y + 38, 10, 13) | oval(x, y + 38, 5, 5), C['beam'][3]); p.put(edge(d, 1, 0), C['beam'][1])
    f = p.part(box(x, y - 16, 1, 14), C['beam'][2]); p.part(poly((x + 1, y - 16), (x + 14, y - 14), (x + 9, y - 11), (x + 14, y - 8), (x + 1, y - 9)), C['roof'][1])
    cx, cy, rx, ry = SQUARE; s = oval(cx, cy + 8, rx + 16, ry + 16) | box(cx - rx, cy + 8, rx * 2, 60); s = {q for q in s if q[1] > y + 50}; p.put(s, C['stone'][3])
    p.tone(s, C['stone'], lambda a, b: 2.2 + math.hypot((a - cx) / rx, (b - cy) / ry) * .8, 1.1, (9, 2), 4); p.runs(s, 4)
    b = p.part(oval(cx + 1, cy + 3, 11, 4.4), C['stone'][1]); p.put(oval(cx + 1, cy + 2, 8.6, 2.8), C['pane'][1]); p.part(poly((cx - 2, cy + 3), (cx - 1, cy - 3), (cx + 3, cy - 3), (cx + 4, cy + 3)), C['stone'][2]); p.part(oval(cx + 1, cy - 4, 5, 2), C['stone'][0])   # the fountain
    houses(p, NEAR); return p
def houses(p, them):
    for i, (x, y, w, d, k, steep) in enumerate(them):
        gable(p, C, x, y, w, int(w * steep), 270, d, -3, k, 2.4, 3, 5, 4 if w < 20 else 5, i + 3, 2, w > 19, INK, 1); v = w > 19; a, b = x - 3, y + int(w * steep) - (6 if v else 7)
        p.put(box(a - 1, b - 1, 8, 9), C['beam'][1]); p.put(box(a, b, 6, 7), C['pane'][3]); p.put(box(a + 3, b, 1, 7), C['beam'][2])
        if v:
            for a in (x - w + 6, x + w - 11): b = y + int(w * steep) + 7; p.put(box(a - 1, b - 1, 7, 9), C['beam'][1]); p.put(box(a, b, 5, 7), C['pane'][3])
def panes():
    """Every window there, and where its light begins."""
    out = [(x - 1, y + 7, 3, 4) for x, y, _ in FAR] + [(x - 3, y + int(w * s) - (6 if w > 19 else 7), 6, 7) for x, y, w, _, _, s in MID + NEAR]
    return out + [(a, y + int(w * s) + 7, 5, 7) for x, y, w, _, _, s in NEAR for a in (x - w + 6, x + w - 11)] + [(HALL[0] - 4, HALL[1] + 36, 8, 15), (HALL[0] - 15, HALL[1] + 34, 5, 7), (HALL[0] + 10, HALL[1] + 34, 5, 7)]
def windows(base, k):
    """The village comes in and lights its lamps, a few more windows at each frame."""
    spots = panes(); seen = [i for i in sorted(range(len(spots)), key=lambda i: rnd(i, 3, 5)) if base.px.get((spots[i][0] + 1, spots[i][1] + 1)) in (C['far'][5], C['pane'][3], C['beam'][3])]; out = []
    for f in range(k):
        p = copy(base)
        for i in seen[:3 + round((len(seen) - 3) * f / (k - 1))]:
            x, y, w, h = spots[i]; spill(p, x + w / 2, y + h / 2, 7 if w < 5 else 11, 'ff9c50', box(x, y, w, h)); p.put(box(x, y, w, h), GLOW[2]); p.put(box(x, y + h - 2, w, 2), GLOW[3])
            if w > 3: p.put(box(x + w // 2, y, 1, h), 'c4683c')
        out.append(only(base, p, 0, 124, W, 100))
    return sheet(out)
FOLK = [(306, 206, 0), (312, 201, 1), (318, 212, 2), (324, 196, 3), (338, 197, 0), (343, 211, 2), (346, 202, 1), (352, 207, 3)]
ONE = '.hhh.\n.hss.\n.sss.\ndcccl\ndcccl\ndcccl\n.dcc.\n.k.k.'
def five(base, k=6):
    """On the square, one after the other: what went out up there comes on down here. And who came out to see."""
    out = []; glass = set().union(*(box(*w) for w in panes())); cloth = ('b85a5c', '6c78b0', 'c89058', '7c9a70')
    for f in range(k):
        p = copy(base)
        for i, (x, y) in enumerate(FIVE[:f]): spill(p, x + 1, y - 5, 19, 'ffb060', glass, 6)
        for i, (x, y, c) in enumerate(FOLK):
            p.stamp(x, y - 8, ONE, dict(h=('5a3a44', 'd8a878', 'e8dcd8', '8a4438')[(i + c) % 4], s='f0bc98' if i % 3 else 'a86a58', c=cloth[c], d=mix(cloth[c], '2e2036', .4), l=mix(cloth[c], 'ffd0a0', .6 if f else .1), k=C['beam'][3]))
            if i in (1, 4, 6): p.put({(x + 5, y - 6), (x + 6, y - 8), (x + 6, y - 7)}, cloth[c]); p.put({(x + 6, y - 9)}, 'f0bc98')   # these wave
        for i, (x, y) in enumerate(FIVE):
            p.put(box(x, y - 6, 2, 7), C['iron'][3]); p.part(box(x - 1, y - 10, 4, 5), GLOW[1] if i < f else C['pane'][3], C['iron'][3])
            if i < f: p.put(box(x, y - 9, 2, 3), GLOW[0])
        out.append(only(base, p, 268, 160, 122, 60))
    return sheet(out)

# ---------------------------------------------------------------- him
def web(p, S, E, Wr, tips, root, cols, seed=0, dim=0):
    """The skin of a wing, finger to finger, the light coming through it, then its bones."""
    pts = [*tips, root]
    for i, (a, b) in enumerate(zip(pts, pts[1:])):
        o = Wr; mx, my = (a[0] + b[0]) / 2, (a[1] + b[1]) / 2; sag = .24 if i < len(pts) - 2 else .16; mid = (mx + (o[0] - mx) * sag, my + (o[1] - my) * sag); q = lambda u, v, t: ((u[0] * t + v[0] * (1 - t)) + (mid[0] - mx) * .78, (u[1] * t + v[1] * (1 - t)) + (mid[1] - my) * .78)
        shape = [(*o, 1), (*a, 1), q(a, b, .75), mid, q(a, b, .25), (*b, 1)] + ([(*S, 1), (*E, 1)] if i == len(pts) - 2 else []); m = fill(shape); p.put(near(m), INK)
        A, B = math.atan2(a[1] - o[1], a[0] - o[0]), math.atan2(b[1] - o[1], b[0] - o[0])
        for x, y in m:
            r = math.hypot(x - o[0], y - o[1]); t = math.atan2(y - o[1], x - o[0]); da, db = (abs((t - v + math.pi) % (2 * math.pi) - math.pi) for v in (A, B)); u = da / max(.001, da + db); e = math.hypot(mid[0] - o[0], mid[1] - o[1]) * (1 + .3 * (2 * u - 1) ** 2)
            p.put({(x, y)}, cols[max(0, min(7, math.floor(5.9 + dim - 4.3 * min(1, r / e) ** 1.9 - 1.1 * math.sin(u * math.pi) + 1.2 * (abs(u - .36) < .04 and r > e * .3) + (noise(r / 12, u * 5, seed + i) - .5) * 1.5)))])
        p.tidy(m); p.calm(m, 1)
    for a in tips:
        c = ((Wr[0] + a[0]) / 2 + 1, (Wr[1] + a[1]) / 2 - 3); b = level(brush([Wr, c, a], 4.6, 3.6, 2.4)); p.put(shift(b, 0, 1) | shift(b, 0, 2), RED[7], set(p.px)); p.put(near(b) - set(p.px), INK); p.put(b, RED[4 + dim // 2]); p.put({q for q in edge(b, 0, -1) if (q[0], q[1] + 1) in b}, RED[2 + dim // 2])
    round_(p, tube([S, ((S[0] + E[0]) / 2 - 2, (S[1] + E[1]) / 2), E], 13, 11, 8), RED[1 + dim // 2:], GLEAM, 3.6, .8); round_(p, tube([E, ((E[0] + Wr[0]) / 2 - 1, (E[1] + Wr[1]) / 2 - 1), Wr], 8.6, 7, 5.4), RED[1 + dim // 2:], GLEAM, 3.6, .8)
    round_(p, tube([Wr, (Wr[0] + 5, Wr[1] - 5), (Wr[0] + 5, Wr[1] - 10)], 4, 3, 1), HORN, GLEAM, 3, .4)
def head(p, x, y):
    """In profile, looking right: his mouth shut, his eye half so. He has had his supper."""
    T = lambda *q: [(x + a, y + b, *r) for a, b, *r in q]
    round_(p, tube(T((13, -13), (3, -27), (-12, -35), (-28, -36)), 7, 6, 4, 1), HORN[2:], GLEAM, 2.6, .5)
    for a, b, c in (((2, -4), (-9, -8), (-19, -6)), ((2, 3), (-9, 4), (-19, 9)), ((5, 10), (-3, 16), (-11, 22))): f = fill(T((a[0], a[1] - 4), (b[0], b[1] - 3), (*c, 1), (b[0] + 2, b[1] + 3), (a[0], a[1] + 4))); p.part(f, RED[5]); p.put(edge(f, 0, 1), RED[2])
    j = fill(T((6, 9), (22, 11), (38, 9), (53, 7), (54, 10), (45, 14), (27, 17), (9, 15))); p.part(j, RED[4]); p.put({q for q in j if q[1] > y + 13}, RED[2]); p.put(edge(j, 0, 1), RED[0])
    u = fill(T((-3, 2), (0, -8), (8, -14), (18, -15), (26, -11), (36, -9), (46, -11), (54, -8), (58, -2), (56, 5), (45, 7), (31, 9), (17, 13), (3, 11))); p.part(u, RED[4])
    for a, b in u: X, Y = a - x, b - y; low = 13 - max(0, X - 14) * .16; p.px[a, b] = RED[max(1, min(7, math.floor(6.4 - 4.9 * max(0, min(1, (Y + 15) / (low + 15))) ** 1.5 - X * .012 + (noise(a / 7, b / 3, 2) - .5) * 1.0)))]
    p.tidy(u); ck = oval(x + 7, y + 3, 9.6, 9) & u; p.put(near(ck) & u, RED[6])
    for a, b in ck: X, Y = (a + .5 - x - 7) / 9.6, (b + .5 - y - 3) / 9; z = math.sqrt(max(0, 1 - X * X - Y * Y)); p.px[a, b] = RED[max(1, min(7, math.floor(1.2 + (1 - (X * .5 + Y * .56 + z * .6)) * 3.8)))]
    p.tidy(ck); p.put(stroke(T((57, 5), (45, 8), (32, 10), (22, 13), (16, 10))), INK, u | j); p.put(shift(stroke(T((55, 3), (45, 5), (33, 7))), 0, 1) & u, RED[1])
    for a, h in ((50, 3), (41, 4)): t = poly(*T((a - 1.6, 7), (a + 1.8, 7), (a, 7 + h))); p.part(t, HORN[0], RED[7])
    n = oval(x + 51, y - 5, 5, 3.6) & u; p.put(n, RED[3]); p.put(edge(n, 0, -1), RED[1]); p.put(box(x + 51, y - 5, 3, 2), RED[8])
    e = fill(T((17, -5, 1), (21, -8), (27, -7), (31, -3, 1), (25, -1), (20, -2))); p.part(e, 'ffc64a', RED[8]); p.put({q for q in e if q[1] > y - 4}, 'fff0a0'); p.put(box(x + 25, y - 7, 2, 6) & e, '1c0c20'); p.put({q for q in e if q[1] < y - 5}, RED[3])
    b = tube(T((9, -13), (18, -14), (27, -10), (34, -5)), 5, 7, 5, 2); p.part(set(b), RED[4], RED[8]); p.put(edge(set(b), 0, -1), RED[1]); p.put(shift(edge(set(b), 0, -1), 0, 1) & set(b), RED[3])
    h = tube(T((6, -11), (-7, -23), (-25, -28), (-43, -24)), 10, 8, 5, 1.2); m = round_(p, h, HORN, GLEAM, 3.2, .4)
    for q, v in h.items():
        if v[0] < .84 and (v[0] * 8 + .3 * (v[1] ** 2 + v[2] ** 2)) % 1 < .17: p.px[q] = HORN[min(5, HORN.index(p.px[q]) + 1)] if p.px[q] in HORN else p.px[q]
    p.stamp(x - 31, y - 41, BIRD, dict(k=INK, y='ffd45c', o='f0963c', w='fff6d0', e='2e2036', b='e8743c')); return u | j | m
BIRD = '''
...kkkk...
..kyyyyk..
.kyyyyeyk.
kkyyyyyybb
koyyyyyyk.
.koowyyk..
..kkkkk...
...k.k....
'''
DW, DH = 372, 188
def dragon(f, k=8):
    """Going home, not in any hurry: a beat of the great wings, and a long glide."""
    p = Pic(DW, DH); t = f / k * 2 * math.pi; up = lambda late: .8 + .2 * math.cos(t - late); by = 1.8 * math.sin(t - .3); o = lambda x, y: turn([(x - 190, y - 100)], 5, (200, 128 + by))[0]
    def wing_(S, E, Wr, tips, root, cols, seed, dim, late=0):
        g = lambda q, l: o(q[0] + (1 - up(l)) * 18, S[1] + (q[1] - S[1]) * up(l)); web(p, o(*S), g(E, late), g(Wr, late + .25), [g(q, late + .55 + .1 * i) for i, q in enumerate(tips)], o(*root), cols, seed, dim)
    wing_((226, 84), (220, 56), (264, 22), [(214, 2), (172, 8), (140, 34), (164, 74)], (184, 98), SKIN, 5, 2, .15)
    way = lambda x, y, l: o(x, y + 5 * math.sin(t - l)); tail = tube([o(150, 104), way(118, 113, .6), way(86, 107, 1.1), way(58, 114, 1.7), way(34, 104, 2.3)], 30, 21, 13, 7, 3); round_(p, tail, RED[1:], GLEAM, 3.9, .9)
    x, y = way(32, 104, 2.4); s = fill([(x + 8, y - 2), (x - 2, y - 12), (x - 22, y - 13, 1), (x - 14, y), (x - 20, y + 13, 1), (x, y + 10)]); p.part(s, RED[4]); p.put({q for q in s if q[1] > y + 3}, RED[3]); p.put(edge(s, 0, 1), RED[1]); p.put({q for q in s if (q[0], q[1] - 3) not in s}, RED[5]); [p.put(stroke([(x + 5, y), (x - 8, y + d * .6), (x - 18, y + d)]), RED[6], s) for d in (-8, 0, 8)]
    for a, b in (((206, 116), (188, 128)), ((160, 116), (134, 128))): x, y = o(*b); round_(p, tube([o(*a), o((a[0] + b[0]) / 2 + 4, b[1] - 1), (x, y)], 13, 9, 6), RED[3:], GLEAM, 3.4, .8)   # the far legs
    bod = tube([o(140, 101), o(168, 104), o(200, 104), o(228, 95)], 30, 42, 47, 40); m = round_(p, bod, RED[1:], GLEAM, 4.2, .9); neck = tube([o(214, 98), o(244, 92), o(264, 76), o(286, 70)], 40, 31, 24, 21); spine(p, [bod, neck], m); m |= round_(p, neck, RED[1:], GLEAM, 4.2, .9)
    for v_, a, n in ((bod, .1, 13), (neck, .0, 11)):  # his belly has the lamps on it
        for q, v in v_.items():
            if v[2] * .86 + v[1] * .2 > .42 and v[0] > a and q in m: r = (v[0] * n + abs(v[1]) * .4) % 1; p.px[q] = GOLD[max(0, min(5, math.floor(1.1 + (1 - v[2]) * 3.2 + (1.4 if r < .2 else 0))))]
    scales(p, m | set(tail))
    for a, b, c, w in (((218, 104), (204, 124), (224, 131), (16, 11, 8)), ((154, 106), (126, 122), (102, 124), (22, 14, 8))):  # the near ones, tucked up
        round_(p, tube([o(*a), o(*b), o(*c)], *w), RED[1:], GLEAM, 3.8, .7); x, y = o(*c); s = 1 if c[0] > b[0] else -1
        for d in (-3, 1, 5): round_(p, tube([(x, y + d * .7), (x + s * 6, y + d), (x + s * 11, y + d + 3)], 4, 3.4, 1), HORN, GLEAM, 3, .3)
    head(p, *map(round, o(284, 70)))
    wing_((206, 88), (186, 58), (216, 18), [(148, 2), (90, 8), (52, 38), (84, 82)], (148, 98), SKIN, 1, 0); return p
def spine(p, tubes, m):
    """The spikes down his neck and his back."""
    for t_, n in zip(tubes, (6, 7)):
        for i in range(n):
            q = min(((a, v) for a, v in t_.items() if abs(v[0] - (i + .5) / n) < .03), key=lambda a: a[1][2], default=None)
            if q: (x, y), v = q; h = 9 if n == 6 else 7; s = poly((x - 5, y + 4), (x - 7, y - h), (x + 5, y + 4)); p.put(near(s), INK, near(s) - m); p.put(s, RED[5]); p.put(edge(s, 1, 0), RED[2])
def scales(p, on):
    """Rounded, only where the light turns."""
    for q in on:
        c = p.px.get(q)
        if c in (RED[3], RED[4], RED[5]): r = q[1] // 4; u, v = (q[0] + (r % 2) * 3) % 6, q[1] % 4; p.px[q] = RED[RED.index(c) + 1] if u in ((0,), (1, 5), (2, 4), (3,))[v] else c

# ---------------------------------------------------------------- our roof, and who is on it
RIDGE = 188
def roof():
    p = Pic(); m = poly((-20, RIDGE), (226, RIDGE), (262, 270), (-20, 270)); p.part(m, C['roof'][3]); tiles(p, m, (226, RIDGE), (-1, 0), (0, 1), 12, 9, C['roof'], 2.5, 12, 1.5, lambda s, t: t * .02 + max(0, s - 90) * .004)
    new = {(x, y) for x, y in m if RIDGE + 9 <= y < RIDGE + 45 and 44 < x - ((y - RIDGE) // 9 % 2) * 6 < 104 - (y - RIDGE) // 9 * 8}                       # mended: tiles that have not seen a winter
    p.px.update({q: C['roof'][max(1, C['roof'].index(p.px[q]) - 1)] for q in new if p.px[q] in C['roof']})
    for i in range(22): x = 222 - i * 12; b = p.part(fill([(x - 12, RIDGE + 2.4), (x - 11, RIDGE - 3), (x - 5.4, RIDGE - 5), (x, RIDGE - 3), (x + 1, RIDGE + 2.4)]), C['roof'][2]); p.put(edge(b, 0, -1), C['roof'][0]); p.put({q for q in b if q[1] > RIDGE}, C['roof'][4])
    e = p.part(brush([(226, RIDGE), (262, 270)], 3, 3, 3), C['beam'][2]); p.put(edge(e, 1, 0), C['roof'][0])
    chimney(p, C, 30, 150, 20, 40, 2); return p
def courier():
    """From behind, sitting on the ridge: hood, short cape, the bag with a letter in it. The last of the day is on the right."""
    p = Pic(96, 96); x, y = 48, 84; A = lambda *pts: [(x + a, y + b, *e) for a, b, *e in pts]
    def cloth(m, base=2, cut=(.34, .72)):
        p.part(m, COAT[base]); xs = [q[0] for q in m]; lo, hi = min(xs), max(xs) + 1
        for q in m: u = (q[0] + .5 - lo) / (hi - lo) + (noise(q[0] / 4, q[1] / 9, 3) - .5) * .16; p.px[q] = COAT[base + 1 if u < cut[0] else base if u < cut[1] else base - 1]
        p.tidy(m); p.put(edge(m, 1, 0), COAT[0]); p.put(edge(m, -1, 0), COAT[min(5, base + 2)]); return m
    s = cloth(fill(A((-13, -30, 1), (-18, -10), (-25, 2), (-22, 5), (-10, 3), (0, 5), (12, 3), (24, 6), (28, 2), (20, -10), (14, -30, 1))))        # the coat, spread on the tiles
    for pts, c in (([(-6, -22), (-11, -8), (-15, 3)], 4), ([(1, -22), (1, -8), (0, 4)], 4), ([(8, -22), (14, -8), (18, 3)], 3), ([(-2, -20), (-5, -8), (-7, 3)], 3)): p.put(stroke(A(*pts)), COAT[c], s)
    for a, b, d in ((-20, -13, 11), (-27, -13, -8)):   # two for tomorrow
        at_ = (x + a, y + b); e = p.part(poly(*turn([(-7, -5), (7, -5), (7, 7), (-7, 7)], d, at_)), 'f4dcc4'); p.put(stroke(turn([(-7, -5, 1), (0, 1, 1), (7, -5, 1)], d, at_)), 'c89c94', e); p.put(edge(e, 1, 0) | edge(e, 0, -1), 'fff6e0'); q = turn([(0, 1)], d, at_)[0]; p.put(box(round(q[0]) - 1, round(q[1]) - 1, 2, 2), 'c83c3c', e)
    g = p.part(fill(A((-33, -8, 1), (-16, -9, 1), (-14, 2), (-16, 6), (-32, 6), (-35, 2))), LEATHER[2]); p.put({q for q in g if q[0] > x - 20}, LEATHER[1]); p.put(edge(g, 1, 0) | edge(g, 0, -1), LEATHER[0]); p.put(stroke(A((-34, -3), (-25, 1), (-15, -3))), LEATHER[4], g); p.put(box(x - 26, y - 1, 3, 3), 'ffd070')
    a = cloth(fill(A((-12, -38), (-18, -28), (-20, -14), (-17, -5), (-12, -6), (-12, -18), (-8, -30))), 3); a = cloth(fill(A((11, -38), (18, -30), (24, -18), (33, -10), (36, -7), (32, -3), (24, -7), (16, -16), (9, -28))), 2)   # one hand on the roof, one arm round the cat
    h = p.part(oval(x + 35, y - 5, 3.4, 3), 'd89a7c'); p.put(edge(h, 1, 0) | edge(h, 0, -1), 'ffd4a8')
    cape = cloth(fill(A((-12, -46), (-19, -34), (-19, -27), (-10, -23), (0, -21.6), (10, -23), (20, -28), (19, -35), (12, -46), (0, -50)))); p.put(stroke(A((-6, -40), (-8, -25))) | stroke(A((5, -40), (7, -24))), COAT[4], cape)
    st = brush(A((11, -44), (0, -33), (-14, -22)), 2.6, 2.6, 2.6) & cape; p.put(st, LEATHER[2]); p.put(edge(st, 1, 0) & cape, LEATHER[1])
    n = p.part(fill(A((-12, -48), (-10, -42), (0, -39.4), (11, -42), (13, -48), (8, -52), (-8, -52))), SCARF[2]); p.put({q for q in n if q[0] > x + 2}, SCARF[1]); p.put(edge(n, 1, 0) | {q for q in edge(n, 0, -1) if q[0] > x}, SCARF[0]); p.put(stroke(A((-10, -45), (0, -42.4), (11, -45.4))), SCARF[3], n); p.put(edge(n, 0, 1), SCARF[3])
    d = cloth(fill(A((-10, -49), (-13, -57), (-11, -66), (-5, -72), (2, -74), (9, -71), (13, -64), (13, -55), (10, -48), (0, -45)))); p.put(stroke(A((2, -73), (0, -64), (1, -54), (0, -46))), COAT[4], d); p.put(stroke(A((-7, -50), (-1, -47.4), (7, -49.6))), COAT[4], d); p.put({q for q in edge(d, 0, -1) if q[0] > x - 2}, COAT[0]); return p
def scarf(f, k=8):
    """Its two ends, all of the evening wind in them."""
    p = Pic(80, 44); t = f / k * 2 * math.pi
    for y0, long, w, rise, late, dark in ((27, 42, 7, -5, 1.9, 1), (22, 62, 9, 3, 0, 0)):
        cols = {}
        for i in range(long): s = i / long; a = s * 6.6 - t - late; y = y0 - rise * s ** 1.3 * 2 + (1 + 5.4 * s) * math.sin(a) * min(1, s * 4); wide = w * (.8 + .3 * math.sin(min(1, s * 1.4) * math.pi * .6)); cols[77 - i] = (round(y - wide / 2) + max(0, 6 - i), round(y + wide / 2), math.cos(a), s)
        m = {(x, y) for x, (a, b, *_) in cols.items() for y in range(a, b)}; end = min(cols); a, b = cols[end][:2]; m |= {(end - 1 - i, y) for y in range(a, b, 3) for i in range(3)} | {(end - 1 - i, y + 1) for y in range(a, b - 1, 3) for i in range(3)}; p.put({q for q in near(m) if q[0] < 78}, INK); p.put(m, SCARF[1 + dark])
        for x, (a, b, c, s) in cols.items():
            for y in range(a, b): j, l = y - a, b - 1 - y; p.px[x, y] = SCARF[min(4, (0 if j < 2 and c > .1 else 1 if l > 2 else 2) + (0 if c > -.2 else 1) + dark)]
        p.tidy(m)
    return p
SEAT = (124, RIDGE)
if __name__ == '__main__':
    out = HERE + '/8/'; os.makedirs(out, exist_ok=True); V = village(); R = roof(); c = courier(); R.lay(c, SEAT[0] - 48, SEAT[1] - 84 - 3); L = [sky(), far(), V, R]; D = (.04, .12, .4, 1); S = []
    def add(name, sh, frames, at, over, **k): save(sh, out + name + '.png'); S.append({'file': name + '.png', 'frames': frames, 'at': list(at), 'depth': k.pop('depth', D[over]), 'over': over, **k})
    x, y = 146, 112; lamp = []                                                     # the one more, up on the mountain
    for r in (13, 11): q = copy(L[1]); spill(q, x, y, r, 'ffb060'); q.put(box(x - 1, y - 1, 2, 3), GLOW[0]); lamp.append(only(L[1], q, x - 14, y - 14, 28, 28))
    add('sixth', sheet(lamp), 2, (x - 14, y - 14), 1, on=7.2, fps=5, loop=True, only='stay')
    add('dragon', sheet([dragon(i) for i in range(8)]), 8, (88, -12), 1, depth=.3, beat=[1.5, .17, .17, .17, .17, .17, .17, .17], path=[[-6, -26, 0], [108, -28, 7.4], [130, -25, 11]])
    add('windows', windows(V, 8), 8, (0, 124), 2, on=.5, beat=[1.1, 1.1, 1.1, 1.1, 1.1, 1.1, 1.1, 9]); add('five', five(V), 6, (268, 160), 2, on=0, beat=[1.2, 1.2, 1.2, 1.2, 1.2, 9])
    grey = 'e8b0ac b888ac 8c70a2 6c5c98 544c88 443f7a'.split(); add('smoke', smoke(40, 70, 8, grey, 1, -14, 5.6), 8, (24, 76), 3, fps=5); add('smoke_far', smoke(26, 42, 8, grey, 4, -9, 3.2), 8, (450, 96), 2, fps=5)
    add('scarf', sheet([scarf(i) for i in range(8)]), 8, (SEAT[0] - 86, SEAT[1] - 75), 3, fps=8); add('cat', sheet([cat(i / 8) for i in range(8)] + [cat(0, -1)]), 9, (SEAT[0] + 30, SEAT[1] - 34), 3, beat=[.5, .16, .2, .16, .3, .16, .2, .16, 1.4])
    leave(8, list(zip(L, D)), {'camera': [[2, 24, 0], [6, 22, 1.2], [50, 6, 10]], 'sheets': S, 'lights': []})
