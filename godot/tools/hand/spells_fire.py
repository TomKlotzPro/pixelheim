"""The fire's, the light's and the storm's effects: what burns, what flies burning, what falls from the sky.

Everything is made of limbs: a path, as thick as one says along it. A fire is its limbs in the edge's tone, then the same
ones thinner and shorter in each hotter tone, so its heart lies low and its tips are red. A blow is two frames of
everything, then it opens from its heart, and what is left travels, thins and goes out, each piece in its own time. All are
laid as they are, not added as light: added onto grass or snow, a flame loses its reds and a light its gold.
"""
import numpy as np
from kit import C, Cel, ellipse, grow, move, tidy

FIRE = [('ember', 3), ('flame', 1), ('flame', 2), ('flame', 3), ('flame', 4)]
COOLING = [('ember', 2), ('ember', 3), ('flame', 1), ('flame', 2)]
LIGHT = [('crown', 2), ('crown', 3), ('crown', 4), ('flame', 4), ('hoar', 5)]
ARCANE = [('umbra', 1), ('umbra', 2), ('umbra', 3), ('umbra', 4), ('hoar', 5)]
STORM = [('umbra', 2), ('crown', 4), ('flame', 4), ('hoar', 5)]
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
        lean = wave(t, .1, 1.5)
        burn(cel, [
            (lick(x - 2.4, 19.6, 9.5 + wave(t, .5, 1.8), 1.2, t, .2, -1.3 + lean * .4), [2, 2.2, 1.5, .7]),
            (lick(x + 2.6, 19.6, 8 + wave(t, .0, 1.8), 1.2, t, .7, 1.5 + lean * .4), [1.8, 2, 1.4, .7]),
            (lick(x, 19.2, 15 + wave(t, .25, 1.6), 3, t, .1, lean), [2.8, 4.2, 2.7, .6]),
        ], FIRE[:4])
        cel.fill(deep(cel, lick(x, 18.6, 5.5 + wave(t, .6, 1.2), 1.4, t), [1.3, 1.9, .8]) > 0, *FIRE[4])
        u = (t + .45) % 1
        if u < .7:
            tip = x + lean + 2.8 * np.sin(TAU * (.8 - t + .1))
            burn(cel, [(curve((tip - 1.5 * u, 5 - 4 * u), (tip - 2.4 * u, 2.6 - 4 * u)), [1.6 - .9 * u, .8])], COOLING[1:])
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 12, 'loop': True, 'glow': False, 'at': [8, 14]}


def embers():
    """Licks that cling to who burns, and what flies up off them."""
    frames, n = [], 10
    # where each is born, how high it climbs, how it drifts, its lag
    motes = [(6, 25, 22, -3, .0), (17, 24, 22, 3, .35), (11, 20, 18, 2, .62), (3, 19, 14, -1, .8), (18, 15, 13, 2, .15), (14, 27, 20, -4, .5)]
    for i in range(n):
        t, cel = i / n, Cel(24, 32)
        for x, foot, lag, high in ((4.5, 30, 0, 9), (16.5, 20, .25, 9), (19, 30, .5, 10.5), (11.5, 30, .75, 7)):
            u = (t + lag) % 1
            swell = np.sin(np.pi * u) ** .6
            burn(cel, [(lick(x, foot - 4 * u, high * (.5 + .6 * u), 1.6, t, lag), [2.2 * swell, 2.4 * swell, 1.3 * swell, .6 * swell])], FIRE[:4])
        for x, y, climbs, drift, lag in motes:
            u = (t + lag) % 1
            tone = FIRE[3] if u < .3 else FIRE[2] if u < .5 else FIRE[1] if u < .72 else FIRE[0]
            px, py = round(x + drift * u + wave(u, lag, 1.2)), round(y - climbs * ease(u))
            cel.rect(px, py, px + 1, py + (1 if u < .85 else 0), C(*tone))
        frames.append(cel)
    return {'frames': frames, 'fps': 12, 'loop': True, 'glow': False, 'at': [12, 20]}


def smoke():
    frames, n = [], 8
    # where each ball starts and ends, its size at its fullest, the frame it is gone at; the far ones first
    balls = [((18, 21), (24, 3), 4.6, 7.6), ((13, 21), (8, 5), 5.2, 8.8), ((21, 23), (27, 14), 6, 6.6), ((10, 24), (4, 17), 5.6, 5.8), ((15.5, 22), (17, 10), 7.6, 8.2)]
    for i in range(n):
        cel = Cel(32, 32)
        for a, b, r, gone in balls:
            u = (i + .6) / gone
            size = r * min(1, .64 + .3 * i) * min(1, 1.45 * (1 - u) + .12)
            if u >= 1 or size < 1.1:
                continue
            x, y = (a[k] + (b[k] - a[k]) * ease(u) for k in (0, 1))
            for tone, part in (2, disc(cel, x, y, size)), (3, disc(cel, x - size * .24, y - size * .28, size * .9)), (4, disc(cel, x - size * .34, y - size * .42, size * .56)):
                cel.fill(part & disc(cel, x, y, size), 'ash', tone)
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
    '..kk..',
    '.kiik.',
    '.kijk.',
    'kiijjk',
    'kikkjk',
    'kkwskk',
    '.kwsk.', '.kwsk.', '.kwsk.', '.kwsk.', '.kwsk.', '.kwsk.', '.kwsk.', '.kwsk.', '.kwsk.',
    'kfwsgk',
    'kfwsgk',
    'kfwsgk',
    'kfwsgk',
    'kfkkgk',
    'kk..kk',
]
WOOD = {'k': C('ink', 0), 'i': C('iron', 5), 'j': C('iron', 3), 'w': C('timber', 4), 's': C('timber', 2), 'f': C('linen', 5), 'g': C('linen', 3)}


def fire_arrow():
    """An arrow with burning tow behind its head: the iron leads, the fire streams back on both sides of the shaft."""
    frames, x = [], 7.5
    for i in range(6):
        t, cel = i / 6, Cel(16, 24)
        burn(cel, [
            (curve((x - .5, 7), (x - 5 + wave(t, .1, .6), 8.5), (x - 3.4 + wave(t, .35, 1), 13), (x - 4 + wave(t, .5, 1.4), 17 + wave(t, .2, 2))), [2.9, 2.7, 1.7, .7]),
            (curve((x + .5, 7), (x + 5 + wave(t, .6, .6), 8.5), (x + 3.4 + wave(t, .85, 1), 13), (x + 4 + wave(t, .0, 1.4), 17 + wave(t, .7, 2))), [2.9, 2.7, 1.7, .7]),
        ], FIRE[:4])
        cel.map(5, 1, ARROW, WOOD)
        burn(cel, [(curve((x, 8), (x + wave(t, .5, .8), 9.5), (x + wave(t, .8, 1.4), 12 + wave(t, .4, .8))), [2, 1.7, .7])], FIRE[2:], (1, .7, .45), (1, .8, .6))
        frames.append(cel)
    return {'frames': frames, 'fps': 16, 'loop': True, 'glow': False, 'at': [8, 8]}


def fire_burst():
    """A lump of white heat, a ball of fire that rolls up out of it, then its heart opens and its rags climb, curl and die to smoke."""
    n, frames = 9, []
    # a rag: its path in the ball, from the heart to the tip; its path when it dies; its thickness, then; how thick it dies;
    # the frame it is dead at; where its small second tip points
    rags = [
        ([(25, 34), (43, 37), (46, 23), (36, 18)], [(37, 29), (48, 21), (34, 15), (42, 4)], [8, 6.6, 4, .8], 4.4, 7.7, (-6, -9)),
        ([(21, 32), (9, 21), (19, 0), (32, 7), (29, 15)], [(19, 27), (11, 19), (20, 12), (31, 9), (19, 1)], [9.5, 8.4, 6.2, 3.6, .8], 5.2, 9.1, (9, -9)),
        ([(20, 36), (3, 40), (0, 24), (10, 20)], [(9, 33), (-1, 27), (11, 21), (4, 11)], [7.4, 5.8, 3.4, .8], 3.8, 6.9, (5, -8)),
        ([(25, 39), (34, 46), (43, 41)], [(35, 42), (43, 44), (45, 35)], [4.6, 3.4, .8], 2.6, 5.4, None),
        ([(15, 38), (9, 45), (4, 42)], [(10, 43), (3, 44), (2, 37)], [3.8, 2.8, .8], 2.2, 4.7, None),
    ]
    holes = {2: [(25, 32, 4.6), (22, 28, 3), (29, 29, 2.4)], 3: [(25, 33, 9), (18, 31, 5), (32, 28, 4.6), (27, 24, 4.4)]}
    sparks = [((26, 26), (13, -23)), ((20, 28), (-15, -19)), ((30, 32), (15, -13)), ((22, 24), (-4, -21)), ((17, 34), (-14, -7))]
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
        for there, gone, radii, size, dead, fork in rags:
            u = np.clip((i - 1) / (dead - 1), 0, 1)
            if u >= 1:
                continue
            go = ease(u * 1.6)
            path = curve(*[np.array(a) + (np.array(b) - a) * go for a, b in zip(there, gone)])
            dying = np.interp(np.linspace(0, 1, len(radii)), (0, .3, .66, 1), (.36, 1, .6, .12)) * size
            thick = (np.array(radii) * (1 - go) + dying * go) * (1 - .5 * max(0, u - .35))
            depth = np.minimum(deep(cel, path, np.maximum(thick, .6)), -eaten)
            if fork and u > .15 and i > 3:
                root = path[15]
                depth = np.maximum(depth, deep(cel, curve(root, root + np.array(fork) * (.2, .6), root + np.array(fork) * (1, 1 + .3 * u)), [thick[1] * .7, thick[1] * .45, .6]))
            if u > .55:  # eaten from below, as embers are
                bx, by = path[14]
                depth = np.minimum(depth, -ball(cel, bx + 2, by + 1.5, 6 * (u - .45)))
            tones, marks = ((FIRE, (0, 1.2, 2.7, 4.4, 6.4)) if u < .2 else (FIRE[:4], (0, 1.1, 2.1, 3.2)) if u < .42 else (COOLING, (0, .9, 1.8, 2.8)) if u < .6
                            else (COOLING[:3], (0, .9, 1.9)) if u < .76 else (SMOKE, (0, .8, 1.8)))
            bands(cel, depth, tones, marks)
            whole = np.maximum(whole, depth)
        if i < 3:  # where one tongue rolls over another its edge is orange, not red
            cel.c = np.where((cel.c == C(*FIRE[0])) & (np.maximum(whole, ball(cel, 23.5, 31, 13)) > 1.6) & (eaten < -1.5), C(*FIRE[1]), cel.c)
        for k, ((x, y), (dx, dy)) in enumerate(sparks if i > 1 else []):
            if i < 8 - k % 3:
                go = ease((i - .5) / 7)
                px, py = round(x + dx * go), round(y + dy * go)
                cel.rect(px, py, px + 1, py + (i < 7 - k % 3), C(*(FIRE[3] if i < 3 else FIRE[2] if i < 5 else FIRE[1] if i < 6 else FIRE[0])))
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 20, 'glow': False, 'at': [24, 31]}


def divine_fire():
    """A sheet of white-gold fire that stands up out of a line of light on the ground, all of it in one wind, and leaves upwards."""
    n, frames, foot = 10, [], 44
    # where it stands, how high, how thick, the frame it lets go of the ground, the frame it is gone at; the far ones first
    tongues = [(17, 42, 5.6, 2.2, 10.4), (28, 31, 4.8, 1.8, 9.4), (8.5, 24, 4.2, 1.4, 8.4), (33, 14, 3.2, 1, 7)]
    for i in range(n):
        cel = Cel(40, 48)
        for x, high, wide, when, gone in tongues:
            u = np.clip((i - when) / (gone - when), 0, 1)
            if u >= 1:
                continue
            path = lick(x, foot - high * .55 * u ** 1.2, high * (.5 if i == 0 else 1 - .52 * u), 3.6, i / n * 1.5, x / 90 + .08, 2)
            fat = (1.1, 1.12)[i] if i < 2 else .9 - .52 * u
            depth = deep(cel, path, np.maximum(np.array([.8 - .5 * u, 1, .8, .5, .1]) * wide * fat, .6))
            bands(cel, depth, LIGHT if u < .5 else LIGHT[:4] if u < .8 else LIGHT[:3], (0, .9, 1.7, 2.5, 3.4) if u < .5 else (0, .8, 1.5, 2.2))
        if i < 7:
            half, band = (15, 18, 18.5, 18.5, 18, 16, 12)[i], (2.8, 3, 2.2, 1.6, 1.2, 1, .8)[i]  # the light they stand in, over their feet
            pool, stood = deep(cel, curve((19.5 - half, foot), (19.5, foot + 2), (19.5 + half, foot)), [.6, band, band, .6]), cel.a
            bands(cel, pool, LIGHT[1:4] if i < 4 else LIGHT[1:3], (0, .6, 1.2))
            cel.fill((pool > 0) & stood, *LIGHT[3])
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 18, 'glow': False, 'at': [20, 34], 'ground': 10}


def sun_burst():
    """A small sun over the foe: a white heart in a crown of rays, long and short in turn. The heart opens into a thin ring, the
    crown turning with it; the rays run out of it and burn down to points."""
    n, frames, c = 8, [], 23.5
    for i in range(n):
        cel, go = Cel(48, 48), ease(max(i - 1, 0) / (n - 2))
        ring = (5.4, 9.2, 12.4, 15.2, 17.4, 19, 20.2, 21)[i]
        depth = np.full((48, 48), -9.)
        if i < 5:
            depth = ball(cel, c, c, ring)
            if i > 1:
                depth = np.minimum(depth, -ball(cel, c, c, ring - (3.4, 2.4, 1.6)[i - 2]))
        else:  # it breaks between the rays
            for j in range(6):
                depth = np.maximum(depth, deep(cel, arc(c, c, ring, ring, 60 * j + 14 + 26 * go, 60 * j + 14 + 26 * go + (30, 20, 9)[i - 5]), [.6, (1, .9, .8)[i - 5], .6]))
        for j in range(12):
            long, turn = j % 2 == 0, 30 * j + 26 * go
            near = ring - 1 + (0 if long else -.6)
            far = min(near + ((9, 15.4) if long else (5, 9))[min(i, 1)] * (1 - .86 * go), 21.8)
            if i > 3 and not long:
                continue
            depth = np.maximum(depth, deep(cel, arc(c, c, near, max(far, near + 1.4), turn, turn), [(2.5 if long else 2) * (1.05 - .55 * go), (1.7 if long else 1.3) * (1.05 - .5 * go), .6]))
        bands(cel, depth, LIGHT if i < 5 else LIGHT[:3] if i < 7 else LIGHT[:2], (0, .8, 1.5, 2.3, 3.6) if i < 2 else (0, .5, 1, 1.5, 9))
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 18, 'glow': False, 'at': [24, 24]}


def light_ring():
    """A hoop of light, a glint running round it, and the ripples it leaves in the air behind."""
    frames, x, y = [], 11.5, 7
    for i in range(6):
        t, cel = i / 6, Cel(24, 24)
        for lag in (.5, 0):
            u = (t / 2 + lag) % 1
            rx, ry, back = 8.2 - 5 * u, 3.2 - 1.2 * u, 11.6 + 9.4 * u
            cel.fill(disc(cel, x, back, rx, ry) & ~disc(cel, x, back - 2 + .6 * u, rx * 1.04, ry), *LIGHT[2 if u < .3 else 1 if u < .7 else 0])
        whole, hole = disc(cel, x, y, 10.6, 5.4), disc(cel, x, y + 1, 6.9, 2.3)
        cel.c = np.where(grow(whole), -1, cel.c)
        for tone, mask in (0, whole), (1, disc(cel, x, y, 9.6, 4.5)), (3, disc(cel, x, y - .5, 9.2, 3.9) & ~disc(cel, x, y + 1.4, 8, 3.4)):
            cel.fill(mask & ~hole, *LIGHT[tone])
        cel.fill(disc(cel, x + 8.6 * np.cos(TAU * t), y + 3.7 * np.sin(TAU * t), 2.6, 1.9) & disc(cel, x, y, 9.6, 4.5) & ~hole, *LIGHT[4])
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 14, 'loop': True, 'glow': False, 'at': [12, 7]}


def spark():
    """The staff's own bolt: a white-hot point, and three wisps of violet it draws behind it."""
    frames, x = [], 7.5
    for i in range(6):
        t, cel = i / 6, Cel(16, 22)
        tail = deep(cel, curve((x, 8), (x + wave(t, 0, 2.6), 13), (x + wave(t, .3, 3), 21)), [3, 2, .7])
        left = deep(cel, curve((x - 1.6, 7), (x - 5.4 + wave(t, .15, .7), 9.5), (x - 4 + wave(t, .4, 1.3), 15.5 + wave(t, .2, 1.6))), [2.4, 1.9, .7])
        right = deep(cel, curve((x + 1.6, 7), (x + 5.4 + wave(t, .65, .7), 9.5), (x + 4 + wave(t, .9, 1.3), 15.5 + wave(t, .7, 1.6))), [2.4, 1.9, .7])
        point = deep(cel, curve((x, 1.4), (x, 5), (x, 9)), [.7, 2.6, 3.9, 3.4])
        bands(cel, np.max([tail, left, right, point], 0), ARCANE[1:], (0, .9, 1.9, 2.7))
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 16, 'loop': True, 'glow': False, 'at': [8, 7]}


def spark_burst():
    """Where the staff's bolt lands: the white point opens, a ring of violet runs out of it and its wisps go out one by one."""
    n, frames, x, y = 6, [], 15.5, 15.5
    wisps = [(20, 13, 1.), (75, 11, .8), (130, 13.5, .95), (195, 11, .75), (250, 13, 1.), (310, 12, .85)]  # where to, how far, how thick
    for i in range(n):
        cel, u = Cel(32, 32), i / (n - 1)
        if i < 2:
            arms = [deep(cel, arc(x, y, 0, r * (.62, .95)[i], a, a), [(3.6, 3.2)[i], (2.2, 1.7)[i], .7]) for a, r, _ in wisps]
            bands(cel, np.maximum(np.max(arms, 0), ball(cel, x, y, (5.6, 5.2)[i])), ARCANE[1:], (0, .9, 1.9, 2.7))
        else:
            for a, r, k in wisps:
                go, long = r * (.62 + .5 * ease(u)), 5.5 * (1 - u)
                bands(cel, deep(cel, arc(x, y, go - long, go, a - 18 * u, a), [.7, 2.5 * k * (1.12 - u), .7]), ARCANE[(1 if i < 4 else 0):], (0, .7, 1.5, 2.1))
            if i < 4:  # the ring, open where it has begun to go
                for a in (10, 130, 250):
                    bands(cel, deep(cel, arc(x, y, 5.5 + 2.6 * i, 5.5 + 2.6 * i, a, a + (100, 62)[i - 2]), [.7, (1.7, 1.2)[i - 2], .7]), ARCANE[1:], (0, .8))
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 20, 'glow': False, 'at': [16, 16]}


def thunder():
    """One trunk and two arms, all elbows, that fall on the foe; its light jumps away along the ground, and where it struck a few sparks drop and a wisp of smoke goes up."""
    n, frames, foot = 8, [], 43
    trunk = [(30, -1), (19, 13), (25.5, 14.5), (15, 28), (22.5, 28.5), (19.5, 42)]
    again = [(20, -1), (26, 10), (18, 13), (24, 25), (16, 28), (19, 42)]
    arms = [[(25, 15), (32, 19), (31, 24), (37, 31)], [(16, 27), (9, 30), (10, 34), (4, 38)]]
    # the arcs that jump away over the ground, frame by frame: from, to, how high
    jumps = {1: [(13, 1, 4), (26, 38, 5)], 2: [(17, 4, 6), (22, 35, 5)], 3: [(11, 2, 4), (27, 37, 5)], 4: [(31, 37, 3)]}
    sparks = [(-14, 9, 5), (6, 17, 6), (14, 8, 4.2)]  # how far each is thrown, how high, how long it lasts

    def bolt(way, wide, end):
        r = np.linspace(wide, end, len(way))
        return np.max([deep(cel, curve(a, b), [r[k], r[k + 1]]) for k, (a, b) in enumerate(zip(way, way[1:]))], 0)

    def thread(way, core):
        """A thin arc: two pixels of light and one of violet round them."""
        one = Cel(cel.w, cel.h)
        for (x0, y0), (x1, y1) in zip(way, way[1:]):
            one.line(x0, y0, x1, y1, 0)
        two = one.a | move(one.a, 1, 0)
        cel.fill(grow(two), *STORM[0])
        cel.fill(two, *STORM[core])

    for i in range(n):
        cel = Cel(40, 48)
        if i > 2:
            u = (i - 3) / (n - 3)
            wisp = deep(cel, lick(19.5, 42 - 8 * u, 8 + 17 * u, 3.4, .45 * u, .05), np.array([.8, 2, 2, 1.3, .7]) * (1 - .4 * u))
            bands(cel, wisp, SMOKE, (0, .8, 1.7))
        for arm in arms if i < 2 else []:
            thread(arm if i else arm[:3], 1 + i)
        for a, b, high in jumps.get(i, []):
            thread(curve((a, foot + 1), (a + (b - a) * .3, foot - high * 1.7), (b, foot + 1))[::4], 2 if i < 3 else 1)
        if i < 2:
            flash = np.maximum(ball(cel, 19.5, 41.5, (4.2, 5.4)[i]), deep(cel, curve((9 - 3 * i, foot + .5), (30 + 3 * i, foot + .5)), [.8, (2.4, 3.6)[i], .8]))
            bands(cel, np.maximum(bolt(trunk, (1.9, 2.6)[i], (2.8, 3.4)[i]), flash), STORM, (0, .8, 1.5, 2))
        elif i == 2:
            thread(again, 3)
        for dx, up, last in sparks if i > 1 else []:
            u = (i - 1.2) / last
            if u < 1:
                px, py = round(19 + dx * u ** .8), round(foot - 1 - 4 * up * u * (1 - u))
                cel.rect(px, py, px + 1, py + 1, C(*(STORM[1] if u < .45 else LIGHT[1] if u < .75 else LIGHT[0])))
        frames.append(cel)
    return {'frames': frames, 'fps': 20, 'glow': False, 'at': [20, 34], 'ground': 9}


SPELLS = {f.__name__: f() for f in (flame, embers, smoke, fireball, fire_arrow, fire_burst, divine_fire, sun_burst, light_ring, spark, spark_burst, thunder)}
