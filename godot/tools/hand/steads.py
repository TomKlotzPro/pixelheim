"""The five farms the dragon burnt north of the village, each as the fire left it and as the green takes it back (`_green`).
A farm is a ring of cells as ruins.py has it, in four pictures so that a hero walks in among them: what lies in it (`_floor`),
what stands on its three rows (`_back`, `_mid`, `_front`). `_home`: what somebody has put by the door since their keepsake came
home (progression.json's `remembers`). With them what stood round it: the cart, the paddock's fence, the orchard.
Run by itself: python steads.py"""
import sys
from ruins import *
from trees import burnt as dead, roots, trim
from trees import limb

RISE = 50


class Farm:
    """Its floor and its three rows, on canvases all one size. `col`: its door's column."""

    def __init__(self, wide, col, seed, green):
        self.floor, self.p = plot(wide, 3, RISE)
        c, p = self.floor, self.p
        c.flat = np.zeros((c.h, c.w), bool)
        c.dim = c.flat.copy()
        self.rows = [Cel(c.w, c.h) for _ in range(3)]
        self.mid, self.seed, self.green = p.door(col), seed, green
        self.foot = [p.top + 14, p.top + 30, p.y]

    def stand(self, row, draw, *a, low=0, deep=2, foot=None, **k):
        one = Cel(self.floor.w, self.floor.h)
        draw(one, *a, **k)
        cast(self.floor, one.a, low, deep, foot)
        one.outline()
        self.rows[row].put(one, 0, 0)

    def coals(self, x, y, big):
        """The last of the fire, seen from far at night."""
        coals(self.floor, (x, y, big))
        self.fire = [x + (4, 6, 8)[big], y - 1]

    def lay(self, draw, *a, low=2, **k):
        """What lies on the floor, and is walked over."""
        standing(self.floor, draw, *a, low=low, **k)

    def stones(self, row, tall, base=3):
        """Its footing on the ground plan `tall`."""
        shade = np.zeros_like(self.floor.flat)
        for k in range(1, int(tall.max()) + 1):
            shade |= move(tall >= k, round(k * SUN[0]), round(k * SUN[1]))
        dim(self.floor, shade)
        one = Cel(self.floor.w, self.floor.h)
        one.flat = one.dim = np.zeros_like(shade)
        top, face, _ = built(one, tall, self.seed + 31 + row)
        if self.green:  # moss where the rain lies
            one.fill(top & (noise(one.h, one.w, 5, self.seed + 33 + row, 3) > .46), 'moss', np.where(noise(one.h, one.w, 3, self.seed + 35, 2) > .5, 4, 3))
        else:  # and ash, where nobody sweeps it
            one.fill(top & (noise(one.h, one.w, 6, self.seed + 33 + row, 3) > .66), 'ash', 3)
        one.outline()
        self.rows[row].put(one, 0, 0)

    def pieces(self, name):
        p, green = self.p, '_green' if self.green else ''
        close(self.floor, p)
        apron(self)
        out = {name + '_floor' + green: cut(self.floor, p.foot, **({} if self.green else {'fire': self.fire}))}
        for row, part in enumerate(('back', 'mid', 'front')):
            out['%s_%s%s' % (name, part, green)] = cut(self.rows[row], [p.foot[0], p.top + 16 + 16 * row])
        return out


def cut(c, foot, **more):
    """(the cel cut to what is drawn, one empty pixel round it; where the middle of its row's foot is in it). What still glows
    in it has almost gone out."""
    alive = c.glow >= 0
    c.c, c.glow = np.where(alive, shift(c.c, -1), c.c), np.where(alive, shift(c.glow, -1), c.glow)
    ys, xs = np.nonzero(c.a)
    x, y = int(xs.min()) - 1, int(ys.min()) - 1
    out = Cel(int(np.ptp(xs)) + 3, int(np.ptp(ys)) + 3)
    out.put(c, -x, -y)
    return out, {'foot': [foot[0] - x, foot[1] - y], **{k: [v[0] - x, v[1] - y] for k, v in more.items()}}


def footing(f, row, runs):
    """The ground plan of a row's stones: `runs` [(x0, x1, y0, y1, points)…], each a stretch of wall and its heights along it."""
    c = f.floor
    tall = np.zeros((c.h, c.w), int)
    for i, (x0, x1, y0, y1, points) in enumerate(runs):
        h = steps_of(c.w, f.seed + 5 * row + i, points, 1)
        across = (np.arange(c.w) >= x0) & (np.arange(c.w) <= x1)
        tall[y0:y1 + 1] = np.where(across, np.maximum(tall[y0:y1 + 1], h), tall[y0:y1 + 1])
    f.stones(row, tall)


def boards_(f, spill, seed, litter='blackstraw'):
    """The floor: boards burnt black, the ash the wind has laid in its corners, what is left of the roof. `spill`: (x, y, rx, ry)…,
    where it has gone out over the land."""
    c, p = f.floor, f.p
    yy, xx = grid_of(c)
    rag = noise(c.h, c.w, 5, seed, 4) - .5
    m = (xx >= p.x0 + 4) & (xx <= p.x1 - 4) & (yy >= p.top + 9) & (yy <= p.y - 2)
    for x, y, rx, ry in spill:
        m |= np.hypot((xx - x) / rx, (yy - y) / ry) + rag * 1.1 < 1
    row = (yy - p.top) % 5
    cuts = rng(seed + 1).integers(0, 26, 40)[np.clip((yy - p.top) // 5, 0, 39)]
    c.fill(m, 'char', np.where((row == 4) | ((xx + cuts) % 26 == 0), 0, 1))
    c.shade(m & (row == 0) & (noise(c.h, c.w, 9, seed + 2, 5) > .52), 1)
    drift = .7 * noise(c.h, c.w, 15, seed + 3, 7) + .3 * noise(c.h, c.w, 5, seed + 4, 3)
    side = np.minimum(np.minimum(xx - p.x0, p.x1 - xx), 14) / 14
    ash = m & (drift - .1 * side > .4)
    c.fill(ash, 'ash', tidy(np.where(move(ash, 1, 1) & ash, 2, 3), ash, 1))
    c.shade(move(ash, 0, 1) & m & ~ash, -1)
    # the roof, come down with everything else: straw, in black locks that kept their comb
    g = rng(seed + 6)
    ys, xs = np.nonzero(m & (noise(c.h, c.w, 11, seed + 7, 6) > .56))
    for k in g.permutation(len(xs))[:9]:
        x, y = int(xs[k]), int(ys[k])
        for j, (dx, n) in enumerate(((1, 5), (0, 7), (2, 6))):
            for i in range(n):
                if m[min(y + j, c.h - 1), min(x + dx + i, c.w - 1)]:
                    c.dot(x + dx + i, y + j, C(litter, (3, 2, 1)[j] - (i > n - 3 and j < 2)))
    c.flat = m & c.a
    return m


def tuft(c, x, y, seed, tall=6, ramp='grass', n=5):
    """Blades from one root, `y` its row: the middle ones the tallest, each leaning its own way."""
    g = rng(seed)
    for i in range(n):
        u = i - (n - 1) / 2
        h = max(2, round(tall * (1 - .16 * abs(u)) + g.integers(-1, 2)))
        for j in range(h):
            c.dot(round(x + u + u * .45 * (j / h) ** 2 * 2), y - j, C(ramp, min(4, 1 + (j > 0) + (j > h * .55) + (i < n / 2 and j > h * .3))))


def turf(f, seed, share=.5, flowers=5):
    """Grass come up between the boards: thick along the walls, where the rain runs down; a flower where one has room."""
    c, p = f.floor, f.p
    yy, xx = grid_of(c)
    m = c.flat
    out = np.maximum(np.maximum(p.x0 + 4 - xx, xx - p.x1 + 4), 0) / 14
    near = np.minimum(np.minimum(np.abs(xx - p.x0 - 4), np.abs(p.x1 - 4 - xx)), np.minimum(yy - p.top - 9, p.y - 2 - yy)) / 12
    n = .6 * noise(c.h, c.w, 8, seed, 5) + .4 * noise(c.h, c.w, 3, seed + 1, 2)
    grass = tidy((m & (n - .2 * np.clip(near, -1, 1) - .3 * out > .92 - share)).astype(int), m, 2).astype(bool) & m
    c.fill(grass, 'grass', tidy(np.where(n > .56, 2, 1), grass, 2))
    c.shade(move(grass, 0, 1) & m & ~grass, -1)
    c.flat = c.flat | grass
    g = rng(seed + 2)
    ys, xs = np.nonzero(grass)
    roots_ = sorted((int(ys[k]), int(xs[k])) for k in g.permutation(len(xs))[:len(xs) // 11])
    for i, (y, x) in enumerate(roots_):
        tuft(c, x, y, seed + i, int(g.integers(3, 7)), n=int(g.integers(3, 6)))
    for y, x in [roots_[k] for k in g.permutation(len(roots_))[:flowers]]:
        ramp = ('plaster', 'amber', 'petal')[int(g.integers(3))]
        c.map(x - 1, y - 7, ['.a.', 'aba', '.a.', '.g.', '.g.', '.g.'], {'a': C(ramp, 4), 'b': C('amber', 3 if ramp != 'amber' else 1), 'g': C('leaf', 3)})


def lime(c, x0, x1, foot, points, seed, hole=None, ramp='plaster', warm=3):
    """What is left of a wall of lime on its laths: torn along its top, black where the smoke went up it. `hole`: its window
    (x, y, w, h), clear, its frame burnt."""
    yy, xx = grid_of(c)
    h = np.interp(np.arange(c.w), [a for a, _ in points], [b for _, b in points]) + (noise(c.h, c.w, 4, seed, 4)[0] - .5) * 5
    m = (xx >= x0) & (xx <= x1) & (yy <= foot) & (yy > foot - h[None, :])
    c.fill(m, 'char', np.where((foot - yy) % 3 == 0, 0, 2))  # its laths
    skin = m & (yy > foot - h[None, :] + 1 + 5 * noise(c.h, c.w, 6, seed + 1, 5)) & (noise(c.h, c.w, 7, seed + 2, 5) > .24)
    lay(c, skin, lambda o: wall(o, x0, foot - 60, x1, foot, seed + 3, 0, ramp, warm))
    c.shade(skin & ~move(skin, 1, 0) & move(m, 1, 0), 1)
    up = noise(c.h, c.w, 5, seed + 4, 10) - (yy - foot + h[None, :]) / 30
    c.shade(skin & (up > .16), -1); c.shade(skin & (up > .42), -1)
    c.shade(skin & (yy > foot - 2), -1)
    if hole:
        x, y, w, high = hole
        c.shade(m & (np.abs(xx - x - w / 2) < w / 2 + 1 - (y - yy) * .2) & (yy < y - 1) & (yy > y - 9), -1)
        c.c[y - 2:y + high, x - 1:x + w + 1] = -1
        for a, b, e, g_, t in ((x - 2, y - 2, x + w + 1, y - 1, 2), (x - 2, y, x - 1, y + high, 3), (x + w, y, x + w + 1, y + high, 0), (x - 3, y + high, x + w + 2, y + high + 1, 4), (x - 3, y + high + 1, x + w + 2, y + high + 1, 1)):
            c.rect(a, b, e, g_, C('char', t))
        c.rect(x + w // 2, y, x + w // 2, y + 3, C('char', 2)); c.rect(x + w // 2, y + high - 2, x + w // 2, y + high - 1, C('char', 2))
        c.c[y:y + high, x:x + w] = np.where(c.c[y:y + high, x:x + w] // 8 == RAMP['char'], c.c[y:y + high, x:x + w], -1)


def breast(c, x, foot, top, seed, wide, stack, kettle):
    """The chimney, cold."""
    fireplace(c, x, foot, top, seed, wide, stack, kettle, True, cold=True)


def ivy(c, m, x, foot, top, seed, wide=5, lean=0):
    """Up the stone from its root at `x`: two stems, their leaves thick below and few at the top."""
    g = rng(seed)
    n = foot - top
    for k in range(n):
        u = k / n
        cx = x + lean * u + 2.2 * np.sin(k / 6 + seed)
        for _ in range(3 if u < .6 else 2):
            if g.random() < 1 - .5 * u:
                dx, dy = int(round(cx + g.normal(0, wide * (1 - .62 * u) * .5))), foot - k + int(g.integers(-1, 2))
                if 0 <= dx < c.w - 1 and m[min(dy, c.h - 1), dx]:
                    t = int(g.choice([2, 3, 3, 4, 5]))
                    c.dot(dx, dy, C('leaf', t)); c.dot(dx + 1, dy, C('leaf', t - 1)); c.dot(dx, dy + 1, C('leaf', max(1, t - 2)))


NEST = ['.a.a.b..a.', 'abababbab.', '.bcbcbcbca', '..bccbcb..', '...cccc...']
BIRD = ['..bb...', '.bkbb..', 'obrbbb.', '.rrrbbb', '..rrbb.', '...l...']


def nest(c, x, y, back='timber', breast_='hair'):
    """On the stump of a stud, `y` the row it sits on. Somebody has moved in."""
    c.map(x - 5, y - 4, NEST, {'a': C('straw', 3), 'b': C('straw', 1), 'c': C('timber', 1)})
    c.map(x - 3, y - 9, BIRD, {'b': C(back, 2), 'k': INK, 'o': C('amber', 3), 'r': C(breast_, 2 if breast_ == 'hair' else 4), 'l': C('timber', 1)})


def sprigs(c, x, foot, seed, ramp='red'):
    """What seeded itself in the hearth: a tuft and three tall flowers."""
    g = rng(seed)
    for i in range(-6, 7):
        for j in range(int(g.integers(1, 5))):
            c.dot(x + i, foot - j, C('leaf', 3 + (j > 1)))
    for i, h in ((-4, 8), (0, 12), (4, 9)):
        for j in range(h):
            c.dot(x + i, foot - j, C('leaf', 3))
        c.map(x + i - 1, foot - h - 2, ['.a.', 'aba', '.a.'], {'a': C(ramp, 4 if ramp != 'red' else 3), 'b': C('amber', 4)})
        c.dot(x + i + 1, foot - h // 2, C('leaf', 4))


# ---- the five


def apron(f):
    """Where the house meets the land: the soot and splinters blown out of it, or the grass it has let out. `f.floor` gets a
    few rows more to hold it."""
    c, p = f.floor, f.p
    big = Cel(c.w, c.h + 10)
    big.put(c, 0, 0)
    big.flat = np.zeros((big.h, big.w), bool)
    yy, xx = grid_of(big)
    dx = np.maximum(np.maximum(p.x0 + 1 - xx, xx - p.x1 + 1), 0)
    dy = np.maximum(np.maximum(p.top + 12 - yy, yy - p.y), 0)
    rag = .65 * noise(big.h, big.w, 9, f.seed + 70, 6) + .35 * noise(big.h, big.w, 3, f.seed + 71, 2)
    edge = np.minimum(np.minimum(xx, big.w - 1 - xx), big.h - 1 - yy) > 1
    reach = 26 * (rag - (.4 if f.green else .28))
    near = np.hypot(dx, dy * 1.25)
    m = (near > 0) & (near < reach) & edge & ~big.a
    m = tidy(m.astype(int), np.ones_like(m), 3).astype(bool) & ~big.a
    g = rng(f.seed + 72)
    ys, xs = np.nonzero(m)
    spots = [(int(xs[k]), int(ys[k])) for k in g.permutation(len(xs))[:len(xs) // (13 if f.green else 40)]]
    if f.green:
        big.fill(m, 'grass', tidy(np.where(rag > .62, 2, 1), m, 2))
        for i, (x, y) in enumerate(sorted(spots, key=lambda q: q[1])):
            tuft(big, x, min(y, big.h - 3), f.seed + 80 + i, int(g.integers(3, 6)), n=int(g.integers(3, 6)))
    else:
        big.fill(m, 'ashfield', np.where(near < reach * .55, 1, 2))
        for x, y in spots:
            n = int(g.integers(2, 5))
            for i in range(n):
                x1, y1 = x + i, y + (i * (1 if n % 2 else -1)) // 2
                if m[min(y1, big.h - 1), min(x1, big.w - 1)]:
                    big.dot(x1, y1, C('char', 1 if i else 3))
    f.floor = big


def shut(f, name, home, row=2):
    """The farm's pictures, its foot in the ground, and what is put by its door or on its hearth (`home`, among
    what stands on `row`: `off`, how far its foot is from that row's middle)."""
    front, door = f.rows[2], (f.mid - 9, 0, f.mid + 8, 0)
    rooted(front, f.p.y, f.seed + 60, door, 'grass' if f.green else 'ashfield', .5, 6 if f.green else 3)
    out = f.pieces(name)
    if f.green:
        one = Cel(f.floor.w, f.floor.h)
        home(one, f)
        one.outline()
        ys, xs = np.nonzero(one.a)
        x, y = int(xs.min() + xs.max() + 1) // 2, int(ys.max()) + 1
        cel, facts = cut(one, [x, y])
        out[name + '_home'] = cel, dict(facts, row=row, off=[x - f.p.foot[0], y - f.p.top - 16 - 16 * row])
    return out


def on(f, row, *a):
    """Something small set on what stands there already, in its own outline."""
    one = Cel(f.floor.w, f.floor.h)
    one.map(*a)
    one.outline()
    f.rows[row].put(one, 0, 0)


def studs(f, *at):
    """The frame's timbers, each burnt to its own height: (row, x, y, h, wide, which way a brace still holds, how many of its
    cracks are alive). Silver once the rain has had them a year: nothing glows, and the char has come off the near side."""
    for i, (row, x, y, h, wide, way, hot) in enumerate(at):
        f.stand(row, stump, x, y, h, f.seed + 40 + i, wide, 0, 0 if f.green else hot, way)
        if f.green:
            one = f.rows[row]
            m = np.zeros_like(one.a)
            m[max(0, y - h):y + 1, x:x + wide - 2] = True
            m &= one.c // 8 == RAMP['char']
            one.c = np.where(m & (one.c % 8 > 0), C('drift', 0) + one.c % 8 - 1 + (one.c % 8 > 2), one.c)


CHURN = '''
...kkk....
..aabbbc..
..kkkkkk..
..abbbbc..
.kaabbbck.
k.aabbbc.k
k.aabbbc.k
.kaabbbck.
..kkkkkk..
.aabbbbbc.
.aabdbbbc.
.aabddbbc.
.aabbbbbc.
.kkkkkkkk.
..bbbbbc..'''.split()
MILKING = ['.aaaaaa.', 'aabbbbbc', '.cccccc.', '.b.bb.c.', '.b..b.c.', 'b...b..c']
CHEESES = '''
.aaaaa...aaaaa..........
aaaaaaa.aaaaaaa...aaa...
bbbbbbb.bbbbbbb.aabbbba.
bbbbbbc.bbbbbbcabbbbbbbb
.bbbcc...bbbcc.bbbcbbbcb
...............bb..bb..b
...............b...bb...
...................b....
...................c....'''.split()
BELL = ['.k.', 'aab', 'abb', 'aab', '.c.']
BOARD = ['wwwwwwwwwwwww', 'wbbbbbbbbbbbd', 'wbaabbababbbd', 'wbababaababbd', 'wbbbbbbbbbbbd', 'wbbabaaaabbbd', 'wbbaaaaaabbbd', 'wbbbabbabbbbd', 'ddddddddddddd']


def bram(green):
    """The cowman's. Three cheeses on the mantel, and the third has gone for a walk; the milking stool still by the churn."""
    f = Farm(4, 1, 1201, green)
    p, T, foot = f.p, f.p.top, f.foot[0]
    boards_(f, [(21, T + 9, 15, 10), (f.mid, p.y - 4, 12, 7)], 1202)
    if green:
        turf(f, 1203)
    else:
        f.coals(32, T + 40, 0)
    f.lay(fallen, 17, T + 13, 43, T + 27, 1205, 5, 0)
    footing(f, 0, [(29, 75, foot - 4, foot, [(29, 5), (36, 8), (46, 7), (66, 8), (75, 12)])])
    f.stand(0, lime, 30, 46, foot - 5, [(30, 9), (35, 22), (46, 30)], 1204, (34, foot - 23, 9, 10))
    f.stand(0, breast, 47, foot, T - 32, 1206, 24, 12, False)
    on(f, 0, 47, foot - 26, CHEESES, {'a': C('oldgold', 4), 'b': C('oldgold', 3), 'c': C('oldgold', 2)})
    footing(f, 1, [(12, 18, T + 18, p.y - 6, [(12, 8), (18, 8)]), (69, 75, foot + 1, p.y - 6, [(69, 7), (75, 7)])])
    f.stand(1, Cel.map, 45, T + 16, CHURN, {'a': C('hagash', 5), 'b': C('hagash', 3), 'c': C('hagash', 2), 'k': C('hagash', 1), 'd': C('hagash', 1)})
    f.stand(1, Cel.map, 57, T + 25, MILKING, {'a': C('oak', 4), 'b': C('oak', 2), 'c': C('oak', 1)})
    footing(f, 2, [(12, 27, p.y - 5, p.y, [(12, 9), (20, 8), (27, 6)]), (45, 75, p.y - 5, p.y, [(45, 7), (56, 9), (66, 5), (75, 8)])])
    studs(f, (0, 70, foot + 1, 43, 6, 0, 1), (2, 12, p.y - 2, 24, 6, 0, 0), (2, 70, p.y - 2, 16, 6, 0, 0), (2, 25, p.y, 31, 4, 1, 0), (2, 44, p.y, 27, 4, 0, 0))
    f.rows[0].map(71, foot - 20, BELL, {'k': INK, 'a': C('oldgold', 4), 'b': C('oldgold', 2), 'c': C('oldgold', 1)})
    if green:
        ivy(f.rows[0], f.rows[0].a, 50, foot + 2, T - 26, 1207, 7, 4)
        sprigs(f.rows[0], 59, foot + 2, 1208)
        nest(f.rows[0], 72, foot - 41)
        ivy(f.rows[2], f.rows[2].a, 15, p.y, p.y - 20, 1209, 6)
    return shut(f, 'bram', lambda c, f: c.map(22, p.y - 25, BOARD, {'w': C('oak', 4), 'b': C('oak', 1), 'd': C('oak', 0), 'a': C('plaster', 4)}))


ANVILS = '''
........aaaaaaaaaa..........
aaaaaaaaaaaaaaaaab..........
.bbbbaabbbbbbbbbbb..........
...bbbbbbbbbbbbcc...........
......bbbbbbbcc.............
.......abbbcc.......aaaaa...
......aabbbbcc....aaaaaaab..
....aabbbbbbbccc...bbabbbb..
...wwwwwwwwwwwwww....abbc...
...wvwwvvvvvvvvuu...aabbbc..
...wvvvvvvvvvvvuu...wwwwww..
...wwvvvvvvvvvuuu...wvvvvu..
...wvvvvvvvvvvvuu...wvvvvu..
...uuuuuuuuuuuuuu...uuuuuu..'''.split()


def hilda(green):
    """The smith's child's: her mother's anvil, and beside it one her own size."""
    f = Farm(4, 1, 1221, green)
    p, T, foot = f.p, f.p.top, f.foot[0]
    boards_(f, [(20, T + 9, 14, 10), (f.mid, p.y - 4, 12, 7)], 1222, 'tar')
    if green:
        turf(f, 1223)
    else:
        f.coals(18, T + 14, 0)
    footing(f, 0, [(30, 75, foot - 5, foot, [(30, 8), (34, 17), (41, 21), (48, 12), (70, 16), (75, 22)])])
    f.stand(0, breast, 43, foot, T - 25, 1226, 30, 17, False)
    for x in (47, 54, 61):  # three shoes over the forge, as anywhere
        on(f, 0, x, foot - 28, SHOE, {'a': C('hagash', 5), 'b': C('hagash', 3)})
    f.stand(0, fallen, 45, foot - 27, 24, T + 27, 1225, 5, 0 if green else 1)
    footing(f, 1, [(12, 18, T + 18, p.y - 6, [(12, 10), (18, 10)]), (69, 75, foot + 1, p.y - 6, [(69, 12), (75, 12)])])
    f.stand(1, Cel.map, 43, T + 17, ANVILS, {'a': C('hagash', 6), 'b': C('hagash', 3), 'c': C('hagash', 2), 'w': C('oak', 3), 'v': C('oak', 1), 'u': C('oak', 0)})
    footing(f, 2, [(12, 27, p.y - 5, p.y, [(12, 11), (20, 11), (27, 9)]), (45, 75, p.y - 5, p.y, [(45, 9), (52, 6), (62, 5), (70, 9), (75, 11)])])
    studs(f, (2, 12, p.y - 2, 32, 6, 0, 0), (2, 24, p.y, 22, 4, 0, 0), (2, 44, p.y, 33, 4, -1, 0), (0, 71, foot, 30, 5, 0, 0))
    if green:
        ivy(f.rows[0], f.rows[0].a, 68, foot + 2, T - 18, 1227, 8, -6)
        sprigs(f.rows[0], 57, foot + 2, 1228, 'lilac')
        nest(f.rows[2], 14, p.y - 33, 'silver', 'plaster')
        ivy(f.rows[2], f.rows[2].a, 70, p.y, p.y - 10, 1229, 8)
    return shut(f, 'hilda', lambda c, f: c.map(43, p.y - 24, ['.aa...', 'aa..a.', 'aa..aa', 'ab..ab', 'aabab.', '.abb..'], {'a': C('silver', 4), 'b': C('silver', 2)}))


TABLE = '''
......kk..............
.aabb.k..aabb...aab...
.bbbb.k..bbbb...bbb...
wwwwwwwwwwwwwwwwwwwww.
wwwwwwwwwwwwwwwwwvvvvu
.vvvvvvvvvvvvvvvvvuuu.
..wu..............wu..
..wu..............wu..
..wu..............wu..
..wuuuuuuuuuuuuuuuwu..
..wu..............wu..
..wu...............u..'''.split()


def sela(green):
    """The innkeeper's mother's: the great pot on its hook, and the table laid, a bowl each and the ladle standing in hers."""
    f = Farm(5, 2, 1241, green)
    p, T, foot = f.p, f.p.top, f.foot[0]
    boards_(f, [(84, T + 14, 14, 15), (f.mid, p.y - 4, 12, 7)], 1242)
    if green:
        turf(f, 1243, flowers=7)
    else:
        f.coals(66, T + 38, 1)
    footing(f, 0, [(12, 74, foot - 4, foot, [(12, 14), (22, 9), (36, 8), (66, 8), (74, 5)])])
    f.stand(0, lime, 17, 37, foot - 5, [(17, 31), (27, 34), (32, 25), (37, 27)], 1244, (21, foot - 25, 11, 12))
    f.stand(0, breast, 38, foot, T - 36, 1246, 30, 15, 'stone')
    f.stand(0, fallen, 68, foot - 31, 88, T + 29, 1245, 5, 0 if green else 1)
    footing(f, 1, [(12, 18, foot + 1, p.y - 6, [(12, 10), (18, 10)]), (85, 91, T + 34, p.y - 6, [(85, 5), (91, 5)])])
    for x, y, w, h, t in ((80, T + 12, 7, 5, 3), (89, T + 17, 6, 4, 2), (76, T + 21, 5, 3, 3), (92, T + 27, 5, 4, 3), (84, T + 32, 8, 5, 3)):
        boulder(f.floor, x, y, w, h, t)
    f.stand(1, Cel.map, 24, T + 19, TABLE, {'w': C('char', 3), 'v': C('char', 1), 'u': C('char', 0), 'a': C('umber', 4), 'b': C('umber', 2), 'k': C('oak', 4)})
    footing(f, 2, [(12, 43, p.y - 5, p.y, [(12, 10), (24, 6), (34, 8), (43, 7)]), (61, 91, p.y - 5, p.y, [(61, 8), (72, 9), (80, 5), (91, 9)])])
    studs(f, (0, 12, foot + 1, 44, 6, 0, 1), (2, 86, p.y - 2, 27, 6, 0, 0), (2, 12, p.y - 2, 15, 6, 0, 0), (2, 41, p.y, 27, 4, 0, 0), (2, 60, p.y, 27, 4, 0, 0))
    f.stand(2, fallen, 38, p.y - 29, 66, p.y - 26, 1247, 4, 0)  # the one lintel that never came down
    if green:
        ivy(f.rows[0], f.rows[0].a, 41, foot + 2, T - 30, 1248, 8, 6)
        sprigs(f.rows[0], 63, foot + 3, 1249)
        nest(f.rows[0], 14, foot - 42)
        ivy(f.rows[2], f.rows[2].a, 88, p.y, p.y - 22, 1250, 7)
    return shut(f, 'sela', lambda c, f: c.map(62, foot - 6, ['.....ww..', '.....wnw.', 'aaaaawww.', 'saaaaaaab', '.saaaaab.', '.saaaaab.', '.saaaaab.', '..aaaab..', '..b..b...'], {'a': C('copper', 3), 's': C('copper', 5), 'b': C('copper', 1), 'w': C('plaster', 5), 'n': C('plaster', 1)}), 0)


CAULDRON = '''
....kkkkkkk.....
..kkaaaaaaakk...
.kaaggggggaaak..
kkaaaaaaaaaaakk.
.akkkkkkkkkkkb..
aabkkkkkkkkkkbb.
abbkkkkkkkkkkkb.
abkkkkkakkkkkkb.
abkkkkkkakkkkbb.
.bbkkkkakkkkbb..
..bbbkkkkkbbb...
..bb.bbbbb.bb...
..b.........b...
.bb.........bb..'''.split()
BUNDLE = ['.k.', '.k.', 'bkb', 'aba', 'aab', 'bab', 'a.a', '..a']


def vex(green):
    """The herb woman's: her bunches still tied in their row, burnt to the stalk, and not one out of its order."""
    f = Farm(4, 1, 1261, green)
    p, T, foot = f.p, f.p.top, f.foot[0]
    boards_(f, [(20, T + 9, 14, 10), (f.mid, p.y - 4, 12, 7)], 1262)
    if green:
        turf(f, 1263, .56, 8)
    else:
        f.coals(30, T + 24, 0)
    footing(f, 0, [(29, 75, foot - 4, foot, [(29, 6), (40, 8), (50, 8), (75, 9)])])
    f.stand(0, lime, 30, 50, foot - 5, [(30, 17), (38, 28), (44, 24), (50, 18)], 1264, None, 'canvas')
    f.rows[0].put(shelved(f, 31, foot - 14, 18), 0, 0)
    f.stand(0, breast, 50, foot, T - 38, 1266, 26, 11, False)
    f.lay(fallen, 18, T + 27, 43, T + 17, 1265, 4, 0)
    footing(f, 1, [(12, 18, T + 18, p.y - 6, [(12, 7), (18, 7)]), (69, 75, foot + 1, p.y - 6, [(69, 9), (75, 9)])])
    f.stand(1, Cel.map, 45, T + 16, CAULDRON, {'k': C('blackiron', 1), 'a': C('blackiron', 3), 'b': C('blackiron', 0), 'g': C('fen', 3)})
    footing(f, 2, [(12, 27, p.y - 5, p.y, [(12, 8), (20, 6), (27, 8)]), (45, 75, p.y - 5, p.y, [(45, 5), (56, 4), (66, 6), (75, 9)])])
    studs(f, (2, 12, p.y - 2, 19, 6, 0, 0), (2, 24, p.y, 29, 4, 0, 0), (2, 44, p.y, 36, 4, 0, 0), (2, 71, p.y - 1, 33, 5, 0, 1))
    for i, x in enumerate((55, 60, 66, 71)):
        f.rows[0].map(x, foot - 16, BUNDLE, {'k': C('straw', 1), 'a': C('blackstraw', 4), 'b': C('blackstraw', 2)}, flip=i % 2 == 1)
    if green:
        ivy(f.rows[0], f.rows[0].a, 72, foot + 2, T - 26, 1268, 7, -8)
        sprigs(f.rows[0], 63, foot + 3, 1269, 'lilac')
        nest(f.rows[2], 45, p.y - 35, 'woad', 'amber')
        ivy(f.rows[2], f.rows[2].a, 14, p.y, p.y - 17, 1270, 6)
    return shut(f, 'vex', herbs)


def shelved(f, x, y, wide):
    """Her shelf, on a cel of its own: the jars that held, and one that ran."""
    one = Cel(f.floor.w, f.floor.h)
    c = one
    c.rect(x, y, x + wide - 1, y + 1, C('char', 2)); c.rect(x, y, x + wide - 1, y, C('char', 4)); c.rect(x, y + 2, x + wide - 1, y + 2, C('char', 0))
    for k, ramp, h in ((1, 'moss', 6), (6, 'umber', 4), (13, 'woad', 5)):
        c.rect(x + k, y - h, x + k + 3, y - 1, C(ramp, 2)); c.rect(x + k, y - h, x + k, y - 1, C(ramp, 4)); c.rect(x + k + 3, y - h, x + k + 3, y - 1, C(ramp, 1)); c.rect(x + k, y - h - 1, x + k + 3, y - h - 1, C('oak', 2))
    c.map(x + 9, y - 2, ['.aa.', 'aabb', '.bb.', '..b.', '..b.'], {'a': C('amber', 3), 'b': C('amber', 1)})
    return one


def herbs(c, f):
    """In a row by the door, each with its label; all the labels say the same."""
    y = f.p.y
    for i, (x, ramp, top) in enumerate(((47, 'leaf', 6), (54, 'moss', 8), (61, 'leaf', 5), (68, 'grass', 7))):
        c.rect(x, y - 4, x + 5, y, C('umber', 2)); c.rect(x, y - 4, x + 5, y - 4, C('umber', 4)); c.rect(x + 5, y - 3, x + 5, y, C('umber', 1))
        c.rect(x + 1, y - 2, x + 3, y - 1, C('plaster', 5))
        g = rng(1280 + i)
        for k in range(6):
            h = int(g.integers(3, top + 1))
            for j in range(h):
                c.dot(x + k + (j > 3) * (k > 3) - (j > 3) * (k < 2), y - 5 - j, C(ramp, 2 + (j > 1) + (j == h - 1)))
        if i in (1, 3):
            c.dot(x + 2, y - 5 - top, C('lilac', 3)); c.dot(x + 3, y - 4 - top, C('lilac', 2)); c.dot(x + 2, y - 4 - top, C('lilac', 2))


LOOM = '''
.k................k.
.wwwwwwwwwwwwwwwwwu.
.wuuuuuuuuuuuuuuuwu.
.wu.t.t.t.t.t.t..wu.
.wu.t.t.t.t.t.t.twu.
.wu.t.t.t.t..kt.twu.
.wu.t.t.t.tkkbb.twu.
.wu.t.t.kkkbbbbkkwu.
.wukkkkkaabaabaabwu.
.wuaabaabaabaabaabu.
.wubbbbbbbbbbbbbbbu.
.wuccccccccccccccwu.
.wubbbbbbbbbbbbbbwu.
.wuaabaabaabaabaawu.
.wwwwwwwwwwwwwwwwwu.
.wuuuuuuuuuuuuuuuwu.
.wu..............wu.
.wu..............wu.
wwuu............wwuu'''.split()
TALL_BOOT = ['aab.', 'aab.', 'abb.', 'abb.', 'aabb.', 'abbbb', 'ccccc']
LOW_BOOT = ['aab.', 'abb.', 'aabb', 'cccc']


def ana(green):
    """Her mother's loom with the last cloth on it; by the door a boot for every foot in the house, and a place where a pair is missing."""
    f = Farm(4, 1, 1281, green)
    p, T, foot = f.p, f.p.top, f.foot[0]
    boards_(f, [(19, T + 9, 14, 10), (f.mid, p.y - 4, 12, 7)], 1282)
    if green:
        turf(f, 1283)
    else:
        f.coals(22, T + 40, 0)
    footing(f, 0, [(28, 75, foot - 4, foot, [(28, 7), (52, 8), (60, 9), (75, 7)])])
    f.stand(0, breast, 29, foot, T - 27, 1286, 24, 13, 'oldcopper')
    f.stand(0, lime, 54, 71, foot - 5, [(54, 23), (60, 33), (66, 30), (71, 21)], 1284, (58, foot - 26, 9, 11))
    f.lay(fallen, 15, T + 19, 36, T + 30, 1285, 5, 0)
    footing(f, 1, [(12, 18, T + 18, p.y - 6, [(12, 6), (18, 6)]), (69, 75, foot + 1, p.y - 6, [(69, 8), (75, 8)])])
    f.stand(1, Cel.map, 45, T + 11, LOOM, {'k': C('char', 1), 'w': C('oak', 3), 'u': C('oak', 1), 't': C('canvas', 3), 'a': C('woad', 2), 'b': C('canvas', 4), 'c': C('madder', 2)})
    footing(f, 2, [(12, 27, p.y - 5, p.y, [(12, 7), (20, 9), (27, 7)]), (45, 75, p.y - 5, p.y, [(45, 8), (60, 9), (75, 8)])])
    studs(f, (0, 70, foot + 1, 38, 6, 0, 0), (2, 12, p.y - 2, 28, 6, 0, 0), (2, 25, p.y, 24, 4, 0, 0), (2, 44, p.y, 30, 4, 1, 0), (2, 70, p.y - 2, 20, 6, 0, 1))
    leather = {'a': C('boot', 3), 'b': C('boot', 2), 'c': C('boot', 0)}
    for x, rows in ((49, TALL_BOOT), (54, TALL_BOOT), (64, LOW_BOOT), (68, LOW_BOOT)):
        on(f, 2, x, p.y - len(rows) + 1, rows, leather)
    if green:
        ivy(f.rows[0], f.rows[0].a, 32, foot + 2, T - 20, 1287, 7, 3)
        sprigs(f.rows[0], 41, foot + 2, 1288)
        nest(f.rows[2], 72, p.y - 21, 'oak', 'plaster')
        ivy(f.rows[2], f.rows[2].a, 15, p.y, p.y - 24, 1289, 6)
    return shut(f, 'ana', lambda c, f: c.map(58, p.y - 14, ['..p.p..', '.ppopp.', '..ppp..', '...g...', '.g.g...', '..gg.g.', '...gg..', '.aab...', '.aab...', '.abb...', '.abb...', '.aabb..', '.abbbb.', '.ccccc.'], {'p': C('petal', 3), 'o': C('amber', 4), 'g': C('leaf', 3), 'a': C('moss', 4), 'b': C('moss', 2), 'c': C('moss', 0)}))


# ---- round them


RAILS = {  # a paddock's cell: its post's height, where its two rails run from and to (None: burnt through)
    'a': (14, ((0, 9, 15, 9), (0, 4, 15, 5))), 'b': (10, ((0, 9, 5, 8), (0, 5, 15, 4))), 'c': (15, ((6, 9, 15, 9), (0, 4, 15, 4))), 'd': (7, ((0, 9, 15, 5), (0, 4, 15, 4)))}


def rails(green):
    """The paddock's fence, a post a cell, its rails running on into the next one's; and what fell of it."""
    out, tail = {}, '_green' if green else ''
    for k, (name, (high, runs)) in enumerate(RAILS.items()):
        c = Cel(26, 28)
        g = 24
        for x0, y0, x1, y1 in runs:
            for i, t in enumerate((3, 1, 0)):  # burnt to a point where it stops short of the next cell
                c.line(5 + x0 + (x0 > 0) * (i % 2), g - y0 - 2 + i, 5 + x1 - (x1 < 15) * i, g - y1 - 2 + i, C('char', t))
        one = Cel(26, 28)
        stump(one, 10, g, high + 4, 1310 + k, 5, 0, 1 if k == 1 and not green else 0)
        if green:
            one.c = np.where((one.c // 8 == RAMP['char']) & (one.c % 8 > 0), C('drift', 0) + one.c % 8, one.c)
        one.outline(); c.outline(); c.put(one, 0, 0)
        c.c[:, :5] = c.c[:, 21:] = -1  # its rails end where the next cell's begin
        if green:
            for i in range(3 - k % 2):
                tuft(c, 8 + 4 * i + k % 3, g + 1, 1320 + 7 * k + i, 5 - i % 2 * 2, n=4)
            for i in range(high):  # bindweed
                c.dot(11 + round(1.6 * np.sin(i * 1.1 + k)), g - 1 - i, C('leaf', 3 + i % 2))
            if name in 'ac':
                c.map(12 - k, g - high + 2 * k + 1, ['.p.', 'ppp', '.p.'], {'p': C('petal', 4 - k // 2)})
        out['rail_%s%s' % (name, tail)] = c, {'foot': [13, g + 2]}
    for k, (x0, y0, x1, y1) in enumerate(((3, 8, 16, 11), (4, 12, 17, 8))):
        c = Cel(22, 20)
        fallen(c, x0, y0, x1, y1, 1330 + k, 3, 0 if green else 1 - k)
        fallen(c, x0 + 3, y1 + 2 - k, x1 - 3, y0 + 4 + k, 1332 + k, 3, 0)
        c.outline()
        if green:
            tuft(c, 5 + 7 * k, 15, 1340 + k, 6); tuft(c, 13 - 6 * k, 17, 1342 + k, 4, n=4)
        out['down_%s%s' % ('ab'[k], tail)] = c, {'foot': [11, 18]}
    return out


CHEST = ['.aaaaaaaaaa.', 'abbbbbbbbbbc', 'akkkkkkkkkkc', 'abbbbggbbbbc', 'abbbbkgbbbbc', 'abbbbbbbbbcc', 'akkkkkkkkkkc', 'abbbbbbbbbcc', '.cccccccccc.']
CAGE = ['....a....', '...aba...', '..a.b.a..', '.a.a.b.b.', '.a.a.b.bb', '.a.a.b..b', '.a.a.b..b', '.aaabbb.b', '.cccccc..']
ROLL = ['..aaaaaaaa..', '.apapapapaab', 'aapapapapabb', 'apcapapapabb', 'accapapapabb', 'aapapapapbb.', '.bbbbbbbbb..']
SACK = ['...kk...', '..akkb..', '.aaaabb.', 'aaaaabbb', 'aaaabbbc', 'aaabbbbc', '.abbbcc.']
BASKET = ['..aaaaa..', '.a.....b.', 'yYyzzYyyb', 'aabababbc', '.babababc', '.ababbbc.', '..ccccc..']
LOADS = {  # what each family had time for: (drawing, x, its foot's height over the bed there)
    'bram': ((CHURN[:14], 10, 0), (SACK, 21, 0)), 'hilda': ((CHEST, 9, 0), (SACK, 22, 0)), 'sela': ((ROLL, 8, 0), (BASKET, 21, 0)),
    'vex': ((CAGE, 21, 0), (BASKET, 10, 0)), 'ana': ((CHEST, 9, 0), (CAGE, 22, 0))}


def cart(whose, green):
    """Loaded that night and left: the bed on its axle, one wheel burnt to the hub. The cage has its door open."""
    c = Cel(46, 38)
    g = 34

    def wheel(x, y, r, whole=True):
        yy, xx = grid_of(c)
        d, a = np.hypot(xx - x, yy - y), np.arctan2(yy - y, xx - x)
        rim = (d <= r) & (d > r - 1.7) & (whole | (a > .5) | (a < -2.4))
        spoke = (d < r) & (np.abs(np.sin(a * 3 + .3)) < 1.1 / np.maximum(d, 1)) & (whole | (a > .7) | (a < -2.6))
        c.fill(spoke, 'char', 1); c.fill(rim, 'char', np.where((xx - x) + (yy - y) < 0, 3, 1)); c.fill(d < 1.8, 'char', 4)

    fallen(c, 28, 24, 43, 32, 1351, 3, 0)  # its shafts on the ground
    for i, t in enumerate((3, 2, 1, 0)):  # the bed, down at one end
        c.line(6, 19 + i, 31, 25 + i, C('char', t))
    for x, y, h in ((6, 21, 9), (14, 22, 6), (22, 24, 5), (30, 26, 7)):  # and its stakes
        c.rect(x, y - h, x + 1, y, C('char', 3)); c.rect(x + 1, y - h + 1, x + 1, y, C('char', 1))
    metal = {'a': C('hagash', 5), 'b': C('hagash', 3), 'c': C('hagash', 2), 'k': C('hagash', 1), 'd': C('hagash', 1)}
    for rows, x, up in LOADS[whose]:
        key = {id(CHEST): {'a': C('oak', 3), 'b': C('oak', 1), 'c': C('oak', 0), 'k': C('hagash', 2), 'g': C('oldgold', 4)}, id(CAGE): dict(metal, c=C('oak', 2)),
               id(ROLL): {'a': C('canvas', 3), 'b': C('canvas', 1), 'p': C('madder', 2), 'c': C('canvas', 0)}, id(SACK): {'a': C('canvas', 3), 'b': C('canvas', 2), 'c': C('canvas', 1), 'k': C('oak', 1)},
               id(BASKET): {'a': C('straw', 2), 'b': C('straw', 1), 'c': C('straw', 0), 'y': C('woad', 2), 'Y': C('woad', 3), 'z': C('madder', 2)}}.get(id(rows), metal)
        one = Cel(46, 38)
        one.map(x, 19 + (x + 4 - 6) // 4 - len(rows) - up, rows, key)
        one.outline(); c.put(one, 0, 0)
    wheel(13, 27, 6.6)
    wheel(27, 30, 5.4, False)
    c.c[g + 1:] = -1
    c.outline()
    if green:
        k = len(whose) + ord(whose[0])
        for i, x in enumerate((6, 12, 19, 27, 35)):
            tuft(c, x + (k + i) % 3, g + 1, 1360 + k + i, 6 - (i + k) % 4, n=5)
        ivy(c, c.a, 9 + k % 3 * 6, g, 14, 1370 + k, 5, 6)
        c.map(17 + k % 9, 25 + k % 4, ['.a.', 'aba', '.a.'], {'a': C(('plaster', 'petal', 'amber')[k % 3], 4), 'b': C('amber', 2)})
    return {'cart_%s%s' % (whose, '_green' if green else ''): (c, {'foot': [23, g + 2]})}


def bloom(c, x0, y0, x1, y1, seed):
    """New leaves in pairs up a dead twig, thicker to its end, and a blossom or two among them."""
    g = rng(seed)
    n = max(4, int(np.hypot(x1 - x0, y1 - y0) / 1.3))
    for i in range(n // 4, n + 3):
        x, y = x0 + (x1 - x0) * i / n, y0 + (y1 - y0) * i / n
        for side in (-1, 1) if i < n - 1 else (-1, 0, 1):
            if g.random() < .85:
                a, b = round(x + side * (1 + 1.4 * g.random())), round(y - 1.8 * g.random() + (side == 0))
                tone = int(g.integers(3, 5)) + (side < 0)
                c.map(a - 1, b, ['.aa', 'ab.'] if side > 0 else ['aa.', '.ba'], {'a': C('leaf', tone), 'b': C('leaf', tone - 2)})
    for _ in range(int(g.integers(1, 4))):
        t = .5 + .6 * g.random()
        a, b = round(x0 + (x1 - x0) * t + g.integers(-2, 3)), round(y0 + (y1 - y0) * t + g.integers(-2, 2))
        c.map(a - 1, b - 1, ['.b.', 'bab', '.d.'], {'a': C('petal', 3), 'b': C('petal', 4), 'd': C('petal', 2)})


def orchard(green):
    """Their apple trees, low and spreading as years of pruning made them, dead where they stood: some whole, one split by the heat,
    one down with its roots in the air, one with the picking ladder still against it, one with a child's swing on its last rope.
    `green`: the same, and the spring in what was not dead after all."""
    out, ends, x, g = {}, [], 23, 41

    def burnt(w, h, seed, limbs, twigs=(), snapped=()):
        ends.append(list(twigs) + [(*pts[-2][:2], *pts[-1][:2]) for pts in limbs if pts[-1][2] < 1.3 and pts[-1][1] < g - 6])
        return dead(w, h, seed, limbs, twigs, snapped)

    foot = roots(x, g, 2.6, 5, 5)
    trunk = [(x, g - 1, 3.3), (x - 1, g - 8, 2.8), (x, g - 14, 2.7)]
    out['a'] = burnt(48, 44, 1401, foot + [
        [(x, 28, 2.1), (15, 23, 1.7), (8, 21, 1.2), (4, 14, .7)], [(x, 27, 2.1), (31, 22, 1.7), (38, 22, 1.2), (43, 16, .7)], [(x, 28, 2.2), (24, 18, 1.7), (20, 11, 1.2), (22, 4, .6)], trunk],
        ((15, 23, 12, 15), (31, 22, 33, 13), (8, 21, 3, 23), (38, 22, 44, 24), (21, 13, 15, 8), (33, 14, 37, 9), (24, 16, 28, 9), (12, 16, 8, 11)))
    out['b'] = burnt(48, 44, 1402, foot + [
        [(27, 26, 2), (35, 21, 1.5), (42, 23, .8)], [(26, 26, 2), (17, 21, 1.6), (10, 23, 1.1), (5, 18, .6)], [(27, 25, 2), (30, 15, 1.4), (27, 7, .7)], [(x - 1, g - 1, 3.3), (24, 34, 2.8), (27, 26, 2.5)]],
        ((35, 21, 39, 13), (17, 21, 18, 12), (10, 23, 7, 28), (30, 15, 36, 9), (18, 13, 14, 7), (28, 11, 23, 8), (42, 23, 45, 19)))
    out['c'] = burnt(48, 44, 1403, foot + [
        [(x, 28, 2.3), (15, 24, 2.1), (11, 18, 1.8)], [(x, 27, 2.2), (31, 23, 1.7), (37, 16, 1.2), (43, 14, .7)], [(30, 23, 1.4), (38, 26, 1), (43, 24, .6)], trunk],
        ((31, 23, 30, 14), (37, 16, 36, 8), (30, 15, 26, 10), (15, 24, 8, 26), (43, 14, 45, 9)), ((11, 16, 2),))
    out['d'] = burnt(48, 44, 1404, foot + [
        [(21, 29, 2.3), (13, 22, 1.8), (13, 12, 1.2), (8, 6, .7)], [(25, 29, 2.3), (33, 23, 1.8), (32, 13, 1.2), (37, 7, .7)], [(x - 1, 30, 1.8), (22, 20, 1.3), (25, 13, .7)], [(x, g - 1, 3.4), (x, g - 7, 3), (x, 30, 3)]],
        ((13, 20, 6, 17), (33, 22, 41, 18), (13, 12, 18, 6), (32, 13, 27, 8), (6, 17, 3, 12), (41, 18, 44, 20)))
    # split to the root: the two halves lean apart, their heart still pale
    c = burnt(48, 44, 1405, foot + [[(20, g - 1, 2.6), (16, 31, 2.3), (9, 23, 1.6), (6, 13, .8)], [(27, g - 1, 2.6), (31, 30, 2.3), (38, 24, 1.6), (41, 14, .8)]],
              ((9, 23, 3, 21), (7, 16, 12, 9), (38, 24, 44, 25), (40, 17, 35, 10), (12, 26, 16, 19)))
    for x0, y0, x1, y1 in ((22, 38, 18, 30), (18, 30, 12, 23)):
        c.line(x0, y0, x1, y1, C('drift', 4)); c.line(x0 + 1, y0, x1 + 1, y1, C('drift', 2))
    c.line(25, 38, 29, 30, C('drift', 3)); c.line(29, 30, 35, 24, C('drift', 2))
    out['split'] = c
    # down: its roots in the air, the hole they left
    c = Cel(48, 44)
    c.fill(ellipse(44, 48, 9, g - 1, 6, 2.6), 'soil', 0)
    c.put(burnt(48, 44, 1406, [[(11, 33, 1.6), (6, 27, 1.1), (3, 28, .6)], [(11, 34, 1.4), (5, 34, 1), (2, 38, .6)], [(12, 31, 1.4), (10, 24, .9), (6, 21, .5)], [(26, 34, 1.8), (30, 26, 1.3), (37, 22, .7)],
                               [(33, 36, 1.8), (39, 32, 1.2), (44, 34, .6)], [(34, 37, 1.6), (41, 39, .8)], [(12, 33, 4.2), (17, 35, 3.4), (26, 36, 2.8), (34, 37, 2)]],
                ((30, 26, 28, 19), (37, 22, 41, 24), (39, 32, 42, 27), (11, 36, 13, 40))), 0, 0)
    out['down'] = c
    # the ladder, wide at its foot and one rail at its top, burnt where the crown burnt
    c = burnt(48, 44, 1407, foot + [
        [(x, 27, 2.1), (31, 23, 1.7), (39, 25, 1.1), (43, 19, .7)], [(x, 28, 2), (16, 21, 1.6), (9, 21, 1.1), (5, 15, .6)], [(x, 27, 2.1), (25, 17, 1.6), (22, 9, 1.1), (25, 3, .6)], trunk],
        ((31, 23, 34, 14), (16, 21, 14, 12), (39, 25, 44, 27), (9, 21, 4, 24), (23, 12, 17, 7), (34, 15, 39, 11)))
    one = Cel(48, 44)
    for j in range(31):
        t, half = 3 if j < 20 else 1, 4 * (1 - j / 34)
        mid = 35 - j * .36
        ramp = 'oak' if j < 21 else 'char'
        if j % 4 == 2 and j < 29:
            one.rect(round(mid - half), g - j, round(mid + half), g - j, C(ramp, t))
        one.dot(round(mid - half), g - j, C(ramp, t + 1)); one.dot(round(mid + half), g - j, C(ramp, t - 1))
    edge = grow(one.a) & ~one.a
    c.c = np.where(edge & c.a, INK, c.c); c.put(one, 0, 0)
    out['ladder'] = c
    # the swing: one rope burnt through, the seat hanging by the other
    c = burnt(56, 44, 1408, foot + [
        [(x, 24, 2.4), (32, 19, 2.1), (42, 18, 1.7), (51, 15, 1)], [(x, 26, 2), (15, 20, 1.6), (8, 21, 1), (4, 16, .6)], [(x, 25, 2.1), (22, 15, 1.6), (26, 7, 1), (24, 3, .6)], [(x, g - 1, 3.6), (x, g - 8, 3.1), (x, 25, 3)]],
        ((15, 20, 16, 11), (42, 18, 44, 10), (23, 13, 17, 7), (8, 21, 5, 26), (32, 19, 34, 11)))
    for j in range(16):
        c.dot(38, 20 + j, C('straw', 2 if j % 3 else 1))
    c.dot(47, 18, C('straw', 1)); c.dot(47, 19, C('straw', 1)); c.dot(47, 20, C('char', 1))
    c.map(35, 33, ['...ab', '..aab', '..ab.', '.aab.', '.ab..', 'aab..', 'ab...'], {'a': C('oak', 4), 'b': C('oak', 2)})
    out['swing'] = c
    done_ = {}
    for k, ((name, c), tips) in enumerate(zip(out.items(), ends)):
        top = int(np.nonzero(c.a)[0].min())
        c = trim(c, x)
        facts = {'foot': c.foot}
        if green:
            big = Cel(c.w + 12, c.h + 10)
            big.put(c, 6, 8)
            dx, dy = c.foot[0] - x + 6, 2 - top + 8
            for i, (x0, y0, x1, y1) in enumerate(tips):
                if (i * 3 + k) % 4:  # a bough here and there stays dead
                    bloom(big, x0 + dx, y0 + dy, x1 + dx, y1 + dy, 1410 + 20 * k + i)
            for i in (-7, -2, 5):
                tuft(big, x + dx + i + k % 3, c.foot[1] + 7, 1600 + 5 * k + i, 5 - (i + k) % 3, n=4)
            c, facts = cut(big, [c.foot[0] + 6, c.foot[1] + 8])
        done_['orchard_%s%s' % (name, '_green' if green else '')] = c, facts
    return done_


FARMS = [bram, hilda, sela, vex, ana]


def pieces():
    out = {}
    for farm in FARMS:
        for green in (False, True):
            out.update(farm(green))
    for green in (False, True):
        out.update(orchard(green))
        out.update(rails(green))
        for farm in FARMS:
            out.update(cart(farm.__name__, green))
    for cel, facts in out.values():
        if (cel.glow >= 0).any():
            facts['shines'] = True
    return out


if __name__ == '__main__':
    pack('steads', pieces(), sys.argv[1] if len(sys.argv) > 1 else WORLD)
