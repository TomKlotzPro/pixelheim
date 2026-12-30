"""What answers a necromancer: the ground that opens on a violet light, bones a little proud of themselves, and what the plague
sends ahead of it. Dry, never cruel: no blood in it, no skull that laughs. See spells.py for how a family is shown and packed.
"""
from math import cos, pi, radians, sin
import numpy as np
from kit import C, grow, noise
from spells_dark import broken, ribbon, rim, strip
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


def dust(cel, puffs, k, ground, tones=(('cinder', 3), ('cinder', 4), ('cinder', 5))):
    """Low dust that rolls out and thins: (where from, how far aside, how big) each."""
    for x, side, r in puffs:
        size = r * (min(1, .55 + 1.4 * k) if k < .4 else 1.65 * (1 - k))
        if 0 <= k < 1 and size > .7:
            bands(cel, ball(cel, x + side * ease(k), ground - size * .55 - 2.5 * k, size), tones, (0, size * .3, size * .62))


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


SPELLS = {
    'grave_opens': strip(48, 48, 10, grave_opens, fps=14, at=[24, 24], ground=14),
    'bone_spear': strip(28, 48, 10, bone_spear, fps=18, at=[14, 28], ground=14),
    'bone_spears': strip(56, 70, 11, bone_spears, fps=16, at=[28, 48], ground=14, strikes=1),
    'bone_cage': strip(64, 70, 13, bone_cage, fps=14, at=[32, 46], ground=14, strikes=2),
    'bone_ring': strip(48, 48, 8, bone_ring, fps=11, loop=True, at=[24, 26]),
    'bones_gather': strip(48, 48, 9, bones_gather, fps=16, at=[24, 26]),
}
