"""The great effects of frost, storm, steel and wood: what opens round a foe, what is thrown from the hero, what flies faster than an arrow."""
import numpy as np
from kit import C, Cel, grow, move, noise, poly
from spells_blows import line, shard, stroke
from spells_fire import ARCANE, ARROW, COOLING, FIRE, LIGHT, SMOKE, STORM, WOOD, arc, ball, bands, burn, clean, curve, deep, disc, ease, lick, wave
from spells_great import thrown
from spells_holy import motes, nova

ICE = [('ice', 0), ('ice', 1), ('ice', 2), ('ice', 3), ('ice', 4), ('ice', 5)]
RIME = [('ice', 2), ('ice', 3), ('ice', 4), ('ice', 5)]


# ---- fire that takes its time ----
def ignite():
    """A rope of fire that winds up round whoever burns, passing behind them and before, and flares over their head."""
    n, frames, x, ground = 13, [], 19.5, 50
    body = lambda cel: disc(cel, x, ground - 14, 8, 17)
    for i in range(n):
        cel = Cel(40, 60)
        head, foot = min(1, (i + 1.6) / 6), np.clip((i - 4.5) / 8, 0, 1)
        s = np.linspace(foot, head, 48)
        a = 2 * np.pi * 1.85 * s + .4
        wide = 14 - 4 * s
        rope = np.stack([x + wide * np.cos(a), ground - 2 - 40 * s + 4 * np.sin(a)], 1)
        front = np.sin(a) > -.15
        if head > foot + .02:
            for ahead in (False, True):
                part = Cel(40, 60)
                for j in range(0, 47, 1):
                    if front[j] != ahead:
                        continue
                    k = j / 47
                    r = (1.2 + 3 * np.sin(np.pi * min(1, .12 + k * .95)) ** .7) * (1 - .5 * foot)
                    depth = ball(part, *rope[j], r)
                    for tone, mark in zip(FIRE if ahead else FIRE[:4], (0, .9, 1.7, 2.5, 3.3)):
                        old = np.isin(part.c, [C(*t) for t in FIRE[FIRE.index(tone):]])
                        part.fill((depth > mark) & ~old, *tone)
                keep = part.a & (ahead | ~body(cel))
                cel.c = np.where(keep, part.c, cel.c)
        for k, (dx, lag, high) in enumerate(((-11, 1, 13), (9, 2, 15), (-3, 3, 12), (12, 5, 11), (-8, 6, 13), (3, 4, 17))):  # the licks it leaves on them
            u = (i - lag) / 7
            if 0 < u < 1:
                y = ground - 4 - 34 * lag / 7
                burn(cel, [(lick(x + dx * (1 - .3 * lag / 7), y - 5 * u, high * np.sin(np.pi * u) ** .6, 2, i / 7, k * .2), np.array([1.6, 2.2, 1.3, .6]) * (1.1 - .5 * u))], FIRE[:4] if u < .6 else COOLING[:3])
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 18, 'glow': False, 'at': [20, 36], 'ground': 14, 'strikes': 2}


def inferno():
    """The ground opens in a ring round the foe: pillar after pillar stands up out of it, all the way round, until they are one furnace."""
    n, frames, x, y = 11, [], 43.5, 60
    pillars = sorted(((x + 32 * np.cos(np.radians(22.5 + 45 * k)), y + 13 * np.sin(np.radians(22.5 + 45 * k)), k) for k in range(8)), key=lambda one: one[1])
    for i in range(n):
        cel = Cel(88, 84)
        for a0 in range(0, 360, 30):  # the line it burns along
            lit = i - a0 / 90
            if 0 <= lit < 7:
                ring = deep(cel, np.stack([x + 32 * np.cos(np.radians(np.linspace(a0, a0 + 32, 48))), y + 1 + 13 * np.sin(np.radians(np.linspace(a0, a0 + 32, 48)))], 1), [2.4 - .3 * lit] * 2)
                bands(cel, ring, FIRE[1:] if lit < 3 else COOLING, (0, .7, 1.4, 2.2))
        for px, py, k in pillars:
            age = i - ((k * 3) % 8) * .42
            if age < 0:
                continue
            high = (15, 33, 40, 38, 33, 25, 15, 6)[min(int(age), 7)]
            if age < 7.4:
                thick = 1 if age < 4 else 1 - .16 * (age - 3)
                burn(cel, [
                    (lick(px, py, high, 3.6, i / 7, k * .3), np.array([4.6, 5.4, 3.4, .7]) * thick),
                    (lick(px - 4, py, high * .6, 2.4, i / 7, k * .3 + .4, -2), np.array([2.6, 2.8, 1.8, .6]) * thick),
                    (lick(px + 4, py, high * .52, 2.4, i / 7, k * .3 + .7, 2), np.array([2.6, 2.6, 1.6, .6]) * thick),
                ], FIRE if age < 5 else COOLING)
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 16, 'glow': False, 'at': [44, 46], 'ground': 14, 'strikes': 2}


def star(hot, cooled):
    """The light is drawn in to a point, holds its breath, and comes back as a day."""
    n, frames, x, y = 10, [], 47.5, 47.5
    for i in range(n):
        cel = Cel(96, 96)
        if i < 3:
            for a in range(0, 360, 30):
                near = (26, 13, 5)[i] + (a // 30 % 3) * 4
                bands(cel, deep(cel, arc(x, y, near, near + (15, 12, 6)[i], a + 24 * i, a - 12 + 24 * i), [1.8, 1.2, .6]), hot[1:], (0, .6, 1.2, 1.7))
            bands(cel, ball(cel, x, y, (2.4, 4, 6)[i]), hot, (0, .9, 1.7, 2.4, 3.2))
            frames.append(clean(cel))
            continue
        k = i - 3
        r, thick = ((22, 24), (30, 18), (36, 12), (40, 8), (42.5, 5.4), (44, 3.6), (45, 2.4))[k]
        nova(cel, x, y, r, thick, 11 * k, hot if k < 3 else cooled if k < 5 else cooled[:3], rays=12, squash=1., broken=(0, 0, 0, .16, .4, .62, .8)[k])
        if k < 3:
            rays = np.max([deep(cel, arc(x, y, 0, (47, 40, 24)[k] * (1 if a % 90 == 0 else .7), a + 8 * k, a + 8 * k), [(9, 5, 2.6)[k], (4, 2.6, 1.4)[k], .7]) for a in range(0, 360, 45)], 0)
            bands(cel, np.maximum(rays, ball(cel, x, y, (25, 13, 5)[k])), hot[1:] if k < 2 else hot[1:4], (0, 1.4, 3, 5))
        thrown(cel, x, y - 4, k, [(-34, 16, 7, 2), (30, 22, 7, 2), (-18, 30, 6, 2), (17, 12, 7, 1), (-26, 6, 6, 1)], y + 24, hot[::-1])
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 16, 'glow': False, 'at': [48, 48], 'strikes': 3}


def supernova():
    return star(FIRE, COOLING)


def noon():
    """The same day, called by someone holy: gold and white, no fire in it."""
    return star(LIGHT, LIGHT[:4])


def dawn():
    """The first light: half a sun comes up out of the ground under the foe, its rays go over, and it burns down to a line."""
    n, frames, x, ground = 11, [], 43.5, 56
    over = np.arange(68)[:, None] <= ground
    for i in range(n):
        cel = Cel(88, 68)
        r = (6, 15, 21, 23, 23, 22, 19, 14, 8, 0, 0)[i]
        reach = (0, 10, 22, 27, 28, 28, 27, 24, 20, 14, 0)[i]
        rays = np.full((68, 88), -9.)
        for j in range(9):
            a = -80 + 20 * j
            long = reach * (1 if j % 2 == 0 else .68)
            near = r + 3 + max(0, i - 5) * 2.4
            if reach and near < r + 3 + long:
                rays = np.maximum(rays, deep(cel, arc(x, ground, near, r + 3 + long, a, a), [(3.6 if j % 2 == 0 else 2.6) * (1 - .08 * max(0, i - 4)), 1.8, .6]))
        bands(cel, np.where(over, rays, -9), LIGHT[1:] if i < 5 else LIGHT[:4] if i < 8 else LIGHT[:2], (0, .8, 1.7, 2.6))
        if r:
            disc_ = np.where(over, ball(cel, x, ground, r), -9)
            if i > 5:
                disc_ = np.minimum(disc_, -ball(cel, x, ground, r - (9, 5, 2.6)[i - 6]))
            bands(cel, disc_, LIGHT, (0, 1.2, 2.8, 5, 8.4))
        line_ = deep(cel, curve((x - (20, 34, 41, 42, 42, 41, 38, 33, 27, 19, 9)[i], ground + 1), (x, ground + 1.5), (x + (20, 34, 41, 42, 42, 41, 38, 33, 27, 19, 9)[i], ground + 1)), [.6, 2.6 - .17 * i, 3 - .2 * i, 2.6 - .17 * i, .6])
        bands(cel, line_, LIGHT[1:] if i < 7 else LIGHT[:3], (0, .8, 1.6, 2.4))
        motes(cel, i, 3, x, ground - 2, 34, 26, 17, 18)
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 16, 'glow': False, 'at': [44, 42], 'ground': 14, 'strikes': 2}


# ---- frost ----
def crystal(cel, x, y, lean, high, wide, late=0):
    """A spike of ice: a pale face, a blue one, a ridge between; `late` of its height already broken off."""
    if high * (1 - late) < 3:
        return
    tip = (x + lean, y - high)
    left, right, ridge = (x - wide, y - high * .16), (x + wide, y - high * .1), (x + wide * .15 + lean * .3, y - high * .3)
    whole = poly(cel.h, cel.w, [tip, left, (x - wide * .5, y), (x + wide * .6, y), right])
    face, dark = poly(cel.h, cel.w, [tip, left, (x - wide * .5, y), ridge]), poly(cel.h, cel.w, [tip, ridge, (x + wide * .6, y), right])
    broken = np.arange(cel.h)[:, None] < y - high * (1 - late)
    cel.fill(grow(whole) & ~broken, *ICE[0])
    for mask, tone in ((whole, 3), (dark, 2), (face, 4)):
        cel.fill(mask & ~broken, *ICE[tone])
    cel.fill(deep(cel, curve(ridge, tip), [.8, .6]) > 0, *ICE[5]) if not late else None


def frost_nova():
    """Cold bursting out of the ground: a crown of ice round the foe, a wider one behind it, rime running ahead of both; then it cracks and comes down."""
    n, frames, x, y = 11, [], 43.5, 56
    dice = np.random.default_rng(5)
    spikes = []
    for ring, (rx, ry, many, when, high) in enumerate(((14, 6, 7, 0, 21), (28, 12, 13, 1, 26))):
        for k in range(many):
            a = 2 * np.pi * (k + .5 * ring + .25) / many
            spikes.append((x + rx * np.cos(a), y + ry * np.sin(a), 6 * np.cos(a) * (1 + ring * .4), high * (.7 + .45 * dice.random()), 2.6 + 1.6 * dice.random(), when + dice.random() * .8, dice.random()))
    spikes.sort(key=lambda one: one[1])
    for i in range(n):
        cel = Cel(88, 76)
        out = min(1, (i + 1) / 3)
        for a in range(0, 360, 24):  # rime on the ground
            b = np.radians(a + 7)
            far = (24 + 17 * ((a // 24) % 3) / 2) * out
            near = far * (.2 if i < 7 else .2 + .2 * (i - 6))
            if near < far:
                p, q = (x + near * np.cos(b), y + near * .42 * np.sin(b)), (x + far * np.cos(b), y + far * .42 * np.sin(b))
                bands(cel, deep(cel, curve(p, q), [1.5, .6]), RIME[1:] if i < 6 else RIME[:2], (0, .6, 1.1))
        for px, py, lean, high, wide, when, luck in spikes:
            age = i - when
            if age < 0:
                continue
            up = (.55, 1.12, 1)[min(int(age), 2)]
            late = np.clip((i - 6 - luck) / 3.2, 0, 1)
            crystal(cel, px, py, lean * up, high * up, wide, late)
            if late > .05:  # the bits that come off
                for s in (-1, 1):
                    bx, by = round(px + s * (2 + 6 * late)), round(py - high * (1 - late) * (1 - late * .5))
                    cel.rect(bx, by, bx + (late < .6), by + (late < .5), C(*ICE[4 if s < 0 else 3]))
        if i < 3:
            for a in (20, 65, 115, 160):
                b = np.radians(a)
                go = 14 + 13 * i
                shard(cel, x + go * np.cos(b), y - 10 - go * np.sin(b), -a, 6 - i, 1.8, [C(*ICE[5]), C(*ICE[4])])
        frames.append(cel)
    return {'frames': frames, 'fps': 16, 'glow': False, 'at': [44, 42], 'ground': 14, 'strikes': 1}


# ---- storm ----
def bolt(cel, way, wide, end, tones=STORM):
    r = np.linspace(wide, end, len(way))
    bands(cel, np.max([deep(cel, curve(a, b), [r[k], r[k + 1]]) for k, (a, b) in enumerate(zip(way, way[1:]))], 0), tones, (0, .9, 1.7, 2.5))


def jagged(a, b, elbows, swing, seed):
    """The way lightning goes from `a` to `b`: all elbows."""
    dice = np.random.default_rng(seed)
    a, b = np.array(a, float), np.array(b, float)
    across = np.array([-(b - a)[1], (b - a)[0]]) / max(np.hypot(*(b - a)), 1)
    return [tuple(a + (b - a) * t + across * (0 if t in (0, 1) else swing * (1 if j % 2 else -1) * (.5 + .8 * dice.random()))) for j, t in enumerate(np.linspace(0, 1, elbows + 2))]


def earthed(cel, x, ground, k, wide):
    """A strike's light on the ground, and the arcs that run off over it."""
    if k < 2:
        bands(cel, np.maximum(ball(cel, x, ground - 2, 6 + k), deep(cel, curve((x - wide, ground), (x, ground + 1), (x + wide, ground)), [.7, 3.6, 4, 3.6, .7])), STORM, (0, .9, 1.7, 2.4))
    if 0 < k < 5:
        for s in (-1, 1):
            near = wide * (.3 + .2 * k)
            one = Cel(cel.w, cel.h)
            for (x0, y0), (x1, y1) in zip(*(lambda w: (w, w[1:]))(jagged((x + s * near, ground), (x + s * (near + wide * .5), ground - 2), 3, 3.4, k + s))):
                one.line(x0, y0, x1, y1, 0)
            cel.fill(grow(one.a), *STORM[0])
            cel.fill(one.a, *STORM[2 if k < 3 else 1])


def heaven_bolt():
    """The sky agrees: a trunk of lightning as wide as a door, its arms, a second one down the same way, the ground ringing with it."""
    n, frames, x, ground = 10, [], 35.5, 126
    trunk = [(28, -2), (46, 18), (33, 23), (50, 40), (30, 60), (43, 64), (24, 88), (39, 91), (35, 126)]
    again = [(52, -2), (35, 16), (45, 22), (30, 40), (42, 58), (28, 70), (41, 90), (30, 102), (35, 126)]
    arms = [jagged((42, 65), (66, 90), 3, 5, 1), jagged((25, 88), (4, 110), 3, 5, 2), jagged((33, 59), (10, 72), 2, 4, 3), jagged((38, 92), (60, 114), 2, 4, 4), jagged((48, 41), (68, 58), 2, 4, 5)]
    for i in range(n):
        cel = Cel(72, 136)
        if i in (0, 1, 3):
            for way in arms[:(2, 5, 0, 2)[i]]:
                bolt(cel, way, 2.2, 1.2)
            bolt(cel, trunk if i < 2 else again, (4.4, 6.2, 0, 4)[i], (5.4, 7.4, 0, 4.6)[i])
        elif i == 2:
            bolt(cel, trunk, 1.8, 1.5, STORM[:3])
        elif i == 4:
            bolt(cel, again, 1.6, 1.4, STORM[:3])
        earthed(cel, x, ground, i if i < 3 else i - 3, 26)
        if i > 4:
            u = (i - 4) / 6
            for dx, lag, high in ((0, 0, 30), (-11, .3, 20), (12, .5, 23)):
                wisp = deep(cel, lick(x + dx, ground - 3 - 12 * u, high * (.45 + .55 * u), 4, .5 * u + lag, .05), np.array([.9, 2.7, 2.6, 1.8, .8]) * (1 - .5 * u))
                bands(cel, wisp, SMOKE, (0, .8, 1.7))
        thrown(cel, x, ground - 4, i, [(-24, 18, 8, 2), (22, 24, 8, 2), (-10, 30, 7, 1), (13, 14, 6, 1)], ground, [STORM[3], STORM[1], ('crown', 3), ('crown', 2)])
        frames.append(cel)
    return {'frames': frames, 'fps': 18, 'glow': False, 'at': [36, 112], 'ground': 14, 'strikes': 1}


def storm_lash():
    """The sky cracks its whip twice: once either side, and the ground between them jumps."""
    n, frames, ground = 10, [], 114
    ways = [(24, [(28, -2), (11, 17), (21, 22), (8, 39), (24, 58), (14, 64), (30, 86), (19, 90), (24, 114)]), (39, [(36, -2), (53, 17), (43, 23), (56, 40), (40, 60), (51, 67), (35, 88), (46, 93), (39, 114)])]
    for i in range(n):
        cel = Cel(64, 124)
        for first, (x, way) in zip((0, 3), ways):
            k = i - first
            if k in (0, 1):
                bolt(cel, way, (3, 4)[k], (3.6, 4.8)[k])
                bolt(cel, jagged(way[6], (way[6][0] + (18 if x < 32 else -18), 102), 2, 4, x), 1.8, 1.2)
            elif k == 2:
                bolt(cel, way, 1.6, 1.4, STORM[:3])
            if 0 <= k:
                earthed(cel, x, ground, k, 17)
        if i > 5:
            u = (i - 5) / 5
            for dx, lag in ((24, 0), (39, .4)):
                wisp = deep(cel, lick(dx, ground - 3 - 9 * u, 11 + 12 * u, 3.6, .5 * u + lag, .05), np.array([.9, 2.3, 2.2, 1.5, .7]) * (1 - .5 * u))
                bands(cel, wisp, SMOKE, (0, .8, 1.7))
        frames.append(cel)
    return {'frames': frames, 'fps': 18, 'glow': False, 'at': [32, 100], 'ground': 14, 'strikes': 1}


def lash():
    """A whip of lightning from the hero's hand: it uncurls, cracks on the foe, and its light runs back along it."""
    n, frames, x, y = 8, [], 46, 24
    for i in range(n):
        cel = Cel(72, 48)
        ways = {0: jagged((0, 30), (30, 8), 4, 5, 3), 1: jagged((0, 31), (x, y), 6, 6, 4), 2: jagged((4, 29), (x, y), 7, 4, 6), 3: jagged((18, 27), (x, y), 5, 4, 7)}
        if i in ways:
            bolt(cel, ways[i], (2.6, 2.8, 1.8, 1.3)[i], (1.6, 3.4, 1.8, 1.2)[i], STORM if i < 2 else STORM[:3])
        if 0 < i < 7:
            k = i - 1
            near, far = (0, 0, 9, 14, 18, 21)[k], (15, 20, 21, 22, 23, 23)[k]
            star = np.max([deep(cel, arc(x, y, near * (.8 if j % 2 else 1), max(far * (.72 if j % 2 else 1), near + 1), 51.4 * j + 20, 51.4 * j + 20), [(4.4, 3, 1.8, 1.4, 1.1, .8)[k], (2, 1.6, 1.3, 1, .8, .6)[k], .6]) for j in range(7)], 0)
            bands(cel, np.maximum(star, ball(cel, x, y, (7, 5, -9, -9, -9, -9)[k])), STORM if k < 2 else STORM[:3] if k < 4 else STORM[:2], (0, .9, 1.7, 2.6))
        frames.append(cel)
    return {'frames': frames, 'fps': 20, 'glow': False, 'at': [46, 24], 'way': 'side', 'strikes': 1}


# ---- steel, thrown all round ----
def knives():
    """Knives in every direction: a wheel of them that opens, each with the line it draws."""
    n, frames, x, y = 9, [], 47.5, 40
    for i in range(n):
        cel = Cel(96, 80)
        r = (9, 21, 31, 37, 40.5, 42.5, 43.5, 44, 44.5)[i]
        for k in range(14):
            a = np.radians(360 / 14 * k + 9)
            way = np.array([np.cos(a), .82 * np.sin(a)])
            here = np.array([x, y]) + way * (r - (k % 3) * 2)
            if i < 6:
                back = here - way * (4, 10, 11, 8, 5, 3)[i]
                bands(cel, deep(cel, curve(back, here), [.6, 1.1]), [('iron', 4), ('iron', 5)], (0, .8))
            if i < 7:
                size = 1 if i < 5 else .7
                bite, hilt = here + way * 6 * size, here - way * 4 * size
                blade = deep(cel, curve(here, bite), [1.7 * size, 1.4 * size, .6]) > 0
                grip = deep(cel, curve(hilt, here), [1.1, 1.1]) > 0
                cel.fill(grow(blade | grip), 'ink', 0)
                cel.fill(grip, 'madder', 2)
                cel.fill(blade, 'iron', 4)
                cel.fill(blade & ~move(blade, 1, 1), 'iron', 5)
            elif (k + i) % 2:
                cel.rect(round(here[0]), round(here[1]), round(here[0]) + 1, round(here[1]), C('iron', 4))
        frames.append(cel)
    return {'frames': frames, 'fps': 20, 'glow': False, 'at': [48, 36], 'strikes': 2}


def roar():
    """A shout, seen: three fronts of it one behind the other, each in four long bows, thinner as it goes."""
    n, frames, x, y = 10, [], 47.5, 40
    warm = [('gilt', 1), ('gilt', 2), ('gilt', 3), ('gilt', 4), ('hoar', 5)]
    for i in range(n):
        cel = Cel(96, 80)
        for front in range(3):
            u = (i - 1.7 * front) / 6.4
            if 0 <= u < 1:
                r = 8 + 37 * ease(u)
                for a in range(0, 360, 90):
                    b = np.radians(np.linspace(a + 6 + 30 * front + 16 * u, a + 84 + 30 * front - 16 * u, 48))
                    bands(cel, deep(cel, np.stack([x + r * np.cos(b), y + r * .8 * np.sin(b)], 1), np.array([.6, 3.6, .6]) * (1.1 - .72 * u)), warm if u < .3 else warm[:4] if u < .55 else warm[:3] if u < .8 else warm[:2], (0, .8, 1.6, 2.4, 3.2))
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 18, 'glow': False, 'at': [48, 36], 'strikes': 1}


def shaken():
    """Where a shout hits: its front bends round whoever takes it, and what was on them goes flying: dust, breath, courage."""
    n, frames, x, y = 9, [], 27.5, 25
    warm = [('gilt', 1), ('gilt', 2), ('gilt', 3), ('gilt', 4), ('hoar', 5)]
    dust = [('earth', 2), ('earth', 3), ('earth', 4), ('earth', 5)]
    for i in range(n):
        cel = Cel(64, 52)
        for front in range(2):
            u = (i - 1.4 * front) / 4.6
            if 0 <= u < 1:
                b = np.radians(np.linspace(-66 + 20 * u, 66 - 20 * u, 48))
                mid, r = x - 25 + 17 * ease(u), 13 + 7 * u
                bands(cel, deep(cel, np.stack([mid + r * np.cos(b), y + r * 1.25 * np.sin(b)], 1), np.array([.6, 3.8, .6]) * (1.1 - .7 * u)), warm if u < .4 else warm[:4] if u < .7 else warm[:2], (0, .8, 1.6, 2.4, 3.2))
        if i > 0:
            k = (i - 1) / (n - 2)
            for j, (a, far, long) in enumerate(((-52, 16, 9), (-28, 23, 13), (-6, 27, 15), (17, 24, 12), (40, 18, 9))):
                c = np.radians(a)
                go = 7 + far * ease(k)
                shard(cel, x + go * np.cos(c), y + go * np.sin(c), a, long * (1 - k * .8), 3.4 * (1 - k * .8), [C(*t) for t in (warm[::-1] if j % 2 else dust[::-1])][:4])
            for dx, up, r in ((3, 2, 4.4), (12, 5, 3.6), (20, 3, 2.8)):
                bands(cel, ball(cel, x + dx + 9 * ease(k), 45 - up * ease(k), r * (1 - .8 * k)), dust, (0, .9, 1.9, 3))
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 18, 'glow': False, 'at': [28, 28], 'way': 'side'}


# ---- what flies ----
def flying(rows, key, streaks, w=16, h=28, top=3, glows=None):
    """An arrow pointing up, `streaks` (where, how long, their tones) drawn behind it, one light round it or none."""
    frames = []
    for i in range(4):
        t, cel = i / 4, Cel(w, h)
        for k, (x, y, long, lit) in enumerate(streaks):
            u = (t + k * .37) % 1
            bands(cel, deep(cel, curve((x, y + 3 * u), (x + wave(t, k * .3, .8), y + 3 * u + long * (.7 + .3 * u))), [1.7, 1.2, .6]), lit, (0, .7, 1.2))
        one = Cel(w, h)
        one.map((w - len(rows[0])) // 2, top, rows, key)
        if glows:
            cel.fill(grow(one.a), *glows)
        cel.put(one, 0, 0)
        frames.append(cel)
    return {'frames': frames, 'fps': 16, 'loop': True, 'glow': False, 'at': [w // 2, top + 6]}


def dyed(**new):
    return {**WOOD, **{k: C(*v) for k, v in new.items()}}


WIND = [('mist', 3), ('mist', 4)]


def barbed_arrow():
    """Three barbs a side, and something green running off them."""
    rows = ['..kk..', '.kijk.', 'kiijjk', 'kvkkvk', 'kiijjk', 'kvkkvk'] + ARROW[6:]
    return flying(rows, dyed(v=('fel', 1), f=('moss', 4), g=('moss', 3)), [(4, 9, 11, [('fel', 1), ('fel', 2)]), (11, 12, 9, [('fel', 1), ('fel', 2)])])


def steel_arrow():
    """All iron, head to tail, and the air splitting on it."""
    rows = ['..kk..', '..ik..', '.kiik.', '.kijk.', '.kijk.', 'kiijjk', 'kijjkk'] + ['.kijk.'] * 11 + ['kjijjk', 'kjijjk', 'kjijjk', 'kjkkjk']
    return flying(rows, WOOD, [(2, 6, 17, WIND), (13, 6, 17, WIND), (7.5, 20, 7, WIND)], glows=('iron', 1))


def heart_arrow():
    """One arrow, one answer: a gold head, red feathers, a red line behind it."""
    return flying(ARROW, dyed(i=('gilt', 4), j=('gilt', 2), f=('red', 3), g=('red', 2)), [(7.5, 16, 12, [('red', 1), ('red', 2), ('red', 3)]), (3, 11, 9, [('red', 2), ('red', 3)]), (12, 13, 9, [('red', 2), ('red', 3)])])


def dark_arrow():
    """A black arrow, its smoke curling off it."""
    dark = [('umbra', 1), ('umbra', 2), ('umbra', 3)]
    return flying(ARROW, dyed(i=('umbra', 4), j=('umbra', 3), w=('umbra', 0), s=('gloom', 0), f=('umbra', 3), g=('umbra', 2)), [(2.5, 15, 10, dark), (12.5, 16, 10, dark), (7.5, 20, 7, dark)], glows=('umbra', 1))


def twin_arrows():
    """Two of them, wing to wing."""
    pair = [a + '..' + a for a in ARROW]
    return flying(pair, WOOD, [(6, 21, 7, WIND), (17, 21, 7, WIND), (11.5, 9, 14, WIND)], w=24)


def age_arrow():
    """An arrow as old as the wood: made of light, and the ghosts of every time it was loosed behind it."""
    frames = []
    leaf = [('moss', 2), ('fel', 1), ('jelly', 4), ('jelly', 5), ('hoar', 5)]
    for i in range(4):
        t, cel = i / 4, Cel(24, 48)
        for k in (2, 1):
            one = Cel(24, 48)
            one.map(9, 3 + 9 * k + i % 2, ARROW, {c: C(*leaf[2 - k]) for c in 'kijwsfg'})
            edge = one.a & ~(move(one.a, 1, 0) & move(one.a, -1, 0) & move(one.a, 0, 1) & move(one.a, 0, -1))
            cel.c = np.where(edge, one.c, cel.c)
        for x, lag in ((4, 0), (19, .5)):
            bands(cel, deep(cel, curve((x, 12 + 3 * t), (x + wave(t, lag, 2), 24), (x + (3 if x < 12 else -3), 42)), [1.6, 2, .6]), leaf[1:4], (0, .7, 1.3))
        one = Cel(24, 48)
        one.map(9, 2, ARROW, {'k': C(*leaf[1]), 'i': C(*leaf[4]), 'j': C(*leaf[3]), 'w': C(*leaf[4]), 's': C(*leaf[3]), 'f': C(*leaf[3]), 'g': C(*leaf[2])})
        cel.fill(grow(one.a), *leaf[0])
        cel.put(one, 0, 0)
        frames.append(cel)
    return {'frames': frames, 'fps': 16, 'loop': True, 'glow': False, 'at': [12, 8]}


def pierced(lit):
    """A shot that goes through: a line of light in at one side and out of the other, the ring it opened in the air, slivers after it."""
    n, frames, x, y = 9, [], 30, 19.5
    codes = [C(*t) for t in lit[::-1]]
    for i in range(n):
        cel = Cel(72, 40)
        if i < 5:
            stroke(cel, line((2, 4, 18, 32, 46)[i], y, (62, 70, 71, 71, 71)[i], y), 0, 1, (7, 6, 3.6, 2.4, 1.4)[i], codes[:4], peak=.62, both=True, cool=.35, blunt=.7)
        k = i / 8
        for dx, r, first in ((9, 13, 0), (17, 9, 1)):
            u = (i - first) / 7
            if 0 <= u < 1:
                ry, rx = r * (.5 + .6 * ease(u)), r * .3 * (.5 + .6 * ease(u))
                ring = np.minimum(1 - ((np.arange(72)[None] - x - dx - 7 * u) / rx) ** 2 - ((np.arange(40)[:, None] - y) / ry) ** 2, 9)
                hoop = (ring > 0) & (ring < (.62, .55, .5, .42, .34, .28, .22)[min(int(u * 7), 6)])
                if u > .4:
                    hoop &= noise(40, 72, 4, 3) > (u - .4) * 1.4
                cel.fill(hoop & ~cel.a, *lit[2 if u < .5 else 1])
        if i < 2:
            bands(cel, np.max([deep(cel, arc(x, y, 0, (11, 14)[i], a, a), [(4, 3)[i], 2, .6]) for a in (0, 45, 135, 180, 225, 315)], 0), lit[1:], (0, .9, 1.7, 2.6))
        for a, far, long in ((-28, 26, 9), (24, 28, 10), (-12, 32, 8), (10, 30, 7)):
            b = np.radians(a)
            go = 10 + far * ease(k)
            if 0 < i < 8:
                shard(cel, x + 6 + go * np.cos(b), y + go * np.sin(b), a, long * (1 - k * .7), 2.4 * (1 - k * .7), codes[1:4])
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 20, 'glow': False, 'at': [30, 20], 'way': 'turn'}


def pierced_steel():
    return pierced([('iron', 2), ('iron', 3), ('iron', 4), ('mist', 4), ('mist', 5)])


def pierced_heart():
    return pierced([('red', 1), ('red', 2), ('red', 3), ('flame', 3), ('flame', 4)])


def pierced_ages():
    return pierced([('moss', 2), ('fel', 1), ('jelly', 4), ('jelly', 5), ('hoar', 5)])


# ---- the mind's own force ----
def lance():
    """A lance of pure force: white down its spine, violet at its edges, longer than whoever throws it."""
    frames, x = [], 11.5
    for i in range(4):
        t, cel = i / 4, Cel(24, 56)
        spine = deep(cel, curve((x, 1), (x, 14), (x + wave(t, 0, 1), 34), (x + wave(t, .3, 2), 55)), [.6, 3, 4.4, 3, 2, .7])
        wings = np.maximum(deep(cel, curve((x - 1, 8), (x - 9 + wave(t, .2), 15), (x - 4, 30 + wave(t, .4, 2))), [1.4, 2.4, .6]), deep(cel, curve((x + 1, 8), (x + 9 + wave(t, .7), 15), (x + 4, 30 + wave(t, .9, 2))), [1.4, 2.4, .6]))
        bands(cel, np.maximum(spine, wings), ARCANE, (0, .8, 1.7, 2.6, 3.4))
        for k in range(3):
            u = (t + k / 3) % 1
            cel.rect(round(x - 6 + 6 * k), round(30 + 22 * u), round(x - 6 + 6 * k), round(33 + 22 * u), C(*ARCANE[2 if u < .6 else 1]))
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 16, 'loop': True, 'glow': False, 'at': [12, 8]}


def lance_burst():
    """Where it goes in: a star with one long arm each way, a ring of its force thrown wide, splinters of violet glass."""
    n, frames, x, y = 10, [], 35.5, 31.5
    for i in range(n):
        cel = Cel(72, 64)
        if i < 4:
            star = np.max([deep(cel, arc(x, y, 0, far * (.8, 1, .82, .5)[i], a, a), [(6, 5, 3, 1.6)[i], (3, 2.4, 1.6, 1)[i], .6]) for a, far in ((90, 35), (270, 35), (0, 28), (180, 28), (45, 17), (135, 17), (225, 17), (315, 17))], 0)
            bands(cel, np.maximum(star, ball(cel, x, y, (11, 9, 5, -9)[i])), ARCANE, (0, 1, 2, 3.2, 4.6))
        if 0 < i < 8:
            nova(cel, x, y, (0, 12, 19, 24, 27.5, 29.5, 30.5, 31)[i], (0, 6, 5.4, 4.4, 3.4, 2.6, 2, 1.6)[i], 9 * i, ARCANE[1:] if i < 4 else ARCANE[1:3], rays=10, squash=.86, broken=(0, 0, 0, .1, .3, .5, .66, .8)[i])
        for k in range(9):
            a = 40 * k + 12
            b, u = np.radians(a), i / (7 + k % 3)
            if .1 < u < 1:
                go = 8 + (22 + 3 * (k % 3)) * ease(u)
                shard(cel, x + go * np.cos(b), y + go * .86 * np.sin(b), a + 30 * u, 8 * (1 - .6 * u), 3.4 * (1 - .6 * u), [C(*t) for t in ARCANE[:0:-1]])
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 18, 'glow': False, 'at': [36, 32]}


SPELLS = {f.__name__: f() for f in (ignite, inferno, supernova, noon, dawn, frost_nova, heaven_bolt, storm_lash, lash, knives, roar, shaken, barbed_arrow, steel_arrow, heart_arrow, dark_arrow, twin_arrows, age_arrow,
                                    pierced_steel, pierced_heart, pierced_ages, lance, lance_burst)}
