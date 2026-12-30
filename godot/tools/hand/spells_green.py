"""The forest's effects: bramble, roots, wasps, what mends as a wood does, and the tree that stands over whoever called it.

It is old and calm, and then suddenly enormous. Whatever grows comes out of the ground, thick at the foot and fine at the
tip, bark lit from the upper left, and goes back into it: nothing of it is born in the air. Pale blossom is kept for what
mends.
"""
import numpy as np
from kit import C, grow
from spells_dark import cut, disc, ribbon, rim, strip
from spells_fire import curve, ease

INKED = ('ink', 0)
BARK = [('oak', 0), ('oak', 1), ('oak', 2), ('oak', 3), ('oak', 4), ('oak', 5)]
GREEN = [('leaf', 1), ('leaf', 1), ('leaf', 2), ('leaf', 3), ('leaf', 4), ('leaf', 5)]
DEAD = [('umber', 0), ('umber', 0), ('umber', 1), ('umber', 2), ('umber', 2), ('umber', 3)]


def part(way, u0, u1, n=30):
    """The way from `u0` to `u1` of itself."""
    s, at = np.linspace(0, 1, len(way)), np.linspace(u0, u1, n)
    return np.stack([np.interp(at, s, way[:, 0]), np.interp(at, s, way[:, 1])], 1)


def limb(cel, way, w0, w1, tones=BARK, ends=True, power=.8):
    """A root, a cane, a trunk along `way`, `w0` px thick at its foot and `w1` at its tip. `ends`: inked there too, which a
    length of something longer is not."""
    wide = lambda u: w1 + (w0 - w1) * (1 - u) ** power
    m = ribbon(cel, way, wide)
    cel.fill(grow(m) if ends else ribbon(cel, way, lambda u: wide(u) + 2), *INKED)
    cel.fill(m, *tones[2])
    cel.fill(rim(m, 1, 1) if ends else ribbon(cel, way, wide, across=(.78, 1)) & m, *tones[1])
    if w0 > 5:  # the grain
        cel.fill(ribbon(cel, way, wide, across=(-.72, -.3)) & m, *tones[3])
        cel.fill(ribbon(cel, way, wide, across=(.2, .42)) & m, *tones[1])
    cel.fill(rim(m, -1, -1) if ends else ribbon(cel, way, wide, across=(-1, -.8)) & m, *tones[4 if w0 > 3 else 3])


def thorns(cel, way, many, long, tones=BARK, first=0):
    """Thorns up a cane, one side then the other."""
    d = np.gradient(way, axis=0)
    d /= np.hypot(*d.T)[:, None] + 1e-9
    for n in range(many):
        k = int((n + .7) / (many + .4) * (len(way) - 1))
        p, t = way[k], d[k]
        out = np.array([-t[1], t[0]]) * (1 if (n + first) % 2 else -1)
        m = cut(cel, [p - t * 1.5 + out * .4, p + t * 1.5 + out * .4, p + out * long + t * long * .5], .35)
        cel.fill(m & ~cel.a, *tones[5])


def leaf(cel, x, y, a, long, tone=3, ramp='leaf'):
    """One leaf from its stalk at (x, y), pointing toward `a`: its upper half in the light."""
    c, s = np.cos(a), np.sin(a)
    u = np.linspace(0, 1, 9)
    w = .3 * long * np.sin(np.pi * u ** .8)
    one, two = ([(x + c * long * k + v * s * o, y + s * long * k - v * c * o) for k, v in zip(u, w)] for o in (1, -1))
    cel.fill(cut(cel, one + two[::-1], .4), ramp, tone)
    cel.fill(cut(cel, one if c >= 0 else two, .4), ramp, tone + 1)


def clods(cel, u, bits, ground):
    """Earth thrown up: `bits` of (from, how far aside, how high, how big), `u` (0 to 1) of its flight."""
    if 0 < u < 1:
        for x, aside, high, big in bits:
            px, py = round(x + aside * u), round(ground - high * 4 * u * (1 - u))
            cel.rect(px, py, px + big, py + big, C('soil', 1))
            cel.rect(px, py, px + big - 1, py + big - 1, C('soil', 3))


def hole(cel, x, y, r, crust=1.):
    """The ground burst open, its crust pushed up all round."""
    cel.fill(disc(cel, x, y, r, r * .36), 'soil', 0)
    for n in range(8):
        a = 2 * np.pi * (n + .3) / 8
        px, py, s = x + r * np.cos(a), y + r * .36 * np.sin(a), (2.2 + n % 3 * .6) * crust
        if s > .8:
            m = cut(cel, [(px - s, py + s * .5), (px - s * .5, py - s * .8), (px + s * .6, py - s * .7), (px + s, py + s * .5)])
            cel.fill(m, 'soil', 2)
            cel.fill(rim(m, -1, -1), 'soil', 4)


def foliage(cel, masses, seed):
    """Leaves in `masses` of (x, y, r) that make one crown: scalloped, in clumps, each lit from the upper left."""
    dice, drawn = np.random.default_rng(seed), []
    for x, y, r in masses:
        if r > 1.6:
            m = disc(cel, x, y, r * .86, r * .7)
            for n in range(9):
                a = 2 * np.pi * (n + .7 * dice.random()) / 9
                m |= disc(cel, x + r * .74 * np.cos(a), y + r * .6 * np.sin(a), r * (.22 + .16 * dice.random()))
            drawn.append((x, y, r, m))
    if not drawn:
        return
    cel.fill(grow(np.any([m for *_, m in drawn], axis=0)), *INKED)
    for x, y, r, m in drawn:
        cel.fill(m, 'leaf', 1)
        cel.fill(m & disc(cel, x - r * .12, y - r * .16, r * .86, r * .68), 'leaf', 2)
        for n in range(max(4, int(r * 1.1))):
            a, far = 2 * np.pi * dice.random(), dice.random() ** .5 * .84
            dx, dy = far * np.cos(a), far * np.sin(a)
            lit, big = -(dx + dy * 1.2), max(1.6, min(3.4, r * .24))
            px, py = x + r * dx, y + r * .82 * dy
            cel.fill(m & disc(cel, px, py, big, big * .8), 'leaf', 1 if lit < -.45 else 2 if lit < 0 else 3)
            if lit > .05:
                cel.fill(m & disc(cel, px - big * .3, py - big * .35, big * .62, big * .46), 'leaf', 4)
            if lit > .7:
                cel.fill(m & disc(cel, px - big * .4, py - big * .5, big * .34, big * .26), 'leaf', 5)


def flower(cel, x, y, r, opened):
    """A pale flower seen from above and before, `opened` from a bud (0) to flat (1)."""
    if opened < .3:
        cel.fill(disc(cel, x, y, r * .3 + .6, r * .5 * (.4 + 2 * opened) + .6), 'leaf', 4)
        cel.fill(disc(cel, x, y - r * .3, r * .24 + .3, r * .24 + .3), 'petal', 3)
        return
    all_ = np.zeros_like(cel.a)
    petals = []
    for n in range(5):
        a = 2 * np.pi * (n / 5 + .05)
        m = disc(cel, x + r * .56 * opened * np.cos(a), y + r * .4 * opened * np.sin(a), r * .46, r * .36)
        petals.append(m)
        all_ |= m
    cel.fill(grow(all_), 'petal', 0)
    for n, m in enumerate(petals):
        cel.fill(m, 'petal', 3)
        cel.fill(rim(m, 1, 1), 'petal', 2)
        cel.fill(rim(m, -1, -1), 'petal', 4)
    cel.fill(disc(cel, x, y, max(1, r * .24), max(.8, r * .18)), 'crown', 3)


def wasp(cel, x, y, to, flap):
    """Eight pixels of bad temper and three of wing."""
    x, y = round(x), round(y)
    for n, tone in enumerate((('ink', 0), ('amber', 4), ('ink', 0), ('amber', 5), ('ink', 0))):
        cel.dot(x + (n - 2) * to, y, C(*tone))
    for n, tone in ((-1, ('amber', 3)), (0, ('ink', 0)), (1, ('amber', 4))):
        cel.dot(x + n * to, y + 1, C(*tone))
    for n, m in ((0, 1), (-1, 2), (-1, 1)) if flap else ((0, 1), (-1, 1), (-2, 1)):
        cel.dot(x + n * to, y - m, C('hoar', 3 if n else 2))


# ---- what bites ----
def bramble(cel, i, t):
    """Canes arch over whoever stands there, draw tight, and wither."""
    x, ground = 28, 44
    grown = (.4, .8, 1, 1, 1, 1, 1, 1, .8, .55, .3, .1)[i]
    tight = (1.06, 1.06, 1.04, .9, .78, .74, .76, .76, .8, .8, .8, .8)[i]
    tones = DEAD if i > 7 else BARK
    for n, (a, b, c, d, w) in enumerate((((49, 45), (58, 4), (24, -4), (10, 34), 3.4), ((6, 45), (-2, 2), (34, -2), (45, 36), 3.8), ((13, 47), (12, 22), (44, 18), (44, 47), 3.2))):
        way = curve(*[(x + (p - x) * tight, ground + (q - ground) * (tight if q < 40 else 1)) for p, q in (a, b, c, d)])
        way = part(way, 0, grown)
        limb(cel, way, w, 1.3, tones)
        thorns(cel, way, int(9 * grown), 3.6, tones, n)
        if 1 < i < 9:
            for k in (.3, .55, .8):
                p = way[int(k * 29)]
                leaf(cel, *p, -1.9 + n + 2.2 * k, 5 if i > 2 else 3, 3 if i < 7 else 2)
    clods(cel, (i + .6) / 6, ((6, -4, 10, 2), (9, 5, 7, 1), (48, 4, 11, 2), (44, -5, 8, 1), (15, -3, 6, 1)), ground + 1)


def root_grasp(cel, i, t):
    """Fingers of root come up all round and shut."""
    x, ground = 36, 56
    grown = (.0, .3, .7, 1, 1, 1, 1, 1, 1, .8, .5, .22, 0)[i]
    shut = (0, 0, 0, .15, .8, 1, .94, 1, 1, .8, .6, .5, .5)[i]
    fingers = (((23, 52), (13, 34), (15, 6), (31, 8), (36, 22), 5.4), ((50, 52), (61, 34), (59, 4), (43, 5), (38, 18), 5.6),
               ((12, 58), (1, 38), (4, 16), (18, 14), (33, 33), 7.4), ((60, 58), (71, 38), (68, 18), (55, 15), (40, 32), 7.6))
    for a, *_ in fingers:
        if i < 12:
            hole(cel, a[0], a[1], (3, 5, 6, 6)[min(i, 3)] * (1 if i < 9 else .7), 1 if i < 11 else .5)
    if grown:
        for a, b, c, wide, closed, w in fingers:
            tip = np.array(wide) + (np.array(closed) - wide) * shut
            bend = np.array(c) + (np.array(((c[0] + x) / 2, c[1] + 4)) - c) * shut * .5
            way = part(curve(a, b, bend, tip), 0, grown)
            limb(cel, way, w * (.7 + .3 * grown), 1.4)
            for k, side in ((.3, 1), (.52, -1)):  # knuckles, each with a hair of root
                if grown > k:
                    p = way[int(k / grown * 29)]
                    cel.fill(disc(cel, p[0] - .6, p[1] - .6, w * .28), *BARK[4])
    clods(cel, (i - .4) / 7, ((12, -6, 16, 2), (15, 5, 11, 1), (60, 6, 17, 2), (55, -5, 12, 1), (23, -2, 9, 1), (50, 3, 8, 1)), ground)


def unseen(a, off, r=9):
    """What stands right behind the hero, `off` px aside at the angle `a` of a ring: they hide it (it is laid over them)."""
    return np.sin(a) < 0 and abs(off) < r


ORBITS = [(np.random.default_rng(5).random((30, 7)) - .5) * 2][0]


def wasps(cel, i, t):
    for n in range(7):
        a, b, r, s, p, q, to = ORBITS[n]
        u = 2 * np.pi * (t + p)
        wasp(cel, 16 + 6 * a + (5 + 3 * abs(r)) * np.sin(u), 16 + 6 * b + (4 + 2 * abs(s)) * np.cos(u * (1 if n % 2 else 2) + q), 1 if np.cos(u) > 0 else -1, (i + n) % 2)


def stung(cel, i, t):
    """They have found somebody."""
    out = 1 + max(0, i - 5) * .22
    for n in range(8 if i < 6 else 8 - 2 * (i - 5)):
        a, b, r, s, p, q, to = ORBITS[n + 8]
        u = 2 * np.pi * (t * 1.4 + p)
        wasp(cel, 21 + (11 + 3 * a) * out * np.sin(u), 21 + (10 + 4 * b) * out * np.cos(u + q * 1.4), 1 if np.cos(u) > 0 else -1, (i + n) % 2)
    for first, x, y, dx, dy in ((0, 16, 17, -1, -1), (2, 26, 22, 1, 0), (4, 18, 28, -1, 1)):  # a prick, and it smarts
        if 0 <= i - first < 2:
            for k in (1, 2, 3) if i == first else (3, 4):
                cel.dot(x + dx * k * 1.4, y + dy * k * 1.4, C(*(('hoar', 5) if k < 3 else ('red', 3))))
            cel.fill(disc(cel, x, y, 1.6 if i == first else 1), *(('hoar', 5) if i == first else ('red', 3)))


def swarm(cel, i, t):
    """Wasps. Many."""
    for n in range(24):
        a, b, r, s, p, q, to = ORBITS[n]
        turns = 1 if n % 3 else 2
        u = 2 * np.pi * (turns * t * (1 if to > 0 else -1) + p)
        x, y = 48 + 26 * a + (10 + 6 * abs(r)) * np.sin(u), 28 + 13 * b + (6 + 3 * abs(s)) * np.sin(2 * u + 6 * q)
        if n < 6:  # the far ones
            cel.dot(x, y, C('ink', 0))
            cel.dot(x + 1, y, C('amber', 2))
        else:
            wasp(cel, x, y, 1 if np.cos(u) * to > 0 else -1, (i + n) % 2)


def spike(cel, x, ground, tip, w, k, bow=6, tones=BARK):
    """A great thorn of root out of the ground, `k` of its height."""
    if k > .06:
        way = part(curve((x, ground + 1), (x - bow, ground - (ground - tip[1]) * .5), tip), 0, k)
        limb(cel, way, w * (.6 + .4 * k), .8, tones, power=1)


def root_spike(cel, i, t):
    x, ground = 21, 42
    k = (.2, .85, 1.05, 1, 1, .9, .6, .25, 0)[i]
    hole(cel, x - 1, ground, (5, 7, 8, 8, 8, 8, 7, 5, 3)[i], 1 if i < 7 else .6)
    spike(cel, x - 7, ground, (3, 22), 4.4, max(0, k - .1), 1)
    spike(cel, x + 7, ground, (37, 25), 4, max(0, k - .15), -2)
    spike(cel, x, ground, (26, 5), 8, k, 7)
    clods(cel, (i + .5) / 6, ((14, -8, 16, 2), (20, 2, 22, 1), (27, 8, 15, 2), (24, 5, 9, 1)), ground)


def forest_spire(cel, i, t):
    """The ground swells, a breath; then a whole tree stands up through whoever was on it."""
    x, ground = 42, 124
    if i < 2:
        for r, tone in ((12 + 5 * i, 0), (10.6 + 5 * i, 2), (8 + 4 * i, 3)):
            cel.fill(disc(cel, x - (tone > 2) * 2, ground, r, r * (.34 + .16 * i)) & (np.arange(cel.h)[:, None] < ground + 3 + i), 'soil', tone)
        for a in (-1, 0, 1):
            cel.line(x + a * 3, ground - 2 - i * 2, x + a * (8 + 3 * i), ground - 1 + abs(a) * 2, C('soil', 0))
    k = (0, 0, .5, 1, 1.05, 1.02, 1, .96, .74, .46, .2, 0)[i]
    if i > 1:
        hole(cel, x, ground, (15, 17, 18, 18)[min(i - 2, 3)] * (1 if i < 9 else .75), 1.5 if i < 10 else .8)
    if k:
        for sx, tx, ty, w in ((-13, 14, 96, 6), (13, 71, 92, 6), (-7, 20, 72, 7), (8, 63, 66, 7)):  # its claws
            spike(cel, x + sx, ground + 2, (tx, ty), w, max(0, min(1, k * 1.15 - .15)), -8 if sx < 0 else 8)
        high = 108 * k
        s = np.linspace(0, 1, 60)
        strands = []
        for j in range(3):
            a = 2 * np.pi * (1.35 * s * k + j / 3) + .5
            strands.append((np.stack([x + (8.5 * (1 - s) ** .8 + .4) * np.sin(a) + 3 * np.sin(s * 3.2), ground + 1 - high * s], 1), np.cos(a)))
        pieces = [(depth[m + 2], way[m:m + 7], s[m]) for way, depth in strands for m in range(0, 54, 3)]
        for depth, way, u in sorted(pieces, key=lambda p: p[0]):  # three stems wound together
            w = 10 * (1 - u) ** .75 + 1.2
            limb(cel, way, w, max(1.1, w - 1), BARK if depth > -.4 else [BARK[0], BARK[0], BARK[1], BARK[2], BARK[2], BARK[3]], ends=False)
    r = (0, 0, 0, 0, .5, 1.04, 1, .8, .45, 0, 0, 0)[i]
    foliage(cel, [(x + dx + 2, ground - dy * min(k, 1), big * r) for dx, dy, big in ((0, 88, 15), (-19, 82, 12), (20, 80, 12), (3, 102, 13), (-13, 97, 11), (17, 95, 11), (-30, 74, 7), (31, 72, 7), (-7, 76, 9), (9, 74, 8))], 40)
    for n in range(12):  # its leaves come down
        u = (i - 4 - n * .22) / 5.5
        if 0 < u < 1:
            a, b, *_ = ORBITS[n]
            leaf(cel, x + 30 * a * (.5 + .5 * u) + 3 * np.sin(6 * u + n), ground - 96 + 14 * b + 88 * u, .6 + 2 * np.sin(5 * u + n), 5, 3)
    clods(cel, (i - 1.6) / 6, ((30, -20, 34, 3), (36, -10, 48, 2), (42, 4, 56, 2), (50, 12, 44, 3), (56, 20, 28, 2), (34, -16, 18, 2)), ground)


# ---- the vine that leaps ----
def vine_arc(cel, i, t):
    """Two tendrils plaited, leaves on both: laid end to end by the game (SkillArc)."""
    x = np.linspace(-20, 84, 120)
    taut = (1, 1, 1, .4, .35, .7, 1, 1)[i]
    tones = GREEN if i < 5 else DEAD
    gone = (0, 0, 0, 0, 0, .1, .45, .75)[i]
    for j in (0, 1):
        y = 12 + 3.4 * taut * np.sin(2 * np.pi * (x / 32 + j / 2))
        for m in range(0, 112, 6):
            if ((m * 7 + j * 31) % 19) / 19 >= gone:
                limb(cel, np.stack([x[m:m + 8], y[m:m + 8]], 1), 3, 3, tones, ends=gone > .3)
    if i < 7:
        for n in range(-1, 5):
            for j in (0, 1):
                a = (-1.1 if j else 1.1) + (.5 if n % 2 else 0)
                leaf(cel, n * 16 + 8 * j + 4, 12 + (-2 if j else 2), a, 6 if i < 6 else 4, 3 if i < 5 else 2)


def vine_bite(cel, i, t):
    """It winds round them twice, pulls, and what it takes goes home."""
    x, ground = 23, 44
    grown = (.35, .75, 1, 1, 1, 1, .7, .35, 0, 0)[i]
    r = (15, 15, 14, 10.5, 9.5, 10, 13, 16, 0, 0)[i]
    s = np.linspace(0, 1, 90)
    a = 2 * np.pi * 2.6 * s + 2.4
    way = np.stack([x + r * (1 - .25 * s) * np.sin(a), ground - 2 - 32 * s + 3.4 * np.cos(a)], 1)
    before = np.flatnonzero((np.cos(a) > -.3) & (s < grown))
    for turn in np.split(before, np.flatnonzero(np.diff(before) > 1) + 1):  # what passes before them; the rest is behind
        if len(turn) > 3:
            u = s[turn[0]]
            limb(cel, way[turn], 4.8 - 2.2 * u, 3.8 - 2.2 * u, GREEN if i < 6 else DEAD)
    for n, u in enumerate((.1, .27, .44, .6, .78, .94)):
        if u < grown and i < 8:
            p = way[int(u * 89)]
            leaf(cel, *p, (-.6, -2.4, .5, -2.8, -.9, -2)[n], (4, 6, 7, 7, 6, 5, 4, 3)[i], 3 if i < 6 else 2)
    for n in range(7):
        u = (i - 3.4 - n * .5) / 4.5
        if 0 < u < 1:
            aa = 2 * np.pi * n / 7
            px, py = round(x + (9 + 8 * u) * np.cos(aa)), round(ground - 16 + 6 * np.sin(aa) - 22 * u)
            cel.rect(px, py, px + (u < .6), py + 1, C('leaf', 6 if u < .5 else 5))


def thorn_storm(cel, i, t):
    """It gathers at the feet, whips once round, and there is a hedge where there was none, still leaning as it ran."""
    x, ground, many = 48, 54, 14
    r = (10, 15, 23, 31, 34, 34, 34, 34, 33, 33, 32)[i]
    turn = (0, .6, 1.6, 2.6, 2.9, 2.96, 2.96, 2.96, 2.96, 2.96, 2.96)[i]
    k = (.4, .6, .85, 1.1, 1.1, 1.03, 1, .96, .74, .42, .14)[i]
    if 0 < i < 4:  # the whip of it
        for j in range(3):
            a = turn + 2 * np.pi * j / 3 + np.linspace(-1.5, 0, 24)
            rr = r * np.linspace(.75, 1, 24)
            limb(cel, np.stack([x + rr * np.cos(a), ground - 5 + .42 * rr * np.sin(a)], 1), 1.4, 4.6, GREEN)
    ring = sorted(((turn + 2 * np.pi * j / many, j) for j in range(many)), key=lambda q: np.sin(q[0]))
    for a, j in ring:
        c, s = np.cos(a), np.sin(a)
        near = .8 if j % 2 else 1
        px, py = x + r * near * c, ground + .44 * r * near * s
        if unseen(a, px - x, 10):
            continue
        tall, run = (20 if j % 2 else 29) * k * (1 - .5 * max(0, s)), 9 if i > 3 else 13  # those before the hero lean to us
        tip = (np.clip(px + (7 * c - run * s) * min(1, k), 3, 93), py - tall + .3 * run * c)
        if i > 3:
            hole(cel, px, py, 4 if i < 9 else 3, .8)
        spike(cel, px, py, tip, (6 if j % 2 else 8) if i > 2 else 5, 1, 4 * s - 4 * c, BARK if i < 9 else DEAD)
    for n in range(14):  # leaves torn off
        u = (i - 1 - n * .2) / 7
        if 0 < u < 1:
            a, far = turn + 2 * np.pi * n / 14 + u * 1.3, 14 + 28 * ease(u)
            leaf(cel, x + far * np.cos(a), ground - 8 + .42 * far * np.sin(a) - 14 * np.sin(np.pi * u), a + 2.2, 5, 3 if u < .6 else 2)


def thorns_in(cel, i, t):
    """Four, from wherever they stood."""
    for n, (x, y, a, long) in enumerate(((20, 20, -2.6, 12), (32, 22, -.55, 13), (21, 31, 2.6, 11), (30, 33, .8, 11))):
        u = i - n * .5
        if u < 0 or i > 6:
            continue
        far, c, s = (9, 1, 0, 0, 0, 1, 2)[min(int(u), 6)], np.cos(a), np.sin(a)
        tip = np.array((x + c * far, y + s * far + max(0, i - 4) * 2.5))
        limb(cel, part(np.array([tip + (c * long, s * long), tip + (c * long / 2 - s * 2, s * long / 2 + c * 2), tip]), 0, 1), 5, .7, BARK if i < 5 else DEAD, power=1)
        if 1 <= u < 2.2:
            for b in (a + 2.4, a + 3.1, a + 3.9):
                cel.line(tip[0] + 2 * np.cos(b), tip[1] + 2 * np.sin(b), tip[0] + 4 * np.cos(b), tip[1] + 4 * np.sin(b), C('hoar', 5))
    if i > 5:
        for n in range(5):
            leaf(cel, 14 + 5 * n, 32 + (n * 5) % 8 + 2 * (i - 5), n, 4, 2)


def roots_run(cel, i, t):
    """Roots run out from the feet under the turf, and lift it."""
    x, ground = 48, 32
    dice = np.random.default_rng(12)
    to = (.35, .7, .95, 1, 1, 1, 1, 1, 1, 1)[i]
    since = (0, 0, 0, 0, .1, .25, .42, .6, .78, .92)[i]
    ways = []
    for n in range(9):
        a = 2 * np.pi * (n + .22 + .2 * dice.random()) / 9
        long = 45 * (.8 + .2 * dice.random())
        u = np.linspace(0, 1, 30)
        off = 3.2 * np.sin(u * 7 + n * 2.1) * u
        ways.append(np.stack([x + (5 + (long - 5) * u) * np.cos(a) - off * np.sin(a), ground + .6 * ((5 + (long - 5) * u) * np.sin(a) + off * np.cos(a))], 1))
    for n, way in sorted(enumerate(ways), key=lambda w: w[1][-1, 1]):
        if to - since > .06:
            limb(cel, part(way, since, to), 5 * (1 - .5 * since), 1.2)
            for k in (.35, .6, .85):  # the turf it lifts
                if since < k < to:
                    p = way[int(k * 29)]
                    cel.fill(disc(cel, p[0] + 1, p[1] + 2.4, 2.2, 1), 'soil', 3)
    clods(cel, (i + .5) / 6, ((40, -14, 14, 2), (54, 13, 15, 2), (46, -4, 19, 1), (52, 20, 9, 1), (43, -22, 9, 1)), ground)


# ---- what mends ----
def brier(w, ground, canes):
    """Canes that have a foe by the feet for as long as it is slowed: out of the ground on one side, over the feet and in again
    on the other. They draw tight now and then; the ice's is `spells_frost.rime`."""
    def one(cel, i, t):
        pull = (0, 0, 0, .8, 1.8, 1.4, .6, 0, 0, 0, 0, 0)[i]
        for n, (x0, y0, x1, y1, tall, thick) in enumerate(canes):
            a, d = np.array((w / 2 + x0, ground + y0)), np.array((w / 2 + x1, ground + y1))
            lean = (d[0] - a[0]) * .1
            way = curve(a, (a[0] - lean, a[1] - tall + pull), (d[0] + lean, d[1] - tall - 1 + pull), d)
            limb(cel, way, thick, 1.3)
            wood = ribbon(cel, way, lambda u: 1.3 + (thick - 1.3) * (1 - u) ** .8)
            step = np.gradient(way, axis=0)
            step /= np.hypot(*step.T)[:, None] + 1e-9
            many = max(3, round(abs(x1 - x0) / 4))
            for m in range(many):
                k = int((m + .6) / many * (len(way) - 1))
                out = np.array((-step[k][1], step[k][0])) * (1 if (m + n) % 2 else -1)
                hook = cut(cel, [way[k] - step[k] * 1.4, way[k] + step[k] * 1.4, way[k] + out * (thick / 2 + 3) + step[k] * 1.2], .3) & ~wood
                cel.fill(grow(hook) & ~cel.a, *INKED)
                cel.fill(hook, *BARK[3 if m % 3 else 4])
            for k, turn in ((.3, -2.2), (.72, -.8)):
                x, y = way[int(k * (len(way) - 1))]
                a0 = turn + (.7 if n % 2 else 0) + .2 * np.sin(2 * np.pi * t + 2 * n + 5 * k)
                leaf(cel, x, y, a0, thick + 2.6, 2)
            for x, y in (a, d):  # the earth it broke
                cel.fill(disc(cel, x, y + 1, 2.6, 1.2), 'umber', 0)
                cel.fill(disc(cel, x - .5, y + .4, 1.5, .7), 'umber', 1)
    return one


def regrowth(cel, i, t):
    """A ring of shoots comes up round the feet, opens, and lets its leaves go up round whoever stands in it."""
    x, ground = 30, 54
    k = (.25, .55, .85, 1, 1.04, 1, 1, .8, .5, .2, 0, 0)[i]
    for n, a in sorted(enumerate(2 * np.pi * np.arange(11) / 11 + .2), key=lambda p: np.sin(p[1])):
        px, py, high = x + 22 * np.cos(a), ground + 7.4 * np.sin(a), (13 + 4 * np.sin(n * 2.3)) * k
        if high > 1.5 and not unseen(a, px - x, 7):
            way = curve((px, py), (px + 1, py - high * .7), (px + 6 * np.cos(a) * k, py - high))
            limb(cel, way, 2.2, 1, [('leaf', 1), ('leaf', 2), ('leaf', 3), ('leaf', 4), ('leaf', 5), ('leaf', 5)], power=1)
            if 1 < i < 9:
                leaf(cel, *way[17], -.5, 5 * k, 4)
                leaf(cel, *way[14], -2.7, 5 * k, 3)
    for n in range(10):
        u = (i - 2 - n * .45) / 5.5
        if 0 < u < 1:
            a = 2 * np.pi * (n * .31 + .9 * u)
            leaf(cel, x + 17 * np.cos(a), ground - 6 - 42 * u + 4 * np.sin(a), a + 2, 2.5 + 4 * np.sin(np.pi * u), 5 if u > .3 else 4)


def regrowing(cel, i, t):
    """Leaves going up round somebody who is mending."""
    for n in range(6):
        u = (t + n / 6) % 1
        a = 2 * np.pi * (1.5 * u + n * .5)
        leaf(cel, 22 + 14 * np.cos(a), 46 - 38 * u + 3.6 * np.sin(a), a + 2, 1.5 + 4.5 * np.sin(np.pi * u), 5 if n % 2 else 4)


def blossoms(cel, i, t):
    """Flowers open one after the other all the way round, and give up their petals."""
    x, ground, many = 42, 58, 10
    for n, a in sorted(enumerate(2 * np.pi * np.arange(many) / many - 1.4), key=lambda p: np.sin(p[1])):
        opened = np.clip((i + .6 - n * .28) / 2.6, 0, 1)
        gone = np.clip((i - 6 - n * .2) / 3, 0, 1)
        px, py = x + 32 * np.cos(a), ground + 9.5 * np.sin(a)
        if opened and gone < 1 and not unseen(a, px - x):
            for s in (-1, 1):
                leaf(cel, px, py + 1, np.pi / 2 - s * 1.25, 6 * opened * (1 - .5 * gone), 3)
            flower(cel, px, py - 2 * opened, 6.4 * (.5 + .5 * opened) * (1 - gone * .6), opened)
        for m in range(3):
            u = (i - 4 - n * .22 - m * .9) / 5.5
            if 0 < u < 1:
                b = a + 1.5 * u + m * .5
                qx, qy = x + (32 - 14 * u) * np.cos(b), py - 4 - (46 - 7 * m) * u
                cel.rect(round(qx), round(qy), round(qx) + (u < .75), round(qy) + ((n + i) % 2 if u < .5 else 0), C('petal', 4 if (n + m) % 2 else 3))


CROWN = ((48, 21, 19), (28, 25, 16), (69, 25, 16), (14, 37, 11), (83, 37, 11), (36, 13, 11), (61, 12, 11), (38, 38, 12), (59, 39, 12), (22, 45, 9), (76, 46, 9))


def world_tree(cel, i, t):
    """An old tree, hollow at the foot, and whoever called it stands in the hollow: six frames to grow, the rest to stand."""
    x, ground = 48, 132
    turn = 2 * np.pi * max(0, i - 6) / 8
    k = (.3, .58, .86, 1, 1, 1)[i] if i < 6 else 1
    r = (0, 0, 0, .5, .88, 1.05)[i] if i < 6 else 1
    sides = []
    for a in (-1, 1):
        for dx, dy, w in ((-13, 7, 6), (8, 7, 4), (-4, 9, 5)):  # its feet
            limb(cel, part(curve((x + a * 29, ground - 16), (x + a * 30, ground), (x + a * (29 - dx), ground + dy)), 0, min(1, k * 1.4)), w + 2, 1.2)
        sides.append(part(curve((x + a * 30, ground + 1), (x + a * 35, 104), (x + a * 24, 84), (x + a * 5, 74), (x + a * 6, 34)), 0, k, 60))
        if i > 2:
            for p, b, c, w in (((14, 82), (30, 76), (33, 50), 6), ((6, 62), (20, 54), (24, 36), 6), ((29, 104), (40, 96), (41, 82), 4)):
                limb(cel, curve(*((x + a * q, y) for q, y in (p, b, c))), w, 1.8)
    for way in sides:  # one bark: inked round both, then laid
        cel.fill(grow(ribbon(cel, way, lambda u: 8 + 7 * (1 - u) ** .7)), *INKED)
    for way in sides:
        limb(cel, way, 15, 8, ends=False, power=.7)
    if i > 1:
        for px, py, w in ((20, 112, 3), (73, 100, 2.6), (42, 62, 2.4)):  # knots, and moss where the rain comes from
            cel.fill(disc(cel, px, py, w, w * 1.3), *BARK[1])
            cel.fill(disc(cel, px + .4, py + .4, w * .5, w * .7), *BARK[0])
        for px, py, w in ((14, 124, 3), (13, 118, 2), (28, 88, 3), (32, 84, 2), (67, 122, 2.4), (40, 72, 2)):
            cel.fill(disc(cel, px, py, w, w * .7) & cel.a, 'leaf', 3)
            cel.fill(disc(cel, px - .6, py - .6, w * .5, w * .4) & cel.a, 'leaf', 4)
    if i > 3:
        for n, (px, long) in enumerate(((30, 16), (37, 9), (59, 12), (66, 19), (14, 10), (84, 12))):  # what hangs from it
            sway = 1.4 * np.sin(turn + n)
            way = curve((px, 44), (px, 44 + long * .6), (px + sway, 46 + long))
            for q in way[::2]:
                cel.dot(*q, C('leaf', 2 if n % 2 else 3))
            cel.rect(round(way[-1][0]), round(way[-1][1]), round(way[-1][0]) + 1, round(way[-1][1]) + 1, C('petal', 3))
    foliage(cel, [(cx + round(.8 * np.sin(turn + n)), cy + round(.6 * np.sin(turn + 2 * n + 1)), big * r) for n, (cx, cy, big) in enumerate(CROWN)], 9)
    if i > 3:
        for n, (px, py) in enumerate(((40, 15), (55, 25), (47, 32), (18, 24), (27, 34), (73, 21), (80, 34), (32, 9), (65, 9), (10, 38), (87, 40), (60, 15), (36, 28), (64, 36), (43, 42), (24, 17), (52, 8), (75, 45), (20, 45))):
            px += round(.8 * np.sin(turn + n % 11))
            for m, (dx, dy) in enumerate(((0, 0), (1, 0), (0, 1), (-1, 0), (2, 1), (1, -1))[:3 if i == 4 else 4 + n % 3]):
                cel.dot(px + dx, py + dy, C('petal', (4, 3, 3, 4, 2, 4)[m]))
    if i > 5:
        for n in range(9):  # petals come down, and light goes up
            u = ((i - 6) / 8 + n * .37) % 1
            px, py = 14 + 8.6 * n + 3 * np.sin(2 * np.pi * u + n), 50 + 76 * u
            cel.rect(round(px), round(py), round(px) + 1, round(py) + (n % 2), C('petal', 4 if n % 3 else 3))
        for n in range(7):
            u = ((i - 6) / 8 + n * .29) % 1
            cel.rect(33 + 5 * n, round(126 - 52 * u), 33 + 5 * n, round(126 - 52 * u) + (u < .6), C('leaf', 6 if u < .7 else 5))
    clods(cel, (i + .5) / 5, ((19, -8, 18, 2), (24, 6, 26, 2), (73, -6, 24, 2), (77, 9, 19, 2)), ground)


SPELLS = {
    'bramble': strip(56, 52, 12, bramble, fps=15, glow=False, at=[28, 30], ground=14, strikes=2),
    'root_grasp': strip(72, 66, 13, root_grasp, fps=15, glow=False, at=[36, 42], ground=14, strikes=3),
    'wasps': strip(32, 32, 6, wasps, fps=14, loop=True, glow=False, at=[16, 16]),
    'stung': strip(42, 42, 9, stung, fps=14, glow=False, at=[21, 21]),
    'swarm': strip(96, 56, 12, swarm, fps=13, loop=True, glow=False, at=[48, 38]),
    'root_spike': strip(42, 50, 9, root_spike, fps=15, glow=False, at=[21, 28], ground=14, strikes=1),
    'forest_spire': strip(84, 136, 12, forest_spire, fps=18, glow=False, at=[42, 110], ground=14, strikes=3),
    'vine_arc': strip(64, 24, 8, vine_arc, fps=16, glow=False, at=[0, 12], strikes=2),
    'vine_bite': strip(46, 52, 10, vine_bite, fps=15, glow=False, at=[23, 30], ground=14, strikes=2),
    'thorn_storm': strip(96, 80, 11, thorn_storm, fps=16, glow=False, at=[48, 38], ground=14, strikes=3),
    'thorns_in': strip(52, 52, 8, thorns_in, fps=15, glow=False, at=[26, 26]),
    'roots_run': strip(96, 64, 10, roots_run, fps=16, glow=False, at=[48, 18], ground=14, strikes=3),
    'regrowth': strip(60, 68, 12, regrowth, fps=14, glow=False, at=[30, 43], ground=11),
    'regrowing': strip(44, 54, 12, regrowing, fps=10, loop=True, glow=False, at=[22, 35], ground=11),
    'brier': strip(40, 28, 12, brier(40, 19, ((-14, 0, 6, 1.6, 12, 2.4), (14, .6, -7, 3, 13, 2.6), (-9, 4.6, 12, 4.4, 7.4, 2))), fps=9, loop=True, glow=False, at=[20, 13], ground=6),
    'brier_wide': strip(76, 42, 12, brier(76, 29, ((-31, -1, -2, 2, 19, 3.2), (32, 0, 1, 3.4, 20, 3.4), (-15, 1, 17, 2.6, 15, 3), (-24, 6, 6, 7, 10, 2.6), (26, 6, -2, 8.4, 9, 2.4))), fps=9, loop=True, glow=False, at=[38, 23], ground=6),
    'blossoms': strip(84, 74, 12, blossoms, fps=13, glow=False, at=[42, 47], ground=11),
    'world_tree': strip(96, 144, 14, world_tree, fps=8, loop=True, glow=False, at=[48, 128], sheer=.9, rests=6),
}
