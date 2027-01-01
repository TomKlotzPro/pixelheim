"""What closes a place and what opens it: ramparts, towers, gates."""
import masonry as M
from things_shapes import *

LEAF = 'leaf'


# Loose ground: its ramp and its tone, its pebbles' ramp and theirs.
LOOSE = {'shingle': ('sand', 2, 'ash', 4), 'slag': ('soil', 2, 'keep', 2), 'yard': ('soil', 3, 'ash', 3)}


def loose(c, r, stood, soil):
    """Wet sand or trodden earth against a foot, and the stones that lie in it: a little beyond it on both sides, never in a line."""
    ground, t, stone, up = LOOSE[soil]
    at = dict(stood)
    x0, x1 = min(at), max(at)

    def base(x):
        near = min(at, key=lambda q: abs(q - x))
        return at[near] if abs(near - x) < 4 and 1 <= x <= c.w - 2 else None
    for _ in range(max(2, (x1 - x0) // 8)):
        wide = int(r.integers(6, 14))
        a = int(r.integers(x0 - 3, max(x0 - 2, x1 - wide // 2 + 2)))
        for i in range(wide):
            b, k = base(a + i), int(round(1.7 * np.sin(np.pi * (i + .5) / wide)))
            if b is not None:
                c.rect(a + i, b - k, a + i, b, C(ground, t)); c.dot(a + i, b - k, C(ground, t + 1)); c.dot(a + i, b, C(ground, t - 1))
    for _ in range(max(2, (x1 - x0) // 8)):
        x, wide = int(r.integers(x0 - 3, x1 + 2)), int(r.integers(2, 4))
        if base(x) is not None and base(x + wide - 1) is not None:
            b = base(x) - int(r.integers(0, 2))
            c.rect(x, b - 1, x + wide - 1, b - 1, C(stone, up)); c.rect(x, b, x + wide - 1, b, C(stone, up - 2))


def sink(c, seed, soil='grass', join=False):
    """Where a thing meets the ground: its foot uneven by a pixel or two, grass (or snow) over it in places, never a line ruled under it.
    `join`: a cell of a wall, whose two sides stay level for its neighbour's."""
    r, h, w = rng(seed), c.h, c.w
    n, m = noise(4, w, 4, seed, 3)[0], noise(4, w, 5, seed + 1, 3)[0]
    y = int(np.nonzero(c.a.any(1))[0].max())
    green = c.a & np.isin(c.c // 8, [RAMP[LEAF], RAMP['grass'], RAMP['pine']])
    own = grow(c.a & (c.c != INK) & ~green)
    c.c[(np.mgrid[0:h, 0:w][0] > y - 8) & (c.c == INK) & ~own] = -1   # grass has no outline
    under, stood = {'grass': C('grass', 0), 'snow': C('snow', 1), 'sand': C('earth', 1), 'shingle': C('sand', 0), 'slag': C('soil', 0), 'yard': C('soil', 0)}.get(soil, C('ink', 1)), []
    y = int(np.nonzero(c.a.any(1))[0].max())
    for x in range(w):
        col = np.nonzero(c.a[:, x])[0]
        if not len(col) or col.max() < y - 3:
            continue
        level = join and not 3 <= x <= w - 4
        b = int(col.max()) - (0 if level else int(n[x] * (1.8 if soil in LOOSE else 3)))
        c.c[b + 1:, x] = c.glow[b + 1:, x] = -1
        c.c[b, x] = under if level or m[x] > .38 else INK
        stood.append((x, b))
    if soil in LOOSE:
        loose(c, r, stood, soil)
    for _ in range(max(1, len(stood) // 7) if soil in ('grass', 'snow') else 0):
        i0, wide = int(r.integers(len(stood))), int(r.integers(3, 7) if soil == 'grass' else r.integers(6, 13))
        for i, (x, b) in enumerate(stood[i0:i0 + wide]):
            if x != stood[i0][0] + i or (join and not 2 <= x <= w - 3):
                break
            up = np.sin(np.pi * (i + .5) / wide)
            if soil == 'snow':
                k = int(round(3.4 * up))
                c.rect(x, b - k, x, b, C('snow', 4)); c.dot(x, b - k, C('snow', 5)); c.dot(x, b, C('snow', 3))
                continue
            k, lean = 1 + int(2.8 * up + r.random() * 1.6), int(r.integers(-1, 2))
            for j in range(k + 1):
                c.dot(int(np.clip(x + (lean if j > 2 else 0), 1, w - 2)), b - j, C('grass', 1 if j == 0 else 2 + i % 2 + (j == k)))


def stand(c, foot, cells, hole=None, soil='grass', **facts):
    """`done`, for what stands in `soil` (None: bare ground), and may have a way through it: `hole` (its name, x0, y0, x1, y1)."""
    if hole:
        facts[hole[0]] = [list(hole[1:3]), list(hole[3:5])]
    if 'water' not in facts and not facts.get('flat'):
        for cel in c if isinstance(c, list) else [c]:
            sink(cel, int(foot * 2) + cells[0] * 7, soil)
    c, about = done(c, foot, **facts)
    if hole:
        about[hole[0]] = about[hole[0]][0] + about[hole[0]][1]
    return c, dict(cells=cells, **about)


def stones(c, x0, y0, x1, y1, seed, courses, base=3, awake=.4, wide=(7, 12), within=True, join=False):
    """Old stones laid in `courses` (their heights, from the top), none of them level: the beds wander, no two stones have one length
    or one age, corners are gone, a few are split, moss sits in the low beds. `join`: the wall goes on past both sides, so the beds are
    level there and what crosses them is the same stone in every cell."""
    g, h, w = rng(seed), c.h, c.w
    yy, xx = M.grid_of(c)
    box = (xx >= x0) & (xx <= x1) & (yy >= y0) & (yy <= y1) & within
    calm = np.sqrt(np.sin(np.clip((xx - x0) / max(1, x1 - x0), 0, 1) * np.pi)) if join else 1.
    beds = y0 + np.cumsum([0] + list(courses))
    row = np.clip(np.searchsorted(beds, yy + np.round((noise(h, w, 7, seed + 2, 6) - .5) * 4.4 * calm), 'right') - 1, 0, len(courses) - 1)
    lab, plain = np.zeros((h, w), int), []
    for k in range(len(courses)):
        cuts = [x0 - (0 if k % 2 == 0 else 5)]
        while cuts[-1] <= x1:
            cuts.append(cuts[-1] + int(g.integers(*wide)))
        if join:                                              # the cell's own cuts, then its neighbour's first one
            cuts = [x0, x0 + int(g.integers(6, 10)), x1 + 1] if k % 2 == 0 else [x0 - 5, x0 + 5, x1 - 4, x1 + 6]
            plain += [k * 64 + i + 1 for i, (a, b) in enumerate(zip(cuts, cuts[1:])) if a < x0 or b > x1 + 1]
        col = np.searchsorted(cuts, xx + np.round((noise(h, w, 4, seed + k * 3 + 9, 4) - .5) * 2.6 * calm), 'right')
        lab = np.where(row == k, k * 64 + col, lab)
    age = g.choice([-1, -1, 0, 0, 0, 0, 1], 64 * len(courses) + 64)
    age[plain] = 0
    up, down, left, right = (lab != move(lab, dx, dy, -9) for dx, dy in ((0, 1), (0, -1), (1, 0), (-1, 0)))
    seam, worn = down | right, noise(h, w, 6, seed + 5, 4)
    t = base + age[lab]
    v = t + (up & (worn > .3)) + (left & (age[lab] > 0)) - (move(seam, 0, -1) & (worn > .45))
    v = np.where(seam | (up & left), t - np.where(worn > .34, 2, 1), v)
    c.fill(box, S, np.clip(v, 0, 5))
    alive = [n for n in np.unique(lab[box]) if n not in plain]
    for n in g.choice(alive, max(1, len(alive) // 9), replace=False):   # a frost has split it
        ys, xs = np.nonzero((lab == n) & box)
        x, high = int(xs.min() + (xs.max() - xs.min()) * g.uniform(.3, .7)), int((ys.max() - ys.min()) * .8)
        for j in range(high):
            i = x + (j // 2) % 2
            if box[ys.min() + j, min(i + 1, w - 1)]:
                c.dot(i, int(ys.min()) + j, C(S, max(0, base - 2))); c.dot(i + 1, int(ys.min()) + j, C(S, min(5, base + 1)))
    damp = box & (up | move(up, 0, 1)) & (yy > y1 - (y1 - y0) * .42) & (noise(h, w, 5, seed + 8, 4) > .66) & ((xx > x0 + 2) & (xx < x1 - 2) if join else True)
    c.fill(damp, 'moss', np.where(up, 3, 2))


def recode(c, old, new):
    """The same picture in another matter."""
    for a in (c.c, c.glow, c.roof):
        a[(a >= 0) & (a // 8 == RAMP[old])] += (RAMP[new] - RAMP[old]) * 8
    c.ups = {at: (code + (RAMP[new] - RAMP[old]) * 8 if code // 8 == RAMP[old] else code, deep) for at, (code, deep) in c.ups.items()}


WALK = 23  # the row of the rampart's walk at its outer edge, 26 above the ground


CHALK = '''
w.w.w.w..
w.w.w.ww.
w.w.www..
w.www.w..
www.w.w..
w.w.w.w..
.........
w.w......
w.w......
w.w......'''.split()
JACKDAW = ['.nnn...', 'kn.nn..', '.nnNNn.', '.nNNNNn', '..nNNnn', '...k.k.']
# the crown's cloth (Realm.flag): four of them, lit, plain and in shade, and what is on it in gold, seven wide; no letter, for one this small is a face
CLOTHS = {'red': (('red', 3), ('red', 2), ('red', 1)), 'blue': (('blue', 2), ('blue', 1), ('blue', 0)), 'green': (('leaf', 3), ('leaf', 2), ('leaf', 1)), 'plum': (('shroud', 3), ('petal', 0), ('hex', 0))}
DEVICES = {'crown': '''
.......
Y..Y..Y
YY.Y.YY
YYYYYYY
yyyyyyy
.......
.......
yyyyyyy''', 'flame': '''
...Y...
..YY...
..YYY..
.YYYYY.
.YYFYY.
YYFFFYy
.YFFFy.
..yyy..''', 'tower': '''
Y.YYY.y
YYYYYyy
.YYYYy.
.YY.Yy.
.YY.Yy.
.YYYYy.
.YYYYy.
YYYYYyy''', 'feather': '''
.....YY
...YYyY
..YYyYY
.YYyYY.
.YyY...
..yYY..
.y.....
y......'''}
# Pixelheim's own, before there is a crown (Realm.LETTER): a letter, its flap folded in one line to the seal
LETTER = ['vWWWWWv', 'WvWWWvw', 'WWvrvWw', 'WWWrWWw', 'WWWWWWw', 'wwwwwww']
BANNER = ['GgggggggggG'] + ['.LMMMMMMMD.'] * 12 + ['.LMMM.MMMD.', '.LMM...MMD.', '.LM.....MD.']


CAT = ['.o.o.....', '.ooooooo.', 'okokOooOo', '.wooOooOo', '..ooooooO', '.OOOOOOO.']


def dress(c, kind, y0=WALK + 4):
    """What the years did to one cell of the wall. Nothing crosses its sides."""
    yy, xx = M.grid_of(c)
    if kind == 'ivy':
        M.leafy(c, [(6, 46, 3.4, 16), (7, 40, 3, 14), (9, 34, 2.8, 12), (8, 28, 2.4, 9), (10, 23, 1.8, 6), (12, 45, 2.4, 9)], 11, (2, 3, 4, 5))
        c.c[49:, :] = -1; c.c[:, [0, 17]] = -1
    if kind == 'mended':                                     # here the dragon came through; there were bricks left from the bakery
        for k, (a, b) in enumerate(((7, 14), (5, 15), (3, 15), (2, 13), (2, 11), (4, 9))):
            y = y0 + 1 + k * 3
            c.rect(a, y, b, y + 2, C(S, 1))
            for x in range(a - (k % 2) * 3, b, 6):
                t = 2 + ((x * 5 + k * 3) % 4 == 1)
                for i in range(max(a, x), min(b, x + 4) + 1):
                    c.dot(i, y, C('tile', t + (i < x + 3))); c.dot(i, y + 1, C('tile', t - (i == x + 4)))
    if kind == 'chalk':                                      # the days of a siege, or of a dull winter
        c.map(4, 34, CHALK, {'w': C(S, 5)})
    if (kind or '').startswith('banner'):
        wrong = kind.startswith('banner_sewn_wrong')          # one upside down: nobody dares say which
        cloth, device = ('red', 'letter' if kind.endswith('letter') else 'crown') if wrong else kind.split('_')[1:]
        c.shade((xx >= 5) & (xx <= 14) & (yy >= y0 + 1) & (yy <= y0 + 16) & (c.c >= 0), -1)
        c.map(3, y0 - 1, BANNER, {'G': C('amber', 2), 'g': C('amber', 3), **{k: C(*tone) for k, tone in zip('LMD', CLOTHS[cloth])}})
        c.map(5, y0 + 2 + (device == 'letter'), (LETTER if device == 'letter' else DEVICES[device].split())[::-1 if wrong else 1], {'W': C('plaster', 5), 'w': C('plaster', 3), 'v': C('plaster', 2), 'r': C('red', 3), 'Y': C('amber', 4), 'y': C('amber', 3), 'F': C('amber', 5)})
    if kind == 'jackdaw':
        c.put(lined(JACKDAW, {'n': C('lilac', 0), 'N': C('ink', 1), 'k': INK}), 4, 11)
    if kind == 'arrows':
        for x, y in ((5, 33), (10, 30), (12, 38)):
            c.line(x, y, x - 3, y - 4, C(T, 4)); c.dot(x, y, INK); c.dot(x - 3, y - 4, C('red', 2)); c.dot(x - 4, y - 4, C('red', 3)); c.dot(x - 3, y - 5, C('red', 3))
    if kind == 'crack':
        for x, y in ((8, 27), (8, 28), (9, 29), (9, 30), (8, 31), (7, 32), (7, 33), (8, 34), (9, 35), (9, 36), (10, 37), (10, 38), (6, 34), (5, 35)):
            c.dot(x, y, C(S, 0)); c.dot(x + 1, y + 1, C(S, 4))
        c.map(8, 38, ['.g.g', 'ggg.', '.gG.'], {'g': C(LEAF, 4), 'G': C(LEAF, 2)})


def rampart(n, seed=0, tiled=True, kind=None):
    """One cell of rampart, 16 wide, its face 34 high; n: which neighbours are rampart too (N=1, E=2, S=4, W=8). A merlon stands
    astride each side of the cell, under its own cap of roof tiles; the gap between them is the cell's middle. `kind`: see `dress`."""
    c, yy, xx = canvas(18, 51)
    north, east, south, west = (bool(n & b) for b in (1, 2, 4, 8))
    a, b = (1 if west else 2), (16 if east else 15)
    inside = (xx >= a) & (xx <= b)
    merlon, cap = inside & ((xx <= 4) | (xx >= 13)), inside & ((xx <= 5) | (xx >= 12))
    roof = 'tile' if tiled else S
    c.fill(inside & (yy >= 8) & (yy < 49), S, 4)
    # the walk: flags, worn pale along the middle
    walk = inside & (yy >= 8) & (yy <= WALK)
    for y0, y1, x in ((8, 12, 7), (14, 18, 10), (20, 23, 5)):
        c.rect(a, y1 + 1, b, y1 + 1, C(S, 3)); c.rect(x, y0, x, y1, C(S, 3))
    c.shade(walk & (yy >= 14) & (yy < 19) & (xx < 9), 1)

    def parapet(y, foot, back):
        """Merlons from row `y`, their caps, the low wall between them down to `foot`."""
        c.fill(inside & (yy >= foot - 3) & (yy <= foot), S, np.where(yy < foot - 2, 4, 2 if back else 3))
        c.fill(merlon & (yy >= y + 3) & (yy <= foot), S, 2 if back else 3)
        c.fill(inside & (xx == 5) & (yy >= foot - 3) & (yy <= foot), S, 1)
        c.fill(cap & (yy >= y) & (yy < y + 3), roof, np.where(yy == y, 4, np.where(yy == y + 1, 3, 2)) - (xx == 5) - back * (yy > y))
        c.fill(cap & (yy == y + 2) & ((xx == 2) | (xx == 14)), roof, 1)
        c.fill(merlon & (yy == y + 3), S, 1)
        c.fill(cap & (yy == y - 1), 'ink', 0)
        c.fill(inside & ~cap & (yy == foot - 4), 'ink', 0)
        c.fill(((xx == 6) | (xx == 11)) & inside & (yy >= y) & (yy < foot - 3), 'ink', 0)
        c.fill(((xx == 5) | (xx == 12)) & inside & (yy >= y + 3) & (yy < foot - 3), 'ink', 0)
        c.up(a, 5, y + 1, 2); c.up(12, b, y + 1, 2); c.up(6, 11, foot - 3)

    if not north:
        parapet(2, 9, True)
        c.shade(walk & (yy > 9) & (yy < 12), -1)
    for x0, x1, on, dim in ((2, 4, west, 0), (13, 15, east, 1)):  # its sides, where it runs north and south: caps from above, a merlon's face, a gap
        if on:
            continue
        side, r = (xx >= x0) & (xx <= x1) & (yy >= 1 + (not north)) & (yy <= 16), (yy - 1) % 16
        c.fill(side, S, np.where(r < 9, 2, 5) - dim)
        c.fill(side & ((r < 5) | (r >= 11)), roof, np.where(xx == x0, 4, np.where(xx == x1, 2, 3)) - dim - (r == 4))
        c.fill((side & (r == 10)), 'ink', 0)
        for y in range(1 + (not north), 17):
            c.up(x0, x1, y)
        if x0 == 2:
            c.shade((xx >= 5) & (xx <= 6) & (yy >= 9 + (not north)) & (yy <= WALK), -1)
    if not south:
        stones(c, a, WALK + 4, b, 48, 40 + n + seed * 20, (5, 5, 6, 6), awake=.15 if kind == 'chalk' else .4, join=True)
        parapet(15, WALK - 1, False)
        for y, t in ((WALK, 5), (WALK + 1, 4), (WALK + 2, 1), (WALK + 3, 2)):
            c.rect(a, y, b, y, C(S, t))
        c.shade(inside & (yy > 45) & (yy < 49), -1)
        if not west:
            c.shade((xx == 2) & (yy > WALK) & (yy < 49), 1)
        if not east:
            c.shade((xx >= 14) & (yy > WALK) & (yy < 49), -1)
    for x, on in ((1, west), (16, east)):
        if not on:
            c.rect(x, 1 if north else 2, x, 49, INK)
    if kind == 'slit':
        slit(c, 7, 31)
    dress(c, kind)
    if not south:
        c.rect(a, 49, b, 49, C(S, 1)); sink(c, 60 + n + seed * 17 + len(kind or ''), join=True)
    return c


RISE, LEAN, DEEP = WALK + 3, 8, 16   # how high the walk is; how far a run down the screen leans out past its cell, on each side; a cell's depth


def raised(c, x0, foot, high, top, face, what, end=False):
    """A thing seen from the front and a little above, out of its heights: `high[d, x]` px over the ground, `d` px from its far side, its near
    side on the row `foot`. `top[d, x]`: the code of what looks up (-1: nothing there). `face(x, h)`: of what looks at us, `h` px up.
    `what[d, x]`: a number to know it by. `end`: nothing stands before it, it goes down to the ground. Gives the numbers of what is seen."""
    seen, (deep, wide) = np.zeros((c.h, c.w), int), high.shape
    for d in range(deep):                                     # from the far side: what is nearer covers it
        for x in range(wide):
            row, below = foot - (deep - 1 - d) - high[d, x], min(high[d + 1, x], high[d, x]) if d + 1 < deep else 0 if end else high[d, x]
            for h in range(high[d, x], below - 1, -1) if top[d, x] >= 0 else ():
                c.dot(x0 + x, row, top[d, x] if h == high[d, x] else face(x, h)); seen[row, x0 + x] = what[d, x]
                if h == high[d, x] and what[d, x] in (2, 3):
                    c.up(x0 + x, x0 + x, row)
                row += 1
    return seen


def weeds(c, r, x, foot, wide):
    """Grass that leans on a wall's side, over the line at its foot: blades of every height, some with air between."""
    for i in range(wide):
        k = int(r.choice([0, 1, 2, 3, 5]))
        for j in range(k + 1):
            c.dot(x + i + (j > 2) * (1 if i > wide // 2 else -1), foot - j, C('grass', 1 if j == 0 else 2 + i % 2 + (j == k)))


# A run up the screen: how long a merlon's little roof is seen from above, a row a pixel of its length; and its plain stone.
CAPS = {True: ('43321', '43321', '32221'), False: ('54443', '54443', '54433')}
# Where its two rows of merlons stand in a cell (from, how long), the one on the left then the one on the right, a face at a time.
TEETH = [((2, 11), (4, 11)), ((3, 11), (3, 10)), ((1, 11), (5, 10)), ((3, 10), (4, 11))]


def rampart_down(n, seed=0, tiled=True, kind=None):
    """One cell of a rampart that runs up the screen: its walk from above between two rows of merlons, each before the one behind, and what
    says how tall it is: its sides lean out as they go down, a narrow one in the light, a deep one in the shade, its courses seen from above."""
    c, yy, xx = canvas(LEAN * 2 + 18, 57)
    g, wide, r, S1 = 55, LEAN * 2 + 16, rng(310 + seed), lambda t: C(S, t)
    high, top, what = np.full((DEEP, wide), RISE), np.full((DEEP, wide), -1), np.zeros((DEEP, wide), int)
    k = lambda col: col + LEAN - 3                            # a column of the wall's top, in the maps: it stands a little to the light's side
    drop = range(16, 26)
    for i, col in enumerate(drop):                            # in the shade: the ledge, what it throws, then the drop
        high[:, k(col)], top[:, k(col)] = max(1, round(RISE - (i + .6) * RISE / 10)), S1((3, 0)[i] if i < 2 else 2 - (i > 5))
    for j, (i0, i1) in enumerate(((2, 5), (5, 8), (8, 10))):  # three courses of long stones, no joint over another; one of them older
        at, t = (3 + j * 5 + seed * 3) % 9, (2, 1, 1)[j]
        top[:, k(16 + i0):k(16 + i1)] = S1(t); top[:, k(15 + i1)] = S1(max(0, t - 1))
        if j < 2:
            top[at + 2:at + 7, k(16 + i0):k(15 + i1)] = S1(t + (seed + j) % 2)
            top[at + 7:at + 9, k(16 + i0):k(16 + i1)] = S1(0)
        top[at:at + 2, k(16 + i0):k(16 + i1)] = S1(0)
    for i, t in enumerate((5, 4)):                            # in the light
        high[:, k(-2 - i)], top[:, k(-2 - i)] = round(RISE - (i + .5) * RISE / 3), S1(t)
    for d in (int(r.integers(1, 7)), int(r.integers(9, 15))):
        top[d, k(-3)] = S1(2)
        top[d, k(-2)] = S1(3)
    wave = np.round(np.sin(np.arange(DEEP) / DEEP * 2 * np.pi) * (1, 1.4, -1)[seed % 3]).astype(int)
    for d in range(DEEP):                                     # its foot wanders, and the grass is dark there: never a line ruled
        for col, h, side in ((25, 1, wave[d] < 0), (-4, 4, wave[d] > 0)):
            soft = C('grass', 0) if r.random() < .7 else INK
            high[d, k(26 if col > 0 else col)], top[d, k(26 if col > 0 else col)] = h, -1 if side else soft
            if side:
                top[d, k(25 if col > 0 else -3)] = soft
    top[:, k(-1):k(16)], what[:, k(-1):k(16)] = S1(4), 1      # the walk: flags, some worn pale
    d, odd = int(r.integers(0, 3)), seed % 2
    while d < DEEP:
        long = int(r.integers(4, 6))
        top[d, k(3):k(12)] = S1(3); top[d + 1:d + long, k(6 + odd * 2)] = S1(3)
        if r.random() < .5:
            top[d + 1:d + long, k(7 + odd * 2)] = top[d + 1:d + 2, k(8 + odd * 2)] = S1(5)
        d, odd = d + long, 1 - odd
    top[:, k(3)] = S1(2)                                      # and what the parapet throws on it
    teeth = [list(q) for q in TEETH[seed % 4]]
    if kind == 'head':                                        # against a tower: no merlon climbs its front
        teeth = [[9, 6], [9, 6]]
    for a, (m, long), sill in ((-1, teeth[0], (5, 4, 4, 3)), (11, teeth[1], (4, 4, 4, 3, 2))):
        if kind == 'landing' and a > 0:                       # open where the steps come up
            top[:13, k(12):k(20)] = np.where(top[:13, k(11):k(12)] == S1(3), S1(3), S1(4)); high[:13, k(12):k(20)] = RISE; top[:13, k(19)] = S1(5)
            top[13:, k(12):k(16)] = S1(4)
            continue
        for i, t in enumerate(sill):
            high[:, k(a + i)], top[:, k(a + i)], what[:, k(a + i)] = RISE + 5, S1(t), 2
        if kind == 'broken' and a < 0:                        # one is gone: its stump, and what fell of it on the walk
            for j, h in enumerate((7, 8, 6, 7, 5)):
                high[m + 1 + j, k(a):k(a + 4 - j % 2)], top[m + 1 + j, k(a):k(a + 4 - j % 2)] = RISE + h, S1(4 - j % 2)
            high[9:12, k(4):k(7)], top[9:12, k(4):k(7)] = RISE + 2, S1(5); top[9:12, k(6)] = S1(3)
            high[13:15, k(5):k(7)], top[13:15, k(5):k(7)] = RISE + 1, S1(4)
            continue
        if kind == 'mended' and a > 0:                        # boards where one was, until there is money for stone
            for j in range(m - 1, m + long):
                plank = (j - m + 1) % 4
                high[j, k(a):k(a + 5)], top[j, k(a):k(a + 5)], what[j, k(a):k(a + 5)] = RISE + 8, C(T, 1 if plank == 3 else 4 - plank), 3
            continue
        for j in range(long):
            for i, t in enumerate(CAPS[tiled][(j + seed) % 3]):
                high[m + j, k(a + i)], top[m + j, k(a + i)], what[m + j, k(a + i)] = RISE + 9, C('tile' if tiled else S, int(t) - (j == long - 1)), 3
        if a < 0:
            top[m + 1:m + long + 1, k(4)] = S1(2); top[m + 2:m + long + 2, k(5)] = S1(3)
    if kind == 'stay':                                        # a buttress: what holds it up on its low side
        for i, col in enumerate(drop):
            h = RISE - 2 - i if i < 5 else RISE - 10 - i
            high[4:12, k(col)], top[4:12, k(col)], what[4:12, k(col)] = h, S1(4 - (i > 4)), 4
            top[4, k(col)] = S1(3 - (i > 4)); top[11, k(col)] = S1(5 - (i > 4))
        high[4:12, k(26)], top[4:12, k(26)], what[4:12, k(26)] = 6, INK, 5

    def face(x, h):
        i = x - k(-1) if x < k(9) else x - k(11)
        if x == k(26):
            return INK
        if x >= k(16):                                        # a buttress's front, in courses
            row = (h + 40) // 5
            return S1(1 if (h + 40) % 5 == 0 or (x + row * 3) % 6 == 0 else 3 - (x > k(20)))
        if kind == 'mended' and x > k(9):
            return C(T, (3, 3, 2, 2, 1)[min(max(i, 0), 4)])
        return S1(0 if h == RISE + 8 else (3, 2, 2, 1, 1)[min(max(i, 0), 4)] if h > RISE + 3 else 1)
    end = not n & 4
    seen = raised(c, 1, g, high, top, face, what, end)
    merlon = seen == 3
    c.c[(move(merlon, 1, 0) | move(merlon, -1, 0)) & ~merlon & (xx > k(0)) & (xx < k(14))] = S1(1)
    c.c[move(merlon, 0, -1) & ~merlon & ~(c.a & (yy > g - 6))] = INK
    if not n & 1:                                             # its far end: the parapet turns there, seen from inside
        far = rampart(14, seed, tiled)
        far.c[11:] = -1
        c.put(far, LEAN - 3, g - 49)
        for x in (*range(k(-4), k(-1)), *range(k(16), k(27))):
            c.dot(1 + x, g - DEEP - high[0, x], INK)
    if end:                                                   # its near end: its face, as wide at the foot as its sides lean
        foot = c.a & (yy > g - high[DEEP - 1][np.clip(xx - 1, 0, wide - 1)]) & (xx > k(-3)) & (xx < k(27))
        stones(c, k(-3), g - 22, k(26), g - 1, 60 + n + seed * 20, (5, 5, 6, 6), within=foot)
        c.shade(foot & (xx > k(13)), -1)
        near = rampart(11, seed, tiled)
        near.c[:14] = near.c[28:] = -1
        c.put(near, LEAN - 3, g - 49)
        c.rect(k(-2), g, k(25), g, S1(1)); sink(c, 70 + seed)
    if kind == 'landing':                                     # the end of the parapet of the cell behind
        for h, t in enumerate((1, 2, 2, 2, 0)):
            c.rect(1 + k(11), g - 16 - RISE - h, 1 + k(15), g - 16 - RISE - h, S1(t)); c.dot(1 + k(11), g - 16 - RISE - h, S1(t + 1))
    r = rng(500 + seed + len(kind or ''))
    for x, h, many in ((k(24), 0, (2, 1, 2, 1)[seed % 4]), (k(-4), 2, (1, 2, 1, 2)[seed % 4])) if n == 5 else ():
        for i in range(many):                                 # weeds at its foot
            weeds(c, r, x + int(r.integers(-1, 2)), g - 14 + int(r.integers(0, 3)) + (15 // many) * i - h, int(r.integers(3, 6)))
    if kind == 'ivy':
        M.leafy(c, [(1 + k(24), g - 5, 3, 14), (1 + k(23), g - 11, 3, 14), (1 + k(21), g - 18, 2.8, 12), (1 + k(18), g - 25, 2.6, 10), (1 + k(16), g - 32, 2.2, 8), (1 + k(13), g - 37, 1.8, 6)], 11, (2, 3, 4, 5))
    c.c[[0, -1]] = c.c[:, [0, -1]] = -1
    if kind == 'cat':                                         # asleep on the walk, on the guard's own spot
        c.put(lined(CAT, {'o': C('hair', 2), 'O': C('hair', 1), 'k': INK, 'w': C(P, 5)}), LEAN, 17)
    return c


def steps():
    """Up to the walk from the end of the street, along the wall's own side: the watch's knees know every one."""
    deep, wide, land, side = 40, 11, 8, 6
    c, yy, xx = canvas(wide + side + 6, 80)
    high, top, what = np.zeros((deep, wide + side), int), np.full((deep, wide + side), -1), np.zeros((deep, wide + side), int)
    for d in range(deep):
        i = max(0, (d - land) // 4 + 1)                       # a landing, then eight steps of three
        high[d, :wide], top[d, :wide], what[d] = RISE - i * 3, C(S, 4), i + 1
        if d >= land and (d - land) % 4 == 3 or d == land - 1:
            top[d, :wide] = C(S, 5)                           # each one's edge, where the light is
        a = 3 + i * 5 % 4
        top[d, a:a + 4] = shift(top[d, a:a + 4], 1 if d % 4 else 0)
        top[d, :2] = shift(top[d, :2], -1); top[d, wide - 1] = C(S, 3)
        for j in range(side):                                 # their own side, in the shade as the wall's is
            h = high[d, 0] - round((j + .7) * RISE / (side + .5))
            if h > 0:
                high[d, wide + j], top[d, wide + j] = h, C(S, (0, 1, 2, 1, 1, 2)[(j + d // 7) % 6] if j else 0)
    g = 76
    raised(c, 2, g, high, top, lambda x, h: C(S, (1 if h % 3 == 2 else 2 + (x < 6)) if x < wide else 1), what, True)
    ink(c)
    sink(c, 31)
    r = rng(8)
    weeds(c, r, 8, g, 5); weeds(c, r, 14, g - 12, 4); weeds(c, r, 18, g - 25, 4)
    return stand(c, 8, [1, 3], soil=None)


# ------------------------------------------------------------------ towers

def cone(c, cx, tip, foot, half, seed, ramp='tile', lean=0, busy=.75):
    """A round tower's hat: its courses bend round it, and so does the light. `tip`, `foot`: rows; `half`: half its width at the eave;
    `lean`: how far its tip has drifted. Returns its mask."""
    yy, xx = M.grid_of(c)
    f = np.clip((yy - tip) / (foot - tip), 0, 1)
    mid, wide = cx + lean * (1 - f) ** 1.6, .8 + (half - .8) * (.82 * f + .18 * f ** 4)
    u = np.clip((xx - mid) / wide, -1, 1)
    round_ = np.sqrt(1 - u ** 2)
    m = (np.abs(xx - mid) <= wide) & (yy >= tip) & (yy <= foot + 3 * round_ - .5)
    light = 4.5 - 3.1 * np.clip(u + .3, 0, 2) - 1.2 * np.clip(-.6 - u, 0, 1)
    M.tiled(c, m, yy - tip - 3 * round_ * f + 60, np.arcsin(u) * wide * .92 + 70, light, seed, ramp, busy)
    under = m & ~move(m, 0, -1) & (yy > foot - 3)
    c.shade(under, -2)
    c.fill(move(under, 0, 1) & ~m, 'ink', 0)
    for k in range(2, 6):
        c.shade(move(under, 0, k) & ~m & ~move(under, 0, 1), -1 - (k < 4))
    return m


def shaft(c, cx, half, y0, y1, seed, courses=None, base=3):
    """A round tower's wall, its foot bowed towards us; light goes round it from the left."""
    yy, xx = M.grid_of(c)
    u = np.clip((xx - cx) / (half + .5), -1, 1)
    m = (np.abs(xx - cx) <= half) & (yy >= y0) & (yy <= y1 - 2 + 2 * np.sqrt(1 - u ** 2) + .3)
    high = y1 - y0 + 1
    stones(c, int(cx - half), y0, int(cx + half + .5), y1, seed, courses or [5 + (k * 7 + seed) % 3 for k in range(high // 5 + 1)], base, .5, (6, 11), m)
    c.shade(m & (u < -.55) & (u > -.92), 1)
    c.shade(m & (u > .3), -1); c.shade(m & (u > .72), -1)
    return m


def band(c, cx, half, y, m):
    """The ledge that runs round a tower at the rampart's walk."""
    yy, xx = M.grid_of(c)
    u = np.clip((xx - cx) / (half + 1.5), -1, 1)
    d = yy - y - np.round(2 * np.sqrt(1 - u ** 2)) + 2
    side = np.abs(xx - cx) <= half + 1
    c.fill(side & (d >= 0) & (d < 2), S, np.where(d < 1, 5, 4) - (u > .2) - (u > .7))
    c.shade(m & (d == 2), -2); c.shade(m & (d == 3), -1)


PENNANT = '''
rrrr......
RRRrrrr...
RRRRrrrrr.
RrrrrrrrrR
rrrrrrrr..
rrrrrx....
xxxx......'''.split()


STORK = '''
.....www......
....wwkww.....
....wwwrrr....
....wWw..rrr..
....wWw.......
...wwWww......
..wwwwwwww....
..WwwwwwwwWk..
...WwwwWWkkkk.
....WWWWkkk...
......r.r.....
......r..r....
......r...r...
......r.......
.....rr.......'''.split()


def tower(storks=False):
    c, yy, xx = canvas(48, 104)
    cx, g = 23.5, 98
    m = shaft(c, cx, 15.5, 52, g, 7 + storks * 6)
    band(c, cx, 15.5, g - 26, m)
    M.window(c, 21, 58, M.SLIT)
    cone(c, cx, 27, 53, 20, 5 + storks, lean=0 if storks else 2)
    if storks:                                                # they came back the spring after the fire: the whole town came out to look
        c.c[:36] = -1
        for k, (x0, x1) in enumerate(((15, 33), (14, 34), (15, 33), (17, 31), (19, 29))):
            for x in range(x0, x1):
                c.dot(x, 31 + k, C('thatch', (3, 1, 4, 2, 1, 3, 2)[(x * 3 + k * 5) % 7] - (k > 2)))
        for x, y, x2, y2 in ((12, 31, 18, 33), (35, 30, 30, 33), (13, 35, 18, 34), (36, 34, 31, 34)):
            c.line(x, y, x2, y2, C('thatch', 2))
        c.put(lined(STORK, {'w': C(P, 5), 'W': C(P, 3), 'k': INK, 'r': C('red', 3)}), 18, 16)
        c.map(16, 28, ['.ww.', 'wkwr', 'www.'], {'w': C(P, 4), 'k': INK, 'r': C('hair', 2)})
        ink(c)
        return stand(c, 24, [2, 2])
    c.rect(25, 16, 25, 28, C(T, 3)); c.rect(26, 16, 26, 28, C(T, 1)); c.dot(25, 15, C(S, 4)); c.dot(26, 15, C(S, 2))
    c.map(27, 17, PENNANT, key(red='.xrR'))
    ink(c)
    return stand(c, 24, [2, 2], sway=[[27, 16, 12, 9]])


# ------------------------------------------------------------------ gates

GATE_LAMP = '''
.....i.....
....i.j....
....ijj....
....Iij....
...hIiij...
..hIikijj..
..IikkkijJ.
.hIkkkkkjJ.
.Iiikhkijj.
IIiikhkijjJ
jjjjjjjjJJJ
..GYYYYyJ..
..GYyfyYJ..
..GYyfyYJ..
..YYyyyYJ..
...ijjjJ...'''.split()
BRASS = {'h': C('crown', 5), 'I': C('crown', 4), 'i': C('crown', 3), 'j': C('crown', 2), 'J': C('crown', 1), 'k': C('crown', 0),
         'G': (C(S, 5), C('flame', 3)), 'Y': (C(S, 4), C('flame', 3)), 'y': (C(S, 3), C('flame', 4)), 'f': (C(S, 2), C('flame', 4))}


def lined(rows, letters):
    """Pixels placed by hand, with their own dark line: what must be read in front of a wall."""
    c = Cel(len(rows[0]) + 2, len(rows) + 2)
    c.map(1, 1, rows, letters)
    ink(c)
    return c


def arched(c, cx, half, crown, spring, foot):
    """The hole of an arch: a half round on two straight sides."""
    yy, xx = M.grid_of(c)
    return (np.abs(xx - cx) <= half) & (yy <= foot) & ((yy >= spring) | (((xx - cx) / (half + .4)) ** 2 + ((yy - spring) / (spring - crown + .4)) ** 2 <= 1))


def gate_lamp():
    """The small brass lamp of Pixelheim's gate, a house stamped on its shade: the old kings took it, and it is hung back at the very end
    (features/first_lamp). Its foot is its ring, where it hangs from the gate's `hook`."""
    c, about = done(lined(GATE_LAMP, BRASS), 6, flame=[6, 14])
    return c, dict(about, foot=[7, 2], cells=[1, 1])


def voussoirs(c, cx, half, crown, spring, foot, wide, seed, base=4):
    """The ring of dressed stones round an arch and down its sides, each cut like a slice of cake."""
    yy, xx = M.grid_of(c)
    g = rng(seed)
    hole = arched(c, cx, half, crown, spring, foot)
    ring = arched(c, cx, half + wide, crown - wide, spring, foot) & ~hole
    a = np.degrees(np.arctan2(spring - yy, (xx - cx) * (spring - crown) / half)) % 360
    n = np.where(yy >= spring, np.where(xx < cx, 20 + (yy - spring) // 6, 40 + (yy - spring) // 6), (a / 180 * 11).astype(int))
    age = g.choice([0, 0, 0, 1, -1], 64)
    c.fill(ring, S, base + age[np.clip(n, 0, 63)] - (xx > cx + half * .5))
    joint = ring & ((n != move(n, 1, 0)) | (n != move(n, 0, 1)))
    c.shade(joint, -2)
    c.fill(ring & move(hole, 0, -1) & (yy < spring), S, 2)
    c.shade(ring & ~move(ring | hole, 0, 1) & (xx < cx + 4), 1)
    return hole


def planks(c, m, cx, seed, dim=0, ramp=T):
    """Oak boards on a mask, a leaf either side of `cx`."""
    yy, xx = M.grid_of(c)
    g = rng(seed)
    xs = np.nonzero(m.any(0))[0]
    x, left = int(xs.min()), True
    while x <= xs.max():
        w = int(g.integers(4, 6))
        if x <= cx < x + w:
            w = int(cx) - x + 1
        t = 3 + int(g.choice([0, 0, -1])) - dim - (x > cx + 6)
        c.fill(m & (xx >= x) & (xx < x + w), ramp, t)
        c.fill(m & (xx == x), ramp, t + 1); c.fill(m & (xx == x + w - 1), ramp, max(0, t - 2))
        if g.random() < .6:
            k = int(g.integers(50, 80)); c.fill(m & (xx == x + 2) & (yy > k) & (yy < k + 9), ramp, t - 1)
        x += w


def strap(c, x0, x1, y, left=True):
    """An iron strap on a door, its hinge on one side, its end forked."""
    c.rect(x0, y, x1, y + 1, C(S, 1)); c.rect(x0, y, x1, y, C(S, 3))
    for x in range(x0 + 1, x1, 4):
        c.dot(x, y, C(S, 5))
    e, s = (x1, 1) if left else (x0, -1)
    c.dot(e + s, y - 1, C(S, 2)); c.dot(e + s, y + 2, C(S, 1))


def leaf(c, x0, x1, top, foot, left):
    """A door's leaf swung out against the wall: seen from its edge, so a narrow one. It rises towards its hinge."""
    for x in range(x0, x1 + 1):
        k = (x - x0) if left else (x1 - x)                    # 0 at its free edge
        y = top + max(0, 5 - k * 2) + (k < 1) * 2
        t = ((4, 3, 3, 1, 4, 3, 3, 2) if left else (3, 2, 2, 0, 3, 2, 2, 1))[k % 8]
        c.rect(x, y, x, foot, C(T, t)); c.dot(x, y, C(T, 5 if left else 4))
    for y in (top + 9, foot - 7):
        c.rect(x0 + left, y, x1 - (not left), y + 1, C(S, 1)); c.rect(x0 + left, y, x1 - (not left), y, C(S, 4 if left else 3))


def slit(c, x, y, lit=True):
    """A loophole with somebody's candle behind it."""
    c.rect(x - 1, y - 2, x + 3, y + 8, C(S, 2)); c.rect(x - 1, y - 2, x + 3, y - 1, C(S, 5)); c.rect(x - 1, y + 8, x + 3, y + 8, C(S, 4))
    c.rect(x, y, x + 2, y + 7, C('blue', 0)); c.rect(x, y, x + 2, y, INK); c.rect(x + 2, y, x + 2, y + 7, INK)
    c.dot(x, y + 2, C('blue', 2)); c.dot(x, y + 3, C('blue', 1))
    if lit:
        c.glow[y + 1:y + 8, x:x + 2] = C('flame', 3); c.glow[y + 1:y + 3, x:x + 2] = C('flame', 2); c.glow[y + 1:y + 8, x + 2] = C('flame', 1)


ROSE = [((0, 0, 4), (1, 0, 3), (0, 1, 3), (1, 1, 1)), ((0, 0, 3), (1, 0, 3), (0, 1, 2), (1, 1, 1))]


def roses(c, spots, blooms, seed):
    """A climber in flower."""
    M.leafy(c, spots, seed, (2, 3, 4, 5))
    for k, (x, y) in enumerate(blooms):
        for dx, dy, t in ROSE[k % 2]:
            c.dot(x + dx, y + dy, C('petal', t))


def scorched(c, g, hole, crown):
    """The same gate the morning after: soot in tongues over every opening, a door gone, and the rose already back."""
    yy, xx = M.grid_of(c)
    wood, clay, stone, lime = (c.a & (c.c // 8 == RAMP[r]) for r in (T, 'tile', S, P))
    n = noise(c.h, c.w, 6, 31, 11)
    c.shade(wood, -2)
    c.shade(clay & (n > .42), -1); c.shade(clay & (n > .56), -1); c.shade(clay & (n > .7), -2)
    above = np.abs(xx - 47.5) < 20 - (g - 24 - yy) * .22
    c.shade((stone | lime) & above & (yy < g - 24) & (n > .34), -1); c.shade((stone | lime) & above & (yy < g - 28) & (n > .52), -1)
    for x in (24, 70):
        c.shade((stone | lime) & (np.abs(xx - x) < 5) & (yy < g - 38) & (n > .36), -2)
    bare = (yy < g - 52) & (np.hypot((xx - 60) / 1.2, yy - g + 66) + n * 5 < 9) & clay  # a hole in the gable's roof, its laths showing
    c.fill(bare, T, np.where((xx + yy) % 5 < 2, 1, 0))
    c.map(26, g - 31, ['k...kk..', 'kk.kkkk.', 'kkkkkkkk'], {'k': -1})   # what the fire ate of the door that is left
    for x, y in ((29, g - 20), (31, g - 12)):
        c.line(x, y, x, y + 6, C(T, 0))
    keystone(c, g - 45)
    for x, y, x2, y2 in ((77, g - 1, 78, g - 12), (78, g - 12, 75, g - 22), (75, g - 22, 77, g - 30)):
        c.line(x, y, x2, y2, C(T, 0))
    roses(c, [(77, g - 4, 2.2, 6)], [(76, g - 7), (78, g - 4)], 4)
    ink(c)
    return stand(c, 48, [4, 2], ('opening', 34, crown, 61, g), hook=[47, g - 38])


def keystone(c, y):
    """The stone that holds the arch: the arch's own, one shade lighter, the mason's one cut in it, and an iron eye under it."""
    for j in range(10):
        a, b = 43 + (j > 3) + (j > 7), 52 - (j > 3) - (j > 7)
        c.rect(a, y + j, b, y + j, C(S, 4 if j else 5)); c.dot(a, y + j, C(S, 5)); c.rect(b - 1, y + j, b, y + j, C(S, 3)); c.dot(a - 1, y + j, C(S, 1)); c.dot(b + 1, y + j, C(S, 1))
    c.rect(45, y + 10, 50, y + 10, C(S, 1)); c.line(46, y + 5, 49, y + 2, C(S, 2)); c.rect(47, y + 8, 48, y + 10, INK)


def gate(state='open'):
    """The town's: two old round towers, a room over the arch where somebody always waits up, and under its keystone the eye the lamp one leaves
    by hung from. A rose climbs one side."""
    c, yy, xx = canvas(96, 108)
    g, cx, half = 100, 47.5, 13.5
    crown, spring, burnt = g - 35, g - 24, state == 'burnt'
    # the wall over the arch, then the room's front under its gable
    stones(c, 30, g - 48, 65, g, 9, (5, 6, 6, 7, 7, 7, 7, 7), awake=.5)
    top = g - 67
    front = M.gable(c, 47, top, 20, 13, 21)
    face, plaster = (yy > front + 2) & (np.abs(xx - 47) < 18) & (yy <= g - 42), Cel(c.w, c.h)
    M.wall(plaster, 28, top, 66, g - 42, 3, shade_to=0)
    c.c = np.where(face, plaster.c, c.c)
    c.shade(face & (yy < front + 6), -1)
    for x in (34, 58):
        M.beam(c, x, g - 50, x, g - 43, 3)
    M.beam(c, 30, g - 44, 64, g - 44, 3)
    M.barge(c, 47, top, 20)
    M.window(c, 42, g - 60, M.ATTIC, lit=not burnt)
    # the arch
    hole = voussoirs(c, cx, half, crown, spring, g, 4, 6)
    for a in (c.c, c.glow):
        a[hole] = -1
    # the towers, over the ends of all that
    for tx, seed, tip, lean in ((24.5, 11, g - 80, 2.5), (70.5, 14, g - 76, -1.5)):
        body = shaft(c, tx, 8.5, g - 47, g, seed)
        band(c, tx, 8.5, g - 26, body)
        if burnt and tx < 50:                                 # its hat went first: the rafters are left, and the stones' broken edge
            hat = Cel(c.w, c.h)
            for x, y in ((15, 58), (24, 66), (34, 63)):       # drawn first, seen through what is left of the tiles
                c.line(x, g - 48, x, g - y, C(T, 5)); c.line(x + 1, g - 48, x + 1, g - y, C(T, 3))
            c.line(15, g - 55, 35, g - 59, C(T, 5)); c.line(15, g - 54, 35, g - 58, C(T, 3))
            cone(hat, tx, tip, g - 47, 12.3, seed, lean=lean)
            for a in (hat.c, hat.glow):
                a[yy < g - 52 + 3 * np.sin(xx / 1.9) - (np.abs(xx - 31) < 5) * 3] = -1
            ink(hat); c.put(hat, 0, 0)
        else:
            cone(c, tx, tip, g - 47, 12.3, seed, lean=lean)
            c.rect(int(tx + lean), tip - 4, int(tx + lean), tip + 1, C(T, 3)); ball(c, int(tx + lean), tip - 5, 1.4, 1.4, S, (4, 3, 1, 0))
        slit(c, int(tx) - 1, g - 39, lit=not burnt)
    # its doors
    if state == 'shut':
        planks(c, hole, cx, 8)
        c.shade(hole & (yy < crown + 5), -1)
        for y in (spring + 1, g - 7):
            strap(c, 34, 43, y); strap(c, 52, 61, y, False)
        c.rect(47, crown, 47, g, C(T, 0))
        for x in (45, 49):
            c.map(x - 1, g - 16, ['.a.', 'a.b', '.b.'], {'a': C(S, 4), 'b': C(S, 2)})
    else:
        leaf(c, 26, 33, spring - 6, g - 1, True)
        if not burnt:
            leaf(c, 62, 69, spring - 6, g - 1, False)
    if burnt:
        return scorched(c, g, hole, crown)
    roses(c, [(77, g - 4, 3.2, 14), (78, g - 12, 2.6, 12), (77, g - 20, 2.8, 12), (75, g - 27, 2.6, 10), (77, g - 34, 2.4, 9), (74, g - 40, 2.2, 7)],
          [(76, g - 6), (78, g - 14), (75, g - 20), (77, g - 25), (74, g - 30), (77, g - 35), (73, g - 41), (79, g - 9)], 4)
    keystone(c, g - 45)
    ink(c)
    return stand(c, 48, [4, 2], ('opening', 34, crown, 61, g), hook=[47, g - 38], sway=[[53, g - 63, 9, 9]])


def corbels(c, x0, x1, y, mask=True):
    """The brow of a fort: a heavy course that leans out on small brackets."""
    c.rect(x0, y, x1, y + 1, C(S, 5)); c.rect(x0, y + 2, x1, y + 4, C(S, 3)); c.rect(x0, y + 5, x1, y + 5, C(S, 1))
    for x in range(x0 + 1, x1 - 1, 5):
        c.rect(x, y + 5, x + 2, y + 8, C(S, 3)); c.rect(x, y + 5, x, y + 8, C(S, 4)); c.rect(x + 2, y + 6, x + 2, y + 8, C(S, 1))
        c.rect(x + 3, y + 6, x + 4, y + 7, C(S, 0))


def merlons(c, x0, x1, y, foot, wide, gap):
    """Teeth along a top, their upper sides in the light."""
    x = x0
    while x <= x1:
        b = min(x + wide - 1, x1)
        c.rect(x, y, b, foot, C(S, 3)); c.rect(x, y, b, y + 1, C(S, 5)); c.rect(x, y + 2, x, foot, C(S, 4)); c.rect(b, y + 2, b, foot, C(S, 1))
        x += wide + gap


def square(c, x0, x1, y0, g, seed):
    """A square tower's face in dressed stone."""
    stones(c, x0, y0, x1, g, seed, (6, 6, 7, 6, 7, 7, 7, 7, 7, 7, 7), awake=.45, wide=(8, 13))
    c.rect(x0, y0, x0 + 1, g, C(S, 4)); c.shade((M.grid_of(c)[1] > x1 - 3) & (M.grid_of(c)[1] <= x1) & (M.grid_of(c)[0] >= y0), -1)


CREST = '''
rrrrrrrrr
rRRRrxxxx
rRwRwxwxx
rRwwwwwxx
rRRwwwxxx
rRRwwwxxx
.rRwwwxx.
.rRRwxxx.
..rRRxx..
...rRx...
....r....'''.split()


def fort_tower():
    """Greyhold's: square, slate on its head, and a banner nobody has washed since the siege."""
    c, yy, xx = canvas(52, 100)
    g, x0, x1 = 94, 9, 40
    for k in range(17):                                       # a low hat of slate behind the teeth
        half = 1 + k * .85
        c.rect(int(24.5 - half), 24 + k, int(24.5 + half), 24 + k, C(S, 2 if k % 5 == 4 else 3)); c.rect(int(24.5 + half * .3), 24 + k, int(24.5 + half), 24 + k, C(S, 1 if k % 5 == 4 else 2))
    c.roofed(c.a)
    square(c, x0 + 1, x1 - 1, 50, g, 5)
    corbels(c, x0 - 1, x1 + 1, 45)
    merlons(c, x0 - 1, x1 + 1, 38, 45, 7, 2)
    c.roof[38:] = -2                                          # the teeth stand before it
    c.rect(x0 + 1, g - 26, x1 - 1, g - 26, C(S, 5)); c.rect(x0 + 1, g - 25, x1 - 1, g - 25, C(S, 4)); c.rect(x0 + 1, g - 24, x1 - 1, g - 24, C(S, 1))
    for x in (17, 30):
        slit(c, x, 57)
    c.rect(24, 8, 24, 25, C(T, 3)); c.rect(25, 8, 25, 25, C(T, 1)); c.dot(24, 7, C('flame', 2)); c.dot(25, 7, C('flame', 1))
    c.map(26, 9, [r.replace('R', 'q') for r in TATTERS], {'r': C('red', 1), 'q': C('red', 2), 'x': C('red', 0)})
    ink(c)
    recode(c, S, 'keep')
    return stand(c, 25, [2, 2], sway=[[26, 8, 15, 10]])


TATTERS = '''
qqqrr.........
rqqqrrrr......
rrqqqrrrrxx...
rrrqqqrrrrrxx.
xrrrrrqrrrr...
rrrrxrrr.xrr..
rr.rrx........
x...x.........'''.split()


def fort_gate(shut):
    """Greyhold's: two square towers, a portcullis, no welcome."""
    c, yy, xx = canvas(96, 100)
    g, cx, half = 94, 47.5, 13.5
    crown, spring = g - 34, g - 26
    stones(c, 30, g - 58, 65, g, 19, (6, 7, 7, 7, 7, 7, 7, 7, 7), awake=.4, wide=(8, 13))
    corbels(c, 32, 63, g - 57); merlons(c, 33, 62, g - 65, g - 57, 6, 2)
    hole = voussoirs(c, cx, half, crown, spring, g, 4, 6)
    for a in (c.c, c.glow):
        a[hole] = -1
    if shut:
        c.fill(hole, 'ink', 0)
        c.fill(hole & (yy < g - 8), 'ink', 2)
    bars = hole & ((yy <= g) if shut else (yy < crown + 9))
    foot = g if shut else crown + 9
    for x in range(36, 62, 5):                                # the portcullis: down, or up with its teeth showing
        c.fill(bars & (xx == x) & (yy < foot - 2), S, 3); c.fill(bars & (xx == x + 1) & (yy < foot - 2), S, 1)
        c.rect(x, foot - 3, x, foot - 1, C(S, 4)); c.dot(x + 1, foot - 3, C(S, 1))
    for y in range(foot - 5, crown, -6):
        c.fill(bars & (yy == y), S, 3); c.fill(bars & (yy == y + 1), S, 1)
        for x in range(36, 62, 5):
            c.fill(bars & (yy == y) & (xx == x), S, 5)
    for x0, x1, seed in ((16, 33, 3), (62, 79, 8)):
        square(c, x0 + 1, x1 - 1, g - 62, g, seed)
        corbels(c, x0 - 1, x1 + 1, g - 66); merlons(c, x0 - 1, x1 + 1, g - 73, g - 66, 5, 2)
        c.rect(x0 + 1, g - 26, x1 - 1, g - 26, C(S, 5)); c.rect(x0 + 1, g - 25, x1 - 1, g - 25, C(S, 4)); c.rect(x0 + 1, g - 24, x1 - 1, g - 24, C(S, 1))
    slit(c, 23, g - 50); slit(c, 70, g - 50)
    c.put(lined(CREST, {'r': C('red', 2), 'R': C('red', 3), 'x': C('red', 1), 'w': C(P, 4)}), 42, g - 50)
    recode(c, S, 'keep')
    ink(c)
    flames = {}
    for k, x in (('flame', 25), ('flame2', 70)):              # a torch on each cheek
        c.rect(x - 1, g - 21, x + 1, g - 14, C(T, 2)); c.rect(x - 1, g - 21, x - 1, g - 14, C(T, 4)); c.rect(x - 2, g - 22, x + 2, g - 21, C('keep', 3))
        flames[k] = [x, g - 26]
        for a, b, w in ((g - 30, 1, 0), (g - 28, 2, 1), (g - 26, 3, 2), (g - 24, 2, 2)):
            for i in range(-w, w + 1):
                for j in (0, 1):
                    t = 4 - abs(i) - (b == 1)
                    c.dot(x + i, a + j, C('flame', max(1, t))); c.glow[a + j, x + i] = C('flame', max(2, t))
    return stand(c, 48, [4, 2], ('opening', 34, crown, 61, g), **flames)


# The far end of a gate's passage, 16 wide: the road going off between its verges, or a yard's flags, in the sun.
ROAD_OFF = '''
gggvg4r5r4gvgggg
gvgvg4r55r4gggvg
ggggv4r55r54gvgg
gvgg4r555r54ggvg
ggvg4r555r554gvg
vggv4r5555r54ggg
ggg4r55555r554gv
gvg4r55555r554gg
vg44r55555rr554v
gg4r5555555r554g
g44r5555555r5544
v44r5555555r5554
44r55555555rr554'''.split()
YARD_OFF = '''
3jbbbj4444jbb333
jjjbj44444jbbbbj
bbbjjjj4jjjjbbj3
b3bbj333jbb3jj33
3bbbj3bbj3bbbj33
jbbj3bbbj3bbbbj3
jjjj3bbbbj3bbbbj
44bj3bbbbjjbbbjj
444bjjbbjj4jjj33
b44bbjjjj444bj3b
bbbbbj3bbj44bjbb
bbbbj3bbbbjjj3bb
jbbjj3bbbbbj3bbb'''.split()
OFF = {'g': C('grass', 3), 'v': C('grass', 2), 'r': C('earth', 3), '4': C('earth', 4), '5': C('earth', 5)}
FLAGS = {'3': C('ash', 4), '4': C('ash', 3), 'b': C('ash', 3), 'j': C('ash', 1)}


def passage(crown, spring, beyond, sun, stone=S):
    """What lies under a gate's arch, as deep as its wall is thick: the vault going dark in steps, a jamb on each side, the floor the
    carts have worn, and what the far mouth shows (`beyond`, its letters `sun`). Whoever walks through stands before it: its foot is its far end."""
    c, yy, xx = canvas(96, 108)
    g, cx, deep = 100, 47.5, 16
    c.map(40, g - deep - len(beyond) + 1, beyond, sun)
    side, floor = np.full((c.h, c.w), -1), np.clip(g - yy, 0, deep)
    for d in range(deep + 1):                                 # the arch again and again, each a little further and smaller
        f = d / deep
        side[arched(c, cx, 13.5 - 5.5 * f, crown + 9 * f, spring + 5 * f, g)] = d
    near, on = (side >= 0) & (yy <= g), (floor < side) | (side == deep)
    wall, ground = near & ~on, near & on & (yy > g - deep)
    # its stones: the jamb on the left catches the day, the rest is in the shade, courses and joints told as far in as light goes
    a = np.degrees(np.arctan2(spring + 3 - yy, xx - cx)) % 360
    n = np.where(yy >= spring + 3, 30 + (yy - spring) // 5, (a / 180 * 9).astype(int))
    joint = (n != move(n, 1, 0)) | (n != move(n, 0, 1))
    c.fill(wall, 'ink', 0)
    c.fill(wall & (side < 10), S, 0)
    c.fill(wall & (side < 6), S, np.where(joint, 0, 1) + (xx < cx - 4) * (side < 5))
    # the floor: trodden earth, dark but where a mouth lets the day in, the far one's leaning as every shadow does
    far, bit = deep - floor, np.round((noise(c.h, c.w, 5, 41, 3) - .5) * 5)
    t = np.select([(far < 2 + (xx - cx + 8) / 5) & (xx > cx - 9 + far * 1.6), far + bit < 7, floor + bit < 4], [4, 2, 2], 1)
    for s in (-1, 1):                                         # and two ruts, closing in as they go
        x, sway = np.round(cx + s * (7.5 - 2.6 * floor / deep) + .4 * np.sin(yy / 2.)), noise(c.h, c.w, 9, 7 + s, 3)
        t = np.where((xx == x) | ((xx == x + 1) & (sway > .45)), t - 1, np.where((xx == x + 1 + (sway > .45)) & (sway > .3) & (t < 4), t + 1, t))
    c.fill(ground, 'earth', t)
    # its sill, hollowed by the same wheels
    for x0, x1 in ((34, 38), (39, 43), (44, 50), (51, 55), (56, 61)):
        worn = int(x0 in (39, 51))
        c.rect(x0, g - 2 + worn, x1, g - 1 + worn, C(S, 2)); c.rect(x0, g - 2 + worn, x1 - 1, g - 2 + worn, C(S, 4 - (x0 > 50))); c.dot(x1, g - 1 + worn, C(S, 1))
    if stone != S:
        recode(c, S, stone)
    c, about = done(c, 48)
    about['foot'][1] -= deep
    return c, dict(about, cells=[4, 1])


# other faces for the cells one sees most: two plain ones, then what happened there
FACES = [('rampart_10_b', 10, 1, True, None), ('rampart_10_c', 10, 2, True, None), ('rampart_10_ivy', 10, 1, True, 'ivy'), ('rampart_10_mended', 10, 2, True, 'mended'),
         ('rampart_10_chalk', 10, 0, True, 'chalk'), ('rampart_10_jackdaw', 10, 2, True, 'jackdaw'), ('rampart_10_slit', 10, 1, True, 'slit'),
         *(('rampart_10_banner_%s_%s' % flag, 10, 2, True, 'banner_%s_%s' % flag) for flag in ((cloth, device) for cloth in CLOTHS for device in DEVICES)), ('rampart_10_banner_sewn_wrong', 10, 2, True, 'banner_sewn_wrong'),
         ('rampart_10_banner_red_letter', 10, 2, True, 'banner_red_letter'), ('rampart_10_banner_sewn_wrong_letter', 10, 2, True, 'banner_sewn_wrong_letter'),
         ('rampart_5_landing', 5, 1, True, 'landing'), ('rampart_5_cat', 5, 1, True, 'cat'),
         *(('%s_5_%s' % (stone, kind or plain), 5, seed + first, stone == 'rampart', kind) for stone, first in (('rampart', 0), ('fort', 4))
           for plain, seed, kind in (('b', 1, None), ('c', 2, None), ('d', 3, None), ('', 2, 'head'), ('', 0, 'stay'), ('', 1, 'broken'), ('', 3, 'mended'), ('', 2, 'ivy'))),
         ('fort_10_b', 10, 4, False, None), ('fort_10_c', 10, 5, False, None), ('fort_10_arrows', 10, 4, False, 'arrows'), ('fort_10_crack', 10, 5, False, 'crack'), ('fort_10_slit', 10, 3, False, 'slit')]


def pieces():
    out = {}
    for name, n, seed, tiled, kind in [('rampart_%d' % n, n, 0, True, None) for n in range(16)] + [('fort_%d' % n, n, 3, False, None) for n in range(16)] + FACES:
        c = (rampart_down if n in (1, 4, 5) else rampart)(n, seed, tiled, kind)
        if not tiled:
            recode(c, S, 'keep')
        out[name] = (c, dict(foot=[c.w // 2, c.h - 1], cells=[1, 1]))
    out['tower'], out['tower_storks'], out['fort_tower'], out['wall_steps'] = tower(), tower(True), fort_tower(), steps()
    for state in ('shut', 'open', 'burnt'):
        out['gate_town_' + state] = gate(state)
    out['fort_gate_shut'], out['fort_gate_open'], out['gate_lamp'] = fort_gate(True), fort_gate(False), gate_lamp()
    out['gate_town_way'], out['fort_gate_way'] = passage(65, 76, ROAD_OFF, OFF), passage(66, 74, YARD_OFF, FLAGS, 'keep')
    return out


if __name__ == '__main__':
    H = os.path.dirname(os.path.abspath(__file__))
    im, x = Image.new('RGBA', (480, 110), (132, 185, 75, 255)), 4
    for n in ('gate_town_open', 'gate_town_burnt', 'fort_gate_shut', 'fort_gate_open', 'tower', 'fort_tower'):
        q = pieces()[n][0].image(); im.alpha_composite(q, (x, 108 - q.height)); x += q.width + 4
    big(im.convert('RGB'), 3).save(H + '/_look/walls.png')
