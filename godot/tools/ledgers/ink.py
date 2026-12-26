"""The brushes of the last pages' pictures: the chapter plates' own hand (washes that stop short of the paper's edge, ink
round what matters, light in flat steps), on a sheet of any size."""
import math, random
from PIL import Image, ImageDraw
INK, FAINT = '24140f', '5a4238'  # the book's ink wet, and watered for the middle distance

def rgba(c): return tuple(int(c[i:i + 2], 16) for i in range(0, len(c), 2)) + ((255,) if len(c) == 6 else ())
def mix(a, b, t): return ''.join('%02x' % round(int(a[i:i + 2], 16) * (1 - t) + int(b[i:i + 2], 16) * t) for i in (0, 2, 4))

# ---------------------------------------------------------------- shapes: sets of pixels
def curve(pts, closed=True, k=12):
    """A smooth line through the points; (x, y, 1) is a sharp corner."""
    n, out = len(pts), []
    P = (lambda i: pts[i % n]) if closed else (lambda i: pts[max(0, min(n - 1, i))])
    for i in range(n if closed else n - 1):
        p, a, b, q = P(i - 1), P(i), P(i + 1), P(i + 2); d = (b[0] - a[0], b[1] - a[1])
        m0 = d if len(a) > 2 else ((b[0] - p[0]) / 2, (b[1] - p[1]) / 2); m1 = d if len(b) > 2 else ((q[0] - a[0]) / 2, (q[1] - a[1]) / 2)
        for j in range(k):
            t = j / k; t2, t3 = t * t, t * t * t; h = (2 * t3 - 3 * t2 + 1, t3 - 2 * t2 + t, -2 * t3 + 3 * t2, t3 - t2)
            out.append(tuple(h[0] * a[e] + h[1] * m0[e] + h[2] * b[e] + h[3] * m1[e] for e in (0, 1)))
    if not closed: out.append(tuple(pts[-1][:2]))
    return out
def raster(pts, pad, draw, S=6):
    """The art pixels a drawing covers by half, drawn six times as large in its own box."""
    x0, y0 = math.floor(min(q[0] for q in pts) - pad), math.floor(min(q[1] for q in pts) - pad)
    w, h = math.ceil(max(q[0] for q in pts) + pad) - x0 + 1, math.ceil(max(q[1] for q in pts) + pad) - y0 + 1
    im = Image.new('L', (w * S, h * S)); draw(ImageDraw.Draw(im), lambda x, y: ((x - x0) * S, (y - y0) * S)); d = im.resize((w, h), Image.BOX).load()
    return {(x0 + i, y0 + j) for i in range(w) for j in range(h) if d[i, j] > 127}
def fill(pts): c = curve(pts); return raster(c, 1, lambda d, at: d.polygon([at(*q) for q in c], fill=255))
def poly(*pts): return fill([(x, y, 1) for x, y in pts])
def oval(cx, cy, rx, ry): return {(x, y) for x in range(math.floor(cx - rx), math.ceil(cx + rx) + 1) for y in range(math.floor(cy - ry), math.ceil(cy + ry) + 1) if ((x + .5 - cx) / rx) ** 2 + ((y + .5 - cy) / ry) ** 2 <= 1}
def box(x0, y0, x1, y1): return {(x, y) for x in range(x0, x1) for y in range(y0, y1)}
def brush(pts, a, b, c):
    """A tapered stroke: its widths at the start, the middle and the end."""
    path = curve(pts, False, 24); n = len(path) - 1
    def draw(d, at):
        for i, q in enumerate(path):
            t = i / n; r = (a * (1 - t) * (1 - 2 * t) + 4 * b * t * (1 - t) + c * t * (2 * t - 1)) * 3; x, y = at(*q)
            if r > 0: d.ellipse((x - r, y - r, x + r, y + r), fill=255)
    return raster(path, max(a, b, c), draw)
def stroke(pts):
    """A one-pixel line, its elbows taken out."""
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
def line(*pts): return stroke([(*q, 1) for q in pts])
def near(m): return {(x + a, y + b) for x, y in m for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1))} - m
def shift(m, dx, dy): return {(x + dx, y + dy) for x, y in m}
def grow(m, k=1):
    for _ in range(k): m = m | near(m)
    return m
def shrink(m, k=1):
    for _ in range(k): m = {(x, y) for x, y in m if (x + 1, y) in m and (x - 1, y) in m and (x, y + 1) in m and (x, y - 1) in m}
    return m
def turn(pts, deg, at, k=1):
    """Points given round (0, 0), turned and set down at `at`, `k` times as large."""
    s, c = math.sin(math.radians(deg)) * k, math.cos(math.radians(deg)) * k
    return [(at[0] + p[0] * c - p[1] * s, at[1] + p[0] * s + p[1] * c, *p[2:]) for p in pts]
def rnd(*k): return random.Random(hash(k)).random()  # hash of ints: the same every run
def noise(scale, seed):
    """Smooth, 0 to 1."""
    seen = {}
    def g(a, b):
        if (a, b) not in seen: seen[a, b] = rnd(a, b, seed)
        return seen[a, b]
    def at(x, y):
        x, y = x / scale, y / scale; i, j = math.floor(x), math.floor(y); u, v = x - i, y - j; u, v = u * u * (3 - 2 * u), v * v * (3 - 2 * v)
        return (g(i, j) * (1 - u) + g(i + 1, j) * u) * (1 - v) + (g(i, j + 1) * (1 - u) + g(i + 1, j + 1) * u) * v
    return at

# ---------------------------------------------------------------- paint
class Plate:
    def __init__(s, w=188, h=104): s.w, s.h, s.px, s.inks = w, h, {}, set(); s.all = box(0, 0, w, h)
    def put(s, m, c, on=None):
        for q in m:
            if 0 <= q[0] < s.w and 0 <= q[1] < s.h and (on is None or q in on): s.px[q] = c
    def torn(s, seed, deep=12):
        """Where the paint stops, short of the paper's edge: the brush went across, so the sides are in fingers and top and foot in swells."""
        a, b, c, W, H = noise(23, seed), noise(5, seed + 1), noise(3, seed + 2), s.w, s.h
        m = {(x, y) for x, y in s.all if min(x - 1, W - 2 - x) > deep * (a(x, y) * .55 + c(x * .12, y) * .55 - .1) and min(y - 1, H - 2 - y) > deep * .7 * (a(x, y) * .7 + b(x, y) * .3 - .12)}
        return {q for q in m if len(near({q}) & m) > 1}
    def tone(s, m, tones, f):
        """Each pixel of `m` its tone: f(x, y) counts down the ramp."""
        for q in m: s.put({q}, tones[max(0, min(len(tones) - 1, math.floor(f(*q))))])
    def step(s, m, tones, k):
        """What is there already, `k` tones further down its own ramp (up, if less than nothing)."""
        for q in m:
            c = s.px.get(q)
            if c in tones: s.px[q] = tones[max(0, min(len(tones) - 1, tones.index(c) + k))]
    def cel(s, m, tones, turn=2, light=(-1, -1)):
        """A round thing in four tones, lit from `light`."""
        a, b = light; s.put(m, tones[1]); s.put(m - shift(m, a * turn, b * turn), tones[2]); s.put(m - shift(m, a, b), tones[-1 if len(tones) < 4 else 3]); s.put(m - shift(m, -a, -b), tones[0]); return m
    def ink(s, m, tones, line=INK, turn=2, light=(-1, -1)):
        """The same, inked round."""
        s.put(near(m), line); return s.cel(m, tones, turn, light)
    def flat(s, m, c, line=INK): s.put(near(m), line); s.put(m, c); return m
    def tidy(s, m):
        for p in sorted(m):
            q = [s.px[r] for r in near({p}) & m if r in s.px]
            if p in s.px and q and s.px[p] not in q: s.px[p] = max(sorted(set(q)), key=q.count)
    def swell(s, m, tones, line=INK, light=(-.52, -.62, .58), cuts=(.93, .6, .12, -.36), c=None, r=None):
        """A full form in five tones by where it lies in its own box, with a little light come back on its dark side."""
        xs, ys = [q[0] for q in m], [q[1] for q in m]; c = c or ((min(xs) + max(xs) + 1) / 2, (min(ys) + max(ys) + 1) / 2); r = r or (max(xs) + 1 - c[0], max(ys) + 1 - c[1])
        if line: s.put(near(m), line)
        for x, y in m:
            a, b = (x + .5 - c[0]) / r[0], (y + .5 - c[1]) / r[1]; q = a * a + b * b; z = math.sqrt(1 - q) if q < 1 else 0
            if q > 1: a, b = a / math.sqrt(q), b / math.sqrt(q)
            s.put({(x, y)}, tones[sum(a * light[0] + b * light[1] + z * light[2] < k for k in cuts)])
        s.tidy(m); k = -1 if light[0] < 0 else 1; s.put({q for q in m - shift(m, k, -1) if s.px.get(q) == tones[4]}, tones[3]); return m
    def rock(s, m, tones, size, seed, f):
        """Broken stone: facets that each catch the light their own way, cracked here and there; f(x, y) is the tone it starts from."""
        wx, wy = noise(size * 1.3, seed + 5), noise(size * 1.3, seed + 6)
        for x, y in m:
            u, v = x + (wx(x, y) - .5) * size * 1.5 + y * .25, y * 1.3 + (wy(x, y) - .5) * size * 1.5; i, j = math.floor(u / size), math.floor(v / size); seen = []
            for a in (i - 1, i, i + 1):
                for b in (j - 1, j, j + 1): c, d = (a + rnd(a, b, seed)) * size, (b + rnd(b, a, seed + 1)) * size; seen.append((math.hypot(u - c, v - d), a, b, (u - c) + (v - d)))
            seen.sort(); (d, a, b, lean), (e, c, k, _) = seen[:2]; t = f(x, y) + (rnd(a, b, seed + 2) - .5) * 1.7 + max(-1, min(1, lean / size)) * .9
            if e - d < 1.1 and rnd(min(a, c), min(b, k), max(a, c), max(b, k)) > .35: t += 1.5 if (b, a) < (k, c) else -.8
            s.put({(x, y)}, tones[max(0, min(len(tones) - 1, math.floor(t)))])
    def veil(s, m, colour, k):
        """Thin paint over what is there already, but for the lines (`inks`): smoke, steam, a lamp's glow."""
        for q in {q for q in m & s.px.keys() if s.px[q] not in s.inks}: s.px[q] = mix(s.px[q], colour, k) + s.px[q][6:]
    def fringe(s, t, but=()):
        """The wet edge of a wash: the paper comes through it, `but` for what is drawn there in ink."""
        a = t - shrink(t) - set(but); b = shrink(t) - shrink(t, 2) - set(but)
        for m, k in ((a, '70'), (b, 'b4')):
            for q in m:
                if len(s.px.get(q, '')) == 6: s.px[q] += k
    def dry(s, t, tint, but=()):
        """The same for a dark wash: its edge thins to a clear tint of its own instead of the paper's grey."""
        a = t - shrink(t) - set(but); b = shrink(t) - shrink(t, 2) - set(but)
        for m, k in ((a, .62), (b, .3)):
            for q in m & s.px.keys(): s.px[q] = mix(s.px[q], tint, k)
    def rows(s, x, y, text, pal):
        """Typed pixels, a letter each."""
        for j, r in enumerate(text.strip('\n').split('\n') if isinstance(text, str) else text):
            for i, ch in enumerate(r):
                if ch in pal: s.put({(x + i, y + j)}, pal[ch])
    def image(s):
        im = Image.new('RGBA', (s.w, s.h))
        for (x, y), c in s.px.items():
            if 0 <= x < s.w and 0 <= y < s.h: im.putpixel((x, y), rgba(c))
        return im

def rim(m, a, b): return m - shift(m, -a, -b)  # the pixels of a shape that look out towards (a, b)
