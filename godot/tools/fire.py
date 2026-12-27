#!/usr/bin/env python3
"""The fires of a burning house (PIX-327): each one body of flame, as the chapter's painting has it (tools/plates/ash.py's
`blaze`), in motion.

A flame is a few tongues on one bed, long and pointed, all of them leaning with the one wind (to the right, as the smoke
goes): a wave climbs each, they swell and sink in turn, so they part and close. Each is laid in the edge's dark red, then
thinner and much shorter in each hotter tone: its heart is white and low, its tips are red, and the tips break off, climb
and go out. No foot is a line: the blaze lies in the timbers that fell with the house, a post's wraps its head, the others
are round at the foot, for wood to hide.

Each kind is one sheet, assets/fire/flame_<kind>.png: FRAMES frames across, VARIANTS rows down (the same kind with other
tongues, so flames side by side are never twins). FireArt (scripts/fire_art.gd) cuts them and says where they burn; its
KINDS, FRAMES and VARIANTS are these.

Run from godot/: python3 tools/fire.py (numpy, Pillow)
"""
import os
import sys

import numpy as np
from PIL import Image

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "hand"))
from kit import C, Cel, rng  # noqa: E402
from spells_fire import FIRE, TAU, clean, curve, deep, lick  # noqa: E402

OUT = "assets/fire"
FRAMES = 16
VARIANTS = 3
# What of a tongue each tone takes, the edge first: how thick, how much of its height.
THIN = (1, .8, .6, .42, .24)
SHORT = (1, .84, .63, .41, .17)
# Its thickness along it: narrow where it is born, fullest a quarter up, then all point.
LEAF = np.array([.62, .95, 1, .84, .62, .42, .25, .1])

# Each kind: its size, its bed (from, to, how thick, in pixels from its middle), its tongues (where on the bed, how high, how
# wide, how far its tip leans), the first ones behind the others.
KINDS = {
    "lick": ((16, 20), (-1.5, 1.5, 2.2), [(-2, 9, 2, 1), (2.4, 8, 1.9, 2), (0, 15, 3, 2)]),
    "tongue": ((32, 36), (-3, 3, 3), [(3.4, 18, 3, 4), (-4.4, 15, 2.8, 2), (5, 11, 2.6, 3), (-.6, 28, 4.6, 5)]),
    "post": ((38, 48), None, [(1.6, 26, 2.7, 7), (-1.6, 21, 2.6, 4), (0, 35, 4.1, 9)]),
    "run": ((68, 42), None, [
        (-14, 21, 3.4, 5), (2, 24, 3.6, 6), (15, 18, 3.2, 5),
        (-20, 11, 2.8, 3), (-7, 30, 4.7, 7), (8, 26, 4.3, 6), (20, 11, 2.7, 3)]),
    "brand": ((36, 34), (-5, 5, 2.6), [(5, 15, 2.8, 4), (-5.4, 14, 2.8, 2), (0, 24, 4, 4)]),
    "pyre": ((56, 54), (-10, 10, 3.6), [
        (-6, 27, 3.8, 6), (7, 29, 3.9, 8), (-12, 14, 2.8, 4), (12, 16, 3, 5), (0, 40, 6, 8), (-4, 17, 4, 2)]),
    "blaze": ((76, 76), (-15, 15, 5), [
        (-9, 38, 4.6, 9), (9, 42, 4.8, 11), (-19, 20, 3.4, 5), (19, 22, 3.6, 7),
        (-13, 30, 4.8, 6), (13, 33, 5.2, 8), (0, 56, 7.4, 11), (-5, 24, 5, 2), (6, 21, 4.6, 4)]),
}
# On a roof they come up through it.
KINDS["roof"], KINDS["hole"] = KINDS["blaze"], KINDS["tongue"]
# How far over the picture's foot a kind's fire is born: over what it lies in.
LIFT = {"blaze": 9, "pyre": 7, "brand": 5, "post": 9, "roof": 9, "hole": 5}
# The timbers of the house a fire lies in, fallen across each other (from x, y to x, y, how thick; y up from the foot, x from
# the middle): the ones still on end in the midst of it; then the ones before it, over its foot.
STOOD = {
    "blaze": [(17, 3, 9, 27, 4), (-20, 2, -24, 16, 4)],
    "pyre": [(-12, 2, -7, 20, 3)],
    "brand": [(8, 2, 5, 14, 2)],
}
BEFORE = {
    "blaze": [(-31, 4, 5, 7, 5), (-3, 9, 28, 1, 5), (-16, 1, -2, 12, 4)],
    "pyre": [(-21, 3, 3, 6, 4), (-2, 8, 20, 1, 4)],
    "brand": [(-13, 3, 3, 4, 3), (-2, 7, 13, 1, 3)],
    "roof": [(-17, 5, -12, 17, 3), (11, 3, 8, 13, 3)],  # two of its rafters, burnt off short
}
# The hole a roof's fire has eaten: half its width and height.
HOLES = {"roof": (24, 8), "hole": (10, 4)}
# Black lumps with coals in their seams, at their feet: (x, y, how wide).
LUMPS = {
    "blaze": [(-21, 0, 3), (-9, -1, 4), (3, -1, 3), (15, 0, 4), (24, 0, 2)],
    "pyre": [(-12, 0, 2), (-3, -1, 3), (8, -1, 3), (15, 0, 2)],
    "brand": [(-7, 0, 2), (1, -1, 2), (8, 0, 2)],
}


def timber(cel, x, foot, beams, t, g):
    """Beams burnt black: the fire's light down their upper edge, red in their cracks, breathing."""
    for x0, y0, x1, y1, wide in beams:
        steep = abs(y1 - y0) > abs(x1 - x0)
        n = max(abs(x1 - x0), abs(y1 - y0))
        cracks = np.cumsum(g.integers(5, 10, 20))
        for k in range(n + 1):
            at, up = x + x0 + (x1 - x0) * k / n, foot - y0 - (y1 - y0) * k / n
            worn = 1 if n - k < 3 else 0  # burnt to a slant at its end
            for i in range(wide - worn):
                tone = C("ember", 3 + ((k // 4 + wide) % 3 == 0)) if i == 0 else C(*(("umber", 1), ("timber", 1))[min(i, 2) - 1]) if i < wide - 1 else C("timber", 0)
                cel.dot(at + (i if steep else 0), up + (0 if steep else i), tone)
            if k in cracks and 1 < k < n - 2:
                hot = np.sin(TAU * (t + .37 * k)) > -.2
                for i, tone in ((1, C("flame", 2 if hot else 1)), (2, C("flame", 1) if hot else C("ember", 3))):
                    cel.dot(at + (i if steep else 0), up + (0 if steep else i), tone)


def hole(cel, x, foot, reach, t, g, lip=False):
    """A roof burnt through: charred round a ragged edge that glows, or cold (`t` None). Its `lip` is the near side of it, over
    the fire's foot."""
    dy, dx = np.mgrid[0:cel.h, 0:cel.w].astype(float)
    dx, dy = (dx - x) / reach[0], (dy - foot + reach[1] * 1.5) / reach[1]
    far, turn = np.hypot(dx, dy), np.arctan2(dy, dx)
    edge = 1 + sum(deep_ * np.sin(n * turn + g.random() * TAU) for n, deep_ in ((3, .09), (5, .08), (11, .07)))
    near = (dy > 0) & (far > edge * .93) if lip else far >= 0
    cel.fill((far < edge * 1.32) & near, *(("cinders", 1) if t is None else ("umber", 0)))
    if not lip:
        cel.fill(far < edge, "ink", 0)
    if t is not None:
        cel.fill((abs(far - edge) < .09) & near & (np.sin(turn * 7 + TAU * t) > -.2), "ember", 3)
        return
    # Its rafters across it, running up to the ridge, and what light there is on its near edge.
    for k in range(-1, 2) if reach[0] > 12 else (0,):
        beam = abs(dx * reach[0] - k * 13 - 2 + 3 * k * dy) < 1.4
        cel.fill(beam & (far < edge), "cinders", 2)
        cel.fill(beam & (far < edge) & (dy < -.35), "cinders", 1)
    cel.fill((abs(far - edge) < .1) & (dy > .2), "cinders", 3)


def coals(cel, x, foot, lumps, t):
    for i, (at, up, r) in enumerate(lumps):
        lump = deep(cel, curve((x + at - r, foot - up - .5), (x + at, foot - up - 2.5), (x + at + r, foot - up - .5)), [1, 2.2, 1])
        cel.fill(lump > 0, "timber", 0)
        cel.fill((lump > .9) & (np.mgrid[0:cel.h, 0:cel.w][0] < foot - up - 1), "timber", 1)
        hot = np.sin(TAU * (t + i * .31)) > 0
        cel.dot(x + at, foot - up - 1, C("flame", 1 + hot))
        cel.dot(x + at + 1, foot - up - 1, C("ember", 3 + hot))
        cel.dot(x + at - 1, foot - up - 2, C("ember", 2 + hot))


def frame(kind, variant, f):
    (w, h), base, tongues = KINDS[kind]
    t, x, foot = f / FRAMES, w // 2, h - 2
    g = rng(variant * 31 + len(kind))
    born = foot - LIFT.get(kind, 2)
    cel = Cel(w, h)
    limbs, tips = [], []
    for i, (at, high, wide, lean) in enumerate(tongues):
        lag, beat = g.random(), 1 if high > 24 else 2
        high = high * (1 + .16 * (g.random() - .5)) * (.86 + .14 * np.sin(TAU * (beat * t + lag)))
        at += (g.random() - .5) * wide * .7
        lean = lean + 1.6 * np.sin(TAU * (t + lag * 2.3))
        sway = min(1.2 + high * .055, 3.6)
        path = lick(x + at, born + (1.4 * np.sin(at) if kind == "run" else 0), high, sway, t, lag, lean)
        if kind == "post":  # born down the wood's two sides, it closes over its head
            side = (0, -1, 1)[i - 2] if i != 2 else 0
            path[:, 0] += side * 3.4 * np.clip(1 - np.linspace(0, 1, len(path)) * 2.6, 0, 1)
            path[:, 1] += (0 if i == 2 else 8 - 2 * i) * np.clip(1 - np.linspace(0, 1, len(path)) * 1.8, 0, 1)
        limbs.append((path, LEAF * wide * (1.06 - .12 * np.sin(TAU * (beat * t + lag)))))
        tips.append((path[-1], path[-1] - path[-9], lag, wide, high))
    if base:
        a, b, thick = base
        limbs.append((curve((x + a, born + .6), (x + (a + b) / 2, born - .6), (x + b, born + .6)), [thick * .7, thick, thick, thick, thick * .7]))
    if kind in HOLES:
        hole(cel, x, foot, HOLES[kind], t, rng(40 + variant))
    back = len(tongues) // 2 if len(tongues) > 4 else 0
    # The ones behind, a tone deeper: seen between those before them.
    for tone, k, reach in zip(FIRE[:3], THIN, SHORT):
        for path, radii in limbs[:back]:
            cel.fill(deep(cel, path, radii, 0, reach, k) > 0, *tone)
    before = {"blaze": 2, "pyre": 1, "brand": 1}.get(kind, 0)  # the tongues before the beams that stand in it
    for part in (limbs[back:len(tongues) - before] + limbs[len(tongues):], limbs[len(tongues) - before:len(tongues)]):
        for tone, k, reach in zip(FIRE, THIN, SHORT):
            for path, radii in part:
                cel.fill(deep(cel, path, radii, 0, reach, k) > 0, *tone)
        if before and part[0] is limbs[back]:
            timber(cel, x, foot, STOOD[kind], t, rng(5 + variant))
    # The tips that break off: born at a tongue's end as it sinks, up and downwind, smaller, darker, out.
    for (tx, ty), (dx, dy), lag, wide, high in tips:
        if high < 12:
            continue
        u = (t + lag + .3) % 1 / .62
        if u >= 1:
            continue
        ax, ay = tx + dx * .4 + 5 * u, ty + 2 - (6 + high * .16) * u
        size, long = wide * .3 * (1 - u) ** .7 + .5, (2 + high * .07) * (1.2 - u)
        rag = curve((ax - long * .45, ay + long), (ax + 1.4, ay + long * .2), (ax + long * .3, ay - long))
        cel.fill(deep(cel, rag, [.5, size, size * .8, .4]) > 0, *(FIRE[1] if u < .25 else FIRE[0] if u < .7 else ("ember", 2)))
    if kind in HOLES:
        hole(cel, x, foot, HOLES[kind], t, rng(40 + variant), True)
    timber(cel, x, foot - 1, BEFORE.get(kind, []), t, rng(9 + variant))
    coals(cel, x, foot - 1, LUMPS.get(kind, []), t)
    # Whole inside its picture: a clear pixel all round it.
    cel.c[0] = cel.c[-1] = cel.c[:, 0] = cel.c[:, -1] = -1
    return clean(cel).image()


def scorch(kind):
    """What a roof's fire leaves, a variant a row: its hole, cold."""
    (w, h), *_ = KINDS[kind]
    out = Image.new("RGBA", (w, h * VARIANTS))
    for variant in range(VARIANTS):
        cel = Cel(w, h)
        hole(cel, w // 2, h - 2, HOLES[kind], None, rng(40 + variant))
        out.paste(clean(cel).image(), (0, variant * h))
    return out


def sheet(kind):
    (w, h), *_ = KINDS[kind]
    out = Image.new("RGBA", (w * FRAMES, h * VARIANTS))
    for variant in range(VARIANTS):
        for f in range(FRAMES):
            out.paste(frame(kind, variant, f), (f * w, variant * h))
    return out


def main():
    os.makedirs(OUT, exist_ok=True)
    for kind in KINDS:
        path = os.path.join(OUT, "flame_%s.png" % kind)
        sheet(kind).save(path, optimize=True)
        print(path)
    for kind in HOLES:
        scorch(kind).save(os.path.join(OUT, "scorch_%s.png" % kind), optimize=True)


if __name__ == "__main__":
    main()
