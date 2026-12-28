"""What came in after the sea cave's roof (scripts/features/roof_garden): the turf that took under the hole, with the bed
somebody keeps in it (gardener.py), and what fell. Packed with dungeon_more.py's own."""
from dungeon_things import *

LAWN, SHADY = 'grass', 'deepish'
# Blades, by the tone of the turf they stand in: a one lighter, b two, d one darker.
TUFTS = (['a.a', 'a.a', '.d.'], ['.b.', 'a.a', '.d.'], ['b..', 'a.b', 'dad'], ['..a', 'a.a', 'dd.'], ['b...b', '.a.a.', '.dad.'], ['.b...', '.a.b.', 'aada.'], ['a..', '.a.', '.d.'])


def flower(c, x, y, petal, heart):
    c.map(x - 1, y - 1, ['.p.', 'php', '.p.', '.g.'], {'p': petal, 'h': heart, 'g': C(LAWN, 1)})


def turf(w=200, h=104, seed=23):
    """Grass as far as the light goes, thinner and in more of a shade the further from it, lying on the sand it came in over."""
    c, yy, xx = canvas(w, h)
    g = rng(seed)
    away = np.hypot((xx - 104) / 98., (yy - 50) / 52.) + (noise(h, w, 19, seed) - .5) * .42 + (noise(h, w, 6, seed + 1) - .5) * .26
    away += .5 * np.clip((yy - 88) / 10., 0, 1) * (xx > 92) + np.clip((xx - 186) / 12., 0, 1) + .4 * np.clip((7 - yy) / 5., 0, 1)
    body = away < .84
    for k in range(70):  # it comes on in clumps before it is a lawn
        x, y, r = g.integers(4, w - 4), g.integers(5, h - 4), g.uniform(1.6, 4.4)
        if .8 < away[y, x] < 1.06:
            body |= ellipse(h, w, x, y, r * 1.5, r * .8)
    tone = np.clip(np.round(2.9 - away * 1.7 + (noise(h, w, 24, seed + 2, 12) - .5) * 2.6 + (noise(h, w, 7, seed + 3, 4) - .5) * 1.1), 1, 3).astype(int)
    tone = tidy(tone, body, 2)
    shady = body & (away + (noise(h, w, 9, seed + 4) - .5) * .3 > .62)
    c.fill(body, LAWN, tone); c.fill(shady, SHADY, tone)
    # Its own thickness, seen from the front, and the damp it keeps under it.
    for k, t in ((2, 1), (1, 0)):
        lip = move(body, 0, k) & ~body
        c.fill(lip, 'soil', t)
    for k in range(560):
        x, y = int(g.integers(2, w - 6)), int(g.integers(3, h - 4))
        if not body[y + 2, x + 1]:
            continue
        ramp, t = (SHADY if shady[y + 2, x + 1] else LAWN), int(tone[y + 2, x + 1])
        c.map(x, y, TUFTS[g.integers(len(TUFTS))], {'a': C(ramp, t + 1), 'b': C(ramp, t + 2), 'd': C(ramp, t - 1)})
    for k in range(9):  # chips of the roof, trodden in
        x, y = int(g.integers(14, w - 20)), int(g.integers(12, h - 12))
        if not (.3 < away[y, x] < .95) or (118 < x < 176 and 40 < y < 84):
            continue
        a, b = g.uniform(3, 5.5), g.uniform(1.8, 2.8)
        chip = ellipse(h, w, x, y, a, b)
        c.fill(move(chip, 0, 1), 'soil', 1); c.fill(chip, 'reef', 2); c.fill(chip & move(chip, 0, -1) & (yy < y), 'reef', 3); c.fill(chip & ~move(chip, 1, 1), 'reef', 4)
    for k in range(46):
        x, y = int(g.integers(5, w - 5)), int(g.integers(5, h - 6))
        if away[y, x] < .66 and body[y, x] and not (116 < x < 178 and 42 < y < 86):
            flower(c, x, y, *((C('petal', 4), C('straw', 2)), (C('straw', 3), C('straw', 1)), (C('blue', 3), C('blue', 4)))[g.integers(3)])
    bed(c, 122, 48, seed)
    return framed(c), {'foot': [0, 0], 'cells': [0, 0], 'lies': 'floor'}


def bed(c, x0, y0, seed):
    """Three rows drawn to a string: dug by someone who does not want it seen, and who cannot dig a crooked one."""
    g = rng(seed + 9)
    for row in range(3):
        y = y0 + row * 11
        x1 = x0 + 46 + int(g.integers(-2, 3))
        for x in range(x0, x1 + 1):
            end = min(x - x0, x1 - x)
            top = y + (1 if end < 2 else 0) + int(g.random() < .18)
            low = y + 7 - (1 if end < 2 else 0) + int(g.random() < .22)
            for j in range(top, low + 1):
                f = (j - top) / max(low - top, 1)
                c.dot(x, j, C('soil', 3 if f < .25 else 2 if f < .6 else 1 if f < .9 else 0))
            if g.random() < .3:
                c.dot(x, int(g.integers(top + 1, low)), C('soil', 4 if g.random() < .4 else 1))
        for x in (x0 - 4, x1 + 3):  # its pegs, and the string from one to the other
            c.rect(x, y - 3, x, y + 4, C(T, 4)); c.rect(x + 1, y - 3, x + 1, y + 4, C(T, 2)); c.dot(x, y + 5, C('soil', 0)); c.dot(x + 1, y + 5, C('soil', 0))
        for x in range(x0 - 2, x1 + 3):
            sag = round(1.4 * np.sin(np.pi * (x - x0 + 2) / (x1 - x0 + 5)))
            c.dot(x, y - 2 + sag, C('straw', 3 if x % 3 else 2))


def slab(blocks, seed):
    """A piece of the roof as it came down, cracked in `blocks` ((outline seen from the front), its top's (outline)): stone in the
    beds the sea laid it in, each block tipped its own way, the turf it carried down still on its tops and hanging a little."""
    w = max(x for face, top in blocks for x, _ in face + top) + 5
    h = max(y for face, top in blocks for _, y in face + top) + 3
    c, yy, xx = canvas(w, h)
    g = rng(seed)
    for k, (face, top) in enumerate(blocks):
        f, t = poly(h, w, face), poly(h, w, top)
        m = f | t
        for _ in range(2):  # no corner ends in a hair
            m &= move(m, 1, 0).astype(int) + move(m, -1, 0) + move(m, 0, 1) + move(m, 0, -1) > 1
        f, t = f & m, t & m
        c.fill(grow(m) & c.a & ~m, 'reef', 0)
        (x0, y0), (x1, y1) = top[0], top[-1]
        tilt = (y1 - y0) / max(1, x1 - x0)
        beds = (yy - tilt * xx + 1.8 * noise(h, w, 9, seed + k)) / 3.7
        c.fill(f, 'reef', np.where(beds.astype(int) % 3 == 1, 2, 3))
        c.fill(f & (beds.astype(int) != move(beds.astype(int), 0, 1)) & (noise(h, w, 4, seed + 7 + k) > .34), 'reef', 1)
        c.fill(f & (xx > np.percentile(xx[f], 74)), 'reef', 1)
        c.fill(f & ~move(f, 1, 0) & ~t, 'reef', 4)
        c.fill(f & ~move(f, 0, -2), 'reef', 1); c.fill(f & ~move(f, 0, -1), 'reef', 0)
        lip = (2.6 * noise(1, w, 3, seed + 20 + k)[0] - .6).clip(0)
        green = t | (f & np.any([move(t, 0, d) & (lip >= d) for d in (1, 2)], axis=0))
        c.fill(move(green, 0, 1) & f & ~green, 'reef', 0)
        c.fill(green, SHADY, np.clip(np.round(2.6 + (noise(h, w, 5, seed + 5) - .5) * 3 - (xx - x0) / max(1, x1 - x0) * .9), 1, 4))
        c.fill(green & ~t, SHADY, 1); c.fill(t & ~move(t, 0, 1), LAWN, 4)
        for _ in range(int(t.sum()) // 26):
            ys, xs = np.nonzero(t)
            i = g.integers(len(xs))
            c.map(int(xs[i]) - 1, int(ys[i]) - 2, TUFTS[g.integers(4)], {'a': C(LAWN, 3), 'b': C(LAWN, 4), 'd': C(SHADY, 1)})
    return c


# The roof's two pieces: the big one split down its middle, its right half fallen forward; a wedge.
SPLIT = [([(5, 13), (17, 16), (19, 31), (6, 30), (4, 24)], [(5, 13), (9, 6), (22, 5), (23, 10), (17, 16)]),
         ([(21, 16), (36, 14), (38, 27), (33, 33), (20, 34), (19, 25)], [(21, 16), (24, 9), (35, 7), (40, 11), (36, 14)])]
WEDGE = [([(4, 13), (17, 9), (24, 12), (24, 20), (17, 24), (6, 23)], [(4, 13), (8, 8), (19, 4), (25, 7), (24, 12), (17, 9)])]


def garden():
    return {'turf': turf(), 'roof_1': stand(slab(SPLIT, 4), (2, 1)), 'roof_2': stand(slab(WEDGE, 9))}


if __name__ == '__main__':  # python garden.py OUT.png: a look at them, on the cave's sand
    import sys
    from PIL import Image
    out = Image.new('RGBA', (300, 190), (122, 112, 127, 255))
    x = y = 6
    for name, (cel, about) in garden().items():
        im = cel.image()
        out.alpha_composite(im, (x, y))
        x, y = (6, 122) if name == 'turf' else (x + im.width + 10, y)
    out.resize((1200, 760), Image.NEAREST).save(sys.argv[1])
