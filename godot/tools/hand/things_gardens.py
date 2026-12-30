"""The Royal Gardens (Royal.GARDENS), laid by Yards.GARDENS: clipped hedges in low walls, two topiaries, rose beds in the
crown's red and white, a basin with a lily, and a bench under an arch of roses. things.py packs them.

A wall of hedge is THICK deep and HIGH tall. One going down the map shows its top alone: whatever stands on the next cell
covers its face, so the pieces meet without a seam."""
from things_village import *

H = 'pine'
HIGH, THICK = 9, 10
GRIT = 'ivory'
RED = {'a': C('red', 3), 'b': C('red', 2), 'c': C('red', 1), 'd': C('red', 0)}
WHITE = {'a': C(P, 5), 'b': C(P, 4), 'c': C('petal', 3), 'd': C(P, 2)}
FULL = ['.aab.', 'abcba', 'acdbb', 'bbbbc', '.bcc.']
OPEN = ['.ab.', 'abcb', 'bdcb', '.bc.']
BUD = ['ab', 'bc']


def leaves(c, spots, tones):
    """A few leaves where the shears left them: a pair in the light and the dark one under it."""
    for x, y in spots:
        c.map(int(x), int(y), ['ab', '.c'], {'a': C(H, tones[0]), 'b': C(H, tones[0]), 'c': C(H, tones[1])})


def runs(g, a, b, short=2, long=5):
    """Dashes from `a` to `b`, never two of a length side by side."""
    x, last = a, 0
    while x <= b:
        n = int(g.integers(short, long + 1))
        n += n == last
        yield x, min(b, x + n - 1)
        x, last = x + n + int(g.integers(1, 3)), n


def face(c, x0, x1, y0, y1, g):
    """What the clipped side shows: the top's leaves hang over it in small scallops, and it darkens to the ground."""
    c.rect(x0, y0, x1, y1, C(H, 2))
    c.rect(x0, y0, x1, y0, C(H, 1))
    x, last = x0, 0
    while x <= x1:
        n, deep = int(g.integers(3, 6)), int(g.integers(0, 3))
        deep = (deep + 1) % 3 if deep == last else deep
        b = min(x1, x + n - 1)
        for j in range(deep):
            c.rect(x + (j == deep - 1 and deep > 1), y0 + j, b - (j == deep - 1 and deep > 1), y0 + j, C(H, 4 if j == 0 else 3))
        c.rect(x, y0 + deep, b, y0 + deep, C(H, 1))
        x, last = b + 1, deep
    for k, x in enumerate(range(x0 + 1, x1 - 2, 5)):
        x += int(g.integers(0, 3))
        c.map(x, y0 + 4 + k % 2, ['aa', '.a'] if k % 3 else ['.a', 'a.'], {'a': C(H, 3)})
    c.rect(x0, y1, x1, y1, C(H, 1))
    for a, b in runs(g, x0, x1, 2, 4):
        c.rect(a, y1 - 1, b, y1 - 1, C(H, 1))
    c.rect(x1, y0 + 1, x1, y1, C(H, 1))


def top(c, x0, y0, x1, y1, g, west=True, north=True):
    """Its flat top, the sky on it: small leaves in the light, and the far edge lit."""
    c.rect(x0, y0, x1, y1, C(H, 4))
    if north:
        for a, b in runs(g, x0, x1, 3, 7):
            c.rect(a, y0, b, y0, C(H, 5))
    if west:
        for a, b in runs(g, y0, y1, 2, 5):
            c.rect(x0, a, x0, b, C(H, 5))
    row = 0
    for y in range(y0 + 2, y1 - 1, 4):
        for x in range(x0 + 2 + row * 4, x1 - 2, 8):
            x, dy = x + int(g.integers(0, 3)), int(g.integers(0, 2))
            c.map(x, y + dy, ['aa.', '.bb'] if g.random() < .5 else ['.a', 'ab'], {'a': C(H, 5), 'b': C(H, 3)})
        row = 1 - row


def wall_across(c, x0, x1, foot, g, west=False):
    """A wall along the map, from `x0` to `x1`, its foot on row `foot`."""
    y = foot - HIGH + 1
    top(c, x0, y - THICK, x1, y - 1, g, west)
    face(c, x0, x1, y, foot, g)


def block(c, x0, x1, foot, high, deep, g):
    """What a wall ends in: a square of hedge that stands a little over it."""
    y = foot - high + 1
    def one(n):
        top(n, x0, y - deep, x1, y - 1, g)
        face(n, x0, x1, y, foot, g)
    lay(c, one, line=(H, 1))
    return y - deep // 2 - 1


def globe(c, cx, y, r, tilt=0):
    """A ball of box on its stalk. `y`: where it sits."""
    c.rect(int(cx), y - 2, int(cx) + 1, y, C(H, 1))
    lay(c, ball, cx + .5 + tilt, y - 1 - r, r, r - .3, H, (5, 4, 3, 2), line=(H, 0))
    leaves(c, [(cx - 3 + tilt, y - 2 - r), (cx + 1 + tilt, y - 3 - r * 1.3), (cx + 1 + tilt, y - r)], (5, 3))
    leaves(c, [(cx + 2 + tilt, y + 1 - r)], (3, 1))


def spiral(c, cx, y, high, wide):
    """Two summers' work: one ribbon of box that climbs its cone, the night in its groove."""
    for j in range(high):
        half = 1.2 + (wide - 1.2) * (j / (high - 1)) ** .85
        for i in range(-9, 10):
            if abs(i) > half:
                continue
            turn = (j * 1. + i * .62) % 7.4
            f = i / half
            t = 5 if f < -.55 else 4 if f < .05 else 3 if f < .6 else 2
            if turn < 1.7:
                t = 1 if f < .5 else 0
            elif turn < 2.9:
                t = min(5, t + 1)
            elif turn > 6.2:
                t = max(1, t - 1)
            if turn < 1.7 and abs(i) > half - 1:                # the groove bites the outline
                continue
            c.dot(cx + i, y - high + 1 + j, C(H, t))


# Little John's eagle. He was told to leave the wings for last.
EAGLE = '''
....aab...........
...aabbb..........
.eeabbbb..........
eee.abbbc.........
....abbc..........
....abbc........a.
....abbb......aab.
....abbbb...aabbb.
....abbbbaaabbbbcc
...aabbbabbbbbbcc.
...abbbbbbbbbbbcc.
...abbbbbbbbbbccc.
....bbbbbbbbbccc..
....cbbbbbbbccc...
.....ccbbbcccc....
.......cccc.......
........dd........
........dd........'''.split()


def corner(c, x0, foot, g, tilt=0):
    y = block(c, x0, x0 + 13, foot, 12, 11, g)
    globe(c, x0 + 6, y + 2, 5.6, tilt)


LAMP = '''
...J...
..iIj..
.iIIij.
iIIiijj
J.....J
J.....J
J.....J
J.....J
iiijjjJ
.ijjjJ.'''.split()


def lamp(c, x, y):
    """A small lantern on an iron stalk that rises out of the hedge. The heart of its flame is `x`, `y` - 3."""
    c.map(x - 2, y + 15, ['.ddd.', 'ddddd', '.ddd.'], {'d': C(H, 2)}); c.rect(x, y + 4, x, y + 16, C(S, 1)); c.dot(x, y + 5, C(S, 3)); c.dot(x, y + 9, C(S, 2))
    c.map(x - 3, y - 7, LAMP, key(stone='Jji.I'))
    for j in range(4):
        for i in range(5):
            near = abs(i - 2) + abs(j - 2)
            c.map(x - 2 + i, y - 3 + j, ['q'], {'q': (C(P, 5 if near < 2 else 3), C('flame', 4 if near < 2 else 3 if near < 3 else 2))})
    return [x, y - 1]


def hedge_back(left):
    """The north wall, three cells: a corner, the wall, and the lamp by the arch."""
    c, yy, xx = canvas(68, 64)
    ox, g = 10, 55
    r = rng(11 if left else 23)
    flip = lambda a, b: (ox + a, ox + b) if left else (ox + 47 - b, ox + 47 - a)
    wall_across(c, *flip(8, 40), g, r)
    x0, x1 = flip(34, 46)
    y = block(c, x0, x1, g, 11, 11, r)
    corner(c, flip(1, 14)[0], g, r, 0 if left else -.4)
    ink(c)
    flame = lamp(c, (x0 + x1) // 2, y - 15)
    ink(c)
    return done(c, ox + 24, flame=flame)


def hedge_side(n):
    """A cell of the walls that go down the map: nothing shows of it but its top, and its foot where it ends."""
    c, yy, xx = canvas(32, 48)
    ox, g = 8, 39
    r = rng(40 + n)
    y = g - HIGH + 1
    top(c, ox + 3, y - 16, ox + 12, y - 1, r, True, False)
    for a, b in runs(r, y - 16, y - 1, 2, 5):
        c.rect(ox + 12, a, ox + 12, b, C(H, 3))
    face(c, ox + 3, ox + 12, y, g, r)
    ink(c)
    c.c[:y - 16] = -1
    return done(c, ox + 8)


def hedge_front(left):
    """The south wall, three cells: its corner, the wall, and the topiary at the way in."""
    c, yy, xx = canvas(68, 72)
    ox, g = 10, 63
    r = rng(57 if left else 68)
    flip = lambda a, b: (ox + a, ox + b) if left else (ox + 47 - b, ox + 47 - a)
    a, b = flip(3, 12)
    top(c, a, g - HIGH - THICK - 6, b, g - HIGH - 4, r, True, False)      # the side wall comes down to it
    wall_across(c, *flip(8, 40), g, r)
    x0, x1 = flip(33, 46)
    y = block(c, x0, x1, g, 11, 11, r)
    if left:
        c.rect(x0 + 6, y - 3, x0 + 7, y, C(T, 1))
        lay(c, spiral, x0 + 6, y - 2, 27, 6.4, line=(H, 0))
    else:
        lay(c, lambda n: n.map(x0 - 2, y - 16, EAGLE, {'a': C(H, 5), 'b': C(H, 4), 'c': C(H, 3), 'd': C(T, 1), 'e': C(H, 3)}), line=(H, 0))
        leaves(c, [(x0 + 4, y - 6), (x0 + 8, y - 7)], (5, 3)); leaves(c, [(x0 + 6, y - 3), (x0 + 10, y - 5)], (3, 1))
    corner(c, flip(1, 14)[0], g, r, .3 if left else 0)
    ink(c)
    c.c[:g - HIGH - THICK - 5, min(a, b):max(a, b) + 1] = np.where(c.c[:g - HIGH - THICK - 5, min(a, b):max(a, b) + 1] == INK, c.c[:g - HIGH - THICK - 5, min(a, b):max(a, b) + 1], c.c[:g - HIGH - THICK - 5, min(a, b):max(a, b) + 1])
    return done(c, ox + 24)


# ------------------------------------------------------------------ what grows in it

BLOOMS = {1: [(FULL, 1, 3), (OPEN, 7, 1), (FULL, 8, 7), (OPEN, 2, 10), (BUD, 6, 5)],
          2: [(OPEN, 1, 1), (FULL, 6, 3), (FULL, 1, 8), (OPEN, 9, 9), (BUD, 11, 2)],
          3: [(FULL, 7, 0), (OPEN, 0, 5), (FULL, 6, 7), (OPEN, 1, 11), (BUD, 3, 1)]}


def roses(n, colour, left):
    """A cell of a rose bed: the bush, its roses, and the low box that edges it on the gravel's side."""
    c, yy, xx = canvas(36, 44)
    ox, g = 10, 35
    bush = ox + (0 if left else 3)
    leafy_(c, [(bush + 2.6 + k * 3.8, g - 10 + (k * 5 + n) % 3, 3.6, 10) for k in range(3)] + [(bush + 3 + k * 3.6, g - 4, 3, 9) for k in range(3)], 70 + n + 5 * left)
    for rows, x, y in BLOOMS[n]:
        lay(c, lambda k: k.map(bush + x - 1, g - 15 + y, rows, colour), line=('leaf', 1))
    ink(c)
    end, x = n == 3, ox + (13 if left else 0)
    c.rect(x - 1, g - 15, x + 3, g + 1, INK)
    c.rect(x, g - 15, x + 2, g + 1, C(H, 4)); c.rect(x, g - 15, x, g + 1, C(H, 5)); c.rect(x + 2, g - 15, x + 2, g + 1, C(H, 3))
    for y in (g - 12, g - 7, g - 2):
        c.dot(x + 1, y, C(H, 5)); c.dot(x + 1, y + 1, C(H, 3))
    if end:                                                   # the bed's end
        c.rect(ox, g - 5, ox + 15, g - 3, C(H, 4)); c.rect(ox, g - 5, ox + 15, g - 5, C(H, 5)); c.rect(ox, g - 2, ox + 15, g, C(H, 2)); c.rect(ox, g, ox + 15, g, C(H, 1))
        c.rect(ox, g + 1, ox + 15, g + 1, INK)
    return done(c, ox + 8)


def leafy_(c, spots, seed):
    from masonry import leafy
    leafy(c, spots, seed, (1, 2, 3, 4))
    c.c = np.where(grow(c.a) & move(c.a, 1, 0) & move(c.a, -1, 0) & ~c.a, C('leaf', 1), c.c)


def basin():
    """Eight sides of the castle's stone, the sky in it, and one lily that opened."""
    c, yy, xx = canvas(52, 44)
    ox, g = 10, 35
    def ring(k, dy=0):
        return poly(44, 52, [(ox + 7 + k * .6, g - 22 + k + dy), (ox + 24 - k * .6, g - 22 + k + dy), (ox + 30 - k, g - 17 + k * .4 + dy), (ox + 30 - k, g - 10 - k * .4 + dy), (ox + 24 - k * .6, g - 5 - k + dy), (ox + 7 + k * .6, g - 5 - k + dy), (ox + 1 + k, g - 10 - k * .4 + dy), (ox + 1 + k, g - 17 + k * .4 + dy)])
    body = np.any([ring(0, k) for k in range(6)], axis=0)
    c.fill(body, S, 2)
    c.fill(body & (xx < ox + 8), S, 3); c.fill(body & (xx > ox + 23), S, 1)
    c.fill(ring(0, 5) & ~ring(0, 4), S, 1)
    rim, water = ring(0), ring(3)
    c.fill(rim, S, 4); c.fill(rim & ~move(rim, 1, 1), S, 5); c.fill(rim & ~move(rim, -1, -1), S, 3)
    for x, y0, y1 in ((ox + 12, g - 22, g - 20), (ox + 20, g - 22, g - 20), (ox + 10, g - 7, g - 5), (ox + 21, g - 7, g - 5)):
        c.rect(x, y0, x, y1, C(S, 3))
    c.rect(ox + 10, g - 4, ox + 10, g - 1, C(S, 1)); c.rect(ox + 21, g - 4, ox + 21, g - 1, C(S, 1))
    c.fill(water, 'water', 2)
    c.fill(water & ~move(water, 0, 2), 'water', 1); c.fill(water & ~move(water, 1, 0) & (yy > g - 17), 'water', 1)
    for x, y, n in ((ox + 7, g - 10, 5), (ox + 19, g - 13, 4), (ox + 16, g - 9, 7), (ox + 8, g - 14, 3)):
        c.rect(x, y, x + n, y, C('water', 3))
    c.rect(ox + 18, g - 10, ox + 20, g - 10, C('water', 4)); c.rect(ox + 9, g - 9, ox + 11, g - 9, C('water', 4))
    pad = ['.aab.', 'aabbb', 'abb.b', '.bbc.']
    k = {'a': C('leaf', 5), 'b': C('leaf', 4), 'c': C('leaf', 3)}
    for x, y, f in ((ox + 6, g - 16, False), (ox + 20, g - 11, True)):
        lay(c, lambda n: n.map(x, y, pad, k, flip=f), line=('water', 0))
    lay(c, lambda n: n.map(ox + 13, g - 15, ['.aabbb.', 'aabbbbc', 'abbbbcc', '.bbbcc.'], k), line=('water', 0))
    c.map(ox + 13, g - 18, ['...w...', '.w.W.w.', '.WwWwW.', 'pWWyWWp', '.pwWwp.'], {'w': C('petal', 4), 'W': C(P, 5), 'p': C('petal', 3), 'y': C('amber', 4)})
    ink(c)
    return done(c, ox + 16)


def arch():
    """The bench, white, under an arch the roses hold up by now: red from the one side, white from the other."""
    from masonry import leafy
    c, yy, xx = canvas(56, 68)
    ox, g = 12, 59
    cx = ox + 15.5
    inside = ((xx > ox + 3) & (xx < ox + 28) & (yy > g - 22) & (yy <= g - 2)) | ellipse(68, 56, cx, g - 22, 12, 10)
    c.fill(inside & (yy <= g - 2), H, 1)
    c.fill(inside & (((xx + yy) % 6 == 0) | ((xx - yy) % 6 == 0)), H, 2)
    def seat(n):
        for x in (ox + 6, ox + 24):
            n.rect(x, g - 13, x + 1, g - 1, C(LINEN, 4)); n.rect(x + 1, g - 13, x + 1, g - 1, C(LINEN, 2))
        for i, x in enumerate(range(ox + 9, ox + 23, 3)):
            n.rect(x, g - 17, x, g - 10, C(LINEN, 4)); n.dot(x, g - 10, C(LINEN, 3))
        for x in range(ox + 6, ox + 26):                      # its back is bent like a bow
            y = g - 15 - int(round(3.4 * np.sin(np.pi * (x - ox - 6) / 19)))
            n.dot(x, y, C(LINEN, 5)); n.dot(x, y + 1, C(LINEN, 4)); n.dot(x, y + 2, C(LINEN, 2))
        n.rect(ox + 5, g - 9, ox + 26, g - 6, C(LINEN, 5)); n.rect(ox + 5, g - 7, ox + 26, g - 7, C(LINEN, 4)); n.rect(ox + 5, g - 6, ox + 26, g - 6, C(LINEN, 2))
        n.rect(ox + 5, g - 12, ox + 7, g - 11, C(LINEN, 5)); n.rect(ox + 24, g - 12, ox + 26, g - 11, C(LINEN, 4))
    lay(c, seat, line=(H, 0))
    lay(c, lambda n: (n.rect(ox + 17, g - 13, ox + 22, g - 8, C('red', 2)), n.rect(ox + 17, g - 13, ox + 22, g - 13, C('red', 3)), n.rect(ox + 17, g - 13, ox + 17, g - 9, C('red', 3)), n.rect(ox + 18, g - 8, ox + 22, g - 8, C('red', 1)), n.dot(ox + 19, g - 11, C('amber', 4)), n.dot(ox + 20, g - 10, C('amber', 3))), line=('red', 0))
    way = [(ox + 1.5, g - k) for k in range(0, 23, 3)] + arc(cx, g - 23, 14, 180, 0, 15) + [(ox + 29.5, g - k) for k in range(22, -1, -3)]
    for (x0, y0), (x1, y1) in zip(way, way[1:]):
        c.line(round(x0), round(y0), round(x1), round(y1), C(T, 1))
    leafy(c, [(x, y, 3.5, 11) for x, y in way], 91, (1, 2, 3, 4))
    c.c = np.where(grow(c.a) & move(c.a, 1, 0) & move(c.a, -1, 0) & ~c.a, C('leaf', 1), c.c)
    for rows, x, y, colour in ((FULL, -2, -10, RED), (OPEN, 1, -17, RED), (FULL, -2, -25, RED), (OPEN, 3, -30, RED), (FULL, 5, -38, RED), (BUD, 0, -4, RED), (BUD, 0, -31, RED), (OPEN, 11, -40, RED), (BUD, 9, -34, RED),
                               (OPEN, 17, -40, WHITE), (FULL, 22, -36, WHITE), (OPEN, 27, -29, WHITE), (FULL, 26, -22, WHITE), (OPEN, 28, -15, WHITE), (FULL, 26, -9, WHITE), (BUD, 28, -3, WHITE), (BUD, 21, -31, WHITE), (BUD, 16, -35, WHITE)):
        lay(c, lambda n: n.map(ox + x, g + y, rows, colour), line=('leaf', 1))
    ink(c)
    return done(c, ox + 16)


def gravel():
    """Raked every morning, whoever was there the night before: the walk within, and the way in from the lane."""
    c = Cel(144, 84)
    ox, g = 8, 75
    m = box(c, ox + 13, g - 63, ox + 114, g - 20) | box(c, ox + 46, g - 24, ox + 81, g) | box(c, ox + 50, g - 68, ox + 77, g - 62)
    c.fill(m, GRIT, 3)
    g_ = rng(3)
    for x0, x1, y0, y1, n in ((ox + 30, ox + 97, g - 62, g - 58, 16), (ox + 33, ox + 47, g - 58, g - 22, 16), (ox + 80, ox + 94, g - 58, g - 22, 16), (ox + 47, ox + 80, g - 29, g - 3, 20), (ox + 47, ox + 80, g - 58, g - 50, 8)):
        for _ in range(n):                                    # what the rake turned up, thickest along the edges
            x, y = int(g_.integers(x0, x1)), int(g_.integers(y0, y1))
            c.map(x, y, (['aab', '.b.'], ['ab'], ['a.', 'bb'])[int(g_.integers(3))], {'a': C(GRIT, 4), 'b': C(GRIT, 2)})
    c.fill(m & ~move(m, 0, 1), GRIT, 2)
    for x0 in (ox + 14, ox + 95):                             # the beds are dug
        c.rect(x0, g - 62, x0 + 18, g - 17, C('soil', 1))
    return done(c, ox + 64)


def pieces():
    p = dict(garden_hedge_nw=hedge_back(True), garden_hedge_ne=hedge_back(False), garden_hedge_sw=hedge_front(True), garden_hedge_se=hedge_front(False),
             garden_arch=arch(), garden_basin=basin(), garden_gravel=gravel())
    for n in (1, 2, 3):
        p[f'garden_side_{n}'] = hedge_side(n)
        p[f'garden_red_{n}'] = roses(n, RED, True)
        p[f'garden_white_{n}'] = roses(n, WHITE, False)
    return p
