"""The light's great effects: the blades, the hammer and the bell that come down, the rings that burst from whoever calls them.

A thing of light is a thing first: it has weight, an edge, a side in the shade. It is white when it strikes, gold while it
stands, then it thins to its lines and goes back up the way it came.
"""
import numpy as np
from kit import C, Cel, grow, move, noise, poly
from spells_blows import DAWN, line, shard, stroke
from spells_fire import LIGHT, arc, ball, bands, clean, curve, deep, disc, ease

GOLD = [('crown', 1), ('crown', 2), ('crown', 3), ('crown', 4), ('flame', 4)]
WHITE = [('crown', 3), ('crown', 4), ('flame', 4), ('hoar', 5), ('hoar', 5)]


def motes(cel, i, first, x, y, wide, high, seed, many=10):
    """What a thing of light leaves: specks that climb out of where it stood and go out."""
    dice = np.random.default_rng(seed)
    for k in range(many):
        u = (i - first - 3 * dice.random()) / (4 + 3 * dice.random())
        px, py, rise = x + wide * (dice.random() - .5) * 2, y - high * dice.random(), 8 + 12 * dice.random()
        if 0 <= u < 1:
            px, py = round(px), round(py - rise * u)
            cel.rect(px, py, px, py + (2 if u < .4 else 1 if u < .7 else 0), DAWN[min(int(u * 5), 4)])


def splash(cel, x, ground, i, wide, high=9):
    """The light a landing throws along the ground, both ways, and the flat ring it runs into."""
    if i > 5:
        return
    u = i / 6
    go = ease((i + 1) / 5)
    band = deep(cel, curve((x - wide * go, ground), (x, ground + 1.5), (x + wide * go, ground)), [.7, 2.8 * (1 - u) + .4, 3.4 * (1 - u) + .4, 2.8 * (1 - u) + .4, .7])
    if i > 2:
        band = np.minimum(band, -ball(cel, x, ground - 4, wide * (.32 + .3 * u)))
    bands(cel, band, LIGHT[1:] if i < 3 else LIGHT[:3], (0, .8, 1.7, 2.4))
    for s, a, far in ((-1, -58, .9), (1, 58, .9), (-1, -34, .66), (1, 34, .7)):
        near = wide * far * (.3 + .6 * u)
        if i < 5:
            bands(cel, deep(cel, arc(x, ground - 2, near, near + high * (1.1 - .8 * u), a, a), [.7, 1.7 * (1.1 - u), .7]), LIGHT[1:4], (0, .7, 1.3))


BLADE = ('...b...', '..bac..', '...c...', '...b...', '...c...', 'bb.b.bb', 'cabaacd', '.ddcdd.', '..bac..', '..bac..', '..bac..', '..bac..', '..bac..', '..bac..', '..bac..', '..bac..', '..bac..', '..bac..',
         '..bac..', '..bac..', '..bac..', '..bac..', '..bac..', '..bac..', '...ac..', '...a...', '...a...')


def light_blade():
    """One of the sky's own blades coming down point first, two lines of light drawn after it."""
    frames = []
    for i in range(4):
        cel = Cel(16, 56)
        for x, top, long in ((4, 6 + 2 * i, 20), (8, i, 28), (12, 9 - 2 * i, 18)):
            bands(cel, deep(cel, curve((x, top), (x, top + long)), [.6, 1.3 if x == 8 else .9]), LIGHT[1:4], (0, .5, 1))
        cel.map(5, 27, BLADE, dict(zip('abcd', DAWN)))
        frames.append(cel)
    return {'frames': frames, 'fps': 16, 'loop': True, 'glow': False, 'at': [8, 53], 'from': [-8, -150]}


def blade_stuck():
    """It stands in the ground, a gleam runs down it, then it thins to a line and goes back up."""
    n, frames, x, ground = 13, [], 11.5, 43
    for i in range(n):
        cel = Cel(24, 48)
        splash(cel, x, ground, i, 11, 5)
        if i < 9:
            hot = [DAWN[0]] * 2 + DAWN[1:3]
            cel.map(8, ground - 24, BLADE[:25], dict(zip('abcd', hot if i < 2 else DAWN)))
            if 2 < i < 8:
                gleam = np.arange(48)[:, None] - (ground - 22 + 5 * (i - 3)) + np.arange(24)[None] - x
                cel.c = np.where((gleam >= 0) & (gleam < 3) & cel.a & (np.abs(np.arange(24)[None] - x) < 3), DAWN[0], cel.c)
        else:
            k = i - 9
            stroke(cel, line(x, ground - 1 - 7 * k, x, ground - 25 - 2 * k), 0, 1, (3, 2.2, 1.4, 1)[k], DAWN[min(k, 2):], peak=.45, both=True, cool=.4)
        motes(cel, i, 7, x, ground, 5, 22, 3, 6)
        frames.append(cel)
    return {'frames': frames, 'fps': 16, 'glow': False, 'at': [12, 40], 'ground': 3}


def maul(cel, x, y, a, long, hot):
    """A war hammer of light held from (x, y), its haft `long` px, `a` degrees up from flat; its head strikes downwards."""
    r = np.radians(a)
    way, down = np.array([np.cos(r), -np.sin(r)]), np.array([np.sin(r), np.cos(r)])
    at = lambda along, under: tuple(np.array([x, y]) + way * along + down * under)
    lit = WHITE if hot else GOLD
    haft = [at(0, -1.4), at(long, -1.4), at(long, 1.4), at(0, 1.4)]
    cel.fill(grow(poly(cel.h, cel.w, haft)), *lit[0])
    cel.fill(poly(cel.h, cel.w, haft), *lit[2])
    cel.fill(poly(cel.h, cel.w, [at(0, -.9), at(long, -.9), at(long, -.6), at(0, -.6)]), *lit[4])
    for along in (1, 4, 7):  # the grip's bindings
        cel.fill(poly(cel.h, cel.w, [at(along, -1.6), at(along + 1, -1.6), at(along, 1.6), at(along - 1, 1.6)]), *lit[1])
    head = lambda x0, x1, y0, y1: poly(cel.h, cel.w, [at(long + x0, y0), at(long + x1, y0), at(long + x1, y1), at(long + x0, y1)])
    cel.fill(grow(head(-1, 13, -11, 12) | head(-3, 15, 7, 14) | head(-2, 14, -14, -9)), *lit[0])
    for x0, x1, y0, y1, tone in ((-1, 13, -11, 12, 2), (1, 6, -11, 12, 3), (2, 4, -11, 12, 4), (10, 13, -11, 12, 1),
                                 (-3, 15, 7, 14, 2), (-2, 8, 7, 9, 4), (-2, 5, 10, 14, 3), (12, 15, 7, 14, 1),
                                 (-2, 14, -14, -9, 2), (-1, 7, -14, -12, 4), (11, 14, -14, -9, 1), (4, 9, -3, 3, 4), (5, 8, -2, 2, 2)):
        cel.fill(head(x0, x1, y0, y1), *lit[tone])


def light_hammer():
    """A war hammer of light swung down out of the air: up, over, and the ground rings."""
    n, frames, ground = 13, [], 62
    for i in range(n):
        cel = Cel(72, 72)
        x, y = 8, ground - 14
        if i < 3:  # what it draws after it
            sweep = deep(cel, arc(x, y, 38, 38, (-10, 0, 30)[i], (22, 52, 92)[i]), [.7, (4, 9, 13)[i], .7])
            bands(cel, sweep, LIGHT[(0, 0, 1)[i]:4], (0, 1.6, 3.4, 5.4))
        if i < 9:
            maul(cel, x + (0, 0, 1, 1)[min(i, 3)], y + (0, 0, -1, 0)[min(i, 3)], (66, 44, 14, 0, 3, 1, 0)[min(i, 6)], 28, i in (0, 3))
            if i > 4:  # a gleam
                gleam = np.arange(72)[None] + np.arange(72)[:, None] - 58 - 14 * (i - 4)
                cel.c = np.where((gleam >= 0) & (gleam < 4) & cel.a & (np.arange(72)[None] > 33), DAWN[0], cel.c)
        else:  # it thins to its lines, from the haft on
            ghost = Cel(72, 72)
            maul(ghost, x + 1, y - 2 * (i - 8), 0, 28, False)
            edge = ghost.a & ~(move(ghost.a, 1, 0) & move(ghost.a, -1, 0) & move(ghost.a, 0, 1) & move(ghost.a, 0, -1))
            keep = noise(72, 72, 5, 8) > (.1, .4, .62, .82)[i - 9]
            cel.c = np.where(edge & keep, DAWN[min(1 + (i - 9), 3)], cel.c)
        if i > 2:
            splash(cel, 43, ground, i - 3, 28, 12)
            motes(cel, i, 6, 42, ground - 2, 12, 24, 7, 14)
        frames.append(cel)
    return {'frames': frames, 'fps': 18, 'glow': False, 'at': [43, 48], 'ground': 14, 'way': 'side', 'strikes': 3}


# half its width, row by row, from its crown to its lip
BELL = [2, 3, 3, 2, 2, 5, 7, 8, 9, 9, 10, 10, 10, 11, 11, 11, 11, 11, 12, 12, 12, 12, 12, 13, 13, 13, 14, 14, 15, 16, 17, 17, 16]


def bell_at(cel, x, foot, swing=0, hot=False):
    """A bell of light, its lip on `foot`: `swing` px its lip goes to one side."""
    lit = WHITE if hot else GOLD
    top = foot - len(BELL) + 1
    cols = np.arange(cel.w)
    for j, half in enumerate(BELL):
        y, cx = top + j, x + swing * j / len(BELL)
        if not 0 <= y < cel.h:
            continue
        u = (cols - cx) / (half + .5)
        inside = np.abs(u) <= 1
        tone = np.select([u < -.86, u < -.5, u < -.18, u < .34, u < .72], [2, 3, 4, 3, 2], 1)
        if j in (7, 12, 26):  # the bands cast round it
            tone = np.maximum(tone - 2, 0)
        elif j in (8, 13, 27):
            tone = np.minimum(tone + 1, 4)
        elif j > 30:
            tone = np.maximum(tone - 1, 0)
        cel.c[y] = np.where(inside, [C(*lit[t]) for t in tone], cel.c[y])
    if top + 1 >= 0:
        cel.fill(disc(cel, x, top + 1.5, 1.2, 1), *lit[0])  # the eye it hangs by
    sun = [(x + swing * .55, top + 19.5)]
    for sx, sy in sun:  # a sun in relief on its flank
        cel.fill((ball(cel, sx - 1, sy, 3) > 0) & cel.a, *lit[4])
        cel.rect(round(sx) - 1, round(sy) - 1, round(sx), round(sy), C(*lit[1]))  # square: a rounder one this small has four arms


def bell():
    """A bell of light comes down over the foe, and tolls: its note goes out in rings, it thins to its lines and is gone."""
    n, frames, x, ground = 15, [], 31.5, 60
    for i in range(n):
        cel = Cel(64, 72)
        if i < 3:
            foot = (20, 34, 50)[i]
            for dx in (-15, -9, 0, 10, 16):
                bands(cel, deep(cel, curve((x + dx, -2), (x + dx, foot - 18)), [.6, 1.7]), LIGHT[:3], (0, .7, 1.2))
            bell_at(cel, x, foot, 0, i == 0)
            frames.append(cel)
            continue
        k = i - 3
        swing = (0, 2, -2, 1, -1, 0)[min(k, 5)]
        if k < 7:
            bell_at(cel, x, ground, swing, k == 0)
        if k > 3:  # its lines alone, broken more and more
            whole = Cel(64, 72)
            bell_at(whole, x, ground - max(0, k - 7), 0)
            edge = whole.a & ~(move(whole.a, 1, 0) & move(whole.a, -1, 0) & move(whole.a, 0, 1) & move(whole.a, 0, -1)) | (np.isin(np.arange(72)[:, None] - (ground - 32 - max(0, k - 7)), (7, 12, 26)) & whole.a)
            keep = noise(72, 64, 4, 4)
            if k < 7:
                cel.c = np.where(~edge & (keep < (k - 3) * .34), -1, cel.c)
            else:
                cel.c = np.where(edge & (keep > (k - 6) * .17), DAWN[min(1 + (k - 7) // 2, 3)], cel.c)
        splash(cel, x, ground, k, 27, 8)
        for first in (0, 3):  # the note, twice
            u = (k - first) / 6
            if 0 <= u < 1:
                for a0, a1 in ((-128, -58), (58, 128)):
                    r = 20 + 13 * u
                    bands(cel, deep(cel, arc(x, ground - 17, r, r, a0 + 20 * u, a1 - 20 * u), [.6, 1.9 * (1 - u) + .5, .6]), LIGHT[1:4], (0, .7, 1.4))
        motes(cel, i, 9, x, ground - 2, 13, 28, 12, 14)
        frames.append(cel)
    return {'frames': frames, 'fps': 18, 'glow': False, 'at': [32, 46], 'ground': 14, 'strikes': 3}


def nova(cel, x, y, r, thick, turn, tones, rays=16, squash=.8, broken=0.):
    """A ring of light on its way out from (x, y): a white crest, its gold behind it, points running ahead of it."""
    yy, xx = np.mgrid[0:cel.h, 0:cel.w]
    dx, dy = xx - x, (yy - y) / squash
    far, a = np.hypot(dx, dy), np.degrees(np.arctan2(dy, dx))
    beat = np.abs(((a + turn) / (360 / rays)) % 1 - .5) * 2  # 1 on a point, 0 between two
    whole = 1.
    if broken:  # into eight crescents, thin at both ends
        part = (((a + turn * 2) / 45) % 1 - broken) / (1 - broken)
        whole = np.where(part > 0, np.sin(np.pi * np.clip(part, 0, 1)) ** .6, 0)
    ahead = r + thick * (.35 + .75 * max(0, 1 - 3 * broken) * beat ** 2.2) * whole
    depth = np.where(whole > 0, np.minimum(ahead - far, far - (r - thick * .7 * whole)), -9)
    marks = np.array([0, .16, .34, .5, .68]) * thick
    bands(cel, depth, tones, marks[:len(tones)])


def light_nova():
    """Radiance bursting from whoever calls it: a column over them, then a ring that runs out over the ground and breaks into motes."""
    n, frames, x, y = 10, [], 47.5, 42
    for i in range(n):
        cel = Cel(96, 80)
        if i < 2:
            wide = (7, 3.4)[i]  # clear of the ring it opens into
            bands(cel, deep(cel, curve((x, 0), (x, (y + 5, y - 17)[i])), [.8, wide, wide * 1.3, .9]), LIGHT[:4], (0, 1, 2, 3.2))
        r, thick = ((8, 7), (17, 11), (27, 11), (34, 9), (38.5, 7), (41, 5), (42.5, 3.6), (43.5, 2.6), (44.5, 2), (45, 1.6))[i]
        nova(cel, x, y, r, thick, 7 * i, LIGHT if i < 4 else LIGHT[:4] if i < 6 else LIGHT[:3] if i < 8 else LIGHT[:2], broken=(0, 0, 0, 0, 0, .12, .3, .5, .68, .84)[i])
        motes(cel, i, 3, x, y + 14, 38, 30, 21, 26)
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 18, 'glow': False, 'at': [48, 38], 'strikes': 2}


def light_storm():
    """Holy steel swung all the way round: two crescents that chase each other, their edges white, and the slivers they throw."""
    n, frames, x, y = 9, [], 47.5, 41
    for i in range(n):
        cel = Cel(96, 80)
        way = np.array([1, .8])
        for side in (0, 180):
            if i < 6:
                a1 = side + 10 + (55, 120, 185, 245, 290, 322)[i]
                a0 = a1 - (55, 120, 150, 140, 104, 62)[i]
                rx = (30, 38, 41, 41.5, 42, 42.5)[i]
                stroke(cel, lambda u, out=0, a0=a0, a1=a1, rx=rx: (x + (rx + out) * np.cos(np.radians(a0 + (a1 - a0) * u)), y + (rx + out) * .78 * np.sin(np.radians(a0 + (a1 - a0) * u))),
                       0, 1, (9, 13, 13, 10, 6, 3)[i], DAWN[:5] if i < 4 else DAWN[1:5], .72, cool=.45)
            if i > 1:
                k = (i - 1) / 7
                for a, long in ((20, 9), (75, 7), (130, 10), (160, 6)):
                    b = np.radians(side + a + 60 * k)
                    far = 34 + 11 * ease(k)
                    if k < 1:
                        shard(cel, x + far * np.cos(b), y + far * .78 * np.sin(b), side + a + 60 * k + 78, long * (1 - .6 * k), 2.4 * (1 - .7 * k), DAWN[1:4])
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 20, 'glow': False, 'at': [48, 38], 'strikes': 2}


def shield_at(cel, x, y, lit, hot=False, grown=0):
    """A kite shield seen three quarters on, its boss towards the foe."""
    ramp = lit[::-1] if not hot else [lit[4], lit[4], lit[3], lit[3], lit[2]]
    w, h = 11 + grown, 17 + grown
    edge = [(x - w * .7, y - h), (x + w * .55, y - h * 1.02), (x + w * .95, y - h * .6), (x + w * .95, y + h * .1), (x + w * .2, y + h), (x - w * .75, y + h * .35)]
    whole = poly(cel.h, cel.w, edge)
    cel.fill(grow(whole), *lit[0])
    cel.fill(whole, *ramp[2])
    yy, xx = np.mgrid[0:cel.h, 0:cel.w]
    cel.fill(whole & (xx < x + w * .1), *ramp[1])
    cel.fill(whole & (xx > x + w * .62), *ramp[3])
    rim = whole & ~(move(whole, 2, 0) & move(whole, -2, 0) & move(whole, 0, 2) & move(whole, 0, -2))
    cel.fill(rim, *ramp[1])
    cel.fill(rim & ((xx > x + w * .4) | (yy > y + h * .4)), *ramp[3])
    inner = whole
    for _ in range(3):
        inner = inner & move(inner, 1, 0) & move(inner, -1, 0) & move(inner, 0, 1) & move(inner, 0, -1)
    cel.fill(inner & ~(move(inner, 1, 0) & move(inner, -1, 0) & move(inner, 0, 1) & move(inner, 0, -1)), *ramp[3])  # a line inside its edge
    cel.fill(inner & (np.abs(xx - x - w * .18) < 1.1), *ramp[0])  # the ridge down its middle: no bar across, no cross stands anywhere
    boss = ball(cel, x + w * .18, y - h * .12, 5)
    bands(cel, boss, [ramp[3], ramp[2], ramp[1], ramp[0]], (0, 1, 2, 3.1))


def shield_blow(lit):
    """A shield driven forward: it comes up, its boss hits, and the air in front of it breaks."""
    n, frames, y = 10, [], 28
    for i in range(n):
        cel = Cel(56, 56)
        x = (12, 17, 27, 26, 25.5, 25, 25)[min(i, 6)]
        if i < 3:  # what it leaves behind it
            for dy, long in ((-11, 13), (-2, 17), (8, 12)):
                bands(cel, deep(cel, curve((x - 11 - long, y + dy), (x - 7, y + dy)), [.6, 1.9]), lit[1:4], (0, .7, 1.4))
        if i < 6:
            shield_at(cel, x, y, lit, hot=i in (0, 2), grown=1 if i == 2 else 0)
        elif i < 9:
            whole = Cel(56, 56)
            shield_at(whole, x, y, lit)
            edge = whole.a & ~(move(whole.a, 1, 0) & move(whole.a, -1, 0) & move(whole.a, 0, 1) & move(whole.a, 0, -1))
            cel.c = np.where(edge & (noise(56, 56, 4, 6) > (.15, .45, .68)[i - 6]), C(*lit[3 - (i - 6)]), cel.c)
        if 1 < i < 8:
            k = (i - 2) / 6
            for a, far, long in ((-62, 17, 12), (-32, 21, 16), (0, 23, 19), (30, 21, 15), (60, 17, 11)):
                b = np.radians(a)
                go = 7 + far * ease(k)
                shard(cel, x + 6 + go * np.cos(b), y - 4 + go * np.sin(b), a, long * (1 - k * .75), 3.6 * (1 - k * .8), [C(*t) for t in lit[::-1]][:4])
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 18, 'glow': False, 'at': [36, 28], 'way': 'side', 'strikes': 2}


def light_shield():
    return shield_blow(GOLD)


def iron_shield():
    return shield_blow([('iron', 0), ('iron', 2), ('iron', 3), ('iron', 4), ('iron', 5)])


SPELLS = {f.__name__: f() for f in (light_blade, blade_stuck, light_hammer, bell, light_nova, light_storm, light_shield, iron_shield)}
