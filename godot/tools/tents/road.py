"""The tents of the road: who sleeps in each shows before they do. 48 x 48, one pixel to one pixel of the world.
`python road.py` writes out/<name>.png, out/<name>_lit.png and out/road.json."""
import json, math, os
from PIL import Image, ImageDraw
N = 48
OUT = '2e2036'
HERE = os.path.dirname(os.path.abspath(__file__))

# ---------------------------------------------------------------- the kit: shapes put on a grid of art pixels, no blending (from tools/portraits/kit.py)
def rgba(c): return tuple(int(c[i:i + 2], 16) for i in (0, 2, 4)) + (255,)

def curve(pts, closed=True, k=16):
    """A smooth line through the points; (x, y, 1) is a sharp corner."""
    n, out = len(pts), []
    P = (lambda i: pts[i % n]) if closed else (lambda i: pts[max(0, min(n - 1, i))])
    for i in range(n if closed else n - 1):
        p, a, b, q = P(i - 1), P(i), P(i + 1), P(i + 2)
        d = (b[0] - a[0], b[1] - a[1])
        m0 = d if len(a) > 2 else ((b[0] - p[0]) / 2, (b[1] - p[1]) / 2)
        m1 = d if len(b) > 2 else ((q[0] - a[0]) / 2, (q[1] - a[1]) / 2)
        for j in range(k):
            t = j / k; t2, t3 = t * t, t * t * t
            h = (2 * t3 - 3 * t2 + 1, t3 - 2 * t2 + t, -2 * t3 + 3 * t2, t3 - t2)
            out.append(tuple(h[0] * a[e] + h[1] * m0[e] + h[2] * b[e] + h[3] * m1[e] for e in (0, 1)))
    if not closed: out.append(tuple(pts[-1][:2]))
    return out

def cover(draw):
    """The pixels at least half covered by what `draw` paints at eight times the size."""
    S = 8; im = Image.new('L', (N * S, N * S)); draw(ImageDraw.Draw(im), S); d = im.resize((N, N), Image.BOX).load()
    return {(x, y) for x in range(N) for y in range(N) if d[x, y] >= 128}

def fill(pts): return cover(lambda d, S: d.polygon([(x * S, y * S) for x, y in curve(pts)], fill=255))
def poly(*pts): return fill([(x, y, 1) for x, y in pts])
def oval(cx, cy, rx, ry): return {(x, y) for x in range(N) for y in range(N) if ((x + .5 - cx) / rx) ** 2 + ((y + .5 - cy) / ry) ** 2 <= 1}

def brush(pts, a, b, c):
    """A tapered stroke: its widths at the start, the middle and the end (a fold, a crease, a seam)."""
    def draw(d, S):
        path = curve(pts, False, 24)
        for i, (x, y) in enumerate(path):
            t = i / (len(path) - 1); w = (a * (1 - t) * (1 - 2 * t) + 4 * b * t * (1 - t) + c * t * (2 * t - 1)) / 2
            if w > 0: d.ellipse(((x - w) * S, (y - w) * S, (x + w) * S, (y + w) * S), fill=255)
    return cover(draw)

def stroke(*pts):
    """A one-pixel line, its elbows taken out."""
    path = []
    for x, y in curve(pts, False, 24):
        p = (math.floor(x), math.floor(y))
        if not path or path[-1] != p: path.append(p)
    i = 1
    while i < len(path) - 1:
        a, b = path[i - 1], path[i + 1]
        if abs(a[0] - b[0]) == 1 and abs(a[1] - b[1]) == 1: del path[i]
        else: i += 1
    return set(path)

def column(pts):
    """Row to x along a line that goes down: the edge of a cloth, a stripe."""
    c, out = curve(pts, False, 24), {}
    for (x0, y0), (x1, y1) in zip(c, c[1:]):
        for y in range(math.ceil(y0 - .5), math.floor(y1 - .5) + 1):
            out[y] = x0 + (x1 - x0) * (y + .5 - y0) / ((y1 - y0) or 1)
    return out

def tufts(line, n, deep, side=0):
    """A jagged edge along a line: n locks of fur hanging from it, pushed to a side on a wall."""
    c = curve(line, False, 24); at = lambda t: c[round(t * (len(c) - 1))]; out = []
    for i in range(n): a, b = at(i / n), at((i + .5) / n); out += [(a[0], a[1], 1), (b[0] + side, b[1] + deep * (1, .7)[i % 2], 1)]
    return out + [(*at(1), 1)]

def fringe(top, line, n, deep): return fill([(x, y, 1) for x, y in top] + tufts(line, n, deep))

def near(m): return {(x + a, y + b) for x, y in m for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1))} - m
def shift(m, a, b): return {(x + a, y + b) for x, y in m}

class Cloth:
    """A shape, a tone at each of its pixels (0 light, 4 dark) and the dye there: (five tones by day, five by lantern light)."""
    def __init__(s, shape, dye, tone=1): s.m, s.dye, s.t = shape, dye if callable(dye) else lambda p: dye, dict.fromkeys(shape, tone)
    def add(s, m, k):
        for p in m & s.m: s.t[p] = max(0, min(4, s.t[p] + k))
    def set(s, m, k):
        for p in m & s.m: s.t[p] = k
    def tidy(s):
        """No lone pixel left where folds cross."""
        for p in sorted(s.m):
            q = [s.t[r] for r in sorted(near({p})) if r in s.t]
            if q and s.t[p] not in q: s.t[p] = max(sorted(set(q)), key=q.count)

class Pic:
    def __init__(s): s.px, s.of, s.bare, s.sky, s.shine, s.notes = {}, {}, set(), set(), {}, dict(flaps=[], lamp=None, smoke=None, door=None)
    def put(s, m, c, on=None):
        for p in m:
            if 0 <= p[0] < N and 0 <= p[1] < N and (on is None or p in on): s.px[p] = c; s.of.pop(p, None); s.bare.discard(p); s.shine.pop(p, None)
    def lay(s, c, line=None):
        """A cloth in front of what is drawn: its line falls only on what is behind it."""
        c.tidy(); s.put(near(c.m), line or OUT, set(s.px) - s.bare)
        for p in c.m: s.put({p}, c.dye(p)[0][c.t[p]]); s.of[p] = c
        return c
    def rows(s, x, y, text, pal, line=OUT):
        """Drawn pixel by pixel, a letter a colour; its line falls on what is behind."""
        g = {(x + i, y + j): pal[ch] for j, r in enumerate(text) for i, ch in enumerate(r) if ch not in '. '}
        if line: s.put(near(set(g)), line, set(s.px) - s.bare)
        for p, c in g.items(): s.put({p}, c)
        return set(g)
    def rope(s, m, c):
        """A line in the air: no outline of its own."""
        new = m - set(s.px); s.put(m, c); s.bare |= new
    def glow(s, c, at, reach, k=0):
        """A lantern behind the cloth: rings of light, a step darker in each fold."""
        for p in c.m:
            if s.of.get(p) is not c: continue
            t = k + int(4.6 * math.hypot(p[0] + .5 - at[0], (p[1] + .5 - at[1]) * .9) / reach) + max(0, c.t[p] - 1)
            if t < 5: s.shine[p] = c.dye(p)[1][t]
    def image(s, lit=False):
        im = Image.new('RGBA', (N, N))
        if lit:
            for p, c in s.shine.items(): im.putpixel(p, rgba(c))
            return im
        for p in near(set(s.px) - s.bare) - s.sky:
            if 0 <= p[0] < N and 0 <= p[1] < N: im.putpixel(p, rgba(OUT))
        for p, c in s.px.items(): im.putpixel(p, rgba(c))
        return im

# ---------------------------------------------------------------- dyes: by day, and with a lantern behind
CREAM = ('fff1cf f3ddb0 dcb98d b48c78 6b5263'.split(), 'fff0b4 fccb72 e69a50 b1694a 74455a'.split())
BRICK = ('dd8a68 c4654e a14a48 763645 4d273c'.split(), 'f7a058 dd6b3f ad4838 7d343b 55293f'.split())
INSIDE = ('3d2b47 281b33 1c1326 1c1326 1c1326'.split(), 'f0a04e c26a3c 8a4438 5a2f3c 3b2238'.split())  # the dark behind a door
WOOD = 'e0aa6c b97f4a 8f5a39 633c34 43283a'.split()
GOLD = ('f6cd74 dba04c a87043 74484a 4c2f42'.split(), 'fff0a0 ffc85a d98a3c 8f5038 563040'.split())
FUR = ('fff6e2 eedcbc cfb395 9c8080 675468'.split(), 'ffe2a6 f2b571 c98055 8c5650 5b4056'.split())
FELT = ('dd6a55 bc4742 8f3342 602740 412038'.split(), 'ff9c5c e2693f a8433c 6d2f3f 472640'.split())
HIDE = ('b07a55 8a5842 673f39 482c36 32223a'.split(), 'ffb765 d9803f 9c5138 643638 40283a'.split())
SNOW = ('ffffff e3eefa b7cfea 8aa6d2 5d72a8'.split(),) * 2
DRIFT = (SNOW[0], 'ffe9bc f5c08c c8948f 9080a0 6670a0'.split())  # snow in front of a lit door
ROT = ('dbe0bd b3bd9b 89967f 616e6c 434b5c'.split(), 'ddffc2 a4ecaa 66bd94 3f8383 325a6c'.split())
WINE = ('c9a08c a57a74 7f595f 5c4050 402e42'.split(), 'cdeeb0 8fc495 5f8f80 41636c 33475c'.split())
GRAVE = (INSIDE[0], 'c4f7b2 7fd49a 4a9a88 2f6470 294659'.split())
OIL = ('93ac68 678a58 446850 304a48 232f3c'.split(), 'dcc566 9c9a4c 5f6e45 3d4d44 2c3842'.split())
OCHRE = ('fdd998 eba754 c97a3d 94503b 5e3442'.split(), 'fff0a8 ffcb66 e6943f a85a3a 6b3a3e'.split())
LEATHER = ('b87a50', '8f5840', '653b38')
REED = '9fbf62 6b9650 456f4b 34504a'.split()
STONE = 'f1ede2 cfc9c6 a09aa4 726d80'.split()
IRON = 'c3cbd6 8d97aa 5f667f 3d3f58'.split()
ROPE, DARK = 'e3c88f b08a5a 6d4c40'.split(), '1c1326'
LAMP = dict(b='8a6236', B='c79a4c', y='f3bd4d', Y='ffe9a0', o='d9853c')
LAMP_LIT = dict(y='ffd66b', Y='fffbe0', o='ffae4a')
LANTERN = ['..b..', '.bBb.', '.yYy.', '.yYo.', '.yyo.', '.bBb.']

def lantern(p, x, y, text=LANTERN):
    p.rows(x, y, text, LAMP, None); p.notes['lamp'] = [x + len(text[0]) // 2, y + 3]
    p.shine.update({(x + i, y + j): LAMP_LIT[ch] for j, r in enumerate(text) for i, ch in enumerate(r) if ch in LAMP_LIT})

# ---------------------------------------------------------------- the tents
def pirate():
    p = Pic()
    # an oar, blade up, and a boathook hold it up
    p.put(poly((12, 9), (14, 9), (16, 24), (14, 24)), WOOD[1]); p.put(poly((13, 9), (14, 9), (16, 24), (15, 24)), WOOD[3])
    b = fill([(9.4, 5.4), (11, 4), (13.2, 4.8), (14.4, 8.4), (14, 12, 1), (12, 12, 1), (10, 9.4)]); p.put(b, WOOD[1]); p.put(b & fill([(9, 4), (11, 3.6), (11.4, 8), (12.2, 12), (9.6, 10)]), WOOD[0]); p.put(b & fill([(13, 4), (15, 6), (15, 13), (13.4, 12), (13.4, 8)]), WOOD[2])
    p.put(poly((35, 6), (37, 6), (34, 23), (32, 23)), WOOD[1]); p.put(poly((36, 6), (37, 6), (34, 23), (33, 23)), WOOD[3])
    p.rows(35, 4, ['.ab....', '.ab.bb.', 'abb..bc', 'abbc.bc', 'abbbbc.', 'abcc...'], dict(a=IRON[0], b=IRON[1], c=IRON[2]))
    # the sail, sagging between them, its stripes fanned out to the pegs
    L, R = [(12.4, 20), (11.8, 29), (10.8, 38), (8.8, 47)], [(35.6, 19.5), (36.2, 29), (37.2, 38), (39.2, 47)]
    l, r = column(L), column(R); w = lambda y: (l.get(y, L[0][0]), r.get(y, R[0][0]) - l.get(y, L[0][0]))
    s = Cloth(fill([(12.4, 20, 1), (14.8, 17.4), (19, 20.8), (24, 22.4), (29, 20.8), (33.4, 17), (35.6, 19.5, 1), *R[1:3], (39.2, 47, 1), (8.8, 47, 1), *L[2:0:-1]]), lambda q: (BRICK, CREAM)[int(7 * (q[0] + .5 - w(q[1])[0]) / w(q[1])[1]) % 2])
    fold = lambda u, y, a, b: brush([(w(k)[0] + w(k)[1] * u, k + .5) for k in (y, (y + 46) // 2, 46)], .3, a, b)
    s.add(brush([(13, 20), (24, 24.2), (35, 19.4)], 1, 3.4, 1), 1)                                                        # under the ridge
    s.add({q for q in s.m if q[0] + .5 > w(q[1])[0] + w(q[1])[1] * .857}, 1)                                               # the side away from the light
    for u, y, a, b in ((.145, 22, 1.4, 2.2), (.36, 23, 1.2, 2.2), (.8, 22, 1.4, 2.2)): s.add(fold(u, y, a, b), 1)
    for u, y, a, b in ((.03, 22, 1, 1.4), (.24, 24, 1.4, 2.2)): s.add(fold(u, y, a, b), -1)
    p.lay(s)
    for x in (13, 32): p.rows(x, 18, ['.ab', 'abc', 'bc.'], dict(zip('abc', ROPE)), None)
    # the door, and its flap turned back
    d = p.lay(Cloth(fill([(24, 29, 1), (26.4, 35), (31, 47, 1), (17, 47, 1), (19.8, 40), (22.4, 34)]), INSIDE), BRICK[0][4])
    f = Cloth(fill([(23.6, 28.6, 1), (29, 31), (35, 37.6, 1), (33.4, 42), (30.4, 47, 1), (26.6, 36)]), lambda q: CREAM if q in inner else BRICK, 2); inner = brush([(24.6, 29.4), (30.6, 36.4), (31.4, 46)], 1, 4, 2.4)
    f.add(fill([(24, 29), (28, 31), (34, 37), (30, 35)]), -1); p.lay(f, BRICK[0][4]); p.rows(33, 36, ['a.', 'ab', '.c'], dict(zip('abc', ROPE)), None)
    gold = p.rows(19, 42, ['....y....', '..yYyoy..', '.yYoyYyo.', 'yYyooyyoo', 'oyoyoooyo'], dict(y='e9b949', Y='ffe48a', o='b0742f'), None)
    p.shine.update({(q[0], q[1]): {'e9b949': 'e79a3c', 'ffe48a': 'ffe07a', 'b0742f': '9a4f33'}[p.px[q]] for q in gold})
    lantern(p, 21, 32)
    # the map, in plain sight
    p.rows(12, 31, ['.mmmmmm', 'mdmmmmm', 'mdmmxmx', 'mmddmxm', 'mmmmxmx', 'nmmmmmn', '.nnnnn.'], dict(m='f8e2a4', n='cfa161', d='8a5a3c', x='c8302f'), '5e3a3c'); p.put({(15, 30), (15, 31)}, IRON[3]); p.put({(15, 29)}, IRON[1])
    # ship's rope to a barrel and an anchor
    for a in ([(11.4, 13), (8.4, 24), (5, 36)], [(36.6, 12), (39, 22), (40.4, 34)]): m = stroke(*a); p.rope(shift(m, 1, 0), ROPE[2]); p.rope(m, ROPE[0])
    p.rows(2, 35, ['.abbbb.', 'abcccbc', 'hhggggj', 'abbcbcd', 'abbcbcd', 'rrsrrst', 'abbcbcd', 'abbcbcd', 'hhggggj', 'abbcbcd', '.bbccd.', '..ccd..'], dict(zip('abcdhgjrst', WOOD[:4] + IRON[1:] + ROPE)))
    p.rows(34, 34, ['.....ab.....', '....a..c....', '.....bc.....', '.wwwvvvvvvu.', '.....ac.....', '.....ac.....', 'b....ac....b', 'ab...ac...bc', '.ab..ac..bc.', '..abbacbbc..', '...bbbbbc...', '.....cd.....'], dict(zip('abcdwvu', IRON + WOOD[:3])))
    # the pennant, and what it thinks of you
    p.rope(stroke((14, 5), (24, 6.4), (35, 5)), ROPE[1])
    p.rows(19, 7, ['kkkkkkkkkkk', 'kkwwwwwwwkl', 'klwwwwwwwkl', 'klwOOwOOwkl', 'klwOOwOOwkl', 'klwwwOwwwkl', '.kwOwwwOwk.', '.klwOOOwkl.', '..kkwwwkl..', '...kklkl...'], dict(k='352f42', l='262033', w='fff6e0', O='262033'))
    p.notes.update(flaps=[[18, 7, 13, 11]], door=[17, 30])
    p.glow(d, (23.5, 35), 16); p.glow(s, (23.5, 35), 20, 1); p.glow(f, (23.5, 35), 17, 0)
    return p

def yeti():
    p = Pic()
    # the wall, and a felt band round it under the eaves
    belt = lambda x: round(31.4 + 4 * math.sqrt(max(0, 1 - ((x - 23.5) / 14.5) ** 2)))
    def dye(q):
        j = q[1] - belt(q[0]); i = (q[0] + 1) % 6
        if not 0 <= j < 5: return FUR
        return FELT if j in (1, 2, 3) and abs(i - 2) + abs(j - 2) > 1 else GOLD
    w = Cloth(fill(tufts([(11.4, 28), (11.2, 43)], 4, 1.6, -1.6)[::-1] + [(37.4, 28, 1)] + tufts([(37.4, 42.6), (32, 45), (24, 46), (16, 45), (11.4, 42.6)], 9, 1.4)), dye)
    w.add(fill([(33, 26), (38, 26), (38, 48), (31, 48)]), 1)
    w.add({(x, y) for x in range(N) for y in range(28, 36) if y < belt(x) + 1}, 1); w.add(fringe([(9, 37), (17, 40)], [(17.4, 41), (13, 40), (9, 39)], 3, 2.4), 1)
    w.add(brush([(13.4, 42), (13.8, 45)], 1.6, .6, .4), 1); p.lay(w)
    # a roof of fur
    a = Cloth(fill(tufts([(15.4, 18.4), (10.2, 27.4)], 3, 1.4, -1.8)[::-1] + [(20.6, 13.8), (24, 12.6), (27.4, 13.8), (32, 18), (37, 23.4)] + tufts([(39, 27.6), (32, 30), (24, 31), (16, 30), (10, 27.6)], 9, 3.4)), FUR)
    a.add(fill([(31, 10), (40, 18), (40, 36), (32, 36), (31.4, 26)]), 1); a.add(fringe([(12, 14), (36, 14)], [(34, 19.6), (24, 18), (14, 18.4)], 7, 2.6), 1)
    a.add(fringe([(9, 23), (13, 21), (17, 23)], [(18, 25), (13, 26.4), (8, 26)], 3, 3), -1)
    for x in (12.4, 15.4): a.add(brush([(x, 27), (x - .4, 29), (x - .8, 32)], .4, 1.5, .6), 1)
    for x, y, k in ((19, 21.4, 1), (23.6, 23, 1), (28, 21, 1), (21, 21, -1), (25.6, 22.6, -1)): a.add(brush([(x, y), (x - .2, y + 2), (x - .6, y + 4.4)], .8, 1.7, .5), k)
    p.lay(a, FUR[0][4])
    # snow on the crown, half of it on its way down
    c = Cloth(fill([(14, 18), (16.4, 14.4), (20, 11.4), (24, 10), (28.4, 11.2), (33, 15.2), (37.6, 20), (40, 25), (39.8, 30.4), (37.2, 32.4), (34.6, 29.4), (33, 22.6), (30, 17.8), (26.4, 15.4), (22.6, 16.4), (18.6, 15.6), (15.8, 18.4)]), SNOW, 0)
    c.add(brush([(14.4, 18), (18.6, 15), (22.6, 15.6), (26.4, 14.4), (30.4, 17), (34, 22.6), (35.2, 27), (36.8, 29.6)], 1.4, 2.2, 3), 1); c.add(brush([(18.6, 15.6), (22.6, 16.4), (26.4, 15.2), (30, 18)], .6, 1, 1), 1)
    c.add(brush([(33.6, 25), (35.6, 30.6), (37.4, 32), (39.8, 29)], .8, 2.2, 1.8), 1); c.add(brush([(33, 15.8), (37.4, 20.6), (39.6, 26)], 1, 2.4, 2), 1); p.lay(c, SNOW[0][4]); c0 = c
    hole = p.rows(20, 9, ['..bbbb..', '.bddddc.', 'bddddddc', 'cbeeeecc', '.cccccc.'], dict(b=WOOD[1], c=WOOD[2], d=DARK, e=INSIDE[0][0])); p.notes['smoke'] = [24, 10]
    p.shine.update({q: 'c2623a' if p.px[q] == DARK else 'f0a04e' for q in hole if p.px[q] in (DARK, INSIDE[0][0])})
    # the door: a beam, its antlers, a hide
    d = p.lay(Cloth(poly((18, 32), (30, 32), (31, 47), (17, 47)), INSIDE), FUR[0][4])
    lantern(p, 18, 34)
    h = Cloth(fill([(22.4, 32, 1), (24, 34.6, 1), (22.8, 35.4, 1), (24.6, 38, 1), (23.4, 39.2, 1), (25.4, 41.6, 1), (24.2, 42.8, 1), (26, 46.4, 1), (27.6, 45, 1), (29.2, 47, 1), (30.4, 45.4, 1), (32, 46.6, 1), (31.4, 32, 1)]), HIDE)
    h.add(fill([(28.6, 32), (32, 32), (32.6, 47), (29.6, 47), (29.4, 40)]), 1); h.add(brush([(26, 35), (26.4, 37.6), (27.6, 39.6)], 0, 1.8, .8), 1); h.add(brush([(27, 40), (27.4, 42.6), (28.4, 45)], 0, 1.8, .8), 1); h.add(brush([(23, 32.4), (23.4, 36), (24.6, 41), (25.6, 45)], 1.4, 1.6, 1.6), -1); p.lay(h, HIDE[0][4])
    p.rows(16, 30, ['abbbbbbbbbbbbbbc', 'bcccccccccccccdd'], dict(zip('abcd', WOOD)))
    horn = brush([(22.6, 29.2), (14, 27.8), (7.6, 23.6), (5, 14.6)], 2.6, 2.8, 1.4) | brush([(16.6, 28), (14.8, 24.6), (15.6, 20.4)], 2.2, 1.9, 1.2) | brush([(9.6, 25), (10, 20.6), (11.4, 16)], 2.2, 1.8, 1.2)
    for m, c in ((horn, 'e8bf86 a26b45 6a4038'.split()), ({(47 - x, y) for x, y in horn}, 'c9955f 87553b 5a3536'.split())):
        p.put(near(m), OUT, set(p.px) - p.bare - a.m - c0.m); p.put(m, c[1]); p.put(m - shift(m, 0, -1), c[2]); p.put(m - shift(m, 0, 1), c[0])
    # his slippers
    slipper = ['.......fff.', '.ww...fdddf', 'wwwwrrrfffg', 'rwwrrrrrrrs', 'rRrrrrrrrrs', 'srrrrrrrsss', '.eeeeeeeee.']
    for x, y in ((35, 37), (31, 40)): p.rows(x, y, slipper, dict(w='ffffff', f='fff0d8', g='d8bfa8', d='4a2238', R='f08a78', r='d9504f', s='a4384a', e='e3c09a'))
    p.notes.update(flaps=[[22, 32, 8, 15]], door=[17, 30])
    p.glow(d, (20.5, 38), 15); p.glow(h, (20.5, 38), 13, 1); p.glow(w, (20.5, 38), 16, 1); p.glow(a, (20.5, 38), 13, 2)
    return p

def vine(p, *pts):
    """Weed climbing over what is there: a stem, and leaves by turns on either side of it."""
    m = stroke(*pts); p.put(m, REED[2])
    for i, (x, y) in enumerate(sorted(m, key=lambda q: -q[1])[1::3]): p.rows(x + (-2 if i % 2 else 1), y - 1, ['ab', 'bc'] if i % 2 else ['ba', 'cb'], dict(a=REED[0], b=REED[1], c=REED[2]), None)

def reeds(p, blades, heads):
    """Blades from the ground up, light ones last; a brown head on some."""
    for x0, x1, y, k in blades: p.put(brush([(x0, 46.2), ((x0 * 2 + x1) / 3, (46 + y) / 2), (x1, y)], 1.7, 1.4, .8), REED[k])
    for x, y in heads: p.rows(x, y, ['a.', 'bc', 'bc', 'cd', 'cd'], dict(a=REED[1], b='a86a48', c='7c4738', d='53303a'))

def grave():
    p = Pic()
    # two poles with their brass; one has had enough
    p.put(poly((14, 5), (16, 5), (16, 14), (14, 14)), WOOD[2]); p.put(poly((15, 5), (16, 5), (16, 14), (15, 14)), WOOD[3])
    p.put(poly((37.4, 7), (39.4, 7), (34.6, 19), (32.6, 19)), WOOD[2]); p.put(poly((38.4, 7), (39.4, 7), (34.6, 19), (33.6, 19)), WOOD[3])
    brass = dict(a='f0dc92', b='c2a45e', c='8c7450', d='5f4d4a')
    p.rows(14, 2, ['a.', 'ab', 'bc', 'cd'], brass); p.rows(38, 4, ['ab.', 'abc', 'bcd', '.d.'], brass)
    # his colours, what is left of them
    p.put({(x, 6) for x in range(16, 28)}, WOOD[1]); p.put({(27, 6)}, brass['a'])
    f = Cloth(fill([(18, 7, 1), (26, 7, 1), (25.4, 9, 1), (26.6, 10, 1), (25, 11.4, 1), (25.4, 13.4, 1), (23, 12, 1), (21.6, 13, 1), (20, 11, 1), (18, 11, 1)]), WINE); f.add(poly((22.8, 7), (24, 7), (23, 14), (22, 14)), 1); f.add(poly((25, 7), (28, 7), (27, 14), (24, 14)), 1); p.lay(f, WINE[0][4])
    p.rows(19, 7, ['a.a', '.a.', 'a.a'], dict(a='e6cf86'), None)
    # walls, and a door with its curtains tied back in bows
    w = Cloth(poly((10.4, 28), (37.6, 28), (38, 47), (10, 47)), ROT, 2)
    for x in (12.6, 33.6, 36.6): w.add(brush([(x, 33), (x + (x - 24) * .02, 40), (x + (x - 24) * .04, 47)], 1, 1.4, 1.6), 1)
    for x in (11, 14.6, 35): w.add(brush([(x, 34), (x + (x - 24) * .02, 40), (x + (x - 24) * .04, 47)], .8, 1.4, 1.6), -1)
    w.add(poly((10, 28), (38, 28), (38, 34.6), (10, 34.6)), 1); p.lay(w)
    d = p.lay(Cloth(fill([(17.6, 31, 1), (30.4, 31, 1), (31, 47, 1), (17, 47, 1)]), GRAVE), ROT[0][4])
    l = Cloth(fill([(17, 31, 1), (22.6, 31, 1), (19.8, 35.6), (18.2, 40.6), (18.8, 47, 1), (16.4, 47, 1), (16, 40.6)]), ROT, 1); l.add(brush([(18.4, 32), (17.4, 37), (17, 41), (17.2, 47)], 1, 1.4, 1.2), 1)
    r = Cloth(fill([(25.4, 31, 1), (31, 31, 1), (32, 40.6), (31.6, 47, 1), (29.2, 47, 1), (29.8, 40.6), (28.2, 35.6)]), ROT, 1); r.add(brush([(29.6, 32), (30.6, 37), (31, 41), (31, 47)], 1.4, 2, 1.6), 1)
    for c in (l, r): p.lay(c, ROT[0][4])
    for x in (16, 29): p.rows(x, 40, ['ab', 'bc'], dict(a='e6cf86', b='b99b5c', c='765f4c'), None)
    # the roof, dragged down by the leaning pole, and the tears the sky comes through
    holes = fill([(32.4, 18, 1), (33.4, 21), (29.4, 25), (24, 28.4, 1), (25.4, 24.4), (28.4, 20.6)])
    t = Cloth(fill([(14.6, 10.4, 1), (17, 13.6), (21, 16), (25.6, 16.8), (29.6, 16), (33.8, 13.4, 1), (36.4, 21), (39.6, 29.4, 1), (31, 30.6), (24, 31), (16, 30.4), (8.6, 28.6, 1), (12.4, 19)]) - holes, ROT)
    t.add(fill([(32, 12), (38, 12), (41, 31), (35, 31), (34.6, 22)]), 1); t.add(brush([(15, 11), (24.6, 17.4), (33.6, 15)], .8, 2.8, 1.2), 1)
    t.add(brush([(33, 16.6), (24.6, 22), (17, 30)], .8, 1.8, 1.4), 1); t.add(brush([(33.8, 17), (35.6, 23), (34, 30.4)], .8, 2, 1.6), 1); t.add(brush([(15, 12), (14.6, 20), (11.8, 29)], .6, 1.8, 2), 1)
    t.add(brush([(14.2, 13), (12.8, 20), (10, 28)], .6, 1.6, 1.8), -1); t.add(brush([(17, 14), (20.4, 19), (18, 25)], .6, 2.6, 1.4), -1); t.add(brush([(26, 25), (24, 28), (22, 30)], .8, 2.4, 1.6), -1)
    p.lay(t, ROT[0][4]); edge = near(t.m) & holes; p.put(edge, ROT[0][4]); p.bare |= edge; p.put(shift(edge, 1, 1) & t.m, ROT[0][0])
    p.rows(15, 23, ['bb..', 'bba.', '.abb'], dict(b=ROT[0][4], a=ROT[0][0]), None)
    # what the moths left of the fringe
    v = Cloth(fill([(8.4, 28.4, 1), (16, 30), (24, 30.6), (31, 30.2), (39.8, 29, 1)] + [q for i, h in enumerate((4, 1.4, 4.4, 4, 1.6, 4, 4.2, 1.2, 3.4, 4.4)) for q in ((39.8 - 3.14 * i, 31, 1), (38.2 - 3.14 * i, 30 + h))] + [(8.4, 31, 1)]), WINE)
    v.add(brush([(31, 30), (39, 31)], 4, 6, 6), 1); hem = {q for q in v.m if (q[0], q[1] + 1) not in v.m}; p.lay(v, ROT[0][4]); p.put(hem, 'c9ab68'); p.put({q for q in hem if q[0] > 29}, '97794f')
    # the marsh, climbing in
    vine(p, (37.5, 46), (36, 38), (38, 30), (36, 24)); vine(p, (11.5, 46), (12.6, 38), (10.6, 30))
    reeds(p, [(9, 10, 34, 2), (7.4, 9, 30, 1), (5, 2.8, 33, 2), (6.4, 5.6, 26, 1), (5.4, 3.8, 39, 0), (8, 7.6, 38, 0)], [(5, 22), (8, 28)]); reeds(p, [(43, 45, 38, 2), (41, 42, 35, 1), (42, 40.6, 41, 0)], [])
    # the doorstep, swept; the broom; a candle in a cup he is fond of
    p.rows(16, 45, ['aaaaaaaaaaaaaabb', 'bbcbbbbbbcbbbbcc'], dict(zip('abc', STONE)))
    p.rows(20, 35, ['...wv....', '...wv....', '..awvb...', '.aaaaab..', 'akkakkbbb', 'akkakkb.b', 'aaakaabbb', '.aaaabb..', '..a.a.b..'], dict(w='dd7a62', v='a8484a', a='f3eedd', b='b9b0b4', k='241a2e'), None)
    p.rows(33, 30, ['..a.'] * 10 + ['.ab.', '.rr.', 'yyyz', 'yyyz', 'yzyz', 'yzyz'], dict(a=WOOD[1], b=WOOD[2], r='b5504a', y='e0b85a', z='b0843f'))
    p.notes.update(lamp=[23, 33], door=[18, 29], flaps=[[17, 7, 10, 7]])
    p.shine.update({(23, 34): 'baffb0', (24, 34): 'baffb0', (23, 33): 'f6ffe4', (24, 33): 'f6ffe4', (23, 32): 'd8ffc4', (24, 31): 'a8f0a8'})
    g = (24, 36); p.glow(d, g, 15); p.glow(l, g, 17); p.glow(r, g, 17); p.glow(w, g, 20, 1); p.glow(t, g, 24, 1); p.glow(v, g, 20, 1)
    return p

def bandit():
    p = Pic()
    # a spar on two forked stakes, and the dark behind
    p.put(poly((6.4, 27.4), (12, 24.4), (12, 27), (6.4, 30)), WOOD[1]); p.put(poly((6.4, 28.8), (12, 25.8), (12, 27), (6.4, 30)), WOOD[3]); p.put({(6, 28), (6, 29)}, WOOD[0])
    d = p.lay(Cloth(fill([(26, 22, 1), (34.6, 15, 1), (35, 47, 1), (26, 47, 1)]), INSIDE))
    p.rows(27, 38, ['...ab...', '..abbc..', '...dd...', '..abbc..', '.abbbbc.', 'aabbbbcc', 'abbbbbcc', 'abbbbbcc', '.bbbbcc.'], dict(a='e4c48c', b='bd9360', c='85614a', d='7c3f3c'), None)
    lantern(p, 29, 27)
    p.rows(33, 9, ['ab..bc', 'abc.bc', '.abbc.'] + ['..abc.'] * 35, dict(a=WOOD[0], b=WOOD[1], c=WOOD[3]))
    # the oilcloth, thrown over the spar and pegged down towards the road
    s = Cloth(fill([(8.6, 27.6, 1), (10, 25), (15, 22.8), (21, 20.4), (27, 16.6), (32, 13.4), (35, 12.8, 1), (35.6, 16.4, 1), (31.8, 20.2), (27.8, 27), (25.8, 36), (26.2, 47, 1), (7.8, 47, 1), (9, 38)]), OIL, 2)
    s.add(brush([(9, 27.6), (21, 23.6), (34, 15.4)], 1.4, 2, 1.4), 1); s.add(brush([(34.4, 16), (26, 24), (23.6, 34), (23.8, 46)], .4, 2, 2.6), 1)
    s.add(brush([(10.4, 25.4), (21, 21.4), (34, 13.6)], 1.4, 2, 1.6), -1); s.add(brush([(33, 17.4), (26, 23.4), (16, 28.6)], .4, 2, 1), -1); s.add(brush([(33.4, 18.6), (27.6, 25), (25, 34), (25, 46)], .4, 1.4, 1.4), -1); s.add(brush([(10, 29.6), (10.2, 38), (9, 46)], 1, 2, 2), -1)
    s.add(brush([(14, 38), (13.6, 42), (13, 46)], .6, 2, 2.4), 1); s.add(brush([(20, 38), (20.4, 42), (20.4, 46)], .6, 2, 2.4), 1); s.add(brush([(17.4, 38), (17, 42), (16.8, 46)], .6, 2, 2.4), -1)
    p.lay(s, OIL[0][4]); p.rows(32, 13, ['.aab', 'abbc', 'bcc.'], dict(zip('abc', ROPE)), None)
    for q, c, l, h in ((((18.4, 23.6), (23.6, 22), (24.6, 27), (19.4, 28.4)), '7c8aa0', '525f78', [(18, 24), (21, 22), (25, 26)]), (((18.6, 39), (23.6, 38.4), (24, 43.6), (19.2, 44)), 'a8784e', '74503f', [(18, 41), (21, 37), (24, 40)])):
        m = poly(*q); p.put(near(m) & s.m, OIL[0][4]); p.put(m, c); p.put(m - shift(m, -1, -1), l)
        for x, y in h: p.put({(x, y), (x, y + 1)}, 'd9c79a', s.m)
    # the slit, and whoever is watching the road through it
    k = fill([(9.6, 34, 1), (12.4, 31.2), (20, 30), (24.4, 31.6, 1), (21.6, 35.4), (13, 36.8)]); p.put(near(k), OIL[0][4], s.m); p.put(k, DARK); p.put(shift(k, 0, 1) - k, OIL[0][1], s.m)
    for x in (12, 18): p.shine.update({q: 'fff3b0' for q in p.rows(x, 32, ['wwkw', 'wwkw', '.wv.'], dict(w='fff8dc', v='d9c8a8', k='241a2e'), None) if p.px[q] != '241a2e'})
    # a cheese nobody will ever find
    p.rows(2, 37, ['....bbww....', '..ybbwwbby..', '.yywwbbwwyy.', 'yyywwbbwwyyy', 'oyybbwwbbyyo', 'ooyybbwwyyoo', 'oOooywwbooOo', 'oOOoooboooos', '.ooooOOooss.', '...ssssss...'], dict(y='ffe48a', o='f0b441', O='a9672f', s='c98436', w='f8f4ea', b='6f8fc0'))
    # his scarf, half done, and the wool for the rest
    p.rope(stroke((38.4, 13), (42, 22), (45.4, 45)), ROPE[1]); p.rows(44, 43, ['ab', 'bc', 'bc', '.c'], dict(zip('abc', WOOD)))
    p.rows(40, 22, ['rrrrs', 'rrrrs', 'ccccd', 'ccccd', 'rrrrs', 'rrrrs', 'yyyyz', 'yyyyz', 'rrrrs', 'rrrrs', 'ccccd', 'ccccd', 'r.r.s'], dict(r='d2524c', s='96343f', c='f8e8c4', d='c4a68a', y='eab24c', z='ad7538'))
    p.rows(39, 17, ['a.....a', 'b.....b', '.b...b.', '..b.b..', '.cbbbc.'], dict(a='fff0c8', b='d2a56c', c='9a7050'), None)
    p.rows(39, 42, ['.rr.', 'rRrs', 'rrRs', '.ss.'], dict(r='d2524c', R='f08a72', s='96343f'))
    p.notes.update(flaps=[[39, 23, 7, 13]], door=[26, 34])
    g = (30, 30); p.glow(d, g, 15); p.glow(s, g, 17, 1)
    return p

def traveller(snow=False):
    p = Pic()
    # a ridge pole, and one good slope of canvas somebody took a bite out of
    p.put(poly((10, 13), (42, 10.7), (42, 13.7), (10, 16)), WOOD[1]); p.put(poly((10, 14.8), (42, 12.5), (42, 13.7), (10, 16)), WOOD[3]); p.put(poly((9.4, 13), (11, 13), (11, 16), (9.4, 16)), WOOD[0])
    bite = {(x, y) for x, deep in enumerate((16, 18, 19, 19, 18, 17, 18, 19, 19, 18, 16), 22) for y in range(8, deep)}
    s = Cloth(fill([(14.8, 12, 1), (20, 12.6), (25, 12.4), (29, 11.6), (33.8, 10.6, 1), (35.2, 22), (36.8, 34), (39.2, 47, 1), (32, 46.6), (24, 47), (15, 46.6), (8.8, 47, 1), (11.4, 34), (13.4, 22)]) - bite, OCHRE)
    s.add(fill([(31.6, 9), (36, 9), (41, 48), (35.6, 48), (33.8, 28)]), 1); s.add(brush([(15, 13), (19, 14), (23, 14)], 1, 2, 2), 1)
    s.add(brush([(15, 18), (13.4, 30), (10, 46)], 1.4, 2, 2), -1); s.add(brush([(23, 20.4), (27, 22), (31, 20)], .6, 1.6, .6), -1)
    s.add(brush([(16.6, 15), (18, 23), (16.6, 34), (13.6, 46)], .6, 1.6, 2), 1); s.add(brush([(18.6, 16), (20.4, 23), (19.4, 31)], .4, 1.8, .6), -1)
    s.add(brush([(15.4, 14), (20.4, 20.4), (25, 25)], .4, 1.4, 1), 1); s.add(brush([(33, 14), (31.6, 20.6), (27.4, 25)], .4, 1.6, 1), 1); s.add(brush([(35, 20), (36, 33), (38, 46)], .4, 1.4, 1.4), 1)
    s.add(brush([(33.4, 31), (34.6, 38), (35.6, 46)], .4, 1.2, 1), -1)
    for m in (stroke((12, 24.6), (17, 25.4), (22.6, 24.2)), stroke((10, 33.4), (14.6, 33.8), (20, 32.4))): s.add(shift(m, 0, 1), -1); s.add(m, 2)
    p.lay(s); p.sky |= {q for q in bite if q[1] > 15}; p.put(near(bite) & s.m, OCHRE[0][4])
    # the door: one side rolled and strapped, the other hanging by its last tie
    d = p.lay(Cloth(fill([(25.4, 24.6, 1), (31, 32), (35, 47, 1), (17, 47, 1), (21, 33)]), INSIDE), OCHRE[0][4]); lantern(p, 23, 32, ['.b.', 'bBb', 'yYo', 'yYo', 'bBb'])
    p.put(fill([(25, 47, 1), (25.6, 42.6), (28, 40.4), (31, 40), (33.6, 42.4), (35, 47, 1)]) & d.m, DARK)
    p.rows(18, 39, ['..aaaa..', '.abbbba.', 'abcaacba', 'abacbaca', 'abaccaba', 'bcbaabcb', '.cccccc.'], dict(a='8fb9b4', b='5c8a92', c='3d5a70'), None)
    e = p.rows(*((27, 40) if snow else (28, 42)), ['ww.ww', 'wk.wk'], dict(w='f6e58a', k='7a5a2a'), None); p.shine.update({q: 'fff07a' if p.px[q] == 'f6e58a' else 'c8862a' for q in e})
    q = Cloth(brush([(24.4, 25.4), (19.6, 33.6), (15.8, 45.2)], 1.6, 3, 3.2), OCHRE, 1); q.add(brush([(25, 26.8), (20.8, 34.4), (17.2, 45.6)], .4, 1.2, 1.4), 1); q.add(brush([(23.6, 25.4), (18.4, 33.6), (14.6, 45)], .4, 1.2, 1.4), -1); p.lay(q, OCHRE[0][4])
    for x, y in ((18, 32), (15, 40)): p.rows(x, y, ['ab.', '.bc'], dict(zip('abc', LEATHER)), None)
    m = p.rows(26, 25, ['ab......', 'abb.....', 'abbb....', 'abbbb...', 'cabbbb..', 'cabbbbb.', '.cabbbbb', '.cabbbb.', '.cabbb..', '.cabbbb.', '.ccabbbb', '..cabbbb', '..cab.bb', '..cb...b', '..b.....'], dict(a=OCHRE[0][0], b=OCHRE[0][1], c=OCHRE[0][2]), OCHRE[0][4])
    rag = Cloth(m, OCHRE); rag.t = {k: OCHRE[0].index(p.px[k]) for k in m}; p.of.update(dict.fromkeys(m, rag))
    # a patch sewn on with care, long before all this
    p.rows(29, 21, ['aaaab', 'abbbb', 'abbbb', 'abbbc', 'bbbcc'], dict(a='8fb9b4', b='5c8a92', c='45697c'), OCHRE[0][4])
    p.put({(29, 20), (31, 20), (33, 20), (28, 22), (28, 24), (34, 22), (34, 24), (30, 26), (32, 26)}, OCHRE[0][0])
    # three muddy feet that went straight over the top
    for x, y in ((12, 35), (14, 27), (17, 18)): p.rows(x, y, ['.m.m.', 'm...m', '.mmm.', '.mmm.'], dict(m='7a4a3c'), None)
    # leather where it wears
    for m in (poly((14, 10), (20.6, 10), (13.6, 19.6)), poly((36, 9), (36, 19), (29.8, 9)), poly((8.8, 47), (10.2, 40.6), (14.6, 47)), poly((39.2, 47), (34.6, 47), (38, 40))):
        m &= s.m; p.put(near(m) & s.m, OCHRE[0][3]); p.put(m, LEATHER[1]); p.put(m - shift(m, 1, 1), LEATHER[0])
    # a rope still pegged, a stick still leaning
    p.rope(stroke((10, 16), (7, 29), (4.4, 34) if snow else (3.6, 44)), ROPE[1])
    if not snow: p.rows(2, 43, ['ab.', '.bb', '.bc', '..c'], dict(zip('abc', WOOD)))
    else:
        c = Cloth(fill([(9, 13.6), (10.8, 11.4), (15, 10), (20, 10.6), (25.4, 8.8), (30, 9.4), (36, 7.8), (41.4, 8.6), (42.6, 11, 1), (39, 12), (35.4, 14.4), (35.2, 17.6), (32.4, 16.8), (30, 19), (27.6, 19.6), (25.8, 23), (22.8, 20), (20.4, 20.6), (17.6, 24.6), (15.4, 22.4), (13.2, 23), (13.6, 16.4), (12.6, 14.8), (9.4, 14.6, 1)]), SNOW, 0)
        c.add(brush([(13.4, 21), (15.6, 20.6), (17.6, 23), (20.4, 19.4), (22.8, 18.8), (25.8, 21.6), (27.6, 18.4), (30, 17.8), (32.4, 15.6), (35.4, 16.4)], 1.6, 2.6, 1.6), 1); c.add(brush([(13.4, 23), (15.4, 22), (17.6, 24.4), (20.4, 20.6), (22.8, 20), (25.8, 22.8), (27.6, 19.6), (30, 19), (32.4, 16.8), (35.4, 17.6)], 1, 1, 1), 1)
        c.add(brush([(9.6, 14.4), (12, 14), (14, 15)], .8, 1.2, .8), 1); c.add(brush([(20, 11.4), (23, 13), (28, 13.4)], .4, 1.6, .4), 1); c.add(brush([(30, 10.4), (35, 11.8), (41.8, 10.8)], .4, 1.6, 1), 1); p.lay(c, SNOW[0][4])
    low = 3 if snow else 0; m = poly((38.6, 28 + low), (40.6, 28 + low), (45, 46.6 + low), (43, 46.6 + low)); p.put(near(m), OUT, set(p.px) - p.bare); p.put(m, WOOD[1]); p.put(m - shift(m, 1, 0), WOOD[0]); p.rows(38, 23 + low, ['.aab.', 'abcbb', 'ab..c', 'ab...', 'ab...'], dict(zip('abc', WOOD)))
    p.rows(38, 14, ['..d..', '.d.d.', 'd...d', 'aabbc', 'abbcc', '.bcc.'], dict(zip('abcd', IRON))); p.sky |= {(40, 15), (39, 16), (40, 16), (41, 16)}
    if snow:
        # drifted up to the knees, its foot uneven (flat, it looked cut off on a path); the peg wears the mitten
        p.rows(3, 34, ['ab', 'ab', 'ab', 'ab', 'ab', 'ab', 'bb'], dict(a=WOOD[1], b=WOOD[2])); p.rows(1, 27, ['..rrr..', '.rRrrs.', '.rRrrss', '.rrrrsr', '.rrrrrs', '.rrrss.', '.wwwwv.', '.wwwvv.'], dict(r='d2524c', R='f08a72', s='96343f', w='fff3dc', v='d3b8a4'))
        p.rows(38, 24, ['.www.', 'wwwvv'], dict(w=SNOW[0][0], v=SNOW[0][2]))
        g = fill([(1.4, 45), (5, 41), (10, 36), (14, 37), (18, 41.4), (23, 44.4), (30, 44.4), (34.4, 40.4), (38, 36.4), (42, 40), (45.4, 45), (46.6, 47), (44.6, 48.4), (37, 48.4), (32, 46.9), (24, 46.8), (17, 48), (9, 47.8), (3.6, 46.8)]); w = Cloth(g, DRIFT, 0)
        w.add(brush([(2, 46), (10, 41), (18, 46), (28, 47), (36, 42), (46, 46)], 3, 5, 3), 1); w.add(brush([(12, 47.6), (22, 47.4), (34, 47.6)], .6, 1.4, .6), 1); p.lay(w, SNOW[0][3]); p.bare |= g
        for x, y in ((21, 45), (25, 44), (30, 45)): p.rows(x, y, ['aa'], dict(a=SNOW[0][2]), None); p.bare |= g
        p.glow(w, (25, 42), 8)
    p.notes.update(door=[18, 34], flaps=[[26, 34, 8, 6]])
    g = (24, 35); p.glow(d, g, 15); p.glow(s, g, 19, 1); p.glow(q, g, 16, 1); p.glow(rag, g, 17, 1)
    return p

def traveller_snow(): return traveller(True)

TENTS = dict(pirate=pirate, yeti=yeti, grave=grave, bandit=bandit, traveller=traveller, traveller_snow=traveller_snow)

if __name__ == '__main__':
    os.makedirs(f'{HERE}/out', exist_ok=True); notes, art = {}, {}
    for n, draw in TENTS.items():
        p = draw(); day, lit = art[n] = p.image(), p.image(True); notes[n] = p.notes
        assert set(day.getchannel('A').getdata()) == {0, 255} and all(day.getpixel(q)[3] for q in p.shine) and not any(q[1] < 1 for q in p.px), n
        day.save(f'{HERE}/out/{n}.png'); lit.save(f'{HERE}/out/{n}_lit.png')
    json.dump(notes, open(f'{HERE}/out/road.json', 'w'), indent=1)
