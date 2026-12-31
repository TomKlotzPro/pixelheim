"""The new quarter, over the river: eight houses of a town that has done well, each known by its shape. `python houses_quarter.py`
draws and packs them all as `houses_quarter`. None is higher than what lies free behind it: 144 px for the row before another."""
from homes import *
from houses_hubs import clapboard
from houses_town import CLOCK, pipe, stood, wheel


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
    return c, p.facts(d, [[93, y - 124]], lamp, flame=[93, y - 20])


def pennon(c, x, y, foot, ramp, long=15):
    """A long flag on its pole, its top at `x`, `y`: two tails, a gilt band by the pole. Returns its box, for the wind."""
    c.rect(x, y, x, foot, C('oak', 5)); c.rect(x + 1, y, x + 1, foot, C('oak', 2)); c.dot(x, y - 1, C('gilt', 4)); c.dot(x + 1, y - 1, C('gilt', 2))
    for i in range(long):
        dip = round(1.3 * np.sin(i / 2.6))
        for j in range(8):
            if i > long - 5 and abs(j - 3.5) < i - long + 5:
                continue
            t = 3 - (np.sin(i / 2.6 + .9) > .2) - (j > 5)
            c.dot(x + 2 + i, y + 1 + j + dip, C('gilt', 3 - (j > 5)) if i in (2, 3) else C(ramp, t))
    return [x, y, long + 3, 11]


def drapes(c, cx, half, top, foot, ramp='wine'):
    """A pair of heavy curtains in a doorway `2 * half` wide, drawn aside and tied; stars painted on them, a gilt hem."""
    tie = top + (foot - top) * 3 // 5
    for y in range(top, foot + 1):
        f = (y - top) / (tie - top)
        inner = 3 + 6 * min(1, f) ** 1.4 if y <= tie else 9 - 2.5 * ((y - tie) / (foot - tie)) ** .6
        for i in range(half + 1):
            if i < inner:
                continue
            u = (i - inner) / (half + .01 - inner)
            for x, late in ((cx - i, 0), (cx - 1 + i, 1)):
                t = (3, 1, 2, 3, 1, 2)[int(u * 5.99)] - late * (u > .3)
                c.dot(x, y, C('gilt', 3 - late) if i < inner + 1 or y in (tie, tie + 1) or y == foot else C(ramp, max(0, t)))
    for x, y in ((cx - half + 3, top + 9), (cx - 6, top + 7), (cx - half + 5, top + 15), (cx + half - 5, top + 10), (cx + 5, top + 8), (cx + half - 4, top + 16)):
        c.dot(x, y, C('gilt', 4)); c.dot(x + 1, y, C('gilt', 2))
    for x in range(cx - half, cx + half):  # the pelmet
        k = (x - cx + half) % 7
        for j in range(5 + (0, 1, 2, 2, 2, 1, 0)[k]):
            c.dot(x, top + j, C(ramp, (3, 3, 2, 2, 2, 1, 1)[k] - (x > cx + 4) * (k < 6)))
        c.dot(x, top + 5 + (0, 1, 2, 2, 2, 1, 0)[k], C('gilt', 3 - (x > cx)))


WAVE = '''
...www.....www.....www....
..wwaaw...wwaaw...wwaaw...
.waa..ww.waa..ww.waa..ww..
.wa....wwwa....wwwa....ww.
.wab...awab...aawab...aaaw
.abbbaaabbbbaaaabbbbaaaaab
bbbbbbbbbbbbbbbbbbbbbbbbbb
bcbbbbcbbbbbbcbbbbbcbbbbbc
cccccccccccccccccccccccccc'''.split()
MOON = '''
...aaa...
..aab....
.aab.....
.aab.....
.aabb....
..aabbbb.
...bbb...'''.split()


def playhouse():
    """Round, so that nobody can be sent to sit in a corner. The sky over the door is painted, the one over the pit is not,
    and the sea, all two boards of it, is out by the wall to dry."""
    c, p = plot(9, 6, 48)
    yy, xx = grid_of(c)
    y, cx, R = p.y, p.door(4), 69
    x1 = np.arange(c.w)
    far = np.abs(x1 - cx)
    lift = np.round(np.interp(far, (18, 49, 68), (0, 4, 10))).astype(int)  # its sides turn away: each stands a little further off
    side = np.searchsorted((-67, -49, -18, 18, 49), x1 - cx, 'right') - 1  # which of the five we see
    # ---- the wall, drawn flat, then turned
    flat = Cel(c.w, c.h)
    wall(flat, cx - R, y - 66, cx + R, y - 6, 841, 10)
    rubble(flat, cx - R, y - 7, cx + R, y, 842, 3, 4)
    for z in (y - 45, y - 27):
        spar(flat, cx - R, z, cx + R, z, 'oak', 3, 3)
    for a, e in ((-67, -49), (-49, -18), (18, 49), (49, 67)):
        for z in (y - 58, y - 40):
            for k in (((a + e) // 2,) if e - a < 20 else (a + 9, e - 7)):
                lights(flat, cx + k - 2, z, 5, 10, 'oak', 3, pane=2, seed=k, sill=True)
        if a != -49:
            spar(flat, cx + a + 3, y - 9, cx + e - 2, y - 23, 'oak', 2, 3)
    lights(flat, cx - 12, y - 58, 5, 10, 'oak', 3, pane=2); lights(flat, cx + 7, y - 58, 5, 10, 'oak', 3, pane=2)
    for e in (-67, -49, -18, 18, 49, 67):
        spar(flat, cx + e - 1, y - 66, cx + e - 1, y - 5, 'oak', 3, 4)
    for k, by in ((3, -1), (4, -2)):
        flat.shade(np.broadcast_to(side == k, flat.a.shape), by)
    for x in range(c.w):
        up = lift[x]
        c.c[:c.h - up, x], c.glow[:c.h - up, x] = flat.c[up:, x], flat.glow[up:, x]
    # ---- the roof: a ring of reed, open in the middle
    rim, wide, tall = y - 86, 50, 9
    eave_ = (y - 60 - lift).astype(int)
    end = int(eave_[cx + 68]) + 2
    out = np.where(far <= wide, rim + tall * np.sqrt(np.clip(1 - (far / wide) ** 2, 0, 1)), rim + (end - rim) * (1 - np.sqrt(np.clip(1 - ((far - wide) / 29.) ** 2, 0, 1))))
    # what shows through it: the far galleries, somebody's supper, and the light of whatever is on
    pit = np.hypot((xx - cx) / wide, (yy - rim) / tall) <= 1
    deep = yy - rim + tall * np.sqrt(np.clip(1 - ((xx - cx) / wide) ** 2, 0, 1))  # rows down from its far edge
    c.fill(pit, 'timber', np.where(deep < 11, 0, 1)); c.shade(pit & (deep >= 14), -1)
    near = np.abs(xx - cx) / wide
    c.glow = np.where(pit, np.where(deep < 11, np.where(near < .55, C('flame', 2), C('flame', 1)), np.where(near < .35, C('flame', 3), np.where(near < .7, C('flame', 2), C('flame', 1)))), c.glow)
    for z, n in ((0, 1), (5, 2), (10, 2)):
        line = pit & (deep >= z) & (deep < z + n)
        c.fill(line, 'oak', np.where(xx < cx, 4, 3) - (deep >= z + 1)); c.glow = np.where(line, C('oak', 2), c.glow)
    for k in (-41, -31, -19, -7, 6, 18, 30, 40):
        post = pit & (xx == cx + k) & (deep < 11)
        c.fill(post, 'oak', 3); c.glow = np.where(post, C('oak', 1), c.glow)
    for k, z, ramp in ((-36, 4, 'madder'), (-33, 4, 'straw'), (-13, 4, 'woad'), (-10, 9, 'madder'), (12, 4, 'pine'), (15, 4, 'plaster'), (23, 9, 'woad'), (26, 9, 'straw'), (-24, 9, 'plaster')):  # who came early
        for m, matter in ((pit & (np.abs(xx - cx - k) < 1.5) & (deep >= z - 1) & (deep < z + 1), (ramp, 2)), (pit & (xx == cx + k) & (deep >= z - 3) & (deep < z - 1), ('skin', 2))):
            c.fill(m, *matter); c.glow = np.where(m, C('timber', 1), c.glow)
    # its far edge, then the hut over the stage and its two flags
    back = (np.hypot((xx - cx) / (wide + 3), (yy - rim + 1) / (tall + 4)) <= 1) & (yy < rim) & ~pit
    c.fill(back, 'thatch', np.where(xx < cx - 10, 4, np.where(xx < cx + 25, 3, 2)))
    hut = Cel(c.w, c.h)
    wall(hut, cx - 19, y - 105, cx + 18, y - 93, 843, 4)
    for x in (cx - 19, cx - 7, cx + 5, cx + 16):
        spar(hut, x, y - 105, x, y - 93, 'oak', 3, 4)
    lights(hut, cx - 3, y - 102, 7, 6, 'oak', 4, pane=3, sill=False)
    sway = [pennon(hut, cx - 21, y - 140, y - 104, 'red'), pennon(hut, cx + 19, y - 134, y - 104, 'blue')]
    slope(hut, cx - 25, cx + 24, y - 119, y - 105, 844, 'tile', hip=9, sag=0, sun=-.4)
    hut.outline()
    hut.c[(yy >= rim - tall - 1) & ~(yy < rim - tall + (1 - np.sqrt(np.clip(1 - ((xx - cx) / wide) ** 2, 0, 1))) * tall)] = -1
    c.put(hut, 0, 0)
    ring = (yy >= out) & (yy <= eave_[None, :] + 3) & (far <= 78)[None, :]
    f = np.clip((yy - out) / np.maximum(eave_ + 3 - out, 1), 0, 1)
    u = (xx - cx) / 78.
    streak = noise(c.h, c.w, 1.35, 845, 12)[yy, np.clip((cx + (xx - cx) * (1 - .22 * f)).astype(int), 0, c.w - 1)] - .5
    layer = (f * 2.2 + (noise(c.h, c.w, 9, 846) - .5) * .2) % 1
    v = 4.1 - u * .8 - f * .7 + streak * 1.5 - (layer < .14) * 1.1 + (layer > .86) * .5 - (side > 2) * .4 + (noise(c.h, c.w, 22, 847, 12) - .5) * 1.2
    c.fill(ring, 'thatch', tidy(np.clip(np.round(v), 1, 5).astype(int), ring, 1))
    rimmed = ring & (yy < out + 4) & (far <= wide + 6)[None, :]
    c.fill(rimmed, 'thatch', np.where(yy < out + 1, 5, np.where((xx + yy) % 5 < 2, 3, 4)) - (xx > cx + 26)); c.shade(ring & (yy >= out + 4) & (yy < out + 5) & (far <= wide + 6)[None, :], -1)
    cut = ring & (yy > eave_ - 2)
    c.roofed(ring & ~cut)
    ends = noise(c.h, c.w, 1.3, 848, 4)
    c.fill(cut, 'thatch', np.where(yy > eave_ + 2, 0, np.where(yy > eave_ - 1, np.where(ends > .6, 2, 1), np.where(ends > .4, 4, 3))) - (xx > cx + 49))
    for e in (-67, -49, -18, 18, 49, 67):  # the ribs where two sides meet
        for z in range(int(out[cx + e]) + 4, int(eave_[cx + e]) - 1):
            k = cx + round(e * (.86 + .14 * (z - out[cx + e]) / max(1, eave_[cx + e] - out[cx + e])))
            c.dot(k, z, C('thatch', 5 if e < 20 else 4)); c.dot(k + 1, z, C('thatch', 2))
    shade = (yy > eave_ + 3) & (yy <= eave_ + 8) & (far <= R)[None, :]
    c.shade(shade & c.a, -1)
    # ---- the porch: a painted sky on two posts, the curtain, and a light a long way in
    way = (np.abs(xx - cx + .5) < 14) & (yy >= y - 37) & (yy <= y - 3)
    c.fill(way, 'ink', 0)
    floor = way & (yy > y - 14) & (np.abs(xx - cx + .5) < 3 + (yy - y + 14) * .9)
    c.fill(floor, 'timber', np.where(yy > y - 7, 2, 1)); c.fill(way & ~floor & (yy > y - 30), 'timber', 0)
    far_door = (np.abs(xx - cx + .5) < 3) & (yy > y - 24) & (yy <= y - 14)
    c.fill(far_door, 'earth', np.where(yy < y - 21, 1, 2))
    c.glow = np.where(way, np.where(far_door, C('flame', 3), np.where(floor, np.where(yy > y - 6, C('flame', 0), np.where(yy > y - 10, C('flame', 1), C('flame', 2))), np.where(yy > y - 28, C('flame', 0), C('hair', 0)))), c.glow)
    drapes(c, cx, 14, y - 37, y - 3)
    sky = (np.hypot((xx - cx + .5) / 20, (yy - y + 40) / 16) <= 1) & (yy <= y - 40)
    c.fill(sky, 'woad', np.where(yy < y - 50, 0, 1))
    edge = sky & ~(np.hypot((xx - cx + .5) / 17, (yy - y + 40) / 13) <= 1)
    c.fill(edge, 'madder', np.where(xx < cx + 4, 3, 2)); c.fill(edge & ~move(edge, 0, 1) & (np.hypot((xx - cx + .5) / 19, (yy - y + 40) / 15) > 1), 'gilt', 3)
    c.map(cx - 5, y - 50, MOON, {'a': C('gilt', 4), 'b': C('gilt', 2)})
    for x, z in ((cx - 12, y - 44), (cx + 8, y - 49), (cx + 12, y - 43), (cx - 8, y - 49), (cx + 5, y - 43)):
        c.dot(x, z, C('gilt', 4)); c.dot(x, z + 1, C('gilt', 2))
    for x, t in ((cx - 18, 5), (cx + 14, 4)):
        spar(c, x, y - 38, x, y - 2, 'oak', 4, t); c.rect(x - 1, y - 4, x + 4, y - 1, C('stone', 3)); c.rect(x - 1, y - 4, x + 4, y - 4, C('stone', 5))
        c.rect(x, y - 22, x + 3, y - 21, C('gilt', 3 - (x > cx)))
    spar(c, cx - 21, y - 41, cx + 20, y - 41, 'oak', 4, 5)
    c.shade((yy > y - 38) & (yy < y - 34) & (np.abs(xx - cx + .5) < 14), -1)
    c.rect(cx - 17, y - 2, cx + 16, y, C('stone', 2)); c.rect(cx - 16, y - 2, cx + 15, y - 1, C('stone', 4)); c.rect(cx - 13, y - 2, cx + 12, y - 2, C('stone', 5))
    d = [cx - 8, y - 32, cx + 7, y - 3]
    lamp = lantern(c, cx - 19, y - 32, left=True)
    # ---- tonight's bills, and the sea
    for x, z, a, k in ((cx - 46, y - 25, 'madder', 0), (cx - 37, y - 23, 'woad', 1)):
        c.rect(x, z, x + 7, z + 9, C('plaster', 5)); c.rect(x + 7, z, x + 7, z + 9, C('plaster', 2)); c.rect(x, z + 9, x + 7, z + 9, C('plaster', 2)); c.dot(x + 3, z, C('madder', 1))
        c.map(x + 1, z + 2, (['b.b.b', 'bbbbb', 'bbbbb'], ['..b..', '.bbb.', 'bbbbb', '.bbb.'])[k], {'b': C(a, 2)}); c.rect(x + 1, z + 7, x + 5, z + 7, C('plaster', 1))
    for x, z, late in ((cx + 25, y - 13, 0), (cx + 31, y - 11, 1)):
        stood(c, x, z, lambda o: o.map(1, 1, WAVE, {'w': C('plaster', 5 - late), 'a': C('woad', 3), 'b': C('woad', 2), 'c': C('woad', 1)}), 28, 11)
    c.c[p.y + 1:] = c.c[:2] = c.c[:, :2] = c.c[:, -2:] = -1
    c.outline()
    return c, p.facts(d, [], lamp, sway=sway, flame=[cx, y - 16])


def glazed(c, m, seed, light, laid):
    """Small flat glazed tiles, 6 wide and 4 a course, each one tone. `laid(a, b)` says which ramp a tile is, and how many tones up: `a` and
    `b` count the slanting rows it is in, one falling to the left and one to the right (always even)."""
    g = rng(seed)
    yy, xx = grid_of(c)
    r = yy // 4
    u = xx + (r % 2) * 3 + 60
    k, i, j = u // 6, u % 6, yy % 4
    half = 2 * k - r % 2
    age = g.choice([0] * 12 + [1, -1], (c.h // 4 + 2, c.w // 6 + 24))[r, k]
    lit = np.zeros(m.shape)
    for key in np.unique((r * 200 + k)[m]):  # the light at its middle, for all of it
        one = m & (r * 200 + k == key)
        lit[one] = np.round(light[one].mean())
    ramps, up = laid(half + r, half - r)
    tone = lit + age + up - (j == 3) - (i == 5) * (age >= 0) + ((j == 0) & (i < 3) & (age > 0))
    for name in np.unique(ramps[m]):
        c.fill(m & (ramps == name), name, np.clip(tone, 0, 5))
    c.roofed(m)


def bars(c, x, y, w, h, lit=True):
    """A small window that trusts nobody: a deep stone frame, `w` x `h` of dark glass, iron across it."""
    c.rect(x - 3, y - 3, x + w + 2, y + h + 2, C('stone', 4)); c.rect(x - 3, y - 3, x + w + 2, y - 3, C('stone', 5)); c.rect(x + w + 1, y - 2, x + w + 2, y + h + 2, C('stone', 2)); c.rect(x - 3, y + h + 2, x + w + 2, y + h + 2, C('stone', 1))
    c.rect(x - 1, y - 1, x + w, y + h, C('ink', 0))
    for j in range(h):
        for i in range(w):
            k = (i + j) % 9
            c.dot(x + i, y + j, C('blue', 2 if k == 2 else 1 if k in (1, 3) else 0))
            if lit:
                c.glow[y + j, x + i] = C('flame', 4 if k == 2 else 3)
    for i in range(1, w, 3):
        c.rect(x + i, y - 1, x + i, y + h, C('tar', 3)); c.dot(x + i, y, C('tar', 5)); c.dot(x + i, y + h, C('tar', 1))
    c.rect(x - 1, y + h // 2, x + w, y + h // 2, C('tar', 4)); c.rect(x - 1, y + h // 2 + 1, x + w, y + h // 2 + 1, C('tar', 1))


def iron_door(c, cx, y):
    """Twelve plates of iron, sixty rivets, and a knocker hung a little too high. Returns its opening."""
    x0, x1, y0, y1 = cx - 9, cx + 8, y - 33, y - 3
    c.rect(x0 - 5, y0 - 5, x1 + 5, y1, C('stone', 4)); c.rect(x0 - 5, y0 - 5, x0 - 4, y1, C('stone', 5)); c.rect(x1 + 5, y0 - 4, x1 + 5, y1, C('stone', 1)); c.rect(x1 + 4, y0 - 4, x1 + 4, y1, C('stone', 2))
    for k in range(y0 + 1, y1, 7):
        c.rect(x0 - 5, k, x0 - 1, k, C('stone', 2)); c.rect(x1 + 1, k, x1 + 4, k, C('stone', 1))
    c.rect(x0 - 7, y0 - 8, x1 + 7, y0 - 5, C('stone', 4)); c.rect(x0 - 7, y0 - 8, x1 + 7, y0 - 8, C('stone', 5)); c.rect(x0 - 7, y0 - 5, x1 + 7, y0 - 5, C('stone', 1)); c.rect(x0 - 1, y0 - 1, x1 + 1, y1, C('ink', 0))
    for i, (a, b) in enumerate(((x0, cx - 1), (cx + 1, x1))):
        for j, (p, q) in enumerate(((y0, y0 + 9), (y0 + 10, y0 + 20), (y0 + 21, y1))):
            t = 3 - i - (j == 2)
            c.rect(a, p, b, q, C('tar', t)); c.rect(a, p, b, p, C('tar', t + 1)); c.rect(a, p, a, q, C('tar', t + 1)); c.rect(a, q, b, q, C('tar', t - 1)); c.rect(b, p, b, q, C('tar', t - 1))
            for x, z in ((a + 1, p + 2), (b - 1, p + 2), (a + 1, q - 2), (b - 1, q - 2)):
                c.dot(x, z, C('tar', min(5, t + 2))); c.dot(x, z + 1, C('tar', max(0, t - 2)))
    c.rect(x0, y0, x1, y0 + 1, C('tar', 0))
    c.map(cx + 2, y0 + 12, ['.g.', 'g.h', 'g.h', '.h.'], {'g': C('gilt', 3), 'h': C('gilt', 1)}); c.map(cx - 5, y0 + 13, ['gg', 'gh', '.h'], {'g': C('gilt', 3), 'h': C('gilt', 1)})
    for k, w in ((0, 9), (1, 12)):
        z = y - 2 + k * 2 - (k == 0)
        c.rect(x0 - w + 2, z, x1 + w - 2, z + 1, C('stone', 4 - k)); c.rect(x0 - w + 2, z, x1 + w - 4, z, C('stone', 5))
    return [x0, y0, x1, y1]


POTTED = '''
..rR..r..
.rRr.rRr.
..r.g.r..
.gg.ggg..
..ggggg..
.aaaaaab.
.aaaabbb.
..aaabb..
..aabbc..
..aabbc..
..abbbc..'''.split()


def counting_house():
    """Where the town keeps what it has. Nothing here was cheap but the welcome: the windows are barred, the door is iron, the geranium is
    chained. The roof is glazed in three colours and can be seen from the taxed end of the valley, which was the idea."""
    c, p = plot(9, 6, 60)
    yy, xx = grid_of(c)
    y, cx = p.y, p.door(4)
    # ---- two storeys of the best stone, the lower one cut deep
    ashlar(c, 17, y - 68, 151, y - 38, 861, 4, 7, 15)
    ashlar(c, 15, y - 38, 153, y, 862, 4, 8, 18)
    low = (xx >= 15) & (xx <= 153) & (yy >= y - 38) & (yy <= y)
    k = (yy - y + 38) % 8
    c.fill(low & (k == 7), 'stone', 1); c.fill(low & (k == 0), 'stone', 5)
    c.rect(13, y - 6, 155, y, C('stone', 3)); c.rect(13, y - 6, 155, y - 6, C('stone', 5)); c.rect(13, y - 5, 155, y - 5, C('stone', 4)); c.rect(13, y, 155, y, C('stone', 2))
    c.shade((xx > 138) & (yy < y - 6) & (yy > y - 69), -1)
    quoins(c, 17, y - 68, y - 42); quoins(c, 151, y - 68, y - 42, True)
    c.rect(13, y - 41, 155, y - 38, C('stone', 4)); c.rect(13, y - 41, 155, y - 41, C('stone', 5)); c.rect(13, y - 38, 155, y - 38, C('stone', 1)); c.shade((yy > y - 38) & (yy < y - 34) & (xx > 14) & (xx < 154), -1)
    for x in (24, 41, 118, 135):
        bars(c, x, y - 29, 9, 11)
        lights(c, x, y - 60, 9, 14, 'plaster', 4, seed=x, sill=False, lead=('tar', 0))
    for x in (24, 118):
        shutters(c, x - 2, y - 61, 16, 'pine', 30)
        c.rect(x - 7, y - 65, x + 32, y - 63, C('stone', 5)); c.rect(x - 7, y - 62, x + 32, y - 62, C('stone', 1)); c.rect(x - 7, y - 45, x + 32, y - 44, C('stone', 5)); c.rect(x - 7, y - 43, x + 32, y - 43, C('stone', 1))
    # ---- the middle, a step forward, up to the clock
    ashlar(c, cx - 19, y - 68, cx + 18, y - 38, 863, 4, 7, 13)
    quoins(c, cx - 19, y - 68, y - 42); quoins(c, cx + 18, y - 68, y - 42, True)
    c.shade((xx > cx + 18) & (xx < cx + 23) & (yy > y - 68) & (yy < y - 41), -1)
    lights(c, cx - 7, y - 60, 14, 14, 'plaster', 4, seed=5, sill=False, lead=('tar', 0))
    c.rect(cx - 11, y - 65, cx + 10, y - 63, C('stone', 5)); c.rect(cx - 11, y - 62, cx + 10, y - 62, C('stone', 1)); c.rect(cx - 11, y - 45, cx + 10, y - 44, C('stone', 5)); c.rect(cx - 11, y - 43, cx + 10, y - 43, C('stone', 1))
    # ---- one very good roof
    x0, x1, top, foot, hip = 8, 160, y - 120, y - 70, 25
    f = np.clip((yy - top) / (foot - top), 0, 1)
    draw = hip * (1 - f) ** .75
    m = (yy >= top) & (yy <= foot) & (xx >= x0 + draw) & (xx <= x1 - draw)
    n = noise(c.h, c.w, 26, 864, 14)
    gleam = np.exp(-((xx + yy * .7 - 92) / 16.) ** 2)  # the sky in it
    light = 2.8 - (xx - 84) / 76 * .6 - f * .35 + (n - .5) * .5 + gleam * .7 - (xx > x1 - draw - 13) * .8

    def lozenges(p_, q_):
        a, b = (p_ - 2) % 10, (q_ - 2) % 10
        on, heart = (a == 0) | (b == 0), np.isin(a, (4, 6)) & np.isin(b, (4, 6))
        return np.where(on, 'amber', np.where(heart, 'madder', 'pine')), np.where(on, 0, np.where(heart, -.4, -.2))

    glazed(c, m, 865, light, lozenges)
    c.shade(m & (xx < x0 + draw + 2), 1)
    c.shade(m & (yy > foot - 2), -1); c.rect(x0 + 1, foot + 1, x1 - 1, foot + 1, INK)
    c.rect(x0 + 3, foot + 2, x1 - 3, foot + 4, C('stone', 4)); c.rect(x0 + 3, foot + 2, x1 - 3, foot + 2, C('stone', 5)); c.rect(x0 + 3, foot + 4, x1 - 3, foot + 4, C('stone', 1))
    for x in range(x0 + 6, x1 - 5, 6):
        c.rect(x, foot + 5, x + 2, foot + 6, C('stone', 4 - (x > 110))); c.dot(x + 2, foot + 6, C('stone', 1))
    c.shade((yy > foot + 4) & (yy < foot + 9) & (xx > 16) & (xx < 152) & (c.c // 8 == RAMP['stone']), -1)
    a, b = x0 + hip, x1 - hip
    for x in range(a - 1, b + 2):  # a crest of gilt iron
        c.dot(x, top - 1, C('gilt', 3 - (x > cx) - (x % 9 == 0))); c.dot(x, top, C('gilt', 1))
        if (x - a) % 6 == 2:
            c.map(x - 1, top - 4, ['.a.', 'aab', '.b.'], {'a': C('gilt', 3), 'b': C('gilt', 1)})
    for x in (a, b):
        finial(c, x, top)
    # ---- its two stacks, and the clock: what is late costs more
    for x, z in ((40, y - 134), (118, y - 134)):
        chimney(c, x, z, y - 104, 866 + x, 10); ashlar(c, x, z + 7, x + 9, y - 107, 867 + x, 4 - (x > 84), 5, 9); c.shade((xx >= x + 8) & (xx <= x + 9) & (yy > z + 6) & (yy < y - 106), -1); pots(c, x, z, 2)
    ashlar(c, cx - 12, y - 98, cx + 11, y - 70, 868, 4, 7, 12); c.rect(cx - 12, y - 98, cx - 11, y - 70, C('stone', 5)); c.rect(cx + 10, y - 98, cx + 11, y - 70, C('stone', 2))
    for i, w in enumerate((1, 1, 2, 2, 3, 4, 5, 6, 6)):  # a scroll either side
        for q in range(w):
            c.dot(cx - 13 - q, y - 79 + i, C('stone', 5 - (q == w - 1))); c.dot(cx + 12 + q, y - 79 + i, C('stone', 3 - (q == w - 1)))
    head = (np.hypot((xx - cx + .5) / 15, (yy - y + 98) / 10) <= 1) & (yy <= y - 98)
    c.fill(head, 'stone', np.where(np.hypot((xx - cx + .5) / 12, (yy - y + 98) / 7) <= 1, 3, np.where(xx < cx + 4, 5, 4)))
    c.rect(cx - 16, y - 98, cx + 15, y - 96, C('stone', 4)); c.rect(cx - 16, y - 98, cx + 15, y - 98, C('stone', 5)); c.rect(cx - 16, y - 95, cx + 15, y - 95, C('stone', 1))
    finial(c, cx, y - 107)
    c.fill(np.hypot(xx - cx, yy - y + 84) < 8.6, 'gilt', np.where(xx + yy < cx + y - 84, 3, 1))
    c.map(cx - 6, y - 90, CLOCK, {'g': C('timber', 1), 'w': (C('plaster', 5), C('flame', 4)), 'W': (C('plaster', 3), C('flame', 3)), 'k': INK})
    # ---- the door
    d = iron_door(c, cx, y)
    lamp = lantern(c, cx + 16, y - 33); lantern(c, cx - 17, y - 33, left=True)
    stood(c, 130, y - 13, lambda o: o.map(1, 1, POTTED, {'r': C('red', 3), 'R': C('red', 4), 'g': C('leaf', 3), 'a': C('tile', 4), 'b': C('tile', 3), 'c': C('tile', 1)}), 11, 15)
    for i, (x, z) in enumerate(((128, y - 15), (128, y - 13), (128, y - 11), (128, y - 9), (129, y - 7), (130, y - 6))):  # to a ring in the wall
        c.dot(x, z, C('tar', 0)); c.dot(x + i % 2, z + 1, C('tar', 2))
    c.map(127, y - 18, ['.a.', 'a.a', '.a.'], {'a': C('tar', 1)})
    street(c, p, [d[0] - 12, 0, d[2] + 12, 0])
    return c, p.facts(d, [[45, y - 140], [123, y - 140]], lamp, clock=[cx, y - 84])


def cupola(c, cx, foot, half, tall, seed, glass=True):
    """A low dome of small blue tiles, rows of glass let into it: they let the day in and, by night, the lamps out."""
    yy, xx = grid_of(c)
    m = ellipse(c.h, c.w, cx, foot, half, tall) & (yy <= foot)
    up = np.clip((foot - yy) / tall, 0, 1)
    u = np.clip((xx - cx) / np.maximum(half * np.sqrt(np.clip(1 - up ** 2, .0004, 1)), 1), -1, 1)
    turn = np.degrees(np.arcsin(u))
    n = noise(c.h, c.w, 7, seed, 4) - .5
    light = 3.3 - (u + .45) ** 2 * 1.5 * np.sign(u + .45) + up * .5 + n * .7
    row = (foot - yy) // 4
    joint = ((foot - yy) % 4 == 0) | (((turn + 90 + (row % 2) * 6) % 12) < 12 / np.maximum(half * np.cos(np.radians(turn)) * .21, 1.5) * .9) & (noise(c.h, c.w, 5, seed + 1) > .5)
    c.fill(m, 'woad', np.clip(np.round(light) - joint, 0, 4).astype(int))
    band = m & (foot - yy >= 3) & (foot - yy < 7)  # a belt of white ones round its foot
    c.fill(band, 'plaster', np.clip(np.round(light + .8), 1, 5).astype(int)); c.fill(band & ((turn // 9).astype(int) % 2 == 0) & (foot - yy >= 4) & (foot - yy < 6), 'water', np.clip(np.round(light), 1, 4).astype(int))
    c.roofed(m & ~band)
    if glass:
        for f, spots in ((.38, (-52, -24, 4, 32, 58)), (.68, (-40, -8, 26))):
            for a in spots:
                x, y = round(cx + half * np.sqrt(1 - f ** 2) * np.sin(np.radians(a))), round(foot - tall * f)
                narrow = abs(a) > 50
                c.map(x - 1, y - 1, ['.kk.', 'kabk', 'kbck', '.kk.'] if not narrow else ['.k.', 'kbk', 'kck', '.k.'], {'k': C('woad', 0), 'a': (C('ice', 5), C('flame', 4)), 'b': (C('ice', 3), C('flame', 3)), 'c': (C('ice', 2), C('flame', 2))})
    return m


def frieze(c, x0, x1, y, late=0):
    """Glazed tiles, blue on white, six high."""
    c.rect(x0, y, x1, y + 5, C('plaster', 5 - late)); c.rect(x0, y, x1, y, C('woad', 3 - late)); c.rect(x0, y + 5, x1, y + 5, C('woad', 1))
    for i, x in enumerate(range(x0 + 1, x1 - 2, 5)):
        c.map(x, y + 1, (['.a..', 'aba.', 'aba.', '.a..'], ['a.a.', '.b..', '.b..', 'a.a.'])[i % 2], {'a': C('woad', 2 - (x > x1 - 30)), 'b': C('water', 3 - late)})


LATTICE = '''
.....TT.....
....TkkR....
...TkbbkR...
..TkbgGbkR..
.TkbgbbhbkR.
.TkgbghbgkR.
.TkbGbbgbkR.
.TkhbgGbgkR.
.TkbgbbGbkR.
.TkgbhgbgkR.
.TkbGbbgbkR.
.TkgbgGbdkR.
.TkbgbbgbkR.
TTTTTTTTTTTT
RRRRRRRRRRRR'''.split()
SPOUT = '''
.b........
ab........
abaaaaaab.
abbbbbbbbb
ac.....bbc
.c.....bbc'''.split()
CLOGS = '''
aab...aab..
abbb..abbb.
aabbb.aabbb
.b..b..b..b'''.split()


def bathhouse():
    """Hot water, for whoever was cold on the way. Low domes, blue tiles, a copper pipe that sings in the mornings, and a trough by the door
    where one may soak one's feet for nothing. There is always one pair of clogs too many."""
    c, p = plot(9, 6, 60)
    yy, xx = grid_of(c)
    y, cx = p.y, p.door(4)
    # ---- the great dome over the hot room, a smaller one either side, none as high as the next
    for x, foot, half, tall, seed in ((37, y - 48, 21, 21, 881), (133, y - 48, 18, 17, 882)):
        c.rect(x - half + 1, foot, x + half - 1, foot + 8, C('plaster', 3)); c.shade((yy >= foot) & (yy < foot + 9) & (xx > x + half // 3) & (xx < x + half), -1)
        cupola(c, x, foot, half, tall, seed)
        c.map(x - 1, foot - tall - 5, ['.a.', 'aab', '.b.', '.a.', 'aab', 'bbb'], {'a': C('gilt', 3), 'b': C('gilt', 1)})
    drum_ = (np.abs(xx - cx) <= 40) & (yy >= y - 64) & (yy <= y - 40)
    c.fill(drum_, 'plaster', np.where(xx < cx - 22, 5, np.where(xx < cx + 14, 4, np.where(xx < cx + 30, 3, 2))))
    for k, x in enumerate((-34, -22, -10, 4, 16, 28)):  # its own small windows, round under the dome
        w = 5 if abs(x) < 30 else 4
        c.rect(cx + x - 1, y - 61, cx + x + w, y - 52, C('woad', 1)); lights(c, cx + x, y - 60, w, 8, 'woad', 2, pane=2, seed=k, sill=False)
    great = cupola(c, cx, y - 64, 43, 37, 883)
    c.rect(cx - 45, y - 65, cx + 44, y - 62, C('plaster', 4)); c.rect(cx - 45, y - 65, cx + 20, y - 65, C('plaster', 5)); c.rect(cx - 45, y - 62, cx + 44, y - 62, C('plaster', 1)); c.rect(cx + 28, y - 64, cx + 44, y - 63, C('plaster', 2))
    # the vent: what comes out of it can be seen from the avenue
    c.rect(cx - 8, y - 110, cx + 7, y - 99, C('plaster', 3)); c.rect(cx - 8, y - 110, cx - 6, y - 99, C('plaster', 5)); c.rect(cx + 5, y - 110, cx + 7, y - 99, C('plaster', 2))
    for x in (cx - 5, cx + 1):
        c.rect(x, y - 108, x + 3, y - 101, INK); c.glow[y - 106:y - 100, x:x + 4] = C('flame', 0); c.glow[y - 103:y - 100, x:x + 4] = C('flame', 1)
    c.rect(cx - 10, y - 112, cx + 9, y - 110, C('copper', 3)); c.rect(cx - 10, y - 112, cx + 2, y - 112, C('copper', 5)); c.rect(cx - 10, y - 110, cx + 9, y - 110, C('copper', 1))
    cap = ellipse(c.h, c.w, cx - .5, y - 112, 8, 6) & (yy < y - 112)
    c.fill(cap, 'copper', np.where(xx < cx - 3, 4, np.where(xx < cx + 3, 3, 2))); c.rect(cx - 1, y - 121, cx, y - 118, C('gilt', 3))
    # ---- the walls, limewashed, tiled to the height of a wet hand
    wall(c, 13, y - 44, 155, y - 6, 884, 6, 'plaster', 4)
    c.shade((xx > 140) & (xx < 156) & (yy > y - 44) & (yy < y - 5), -1)
    for x0, x1 in ((13, cx - 24), (cx + 23, 155)):
        frieze(c, x0, x1, y - 47, x0 > cx); frieze(c, x0, x1, y - 13, x0 > cx)
        c.rect(x0 - 1, y - 50, x1, y - 48, C('plaster', 4)); c.rect(x0 - 1, y - 50, x1, y - 50, C('plaster', 5)); c.rect(x0 - 1, y - 48, x1, y - 48, C('plaster', 1))
    c.rect(12, y - 7, 156, y, C('stone', 3)); c.rect(12, y - 7, 156, y - 7, C('stone', 5)); c.rect(12, y - 1, 156, y, C('stone', 2))
    for x in range(24, 156, 17):
        c.rect(x, y - 6, x, y, C('stone', 2))
    for x in (19, 40, 128):  # tall, arched, with a lattice nobody can see through
        window(c, x, y - 36, LATTICE, key=dict(GLASS, T=C('plaster', 5), R=C('plaster', 2), b=C('woad', 2), B=C('woad', 1), x=C('timber', 1)))
    # ---- the way in: a high front of tiles, an arch that comes to a point
    c.rect(cx - 24, y - 60, cx + 23, y, C('plaster', 4)); c.rect(cx - 24, y - 60, cx - 22, y, C('plaster', 5)); c.rect(cx + 21, y - 60, cx + 23, y, C('plaster', 2))
    c.shade((xx > cx + 23) & (xx < cx + 28) & (yy > y - 50), -1)
    c.rect(cx - 21, y - 56, cx + 20, y, C('woad', 2)); c.rect(cx - 21, y - 56, cx + 20, y - 56, C('woad', 0)); c.rect(cx - 21, y - 56, cx - 21, y, C('woad', 0))
    for r, z in enumerate(range(y - 54, y - 1, 5)):
        for q, x in enumerate(range(cx - 19, cx + 18, 5)):
            c.map(x, z, (['.a..', 'aba.', '.a..', '....'], ['c...', '.a..', 'c.c.', '....'])[(r + q) % 2], {'a': C('ice', 4 - (x > cx + 4)), 'b': C('water', 3), 'c': C('woad', 3)})
    reach_ = np.abs(xx - cx + .5)
    arch_ = (reach_ < 12) & (yy >= y - 26) & (yy <= y - 3) | (yy < y - 26) & (np.hypot(reach_ + 5, (yy - y + 26) * .84) < 17)
    lip = grow(grow(grow(arch_))) & (yy <= y - 3)
    c.fill(lip, 'plaster', np.where(xx < cx + 2, 5, 3)); c.fill(lip & ~move(grow(grow(arch_)), 0, 0), 'woad', 0)
    c.fill(arch_, 'cocoa', np.where(yy < y - 34, 0, 1)); c.shade(arch_ & ~move(arch_, 3, 2), -1)
    warm = np.hypot((xx - cx) / 9, (yy - y + 30) / 9)
    c.glow = np.where(arch_ & (yy < y - 26), np.where(warm < .55, C('flame', 2), np.where(warm < 1.05, C('flame', 1), C('flame', 0))), c.glow)
    d0 = door(c, cx, y, 'water', 16, 26)
    c.map(cx - 4, y - 23, ['..ab..', '.akkb.', 'akghkb', 'akGgkb', '.akkb.', '..ab..'], {'a': C('gilt', 3), 'b': C('gilt', 1), 'k': C('water', 0), 'g': (C('blue', 2), C('flame', 3)), 'h': (C('blue', 3), C('flame', 4)), 'G': (C('blue', 1), C('flame', 3))})
    c.rect(cx - 26, y - 64, cx + 25, y - 60, C('plaster', 4)); c.rect(cx - 26, y - 64, cx + 25, y - 64, C('plaster', 5)); c.rect(cx - 26, y - 60, cx + 25, y - 60, C('plaster', 1)); c.rect(cx + 18, y - 63, cx + 25, y - 61, C('plaster', 3))
    # ---- the pipe: up from the boiler round the back, along the wall, into the dome; green where it weeps
    pp = Cel(c.w, c.h)
    pipe(pp, [(150, y - 8), (150, y - 53), (146, y - 57), (133, y - 57), (128, y - 60), (128, y - 72), (124, y - 76), (118, y - 76)], 2.4)
    for x, z, up in ((150, y - 20, 0), (150, y - 40, 0), (128, y - 66, 0), (140, y - 57, 1)):
        if up:
            pp.rect(x, z - 3, x + 1, z + 3, C('copper', 2)); pp.rect(x, z - 3, x, z, C('copper', 5))
        else:
            pp.rect(x - 3, z, x + 3, z + 1, C('copper', 2)); pp.rect(x - 3, z, x, z, C('copper', 5))
    pp.map(145, y - 33, ['.a.a.', 'arrra', '.rkr.', 'arrra', '.a.a.'], {'a': C('madder', 3), 'r': C('madder', 2), 'k': C('madder', 0)})
    pp.outline(); c.put(pp, 0, 0)
    for x, z, k in ((147, y - 38, 7), (125, y - 64, 6), (152, y - 18, 8)):
        c.rect(x, z, x, z + k, C('water', 4)); c.dot(x, z + k + 1, C('water', 3))
    # ---- the trough, and somebody's clogs
    one = Cel(c.w, c.h)
    a, b = 17, 46
    one.rect(a, y - 10, b, y - 1, C('stone', 3)); one.rect(a, y - 10, b, y - 10, C('stone', 5)); one.rect(a, y - 10, a + 1, y - 1, C('stone', 4)); one.rect(b - 2, y - 9, b, y - 1, C('stone', 1)); one.rect(a, y - 2, b, y - 1, C('stone', 1))
    one.rect(a + 2, y - 9, b - 2, y - 8, C('water', 3)); one.rect(a + 4, y - 9, a + 11, y - 9, C('water', 5)); one.rect(a + 17, y - 8, a + 22, y - 8, C('water', 4))
    one.outline(); c.put(one, 0, 0)
    stood(c, 24, y - 21, lambda o: o.map(1, 1, SPOUT, {'a': C('copper', 5), 'b': C('copper', 3), 'c': C('copper', 2)}), 12, 8)
    c.rect(33, y - 14, 33, y - 10, C('water', 5)); c.rect(34, y - 14, 34, y - 10, C('water', 3))
    stood(c, 48, y - 5, lambda o: o.map(1, 1, CLOGS, {'a': C('oak', 5), 'b': C('oak', 3)}), 13, 6)
    lamp = lantern(c, cx + 27, y - 36)
    c.c[p.y + 1:] = c.c[:2] = c.c[:, :2] = c.c[:, -2:] = -1
    c.outline()
    return c, p.facts(d0, [[cx - 1, y - 123], [37, y - 75]], lamp)


def coping(c, x0, x1, y):
    """Pale stone laid along the top of a wall, three rows."""
    c.rect(x0, y, x1, y + 2, C('stone', 4)); c.rect(x0, y, x1, y, C('stone', 5)); c.rect(x0, y + 2, x1, y + 2, C('stone', 2)); c.rect(x1, y + 1, x1, y + 2, C('stone', 2))


WASH = {'sheet': ['aaaaaaaaab', 'aaaaaaaaab', 'aabaaaabab', 'aabaaaabab', 'aabaaabaab', 'aabaaabaab', 'aabaaabaab', 'ababaabaab', 'ababaabaab', 'ababaabab.', '.bbb.bbb..'],
        'shirt': ['.a.aa.b.', 'aaaaaabb', 'aaaaaabb', 'a.aaab.b', '..aaab..', '..aaab..', '..aabb..', '..aabb..', '..bbbb..'], 'socks': ['ab.ab', 'ab.ab', 'ab.ab', 'ab.ab', 'aabaab', 'bbbbb.']}
CAT_BACK = '''
b..b...
bbbb...
abbb...
.bbb...
abbbb..
abbbb..
abbbbb.
abbbbb.
.bbbbb.
.....b.
....bb.
....b..'''.split()


def tall_house_red():
    """Three floors of old red paint and a gable like a stair, up which nobody goes but the cat. The widow on the second floor has
    the terrace, and with it the wash of everybody she likes."""
    c, p = plot(6, 5, 48)
    yy, xx = grid_of(c)
    y, dc = p.y, p.door(2)
    x0, x1, mid = 17, 77, 47
    # ---- the terrace house beside it: an arch into the yard, a wall to lean on, the line
    ashlar(c, 77, y - 42, 106, y, 901, 3, 6, 11); c.shade((xx > 100) & (xx < 107) & (yy > y - 42), -1)
    gate = (np.abs(xx - 91.5) < 9) & (yy >= y - 18) & (yy <= y) | (np.hypot(xx - 91.5, yy - y + 18) < 9) & (yy < y - 18)
    ring = grow(grow(grow(gate))) & (yy <= y)
    turn = np.degrees(np.arctan2(y - 18 - yy, 91.5 - xx))
    c.fill(ring, 'stone', np.where(xx < 93, 5, 4) - np.where(yy < y - 18, (turn + 10) // 20 % 2, (yy // 6) % 2).astype(int)); c.fill(grow(gate) & (yy <= y), 'stone', 0)
    c.fill(gate, 'ink', 0); c.fill(gate & (yy > y - 7), 'stone', np.where(yy > y - 3, 2, 1))
    court = (np.abs(xx - 91.5) < 5) & (yy >= y - 17) & (yy <= y - 7) | (np.hypot(xx - 91.5, yy - y + 17) < 5) & (yy < y - 17)  # and out again, into somebody's garden
    c.fill(court, 'plaster', np.where(yy < y - 12, 4, 3)); c.fill(court & (yy > y - 10), 'earth', np.where(np.abs(xx - 91.5) < 3, 5, 3))
    leafy(c, [(88, y - 14, 2, 8), (95, y - 13, 2, 9), (89, y - 19, 2, 6)], 905, (2, 3, 4), flowers=[(94, y - 15)])
    c.fill(gate & ~court & (yy <= y - 7), 'ink', 0)
    c.rect(76, y - 45, 107, y - 42, C('stone', 4)); c.rect(76, y - 45, 107, y - 45, C('stone', 5)); c.rect(76, y - 42, 107, y - 42, C('stone', 1))
    for x in range(78, 107, 5):
        c.map(x, y - 53, ['aab', 'aab', '.a.', '.a.', 'aab', 'aab', 'aab', 'aab'], {'a': C('stone', 5 - (x > 98)), 'b': C('stone', 2)})
    c.rect(77, y - 55, 107, y - 53, C('stone', 4)); c.rect(77, y - 55, 107, y - 55, C('stone', 5)); c.rect(77, y - 53, 107, y - 53, C('stone', 1))
    # ---- the house: old red lead, pale stone wherever it turns a corner
    steps = [(30, y - 86), (23, y - 95), (16, y - 104), (9, y - 113)]
    face = (xx >= x0) & (xx <= x1) & (yy > y - 86) & (yy <= y - 5)
    for half, z in steps:
        face |= (np.abs(xx - mid) <= half) & (yy >= z) & (yy <= y - 80)
    body = Cel(c.w, c.h)
    bricks(body, face, 903, 2, 'madder')
    c.c = np.where(face, body.c, c.c)
    c.shade(face & (xx > x1 - 5), -1)
    rubble(c, x0 - 1, y - 6, x1 + 1, y, 904, 3, 4)
    for half, z in steps:
        for a, b in ((mid - half - 1, mid - half + 7), (mid + half - 7, mid + half + 1)) if half > 9 else ((mid - half - 1, mid + half + 1),):
            coping(c, a, b, z)
    quoins(c, x0, y - 82, y - 7); quoins(c, x1, y - 82, y - 7, True)
    for z in (y - 38, y - 63):
        c.rect(x0 - 1, z, x1 + 1, z + 2, C('stone', 4)); c.rect(x0 - 1, z, x1 + 1, z, C('stone', 5)); c.rect(x0 - 1, z + 2, x1 + 1, z + 2, C('stone', 1)); c.shade(face & (yy > z + 2) & (yy < z + 5), -1)
    def light(x, z, w, h, k):
        lights(c, x, z, w, h, 'plaster', 4, seed=k, sill=False)
        c.rect(x - 2, z - 4, x + w + 1, z - 2, C('stone', 4)); c.rect(x - 2, z - 4, x + w + 1, z - 4, C('stone', 5)); c.rect(x - 2, z + h, x + w + 1, z + h + 1, C('stone', 5)); c.rect(x - 2, z + h + 2, x + w + 1, z + h + 2, C('stone', 1))
    for k, x in enumerate((25, 42, 60)):
        light(x, y - 55, 9, 14, k); light(x, y - 79, 9, 12, k + 5)
    light(23, y - 28, 14, 14, 9)
    window(c, mid - 5, y - 103, ROUND, key=frame('stone', 1, 'plaster'))
    for x, z in ((36, y - 90), (58, y - 90)):  # the irons that tie the front to its floors
        c.map(x - 1, z - 2, ['.a.', 'aba', '.b.', 'aba', '.b.'], {'a': C('tar', 1), 'b': C('tar', 3)})
    finial(c, mid, y - 114)
    # ---- the wash
    c.rect(103, y - 82, 104, y - 55, C('oak', 4)); c.rect(104, y - 82, 104, y - 55, C('oak', 2))
    rope = [y - 79 + round(3 * np.sin(np.pi * k / 25)) for k in range(26)]
    for k, z in enumerate(rope):
        c.dot(78 + k, z, C('canvas', 4))
    sway = []
    for k, kind, ramp in ((1, 'sheet', 'plaster'), (12, 'shirt', 'straw'), (20, 'socks', 'woad')):
        rows = WASH[kind]
        stood(c, 77 + k, rope[k + 2], lambda o: o.map(1, 1, rows, {'a': C(ramp, {'plaster': 5}.get(ramp, 3)), 'b': C(ramp, {'plaster': 3}.get(ramp, 2))}), len(rows[0]) + 2, len(rows) + 2)
        sway.append([76 + k, rope[k + 2] - 1, len(rows[0]) + 3, len(rows) + 3])
    stood(c, mid + 16, y - 104, lambda o: o.map(1, 1, CAT_BACK, {'a': C('plaster', 5), 'b': C('plaster', 3)}), 9, 14)
    d = door(c, dc, y, 'woad', stone=True)
    pane(c, dc - 4, y - 26, 'timber')
    lamp = lantern(c, dc + 14, y - 31)
    street(c, p, d)
    return c, p.facts(d, [], lamp, sway=sway)


BLOOM = [['.r.R..', 'rRrrR.', '.gRgg.', '.gggg.', 'aaaaab', '.aabc.', '.aabc.'], ['..R...', '.rRr..', '..gr..', '.ggg..', 'aaaaab', '.aabc.', '.aabc.'], ['r..r..', 'gR.gR.', '.gggg.', 'gggggg', 'aaaaab', '.aabc.', '.aabc.']]


def bloom(c, x, y, k):
    """A flowerpot, `y` its last row, the `k`th: no two neighbours the same."""
    hue = ('red', 'amber', 'petal', 'lilac', 'red', 'petal')[k % 6]
    stood(c, x - 1, y - 7, lambda o: o.map(1, 1, BLOOM[k % 3], {'r': C(hue, 3), 'R': C(hue, 4 if hue != 'red' else 2), 'g': C('leaf', 3 + (k % 2)), 'a': C('tile', 4), 'b': C('tile', 3), 'c': C('tile', 1)}), 8, 9)


def tall_house_blue():
    """Each floor a little wider than the one below: they paid by the plot. She was given one geranium; what has become of it is on
    every sill and all the way down the steps."""
    c, p = plot(6, 5, 60)
    yy, xx = grid_of(c)
    y, dc = p.y, p.door(2)
    # ---- a stone foot, then two floors of blue lime, each built out
    rubble(c, 16, y - 36, 98, y, 921, 4, 6, (6, 12)); c.shade((yy > y - 5) & (xx > 15) & (xx < 99), -1)
    lights(c, 21, y - 26, 14, 13, 'oak', 4, seed=1)
    wall(c, 13, y - 65, 99, y - 36, 922, 8, 'woad', 3)
    wall(c, 10, y - 93, 102, y - 65, 923, 8, 'woad', 3)
    for z0, z1, x0, x1, at in ((y - 63, y - 40, 13, 97, (13, 47, 97)), (y - 92, y - 69, 10, 100, (10, 47, 68, 100))):
        spar(c, x0, z1 - 6, x1 + 2, z1 - 6, 'oak', 2, 4)
        for x in at:
            spar(c, x, z0, x, z1, 'oak', 3, 4)
    for x0, x1 in ((50, 66), (71, 96)):
        spar(c, x0, y - 71, x1, y - 75, 'oak', 2, 3)
    for k, (x, z, w) in enumerate(((51, y - 61, 9), (86, y - 61, 9), (52, y - 88, 14), (79, y - 88, 14))):
        lights(c, x, z, w, 12, 'plaster', 4, seed=k + 2)
    jetty(c, 9, 103, y - 67, 'oak', 9, 4); jetty(c, 12, 100, y - 38, 'oak', 9, 4)
    m, *_ = slope(c, 3, 109, y - 122, y - 94, 924, 'tile', hip=24, sag=1.5, sun=-.5)
    for x, z, k in ((16, y - 96, 6), (60, y - 102, 5), (96, y - 96, 8), (84, y - 110, 5)):
        moss(c, x, z, k)
    # a head under the roof, and its own two pots
    front = gable(c, 74, y - 121, 13, 9, 925)
    face = (yy > front + 2) & (np.abs(xx - 74) <= 10) & (yy < y - 97)
    c.fill(face, 'woad', np.where(yy - front < 5, 2, 3)); lights(c, 70, y - 110, 9, 9, 'plaster', 4, seed=7); barge(c, 74, y - 121, 13)
    smoke = chimney(c, 30, y - 136, y - 108, 926, 12)
    # ---- the bay: three sides of glass, its own cap of lead, a bracket like a folded arm
    a, b = 15, 44
    for i in range(9):
        c.rect(a + 1 + i, y - 40 + i, b - 1 - i, y - 40 + i, C('oak', (4, 3, 3, 1)[i % 4])); c.rect(b - 5 - i, y - 40 + i, b - 1 - i, y - 40 + i, C('oak', (3, 2, 2, 0)[i % 4]))
    c.rect(a, y - 87, b, y - 41, C('woad', 2)); c.rect(a, y - 87, a + 4, y - 41, C('woad', 3)); c.rect(b - 4, y - 87, b, y - 41, C('woad', 1))
    for z in (y - 62, y - 85):
        lights(c, a + 7, z, 14, 13, 'plaster', 4, seed=z)
        for x, k in ((a + 1, 3), (b - 3, 3)):
            lights(c, x, z, k, 13, 'plaster', 4, pane=3, seed=x, sill=False)
        c.rect(a - 1, z + 14, b + 1, z + 15, C('plaster', 5)); c.rect(a - 1, z + 16, b + 1, z + 16, C('woad', 0))
    cap = (yy >= y - 97) & (yy <= y - 87) & (np.abs(xx - 29.5) <= 8 + (yy - y + 97) * .95)
    c.fill(cap, 'slate', np.where(xx < 22, 4, np.where(xx < 38, 3, 2)) - ((yy - y + 97) % 4 == 3)); c.roofed(cap); c.fill(cap & ~move(cap, 0, -1), 'slate', 0)
    # ---- the stair, limewashed, up to whoever has the first floor
    rise = y - 4 * np.clip((107 - xx) // 3 + 1, 0, 9) + 1
    stair = (xx > 80) & (xx < 108) & (yy >= rise) & (yy <= y)
    c.fill(stair, 'plaster', np.where(yy > y - 3, 2, np.where(noise(c.h, c.w, 9, 927, 5) > .66, 5, 4)))
    c.fill(stair & (yy == rise), 'stone', 5); c.fill(stair & (yy == rise + 1), 'stone', 3); c.fill(stair & ((107 - xx) % 3 == 0) & (yy > rise + 1) & (yy <= rise + 4), 'plaster', 2)
    c.shade((xx > 75) & (xx < 81) & (yy > y - 31) & (yy < y - 5), -1)
    c.rect(64, y - 35, 81, y - 34, C('stone', 5)); c.rect(64, y - 33, 81, y - 32, C('stone', 3)); c.rect(64, y - 31, 81, y - 31, C('stone', 1))
    for x in (66, 76):
        c.rect(x, y - 30, x + 3, y - 28, C('stone', 4)); c.rect(x + 3, y - 30, x + 3, y - 28, C('stone', 2)); c.rect(x + 1, y - 27, x + 2, y - 26, C('stone', 2))
    hole = (np.abs(xx - 88.5) < 5) & (yy >= y - 9) & (yy <= y) | (np.hypot(xx - 88.5, yy - y + 9) < 5) & (yy < y - 9)
    c.fill(grow(hole) & (yy <= y), 'stone', 3); c.fill(hole, 'ink', 0); woodpile(c, 85, y, 2, 2, 928)
    door(c, 73, y - 36, 'madder', 11, 22, step=False)
    # ---- one geranium, later
    for k, (x, z) in enumerate(((101, y - 8), (92, y - 20), (83, y - 32), (17, y - 46), (24, y - 46), (31, y - 46), (38, y - 46), (49, y - 48), (55, y - 48), (88, y - 48), (80, y - 73), (87, y - 73), (54, y - 73), (68, y - 100), (74, y - 100), (18, y - 11), (26, y - 11))):
        bloom(c, x, z, k)
    d = door(c, dc, y, 'woad')
    pane(c, dc - 4, y - 26, 'plaster')
    lamp = lantern(c, dc + 13, y - 30)
    street(c, p, d)
    return c, p.facts(d, [smoke], lamp)


LUTE = '''
.kbk...
..b....
..b....
..b....
..b....
.aab...
aaabbc.
aakkbc.
aakkbc.
aaabbc.
.abbc..'''.split()
VIOL = '''
..b..
.kbk.
..b..
..b..
.aab.
aaabb
.abb.
kabbk
aaabb
aaabc
.bbc.'''.split()
BASS = '''
....ab.....
...kabk....
....ab.....
...kabk....
....nN.....
....nN.....
....nN.....
....nN.....
...anNb....
..aanNbb...
.aaanNbbc..
.aaanNbbc..
..aanNbc...
...anNb....
..aanNbc...
.akanNbkc..
aakanNbkbc.
aaaanNbbbc.
aaawwwwbbc.
aaaaaNbbbc.
.aaaaNbbc..
..aaaabc...
.....k.....'''.split()


def tall_house_green():
    """Lutes below, their maker above. The bass was finished upstairs in the light, and it was only then that anybody
    measured the stair; so it goes down as it once went up, and the whole street comes to look."""
    c, p = plot(6, 5, 60)
    yy, xx = grid_of(c)
    y, dc = p.y, p.door(2)
    x0, x1 = 14, 100
    # ---- the shop front, in the darker paint
    boards(c, x0 + 1, y - 38, x1 - 1, y - 6, 941, 'pine', 2, 6)
    rubble(c, x0, y - 6, x1, y, 942, 3, 4)
    c.rect(x0 + 1, y - 38, x0 + 4, y - 7, C('plaster', 4)); c.rect(x0 + 4, y - 38, x0 + 4, y - 7, C('plaster', 2)); c.rect(x1 - 4, y - 38, x1 - 1, y - 7, C('plaster', 3)); c.rect(x1 - 1, y - 38, x1 - 1, y - 7, C('plaster', 1))
    lights(c, 20, y - 28, 9, 14, 'plaster', 4, seed=1)
    # the workshop: what is finished hangs, what is not lies about
    a, b, hi, lo = 66, 94, y - 30, y - 11
    c.rect(a - 2, hi - 2, b + 2, lo, C('plaster', 4)); c.rect(b + 2, hi - 2, b + 2, lo, C('plaster', 2)); c.rect(a, hi, b, lo, C('timber', 0))
    inside = (xx >= a) & (xx <= b) & (yy >= hi) & (yy <= lo)
    c.fill(inside & (yy > hi + 3), 'timber', 1)
    c.glow = np.where(inside, np.where(np.hypot((xx - 80) / 13, (yy - y + 18) / 9) < 1, C('flame', 3), C('flame', 2)), c.glow)
    c.rect(a, hi + 2, b, hi + 2, C('oak', 3)); c.glow[hi + 2, a:b + 1] = C('oak', 1)
    for x, z, rows, ramp in ((67, 3, LUTE, 'pale'), (75, 3, VIOL, 'copper'), (82, 3, LUTE, 'amber'), (90, 3, VIOL, 'pale')):
        for j, row in enumerate(rows):
            for i, ch in enumerate(row):
                if ch != '.':
                    c.dot(x + i, hi + z + j, C('timber', 0) if ch == 'k' else C(ramp, {'a': 4, 'b': 3, 'c': 2}[ch])); c.glow[hi + z + j, x + i] = C('timber', 0) if ch == 'k' else C(ramp, {'a': 2, 'b': 1, 'c': 1}[ch])
    c.rect(a - 4, lo - 1, b + 4, lo + 1, C('oak', 4)); c.rect(a - 4, lo - 1, b + 4, lo - 1, C('oak', 5)); c.rect(a - 4, lo + 1, b + 4, lo + 1, C('oak', 1)); c.shade((yy > lo + 1) & (yy < lo + 4) & (xx > a - 3) & (xx < b + 3), -1)
    c.map(76, lo - 4, ['..aaaab.....', '.aaaaabbb...', 'aaaaaabbbb..'], {'a': C('pale', 5), 'b': C('pale', 3)})
    for x, z in ((69, lo - 2), (71, lo - 2), (90, lo - 2), (92, lo - 3), (73, lo + 2), (88, y - 1), (84, y - 1), (91, y - 1)):
        c.dot(x, z, C('pale', 5)); c.dot(x + 1, z, C('pale', 4))
    # ---- two floors in the lighter, white wherever two boards meet
    clapboard(c, x0 - 1, y - 90, x1 + 1, y - 41, 943, 'deep', 2)
    jetty(c, x0 - 3, x1 + 3, y - 41, 'plaster', 9, 4)
    c.rect(x0 - 1, y - 66, x1 + 1, y - 63, C('plaster', 4)); c.rect(x0 - 1, y - 66, x1 + 1, y - 66, C('plaster', 5)); c.rect(x0 - 1, y - 63, x1 + 1, y - 63, C('plaster', 1)); c.shade((yy > y - 63) & (yy < y - 60) & (xx > x0) & (xx < x1), -1)
    c.rect(x0 - 1, y - 90, x0 + 2, y - 42, C('plaster', 5)); c.rect(x0 + 2, y - 90, x0 + 2, y - 42, C('plaster', 3)); c.rect(x1 - 2, y - 90, x1 + 1, y - 42, C('plaster', 3)); c.rect(x1 + 1, y - 90, x1 + 1, y - 42, C('plaster', 1))
    for z in (y - 58, y - 84):
        for x in (24, 53, 82):
            lights(c, x, z, 9, 13, 'plaster', 4, seed=x + z, sill=False)
            shutters(c, x - 2, z - 1, 15, 'thatch', 14)
            c.rect(x - 3, z - 4, x + 11, z - 3, C('plaster', 5)); c.rect(x - 3, z - 2, x + 11, z - 2, C('plaster', 2)); c.rect(x - 3, z + 14, x + 11, z + 14, C('plaster', 5)); c.rect(x - 3, z + 15, x + 11, z + 15, C('plaster', 1))
    # ---- a roof with a knee in it, so that there is a fourth floor and no tax on it
    slope(c, 16, 98, y - 124, y - 112, 944, 'slate', hip=13, sag=1, lip=SLATE)
    slope(c, 7, 107, y - 112, y - 92, 945, 'slate', hip=7, sag=0, lip=SLATE)
    for x in (33, 81):
        one = Cel(c.w, c.h)
        lead = (np.hypot((xx - x) / 10, (yy - y + 106) / 7) <= 1) & (yy <= y - 106)
        one.fill(lead, 'slate', np.where(xx < x - 3, 5, np.where(xx < x + 4, 4, 3))); one.shade(lead & ~move(lead, 0, -1), -2)
        one.rect(x - 7, y - 105, x + 7, y - 92, C('plaster', 4)); one.rect(x - 7, y - 105, x - 6, y - 92, C('plaster', 5)); one.rect(x + 6, y - 105, x + 7, y - 92, C('plaster', 2))
        lights(one, x - 4, y - 104, 9, 9, 'plaster', 4, seed=x)
        one.outline(); c.shade((xx > x + 7) & (xx < x + 12) & (yy > y - 104) & (yy < y - 92), -1); c.put(one, 0, 0)
    smoke = brick_stack(c, 51, y - 136, y - 116, 946)
    # ---- the hoist, and what is on it
    arm = Cel(c.w, c.h)
    spar(arm, 100, y - 60, 111, y - 84, 'oak', 2, 3); spar(arm, 97, y - 88, 116, y - 88, 'oak', 4, 4)
    arm.rect(116, y - 88, 116, y - 85, C('oak', 1)); arm.outline(); arm.c[:, :x1 + 2] = -1
    c.put(arm, 0, 0)
    c.rect(112, y - 84, 112, y - 72, C('canvas', 5)); c.map(110, y - 84, ['.aab.', 'aakbb', 'akkkb', 'abkbb', '.bbb.'], {'a': C('oak', 5), 'b': C('oak', 2), 'k': C('tar', 1)})
    stood(c, 106, y - 73, lambda o: o.map(1, 1, BASS, {'a': C('amber', 3), 'b': C('amber', 2), 'c': C('amber', 1), 'n': C('timber', 1), 'N': C('timber', 0), 'k': C('timber', 0), 'w': C('pale', 5)}), 13, 25)
    d = door(c, dc, y, 'madder')
    pane(c, dc - 4, y - 26, 'plaster')
    lamp = lantern(c, dc - 12, y - 31, left=True)
    street(c, p, d)
    return c, p.facts(d, [smoke], lamp, sway=[[105, y - 74, 14, 27]])


HOUSES = [guildhall, bakery, playhouse, counting_house, bathhouse, tall_house_red, tall_house_blue, tall_house_green]


if __name__ == '__main__':
    pack('houses_quarter', {f.__name__: f() for f in HOUSES})
