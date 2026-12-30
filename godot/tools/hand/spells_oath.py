"""The paladin's oath: the great blade whose guard is a pair of scales, the swords of heaven, the panes and the rampart of
light that stand round whoever swore, the mosaic under their feet, the morning they bring.

Gold and ivory, a cold blue on the side away from the light. A sword that hangs point down wears its guard as wings or as a
balance, never as a bar: no cross stands anywhere.
"""
import numpy as np
from kit import C, Cel, grow, move, noise, poly
from spells_blows import DAWN, line, shard, stroke
from spells_fire import LIGHT, arc, ball, bands, clean, curve, deep, disc, ease, wave
from spells_holy import motes, splash

COLD = [('hoar', 5), ('hoar', 4), ('hoar', 3), ('hoar', 2)]  # the shaded side of a thing of light, from its ridge to its edge


def edge_of(mask):
    return mask & ~(move(mask, 1, 0) & move(mask, -1, 0) & move(mask, 0, 1) & move(mask, 0, -1))


def broad(cel, x, top, tip, half, taper, point, hot=False):
    """A blade point down: its lit side ivory, its ridge gold, its other side cold."""
    rows, cols = np.arange(cel.h)[:, None], np.arange(cel.w)[None]
    down = (rows - top) / max(tip - top - point, 1)
    wide = np.where(rows < tip - point, half - taper * down, (half - taper) * (tip - rows) / point)
    u = cols - x
    whole = (rows >= top) & (rows <= tip) & (np.abs(u) <= np.maximum(wide, .5))
    cel.fill(grow(whole), 'crown', 2 if hot else 1)
    if hot:
        cel.fill(whole, 'hoar', 5)
        cel.fill(whole & (np.abs(u) > wide - 1.2), 'flame', 4)
        return
    cel.fill(whole, 'flame', 4)
    cel.fill(whole & (u > -.42 * wide), 'crown', 4)
    cel.fill(whole & (u < 1.2 - wide), 'hoar', 5)
    cel.fill(whole & (u > 0), *COLD[1])
    cel.fill(whole & (u > .45 * wide), *COLD[2])
    cel.fill(whole & (u > wide - 1.2), *COLD[3])
    cel.fill(whole & (np.abs(u) < .8), 'crown', 3)


def knob(cel, x, y, r, hot=False):
    d = ball(cel, x, y, r)
    cel.fill(d > -1, 'crown', 2 if hot else 1)
    bands(cel, d, [('hoar', 5)] if hot else [('crown', 2), ('crown', 3), ('flame', 4)], (0, .8, 2))


def limb(cel, path, radii, hot=False):
    d = deep(cel, path, radii)
    cel.fill(d > -1, 'crown', 2 if hot else 1)
    bands(cel, d, [('hoar', 5)] if hot else [('crown', 2), ('crown', 3), ('crown', 4)], (0, .9, 1.9))


def grip(cel, x, top, long, half, hot=False):
    held = poly(cel.h, cel.w, [(x - half, top - long), (x + half, top - long), (x + half, top), (x - half, top)])
    cel.fill(grow(held), 'crown', 2 if hot else 1)
    cel.fill(held, *(('hoar', 5) if hot else ('woad', 2)))
    if not hot:
        for y in range(top - long + 2, top, 4):
            cel.rect(round(x - half), y, round(x + half), y, C('crown', 3))


# ---- the great blade ----

def pan(cel, x, y, angle, chain, hot=False):
    """One pan of the scales, hung from (x, y), `angle` degrees out from straight down."""
    a = np.radians(angle)
    way, across = np.array([np.sin(a), np.cos(a)]), np.array([np.cos(a), -np.sin(a)])
    mid = np.array([x, y]) + way * chain
    ends = [mid - across * 7.5, mid + across * 7.5]
    for end in ends:
        cel.line(x, y, *end, C('crown', 4 if hot else 2))
    bowl = poly(cel.h, cel.w, [ends[0], ends[1], mid + across * 4.5 + way * 4, mid - across * 4.5 + way * 4])
    cel.fill(grow(bowl), 'crown', 2 if hot else 1)
    cel.fill(bowl, *(('hoar', 5) if hot else ('crown', 3)))
    if not hot:
        cel.fill(bowl & (np.arange(cel.w)[None] > mid[0] + 2), 'crown', 2)
    cel.fill(bowl & grow(poly(cel.h, cel.w, [ends[0], ends[1]])), 'flame', 4)


def verdict_at(cel, x, tip, pans, hot=False):
    """The great blade, point down on `tip`: its guard is the beam of a pair of scales, a pan at each end. `hot`: the blade is still white."""
    top = tip - 104
    for side, angle in zip((-1, 1), pans):
        pan(cel, x + side * 30, top - 7, side * angle, 17)
    broad(cel, x, top, tip, 9.5, 2, 17, hot)
    if not hot:  # what is written down it, cut in the ridge
        for y in range(top + 14, tip - 26, 11):
            for dy in range(-3, 4):
                half = (3 - abs(dy)) // 2
                cel.rect(round(x - .5) - half, y + dy, round(x + .5) + half, y + dy, C('crown', 2 if dy > 0 else 3))
    grip(cel, x, top - 2, 17, 2)
    limb(cel, curve((x - 30, top - 9), (x - 22, top + 1), (x, top - 2), (x + 22, top + 1), (x + 30, top - 9)), [2.3, 2.5, 3.6, 2.5, 2.3])
    knob(cel, x, top - 1, 4.6)
    knob(cel, x, top - 21, 3.6)
    for side in (-1, 1):
        knob(cel, x + side * 30, top - 9, 2.5)


def verdict_falls():
    """The blade coming down, taller than a house, its pans thrown up by the fall."""
    frames, x = [], 47.5
    for i in range(4):
        cel = Cel(96, 144)
        for dx, first, long in ((-15, 8, 40), (15, 30, 34), (-24, 60, 26), (24, 48, 30), (-8, 0, 16), (9, 4, 12)):
            y = (first + 17 * i) % 90
            bands(cel, deep(cel, curve((x + dx, y), (x + dx, y + long)), [.6, 1.3, .6]), LIGHT[1:4], (0, .5, 1))
        verdict_at(cel, x, 141, (142 + 7 * (i % 2), 149 - 7 * (i % 2)))
        frames.append(cel)
    return {'frames': frames, 'fps': 16, 'loop': True, 'glow': False, 'at': [48, 130], 'from': [0, -190]}


def verdict():
    """It lands once. White, then the ground rings; the blade opens from the ground up so that the condemned is seen through it,
    its pans swing, level, and it goes back to the sky by its lines."""
    n, frames, x, ground = 10, [], 47.5, 134
    swings = [(38, 38), (30, 37), (8, 26), (-20, 8), (-24, -14), (-6, -18), (9, -5), (3, 3), (0, 0), (0, 0)]
    grain, rows, cols = noise(144, 96, 5, 12), np.arange(144)[:, None], np.arange(96)[None]
    for i in range(n):
        cel, whole = Cel(96, 144), Cel(96, 144)
        verdict_at(whole, x, ground + 6 - (0, 0, 0, 0, 0, 0, 0, 2, 5, 9)[i], swings[i], i == 0)
        whole.c[ground + 2:] = -1  # its point is in the ground
        if i > 1:  # open to here: its edges and its ridge left standing
            shown = whole.a & (rows > ground - (26, 52, 78, 92, 144, 144, 144, 144)[i - 2])
            keep = (edge_of(whole.a) | (np.abs(cols - x) < .8)) & (grain >= (0, 0, 0, 0, 0, .3, .55, .8)[i - 2])
            whole.c = np.where(shown, np.where(keep, np.where(cols < x, C(*(('flame', 4) if i < 6 else ('crown', 4) if i < 8 else ('crown', 3))), C(*COLD[2 if i < 8 else 3])), -1), whole.c)
        if i > 5:  # its hilt goes first
            whole.c[:ground - 107] = -1
        cel.put(whole, 0, 0)
        if i == 0:
            bands(cel, np.where(rows <= ground + 1, ball(cel, x, ground, 21), -9), LIGHT[1:], (0, 2, 4.5, 8))
        splash(cel, x, ground, i, 45, 24)
        if i < 8:  # the cracks of light it opens in the ground
            for s, far, dip in ((-1, 30, 5), (1, 34, 4), (-1, 17, 8), (1, 15, 9)):
                reach, near = far * ease((i + 1) / 3), far * .9 * max(0, (i - 3) / 5)
                if near < reach:
                    stroke(cel, line(x + s * near, ground + dip * near / far, x + s * reach, ground + dip * reach / far, 1.5 * s), 0, 1, 2.6 - .28 * i, DAWN[(0 if i < 3 else 1):], peak=.3, both=True, cool=.5)
        motes(cel, i, 2, x, ground - 4, 20, 60, 31, 22)
        frames.append(cel)
    return {'frames': frames, 'fps': 13, 'glow': False, 'at': [48, 120], 'ground': 14}


# ---- the swords of heaven ----

WING = ('.aaa........', 'aabbaa......', 'abbbbbaaa...', '.ccbbbbbbaa.', '..ccbbbbbbba', '...ccccbbbbb', '.....ccbbbbb', '......ccccbb', '........ccbb', '.........ccc')


def winged(cel, x, y, hot):
    """A sword's guard: a wing to each side, held high, its feathers in steps; the lit one ivory, the other cold."""
    wings = Cel(cel.w, cel.h)
    for flip, left, lit in ((False, x - 12, (('hoar', 5), ('crown', 4), ('crown', 3))), (True, x + 1, (COLD[0], COLD[2], COLD[3]))):
        wings.map(round(left), y - 7, WING, dict(zip('abc', [C(*t) for t in (((('hoar', 5),) * 3) if hot else lit)])), flip)
    cel.fill(grow(wings.a), 'crown', 2 if hot else 1)
    cel.put(wings, 0, 0)


def heaven_at(cel, x, tip, hot=False, long=42):
    top = tip - long
    broad(cel, x, top, tip, 3.7, .8, 8, hot)
    grip(cel, x, top - 2, 10, .5, hot)
    winged(cel, x, top, hot)
    knob(cel, x, top - 13, 1.3, hot)


def heaven_sword():
    """One of the swords of heaven, wings and all, coming straight down."""
    frames, x = [], 15.5
    for i in range(4):
        cel = Cel(32, 88)
        for dx, first, long in ((-7, 2, 30), (7, 20, 26), (0, 0, 24), (-12, 34, 16), (12, 8, 18)):
            y = (first + 13 * i) % 46
            bands(cel, deep(cel, curve((x + dx, y), (x + dx, y + long)), [.6, 1.2, .6]), LIGHT[1:4], (0, .5, 1))
        heaven_at(cel, x, 85)
        frames.append(cel)
    return {'frames': frames, 'fps': 16, 'loop': True, 'glow': False, 'at': [16, 80], 'from': [-10, -170]}


def heaven_stuck():
    """It stands in the ground a while, a gleam down its edge, then it thins to a line of light and goes back up."""
    n, frames, x, ground = 12, [], 23.5, 70
    rows, cols = np.arange(80)[:, None], np.arange(48)[None]
    for i in range(n):
        cel, whole = Cel(48, 80), Cel(48, 80)
        if i < 7:
            heaven_at(whole, x, ground + 5, i == 0)
            whole.c[ground + 1:] = -1
            if 1 < i < 6:
                gleam = rows - (ground - 40 + 11 * (i - 2)) + cols - x
                whole.c = np.where((gleam >= 0) & (gleam < 4) & whole.a & (np.abs(cols - x) < 4), C('hoar', 5), whole.c)
            cel.put(whole, 0, 0)
        else:
            k = i - 7
            stroke(cel, line(x, ground - 9 * k, x, ground - 48 - 4 * k), 0, 1, (6, 4, 2.6, 1.6, 1)[k], DAWN[(0, 0, 1, 1, 2)[k]:], peak=.45, both=True, cool=.4)
        if i == 0:
            bands(cel, np.where(rows <= ground + 1, ball(cel, x, ground, 11), -9), LIGHT[1:], (0, 1.4, 3, 5))
        splash(cel, x, ground, i, 22, 11)
        motes(cel, i, 6, x, ground - 34, 12, 14, 17, 8)
        motes(cel, i, 7, x, ground - 2, 8, 30, 18, 8)
        frames.append(cel)
    return {'frames': frames, 'fps': 15, 'glow': False, 'at': [24, 56], 'ground': 14}


# ---- the charge, and the blade that burns ----

def ram():
    """The charge going home: a prow of light driven through whoever stands there, its wake thrown to both sides."""
    n, frames, y = 9, [], 24
    for i in range(n):
        cel, u = Cel(56, 48), i / (n - 1)
        nose = (26, 40, 45, 47, 49, 51, 52, 53, 54)[i]
        for s in (-1, 1):
            for back, out, wide, late in ((26, 17, 9, 0), (19, 9, 6, 1), (34, 21, 4, 1)):
                k = (i - late) / (n - 1 - late)
                if i >= late and k < .95:
                    root = nose - back * (1 - .1 * k)
                    stroke(cel, line(root, y + s * (out + 6 * ease(k)), nose - 2 * late, y + s * .5, s * (3 + 2 * k)), min(.7 * k, .8), 1, max(wide * (1 - k) ** .8, 1), DAWN[0 if i < 3 else 1:], peak=.62, both=True, cool=.45)
        if i < 4:
            for dy, long in ((-12, 14), (-5, 20), (4, 22), (11, 15)):
                end = nose - 14 - 5 * i
                bands(cel, deep(cel, curve((end - long, y + dy), (end, y + dy)), [.6, 1.6 - .25 * i]), LIGHT[:4], (0, .5, .9, 1.3))
        if 0 < i < 8:
            for a, far, long in ((-52, 15, 9), (-24, 19, 12), (2, 14, 10), (27, 19, 11), (55, 15, 8)):
                b, go = np.radians(a), far * ease((i - 1) / 6)
                shard(cel, min(nose, 42) - 6 + go * np.cos(b), y + go * np.sin(b), a, long * (1 - .1 * i), 3.4 - .4 * i, DAWN[:4])
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 18, 'glow': False, 'at': [30, 24], 'way': 'side', 'strikes': 1}


def blade_lit():
    """A blade of light drawn over the head: it runs up from the hand to the point, flares, and breaks into three."""
    n, frames, x, hand = 11, [], 31.5, 62
    rows = np.arange(80)[:, None]
    for i in range(n):
        cel, whole = Cel(64, 80), Cel(64, 80)
        if i < 7:
            hot = i in (3, 4)
            broad(whole, x, 79 - hand, 79 - 14, 3.7, .8, 8, hot)
            grip(whole, x, 79 - hand, 10, .5, hot)
            whole.c = whole.c[::-1].copy()  # its point up
            winged(whole, x, hand + 1, hot)
            run = hand - (0, 14, 32, 64, 64, 64, 64)[i]
            whole.c = np.where(rows < run, -1, whole.c)
            if i < 3:
                whole.c = np.where((rows < run + 4) & whole.a, C('hoar', 5), whole.c)
            cel.put(whole, 0, 0)
        else:
            k = i - 7
            for side in (-1, 0, 1):  # one to each side, one stays, and they come down to where they will turn
                go = ease((k + 1) / 4)
                stroke(cel, line(x + side * 19 * go, 52 + 14 * go, x + side * 19 * go, 18 + 32 * go), 0, 1, (5, 3.6, 2.6, 1.6)[k], DAWN[(0, 0, 1, 1)[k]:], peak=.4, both=True, cool=.4)
        if 2 < i < 8:  # the light it throws from its point
            k = (i - 3) / 5
            for nth, a in enumerate(range(-180, 180, 30)):
                b, near = np.radians(a + 15), 7 + 6 * ease(k)
                shard(cel, x + near * np.cos(b), 14 + near * np.sin(b), a + 15, (7 if nth % 2 else 4) * (1 - k) + 1, 2.4 * (1 - k), DAWN[:4])
        motes(cel, i, 4, x, hand, 18, 30, 41, 12)
        frames.append(cel)
    return {'frames': frames, 'fps': 15, 'glow': False, 'at': [32, 78]}


def behind(cel, x, y):
    """Where the hero stands in a strip that goes round them: what passes behind them isn't seen there."""
    rows, cols = np.arange(cel.h)[:, None], np.arange(cel.w)[None]
    return (np.abs(cols - x) < 7.5) & (rows > y - 15) & (rows < y + 11)


SMALL_BLADE = ('..dbd..', '...e...', '...e...', '.dbabd.', 'dbbacbd', 'd.bac.d', '..bac..', '..bac..', '..bac..', '..bac..', '..bac..', '..bac..', '...ac..', '...a...')


def blades_round():
    """Three small swords of light that hang point down and go slowly round whoever carries it."""
    n, frames, x, y = 10, [], 27.5, 21
    for i in range(n):
        cel = Cel(56, 48)
        for a, k in sorted(((np.radians(120 * k + 120 * i / n), k) for k in range(3)), key=lambda one: np.sin(one[0])):
            blade, near = Cel(56, 48), np.sin(a) > -.25
            tones_ = (('hoar', 5), ('flame', 4), ('hoar', 3), ('crown', 2), ('woad', 3)) if near else (('crown', 4), ('crown', 3), ('crown', 2), ('crown', 1), ('woad', 2))
            blade.map(round(x + 21 * np.cos(a)) - 3, round(y + 8 * np.sin(a)) - 4 + round(1.4 * wave(i / n, k / 3, 1)), SMALL_BLADE, dict(zip('abcde', [C(*t) for t in tones_])))
            piece = Cel(56, 48)
            piece.fill(grow(blade.a), 'crown', 1 if near else 0)
            piece.put(blade, 0, 0)
            if not near:
                piece.c = np.where(behind(piece, x, y), -1, piece.c)
            cel.put(piece, 0, 0)
        frames.append(cel)
    return {'frames': frames, 'fps': 9, 'loop': True, 'glow': False, 'at': [28, 20]}


# ---- the wall ----

def pane(cel, x, y, half, high, near, gleam=None, hot=False):
    """A shield of light standing on (x, y): a dark line, a bright one inside it, and a gleam across: whoever is behind it is seen."""
    shape = poly(cel.h, cel.w, [(x - half, y - high + 1), (x, y - high - .5), (x + half, y - high + 1), (x + half, y - high * .42), (x + half * .55, y - high * .16), (x, y), (x - half * .55, y - high * .16), (x - half, y - high * .42)])
    rim = edge_of(shape)
    rows, cols = np.arange(cel.h)[:, None], np.arange(cel.w)[None]
    if hot:
        cel.fill(shape, 'crown', 3)
        cel.fill(shape & ~rim, 'hoar', 5)
        return
    inner = edge_of(shape & ~rim) if half > 2.5 else rim
    if half > 3.5 and gleam is not None:
        across = rows + (cols - x) * 1.2 - (y - high * .5) - gleam
        cel.fill(shape & ~rim & (np.abs(across) < 2.6), 'flame', 4)
    cel.fill(rim, 'crown', 1 if near else 2)
    cel.fill(inner, 'crown', 4 if near else 3)
    cel.fill(inner & (cols > x + half * .3), *(COLD[1] if near else ('crown', 3)))
    cel.fill(inner & (rows > y - high * .4), 'crown', 3 if near else 2)
    cel.fill(inner & (rows < y - high + 3) & (cols <= x + half * .3), *(('hoar', 5) if near else ('crown', 4)))


def round_panes(cel, x, y, turn, many, rx, ry, high, half=7., hot=False, up=1.):
    """`many` of them in a ring round whoever stands at (x, y), `turn` degrees round: the far ones first, and the light crosses
    each as it passes in front."""
    for a in sorted(((turn + 360 * k / many) % 360 for k in range(many)), key=lambda one: np.sin(np.radians(one))):
        b = np.radians(a)
        near, foot = np.sin(b) > -.1, y + 10 + ry * np.sin(b)
        piece = Cel(cel.w, cel.h)
        pane(piece, x + rx * np.cos(b), foot + high * (1 - up), .8 + half * abs(np.sin(b)) ** .8, high, near, high * (.9 - a / 100) if near else None, hot)
        piece.c = np.where((np.arange(cel.h)[:, None] > foot) | (not near and behind(piece, x, y)), -1, piece.c)
        cel.put(piece, 0, 0)


def light_panes():
    """Six shields of pale light standing round whoever they guard, turning slowly."""
    n, frames = 10, []
    for i in range(n):
        cel = Cel(72, 64)
        round_panes(cel, 35.5, 30, 60 * i / n, 6, 25, 13, 20)
        frames.append(cel)
    return {'frames': frames, 'fps': 8, 'loop': True, 'glow': False, 'at': [36, 28]}


def panes_rise():
    """The same shields coming up out of the ground, white, and closing round."""
    n, frames, x, y = 8, [], 35.5, 30
    rows, cols = np.arange(64)[:, None], np.arange(72)[None]
    for i in range(n):
        cel, k = Cel(72, 64), i / n
        if i < 4:
            round_panes(cel, x, y, -24 + 8 * i, 6, 25, 13, 20, hot=True, up=(.3, .7, 1, 1)[i])
        wide = 14 + 20 * ease(k)
        ring = np.abs(np.hypot((cols - x) / wide, (rows - y - 10) / (wide * .5)) - 1) * wide
        cel.fill((ring < 1.6 * (1 - k) + .4) & ~cel.a, *LIGHT[3 if i < 3 else 2 if i < 5 else 1])
        motes(cel, i, 2, x, y + 18, 28, 20, 51, 16)
        frames.append(cel)
    return {'frames': frames, 'fps': 16, 'glow': False, 'at': [36, 28]}


def two_panes():
    """A pair of them, for a shorter ward."""
    n, frames = 12, []
    for i in range(n):
        cel = Cel(64, 56)
        round_panes(cel, 31.5, 25, 180 * i / n, 2, 22, 11, 18, 6)
        frames.append(cel)
    return {'frames': frames, 'fps': 9, 'loop': True, 'glow': False, 'at': [32, 23]}


def rampart(cel, x, y, rx, ry, high, merlons, look, gleam=None):
    """A round wall of light seen from a little above: its far side from inside, its near side from outside. `look`: 0 white, 1 whole."""
    steps = np.radians(np.arange(0, 360, .5))
    for a in sorted(steps, key=np.sin):
        c, s = np.cos(a), np.sin(a)
        px, foot = round(x + rx * c), round(y + ry * s)
        part = (np.degrees(a) * merlons / 360) % 1
        top = foot - high - (5 if part < .56 else 0)
        near = s > 0
        if look == 0:
            cel.rect(px, top, px, foot, C('hoar', 5))
            cel.rect(px, top, px, top, C('flame', 4))
            cel.rect(px, foot, px, foot, C('crown', 3))
            continue
        if near:
            face = ('flame', 4) if c < -.55 else ('crown', 4) if c < .1 else ('hoar', 4) if c < .6 else ('hoar', 3)
            joint = ('crown', 3) if c < .1 else ('hoar', 2)
        else:
            face, joint = ('crown', 3), ('crown', 2)
        cel.rect(px, top, px, foot, C(*face))
        cel.rect(px, foot, px, foot, C('crown', 2))
        course = foot - high // 2
        cel.rect(px, course, px, course, C(*joint))
        brick = (np.degrees(a) * merlons * 2 / 360) % 1 < .07
        if brick:
            cel.rect(px, course, px, foot, C(*joint))
        if (np.degrees(a) * merlons * 2 / 360 + .5) % 1 < .07:
            cel.rect(px, foot - high, px, course, C(*joint))
        cel.rect(px, top, px, top, C('hoar', 5))
        if gleam is not None and abs((np.degrees(a) - gleam + 180) % 360 - 180) < 9:
            cel.rect(px, top, px, foot - 1, C('hoar', 5))


def bastion():
    """The last bastion: a wall of light thrown up all round, whoever was at it thrown back; it stands, then sinks by its lines."""
    n, frames, x, y = 10, [], 47.5, 48
    for i in range(n):
        cel, whole = Cel(96, 96), Cel(96, 96)
        high = (2, 9, 15, 14, 14, 14, 14, 13, 11, 8)[i]
        rx = (30, 37, 41, 41, 41, 41, 41, 41, 41, 41)[i]
        rampart(whole, x, y + 6, rx, rx * .74, high, 14, 0 if i < 3 else 1, None if i < 3 else 200 + 50 * i)
        if i > 5:
            whole.c = np.where(edge_of(whole.a) & (noise(96, 96, 5, 3) > (.08, .34, .6, .82)[i - 6]), C('crown', (4, 4, 3, 3)[i - 6]), -1)
        cel.put(whole, 0, 0)
        if 1 < i < 8:  # what it throws outward
            k = (i - 2) / 6
            for nth, a in enumerate(range(8, 360, 24)):
                b = np.radians(a)
                go = 1 + .14 * ease(k) + .02 * (nth % 3)
                px, py = x + 41 * go * np.cos(b), y + 4 + 32 * go * np.sin(b)
                shard(cel, px, py, np.degrees(np.arctan2(np.sin(b) * .78, np.cos(b))), 9 * (1 - k) + 1, 3 * (1 - k), DAWN[:4])
        motes(cel, i, 3, x, y + 30, 40, 40, 23, 30)
        frames.append(cel)
    return {'frames': frames, 'fps': 15, 'glow': False, 'at': [48, 44], 'strikes': 2}


def bastion_stands():
    """What is left of it as long as the ward holds: the same wall sunk to their ankles, a gleam going round it."""
    n, frames, x, y = 9, [], 39.5, 32
    for i in range(n):
        cel = Cel(80, 64)
        rampart(cel, x, y + 7, 35, 21, 3, 12, 1, 360 * i / n)
        cel.c = np.where((np.arange(64)[:, None] < y + 4) & behind(cel, x, y), -1, cel.c)
        frames.append(cel)
    return {'frames': frames, 'fps': 8, 'loop': True, 'glow': False, 'at': [40, 30]}


def aegis_ring():
    """A ring of shields driven outward from whoever stands in the middle."""
    n, frames, x, y = 9, [], 43.5, 40
    for i in range(n):
        cel, whole = Cel(88, 80), Cel(88, 80)
        r = (9, 20, 28, 30, 31, 31.5, 32, 32.5, 33)[i]
        round_panes(whole, x, y, 22.5, 8, r, r * .8, (14, 19, 22, 22, 22, 22, 22, 22, 22)[i], (5, 7, 8, 8, 8, 8, 8, 8, 8)[i], hot=i < 3)
        if i > 4:
            whole.c = np.where(edge_of(whole.a) & (noise(80, 88, 4, 7) > (.05, .35, .62, .84)[i - 5]), C('crown', (4, 4, 3, 3)[i - 5]), -1)
        cel.put(whole, 0, 0)
        if 0 < i < 8:
            k = (i - 1) / 7
            for a in range(0, 360, 45):
                b, go = np.radians(a), 30 + 11 * ease(k)
                shard(cel, x + go * np.cos(b), y + 2 + go * .74 * np.sin(b), np.degrees(np.arctan2(np.sin(b) * .74, np.cos(b))), 10 * (1 - k) + 1, 3 * (1 - k), DAWN[:4])
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 17, 'glow': False, 'at': [44, 36], 'strikes': 2}


# ---- holy ground, and a prayer ----

def mosaic():
    """A sun in small stones, laid in the ground: gold, ivory and a cold blue, a few of them long gone, a gleam that goes round it."""
    n, frames, x = 10, [], 40.5
    rows, cols = np.mgrid[0:82, 0:82]
    dx, dy = cols - x, rows - x
    far, turn = np.hypot(dx, dy), np.degrees(np.arctan2(dy, dx)) % 360
    ring = np.floor(far / 4).astype(int)
    many = np.array([4, 8, 12, 24, 24, 36, 36, 48, 48, 60])[np.clip(ring, 0, 9)]
    place = turn * many / 360
    stone = np.floor(place).astype(int)
    grout = (far - ring * 4 < .95) & (ring > 0) | (np.radians((place - stone) * 360 / many) * far < 1.05)
    luck = np.random.default_rng(8).random((10, 64))[np.clip(ring, 0, 9), stone % 64]
    middle = (stone + .5) * 360 / many
    beat = np.abs((middle / 30) % 1 - .5) * 2  # 1 on a ray of the sun, 0 between two
    tone = np.where(luck > .5, C('ivory', 3), C('pale', 4))
    ray = (ring > 2) & (beat > np.array([9, 9, 9, .3, .45, .6, .75, 9, 9, 9])[np.clip(ring, 0, 9)])
    tone = np.where(ray, np.where(luck > .3, C('crown', 3), C('crown', 2)), tone)
    tone = np.where(ring < 3, np.where(ring == 2, C('crown', 3), np.where(luck > .3, C('flame', 4), C('crown', 4))), tone)
    tone = np.where(ring == 7, np.where(luck > .4, C('woad', 2), C('woad', 1)), tone)
    tone = np.where(ring == 9, np.where(stone % 5 < 2, C('woad', 2), C('crown', 3)), tone)
    whole = (far <= 39.9) & ((luck > .06) | (ring < 6))
    laid = whole & ~grout
    for i in range(n):
        cel = Cel(82, 82)
        lit = (middle - 180 * i / n - far * 1.2) % 180 < 20
        cel.c = np.where(whole & ~laid, C('regal', 1), -1)
        cel.c = np.where(laid, np.where(lit, np.where(np.isin(tone, (C('woad', 1), C('woad', 2))), C('woad', 4), C('hoar', 5)), tone), cel.c)
        frames.append(cel)
    return {'frames': frames, 'fps': 9, 'loop': True, 'glow': False, 'at': [41, 41]}


def holy_shaft():
    """A shaft of light coming up between two stones."""
    n, frames, x, ground = 9, [], 7.5, 50
    for i in range(n):
        cel = Cel(16, 56)
        top, low = ground - (8, 30, 44, 47, 48, 48, 48, 48, 48)[i], ground - (0, 0, 0, 0, 3, 9, 17, 27, 37)[i]
        wide = (3, 3.6, 3.2, 2.8, 2.2, 1.7, 1.3, 1, .7)[i]
        bands(cel, deep(cel, curve((x, top), (x, low)), [.2, wide * .5, wide * .9, wide, .4 if i > 3 else wide]), LIGHT[1:] if i < 5 else LIGHT[1:4], (0, .7, 1.5, 2.3))
        if i < 5:
            bands(cel, deep(cel, curve((x - 6, ground), (x, ground + 1), (x + 6, ground)), [.6, 2.4 - .4 * i, .6]), LIGHT[1:4], (0, .7, 1.4))
        motes(cel, i, 2, x, ground, 5, 24, 61, 6)
        frames.append(cel)
    return {'frames': frames, 'fps': 14, 'glow': False, 'at': [8, 36], 'ground': 14}


def hoop(cel, x, y, rx, ry, wide, tones, broken=0., turn=0.):
    rows, cols = np.mgrid[0:cel.h, 0:cel.w]
    d = np.abs(np.hypot((cols - x) / rx, (rows - y) / ry) - 1) * (rx + ry) / 2
    a = (np.degrees(np.arctan2((rows - y) / ry, (cols - x) / rx)) + turn) % 45 / 45
    bands(cel, np.where(a >= broken, wide - d, -9), tones, [k * wide / len(tones) for k in range(len(tones))])


def prayer():
    """Asked for quietly: a hoop of light comes down over them, widens, and lies at their feet."""
    n, frames, x = 11, [], 15.5
    for i in range(n):
        cel = Cel(32, 48)
        u = min(i / 6, 1)
        y, rx = 5 + 35 * u ** 1.4, 6 + 7.5 * u
        if i < 7:
            for dx in (-1, 1):
                bands(cel, deep(cel, curve((x + dx * rx * .9, y - 12 * (1 - .5 * u)), (x + dx * rx * .96, y)), [.5, 1]), LIGHT[1:3], (0, .5))
        hoop(cel, x, y, rx, rx * .34, (1.4, 1.6, 1.6, 1.5, 1.4, 1.4, 1.6, 1.4, 1.2, 1, .8)[i], LIGHT[(1 if i < 7 else 0):4], (0, 0, 0, 0, 0, 0, 0, 0, .25, .5, .75)[i], 9 * i)
        motes(cel, i, 3, x, 40, 11, 22, 71, 9)
        frames.append(cel)
    return {'frames': frames, 'fps': 13, 'glow': False, 'at': [16, 28]}


def prayer_motes():
    """What is left of it while it is being answered: a thin hoop at the feet, a mote climbing now and then."""
    n, frames, x = 12, [], 15.5
    for i in range(n):
        cel, t = Cel(32, 48), i / n
        hoop(cel, x, 40, 13.5, 4.6, .8, LIGHT[1:3], .45, 45 * t)
        for dx, lag in ((-9, 0), (8, .3), (-4, .62), (11, .78)):
            u = (t + lag) % 1
            px, py = round(x + dx + wave(u, lag, 1.2)), round(39 - 30 * ease(u))
            cel.rect(px, py, px, py + (2 if u < .5 else 1 if u < .8 else 0), DAWN[min(int(u * 4), 3)])
        frames.append(cel)
    return {'frames': frames, 'fps': 9, 'loop': True, 'glow': False, 'at': [16, 28]}


# ---- the morning ----

def morning():
    """Whoever calls it is the sun: a bright rim round them, rays leaving it on every side, then the rim runs out after its rays."""
    n, frames, x, y = 10, [], 47.5, 48
    rows, cols = np.mgrid[0:96, 0:96]
    far, a = np.hypot(cols - x, rows - y), np.degrees(np.arctan2(rows - y, cols - x)) % 360
    for i in range(n):
        cel = Cel(96, 96)
        root = (6, 12, 17, 19, 20, 22, 26, 31, 36, 41)[i]
        tip = (14, 32, 45, 47.6, 47.6, 47.6, 47.6, 47.6, 47.6, 47.6)[i]
        wide = (1, 1, .95, .85, .74, .6, .46, .36, .28, .2)[i]
        nth = (a + 2.2 * i) / 15
        off = np.abs(nth % 1 - .5) * 2
        long = np.where(np.floor(nth).astype(int) % 2 == 0, tip, root + (tip - root) * .62)
        body = np.clip((long - far) / np.maximum(long - root, 1), 0, 1) ** .8 * wide
        inside = (far >= root + 1.5) & (far <= long) & (off < body)
        bands(cel, np.where(inside, (body - off) * far * np.pi / 24, -9), LIGHT if i < 5 else LIGHT[:4], (0, .6, 1.2, 2, 3))
        rim = (4.5, 5, 4.4, 3.6, 2.8, 2.2, 1.6, 1.1, .8, .5)[i]
        whole = 1 if i < 7 else (np.floor((a + 9 * i) / 9) % 3 > i - 7).astype(float)
        bands(cel, np.where(whole > 0, rim / 2 - np.abs(far - root + rim / 2 - 1), -9), LIGHT[1:] if i < 5 else LIGHT[1:4], (0, .5, 1, 1.6))
        motes(cel, i, 4, x, y + 26, 40, 50, 81, 26)
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 12, 'glow': False, 'at': [48, 44]}


RAYS = [(-13, 5, 1.2, .1), (-9, 10, 1.6, .55), (-4.5, 7, 1.3, .3), (0, 13, 2, .8), (5, 8, 1.4, .05), (9.5, 11, 1.6, .4), (13.5, 6, 1.2, .7)]


def first_light():
    """A piece of the first light of the day going over the ground: a white line, and low rays standing on it."""
    frames, x, ground = [], 15.5, 26
    for i in range(8):
        t, cel = i / 8, Cel(32, 32)
        for dx, high, wide, lag in RAYS:
            tall = high * (1 + wave(t, lag, .16))
            bands(cel, deep(cel, curve((x + dx, ground), (x + dx * 1.08, ground - tall)), [wide, wide * .8, .6]), LIGHT[:4], (0, .5, 1, 1.6))
        bands(cel, deep(cel, curve((x - 15, ground), (x, ground + 1.5), (x + 15, ground)), [1.2, 3, 3.2, 3, 1.2]), LIGHT[1:], (0, .8, 1.5, 2.2))
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 14, 'loop': True, 'glow': False, 'at': [16, 12], 'ground': 14}


def first_light_out():
    """Where it has gone as far as it goes: the rays let go of the ground and climb."""
    n, frames, x, ground = 8, [], 15.5, 26
    for i in range(n):
        cel, u = Cel(32, 32), (i + 1) / (n + 1)
        for dx, high, wide, lag in RAYS:
            root, tip = ground - (high + 8) * u ** 1.2, ground - high - 6 * u
            if root - tip > 1.5:
                bands(cel, deep(cel, curve((x + dx, root), (x + dx * 1.08, tip)), [.6, wide * (1 - .7 * u), .6]), LIGHT[:4] if u < .4 else LIGHT[:3] if u < .7 else LIGHT[:2], (0, .5, 1, 1.6))
        if i < 4:
            bands(cel, deep(cel, curve((x - 15, ground), (x, ground + 1.5), (x + 15, ground)), [.6, 2.4 - .6 * i, 2.6 - .6 * i, 2.4 - .6 * i, .6]), LIGHT[1:4], (0, .7, 1.4))
        motes(cel, i, 1, x, ground, 14, 20, 91, 10)
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 15, 'glow': False, 'at': [16, 12], 'ground': 14}


SPELLS = {f.__name__: f() for f in (verdict_falls, verdict, heaven_sword, heaven_stuck, ram, blade_lit, blades_round, light_panes, panes_rise, two_panes, bastion, bastion_stands, aegis_ring,
                                   mosaic, holy_shaft, prayer, prayer_motes, morning, first_light, first_light_out)}
