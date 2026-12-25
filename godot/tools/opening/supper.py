"""Picture 4: five lanterns, one hammer and stew for five: four pairs of hands round the pot, and a place in the snow. `python3 supper.py` paints it into 4/."""
from brushes import *
NIGHT = '0a0e2c 0c1335 101a40 14214c 1a2959 203466'.split()
GLOW = 'ffe3a6 f9c07e e0957a b87182 8a5d8c 625189 454a80 323c6e 242e59 1a2348'.split()   # the snow, from the fire out into the night
IRON = 'ffb878 9a7a80 5e5672 403c58 2a2742 1a1830'.split()
BRASS = 'fff0b0 eeb446 b87a34 7a4a38 4c2c38'.split()
WOOD = 'ffd79a d99a5a a4663f 70443c 452a36'.split()
STEW = 'ffe08a f7a840 d8702c a0442c'.split()
FLAME = 'fffdf0 fff0b0 ffd25e ffa63c e8702c'.split()
SKIN = {'maren': 'ffeccf fbcf9f e39a78 b0686a 74405a'.split(), 'morvax': 'ffd494 e09a5c b87446 80443a 4a2632'.split(), 'tam': 'ffe6bc f8bd86 d98562 a4565a 6a3450'.split()}; SKIN['oskar'] = SKIN['tam']
CLOTH = {'coat': 'd89a74 7a5c62 4a3f56 342c47 221d36 181428'.split(), 'strap': 'ffc070 d8803a 9c4f32 64323a'.split(), 'jersey': 'fff3d0 ecd6bc c4a4a4 8f7994 5f5480 423a66'.split(), 'stripe': '8c98cc 5a6cb0 3f5aa0 2f3f7a 232a5a 1c2149'.split(),
         'red': 'ff9a5e e8542f c03430 8c2638 5c1c3a 3c1632'.split(), 'steel': 'fff0cc d8c4b8 a09cb4 74739a 504f78 363659'.split(), 'cuff': 'f2b070 a86c44 7a4c3e 523336 38242f'.split(), 'beard': 'fff0a4 eab04a c07c3c 8a503c 5c3638'.split(),
         'shawl': 'ffe6e8 ccaee4 a184cc 7a62ac 54428a 3a2f68'.split(), 'skirt': 'c890b4 8a5a98 6c4a8c 4c346e 33244f 251a3e'.split(), 'braid': 'ffc078 c87844 8e4f38 5f343a 402437'.split(), 'cream': 'fff6de e8d4c0 bfa4b0 8a7a98 5f5880'.split()}
FIRE = (214, 178)                                                        # where the warmth comes from

def warm(x, y, r=150): return math.hypot((x - FIRE[0]) / r, (y - FIRE[1]) / (r * .8))
def fires(x, y, z=.42):
    """The way to the fire from here, as a light."""
    a, b = FIRE[0] - x, FIRE[1] + 6 - y; q = math.hypot(a, b) or 1; k = math.sqrt(1 - z * z); return a / q * k, b / q * k, z
def drape(x, y, k, lean=.2, seed=0):
    """Folds that hang, `k` pixels apart: a step lighter on a ridge, darker beside it."""
    return (abs(((x + y * lean) / k + noise(y / 34, x / 60, 60 + seed) * 1.6) % 1 - .5) * 2 - .5) * 1.5
def cloth(l, m, cols, f, seed=0, line=INK, fold=(7, 26), j=1.3):
    """Heavy cloth: long folds, lit from the fire."""
    if line: l.put(near(m), line)
    l.tone(m, cols, f, j, fold, seed); l.runs(m, 2); l.tidy(m); return m
def rim(l, m, c, reach=1.0):
    """The game's signature: a bright edge where a thing looks at the fire."""
    for x, y in m:
        a, b, _ = fires(x, y)
        if warm(x, y) < reach and ((x + (1 if a > .45 else -1 if a < -.45 else 0), y) not in m or (x, y + (1 if b > .45 else -1 if b < -.45 else 0)) not in m): l.px[x, y] = c
def limb(l, pts, w, cols, seed=0, dark=0, line=INK, creases=(.30, .42, .50, .57, .86)):
    """A sleeve: round, creased where it bends and at the wrist, its edge bright on the fire's side."""
    t = tube(pts, *w); m = set(t); l.put(near(m), line); mid = pts[len(pts) // 2]; L = fires(*mid[:2])
    l.tone(m, cols, lambda x, y: dark + .5 + (1 - lit(t[x, y], L)) * 3.0 + warm(x, y) * .9 + (.8 if noise(t[x, y][0] * 9, t[x, y][1] * 1.4, seed) > .68 else 0), .3, (5, 3), seed); l.tidy(m)
    path = curve(pts, False, 24); at = {c: i for i, c in enumerate(cols)}
    def on(k, s):
        i = max(1, min(len(path) - 2, round(k * (len(path) - 1)))); (x0, y0), (x1, y1) = path[i - 1], path[i + 1]; q = math.hypot(x1 - x0, y1 - y0) or 1; r = width(k, w) / 2 * s; return path[i][0] - (y1 - y0) / q * r, path[i][1] + (x1 - x0) / q * r
    for i, k in enumerate(creases):  # a fold: a dark line that dies on the round of the arm, a lit one along it
        a, b, d = ((-1, .3, .05), (1, -.2, -.04), (-1, .1, .07), (1, -.4, .05), (-1, 1, 0))[i % 5]; c = stroke([on(k, a), on(k + d * .4 + (.02 if i == 4 else 0), (a + b) / 2), on(k + d, b)]) & m
        for q in shift(c, 0, 1) & m:
            if l.px[q] in at: l.px[q] = cols[max(0, at[l.px[q]] - 1)]
        for q in c:
            if l.px[q] in at: l.px[q] = cols[min(len(cols) - 1, at[l.px[q]] + 2)]
    rim(l, m, cols[0], 1.15); return m
def finger(l, pts, w, skin, L):
    t = tube(pts, *w); m = set(t); l.put(near(m), skin[4]); l.tone(m, skin, lambda x, y: .2 + (1 - lit(t[x, y], L)) * 2.7); l.tidy(m); return m

def bowl(l, x, y, w=20, h=15, cold=False, cols=WOOD):
    """A wooden bowl, its stew; `y` is its rim."""
    b = fill([(x - w, y, 1), (x + w, y, 1), (x + w * .86, y + h * .55), (x + w * .5, y + h), (x - w * .5, y + h), (x - w * .86, y + h * .55)]); L = fires(x, y); e = ball(x, y, w, h * 1.1, L); l.put(near(b), INK)
    l.tone(b, cols, lambda i, j: .4 + (1 - e(i, j)) * 2.6 + (1.2 if cold else 0) + (.8 if (j - y) in (6, 11) else 0)); r = oval(x, y, w, 4); l.put(near(r), INK); l.put(r, cols[1 + cold]); s = oval(x, y + .6, w - 2.4, 2.6)
    l.put(s, STEW[2] if not cold else '6a3a44'); l.put({q for q in s if q[1] >= y + 1}, STEW[1] if not cold else '8a4a48')
    for a, c in ((-8, 0), (3, 1), (9, 0), (-2, 1)): l.put(box(x + a, y + c, 2, 1), STEW[0] if not cold else 'b0807a')
def grip(l, x, y, skin, w=20, big=1.0, side=1, thumb=None):
    """A hand round a bowl held at (x, y): `side` 1 its right, -1 its left. Four fingers across the front, a thumb on the rim."""
    s, g = side, big; L = fires(x, y, .5); L = (L[0], L[1], L[2])
    palm = fill([(x + s * (w - 3), y - 2), (x + s * (w + 7 * g), y - 1), (x + s * (w + 10 * g), y + 8 * g), (x + s * (w + 5 * g), y + 17 * g), (x + s * (w - 6), y + 16 * g)]); l.put(near(palm), INK); e = ball(x + s * w, y + 8, 14 * g, 14 * g, L); l.tone(palm, skin, lambda i, j: .8 + (1 - e(i, j)) * 2.4)
    for i, (reach, drop) in enumerate(((.62, 0), (.50, 0), (.42, 1), (.36, 2))):
        fy = y + 3.2 + i * 4.3 * g; finger(l, [(x + s * (w + 3.5 * g - i * 1.6), fy + drop * .3), (x + s * (w * .78 - i), fy + 1), (x + s * (w * (1 - reach) - i * .8 * g + (1 - g) * 3), fy + .2)], (4.9 * g, 5.0 * g, 4.2 * g), skin, L)
        nx = x + s * (w * (1 - reach) - i * .8 * g + (1 - g) * 3 + 1); l.put({(math.floor(nx), math.floor(fy)), (math.floor(nx), math.floor(fy) - 1)}, skin[0])  # a nail, the fire on it
    t = finger(l, [(x + s * (w + 5 * g), y + 2), (x + s * (w + 1), y - 3), (x + s * (w - 7), y - 2.5)], (5 * g, 5.2 * g, 4.4 * g), SKINW if thumb else skin, L)
    if thumb: l.put({q for q in t if (q[0] + q[1]) % 4 == 0}, 'b2a4bc')
SKINW = 'fff6de e8dccf cdb8bc a28aa4 776b94'.split()
LAMPS = [(71, 208), (146, 202), (291, 203), (374, 205)]                  # the four on the snow; the middle of each foot
HERS = (415, 90)                                                         # and the fifth, on its hook
HOT = 'fff6d0 ffe794 ffcd5c ffae40 ea8632 b95a30'.split()
def glass(x, y): return fill([(x - 8, y - 9, 1), (x - 11, y - 20), (x - 8, y - 31, 1), (x + 8, y - 31, 1), (x + 11, y - 20), (x + 8, y - 9, 1)])
def burner(l, x, y): m = poly((x - 5, y - 9), (x - 4, y - 12), (x - 2, y - 14), (x + 2, y - 14), (x + 4, y - 12), (x + 5, y - 9)); l.ink(m, BRASS[2]); l.put({q for q in m if q[0] < x - 1}, BRASS[1]); return m
def lantern(l, x, y, metal=IRON, alive=True):
    """One of the five, seen close: a storm lantern, a tube on each side, a ring to carry it by."""
    r = brush([(x - 7, y - 41), (x - 8, y - 48), (x, y - 54), (x + 8, y - 48), (x + 7, y - 41)], 2.2, 2.2); l.ink(r, metal[2]); l.put(edge(r, 0, -1), metal[1])
    for s in (-1, 1): t = brush([(x + 11 * s, y - 5), (x + 14 * s, y - 20), (x + 11 * s, y - 34)], 3, 3, 3); l.ink(t, metal[2]); l.put(edge(t, -s, 0), HOT[2] if alive else metal[1]); l.put(edge(t, s, 0), metal[1 if s < 0 else 3])
    g = glass(x, y); l.ink(g, HOT[2])
    if alive: l.tone(g, HOT, lambda i, j: math.hypot(i - x, (j - y + 19) * .8) / 2.7, .3, (3, 3), 6)
    burner(l, x, y); l.put(box(x - 7, y - 28, 1, 9) | {(x - 6, y - 29)}, 'fffdf0' if alive else metal[1])
    for pts in (((-15, 1), (-15, -3), (-12, -5), (-11, -9), (11, -9), (12, -5), (15, -3), (15, 1)), ((-13, -31), (-13, -33), (-7, -38), (-7, -41), (-4, -44), (4, -44), (7, -41), (7, -38), (13, -33), (13, -31))):
        m = poly(*[(x + i, y + j) for i, j in pts]); l.ink(m, metal[2]); l.tone(m, metal, lambda i, j: .4 + abs(i - x + 5) / 6.5, .3, (4, 9), 7)
    l.put(box(x - 11, y - 5, 23, 1) | box(x - 7, y - 38, 15, 1), metal[4]); l.put(box(x - 13, y - 3, 17, 1) | box(x - 10, y - 34, 11, 1), metal[0])
    if alive: l.put(box(x - 10, y - 9, 21, 1) | box(x - 11, y - 31, 23, 1), HOT[1]); l.put({(x + i, y - 40) for i in (-3, 0, 3)}, HOT[3])
def flame(l, x, y, h, lean, cols=FLAME):
    """Its flame, on the wick at (x, y)."""
    if h < 2: l.put({(x, y - 1)}, cols[3]); return
    k = max(2.4, h * .27); a = fill([(x - k, y, 1), (x - k * 1.1 + lean * .2, y - h * .42), (x + lean, y - h, 1), (x + k * 1.1 + lean * .2, y - h * .38), (x + k * .9, y, 1)]); l.put(near(a), cols[1] if h > 5 else cols[3]); l.put(a, cols[0]); l.put({q for q in a if q[1] > y - 2}, cols[2])

def snowfield(l):
    """The hollow they sit in: the fire's light lies on it in rings, broken by every dip."""
    m = under([(-5, 126), (70, 120), (200, 116), (330, 120), (420, 132), (485, 128)]); pools = [(214, 196, 118, 40)] + [(x, y, 46, 17) for x, y in LAMPS]
    def f(x, y): d = min(math.hypot((x - a) / b, (y - c) / e) for a, c, b, e in pools); return .6 + 4.2 * min(d, 2.4) ** .8 + (noise(x / 46, y / 4.5, 8) - .5) * 1.5 + (.7 if y < 150 else 0)
    l.tone(m, GLOW, f, .3, (30, 3), 5); l.runs(m, 6); l.tidy(m); return m
def steps(l):
    """She has gone to look at something. The snow is already filling them."""
    for i, (x, y) in enumerate(((449, 160), (458, 153), (454, 146), (462, 141), (459, 135), (466, 131), (464, 127), (470, 124))):
        k = 1 - i * .085; m = oval(x, y, 5 * k, 2.7 * k); l.put(m, GLOW[9]); l.put({q for q in shift(m, 0, 1) - m if q[0] < x + 3 * k}, GLOW[4 + i // 3])
def pot(l):
    x, y = 214, 138; body = fill([(x - 42, y, 1), (x + 42, y, 1), (x + 47, y + 20), (x + 36, y + 46), (x + 16, y + 57), (x - 16, y + 57), (x - 36, y + 46), (x - 47, y + 20)])
    for a in (-28, 28): l.ink(poly((x + a - 4, y + 44), (x + a + 4, y + 44), (x + a * 1.12 + 2, y + 66), (x + a * 1.12 - 3, y + 66)), IRON[3])
    embers = {q for q in oval(x, y + 65, 40, 7) if noise(q[0] / 3, q[1] / 2, 4) > .3}; l.put(near(embers), '3a1c30'); l.tone(embers, ['fff0b0', 'ffc04a', 'f28f30', 'cb5c2c', '7d3a3c'], lambda i, j: math.hypot((i - x) / 40, (j - y - 65) / 7) * 2.4 + noise(i / 2.4, j / 2, 6) * 2.6 - .4)
    l.ink(body, IRON[3]); e = ball(x, y + 18, 50, 46, (-.55, -.35, .72)); l.tone(body, IRON[1:], lambda i, j: 1.0 + (1 - e(i, j)) * 3.6, .5, (8, 3), 3); l.tidy(body)
    for a, b in ((0, 1), (0, 2), (1, 1), (-1, 1)): l.put({q for q in body if (q[0] + a, q[1] + b) not in body and q[1] > y + 26}, 'e8702c' if b == 1 else 'a0442c')
    band = {q for q in body if q[1] in (y + 12, y + 13)}; l.put(band, IRON[2]); l.put({q for q in band if q[1] == y + 12 and abs(q[0] - x + 18) < 16}, IRON[1])
    rim = oval(x, y, 46, 9); l.put(near(rim), INK); l.tone(rim, IRON, lambda i, j: 1.2 + (i - x + 46) / 40); s = oval(x, y + .5, 41, 6.6); l.put(near(s) & rim, IRON[4]); l.tone(s, STEW, lambda i, j: 1.5 + (noise(i / 6, j / 2.5, 5) - .5) * 3 + (j < y - 3) * 1.4)
    for a, b, c in ((-24, 1, 'ffe08a'), (-10, 3, 'e8542f'), (6, 0, 'ffe08a'), (20, 2, '8aa04a'), (30, -1, 'e8542f'), (-32, -1, '8aa04a'), (-4, -3, 'e8542f'), (14, 4, 'ffe08a')): l.put(oval(x + a, y + b, 2.4, 1.5), c)
    for s_ in (-1, 1): h = oval(x + s_ * 48, y + 9, 5, 6) - oval(x + s_ * 48, y + 9, 2, 3); l.ink(h, IRON[2]); l.put(edge(h, 0, -1), IRON[1])
def hammer(l):
    h = brush([(38, 192), (31, 140), (25, 84)], 7, 6, 6); l.ink(h, WOOD[2]); l.put(edge(h, 1, 0), WOOD[0]); l.put(edge(h, -1, 0), WOOD[3]); l.put({q for q in h if q[1] in (170, 171, 176, 177, 182, 183)}, WOOD[3])
    b = poly((15, 184), (57, 178), (61, 202), (19, 208)); l.ink(b, IRON[2]); l.tone(b, IRON[1:], lambda x, y: 2.6 - (x - 15) / 24 + (y - 190) / 14, .8, (5, 3), 6); t = poly((52, 178.6), (57, 178), (61, 202), (56, 203)); l.put(t, IRON[1]); l.put(edge(b, 1, 0), IRON[0]); l.put(edge(b, 0, -1), 'c49a90')

TROUSER = 'b0889c 6a5a80 4a4470 33325c 232650 191c3e'.split()
def staff(l, x0, y0, x1, y1, w):
    """A straight pole, from its top to its foot: its steps are even."""
    m = {(round(x0 + (x1 - x0) * (y - y0) / (y1 - y0)) + i, y) for y in range(y0, y1 + 1) for i in range(w)}; l.ink(m, WOOD[2]); l.put(edge(m, -1, 0), WOOD[0]); l.put(edge(m, 1, 0), WOOD[4]); return m
def lane(pts, w, k, a=0, b=1):
    """A line that runs along a tube, `k` of the way to its edge."""
    path = curve(pts, False, 16); n = len(path) - 1; out = []
    for i in range(max(1, int(a * n)), min(n, int(b * n))): (x0, y0), (x1, y1) = path[i - 1], path[i + 1]; q = math.hypot(x1 - x0, y1 - y0) or 1; r = width(i / n, w) / 2 * k; out.append((path[i][0] - (y1 - y0) / q * r, path[i][1] + (x1 - x0) / q * r))
    return stroke(out)
def lap(l, pts, cols, seed, a=1.0):
    """Knees and what lies over them, spread on the snow."""
    m = cloth(l, fill(pts), cols, lambda x, y: a + warm(x, y, 120) * 1.9 - (y - 160) / 40 + drape(x, y, 21, .5 if x < FIRE[0] else -.5, seed) * .7, seed, fold=(14, 6), j=.5); rim(l, m, cols[0], .8); return m
def tam(l):
    """The cook: striped jersey, red neckerchief, a laugh even here."""
    cx = 158; lap(l, [(96, 178), (104, 156), (140, 146), (188, 148), (214, 160), (216, 180), (156, 188)], TROUSER, 21)
    m = fill([(118, 162), (112, 92), (120, 52), (140, 37), (176, 37), (196, 52), (202, 94), (198, 162)]); cloth(l, m, CLOTH['jersey'], lambda x, y: .8 + warm(x, y, 120) * 2.0 + abs(x - cx) / 34 * .8, 2)
    for y0 in range(48, 166, 13): b = {(x, y) for x, y in m if 0 <= y - y0 - ((x - cx) / 44) ** 2 * -4 < 6}; l.tone(b, CLOTH['stripe'], lambda x, y: .6 + warm(x, y, 120) * 2.0 + abs(x - cx) / 34 * .8, .8, (7, 26), 2)
    a = fill([(128, 164), (130, 104), (142, 90), (172, 90), (184, 104), (188, 164)]); cloth(l, a, 'ffeec8 e2c08e b8927a 84687a 5a4a6a'.split(), lambda x, y: .8 + warm(x, y, 110) * 1.7 + drape(x, y, 17, .05, 2) * .7, 3, j=.4)
    # his face, as far as the picture goes
    for x, y, r in ((131, 6, 8), (134, 16, 6), (184, 5, 8), (182, 16, 6)): c = oval(x, y, r, r); l.put(near(c), INK); l.tone(c, 'f0a462 a85a38 74383c 46263a'.split(), lambda i, j: 1.6 - (j - y) / r * 1.1)
    n = fill([(144, 24, 1), (172, 24, 1), (174, 44), (158, 50), (142, 44)]); l.ink(n, SKIN['tam'][3]); f = fill([(136, -8, 1), (180, -8, 1), (181, 10), (174, 28), (158, 36), (142, 28), (135, 10)]); l.put(near(f), INK); l.tone(f, SKIN['tam'], lambda x, y: 2.5 - (y - 6) / 17 + abs(x - 159) / 26, .3, (6, 4), 4); l.tidy(f)
    for x in (143, 173): l.put(oval(x, 13, 5, 4) & f, 'f29a78')
    o = oval(158, 5, 6.5, 6); l.put(near(o) & f, SKIN['tam'][3]); l.tone(o, SKIN['tam'], lambda x, y: 1.9 - (y - 4) / 5)
    g = fill([(145, 16, 1), (158, 19), (171, 16, 1), (166, 25), (158, 28), (150, 25)]); l.put(near(g), SKIN['tam'][4]); l.put(g, '5a1c30'); l.put({q for q in g if q[1] < 21 and 147 < q[0] < 169}, 'fff6de'); l.put({q for q in g if q[1] > 24}, 'd85a52'); l.put(stroke([(150, 32), (158, 33), (166, 32)]), SKIN['tam'][0], f)
    n = fill([(124, 34, 1), (142, 38), (158, 42), (174, 38), (192, 34, 1), (178, 48), (164, 66, 1), (152, 66, 1), (138, 48)]); cloth(l, n, CLOTH['red'], lambda x, y: 1.0 + (64 - y) / 24 + abs(x - cx) / 40, 5, fold=(6, 7)); rim(l, n, CLOTH['red'][0]); l.put(stroke([(130, 37), (146, 46), (158, 54), (170, 46), (186, 37)]), CLOTH['red'][4], n)
    limb(l, [(122, 60), (106, 98), (126, 120)], (28, 25, 17), CLOTH['jersey'], 4); bowl(l, 144, 114, 18, 14); grip(l, 144, 114, SKIN['tam'], 18, 1, -1)
def oskar(l):
    """Huge, red, steel on his chest, and a moustache one could sweep a floor with."""
    cx = 286; lap(l, [(216, 180), (224, 156), (256, 144), (318, 144), (348, 156), (356, 180), (286, 192)], CLOTH['red'], 22, 1.3)
    m = fill([(230, 164), (224, 84), (234, 38), (260, 18), (314, 18), (340, 38), (350, 86), (344, 164)]); cloth(l, m, CLOTH['red'], lambda x, y: 1.0 + warm(x, y, 130) * 1.9 + abs(x - cx) / 60 + drape(x, y, 19, .04, 3) * .8, 7, j=.5)
    p = fill([(246, 42, 1), (266, 32), (308, 32), (328, 42, 1), (330, 86), (310, 112), (286, 118), (262, 112), (244, 86)]); l.put(near(p), INK); e = ball(cx, 82, 46, 50, fires(cx, 72, .5)); l.tone(p, CLOTH['steel'], lambda x, y: .6 + (1 - e(x, y)) * 3.6 + abs(x - cx) / 46 * .4, .4, (9, 4), 5); l.tidy(p); l.put(box(cx, 40, 1, 78), CLOTH['steel'][3], p); l.put(box(cx + 1, 62, 1, 50), CLOTH['steel'][0], p)
    for x, y in ((253, 50), (320, 50), (256, 78), (317, 78)): l.put(box(x, y, 2, 2), CLOTH['steel'][0]); l.put({(x + 1, y + 2), (x + 2, y + 1), (x, y + 2), (x + 2, y)}, CLOTH['steel'][4])
    b = fill([(254, -8, 1), (318, -8, 1), (318, 16), (306, 38), (296, 48), (287, 60, 1), (277, 48), (266, 38), (254, 16)]); l.put(near(b), INK); l.tone(b, CLOTH['beard'], lambda x, y: 3.0 - y / 26 + abs(math.sin((x - cx) / 3.6 * (1 + y / 90) + .5)) * 1.3, .3, (3, 9), 3); l.tidy(b)
    for s_ in (-1, 1): t = tube([(cx + 2 * s_, 13), (cx + 20 * s_, 17), (cx + 36 * s_, 27), (cx + 46 * s_, 20)], 12, 15, 9, 2); q = set(t); l.put(near(q), INK); l.tone(q, CLOTH['beard'], lambda x, y: .3 + (1 - lit(t[x, y], (0, .8, .6))) * 2.9, .3); l.tidy(q); [l.put(lane([(cx + 2 * s_, 13), (cx + 20 * s_, 17), (cx + 36 * s_, 27), (cx + 46 * s_, 20)], (12, 15, 9, 2), k, .06, .9 - abs(k) * .3) & q, CLOTH['beard'][c]) for k, c in ((-.42, 3), (-.05, 2), (.36, 3))]
    o = oval(cx, 4, 9, 8); l.put(near(o), SKIN['oskar'][4]); l.tone(o, SKIN['oskar'], lambda x, y: 2.2 - (y - 2) / 6)
    limb(l, [(240, 54), (222, 94), (250, 112)], (36, 32, 24), CLOTH['red'], 8); limb(l, [(334, 54), (354, 96), (322, 113)], (36, 32, 24), CLOTH['red'], 9)
    for x, s_ in ((252, 1), (322, -1)): c = brush([(x - 9 * s_, 105), (x + 2 * s_, 111)], 25, 25); cloth(l, c, CLOTH['cuff'], lambda i, j: 2.8 - (j - 96) / 13, 10, fold=(5, 5), j=.6); rim(l, c, CLOTH['cuff'][0])
    bowl(l, cx + 1, 97, 17, 13); grip(l, cx + 1, 98, SKIN['oskar'], 17, 1.3, -1); grip(l, cx + 1, 98, SKIN['oskar'], 17, 1.3, 1)
def maren(l):
    """Nineteen, a lilac shawl, a braid; one hand for her bowl, one for the light that is going out."""
    cx = 358; lap(l, [(306, 184), (314, 158), (338, 144), (380, 144), (402, 158), (410, 184), (358, 194)], CLOTH['skirt'], 23, .9)
    limb(l, [(376, 66), (396, 122), (386, 94)], (20, 19, 13), CLOTH['shawl'], 18, .4)
    m = fill([(330, 156), (328, 100), (336, 58), (350, 46), (372, 46), (388, 60), (392, 100), (388, 156)]); cloth(l, m, CLOTH['shawl'], lambda x, y: .6 + warm(x, y, 140) * 1.6 + (x - 346) / 60 + drape(x, y, 17, .1, 4) * .7, 13, j=.5); rim(l, m, CLOTH['shawl'][0])
    n = fill([(350, 16, 1), (373, 16, 1), (372, 40), (379, 48), (362, 62), (344, 50), (351, 40)]); l.ink(n, SKIN['maren'][3]); l.tone(n, SKIN['maren'], lambda x, y: 1.1 + (x - 350) / 11 + max(0, 30 - y) / 9); l.tidy(n); l.put(stroke([(353, 47), (360, 50), (366, 49)]), SKIN['maren'][3], n)
    f = fill([(341, -8, 1), (380, -8, 1), (383, 5), (378, 19), (369, 29), (361, 28), (348, 18), (341, 5)]); l.put(near(f), INK); l.tone(f, SKIN['maren'], lambda x, y: .9 + max(0, x - 350) / 17 + max(0, 4 - y) / 12, .3, (6, 4), 7); l.tidy(f); l.put({q for q in edge(f, 0, 1) if q[0] < 370}, SKIN['maren'][0])
    l.put(oval(351, 9, 5, 3.6) & f, 'f6b097'); l.put(box(365, 14, 8, 1) | {(364, 13), (373, 13)}, '7c3446'); l.put(box(366, 13, 2, 1) | box(369, 13, 3, 1), 'd87a68'); l.put(box(366, 15, 6, 1), 'e8927a'); l.put(box(367, 18, 4, 1), SKIN['maren'][3]); l.put({(378, 3), (379, 4), (379, 5), (378, 6), (376, 7), (375, 7)}, SKIN['maren'][3], f)
    for a, b in (([(342, 52), (354, 70), (366, 96), (370, 124)], 1), ([(382, 52), (370, 70), (354, 96), (346, 120)], 2)):
        (x, y), sh = a[-1], CLOTH['shawl']; t = {q for q in brush(a, 7, 9, 11) if q[1] <= y}; fr = {(x + i, y + j) for i in range(-5, 6) for j in range(1, 7 - abs(i) // 4)} ; l.put(near(fr), INK); l.put(fr, sh[4]); l.put({q for q in fr if (q[0] - x) % 3 == 0}, sh[1]); l.put({q for q in fr if (q[0] - x) % 3 == 1}, sh[2])
        cloth(l, t, sh, lambda i, j: .3 + warm(i, j, 140) * 1.5 + (i - 346) / 60, 14 + b, j=.8); rim(l, t, sh[0]); l.put(stroke([(a[1][0] - 1, a[1][1]), (a[2][0] - 2, a[2][1]), (x - 2, y - 4)]) & t, sh[3]); l.put(box(x - 5, y - 2, 11, 1), sh[0])
    w = fill([(342, 46), (346, 37), (356, 40), (368, 39), (379, 34), (385, 44), (381, 56), (364, 63), (346, 57)]); cloth(l, w, CLOTH['shawl'], lambda x, y: .4 + warm(x, y, 140) * 1.0 + (x - 346) / 26, 26, fold=(12, 3), j=.8)
    for pts in ([(345, 46), (358, 50), (372, 48), (383, 42)], [(346, 53), (362, 57), (378, 52)]): l.put(stroke(pts) & w, CLOTH['shawl'][4]); l.put(shift(stroke(pts), 0, 1) & w, CLOTH['shawl'][1])
    l.put(edge(w, 0, -1), CLOTH['shawl'][0])
    path = curve([(346, -4), (338, 22), (335, 52), (337, 84)], False, 16)
    for i in range(0, len(path) - 3, 4): x, y = path[i]; k = -1 if (i // 4) % 2 else 1; o = fill([(x - 6.5, y - 3 * k), (x, y - 5), (x + 6.5, y + 3 * k), (x, y + 6)]); l.put(near(o), INK); l.tone(o, CLOTH['braid'], lambda a, b: 1.2 - (x - 6 - a) / -9 + (y + 5 - b) / 9)
    r = box(333, 84, 9, 5); l.ink(r, CLOTH['red'][1]); l.put({p for p in r if p[1] == 88}, CLOTH['red'][3]); t = fill([(333, 89, 1), (342, 89, 1), (343, 100), (337, 107, 1), (333, 99)]); l.ink(t, CLOTH['braid'][1]); l.put({p for p in t if p[0] < 337}, CLOTH['braid'][2])
    limb(l, [(338, 66), (322, 112), (326, 146)], (22, 19, 13), CLOTH['shawl'], 17); bowl(l, 350, 142, 18, 14); grip(l, 350, 142, SKIN['maren'], 18, .9, -1)
def shield(l):
    """Her other hand, between the wind and the flame: what light there is lies along her palm."""
    L = (.86, -.10, .5); sk = SKIN['maren']; finger(l, [(386, 95), (395, 88), (398, 81)], (6, 5, 3.8), sk, L); p = fill([(376, 92), (379, 80), (387, 77), (393, 82), (393, 93), (387, 99), (378, 98)]); l.put(near(p), INK); l.tone(p, sk, lambda x, y: 3.4 - (x - 376) / 5.4)
    for i, (x, top) in enumerate(((379, 64), (383, 59), (387.4, 58), (391.4, 62))): finger(l, [(x, 82), (x - .6 + i * .3, (82 + top) / 2 + 2), (x + 3.2, top)], (4.8, 4.8, 3.8), sk, L)
def morvax(l):
    """The smith, nearest to us: the dark of a coat, an orange strap, a bandaged thumb."""
    m = fill([(-8, 250, 1), (-8, 22, 1), (20, 18), (48, 32), (66, 64), (76, 118), (92, 168), (104, 206), (98, 250, 1)]); cloth(l, m, CLOTH['coat'], lambda x, y: 4.1 - (x - 20) / 34 + (.6 if y < 70 else 0) - max(0, 1 - math.hypot((x - 90) / 42, (y - 186) / 56)) * 2.6 + drape(x, y, 15, -.32, 1), 15, j=.5)
    s = brush([(10, 16), (36, 70), (60, 126)], 9, 9, 9) & m; l.put(near(s) & m, INK); l.tone(s, CLOTH['strap'], lambda x, y: 3.0 - (x - 10) / 24, .5); l.put({q for q in edge(m, 1, 0) | edge(m, 1, -1) if 30 < q[1] < 204}, CLOTH['coat'][0])
    limb(l, [(44, 66), (50, 126), (82, 158)], (36, 34, 21), CLOTH['coat'], 16, .7); c = brush([(76, 153), (86, 160)], 21, 20); cloth(l, c, CLOTH['coat'], lambda x, y: 1.6, 24, j=.8); rim(l, c, CLOTH['coat'][0])
    bowl(l, 112, 155, 21, 15, cols='ffcf98 b48e88 76667e 4c4466 302b4a'.split()); grip(l, 112, 155, SKIN['morvax'], 21, 1.12, -1, thumb=True)
def hers(l):
    """The fifth place: her blanket, her bowl, her pole. Nobody."""
    b = fill([(398, 178), (412, 164), (440, 160), (462, 168), (464, 180), (436, 186), (408, 186)]); cloth(l, b, 'b8b0d2 6a78bc 4a63a8 34437f 25295a 1c2149'.split(), lambda x, y: 1.5 + (y - 164) / 14 + (x - 400) / 60, 25, fold=(12, 5)); s = {q for q in b if q[1] < 170 + noise(q[0] / 7, 2, 4) * 6 and q[0] > 426}; l.put(s, GLOW[4]); l.put({q for q in s if (q[0], q[1] - 2) not in b}, GLOW[2])
    for x, y in ((410, 176), (424, 181), (446, 181), (420, 169)): l.put({(x, y), (x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)}, 'eeb446'); l.put({(x, y)}, 'fff4b4')
    staff(l, 441, 34, 450, 214, 4); h = brush([(443, 36), (442, 24), (431, 17), (418, 20), (414, 28), (416, 37)], 3.4, 3.4, 3.4, 2.4); l.ink(h, IRON[2]); l.put(edge(h, 0, -1), BRASS[1]); lantern(l, *HERS, BRASS, False)
    m = fill([(442, 216, 1), (446, 208), (454, 206), (462, 210), (466, 217, 1)]); l.put(m, GLOW[4]); l.put({q for q in m if (q[0], q[1] - 2) not in m}, GLOW[2])
    bowl(l, 412, 190, 17, 13, True); s = oval(415, 189, 11, 3); l.put(s, GLOW[3]); l.put({q for q in s if (q[0], q[1] - 1) not in s}, GLOW[1]); q = brush([(420, 188), (428, 181), (434, 176)], 2.6, 2.2, 3); l.ink(q, WOOD[1]); m = fill([(392, 208, 1), (398, 201), (412, 203), (428, 200), (434, 208, 1)]); l.put(m, GLOW[4]); l.put({q for q in m if (q[0], q[1] - 1) not in m}, GLOW[2])

def flames(i):
    l = Layer(330, 28, (66, 172))
    for n, (x, y) in enumerate(LAMPS): k = (i + n * 2) % 4; flame(l, x + .5, y - 14, (11, 13.5, 12.4, 10.4)[k], (0, 1, 0, -1)[k])
    return l
def gutter(k):
    """Hers: `k` how much flame is left, 0..5; and what of it reaches the glass, the hand and the pole."""
    x, y = HERS; l = Layer(76, 60, (376, 36)); g = glass(x, y); dark = ['6e5058', '5c4456', '4a3850', '3b2e48']
    l.tone(g, HOT if k > 2 else [HOT[3], HOT[4], HOT[5], '7c4644', '5c4456', '4a3850'] if k else dark, lambda i, j: math.hypot(i - x, (j - y + 18) * .8) / (.8 + k * .42) + (0 if k > 2 else 1 if k else 0), .3, (3, 3), 6); burner(l, x, y); l.put(box(x - 7, y - 28, 1, 9), 'fff0d0' if k > 2 else 'b09098'); l.put(edge(g, 1, 0) & set(l.px), HOT[4] if k > 2 else '6e5058')
    if k: flame(l, x + .5, y - 14, (0, 3, 6, 8.5, 11, 13)[k], (0, 2, 4, 3, 1.4, .6)[k], FLAME if k > 1 else ['9ab0ea', '6a78c0', '5a64a8', '6a78c0', '5a64a8'])
    else: l.put(box(x - 1, y - 16, 3, 1), 'e8702c'); l.put(stroke([(x, y - 17), (x + 3, y - 21), (x - 1, y - 25), (x + 3, y - 30)]) & g, 'a894a0')
    if k > 2: l.put(box(x - 10, y - 9, 21, 1) | box(x - 11, y - 31, 23, 1), HOT[1]); l.put(box(x - 13, y - 26, 1, 14), HOT[2]); l.put(box(x + 13, y - 26, 1, 14), HOT[2]); l.put(box(444, 52, 1, 40 if k > 3 else 26), 'ffd79a')
    return l
def steam(i, n=8):
    """Off the pot and the bowls: ribbons that sway, thin out and part."""
    l = Layer(230, 100, (124, 34)); ph = i / n * 6.283
    for x0, y0, h, w, s0 in ((198, 129, 78, 9, 0), (238, 130, 70, 8, 3.4), (146, 110, 40, 5, 1), (112, 152, 44, 5, 3), (352, 138, 44, 5, 5)):
        k = 110
        for j in range(k):
            s = j / k; x = x0 + math.sin(s * 6.4 - ph + s0) * w * (.15 + s * .9) + s * 9; y = y0 - s * h; r = (.6 + (1.9 if h > 50 else 1.1) * math.sin(min(1, s * 1.15) * 3.14) ** 1.3)
            if s > .55 and noise(s * 9 - ph * .9, s0, 3) < (s - .55) * 1.7: continue
            l.put(oval(x, y, r, r * 1.2), 'f0cfb4' if s < .3 else 'cfa9ae' if s < .62 else '9a86ac')
    return l
def scarf(i, n=6):
    """Hers, knotted to the pole; it is all that still moves there."""
    l = Layer(44, 34, (436, 94)); ph = i / n * 6.283; t = tube([(447, 104), (454, 102 + 3 * math.sin(ph)), (463, 106 + 5 * math.sin(ph - 1.2)), (473, 106 + 7 * math.sin(ph - 2.4))], 5, 7, 8, 6); m = set(t); l.put(near(m), INK); l.tone(m, CLOTH['cream'], lambda x, y: 1.2 + (1 - lit(t[x, y], (-.7, -.2, .68))) * 2.2 + t[x, y][0] * 1.3 + math.sin(t[x, y][0] * 9 - ph) * .7); l.tidy(m)
    k = oval(446, 104, 4, 5); l.ink(k, CLOTH['cream'][1]); l.put(edge(k, -1, 0), CLOTH['cream'][0]); return l

def paint():
    p = Picture('4', [[4, 4, 0], [6, 4, 1.4], [48, 9, 6.4]])
    a = Layer(); a.tone(box(0, 0, W, 190), NIGHT[::-1], lambda x, y: 5.4 - y / 34, .9, (50, 3), 5)
    for i in range(40): x, y = 380 + int(rnd(i, 1, 9) * 100), int(rnd(i, 2, 9) * 100); a.put({(x, y)}, ('364c7e', '5d7bb0', 'a9c3e2')[int(rnd(i, 3, 9) ** 2 * 3)])
    p.layer(a, .05)
    b = Layer(); rock = under([(-5, 20, 1), (22, 6, 1), (58, 12, 1), (76, 2, 1), (108, 16, 1), (134, 9, 1), (168, 2, 1), (196, 20, 1), (222, 16, 1), (244, 40, 1), (270, 34, 1), (300, 58, 1), (322, 54, 1), (340, 82, 1), (372, 88, 1), (386, 110, 1), (416, 108, 1), (432, 122, 1), (485, 118, 1)], foot=160)
    def f(x, y): c = x / 23 + y / 90 + noise(x / 26, y / 50, 21) * .9; i = math.floor(c); return 2.5 + warm(x, y, 190) * 1.3 + rnd(i, 3) * 1.2 - (.5 if c - i < .12 else 0)
    b.tone(rock, ['8a5d8c', '625189', '454a80', '323c6e', '242e59', '1a2348', '141a3c'], f, .4, (5, 9), 4); b.runs(rock, 2); b.tidy(rock)
    s = {q for q in rock if any((q[0], q[1] - k) not in rock for k in range(1, 5 + round(4 * noise(q[0] / 9, 1, 6))))}; b.put(s, GLOW[6]); b.put({q for q in s if (q[0], q[1] - 2) not in rock}, GLOW[4]); p.layer(b, .35)
    c = Layer(); snowfield(c); steps(c); tam(c); oskar(c); maren(c); pot(c)
    ladle = brush([(222, 134), (226, 110), (231, 70)], 4, 3, 4); c.ink(ladle, IRON[2]); c.put(edge(ladle, -1, 0), IRON[0]); limb(c, [(190, 60), (212, 100), (226, 106)], (28, 25, 17), CLOTH['jersey'], 6); L = fires(226, 100, .5)
    for i in range(4): finger(c, [(219, 97 + i * 4.4), (227, 95.5 + i * 4.4), (232, 97.5 + i * 4.3)], (5, 5, 4.2), SKIN['tam'], L)
    finger(c, [(217, 100), (223, 94), (229, 92)], (5, 5, 4), SKIN['tam'], L)
    hers(c); shield(c); n = p.layer(c, .8); p.sheet('gutter', [gutter(k) for k in (5, 4, 5, 3, 2, 4, 1, 0, 1, 3, 2, 1, 2)], .8, n, beat=[.5, .16, .3, .14, .2, .3, .22, .5, .14, .3, .2, .4, .12], shine=True); p.sheet('scarf', [scarf(i) for i in range(6)], .8, n, fps=8); p.sheet('steam', [steam(i) for i in range(8)], .8, n, fps=6)
    d = Layer(); morvax(d); hammer(d)
    for x, y in LAMPS: lantern(d, x, y)
    n = p.layer(d, .95); p.sheet('flames', [flames(i) for i in range(4)], .95, n, fps=7, shine=True)
    p.j['lights'] = [[x, y - 18, 56, '#ffb45a'] for x, y in LAMPS] + [[214, 196, 80, '#ff8a3c']]; p.j['snow'] = {'flakes': 60, 'wind': 10, 'color': 'e6eef8'}; p.done()
if __name__ == '__main__': paint()
