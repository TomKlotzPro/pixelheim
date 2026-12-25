"""Three plates that open chapters of the story, painted in code: 2 the sea, 5 under the ice, 6 the mountain road at dusk.
184 x 136 art pixels, shown at 3x on the courier's book: washes that stop short of the paper's edge, ink round what matters.
`python3 godot/tools/plates/sea.py [2 5 6]` paints them into godot/assets/ui/book/plates/. Needs Pillow and the portraits' kit."""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE + '/../portraits')
from kit import *
W, H, INK = 184, 136, '2b1a22'

# ---------------------------------------------------------------- brushes
def raster(pts, pad, draw):
    """The art pixels a drawing covers by half, drawn six times as large in its own box."""
    x0, y0 = math.floor(min(q[0] for q in pts) - pad), math.floor(min(q[1] for q in pts) - pad)
    w, h = math.ceil(max(q[0] for q in pts) + pad) - x0, math.ceil(max(q[1] for q in pts) + pad) - y0
    im = Image.new('L', (w * 6, h * 6)); draw(ImageDraw.Draw(im), lambda x, y: ((x - x0) * 6, (y - y0) * 6)); d = im.resize((w, h), Image.BOX).load()
    return {(x0 + i, y0 + j) for i in range(w) for j in range(h) if d[i, j] > 127}
def fill(pts):
    c = curve(pts); return raster(c, 1, lambda d, at: d.polygon([at(*q) for q in c], fill=255))
def poly(*pts): return fill([(x, y, 1) for x, y in pts])
def oval(cx, cy, rx, ry): return {(x, y) for x in range(math.floor(cx - rx), math.ceil(cx + rx) + 1) for y in range(math.floor(cy - ry), math.ceil(cy + ry) + 1) if ((x + .5 - cx) / rx) ** 2 + ((y + .5 - cy) / ry) ** 2 <= 1}
def brush(pts, a, b, c):
    """A tapered stroke: its widths at the start, the middle and the end."""
    path = curve(pts, False, 24); n = len(path) - 1
    def draw(d, at):
        for i, q in enumerate(path):
            t = i / n; r = (a * (1 - t) * (1 - 2 * t) + 4 * b * t * (1 - t) + c * t * (2 * t - 1)) * 3; x, y = at(*q)
            if r > 0: d.ellipse((x - r, y - r, x + r, y + r), fill=255)
    return raster(path, max(a, b, c), draw)
def stroke(pts):
    """A one-pixel line, its elbows taken out (the kit's own counts on a small picture)."""
    path = []
    for x, y in curve(pts, False, 160):
        q = (math.floor(x), math.floor(y))
        if not path or path[-1] != q: path.append(q)
    i = 1
    while i < len(path) - 1:
        a, b = path[i - 1], path[i + 1]
        if abs(a[0] - b[0]) == 1 and abs(a[1] - b[1]) == 1: del path[i]
        else: i += 1
    return set(path)
def box(x, y, w, h): return {(i, j) for i in range(x, x + w) for j in range(y, y + h)}
def rnd(x, y=0, s=0):
    n = (x * 374761393 + y * 668265263 + s * 1274126177) & 0xffffffff; n = ((n ^ n >> 13) * 1274126177) & 0xffffffff
    return ((n ^ n >> 16) & 0xffff) / 65535
def noise(x, y, s=0):
    i, j = math.floor(x), math.floor(y); u, v = x - i, y - j; u, v = u * u * (3 - 2 * u), v * v * (3 - 2 * v)
    return (rnd(i, j, s) * (1 - u) + rnd(i + 1, j, s) * u) * (1 - v) + (rnd(i, j + 1, s) * (1 - u) + rnd(i + 1, j + 1, s) * u) * v

class Plate(Pic):
    def put(s, m, c, on=None):
        for q in m:
            if 0 <= q[0] < W and 0 <= q[1] < H and (on is None or q in on): s.px[q] = c
    def ink(s, m, base, line=INK): s.put(near(m), line); s.put(m, base); return m
    def tone(s, m, cols, f, j=0, k=(7, 2), seed=0):
        """Colour laid in strokes: `f` is the step in `cols`, `j` how ragged the steps are, `k` how long and how thick the strokes."""
        for x, y in m:
            if 0 <= x < W and 0 <= y < H: s.px[(x, y)] = cols[max(0, min(len(cols) - 1, math.floor(f(x, y) + (noise(x / k[0], y / k[1], seed) - .5) * j)))]
        return m
    def crag(s, m, cols, f, cell, seed, j=1.4, lean=(.5, .5)):
        """Rock: broken into stones about `cell` large, each with a tone of its own, lighter towards the light, a crack between."""
        for x, y in m:
            if not (0 <= x < W and 0 <= y < H): continue
            near_by = []
            for a in range(x // cell[0] - 1, x // cell[0] + 2):
                for b in range(y // cell[1] - 1, y // cell[1] + 2):
                    c, d = (x - (a + .1 + .8 * rnd(a, b, seed)) * cell[0]) / cell[0], (y - (b + .1 + .8 * rnd(a, b, seed + 1)) * cell[1]) / cell[1]; near_by.append((math.hypot(c, d), rnd(a, b, seed + 2), c, d))
            (d1, t, c, d), (d2, *_) = sorted(near_by)[:2]
            s.px[(x, y)] = cols[max(0, min(len(cols) - 1, math.floor(f(x, y) + (t - .5) * j + c * lean[0] + d * lean[1] + (d2 - d1 < .09))))]
    def dry(s, seed, thin, inset=(3, 3, 3, 3), foot=False):
        """The paint stops short of the edge, unevenly, and thins out there: `thin` goes from its light tone to its dark one; `foot` is the lower edge alone."""
        for x, y in list(s.px):
            n = lambda a, b, i: noise(a, b, seed + i)
            a = min(x - inset[0] - 9 * n(0, y / 11, 1) - 3 * n(0, y / 3.2, 2), W - 1 - x - inset[1] - 9 * n(0, y / 11, 3) - 3 * n(0, y / 3.2, 4))
            b = min(y - inset[2] - 4 * n(x / 26, 0, 5) - 2.6 * n(x / 7, 0, 6), H - 1 - y - inset[3] - 5 * n(x / 26, 0, 7) - 2.6 * n(x / 7, 0, 8)); d = H - 1 - y - inset[3] - 5 * n(x / 26, 0, 7) - 2.6 * n(x / 7, 0, 8) if foot else min(a, b, (a + b) * .7 - 4)
            if d < 0: del s.px[(x, y)]
            elif d < 1.4 + 3.4 * n(x / 7, y / 4, 9): i = min(len(thin) - 1, int((1 - sum(rgba(s.px[(x, y)])[:3]) / 765) * len(thin))); s.px[(x, y)] = thin[max(0, i - (d < 1.4))]
    def few(s, most):
        """No more than `most` colours: the two nearest twins become the commoner of them, until it is so."""
        n = {}
        for c in s.px.values(): n[c] = n.get(c, 0) + 1
        gap, into = lambda a, b: sum(k * (i - j) ** 2 for k, i, j in zip((3, 4, 2), rgba(a), rgba(b))), {}
        while len(n) > most:
            a, b = min(((a, b) for a in n for b in n if a != b and (n[a], a) < (n[b], b)), key=lambda t: gap(*t) * n[t[0]] ** .5)
            n[b] += n.pop(a); into = {**{k: b if v == a else v for k, v in into.items()}, a: b}
        s.px = {q: into.get(c, c) for q, c in s.px.items()}; return into
    def image(s):
        im = Image.new('RGBA', (W, H)); s.few(44)
        for q, c in s.px.items(): im.putpixel(q, rgba(c))
        return im
ALL = box(0, 0, W, H)

def lit(p, m, cols, up=2, down=3):
    """A puff or a stone: light where the upper left looks out, shade at the lower right."""
    for x, y in m: p.put({(x, y)}, cols[0 if (x - up, y - up) not in m else 2 if (x + down, y + down) not in m else 1])

RED = ['f08a66', 'd9432f', 'a92a2c', '6e1b2a']
def courier(p, x, y):
    """From behind, whoever it is: a hood, a red scarf straight out in the wind, a satchel with a letter in it. Feet at (x, y)."""
    A = lambda pts: [(x + a, y + b, *c) for a, b, *c in pts]; C = ['d8b98c', '9a7552', '76553f', '563c33', '38262a']; B = ['c98f58', '94603c', '684029', '402820']
    for pts, c in (([(1, -12, 1), (7, -12, 1), (8, -5), (7.4, -2, 1), (2, -3, 1)], B[3]), ([(-7, -13, 1), (-1, -13, 1), (-1.4, -4), (-.6, 0, 1), (-7.6, 0, 1), (-7, -5)], B[2])): p.ink(fill(A(pts)), c)
    p.put(fill(A([(-7, -3, 1), (-3, -3, 1), (-3, 0, 1), (-7.6, 0, 1)])), B[1])
    co = p.ink(fill(A([(-7.4, -33), (-9.8, -28), (-10.4, -18), (-12, -8, 1), (-6, -9.4), (0, -7.6), (6, -9.4), (12, -9), (21, -14.6, 1), (15, -20), (10.4, -27), (7.4, -33), (0, -36)])), C[2])
    p.tone(co, C, lambda a, b: 1.4 + (a - x + 9) * .13, .8, (2, 9), 4); p.put({q for q in co if (q[0] - 1, q[1]) not in co}, C[0]); p.put(stroke(A([(1, -28), (1.6, -18), (3, -8.6)])) | stroke(A([(5.6, -27), (8, -19), (13, -11)])) | stroke(A([(8, -25), (12, -18), (17, -14)])), C[4], co); p.put(stroke(A([(2, -28), (2.6, -18), (4, -9)])) | stroke(A([(7, -26), (9.6, -19), (14.6, -12)])), C[2], co)
    st = brush(A([(6, -31), (-1, -24), (-9, -18)]), 2, 2, 2) & co; p.put(near(st) & co, C[4]); p.put(st, B[1])
    lt = p.ink(poly(*A([(-13.6, -25.4), (-5.4, -27), (-4, -17), (-12.6, -16)])), 'fdf6e4'); p.put(stroke(A([(-13, -24.6, 1), (-9, -21.4, 1), (-5.4, -26, 1)])), 'c9b79a', lt); p.put({(x - 9, y - 22), (x - 10, y - 22), (x - 9, y - 21), (x - 10, y - 21)}, RED[1])
    sa = p.ink(fill(A([(-15, -18.6), (-4.4, -20), (-3, -11), (-5, -8.6), (-14, -8), (-15.6, -11)])), B[1]); p.put({q for q in sa if q[1] > y - 11 or q[0] > x - 5}, B[2]); p.put({q for q in sa if (q[0] - 1, q[1]) not in sa or (q[0], q[1] - 1) not in sa}, B[0]); p.put(stroke(A([(-15, -14.6), (-9, -12.4), (-3.4, -15)])), B[3], sa); p.put({(x - 9, y - 13), (x - 10, y - 13)}, 'fff3cf')
    hd = p.ink(fill(A([(-5.6, -34), (-7, -39), (-5.4, -44), (-1, -46.8), (4, -47.4), (9.4, -46, 1), (7, -43), (6.8, -39), (5.6, -34), (0, -32)])), C[2]); p.tone(hd, C, lambda a, b: 1.4 + (a - x + 6) * .16, .6, (3, 3), 8); p.put({q for q in hd if (q[0] - 1, q[1]) not in hd or (q[0] - 1, q[1] - 1) not in hd and q[0] < x}, C[0]); p.put(stroke(A([(8, -46), (3, -43.6), (2.6, -39), (1, -34)])), C[4], hd); p.put(stroke(A([(5, -42), (5, -37)])), C[3], hd)
    # the scarf, all of the wind in it
    for up, dn, c in (([(4, -31), (14, -29.6), (24, -25.6), (34, -27.4)], [(34, -24.6), (24, -22), (14, -26), (4, -28)], 1), ([(3, -35), (14, -37), (26, -33.6), (38, -36), (51, -40)], [(51.6, -35.4), (38, -31), (26, -28.4), (14, -32), (3, -30)], 0)):
        s = p.ink(fill(A([(*up[0], 1), *up[1:-1], (*up[-1], 1), (*dn[0], 1), *dn[1:-1], (*dn[-1], 1)])), RED[1 + c]); p.put({q for q in s if (q[0], q[1] - 1) not in s}, RED[c]); p.put({q for q in s if (q[0], q[1] + 1) not in s or (q[0], q[1] + 2) not in s and q[0] % 9 < 5}, RED[2 + c])
        ex, ey = A([up[-1]])[0]; [p.put({(int(ex) + i, int(ey) + j) for i in (0, 1, 2)}, RED[1 + c]) for j in (0, 2, 4)[:3 - c]]
    n = p.ink(brush(A([(-6.4, -34), (0, -31.6), (6.4, -34)]), 3.4, 4.8, 3.4), RED[1]); p.put({q for q in n if (q[0], q[1] - 1) not in n}, RED[0]); p.put({q for q in n if (q[0], q[1] + 1) not in n}, RED[2])

def gull(p, x, y):
    p.rows(x, y, ['............kkkkk............', '...........kwwwwwk...........', '..........kwwwwwwwk..........', '..........kwwwkwwwkkkk.kk.kk.', '..........kwwwwwwyyyyykFFkFFk', '..........kwwwwwwYYYYkkFFFFk.', '..........kwwwwwkkkkk..kFFk..', '.........kwwwwwsk......kFFk..', '........kwwwwwsk......kfFSFk.', '......kkwwwwwwsk.....kffFFFk.', '....kkgwwwwwwwsk.....kfffFSFk', '..kkgggggwwwwwsk.....kfffFFFk', '.kgggggggggwwwsk.....kfffFSFk', 'kggggggggggwwsk......kfffFFk.', 'kddgggggggwwwsk......kfwkFFk.', '.kkddggggwwwssk......kfwwFk..', '...kkkkwwwwssk........kffk...', '.......kkkkkk..........kk....', '........ky.ky................', '.......ky...ky...............', '......ky.....ky..............', '.....kyyk....kyyk............', '.....kkkk....kkkk............'],
           {'k': INK, 'w': 'fffaf0', 's': 'd3d6c3', 'g': 'adc0b4', 'd': '344c54', 'y': 'e8ac48', 'Y': 'c27f32', 'f': 'cfe0ce', 'F': '5f8796', 'S': '344c54'})

# ---------------------------------------------------------------- 2. The first sight of the sea. The gull has a delivery too
def two():
    p = Plate(); sun = (37, 27)
    p.tone(ALL, ['fff3cf', 'f8efd2', 'e6ead2', 'cfe0ce', 'b4d0c4', '9bc0b8'], lambda x, y: math.hypot((x - sun[0]) / 1.7, y - sun[1]) / 13, 1.5, (15, 2.2), 3)
    p.put(oval(*sun, 7.5, 7.5), 'fffae6'); p.put(oval(*sun, 7.5, 7.5) - oval(*sun, 6.4, 6.4), 'fbe3a4')
    for c in ([(84, 42, 13, 8), (98, 36, 14, 12), (112, 40, 15, 9), (74, 46, 10, 5)], [(140, 20, 12, 7), (152, 16, 13, 9), (168, 13, 16, 12), (182, 16, 12, 10)], [(8, 44, 14, 5), (20, 47, 10, 3)]):
        m = {q for a in c for q in oval(*a) if q[1] < c[0][1] + 6}; lit(p, m, ['fffaf0', 'e3ebdc', 'bcd3c9'], 2, 4)
    sea = box(0, 50, W, H - 50); path = lambda x, y: abs(x - 37 - (y - 50) * .34) / (5 + (y - 50) * .5)
    p.tone(sea, ['c3dfcc', '9ccab8', '74b0a4', '52948c', '3b7879', '2c5f66'], lambda x, y: (y - 50) / 13 + min(1, path(x, y) * .4) - .4, 1.7, (13, 1.3), 11)
    for x, y in sea:
        v = noise(x / (3 + (y - 50) * .06), y / 1.1, 21) - path(x, y) * .62
        if v > .1: p.put({(x, y)}, 'fff3cf' if v > .26 else 'dcebcd')
        elif noise(x / 9, y / 1.2, 5) > .86: p.put({(x, y)}, '9ccab8' if y < 80 else '74b0a4')
    p.put({(x, 50) for x in range(W)}, 'dcebcd')
    p.put({(84, 48), (84, 47), (85, 48), (84, 46), (85, 47), (83, 49), (84, 49), (85, 49), (86, 49)}, 'fffaf0')
    for x, y in ((66, 17), (74, 13), (59, 24)): p.put({(x, y), (x + 1, y), (x + 2, y + 1), (x + 3, y), (x + 4, y)}, '74988f')
    chalk = ['fdf6e4', 'eee8d3', 'd3d6c3', 'adc0b4', '7f9f9a']
    def cliff(pts, top, seed, dull=0):
        m = fill(pts); p.tone(m, chalk, lambda x, y: 1 + dull + noise(x / 2.4, y / 22, seed) * 2.6 - 1.2 + (y - top) * .006, 1, (2, 5), seed)
        t = {q for q in m if any((q[0], q[1] - i) not in m for i in (1, 2, 3)[:3 - dull])}; p.put(t, '8fb08a' if dull else '7d9f72'); return m
    cliff([(104, 51, 1), (110, 46), (118, 43), (128, 42), (150, 40), (150, 56, 1), (120, 54)], 42, 4, 1)
    c = cliff([(128, 74, 1), (131, 58), (135, 44), (142, 36), (152, 30), (168, 26), (184, 22, 1), (184, 90, 1), (150, 88), (136, 84)], 28, 8)
    # the slope, and the road that goes down it in turns
    G = ['b9c389', '93ad74', '6f9166', '4f7259', '37564c']
    sl = p.tone(fill([(100, 122, 1), (112, 111), (127, 103), (138, 96), (150, 91), (166, 88), (184, 78, 1), (184, 136, 1), (100, 136, 1)]), G, lambda x, y: 1.3 + (x - 120) * .012 + (y - 100) * .012, 1.8, (9, 2), 14)
    for q in sl: p.put({q}, 'fdf6e4', None) if (q[0], q[1] - 1) not in sl and q[0] < 150 else None
    for pts, w in (([(104, 126), (140, 121), (172, 113)], 3.6), ([(172, 113), (150, 108), (136, 103)], 2.6), ([(136, 103), (152, 100), (164, 96)], 1.9), ([(164, 96), (156, 93), (149, 91)], 1.4)):
        r = brush(pts, w, w * .9, w * .8); p.put({(x, y + 1) for x, y in r}, G[4]); p.put(r, 'eee8d3'); p.put({q for q in r if (q[0], q[1] + 1) not in r}, 'd3d6c3')
    # the harbour, tiny; the lighthouse at the end of its mole is dark
    p.put(brush([(152, 91), (138, 92), (127, 88)], 2.4, 2.2, 3), '7f9f9a'); p.put(brush([(152, 90), (138, 91), (127, 87)], 1.4, 1.2, 1.6), 'd3d6c3')
    for x, y, w, h, r in ((147, 79, 7, 5, 2), (156, 80, 6, 5, 3), (164, 82, 6, 5, 2), (139, 83, 6, 5, 3), (151, 85, 8, 5, 4), (161, 88, 6, 4, 3)):
        p.put(box(x, y, w, h), 'fdf6e4'); p.put(box(x + w - 2, y, 2, h), 'd3d6c3'); p.put(box(x, y + h, w, 1), '4f7259'); t = poly((x - 1, y), (x + 1, y - 4), (x + w - 1, y - 4), (x + w + 1, y)); p.put(t, ('', '', '52948c', '3b7879', '4f7259')[r]); p.put({q for q in t if (q[0], q[1] - 1) not in t}, '9ccab8'); p.put({(x + 1, y + 2), (x + 3, y + 2)}, '2c5f66'); p.put({(x + w - 2, y - 5), (x + w - 2, y - 6)}, '7f9f9a')
    for q in ((152, 72), (153, 71), (153, 70), (154, 69), (155, 69), (156, 68), (156, 67), (157, 66), (158, 66)): p.put({q, (q[0] + 1, q[1])}, 'fdf6e4')
    for x, y in ((133, 86), (143, 91)): p.put(box(x, y - 8, 1, 8), '2c5f66'); p.put(poly((x + 1, y - 7), (x + 4, y - 2), (x + 1, y - 2)), 'fdf6e4'); p.put({(x + i, y - 1) for i in range(-3, 5)} | {(x + i, y) for i in range(-2, 4)}, '2c5f66')
    lh = poly((123, 87), (124.4, 70), (129.6, 70), (131, 87)); p.ink(lh, 'fdf6e4', '21464f'); p.put({q for q in lh if q[0] > 127}, 'd3d6c3'); p.put({q for q in lh if 73 <= q[1] < 77 or 81 <= q[1] < 85}, '52948c'); p.put({q for q in lh if q[0] > 127 and (73 <= q[1] < 77 or 81 <= q[1] < 85)}, '3b7879')
    p.ink(box(124, 64, 6, 5), '2c5f66', '21464f'); p.put(box(125, 65, 1, 3), '74b0a4'); p.put(box(122, 69, 10, 1), '21464f'); p.put({(125, 62), (126, 62), (127, 62), (128, 62), (126, 61), (127, 61)}, '21464f')
    p.dry(40, ['e9ecd8', 'b9d6c8', '86b3a8'], (3, 3, 3, 0))
    # the top of the cliff: turf, and the chalk under it
    p.put({(x, y) for x in range(4, 30) for y in range(122, 135) if noise(x / 5, y / 1.3, 77) > .56}, 'dcebcd', sea)
    ck = fill([(15, 136, 1), (18, 131, 1), (14, 127), (17, 121, 1), (13, 117), (17, 111, 1), (20, 105, 1), (44, 106), (44, 136, 1)]); p.ink(ck, chalk[1]); p.tone(ck, chalk, lambda x, y: noise(x / 2.2, y / 16, 6) * 2.6 + (x - 18) * .07, 1, (2, 4), 9)
    for q in ([(17, 112), (22, 114), (27, 113)], [(16, 122), (24, 124), (32, 122)], [(18, 131), (27, 132), (36, 130)]): p.put(stroke(q), chalk[3], ck)
    hill = fill([(17, 106, 1), (30, 103), (52, 104), (78, 109), (104, 117), (136, 128), (152, 136, 1), (40, 136, 1), (37, 129), (33, 126, 1), (34, 119), (28, 116, 1), (27, 111), (20, 109, 1)]); p.ink(hill, G[2])
    p.tone(hill, G, lambda x, y: .7 + (x - 24) * .017 + (y - 104) * .035, 1.6, (6, 2), 17)
    road = fill([(56, 136, 1), (62, 124), (72, 114), (84, 109, 1), (92, 112, 1), (90, 120), (92, 136, 1)]) & hill; p.put(near(road) & hill, G[3]); p.tone(road, chalk, lambda x, y: 1 + (x - 66) * .03 + (y - 110) * .012, 1.4, (8, 1.6), 23)
    for a, b in (((66, 124), (62, 137)), ((79, 114), (81, 137))): p.put(brush([a, ((a[0] + b[0]) / 2 + 1, (a[1] + b[1]) / 2), b], 1, 1.4, 1.8), chalk[2], road)
    for x, y in ((70, 118), (86, 122), (73, 131), (88, 114), (58, 133), (84, 131)): p.put({(x, y), (x + 1, y)}, chalk[3], road); p.put({(x, y - 1)}, chalk[0], road)
    dark = {chalk[0]: 'cfd0bd', chalk[1]: 'b9c1b0', chalk[2]: '9fb0a4', chalk[3]: '8a9f97', G[0]: G[2], G[1]: G[3], G[2]: G[3], G[3]: G[4]}
    for q in (fill([(58, 124), (72, 121), (90, 128), (106, 137, 1), (84, 137, 1), (70, 130)]) | fill([(96, 121), (104, 120), (116, 126), (108, 127)])) & hill: p.put({q}, dark.get(p.px[q], G[4]))
    for i in range(70):
        x, y = int(24 + rnd(i, 1) * 120), int(104 + rnd(i, 2) * 32); h = 2 + int(rnd(i, 3) * 3)
        if (x, y) in hill - road: p.put({(x, y - j) for j in range(h)}, G[4] if rnd(i, 4) > .45 else G[0]); p.put({(x + 1, y - h)}, G[0])
    for x, y in ((38, 108), (45, 113), (41, 119), (50, 122), (104, 121), (112, 125), (99, 124), (47, 106)): p.put(box(x, y - 2, 1, 3), G[4], hill); p.put({(x - 1, y - 3), (x + 1, y - 3), (x, y - 4), (x, y - 2)}, 'fffaf0', hill); p.put({(x, y - 3)}, 'e8ac48', hill)
    p.dry(43, ['e9ecd8', 'c5d3b4', '93ad94'], (0, 0, 0, 0), True); courier(p, 62, 125); gull(p, 89, 100)
    return p

# ---------------------------------------------------------------- 5. Under the ice: somebody can't sleep without a light
ICE = ['f2fbf6', 'c9ebef', '93cfe4', '5aa5cd', '3279ad', '215688', '173b66', '102548']
def shard(p, x, y, deg, long, w, t, seed):
    """A crystal from its foot: three faces to a point, edges that catch the light, a flaw deep inside. `t` is its place in ICE."""
    c, d = math.cos(math.radians(deg)), -math.sin(math.radians(deg)); at = lambda u, v: (x + c * u - d * v, y + d * u + c * v)
    e = [-w / 2, -w * (.08 + .16 * rnd(seed, 1)), w * (.16 + .16 * rnd(seed, 2)), w / 2]; sh = lambda v: long - w * (.3 + 1.1 * abs(v) / w); tip = at(long, e[1] * .3)
    faces = [poly(at(0, a), at(sh(a), a), tip, at(sh(b), b), at(0, b)) for a, b in zip(e, e[1:])]
    for m, k in zip(faces, (0, .9, 1.9) if x < 96 else (1.6, .8, 0)): p.tone(m, ICE, lambda i, j: t + k + (math.hypot(i - 101, j - 84) - 62) / 60, .5, (6, 9), seed)
    u = long * (.35 + .3 * rnd(seed, 3)); f = poly(at(u, e[1]), at(u + w * .7, e[1]), at(u + w * .2, e[2]), at(u - w * .35, e[2])); p.put(f, ICE[max(0, int(t))], faces[1])
    whole = set().union(*faces)
    for q in [[at(0, v), at(sh(v), v), tip] for v in e]: p.put(stroke([(*a, 1) for a in q]), ICE[max(1, int(t) - (2 if w > 13 and deg > 0 else 1))], whole)
    p.put({q for q in near(whole) if (q[0] > x) == (x < 96)}, ICE[min(7, int(t) + 3)])
LAMP = {3: ['..o..', '.ogo.', 'ooooo', '.gyg.', '.ywy.', '.gyg.', 'ooooo'], 2: ['.o.', 'ogo', 'gwg', 'gyg', 'ooo'], 1: ['o', 'y', 'g']}
def five():
    p = Plate(); lamp = (101, 90); N5 = '141a3c'
    p.tone(ALL, ICE, lambda x, y: 4.4 + math.hypot((x - 112) / 60, (y - 46) / 44) * 1.9, 1.2, (4, 22), 2)
    p.tone({q for q in poly((98, 24), (134, 24), (158, 96), (72, 96)) if q[1] > 24}, ICE, lambda x, y: 3.2 + (y - 24) / 46, 1, (3, 40), 5)
    for i, a in enumerate(((56, 84, 90, 70, 12, 3.4), (72, 80, 97, 54, 11, 3.2), (86, 80, 84, 42, 9, 3), (148, 84, 96, 46, 11, 3.2), (160, 90, 86, 62, 12, 3.6), (44, 100, 99, 80, 15, 4), (62, 92, 78, 48, 11, 3.8), (30, 106, 83, 96, 17, 4.3), (168, 104, 97, 84, 16, 4.3), (156, 96, 104, 46, 11, 4),
            (14, 118, 90, 104, 20, 4.9), (180, 118, 92, 98, 20, 4.9), (2, 112, 72, 78, 17, 5.2), (184, 110, 110, 70, 16, 5.2), (10, 128, 55, 48, 15, 5), (176, 128, 124, 42, 14, 5))): shard(p, *a, 30 + i * 7)
    for i, a in enumerate(((60, -4, -91, 38, 12, 4.4), (74, -4, -88, 50, 11, 4), (86, -4, -91, 34, 8, 4.6), (47, -6, -95, 30, 13, 4.9), (33, -6, -86, 22, 12, 5.2), (149, -4, -90, 40, 11, 4.4), (161, -5, -87, 30, 12, 4.8), (173, -6, -94, 24, 12, 5.2))): shard(p, *a, 90 + i * 5)
    for x, y, k in ((40, 66, 3), (20, 78, 3), (170, 66, 3), (56, 56, 2), (28, 50, 2), (12, 56, 2), (156, 60, 2), (178, 84, 2), (72, 44, 2), (45, 40, 2), (166, 44, 2), (150, 44, 1), (18, 34, 1), (62, 34, 1), (34, 28, 1), (86, 50, 1), (176, 40, 1), (75, 26, 1), (152, 22, 1), (8, 92, 2)):
        p.rows(x, y, LAMP[k], {'o': 'c98a3e', 'g': 'f6bf52', 'y': 'fbd27c', 'w': 'fff6d0'})
    # the hole, the night in it, and somebody who has come far enough
    rim = oval(116, 23, 27, 13); p.put(near(rim), ICE[5]); p.tone(rim, ICE, lambda x, y: .9 + (y - 12) * .1, 1.4, (5, 3), 6); sky = oval(116, 21.6, 22.4, 9.6); p.put(near(sky), ICE[0]); p.put(sky, '0c1230'); p.put({q for q in sky if q[1] > 25}, '16214c')
    p.put({(98, 19), (103, 24), (106, 16), (128, 17), (133, 22), (125, 14), (101, 15), (131, 26), (109, 26)}, 'c9ebef'); p.put({(100, 21), (129, 23)}, 'f2fbf6'); p.put({(105, 20), (104, 21), (105, 21), (106, 21), (105, 22)}, 'fff0b4')
    p.rows(109, 14, ['.....kkkkk.....', '....kccCCDk....', '...kcCCCCDDk...', '...kCkkkkkDk...', '...kCkkkkkDk...', '...kkrrrrrkk...', '..kCkRRrrrkDk..', '.kCCDkrrrkDDDk.', '.kCDDkkrkkDDDk.', '.kCDk.krk.kDDk.', '.kkkkkkrkkkkkk.', '.kbbbbkrRkbbbbk', '.kbBBbkrkkbBBbk', '.kbBBbkRrkbBBbk', '.kBBBBk.rkBBBBk', '..kkkk..R.kkkk.', '.......kr......', '........R......'],
           {'k': N5, 'c': 'e6d3b0', 'C': 'a88462', 'D': '6d5048', 'r': 'd9432f', 'R': 'f08a66', 'b': 'e0b27c', 'B': '94603c'})
    for x, y in ((96, 46), (108, 40), (121, 50), (132, 44), (104, 54), (140, 54), (116, 42), (127, 57)): p.put({(x, y)}, ICE[0])
    # the floor, a mirror
    p.tone(box(0, 108, W, H - 108), ICE, lambda x, y: 4.6 + abs(x - 98) / 50 + (y - 108) / 26, 1.6, (16, 1.4), 12)
    glow = lambda x, y: math.hypot((x - lamp[0]) / 1.5, y - lamp[1])
    p.tone({q for q in oval(96, 94, 44, 20)}, ['fff0b4', 'fbd27c', 'e9a95a', 'b98a72', '71769a', '3a5c92', '215688'], lambda x, y: (glow(x, y) - 5) / 4.4, 1.2, (7, 1.6), 9)
    dragon(p, lamp, glow, N5)
    for x, y, w in ((97, 117, 9), (94, 120, 7), (99, 123, 11), (95, 126, 8), (101, 129, 6), (98, 113, 6)): p.put(box(x, y, w, 1), 'e9a95a' if y < 121 else 'b98a72', {q for q in ALL if p.px.get(q) in ICE})
    for x, y, w in ((40, 127, 18), (62, 126, 24), (120, 125, 22), (70, 129, 14), (134, 128, 12), (52, 130, 10)): p.put(box(x, y, w, 1), ICE[4], {q for q in ALL if p.px.get(q) in ICE})
    p.dry(70, ['c9dfe0', '8fbcd0', '4f86ad'])
    return p

def dragon(p, lamp, glow, ink):
    D = ['fff4c8', 'fbe2a6', 'f4eedd', 'dcebee', 'b4d3e2', '84aecb', '557fab', '385a8a']
    # his back, round behind the light
    back = fill([(30, 108), (28, 92), (38, 74), (60, 62), (94, 57), (128, 61), (150, 74), (160, 92), (156, 108), (140, 110), (138, 97), (126, 88), (96, 82), (64, 87), (52, 97), (54, 110)]); p.ink(back, D[3], ink)
    p.tone(back, D, lambda x, y: (glow(x, y) - 12) / 7.4, .9, (5, 3), 31)
    for x, y, a, l in ((134, 63, -62, 8), (141, 67, -50, 10), (148, 73, -38, 11), (154, 80, -24, 11), (158, 88, -10, 10), (160, 97, 4, 8)):
        c, d = math.cos(math.radians(a)), math.sin(math.radians(a)); m = poly((x - d * 3, y + c * 3), (x + c * l, y + d * l), (x + d * 3, y - c * 3)); p.ink(m, ICE[2], ink); p.put({q for q in m if (q[0], q[1] - 1) not in m}, ICE[0])
    for x, y in ((112, 74), (121, 77), (130, 74), (138, 80), (104, 77), (128, 82), (141, 89), (120, 69), (134, 68), (146, 84), (149, 93)): p.put({(x, y), (x + 1, y + 1), (x + 2, y + 1), (x + 3, y)}, 'e2c48e' if x < 136 else D[4], back)
    # the wing, folded over him like a tent
    w = fill([(58, 86, 1), (47, 68), (46, 36, 1), (60, 44), (84, 45), (108, 49), (134, 63, 1), (120, 62), (112, 70, 1), (100, 66), (88, 74, 1), (78, 71), (68, 80, 1)]); p.ink(w, D[4], ink); p.tone(w, D, lambda x, y: min(4.6 - (y - 40) * .02 - (x - 60) * .004, (glow(x, y) - 13) / 6), 1, (4, 5), 41)
    for q, h in (((88, 74), (62, 45)), ((112, 70), (82, 45)), ((134, 63), (100, 47)), ((68, 80), (50, 42))): b = brush([(46, 38), h, q], 1.6, 2, 1); p.put({(x + 1, y) for x, y in b} & w, D[5]); p.put(b & w, D[2])
    c = p.ink(fill([(46, 41, 1), (42, 37), (34, 34, 1), (41, 32), (49, 37, 1)]), ICE[2], ink); p.put({q for q in c if (q[0], q[1] - 1) not in c}, ICE[0]); b = brush([(59, 87), (46, 65), (47, 39)], 6, 4.4, 3.4); p.ink(b, D[2], ink); p.put({q for q in b if (q[0] - 1, q[1]) not in b}, 'f2fbf6'); p.put({q for q in b if (q[0] + 1, q[1]) not in b}, D[4])
    # the lantern, and the paw he keeps round it
    x, y = lamp; g = box(x - 4, y - 5, 9, 11); p.put(near(g), ink); p.put(g, 'fbd27c'); p.put(oval(x + .5, y + 1, 3, 4), 'fff0b4'); p.put(oval(x + .5, y + 1.6, 1.5, 2.8), 'fffdf0')
    for m, c in ((poly((x - 6, y - 5), (x - 2, y - 9), (x + 3, y - 9), (x + 7, y - 5)), 'c98a3e'), (box(x - 6, y + 6, 13, 3), 'c98a3e')): p.ink(m, c, ink); p.put({q for q in m if (q[0], q[1] - 1) not in m}, 'fbd27c'); p.put({q for q in m if (q[0], q[1] + 1) not in m}, '8a5426')
    ring = oval(x + .5, y - 11, 4, 4) - oval(x + .5, y - 11, 2.6, 2.6); p.put({q for q in ring if q[1] < y - 9}, 'c98a3e')
    arm = fill([(60, 98), (74, 97), (92, 100), (106, 99), (114, 101), (114, 107), (104, 110), (80, 110), (62, 110)]); p.ink(arm, D[3], ink); p.tone(arm, D, lambda x, y: 1.4 + (y - 98) * .4, .6, (5, 2), 51)
    for i in (0, 1, 2): q = p.ink(fill([(105 + i * 4, 100), (109 + i * 4, 100), (110 + i * 4, 105), (107 + i * 4, 107), (104 + i * 4, 105)]), D[2], ink); p.put({a for a in q if (a[0], a[1] - 1) not in q}, D[0]); c = box(106 + i * 4, 106, 2, 3); p.put(near(c), ink); p.put(c, ICE[2]); p.put({min(c)}, ICE[0])
    # neck, tail and head, in front of the light: gold on their upper edge
    def front(m, top, k): p.ink(m, D[3], ink); p.tone(m, D, lambda x, y: 2.6 + (y - top(x)) * k, .8, (6, 2), 61); p.put({q for q in m if (q[0], q[1] - 1) not in m}, D[1]); return m
    for x, y, a, l in ((28, 88, 200, 7), (24, 96, 188, 8), (23, 105, 172, 8), (27, 114, 154, 7)):
        c, d = math.cos(math.radians(a)), math.sin(math.radians(a)); m = poly((x - d * 3, y + c * 3), (x + c * l, y + d * l), (x + d * 3, y - c * 3), (x - c * 4, y - d * 4)); p.ink(m, ICE[2], ink); p.put({q for q in m if (q[0], q[1] - 1) not in m}, ICE[0])
    front(brush([(157, 98), (153, 113), (134, 120), (112, 120), (103, 116)], 17, 11, 3), lambda x: 112 - max(0, x - 140) * .8, .28)
    front(brush([(40, 88), (31, 102), (40, 114), (58, 113)], 18, 20, 17), lambda x: 98, .2)
    for pts, w in (([(64, 99), (59, 89), (48, 83), (40, 84)], 4.4), ([(59, 101), (50, 93), (38, 91), (27, 95)], 5.4)):
        m = p.ink(brush(pts, w, w * .8, .5), ICE[2], ink); p.put({q for q in m if (q[0], q[1] - 1) not in m}, 'f2fbf6'); p.put({q for q in m if (q[0], q[1] + 1) not in m}, ICE[3]); p.put({q for q in m if q[0] % 5 == 0}, ICE[3])
    fr = p.ink(fill([(58, 103), (50, 104), (38, 104, 1), (46, 109), (34, 113, 1), (45, 115), (38, 122, 1), (50, 121), (58, 121)]), ICE[2], ink)
    for a, b in (((52, 107), (40, 105)), ((50, 112), (37, 113)), ((52, 118), (41, 121))): p.put(stroke([a, b]), ICE[3], fr); p.put(stroke([(a[0], a[1] - 1), (b[0] + 2, b[1] - 1)]), ICE[0], fr)
    hd = front(fill([(49, 113), (51, 106), (57, 101), (63, 98), (69, 98.6), (74, 102.4), (82, 105), (89, 103.6), (95, 104.4), (99, 108.6), (98, 114), (93, 117.6), (82, 120), (70, 123), (57, 123), (50, 119)]), lambda x: 99 + max(0, min(x - 66, 12)) * .5, .2)
    p.put(stroke([(98, 113), (91, 116), (80, 116.4), (70, 115.6), (62, 111)]), ink, hd); p.put(stroke([(61, 111), (61, 109)]), ink, hd); p.put(stroke([(97, 115), (90, 117.4), (78, 118)]), D[5], hd)
    p.put(stroke([(65, 105), (68, 107.6), (73, 108.4), (77, 107)]), ink, hd); p.put({(66, 108), (70, 110), (74, 110), (64, 106)}, ink, hd); p.put(stroke([(64, 102), (70, 102.6), (77, 105)]), 'f2fbf6', hd); p.put(stroke([(66, 104), (71, 105), (76, 106)]), D[5], hd)
    p.put({(93, 106), (94, 106), (95, 107)}, ink); p.put({(92, 105), (93, 105)}, 'f2fbf6'); p.put({(86, 117), (86, 118), (87, 117), (90, 117), (90, 118)}, 'f2fbf6')
    for x, y in ((80, 108), (84, 110), (79, 112), (87, 108), (57, 107), (54, 111), (56, 116), (62, 118), (67, 120), (73, 119)): p.put({(x, y), (x + 1, y + 1), (x + 2, y)}, D[5], hd)

# ---------------------------------------------------------------- 6. The last house on the road. He has seen you; he is looking at the ceiling
ROCK = ['c79bc4', '9a78b4', '77599a', '5b437f', '443264', '33244e', '261a3d']
def six():
    p = Plate(); N6 = '1d1230'
    p.tone(ALL, ['ffe0a0', 'ffbe85', 'f7957c', 'd9738b', 'ae5b98', '80498f', '5a3b7e', '40306a', '2f2657'], lambda x, y: math.hypot((x + 4) / 2.1, (y - 104) / 1.15) / 10.4, 1.3, (17, 2), 4)
    for c in ([(30, 46, 20, 3), (46, 43, 14, 3), (16, 49, 12, 2)], [(60, 24, 18, 2.6), (74, 21, 12, 2.4)], [(14, 72, 16, 2.4), (30, 70, 12, 2)]):
        m = {q for a in c for q in oval(*a)}; p.put(m, {46: 'f7957c', 24: 'ae5b98', 72: 'ffe0a0'}[c[0][1]]); p.put({q for q in m if (q[0], q[1] + 1) not in m or (q[0], q[1] + 2) not in m}, {46: 'ffbe85', 24: 'd9738b', 72: 'fff0c4'}[c[0][1]])
    p.put({(22, 20), (22, 21), (21, 20), (23, 20), (22, 19)}, 'ffe9c0'); p.put({(47, 12), (12, 33), (66, 9), (82, 16)}, 'd9a5c0')
    # the valley, and the five lamps he counts from up here
    for pts, c in (([(0, 100, 1), (12, 95), (24, 99), (38, 93), (52, 98), (64, 95), (70, 120, 1), (0, 120, 1)], 'c0688f'), ([(0, 107, 1), (16, 104), (32, 108), (50, 103), (66, 106), (70, 124, 1), (0, 124, 1)], '8d4f8c'), ([(0, 115, 1), (20, 112), (40, 114), (70, 112), (70, 136, 1), (0, 136, 1)], '5b3a78')): p.put(fill(pts), c)
    p.rows(10, 101, ['.......d.........', '......ddd........', '.....ddddd...d...', '..d...dyd...ddd..', '.ddd..dod..ddddd.', 'ddddd.......dyd..', '.dyd...d....dod..', '.dod..ddd........', '...d.ddddd.d.....', '..ddd.ddd.ddd....', '.dddddddddddddd..', '..dyd.....dyd....', '..dod.....dod....'], {'d': '4a2c66', 'y': 'fff0c4', 'o': 'ffb649'})
    # the mountain, a ledge at every turn of the road
    mt = fill([(0, 134, 1), (24, 130), (47, 127, 1), (49, 120), (53, 117, 1), (52, 109), (55, 105, 1), (54, 97), (56, 93, 1), (57, 85, 1), (63, 81), (66, 72, 1), (72, 68), (75, 61, 1), (79, 58, 1), (80, 51), (85, 45, 1), (87, 34), (93, 27, 1), (95, 16), (103, 9, 1), (112, 8), (122, 2, 1), (150, 0, 1), (184, 0, 1), (184, 136, 1), (0, 136, 1)])
    p.crag(mt, ROCK, lambda x, y: 3.1 + (x - 70) * .008 + (y - 70) * .004, (15, 12), 8, 1.9, (.9, .6)); rim = {q for q in mt if (q[0] - 1, q[1]) not in mt or (q[0], q[1] - 1) not in mt}; p.put({(x + 1, y) for x, y in rim} & mt, ROCK[1]); p.put(rim, 'f7957c')
    R = [([(0, 132), (34, 128), (86, 123), (136, 117), (168, 108)], (13, 10, 8)), ([(168, 108), (140, 101), (100, 94), (60, 88)], (7.6, 6.4, 5.4)), ([(60, 88), (94, 83.4), (124, 77), (152, 70)], (5.4, 4.6, 4)), ([(152, 70), (128, 65), (106, 61.6), (84, 58)], (4, 3.4, 3)), ([(84, 58), (98, 54.4), (112, 51.6), (134, 49.6)], (3, 2.8, 2.6))]
    at = lambda i: {math.floor(x): y for x, y in curve(R[i][0], False, 60)}; wide = lambda i, x: R[i][1][0] + (R[i][1][2] - R[i][1][0]) * abs(x - R[i][0][0][0]) / abs(R[i][0][-1][0] - R[i][0][0][0])
    roads = [brush(q, *w) for q, w in R]
    for i in (4, 3, 2, 1, 0):
        r = roads[i]; h = (5, 5, 4, 3, 2)[i]; wall = {(x, y + n) for x, y in r for n in range(1, h + 1)} - r; p.put({(x, y - 1) for x, y in r} | {(x, y - 2) for x, y in r if i < 3}, ROCK[6])
        p.put(wall, ROCK[4]); p.put({q for q in wall if (q[0] + (q[1] // 2 % 2) * 3) % 7 == 0 or (q[0], q[1] - 1) in r}, ROCK[5]); p.put({q for q in wall if (q[0], q[1] + 1) not in wall}, ROCK[6])
        p.tone(r, ['f7cdbd', 'e6b3c0', 'c795bd', 'a37db4'], lambda x, y: .8 + (x - 30) * .013, 1.1, (9, 1.6), 20 + i)
        for n, (x, y) in enumerate(curve(R[i][0], False, 24)[6::11] if i < 3 else ()): x += rnd(n, i) * 6; q = set() if i == 0 and x < 118 else box(int(x), int(y + wide(i, x) / 2) - 3 + (i > 0), 3 - (i > 1), 4 - (i > 0)); p.put(near(q), ROCK[6]); p.put(q, ROCK[2]); p.put({a for a in q if a[0] == int(x)}, 'e6b3c0')
    # hundreds of days, in fives, scratched all along the rock
    lamp = (115, 34)
    for i, h, top, gap, wd in ((0, 6, 1, 3, 3), (1, 5, 2, 3, 2), (2, 4, 3, 3, 2)):
        lo, up = at(i), at(top); x, long = (66, 62, 84)[i], 3 * wd + 1
        while x < 168:
            for row in range(5):
                if x not in lo or x + long not in lo: break
                k = (lo[x + long] - lo[x]) / long; y = lo[x] - wide(i, x) / 2 - 3 - row * (h + gap); roof = max([up[a] + wide(top, a) / 2 + (0, 5, 4, 3, 2)[top] for a in (x, x + long) if a in up] or [200])
                if y - h < roof: break
                if i and rnd(x, row, 62 + i) < .08: continue
                tally(p, x, y, h, wd, k, 'ffbe85' if math.hypot(x - lamp[0], y - lamp[1]) < 34 else 'f0c3c8' if rnd(x, row, 5) > .4 else 'cda0c6')
            x += long + 3
    tally(p, 121, 111.4, 4, 2, -.1, 'cda0c6')
    for x, y in ((112, 57), (122, 59), (132, 61), (142, 63), (129, 55), (139, 57)): tally(p, x, y, 3, 2, .16, 'ffbe85' if x < 130 else 'cda0c6')
    for x, y, n in ((157, 38, 1), (155, 46, 2), (158, 54, 1), (156, 62, 2), (166, 82, 1), (163, 90, 1), (167, 98, 1)):
        for a in range(n): tally(p, x + a * 11, y, 5, 2, 0, ROCK[1])
    forge(p, N6)
    # his light on the road and on the rock
    fan = poly((102, 47), (128, 47), (120, 66), (74, 66)); warm = {ROCK[1]: 'd98a6a', ROCK[2]: 'b5665f', ROCK[3]: '8a4a5c', ROCK[4]: '633450', 'f7cdbd': 'ffe0a0', 'e6b3c0': 'ffc476', 'c795bd': 'f29a5c', 'a37db4': 'd9784f'}
    for q in fan: p.put({q}, warm.get(p.px.get(q), p.px.get(q, ROCK[4])))
    p.dry(90, ['f0cfb0', 'c99ab8', '7d5f9c'])
    smoke(p, N6); small_courier(p, 36, 129, N6)
    return p

def tally(p, x, y, h, wd, k, c):
    """Four days, and fainter the stroke that closes them; `k` is the slope of the road under them."""
    a, w = math.floor(y), 3 * wd + 2; b = math.floor(y + k * 3 * wd) - h; faint = {'f0c3c8': 'a37db4', 'cda0c6': '9a78b4', 'ffbe85': 'd98a6a'}.get(c, ROCK[2])
    p.put({(x - 1 + i, round(a + (b - a) * i / w)) for i in range(w + 1)}, faint)
    for n in range(4): up = rnd(x, a, n) > .6; p.put({(x + n * wd, math.floor(y + k * n * wd) - m) for m in range(-(rnd(x, a, n + 9) > .7), h + up)}, c)

def smoke(p, ink):
    """The chimney and its smoke, over the edge of the paint: the forge is never out."""
    for c, tones in (([(179, 6.6, 3.6, 2), (172, 5, 5, 3)], ('c9b2cf', 'b398c0', '9a78b4')), ([(164, 7, 5, 3.4), (157, 5, 5.6, 4)], ('e6b3c0', 'c795bd', '9a78b4')), ([(149, 6.4, 4.4, 3.4), (143, 4, 4, 3)], ('f7cdbd', 'f29a5c', 'd9784f'))):
        m = {q for a in c for q in oval(*a)}; lit(p, m, tones, 1, 2)
    ch = box(134, 8, 8, 6); p.ink(ch, ROCK[3], ink); p.put(box(140, 8, 2, 6), ROCK[4]); p.put(box(134, 11, 8, 1), ROCK[4]); p.put(box(134, 8, 1, 6), 'c795bd'); p.ink(box(133, 6, 10, 2), ROCK[2], ink); p.put(box(135, 6, 6, 1), 'ffb649')

def forge(p, ink):
    """Built into the rock, one window lit."""
    wall = fill([(98, 50, 1), (97, 22, 1), (146, 18, 1), (147, 50, 1)]); p.ink(wall, ROCK[3], ink)
    for j, y in enumerate(range(20, 52, 5)):
        for x in range(94 + j % 2 * 4, 148, 8): p.put(box(x, y, 7, 4) & wall, ROCK[3 if rnd(x, y) > .4 else 2]); p.put(box(x, y + 4, 8, 1) & wall | box(x + 7, y, 1, 4) & wall, ROCK[4])
    rf = fill([(91, 24, 1), (96, 14, 1), (146, 10, 1), (152, 18, 1)]); p.ink(rf, ROCK[4], ink); p.put({q for q in rf if (q[0] + (q[1] - q[0] // 14) // 3 * 4) % 8 == 0 or (q[1] + q[0] // 14) % 3 == 0}, ROCK[5]); p.put({q for q in rf if (q[0], q[1] - 1) not in rf}, 'e6b3c0')
    dr = fill([(132, 50, 1), (132, 36, 1), (133.6, 33), (136.6, 31.6), (139.6, 33), (141, 36, 1), (141, 50, 1)]); p.ink(dr, '6a3038', ink); p.put({q for q in dr if q[0] in (134, 137)}, '4a2234'); p.put({q for q in dr if (q[0] - 1, q[1]) not in dr}, 'f28a35'); p.put({(139, 43)}, 'ffd873')
    win = box(103, 26, 24, 19); p.put(near(near(win) | win), ink); p.put(near(win), '8a4a35'); p.tone(win, ['fff2b8', 'ffd873', 'ffb649', 'f28a35'], lambda x, y: math.hypot(x - 119, (y - 42) * 1.1) / 7.4, .6, (3, 3), 3)
    # on the wall behind him, his hammer
    p.rows(105, 28, ['rrrrr', 'rrrrr', '..r..', '..r..', '..r..', '..r..'], {'r': 'c9662e'})
    p.rows(107, 27, ['......kkkkkk......', '....kkwwwwwwkk....', '...kwwwwwwwwwwk...', '...kwsswwwwbbbbk..', '..kwwsstttbttttk..', '..kwssetttPEEtknk.', '..kwsseettPEEtttnk', '...kwsttttttttnnnk', '...kwwstccttttkkk.', '...kwwwwttttcotk..', '..krkwwwwwwttkkk..', '.kwwkkwwwwwwwwwk..', '.kwskdkwwwwwwwk...', '.kwwkdddkwwwwwk...', 'kkwskddddkkwwkkk..', 'kdkkrrdddddkkddkk.', 'kddddrrdddddrrdddk', 'kdddddrrdddrrddddk'],
           {'k': ink, 'w': 'fff6e2', 's': 'cbb4c4', 'b': 'e2ccd0', 't': 'c98452', 'e': '94553a', 'P': ink, 'E': 'ffffff', 'n': 'e8a868', 'c': 'd9683f', 'o': '6a2428', 'd': '4a3a58', 'r': 'b04a30'})
    for x in (99, 127): s = p.ink(box(x, 26, 3, 19), '8a4a35', ink); p.put({q for q in s if q[1] % 4 == 0}, '5c2c30')
    p.ink(box(101, 46, 28, 2), 'c9662e', ink); p.put(box(103, 46, 24, 1), 'ffd873')

def small_courier(p, x, y, ink):
    """The same courier from far off, the last letter in hand."""
    p.rows(x - 10, y - 26, ['.......kkkkk......................', '......kcCCCDk.....................', '.....kcCCCCDDk....................', '.....kcCCCCCDDk...................', '.....kcCCCCCDDk.......kkkkk.......', '.....kcCCCCCDDk......kRRRRRkk..kkk', '.....kkrrrrrrkkkk..kkRrrrrrRRkkRrk', '.....krRRRRrrrRRRkkRRrrkkkrrrRRrrk', '......krrrrrrrrrrRRrrkk...kkrrrkk.', '.....kckkkkkkkrrrrrkk.......kkk...', '....kcCCCbCDDkkkkkk...............',
           '....kcCCCCbCDDk...................', '...kcCCCCCCbDDDk..................', '...kcCCCCCCCbDDDk.................', '..kkcCCCCCCkkkkkkk................', '.kkkcCCCCCCkBbbbbBk...............', '..kkcCCCCCDkBbyybBk...............', '..kkcCCCCDDkbBBBBbk...............', '..kkcCCCCDDkbbbbbbk...............', '..kcCCCCCDDDkkkkkk................', '..kcCCCCDDDDDDDk..................', '..kkkkkkkkkkkkkk..................', '....kbbk..kbbk....................', '....kbBk..kbBk....................', '....kbbk..kbbk....................', '...kkkkk.kkkkk....................'],
           {'k': ink, 'c': 'ffbe85', 'C': '8f5f5c', 'D': '573a4c', 'r': 'd9432f', 'R': 'f08a66', 'b': '94603c', 'B': 'c98452', 'y': 'fff0c4'})
    p.ink(box(x - 14, y - 12, 7, 5), 'fff6d8', ink); p.put({(x - 13, y - 11), (x - 12, y - 10), (x - 10, y - 10), (x - 9, y - 11)}, 'c99ab8'); p.put({(x - 11, y - 10), (x - 11, y - 9)}, 'd9432f'); p.put(box(x - 8, y - 11, 2, 3), 'c98452')

if __name__ == '__main__':
    want = [a for a in sys.argv[1:] if a in ('2', '5', '6')] or ['2', '5', '6']
    for n in want:
        im = globals()[{'2': 'two', '5': 'five', '6': 'six'}[n]]().image(); assert im.size == (W, H) and set(im.getchannel('A').getdata()) == {0, 255} and len(im.getcolors()) <= 45; im.save(f'{HERE}/../../assets/ui/book/plates/{n}.png')
