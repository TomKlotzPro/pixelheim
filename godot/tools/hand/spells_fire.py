"""The fire's, the light's and the storm's effects: what burns, what flies burning, what falls from the sky.

Everything is made of limbs: a path, as thick as one says along it. A fire is its limbs in the edge's tone, then the same
ones thinner and shorter in each hotter tone, so its heart lies low and its tips are red. A blow is two frames of
everything, then it opens from its heart, and what is left travels, thins and goes out, each piece in its own time. All are
laid as they are, not added as light: added onto grass or snow, a flame loses its reds and a light its gold.
"""
import numpy as np
from kit import C, Cel, ellipse, tidy

FIRE = [('ember', 3), ('flame', 1), ('flame', 2), ('flame', 3), ('flame', 4)]
COOLING = [('ember', 2), ('ember', 3), ('flame', 1), ('flame', 2)]
DYING = [('ember', 1), ('ember', 2), ('ember', 3)]
LIGHT = [('crown', 2), ('crown', 3), ('crown', 4), ('flame', 4), ('hoar', 5)]
ARCANE = [('umbra', 1), ('umbra', 2), ('umbra', 3), ('umbra', 4), ('hoar', 5)]
SMOKE = [('soot', 2), ('soot', 3), ('soot', 4)]
TAU = 2 * np.pi
S = np.linspace(0, 1, 48)


def curve(*pts):
    """A smooth path from the first of these points to the last, drawn towards the others (a Bezier)."""
    p = [np.outer(np.ones_like(S), q) for q in pts]
    while len(p) > 1:
        p = [a + (b - a) * S[:, None] for a, b in zip(p, p[1:])]
    return p[0]


def lick(x, foot, high, by, t, lag=0., lean=0.):
    """The spine of a flame that stands at (x, foot): a wave climbs it, wider as it goes."""
    return np.stack([x + lean * S ** 1.6 + by * S * np.sin(TAU * (S * .85 - t + lag)), foot - high * S], 1)


def arc(x, y, r0, r1, a0, a1):
    a = np.radians(a0 + (a1 - a0) * S)
    r = r0 + (r1 - r0) * S
    return np.stack([x + r * np.sin(a), y - r * np.cos(a)], 1)


def deep(cel, path, radii, start=0., reach=1., k=1.):
    """How deep each pixel lies (below 0: outside) in a limb: `path` from `start` to `reach`, `k` times as thick as `radii` along it."""
    at = start + S * (reach - start)
    px, py = np.interp(at, S, path[:, 0]), np.interp(at, S, path[:, 1])
    r = np.interp(S, np.linspace(0, 1, len(radii)), radii) * k
    y, x = np.mgrid[0:cel.h, 0:cel.w]
    return (np.where(r < .5, -9, r) - np.hypot(x[..., None] - px, y[..., None] - py)).max(-1)


def burn(cel, limbs, tones=FIRE, thin=(1, .76, .54, .34, .2), short=(1, .87, .72, .56, .42)):
    """Limbs on fire: `limbs` are (path, radii) or (path, radii, start)."""
    for tone, k, reach in zip(tones, thin, short):
        for path, radii, *start in limbs:
            start = start[0] if start else 0
            cel.fill(deep(cel, path, radii, start, start + (1 - start) * reach, k) > 0, *tone)


def bands(cel, depth, tones, marks):
    for tone, mark in zip(tones, marks):
        cel.fill(depth > mark, *tone)


def ball(cel, x, y, r):
    yy, xx = np.mgrid[0:cel.h, 0:cel.w]
    return r - np.hypot(xx - x, yy - y)


def disc(cel, x, y, rx, ry=None):
    return ellipse(cel.h, cel.w, x, y, max(rx, .01), max(ry or rx, .01))


def clean(cel):
    cel.c = np.where(cel.a, tidy(cel.c, cel.a), -1)
    return cel


def wave(t, lag=0., by=1.):
    return by * np.sin(TAU * (t + lag))


def ease(t):
    return 1 - (1 - np.clip(t, 0, 1)) ** 2


def flame():
    frames, x = [], 7.5
    for i in range(8):
        t, cel = i / 8, Cel(16, 24)
        lean = wave(t, .1, 1.4)
        burn(cel, [
            (lick(x - 2, 20, 9 + wave(t, .5, 2), 1.6, t, .2, -3 + lean * .5), [2.6, 2.3, 1.4, .6]),
            (lick(x + 2.2, 20, 7.5 + wave(t, .0, 2.2), 1.6, t, .7, 3.2 + lean * .5), [2.4, 2.1, 1.3, .6]),
            (lick(x, 19.4, 15 + wave(t, .25, 1.6), 3.2, t, .1, lean), [3.4, 4.4, 2.7, .6]),
        ], FIRE[:4])
        cel.fill(deep(cel, lick(x, 19.4, 5.5 + wave(t, .6, .8), 1, t), [2, 1.6, .8]) > 0, *FIRE[4])
        u = (t + .45) % 1
        if u < .7:
            tip = x + lean + 3 * np.sin(TAU * (.8 - t + .1))
            burn(cel, [(curve((tip - 1.5 * u, 5 - 4 * u), (tip - 2.4 * u, 2.6 - 4 * u)), [1.6 - .9 * u, .8])], COOLING[1:])
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 12, 'loop': True, 'glow': False, 'at': [8, 15]}


def embers():
    """Licks that cling to who burns, and what flies up off them."""
    frames, n = [], 10
    # where each is born, how high it climbs, how it drifts, its lag
    motes = [(6, 25, 22, -3, .0), (17, 26, 24, 3, .35), (11, 22, 20, 2, .62), (3, 19, 14, -1, .8), (20, 17, 14, 2, .15), (14, 27, 20, -4, .5)]
    for i in range(n):
        t, cel = i / n, Cel(24, 32)
        for x, lag, high in ((5, 0, 9), (18, .45, 11), (11.5, .7, 7)):
            u = (t + lag) % 1
            swell = np.sin(np.pi * u) ** .6
            burn(cel, [(lick(x, 30 - 4 * u, high * (.5 + .6 * u), 1.8, t, lag), [2.2 * swell, 2.4 * swell, 1.2 * swell, .6 * swell])], FIRE[:4])
        for x, y, climbs, drift, lag in motes:
            u = (t + lag) % 1
            tone = FIRE[3] if u < .3 else FIRE[2] if u < .5 else FIRE[1] if u < .72 else FIRE[0]
            px, py = round(x + drift * u + wave(u, lag, 1.2)), round(y - climbs * ease(u))
            cel.rect(px, py, px + 1, py + (1 if u < .85 else 0), C(*tone))
        frames.append(cel)
    return {'frames': frames, 'fps': 12, 'loop': True, 'glow': False, 'at': [12, 20]}


def smoke():
    frames, n = [], 8
    # where each ball starts and ends, its size at its fullest, when it starts to be eaten
    balls = [((15, 22), (15, 15), 7.4, .34), ((11, 23), (6, 18), 5.4, .2), ((20, 23), (25, 17), 5.8, .26), ((14, 20), (11, 7), 5, .44), ((18, 20), (21, 8), 4.4, .38)]
    for i in range(n):
        t, cel = i / (n - 1), Cel(32, 32)
        whole = np.zeros((32, 32), bool)
        mid, lit = whole.copy(), whole.copy()
        for a, b, r, when in balls:
            x, y = (a[k] + (b[k] - a[k]) * ease(t) for k in (0, 1))
            r *= (.62 + .38 * ease(t * 3)) * (1 - .9 * max(0, t - .5))
            eaten = np.clip((t - when) / (1.02 - when), 0, 1)
            one = disc(cel, x, y, r) & ~disc(cel, x + r * (1.25 - eaten), y + r * (1.45 - 1.1 * eaten), r * 1.1 * min(1, eaten * 3))
            whole, mid, lit = whole | one, mid | one & disc(cel, x - r * .22, y - r * .26, r * .92), lit | one & disc(cel, x - r * .34, y - r * .42, r * .58)
        for mask, tone in zip((whole, mid, lit), (2, 3, 4) if t < .5 else (3, 4, 4)):
            cel.fill(mask, 'ash', tone)
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 14, 'glow': False, 'at': [16, 20]}


def fireball():
    frames, x = [], 11.5
    for i in range(6):
        t, cel = i / 6, Cel(24, 24)
        burn(cel, [
            (curve((x - 2.5, 8), (x - 7 + wave(t, .1), 12), (x - 5 + wave(t, .35, 1.6), 18.5 + wave(t, .2, 1.4))), [3.8, 2.5, .6]),
            (curve((x + 2.5, 8), (x + 7 + wave(t, .6), 12), (x + 5 + wave(t, .85, 1.6), 18 + wave(t, .7, 1.4))), [3.8, 2.5, .6]),
            (curve((x, 7.4), (x + wave(t, 0, 2.4), 15), (x + wave(t, .25, 3), 23)), [6.2, 4.6, .6]),
        ], FIRE[:4])
        cel.fill(deep(cel, curve((x, 7), (x + wave(t, .1, 1.4), 13.5)), [3, .8]) > 0, *FIRE[4])
        for lag, side in ((.0, -1), (.5, 1)):
            u = (t + lag) % 1
            burn(cel, [(curve((x + side * (4 + 2 * u), 16 + 5 * u), (x + side * (4 + 1.5 * u), 18 + 5 * u)), [1.5 - .6 * u, .8])], COOLING[1:])
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 16, 'loop': True, 'glow': False, 'at': [12, 8]}


ARROW = [
    '...kk...',
    '..kiik..',
    '..kiik..',
    '.kiijjk.',
    '.kijjjk.',
    '.kkjjkk.',
    '...ws...', '...ws...', '...ws...', '...ws...', '...ws...', '...ws...', '...ws...', '...ws...',
    '..kwsk..',
    '.kfwsgk.',
    'kffwsggk',
    'kffwsggk',
    'kfkwskgk',
    'kk.kk.kk',
]
WOOD = {'k': C('ink', 0), 'i': C('iron', 5), 'j': C('iron', 3), 'w': C('timber', 4), 's': C('timber', 2), 'f': C('linen', 5), 'g': C('linen', 3)}


def fire_arrow():
    frames, x = [], 7.5
    for i in range(6):
        t, cel = i / 6, Cel(16, 24)
        burn(cel, [(curve((x, 5), (x + wave(t, 0, 1.4), 10), (x + wave(t, .3, 2), 16)), [5, 4.4, .6])], FIRE[:4])
        cel.map(4, 3, ARROW, WOOD)
        burn(cel, [
            (curve((x - 2.6, 7), (x - 5.4 + wave(t, .1, .8), 11), (x - 3.6 + wave(t, .4, 1.4), 16 + wave(t, .2, 1.6))), [2.4, 2.2, .6]),
            (curve((x + 2.6, 7), (x + 5.4 + wave(t, .6, .8), 11), (x + 3.6 + wave(t, .9, 1.4), 15 + wave(t, .7, 1.6))), [2.4, 2.2, .6]),
            (curve((x, 9), (x + wave(t, .5, 1.6), 12), (x + wave(t, .8, 2.4), 15)), [2.6, 2, .6]),
        ], FIRE[:4])
        frames.append(cel)
    return {'frames': frames, 'fps': 16, 'loop': True, 'glow': False, 'at': [12 - 4, 10]}


def fire_burst():
    """A lump of white heat, a ball of fire that rolls up out of it, then its heart opens and four rags of it climb, curl and die to smoke."""
    n, frames = 9, []
    # a rag: its path from the ball's heart to its tip, its thickness, the frame it is dead at, how far it is thrown, how much it curls
    rags = [
        (curve((25, 34), (43, 37), (46, 23), (36, 19)), [8, 6.6, 4, .8], 7.4, (4, -5), -34),
        (curve((21, 32), (9, 21), (19, 0), (32, 8), (28, 15)), [9.5, 8.4, 6.2, 3.6, .8], 8.9, (1, -4), 30),
        (curve((20, 36), (3, 40), (0, 24), (10, 21)), [7.4, 5.8, 3.4, .8], 6.3, (-3, -6), 36),
        (curve((25, 39), (34, 46), (42, 42)), [4.6, 3.2, .8], 5.0, (4, 0), 18),
    ]
    holes = {2: [(25, 32, 5), (16, 29, 2.6), (32, 27, 2.4)], 3: [(25, 33, 9.5), (15, 30, 4.4), (33, 27, 4), (22, 20, 2.6)]}
    for i in range(n):
        cel = Cel(48, 48)
        if i == 0:
            lump = np.max([ball(cel, 22, 33, 9), ball(cel, 13.5, 35, 5.6), ball(cel, 32, 34, 7), ball(cel, 25.5, 26, 7), ball(cel, 38, 36.5, 3.4)], 0)
            bands(cel, lump, FIRE, (0, .1, 1.1, 2.1, 3.4))
            frames.append(clean(cel))
            continue
        eaten = np.max([ball(cel, *h) for h in holes[i]], 0) if i in holes else np.full((48, 48), -99.)
        if i < 3:
            bands(cel, np.minimum(ball(cel, 23.5, 31, 13), -eaten), FIRE, (0, 1.3, 3, 5, 7.4))
        whole = np.full((48, 48), -99.)
        for path, radii, dead, thrown, curl in rags:
            u = np.clip((i - 1) / (dead - 1), 0, 1)
            if u >= 1:
                continue
            middle, a = path[24], np.radians(curl * u)
            turned = (path - middle) @ np.array([[np.cos(a), np.sin(a)], [-np.sin(a), np.cos(a)]]) + middle + np.array(thrown) * ease(u)
            depth = np.minimum(deep(cel, turned, radii, .62 * u, 1, 1 - .72 * u ** 1.4), -eaten)
            tones, marks = ((FIRE, (0, 1.2, 2.7, 4.4, 6.4)) if u < .2 else (FIRE[:4], (0, 1.1, 2.3, 3.8)) if u < .42 else (COOLING, (0, .9, 1.9, 3)) if u < .6
                            else (DYING, (0, .8, 1.7)) if u < .78 else (SMOKE, (0, .7, 1.6)))
            bands(cel, depth, tones, marks)
            whole = np.maximum(whole, depth)
        if i < 3:  # where one tongue rolls over another its edge is orange, not red
            cel.c = np.where((cel.c == C(*FIRE[0])) & (np.maximum(whole, ball(cel, 23.5, 31, 13)) > 1.6) & (eaten < -1.5), C(*FIRE[1]), cel.c)
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 20, 'glow': False, 'at': [24, 31]}


def divine_fire():
    """A sheet of white-gold fire that stands up out of a line of light on the ground, uneven, and leaves upwards."""
    n, frames, foot = 10, [], 44
    # where it stands, how high, how thick, its lean, its lag, when it lets go of the ground
    tongues = [(6, 15, 3, 1.5, .55, .12), (32, 23, 3.8, 1, .8, .2), (13, 31, 4.6, -1, .3, .24), (22.5, 41, 5.2, 1, .0, .3)]
    for i in range(n):
        t, cel, limbs = i / (n - 1), Cel(40, 48), []
        for x, high, wide, lean, lag, when in tongues:
            up = high * (.55 if i == 0 else 1)
            let = np.clip((t - when) / (.98 - when), 0, 1)
            fat = (1.1, 1.15)[i] if i < 2 else (1 - let) ** .6
            limbs.append((lick(x, foot - 2 * let, up, 3, t * 1.4, lag, lean), [wide * .9 * fat, wide * fat, wide * .7 * fat, wide * .36 * fat, .7], .8 * let))
        if i < 7:
            half, band = (15, 18, 18.5, 18.5, 18, 16, 12)[i], (2, 2, 1.7, 1.4, 1.2, 1, .8)[i]
            bands(cel, deep(cel, curve((19.5 - half, foot), (19.5, foot + 2), (19.5 + half, foot)), [.6, band, band, .6]), LIGHT[1:4] if i < 4 else LIGHT[1:3], (0, .6, 1.2))
        burn(cel, limbs, LIGHT if i < 5 else LIGHT[:4] if i < 7 else LIGHT[:2], (1, .8, .62, .46, .26), (1, .93, .85, .74, .6))
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 18, 'glow': False, 'at': [20, 34]}


def sun_burst():
    """A disc of light that opens from within into a ring, thick on the side the light comes from, its flares running round it."""
    n, frames, c = 8, [], 23.5
    for i in range(n):
        cel = Cel(48, 48)
        r = (10, 17.5, 19.6, 21, 22, 22.7, 23.1, 23.4)[i]
        hole, off = (0, 0, 10.5, 16.4, 19.4, 21.2, 22.4, 23)[i], (0, 0, 3.4, 3.2, 2.5, 1.9, 1.4, 1)[i]
        rim = np.minimum(ball(cel, c, c, r), -ball(cel, c + off, c + off, hole)) if hole else ball(cel, c, c, r)
        if 0 < i < 5:
            for a, long, high, wide in ((250, 74, 4.4, 3.4), (20, 40, 3, 2.4), (95, 62, 3.6, 2.6), (170, 34, 2.4, 2)):
                a += 16 * i
                rim = np.maximum(rim, deep(cel, arc(c, c, r - 2, min(r + high, 23.2), a, a + long), [wide, wide * .8, .7]))
        for a, wide in ((62, 3), (200, 4), (318, 2.6), (262, 2.2)) if i > 4 else ():  # what is left breaks, unevenly
            x, y = c + r * np.sin(np.radians(a)), c - r * np.cos(np.radians(a))
            rim = np.minimum(rim, -ball(cel, x, y, wide * (i - 4)))
        bands(cel, rim, LIGHT if i < 4 else LIGHT[:4] if i < 6 else LIGHT[:2], (0, 1, 2, 3.2, 5) if i else (0, .1, 1, 2, 3.4))
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 18, 'glow': False, 'at': [24, 24]}


def light_ring():
    frames, x = [], 11.5
    for i in range(6):
        t, cel = i / 6, Cel(24, 24)
        for lag in (.5, 0):
            u = (t / 2 + lag) % 1
            rx, ry, y = 8 - 5 * u, 3.6 - 2.2 * u, 10 + 11 * u
            cel.fill(disc(cel, x, y, rx, ry) & ~disc(cel, x, y - .4, rx - 1.4, ry - 1), *LIGHT[1 if u < .5 else 0])
        whole, hole = disc(cel, x, 7.5, 10.4, 5.6), disc(cel, x, 8.4, 6.8, 2.6)
        cel.fill(whole & ~hole, *LIGHT[0])
        cel.fill(disc(cel, x, 7.5, 9.5, 4.8) & ~disc(cel, x, 8.5, 7.6, 3.4), *LIGHT[1])
        cel.fill(disc(cel, x, 6.8, 9, 4) & ~disc(cel, x, 8.2, 8, 3.6), *LIGHT[3])
        cel.fill(disc(cel, x + 8.6 * np.cos(TAU * t), 7.5 + 4 * np.sin(TAU * t), 2.6, 1.8) & whole & ~hole, *LIGHT[4])
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 14, 'loop': True, 'glow': False, 'at': [12, 8]}


def spark():
    frames, x = [], 7.5
    for i in range(6):
        t, cel = i / 6, Cel(16, 20)
        for y in range(6, 20):
            u = (y - 6) / 14
            for lag, tone in ((0, 1), (.5, 2)):
                cel.fill(disc(cel, x + 3.4 * (1 - u * .55) * np.sin(TAU * (y / 11 - t + lag)), y, 1.5 - .7 * u), *ARCANE[tone if u < .7 else 1])
        burn(cel, [(curve((x, 1.2), (x, 5), (x, 11.5)), [.8, 4.2, .8])], ARCANE[1:], (1, .74, .5, .3), (1, .95, .85, .75))
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 16, 'loop': True, 'glow': False, 'at': [8, 6]}


def thunder():
    n, frames = 8, []
    falls = [[(27, 0), (19, 12), (25, 14), (16, 27), (22, 28.5), (19.5, 41)], [(22, 0), (26, 9), (19, 13), (25, 24), (18, 28), (20, 41)]]
    arms = [[(24, 13.5), (31, 18), (30, 22), (37, 28)], [(17, 26), (10, 27), (10, 32), (4, 36)]]

    def bolt(cel, way, wide, foot, tones, gaps=()):
        for tone, k in zip(tones, (1, .72, .46, .28)):
            for j, (a, b) in enumerate(zip(way, way[1:])):
                if j not in gaps:
                    r = [wide + (foot - wide) * s / (len(way) - 1) for s in (j, j + 1)]
                    cel.fill(deep(cel, curve(a, b), r, 0, 1, k) > 0, *tone)

    for i in range(n):
        cel = Cel(40, 48)
        if i < 2:
            for arm in arms:
                bolt(cel, arm if i else arm[:3], (1.7, 2.3)[i], .7, LIGHT[:4])
            bolt(cel, falls[0], (2.4, 3.2)[i], (2.6, 3.6)[i], [LIGHT[0], LIGHT[1], LIGHT[3], LIGHT[4]])
            burn(cel, [(curve((19.5, 41), (19.5 + dx * (.6, 1)[i], 41 + dy * (.6, 1)[i])), [(2.4, 3.4)[i], .7]) for dx, dy in ((-16, 2), (15, 1), (-10, -7), (12, -8), (6, 5))], LIGHT[:4], (1, .75, .5, .32))
            cel.fill(disc(cel, 19.5, 41, (5, 6.5)[i], (3.6, 4.4)[i]), *LIGHT[4])
        elif i == 2:
            bolt(cel, falls[1], 1.8, 2.2, LIGHT[:4])
        elif i == 3:
            bolt(cel, falls[1], 1.3, 1.6, LIGHT[:3], (1, 3))
        elif i < 7:
            bolt(cel, [(8 - i, 40), (11 - i, 36), (13 - i, 40), (16 - i, 35)], 1.1, .8, LIGHT[:2])
            bolt(cel, [(24 + i, 36), (27 + i, 41), (29 + i, 37), (32 + i, 42)], 1.1, .8, LIGHT[:2])
        else:
            bolt(cel, [(5, 39), (7, 36)], 1, .8, LIGHT[:1])
            bolt(cel, [(33, 38), (35, 41)], 1, .8, LIGHT[:1])
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 20, 'glow': False, 'at': [20, 38]}


SPELLS = {f.__name__: f() for f in (flame, embers, smoke, fireball, fire_arrow, fire_burst, divine_fire, sun_burst, light_ring, spark, thunder)}
