"""The trades' pages of the courier's book (scripts/trades_screen.gd): the seals, one's own tool at each step, the ribbons and the frame for a face.

python -B notebook.py [folder]: draws them all again, in assets/world/notebook.png and .json.
python -B notebook.py look OUT.png lays them side by side, three times as large."""
import math
import sys

from hands_forge import (LINE, OAK, STEEL, WORLD, Layer, Image, box, edge, oval, pack, poly, rnd)

INK, FADED, PENCIL, PALE = '3a2414', '7d5f3e', 'a98f68', 'c9b288'
LOOPS = (11, 17, 22)                                                       # round a piece, a find or a seal, a face
PAPER = 'fbf3da f1e0b5 dfc692 b28f5a 8d6a3f'.split()
WAX = (None, 'f4dc98 dcb060 b3843c 80592a 4c321a'.split(), 'e8785a c5442e 992a20 6c1b1a 401014'.split(), '8ba4d6 5573b2 38528c 273b68 172440'.split())
GOLD = 'ffe9a0 f2c14e c98a34 8a5a2c 54362a'.split()
LEATHER = 'b98a62 94643f 6d4430 4a2c26 2a1a1a'.split()
STRING = 'f6ecd0 dcc69a b4966a 80664a 4c3a30'.split()
WRAP = {2: LEATHER, 3: 'd06a44 a8402c 7a2a24 501c1e 2c1216'.split()}

# What each trade is known by: pressed in its wax, inked on its ribbon.
EMBLEMS = {
    'smithing': '''
.##########..
.###########.
.############
.###########.
.##########..
.....###.....
.....###.....
.....###.....
.....###.....
.....###.....
.....###.....
.....###.....
.....###.....''', 'mining': '''
...#######...
.####.#.####.
##....#....##
#.....#.....#
.....###.....
.....###.....
.....###.....
.....###.....
.....###.....
.....###.....
.....###.....
.....###.....
.....###.....''', 'woodcutting': '''
..###...##...
.#####..##...
.##########..
.##########..
.##########..
.#####..##...
..###...##...
........##...
........##...
........##...
........##...
........##...
........##...''', 'joinery': '''
.............
.....##......
......##...#.
.##....##.##.
.###....####.
.###.....###.
#############
#############
####.........
#############
#############
.............
.............''', 'foraging': '''
.........###.
......######.
....#####.##.
...#####.###.
..#####.####.
..####.####..
.####.#####..
.###.#####...
.##.#####....
.#.####......
.##..........
.#...........
#............''', 'alchemy': '''
....#####....
.....###.....
.....#.#.....
.....#.#.....
.....#.#.....
....##.##....
...##...##...
...#.....#...
..#########..
.###########.
.###########.
.###########.
..#########..''', 'farming': '''
......#......
.....###.....
..##.###.##..
..###.#.###..
...###.###...
..##.###.##..
..###.#.###..
...###.###...
..##.###.##..
..###.#.###..
...##.#.##...
......#......
......#......''', 'sewing': '''
..........##.
.........#.##
........#.##.
.......####..
......###....
.....###.###.
....###.#...#
...###..#...#
..###....##.#
.###.......#.
.##.....###..
##...###.....
#..##........''', 'fishing': '''
.............
.............
....#####...#
..########.##
.##.########.
############.
.###########.
..########.##
....#####...#
.............
.............
.............
.............''', 'cooking': '''
....#...#....
...#...#.....
....#...#....
.............
.###########.
#############
.###########.
.###########.
.###########.
.###########.
..#########..
...#######...
..##.....##..''',
}


def emblem(of):
    return {(x, y) for y, row in enumerate(EMBLEMS[of].strip().split('\n')) for x, c in enumerate(row) if c == '#'}


def blot(x, y, r, seed, wave=1.1):
    """A round of wax, as it ran."""
    out = set()
    for j in range(int(y - r - 3), int(y + r + 4)):
        for i in range(int(x - r - 3), int(x + r + 4)):
            a = math.atan2(j - y, i - x); k = r + wave * (math.sin(a * 3 + seed) * .7 + math.sin(a * 5 + seed * 2.3) * .6)
            if math.hypot(i - x, j - y) <= k: out.add((i, j))
    return out


def seal(of, step):
    """Wax on the page, the trade's mark pressed in it: beeswax, then red wax on its ribbon, then the blue on two."""
    l = Layer(37, 45); x, y = 18, 17
    for k, (dx, c) in enumerate({1: (), 2: ((0, WAX[2]),), 3: ((-5, GOLD), (5, GOLD))}[step]):
        for way in ((-1, 1) if step == 2 else (-1,) if dx < 0 else (1,)):
            a = x + way * (4 if step == 2 else 6); t = poly((a - 4, 26), (a + 4, 26), (a + way * 3 + 4, 42), (a + way * 3, 38), (a + way * 3 - 4, 43))
            l.ink(t, c[2], c[4]); l.put(edge(t, -1, 0), c[1]); l.put({q for q in t if q[1] < 32} & t, c[3])
    w = WAX[step]; m = blot(x, y, 15, {1: .4, 2: 2.1, 3: 4.4}[step]); l.ink(m, w[1], w[4], None); rim = m - blot(x, y, 13, 2, .4)
    l.put({q for q in rim if q[0] + q[1] < x + y - 6}, w[0]); l.put({q for q in rim if q[0] + q[1] > x + y + 8}, w[2])
    dish = blot(x, y, 10.6, 1, .2); l.put(dish, w[2]); l.put({q for q in edge(dish, -1, 0) | edge(dish, 0, -1)}, w[3]); l.put({q for q in edge(dish, 1, 0) | edge(dish, 0, 1)}, w[0])
    e = {(a + x - 6, b + y - 6) for a, b in emblem(of)}; under = {(a + 1, b + 1) for a, b in e} - e
    l.put(under & dish, w[1]); l.put(e, w[4] if step != 1 else w[3]); return l.image()


def ring():
    """Where a seal is still to come: a pencil's round, gone over twice."""
    l = Layer(37, 45)
    for r, c, start, turn in ((14.2, PENCIL, .3, 5.6), (13.2, PALE, 2.2, 4.4)):
        l.put({(round(18 + r * math.cos(start + turn * i / 300)), round(17 + r * math.sin(start + turn * i / 300) * .98)) for i in range(301)}, c)
    return l.image()


def loop(r):
    """The pen's ring round what one looks at, its two ends crossing."""
    n = r + 4; l = Layer(n * 2 + 1, n * 2 + 1)
    way = [(round(n + (r - .8 + 1.9 * i / 400) * math.cos(-2.2 + 6.9 * i / 400)), round(n + (r - .8 + 1.9 * i / 400) * .97 * math.sin(-2.2 + 6.9 * i / 400))) for i in range(401)]
    l.put(set(way), 'b03a1e'); l.put({(x + 1, y) for x, y in way[70:140]}, 'b03a1e'); return l.image()


def haft(l, x0, x1, y, step, r=2):
    """A handle lying there: cracked and mended, bound in leather of one's own, then burnt with one's mark."""
    m = box(x0, y - r, x1 - x0, r * 2 + 1) | box(x0 - 1, y - r + 1, 1, r * 2 - 1); l.ink(m, OAK[2], LINE); l.tone(m, OAK, lambda a, b: 1.8 + (b - y + r) * .42, 1.2, (13, 2), 7); l.put({q for q in m if q[1] == y - r}, OAK[1])
    if step == 1:
        for a in (x0 + 16, x0 + 18, x0 + 20): l.put({(a, b) for b in range(y - r, y + r + 1)}, STEEL[2] if a != x0 + 18 else STEEL[1])
        l.put({(x0 + 7, y), (x0 + 8, y), (x0 + 9, y + 1), (x0 + 10, y + 1), (x0 + 11, y)}, OAK[5]); return
    c = WRAP[step]; w = box(x0 + 1, y - r - 1, 19, r * 2 + 3); l.ink(w, c[1], LINE, None); l.put({q for q in w if q[1] == y - r - 1}, c[0]); l.put({q for q in w if q[1] == y + r + 1}, c[2])
    for a in range(x0 + 1, x0 + 20, 4): l.put({(a + b // 2, y - r - 1 + b) for b in range(r * 2 + 3)}, c[3])
    if step == 3:
        b = box(x1 - 9, y - r - 1, 3, r * 2 + 3); l.ink(b, GOLD[2], LINE, None); l.put(edge(b, -1, 0), GOLD[0])


def metal(l, m, lit=0.0):
    l.ink(m, STEEL[3], LINE); top = min(q[1] for q in m); tall = max(1, max(q[1] for q in m) - top)
    l.tone(m, STEEL, lambda x, y: 1.6 - lit + 3.1 * (y - top) / tall, .7, (9, 3), 12); l.put(edge(m, 0, -1), STEEL[1] if lit < .5 else STEEL[0]); l.put(edge(m, 0, 1), STEEL[5])


def hammer(step):
    l = Layer(66, 27); haft(l, 3, 48, 13, step); shine = {1: -.5, 2: .2, 3: .9}[step]
    metal(l, box(46, 4, 11, 19) | box(45, 3, 13, 4) | box(47, 21, 9, 3), shine); l.put(box(46, 8, 11, 1), STEEL[4]); l.put(box(46, 18, 11, 1), STEEL[4])
    if step == 1: l.put({(47, 5), (52, 4), (55, 21), (50, 22)}, STEEL[5])
    if step == 3: l.put({(51, 11), (52, 11), (50, 12), (53, 12), (51, 13), (52, 13), (51, 15), (52, 15)}, GOLD[1]); l.put({(51, 14), (52, 14)}, GOLD[3])
    return l.image()


def pick(step):
    l = Layer(66, 27); haft(l, 3, 50, 13, step); m = poly((49, 8), (57, 8), (57, 19), (49, 19)) | poly((50, 9), (56, 9), (52, 1), (47, 0)) | box(49, 18, 8, 7)
    metal(l, m, {1: -.5, 2: .2, 3: .9}[step]); l.put(box(49, 17, 8, 1), STEEL[4])
    if step == 3: l.put({(52, 12), (53, 12), (54, 12), (51, 13), (55, 13), (53, 13), (53, 14), (53, 15)}, GOLD[1])
    return l.image()


def axe(step):
    l = Layer(66, 27); haft(l, 3, 54, 8, step); m = poly((45, 5), (55, 5), (55, 13), (60, 22), (51, 25), (42, 22), (46, 13))
    metal(l, m, {1: -.5, 2: .2, 3: .9}[step]); l.put({q for q in m if q[1] > 20 - abs(q[0] - 51) * .15}, STEEL[1]); l.put({q for q in m if q[1] == 19}, STEEL[4])
    if step == 2: l.put({(49, 12), (50, 11), (50, 13), (51, 12), (52, 11), (52, 13)}, '2a1a1a')
    if step == 3: l.put({(49, 13), (50, 12), (51, 11), (52, 12), (53, 13), (51, 13), (51, 14), (51, 15)}, GOLD[1])
    return l.image()


def plane(step):
    l = Layer(66, 27)
    if step == 3:                                                          # a length of Gudrun's own string, wound on its bobbin
        for r, c in ((12, STRING[1]), (9, STRING[2]), (6, STRING[1])): m = oval(28, 13, r * 1.7, r); l.ink(m, c, STRING[4], None)
        for r in (11, 10, 8, 7, 5, 4, 3): l.put({(round(28 + r * 1.7 * math.cos(a / 40)), round(13 + r * math.sin(a / 40))) for a in range(252) if (a // 9 + r) % 4}, STRING[3] if r % 2 else STRING[0])
        t = {(round(46 + i * .5), round(16 + 3 * math.sin(i / 5))) for i in range(33)}; l.put({(a, b + 1) for a, b in t}, STRING[4]); l.put(t, STRING[1]); k = box(61, 15, 3, 4); l.ink(k, STRING[2], STRING[4]); return l.image()
    m = box(3, 13, 58, 10); l.ink(m, OAK[2], LINE); l.tone(m, OAK, lambda a, b: 1.5 + (b - 13) * .28, 1.2, (19, 2), 9); l.runs(m, 4); l.put(edge(m, 0, -1), OAK[0]); l.put({q for q in m if q[1] > 20}, OAK[4])
    h = poly((44, 13), (52, 13), (57, 3), (51, 2), (49, 6)); l.ink(h, OAK[2], LINE, None); l.put(edge(h, -1, 0), OAK[1]); k = oval(12, 10, 4, 4); l.ink(k, OAK[2], LINE, None); l.put(edge(k, -1, 0) | edge(k, 0, -1), OAK[0])
    b = poly((28, 13), (33, 13), (40, 3), (36, 2)); metal(l, b, .2)
    if step == 2: c = WRAP[2]; w = {q for q in h if 5 < q[1] < 12}; l.put(w, c[1]); l.put({q for q in w if q[1] % 3 == 0}, c[3])
    else: l.put({(20, 17), (21, 18), (22, 18), (23, 17), (52, 19), (53, 18)}, OAK[5])
    return l.image()


def basket(step):
    """Old Hessa's: the small basket, the knife that has never cut bread, then her own basket, full."""
    l = Layer(66, 27)
    if step == 2:
        haft(l, 6, 32, 13, 2); m = poly((32, 9), (50, 9), (60, 15), (50, 17), (32, 17)); metal(l, m, .7); l.put({q for q in m if q[1] == 16}, STEEL[0]); l.ink(box(31, 8, 2, 11), GOLD[2], LINE, None); return l.image()
    x0, x1, y0 = (21, 45, 12) if step == 1 else (13, 53, 11)
    arch = {(round((x0 + x1) / 2 + math.cos(a / 60) * ((x1 - x0) / 2 - 2)), round(y0 - math.sin(a / 60) * (8 if step == 1 else 9))) for a in range(189)}
    l.put({(a, b + 1) for a, b in arch}, OAK[4]); l.put(arch, OAK[1])
    if step == 3:
        for k, x in enumerate(range(x0 + 5, x1 - 3, 4)):
            for b in range(3 + k % 3 * 2): l.put({(x + (b // 3) * (1 if k % 2 else -1), y0 - b)}, '4f8a3c' if k % 2 else '6fa94a')
            l.put({(x + d, y0 - 3 - k % 3 * 2 + abs(d)) for d in (-1, 0, 1)}, ('8a74c0', '8fc060', 'e0a63c')[k % 3])
    m = poly((x0, y0), (x1, y0), (x1 - 4, 24), (x0 + 4, 24)); l.ink(m, OAK[1], LINE); l.put({q for q in m if (q[0] // 3 + q[1] // 2) % 2}, OAK[2]); l.put({q for q in m if q[1] % 2 and (q[0] // 3 + q[1] // 2) % 2}, OAK[3]); r = box(x0 - 1, y0 - 1, x1 - x0 + 3, 3); l.ink(r, OAK[1], LINE, None); l.put(edge(r, 0, -1), OAK[0]); l.put({q for q in r if q[0] % 4 == 0}, OAK[3])
    return l.image()


def spoon(step):
    """Vex's: her second best, which something has had the end of; one with both its ends; then the long one, of copper."""
    l = Layer(66, 27); tone = {1: OAK, 2: STEEL, 3: GOLD}[step]; x1 = 46 if step < 3 else 61
    h = box(18, 12, x1 - 18, 3); l.ink(h, tone[2], LINE); l.put(edge(h, 0, -1), tone[1]); l.put({q for q in h if q[1] == 14}, tone[3])
    for x in (12, 53) if step == 2 else (12,):
        b = oval(x, 13, 9, 7); l.ink(b, tone[2], LINE); l.put({q for q in b if (q[0] - x) + (q[1] - 13) < -5}, tone[1]); i = oval(x, 13, 6, 4); l.put(i, tone[3]); l.put({q for q in i if (q[0] - x) + (q[1] - 13) > 2}, tone[2]); l.put(edge(i, 0, -1), tone[4])
    if step == 1: l.put({(45, 12), (45, 14), (44, 13), (43, 12)}, LINE); l.put({(25, 13), (26, 13), (27, 14), (33, 12), (34, 13)}, OAK[4])
    if step == 3: l.put({(a, 13) for a in range(24, 58, 5)}, tone[4]); k = oval(61, 13, 3, 3); l.ink(k, tone[1], LINE, None); l.put({(61, 13)}, LINE)
    return l.image()


def rod(step):
    """Lying there, its tip off the page: mended with thread, then whalebone, then the reel that sings flat."""
    l = Layer(66, 27); y = 17; c = OAK if step == 1 else 'f0d49a d2a662 a8743c 74492f 4a2f2c 2c1c20'.split()
    for x0, x1, r in ((20, 42, 1.6), (40, 62, 1.0)): m = poly((x0, y - r - (x0 - 20) * .2), (x1, y - r - (x1 - 20) * .2), (x1, y + r - (x1 - 20) * .2), (x0, y + r - (x0 - 20) * .2)); l.ink(m, c[2], LINE); l.put(edge(m, 0, -1), c[1])
    g = box(3, y - 2, 19, 5); l.ink(g, 'b98a62', LINE); l.put(edge(g, 0, -1), 'dcb890'); [l.put(box(a, y - 2, 1, 5), '94643f') for a in range(6, 21, 3)]
    for a in (27, 38, 49): b = y - 1 - (a - 20) * .2; l.put(box(a, b, 2, 3), 'a8313f' if step == 1 else GOLD[1])
    o = oval(18, y + 5, 5, 5); W_ = {1: OAK, 2: STEEL, 3: GOLD}[step]; l.ink(o, W_[2], LINE); l.put(edge(o, -1, 0) | edge(o, 0, -1), W_[0]); l.put(edge(o, 1, 0) | edge(o, 0, 1), W_[4]); l.put(oval(18, y + 5, 1.6, 1.6), W_[4]); l.put(box(22, y + 7, 5, 2), LINE); l.put(box(26, y + 6, 2, 3), OAK[1])
    line = {(61 - int(i * .12), 9 + i) for i in range(11)}; l.put(line, PENCIL); l.put({(59, 20), (58, 21), (57, 20)}, STEEL[3]); return l.image()


def ladle(step):
    """Hers to lend, then one's own knife beside it, then a ladle that is the right length."""
    l = Layer(66, 27)
    if step == 3:
        h = brush_line(l, [(6, 9), (30, 9), (46, 12)], 3, OAK); m = oval(53, 14, 8, 7); metal(l, m, .6); l.put(oval(53, 13, 5.4, 4), STEEL[4]); l.put(oval(52, 12, 3, 2), STEEL[3]); k = box(3, 6, 4, 6); l.ink(k, GOLD[1], LINE); l.put(edge(k, -1, 0), GOLD[0]); return l.image()
    brush_line(l, [(5, 8), (26, 8), (42, 9)], 3, OAK); m = oval(50, 9, 8.6, 5.6); l.ink(m, OAK[2], LINE); l.tone(m, OAK, lambda a, b: 1 + (b - 4) / 4, .6, (6, 2), 3); l.put(oval(50, 9.6, 5.6, 3.2), OAK[3]); l.put(oval(49, 10.4, 3.6, 1.6), OAK[2])
    if step == 1: l.put({(20, 7), (21, 8), (22, 8), (55, 6), (56, 7)}, OAK[5])
    else: b = poly((26, 18), (56, 18), (60, 20), (54, 23), (26, 23)); metal(l, b, .3); h = box(8, 18, 18, 5); l.ink(h, OAK[3], LINE); l.put(edge(h, 0, -1), OAK[1]); l.put({(12, 20), (17, 20), (22, 20)}, GOLD[1])
    return l.image()


def brush_line(l, pts, w, cols):
    m = set()
    for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
        for i in range(int(x1 - x0) + 1): u = i / (x1 - x0); m |= box(x0 + i, round(y0 + (y1 - y0) * u - w / 2 + .5), 1, w)
    l.ink(m, cols[2], LINE); l.put(edge(m, 0, -1), cols[1]); l.put(edge(m, 0, 1), cols[3])


def ribbon(chosen):
    """A page's mark, its tail hanging over the edge: longer and red, the one the book is open at."""
    c = 'd86a4c b63a2a 8c2720 5e1a1a'.split() if chosen else PAPER[1:]; h = 24 if chosen else 19; l = Layer(19, 27)
    m = poly((1, 0), (17, 0), (17, h), (9, h - 4), (1, h)); l.ink(m, c[1], c[3] if chosen else FADED); l.put(edge(m, -1, 0), c[0]); l.put({q for q in m if q[0] == 16}, c[2]); return l.image()


def frame():
    """A face's place: a card with a worn edge, its sky behind it, under two strips of gummed paper."""
    l = Layer(76, 78); m = box(3, 5, 70, 70); l.put(box(4, 6, 71, 71), 'a88656'); l.ink(m, PAPER[0], PAPER[4]); l.put(edge(m, 1, 0) | edge(m, 0, 1), PAPER[2])
    s = box(6, 8, 64, 64); l.put(s, 'e8c98c'); l.put({q for q in s if math.hypot(q[0] - 30, q[1] - 34) < 30}, 'f0d79e'); l.put({q for q in s if math.hypot(q[0] - 30, q[1] - 34) < 20}, 'f6e4b6'); l.put({q for q in s if q[0] == 6 or q[1] == 8}, PAPER[3])
    for x, y, t in ((1, 3, 1), (62, 2, -1)): b = poly(*([(x, y + 3), (x + 12, y), (x + 13, y + 5), (x + 1, y + 8)] if t > 0 else [(x, y), (x + 12, y + 3), (x + 11, y + 8), (x - 1, y + 5)])); l.ink(b, 'ead6a6', PAPER[3], None); l.put(edge(b, 0, -1), PAPER[0])
    return l.image()


def pieces():
    out = {'seal_none': ([ring()], (18, 17)), 'ribbon': ([ribbon(False)], (9, 0)), 'ribbon_on': ([ribbon(True)], (9, 0)), 'frame': ([frame()], (3, 5))} | {'loop_%d' % r: ([loop(r)], (r + 4, r + 4)) for r in LOOPS}
    for of in EMBLEMS:
        l = Layer(13, 13); l.put(emblem(of), INK); out['mark_' + of] = ([l.image()], (6, 6)); l = Layer(13, 13); l.put(emblem(of), PAPER[0]); out['lit_' + of] = ([l.image()], (6, 6)); l = Layer(13, 13); l.put(emblem(of), PENCIL); out['pale_' + of] = ([l.image()], (6, 6))
        for step in (1, 2, 3): out['seal_%s_%d' % (of, step)] = ([seal(of, step)], (18, 17))
    for of, draw in (('smithing', hammer), ('mining', pick), ('woodcutting', axe), ('joinery', plane), ('fishing', rod), ('cooking', ladle), ('foraging', basket), ('alchemy', spoon)):
        for step in (1, 2, 3): out['tool_%s_%d' % (of, step)] = ([draw(step)], (33, 13))
    return out


def look(out):
    all_ = [v[0][0] for v in pieces().values()]; im = Image.new('RGBA', (420, 400), (241, 224, 181, 255)); x = y = 4; tall = 0
    for one in all_:
        if x + one.width > 416: x = 4; y += tall + 3; tall = 0
        im.alpha_composite(one, (x, y)); x += one.width + 3; tall = max(tall, one.height)
    im.crop((0, 0, 420, y + tall + 4)).resize((1260, (y + tall + 4) * 3), 0).convert('RGB').save(out)


if __name__ == '__main__':
    if sys.argv[1:2] == ['look']: look(sys.argv[2]); sys.exit()
    pack('notebook', pieces(), sys.argv[1] if len(sys.argv) > 1 else WORLD)
