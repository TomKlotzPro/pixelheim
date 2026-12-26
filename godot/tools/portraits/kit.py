"""A small hand-drawing kit: shapes and strokes put on a 64x64 grid of art pixels, no blending.
sitter.py draws the talkers with it, tools/beasts the great beasts, the title and the opening take its curves."""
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

# ---------------------------------------------------------------- a head for the beasts. Its points go round (0, 0): eyes at y 2, nose to 10, mouth 13, chin 18
def head(deg, at, k=1):
    """T, o, dot: points of a tilted head, one point, one pixel."""
    T = lambda pts: turn([(q[0] * k, q[1] * k, *q[2:]) for q in pts], deg, at)
    o = lambda x, y: T([(x, y)])[0][:2]
    return T, o, lambda x, y: tuple(map(math.floor, o(x, y)))

def ear(p, T, side, skin, k=1, y=1.5):
    """side -1 left (lit), 1 right; k its size. Before the face: the face covers its root."""
    s = side; a = lambda pts: T([(s * (11 + (u - 11) * k), y + v * k) for u, v in pts])
    m = p.part(fill(a([(11, -4.5), (16, -6), (18.4, -1.5), (16.4, 3.5), (14, 6.5), (11, 5.5)])), skin[1 if s < 0 else 2], skin[4]); p.put(fill(a([(12, -2.5), (15.8, -3.5), (15.6, .5), (12, 3.5)])), skin[3], m)
