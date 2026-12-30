"""The storm's effects: what comes down from the sky, what leaps from one foe to the next, the cloud that takes a side.

Lightning is a blade, not a tube: it has corners, one side thicker than the other, and it is there at once. White at the
heart, gold, violet at the edge. It is lit two or three frames and never lit again on the same spot: nothing flickers. What
it leaves crawls off over the ground and goes out.
"""
import numpy as np
from PIL import Image, ImageDraw
from kit import C, Cel, grow
from spells_dark import FINE, disc, strip
from spells_fire import SMOKE, ball, bands, deep, ease, lick

EDGE, GOLD, PALE, WHITE = ('umbra', 2), ('crown', 3), ('flame', 4), ('hoar', 5)
CLOUD = [('regal', 0), ('regal', 1), ('regal', 2), ('regal', 3), ('regal', 4)]


def shapes(cel, polys, keep=.5):
    """The pixels these polygons fill together."""
    im = Image.new('L', (cel.w * FINE, cel.h * FINE))
    d = ImageDraw.Draw(im)
    for pts in polys:
        d.polygon([(x * FINE, y * FINE) for x, y in pts], fill=1)
    return np.asarray(im).reshape(cel.h, FINE, cel.w, FINE).mean((1, 3)) >= keep


def way_of(a, b, elbows, swing, seed):
    """The way lightning goes from `a` to `b`: long and short legs, all corners."""
    dice = np.random.default_rng(seed)
    a, b = np.array(a, float), np.array(b, float)
    across = np.array([-(b - a)[1], (b - a)[0]]) / max(np.hypot(*(b - a)), 1)
    at = np.sort(np.concatenate([[0, 1], (np.arange(1, elbows + 1) + .7 * (dice.random(elbows) - .5)) / (elbows + 1)]))
    side = [0, *(swing * (1 if j % 2 else -1) * (.45 + .75 * dice.random()) for j in range(elbows)), 0]
    return np.array([a + (b - a) * t + across * s for t, s in zip(at, side)])


def bolt(cel, way, w0, w1, tones=(EDGE, GOLD, PALE, WHITE), swell=.3, far=False):
    """Lightning along `way`, `w0` px wide where it starts and `w1` where it ends, its corners sharp. `far`: it comes from
    so high that it is a hair up there."""
    way = np.array(way, float)
    n = way[-1] - way[0]
    n = np.array([-n[1], n[0]]) / max(np.hypot(*n), 1)
    wide = np.linspace(w0, w1, len(way)) * (1 + swell * np.where(np.arange(len(way)) % 2, 1, -1))
    if far:
        wide *= np.clip(.1 + 2.6 * np.linspace(0, 1, len(way)), 0, 1)
    for tone, share, more in zip(tones, (1, 1, .86, .5), (2.1, .5, -.5, -.6)):
        half = np.maximum(wide * share + more, .55 if tone != WHITE else 0) / 2
        shift = .16 * wide * (1 - share)  # its heart lies to one side
        polys = []
        for k in range(len(way) - 1):
            p, q, a, b = way[k] - n * shift[k], way[k + 1] - n * shift[k + 1], half[k], half[k + 1]
            polys.append([p - n * a, p + n * a, q + n * b, q - n * b])
        cel.fill(shapes(cel, polys, .45), *tone)


def hair(cel, way, tone=PALE, edge=EDGE, part=(0, 1)):
    """What is left of a bolt: one pixel of light, violet either side, `part` of its way."""
    way = np.array(way, float)
    one = Cel(cel.w, cel.h)
    long = np.concatenate([[0], np.cumsum(np.hypot(*np.diff(way, axis=0).T))])
    for u in np.arange(part[0] * long[-1], part[1] * long[-1], .4):
        one.dot(np.interp(u, long, way[:, 0]), np.interp(u, long, way[:, 1]), 0)
    if edge:
        cel.fill(grow(one.a) & ~cel.a, *edge)
    cel.fill(one.a, *tone)


def crawl(cel, x, y, near, far, k, seed, many=5, flat=.36, tone=PALE):
    """Arcs that run off over the ground from (x, y), each on its own way between `near` and `far`, `k` (0 to 1) of it gone."""
    dice = np.random.default_rng(seed)
    for n in range(many):
        a = 2 * np.pi * (n + .3 + .4 * dice.random()) / many
        long = (far - near) * (.65 + .35 * dice.random())
        r0, r1 = near + long * max(0, k * 1.2 - .2), near + long * min(1, .5 + k)
        if r1 - r0 < 3:
            continue
        p, q = ((x + r * np.cos(a), y + r * flat * np.sin(a)) for r in (r0, r1))
        hair(cel, way_of(p, q, 2 if r1 - r0 > 9 and abs(np.cos(a)) > .5 else 1, 2.2, seed * 7 + n), tone, EDGE if k < .7 else None)


def glare(cel, x, y, r, flat=.34):
    """The light where it strikes the ground."""
    d = 1 - np.hypot((np.arange(cel.w)[None] - x) / r, (np.arange(cel.h)[:, None] - y) / (r * flat))
    for tone, mark in ((EDGE, 0), (GOLD, .2), (PALE, .46), (WHITE, .7)):  # little white: by night many at once would blind
        cel.fill(d > mark, *tone)


def sparks(cel, x, y, i, bits, ground):
    """(how far, how high, how long they last): thrown, white then gold then violet, each a dash along its way."""
    for far, high, lasts in bits:
        u = i / lasts
        if not 0 <= u < 1:
            continue
        at = lambda v: (x + far * ease(v), min(ground, y - high * 4 * v * (1 - v) + (ground - y) * v))
        cel.line(*at(max(0, u - .09)), *at(u), C(*(WHITE if u < .3 else GOLD if u < .65 else EDGE)))


def cracks(cel, x, y, r, heat, seed, many=6):
    """The ground split where it struck, glowing: `heat` from 1 down to 0."""
    dice = np.random.default_rng(seed)
    for n in range(many):
        a = 2 * np.pi * (n + .5 * dice.random()) / many
        far = r * (.55 + .45 * dice.random()) * min(1, .4 + heat)
        way = way_of((x + 5 * np.cos(a), y + 1.8 * np.sin(a)), (x + far * np.cos(a), y + .36 * far * np.sin(a)), 2, 2.2, seed + n)
        hair(cel, way, WHITE if heat > .8 else GOLD if heat > .45 else EDGE, ('umbra', 0) if heat > .2 else None, (0, min(1, .5 + heat)))


def wisps(cel, u, ground, many):
    for x, lag, high in many:
        way = lick(x, ground - 3 - 10 * u, high * (.45 + .55 * u), 3.4, .5 * u + lag, .05)
        bands(cel, deep(cel, way, np.array([.9, 2.3, 2.2, 1.5, .7]) * (1 - .6 * u)), SMOKE, (0, .8, 1.7))


# ---- one bolt ----
def sky_bolt(cel, i, t):
    """Down before the thunder: one crooked line, there and gone."""
    x, ground = 20, 90
    way = way_of((27, 1), (x, ground), 6, 7, 11)
    if i == 0:
        hair(cel, way, part=(0, .7))
    elif i < 3:
        w = (3.6, 2)[i - 1]
        for k, end, s in ((3, (33, 58), 3), (4, (5, 74), 5)):
            bolt(cel, way_of(way[k], end, 2, 3, s), w * .5, .7, (EDGE, GOLD, PALE))
        bolt(cel, way, w * 1.15, w, far=True)
        glare(cel, x, ground, (13, 10)[i - 1])
    elif i == 3:
        hair(cel, way, GOLD, part=(.3, 1))
        glare(cel, x, ground, 5)
    if i > 1:
        crawl(cel, x, ground, 6, 19, (i - 2) / 6, 4, 5, tone=PALE if i < 5 else GOLD)
    sparks(cel, x, ground - 3, i - 1, [(-13, 13, 6), (11, 17, 6), (15, 8, 5), (-7, 20, 7)], ground)


def spark_star(cel, i, t):
    """Where it bites: a crooked star, there at once, and its points fly off."""
    x, y = 20, 20
    dice = np.random.default_rng(14)
    for n in range(7):
        a, long = 2 * np.pi * (n + .5 * dice.random()) / 7 + .3, 10 + 8 * dice.random()
        kink = .3 * (1 if n % 2 else -1)
        way = np.array([(x + long * u * np.cos(a + k), y + long * u * np.sin(a + k)) for u, k in ((0, 0), (.5, kink), (1, 0))])
        if i < 2:
            bolt(cel, (x, y) + (way - (x, y)) * (.55, 1)[i], 5.5, .6, swell=0)
        elif i == 2:
            hair(cel, way, GOLD, part=(.45, 1))
        else:
            far = long * (1 + .14 * (i - 2))
            if n % 2 or i < 6:
                cel.line(x + (far - 3 + .5 * (i - 3)) * np.cos(a), y + (far - 3 + .5 * (i - 3)) * np.sin(a), x + far * np.cos(a), y + far * np.sin(a), C(*(PALE if i == 3 else GOLD if i < 6 else EDGE)))


def storm_arc(cel, i, t):
    """What leaps: laid from one foe to the next, as long as it has to be (SkillFx._leap), so it goes round on itself."""
    y = 12
    way = lambda seed, swing: np.concatenate([way_of((0, y), (32, y), 4, swing, seed), way_of((32, y), (64, y), 4, swing, seed + 1)[1:]])
    if i < 2:
        for k, end in ((2, (22, 2)), (6, (52, 22))) if i else ():
            bolt(cel, way_of(way(21, 5.5)[k], end, 1, 2, k), 1.4, .5, (EDGE, GOLD, PALE))
        bolt(cel, way(21, 5.5), *((2.2, 2.2), (3.2, 3.2))[i])
    elif i == 2:
        bolt(cel, way(31, 4.5), 1.5, 1.5, (EDGE, GOLD, PALE))
    elif i == 3:
        hair(cel, way(31, 4.5), GOLD)
    else:
        for part in ((.06, .2), (.36, .46), (.62, .8)) if i == 4 else ((.1, .16), (.66, .74)):
            hair(cel, way(31, 4.5), EDGE, None, part)


# ---- the cloud ----
def storm_cloud(cel, i, t):
    """A cloud of one's own: it turns over on itself, a light goes about inside it, and it rains on nobody in particular."""
    x, y = 32, 15
    turn = 2 * np.pi * t
    puffs = [(-17, 3, 7), (-8, -3, 9), (3, -4, 9.6), (13, -1, 8.4), (20, 4, 6), (-2, 4, 9), (9, 5, 7.4), (-12, 6, 6.4)]
    whole = np.zeros((cel.h, cel.w), bool)
    parts = [disc(cel, x + dx + 1.1 * np.sin(turn + n), y + dy + .8 * np.cos(turn + 1.7 * n), r + .5 * np.sin(turn + 2.1 * n), (r + .5 * np.sin(turn + 2.1 * n)) * .82) for n, (dx, dy, r) in enumerate(puffs)]
    for m in parts:
        whole |= m
    for n in range(7):  # the rain
        u = (t + n * .37) % 1
        px, py = x - 17 + 5.6 * n - 5 * u, y + 11 + 30 * u
        if u < .92:
            cel.line(px, py, px - .8, py + 3, C('mist', 2 if u < .6 else 1))
    cel.fill(grow(whole), *CLOUD[0])
    cel.fill(whole, *CLOUD[2])
    for n, m in enumerate(parts):  # each puff lit from the upper left
        dx, dy, r = puffs[n]
        px, py = x + dx + 1.1 * np.sin(turn + n), y + dy + .8 * np.cos(turn + 1.7 * n)
        cel.fill(m, *CLOUD[2 if n < 5 else 1])
        cel.fill(m & disc(cel, px - r * .3, py - r * .34, r * .74, r * .56), *CLOUD[3 if n < 5 else 2])
        if n < 4:
            cel.fill(m & disc(cel, px - r * .36, py - r * .46, r * .46, r * .3), *CLOUD[4])
    lit = {2: (1, 0), 3: (1, 1), 4: (1, 0), 8: (3, 0), 9: (3, 1), 10: (3, 0)}.get(i)
    if lit:  # a light in one of its puffs, then another: the puff is lit, not what is in it
        n, full = lit
        dx, dy, r = puffs[n]
        px = x + dx + 1.1 * np.sin(turn + n)
        cel.fill(parts[n + 1], 'umbra', 1)
        cel.fill(parts[n], 'umbra', 1 + full)
        for m in (n, n + 1):
            ax, ay, ar = puffs[m]
            cel.fill(parts[m] & disc(cel, x + ax + 1.1 * np.sin(turn + m) - ar * .3, y + ay + .8 * np.cos(turn + 1.7 * m) - ar * .34, ar * .74, ar * .56), 'umbra', 2 + full * (m == n))
        if full:
            bolt(cel, way_of((px + 1, y + 12), (px - 3, 46), 2, 3.4, i), 2, .8, swell=0)


# ---- the step ----
def flash_step(cel, i, t):
    """Here, then there: the air shuts behind a line of light, and the ground takes the rest."""
    x, ground = 44, 52
    if i < 3:
        w = (5, 2.6, .8)[i]
        bolt(cel, way_of((x + 3, ground - 50), (x, ground), 4, 5, 8), w * .3, w)
    glare(cel, x, ground, (12, 9, 5, 0)[min(i, 3)] + .01)
    r, dice = (12, 24, 32, 37, 40, 41.5, 42)[i], np.random.default_rng(3)
    for k in range(9):  # nine crooked arms of a ring that runs out, and breaks
        a0 = 2 * np.pi * (k + .3 * dice.random()) / 9
        a = a0 + np.linspace(0, .62 * (1 if i < 3 else 1 - (i - 2) * .2), 5)
        rr = r + np.array([0, 2.6, -2.4, 2.2, 0]) * (.6 + .6 * dice.random())
        way = np.stack([x + rr * np.cos(a), ground + rr * .36 * np.sin(a)], 1)
        if i < 3:
            bolt(cel, way, 1.6, 1.2, (EDGE, GOLD, PALE, WHITE))
        else:
            hair(cel, way, PALE if i < 4 else GOLD if i < 6 else EDGE, EDGE if i < 5 else None)


# ---- the shield ----
def shell(cel, x, y, rx, ry, t, bits, tone, seed=0):
    """Arcs that crawl over a shell nobody sees: (where it starts, how long, how fast) round it."""
    for n, (a0, long, fast) in enumerate(bits):
        a = 2 * np.pi * (a0 + fast * t) + np.linspace(0, long, 7)
        dice = np.random.default_rng(seed + n + int(t * 60))
        r = 1 + .13 * (dice.random(7) - .5)
        hair(cel, np.stack([x + rx * r * np.cos(a), y + ry * r * np.sin(a)], 1), tone)


def storm_shield(cel, i, t):
    """It climbs either side of whoever stands there, and shuts over their head with a click."""
    x, y, ry = 28, 29, 21
    up = min(1, (i + 1) / 5)
    if i < 5:
        for s in (-1, 1):
            a = np.pi / 2 - s * np.linspace(max(0, up - .55), up, 9) * np.pi
            dice = np.random.default_rng(i * 2 + s + 1)
            wild = 1 + .16 * (dice.random(9) - .5)
            way = np.stack([x + 18 * wild * np.cos(a), y + (ry + 1) * np.sin(a)], 1)
            for k in range(8):
                bolt(cel, way[k:k + 2], .6 + 2 * k / 8, .8 + 2 * k / 8, swell=0)
    elif i < 8:
        edge = disc(cel, x, y, 19, ry + 2) & ~disc(cel, x, y, (15.4, 16.8, 18)[i - 5], (ry - 1.6, ry - .2, ry + 1)[i - 5])
        cel.fill(grow(edge) & ~disc(cel, x, y, 17, ry), *EDGE)
        cel.fill(edge, *(PALE if i == 5 else GOLD))
        cel.fill(edge & (np.arange(cel.w)[None] - x + (np.arange(cel.h)[:, None] - y) < 4), *(WHITE if i < 7 else PALE))
    if i > 5:
        k = (i - 6) / 6
        shell(cel, x, y, 18, ry + 1, t, [(n / 5 + .1, .8 * (1 - k), .3) for n in range(5)], WHITE if i < 9 else GOLD, 5)


def shield_arcs(cel, i, t):
    """What holds: three short arcs going about it, and the shell's own faint edge on the side away from the light."""
    x, y, ry = 28, 29, 21
    a = np.linspace(-.35, 1.1, 24)
    for k in range(0, 23, 3):
        cel.line(x + 18 * np.cos(a[k]), y + (ry + 1) * np.sin(a[k]), x + 18 * np.cos(a[k + 1]), y + (ry + 1) * np.sin(a[k + 1]), C(*EDGE))
    shell(cel, x, y, 18, ry + 1, t, [(.02, .8, 1), (.36, .6, 1), (.7, .7, 1)], PALE)


# ---- the jolt ----
def jolt(cel, i, t):
    """Struck on purpose: straight down through the hat; and then the heart answers, twice."""
    x, y, ground = 30, 70, 81
    way = way_of((36, 1), (x, y), 5, 5, 25)
    if i == 0:
        hair(cel, way, part=(0, .8))
    elif i == 1:
        bolt(cel, way, 3.4, 2.8, far=True)
        bands(cel, ball(cel, x, y, 8), (EDGE, GOLD, PALE, WHITE), (0, 1, 2.2, 3.6))
    elif i == 2:
        hair(cel, way, GOLD, part=(.35, 1))
        bands(cel, ball(cel, x, y, 5), (GOLD, PALE, WHITE), (0, 1.2, 2.2))
    for first, far, lasts in ((2, 25, 6), (5, 17, 6)):
        u = (i - first) / lasts
        if 0 <= u < 1:
            r, thick = 6 + (far - 6) * ease(u), 3.4 * (1 - u) + .8
            d = np.hypot(np.arange(cel.w)[None] - x, (np.arange(cel.h)[:, None] - y) / .82)
            ring = np.minimum(r + thick / 2 - d, d - r + thick / 2)
            bands(cel, ring, (('leaf', 4), ('leaf', 6), WHITE) if u < .4 else (('leaf', 4), ('leaf', 6)) if u < .75 else (('leaf', 5),), (0, .7, 1.4))
    if i > 3:
        for n, (dx, lag, high) in enumerate(((-13, 0, 30), (11, .5, 36), (-5, 1.4, 42), (17, 1.9, 26), (4, 2.6, 34), (-19, 1, 22))):
            u = (i - 4 - lag) / 7
            if 0 <= u < 1:
                px, py = round(x + dx * (1 - .3 * u)), round(ground - 4 - high * ease(u))
                cel.rect(px, py - (u < .5), px + (u < .75), py + (u < .3), C(*(WHITE if u < .25 else ('leaf', 6) if u < .55 else ('leaf', 5) if u < .8 else ('leaf', 4))))


def heel_sparks(cel, i, t):
    """Quick at the heels."""
    for n, (a, b) in enumerate((((4, 12), (13, 9)), ((30, 13), (20, 10)), ((9, 14), (18, 13)), ((26, 9), (17, 13)))):
        k = (i - 2 * n) % 8
        if k < 3:
            hair(cel, way_of(a, b, 2, 2.6, n + 3 * k), (WHITE, PALE, GOLD)[k], EDGE if k < 2 else None, ((0, .7), (.1, 1), (.6, 1))[k])


# ---- the great ones ----
def storm_lash(cel, i, t):
    """The sky cracks its whip twice: once either side, and what is left of both runs together over the ground."""
    ground = 112
    for first, x, top, seed, to in ((0, 22, 34, 5, (3, 92)), (3, 43, 30, 14, (62, 94))):
        k, way = i - first, way_of((top, 1), (x, ground), 7, 9, seed)
        if k == 0 and first == 0:
            hair(cel, way, part=(0, .75))
        if k == 1:
            bolt(cel, way_of(way[4], (to[0] * .5 + x * .5, 70), 2, 4, seed + 2), 2.4, .7, (EDGE, GOLD, PALE))
            bolt(cel, way_of(way[5], to, 3, 4, seed + 1), 2.6, .7, (EDGE, GOLD, PALE))
            bolt(cel, way, 6, 5, far=True)
            glare(cel, x, ground, 18)
        elif k == 2:
            bolt(cel, way, 3, 2.4, far=True)
            glare(cel, x, ground, 13)
        elif k == 3:
            hair(cel, way, GOLD, part=(.4, 1))
        if 1 < k:
            crawl(cel, x, ground, 8, 24, (k - 2) / 6, 3 + first, 5, tone=PALE if k < 5 else GOLD)
            cracks(cel, x, ground, 15, max(0, 1 - (k - 2) / 6), seed, 4)
        sparks(cel, x, ground - 4, k - 1, [(-15, 20, 7), (13, 27, 7), (18, 12, 6), (-9, 32, 8)], ground)
    if i > 6:
        wisps(cel, (i - 6) / 6, ground, ((22, 0, 20), (43, .4, 23)))


def heaven_bolt(cel, i, t):
    """The sky agrees. A circle draws itself on the ground, tightens; then a trunk of light as wide as a door comes down in it,
    with all its branches, and the ground is left split and glowing."""
    x, ground = 47.5, 127
    trunk, again = way_of((56, 1), (x, ground), 8, 13, 61), way_of((40, 1), (x, ground), 9, 11, 75)
    if i < 2:
        r = (40, 22)[i]
        a = np.linspace(0, 2 * np.pi, 33)
        ring = np.stack([x + r * np.cos(a), ground + .3 * r * np.sin(a) * .92], 1)
        for k in range(0, 32, 2 if i else 4):
            hair(cel, ring[k:k + 3], PALE if i else GOLD)
        for s, end in ((0, .45 + .4 * i), (1, .3 + .45 * i)):
            hair(cel, (trunk, again)[s], (PALE, EDGE)[s], EDGE if not s else None, (0, end))
    elif i < 4:
        w = (9, 11)[i - 2]
        for k, end, s in ((2, (90, 44), 1), (3, (8, 62), 2), (4, (91, 86), 3), (5, (5, 104), 4), (6, (80, 116), 5), (1, (14, 30), 6))[:4 if i == 2 else 6]:
            arm = way_of(trunk[k], end, 4, 6, 90 + s)
            bolt(cel, arm, w * .4, .8, (EDGE, GOLD, PALE))
            if i == 3:
                bolt(cel, way_of(arm[2], (end[0] - 6 * np.sign(end[0] - 48), end[1] + 17), 2, 3, s), 1.6, .5, (EDGE, GOLD, PALE))
        bolt(cel, trunk, w * .8, w, far=True)
        glare(cel, x, ground, (24, 32)[i - 2], .26)
    elif i == 4:
        bolt(cel, again, 5, 6.5, far=True)
        bolt(cel, way_of(again[5], (84, 98), 3, 5, 7), 2.4, .7, (EDGE, GOLD, PALE))
        glare(cel, x, ground, 20, .26)
    elif i == 5:
        hair(cel, again, GOLD, part=(.25, 1))
        glare(cel, x, ground, 11, .3)
    if i > 3:
        crawl(cel, x, ground, 16, 47, (i - 4) / 6, 17, 8, .32, PALE if i < 6 else GOLD)
    if i > 3:
        cracks(cel, x, ground, 38, max(0, 1 - (i - 4) / 6), 33, 7)
    sparks(cel, x, ground - 6, i - 2, [(-34, 26, 8), (31, 34, 8), (-18, 46, 8), (20, 20, 6), (40, 14, 7), (-42, 12, 7), (9, 54, 8)], ground)
    if i > 5:
        wisps(cel, (i - 5) / 5, ground, ((48, 0, 30), (34, .3, 20), (61, .5, 24)))


def sky_opens(cel, i, t):
    """You point: a line goes up from the hand, and the ground round the feet knows."""
    x, ground = 28, 130
    way = way_of((x, 112), (x + 3, 1), 7, 4, 9)
    if i < 5:
        hair(cel, way, WHITE if i < 4 else GOLD, part=((0, .3), (0, .75), (.1, 1), (.4, 1), (.75, 1))[i])
        for k in range(len(way) - 1):
            if i in (1, 2) and k in ((0, 1, 2, 3), (2, 3, 4, 5))[i - 1]:
                bolt(cel, way[k:k + 2], 2.4, 2.4, swell=0)
    r = (12, 18, 22, 25, 26.5, 27)[i]
    for k in range(8):
        a = 2 * np.pi * (k + .1 * i) / 8 + np.linspace(0, .6 - .07 * i, 4)
        rr = r + np.array([0, 1.6, -1.6, 0])
        hair(cel, np.stack([x + rr * np.cos(a), ground + .36 * rr * np.sin(a)], 1), PALE if i < 3 else GOLD if i < 5 else EDGE, EDGE if i < 5 else None)


SPELLS = {
    'sky_bolt': strip(40, 100, 8, sky_bolt, fps=20, glow=False, at=[20, 76], ground=14, strikes=1, flash=1),
    'spark_star': strip(40, 40, 8, spark_star, fps=20, glow=False, at=[20, 20]),
    'storm_arc': strip(64, 24, 6, storm_arc, fps=20, glow=False, at=[0, 12]),
    'storm_cloud': strip(64, 60, 12, storm_cloud, fps=10, loop=True, glow=False, at=[32, 52]),
    'flash_step': strip(88, 70, 7, flash_step, fps=20, glow=False, at=[44, 38], ground=14, strikes=1),
    'storm_shield': strip(56, 58, 12, storm_shield, fps=16, glow=False, at=[28, 39], ground=11),
    'shield_arcs': strip(56, 58, 10, shield_arcs, fps=12, loop=True, glow=False, at=[28, 39], ground=11),
    'jolt': strip(60, 96, 12, jolt, fps=16, glow=False, at=[30, 70], ground=11),
    'heel_sparks': strip(36, 20, 8, heel_sparks, fps=12, loop=True, glow=False, at=[17, 3], ground=11),
    'storm_lash': strip(66, 122, 11, storm_lash, fps=18, glow=False, at=[32, 98], ground=14, strikes=1, flash=1),
    'heaven_bolt': strip(96, 144, 10, heaven_bolt, fps=16, glow=False, at=[48, 113], ground=14, strikes=2, flash=1),
    'sky_opens': strip(56, 142, 6, sky_opens, fps=20, glow=False, at=[28, 116], ground=14, strikes=3),
}
