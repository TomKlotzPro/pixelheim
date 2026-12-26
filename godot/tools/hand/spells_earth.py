"""The fights' effects of wood, ice and stone, the lights that rise round the hero, and the marks over a foe's head
(spells.py says how a family is written). Every frame is a function of the time gone, 0 to 1.
"""
import math
import numpy as np
from kit import C, INK, Cel, grow, rng

TURN = 2 * math.pi


def field(cel):
    """The middle of each pixel."""
    y, x = np.mgrid[0:cel.h, 0:cel.w]
    return x + .5, y + .5


def key(t, *at):
    """A value that goes through (time, value), straight between them."""
    return float(np.interp(t, [a for a, _ in at], [v for _, v in at]))


def over(*cels):
    """Cels laid one on the other, the first at the back."""
    out = Cel(cels[0].w, cels[0].h)
    for c in cels:
        out.put(c, 0, 0)
    return out


def facet(cel, pts, ramp, tone):
    """A flat face: the pixels whose middle lies in it."""
    x, y = field(cel)
    inside = np.zeros(x.shape, bool)
    for (x0, y0), (x1, y1) in zip(pts, pts[1:] + pts[:1]):
        if y0 != y1:
            inside ^= ((y0 > y) != (y1 > y)) & (x < (x1 - x0) * (y - y0) / (y1 - y0) + x0)
    cel.fill(inside, ramp, tone)


BROKEN = [  # corners of a broken piece: an angle and how far out it stands
    [(.1, 1), (1.2, .75), (2.1, 1), (3.4, .8), (4.2, 1), (5.3, .85)],
    [(.4, 1), (1.6, .8), (2.9, 1), (4.0, .7), (5.1, 1)],
    [(0, 1), (.9, .7), (2.4, .9), (3.3, 1), (4.6, .65), (5.5, .8)],
    [(.2, 1.15), (1.5, .55), (3.2, 1.1), (4.6, .6)],
]


def chunk(cel, x, y, r, turn, ramp, tones, which=0):
    """A broken piece as it tumbles: its faces meet at a point toward the light and each takes a tone (dark, mid, light)."""
    pts = [(x + r * k * math.cos(a + turn), y + r * k * math.sin(a + turn)) for a, k in BROKEN[which % len(BROKEN)]]
    top = (x - r * .2, y - r * .25)
    for p, q in zip(pts, pts[1:] + pts[:1]):
        mx, my = (p[0] + q[0]) / 2 - x, (p[1] + q[1]) / 2 - y
        lit = -(mx * .6 + my * .8) / max(.01, math.hypot(mx, my))
        facet(cel, [top, p, q], ramp, tones[0] if lit < -.3 else tones[1] if lit < .5 else tones[2])


def puff(cel, x, y, r, ramp, tones, gone=0., eaten=.9):
    """A roll of dust, wider than high, lit from the upper left (dark, mid, light); `gone` eats it from the side `eaten` until a rim is left."""
    X, Y = field(cel)
    X, Y = (X - x) * .85, (Y - y) * 1.15
    ball = np.hypot(X, Y) <= r
    if gone > 0:
        ball &= np.hypot(X - r * .65 * math.cos(eaten), Y - r * .65 * math.sin(eaten)) > r * gone * 1.35
    cel.fill(ball, ramp, tones[1])
    cel.fill(ball & (np.hypot(X + r * .3, Y + r * .4) > r * 1.05), ramp, tones[0])
    cel.fill(ball & (np.hypot(X + r * .4, Y + r * .45) < r * .6), ramp, tones[2])


def bit(cel, x, y, size, code):
    """A flying bit, a square `size` px wide."""
    x, y = round(x - size / 2), round(y - size / 2)
    if size > 0 and x + size > 0 and y + size > 0:
        cel.rect(x, y, x + size - 1, y + size - 1, code)


# What flies: drawn pointing up.

FEATHERS = [  # three feathers as they turn round the shaft, one dyed red
    ['..w..', '.rwd.', 'rrwdd', 'rrwdd', 'rrwdd', 'r.w.d', '..n..'],
    ['..w..', '..r..', '.crd.', '.crd.', '.crd.', '.crd.', '..n..'],
    ['..w..', '.cws.', 'ccwss', 'ccwss', 'ccwss', 'c.w.s', '..n..'],
    ['..w..', '..c..', '.dcd.', '.dcd.', '.dcd.', '.dcd.', '..n..'],
]


def arrow(t):
    """A shaft, an iron head, feathers that turn round it, and the wind it leaves."""
    air, cel = Cel(16, 24), Cel(16, 24)
    for x, phase in ((3, 0), (11, .5), (7, .75)):
        p = (t + phase) % 1
        top = round((9 if x != 7 else 17) + p * (10 if x != 7 else 5))
        air.line(x, top, x, top + round(1 + 4 * math.sin(p * math.pi)), C('mist', 4 if p < .7 else 3))
    cel.rect(7, 5, 7, 11, C('timber', 4))
    cel.map(5, 11, FEATHERS[int(t * 4) % 4], {'w': C('timber', 3), 'n': C('ivory', 3), 'r': C('madder', 3), 's': C('madder', 2), 'c': C('ivory', 4), 'd': C('ivory', 2)})
    cel.map(5, 1, ['..i..', '.lid.', '.lid.', 'llidd', 'l.r.d'], {'i': C('iron', 5), 'l': C('iron', 4), 'd': C('iron', 2), 'r': C('madder', 2)})
    cel.outline()
    return over(air, cel)


def ice_arrow(t):
    """A shard of ice cut in long faces, a glint that runs down it, and the frost it sheds."""
    air, cel = Cel(16, 24), Cel(16, 24)
    for k, side in enumerate((-2.5, 2, -.5, 3, -1.5)):
        p = (t + k / 5) % 1
        bit(air, 8 + side * (.5 + p), 15 + p * 8, 2 if p < .8 else 1, C('ice', 5 if p < .35 else 4 if p < .7 else 3))
    for lean in (-1, 1):  # the spurs
        facet(cel, [(8 + lean * 5.2, 9.2), (8 + lean * 1.6, 12.5), (8 + lean * 1.2, 16.5)], 'ice', 3 if lean < 0 else 2)
        facet(cel, [(8 + lean * 5.2, 9.2), (8 + lean * 3.6, 14), (8 + lean * 1.2, 16.5)], 'ice', 2 if lean < 0 else 1)
    tip, left, right, tail, ridge, inner = (8, 1), (4.4, 8.4), (11.6, 8.4), (8, 18.6), (7, 10), (9.4, 8.6)
    for pts, tone in (([tip, left, ridge], 4), ([tip, ridge, inner], 5), ([tip, inner, right], 2), ([left, ridge, tail], 3), ([ridge, inner, tail], 4), ([inner, right, tail], 1)):
        facet(cel, pts, 'ice', tone)
    X, Y = field(cel)
    at = X * .6 + Y - t * 34 + 4
    cel.shade((at > 0) & (at < 3), 1)
    cel.outline(C('ice', 0))
    return over(air, cel)


def before(cel, piece, line):
    """A piece set before the others, a dark line where it crosses them."""
    cel.c = np.where(grow(piece.a) & ~piece.a & cel.a, line, cel.c)
    cel.put(piece, 0, 0)


def plate(cel, pts, thick, tone=4):
    """A piece of dry ground, its corners clockwise: its top in one light tone, a lighter line on the edges toward the
    light, and under it its broken side in the dark."""
    piece = Cel(cel.w, cel.h)
    edges = list(zip(pts, pts[1:] + pts[:1]))
    for p, q in edges:
        if q[0] < p[0]:
            facet(piece, [p, q, (q[0], q[1] + thick), (p[0], p[1] + thick)], 'soil', 2 if q[1] < p[1] else 1)
    facet(piece, pts, 'earth', tone)
    top = piece.c == C('earth', tone)
    lit = top & ~np.roll(top, 1, 1) | top & ~np.roll(top, 1, 0)
    piece.shade(lit, 1)
    before(cel, piece, INK)


def tipped(pts, lift, way):
    """Corners raised `lift` px on the side `way` points to, held at the other: a slab on its hinge."""
    mx, my = np.mean(pts, axis=0)
    along = [(x - mx) * math.cos(way) + (y - my) * math.sin(way) for x, y in pts]
    low, high = min(along), max(along)
    return [(x, y - lift * (d - low) / (high - low)) for (x, y), d in zip(pts, along)]


HEAVED = [  # the slabs a stampede tips up, no two alike: corners, the side that rises, when the wave has it, how high
    ([(13.4, 14), (16.4, 7.4), (21.8, 10.4), (19.6, 14.6)], -1.2, .3, 4),
    ([(2, 17.4), (3.2, 11), (6.4, 16.4)], -1.6, .8, 3),
    ([(3.8, 15.4), (8.2, 6.4), (14.4, 9.4), (11, 16.4)], -1.3, .05, 4.2),
    ([(13.2, 18.6), (17.2, 15.6), (21.8, 17.6), (16, 20)], .4, .55, 2.4),
]


def stomp(t):
    """The ground thrown up ahead of a stampede: slabs that rise and fall one after the other over a black crack, stones
    ahead of them, dust low behind."""
    dust, crack, cel = Cel(24, 24), Cel(24, 24), Cel(24, 24)
    for x, phase, r, eaten in ((4, 0, 2.2, 1.2), (19.5, .4, 2.8, 2), (11, .7, 2.5, .6)):
        p = (t + phase) % 1
        puff(dust, x + (x - 12) * .2 * p, 17.5 + 4 * p, r * (.7 + .6 * p), 'cinders', (3, 5, 6), max(0, p - .4) * 1.6, eaten)
    facet(crack, [(2, 19), (4, 14), (9, 15), (13, 10), (16, 14), (21, 13), (20, 17), (15, 18), (14.4, 22.6), (11.4, 19.4), (8, 21.6), (6, 19)], 'ink', 0)
    for pts, way, phase, high in HEAVED:
        up = .5 + .5 * math.sin(TURN * (t - phase))
        plate(cel, tipped(pts, high * up, way), 1.6 + 1.7 * up)
    for x, phase, r, way in ((8, 0, 2, -.5), (17.5, .5, 2.3, .4)):
        p = (t + phase) % 1
        if .15 < p < .9:
            piece = Cel(24, 24)
            chunk(piece, x + way * 6 * p, 8 - 22 * p * (1 - p), r, phase * 9 + p * 4, 'boulder', (1, 3, 5), int(phase * 4))
            before(cel, piece, INK)
    cel.outline()
    return over(dust, crack, cel)


# What lands on a foe.

def crystal(cel, x, y, lean, tall, half, lit=0, crack=False):
    """A crystal of ice up from (x, y): three long faces, the left one in the light."""
    up, side = (math.sin(lean), -math.cos(lean)), (math.cos(lean), math.sin(lean))

    def at(across, along):
        return x + side[0] * across * half + up[0] * along * tall, y + side[1] * across * half + up[1] * along * tall
    piece = Cel(cel.w, cel.h)
    tip = at(-.1, 1)
    for low, high, k0, k1, tone in ((-.8, -1, .76, .68, 4), (-.3, -.35, .68, .74, 5), (.35, .4, .74, .6, 2)):
        nxt = {-.8: (-.3, -.35), -.3: (.35, .4), .35: (.85, 1)}[low]
        facet(piece, [at(low, 0), at(high, k0), tip, at(nxt[1], k1), at(nxt[0], 0)], 'ice', tone + lit)
    X, Y = field(piece)
    foot = (Y - y) * -1 < tall * .22
    piece.shade(foot, -1)
    if crack:
        for a, b in (((-.9, .3), (.1, .42)), ((.1, .42), (.9, .3)), ((.1, .42), (-.2, .7)), ((-.6, .72), (.5, .62))):
            (x0, y0), (x1, y1) = at(*a), at(*b)
            piece.c, was = piece.c.copy(), piece.a
            piece.line(math.floor(x0), math.floor(y0), math.floor(x1), math.floor(y1), C('ice', 0))
            piece.c = np.where(was, piece.c, -1)
    before(cel, piece, C('ice', 1))


FROZEN = [  # the ice that seizes: where each stands, its lean, how tall, half its width; the ones at the back first
    (6.5, 27.5, -.36, 13, 2.3), (25.6, 27.5, .36, 14, 2.4), (9.8, 28.6, -.1, 23, 3.2), (22.8, 28.6, .14, 20.5, 3.1),
    (13, 30, -.24, 8.5, 2), (19.2, 30, .18, 10.5, 2.1), (16, 30.4, .02, 6, 1.9),
]


def shatter(whole, seeds, moved, near):
    """A picture broken at `seeds`: each part goes where `moved(k)` says, and only what is `near` its middle is left of it."""
    X, Y = field(whole)
    far = np.stack([np.hypot(X - x, Y - y) for x, y in seeds])
    out = Cel(whole.w, whole.h)
    for k in range(len(seeds)):
        part = Cel(whole.w, whole.h)
        part.c = np.where((far.argmin(0) == k) & (far[k] <= near), whole.c, -1)
        dx, dy = moved(k)
        out.put(part, round(dx), round(dy))
    return out


def standing(up, lit=-1, crack=False, flash=0):
    cel = Cel(32, 32)
    for k, (x, y, lean, tall, half) in enumerate(FROZEN):
        crystal(cel, x, y, lean, tall * up, half, flash or int(k == lit), crack)
    return cel


ICE_BREAKS = [(8, 9), (9, 16), (10, 23), (4, 22), (24.5, 11), (23, 18), (22, 25), (28.5, 21), (13, 27), (18.5, 26)]


def ice_crystals(t):
    """Ice shuts on the foe in one frame, holds, cracks through, and comes down in pieces."""
    air = Cel(32, 32)
    if t < .6:
        cel = standing(key(t, (0, .8), (.11, 1.08), (.22, 1)), lit={3: 2, 4: 3}.get(round(t * 9), -1), crack=t > .5, flash=int(t < .1))
        for k in range(5 if t < .3 else 0):  # needles of frost, thrown off as it shuts
            a, far = -math.pi * (.2 + .15 * k), 9 + 34 * t
            air.line(16 + far * math.cos(a), 20 + far * math.sin(a), 16 + (far + 4 - 9 * t) * math.cos(a), 20 + (far + 4 - 9 * t) * math.sin(a), C('ice', 5 if t < .2 else 4))
    else:
        p = (t - .6) / .4
        cel = shatter(standing(1), ICE_BREAKS, lambda k: ((ICE_BREAKS[k][0] - 16) * (.14 + .22 * p), min(29.5 - ICE_BREAKS[k][1], 26 * p * p - 2 * (k % 2))), 5 - 4 * p)
    cel.outline()
    return over(air, cel)


SPIKE = [  # a tooth of stone, face by face, from its foot up: the side in the light, its ledges, the side away
    ([(-8, 0), (-6.5, 5), (-6.8, 7.5), (-4.4, 9), (-.6, 9.6), (-1.6, 0)], 3), ([(-4.4, 9), (-4.2, 15), (-2.6, 17), (.2, 17.4), (-.6, 9.6)], 4),
    ([(-2.6, 17), (-3, 21), (-1.4, 23.5), (-.4, 29), (1.4, 31), (.9, 22), (.2, 17.4)], 5), ([(-6.8, 7.6), (-4.4, 9.4), (-.8, 9.8), (-3.6, 6.4)], 5),
    ([(-1.6, 0), (-.6, 9.6), (5, 9), (7, 6.5), (8, 0)], 1), ([(-.6, 9.6), (.2, 17.4), (3.4, 17), (5.6, 14.5), (5, 9)], 1),
    ([(.2, 17.4), (.9, 22), (1.4, 31), (2.8, 26.5), (3, 24.5), (4.4, 22), (3.4, 17)], 2), ([(3.6, 17.2), (5.8, 14.5), (1.6, 13)], 3), ([(5, 9.2), (7.2, 6.5), (8, 0), (3.4, 4)], 2),
]


def tooth(cel, x, y, tall, wide, lean):
    piece = Cel(cel.w, cel.h)
    for pts, lit in SPIKE:
        facet(piece, [(x + px * wide + py * lean, y - py * tall) for px, py in pts], 'boulder', lit)
    before(cel, piece, C('boulder', 0))


ROCK_BREAKS = [(17, 9), (15, 16), (19, 18), (13, 24), (18, 27), (12, 32), (20, 33), (25, 27), (26, 33), (7, 31)]


def rock_spike(t):
    """A tooth of stone out of the ground under the foe, two lesser beside it; it stands, breaks and is rubble."""
    dust, cel, low = Cel(32, 40), Cel(32, 40), Cel(32, 40)
    foot = 36
    for k, (x, way, r) in enumerate(((9, -1, 3), (23, 1, 3.6), (5, -.6, 2.2), (28, .5, 2.4))):
        p = max(0, t - .06 * k)
        puff(dust, x + way * 6 * p ** .6, foot - 1 - 7 * p, r + 1.6 * p, 'cinders', (3, 5, 6), max(0, p - .4) * 1.55)
    for x, way, r in ((12, -1, 2.8), (20.5, 1, 2)):
        p = max(0, t - .1)
        if p:
            puff(low, x + way * 9 * p, foot + .5 - 2 * p, r + p, 'cinders', (4, 5, 6), max(0, p - .25) * 1.6)
    up = key(t, (0, .8), (.12, 1.07), (.24, 1))
    tooth(cel, 25.5, foot, .5 * up, .5, .12)
    tooth(cel, 7, foot, .36 * up, .45, -.2)
    tooth(cel, 16, foot + 1, up, 1, 0)
    if t > .5:
        p = (t - .5) / .5
        cel = shatter(cel, ROCK_BREAKS, lambda k: ((ROCK_BREAKS[k][0] - 16) * (.25 + .7 * p) + (k % 3 - 1) * 2 * p, min(foot - 2 - ROCK_BREAKS[k][1], 40 * p * p - 2 * (1 - p) * (k % 2))), 6 - 4.4 * p)
    for k, (way, high, r) in enumerate(((-13, 20, 3), (12, 25, 2.2), (8, 13, 2.6), (-8, 30, 1.8))):
        p = t * 1.5 + .16
        if p < 1:
            piece = Cel(32, 40)
            chunk(piece, 16 + way * (.4 + .75 * p), foot - 2 - 4 * high * p * (1 - p), r, k + p * 5, 'soil', (1, 3, 5), k)
            before(cel, piece, INK)
    cel.outline()
    return over(dust, cel, low)


SLABS = [  # corners of broken ground, clockwise
    [(-1, .2), (-.6, -.85), (.95, -.5), (.55, .8)], [(-.9, -.1), (.3, -1), (1, .6), (-.35, .75)], [(-1, .55), (.05, -.95), (1, .4)], [(-1, .05), (.25, -.6), (1, .1), (-.2, .5)],
]
THROWN = [  # what the ground breaks into: the way it goes, how far, how high, how big, its shape, how it turns; far ones first
    (-1.3, 7, 28, 3.6, 2, 5), (-2.3, 15, 21, 8.4, 0, -2.4), (-.5, 15, 18, 6.6, 1, 3), (-2.95, 19, 17, 3, 2, 6), (-.05, 19, 23, 2.8, 3, -6),
    (2.7, 17, 10, 5.6, 1, 3), (.6, 17, 13, 4.4, 2, -4), (1.6, 6, 7, 3.4, 3, 5),
]
HINGED = [  # as they stand in the first frame, still held at their outer end: corners, the side that rises, how high
    ([(9, 32.4), (13, 26), (24.6, 28), (22, 33.6)], -.4, 9), ([(26, 32), (27, 28), (37, 28.6), (38.6, 32.6), (31, 35)], 3.5, 6),
    ([(5.6, 37), (12, 34), (20.6, 36), (15, 41.6)], 0, 5), ([(28.6, 38), (36, 34.6), (43, 38.6), (33, 41.4)], 3.2, 3.6), ([(18, 43), (24.6, 37.6), (30, 42.6)], -1.6, 4),
]


def rock_shards(t):
    """The ground breaks like a star and is thrown, from one great slab to splinters that turn over as they go; dust last."""
    ground, dust, cel, front = Cel(48, 48), Cel(48, 48), Cel(48, 48), Cel(48, 48)
    cx, cy = 24, 36
    go = key(t, (0, .2), (.11, .4), (.22, .52), (1, 1.1))
    if t < .8:  # the cracks it leaves, shut from their ends
        reach = 1 - max(0, t - .35) * 2
        for a, long, wide in ((-2.9, 21, 2.6), (-2.2, 13, 1.6), (-1.0, 13, 2), (-.2, 21, 2.2), (.7, 16, 2.8), (1.6, 9, 1.8), (2.4, 17, 2)):
            x, y = math.cos(a) * long * reach, math.sin(a) * long * reach * .5
            nx, ny = -math.sin(a) * wide * reach, math.cos(a) * wide * reach * .7
            facet(ground, [(cx - nx, cy - ny), (cx + x * .45 + nx * 1.1, cy + y * .45 + ny * 1.4), (cx + x, cy + y), (cx + x * .55 - nx * .3, cy + y * .55 - ny * .1), (cx + nx, cy + ny)], 'ink', 0)
    for a, r, late, low in ((-2.7, 3.4, 0, 0), (-.5, 4.6, 0, 0), (-1.8, 3, .1, 0), (.3, 3, .04, 1), (2.3, 4.4, .02, 1), (1.3, 2.4, .1, 1)):
        p = max(0, t - late)
        puff(front if low else dust, cx + math.cos(a) * (8 + 13 * p ** .55), cy + math.sin(a) * (2 + 5 * p ** .55) - 6 * p, r * (.8 + .7 * p ** .5), 'cinders', (3, 5, 6), max(0, p - .3) * 1.4, a + 2.2)
    if t < .05:
        for pts, way, high in HINGED:
            plate(cel, tipped(pts, high, way), 3)
        cel.outline()
        return over(ground, cel)
    if t < .4:  # the earth that follows the slabs up, in a few great jets that leave the ground from below
        for a, far, high, size, _, _ in THROWN[:5]:
            x, y = cx + math.cos(a) * far * go ** .55, cy + math.sin(a) * far * .5 * go - 4 * high * go * (1 - go)
            off = max(0, t - .1) * 2.6
            foot = (cx + (x - cx) * off, cy + 1 + (y - cy) * off)
            wide = size * .62 * (1 - off)
            for k, tone in ((-1, 4), (1, 2)):
                facet(cel, [foot, (foot[0] + k * wide, foot[1] - 1), (foot[0] * .45 + x * .55 + k * wide * .8, foot[1] * .45 + y * .55), (x, y)], 'soil', tone)
    for k, (a, far, high, size, which, turns) in enumerate(THROWN):
        x, y = cx + math.cos(a) * far * go ** .55, cy + math.sin(a) * far * .5 * go - max(0, 4 * high * go * (1 - go))
        size *= min(1, max(0, 1.75 - go))
        spin, flat = k * .7 + turns * (go - .2) * .5, math.cos(turns * (go - .2) + .45)
        c, d = math.cos(spin), math.sin(spin)
        squash = max(.3, abs(flat)) * .85
        pts = [(x + (px * c - py * d) * size, y + (px * d + py * c) * size * squash) for px, py in SLABS[which]]
        plate(cel, pts, max(1.4, size * .4), 4 if flat > 0 else 2)
    cel.outline()
    return over(ground, dust, cel, front) if t > .15 else over(ground, dust, front, cel)


# What rises round the hero: 32 x 40, their chest at (16, 24), their feet at y 35, the top of their head at y 9.

def ring(cel, y, rx, ry, near, far, a0=0., a1=TURN, thick=1, x=16):
    """A ring round one who stands in it, from `a0` to `a1`: its near half before them, its far half cut where they are."""
    for a in np.arange(a0, a1, .7 / max(rx, 1)):
        px, py = x + rx * math.cos(a), y + ry * math.sin(a)
        if math.sin(a) > -.12:
            for j in range(thick):
                cel.dot(math.floor(px), math.floor(py) - j, near)
        elif abs(px - x) > 6.5 or y < 10 or y - ry > 34:
            cel.dot(math.floor(px), math.floor(py), far)


def star(cel, x, y, size, bright, dim):
    """A mote of light: a cross that closes to a point."""
    x, y = math.floor(x), math.floor(y)
    if size > 1:
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            cel.dot(x + dx, y + dy, dim)
    if size > 0:
        cel.dot(x, y, bright)


def divine_heal(t):
    """A ring of gold light rises from the feet with its rays under it, and opens over the head."""
    cel = Cel(32, 40)
    y, r = key(t, (0, 35), (.09, 33), (.55, 6), (1, 5)), key(t, (0, 10), (.12, 14), (.4, 12), (.56, 7), (.68, 9), (1, 12))
    low = key(t, (0, 38), (.2, 37), (.7, 8))
    for k, (x, late) in enumerate(((3, .07), (5, 0), (7, .03), (9, .1), (23, .04), (25, .1), (27, 0), (29, .06))):
        top, foot = y + 3 + 26 * late, low - 8 * (k % 3) * t + 22 * late
        if foot - top > 2 and t < .72:
            for j in range(int(top), min(39, int(foot))):
                p = (j - top) / (foot - top)
                cel.dot(x, j, C('gold', 4 if p < .3 else 3 if p < .6 else 2))
                if k % 3 == 1 and p < .6:
                    cel.dot(x + 1, j, C('gold', 2))
    if t < .62:
        ring(cel, y, r, r * .3, C('gold', 5), C('gold', 3), thick=2)
        ring(cel, y + 2, r, r * .3, C('gold', 2), C('gold', 1))
        ring(cel, y, r, r * .3, C('gold', 5), C('gold', 3), thick=2)
    else:
        p = (t - .62) / .38
        ring(cel, y, r, r * .3, C('gold', 5 if p < .4 else 4 if p < .8 else 2), C('gold', 4 if p < .4 else 2))
        for k in range(9):  # the rays of what opened over the head
            a = math.pi * (.06 + .11 * k)
            long = (4.5 if k % 2 == 0 else 2.5) * math.sin(math.pi * min(1, .3 + p))
            x0, y0 = 16 - math.cos(a) * (r + 1.5), 5 - math.sin(a) * (r * .32 + 1.5) + 2
            if long > 1:
                cel.line(round(x0), round(y0), round(x0 - math.cos(a) * long), round(y0 - math.sin(a) * long), C('gold', 4 if p < .6 else 2))
    for x, late in ((6, .1), (25.5, .2), (11, .32), (21, .42), (4, .45), (28, .5)):
        p = (t - late) / .5
        if 0 < p < 1:
            star(cel, x + math.sin(p * 5 + x), 34 - 24 * p, 2 if p < .7 else 1, C('gold', 5), C('gold', 3))
    return cel


LEAF = [['..l..', '.lld.', '.lvd.', '.lvd.', '..v..'], ['...ll', '.llvd', '.lvdd', '.vdd.', 'v....']]


def leaf(cel, x, y, way):
    """A leaf that points `way`, in eighths of a turn from straight up."""
    rows = np.rot90(np.array([list(r) for r in LEAF[way % 2]]), -(way % 8 // 2))
    piece = Cel(cel.w, cel.h)
    piece.map(round(x) - 2, round(y) - 2, [''.join(r) for r in rows], {'l': C('leaf', 5), 'd': C('leaf', 3), 'v': C('leaf', 6)})
    before(cel, piece, C('leaf', 0))


def vitality_heal(t):
    """Life that climbs: a green thread winds up round the hero, and the leaves it carries open and drift off."""
    air, cel = Cel(32, 40), Cel(32, 40)
    head, tail = key(t, (0, .12), (.6, 1.02)), key(t, (.12, 0), (.85, 1.02))

    def on(u, turn):
        a = TURN * (1.35 * u + turn)
        return 16 + (13 - 3.5 * u) * math.cos(a), 36 - 30 * u + 3 * math.sin(a), math.sin(a)
    for turn in (.1, .6):
        for u in np.arange(max(0, tail), min(1, head), .004):
            x, y, near = on(u, turn)
            lead = (u - tail) / max(.01, head - tail)
            if near > -.1:
                for j in range(2 if lead > .45 else 1):
                    air.dot(math.floor(x), math.floor(y) - j, C('leaf', 6 if lead > .7 else 5 if lead > .3 else 4))
            elif abs(x - 16) > 6.5:
                air.dot(math.floor(x), math.floor(y), C('leaf', 4 if lead > .4 else 3))
    for k, (u, turn, spin) in enumerate(((.1, .1, 1), (.26, .6, 7), (.42, .1, 1), (.55, .6, 6), (.7, .1, 0), (.84, .6, 7), (.97, .1, 1))):
        born = .6 * (u - .12) / .9 + .03
        p = (t - born) / .5
        if 0 <= p < 1:
            x, y, near = on(u, turn)
            out = 1 if x > 16 else -1
            x, y = x + out * 3.5 * p + 1.2 * math.sin(p * 7 + k), y - 9 * p ** .7 + 3 * p * p
            if p < .8:
                leaf(cel, min(29, max(2, x)), max(2.6, y), (spin + int(p * 3) * out) % 8)
            else:
                bit(air, x, y, 2, C('leaf', 5))
    cel.outline()
    for x, late in ((8, .15), (24, .3), (12, .45), (21, .55)):
        p = (t - late) / .4
        if 0 < p < 1:
            star(air, x, 33 - 20 * p, 2 if .15 < p < .7 else 1, C('leaf', 6), C('jelly', 4))
    return over(air, cel)


def ward(u):
    """The edge of the ward, from the foot (0) up one side to its point (1): how far out, how high."""
    return 13.2 * math.sin(math.pi * u ** .8) ** .72 if 0 < u < 1 else 0, 38 - 36 * u


def light_barrier(t):
    """Two arcs of light close round the hero like the glass of a lantern, meet over the head, hold, and come apart."""
    cel = Cel(32, 40)
    shut = key(t, (0, .3), (.22, 1))
    gone = max(0, t - .68) / .32
    steps = np.arange(0, shut, .006)
    for side in (-1, 1):
        for u in steps:
            far, y = ward(u)
            if gone and (math.sin(u * 23 + side) * .5 + .5) < gone * 1.1:
                continue
            x = 16 + side * (far + gone * 2)
            lead = u > shut - .16 and shut < 1
            glint = abs(u - (t - .22) * 2.4) < .07
            tone = 5 if lead or glint or .2 < t < .3 else 4 if side < 0 else 3
            cel.dot(math.floor(x - (side > 0) * .01), math.floor(y), C('gold', tone if gone < .6 else 3))
            if (tone == 5 or side < 0) and gone < .5:
                cel.dot(math.floor(x) - side, math.floor(y), C('gold', 3 if tone == 5 else 2))
            if .2 < t < .8 and far > 6:
                cel.dot(math.floor(x) - 2 * side, math.floor(y), C('gold', 1))
    if .15 < t < .75:  # the leads of the glass
        for u, tone in ((.32, 2), (.66, 2)):
            far, y = ward(u)
            ring(cel, y, far - 1, 2.6, C('gold', tone), C('gold', 1))
    if .18 < t < .42:
        long = key(t, (.18, 5), (.26, 7), (.42, 1))
        for dx, dy in ((0, -1), (1, 0), (-1, 0), (0, 1)):
            cel.line(16, 3, round(16 + dx * long), round(3 + dy * min(long, 3 if dy < 0 else 9)), C('gold', 5))
    return cel


def tongue(cel, x, y, tall, wide, bend, tones, lift=0.):
    """A lick of heat from (x, y): broad low down, drawn out to a point that leans; `lift` 0..1 takes it off its foot."""
    X, Y = field(cel)
    u = (y - Y) / max(1, tall)
    side = x + bend * u * u * 1.2 - bend * .35 * np.sin(u * 5)
    half = wide * np.clip(np.sin(np.pi * np.clip(u * .72 + .28, 0, 1)) * (1 - u * .35), 0, 1)
    if lift > 0:
        half = half * np.clip((u - lift * .8) * 5, 0, 1)
    inside = (u > 0) & (u < 1)
    for k, tone in enumerate(tones):
        cut = 1 - k / len(tones)
        cel.fill(inside & (np.abs(X - side - k * .3) < half * cut) & (u < 1 - k * .17), 'red', tone)


def muscle_up(t):
    """Red heat drawn in from all round to the heart, then let out at once in tongues that stand round the hero."""
    air, cel = Cel(32, 40), Cel(32, 40)
    if t < .3:
        p = t / .3
        for k in range(9):
            a = TURN * k / 9 + .3
            far = 17 - 9 * p + (k % 3)
            long = 5 + 2 * (k % 2) - 2 * p
            x0, y0 = 16 + math.cos(a) * far, 24 + math.sin(a) * far * 1.05
            x1, y1 = 16 + math.cos(a) * (far - long), 24 + math.sin(a) * (far - long) * 1.05
            air.line(round(x0), round(y0), round(x1), round(y1), C('red', 2 if p < .5 else 3))
            air.line(round((x0 + x1) / 2), round((y0 + y1) / 2), round(x1), round(y1), C('red', 3 if p < .5 else 4))
        ring(air, 35, 14 - 5 * p, 4.4 - 1.6 * p, C('red', 2), C('red', 1))
        return air
    p = (t - .3) / .7
    grown = key(p, (0, .72), (.14, 1.06), (.3, 1), (1, 1.1))
    for k, (x, tall, wide, bend) in enumerate(((3.6, 21, 2.6, -1.5), (28.4, 24, 2.8, 1.6), (7.6, 31, 3.4, -2.2), (24.4, 28, 3.2, 1.4))):
        gone = max(0, p - .24 - .05 * (k % 2)) * 1.35
        if gone < 1:
            piece = Cel(32, 40)
            tongue(piece, x + math.sin(p * 9 + k) * .7, 36 - 6 * gone, tall * grown, wide * (1 - gone * .75), bend, (1, 2, 3, 4) if gone < .4 else (1, 2, 3), gone)
            before(cel, piece, C('red', 0))
    for k, (x, tall) in enumerate(((11, 7), (16, 5), (20.6, 8))):
        if p < .4:
            piece = Cel(32, 40)
            tongue(piece, x, 39, tall * grown * (1 - p), 2.4, .8 * (k - 1), (1, 2, 3))
            before(cel, piece, C('red', 0))
    cel.outline()
    if p < .5:
        ring(air, 35, 10 + 11 * p, 3.4 + 3 * p, C('red', 4 if p < .2 else 3), C('red', 2), thick=2 if p < .2 else 1)
    for k in range(6):
        q = p * 1.25 - .05 * k
        if .1 < q < 1:
            a = -math.pi * (.12 + .152 * k)
            bit(air, 16 + math.cos(a) * (8 + 9 * q), 20 + math.sin(a) * (10 + 11 * q), 2, C('red', 4 if q < .6 else 2))
    return over(air, cel)


def haste(t):
    """A dial of pale light at the feet: its hand runs round faster and faster, and each hour it passes stands up in light."""
    cel = Cel(32, 40)
    cy, rx, ry = 34, 14, 4.8
    turned = 2.6 * key(t, (0, .06), (.3, .22), (.6, .56), (.85, 1), (1, 1.25))
    out = max(0, t - .82) / .18
    ring(cel, cy, rx, ry, C('blue', 3 if out < .5 else 2), C('blue', 2))
    for k in range(12):
        a = TURN * k / 12 - math.pi / 2
        since = turned - k / 12
        ago = since % 1 if since >= 0 else 9
        x, y = 16 + rx * math.cos(a), cy + ry * math.sin(a)
        if abs(x - 16) < 6.5 and math.sin(a) < 0:
            continue
        tall = max(2, 22 * max(0, 1 - ago * 1.7) ** 1.3 * min(1, .5 + t)) * (1 - out * .6)
        for j in range(int(tall)):
            u = j / tall
            cel.dot(math.floor(x), math.floor(y) - j, C('blue', 4 if u < .45 else 3 if u < .75 else 2))
            if ago < .12 and u < .7:
                cel.dot(math.floor(x) + (1 if x < 16 else -1), math.floor(y) - j, C('blue', 3))
    if out < .6:
        for back, tone in ((.05, 2), (.025, 3), (0, 4)):  # the hand and what it leaves behind it
            a = TURN * (turned - back) - math.pi / 2
            for far in np.arange(3, rx - 1, .5):
                x, y = 16 + far * math.cos(a), cy + far * ry / rx * math.sin(a)
                if not (abs(x - 16) < 6.5 and y < cy - .5):
                    cel.dot(math.floor(x), math.floor(y), C('blue', tone))
    return cel


SPELLS = {
    'arrow': {'frames': [arrow(i / 4) for i in range(4)], 'fps': 14, 'loop': True, 'glow': False, 'at': [8, 10]},
    'ice_arrow': {'frames': [ice_arrow(i / 6) for i in range(6)], 'fps': 14, 'loop': True, 'glow': False, 'at': [8, 10]},
    'stomp': {'frames': [stomp(i / 8) for i in range(8)], 'fps': 16, 'loop': True, 'glow': False, 'at': [12, 10]},
    'ice_crystals': {'frames': [ice_crystals(i / 9) for i in range(10)], 'fps': 20, 'glow': False, 'at': [16, 18]},
    'rock_spike': {'frames': [rock_spike(i / 9) for i in range(10)], 'fps': 20, 'glow': False, 'at': [16, 26]},
    'rock_shards': {'frames': [rock_shards(i / 9) for i in range(10)], 'fps': 20, 'glow': False, 'at': [24, 27]},
    'divine_heal': {'frames': [divine_heal(i / 11) for i in range(12)], 'fps': 14, 'glow': True, 'at': [16, 24]},
    'vitality_heal': {'frames': [vitality_heal(i / 12) for i in range(13)], 'fps': 14, 'glow': False, 'at': [16, 24]},
    'light_barrier': {'frames': [light_barrier(i / 13) for i in range(14)], 'fps': 14, 'glow': True, 'at': [16, 24]},
    'muscle_up': {'frames': [muscle_up(i / 12) for i in range(12)], 'fps': 14, 'glow': False, 'at': [16, 24]},
    'haste': {'frames': [haste(i / 13) for i in range(14)], 'fps': 14, 'glow': False, 'at': [16, 24]},
}
