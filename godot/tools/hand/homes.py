"""The homes of Pixelheim, each its own family's: who lives there shows from the road. Built with masonry.py.
`python homes.py` draws them, and the burnt and the rising ones (ruins.py), and packs them all as `houses_homes`."""
from masonry import *

ROUND = '''
...TTTTT...
.TTkktkkRR.
.TkgGtggkR.
TkgGhtgggkR
TkGhgtgGdkR
TtttttttttR
TkhGgtgGdkR
TkGggtGgdkR
.TkggtgdkR.
.RRkktkkRR.
...RRRRR...'''.split()
TALL = '''
TTTTTTTTTTTTR
TkkkkktkkkkkR
TchGgGtgGhgcR
TcGgggtgggGcR
TCggGgtgGggCR
TCgGhgtgggdCR
TtttttttttttR
TchGggtgGhgcR
TcGgggtggGgcR
TcggGgtgGggcR
TcgGhgtgggdcR
TCGggdtgggdCR
TCggddtggddCR
SSSSSSSSSSSSSS
ssssssssssssss'''.split()


def standing(c, draw, *a, **k):
    """A thing in front of others keeps its own outline."""
    one = Cel(c.w, c.h)
    draw(one, *a, **k)
    one.outline()
    c.put(one, 0, 0)


def close(c, p, d):
    """Nothing under the ground line nor on the canvas's border; then the outline, and the grass at its foot but at the door `d`."""
    c.c[p.y + 1:] = c.c[:2] = c.c[:, :2] = c.c[:, -2:] = -1
    c.outline()
    rooted(c, p.y, int(c.a.sum()), d)


def frame(matter, lift=0, curtain='plaster'):
    """A window's letters with its frame painted, and its curtains cut from another cloth."""
    k = dict(GLASS, c=(C(curtain, 4), C('flame', 3)), C=(C(curtain, 2), C('flame', 2)))
    k.update({ch: C(matter, t + lift) for ch, t in (('T', 4), ('R', 1), ('t', 2), ('S', 5), ('s', 2))})
    return k


def shutters(c, x, y, h, ramp, span=16):
    """A pair of them, open, either side of a window `span` wide."""
    shutter(c, x - 5, y, h, 5, True, ramp); shutter(c, x + span, y, h, 5, False, ramp)


def run_back(c, cx, half, front, back, seed, ramp, lip=LIP):
    """masonry's `gable` over any front line (`front`: a row a column): steep, broken, one side longer than the other."""
    yy, xx = grid_of(c)
    dx, s = np.abs(xx - cx), SUNNY[ramp]
    lo, hi = half if isinstance(half, tuple) else (half, half)
    along = np.concatenate([[0], np.cumsum(np.hypot(1, np.diff(front)))])  # px down the slope, so a steep one is not stretched
    down = np.abs(along - along[cx]).astype(int)[None, :] + 0 * yy
    for sun in (True, False):
        m = (yy <= front) & (yy > front - back) & (xx >= cx - lo) & (xx <= cx + hi) & ((xx <= cx) if sun else (xx > cx))
        lit = s + .1 - dx / lo * .5 if sun else s * .5 - dx / hi * .6
        tiled(c, m, down, yy - front + 70, lit + (noise(c.h, c.w, 9, seed) - .5) * 1.1, seed + 1 + sun, ramp, .55, lip)
    top = front[cx]
    c.fill((dx <= 1) & (yy <= top) & (yy > top - back - 1), ramp, np.where(xx < cx, round(s + 1), np.where(xx == cx, round(s), round(s - 2))))


def edge_boards(c, cx, x0, x1, front, ramp='timber', t=5):
    """The boards along any front line, lit on the sun's side."""
    for x in range(x0, x1 + 1):
        up = int(max(front[x] - front[x + (1 if x < cx else -1)], 1)) - 1 if x0 < x < x1 else 0
        for j in range(-up, 4):
            c.dot(x, front[x] + j, C(ramp, t - (0, 1, 2, 4)[max(j, 0)] - (x > cx) * (2 if j < 3 else 1)))


def bricks(c, m, seed, t=3, ramp='tile'):
    """Most asleep in one warm tone, some fired darker; joints only where they are awake."""
    g = rng(seed)
    yy, xx = grid_of(c)
    r = yy // 4
    u = xx + (r % 2) * 4 + 80
    kind = g.random((c.h // 4 + 2, c.w // 8 + 14))[r, u // 8]
    clump = noise(c.h, c.w, 15, seed + 1, 9)
    tone = t + (kind > .86) - (kind < .22) - (clump < .3)
    c.fill(m, ramp, tone)
    joint = m & ((yy % 4 == 3) | (u % 8 == 7)) & (kind + clump * .7 > .62)
    c.fill(joint, ramp, tone - 1)
    c.fill(m & (yy % 4 == 0) & (u % 8 < 4) & (kind > .72), ramp, tone + 1)


def logs(c, x0, y0, x1, y1, t=3):
    """Round logs lying one on another, their ends crossed at the corners."""
    for i, y in enumerate(range(y1 - 5, y0 - 6, -6)):
        for j in range(6):
            if y0 <= y + j <= y1:
                c.rect(x0, y + j, x1, y + j, C('timber', t + (1, 1, 0, 0, -1, -3)[j]))
        for x in (x0 - 2, x1 - 3):
            if y >= y0 and i % 2 == 0:
                c.map(x, y, ['.aaaa.', 'aaaaab', 'aabbac', 'abaabc', 'aabbac', '.cccc.'], {'a': C('timber', 5), 'b': C('timber', 3), 'c': C('timber', 1)})


def woodpile(c, x, y, wide, rows, seed):
    """Split logs stacked end on, `y` their foot."""
    g = rng(seed)
    for r in range(rows):
        for i in range(wide - (r == rows - 1)):
            t = 4 - int(g.integers(0, 2))
            c.map(x + i * 5 + (r % 2) * 2, y - r * 4 - 4, ['.ala.', 'aaaab', 'aabab', 'aaaab', 'bbbbb'], {'a': C('timber', t), 'l': C('timber', 5), 'b': C('timber', t - 2)})


def brick_stack(c, x, top, foot, seed, w=12, clay=0):
    """A stack of bricks that steps out twice at its head; `clay`: how many pots stand on it."""
    yy, xx = grid_of(c)
    x1 = x + w - 1
    m = (xx >= x) & (xx <= x1) & (yy >= top + 5) & (yy <= foot)
    bricks(c, m, seed, 2)
    c.shade(m & (xx >= x1 - 2), -1); c.shade(m & (xx <= x + 1), 1)
    c.rect(x - 1, foot - 1, x1 + 1, foot, C('stone', 1)); c.rect(x - 1, foot - 1, x1 - 2, foot - 1, C('stone', 3))
    c.rect(x - 1, top + 3, x1 + 1, top + 5, C('tile', 2)); c.rect(x - 1, top + 3, x1 - 3, top + 3, C('tile', 3)); c.rect(x, top + 6, x1, top + 6, C('tile', 0))
    c.rect(x - 2, top, x1 + 2, top + 2, C('tile', 3)); c.rect(x - 2, top, x1 - 1, top, C('tile', 4)); c.rect(x1 + 1, top + 1, x1 + 2, top + 2, C('tile', 2))
    c.rect(x, top, x1, top, INK)
    pots(c, x + 1, top, clay)
    return [x + (3 if clay else w // 2), top - (6 if clay else 0)]


def pots(c, x, y, n):
    """Clay pots on a stack's mouth."""
    for i in range(n):
        for j, t in enumerate((5, 4, 4, 2)):
            c.rect(x + i * 6 + j, y - 5, x + i * 6 + j, y, C('tile', t - 1))
        c.rect(x + i * 6, y - 5, x + i * 6 + 3, y - 5, C('tile', 1))


def stovepipe(c, x, top, foot):
    """An iron pipe that has been knocked once and kept its elbow, under a tin hat."""
    for y in range(top + 3, foot + 1):
        k = x + 3 * (y < top + 13) - (y < top + 6)
        for i, t in enumerate((3, 3, 2, 1, 0)):
            c.dot(k + i, y, C('stone', t + (y in (top + 13, top + 14))))
    c.map(x - 1, top, ['....aab....', '..aaabbbb..', 'aaabbbbbbcc'], {'a': C('stone', 4), 'b': C('stone', 2), 'c': C('stone', 1)})
    c.rect(x - 2, foot - 1, x + 6, foot, C('stone', 1)); c.rect(x - 2, foot - 1, x + 3, foot - 1, C('stone', 3))
    return [x + 5, top]


def pane(c, x, y, matter='timber'):
    """A little light in a door."""
    k = frame(matter)
    c.map(x, y, ['TTTTTTTR', 'TkkkkkkR', 'TkhGtgkR', 'TkGgtgkR', 'TttttttR', 'TkGgtdkR', 'TkggtdkR', 'RRRRRRRR'], k)


def by_tile(m, rr, cc, field, over):
    """The tiles of a roof whose mean of `field` is over `over`, whole: what moss, new clay or slates take."""
    k = rr * 1000 + cc
    _, at = np.unique(k[m], return_inverse=True)
    mean = np.bincount(at, field[m]) / np.bincount(at)
    out = np.zeros_like(m)
    out[m] = (mean > over)[at]
    return out


CHAIR = '''
aa....aa.
aaaaaaab.
ab....ab.
aaaaaaab.
ab....ab.
aaaaaaaab
acccccccb
acccccccb
aaaaaaaab
ab.b..ab.
ab.b..ab.
ab....ab.'''.split()


BOOT = {7: ['ww..', 'aab.', 'aab.', 'aab.', 'aabb', 'aaab', 'cccc'], 6: ['ww..', 'aab.', 'aab.', 'aabb', 'aaab', 'cccc'], 5: ['ww.', 'ab.', 'ab.', 'aab', 'ccc'],
        4: ['ww.', 'ab.', 'aab', 'ccc'], 3: ['w.', 'ab', 'cc']}
BROOD = ('red', 'blue', 'thatch', 'leaf', 'petal')  # one colour a child, on the boots and on the bed


def boots(c, x, y, sizes=(7, 6, 5, 4, 3)):
    """The family's boots, from the biggest to the last, `y` the row they stand on."""
    for h, cloth in zip(sizes, tuple(BROOD) * 2):
        for _ in range(2):
            c.map(x, y - h + 1, BOOT[h], {'w': C(cloth, 3), 'a': C('timber', 3), 'b': C('timber', 1), 'c': C('timber', 0)})
            x += len(BOOT[h][0]) - (_ == 0)
        x += 1


CAT = '''
..a.a.........
.aaaaaabbb....
.akakaabbbbb..
.aawaabbbbbbb.
..aaabbbbbbbbb
.wwabbbbabbbbb
.bbbbbbaaaaabb'''.split()


def home_moss():
    """The oldest couple's: the roof sags and is more moss than tile; a birch has seeded itself on the ridge."""
    c, p = plot(6, 5)
    yy, xx = grid_of(c)
    y = p.y
    wall(c, 16, y - 35, 103, y - 6, 211, 9)
    lime = c.c.copy()
    rubble(c, 70, y - 21, 103, y - 6, 213, 3, 5)
    fallen = np.hypot((xx - 90) / 10, (yy - y + 7) / 11) + (noise(c.h, c.w, 4, 212) - .5) * .9 < 1  # where the lime has come off
    c.c = np.where(fallen | (lime < 0), c.c, lime)
    rubble(c, 14, y - 6, 105, y, 214, 3, 4)
    for a, b in ((17, 15), (64, 65), (101, 103)):  # no post stands straight any more
        beam(c, a, y - 34, b, y - 6)
    window(c, 77, y - 27, CASEMENT, key=frame('timber', 0, 'petal')); shutters(c, 77, y - 27, 12, 'leaf')
    window(c, 24, y - 28, ATTIC)
    m, rr, cc, t = slope(c, 9, 110, 38, y - 34, 215, sag=6, sun=-.9)
    green = by_tile(m, rr, cc, noise(c.h, c.w, 20, 216, 14) + (xx - 60) / 170 + (yy - 60) / 300, .45)
    c.fill(green, 'leaf', np.clip(t, 1, 5))
    for px, py, k in ((60, 66, 9), (44, 72, 7), (86, 60, 10), (100, 66, 7), (74, 78, 9), (52, 83, 8), (28, 83, 6), (94, 83, 10), (102, 78, 5), (70, 54, 7), (92, 48, 8)):
        moss(c, px, py, k)
    smoke = chimney(c, 24, 14, 54, 217, 13)
    c.line(91, 42, 92, 27, C('plaster', 4)); c.line(92, 42, 93, 27, C('plaster', 2)); c.dot(91, 36, INK); c.dot(92, 32, INK)
    leafy(c, [(92, 23, 6, 30), (87, 28, 3.4, 10), (97, 28, 3.4, 10)], 218)
    c.map(78, 38, ['.rrr..', 'rrwrr.', '.ww.rr', '.ww.w.'], {'r': C('red', 3), 'w': C('plaster', 4)})
    d = door(c, p.door(2), y, 'leaf')
    woodpile(c, 82, y, 4, 3, 219)
    c.rect(19, y - 8, 39, y - 7, C('timber', 4)); c.rect(19, y - 6, 39, y - 6, C('timber', 1)); c.rect(21, y - 5, 22, y, C('timber', 2)); c.rect(36, y - 5, 37, y, C('timber', 2))
    c.map(22, y - 15, CAT, {'a': C('hair', 3), 'b': C('hair', 2), 'w': C('plaster', 5), 'k': INK})
    close(c, p, d)
    return c, p.facts(d, [smoke])


KITE = '''
......r.....
.....rrw....
....rrrww...
...rrrrwww..
..rrrrrwwww.
.bbbbbbyyyyy
..bbbbbyyyy.
...bbbbyyy..
....bbbyy...
.....bby....
......b.....'''.split()


KITES = {'r': C('red', 3), 'w': C('plaster', 5), 'b': C('blue', 2), 'y': C('flame', 3)}


def kite(c, x, y):
    """The kite and its tail of bows, `x`, `y` its corner."""
    c.map(x, y, KITE, KITES)
    for dx, dy, bow in ((5, 11, 0), (5, 12, 0), (4, 13, 1), (3, 14, 0), (3, 15, 0), (4, 16, 0), (5, 17, 1), (6, 18, 0), (6, 19, 0), (5, 20, 0), (4, 21, 1)):
        c.dot(x + dx, y + dy, C('plaster', 5))
        if bow:
            c.dot(x + dx - 1, y + dy, C('red', 3)); c.dot(x + dx + 1, y + dy, C('red', 2))


def home_tile():
    """Young ones: a bay with roses, and the kite that has been on the roof since spring."""
    c, p = plot(6, 5)
    yy, xx = grid_of(c)
    y = p.y
    wall(c, 14, y - 35, 104, y - 6, 221, 9)
    rubble(c, 13, y - 6, 105, y, 222, 3, 4)
    for x in (14, 37, 102):
        beam(c, x, y - 34, x, y - 6)
    window(c, 19, y - 27, CASEMENT, key=frame('timber', 0, 'thatch'))
    flower_box(c, 18, y - 14, 18, 223)
    m, _, _, t = slope(c, 8, 111, 34, y - 34, 224)
    c.shade(m & (xx > 86) & (yy - 40 - (xx - 86) * .7 > 0) & (xx < 108), -1)
    smoke = brick_stack(c, 25, 13, 48, 225, 13, 2)
    front = gable(c, 84, 58, 27, 20, 226)
    face = (yy > front + 2) & (np.abs(xx - 84) <= 20) & (yy <= y - 6)
    n = noise(c.h, c.w, 11, 227, 7)
    t = np.where(yy - front < np.where(xx < 84, 8, 6), 2, np.where(n > .66, 5, np.where(n < .3, 3, 4)))
    c.fill(face, 'plaster', tidy(np.where(yy - front < 5, 1, t), face, 2))
    rubble(c, 63, y - 6, 105, y, 228, 3, 4)
    beam(c, 64, y - 33, 104, y - 33); beam(c, 64, y - 32, 64, y - 7); beam(c, 102, y - 32, 102, y - 7)
    beam(c, 75, y - 34, 80, y - 39, 2); beam(c, 93, y - 34, 88, y - 39, 2)
    window(c, 79, 70, ATTIC)
    window(c, 76, y - 26, CASEMENT, key=frame('timber', 0, 'thatch')); shutters(c, 76, y - 26, 12, 'woad')
    flower_box(c, 74, y - 13, 20, 229)
    barge(c, 84, 58, 27)
    d = door(c, p.door(2), y, 'woad')
    pane(c, 48, y - 26)
    leafy(c, [(64, y - 3, 4, 16), (62, y - 11, 2.6, 9), (65, y - 19, 3, 10), (63, y - 27, 3.4, 11), (69, y - 32, 3, 9)], 230,
          flowers=[(61, y - 12), (66, y - 19), (62, y - 26), (69, y - 33), (64, y - 5), (67, y - 2)])
    standing(c, kite, 48, 42)
    close(c, p, d)
    return c, p.facts(d, [smoke])


DOVE = '''
.ww......
kewww..w.
.wwwwwwww
..wwwwvv.
...wvv...'''.split()


def boat(c, x, y):
    """A rowing boat turned over, 56 long: `y` its gunwale. Its planks run to the stem, on the right."""
    for i in range(56):
        u = i / 55
        high = 13 if u < .5 else 13 * (1 - ((u - .5) / .5) ** 2.2)
        low = y + round(5 * max(0, u - .6) ** 1.5 * 3)
        for j in range(int(round(high)) + 1):
            dim = (u > .55) + (u > .85)
            if j < 3:
                c.dot(x + i, low - j, C('plaster', (3, 5, 5)[j] - dim))
            else:
                k = (j - 3) % 4
                c.dot(x + i, low - j, C('blue', (1, 2, 2, 3)[k] + (j > 10) - (dim > 1) - (dim > 0) * (k == 3)))
    c.rect(x + 2, y - 15, x + 33, y - 14, C('timber', 3)); c.rect(x + 2, y - 15, x + 30, y - 15, C('timber', 5))
    for (x0, y0), (x1, y1) in (((33, -14), (42, -11)), ((42, -11), (50, -5)), ((50, -5), (57, 5))):  # keel, then stem
        c.line(x + x0, y + y0, x + x1, y + y1, C('timber', 4)); c.line(x + x0, y + y0 + 1, x + x1 - 1, y + y1 + 1, C('timber', 2))
    c.rect(x - 2, y - 11, x - 1, y - 4, C('stone', 1)); c.rect(x - 2, y - 11, x - 2, y - 8, C('stone', 3))  # where the rudder hung


def home_tile_west():
    """A sailor built this one: his boat is the porch, his oars hold it up, and he keeps doves under the ridge."""
    c, p = plot(6, 5)
    yy, xx = grid_of(c)
    y, w = p.y, c.w
    cx = 60
    front = 40 + np.round(np.abs(np.arange(w) - cx) * .92).astype(int)
    rubble(c, 14, y - 44, 105, y, 241, 3, 6, (6, 12))
    face = (yy > front + 2) & (yy <= y - 32) & (xx >= 16) & (xx <= 104)
    n = noise(c.h, w, 11, 242, 7)
    t = np.where(yy - front < np.where(xx < cx, 9, 7), 2, np.where(n > .66, 5, np.where(n < .3, 3, 4)))
    c.fill(face, 'plaster', tidy(np.where(yy - front < 5, 1, t), face, 2))
    for x in (32, 45, 73, 86):
        beam(c, x, int(front[x]) + 3, x, y - 34)
    beam(c, 22, y - 44, 30, y - 53, 2); beam(c, 98, y - 44, 90, y - 53, 2)
    beam(c, 14, y - 34, 105, y - 34, 4)
    c.shade((yy > y - 31) & (yy < y - 27) & (xx > 13) & (xx < 106), -1)
    run_back(c, cx, 51, front, 27, 243, 'tile', SLATE)
    edge_boards(c, cx, 9, 111, front)
    for x, z in ((60, 52), (54, 59), (66, 59), (52, 67), (60, 67), (68, 67)):  # the doves' doors, and their steps
        c.rect(x - 1, z, x + 1, z + 3, INK); c.dot(x - 1, z, C('plaster', 2)); c.dot(x + 1, z, C('plaster', 2))
    for x0, x1, z in ((50, 70, 63), (48, 72, 71)):
        c.rect(x0, z, x1, z, C('timber', 5)); c.rect(x0, z + 1, x1, z + 1, C('timber', 1))
    white = {'w': C('plaster', 5), 'v': C('plaster', 2), 'k': C('hair', 2), 'e': INK}
    standing(c, Cel.map, 61, 58, DOVE, white)
    smoke = chimney(c, 86, 13, 58, 244, 12)
    window(c, 88, y - 22, ROUND, key=frame('stone', 0, 'plaster'))
    d = door(c, p.door(2), y, 'timber')
    c.map(48, y - 26, ['..TTTT..', '.TkkkkR.', 'TkhGggkR', 'TkGgggkR', 'TkGggdkR', 'TkggddkR', '.RkkkkR.', '..RRRR..'], frame('stone', 0))
    c.shade((yy > y - 31) & (yy < y - 25) & (xx > 27) & (xx < 80), -1)
    for x in (31, 71):  # his oars
        c.rect(x, y - 30, x, y - 11, C('timber', 5)); c.rect(x + 1, y - 30, x + 1, y - 11, C('timber', 2))
        c.rect(x - 1, y - 11, x + 2, y, C('plaster', 4)); c.rect(x + 2, y - 11, x + 2, y, C('plaster', 2)); c.rect(x - 1, y - 7, x + 2, y - 5, C('red', 2)); c.dot(x + 2, y - 6, C('red', 1))
    standing(c, boat, 25, y - 30)
    standing(c, Cel.map, 33, y - 50, DOVE, white, flip=True)
    close(c, p, d)
    return c, p.facts(d, [smoke])


def boot_bench(c, y):
    c.rect(97, y - 8, 124, y - 7, C('timber', 4)); c.rect(97, y - 6, 124, y - 6, C('timber', 1)); c.rect(99, y - 5, 100, y, C('timber', 2)); c.rect(121, y - 5, 122, y, C('timber', 2))
    standing(c, boots, 97, y - 9)


def home_wide():
    """A big family: at each child, one more room. Their boots wait by the door, in order."""
    c, p = plot(9, 5)
    yy, xx = grid_of(c)
    y = p.y
    # the first room in stone, the great room in lime, the last one in new boards
    rubble(c, 14, y - 32, 62, y, 251, 3, 6, (6, 12))
    boards(c, 116, y - 30, 154, y - 4, 252, 'timber', 4); rubble(c, 115, y - 4, 155, y, 253, 3, 4)
    window(c, 25, y - 25, CASEMENT, key=frame('timber', 0, 'red')); shutters(c, 25, y - 25, 12, 'madder')
    window(c, 131, y - 23, CASEMENT, key=frame('timber', 1, 'leaf'))
    slope(c, 8, 66, 48, y - 32, 254, sun=-.5)
    slope(c, 108, 160, 56, y - 30, 255, sag=0, sun=.7)
    smoke = chimney(c, 28, 27, 64, 256, 15)
    wall(c, 58, y - 37, 119, y - 6, 257, 9)
    rubble(c, 57, y - 6, 120, y, 258, 3, 4)
    for x in (58, 71, 95, 117):
        beam(c, x, y - 36, x, y - 6)
    window(c, 100, y - 32, CASEMENT, key=frame('timber', 0, 'lilac'))
    slope(c, 52, 125, 31, y - 36, 259)
    for cx in (72, 105):  # two heads under the roof
        front = gable(c, cx, 53, 11, 9, 260 + cx)
        face = (yy > front + 2) & (np.abs(xx - cx) <= 8) & (yy < 73)
        c.fill(face, 'plaster', np.where(yy - front < 5, 2, 4))
        window(c, cx - 5, 60, ATTIC, key=frame('timber', 0, 'petal'))
        c.rect(cx - 9, 69, cx + 9, 70, C('timber', 3)); c.rect(cx - 9, 71, cx + 9, 71, C('timber', 1))
        barge(c, cx, 53, 11)
    top = brick_stack(c, 83, 11, 42, 261, 13, 2)
    lamp = lantern(c, 71, y - 32, left=True)
    d = door(c, p.door(4), y, 'madder')
    c.rect(79, y - 15, 88, y - 4, C('madder', 0)); c.rect(80, y - 14, 87, y - 4, C('madder', 3)); c.rect(83, y - 14, 83, y - 4, C('madder', 2)); c.rect(86, y - 14, 87, y - 4, C('madder', 1)); c.dot(86, y - 9, C('flame', 3))  # and a door in the door
    boot_bench(c, y)
    close(c, p, d)
    return c, p.facts(d, [smoke, top], lamp)


def cottage_moss():
    """Whoever lives here mows the roof: a meadow with its poppies, and a chair on top for the evenings."""
    c, p = plot(6, 4)
    yy, xx = grid_of(c)
    y = p.y
    rubble(c, 15, y - 34, 104, y, 271, 3, 6, (6, 12))
    window(c, 21, y - 25, ROUND, key=frame('timber')); window(c, 76, y - 25, CASEMENT, key=frame('timber', 0, 'hair'))
    m, ridge, foot = straw(c, 5, 114, 32, y - 30, 272, hip=30, sun=.35, ramp='grass', cap=False)
    under = m & (yy > foot - 5)  # the sod is thick: grass, then its earth, with roots hanging
    ends = noise(c.h, c.w, 1.6, 273, 4)
    c.fill(under & (yy > foot - 3), 'earth', np.where(yy > foot - 1, 0, np.where(ends > .5, 2, 1)))
    for k, spots in enumerate((((22, 58), (27, 52), (31, 57), (37, 53), (83, 50), (88, 55), (94, 51), (70, 63)), ((46, 60), (51, 63), (56, 60), (66, 45), (71, 48), (100, 61), (96, 65), (33, 47)))):
        for x, z in spots:
            c.dot(x, z + 1, C('grass', 1)); c.dot(x, z + 2, C('grass', 1))
            c.map(x - 1, z - 1, (['.a.', 'aba', '.c.'], ['.a.', 'aya', '.a.'])[k], {'a': C('plaster', 5) if k else C('red', 3), 'b': C('red', 2), 'c': C('red', 1), 'y': C('flame', 2)})
    smoke = stovepipe(c, 86, 8, 40)
    c.map(46, int(ridge[50]) - 9, CHAIR, {'a': C('timber', 4), 'b': C('timber', 2), 'c': C('red', 2)})
    d = door(c, p.door(2), y, 'copper')
    u = np.hypot(xx - 51.5, yy - y + 21)  # its head is round, in a ring of stones
    head = (yy < y - 20) & (yy > y - 36) & (np.abs(xx - 51.5) < 13)
    c.fill(head & (u > 9) & (u < 12.6), 'stone', np.where((np.arctan2(yy - y + 21, xx - 51.5) * 4.2).astype(int) % 2 == 0, 4, 3)); c.shade(head & (u > 11.6) & (u < 12.6), -2)
    c.fill(head & (u >= 12.6) & (c.c // 8 == RAMP['timber']), 'stone', 1)
    c.fill(head & (u > 8) & (u <= 9), 'timber', 0)
    leafy(c, [(68, y - 2, 4, 14), (100, y - 2, 4, 14), (17, y - 2, 4, 12)], 276, ramp='leaf', flowers=[(67, y - 4), (101, y - 5)])
    close(c, p, d)
    for x, n in ((20, 3), (27, 4), (34, 3), (62, 4), (71, 3), (78, 4), (100, 4), (105, 3)):  # it wants mowing
        z = int(np.flatnonzero(c.a[:, x])[0])
        t = 4 if x < 60 else 3
        c.line(x, z + 1, x, z - n, C('grass', t)); c.line(x - 1, z + 2, x - 3, z - n + 2, C('grass', t - 1)); c.line(x + 1, z + 1, x + 3, z - n + 1, C('grass', t)); c.dot(x, z - n, C('grass', 5))
    return c, p.facts(d, [smoke])


COCK = '''
......rr....
.....aarr...
.....akab...
a....aaa....
aa..aaaa....
aaaaaaaa....
.aaaaaa.....
..aaaa......
....a.......
.n..a..e....
..aaaaaaaa..
....a..a....
....a.......
....a.......'''.split()


def bale(c, x, y, straws):
    """A bale of hay by the wall, and the fork left in it; `y` its foot."""
    yy, xx = grid_of(c)
    c.line(x + 15, y - 24, x + 18, y - 8, C('timber', 5)); c.line(x + 16, y - 24, x + 19, y - 8, C('timber', 2))
    c.map(x + 11, y - 32, ['a..a..a', 'a..a..b', 'a..a..b', 'aa.a.bb', '.aaabb.', '...a...', '...ab..', '...ab..'], {'a': C('stone', 4), 'b': C('stone', 1)})
    m = (xx >= x) & (xx <= x + 22) & (yy >= y - 12) & (yy <= y)
    c.fill(m, 'thatch', np.where(yy < y - 9, 5, np.where(straws > .62, 4, np.where(straws > .3, 3, 2))))
    c.shade(m & (xx > x + 19), -1); c.shade(m & (yy > y - 2), -1)
    for k in (x + 6, x + 16):
        c.rect(k, y - 12, k, y, C('timber', 2))


def farmhouse():
    """Brick between the timbers, the hay kept over the door, the maize drying under the eave."""
    c, p = plot(6, 5)
    yy, xx = grid_of(c)
    y, mid = p.y, p.door(3)
    m = (xx >= 14) & (xx <= 105) & (yy >= y - 48) & (yy <= y - 6)
    bricks(c, m, 281)
    rubble(c, 13, y - 6, 106, y, 282, 3, 4)
    for x in (14, 41, 53, 81, 103):
        beam(c, x, y - 34, x, y - 7)
    beam(c, 14, y - 33, 105, y - 33); beam(c, 17, y - 12, 40, y - 12); beam(c, 84, y - 12, 102, y - 12)
    window(c, 21, y - 28, CASEMENT, key=frame('timber', 1, 'plaster')); window(c, 86, y - 28, CASEMENT, key=frame('timber', 1, 'plaster'))
    # the loft: hay up to its lip
    boards(c, 54, y - 52, 82, y - 33, 283, 'timber', 3)
    c.rect(59, y - 47, 77, y - 33, C('timber', 0)); c.rect(58, y - 48, 78, y - 47, C('timber', 4)); c.rect(58, y - 47, 58, y - 33, C('timber', 4)); c.rect(78, y - 47, 78, y - 33, C('timber', 1))
    straw(c, 5, 114, 32, y - 31, 284, brows=[(mid, 17, 18)], hip=24)
    st = noise(c.h, c.w, 1.3, 285, 7)
    hay = (yy > y - 41 + 3 * np.abs(noise(1, c.w, 3, 286) - .5) * 2 + ((xx - mid) / 8) ** 2) & (yy < y - 32 + 4 * (noise(1, c.w, 2, 287) > .55)) & (xx > 59) & (xx < 78)
    c.fill(hay, 'thatch', np.where(st > .6, 5, np.where(st > .36, 4, 3)))
    smoke = brick_stack(c, 29, 11, 50, 288, 14)
    c.map(80, 18, COCK, {'a': C('stone', 1), 'r': C('red', 2), 'k': C('flame', 3), 'b': C('flame', 2), 'n': C('stone', 1), 'e': C('stone', 1)})
    d = door(c, mid, y, 'water')
    c.rect(d[0], y - 17, d[2], y - 17, C('water', 0)); c.rect(d[0], y - 16, d[2] - 2, y - 16, C('water', 3)); c.dot(d[2] - 2, y - 12, C('flame', 3))  # it opens by halves
    for x, n in ((45, 4), (50, 3)):  # maize by the string
        for i in range(n):
            c.map(x - 1, y - 29 + i * 5, ['.gg.', 'gyyg', 'YyyY', '.Yy.', '.Y..'], {'g': C('grass', 3), 'y': C('flame', 2), 'Y': C('hair', 2)})
    # the first bale, and the fork left in it
    standing(c, bale, 90, y, st)
    close(c, p, d)
    return c, p.facts(d, [smoke])


PHEASANT = '''
.............aa...
............aaab..
............aakaa.
............bab...
............aab...
aa.........aaab...
.aaaa....aaaabb...
...aaaaaaaaaabb...
.....bbaaaaabb....
........bbbbb.....
.........cc.......
.........cc.......'''.split()
SKEP = '''
....aaa....
..aaaaabb..
.aabbbbbbc.
.aaaaaabbb.
aabbbbbbbbc
aaaaaaaabbb
abbbkkbbbbc
aaaakkaabbb
bbbbbbbbbcc'''.split()


def cottage_thatch():
    """The bee-keeper's, limewashed each spring; the thatcher signed his work with a pheasant of straw."""
    c, p = plot(6, 4)
    yy, xx = grid_of(c)
    y = p.y
    wall(c, 14, y - 40, 105, y - 3, 291, 8, warm=4)
    rubble(c, 14, y - 3, 105, y, 292, 3, 4)
    c.shade((xx > 100) & (yy > y - 34), -1)
    window(c, 21, y - 25, CASEMENT, key=frame('earth', 0, 'plaster')); flower_box(c, 20, y - 12, 18, 293)
    window(c, 76, y - 37, ATTIC, key=frame('earth'))
    straw(c, 4, 115, 28, y - 31, 294, brows=[(81, 12, 10)], hip=26, sun=.3)
    smoke = chimney(c, 28, 9, 42, 295, 12)
    stack = (xx >= 26) & (xx <= 41) & (yy >= 9) & (yy <= 40) & (c.c // 8 == RAMP['stone'])
    c.fill(stack, 'plaster', c.c % 8)
    c.map(86, 19, PHEASANT, {'a': C('thatch', 5), 'b': C('thatch', 3), 'c': C('thatch', 2), 'k': INK})
    d = door(c, p.door(2), y, 'earth')
    pane(c, 48, y - 26, 'earth')
    # the hives, and those who come and go
    c.rect(70, y - 6, 108, y - 5, C('timber', 4)); c.rect(70, y - 4, 108, y - 4, C('timber', 1))
    for x in (73, 104):
        c.rect(x, y - 3, x + 1, y, C('timber', 2))
    for x in (71, 84, 97):
        c.map(x, y - 15, SKEP, {'a': C('thatch', 5), 'b': C('thatch', 3), 'c': C('thatch', 2), 'k': INK})
    for x, z in ((69, 82), (79, 85), (92, 81), (95, 86), (104, 83)):
        c.dot(x, z, C('flame', 2)); c.dot(x + 1, z, INK)
    # hollyhocks as high as the eave
    for x, h in ((36, 26), (40, 20), (65, 23)):
        c.line(x, y, x, y - h, C('leaf', 3))
        for i in range(0, h - 2, 4):
            t = 'petal' if x != 40 else 'red'
            c.map(x - 1 + (i // 4) % 2, y - h + i, ['ab', 'bc'] if i < 6 else ['aab', 'abb', '.c.'], {'a': C(t, 3), 'b': C(t, 2), 'c': C('leaf', 3)})
        leafy(c, [(x, y - 2, 3, 9)], 296 + x)
    close(c, p, d)
    return c, p.facts(d, [smoke])


HEART = '''
.TTT...TTR..
TTkkT.TkkTR.
TkghkTkgGkR.
TkhGgtgggdR.
TkGggtggddR.
.TkggtgdkR..
..TkgtgkR...
...TkgkR....
....TkR.....
.....R......'''.split()


def cottage_east():
    """The woodcutter's: round logs, shingles he split himself, and the roof drawn down on one side over his wood."""
    c, p = plot(6, 4)
    yy, xx = grid_of(c)
    y, w, cx = p.y, c.w, 52
    x = np.arange(w)
    front = np.round(np.where(x <= 88, 37 + np.abs(x - cx) * .92, 37 + 36 * .92 + (x - 88) * .5)).astype(int)
    c.rect(86, y - 30, 105, y, C('timber', 0))  # the wood store, under the long side
    woodpile(c, 88, y, 3, 5, 301); beam(c, 103, y - 27, 103, y)
    logs(c, 16, y - 33, 87, y - 4); rubble(c, 13, y - 4, 90, y, 302, 3, 4)
    face = (yy > front + 2) & (yy < y - 33) & (xx >= 17) & (xx <= 87)
    boards(c, 17, 38, 87, y - 34, 303, 'timber', 3)
    c.c = np.where((yy < y - 33) & ~face, -1, c.c)
    beam(c, 16, y - 34, 87, y - 34)
    c.shade((yy > front) & (yy < front + 7) & (yy < y - 33), -1)
    c.map(45, 53, HEART, frame('timber', 1))
    window(c, 67, y - 26, CASEMENT, key=frame('timber', 1, 'red')); shutters(c, 67, y - 26, 12, 'madder')
    run_back(c, cx, (43, 58), front, 26, 304, 'timber', SLATE)
    side = (xx > 60) & (yy < front) & c.a
    n = noise(c.h, w, 12, 305, 8) + (xx - 60) / 120 + (yy - 50) / 110
    m = side & (n > .62) & (c.c // 8 == RAMP['timber'])
    c.fill(m, 'leaf', np.clip(c.c % 8 + 1, 1, 4)); c.shade(m & ~move(m, 0, 1), 1)
    edge_boards(c, cx, 9, 110, front)
    smoke = chimney(c, 25, 9, 46, 306, 12)
    lamp = lantern(c, 39, y - 32, left=True)
    d = door(c, p.door(2), y, 'water')
    # the block, and the axe left in it
    c.rect(15, y - 8, 27, y, C('timber', 2)); c.rect(15, y - 9, 27, y - 7, C('timber', 5)); c.rect(17, y - 8, 25, y - 8, C('timber', 3)); c.rect(15, y - 6, 16, y, C('timber', 3)); c.rect(26, y - 6, 27, y, C('timber', 1))
    c.line(22, y - 10, 30, y - 19, C('timber', 4)); c.line(23, y - 10, 31, y - 19, C('timber', 2))
    c.map(18, y - 14, ['..bbb', '.abbb', 'aabbb', 'aabb.', '.ab..'], {'a': C('stone', 5), 'b': C('stone', 2)})
    close(c, p, d)
    return c, p.facts(d, [smoke], lamp)


WHEEL = '''
.....aaaaa.....
...aabbbbbbb...
..abb..s..bbb..
.abb...s...bbc.
.ab.s..s..s.bc.
ab...s.s.s...bc
ab....sss....bc
abssssaacssssbc
ab....scc....bc
ab...s.s.s...bc
.bb.s..s..s.bc.
.bbb...s...bcc.
..bbb..s..bcc..
...bbbbbbccc...
.....ccccc.....'''.split()


def barn():
    """The barn: boards the red of ten years ago, a broken slope of slates, hay to the lip; by night somebody looks out of it."""
    c, p = plot(4, 6)
    yy, xx = grid_of(c)
    y, w, cx = p.y, c.w, 44
    dx = np.abs(np.arange(w) - cx)
    front = np.round(np.where(dx <= 18, 47 + dx * .62, 47 + 18 * .62 + (dx - 18) * 1.75)).astype(int)
    boards(c, 15, 48, 73, y - 4, 311, 'madder', 2, 6)
    c.c = np.where((yy < front + 2) & c.a, -1, c.c)
    rubble(c, 13, y - 4, 75, y, 312, 3, 4)
    c.shade((yy < front + 9) & (yy > front), -1)
    boards(c, 15, 94, 26, 108, 313, 'timber', 4, 6)  # mended last winter
    run_back(c, cx, 36, front, 29, 314, 'stone', SLATE)
    edge_boards(c, cx, cx - 36, cx + 36, front, 'plaster', 4)
    # the loft
    c.rect(33, 64, 55, 84, C('plaster', 3)); c.rect(33, 64, 55, 65, C('plaster', 5)); c.rect(33, 64, 34, 84, C('plaster', 5)); c.rect(54, 66, 55, 84, C('plaster', 2))
    c.rect(35, 66, 53, 84, INK)
    st = noise(c.h, w, 1.3, 315, 7)
    hay = (yy > 76 + ((xx - 42) / 6) ** 2 * .9 + 2 * (noise(1, w, 2, 316) - .5)) & (yy < 86 + 5 * (noise(1, w, 2, 317) > .5)) & (xx > 34) & (xx < 54)
    c.fill(hay, 'thatch', np.where(st > .6, 5, np.where(st > .34, 4, 3)))
    for x in (46, 50):  # two eyes
        c.dot(x, 72, INK); c.glow[72, x] = C('flame', 3)
    c.rect(42, 57, 46, 60, C('timber', 4)); c.rect(42, 60, 46, 61, C('timber', 1)); c.rect(44, 62, 44, 69, C('timber', 5)); c.map(42, 70, ['..a', 'a.a', 'aaa'], {'a': C('stone', 3)})
    # the great door
    for x0, x1 in ((28, 43), (45, 60)):
        boards(c, x0, y - 33, x1, y, 318 + x0, 'madder', 2, 4)
        t = 4 if x0 == 28 else 3
        c.line(x0, y - 32, x1, y - 18, C('plaster', t - 1)); c.line(x0, y - 31, x1, y - 17, C('plaster', t - 1)); c.line(x1, y - 16, x0, y - 2, C('plaster', t - 1)); c.line(x1, y - 15, x0, y - 1, C('plaster', t - 1))
        for a, b, e, f in ((x0, y - 34, x1, y - 32), (x0, y - 18, x1, y - 16), (x0, y - 2, x1, y), (x0, y - 34, x0 + 1, y), (x1 - 1, y - 34, x1, y)):
            c.rect(a, b, e, f, C('plaster', t)); 
        c.rect(x0, y - 32, x1, y - 32, C('plaster', 2)); c.rect(x0, y - 16, x1, y - 16, C('plaster', 2))
    c.rect(44, y - 33, 44, y, INK); c.rect(26, y - 37, 62, y - 35, C('stone', 1)); c.rect(26, y - 37, 62, y - 37, C('stone', 3))
    c.rect(41, y - 21, 42, y - 13, C('stone', 1)); c.rect(46, y - 21, 47, y - 13, C('stone', 1))
    standing(c, Cel.map, 8, y - 14, WHEEL, {'a': C('timber', 5), 'b': C('timber', 3), 'c': C('timber', 1), 's': C('timber', 4)})
    close(c, p, [28, 0, 61, 0])
    return c, p.facts([45, y - 32, 60, y], [])


def quoins(c, x, y0, y1, right=False):
    """Dressed corner stones, long and short."""
    for i, y in enumerate(range(y1 - 5, y0 - 6, -6)):
        n = 6 if i % 2 else 4
        a = x - n + 1 if right else x
        for yy in range(max(y, y0), y + 6):
            c.rect(a, yy, a + n - 1, yy, C('stone', 2 if yy == y + 5 else (4 if right else 5)))


def finial(c, x, y):
    """A gilt ball and its point; `y` its foot."""
    c.map(x - 2, y - 9, ['..a..', '..a..', '..b..', '.aab.', 'aaabb', 'aabbb', '.bbb.', '..b..', '.abb.'], {'a': C('flame', 3), 'b': C('flame', 1)})


BOX_HEN = '''
..aa.........
.aaab........
aaabb.....a..
..aab....aab.
..aabb..aabbb
..aaabbaabbb.
..aaabbbbbbc.
..aabbbbbbcc.
...abbbbbcc..
....bbbbcc...
.....bbcc....'''.split()


def lawn_house():
    """The city's first: two of everything, a shell over the door, and box trees clipped round with a ruler, till the gardener got to the last."""
    c, p = plot(9, 4)
    yy, xx = grid_of(c)
    y = p.y
    wall(c, 14, y - 40, 153, y - 5, 321, 8)
    ashlar(c, 13, y - 6, 154, y, 322, 4, 7, 16)
    quoins(c, 14, y - 40, y - 7); quoins(c, 153, y - 40, y - 7, True)
    for x in (27, 43, 112, 128):
        window(c, x, y - 29, TALL, key=frame('plaster', 1, 'water'))
        c.rect(x - 1, y - 32, x + 13, y - 31, C('stone', 5)); c.rect(x - 1, y - 30, x + 13, y - 30, C('stone', 2))
    slope(c, 7, 160, 24, y - 40, 323, 'water', hip=26, sag=0, sun=.4)
    for x in (52, 107):
        chimney(c, x, 12, 38, 324 + x, 10)
        stack = (xx >= x - 2) & (xx <= x + 11) & (yy >= 12) & (yy <= 36) & (c.c // 8 == RAMP['stone'])
        c.fill(stack, 'plaster', c.c % 8); pots(c, x, 12, 2)
    for x in (35, 132):
        finial(c, x, 23)
    # the porch
    cx = 84
    front = gable(c, cx, 45, 26, 16, 325, 'water')
    face = (yy > front + 2) & (np.abs(xx - cx) <= 21) & (yy <= y - 33)
    c.fill(face, 'plaster', np.where(yy - front < 5, 2, 4))
    c.map(cx - 6, 55, ['...aabbb...', '.aacabcbbc.', 'aacacbcbcbc', 'acaacbcbbcb', '.acacbcbcb.', '..acacbcb..', '...aacbb...', '....ccc....'], {'a': C('plaster', 5), 'b': C('water', 4), 'c': C('water', 3)})
    c.rect(cx - 23, y - 36, cx + 23, y - 33, C('plaster', 4)); c.rect(cx - 23, y - 36, cx + 10, y - 36, C('plaster', 5)); c.rect(cx - 23, y - 32, cx + 23, y - 32, C('plaster', 1))
    c.rect(cx - 19, y - 31, cx + 19, y - 4, C('plaster', 3)); c.rect(cx - 19, y - 31, cx + 19, y - 28, C('plaster', 1))
    barge_at = [(cx - i, 45 + i + j, (5, 4, 3, 1)[j]) for i in range(27) for j in range(4)] + [(cx + i, 45 + i + j, (4, 3, 2, 0)[j]) for i in range(1, 27) for j in range(4)]
    for x, z, t in barge_at:
        c.dot(x, z, C('plaster', t))
    d = door(c, cx, y, 'water', stone=True)
    for x in (cx - 21, cx + 17):  # its columns
        for j, t in enumerate((5, 5, 4, 3, 2)):
            c.rect(x + j, y - 31, x + j, y - 1, C('plaster', t))
        c.rect(x - 1, y - 32, x + 5, y - 30, C('plaster', 5)); c.rect(x - 1, y - 29, x + 5, y - 29, C('plaster', 2)); c.rect(x - 1, y - 3, x + 5, y, C('plaster', 4)); c.rect(x - 1, y, x + 5, y, C('plaster', 2))
    finial(c, cx, 45)
    for x in (15, 102, 59, 146):  # the box trees
        ball = (xx - x - 3.5) ** 2 + (yy - y + 17) ** 2 <= 31
        c.rect(x + 3, y - 12, x + 4, y - 6, C('timber', 2))
        if x == 146:
            c.map(x - 3, y - 24, BOX_HEN, {'a': C('leaf', 5), 'b': C('leaf', 3), 'c': C('leaf', 2)})
        else:
            c.fill(ball, 'leaf', 3)
            c.fill(ball & ((xx - x - 2) ** 2 + (yy - y + 19) ** 2 <= 9), 'leaf', 5); c.fill(ball & ((xx - x - 5) ** 2 + (yy - y + 15) ** 2 <= 5), 'leaf', 2)
        c.rect(x, y - 6, x + 7, y, C('tile', 3)); c.rect(x, y - 6, x + 7, y - 5, C('tile', 4)); c.rect(x + 6, y - 4, x + 7, y, C('tile', 2)); c.rect(x, y - 4, x + 7, y - 4, C('tile', 1))
    close(c, p, d)
    return c, p.facts(d, [[57, 6], [112, 6]])


def blue_house():
    """The star-gazer's: a round tower, a glass always pointed at something, a brass star on the door."""
    c, p = plot(6, 4)
    yy, xx = grid_of(c)
    y = p.y
    wall(c, 14, y - 36, 80, y - 6, 331, 8); rubble(c, 13, y - 6, 80, y, 332, 4, 4)
    quoins(c, 14, y - 36, y - 7)
    window(c, 20, y - 28, CASEMENT, key=frame('plaster', 1, 'blue')); shutters(c, 20, y - 28, 12, 'woad')
    slope(c, 7, 86, 34, y - 35, 333, 'woad', hip=6, sag=1)
    # a round window in the slope, under its own lid
    lid = (np.hypot((xx - 44) / 9, (yy - 56) / 10) <= 1) & (yy < 60)
    c.fill(lid, 'woad', np.where(xx < 40, 3, np.where(xx < 47, 2, 1))); window(c, 39, 50, ROUND, key=frame('plaster', 1, 'plaster'))
    smoke = chimney(c, 20, 16, 48, 334, 11)
    # the tower: light turns round it
    tx, r = 92, 16
    turn = (xx - tx) / r
    body = (np.abs(turn) <= 1) & (yy >= 44) & (yy <= y)
    n = (noise(c.h, c.w, 8, 335, 6) - .5) * .8
    c.fill(body, 'plaster', tidy(np.clip(np.round(4.6 - np.clip(turn + .45, 0, 2) * 1.9 + n), 1, 5).astype(int), body, 2))
    rubble(c, tx - r - 1, y - 6, tx + r + 1, y, 336, 4, 4)
    c.shade(body & (turn > .55) & (yy > y - 7), -1)
    ring = body & (np.abs(yy - 72 - 2 * (1 - turn ** 2)) < 1.6)
    c.fill(ring, 'woad', np.where(turn < -.2, 3, np.where(turn < .5, 2, 1)))
    window(c, tx - 7, y - 25, CASEMENT, key=frame('plaster', 1, 'blue'))
    c.rect(tx - 7, 56, tx + 5, 68, C('ink', 0)); c.glow[57:69, tx - 6:tx + 6] = C('flame', 3); c.rect(tx - 8, 55, tx + 6, 56, C('plaster', 5)); c.rect(tx - 8, 55, tx - 7, 68, C('plaster', 5)); c.rect(tx + 5, 57, tx + 6, 68, C('plaster', 2)); c.rect(tx - 9, 68, tx + 7, 69, C('plaster', 5)); c.rect(tx - 9, 70, tx + 7, 70, C('plaster', 1))
    top, foot = 11, 50
    cone = (yy >= top) & (yy <= foot + 2.5 * (1 - ((xx - tx) / 21.) ** 2)) & (np.abs(xx - tx) <= .5 + (yy - top) / (foot - top) * 20.5)
    wide = np.maximum((yy - top) / (foot - top) * 20.5, 1)
    c.shade(body & (yy < foot + 8), -1)
    tiled(c, cone, yy - top + 2 - np.round(2.5 * (1 - np.clip((xx - tx) / wide, -1, 1) ** 2)), np.arcsin(np.clip((xx - tx) / wide, -1, 1)) * 14 + 60, 3.3 - np.clip((xx - tx) / wide + .5, 0, 2) * 1.5 + (noise(c.h, c.w, 9, 337) - .5) * .8, 338, 'woad')
    c.c = np.where(cone & ~move(cone, 0, -1) & (yy > foot - 2), C('woad', 0), c.c)
    c.rect(tx, 9, tx, 12, C('flame', 1)); c.map(tx - 5, 2, ['.....a.....', '....aab....', 'aaaaaabbbbb', '..aaaabbb..', '...aaabb...', '...aa.bb...', '..aa...bb..', '..a.....b..'], {'a': C('flame', 3), 'b': C('flame', 2)})
    # the glass
    c.line(tx - 3, 65, tx + 14, 54, C('flame', 2))
    for i, t in enumerate((3, 2, 1, 0)):
        c.line(tx - 1, 62 + i, tx + 9, 56 + i, C('flame', t)); c.line(tx + 9, 54 + i, tx + 16, 50 + i, C('flame', t))
    c.line(tx + 9, 53, tx + 9, 59, C('timber', 1)); c.line(tx + 17, 48, tx + 18, 54, C('blue', 4)); c.line(tx + 16, 48, tx + 17, 54, C('timber', 2))
    c.line(tx + 3, 64, tx + 1, 67, C('timber', 3)); c.line(tx + 4, 64, tx + 5, 67, C('timber', 1))
    lamp = lantern(c, 66, y - 32)
    d = door(c, p.door(2), y, 'timber', stone=True)
    c.map(49, 86, ['..a..', 'aaaab', '.abb.', '.a.b.'], {'a': (C('gilt', 3), C('flame', 3)), 'b': (C('gilt', 2), C('flame', 2))})
    close(c, p, d)
    return c, p.facts(d, [smoke], lamp)


def crimson_house():
    """The one who has it all: a steep roof of old crimson with iron lace on it, a balcony nobody has ever sat on, and a cat's flap in gold."""
    c, p = plot(9, 4)
    yy, xx = grid_of(c)
    y, cx = p.y, 84
    ashlar(c, 14, y - 44, 153, y, 341, 4, 7, 14)
    c.shade((yy < y - 36) & c.a, -1)
    slope(c, 10, 157, 22, y - 44, 342, 'wine', hip=12, sag=0, sun=-.2)
    for x in range(24, 144):  # the iron lace
        k = (x - 24) % 8
        c.dot(x, 18, C('stone', 1)); c.dot(x, 17 - (k in (3, 4, 5)) - (k == 4) * 2, C('stone', 2 if k != 4 else 3))
        if k == 0:
            c.line(x, 14, x, 18, C('stone', 1)); c.dot(x, 13, C('flame', 3))
    for x in (62, 97):
        chimney(c, x, 7, 34, 343 + x, 10); pots(c, x, 7, 2)
    # two wings, their gables cut in curves
    for gx in (31, 137):
        half = 19
        top = 34
        u = np.abs(xx - gx)
        round_ = lambda a: 8 * (1 - np.sqrt(np.clip(1 - ((u - a) / 7) ** 2, 0, 1)))
        line = np.where(u <= 5, top, np.where(u <= 12, top + 2 + round_(5), top + 12 + round_(12)))
        m = (u <= half) & (yy >= line) & (yy <= y)
        keep = c.c.copy(); ashlar(c, gx - half, top, gx + half, y, 344 + gx, 4, 7, 14); c.c = np.where(m, c.c, keep)
        c.shade(m & (xx > gx + 14), -1)
        lip = m & ~(move(m, 0, 2) & move(m, 2, 0) & move(m, -2, 0)) & (yy < top + 24)
        c.fill(lip, 'plaster', np.where(xx < gx + 6, 5, 3)); c.fill(move(lip, 0, 1) & m & ~lip, 'stone', 2)
        finial(c, gx, top)
        window(c, gx - 5, 46, ROUND, key=frame('plaster', 1, 'red'))
        window(c, gx - 6, y - 32, TALL, key=frame('timber', -1, 'red'))
        c.rect(gx - 8, y - 35, gx + 8, y - 34, C('plaster', 5)); c.rect(gx - 8, y - 33, gx + 8, y - 33, C('plaster', 2))
        c.shade((xx > gx + half) & (xx < gx + half + 4) & (yy > 60) & (yy <= y), -1)
    # the balcony on its two brackets, and the crimson that hangs from it
    c.rect(cx - 22, y - 36, cx + 22, y - 33, C('plaster', 4)); c.rect(cx - 22, y - 36, cx + 12, y - 36, C('plaster', 5)); c.rect(cx - 22, y - 32, cx + 22, y - 32, C('plaster', 1))
    c.rect(cx - 7, 41, cx + 7, y - 44, C('timber', 0)); c.map(cx - 6, 43, TALL[:13], frame('timber', -1, 'red'))
    c.rect(cx - 22, y - 46, cx + 22, y - 45, C('plaster', 5)); c.rect(cx - 22, y - 44, cx + 22, y - 44, C('plaster', 2))
    for x in range(cx - 21, cx + 22, 5):
        c.map(x, y - 43, ['aab', 'aab', 'aaa', '.a.', '.b.', 'aab', 'aab'], {'a': C('plaster', 5), 'b': C('plaster', 2)})
    c.shade((yy > y - 32) & (yy < y - 27) & (np.abs(xx - cx) < 24), -1)
    d = door(c, cx, y, 'timber', stone=True)
    lamp = lantern(c, 67, y - 31, left=True); lantern(c, 101, y - 31)
    for x in (57, 104):  # two urns
        c.map(x, y - 10, ['.aaaaaaaab.', '..abbbbbc..', '..aabbbbc..', '..aabbbbc..', '...abbbc...', '....abc....', '....abc....', '...abbbc...', '..aabbbbc..', '..aabbbbc..', '..bbbbbbc..'], {'a': C('plaster', 5), 'b': C('plaster', 3), 'c': C('plaster', 1)})
        leafy(c, [(x + 5, y - 14, 5, 24)], 350 + x, flowers=[(x + 2, y - 15), (x + 6, y - 18), (x + 8, y - 13), (x + 4, y - 12)])
    leafy(c, [(14, y - 4, 4, 18), (13, y - 14, 3, 12), (15, y - 24, 4, 16), (13, y - 34, 3, 11), (17, y - 42, 5, 22), (24, y - 40, 3, 9)], 346, flowers=[(12, y - 13), (16, y - 25), (15, y - 41), (21, y - 42), (14, y - 33)])
    close(c, p, d)
    return c, p.facts(d, [[67, 1], [102, 1]], lamp)


HOMES = [home_moss, home_tile, home_tile_west, home_wide, cottage_moss, farmhouse, cottage_thatch, cottage_east, barn, lawn_house, blue_house, crimson_house]


if __name__ == '__main__':
    from ruins import RUINS
    pack('houses_homes', {f.__name__: f() for f in HOMES + RUINS})
