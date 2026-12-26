"""The rock under the ground: faces two cells high, the tops of the walls, the floors. Everything here joins its neighbours:
faces run on over four cells (64 px), floors over four by four, and an edge always leaves its cell at the same place,
so any of its variants stands beside any other."""
from kit import *

N, E, S, W_ = 1, 2, 4, 8
Y, X = np.mgrid[0:64, 0:64]


def ring(h, ny, nx, seed, w=64):
    """Value noise in 0..1 that closes on itself, `ny` by `nx` cells over `h` by `w` px."""
    g = rng(seed).random((ny, nx))
    y, x = np.arange(h) * ny / h, np.arange(w) * nx / w
    yi, xi = y.astype(int), x.astype(int)
    fy, fx = y - yi, x - xi
    fy, fx = (fy * fy * (3 - 2 * fy))[:, None], (fx * fx * (3 - 2 * fx))[None, :]
    a, b = g[yi % ny][:, xi % nx], g[yi % ny][:, (xi + 1) % nx]
    c, d = g[(yi + 1) % ny][:, xi % nx], g[(yi + 1) % ny][:, (xi + 1) % nx]
    return (a * (1 - fx) + b * fx) * (1 - fy) + (c * (1 - fx) + d * fx) * fy


class Band(Cel):
    """A cel that closes on itself left to right (and top to bottom when it is a floor)."""

    def dot(self, x, y, code):
        if self.h == 64:
            y %= 64
        super().dot(int(x) % self.w, y, code)

    def tidied(self, times=2):
        p = np.pad(self.c, 4, 'wrap') if self.h == 64 else np.pad(np.pad(self.c, ((0, 0), (4, 4)), 'wrap'), ((4, 4), (0, 0)), 'edge')
        self.c = tidy(p, p >= 0, times)[4:-4, 4:-4]


def away(x, cx):
    """How far a column is from `cx` on the band, the short way round."""
    return (x - cx + 32) % 64 - 32


def cut(band, x, y, w=16, h=16):
    """A piece of a band on its own canvas, one empty pixel all round."""
    c = Cel(w + 2, h + 2)
    c.c[1:-1, 1:-1], c.glow[1:-1, 1:-1] = band.c[y:y + h, x:x + w], band.glow[y:y + h, x:x + w]
    return c


def edge(mask, seed=0, inset=2, wave=1.6, r=5, open_corner=None):
    """How deep each pixel of a cell lies in its own matter, and the side it is nearest to (0 N, 1 E, 2 S, 3 W).
    `mask`: which neighbours are of that matter too (N 1, E 2, S 4, W 8). The edge leaves the cell `inset` px in, always."""
    y, x = np.mgrid[0:16, 0:16].astype(float)
    g = rng(1000 + seed * 16 + mask)
    calm = np.sin(np.pi * np.arange(16) / 15) ** .6

    def line():
        return inset + np.round(calm * wave * np.interp(np.arange(16), [0, 3, 6, 9, 12, 15], g.uniform(-1, 1, 6)))
    far = np.full((16, 16), 99.)
    d = [y - line()[None, :] if not mask & N else far, 15 - x - line()[:, None] if not mask & E else far,
         15 - y - line()[None, :] if not mask & S else far, x - line()[:, None] if not mask & W_ else far]
    deep = np.min(d, axis=0)
    for a, b in ((0, 1), (0, 3), (2, 1), (2, 3)):
        near = (d[a] < r) & (d[b] < r)
        deep = np.where(near, np.minimum(deep, r - np.hypot(r - d[a], r - d[b])), deep)
    side = np.argmin(d, axis=0)
    if open_corner is not None:  # all round is ours but one diagonal cell
        cx, cy = {'ne': (15.5, -.5), 'se': (15.5, 15.5), 'sw': (-.5, 15.5), 'nw': (-.5, -.5)}[open_corner]
        deep = np.hypot(x - cx, y - cy) - inset - .3
        side = np.full((16, 16), {'ne': 0, 'se': 1, 'sw': 3, 'nw': 3}[open_corner])
    return deep, side


def tile16(code, where=None):
    """A 16 x 16 map of codes as a piece."""
    c = Cel(18, 18)
    c.c[1:-1, 1:-1] = code if where is None else np.where(where, code, -1)
    return c


def facets(h, seeds, squash=1.0, lean=0.0, wrap_y=False):
    """Broken rock: each pixel belongs to the nearest of `seeds` [(x, y)]. Returns whose it is, and where a block's lit and dark edges run."""
    y, x = np.mgrid[0:h, 0:64].astype(float)
    p = np.array(seeds, float)
    dx = away(x[..., None], p[:, 0])
    dy = y[..., None] - p[:, 1]
    if wrap_y:
        dy = (dy + 32) % 64 - 32
    d = np.hypot(dx + dy * lean, dy * squash)
    who = np.argmin(d, axis=-1)
    up = np.roll(who, 1, 0) if wrap_y else np.vstack([who[:1], who[:-1]])
    down = np.roll(who, -1, 0) if wrap_y else np.vstack([who[1:], who[-1:]])
    lit = (who != up) | (who != np.roll(who, 1, 1))
    dark = (who != down) | (who != np.roll(who, -1, 1))
    return who, lit & ~dark, dark, np.take_along_axis(dx, who[..., None], -1)[..., 0], np.take_along_axis(dy, who[..., None], -1)[..., 0]


# ---- every place's walls and floor, as {name: (cel, facts)}

TILE = {'foot': [9, 17], 'cell': [1, 1]}
FACE = {'foot': [9, 33], 'cell': [1, 1]}
OVER = {'over': True}


def faces(band, left, right):
    """Four faces cut from a band 64 x 32, and the wall's two ends, laid over whichever face is last."""
    out = {'face_%d' % (k + 1): (cut(band, k * 16, 0, 16, 32), FACE) for k in range(4)}
    out['face_left'], out['face_right'] = (left, dict(FACE, **OVER)), (right, dict(FACE, **OVER))
    return out


def floors(band):
    return {'floor_%d' % (1 + i + 4 * j): (cut(band, i * 16, j * 16), TILE) for j in range(4) for i in range(4)}


def caps(paint, variants=3, inset=2, wave=1.6, r=5):
    """The tops of the walls, by their neighbours. `paint(deep, side, seed)`: the codes of a cell from how deep each pixel lies in the rock."""
    out = {}
    for m in range(16):
        for v in range(variants):
            deep, side = edge(m, v, inset, wave, r)
            out['cap_%d%s' % (m, '_%d' % (v + 1) if v else '')] = (tile16(paint(deep, side, m * 9 + v)), TILE)
    for k in ('ne', 'se', 'sw', 'nw'):
        deep, side = edge(15, inset=inset, open_corner=k)
        out['cap_in_' + k] = (tile16(paint(deep, side, 900), deep < 6), dict(TILE, **OVER))
    return out


def ways(paint, name='worn', inset=2.5, wave=2, r=7):
    """What lies over the floor and joins its like: a trodden way, a pool."""
    out = {}
    for m in range(16):
        deep, side = edge(m, 7, inset, wave, r)
        out['%s_%d' % (name, m)] = (tile16(paint(deep, side, m), deep >= 0), dict(TILE, **OVER))
    return out


def stones(band, spots, seed, ramp, square=2.8, rough=.4, gap=0):
    """Rounded rock, back to front: (x, y, rx, ry, tone). Each lies in its own dark, lit from the upper left in flat steps."""
    h = band.h
    y, x = np.mgrid[0:h, 0:64]
    n = ring(h, max(2, h // 4), 13, seed) - .5
    for cx, cy, rx, ry, t in spots:
        dx, dy = away(x, cx), y - cy
        q = (np.abs(dx) / rx) ** square + (np.abs(dy) / ry) ** square
        band.fill((np.abs(dx) / (rx + 1)) ** square + (np.abs(dy) / (ry + 1)) ** square <= 1, ramp, gap)
        light = -.38 * dx / rx - .80 * dy / ry + n * rough
        band.fill(q <= 1, ramp, t + np.select([light > .56, light > -.16, light > -.58], [1, 0, -1], -2))


BARNACLES = ["""
..pp...pp...
.pkqr.pkqpp.
.qqrppqqrkqr
..rpkqr.pqr.
.pp.qqrpkq..
pkqr.r.qqr..
qqr....r....""".split(), """
.pp....
pkqrpp.
qqrpkqr
.r.qqr.
....r..""".split(), ['.pp.', 'pkqr', 'qqr.'], ['pq', 'qr']]
MUSSELS = """
.bb.......
bBnn.bb...
bnnnbBnnb.
.nnbbnnbBn
...bnn.bnn
....n...n.""".split()


def sea_rock():
    """Wave-worn rock. The tide stops half way up: pale barnacles there, wet stone and mussels below."""
    band = Band(64, 32)
    band.rect(0, 0, 63, 31, C('reef', 0))
    stones(band, [(20, 7, 9, 5, 3), (61, 7, 11, 6, 3), (40, 8, 13, 6, 3), (9, 9, 9, 5, 2),
                  (0, 17, 11, 6, 3), (49, 17, 9, 5, 2), (28, 16, 9, 6, 2), (15, 18, 9, 5, 3), (39, 18, 7, 5, 3),
                  (60, 26, 8, 6, 1), (24, 26, 10, 6, 2), (7, 27, 10, 5, 2), (45, 26, 10, 6, 2),
                  (34, 30, 5, 3, 1), (15, 31, 5, 3, 1), (55, 31, 5, 3, 2)], 11, 'reef')
    y, x = np.mgrid[0:32, 0:64]
    # the lip of the rock above, and the dark right under it
    lip = 2.4 + 2.2 * ring(1, 1, 9, 12)[0][None, :]
    band.fill(y <= lip, 'reef', np.where(y < 1, 4, np.where(y < lip - 1, 3, 2)))
    band.shade((y > lip) & (y <= lip + 2), -2)
    # below the tide line the stone is wet: a green film, and light that runs along its edges
    film = (y > 19) & (ring(32, 6, 9, 22) > .57) & (band.c % 8 > 0)
    band.c = np.where(film, C('leaf', 0) + np.clip(band.c % 8, 0, 3), band.c)
    for x0, y0, n in ((20, 22, 7), (41, 21, 6), (3, 23, 5), (57, 22, 4), (30, 25, 2), (49, 24, 3), (12, 26, 2)):
        for i in range(n):
            band.dot(x0 + i, y0, C('water', 5 if 0 < i < n - 1 else 4))
    key = {'p': C('plaster', 4), 'q': C('plaster', 3), 'r': C('plaster', 1), 'k': C('reef', 0)}
    for x0, y0, k in ((56, 15, 0), (4, 17, 1), (24, 18, 1), (32, 16, 2), (36, 19, 3), (49, 20, 3), (13, 20, 3), (46, 18, 2)):
        band.map(x0, y0, BARNACLES[k], key)
    key = {'b': C('blue', 1), 'B': C('blue', 3), 'n': C('blue', 0)}
    band.map(9, 22, MUSSELS, key); band.map(38, 26, MUSSELS[2:], key)
    band.tidied(1)
    left, right = Cel(18, 34), Cel(18, 34)
    q = noise(32, 1, 3, 31)[:, 0]
    for y in range(32):
        n = 3 + int(q[y] * 4)
        tone = 3 if y < 17 else 2
        left.rect(1, y + 1, 2, y + 1, INK)
        left.rect(3, y + 1, 3, y + 1, C('reef', tone + 1)); left.rect(4, y + 1, 2 + n, y + 1, C('reef', tone))
        right.rect(15, y + 1, 16, y + 1, INK)
        right.rect(15 - n, y + 1, 14, y + 1, C('reef', tone - 2)); right.rect(14, y + 1, 14, y + 1, C('reef', 0))
    out = faces(band, left, right)

    def cap(deep, side, seed):
        sun = (side == 0) | (side == 3)
        n = noise(16, 16, 4, 300 + seed, 3)
        t = np.select([deep < 1, deep < 2.2 + n, deep < 4 + 2 * n, deep < 7 + 2 * n], [np.where(sun, 4, 3), np.where(sun, 3, 2), 2, 1], 0)
        inner = np.minimum(np.minimum(X[:16, :16], 15 - X[:16, :16]), np.minimum(Y[:16, :16], 15 - Y[:16, :16]))
        t = np.where((t == 0) & (n > .74) & (inner > 1), 1, t)
        return np.where(deep < 0, INK, C('reef', 0) + t)
    out.update(caps(cap))
    out['deep'] = (tile16(np.full((16, 16), C('reef', 0))), TILE)

    # the floor: damp sand, and the ripples the water left in it
    floor = Band(64, 64)
    t = np.where(ring(64, 3, 2, 45) < .36, 2, 3)
    wave = (Y + 3.2 * np.sin(X * np.pi / 16) + 1.5 * np.sin(X * np.pi / 8 + 1) + 5 * ring(64, 4, 4, 43)) % (64 / 9)
    rip = (ring(64, 3, 3, 41) > .55) & (ring(64, 9, 8, 44) > .36)
    t = np.where(rip & (wave < 1.0), t - 1, np.where(rip & (wave >= 1) & (wave < 2.0) & (ring(64, 9, 8, 46) > .5), t + 1, t))
    floor.fill(np.ones((64, 64), bool), 'silt', t)
    floor.tidied(3)
    out.update(floors(floor))
    out.update(ways(lambda deep, side, m: C('silt', 0) + np.where(deep < 1.5, 3, 4)))
    return out


def slabs(plan, unit, roll=(0, 0)):
    """A floor of slabs laid from `plan`, a letter a slab, `unit` px a letter: which slab each pixel is of, and its lit and dark edges."""
    grid_ = np.array([[ord(ch) for ch in row] for row in plan])
    who = np.kron(grid_, np.ones((unit, unit), int))
    who = np.roll(who, roll, (0, 1))
    dark = (who != np.roll(who, -1, 0)) | (who != np.roll(who, -1, 1))
    lit = ((who != np.roll(who, 1, 0)) | (who != np.roll(who, 1, 1))) & ~dark
    return who, lit, dark


def coping(ramp, tone, wide=5, trim=None, fill=('ink', 0)):
    """The top of a wall that was built: a course of flat stones along its edge, the dark behind."""
    def paint(deep, side, seed):
        along = np.where((side == 0) | (side == 2), X[:16, :16], Y[:16, :16])
        joint = (along % 16 == (3, 9, 6)[seed % 3]) & (deep < wide)
        t = np.select([deep < 1, deep < wide - 1, deep < wide], [tone + 1 + ((side == 0) | (side == 3)), tone, tone - 1], 0)
        code = np.where(deep < 0, INK, np.where(deep < wide, C(ramp, 0) + np.where(joint, max(0, tone - 2), t), C(*fill)))
        code = np.where((deep >= wide) & (deep < wide + 1), INK, code)
        if trim:
            code = np.where((deep >= 1) & (deep < 2), C(*trim), code)
        return code
    return paint


def quoins(ramp, tone, tall=8, lip=0):
    """The corners of a wall that was built: long and short stones, turn about."""
    out = []
    for right in (False, True):
        c = Cel(18, 34)
        for k, y in enumerate(range(1 + lip, 33, tall)):
            n = 9 if k % 2 else 6
            a, b = (3, 2 + n) if not right else (15 - n, 14)
            y1 = min(32, y + tall - 1)
            t = tone if not right else tone - 1
            c.rect(a, y, b, y1, C(ramp, t)); c.rect(a, y, b, y, C(ramp, t + 1)); c.rect(a, y1, b, y1, C(ramp, t - 2)); c.rect(b, y, b, y1, C(ramp, t - 1 if not right else t - 2))
            if not right:
                c.rect(a, y, a, y1, C(ramp, t + 1))
        if right:
            c.rect(15, 1, 16, 32, INK)
        else:
            c.rect(1, 1, 2, 32, INK)
        out.append(c)
    return out


def crypt_rock():
    """The garrison's own masonry, and its dead by name: a course of the wall is cut all over with them."""
    band = Band(64, 32)
    g = rng(21)
    band.rect(0, 0, 63, 31, C('stone', 1))
    courses = ((5, 7, (0, 15, 33, 49)), (12, 7, (7, 24, 40, 56)), (19, 7, (3, 17, 30, 48)))
    for k, (y, tall, joints) in enumerate(courses):
        for i, x in enumerate(joints):
            w = (joints[(i + 1) % len(joints)] - x) % 64
            t = 3 + int(g.choice([0, 0, 0, -1, -1])) - (k == 0)
            for dx in range(w - 1):
                for dy in range(tall - 1):
                    q = t + (dy == 0 and dx < w * .7) + (dx == 0 and dy < 4) - (dy == tall - 2 and dx > 2) - (dx == w - 2)
                    if (dx in (0, w - 2) and dy in (0, tall - 2)):
                        q = 1
                    band.dot(x + dx, y + dy, C('stone', q))
            if k == 1:  # the names
                for row, n in ((2, w - 7), (4, w - 10)):
                    dx = 3
                    while dx < n + 1:
                        m = int(g.integers(1, 5))
                        for j in range(m):
                            if dx + j < n + 2:
                                band.dot(x + dx + j, y + row, C('stone', 1))
                        dx += m + 1
    # the moulding under the roof, the plinth it stands on
    for y, t in ((0, 4), (1, 3), (2, 3), (3, 1), (4, 0)):
        for x in range(64):
            band.dot(x, y, C('stone', t - (y < 3 and x % 32 == 11) * 2))
    for y, t in ((26, 4), (27, 3), (28, 2), (29, 2), (30, 1), (31, 0)):
        for x in range(64):
            band.dot(x, y, C('stone', t - (x % 21 == 4 and y > 26) * 2))
    y, x = np.mgrid[0:32, 0:64]
    # damp has run down from the moulding, and moss has followed it
    run = (np.abs(away(x, 38) + np.sin(y / 3.)) < 2.2 + ring(32, 6, 4, 23) * 2) & (y > 4) & (y < 27)
    band.shade(run, -1)
    for x0, y0, n in ((34, 25, 9), (12, 25, 4), (22, 31, 8), (57, 31, 5)):
        for i in range(n):
            band.dot(x0 + i, y0, C('leaf', 2)); band.dot(x0 + i, y0 - 1, C('leaf', 3 if i < n / 2 else 2)) if 0 < i < n - 1 else None
            if i % 3 == 1 and y0 < 31:
                band.dot(x0 + i, y0 + 1, C('leaf', 1))
    left, right = quoins('stone', 3, 7, 4)
    out = faces(band, left, right)
    out.update(caps(coping('stone', 2, 5), wave=0, r=2, inset=1))
    out['deep'] = (tile16(np.full((16, 16), INK)), TILE)

    floor = Band(64, 64)
    who, lit, dark = slabs(['AABBBCCC', 'AABBBCCC', 'DDEEFFGG', 'DDEEFFGG', 'DDHHHIGG', 'JJHHHIKK', 'JJLLMMKK', 'NNLLMMOO'], 8, (3, 5))
    old = {ord(ch): t for ch, t in zip('ABCDEFGHIJKLMNO', (0, 0, -1, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0))}
    base = np.vectorize(old.get)(who)
    t = 2 + base + (lit & (ring(64, 9, 9, 24) > .42)) - dark * (1 + (ring(64, 8, 8, 25) > .75))
    floor.fill(np.ones((64, 64), bool), 'stone', t)
    floor.tidied(2)
    out.update(floors(floor))
    out.update(ways(lambda deep, side, m: C('stone', 0) + np.where(deep < 1.5, 2, 3)))
    return out


def hewn(band, seeds, seed, ramp, tones, gap=0, wrap_y=False):
    """Rock broken with a pick: blocks with corners, each cut in three planes. `tones`: each block's own, in the order of `seeds`."""
    who, lit, dark, dx, dy = facets(band.h, seeds, 1.25, .25, wrap_y)
    g = rng(seed)
    n = len(seeds)
    a, b, c, d = g.uniform(-.45, .1, n)[who], g.uniform(-2.4, -.6, n)[who], g.uniform(1.6, 4, n)[who], g.uniform(-.5, .5, n)[who]
    t = np.array(tones)[who] + np.where(dy < a * dx + b, 1, np.where(dx > c + d * dy, -1, 0))
    t = np.where(lit & (dy < a * dx + b), t + 1, t)
    band.fill(np.ones(who.shape, bool), ramp, np.where(dark, gap, np.maximum(t, gap)))
    return who


def mine_rock():
    """Brown rock cut by hand, and the seam they follow: black iron, at the height of a man's chest, through every wall."""
    band = Band(64, 32)
    g = rng(61)
    seeds = [(x + g.uniform(-2.4, 2.4), y + g.uniform(-1.6, 1.6)) for k, (y, first, n) in enumerate(((4, 3, 6), (11, 8, 5), (25, 2, 5), (31, 9, 6))) for x in (first + np.arange(n) * 64 / n)]
    hewn(band, seeds, 62, 'pit', [3, 3, 2, 3, 3, 2] + [2, 3, 3, 2, 3] + [3, 2, 2, 3, 2] + [2, 2, 1, 2, 2, 1])
    y, x = np.mgrid[0:32, 0:64]
    lip = 1.6 + 1.6 * ring(1, 1, 16, 63)[0][None, :]
    band.fill(y <= lip, 'pit', np.where(y < 1, 5, 4))
    band.shade((y > lip) & (y <= lip + 1.4), -2)
    # the pick's strokes, all from the same side
    for x0, y0, n in ((6, 7, 3), (30, 5, 3), (47, 9, 4), (17, 25, 3), (55, 25, 3), (38, 27, 2)):
        for i in range(n):
            for j in range(3):
                band.dot(x0 + i * 3 - j, y0 + j + i % 2, C('pit', 4 if j < 2 else 1))
    # the seam
    mid = 17 + 2.2 * np.sin(x * np.pi / 32 + .6) + 1.1 * np.sin(x * np.pi / 8)
    seam = np.abs(y - mid) < 3.6 + 1.5 * (ring(1, 1, 11, 64)[0][None, :] - .5)
    s = Band(64, 32)
    low = [(px + g.uniform(-1, 1), 17 + 2.2 * np.sin(px * np.pi / 32 + .6) + g.uniform(-2.4, 2.4)) for px in np.arange(0, 64, 3.7)]
    hewn(s, low, 65, 'stone', [int(q) for q in g.choice([1, 1, 2, 0], len(low))])
    band.c = np.where(seam, s.c, band.c)
    band.fill(seam & ~move(seam, 0, 1), 'ink', 0); band.fill(seam & ~move(seam, 0, -1), 'pit', 0)
    for k, px in enumerate((5, 14, 22, 33, 41, 52, 59)):
        py = int(17 + 2.2 * np.sin(px * np.pi / 32 + .6)) + (-2, 1, -1, 2, 0, -2, 1)[k]
        band.dot(px, py, C('blue', 3)); band.dot(px + 1, py, C('blue', 1)); band.dot(px, py + 1, C('blue', 1))
        if k % 2 == 0:
            band.glow[py, px] = C('blue', 3); band.dot(px - 1, py, C('blue', 2))
    band.rect(0, 31, 63, 31, C('pit', 0))
    left, right = Cel(18, 34), Cel(18, 34)
    q = np.repeat(rng(66).integers(0, 4, 11), 3)
    for j in range(32):
        n = 3 + int(q[j])
        left.rect(1, j + 1, 2, j + 1, INK)
        left.rect(3, j + 1, 3, j + 1, C('pit', 5 if j < 26 else 3)); left.rect(4, j + 1, 2 + n, j + 1, C('pit', 4 if j < 24 else 3))
        right.rect(15, j + 1, 16, j + 1, INK)
        right.rect(15 - n, j + 1, 14, j + 1, C('pit', 1)); right.dot(14, j + 1, C('pit', 0))
    out = faces(band, left, right)

    def cap(deep, side, seed):
        sun = (side == 0) | (side == 3)
        n = np.kron(rng(700 + seed).random((4, 4)), np.ones((4, 4)))  # broken in steps, not worn
        t = np.select([deep < 1, deep < 2.5 + 2 * n, deep < 5 + 3 * n], [np.where(sun, 4, 3), np.where(sun, 3, 2), 1], 0)
        return np.where(deep < 0, INK, C('pit', 0) + t)
    out.update(caps(cap, wave=2.2, r=3))
    out['deep'] = (tile16(np.full((16, 16), C('pit', 0))), TILE)

    # the floor: spoil trodden flat, black dust in its hollows
    floor = Band(64, 64)
    t = np.where(.7 * ring(64, 6, 3, 71) + .3 * ring(64, 13, 9, 72) < .33, 2, 3)
    floor.fill(np.ones((64, 64), bool), 'pit', t)
    floor.tidied(3)
    for _ in range(26):
        px, py = int(g.integers(0, 64)), int(g.integers(0, 64))
        rows, low = [['ab', 'cc'], ['a'], ['.ab', 'abc', '.cc'], ['aab', 'bcc']][int(g.integers(4))], int(g.choice([0, 0, 0, 1]))
        for j, row in enumerate(rows):
            for i, ch in enumerate(row):
                if ch != '.':
                    floor.dot(px + i, py + j, C('pit', {'a': 4, 'b': 3, 'c': 1}[ch]) if not low else C('stone', {'a': 3, 'b': 1, 'c': 0}[ch]))
    out.update(floors(floor))
    out.update(ways(lambda deep, side, m: C('pit', 0) + np.where(deep < 1.5, 3, 4)))
    return out


def ice_rock():
    """Water that fell down the stone and never reached the ground: flutes of ice, rime on the lip, snow blown in at the foot."""
    band = Band(64, 32)
    g = rng(81)
    y, x = np.mgrid[0:32, 0:64]
    who, lit, dark, _, _ = facets(32, [(px + g.uniform(-2, 2), py) for k, py in enumerate((4, 13, 22, 30)) for px in (k * 5 + np.arange(5) * 12.8)], 1.3)
    band.fill(np.ones((32, 64), bool), 'stone', np.where(dark, 0, np.where(lit, 2, 1)))
    px = 0
    flutes = []
    while px < 64:
        w = int(g.choice([4, 5, 6, 7, 8, 9]))
        w = 64 - px if 64 - px - w < 4 else w
        flutes.append((px, w, int(g.integers(15, 33))))
        px += w
    for k, (x0, w, n) in enumerate(flutes):
        if k in (2, 8):  # here the stone is bare
            n = 7
        for i in range(w):
            f = i / (w - 1)
            end = n - int(round(2.6 * (2 * f - 1) ** 2 * (w > 5)))
            for j in range(min(32, end)):
                t = 3 if f < .3 else 2 if f < .72 else 1
                t += (j < 9 + (i * 5 + k) % 4) - (j > 25)
                if i == w - 1:
                    t = 0
                band.dot(x0 + i, j, C('ice', t))
            if end < 32:
                band.dot(x0 + i, end, C('ice', 0))
        a = int(g.integers(3, 9))
        for j in range(a, min(n - 3, a + int(g.integers(8, 18)))):
            band.dot(x0 + 1, j, C('ice', 5 if j < a + 7 else 4))
        if n < 31:  # a drop, stopped
            band.dot(x0 + w // 2, n - 1, C('ice', 5)); band.dot(x0 + w // 2, n, C('ice', 3))
    lip = 3.2 + 2.6 * ring(1, 1, 13, 82)[0][None, :]
    band.fill(y <= lip, 'ice', np.where(y < lip - 1.4, 5, 4))
    band.fill((y > lip) & (y <= lip + 1), 'ice', 1)
    snow = 28.4 - 2.2 * np.sin(x * np.pi / 16 + 1) - 1.2 * np.sin(x * np.pi / 32)
    band.fill(y >= snow, 'ice', np.where(y < snow + 1.6, 5, 4))
    band.fill((y >= 31) & (y >= snow), 'ice', 3)
    band.tidied(1)
    left, right = Cel(18, 34), Cel(18, 34)
    q = np.repeat(rng(83).integers(0, 3, 9), 4)
    for j in range(32):
        n = 4 + int(q[j])
        left.rect(1, j + 1, 2, j + 1, INK); left.rect(3, j + 1, 4, j + 1, C('ice', 5)); left.rect(5, j + 1, 1 + n, j + 1, C('ice', 4 if j < 16 else 3))
        right.rect(15, j + 1, 16, j + 1, INK); right.rect(15 - n, j + 1, 14, j + 1, C('ice', 1)); right.dot(14, j + 1, C('ice', 0))
        if j < 4 or j > 28:
            right.rect(15 - n, j + 1, 14, j + 1, C('ice', 4))
    out = faces(band, left, right)

    def cap(deep, side, seed):
        n = noise(16, 16, 5, 800 + seed, 4)
        t = np.select([deep < 1.6 + n, deep < 3.4 + 2 * n, deep < 5 + 2.4 * n, deep < 7.5 + 2 * n], [5, np.where((side == 1) | (side == 2), 3, 4), 2, 1], 0)
        return np.where(deep < 0, INK, C('ice', 0) + t)
    out.update(caps(cap, wave=1.4, r=6))
    out['deep'] = (tile16(np.full((16, 16), C('ice', 0))), TILE)

    # the floor: a lake that froze in one night; frost has grown on it since
    floor = Band(64, 64)
    n = .65 * ring(64, 5, 4, 84) + .35 * ring(64, 11, 9, 85)
    floor.fill(np.ones((64, 64), bool), 'ice', np.where(n > .665, 4, 3))
    floor.tidied(3)
    for x0, y0, k in ((8, 12, 7), (12, 13, 4), (44, 6, 6), (30, 40, 8), (35, 41, 4), (56, 50, 6), (18, 57, 5)):
        for j in range(k):  # the light that slides on it
            floor.dot(x0 + j, y0 - j, C('ice', 4)); floor.dot(x0 + j + 1, y0 - j, C('ice', 4))
    for pts in ([(20, 22), (27, 27), (29, 33), (38, 36)], [(50, 18), (55, 24), (64, 25)], [(5, 40), (10, 47), (9, 53)]):
        for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
            floor.line(x0, y0, x1, y1, C('ice', 2)); floor.line(x0, y0 + 1, x1, y1 + 1, C('ice', 4))
    out.update(floors(floor))
    out.update(ways(lambda deep, side, m: C('ice', 0) + np.where(deep < 1.2, 3, np.where(noise(16, 16, 3, 860 + m) > .7, 5, 4))))
    return out


def vault_rock(king):
    """Dressed stone the colour of dusk. The old kings are carved in it, asleep, a sword between two of them. `king`: his picture and its key."""
    band = Band(64, 32)
    for y in range(32):
        for x in range(64):
            c = 8 if x < 24 or x >= 56 else 40
            dx = away(x, c)
            t = 3
            if 7 <= y <= 25 and -13 <= dx <= 12:
                t = 0 if y == 7 or dx == -13 else 4 if y == 25 or dx == 12 else 1 if y == 8 or dx == -12 else 2
            elif 7 <= y <= 25:
                t = 4 if dx in (-14, -16) else 1 if dx in (13, 15) else 3
            band.dot(x, y, C('regal', t))
        for x in range(64):
            if y < 7:
                code = (C('regal', 5), C('crown', 4), C('crown', 3), C('crown', 1), C('regal', 4 if x % 4 < 2 else 0), C('regal', 2 if x % 4 < 2 else 0), C('regal', 1))[y]
                band.dot(x, y, code)
            elif y > 25:
                code = (C('crown', 3), C('crown', 1), C('regal', 3), C('regal', 2), C('regal', 2), C('regal', 0))[y - 26]
                band.dot(x, y, C('regal', 1) if y in (28, 29, 30) and x % 32 == 24 else code)
    for x, n in ((3, 3), (22, 5), (45, 4), (60, 2)):  # the gold leaf has come off here and there
        for i in range(n):
            band.dot(x + i, 2, C('crown', 1)); band.dot(x + i, 1, C('crown', 2))
    band.map(33, 7, *king)
    for y in range(9, 24):  # the sword, point down
        band.dot(7, y, C('regal', 5 if y < 22 else 4)); band.dot(8, y, C('regal', 1))
    band.dot(7, 24, C('regal', 4))
    band.map(3, 9, ['....yz....', '....yz....', 'yYyyYYyygz', 'zzzzzzzzzz'], king[1])
    for pts in ([(17, 9), (19, 13), (18, 17), (21, 22)], [(52, 19), (50, 22), (51, 25)]):  # cracks
        for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
            band.line(x0, y0, x1, y1, C('regal', 0))
    left, right = quoins('regal', 4, 8, 0)
    for c, a, b in ((left, 3, 11), (right, 6, 14)):
        for y in (2, 3, 27):
            c.rect(a, y, b, y, C('crown', 4 if y == 2 else 2))
    out = faces(band, left, right)
    out.update(caps(coping('regal', 3, 6, trim=('crown', 3), fill=('regal', 0)), wave=0, r=1, inset=1))
    out['deep'] = (tile16(np.full((16, 16), C('regal', 0))), TILE)

    # the floor: great slabs, dark and less dark, a gold-edged stone where four of them meet
    floor = Band(64, 64)
    y, x = np.mgrid[0:64, 0:64]
    odd = ((x // 32) + (y // 32)) % 2
    t = np.where(odd == 0, 3, 2)
    t = np.where((x % 32 == 0) | (y % 32 == 0), t + 1, np.where((x % 32 == 31) | (y % 32 == 31), 1, t))
    floor.fill(np.ones((64, 64), bool), 'regal', t)
    for pts, tone in (([(12, 3), (15, 9), (13, 14), (19, 21)], 4), ([(15, 9), (21, 11)], 4), ([(40, 62), (46, 55), (45, 50), (53, 41)], 4), ([(58, 5), (52, 12), (54, 17)], 3), ([(10, 40), (5, 47), (8, 54)], 3)):
        for (x0, y0), (x1, y1) in zip(pts, pts[1:]):  # its veins
            floor.line(x0, y0, x1, y1, C('regal', tone))
    d = np.abs((x + 16) % 32 - 15.5) + np.abs((y + 16) % 32 - 15.5)
    floor.fill(d < 7, 'crown', np.where((x + 16) % 32 + (y + 16) % 32 < 31, 2, 1)); floor.fill(d < 6, 'regal', 1); floor.fill(d < 3, 'regal', 4)
    out.update(floors(floor))
    out.update(ways(lambda deep, side, m: C('regal', 0) + np.where(deep < 1.2, 3, 4)))
    return out
