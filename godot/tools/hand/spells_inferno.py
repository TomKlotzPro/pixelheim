"""The mage's own fire, past the first sparks: what is left where a sky has fallen, a day that opens round whoever calls it, a
hearth, a cloak, a bird. And the raw magic they learn before any of it (spells.py says how a family is written).

Ember at the edge, white at the heart. What burns round the hero leaves their body clear: they are looked at the whole while.
"""
import math
import numpy as np
from kit import C, Cel
from spells_fire import ARCANE, COOLING, FIRE, LIGHT, SMOKE, ball, bands, burn, clean, curve, deep, disc, ease, lick, wave
from spells_great import EARTH, rag

TURN = 2 * math.pi


def cracks(cel, x, y, rx, turn, glow, arms, width=1.5):
    """Lines of heat in burnt ground, out from its middle; `glow` 1 is white, 0 gone out."""
    tone = FIRE[4] if glow > .86 else FIRE[3] if glow > .66 else FIRE[2] if glow > .46 else FIRE[1] if glow > .26 else FIRE[0]
    for k in range(arms):
        a = turn + TURN * k / arms + .23 * math.sin(k * 2.7)
        far = rx * (.96 if k % 2 == 0 else .66)
        bend = a + (.34 if k % 3 else -.3)
        way = curve((x + rx * .16 * math.cos(a), y + rx * .08 * math.sin(a)), (x + far * .55 * math.cos(bend), y + far * .275 * math.sin(bend)), (x + far * math.cos(a), y + far * .5 * math.sin(a)))
        cel.fill(deep(cel, way, [width * (.6 + .6 * glow), width * .8, .6]) > 0, *tone)


def burnt(wide, high, rx, arms, hot):
    """Ground that something of the sky has struck, two seconds of it: a black bowl, its cracks going from white to nothing, the
    rim still burning at first."""
    frames, x, y, n = [], (wide - 1) / 2, high * .56, min(12, 1024 // wide)
    for i in range(n):
        cel, u = Cel(wide, high), i / n
        shut = max(0, (u - .72) / .28)
        r = rx * (min(1, .7 + .3 * i)) * (1 - .5 * shut)
        ragged = Cel(wide, high)
        for k in range(9):  # an edge no compass drew
            a = TURN * k / 9 + .3
            ragged.fill(disc(ragged, x + r * .3 * math.cos(a), y + r * .15 * math.sin(a), r * (.66 + .07 * (k % 3)), r * (.33 + .035 * (k % 3))), *EARTH[1])
        cel.c = ragged.c
        cel.fill(disc(cel, x, y + .6, r * .7, r * .33), *EARTH[0])
        if hot and i < 4:
            cel.fill(disc(cel, x, y, r * (.5 - .1 * i), r * (.25 - .05 * i)), *FIRE[3 - i // 2])
        cracks(cel, x, y, r, .4, 1 - u * 1.05, arms)
        if u < .8:
            for k in range(7):  # what still burns on its rim
                a = TURN * k / 7 + .1
                tall = (8.5 - 1.2 * (k % 3)) * (1 - u / .8) ** .6
                if tall > 2:
                    burn(cel, [(lick(x + r * .84 * math.cos(a), y + r * .42 * math.sin(a), tall, 1.4, i / 5, k * .31), np.array([1.5, 1.9, 1.1, .6]) * min(1, tall / 6))], FIRE[:4] if u < .45 else COOLING[:3])
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 6, 'glow': False, 'at': [wide // 2, round(y)]}


def crater():
    return burnt(80, 46, 36, 7, True)


def sunscar():
    """Where the day opened."""
    return burnt(96, 52, 45, 11, True)


def sun_crest():
    """A piece of the ring the day throws out: a wave of fire that leans the way it runs, white at its foot, its top torn off."""
    frames, x, ground = [], 19.5, 45
    tongues = [(-12, 21, 4.6, .3), (12, 22, 4.6, .75), (-5.6, 33, 6.4, .1), (6, 30, 6, .55), (0, 41, 7.6, 0)]
    for i in range(6):
        t, cel = i / 6, Cel(40, 52)
        burn(cel, [(lick(x + dx, ground, high * (1 + wave(t, lag, .12)), 3.6, t, lag, wave(t, lag + .3, 2.6)), [thick, thick * 1.05, thick * .62, .6]) for dx, high, thick, lag in tongues], FIRE, (1, .8, .62, .46, .3), (1, .84, .68, .54, .42))
        bands(cel, deep(cel, curve((x - 18, ground + 1), (x, ground + 4), (x + 18, ground + 1)), [.8, 4, 4.8, 4, .8]), FIRE[2:], (0, .9, 1.9))
        for k, dx in enumerate((-9, 3, 11)):
            u = (t + k * .37) % 1
            burn(cel, [(curve((x + dx, 16 - 12 * u), (x + dx + 2 * wave(u, k * .3), 10 - 12 * u)), [2.2 - 1.4 * u, .7])], COOLING[1:] if u < .5 else COOLING[:2])
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 16, 'loop': True, 'glow': False, 'at': [20, 32], 'ground': 13}


def sun_crest_out():
    """Where it stops, a ring of it burns on for a breath, then falls into its coals."""
    n, frames, x, ground = 14, [], 19.5, 45
    tongues = [(-11, 17, 4.2, .3, 11), (11.6, 18, 4.2, .75, 10), (-4, 27, 5.8, .1, 13), (5.6, 23, 5.2, .55, 12)]
    for i in range(n):
        cel = Cel(40, 52)
        for dx, high, thick, lag, lasts in tongues:
            k = min(1, 1.5 * (1 - (i + 1) / lasts))
            if k > 0:
                burn(cel, [(lick(x + dx, ground, high * (1.3 if i == 0 else 1) * k ** .7, 3, i / 7, lag, wave(i / 7, lag, 2)), np.array([thick * .95, thick, thick * .6, .6]) * max(k ** .5, .3))], FIRE if k > .85 else FIRE[:4] if k > .5 else COOLING)
            u = (i - lasts * .74) / 4.4
            if 0 < u < 1:
                bands(cel, deep(cel, lick(x + dx, ground - 8 - 18 * u, 12, 3, u, lag, 1), np.array([.7, 1.8, 1.6, .6]) * (1.1 - .6 * u)), SMOKE[1:], (0, .9))
        for k, (dx, lasts) in enumerate(((-15, 11), (-8, 14), (0, 13), (7, 14), (14, 12))):
            if 1 < i < lasts:
                px = round(x + dx)
                cel.rect(px, ground - k % 2, px + 2 - (i > 9), ground + 1 - k % 2, C(*(FIRE[3] if i < 6 else FIRE[2] if i < 9 else FIRE[1] if i < 11 else FIRE[0])))
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 12, 'glow': False, 'at': [20, 32], 'ground': 13}


def hearthfire():
    """A ring of low flames comes up round whoever calls it, as round a hearth, and goes up past them as embers, warm and slow."""
    n, frames, x, ground = 15, [], 27.5, 50
    ring = [(TURN * k / 10 + .16, (k * 7) % 10 / 10) for k in range(10)]
    for i in range(n):
        cel = Cel(56, 64)
        up = min(1, (i + 1) / 4) * min(1, (n - 1 - i) / 6)
        for a, lag in sorted(ring, key=lambda one: math.sin(one[0])):
            px, py = x + 19 * math.cos(a), ground - 1 + 7.4 * math.sin(a)
            tall = (15 if math.sin(a) < .3 else 9) * up * (1 + wave(i / 6, lag, .16))
            if tall > 2:
                burn(cel, [(lick(px, py, tall, 1.8, i / 7, lag), np.array([2.2, 2.9, 1.7, .6]) * min(1, .4 + .6 * up))], FIRE if i < 9 else FIRE[:4] if i < 12 else COOLING)
        for k in range(12):  # what goes up
            u = (i - 1.5 - (k % 5) * .7) / 9
            if 0 < u < 1:
                a = k * 2.4
                px, py = x + (17 - 6 * u) * math.cos(a) + wave(u, k * .2, 2), ground - 4 - 42 * ease(u) + 5 * math.sin(a)
                cel.rect(round(px), round(py), round(px) + (u < .7), round(py) + (u < .55), C(*(FIRE[4] if u < .25 else FIRE[3] if u < .5 else FIRE[2] if u < .75 else FIRE[1])))
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 14, 'glow': False, 'at': [28, 36], 'ground': 14}


def hearth_glow():
    """While it warms them: small flames that walk round their feet, an ember now and then."""
    n, frames, x, ground = 12, [], 21.5, 38
    for i in range(n):
        cel, t = Cel(44, 48), i / n
        for k in range(4):
            a = TURN * (k + t) / 4
            tall = 6.6 + 1.6 * math.sin(TURN * (3 * t + k * .3)) + (1.6 if math.sin(a) < 0 else 0)
            burn(cel, [(lick(x + 15 * math.cos(a), ground + 5 * math.sin(a), tall, 1.2, 2 * t, k * .27), [1.4, 1.9, 1.1, .6])], FIRE[:4])
        for k, (dx, lag) in enumerate(((-13, 0), (12, .3), (-9, .55), (15, .8))):
            u = (t + lag) % 1
            px, py = x + dx * (1 - .25 * u) + wave(u, lag, 1.6), ground - 5 - 28 * u
            cel.rect(round(px), round(py), round(px) + (u < .5), round(py), C(*(FIRE[3] if u < .4 else FIRE[2] if u < .7 else FIRE[1])))
        frames.append(cel)
    return {'frames': frames, 'fps': 11, 'loop': True, 'glow': False, 'at': [22, 24], 'ground': 14}


def flame_cloak():
    """Fire worn on the shoulders: it streams up behind them and off their hem, and leaves their face and hands alone."""
    n, frames, x, foot = 8, [], 23.5, 49
    # from the hem up each side to over the shoulder: where it starts, how it bows, where it ends, how thick, its lag
    sides = [(8, 0, 14, 12, 14, 27, 3, 0), (11, 2, 17, 9, 19, 17, 2.6, .4), (6, -1, 11, 20, 8, 38, 2.6, .7), (13, 0, 16, 4, 20, 8, 2.1, .2)]
    for i in range(n):
        t, cel = i / n, Cel(48, 60)
        for s in (-1, 1):
            burn(cel, [(curve((x + s * a, foot - b), (x + s * (c + wave(t, lag, 1.2)), foot - d), (x + s * (e + wave(t, lag + .3, 2.2)), foot - f - wave(t, lag + (.5 if s > 0 else 0), 2.6))), [thick * .7, thick, thick * .6, .6]) for a, b, c, d, e, f, thick, lag in sides], FIRE[:4], (1, .7, .46, .26), (1, .8, .62, .44))
        cel.c = np.where(disc(cel, x, foot - 14, 8.4, 17.5) & (np.arange(60)[:, None] < foot - 1), -1, cel.c)
        for k, (dx, lag) in enumerate(((-14, .1), (9, .35), (16, .6), (-6, .85))):
            u = (t + lag) % 1
            burn(cel, [(curve((x + dx, 20 - 13 * u), (x + dx + 1.4 * wave(u, lag), 16 - 13 * u)), [1.7 - u, .6])], COOLING[1:] if u < .5 else COOLING[:2])
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 13, 'loop': True, 'glow': False, 'at': [24, 34], 'ground': 14}


def phoenix():
    """Out of the ashes round them a bird of fire stands up at their back, opens its wings over them, and goes up as feathers."""
    n, frames, x, ground = 10, [], 47.5, 98
    for i in range(n):
        cel = Cel(96, 112)
        if i == 0:
            bands(cel, deep(cel, curve((x - 20, ground), (x, ground + 5), (x + 20, ground)), [.8, 3, 4, 3, .8]), FIRE[1:], (0, 1, 2, 3))
            for k in range(6):
                a = TURN * k / 6
                burn(cel, [(lick(x + 18 * math.cos(a), ground + 6 * math.sin(a), 12, 2, .2 * k, 0), [2, 2.6, 1.6, .6])], FIRE)
            frames.append(clean(cel))
            continue
        rise, spread, gone = ease(min(1, i / 4)), ease(min(1, (i - 1) / 3)), max(0, (i - 6) / 4)
        cy = ground - 26 - 34 * rise - 6 * gone  # its breast
        beat = (0, -.5, .1, .35, .1, -.12, -.02, .1, .2, .3)[i]
        tones = FIRE if i < 6 else FIRE[:4] if i < 8 else COOLING
        body = Cel(96, 112)
        limbs = []
        for s in (-1, 1):
            for k in range(8):  # its feathers, the longest at the wing's tip
                a = math.radians(24 + 13.5 * k) + beat * (.4 + .07 * k)
                long = (15 + 29 * math.sin(math.pi * (k + 1.2) / 9.4)) * (.4 + .6 * spread) * (1 - .35 * gone)
                root = (x + s * (4 + 11 * spread * min(1, (8 - k) / 5)), cy - 2 - 7 * spread * (1 - abs(k - 4) / 7))
                tip = (min(max(root[0] + s * long * math.sin(a), 2.5), 92.5), root[1] - long * math.cos(a))
                mid = ((root[0] * .5 + tip[0] * .5) + s * 2, (root[1] * .5 + tip[1] * .5) - 6 * spread)
                limbs.append((curve(root, mid, tip), np.array([3.8, 4, 3, .7]) * (1 - .45 * gone), min(.7, gone * .8)))
        for k, dx in enumerate((-9, 9, 0)):  # its tail, down behind whoever it stands for
            limbs.append((curve((x, cy + 8), (x + dx * 1.2, cy + 20), (x + dx * 1.9 + wave(i / 5, k * .3, 2), min(ground - 2, cy + 40))), np.array([4, 3.6, 2.4, .7]) * (1 - .5 * gone), min(.7, gone * .8)))
        burn(body, limbs, tones, (1, .72, .48, .28, .14), (1, .88, .74, .58, .4))
        neck = curve((x, cy + 8), (x - 1, cy - 6), (x + 1.5, cy - 15), (x + 5, cy - 17))
        burn(body, [(neck, np.array([6.6, 5.4, 3.4, 3]) * (1 - .5 * gone)), (curve((x + 5, cy - 17), (x + 9, cy - 16.4), (x + 12, cy - 13.4)), np.array([2.2, 1.4, .6]) * (1 - .4 * gone)),
                    (curve((x + 3, cy - 18), (x - 2, cy - 24), (x - 7, cy - 25)), np.array([1.5, 1.3, .6]) * (1 - .4 * gone))], tones, (1, .78, .58, .4, .22), (1, 1, 1, 1, 1))
        cel.put(body, 0, 0)
        if i < 6:  # the ashes it stands in
            k = 1 - i / 6
            for j in range(7):
                a = TURN * j / 7 + .3
                burn(cel, [(lick(x + 21 * math.cos(a), ground + 6 * math.sin(a), 15 * k ** .5, 2.2, i / 5, j * .21), np.array([2, 2.6, 1.5, .6]) * k ** .4)], FIRE[:4])
        if i > 4:
            for j in range(14):  # feathers, let go
                u = (i - 4.6 - (j % 4) * .4) / 5
                if 0 < u < 1:
                    px, py = x + ((j * 29) % 81 - 40) * (.8 + .25 * u), cy - 10 + ((j * 17) % 41 - 20) + 26 * u * u - 14 * u
                    burn(cel, [(curve((px, py), (px + 2, py + 2 * (-1) ** j), (px + 5, py + 1)), np.array([1.3, 1.6, .6]) * (1.1 - .5 * u))], COOLING[1:] if u < .5 else COOLING[:2])
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 11, 'glow': False, 'at': [48, 84], 'ground': 14}


# Raw magic: violet, thin and exact. No smoke, no flame.

def soothe():
    """Two threads of light drawn up round whoever calls them, one from each side, closing over the hurt."""
    n, frames, x, ground = 13, [], 19.5, 46
    for i in range(n):
        cel = Cel(40, 56)
        head, tail = min(1, (i + 1.4) / 7), np.clip((i - 3.4) / 9, 0, 1)
        for turned in (0, math.pi):
            s = np.linspace(tail, head, 48)
            a = TURN * 1.3 * s + turned
            way = np.stack([x + (14 - 5 * s) * np.cos(a), ground - 2 - 38 * s + 3.4 * np.sin(a)], 1)
            near = np.sin(a) > -.1
            if head <= tail + .03:
                continue
            for ahead in (False, True):
                part = np.full((56, 40), -9.)
                yy, xx = np.mgrid[0:56, 0:40]
                for j in np.nonzero(near == ahead)[0]:
                    part = np.maximum(part, (.8 + 1.6 * (j / 47) ** .6) * (1 - .35 * tail) - np.hypot(xx - way[j, 0], yy - way[j, 1]))
                if not ahead:
                    part = np.where(disc(cel, x, ground - 14, 7.5, 16), -9, part)
                bands(cel, part, ARCANE[1:] if ahead else ARCANE[:3], (0, .7, 1.4, 2))
        for k in range(8):
            u = (i - 2 - (k % 4) * .9) / 6
            if 0 < u < 1:
                px, py = round(x + (6 + (k * 5) % 10) * (1 if k % 2 else -1)), round(ground - 8 - 30 * u - (k * 3) % 7)
                cel.rect(px, py, px, py + (1 if u < .6 else 0), C(*ARCANE[4 if u < .35 else 3 if u < .7 else 2]))
        frames.append(cel)
    return {'frames': frames, 'fps': 15, 'glow': False, 'at': [20, 32], 'ground': 14}


def hoops(cel, x, y, t, wide, bright):
    """Two thin hoops leaning across each other round a body, a bead running along each: the half behind is hidden by it."""
    for k, tilt in enumerate((.42, -.42)):
        a = np.linspace(0, TURN, 160)
        px, py = wide * np.cos(a), wide * .34 * np.sin(a)
        gx, gy = x + px * math.cos(tilt) - py * math.sin(tilt), y + px * math.sin(tilt) + py * math.cos(tilt)
        lead = (a / TURN - t - k * .5) % 1  # how far behind its bead
        for j in range(160):
            if math.sin(a[j]) < 0 and abs(gx[j] - x) < 7.5:
                continue
            tone = 4 if lead[j] > .93 else 3 if lead[j] > .74 else 2 if lead[j] > .4 else 1
            cel.dot(round(gx[j]), round(gy[j]), C(*ARCANE[min(4, tone + bright)]))
        b = TURN * (t + k * .5)
        if not (math.sin(b) < 0 and abs(wide * math.cos(b)) < 7.5):
            bx, by = wide * math.cos(b), wide * .34 * math.sin(b)
            bx, by = x + bx * math.cos(tilt) - by * math.sin(tilt), y + bx * math.sin(tilt) + by * math.cos(tilt)
            cel.fill(ball(cel, bx, by, 2.3) > 0, *ARCANE[3])
            cel.fill(ball(cel, bx, by, 1.4) > 0, *ARCANE[4])


def arcane_ward():
    frames, n = [], 16
    for i in range(n):
        cel = Cel(48, 48)
        hoops(cel, 23.5, 23.5, i / n, 19, 0)
        frames.append(cel)
    return {'frames': frames, 'fps': 14, 'loop': True, 'glow': False, 'at': [24, 24]}


def ward_on():
    """It is put up: the hoops come in from wide of them, bright, and close to their size."""
    frames, n = [], 9
    for i in range(n):
        cel = Cel(72, 60)
        if i < 7:
            hoops(cel, 35.5, 29.5, .5 + i / 16, (33, 27, 23, 20.5, 19, 19, 19)[i], (3, 2, 2, 1, 1, 0, 0)[i])
        for k in range(8):
            u = (i - 2) / 6
            if 0 < u < 1:
                a = TURN * k / 8 + .2
                bx, by = 35.5 + (20 + 12 * u) * math.cos(a), 29.5 + (13 + 10 * u) * math.sin(a)
                cel.rect(round(bx), round(by), round(bx) + (u < .5), round(by), C(*ARCANE[4 if u < .4 else 3 if u < .7 else 2]))
        frames.append(cel)
    return {'frames': frames, 'fps': 16, 'glow': False, 'at': [36, 30]}


SPELLS = {f.__name__: f() for f in (crater, sunscar, sun_crest, sun_crest_out, hearthfire, hearth_glow, flame_cloak, phoenix, soothe, arcane_ward, ward_on)}
