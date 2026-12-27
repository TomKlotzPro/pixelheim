"""Water on a fire: a pail's worth flung at it, how it breaks there, the steam that comes of it, and the ground it leaves wet
(CampsLayer.douse; spells.py says how a family is written). The steam and the drops go off downwind, to the right.
"""
import math
import numpy as np
from kit import C, Cel, move
from spells_earth import field, key


def clean(cel):
    """No lone pixel."""
    alone = cel.a & ~(move(cel.a, 1, 0) | move(cel.a, -1, 0) | move(cel.a, 0, 1) | move(cel.a, 0, -1))
    cel.c[alone] = -1
    return cel


def strand(cel, pts, thick):
    """A tongue of water along `pts`, `thick` at its head (the first) and drawn out behind: dark under, a bright back."""
    x, y = field(cel)
    n = len(pts)
    for grown, up, tone in ((.7, 0, 1), (0, 0, 2), (-.45, -.4, 3), (-1, -.55, 4)):
        for i, (px, py) in enumerate(pts):
            r = thick * (1 - .85 * i / n) + grown
            if r > .45 and not (tone == 4 and i > n * .4):
                cel.fill(np.hypot(x - px, y - py - up * thick) < r, 'ice', tone)


def flung(where, spread):
    """A pail's worth in the air: `where(u, k)` the way it goes, u 0 to 1, k -1 to 1 across it. It leaves in one sheet, torn
    into tongues of their own pace, and all of it is down by the last frame."""
    frames = []
    for i in range(7):
        cel, t = Cel(48, 48), (i + .8) / 7
        for n, (k, ahead, long, thick) in enumerate(((-1.1, -.16, .24, 1.3), (.85, -.05, .34, 1.7), (-.35, .06, .5, 2.4), (.45, -.13, .3, 2), (-.7, -.03, .3, 1.6), (.05, .02, .4, 2.6))):
            head = t * 1.3 + ahead - .06
            pts = [where(u, k * spread) for u in head - np.linspace(0, 1, 26) * long * min(1, t * 2.4) if .02 < u < .98]
            if pts:
                strand(cel, pts, thick)
        for n in range(8):  # what flies loose of it
            u = t * 1.2 - .02 - .06 * (n % 5)
            if .1 < u < 1:
                x, y = where(u, spread * 1.5 * math.sin(n * 2.4 + .6))
                cel.rect(round(x), round(y - 1.5 * (n % 3)), round(x) + (n % 3 == 0), round(y - 1.5 * (n % 3)) + (n % 3 != 0), C('ice', 4 if n % 2 else 3))
        frames.append(clean(cel))
    return frames


def water_side():
    """To the right, up out of the hands and down on what burns."""
    return {'frames': flung(lambda u, k: (8 + 33 * u, 21 - 30 * u + 34 * u * u + k * (.8 + 5 * u)), 1), 'fps': 20, 'loop': False, 'glow': False, 'at': [8, 24], 'way': 'side'}


def water_away():
    """Away from us, up the picture, opening as it goes."""
    return {'frames': flung(lambda u, k: (24 + k * (2 + 14 * u), 38 - 24 * u - 10 * math.sin(math.pi * u) + 3 * abs(k) * u), 1), 'fps': 20, 'loop': False, 'glow': False, 'at': [24, 44]}


SHOTS = [  # the splash's tongues: which way, how far out, how high, how thick
    (-1, 21, 7, 1.7), (-.8, 17, 13, 1.9), (-.45, 11, 18, 2.2), (-.15, 4, 14, 2.4), (.2, 6, 20, 2.2), (.5, 13, 15, 2.2), (.75, 18, 16, 1.8), (1, 22, 9, 1.6)]


def splash():
    """Where it breaks: low and broad, a tongue here and there higher, falling apart in drops, froth left where it struck."""
    frames = []
    for i in range(7):
        cel, t = Cel(48, 40), (i + .5) / 7
        x, y = field(cel)
        foam = key(t, (0, .45), (.25, 1), (.6, .8), (1, .2))
        d = np.hypot((x - 24) / (21 * foam), (y - 32) / (4.6 * foam)) + .13 * np.sin(x * 1.1 + i) + .1 * np.sin(x * .43 + i * 2)
        cel.fill(d < 1, 'ice', 2)
        cel.fill((d < .8) & (y < 33), 'ice', 4)
        if t > .3:
            cel.c[(d > key(t, (.3, 1), (1, .2))) | (np.sin(x * .9 + i) + np.sin(y * 1.7 + x * .3) > 1.9 - t * 1.7)] = -1
        for n, (side, far, high, thick) in enumerate(SHOTS):
            head = t * 1.35 - .05 * (n % 3)
            pts = [(24 + side * 3 + far * u * (1 if side > 0 else -1), 31 - high * 4 * u * (1 - u) * .95 + 2 * u) for u in head - np.linspace(0, 1, 16) * key(t, (0, .1), (.3, .42), (.6, .2), (1, .07)) if .03 < u < 1]
            if pts:
                strand(cel, [(min(max(px, 2), 45), max(py, 2)) for px, py in pts], thick * key(t, (0, 1.25), (.5, 1), (1, .5)))
        for n in range(12):
            a = -1.3 + n * .236
            px, py = 24 + 19 * math.sin(a) * (.3 + .8 * t), 30 - (30 + 8 * math.sin(n * 3.1)) * t * math.cos(a) * 1.7 + 46 * t * t
            if 1 < px < 45 and 1 < py < 37:
                cel.rect(round(px), round(py), round(px) + (n % 3 == 0), round(py) + 1, C('ice', 4 if n % 2 else 3))
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 15, 'loop': False, 'glow': False, 'at': [24, 28]}


PUFFS = [  # born at, where, how big, how far it leans off downwind
    (0, 23, 40, 8, 1), (0, 14, 42, 6, -2), (.02, 33, 41, 7, 5), (.07, 19, 36, 7.5, 2), (.12, 29, 36, 8, 6), (.17, 11, 40, 4.5, 1),
    (.2, 24, 38, 7, 6), (.27, 35, 40, 5, 6), (.3, 18, 40, 6, 6), (.4, 27, 40, 5.5, 8), (.5, 21, 41, 4.5, 8)]


def steam():
    """It bursts up white, rolls over itself, and thins from below as it climbs away downwind."""
    frames = []
    for i in range(16):
        cel, t = Cel(48, 48), (i + 1) / 17
        x, y = field(cel)
        # nothing round about it: its rim is pushed in and out, and that climbs with it
        push = 1.5 * np.sin(x * .55 + 2 * np.sin((y + 30 * t) * .23)) * np.sin((y + 30 * t) * .5 + x * .12) + .7 * np.sin(x * 1.3 + 4 * t) * np.sin((y + 34 * t) * 1.1)
        deep = np.full(x.shape, -9.)
        lit = np.full(x.shape, -9.)
        for born, bx, by, r, lean in PUFFS:
            a = (t - born) / .58
            if 0 <= a < 1:
                size = r * key(a, (0, .5), (.15, 1), (.5, 1.02), (.8, .7), (1, .2))
                px, py = bx + lean * a * 1.3, by - 30 * a ** .7
                px = min(max(px, size + 2.6), 45.4 - size)
                here = size - np.hypot((x - px) * .94, (y - py) * 1.08) + push
                deep = np.maximum(deep, here)
                lit = np.where(here > 0, np.maximum(lit, -((x - px) * .5 + (y - py) * .85) / size + push * .22), lit)
        thin = key(t, (0, 0), (.45, 0), (1, 5.5))
        whole = (deep > thin) & (y > 1) & (y < 46) & (x > 1) & (x < 47)
        dim = 0 if t < .5 else 1 if t < .75 else 2
        for mark, tone in ((-9, 2), (-.42, 3), (.1, 4), (.62, 5)):
            cel.fill(whole & (lit > mark), 'mist', max(1, tone - dim))
        frames.append(clean(clean(cel)))
    return {'frames': frames, 'fps': 12, 'loop': False, 'glow': False, 'at': [24, 36]}


def wet():
    """The floor a pail left wet, seen from above: dark, uneven, a shine that
    goes along it, and in two places the fire next door."""
    frames = []
    for i in range(8):
        cel = Cel(48, 24)
        x, y = field(cel)
        a = np.arctan2((y - 12) * 2, x - 23)
        edge = 1 + .15 * np.sin(a * 2 + .6) + .11 * np.sin(a * 5 + 2.2) + .07 * np.sin(a * 9 + 1)
        d = np.hypot((x - 23) / 18, (y - 12) / 8) / edge
        cel.fill((d < 1) | (np.hypot((x - 43) / 3, (y - 15) / 1.6) < 1) | (np.hypot((x - 6) / 2.6, (y - 17) / 1.4) < 1), 'timber', 0)
        for n, (px, py, w) in enumerate(((16, 8, 5), (27, 7, 7), (20, 12, 8), (33, 13, 5), (13, 15, 4), (26, 17, 5))):
            glint = math.sin(2 * math.pi * (i / 8 + n * .23))
            if glint > -.35:
                cel.fill((np.abs(y - py - .5) < .6) & (np.abs(x - px - 1.5 * glint) < w * (.35 + .3 * glint)) & (d < .85), *(('flame', 2 if glint > .4 else 0) if n in (1, 4) else ('mist', 4 if glint > .5 else 2 if glint > .1 else 1)))
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 4, 'loop': True, 'glow': False, 'at': [24, 12]}


SPELLS = {f.__name__: f() for f in (water_side, water_away, splash, steam, wet)}
