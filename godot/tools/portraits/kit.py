"""A small hand-drawing kit: shapes and strokes put on a 64x64 grid of art pixels, no blending.
README.md says how to use it, portraits.py is it used. `python kit.py out.png` draws a face from the helpers alone, as a check."""
import colorsys, math
from PIL import Image, ImageDraw
N = 64
OUT = '21051d'  # the outline of the game's own villagers
WHT, DRK = 'f6ecd8', '2a1526'  # the white of an eye and of teeth; lid lines, pupils, a mouth

def rgba(c): return tuple(int(c[i:i + 2], 16) for i in (0, 2, 4)) + (255,)

def turn(pts, deg, at, by=(0, 0)):
    """Points given round (0,0), tilted and set down at `at`."""
    s, c = math.sin(math.radians(deg)), math.cos(math.radians(deg))
    return [(at[0] + p[0] * c - p[1] * s, at[1] + p[0] * s + p[1] * c, *p[2:]) for p in pts]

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
    im = im.resize((N, N), Image.BOX); d = im.load()
    return {(x, y) for x in range(N) for y in range(N) if d[x, y] >= 128}

def oval(cx, cy, rx, ry): return {(x, y) for x in range(N) for y in range(N) if ((x + .5 - cx) / rx) ** 2 + ((y + .5 - cy) / ry) ** 2 <= 1}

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

def near(m): return {(x + a, y + b) for x, y in m for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1))} - m

class Pic:
    def __init__(s): s.px = {}
    def put(s, m, c, on=None):
        for p in m:
            if 0 <= p[0] < N and 0 <= p[1] < N and (on is None or p in on): s.px[p] = c
    def part(s, m, base, line):
        """A shape in front of what's drawn: its inner line falls only on what is behind it."""
        s.put(near(m), line, set(s.px)); s.put(m, base); return m
    def ball(s, m, c, r, ramp, cuts, light=(-.52, -.62, .58)):
        """Bands of light on a round form, light to dark."""
        for x, y in m:
            if not (0 <= x < N and 0 <= y < N): continue
            a, b = (x + .5 - c[0]) / r[0], (y + .5 - c[1]) / r[1]; q = a * a + b * b
            z = math.sqrt(1 - q) if q < 1 else 0
            if q > 1: a, b = a / math.sqrt(q), b / math.sqrt(q)
            d = a * light[0] + b * light[1] + z * light[2]
            s.px[(x, y)] = ramp[sum(d < k for k in cuts)]
    def tidy(s, m):
        """No lone pixel left by the bands."""
        for p in list(m):
            if p not in s.px: continue
            q = [s.px.get((p[0] + a, p[1] + b)) for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)) if (p[0] + a, p[1] + b) in m]
            if q and s.px[p] not in q: s.px[p] = max(reversed(q), key=q.count)  # not a set's order: a tie fell another way each run
    def rows(s, x, y, text, pal):
        for j, r in enumerate(text):
            for i, ch in enumerate(r):
                if ch != '.' and ch != ' ': s.px[(x + i, y + j)] = pal[ch]
    def image(s, silhouette=False):
        im = Image.new('RGBA', (N, N))
        edge = {p for p in near(set(s.px)) if 0 <= p[0] < N and 0 <= p[1] < N}
        for p in edge: im.putpixel(p, rgba(OUT))
        for p, c in s.px.items():
            if 0 <= p[0] < N and 0 <= p[1] < N: im.putpixel(p, rgba(OUT if silhouette else c))
        return im

def brush(pts, a, b, c):
    """A tapered stroke: its widths at the start, the middle and the end (a lock of hair, a fold, a crease)."""
    S = 8; im = Image.new('L', (N * S, N * S)); d = ImageDraw.Draw(im); path = curve(pts, False, 24)
    for i, (x, y) in enumerate(path):
        t = i / (len(path) - 1); w = (a * (1 - t) * (1 - 2 * t) + 4 * b * t * (1 - t) + c * t * (2 * t - 1)) / 2
        if w > 0: d.ellipse(((x - w) * S, (y - w) * S, (x + w) * S, (y + w) * S), fill=255)
    im = im.resize((N, N), Image.BOX); d = im.load()
    return {(x, y) for x in range(N) for y in range(N) if d[x, y] >= 128}

def smooth(m):
    """The nubs off a shape: a pixel held by one neighbour only (it takes the tips off spikes too)."""
    return {(x, y) for x, y in m if sum(q in m for q in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1))) > 1}

# ---------------------------------------------------------------- colours: five tones, light to dark
SKIN = {'pale': ['ffecd4', 'f8d3ac', 'e2a884', 'b67868', '7c4656'], 'plain': ['fbdfb4', 'f4b872', 'd98c50', 'a75c3a', '6d3530'],
        'tan': ['f0bf86', 'd99a60', 'b87446', '8a4e36', '562a2e'], 'brown': ['dc9f66', 'b87547', '94593a', '74402f', '4a242b']}
HAIR = {'white': ['fffdf4', 'e9e3e6', 'c2b8cf', '9385ad', '5e4f7c'], 'grey': ['e6e2dc', 'bdb9b6', '918d92', '656069', '443c4a'], 'black': ['8a8494', '645d6b', '463e4b', '322833', '26182a']}

def ramp(mid):
    """Five tones round one of the game's dyes (SHADES in puny_art.gd): the light goes to yellow, the shade to plum."""
    h, s, v = colorsys.rgb_to_hsv(*(c / 255 for c in rgba(mid)[:3])); h *= 360; out = []
    cool = 75 < h < 330  # greens and blues darken to plum by way of blue and stay full; reds and yellows by way of red, and dull
    for dh, ks, dv in ((8, .55, .24), (4, .8, .11), (0, 1, 0), (.08, 1.12 if cool else 1, .76), (.24, 1.25 if cool else .85, .53)):
        if dv < .5: a, w = h + max(-dh, min(dh, (50 - h + 180) % 360 - 180)), min(.97, v + dv)
        else: a, w = h + ((290 if cool else -70 if h < 330 else 290) - h) * dh, v * dv
        out.append('%02x%02x%02x' % tuple(round(c * 255) for c in colorsys.hsv_to_rgb((a % 360) / 360, min(1, s * ks), w)))
    return out

# ---------------------------------------------------------------- a face. Its points go round (0, 0): eyes at y 2, nose to 10, mouth 13, chin 18
def head(deg, at, k=1):
    """T, o, dot: points of a tilted head, one point, one pixel."""
    T = lambda pts: turn([(q[0] * k, q[1] * k, *q[2:]) for q in pts], deg, at)
    o = lambda x, y: T([(x, y)])[0][:2]
    return T, o, lambda x, y: tuple(map(math.floor, o(x, y)))

def eye(p, T, f, x, skin, iris, y=1.6, w=3.7, lid=.5, look=1):
    """An eye at (x, y) of the face `f`: lid 0 is wide awake, 1 nearly shut; look -1 is left, 1 right."""
    h = 1.2 + 2.6 * (1 - lid); c = T([(x + look, y + h / 2)])[0]; q = (math.floor(c[0]), math.floor(c[1]))
    p.put(fill(T([(x - w, y - .8), (x, y - 2.4), (x + w, y - 1), (x + w, y + .6), (x - w, y + .6)])), skin[2], f)
    white = brush(T([(x - w + 1.1, y + h / 2), (x, y + h / 2 + .2), (x + w - 1.1, y + h / 2)]), h * .75, h, h * .75); p.put(white, WHT, f)
    on = white | {(q[0], q[1]), (q[0] + 1, q[1])}
    p.put({(q[0] + i, q[1] + j) for i in (0, 1) for j in (-1, 0, 1)}, iris, on); p.put({(q[0] + 1, q[1]), (q[0] + 1, q[1] - 1)}, DRK, on)
    p.put(stroke(T([(x - w, y + .3), (x, y - .5), (x + w, y)])), DRK, f); p.put(stroke(T([(x - w + 1.3, y + h + .9), (x, y + h + 1.3), (x + w - 1.3, y + h + .7)])), skin[3], f)

def brow(p, T, f, pts, hair, bushy=False):
    """Through three points: a plain one is a line of the hair's shade, a bushy one a shape with its own light."""
    if not bushy: return p.put(brush(T(pts), 1, 2, 1.5), hair[3], f)
    b = p.part(brush(T(pts), 2, 3.4, 2.4), hair[1], DRK); p.put(brush(T([(x, y - .8) for x, y in pts]), 0, 1.4, 0), hair[0], b)

def ear(p, T, side, skin, k=1, y=1.5):
    """side -1 left (lit), 1 right; k its size. Before the face: the face covers its root."""
    s = side; a = lambda pts: T([(s * (11 + (u - 11) * k), y + v * k) for u, v in pts])
    m = p.part(fill(a([(11, -4.5), (16, -6), (18.4, -1.5), (16.4, 3.5), (14, 6.5), (11, 5.5)])), skin[1 if s < 0 else 2], skin[4]); p.put(fill(a([(12, -2.5), (15.8, -3.5), (15.6, .5), (12, 3.5)])), skin[3], m)

def jaw(T): return fill(T([(-14, 9), (-10, 11.6), (-6, 10.8), (0, 12.2), (6, 10.4), (10, 10.6), (14, 8), (12, 14), (7, 18.5), (0, 20), (-7, 19.4), (-12.5, 15)]))

def stubble(p, T, f, lit, shade, skin):
    """A shaved dark beard: one flat tone in the light, one in the shade. Before the mouth."""
    m = jaw(T) & f; dark = {q for q in m if p.px[q] in skin[3:]}; p.put(m - dark, lit); p.put(dark, shade)

def bristles(p, T, f, c): p.put({q for q in jaw(T) & f if (q[0] + 2 * q[1]) % 5 == 0}, c)

# A fist, knuckles up, for a cheek or a mug: p.rows(x, y, FIST, dict(zip('abcde', skin)))
FIST = ['...eeeeeeeee...', '..eabeabeabee..', '.eabbeabeabebe.', '.ebbbebbebbebce', '.ebbcebcebcecce', '.ebccebcebcecde', '..eeeeeeeeecdde',
        '.eabbbbbbceccde', '.ebbbbbbcceccde', '..eccccccecccde', '...eeeeeecccdde', '.......eccccde.']

def check(pics, out, refs=()):
    """The sheet to judge by: each at 3x on parchment, alone in black, and on grass; refs are pictures from the game (3x) beside them."""
    pics = list(pics); s = Image.new('RGBA', (14 + 206 * len(pics) + (400 if refs else 0), 630), rgba('f3e6c4')); ImageDraw.Draw(s).rectangle((0, 420, s.width, 630), fill=rgba('5f7a3a'))
    for i, p in enumerate(pics):
        a, b = (p.image(k).resize((N * 3, N * 3), 0) for k in (False, True))
        for im, y in ((a, 14), (b, 218), (a, 430)): s.alpha_composite(im, (14 + 206 * i, y))
    y = 14
    for r in refs: s.paste(r.convert('RGB'), (24 + 206 * len(pics), y)); y += r.height + 10
    s.save(out)

if __name__ == '__main__':
    import sys
    pics = []
    for n, (skin, lid) in enumerate((('pale', .2), ('plain', .5), ('tan', .5), ('brown', .8))):
        p, S, C = Pic(), SKIN[skin], ramp(('6fa8d8', '4f8f3a', 'b03a2e', 'd9b23a')[n]); H = ramp(('d8a845', 'c4602a', '84321f', '3a3238')[n]); T, o, dot = head((-6, 4, -3, 8)[n], (31, 27))
        b = p.part(fill([(22, 46), (8, 52), (2, 68, 1), (62, 68, 1), (56, 52), (42, 46)]), C[2], C[4]); p.put(brush([(19, 48), (8, 54), (5, 66)], 2, 5, 4), C[1], b); p.put(fill([(46, 50), (56, 53), (62, 68, 1), (48, 68, 1)]), C[3], b)
        p.part(fill([(25, 40), (25, 48), (31, 54), (37, 48), (37, 40)]), S[3], C[4])
        for s in (-1, 1): ear(p, T, s, S)
        f = p.part(fill(T([(-12, -8), (-12.6, 2), (-10, 11), (-4, 17.6), (0, 18.4), (4, 17.6), (10, 11), (12.6, 2), (12, -8), (0, -14)])), S[1], S[4]); p.ball(f, o(-1, 1), (15, 21), S, (.965, .55, .02, -.45)); p.tidy(f)
        if n > 1: stubble(p, T, f, S[3], S[4], S)
        for x in (-6, 6): eye(p, T, f, x, S, '4a6a8c', lid=lid)
        brow(p, T, f, [(-10, -2.6), (-6, -4.4), (-2.6, -3)], H, n == 3); brow(p, T, f, [(2.6, -2.2), (6, -3), (10, -1.6)], H, n == 3)
        p.put(stroke(T([(-1.8, 9.4), (.4, 10), (2.6, 9)])), S[3], f); p.put(stroke(T([(-5, 13), (0, 14), (6, 12)])), DRK, f)
        h = p.part(fill(T([(-14, 0, 1), (-15, -10), (-6, -19), (7, -19), (15, -10), (14, 0, 1), (11, -6, 1), (2, -8), (-10, -5, 1)])), H[2], S[4]); p.put(brush(T([(-12, -5), (-9, -13), (0, -17)]), 1, 5, 1), H[1], h); p.put(brush(T([(12, -4), (12, -11), (6, -16)]), 2, 3, 0), H[3], h)
        assert len(set(p.px.values())) <= 40 and p.image().size == (N, N) and set(p.image().getchannel('A').getdata()) == {0, 255}
        pics.append(p)
    check(pics, sys.argv[1])
