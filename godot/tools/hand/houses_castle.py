"""The castle on its hill, on 37 x 12 cells: the ruin it was, the works, and the king's own: `python houses_castle.py` draws and
packs them all as `houses_castle`. The village built it in several goes round the old mossy tower, which stands in all three.
Up there with the courier went their red door, a wicket in the great gate now, their stone chimney and their boots."""
from homes import *
from houses_hubs import corbels, crenels, LANCET, DRESSED, SLOT
from houses_hero import heads
from places_walls import cone, planks as leaves, roses, stones, strap, voussoirs

SUNNY.setdefault('slate', 3.1)
AXIS = 308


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


def colours(c, x, y, w, h):
    """The crown's long banner, hung from a rod: red folds, a gold hem, the plain crown. Returns its box, for the wind."""
    c.shade(box_of(c, x + 2, y, x + w + 1, y + h), -1)
    for i in range(w):
        t = (3, 3, 2, 2, 3, 2, 2, 1, 2, 1, 1, 1)[i * 12 // w]
        tail = round(5 * (1 - abs(i - (w - 1) / 2) / (w / 2)))
        c.rect(x + i, y, x + i, y + h - 1 - tail, C('red', t))
        c.rect(x + i, y + h - 3 - tail, x + i, y + h - 2 - tail, C('amber', 4 - (i > w * .3) - (i > w * .7)))
    c.rect(x, y + 3, x + w - 1, y + 3, C('amber', 3)); c.rect(x, y, x + w - 1, y, C('red', 0))
    c.rect(x - 2, y - 1, x + w + 1, y - 1, C('timber', 4)); c.rect(x - 2, y - 2, x + w + 1, y - 2, C('timber', 5))
    c.dot(x - 2, y - 1, C('amber', 4)); c.dot(x + w + 1, y - 1, C('amber', 3))
    c.map(x + w // 2 - 5, y + h // 3 - 2, CROWN, GOLD)
    return [x - 1, y, w + 2, h]


def standard(c, x, y, foot):
    """The king's own, on the highest roof: `y` its pole's top. Returns its box, for the wind."""
    c.rect(x, y, x, foot, C('timber', 4)); c.rect(x + 1, y, x + 1, foot, C('timber', 2)); c.dot(x, y - 1, C('amber', 5)); c.dot(x + 1, y - 1, C('amber', 3))
    for i in range(24):
        dy = round(1.6 * np.sin(i / 4.2))
        t = (3, 3, 3, 2, 2, 2, 1, 1, 2, 2, 3, 3, 3, 2, 2, 1, 1, 1, 2, 2, 2, 3, 2, 1)[i]
        deep = 13 if i < 16 else 13 - (i - 15) if i % 2 else 13 - (i - 14)
        c.rect(x + 2 + i, y + 1 + dy, x + 2 + i, y + dy + deep, C('red', t)); c.dot(x + 2 + i, y + 1 + dy, C('amber', 3)); c.dot(x + 2 + i, y + dy + deep, C('amber', 2))
    c.map(x + 5, y + 4, CROWN, GOLD)
    return [x, y, 28, 17]


def pennon(c, x, y, foot):
    """On a tower's point. Returns its box, for the wind."""
    c.rect(x, y, x, foot, C('timber', 4)); c.rect(x + 1, y, x + 1, foot, C('timber', 2)); c.dot(x, y - 1, C('amber', 4))
    c.map(x + 2, y, ('aaabbbb.......', 'aaaabbbbaa....', 'gaaabbbbaaabb.', 'gaaabbbbaaabb.', 'aaaabbbbaa....', 'aaabbbb.......'), {'a': C('red', 3), 'b': C('red', 2), 'g': C('amber', 3)})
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
    lights = [(r * .79, k * 30 + 15, r * .178, (('red', 1), ('blue', 1))[k % 2], (('red', 2), ('blue', 2))[k % 2]) for k in range(12)]
    lights += [(r * .385, k * 60 + 30, r * .185, (('blue', 1), ('lilac', 1))[k % 2], (('blue', 3), ('lilac', 3))[k % 2]) for k in range(6)]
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


def old_tower(c, cx, y, seed):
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
        slot(one, cx + dx, y - h0, lit)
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
    up = lambda h: Y - h
    yy, xx = grid_of(c)
    one = Cel(c.w, c.h)
    m = box_of(one, cx - 16, up(202), cx + 16, up(70))
    laid(one, m, 51, 4, 6, 12, .34, np.select([xx < cx - 13, xx > cx + 9], [1, -1], 0))
    quoins(one, cx - 16, up(202), up(150)); quoins(one, cx + 16, up(202), up(150), True)
    for h in (166, 204):
        one.rect(cx - 18, up(h), cx + 18, up(h) + 1, C('stone', 5)); one.rect(cx - 18, up(h) + 2, cx + 18, up(h) + 2, C('stone', 3)); one.rect(cx - 16, up(h) + 3, cx + 16, up(h) + 4, C('stone', 2))
    for x in (cx - 9, cx + 1):                                # the bell chamber's two openings
        hole = (np.abs(xx - x - 3.5) <= 4) & (yy <= up(172)) & (yy >= up(192)) | (np.hypot(xx - x - 3.5, yy - up(192)) <= 4)
        one.fill(grow(hole), 'stone', 5); one.fill(hole, 'ink', 0)
    one.map(cx - 7, up(188), ['..ab..', '.aabb.', '.aabb.', 'aaabbc', 'aabbbc', '..bc..'], {'a': C('amber', 4), 'b': C('amber', 3), 'c': C('amber', 1)})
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
    one.shade(spire & (yy > foot - 2), -1)
    one.fill((yy == foot + 1) & (np.abs(xx - cx) < 20), 'ink', 0)
    one.rect(cx, tip - 7, cx, tip + 2, C('amber', 3)); one.map(cx - 4, tip - 11, ['..a......', '.aab...bb', 'aaaabbbb.', '..aabbb..', '....b....'], {'a': C('amber', 4), 'b': C('amber', 2)})  # a cock, that turns with the wind when it feels like it
    lay(c, one)


def the_keep(c, Y):
    """The highest: a square keep under a great roof of slate, a small turret at one shoulder, and its stair in a round tower at the other."""
    up = lambda h: Y - h
    yy, xx = grid_of(c)
    x0, x1 = 246, 340
    one = Cel(c.w, c.h)
    laid(one, box_of(one, x0, up(214), x1, up(60)), 61, 4, 7, 14, .36, np.select([xx < x0 + 3, xx > x1 - 14], [1, -1], 0))
    steep(one, x0 + 1, x1 - 1, up(270), up(214), 30, 62, sun=.15)
    for k, x in enumerate((276, 309)):                        # two dormers in the slope
        for j in range(13):
            w = 1 + j * 8 // 12
            one.rect(x - w, up(248) + j, x, up(248) + j, C('slate', 5 - (j % 4 == 3))); one.rect(x + 1, up(248) + j, x + w, up(248) + j, C('slate', 2 - (j % 4 == 3)))
        one.rect(x - 7, up(235), x + 7, up(221), C('stone', 4)); one.rect(x + 5, up(235), x + 7, up(221), C('stone', 3)); one.rect(x - 9, up(235), x + 9, up(235), C('ink', 0))
        window(one, x - 5, up(233), ATTIC, key=frame('timber', 0, 'red'), lit=k == 0)
        one.dot(x, up(249), C('amber', 4)); one.dot(x, up(250), C('amber', 4)); one.dot(x, up(251), C('amber', 5))
    crenels(one, x0 - 3, x1 + 3, up(214), 4, 8, 6, 7)
    one.rect(x0 - 3, up(213), x1 + 3, up(209), C('stone', 4)); one.rect(x0 - 3, up(213), x1 - 20, up(213), C('stone', 5)); one.rect(x0 - 3, up(209), x1 + 3, up(209), C('stone', 2))
    corbels(one, x0 - 3, x1 + 3, up(208), 4)
    one.shade(box_of(one, x0, up(202), x1, up(199)), -1)
    for k, x in enumerate((262, 284, 306, 326)):
        window(one, x - 4, up(196), LANCET, k != 1, DRESSED)
    for k, x in enumerate((258, 276)):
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
    cone(one, 349, up(291), up(238), 19, 68, 'slate')
    one.rect(349, up(296), 349, up(290), C('amber', 4)); finial(one, 349, up(290))
    lay(c, one)
    sway.append(standard(c, 293, up(293), up(270)))
    return sway


def left_wing(c, Y):
    """The old hall's wing, in the village's own lime and tiles: the courier's chimney was carried up stone by stone, and set there."""
    up = lambda h: Y - h
    yy, xx = grid_of(c)
    one = Cel(c.w, c.h)
    wall(one, 90, up(108), 250, up(50), 71, 8)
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


def walls(c, Y):
    """The two curtains, set back from the towers: a stair climbs one, kitchens look out of the other."""
    up = lambda h: Y - h
    yy, xx = grid_of(c)
    sway, lamps = [], []
    one = Cel(c.w, c.h)
    curtain(one, 80, 250, up(58), up(8), 101)
    for x in (100, 184, 216):
        slot(one, x, up(44), x != 184)
    lay(c, one)
    one = Cel(c.w, c.h)
    curtain(one, 366, 474, up(68), up(8), 102)
    curtain(one, 475, 560, up(50), up(8), 103)
    for x in (394, 424, 454):
        slot(one, x, up(54), x != 424)
    for x in (488, 516):
        window(one, x, up(34), CASEMENT, key=frame('timber', 0, 'red')); shutters(one, x, up(34), 12, 'madder')
    lay(c, one)
    return sway, lamps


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
        slot(one, x - (4 if k else 0), up(98 if k else 112), not k); 
        lay(c, one, INK)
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
    for i in range(w):                                        # red, gold at its edge, the crown on it
        x, t = cx - w // 2 + i, (3, 3, 2, 2, 2, 1, 2, 3, 3, 2, 2, 1, 1, 2, 2)[i % 15]
        low = up(98) + 17 + round(1.4 * np.sin(i / 2.4))
        c.rect(x, up(99), x, low, C('red', t)); c.rect(x, low - 2, x, low - 1, C('amber', 3 + (t > 2))); c.rect(x, up(99), x, up(99), C('red', 4 if i < 20 else 3)); c.glow[up(99):low + 1, x] = -1
    c.map(cx - 6, up(93), CROWN, GOLD)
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


def gardens(c, Y):
    """In the hollow before the curtains: roses, box clipped low, whatever grows on a warm wall."""
    up = lambda h: Y - h
    one = Cel(c.w, c.h)
    g = rng(131)
    for a, b in ((86, 240), (378, 536)):
        for x in range(a, b, 11):
            leafy(one, [(x + int(g.integers(-2, 3)), up(5) - int(g.integers(0, 4)), 5.5, 26)], 132 + x, (1, 2, 3))
        roses(one, [(x, up(7), 4, 16) for x in range(a + 4, b, 13)], [(x + int(g.integers(-4, 5)), up(5 + int(g.integers(0, 9)))) for x in range(a, b, 6)], 133 + a)
    lay(c, one, cast=None)
    leafy(c, [(236 - k * 2.2 + 3 * np.sin(k), up(10 + k * 7), 5.6 - k * .45, 20 - k) for k in range(9)], 134, (2, 3, 4))
    leafy(c, [(468 + 3 * np.sin(k), up(10 + k * 8), 6 - k * .5, 24 - k) for k in range(9)], 135, (2, 3, 4))


def castle_great():
    c, p = plot(37, 12, 106)
    Y = p.y
    sway = far_back(c, Y)
    bell_tower(c, Y)
    sway += the_keep(c, Y)
    smokes = left_wing(c, Y) + chapel(c, Y)
    more, lamps = walls(c, Y)
    door_, lamp, others, flags = gatehouse(c, Y)
    sway += more + flags + ends(c, Y)
    birch(c, 68, Y - 126, 40, 142)
    old_tower(c, 49, Y, 141)
    gardens(c, Y)
    standing(c, boots, 340, Y - 1)
    c.c[Y + 1:] = c.c[:2] = c.c[:, :2] = c.c[:, -2:] = -1
    c.c = np.where(grow(c.a & (c.c != INK)) & ~c.a, INK, c.c)
    rooted(c, Y, 143, door_)
    return c, p.facts(door_, smokes, lamp, sway=sway, lamps=lamps + others)


CASTLES = [castle_great]


if __name__ == '__main__':
    pack('houses_castle', {f.__name__: f() for f in CASTLES})
