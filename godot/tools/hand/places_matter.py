"""What things are made of once they have been used: cloth with weight in it, rope, old iron, grey wood. Light from the upper left."""
from things_shapes import *
from places_walls import M, LEAF, lined, recode, stand
from places_ways import lump

HEMP, GREY = 'blackstraw', 'drift'


def hang(c, m, u, v, edges, ramp, base, tones=(0, 1, 0, -1, -2)):
    """Cloth that hangs. `u`, `v`: 0 to 1 across it and down it. `edges`: where one fold ends and the next begins, at its head and at
    its foot: each is light on its left and dark in the hollow after it."""
    t = np.full(m.shape, base)
    for (a0, a1), (b0, b1) in zip(edges, edges[1:]):
        a, b = a0 + (a1 - a0) * v, b0 + (b1 - b0) * v
        f = (u - a) / np.maximum(b - a, 1e-6)
        t = np.where((f >= 0) & (f < 1), base + np.select([f < .1, f < .36, f < .64, f < .88], tones[:4], tones[4]), t)
    c.fill(m, ramp, tidy(np.clip(t, 0, 5), m, 2))


def creased(t, c, x, y, pulls):
    """Steps `t` of light with cloth pulled tight from a point: `pulls`, (which way, in degrees, 90 is down; how far): each a dark
    edge and a lit one, opening as it goes."""
    yy, xx = M.grid_of(c)
    for a, long in pulls:
        ca, sa = np.cos(np.radians(a)), np.sin(np.radians(a))
        along, off = (xx - x) * ca + (yy - y) * sa, (yy - y) * ca - (xx - x) * sa
        run, wide = (along > 1) & (along < long), .6 + along * .07
        t = t - (run & (off >= 0) & (off < wide)) + (run & (off < 0) & (off > -wide))
    return t


def patch(c, x, y, w, h, ramp, t, lean=0.):
    """A piece sewn over a hole, a little aslant, its stitches longer than they need be."""
    for j in range(h):
        i = x + round(j * lean)
        c.rect(i, y + j, i + w - 1, y + j, C(ramp, t)); c.dot(i + w - 1, y + j, C(ramp, t - 1))
        if j % 3 == 1:
            c.dot(i, y + j, C(ramp, t - 2)); c.dot(i + w - 1, y + j, C(ramp, t - 2))
    for i in range(1, w - 1):
        c.dot(x + i, y, C(ramp, t + 1 if i % 3 else t - 2)); c.dot(x + round((h - 1) * lean) + i, y + h - 1, C(ramp, t - 1 if i % 3 else t - 2))


def slack(x0, y0, x1, y1, sag=0):
    """The way a rope hangs between two points, a point a pixel."""
    n = int(max(abs(x1 - x0), abs(y1 - y0) + 2 * sag, 1))
    pts = [(round(x0 + (x1 - x0) * i / n), round(y0 + (y1 - y0) * i / n + sag * 4 * (i / n) * (1 - i / n))) for i in range(n + 1)]
    return [p for i, p in enumerate(pts) if not i or p != pts[i - 1]]


def rope(c, pts, thick=2, t=4, ramp=HEMP):
    """A laid rope: its strands turn, light on its back, dark on its belly."""
    for i, (x, y) in enumerate(pts):
        (xa, ya), (xb, yb) = pts[max(0, i - 1)], pts[min(len(pts) - 1, i + 1)]
        steep = abs(yb - ya) > abs(xb - xa)
        for k in range(thick):
            c.dot(x + k * steep, y + k * (not steep), C(ramp, max(0, t - 2 * k + (i % 4 == 0) - (i % 4 == 2))))


def turns(c, xa, xb, y, n, t=4, ramp=HEMP):
    """`n` turns of a rope round something: they sag a little, and each lies on the one below."""
    for k in range(n):
        for x in range(xa, xb + 1):
            f = (x - xa) / max(1, xb - xa)
            dy, dim = int(round(np.sin(np.pi * f) * 1.2)), (f > .45) + (f > .8)
            c.dot(x, y + 2 * k + dy, C(ramp, t - dim + ((x + k) % 4 == 0))); c.dot(x, y + 2 * k + dy + 1, C(ramp, max(0, t - 2 - dim)))


def coil(c, cx, y, r, n, t=4, ramp=HEMP):
    """A rope laid down in rounds, the last on top."""
    yy, xx = M.grid_of(c)
    for k in range(n):
        cy, x, rx = y - r * .4 - 2 * k, cx + (k % 2), r - .4 * k
        ring = ellipse(c.h, c.w, x, cy, rx, rx * .42)
        c.fill(move(ring, 0, 1) & ~ring, ramp, 1)
        a = np.arctan2((yy - cy) / .42, xx - x) * rx / 2
        c.fill(ring, ramp, t - (np.floor(a) % 3 == 0) - (xx > x + rx * .3))
    c.fill(ellipse(c.h, c.w, cx + (n - 1) % 2, y - r * .4 - 2 * (n - 1), r * .45, r * .17), ramp, 0)


def iron(c, m, seed, t=2, rust=.58, light=None):
    """Old iron: dark, a hard light on its upper left edge, rust where the water stays. `light`: a map of steps, for what is round."""
    n, step = noise(c.h, c.w, 5, seed, 4), 0 if light is None else light
    c.fill(m, 'blackiron', np.clip(t + step, 0, 4))
    eaten = m & (n > rust)
    c.fill(eaten, 'rust', np.clip(np.where(n > rust + .14, 3, 2) + step, 0, 5))
    for e, by in ((m & ~move(m, -1, -1), -1), (m & ~move(m, 1, 1), 1)):
        c.shade(e, by)


def round_(xx, cx, half):
    """The steps of light on something round, for `iron` and for `C.shade`."""
    f = (xx - cx) / half
    return np.select([f < -.72, f < -.28, f < .3, f < .74], [0, 1, 0, -1], -2)


def rock(c, x, y, w, h, seed, ramp='ash', base=2.8):
    """A stone with corners, `w` wide where it stands on row `y`, cut in planes."""
    g = rng(seed)
    a, b, d = g.uniform(.16, .4), g.uniform(.58, .88), g.uniform(-.12, .12)
    lump(c, [(x, y), (x + .07 * w, y - h * .52), (x + w * a, y - h), (x + w * b, y - h * (.84 + d)), (x + w, y - h * .4), (x + w * .95, y)], (x + w * (.46 + d), y - h * .56), ramp, base)
