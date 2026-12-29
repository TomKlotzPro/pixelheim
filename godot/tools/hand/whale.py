"""The old whale of Saltmere and her calf (scripts/features/whale): `assets/whale/<sheet>.png`, and their measures in whale.json.
`python whale.py [sheet ...]` draws them all, or only those named.

She is a body in the round, posed and then seen from the south and above: a spine, its girth, flippers, flukes. What of her
is over the water is drawn in flat tones, `over`; what is under it only says how dark the sea is there, `under`, and
whale.gdshader darkens the sea itself by it. She slides along a rail under the sea that comes up once, as whales do: first the
head, the breath, the long back, the fin, the last of the tail.
"""
import json
import os
import sys
import numpy as np
from kit import *

HERE = os.path.normpath(os.path.join(WORLD, '../whale'))
LONG = 132.                 # from her snout to the notch of her tail
UP, FLAT = .77, .64         # what a pixel of height, and of ground to the south, is on the screen
SUN = np.array([-.46, -.42, .78])
DEPTH = -17.                # how deep her spine lies as she swims
STEP = 3                    # how far she swims from one drawing of her roll to the next, in pixels
HIDE = 'tar'

# Her girth from the snout to the tail: where, how wide, how high.
GIRTH = np.array([(0, 1.6, 1.), (.02, 4.4, 2.6), (.07, 7.4, 4.8), (.14, 9.6, 7.6), (.22, 12., 10.6), (.32, 13.2, 12.6), (.42, 12.6, 12.6), (.53, 10.4, 11.6), (.64, 7.8, 10.6),
                  (.75, 5., 8.2), (.85, 3., 5.6), (.93, 2., 3.4), (1., 1.6, 1.6)])
BLOWHOLE = .16
FIN = .64
S = np.linspace(0, 1, 760)


def girth(s):
    return np.interp(s, GIRTH[:, 0], GIRTH[:, 1]), np.interp(s, GIRTH[:, 0], GIRTH[:, 2])


class Sight:
    """A drawing of hers: `w` x `h`, the spot on the water it hangs from at (`x`, `y`). Points in the round fall on it; the nearest to us stays."""

    def __init__(self, w, h, x, y):
        self.w, self.h, self.x, self.y = w, h, x, y
        self.near = np.full((h, w), -1e9)
        self.up, self.lit, self.s, self.a, self.what = (np.zeros((h, w)) for _ in range(5))

    def put(self, p, n, s, a, what):
        """`p`: points (x east, y south, z up), `n` their normals, `s` and `a` where on her they are, `what` part."""
        shape = p.shape[:-1]
        x = np.floor(self.x + p[..., 0] + .5).astype(int).ravel()
        y = np.floor(self.y + p[..., 1] * FLAT - p[..., 2] * UP + .5).astype(int).ravel()
        near = (p[..., 1] * UP + p[..., 2] * FLAT).ravel()
        order = np.argsort(near, kind='stable')
        order = order[(x[order] >= 0) & (x[order] < self.w) & (y[order] >= 0) & (y[order] < self.h)]
        order = order[near[order] > self.near[y[order], x[order]]]
        at = y[order], x[order]
        for to, of in ((self.near, near), (self.up, p[..., 2]), (self.lit, (n * SUN).sum(-1)), (self.s, s), (self.a, a), (self.what, what)):
            to[at] = np.broadcast_to(of, shape if of is not near else near.shape).ravel()[order]


def normals(p, out):
    """Of a grid of points, turned the way `out` says."""
    n = np.cross(np.gradient(p, axis=0), np.gradient(p, axis=1))
    n /= np.maximum(np.linalg.norm(n, axis=-1, keepdims=True), 1e-6)
    return n * np.where((n * out).sum(-1, keepdims=True) < 0, -1, 1)


def body(sight, spine, side, s, k=1.):
    """Her skin round `spine` (points), `side` the way her left lies, and her fin: low, hooked, far back."""
    along = np.gradient(spine, axis=0)
    along /= np.linalg.norm(along, axis=-1, keepdims=True)
    top = np.cross(side, along)
    top *= np.sign(top[len(top) // 2, 2])
    a = np.linspace(0, 2 * np.pi, 260)
    wide, high = girth(s)
    out = (side[:, None] * (np.sin(a) * wide[:, None])[..., None] + top[:, None] * (np.cos(a) * high[:, None])[..., None]) * k
    p = spine[:, None] + out
    sight.put(p, normals(p, out), s[:, None], a[None], 1)
    f = (s - FIN) / .06 if len(s) == len(S) else s * 0 - 9  # as she dives it is under already
    tall = np.where(f < 0, 1 + f * .8, 1 - f * 2.) .clip(0) ** .8
    on = tall > .02
    if on.any():
        t = np.linspace(0, 1, 60)[None]
        q = spine[on][:, None] + k * (top[on][:, None] * ((high[on] * .9)[:, None] + tall[on][:, None] * 7.4 * t)[..., None] + along[on][:, None] * (t * 4.5 * tall[on][:, None])[..., None])
        sight.put(q, np.broadcast_to([-.3, .5, .4], q.shape), s[on][:, None], t, 2)


def flippers(sight, spine, side, s, beat, k=1.):
    """A third of her long, swept back."""
    root = np.searchsorted(s, .27)
    back = spine[root + 3] - spine[root - 3]
    back /= np.linalg.norm(back)
    t, c = np.meshgrid(np.linspace(0, 1, 160), np.linspace(-1, 1, 40), indexing='ij')
    wide = 4.8 * np.sqrt(np.clip(1 - ((t - .32) / .72) ** 2, 0, 1)) + .3
    for way in (-1, 1):
        p = spine[root] + k * (side[root] * (way * (8 + 33 * t))[..., None] + back * (2 + (20 + 3 * beat) * t ** 1.5 + c * wide)[..., None] - np.array([0, 0, 1.]) * (2 + (6 + 3. * beat) * t)[..., None])
        sight.put(p, np.broadcast_to([0, 0, 1.], p.shape), t, c, 3)


def flukes(sight, root, trail, side, span=26., droop=0., k=1., chop=1.):
    """Her tail: two blades swept back, a notch between them, a bite out of the left one. `trail`: the way they lie; `droop`: how far their tips hang."""
    u, v = np.meshgrid(np.linspace(-1, 1, 460), np.linspace(0, 1, 160), indexing='ij')
    far = np.abs(u)
    front = 17. * far ** 1.7 - 2.
    rear = 14. + 5. * far ** 1.6 - 6. * np.clip(1 - far / .13, 0, 1) - 1.1 * np.abs(np.sin(far * 13)) * (1 - far) - 4. * np.clip(1 - np.abs(u + .56) / .07, 0, 1)
    chord = front + (np.maximum(rear, front + .2) - front) * v
    down = np.cross(trail, side)
    down *= -np.sign(down[2] + 1e-6)
    p = root + k * (side * (u * span)[..., None] + trail * (chord * chop)[..., None] + down * (droop * far ** 2)[..., None])
    sight.put(p, normals(p, np.broadcast_to([0, UP, FLAT], p.shape)), u, v, 4)


# ---------------------------------------------------------------- her poses

WEST, NORTH = np.pi, 1.45   # the ways she goes, from the east round by the north, in radians


def swims(sight, phase, way=WEST, k=1., depth=DEPTH):
    """Under the water, her tail beating: `phase` 0 to 1."""
    ahead = np.array([np.cos(way), -np.sin(way), 0.])
    side = np.array([np.sin(way), np.cos(way), 0.])
    wave = 2 * np.pi * phase
    lift = 6.5 * S ** 2.4 * np.sin(wave - S * 2.6)
    spine = k * (ahead * (LONG * (.5 - S))[:, None] + np.array([0, 0, 1.]) * lift[:, None]) + np.array([0, 0, depth])
    sides = np.broadcast_to(side, spine.shape)
    flippers(sight, spine, sides, S, .5 * np.sin(wave), k)
    body(sight, spine, sides, S, k)
    tip = np.cos(wave - 3.1) * .75
    flukes(sight, spine[-8], -ahead * np.cos(tip) + np.array([0, 0, 1.]) * np.sin(tip), side, droop=-5 * np.sin(wave - 3.1), k=k)


RISE, REACH = 16.5, 50.     # how high the rail brings her spine, and how far either side of its top it falls away


def rolls(sight, gone, k=1.):
    """Sliding over the top of the rail, `gone` pixels since her snout lay under it; the drawing stays with her middle."""
    x = LONG * (.5 - S)
    high = DEPTH + RISE * np.exp(-np.abs((x - LONG * .5 + gone) / REACH) ** 2.6)
    spine = k * (np.stack([-x, np.zeros_like(x), high], -1))
    side = np.broadcast_to([0., -1., 0.], spine.shape)
    flippers(sight, spine, side, S, 0., k)
    body(sight, spine, side, S, k)
    flukes(sight, spine[-8], np.array([1., 0, 0]), np.array([0., -1., 0.]), k=k)


def ease(t, a, b):
    r = np.clip((t - a) / (b - a), 0, 1)
    return r * r * (3 - 2 * r)


STOOD = 33.                 # how high the root of her tail stands at the most


def dives(sight, t, way=np.pi - 1.12):
    """The last of her: `t` 0 to 1, the stock comes up, her tail opens over it, stands, and goes straight down."""
    ahead = np.array([np.cos(way), -np.sin(way), 0.])
    side = np.array([np.sin(way), np.cos(way), 0.])
    z = np.array([0, 0, 1.])
    turn = np.radians(14 + 78 * ease(t, .02, .4))
    out = STOOD * (.35 + .65 * ease(t, 0., .36)) - (STOOD + 24) * ease(t, .62, 1.)      # how much of her stands over the water
    bend = np.radians(-46 * (1 - ease(t, .1, .46)) + 12 * ease(t, .64, .9))
    n, whole, under = 240, 62., 62. - STOOD
    d = np.linspace(0, 1, n)
    angle = turn + bend * np.clip((d * whole - under) / STOOD, 0, 1) ** 1.4
    path = np.cumsum((-ahead * np.cos(angle)[:, None] + z * np.sin(angle)[:, None]) * whole / n, 0)
    foot = path[int(n * under / whole)]
    spine = (path - foot + (-ahead * np.cos(turn) + z * np.sin(turn)) * (out - STOOD))[::-1]
    body(sight, spine, np.broadcast_to(side, spine.shape), np.linspace(1., 1 - whole / LONG, n))
    last = angle[-1] + bend * .4
    flukes(sight, spine[0], -ahead * np.cos(last) + z * np.sin(last), side, droop=9 * (1 - ease(t, .16, .5)) + 1.5 - 7 * ease(t, .64, .86))


# ---------------------------------------------------------------- how she is painted

WET, SPRAY, LACE = C('ice', 4), C('ice', 5), C('water', 5)


def over(sight, turn, seed=0, falls=0., old=True):
    """What of her stands over the water: wet hide in flat tones, the sky along her back, the water running off her, foam where she cuts the sea.
    `turn`: which drawing, for what moves by itself; `falls`: how much water still falls from her tail."""
    c = Cel(sight.w, sight.h)
    m = whole((sight.up > .8) & (sight.near > -1e8), 14)
    if not m.any():
        return c
    lit, s, a, up = sight.lit, sight.s, sight.a, sight.up
    skin, blade = sight.what == 1, sight.what == 4
    # A back shows once there is a back's worth of it, and it tapers: a sliver of one reads as a plank.
    worth, taper = (5, 8) if old else (3, 5)
    tops = np.logical_and.reduce([move(m, 0, -i) for i in range(worth)])
    thick = np.logical_or.reduce([move(tops, i, j) for i in range(-taper, taper + 1) for j in range(-1, worth + 1)])
    m = whole(m & (blade | thick), 14)
    if not m.any():
        return c
    a = np.where(skin, np.abs(np.where(a > np.pi, a - 2 * np.pi, a)), a)  # the same on either side: one is seen
    hide = np.select([lit > .86, lit > .52, lit > -.12], [3, 2, 1], 0)
    hide = np.where(sight.what == 2, 1, hide)
    # The underside of her tail: worn pale in the middle of each blade, never twice the same.
    pale = blade & (np.abs(np.abs(s) - .47 - .03 * np.sign(s)) < .27 - .16 * np.abs(a - .45)) & (np.abs(a - .52) < .27 + .09 * np.sin(s * 19 + 1))
    hide = np.where(blade, np.where(pale, 3 + (a > .5), np.where(a > .9, 2, 1)), hide)
    hide = tidy(np.where(m, hide, -1), m, 2)
    c.fill(m, HIDE, np.clip(hide, 0, None))
    if old:
        marks(c, m, skin, blade, s, a)
    # The sky, all along her back, where it is wettest.
    crest = m & skin & ~move(m, 0, 1) & (up > 3)
    line = move(crest, 0, 1) & m
    gap = noise(1, 1000, 60, seed + 21)[0][np.clip(s * 990, 0, 999).astype(int)]
    c.c = np.where(line & (gap > .3), C(HIDE, 4), c.c)
    c.c = np.where(move(line, 0, 1) & m & (gap > .52), C(HIDE, 3), c.c)
    # The water runs off what has just come up: a few threads of it, no two as long, whitest where they reach the sea.
    run = rng(seed + 3).random(150)
    lane = np.clip(s * 149, 0, 149).astype(int)
    for i in np.nonzero(run < .13)[0]:
        thread = m & skin & (s < .74) & (np.abs(lane - i - ((a > 1.1) & (i % 2 > 0))) < 1) & (a > .5 + 5 * run[i])
        slid = (a * 6 + run[i] * 90 - turn * .8) % 5
        c.c = np.where(thread & (slid < 3.4), np.where(a > 1.25, WET, C(HIDE, 4)), c.c)
    c.outline()
    foams(c, m, up, turn, seed, old)
    if falls > 0:
        drips(c, m, blade, up, turn, falls, seed)
    return c


def whole(m, least):
    """A mask without its crumbs: what hangs together in fewer than `least` pixels is left out."""
    m = m & (move(m, 1, 0) | move(m, -1, 0)) & (move(m, 0, 1) | move(m, 0, -1))
    out, left = np.zeros_like(m), m.copy()
    while left.any():
        y, x = np.argwhere(left)[0]
        piece = np.zeros_like(m)
        piece[y, x] = True
        while True:
            more = grow(piece) & left
            if (more == piece).all():
                break
            piece = more
        left &= ~piece
        if piece.sum() >= least:
            out |= piece
    return out


def marks(c, m, skin, blade, s, a):
    """Eighty winters: the knobs of her head and the guard of her blowhole, three old teeth raked down her side, what grows on her."""
    def at(where, code):
        c.c = np.where(m & where, code, c.c)
    near = lambda s0, a0, ds, da: skin & (((s - s0) / ds) ** 2 + ((a - a0) / da) ** 2 < 1)
    for s0, a0 in ((.05, .5), (.082, .05), (.088, .95), (.115, .5)):
        at(near(s0 + .004, a0 + .14, .012, .24), C(HIDE, 0))
        at(near(s0, a0, .011, .2), C(HIDE, 2))
    at(near(BLOWHOLE + .014, .05, .02, .5), C(HIDE, 0))
    at(near(BLOWHOLE, -.05, .014, .42), C(HIDE, 3))
    for i, long in ((0, .3), (1, .4), (2, .22)):
        at(skin & (np.abs(s - .4 - .017 * i - (a - .7) * (.085 + .012 * i)) < .0042) & (np.abs(a - .72 + .07 * i) < long), C(HIDE, 3))
    for s0, a0, r in ((.2, .62, 1.), (.222, .9, .8), (.182, .95, .7), (.6, .55, .8), (.578, .8, .6)):
        at(near(s0, a0, .013 * r, .2 * r), C('pallor', 1))
        at(near(s0 - .003, a0 - .06, .009 * r, .13 * r), C('pallor', 3))
    for u0, v0 in ((-.9, .5), (.84, .62), (-.16, .3)):
        at(blade & (np.abs(s - u0) < .035) & (np.abs(a - v0) < .1), C('pallor', 3))


def foams(c, m, up, turn, seed, old):
    """Where she cuts the sea it is white, heaped before her and torn along her side. It is the sea's, not hers: from one drawing to the next she slides on past it."""
    edge = grow(m) & ~m
    low = np.full(m.shape, 1e9)
    for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
        low = np.minimum(low, np.where(move(m, dx, dy), move(np.where(m, up, 1e9), dx, dy, 1e9), 1e9))
    cut = edge & (low < 3) & ~move(m, 0, -1)
    h, w = m.shape
    past = 220 - STEP * turn
    n = noise(h, w + 220, 8, seed + 11, 4)[:, past:past + w]
    before = np.argwhere(cut.any(0))
    if len(before):
        n = n + .3 * np.clip(1 - np.abs(np.arange(w) - before[0][0] - 3) / 13, 0, 1)
    c.c = np.where(cut, np.where(n > .5, SPRAY, np.where(n > .36, LACE, -1)), c.c)
    if not old:  # so small a one makes little
        return
    thick = move(cut, 0, 1) & ~m & ~edge
    c.c = np.where(thick & (n > .6), np.where(n > .7, SPRAY, LACE), c.c)
    for down in (2, 3):  # what it leaves on the water beside her
        c.c = np.where(move(cut, 0, down) & ~m & ~edge & ~(thick & (n > .6)) & (np.abs(n - .57 - .09 * down) < .05), LACE, c.c)


def drips(c, m, blade, up, turn, falls, seed):
    """What falls from her tail, straight down to the sea under it: torn sheets first, close to the blades, then a drop here and there."""
    h, w = m.shape
    n, fine = noise(1, w, 7, seed + 5)[0], noise(1, w, 2.4, seed + 6)[0]
    r = rng(seed + 9).random(w)
    for x in range(w):
        ys = np.nonzero(m[:, x] & blade[:, x])[0]
        if not len(ys):
            continue
        y0, end = ys[-1] + 1, min(h - 3, int(round(ys[-1] + up[ys[-1], x] * UP)))
        if end <= y0 or m[min(y0 + 1, h - 1), x]:
            continue
        sheet = min(int((n[x] * .75 + fine[x] * .6 - 1.24 + falls * .85) * 26), end - y0)
        for y in range(y0, y0 + sheet):
            c.dot(x, y, C('ice', 3) if y < y0 + sheet * .4 else WET if fine[x] < .62 else SPRAY)
        if r[x] < .06 + .3 * falls:
            for k in range(1 + (falls > .4)):
                y = y0 + max(sheet, 0) + 1 + (turn * 5 + int(r[x] * 400) + k * 13) % max(end - y0, 6)
                for j in range(2):
                    if y + j < end and not m[y + j, x]:
                        c.dot(x, y + j, WET if j else LACE)
        if sheet > 3 and (x + turn) % 3:
            c.dot(x, end, SPRAY if x % 2 else LACE)


def under(sight, pales=-27, lost=-36):
    """How dark she makes the sea: 1 her thin parts and her edge, 2 her body, 3 the side of it turned from the light; 0 the sea.
    So far down she `pales`, and further she is `lost`."""
    m = (sight.near > -1e8) & (sight.up < 1.5)
    m = m | (move(m, 1, 0) & move(m, -1, 0)) | (move(m, 0, 1) & move(m, 0, -1))
    core = m & ~grow(~m) & (sight.what != 3)
    deep = tidy(np.where(sight.lit < .34, 3, 2), core, 2)
    dark = np.where(core, deep, np.where(m, 1, 0))
    return np.where(sight.up < lost, 0, np.where(sight.up < pales, np.minimum(dark, 1), dark))


# ---------------------------------------------------------------- her breath, and what she leaves

def breath(w, h, x, y, t, k=1., seed=4, opens=.11):
    """What she breathes out, `t` 0 to 1: drops by the hundred, thrown up at once in a narrow tree, that the wind takes as they slow and come apart."""
    c, r = Cel(w, h), rng(seed)
    yy, xx = np.mgrid[0:h, 0:w].astype(float)
    heap = np.zeros((h, w))
    for _ in range(int(190 * k + 14)):
        late, a, far, lasts, wide = r.random() ** 1.3 * .3, r.normal(0, opens), .22 + .78 * r.random() ** .9, .4 + .32 * r.random(), .8 + 1.3 * r.random()
        own = (t - late) / lasts
        if not 0 < own < 1:
            continue
        up = 1 - (1 - own) ** 3
        px = x + (np.sin(a) * 48 * far * up + 24 * own ** 1.8 * (.2 + .8 * far)) * k
        py = y - (np.cos(a) * 47 * far * up - 9 * own ** 2.8) * k
        size = wide * (.5 + .9 * own) * k ** .5 * (1 - 1.3 * max(own - .62, 0))
        heap += ((xx - px) / size) ** 2 + ((yy - py) / (size * 1.35)) ** 2 < 1
    m = whole((heap > 0) & (yy <= y), 2) if (heap > 0).any() else heap > 0
    heap = heap + 1.2 * (~move(m, 2, 2)) - 1.4 * (~move(m, -2, -2))
    tone = tidy(np.select([heap > 4.4, heap > 1.6], [2, 1], 0), m, 2)
    c.c = np.where(m, np.select([tone == 2, tone == 1], [SPRAY, WET], C('ice', 3)), -1)
    return c


def leaves(w, h, x, y, t, seed=6):
    """The ring over where she went down, `t` 0 to 1: water gone smooth, a pale lip round it in a few arcs, which the waves take back."""
    c = Cel(w, h)
    yy, xx = np.mgrid[0:h, 0:w].astype(float)
    far = np.hypot(xx - x, (yy - y) * 2.05) * (1 + .3 * (noise(h, w, 19, seed, 11) - .5))
    reach = 8 + 34 * (1 - (1 - t) ** 1.7)
    c.fill((far < reach) & (noise(h, w, 15, seed + 1, 4) > t * 1.5 - .75), 'floe', 2)
    for back, late, wide in ((0, 0., 1.1), (12, .16, .9), (22, .34, .8)):
        if t < late:
            continue
        old = (t - late) / (1 - late)
        lip = (np.abs(far - reach + back) < wide) & (noise(h, w, 11, seed + 2 + back, 4) > .4 + .4 * old)
        c.c = np.where(lip, LACE if back == 0 and old < .22 else C('water', 4) if old < .5 else C('water', 3), c.c)
    if t < .34:  # it still boils
        n = noise(h, w, 5, seed + 7 + int(t * 40), 2.4)
        c.c = np.where((far < reach * .9) & (n > .6 + t), LACE, c.c)
        c.c = np.where((far < reach * .75) & (n > .72 + t * 1.2), SPRAY, c.c)
    return c


# ---------------------------------------------------------------- the sheets

CALF = .3
ROLL = np.arange(-45, 150, STEP)
YOUNG = np.arange(-45, 155, STEP / CALF)


def seen(w, h, x, y, pose, *how, **more):
    sight = Sight(w, h, x, y)
    pose(sight, *how, **more)
    return sight


def shadow(sight, *deep):
    """How dark, as whale.gdshader reads it: in its red."""
    dark = under(sight, *deep)
    out = np.zeros((sight.h, sight.w, 4), np.uint8)
    out[..., 0], out[..., 3] = dark * 80, (dark > 0) * 255
    return Image.fromarray(out)


def drawn():
    """Every sheet: name -> (its drawings, where each hangs from)."""
    swim, roll = [seen(180, 90, 90, 38, swims, i / 8) for i in range(8)], [seen(180, 90, 90, 38, rolls, g) for g in ROLL]
    dive = [seen(94, 100, 42, 56, dives, .1 + .79 * (i + .5 * (i == 5)) / 23) for i in range(24)]  # the sixth a little late: edge on, her tail is a blot
    calf = [seen(60, 32, 30, 13, swims, i / 6, k=CALF, depth=-6.) for i in range(6)], [seen(60, 32, 30, 13, rolls, g, k=CALF) for g in YOUNG]
    return {
        'swim_under': ([shadow(s) for s in swim], (90, 38)),
        'north_under': ([shadow(seen(112, 132, 56, 54, swims, i / 8, NORTH)) for i in range(8)], (56, 54)),
        'roll_under': ([shadow(s) for s in roll], (90, 38)),
        'roll_over': ([over(s, i).image() for i, s in enumerate(roll)], (90, 38)),
        'dive_under': ([shadow(s, -11, -21) for s in dive], (42, 56)),
        'dive_over': ([over(s, i, falls=max(0., 1 - i / 15)).image() for i, s in enumerate(dive)], (42, 56)),
        'calf_swim_under': ([shadow(s) for s in calf[0]], (30, 13)),
        'calf_roll_under': ([shadow(s) for s in calf[1]], (30, 13)),
        'calf_roll_over': ([over(s, i, old=False).image() for i, s in enumerate(calf[1])], (30, 13)),
        'breath': ([breath(68, 60, 20, 55, (i + .6) / 12).image() for i in range(12)], (20, 55)),
        'calf_breath': ([breath(36, 26, 12, 23, (i + .6) / 8, .4, 9, .3).image() for i in range(8)], (12, 23)),
        'ring': ([leaves(100, 52, 50, 26, i / 9).image() for i in range(10)], (50, 26)),
    }


PER = 6

if __name__ == '__main__':
    # python whale.py --look OUT.png [sheet ...]: large, on the sea's own blue
    look = sys.argv[1:2] == ['--look']
    only = sys.argv[3 if look else 1:]
    os.makedirs(HERE, exist_ok=True)
    says, shown = {}, []
    for name, (frames, foot) in drawn().items():
        w, h = frames[0].size
        per = min(PER, len(frames))
        sheet = Image.new('RGBA', (per * w, -(-len(frames) // per) * h))
        for i, frame in enumerate(frames):
            on = np.array(frame)[..., 3] > 0
            assert not (on[:, :2].any() or on[:, -2:].any() or on[0].any() or on[-1].any() and not name.endswith('_under')), f'{name} {i} touches its edge'
            sheet.paste(frame, (i % per * w, i // per * h))
        says[name] = {'frames': len(frames), 'per': per, 'foot': list(foot)}
        if only and name not in only:
            continue
        if look:
            on = Image.new('RGB', sheet.size, (0x1f, 0x50, 0x78))
            px, code = np.array(on).astype(float), np.array(sheet)
            if name.endswith('_under'):
                for k, by in ((80, (.72, .8, .86)), (160, (.55, .65, .76)), (240, (.42, .54, .68))):
                    px[code[..., 0] == k] *= by
                on = Image.fromarray(px.astype(np.uint8))
            else:
                on.paste(sheet, (0, 0), sheet)
            shown.append(big(on, 2))
        else:
            sheet.save(os.path.join(HERE, name + '.png'))
    if look:
        out = Image.new('RGB', (max(i.width for i in shown), sum(i.height + 6 for i in shown)))
        y = 0
        for im in shown:
            out.paste(im, (0, y))
            y += im.height + 6
        out.save(sys.argv[2])
    else:
        with open(os.path.join(HERE, 'whale.json'), 'w') as f:
            f.write(json.dumps(says, indent='\t') + '\n')
