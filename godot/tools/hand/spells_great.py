"""The great skills' own effects: what falls from the sky, what rolls over the ground, what opens round whoever is struck.

They are bigger than the others (spells.py's BIG) and they take their time: `strikes` is the frame the blow lands on, `from`
where what falls comes from, as far as it is from where it lands, for a blow that goes right.
"""
import numpy as np
from kit import C, Cel, grow, noise, poly, rng
from spells_fire import ARROW, COOLING, FIRE, SMOKE, WOOD, ball, bands, burn, clean, curve, deep, disc, ease, lick, wave

EARTH = [('cinders', 0), ('cinders', 1), ('cinders', 2), ('cinders', 3)]


def rag(cel, path, radii, u, hot=FIRE, cooled=COOLING, late=SMOKE):
    """A limb of fire thrown out along `path`, `u` of its life gone: its root runs after its tip, it thins, reddens, then smokes."""
    if u >= 1 or u < 0:
        return
    reach, root = min(1, .35 + 1.5 * u), .9 * max(0, u - .12) ** .8
    if root >= reach:
        return
    depth = deep(cel, path, np.maximum(np.array(radii) * (1.12 - .8 * u), .55), root, reach)
    tones, marks = ((hot, (0, 1.1, 2.4, 4, 6)) if u < .25 else (hot[:4], (0, 1, 2, 3.2)) if u < .45 else (cooled, (0, .9, 1.8, 2.8)) if u < .62
                    else (cooled[:3], (0, .9, 1.8)) if u < .78 else (late, (0, .8, 1.7)))
    bands(cel, depth, tones, marks)


def thrown(cel, x, y, i, bits, ground, tones):
    """Bits flung from (x, y): (how far, how high, how long they last, their size). They fall on `ground` and cool as they go."""
    for far, high, lasts, size in bits:
        u = i / lasts
        if 0 <= u < 1:
            px, py = round(x + far * ease(u)), round(min(ground, y - high * 4 * u * (1 - u) + (ground - y) * u))
            tone = tones[min(int(u * len(tones)), len(tones) - 1)]
            cel.rect(px, py, px + size - 1, py + max(size - 1 - int(u > .7), 0), C(*tone))


def rock(cel, x, y, r, turn, seed, lit=(1, 1)):
    """A lump of burnt stone, `turn` degrees round, its cracks still alight: hottest on the side it falls towards (`lit`)."""
    dice = rng(seed)
    a = np.radians(np.arange(0, 360, 36) + turn)
    far = r * (.82 + .3 * dice.random(10))
    shape = poly(cel.h, cel.w, list(zip(x + far * np.cos(a), y + far * np.sin(a))))
    yy, xx = np.mgrid[0:cel.h, 0:cel.w]
    side = ((xx - x) * lit[0] + (yy - y) * lit[1]) / (r * np.hypot(*lit))
    cel.fill(grow(shape), *FIRE[0])
    for tone, mark in ((0, -9), (1, -.35), (2, .1)):
        cel.fill(shape & (side > mark), *EARTH[tone])
    for tone, mark in ((1, .5), (2, .68), (3, .84)):
        cel.fill(shape & (side > mark), *FIRE[tone])
    b = np.radians(turn + 250)  # they meet well off its middle: three even lumps read as a skull
    at = np.array([x + r * .42 * np.cos(b), y + r * .42 * np.sin(b)])
    for k, (turned, long) in enumerate(((165, 1.5), (62, .8), (-70, .7))):
        c = b + np.radians(turned)
        far = at + r * long * np.array([np.cos(c), np.sin(c)])
        cel.fill((deep(cel, curve(at, at + r * long * .5 * np.array([np.cos(c + .45), np.sin(c + .45)]), far), [.9, .6]) > 0) & shape & (side < .6), *FIRE[2 - (k > 0)])


def comet(w, h, head, tail, r, stone):
    """Something burning that falls: `head` where it leads, `tail` where its fire ends; a stone of radius `stone` in it, or none."""
    frames, (hx, hy), (tx, ty) = [], head, tail
    way = np.array([tx - hx, ty - hy], float)
    long = np.hypot(*way)
    way, across = way / long, np.array([-way[1], way[0]]) / long
    at = lambda along, side: tuple(np.array(head) + way * along + across * side)
    for i in range(6):
        t, cel = i / 6, Cel(w, h)
        burn(cel, [
            (curve(at(0, r * .55), at(long * .22, r * 1.35), at(long * .6, r * .7 + wave(t, .1, r * .16)), at(long * .82, r * .9 + wave(t, .3, r * .22))), [r * .75, r * .6, r * .34, .7]),
            (curve(at(0, -r * .55), at(long * .22, -r * 1.35), at(long * .5, -r * .7 + wave(t, .6, r * .16)), at(long * .7, -r * 1.0 + wave(t, .8, r * .22))), [r * .75, r * .6, r * .34, .7]),
            (curve(at(-r * .2, 0), at(long * .4, wave(t, 0, r * .3)), at(long * .75, wave(t, .3, r * .5)), at(long, wave(t, .55, r * .4))), [r * 1.1, r * .92, r * .55, r * .3, .7]),
        ], FIRE)
        for k in range(4):  # what it sheds
            u = (t + k / 4) % 1
            burn(cel, [(curve(at(long * (.35 + .55 * u), r * (1.1 if k % 2 else -1.1) * (1 - .3 * u)), at(long * (.43 + .57 * u), r * (.9 if k % 2 else -.9) * (1 - .3 * u))), [r * .22 * (1.2 - u), .7])], COOLING[1:] if u < .6 else COOLING[:2])
        if stone:
            rock(cel, *at(r * .12, 0), stone, 60 * i, 11, (-way[0], -way[1]))
        frames.append(clean(cel))
    return frames


def meteor():
    """A piece of the sky: a stone the size of a house's chimney, white where it leads, and all its fire behind it."""
    return {'frames': comet(96, 116, (68, 88), (14, 2), 21, 16), 'fps': 16, 'loop': True, 'glow': False, 'at': [72, 94], 'from': [-104, -190]}


def fire_rock():
    """One of a shower: a coal, and its short tail."""
    return {'frames': comet(32, 40, (23, 31), (8, 1), 6, 3.6), 'fps': 16, 'loop': True, 'glow': False, 'at': [24, 33], 'from': [-62, -132]}


def crater(cel, x, y, i, lasts, wide):
    """What it leaves in the ground: a scorched dip, its cracks going out one after the other."""
    if i < 1:
        return
    u = np.clip((i - lasts * .7) / (lasts * .3), 0, 1)
    if u >= 1:
        return
    rx = wide * (1 - .35 * u)
    cel.fill(disc(cel, x, y, rx, rx * .3) & ~cel.a, *EARTH[1])
    cel.fill(disc(cel, x, y + 1, rx * .74, rx * .2), *EARTH[0])
    for k, (a, far) in enumerate(((10, .95), (62, .7), (128, .8), (176, .9), (228, .6), (304, .75))):
        glow = i / lasts + k * .06
        if glow < .85:
            b = np.radians(a)
            way = curve((x, y), (x + rx * far * .5 * np.cos(b + .4), y + rx * .3 * far * .5 * np.sin(b + .4)), (x + rx * far * np.cos(b), y + rx * .3 * far * np.sin(b)))
            cel.fill(deep(cel, way, [1.2, .7]) > 0, *(FIRE[3] if glow < .3 else FIRE[2] if glow < .5 else FIRE[1] if glow < .68 else FIRE[0]))


def blast(cel, x, y, i, puffs, hot=FIRE, cooled=COOLING, late=SMOKE):
    """Fire that rolls: every puff (where it ends, how big, the frame it is born, how long it lives) runs out from (x, y), one
    cloud with its neighbours, and is eaten from below, so that what is left of each is a curl over a hole."""
    ages = [np.clip((i - born) / lasts, 0, 1) for *_, born, lasts in puffs]
    for tones, marks, first, last in ((late, (0, 1.1, 2.6), .68, 1), (cooled[:3], (0, 1, 2.1), .54, .68), (cooled, (0, 1, 2.1, 3.4), .4, .54), (hot, (0, 1.2, 2.8, 4.8, 7.4), -9, .4)):
        whole, holes = np.full((cel.h, cel.w), -99.), np.full((cel.h, cel.w), -99.)
        for (dx, dy, r, born, lasts), u in zip(puffs, ages):
            if i < born or not first < u <= last or u >= 1:
                continue
            go, fades = ease(min(1, u * 1.9)), 1 - .72 * max(0, u - .52) / .48
            px, py = x + dx * go, y + dy * go - 6 * u
            whole = np.maximum(whole, ball(cel, px, py, r * (.66 + .44 * go) * fades))
            if u > .3:
                eaten = min(1, (u - .3) / .4)
                holes = np.maximum(holes, ball(cel, px - dx * .14, py + r * (.7 - .3 * eaten) * fades, r * (.2 + .62 * eaten) * fades))
        bands(cel, np.minimum(whole, -holes), tones, marks)


def meteor_burst():
    """It lands: a white dome, then its fire rolls out low along the ground and stands up in a tree of flame and smoke, stones
    with it. What it leaves in the ground is its mark's (spells_inferno's crater)."""
    n, frames, x, ground = 10, [], 47.5, 98
    puffs = [(-29, -7, 12, -1, 7), (30, -9, 11.5, -1, 6.6), (-17, -25, 13, -.8, 7.8), (19, -28, 13.5, -.8, 8.4), (1, -42, 15, -.6, 8.8), (-13, -58, 12, .2, 8.8), (12, -63, 11.5, .5, 9),
             (-1, -76, 9.5, .9, 9.4), (-36, -20, 7.4, .5, 5.8), (37, -23, 7, .7, 5.6), (-5, -15, 17, -2, 5.8), (10, -13, 15, -2, 5.4)]
    stones = [(-42, 34, 8, 4), (39, 40, 8, 4), (-25, 54, 8, 3), (24, 60, 8, 3), (-45, 16, 6, 2), (44, 18, 7, 2), (6, 70, 9, 2)]
    for i in range(n):
        cel = Cel(96, 116)
        if i == 0:
            dome = np.maximum(np.where(np.arange(116)[:, None] <= ground + 3, ball(cel, x, ground - 7, 25), -9), deep(cel, curve((x - 45, ground + 1), (x, ground + 4), (x + 45, ground + 1)), [.8, 5, 7, 5, .8]))
            rays = np.max([deep(cel, curve((x, ground - 8), (x + 44 * np.sin(np.radians(a)), ground - 8 - (62 if a == 0 else 46) * np.cos(np.radians(a)))), [9, 4, .7]) for a in (-62, -34, 0, 30, 60)], 0)
            bands(cel, np.maximum(dome, rays), FIRE[1:], (0, 1, 2.4, 4.4))
            frames.append(clean(cel))
            continue
        go = ease(i / 5)
        for s in (-1, 1):  # the ring along the ground
            if i < 7:
                near, far = 16 + 22 * go, 22 + 24 * go
                rag(cel, curve((x + s * near, ground + 2), (x + s * (near + far) / 2, ground + 3), (x + s * far, ground - i * .8)), [4.6, 4, 2, .7], .2 + .12 * i, late=[('soil', 3), ('soil', 4)])
        blast(cel, x, ground - 11, i, puffs)
        thrown(cel, x, ground - 10, i, stones, ground, [('flame', 3), ('flame', 1), ('cinders', 2), ('cinders', 1), ('cinders', 1)])
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 14, 'glow': False, 'at': [48, 84], 'ground': 14}


def fire_land():
    """Where a coal or a burning arrow lands: a splash of fire, a flame that stands a moment, embers."""
    n, frames, x, ground = 9, [], 15.5, 27
    for i in range(n):
        cel, u = Cel(32, 32), i / n
        if i < 2:
            bands(cel, np.maximum(ball(cel, x, ground - 4, (6, 5)[i]), deep(cel, curve((x - 9 - 3 * i, ground), (x, ground + 1), (x + 9 + 3 * i, ground)), [.7, 2.4, 2.6, 2.4, .7])), FIRE[1:], (0, .9, 1.9, 3))
        for s, far, high, lasts in ((-1, 12, 9, 6), (1, 11, 11, 7)):
            rag(cel, curve((x + s * 2, ground - 2), (x + s * far * .7, ground - 1), (x + s * far, ground - high)), [2.6, 2.4, 1.6, .6], (i + .4) / lasts)
        if i > 0:
            stand = np.sin(np.pi * min(1, (i + 2) / (n + 1))) ** .7
            burn(cel, [(lick(x, ground, 15 * stand, 2.6, i / 8, .1), [3 * stand, 3.8 * stand, 2 * stand, .6])], FIRE[:4] if u < .6 else COOLING)
        thrown(cel, x, ground - 4, i, [(-9, 9, 6, 2), (8, 11, 7, 1), (4, 15, 8, 1)], ground, [FIRE[3], FIRE[2], FIRE[1], FIRE[0]])
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 16, 'glow': False, 'at': [16, 18], 'ground': 9}


def fire_crest():
    """A piece of a wall of fire: it stands side by side with its like, all one crest, white along the ground."""
    frames, x, ground = [], 15.5, 43
    # where each tongue stands, how high, how thick, its lag: the far ones first
    tongues = [(-7, 27, 4.6, .3), (7.5, 24, 4.4, .75), (0, 35, 6.4, 0), (-11, 15, 3.4, .55), (11, 17, 3.4, .1)]
    for i in range(8):
        t, cel = i / 8, Cel(32, 48)
        burn(cel, [(lick(x + dx, ground, high * (1 + wave(t, lag, .13)), 3.4, t, lag, wave(t, lag + .3, 2.4)), [thick * .9, thick, thick * .62, .6]) for dx, high, thick, lag in tongues], FIRE)
        cel.fill(deep(cel, curve((x - 13, ground), (x, ground + 1.5), (x + 13, ground)), [.8, 2.6, 3, 2.6, .8]) > 0, *FIRE[4])
        cel.fill((deep(cel, curve((x - 15, ground + 1), (x, ground + 3), (x + 15, ground + 1)), [.7, 1.6, 1.7, 1.6, .7]) > 0) & ~cel.a, *FIRE[2])
        u = (t + .3) % 1
        burn(cel, [(curve((x + 5 - 3 * u, 14 - 10 * u), (x + 4 - 4 * u, 9 - 10 * u)), [2 - 1.2 * u, .7])], COOLING[1:])
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 14, 'loop': True, 'glow': False, 'at': [16, 30], 'ground': 13}


def fire_crest_out():
    """The same piece when the wall has gone as far as it goes: it sinks into its own coals, a wisp of smoke over each."""
    n, frames, x, ground = 9, [], 15.5, 43
    tongues = [(-7, 27, 4.6, .3, 7), (7.5, 24, 4.4, .75, 6.4), (0, 33, 6.2, 0, 8.4), (-11, 15, 3.4, .55, 5), (11, 17, 3.4, .1, 5.6)]
    for i in range(n):
        cel = Cel(32, 48)
        for dx, high, thick, lag, lasts in tongues:
            k = 1 - (i + 1) / lasts
            if k > 0:
                t = i / 8
                burn(cel, [(lick(x + dx, ground, high * k ** .8, 3, t, lag, wave(t, lag, 2)), [thick * .9 * k ** .5, thick * k ** .5, thick * .6 * k ** .5, .6])], FIRE if k > .6 else FIRE[:4] if k > .35 else COOLING)
            u = (i - lasts * .55) / 4.6
            if 0 < u < 1 and thick > 4:
                bands(cel, deep(cel, lick(x + dx, ground - 7 - 16 * u, 11, 3, u, lag, 1), np.array([.7, 1.6, 1.5, .6]) * (1.1 - .6 * u)), SMOKE[1:], (0, .9))
        for k, (dx, lasts) in enumerate(((-12, 8), (-6, 9), (2, 9), (9, 8))):  # coals along the ground
            if 1 < i < lasts:
                px = round(x + dx)
                cel.rect(px, ground - k % 2, px + 2 - (i > 5), ground + 1 - k % 2, C(*(FIRE[2] if i < 5 else FIRE[1] if i < 7 else FIRE[0])))
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 14, 'glow': False, 'at': [16, 30], 'ground': 13}


def falling_shade():
    """The ground darkening under something about to land: the game lays it faint."""
    frames = []
    for i in range(6):
        cel, u = Cel(48, 20), (i + 1) / 6
        cel.fill(disc(cel, 23.5, 9.5, 4 + 18 * u, 1.6 + 7 * u), 'ink', 2)
        frames.append(cel)
    return {'frames': frames, 'fps': 16, 'glow': False, 'at': [24, 10]}


def leaning(cel, x, y, rows, key, lean):
    """A map whose rows slide `lean` px a row: an arrow that comes in at a slant, whole pixels."""
    for j, row in enumerate(rows):
        cel.map(x + round(lean * j), y + j, [row], key)


def shaft(burning):
    """An arrow coming down, the wind it leaves over it, or the fire."""
    frames, down = [], ARROW[::-1]
    for i in range(4):
        t, cel = i / 4, Cel(16, 44)
        if burning:
            tip = np.array([9.5, 36.])
            burn(cel, [
                (curve(tip, tip + (-5, -8), tip + (-3 + wave(t, .1), -18), tip + (-6 + wave(t, .3, 1.4), -27)), [3.4, 3, 1.8, .7]),
                (curve(tip, tip + (4, -8), tip + (1 + wave(t, .6), -19), tip + (-1 + wave(t, .8, 1.4), -33)), [3.4, 3, 1.8, .7]),
            ], FIRE[:4])
        else:
            for x, y, long in ((4, 4 + 5 * i, 9), (10, 13 - 3 * i, 7), (7, 0, 12 - 2 * i)):
                cel.line(x, y, x + 1, y + long, C('mist', 4))
        leaning(cel, 4, 20, down, WOOD, .14)
        if burning:
            burn(cel, [(curve((9.5, 37), (8 + wave(t, .2), 30), (8.5 + wave(t, .5, 1.6), 24)), [2.6, 2, .7])], FIRE[2:], (1, .7, .45), (1, .8, .6))
        frames.append(clean(cel) if burning else cel)
    return {'frames': frames, 'fps': 16, 'loop': True, 'glow': False, 'at': [10, 39], 'from': [-22, -150]}


def falling_arrow():
    return shaft(False)


def falling_fire_arrow():
    return shaft(True)


def arrow_stuck():
    """The arrow in the ground: it shivers, the dust it raised settles, then it crumbles from its feathers down."""
    n, frames, ground = 13, [], 27
    grain = noise(32, 24, 2, 5)
    for i in range(n):
        cel = Cel(24, 32)
        lean = (.36, .02, .28, .1, .2)[min(i, 4)]
        leaning(cel, 11 - round(lean * 16), ground - 16, ARROW[::-1][:17], WOOD, lean)
        if i > 7:  # what is left of it
            high = ground - 17 + 3.4 * (i - 7)
            cel.c = np.where(np.arange(32)[:, None] < high + 5 * grain - 2, -1, cel.c)
        cel.fill(disc(cel, 14, ground, 3.6, 1.2) & ~cel.a, 'soil', 1)
        if i < 5:
            for s, far in ((-1, 7), (1, 8)):
                u = i / 5
                bands(cel, ball(cel, 13.5 + s * (2 + far * ease(u)), ground - 1 - 3 * u, 2.9 * (1 - .75 * u)), [('soil', 3), ('soil', 4), ('soil', 5)], (0, .9, 1.9))
        frames.append(cel)
    return {'frames': frames, 'fps': 16, 'glow': False, 'at': [14, 24], 'ground': 3}


SPELLS = {f.__name__: f() for f in (meteor, fire_rock, meteor_burst, fire_land, fire_crest, fire_crest_out, falling_shade, falling_arrow, falling_fire_arrow, arrow_stuck)}
