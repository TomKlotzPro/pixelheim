"""The naturalist's hand: what the bestiary's plates are drawn with (needs numpy and Pillow).

The shapes are the opening's (../opening/paint.py), the colours the world's (../hand/kit.py), the light comes from the
upper left. A form is laid in the flat tones its own bulge asks for, coarse where two of them meet as its matter is
(fur, bark, stone); its folds, its scars and its eyes are put by hand over that; `finish` runs the lamp along what looks
left, the dusk along what looks right, and lets the line go where the lamp falls."""
import importlib.util
import math
import sys
from pathlib import Path

import numpy as np

HERE = Path(__file__).resolve().parent
sys.path.append(str(HERE.parent / 'opening'))
from paint import Pic, box, brush, curve, edge, fill, mix, near, oval, poly, raster, rnd, shift, stroke  # noqa: E402,F401
from kit import turn  # noqa: E402,F401

_spec = importlib.util.spec_from_file_location('paintbox', HERE.parent / 'hand/kit.py')
_box = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(_box)

INK, LAMP, DUSK = '2e2036', 'ffeec2', 'a9a6dc'
LIGHT = (-.54, -.62, .57)
CUTS = {3: (.62, .12), 4: (.8, .42, .02), 5: (.88, .62, .3, -.04), 6: (.93, .76, .5, .2, -.1)}


def R(name, a=0, b=6):
    """A matter's tones, light to dark, from its darkest `a` to before `b`."""
    return _box.PAINTBOX[name][a:b][::-1]


def tube(*pts):
    """A limb: a line through (x, y, how thick there)."""
    path = curve([q[:2] for q in pts], False, 16)
    wide = [a[2] + (b[2] - a[2]) * (3 * t * t - 2 * t * t * t) for a, b in zip(pts, pts[1:]) for t in [i / 16 for i in range(16)]] + [pts[-1][2]]

    def draw(d, at, s):
        for (x, y), r in zip(path, wide):
            x, y = at(x, y)
            d.ellipse((x - r * s, y - r * s, x + r * s, y + r * s), fill=255)
    return raster(path, max(wide), draw)


def tufts(pts, n, long, wide=4., lean=0., seed=0):
    """Hair along a line, on its left as one goes: `n` locks, `lean` degrees towards where the line goes."""
    path, out = curve(pts, False, 24), set()
    for i in range(n):
        k = (i + .5 + .5 * (rnd(i, 3, seed) - .5)) / n * (len(path) - 2)
        (x, y), (u, v) = path[int(k)], path[int(k) + 1]
        a = math.atan2(v - y, u - x)
        b, w, l = a - math.radians(90 - lean - 24 * (rnd(i, 5, seed) - .5)), wide * (.8 + .5 * rnd(i, 7, seed)) / 2, long * (.65 + .6 * rnd(i, 9, seed))
        out |= poly((x - math.cos(a) * w, y - math.sin(a) * w), (x + math.cos(a) * w, y + math.sin(a) * w), (x + math.cos(b) * l, y + math.sin(b) * l))
    return out


def grain(x, y, seed=0):
    """Smooth noise, 0 to 1, over maps of x and y."""
    i, j = np.floor(x).astype(np.int64), np.floor(y).astype(np.int64)
    u, v = x - i, y - j
    u, v = u * u * (3 - 2 * u), v * v * (3 - 2 * v)

    def at(a, b):
        n = (a * 374761393 + b * 668265263 + seed * 1274126177) & 0xffffffff
        n = ((n ^ (n >> 13)) * 1274126177) & 0xffffffff
        return ((n ^ (n >> 16)) & 0xffff) / 65535
    return (at(i, j) * (1 - u) + at(i + 1, j) * u) * (1 - v) + (at(i, j + 1) * (1 - u) + at(i + 1, j + 1) * u) * v


def spots(m, n, sx, sy, seed):
    """Where a noise is above `n`: rust, lichen, wear."""
    return {q for q in m if grain(np.array([q[0] / sx]), np.array([q[1] / sy]), seed)[0] > n}


def fern(p, x, y, way, long, tones, dark):
    u, v = math.cos(math.radians(way)), math.sin(math.radians(way))
    pts = [(x, y), (x + u * long * .55, y + v * long * .6), (x + u * long, y + v * long * .8 + long * .22)]
    path, m = curve(pts, False, 10), brush(pts, 1.4, 1.2, .8)
    for i in range(3, len(path) - 1, 2):
        (a, b), (c, d) = path[i], path[i + 1]
        t, z = math.atan2(d - b, c - a), long * .3 * (1 - i / len(path)) + 1.2
        for s in (-1, 1):
            m |= brush([(a, b), (a + math.cos(t + s * 1.05) * z, b + math.sin(t + s * 1.05) * z + .6)], 1.4, 1.2, .6)
    p.form(m, tones, cast=2, line=dark)
    p.line(pts, tones[0], m)


def boot(p, x, y, tones, k=1., tall=13):
    """A boot, its toe to the left, the leg coming down into it at `x`, its sole on `y`."""
    at = lambda *q: [(x + a * k, y + b * k, *c) for a, b, *c in q]
    m = p.form(fill(at((-5, -tall, 1), (5, -tall, 1), (4.6, -6), (5.6, -1, 1), (-2, -1.6), (-12, -1, 1), (-13, -4), (-9, -6.6), (-4.6, -8))), tones, cast=2, fall=.15)
    p.put({q for q in m if q[1] >= y - 2}, INK)
    p.folds(m, tones, (len(tones) - 1, 1.5, *at((-5, -8), (0, -6.6), (5, -8.4))), (0, 1.4, *at((-11, -4.4), (-8, -5.6), (-5, -6))), (len(tones) - 1, 1.3, *at((-5, -tall + 3), (0, -tall + 4), (5, -tall + 3))))
    return m


def hang(a):
    """The pillow that hangs from a shape's edge: round where it is narrow, flat where it is wide."""
    u = np.zeros(a.shape)
    if min(a.shape) > 14:
        h, w = (a.shape[0] + 1) // 2 * 2, (a.shape[1] + 1) // 2 * 2
        big = np.zeros((h, w))
        big[:a.shape[0], :a.shape[1]] = a
        low = hang(big.reshape(h // 2, 2, w // 2, 2).mean((1, 3)) > .5)
        u = np.kron(low, np.ones((2, 2)))[:a.shape[0], :a.shape[1]] * 4
    u = np.pad(u * a, 1)
    m = np.pad(a, 1).astype(float)
    for _ in range(40):
        u[1:-1, 1:-1] = (u[:-2, 1:-1] + u[2:, 1:-1] + u[1:-1, :-2] + u[1:-1, 2:]) / 4 + 1
        u *= m
    return u[1:-1, 1:-1]


class Beast(Pic):
    def __init__(s, w=132, h=108):
        super().__init__(w, h)
        s.under = {}  # a colour's next one down, on its own ramp

    def learn(s, tones):
        s.under.update({a: b for a, b in zip(tones, tones[1:]) if a != b})

    def darken(s, m, by=1):
        for q in m:
            c = s.px.get(q)
            for _ in range(by):
                c = s.under.get(c, c)
            if c:
                s.px[q] = c
        return m

    def before(s, m, soft=None, cast=2, ink=INK):
        """`m` comes in front of what is drawn: its shade falls to the right and down; its line is ink there, and `soft`
        where the light passes."""
        back = set(s.px)
        for k in range(cast, 0, -1):
            s.darken((shift(m, round(k * .7), k) & back) - m)
        for x, y in near(m) & back:
            s.px[x, y] = ink if soft is None or (x - 1, y) in m or (x, y - 1) in m else soft

    def form(s, m, tones, cuts=None, rough=0., flow=0., grit=(7, 1.6), seed=0, soft=True, cast=2, puff=1., fall=0., line=INK, lift=0., light=LIGHT):
        """A form in its tones, light to dark. `rough`, `flow`, `grit`: how ragged the steps are, the way its hair lies
        (degrees), how long and thick a lock is; `fall`: how much darker its foot is than its head; `lift`: lighter by;
        `line`: what is drawn between it and what is behind it (None: nothing); `light`: from elsewhere, as it comes back through a jelly."""
        if not m:
            return m
        s.learn(tones)
        if line:
            s.before(m, tones[-1] if soft else None, cast, line)
        x0, y0 = min(q[0] for q in m), min(q[1] for q in m)
        w, h = max(q[0] for q in m) - x0 + 1, max(q[1] for q in m) - y0 + 1
        a = np.zeros((h, w), bool)
        for x, y in m:
            a[y - y0, x - x0] = True
        u = np.pad(hang(a), 1)
        gx, gy = (u[1:-1, 2:] - u[1:-1, :-2]) / 4 * puff, (u[2:, 1:-1] - u[:-2, 1:-1]) / 4 * puff
        z = np.sqrt(u[1:-1, 1:-1])
        v = (-gx * light[0] - gy * light[1] + z * light[2]) / np.maximum(np.sqrt(gx * gx + gy * gy + z * z), .01) + lift
        y, x = np.mgrid[y0:y0 + h, x0:x0 + w].astype(float)
        if fall:
            v = v - fall * ((y - y0) / h - .5)
        if rough:
            t = np.radians(flow(x, y) if callable(flow) else flow)
            v = v + rough * (grain((x * np.cos(t) + y * np.sin(t)) / grit[0], (y * np.cos(t) - x * np.sin(t)) / grit[1], seed) - .5) * 2
        at = sum((v < k).astype(int) for k in cuts or CUTS[len(tones)])
        for q in m:
            if 0 <= q[0] < s.w and 0 <= q[1] < s.h:
                s.px[q] = tones[at[q[1] - y0, q[0] - x0]]
        s.tidy(m)
        return m

    def folds(s, m, tones, *lines):
        """Strokes thin at both ends on `m`: (tone, how thick, its points)."""
        for tone, w, *pts in lines:
            s.put(brush(pts, 0, w, 0), tones[tone] if isinstance(tone, int) else tone, m)

    def line(s, pts, c, on=None):
        return s.put(stroke(pts), c, on)

    def stone(s, pts, tones, t=2, seed=0, cast=1):
        """A dressed stone: its top in the light, its foot and its right side out of it, chipped."""
        m = poly(*pts) if len(pts) > 3 else fill(pts)
        s.learn(tones)
        s.before(m, None, cast)
        n = len(tones) - 1
        s.put(m, tones[t])
        s.put(m - shift(m, -2, -2), tones[min(n, t + 1)])
        s.put(m - shift(m, 1, 2), tones[max(0, t - 1)])
        s.put((m - shift(m, 1, 1)) - (m - shift(m, -2, -1)), tones[max(0, t - 2)])
        x0, y0 = min(q[0] for q in m), min(q[1] for q in m)
        w, h = max(q[0] for q in m) - x0, max(q[1] for q in m) - y0
        for i in range(max(1, len(m) // 70)):
            x, y = x0 + 2 + round(rnd(i, 1, seed) * max(0, w - 5)), y0 + 3 + round(rnd(i, 2, seed) * max(0, h - 5))
            s.put({(x, y), (x + 1, y)}, tones[min(n, t + 1)], m)
            s.put({(x + 1, y + 1)}, tones[max(0, t - 1)], m)
        return m

    def block(s, pts, tones, t=2, inset=.34, seed=0, cast=3, at=None):
        """A stone with its corners off: its front in tone `t`, its sides by where they look."""
        m = poly(*pts)
        s.learn(tones)
        s.before(m, None, cast)
        n, cx, cy = len(tones) - 1, sum(q[0] for q in pts) / len(pts), sum(q[1] for q in pts) / len(pts)
        ax, ay = at or (cx - 1, cy - 1)
        s.put(m, tones[t])
        for a, b in zip(pts, pts[1:] + pts[:1]):
            u, v = b[1] - a[1], a[0] - b[0]
            if u * ((a[0] + b[0]) / 2 - cx) + v * ((a[1] + b[1]) / 2 - cy) < 0:
                u, v = -u, -v
            lit = (u * -.6 + v * -.8) / (math.hypot(u, v) or 1)
            by = -2 if lit > .72 else -1 if lit > .1 else 1 if lit > -.72 else 2
            s.put(poly(a, b, (b[0] + (ax - b[0]) * inset, b[1] + (ay - b[1]) * inset), (a[0] + (ax - a[0]) * inset, a[1] + (ay - a[1]) * inset)) & m, tones[max(0, min(n, t + by))])
        inner = poly(*[(x + (ax - x) * inset, y + (ay - y) * inset) for x, y in pts])
        for i in range(len(m) // 60):  # its pits
            x, y = sorted(inner)[int(rnd(i, 1, seed) * (len(inner) - 1))] if inner else (0, 0)
            s.put({(x, y), (x + 1, y)}, tones[min(n, t + 1)], inner)
            s.put({(x + 1, y + 1)}, tones[max(0, t - 1)], inner)
        s.put({q for q in edge(inner, -1, 0) | edge(inner, 0, -1) if rnd(*q, seed) > .45}, tones[max(0, t - 1)], m)
        return m

    def moss(s, on, tones, deep=4, seed=0, drip=3):
        """What grows on top of `on`, hanging over its edge."""
        top = {}
        for x, y in on:
            top[x] = min(y, top.get(x, y))
        m = {(x, y) for x, y in on if y < top[x] + deep + drip * (grain(np.array([x / 2.6]), np.array([.5]), seed)[0] - .3) * 2}
        m |= {(x, y - 1) for x, y in m if (x, y - 1) not in on and rnd(x // 2, 2, seed) > .4}
        s.darken(shift(m, 0, 1) - m)
        s.form(m, tones, rough=.5, grit=(2.6, 2), seed=seed, line=None, lift=.1)
        return m

    def finish(s, lamp=.42, dusk=.3):
        """The lamp and the dusk on its edges, then one line round it all."""
        whole = set(s.px)
        for x, y in whole:
            c = s.px[x, y]
            if c == INK:
                continue
            if (x - 1, y) not in whole:
                s.px[x, y] = mix(c, LAMP, lamp)
            elif (x, y - 1) not in whole:
                s.px[x, y] = mix(c, LAMP, lamp * .6)
            elif (x + 1, y) not in whole:
                s.px[x, y] = mix(c, DUSK, dusk)
        s.outline(INK)
        for x, y in near(whole):
            if (x + 1, y) in whole and s.px[x + 1, y] != INK and (x - 1, y) not in whole and (x, y - 1) not in whole:
                s.px[x, y] = mix(INK, s.px[x + 1, y], .34)
        return s

    def cut(s):
        im = s.image()
        return im.crop(im.getbbox())
