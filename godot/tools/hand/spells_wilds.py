"""The ranger's own: the wind a bow lets loose, and what comes out of the trees when it is called.

The wind is seen by what it does: pale ribbons with a cold edge, what it carries, the dark it brings before it falls. The
wild is seen by what it leaves: prints in the grass, thorns, feathers, dust.
"""
import numpy as np
from kit import C, Cel, grow, move, noise, poly
from spells_blows import line, shard, stroke
from spells_fire import ARROW, S, WOOD, arc, ball, bands, clean, curve, deep, disc, ease, wave
from spells_earth import leaf, puff
from spells_great import leaning, thrown
from spells_wild import dyed, flying

TAU = 2 * np.pi
WIND = [('mist', 1), ('mist', 2), ('mist', 3), ('mist', 4), ('mist', 5)]
CALL = [('leaf', 2), ('jelly', 3), ('jelly', 4), ('jelly', 5)]


def limb(cel, pts, radii):
    """How deep each pixel lies in a limb through these points, as thick as `radii` says at each."""
    y, x = np.mgrid[0:cel.h, 0:cel.w]
    return np.full((cel.h, cel.w), -9.) if not len(pts) else (np.where(radii < .5, -9, radii) - np.hypot(x[..., None] - pts[:, 0], y[..., None] - pts[:, 1])).max(-1)


def drawn(cel, path, radii, start=0., reach=1.):
    """`deep`, for what is too long for its few steps."""
    at = np.linspace(start, reach, 220)
    return limb(cel, np.stack([np.interp(at, S, path[:, k]) for k in (0, 1)], 1), np.interp(np.linspace(0, 1, 220), np.linspace(0, 1, len(radii)), radii))


def coil(cel, x, foot, high, wide, turns, a0, start, reach, thick, tones=WIND, body=None, flat=.32):
    """A ribbon winding up round whoever stands at (x, foot): `wide` (at its foot, at its top), from `start` to `reach` of its
    way, behind them (hidden by `body`) and before."""
    if reach <= start:
        return
    s = np.linspace(start, reach, 150)
    a = TAU * turns * s + a0
    r = wide[0] + (wide[1] - wide[0]) * s
    pts = np.stack([x + r * np.cos(a), foot - high * s + flat * r * np.sin(a)], 1)
    k = (s - start) / (reach - start)
    radii = thick * np.sin(np.pi * np.clip(k * .92 + .06, 0, 1)) ** .7
    near = np.sin(a) > -.1
    for ahead in (False, True):
        part = Cel(cel.w, cel.h)
        bands(part, limb(part, pts[near == ahead], radii[near == ahead]), tones if ahead else tones[:-1], (0, .8, 1.5, 2.2, 2.9))
        keep = part.a if ahead or body is None else part.a & ~body
        cel.c = np.where(keep, part.c, cel.c)


def leaflet(cel, x, y, turn, tone=4):
    """A leaf the wind has: two or three pixels, the way it turns."""
    x, y = round(x), round(y)
    dx, dy = ((1, 0), (1, 1), (0, 1), (-1, 1))[int(turn * 4) % 4]
    cel.dot(x, y, C('leaf', tone))
    cel.dot(x + dx, y + dy, C('leaf', tone + 1))
    cel.dot(x - dx, y - dy, C('leaf', tone - 2))


# ---- the deadeye: the wind in the string ----
def split_arrow():
    """An arrow coming apart along its grain: the one that left, and those that will arrive."""
    rows = ['.....kk.....', '....kiik....', '....kijk....', '...kiijjk...', '...kikkjk...', '.k..kwsk..k.', 'kik.kwsk.kjk', 'kijkkwskkijk', 'kwk.kwsk.ksk', '.kwkkwskksk.', '..kwkwsksk..', '...kwwssk...',
            '....kwsk....', '....kwsk....', '....kwsk....', '...kfwsgk...', '...kfwsgk...', '...kfwsgk...', '...kfkkgk...', '...kk..kk...']
    return flying(rows, WOOD, [(1.5, 13, 11, WIND[2:4]), (13.5, 11, 12, WIND[2:4])])


def splinters():
    """It goes in as one and comes out as four: a crack of light, then the slivers on their way to the next."""
    n, frames, x, y = 8, [], 18, 17.5
    for i in range(n):
        cel, k = Cel(56, 36), i / (n - 1)
        if i < 3:
            star = np.max([deep(cel, arc(x, y, 0, far * (.75, 1, .6)[i], a, a), [(4.4, 3.4, 1.8)[i], (2, 1.6, 1)[i], .6]) for a, far in ((90, 26), (270, 12), (0, 13), (180, 13), (45, 9), (135, 9))], 0)
            bands(cel, star, WIND[1:] if i < 2 else WIND[1:4], (0, .8, 1.6, 2.5))
        for a, far in ((-40, 15), (-13, 24), (13, 24), (40, 15)):
            b, go = np.radians(a), 5 + far * ease(k)
            if 0 < i < 7:
                long = 12 * (1 - .55 * k)
                px, py = x + go * np.cos(b), y + go * np.sin(b)
                shard(cel, px - 5 * np.cos(b), py - 5 * np.sin(b), a, long, 1.4, [C('mist', 4), C('mist', 3), C('mist', 2)])
                shard(cel, px, py, a, long, 3.2 * (1 - .5 * k), [C('timber', 5), C('timber', 4), C('timber', 2)])
                cel.dot(round(px + long / 2 * np.cos(b)), round(py + long / 2 * np.sin(b)), C('iron', 5))
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 20, 'glow': False, 'at': [18, 18], 'way': 'turn'}


def wind_rises():
    """The wind gets up from the grass, winds round them to the hand that holds the bow, and stays there."""
    n, frames, x, ground = 12, [], 31.5, 60
    for i in range(n):
        cel = Cel(64, 72)
        body = disc(cel, x, ground - 14, 7, 16)
        head, foot = min(1, (i + 1.6) / 6.5), np.clip((i - 3.4) / 8, 0, 1)
        for a0, lag, wide, thick in ((0, 0, 27, 2.1), (2.1, .1, 25, 1.7), (4.2, .2, 23, 1.3)):
            coil(cel, x, ground - 1, 52, (wide, 7), 1.35, a0 - .34 * i, max(0, foot - lag * .5), max(0, head - lag), thick * (1 - .3 * foot), WIND[1:], body)
        for k, (lag, wide, at) in enumerate(((0, 25, .1), (1.4, 21, .45), (.6, 23, .75), (2.6, 16, .3), (2, 19, .6))):  # what it takes along
            u = (i - lag) / 8
            if 0 < u < 1:
                a = TAU * (at + 1.1 * u)
                leaflet(cel, x + wide * (1 - .5 * u) * np.cos(a), ground - 4 - 44 * u + 6 * np.sin(a), at + 1.6 * u, 4 if k % 2 else 5)
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 16, 'glow': False, 'at': [32, 46], 'ground': 14}


def wind_round():
    """It has not gone: two ribbons of it going round them, one at the knee, one at the shoulder."""
    n, frames, x, ground = 12, [], 23.5, 38
    for i in range(n):
        cel = Cel(48, 44)
        body = disc(cel, x, ground - 14, 7, 16)
        for high, r, a0, long, thick in ((3, 19, 0, 2.5, 1.7), (20, 14, 2.4, 2.1, 1.4)):
            a = np.linspace(0, long, 60) + a0 + TAU * i / n
            pts = np.stack([x + r * np.cos(a), ground - high + r * .3 * np.sin(a)], 1)
            radii = thick * np.sin(np.linspace(.12, np.pi * .96, 60)) ** .6
            near = np.sin(a) > -.1
            for ahead in (False, True):
                part = Cel(48, 44)
                bands(part, limb(part, pts[near == ahead], radii[near == ahead]), WIND[2:4] if ahead else WIND[1:3], (0, .8))
                cel.c = np.where(part.a & (ahead | ~body), part.c, cel.c)
        a = TAU * (i / n + .3)
        if np.sin(a) > 0:
            leaflet(cel, x + 17 * np.cos(a), ground - 10 + 5 * np.sin(a), i / 6)
        frames.append(cel)
    return {'frames': frames, 'fps': 13, 'loop': True, 'glow': False, 'at': [24, 24], 'ground': 14}


# ---- the tempest ----
def whirl(w, turn, tight=.028):
    """Where each pixel of a quarter lies about the corner it is drawn from: how far, and how far round a whirl that is the same
    in all four."""
    yy, xx = np.mgrid[0:w, 0:w]
    dx, dy = xx + .5 - w, yy + .5 - w
    r = np.hypot(dx, dy)
    return r, np.arctan2(dy, dx) + tight * r + turn


def tempest_dark():
    """The dark it brings, a quarter of it: arms of it sweep in over the ground, close, hold, then come apart."""
    n, frames, w = 11, [], 92
    for i in range(n):
        cel = Cel(w, w)
        r, a = whirl(w, .3 * i)
        arms = .5 + .5 * np.cos(4 * a) + .22 * np.cos(8 * a + 1.3)
        full = (.34, .62, .95, 2, 2, 2, 2, 1.1, .74, .44, .2)[i]
        near = (52, 26, 0, 0, 0, 0, 0, 0, 14, 34, 54)[i]
        edge = 84 + 5 * np.cos(4 * a + 1) + 2 * np.cos(12 * a)
        held = (arms < full) & (r < edge) & (r > near + 9 * np.cos(4 * a))
        cel.fill(held, 'ink', 2)
        cel.fill(held & (arms > full * .55) & (np.cos(4 * a - .06 * r) > .72) & (r > 20), 'slate', 1)
        frames.append(cel)
    return {'frames': frames, 'fps': 12, 'glow': False, 'at': [w, w], 'shade': True}


def gale():
    """The wind of it over everyone's heads: three long ribbons that open from whoever called it, and what they tear off."""
    n, frames, x, y = 10, [], 47.5, 47.5
    for i in range(n):
        cel, u = Cel(96, 96), i / (n - 1)
        for k in range(3):
            a = np.linspace(0, 2.5, 90) + TAU * k / 3 + 2.6 * ease(u)
            r = (8 + 38 * ease(u)) * np.linspace(.42, 1, 90)
            thick = (3.8 - 3 * u) * np.sin(np.linspace(.1, np.pi * .97, 90)) ** .7
            bands(cel, limb(cel, np.stack([x + r * np.cos(a), y + .82 * r * np.sin(a)], 1), thick), WIND[1:], (0, .8, 1.6, 2.4))
        for k in range(9):
            v = (i - (k % 3) * .7) / 8
            if 0 < v < 1:
                a, r = k * 2.4 + 3 * v, 10 + 36 * ease(v)
                leaflet(cel, x + r * np.cos(a), y + .82 * r * np.sin(a) - 6 * v, .3 * k + 2 * v, 4 + k % 2)
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 15, 'glow': False, 'at': [48, 52]}


GALED = {**WOOD, 'w': C('slate', 4), 's': C('slate', 2), 'f': C('mist', 5), 'g': C('mist', 2)}


def gale_arrow():
    """One of the tempest's: it comes in low and slanting, the cold air drawn out behind it."""
    frames = []
    for i in range(4):
        t, cel = i / 4, Cel(40, 72)
        for x, y, long in ((-4.5, 4 + 7 * i, 24), (5.5, 22 - 5 * i, 19), (0, 2 + 3 * i, 30)):
            top, foot = y, min(y + long, 52)
            bands(cel, deep(cel, curve((x + 6.5 + .42 * top, top), (x + 6.5 + .42 * foot, foot)), [.6, 1.1, 1.6]), WIND[2:4], (0, .8))
        leaning(cel, 20, 48, ARROW[::-1], GALED, .42)
        frames.append(cel)
    return {'frames': frames, 'fps': 16, 'loop': True, 'glow': False, 'at': [32, 67], 'from': [-63, -150]}


def gale_stuck():
    """It is in the ground to the feathers, the cold runs out from it, and the wind takes it back grain by grain."""
    n, frames, ground, grain = 11, [], 31, noise(36, 40, 2, 9)
    for i in range(n):
        cel, u = Cel(40, 36), i / (n - 1)
        for s in (-1, 1):  # the cold along the ground
            go = 13 * ease(u * 1.5)
            if i < 6:
                bands(cel, deep(cel, curve((28 + s * go * .4, ground), (28 + s * go * .8, ground + 1), (28 + s * go, ground - 2 * u)), [.6, 1.9 * (1 - u), .6]), WIND[1:4], (0, .8, 1.5))
        blown, one = np.clip((i - 4) / 6, 0, 1), Cel(40, 36)
        lean = (.5, .34, .46, .38, .42)[min(i, 4)]
        leaning(one, 26 - round(lean * 15), ground - 14, ARROW[::-1][:15], GALED, lean)
        for y, x in zip(*np.nonzero(one.a)):
            off = grain[y, x] * 1.1 - (ground - y) / 40  # from the feathers down
            if off > blown * 1.3 - .35 or blown == 0:
                cel.dot(x, y, one.c[y, x])
            elif off > blown * 1.3 - .62 and (x + y) % 2:
                cel.dot(x - round(9 * (blown * 1.3 - .35 - off) / .27), y - round(2 * blown), C('mist', 3))
        frames.append(cel)
    return {'frames': frames, 'fps': 15, 'glow': False, 'at': [28, 28], 'ground': 3}


def gale_hit():
    """Where one finds its foe: the shaft goes through, the cold bursts out of the ground on both sides and stands a moment as rime."""
    n, frames, x, ground = 9, [], 27.5, 44
    for i in range(n):
        cel, k = Cel(56, 52), i / (n - 1)
        if i < 3:
            bands(cel, deep(cel, curve((x - 15 + 5 * i, 2 + 9 * i), (x + 3, ground - 6)), [.8, (4.6, 3.4, 1.8)[i], (3, 2, 1)[i]]), WIND[1:], (0, .9, 1.8, 2.8))
        for j, (a, far, high) in enumerate(((-74, 21, 10), (-48, 17, 15), (-20, 10, 18), (14, 10, 16), (44, 17, 13), (72, 21, 9))):
            up = (.5, 1.15, 1, .95, .8, .6, .4, .2, 0)[i]
            b = np.radians(a)
            if up:
                foot = (x + far * .72 * np.sin(b), ground + 3 * np.cos(b) - 2)
                tip = (x + far * 1.25 * np.sin(b), ground - high * up)
                blade = deep(cel, curve(foot, tip), [2.8 * up ** .5, 1.9 * up ** .5, .6])
                bands(cel, blade, [('ice', 1), ('ice', 3), ('ice', 5)] if i < 5 else [('ice', 1), ('ice', 3)], (0, .8, 1.7))
        thrown(cel, x, ground - 12, i, [(-24, 16, 8, 2), (22, 20, 8, 2), (-13, 26, 9, 1), (14, 12, 7, 1)], ground, [('ice', 5), ('ice', 4), ('ice', 3), ('ice', 2)])
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 16, 'glow': False, 'at': [28, 30], 'ground': 14, 'strikes': 1}


# ---- the one arrow ----
def held_breath():
    """The beat before: every breath of air there is comes to the string."""
    n, frames, x, y = 7, [], 39.5, 39.5
    for i in range(n):
        cel, u = Cel(80, 80), (i + 1) / 5
        for k in range(8):
            a = 45 * k + 14 + 5 * i
            far, near = 39 * (1 - ease(u - .35)), 39 * (1 - ease(u))
            if far - near > 2 and near < 36:
                bands(cel, deep(cel, arc(x, y, near, far, a, a + 14), [.6, 1.9 - k % 2 * .6, .6]), WIND[1:], (0, .7, 1.4))
        if i in (4, 5):
            bands(cel, np.max([deep(cel, arc(x, y, 0, (15, 8)[i - 4] * (1 if a % 120 == 30 else .6), a, a), [2.6, 1.2, .5]) for a in range(30, 390, 60)], 0), WIND[1:], (0, .8, 1.5, 2.1))
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 18, 'glow': False, 'at': [40, 42], 'strikes': 4}


BLACK = [('jet', 0), ('jet', 1), ('jet', 3), ('hoar', 3), ('hoar', 5)]


def black_lance():
    """The whole wind behind one black arrow: a lance of it, the dark at its heart, the air torn white along both sides."""
    frames = []
    for i in range(4):
        t, cel = i / 4, Cel(24, 96)
        for s in (-1, 1):
            bands(cel, drawn(cel, curve((11.5, 5), (11.5 + s * 6, 26), (11.5 + s * (7 + wave(t, .2, 1.5)), 58), (11.5 + s * (3 + wave(t, .5, 2)), 92)), [.6, 1.9, 2.1, 1.2, .5]), WIND[1:], (0, .7, 1.4))
        for k in range(3):
            y = 36 + (17 * k + 14 * i) % 52
            cel.line(11 + (k - 1) * 9, y, 11 + (k - 1) * 9, y + 9, C('mist', 3))
        cel.fill(deep(cel, curve((11.5, 12), (11.5, 60)), [2.2, 1.6, .5]) > 0, 'jet', 1)
        cel.fill(poly(96, 24, [(11, 1), (12, 1), (16, 14), (12, 11), (11, 11), (7, 14)]), 'jet', 2)
        cel.fill(poly(96, 24, [(11, 1), (11, 10), (7, 14)]), 'hoar', 4)
        frames.append(cel)
    return {'frames': frames, 'fps': 18, 'loop': True, 'glow': False, 'at': [12, 12]}


def feather(cel, x, y, turn, ramp='jet', tones=(1, 2, 4)):
    """A feather as it falls: a blade with a pale quill."""
    b = np.radians(turn)
    d = np.array([np.sin(b), -np.cos(b)])
    side = np.array([-d[1], d[0]])
    path = curve(np.array([x, y]) - 5 * d, np.array([x, y]) + 1.6 * side, np.array([x, y]) + 5 * d)
    bands(cel, deep(cel, path, [.7, 1.9, 2.2, .7]), [(ramp, tones[0]), (ramp, tones[1])], (0, 1))
    cel.line(round(x - 5 * d[0]), round(y - 5 * d[1]), round(x + 2 * d[0]), round(y + 2 * d[1]), C(ramp, tones[2]))


def black_slit():
    """It has gone through and the air stays open where it went: a slit with the dark in it, that shuts. Three feathers come down."""
    n, frames, x, y, ground = 12, [], 39.5, 40, 58
    for i in range(n):
        cel = Cel(80, 72)
        opens = (.45, 1, .85, .66, .46, .28, .14, 0, 0, 0, 0, 0)[i]
        if opens:
            long = (34, 38, 37, 36, 34, 30, 24)[i]
            lens = curve((x - long, y + 7), (x, y), (x + long, y - 7))
            slit = deep(cel, lens, [.6, *(6.4 * opens * np.sin(np.linspace(.35, np.pi - .35, 7)) ** 1.5), .6])
            bands(cel, slit, WIND[2:], (0, .7))
            cel.fill(slit > 2.1, 'jet', 0)
        if i < 3:  # the blow itself: rays off the point struck
            star = np.max([deep(cel, arc(x, y, 3, far * (.8, 1, .7)[i], a, a), [(4, 3, 1.4)[i], (2, 1.4, .8)[i], .5]) for a, far in ((-8, 30), (30, 16), (150, 16), (172, 28), (208, 15), (330, 15))], 0)
            bands(cel, star, [('hoar', 3), ('hoar', 4), ('hoar', 5)], (0, .9, 1.8))
        for k, (dx, late, turn, lasts) in enumerate(((-15, 1, 40, 10), (12, 2, -50, 9.6), (-1, 3, 20, 8.6), (23, 3, 70, 7.6))):
            u = (i - late) / lasts
            if 0 <= u < 1:
                feather(cel, x + dx + 5 * np.sin(5 * u + k), y - 14 + 6 * k * .4 + (ground - y + 10) * u, turn + 50 * np.sin(5 * u + k))
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 14, 'glow': False, 'at': [40, 42], 'way': 'turn'}


# ---- the arrow that has flown since the first bow ----
def age_lance():
    """An arrow of light as long as a tree, and the air it opens standing away on both sides."""
    frames = []
    for i in range(4):
        t, cel, x = i / 4, Cel(72, 144), 35.5
        for s in (-1, 1):  # the air it opens
            for a, b, thick in ((0, .55, 3), (.5, 1, 2)):
                path = curve((x + s * 3, 6), (x + s * (25 + wave(t, 0, 1.5)), 30), (x + s * (33 + wave(t, .3, 1.5)), 128))
                bands(cel, drawn(cel, path, [.8 if a else 2, thick, thick, .7], a, b), WIND[1:], (0, .8, 1.6, 2.3))
            for k, dx in enumerate((12, 20)):
                y = 52 + (40 * k + 21 * i) % 66
                cel.fill(deep(cel, curve((x + s * dx, y), (x + s * (dx + 1), y + 22)), [.6, 1.3, .6]) > 0, 'mist', 4)
            for k in range(3):  # its feathers
                y = 100 + 9 * k + (i + k) % 2
                bands(cel, deep(cel, curve((x + s, y), (x + s * 10, y + 7), (x + s * 11, y + 17)), [2, 2.4, .7]), [('jelly', 3), ('jelly', 4)], (0, .9))
        bands(cel, deep(cel, curve((x, 12), (x, 74)), [3.6, 3.2, 2.8]), [('jelly', 3), ('jelly', 4), ('jelly', 5), ('mist', 5)], (0, .9, 1.7, 2.4))
        bands(cel, drawn(cel, curve((x, 72), (x, 138)), [2.8, 2.4, .7]), [('jelly', 3), ('jelly', 4), ('jelly', 5)], (0, .9, 1.7))
        head = poly(144, 72, [(35, 1), (36, 1), (45, 27), (38, 21), (33, 21), (26, 27)])
        cel.fill(grow(head), 'jelly', 3)
        cel.fill(head, 'jelly', 5)
        cel.fill(poly(144, 72, [(35, 3), (35, 19), (29, 24)]), 'mist', 5)
        frames.append(cel)
    return {'frames': frames, 'fps': 18, 'loop': True, 'glow': True, 'at': [36, 26]}


def wake():
    """A piece of the air it has thrown aside: a tall curl of it that rolls over the grass."""
    n, frames, x, ground = 5, [], 19.5, 44
    for i in range(n):
        t, cel = i / n, Cel(40, 52)
        for lag, high, by, thick, dx in ((0, 38, 8, 3.1, -4), (.35, 31, 7, 2.4, 5), (.7, 22, 6, 1.9, 0)):
            top = (x + dx + by + wave(t, lag, 2.4), ground - high + wave(t, lag + .25, 2))
            path = curve((x + dx - 9, ground), (x + dx - 5 + wave(t, lag, 2), ground - high * .7), (top[0] - 4, top[1] - 7), top, (top[0] + 1, top[1] + 9), (top[0] - 7, top[1] + 8))
            bands(cel, deep(cel, path, [.7, thick, thick, thick * .7, .6]), WIND[1:], (0, .8, 1.6, 2.4))
        for k in range(4):
            u = (t + k / 4) % 1
            leaflet(cel, x - 14 + 28 * u, ground - 3 - 15 * np.sin(np.pi * u) - 3 * k, u * 2 + k * .3, 4 + k % 2)
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 14, 'loop': True, 'glow': False, 'at': [20, 32], 'ground': 13, 'way': 'side'}


def wake_out():
    """It has gone as far as it goes: the curl lies down in the grass, and what it carried settles."""
    n, frames, x, ground = 9, [], 19.5, 44
    for i in range(n):
        cel, u = Cel(40, 52), (i + 1) / n
        for lag, high, thick, dx in ((0, 34, 2.8, -4), (.25, 26, 2.1, 5)):
            k = min(1, u + lag * u)
            if k < .96:
                path = curve((x + dx - 9 + 8 * k, ground), (x + dx - 4 + 8 * k, ground - high * (1 - k)), (x + dx + 8 + 6 * k, ground - high * (1 - k) - 5 * (1 - k)), (x + dx + 11, ground - 2 - 12 * (1 - k)))
                bands(cel, deep(cel, path, [.6, thick * (1 - .6 * k), thick * (1 - .6 * k), .6]), WIND[1:4], (0, .8, 1.6))
        for k in range(5):
            v = u * 1.1 - .04 * k
            if v < .95:
                leaflet(cel, x - 15 + 7 * k + 4 * np.sin(6 * v + k), ground - 20 * (1 - v) * (1 - .1 * k), v + .2 * k, 4 + k % 2)
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 14, 'glow': False, 'at': [20, 32], 'ground': 13, 'way': 'side'}


# ---- the call ----
PAW = ['..a.a..', 'a.a.a.a', 'a.....a', '..aaa..', '.aaaaa.', '.aa.aa.']
BEAR = ['..a..a..a..', '..a..a..a..', 'a.........a', 'a.aa.aa.aa.a', '..aa.aa.aa..', 'aa.........a', 'aa.aaaaa.aa.', '..aaaaaaa...', '.aaaaaaaaa..', '.aaaaaaaaa..', '..aaa.aaa...']


def pressed(rows):
    """A print's mask, turned to point right: the way it goes."""
    wide = max(map(len, rows))
    return np.rot90(np.array([[c == 'a' for c in r.ljust(wide, '.')] for r in rows]), -1)


def track(w, h, rows, spots, n, stays_, halo):
    """Prints that come up in the grass one after another towards the right end, each alight as it lands, then trodden dark."""
    frames, one = [], pressed(rows)
    for i in range(n):
        cel = Cel(w, h)
        for k, (px, py, when) in enumerate(spots):
            age = i - when
            if age < 0 or age > stays_:
                continue
            mark = np.zeros((h, w), bool)
            mark[py:py + one.shape[0], px:px + one.shape[1]] = one
            left = stays_ - age
            if left == 0:
                mark &= np.indices(mark.shape).sum(0) % 2 == 0
            if age < 2:
                cel.fill(grow(grow(mark)) if halo and age == 0 else grow(mark), 'jelly', 2 if age else 3)
                cel.fill(mark, 'jelly', 5 if age == 0 else 4)
            else:
                cel.fill(mark, 'jelly', 3 if age < 4 else 1)
        frames.append(cel)
    return frames


def wolf_prints():
    """A wolf that nobody sees yet: its prints come through the grass, straight to the one who called."""
    spots = [(3 + 11 * k, 5 + 9 * (k % 2) + (k % 3 == 1), k) for k in range(7)]
    return {'frames': track(96, 26, PAW, spots, 10, 5, False), 'fps': 13, 'glow': False, 'at': [95, 13]}


def bear_prints():
    """The same, and each one shakes the dust off the grass."""
    spots = [(2, 3, 1), (32, 20, 3), (62, 4, 5)]
    frames = track(96, 40, BEAR, spots, 10, 4, True)
    for i, cel in enumerate(frames):
        for k, (px, py, when) in enumerate(spots):
            u = (i - when) / 4
            if 0 < u < 1:
                ringed(cel, px + 6, py + 6, 8 + 8 * ease(u), 1.5 * (1 - u) + .5, [('soil', 3), ('soil', 5)], k + u, .7, .9, 3)
    return {'frames': frames, 'fps': 11, 'glow': False, 'at': [95, 20]}


def ringed(cel, x, y, r, thick, tones, turn=0., squash=.42, broken=.78, parts=4):
    """A ring lying on the ground, broken into arcs that taper."""
    for k in range(parts):
        a = np.linspace(0, TAU / parts * broken, 60) + TAU * k / parts + turn
        bands(cel, limb(cel, np.stack([x + r * np.cos(a), y + squash * r * np.sin(a)], 1), thick * np.sin(np.linspace(.1, np.pi * .95, 60)) ** .6), tones, (0, .8, 1.5, 2.2))


def horn_call():
    """The call goes out over the grass in rings, green as breath in the cold, and curls up from where it was blown."""
    n, frames, x, y = 10, [], 47.5, 48
    for i in range(n):
        cel = Cel(96, 72)
        for lag, far in ((0, 45), (1.8, 36), (3.6, 26)):
            u = (i - lag + 1) / 7
            if 0 < u < 1:
                ringed(cel, x, y, 13 + (far - 13) * ease(u), 2.3 * (1 - u) + .6, CALL, .3 * i + lag, .42, .88, 3)
        for s, lag, high in ((1, 0, 34), (-1, 1.5, 28), (1, 3, 22)):
            u = (i - lag) / 7
            if 0 < u < 1:
                path = curve((x + s * 7, y - 12), (x + s * 16, y - 14 - high * .4), (x + s * (4 + 8 * u), y - 12 - high * .8), (x + s * (13 + 4 * u), y - 12 - high))
                bands(cel, deep(cel, path, [.6, 2.4 * (1 - .5 * u), 2 * (1 - .6 * u), .6], max(0, 1.5 * u - .6), min(1, 1.7 * u)), CALL, (0, .7, 1.4, 2))
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 14, 'glow': True, 'at': [48, 34], 'ground': 14}


STARS = [(12, 30), (25, 22), (38, 24), (51, 31), (55, 46), (77, 47), (81, 31)]  # the Bear's seven, handle to bowl
JOINS = [(0, 1), (1, 2), (2, 3), (3, 4), (4, 5), (5, 6), (6, 3)]


def bear_stars():
    """Its seven stars come out over the one who calls, are joined, and come down on the grass all at once."""
    n, frames, x, ground = 10, [], 47.5, 78
    for i in range(n):
        cel = Cel(96, 96)
        lit = (i + 1) * 2.2
        fall = np.clip((i - 4) / 2, 0, 1) ** 1.6
        if i < 7:
            at = [(sx + (x - sx) * fall * .8, sy + (ground - 6 - sy) * fall) for sx, sy in STARS]
            if i < 5:
                for a, b in JOINS:
                    if max(a, b) < lit:
                        bands(cel, deep(cel, curve(at[a], at[b]), [1, 1]), [('hoar', 2 if i < 3 else 3)], (0,))
            for k, (sx, sy) in enumerate(at):
                if k < lit:
                    big = 1 if k + 2.2 < lit else 1.5
                    if fall > 0:
                        bands(cel, deep(cel, curve((sx + (STARS[k][0] - sx) * .5, sy - 26 * fall), (sx, sy)), [.6, 1.2, 2]), [('gilt', 2), ('gilt', 3), ('gilt', 4)], (0, .7, 1.4))
                    bands(cel, np.max([deep(cel, arc(sx, sy, 0, 6.6 * big if a % 180 == 0 else 5 * big, a, a), [2.3 * big, 1, .5]) for a in (0, 90, 180, 270)], 0), [('gilt', 3), ('gilt', 4)], (0, .9))
            cel.outline(C('slate', 0))
        if i >= 6:
            u = (i - 6) / 4
            ringed(cel, x, ground, 10 + 34 * ease(u + .15), 4 * (1 - u), [('gilt', 1), ('gilt', 2), ('gilt', 3), ('gilt', 4)], .4 * i, .4, .84, 5)
            for k in range(6):
                a = TAU * k / 6 + .3
                puff(cel, x + (12 + 28 * ease(u)) * np.cos(a), ground - 2 + (5 + 10 * ease(u)) * np.sin(a) - 4 * u, (4 + k % 3) * (1 - u) ** .8, 'soil', (2, 3, 5))
        if i == 6:
            bands(cel, np.max([deep(cel, arc(x, ground - 4, 0, far, a, a), [5, 2.4, .6]) for a, far in ((0, 46), (90, 38), (270, 38), (45, 18), (315, 18))], 0), [('gilt', 2), ('gilt', 3), ('gilt', 4)], (0, 1, 2.2))
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 11, 'glow': False, 'at': [48, 64], 'ground': 14, 'strikes': 6}


# ---- what bites from below ----
CANE = [('wine', 0), ('wine', 1), ('wine', 2), ('wine', 3)]


def cane(cel, path, thick, start, reach, tones=CANE, leaves=True, thorn=3):
    """A bramble's cane as far as it has grown: thorns that point back the way it came, a leaf or two."""
    if reach - start < .04:
        return
    bands(cel, deep(cel, path, [thick, thick * .9, thick * .7, .6], start, reach), tones, (0, .8, 1.5, 2.2))
    for k, s in enumerate(np.arange(.12, .95, .16)):
        if start < s < reach - .03:
            i = int(s * (len(path) - 1))
            d = path[min(i + 3, len(path) - 1)] - path[max(i - 3, 0)]
            d = d / (np.hypot(*d) + 1e-6)
            side = np.array([-d[1], d[0]]) * (1 if k % 2 else -1)
            foot = path[i] + side * thick * .6
            bands(cel, deep(cel, curve(foot, foot + side * thorn - d * 1.5), [1.1, .5]), [tones[-1]], (0,))
            if leaves and k % 3 == 1:
                spot = path[i] - side * (thick + 1.2)
                cel.fill(disc(cel, spot[0], spot[1], 2.4, 1.6), 'leaf', 3)
                cel.dot(round(spot[0] - 1), round(spot[1] - 1), C('leaf', 5))


def bramble_seed():
    """What is thrown: a knot of dark thorn, turning over."""
    frames = []
    for i in range(4):
        cel = Cel(16, 20)
        for k in range(7):
            a = 360 * k / 7 + 26 * i
            bands(cel, deep(cel, arc(7.5, 7, 2, 6.8 - k % 2 * 1.4, a, a + 14), [1.6, .5]), [('wine', 0)], (0,))
        bands(cel, ball(cel, 7.5, 7, 4.2), [('wine', 0), ('wine', 1)], (0, 1))
        cel.fill(deep(cel, arc(7.5, 7, 2.4, 2.4, 60 * i, 60 * i + 170), [.8, 1, .5]) > 0, 'wine', 2)
        cel.fill(disc(cel, 5.5, 4.8, 1.2), 'wine', 3)
        cel.line(4, 14 + i % 2, 4, 17, C('moss', 3))
        cel.line(11, 13, 11, 16 - i % 2, C('moss', 3))
        frames.append(cel)
    return {'frames': frames, 'fps': 16, 'loop': True, 'glow': False, 'at': [8, 8]}


def brambles():
    """The ground lets go: canes leap up all round, bend in, and shut on whoever stood there; they hold, then wither."""
    n, frames, x, ground = 13, [], 31.5, 54
    canes = [(-19, -25, 33, 8, 2.3), (19, 25, 31, -9, 2.3), (-11, -21, 41, 12, 1.9), (12, 20, 38, -11, 1.9), (-4, -24, 19, 11, 1.7)]
    for i in range(n):
        cel = Cel(64, 64)
        grown = (.28, .72, 1, 1, 1, 1, 1, 1, 1, .8, .55, .3, .12)[i]
        shut = (0, .2, .7, 1.12, 1, 1, 1.06, 1, 1, .9, .7, .5, .3)[i]
        tones = CANE if i < 8 else [('wine', 0), ('soil', 1), ('soil', 2), ('soil', 3)]
        for k, (foot, out, high, tip, thick) in enumerate(canes):
            path = curve((x + foot, ground), (x + out, ground - high * .75), (x + out * (1 - .7 * shut), ground - high * 1.06), (x + out * .3 * (1 - shut) + tip, ground - high * .5))
            cane(cel, path, thick * (1 if i < 9 else 1 - .14 * (i - 8)), 0, max(0, grown - .06 * (k % 3) * (i < 2)), tones, i < 8)
        for k in range(7):  # the earth it broke
            u = i / 5
            if u < 1:
                a = TAU * k / 7
                bands(cel, ball(cel, x + (10 + 16 * ease(u)) * np.cos(a), ground - 1 + 4 * np.sin(a) - 9 * u * (1 - u) * 2, 2.8 * (1 - u)), [('soil', 1), ('soil', 3)], (0, 1.2))
        if 8 < i < 12:  # leaves let go
            for k in range(4):
                leaflet(cel, x - 18 + 12 * k + 3 * np.sin(i + k), ground - 26 + 7 * (i - 9) + 3 * k, .25 * (i + k), 3)
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 14, 'glow': False, 'at': [32, 40], 'ground': 14, 'strikes': 2}


def runners():
    """A quarter of the ground it takes: runners that go out through the grass from the middle, thorn by thorn."""
    n, frames, w = 12, [], 40
    for i in range(n):
        cel = Cel(w, w)
        out = min(1, (i + 1.5) / 4)
        gone = np.clip((i - 7) / 5, 0, 1)
        for k, (a, far, bend) in enumerate(((8, 36, 9), (38, 31, -7), (68, 37, 8))):
            b, c = np.radians(a), np.radians(a + bend * 2.4)
            path = curve((w - 1, w - 1), (w - 1 - far * .55 * np.cos(c), w - 1 - far * .55 * np.sin(c)), (w - 1 - far * np.cos(b), w - 1 - far * np.sin(b)))
            cane(cel, path, 1.7 - gone, .12 + .8 * gone, out, [('leaf', 0), ('wine', 1), ('wine', 2)], i < 9, 2.4)
        frames.append(cel)
    return {'frames': frames, 'fps': 13, 'glow': False, 'at': [w, w]}


# ---- the falcon ----
def local(cel, x, y, turn):
    """Every pixel as someone sees it who flies through (x, y) that way: how far ahead, how far to their left."""
    yy, xx = np.mgrid[0:cel.h, 0:cel.w]
    b = np.radians(turn)
    return (xx - x) * np.sin(b) - (yy - y) * np.cos(b), -(xx - x) * np.cos(b) - (yy - y) * np.sin(b)


def falcon():
    """It has shut its wings and falls on them: slate on the back, bars on the breast, the air screaming past."""
    frames, turn, x, y = [], 149, 40, 66
    for i in range(4):
        t, cel = i / 4, Cel(56, 84)
        b = np.radians(turn)
        ahead, off = np.array([np.sin(b), -np.cos(b)]), np.array([-np.cos(b), -np.sin(b)])
        for s, long, lag in ((9, 44, 0), (-8, 38, .4), (4, 56, .7), (-3, 50, .2)):
            foot = np.array([x, y]) + off * s - ahead * (2 + abs(s))
            bands(cel, deep(cel, curve(foot, foot - ahead * (long * .5) + off * s * .3, foot - ahead * (long + 8 * np.sin(TAU * (t + lag)))), [1.7, 1.2, .5]), WIND[2:], (0, .8))
        u, v = local(cel, x, y, turn)
        wing = np.where((u > -21) & (u < 7), 6.4 * np.clip((u + 21) / 20, 0, 1) ** .7 * np.clip((8 - u) / 5, 0, 1) ** .5, -1)
        cel.fill(np.abs(v) < wing + 1, 'jet', 0)
        cel.fill(np.abs(v) < wing, 'slate', 1)
        cel.fill((np.abs(v) < wing) & (v > 1.2), 'slate', 3)
        cel.fill((np.abs(v) < wing * .5) & (u > -12), 'slate', 2)
        cel.fill((np.abs(v) < wing) & (u < -9) & (np.floor(u / 2.4) % 2 == 0), 'slate', 0)
        tail = (u < -17) & (u > -27) & (np.abs(v) < 2.2)
        cel.fill(tail, 'slate', 2)
        cel.fill(tail & (np.floor(u / 2) % 2 == 0), 'jet', 1)
        head = np.hypot(u - 8, v) < 4
        cel.fill(np.hypot(u - 8, v) < 5, 'jet', 0)
        cel.fill(head, 'slate', 1)
        cel.fill(head & (v > .6), 'slate', 2)
        cel.fill(head & (u < 8) & (np.abs(v) > 1.8), 'ivory', 4)
        cel.fill((u > 11) & (u < 14.4) & (np.abs(v) < 1.3), 'gilt', 3)
        frames.append(cel)
    return {'frames': frames, 'fps': 18, 'loop': True, 'glow': False, 'at': [44, 74], 'from': [-120, -200]}


def soaring(cel, x, y, flap, k):
    """The falcon with its wings open, seen from under and behind as it climbs; `flap` from down (-1) to up (1), `k` its size."""
    def at(px, py):
        return x + px * k, y + py * k
    for s in (-1, 1):
        wrist, tip = (s * 10, -3 - 6 * flap), (s * 21, 2 - 12 * flap)
        whole = [at(s * 1.5, -3), at(*wrist), at(*tip), at(s * 14, 2 - 5 * flap), at(s * 7, 4 - 2 * flap), at(s * 1.5, 4)]
        mask = poly(cel.h, cel.w, whole)
        cel.fill(grow(mask), 'jet', 0)
        cel.fill(mask, 'slate', 3 if s < 0 else 2)
        under = poly(cel.h, cel.w, [at(s * 2, 0), at(s * 9, -flap * 4), at(s * 13, 1 - 5 * flap), at(s * 7, 3 - 2 * flap), at(s * 2, 3)])
        cel.fill(under, 'ivory', 3 if s < 0 else 2)
        yy, xx = np.mgrid[0:cel.h, 0:cel.w]
        cel.fill(under & ((xx + yy) % 3 == 0), 'slate', 2)
    cel.fill(disc(cel, x, y + 1 * k, 3.4 * k, 6 * k), 'jet', 0)
    cel.fill(disc(cel, x, y + 1 * k, 2.4 * k, 5 * k), 'ivory', 3)
    cel.fill(poly(cel.h, cel.w, [at(-2, 5), at(2, 5), at(3.4, 12), at(-3.4, 12)]), 'slate', 1)
    cel.fill(disc(cel, x + .8 * k, y - 5.5 * k, 2.6 * k, 2.4 * k), 'slate', 1)


def falcon_strike():
    """It strikes: the wind it brought bursts flat over the ground. Then the wings open and it climbs away, and the feathers come down."""
    n, frames, x, y, ground = 10, [], 39.5, 62, 74
    for i in range(n):
        cel, u = Cel(96, 96), i / (n - 1)
        if i < 7:
            v = (i + 1) / 7
            ringed(cel, x + 2, ground, 8 + 29 * ease(v), 4.4 * (1 - v) + .4, WIND[1:], .25 * i, .36, .86, 5)
        if i < 3:
            star = np.max([deep(cel, arc(x, y, 0, far * (.8, 1, .6)[i], a, a), [(7, 5, 2)[i], (3, 2, 1)[i], .6]) for a, far in ((-31, 46), (20, 24), (62, 34), (100, 26), (150, 20), (215, 22), (262, 32), (298, 24))], 0)
            bands(cel, star, WIND[1:], (0, 1, 2.2, 3.4))
        for k, (dx, high, late, lasts) in enumerate(((-24, 20, 0, 9), (17, 26, 0, 8.4), (-11, 32, 1, 8), (6, 16, 1, 7), (27, 12, 0, 7))):
            v = (i - late) / lasts
            if 0 < v < 1:
                feather(cel, x + dx * ease(v * 1.6) + 3 * np.sin(7 * v + k), y - high * np.sin(np.pi * min(1, v * 1.25 + .1)) + 14 * v, 60 * k + 160 * v, 'slate', (1, 2, 4))
        if i > 1:
            v = (i - 2) / 8
            size = 1 - .72 * v
            if v < 1:
                soaring(cel, x + 4 + 40 * v ** .9, y - 8 - 44 * v, np.cos(2.1 * (i - 2)) * .9, size)
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 13, 'glow': False, 'at': [40, 64], 'ground': 12, 'way': 'side'}


# ---- the stampede ----
DUST = [('soil', 2), ('soil', 3), ('soil', 4), ('soil', 5)]


def limbs(cel, *parts):
    """How deep each pixel lies in a body made of these: (its points, how thick at each)."""
    return np.max([deep(cel, curve(*pts), radii) for pts, radii in parts], 0)


def gallop(t, x, y, long, ramp):
    """Four legs that throw the ground behind them, the far pair darker."""
    for lag, dx, dark in ((.14, 1.5, 0), (0, 0, 1)):
        for hip, turn in ((-10, .5), (9, 0)):
            a = 1.05 * np.cos(TAU * (t + turn + lag))
            fold = .5 + .5 * np.sin(TAU * (t + turn + lag))
            knee = (x + hip + dx + long * .55 * np.sin(a), y + long * .52 * np.cos(a * .8))
            yield [(x + hip + dx, y), knee, (knee[0] + long * .5 * np.sin(a - 1.1 * fold), knee[1] + long * .5 * np.cos(a - .9 * fold))], [2.6, 1.7, 1], (ramp, dark)


def running(kind, ramp):
    """A shape in the dust, at a gallop: a dark body the light catches along the back, nothing of the legs below the cloud."""
    n, frames, x, ground = 6, [], 27, 45
    for i in range(n):
        t, cel = i / n, Cel(60, 52)
        up = 2.4 * np.sin(TAU * t + .6)
        y = ground - 17 - up
        for path, radii, tone in gallop(t, x, y + 3, 15, ramp):
            cel.fill(deep(cel, curve(*path), radii) > 0, *tone)
        nod = 1.6 * np.sin(TAU * t + 2)
        if kind == 'stag':
            body = limbs(cel, ([(x - 13, y - 1), (x, y + 1), (x + 11, y - 2)], [4.6, 5, 5.4]), ([(x + 10, y - 3), (x + 15, y - 8), (x + 17, y - 15 + nod)], [4.6, 3, 2.4]), ([(x + 16, y - 16 + nod), (x + 25, y - 12 + nod)], [2.9, 1.3]), ([(x - 16, y - 4), (x - 19, y - 6)], [1.5, .8]))
            horn = limbs(cel, *[([(x + 15 + dx, y - 18 + nod), (x + 5 + dx, y - 20 + nod), (x + 7 + dx * 1.6, y - 29 + nod)], [1.2, 1.1, .7]) for dx in (0, 4)], *[([(x + a, y - b + nod), (x + a + 4.5, y - b - 6 + nod)], [.9, .6]) for a, b in ((8, 20.5), (12, 20), (7, 24))])
            tip = ('ivory', 2)
        elif kind == 'aurochs':
            body = limbs(cel, ([(x - 14, y - 1), (x - 2, y), (x + 9, y - 3)], [5.6, 6.4, 8.2]), ([(x + 8, y - 4), (x + 16, y - 1 + nod), (x + 22, y + 4 + nod)], [6.6, 4.6, 2.6]), ([(x - 18, y - 3), (x - 24, y - 7 - nod)], [1.2, .8]))
            horn = limbs(cel, *[([(x + 17 + dx, y - 4 + nod), (x + 25 + dx, y - 5 + nod), (x + 25 + dx, y - 14 + nod)], [1.9, 1.6, .6]) for dx in (0, -3)])
            tip = ('ivory', 3)
        else:
            y += 3
            body = limbs(cel, ([(x - 12, y - 1), (x, y - 2), (x + 8, y - 2)], [5.4, 6.4, 7.4]), ([(x + 8, y - 1), (x + 16, y + 1 + nod), (x + 23, y + 5 + nod)], [6, 3.8, 1.8]), *[([(x - 6 + 4 * k, y - 7 - (k in (2, 3))), (x - 9 + 4 * k, y - 11 - (k in (2, 3)))], [1.6, .6]) for k in range(5)])
            horn = limbs(cel, ([(x + 19, y + 5 + nod), (x + 23, y + 4 + nod), (x + 23, y - 1 + nod)], [1.1, 1, .6]))
            tip = ('ivory', 4)
        whole = body > 0
        cel.fill(whole, ramp, 1)
        cel.fill(whole & (body > 1.6) & (np.indices(whole.shape)[0] < y + 1), ramp, 2)
        cel.fill(whole & ~move(whole, 1, 2), ramp, 3)
        cel.fill(horn > 0, *tip)
        cel.outline(C(ramp, 0))
        for k in range(7):  # the cloud they run in
            u = (t + k / 7) % 1
            puff(cel, x + 18 - 40 * u + 2 * (k % 2), ground - 1 - 7 * u * (k % 3) / 2, 2.2 + 4.2 * np.sin(np.pi * u) ** .8, 'soil', (2, 3, 5) if k % 2 else (1, 3, 4))
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 15, 'loop': True, 'glow': False, 'at': [30, 32], 'ground': 13, 'way': 'side'}


def dust_out():
    """They are past: the cloud rolls on a little, opens, and lies down."""
    n, frames, x, ground = 10, [], 27.5, 40
    for i in range(n):
        cel, u = Cel(56, 46), (i + 1) / n
        for k, (dx, high, r, lag) in enumerate(((-12, 3, 7, 0), (-2, 9, 9, .05), (9, 4, 7.6, .1), (3, 2, 6, .2), (-7, 13, 5.4, .02), (14, 11, 5, .12))):
            v = np.clip((u - lag) / (1 - lag), 0, 1)
            size = r * (.7 + .8 * ease(v * 2.5)) * (1 - v) ** .7
            if size > .8:
                puff(cel, x + dx * (1 + .5 * ease(v)) + 5 * ease(v), min(ground - high - 7 * v, ground + 3 - size), size, 'soil', (2, 3, 4) if k % 2 else (2, 4, 5))
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 13, 'glow': False, 'at': [28, 27], 'ground': 13, 'way': 'side'}


HOOF = ['.aa.aa.', 'aaa.aaa', 'aaa.aaa', 'aa...aa']


def trampled():
    """Gone over: the ground jumps, the dust stands up on both sides, and hooves are left in the grass."""
    n, frames, x, ground, mark = 12, [], 31.5, 50, pressed(HOOF)
    for i in range(n):
        cel, u = Cel(64, 60), i / (n - 1)
        for k, (px, py) in enumerate(((8, 48), (20, 43), (30, 50), (43, 44), (52, 50))):
            if k < 2.4 * (i + 1) and i < 11 - k % 3:
                for dy, row in enumerate(mark):
                    for dx, on in enumerate(row):
                        if on and not (i > 8 and (dx + dy) % 2):
                            cel.dot(px + dx, py + dy, C('soil', 1 if i < 8 else 2))
        if i < 4:
            star = np.max([deep(cel, arc(x, ground - 12, 0, far * (.7, 1, .8, .5)[i], a, a), [(5.4, 4.4, 2.4, 1.2)[i], (2.4, 2, 1, .7)[i], .6]) for a, far in ((-74, 26), (-38, 20), (0, 24), (38, 20), (74, 26))], 0)
            bands(cel, star, [('soil', 4), ('soil', 5), ('ivory', 4)], (0, 1.1, 2.4))
        for s in (-1, 1):
            for k, (far, high, r) in enumerate(((20, 10, 6.4), (13, 20, 5.4), (25, 3, 5))):
                v = min(1, u * (1.05 + .12 * k))
                size = r * (.6 + .7 * ease(v * 3)) * (1 - v) ** .75
                if size > .8:
                    puff(cel, x + s * (4 + far * ease(v * 1.4)), ground - 1 - high * np.sin(np.pi * min(1, .15 + v)), size, 'soil', (2, 3, 5) if k % 2 else (2, 4, 5))
        thrown(cel, x, ground - 6, i, [(-27, 22, 8, 3), (25, 27, 9, 2), (-14, 31, 9, 2), (15, 19, 7, 3), (3, 34, 10, 2)], ground, [('soil', 4), ('soil', 3), ('soil', 2), ('soil', 1)])
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 15, 'glow': False, 'at': [32, 36], 'ground': 14, 'strikes': 1}


def ground_shakes():
    """The beat before: it is heard through the feet. The grass jumps in rings, and the dust with it."""
    n, frames, x, y = 8, [], 47.5, 30
    for i in range(n):
        cel = Cel(96, 60)
        for lag, far in ((0, 44), (2, 34)):
            u = (i - lag + 1) / 6
            if 0 < u < 1:
                ringed(cel, x, y, 12 + (far - 12) * u, 2.4 * (1 - u) + .7, DUST, .5 * lag + .15 * i, .5, .62, 7)
                for k in range(9):
                    a = TAU * k / 9 + lag
                    r = 9 + (far - 9) * u
                    cel.rect(round(x + r * np.cos(a)), round(y + .5 * r * np.sin(a) - 8 * np.sin(np.pi * u)), round(x + r * np.cos(a)) + 1, round(y + .5 * r * np.sin(a) - 8 * np.sin(np.pi * u)) + 1, C('soil', 2 + k % 3))
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 16, 'glow': False, 'at': [48, 16], 'ground': 14, 'strikes': 3}


# ---- what a ranger carries for the road ----
def dressing():
    """Linen goes round them from the knee up and is pulled tight; what was folded in it comes up green."""
    n, frames, x, ground = 13, [], 23.5, 48
    linen = [('ivory', 1), ('ivory', 2), ('ivory', 3), ('ivory', 4)]
    for i in range(n):
        cel = Cel(48, 56)
        body = disc(cel, x, ground - 14, 7, 16)
        head, foot = min(1, (i + 1) / 6), np.clip((i - 6) / 4, 0, 1)
        tight = 1 - .42 * ease((i - 4) / 3)
        coil(cel, x, ground - 5, 20, (18 * tight, 16 * tight), 2.2, -.5, foot, head, 2.3, linen, body, .3)
        for k in range(8):
            u = (i - 4.2 - .5 * (k % 4)) / 6.4
            if 0 < u < 1:
                a = 2.4 * k
                leaf(cel, x + (9 + 5 * u) * np.cos(a), ground - 8 - 3 * k % 11 - 26 * u + 3 * np.sin(a), a + 4 * u, u < .2 or u > .75, u < .5)
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 14, 'glow': False, 'at': [24, 34], 'ground': 14}


def sprigs():
    """While it does its work: two leaves going round them, slowly."""
    n, frames, x, ground = 14, [], 19.5, 34
    for i in range(n):
        cel = Cel(40, 40)
        body = disc(cel, x, ground - 13, 7, 15)
        for k in range(2):
            a = TAU * (i / n + k / 2)
            part = Cel(40, 40)
            leaf(part, x + 14 * np.cos(a), ground - 10 - 6 * k + 5 * np.sin(a) + np.sin(2 * a), a + np.pi / 2, False, np.sin(a) > 0)
            cel.c = np.where(part.a & ((np.sin(a) > 0) | ~body), part.c, cel.c)
        frames.append(cel)
    return {'frames': frames, 'fps': 9, 'loop': True, 'glow': False, 'at': [20, 20], 'ground': 14}


stag, aurochs, boar = (lambda: running('stag', 'umber')), (lambda: running('aurochs', 'cocoa')), (lambda: running('boar', 'soil'))
SPELLS = {f.__name__: f() for f in (split_arrow, splinters, wind_rises, wind_round, tempest_dark, gale, gale_arrow, gale_stuck, gale_hit, held_breath, black_lance, black_slit, age_lance, wake, wake_out, wolf_prints, bear_prints, horn_call, bear_stars, bramble_seed, brambles, runners, falcon, falcon_strike, dust_out, trampled, ground_shakes, dressing, sprigs)}
SPELLS |= {'stag': stag(), 'aurochs': aurochs(), 'boar': boar()}
