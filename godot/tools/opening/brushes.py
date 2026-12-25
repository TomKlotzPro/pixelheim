"""The opening's brushes: shapes are sets of pixels, a Layer keeps a colour for each. 480 x 270 art pixels, no blending."""
import json, math, os, sys
from PIL import Image, ImageDraw
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.append(f'{HERE}/../portraits')
from kit import curve, turn
W, H = 480, 270
INK = '2e2036'

def rgb(c): return tuple(int(c[i:i + 2], 16) for i in (0, 2, 4))
def mix(a, b, t): return '%02x%02x%02x' % tuple(round(p + (q - p) * t) for p, q in zip(rgb(a), rgb(b)))

# ---------------------------------------------------------------- shapes
def raster(pts, pad, draw, S=4):
    x0, y0 = math.floor(min(q[0] for q in pts) - pad) - 1, math.floor(min(q[1] for q in pts) - pad) - 1
    w, h = math.ceil(max(q[0] for q in pts) + pad) + 1 - x0, math.ceil(max(q[1] for q in pts) + pad) + 1 - y0
    im = Image.new('L', (w * S, h * S)); draw(ImageDraw.Draw(im), lambda x, y: ((x - x0) * S, (y - y0) * S), S); d = im.resize((w, h), Image.BOX).tobytes()
    return {(x0 + i % w, y0 + i // w) for i, v in enumerate(d) if v > 127}
def fill(pts):
    """A smooth shape; (x, y, 1) is a sharp corner."""
    c = curve(pts); return raster(c, 0, lambda d, at, S: d.polygon([at(*q) for q in c], fill=255))
def poly(*pts): return raster(pts, 0, lambda d, at, S: d.polygon([at(*q[:2]) for q in pts], fill=255))
def width(t, w):
    """A width along a stroke, from its widths at even steps."""
    u = t * (len(w) - 1); i = min(len(w) - 2, int(u)); u -= i; u = u * u * (3 - 2 * u); return w[i] * (1 - u) + w[i + 1] * u
def brush(pts, *w):
    """A stroke whose width goes through `w`, evenly along it."""
    path = curve(pts, False, 24); n = len(path) - 1
    def draw(d, at, S):
        for i, q in enumerate(path):
            r = width(i / n, w) * S / 2; x, y = at(*q)
            if r > 0: d.ellipse((x - r, y - r, x + r, y + r), fill=255)
    return raster(path, max(w), draw)
def stroke(pts, k=40):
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
def box(x, y, w, h): return {(i, j) for i in range(int(x), int(x + w)) for j in range(int(y), int(y + h))}
def near(m): return {(x + a, y + b) for x, y in m for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1))} - m
def shift(m, a, b): return {(x + a, y + b) for x, y in m}
def edge(m, a, b, skip=()):
    """The pixels of a shape with nothing of it on the (a, b) side: where a light from there catches it."""
    return {(x, y) for x, y in m if (x + a, y + b) not in m and (x + a, y + b) not in skip}
def heights(top, k=90):
    """A line of points as a height for each column."""
    ys = {}
    for x, y in curve(top, False, k): ys.setdefault(math.floor(x), y)
    return ys
def under(top, x0=0, x1=W, foot=H):
    ys = heights(top); last = ys[min(ys)]; m = set()
    for x in range(x0, x1): last = ys.get(x, last); m |= {(x, y) for y in range(round(last), foot)}
    return m

def rnd(x, y=0, s=0):
    n = (x * 374761393 + y * 668265263 + s * 1274126177) & 0xffffffff; n = ((n ^ n >> 13) * 1274126177) & 0xffffffff
    return ((n ^ n >> 16) & 0xffff) / 65535
def noise(x, y, s=0):
    i, j = math.floor(x), math.floor(y); u, v = x - i, y - j; u, v = u * u * (3 - 2 * u), v * v * (3 - 2 * v)
    return (rnd(i, j, s) * (1 - u) + rnd(i + 1, j, s) * u) * (1 - v) + (rnd(i, j + 1, s) * (1 - u) + rnd(i + 1, j + 1, s) * u) * v

def tube(pts, *w):
    """A round limb: {pixel: (how far along 0..1, how far across -1..1, the way across)}; its left side going along is -1."""
    path = curve(pts, False, 24); n = len(path) - 1; out = {}
    for i, (cx, cy) in enumerate(path):
        a, b = path[max(0, i - 1)], path[min(n, i + 1)]; l = math.hypot(b[0] - a[0], b[1] - a[1]) or 1; nx, ny = -(b[1] - a[1]) / l, (b[0] - a[0]) / l
        r = width(i / n, w) / 2
        if r <= .3: continue
        for x in range(math.floor(cx - r), math.ceil(cx + r) + 1):
            for y in range(math.floor(cy - r), math.ceil(cy + r) + 1):
                u, v = x + .5 - cx, y + .5 - cy; q = (u * u + v * v) / (r * r)
                if q <= 1 and ((x, y) not in out or q < out[x, y][3]): s = (u * nx + v * ny) / r; out[x, y] = (i / n, s, (nx, ny), q)
    return {k: v[:3] for k, v in out.items()}
def lit(v, light):
    """How much of a light (a unit vector: x right, y down, z to us) a tube's pixel gets."""
    _, s, (nx, ny) = v; return nx * s * light[0] + ny * s * light[1] + math.sqrt(max(0, 1 - s * s)) * light[2]
def ball(cx, cy, rx, ry, light):
    """The same for a round thing."""
    def f(x, y):
        a, b = (x + .5 - cx) / rx, (y + .5 - cy) / ry; q = a * a + b * b
        if q > 1: q = math.sqrt(q); a, b, q = a / q, b / q, 1
        return a * light[0] + b * light[1] + math.sqrt(1 - q) * light[2]
    return f

def jag(v, s=0):
    """Noise with corners: straight from one value to the next."""
    i = math.floor(v); return rnd(i, 7, s) * (1 - v + i) + rnd(i + 1, 7, s) * (v - i)
def peaks(l, tops, foot, cols, seed=0):
    """A far range: `tops` are (x, y, how wide it falls, which way its ridge leans); the later ones stand in front. The moon is on their left. Its silhouette comes back."""
    out = set()
    for n, (px, py, k, lean) in enumerate(tops):
        half = lambda y, s: (y - py) * k + (jag((y - py) / 7, s) - .3) * min(6, (y - py) * .5)
        m = {(x, y) for y in range(py, foot) for x in range(math.floor(px - half(y, seed + n)), math.ceil(px + half(y, seed + n + 50) * 1.1) + 1)}
        def f(x, y):
            d = y - py; r = px + d * lean + (jag(d / 9, seed + n + 9) - .5) * min(16, d * .7); s = (x - r) / (d * k + 4); w = x + d * lean * 2
            if s < 0: return .8 + d / 26 + (1.7 if s > -.75 and s < -.16 and jag(w / 7, seed + 2) + jag(d / 11, seed + 5) > 1.12 else 0)
            return 3.0 + d / 34 - (1.2 if .12 < s < .7 and jag(w / 8, seed + 3) + jag(d / 13, seed + 6) > 1.2 else 0)
        l.put(near(m) - out, cols[-1], out); l.tone(m, cols, f); l.runs(m, 2); l.tidy(m); out |= m
    return out
def bank(l, y0, foot, cols, seed=0, size=11, x0=0, x1=W):
    """A bank of cloud seen from above, the moon on its heads: rounds of every size on one line."""
    puffs = []; x = x0 - size
    while x < x1 + size: r = size * (.45 + 1.0 * rnd(int(x), seed, 3)); puffs.append((x, y0 + r * .35 - size * .5 * rnd(int(x), seed, 4), r)); x += r * (.7 + .5 * rnd(int(x), seed, 5))
    top = {}
    for x in range(x0, x1):
        for cx, cy, r in puffs:
            if abs(x + .5 - cx) < r: y = cy - math.sqrt(r * r - (x + .5 - cx) ** 2) * .8; top[x] = min(top.get(x, foot), y)
    m = {(x, y) for x, t in top.items() for y in range(math.floor(t), foot)}
    def f(x, y):
        q = min(((math.hypot(x + .5 - cx, (y + .5 - cy) / .8) / r, cx, cy, r) for cx, cy, r in puffs if abs(x - cx) < r * 1.2), default=(2, x, y0, size)); d, cx, cy, r = q
        return (y - top[x]) / size * 1.7 + (1.3 if y - top[x] > 1 else 0) + max(0, (x - cx) / r) * .9 + (.7 if d > .9 and y > cy - r * .3 else 0)
    l.tone(m, cols, f, .5, (9, 3), seed); l.runs(m, 3); l.tidy(m); return m

# ---------------------------------------------------------------- a sheet of paper
class Layer:
    def __init__(s, w=W, h=H, at=(0, 0)): s.w, s.h, s.at, s.px = w, h, at, {}
    def put(s, m, c, on=None):
        x0, y0 = s.at
        for x, y in m:
            if x0 <= x < x0 + s.w and y0 <= y < y0 + s.h and (on is None or (x, y) in on): s.px[x, y] = c
        return m
    def ink(s, m, c, line=INK, on=None):
        """A thing in front of the others: its line round it, then its colour."""
        s.put(near(m), line, on); return s.put(m, c)
    def tone(s, m, cols, f, j=0, k=(7, 2), seed=0):
        """Colour laid in strokes: `f` is the step in `cols` (0 the lightest), `j` how ragged the steps are, `k` how long and thick the strokes."""
        n = len(cols) - 1; x0, y0 = s.at
        for x, y in m:
            if x0 <= x < x0 + s.w and y0 <= y < y0 + s.h: s.px[x, y] = cols[max(0, min(n, math.floor(f(x, y) + ((noise(x / k[0], y / k[1], seed) - .5) * j if j else 0))))]
        return m
    def runs(s, m, n=3, down=False):
        """No crumbs: along a row (or down a column), a run shorter than `n` takes the colour before it."""
        lines = {}; at = (lambda a, b: (a, b)) if down else (lambda a, b: (b, a))
        for x, y in m:
            if (x, y) in s.px: a, b = (x, y) if down else (y, x); lines.setdefault(a, []).append(b)
        for a, bs in lines.items():
            bs.sort(); i = 0; prev = None
            while i < len(bs):
                j = i
                while j + 1 < len(bs) and bs[j + 1] == bs[j] + 1 and s.px[at(a, bs[j + 1])] == s.px[at(a, bs[i])]: j += 1
                if j - i + 1 < n and prev is not None and bs[i] - 1 == prev[0]:
                    for b in bs[i:j + 1]: s.px[at(a, b)] = prev[1]
                prev = (bs[j], s.px[at(a, bs[j])]); i = j + 1
    def tidy(s, m):
        """No lone pixel: it takes the colour most of its neighbours have."""
        for x, y in sorted(m):
            if (x, y) not in s.px: continue
            q = [s.px[r] for r in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)) if r in m and r in s.px]
            if q and s.px[x, y] not in q: s.px[x, y] = max(sorted(set(q)), key=q.count)
    def stamp(s, x, y, text, pal, flip=False):
        """Typed pixels, a letter each."""
        rows = text.strip('\n').split('\n'); w = max(map(len, rows))
        for j, r in enumerate(rows):
            r = r.ljust(w); r = r[::-1] if flip else r
            for i, ch in enumerate(r):
                if ch not in '. ': s.put({(x + i, y + j)}, pal[ch])
    def tint(s, m, to, k):
        """A light or a shade over what is there, by a few flat steps."""
        for q in m:
            if q in s.px: s.px[q] = mix(s.px[q], to, k)
    def image(s):
        im = Image.new('RGBA', (s.w, s.h)); d = im.load(); x0, y0 = s.at; c = {k: rgb(k) + (255,) for k in set(s.px.values())}
        for (x, y), k in s.px.items():
            if x0 <= x < x0 + s.w and y0 <= y < y0 + s.h: d[x - x0, y - y0] = c[k]
        return im

def pack(im):
    """The same pixels as a palette's, when they are few enough: a third of the weight."""
    cols = sorted({p if p[3] else (0, 0, 0, 0) for p in im.getdata()})
    if len(cols) > 256: return im
    at = {c: i for i, c in enumerate(cols)}; out = Image.new('P', im.size); out.putdata([at[p if p[3] else (0, 0, 0, 0)] for p in im.getdata()])
    out.putpalette([v for c in cols for v in c[:3]]); out.info['transparency'] = bytes(c[3] for c in cols); return out
def sheet(frames):
    """Frames side by side."""
    w, h = frames[0].w, frames[0].h; im = Image.new('RGBA', (w * len(frames), h))
    for i, f in enumerate(frames): im.paste(f.image(), (i * w, 0))
    return im
class Picture:
    """A picture's folder: its layers and sheets, and the json that says how they lie."""
    def __init__(s, n, camera): s.n, s.dir, s.j = n, f'{HERE}/{n}/', {'layers': [], 'camera': camera, 'sheets': [], 'lights': []}; os.makedirs(s.dir, exist_ok=True)
    def save(s, im, name): im = pack(im); im.save(s.dir + name, optimize=True, **({'transparency': im.info['transparency']} if im.mode == 'P' else {}))
    def layer(s, l, depth): name = f"{len(s.j['layers'])}.png"; s.save(l.image(), name); s.j['layers'].append([name, depth]); return len(s.j['layers']) - 1
    def sheet(s, name, frames, depth, over, **how):
        """`over`: the layer it lies just above."""
        s.save(sheet(frames), name + '.png'); s.j['sheets'].append({'file': name + '.png', 'frames': len(frames), 'at': list(frames[0].at), 'depth': depth, 'over': over, **how})
    def done(s): open(s.dir + f'{s.n}.json', 'w').write(json.dumps(s.j, indent=1) + '\n')
