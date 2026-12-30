"""What answers a necromancer: the ground that opens on a violet light, bones a little proud of themselves, and what the plague
sends ahead of it. Dry, never cruel: no blood in it, no skull that laughs. See spells.py for how a family is shown and packed.
"""
from math import cos, pi, radians, sin
import numpy as np
from kit import C, Cel, grow, noise
from spells_dark import broken, curl, rag, ribbon, rim, strip, wisps
from spells_fire import ball, bands, curve, deep, disc, ease

VIOLET = [('umbra', 1), ('umbra', 2), ('umbra', 3), ('umbra', 4)]
SOIL = [('soil', 1), ('soil', 2), ('soil', 3)]


def bone(cel, way, wide, tone=3, ends=(0, 0), edge=('ink', 0)):
    """A bone along `way`, lit from the upper left; `ends`: how big the knobs it has at either end. Gives its pixels."""
    m = ribbon(cel, way, wide if callable(wide) else lambda u: wide)
    for (x, y), (px, py), k in ((way[0], way[3], ends[0]), (way[-1], way[-4], ends[1])):
        if k:
            long = np.hypot(x - px, y - py) + 1e-6
            nx, ny = (y - py) / long, (px - x) / long
            for s in (-1, 1):
                m = m | (ball(cel, x + s * nx * k * .8, y + s * ny * k * .8, k) > 0)
    cel.fill(grow(m), *edge)
    cel.fill(m, 'ivory', tone)
    cel.fill(rim(m, 1, 0) | rim(m, 0, 1), 'ivory', tone - 1 if tone < 3 else tone - 2)
    cel.fill(rim(m, -1, 0) | rim(m, 0, -1), 'ivory', min(4, tone + 1))
    return m


def cracks(cel, x, y, rays, k, lit, wide=3.4, start=0., flat=.42):
    """The ground split along `rays` (its degrees, how far, how crooked), from `start` px out: `k` of the way open, and how much
    light stands in it, from 0, a dark line, to 3."""
    dark, light = np.zeros((cel.h, cel.w), bool), []
    for a, far, bend in rays:
        c, s = cos(radians(a)), sin(radians(a)) * flat
        u = np.linspace(0, 1, 6)
        off = np.array([0, 1, -.8, .9, -.5, 0]) * bend
        knots = np.stack([x + c * (start + (far - start) * u) - s * off * 2, y + s * (start + (far - start) * u) + c * off], 1)
        way = np.stack([np.interp(np.linspace(0, 5 * min(1, k), 40), range(6), knots[:, j]) for j in (0, 1)], 1)
        opened = wide * min(1, .4 + k)
        dark |= ribbon(cel, way, lambda v: opened * (1 - v) ** .6 + 1.4)
        light += [(ribbon(cel, way[:max(4, int(40 * tall))], lambda v, p=part: opened * p * (1 - v) ** .6 + .5), tone) for part, tall, tone in ((.8, .96, 0), (.55, .8, 1), (.3, .5, 2))[:lit]]
    cel.fill(dark, 'gloom', 0)
    for m, tone in sorted(light, key=lambda one: one[1]):
        cel.fill(m, *VIOLET[tone + (1 if lit == 3 else 0)])


def shaft(cel, x, y, high, wide, lean=0., tones=VIOLET):
    """Light that stands up out of a crack."""
    if high > 2:
        way = np.stack([x + lean * np.linspace(0, 1, 20) ** 1.4, y - high * np.linspace(0, 1, 20)], 1)
        for part, tall, tone in ((1, 1, tones[1]), (.6, .74, tones[2]), (.3, .46, tones[3])):
            cel.fill(ribbon(cel, way[:max(4, int(20 * tall))], lambda v: wide * part * (1 - v) ** .5 + .4), *tone)


def clods(cel, thrown, k, ground, tones=SOIL):
    """Earth thrown up: (where from, how far aside, how high, how big) each, `k` of its flight gone."""
    for x, side, high, r in thrown:
        if 0 < k < 1:
            bands(cel, ball(cel, x + side * k, ground - 4 * high * k * (1 - k) - 1, r * (1.15 - .6 * k)), tones, (0, .9, 1.7))


def dust(cel, puffs, k, ground):
    """Low pale dust that rolls out, thins and lets the ground through: (where from, how far aside, how big) each."""
    holes = noise(cel.h, cel.w, 2, 11)
    for n, (x, side, r) in enumerate(puffs):
        old = k * (1 + .22 * (n % 3)) - .06 * (n % 2)
        if not 0 <= old < 1:
            continue
        size = r * min(1.15, .6 + 1.6 * old)
        px, py = x + side * ease(old), ground - size * .34 - 4 * old
        whole = (disc(cel, px, py, size * 1.25, size * .56) | disc(cel, px + side * .2, py - size * .4, size * .72, size * .46)) & (holes > .15 + .95 * max(0, old - .25))
        cel.fill(whole, 'cinders', 5)
        cel.fill(rim(whole, 0, -1) | rim(whole, -1, 0), 'cinders', 6)
        cel.fill(rim(whole, 0, 1), 'cinders', 4)


# ---- the bonelord's small ones ---------------------------------------------------------------------------------------
CALL = [(12, 23, .9), (68, 19, .8), (131, 22, .9), (176, 22, .8), (226, 21, .9), (300, 20, .8)]


def grave_opens(cel, i, t):
    """The ground cracks away from whoever called, and a violet light stands up in it."""
    x, ground = 24, 38
    k = (.35, .75, 1, 1, 1, 1, 1, 1, 1, 1)[i]
    cracks(cel, x, ground, CALL, k, (1, 2, 3, 3, 3, 2, 1, 1, 0, 0)[i], (1.6, 2.4, 3, 3.2, 3, 2.6, 2, 1.4, .8, .2)[i], start=6)
    for n, (a, far, _) in enumerate(CALL):
        px, py = x + far * .62 * cos(radians(a)), ground + far * .62 * sin(radians(a)) * .42
        if abs(px - x) > 7:
            up = (0, 4, 14, 23, 26, 20, 11, 0, 0, 0)[i] * (1, 0, .8, .95, .7, .85)[n]
            shaft(cel, px, py + 1, up, 5.4 if i < 6 else 3, 3 * cos(radians(a)))
    clods(cel, [(15, -7, 9, 2), (33, 8, 11, 2.2), (20, -4, 6, 1.6), (29, 5, 7, 1.7), (24, 1, 5, 1.5)], (i - .5) / 6, ground + 1)


def spear_shape(cel, foot, a, high, out, big=1.):
    """A spear of one long bone, its head knapped, bound with a violet thread: `out` px of it stand out of the ground, leaning
    `a` degrees from upright."""
    c, s = sin(radians(a)), cos(radians(a))
    tip = np.array(foot, float) + (c * out, -s * out)
    way = tip + np.linspace(1, 0, 48)[:, None] * (-c * high, s * high)
    under = np.arange(cel.h)[:, None] <= foot[1] + .5
    haft = ribbon(cel, way, lambda u: 3.4 * big if u < .6 else 0) & under
    head = ribbon(cel, way, lambda u: 0 if u < .52 else big * (8.4 * sin(pi * min(1, (u - .52) / .48) ** .55) ** .8 + .5)) & under
    cel.fill(grow(haft | head) & under, 'ink', 0)
    cel.fill(haft, 'ivory', 2)
    cel.fill(rim(haft, -1, 0), 'ivory', 3)
    cel.fill(rim(haft, 1, 0), 'ivory', 1)
    cel.fill(head, 'ivory', 3)
    cel.fill(ribbon(cel, way, lambda u: 0 if u < .52 else 12, across=(0, 1)) & head, 'ivory', 2)  # its ridge: one face lit
    cel.fill(rim(head, 1, 0), 'ivory', 1)
    cel.fill(rim(head, -1, 0), 'ivory', 4)
    bound = ribbon(cel, way, lambda u: 4.6 * big if .47 < u < .57 else 0) & under
    cel.fill(bound, 'umbra', 2)
    cel.fill(rim(bound, -1, 0), 'umbra', 3)


def bone_spear(cel, i, t):
    """One of a row: up through the ground at a bound, it stands, and is drawn back down."""
    x, ground = 14, 42
    out = (7, 21, 30, 27, 27, 27, 26, 17, 7, 0)[i]
    cracks(cel, x, ground, [(10, 10, .8), (165, 11, .9), (60, 7, .6), (240, 8, .5)], (.6, 1, 1, 1, 1, 1, 1, 1, 1, .8)[i], (3, 3, 2, 2, 1, 1, 1, 1, 0, 0)[i], 2.6 if i < 8 else 1.4)
    if out:
        spear_shape(cel, (x - 1, ground), 8, 37, out, .82)
    clods(cel, [(10, -7, 8, 1.9), (18, 7, 10, 2.1), (13, -3, 13, 1.6)], (i + .4) / 5, ground)
    if i > 6:
        dust(cel, [(10, -5, 3), (18, 5, 3.2)], (i - 6.6) / 3.2, ground + 1)


def bone_spears(cel, i, t):
    """Three of them where the foe stands, and they do not come up politely."""
    x, ground = 28, 62
    cracks(cel, x, ground, [(8, 24, 1.4), (172, 24, 1.4), (48, 15, 1), (130, 16, 1), (232, 15, 1), (305, 16, 1)], min(1, .5 + .4 * i), (3, 3, 3, 3, 2, 2, 1, 1, 0, 0, 0)[i], (3, 4, 4, 4, 3.4, 3, 2.6, 2, 1.6, 1, .5)[i])
    for (px, py, a, high, big), late in (((x + 13, ground - 7, -13, 50, .8), .5), ((x - 16, ground + 1, 17, 46, .9), 0), ((x + 17, ground + 2, -20, 41, .85), .9)):
        j = i - late
        out = np.interp(j, (-.4, 0, 1, 2, 3, 6.6, 7.6, 9, 9.6), (0, .24, .86, 1, .93, .92, .6, .16, 0)) * high * .86
        if out > 1:
            spear_shape(cel, (px, py), a, high, out, big)
    clods(cel, [(x - 14, -9, 15, 2.4), (x + 15, 10, 13, 2.2), (x, 3, 22, 2), (x - 6, -5, 10, 1.8), (x + 8, 6, 9, 1.7)], (i + .3) / 6.4, ground)
    if i > 6:
        dust(cel, [(x - 14, -6, 4), (x + 15, 6, 4), (x + 1, 2, 3)], (i - 6.5) / 4, ground + 2)


# the ring that goes round whoever it wards: six ribs, a sixth of the way a loop
RIBS, RX, RY = 6, 17., 5.6


def ribs_round(cel, x, y, turn, up=lambda n: 1., still=lambda n: 1., near=True, back=True):
    """The ribs of the ring turned by `turn` degrees, the far ones first and hidden where the hero stands. `up(n)`: how near
    its place each is, from the ground (0) to the ring (1); `still(n)`: how much of it there is."""
    body = np.abs(np.arange(cel.w)[None] + .5 - x) < 8.5
    for n in sorted(range(RIBS), key=lambda n: sin(radians(turn + 60 * n))):
        a = radians(turn + 60 * n)
        c, s = cos(a), sin(a)
        if (s < 0 and not back) or (s >= 0 and not near) or still(n) <= 0:
            continue
        px, py, h = x + RX * c, y + RY * s + 16 * (1 - up(n)), 9 * still(n)
        way = curve((px - 4 * c, py - h - 1), (px + 6.5 * c, py - h * .7), (px + 5 * c, py + h * .5), (px - 6 * c, py + h + 2))
        was = cel.c.copy()
        bone(cel, way, lambda u: 3.7 * (1 - .8 * u ** 2.2), 3 if s >= 0 else 2, (1.7, 0))
        if s < 0:
            cel.c = np.where(body, was, cel.c)


def bone_ring(cel, i, t):
    """A cage of ribs that turns round them and lets nothing through."""
    ribs_round(cel, 24, 24, 60 * t + 10)
    for n in range(3):  # what holds it: motes of the same light, the other way about
        a = radians(-120 * t + 120 * n + 40)
        if sin(a) > -.2:
            px, py = round(24 + 20.5 * cos(a)), round(25 + 7.4 * sin(a))
            cel.rect(px, py, px + 1, py, C(*VIOLET[3 if n % 2 else 2]))


def bones_gather(cel, i, t):
    """Bones come up off the ground and take their places."""
    ground = 38
    cracks(cel, 24, ground, [(a + 20, 21, 1) for a in range(0, 360, 60)], min(1, .5 + .3 * i), (2, 3, 3, 2, 1, 1, 0, 0, 0)[i], (3, 3.4, 3, 2.4, 2, 1.4, 1, .6, 0)[i], start=9)
    ribs_round(cel, 24, 24, 34 * ease(t) - 34 + 10 + 60, lambda n: ease((i + .8 - .35 * n) / 4), lambda n: float(np.clip((i + 1.2 - .35 * n) / 2, 0, 1)) if i < 7 else (0, 0)[i - 7])
    clods(cel, [(10, -4, 8, 1.6), (38, 4, 9, 1.7), (18, -3, 5, 1.3), (31, 3, 6, 1.4)], (i + .2) / 5, ground + 2)


def bone_turns(cel, i, t):
    """A long bone, end over end."""
    a = 2 * pi * t + .4
    for back, tone in ((.95, 0), (.5, 1)):  # where it was a moment ago
        dx, dy = 6.4 * cos(a - back), 6.4 * sin(a - back)
        cel.fill(ribbon(cel, np.linspace((12 - dx, 12 - dy), (12 + dx, 12 + dy), 14), lambda u: 2.4), *VIOLET[tone])
    dx, dy = 7 * cos(a), 7 * sin(a)
    bone(cel, np.linspace((12 - dx, 12 - dy), (12 + dx, 12 + dy), 16), 3, 3, (2.3, 2.3))


def bone_lands(cel, i, t):
    """It breaks where it lands, and the halves are already on their way back."""
    x, y = 24, 22
    k = i / 7.4
    if 0 < i < 6:
        for a in range(12, 372, 45):
            r0, r1 = 4 + 11 * ease(k), 9 + 14 * ease(k)
            cel.fill(ribbon(cel, np.linspace((x + r0 * cos(radians(a)), y + r0 * .8 * sin(radians(a))), (x + r1 * cos(radians(a)), y + r1 * .8 * sin(radians(a))), 12), lambda u: 3 * (1 - k) * (1 - u) + .5), *VIOLET[3 if i < 3 else 2])
    for s, late in ((-1, 0), (1, .05)):
        u = max(0, k - late)
        if u >= 1:
            continue
        px, py = x + s * (3 + 13 * ease(u)), y - 15 * sin(pi * min(1, u * 1.1)) * .8 + 6 * u
        a = (.5 if s < 0 else 2.4) + s * 5 * u
        long = 4.6 * (1 - .4 * u)
        bone(cel, np.linspace((px - long * cos(a), py - long * sin(a)), (px + long * cos(a), py + long * sin(a)), 12), 3, 3 if s < 0 else 2, (0, 2.3))
    for n, (a, far) in enumerate(((200, 13), (250, 17), (290, 16), (340, 13), (160, 10), (20, 11))):  # splinters
        u = k * 1.15
        if 0 < u < 1:
            px, py = x + far * ease(u) * cos(radians(a)), y + far * ease(u) * sin(radians(a)) + 12 * u * u
            cel.fill(ribbon(cel, [(px, py), (px + 2 * cos(a + 6 * u), py + 2 * sin(a + 6 * u))], lambda v: 1.7), 'ivory', 4 if n % 2 else 3)


def bone_cage(cel, i, t):
    """Ribs come up out of the ground all round whoever stands there and close over them; they hold, crack, and fall to dust."""
    x, ground = 32, 60
    up = (.16, .55, 1, 1)[min(i, 3)]
    clench = (0, 0, 0, 2.6, 1.2, 1.8, 1.2, 1.6)[min(i, 7)]
    cracks(cel, x, ground - 2, [(a, 27, .9) for a in (4, 40, 140, 176, 215, 325)], min(1, .6 + .3 * i), (2, 3, 3, 3, 2, 2, 1, 1, 1, 0, 0, 0, 0)[i], (2, 3, 3, 2.6, 2.2, 2, 1.8, 1.6, 1.4, 1, .8, .4, 0)[i], start=11)
    ribs = [(s, out_, back, high) for out_, back, high in ((15, -7, 47), (20, -1, 42), (16, 5, 35)) for s in (-1, 1)]
    for s, out_, back, high in sorted(ribs, key=lambda one: one[2]):
        far, foot = back < 0, ground + back
        way = curve((x + s * (out_ - 2), foot), (x + s * (out_ + 7 - clench), foot - high * .55), (x + s * (out_ + 1 - clench), foot - high * 1.08), (x - s * 3.5, foot - high + 1 + (1.5 if s > 0 else 0)))
        bone(cel, way[:max(6, int(48 * up))], lambda u: 4.3 * (1 - .8 * (u * up) ** 1.5), 2 if far else 3)
    if i > 7:
        k = (i - 7) / 5.4
        seeds = [(10, 48), (15, 30), (24, 17), (40, 17), (49, 30), (54, 48), (32, 13), (20, 55), (44, 55), (32, 40)]
        was = cel.c.copy()
        broken(cel, seeds, lambda n: ((seeds[n][0] - x) * .2 * k, min(ground + 4 - seeds[n][1], 36 * k * k + 5 * k), 1 - .72 * k, 1 - .72 * k, (.7 if n % 2 else -.6) * k))
        dust(cel, [(x - 18, -6, 4.4), (x + 18, 6, 4.4), (x - 6, -3, 3.4), (x + 7, 4, 3.6)], (i - 8.4) / 4.4, ground + 5)
    clods(cel, [(x - 20, -6, 11, 2.2), (x + 20, 7, 12, 2.2), (x - 11, -3, 8, 1.8), (x + 12, 4, 9, 1.8)], (i + .3) / 5, ground + 2)


# ---- the bone king's throne, and those who meet it -----------------------------------------------------------------------
def throne(cel, x, ground, glow):
    """A seat of bones on two dark steps, its back a sun of spines, an ember at its heart (`glow` 0 to 2)."""
    way = lambda *p: curve(*[(x + px, ground + py) for px, py in p])
    for n, a in enumerate((-66, -44, -22, 0, 22, 44, 66)):  # the sun behind it
        c, s_, long = sin(radians(a)), cos(radians(a)), (22, 28, 32, 36, 32, 28, 22)[n]
        bone(cel, way((9 * c, -56 - 6 * s_), ((9 + long) * c, -56 - (6 + long) * s_)), lambda u: 6 * (1 - .82 * u), 3 if a < 30 else 2, (2.6, 0))
    for wide, top, tall in ((30, 0, 6), (24, -5, 6)):  # its steps
        for m, tone in ((move_box(cel, x - wide, ground + top - tall, x + wide, ground + top), 2), (move_box(cel, x - wide, ground + top - tall, x + wide, ground + top - tall + 1), 4), (move_box(cel, x + wide - 3, ground + top - tall + 2, x + wide, ground + top), 1)):
            if tone == 2:
                cel.fill(grow(m), 'ink', 0)
            cel.fill(m, 'regal', tone)
    back = deep(cel, way((0, -28), (0, -50)), [12.5, 12.5]) > 0  # its cloth
    cel.fill(grow(back), 'ink', 0)
    cel.fill(back, 'wine', 2)
    cel.fill(back & (np.arange(cel.w)[None] < x - 6), 'wine', 3)
    cel.fill(back & (np.arange(cel.w)[None] > x + 6), 'wine', 1)
    for s in (-1, 1):  # what holds the back up
        bone(cel, way((13 * s, -24), (17 * s, -44), (14 * s, -58), (19 * s, -70)), lambda u: 6 - 2.4 * u, 3 if s < 0 else 2, (0, 2.6))
    bone(cel, way((-13, -64), (0, -70), (13, -64)), 5, 3, (3, 3))
    seat = move_box(cel, x - 14, ground - 24, x + 14, ground - 19)
    cel.fill(grow(seat), 'ink', 0)
    cel.fill(seat, 'wine', 3)
    cel.fill(rim(seat, 0, 1), 'wine', 1)
    bone(cel, way((-15, -15), (0, -14), (15, -15)), 5, 3, (2.6, 2.6))
    for s in (-1, 1):  # legs, and the arms on them
        bone(cel, way((19 * s, -11), (17.5 * s, -22), (19 * s, -34)), 6.4, 3 if s < 0 else 2, (3.6, 0))
        bone(cel, way((13 * s, -37), (18 * s, -35), (22 * s, -31)), 5.4, 3, (0, 3.6))
    bands(cel, ball(cel, x, ground - 61, 5), [('ink', 0), VIOLET[0], VIOLET[1 + (glow > 0)], VIOLET[2 + (glow > 1)]], (-.6, .4, 1.7 - .3 * glow, 3.2 - .5 * glow))


def move_box(cel, x0, y0, x1, y1):
    yy, xx = np.mgrid[0:cel.h, 0:cel.w]
    return (xx >= x0) & (xx <= x1) & (yy >= y0) & (yy <= y1)


def bone_throne(cel, i, t):
    """It rises, and stands as long as the ward does (its first four frames are the rising)."""
    x, ground = 40, 104
    down = round((74, 36, -4, 1)[i] if i < 4 else 0)
    glow = (0, 0, 2, 2, 1, 1, 2, 2, 1, 0)[i]
    whole = Cel(cel.w, cel.h)
    throne(whole, x, ground, glow)
    cel.put(whole, 0, down)
    cel.c[ground + 1:] = -1
    lit = (3, 3, 3, 3, 2, 2, 3, 3, 2, 2)[i]
    cracks(cel, x, ground, [(172, 38, 1), (8, 38, 1), (150, 30, .8), (30, 30, .8), (128, 20, .7), (52, 20, .7)], min(1, .5 + .3 * i), lit, 2.8, start=16)
    for n, side in enumerate((-1, 1)):  # and what light gets out round its foot
        shaft(cel, x + side * 33, ground, (8, 22, 20, 12, 9, 11, 14, 12, 10, 8)[(i + n * 3) % 10 if i > 3 else i], 4, side * 3)
    clods(cel, [(x - 26, -9, 15, 2.6), (x + 26, 10, 17, 2.4), (x - 14, -5, 22, 2), (x + 15, 6, 20, 2.2)], (i + .4) / 4.4, ground)


def throne_breaks(cel, i, t):
    """The ground gives way round it, all the way out."""
    x, ground = 48, 34
    rays = [(a + 9 * sin(a), 45 - 9 * ((n * 3) % 4) / 3, 1.1) for n, a in enumerate(range(0, 360, 36))]
    cracks(cel, x, ground, rays, min(1, .3 + .3 * i), (2, 3, 3, 3, 2, 2, 1, 1, 0, 0)[i], (2.6, 3.8, 4, 3.8, 3.4, 3, 2.4, 1.8, 1, .3)[i], start=12)
    clods(cel, [(x + 26 * cos(a), 12 * cos(a), 12 + 5 * (n % 3), 2.2 + .3 * (n % 2)) for n, a in enumerate(np.linspace(0, 2 * pi, 9)[:-1] + .3)], (i + .3) / 6, ground + 2)
    if i > 2:
        dust(cel, [(x + 24 * cos(a), 13 * cos(a), 5 + (n % 3)) for n, a in enumerate(np.linspace(0, pi, 7))], (i - 2.6) / 7, ground + 9)


FINGERS = [(-15, -31, -24, -17, -19, -2), (-7, -33, -11, -17, -9, 2), (2, -33, 4, -16, 3, 3), (10, -32, 15, -17, 13, 1), (15, -38, 25, -26, 22, -11)]


def heavy_hand(cel, i, t):
    """A hand out of the dark over each of them, the size of a cart, that presses until they see its point."""
    x, ground = 32, 92
    y = ground - (30, 19, 8, -1, 1, 1, 1, 1, 3, 6)[i]
    if i < 9:
        for s, top in ((-4, -58), (4, -56)):  # the arm it is on, gone where the dark takes it
            bone(cel, np.linspace((x + s * 1.3, y + top), (x + s, y - 41), 20), 4.6, 2 if s > 0 else 3, (0, 2.8))
        grip = (0, 0, 0, 1, 2.4, 1.6, 2, 1.6, 1.2, 0)[i]
        for kx, ky, mx, my, tx, ty in (FINGERS[4], *FINGERS[:4]):
            inward = -np.sign(tx) * grip
            bone(cel, np.linspace((x + kx * .32, y - 41), (x + kx, y + ky), 20), 4.6, 2, (0, 2.6))
            bone(cel, curve((x + kx, y + ky), (x + mx, y + (ky + my) / 2), (x + mx + inward * .4, y + my)), 5, 3, (0, 2.5))
            bone(cel, curve((x + mx + inward * .4, y + my), (x + mx * 1.06 + inward * .7, y + (my + ty) / 2), (x + tx + inward, y + ty)), lambda u: 4.6 * (1 - .62 * u ** 1.6), 3)
        cel.fill(disc(cel, x, y - 41, 5.4, 3.6), 'ivory', 2)
        cel.fill(disc(cel, x - 1, y - 42, 3.8, 2.2), 'ivory', 3)
    for n, (dx, tall, bend) in enumerate(((-9, 15, 1.1), (-3, 21, -1.2), (4, 18, 1.3), (9, 13, -1.1))):  # the dark that sends it
        way = curl(x + dx, y - 46, -pi / 2 + .22 * sin(i + 2 * n), tall * min(1, .5 + i / 5), bend * (1 + .3 * sin(1.3 * i + n)), n=26)
        rag(cel, way, 6 * min(1, (10 - i) / 5), VIOLET[0], VIOLET[1], VIOLET[2])
    if i > 2:
        cracks(cel, x, ground, [(5, 28, 1), (55, 18, .8), (125, 18, .8), (176, 28, 1), (215, 20, .8), (325, 20, .8)], min(1, .6 + .3 * (i - 3)), (3, 3, 2, 2, 1, 1, 0)[i - 3], (3.6, 3.4, 3, 2.4, 1.8, 1, .3)[i - 3], start=5)
        clods(cel, [(x - 15, -9, 12, 2.2), (x + 15, 9, 13, 2.4), (x - 3, -3, 16, 1.8), (x + 6, 4, 9, 1.7)], (i - 2.6) / 5, ground)
        dust(cel, [(x - 17, -8, 5), (x + 17, 8, 5), (x - 7, -4, 3.6), (x + 8, 4, 3.8)], (i - 3) / 6, ground + 4)
    if i > 6:
        fading(cel, (i - 6) / 4, 5)


def fading(cel, u, seed, size=3):
    """Eaten away in patches: `u` of it gone."""
    cel.c = np.where(noise(cel.h, cel.w, size, seed) < u * 1.05, -1, cel.c)


# ---- all the bones at once -----------------------------------------------------------------------------------------------
HOOPS = [(10, 38, 20, 13), (9, 31, 50, 14), (7, 22, 77, 15)]  # how many bones, how wide, how high, how fast they go round


def ossuary_opens(cel, i, t):
    """Every bone for a mile round leaves the ground, goes up in a whirl over whoever called them, and comes down as one."""
    x, ground = 48, 122
    rays = [(a, 45 - 8 * ((n * 5) % 3) / 2, 1.1) for n, a in enumerate((4, 33, 62, 118, 148, 177, 206, 240, 300, 335))]
    cracks(cel, x, ground, rays, min(1, .35 + .4 * i), (2, 3, 3, 3, 3, 3, 3, 2, 1, 0)[i], (2.6, 3.6, 4, 4, 4, 4, 3.8, 3, 2, .8)[i], start=9)
    for n, (a, far, _) in enumerate(rays):  # the light they come up in
        px, py = x + far * .72 * cos(radians(a)), ground + far * .72 * sin(radians(a)) * .42
        shaft(cel, px, py, (0, 10, 24, 34, 40, 38, 26, 10, 0, 0)[i] * (.6 + .5 * ((n * 7) % 5) / 4), 5.6, 4 * cos(radians(a)))
    flying = []
    for j, (many, wide, high, fast) in enumerate(HOOPS):
        u, fall = np.clip((i - .3 - .5 * j) / 2.1, 0, 1), np.clip((i - 5.6 - .25 * j) / 1.5, 0, 1)
        if not 0 < u or fall >= 1:
            continue
        for n in range(many):
            a = radians(360 * n / many + 17 * j + fast * i)
            r = 42 + (wide - 42) * ease(u) - .45 * wide * fall
            h = high * ease(u) * (1 - fall ** 2)
            px, py = x + r * cos(a), ground + r * sin(a) * .34 - h
            if sin(a) < 0 and abs(px - x) < 10 and py > ground - 42:
                continue  # behind whoever stands in it
            tilt = np.arctan2(cos(a) * .34, -sin(a)) + (.5 if n % 2 else -.35) + 1.4 * fall * (-1) ** n
            flying.append((sin(a), px, py, (13, 9, 11)[n % 3], tilt))
    for near, px, py, long, turn in sorted(flying):
        dx, dy = long / 2 * cos(turn), long / 2 * sin(turn)
        bone(cel, np.linspace((px - dx, py - dy), (px + dx, py + dy), 12), 2.6, 3 if near > -.2 else 2, (1.9, 1.9))
    clods(cel, [(x + 30 * cos(a), 9 * cos(a), 16 + 8 * (n % 3), 2.4) for n, a in enumerate(np.linspace(0, 2 * pi, 10)[:-1])], (i - .3) / 5.6, ground + 3)
    if i > 5:
        dust(cel, [(x + 26 * cos(a), 15 * cos(a), 6 + 1.5 * (n % 3)) for n, a in enumerate(np.linspace(-.3, pi + .3, 9))], (i - 5.6) / 4.6, ground + 9)


# ---- the legion: they get up, they present arms, they lie down again -------------------------------------------------------
SOLDIER = """
......eedc.......
....ffeeddcb.....
...ffeeedddcb....
...feeeddddcb....
...fdkkkkkkcb....
...fduukkuucb....
...feddkkcccb....
...feedkkccbb....
....eddkkccb.....
.....d3223b......
...dd..32..cc....
..fedd3443ddcb...
.fedd4k43k3dcbb..
.43.k3343k2k.32..
.43.4k343k43.32..
.43.k3343k2k.32..
.3...k343kk..21..
.43...343....32..
.32..34432...21..
.....4k.32.......
.....43.32.......
.....32.21.......
.....43.32.......
....443.332......
"""
MAN = {'k': C('gloom', 0), 'u': C('umbra', 2), **{str(n): C('ivory', n) for n in range(5)}, **{c: C('iron', n) for n, c in enumerate('abcdef')}}


def tomb_soldier(cel, i, t):
    """One of a rank: out of the ground to attention, the spear brought down, and to pieces again."""
    x, ground = 17, 50
    down = (17, 7, -2, 0, 0, 0, 0, 0, 0)[min(i, 8)]
    cracks(cel, x, ground, [(6, 13, .9), (172, 13, .9), (60, 8, .6), (130, 8, .6)], min(1, .6 + .3 * i), (3, 3, 3, 2, 2, 1, 1, 1, 0, 0, 0)[i], (2.6, 3.4, 3.2, 2.8, 2.4, 2, 1.8, 1.4, 1, .6, .2)[i])
    man = Cel(cel.w, cel.h)
    man.map(x - 8, ground - 24, SOLDIER.split(), MAN)
    drop = (0, 0, -2, 0, 2, 5, 5, 4, 3)[min(i, 8)]  # the spear, up, then brought down
    haft = np.linspace((x - 7, ground + 4 + drop), (x - 7, ground - 39 + drop), 40)
    for m, ramp, tone in ((ribbon(man, haft, lambda u: 2 if u < .78 else 0), 'umber', 2), (ribbon(man, haft, lambda u: 0 if u < .74 else 5 * sin(pi * min(1, (u - .74) / .26) ** .55) ** .9), 'iron', 4)):
        man.fill(m, ramp, tone)
        man.fill(rim(m, 1, 0), ramp, tone - 2)
    man.rect(x - 8, ground - 11, x - 6, ground - 9, C('ivory', 3))
    man.outline()
    if i > 7:
        k = (i - 7) / 3.4
        broken(man, [(11, 14), (17, 28), (12, 36), (22, 36), (16, 42), (20, 47), (13, 47), (11, 25)], lambda n: ((n % 3 - 1) * 4 * k, min(20 + 3 * (n % 2), 26 * k * k + 4 * k), 1 - .6 * k, 1 - .6 * k, (.8 if n % 2 else -.7) * k))
    risen = Cel(cel.w, cel.h)
    risen.put(man, 0, down)
    risen.c[ground + 1:] = -1
    cel.put(risen, 0, 0)
    clods(cel, [(x - 6, -7, 9, 1.9), (x + 6, 7, 10, 2), (x, 3, 13, 1.6)], (i + .4) / 5, ground)
    if i > 7:
        dust(cel, [(x - 6, -5, 4), (x + 6, 5, 4), (x, 1, 3)], (i - 7.6) / 3.6, ground + 1)


def tomb_spears(cel, i, t):
    """Four of their spears meet where the foe stands."""
    x, y = 36, 28
    into = (.1, .62, 1, 1, .97, .92, .7, .35, 0)[i]
    for s, up, late in ((-1, -1, 0), (1, -1, .1), (1, 1, 0), (-1, 1, .12)):
        k = max(0, into - late * (i < 2))
        if k <= .05:
            continue
        way = np.array([s * .9, up * .42])
        tip = np.array([x, y + 2 * up]) + way * (13 * (1 - k) + 3)
        haft = np.linspace(tip + way * 21, tip, 40)
        shaft_, head = ribbon(cel, haft, lambda u: 2 if u < .66 else 0), ribbon(cel, haft, lambda u: 0 if u < .6 else 5.4 * sin(pi * min(1, (u - .6) / .4) ** .55) ** .9)
        cel.fill(grow(shaft_ | head), 'ink', 0)
        cel.fill(shaft_, 'umber', 2)
        cel.fill(head, 'iron', 4)
        cel.fill(rim(head, 0, 1), 'iron', 2)
        cel.fill(rim(head, 0, -1), 'iron', 5)
    if 1 < i < 7:  # where they meet
        k = (i - 2) / 5
        for a in range(18, 378, 60):
            go = 5 + 15 * ease(k)
            at = np.array([x + go * cos(radians(a)), y + go * .7 * sin(radians(a))])
            cel.fill(ribbon(cel, np.linspace(at, at + (6 * (1 - k) * cos(radians(a)), 4.4 * (1 - k) * sin(radians(a))), 12), lambda u: 3.4 * (1 - k) * (1 - u) + .6), *VIOLET[3 if k < .3 else 2 if k < .7 else 1])


# ---- the plague: it is sent by post, and it rains ------------------------------------------------------------------------
SICK = [('gel', 1), ('gel', 3), ('gel', 4), ('gel', 5)]


def envelope(cel, x, y, wide, back=False, open_=False):
    """A letter in black paper: `wide` of its fifteen px seen as it turns; a green seal, or a name on it no one can read."""
    w = max(1, wide / 2)
    face = move_box(cel, x - w, y - 5, x + w - 1, y + 4)
    cel.fill(grow(face), 'ink', 0)
    cel.fill(face, 'gloom', 2)
    cel.fill(rim(face, -1, 0) | rim(face, 0, -1), 'gloom', 3)
    cel.fill(rim(face, 1, 0) | rim(face, 0, 1), 'gloom', 1)
    if wide < 7:
        return
    if back:
        for dy, long in ((-2, .62), (0, .8), (2, .5)):
            cel.fill(move_box(cel, x - w * .75, y + dy, x - w * .75 + 2 * w * long * .75, y + dy), 'umbra', 4 if dy else 3)
        return
    for s in (-1, 1):
        cel.fill(ribbon(cel, [(x, y + 1), (x + s * w * .5, y - 1.8), (x + s * w, y - 5)], lambda u: 1.5) & face, 'gloom', 0)
    if not open_:
        bands(cel, ball(cel, x - .5, y, 2.6), [('gel', 1), ('fel', 2), ('fel', 3)], (0, .8, 1.9))


def plague_letter(cel, i, t):
    """It turns over as it flies, and it has already begun to leak."""
    x, y = 12, 9
    for n, side in enumerate((-3, 3, 0)):
        u = (t + n / 3) % 1
        rag(cel, curl(x + side, y + 4, pi / 2 + .3 * side / 3, 9 - 2 * n % 3 + 3 * u, (1.6 if n % 2 else -1.6) * (1 - u), n=20), 4.4 * (1 - .5 * u), ('umbra', 0), SICK[1], SICK[2])
    turn = 2 * pi * t
    envelope(cel, x, y, 15 * abs(cos(turn)) + 2, back=cos(turn) < 0)


def plague_opens(cel, i, t):
    """Someone opens it. They always do."""
    x, y, ground = 32, 34, 54
    k = max(0, i - 1) / 9.4
    if i > 0:
        for n, (dx, dy, r) in enumerate(((-17, -1, 8), (15, 0, 9), (-4, 3, 10), (6, -4, 7))):  # what creeps off along the ground
            size = r * min(1, i / 3) * (1 - max(0, i - 6) / 5)
            m = disc(cel, x + dx * (.6 + .5 * k), ground + dy, size, size * .34)
            cel.fill(m, 'gel', 1 if n % 2 else 2)
            cel.fill(rim(m, 0, -1), 'gel', 3 if n % 2 else 4)
        for n, (a, turn, long, late) in enumerate(((200, 2.6, 26, 0), (-20, -2.6, 27, 0), (232, 2.3, 30, .06), (-54, -2.3, 31, .05), (168, -2.4, 22, .1), (14, 2.4, 21, .1), (262, 1.9, 27, .12))):
            u = (k - late) / (1 - late)
            if 0 < u < 1:
                way = curl(x + 3 * cos(radians(a)), y + 2 * sin(radians(a)), radians(a), long * min(1, .35 + 2 * u), turn * (.6 + .8 * u))
                rag(cel, way[int(36 * max(0, u - .5) * 1.7):], 8.4 * (1 - u) ** .5, ('umbra', 1) if n % 2 else ('umbra', 0), SICK[1], SICK[2])
        wisps(cel, [(x - 12, y + 6, 0, 13, 4, .1), (x + 11, y + 5, 2, 15, 4, .16), (x + 1, y - 4, 4, 17, 4.4, .2)], k, 26, ('umbra', 2), ('umbra', 3), ('umbra', 1))
    if i < 2:
        envelope(cel, x, y, 15, open_=i > 0)
        if i:
            for a in range(0, 360, 45):
                r = 12 if a % 90 else 17
                cel.fill(ribbon(cel, np.linspace((x, y), (x + r * cos(radians(a)), y + r * .8 * sin(radians(a))), 12), lambda u: 4.4 * (1 - u)), *SICK[3 if a % 90 == 0 else 2])
    else:  # the paper, in pieces, in no hurry
        for n, (dx, up, a) in enumerate(((-13, 9, 20), (-5, 15, 70), (8, 13, -30), (15, 7, 50), (3, 5, 110))):
            f = (i - 1) / 9
            if f < 1:
                px, py = x + dx * ease(f * 1.3) + 2 * sin(9 * f + n), y - up * sin(pi * min(1, f * 1.5)) * .8 + 22 * f * f
                c, s_ = cos(radians(a + 160 * f)), sin(radians(a + 160 * f))
                scrap = ribbon(cel, [(px - 2.4 * c, py - 2.4 * s_), (px + 2.4 * c, py + 2.4 * s_)], lambda u: 3.6 * (1 - .4 * f))
                cel.fill(scrap, 'gloom', 1)
                cel.fill(rim(scrap, -1, -1), 'gloom', 3)


STREAKS = [(5, 14, 13), (9, 33, 12), (15, 45, 15), (19, 21, 12), (24, 34, 13), (29, 46, 14), (31, 16, 11), (36, 29, 13), (41, 13, 12), (42, 42, 14), (46, 27, 11)]


def black_rain(cel, i, t):
    """Not water: thick, slow to let go, a violet edge to it."""
    for n, (x, y, long) in enumerate(STREAKS):
        far = long * (1 + .16 * sin(2 * pi * t + n))
        way = [(x - far / 6 * u, y - far * u) for u in np.linspace(0, 1, 16)]
        drop = ribbon(cel, way, lambda u: 2.7 * (1 - u) ** .8 + .5, keep=.4)
        cel.fill(drop, 'gloom', 0)
        cel.fill(rim(drop, -1, 0), 'umbra', 2 if n % 3 else 3)


def splashes(cel, i, points, ground, ramp_green):
    for n, (x, dy, r, late) in enumerate(points):
        j = i - late
        if j < 0 or j > 7:
            continue
        y = ground + dy
        wide = r * (.5, .85, 1.05, 1.1, 1, .85, .6, .3)[int(j)]
        pool = disc(cel, x, y, wide, wide * .38)
        cel.fill(pool, 'gloom', 0)
        cel.fill(rim(pool, 0, 1) | rim(pool, 0, -1) & (np.arange(cel.w)[None] < x), 'umbra', 1)
        if j < 6 and ramp_green:
            cel.fill(disc(cel, x - wide * .3, y - .3, wide * .34, 1) & pool, 'gel', 3 if j < 4 else 2)
        for side, up in ((-1, 7), (-.35, 11), (.45, 10), (1, 6)):  # its crown
            u = (j + .6) / 4.4
            if u < 1:
                px, py = x + side * r * (.35 + .7 * u), y - 4 * up * u * (1 - u)
                cel.fill(ribbon(cel, [(px - side * 1.6, py + 3 * (1 - u)), (px, py)], lambda v: 2.4 * (1 - .5 * u)), 'umbra' if n % 2 else 'gloom', 2 if n % 2 else 1)


def black_splash(cel, i, t):
    """Where it lands."""
    splashes(cel, i, [(10, -5, 4.4, 0), (24, 2, 6, 1), (37, -4, 5, 0)], 28, True)


def rain_takes(cel, i, t):
    """Whoever stands in it steams, green."""
    x, ground = 24, 42
    splashes(cel, i, [(x - 10, 1, 5, 0), (x + 11, 2, 5.6, 1)], ground, True)
    wisps(cel, [(x - 11, ground - 8, .4, 15, 4.4, 0), (x + 11, ground - 9, 2.6, 17, 4.4, .08), (x - 1, ground - 20, 4.4, 15, 4, .16)], i / 9.4, 22, SICK[1], SICK[2], ('umbra', 1))


SPELLS = {
    'grave_opens': strip(48, 48, 10, grave_opens, fps=14, at=[24, 24], ground=14),
    'bone_spear': strip(28, 48, 10, bone_spear, fps=18, at=[14, 28], ground=14, shaded=.25),
    'bone_spears': strip(56, 70, 11, bone_spears, fps=16, at=[28, 48], ground=14, strikes=1, shaded=.25),
    'bone_cage': strip(64, 70, 13, bone_cage, fps=14, at=[32, 46], ground=14, strikes=2, shaded=.25),
    'bone_ring': strip(48, 48, 8, bone_ring, fps=11, loop=True, at=[24, 26], shaded=.25),
    'bone_turns': strip(24, 24, 8, bone_turns, fps=20, loop=True, at=[12, 12], shaded=.25),
    'bone_lands': strip(48, 44, 8, bone_lands, fps=16, at=[24, 22], strikes=1, shaded=.25),
    'bones_gather': strip(48, 48, 9, bones_gather, fps=16, at=[24, 26], shaded=.25),
    'bone_throne': strip(80, 116, 10, bone_throne, fps=9, loop=True, rests=4, at=[40, 101], shaded=.25),
    'throne_breaks': strip(96, 56, 10, throne_breaks, fps=14, at=[48, 20], ground=14, strikes=3),
    'heavy_hand': strip(64, 104, 10, heavy_hand, fps=15, at=[32, 78], ground=14, strikes=3, shaded=.25),
    'ossuary_opens': strip(96, 140, 10, ossuary_opens, fps=10, at=[48, 108], ground=14),
    'tomb_soldier': strip(34, 62, 11, tomb_soldier, fps=14, at=[17, 36], ground=14, shaded=.25),
    'tomb_spears': strip(72, 52, 9, tomb_spears, fps=16, at=[36, 28], strikes=2, shaded=.25),
    'plague_letter': strip(24, 24, 8, plague_letter, fps=16, loop=True, at=[12, 9]),
    'plague_opens': strip(64, 64, 12, plague_opens, fps=15, at=[32, 40], ground=14, strikes=2),
    'black_rain': strip(48, 48, 6, black_rain, fps=14, loop=True, at=[24, 40], **{'from': [-16, -96]}),
    'black_splash': strip(48, 38, 9, black_splash, fps=16, at=[24, 14], ground=14),
    'rain_takes': strip(48, 56, 10, rain_takes, fps=14, at=[24, 28], ground=14, strikes=1),
}
