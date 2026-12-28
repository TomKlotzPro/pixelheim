"""The rock and the masonry of the places under the ground: walls from the front, their tops, their floors, and what gathers where a wall meets its floor.
All of it is cut from bands 128 px long that close on themselves: nothing one sees comes back before the eighth cell."""
from kit import *

W, M = 128, 40  # a band's length, and the margin round it: what crosses its end is drawn on both sides
HIGH, UP = 56, 24  # a wall as high as one can stand, and how much of it is above the two cells a lower one has
EDGE = 12  # how far into the rock its top's edge is drawn
S = 'stone'
TILE = {'foot': [9, 17], 'cell': [1, 1]}
OVER = {'over': True}
Y16, X16 = np.mgrid[0:16, 0:16]


class Band(Cel):
    """A picture that closes on itself left to right, and top to bottom too when it is a floor (as high as it is long)."""

    def __init__(self, high=32):
        self.my = M if high == W else 0
        super().__init__(W + 2 * M, high + 2 * self.my)
        self.yy, self.xx = np.mgrid[0:self.h, 0:self.w]

    def each(self, *pts):
        """The same points, wherever they show."""
        for oy in (-W, 0, W) if self.my else (0,):
            for ox in (-W, 0, W):
                q = [(x + ox + M, y + oy + self.my) for x, y in pts]
                xs, ys = zip(*q)
                if max(xs) > -4 and min(xs) < self.w + 4 and max(ys) > -4 and min(ys) < self.h + 4:
                    yield q

    def whole(self, a):
        """An array as large as what the band repeats, with the margin round it."""
        return np.pad(a, ((self.my, self.my), (M, M)), 'wrap')

    def piece(self, x, y, w=16, h=16):
        c = Cel(w + 2, h + 2)
        at = (slice(y + self.my, y + self.my + h), slice(x + M, x + M + w))
        c.c[1:-1, 1:-1], c.glow[1:-1, 1:-1] = self.c[at], self.glow[at]
        return c


def ring(h, ny, nx, seed, w=W):
    """Value noise in 0..1 that closes on itself, `ny` by `nx` cells over `h` by `w` px."""
    g = rng(seed).random((ny, nx))
    y, x = np.arange(h) * ny / h, np.arange(w) * nx / w
    yi, xi = y.astype(int), x.astype(int)
    fy, fx = y - yi, x - xi
    fy, fx = (fy * fy * (3 - 2 * fy))[:, None], (fx * fx * (3 - 2 * fx))[None, :]
    a, b = g[yi % ny][:, xi % nx], g[yi % ny][:, (xi + 1) % nx]
    c, d = g[(yi + 1) % ny][:, xi % nx], g[(yi + 1) % ny][:, (xi + 1) % nx]
    return (a * (1 - fx) + b * fx) * (1 - fy) + (c * (1 - fx) + d * fx) * fy


def tile16(code, where=None):
    """A 16 x 16 map of codes as a piece."""
    c = Cel(18, 18)
    c.c[1:-1, 1:-1] = code if where is None else np.where(where, code, -1)
    return c


# ---- the marks of a hand: stones, breaks, water, roots, moss

def stone(c, pts, ramp, tone, seed, turn=.6, chip=.45, calm=False, seat=False):
    """One stone, cut and old: a lip in the light above and on its left, a foot in the shade, a plane that turns away, corners gone.
    `calm`: a flag in a floor, hardly more than its shape. `seat`: it lies loose, on its own dark."""
    for q in c.each(*pts) if isinstance(c, Band) else [pts]:
        g = rng(seed)
        m = poly(c.h, c.w, q)
        size = np.ptp(q, 0).mean()
        for x, y in q:
            if g.random() < chip:
                m &= ~ellipse(c.h, c.w, x, y, *(size * g.uniform(.08, .2, 2)))
        yy, xx = np.mgrid[0:c.h, 0:c.w]
        (cx, cy), wide = np.mean(q, 0), max(x for x, _ in q) - min(x for x, _ in q)
        a, d, turned, k = g.uniform(-.4, 1.2), g.uniform(.08, .3) * wide, g.random() < turn, g.uniform(-.35, .3) * wide
        up, left, down, right = m & ~move(m, 0, 1), m & ~move(m, 1, 0), m & ~move(m, 0, -1), m & ~move(m, -1, 0)
        if seat:
            c.fill((move(m, 0, 1) | move(m, 1, 1) | move(m, 1, 0) | move(m, -1, 1)) & ~m, ramp, 0)
        if calm:
            t = np.where(up & (np.abs(xx - cx - k) < wide * .3), tone + 1, tone)
        else:
            t = np.where(turned & ((xx - cx) * np.cos(a) + (yy - cy) * np.sin(a) * 1.6 > d), tone - 1, tone)
            t = np.where(down | right, tone - 1, t)
            t = np.where(up | (left & (yy < cy + 1)), tone + 1, t)
            t = np.where(up & (xx > cx + k), tone + (g.random() < .5), t)
        c.fill(m, ramp, np.maximum(t, 0))


def cleft(c, pts, ramp, tone):
    """A crack in a stone of that `tone`: its dark, and its far lip in the light."""
    for q in c.each(*pts) if isinstance(c, Band) else [pts]:
        for by, t in ((1, tone + 1), (0, max(0, tone - 2))):
            for (x0, y0), (x1, y1) in zip(q, q[1:]):
                c.line(x0 + by, y0, x1 + by, y1, C(ramp, t))


def courses(b, levels, joints, ramp, seed, tones, sag=1.1, through=(), **how):
    """Old walling. `levels`: where each course lay before the years bent it; `joints`: where its stones meet; `through`: stones (x0, x1, from, to) that hold several courses."""
    g = rng(seed)
    n = len(levels) - 1
    round_ = b.my and n  # a floor's last line is its first
    p = g.uniform(0, 6.28, (n + 1, 2))

    def bend(k, x):
        j = k % n if round_ else k
        return levels[k] + sag * (.6 * np.sin(x * np.pi / 64 * (1 + j % 2) + p[j, 0]) + .4 * np.sin(x * np.pi / 64 * 5 + p[j, 1]))

    def lean(x):
        return .9 * np.sin(x % W * 12.99 + seed)

    laid = [(x, (row + [row[0] + W])[i + 1], k, k + 1) for k, row in enumerate(map(list, joints)) for i, x in enumerate(row)]
    for i, (x0, x1, k0, k1) in enumerate(laid + list(through)):
        stone(b, [(x0 + .9 + lean(x0), bend(k0, x0) + .8), (x1 - .9 + lean(x1), bend(k0, x1) + .8), (x1 - .9 - lean(x1), bend(k1, x1) - .6), (x0 + .9 - lean(x0), bend(k1, x0) - .6)],
              ramp, tones[i % len(tones)], seed * 100 + i, **how)


def seep(b, x, y0, y1, wide, seed=0, light=('slate', 5)):
    """Water comes through here: the stone goes dark where it runs, it gathers on every edge it crosses, and there the light finds it."""
    for ((px, py),) in b.each((x, y0)):
        mid = px + .9 * np.sin((b.yy - py) / 3.3 + seed)
        m = (np.abs(b.xx - mid) < wide * (.45 + .55 * (b.yy - py) / (y1 - y0))) & (b.yy >= py) & (b.yy <= py + y1 - y0) & b.a
        t = b.c % 8
        lip = m & (t > np.roll(t, 1, 0)) & (t > 1)
        b.shade(m & ~lip, -1); b.shade(m & (np.abs(b.xx - mid) < .9) & ~lip, -1)
        b.fill(lip, light[0], light[1] - 1); b.fill(lip & (np.abs(b.xx - mid) < 1.4), *light)


def root(c, pts, ramp='soil'):
    """A root that has found its way in."""
    for q in c.each(*pts) if isinstance(c, Band) else [pts]:
        for dx, dy, code in ((1, 1, INK), (1, 0, C(ramp, 1)), (0, 0, C(ramp, 3))):
            for k, ((x0, y0), (x1, y1)) in enumerate(zip(q, q[1:])):
                if dx and not dy and k == len(q) - 2:
                    continue  # its end is a thread
                c.line(x0 + dx, y0 + dy, x1 + dx, y1 + dy, code)


def moss(c, x, y, n):
    """Moss along a ledge whose first pixel is (x, y): its top in the light, a thread or two that hang."""
    for ((px, py),) in c.each((x, y)) if isinstance(c, Band) else [((x, y),)]:
        for i in range(n):
            if 0 < i < n - 1:
                c.dot(px + i, py - 1, C('moss', 3 if i == 1 else 2))
            c.dot(px + i, py, C('moss', 1 if i % 4 == 3 or i > n * .6 else 2))
            if (i * 7 + n) % 5 == 1:
                c.dot(px + i, py + 1, C('moss', 1))


def drift(b, x0, x1, high, low, ramp, tones, seed):
    """What the years have swept against the wall: `high` px up its face, `low` px out over the floor. `tones`: its crest, its body, its hem."""
    g = rng(seed)
    a, z = g.uniform(-1, 1, 9), g.uniform(-1, 1, 9)
    for (xa, _), (xb, _) in b.each((x0, 8), (x1, 8)):
        f = np.clip((b.xx - xa) / (xb - xa), 0, 1)
        arch = np.sin(np.pi * f) ** .7
        top, foot = 8 - high * arch + np.interp(f, np.linspace(0, 1, 9), a) * .9, 8 + low * arch + np.interp(f, np.linspace(0, 1, 9), z) * 1.1
        m = (b.yy >= top) & (b.yy <= foot) & (b.xx > xa) & (b.xx < xb)
        b.fill(m, ramp, np.where(b.yy < top + 1, tones[0], np.where(b.yy > foot - 1, tones[2], tones[1])))


def rubble(b, spots, ramp, seed):
    """Fallen stones: (x, y of its foot, w, h, tone)."""
    for i, (x, y, w, h, t) in enumerate(spots):
        g = rng(seed + i)
        r = g.uniform(-.8, .8, 10)
        stone(b, [(x - w / 2 + r[0], y - h * .4 + r[1]), (x - w * .22 + r[2], y - h), (x + w * .3 + r[4], y - h * .92 + r[5] * .5), (x + w / 2, y - h * .35 + r[7]), (x + w * .34, y), (x - w * .36 + r[8], y)],
              ramp, t, seed * 7 + i, turn=1, chip=0, seat=True)


def pebble(b, x, y, w, ramp, tone):
    """A stone trodden into the floor: its back in the light, hardly a shadow."""
    for ((px, py),) in b.each((x, y)):
        m = ellipse(b.h, b.w, px, py, w / 2, w * .3)
        b.fill(move(m, 0, 1) & ~m, ramp, tone - 1); b.fill(m, ramp, tone); b.fill(m & ~move(m, 0, 1) & (b.xx < px + w * .3), ramp, tone + 1)


def pool(b, x, y, rx, ry, seed, ramp='slate', tone=1, rim=None):
    """A little water, quite still: one flat dark, and the light in level strokes."""
    for ((px, py),) in b.each((x, y)):
        a = np.arctan2(b.yy - py, b.xx - px)
        m = np.hypot((b.xx - px) / rx, (b.yy - py) / ry) < 1 + .13 * np.sin(a * 3 + seed) + .08 * np.sin(a * 5 + seed * 2)
        if rim:
            b.fill(grow(m) & b.a, *rim)
        b.fill(m, ramp, tone); b.fill(m & ~move(m, 0, 1), ramp, tone - 1)
        for dx, dy, n in ((-.5, .1, .7), (.1, .5, .45)):
            for i in range(int(rx * n)):
                b.dot(px + rx * dx + i, py + ry * dy, C(ramp, tone + 2 + (i > 0)))


# ---- how a band is cut up

def strip(b, y=0, h=None, **how):
    """A whole band as one piece, its margins off."""
    c = Cel(W + 2, (h or b.h - 2 * b.my) + 2)
    at = (slice(y + b.my, y + b.my + c.h - 2), slice(M, M + W))
    c.c[1:-1, 1:-1], c.glow[1:-1, 1:-1] = b.c[at], b.glow[at]
    return c, dict(TILE, **how)


def floors(b):
    """A floor, and the same in the walls' shade, its first rows again under its last."""
    low = Band(W)
    low.c = shift(b.c, -1)
    return {'floor': strip(b), 'floor_low': strip(low, h=W + 8)}


def edge(mask, seed=0, inset=2, wave=1.6, r=5):
    """How deep each pixel of a cell lies in its own matter, and the side it is nearest to (0 N, 1 E, 2 S, 3 W).
    `mask`: which neighbours are of that matter too (N 1, E 2, S 4, W 8). The edge leaves the cell `inset` px in, always."""
    y, x = Y16.astype(float), X16.astype(float)
    g = rng(1000 + seed * 16 + mask)
    calm = np.sin(np.pi * np.arange(16) / 15) ** .6

    def line():
        return inset + np.round(calm * wave * np.interp(np.arange(16), [0, 3, 6, 9, 12, 15], g.uniform(-1, 1, 6)))
    far = np.full((16, 16), 99.)
    d = [y - line()[None, :] if not mask & 1 else far, 15 - x - line()[:, None] if not mask & 2 else far,
         15 - y - line()[None, :] if not mask & 4 else far, x - line()[:, None] if not mask & 8 else far]
    deep = np.min(d, axis=0)
    for a, b in ((0, 1), (0, 3), (2, 1), (2, 3)):
        near = (d[a] < r) & (d[b] < r)
        deep = np.where(near, np.minimum(deep, r - np.hypot(r - d[a], r - d[b])), deep)
    return deep, np.argmin(d, axis=0)


def rim(paint):
    """The top of a wall along its edge, as four strips one under the other: its north side, its east, its south, its west (EDGE px deep, the line round it first).
    `paint(deep, side, along)`: the codes from how deep in the rock and how far along its edge; -1 where the rock behind it begins."""
    c = Cel(W + 2, 4 * EDGE + 2)
    deep, along = np.mgrid[0:EDGE, 0:W]
    for side in range(4):
        c.c[1 + side * EDGE:1 + (side + 1) * EDGE, 1:-1] = np.where(deep < 1, INK, paint(deep - 1, side, along))
    return {'rim': (c, dict(TILE))}


def ways(ramp, tones, seed):
    """A trodden way, three of each: feet keep its middle clean, and what they push aside lies in banks along its two sides."""
    out = {}
    for m in range(16):
        for v in range(3):
            deep, side = edge(m, 40 + v, 1.5, 1.6, 7)
            along = np.where((side == 0) | (side == 2), X16, Y16)
            wide = 3.4 * np.clip(noise(4, 16, 5, seed + m * 3 + v, .01) * 2.4 - 1.12, 0, 1)[side, along]  # its two sides are not alike
            bank = (deep >= 0) & (deep < wide)
            t = np.where(bank & ~move(bank, 0, 1), tones[0], np.where(bank & ~move(bank, 0, -1), tones[2], tones[1]))
            out['worn_%d%s' % (m, '_%d' % (v + 1) if v else '')] = (tile16(C(ramp, 0) + t, bank), dict(TILE, **OVER))
    return out


def coping(ramp, tone, seed0, trim=None):
    """The top of a wall that was built: flat stones along its edge, long and short, some with their back gone and some gone; behind them the core, and the dark."""
    def paint(deep, side, along):
        g = rng(seed0 + side)
        ends, x = [], 0
        while x < W - 7:
            ends.append(x); x += int(g.choice([7, 9, 10, 12, 15, 18]))
        n, which = len(ends), np.searchsorted(ends, along, 'right') - 1
        back = g.choice([4.4, 5.4, 5.4, 6.2, 7.4], n)[which]
        t = tone + g.choice([-1, 0, 0, 0], n)[which]
        t = np.where(deep < 1, np.minimum(4, t + 1 + (side in (0, 3))), np.where(deep >= back - 1, t - 1, t))
        t = np.where(np.isin(along, ends), tone - 2, t)
        core = ring(EDGE, 3, 27, seed0 + side + 9)[deep, along]
        code = np.where(deep < back, C(ramp, 0) + np.maximum(t, 0), np.where(deep < back + 3.4 * core, C(ramp, 0), -1))
        if trim:
            code = np.where((deep >= 1) & (deep < 2), np.where(core > .56, C(*trim), C(ramp, tone - 2)), code)
        gone = (g.random(n) < .08)[which] & (deep < back)
        return np.where(gone, np.where((core > .5) & (deep > .8), C(ramp, 1), C(ramp, 0)), code)
    return paint


def crust(ramp, *steps, square=1):
    """The top of rock nobody laid: its edge in the light to the north and the west, then down into the dark. The game strokes it along its line (DungeonArt), so
    it is told, not drawn: a dot a step, lit above and in the shade below. `steps`: (how far in, how much farther where it wanders, the tone lit, in the shade), the
    edge first; `square`: how many pixels it goes before it wanders, where it is broken and not worn."""
    c = Cel(len(steps) + 2, 4)
    for i, (_, _, sun, shade) in enumerate(steps):
        c.dot(1 + i, 1, C(ramp, sun)); c.dot(1 + i, 2, C(ramp, shade))
    return {'crust': (c, {'foot': [1, 3], 'steps': [[far, more] for far, more, _, _ in steps], 'square': square})}


def walls(b, dark):
    """A wall's band, and the same turned from the light; `dark`: the ink of the rock it was cut in, before the game lays that rock itself, and its line's."""
    low, ink = Band(b.h), Cel(4, 3)
    low.c = shift(b.c, -1)
    ink.dot(1, 1, dark); ink.dot(2, 1, INK)
    return {'wall': strip(b), 'wall_low': strip(low), 'dark': (ink, dict(TILE))}


def brow(line, *layers):
    """What hangs over the top of a wall's face, 8 px of it at most, down to `line` (a row of the band's width): (matter, tone, down to how far past the line)."""
    b = Band(8)
    for ramp, tone, past in reversed(layers):
        b.fill(b.yy <= line[:8] + past, ramp, tone)
    return b


def framed(cel):
    """One empty pixel all round."""
    for a in (cel.c, cel.glow):
        a[[0, -1]] = -1; a[:, [0, -1]] = -1
    return cel


# ---- the garrison's crypt

def ends(stones, ramp, seed):
    """A built wall's two ends, 14 px of them: long and short stones, turn about. `stones`: (how high, how deep, tone) from the top down, `HIGH` px in all."""
    out = {}
    for right in (False, True):
        c, y = Cel(16, HIGH + 2), 1
        for i, (high, deep, t) in enumerate(stones):
            x0, x1 = (1.4, 1.4 + deep) if not right else (14.6 - deep, 14.6)
            c.rect(int(x0), y, int(x1), y + high - 1, C(ramp, 0))
            stone(c, [(x0, y + .2), (x1, y + .2), (x1, y + high - 1.4), (x0, y + high - 1.4)], ramp, t - right, seed + i, turn=.3)
            y += high
        assert y == HIGH + 1
        out['end_right' if right else 'end_left'] = (framed(c), dict(TILE))
    return out


def crypt_rock():
    """The garrison's own walling, four hundred years on: its courses have sunk, the roof's water has found its way through them, and so have the roots."""
    b = Band(HIGH)
    b.fill(b.yy >= 0, S, 0)
    courses(b, (5 + UP, 12.6 + UP, 20 + UP, 27.2 + UP), ((4, 18, 37, 49, 66, 84, 97, 115), (10, 29, 43, 58, 78, 90, 108, 121), (1, 21, 35, 55, 70, 87, 102, 113)), S, 21, (3, 3, 2, 3, 2, 3, 3),
            through=((58, 78, 1, 3), (115, 132, 0, 2)))
    courses(b, (12, 18, 24), ((8, 23, 40, 57, 71, 88, 104, 120), (1, 15, 31, 48, 65, 79, 96, 112)), S, 2130, (2, 3, 2, 3, 2, 2, 3), sag=.7)
    for i in range(8):  # over them, the little arches a mason was proud of; two have lost their stone
        for ((px, _),) in b.each((i * 16 + 8, 0)):
            r = np.hypot(b.xx - px, (b.yy - 12) * 1.05)
            hole, ring_ = (r < 4.6) & (b.yy < 13), (r >= 4.6) & (r < 7.2) & (b.yy < 13)
            b.fill((np.abs(b.xx - px) <= 8) & (b.yy > 3) & (b.yy < 14), S, 1)
            b.fill(ring_, S, np.where(b.xx < px - 1, 3, 2)); b.fill(ring_ & (r > 6.3) & (b.yy < 10), S, 4 if i % 3 else 3)
            b.fill(hole, 'ink', 0); b.fill(hole & (b.yy > 9) & (b.xx > px + 1), S, 1)
            b.rect(int(px) + 6, 11, int(px) + 9, 14, C(S, 2)); b.rect(int(px) + 6, 11, int(px) + 8, 11, C(S, 4)); b.rect(int(px) + 6, 15, int(px) + 9, 15, C(S, 0))
            if i in (2, 5):
                b.fill(ring_ & (b.xx > px - (i == 5) * 3) & (b.xx < px + 4), S, 0)
    for y, x0, n in ((8, 69, 9), (10, 70, 6), (15, 93, 10), (17, 93, 7)):  # names, on two of them
        for i in range(n):
            if (i * 5 + y) % 7 not in (2, 5):
                for ((px, py),) in b.each((x0 + i, y + UP)):
                    b.dot(px, py, C(S, 1))
    for y in (0, UP):  # the string course, under the roof and half way up a wall that goes higher; then the footing
        for i, (x0, x1) in enumerate(((0, 24), (24, 45), (45, 71), (71, 96), (96, 128)) if y else ((0, 17), (17, 43), (43, 60), (60, 88), (88, 109), (109, 128))):
            stone(b, [(x0 + .8, y - 1), (x1 - .8, y - 1), (x1 - 1, y + 3.6), (x0 + 1, y + 3.6)], S, (3, 2, 3, 3, 2, 3)[i], 2150 + i + y, chip=.8)
        b.shade((b.yy >= y + 4) & (b.yy < y + 5.6 + 1.6 * b.whole(np.repeat(ring(1, 1, 15, 22 + y), HIGH, 0))), -1)
    for i, (x0, x1) in enumerate(((8, 30), (30, 52), (52, 74), (74, 99), (99, 120), (120, 136))):
        stone(b, [(x0 + .8, 27.6 + UP + i % 2), (x1 - .8, 27.6 + UP + i % 2), (x1 - .6, 33 + UP), (x0 + .6, 33 + UP)], S, (2, 1, 2, 2, 1, 2)[i], 2170 + i, chip=.7)
    for q in b.each((37, 21 + UP), (42, 20.4 + UP), (53, 21 + UP), (54, 25 + UP), (51, 27.4 + UP), (38, 27 + UP)):  # one stone has come out
        m = poly(b.h, b.w, q)
        b.fill(m, 'ink', 0); b.fill(m & ~move(m, 0, -1), S, 1); b.fill(m & ~move(m, -1, 0), S, 1)
    for q in (((12, 13), (14, 17), (12, 20)), ((62, 14), (66, 18), (65, 22), (69, 27)), ((106, 5), (104, 9), (107, 12)), ((44, -8), (47, -4), (45, 0), (48, 3))):
        cleft(b, [(x, y + UP) for x, y in q], S, 3)
    for x, y, wide in ((40, 14, 3.4), (102, 4 + UP, 2.6), (79, 4 + UP, 1.6)):
        seep(b, x, y, HIGH - 1, wide, x)
    for q in (((30, -9), (31, -3), (30, 3), (32, 8), (30, 13), (33, 18), (32, 23)), ((32, 8), (36, 12), (37, 17)), ((47, 23), (45, 27), (47, 31)), ((89, 3), (87, 9), (90, 14))):
        root(b, [(x, y + UP) for x, y in q])
    for x, y, n in ((34, 27, 10), (98, 27, 8), (57, 28, 5), (22, 20, 4), (120, 28, 4), (76, 0, 9), (12, -12, 4), (54, 0, 5)):
        moss(b, x, y + UP, n)
    out = {**walls(b, C('mould', 0)), **ends(((8, 9, 3), (7, 6, 2), (9, 10, 3), (9, 9, 3), (6, 6, 2), (8, 10, 3), (9, 7, 2)), S, 2190), **rim(coping(S, 2, 2200))}

    # what has come down, and what the damp has done with it
    f = Band(24)
    f.fill((f.yy >= 8) & (f.yy < 9.2 + 1.3 * f.whole(np.repeat(ring(1, 1, 21, 23), 24, 0))), S, 0)
    drift(f, 30, 66, 3.4, 4.5, 'cinders', (2, 1, 0), 24); drift(f, 92, 116, 2, 3, 'cinders', (2, 1, 0), 25)
    pool(f, 104, 13, 8, 2.6, 2, rim=(S, 0))
    rubble(f, ((37, 11, 7, 5, 2), (45, 12, 10, 8, 3), (53, 12, 6, 5, 2), (59, 14, 4, 3, 3), (49, 16, 5, 3, 2), (9, 11, 5, 4, 2), (14, 12, 3, 2, 3), (79, 11, 6, 5, 3), (84, 13, 4, 3, 2), (121, 11, 7, 4, 2)), S, 26)
    for x, y, n in ((40, 5, 5), (74, 9, 5), (122, 8, 4)):
        moss(f, x, y, n)
    out['foot'] = strip(f)

    # the flags
    b = Band(W)
    b.fill(b.yy >= 0, S, 1)
    g = rng(27)
    rows = []
    for _ in range(8):
        x, row = int(g.integers(0, 12)), []
        end = x + W
        while x < end - 9:
            row.append(x); x += int(g.choice([13, 16, 18, 21, 24, 27]))
        rows.append(row if end - row[-1] > 9 or len(row) < 2 else row[:-1])
    courses(b, (0, 15, 31, 49, 63, 82, 97, 112, 128), rows, S, 28, (2,), sag=1.2, calm=True, chip=.6)
    out.update(floors(b))
    out.update(ways(S, (1, 1, 1), 31))
    return out


# ---- rock nobody laid

def broken(b, blocks, ramp, tone, seed, planes=(9, 6), squash=1.3, lean=.3):
    """Rock as it breaks: blocks (`blocks`: their middles) between deep seams, each cut in a few flat planes; those that look up and to the left take the light."""
    g, h = rng(seed), b.h - 2 * b.my
    y, x = np.mgrid[0:h, 0:W].astype(float)

    def near(px, py, to):
        dx, dy = (px[..., None] - to[:, 0] + W / 2) % W - W / 2, py[..., None] - to[:, 1]
        dy = (dy + h / 2) % h - h / 2 if b.my else dy
        k = np.argmin(np.hypot(dx + dy * lean, dy * squash), -1)[..., None]
        return k[..., 0], np.take_along_axis(dx, k, -1)[..., 0], np.take_along_axis(dy, k, -1)[..., 0]
    nx, ny = round(W / planes[0]), round(h / planes[1])
    p = np.array([((i + .5 * (j % 2) + g.uniform(-.38, .38)) * W / nx, (j + .5 + g.uniform(-.38, .38)) * h / ny) for j in range(ny) for i in range(nx)])
    block, ox, oy = near(p[:, 0], p[:, 1], np.array(blocks, float))
    turned = ox / planes[0] + oy / planes[1] * 1.2 + g.uniform(-.5, .5, len(p))
    mine, _, _ = near(x, y, p)
    whose = block[mine]
    t = tone + (turned < -.45).astype(int)[mine] - (turned > .5).astype(int)[mine]
    up = np.vstack([whose[-1:] if b.my else whose[:1], whose[:-1]])
    low = np.vstack([whose[1:], whose[:1] if b.my else whose[-1:]])
    t = np.where((whose != up) | (whose != np.roll(whose, 1, 1)), t + 1, t)
    t = np.where((whose != low) | (whose != np.roll(whose, -1, 1)), 0, t)
    b.fill(np.ones(b.c.shape, bool), ramp, b.whole(np.maximum(t, 0)))
    tidy_band(b, 2)


def tidy_band(b, times):
    """No pixel alone, across the band's ends too."""
    cut = (slice(b.my, b.h - b.my), slice(M, M + W))
    for _ in range(times):
        b.c = b.whole(tidy(b.c, b.a)[cut])


def rows(g, *courses_):
    """The middles of blocks: (y, how many round the band, first x)."""
    return [((x0 + i * W / n + g.uniform(-4, 4)) % W, y + g.uniform(-1.3, 1.3)) for y, n, x0 in courses_ for i in range(n)]


def line_of(seed, n, low, high, h=24):
    """A wandering line round a band, between `low` and `high`, as a row of the band's width."""
    return np.pad(low + (high - low) * ring(1, 1, n, seed)[0], M, 'wrap')[None, :].repeat(h, 0)


# ---- the sea cave

CRUST = [["..pq.....", ".pkqpq...", ".qqrqkpq.", "..rpkqqr.", "...qr.r.."], [".pq..", "pkqpq", "qqrkr", ".r.r."], ["pq.", "kqr"], ["pqpq", "qrkr"]]


def sea_rock():
    """Beds of rock the sea has cut under. Twice a day the tide stands half way up them, and it has left what it leaves."""
    b, g = Band(HIGH), rng(11)
    broken(b, rows(g, (3, 5, 9), (10, 4, 26), (18, 5, 3), (26, 4, 6), (34, 5, 22), (42, 4, 0), (50, 5, 12)), 'reef', 2, 12, (12, 5), 2.1, .5)
    tide = line_of(13, 7, 14, 19, HIGH) + UP
    wet = b.yy > tide
    t = b.c % 8
    lip = (t > np.vstack([t[:1], t[:-1]])) & (b.yy > 2)
    b.shade(wet & ~lip, -1)
    film = wet & (b.whole(ring(HIGH, 9, 11, 14)) > .56) & (t > 0) & ~lip
    b.fill(film, 'fen', np.clip(t - 1, 0, 2))
    shine = b.whole(ring(HIGH, 14, 26, 15))
    b.fill(lip & wet & (shine > .5), 'reef', 4)  # the light runs along every wet edge
    b.shade(lip & (shine > .74), 1)
    key = {'p': C('tar', 4), 'q': C('tar', 3), 'r': C('tar', 1), 'k': C('reef', 0)}
    for x, y, k in ((7, 15, 1), (12, 17, 3), (30, 13, 0), (39, 16, 2), (58, 17, 1), (64, 19, 2), (85, 14, 0), (94, 17, 3), (99, 16, 2), (118, 16, 1), (124, 18, 2)):
        for ((px, py),) in b.each((x, y + UP)):
            b.map(px, py, CRUST[k], key)
    for x, y0, n in ((21, 9, 6), (22, 17, 8), (22, 27, 7), (76, 13, 5), (77, 21, 9), (110, 5, 7), (111, 29, 6), (110, 36, 7), (47, 3, 5), (48, 28, 5)):  # and here it drips
        for ((px, py),) in b.each((x, y0)):
            for j in range(n):
                b.dot(px, py + j, C('reef', 4 if j % 5 < 2 else 3)); b.dot(px + 1, py + j, C('reef', 1))
    over = line_of(16, 9, .6, 4.4, 8)
    out = {**walls(b, C('abyss', 0)), 'lip': strip(brow(over, ('reef', np.where((np.arange(8)[:, None] < 1) & (over > 1.6), 3, 2), 0), ('reef', 0, 1.6)))}
    out.update(crust('reef', (1, 0, 4, 3), (2, 1.6, 3, 2), (4, 3, 2, 2), (6.4, 3, 1, 1)))

    f = Band(24)
    bank = line_of(18, 9, 3.4, 9.6)
    f.fill((f.yy >= 8) & (f.yy < 10.4), 'reef', 0)
    f.fill((f.yy >= bank) & (f.yy < 11 + line_of(19, 13, -1, 1.6)), 'silt', np.where(f.yy < bank + 1, 4, 3))
    low = np.argsort(bank[0, M:M + W])[::-1]
    x1 = int(low[0]); x2 = int(next(x for x in low if 30 < abs(x - x1) < 98))
    pool(f, x1, 12, 9, 3.2, 3, 'reef', 1, ('silt', 2)); pool(f, x2, 11.6, 6, 2.4, 8, 'reef', 1, ('silt', 2))
    rubble(f, ((x1 - 10, 11, 7, 5, 2), (x1 + 10, 12, 5, 4, 2), (x2 + 8, 11, 8, 6, 2), (x2 + 14, 12, 4, 3, 3), (x2 - 8, 13, 4, 3, 2), (x1 + 34, 11, 5, 4, 2)), 'reef', 20)
    out['foot'] = strip(f)

    b = Band(W)
    b.fill(b.yy >= 0, 'silt', 3)
    y, x = np.mgrid[0:W, 0:W]
    wave = (y + 3.4 * np.sin(x * np.pi / 32) + 1.6 * np.sin(x * np.pi / 16 + 1) + 7 * ring(W, 4, 4, 43)) % 8
    here = (ring(W, 5, 5, 41) > .57) & (ring(W, 16, 11, 44) > .4)
    b.shade(b.whole(here & (wave < 1)), -1); b.shade(b.whole(here & (wave >= 1) & (wave < 2) & (ring(W, 16, 11, 47) > .55)), 1)
    tidy_band(b, 3)
    for x, y, w in ((19, 27, 4), (24, 29, 3), (88, 13, 4), (61, 70, 4), (66, 72, 3), (110, 98, 4), (35, 109, 4), (9, 84, 3), (100, 47, 4)):
        pebble(b, x, y, w, 'silt', 2)
    out.update(floors(b))
    out.update(trodden('silt', 3, 49))
    return out


# ---- the mine

def mine_rock():
    """Rock cut by hand, and what they followed through it: a seam of black iron, at the height of a man's chest, that jumps where the rock has slipped."""
    b, g = Band(HIGH), rng(61)
    broken(b, rows(g, (3, 5, 18), (11, 6, 5), (19, 5, 12), (27, 5, 4), (35, 6, 15), (44, 5, 2), (52, 6, 9)), 'pit', 3, 62, (9, 6), 1.25, .45)
    b.shade(b.yy > line_of(63, 9, 23, 28, HIGH) + UP, -1)
    slip = 4.4 * ((b.xx - M) % W > 42) * ((b.xx - M) % W < 97)
    s = Band(HIGH)
    broken(s, rows(g, (6, 11, 3), (13, 12, 8), (20, 11, 0), (27, 12, 5), (34, 11, 2), (41, 12, 7), (48, 11, 4)), 'blackiron', 2, 65, (5, 4), 1.3, .45)

    def seam(mid, thick):
        """A seam round the line `mid`: its shadowed top, its bright one, and the rock's own edge over it."""
        m = np.abs(b.yy - mid) < thick
        b.c = np.where(m, s.c, b.c)
        b.fill(m & ~move(m, 0, 1), 'blackiron', 0); b.fill(move(m, 0, 1) & ~m, 'pit', 0)
        return m
    mid = UP + 13 + 2.4 * np.sin((b.xx - M) * np.pi / 64 + .6) + slip
    low = seam(mid, line_of(64, 13, 1.8, 4.6, HIGH))
    seam(8 + 2 * np.sin((b.xx - M) * np.pi / 64 + 2) + slip, line_of(77, 11, -1.6, 2.8, HIGH))
    for x, n in ((9, 6), (10, 3), (31, 8), (32, 4), (62, 7), (88, 5), (89, 9), (90, 3), (117, 6)):  # it rusts, and runs
        for ((px, _),) in b.each((x, 0)):
            y0 = int(np.nonzero(low[:, int(px)])[0].max()) + 1 if 0 <= px < b.w else 0
            for j in range(n):
                b.dot(px, y0 + j, C('rust', 2 if j < n * .5 else 1))
    for x, dy, bright in ((16, -1, 1), (37, 1, 0), (55, 0, 1), (73, 1, 0), (93, -1, 1), (108, 0, 0), (123, 1, 1)):  # what one follows it for
        for ((px, _),) in b.each((x, 0)):
            if 0 <= px < b.w - 1:
                py = int(mid[0, int(px)] + dy)
                b.dot(px, py, C('blue', 3)); b.dot(px + 1, py, C('blue', 1)); b.dot(px, py + 1, C('blue', 1)); b.dot(px - 1, py, C('blue', 2))
                if bright:
                    b.glow[py, int(px)] = C('blue', 3)
    for x, y, n in ((26, 5, 3), (80, 5, 2), (103, 23, 3), (46, 25, 2), (8, -14, 3), (58, -9, 3), (92, -16, 2), (118, -6, 3)):  # the pick, always from the same side
        for ((px, py),) in b.each((x, y + UP)):
            for i in range(n):
                for j in range(3):
                    b.dot(px + i * 3 - j, py + j + i % 2, C('pit', 4)); b.dot(px + i * 3 - j + 1, py + j + i % 2, C('pit', 1))
    seep(b, 69, 12, HIGH - 1, 2.4, 4); seep(b, 113, 19 + UP, HIGH - 1, 1.8, 2)
    over = line_of(66, 16, 1, 3.6, 8)
    out = {**walls(b, C('lode', 0)), 'lip': strip(brow(over, ('pit', np.where((np.arange(8)[:, None] < 1) & (over > 1.8), 4, 3), 0), ('pit', 1, 1.4)))}
    out.update(crust('pit', (1, 0, 4, 3), (2, 2.4, 3, 2), (4.4, 3.4, 1, 1), square=4))

    f = Band(24)
    f.fill((f.yy >= 8) & (f.yy < 9 + line_of(68, 17, 0, 2.4)), 'pit', 0)
    for x0, x1, high, low, k in ((4, 40, 4.4, 3.4, 69), (46, 66, 2, 2, 70), (74, 112, 5, 4, 71)):
        drift(f, x0, x1, high, low, 'pit', (4, 3, 2), k)
    pool(f, 121, 12, 7, 2.6, 5, rim=('rust', 1))
    rubble(f, ((12, 10, 7, 6, 3), (19, 12, 9, 7, 3), (27, 11, 5, 4, 2), (33, 13, 4, 3, 3), (82, 9, 6, 5, 3), (88, 12, 10, 8, 3), (97, 11, 7, 6, 2), (103, 13, 4, 3, 3), (57, 11, 5, 4, 3), (69, 11, 4, 3, 2)), 'pit', 72)
    rubble(f, ((23, 14, 4, 3, 2), (93, 14, 5, 4, 2), (52, 12, 4, 3, 2), (108, 12, 3, 3, 3)), 'blackiron', 73)
    out['foot'] = strip(f)

    b = Band(W)
    ground(b, 'tread', 3, 74)
    spoil(b, ((14, 22, 8, 2), (54, 9, 5, 1), (92, 31, 9, 3), (30, 63, 6, 0), (75, 74, 7, 2), (113, 90, 5, 1), (49, 109, 8, 1), (9, 101, 4, 1), (103, 57, 4, 0)), 'pit', 3, 75)
    out.update(floors(b))
    out.update(ways('pit', (4, 3, 2), 76))
    return out


# ---- the ice cave

def fall(b, x, w, n, seed, dark=0):
    """A fall of ice, `w` px wide where it leaves the rock: round, clear at the heart; it ends in a point unless it has reached the ground."""
    g = rng(seed)
    y0, y1 = g.uniform(3, 9), g.uniform(.45, .8) * n
    for ((px, _),) in b.each((x + w / 2, 0)):
        slim = np.clip((n - b.yy) / min(n * .6, 19), 0, 1) ** .8 if n < b.h else 1 + .5 * np.clip((b.yy - b.h + 7) / 7, 0, 1) + .16 * np.sin(b.yy / 6.3 + seed)
        half = w / 2 * slim
        u = (b.xx - px - .7 * np.sin(b.yy / 5 + seed)) / np.maximum(half, .4)
        m = (np.abs(u) <= 1) & (b.yy < n) & b.a
        b.fill(move(m, 1, 0) & ~m, 'glacier', 0)
        b.fill(m, 'glacier', np.select([u < -.5, u < .15, u < .7], [4 - dark, 3 - dark, 2 - dark], 1))
        if w > 6:
            b.fill(m & (np.abs(u - .1) < .3) & (b.yy > n * .3) & (b.yy < n * .84), 'glacier', 1)
        if not dark:
            b.fill(m & (np.abs(u + .45) * half < .55) & (((b.yy > y0) & (b.yy < y1)) | ((b.yy > y1 + 3) & (b.yy < y1 + 6))), 'glacier', 5)


def ice_rock():
    """Water that came down the stone, and stopped. In places one sees the stone; in places, how deep the ice goes."""
    b, g = Band(HIGH), rng(81)
    broken(b, rows(g, (3, 5, 20), (11, 6, 7), (19, 5, 28), (27, 5, 4), (36, 6, 15), (45, 5, 2), (53, 6, 9)), 'slate', 1, 82, (9, 6), 1.3, .3)
    for i, (x, w, n) in enumerate(((0, 7, 38), (15, 6, 44), (34, 7, 41), (46, 5, 35), (59, 8, 47), (75, 6, 39), (89, 7, 44), (103, 5, 34), (117, 6, 46))):
        fall(b, x, w, n, 830 + i, 1)
    for i, (x, w, n) in enumerate(((5, 10, 56), (18, 5, 48), (25, 11, 56), (39, 6, 45), (52, 4, 38), (54, 6, 51), (65, 12, 56), (81, 5, 43), (84, 7, 51), (94, 9, 56), (109, 4, 37), (112, 7, 49), (122, 5, 41))):
        fall(b, x, w, n, 850 + i)
    over = line_of(86, 17, 1.4, 5.4, 8)
    out = {**walls(b, C('floe', 0)), 'lip': strip(brow(over, ('glacier', np.where(np.arange(8)[:, None] < over - 1.2, 5, 4), 0), ('glacier', 1, 1)))}
    out.update(crust('glacier', (2, 1.6, 5, 5), (3.4, 2.6, 4, 3), (5, 3, 2, 2), (7, 3, 1, 1)))

    f = Band(24)
    f.fill((f.yy >= 7) & (f.yy < 10), 'glacier', 1)
    bank = line_of(88, 9, 2.6, 8.6)
    hem = 11.4 + line_of(89, 11, -1.6, 2.6)
    f.fill((f.yy >= bank) & (f.yy < hem), 'glacier', np.where(f.yy < bank + 1.6, 5, 4)); f.fill((f.yy >= hem) & (f.yy < hem + 1), 'glacier', 2)
    rubble(f, ((47, 13, 7, 6, 3), (53, 15, 4, 3, 4), (106, 12, 8, 7, 3), (113, 14, 5, 4, 3), (20, 14, 4, 4, 4)), 'glacier', 90)
    out['foot'] = strip(f)

    b = Band(W)
    y, x = np.mgrid[0:W, 0:W]
    blown = .7 * ring(W, 12, 4, 91) + .3 * ring(W, 25, 9, 92)  # snow the draught has drawn out over the bare ice, all one way
    b.fill(b.yy >= 0, 'glacier', np.where(b.whole(blown[y, (x + np.round(15 * np.sin(y * np.pi / 64)).astype(int)) % W]) > .5, 4, 3))
    tidy_band(b, 3)
    out.update(floors(b))
    out.update(trodden('glacier', 4, 97))
    return out


# ---- the kings' vault

KING = """
....a.a.a....
....aabbc....
....kkkkk....
....abbbc....
....abbbc....
.....abc.....
...aabccbcc..
..aabbbbbbcc.
.aabcbbbbcbcd
.abbcabbccbcd
.abbbcYycbccd
.abbccYgccccd
.ab.bggggb.cd
.abbbkWwkbccd
.abbbkWwkbccd
.aabbkWwkbccd
..abbkWwkbcd.
..abbkWwkbcd.
..abbkWwkbcd.
..aabkWwkbcd.
...ddkkkkdd..""".split()
GLYPHS = [['#.', '##'], ['##', '.#'], ['#', '#'], ['##', '#.'], ['.#', '##'], ['##', '##']]


HONOURS = [  # over each panel, what its king was thanked for: his crown, his scales, his harvest, his ship
    """
....a..a..a....
....Y..Y..Y....
...yYy.Y.yYy...
...YYYyYyYYy...
...yYYYYYYyg...
...gggggggggg..
...yYyyYyyYyg..""".split(),
    """
.......Y.......
.yYYYYYYYYYyg..
.y.....Y.....g.
y.g....y....y.g
yYYYg..y...yYYg
.ygg...y....yg.
......yYyg.....""".split(),
    """
...Y...Y...Y...
..yYy.yYy.yYy..
..yYg.yYg.yYg..
...yg..Y..yg...
....yYyYyYg....
.....yYYYg.....
....yYg.yYg....""".split(),
    """
.......Y.......
....YYYYYg.....
....yYYYYYg....
.....yYYYYg....
.g.....y.....g.
..yYYYYYYYYYg..
...gyyyyyyyg...""".split()]


def vault_rock():
    """The kings had this one built to last: dressed slabs, flat pilasters on the even cells, and in the odd ones what they wished remembered. Two of them have not been.
    Where the roof goes up, a second storey: each pilaster has its capital, and between them each king has what he was thanked for."""
    b = Band(HIGH)
    R, G = 'regal', 'oldgold'
    b.fill(b.yy >= 0, R, 0)
    for i, (x0, x1, y0, y1, t) in enumerate(((44, 67, 5, 26, 3), (108, 124, 5, 15, 3), (124, 131, 5, 15, 2), (108, 117, 15, 26, 2), (117, 131, 15, 26, 3), (12, 35, 5, 26, 3), (76, 99, 5, 26, 3))):
        stone(b, [(x0 + .6, y0 + .6 + UP), (x1 + .4, y0 + .6 + UP), (x1 + .4, y1 - .6 + UP), (x0 + .6, y1 - .6 + UP)], R, t, 1000 + i, turn=.5, chip=.4)
    key = {'a': C(R, 4), 'b': C(R, 3), 'c': C(R, 2), 'd': C(R, 0), 'k': C(R, 0), 'W': C(R, 5), 'w': C(R, 3), 'Y': C(G, 4), 'y': C(G, 3), 'g': C(G, 2)}
    for x, whole in ((15, True), (79, False)):  # a king in his niche, and one that has come down
        for ((px, py),) in b.each((x, 6 + UP)):
            b.rect(px, py, px + 17, py + 19, C(R, 1)); b.rect(px, py, px + 17, py, C(R, 0)); b.rect(px, py, px, py + 19, C(R, 0)); b.rect(px + 17, py + 1, px + 17, py + 19, C(R, 4)); b.rect(px + 1, py + 19, px + 17, py + 19, C(R, 4))
            b.map(px + 2, py, KING if whole else [''.join('.' if j < 8 + (i - 4) * .5 + (i % 3 == 1) else ch for i, ch in enumerate(row)) for j, row in enumerate(KING)], key)
            if not whole:
                for i in range(13):  # the break, and the light on it
                    j = int(np.ceil(8 + (i - 4) * .5 + (i % 3 == 1)))
                    if KING[j][i] != '.':
                        b.dot(px + 2 + i, py + j, C(R, 4 if i < 7 else 3))
    n = 0
    for y in (9, 12, 15, 18, 21):  # his deeds: nobody has read them in a long while
        x = 48
        while x < 64:
            for ((px, py),) in b.each((x, y + UP)):
                if (x * 3 + y * 5) % 11 not in (0, 4) and x + y * 1.1 < 78:
                    b.map(px, py, GLYPHS[n % 6], {'#': C(G, 1) if x + y < 64 else C(R, 1)})
            x += len(GLYPHS[n % 6][0]) + 1 + (n % 5 == 2); n += 1
    for q, t in (([(63, 6), (59, 11), (61, 16), (55, 21), (56, 26)], 3), ([(26, 6), (29, 9), (28, 12)], 1), ([(111, 6), (114, 10), (113, 14)], 3)):
        cleft(b, [(x, y + UP) for x, y in q], R, t)
    for q in b.each((117.6, 15.6 + UP), (125, 15.6 + UP), (122, 18 + UP), (123, 21 + UP), (119, 20 + UP)):  # a corner gone
        m = poly(b.h, b.w, q); b.fill(m, R, 0); b.fill(m & ~move(m, 0, -1), R, 4); b.fill(m & ~move(m, -1, 0), R, 2)
    # the second storey: a round arch from one pilaster to the next, and the honour it keeps
    for i, x in enumerate((24.5, 56.5, 88.5, 120.5)):
        for ((px, _),) in b.each((x, 0)):
            here = (np.abs(b.xx - px) <= 11) & (b.yy >= 5) & (b.yy < UP)
            r = np.hypot(b.xx - px, (b.yy - 23.5) * .69)
            b.fill(here, R, 2); b.fill(here & (b.yy < 7), R, 1)
            band = here & (r >= 9.4) & (r < 11.7)
            b.fill(band, R, np.where(b.xx + b.yy * .4 < px + 8, 4, 3)); b.fill(band & (r < 10.3), R, 2)
            for k in np.linspace(-1.25, 1.25, 7):  # its stones
                b.fill(band & (np.abs(np.arctan2(b.xx - px, 23.5 - b.yy) - k) < .045), R, 1)
            field = here & (r < 9.4)
            b.fill(field, R, 1); b.fill(field & ((r > 8.4) & (b.xx < px)), R, 0)
            b.map(int(px) - 7, 14, HONOURS[i], {'a': C(G, 5), 'Y': C(G, 4), 'y': C(G, 3), 'g': C(G, 1)})
    for ((px, py),) in b.each((56.5, 14)):  # one has been prised off: its shape is left, paler, and the holes of its pins
        m = (np.abs(b.xx - px) < 7) & (b.yy >= 14) & (b.yy < 21) & ((b.c // 8) == C(G, 0) // 8)
        b.fill(m, R, 2)
        for dx, dy in ((-5, 1), (4, 1), (0, 6)):
            b.dot(px + dx, py + dy, C(R, 0))
    for x in (3, 35, 67, 99):
        for ((px, _),) in b.each((x, 0)):
            for i, t in enumerate((0, 4, 3, 3, 1, 4, 3, 1, 3, 2, 0)):
                b.rect(px + i, 7 + UP, px + i, 25 + UP, C(R, t)); b.rect(px + i, 12, px + i, UP - 1, C(R, t))
            b.rect(px, 5 + UP, px + 10, 6 + UP, C(R, 3)); b.rect(px, 5 + UP, px + 9, 5 + UP, C(R, 4)); b.rect(px, 7 + UP, px + 10, 7 + UP, C(R, 1)); b.rect(px, 24 + UP, px + 10, 25 + UP, C(R, 3)); b.rect(px, 24 + UP, px + 8, 24 + UP, C(R, 4))
            # its capital: two leaves that turn over, and the slab they carry
            b.map(px - 1, 6, ['abbbbbbbbbbbc', 'dccccccccccck', '.abbckabbckk.', '.kabckabckk..', '..kabbbbcck..', '..kddddddkk..'], {'a': C(R, 5), 'b': C(R, 4), 'c': C(R, 2), 'd': C(R, 1), 'k': C(R, 0)})
    for q in b.each((67, 12 + UP), (72, 13 + UP), (74, 17 + UP), (70, 20 + UP), (67, 19 + UP)):  # one has been struck
        m = poly(b.h, b.w, q); b.fill(m, R, 1); b.fill(m & ~move(m, 0, -1), R, 3); b.fill(m & ~move(m, 0, 1), R, 0)
    cleft(b, [(102, 11), (105, 15), (103, 19), (106, 23)], R, 3)
    wear, wear2 = b.whole(ring(HIGH, 1, 23, 101)), b.whole(ring(HIGH, 1, 19, 102))
    for y0 in (0, UP):  # the cornice, under the roof and between the two storeys
        for y, t in enumerate((4, 3, 3, 2, 1, 0)):
            b.rect(0, y0 + y, b.w - 1, y0 + y, C(R, t))
        b.fill((b.yy == y0 + 2) & ((wear if y0 else wear2) > .34), G, np.where((wear if y0 else wear2) > .7, 3, 2)); b.fill((b.yy == y0 + 1) & (wear > .7), R, 4)
    for y, t in zip(range(26, 32), (4, 3, 1, 3, 2, 1)):  # the plinth
        b.rect(0, y + UP, b.w - 1, y + UP, C(R, t))
    b.fill((b.yy == 28 + UP) & (wear2 > .45), G, np.where(wear2 > .72, 2, 1))
    for x, y0, y1 in ((20, 0, 4), (58, 0, 4), (91, 0, 4), (120, 0, 4), (10, 26, 31), (46, 26, 31), (71, 26, 31), (102, 26, 31), (44, -24, -20), (77, -24, -20), (107, -24, -20)):
        for ((px, _),) in b.each((x, 0)):
            b.rect(int(px), y0 + UP, int(px), y1 + UP, C(R, 0)); b.rect(int(px) + 1, y0 + UP, int(px) + 1, y0 + UP, C(R, 5))
    for x, y in ((33, 0), (76, 0), (108, 0), (28, 26), (84, 26), (118, 26), (14, -24), (90, -24)):  # and what has been knocked off them
        for ((px, py),) in b.each((x, y + UP)):
            b.map(px, py, ['kkkk.', '.kkd.', '..d..'], {'k': C(R, 1), 'd': C(R, 2)})
    out = {**walls(b, C('marble', 0)), **rim(coping(R, 3, 1040, trim=(G, 1)))}
    for right in (False, True):  # its ends: half a pilaster turned to the room
        c = Cel(16, HIGH + 2)
        for i, t in enumerate((None, 4, 3, 3, 1, 4, 3, 1, 3, 2, 0) if not right else (0, 2, 3, 3, 1, 2, 3, 1, 3, 2, None)):
            c.rect(1 + i + 4 * right, 1, 1 + i + 4 * right, HIGH, INK if t is None else C(R, t))
        for y, t in ((1, 4), (2, 3), (3, 2), (UP + 1, 4), (UP + 2, 3), (UP + 6, 3), (UP + 7, 2), (UP + 25, 3), (UP + 26, 2), (UP + 28, 3), (UP + 32, 1)):
            c.rect(6 if right else 2, y, 14 if right else 11, y, C(R, t - right))
        out['end_right' if right else 'end_left'] = (framed(c), dict(TILE))

    f = Band(24)
    f.fill((f.yy >= 8) & (f.yy < 9), R, 0)
    for x0, x1, high, low, k in ((2, 34, 1.4, 2, 103), (50, 74, 1.2, 1.6, 104), (74, 106, 2.4, 3, 105), (112, 126, 1, 1.4, 106)):
        drift(f, x0, x1, high, low, 'ash', (2, 1, 1), k)
    rubble(f, ((80, 10, 5, 4, 3), (86, 12, 9, 7, 3), (94, 11, 6, 5, 2), (91, 14, 4, 3, 3), (120, 11, 5, 4, 3), (125, 12, 3, 2, 3), (38, 11, 4, 3, 3)), R, 107)
    out['foot'] = strip(f)

    b, g = Band(W), rng(108)
    b.fill(b.yy >= 0, R, 1)
    joints = []
    for _ in range(6):
        x, row = int(g.integers(0, 20)), []
        end = x + W
        while x < end - 15:
            row.append(x); x += int(g.choice([22, 26, 30, 34, 39]))
        joints.append(row)
    courses(b, (0, 21, 43, 64, 86, 107, 128), joints, R, 109, (3,), sag=.5, calm=True, chip=.25)
    gone = b.c == C(R, 1)  # a corner that has gone is a shallow place, not a hole: only the joint is deep
    for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
        gone = gone & move(gone, dx, dy)
    b.fill(grow(gone), R, 2)
    out.update(floors(b))
    out.update(ways('ash', (2, 1, 1), 110))
    return out


def trodden(ramp, tone, seed):
    """A way beaten flat, three of each: what wind and water had drawn is gone from it, and here and there a foot has left its mark."""
    out = {}
    for m in range(16):
        for v in range(3):
            deep, _ = edge(m, 40 + v, 3, 2.6, 6)
            g, code = rng(seed + m * 3 + v), np.full((16, 16), C(ramp, tone))
            upright = m & 5 and not m & 10
            for k in range(2 - v):  # the right foot, the left foot
                a, b = (5, 9)[k] + int(g.integers(0, 2)), (2, 10)[k ^ (m % 2)] + int(g.integers(0, 3))
                x, y, w, h = (a, b, 2, 3) if upright else (b, a, 3, 2)
                code[y:y + h, x:x + w] = C(ramp, tone - 1); code[y + h, x:x + w] = C(ramp, tone + 1)
            out['worn_%d%s' % (m, '_%d' % (v + 1) if v else '')] = (tile16(code, deep >= 0), dict(TILE, **OVER))
    return out


def ground(b, ramp, tone, seed):
    """Earth trodden hard: hollows where the damp stays, and dust where nobody walks."""
    lie = .6 * ring(W, 14, 5, seed) + .4 * ring(W, 27, 11, seed + 1)
    t = np.select([lie < .37, lie > .69], [tone - 1, tone + 1], tone)
    b.fill(b.yy >= 0, ramp, b.whole(t))
    tidy_band(b, 3)


def spoil(b, places, ramp, tone, seed):
    """Stones trodden into a floor, no two places alike: (x, y, width of the great one, how many broke off it)."""
    g = rng(seed)
    for i, (x, y, w, n) in enumerate(places):
        for k in range(n + 1):
            s = w if not k else g.uniform(2.6, 4)
            px, py = (x, y) if not k else (x + g.choice([-1, 1]) * (w * .6 + 2.5 * k), y + g.uniform(-3, 4))
            a = np.linspace(0, 6.28, 7)[:6] + g.uniform(-.35, .35, 6)
            stone(b, list(zip(px + s / 2 * np.cos(a), py + s * .32 * np.sin(a))), ramp, tone, seed * 20 + i * 5 + k, turn=1, chip=0)
