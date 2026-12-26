"""Five friends' tents for Pixelheim, 48 x 48, foot on the last row: Sela's, Mabel's, the fair's two and Iva's.
`python friends.py` draws them into out/ (by day, and what shines at night), with out/friends.json."""
import json, math
from pathlib import Path
from PIL import Image, ImageDraw

HERE = Path(__file__).resolve().parent
N = 48
OUT = '2e2036'
TILT = .3  # how far above we stand: a ring's depth to its width
TONES = {  # five tones a cloth or a thing, light to dark: lights warmer, shades towards purple
    'cream': ['fff3d2', 'f0dcb0', 'd3b896', 'a58a86', '6f5c74'],
    'linen': ['fffdf2', 'e9ebe8', 'c3cbd9', '959cbc', '676a94'],
    'canvas': ['f7efda', 'ded4be', 'bbafa8', '8d8290', '605873'],
    'blue': ['a7c0d2', '7f9cbc', '61799f', '4b5b85', '3a4166'],
    'red': ['f28a62', 'd84e42', 'b03642', '7d2742', '50203d'],
    'teal': ['86dcc0', '40b3a2', '2b8890', '2a6079', '2b3f61'],
    'gold': ['fff0a2', 'f3c44e', 'ce8d36', '945830', '5e3436'],
    'wood': ['e2b070', 'ba8148', '8d5b36', '653f32', '45293a'],
    'leaf': ['b9dd64', '76b04a', '43884a', '2c624e', '264551'],
    'iron': ['bcc0cf', '8a8ea6', '5e607c', '42405c', '302b45'],
    'room': ['f2a552', 'c87542', '93503c', '643440', '412538'],
    'pink': ['ffc3b4', 'ee8f8e', 'c4647c', '8b4569', '5a3055'],
    'plum': ['b79ad6', '8f6fb6', '6b4f93', '4d3870', '382a52'],
}
GLOW = {  # the same at night, lit from inside: nearest the lamp to furthest
    'cream': ['fff7c8', 'ffe392', 'fcbd61', 'e18d4e', 'b2624f', '7d4553'],
    'linen': ['fffbd8', 'ffeaa4', 'fbca74', 'dc9a62', 'aa6c62', '754d64'],
    'canvas': ['fff5c4', 'ffdf8e', 'f7b860', 'd8894f', 'a96050', '764556'],
    'blue': ['cfd9a4', 'a9b48c', '8a8f80', '6f6f78', '585470', '473f60'],
    'red': ['ffa160', 'f77548', 'd85440', 'aa3b40', '7d2f42', '57283f'],
    'teal': ['b8f0a2', '7fd092', '55a887', '3f7f7c', '34586b', '2e3e58'],
    'gold': ['fff3a0', 'ffd65c', 'f0a748', 'c0713f', '844842', '5a3446'],
    'leaf': ['dcec7e', 'a9cc5c', '7a9e52', '5a7550', '46554f', '3a4052'],
    'pink': ['ffd9a8', 'ffae82', 'ea8268', 'b85c5c', '864658', '5c3650'],
    'wood': ['ffd98c', 'f5ae5c', 'c67c45', '8f543c', '633c3f', '452c40'],
    'plum': ['e6bfc4', 'c194ae', '966c92', '6d4f78', '503d64', '3a3056'],
    'room': ['ffeda6', 'ffcb68', 'f7a04b', 'cf6f41', '91473f', '5e3141'],
}

def rgba(c): return tuple(int(c[i:i + 2], 16) for i in (0, 2, 4)) + (255,)

def curve(pts, closed=True, k=12):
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

def fill(pts):
    S = 8
    im = Image.new('L', (N * S, N * S)); ImageDraw.Draw(im).polygon([(x * S, y * S) for x, y in curve(pts)], fill=255)
    d = im.resize((N, N), Image.BOX).load()
    return {(x, y) for x in range(N) for y in range(N) if d[x, y] >= 128}

def stroke(pts):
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

def brush(pts, a, b, c):
    """A tapered stroke, its widths at the start, the middle and the end: a fold, a crease."""
    S = 8; im = Image.new('L', (N * S, N * S)); d = ImageDraw.Draw(im); path = curve(pts, False, 24)
    for i, (x, y) in enumerate(path):
        t = i / (len(path) - 1); w = (a * (1 - t) * (1 - 2 * t) + 4 * b * t * (1 - t) + c * t * (2 * t - 1)) / 2
        if w > 0: d.ellipse(((x - w) * S, (y - w) * S, (x + w) * S, (y + w) * S), fill=255)
    d = im.resize((N, N), Image.BOX).load()
    return {(x, y) for x in range(N) for y in range(N) if d[x, y] >= 128}

def box(x, y, w, h): return {(i, j) for i in range(x, x + w) for j in range(y, y + h)}

def near(m): return {(x + a, y + b) for x, y in m for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1))} - set(m)

class Pic:
    def __init__(s):
        s.px, s.thin = {}, {}  # (x, y): a colour, or (stuff, tone); thin things (ropes) have no outline and hang behind
        s.lit, s.out = {}, set()  # what shines at night; what stands outside the cloth, which the lamp inside does not light
    def put(s, m, stuff, tone=None, on=None):
        for p in m:
            if on is None or p in on: s.px[p] = stuff if tone is None else (stuff, max(0, min(4, tone)))
    def rows(s, x, y, text, pal, out=True, light={}, line=None):
        """Hand-set pixels: a letter is a colour of `pal`, a dot is nothing; `light` gives those that shine, `line` a colour round the whole."""
        if line: s.put(near({(x + i, y + j) for j, r in enumerate(text) for i, ch in enumerate(r) if ch != '.'}), line, on=set(s.px))
        for j, r in enumerate(text):
            for i, ch in enumerate(r):
                if ch == '.': continue
                q = (x + i, y + j); s.px[q] = pal[ch]; s.lit.pop(q, None); (s.out.add if out else s.out.discard)(q)
                if ch in light: s.lit[q] = light[ch]
    def shade(s, m, by=1):
        """The cloths of `m`, `by` tones darker."""
        for p in m:
            c = s.px.get(p)
            if isinstance(c, tuple): s.px[p] = (c[0], max(0, min(4, c[1] + by)))
    def tidy(s, m):
        """No lone pixel left where the folds cross the stripes."""
        for x, y in sorted(m):
            q = [s.px[x + a, y + b] for a, b in ((0, 1), (0, -1), (1, 0), (-1, 0), (1, 1), (-1, -1), (1, -1), (-1, 1)) if (x + a, y + b) in m]
            if q and s.px[x, y] not in q: s.px[x, y] = max(q[:4], key=q[:4].count)
    def image(s):
        im = Image.new('RGBA', (N, N)); here = lambda p: 0 <= p[0] < N and 0 <= p[1] < N
        for p, c in {**s.thin, **{p: OUT for p in near(s.px)}, **s.px}.items():
            if here(p): im.putpixel(p, rgba(c if isinstance(c, str) else TONES[c[0]][c[1]]))
        return im
    def night(s):
        im = Image.new('RGBA', (N, N))
        for p, c in s.lit.items():
            if p in s.px: im.putpixel(p, rgba(c))
        return im

class Ring:
    """Cloth hung in a ring, seen from the front and a little above. `at`: where each pixel lies on it, t down its
    profile (0 to 1) and a round it in degrees (0 to the front, -90 its left edge). Profile: (radius, height) points."""
    def __init__(s, prof):
        s.line, s.at = curve(prof, False, 60), {}
        for x in range(N):
            d = x + .5 - N / 2; ys = [(y + TILT * math.sqrt(r * r - d * d), i, r) for i, (r, y) in enumerate(s.line) if r > abs(d)]
            for y in range(N if ys else 0):
                e, i, r = min((abs(q - y - .5), i, r) for q, i, r in ys)
                if e < .3: s.at[x, y] = (i / (len(s.line) - 1), math.degrees(math.asin(d / r)))
    def dot(s, t, a):
        r, y = s.line[round(t * (len(s.line) - 1))]
        return N / 2 + r * math.sin(math.radians(a)), y + TILT * r * math.cos(math.radians(a))
    def seam(s, a, top=0): return stroke([s.dot(top + (1 - top) * i / 6, a) for i in range(7)]) & set(s.at)
    def where(s, f): return {p for p, (t, a) in s.at.items() if f(t, a)}

def glow(p, x, y):
    """The cloth lit from inside: rings of light round (x, y), each fold or patch as much darker as it is by day."""
    for q, c in p.px.items():
        if q in p.lit or q in p.out or c[0] not in GLOW: continue
        d = math.hypot(q[0] + .5 - x, q[1] + .5 - y); k = sum(d > r for r in (8, 12, 16, 21)) + max(0, c[1] - 1)
        if k < 6 and d <= 27: p.lit[q] = GLOW[c[0]][k]

# ---------------------------------------------------------------- the tents
def gores(ring, seams, base):
    """Broad cloths between seams, each sagging: a crease of shade at the left seam that dies out towards the eave, light where it climbs to the right one."""
    tone = {}
    for q, (t, a) in ring.at.items():
        i = sum(a > g for g in seams[1:-1]); u = (a - seams[i]) / (seams[i + 1] - seams[i])
        tone[q] = max(0, min(4, base[i] + (u < .42 - .3 * t) - (u > .98 - .24 * t)))
    return tone

def scallops(rim, wide, deep=.55, off=.5):
    """The hanging edge of a roof, cut in tongues `wide` degrees across."""
    return rim.where(lambda t, a: t <= deep + (1 - deep) * math.sqrt(1 - ((a / wide + off) % 1 * 2 - 1) ** 2))

def rope(p, a, b):
    """A guy rope from `a` to its peg at `b`: one pixel wide, no outline."""
    x, y = b; s = 1 if a[0] > x else -1
    for q in stroke([a, b]): p.thin[q] = ('wood', 1 if s > 0 else 2)
    for q, c in (((x, y), 0), ((x, y + 1), 0), ((x - s, y), 3), ((x - s, y + 1), 3), ((x, y + 2), 3)): p.thin[q] = ('wood', c)

PAL = {k + str(i): (v, i) for k, v in dict(c='cream', l='linen', v='canvas', b='blue', r='red', t='teal', g='gold', w='wood', f='leaf', i='iron', d='room', p='pink', m='plum').items() for i in range(5)}
FLAME = dict(y='ffe27a', w='fffbe0', z='ffc04e')  # a lantern's glass, lit
def pal(text): return {e[0]: PAL[e[2:]] if e[2:] in PAL else e[2:] for e in text.split()}

def sela():
    p = Pic()
    wall = Ring([(13.6, 22), (14, 32), (15.2, 42.2)]); roof = Ring([(1.3, 8), (2.7, 10.6), (5, 13.6), (8.3, 16.7), (12.2, 19.5), (16, 21.8)]); rim = Ring([(16, 21.8), (16.1, 27.2)])
    for q, (t, a) in wall.at.items(): p.px[q] = ('cream', 1 if a < 40 else 2 if a < 62 else 3)
    p.put(wall.seam(52, .3), 'cream', 3)
    # the door, a warm room behind it, a bed made up on the ground
    p.rows(18, 31, ['444444444444', '444444444444', '444333333444', '443332233344', '433322223334', '333221122233', '332210012223', '3221001rrrrr', '3wwww11ttttt', 'wwwwwx1rrrrr', 'xwwwxx2sssss', 'mnmnmnmnmnmn', 'mnmnmnmnmnmn', 'kkkkkkkkkkkk', '333333333333', 'abaaaaaaaaab', '444444444444'],
           pal('a:g2 b:w1 4:d4 3:d3 2:d2 1:d1 0:d0 w:l0 x:l2 r:r1 s:r2 t:g1 m:l0 j:l2 n:b1 k:b2'), False)
    # its flap, tied back
    p.rows(14, 30, ['2001001203', '200100120d', '20010012d.', '2001002d..', '200102d...', '20012d....', '2012d.....', '1012d.....', 'rrrd......', 'rsrd......', '1012d.....', '10121d....', '10121d....', '110121d...', '110121d...', '110121d...', '110121d...'],
           pal('0:c0 1:c1 2:c2 3:c3 d:c4 r:r1 s:r2'), False)
    p.put({(30, y) for y in range(31, 46)}, 'cream', 0)
    # the roof, one of its cloths the quilt of the best bed
    seams = (-90, -64, -14, 20, 56, 90)
    for q, k in gores(roof, seams, (0, 1, 0, 1, 2)).items(): p.px[q] = ('cream', k)
    squares = [('pink', 1), ('blue', 1), ('red', 1), ('blue', 1), ('red', 1), ('gold', 1), ('gold', 1), ('pink', 1), ('blue', 1), ('red', 1), ('blue', 0), ('leaf', 1)]
    for q in roof.where(lambda t, a: -64 < a < -14 and t > .3):
        t, a = roof.at[q]; p.px[q] = squares[sum(t > k for k in (.5, .68, .85)) * 3 + (a > -47) + (a > -31)]
    for g in seams[1:-1]: p.put(roof.seam(g), 'cream', 3)
    p.tidy(set(roof.at))
    p.rows(29, 18, ['.0004', '40004', '4000.'], pal('0:p0 4:c4'), False)
    # the valance, one of its tongues new
    red = scallops(rim, 18, .45)
    p.shade({(x, y + d) for x, y in red for d in (1, 2)} & set(wall.at) - red, 2)
    for q in red: t, a = rim.at[q]; p.px[q] = ('blue' if 27 < a < 45 else 'red', (0 if t < .2 else 1 if a < 27 else 2))
    p.put({(x, y) for x, y in red if (x, y + 1) not in red}, 'red', 3)
    # the inn's sign, a corner of it burnt
    p.rows(30, 31, ['.i.....i.', 'eaaaakk..', 'abbbbkkk.', 'awbbbbkkk', 'awbbbbbbc', 'awwwrrrbc', 'awrrrrrwc', 'awwwwwwwc', 'awbbbbbwc', 'eccccccce'], pal('i:i2 e:w4 a:w1 b:w3 c:w2 w:c0 r:r1 k:2e2036'),
           light=dict(e='452c40', a='c67c45', b='633c3f', c='8f543c', w='fcbd61', r='d85440'))
    # the lantern on its hook
    p.rows(9, 31, ['..i..', '.oio.', 'oiiio', 'oywyo', 'oyyzo', 'ojjjo', '.ooo.'], pal('i:i1 o:i4 j:i2 y:g0 w:fffbe6 z:g1'), light=FLAME)
    # a child's boots, left by the door
    p.rows(31, 42, ['.aa.aa.', '.rr.ss.', '.rr.ss.', '.rrrsss', 'fffffff'], pal('a:p0 r:r1 s:r2 f:r4'))
    # a wooden spoon for a flagpole, a dishcloth for a flag
    p.rows(21, 3, ['.aaa.', 'accba', 'accba', '.abb.', '..b..'], pal('a:w0 b:w1 c:w2'))
    p.rows(23, 7, ['brrrr.', 'bcrcrr', 'brrrr.'], pal('b:w1 r:r1 c:c0'))
    rope(p, (9, 27), (3, 44)); rope(p, (39, 27), (44, 44))
    glow(p, 23, 38)
    return p, dict(flaps=[[25, 6, 7, 4], [14, 40, 7, 7]], lamp=[11, 35], smoke=None, door=[19, 29])

def mabel():
    p = Pic(); right = lambda y: 35 + 4.4 * max(0, (y - 9) / 15) ** 1.5; left = lambda y: 47 - right(y)
    ridge = lambda x: 8.6 + 3 * (1 - ((x + .5 - 23.5) / 11.5) ** 2)
    # the front: a hatch with its plank, canvas below it, a door
    p.put(box(8, 25, 32, 22), 'room', 4)
    p.put(box(11, 33, 15, 5), 'room', 3)
    p.rows(9, 40, ['3333333333333333333', '1211112111121111211', '1211112111121111211', '1211112111121111211', '1211112111121111211', '1111112111121111211', 'bbbbbbbbbbbbbbbbbbb'], pal('1:v1 2:v2 3:v3 b:b2'), False)
    for x in (8, 27, 38): p.put(box(x, 26, 1, 21), 'wood', 1); p.put(box(x + 1, 26, 1, 21), 'wood', 3)
    p.rows(10, 28, ['00000000r000000r0', '11111111r111111r1', '22222222s222222s2'], pal('0:v0 1:v1 2:v3 r:b2 s:b3'), False)
    p.rows(8, 38, ['aaaaaaaaaaaaaaaaaaaa', 'bbbbbbbbbbbbbbbbbbbb'], pal('a:w0 b:w2'), False)
    p.rows(33, 28, ['..0123', '...012', '...012', '....12', '....12', '....rr', '....12', '...012', '...012', '...012', '...012', '...012', '...012', '...012', '...012', '...012', '...012', '...012', '...012'], pal('0:v0 1:v1 2:v2 3:v3 r:b2'), False, line=('room', 4))
    # the roof, slung between two poles: its blue bands sag with it
    roof = {(x, y) for x in range(N) for y in range(8, 25) if left(y) <= x + .5 <= right(y) and y + .5 > ridge(x)}
    for x, y in roof:
        u = (x + .5 - left(y)) / (right(y) - left(y)); h = (y + .5 - ridge(x)) / (24.6 - ridge(x))
        fold = h < .13 or any(0 < u - f < w * (1 - h / k) for f, w, k in ((.03, .07, .9), (.3, .07, .75), (.5, .07, .55), (.84, .08, .95)))
        p.px[x, y] = ('blue' if .3 < h < .37 or .45 < h < .69 or .77 < h < .84 else 'canvas', (u > .62) + (u > .92) + fold)
    p.tidy(roof)
    for x in range(8, 40):
        d = round(math.sin(math.pi * ((x - 8) / 19 if x < 27 else (x - 27) / 12)) * 1.1)
        for y in range(24, 27 + d): p.px[x, y] = ('blue', 2 + (x > 28)) if y == 26 + d else ('canvas', (x > 28) + (y >= 25 + d))
        if d == 0: p.px[x, 27] = ('room', 4)
    for x in (12, 34): p.rows(x, 6, ['a.', 'ab', 'ab'], pal('a:w0 b:w2'))
    # the stovepipe
    p.rows(22, 2, ['..eee....', 'eabbbce..', '.ddddd...', '..abc....', '..abc....', '..aabc...', '...aabcc.', '....aaabc', '......abc', '......abc', '......abc', '......abc', '......abc', '......abc', '.....ddddd'], pal('a:i0 b:i1 c:i2 d:i3 e:i1'))
    # what hangs, what stands on the plank
    p.rows(10, 28, ['r.....r', 's.....s', 'r.....r', 'sr...rs', '.srsrs.'], pal('r:p1 s:r2'), False)
    p.rows(19, 27, ['..j..', '..j..', '.abb.', 'abiic', 'biiic', '.ccc.'], pal('i:i3 j:i3 a:i0 b:i1 c:i2'))
    p.rows(10, 34, ['.aab.....', 'abbbcaab.', 'bbcbabbbc', 'cccccbbcc'], pal('a:g1 b:g2 c:g3'), False)
    p.rows(19, 32, ['......w.', '......w.', '.aaaawa.', 'cbbbbbcc', '.abbbcc.', '..bccc..'], pal('a:d0 b:d1 c:d2 w:w0'), light=dict(a='fcbd61', b='cf6f41', c='91473f', w='f5ae5c'))
    # the slate: turnip, again
    p.rows(19, 40, ['fffffff', 'fgkgkgf', 'fkgggkf', 'fwwwwwf', 'fkwwwkf', 'fkkwkkf', 'fffffff'], pal('f:w2 g:f0 w:l0 k:i4'))
    # the cat, who has seen the sausages
    p.rows(11, 38, ['b...b...', 'bb.bb...', 'bbbbb...', 'abbbb...', '.bbb...b', 'abbbb..b', 'abbbbb.b', 'abbbbbbb', 'abbbbbb.'], pal('a:i3 b:2e2036'))
    # in the door a lantern, a sack of flour
    p.rows(30, 28, ['.i.', 'iii', 'ywy', 'yyz', 'iii'], pal('i:i2 y:g0 w:fffbe6 z:g1'), light=FLAME)
    p.rows(30, 40, ['.ab..', '..c..', '.aab.', 'aaabb', 'aabbb', 'aabbc', 'aabbc'], pal('a:c1 b:c2 c:c3'), False)
    rope(p, (8, 25), (3, 44)); rope(p, (40, 25), (44, 44))
    glow(p, 28, 32)
    return p, dict(flaps=[[35, 34, 4, 13]], lamp=[31, 30], smoke=[25, 2], door=[29, 35])

def striped(p, ring, seams, two, base):
    """A ring of broad stripes, each a cloth of its own."""
    for q, k in gores(ring, seams, base).items(): p.px[q] = (two[sum(ring.at[q][1] > g for g in seams[1:-1]) % 2], k)
    for g in seams[1:-1]: p.shade({q for q in ring.seam(g) if p.px[q][1] < 3})
    p.tidy(set(ring.at))

def trimmed(p, wall, rim, seams, two, base, wide, off):
    """A marquee's hanging edge: tongues in the stripes' other colour, gold above and below, its shadow on the wall."""
    edge = scallops(rim, wide, .5, off)
    p.shade({(x, y + d) for x, y in edge for d in (1, 2)} & set(wall.at) - edge, 2)
    for q in edge: i = sum(rim.at[q][1] > g for g in seams[1:-1]); p.px[q] = (two[1 - i % 2], base[i])
    p.put({(x, y) for x, y in edge if (x, y + 1) not in edge}, 'gold', 2); p.put({(x, y) for x, y in edge if (x, y - 1) not in edge}, 'gold', 1)

def lanterns(p, spots):
    """Small paper lanterns, each at its (x, y), in its colour."""
    for x, y, a in spots:
        lit, heart = PAPER[a]
        p.rows(x, y, ['ba', 'aa', 'cc'], dict(a=(a, 1), b=(a, 0), c=(a, 2)), light=dict(a=lit, b=heart, c=lit))

def bow(p, x, y, stuff):
    """A bunch of ribbon."""
    p.rows(x, y, ['aaa', 'bgb', 'a.b', 'a.b', 'a.b', 'a..'], dict(a=(stuff, 1), b=(stuff, 2), g=('gold', 0)))

PAPER = {'teal': ('7fe0b8', 'd4ffe0'), 'pink': ('ff9a8c', 'ffd8c0'), 'gold': ('ffcf5a', 'fff2b0')}  # a lantern's paper and its heart, lit

def fair_red():
    p = Pic(); seams = (-90, -65, -39, -13, 13, 39, 65, 90); base = (1, 1, 1, 1, 2, 2, 3); two = ('cream', 'red')
    wall = Ring([(13.4, 22), (13.8, 32), (15.3, 42.2)]); roof = Ring([(1.1, 8.6), (1.9, 11.6), (3.6, 14.8), (6.6, 17.8), (10.8, 20.4), (16, 22.4)]); rim = Ring([(16, 22.4), (16.2, 28)])
    striped(p, wall, seams, two, base)
    # the door between two curtains; the prizes, and the first prize
    p.put(box(17, 28, 14, 17), 'room', 4); p.put(box(17, 45, 14, 2), 'wood', 2)
    p.rows(20, 34, ['..ww....', '.wkw....', 'ooww....', '..ww.ggg', '..ww..g.', '..rr.ggg', '.rrwwwww', '.wrwwwwx', '.wwwwwxx', '..wwxxx.', '...o.o..'], pal('w:l0 x:l2 k:2e2036 o:g2 r:r1 g:g1'), False)
    p.rows(25, 32, ['s.', 'yw', 'yy', 'zz'], pal('s:i2 y:g0 w:fffbe6 z:g2'), light=FLAME)
    p.rows(17, 29, ['01121....01123', '01121....01123', '01121....01123', '0112......0123', '0112......0123', '012........123', '012........123', '12..........23', 'gg..........gG', '12..........23', '12..........23', '012........123', '012........123', '012........123', '012........123', '012........123', '012........123', '012........123'], pal('0:t0 1:t1 2:t2 3:t3 g:g1 G:g2'), False, line=('room', 4))
    striped(p, roof, seams, two, base)
    trimmed(p, wall, rim, seams, two, base, 26, .5)
    lanterns(p, [(19, 13, 'teal'), (14, 17, 'pink'), (9, 20, 'gold'), (27, 13, 'teal'), (32, 17, 'pink'), (37, 20, 'gold')])
    bow(p, 8, 25, 'teal'); bow(p, 37, 25, 'teal')
    p.rows(22, 2, ['.aa.', 'abbc', '.cc.', '.w..', '.w..', '.w..'], pal('a:g0 b:g1 c:g2 w:w2'))
    p.rows(24, 5, ['rrrr....', 'rrrrrrrrr...', 'ssrrrrrrrrrrr', '...sssrrrs...'], pal('r:r1 s:r2'))
    rope(p, (8, 27), (3, 44)); rope(p, (40, 27), (44, 44))
    glow(p, 24, 37)
    return p, dict(flaps=[[27, 4, 14, 6]], lamp=[25, 34], smoke=None, door=[20, 27])

def fair_teal():
    p = Pic(); seams = (-90, -75, -45, -15, 15, 45, 75, 90); base = (1, 1, 1, 1, 2, 2, 3); two = ('teal', 'cream')
    wall = Ring([(13.6, 21), (13.9, 31), (15.3, 42.2)]); roof = Ring([(3.6, 12.6), (7, 13.2), (10.6, 15.2), (13.4, 18), (15, 20.2), (16, 21.8)]); rim = Ring([(16, 21.8), (16.2, 26)])
    striped(p, wall, seams, two, base)
    # the door: a table of pies, the best one begun
    p.put(box(20, 30, 13, 15), 'room', 4); p.put(box(20, 45, 13, 2), 'wood', 2)
    p.rows(20, 34, ['..aab...aab..', '.abbbc.abbbc.', '.ddddd.ddddd.', 'wwwwwwwwwwwww', '...aaaaa.....', '..abrbrbr..a.', '.abbbbbrr.aa.', '.ccccccrr.brr', '..dddddd..ddd', 'llllllllllllm', 'tlltlltlltllu', 'xvvvvvvvvvvvx', 'wwwwwwwwwwwww'], pal('a:g1 b:g2 c:g3 d:i1 r:p2 w:w2 l:l0 m:l2 t:t1 u:t2 v:w3 x:w4'), False)
    # the dome and the little roof over it
    striped(p, roof, seams, two, base); p.shade(roof.where(lambda t, a: t > .74 + .1 * math.cos(math.radians(a * 3))))
    cap = Ring([(.9, 6.2), (2, 8.2), (5.8, 10.6)]); lip = Ring([(5.8, 10.6), (5.9, 12)])
    striped(p, cap, (-90, -54, -18, 18, 54, 90), two, (1, 1, 1, 2, 2))
    for q in lip.at: p.px[q] = ('gold', 1 if lip.at[q][1] < 30 else 2)
    trimmed(p, wall, rim, seams, two, base, 15, 0)
    # the door's cloth, propped up on two poles
    for x in (18, 34): p.put(box(x, 31, 1, 16), 'wood', 0 if x < 20 else 1); p.put(box(x + 1, 31, 1, 16), 'wood', 3)
    awn = fill([(20, 27, 1), (33, 27, 1), (37, 32, 1), (17, 32, 1)])
    stripe = lambda x, y: (x + .5 - 27) / (6.5 + (y - 27) * .7) * 2.5 + 12.5
    for x, y in awn: p.px[x, y] = (two[int(stripe(x, y)) % 2], 0 + (x > 29))
    for x in range(17, 37):
        if int(stripe(x - 1, 31)) == int(stripe(x, 31)) == int(stripe(x + 1, 31)): p.px[x, 32] = (two[int(stripe(x, 31)) % 2], 1 + (x > 29))
    p.put(box(9, 31, 2, 1) | box(11, 32, 5, 1) | box(16, 31, 2, 1) | box(36, 31, 3, 1), 'wood', 3)
    for x, y, c in ((9, 32, 'gold'), (12, 33, 'pink'), (15, 33, 'gold'), (37, 32, 'pink')): p.shade(near(box(x, y, 2, 3)), 2); lanterns(p, [(x, y, c)])
    bow(p, 16, 27, 'red'); bow(p, 35, 27, 'red')
    p.rows(22, 2, ['.aa.', 'abbc', '.cc.', '.w..', '.w..'], pal('a:g0 b:g1 c:g2 w:w2'))
    p.rows(24, 4, ['tttttt.....', 'ttttttttttt.', 'uuttttttt...', '...uuutttttt'], pal('t:t1 u:t2'))
    rope(p, (8, 27), (3, 44)); rope(p, (40, 27), (44, 44))
    glow(p, 26, 37)
    return p, dict(flaps=[[27, 3, 13, 6]], lamp=[13, 34], smoke=None, door=[20, 32])

def iva():
    p = Pic(); mirror = lambda pts: [(48 - q[0], *q[1:]) for q in pts]
    # the front under its gable
    wall = fill([(9.4, 28, 1), (24, 20, 1), (38.6, 28, 1), (39, 46.9, 1), (9, 46.9, 1)])
    for x, y in wall: p.px[x, y] = ('linen', 1 if x < 24 else 2)
    door = fill([(24, 24, 1), (27.6, 29), (29.6, 35), (30, 46.9, 1), (18, 46.9, 1), (18.4, 35), (20.4, 29)])
    p.put(door, 'room', 4)
    p.put(fill([(24, 31), (28, 36), (28, 42), (20, 42), (20, 36)]), 'room', 3); p.put(fill([(24, 33.5), (26.6, 37), (26, 41), (22, 41), (21.4, 37)]), 'room', 2)
    p.rows(18, 40, ['...ww.......', '..wwwxffgg..', '..wwxffffgg.', '..mmmmmmmmm.', '..k.......k.', '333333333333', '333333333333'], pal('w:l0 x:l2 f:f1 g:f2 m:w1 k:w3 3:d3'), False)
    # its two flaps, tied back
    left = [(24, 24, 1), (21.6, 30), (19.4, 35), (18, 38.5), (19, 42), (19.4, 46.9, 1), (14.6, 46.9, 1), (15, 42), (15.4, 38.5), (17, 31)]
    for f, k in ((fill(left), 0), (fill(mirror(left)), 1)): p.put(near(f), 'linen', 3, wall); p.put(f, 'linen', k)
    for pts in ([(22.4, 28), (19.4, 33), (16.6, 37.6)], [(17.4, 40), (18, 46.5)]):
        p.shade(stroke(pts) & fill(left)); p.shade(stroke(mirror(pts)) & fill(mirror(left)))
    p.rows(15, 38, ['ffg'], pal('f:f1 g:f2')); p.rows(30, 38, ['ffg'], pal('f:f1 g:f2'))
    # the roof, pulled at its corners, sagging between
    edge = [(24, 5.4, 1), (16.4, 10.4), (9, 12.4, 1), (10.4, 20.6), (8, 29.6, 1), (16, 27), (24, 21.8, 1)]
    a, b = fill(edge), fill(mirror(edge))
    p.shade({(x, y + d) for x, y in a | b for d in (1, 2)} & set(p.px) - a - b, 1)
    p.put(a, 'linen', 0); p.put(b, 'linen', 2)
    for pts, w in (([(9, 12.6), (13, 15), (15.5, 19)], (2.4, 1.6, 0)), ([(8.4, 29), (12, 25), (14, 20)], (2.6, 1.8, 0)), ([(24, 6), (20, 11), (18, 13)], (2, 1.6, 0)), ([(24, 22), (19.6, 24), (16, 25.4)], (2.2, 1.6, 0))):
        p.shade(brush(pts, *w) & a, 1); p.shade(brush(mirror(pts), *w) & b, 1)
    leaf = [(24, 7.6, 1), (20.4, 9.8), (17, 13.6), (16.8, 17.6), (19.6, 20.2), (24, 21, 1)]
    p.put(fill(leaf), 'leaf', 1, a); p.put(fill(mirror(leaf)), 'leaf', 2, b)
    for y0, x1, y1 in ((12.5, 20, 10.8), (16, 17.6, 13.4), (19.4, 17.8, 17)): v = [(24, y0), (x1, y1)]; p.put(stroke(v) & fill(leaf), 'leaf', 0); p.put(stroke(mirror(v)) & fill(mirror(leaf)), 'leaf', 3)
    p.put(box(24, 6, 1, 16), 'linen', 3); p.put(box(24, 8, 1, 14), 'leaf', 3)
    for f, k in ((a, 1), (b, 3)): p.put({(x, y) for x, y in f if (x, y + 1) not in f and y > 20}, 'linen', k + 1)
    # herbs drying in a row under the eave, heads down
    for x, y, c in ((9, 29, 'leaf'), (12, 28, 'plum'), (15, 27, 'gold'), (30, 27, 'leaf'), (33, 28, 'gold'), (36, 29, 'plum')):
        p.rows(x, y, ['.s.', '.f.', 'afb', 'aab', 'abb', 'a.b'], {'s': ('wood', 3), 'f': ('leaf', 3), 'a': (c, 1), 'b': (c, 2)}, False)
    # the lantern
    p.rows(22, 27, ['..i..', '.iii.', 'iywyi', 'iyyzi', '.iii.'], pal('i:i3 y:g0 w:fffbe6 z:g1'), light=FLAME)
    # a stool, and on it the bear she healed first
    p.rows(8, 35, ['.b...b..', '.bbbbb..', '.wwwwx..', '.bkbkc..', '.bbbcc..', 'bbaabcc.', '.baabc..', 'ssssssss', '.tt..tt.', '.t....t.', '.t....t.'], pal('a:w0 b:w1 c:w2 w:l0 x:l2 k:2e2036 s:w0 t:w2'), line=('linen', 3),
           light=dict(a='f7b860', b='c8783f', c='8f4f3c', w='ffeec0', x='e0a878', s='c67c45'))
    # bandages on a line
    p.rows(31, 35, ['ssssssss', '.wx.wx.w', '.wx.wx.w', '.wx.wx.w', '.wx.rx.x', '.xw.wx..', '.wx.....', '.w......'], pal('s:w3 w:l0 x:l1 r:r1'), False)
    p.rows(23, 2, ['ab.....', 'abffff.', 'abfffff', 'abggg..'], pal('a:w0 b:w2 f:f1 g:f2'))
    rope(p, (8, 30), (3, 44)); rope(p, (40, 30), (44, 44))
    glow(p, 24, 31)
    return p, dict(flaps=[[32, 36, 7, 7], [25, 2, 8, 4]], lamp=[24, 30], smoke=None, door=[19, 28])

DRAW = {'sela': sela, 'mabel': mabel, 'fair_red': fair_red, 'fair_teal': fair_teal, 'iva': iva}

if __name__ == '__main__':
    (HERE / 'out').mkdir(exist_ok=True); pics, facts = {}, {}
    for n, draw in DRAW.items():
        p, facts[n] = draw(); pics[n] = day, lit = p.image(), p.night()
        assert day.getbbox()[1] > 0 and day.getbbox()[3] == N and set(day.getchannel('A').getdata()) == {0, 255}, n
        assert not facts[n]['lamp'] or lit.getpixel(tuple(facts[n]['lamp']))[3], f'{n}: its lamp is dark'
        assert not any(p.px.get(q, ' ')[0] == 'wood' for f in facts[n]['flaps'] for q in box(*f)), f'{n}: a pole in the wind'
        day.save(HERE / 'out' / f'{n}.png'); lit.save(HERE / 'out' / f'{n}_lit.png')
    (HERE / 'out' / 'friends.json').write_text('{\n' + ',\n'.join(f'  "{n}": {json.dumps(f)}' for n, f in facts.items()) + '\n}\n')
