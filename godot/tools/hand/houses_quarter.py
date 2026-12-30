"""The new quarter, over the river: eight houses of a town that has done well, each known by its shape. `python houses_quarter.py`
draws and packs them all as `houses_quarter`. None is higher than what lies free behind it: 144 px for the row before another."""
from homes import *
from houses_hubs import stuck
from houses_town import barrel, stood, wheel


def spar(c, x0, y0, x1, y1, ramp='oak', wide=3, t=4):
    """masonry's beam in any wood, or painted."""
    for i, k in enumerate({1: (-1,), 2: (0, -2), 3: (0, -1, -3), 4: (0, -1, -1, -3)}[wide]):
        if abs(x1 - x0) >= abs(y1 - y0):
            c.line(x0, y0 + i, x1, y1 + i, C(ramp, max(0, t + k)))
        else:
            c.line(x0 + i, y0, x1 + i, y1, C(ramp, max(0, t + k)))


END = {3: ['aabb', 'abbc', 'abbc', '.bc.'], 5: ['aaaabb', 'abggbc', 'abghbc', '.abbbc', '..abc.', '...c..']}


def jetty(c, x0, x1, y, ramp='oak', every=8, t=4, carved=False, gilt='gilt'):
    """A floor built out over the one under it: its great beam (`y`, 4 rows), the ends of its joists, their shade on the wall.
    `carved`: each end is a scroll with a gilt heart."""
    n = END[5 if carved else 3]
    c.shade((grid_of(c)[0] >= y + 4) & (grid_of(c)[0] < y + 6 + len(n)) & (grid_of(c)[1] >= x0 + 1) & (grid_of(c)[1] <= x1), -2)
    count = max(2, round((x1 - x0 - len(n[0]) - 2) / every) + 1)
    for i in range(count):
        x = x0 + 1 + round(i * (x1 - x0 - 1 - len(n[0])) / (count - 1))
        c.map(x, y + 4, n, {'a': C(ramp, t), 'b': C(ramp, t - 1), 'c': C(ramp, t - 3), 'g': C(gilt, 3), 'h': C(gilt, 1)})
    spar(c, x0, y, x1, y, ramp, 4, t)


def lights(c, x, y, w, h, ramp='oak', t=4, pane=4, head=0, seed=0, sill=True, lead=('ink', 0)):
    """A window of small leaded panes, `w` x `h` of glass whose top left is `x`, `y`; `head`: rows of coloured glass over it."""
    g = rng(seed + x * 7 + y)
    c.rect(x - 1, y - 1, x + w, y + h, C(ramp, t - 2)); c.rect(x - 1, y - 1, x + w, y - 1, C(ramp, t)); c.rect(x - 1, y - 1, x - 1, y + h, C(ramp, t)); c.rect(x + w, y, x + w, y + h, C(ramp, max(0, t - 3)))
    awake = g.random((h // 2 + 2, w // 2 + 2))
    for j in range(h):
        for i in range(w):
            u, v = i % (pane + 1), (j - head) % (pane + 1)
            if u == pane or (v == pane and j >= head) or (head and j == head - 1):
                c.dot(x + i, y + j, C(*lead))
                continue
            k = u + v - int(awake[(j - head) // (pane + 1), i // (pane + 1)] * 3) + 1
            day, night = ({3: 3, 2: 2, 4: 2}.get(k, 1), 4 if k == 3 else 3)
            if head and j < head:
                hue, d = (('madder', 2), ('amber', 3), ('leaf', 3), ('woad', 2))[(i // (pane + 1) + seed) % 4]
                c.dot(x + i, y + j, C(hue, d + (u + j < 2))); c.glow[y + j, x + i] = C({'madder': 'red', 'woad': 'blue'}.get(hue, hue), d + 1)
            else:
                low = i > w - 3 and j > h - 4
                c.dot(x + i, y + j, C('blue', 0 if low else day)); c.glow[y + j, x + i] = C('flame', 2 if low else night)
    if sill:
        c.rect(x - 2, y + h, x + w + 1, y + h, C(ramp, t + 1)); c.rect(x - 2, y + h + 1, x + w + 1, y + h + 1, C(ramp, max(0, t - 3)))


def street(c, p, d):
    """homes.close, for a house on paving: a weed here and there, no more."""
    c.c[p.y + 1:] = c.c[:2] = c.c[:, :2] = c.c[:, -2:] = -1
    c.outline()
    rooted(c, p.y, int(c.a.sum()), d, wild=.12, tall=3)


def arches(c, x0, x1, top, y, at, r, spring, seed, base=4):
    """A wall of dressed stone on round arches, laid over what is painted behind it. `at`: their middles, `r`: half as wide."""
    yy, xx = grid_of(c)
    w = Cel(c.w, c.h)
    ashlar(w, x0, top, x1, y, seed, base, 6, 11)
    hole = np.zeros((c.h, c.w), bool)
    for a in at:
        far, turn = np.hypot(xx - a, yy - spring), np.degrees(np.arctan2(spring - yy, a - xx))
        ring = (far < r + 4.4) & (yy < spring)
        w.fill(ring, 'stone', np.where(xx < a + 2, 5, 4) - ((turn + 10) // 20 % 2 == 0)); w.shade(ring & (far > r + 3.4), -2)
        hole |= (np.abs(xx - a) < r + .5) & (yy >= spring) & (yy <= y) | (far < r + .5) & (yy < spring)
    # each pillar its base and its cap, lit on the left, dark where the arch turns away
    solid = ~hole & (yy >= spring - 1) & (yy <= y) & (xx >= x0) & (xx <= x1)
    w.shade(solid & ~move(solid, -1, 0), -2); w.shade(solid & ~move(solid, 1, 0), 1)
    cap = solid & (yy <= spring + 1) | solid & (yy > y - 4)
    w.fill(cap, 'stone', np.where((yy == spring - 1) | (yy == y - 3), 5, 3)); w.shade(cap & ~move(cap, -1, 0), -2)
    w.c[hole] = -1
    c.shade(hole & ~move(hole, 0, 4), -2); c.shade(hole & ~move(hole, 2, 0), -1)
    c.put(w, 0, 0)
    return hole


# what the crafts have hung over their own arches, seven wide: a hammer, shears, a boot, a loaf, a key, a jug, a horseshoe, a fish, a wheel, a candle
TOOLS = [s.split() for s in ('.aaaab. .aaaab. ...b... ...b... ...b...', '.a...b. ..a.b.. ...a... .bb.aa. .bb.aa.', '..aa... ..ab... ..ab... ..aabb. ..aaaab', '..aaa.. .ababa. aababab abababb .bbbbb.', 'aa..... a.aaaaa aa..b.b ....... .......',
                             '..aab.. ...b.b. ..aabb. .aaab.. ..aab..', '.a...b. .a...b. .a...b. .aa.bb. ..aab..', '....a.. a.aaaa. aaaaaka a.bbbb. ....b..', '..aab.. .a.a.b. .aaaab. .a.a.b. ..abb..', '...a... ...a... ..aab.. ..aab.. .bbbbb.')]
JAR = '''
..kkkk..
.abbbbc.
..abbc..
.aabbcc.
wwwwwwwx
aabbbbcc
aabbbbcc
.abbbcc.
..bbcc..'''.split()
CLOTHS = '''
...aab.....
..aaaab....
.aaaaaabb..
ddeeeeeeeff
ddeeeeeeeff
gghhhhhhhii
gghhhhhhhii
.t.......t.
.t.......t.
.t.......t.'''.split()


FAN = '''
....a....
.a..a..a.
..a.b.a..
aa.bcb.aa
..bcccb..'''.split()
COOPED = '''
...aaaaaa...
..abbbbbba..
.abbbbbbbba.
.aabbbbbbcc.
acaccaccacbd
iIIiiiiiijjj
acabbabbbccd
acabbabbbccd
acabbabbbccd
iIIiiiiiijjj
.cabbabbbcc.
.cabbabbbcc.
..cccccccd..'''.split()


def guildhall():
    """The crafts', all ten under one roof: they walk in under the arches, work behind the tall glass, and quarrel under the gable.
    Each has painted its tool under its window; the fishmonger insisted."""
    c, p = plot(9, 6, 48)
    yy, xx = grid_of(c)
    y, cx = p.y, p.door(4)
    dx = np.abs(xx - cx)
    # ---- the gallery behind the arches: flags, a back wall in the shade, what was made this morning
    ashlar(c, 15, y - 32, 152, y - 6, 801, 1, 6, 12)
    c.rect(15, y - 6, 152, y, C('stone', 3)); c.rect(15, y - 6, 152, y - 6, C('stone', 0)); c.rect(15, y - 3, 152, y - 3, C('stone', 2))
    for x in range(22, 152, 13):
        c.line(x, y - 5, x - 3, y, C('stone', 2))
    for x in (28, 140):
        lights(c, x - 7, y - 23, 14, 9, 'oak', 3, sill=False)
    door(c, cx, y - 3, 'madder', 16, 25, step=False)
    d = [cx - 8, y - 27, cx + 7, y - 3]
    for k, x in enumerate((18, 26)):
        stood(c, x, y - 12 + k * 2, lambda o: o.map(1, 1, JAR, {'k': C('copper', 1), 'a': C('copper', 4), 'b': C('copper', 3), 'c': C('copper', 1), 'w': C(('water', 'amber')[k], 4), 'x': C(('water', 'amber')[k], 2)}), 10, 11)
    stood(c, 49, y - 13, lambda o: o.map(1, 1, CLOTHS, {'a': C('straw', 3), 'b': C('straw', 2), 'd': C('madder', 3), 'e': C('madder', 2), 'f': C('madder', 1), 'g': C('woad', 3), 'h': C('woad', 2), 'i': C('woad', 1), 't': C('oak', 3)}), 13, 12)
    stood(c, 103, y - 17, lambda o: wheel(o, 9, 9, 7.6), 19, 18)
    stood(c, 133, y - 15, lambda o: o.map(1, 1, COOPED, {'a': C('oak', 5), 'b': C('oak', 4), 'c': C('oak', 3), 'd': C('oak', 1), 'i': C('stone', 2), 'I': C('stone', 4), 'j': C('stone', 1)}), 14, 15)
    arches(c, 13, 155, y - 36, y, (28, 56, 84, 112, 140), 11, y - 18, 802)
    c.rect(13, y - 1, 155, y, C('stone', 3)); c.rect(13, y - 1, 155, y - 1, C('stone', 5))
    # ---- the gable: a great one, its point cut off by a hip
    half, top = 77, y - 122
    front = top + np.round(np.clip(np.abs(np.arange(c.w) - cx) - 15, 0, None) * .84).astype(int)
    brick_stack(c, 126, y - 131, y - 80, 807, 12, 2)
    face = (yy > front + 2) & (dx <= 70) & (yy <= y - 36)
    n = .6 * noise(c.h, c.w, 12, 803, 7) + .4 * noise(c.h, c.w, 4, 804, 3)
    c.fill(face, 'plaster', tidy(np.where(yy - front < 7, 2, np.where(n > .64, 5, np.where(n < .3, 3, 4))), face, 2))
    run_back(c, cx, half, front, 12, 805, 'slate', SLATE)
    # ---- first floor: a wall of glass, each craft's panel under it
    a, b = 14, 156
    c.rect(a, y - 51, b, y - 41, C('oak', 2))
    for k in range(10):
        x = a + 4 + k * 14
        lights(c, x, y - 66, 9, 14, 'oak', 4, head=4, seed=k, sill=False)
        ground = (('madder', 1), ('woad', 1), ('pine', 1))[k % 3]
        c.rect(x - 1, y - 49, x + 9, y - 43, C(*ground)); c.rect(x - 1, y - 49, x + 9, y - 49, C(ground[0], 0)); c.rect(x - 1, y - 49, x - 1, y - 43, C(ground[0], 0))
        c.map(x + 1, y - 48, TOOLS[k], {'a': C('gilt', 3), 'b': C('gilt', 2), 'k': C(ground[0], 0)})
    for k in range(11):
        x = a + k * 14
        spar(c, x, y - 68, x, y - 41, 'oak', 3 if k % 2 == 0 else 2, 4)
    spar(c, a, y - 51, b, y - 51, 'oak', 2, 5)
    jetty(c, a - 1, b, y - 40, 'oak', 14, 4, True)
    # ---- the gable's own floors, each a hand's breadth out over the last
    under = Cel(c.w, c.h)  # its timbers, cut where the roof comes down
    for k in range(-5, 6):
        x = cx - 1 + k * 13
        spar(under, x, y - 116, x, y - 70, 'oak', 2, 4)
    for s in (-1, 1):
        spar(under, cx + s * 41, y - 76, cx + s * 52, y - 87, 'oak', 2, 4); spar(under, cx + s * 41, y - 87, cx + s * 52, y - 76, 'oak', 2, 4)
        spar(under, cx + s * 54, y - 76, cx + s * 63, y - 85, 'oak', 2, 4)
        spar(under, cx + s * 21, y - 104, cx + s * 34, y - 117, 'oak', 2, 4)
    c.c = np.where(under.a & face & (yy - front > 4) & (yy < y - 70), under.c, c.c)
    for k in range(6):
        x = cx - 39 + k * 13
        lights(c, x + 2, y - 92, 9, 13, 'oak', 4, seed=k + 3, sill=False)
        c.rect(x, y - 78, x + 12, y - 74, C('madder', 1)); c.map(x + 2, y - 78, FAN, {'a': C('gilt', 3), 'b': C('gilt', 2), 'c': C('madder', 3)})
    c.rect(cx - 40, y - 79, cx + 40, y - 79, C('oak', 5))
    jetty(c, a, b - 1, y - 73, 'oak', 10, 4)
    for k in range(3):
        lights(c, cx - 18 + k * 13, y - 115, 9, 9, 'oak', 4, seed=k + 9, sill=False)
        c.rect(cx - 20 + k * 13, y - 105, cx - 8 + k * 13, y - 102, C('pine', 2)); c.map(cx - 18 + k * 13, y - 106, FAN[1:], {'a': C('gilt', 3), 'b': C('gilt', 2), 'c': C('pine', 4)})
    c.rect(cx - 21, y - 105, cx + 20, y - 105, C('oak', 5))
    jetty(c, cx - 47, cx + 46, y - 101, 'oak', 10, 4)
    edge_boards(c, cx, cx - half, cx + half, front, 'madder', 3)
    # the hip that cuts its point
    f = np.clip((yy - (y - 135)) / 14, 0, 1)
    hip = (yy >= y - 135) & (yy <= y - 120) & (dx <= 2 + 18 * f)
    tiled(c, hip, yy - y + 141, xx - cx + 70, 3.9 - (xx - cx + 20) / 40 * 1.4, 806, 'slate', .7, SLATE)
    c.fill(hip & ~move(hip, 0, -1), 'slate', 0); c.shade((yy > y - 120) & (yy < y - 116) & (dx < 19), -1)
    finial(c, cx, y - 133)
    lamp = lantern(c, cx + 6, y - 30)
    street(c, p, d)
    return c, p.facts(d, [[129, y - 137]], lamp)


ROUND_LOAF = ['.aab..', 'abbab.', 'abbbbc', '.cccd.']
LONG_LOAF = ['..aab', '.abbc', 'abbc.', 'bcc..']
KNOT = ['.aab.aab.', 'a..bab..b', 'a...b...b', '.ab.a.ab.', '..aabbb..']
CRUST = {ch: (C('hair', t), C('hair', max(0, t - 1))) for ch, t in (('a', 4), ('b', 3), ('c', 2), ('d', 1))}
MEAL = '''
...a..b.....
...aabb.....
....rr......
...aabbb....
..aaabbbb...
.aaaabbbbbc.
.aaamabbbbc.
aaammmbbbbcc
aaaamabbbbcc
aaammmbbbbcc
aaaamabbbbcc
.aaabbbbbcc.
..bbbccccc..'''.split()


def bakery():
    """Up before anybody: the oven is outside, for the cat's sake, they say, and half the street warms its back on the chimney."""
    c, p = plot(6, 5, 46)
    yy, xx = grid_of(c)
    y, dc = p.y, p.door(2)
    # ---- brick below, honey lime between timbers above, built out
    bricks(c, (xx >= 14) & (xx <= 82) & (yy >= y - 38) & (yy <= y - 5), 821, 2)
    rubble(c, 13, y - 5, 84, y, 822, 3, 4)
    wall(c, 11, y - 68, 85, y - 38, 823, 9, 'pale', 3)
    for x in (11, 29, 47, 65, 83):
        spar(c, x, y - 66, x, y - 40, 'oak', 3, 3)
    for x0, x1 in ((32, 46), (50, 64)):
        spar(c, x0, y - 42, x1, y - 48, 'oak', 2, 3)
    spar(c, 11, y - 49, 85, y - 49, 'oak', 2, 3)
    lights(c, 16, y - 63, 9, 11, 'plaster', 4, seed=1); lights(c, 70, y - 63, 9, 11, 'plaster', 4, seed=2)
    lights(c, 35, y - 63, 9, 11, 'plaster', 4, seed=3); lights(c, 52, y - 63, 9, 11, 'plaster', 4, seed=4)
    jetty(c, 10, 86, y - 40, 'oak', 9, 3)
    m, rr, cc, t = slope(c, 4, 91, y - 104, y - 67, 824, 'tile', hip=16, sag=2.5, sun=.2)
    for x, z, k in ((14, y - 69, 7), (40, y - 75, 6), (58, y - 69, 5), (30, y - 88, 5)):
        moss(c, x, z, k)
    # ---- the shop: two shelves of it, and the board let down on the street
    a, b, top, foot = 17, 38, y - 31, y - 15
    c.rect(a - 2, top - 2, b + 2, foot + 1, C('oak', 2)); c.rect(a - 2, top - 2, b + 2, top - 1, C('oak', 4)); c.rect(a - 2, top - 2, a - 1, foot, C('oak', 4)); c.rect(b + 2, top, b + 2, foot + 1, C('oak', 1))
    room = (xx >= a) & (xx <= b) & (yy >= top) & (yy <= foot)
    c.fill(room, 'cocoa', np.where(yy < top + 2, 0, 1)); c.glow = np.where(room, C('flame', 3), c.glow)
    for z in (top + 7, foot):
        c.rect(a, z, b, z, C('oak', 4)); c.glow[z, a:b + 1] = C('hair', 1)
    for x, z, rows in ((a + 1, top + 3, ROUND_LOAF), (a + 8, top + 3, ROUND_LOAF), (a + 15, top + 3, ROUND_LOAF), (a + 1, foot - 4, LONG_LOAF), (a + 5, foot - 4, LONG_LOAF), (a + 12, foot - 5, KNOT)):
        c.map(x, z, rows, CRUST)
    spar(c, a - 4, foot + 2, b + 3, foot + 2, 'oak', 3, 5)
    for x in (a - 1, b - 1):
        c.line(x, foot + 5, x + 1, foot + 9, C('oak', 1))
    for x in (a - 2, a + 5, a + 12):
        stood(c, x - 1, foot - 3, lambda o: o.map(1, 1, ROUND_LOAF, CRUST), 8, 7)
    # ---- the oven, and the fattest chimney in town
    rubble(c, 79, y - 33, 106, y, 825, 3, 5, (6, 11))
    c.shade((xx > 100) & (xx <= 106) & (yy >= y - 33), -1)
    for i in range(16):  # its shoulders, tiled
        w = 13 - i * 5 // 15
        c.rect(93 - w, y - 34 - i, 93 + w - 1, y - 34 - i, C('stone', (5, 3, 3, 1)[i % 4] - 0))
        c.rect(93 + w - 3, y - 34 - i, 93 + w - 1, y - 34 - i, C('stone', 1))
    stack = (xx >= 85) & (xx <= 101) & (yy >= y - 116) & (yy <= y - 49)
    bricks(c, stack, 826, 2); c.shade(stack & (xx > 97), -1); c.shade(stack & (xx < 88), 1)
    for z, w in ((y - 118, 11), (y - 100, 9)):
        c.rect(93 - w, z, 93 + w, z + 3, C('tile', 3)); c.rect(93 - w, z, 93 + w - 2, z, C('tile', 5)); c.rect(93 - w, z + 3, 93 + w, z + 3, C('tile', 1)); c.rect(93 + w - 2, z + 1, 93 + w, z + 3, C('tile', 2))
    c.rect(84, y - 119, 102, y - 118, INK); pots(c, 86, y - 119, 3)
    mouth = (np.abs(xx - 92) < 8) & (yy >= y - 20) & (yy <= y - 13) | (np.hypot(xx - 92, (yy - y + 20) * 1.15) < 8) & (yy < y - 20)
    ring = grow(grow(grow(mouth))) & (yy <= y - 13)
    turn = np.degrees(np.arctan2(y - 20 - yy, 92 - xx))
    c.fill(ring, 'tile', np.where(xx < 94, 4, 3) - ((turn + 12) // 24 % 2 == 0)); c.fill(grow(mouth) & (yy <= y - 13), 'ink', 0)
    warm = np.hypot((xx - 94) / 8, (yy - y + 14) / 6)
    c.fill(mouth, 'flame', np.where(warm < .45, 2, np.where(warm < .85, 1, 0))); c.fill(mouth & (warm > 1.25), 'timber', 0)
    c.glow = np.where(mouth, np.where(warm < .5, C('flame', 4), np.where(warm < .9, C('flame', 2), np.where(warm < 1.4, C('flame', 1), C('flame', 0)))), c.glow)
    c.rect(81, y - 12, 104, y - 10, C('stone', 4)); c.rect(81, y - 12, 104, y - 12, C('stone', 5)); c.rect(81, y - 9, 104, y - 9, C('stone', 0))
    c.map(86, y - 16, ['.aab.', 'abbbc', 'bbccc'], CRUST)
    c.rect(84, y - 8, 101, y, C('timber', 0)); woodpile(c, 84, y, 3, 2, 827)
    for x, flip in ((69, True), (54, False)):  # who sleeps against it
        stood(c, x, y - 111, lambda o: o.map(1, 1, DOVE, {'w': C('stone', 4 - (x < 60)), 'v': C('stone', 2), 'k': C('hair', 2), 'e': INK}, flip=flip), 11, 7)
    # ---- the door, and this week's flour
    d = door(c, dc, y, 'copper')
    pane(c, dc - 4, y - 26, 'oak')
    flour = {'a': C('canvas', 5), 'b': C('canvas', 4), 'c': C('canvas', 2), 'r': C('madder', 2), 'm': C('amber', 2)}
    stood(c, 67, y - 18, lambda o: o.map(1, 1, MEAL, flour, flip=True), 14, 15)
    stood(c, 62, y - 13, lambda o: o.map(1, 1, MEAL, flour), 14, 15)
    lamp = lantern(c, dc + 13, y - 32)
    street(c, p, d)
    return c, p.facts(d, [[93, y - 124]], lamp)


HOUSES = [guildhall, bakery]


if __name__ == '__main__':
    pack('houses_quarter', {f.__name__: f() for f in HOUSES})
