"""The shells of the rooms: back walls, the other walls seen from above, floors, windows, doors, rugs.

`shell` paints a whole empty room of the game, so nothing in it comes twice; the small pieces (`inn_wall_mid_1`, `inn_floor_1`…)
are cut from strips closed on themselves, for a room of any other size.
python -B rooms.py [folder]: draws them all again from nothing: rooms and shells, .png, _lit.png and .json."""
import sys
from masonry import *
from rooms_kitchen import garden_floor, garden_wall, kitchen_floor, kitchen_wall


class Strip(Cel):
    """What leaves it on the right comes back on the left."""

    def dot(self, x, y, code):
        super().dot(int(x) % self.w, y, code)

    def rect(self, x0, y0, x1, y1, code):
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                self.dot(x, y, code)


def nudge(c, x, y, by):
    """One pixel `by` tones lighter or darker, on its own ramp."""
    x = int(x) % c.w if isinstance(c, Strip) else int(x)
    if 0 <= x < c.w and 0 <= y < c.h and c.c[int(y), x] >= 0:
        c.dot(x, y, int(shift(c.c[int(y), x], by)))


def end_of(c, x):
    return x + c.w if isinstance(c, Strip) else c.w


def calm(c):
    """0 at both ends of a strip, so what is random there closes on itself; 1 everywhere in a whole room."""
    xx = grid_of(c)[1]
    return np.clip(np.minimum(xx, c.w - 1 - xx) / 6, 0, 1) if isinstance(c, Strip) else np.ones((c.h, c.w))


def strokes(c, x0, y0, x1, y1, seed, every=60, long=(5, 13), light=.25):
    """The grain of a level board: long strokes that step to the next row half-way, never up to its ends."""
    g = rng(seed)
    for _ in range(max(1, (x1 - x0) * (y1 - y0 + 1) // every)):
        n = int(g.integers(*long))
        x, y, by = int(g.integers(x0 + 1, max(x0 + 2, x1 - n))), int(g.integers(y0, y1 + 1)), 1 if g.random() < light else -1
        step = int(g.integers(3, n)) if g.random() < .5 else n
        for i in range(min(n, x1 - x)):
            nudge(c, x + i, min(y1, y + (i >= step)), by)


# ---- what walls are made of. The strip is 32 high: 0..4 the timber it carries, 30 and 31 its skirting


def stones(c, y0, y1, seed, base=2, course=6, wide=(6, 14), mortar=0):
    """Field stones in dark mortar, one in nine from another quarry; big ones low, small ones to fill."""
    g = rng(seed)
    c.rect(0, y0, c.w - 1, y1, C('stone', mortar))
    y = y0
    while y <= y1:
        h = course + int(g.integers(-1, 2))
        h = y1 - y + 1 if y1 - y + 1 - h < 4 else h
        x = int(g.integers(-8, 1))
        end = end_of(c, x)
        while x < end:
            w = int(g.integers(*wide))
            w = end - x if end - x - w < 5 else w
            ramp = 'basalt' if g.random() < .11 else 'stone'
            t, lit, slope = base + int(g.choice([0, 0, 0, 0, 1, -1])), g.random() < .55, int(g.integers(0, 3))
            for j in range(h - 1):
                for i in range(w - 1):
                    if (i in (0, w - 2) and j in (0, h - 2)) or (slope == 1 and j == 0 and i > w * .6) or (slope == 2 and j == h - 2 and i < w * .35):
                        continue
                    c.dot(x + i, y + j, C(ramp, t + (lit and j == 0 and i < w * .65) - (j == h - 2 or (i == w - 2 and j > 0))))
            x += w
        y += h


def plate(c, seed, ramp='timber', t=2):
    """The beam the ceiling stood on: hewn, pegged, scarfed where two lengths meet, and its shade on the wall."""
    for y, k in enumerate((1, 0, 0, -1, -3)):
        c.rect(0, y, c.w - 1, y, C(ramp, t + k))
    strokes(c, 0, 1, c.w - 1, 3, seed, 34, (6, 18), .3)
    g = rng(seed)
    for x in range(int(g.integers(20, 40)), c.w - 12, int(g.integers(74, 104))):
        for i in range(4):
            c.dot(x + i * 2, i, C(ramp, t - 3)); c.dot(x + i * 2 + 1, i, C(ramp, t - 2))
        c.dot(x - 4, 2, C(ramp, t - 3)); c.dot(x + 11, 1, C(ramp, t - 3))
    c.shade((grid_of(c)[0] > 4) & (grid_of(c)[0] < 7), -1)


def lime(c, y0, y1, seed, warm=3, busy=1.0, cracks=1):
    """Old plaster: trowelled in wide sweeps, browned by smoke under the beam, damp at its foot, a hair crack where the house moved."""
    yy, xx = grid_of(c)
    m, ends = (yy >= y0) & (yy <= y1), calm(c)
    c.fill(m, 'plaster', warm)
    n = .5 + (.75 * noise(c.h, c.w, 34, seed, 9) + .25 * noise(c.h, c.w, 9, seed + 1, 3) - .5) * ends * busy
    if not isinstance(c, Strip):                                              # on a strip they would come back every three cells
        c.fill(m & (tidy((n > .61).astype(int), m, 2) > 0), 'plaster', warm + 1)
    brown = (yy < y0 + 1.5 + (noise(c.h, c.w, 25, seed + 3) - .3) * ends * 7) | (yy > y1 - (noise(c.h, c.w, 13, seed + 2) - .4) * ends * 5) | (n < .27)
    c.fill(m & (tidy(brown.astype(int), m, 2) > 0), 'ivory', 2)
    g = rng(seed + 9)
    for _ in range(cracks * c.w // 64):
        x, y = int(g.integers(4, c.w - 6)), y0 + 1
        for _ in range(int(g.integers(4, 9))):
            c.dot(x, y, C('ivory', 1)); y += 1; x += int(g.choice([-1, 0, 0, 1]))


def dado(c, y0, y1, seed, ramp='timber', base=2, wide=(8, 15), paint=None):
    """Boards standing side by side, no two of one width; `paint`: (ramp, tone) of the colour they had once, now on half of them."""
    g = rng(seed)
    x = 0
    while x < c.w:
        w = int(g.integers(wide[0], wide[1] + 1))
        w = c.w - x if c.w - x - w < wide[0] else w
        t = base + int(g.choice([0, 0, 0, -1]))
        c.rect(x, y0, x + w - 1, y1, C(ramp, t)); c.rect(x + w - 1, y0, x + w - 1, y1, C(ramp, t - 1)); c.rect(x + w - 1, y0, x + w - 1, y0 + int(g.integers(1, 5)), C(ramp, 0))
        for _ in range(1 + w // 6):                                                    # its grain, upright
            a, b, n = x + int(g.integers(1, w - 1)), int(g.integers(y0, y1 - 2)), int(g.integers(3, 6))
            c.rect(a, b, a, min(y1, b + n), C(ramp, t - 1))
        if paint:
            for k in range(1, w - 1):
                a, b = int(g.integers(0, 3)), int(g.integers(0, 4))
                c.rect(x + k, y0 + a, x + k, y1 - b, C(paint[0], paint[1] - (t < base) + (k == 1)))
        x += w


def rail(c, y, ramp='timber', t=3):
    c.rect(0, y, c.w - 1, y, C(ramp, t)); c.rect(0, y + 1, c.w - 1, y + 1, C(ramp, t - 1)); c.rect(0, y + 2, c.w - 1, y + 2, C(ramp, 0))


def skirting(c, ramp='timber', t=2):
    c.rect(0, 30, c.w - 1, 30, C(ramp, t)); c.rect(0, 31, c.w - 1, 31, C(ramp, 0))


def stud(c, x, y0, y1, seed, braces=0, ramp='timber', t=3):
    """An oak post, squared with an axe: its edges are not quite straight; two pegs, and the curved braces that hold the plate."""
    g = rng(seed)
    if braces:
        for side in (-1, 1):
            for k in range(braces + 1):
                y = y0 + round((braces - k) * (1 + .5 * (1 - k / braces)))
                for i, by in enumerate((1, 0, 0, -2)):
                    c.dot(x + (2 + side * (4 + k)) + (side < 0), y + i, C(ramp, t + by - (side > 0 and by > 0)))
    for i, by in enumerate((1, 0, 0, 0, -1, -2)):
        c.rect(x + i, y0, x + i, y1, C(ramp, max(0, t + by)))
    for _ in range(4):
        a, b = x + int(g.integers(1, 5)), int(g.integers(y0 + 1, y1 - 7))
        c.rect(a, b, a, b + int(g.integers(3, 8)), C(ramp, t - 1))
    y = int(g.integers(y0 + 6, y1 - 8)); c.rect(x, y, x, y + 4, C(ramp, t))    # where the axe slipped
    for y in (y0 + 2, y0 + 8):
        c.rect(x + 2, y, x + 3, y, C(ramp, 0))


# ---- the looks: each paints a wall strip and a floor, as long as it is given


def inn_wall(c):
    """The plaster and the oak of the front; on the boards, the last of the shutters' green-blue."""
    lime(c, 5, 21, 5)
    dado(c, 23, 29, 3)
    rail(c, 21); skirting(c); plate(c, 4)
    for n, x in enumerate((37,) if isinstance(c, Strip) else (40, 111, 251, 311)):      # in the inn itself: clear of its windows, one under each lamp
        stud(c, x, 5, 31, 60 + n, 7 + n % 2)


def shop_wall(c):
    """Limewashed boards, thin where hands and sacks have passed; paler where the shelves hung before the fire, their nails still in."""
    g = rng(21)
    y = 5
    for h in (6, 5, 6, 5, 3):
        x = int(g.integers(-30, 0)); end = end_of(c, x)
        while x < end:
            n = int(g.integers(28, 70)); n = end - x if end - x - n < 20 else n
            t = C('ivory', 2) if g.random() < .2 else C('plaster', 3)
            c.rect(x, y, x + n - 1, y + h - 1, t); c.rect(x, y + h - 1, x + n - 1, y + h - 1, C('ivory', 1)); c.rect(x + n - 1, y, x + n - 1, y + h - 1, C('ivory', 0))
            strokes(c, x, y, x + n - 2, y + h - 2, int(g.integers(9999)), 110, (6, 15), .6)
            x += n
        y += h
    yy, xx = grid_of(c)
    rub = (yy > 24 - (noise(c.h, c.w, 15, 66, 6) - .45) * 14 * calm(c)) & (yy < 30)
    bare = rub & (noise(c.h, c.w, 13, 67, 2) > .36)
    c.fill(bare, 'hide', np.where(noise(c.h, c.w, 9, 68, 2) > .55, 3, 2))
    for x0 in range(9, c.w - 34, 96):
        for y in (11, 18):
            for i in range(26):
                for j in range(2):
                    nudge(c, x0 + i, y + j, 1)
            c.rect(x0 + 3, y + 2, x0 + 3, y + 3, INK); c.rect(x0 + 22, y + 2, x0 + 22, y + 3, INK)
    skirting(c); plate(c, 9)


def stone_wall(c):
    """The forge's own field stones; years of smoke have settled at the top of them."""
    stones(c, 5, 31, 33, 2, 6, (7, 15))
    yy = grid_of(c)[0]
    c.shade(yy < 8 + (noise(c.h, c.w, 21, 34) - .5) * 9 * calm(c), -1)
    c.shade(yy > 28, -1)
    plate(c, 12, 'cocoa', 2)


DAMASK = ['...o...', '..ooo..', '.oo.oo.', '..ooo..', '...o...', '..o.o..', '.......', '.......']


def hall_wall(c):
    """Oak panels, and over them an old wine-red cloth whose figure shows only where the light slides on it."""
    c.rect(0, 5, c.w - 1, 14, C('wine', 1))
    for x in range(0, c.w, 12):
        c.map(x + 1, 6, DAMASK, {'o': C('wine', 0)}); c.map(x + 7, 11, DAMASK[:4], {'o': C('wine', 0)})
    c.shade(grid_of(c)[0] < 7, -1)
    c.rect(0, 15, c.w - 1, 29, C('cocoa', 2)); rail(c, 14, 'cocoa', 3)
    g, x = rng(5), 0
    while x < c.w:
        c.rect(x, 17, x + 1, 29, C('cocoa', 3)); c.rect(x, 17, x, 29, C('cocoa', 4)); c.rect(x + 23, 17, x + 23, 29, C('cocoa', 0))
        c.rect(x + 4, 19, x + 20, 27, C('cocoa', 1)); c.rect(x + 5, 20, x + 20, 27, C('cocoa', 2)); c.rect(x + 6, 21, x + 18, 25, C('cocoa', 3)); c.rect(x + 5, 27, x + 20, 27, C('cocoa', 4)); c.rect(x + 20, 20, x + 20, 27, C('cocoa', 4))
        strokes(c, x + 6, 21, x + 18, 25, int(g.integers(9999)), 26, (4, 11), .2)
        x += 24
    skirting(c, 'cocoa', 3); plate(c, 15, 'cocoa', 2)


FIGURES = [  # what Ilka's people see up there: points, and which are joined
    ([(0, 9), (7, 4), (15, 6), (22, 1), (29, 5)], [(0, 1), (1, 2), (2, 3), (3, 4)]), ([(0, 0), (8, 2), (10, 9), (2, 8), (17, 12)], [(0, 1), (1, 2), (2, 3), (3, 0), (2, 4)]),
    ([(0, 5), (6, 0), (12, 5), (6, 11), (20, 5)], [(0, 1), (1, 2), (2, 3), (2, 4)]), ([(0, 12), (5, 7), (11, 6), (15, 1)], [(0, 1), (1, 2), (2, 3)])]


def observatory_wall(c):
    """Boards painted with the sky as it stands over the roof in winter, for the nights with clouds. The gold is leaf, and thin."""
    dado(c, 5, 26, 9, 'slate', 1, (8, 13))
    yy, xx = grid_of(c)
    band = np.abs(yy - 15 - 6 * np.sin(xx / 41 + 1)) + (noise(c.h, c.w, 15, 71, 5) - .5) * 12 < 1.2
    c.fill(band & (calm(c) > .9) & (yy > 5) & (yy < 26), 'slate', np.where(noise(c.h, c.w, 9, 72, 4) > .72, 2, 1))
    for n, x in enumerate(range(6, c.w - 30, 44)):
        points, lines = FIGURES[n % len(FIGURES)]
        for a, b in lines:
            (x0, y0), (x1, y1) = points[a], points[b]
            for i in range(2, 9):
                c.dot(x + x0 + (x1 - x0) * i / 10, 10 + y0 + (y1 - y0) * i / 10, C('slate', 2))
        for k, (a, b) in enumerate(points):
            c.map(x + a - (k == 2), 10 + b - (k == 2), ['.o.', 'oWo', '.o.'] if k == 2 else ['Wo'], {'o': C('gilt', 1), 'W': C('gilt', 3)})
    g = rng(19)
    for _ in range(c.w // 5):
        x, y = int(g.integers(1, c.w - 1)), int(g.integers(7, 25))
        if c.c[y, x] // 8 == RAMP['slate']:
            c.dot(x, y, C('slate', int(g.choice([3, 3, 4]))))
    rail(c, 26, 'cocoa', 3); skirting(c, 'cocoa', 3); c.rect(0, 29, c.w - 1, 29, C('cocoa', 2)); plate(c, 18, 'cocoa', 2)


def daub(c, seed):
    """Clay and straw, what is under the plaster when the plaster has gone."""
    whole = np.ones((c.h, c.w), bool)
    n = .5 + (.7 * noise(c.h, c.w, 26, seed, 8) + .3 * noise(c.h, c.w, 7, seed + 1, 3) - .5) * calm(c) * 1.2
    c.fill(whole, 'soil', tidy(np.where(n > .62, 5, np.where(n < .33, 3, 4)), whole, 2))


def home_bare_wall(c):
    """What the fire left: daub fallen off its laths, soot, a nail with nothing on it."""
    daub(c, 71)
    yy, xx = grid_of(c)
    for x, y, rx, ry in [(24, 13, 9, 5)] if isinstance(c, Strip) else [(30, 12, 11, 5), (96, 17, 8, 5), (150, 11, 12, 4), (216, 15, 9, 6)]:
        hole = (np.hypot((xx - x) / rx, (yy - y) / ry) + (noise(c.h, c.w, 5, 5 + x, 3) - .5) * .8 < 1) & (yy > 5) & (yy < 25)
        c.fill(hole, 'hide', np.where(yy % 4 == 0, 3, np.where(yy % 4 == 3, 0, 2)))
        c.fill(hole & ((xx + yy // 4 * 5) % 23 == 0), 'hide', 0)
        c.fill(hole & (~move(hole, 0, 1) | ~move(hole, 1, 0)), 'soil', 0); c.fill(~hole & move(hole, 0, 1), 'soil', 5)
    c.shade(yy < 9 + (noise(c.h, c.w, 17, 8) - .5) * 12 * calm(c), -1)
    stones(c, 25, 31, 12, 2, 7, (7, 14))
    plate(c, 21, 'cocoa', 2)


def home_mended_wall(c):
    """Lime over the holes, each patch from another bucket, and a board where the lime ran out."""
    lime(c, 5, 22, 81, cracks=2)
    yy, xx = grid_of(c)
    for x, y, rx, ry, t in [(11, 13, 8, 5, 4)] if isinstance(c, Strip) else [(28, 13, 11, 5, 4), (92, 12, 9, 4, 4), (133, 15, 7, 4, 2), (199, 13, 13, 5, 4)]:
        patch = np.hypot((xx - x) / rx, (yy - y) / ry) + (noise(c.h, c.w, 6, 8 + x) - .5) * .6 < 1
        c.fill(patch, 'plaster' if t > 2 else 'ivory', t); c.fill(patch & ~move(patch, 0, -1), 'ivory', 2)
    for x in (27, 154):
        if x + 16 < c.w:
            c.rect(x, 9, x + 16, 14, C('hide', 3)); c.rect(x, 9, x + 16, 9, C('hide', 4)); c.rect(x, 14, x + 16, 14, C('hide', 1)); c.rect(x + 16, 10, x + 16, 14, C('hide', 1)); strokes(c, x, 10, x + 15, 13, x, 24, (4, 10), .2)
            c.rect(x + 2, 11, x + 2, 12, C('hide', 0)); c.rect(x + 14, 11, x + 14, 12, C('hide', 0))
    dado(c, 25, 29, 14, 'timber', 2, (6, 10)); rail(c, 22); skirting(c); plate(c, 24)
    for n, x in enumerate((140, 252) if c.w == 352 else ()):                  # the cottage's posts: clear of windows, lamps and what stands there
        stud(c, x, 5, 31, 70 + n, 7 + n % 2)


def home_fine_wall(c):
    """Clean lime, a thin stencilled line under the beam, a blue-grey dado: paint bought by the pot."""
    lime(c, 5, 20, 91, 4, .8, 0)
    for x in range(0, c.w, 16):
        c.rect(x, 8, x + 15, 8, C('ivory', 1)); c.map(x + 5, 9, ['m...m', '.mMm.', '..m..'], {'m': C('ivory', 1), 'M': C('rust', 2)})
    dado(c, 23, 29, 6, 'tar', 2, (8, 12)); rail(c, 20); skirting(c, 'timber', 3); plate(c, 27)
    for n, x in enumerate((72, 194, 276, 342) if c.w == 416 else ()):
        stud(c, x, 5, 31, 80 + n, 7 + n % 2)


# ---- floors


def boards(c, seed, woods, high=(6, 9), long=(46, 118), worn=None, knots=.16):
    """Boards underfoot, each from another tree: `woods` are (ramp, tone) close in light. The joints open here and shut there;
    `worn` (0..1) is where feet go: the grain comes up pale along the boards."""
    g = rng(seed)
    y = 0
    while y < c.h:
        h = int(g.integers(*high)); h = c.h - y if c.h - y - h < high[0] else h
        x = -int(g.integers(0, 60)); end = end_of(c, x)
        while x < end:
            n = int(g.integers(*long)); n = end - x if end - x - n < 24 else n
            ramp, t = woods[int(g.integers(len(woods)))]
            c.rect(x, y, x + n - 1, y + h - 1, C(ramp, t)); c.rect(x, y + h - 1, x + n - 1, y + h - 1, C(ramp, t - 1))
            k = x
            while k < x + n:                                                  # the joint: open, then tight
                m = int(g.integers(5, 20)); c.rect(k, y + h - 1, min(k + m, x + n - 1), y + h - 1, C(ramp, t - 2)); k += m + int(g.integers(16, 44))
            c.rect(x + n - 1, y, x + n - 1, y + h - 2, C(ramp, t - 2))
            c.rect(x + n - 4, y + 2, x + n - 3, y + 2, C(ramp, t - 1)); c.rect(x + 2, y + h - 3, x + 3, y + h - 3, C(ramp, t - 1))
            strokes(c, x + 1, y, x + n - 2, y + h - 2, int(g.integers(99999)), 190, (7, 22), .3)
            if g.random() < knots:
                a = x + int(g.integers(10, max(11, n - 12)))
                c.map(a, y + 1, ['..ddd..', 'dd.k.dd', '..ddd..'] if h > 6 else ['.dkd.', 'd...d'], {'d': C(ramp, t - 1), 'k': C(ramp, t - 2)})
            x += n
        y += h
    if worn is not None:
        streak = (noise(c.h, c.w, 23, seed + 1, 1.6) - .5) * .9
        c.shade(worn + streak > .86, 1)


def flags(c, seed, quarry, high=(11, 17), wide=(15, 34), worn=None):
    """Flagstones, no two alike, trodden flat: what tells them apart is their stone, a chipped corner, a joint that has opened."""
    if isinstance(c, Strip):                                                  # four cells long: smaller ones, of one stone, or the odd slab would be everywhere
        quarry, wide = quarry[:1], (12, 24)
    g = rng(seed)
    c.rect(0, 0, c.w - 1, c.h - 1, C('soot', 2))
    y = 0
    while y < c.h:
        h = int(g.integers(*high)); h = c.h - y if c.h - y - h < 8 else h
        x = -int(g.integers(0, 16)); end = end_of(c, x)
        while x < end:
            w = int(g.integers(*wide)); w = end - x if end - x - w < 11 else w
            ramp, t = quarry[int(g.integers(len(quarry)))]
            bite, left, top, lit = int(g.integers(0, 5)), int(g.integers(0, 2)), int(g.integers(0, 2)), g.random() < .45
            for j in range(h - 1):
                for i in range(w - 1):
                    if (i < left and j > h * .4) or (j < top and i > w * .5) or min(i, w - 2 - i) + min(j, h - 2 - j) == 0:
                        continue
                    if (bite == 1 and i + j < 3) or (bite == 2 and (w - 2 - i) + (h - 2 - j) < 4) or (bite == 3 and (w - 2 - i) + j < 3):
                        continue
                    c.dot(x + i, y + j, C(ramp, t + (lit and j == top and w * .1 < i < w * .5) - (j == h - 2 and i > w * .4)))
            if g.random() < .5:                                               # one side of it stands a little proud: the joint is dark there
                a, n = x + int(g.integers(2, w // 2 + 1)), int(g.integers(5, 13)); c.rect(a, y + h - 1, min(a + n, x + w - 2), y + h - 1, C('soot', 1))
            if g.random() < .5:
                a, n = y + int(g.integers(1, h // 2 + 1)), int(g.integers(3, 8)); c.rect(x + w - 1, a, x + w - 1, min(a + n, y + h - 2), C('soot', 1))
            if g.random() < .06:                                              # a crack right through
                a, b = x + int(g.integers(3, max(4, w - 4))), y + 1
                while b < y + h - 2:
                    nudge(c, a, b, -1); b += 1; a += int(g.choice([-1, 0, 1]))
            for _ in range(w * h // 150):                                     # a scratch, a stain
                a, b, n = x + int(g.integers(2, w - 5)), y + int(g.integers(2, h - 3)), int(g.integers(2, 5))
                for i in range(min(n, w - 3)):
                    nudge(c, a + i, b, -1)
            x += w
        y += h
    if worn is not None:
        c.shade((worn + (noise(c.h, c.w, 22, seed + 1, 7) - .5) * .7 > .98) & (c.c // 8 != RAMP['soot']), 1)


def earth(c, seed, worn=None):
    """Beaten earth: damp and dry in wide patches, trodden smooth in the middle, straw in the corners, stones nobody got out."""
    yy, xx = grid_of(c)
    n = .5 + (.65 * noise(c.h, c.w, 31, seed, 13) + .35 * noise(c.h, c.w, 9, seed + 1, 4) - .5) * calm(c)
    if worn is not None:
        n = n + (worn - .4) * .35
    whole = np.ones((c.h, c.w), bool)
    c.fill(whole, 'soil', tidy(np.where(n > .60, 4, np.where(n < .34, 2, 3)), whole, 2))
    g = rng(seed)
    for _ in range(c.w * c.h // 420):
        x, y, k = int(g.integers(0, c.w - 9)), int(g.integers(1, c.h - 3)), int(g.integers(4))
        if k == 0:
            c.map(x, y, ['.43.', '4332', '.21.'], {'4': C('ash', 4), '3': C('ash', 3), '2': C('ash', 2), '1': C('ash', 1)})
        elif k == 1:
            for i in range(int(g.integers(4, 8))):
                c.dot(x + i, y - i // 3, C('khaki', 3)); nudge(c, x + i, y - i // 3 + 1, -1)
        else:
            for i in range(int(g.integers(4, 9))):
                nudge(c, x + i, y, -1); nudge(c, x + i + 1, y + 1, 1)


OLD = [('hide', 2), ('hide', 2), ('hide', 2), ('soil', 2)]
WAXED = [('timber', 2), ('timber', 2), ('hide', 2)]
DARK = [('cocoa', 2), ('cocoa', 2), ('soil', 1), ('hide', 1)]
SOOTY = [('ash', 2), ('ash', 2), ('ash', 2), ('char', 3), ('cinder', 3), ('basalt', 2)]
LOOKS = {  # its wall, its floor, what the other walls' tops are made of
    'inn': (inn_wall, lambda c, w: boards(c, 3, OLD, worn=w), 'timber'), 'shop': (shop_wall, lambda c, w: boards(c, 17, OLD + [('soil', 2)], (7, 9), worn=w), 'timber'),
    'stone': (stone_wall, lambda c, w: flags(c, 44, SOOTY, worn=w), 'stone'), 'hall': (hall_wall, lambda c, w: boards(c, 12, WAXED, (5, 6), (60, 130), w, .1), 'cocoa'),
    'observatory': (observatory_wall, lambda c, w: boards(c, 29, DARK, (6, 8), worn=w), 'cocoa'), 'home_bare': (home_bare_wall, lambda c, w: earth(c, 7, w), 'stone'),
    'home_mended': (home_mended_wall, lambda c, w: boards(c, 41, OLD + OLD + [('hide', 3)], (5, 8), (30, 80), w, .3), 'timber'),
    'home_fine': (home_fine_wall, lambda c, w: boards(c, 57, [('soil', 3), ('soil', 3), ('hide', 3)], (5, 7), (50, 120), w, .08), 'timber'),
}


# ---- the walls one looks down on


def coping(c, seed, ramp):
    """A wall's top seen from above, on a strip 8 high: row 0 is its edge on the room, lit; the rest is swallowed by the dark, unevenly."""
    g = rng(seed)
    if ramp == 'stone':
        c.rect(0, 0, c.w - 1, 3, C('stone', 0))
        for y, h, t in ((0, 4, 3), (4, 4, 2)):
            x = -int(g.integers(0, 8)); end = end_of(c, x)
            while x < end:
                w = int(g.integers(7, 15)); w = end - x if end - x - w < 5 else w
                k, deep = t - (g.random() < .4), h - 1 if y == 0 else int(g.integers(1, 5))
                for j in range(min(deep, h)):
                    for i in range(w - 1):
                        if not (i in (0, w - 2) and j == deep - 1):
                            c.dot(x + i, y + j, C('stone', max(0, k - 1 - (j == h - 1) + (y == 0 and j == 0) - (y > 0) * (j > 1))))
                x += w
        return
    for y, t in enumerate((2, 2, 2, 1, 1)):
        c.rect(0, y, c.w - 1, y, C(ramp, t))
    x = int(g.integers(0, 12))
    while x < c.w - 4:                                                        # its edge catches the light where it is not yet rubbed round
        n = int(g.integers(3, 13)); c.rect(x, 0, min(x + n, c.w - 1), 0, C(ramp, 3)); x += n + int(g.integers(9, 40))
    strokes(c, 0, 1, c.w - 1, 3, seed, 30, (6, 20), .2)
    x = int(g.integers(20, 50))
    while x < c.w - 8:                                                        # two lengths halved into each other
        c.rect(x, 0, x, 2, C(ramp, 0)); c.rect(x, 2, x + 6, 2, C(ramp, 0)); c.rect(x + 6, 2, x + 6, 4, C(ramp, 0)); x += int(g.integers(66, 120))
    x = 0
    while x < c.w:                                                            # the plaster beyond it, broken off
        n, deep = int(g.integers(5, 17)), int(g.integers(5, 8))
        c.rect(x, 5, min(x + n, c.w - 1), deep, C(ramp, 0)); x += n + 1


def turned(strip, kind):
    """A coping laid on its side of the room: its row 0 towards the room."""
    codes = {'front': strip.c, 'top': strip.c[::-1], 'side_left': strip.c.T[:, ::-1], 'side_right': strip.c.T}[kind]
    c = Cel(codes.shape[1], codes.shape[0])
    c.c = codes.copy()
    if kind in ('side_left', 'top'):                                          # their edges on the room look away from the light
        c.c = np.where(grid_of(c)[{'top': 0, 'side_left': 1}[kind]] == 7, shift(c.c, -1), c.c)
    return c


def corner(c, kind, ramp):
    """Where two copings meet, on 16 x 16: `kind` tl, tr, bl, br."""
    yy, xx = np.mgrid[0:16, 0:16]
    far = np.maximum(15 - yy if kind[0] == 't' else yy, 15 - xx if kind[1] == 'l' else xx)
    rag = (noise(16, 16, 4, 5) - .5) * 3
    tones = np.array((3, 2, 2, 1, 1, 0, 0, 0))[np.clip(far, 0, 7)]
    c.fill(far + np.where(far > 4, rag, 0) < 8, ramp, tones)
    if ramp == 'stone':
        c.fill((far < 6) & ((np.abs(yy - xx if kind in ('tl', 'br') else yy + xx - 15) < 1) | (far == 3)), ramp, 0)


def threshold(ramp):
    """The way out, 32 x 16: two posts, and a stone hollowed by everyone who ever came in."""
    c = Cel(34, 18)
    c.rect(7, 1, 26, 10, C('stone', 2))
    c.map(8, 1, ['222222222222222222', '233333333333333321', '233444444444433321', '234444444444443321', '233444444444433221', '233334444433332221', '223333333333322221', '122222222222222211', '.1111111111111111.'], {q: C('stone', int(q)) for q in '1234'})
    c.rect(18, 2, 18, 4, C('stone', 1)); c.rect(17, 5, 17, 7, C('stone', 1))
    for x in (3, 26):
        for i, t in enumerate((4, 3, 2, 1)):
            c.rect(x + i + 1, 1, x + i + 1, 10, C('timber', t))
        c.rect(x + 1, 1, x + 4, 1, C('timber', 5)); c.rect(x + 2, 3, x + 2, 6, C('timber', 2)); c.rect(x + 1, 11, x + 4, 11, INK)
    c.rect(8, 11, 25, 11, INK)
    return c


# ---- whole rooms, as the game's maps have them: look, cells wide, cells high, where fires stand (px from the wall's left end), where feet go

SHELLS = {
    'inn': ('inn', 26, 12, [288], [(7, 3), (12, 4), (17, 3)]), 'shop': ('shop', 20, 12, [], [(6, 3), (9, 3), (3, 6)]), 'smith': ('stone', 20, 12, [24, 152], [(8, 4), (3, 6), (14, 6)]),
    'alchemist': ('home_mended', 20, 12, [150, 208, 240], [(9, 3), (13, 3), (4, 6)]), 'hall': ('hall', 30, 12, [272], [(9, 3), (17, 4), (22, 6)]),
    'observatory': ('observatory', 20, 12, [], [(6, 3), (12, 4), (15, 4)]), 'keep': ('stone', 20, 12, [], [(6, 5), (12, 5)]), 'morvax': ('stone', 18, 11, [88], [(7, 4), (2, 4), (12, 4)]),
    'home_bare': ('home_bare', 15, 12, [136], [(6, 4), (9, 3)]), 'home_mended': ('home_mended', 26, 12, [96], [(4, 4), (14, 4), (20, 4)]), 'home_fine': ('home_fine', 30, 12, [96], [(4, 4), (14, 4), (21, 6)]),
    'castle': ('castle', 39, 22, [96], [(19, 6), (8, 5), (30, 8), (2, 7), (2, 13), (2, 18), (36, 7), (36, 13), (36, 18)], 19),
    'pets': ('pets', 30, 14, [208], [(14, 6), (6, 5), (6, 9), (22, 10)], None),
    'chamber': ('chamber', 30, 14, [80], [(22, 7), (12, 6)], None),
    'library': ('library', 30, 14, [], [(5, 7), (21, 7)], None),
    'kitchen': ('kitchen', 30, 14, [240], [(13, 4), (6, 6), (21, 6)], None),
    'garden': ('garden', 30, 14, [], [(9, 7), (14, 9), (21, 7)], None),
    'armoury': ('armoury', 30, 14, [], [(14, 6), (24, 6)], None),
    'war': ('war', 27, 14, [72], [(13, 9), (5, 8), (21, 7)], 13),
}
SIDE = {  # the doors through side walls: which wall, and the upper of the two rows of the map it opens on. A room's and the hall's give on one passage
    'castle': (('left', 6), ('left', 12), ('left', 17), ('right', 6), ('right', 12), ('right', 17)), 'pets': (('right', 6),),
    'chamber': (('right', 6),), 'kitchen': (('right', 6),), 'library': (('left', 6),), 'garden': (('left', 6),), 'armoury': (('left', 6),),
}


def castle_wall(c):
    """Dressed stone, carried here one cart at a time; a painted band runs right round under the cornice."""
    ashlar(c, 0, 5, c.w - 1, 31, 71, 3, 6, 17)
    c.shade(grid_of(c)[0] > 27, -1)
    c.rect(0, 9, c.w - 1, 12, C('wine', 1)); c.rect(0, 8, c.w - 1, 8, C('gilt', 1)); c.rect(0, 13, c.w - 1, 13, C('gilt', 0))
    for x in range(3, c.w, 8):
        c.map(x, 10, ['gg', 'gg'] if x % 16 == 3 else ['..', 'gg'], {'g': C('gilt', 1)})
    c.rect(0, 0, c.w - 1, 4, C('stone', 3)); c.rect(0, 0, c.w - 1, 0, C('stone', 5)); c.rect(0, 3, c.w - 1, 4, C('stone', 2)); c.rect(0, 5, c.w - 1, 5, C('stone', 0)); c.rect(0, 6, c.w - 1, 6, C('stone', 2))
    c.rect(0, 29, c.w - 1, 31, C('stone', 2)); c.rect(0, 29, c.w - 1, 29, C('stone', 4)); c.rect(0, 31, c.w - 1, 31, C('stone', 0))


NAVE = (12, 11)                                                               # its first cell from the left wall's face, and how many
CLOTH = (16, 17)                                                              # the red cloth: its first cell from the left wall's face, and the row it stops short of


def carpet(c, x0, x1, y0, y1, first):
    """The red cloth of the way up: gilt down both sides, a stamp of gold every two paces, trodden dull in the middle. `first`: the row of
    the first stamp, so that what lies on the dais goes on with the same."""
    c.rect(x0, y0, x1, y1, C('wine', 1))
    for a, b in ((x0, 1), (x1, -1)):
        for i, (ramp, t) in enumerate((('wine', 0), ('gilt', 1), ('gilt', 2), ('wine', 0), ('wine', 2), ('wine', 0))):
            c.rect(a + i * b, y0, a + i * b, y1, C(ramp, t))
    mid, g = (x0 + x1) // 2, rng(29)
    for k, y in enumerate(range(first, y1 - 2, 12)):
        rows = ['....g....', '...grg...', '..gr.rg..', '.gr.g.rg.', '..gr.rg..', '...grg...', '....g....'] if k % 2 == 0 else ['...', '.g.', 'grg', '.g.', '...']
        for j, row in enumerate(rows):
            for i, q in enumerate(row):
                if q != '.' and y0 <= y + j <= y1:
                    c.dot(mid - len(row) // 2 + i + 1, y + j, C('gilt', 1) if q == 'g' else C('wine', 2))
    for _ in range((y1 - y0) // 9):                                           # what boots have done to it
        a, b, n = mid + int(g.integers(-11, 6)), int(g.integers(y0 + 2, y1 - 1)), int(g.integers(4, 10))
        for i in range(n):
            if c.c[b, a + i] == C('wine', 1):
                c.dot(a + i, b, C('wine', 2))


def castle_floor(c, worn):
    """Waxed boards down both sides, where one lives; between the pillars, two pale stones in slabs of two paces, a dark one let in where four
    meet; and from the dais to the door the red cloth, in one length."""
    boards(c, 63, WAXED, (5, 7), (50, 120), worn, .08)
    x0, n = NAVE[0] * 16, NAVE[1] * 16
    s, g = Cel(n, c.h), rng(9)
    for j in range(c.h // 32 + 1):
        for i in range(-1, NAVE[1] // 2 + 1):
            x, y, t = n // 2 - 64 + i * 32, j * 32, 2 + (i + j) % 2
            s.rect(x, y, x + 31, y + 31, C('ash', t)); s.rect(x, y + 31, x + 31, y + 31, C('soot', 2)); s.rect(x + 31, y, x + 31, y + 31, C('soot', 2))
            a = int(g.integers(5, 12)); s.rect(x + a, y, x + a + int(g.integers(5, 13)), y, C('ash', t + 1))
            for _ in range(int(g.integers(1, 4))):                            # a scratch, a vein in the stone
                a, b = x + int(g.integers(6, 20)), y + int(g.integers(5, 27))
                for k in range(int(g.integers(3, 8))):
                    nudge(s, a + k, b - k // 3, -1)
            if g.random() < .16:                                              # a crack across
                a, b = x + int(g.integers(6, 20)), y + 1
                while b < y + 30:
                    nudge(s, a, b, -1); b += 1; a += int(g.choice([0, 0, 0, 1, -1]))
    for j in range(1, c.h // 32 + 1):
        for i in range(NAVE[1] // 2 + 2):
            x, y = n // 2 - 64 + (i - 1) * 32 + 31, j * 32 - 1
            for k in range(-4, 5):
                s.rect(x - 4 + abs(k), y + k, x + 4 - abs(k), y + k, C('basalt', 2 if k > -3 else 3))
            s.rect(x, y + 4, x, y + 4, C('basalt', 0))
    if worn is not None:
        s.shade((worn[:, x0:x0 + n] + (noise(c.h, n, 22, 12, 7) - .5) * .7 > .98) & (s.c // 8 != RAMP['soot']), 1)
    for x in (0, n - 5):                                                      # the kerb the pillars stand by
        s.rect(x, 0, x + 4, c.h - 1, C('stone', 2)); s.rect(x, 0, x, c.h - 1, C('stone', 3)); s.rect(x + 4, 0, x + 4, c.h - 1, C('stone', 0))
        for y in range(9, c.h, 19):
            s.rect(x, y, x + 4, y, C('stone', 1))
    c.put(s, x0, 0)
    a, foot = CLOTH[0] * 16 + 2, CLOTH[1] * 16
    c.shade((grid_of(c)[1] > a) & (grid_of(c)[1] < a + 46) & (grid_of(c)[0] > 56) & (grid_of(c)[0] < foot + 1), -1)      # it has a thickness
    carpet(c, a, a + 43, 56, foot - 5, 65)
    c.rect(a, foot - 7, a + 43, foot - 6, C('gilt', 2)); c.rect(a, foot - 5, a + 43, foot - 5, C('wine', 0))
    for x in range(a, a + 44, 2):
        c.rect(x, foot - 4, x, foot - 3 + (x % 6 == 1), C('hide', 4))


def pets_floor(c, worn):
    """The hall's boards, longer trodden by more feet; stone before the fire, where sparks fall; and what claws have written here and there."""
    boards(c, 85, WAXED, (5, 7), (50, 120), worn, .08)
    x0, x1, deep = 7 * 16, 19 * 16 - 1, 50                                    # the hearth's stone, its kerb on three sides
    s = Cel(x1 - x0 + 1, deep)
    flags(s, 91, [('ash', 3), ('ash', 3), ('ash', 2)], (14, 18), (22, 38))
    s.rect(0, deep - 4, s.w - 1, deep - 1, C('stone', 2)); s.rect(0, deep - 4, s.w - 1, deep - 4, C('stone', 3)); s.rect(0, deep - 1, s.w - 1, deep - 1, C('stone', 0))
    for x in (0, s.w - 4):
        s.rect(x, 0, x + 3, deep - 1, C('stone', 2)); s.rect(x, 0, x, deep - 1, C('stone', 3)); s.rect(x + 3, 0, x + 3, deep - 1, C('stone', 0))
    for x in range(23, s.w - 8, 31):
        s.rect(x, deep - 3, x, deep - 2, C('stone', 1))
    c.put(s, x0, 0)
    for x, y, long, lean in ((58, 70, 13, -1), (344, 118, 11, -1), (372, 60, 12, 1), (176, 142, 12, 1), (322, 74, 10, -1)):   # three claws at a time
        for k in range(3):
            for i in range(long - abs(k - 1) * 2):
                if (i + k) % 7 != 5:
                    nudge(c, x + k * 3 + lean * (i // 3), y + i + k, -1)


def chamber_floor(c, worn):
    """Walnut laid in herringbone, a straight border along the walls: a floor for bare feet, polished by somebody who sang."""
    yy, xx = grid_of(c)
    g = rng(101)
    c.fill(yy >= 0, 'cocoa', 3)
    long, high = 24, 8                                                        # a chevron's half, and how far down the next one lies
    col = xx // long
    up = np.where(col % 2 == 0, xx % long, long - 1 - xx % long) // 2
    row = (yy + up) // high
    tone = np.array([[int(g.choice([0, 0, 0, 0, 1, -1])) for _ in range(c.w // long + 2)] for _ in range(c.h // high + 4)])
    pick = tone[row, col]
    c.fill(pick == 1, 'umber', 2); c.fill(pick == -1, 'chestnut', 2)
    c.fill((yy + up) % high == high - 1, 'cocoa', 2)
    c.shade((xx % long == long - 1) & (yy % 2 == 0), -1)
    x0, x1, y1 = 13, c.w - 14, c.h - 14
    edge = (xx < x0) | (xx > x1) | (yy < 9) | (yy > y1)
    c.fill(edge, 'cocoa', 2); c.fill(edge & ((xx == x0 - 1) | (xx == x1 + 1) | (yy == 8) | (yy == y1 + 1)), 'cocoa', 1)
    c.fill(edge & (((xx == x0 - 4) | (xx == x1 + 4)) & (yy >= 5) & (yy <= y1 + 4) | ((yy == 5) | (yy == y1 + 4)) & (xx >= x0 - 4) & (xx <= x1 + 4)), 'hide', 3)   # a thread of pale wood in it
    strokes(c, 14, 10, x1 - 1, y1 - 1, 103, 420, (4, 9), .5)
    if worn is not None:
        c.shade((worn + (noise(c.h, c.w, 23, 104, 1.6) - .5) * .9 > .86) & ~edge, 1)


def library_floor(c, worn):
    """Pale oak in great squares, a dark key at each corner: whoever laid it counted, and it comes out right."""
    yy, xx = grid_of(c)
    g = rng(103)
    wide, high = 32, 24
    ax, ay = (c.w - 13 * wide) // 2, 8
    u, v = (xx - ax) % wide, (yy - ay) % high
    col, row = (xx - ax) // wide, (yy - ay) // high
    tone = np.array([[int(g.choice([0, 0, 0, 0, 0, 1])) for _ in range(20)] for _ in range(20)])[row % 20, col % 20]
    c.fill(yy >= 0, 'oak', 3); c.fill(tone == 1, 'hide', 3)
    across = (col + row) % 2 == 0                                             # boards one way, then the other
    c.shade(across & (v % 6 == 5), -1); c.shade(~across & (u % 8 == 7), -1)
    c.shade((u == 0) | (v == 0), -1); c.shade((u == 1) | (v == 1), 1)
    strokes(c, 2, 2, c.w - 3, c.h - 3, 107, 380, (4, 10), .5)
    du, dv = np.minimum(u, wide - u), np.minimum(v, high - v)
    c.fill(du / 5 + dv / 4 < 1, 'cocoa', 2); c.fill((du / 5 + dv / 4 < 1) & (du / 5 + dv / 4 >= .75), 'cocoa', 1)
    if worn is not None:
        c.shade(worn + (noise(c.h, c.w, 23, 108, 1.6) - .5) * .9 > .86, 1)


def war_wall(c):
    """The castle's stone again, under a long hanging of green cloth the draughts can't get through: a gilt rod, slow folds, a hem of gold."""
    castle_wall(c)
    yy, xx = grid_of(c)
    fold = np.sin(xx / 5.1) + .6 * np.sin(xx / 2.3 + 1.7)
    cloth = (yy >= 8) & (yy <= 27)
    c.fill(cloth, 'moss', np.where(fold > .75, 2, np.where(fold < -.7, 0, 1)))
    c.rect(0, 7, c.w - 1, 7, C('gilt', 2)); c.rect(0, 8, c.w - 1, 8, C('gilt', 0)); c.rect(0, 9, c.w - 1, 9, C('moss', 0))
    c.rect(0, 25, c.w - 1, 25, C('gilt', 1)); c.rect(0, 26, c.w - 1, 26, C('moss', 0))
    for x in range(1, c.w, 3):
        c.dot(x, 27, C('gilt', 1)); c.dot(x + 1, 27, C('stone', 1)); c.dot(x + 2, 27, C('stone', 1))
    for x in range(6, c.w, 12):                                               # the rings it runs on
        c.rect(x, 6, x + 1, 8, C('gilt', 3)); c.dot(x + 1, 8, C('gilt', 1))


def war_floor(c, worn):
    """Dark boards, and let into them under the table the winds of the whole country: sixteen points of pale and red wood in a ring of oak."""
    boards(c, 139, DARK, (6, 9), (50, 120), worn, .1)
    yy, xx = grid_of(c)
    mid, cy = c.w / 2 - .5, 87.5
    x, y = (xx - mid) / 1.0, (yy - cy) / .78
    far, turn = np.hypot(x, y), np.arctan2(y, x)
    for r0, r1, ramp, t in ((84, 88, 'cocoa', 1), (78, 84, 'oak', 2), (76, 78, 'gilt', 1), (40, 42, 'oak', 2)):
        c.fill((far >= r0) & (far < r1), ramp, t)
    for k in range(16):                                                       # the small studs of the ring
        a = (k + .5) * np.pi / 8
        px, py = mid + np.cos(a) * 81, cy + np.sin(a) * 81 * .78
        c.fill((np.abs(xx - px) + np.abs(yy - py)) < 2.4, 'gilt', 2)
    for points, long, wide, off, light, dark in ((8, 62, 13, np.pi / 8, ('rust', 2), ('rust', 1)), (8, 74, 17, 0, ('hide', 4), ('hide', 2))):
        for k in range(points):
            a = off + k * 2 * np.pi / points
            d = (turn - a + np.pi) % (2 * np.pi) - np.pi
            along, side = far * np.cos(d), far * np.sin(d)
            reach = np.where(along < wide, along, (long - along) * wide / (long - wide))
            m = (along > 0) & (along < long) & (np.abs(side) < reach * .62)
            c.fill(m & (side <= 0), *light); c.fill(m & (side > 0), *dark)
    c.fill(far < 5, 'gilt', 2); c.fill(far < 3, 'gilt', 1)
    strokes(c, 2, 2, c.w - 3, c.h - 3, 149, 300, (4, 10), .5)
    if worn is not None:
        c.shade((worn + (noise(c.h, c.w, 23, 151, 1.6) - .5) * .9 > .9) & (far < 88), -1)


def armoury_floor(c, worn):
    """Broad boards that have had things dropped on them."""
    boards(c, 127, OLD, (6, 9), (46, 118), worn, .14)


GREAT = {  # a look of one whole room, never cut into small pieces
    'castle': (castle_wall, castle_floor, 'stone'), 'pets': (castle_wall, pets_floor, 'stone'),
    'chamber': (castle_wall, chamber_floor, 'stone'), 'library': (castle_wall, library_floor, 'stone'),
    'kitchen': (kitchen_wall, kitchen_floor, 'stone'), 'garden': (garden_wall, garden_floor, 'stone'),
    'armoury': (castle_wall, armoury_floor, 'stone'), 'war': (war_wall, war_floor, 'stone'),
}


SIGNS = {  # on the back wall of each way out of the hall, a cloth that says what is behind: its dye, its gold figure
    ('left', 6): (('boot', 3), ['...gg..gg...', '...gg..gg...', '.gg.gg.gg.gg', '.gg......GG.', '....gggg....', '...gggggg...', '...ggggGG...', '....g..G....']),
    ('left', 12): (('tar', 2), ['g...........', 'g...........', 'gww.........', 'gwwGGGGGGGgg', 'ggggggggggGg', 'g..........g', 'g..........g']),
    ('left', 17): (('rust', 2), ['....gggg....', '...g....g...', '..g......g..', '.gggggggggg.', '..GGGGGGGG..', '..ggggggGG..', '..ggggggGG..', '..ggggggGG..', '...ggggGG...', '...g....g...']),
    ('right', 6): (('hex', 1), ['.gggg.gggg..', 'gwwwwgwwwwg.', 'gwGGwgwGGwg.', 'gwwwwgwwwwg.', 'gwGGwgwGGwg.', 'gwwwwgwwwwg.', 'ggggwgwgggg.', '....ggg.....']),
    ('right', 12): (('wine', 2), ['.ggggggggg..', '.gGGGgwwwg..', '.gGGGgwwwg..', '.gGGGgwwwg..', '.ggggggggg..', '.gwwwgGGGg..', '..gwwgGGg...', '...gwgGg....', '....ggg.....', '.....g......']),
    ('back', 27): (('moss', 1), ['g..........g', 'gg........gg', '.gg......gg.', '..gg....gg..', '...gg..gg...', '....gggg....', '.....gg.....', '.G..gggg..G.', '..GGg..gGG..', '..GG....GG..', '.G..G..G..G.']),
    ('right', 17): (('leaf', 1), ['........ggg.', '......ggGgg.', '....ggggGgg.', '...ggggGggg.', '..ggggGggg..', '..gggGgggg..', '..ggGgggg...', '..gGgggg....', '..G.........', '.G..........']),
}


def sign(c, x, y, cloth, figure):
    """That cloth, 16 x 24, from a gilt rod at `y`."""
    yy, xx = grid_of(c)
    m = (xx >= x + 1) & (xx <= x + 14) & (yy >= y + 2) & (yy <= y + 23 - np.abs(xx - x - 7.5) * .45)
    c.fill(grow(m) & (yy > y + 1), 'ink', 1)
    ramp, t = cloth
    c.fill(m, ramp, t); c.fill(m & (xx == x + 1), ramp, t + 1); c.fill(m & (xx > x + 11), ramp, t - 1); c.fill(m & (yy == y + 2), ramp, t - 1)
    c.fill(m & ~move(m, 0, -1), 'gilt', 1); c.fill(m & move(~move(m, 0, -1), 0, -1) & m, ramp, t - 1)
    c.rect(x, y, x + 15, y + 1, C('gilt', 1)); c.rect(x, y, x + 13, y, C('gilt', 3))
    c.map(x + 2, y + 5 + (10 - len(figure)) // 2, figure, {'g': C('gilt', 3), 'G': C('gilt', 1), 'w': C('plaster', 5)})


def archway(c, x, y, seed):
    """A way through the back wall, two cells wide (`x`, `y`: their corner): a stone arch, its two leaves folded back into the thickness of the
    wall, and behind it a passage with somebody's candle at its end."""
    yy, xx = grid_of(c)
    u, v = xx - x, yy - y
    def arch(half, top):
        return (v <= 31) & (np.abs(u - 15.5) < half) & ((v >= top + half) | (np.hypot(u - 15.5, v - top - half) < half))
    rim, hole = arch(16, 1), arch(11.5, 5.5)
    c.fill(grow(rim) & ~rim & (v <= 31), 'stone', 0)
    turn = np.degrees(np.arctan2(v - 17, u - 15.5))
    stone = np.where(v < 17, ((turn + 180) // 22).astype(int), 20 + (v - 17) // 5)
    c.fill(rim, 'stone', 3 + (stone * 7 % 3 == 0)); c.fill(rim & ((stone != move(stone, 1, 0)) | (stone != move(stone, 0, 1))) & rim, 'stone', 1)
    c.fill(rim & ~move(rim, 1, 1), 'stone', 5); c.fill(rim & ~move(rim, -1, 0), 'stone', 2); c.fill(grow(hole) & ~hole & rim, 'stone', 1)
    c.fill(hole, 'ink', 1); c.fill(hole & (v > 15), 'soot', 0)
    end = (np.abs(u - 15.5) < 5) & (v >= 12) & (v <= 20)                      # the far door, a light in it
    c.fill(end & hole, 'soot', 1); c.fill(end & (np.abs(u - 15.5) < 4) & (v >= 13), 'rust', 1)
    c.rect(x + 15, y + 15, x + 16, y + 17, C('gilt', 3)); c.rect(x + 15, y + 18, x + 16, y + 20, C('hide', 4))
    ground = hole & (v >= 21)
    c.fill(ground, 'ash', np.where(v > 27, 2, 1)); c.fill(ground & ((v == 21) | (v == 25) | (v == 29)), 'soot', 1)
    c.fill(ground & (np.abs(u - 15.5) < (v - 18) * .5), 'ash', np.where(v > 25, 3, 2))
    for a, b in ((5, 7), (24, 26)):                                           # the leaves, edge on
        c.fill(hole & (u >= a) & (u <= b), 'oak', 2); c.fill(hole & (u == (b if a < 10 else a)), 'oak', 0)
        for k in (12, 26):
            c.fill(hole & (u >= a) & (u <= b) & (v == k), 'blackiron', 3)
    c.rect(x, y + 30, x + 31, y + 31, C('stone', 3)); c.rect(x, y + 30, x + 31, y + 30, C('stone', 5)); c.rect(x + 9, y + 30, x + 22, y + 30, C('stone', 4))


def passage(c, right, row, seed, says=None):
    """A way through a side wall at `row` and the one under it, into a covered passage: its back wall, its worn flags, going off into the dark.
    `says`: its sign, one of SIGNS."""
    face, ground = Cel(32, 32), Cel(32, 32)
    ashlar(face, 0, 0, 31, 31, seed, 3, 6, 15); face.rect(0, 29, 31, 31, C('stone', 2)); face.rect(0, 29, 31, 29, C('stone', 4)); face.rect(0, 31, 31, 31, C('stone', 0))
    flags(ground, seed + 1, [('ash', 3), ('ash', 3), ('ash', 2)], (9, 12), (12, 20))
    x0, y0 = (c.w - 32 if right else 0), 16 + row * 16
    far = np.arange(32)[None, :] if right else 31 - np.arange(32)[None, :]    # how deep into the passage, from the room
    for cel, y in ((face, 0), (ground, 5)):
        rag = (noise(32, 32, 7, seed + y, 5) - .5) * 5
        for deep in (8, 13, 18, 23):
            cel.shade(far + rag > deep, -1)
        cel.fill(far + rag > 28, 'ink', 2)
    c.put(face, x0, y0 - 32); c.put(ground, x0, y0)
    if says:
        sign(c, x0 + (11 if right else 5), y0 - 31, *says)
    wall_x = c.w - 32 if right else 24                                        # the wall itself, cut through: its thickness is one hollowed stone
    c.rect(wall_x, y0 - 40, wall_x + 7, y0 - 1, C('stone', 0))
    for y, n, kind in ((y0 - 40, 24, 'top'), (y0 + 32, 24, 'front')):
        s = Cel(n, 8)
        coping(s, seed + y, 'stone')
        s = turned(s, kind)
        s.shade((far[:, 8:] if right else far[:, :24]) > 18, -1); s.shade((far[:, 8:] if right else far[:, :24]) > 24, -1)
        c.put(s, x0 + (8 if right else 0), y)
    s = Cel(36, 8)
    coping(s, seed + 7, 'stone')
    c.put(turned(s, 'side_right' if right else 'side_left'), wall_x, y0 - 40)
    c.map(wall_x, y0, ['32222223'] + ['23333332', '23444432', '23444432', '23444432'] * 7 + ['23333332', '22333322', '12222221'], {q: C('stone', int(q)) for q in '1234'})
    c.rect(wall_x, y0 + 15, wall_x + 7, y0 + 15, C('stone', 1)); c.rect(wall_x + 2, y0 + 16, wall_x + 5, y0 + 16, C('stone', 4))
    for y in (y0 - 5, y0 + 32):                                               # a dressed block at each end of the cut, a gilt ring let into it
        c.rect(wall_x - 1, y, wall_x + 8, y + 4, C('stone', 3)); c.rect(wall_x - 1, y, wall_x + 8, y, C('stone', 5)); c.rect(wall_x - 1, y, wall_x - 1, y + 4, C('stone', 4))
        c.rect(wall_x + 8, y + 1, wall_x + 8, y + 4, C('stone', 1)); c.rect(wall_x - 1, y + 4, wall_x + 8, y + 4, C('stone', 1)); c.rect(wall_x + 2, y + 2, wall_x + 5, y + 2, C('gilt', 1)); c.dot(wall_x + 2, y + 2, C('gilt', 3))
    c.rect(c.w - 1 if right else 0, 0, c.w - 1 if right else 0, c.h - 1, -1)


def shell(name):
    """An empty room, whole. The picture is the room's cells and one row over them; (0, 16) is the corner of cell (0, 0)."""
    look, w, h, fires, ways, out = (*SHELLS[name], 8)[:6]                      # `out`: the door's cell, None for a room with none but in its side
    wall, floor, ramp = {**LOOKS, **GREAT}[look]
    seed = sum(map(ord, name))
    c = Cel(w * 16, h * 16 + 16)
    inner, deep = (w - 4) * 16, (h - 4) * 16
    way = ((out - 1.5) * 16, deep) if out else (inner if SIDE[name][0][0] == 'right' else 0, 80)
    face = Cel(inner, 32)
    wall(face)
    yy, xx = grid_of(face)
    for x in fires:                                                          # smoke, over every fire: plaster goes brown, stone and wood dark
        sooted = (yy > 4) & (np.abs(xx - x) + (noise(32, inner, 7, seed + x) - .5) * 22 < 34 - yy)
        lime_ = face.c // 8 == RAMP['plaster']
        face.shade(sooted & ~lime_, -1); face.fill(sooted & lime_, 'ivory', np.where(np.abs(xx - x) + noise(32, inner, 9, seed + x + 1, 5) * 12 > 20, 2, 1))
    ground = Cel(inner, deep)
    yy, xx = grid_of(ground)
    worn = np.zeros((deep, inner))
    for a, b in ways:                                                        # from the door to where one goes, each bends a little
        x0, y0, x1, y1 = *way, (a - 1.5) * 16, (b - 1.5) * 16
        k = np.clip(((xx - x0) * (x1 - x0) + (yy - y0) * (y1 - y0)) / ((x1 - x0) ** 2 + (y1 - y0) ** 2), 0, 1)
        worn = np.maximum(worn, 1 - np.hypot(xx - x0 - k * (x1 - x0) - 7 * np.sin(k * 3), yy - y0 - k * (y1 - y0)) / 34)
    floor(ground, worn)
    for x in fires:                                                          # soot at the foot of each fire; the floor past it is kept for its light
        ground.shade(np.hypot((xx - x) / 26, (yy - 5) / 9) + (noise(deep, inner, 9, seed + x + 2, 5) - .5) * .8 < .92, -1)
    ground.shade(yy < 3 + (noise(deep, inner, 13, seed) > .5) * 2, -1); ground.shade(xx < 2 + (noise(deep, inner, 11, seed + 1) > .5), -1)
    c.put(face, 32, 16); c.put(ground, 32, 48)
    if name == 'castle':                                                      # to the war room, its cloth beside it
        archway(c, 27 * 16, 16, seed); sign(c, 26 * 16 - 4, 17, *SIGNS['back', 27])
    for kind, n, x, y in (('top', inner, 32, 8), ('front', inner, 32, (h - 1) * 16), ('side_left', deep, 24, 48), ('side_right', deep, inner + 32, 48), ('side_left', 32, 24, 16), ('side_right', 32, inner + 32, 16)):
        s = Cel(n, 8)
        coping(s, seed + x + y, ramp)
        c.put(turned(s, kind), x, y)
    for kind, x, y in (('tl', 16, 0), ('tr', inner + 32, 0), ('bl', 16, (h - 1) * 16), ('br', inner + 32, (h - 1) * 16)):
        s = Cel(16, 16)
        corner(s, kind, ramp)
        c.put(s, x, y)
    if out:
        c.put(threshold(ramp), out * 16 - 9, (h - 1) * 16 - 1)
    for side, row in SIDE.get(name, ()):
        passage(c, side == 'right', row, seed + row - 6, SIGNS[side, row] if name == 'castle' else None)
    return c, {'foot': [w * 8, h * 16 + 15], 'room': [w, h], 'look': look}


# ---- windows and doors, on a canvas as high as the wall

GLASS_IN = {  # leaded panes from inside: (by day, at night). Old glass, no two of one tint
    'a': (C('mist', 5), C('blue', 1)), 'b': (C('mist', 4), C('blue', 1)), 'c': (C('mist', 3), C('blue', 0)), 'd': (C('ice', 3), C('blue', 0)), 'e': (C('mist', 2), C('ink', 2)), 'w': (C('mist', 5), C('blue', 3)),
    'l': (C('soot', 2), C('ink', 0)), 'k': C('cocoa', 0), 'T': C('timber', 3), 'S': C('timber', 4), 'H': C('timber', 5), 't': C('timber', 2), 'R': C('timber', 1)}


def window(kind='plain'):
    """20 x 18, two casements of small leaded panes. Sela's have a linen valance; on one sill a pot of thyme, on another the bread."""
    c = Cel(22, 34)
    c.rect(1, 5, 20, 20, C('timber', 3)); c.rect(1, 5, 20, 5, C('timber', 4)); c.rect(1, 5, 1, 20, C('timber', 4)); c.rect(20, 6, 20, 20, C('timber', 1))
    c.rect(3, 7, 18, 19, C('cocoa', 0))
    panes = ['aabb', 'abbc', 'bacd', 'bbde', 'cdee']
    for j, row in enumerate(panes):
        for i, q in enumerate(row):
            x, y = 4 + i * 3 + (i > 1) * 2 + (i % 2), 8 + j * 2 + (j > 0) + (j > 1) + (j > 2) - (j > 3)
            for dy in range(2):
                for dx in range(3 - (i % 2 == 0) * 0):
                    if x + dx <= 17 and y + dy <= 18:
                        c.map(x + dx, y + dy, [q], GLASS_IN)
    for x in (7, 14):
        c.rect(x, 8, x, 18, C('soot', 2))
    for y in (10, 13, 16):
        c.rect(4, y, 9, y, C('soot', 2)); c.rect(12, y, 17, y, C('soot', 2))
    c.rect(10, 7, 11, 19, C('timber', 3)); c.rect(10, 7, 10, 19, C('timber', 4)); c.rect(11, 8, 11, 19, C('timber', 1))
    c.map(5, 8, ['..w', '.w.', 'w..'], GLASS_IN); c.map(15, 11, ['.w', 'w.'], GLASS_IN)
    c.rect(1, 20, 20, 21, C('timber', 3)); c.rect(1, 20, 20, 20, C('timber', 5)); c.rect(2, 22, 19, 22, C('timber', 0))
    linen = {q: C('plaster', t) for q, t in zip('1234', (1, 2, 3, 4))}
    if kind != 'plain':
        c.rect(1, 4, 20, 4, C('blackiron', 2)); c.map(1, 5, ['43343344334334334332', '43243344323344324332', '43243243323342324232', '3214324322334231.321', '.w.wr.wrw.rwrw..wr.w'], {**linen, 'w': C('wine', 2), 'r': C('wine', 1)})
    if kind == 'bread':
        c.map(4, 15, ['....5444....', '..54434433..', '.544324332..', '443332232221', '.2222222221.', '777777777776'], {'5': C('tan', 4), '4': C('tan', 3), '3': C('umber', 3), '2': C('umber', 2), '1': C('umber', 1), '7': C('timber', 4), '6': C('timber', 1)})
    if kind == 'thyme':
        c.map(13, 14, ['.m.mM.', 'mMmmMm', '.mMmm.', '.rrrr.', '.rqqp.', '.qqpp.'], {'m': C('moss', 2), 'M': C('moss', 3), 'r': C('rust', 3), 'q': C('rust', 2), 'p': C('rust', 1)})
    return c, {'foot': [11, 33], 'hung': True, 'panes': [4, 8, 14, 11]}


def window_stone():
    """Two lights in a thick wall, an iron bar across each."""
    c = Cel(22, 34)
    c.rect(1, 5, 20, 22, C('stone', 2)); c.rect(1, 5, 20, 5, C('stone', 3)); c.rect(1, 5, 1, 21, C('stone', 3)); c.rect(20, 6, 20, 22, C('stone', 0))
    for x in (4, 12):
        c.rect(x, 8, x + 5, 19, C('ink', 0)); c.rect(x + 1, 7, x + 4, 7, C('ink', 0)); c.rect(x - 1, 8, x - 1, 19, C('stone', 1)); c.rect(x, 6, x + 5, 6, C('stone', 1))
        c.map(x + 1, 8, ['.ab.', 'aabb', 'awbc', 'wabc', 'abbc', 'abcc', 'bbcd', 'bccd', 'bcde', 'cdde', 'cdee'], GLASS_IN)
        c.rect(x + 1, 11, x + 4, 11, C('blackiron', 1)); c.rect(x + 1, 15, x + 4, 15, C('blackiron', 1))
    for y in (10, 16):
        c.rect(1, y, 2, y, C('stone', 1)); c.rect(18, y, 20, y, C('stone', 0))
    c.rect(1, 20, 20, 21, C('stone', 3)); c.rect(2, 20, 12, 20, C('stone', 4)); c.rect(1, 22, 20, 22, C('stone', 0)); c.rect(14, 20, 14, 21, C('stone', 1))
    return c, {'foot': [11, 33], 'hung': True, 'panes': [4, 8, 14, 11]}


def door_in():
    """A door from its bare side: planks, two ledges and a brace, a bolt drawn a thousand times."""
    c = Cel(22, 34)
    c.rect(1, 3, 20, 32, C('timber', 2)); c.rect(1, 3, 20, 3, C('timber', 4)); c.rect(1, 3, 1, 32, C('timber', 3)); c.rect(20, 4, 20, 32, C('timber', 0)); c.rect(3, 5, 18, 32, INK)
    for i, (x, w) in enumerate(((4, 4), (8, 3), (11, 4), (15, 3))):
        t = (3, 2, 3, 2)[i]
        c.rect(x, 6, x + w - 1, 32, C('hide', t)); c.rect(x + w - 1, 6, x + w - 1, 32, C('hide', 0)); c.rect(x, 6, x + w - 1, 7, C('hide', 1)); c.rect(x + 1, 12 + i * 4, x + 1, 17 + i * 3, C('hide', t - 1)); c.rect(x, 30, x + w - 2, 32, C('hide', t - 1))
    for y in (10, 25):
        c.rect(4, y, 17, y + 2, C('timber', 3)); c.rect(4, y, 17, y, C('timber', 4)); c.rect(4, y + 3, 17, y + 3, C('hide', 0))
        for x in (6, 11, 15):
            c.rect(x, y + 1, x, y + 1, C('blackiron', 1))
    for i in range(12):
        c.rect(5 + i, 24 - i, 6 + i, 24 - i, C('timber', 3)); c.dot(5 + i, 23 - i, C('timber', 4)); c.dot(7 + i, 24 - i, C('hide', 0))
    c.rect(12, 18, 18, 19, C('blackiron', 2)); c.rect(12, 18, 16, 18, C('blackiron', 4)); c.rect(12, 20, 17, 20, C('hide', 0)); c.map(13, 20, ['.4.', '4.3', '.3.'], {'4': C('blackiron', 3), '3': C('blackiron', 2)})
    return c, {'foot': [11, 33], 'hung': True}


def door_mat():
    """Plaited rushes, trodden thin in the middle, coming apart at one corner."""
    c = Cel(24, 14)
    yy, xx = grid_of(c)
    m = (yy >= 2) & (yy <= 11) & (xx >= 2) & (xx <= 21) & ~((xx < 4) & (yy > 10)) & ~((xx > 20) & (yy < 3))
    c.fill(m, 'thatch', np.where((xx // 3 + yy // 2) % 2, 2, 1))
    c.fill(m & (yy % 2 == 1) & (xx % 3 == 2), 'thatch', 0)
    rim = m & ((yy == 2) | (yy == 11) | (xx == 2) | (xx == 21))
    c.fill(rim, 'thatch', np.where((xx + yy) % 5 < 3, 2, 1)); c.fill(m & (yy == 11), 'thatch', 0)
    c.shade(ellipse(14, 24, 11.5, 6.5, 7, 3), -1)
    c.rect(1, 12, 4, 12, C('thatch', 1)); c.dot(22, 4, C('thatch', 2))
    return c, {'foot': [12, 13], 'flat': True}


def stairwell():
    """Steps going down into the dark, each hollowed in its middle; an iron rail to hold, on the side of the wall."""
    c = Cel(28, 30)
    c.rect(2, 9, 25, 27, C('stone', 2)); c.rect(2, 9, 25, 9, C('stone', 3)); c.rect(2, 9, 2, 27, C('stone', 3)); c.rect(25, 10, 25, 27, C('stone', 1)); c.rect(2, 27, 25, 27, C('stone', 1))
    c.rect(5, 11, 22, 27, INK)
    for i in range(5):                                                        # each step lower, narrower, darker
        y, x = 25 - i * 3, 5 + i // 2
        c.rect(x, y, 27 - x, y + 2, C('stone', max(0, 2 - i))); c.rect(x, y, 27 - x, y, C('stone', max(0, 3 - i))); c.rect(x + 5, y, 22 - x, y, C('stone', max(0, 2 - i))); c.rect(x, y + 2, 27 - x, y + 2, INK)
    for x, y in ((7, 9), (15, 9), (21, 9), (2, 16), (3, 21), (25, 18)):       # the rim, laid in blocks
        c.rect(x, y, x, y + 1, C('stone', 1))
    c.rect(21, 14, 22, 26, C('blackiron', 2)); c.rect(21, 13, 21, 26, C('blackiron', 4)); c.line(20, 13, 9, 7, C('blackiron', 3)); c.line(20, 14, 9, 8, C('blackiron', 1)); c.rect(9, 6, 9, 11, C('blackiron', 3)); c.rect(10, 7, 10, 11, C('blackiron', 1))
    c.outline()
    return c, {'foot': [13, 28], 'cells': [1, 1], 'flat': True}


# ---- rugs: woven, so their figures climb in steps of two threads; old, so they fade where people stand

RUGS = {  # cells, field, border, its line, its small figures
    'rug_red': (9, 4, ('wine', 1), ('cocoa', 1), ('tan', 2), ('wine', 2)), 'rug_teal': (6, 4, ('tar', 1), ('tar', 0), ('khaki', 3), ('tar', 2)),
    'rug_green': (5, 3, ('moss', 1), ('moss', 0), ('khaki', 2), ('moss', 2)), 'rug_diamond': (5, 4, ('rust', 1), ('tar', 1), ('tan', 2), ('rust', 2)),
    'rug_long': (4, 5, ('wine', 1), ('wine', 0), ('gilt', 1), ('wine', 2)), 'rug_chequer': (4, 3, ('tar', 2), ('tar', 1), ('khaki', 2), ('rust', 2)),
}


def rug(name):
    w, h, field, border, line, small = RUGS[name]
    W_, H_ = w * 16, h * 16
    c = Cel(W_ + 2, H_ + 2)
    yy, xx = grid_of(c)
    tall = h > w                                                              # its fringe hangs from its short sides
    x0, x1, y0, y1 = (3, W_ - 2, 5, H_ - 4) if tall else (5, W_ - 4, 3, H_ - 2)
    pull = np.round((noise(c.h, c.w, 40, w * 7 + h) - .5) * 2.4).astype(int)  # nobody ever pulled it straight
    body = (xx >= x0 + (pull if tall else 0)) & (xx <= x1 + (pull if tall else 0)) & (yy >= y0 + (0 if tall else pull)) & (yy <= y1 + (0 if tall else pull))
    ex, ey = np.minimum(xx - x0, x1 - xx), np.minimum(yy - y0, y1 - yy)
    edge = np.minimum(ex, ey)
    cx, cy = (x0 + x1) / 2, (y0 + y1) / 2
    sx, sy = np.abs(xx - cx) // 2 * 2, np.abs(yy - cy) // 2 * 2
    c.fill(body, *field)
    if name == 'rug_red':                                                     # one long medallion, small buds on the field
        for x in range(-60, 61, 12):
            for y in (-14, 0, 14):
                c.map(int(cx) + x - 1, int(cy) + y + x // 12 % 2 * 6 - 3, ['.r.', 'r.r'], {'r': C('wine', 2)})
        r = sx * .36 + sy
        for q, code in ((23, ('wine', 0)), (21, ('tan', 1)), (19.5, ('cocoa', 1)), (13, ('wine', 2)), (11, ('wine', 1)), (6, ('tan', 1)), (4, ('tar', 1))):
            c.fill(body & (r < q), *code)
    if name == 'rug_teal':                                                    # bands, and lozenges in the wide one
        for y, k, code in ((13, 1.6, ('tar', 2)), (17, .9, ('khaki', 2)), (9, .9, ('rust', 2))):
            c.fill(body & (np.abs(np.abs(yy - cy) - y) < k), *code)
        loz = np.abs((xx - cx) // 2 * 2 % 22 - 11) + sy * 1.3
        for q, code in ((9, ('tar', 2)), (6.5, ('rust', 1)), (3, ('khaki', 3))):
            c.fill(body & (loz < q) & (np.abs(yy - cy) < 8), *code)
    if name == 'rug_green':                                                   # a field of small sprigs, one row half a step aside
        for row, y in enumerate((-9, -1, 7)):
            for x in range(-26 + (row % 2) * 7, 27, 14):
                c.map(int(cx) + x - 2, int(cy) + y, ['..o..', '.omo.', 'm.m.m', '.mmm.'], {'o': C('khaki', 2), 'm': C('moss', 2)})
    if name == 'rug_diamond':
        r = sx * .8 + sy
        for q, code in ((26, ('tar', 1)), (23, ('rust', 2)), (18, ('cocoa', 1)), (16, ('tan', 2)), (13, ('rust', 1)), (8, ('tar', 2)), (4, ('tan', 1))):
            c.fill(body & (r < q), *code)
    if name == 'rug_long':
        for off, k in ((-19, 1), (0, 1), (19, 1)):
            r = sx + np.abs(yy - cy - off) // 2 * 2
            for q, code in ((11, ('gilt', 1)), (9, ('wine', 0)), (6, ('wine', 2)), (3, ('gilt', 1))):
                c.fill(body & (r < q * k), *code)
    if name == 'rug_chequer':                                                 # a plaid: two sets of stripes, darker where they cross
        a, b = (xx - x0) % 16 < 7, (yy - y0) % 14 < 6
        c.fill(body & (a ^ b), 'tar', 1); c.fill(body & a & b, 'tar', 0)
        c.fill(body & (((xx - x0) % 16 == 11) | ((yy - y0) % 14 == 9)), 'rust', 2); c.fill(body & ((xx - x0) % 16 == 3) & ~b, 'khaki', 1)
    else:
        c.fill(body & (edge < 7), *border)
        along = np.where(ey < ex, np.abs(xx - cx), np.abs(yy - cy)).astype(int)
        c.fill(body & (edge >= 2) & (edge < 5) & (along % 8 // 2 >= 4 - edge) & (along % 8 // 2 < edge + 1), *small)
        c.fill(body & (edge == 6), *line)
    c.fill(body & (edge == 0), border[0], max(0, border[1] - 1))
    thin = body & (noise(c.h, c.w, 19, W_ + 3, 9) > .7) & (edge > 1)            # where feet pass the nap is gone, thread by thread
    c.shade(thin & (yy % 2 == 0), 1)
    g = rng(W_)
    for k in range(0, (W_ if tall else H_), 2):                               # its fringe, some of it gone
        for side in (0, 1):
            if g.random() < .86:
                n = int(g.integers(1, 4))
                for i in range(n):
                    x, y = (k + 3, (y0 - 1 - i) if side == 0 else (y1 + 1 + i)) if tall else ((x0 - 1 - i) if side == 0 else (x1 + 1 + i), k + 3)
                    if (x0 <= x <= x1 if tall else y0 <= y <= y1):
                        c.dot(min(c.w - 2, max(1, x)), min(c.h - 2, max(1, y)), C('hide', 4 - (i == n - 1)))
    return c, {'foot': [c.w // 2, c.h - 1], 'cells': [w, h], 'flat': True}


# ---- the small pieces, for a room of any size


def tile(cel, **facts):
    """A piece that joins its neighbours: `cell` is the picture without its empty border."""
    c = Cel(cel.w + 2, cel.h + 2)
    c.put(cel, 1, 1)
    return c, dict({'foot': [cel.w // 2 + 1, cel.h + 1], 'cell': [1, 1, cel.w, cel.h]}, **facts)


def cut(strip, n):
    """The strip's n-th cell."""
    c = Cel(16, strip.h)
    c.c, c.glow = strip.c[:, n * 16:n * 16 + 16].copy(), strip.glow[:, n * 16:n * 16 + 16].copy()
    return c


def on_cell(cel, x, y):
    c = Cel(16, max(16, cel.h))
    c.put(cel, x, y)
    return c


def pieces():
    out = {}
    for look, (wall, floor, ramp) in LOOKS.items():
        s = Strip(48, 32)
        wall(s)
        out.update({'%s_wall_mid_%d' % (look, n + 1): tile(cut(s, n), run=3) for n in range(3)})
        s = Strip(64, 16)
        floor(s, None)
        out.update({'%s_floor_%d' % (look, n + 1): tile(cut(s, n), run=4) for n in range(4)})
        s.shade(grid_of(s)[0] < 4, -1)
        out.update({'%s_floor_top_%d' % (look, n + 1): tile(cut(s, n), run=4) for n in range(4)})
        s, tall = Strip(16, 8), Strip(32, 8)
        coping(s, 3, ramp); coping(tall, 4, ramp)
        out.update({'%s_%s' % (look, k): tile(on_cell(turned(q, d), 8 if d == 'side_left' else 0, 8 if d == 'top' else 0), run=1) for k, d, q in (
            ('top', 'top', s), ('front', 'front', s), ('side_left', 'side_left', s), ('side_right', 'side_right', s), ('wall_left', 'side_left', tall), ('wall_right', 'side_right', tall))})
        for kind in ('tl', 'tr', 'bl', 'br'):
            s = Cel(16, 16)
            corner(s, kind, ramp)
            out['%s_corner_%s' % (look, kind)] = tile(s)
        out[look + '_front_door'] = (threshold(ramp), {'foot': [17, 17], 'cell': [1, 1, 32, 16], 'cells': [2, 1]})
    out.update({'window': window(), 'window_inn': window('thyme'), 'window_loaf': window('bread'), 'window_stone': window_stone(), 'door_in': door_in(), 'door_mat': door_mat(), 'stairwell': stairwell()})
    out.update({n: rug(n) for n in RUGS})
    return out


if __name__ == '__main__':
    folder = sys.argv[1] if len(sys.argv) > 1 else WORLD
    pack('rooms', pieces(), folder)
    pack('shells', {n: shell(n) for n in SHELLS}, folder)
