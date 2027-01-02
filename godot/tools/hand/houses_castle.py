"""The castle on its hill, on 37 x 12 cells: the ruin it was, the works, and the king's own: `python houses_castle.py` draws and
packs them all as `houses_castle`. The village built it in several goes round the old mossy tower, which stands in all three.
Up there with the courier went their red door, a wicket in the great gate now, their stone chimney and their boots."""
from homes import *
from houses_hubs import corbels, crenels, LANCET, DRESSED, SLOT
from places_matter import rope, slack
from places_walls import DEVICES, JACKDAW, cone, planks as leaves, roses, stones, strap, voussoirs
from ruins import BOUGH, GREEN, HORSE, PAIL, WATER, WOOD, ladder, pale, planks as sawn, steps_of, tarp
from things_crown import BORNE, GOLD as GILT
from trees import birches

SUNNY.setdefault('slate', 3.1)
AXIS = 308
LOW = 10  # the castle's foot is 288 px under the map's top edge, and no camera looks over it: its points stop short of that


# ---- how it is put together: planes, each its own cel, laid from the farthest to the nearest


def lay(c, one, line=None, cast=(6, 3)):
    """A mass before what is behind it: a dark line where they meet (`line`: its code; else what is behind, darker), and the shade it throws."""
    behind = c.a & ~one.a
    if cast:
        c.shade(behind & (move(one.a, *cast) | move(one.a, cast[0] // 2, cast[1] // 2)), -1)
    edge = grow(one.a) & behind
    if line is None:
        c.shade(edge, -2)
    else:
        c.c = np.where(edge, line, c.c)
    c.glow = np.where(edge, -1, c.glow)
    c.put(one, 0, 0)


def laid(c, m, seed, base=3, course=6, wide=12, awake=.46, light=0, across=None, ramp='stone'):
    """Dressed stone seen from far enough: one quiet tone, its blocks drawn only in patches, whole. `light`: steps a pixel; `across`:
    px along the wall, where it turns."""
    g = rng(seed)
    yy, xx = grid_of(c)
    r = (yy + 6) // course
    along = (xx if across is None else across).astype(int) + 400 + g.integers(0, wide, 128)[r % 128]
    k, i, v = along // wide, along % wide, (yy + 6) % course
    on = by_tile(m, r, k, .7 * noise(c.h, c.w, 27, seed + 1, 15) + .3 * noise(c.h, c.w, 7, seed + 2, 5), 1 - awake)
    age, lit = g.choice([0] * 6 + [1, 1, -1, -1], (128, 128))[r % 128, k % 128], (g.random((128, 128)) < .5)[r % 128, k % 128]
    t = base + light + on * (age - ((v == course - 1) | (i == wide - 1)) + (lit & (v == 0) & (i < wide * .6)))
    c.fill(m, ramp, t)


HAZE = np.arange(len(DAY))
for t, far in enumerate((0, 1, 2, 2, 3, 4)):                  # what is farther is cooler, and paler: its stone, its slates
    HAZE[C('stone', t)] = C('silver', far); HAZE[C('slate', t)] = C('slate', t + 1)


def haze(c):
    c.c = np.where(c.a, HAZE[c.c], -1)


def box_of(c, x0, y0, x1, y1):
    yy, xx = grid_of(c)
    return (xx >= x0) & (xx <= x1) & (yy >= y0) & (yy <= y1)


def turning(c, cx, half, seed):
    """The steps of light round a tower, their edges a little ragged."""
    u = (grid_of(c)[1] - cx) / half + (noise(c.h, c.w, 5, seed, 9) - .5) * .18
    return np.select([u < -.82, u < -.3, u < .28, u < .7], [0, 1, 0, -1], -2)


def drum(c, cx, half, y0, y1, seed, base=3, course=6, awake=.46, ramp='stone'):
    """A round tower's wall, its foot bowed towards us."""
    yy, xx = grid_of(c)
    u = np.clip((xx - cx) / (half + .5), -1, 1)
    m = (np.abs(xx - cx) <= half) & (yy >= y0) & (yy <= y1 - 2 + 2 * np.sqrt(1 - u ** 2) + .3)
    laid(c, m, seed, base, course, 11, awake, turning(c, cx, half, seed), np.arcsin(u) * half, ramp)
    return m


def crown(c, cx, half, y, seed, base=3, tall=9, ramp='stone', teeth=True):
    """A round tower's head: brackets, a parapet that leans out over them, its merlons closer together where it turns. `y`: the parapet's
    foot; the merlons stand 7 px over its `tall`."""
    yy, xx = grid_of(c)
    u = np.clip((xx - cx) / (half + .5), -1, 1)
    bow = np.round(2 * np.sqrt(1 - u ** 2)).astype(int)
    row, light, on = yy - y - bow, turning(c, cx, half, seed), np.abs(xx - cx) <= half
    c.shade((np.abs(xx - cx) < half) & (row > 5) & (row < 12), -1)
    c.fill(on & (np.abs(xx - cx) < half - 1) & (row > 0) & (row <= 5), ramp, 0)
    turn = np.degrees(np.arcsin(u))
    c.fill(on & (np.abs(xx - cx) < half - 1) & (row > 0) & (row <= 5) & (turn % 15 < 8), ramp, base + light)
    laid(c, on & (row <= 0) & (row > -tall), seed, base, 5, 9, .5, light, np.arcsin(u) * half, ramp)
    c.fill(on & (row == 0), ramp, base - 2 + light)
    c.fill(on & (row == 1 - tall), ramp, base + 1 + light)
    if teeth:
        up = on & (row <= -tall) & (row > -tall - 7) & ((turn + 100) % 25 < 15)
        c.fill(up, ramp, base + light); c.fill(up & (row == -tall - 6), ramp, base + 2 + light); c.fill(up & (row == -tall - 5), ramp, base + 1 + light)


def slot(c, x, y, lit=True):
    window(c, x, y, SLOT, lit, DRESSED)


def steep(c, x0, x1, top, foot, hip, seed, ramp='slate', lip=SLATE, sun=0., busy=.5, flare=1.12):
    """A great roof seen from the front: it falls steeper at its head than at its eave. Its ridge is lead."""
    yy, xx = grid_of(c)
    f = np.clip((yy - top) / (foot - top), 0, 1) ** flare
    left, right = x0 + hip * (1 - f), x1 - hip * (1 - f)
    m = (yy >= top) & (yy <= foot) & (xx >= left) & (xx <= right)
    s = SUNNY[ramp]
    light = s + .8 + sun - np.clip((xx - left) / np.maximum(right - left, 1), 0, 1) * 1.5 - f * .5 + (noise(c.h, c.w, 26, seed, 13) - .5) * 1.0
    tiled(c, m, yy - top, xx - x0, light, seed + 1, ramp, np.clip(busy - .35 + .8 * noise(c.h, c.w, 22, seed + 2, 12), 0, 1), lip)
    c.shade(m & (xx > right - 3 - 7 * (1 - f)), -1); c.shade(m & (xx < left + 2), 1)
    c.shade(m & (yy > foot - 2), -2)
    c.fill((yy > foot) & (yy <= foot + 1) & (xx > x0) & (xx < x1), 'ink', 0)
    c.shade((yy > foot + 1) & (yy <= foot + 6) & (xx >= x0) & (xx <= x1), -1)
    a, b = int(x0 + hip) - 1, int(x1 - hip) + 1
    c.rect(a, top - 2, b, top, C(ramp, s + 1)); c.rect(a, top - 2, (a + b) // 2, top - 2, C(ramp, s + 2)); c.rect(a, top + 1, b, top + 1, C(ramp, s - 2))
    return m


CROWN = '''
a....a....b
aa..aab..bb
aab.aab.abb
aaabaabbabb
aaaaabbbbbb
ccccccccccc
aaaabbbbbbc'''.split()
GOLD = {'a': C('amber', 4), 'b': C('amber', 3), 'c': C('amber', 2)}
LETTER = '''
vWWWWWWWWWv
WvWWWWWWWvw
WWvWWWWWvWw
WWWvWrWvWWw
WWWWrrrWWWw
WWWWWrWWWWw
WWWWWWWWWWw
wwwwwwwwwww'''.split()
PAPER = {'W': C('plaster', 5), 'w': C('plaster', 3), 'v': C('plaster', 2), 'r': C('red', 4)}
# What its hangings wear, the long ones then the short: the village's letter until somebody in there wears a crown. And what
# they are cut from, None for bare walls.
ARMS, CLOTH = [LETTER, PAPER, LETTER, PAPER], ['red']


def dye(t):
    return C(*DYES[CLOTH[0]][t]) if CLOTH[0] in DYES else C('red', t)


def arms(c, x, y, short=False):
    """What a cloth bears, its middle at (x, y)."""
    rows, key = ARMS[2 * short:][:2]
    c.map(x - len(rows[0]) // 2, y - (len(rows) - 1) // 2, rows, dict(key, d=dye(0)))


def colours(c, x, y, w, h):
    """A long banner, hung from a rod: its folds, a gold hem, and ARMS. Returns its box, for the wind."""
    c.shade(box_of(c, x + 2, y, x + w + 1, y + h), -1)
    c.rect(x - 2, y - 1, x + w + 1, y - 1, C('timber', 4)); c.rect(x - 2, y - 2, x + w + 1, y - 2, C('timber', 5))
    c.dot(x - 2, y - 1, C('amber', 4)); c.dot(x + w + 1, y - 1, C('amber', 3))
    for i in range(w if CLOTH[0] else 0):
        t = (3, 3, 2, 2, 3, 2, 2, 1, 2, 1, 1, 1)[i * 12 // w]
        tail = round(5 * (1 - abs(i - (w - 1) / 2) / (w / 2)))
        c.rect(x + i, y, x + i, y + h - 1 - tail, dye(t))
        c.rect(x + i, y + h - 3 - tail, x + i, y + h - 2 - tail, C('amber', 4 - (i > w * .3) - (i > w * .7)))
    if CLOTH[0]:
        c.rect(x, y + 3, x + w - 1, y + 3, C('amber', 3)); c.rect(x, y, x + w - 1, y, dye(0))
        arms(c, x + w // 2, y + h // 3 + 1)
    return [x - 1, y, w + 2, h]


def standard(c, x, y, foot):
    """The king's own, on the highest roof: `y` its pole's top. Returns its box, for the wind."""
    c.rect(x, y, x, foot, C('timber', 4)); c.rect(x + 1, y, x + 1, foot, C('timber', 2)); c.dot(x, y - 1, C('amber', 5)); c.dot(x + 1, y - 1, C('amber', 3))
    for i in range(24 if CLOTH[0] else 0):
        dy = round(1.6 * np.sin(i / 4.2))
        t = (3, 3, 3, 2, 2, 2, 1, 1, 2, 2, 3, 3, 3, 2, 2, 1, 1, 1, 2, 2, 2, 3, 2, 1)[i]
        deep = 13 if i < 16 else 13 - (i - 15) if i % 2 else 13 - (i - 14)
        c.rect(x + 2 + i, y + 1 + dy, x + 2 + i, y + dy + deep, dye(t)); c.dot(x + 2 + i, y + 1 + dy, C('amber', 3)); c.dot(x + 2 + i, y + dy + deep, C('amber', 2))
    if CLOTH[0]:
        arms(c, x + 10, y + 7, True)
    return [x, y, 28, 17]


def pennon(c, x, y, foot):
    """On a tower's point. Returns its box, for the wind."""
    c.rect(x, y, x, foot, C('timber', 4)); c.rect(x + 1, y, x + 1, foot, C('timber', 2)); c.dot(x, y - 1, C('amber', 4))
    if CLOTH[0]:
        c.map(x + 2, y, ('aaabbbb.......', 'aaaabbbbaa....', 'gaaabbbbaaabb.', 'gaaabbbbaaabb.', 'aaaabbbbaa....', 'aaabbbb.......'), {'a': dye(3), 'b': dye(2), 'g': C('amber', 3)})
    return [x, y, 17, 7]


def hoarding(c, x0, x1, y0, y1, seed):
    """A gallery of boards hung out over a wall's head, for whoever keeps watch in the rain: `y1` the row of its floor."""
    boards(c, x0, y0, x1, y1, seed, 'oak', 3, 5)
    c.shade(box_of(c, x0 + (x1 - x0) * 2 // 3, y0, x1, y1), -1); c.shade(box_of(c, x0, y0, x1, y0 + 3), -1)
    for x in range(x0 + 5, x1 - 7, 13):
        c.rect(x, y0 + 5, x + 7, y0 + 10, C('oak', 0)); c.glow[y0 + 6:y0 + 11, x + 1:x + 7] = C('flame', 2); c.rect(x - 1, y0 + 11, x + 8, y0 + 11, C('oak', 5))
        c.rect(x + 3, y0 + 5, x + 4, y0 + 10, C('oak', 2))
    beam(c, x0 - 1, y1 - 2, x1 + 1, y1 - 2, 4); beam(c, x0 - 1, y0, x1 + 1, y0, 2)
    for x in range(x0 + 1, x1 - 2, 9):
        c.line(x, y1 + 2, x, y1 + 6, C('oak', 4)); c.line(x + 1, y1 + 2, x + 1, y1 + 5, C('oak', 2)); c.line(x + 2, y1 + 2, x + 2, y1 + 3, C('oak', 1))
    c.shade(box_of(c, x0, y1 + 2, x1, y1 + 8) & (c.c // 8 != RAMP['oak']), -1)


# ---- glass


def rose(c, cx, cy, r=18):
    """The great window over the balcony: twelve lights round six round an eye, leaded. Dark jewels by day, a fire by night."""
    yy, xx = grid_of(c)
    d, lee = np.hypot(xx - cx, yy - cy), xx + yy - cx - cy
    for far, tones in ((r + 5.4, (5, 4, 3)), (r + 4.2, (3, 2, 2)), (r + 3.2, (5, 4, 4)), (r + 1.3, (2, 2, 3))):
        c.fill(d <= far, 'stone', np.select([lee < -8, lee < 12], tones[:2], tones[2]))
    c.fill(d <= r + .4, 'ink', 0)
    ring = np.abs(d - r * .605) < .62
    c.fill(ring, 'stone', np.where(lee < 0, 2, 1))
    lights = [(r * .79, k * 30 + 15, r * .178, (('red', 1), ('blue', 1))[k % 2], (('red', 2), ('blue', 1))[k % 2]) for k in range(12)]
    lights += [(r * .385, k * 60 + 30, r * .185, (('blue', 1), ('lilac', 1))[k % 2], (('blue', 2), ('lilac', 2))[k % 2]) for k in range(6)]
    for far, a, wide, day, night in lights + [(0, 0, r * .17, ('amber', 2), ('amber', 4))]:
        x, y = cx + far * np.cos(np.radians(a)), cy + far * np.sin(np.radians(a))
        near = np.hypot(xx - x, yy - y)
        for m, by in ((near <= wide + .35, 0), (np.hypot(xx - x + .8, yy - y + .8) <= wide * .55, 1)):
            c.fill(m, day[0], day[1] + by); c.glow = np.where(m, C(night[0], night[1] + by), c.glow)


def stained(c, x, y, h, field, lit=True):
    """A tall pointed window of the chapel, 13 wide: gold lozenges down a coloured field, a border of another. `x`, `y`: its frame's top left."""
    yy, xx = grid_of(c)
    dx, v = np.abs(xx - x - 6), yy - y
    top = np.array([7, 5, 4, 3, 2, 1, 0])
    arch = lambda i: (dx <= 6 - i) & (v <= h - i) & (v >= top[np.clip(6 - i - dx, 0, 6)] * (dx > 6 - i - 7) + i)
    c.fill(arch(0), 'stone', np.where(xx < x + 6, 5, 3)); c.fill(arch(1), 'ink', 0)
    glass, far = arch(2), dx + np.abs((v + 3) % 11 - 5)
    border, (ramp, other) = glass & (dx == 4), field
    for m, day, night in ((glass & (far > 3) & (dx < 3), (ramp, 1), (ramp, 3)), (border, (other, 1), (other, 3)), (glass & (far <= 2), ('amber', 2), ('amber', 4)), (glass & (far == 0), ('amber', 4), ('amber', 5))):
        c.fill(m, *day)
        if lit:
            c.glow = np.where(m, C(*night), c.glow)
    c.shade(glass & (xx < x + 5) & (yy < y + h * .5) & (far > 3), 1)
    c.rect(x - 1, y + h, x + 13, y + h, C('stone', 5)); c.rect(x - 1, y + h + 1, x + 13, y + h + 1, C('stone', 1))


# ---- the great pieces


def old_tower(c, cx, y, seed, lived=True):
    """The ruin's own, the only one that never fell: rough stones, two worn ledges, moss where the rain stays, and on one side its
    head gone, so that one sees the inside of the wall behind. Lays it on `c`, and gives the row where the breach is lowest."""
    half, high = 33, 172
    yy, xx = grid_of(c)
    u, x = np.clip((xx - cx) / (half + .5), -1, 1), np.arange(c.w) - cx
    # the far side, seen through the breach
    one, rag = Cel(c.w, c.h), np.round(2 * np.sin(np.arange(c.w) / 2.7) + 4 * noise(1, c.w, 5, seed + 9)[0]).astype(int)
    back = (xx >= cx - 4) & (xx <= cx + half - 1) & (yy >= y - high + 18 + rag + np.maximum(0, xx - cx - 22) // 2) & (yy <= y - 110)
    laid(one, back, seed + 1, 1, 6, 11, .7, np.where(xx > cx + 14, 0, 1)); one.shade(back & (yy > y - 134), -1)
    lay(c, one, INK)
    # the near side
    steps_ = np.select([x < -2, x < 5, x < 11, x < 18, x < 27], [0, 9, 21, 33, 38], 30) + rag * (x >= -2)
    teeth = 7 * ((x + 34) % 14 < 8) * (x < -4)
    head = y - high + steps_ - teeth
    m = (np.abs(xx - cx) <= half + (yy > y - 30) * np.round((yy - y + 30) / 10)) & (yy >= head) & (yy <= y - 2 + 2 * np.sqrt(1 - u ** 2) + .3)
    one = Cel(c.w, c.h)
    stones(one, cx - half - 4, y - high - 8, cx + half + 4, y, seed, [6 + (k * 5) % 3 for k in range(28)], 3, .5, (8, 14), m)
    one.c = np.where(m & (noise(c.h, c.w, 21, seed + 2, 13) > .5) & (one.c % 8 != 1), C('stone', 3), one.c)  # the stones that sleep
    one.shade(m, np.select([u < -.86, u < -.34, u < .2, u < .66], [0, 1, 0, -1], -2) + (noise(c.h, c.w, 5, seed + 3, 8) > .74) * -1)
    lip = m & ~move(m, 0, 1)
    one.fill(lip | move(lip, 0, 1) & m, 'stone', np.where(u < .1, 5, 4))
    for h0 in (150, 98, 50):                                  # its ledges
        d = yy - (y - h0) - np.round(2 * np.sqrt(1 - u ** 2))
        on = m & (d >= 0) & (d < 3) & (noise(c.h, c.w, 7, seed + h0) > .27)
        one.fill(on, 'stone', np.select([u < -.3, u < .3, u < .7], [5, 4, 3], 2) - (d == 2)); one.shade(m & (d >= 3) & (d < 5), -1)
        green = m & (d < 1) & (d > -4 + 5 * noise(c.h, c.w, 5, seed + h0 + 1, 40)) & (noise(1, c.w, 8, seed + h0 + 2)[0][None, :] > .5)
        one.fill(green, 'moss', np.where(d < -1, 4, 3) - (u > .3))
    damp = m & (yy > y - 40) & (noise(c.h, c.w, 10, seed + 4, 6) + (yy - y) / 130 > .5)
    one.fill(damp, 'moss', np.clip(one.c % 8, 1, 3)); one.fill(damp & ~move(damp, 0, 1) & (noise(c.h, c.w, 4, seed + 5) > .4), 'moss', 4)
    for dx, h0, lit in ((-17, 136, True), (6, 116, True), (-10, 82, False), (12, 66, True), (-18, 36, False)):
        slot(one, cx + dx, y - h0, lit and lived)
        if not lived:
            one.fill(box_of(one, cx + dx - 1, y - h0 - 1, cx + dx + 4, y - h0 + 10) & (one.c // 8 == RAMP['blue']), 'ink', 0)
    lay(c, one, INK)
    leafy(c, [(cx + 25 + 4 * np.sin(k / 1.7), y - 3 - k * 9, 6.4 - k * .4, 30 - k) for k in range(13)] + [(cx + 14 + 4 * np.sin(k), y - 5 - k * 8, 4.6 - k * .5, 18) for k in range(6)], seed + 6, (1, 2, 3))
    return y - high + 40


def birch(c, x, y, tall, seed):
    """Self-sown, white and thin, `y` where its foot holds."""
    one = Cel(c.w, c.h)
    for k in range(tall):
        a = round(x + 2.4 * np.sin(k / tall * 2.6) + k * .05)
        one.dot(a, y - k, C('plaster', 5)); one.dot(a + 1, y - k, C('plaster', 3 if k % 7 else 1))
        if k < tall * .5:
            one.dot(a + 2, y - k, C('plaster', 2))
        if k % 9 == 4:
            one.dot(a, y - k, INK)
    a = x + 2
    leafy(one, [(a - 1, y - tall, 5, 26), (a - 6, y - tall + 6, 4.4, 18), (a + 6, y - tall + 5, 4.6, 20), (a, y - tall + 9, 5, 18), (a - 8, y - tall + 13, 3, 9), (a + 9, y - tall + 13, 3, 9)], seed, (3, 4, 5))
    lay(c, one, cast=None)


def far_back(c, Y):
    """What rises behind it all: cooler, lighter, hardly any stone drawn."""
    up = lambda h: Y - h
    sway = []
    one = Cel(c.w, c.h)  # a long roof of slate, and two stacks
    steep(one, 104, 250, up(180), up(140), 10, 31, sun=0, busy=.2); haze(one)
    lay(c, one)
    for x, h in ((122, 196), (232, 200)):
        one = Cel(c.w, c.h)
        chimney(one, x, up(h), up(172), 32 + x, 11); haze(one); lay(c, one)
    for cx, half, wall_top, tip, seed in ((206, 10, 204, 250, 41), (505, 11, 172, 222, 42)):
        one = Cel(c.w, c.h)
        drum(one, cx, half, up(wall_top), up(60), seed, 4, 6, .22)
        slot(one, cx - 3, up(wall_top - 14)); slot(one, cx + 1, up(wall_top - 38), cx > 300)
        cone(one, cx, up(tip), up(wall_top), half + 5, seed, 'slate')
        haze(one)
        one.rect(cx, up(tip) - 5, cx, up(tip), C('amber', 4)); one.dot(cx, up(tip) - 6, C('amber', 5))
        lay(c, one)
    return sway


def bell_tower(c, Y, cx=437):
    """The chapel's: a square tower, its bell in the open, under a spire of copper long gone green."""
    up = lambda h: Y - h + LOW - 2
    yy, xx = grid_of(c)
    one = Cel(c.w, c.h)
    m = box_of(one, cx - 16, up(202), cx + 16, up(70))
    laid(one, m, 51, 4, 6, 12, .34, np.select([xx < cx - 13, xx > cx + 9], [1, -1], 0))
    quoins(one, cx - 16, up(202), up(150)); quoins(one, cx + 16, up(202), up(150), True)
    for h in (166, 204):
        one.rect(cx - 18, up(h), cx + 18, up(h) + 1, C('stone', 5)); one.rect(cx - 18, up(h) + 2, cx + 18, up(h) + 2, C('stone', 3)); one.rect(cx - 16, up(h) + 3, cx + 16, up(h) + 4, C('stone', 2))
    hole = (np.abs(xx - cx) <= 9) & (yy <= up(172)) & (yy >= up(188)) | (np.hypot(xx - cx, yy - up(188)) <= 9.3) & (yy < up(188))
    one.fill(grow(grow(hole)), 'stone', np.where(xx < cx, 5, 4)); one.fill(grow(hole), 'stone', 2); one.fill(hole, 'ink', 0)
    one.rect(cx - 9, up(189), cx + 9, up(188), C('timber', 3)); one.rect(cx - 9, up(187), cx + 9, up(187), C('timber', 1))
    one.map(cx - 6, up(187), ['.....b.....', '....abc....', '...aabbc...', '...aabbc...', '...aabbc...', '..aaabbcc..', '..aaabbcc..', '.aaaabbbcc.', 'aaabbbbbccc', '.....c.....'], {'a': C('amber', 4), 'b': C('amber', 3), 'c': C('amber', 1)})
    slot(one, cx - 2, up(152))
    # the spire: four small gables' feet, then it goes up in seams
    tip, foot = up(274), up(205)
    f = np.clip((yy - tip) / (foot - tip), 0, 1)
    wide = .6 + 20 * (.66 * f + .34 * f ** 3.4)
    spire = (yy >= tip) & (yy <= foot) & (np.abs(xx - cx) <= wide)
    u = (xx - cx) / wide
    seam = np.abs(u * 4 - np.round(u * 4)) * wide / 4 < .55
    streak = noise(c.h, c.w, 2.2, 52, 26)
    one.fill(spire, 'tide', np.select([u < -.62, u < -.1, u < .42, u < .78], [5, 4, 4, 3], 2) - (streak > .66) * 1 - seam * 1)
    one.fill(spire & (streak < .2) & (f > .35) & (u < .5), 'copper', 2)
    one.roofed(spire)
    one.shade(spire & (yy > foot - 2), -1)
    one.fill((yy == foot + 1) & (np.abs(xx - cx) < 20), 'ink', 0)
    one.rect(cx, tip - 7, cx, tip + 2, C('amber', 3)); one.map(cx - 4, tip - 11, ['..a......', '.aab...bb', 'aaaabbbb.', '..aabbb..', '....b....'], {'a': C('amber', 4), 'b': C('amber', 2)})  # a cock, that turns with the wind when it feels like it
    lay(c, one)


def the_keep(c, Y):
    """The highest: a square keep under a great roof of slate, a small turret at one shoulder, and its stair in a round tower at the other."""
    up = lambda h: Y - h + LOW
    yy, xx = grid_of(c)
    x0, x1 = 246, 340
    one = Cel(c.w, c.h)
    laid(one, box_of(one, x0, up(214), x1, up(60)), 61, 4, 7, 14, .36, np.select([xx < x0 + 3, xx > x1 - 14], [1, -1], 0))
    steep(one, x0 + 1, x1 - 1, up(270), up(214), 30, 62, sun=.15)
    for k, x in enumerate((268, 294)):                        # two dormers in the slope, and a louvre: nobody measured
        for j in range(13):
            w = 1 + j * 8 // 12
            one.rect(x - w, up(248) + j, x, up(248) + j, C('slate', 5 - (j % 4 == 3))); one.rect(x + 1, up(248) + j, x + w, up(248) + j, C('slate', 2 - (j % 4 == 3)))
        one.rect(x - 7, up(235), x + 7, up(221), C('stone', 4)); one.rect(x + 5, up(235), x + 7, up(221), C('stone', 3)); one.rect(x - 9, up(235), x + 9, up(235), C('ink', 0))
        window(one, x - 5, up(233), ATTIC, key=frame('timber', 0, 'red'), lit=k == 0)
        one.dot(x, up(249), C('amber', 4)); one.dot(x, up(250), C('amber', 4)); one.dot(x, up(251), C('amber', 5))
    for j in range(7):
        one.rect(318 - j, up(243) + j, 318 + j, up(243) + j, C('slate', 5 if j < 6 else 1)); one.rect(319, up(243) + j, 318 + j, up(243) + j, C('slate', 2 if j < 6 else 1))
    one.rect(316, up(239), 320, up(238), INK)
    crenels(one, x0 - 3, x1 + 3, up(214), 4, 8, 6, 7)
    one.rect(x0 - 3, up(213), x1 + 3, up(209), C('stone', 4)); one.rect(x0 - 3, up(213), x1 - 20, up(213), C('stone', 5)); one.rect(x0 - 3, up(209), x1 + 3, up(209), C('stone', 2))
    corbels(one, x0 - 3, x1 + 3, up(208), 4)
    one.shade(box_of(one, x0, up(202), x1, up(199)), -1)
    for k, (x, h) in enumerate(((262, 196), (277, 196), (288, 196), (330, 191))):
        window(one, x - 4, up(h), LANCET, k != 1, DRESSED)
    for k, x in enumerate((255, 270)):
        window(one, x - 4, up(168), LANCET, k == 0, DRESSED)
    one.rect(x0, up(176), x1, up(176), C('stone', 5)); one.rect(x0, up(175), x1, up(175), C('stone', 3)); one.rect(x0, up(174), x1, up(174), C('stone', 2))
    leafy(one, [(250 + 3 * np.sin(k), up(118 + k * 8), 5 - k * .5, 17 - k) for k in range(7)], 63, (2, 3, 4))
    for x in (279, 309):
        finial(one, x, up(271))
    lay(c, one)
    # the turret on its shoulder
    one = Cel(c.w, c.h)
    drum(one, 247, 8, up(236), up(196), 64, 4, 6, .3)
    for j in range(9):
        one.rect(239 + j, up(197) + j, 255 - j, up(197) + j, C('stone', (4, 5, 3, 4, 2, 3, 2, 2, 1)[j])); one.rect(249, up(197) + j, 255 - j, up(197) + j, C('stone', (3, 4, 2, 3, 1, 2, 1, 1, 0)[j]))
    slot(one, 244, up(222))
    cone(one, 247, up(266), up(235), 12, 65, 'slate')
    sway = [pennon(one, 247, up(282), up(265))]
    lay(c, one)
    # its stair
    one = Cel(c.w, c.h)
    drum(one, 349, 13, up(238), up(60), 66, 4, 6, .34)
    for k, (dx, h) in enumerate(((-6, 226), (2, 202), (-7, 178), (0, 154), (-5, 130))):  # one follows the steps up
        slot(one, 348 + dx, up(h), k != 3)
    crown(one, 349, 16, up(232), 67, 4, 7, teeth=False)
    cone(one, 349, up(286), up(238), 19, 68, 'slate')
    finial(one, 349, up(284))
    lay(c, one)
    sway.append(standard(c, 293, up(285), up(268)))
    return sway


def left_wing(c, Y):
    """The old hall's wing, in the village's own lime and tiles: the courier's chimney was carried up stone by stone, and set there."""
    up = lambda h: Y - h
    yy, xx = grid_of(c)
    one = Cel(c.w, c.h)
    wall(one, 80, up(108), 250, up(50), 71, 8)
    for x in (92, 164, 196, 226):
        beam(one, x, up(106), x, up(52))
    beam(one, 90, up(72), 250, up(72), 3)
    for k, x in enumerate((172, 203, 233)):
        window(one, x, up(97), TALL, k != 1, frame('timber', 0, 'red')); flower_box(one, x - 1, up(80), 15, 72 + x)
    slope(one, 84, 256, up(154), up(106), 73, sag=2, sun=.1)
    for k, x in enumerate((180, 214)):
        front = gable(one, x, up(142), 12, 10, 74 + x)
        face = (yy > front + 2) & (np.abs(xx - x) <= 9) & (yy < up(117))
        one.fill(face, 'plaster', np.where(yy - front < 5, 2, 4))
        window(one, x - 5, up(134), ATTIC, k == 0, frame('timber', 0, 'petal'))
        one.rect(x - 10, up(119), x + 10, up(118), C('timber', 3)); one.rect(x - 10, up(117), x + 10, up(117), C('timber', 1))
        barge(one, x, up(142), 12)
    lay(c, one)
    # the manor's gable, its beams showing
    one = Cel(c.w, c.h)
    cx, half = 128, 29
    wall(one, cx - 24, up(116), cx + 24, up(50), 75, 4)
    front = gable(one, cx, up(152), half, 18, 76)
    face = (yy > front + 2) & (np.abs(xx - cx) <= 24) & (yy <= up(112))
    one.fill(face, 'plaster', np.where(yy - front < 6, 2, 4))
    for x in (cx - 24, cx + 22):
        beam(one, x, up(116), x, up(52))
    beam(one, cx - 24, up(114), cx + 24, up(114), 4); beam(one, cx - 24, up(74), cx + 24, up(74), 3)
    beam(one, cx - 1, up(146), cx - 1, up(136)); beam(one, cx - 21, up(100), cx - 12, up(112), 2); beam(one, cx + 20, up(100), cx + 11, up(112), 2)
    window(one, cx - 5, up(133), ROUND, key=frame('timber', 0, 'petal'))
    for x in (cx - 16, cx + 3):
        window(one, x, up(104), TALL, key=frame('timber', 0, 'red'))
    flower_box(one, cx - 18, up(87), 36, 77)
    barge(one, cx, up(152), half)
    lay(c, one)
    one = Cel(c.w, c.h)
    smoke = chimney(one, 157, up(196), up(150), 256, 15)  # the first house's, stone for stone
    lay(c, one)
    return [smoke]


def chapel(c, Y):
    """The right wing: the chapel's tall coloured windows, a square tower with its gallery of boards, the kitchens under their fat stack."""
    up = lambda h: Y - h
    yy, xx = grid_of(c)
    one = Cel(c.w, c.h)
    laid(one, box_of(one, 368, up(112), 482, up(50)), 81, 4, 6, 13, .34)
    for k, x in enumerate((386, 408, 430, 452)):
        stained(one, x - 6, up(104), 34, (('blue', 'red'), ('red', 'blue'), ('blue', 'red'), ('leaf', 'red'))[k], k != 2)
    for x in (374, 396, 418, 440, 463):
        one.rect(x, up(108), x + 4, up(50), C('stone', 4)); one.rect(x, up(108), x + 1, up(50), C('stone', 5)); one.rect(x + 4, up(106), x + 4, up(50), C('stone', 2)); one.rect(x - 1, up(108), x + 5, up(107), C('stone', 5))
        one.shade(box_of(one, x + 5, up(106), x + 7, up(50)), -1)
    steep(one, 362, 488, up(154), up(110), 8, 86, sun=.1, flare=1.0)
    for x in (380, 474):
        finial(one, x, up(155))
    lay(c, one)
    # kitchens
    one = Cel(c.w, c.h)
    wall(one, 506, up(92), 562, up(40), 87, 6)
    for x in (522, 540):
        window(one, x, up(82), TALL, key=frame('timber', 0, 'red'))
    slope(one, 500, 568, up(122), up(90), 88, hip=5, sag=2)
    lay(c, one)
    one = Cel(c.w, c.h)
    smoke = [brick_stack(one, 520, up(146), up(110), 89, 15, 2)]
    lay(c, one)
    # the square tower
    one = Cel(c.w, c.h)
    x0, x1 = 476, 512
    laid(one, box_of(one, x0, up(130), x1, up(40)), 90, 3, 6, 12, .5, np.select([xx < x0 + 3, xx > x1 - 9], [1, -1], 0))
    quoins(one, x0, up(118), up(40)); quoins(one, x1, up(118), up(40), True)
    window(one, 490, up(104), LANCET, key=DRESSED)
    hoarding(one, x0 - 5, x1 + 5, up(140), up(120), 91)
    steep(one, x0 - 9, x1 + 9, up(186), up(139), 23, 92, 'tile', LIP, .2, .6)
    finial(one, 494, up(186))
    lay(c, one)
    return smoke


def curtain(c, x0, x1, top, foot, seed, base=3):
    """A length of wall between two towers, its walk and its teeth: `top`: the walk's row."""
    yy, xx = grid_of(c)
    laid(c, box_of(c, x0, top, x1, foot), seed, base, 7, 14, .46)
    crenels(c, x0, x1, top, base, 8, 6, 7)
    c.rect(x0, top + 1, x1, top + 2, C('stone', base + 2)); c.rect(x0, top + 3, x1, top + 3, C('stone', base)); c.rect(x0, top + 4, x1, top + 4, C('stone', base - 2)); c.shade(box_of(c, x0, top + 5, x1, top + 7), -1)
    c.shade(box_of(c, x0, foot - 5, x1, foot), -1)


def flight(c, x0, foot, n, top, seed, run=5):
    """A stair of stone along a wall, going up to the right to the row `top`: its side, its worn treads, and a hollow under it that is
    never wasted: the wood is dry there."""
    yy, xx = grid_of(c)
    one, x1 = Cel(c.w, c.h), x0 + n * run
    edge = lambda x: foot - 3 - np.round((np.clip((x - x0) // run, 0, n - 1) + 1) * (foot - 3 - top) / n)
    m = (xx >= x0) & (xx <= x1 + 13) & (yy >= edge(xx)) & (yy <= foot)
    laid(one, m, seed, 4, 6, 12, .5)
    one.shade(m & (yy >= edge(xx) + 5) & (yy < edge(xx) + 7), -1)
    one.fill(m & (yy < edge(xx) + 1), 'stone', 5); one.fill(m & (yy == edge(xx) + 1), 'stone', 4); one.fill(m & (yy == edge(xx) + 2), 'stone', 2)
    one.shade(m & ((xx - x0) % run == 0) & (yy < edge(xx) + 5) & (xx < x1), -2)
    one.shade(m & (xx > x1 + 10), -1)
    cx, half = x1 - 9, 10
    hole = (np.abs(xx - cx) <= half) & (yy <= foot) & ((yy >= foot - 20) | (np.hypot(xx - cx, yy - foot + 20) <= half + .4))
    one.fill(grow(grow(hole)) & (yy <= foot), 'stone', np.where(xx < cx, 5, 4)); one.fill(grow(hole) & (yy <= foot), 'stone', 1); one.fill(hole, 'ink', 0)
    pile = Cel(c.w, c.h); woodpile(pile, cx - half, foot, 4, 4, seed + 1)
    one.c = np.where(hole & pile.a, pile.c, one.c); one.shade(hole & (xx > cx + 4), -1)
    lay(c, one, INK, (7, 4))


def cloister(c, x0, foot, n, seed):
    """A covered walk against the wall, `n` arches under a roof of tiles: somebody always leaves its lantern burning."""
    yy, xx = grid_of(c)
    one, wide = Cel(c.w, c.h), 17
    x1 = x0 + n * wide + 3
    laid(one, box_of(one, x0, foot - 29, x1, foot), seed, 4, 6, 12, .4)
    for k in range(n):
        cx = x0 + 10 + k * wide
        hole = (np.abs(xx - cx) <= 6) & (yy <= foot - 5) & (yy >= foot - 19) | (np.hypot(xx - cx, yy - foot + 19) <= 6.3) & (yy < foot - 19)
        one.fill(grow(hole), 'stone', np.where(xx < cx, 5, 3)); one.fill(hole, 'stone', 0)
        one.fill(hole & (yy > foot - 17) & (yy <= foot - 5) & (xx < cx + 3), 'stone', 1)
        warm = np.hypot(xx - (x0 + 10 + (n // 2) * wide), (yy - foot + 20) * 1.2)
        one.glow = np.where(hole, np.select([warm < 9, warm < 26, warm < 44], [C('amber', 3), C('amber', 2), C('amber', 1)], C('timber', 1)), one.glow)
        one.rect(cx - 7, foot - 5, cx + 7, foot - 5, C('stone', 5)); one.rect(cx - 7, foot - 4, cx + 7, foot - 4, C('stone', 2))
        if k == n // 2:
            one.map(cx - 2, foot - 24, ['..i..', '.iIi.', '.yyy.', '.yYy.', '.yyy.', '.iii.'], {'i': C('stone', 2), 'I': C('stone', 4), 'y': (C('flame', 3), C('flame', 3)), 'Y': (C('plaster', 5), C('flame', 4))})
    slope(one, x0 - 5, x1 + 5, foot - 46, foot - 29, seed + 1, sag=0, sun=.2)
    lay(c, one, INK, (7, 4))


def walls(c, Y):
    """The two curtains, set back from the towers: a stair climbs one, a covered walk leans on the other, and the kitchens look out."""
    up = lambda h: Y - h
    one = Cel(c.w, c.h)
    curtain(one, 80, 250, up(58), up(8), 101)
    one.c[:up(58), 175:189] = -1                             # the parapet lets the stair through
    for x, lit in ((96, False), (206, True), (226, False)):
        slot(one, x, up(45), lit)
    lay(c, one, INK, None)
    flight(c, 108, up(4), 13, up(58), 104)
    one = Cel(c.w, c.h)
    curtain(one, 366, 474, up(70), up(8), 102)
    curtain(one, 475, 560, up(50), up(8), 103)
    for x in (394, 424, 454):
        slot(one, x, up(63), x != 424)
    for x in (488, 516):
        window(one, x, up(36), CASEMENT, key=frame('timber', 0, 'red')); shutters(one, x, up(36), 12, 'madder')
    lay(c, one, INK, None)
    cloister(c, 381, up(4), 5, 105)


def gatehouse(c, Y):
    """The gate under the balcony, between two towers no two masons agreed on; and in the great leaves, the red door that was there first."""
    up = lambda h: Y - h
    yy, xx = grid_of(c)
    cx, sway = AXIS, []
    # the great hall's gable, and its rose
    one = Cel(c.w, c.h)
    half, apex, eave_ = 47, up(182), up(128)
    front = apex + np.abs(xx - cx) * (eave_ - apex) / half
    m = (np.abs(xx - cx) <= half) & (yy >= front) & (yy <= up(60))
    laid(one, m, 111, 4, 6, 12, .34, np.where(xx > cx + 26, -1, 0))
    for j, t in enumerate((5, 5, 4, 1)):
        one.fill(m & (yy >= front + j) & (yy < front + j + 1), 'stone', t - (xx > cx) * (j < 3))
    one.shade(m & (yy < front + 8) & (yy >= front + 4), -1)
    rose(one, cx, up(136))
    finial(one, cx, apex)
    lay(c, one)
    # the front: gate, balcony, three doors that open on it
    one = Cel(c.w, c.h)
    laid(one, box_of(one, cx - 32, up(114), cx + 32, up(0)), 112, 4, 7, 14, .4)
    one.rect(cx - 32, up(116), cx + 32, up(115), C('stone', 5)); one.rect(cx - 32, up(114), cx + 32, up(114), C('stone', 2))
    for x, w, h in ((cx - 21, 8, 21), (cx, 14, 24), (cx + 21, 8, 21)):
        hole = (np.abs(xx - x + .5) <= w / 2) & (yy <= up(88)) & (yy >= up(88 + h - w // 2)) | (np.hypot(xx - x + .5, yy - up(88 + h - w // 2)) <= w / 2)
        one.fill(grow(grow(hole)), 'stone', np.where(xx < x, 5, 4)); one.fill(grow(hole), 'stone', 2); one.fill(hole, 'timber', 1)
        glass = hole & (np.abs(xx - x + .5) >= 1) & ((yy - up(88 + h - 4)) % 7 != 0) & ~move(~hole, 1, 0) & ~move(~hole, -1, 0)
        one.fill(glass, 'blue', np.where((xx + yy) % 9 < 3, 2, 1)); one.glow = np.where(glass, C('flame', 3), one.glow); one.glow = np.where(glass & (yy > up(100)), C('flame', 4), one.glow)
    hole = voussoirs(one, cx - .5, 20.5, up(60), up(40), up(8), 5, 113)
    one.fill(hole, 'timber', 0)
    leaves(one, hole, cx, 114, 1, 'oak')
    one.shade(hole & move(~hole & (yy < up(20)), 0, 4) & hole, -1)
    for h in (50, 34, 17):
        strap(one, cx - 20, cx - 8, up(h)); strap(one, cx + 7, cx + 19, up(h), False)
    for x in (cx - 15, cx + 14):
        for h in (57, 45, 28):
            one.dot(x, up(h), C('stone', 4)) if hole[up(h), x] else None
    lay(c, one, INK, None)
    # the wicket: the first house's red door, in its own frame of new oak
    one = Cel(c.w, c.h)
    r, top, foot = 9, up(28), up(9)
    door_ = (np.abs(xx - cx + .5) < r) & (yy >= top) & (yy <= foot) | (np.hypot(xx - cx + .5, yy - top) < r) & (yy < top)
    one.fill(grow(grow(door_)) & (yy <= foot), 'timber', np.where(xx + yy < cx + top + 3, 5, 3)); one.fill(grow(door_) & (yy <= foot), 'timber', 1)
    plank = (xx - cx + 40) % 4
    one.fill(door_, 'madder', np.where(plank == 0, 1, np.where(xx < cx, 3, 2))); one.shade(door_ & ~move(door_, 0, 2), -1)
    for k in (top + 2, foot - 5):
        one.rect(cx - r + 1, k, cx + 3, k + 1, C('stone', 1)); one.rect(cx - r + 1, k, cx - 3, k, C('stone', 3))
    one.dot(cx + 5, foot - 11, C('amber', 4)); one.dot(cx + 5, foot - 10, C('amber', 2))
    lay(c, one, INK, None)
    door_box = [cx - r, top - r + 1, cx + r - 1, foot]
    # the steps
    one = Cel(c.w, c.h)
    for k in range(3):
        a, b, r0 = cx - 27 - 5 * k, cx + 26 + 5 * k, up(8 - 3 * k)
        one.rect(a, r0, b, r0 + 2, C('stone', 4)); one.rect(a, r0, b, r0, C('stone', 5)); one.rect(a, r0 + 2, b, r0 + 2, C('stone', 2)); one.rect(b - 5, r0 + 1, b, r0 + 1, C('stone', 3))
    lay(c, one, None, None)
    # its two towers
    for k, (x, hw, h) in enumerate(((261, 18, 126), (355, 19, 108))):
        one = Cel(c.w, c.h)
        drum(one, x, hw, up(h), Y, 115 + k, 4 - k, 7)
        one.fill((np.abs(xx - x) <= hw + 1) & (yy == up(13)), 'stone', np.select([xx < x - 6, xx < x + 6], [5, 4], 2)); one.shade((np.abs(xx - x) <= hw) & (yy == up(12)), -2)
        if k:
            hoarding(one, x - hw - 4, x + hw + 4, up(124), up(104), 117)
            cone(one, x, up(166), up(123), hw + 8, 118)
        else:
            crown(one, x, hw + 3, up(124), 117, 4, 8, teeth=False)
            cone(one, x, up(192), up(130), hw + 7, 118)
        sway.append(pennon(one, x, up(208 if not k else 182), up(190 if not k else 164)))
        slot(one, x - (4 if k else 0), up(98 if k else 112), not k)
        lay(c, one, INK, (10, 5))
        sway.append(colours(c, x - 8, up(90 if k else 98), 16, 50))
    # the balcony: its floor on its brackets, its rail, the cloth over it
    one = Cel(c.w, c.h)
    for x in (cx - 27, cx - 10, cx + 7, cx + 22):
        for j, (w, t) in enumerate(((6, 4), (6, 3), (5, 3), (4, 2), (3, 2))):
            one.rect(x, up(84) + j, x + w - 1, up(84) + j, C('stone', t)); one.dot(x, up(84) + j, C('stone', 5))
    one.rect(cx - 30, up(88), cx + 29, up(85), C('stone', 4)); one.rect(cx - 30, up(88), cx + 20, up(88), C('stone', 5)); one.rect(cx - 30, up(85), cx + 29, up(85), C('stone', 2))
    one.rect(cx - 30, up(98), cx + 29, up(97), C('stone', 5)); one.rect(cx - 30, up(96), cx + 29, up(96), C('stone', 2))
    for x in range(cx - 29, cx + 28, 5):
        one.map(x, up(95), ['ab.', 'aab', 'aab', '.a.', 'aab', 'aab', 'aab'], {'a': C('stone', 5), 'b': C('stone', 3)})
    lay(c, one, INK, (2, 5))
    w = 30
    c.glow[up(99):up(98) + 19, cx - w // 2:cx + w // 2] = -1
    for i in range(w if CLOTH[0] else 0):                     # gold at its edge, ARMS on it
        x, t = cx - w // 2 + i, (3, 3, 2, 2, 2, 1, 2, 3, 3, 2, 2, 1, 1, 2, 2)[i % 15]
        low = up(98) + 17 + round(1.4 * np.sin(i / 2.4))
        c.rect(x, up(99), x, low, dye(t)); c.rect(x, low - 2, x, low - 1, C('amber', 3 + (t > 2))); c.rect(x, up(99), x, up(99), dye(4 if i < 20 else 3))
    if CLOTH[0]:
        arms(c, cx - 1, up(90), True)
    lamp = lantern(c, 280, up(46)); other = lantern(c, 336, up(46), left=True)
    return door_box, lamp, [other], sway


def ends(c, Y):
    """The tower at the far right, tallest of the front, and the little one built against its knee."""
    up = lambda h: Y - h
    yy, xx = grid_of(c)
    one = Cel(c.w, c.h)
    drum(one, 564, 24, up(156), Y, 121, 3, 7)
    crown(one, 564, 29, up(152), 122, 4, 10, teeth=False)
    cone(one, 564, up(236), up(160), 34, 123)
    for x, h, lit in ((557, 134, True), (570, 104, False), (556, 80, True)):
        window(one, x, up(h), LANCET, lit, DRESSED)
    sway = [pennon(one, 564, up(254), up(234))]
    lay(c, one, INK)
    sway.append(colours(c, 548, up(64), 14, 42))
    one = Cel(c.w, c.h)
    drum(one, 588, 14, up(78), Y, 124, 4, 6)
    cone(one, 588, up(116), up(76), 19, 125)
    slot(one, 583, up(60)); finial(one, 588, up(115))
    lay(c, one, INK)
    return sway


def bush(c, x, y, wide, tall, seed, blooms='petal'):
    """A rose bush as they grow when nobody clips them: round, darker below, in flower on the side of the sun."""
    g, one = rng(seed), Cel(c.w, c.h)
    spots = [(x + wide * (g.random() - .5) * .8, y - tall * (.2 + .6 * g.random()), min(wide, tall) * .3, 16) for _ in range(max(5, wide // 3))]
    leafy(one, [(x + i * wide * .2, y - 3, tall * .3, 16) for i in (-2, -1, 0, 1, 2)], seed, (1, 2, 2))
    leafy(one, spots, seed + 1, (2, 3, 4)); leafy(one, [(a - 1, b - 1.5, r * .7, 7) for a, b, r, _ in spots], seed + 2, (4, 5, 5))
    for a, b, _, _ in spots + spots[::2]:
        a, b = int(a + g.integers(-3, 2)), int(b - g.integers(0, 4))
        for dx, dy, t in ((0, 0, 4), (1, 0, 3), (0, 1, 3), (1, 1, 1)):
            one.dot(a + dx, b + dy, C(blooms, t))
    one.c[y + 1:] = -1
    one.outline(C('leaf', 0))
    lay(c, one, None, (3, 2))


def clipped(c, x, y, r, seed):
    """Box, cut round on its stem in a pot, by somebody with one good eye."""
    one, (yy, xx) = Cel(c.w, c.h), grid_of(c)
    d = np.hypot(xx - x, yy - y + 13 + r)
    one.rect(x - 1, y - 15, x, y - 7, C('timber', 2))
    one.fill(d <= r, 'leaf', np.select([np.hypot(xx - x + r * .35, yy - y + 13 + r * 1.4) < r * .5, np.hypot(xx - x + 1, yy - y + 14 + r) < r * .8], [4, 3], 2))
    for j in range(7):
        w = 6 - j // 3
        one.rect(x - w, y - 6 + j, x + w - 1, y - 6 + j, C('tile', 3)); one.rect(x + w - 4, y - 6 + j, x + w - 1, y - 6 + j, C('tile', 2)); one.dot(x - w, y - 6 + j, C('tile', 4))
    one.rect(x - 7, y - 7, x + 6, y - 6, C('tile', 4)); one.rect(x + 2, y - 7, x + 6, y - 6, C('tile', 3))
    one.outline(); lay(c, one, None, (4, 2))


PIGEONS = (['.ww....', 'kwww...', '.wwwgg.', '..wwggg', '...o...'], ['....ww.', '...wwwk', '.ggwww.', 'gggww..', '...o...'], ['..ww...', 'gwwwk..', 'ggwww..', '.gggww.', '..o.o..'])


def pigeon(c, x, y, k=0):
    """`y`: the row it stands on."""
    standing(c, Cel.map, x, y - 5, PIGEONS[k], {'w': C('plaster', 4), 'g': C('stone', 3), 'k': C('hair', 2), 'o': C('hair', 2)})


def gardens(c, Y):
    """In the hollow before the curtains: roses, box in pots, whatever grows on a warm wall, and the kitchen's cabbages, which were there first."""
    up = lambda h: Y - h
    leafy(c, [(240 - k * 1.6 + 3 * np.sin(k), up(8 + k * 7), 6.4 - k * .5, 24 - k) for k in range(10)], 134, (2, 3, 4), flowers=[(round(240 - k * 1.6 + 3 * np.sin(k)) + k % 3 - 1, up(9 + k * 7)) for k in range(8)])
    leafy(c, [(473 + 3 * np.sin(k), up(8 + k * 8), 6.4 - k * .5, 26 - k) for k in range(10)], 135, (2, 3, 4))
    for x, wide, tall, seed in ((96, 20, 17, 150), (218, 26, 20, 153), (374, 15, 14, 154)):
        bush(c, x, up(1), wide, tall, seed)
    for x, r in ((192, 6), (480, 6)):
        clipped(c, x, up(1), r, 160 + x)
    for k, x in enumerate(range(494, 540, 9)):
        standing(c, Cel.map, x - 3, up(6), ['..aaa..', '.abbba.', 'abcbcba', 'bcbbbcb', '.bcccb.'] if k != 3 else ['.......', '.......', '...a...', '.cbab..', '..ccc..'], {'a': C('leaf', 5), 'b': C('leaf', 4), 'c': C('leaf', 2)})


def castle_great():
    c, p = plot(37, 12, 106)
    Y = p.y
    sway = far_back(c, Y)
    bell_tower(c, Y)
    sway += the_keep(c, Y)
    smokes = left_wing(c, Y) + chapel(c, Y)
    walls(c, Y)
    door_, lamp, others, flags = gatehouse(c, Y)
    sway += flags + ends(c, Y)
    birch(c, 68, Y - 126, 40, 142)
    old_tower(c, 49, Y, 141)
    rooted(c, Y, 143, door_)
    gardens(c, Y)
    for x, h, k in ((101, 155, 0), (109, 155, 1), (20, 180, 1), (324, 99, 1), (452, 157, 0), (460, 157, 1)):
        pigeon(c, x, Y - h, k)
    standing(c, Cel.map, 443, Y - 56, CAT, {'a': C('hair', 3), 'b': C('hair', 2), 'w': C('plaster', 5), 'k': INK})
    standing(c, boots, 340, Y - 1)
    c.c[Y + 1:] = c.c[:2] = c.c[:, :2] = c.c[:, -2:] = -1
    c.c = np.where(grow(c.a & (c.c != INK)) & ~c.a, INK, c.c)
    return c, p.facts(door_, smokes, lamp, sway=sway, lamps=others)


def castle_crowned():
    """The same, its cloths down: whoever wears the crown hangs their country's own there (castle_flags). `hangs`: where each is
    in a flag's picture, then where on the castle."""
    CLOTH[0] = None
    c, facts = castle_great()
    CLOTH[0] = 'red'
    hangs, at = [], 1
    for x, y, w, h in facts.pop('sway') + [[AXIS - 15, facts['foot'][1] - 99, 30, 20]]:
        hangs.append([at, 1, w + 8, h + 8, x - 4, y - 4])      # its dark line with it
        at += w + 10
    return c, dict(facts, hangs=hangs)


def castle_flags():
    """Every flag there is (Realm.flag) as the castle wears it, cloth by cloth."""
    bare, facts = castle_crowned()
    out, hangs = {}, facts['hangs']
    for cloth in ('red', *DYES):
        for sign in BORNE:
            ARMS[:] = (CROWN, GOLD, CROWN, GOLD) if sign == 'crown' else (BORNE[sign], GILT, DEVICES[sign].split(), {'Y': C('amber', 4), 'y': C('amber', 3), 'F': C('amber', 5)})
            CLOTH[0] = cloth
            whole, one = castle_great()[0], Cel(hangs[-1][0] + hangs[-1][2] + 1, max(h for _, _, _, h, *_ in hangs) + 2)
            for x, y, w, h, over, down in hangs:
                new = whole.c[down:down + h, over:over + w]
                one.c[y:y + h, x:x + w] = np.where(new != bare.c[down:down + h, over:over + w], new, -1)
            out[cloth + '_' + sign] = one, {'foot': [one.w // 2, one.h - 1]}
    ARMS[:], CLOTH[0] = (LETTER, PAPER, LETTER, PAPER), 'red'
    return out


# ---- before it all: the ruin


def broken(c, points, foot, seed, base=3, holes=None, awake=.62, haze_=False):
    """What stands of a wall: `points` [(x, height)] of its torn top, `holes`: a mask one sees through. Grass and moss have its head."""
    yy, xx = grid_of(c)
    one, x0, x1 = Cel(c.w, c.h), points[0][0], points[-1][0]
    top = steps_of(c.w, seed, points)
    m = (xx >= x0) & (xx <= x1) & (yy > foot - top) & (yy <= foot)
    if holes is not None:
        m &= ~holes
    laid(one, m, seed, base, 6, 12, awake, (noise(c.h, c.w, 13, seed + 3, 19) < .3) * -1)
    if holes is not None:
        ring = grow(grow(holes)) & m
        one.fill(ring, 'stone', np.where(move(holes, 2, 0) | move(holes, 0, 2), base, base + 2)); one.fill(grow(holes) & m, 'stone', 1)
    lip = m & (yy <= foot - top + 3)
    one.fill(lip, 'stone', np.where(yy <= foot - top + 2, 5, 4)); one.shade(m & (yy == foot - top + 4), -1)
    side = m & ~move(m, -1, 0) & ~lip
    one.shade(side | move(side, -1, 0) & m & ~lip, -1)
    damp = m & (yy > foot - 26) & (noise(c.h, c.w, 9, seed + 4, 6) + (yy - foot) / 90 > .52)
    one.fill(damp, 'moss', np.clip(one.c % 8, 1, 3))
    green = m & (yy <= foot - top + 2 + 4 * noise(c.h, c.w, 4, seed + 5, 30)) & (noise(1, c.w, 9, seed + 6)[0][None, :] > .46)
    one.fill(green, 'moss', np.where(yy <= foot - top + 2, 4, 3))
    if haze_:
        haze(one)
    lay(c, one, None if haze_ else INK)
    g = rng(seed + 7)
    for x in range(x0 + 3, x1 - 3, 5):                        # grass along its head
        if top[x] > 8 and g.random() < .4:
            for i in range(-2, 3):
                for j in range(int(g.integers(2, 6)) - abs(i) // 2):
                    c.dot(x + i + (j > 2) * (1 if i > 0 else -1 if i < 0 else 0), foot - top[x] - j, C('grass', 1 + (j > 0) + (j > 2)))
    return top


def ivy_on(c, x, foot, tall, seed, wide=6.5):
    """Up a wall from its root, thick below, then where it likes."""
    leafy(c, [(x + 4 * np.sin(k / 1.7 + seed), foot - 3 - k * 8, wide * (1 - .6 * k * 8 / tall), 26 * (1 - .5 * k * 8 / tall)) for k in range(max(2, tall // 8))], seed, (1, 2, 3))
    leafy(c, [(x + 4 * np.sin(k / 1.7 + seed) - 1, foot - 5 - k * 8, wide * .6 * (1 - .6 * k * 8 / tall), 7) for k in range(max(2, tall // 8))], seed + 1, (4, 4, 5))


def fallen(c, x0, y0, x1, y1, seed, wide=6):
    """A beam of the great roof, where it came down: grey, split along its grain, a tenon still at its end."""
    one, n = Cel(c.w, c.h), max(abs(x1 - x0), abs(y1 - y0))
    for k in range(n + 1):
        x, y = round(x0 + (x1 - x0) * k / n), round(y0 + (y1 - y0) * k / n)
        for i in range(wide):
            t = (4, 3, 3, 2, 2, 1, 1)[i * 7 // wide] - ((k * 5 + i * 11 + seed) % 23 < 3)
            one.dot(x, y + i, C('drift', t))
    for k in range(8, n - 6, 21):
        x, y = round(x0 + (x1 - x0) * k / n), round(y0 + (y1 - y0) * k / n) + wide // 2
        one.dot(x, y, C('drift', 0)); one.dot(x + 1, y, C('drift', 0))
    lay(c, one, INK, (4, 5))


def tumbled(c, x, y, wide, high, seed):
    """Dressed blocks where they rolled, the big ones below: `y` the row they lie on."""
    g, one = rng(seed), Cel(c.w, c.h)
    for r in range(high - 1, -1, -1):
        a = x + r * 5 + int(g.integers(0, 3))
        while a < x + wide - r * 6:
            w, h, t = int(g.integers(8, 14)) - r, int(g.integers(6, 9)) - r, 3 + int(g.choice([0, 0, 1, -1]))
            b, lean = y - r * 6 - int(g.integers(0, 2)), int(g.integers(-1, 2))
            for j in range(h):
                i0, i1 = a + lean * (j > h // 2) + (j == 0), a + w - 1 + lean * (j > h // 2) - (j in (0, h - 1))
                one.rect(i0, b - h + 1 + j, i1, b - h + 1 + j, C('stone', t + (2 if j < 2 else 0) - (j == h - 1))); one.dot(i1, b - h + 1 + j, C('stone', t - 1))
            one.rect(a - 1, b - h + 1, a - 1, b, INK)
            if g.random() < .5:
                one.rect(a + 2, b - h + 1, a + 2 + w // 3, b - h + 2, C('moss', 3))
            a += w + 1
    one.outline()
    lay(c, one, None, (3, 2))


FOXGLOVE = ['..a..', '..a..', '.ab..', '.bab.', '.ab..', 'abab.', '.bab.', 'ababb', '.gab.', '..g..', '.gg..', 'g.gg.', '.ggg.', '..g..']
GOAT = ['.........h.....', '..........hh...', '..........www..', '.........wwkww.', 'w.......wwwwbb.', 'wwwwwwwwwww.b..', '.wwwwwwwwww....', '.wwwwwwwwwb....', '.bwwwwwwwbb....', '.bb.....bb.....', '.w.w...w.w.....', '.w.w...w.w.....', '.b.b...b.b.....']


def castle_ruin():
    """The kings' castle, a long time after. One tower stands; the hall has kept its gable and the ring of its great window; the rest
    is birches. Nobody comes but the goat."""
    c, p = plot(37, 12, 106)
    yy, xx = grid_of(c)
    Y = p.y
    up = lambda h: Y - h
    trees_ = birches()
    grown = lambda name, x, y: c.put(trees_[name], x - trees_[name].foot[0], y - trees_[name].foot[1])
    # behind: what the woods have taken back, and the far walls
    broken(c, [(98, 58), (112, 82), (124, 86), (132, 70), (146, 44), (150, 0)], up(8), 201, 3, box_of(c, 112, up(74), 122, up(48)) | (np.hypot(xx - 117, yy - up(74)) <= 5.4), haze_=True)
    broken(c, [(448, 40), (470, 66), (486, 74), (500, 58), (520, 30), (524, 0)], up(8), 202, 3, haze_=True)
    for name, x, h in (('birch_2', 172, 52), ('birch_1', 212, 40), ('birch_1', 382, 46), ('birch_2', 506, 44), ('birch_1', 352, 92)):
        grown(name, x, up(h))
    # the hall's gable: its great window is a ring of stone now, full of sky
    rose_, cy = np.hypot(xx - AXIS, yy - up(134)), up(134)
    doors = np.zeros((c.h, c.w), bool)
    for x, w, h in ((AXIS - 24, 9, 22), (AXIS, 14, 26), (AXIS + 24, 9, 22)):
        doors |= (np.abs(xx - x) <= w / 2) & (yy <= up(78)) & (yy >= up(78 + h - w // 2)) | (np.hypot(xx - x, yy - up(78 + h - w // 2)) <= w / 2)
    torn = broken(c, [(258, 112), (266, 124), (280, 142), (296, 160), (308, 166), (320, 160), (330, 150), (338, 134), (346, 120), (354, 96), (360, 84)], up(6), 203, 4, (rose_ <= 18.4) | doors, .4)
    lee, a = xx + yy - AXIS - cy, (np.degrees(np.arctan2(yy - cy, xx - AXIS)) + 360) % 360
    ring = (rose_ > 18.4) & (rose_ <= 23.4) & c.a
    c.fill(ring, 'stone', np.select([rose_ < 19.6, rose_ < 22.2], [1, np.where(lee < -6, 5, 4)], 2))
    side = (cy - yy) * .62 + (xx - AXIS) * .78                # of the wheel the frosts have left a corner, low on the left, its lights open
    wheel = (rose_ <= 19) & (side < -4.5 + 4.5 * np.sin(rose_ * .9 + a / 17)) | (rose_ <= 19) & (rose_ > 15.6) & (np.abs((a + 15) % 30 - 15) < 5.5) & np.isin((a + 15) // 30 % 12, [0, 1, 3, 8, 9, 11])
    for k in range(12):
        x, y = AXIS + 13.6 * np.cos(np.radians(k * 30 + 15)), cy + 13.6 * np.sin(np.radians(k * 30 + 15))
        near = np.hypot(xx - x, yy - y)
        wheel &= near > 3.3
        if k in (4, 6):                                       # and two still hold their glass
            c.fill(near <= 3.3, ('red', 'blue')[k == 6], 1); c.fill(np.hypot(xx - x + .8, yy - y + .8) < 1.8, ('red', 'blue')[k == 6], 2)
    wheel &= rose_ > 6
    c.fill(wheel, 'stone', np.where(lee < -14, 3, 4)); c.fill(wheel & ~move(wheel, -1, 0) & ~move(wheel, 0, -1), 'stone', 2)
    # the chapel's arch, alone
    ax, half, spring, crown_ = 424, 20, up(64), up(106)
    pointed = lambda i: (np.abs(xx - ax) <= half + i) & (yy >= spring) | (yy < spring) & (np.hypot(xx - ax - half * .55, (yy - spring) * .92) <= half * 1.55 + i) & (np.hypot(xx - ax + half * .55, (yy - spring) * .92) <= half * 1.55 + i)
    broken(c, [(448, 84), (456, 74), (463, 56), (470, 44), (478, 28)], up(6), 215, 3)
    one = Cel(c.w, c.h)
    m = pointed(9) & ~pointed(0) & (yy <= up(6))
    laid(one, m, 205, 4, 7, 9, .7, np.where((np.abs(xx - ax) > half + 5) & (xx > ax) | (xx < ax) & (np.abs(xx - ax) < half + 3), -1, 0))
    one.fill(m & ~move(m, 0, 1) | m & ~move(m, 1, 0), 'stone', 5)
    for x in (ax - half - 11, ax + half - 1):
        one.rect(x, spring, x + 12, spring + 1, C('stone', 5)); one.rect(x, spring + 2, x + 12, spring + 3, C('stone', 3)); one.rect(x, spring + 4, x + 12, spring + 4, C('stone', 1))
    lay(c, one, INK)
    ivy_on(c, ax + half + 4, up(8), 92, 206, 7)
    leafy(c, [(ax + half - 4 - k * 5, spring - 26 - k * 5 + k * k * .4, 4.6 - k * .4, 15) for k in range(6)], 207, (2, 3, 4))
    # the great roof's beams, where they fell
    fallen(c, 150, up(56), 192, up(66), 3, 6); fallen(c, 128, up(94), 206, up(20), 1, 7); fallen(c, 356, up(70), 410, up(10), 2, 6)
    # the near walls
    broken(c, [(82, 50), (100, 54), (118, 44), (134, 26), (150, 14), (166, 20), (182, 40), (200, 56), (222, 60), (250, 64)], up(4), 208)
    broken(c, [(366, 50), (382, 40), (398, 22), (414, 12), (436, 9), (462, 14), (484, 32), (504, 38), (524, 48), (546, 52)], up(4), 209)
    # the gate: its arch holds, its doors are shut on nothing
    one = Cel(c.w, c.h)
    top = steps_of(c.w, 210, [(276, 88), (290, 84), (306, 80), (322, 76), (340, 70)])
    m = (xx >= 276) & (xx <= 340) & (yy > Y - top)
    laid(one, m, 210, 4, 7, 14, .6)
    one.fill(m & (yy <= Y - top + 2), 'stone', 5); one.shade(m & (yy == Y - top + 3), -1)
    hole = voussoirs(one, AXIS - .5, 20.5, up(60), up(40), up(8), 5, 113)
    leaves(one, hole, AXIS, 114, 0, 'drift'); one.shade(hole & (yy < up(44)), -1); one.shade(hole, -1)
    one.c = np.where(hole & (np.abs(xx - AXIS + 1) < 1), C('drift', 0), one.c)
    for h in (50, 34, 17):
        for x0, x1, left in ((AXIS - 20, AXIS - 5, True), (AXIS + 4, AXIS + 19, False)):
            strap(one, x0, x1, up(h), left)
            rusty = box_of(one, x0, up(h) - 1, x1 + 1, up(h) + 2) & (one.c // 8 == RAMP['stone'])
            one.fill(rusty, 'rust', np.clip(one.c % 8, 1, 3))
    for (a0, b0), (a1, b1) in (((290, up(44)), (326, up(34))), ((290, up(20)), (326, up(27)))):  # and two boards say so again
        beam(one, a0, b0, a1, b1, 5); one.dot(a0 + 2, b0 + 2, INK); one.dot(a1 - 2, b1 + 2, INK)
    lay(c, one, INK)
    for k in range(3):
        a0, b0, r0 = AXIS - 27 - 5 * k, AXIS + 26 + 5 * k, up(8 - 3 * k)
        c.rect(a0, r0, b0, r0 + 2, C('stone', 4)); c.rect(a0, r0, b0, r0, C('stone', 5)); c.rect(a0, r0 + 2, b0, r0 + 2, C('stone', 1))
        c.rect(AXIS + 9 * k - 18, r0, AXIS + 9 * k - 15, r0 + 2, C('stone', 2)); c.rect(AXIS + 14 - 13 * k, r0, AXIS + 15 - 13 * k, r0 + 1, C('stone', 1))
    for cx, hw, pts, seed in ((261, 18, [(243, 92), (252, 104), (262, 100), (270, 88), (279, 74)], 211), (355, 19, [(336, 56), (346, 62), (356, 50), (366, 40), (374, 34)], 212),
                              (564, 24, [(540, 88), (550, 96), (560, 84), (572, 58), (588, 46)], 213), (588, 14, [(574, 30), (584, 36), (594, 24), (602, 16)], 214)):
        if hw == 24:
            grown('birch_2', 572, up(48))
        one, u = Cel(c.w, c.h), np.clip((xx - cx) / (hw + .5), -1, 1)
        top = steps_of(c.w, seed, pts)
        m = (np.abs(xx - cx) <= hw) & (yy > Y - top) & (yy <= Y - 2 + 2 * np.sqrt(1 - u ** 2) + .3)
        laid(one, m, seed, 4 - (hw == 24), 7, 11, .62, turning(one, cx, hw, seed), np.arcsin(u) * hw)
        one.fill(m & (yy <= Y - top + 2), 'stone', np.where(u < .3, 5, 4)); one.shade(m & (yy == Y - top + 3), -1)
        green = m & (yy <= Y - top + 2 + 5 * noise(c.h, c.w, 4, seed + 5, 30)) & (noise(1, c.w, 7, seed + 6)[0][None, :] > .5)
        one.fill(green, 'moss', np.where(yy <= Y - top + 2, 4, 3))
        damp = m & (yy > Y - 30) & (noise(c.h, c.w, 8, seed + 4, 6) + (yy - Y) / 90 > .5)
        one.fill(damp, 'moss', np.clip(one.c % 8, 1, 3))
        lay(c, one, INK, (8, 4))
    birch(c, 68, Y - 126, 40, 142)
    old_tower(c, 49, Y, 141, False)
    # what fell, and what grew
    for x, wide, high, seed in ((128, 30, 3, 221), (156, 24, 2, 222), (404, 34, 3, 223), (440, 22, 2, 224), (380, 16, 2, 225), (470, 18, 2, 226)):
        tumbled(c, x, Y - 1, wide, high, seed)
    ivy_on(c, 246, up(2), 84, 231, 7); ivy_on(c, 338, up(2), 58, 232, 6); ivy_on(c, 548, up(2), 62, 233, 7); ivy_on(c, 206, up(2), 44, 234)
    leafy(c, [(330 - k * 5, up(66 - k * 1.5 + 3 * np.sin(k)), 4.4 - k * .4, 15) for k in range(7)], 235, (2, 3, 4))
    for x, wide, tall, seed in ((222, 26, 20, 153), (374, 18, 15, 154), (96, 22, 15, 155), (524, 24, 17, 156)):
        bush(c, x, up(1), wide, tall, seed)
    for x, h in ((182, 1), (190, 0), (394, 1), (492, 0), (501, 2)):
        standing(c, Cel.map, x, up(h) - 14, FOXGLOVE, {'a': C('petal', 2), 'b': C('petal', 1), 'g': C('leaf', 3)})
    for x in (299, 333):
        standing(c, Cel.map, x, up(6) - torn[x + 4] - len(JACKDAW) + 1, JACKDAW, {'n': C('lilac', 0), 'N': C('ink', 1), 'k': INK})
    standing(c, Cel.map, 224, up(63) - 12, GOAT, {'w': C('plaster', 4), 'b': C('plaster', 2), 'h': C('stone', 3), 'k': C('stone', 1)})
    g = rng(236)
    for _ in range(60):                                       # glow-worms: it is not quite dark there at night. Over 34 px: lower, HouseArt takes each for a window and lights the ground
        x, h = int(g.integers(84, 596)), int(g.integers(38, 110))
        if (box_of(c, x, up(h), x + 1, up(h) + 1) & (c.c // 8 == RAMP['leaf'])).sum() == 4:
            c.glow[up(h):up(h) + 2, x:x + 2] = C('leaf', 6)
    c.c[Y + 1:] = c.c[:2] = c.c[:, :2] = c.c[:, -2:] = -1
    c.c = np.where(grow(c.a & (c.c != INK)) & ~c.a, INK, c.c)
    rooted(c, Y, 143, [290, 0, 326, 0], wild=.6, tall=7)
    return c, p.facts([AXIS - 9, up(36), AXIS + 8, up(9)])


# ---- between the two: the works


def rising(c, draw, steps, foot, cast=(6, 3)):
    """A wall on its way up: what `draw(cel)` paints of it whole, stopped where the masons are. `steps` [(x, height)]: each from its x on; a
    bed of fresh lime lies along its head."""
    one, (yy, xx) = Cel(c.w, c.h), grid_of(c)
    draw(one)
    top = np.zeros(c.w, int)
    for x, h in steps:
        top[x:] = h
    one.c = np.where(yy > foot - top, one.c, -1); one.glow = np.where(one.a, one.glow, -1)
    head = one.a & (yy <= foot - top + 1)
    one.fill(head, 'plaster', 5); one.fill(one.a & (yy == foot - top + 2), 'stone', 5); one.shade(one.a & (yy == foot - top + 3), -1)
    lay(c, one, INK, cast)


def scaffold(c, x0, x1, foot, lifts, seed, step=22, over=12):
    """Poles, ledgers lashed to them with rope, a deck of planks on each of `lifts` (rows, from the top)."""
    one, g, xs = Cel(c.w, c.h), rng(seed), list(range(x0, x1 + 1, step))
    for k, (y0, y1) in enumerate(zip(lifts, lifts[1:] + [foot])):
        for i, (a, b) in enumerate(zip(xs, xs[1:])):
            if (i + k) % 2 == 0:
                pale(one, a + 1, y1 - 1, b, y0 + 5, 2, True)
    for x in xs:
        pale(one, x, min(lifts) - over + int(g.integers(-5, 6)), x, foot, 3)
    for y in lifts:
        one.rect(x0 - 6, y, x1 + 8, y, C('pale', 5)); one.rect(x0 - 6, y + 1, x1 + 8, y + 1, C('pale', 3)); one.rect(x0 - 6, y + 2, x1 + 8, y + 2, C('pale', 1))
        for x in range(x0 + 9, x1 + 4, 19):
            one.rect(x, y, x, y + 1, C('pale', 1))
        for x in xs:
            one.rect(x - 1, y + 3, x + 3, y + 5, C('blackstraw', 2)); one.rect(x - 1, y + 3, x + 2, y + 3, C('blackstraw', 4))
    lay(c, one, None, (5, 4))


def crane(c, x, y, low):
    """The treadmill crane: two walk in the wheel, singing, and a stone goes up. `y`: the row it stands on; `low`: where the stone hangs."""
    one, (yy, xx) = Cel(c.w, c.h), grid_of(c)
    tip = (x + 64, y - 80)
    pale(one, x + 7, y - 4, x + 19, y - 28, 3, True); pale(one, x + 33, y - 4, x + 22, y - 28, 3, True)
    pale(one, x + 19, y - 56, x + 19, y - 3, 4)
    pale(one, x + 8, y - 24, *tip, 4)
    pale(one, x - 22, y - 4, x + 36, y - 4, 4)
    rope(one, slack(x + 21, y - 57, tip[0] - 2, tip[1], 1), 1)
    wx, wy, r = x - 4, y - 22, 17
    d, lee = np.hypot(xx - wx, yy - wy), xx + yy - wx - wy
    turn = np.degrees(np.arctan2(yy - wy, xx - wx)) + 360
    for k in range(4):
        across = np.abs((xx - wx) * np.sin(np.radians(k * 45 + 12)) - (yy - wy) * np.cos(np.radians(k * 45 + 12)))
        one.fill((d < r - 2) & (across < 1.1), 'pale', np.where(lee < 0, 3, 2))
    one.fill((d < r - 2) & (d > r - 5) & (turn % 18 < 6), 'pale', 1)
    one.fill((d <= r) & (d > r - 3), 'pale', np.where(lee < -4, 5, np.where(lee < 10, 4, 3))); one.fill((d <= r - 2.2) & (d > r - 3.2), 'pale', 1)
    one.fill(d <= 3.4, 'pale', np.where(lee < 0, 5, 3)); one.fill(d <= 1.2, 'ink', 0)
    rope(one, slack(wx, wy - 4, x + 20, y - 55, 0), 1); rope(one, slack(tip[0] + 2, tip[1] + 3, tip[0] + 2, low - 9, 0), 1)
    one.rect(tip[0], tip[1] - 1, tip[0] + 4, tip[1] + 3, C('stone', 3)); one.rect(tip[0], tip[1] - 1, tip[0] + 3, tip[1] - 1, C('stone', 5)); one.dot(tip[0] + 2, tip[1] + 1, INK)
    sx = tip[0] + 2
    for way in (-1, 1):
        for p in slack(sx, low - 9, sx + 7 * way, low, 0):
            one.dot(*p, C('blackstraw', 4))
    one.rect(sx - 9, low, sx + 9, low + 10, C('stone', 4)); one.rect(sx - 9, low, sx + 9, low + 1, C('stone', 5)); one.rect(sx + 7, low, sx + 9, low + 10, C('stone', 3)); one.rect(sx - 9, low + 10, sx + 9, low + 10, C('stone', 2))
    lay(c, one, None, (5, 4))


def ashlar_stack(c, x, y, rows, seed):
    """Dressed blocks, numbered and waiting, straw between them."""
    one, g = Cel(c.w, c.h), rng(seed)
    for r, n in enumerate(rows):
        for i in range(n):
            a, b, t = x + r * 6 + i * 13 + int(g.integers(0, 2)), y - r * 9, 4 + int(g.choice([0, 0, -1]))
            one.rect(a, b - 7, a + 11, b, C('stone', t)); one.rect(a, b - 7, a + 11, b - 6, C('stone', 5)); one.rect(a + 10, b - 6, a + 11, b, C('stone', t - 1)); one.rect(a, b, a + 11, b, C('stone', t - 2))
            one.rect(a + 12, b - 7, a + 12, b, INK)
        one.rect(x + r * 6 + 1, y - r * 9 - 8, x + r * 6 + n * 13 - 3, y - r * 9 - 8, C('straw', 3))
    one.outline(); lay(c, one, None, (4, 2))


def sail(c, x0, x1, y0, y1):
    """Sailcloth over what must stay dry, paler than the oiled cloths of the village."""
    one = Cel(c.w, c.h)
    tarp(one, x0, x1, y0, y1, 'canvas', 15)
    one.shade(one.c // 8 == RAMP['canvas'], 1)
    lay(c, one, None, (4, 4))


def lodge(c, x0, x1, foot):
    """Where the masons cut out of the rain: an oiled sail on four poles, a lantern under it, and on the bench the keystone, its crown half out
    of the stone."""
    one, (yy, xx) = Cel(c.w, c.h), grid_of(c)
    cx = (x0 + x1) // 2
    under = box_of(c, x0 + 1, foot - 32, x1 + 3, foot)
    c.shade(under, -1); c.shade(under & (yy < foot - 22), -1)
    warm = np.hypot(xx - cx - 12, (yy - foot + 20) * 1.15)
    c.glow = np.where(under & c.a & (c.c != INK), np.select([warm < 8, warm < 15, warm < 21], [C('amber', 3), C('amber', 2), C('amber', 1)], -1), c.glow)
    for x in (x0 + 2, x1 - 1):
        pale(one, x, foot - 34, x, foot, 3)
    sail(one, x0, x1, foot - 46, foot - 33)
    one.rect(x0 - 1, foot - 48, x1 + 2, foot - 47, C('pale', 4)); one.rect(x0 - 1, foot - 46, x1 + 2, foot - 46, C('pale', 1))
    beam(one, cx - 20, foot - 10, cx + 9, foot - 10, 3)
    for x in (cx - 17, cx + 4):
        beam(one, x, foot - 7, x, foot, 2)
    one.rect(cx - 15, foot - 24, cx + 3, foot - 11, C('stone', 4)); one.rect(cx - 15, foot - 24, cx + 3, foot - 23, C('stone', 5)); one.rect(cx + 1, foot - 24, cx + 3, foot - 11, C('stone', 3)); one.rect(cx - 15, foot - 11, cx + 3, foot - 11, C('stone', 2))
    one.map(cx - 12, foot - 20, CROWN, {k: C('stone', (5, 2, 1)[i % 3]) for i, k in enumerate(GOLD)})
    one.map(cx + 12, foot - 30, ['..i..', '.iIi.', '.yyy.', '.yYy.', '.yyy.', '.iii.'], {'i': C('stone', 1), 'I': C('stone', 4), 'y': (C('flame', 3), C('flame', 3)), 'Y': (C('plaster', 5), C('flame', 4))})
    lay(c, one, INK, (5, 3))
    return [cx + 14, foot - 27]


def leaning(c, x, foot):
    """The courier's red door, come up the hill on a cart, waiting for its gate."""
    one, (yy, xx) = Cel(c.w, c.h), grid_of(c)
    a, top, r = xx - x - np.round((foot - yy) * .16), foot - 19, 9
    m = (np.abs(a) < r) & (yy >= top) & (yy <= foot) | (np.hypot(a, yy - top) < r) & (yy < top)
    one.fill(m, 'madder', np.where((a + 40) % 4 == 0, 1, np.where(a < 0, 3, 2)))
    one.fill(m & ~move(m, 1, 0) & ~move(m, 0, 1), 'madder', 4)
    for k in (top + 2, foot - 5):
        one.fill(m & (yy >= k) & (yy <= k + 1) & (a < 5), 'stone', np.where(yy == k, 3, 1))
    one.fill(m & (np.abs(a - 5) < 1) & (np.abs(yy - foot + 11) < 1), 'amber', 4)
    one.outline(); lay(c, one, None, (5, 2))


def raised_castle():
    """The village gives the king its winters: the old tower minds the works, the hall has its frame, the courier's chimney smokes already,
    and the great window waits on the ground for a day without wind."""
    c, p = plot(37, 12, 106)
    yy, xx = grid_of(c)
    Y, sway = p.y, []
    up = lambda h: Y - h
    trees_ = birches()
    for name, x, h in (('birch_1', 212, 104), ('birch_2', 530, 44)):
        c.put(trees_[name], x - trees_[name].foot[0], up(h) - trees_[name].foot[1])
    # the keep, as far as it has got, its crane, and the stair that keeps ahead of it
    def keep(one):
        laid(one, box_of(one, 246, up(214), 340, up(50)), 61, 4, 7, 14, .5, np.select([xx < 249, xx > 326], [1, -1], 0))
        for x in (262, 284, 306, 326):
            window(one, x - 4, up(142), LANCET, False, DRESSED)
        one.fill((one.c // 8 == RAMP['blue']), 'ink', 0)
        one.rect(246, up(122), 340, up(122), C('stone', 5)); one.rect(246, up(121), 340, up(121), C('stone', 2))
    rising(c, keep, [(246, 157), (301, 150), (315, 136), (329, 129), (341, 0)], Y)
    rising(c, lambda one: drum(one, 349, 13, up(238), up(50), 66, 4, 6, .4), [(336, 176), (346, 170), (357, 164), (364, 0)], Y)
    scaffold(c, 334, 366, up(96), [up(160), up(128)], 301, 16)
    scaffold(c, 254, 320, up(96), [up(126)], 302, 22, 8)
    crane(c, 268, up(157), up(204))
    sway.append(pennon(c, 367, up(190), up(172)))
    # the hall: its oak is up, its lime half on, the first tiles
    one = Cel(c.w, c.h)
    wall(one, 92, up(84), 128, up(50), 71, 8)
    window(one, 104, up(80), CASEMENT, True, frame('timber', 0, 'red'))
    for x in range(88, 254, 12):
        pale(one, x, up(153), x, up(104), 3, x % 24 < 12)
    pale(one, 86, up(130), 254, up(130), 3)
    done, part = Cel(c.w, c.h), np.zeros(c.w, int)
    slope(done, 84, 256, up(154), up(106), 73, sag=2, sun=.1)
    for x, h in ((166, 122), (176, 130), (190, 126), (202, 118), (214, 112), (222, 0)):
        part[x:] = h
    on = done.a & (yy > up(0) - part)
    one.c = np.where(on, done.c, one.c)
    for x in (90, 126, 150, 176, 200, 224, 247):
        pale(one, x, up(106), x, up(52), 4)
    pale(one, 86, up(86), 252, up(86), 3); pale(one, 84, up(107), 256, up(107), 4)
    for x, way in ((94, 1), (146, -1), (180, 1), (220, -1), (228, 1), (243, -1)):
        pale(one, x, up(92), x + 10 * way, up(103), 3)
    for way in (-1, 1):                                       # the manor's gable: its rafters, collar and king post
        pale(one, 127, up(156), 127 + 32 * way, up(106), 4)
    pale(one, 112, up(128), 143, up(128), 3); pale(one, 126, up(152), 126, up(108), 4)
    pale(one, 82, up(157), 258, up(157), 4)
    for x in (90, 126, 150, 176, 200, 224, 247):
        one.dot(x + 1, up(104), C('pale', 1)); one.dot(x + 2, up(84), C('pale', 1))
    lay(c, one, None, (5, 5))
    sail(c, 224, 254, up(159), up(120))
    sway.append([222, up(159), 36, 46])
    one = Cel(c.w, c.h)
    smoke = chimney(one, 157, up(196), up(52), 256, 15); lay(c, one, None)
    standing(c, Cel.map, 196, up(157) - 17, BOUGH, GREEN); sway.append([196, up(157) - 17, 11, 15])
    # the chapel: the glazier could not wait, and has done one
    def nave(one):
        laid(one, box_of(one, 368, up(112), 482, up(40)), 81, 4, 6, 13, .4)
        for k, x in enumerate((386, 408, 430, 452)):
            glass = Cel(c.w, c.h)
            stained(glass, x - 6, up(104), 34, ('red', 'blue'), k == 1)
            if k != 1:
                glass.c = np.where(glass.a & (glass.c // 8 != RAMP['stone']), INK, glass.c)
            one.put(glass, 0, 0)
        for x in (374, 396, 418, 440, 463):
            one.rect(x, up(108), x + 4, up(40), C('stone', 4)); one.rect(x, up(108), x + 1, up(40), C('stone', 5)); one.rect(x + 4, up(106), x + 4, up(40), C('stone', 2))
            one.shade(box_of(one, x + 5, up(106), x + 7, up(40)), -1)
    one = Cel(c.w, c.h)
    for x in range(370, 446, 12):
        pale(one, x, up(150), x, up(106), 3, x % 24 < 12)
    pale(one, 366, up(130), 446, up(130), 3); pale(one, 364, up(153), 450, up(153), 4)
    lay(c, one, None, (5, 5))
    rising(c, nave, [(368, 111), (441, 104), (455, 97), (469, 76), (483, 0)], Y)
    c.rect(366, up(112), 442, up(112), C('pale', 5)); c.rect(366, up(111), 442, up(110), C('pale', 3)); c.rect(366, up(109), 442, up(109), C('pale', 1))
    def square(one):
        laid(one, box_of(one, 476, up(130), 512, up(30)), 90, 3, 6, 12, .5, np.select([xx < 479, xx > 503], [1, -1], 0))
        quoins(one, 476, up(118), up(30)); quoins(one, 512, up(118), up(30), True)
    rising(c, square, [(476, 90), (494, 83), (513, 0)], Y)
    # the curtains, the gate on its wooden centring, the two towers
    def left_(one):
        curtain(one, 80, 250, up(58), up(8), 101)
        for x in (96, 206, 226):
            slot(one, x, up(45), False)
    rising(c, left_, [(80, 66), (163, 58), (251, 0)], up(4), None)
    rising(c, lambda one: curtain(one, 366, 560, up(70), up(4), 102), [(366, 64), (384, 57), (398, 50), (456, 43), (484, 36), (520, 43), (561, 0)], Y - 2, None)
    def front(one):
        laid(one, box_of(one, 276, up(130), 340, up(0)), 112, 4, 7, 14, .4)
        hole = voussoirs(one, AXIS - .5, 20.5, up(60), up(40), up(8), 5, 113)
        one.fill(hole, 'ink', 0)
        d = np.hypot(xx - AXIS + .5, yy - up(40))
        one.fill(hole & (d > 16.5) & (yy < up(38)), 'pale', np.where(xx < AXIS, 4, 3)); one.fill(hole & (d > 16.5) & (d < 17.6) & (yy < up(38)), 'pale', 1)
        for way in (-1, 0, 1):
            pale(one, AXIS - 1 + 3 * way, up(38), AXIS - 1 + 12 * way, up(52 if way else 56), 2)
        pale(one, AXIS - 21, up(38), AXIS + 19, up(38), 4)
        for x in (AXIS - 19, AXIS + 15):
            pale(one, x, up(34), x, up(9), 3)
        for k, h in enumerate((28, 18)):                      # and no way through
            pale(one, AXIS - 20, up(h + k), AXIS + 19, up(h - 1 + 2 * k), 3)
        for x in (287, 324):
            one.rect(x, up(92), x + 5, up(80), C('ink', 0)); one.rect(x - 1, up(93), x + 6, up(93), C('stone', 5)); one.rect(x - 1, up(79), x + 6, up(79), C('stone', 5))
    rising(c, front, [(276, 101), (291, 108), (319, 101), (333, 94), (341, 0)], Y)
    for k in range(3):
        a, b, r0 = AXIS - 27 - 5 * k, AXIS + 26 + 5 * k, up(8 - 3 * k)
        c.rect(a, r0, b, r0 + 2, C('stone', 4)); c.rect(a, r0, b, r0, C('stone', 5)); c.rect(a, r0 + 2, b, r0 + 2, C('stone', 2))
    rising(c, lambda one: drum(one, 261, 18, up(126), Y, 115, 4, 7), [(243, 87), (254, 94), (268, 80), (280, 0)], Y, (8, 4))
    rising(c, lambda one: drum(one, 355, 19, up(108), Y, 116, 3, 7), [(336, 59), (348, 66), (362, 52), (375, 0)], Y, (8, 4))
    scaffold(c, 238, 282, Y, [up(72), up(38)], 303, 22, 20)
    rising(c, lambda one: drum(one, 588, 14, up(78), Y, 124, 4, 6), [(574, 36), (590, 30), (603, 0)], Y)
    rising(c, lambda one: drum(one, 564, 24, up(156), Y, 121, 3, 7), [(540, 94), (556, 101), (572, 87), (589, 0)], Y, (8, 4))
    scaffold(c, 534, 594, Y, [up(80), up(52), up(24)], 304, 20, 26)
    ladder(c, 543, up(52), up(90), .12, 9); ladder(c, 572, up(1), up(60), .1, 9)
    birch(c, 68, Y - 126, 40, 142)
    old_tower(c, 49, Y, 141)
    # the yard before it
    glows = [lodge(c, 100, 162, up(1))]
    ashlar_stack(c, 170, up(2), (3, 2, 1), 305); ashlar_stack(c, 474, up(1), (2, 1), 306)
    leaning(c, 224, up(2)); standing(c, boots, 236, Y - 1)
    one = Cel(c.w, c.h)                                       # the rose, on its trestle
    rose(one, 416, up(28)); one.glow[:] = -1
    one.outline(); lay(c, one, None, (7, 3))
    one = Cel(c.w, c.h)
    pale(one, 396, up(6), 436, up(6), 4); pale(one, 400, up(4), 396, up(0), 3); pale(one, 430, up(4), 434, up(0), 3); pale(one, 444, up(1), 434, up(34), 3)
    lay(c, one, INK, (4, 2))
    standing(c, sawn, 500, up(1), 36, 5)
    standing(c, Cel.map, 372, up(8), HORSE, WOOD); standing(c, Cel.map, 377, up(17), PAIL, {**WATER, 'w': C('plaster', 5)})
    lamp = lantern(c, 280, up(46)); other = lantern(c, 336, up(46), left=True)
    c.c[Y + 1:] = c.c[:2] = c.c[:, :2] = c.c[:, -2:] = -1
    c.c = np.where(grow(c.a & (c.c != INK)) & ~c.a, INK, c.c)
    rooted(c, Y, 143, [290, 0, 326, 0])
    return c, p.facts([AXIS - 9, up(36), AXIS + 8, up(9)], [smoke], lamp, sway=sway, lamps=[other] + glows)


CASTLES = [castle_great, castle_ruin, raised_castle, castle_crowned]


if __name__ == '__main__':
    pack('houses_castle', {f.__name__: f() for f in CASTLES})
    pack('castle_flags', castle_flags())
