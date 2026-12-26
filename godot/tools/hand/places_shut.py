"""What shuts a way: a cliff come down, a winter come down, the old kings' own door; and what Blackiron's miners sell of theirs."""
from places_matter import *
from places_snow_road import capped, drift
from places_walls import planks, voussoirs
from places_ways import arch, crust, lump, tuft
import things_market as market
import trees


def heap(c, stones_, seed, ramps, base=2.8, cap=0):
    """Stones on one another, each (x, foot, wide, high), from the farthest to the nearest; `cap`: how deep snow lies on every other."""
    for k, (x, y, w, h) in enumerate(stones_):
        q = Cel(c.w, c.h)
        rock(q, x, y, w, h, seed + k * 3, ramps[k % len(ramps)], base)
        if cap and k % 2:
            capped(q, q.a, cap, seed + k, .4)
        ink(q); c.put(q, 0, 0)


def closed(c, ramp, t):
    """No daylight between the stones of a heap: what is open under its crest is dark."""
    free = ~c.a
    out = np.zeros_like(free); out[0] = out[:, 0] = out[:, -1] = True
    for _ in range(c.h * 2):
        out = grow(out) & free
        out[0] |= free[0]
    c.fill(free & ~out, ramp, t)


def rockfall():
    """The cliff came down across the road, and brought its oak. Under it all there is still a signpost, pointing the right way."""
    c, yy, xx = canvas(76, 62)
    g = 54
    heap(c, ((33, 24, 9, 7), (25, 29, 12, 10), (40, 30, 12, 9), (17, 35, 14, 10), (30, 35, 14, 11), (46, 37, 13, 10), (10, 42, 13, 9), (54, 44, 12, 8)), 5, (S, 'ash', S))

    def trunk(n):
        rod(n, [(12, 30), (46, 44)], 3.2, 'cocoa', 3)
        for x, y, k in ((16, 31, 6), (24, 36, 8), (33, 38, 6), (28, 34, 5)):
            n.line(x, y, x + k, y + round(k * .41), C('cocoa', 1))
        for x, y in ((9, 26), (7, 29), (8, 32)):              # where it broke
            n.line(x, y, 13, 30, C('hide', 4)); n.dot(x, y, C('hide', 5))
    lay(c, trunk)

    def sign(n):
        n.rect(55, 29, 56, 40, C('cocoa', 3)); n.rect(56, 29, 56, 40, C('cocoa', 1))
        n.fill(poly(c.h, c.w, [(48, 27), (60, 24), (64, 27), (61, 31), (49, 33)]), 'hide', 3); n.line(49, 28, 60, 25, C('hide', 5))
        n.line(52, 30, 58, 28, C('cocoa', 1))
    lay(c, sign)
    heap(c, ((44, 48, 15, 12), (22, 47, 17, 12), (6, 50, 14, 10), (57, 51, 13, 9), (35, 52, 17, 13), (14, g, 18, 12), (3, g, 10, 6), (50, g, 15, 9), (32, g, 9, 5), (65, g, 7, 5)), 41, (S, S, 'ash'))
    closed(c, 'ink', 0)
    for x, k in ((1, 1), (28, 2), (45, 3), (70, 4)):
        tuft(c, x, g, k, n=4)
    ink(c)
    return stand(c, 37.5, [3, 1])


def avalanche():
    """A whole week of snow in one breath, a pine in it. Somebody has already planted a stick to say where the road was."""
    c, yy, xx = canvas(80, 66)
    g = 58
    pine = max(trees.pines(True).values(), key=lambda t: t.h)
    lying = Cel(pine.h, pine.w)                               # its lit side up, its tip to the east
    lying.c[:] = np.rot90(pine.c, -1)
    c.put(lying, c.w - lying.w - 2, max(0, 21 - lying.h // 2))
    heap(c, ((20, 34, 16, 12), (34, 31, 17, 13), (49, 36, 15, 11), (8, 41, 16, 12), (60, 43, 13, 10)), 3, ('snow', 'snow', 'ice'), 3.6)
    lay(c, lambda n: (rod(n, [(28, 44), (31, 12)], 1, 'cocoa', 3), n.rect(30, 13, 35, 15, C('wine', 3)), n.rect(30, 16, 33, 17, C('wine', 2))))
    heap(c, ((25, 44, 20, 14), (43, 45, 18, 13), (13, 49, 17, 12), (57, 51, 15, 11), (32, 52, 22, 13), (4, 54, 15, 10), (20, g - 1, 17, 11), (49, g - 1, 19, 11), (66, g, 10, 7)), 23, ('snow', 'snow', 'snow', 'ice'), 3.8)
    closed(c, 'snow', 1)
    for x0, x1, tall in ((1, 24, 5), (18, 44, 4), (36, 62, 5), (56, 78, 5)):
        lay(c, drift, x0, x1, g, tall)
    c.c[g + 1:] = -1
    ink(c)
    return stand(c, 39.5, [3, 1], soil='snow')


CROWN = ['y...y...y', 'yy.yyy.yy', 'yyyyyyyyy', 'YyrYyYryY', 'YYYYYYYYY']


def vault_door(opened=False):
    """The old kings' own: black iron in the mountain, their crown over it, and no keyhole on this side."""
    c, yy, xx = canvas(76, 82)
    g, cx = 74, 37.5
    lump(c, [(8, g), (6, 50), (11, 34), (20, 26), (25, 12), (36, 5), (48, 8), (55, 22), (65, 31), (70, 48), (68, g)], (36, 34), 'keep', 2.3)
    lump(c, [(4, g), (5, 58), (12, 50), (18, 54), (20, g)], (12, 62), 'keep', 2.3, seed=1)
    lump(c, [(56, g), (58, 53), (65, 47), (72, 59), (72, g)], (65, 60), 'keep', 2.3, seed=1)
    voussoirs(c, cx, 13, 26, 40, g, 5, 7, 3)
    hole = arch(c, cx, 13, 26, 40, g)
    c.fill(hole, 'ink', 0)
    if opened:                                                # their gold, a long way down
        for x, y, t in ((35, g - 13, 1), (40, g - 15, 1), (37, g - 11, 2), (42, g - 10, 1), (33, g - 9, 1), (38, g - 8, 3), (36, g - 7, 2), (41, g - 7, 2), (39, g - 6, 3), (34, g - 6, 2)):
            c.dot(x, y, C('gilt', t)); c.glow[y, x] = C('gilt', min(5, t + 2))
    for left in (True, False):
        side = (xx < cx) if left else (xx > cx)
        m = hole & side & ((np.abs(xx - cx) > 7.5) if opened else True)
        iron(c, m, 5 + left, 2, .74, (xx < cx) * 1)
        for y in (37, 50, 63):                                # its bands, and their studs
            c.fill(m & (yy >= y) & (yy <= y + 2), 'blackiron', np.where(yy == y, 4, np.where(yy == y + 1, 3, 1)))
            for x in range(27, 50, 4):
                if m[y + 1, x]:
                    c.dot(x, y + 1, C('gilt', 3)); c.dot(x, y + 2, C('blackiron', 0))
        c.fill(m & (np.abs(np.abs(xx - cx) - (8 if opened else .5)) < .6), 'ink', 0)
    if not opened:
        for x in (33, 41):                                    # the rings nobody has pulled for a hundred years
            c.map(x, 54, ['.y.', 'y.y', 'y.y', '.Y.'], {'y': C('gilt', 3), 'Y': C('gilt', 1)})
    c.map(34, 14, CROWN, {'y': C('keep', 1), 'Y': C('keep', 0), 'r': C('gilt', 2)}); c.map(33, 13, CROWN, {'y': C('keep', 5), 'Y': C('keep', 4), 'r': C('gilt', 3)})  # carved, and gilded once
    c.rect(24, g - 3, 51, g, C(S, 3)); c.rect(24, g - 3, 51, g - 3, C(S, 5)); c.rect(24, g, 51, g, C(S, 1)); c.rect(37, g - 2, 37, g, C(S, 1))  # the sill, hollow where the kings went in
    for x0 in (17, 52):                                       # a pillar each side, worn
        lay(c, lambda n: (post(n, x0, 34, g, (4, 3, 3, 2, 1), S), n.rect(x0 - 2, 31, x0 + 6, 34, C(S, 4)), n.rect(x0 - 2, 34, x0 + 6, 34, C(S, 2)), n.rect(x0 - 2, g - 4, x0 + 6, g, C(S, 3)), n.rect(x0 - 2, g, x0 + 6, g, C(S, 1))))
    ink(c)
    return stand(c, cx, [3, 2], ('door', 25, 27, 50, g), soil='slag')


def bridge_burnt():
    """What the fire left of the river's bridge: its two ends, black where they stop, two piles, and a plank going to sea."""
    c, yy, xx = canvas(48, 54)
    x0, x1, g = 8, 39, 48                                     # its deck's edges, the foot of its lower row
    top = g - 31
    bite = (noise(c.h, c.w, 5, 29, 9)[0] * 8).astype(int)[None, :] + (xx * 7 % 5 == 0)
    within = (xx >= x0) & (xx <= x1)

    def deck(n, m, depth, first):                             # `depth`: how far from where it broke
        n.fill(m, 'cinders', np.where((yy - first) % 4 == 0, 4, np.where((yy - first) % 4 == 3, 0, 3)))
        n.fill(m & (depth < 4), 'cocoa', np.where((yy - first) % 4 == 3, 0, 2)); n.fill(m & (depth < 2), 'ink', 0)

    def pile(n, x, foot, tall, tip):
        n.rect(x, foot - tall, x + 4, foot, C('cocoa', 1)); n.rect(x, foot - tall, x, foot, C('cocoa', 3)); n.rect(x + 4, foot - tall, x + 4, foot, C('ink', 0))
        for i, k in enumerate(tip):                           # where it burnt through, splinter by splinter
            n.rect(x + i, foot - tall - k, x + i, foot - tall, C('cocoa', 0 if i > 2 else 1))
            n.dot(x + i, foot - tall - k, C('ash', 4 if i < 2 else 2))
        n.line(x + 2, foot - tall + 1, x + 2, foot - 3, C('ink', 0))
    north = within & (yy >= top) & (yy <= top + 4 + bite)
    for x in (x0 + 2, x1 - 6):                                # the beams it lay on
        lay(c, lambda n: (n.rect(x, top, x + 3, top + 13 - x % 4, C('cocoa', 1)), n.rect(x, top, x, top + 12 - x % 4, C('cocoa', 2)), n.rect(x, top + 11 - x % 4, x + 3, top + 13 - x % 4, C('ink', 0))))
    lay(c, deck, north, top + 4 + bite - yy, top)
    south = within & (yy <= g) & (yy >= g - 3 - bite[:, ::-1])
    lay(c, deck, south, yy - (g - 3 - bite[:, ::-1]), g - 3)
    lay(c, pile, x0 - 2, top + 21, 8, (2, 4, 3, 1, 0))
    lay(c, pile, x1 - 2, top + 19, 4, (0, 1, 3, 2, 1))
    lay(c, lambda n: (n.fill(poly(c.h, c.w, [(20, top + 17), (31, top + 14), (32, top + 16), (21, top + 19)]), 'cocoa', 2), n.line(20, top + 17, 31, top + 14, C('ash', 3)), n.rect(20, top + 17, 22, top + 18, C('ink', 0))))
    ink(c)
    for x, y, n in ((x0 - 4, top + 22, 9), (x1 - 4, top + 20, 9), (20, top + 20, 12)):  # the river goes round each
        c.rect(x, y, x + n, y, C('water', 5)); c.rect(x + 2, y + 1, x + n - 3, y + 1, C('water', 4))
    c.c[:top], c.c[g + 1:] = -1, -1                           # flush with the planks that hold
    return stand(c, 23.5, [2, 1], soil=None)


def ores(c, spots, seed):
    for k, (x, y, w, h) in enumerate(spots):
        lay(c, rock, x, y, w, h, seed + k * 5, 'basalt' if k % 2 else 'keep')
        ramp = ('gilt', 'ember', 'rust')[k % 3]
        c.rect(x + 2, y - h + 2, x + 3, y - h + 2, C(ramp, 4)); c.dot(x + 4, y - h + 3, C(ramp, 3)); c.dot(x + 2, y - 1, C(ramp, 2))


def stall_ore():
    """Weighed by eye, and the eye is honest."""
    def goods(c):
        ores(c, ((11, 42, 9, 8), (20, 42, 11, 11), (32, 42, 9, 7)), 9)
    def hang(c):
        market.cloth(c, ((13, 15), (41, 16)), ((8, 26), (46, 25)), 'rust', 2, 3, 3, 4, ('ash', 3, (.2, .24, .76, .8)))
        market.patch(c, 24, 19, 5, 4, 'ash', 2)
    def foot(c):                                              # a sack of the small stuff, and the lamp, for the days end early here
        lay(c, lambda n: rock(n, 3, 57, 7, 6, 31, 'basalt')); lay(c, lambda n: rock(n, 47, 57, 8, 5, 34, 'keep'))
        lay(c, lambda n: lantern(n, 34, 30))
    s, about = market.stall(hang, goods, market.trestles, foot, flame=[37, 36])
    return s, dict(about, cells=[2, 1])


def bench_ore():
    """Two trestles and a door that no longer had a house."""
    c, yy, xx = canvas(46, 36)
    g = 29
    for x in (9, 32):
        lay(c, lambda n: (rod(n, [(x + 1, 20), (x - 2, g)], 1, 'cocoa', 3), rod(n, [(x + 2, 20), (x + 5, g)], 1, 'cocoa', 2)))
    lay(c, lambda n: (plank(n, 4, 17, 41, 20, 3, 'cocoa'), n.rect(4, 17, 41, 17, C('cocoa', 5)), n.rect(30, 18, 41, 20, C('cocoa', 2)), n.dot(12, 19, C('blackiron', 3)), n.dot(34, 19, C('blackiron', 3))))
    ores(c, ((7, 16, 7, 6), (15, 16, 9, 7), (25, 16, 6, 4), (32, 16, 8, 6)), 21)
    return stand(c, 22.5, [2, 1], soil='slag')


def pieces():
    return dict(rockfall=rockfall(), avalanche=avalanche(), bridge_burnt=bridge_burnt(), vault_door=vault_door(), vault_door_open=vault_door(True), stall_ore=stall_ore(), bench_ore=bench_ore())
