"""Winter's effects: what a mage of ice throws, wears, plants and brings down (spells.py says how a family is written).

Ice is cut, never blown: long flat faces, one in the light and one in the dark, white only on an edge or a glint. Each of
these takes its beat, strikes at once, holds still, then breaks into pieces that fall; nothing of it fades like smoke. What is
snow or a great mass of ice is `shaded`: by night it is moonlit, where a whole wall of it lit by itself went out in one glare.
"""
import math
import numpy as np
from kit import C, Cel, grow, poly
from spells_earth import before, bit, chunk, crystal, facet, field, over, puff, shatter
from spells_fire import arc, ball, bands, clean, curve, deep, disc, ease
from spells_wild import ICE, RIME

TURN = 2 * math.pi
LINE = C('ice', 0)
POWDER = [('ice', 1), ('ice', 2), ('ice', 3), ('ice', 4), ('ice', 5)]


def glint(cel, at, wide=3.):
    """A light that runs down the ice from its upper left: `at`, how far along x + y it is."""
    x, y = field(cel)
    run = x * .7 + y - at
    cel.shade((run > 0) & (run < wide) & (cel.c != LINE), 1)


def spear(cel, tip, way, long, lit=1):
    """A spear of ice, its point at `tip`, looking `way` (radians, 0 to the right): the blade cut in long faces, two barbs, a
    shaft twisted as an icicle is. `lit`: which of its sides is in the light."""
    ax, ay = math.cos(way), math.sin(way)
    sx, sy = -ay * lit, ax * lit

    def at(back, side):
        return tip[0] - ax * back + sx * side, tip[1] - ay * back + sy * side
    for k in range(round(long - 17)):  # the shaft, a band of each tone after the other
        b = 17 + k
        half = 1.7 - .7 * k / (long - 17)
        band = (k // 2) % 3
        facet(cel, [at(b, half), at(b + 1.6, half), at(b + 1.6, -half), at(b, -half)], 'ice', (3, 4, 2)[band])
        facet(cel, [at(b, half), at(b + 1.6, half), at(b + 1.6, half * .1), at(b, half * .1)], 'ice', (5, 4, 4)[band])
    for side, tone in ((1, 3), (-1, 1)):
        facet(cel, [at(15, side * 1.2), at(22.5, side * 5.6), at(18.6, side * 1.4)], 'ice', tone)
    for pts, tone in (([(0, 0), (9, 4.2), (11, .8)], 4), ([(0, 0), (11, .8), (9.6, -1)], 5), ([(0, 0), (9.6, -1), (9, -4.2)], 2),
                      ([(9, 4.2), (18.5, 1.3), (11, .8)], 3), ([(11, .8), (18.5, 1.3), (18.5, -1.3), (9.6, -1)], 4), ([(9.6, -1), (18.5, -1.3), (9, -4.2)], 1)):
        facet(cel, [at(*p) for p in pts], 'ice', tone)


def frost_spear():
    """A spear of ice as long as whoever throws it, a light running down its blade, the cold it sheds behind it."""
    frames = []
    for i in range(6):
        t, air, cel = i / 6, Cel(20, 60), Cel(20, 60)
        for k, (side, long) in enumerate(((-6, 7), (5.4, 6), (-4, 5), (6.6, 8), (3.6, 4), (-7, 5))):
            u = (t + k * .37) % 1
            y = 17 + 34 * u
            air.rect(round(10 + side * (.55 + .5 * u) - .5), round(y), round(10 + side * (.55 + .5 * u) - .5), round(y + long * (1 - u)), C('ice', 5 if u < .3 else 4 if u < .65 else 3))
        spear(cel, (10, 1), -math.pi / 2, 54, -1)
        glint(cel, 8 + 46 * t, 4)
        cel.outline(LINE)
        frames.append(over(air, cel))
    return {'frames': frames, 'fps': 16, 'loop': True, 'glow': False, 'at': [10, 9]}


def growth(cel, x, y, up, seeds):
    """Crystals out of the ground: (from the middle, down, lean, how tall, half its width, when) each, `up(when)` of its height."""
    for dx, dy, lean, tall, half, when in sorted(seeds, key=lambda one: one[1]):
        k = up(when)
        if tall * k > 2.5:
            crystal(cel, x + dx, y + dy, lean, tall * k, half * min(1, .5 + k * .6))


def spear_pinned():
    """It goes in from the left and stands in the ground through its foe, quivering; ice climbs round its foot, then all of it
    cracks and comes down."""
    n, frames, ground = 14, [], 50
    seeds = [(4, 0, .5, 12, 2.4, .1), (-5, 1, -.45, 11, 2.3, .16), (9, 2, .8, 9, 2, .24), (-10, 2, -.8, 8, 1.9, .3), (0, 3, .1, 8, 2.1, .2), (12, 3.6, 1, 6, 1.6, .36), (-13, 3.4, -1, 5.5, 1.5, .4)]
    breaks = [(12, 12), (17, 20), (21, 28), (25, 36), (20, 46), (31, 47), (28, 42), (36, 48), (15, 49)]
    for i in range(n):
        air, cel = Cel(48, 60), Cel(48, 60)
        t = i / n
        if i < 9:
            lean = (0, .1, -.07, .04, -.02)[min(i, 4)]
            whole = Cel(48, 60)
            spear(whole, (28 - 40 * lean * .1, ground + (0 if i else -3)), math.radians(64) + lean, 46)
            whole.c[ground + 1:] = -1
            cel.put(whole, 0, 0)
            growth(cel, 28, ground, lambda when: float(np.interp(t, (when, when + .1, when + .17), (0, 1.15, 1))), seeds)
            if i in (4, 5, 6):
                glint(cel, 14 + 18 * (i - 4), 5)
        else:
            p = (i - 9) / 5
            whole = Cel(48, 60)
            spear(whole, (28, ground), math.radians(64), 46)
            whole.c[ground + 1:] = -1
            growth(whole, 28, ground, lambda when: 1, seeds)
            cel = shatter(whole, breaks, lambda k: ((breaks[k][0] - 24) * (.05 + .5 * p), 34 * p * p - 3 * (k % 2) * (1 - p)), 9 - 7.4 * p, ground + 4, LINE)
        cel.outline(LINE)
        if i < 4:  # the frost it throws up as it goes in
            for k, a in enumerate((-160, -128, -96, -62, -30, -8)):
                b, go = math.radians(a), 5 + 7 * i + 3 * (k % 2)
                x, y = 28 + go * math.cos(b), ground - 3 + go * .8 * math.sin(b)
                air.line(x, y, x + (5 - i) * math.cos(b), y + (5 - i) * .8 * math.sin(b), C('ice', 5 if i < 2 else 4))
        frames.append(over(air, cel))
    return {'frames': frames, 'fps': 16, 'glow': False, 'shaded': True, 'at': [24, 36], 'ground': 14, 'way': 'side'}


def gripped(w, h, ground, seeds, patches, steps):
    """Ice that has a foe by the feet: a cluster of it on one side, a lower one on the other, rime on the ground between, and
    a light that goes along."""
    frames = []
    for i in range(12):
        low, cel = Cel(w, h), Cel(w, h)
        for dx, dy, rx in patches:
            low.fill(disc(low, w / 2 + dx, ground + dy, rx, max(1.2, rx * .2)), 'ice', 3)
            low.fill(disc(low, w / 2 + dx - rx * .2, ground + dy - .6, rx * .6, 1), 'ice', 5)
        growth(cel, w / 2, ground, lambda when: 1, seeds)
        if i < 8:
            glint(cel, w * .2 + steps * i, 4)
        cel.outline(LINE)
        frames.append(over(low, cel))
    return {'frames': frames, 'fps': 9, 'loop': True, 'glow': False, 'shaded': True, 'at': [w // 2, ground - 6], 'ground': 6}


def rime():
    return gripped(36, 22, 16, [(-13, .6, -.62, 6, 1.8, 0), (-9.6, 0, -.2, 11, 2.3, 0), (-6, 1.8, .16, 6.4, 1.9, 0), (10, 1.4, .3, 8, 2, 0), (13, .4, .8, 5, 1.6, 0), (3.4, 3, .1, 3.8, 1.6, 0)], [(-8, 1.6, 8), (8, 2.2, 8.6), (0, 3, 6)], 5)


def rime_wide():
    """The same for a foe twice the size."""
    return gripped(72, 34, 24, [(-30, 0, -.75, 9, 2.4, 0), (-25, -1, -.4, 17, 3.2, 0), (-19.6, 1.6, -.1, 12, 2.8, 0), (-14, 3.4, .22, 7, 2.2, 0), (15, 3, -.2, 7.4, 2.3, 0), (20.6, 1.4, .16, 13, 2.9, 0), (26, 0, .5, 10, 2.6, 0), (30.4, -1, .95, 6, 2, 0), (2, 5, .06, 5.4, 2, 0)],
                   [(-20, 2, 15), (19, 3, 14), (0, 5, 12)], 9)


def ice_crown():
    """A line of rime runs round whoever calls it; out of it, from behind them to before them, spikes taller than a man, leaning
    out as a crown's do; they hold, a light goes round them, and they are thrown down outwards."""
    n, frames, x, y = 10, [], 47.5, 70
    dice, spikes = np.random.default_rng(12), []
    for ring, (rx, ry, many, tall) in enumerate(((26, 13, 9, 27), (35, 18.5, 13, 37))):
        for k in range(many):
            a = TURN * (k + .5 * ring) / many - math.pi / 2
            back = (1 - math.sin(a)) / 2  # 1 behind them, 0 before
            spikes.append((x + rx * math.cos(a), y + ry * math.sin(a), math.cos(a) * (.34 + .02 * ring), tall * (.36 + .72 * back) * (.86 + .3 * dice.random()) * (1 - .3 * ring * abs(math.cos(a))), 3 + 1.4 * back + .5 * dice.random(), (1 - back) * 1.4 + .4 * ring, dice.random()))
    spikes.sort(key=lambda one: one[1])
    for i in range(n):
        low, air, cel = Cel(96, 100), Cel(96, 100), Cel(96, 100)
        half = min(1, (i + 1) / 2) * math.pi  # the line, both ways round from behind
        if i < 8:
            a = np.linspace(-math.pi / 2 - half, -math.pi / 2 + half, 48)
            bands(low, deep(low, np.stack([x + 31 * np.cos(a), y + 16 * np.sin(a)], 1), [2.6 - .25 * i] * 2), RIME[1:] if i < 5 else RIME[:2], (0, .8, 1.6))
        for px, py, lean, tall, wide, when, luck in spikes:
            age = i - 1 - when
            if age <= 0 or i > 6 + luck * 1.2:
                if i > 6:  # down it comes, in two pieces and a bit
                    u = (i - 6 - luck * .8) / 3.4
                    if 0 <= u < 1:
                        out = math.cos(math.atan2(py - y, px - x)), .5 * math.sin(math.atan2(py - y, px - x))
                        for m, (up, size) in enumerate(((.75, .3), (.35, .36), (.1, .3))):
                            r = tall * size * .42 * (1 - .75 * u)
                            if r > 1.1:
                                chunk(cel, min(max(px + lean * tall * up + out[0] * 7 * u, 4), 91), min(py - tall * up * (1 - u * u) + out[1] * 5 * u, 95), r, luck * 6 + m + u * 2.5, 'ice', (1, 3, 5), m)
                continue
            crystal(cel, px, py, lean, tall * (.6 if age < .5 else 1.12 if age < 1.4 else 1), wide, int(4 <= i <= 5 and abs(math.atan2(py - y, px - x) - (-1.6 + 2.4 * (i - 4))) < .8))
        if i in (2, 3):
            for k in range(14):
                a = TURN * k / 14 + .2
                go = (30, 41)[i - 2] + 3 * (k % 3)
                bit(air, x + go * math.cos(a), y - 12 + go * .62 * math.sin(a), 2, C('ice', 5 if i == 2 else 4))
        cel.outline(LINE)
        frames.append(over(low, cel, air))
    return {'frames': frames, 'fps': 13, 'glow': False, 'shaded': True, 'at': [48, 56], 'ground': 14, 'strikes': 2}


def zero_hush():
    """All the warmth there is drawn to a point; not a breath; then a thin white ring lets go of it, and every flake in the air
    hangs where it was."""
    n, frames, x, y = 10, [], 47.5, 47.5
    dice = np.random.default_rng(3)
    flakes = [(x + r * math.cos(a), y + r * .86 * math.sin(a), int(s)) for r, a, s in zip(14 + 32 * dice.random(34) ** .7, TURN * dice.random(34), dice.integers(0, 3, 34))]
    for i in range(n):
        cel = Cel(96, 96)
        if i < 3:
            for a in range(0, 360, 20):
                near = (28, 15, 6)[i] + (a // 20 % 3) * 5
                bands(cel, deep(cel, arc(x, y, near, near + (17, 13, 7)[i], a, a), [1.9, 1.3, .6]), RIME, (0, .6, 1.1, 1.6))
            bands(cel, ball(cel, x, y, (2, 3.4, 4.6)[i]), RIME[1:], (0, 1, 2))
            cel.outline(LINE)
            frames.append(cel)
            continue
        r = (17, 34, 46)[i - 3] if i < 6 else 0
        if r:
            yy, xx = np.mgrid[0:96, 0:96]
            far = np.hypot(xx - x, (yy - y) / .98)
            bands(cel, np.minimum(r - far, far - r + (6, 4, 2)[i - 3]), RIME, (0, .5, 1, 1.6))
        if i == 3:
            rays = np.max([deep(cel, arc(x, y, 0, 46 if a % 60 == 0 else 25, a, a), [4.2, 1.9, .7]) for a in range(0, 360, 30)], 0)
            bands(cel, rays, RIME, (0, .9, 1.8, 2.8))
        for k, (fx, fy, size) in enumerate(flakes):
            if math.hypot(fx - x, fy - y) > max(r, 60 if i > 5 else 0) or i == 9 and k % 2:
                continue
            px, py = round(fx), round(fy + (0 if i < 8 else 3 * (i - 7)))
            cel.rect(px, py, px + 1, py + 1 + (size == 2), C('ice', 5 if i < 7 else 4))
            if size:
                cel.rect(px - 1, py + 1, px + 2, py + 1, C('ice', 5 if i < 7 else 4))
        frames.append(cel)
    return {'frames': frames, 'fps': 14, 'glow': False, 'at': [48, 48], 'strikes': 3}


WALL = [(-10, -2, -.3, 17, 3.2, .1), (9, -2, .28, 19, 3.4, .55), (-1, -1, -.04, 27, 4, .8), (-6, 2, -.2, 13, 2.8, .4), (5, 2.4, .2, 14, 2.9, .95), (12.6, 1.6, .5, 9, 2.2, .25), (-13, 1.4, -.5, 9, 2.2, .7)]


def rime_wall():
    """A piece of the cold as it runs over the ground: spikes that break out and are gone again under the next, powder at their foot."""
    frames = []
    for i in range(6):
        t, low, cel = i / 6, Cel(46, 46), Cel(46, 46)
        growth(cel, 23, 38, lambda when: .62 + .42 * math.sin(TURN * (t - when)), WALL)
        cel.outline(LINE)
        for k, (dx, r) in enumerate(((-11, 4), (11, 4.2), (0, 4.6))):
            u = (t + k / 3) % 1
            puff(low, 23 + dx * (.8 + .3 * u), 39 - 2 * u, r * (1 - .4 * u), 'ice', (3, 4, 5), max(0, u - .4))
        frames.append(over(low, cel))
    return {'frames': frames, 'fps': 16, 'loop': True, 'glow': False, 'shaded': True, 'at': [23, 26], 'ground': 13}


def rime_wall_out():
    """Where it stops it stays: the spikes stand, take the light, crack and go down where they are."""
    n, frames = 14, []
    seeds = [(23 + dx + lean * tall * .5, 38 + dy - tall * .5) for dx, dy, lean, tall, _, _ in WALL] + [(23 + dx, 38 + dy - 2) for dx, dy, *_ in WALL]
    for i in range(n):
        cel = Cel(46, 46)
        growth(cel, 23, 38, lambda when: (1.12, 1)[min(i, 1)], WALL)
        if 2 <= i < 7:
            glint(cel, 12 + 9 * (i - 2), 4)
        if i > 8:
            p = (i - 8) / 5
            cel = shatter(cel, seeds, lambda k: ((seeds[k][0] - 23) * .3 * p, 20 * p * p), 7 - 5.4 * p, 41, LINE)
        cel.outline(LINE)
        frames.append(cel)
    return {'frames': frames, 'fps': 12, 'glow': False, 'shaded': True, 'at': [23, 26], 'ground': 13}


def pane(cel, x, foot, wide, tall, lean, clear):
    """A great crystal seen from in front: its narrow faces are drawn, a lit one and a dark one, and the wide one between them
    is clear, so that whoever stands in it is seen."""
    at = lambda across, up: (x + across * wide + lean * tall * up, foot - tall * up)
    piece = Cel(cel.w, cel.h)
    tip, left, right, il, ir = at(-.12, 1), at(-1, .74), at(1, .66), at(-.62, .7), at(.5, .68)
    if not clear:
        facet(piece, [at(-.62, 0), il, tip, ir, at(.5, 0)], 'ice', 4)
    for pts, tone in (([at(-1, 0), left, il, at(-.62, 0)], 5), ([left, tip, il], 5), ([il, tip, ir], 4), ([tip, right, ir], 2), ([ir, right, at(1, 0), at(.5, 0)], 1)):
        facet(piece, pts, 'ice', tone)
    if clear:
        low = [at(-.62, 0), at(-.62, .2), at(-.3, .13), at(-.05, .21), at(.2, .12), at(.5, .23), at(.5, 0)]
        facet(piece, low, 'ice', 3)
        facet(piece, [at(-.62, .2), at(-.3, .13), at(-.4, .06), at(-.62, .08)], 'ice', 5)
        facet(piece, [il, at(-.62, .56), at(-.1, .7)], 'ice', 3)
    before(cel, piece, LINE)


def ice_tomb():
    """One crystal, all at once, with whoever was there still standing in it, two lesser ones against its flanks. It holds, a
    crack runs through it from the top, and it is rubble."""
    n, frames, x, foot = 16, [], 24, 58
    seeds = [(20, 8), (13, 20), (34, 20), (12, 36), (36, 38), (22, 22), (12, 50), (36, 52), (24, 48), (6, 48), (42, 46), (8, 38), (43, 36)]

    def ice(up, lit=-1):
        cel = Cel(50, 66)
        pane(cel, x, foot, 15 * min(1, .5 + up * .5), 54 * up, .03, up > .7)
        pane(cel, x - 14, foot + 2, 6, 24 * up, -.2, False)
        pane(cel, x + 15, foot + 2, 6.4, 30 * up, .16, False)
        growth(cel, x, foot + 3, lambda when: up, [(-6, 0, -.3, 9, 2.6, 0), (5, .6, .2, 8, 2.4, 0), (-19, 0, -.8, 7, 2, 0), (20, 0, .85, 7, 2, 0)])
        if lit >= 0:
            glint(cel, lit, 5)
        return cel
    for i in range(n):
        if i < 12:
            cel = ice((.55, 1.06, 1)[min(i, 2)], {3: 20, 4: 36, 5: 52, 6: 66, 9: 26, 10: 50}.get(i, -1))
            if i == 1:
                cel.shade(cel.c != LINE, 1)
            if i > 9:
                for (x0, y0), (x1, y1) in (((24, 6), (20, 18)), ((20, 18), (27, 30)), ((27, 30), (22, 42)), ((27, 30), (36, 36)), ((22, 42), (28, 56)), ((22, 42), (12, 46)))[:(3, 6)[i - 10]]:
                    cel.line(x0, y0, x1, y1, C('ice', 5))
                    cel.line(x0 + 1, y0, x1 + 1, y1, LINE)
        else:
            p = (i - 11) / 5
            cel = shatter(ice(1), seeds, lambda k: ((seeds[k][0] - 24) * (.08 + .3 * p), 44 * p * p - 2 * (k % 2)), 12 - 10 * p, foot + 4, LINE)
        cel.outline(LINE)
        if 0 < i < 12:  # what shines on the clear face, with no line of its own: whoever is in there is seen
            for x0, y0, long in ((19, 40, 8), (22, 42, 12), (29, 34, 6)):
                cel.line(x0, y0, x0 + round(long * .4), y0 - long, C('ice', 5))
        frames.append(cel)
    return {'frames': frames, 'fps': 11, 'glow': False, 'shaded': True, 'at': [24, 45], 'ground': 14, 'strikes': 1}


def rime_sheet():
    """The ground itself taken by the frost: ferns of it, out from where it began, that thin again from their tips."""
    n, frames, x, y = 10, [], 47.5, 24
    for i in range(n):
        cel = Cel(96, 48)
        out = (.42, .78, 1, 1, 1, 1, .96, .8, .55, .3)[i]
        thin = (1, 1, 1, .9, .85, .8, .65, .5, .42, .34)[i]
        for k in range(8):
            a = TURN * (k + .25) / 8
            reach = (46 if k % 2 == 0 else 34) * out
            stem = np.stack([x + np.cos(a) * np.linspace(0, reach, 48), y + .5 * np.sin(a) * np.linspace(0, reach, 48)], 1)
            bands(cel, deep(cel, stem, np.array([2.4, 1.8, .7]) * thin), RIME[1:] if i < 6 else RIME[:2], (0, .9, 1.7))
            for step in range(1, 6):
                far = reach * step / 6
                if far < 7:
                    continue
                for s in (-1, 1):
                    b, long = a + s * .8, (13 - 1.6 * step) * min(1, out * 1.1)
                    p = (x + math.cos(a) * far, y + .5 * math.sin(a) * far)
                    bands(cel, deep(cel, curve(p, (p[0] + math.cos(b) * long, p[1] + .5 * math.sin(b) * long)), np.array([1.3, .6]) * thin), RIME[1:] if i < 6 else RIME[:2], (0, .8))
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 6, 'glow': False, 'shaded': True, 'at': [48, 24]}


SLABS = [  # corners of broken snowpack, clockwise from its upper left: hard on top, blue where it broke
    [(-9, -3), (4, -6), (10, -1), (-2, 3)], [(-7, -5), (6, -4), (9, 1), (-4, 2)], [(-8, -1), (0, -6), (9, -4), (3, 2)], [(-6, -4), (7, -6), (8, 0), (-5, 1)],
]


def slab(cel, x, y, turn, size, which):
    """A piece of the slope: its hard white top, and under it the blue of where it broke."""
    c, s = math.cos(turn), math.sin(turn)
    pts = [(x + size * (px * c - py * s), y + size * (px * s + py * c)) for px, py in SLABS[which % 4]]
    piece = Cel(cel.w, cel.h)
    for p, q in zip(pts, pts[1:] + pts[:1]):
        if q[0] < p[0]:
            facet(piece, [p, q, (q[0], q[1] + 6 * size), (p[0], p[1] + 6 * size)], 'ice', 1 if q[1] > p[1] else 2)
    facet(piece, pts, 'ice', 5)
    facet(piece, [pts[1], pts[2], ((pts[0][0] + pts[2][0]) / 2, (pts[0][1] + pts[2][1]) / 2)], 'ice', 4)
    before(cel, piece, C('ice', 0))


def bank(cel, x, ground, high, wide, t, rough=3.):
    """Snow on its way down, or come to rest: a ragged brow, white; under it the light goes, in long tongues that lean the way
    it falls."""
    xx, yy = field(cel)
    across = (xx - x) / wide
    brow = ground - high * np.clip(1 - np.abs(across) ** 2.6, 0, 1) - rough * (np.abs(((xx * .13 + t) % 1) - .5) * 2 + .7 * np.abs(((xx * .29 - 2 * t) % 1) - .5) * 2 - .8) * (np.abs(across) < .93)
    down = yy - brow
    tongue = 4.5 * np.abs(((xx * .11 + yy * .05 + t) % 1) - .5) * 2 + 2 * np.abs(((xx * .23 - yy * .04 - t) % 1) - .5) * 2
    whole = (down > 0) & (yy < ground + 2 - 2.4 * across ** 2) & (np.abs(across) < 1)
    for tone, mark in ((5, -9), (4, 3), (3, high * .3), (2, high * .62)):
        cel.fill(whole & (down - tongue * (tone < 5) > mark), 'ice', tone)


def avalanche():
    """A piece of the mountain on its way down: a brow of snow that never stops breaking, slabs of the old slope riding it and
    going under, its own weather thrown up before it."""
    frames, ground = [], 58
    for i in range(8):
        t, air, cel, foam = i / 8, Cel(56, 68), Cel(56, 68), Cel(56, 68)
        for k, (dx, high, r) in enumerate(((-15, 34, 5.4), (12, 40, 6), (-3, 45, 5.4), (20, 28, 4.6), (-22, 24, 4.4))):  # its weather
            u = (t + k * .23) % 1
            puff(air, 28 + dx + 4 * u, ground - high + 6 - 10 * u, r * (1 - .4 * u), 'ice', (3, 5, 5), max(0, u - .4) * 1.5, k)
        bank(cel, 28, ground, 36, 25, t)
        for k in sorted(range(5), key=lambda k: (t + k * .2) % 1):  # over the brow and down its face
            u = (t + k * .2) % 1
            dx = (-13, 9, -4, 15, 2)[k]
            slab(cel, 28 + dx * (.8 + .4 * u), ground - 36 + 34 * u * u - 7 * math.sin(math.pi * u), (k - 2) * .24 + (u - .3) * 1.1 * (1 if k % 2 else -1), (.72, .9, 1, .8, .86)[k] * min(1, .5 + 2 * u), k)
        for k, (dx, r) in enumerate(((-19, 5), (-7, 6.4), (6, 6), (18, 5.4))):  # what it throws up at its foot
            u = (t + k * .37) % 1
            puff(foam, 28 + dx * (1 + .12 * u), ground - 1 - 5 * u, r * (1.05 - .35 * u), 'ice', (3, 5, 5), max(0, u - .55) * 1.6, k)
        cel.outline(LINE)
        frames.append(over(air, cel, foam))
    return {'frames': frames, 'fps': 14, 'loop': True, 'glow': False, 'shaded': True, 'at': [28, 44], 'ground': 14}


def avalanche_out():
    """Where it comes to rest: a bank with slabs standing out of it, the powder coming down over them, then the thaw."""
    n, frames, ground = 16, [], 58
    rests = [(-14, -9, -.3, .8, 0), (3, -15, .25, 1, 1), (15, -7, .5, .76, 2), (-4, -4, -.12, .66, 3)]
    for i in range(n):
        air, cel = Cel(56, 68), Cel(56, 68)
        settled, gone = min(1, i / 3), max(0, (i - 9) / 6.4)
        bank(cel, 28, ground, (36 - 20 * settled) * (1 - .86 * gone), 25 * (1 - .3 * gone), .3, 3 * (1 - gone))
        for dx, dy, turn, size, which in rests:
            small = size * (1 - gone) ** .7
            if small > .3:
                slab(cel, 28 + dx, ground + dy * (1 - .7 * gone) - 14 * (1 - settled), turn + (1 - settled) * .8, small, which)
        for k, (dx, high, r) in enumerate(((-17, 20, 6.6), (13, 26, 7.4), (-3, 33, 7), (22, 12, 5), (-23, 9, 5), (4, 12, 6.4))):
            p = (i + .5) / (5.4 + k % 3)
            if p < 1:
                puff(air, 28 + dx * (1 + .2 * p), ground - high * (1 + .3 * p), r * (1.05 - .4 * p), 'ice', (3, 5, 5), max(0, p - .3) * 1.35, k)
        cel.outline(LINE)
        frames.append(over(cel, air))
    return {'frames': frames, 'fps': 12, 'glow': False, 'shaded': True, 'at': [28, 44], 'ground': 14}


def blizzard():
    """A storm with its foot planted: long scarves of snow driven round and round, the near ones white, the far ones blue."""
    n, frames, x = 10, [], 47.5
    # how high over the ground, how wide, how flat, how long (degrees), how thick, where it starts; each is one of three alike
    scarves = [(4, 41, 11, 72, 3.4, 0), (17, 45, 11, 62, 3, 47), (30, 42, 10, 74, 3.6, 95), (43, 34, 8, 66, 2.9, 20), (54, 24, 6, 60, 2.2, 70)]
    dice = np.random.default_rng(8)
    flakes = [(8 + 46 * a, 20 + 26 * b, 360 * c, 1 + int(d > .6)) for a, b, c, d in dice.random((44, 4))]
    for i in range(n):
        cel = Cel(96, 80)
        turn = 120 * i / n
        for front in (False, True):
            for high, rx, ry, long, thick, start in scarves:
                for k in range(3):
                    a = np.radians(np.linspace(start + 120 * k + turn, start + 120 * k + turn + long, 48))
                    way = np.stack([x + rx * np.cos(a), 66 - high + ry * np.sin(a)], 1)
                    near = np.sin(a)
                    keep = near > 0 if front else near <= 0
                    if not keep.any():
                        continue
                    r = thick * np.sin(np.pi * np.linspace(.04, 1, 48)) ** .7 * (1 if front else .7)
                    part = np.full((80, 96), -9.)
                    yy, xx = np.mgrid[0:80, 0:96]
                    for j in np.nonzero(keep)[0]:
                        part = np.maximum(part, r[j] - np.hypot(xx - way[j, 0], (yy - way[j, 1]) * 1.25))
                    bands(cel, part, RIME[1:] if front else ICE[2:4], (0, .7, 1.5))
            for high, rx, a0, size in flakes:
                a = math.radians(a0) + TURN * i / n
                if (math.sin(a) > 0) == front:
                    px, py = round(x + rx * math.cos(a)), round(66 - high + rx * .26 * math.sin(a))
                    cel.rect(px, py, px + size - 1, py + size - 1, C('ice', 5 if front else 3))
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 14, 'loop': True, 'glow': False, 'at': [48, 52], 'ground': 14}


def hail():
    """One stone of it, driven aslant, white behind it with its own speed."""
    frames = []
    for i in range(4):
        cel, t = Cel(20, 40), i / 4
        for k, (dx, y0, long) in enumerate(((-3, 6, 12), (0, 2, 18), (3, 9, 10))):
            y = y0 + 3 * ((t + k * .3) % 1)
            cel.line(12 + dx * .8 - (32 - y) * .28, y, 12 + dx * .8 - (32 - y - long) * .28, y + long, C('ice', 4 if k == 1 else 3))
        stone = Cel(20, 40)
        chunk(stone, 12, 32, 4.4, TURN * t, 'ice', (1, 3, 5), 0)
        stone.outline(LINE)
        frames.append(over(cel, stone))
    return {'frames': frames, 'fps': 16, 'loop': True, 'glow': False, 'at': [12, 33], 'from': [-42, -140]}


def hail_land():
    """It breaks where it lands and leaves a small claw of ice, that goes."""
    n, frames, ground = 7, [], 26
    seeds = [(-3, 0, -.5, 6, 1.7, .1), (3.4, .4, .5, 7, 1.8, .1), (0, 1.4, .06, 8.4, 2, .05)]
    for i in range(n):
        cel, air, t = Cel(28, 32), Cel(28, 32), i / n
        gone = max(0, (i - 4) / 4)
        growth(cel, 14, ground, lambda when: float(np.interp(t, (when, when + .12, when + .2), (0, 1.15, 1))) * (1 - gone), seeds)
        cel.outline(LINE)
        for k, a in enumerate((-150, -115, -80, -48, -20)):
            u = (i + .4) / (5 + k % 2)
            if u < 1:
                b = math.radians(a)
                bit(air, 14 + 15 * ease(u) * math.cos(b), ground - 3 + 15 * ease(u) * math.sin(b) + 9 * u * u, 2 if u < .6 else 1, C('ice', 5 if u < .5 else 4))
        frames.append(over(cel, air))
    return {'frames': frames, 'fps': 16, 'glow': False, 'shaded': True, 'at': [14, 18], 'ground': 8}


def ice_armour():
    """Five plates of ice that go round whoever wears them, slow, each taking the light as it comes to the left; one right behind
    is hidden by the body it guards."""
    n, frames, x, y = 12, [], 23.5, 28
    for i in range(n):
        cel = Cel(48, 52)
        plates = sorted(((TURN * (k / 5 + i / n / 5) - math.pi / 2, k) for k in range(5)), key=lambda one: math.sin(one[0]))
        for a, k in plates:
            px, py, near = x + 18.5 * math.cos(a), y + 7 * math.sin(a), math.sin(a)
            wide, tall = 2.4 + 2.2 * abs(math.sin(a)), 8.2 + 1.2 * near
            lit = 1 if math.cos(a) < -.35 else 0
            plate = Cel(48, 52)
            up, down, left, right, mid = (px, py - tall), (px, py + tall), (px - wide, py - tall * .3), (px + wide, py - tall * .3), (px - wide * .2, py - tall * .1)
            for pts, tone in (([up, left, mid], 4), ([up, mid, right], 3), ([left, down, mid], 3), ([mid, down, right], 1)):
                facet(plate, pts, 'ice', tone + lit)
            plate.line(round(px - .5), round(py - tall * .6), round(mid[0] - .5), round(mid[1]), C('ice', 5))
            if near > -.2 or abs(math.cos(a)) > .62:
                before(cel, plate, LINE)
        cel.outline(LINE)
        frames.append(cel)
    return {'frames': frames, 'fps': 10, 'loop': True, 'glow': False, 'at': [24, 28]}


def frozen_spring():
    """Water leaps up round whoever calls it, freezes as it stands, white from the foot up, then lets go and rains down on them."""
    n, frames, x, ground = 14, [], 27.5, 52
    jets = [(-1, 9, 18, 46, .3), (1, 9, 18, 45, .8), (-1, 12, 22, 35, 0), (1, 12, 22, 36, .5), (-1, 15, 24, 22, 1), (1, 15, 24, 23, 1.4)]
    WATER = [('ice', 0), ('ice', 1), ('ice', 2), ('ice', 4)]
    for i in range(n):
        cel, air = Cel(56, 64), Cel(56, 64)
        for s, near, far, high, late in jets:
            head = np.clip((i - late * .6 + .8) / 3.4, 0, 1)
            if i > 9 or head <= .05:
                continue
            path = curve((x + s * near, ground), (x + s * (near + 1), ground - high * 1.25), (x + s * far, ground - high * 1.1), (x + s * (far + 3), ground - high * .55))
            depth = deep(cel, path, [2.8, 2.6, 2.4, 2, .8], 0, head)
            frozen = np.clip((i - 3.4) / 2.4, 0, 1)
            up = np.arange(64)[:, None] > ground - (high * 1.05) * frozen
            bands(cel, depth, WATER, (0, .7, 1.4, 2.2))
            if frozen > 0:
                for tone, mark in zip(ICE[1:], (0, .6, 1.2, 1.7, 2.3)):
                    cel.fill((depth > mark) & up, *tone)
        rx = 17 * min(1, .4 + i * .2) * (1 if i < 10 else 1 - (i - 9) * .2)
        pool = disc(cel, x, ground + 2, rx, rx * .27)
        cel.fill(pool & ~cel.a, 'ice', 2 if i < 4 else 3)
        cel.fill(disc(cel, x - 3, ground + 1, rx * .6, rx * .12) & pool, 'ice', 4 if i < 4 else 5)
        if i > 9:  # it lets go
            p = (i - 9) / 4.6
            for k in range(26):
                s = 1 if k % 2 else -1
                px = x + s * (6 + (k * 7) % 21)
                py = ground - 44 + (k * 11) % 26 + 34 * p * (.7 + .3 * ((k * 5) % 7) / 6)
                if py < ground + 2:
                    air.rect(round(px), round(py), round(px) + (k % 3 == 0), round(py) + (2 if p < .6 else 1), C('ice', 5 if k % 3 else 3))
        if 3 < i < 10:
            glint(cel, 20 + 12 * (i - 4), 4)
        cel.outline(LINE)
        frames.append(over(cel, air))
    return {'frames': frames, 'fps': 14, 'glow': False, 'at': [28, 38], 'ground': 14}


SPELLS = {f.__name__: f() for f in (frost_spear, spear_pinned, rime, rime_wide, ice_crown, zero_hush, rime_wall, rime_wall_out, ice_tomb, rime_sheet, avalanche, avalanche_out, blizzard, hail, hail_land, ice_armour, frozen_spring)}
