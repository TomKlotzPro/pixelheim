"""The great effects of those who work in the dark: what the graves send up, and the cuts nobody saw coming."""
from math import cos, pi, sin
import numpy as np
from kit import C, grow, noise
from spells_blows import line, shard, stroke, tones
from spells_dark import broken, curl, ribbon, rim, strip, wisps
from spells_fire import ball, bands, curve, deep, disc, ease

SOUL = [('soul', 0), ('soul', 1), ('soul', 2), ('soul', 3), ('soul', 4)]
GLOOM = [('umbra', 0), ('umbra', 1), ('umbra', 2), ('umbra', 3), ('umbra', 4)]


def fading(cel, u, seed, size=3):
    """Eaten away in patches: `u` of it gone."""
    if u > 0:
        cel.c = np.where(noise(cel.h, cel.w, size, seed) < u * 1.05, -1, cel.c)


def soul_rend(cel, i, t):
    """Something pale is drawn up out of the foe, long and thin, by the threads that held it in; they part one by one, and it goes."""
    x, ground = 28, 66
    high = (16, 25, 35, 45, 50, 54, 57, 60, 62, 64)[i]
    foot = ground - (4, 4, 5, 7, 14, 22, 30, 37, 43, 48)[i]
    sway = lambda v: 3.4 * np.sin(4.4 * v + .9 * i) * (1 - v) ** .5
    v = np.linspace(0, 1, 48)
    spine = np.stack([x + sway(v), foot + (ground - high - foot) * v], 1)
    k = 1 - .085 * max(0, i - 3)
    width = lambda u: k * (1.2 + 13.5 * u ** 1.7 if u < .58 else 6.4 - 1.3 * sin(pi * (u - .58) / .16) if u < .74 else 9.4 * max(0, sin(pi * min(1, (u - .72) / .28 * .86 + .14))) ** .6)
    body = ribbon(cel, spine, width)
    cel.fill(grow(body), *SOUL[0])
    cel.fill(body, *SOUL[2])
    cel.fill(rim(body, 1, 0) | rim(body, 0, 1), *SOUL[1])
    cel.fill(ribbon(cel, spine, lambda u: width(u) * .52, across=(-1.2, .5)), *SOUL[3])
    cel.fill(ribbon(cel, spine, lambda u: width(u) * .2 if .2 < u < .93 else 0, across=(-2.2, .2)), *SOUL[4])
    for q, side, long in ((13, -1, 15), (19, 1, 13), (25, -1, 10)):  # what streams off it
        root = spine[q]
        hem = ribbon(cel, curve(root, root + (side * 7, 5), root + (side * 9 + 2 * sin(i + q), long)), lambda u: 4.4 * k * (1 - u))
        cel.fill(grow(hem) & ~cel.a, *SOUL[0])
        cel.fill(hem & ~body, *SOUL[1])
    fading(cel, max(0, i - 4.4) / 5.4, 6, 4)
    for n, (dx, parts) in enumerate(((-15, 3.4), (-6, 5), (7, 4.4), (15, 3))):  # the threads, dark, and where they part
        root, hold = (x + dx, ground + (n % 2)), spine[4 + 7 * n]
        way = curve(root, (x + dx * 1.25, ground - 12), (x + dx * .5, hold[1] + 8), hold)
        if i < parts:
            cel.fill(ribbon(cel, way, lambda u: 1.6), *GLOOM[2 if n % 2 else 1])
        elif i < parts + 3:
            left = max(5, int(48 * (.55 - .17 * (i - parts))))
            cel.fill(ribbon(cel, way[:left] + np.linspace(0, 1, left)[:, None] ** 2 * (5 * np.sign(dx), 3), lambda u: 1.6), *GLOOM[2 if n % 2 else 1])
    if i < 8:
        cel.fill(disc(cel, x, ground, 19 - 2 * i, 4 - .42 * i) & ~cel.a, *GLOOM[0])
        cel.fill(disc(cel, x, ground, 11 - 1.4 * i, 2 - .25 * i) & (cel.c == C(*GLOOM[0])), *GLOOM[2])


def harvest(cel, i, t):
    """A dark field stands up round the foe, heavy in the ear, and something no one sees reaps it at one stroke."""
    x, ground = 46, 60
    dice = np.random.default_rng(12)
    stalks = sorted(((7 + 70 * dice.random(), ground - 9 + 11 * dice.random(), 23 + 15 * dice.random(), 9 * (dice.random() - .5), 4 + 5 * dice.random(), .8 * dice.random()) for _ in range(19)), key=lambda one: one[1])
    for n, (px, foot, high, lean, droop, late) in enumerate(stalks):
        if abs(px - x) < 9 and foot < ground - 3:  # who stands there is not hidden
            continue
        up = min(1, (i + .7 - late) / 2.6)
        if up <= 0:
            continue
        side = 1 if lean > 0 else -1
        way = curve((px, foot), (px + lean * .2, foot - high * .7), (px + lean, foot - high * 1.12), (px + lean + side * droop, foot - high * .98), (px + lean + side * droop * 1.5, foot - high * .74))
        shown, fall = max(6, int(48 * up)), i - 3 - .5 * (px / 88)
        stem, ear = way[:min(shown, 34)], way[30:shown]
        if fall > 0:
            stem = way[:17]
            ear = way[30:] + (side * 1.4 * fall, 3.2 * fall + 1.1 * fall ** 2)
        far = foot < ground - 5
        if fall < 5:
            cel.fill(ribbon(cel, stem, lambda u: 1.7), *GLOOM[0 if far else 1])
        if len(ear) > 4 and fall < 3.6:
            grain = ribbon(cel, ear, lambda u: 5.2 * sin(pi * min(1, .12 + .88 * u)) ** .7)
            cel.fill(grow(grain), *GLOOM[0])
            cel.fill(grain, *GLOOM[1 if far else 2])
            cel.fill(rim(grain, -1, -1), *GLOOM[2 if far else 3])
            beard = curve(ear[-1], ear[-1] + (side * 2, 4), ear[-1] + (side * 2, 7))
            cel.fill(ribbon(cel, beard, lambda u: 1.3), *GLOOM[1])
    if 2 < i < 8:
        a0, a1, wide = ((-6, 74, 9), (4, 188, 14), (84, 194, 9), (138, 197, 5), (170, 199, 2.4))[i - 3]
        stroke(cel, lambda u, o=0: (x + (43 + o) * np.cos(np.radians(a0 + (a1 - a0) * u)), ground - 20 + (15 + o * .4) * np.sin(np.radians(a0 + (a1 - a0) * u))),
               0, 1, wide, [C('votive', 4), C(*GLOOM[4]), C(*GLOOM[3]), C(*GLOOM[2]), C(*GLOOM[1])], .7, cool=.4)
    if i > 6:
        wisps(cel, [(20, 42, 1, 14, 3.4, 0), (40, 38, 3, 18, 4, .1), (62, 43, 5, 14, 3.4, .05), (76, 40, 2, 11, 3, .2)], (i - 6) / 5, 14, GLOOM[1], GLOOM[2], GLOOM[0])


def ghost_spear(cel, foot, tip, u, ground):
    """A spear of the dead, `u` of it out of the ground: a leaf of pale light on a dark shaft."""
    foot, tip = np.array(foot, float), np.array(tip, float)
    end = foot + (tip - foot) * u
    way = np.linspace(end - (tip - foot), end, 40)
    under = np.arange(cel.h)[:, None] <= ground
    haft, leaf = ribbon(cel, way, lambda v: 2.4 if v < .7 else 0) & under, ribbon(cel, way, lambda v: 0 if v < .58 else 8.4 * sin(pi * min(1, (v - .58) / .42) ** .62) ** .9) & under
    cel.fill(grow(haft | leaf) & under, *SOUL[0])
    cel.fill(haft, 'gloom', 3)
    cel.fill(leaf, *SOUL[2])
    cel.fill(rim(leaf, 1, 0) | rim(leaf, 0, 1), *SOUL[1])
    cel.fill(rim(leaf, -1, 0), *SOUL[4])
    cel.fill(ribbon(cel, way, lambda v: 1.4 if .62 < v < .95 else 0) & leaf, *SOUL[3])


def tomb_spears(cel, i, t):
    """An honour guard comes to attention all round the foe, and brings its spears in."""
    x, ground = 44, 64
    if i < 9:  # the cold light they come out of
        k = min(1, (i + 1) / 3) * (1 if i < 6 else 1 - .28 * (i - 5))
        pool = np.max([deep(cel, np.stack([x + 28 * k * np.cos(a), ground - 2 + 11 * k * np.sin(a)], 1), [2.6 * k, 2.6 * k]) for a in (np.linspace(0, pi, 48), np.linspace(pi, 2 * pi, 48))], 0)
        bands(cel, pool, SOUL[:4], (0, .8, 1.5, 2.1))
    up = (.1, .55, 1.08, 1, 1, 1, .97, .93, .86, .8)[i]
    for a in sorted(range(0, 360, 45), key=lambda one: sin(np.radians(one + 12))):
        b = np.radians(a + 12)
        px, py = x + 29 * cos(b), ground - 2 + 11 * sin(b)
        ghost_spear(cel, (px, py), (x + 9 * cos(b), py - 41 + 5 * sin(b)), up, py + 1)
    fading(cel, max(0, i - 5) / 4.6, 13, 4)


def bone_cage(cel, i, t):
    """Ribs come up out of the ground either side of the foe and close over them; they clench, crack, and come down as dust."""
    x, ground = 36, 58
    up = (.22, .7, 1, 1, 1, 1)[min(i, 5)]
    squeeze = (0, 0, 0, 2, 1, 1)[min(i, 5)]
    for k, (out_, high, back) in enumerate(((11, 45, 5), (18, 40, 2), (25, 33, -2))):
        for s in (-1, 1):
            foot = (x + s * (out_ - 1), ground - back)
            way = curve(foot, (x + s * (out_ + 9 - squeeze), ground - back - high * .62), (x + s * (out_ + 1 - squeeze), ground - back - high * 1.1), (x + s * (1.5 + k * 1.6), ground - high + 2 - back))
            rib = ribbon(cel, way[:max(5, int(48 * up))], lambda u, up=up: 6.6 * (1 - .82 * (u * up) ** 1.6))
            cel.fill(grow(rib), 'ink', 0)
            cel.fill(rib, 'ivory', 3)
            cel.fill(rim(rib, 1, 1) if s > 0 else rim(rib, -1, 1), 'ivory', 1)
            cel.fill(rim(rib, 1, 0) & (np.arange(cel.w)[None] > x) if s > 0 else rim(rib, 1, 0), 'ivory', 2)
            cel.fill(rim(rib, -1, -1), 'ivory', 4)
    if i < 4:
        for s in (-1, 1):  # the earth they push aside
            for dx, r in ((13, 3.6), (20, 3), (27, 2.4)):
                bands(cel, ball(cel, x + s * (dx + i), ground - 1 - i * .6, r * (1.1 - .24 * i)), [('soil', 2), ('soil', 3), ('soil', 4)], (0, 1, 2))
    if i > 5:
        k = (i - 5) / 5
        seeds = [(16, 48), (20, 30), (28, 17), (44, 17), (52, 30), (56, 48), (36, 14), (26, 52), (46, 52)]
        broken(cel, seeds, lambda n: ((seeds[n][0] - x) * .25 * k, min(ground - seeds[n][1], 34 * k * k + 6 * k), 1 - .75 * k, 1 - .75 * k, (.7 if n % 2 else -.6) * k))


def bloom(cel, i, t):
    """One flower: a dark bud shoots up under whoever stands there, opens flat, shows them its heart, and shuts on them."""
    x, ground = 46, 62
    turn = (0, 4, 38, 57, 62, 34, -3, 0)[min(i, 7)]  # how far its petals have come down, degrees from upright
    high = (20, 40, 48, 50, 50, 54, 58, 54)[min(i, 7)]
    up, down = cos(np.radians(turn)), sin(np.radians(turn))
    inside, round_ = turn > 36, min(1, high / 58)
    edge, shade, body, light, vein = [('ink', 0), ('wine', 1), ('wine', 2), ('wine', 4), ('petal', 3)] if inside else [('ink', 0), ('umbra', 0), ('wine', 0), ('wine', 2), ('wine', 1)]

    def petal(a, long, wide):
        c, s = cos(a), sin(a)
        way = curve((x + 5 * round_ * c, ground + 2 * s), (x + (21 * up * round_ + 17 * down) * c, ground - long * .3 * up - 6 * down + (4 * up + 5 * down) * s), (x + (14 * up * round_ + 31 * down) * c, ground - long * .72 * up - 8 * down + (2 * up + 11 * down) * s), (x + (1.5 * up + 41 * down) * c, ground - long * up - 1 * down + 14 * down * s))
        leaf = ribbon(cel, way, lambda u: wide * (.45 + .55 * round_) * 1.75 * (u + .1) ** .55 * (1 - u) ** .72)
        cel.fill(grow(leaf), *edge)
        cel.fill(leaf, *body)
        cel.fill(rim(leaf, 1, 0) | rim(leaf, 0, 1), *shade)
        cel.fill(rim(leaf, -1, 0) | rim(leaf, 0, -1), *light)
        cel.fill(ribbon(cel, way[3:38], lambda u: 1.6 * (1 - u) + .6) & leaf, *vein)
    if i < 8:
        for ring, wide, long in (((k + .5 for k in range(8)), 11 + 3 * down, high * (1 - .16 * down)), ((k for k in range(8)), 13 + 2 * down, high * (.92 - .3 * down))):
            for a in sorted((pi / 4 * k + .15 for k in ring), key=sin):
                if not (inside and sin(a) < 0 and abs(cos(a)) < .45):  # whoever stands in it is seen
                    petal(a, long, wide)
        if inside:  # its heart, and what it breathes out
            a = np.linspace(0, 2 * pi, 48)
            cel.fill(disc(cel, x, ground - 2, 10, 4.4), 'wine', 0)
            bands(cel, deep(cel, np.stack([x + 9 * np.cos(a), ground - 2 + 3.6 * np.sin(a)], 1), [2.4, 2.4]), [('fel', 0), ('fel', 1), ('fel', 2)], (0, .8, 1.6))
            for k in range(9):
                b = 2 * pi * k / 9 + .3
                foot, tall = (x + 9 * cos(b), ground - 2 + 3.6 * sin(b)), 9 + 5 * (k % 3) / 2
                top = (x + 15 * cos(b), foot[1] - tall)
                cel.fill(ribbon(cel, curve(foot, (foot[0] + 2 * cos(b), foot[1] - tall * .7), top), lambda u: 1.3), 'fel', 1)
                cel.rect(round(top[0]), round(top[1]) - 1, round(top[0]) + 1, round(top[1]), C('fel', 3 if (k + i) % 3 else 2))
    if i > 6:  # it falls apart, petal by petal
        k = (i - 6) / 4.6
        fading(cel, .6 if i == 7 else 0, 3, 5)
        for n, (dx, over, a) in enumerate(((-26, 26, 20), (-15, 42, -35), (-5, 22, 60), (7, 46, 10), (17, 30, -50), (28, 38, 30), (-33, 14, -10), (33, 16, 45))):
            fall = over - 24 * k - 4 * sin(3 * k + n)
            if fall > 0:
                c = np.radians(a + 90 * k)
                way = np.stack([x + dx * (1 + .25 * k) + 7 * (1 - .5 * k) * np.linspace(-1, 1, 20) * cos(c), ground - fall + 7 * (1 - .5 * k) * np.linspace(-1, 1, 20) * sin(c)], 1)
                leaf = ribbon(cel, way, lambda u: 6.4 * (1 - .55 * k) * (u + .06) ** .5 * (1 - u) ** .6 * 1.6)
                if k < .7:
                    cel.fill(grow(leaf), 'ink', 0)
                cel.fill(leaf, 'wine', 2 if k < .5 else 1)
                cel.fill(rim(leaf, -1, -1), 'wine', 4 if k < .4 else 3)


def rot(cel, i, t):
    """It creeps: shoots of rot come up round whoever stands there, lean in, roll their heads and swell until they burst."""
    x, ground = 32, 50
    green = [('mire', 0), ('fel', 0), ('leaf', 3), ('jelly', 3), ('fel', 2), ('fel', 3)]
    if i < 9:
        cel.fill(disc(cel, x, ground - 1, min(24, 9 + 6 * i) - 2 * max(0, i - 5), min(6, 2.4 + 1.4 * i) - .5 * max(0, i - 5)), *green[0])
        cel.fill(disc(cel, x, ground - 1, min(19, 6 + 5 * i) - 2.4 * max(0, i - 5), min(4, 1.4 + i) - .5 * max(0, i - 5)), *green[1])
    shoots = [(-21, -3, 26, 1, 0), (20, -4, 29, -1, .3), (-10, -5, 34, -1, .8), (11, -5, 31, 1, .5), (-15, 2, 19, 1, 1), (15, 2, 21, -1, .7), (-3, 4, 14, 1, 1.5)]
    for dx, dy, high, side, late in shoots:
        grown, gone = np.clip((i + .8 - late) / 3, 0, 1), np.clip((i - 5.6 - late * .6) / 3.4, 0, 1)
        if grown <= 0 or gone >= 1:
            continue
        up = high * (1.06 if grown == 1 and i < 5 else 1) * (1 - .5 * gone)
        stem = curve((x + dx, ground + dy), (x + dx * 1.15, ground + dy - up * .5), (x + dx * .75, ground + dy - up))
        head = curl(*stem[-1], pi / 2 * -1 + side * .5, up * .78, side * 4.6, 1.2, 40)
        way = np.concatenate([stem, head[1:]])
        way = way[:max(8, int(len(way) * grown))]
        shoot = ribbon(cel, way, lambda u: (5 * (1 - .72 * u)) * (1 - .55 * gone))
        cel.fill(grow(shoot), *green[0])
        cel.fill(shoot, *green[2])
        cel.fill(rim(shoot, -1, -1), *green[3])
        if grown == 1 and gone < .3:  # its swollen heart
            bands(cel, ball(cel, *head[-1], (1.8, 2.8, 3.6, 3.6)[min(3, int(i - 3 - late * .4)) if i > 3 else 0]), [green[0], green[3], green[4], green[5]], (0, .8, 1.7, 2.7))
        elif gone:
            for a in (30, 100, 170, 250, 320):
                go = 2 + 9 * gone
                px, py = round(head[-1][0] + go * cos(np.radians(a + 40 * side))), round(head[-1][1] - go * sin(np.radians(a + 40 * side)))
                cel.rect(px, py, px + (gone < .6), py + (gone < .4), C(*green[4 if gone < .5 else 3]))


def wire(cel, i, t):
    """A loop of wire out of the dark behind them: it drops, it draws tight, it sings."""
    x, y = 24, 14 + (0, 5, 7, 7, 7, 7, 7)[min(i, 6)]
    rx, ry = (15, 12, 7.4, 7, 7.2, 8, 9)[min(i, 6)], (6, 4.6, 2.6, 2.4, 2.6, 3, 3.4)[min(i, 6)]
    a = np.linspace(0, 2 * pi, 48)
    loop = np.stack([x + rx * np.cos(a), y + ry * np.sin(a)], 1)
    ring = deep(cel, loop, [1.1, 1.1]) > 0
    behind = (np.arange(cel.h)[:, None] < y - .4) & (np.abs(np.arange(cel.w)[None] - x) < rx - 1.6)
    ring &= ~behind  # the neck it goes round
    for up in (-3, 3):  # its two ends, pulled back
        ring |= deep(cel, curve((x - rx + 1, y), (x - rx - 6, y + up * .4), (2 + i * .6, y + up - 1)), [1, 1]) > 0
    if i < 6:
        cel.fill(move_down(ring) & ~ring, 'iron', 0)
        cel.fill(ring, 'iron', 5 if i in (2, 3) else 4)
    if 1 < i < 7:
        k = (i - 2) / 5
        for b in (-62, -28, 6, 34, 208, 236):
            go = 9 + 9 * ease(k)
            shard(cel, x + go * cos(np.radians(b)), y - go * sin(np.radians(b)) * .8, -b, 6 * (1 - .7 * k), 2 * (1 - .6 * k), tones('hoar5 iron5 iron4'))
    fading(cel, max(0, i - 4) / 3, 2)


def move_down(mask):
    down = np.zeros_like(mask)
    down[1:] = mask[:-1]
    return down


def cuts(many, hot, wide, seed, pace=.62):
    """Cut upon cut through one spot, each a white line, then its own colour, then a hair, then nothing."""
    dice = np.random.default_rng(seed)
    lines = [(180 * ((k * .382) % 1) + 8 * dice.random(), 13 + 13 * dice.random(), 9 * (dice.random() - .5), 9 * (dice.random() - .5), k * pace) for k in range(many)]

    def draw(cel, i, t):
        for a, half, dx, dy, when in lines:
            age = i - when
            if not 0 <= age < 4.4:
                continue
            c, s = cos(np.radians(a)), sin(np.radians(a))
            slide = 2.2 * age
            x, y = cel.w / 2 + dx, cel.h / 2 + dy
            way = line(x - c * (half - slide), y + s * (half - slide), x + c * (half + slide), y - s * (half + slide), 2.4)
            stroke(cel, way, .06 * age, 1, max(wide * (1.1 - .3 * age), 1), hot if age < 1.2 else hot[1:] if age < 2.6 else hot[2:], .6, both=True, cool=.3)
    return draw


def unseen_cut(cel, i, t):
    """Nothing; a glint; one hair of light from shoulder to hip; then it opens."""
    x, y = 28, 28
    a, b = (8, 9), (49, 46)
    dark = tones('ink0 umbra0 umbra1 red1 red2')
    if i == 0:
        for j in range(4):
            shard(cel, a[0] + 3 * cos(pi / 2 * j), a[1] + 3 * sin(pi / 2 * j), 90 * j, 6, 1.6, tones('hoar5 iron5'))
        stroke(cel, line(*a, x, y), 0, 1, 1, tones('hoar5 iron5'), both=True)
    elif i < 6:
        wide = (0, 3, 9, 8, 5, 2.4)[i]
        stroke(cel, line(a[0] + 1.6 * (i - 1), a[1] + 1.5 * (i - 1), *b, 3), 0, 1, wide + 3.4, tones('hoar5 red3 red2') if i < 3 else tones('red3 red2 red1'), .55, both=True, cool=.2)
        if i > 1:
            stroke(cel, line(a[0] + 4 + 1.6 * (i - 1), a[1] + 3.7 + 1.5 * (i - 1), b[0] - 4, b[1] - 3.7, 3), 0, 1, wide, dark[:3], .55, both=True, cool=0)
    if 1 < i < 9:
        k = (i - 2) / 7
        for k0, (px, py, side) in enumerate(((17, 17, 1), (24, 23, -1), (31, 30, 1), (37, 36, -1), (43, 41, 1))):
            go = side * (5 + 13 * ease(k))
            shard(cel, px + go * .67, py - go * .74, -48 if side > 0 else 132, 8 * (1 - .7 * k), 2.8 * (1 - .7 * k), tones('red3 red2 red1') if k0 % 2 else tones('hoar5 red3 red2'))


SPELLS = {
    'soul_rend': strip(56, 78, 10, soul_rend, fps=16, at=[28, 52], ground=14, strikes=3),
    'harvest': strip(92, 72, 11, harvest, fps=16, at=[46, 46], ground=14, way='side', strikes=3),
    'tomb_spears': strip(88, 80, 10, tomb_spears, fps=15, at=[44, 50], ground=14, strikes=2),
    'bone_cage': strip(72, 68, 11, bone_cage, fps=16, at=[36, 44], ground=14, strikes=2),
    'bloom': strip(92, 76, 11, bloom, fps=16, at=[46, 48], ground=14, strikes=5),
    'rot': strip(64, 60, 10, rot, fps=14, at=[32, 36], ground=14, strikes=2),
    'wire': strip(48, 40, 8, wire, fps=18, at=[24, 28], way='side', strikes=2),
    'thousand_cuts': strip(56, 56, 12, cuts(15, tones('hoar5 red3 red2 red1'), 4, 3), fps=20, at=[28, 28], strikes=2),
    'hundred_cuts': strip(64, 64, 12, cuts(11, tones('hoar5 flame4 gilt3 gilt2 gilt1'), 7, 8, .8), fps=20, at=[32, 32], strikes=2),
    'unseen_cut': strip(56, 56, 9, unseen_cut, fps=20, at=[28, 28], way='side', strikes=2),
}
