"""The rock that walls the maps, for shaders/cliffs.gdshaderinc: beds of stone cut by hand in the same planes as the
boulders (nature.py), so the one reads as what fell off the other. ground.py lays it on land_sheet, a code a pixel:

  0 nothing (the plateau's own ground over the face, the land before it under), 1..6 a tone of stone, 7 a ledge in the
  light (snow lies there), 8 the land in the rock's shade, 9..14 a tone of grass.

front()  a face seen from the front, LONG px before it comes round: HIGH rows, its foot on row FOOT;
sides()  an edge that runs away from us, in the sun (west) or out of it (east), TALL px before it comes round: BESIDE px of
         the land by it, then DEEP px in;
alone()  a cell of rock with none on both its sides: a boulder each, whole, BROW px of it over its cell;
brow()   the edge at its back, seen from above: BACK px in.

And the banks of the rivers, for shaders/inland_water.gdshaderinc, in codes of their own (TURF, EARTH, STONE, WET):

bank()   the far one, seen from the front: its face under the turf's edge, FACE rows to the water, and the stones at its foot;
verge()  the near one, seen from above: its grass standing up before the water, VERGE rows from its foot up.
"""
import numpy as np
from kit import move, poly, rng, tidy
from nature import BOULDER, ROCKS, STANDING

LONG, HIGH, FOOT = 768, 24, 18
LIP = 14  # a face's height; what stands over it breaks its line
BESIDE, DEEP, TALL = 4, 16, 192
BROW, BACK = 4, 8
LEDGE, SHADE, GRASS = 7, 8, 9
FACE, BANK, VERGE, AROUND = 6, 9, 8, 512
TURF, EARTH, STONE, WET = 0, 5, 9, 14  # a tone of turf 1..4, of earth from 0, of stone 1..4, the water dark under it
STONES = [ROCKS['1'], ROCKS['2'], ROCKS['3'], ROCKS['4'], STANDING['3'], BOULDER]
# Beds of the living rock, as ROCKS are cut: its planes (tone, corners), each over the last, then its edges and its cracks.
# They dip to the east, all of them, as beds do.
BEDS = [
    # a wedge, its ridge to the sun
    (30, 18, ((2, ((0, 17), (1, 9), (5, 3), (11, 0), (18, 2), (24, 5), (28, 10), (29, 17))), (4, ((0, 17), (1, 9), (5, 3), (11, 0), (13, 6), (10, 17))), (3, ((13, 6), (11, 0), (18, 2), (21, 8), (18, 17), (10, 17))), (1, ((25, 9), (28, 10), (29, 17), (22, 17))),
              (3, ((0, 17), (1, 12), (6, 13), (8, 17)))),
     ((1, 9, 5, 3, 5), (5, 3, 11, 0, 5), (11, 0, 13, 6, 5), (13, 6, 11, 12, 5), (12, 12, 11, 17, 1), (14, 9, 20, 11, 2), (14, 10, 19, 12, 4), (2, 12, 7, 13, 5), (19, 3, 21, 8, 3), (22, 12, 25, 13, 1), (4, 7, 8, 8, 3))),
    # two masses, the lower one before the other
    (38, 19, ((2, ((12, 18), (13, 6), (19, 1), (27, 0), (33, 4), (37, 11), (37, 18))), (3, ((12, 18), (13, 6), (19, 1), (22, 7), (20, 18))), (4, ((13, 6), (19, 1), (27, 0), (29, 4), (22, 7), (15, 9))), (1, ((31, 8), (33, 4), (37, 11), (37, 18), (28, 18))),
              (3, ((0, 18), (1, 10), (5, 6), (12, 7), (16, 11), (17, 18))), (4, ((0, 18), (1, 10), (5, 6), (8, 11), (7, 18))), (4, ((5, 6), (12, 7), (14, 9), (8, 11))), (1, ((11, 13), (14, 9), (16, 11), (17, 18), (11, 18)))),
     ((13, 6, 19, 1, 5), (19, 1, 26, 0, 5), (22, 7, 20, 13, 5), (23, 9, 29, 11, 1), (23, 10, 28, 12, 3), (1, 10, 5, 6, 5), (5, 6, 11, 7, 5), (8, 11, 7, 15, 5), (25, 14, 24, 18, 1), (2, 13, 5, 14, 3))),
    # a shoulder, and a step down from it
    (36, 18, ((3, ((0, 17), (1, 6), (5, 1), (15, 0), (19, 3), (20, 7), (30, 8), (35, 11), (35, 17))), (4, ((0, 17), (1, 6), (5, 1), (10, 4), (8, 10), (9, 17))), (4, ((5, 1), (15, 0), (19, 3), (10, 5))),
              (2, ((14, 5), (19, 3), (20, 7), (21, 17), (13, 17))), (1, ((18, 6), (20, 7), (21, 17), (17, 17))), (4, ((20, 7), (30, 8), (34, 10), (22, 11))), (3, ((20, 11), (28, 11), (27, 17), (20, 17))), (1, ((28, 11), (35, 11), (35, 17), (26, 17)))),
     ((1, 6, 5, 1, 5), (6, 1, 14, 0, 5), (10, 5, 8, 10, 5), (21, 7, 30, 8, 5), (2, 10, 7, 12, 2), (9, 11, 13, 12, 2), (9, 12, 13, 13, 4), (22, 14, 26, 14, 2), (29, 13, 33, 14, 2))),
    # slabs on end, leaning on one another
    (34, 18, ((2, ((0, 17), (0, 7), (4, 2), (12, 0), (20, 1), (28, 3), (33, 7), (33, 17))), (4, ((0, 17), (0, 7), (4, 2), (7, 2), (9, 17))), (2, ((7, 2), (11, 1), (14, 17), (9, 17))), (4, ((11, 1), (16, 0), (20, 17), (14, 17))),
              (3, ((16, 0), (20, 1), (23, 17), (20, 17))), (1, ((20, 1), (22, 2), (25, 17), (23, 17))), (3, ((22, 2), (28, 3), (30, 17), (25, 17))), (1, ((28, 3), (33, 7), (33, 17), (29, 17)))),
     ((1, 6, 4, 2, 5), (12, 0, 15, 0, 5), (23, 2, 27, 3, 5), (11, 2, 14, 16, 5), (7, 3, 9, 16, 1), (2, 11, 7, 12, 3), (16, 9, 20, 10, 2), (26, 9, 29, 10, 2), (16, 10, 20, 11, 5))),
    # a bed come forward over what the weather ate
    (34, 18, ((3, ((0, 17), (0, 7), (3, 2), (12, 0), (25, 1), (33, 5), (32, 9), (27, 10), (28, 17))), (4, ((0, 7), (3, 2), (12, 0), (25, 1), (30, 4), (21, 5), (7, 7), (6, 11), (0, 11))), (2, ((7, 7), (21, 5), (20, 9), (6, 11))), (1, ((21, 5), (33, 5), (32, 9), (20, 9))),
              (0, ((6, 11), (20, 9), (31, 9), (28, 12), (17, 12), (8, 13))), (4, ((0, 17), (0, 11), (5, 11), (8, 13), (7, 17))), (1, ((18, 12), (28, 11), (28, 17), (16, 17)))),
     ((0, 7, 3, 2, 5), (3, 2, 12, 0, 5), (13, 0, 24, 1, 5), (0, 11, 5, 11, 2), (9, 13, 15, 13, 4), (12, 14, 11, 17, 1), (13, 7, 12, 9, 1), (20, 14, 26, 13, 2))),
    # one clean break, a corner gone
    (26, 18, ((3, ((0, 17), (1, 4), (6, 0), (17, 1), (24, 5), (25, 17))), (4, ((0, 17), (1, 4), (6, 0), (10, 5), (11, 17))), (4, ((6, 0), (17, 1), (20, 4), (10, 5))), (2, ((10, 5), (20, 4), (18, 10), (11, 11))), (1, ((20, 4), (24, 5), (25, 17), (17, 17), (18, 10)))),
     ((1, 4, 6, 0, 5), (7, 0, 16, 1, 5), (10, 5, 11, 11, 5), (11, 12, 17, 11, 4), (3, 9, 8, 11, 3), (2, 13, 7, 14, 3), (20, 9, 23, 10, 2))),
    # low and long, worn round
    (44, 14, ((3, ((0, 13), (0, 6), (4, 2), (16, 0), (30, 1), (40, 5), (43, 13))), (4, ((0, 13), (0, 6), (4, 2), (16, 0), (30, 1), (24, 4), (10, 5), (5, 13))), (2, ((24, 4), (30, 1), (40, 5), (43, 13), (26, 13))), (1, ((34, 7), (40, 5), (43, 13), (32, 13)))),
     ((1, 5, 4, 2, 5), (5, 2, 15, 0, 5), (17, 0, 28, 1, 5), (8, 9, 22, 8, 2), (8, 10, 22, 9, 4), (25, 8, 32, 9, 1), (16, 9, 15, 13, 2))),
]
LOW = 6  # the last of them never stands as high as the lip


def cut(cuts, w, h, dark=0):
    """One of `cuts` at `w` by `h` px, as codes: its planes, its edges in the light, and the dark line on the side away from it."""
    _, _, facets, ridges, *_ = cuts
    xs, ys = [x for _, p in facets for x, _ in p], [y for _, p in facets for _, y in p]
    at = lambda x, y: ((x - min(xs)) * (w - 1) / (max(xs) - min(xs)) + 1, (y - min(ys)) * (h - 1) / (max(ys) - min(ys)) + 1)
    c = np.zeros((h + 2, w + 2), int)
    for tone, pts in facets:
        c[poly(h + 2, w + 2, [at(*p) for p in pts])] = tone + 1
    solid = c > 0
    for x0, y0, x1, y1, tone in ridges:
        (x0, y0), (x1, y1) = at(x0, y0), at(x1, y1)
        n = int(max(abs(x1 - x0), abs(y1 - y0), 1))
        for i in range(n + 1):
            x, y = round(x0 + (x1 - x0) * i / n), round(y0 + (y1 - y0) * i / n)
            if solid[y, x]:
                c[y, x] = tone + 1
    c = np.where(solid, tidy(c, solid, 1), 0)
    c = np.where(solid & (c < 6), np.maximum(c - dark, 1), c)
    # Its crown's edge is a ledge; its other sides end in the dark.
    c = np.where(solid & ~move(solid, 0, 1) & (c >= 5) & (dark == 0), LEDGE, c)
    edge = ~solid & (move(solid, 1, 0) & move(solid, 1, 1) | move(solid, 0, 1) | move(solid, -1, 0) & (np.mgrid[0:h + 2, 0:w + 2][0] > h * .5))
    return np.where(edge, 1, c)


def lay(strip, c, x, foot):
    """`c` on a strip that comes round, its foot on row `foot`."""
    h, w = c.shape
    for j in range(h):
        y = foot - h + 2 + j
        if 0 <= y < strip.shape[0]:
            at = (x + np.arange(w)) % strip.shape[1]
            strip[y, at] = np.where(c[j] > 0, c[j], strip[y, at])


def hem(strip, g, y0, over):
    """Turf over the lip on row `y0` but where the rock stands `over` it: blades, and here and there a long tuft."""
    n = strip.shape[1]
    long = np.full(n, 2) + (g.random(n) < .4) + (g.random(n) < .2)
    x = 0
    while x < n:
        r, d = g.integers(3, 9), g.integers(4, 10)
        for i in range(-r, r + 1):
            at = (x + i) % n
            long[at] = max(long[at], round(d * (1 - (abs(i) / (r + .5)) ** 1.6)) + g.integers(0, 2))
        x += g.integers(16, 46)
    lit = np.repeat(g.random(n // 5 + 1), 5)[:n]
    for x in np.nonzero(~over)[0]:
        for j in range(long[x]):
            tone = (4 if lit[x] > .55 else 3) if j == 0 else 1 if j == long[x] - 1 else 3 if j == 1 and lit[x] > .75 else 2
            strip[y0 + j, x] = GRASS + tone
        under = y0 + long[x]
        if 1 < strip[under, x] <= LEDGE:
            strip[under, x] = max(1, strip[under, x] - 3)


def moss(c, g):
    """A cap of it on a crown."""
    h, w = c.shape
    x0, x1 = sorted(g.integers(2, w - 2, 2))
    for x in range(x0, x1):
        on = np.nonzero(c[:, x] > 1)[0]
        if len(on):
            for j in range(min(3, 1 + min(x - x0, x1 - 1 - x, 2) + int(g.integers(0, 2)))):
                c[min(on[0] + j, h - 1), x] = GRASS + (4, 2, 1)[j]
    return c


def front(seed=11):
    g = rng(seed)
    strip = np.zeros((HIGH, LONG), int)
    top = FOOT - LIP + 1
    # The bed behind, in the shade, and the turf that comes over it.
    x = 0
    while x < LONG:
        k = int(g.integers(0, LOW))
        w = int(BEDS[k][0] * g.uniform(.6, .9))
        lay(strip, cut(BEDS[k], w, LIP + 2, 1), x, FOOT)
        x += w - int(g.integers(3, 7))
    strip[:top] = strip[FOOT + 1:] = 0
    strip[top:FOOT + 1] = np.maximum(strip[top:FOOT + 1], 2)
    # What stands out of it in the light, under the turf or up through it.
    over, last, tall, x = np.zeros(LONG, bool), -1, [], 0
    while x < LONG - 14:
        k = int(g.choice([i for i in range(len(BEDS)) if i != last]))
        w = min(int(BEDS[k][0] * g.uniform(.7, 1.3)), LONG + 3 - x)
        h = int(g.integers(10, 13)) if k == LOW else int(g.choice([12, LIP, LIP, LIP + 1, LIP + 3, LIP + 4]))
        c = cut(BEDS[k], w, h)
        # (No line ruled along its foot: it sits in the ground.)
        c[-1] = np.where(np.repeat(g.random(w + 2), 4)[:w + 2] < .4, 0, c[-1])
        if h > LIP + 1:
            tall.append((moss(c, g), x))
        else:
            lay(strip, c, x, FOOT)
        x += w + int(g.choice([-3, -1, 1, 3, 6, 10]))
        last = k
    strip[:top] = 0
    hem(strip, g, top, over)
    for c, x in tall:
        lay(strip, c, x, FOOT)
    # What fell, and the grass that came up between.
    x = 3
    while x < LONG:
        w = int(g.integers(4, 15))
        lay(strip, cut(STONES[int(g.integers(0, 6))], w, max(3, int(w * g.uniform(.45, .7)))), x, FOOT + int(g.integers(1, 4)))
        x += int(g.integers(14, 60))
    return shaded(strip, FOOT - 2)


def shaded(strip, below=-1):
    """The land a pixel or two east and south of it lies in its shade (`below` a row: only past that one)."""
    solid = (strip > 0) & (strip < SHADE)
    for dx, dy in ((0, 1), (1, 1), (0, 2), (1, 2)):
        strip = np.where((strip == 0) & np.roll(move(solid, 0, dy), dx, 1) & (np.mgrid[0:strip.shape[0], 0:strip.shape[1]][0] > below), SHADE, strip)
    return strip


def sides(west, seed=5):
    """Stones on end, each before the one beyond it, the turf come over their inner ends."""
    g = rng(seed + west)
    wide = BESIDE + DEEP + 4
    strip = np.zeros((TALL * 3, wide), int)  # (three rounds of it, the middle one kept: what reaches past an end comes in at the other)
    spots, y = [], 0
    while y < TALL:
        off = int(g.integers(0, 4))
        spots.append((y, int(g.integers(0, LOW)), int(g.integers(9, DEEP - 1 - off)), int(g.integers(11, 18)), off, g.integers(0, 1 << 30)))
        y += int(g.integers(7, 14))
    for start in (0, TALL, TALL * 2):
        for y, k, w, h, off, own in spots:
            c = cut(BEDS[k], w, h, 0 if west else 1)
            if own % 3 == 0:
                c = moss(c, rng(own))
            for j in range(c.shape[0]):
                row = start + y - c.shape[0] + j
                if 0 <= row < len(strip):
                    x = BESIDE + off - 1 if west else wide - BESIDE - off - c.shape[1] + 1
                    for i in np.nonzero(c[j] > 0)[0]:
                        if 0 <= x + i < wide:
                            strip[row, x + i] = c[j, i]
    strip = shaded(strip)
    strip = strip if west else strip[:, ::-1]
    return strip[TALL:TALL * 2, :BESIDE + DEEP]


def alone(seed=3):
    g = rng(seed)
    out = np.zeros((16 + BROW, 256), int)
    for n in range(16):
        one = np.zeros((16 + BROW, 16), int)
        cuts = STONES[n % 6] if n % 3 else BEDS[int(g.integers(0, LOW))]
        c = moss(cut(cuts, int(g.integers(11, 15)), int(g.integers(9, 18))), g)
        for stone, x, foot in ((c, int(g.integers(0, 17 - c.shape[1])), 13 + BROW), (cut(STONES[int(g.integers(0, 4))], int(g.integers(4, 7)), 4), int(g.integers(0, 9)), 14 + BROW)):
            h, w = stone.shape
            at = np.s_[max(0, foot - h + 2):foot + 2, x:x + w]
            part = stone[max(0, h - foot - 2):]
            one[at] = np.where(part > 0, part, one[at])
        out[:, n * 16:n * 16 + 16] = shaded(one)
    return out


def brow(seed=8):
    """Stones it wore down to, one here and two there, and the grass nobody treads, standing up between."""
    g = rng(seed)
    strip = np.zeros((BACK + 8, LONG), int)
    x = 0
    while x < LONG:
        if g.random() < .45:
            w = int(g.integers(4, 11))
            lay(strip, cut(STONES[int(g.integers(0, 4))], w, max(3, w // 2)), x, 4 + int(g.integers(0, 3)))
        else:
            for i in range(int(g.integers(3, 9))):
                tall = int(g.integers(2, 5))
                for j in range(tall):
                    strip[4 - j, (x + i) % LONG] = GRASS + (1 if j == 0 else 4 if j == tall - 1 else 2)
        x += int(g.integers(9, 30))
    return strip[:BACK]


def runs(g, n, low, high, tall):
    """A line that stays level for `low` to `high` px at a time, somewhere in `tall`, never where it was."""
    line, x, last = np.zeros(n, int), 0, -1
    while x < n:
        last, far = int(g.choice([t for t in range(*tall) if t != last])), x + int(g.integers(low, high))
        line[x:far] = last
        x = far
    return line


def bank(seed=21):
    g = rng(seed)
    strip = np.zeros((BANK, LONG), int)
    rows = np.arange(BANK)[:, None]
    # Its earth: lit under the turf, in shade lower down, dark where the water wets it.
    strip[:FACE] = EARTH + 3
    strip[(rows >= runs(g, LONG, 5, 15, (2, 5))) & (rows < FACE)] = EARTH + 2
    strip[(rows >= runs(g, LONG, 7, 19, (4, 6))) & (rows < FACE)] = EARTH + 1
    # Stones in it, and at its foot in the water, in families.
    x = 2
    while x < LONG:
        for _ in range(int(g.choice([1, 2, 2, 3]))):
            w, h = int(g.integers(4, 10)), int(g.integers(3, 6))
            foot = FACE + int(g.integers(-1, 2))
            c = cut(STONES[int(g.integers(0, 6))], w, h)
            c = np.where(c > 0, STONE + np.clip(c - 1, 1, 4), 0)
            if foot >= FACE:
                wet = strip[min(foot + 1, BANK - 1)]
                wet[(x + np.arange(1, w + 1)) % LONG] = WET
            lay(strip, c, x, foot)
            x += w + int(g.integers(-1, 3))
        x += int(g.integers(9, 40))
    # The turf's edge, hanging over it by blades, and here and there down to the water.
    hang = runs(g, LONG, 2, 6, (1, 3))
    x = 4
    while x < LONG:
        r, d = int(g.integers(3, 9)), int(g.choice([3, 3, 4, 6]))
        for i in range(-r, r + 1):
            at = (x + i) % LONG
            hang[at] = max(hang[at], round(d * (1 - (abs(i) / (r + .6)) ** 1.5)))
        x += int(g.integers(13, 38))
    for x in range(LONG):
        for j in range(hang[x]):
            strip[j, x] = TURF + (1 if j == hang[x] - 1 and j > 0 else 2)
    return strip


def verge(seed=22):
    """(Row 0 its foot.)"""
    g = rng(seed)
    strip = np.zeros((VERGE, AROUND), int)
    low = runs(g, AROUND, 5, 14, (0, 3))
    for x in range(AROUND):
        strip[:low[x], x] = TURF + 3
        # The water is dark along it where it lies level.
        strip[low[x], x] = WET
    x = 5
    while x < AROUND:
        # Tufts in families: a tuft's blades come out of one foot, the middle ones the taller.
        for _ in range(int(g.choice([1, 2, 3, 4]))):
            blades, top = int(g.integers(3, 7)), g.uniform(.55, 1.1) * (VERGE - 1)
            for k in sorted(range(blades), key=lambda k: -abs(k - blades / 2)):
                off = k - (blades - 1) / 2
                tall = int(np.clip(round(top * g.uniform(.75, 1) - abs(off) * .9), 2, VERGE - 1))
                for j in range(tall):
                    at = round(x + off * (.8 + 1.5 * (j / tall) ** 1.4)) % AROUND
                    strip[j, at] = TURF + (4 if j == tall - 1 and off < 1 else 3 if off < -.6 and j > 1 else 2 if off < .8 else 1)
            x += blades + int(g.integers(2, 7))
        x += int(g.integers(14, 52))
    return strip


def sheet():
    """All of it in land_sheet's corner, 256 px a side, three channels."""
    out = np.zeros((256, 256, 3), int)
    f, b, r, v = front(), brow(), bank(), verge()
    at = HIGH + 16 + BROW + BACK
    for channel in range(3):
        out[at:at + BANK, :, channel] = r[:, channel * 256:channel * 256 + 256]
        if channel > 0:
            out[HIGH:HIGH + VERGE, :, channel] = v[:, channel * 256 - 256:channel * 256]
        out[:HIGH, :, channel] = f[:, channel * 256:channel * 256 + 256]
        out[HIGH + 16 + BROW:HIGH + 16 + BROW + BACK, :, channel] = b[:, channel * 256:channel * 256 + 256]
    out[HIGH:HIGH + 16 + BROW, :, 0] = alone()
    for channel, west in enumerate((True, False)):
        out[256 - TALL:, :BESIDE + DEEP, channel] = sides(west)
    return out
