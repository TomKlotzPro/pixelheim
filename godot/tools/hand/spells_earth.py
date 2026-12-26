"""The fights' effects of wood, ice and stone, the lights that rise round the hero, and the marks over a foe's head
(spells.py says how a family is written). Every frame is a function of the time gone, 0 to 1.
"""
import math
import numpy as np
from kit import C, INK, Cel, grow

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


def puff(cel, x, y, r, ramp, tones, gone=0., turn=0.):
    """A roll of dust, wider than high, lit from the upper left (dark, mid, light); as it goes (`gone`, 0 to 1) it parts
    into three that dwindle. It never leaves the cel: dust cut straight by its edge would show."""
    X, Y = field(cel)
    parts = [(0, 0, r)] if gone <= 0 else [(r * k * (1 + gone) * math.cos(turn + a), r * k * .7 * math.sin(turn + a), r * size * (1 - gone)) for k, a, size in ((.4, 0, .82), (.62, 2.3, .62), (.7, 4.2, .5))]
    for shade, across in ((1, 1), (0, 1.05), (2, .6)):
        for dx, dy, size in parts:
            if size > 1:
                wide = min(cel.w / 2, size / .85 + .5)
                px, py = (X - min(max(x + dx, wide), cel.w - wide)) * .85, (Y - min(y + dy, cel.h - size / 1.15 - .5)) * 1.15
                ball = np.hypot(px, py) <= size
                if shade == 0:
                    ball &= np.hypot(px + size * .3, py + size * .4) > size * across
                elif shade == 2:
                    ball &= np.hypot(px + size * .4, py + size * .45) < size * across
                cel.fill(ball, ramp, tones[shade])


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
    """A piece of dry ground, its corners clockwise: its top in the light, bent along a break so that the part turned
    away is a tone lower, a lighter line on the edges toward the light, and under it its broken side in the dark."""
    piece = Cel(cel.w, cel.h)
    mx, my = np.mean(pts, axis=0)
    edges = list(zip(pts, pts[1:] + pts[:1]))
    for p, q in edges:
        if q[0] < p[0]:
            facet(piece, [p, q, (q[0], q[1] + thick), (p[0], p[1] + thick)], 'soil', 2 if q[1] < p[1] else 1)
    facet(piece, pts, 'earth', tone)
    top = piece.c == C('earth', tone)
    if top.sum() > 24:
        for p, q in edges:
            if (q[1] - p[1]) * .8 - (q[0] - p[0]) * .3 > .45 * math.dist(p, q):  # an edge on the right
                facet(piece, [p, q, (mx - .8, my + .6)], 'earth', tone - 1)
    piece.shade(top & (~np.roll(top, 1, 1) | ~np.roll(top, 1, 0)), 1)
    before(cel, piece, INK)


def tipped(pts, lift, way):
    """Corners raised `lift` px on the side `way` points to, held at the other: a slab on its hinge."""
    mx, my = np.mean(pts, axis=0)
    along = [(x - mx) * math.cos(way) + (y - my) * math.sin(way) for x, y in pts]
    low, high = min(along), max(along)
    return [(x, y - lift * (d - low) / (high - low)) for (x, y), d in zip(pts, along)]


HEAVED = [  # the ground a stampede throws up, the ones at the back first: where it breaks out, its lean, how long, half its width, when the wave has it
    (4.6, 15.6, -.8, 6.4, 2, .8), (19.6, 15.6, .74, 6, 2, .35), (7.8, 14.8, -.36, 9, 2.6, .95), (16.4, 14.8, .32, 9.4, 2.7, .2), (12.2, 15.6, -.04, 13, 3.2, .55),
]


def stomp(t):
    """The ground thrown up ahead of a stampede: broken points of it that rear and fall back one after the other, low and wide,
    the cracks they leave closing behind them, dust rolling off to both sides."""
    dust, rent, cel = Cel(24, 24), Cel(24, 24), Cel(24, 24)
    for side, phase in ((-1, 0), (1, .5), (-1, .5), (1, 0)):
        p = (t + phase) % 1
        puff(dust, 12 + side * (4.6 + 4.4 * p), 15.4 + 4.6 * p, 2.7 + .8 * math.sin(p * math.pi), 'cinders', (3, 5, 6), max(0, p - .4) * 1.5, side * phase * 3)
    for x, long, phase in ((5.5, 5, .7), (9.4, 7, 0), (13.4, 5.4, .4), (17.4, 6, .2)):
        p = (t + phase) % 1
        y, end = 14.5 + 3 * p, 14.5 + 3 * p + long * (1 - .75 * p)
        facet(rent, [(x - 1.3 * (1 - p), y), (x + 1.3 * (1 - p), y), (x + .9, (y + end) / 2), (x + (12 - x) * .16, end), (x - .5, (y + end) / 2)], 'ink', 0)
    for x, y, lean, long, half, phase in HEAVED:
        up = .72 + .28 * math.sin(TURN * (t - phase))
        ax, ay = math.sin(lean), -math.cos(lean)
        def spot(across, along):
            return x - ay * across * half + ax * along * long * up, y + ax * across * half + ay * along * long * up
        piece = Cel(24, 24)
        facet(piece, [spot(-1, 0), spot(-.9, .5), spot(-.1, 1), spot(.1, .45), spot(.2, 0)], 'earth', 5 if lean < .5 else 4)
        facet(piece, [spot(.2, 0), spot(.1, .45), spot(-.1, 1), spot(.75, .62), spot(1, 0)], 'soil', 2)
        facet(piece, [spot(-.35, .1), spot(-.45, .5), spot(-.1, 1), spot(.1, .45), spot(.2, 0)], 'earth', 3)
        before(cel, piece, INK)
    for k, (x, high) in enumerate(((5.6, 2.8), (19, 3.2))):  # a stone thrown ahead, to one side and then to the other
        p = (t + k * .5 + .3) % 1
        if p < .6:
            chunk(cel, x + (x - 12) * .3 * p, 6.2 - high * 4 * p * (1 - p), 1.6, k + p * 4, 'boulder', (1, 3, 5), k + 1)
    cel.outline()
    return over(dust, rent, cel)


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


def shatter(whole, seeds, moved, near, floor, line):
    """A picture broken at `seeds`: each part goes where `moved(k)` says, and only what is `near` its middle is left of it.
    None falls through its own line of ground (`floor` or a little higher) or leaves the cel; a `line` parts it from the next."""
    X, Y = field(whole)
    far = np.stack([np.hypot(X - x, Y - y) for x, y in seeds])
    out = Cel(whole.w, whole.h)
    for k in range(len(seeds)):
        part = Cel(whole.w, whole.h)
        part.c = np.where((far.argmin(0) == k) & (far[k] <= near), whole.c, -1)
        if part.a.any():
            (rows,), (cols,), (dx, dy) = np.where(part.a.any(1)), np.where(part.a.any(0)), moved(k)
            piece = Cel(whole.w, whole.h)
            piece.put(part, min(max(round(dx), 1 - cols[0]), whole.w - 2 - cols[-1]), min(round(dy), floor - k * 2 % 3 - rows[-1]))
            before(out, piece, line)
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
        cel = shatter(standing(1), ICE_BREAKS, lambda k: ((ICE_BREAKS[k][0] - 16) * (.14 + .22 * p), 26 * p * p - 2 * (k % 2)), 5 - 3.4 * p, 30, C('ice', 0))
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


ROCK_BREAKS = [(17, 9), (15, 16), (19, 18), (13, 24), (18, 27), (12, 32), (20, 33)]


def rock_spike(t):
    """A tooth of stone out of the ground under the foe, two lesser beside it; it stands, breaks and is rubble."""
    dust, cel, low = Cel(32, 40), Cel(32, 40), Cel(32, 40)
    foot = 36
    for k, (x, way, r) in enumerate(((10, -1, 3.4), (22, 1, 4), (6, -.4, 2.6), (27, .4, 2.8))):
        p = max(0, t - .06 * k)
        puff(dust, x + way * 6 * p ** .6, foot - 1 - 7 * p, r + 1.6 * p, 'cinders', (3, 5, 6), max(0, p - .5) * 1.7, k)
    for x, way, r in ((12, -1, 2.8), (20.5, 1, 2)):
        p = max(0, t - .1)
        if p:
            puff(low, x + way * 9 * p, foot + .5 - 2 * p, r + p, 'cinders', (4, 5, 6), max(0, p - .25) * 1.6)
    up, back = key(t, (0, .8), (.12, 1.07), (.24, 1)), key(t, (.44, 1), (.72, 0))  # the lesser ones go back into the ground
    tooth(cel, 16, foot + 1, up, 1, 0)
    if t > .5:
        p = (t - .5) / .5
        cel = shatter(cel, ROCK_BREAKS, lambda k: ((ROCK_BREAKS[k][0] - 16) * (.25 + 1.3 * p) + (k % 3 - 1) * 2 * p, 40 * p * p - 2 * (1 - p) * (k % 2)), 6 - 4 * p, foot + 1, INK)
    if back > .1:
        tooth(cel, 25.5, foot, .5 * up * back, .5, .12)
        tooth(cel, 7, foot, .36 * up * back, .45, -.2)
    for k, (way, high, r) in enumerate(((-10.5, 20, 3), (10.5, 25, 2.2), (8, 13, 2.6), (-7, 28, 1.8))):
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
    (-1.8, 8, 31, 3.4, 2, 5), (-2.45, 21, 19, 7.6, 0, -2.4), (-.5, 19, 17, 6.2, 1, 3), (-.95, 18, 27, 2.6, 2, 6), (-.05, 20, 25, 2.8, 3, -6),
    (2.7, 19, 8, 5, 1, 3), (.5, 19, 10, 4.2, 2, -4), (1.6, 9, 5, 3.2, 3, 5),
]
HINGED = [  # as they stand in the first frame, still held at their outer end: corners, the side that rises, how high
    ([(6.6, 33), (9, 28.4), (17, 29.6), (17.6, 33.6)], 0, 6), ([(30.4, 33), (30, 29), (38, 27.6), (42.4, 32.4)], math.pi, 7),
    ([(3.6, 38), (10, 34.4), (18, 36.4), (13, 41.6)], -.2, 5), ([(29.6, 37.6), (37, 34.6), (44.4, 38.4), (35, 41.8)], 3.3, 4), ([(18, 43), (22.6, 38.4), (30, 40), (28, 44.4)], -1.6, 3.4),
]
JETS = [(-2.5, 17, 3), (-2.02, 24, 3.4), (-1.5, 28, 3.2), (-1.02, 22, 3.2), (-.6, 18, 3)]  # the earth that is thrown up with them: which way, how high, how thick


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
        puff(front if low else dust, cx + math.cos(a) * (8 + 13 * p ** .55), cy + math.sin(a) * (2 + 5 * p ** .55) - 6 * p, r * (.8 + .7 * p ** .5), 'cinders', (3, 5, 6), max(0, p - .22) * 1.6, a + 2.2)
    if t < .3:
        for a, long, wide in JETS:
            long *= key(t, (0, .62), (.11, 1), (.22, 1.12))
            off = max(0, t - .1) * 5.4  # it leaves the ground from below
            foot, tip = (cx + math.cos(a) * long * off, cy + math.sin(a) * long * off), (cx + math.cos(a) * long, cy + math.sin(a) * long)
            mid = (foot[0] * .5 + tip[0] * .5, foot[1] * .5 + tip[1] * .5 - 1)
            nx, ny = -math.sin(a) * wide * (1 - off * .6), math.cos(a) * wide * (1 - off * .6)
            piece = Cel(48, 48)
            for k, tone in ((1, 2), (-1, 4)) if math.cos(a) > 0 else ((-1, 4), (1, 2)):
                facet(piece, [(foot[0] - nx * k * .1, foot[1]), (foot[0] + nx * k * max(0, .7 - 1.6 * off), foot[1] + ny * k * .3), (mid[0] + nx * k, mid[1] + ny * k), tip], 'soil', tone if k > 0 else 3)
            before(cel, piece, C('soil', 0))
    if t < .05:
        for pts, way, high in HINGED:
            plate(cel, tipped(pts, high, way), 3)
        cel.outline()
        return over(ground, cel)
    for k, (a, far, high, size, which, turns) in enumerate(THROWN):
        x, y = cx + math.cos(a) * far * go ** .55, cy + math.sin(a) * far * .5 * go - max(0, 4 * high * go * (1 - go))
        size *= key(go, (.72, 1), (1.1, .3))
        spin, flat = k * .7 + turns * (go - .2) * .5, math.cos(turns * (go - .2) + .45)
        c, d = math.cos(spin), math.sin(spin)
        squash = max(.3, abs(flat)) * .85
        pts = [(x + (px * c - py * d) * size, y + (px * d + py * c) * size * squash) for px, py in SLABS[which]]
        plate(cel, pts, max(1.4, size * .4), 4 if flat > 0 else 2)
    cel.outline()
    return over(ground, dust, cel, front) if t > .15 else over(ground, dust, front, cel)


# What a blade brought down on the ground throws up: the angle it goes, how far, how high, its size, when it leaves.
CLODS = [(-2.75, 17, 15, 2.6, 0), (-.35, 19, 12, 2.4, .02), (-1.9, 8, 20, 2.1, 0), (-1.1, 11, 17, 1.7, .05), (2.6, 14, 8, 1.8, .03), (.5, 16, 7, 2., 0)]


def thud(t):
    """A great blow that came down on the ground: it cracks, clods jump and a low roll of dust goes out either side."""
    ground, dust, cel, front = Cel(48, 40), Cel(48, 40), Cel(48, 40), Cel(48, 40)
    cx, cy = 24, 29
    if t < .75:
        reach = key(t, (0, .7), (.12, 1), (.35, 1), (.75, .1))
        for a, long, wide in ((-3., 17, 1.7), (-2.1, 9, 1.2), (-.7, 11, 1.4), (-.1, 18, 1.8), (.9, 11, 1.6), (2.3, 13, 1.6)):
            x, y = math.cos(a) * long * reach, math.sin(a) * long * reach * .5
            nx, ny = -math.sin(a) * wide * reach, math.cos(a) * wide * reach * .7
            facet(ground, [(cx - nx, cy - ny), (cx + x * .45 + nx * 1.1, cy + y * .45 + ny * 1.4), (cx + x, cy + y), (cx + x * .55 - nx * .3, cy + y * .55 - ny * .1), (cx + nx, cy + ny)], 'ink', 0)
    for a, r, late, low in ((-2.95, 3.6, 0, 0), (-.2, 3.9, 0, 0), (-1.7, 2.4, .06, 0), (.45, 2.7, .04, 1), (2.7, 3., .03, 1)):
        p = max(0, t - late)
        puff(front if low else dust, cx + math.cos(a) * (6 + 13 * p ** .55), cy + math.sin(a) * (2 + 5 * p ** .55) - 4 * p, r * (.75 + .6 * p ** .5), 'cinders', (3, 5, 6), max(0, p - .2) * 1.5, a + 2.2)
    for k, (a, far, high, size, late) in enumerate(CLODS):
        p = (t - late) / .78
        if 0 <= p < 1:
            chunk(cel, cx + math.cos(a) * far * p ** .7, cy + math.sin(a) * far * .4 * p - 4 * high * p * (1 - p), size * key(p, (.7, 1), (1, .5)), k + 5 * p, 'soil', (1, 3, 4), k)
    cel.outline()
    return over(ground, dust, cel, front)


# What rises round the hero: 32 x 40, their chest at (16, 24), their feet at y 35, the top of their head at y 9. The gold is
# laid, not added: added light turns white on grass by day and is lost on snow.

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


def shaft(cel, x, y, tall):
    """A thread of light that stands: bright in its middle, drawn out to nothing at both ends."""
    for j in range(round(tall)):
        u = abs(2 * (j + .5) / tall - 1)
        cel.dot(x, round(y - tall / 2) + j, C('gold', 4 if u < .4 else 3 if u < .8 else 2))


def hoop(cel, y, r, belly, tones, worn=0.):
    """A hoop of light about the hero: a crescent before them, thick in its belly and fine at its ends, a thread behind.
    `worn` (0 to 1) is how much of it is gone."""
    for a in np.arange(0, TURN, .7 / r):
        x, py, near = 16 + r * math.cos(a), y + r * .3 * math.sin(a), math.sin(a)
        if .5 + .5 * math.sin(a * 7 + 1) < worn:
            continue
        if near >= -.1:
            thick = max(1, round(belly * max(0, near) ** .7))
            for j in range(thick):
                cel.dot(math.floor(x), math.floor(py) - j, C('gold', tones[min(2, thick - 1 - j)]))
        elif abs(x - 16) > 6.5 or y < 10 or y > 33:
            cel.dot(math.floor(x), math.floor(py), C('gold', tones[2]))


def divine_heal(t):
    """A hoop of gold light rises round the hero, threads of light ahead of it, closes to a halo over the head, flashes,
    and opens out until it is only sparks."""
    back, cel = Cel(32, 40), Cel(32, 40)
    for x, late, tall in ((2, .1, 9), (6, 0, 15), (10, .14, 7), (22, .05, 9), (25, -.03, 16), (29, .13, 10)):
        p = (t - late) / .5
        if 0 < p < 1:
            shaft(back, x, 32 - 30 * p ** .75, tall * math.sin(math.pi * min(1, .15 + p * .85)))
    opened = max(0, t - .56) / .44
    if not opened:
        hoop(cel, key(t, (0, 35), (.09, 33), (.54, 7)), key(t, (0, 10), (.12, 14), (.4, 12), (.54, 6.5)), 4, (5, 4, 3))
    else:
        hoop(cel, 7.5, 7 + 7.5 * opened ** .6, 3 - 2.4 * opened, (5, 4, 3) if opened < .3 else (4, 3, 3) if opened < .6 else (3, 3, 2), max(0, opened - .3) * 1.25)
    flash = max(0, 1 - abs(t - .6) / .16)
    if flash:  # three rays, and four lesser between: none down over the face
        for k in (0, 1, 3, 4, 5, 6, 7):
            a, great = TURN * k / 8, k % 2 == 0
            for r in np.arange(9 if k % 4 == 0 else 4.5, (9 if k % 4 == 0 else 4.5) + (6 if great else 3) * flash, .5):
                x, y = 15.99 + math.cos(a) * r, 7.5 + math.sin(a) * r * (.8 if great else .62)
                bit(back, x, y, 1, C('gold', 5 if great else 4))
    for x, late in ((7.5, .3), (25, .42), (4.5, .55), (28, .5), (12, .62), (21, .7)):
        p = (t - late) / .42
        if 0 < p < 1:
            star(back, x, 33 - 18 * p, 2 if .1 < p < .7 else 1, C('gold', 5), C('gold', 3))
    return over(back, cel)


LEAVES = {  # a leaf that points up, up and to the right, and right, open and in bud: a the upper half, r its rib, b the lower half, s its stem
    'n': (['.r.', 'arb', 'arb', '.rb', '.s.'], ['r', 'r', 's']),
    'ne': (['..ar', '.arb', '.rb.', 's...'], ['.r', 's.']),
    'e': (['.aaa.', 'srrrr', '..bb.'], ['srr']),
}


def leaf(cel, x, y, way, bud, lit=False):
    """A leaf about (x, y) that points `way` (a turn from straight up), its upper half in the light; a dark line parts it from the ones behind."""
    eighth = round(way / TURN * 8) % 8
    rows = LEAVES[('n', 'ne', 'e', 'ne', 'n', 'ne', 'e', 'ne')[eighth]][bud]
    if eighth in (5, 6, 7):
        rows = [r[::-1] for r in rows]
    if eighth in (3, 4, 5):
        rows = [r.translate(str.maketrans('ab', 'ba')) if eighth != 4 else r for r in rows[::-1]]
    piece = Cel(cel.w, cel.h)
    wide, high = len(rows[0]), len(rows)
    piece.map(min(max(1, round(x - wide / 2)), cel.w - 1 - wide), min(max(1, round(y - high / 2)), cel.h - 1 - high), rows, {k: C('leaf', tone) for k, tone in (('a', 6 if lit else 5), ('r', 6), ('b', 5 if lit else 3), ('s', 4))})
    before(cel, piece, C('leaf', 1))


def vitality_heal(t):
    """Two branches grow up round the hero from their feet, leaf by leaf; a light runs through them, then the leaves come
    loose from the lowest up, and rise."""
    air, cel = Cel(32, 40), Cel(32, 40)
    grown = key(t, (0, .26), (.34, 1.02))
    if t < .3:
        ring(air, 35, 8 + 20 * t, 2.4 + 3 * t, C('leaf', 6 if t < .1 else 5), C('leaf', 4), thick=2 if t < .1 else 1)

    def on(u):
        a = math.radians(6 + 146 * u)
        return 11 * math.sin(a), 19.5 + 15.5 * math.cos(a), math.atan2(11 * math.cos(a), 15.5 * math.sin(a))
    for side in (-1, 1):
        for u in np.arange(max(0, (t - .54) * 4.4), min(1, grown), .01):
            x, y, _ = on(u)
            cel.dot(math.floor(15.99 + side * x), math.floor(y), C('leaf', 2))
        for k in range(10):
            u = (k + .5 + .25 * side) / 10
            p = max(0, (t - .54 - .2 * u) / .26)  # come loose
            if u < grown and p < 1:
                x, y, way = on(u)
                way += (.8 if k % 2 else -.8) + 1.6 * p
                leaf(cel, 15.99 + side * (x + 2.3 * math.sin(way) + 2.4 * math.sin(3 * p)), y - 2.3 * math.cos(way) - 7 * p, side * way, grown - u < .07 or p > .55, abs(u - (t - .26) * 3) < .12)
    cel.outline()
    for x, late in ((8, .1), (24, .25), (12, .4), (21, .5), (9, .62), (19, .7)):
        p = (t - late) / .33
        if 0 < p < 1:
            star(air, x, 34 - 20 * p, 2 if .12 < p < .72 else 1, C('leaf', 6), C('jelly', 4))
    return over(air, cel)


def light_barrier(t):
    """Two arcs of light close round the hero in the shape of a flame, meet over the head and hold, rays all round; then they come apart."""
    glass, cel = Cel(32, 40), Cel(32, 40)
    shut, gone = key(t, (0, .34), (.23, 1)), max(0, t - .66) / .34
    X, Y = field(cel)
    high, wide, mid = 18.4, 11.4, 21
    bend = (high ** 2 + wide ** 2) / (2 * wide)

    def edge(u, out=0.):
        """How far out and how high the edge is, `u` of the way from the foot to the point."""
        y = high * (1 - 2 * u)
        return math.sqrt(max(0, (bend + out) ** 2 - y ** 2)) - bend + wide, mid + y
    for side in (-1, 1):
        for u in np.arange(0, min(1, shut) + .001, .006):
            if gone and math.sin(u * 19 + side) * .5 + .5 < gone * 1.15:
                continue
            far, y = edge(u, 2.5 * gone)
            x = 16 + side * far - (side > 0)
            lead, glint = shut < 1 and u > shut - .2, abs(u - (t - .3) * 2.6) < .08
            cel.dot(math.floor(x), math.floor(y), C('gold', 5 if lead or glint or .2 < t < .34 else 4 if gone < .5 else 3))
            thick = (3 if side < 0 else 1.4) * math.sin(math.pi * u) * (1 - gone * 1.6)  # the light in the glass, most of it to the left
            for j in range(1, round(thick) + 1):
                glass.dot(math.floor(x) - side * j, math.floor(y), C('gold', 3 if j == 1 else 2))
    if .2 < t < .92:  # the beads it is set in, a light running up them from the foot
        for side in (-1, 1):
            for k in range(8):
                u = (k + 1) / 9
                far, y = edge(u)
                slope = high * (1 - 2 * u) / bend
                away, wave = 3.4 + 2.4 * gone, math.cos(TURN * (u * .9 - (t - .2) * 1.7))
                lit = wave > .35 and gone < .55
                star(cel, 16 + side * (far + away * math.sqrt(1 - min(.99, slope * slope))) - (side > 0) * .01, y + slope * away, 2 if lit else 1, C('gold', 5 if lit else 4), C('gold', 3))
    if .2 < t < .5:  # where they met
        long = key(t, (.2, 3), (.3, 2), (.5, 1))
        for x in (15, 16):
            cel.line(x, 1, x, round(2 + long), C('gold', 5))
        cel.line(round(16 - long), 2, round(15 + long), 2, C('gold', 5))
    return over(glass, cel)


TONGUES = [  # the tongues of the heat round the hero, from the left foot over the head to the right: where, how long, when each beats
    (-2.35, 5, .1), (-1.85, 8, .5), (-1.3, 6.5, .85), (-.72, 11, .3), (-.12, 8, .65), (.42, 11.5, .05), (1.02, 7, .45), (1.55, 9, .8), (2.1, 5.5, .2),
]


def heat(size, beat, long=1.):
    """The heat's edge: a flame that has the hero's shape, `size` times as large, its tongues all drawn upward."""
    def body(a):
        return 16 + 11.4 * size * math.sin(a), 25.5 - 13 * size * math.cos(a)
    ways = [w for w, _, _ in TONGUES]
    dips = [ways[0] - .35] + [(p + q) / 2 for p, q in zip(ways, ways[1:])] + [ways[-1] + .35]
    edge = []
    for (way, tall, when), lo, hi in zip(TONGUES, dips, dips[1:]):
        tall *= long * (1 + .22 * math.sin(TURN * (beat + when)))
        bx, by = body(way)
        rise, fall = ((.7, .37), (.7, .3)) if way > 0 else ((.3, .73), (.3, .63))  # how far to the tip each side bends, across and up
        tip = (bx + math.sin(way) * tall * .28, by - math.cos(way) * tall * .3 - tall * .75)
        for foot, x, y, rising in ((body(lo), *rise, True), (body(hi), *fall, False)):
            mid = (foot[0] * (1 - x) + tip[0] * x, foot[1] * (1 - y) + tip[1] * y)
            start, end = (foot, tip) if rising else (tip, foot)
            for u in (0, .25, .5, .75):
                edge.append(tuple((1 - u) ** 2 * p + 2 * u * (1 - u) * m + u * u * q for p, m, q in zip(start, mid, end)))
    return edge + [(23, 36), (9, 36)]


def muscle_up(t):
    """Red heat drawn in from all round to the heart, then let out at once: a flame that has the hero's shape, and leaves them."""
    air, cel = Cel(32, 40), Cel(32, 40)
    if t < .26:
        p = t / .26
        for k in range(8):  # what is drawn in: it closes round the body, longer and hotter, and stops short of the face
            a = TURN * k / 8 + .3 + .7 * p
            far, long = 11.5 - 3 * p, (3.4 if k % 2 else 2.4) + 2.6 * p
            for j in np.arange(0, long, .5):
                b, r = a - .055 * j, far + j
                bit(cel, 16 + math.cos(b) * r, 20.5 + math.sin(b) * r * 1.2, 2 if j < long * .45 else 1, C('red', 4 if j < long * .3 and p > .3 else 3 if j < long * .65 else 2))
        return cel
    p = (t - .26) / .74
    size = key(p, (0, .8), (.12, 1), (1, 1.12))
    long = key(p, (0, .6), (.12, 1.15), (.5, .95), (1, .7))
    X, Y = field(cel)
    for k, tone in ((1, 2), (.84, 3), (.7, 4)):
        facet(cel, heat(size * k, p * 2.2, long * k), 'red', tone)
    gone = max(0, p - .1) / .9  # it opens from the middle: the hero is seen, then only the ends of the tongues are left
    hollow = np.hypot((X - 16) / (7.6 + 6 * gone), np.minimum(0, Y - 25 + 4 * gone) / (13 + 7.6 * gone)) < 1
    cel.c = np.where(hollow | (Y > 38 - 13 * gone), -1, cel.c)
    cel.outline()
    if p < .5:
        ring(air, 35, 10 + 9 * p, 2.6 + 1.6 * p, C('red', 4 if p < .2 else 3), C('red', 2), thick=2 if p < .2 else 1)
    return over(air, cel)


def haste(t):
    """The hours of a great dial stand round the hero; its hand runs round them faster and faster, a tail of light behind it."""
    cel = Cel(32, 40)
    X, Y = field(cel)
    cx, cy = 16, 22
    turned = 2.75 * key(t, (0, .04), (.3, .2), (.55, .48), (.8, .86), (1, 1.2))
    out = max(0, t - .78) / .22
    far = np.hypot(X - cx, Y - cy) - 1.2 * out
    behind = (turned - np.arctan2(X - cx, cy - Y) / TURN) % 1  # how much of a turn ago the hand was there
    tail = min(.72, turned * .9) * (1 - .5 * out)
    for wide, share, tone in ((2, 1, 2), (1.4, .62, 3), (.8, .3, 4)):  # the light behind the hand, thick by it and drawn to a point
        cel.fill((behind < tail * share) & (np.abs(far - 12.6) < wide * np.clip(1 - behind / (tail * share), 0, 1) ** .8 * (1 - out * .7)), 'blue', tone)
    for k in range(0, 12, 3 if out > .5 else 1):  # the hours, at the end only the quarters
        a, r, big = TURN * k / 12, 12.6 + 1.2 * out, k % 3 == 0 and out < .5
        x, y = math.floor(cx + r * math.sin(a)), math.floor(cy - r * math.cos(a))
        cel.rect(x, y, x + big, y + big, C('blue', 4 if (turned - k / 12) % 1 < .2 and turned > k / 12 else 3))
    for a, long, wide, tone in ((TURN * (turned / 12 + .8), 8.5 * (1 - .5 * out), 1.1, 3), (TURN * turned, 14.6 * (1 - .5 * out), 1.5, 4)):  # its hands, from the heart out
        piece, along, across = Cel(32, 40), (math.sin(a), -math.cos(a)), (math.cos(a), math.sin(a))
        facet(piece, [(cx + along[0] * r + across[0] * w, cy + along[1] * r + across[1] * w) for r, w in ((0, .5), (long * .72, wide), (long, 0), (long * .72, -wide), (0, -.5))], 'blue', tone)
        for r in np.arange(1, long - .5, .5):
            bit(piece, cx + r * along[0], cy + r * along[1], 1, C('blue', tone))
        before(cel, piece, C('blue', 0))
    cel.outline(C('blue', 0))
    return cel


# What hangs over a foe's head, and the mound of one that digs.

HORN = ['m........', 'mi.......', '.hi....gg', '.hhi...gG', '.dhbiiigG', '..dbhhhgG', '...dbhhgG', '.....ddgg']
BLAST = [((11, 6), (12, 7), (12, 8), (12, 9), (12, 10), (11, 11)), ((12, 3), (13, 4), (14, 5), (14, 6), (14, 7), (14, 8), (14, 9), (14, 10), (14, 11), (14, 12), (13, 13), (12, 14))]


def roar_mark(t):
    """A war horn, and its blast going out in two rings."""
    air, cel, beat = Cel(16, 16), Cel(16, 16), int(t * 6 + .5)
    for blast, tones in zip(BLAST, ((4, 3, 2, 0, 0, 0), (0, 4, 3, 2, 0, 0))):
        for x, y in blast if tones[beat] else ():
            air.dot(x, y, C('red', tones[beat]))
    air.outline()
    cel.map(1, 4 if beat in (1, 2) else 5, HORN, {'g': C('gilt', 3), 'G': C('gilt', 1), 'b': C('gilt', 2), 'm': C('gilt', 3), 'i': C('ivory', 4), 'h': C('ivory', 2), 'd': C('ivory', 1)})
    cel.outline()
    return over(air, cel)


def clock_mark(t):
    """A small dial in a brass rim, its hand an eighth further each frame, what it has run through in red."""
    cel = Cel(16, 16)
    X, Y = field(cel)
    far = np.hypot(X - 8, Y - 9)
    cel.rect(7, 1, 8, 1, C('gilt', 3))
    cel.rect(7, 2, 8, 2, C('gilt', 1))
    cel.fill(far < 5.9, 'gilt', np.where(X + Y < 14.5, 4, np.where(X + Y < 20.5, 3, 1)))
    face = far < 4.6
    cel.fill(face, 'ivory', 4)
    cel.fill(face & ((np.arctan2(X - 8, 9 - Y) / TURN) % 1 < t), 'red', 3)
    a = TURN * t
    for r in np.arange(0, 3.8, .5):
        bit(cel, 8 + r * math.sin(a), 9 - r * math.cos(a), 2 if r < 2.6 else 1, INK)
    cel.outline()
    return cel


def mound(t):
    """The ground humped up over a digger: slabs of unlike sizes that shift against each other, a black crack between."""
    cel = Cel(16, 16)
    up, back = .5 + .5 * math.sin(TURN * t), .5 + .5 * math.cos(TURN * t)
    facet(cel, [(1.2, 13), (2.6, 10.4), (5, 8), (11, 8.6), (13.4, 10.8), (14.6, 13), (12.6, 14), (9, 13.2), (6, 14.4), (3, 13.6)], 'soil', 1)
    facet(cel, [(1.2, 13), (2.6, 10.4), (5, 8), (7, 9), (4, 13)], 'soil', 3)
    facet(cel, [(4, 12), (7, 4.6), (10.4, 7), (12, 11), (8, 13)], 'ink', 0)
    plate(cel, tipped([(9.4, 10.2), (10, 7.4), (13, 8.6), (13.2, 11)], 1.8 * back, -1.9), 1.4, 3)
    plate(cel, tipped([(2.6, 11), (3.8, 7), (7.4, 5), (8.8, 6.6), (7.6, 10.8)], 1.3 * up, -.9), 1.8)
    plate(cel, tipped([(6.4, 12.4), (9, 10.8), (11.6, 12), (9, 13.4)], 1.4 * (1 - back), -1.5), 1)
    cel.outline()
    return cel


SPELLS = {
    'arrow': {'frames': [arrow(i / 4) for i in range(4)], 'fps': 14, 'loop': True, 'glow': False, 'at': [8, 10]},
    'ice_arrow': {'frames': [ice_arrow(i / 6) for i in range(6)], 'fps': 14, 'loop': True, 'glow': False, 'at': [8, 10]},
    'stomp': {'frames': [stomp(i / 8) for i in range(8)], 'fps': 16, 'loop': True, 'glow': False, 'at': [12, 10]},
    'ice_crystals': {'frames': [ice_crystals(i / 9) for i in range(10)], 'fps': 20, 'glow': False, 'at': [16, 18], 'ground': 10},
    'rock_spike': {'frames': [rock_spike(i / 9) for i in range(10)], 'fps': 20, 'glow': False, 'at': [16, 26], 'ground': 10},
    'rock_shards': {'frames': [rock_shards(i / 9) for i in range(10)], 'fps': 20, 'glow': False, 'at': [24, 27], 'ground': 9},
    'thud': {'frames': [thud((i + 1) / 8.6) for i in range(6)], 'fps': 18, 'glow': False, 'at': [24, 24], 'ground': 5},
    'divine_heal': {'frames': [divine_heal(i / 11) for i in range(11)], 'fps': 14, 'glow': False, 'at': [16, 24], 'ground': 11},
    'vitality_heal': {'frames': [vitality_heal(i / 12) for i in range(12)], 'fps': 14, 'glow': False, 'at': [16, 24], 'ground': 11},
    'light_barrier': {'frames': [light_barrier(i / 13) for i in range(13)], 'fps': 14, 'glow': False, 'at': [16, 24], 'ground': 11},
    'muscle_up': {'frames': [muscle_up(i / 12) for i in range(12)], 'fps': 14, 'glow': False, 'at': [16, 24], 'ground': 11},
    'haste': {'frames': [haste(i / 13) for i in range(14)], 'fps': 14, 'glow': False, 'at': [16, 24]},
    'roar_mark': {'frames': [roar_mark(i / 6) for i in range(6)], 'fps': 10, 'loop': True, 'glow': False, 'at': [8, 8]},
    'clock_mark': {'frames': [clock_mark(i / 8) for i in range(8)], 'fps': 10, 'loop': True, 'glow': False, 'at': [8, 8]},
    'mound': {'frames': [mound(i / 4) for i in range(4)], 'fps': 10, 'loop': True, 'glow': False, 'at': [8, 10]},
}
