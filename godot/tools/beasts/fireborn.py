"""What was made and what was lit, in the bestiary: golem, mimic; wyvern, dragon, imp, iron_demon. A function each; draw.py draws them."""
from hand import *

COLD = ('fbffff', 'b4d8e8', '84b2d4', '4f7db0', '2f4a7c')


def golem():
    """A length of old wall that stood up. It kept its moss, its iron ring, and the mark of whoever cut its stones."""
    p, S, M, O = Beast(), R('stone'), R('moss'), R('soot')
    # behind: the tower of its other shoulder, and that arm
    t = p.block([(76, 38), (74, 25), (84, 18), (98, 20), (103, 30), (100, 44), (88, 48)], S, 3, seed=1)
    p.block([(91, 47), (101, 40), (108, 47), (108, 60), (100, 68), (89, 61)], S, 3, seed=2)
    f = p.block([(87, 70), (97, 63), (107, 67), (110, 79), (104, 90), (92, 91), (85, 81)], S, 3, seed=3)
    for a in ([(91, 76), (92, 83), (91, 90)], [(98, 74), (99, 82), (98, 91)], [(104, 76), (105, 82), (104, 88)]):
        p.folds(f, [INK], (0, 1.8, *a))
    # legs
    p.block([(66, 72), (82, 72), (86, 83), (83, 95), (66, 95), (62, 84)], S, 3, seed=4)
    leg = p.block([(42, 74), (60, 72), (65, 85), (61, 96), (42, 96), (37, 85)], S, 2, seed=5)
    # the wall itself, course on course
    for i, (q, k, r) in enumerate((([(44, 66), (62, 65), (63, 76), (46, 78)], 3, S), ([(62, 65), (82, 64), (80, 76), (63, 77)], 3, O), ([(38, 55), (54, 53), (55, 66), (40, 67)], 2, S), ([(54, 53), (73, 52), (74, 64), (55, 66)], 3, S), ([(73, 52), (89, 53), (86, 65), (74, 64)], 4, S),
                                      ([(42, 42), (62, 40), (63, 53), (42, 55)], 2, O), ([(62, 40), (82, 38), (82, 52), (63, 53)], 3, S), ([(82, 38), (95, 40), (92, 53), (82, 52)], 4, S))):
        p.block(q, r, k, .22, 10 + i, 1)
    crack = [(74, 38), (71, 45), (76, 49), (70, 56), (73, 62), (65, 69), (66, 75)]
    p.put(brush(crack, 2, 3.4, 1.2), INK)
    p.put(brush(crack, .6, 1.6, .5), COLD[3])
    p.put({q for q in brush(crack, .4, 1.1, .3) if (q[1] // 3) % 3}, COLD[2])
    p.form(oval(85, 58, 4.2, 4.6) - oval(85, 58, 2.4, 2.8), R('rust')[1:], cast=2)  # where horses were tied
    p.put({(84, 53), (85, 53), (86, 53), (85, 52)}, INK)
    # the head: a lintel over a dark place
    p.block([(33, 49), (57, 46), (63, 53), (57, 62), (42, 64), (33, 58)], S, 3, seed=20)
    p.put(poly((30, 40), (68, 35), (66, 46), (57, 49), (36, 51), (30, 47)), INK)
    for x, y in ((38, 44), (52, 42)):
        p.put(fill([(x, y), (x + 3, y - 1.4), (x + 6, y), (x + 3, y + 2)]), COLD[4])
        p.put({(x + 2, y), (x + 3, y), (x + 4, y)}, COLD[2])
        p.put({(x + 3, y)}, COLD[0])
    h = p.block([(24, 34), (31, 24), (48, 18), (66, 21), (74, 30), (69, 39), (47, 42), (29, 43)], S, 2, .38, seed=21, cast=4, at=(48, 33))
    p.folds(h, S, (5, 1.6, (60, 22), (57, 30), (61, 40)), (0, 1.2, (59, 23), (55.6, 31), (59, 39)))
    p.moss(h, M, 4, 4, 5)
    # the arm on our left, and the root that holds it together
    e = p.block([(3, 52), (8, 41), (21, 37), (31, 44), (33, 57), (24, 66), (6, 63)], S, 2, .36, seed=22, cast=5)
    f = p.block([(1, 65), (12, 57), (27, 60), (31, 72), (24, 80), (5, 80)], O, 2, .34, seed=23, cast=3)
    g = p.block([(0, 81), (8, 73), (27, 74), (38, 82), (38, 91), (31, 96), (6, 96), (0, 90)], S, 2, .3, seed=24, cast=4)
    for a in ([(10, 82), (11, 89), (10, 96)], [(19, 81), (20, 89), (19, 96)], [(28, 82), (29, 89), (28, 96)]):
        p.folds(g, [INK], (0, 2, *a))
    ro = tube((30, 41, 2.4), (24, 42, 3), (20, 51, 2.8), (24, 61, 2.6), (19, 70, 2.2), (21, 79, .8)) | tube((24, 43, 2.2), (12, 41, 1.8), (5, 49, 1.4), (3, 58, .6)) | tube((23, 58, 1.8), (11, 60, 1.4), (6, 69, .6)) | tube((22, 64, 1.5), (28, 69, 1.1), (29, 76, .5))
    p.form(ro, R('hide')[1:], rough=.3, flow=70, grit=(7, 1.6), cast=2)
    p.moss(e, M, 3, 7, 4)
    p.moss({q for q in g if q[0] < 14}, M, 2, 9, 3)
    # the mason's mark
    for a in ([(48, 85), (52, 81), (56, 85)], [(52, 82), (52, 90)]):
        p.line([(x + 1, y + 1) for x, y in a], S[1], leg)
        p.line(a, S[4], leg)
    # a fern at home on the tower
    p.moss({q for q in t if q[1] < 34}, M, 3, 12, 4)
    for w, l in ((-155, 11), (-122, 12), (-90, 12), (-55, 12), (-22, 11)):
        fern(p, 88, 20, w, l, R('leaf')[2:6], M[4])
    # stones that have not got up yet
    for i, q in enumerate(([(98, 91), (102, 85), (109, 87), (110, 96), (99, 96)], [(72, 96), (74, 90), (83, 89), (87, 96)])):
        p.block(q, S, 2 + i, .3, 30 + i, 2)
    return p


def mimic():
    """It fishes, with its own tongue for a line. The gold is real: it never lets go of it."""
    p, T, G, W = Beast(), R('timber'), R('gilt'), R('wine')
    N = ['7b5a52', '5c4048', '432e40', '2e2036']

    def leg(*q, tones=N):
        for a, b in zip(q, q[1:]):
            p.form(tube((*a[:2], a[2]), (*b[:2], b[2] * .8)), tones, cast=1)
            p.form(oval(b[0], b[1], b[2] * .9, b[2] * .9), tones, cast=0)
        x, y = q[-1][:2]
        p.form(poly((x - 1.6, y - 2), (x + 1.6, y - 2), (x, y + 4)), N[1:], cast=0)
    for q in (((86, 78, 3), (104, 66, 2.6), (110, 90, 1.6)), ((78, 82, 3), (96, 78, 2.6), (99, 92, 1.6)), ((34, 82, 3), (15, 74, 2.6), (15, 91, 1.6))):
        leg(*q)
    # the box: its front, its side
    side = poly((78, 58), (97, 50), (96, 76), (78, 85))
    front = poly((22, 55), (78, 58), (78, 85), (24, 81))
    p.before(side | front, None, 3)
    p.learn(T)
    p.put(front, T[2])
    p.put(side, T[4])
    for i in range(1, 3):  # its planks
        y0, y1 = 55 + i * 8.8, 58 + i * 9
        p.line([(22, y0), (78, y1)], T[5], front)
        p.line([(22, y0 + 1), (78, y1 + 1)], T[1], front)
        p.line([(78, y1), (97, y1 - 8.4)], T[5], side)
    for m, n, k in ((front, 3, 1), (side, 5, 1)):
        for seed, tone in ((3, n), (8, n - 2 if m is front else 3)):
            p.put(spots(m, .7, 9, 1.4, seed), T[tone])
    p.put({q for q in front if q[0] < 26}, T[1])
    for a in ([(40, 66), (47, 67), (52, 66)], [(56, 78), (62, 79), (66, 78)], [(28, 74), (31, 75), (35, 74)]):
        p.folds(front, T, (5, 1.3, *a))
    # the throat
    p.put(fill([(20, 40, 1), (78, 40, 1), (99, 36, 1), (97, 51, 1), (78, 59, 1), (22, 56, 1)]), INK)
    p.put(fill([(40, 48), (52, 44), (66, 46), (70, 54), (54, 58), (42, 56)]), '4a1c3a')
    p.put(fill([(46, 51), (54, 48), (62, 50), (62, 56), (50, 58)]), '6a2440')
    for x, y in ((30, 46), (31, 46), (68, 44), (84, 46), (85, 45), (37, 52)):
        p.put({(x, y)}, 'cfe0e4')
    p.put({(74, 50), (75, 50), (76, 49)}, G[3])
    p.put({(75, 49)}, G[1])
    # what it fishes with
    l = p.form(tube((56, 54, 5.4), (48, 58, 5.4), (40, 72, 5), (30, 88, 4.6), (16, 92, 4), (7, 88, 3), (6, 85, 2)), W[1:], cast=3)
    p.folds(l, W, (4, 1.6, (52, 57), (45, 64), (39, 76)), (4, 1.6, (37, 80), (28, 90), (16, 93)), (0, 1.5, (46, 58), (39, 68), (33, 80)), (0, 1.4, (27, 87), (18, 90), (10, 89)))
    c = p.form(oval(7, 80, 5, 5.4), G, cast=2)
    p.put(oval(7, 80, 5, 5.4) - oval(6.6, 79.6, 3.6, 4), G[3])
    p.form(oval(6.8, 80, 2, 2.4), G[1:], cast=0)
    p.form(brush([(3, 87), (6, 85.6), (11, 86)], 2.6, 3, 2.4), W[1:], cast=1)
    # teeth: the wood of it, split
    def teeth(a, b, n, way, seed):
        for i in range(n):
            k = (i + .5) / n
            x, y = a[0] + (b[0] - a[0]) * k, a[1] + (b[1] - a[1]) * k
            l, w = (5 + 6 * rnd(i, 1, seed)) * way, 1.6 + 1.4 * rnd(i, 2, seed)
            q = poly((x - w, y), (x + w, y), (x + (rnd(i, 3, seed) - .5) * 3, y + l))
            p.form(q, ['f0dfba', 'd8b98a', 'a87c5c', '7b4a42'], cast=0)
            p.put({z for z in q if abs(z[1] - y) < 1.6}, T[2])
    teeth((24, 55), (43, 56), 4, -1, 1)
    teeth((60, 57), (78, 58), 4, -1, 2)
    teeth((80, 57), (96, 51), 4, -.8, 3)
    # the rim
    for a, b, t in (((21, 56), (78, 59), 1), ((78, 59), (98, 51), 3)):
        q = p.put(brush([a, b], 3, 3, 3), T[t])
        p.put(q - shift(q, 0, -1), T[t + 2])
        p.put(q - shift(q, 0, 1), T[t - 1])
    # its irons
    def iron(*pts, lit=1):
        m = poly(*pts)
        p.before(m, None, 1)
        p.learn(G)
        p.put(m, G[lit + 1])
        p.put(m - shift(m, 1, 0), G[lit])
        p.put(m - shift(m, -1, 0), G[min(4, lit + 2)])
        return m
    for x, y in ((31, 56), (64, 58)):
        iron((x, y), (x + 6, y + .4), (x + 6, y + 26), (x, y + 25.6))
        for k in (4, 12, 21):
            p.put({(x + 2, y + k), (x + 3, y + k)}, G[0])
            p.put({(x + 3, y + k + 1)}, G[-1])
    iron((86, 56), (91, 54), (91, 78), (86, 80), lit=3)
    iron((22, 74), (28, 75), (30, 82), (24, 81.6))
    q = iron((46, 58), (57, 58.6), (57, 70), (51.6, 73), (46, 69.6))
    p.put(oval(51.4, 64, 1.7, 1.7) | poly((50.6, 64), (52.6, 64), (53, 69), (50, 69)), INK)
    # the lid, up a hand's breadth
    r = fill([(78, 41, 1), (79, 27), (86, 17), (95, 18), (100, 27), (99, 36, 1)])
    d = fill([(18, 39, 1), (18, 27), (24, 17), (32, 13, 1), (86, 15.6, 1), (80, 25), (78, 42, 1)])
    p.before(r | d, None, 2)
    p.put(r, T[4])
    p.put(spots(r, .66, 9, 1.4, 5), T[5])
    p.put(d, T[2])
    for q, t in (((13, 18.6), 0), ((18.6, 27), 1), ((27, 35), 2), ((35, 44), 3)):
        p.put({z for z in d if q[0] <= z[1] - (z[0] - 18) * .045 < q[1]}, T[t])
    for y in (19, 27, 35):
        p.line([(17, y), (80, y + 2.6)], T[5] if y > 20 else T[3], d)
    for seed, tone in ((4, 3), (9, 1)):
        p.put(spots(d, .74, 10, 1.3, seed), T[tone])
    teeth((22, 40), (76, 42), 11, 1, 6)
    teeth((80, 41), (97, 36), 4, .9, 7)
    for a, b, t in (((17, 39), (78, 42), 1), ((78, 42), (99, 36), 3)):
        q = p.put(brush([a, b], 3.4, 3.4, 3.4), T[t])
        p.put(q - shift(q, 0, -1), T[t + 2])
        p.put(q - shift(q, 0, 1), T[t - 1])
    for x in (30, 64):
        iron((x + 5, 13.6 + x * .02), (x + 11, 13.9 + x * .02), (x + 6, 27), (x + 5.6, 41.4), (x - .6, 41), (x, 27))
        for a, b in ((x + 7, 17), (x + 3, 28), (x + 2, 37)):
            p.put({(a, b), (a + 1, b)}, G[0])
            p.put({(a + 1, b + 1)}, G[-1])
    iron((92, 17), (96, 18), (97, 36.4), (92, 38), lit=3)
    iron((47, 38), (55, 38.4), (54, 46), (51, 48), (48, 45.6))
    # the near legs
    for q in (((58, 84, 3.4), (62, 91, 2.8), (56, 92, 1.8)), ((88, 81, 3.6), (100, 84, 2.8), (92, 92, 1.8)), ((28, 82, 3.6), (38, 90, 2.8), (40, 92, 1.8))):
        leg(*q)
    return p


CINDER = ['80717d', '5b4d62', '40344f', '2c2340', '1d1830']


def crackle(p, m, *ways):
    """Where the fire inside it shows."""
    for w in ways:
        q = brush([(*z, 1) for z in w], .8, 2.4, .8) & m
        p.put(near(q) & m, '6e2a38')
        p.put(q, 'e07a3a')
        p.put(q & brush([(*z, 1) for z in w], 0, 1, 0), 'ffd27a')


def shadow(p, x, y, w, h):
    """Its own, on the ground: no line round it."""
    p.fine.update({q: 'b8a394' for q in oval(x, y, w, h)})
    p.fine.update({q: '96828a' for q in oval(x - 1, y, w * .72, h * .6)})


def imp():
    """A cinder that would not go out. When its shadow stops, it is above you."""
    p, C = Beast(), CINDER
    S = ['a2474c', '7e3144', '5a223e', '3c1a38', '2a142e']
    H = ['cbb9a4', '9d8a86', '6d5c69', '463950']
    wing(p, ((62, 42, 4), (76, 30, 3), (82, 12, 2.4)), [(110, 14), (106, 33), (94, 47)], (68, 54), S[1:] + ['21102a'], C[1:] + ['171327'], 2.4, .26, [fill([(96, 24), (101, 27), (98, 34), (94, 30)]), poly((106, 24), (99, 27), (107, 30))], hook=(-1, -7))
    wing(p, ((46, 42, 4), (32, 30, 3), (27, 12, 2.4)), [(2, 16), (4, 34), (15, 48)], (42, 55), S, C, 2.6, .26, [fill([(13, 24), (18, 28), (15, 35), (11, 30)]), poly((2, 24), (10, 27), (3, 31)), poly((26, 56), (28, 44), (32, 56))], hook=(2, -7))
    # its tail
    p.form(tube((58, 66, 4), (70, 74, 2.8), (82, 70, 2), (84, 60, 1.4)), C, rough=.14, flow=30, cast=1)
    p.form(poly((80, 62), (82, 52), (89, 60), (85, 60)), C, cast=0)
    # the far leg and arm
    p.form(tube((60, 64, 6), (68, 70, 4.4), (62, 78, 2.8)), C[1:] + ['171327'], rough=.12, flow=70)
    claws(p, C[1:] + ['171327'], [(63, 78), (60, 80), (58, 84)], [(63, 79), (64, 82), (63, 86)], [(64, 78), (67, 81), (68, 84)])
    p.form(tube((62, 44, 5), (72, 54, 3.6), (69, 64, 2.6)), C[1:] + ['171327'], rough=.12, flow=70)
    claws(p, C[1:] + ['171327'], [(69, 64), (66, 69), (67, 74)], [(70, 65), (70, 70), (71, 75)], [(71, 64), (74, 68), (75, 72)])
    # the trunk
    b = p.form(tube((54, 42, 10), (54, 52, 8), (55, 62, 6.6)), C, rough=.2, flow=60, grit=(5, 2.4), cast=3, fall=.3)
    crackle(p, b, [(47, 42), (51, 46), (50, 51), (54, 55)], [(60, 41), (57, 46), (60, 50), (57, 56), (58, 61)], [(53, 57), (51, 61), (54, 65)])
    l = p.form(tube((52, 64, 6.4), (43, 70, 4.8), (48, 80, 3)), C, rough=.16, flow=70, grit=(5, 2.4), cast=2)
    crackle(p, l, [(48, 64), (45, 68), (46, 72)])
    claws(p, C, [(47, 80), (43, 82), (41, 86)], [(48, 81), (47, 84), (46, 88)], [(49, 80), (52, 83), (52, 87)])
    a = p.form(tube((46, 43, 5.6), (34, 52, 4), (31, 63, 2.8)), C, rough=.16, flow=110, grit=(5, 2.4), cast=3)
    crackle(p, a, [(42, 44), (38, 48), (37, 52), (33, 55)])
    claws(p, C, [(30, 63), (25, 67), (24, 73)], [(30, 65), (28, 70), (28, 76)], [(32, 65), (32, 71), (33, 76)], [(33, 63), (36, 67), (37, 71)])
    # horns
    p.form(tube((61, 27, 3), (69, 22, 2.6), (74, 12, 1.8), (73, 3, .7)), H, rough=.12, flow=60, cast=2)
    p.form(tube((48, 27, 3.2), (41, 21, 2.8), (39, 11, 1.8), (43, 2, .7)), H, rough=.12, flow=110, cast=2)
    # the head: long, dry, nothing to speak with
    h = p.form(fill([(44, 25), (50, 21), (59, 21), (65, 26), (65, 34), (59, 42), (55, 49), (50, 51), (47, 47), (45, 38), (42, 31)]), C, rough=.16, flow=80, grit=(6, 2.4), cast=4)
    p.form(fill([(42, 28), (38, 22), (33, 21, 1), (36, 29), (43, 34)]), C, cast=1, soft=False)
    p.form(fill([(65, 28), (71, 24), (76, 25, 1), (71, 31), (65, 35)]), C[1:] + ['171327'], cast=1, soft=False)
    p.folds(h, C, (3, 1.6, (54, 26), (53, 36), (52, 48)), (0, 1.5, (50, 24), (49, 32), (49, 42)), (3, 1.4, (60, 38), (56, 43), (54, 48)))
    for q in ([(45, 32), (51, 36), (50, 38), (46, 36)], [(56, 36), (63, 31), (62, 35), (57, 38)]):
        p.put(near(fill(q)) | fill(q), INK, h)
        p.put(fill(q), 'f39a3c')
        p.put(shift(fill(q), 0, 1) & fill(q), 'ffe08a')
    p.put({(49, 48), (52, 48)}, INK)
    # what falls off it
    for x, y, c in ((36, 82, 'e07a3a'), (74, 84, 'e07a3a'), (57, 88, 'ffd27a'), (22, 60, 'e07a3a'), (88, 68, 'c05a3a')):
        p.part({(x, y), (x + 1, y), (x, y + 1), (x + 1, y + 1)}, c)
    shadow(p, 54, 97, 25, 3.4)
    return p


def rivets(p, tones, *at):
    for x, y in at:
        p.put({(x, y)}, tones[0])
        p.put({(x + 1, y), (x, y + 1)}, tones[-1])


def glow(p, *ways, w=1.6):
    """The fire, where two plates do not quite meet."""
    for q in ways:
        p.put(brush(q, w + 1.6, w + 2.6, w + 1.6), '7a2f3c')
        p.put(brush(q, w, w + 1, w), 'ea7a2e')
        p.put(brush(q, w * .2, w * .7, w * .2), 'ffd27a')


def iron_demon():
    """A furnace that got up and went to look for coal. It carries its own shovel."""
    p, B = Beast(), ['93909e', '686579', '49465c', '332f47', '221d33']
    D, H, S = B[1:] + ['1a1529'], R('ivory'), R('rust')
    cuts = (.94, .72, .36, -.02)
    # what rises from its back
    p.form(tube((86, 40, 6), (87, 24, 5), (87, 16, 5)), D, cuts, cast=1)
    p.form(fill([(79, 17), (81, 12), (93, 12), (95, 17), (91, 20), (83, 20)]), B, cuts, cast=1)
    p.put(oval(87, 14, 4.6, 1.6), INK)
    for q in ([(87, 11), (84, 7), (88, 3)], [(90, 11), (91, 8), (89, 6)]):
        p.fine.update({z: '9d8d95' for z in brush(q, 2.4, 2, 1)})
    # the far arm
    glow(p, [(78, 48), (84, 54), (86, 60)], w=3)
    p.form(tube((80, 44, 10), (87, 58, 8.6)), D, cuts)
    h = p.block([(76, 64), (84, 58), (98, 61), (102, 74), (96, 86), (80, 86), (74, 76)], D, 2, .3, 4, 3)
    glow(p, [(78, 64), (87, 61), (97, 64)], w=1.4)
    # legs
    for x, y, T in ((66, 95, D), (40, 95, B)):
        p.form(tube((x + 1, y - 26, 10), (x, y - 14, 9)), T, cuts, cast=2)
        glow(p, [(x - 9, y - 17), (x, y - 15), (x + 9, y - 17)], w=1)
        p.block([(x - 11, y - 14), (x + 9, y - 14), (x + 11, y - 5), (x + 11, y), (x - 15, y), (x - 15, y - 5)], T, 2, .24, x, 2)
        rivets(p, T, (x - 8, y - 11), (x + 5, y - 11), (x - 11, y - 3), (x + 7, y - 3))
    # the boiler
    b = p.form(fill([(28, 38), (38, 31), (56, 29), (74, 33), (82, 44), (80, 58), (72, 70), (54, 74), (36, 71), (27, 60), (24, 48)]), B, cuts, rough=.04, cast=3)
    glow(p, [(27, 60), (52, 66), (80, 58)], [(52, 30), (50, 37), (51, 42)], w=1.2)
    p.folds(b, B, (4, 2, (70, 36), (76, 48), (72, 64)), (0, 1.6, (32, 38), (28, 47), (31, 57)))
    rivets(p, B, (32, 63), (39, 66), (47, 68), (60, 68), (68, 66), (75, 61), (33, 56), (74, 54), (45, 33), (58, 32))
    p.put(spots(b, .76, 6, 4, 6), S[3])
    # its door, and what burns behind it
    g = p.form(fill([(36, 45, 1), (52, 42.6), (68, 45, 1), (68, 60, 1), (52, 63), (36, 60, 1)]), B[1:] + ['1a1529'], (.9, .5, .2, -.1), cast=2)
    w = poly((39, 47), (65, 47), (65, 58), (39, 58))
    p.put(w, 'a8402e')
    p.put({q for q in w if q[1] > 50 + 3 * math.sin(q[0] * .9) + 1.5 * math.sin(q[0] * 2.3)}, 'ea7a2e')
    p.put({q for q in w if q[1] > 53 + 2.4 * math.sin(q[0] * .9 + .5) + 1.4 * math.sin(q[0] * 2.1)}, 'fbb440')
    p.put({q for q in w if q[1] > 56 + 1.4 * math.sin(q[0] * 1.1)}, 'ffe9a8')
    for x in range(43, 65, 5):
        p.put(box(x, 47, 2, 12), B[4])
        p.put(box(x, 47, 1, 12), B[2])
    p.put((near(w) - w), INK)
    rivets(p, B, (37, 46), (66, 46), (37, 59), (66, 59))
    p.form(box(68, 50, 5, 3), R('gilt')[1:], cast=1)  # its latch
    # the coal shovel at its side
    p.form(brush([(30, 66), (27, 80)], 2.2, 2.2, 2.2), R('timber')[1:], cast=2)
    p.form(fill([(23, 79, 1), (30, 80, 1), (31, 88), (26, 92), (21, 87)]), R('stone')[2:], cast=2)
    # the near arm, its fist on the ground
    glow(p, [(20, 46), (14, 54), (14, 62)], w=3)
    p.form(tube((20, 44, 9.6), (13, 60, 8.8)), B, cuts, cast=3)
    h = p.block([(1, 74), (6, 65), (20, 63), (28, 70), (29, 86), (24, 95), (6, 95), (1, 88)], B, 2, .3, 5, 4)
    for x in (9, 15, 21):
        p.folds(h, B, (4, 2.4, (x, 78), (x, 86), (x, 96)))
        p.put(box(x, 84, 1, 6), 'a8402e')
    glow(p, [(4, 67), (14, 65), (26, 68)], w=1.4)
    rivets(p, B, (5, 76), (24, 76), (14, 73))
    # shoulders
    for q, T, r in (([(66, 40), (70, 31), (81, 29), (91, 36), (95, 49, 1), (82, 47), (72, 47, 1)], D, ((74, 35), (82, 34), (88, 40), (78, 43))), ([(8, 52, 1), (8, 38), (17, 29), (29, 29), (37, 36), (36, 46, 1), (22, 46)], B, ((15, 36), (23, 33), (31, 36), (12, 45), (24, 42)))):
        m = p.form(fill(q), T, cuts, cast=4)
        p.put({z for z in m if (z[0], z[1] + 1) not in m}, 'ea7a2e')
        rivets(p, T, *r)
    # horns, one of them short
    p.form(tube((58, 25, 4.4), (69, 24, 4), (77, 17, 2.8), (79, 7, .8)), H, rough=.12, flow=20, cast=2)
    p.form(tube((39, 26, 4.6), (28, 25, 4.2), (20, 18, 3.4), (18, 11, 2.6)), H, rough=.12, flow=160, cast=2)
    p.put(oval(18, 9.6, 2.4, 1.2), H[4])
    for a in ([(29, 21), (28, 25), (29, 30)], [(24, 19), (22, 22), (21, 26)], [(68, 20), (69, 24), (69, 28)], [(74, 17), (76, 19), (78, 21)]):
        p.folds(set(p.px), H, (4, 1.2, *a))
    # a closed helm
    m = p.form(fill([(35, 40, 1), (35, 25), (40, 17), (48, 14), (57, 17), (62, 26), (61, 40, 1), (54, 45), (46, 47, 1), (39, 45)]), B, cuts, cast=4)
    p.form(poly((45, 13), (50, 13), (50, 27), (46, 27)), B, cuts, cast=1)
    p.put(poly((36, 28), (61, 27), (61, 33), (36, 34)), INK, m)
    p.put(poly((38, 30), (45, 30), (45, 32), (38, 32)) | poly((50, 30), (59, 29), (59, 31), (50, 32)), 'fbb440', m)
    p.put({(x, 30) for x in (40, 41, 42, 53, 54, 55)}, 'fff0b8')
    for x in (39, 43, 47, 51, 55):
        p.line([(x, 37), (x, 43)], INK, m)
        p.put({(x, 39)}, 'a8402e')
    rivets(p, B, (37, 25), (59, 24), (47, 17), (47, 23))
    return p


GOLD = ['ffe6a0', 'eebd52', 'cc8d3b', '9c623c', '6b3f3e', '44283e']
SKIN = ['c65a42', '9d3c3e', '722b3d', '4b2039', '331a37']
BUFF = ['f6e8c8', 'dcc39a', 'b3917a', '7f6066', '57414f']


def scales(p, m, tones, rows, w=5, h=4):
    """Rows of scales, a few of them, where the light turns."""
    for x, y, n, dx in rows:
        for i in range(n):
            a = x + i * w + (y // h % 2) * w / 2
            p.line([(a - w * .4, y + i * dx), (a, y + h * .5 + i * dx), (a + w * .4, y + i * dx)], tones, m)


def spines(p, pts, n, long, tones, lean=30, seed=0):
    path = curve(pts, False, 20)
    for i in range(n):
        k = int((i + .5) / n * (len(path) - 2))
        (x, y), (u, v) = path[k], path[k + 1]
        a = math.atan2(v - y, u - x)
        b, l = a - math.radians(90 - lean), long * (.7 + .5 * math.sin(math.pi * (i + .5) / n)) * (.85 + .3 * rnd(i, 4, seed))
        c, s = math.cos(a) * long * .34, math.sin(a) * long * .34
        p.form(poly((x - c, y - s), (x + c, y + s), (x + math.cos(b) * l, y + math.sin(b) * l)), tones, cast=0, soft=False)


def wyvern():
    """High, out of the sun, watching the ground for the only thing that gives it away."""
    p, H = Beast(140, 112), R('ivory')
    wing(p, ((52, 46, 4.4), (43, 28, 3.6), (38, 9, 2.6)), [(9, 13), (7, 31), (19, 44)], (46, 52), SKIN[1:] + ['261430'], GOLD[2:] + ['2c1a33'], 3, .25, [poly((7, 20), (15, 22), (9, 27))], hook=(-2, -6))
    # the tail
    p.form(tube((80, 54, 7), (94, 62, 4.6), (106, 58, 3), (110, 46, 1.8)), GOLD, rough=.06, cast=1)
    p.form(poly((111, 50), (103, 42), (110, 30), (116, 41)), ['e98a50', 'c65a42', '9d3c3e', '6b3040'], cast=1)
    # the far leg
    p.form(tube((74, 58, 6), (78, 70, 4), (73, 77, 2.6)), GOLD[2:] + ['2c1a33'], cast=1)
    claws(p, GOLD[2:] + ['2c1a33'], [(73, 76), (69, 78), (67, 82)], [(74, 78), (73, 81), (73, 84)], [(75, 77), (78, 79), (79, 82)])
    b = p.form(tube((46, 48, 8), (58, 52, 11), (72, 54, 10), (84, 55, 6)), GOLD, rough=.06, cast=2, fall=.25)
    u = p.form(tube((42, 54, 4), (56, 60, 6), (72, 62, 5), (84, 59, 2)) & b, BUFF, line=GOLD[3], cast=0)
    for i in range(9):
        p.folds(u, BUFF, (3, 1.2, (46 + i * 4.4, 54 + i * .4), (47 + i * 4.4, 60 + i * .4), (50 + i * 4.4, 66)))
    # the neck, bent to look down
    n = p.form(tube((52, 49, 9), (40, 43, 7), (30, 46, 6), (27, 54, 5.4)), GOLD, rough=.06, cast=2)
    v = p.form(tube((46, 56, 3.4), (37, 51, 3), (30, 55, 2.6)) & n, BUFF, line=GOLD[3], cast=0)
    scales(p, n, GOLD[3], ((38, 40, 3, 1), (44, 45, 3, 1)))
    scales(p, b, GOLD[3], ((56, 48, 4, .6), (60, 52, 3, .6)))
    spines(p, [(28, 41), (40, 36), (52, 41), (68, 44), (84, 49)], 10, 5, SKIN, 40)
    # the near leg
    l = p.form(tube((64, 58, 7.4), (64, 71, 4.8), (57, 78, 3)), GOLD, rough=.06, cast=3)
    p.folds(l, GOLD, (4, 1.6, (66, 58), (69, 66), (65, 74)), (0, 1.5, (59, 58), (59, 66), (61, 72)))
    claws(p, GOLD, [(56, 77), (51, 79), (48, 83)], [(57, 79), (54, 83), (54, 87)], [(59, 79), (60, 83), (61, 86)], [(60, 77), (64, 79), (66, 82)])
    # the near wing
    wing(p, ((60, 49, 5.4), (70, 32, 4.4), (80, 9, 3)), [(114, 15), (109, 33), (95, 46)], (76, 55), SKIN, GOLD, 3.4, .25, [fill([(98, 26), (102, 29), (99, 34), (96, 30)]), poly((112, 22), (105, 26), (111, 28))], hook=(3, -7))
    # its head
    p.form(tube((28, 48, 2.6), (39, 38, 2.4), (47, 28, 1.6), (50, 17, .6)), H[1:], rough=.1, flow=130, cast=1)
    h = p.form(fill([(32, 47), (26, 44), (19, 48), (12, 56), (5, 63), (4, 68), (9, 71), (18, 68), (27, 65), (33, 58)]), GOLD, rough=.06, cast=3)
    p.form(fill([(7, 70), (17, 68), (27, 63), (30, 65), (24, 71), (13, 74.6)]), BUFF, cast=1)
    p.line([(6, 70), (17, 68), (27, 62)], INK, set(p.px))
    p.put(fill([(16, 55), (21, 52), (25, 54), (21, 57)]), INK, h)
    p.put({(20, 54), (21, 54), (19, 55)}, 'ffd27a')
    p.form(fill([(13, 54), (19, 48.6), (27, 49), (29, 53), (21, 51.6)]), GOLD, cast=1, lift=.1)
    p.put({(7, 64), (8, 63)}, INK)
    p.folds(h, GOLD, (3, 1.4, (27, 56), (22, 61), (14, 64)), (4, 1.3, (31, 50), (30, 57), (27, 61)))
    for x, y in ((9, 71), (13, 70), (18, 68.6)):
        p.form(poly((x - 1, y), (x + 1.4, y - .6), (x + .2, y + 3.6)), H[:4], cast=0)
    p.form(tube((31, 50, 3.2), (43, 43, 2.8), (54, 33, 2), (59, 21, .7)), H, rough=.1, flow=130, cast=2)
    for a in ([(37, 44), (40, 47)], [(43, 39.6), (46, 43)], [(49, 35), (51, 38)]):
        p.line(a, H[3], set(p.px))
    p.form(poly((30, 55), (38, 54), (32, 60)), SKIN, cast=1)
    shadow(p, 52, 94, 28, 3.4)
    return p


EMBER = ['ef9a62', 'd2623f', 'ac3d39', '802c3c', '57213b', '381935']


def link(p, x, y, r, tones, flat=False, broken=False):
    m = oval(x, y, r, r * (.5 if flat else .78))
    m -= oval(x, y, r - 1.7, max(.6, r * (.5 if flat else .78) - 1.5))
    if broken:
        m -= box(round(x + r * .2), round(y - r), 3, round(r))
    p.form(m, tones, cast=1)


def dragon():
    """Fafnyr, who was under the mountain. He keeps the first letter anybody ever brought him where he can feel it."""
    p, E, H, I = Beast(170, 124), EMBER, R('ivory'), R('stone')[1:]
    D, B = E[1:] + ['26132c'], ['f0cf80', 'd6a251', 'a97244', '774a42', '4d3040']
    # the far wing, and the tail
    wing(p, ((90, 52, 5), (100, 36, 4), (103, 20, 3)), [(136, 27), (138, 42)], (114, 56), D[1:] + ['1f1028'], D, 3.2, .2, hook=(2, -7))
    t = p.form(tube((130, 86, 14), (147, 96, 9), (155, 88, 5.6), (151, 76, 3)), E, rough=.08, cast=1)
    p.form(poly((151, 80), (142, 72), (147, 60), (156, 70)), D, cast=1)
    # his flank
    b = p.form(fill([(62, 58), (82, 48), (104, 48), (124, 58), (139, 76), (140, 96), (126, 108), (84, 110), (62, 106), (54, 88), (56, 68)]), E, rough=.08, flow=20, grit=(9, 3), cast=2, fall=.5)
    spines(p, [(80, 49), (102, 47), (122, 56), (138, 74)], 9, 7, D, 40)
    # the haunch, the foot, and what was round it
    h = p.form(fill([(98, 78), (112, 67), (128, 70), (139, 85), (136, 101), (120, 110), (104, 109), (95, 96)]), E, rough=.08, cast=4, fall=.3)
    scales(p, h, E[3], ((108, 74, 4, 1), (106, 80, 5, 1), (108, 86, 4, 1)))
    p.folds(h, E, (5, 1.8, (100, 84), (98, 96), (106, 107)), (0, 1.8, (101, 80), (111, 71), (122, 71)))
    f = p.form(fill([(112, 101), (100, 101), (88, 105), (84, 111, 1), (114, 111, 1)]), E, cast=2)
    p.folds(f, E, (5, 1.4, (92, 104), (90, 108), (90, 112)), (5, 1.4, (98, 103), (96, 107), (96, 112)))
    for x in (85, 91, 97):
        p.form(poly((x + 2, 107), (x + 4, 111), (x - 3, 112)), H, cast=0)
    for x, y, l in ((117, 108, False), (123, 110, True), (130, 109, False)):
        link(p, x, y, 4, I, l, x == 130)
    k = p.form(fill([(104, 99, 1), (112, 98, 1), (114, 111, 1), (106, 112, 1)]), I, cast=2)
    p.put({q for q in k if (q[0] - 1, q[1]) not in k}, I[0])
    p.put(spots(k, .6, 4, 3, 2), '90494a')
    # his wing, laid over him for a blanket
    w = wing(p, ((78, 70, 7), (99, 80, 5), (86, 42, 4.4)), [(148, 66), (143, 84), (128, 97)], (108, 88), ['c5563f', '9b3a3d', '71293c', '4b1f39', '331935'], E, 4, .16, [fill([(124, 76), (129, 78), (126, 83), (122, 80)]), poly((146, 74), (138, 77), (145, 81))], cast=4, hook=(-5, -9))
    # the letter
    m = p.part(poly((70, 48), (84, 43), (88, 53), (74, 58)), 'f4e4c0', INK)
    p.put(m - shift(m, 0, -1), 'c9ad8a')
    p.line([(71, 48), (80, 51), (84, 44)], 'b59a80', m)
    p.put(oval(79.6, 50.6, 1.8, 1.7), 'a93a40')
    # the chest and the neck
    c = p.form(fill([(58, 68), (74, 62), (84, 74), (84, 94), (74, 107), (58, 107), (50, 92)]), E, rough=.08, cast=4, fall=.3)
    n = p.form(tube((74, 74, 16), (62, 58, 14), (46, 58, 12), (39, 72, 11)), E, rough=.08, cast=4, fall=.2)
    v = p.form((tube((64, 92, 9), (57, 78, 8), (46, 70, 7), (36, 76, 6)) & (n | c)), B, line=E[4], cast=0)
    for i in range(9):
        x, y = 40 + i * 3, 71 + i * 3.4
        p.folds(v, B, (3, 1.4, (x - 6, y + 6), (x + 1, y + 4), (x + 7, y - 2)))
    scales(p, n, E[3], ((52, 50, 4, 1.4), (56, 56, 4, 2), (64, 62, 3, 2)))
    spines(p, [(40, 56), (50, 46), (64, 44), (78, 54)], 7, 7, D, 40)
    # the leg he lies on
    p.form(tube((70, 98, 9), (56, 105, 7), (40, 107, 5.4), (22, 107.6, 4.6)), D, rough=.08, cast=2)
    l = p.form(tube((80, 90, 11), (72, 103, 8.4), (54, 107, 5.6), (38, 108, 5)), E, rough=.08, cast=3)
    p.folds(l, E, (4, 1.8, (84, 92), (78, 102), (66, 108)), (0, 1.6, (72, 88), (66, 98), (56, 103)))
    for x, y in ((14, 109), (19, 110.4), (31, 110), (36, 111)):
        p.form(poly((x + 4, y - 4), (x + 5, y + 1), (x - 2, y + 1.6)), H, cast=1)
    # the head on it
    p.form(tube((44, 72, 4), (60, 62, 3.6), (70, 46, 2.6), (71, 32, .9)), H[1:], rough=.12, flow=130, cast=2)
    j = p.form(fill([(9, 97), (20, 98), (38, 96), (50, 90), (50, 98), (36, 105), (18, 106), (9, 102.6)]), E, cast=2, fall=.3)
    p.form(tufts([(46, 99), (34, 104), (22, 105)], 6, 6, 4, 10, 3), H[1:], cast=1)
    h = p.form(fill([(54, 82), (48, 72), (38, 69), (27, 72), (18, 80), (9, 84), (5, 90), (6, 97), (14, 100), (28, 99), (42, 97), (52, 92)]), E, rough=.07, cast=4)
    q = p.form(fill([(8, 85), (14, 82.6), (17, 88), (15, 95), (9, 97.6), (5.4, 94), (5.4, 89)]), ['dcbf9e', 'b8937c', '8a6766', '5f4553'], cast=0, line=None)
    p.put(fill([(8, 89), (11, 87.4), (12, 89.6), (9.4, 91)]), INK)
    p.line([(6, 98), (16, 99.6), (30, 98), (42, 95), (47, 90)], INK, h | j)
    p.put(fill([(27, 81), (33, 77.6), (41, 79), (38, 83.6), (31, 84)]), INK, h)
    p.put(fill([(30, 81.4), (34, 80), (38.6, 80.6), (36, 83), (32, 83)]), 'f2b944')
    p.put({(33, 81), (34, 81), (34, 82), (34, 80)}, INK)
    p.put({(32, 81)}, 'fff0b8')
    d = p.form(fill([(25, 81), (30, 75), (38, 74), (45, 79), (43, 82), (36, 79.8), (30, 81)]), E, cast=1, lift=.08)
    p.folds(h, E, (4, 1.5, (29, 86), (35, 87), (41, 84)), (5, 1.3, (30, 89), (36, 90), (43, 87)), (0, 1.5, (20, 82), (25, 77), (32, 73)), (4, 1.5, (20, 86), (24, 90), (22, 95)), (3, 1.4, (46, 80), (49, 86), (47, 92)))
    p.put({(28 + i * 3, 73 + (i % 2)) for i in range(5)}, 'd9c9b4')  # his age, on the brow
    p.form(poly((19, 98.6), (23, 98.4), (21, 103)), H, cast=1)
    for a, b, l in ((50, 82, 13), (52, 88, 12), (49, 94, 10)):
        p.form(poly((a - 2, b - 2.4), (a - 1, b + 3), (a + l, b + 1 - l * .3)), D, cast=1)
    r = p.form(tube((48, 76, 5), (64, 71, 4.4), (79, 57, 3.4), (84, 42, 2)), H, rough=.12, flow=130, cast=3)
    for a in ([(54, 71), (57, 77)], [(60, 69), (64, 75)], [(66, 65), (71, 70)], [(72, 60), (77, 64)], [(77, 54), (82, 57)]):
        p.line(a, H[3], r)
    for w in ([(4, 84), (1, 79), (5, 74), (3, 68)], [(7, 82), (8, 77), (6, 73)]):
        p.fine.update({z: 'b3a097' for z in brush(w, 2, 1.6, .8)})
    return p


CAST = {'golem': golem, 'mimic': mimic, 'wyvern': wyvern, 'dragon': dragon, 'imp': imp, 'iron_demon': iron_demon}
