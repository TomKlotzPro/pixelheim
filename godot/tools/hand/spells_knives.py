"""The rogue's own effects. The assassin's are one line of light in the dark: few pixels, exactly placed, a beat, and then what
was cut comes apart. The trickster's are a show: smoke with a colour in it, cards, mirrors, knives that turn on their own and
gold at the end of it. See spells.py for how a family is shown and packed; `t` goes from 0 to 1.
"""
from math import cos, hypot, pi, radians, sin
import numpy as np
from kit import C, INK, grow, move
from spells_blows import line, shard, stroke, tones
from spells_dark import cloud, curl, cut, disc, rag, ribbon, rim, strip, wisps

TAU = 2 * pi
WHITE, PALE, VIOLET, NIGHT = tones('hoar5 umbra4 umbra2 umbra0')
OPENED = [C('hoar', 5), C('red', 2), C('red', 1)]
WET = C('red', 0)
GOLD = tones('flame4 crown4 crown3 crown2')
# the smoke a showman carries: its dark, its body, its light
PLUM = (('shroud', 1), ('shroud', 3), ('shroud', 4))
GRAPE = (('umbra', 0), ('votive', 1), ('votive', 3))
ROSE = (('wine', 0), ('wine', 2), ('wine', 4))


def ease(t):
    return 1 - (1 - min(1, max(0, t))) ** 2


def lit(cel, ends, a=0., b=1., wide=1., code=WHITE, dark=NIGHT, bow=0):
    """A line of light, from `a` to `b` of the way between its ends, and a pixel of the dark it is drawn on under it: pale on
    snow or grass it would be lost."""
    if b <= a:
        return
    mask = stroke(cel, line(*ends, bow), max(0, a), min(1, b), wide, [code], .5, both=True, cool=0)
    if dark is not None:
        cel.c = np.where(move(mask, 0, 1) & ~cel.a, dark, cel.c)


def star(cel, x, y, long, short, code=WHITE, dark=NIGHT):
    """A glint: two spindles crossed at a slant, one long and one short."""
    for a, far in ((-24, long), (62, short)):
        c, d = cos(radians(a)) * far, sin(radians(a)) * far
        lit(cel, (x - c, y - d, x + c, y + d), wide=min(2.4, .4 * far), code=code, dark=dark)


def parted(cel, x0, y0, x1, y1, k, codes, wide=2., slip=3.):
    """A line cut in two that comes apart, `k` of the way: each half slides out along it and off it, the one up, the other down."""
    dx, dy = x1 - x0, y1 - y0
    long = hypot(dx, dy)
    nx, ny = dy / long, -dx / long
    for s, a, b in ((-1, .0 + .1 * k, .48 - .3 * k), (1, .52 + .3 * k, 1. - .1 * k)):
        go, off = s * 3 * k, -s * slip * k
        ends = tuple(v + d for v, d in zip((x0, y0, x1, y1), (dx / long * go + nx * off, dy / long * go + ny * off) * 2))
        lit(cel, ends, a, b, max(1, wide * (1 - k)), codes[min(int(k * len(codes)), len(codes) - 1)])


def drops(cel, i, falls):
    """What falls from a cut: (x, y, how late, how far) each, two pixels tall, then one."""
    for x, y, late, far in falls:
        k = (i - late) / 5
        if 0 <= k < 1:
            top = round(y + far * k * k)
            cel.rect(x, top, x, top + (1 if k < .7 else 0), OPENED[1])
            cel.dot(x, top + (2 if k < .7 else 1), WET)


# ---- the assassin: one line ----
def hush(cel, i, t):
    """Deathblow: a glint, a line as long as a breath at the height of the throat, nothing for a beat, then it was cut all along."""
    x, y, ends = 27, 17, (1, 21, 54, 13)
    if i == 0:
        star(cel, 6, 20, 6, 3)
    elif i < 4:
        lit(cel, ends, 0, (0, .62, 1, 1)[i], (0, 1, 2.6, 1)[i])
    else:
        k = (i - 4) / 5
        if i < 7:
            lit(cel, ends, .22 + .05 * (i - 4), .78 - .05 * (i - 4), 1.6, OPENED[min(i - 3, 2)], WET)
        parted(cel, *ends, k, (WHITE, WHITE, PALE, VIOLET), 2.6, 5)
        drops(cel, i, ((x - 4, y + 3, 4, 13), (x + 3, y + 2, 5, 15), (x + 8, y + 1, 5, 10)))


def artery(cel, i, t):
    """Killing Blow: a needle of light to one point, and the one thread it lets out."""
    x, y = 19, 17
    if i < 3:
        lit(cel, (1, 2, x, y), (0, .2, .55)[i], (.6, 1, 1)[i], (1, 2.2, 1)[i])
    if 1 < i < 5:
        star(cel, x, y, (0, 0, 9, 6, 3)[i], (0, 0, 5, 3, 1)[i])
    if i > 2:
        head, tail = min(1, .34 + .22 * (i - 3)), max(0, (i - 5) * .2)
        u = np.linspace(tail, head, 60)
        for n, v in enumerate(u):  # it comes apart into beads as it falls
            if i > 5 and int(v * 13 + .5) % (3 if i < 7 else 2) == 0:
                continue
            px, py = round(x + 1 + 17 * v), round(y - 25 * v * (1 - v) + (9 + 2 * (i - 3)) * v * v)
            cel.dot(px, py, OPENED[1])
            if v > head - .16 and i < 7:
                cel.dot(px, py - 1, OPENED[1])
        cel.c = np.where(move(cel.c == OPENED[1], 0, 1) & ~cel.a, WET, cel.c)
        drops(cel, i, ((x + 1, y + 3, 4, 12), (x + 10, y, 6, 14)))


ROUND_THEM = ((2, 39), (16, 44), (36, 43), (49, 33), (49, 18), (38, 8), (22, 7), (11, 14), (13, 22), (22, 23), (28, 21))


def seeker(cel, i, t):
    """Throatseeker: a line that goes all the way round whoever it is for, behind the shoulder, and comes to the throat by itself."""
    p = np.array(ROUND_THEM, float)
    far = np.concatenate([[0], np.cumsum(np.hypot(*np.diff(p, axis=0).T))])

    def path(u, out=0):
        s = np.clip(u, 0, 1) * far[-1]
        w = np.linspace(-9, 9, 7)
        return (np.mean([np.interp(np.clip(s + d, 0, far[-1]), far, p[:, 0]) for d in w], 0), np.mean([np.interp(np.clip(s + d, 0, far[-1]), far, p[:, 1]) for d in w], 0))
    head = (.24, .5, .74, .92, 1, 1, 1, 1, 1, 1)[i]
    tail = max(0, head - .42) if i < 5 else (.7, .82, .92, 1, 1)[i - 5]
    if head - tail > .05:
        m = stroke(cel, path, tail, head, 3 if i < 5 else 1.4, [WHITE, PALE, VIOLET, NIGHT], .86, both=True, cool=1.3, bands=(.75, 1.02, 1.3))
        cel.c = np.where(move(m, 0, 1) & ~cel.a, NIGHT, cel.c)
    x, y = 28, 21
    if i in (4, 5):
        star(cel, x, y, (11, 6)[i - 4], (6, 3)[i - 4])
    if i > 5:
        parted(cel, x - 12, y + 3, x + 12, y - 3, (i - 5) / 5, (OPENED[0], OPENED[1], OPENED[2]), 2.4, 3)
        drops(cel, i, ((x - 2, y + 3, 5, 14), (x + 4, y + 2, 6, 12)))


def tear(cel, i, t):
    """Shadowstep: a fold of the dark comes down across them, one bright edge to it, and goes to rags."""
    x, y = 24, 25
    if i < 5:
        a = np.linspace(radians(-150 + 14 * i), radians((-20, 48, 58, 62, 64)[i]), 40)
        r = 17
        fold = ribbon(cel, np.stack([x - 3 + r * np.cos(a), y + r * 1.05 * np.sin(a)], 1), lambda v: (9, 13, 11, 8, 5)[i] * sin(pi * min(1, .06 + .94 * v)) ** .7, across=(-1, .2))
        cel.fill(fold, 'gloom', 0)
        cel.fill(rim(fold, -1, 0) | rim(fold, 0, 1), 'umbra', 1)
        cel.c = np.where(rim(fold, 1, 0) | rim(fold, 1, -1) | rim(fold, 0, -1), (PALE, WHITE, WHITE, PALE, VIOLET)[i], cel.c)
    if i > 2:
        wisps(cel, ((13, 32, .3, 12, 4.4, 0), (22, 38, 1.4, 14, 5, .04), (32, 34, 2.4, 13, 4.6, .02), (36, 22, .8, 11, 4, .1), (15, 18, 2, 10, 3.6, .12)), (i - 3) / 6, 10, ('gloom', 0), ('umbra', 1))


def noose(cel, i, t):
    """Garrote: a loop of wire comes down over the head from behind, both hands draw, and it sings."""
    x, back = 24, C('silver', 0)
    y = (7, 12, 17, 18, 18, 18, 19, 21)[i]
    rx, ry = ((13, 5), (11, 4), (7.5, 2.4), (4.4, 1.2), (4.4, 1.2), (4.4, 1.2), (5.4, 1.8), (6.4, 2.2))[i]
    code = (PALE, PALE, WHITE, WHITE, WHITE, PALE, C('silver', 1), C('silver', 0))[i]
    a = np.linspace(0, TAU, 90)
    if i < 7:
        for part, tone in ((np.sin(a) <= .1, back), (np.sin(a) >= -.1, code)):
            for px, py in zip(x + rx * np.cos(a[part]), y + ry * np.sin(a[part])):
                cel.dot(round(px), round(py), tone)
    sing = (0, 0, 0, 1, -1, 1, 0, 0)[i]
    for s, up in ((-1, 5), (1, -3)):  # one hand high, the other low: it is drawn across, not hung
        slack = (4, 3, 1, 0, 0, 0, 3, 6)[i] * s
        lit(cel, (x + s * rx, y, x + s * 22, y - up + sing), 0, 1 if i < 6 else .75 if i == 6 else .4, 1, code, NIGHT, slack)
    if i < 7:
        cel.c = np.where(move(cel.c == code, 0, 1) & ~cel.a, NIGHT, cel.c)
    if i in (3, 4):
        star(cel, x, y, (10, 5)[i - 3], (6, 3)[i - 3])


CUTS = ((-27, -15, 29), (41, -13, 28), (-33, 5, 32), (36, 3, 32), (-22, 15, 28), (46, 14, 27), (-36, -5, 32), (31, -5, 33), (-29, 23, 21), (39, 22, 21), (-6, 0, 35))  # its slant, how far off the middle, half its length: a lattice, then the one across it


def thousand_cuts(cel, i, t):
    """Thousand Cuts: straight lines of light, one after the other, each exactly where it goes; they hang there, a beat; the last
    goes across them all, and all of them open at once."""
    x, y = 36, 32
    for n, (slant, off, half) in enumerate(CUTS):
        last = n == len(CUTS) - 1
        a, born = radians(slant), 7 if last else n * .5
        cx, cy = x - sin(a) * off, y + cos(a) * off * .9
        ends = (cx - cos(a) * half, cy - sin(a) * half * .9, cx + cos(a) * half, cy + sin(a) * half * .9)
        if n % 4 > 1:
            ends = ends[2:] + ends[:2]
        if i < 8:
            age = i - born
            if age >= 0:
                lit(cel, ends, 0, 1 if last else .55 + .5 * age, 3.4 if last else 1 if age >= 1 else 2.2, WHITE if age < 1.5 else PALE, NIGHT if i > 5 else None)
        elif i == 8:
            lit(cel, ends, wide=3, code=OPENED[1], dark=WET)
            lit(cel, ends, .08, .92, 1, WHITE, None)
        else:
            parted(cel, *ends, (i - 8 + .16 * (n % 3)) / 6, (OPENED[1], OPENED[1], OPENED[2]), 2.6, 7)
    if i > 8:
        drops(cel, i, tuple((x + dx, y + dy, 8 + n % 3, 20) for n, (dx, dy) in enumerate(((-13, 2), (-6, 8), (2, -1), (9, 6), (15, -2), (-1, 11)))))


STEPS = ((-46, 9), (21, -27), (37, 14), (-27, -13), (-14, 28), (45, -12), (-40, -20), (9, 21), (-6, -31), (29, 27), (-44, 22))


def whisper(cel, i, t):
    """Where the hero went: one line all over the ground round them, from foe to foe to foe, seen when it is over."""
    x, y = 48, 40
    p = np.array(STEPS, float) + (x, y)
    legs = len(p) - 1
    for n in range(legs):
        age = i - n * .55
        if age < 0:
            continue
        ends = (*p[n], *p[n + 1])
        if i < 8:
            lit(cel, ends, 0, .6 + .5 * age, 1.8 if age < 1 else 1, WHITE if age < 1.6 else PALE if age < 3 else VIOLET, None)
        else:
            parted(cel, *ends, (i - 7) / 4, (PALE, VIOLET, C('umbra', 1)), 1, 3)


def passing(cel, i, t):
    """Dance of Knives, between two of them: the dark going by, the edge it carries and its rags."""
    x = 7.5
    u = np.linspace(0, 1, 20)
    for k, (side, long, wide) in enumerate(((-3, 26, 4.6), (3, 23, 4.6), (0, 32, 6))):
        sway = np.sin(TAU * (u * .9 - t) + k * 2.2) * 1.8 * u
        m = ribbon(cel, np.stack([x + side * (1 - .6 * u) + sway, 7 + long * u], 1), lambda v: wide * (1 - v) ** .7 * min(1, .3 + 4 * v))
        cel.fill(m, 'gloom', 0)
        cel.fill(rim(m, -1, 0), 'umbra', 1)
    lit(cel, (x, 1, x, 17), 0, 1, 2.4, WHITE, None)


def passed(cel, i, t):
    """Dance of Knives: the line they were passed through by, which waits for the last of them before it opens."""
    ends = (3, 24, 52, 7)
    if i < 8:
        lit(cel, ends, 0, (.7, 1)[min(i, 1)], (3, 2.4, 1)[min(i, 2)], WHITE if i < 2 else PALE)
        if i > 1:
            lit(cel, ends, (i - 2) * .17, (i - 2) * .17 + .2, 2, WHITE, None)
    else:
        k = (i - 8) / 7
        if i == 8:
            lit(cel, ends, wide=5, code=OPENED[1], dark=WET)
            lit(cel, ends, .06, .94, 2.4, WHITE, None)
        else:
            parted(cel, *ends, k, (OPENED[0], OPENED[1], OPENED[2]), 4, 7)
            for a, far in ((-19, 25), (-60, 17), (20, 19), (161, 23), (120, 16), (200, 18)):
                go = far * ease(k * 1.4)
                shard(cel, 27.5 + cos(radians(a)) * go, 15.5 + sin(radians(a)) * go, a, max(6 * (1 - k), 1.5), 1.6, [WHITE if i < 10 else OPENED[1] if i < 13 else OPENED[2]])


# ---- the poisoner's last flask ----
def flask(cel, i, t):
    """A round flask turning over in the air, what it holds lying to its low side."""
    x, y, a = 9.5, 9.5, TAU * t
    ux, uy = sin(a), -cos(a)
    neck = cut(cel, [(x + ux * s + uy * w, y + uy * s - ux * w) for s, w in ((2, -1.5), (6.4, -1.5), (6.4, 1.5), (2, 1.5))])
    cork = cut(cel, [(x + ux * s + uy * w, y + uy * s - ux * w) for s, w in ((5.6, -1.6), (8.2, -1.3), (8.2, 1.3), (5.6, 1.6))])
    body = disc(cel, x - ux * 1.4, y - uy * 1.4, 4.9)
    cel.fill(grow(body | neck | cork), 'ink', 0)
    cel.fill(body | neck, 'ice', 3)
    cel.fill(body & (np.arange(cel.h)[:, None] + .5 > y - uy * 1.4 - .4), 'jelly', 3)
    cel.fill(rim(body, 1, 1) & (np.arange(cel.h)[:, None] + .5 > y - uy * 1.4 - .4), 'jelly', 2)
    cel.fill(cork, 'tan', 2)
    cel.fill(disc(cel, x - ux * 1.4 - 1.8, y - uy * 1.4 - 2, 1.3, 1), 'ice', 5)


VAPOUR = (('gel', 1), ('gel', 3), ('gel', 4))
SICK = (('gel', 2), ('gel', 4), ('gel', 5))
BANK = ((-35, -3, 6), (34, -4, 6.6), (-26, -8, 8), (25, -9, 8.4), (-15, -12, 9), (13, -13, 9.6), (-2, -15, 10), (-19, -3, 7.6), (18, -3, 8), (0, -5, 9.6), (-9, -2, 7), (9, -1, 6.6))
STRANDS = ((14, 44, .3, 25, 6, .05), (25, 40, 1.4, 30, 7, 0), (37, 36, 2.3, 31, 7.4, .08), (50, 34, .8, 34, 8, .02), (61, 37, 3, 31, 7.4, .1), (72, 41, 1.9, 29, 7, .04), (83, 45, .2, 24, 6, .12))  # see wisps


def venom_mist(cel, i, t):
    """Venom Mist: the glass goes, and what was in it gets up: a bank of it along the ground, then long strands that climb."""
    x, ground = 48, 56
    if i < 4:
        for n, (a, far) in enumerate(((-160, 30), (-128, 29), (-98, 34), (-70, 31), (-40, 31), (-15, 29))):
            go = far * ease((i + 1) / 4)
            shard(cel, x + cos(radians(a)) * go, ground - 8 + sin(radians(a)) * go + 1.2 * i * i, a + 50 * i, 6 - i, 2.6, [C('ice', 5), C('ice', 3)])
    if i > 1:
        wisps(cel, STRANDS, (i - 2) / 8, 17, SICK[1], SICK[2], SICK[0])
    if i < 8:  # it swells, then settles back into the ground
        wide, grown, sinks = (.42, .72, .9, .98, 1, 1.02, 1.04, 1.05)[i], (.72, 1, 1.04, 1, .96, .9, .84, .78)[i], (0, 0, 0, 2, 5, 8, 11, 13.5)[i]
        bank = type(cel)(cel.w, cel.h)
        cloud(bank, [(x + px * wide, ground + 1 + py * (.7 + .3 * wide) + sinks, r * grown) for px, py, r in BANK], tuple(C(*c) for c in SICK) + (0,))
        bank.c = np.where(np.arange(cel.h)[:, None] > ground + 6 - .004 * (np.arange(cel.w)[None, :] - x) ** 2, -1, bank.c)
        cel.put(bank, 0, 0)


def venom_curl(cel, i, t):
    """What the mist sends up here and there while it lies: it swells out of the ground, and three strands of it climb."""
    if i < 5:
        r = (.6, .95, 1, .8, .5)[i]
        cloud(cel, [(16 + px, 31 - py * r, w * r) for px, py, w in ((-7, 1, 4.4), (7, 1, 4.6), (-3, 4, 5.4), (4, 3.4, 5))], tuple(C(*c) for c in SICK) + (0,))
    if i > 1:
        wisps(cel, ((9, 23, .4, 17, 5, .04), (17, 21, 1.7, 21, 6, 0), (24, 24, 2.8, 16, 4.6, .1)), (i - 2) / 8, 11, SICK[1], SICK[2], SICK[0])


# ---- the craft's bandage ----
def bandage(cel, i, t):
    """Patch Up: linen, three turns of it from the hip to the shoulder, pulled tight, tied, and the roll goes back in the bag."""
    x, snug = 15.5, 11 - (i > 5)
    for n, y in enumerate((29, 23.5, 18)):
        k, gone = min(1, (i + 1.2 - 1.8 * n) / 1.8), max(0, (i - 8 - n) / 3)
        if k <= 0 or gone >= 1:
            continue
        v = np.linspace(0, k, 24)
        way = np.stack([x + .5 + snug * (2 * v - 1), y + 3 - 6 * v + 1.6 * np.sin(pi * v)], 1)
        m = ribbon(cel, way, lambda b: 4.4 * (1 - gone))
        cel.c = np.where(move(m, 0, 1) & ~cel.a, C('ivory', 0), cel.c)
        cel.fill(m, 'ivory', 4)
        cel.fill(rim(m, 0, 1), 'ivory', 2)
        if k < 1:  # the end in the hand
            px, py = way[-1]
            loose = ribbon(cel, curl(px, py, -.5, 11, -1.5 + .5 * i), lambda b: 3.4 * (1 - .5 * b))
            cel.fill(loose, 'ivory', 4)
            cel.fill(rim(loose, 1, 1), 'ivory', 2)
    if 5 < i < 9:
        for ax, ay in ((6, -5), (5, 4)):
            lit(cel, (x + 6, 17, x + 6 + ax, 17 + ay + i - 6), 0, 1, 2, C('ivory', 4), C('ivory', 0))


def mending(cel, i, t):
    """While it holds: a few threads of warm light that go up either side."""
    for x, lag, high, code in ((4, 0, 21, 'leaf5'), (26, .37, 23, 'leaf5'), (8, .62, 17, 'ivory4'), (23, .85, 18, 'ivory4')):
        u = (t + lag) % 1
        px, py = round(x + 1.4 * sin(TAU * (u + lag))), round(31 - high * u)
        long = (3, 4, 3, 2)[int(u * 4)]
        tone, = tones(code)
        cel.rect(px, py - long + 1, px, py, tone)
        cel.dot(px, py + 1, C('leaf', 3))


# ---- steel ----
def knife(cel, x, y, ux, uy, size=1., grip=('wine', 1), guard=('gilt', 3), lined=INK):
    """A throwing knife, its guard at (x, y), pointing along (ux, uy): shorter than 1, it is seen more from its end."""
    long = max(hypot(ux, uy), .01)
    nx, ny = -uy / long, ux / long
    side = 1 if -nx - ny > 0 else -1  # the face the light is on

    def of(*pts):
        return cut(cel, [(x + .5 + (ux * a + nx * b) * size, y + .5 + (uy * a + ny * b) * size) for a, b in pts])
    blade = of((0, -1.7), (5.6, -1.6), (9.6, 0), (5.6, 1.6), (0, 1.7))
    hilt, cross = of((-5.4, -1.1), (-.6, -1.1), (-.6, 1.1), (-5.4, 1.1)), of((-1, -2.6), (.5, -2.6), (.5, 2.6), (-1, 2.6))
    if lined is not None:
        cel.c = np.where(grow(blade | hilt | cross), lined, cel.c)
    cel.fill(blade, 'silver', 2)
    cel.fill(of((0, 0), (9.6, 0), (5.6, 1.6 * side), (0, 1.8 * side)) & blade, 'silver', 4)
    cel.fill(hilt, *grip)
    cel.fill(cross, *guard)


def turned(k, x, y, rx, ry, a):
    """A place on a ring seen from above and a little before, and the way it goes there (shorter where it comes at you)."""
    return x + rx * cos(a), y + ry * sin(a), -sin(a), ry / rx * cos(a)


def ribbons(cel, x, y, rx, ry, a, long, wide, tone):
    """The streamer a knife draws behind it along the ring, from `a` back: a gold hem on its upper edge."""
    s = np.linspace(0, long, 26)
    m = ribbon(cel, np.stack([x + .5 + rx * np.cos(a - s), y + .5 + ry * np.sin(a - s)], 1), lambda v: wide * (1 - v) ** .8, .4)
    cel.c = np.where(move(m, 0, 1) & ~cel.a, C(tone[0], 0), cel.c)
    cel.fill(m, *tone)
    cel.fill(rim(m, 0, -1), 'gilt', 3)


HORSES = 6


def carousel(cel, i, t):
    """Carnival of Blades: six knives going round on their own, up and down as they go like the horses of the fair, a streamer
    behind each. The far ones are laid first; every other one is dressed alike, so a third of a turn is the whole loop."""
    x, y, rx, ry = 47.5, 35, 38, 21
    going = []
    for k in range(HORSES):
        a = TAU * (k / HORSES + t / 3)
        going.append((sin(a), a, k % 2, 3 * sin(TAU * (t + k / 2))))
    for near, a, odd, rise in sorted(going):
        ribbons(cel, x, y + rise, rx, ry, a - .2, .62, 5, ('votive', 1) if odd else ('madder', 1))
        knife(cel, *turned(0, x, y + rise, rx, ry, a), 1.26 + .22 * near, ('gloom', 1) if odd else ('wine', 1))


def carousel_out(cel, i, t):
    """It opens: the knives leave the hero's hands, wind out along one spiral and find their ring."""
    x, y = 47.5, 35
    k = ease((i + 1) / 7)
    going = sorted((sin(TAU * n / HORSES + 2.3 * k), TAU * n / HORSES + 2.3 * k, n % 2) for n in range(HORSES))
    if i < 3:
        star(cel, 47, 33, (17, 12, 6)[i], (10, 7, 3)[i], GOLD[i], C('crown', 1))
    for near, a, odd in going:
        rx, ry = 8 + 30 * k, 5 + 16 * k
        if i < 8:
            ribbons(cel, x, y, rx, ry, a - .1, 1.5 * (1 - k) + .5, 4.4 * (1.15 - k) + 1.4, ('votive', 1) if odd else ('madder', 1))
        if i < 6:
            knife(cel, *turned(0, x, y, rx, ry, a), .8 + .5 * k, ('gloom', 1) if odd else ('wine', 1))


def knife_fan(cel, i, t):
    """Fan of Knives: a wheel of them that opens, every one point first, the line it draws behind it."""
    x, y = 47.5, 40
    r = (7, 19, 28, 33, 35.5, 36.6, 37.4)[min(i, 6)]
    for n in range(12):
        a = TAU * n / 12 + .13
        out = r - (n % 3) * 2.4
        px, py = x + cos(a) * out, y + .8 * sin(a) * out
        if 0 < i < 5:
            back = (0, 12, 13, 9, 5)[i]
            lit(cel, (px - cos(a) * back, py - sin(a) * .8 * back, px, py), 0, 1, 1.6, C('silver', 3), C('silver', 0))
        if i < 7:
            knife(cel, px, py, cos(a), sin(a) * .9, (.72, .9, .95, .95, .92, .82, .64)[i])
        elif (n + i) % 2:
            lit(cel, (px + cos(a) * 4, py + sin(a) * 3, px + cos(a) * 7, py + sin(a) * 5.4), code=C('silver', 3), dark=C('silver', 0))


def knife_spin(cel, i, t):
    """Ricochet: a knife turning over and over as it crosses, half a wheel of light behind its point."""
    x, y, a = 11.5, 11.5, TAU * t
    s = np.linspace(.2, 2.2, 24)
    m = ribbon(cel, np.stack([x + .5 + 9 * np.cos(a - s), y + .5 + 9 * np.sin(a - s)], 1), lambda v: 2.6 * (1 - v), .4)
    cel.c = np.where(m, C('silver', 3), cel.c)
    knife(cel, x - cos(a) * 1.6, y - sin(a) * 1.6, cos(a), sin(a), .98)


def nick(cel, i, t):
    """Where it bounces: steel on something harder than it expected, and three sparks the way it leaves."""
    x, y = 10, 13
    if i < 3:
        star(cel, x, y, (7, 5, 2)[i], (6, 4, 2)[i], WHITE, C('crown', 1))
    for a, far, long in ((-52, 13, 6), (-14, 12, 5), (-96, 11, 4), (28, 9, 4)):
        go = 2 + far * ease((i + .6) / 5)
        shard(cel, x + cos(radians(a)) * go, y + sin(radians(a)) * go, a, max(long * (1 - i / 6), 1.4), 1.8 if i < 2 else 1, [GOLD[min(i, 3)]])


def falling_knife(cel, i, t):
    """Jackpot's rain: a knife coming down point first and the air it splits."""
    for x, y, long, code in ((5, 3 + 4 * i, 9, C('mist', 4)), (11, 13 - 3 * i, 9, GOLD[2]), (8, 1, 17 - 2 * i, GOLD[1])):
        cel.line(x, y, x, y + long, code)
    knife(cel, 8, 33, 0, 1, 1.05)


def knife_stuck(cel, i, t):
    """It stands in the ground: it shivers, its dust settles, then it goes, from its handle down."""
    ground = 27
    lean = (.42, -.06, .3, .08, .2)[min(i, 4)]
    if i < 10:
        knife(cel, 12 - lean * 9, ground - 8, lean, 1, 1)
    else:
        lit(cel, (12 - lean * (13 - i) * 2, ground - (13 - i) * 3, 12, ground), code=C('silver', 3), dark=C('silver', 0))
    cel.c = np.where(np.arange(cel.h)[:, None] > ground, -1, cel.c)
    cel.fill(disc(cel, 12.5, ground + .5, 4.2, 1.4) & ~cel.a, 'soil', 1)
    if i < 5:
        for s, far in ((-1, 7), (1, 8)):
            u = i / 5
            cel.fill(disc(cel, 12.5 + s * (2 + far * ease(u)), ground - 1 - 3 * u, 2.8 * (1 - .7 * u)), 'soil', 4)


# ---- the wire ----
def wire_run(cel, i, t):
    """Tripwire on its way: a hook, low and quick, and the wire it runs out behind it."""
    x = 7
    lit(cel, (x, 7, x + (0, 1, 0, -1)[i], 27), code=PALE, dark=None)
    lit(cel, (x, 9 + 5 * i, x, 13 + 5 * i), code=WHITE, dark=None)
    cel.map(x - 3, 1, ('...w...', '..wwd..', '.wwwwd.', '.wd.wd.', '..kGk..', '..kGk..', '...k...'), {'w': C('silver', 4), 'd': C('silver', 1), 'k': C('gloom', 0), 'G': C('gilt', 3)})
    cel.c = np.where(move(cel.a, 1, 0) & ~cel.a, NIGHT, cel.c)


def tripwire(cel, i, t):
    """It pulls straight at the height of a shin between its two pegs, somebody finds it, and it goes off like a bow string."""
    ground, y, a, b = 34, 28, 7, 56
    if i < 9:
        down = (4, 0, 0, 0, 0, 0, 1, 3, 6)[i]
        for x, s in ((a, 1), (b, -1)):
            cel.map(x - 2, ground - 10 + down, (('.wo..', '.wo..', '.woo.', '.woo.', '..wo.', '..wo.', '..wo.', '..wo.', '...w.', '...w.')[:10 - down]), {'w': C('oak', 4), 'o': C('oak', 2)}, flip=s > 0)
        cel.outline()
    if i < 3:
        lit(cel, (a + 1, y - 1, b - 1, y - 1), wide=1, code=(PALE, WHITE, WHITE)[i], dark=NIGHT, bow=(-5, 0, 0)[i])
        if i:
            star(cel, (20, 42)[i - 1], y - 1, 4, 2)
    elif i == 3:
        for p, q in (((a + 1, y - 1), (32, y + 2)), ((32, y + 2), (b - 1, y - 1))):
            lit(cel, (*p, *q), wide=2.4)
        star(cel, 32, y + 1, 8, 5)
    elif i < 8:
        for x, s in ((a + 1, 1), (b - 1, -1)):
            tx, ty, bow = ((11, -17, 3), (17, -10, 6), (15, 0, 6), (12, 6, 3))[i - 4]
            lit(cel, (x, y - 1, x + s * tx, y - 1 + ty), code=WHITE if i < 6 else PALE, bow=-s * bow)
    if i > 2:
        k = (i - 3) / 6
        for dx, far, r in ((-9, -14, 3), (9, 14, 3), (-5, -8, 4), (6, 9, 4), (-1, -3, 4.6), (2, 4, 4)):
            m = disc(cel, 32 + dx + far * ease(k), ground - 1 - 2.4 * k, r * 1.3 * (1 - k) ** .7, r * .8 * (1 - k) ** .7)
            cel.fill(m, 'soil', 4)
            cel.fill(rim(m, 1, 1), 'soil', 2)
            cel.fill(rim(m, -1, -1), 'soil', 5)


# ---- the show ----
def scrolls(cel, x, y, r, s, many, flat=.56, swirl=1.15, long=27, wide=11, tint=(GRAPE, PLUM, GRAPE, ROSE), phase=0.):
    """Coloured smoke that rolls out along the ground in a ring round (x, y), every scroll leaning on the one before it; a
    second row of them within, a little behind."""
    rows = [(k, 1., 1.) for k in range(many)] + [(k + .5, .62, .72) for k in range(many)]
    for k, near, size in sorted(rows, key=lambda one: one[1] * sin(TAU * one[0] / many + phase)):
        a, n = TAU * k / many + phase, int(k * 2)
        out = r * near * (1 + .1 * (n % 3 - 1))
        px, py = x + cos(a) * out, y + flat * sin(a) * out
        toward = np.arctan2(flat * sin(a + swirl), cos(a + swirl))
        u = min(1, s + (.12 if near < 1 else 0))
        rag(cel, curl(px, py - 7 * u, toward, size * long * (.6 + .5 * u) * (1 + .12 * (n % 2)), (4.3 if n % 2 else 5) * (.62 + .45 * u)), size * wide * (1 - .1 * (n % 3)) * min(1, .6 + 2 * u) * (1 - u) ** .7, *tint[n % len(tint)])


def veil(cel, i, t):
    """Smoke Veil: it leaves the hero's feet all the way round, low, in three colours, and rolls over whoever is there."""
    s = i / 9
    scrolls(cel, 47.5, 44, 6 + 27 * ease(s * 1.5), s, 9, phase=.5 * s)


def veiled(cel, i, t):
    """Whoever it takes: smoke that goes round and round their head, and they look the wrong way."""
    s = i / 8
    x, y, k = 20, 15 - 4 * s, (1 - max(0, s - .35) / .65) ** .7
    rings = []
    for late, tone, rise, rx in ((0, GRAPE, 0, 14), (pi, ROSE, 1, 14), (1.7, PLUM, 8, 11), (1.7 + pi, GRAPE, 7, 11)):
        a = late + 5.2 * s + np.linspace(0, 2.3, 40)
        rings.append((np.sin(a).mean(), np.stack([x + (rx + 2 * s) * np.cos(a), y + rise + 5 * np.sin(a)], 1), tone))
    for _, way, tone in sorted(rings, key=lambda one: one[0]):
        rag(cel, way[::-1], 6.4 * k * min(1, .5 + 2 * s), *tone)


def trailing(cel, i, t):
    """What clings to the heels of who it hurries: it rolls out from under them on both sides, one after the other."""
    for s, lag, tone in ((-1, 0, GRAPE), (1, .5, PLUM), (1, 0, ROSE), (-1, .5, GRAPE)):
        u = (t + lag + (.12 if tone is ROSE else 0)) % 1
        rag(cel, curl(20 + s * (2 + 5 * u), 22 - 3 * u, pi + .1 if s < 0 else -.1, 9 + 10 * u, -s * (1.4 + 3.4 * u)), 6.4 * sin(pi * min(1, .1 + .95 * u)) ** .7, *tone)


FLASHES = ((-28, 38, 27, 6), (152, 34, 22, 5), (-98, 33, 18, 5), (64, 34, 15, 4), (-61, 38, 13, 3.4), (198, 36, 13, 3.4), (18, 38, 11, 3), (118, 32, 11, 3), (-130, 36, 10, 3))  # toward, how far, how long, how wide


def bang(cel, i, t):
    """Smoke Bomb: the bang, gold; the cloud, lit from within by it, in the two darkest colours he could buy; the coughing."""
    x, y = 47.5, 42
    if i < 5:
        s = (i + 1) / 5
        rows = []
        for n in range(20):
            a, out = 2.4 * n, (.3 + .7 * (n / 19) ** .5) * (11 + 25 * ease(s))
            rows.append((x + cos(a) * out, y + .6 * sin(a) * out - 5 * s, (6 + 1.6 * (n * 5 % 4)) * (.74 + .3 * s) * (1 if i < 3 else 1.1 - .14 * (i - 2))))
        cloud(cel, [r for n, r in enumerate(rows) if n % 5 > 1], tuple(C(*c) for c in PLUM) + (0,), (0, 0, .44, .66, .84)[i], (x, y))
        cloud(cel, [r for n, r in enumerate(rows) if n % 5 < 2], tuple(C(*c) for c in GRAPE) + (0,), (0, 0, .44, .66, .84)[i], (x, y))
    if i > 3:
        scrolls(cel, x, y - 1, 26 + i, .22 + (i - 4) * .145, 8, flat=.62)
    if i < 3:
        for a, far, long, wide in FLASHES:
            go = far * (.52, .86, 1)[i]
            shard(cel, x + cos(radians(a)) * go, y - 3 + .74 * sin(radians(a)) * go, a, long * (1, .8, .4)[i], wide * (1, .7, .4)[i], GOLD[i:])


def glass(cel, x, y, w, h):
    """A standing glass in a gilt frame, turned a little (`w` how much of it is seen)."""
    out, leaf = disc(cel, x + .5, y + .5, w + 2, h + 2), disc(cel, x + .5, y + .5, w, h)
    cel.fill(grow(out), 'ink', 0)
    cel.fill(out, 'gilt', 2)
    cel.fill(rim(out, -1, -1) | rim(out, 0, -1), 'gilt', 4)
    cel.fill(rim(out, 1, 1), 'gilt', 1)
    cel.fill(leaf, 'glacier', 2)
    cel.fill(leaf & disc(cel, x - 1.5, y - 2, w, h), 'ice', 2)
    return leaf


HOOD = ('.....cc......', '....cabb.....', '...cakkkb....', '...cakkkb....', '...cakkkbd...', '....cakabd...', '..ccaaaabbd..', '.caaaaaabbbd.', '.caaabaabbbd.', 'caaaabaabbbbd', 'caaabbaabbbbd', 'caaabbaabbdbd',
        'cabaabaabbdbd', 'cabaabaabbdbd', '.caaabaabdbd.', '.caaababbdbd.', '.caa.babb.bd.', '..ca..ab..d..', '...a...b.....')
SHADE = {'c': C('umbra', 3), 'a': C('umbra', 1), 'b': C('gloom', 1), 'd': C('umbra', 0), 'k': C('gloom', 0)}
BITS = ((-6, -13, 20), (5, -15, 75), (-8, -3, 140), (7, -4, 200), (0, -8, 255), (-5, 7, 310), (6, 6, 15), (-1, 2, 95), (1, 13, 160), (-9, 12, 220))


def feint(cel, i, t):
    """Mirror Feint: a glass stands before them with the hero in it, whole, at arm's length; they strike it, and it is only glass."""
    x, y = 23, 27
    if i < 4:
        leaf = glass(cel, x, y, (3, 11, 11, 11)[i], 19)
        if i:
            slant = np.arange(cel.w)[None, :] + np.arange(cel.h)[:, None] * .6 - (x + y * .6)
            cel.fill(leaf & (np.abs(slant + 11 - 2 * i) < 1.7), 'ice', 4)
            cel.fill(leaf & (np.abs(slant - 13 + i) < .8), 'ice', 4)
            cel.map(x - 6, y - 9, HOOD, SHADE)
            knife(cel, x + 3, y + 5, .7, -.7, .7, ('umbra', 1))
        if i == 3:
            for a, long in ((-62, 20), (24, 11), (112, 18), (200, 11), (-120, 16), (70, 17)):
                lit(cel, (x, y - 3, x + cos(radians(a)) * long, y - 3 + sin(radians(a)) * long), code=WHITE, dark=None)
            star(cel, x, y - 3, 10, 6)
        return
    k = (i - 4) / 6
    for n, (dx, dy, spin) in enumerate(BITS):
        go = 1 + 1.35 * ease(k * 1.25)
        px, py = x + dx * go, y - 2 + dy * go * .8 + 13 * k * k
        if not 6 < py < cel.h - 6:
            continue
        r, a = 5.6 * (1 - k) ** .8, radians(spin + 130 * k * (1 if n % 2 else -1))
        bit = cut(cel, [(px + cos(a + b) * r * f, py + sin(a + b) * r * f) for b, f in ((0, 1.25), (2.2, .8), (3.9, .9))])
        cel.fill(grow(bit), 'ink', 0)
        cel.fill(bit, *(('umbra', 1), ('ice', 3), ('ice', 2), ('gilt', 2), ('ice', 4))[n % 5])
        cel.fill(rim(bit, -1, -1), *(('gilt', 4) if n % 5 == 3 else ('ice', 5)))


def beside(cel, i, t):
    """Mirror Blades: the other one, cut from the dark, half a pace off with the knife out, the light on their shoulder and never
    quite on the ground."""
    x, y = 2, 4 + (0, 0, 1, 1, 1, 1, 1, 0, 0, 0)[i]
    cel.map(x, y, HOOD, SHADE)
    for n, px in enumerate((2, 5, 8, 11)):  # the hem goes to smoke
        u = (t + n * .37) % 1
        cel.rect(x + px - round(1.4 * u), y + 18 + round(4 * u), x + px - round(1.4 * u), y + 19 + round(4 * u), C('umbra', 1 if u < .6 else 0))
    knife(cel, x + 11, y + 12, .86, .5, .82, ('umbra', 1), ('umbra', 3))
    if i in (3, 4, 5):
        star(cel, x + 18, y + 16, (3, 5, 3)[i - 3], (1, 3, 1)[i - 3], WHITE, None)


def twinned(cel, i, t):
    """It begins: a line of light down the middle of them, and it opens both ways like the two leaves of a glass."""
    x = 23
    k = ease(i / 6)
    if i == 0:
        lit(cel, (x, 8, x, 32), wide=2.4)
    for s in (-1, 1) if i else ():
        px = x + s * 15 * k
        lit(cel, (px, 3 + 9 * k, px, 37 - 8 * k), wide=max(1, 3.4 * (1 - k)), code=(WHITE, WHITE, WHITE, PALE, PALE, VIOLET, C('umbra', 1), C('umbra', 1))[i], dark=None)
        if i < 5:  # what the leaf leaves behind it, thinner
            lit(cel, (px - s * 4, 10 + 6 * k, px - s * 4, 31 - 6 * k), code=(PALE, PALE, PALE, VIOLET, VIOLET)[i], dark=None)


def card(cel, x, y, a, flip, face, size=1.):
    """A playing card turning over in the air: `flip` how much of its breadth is seen. Its back is wine, its face has one pip."""
    w, h = max(.9, 3.1 * abs(flip)) * size, 4.6 * size
    ux, uy = cos(a), sin(a)

    def of(sw, sh):
        return cut(cel, [(x + .5 + ux * w * p * sw - uy * h * q * sh, y + .5 + uy * w * p * sw + ux * h * q * sh) for p, q in ((-1, -1), (1, -1), (1, 1), (-1, 1))])
    whole = of(1, 1)
    cel.fill(grow(whole), 'ink', 0)
    cel.fill(whole, 'ivory', 4)
    if abs(flip) > .45:
        if face:
            cel.fill(disc(cel, x + .5, y + .5, 1.1 * size), 'red', 2)
        else:
            cel.fill(of(.62, .74), 'madder', 1)


def coin(cel, x, y, turn, r=3.4):
    """A coin on edge, flat and on edge again."""
    w = max(.8, r * abs(cos(turn)))
    m = disc(cel, x + .5, y + .5, w, r)
    cel.fill(grow(m), 'ink', 0)
    cel.fill(m, 'gilt', 3)
    if w > 1.6:
        cel.fill(disc(cel, x + .5, y + .5, w - 1.1, r - 1.1), 'gilt', 2)
    cel.fill(rim(m, -1, -1), 'gilt', 4)


DEALT = tuple((TAU * n / 13 + .3 * (n % 3), 34 + 9 * (n * 7 % 4) / 3, 16 + 9 * (n * 5 % 5), n) for n in range(13))  # toward, how far, how high, which


def last_bow(cel, i, t):
    """Vanishing Act: the cloak goes round once, twice, stands up empty, falls in on itself, and the whole deck is in the air."""
    x, ground = 47.5, 88
    if i < 4:
        high, wide = (20, 34, 44, 50)[i], (18, 17, 12, 5)[i]
        for turn in range(4):  # the cloth, wound from the ground up
            s = np.linspace(0, 1, 40)
            a = TAU * (.55 * s + turn / 4 + .3 * i)
            r = wide * (1 - .55 * s) * (.35 + .65 * np.sin(pi * np.clip(s * .9 + .1, 0, 1)) ** .5)
            way = np.stack([x + .5 + r * np.cos(a), ground - 1 - high * s + r * .34 * np.sin(a)], 1)
            m = ribbon(cel, way, lambda v: (13 - i) * (1 - .55 * v) * min(1, .5 + 3 * v), .4)
            lining = turn % 2
            cel.fill(m & ~cel.a if lining else m, 'wine' if lining else 'umbra', 1)
            cel.fill(rim(m, -1, 0) & m, 'wine' if lining else 'umbra', 3 if lining else 2)
            cel.fill(rim(m, 1, 0) & m, 'wine' if lining else 'umbra', 0)
        cel.outline()
        return
    k = (i - 4) / 5
    if i == 4:
        for n in range(11):
            a = TAU * n / 11 + .1
            shard(cel, x + cos(a) * 26, ground - 20 + .8 * sin(a) * 26, np.degrees(np.arctan2(.8 * sin(a), cos(a))), 17, 5, GOLD)
    scrolls(cel, x, ground - 6, 11 + 25 * ease(k * 1.3), .12 + .86 * k, 9, flat=.5, long=24, wide=11, tint=(GRAPE, ROSE, PLUM))
    for a, far, high, n in DEALT:
        u = (k + .1) / 1.1
        px, py = x + cos(a) * far * ease(u * 1.2), ground - 22 + .5 * sin(a) * far * ease(u * 1.2) - high * 4 * u * (1 - u) * 1.1 + 20 * u * u
        if (i == 9 and n % 3) or not 5 < px < 90 or py > 97:
            continue
        if n % 5 == 4:
            knife(cel, px, py, cos(a), .6 * sin(a) - .5 + u, .9)
        else:
            card(cel, px, py, a + 2.4 * u * (1 if n % 2 else -1), cos(3.2 * u + n), (n + int(3.2 * u + n * .32)) % 2, 1.08 if i < 9 else .8)


def dealt(cel, i, t):
    """Vanishing Act, on each of them: two cards go through, edge first, and only the lines of it are seen."""
    for n, (ends, born) in enumerate((((2, 9, 37, 27), 0), ((37, 7, 3, 31), 2))):
        age = i - born
        if age < 0:
            continue
        if age < 4:
            lit(cel, ends, (0, 0, .2, .5)[age], (.6, 1, 1, 1)[age], (2.4, 2, 1, 1)[age], (WHITE, WHITE, PALE, VIOLET)[age])
        u = min(1.12, .3 + .27 * age)
        if u < 1.1:
            card(cel, ends[0] + (ends[2] - ends[0]) * u, ends[1] + (ends[3] - ends[1]) * u, 1.2 + 2 * u + n, (.9, .3, .8, .5)[age % 4], n)
    if i > 3:
        s = (i - 4) / 5
        for x, y, a, turn, tone in ((14, 24, -2.2, 4.8, GRAPE), (25, 25, -.8, -4.8, ROSE), (20, 15, -1.6, 4.8, PLUM)):
            rag(cel, curl(x, y - 4 * s, a, 17 * (.6 + .5 * s), turn * (.7 + .4 * s)), 5.4 * (1 - s) ** .8, *tone)


COINS = ((-24, 46, 0, 3.6), (19, 52, .7, 3.8), (-9, 60, 1.9, 4.2), (33, 38, 2.6, 3.4), (6, 44, 3.4, 3.4), (-36, 32, 4.1, 3.2))  # how far, how high, how it starts, how big


def jackpot(cel, i, t):
    """Jackpot: the knife that mattered goes in up to the guard, the ground rings like a counter, and the house pays."""
    x, ground = 47.5, 76
    if i < 7:  # the ring along the ground
        go = ease((i + 1) / 6)
        for late, wide in ((0, 5.4), (.26, 3)):
            r = 43 * max(0, go - late)
            if r > 9:
                for a in range(0, 360, 60):
                    b = np.radians(np.linspace(a + 5 + 9 * i, a + 55 - 4 * go + 9 * i, 30))
                    m = ribbon(cel, np.stack([x + .5 + r * np.cos(b), ground + .3 * r * np.sin(b)], 1), lambda v: wide * (1.15 - go) * sin(pi * v) ** .6, .4)
                    cel.c = np.where(m, GOLD[min(3, i // 2 + (late > 0))], cel.c)
    if i < 5:  # the light it strikes: rays, each its own length
        for a, long, wide in ((-90, 62, 8), (-62, 40, 5), (-118, 44, 5), (-35, 33, 4.4), (-146, 30, 4.4), (-12, 26, 3.4), (-168, 25, 3.4)):
            b, near = radians(a), (2, 8, 20, 32, 42)[i] * long / 62
            far = long * (.72, 1, 1.04, 1.06, 1.08)[i]
            if far - near > 3:
                stroke(cel, line(x + cos(b) * near, ground - 12 + sin(b) * near, x + cos(b) * far, ground - 12 + sin(b) * far), 0, 1, wide * (1, .9, .6, .4, .25)[i], GOLD[min(i // 2, 2):], .3, both=True, cool=.4)
    if i < 9:
        knife(cel, x + (0, 0, 1, 0, 0, 0, 0, 0, 0)[i], ground - 17, .06, 1, 1.5 if i < 8 else 1.2)
        cel.c = np.where((np.arange(cel.h)[:, None] > ground - 4) & disc(cel, x, ground, 8, 30) & np.isin(cel.c, (*(C('silver', n) for n in range(5)), INK)), -1, cel.c)
    for far, high, start, r in COINS:
        u = (i + .8) / 9.6
        px, py = x + far * u * 1.15, ground - 14 - high * 4 * u * (1 - u) + 12 * u * u
        if i and py < ground + 1:
            coin(cel, px, py, start + 2.1 * i, r * (1 if u < .85 else .7))


SPELLS = {
    # the assassin
    'hush': strip(56, 40, 10, hush, fps=18, at=[28, 21], way='side', strikes=4),
    'artery': strip(40, 44, 9, artery, fps=18, at=[20, 22], way='side', strikes=2),
    'seeker': strip(56, 48, 10, seeker, fps=20, at=[28, 26], way='side', strikes=4),
    'tear': strip(48, 48, 9, tear, fps=18, at=[24, 25], way='side', strikes=1),
    'noose': strip(48, 40, 8, noose, fps=16, at=[24, 24], way='side', strikes=3),
    'whisper': strip(96, 80, 10, whisper, fps=20, at=[48, 36]),
    'thousand_cuts': strip(72, 64, 14, thousand_cuts, fps=20, at=[36, 32], strikes=8),
    'passing': strip(16, 42, 5, passing, fps=18, loop=True, at=[8, 9]),
    'passed': strip(56, 32, 15, passed, fps=20, at=[28, 16], way='turn', strikes=8),
    # its poisons
    'flask': strip(20, 20, 8, flask, fps=20, loop=True, at=[10, 10]),
    'venom_mist': strip(96, 68, 10, venom_mist, 6, C('gel', 0), fps=12, at=[48, 42], ground=14),
    'venom_curl': strip(32, 36, 10, venom_curl, 8, C('gel', 0), fps=12, at=[16, 28], ground=3),
    # the craft
    'bandage': strip(32, 40, 12, bandage, fps=15, at=[16, 24], ground=11),
    'mending': strip(32, 36, 12, mending, fps=10, loop=True, at=[16, 22]),
    'knife_fan': strip(96, 80, 9, knife_fan, fps=20, at=[48, 36], strikes=2),
    # the trickster
    'carousel': strip(96, 72, 10, carousel, fps=18, loop=True, at=[48, 31]),
    'carousel_out': strip(96, 72, 8, carousel_out, fps=20, at=[48, 31], strikes=2),
    'knife_spin': strip(24, 24, 8, knife_spin, fps=26, loop=True, at=[12, 12]),
    'nick': strip(28, 28, 6, nick, fps=18, at=[10, 13], way='turn'),
    'wire_run': strip(16, 32, 4, wire_run, fps=18, loop=True, at=[8, 6]),
    'tripwire': strip(64, 40, 10, tripwire, fps=16, at=[32, 20], ground=14, strikes=3),
    'veil': strip(96, 72, 10, veil, 8, C('umbra', 0), fps=15, at=[48, 32], strikes=1),
    'veiled': strip(40, 40, 9, veiled, 7, C('umbra', 0), fps=15, at=[20, 26]),
    'trailing': strip(40, 28, 10, trailing, fps=12, loop=True, at=[20, 9]),
    'bang': strip(96, 80, 10, bang, 9, C('umbra', 0), fps=16, at=[48, 38], strikes=1),
    'feint': strip(48, 56, 10, feint, fps=16, at=[24, 32], strikes=3),
    'twinned': strip(48, 40, 8, twinned, fps=18, at=[24, 23]),
    'beside': strip(32, 32, 10, beside, fps=9, loop=True, at=[24, 19]),
    'last_bow': strip(96, 104, 10, last_bow, fps=13, at=[48, 74], ground=14, strikes=4),
    'dealt': strip(40, 40, 10, dealt, fps=18, at=[20, 20], way='side', strikes=1),
    'falling_knife': {**strip(16, 48, 4, falling_knife, fps=16, loop=True, at=[9, 43]), 'from': [-16, -150]},
    'knife_stuck': strip(24, 32, 13, knife_stuck, fps=16, at=[12, 24], ground=3),
    'jackpot': strip(96, 92, 10, jackpot, fps=13, at=[48, 62], ground=14),
}
