"""Picture 2: on top of the mountain a dragon sleeps on a chain. `python3 summit.py` paints it into 2/."""
from fafnyr import *
NIGHT = '0a0e2c 0c1335 101a40 14214c 1a2959 203466 283f72 324c7f 3c5a8a 4d6f95'.split()
CLOUD = 'dce9f4 a9c0dd 7892ba 506b9a 385080 293b6c 1f2e5a'.split()
ROCK = '8b93b8 5f6595 46487a 343361 27264c 1c1a3a 131229'.split()
SNOW = 'e4eef8 b7cbe5 8ba6cf 6480b3 465f95'.split()
IRON = 'b9c3d8 7f89a8 565d7d 3b3f5c 282842 1a1730'.split()

def sky(l):
    """The night, a step lighter towards the ground, and the river of stars across it."""
    m = box(0, 0, W, 210); l.tone(m, NIGHT[::-1], lambda x, y: 8.2 - y / 205 * 6.4, .9, (46, 3), 5)
    way = lambda x, y: abs(y - (118 - (x - 150) * .36)) / (15 + 9 * noise(x / 40, 3, 6)) + (noise(x / 13, y / 5, 7) - .5) * 1.1  # 0 at its middle, 1 at its bank
    for x, y in m:
        v = way(x, y); i = NIGHT.index(l.px[x, y])
        if v < 1 and y < 150: l.px[x, y] = NIGHT[min(8, i + (2 if v < .42 else 1))]
    l.runs(m, 4); l.tidy(m)
    for i in range(420):
        x, y = int(rnd(i, 1, 9) * W), int(rnd(i, 2, 9) ** 1.2 * 160); k = rnd(i, 3, 9)
        if i < 230 or way(x, y) < .9: l.put({(x, y)}, NIGHT[8] if k < .5 else 'a9c0dd' if k < .88 else 'f4f6ea')
    for x, y in ((40, 26), (118, 14), (204, 30), (352, 22), (424, 40), (392, 78), (448, 96), (330, 66), (76, 58)): l.put(near({(x, y)}), '6d8fc0'); l.put({(x, y)}, 'fdfbee')
def moon(l, cx, cy, r):
    for k, c in ((13, 5), (8, 6), (4, 7)): l.put({q for q in oval(cx, cy, r + k, r + k) if NIGHT.index(l.px.get(q, NIGHT[9]) if l.px.get(q) in NIGHT else NIGHT[9]) < c or q in oval(cx, cy, r + k, r + k)}, NIGHT[c])
    d = l.put(oval(cx, cy, r, r), 'fdfbee')
    for x, y, a, b in ((-10, -9, 8, 5), (-3, -13, 6, 4), (8, 5, 9, 6), (2, 9, 6, 4), (-9, 12, 6, 4), (13, -11, 4, 3), (-18, 3, 3, 4)): l.put(oval(cx + x, cy + y, a, b) & d, 'dfe6de')
    for x, y, a, b in ((9, 6, 5, 3), (-9, -8, 4, 2)): l.put(oval(cx + x, cy + y, a, b) & d, 'c6d4d8')
    l.put(d - shift(d, -2, -3), 'dfe6de'); l.put(d - shift(d, -1, -1), 'c6d4d8')
def beyond(l):
    """Far below: other mountains, and the sea of clouds the summit stands in."""
    m = under([(300, 152, 1), (322, 139, 1), (334, 145, 1), (352, 126, 1), (366, 138, 1), (376, 133, 1), (398, 109, 1), (414, 127, 1), (424, 123, 1), (438, 136, 1), (452, 128, 1), (470, 142, 1), (490, 136, 1)], 300)
    ridge = heights([(300, 152, 1), (322, 139, 1), (334, 145, 1), (352, 126, 1), (366, 138, 1), (376, 133, 1), (398, 109, 1), (414, 127, 1), (424, 123, 1), (438, 136, 1), (452, 128, 1), (470, 142, 1), (490, 136, 1)])
    def f(x, y): d = ridge.get(x + 2, 140) - ridge.get(x - 2, 140); z = noise(x / 6 + (y - 120) / 14, y / 11, 4); return 2.6 + (1.5 if d > 0 else -.9) + (z - .5) * 3.4 + (y - 128) / 26
    l.tone(m, ['8ea6d0', '6480b3', '506b9a', '3e5688', '324c7f', '283f72'], f); l.runs(m, 2); l.tidy(m)
    for y0, s, a in ((150, 3, 5), (160, 8, 7), (173, 12, 9)):
        top = lambda x: y0 + math.sin(x / 23 + s) * 3 - abs(math.sin(x / 13 + s * 2)) * a + noise(x / 7, s, 3) * 3
        c = {(x, y) for x in range(W) for y in range(round(top(x)), 214)}; l.tone(c, CLOUD, lambda x, y: (y - top(x)) / 4.5 + (.2 if y - top(x) > 1.2 else 0), .9, (13, 3), s); l.runs(c, 3); l.tidy(c)

SPINE = [(16, 150), (40, 104), (84, 72), (140, 58), (186, 62), (226, 80), (258, 110), (292, 146)]
def spikes(l):
    """The plates along his back, the moon on each."""
    path = curve(SPINE, False, 40); d = 0; last = path[0]; n = 0
    for i, q in enumerate(path[1:-1], 1):
        d += math.hypot(q[0] - last[0], q[1] - last[1]); last = q
        if d < 15: continue
        d = 0; n += 1; a = path[i + 1]; k = math.hypot(a[0] - q[0], a[1] - q[1]); tx, ty = (a[0] - q[0]) / k, (a[1] - q[1]) / k; h = 11 + 5 * math.sin(i / len(path) * 3.1) - (3 if n % 2 else 0)
        s = fill([(q[0] - tx * 8, q[1] - ty * 8 + 3, 1), (q[0] - tx * 5 + ty * h * .55, q[1] - ty * 5 - tx * h * .55), (q[0] - tx * 7 + ty * h, q[1] - ty * 7 - tx * h, 1), (q[0] + tx * 3 + ty * h * .4, q[1] + ty * 3 - tx * h * .4), (q[0] + tx * 8, q[1] + ty * 8 + 3, 1)])
        l.ink(s, RED[4]); l.put({p for p in s if (p[0] + 2, p[1]) not in s or (p[0] + 1, p[1] - 2) not in s}, RED[3]); l.put(edge(s, 1, 0) | edge(s, 1, -1), MOON)
def body(l):
    """What breathes: his flank, his belly, his neck."""
    mass = fill([(20, 196, 1), (18, 150), (46, 100), (92, 70), (142, 60), (188, 64), (228, 84), (262, 120), (280, 196, 1)]); l.ink(mass, RED[3])
    b = ball(150, 150, 130, 95, SKY); g = lambda x, y: 1.9 + (1 - b(x, y)) * 5; skin(l, mass, g, .9, 4, (16, 4))
    scales(l, mass, round_(150, 150, 130, 95, 7.5, 10), RED[5], seed=5, much=lambda x, y: 1.15 - abs(g(x, y) - 3.4) * .55)
    belly = fill([(128, 197, 1), (132, 170), (152, 148), (184, 142), (214, 156), (228, 197, 1)]); l.put(near(belly), RED[6]); e = lambda x, y: 1.1 + math.hypot((x - 180) / 48, (y - 186) / 42) * 4.3; l.tone(belly, GOLD, e, .5, (6, 4), 8)
    for x, y in belly:  # his belly's own scales: diamonds, lit from within
        u, v = (x + y * 1.25) / 9.5, (x - y * 1.25) / 9.5
        if min(u - math.floor(u), v - math.floor(v)) < .13: l.px[x, y] = GOLD[min(5, max(2, int(e(x, y)) + 2))]
    neck = tube([(222, 128), (250, 130), (278, 150), (308, 173)], 86, 68, 52, 44); m = set(neck); l.put(near(m) - mass, INK); g = lambda x, y: 1.6 + (1 - lit(neck[x, y], SKY)) * 4.4; l.tone(m, RED, g, .9, (12, 4), 6); l.tidy(m)
    scales(l, m, along(neck, 105, 62), RED[5], seed=6, much=lambda x, y: 1.2 - abs(g(x, y) - 3.4) * .6)
    e = edge(mass | m, 0, -1) | edge(mass | m, 1, -1); l.put({q for q in e if q[1] < 150}, MOON); l.put({(x, y + 1) for x, y in e if y < 150 and (x, y + 1) in mass | m}, RED[1])
    return mass | m
WRIST = (124, 38); TIPS = [(22, 142), (62, 118), (106, 128), (152, 120), (200, 134)]
def wing(l, mass):
    arm = [(232, 112), (192, 78), WRIST]
    m = fill([(*WRIST, 1), (84, 72), (44, 112), (*TIPS[0], 1), (42, 126), (*TIPS[1], 1), (84, 119), (*TIPS[2], 1), (130, 118), (*TIPS[3], 1), (178, 121), (*TIPS[4], 1), (220, 126), (232, 112, 1), (188, 74)]); l.ink(m, WING[1])
    ang = lambda x, y: math.atan2(y - WRIST[1], x - WRIST[0]); cut = [ang(*t) for t in TIPS] + [ang(232, 112)]
    def f(x, y):
        a = ang(x, y); i = next((i for i in range(5) if cut[i] >= a >= cut[i + 1]), 0 if a > cut[0] else 4); u = (cut[i] - a) / (cut[i] - cut[i + 1] or 1); r = math.hypot(x - WRIST[0], y - WRIST[1]) / 100
        fold = abs(u * 3 % 1 - .5) * .8 * min(1, r * 1.3)  # the skin hangs in folds between two fingers
        return 1.1 + 2.7 * math.sin(max(0, min(1, u)) * 3.14) * (.5 + r * .6) + u * .9 - fold - (1.2 if (x, y) not in mass else 0)
    l.tone(m, WING, f, .35, (4, 14), 3); l.tidy(m)
    for i, (a, b) in enumerate(TIPS):
        x, y = WRIST; way = [WRIST, ((x + a) / 2 - 9 + i * 2, (y + b) / 2 - 7), (a, b)]; r = brush(way, 6, 4, 3, 2) & (m | near(m)); l.put(near(r) & m, WING[4]); l.put(r, RED[4]); l.put(stroke([(q[0] + .6, q[1] - .4) for q in way]) & r, RED[2]); l.ink(poly((a - 2, b - 3), (a + 2, b - 3), (a - 1, b + 5)), HORN[2])
    l.put({q for q in edge(m, 0, 1)}, RED[3])
    t = tube(arm, 20, 14, 10); a = set(t); l.ink(a, RED[2]); g = lambda x, y: 1.2 + (1 - lit(t[x, y], SKY)) * 4.6; skin(l, a, g, .6, 9); scales(l, a, along(t, 135, 15, 5, 6), RED[5], seed=9, much=lambda x, y: 1.1 - abs(g(x, y) - 3) * .6)
    k = fill([(WRIST[0] - 5, WRIST[1] + 3, 1), (WRIST[0] - 9, WRIST[1] - 8), (WRIST[0] - 4, WRIST[1] - 17, 1), (WRIST[0] + 1, WRIST[1] - 9), (WRIST[0] + 5, WRIST[1] + 1, 1)]); l.ink(k, HORN[1]); l.put(edge(k, -1, 0), HORN[3]); l.put(edge(k, 1, 0), MOON)
    e = edge(a, 0, -1) | edge(a, 1, -1); e = {q for q in e if (q[0], q[1] - 1) not in m and (q[0] + 1, q[1] - 1) not in m}; l.put(e, MOON); l.put(shift(e, 0, 1) & a, RED[0]); l.put({q for q in edge(m, -1, -1) if q[0] < WRIST[0] - 8 and q[1] < 138}, MOON2)
def claw(l, x, y, n=9, up=0): c = fill([(x - 3, y - 5), (x + n * .6, y - 5 + up), (x + n, y + 1, 1), (x + n * .4, y), (x - 3, y + 1)]); l.ink(c, HORN[2]); l.put(edge(c, 0, -1), HORN[0])
def limbs(l):
    """His haunch, his foot in the iron, his hand under his chin."""
    a = tube([(226, 148), (208, 178), (238, 190), (296, 191)], 36, 26, 16, 15); m = set(a); l.ink(m, RED[2]); g = lambda x, y: 1.8 + (1 - lit(a[x, y], SKY)) * 4; skin(l, m, g, .6, 11); scales(l, m, along(a, 100, 24), RED[5], seed=12, much=lambda x, y: 1.1 - abs(g(x, y) - 3.4) * .6)
    h = fill([(36, 196, 1), (30, 162), (52, 126), (92, 114), (128, 130), (142, 162), (130, 197, 1)]); l.ink(h, RED[2]); b = ball(86, 160, 58, 48, SKY); g = lambda x, y: 1.3 + (1 - b(x, y)) * 5; skin(l, h, g, .9, 7, (12, 4))
    scales(l, h, round_(86, 160, 60, 50, 7, 9), RED[5], seed=7, much=lambda x, y: 1.15 - abs(g(x, y) - 3.2) * .55); l.put({q for q in edge(h, 0, -1) if 60 < q[0] < 122}, RED[0])
    f = tube([(84, 188), (118, 186), (158, 191)], 20, 19, 13); m = set(f); l.ink(m, RED[2]); g = lambda x, y: 1.6 + (1 - lit(f[x, y], SKY)) * 4; skin(l, m, g, .6, 13); l.put({q for q in edge(m, 0, -1) if q[0] > 128}, RED[0])
    for x, y in ((160, 187), (168, 192), (156, 196)): t = oval(x - 2, y - 1, 9, 4.5); l.ink(t, RED[3]); l.put(edge(t, 0, -1), RED[1]); claw(l, x + 7, y + 1, 10)
def hand(l):
    """His cheek is on it."""
    for x, y in ((311, 189), (318, 194), (305, 198)): t = brush([(x - 16, y + 1), (x - 4, y - 2), (x + 6, y)], 9, 9, 8); l.ink(t, RED[3]); l.put({q for q in t if (q[0], q[1] - 3) not in t}, RED[2]); l.put({q for q in t if (q[0], q[1] + 2) not in t}, RED[5]); l.put(edge(t, 0, -1), RED[1]); claw(l, x + 11, y + 2, 11)
def link(l, x, y, deg, flat):
    """A link as thick as a tree: `flat` is seen from above, the other from its side."""
    if flat:
        o = fill(turn([(-15, 0), (-9, -8), (9, -8), (15, 0), (9, 8), (-9, 8)], deg, (x, y))); i = fill(turn([(-8, 0), (-5, -2.4), (5, -2.4), (8, 0), (5, 2.4), (-5, 2.4)], deg, (x, y))); m = o - i; l.put(near(o) | i & near(m), INK)
    else: m = brush(turn([(-13, 0), (0, 0), (13, 0)], deg, (x, y)), 7, 8, 7); l.put(near(m), INK)
    l.put(m, IRON[2]); l.put({q for q in m if (q[0], q[1] + 2) not in m}, IRON[4]); l.put({q for q in m if (q[0], q[1] - 2) not in m}, IRON[1]); l.put(edge(m, 0, -1), MOON); return m
def ledge(l):
    """The rock he has worn smooth, and warm: the snow does not hold near him."""
    top = [(-5, 186), (60, 190), (200, 193), (330, 195), (420, 195), (450, 198), (466, 212), (476, 240), (485, 270)]; m = under(top); l.ink(m, ROCK[3]); hs = heights(top); lip = lambda x: 211 + 5 * noise(x / 23, 1, 5) + (3 if noise(x / 9, 2, 5) > .6 else 0)
    def f(x, y):
        if y < lip(x): return 1.0 + (y - hs.get(x, 190)) / 15 + noise(x / 26, y / 3.2, 8) * 1.6 + (2.2 if y - hs.get(x, 190) < 4 and x < 420 else 0)  # where he lies: worn, and in his shadow
        c = x / 15 + noise(x / 11, y / 26, 21) * 1.7; i = math.floor(c); return 3.0 + (y - lip(x)) / 19 + rnd(i, 3) * 1.5 - (.9 if c - i < .2 else 0) - (1.5 if y < lip(x) + 1.5 else 0)  # broken into columns, each with its lit edge
    l.tone(m, ROCK, f, .4, (12, 3), 2); l.runs(m, 3); l.tidy(m)
    warm = lambda x, y: math.hypot((x - 184) / 74, (y - 196) / 15); near_ = {q for q in m if warm(*q) < 1 and q[1] < lip(q[0])}; l.tone(near_, ['a8503a', '7d3a3c', '5c2c42', '43264a'], lambda x, y: warm(x, y) * 4, .8, (9, 2), 14)
    for a in ([(134, 204), (150, 207), (166, 202), (190, 205), (206, 201), (234, 204)], [(190, 205), (196, 209), (216, 211)], [(246, 207), (262, 203), (290, 206), (300, 204)]): s = stroke(a) & m; l.put(near(s) & m, '5e2436'); l.put(s, 'f28f30'); l.put({q for q in s if noise(q[0] / 5, q[1], 4) > .5}, 'ffc04a')
    for x, y, r in ((338, 203, 5), (349, 205, 3), (392, 202, 4), (74, 208, 5), (420, 206, 6), (430, 208, 3)): t = oval(x, y, r, r * .66); l.ink(t, ROCK[2]); l.put({q for q in t if (q[0], q[1] - 2) not in t}, ROCK[0]); l.put({q for q in t if (q[0], q[1] + 1) not in t}, ROCK[4])
def crag(l):
    m = fill([(-6, 214, 1), (-6, 96, 1), (4, 92), (14, 104), (22, 128), (34, 146), (40, 176), (48, 204), (52, 214, 1)]); l.ink(m, ROCK[4]); l.tone(m, ROCK, lambda x, y: 3.4 - (x - 14) / 13 + abs(noise(x / 9, y / 15, 31) * 5 % 1 - .5) * 2, .6, (4, 8), 22); l.tidy(m); l.put(edge(m, 1, -1), MOON2)
    s = {q for q in m if q[1] < 104 + noise(q[0] / 5, 1, 3) * 16 and q[0] < 22}; l.put(s, SNOW[2]); l.put({q for q in s if (q[0], q[1] - 3) not in s}, SNOW[0])
def chain(l):
    """Fifty years on his ankle."""
    c = fill([(100, 173), (108, 172), (113, 186), (110, 199), (102, 199), (96, 186)]); l.ink(c, IRON[2]); l.put({q for q in c if q[0] > 107}, IRON[3]); l.put({q for q in c if q[1] < 178}, IRON[1]); l.put(edge(c, 0, -1), MOON); l.put(stroke([(103, 174), (100, 186), (105, 198)]), IRON[4], c)
    for x, y in ((106, 178), (107, 186), (107, 194)): l.put(box(x, y, 2, 2), IRON[0])
    r = oval(30, 150, 9, 9) - oval(30, 150, 4.5, 4.5); l.ink(box(20, 146, 9, 8), IRON[3]); l.ink(r, IRON[2]); l.put(edge(r, 0, -1), MOON)
    pts = curve([(31, 160), (44, 184), (68, 199), (98, 193)], False, 30); d = 0; at = []; last = pts[0]
    for q in pts:
        d += math.hypot(q[0] - last[0], q[1] - last[1]); last = q
        if d >= 16.4 or not at: at.append(q); d = 0
    for i, q in enumerate(at):
        a, b = at[max(0, i - 1)], at[min(len(at) - 1, i + 1)]; deg = math.degrees(math.atan2(b[1] - a[1], b[0] - a[0]))
        if i % 2: link(l, *q, deg, False)
    for i, q in enumerate(at):
        a, b = at[max(0, i - 1)], at[min(len(at) - 1, i + 1)]; deg = math.degrees(math.atan2(b[1] - a[1], b[0] - a[0]))
        if not i % 2: link(l, *q, deg, True)
def sign(l):
    """Somebody planted it, long ago, and ran. A bell in a red ring, struck out; he has breathed on it since."""
    l.ink(box(451, 176, 4, 24), '7a5648'); l.put(box(451, 176, 1, 24), 'b08468'); l.put(box(454, 176, 1, 24), '4e3438')
    b = box(440, 157, 26, 20); l.ink(b, 'd8b48a'); l.put({q for q in b if q[1] in (163, 170) and noise(q[0] / 5, q[1], 2) > .3}, 'b08a6c'); l.put(box(440, 175, 26, 2), 'a07a66'); l.put(edge(b, 0, -1), 'f2dcb4')
    l.stamp(446, 159, """
.....rrrrr.....
...rr..k..rr...
..r...kkk...r..
.r....kkk..r.r.
.r...kkkkkr..r.
r....kkkkr....r
r....kkkrk....r
r....kkrkk....r
r...kkrkkkk...r
r...krkkkkk...r
.r..r...k....r.
.rrr...kk...r..
..rr......rr...
....rrrrrr.....
""", {'r': 'c8362e', 'k': '4a2c38'})
    burnt = {q for q in b if q[0] < 441.5 + noise(3, q[1] / 2.2, 5) * 4.5}; l.put(near(burnt) & b, '8a5a48'); l.put(burnt, '3a2430'); l.put({(440, 160), (441, 160), (440, 169)}, 'ROCK'and NIGHT[6]); l.put({(442, 166), (443, 173)}, 'cb5c2c')
    s = brush([(439, 157), (450, 155), (467, 157)], 2, 4, 2); l.put(near(s), INK); l.put(s, SNOW[1]); l.put(edge(s, 0, -1), SNOW[0])
    s = fill([(436, 203, 1), (444, 198), (456, 197), (468, 201), (474, 205, 1)]); l.put(near(s), ROCK[5]); l.put(s, SNOW[2]); l.put({q for q in s if (q[0], q[1] - 2) not in s}, SNOW[0])
    l.stamp(459, 191, """
kkkk...
kbbk...
kbak...
kbakkk.
kbbabak
kkkkkkk
""", {'k': INK, 'b': '8a5a44', 'a': 'c48a5c'})
BIRD = """
....kkkkk......
..kkyyyyokk....
.kyyyyyyyook...
.kykkyyyyyookk.
kkyyyyyooyyoook
kwkyyyoooyyookk
kwwyyyooooyok..
.kwwyyyoooyok..
..kkwwyyyykk...
....kkkkkk.....
.....p..p......
"""
FEATHER = {'k': INK, 'y': 'ffc04a', 'o': 'e0803a', 'w': 'ffe9a8', 'p': 'cb5c2c'}
def bird(up):
    l = Layer(15, 13, (270, 53)); rows = BIRD.strip('\n').split('\n'); rows = rows[:4] + rows[4:5] * (1 + up) + rows[5:]; l.stamp(270, 53 + 1 - up, '\n'.join(rows), FEATHER); return l

def breathe(back, k):
    """His flank, risen by `k` pixels at its highest."""
    out = Layer(); up = lambda x, y: k * max(0, min(1, (194 - y) / 118)) * max(0, math.sin(max(0, min(1, (x - 8) / 262)) * 3.14)) ** .7
    for x in range(8, 270):
        for y in range(24, 197):
            q = (x, y + round(up(x, y)))
            if q in back.px: out.px[x, y] = back.px[q]
    return out
def over(*ls):
    o = Layer()
    for l in ls: o.px.update(l.px)
    return o
def change(a, b, at, w, h):
    """What of `b` is not as in `a`: a frame to lay over it."""
    l = Layer(w, h, at); l.px = {q: c for q, c in b.px.items() if a.px.get(q) != c}; return l
BREATH = [.7, .3, .35, .8, .4, .45]                                       # in, held, out: seconds a frame

def glow(k):
    """The fire he keeps for later: in his nostril, on his lip, on the rock, on the sign."""
    l = Layer(60, 60, (408, 146)); n = fill([(408, 156), (413, 152), (419, 154), (417, 159), (411, 160)]); hot = '5e2436 93392f cb5c2c f28f30 ffc04a ffe88e fff8d8'.split()
    l.tone(n, hot[::-1], lambda x, y: 6.6 - k + math.hypot((x - 412) / 4, (y - 157) / 3) * 1.5)
    if k > 1: l.put(near(n) - {q for q in near(n) if q[1] < 152}, RED[1]); l.put({(421, 154), (421, 155), (422, 157), (407, 161), (410, 162), (413, 163), (416, 162), (419, 160)}, RED[1])
    if k > 2: l.put(near(n), 'f28f30'); l.put({(x, y) for x in range(406, 424) for y in (163, 164) if noise(x / 3, y, 2) > .35}, RED[1]); l.put({(425, 158), (426, 160), (427, 162), (427, 164), (427, 166)}, 'ffb070'); l.put({(x, 197) for x in range(424, 432 + k)}, hot[k - 1]); l.put({(x, 198) for x in range(426, 430 + k)}, hot[k - 2]); l.put({(x, 199) for x in range(429, 434)}, hot[1])
    if k > 3: l.put({(445, y) for y in range(161, 173)}, 'ffc04a'); l.put({(446, y) for y in range(164, 171)}, 'f2a860'); l.put({(451, y) for y in range(179, 196)}, hot[3])
    return l
def smoke(i, n=8):
    """A thread of it, that opens as it climbs."""
    l = Layer(44, 78, (412, 78)); ph = i / n * 6.283; at = lambda s: (420 + 9 * s + math.sin(s * 7.5 - ph) * (1 + 6.5 * s), 151 - 68 * s); k = 90
    for j in range(k):
        s = j / k; x, y = at(s); r = .7 + 2.1 * math.sin(min(1, s * 1.25) * 3.14) ** .8
        if s > .62 and noise(s * 14 - i / n * 14 % 14, 1, 3) < (s - .62) * 2: continue  # it comes apart
        m = oval(x, y, r, r); l.put(m, 'd9cbe0' if s < .35 else 'b3abd0' if s < .62 else '8088ba' if s < .85 else '56649c'); 
    for q, c in list(l.px.items()):
        if (q[0] - 1, q[1]) not in l.px and c in ('d9cbe0', 'b3abd0'): l.px[q] = 'f6eef4' if c == 'd9cbe0' else 'd9cbe0'
    return l

def paint():
    p = Picture('2', [[0, 0, 0], [0, 2, 1.0], [52, 9, 7.6]])
    a = Layer(); sky(a); moon(a, 258, 59, 28); p.layer(a, .04)
    c = Layer(); beyond(c); p.layer(c, .25)
    rock, back, front = Layer(), Layer(), Layer(); ledge(rock); spikes(back); wing(back, body(back)); limbs(front); head(front); hand(front); crag(front); chain(front); sign(front)
    d = over(rock, back, front); n = p.layer(d, .8)
    p.sheet('breath', [change(d, over(rock, back, breathe(back, k), front), (8, 20), 262, 150) for k in (0, 1, 2, 3, 2, 1)], .8, n, beat=BREATH)
    p.sheet('nostril', [glow(k) for k in (1, 0, 0, 0, 2, 4, 5, 4, 3, 2)], .8, n, shine=True, beat=[.4, .3, .5, 1.0, .1, .12, .2, .14, .12, .12])
    p.sheet('smoke', [smoke(i) for i in range(8)], .8, n, fps=5); p.sheet('bird', [bird(0), bird(1)], .8, n, beat=[1.5, 1.5])
    f = Layer(); m = under([(-5, 240), (60, 236), (160, 250), (320, 248), (420, 232), (485, 224)]); f.ink(m, ROCK[6]); f.tone(m, SNOW, lambda x, y: 1.4 + (y - 226) / 8, 1.4, (22, 4), 6); f.runs(m, 4); p.layer(f, 1); p.j['snow'] = {'flakes': 14, 'wind': -5, 'color': 'dce9f4'}; p.done()
if __name__ == '__main__': paint()
