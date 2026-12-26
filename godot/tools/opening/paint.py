"""The opening's brushes: shapes are sets of pixels, a colour is a hex string, a picture a dictionary. No blending, no blur."""
import math, os, sys
from PIL import Image, ImageDraw
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.append(f'{HERE}/../portraits')
from kit import curve, turn
W, H = 480, 270
INK = '2e2036'

def rgb(c): return tuple(int(c[i:i + 2], 16) for i in (0, 2, 4))
def mix(a, b, t): return '%02x%02x%02x' % tuple(round(p + (q - p) * t) for p, q in zip(rgb(a), rgb(b)))

# ---------------------------------------------------------------- shapes: sets of pixels
def raster(pts, pad, draw, S=5):
    x0, y0 = math.floor(min(q[0] for q in pts) - pad) - 1, math.floor(min(q[1] for q in pts) - pad) - 1
    w, h = math.ceil(max(q[0] for q in pts) + pad) + 1 - x0, math.ceil(max(q[1] for q in pts) + pad) + 1 - y0
    im = Image.new('L', (w * S, h * S)); draw(ImageDraw.Draw(im), lambda x, y: ((x - x0) * S, (y - y0) * S), S); d = im.resize((w, h), Image.BOX).tobytes()
    return {(x0 + i % w, y0 + i // w) for i, v in enumerate(d) if v > 127}
def fill(pts):
    """A smooth shape; (x, y, 1) is a sharp corner."""
    c = curve(pts); return raster(c, 0, lambda d, at, S: d.polygon([at(*q) for q in c], fill=255))
def poly(*pts): return raster(pts, 0, lambda d, at, S: d.polygon([at(*q[:2]) for q in pts], fill=255))
def brush(pts, a, b, c):
    """A tapered stroke: its widths at the start, the middle and the end."""
    path = curve(pts, False, 24); n = len(path) - 1
    def draw(d, at, S):
        for i, q in enumerate(path):
            t = i / n; r = (a * (1 - t) * (1 - 2 * t) + 4 * b * t * (1 - t) + c * t * (2 * t - 1)) * S / 2; x, y = at(*q)
            if r > 0: d.ellipse((x - r, y - r, x + r, y + r), fill=255)
    return raster(path, max(a, b, c), draw)
def stroke(pts, k=60):
    """A pen line, one pixel, its elbows taken out."""
    path = []
    for x, y in curve(pts, False, k):
        q = (math.floor(x), math.floor(y))
        if not path or path[-1] != q: path.append(q)
    i = 1
    while i < len(path) - 1:
        a, b = path[i - 1], path[i + 1]
        if abs(a[0] - b[0]) == 1 and abs(a[1] - b[1]) == 1: del path[i]
        else: i += 1
    return set(path)
def oval(cx, cy, rx, ry): return {(x, y) for x in range(math.floor(cx - rx), math.ceil(cx + rx) + 1) for y in range(math.floor(cy - ry), math.ceil(cy + ry) + 1) if ((x + .5 - cx) / rx) ** 2 + ((y + .5 - cy) / ry) ** 2 <= 1}
def box(x, y, w, h): return {(i, j) for i in range(x, x + w) for j in range(y, y + h)}
def near(m): return {(x + a, y + b) for x, y in m for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1))} - m
def shift(m, a, b): return {(x + a, y + b) for x, y in m}
def edge(m, a, b):
    """The pixels of a shape that look that way: where a light from there falls first."""
    return {q for q in m if (q[0] + a, q[1] + b) not in m}
def heights(top):
    ys = {}
    for x, y in curve(top, False, 90): ys.setdefault(math.floor(x), y)
    return ys
def under(top, x0=0, x1=W, foot=H):
    """All that lies below a line of points, a height for each column."""
    ys = heights(top); last = None; m = set()
    for x in range(x0, x1):
        last = ys.get(x, last)
        if last is not None: m |= {(x, y) for y in range(round(last), foot)}
    return m

def rnd(x, y=0, s=0):
    n = (x * 374761393 + y * 668265263 + s * 1274126177) & 0xffffffff; n = ((n ^ n >> 13) * 1274126177) & 0xffffffff
    return ((n ^ n >> 16) & 0xffff) / 65535
def noise(x, y, s=0):
    i, j = math.floor(x), math.floor(y); u, v = x - i, y - j; u, v = u * u * (3 - 2 * u), v * v * (3 - 2 * v)
    return (rnd(i, j, s) * (1 - u) + rnd(i + 1, j, s) * u) * (1 - v) + (rnd(i, j + 1, s) * (1 - u) + rnd(i + 1, j + 1, s) * u) * v

# ---------------------------------------------------------------- paint
class Pic:
    def __init__(s, w=W, h=H): s.w, s.h, s.px = w, h, {}
    def put(s, m, c, on=None):
        for q in m:
            if 0 <= q[0] < s.w and 0 <= q[1] < s.h and (on is None or q in on): s.px[q] = c
        return m
    def part(s, m, c, line=INK):
        """A shape in front of what is drawn: its line falls only on what is behind it."""
        s.put(near(m), line, set(s.px)); return s.put(m, c)
    def ink(s, m, c, line=INK): s.put(near(m), line); return s.put(m, c)
    def cel(s, m, tones, light=(1, -1), turn=2, line=INK, on=None):
        """A round thing in four tones, light to dark, lit from `light`."""
        a, b = light; m = m if on is None else m & on
        if line: s.put(near(m), line, set(s.px) if on is None else on)
        A, B, a, b = round(a * turn), round(b * turn), round(a), round(b)
        s.put(m, tones[1]); s.put(m - shift(m, A, B), tones[2]); s.put(m - shift(m, a, b), tones[3]); s.put(m - shift(m, -a, -b), tones[0]); return m
    def swell(s, m, tones, light=(.62, -.5, .6), cuts=(.9, .55, .1, -.35), line=INK, c=None, r=None):
        """A full form in five tones by where it lies in its own box (or round `c`, of radii `r`)."""
        xs, ys = [q[0] for q in m], [q[1] for q in m]; c = c or ((min(xs) + max(xs) + 1) / 2, (min(ys) + max(ys) + 1) / 2); r = r or (max(xs) + 1 - c[0], max(ys) + 1 - c[1])
        if line: s.put(near(m), line, set(s.px))
        for x, y in m:
            a, b = (x + .5 - c[0]) / r[0], (y + .5 - c[1]) / r[1]; q = a * a + b * b; z = math.sqrt(1 - q) if q < 1 else 0
            if q > 1: a, b = a / math.sqrt(q), b / math.sqrt(q)
            if 0 <= x < s.w and 0 <= y < s.h: s.px[x, y] = tones[min(len(tones) - 1, sum(a * light[0] + b * light[1] + z * light[2] < k for k in cuts))]
        s.tidy(m); return m
    def tone(s, m, cols, f, j=0, k=(7, 2), seed=0):
        """Colour laid in strokes: `f` is the step in `cols`, `j` how ragged the steps are, `k` how long and how thick the strokes."""
        n = len(cols) - 1
        for x, y in m:
            if 0 <= x < s.w and 0 <= y < s.h: s.px[x, y] = cols[max(0, min(n, math.floor(f(x, y) + ((noise(x / k[0], y / k[1], seed) - .5) * j if j else 0))))]
        return m
    def runs(s, m, n=3):
        """No crumbs: along a row, a run shorter than `n` takes the colour before it."""
        rows = {}
        for x, y in m:
            if (x, y) in s.px: rows.setdefault(y, []).append(x)
        for y, xs in rows.items():
            xs.sort(); i = 0; prev = None
            while i < len(xs):
                j = i
                while j + 1 < len(xs) and xs[j + 1] == xs[j] + 1 and s.px[xs[j + 1], y] == s.px[xs[i], y]: j += 1
                if j - i + 1 < n and prev is not None and xs[i] - 1 == prev[0]:
                    for x in xs[i:j + 1]: s.px[x, y] = prev[1]
                prev = (xs[j], s.px[xs[j], y]); i = j + 1
    def tidy(s, m):
        """No lone pixel: it takes the colour most of its neighbours have."""
        for x, y in sorted(m):
            if (x, y) not in s.px: continue
            q = [s.px[r] for r in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)) if r in m and r in s.px]
            if q and s.px[x, y] not in q: s.px[x, y] = max(sorted(set(q)), key=q.count)
    def calm(s, on, n=2):
        """No tone one pixel wide between two that are the same."""
        on = {q for q in on if q in s.px}
        for _ in range(n): s.px.update({(x, y): s.px[a] for x, y in on for a, b in (((x - 1, y), (x + 1, y)), ((x, y - 1), (x, y + 1))) if a in on and b in on and s.px[a] == s.px[b] != s.px[x, y]})
    def stamp(s, x, y, text, pal):
        """Typed pixels, a letter each; '.' is nothing."""
        for j, r in enumerate(text.strip('\n').split('\n')):
            for i, ch in enumerate(r):
                if ch not in '. ' and 0 <= x + i < s.w and 0 <= y + j < s.h: s.px[x + i, y + j] = pal[ch]
    def lay(s, o, x=0, y=0):
        """Another picture over this one."""
        for (a, b), c in o.px.items():
            if 0 <= a + x < s.w and 0 <= b + y < s.h: s.px[a + x, b + y] = c
    def outline(s, c=INK): s.put(near(set(s.px)), c); return s
    def image(s):
        im = Image.new('RGBA', (s.w, s.h)); d = im.load(); seen = {}
        for q, c in s.px.items():
            if c not in seen: seen[c] = rgb(c) + (255,)
            if 0 <= q[0] < s.w and 0 <= q[1] < s.h: d[q] = seen[c]
        return im
def level(m, n=2):
    """An edge without teeth: no bump and no notch of one pixel."""
    m = set(m)
    for _ in range(n):
        m -= {(x, y) for x, y in m if (x - 1, y) not in m and (x + 1, y) not in m and ((x, y - 1) in m) != ((x, y + 1) in m)}; m |= {(x, y + d) for x, y in m for d in (-1, 1) if (x, y + d) not in m and (x - 1, y + d) in m and (x + 1, y + d) in m}
    return m
def sheet(frames):
    """Frames side by side."""
    w, h = frames[0].w, frames[0].h; s = Pic(w * len(frames), h)
    for i, f in enumerate(frames): s.px.update({(x + i * w, y): c for (x, y), c in f.px.items()})
    return s
def save(p, path):
    """As few bytes as a PNG can: a palette, the first colour of it clear."""
    im = p.image() if isinstance(p, Pic) else p; data = list(im.getdata()); cols = sorted({c for c in data if c[3]}); assert len(cols) < 256, (path, len(cols))
    at = {c: i + 1 for i, c in enumerate(cols)}; out = Image.new('P', im.size); out.putdata([at[c] if c[3] else 0 for c in data])
    out.putpalette([0, 0, 0] + [v for c in cols for v in c[:3]]); out.save(path, optimize=True, **({'transparency': 0} if any(not c[3] for c in data) else {})); return path
