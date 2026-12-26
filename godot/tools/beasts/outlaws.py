"""The outlaws of the bestiary: pirate, pirate_gunner, pirate_captain, turncoat, turncoat_bowman, cutthroat. People, in people's
proportions, in the hero's own planes (../doll_art.py). A function each; draw.py draws them."""
from hand import *

SEA = ['8d97b4', '66709a', '4a5078', '35385a', '262644', '1b1932']
CLOTH = ['9a8b86', '776771', '584a5c', '3f3449', '2c2338']
COAT = ['d0705a', 'ab4a44', '803340', '58223a', '391932']


def face(p, x, y, S, k=1., hair='4a3040', brow=1.):
    """Turned three quarters to the left: a lit front, a cheek out of the light, a jaw in the dark."""
    at = lambda *q: [(x + a * k, y + b * k, *c) for a, b, *c in q]
    m = fill(at((-7.6, -10), (-8.6, -4), (-7.8, -.8), (-11, 3.6), (-8.8, 5), (-9, 7.8), (-7, 11), (-2, 12.4), (4, 9.6), (8.6, 2), (9, -9)))
    p.learn(S)
    p.before(m, S[-1], 3)
    p.put(m, S[1])
    p.put(fill(at((-7, 5), (-3, 5.6), (0, 1), (2, -4), (2, -10), (10, -10), (10, 4), (4, 11), (-2, 14), (-8, 11), (-7.4, 8.4))), S[2], m)
    p.put(fill(at((-4, 9), (1, 7), (4, 1), (5, -10), (12, -10), (10, 4), (4, 12), (-3, 14))), S[3], m)
    p.put(fill(at((-9, -4), (-5.4, -4.6), (-4.6, -1), (-6.4, 3), (-8.4, 2.4), (-8, -1))), S[0], m)
    p.put(fill(at((-9.6, 2), (-7.6, 1), (-6.6, 3.6), (-9.6, 4.4))), S[0], m)
    p.folds(m, S, (3, 1.5, *at((-5.4, -1), (-5.2, 2), (-6.4, 4.6))), (3, 1.4, *at((-3.4, 3.4), (-1.4, 5.4), (-1.6, 8))), (3, 1.4, *at((-9, 5.6), (-7.4, 5.4), (-6, 6))))
    p.line(at((-8.6, 7.2), (-6, 7), (-2.6, 7.8)), S[4], m)
    p.put(fill(at((-8.6, -1.4), (-6.6, -1.8), (-6, .6), (-8.2, .8))) | fill(at((-4, -1.6), (-1, -2.4), (2, -1), (-.6, .8), (-3.6, .8))), S[3], m)
    a, b = round(x - 3.4 * k), round(y - .8 * k)
    p.put({(a, b), (a + 1, b), (a + 2, b), (a + 3, b)} | {(a + 1, b + 1)}, INK, m)
    p.put({(a, b + 1), (a + 2, b + 1)}, 'f2e8dc', m)
    a = round(x - 7.4 * k)
    p.put({(a, b), (a + 1, b), (a, b + 1)}, INK, m)
    p.put({(a + 1, b + 1)}, 'f2e8dc', m)
    p.put(brush(at((-5, -3.6), (-1.6, -4.4), (3, -2.4)), 1.4 * brow, 2 * brow, 1.2 * brow) | brush(at((-8.6, -3.4), (-7, -3.6), (-6, -3)), 1.4 * brow, 1.6 * brow, 1.2 * brow), hair, m)
    return m, at


def cutlass(p, hilt, tip, w=5., bow=4., G=None):
    """Its blade from under the hand to the tip, bowed to the left."""
    G, I = G or R('gilt'), R('stone')
    (x, y), (u, v) = hilt, tip
    d = math.dist(hilt, tip)
    a, b = (v - y) / d, (x - u) / d
    mid = ((x + u) / 2 - a * bow, (y + v) / 2 - b * bow)
    m = fill([(x - a * w * .4, y - b * w * .4, 1), (mid[0] - a * w * .55, mid[1] - b * w * .55), (u, v, 1), (mid[0] + a * w * .5 + (u - x) * .2, mid[1] + b * w * .5 + (v - y) * .2), (x + a * w * .4, y + b * w * .4, 1)])
    p.form(m, I[:5], (.92, .66, .2, -.3), puff=.6, cast=1)
    p.put({q for q in m if (q[0] - 1, q[1]) not in m}, I[0])
    p.folds(m, I, (4, 1.4, (x + a, y + b), (mid[0] + a * 1.4, mid[1] + b * 1.4), (u, v)))
    p.form(fill([(x - a * 6, y - b * 6), (x - a * 2 + (u - x) * .06, y - b * 2 + (v - y) * .06), (x + a * 6, y + b * 6), (x + a * 3 - (u - x) * .05, y + b * 3 - (v - y) * .05), (x - a * 4 - (u - x) * .04, y - b * 4 - (v - y) * .04)]), G, cast=1)
    return m


def leg(p, hip, knee, foot, T, B, k=1., tall=13):
    """Breeches to the knee and under it, then a boot."""
    m = p.form(tube((*hip, 8.4 * k), (*knee, 6.8 * k)) | tube((*knee, 6.4 * k), (foot[0], foot[1] - 10 * k, 4.6 * k)), T, rough=.06, cast=2)
    (a, b), (c, d) = hip, knee
    p.folds(m, T, (len(T) - 1, 1.7, (c + 5 * k, d - 4 * k), (c + 2 * k, d + 1), (c + 4 * k, d + 6 * k)), (0, 1.6, ((a + c) / 2, (b + d) / 2 - 4 * k), (c + 2 * k, d - 4.6 * k), (c - 4 * k, d - 2 * k)), (len(T) - 1, 1.5, ((a + c) / 2 + 2, (b + d) / 2 - 3 * k), ((a + c) / 2, (b + d) / 2), ((a + c) / 2 + 2, (b + d) / 2 + 5 * k)))
    boot(p, *foot, B, k, tall)
    return m


def sleeve(p, C, *pts, folds=()):
    m = p.form(tube(*pts), C, rough=.06, cast=3)
    p.folds(m, C, *folds)
    return m


def tricorn(p, x, y, k=1., plume=False):
    at = lambda *q: [(x + a * k, y + b * k, *c) for a, b, *c in q]
    G = R('gilt')
    c = p.form(fill(at((-10, 0), (-9, -9), (-2, -12), (7, -11), (11, -3), (11, 2))), SEA, cast=2)
    p.folds(c, SEA, (4, 1.6, *at((-2, -11), (0, -6), (-1, 0))))
    b = p.form(fill(at((-20, 1, 1), (-12, -7), (-3, -4.4), (6, -7), (15, -7), (21, 0, 1), (12, 3), (0, 1.6), (-10, 4))), SEA, cast=3)
    e = b - shift(b, 0, 1)
    p.put(e, G[2])
    p.put({q for q in e if q[0] < x + 2 * k}, G[1])
    return at


def pirate():
    """Waiting to be paid. The box was the post's; he sits on the seal."""
    p, L, V, K = Beast(), R('linen')[:5], R('cocoa'), R('skin')[1:] + ['4e2740']
    S, W, T = ['f0b984', 'd48f62', 'ad674e', '824646', '5a2f42'], ['cf6a50', 'a94343', '7a2f43', '4e2240'], R('timber')
    # the strongbox
    p.block([(56, 70), (62, 64), (106, 64), (110, 70), (110, 73), (56, 73)], T, 1, .2, 1, 1)
    p.block([(57, 73), (110, 73), (110, 96), (57, 96)], T, 2, .16, 2, 1)
    for y in (80, 88):
        p.line([(58, y), (109, y)], T[5])
        p.line([(58, y + 1), (109, y + 1)], T[1])
    for x in (62, 96):
        q = p.put(box(x, 64, 6, 32), R('stone')[3])
        p.put(q - shift(q, 1, 0), R('stone')[2])
        p.put(q - shift(q, -1, 0), R('stone')[5])
        p.put({(x + 2, 76), (x + 2, 84), (x + 2, 92)}, R('stone')[0])
    m = p.part(box(74, 76, 16, 11), 'ecdcb4', INK)
    p.put(m - shift(m, -1, -1), 'c2a585')
    p.line([(74, 76), (82, 82), (89, 76)], 'a18a84', m)
    p.put(box(81, 80, 3, 3), 'a94343')
    # the far leg
    leg(p, (76, 60), (48, 62), (42, 96), CLOTH[1:] + ['211a30'], R('boot')[1:], .92)
    # the cutlass, and the arm that leans on it
    cutlass(p, (27, 52), (21, 96), 6, 3)
    p.form(tube((27, 50, 1.8), (28, 42, 1.8)), R('boot')[1:], cast=0)
    sleeve(p, L[1:] + ['6b5a72'], (62, 40, 6), (48, 50, 6), folds=[(3, 1.6, (56, 40), (54, 46), (56, 52))])
    p.form(tube((47, 50, 4.4), (33, 46, 3.4)), S[1:] + ['3f2238'], cast=2)
    p.form(oval(28.4, 40, 2.4, 2.4), R('gilt'), cast=1)
    fist(p, 29, 46, S, .84, 10)
    # his shirt, his waistcoat, his sash
    b = p.form(fill([(60, 38), (68, 32), (82, 33), (90, 42), (91, 54), (88, 64), (68, 65), (63, 54), (58, 46)]), L, rough=.06, cast=2)
    p.folds(b, L, (3, 1.6, (70, 34), (69, 46), (71, 60)), (4, 1.4, (72, 36), (73, 48), (72, 60)))
    p.put(fill([(66, 33), (73, 34), (70, 44)]), S[1], b)
    for q in ([(60, 38), (66, 33, 1), (69, 46), (69, 63, 1), (65, 60), (62, 52), (58, 46)], [(74, 33, 1), (82, 33), (90, 42), (91, 54), (88, 64), (75, 64, 1), (73, 48)]):
        v = p.form(fill(q), V, rough=.08, cast=2)
    p.folds(v, V, (4, 1.8, (84, 38), (82, 50), (84, 62)), (0, 1.5, (76, 36), (75, 48), (77, 60)))
    for y in (46, 52, 58):
        p.put({(76, y), (77, y)}, R('gilt')[1])
    s = p.form(brush([(66, 61), (78, 64), (91, 60)], 7, 8, 7), W, rough=.1, flow=0, cast=2)
    p.folds(s, W, (3, 1.4, (68, 63), (78, 66), (90, 62)), (0, 1.3, (68, 59.6), (78, 62), (88, 59)))
    p.form(fill([(88, 60), (94, 64), (98, 74), (95, 82, 1), (92, 76), (88, 79, 1), (87, 68)]), W, rough=.14, flow=70, cast=1)
    # the near leg
    leg(p, (80, 65), (58, 66), (60, 97), CLOTH, R('boot'), 1.04)
    # the near arm, on his knee
    a = sleeve(p, L, (84, 42, 7), (88, 55, 6.4), (80, 60, 5.4), folds=[(3, 1.8, (86, 40), (90, 50), (86, 60)), (3, 1.5, (80, 48), (84, 54), (80, 58)), (0, 1.5, (80, 40), (83, 48), (82, 54))])
    p.form(tube((80, 60, 4.6), (66, 59, 3.8)), S, cast=2)
    p.folds(set(p.px), S, (3, 1.3, (77, 62), (72, 62), (67, 61)))
    fist(p, 61, 59, S, .86, 60)
    # his neck, his head
    p.form(tube((73, 36, 5), (70, 28, 5)), S[1:] + ['3f2238'], cast=1)
    m, at = face(p, 66, 21, S, 1.04)
    p.put(spots({q for q in m if q[1] > 25}, .42, 2, 2, 3), S[3])
    p.put(brush(at((-9.4, 6), (-6, 5.4), (-2, 7.6)), 1, 2.2, .8), '4a3040')
    p.form(oval(74, 22, 2.4, 3.2), S[1:], cast=1)
    p.put({(74, 26), (75, 27), (74, 28), (73, 27)}, R('gilt')[1])
    k = p.form(fill([(57, 17), (57, 10), (63, 5), (72, 5), (78, 11), (78, 20), (73, 18.6), (65, 16)]), W, rough=.06, cast=3)
    p.folds(k, W, (3, 1.6, (66, 7), (72, 12), (77, 18)), (3, 1.4, (60, 9), (68, 13), (76, 19)), (0, 1.5, (60, 8), (66, 7), (72, 9)))
    for q in ([(77, 17), (85, 18), (90, 24, 1), (84, 23), (86, 27, 1), (77, 21)], ):
        p.form(fill(q), W, cast=1)
    p.form(oval(78, 18, 2.4, 2.6), W, cast=1)
    return p


def pirate_gunner():
    """He loads it with whatever there is. Tonight it was the captain's table."""
    p, G, W, I = Beast(), R('gilt'), R('timber'), R('stone')
    S = ['e6a978', 'c68058', '9c5a4a', '733f44', '4e2a3e']
    D = SEA[1:] + ['14122a']
    # a spoon, first out
    p.part(brush([(17, 42), (9, 39.4)], 2, 2, 2), I[1])
    q = p.form(oval(5, 38, 4.6, 3), I[:5], cast=0)
    p.put({(4, 38), (5, 38)}, I[4])
    # the far leg, planted
    leg(p, (74, 72), (48, 69), (48, 96), CLOTH[1:] + ['211a30'], R('boot')[1:], 1.)
    sleeve(p, D, (64, 46, 6), (52, 57, 5.4), (44, 52, 4.6), folds=[(4, 1.6, (62, 52), (54, 60), (46, 56))])
    # the near leg, on its knee
    m = p.form(tube((80, 72, 9), (76, 89, 7.6)) | tube((76, 90, 6.4), (94, 91, 5)), CLOTH, rough=.06, cast=2)
    p.folds(m, CLOTH, (4, 1.7, (82, 80), (84, 86), (80, 94)), (0, 1.6, (74, 74), (71, 82), (71, 90)))
    q = p.form(fill([(90, 85), (99, 84), (107, 87), (110, 92), (109, 97, 1), (102, 97, 1), (99, 96), (90, 96)]), R('boot'), cast=2)
    p.put({z for z in q if z[1] > 95 or z[0] > 107 and z[1] > 90}, INK)
    # his coat
    c = p.form(fill([(58, 44), (66, 37), (79, 37), (90, 46), (93, 60), (99, 74), (108, 83), (100, 84), (98, 90, 1), (90, 82), (84, 86, 1), (74, 76), (64, 74), (60, 60)]), SEA, rough=.06, cast=3, fall=.2)
    p.folds(c, SEA, (4, 2, (84, 50), (88, 66), (97, 82)), (4, 1.8, (76, 62), (80, 72), (86, 82)), (0, 1.7, (80, 48), (84, 62), (92, 76)), (4, 1.7, (66, 44), (66, 56), (69, 70)))
    p.put(fill([(60, 42), (68, 38), (68, 50), (63, 58)]), R('linen')[1], c)
    p.put(fill([(63, 44), (68, 40), (68, 50), (64, 57)]), R('linen')[3], c)
    p.line([(69, 38), (69, 52), (66, 72)], G[1], c)
    p.line([(70, 38), (70, 52), (67, 72)], G[3], c)
    for y in (46, 53, 60, 67):
        p.put({(73, y), (74, y)}, G[1])
        p.put({(74, y + 1)}, G[3])
    b = p.form(brush([(64, 70), (78, 73), (94, 67)], 4.4, 4.8, 4.4), R('boot'), cast=2)
    p.form(box(68, 69, 6, 6), G, cast=1)
    p.put(box(70, 71, 2, 2), INK)
    h = p.form(fill([(84, 70), (91, 69), (97, 74), (99, 84, 1), (93, 82), (86, 77)]), R('ivory')[1:], cast=2)  # his powder
    p.form(brush([(83, 69), (87, 73), (87, 78)], 3, 3.4, 3), G, cast=1)
    # his head, down on the stock
    p.form(tube((72, 41, 5), (69, 33, 5)), S[1:] + ['3a2036'], cast=1)
    m, at = face(p, 65, 26, S, 1.)
    p.form(fill(at((-9, 6), (-5, 5), (0, 8), (4, 2), (8, 0), (8, 6), (3, 12), (-3, 15), (-8, 12))), ['6d5258', '513b49', '3a2a3c', '281d30'], rough=.2, flow=70, cast=1)
    p.line(at((-7, 8.6), (-4, 8.4)), S[3], None)
    p.form(oval(73, 27, 2.2, 3), S[1:], cast=1)
    p.form(tufts([(76, 32), (76, 20)], 4, 5, 4, -60, 3) | fill([(70, 18), (77, 17), (78, 28), (74, 34), (73, 24)]), ['6d5258', '513b49', '3a2a3c', '281d30'], cast=1)
    F = ['fffaf0', 'ded6dc', 'b0a6b8', '7c7290']
    for a in ([(74, 13), (84, 3), (97, 5), (102, 11)], [(76, 14), (90, 10), (101, 16), (104, 23)]):
        f = p.form(brush(a[:3], 5, 7, 5) | brush(a[1:], 7, 5, .8), F, rough=.2, flow=20, grit=(5, 2), cast=1)
        p.folds(f, F, (3, 1.3, *a))
    tricorn(p, 66, 16, .96)
    # the gun
    st = p.form(fill([(54, 41, 1), (66, 40), (76, 42), (86, 44, 1), (87, 55, 1), (77, 51), (66, 48), (54, 47, 1)]), W, rough=.2, flow=8, grit=(9, 1.6), cast=3)
    for i, y in enumerate((39, 40, 41, 42, 43, 44, 45, 46)):
        p.put({(x, y) for x in range(24, 60)}, (I[1], I[0], I[1], I[2], I[2], I[3], I[4], I[4])[i])
    p.before({(x, y) for x in range(24, 60) for y in range(39, 47)}, None, 2)
    for x in (34, 47):
        p.put(box(x, 39, 3, 8), G[2])
        p.put(box(x, 39, 3, 2), G[0])
    bl = p.form(fill([(30, 38, 1), (22, 36), (14, 31, 1), (13, 53, 1), (22, 49), (30, 47, 1)]), I, (.92, .7, .4, .1, -.2), cast=2)
    p.form(oval(14, 42, 3.6, 11), I[1:], cast=0)
    p.put(oval(13.6, 42, 2.4, 9), INK)
    p.put(brush([(15, 41.4), (9, 39.4)], 2, 2, 2), I[1])
    p.form(fill([(56, 38), (62, 33), (64, 36), (61, 40)]), I[1:], cast=1)  # its cock
    fist(p, 40, 49, S[1:] + ['3a2036'], .84, 90)
    # the arm that will do it
    a = sleeve(p, SEA, (82, 46, 7.6), (85, 60, 6.4), (74, 58, 5.4), folds=[(4, 1.8, (88, 50), (90, 60), (80, 64)), (0, 1.7, (78, 42), (81, 52), (80, 58)), (4, 1.5, (78, 52), (82, 58), (78, 62))])
    q = p.form(brush([(76, 51), (73, 57), (74, 64)], 5, 6, 5), SEA[:5], cast=2)
    p.put(q - shift(q, -1, 0), G[1])
    p.put({(75, 58), (75, 61)}, G[0])
    fist(p, 66, 52, S, .86, 70)
    return p


def pirate_captain():
    """Forty years at sea, and one leg of elm. The gull has never been wrong about the weather."""
    p, G, I = Beast(), R('gilt'), R('stone')
    S = ['f2bf92', 'd89a70', 'b27058', '8a4e4c', '603444']
    D = COAT[1:] + ['26122a']
    # behind: the far skirt of his coat, a leg, and one of elm
    p.form(fill([(46, 56), (60, 58), (58, 76), (50, 86), (40, 90, 1), (36, 84), (41, 70)]), D, rough=.06, fall=.3)
    leg(p, (56, 60), (51, 73), (48, 96), CLOTH[1:] + ['211a30'], R('boot')[1:], .9)
    m = p.form(tube((66, 60, 7.6), (68, 73, 6)), CLOTH, cast=2)
    p.form(fill([(62, 73, 1), (74, 73, 1), (72, 80), (69.6, 95, 1), (66.4, 95, 1), (64.6, 80)]), R('timber'), rough=.16, flow=88, grit=(9, 1.6), cast=2)
    p.put(box(66, 94, 4, 3), INK)
    for y in (76, 79):
        p.line([(63, y), (73, y)], R('timber')[4])
    p.form(brush([(61, 73), (68, 75), (75, 73)], 3, 3.4, 3), R('boot'), cast=1)
    # the cutlass he walks with
    cutlass(p, (26, 58), (16, 96), 6, 3)
    p.form(tube((26, 56, 1.8), (28, 49, 1.8)), R('boot')[1:], cast=0)
    sleeve(p, D, (48, 41, 6.4), (37, 53, 5.6), (32, 52, 5), folds=[(4, 1.6, (46, 48), (40, 56), (34, 57))])
    p.form(brush([(33, 46), (35, 52), (34, 58)], 4, 5, 4), D[:5], cast=1)
    p.put(set(stroke([(31, 47), (33, 52), (32, 58)])), G[1])
    p.form(oval(28.6, 47, 2.4, 2.4), G, cast=1)
    fist(p, 28, 53, S, .8, 0)
    # his waistcoat
    b = p.form(fill([(46, 40), (54, 34), (66, 34), (74, 42), (73, 56), (70, 66), (50, 66), (47, 54)]), SEA, rough=.04, cast=2)
    p.folds(b, SEA, (4, 1.6, (56, 40), (55, 52), (56, 64)))
    for y in (50, 55, 60):
        p.put({(53, y), (54, y)}, G[1])
        p.put({(54, y + 1)}, G[3])
    p.form(brush([(48, 62), (58, 65), (72, 62)], 4.4, 4.8, 4.4), R('boot'), cast=1)
    p.form(box(51, 61, 7, 7), G, cast=1)
    p.put(box(53, 63, 3, 3), INK)
    # his coat, with the wind in it
    l = p.form(fill([(46, 38), (52, 34, 1), (50, 48), (50, 62), (47, 78), (42, 88, 1), (39, 76), (43, 60), (42, 48)]), COAT, rough=.06, cast=2)
    r = p.form(fill([(62, 33, 1), (70, 35), (78, 44), (77, 58), (83, 70), (94, 79), (104, 82), (97, 85), (99, 91, 1), (87, 88), (76, 85, 1), (68, 74), (62, 62), (60, 46)]), COAT, rough=.06, cast=3, fall=.25)
    p.folds(r, COAT, (4, 2, (72, 58), (78, 72), (90, 86)), (4, 1.7, (68, 60), (72, 72), (78, 82)), (0, 1.8, (70, 56), (76, 68), (86, 78)), (4, 1.7, (74, 44), (70, 52), (72, 60)))
    for m, pts in ((l, [(51, 35), (49, 48), (49, 62), (46, 78), (42, 88)]), (r, [(62, 33), (61, 46), (63, 62), (69, 74), (77, 85)])):
        p.put(brush(pts, 2, 2.2, 2), G[1], m)
        p.put(shift(brush(pts, 1.2, 1.2, 1.2), 1, 0), G[3], m)
    # the arm on his belt
    sleeve(p, COAT, (73, 43, 7.4), (86, 55, 6), (78, 63, 5.2), folds=[(4, 1.8, (80, 46), (90, 56), (82, 68)), (0, 1.7, (70, 38), (80, 44), (86, 51)), (4, 1.5, (80, 54), (84, 60), (78, 66))])
    q = p.form(brush([(75, 58), (77, 63), (76, 69)], 5, 6, 5), COAT, cast=2)
    p.put(q - shift(q, 1, 0), G[1])
    fist(p, 70, 65, S, .8, 60)
    # his head, his beard
    p.form(tube((62, 36, 5), (61, 30, 5)), S[1:] + ['45273a'], cast=1)
    m, at = face(p, 57, 24, S, .98, hair='e6dfe4', brow=1.3)
    B = ['fffaf0', 'e3dbe0', 'b9aebd', '877b98', '5f5277']
    d = p.form(fill([(64, 22), (67, 26), (67, 36), (63, 46), (56, 54, 1), (50, 48), (47, 39), (47.6, 32), (52, 30.6), (57, 32), (61, 28)]) | tufts([(66, 38), (57, 53), (48, 42)], 6, 5, 4, 20, 2), B, rough=.24, flow=84, grit=(9, 2), cast=3)
    p.folds(d, B, (3, 1.6, (60, 34), (58, 42), (56, 51)), (3, 1.5, (54, 35), (53, 42), (54, 48)), (0, 1.5, (50, 34), (50, 40), (53, 46)))
    p.form(brush([(47, 31.6), (52, 30), (59, 33)], 2, 4, 1.4), B[:4], cast=1)
    p.put(fill([(51, 34), (54, 33.6), (55, 35), (52, 35.4)]), B[4], d)
    p.form(oval(65, 24, 2.2, 3), S[1:], cast=1)
    at = tricorn(p, 58, 15, 1.04)
    s = p.stamp(53, 5, '.aaaa.\naaaaaa\nakaaka\naaaaab\n.akab.', {'a': 'efe6d6', 'k': INK, 'b': 'b3a59f'})
    # the gull
    w = p.form(fill([(74, 33), (73, 26), (76, 20), (80, 16), (85, 17), (86, 22), (91, 27), (99, 31, 1), (90, 34), (81, 36)]), ['fffaf0', 'e3dbe0', 'b9aebd', '877b98'], cast=2)
    q = p.form(fill([(81, 24), (88, 26), (100, 32, 1), (90, 33), (82, 31)]), ['a6a5b2', '7f7d98', '5a5678', '3b3656'], cast=1)
    p.form(fill([(84, 18), (92, 19.4), (92, 22, 1), (85, 21.6)]), ['f6c865', 'd9953f', '9c5f3c'], cast=1)
    p.put({(83, 19), (84, 19)}, INK)
    for x in (78, 83):
        p.line([(x, 36), (x, 38)], 'd9953f')
    return p


def helm(p, x, y, I, k=1., up=0.):
    """Closed, seen three quarters from the left; its visor lifted by `up`."""
    at = lambda *q: [(x + a * k, y + b * k, *c) for a, b, *c in q]
    cuts = (.9, .66, .28, -.1)
    p.form(fill(at((-6, 8), (3, 8), (11, 4), (12, 11), (6, 15), (-5, 14.6))), I[1:] + [INK], (.7, .4, 0, -.3), cast=2)
    d = p.form(fill(at((-10, 2, 1), (-10.4, -5), (-6, -11), (1, -13), (8, -10), (12, -2), (12.6, 9, 1), (6, 12), (2, 6))), I, cuts, cast=3)
    p.folds(d, I, (3, 1.5, *at((0, -13), (4, -5), (5, 8))), (0, 1.3, *at((-2, -12.6), (2, -5), (3, 7))))
    v = fill(at((-12.6, -3 - up, 1), (-3, -5 - up), (5, -2.4 - up, 1), (5.4, 5 - up, 1), (0, 10 - up), (-8, 9 - up, 1), (-12.4, 4 - up)))
    if up:
        p.put(fill(at((-11, 2), (4, 2), (4, 10), (-3, 13), (-9, 11))), INK)
    v = p.form(v, I, cuts, cast=2)
    p.put(brush(at((-12.6, -.6 - up), (-4, -1.6 - up), (4, .4 - up)), 2.4 * k, 2.8 * k, 2 * k), INK, v)
    for a in (-8, -5, -2):
        p.put({(round(x + a * k), round(y + (4 - up) * k)), (round(x + a * k), round(y + (5.4 - up) * k))}, INK)
    p.put({(round(x + 5 * k), round(y - 1 * k)), (round(x + 6 * k), round(y - 1 * k))}, I[0])
    return at


PALE = ['f8f2f6', 'd9cfe0', 'b3a5c0', '87789c', '5d5077', '40365a']


def turncoat():
    """He wore it the other way out last week: look at the pockets. His visor is up a finger, the better to be heard."""
    p, I, B = Beast(), R('stone')[1:], R('umber')
    D = I[1:] + ['2e2a4a']
    # the sword, held back
    m = p.form(poly((90, 56), (94.6, 57), (107, 17), (105.6, 12), (101.6, 16)), R('stone')[:5], (.92, .7, .3, -.1), puff=.5, cast=0)
    p.line([(92.6, 55), (104, 16)], R('stone')[4], m)
    p.put(m - shift(m, 1, 0), R('stone')[0])
    leg(p, (56, 66), (40, 76), (38, 96), CLOTH[1:] + ['211a30'], R('boot')[1:], .96)
    leg(p, (66, 66), (78, 78), (86, 96), CLOTH, R('boot'), 1.)
    # the coat
    c = p.form(fill([(46, 42), (54, 35), (66, 35), (76, 43), (76, 56), (80, 70), (86, 82, 1), (74, 78), (66, 84, 1), (57, 77), (45, 83, 1), (46, 68), (48, 56)]), PALE, rough=.06, cast=3, fall=.25)
    p.folds(c, PALE, (4, 1.8, (70, 48), (71, 62), (78, 77)), (4, 1.7, (60, 60), (61, 70), (64, 80)), (3, 1.7, (52, 58), (51, 68), (49, 79)), (0, 1.7, (56, 62), (56, 70), (54, 77)), (0, 1.6, (66, 60), (67, 69), (71, 77)))
    for a in ([(57, 36), (58, 50), (57, 76)], [(70, 37), (67, 48), (68, 60), (74, 78)], [(47, 57), (60, 60), (76, 56)]):  # seams that ought to be inside
        p.put(brush(a, 1.6, 1.8, 1.6), 'a94343', c)
        for x, y in curve(a, False, 6)[::2]:
            p.put({(round(x) + 1, round(y)), (round(x) - 1, round(y))}, 'cf6a50', c)
    for x, y, k in ((49, 64, 1), (68, 63, 1.1)):  # and pockets
        q = p.form(fill([(x - 1, y, 1), (x + 8 * k, y, 1), (x + 9 * k, y + 8), (x + 4, y + 13), (x - 1, y + 9)]), ['f0dcc0', 'cfae90', 'a07f7a', '6e5568'], cast=2)
        p.line([(x, y + 1), (x + 8, y + 1)], 'a94343', q)
    p.form(brush([(47, 58), (60, 62), (77, 57)], 3.6, 4, 3.6), R('boot'), cast=1)
    p.form(box(56, 58, 6, 6), R('gilt'), cast=1)
    p.put(box(58, 60, 2, 2), INK)
    # the shield
    s = p.form(oval(31, 53, 17, 18.6), B, rough=.14, flow=88, grit=(12, 2), cast=5)
    for x in (21, 28, 35, 42):
        p.folds(s, B, (4, 1.4, (x, 34), (x + .5, 53), (x, 72)))
    w = s - oval(31, 53, 14.8, 16.4)
    p.put(w, I[1])
    p.put(w & (s - shift(s, 1, 1)), I[0])
    p.put(w - (w & shift(s, -1, -1)), I[3])
    p.form(oval(30, 53, 5.6, 6), I, cast=2)
    for i in range(8):
        a = math.radians(i * 45 + 20)
        p.put({(round(31 + 15.6 * math.cos(a)), round(53 + 17.2 * math.sin(a)))}, I[4] if i % 2 else 'fffaf0')
    for a in ([(37, 41), (41, 45), (40, 50)], [(22, 62), (25, 66), (24, 69)]):
        p.folds(s, B, (len(B) - 1, 1.6, *a), (0, 1, *[(x - 1, y) for x, y in a]))
    # the arm with the sword
    sleeve(p, PALE, (71, 43, 7.6), (84, 50, 6.2), (89, 58, 5), folds=[(4, 1.7, (74, 50), (82, 57), (88, 63)), (0, 1.6, (72, 38), (82, 43), (90, 52))])
    q = p.form(brush([(84, 60), (89, 58), (94, 57)], 4.6, 5, 4.6), I, cast=1)
    p.form(brush([(84, 58), (91, 57), (98, 60)], 2.6, 3, 2.6), R('gilt'), cast=1)
    p.form(oval(88.6, 70, 2.4, 2.4), R('gilt'), cast=1)
    fist(p, 90, 64, I, .84, 20)
    for i in (1, 0):
        plate(p, fill([(62, 38 + i * 4), (69, 34 + i * 4), (77, 38 + i * 4), (80, 47 + i * 4, 1), (71, 46 + i * 4), (63, 45 + i * 4)]), I)
    helm(p, 57, 24, I, .98, 1.4)
    return p


def turncoat_bowman():
    """He gives the orders from behind, where the view is better."""
    p, I, C, W = Beast(), R('stone')[1:], SEA, R('timber')
    M = ['8b8ca6', '6c6c8a', '4b4a6b', '35324f', '241f38']
    # the quiver
    for x, y, c in ((86, 13, 'cf6a50'), (92, 9, 'efe2c0'), (97, 14, 'a94343')):
        p.form(brush([(x + 1, y + 14), (x, y)], 1.8, 1.8, 1.8), W[1:], cast=0)
        p.form(poly((x - 3, y - 1), (x, y - 5), (x + 3, y - 1), (x + 3.4, y + 7), (x + .6, y + 9), (x - 2.4, y + 7)), [mix(c, 'fffaf0', .4), c, mix(c, INK, .35)], cast=1)
        p.line([(x, y - 3), (x + 1, y + 8)], mix(c, INK, .5))
    p.form(tube((92, 27, 6), (91, 50, 5.4), (89, 70, 4.8)), R('boot'), rough=.08, flow=85, cast=2)
    p.form(brush([(85, 27), (92, 29), (99, 27)], 3, 3.4, 3), R('boot')[1:], cast=1)
    leg(p, (58, 64), (49, 78), (48, 96), CLOTH[1:] + ['211a30'], R('boot')[1:], .94)
    leg(p, (68, 64), (71, 79), (76, 96), CLOTH, R('boot'), .98)
    # the bow, bent
    b = p.form(brush([(30, 10), (24, 15), (17, 28), (15, 46)], 2, 3.4, 4) | brush([(15, 46), (17, 64), (24, 78), (30, 84)], 4, 3.4, 2), W, rough=.14, flow=88, cast=1)
    for y in (43, 46, 49):
        p.put({(x, y) for x in range(12, 20)} & b, 'a94343')
    for a in ((30, 10), (30, 84)):
        p.fine.update({z: '7d6f86' for z in stroke([a, (62, 46)])})
    # mail, and a coat over it
    m = p.form(fill([(50, 42), (58, 35), (70, 35), (78, 43), (77, 56), (80, 74), (72, 78), (52, 78), (50, 64)]), M, cast=2, fall=.2)
    p.put({q for q in m if (q[0] + q[1] // 2 * 3) % 4 == 0 and q[1] % 2}, M[3])
    p.put({q for q in m if (q[0] + q[1] // 2 * 3) % 4 == 1 and q[1] % 2 and q[0] < 66}, M[0])
    c = p.form(fill([(54, 39), (60, 35, 1), (68, 35, 1), (74, 42), (72, 56), (75, 70), (73, 74, 1), (64, 71), (54, 74, 1), (55, 58)]), SEA, rough=.06, cast=2, fall=.2)
    p.folds(c, SEA, (4, 1.7, (68, 42), (67, 56), (70, 72)), (4, 1.5, (60, 58), (60, 65), (59, 72)), (0, 1.6, (57, 42), (59, 52), (57, 60)))
    p.form(brush([(52, 57), (63, 60), (77, 57)], 3.8, 4.2, 3.8), R('boot'), cast=1)
    p.form(box(59, 57, 6, 6), R('gilt'), cast=1)
    p.put(box(61, 59, 2, 2), INK)
    p.form(brush([(58, 37), (66, 46), (76, 56)], 3, 3.2, 3), R('boot'), cast=1)  # the quiver's strap
    # the arm that holds the bow
    a = p.form(tube((54, 45, 6), (38, 47, 4.8), (22, 46, 3.8)), M, cast=3)
    p.put({q for q in a if (q[0] + q[1] // 2 * 3) % 4 == 0 and q[1] % 2}, M[3])
    p.form(tube((34, 47, 5), (23, 46, 4.2)), R('boot'), cast=1)
    for x in (26, 30):
        p.line([(x, 42), (x, 51)], R('boot')[4])
    fist(p, 17, 46, I, .8, 96)
    # the arrow
    p.form(box(6, 42, 62, 2), W[1:], cast=1)
    p.form(poly((0, 43), (8, 39), (8, 47)), R('stone')[:5], cast=0)
    # the arm that draws it
    a = p.form(tube((73, 43, 7), (91, 40, 5.4), (82, 45, 4.4), (70, 45, 3.8)), M, cast=3)
    p.put({q for q in a if (q[0] + q[1] // 2 * 3) % 4 == 0 and q[1] % 2}, M[3])
    p.form(oval(92, 40, 4.6, 4.8), I, cast=1)
    fist(p, 66, 44.6, I, .8, 100)
    for i in (1, 0):
        plate(p, fill([(64, 37 + i * 4), (71, 33 + i * 4), (79, 37 + i * 4), (82, 45 + i * 4, 1), (73, 45 + i * 4), (65, 43 + i * 4)]), I)
    # his crest, his helm
    T = ['e07a5c', 'b84a44', '862f40', '571f3a']
    k = p.form(fill([(50, 11), (55, 5), (65, 4), (75, 9), (81, 19), (82, 31), (77, 35, 1), (76, 27), (71, 33, 1), (70, 22), (62, 15)]), T, rough=.3, flow=40, grit=(9, 2), cast=1)
    p.folds(k, T, (3, 1.6, (57, 10), (68, 14), (76, 27)), (0, 1.5, (56, 8), (67, 9), (76, 20)))
    helm(p, 58, 24, I, .98)
    return p


def cutthroat():
    """The purse was yours. The knife is so clean that you have not noticed."""
    p, H, G = Beast(), ['d2705a', 'ab4644', '7e3040', '54203a', '371832'], R('gilt')
    N = ['7d7f9a', '5a5b7c', '43425f', '302e48', '211f36', '171428']
    D = N[1:] + ['100e20']
    K = ['b0785c', '8a5650', '633c48', '452a3c']
    I = R('stone')
    # the far leg, a long step ahead
    leg(p, (74, 66), (46, 68), (40, 96), D[:5], R('boot')[1:], .94)
    # the cape
    c = p.form(fill([(54, 42), (66, 38), (78, 44), (88, 54), (100, 60), (111, 60), (104, 66), (109, 74, 1), (97, 74), (94, 82, 1), (84, 74), (72, 66), (58, 58)]), H, rough=.1, flow=30, cast=2, fall=.2)
    p.folds(c, H, (4, 2, (70, 46), (84, 58), (100, 70)), (4, 1.7, (66, 50), (78, 62), (92, 76)), (0, 1.8, (72, 42), (86, 54), (102, 62)))
    # the near leg, on its toes
    l = p.form(tube((78, 68, 9), (74, 82, 7)) | tube((75, 82, 6.2), (92, 86, 4.8)), N, rough=.06, cast=3)
    p.folds(l, N, (4, 1.8, (80, 74), (80, 82), (74, 88)), (0, 1.7, (72, 68), (68, 76), (69, 84)), (4, 1.5, (84, 80), (86, 84), (83, 90)))
    q = p.form(fill([(88, 79), (97, 80), (103, 86), (104, 93), (100, 97, 1), (94, 96, 1), (95, 91), (88, 90)]), R('boot'), cast=2)
    p.put({z for z in q if z[1] > 94}, INK)
    # his body, bent over it
    b = p.form(tube((79, 65, 10), (68, 55, 11), (57, 49, 10)), N, rough=.06, cast=3, fall=.2)
    p.folds(b, N, (4, 1.8, (64, 58), (72, 64), (78, 72)), (4, 1.6, (58, 56), (66, 64), (70, 72)), (0, 1.7, (64, 46), (73, 52), (82, 60)))
    p.form(brush([(70, 74), (80, 68), (86, 56)], 4, 4.4, 4), R('boot'), cast=1)
    p.form(box(74, 68, 6, 6), G, cast=1)
    p.put(box(76, 70, 2, 2), INK)
    for x, y in ((62, 62), (66, 66)):  # knives he is not using
        p.form(poly((x, y - 4), (x + 3, y - 3), (x + 2, y + 5), (x - 1, y + 4)), R('boot')[1:], cast=1)
        p.put({(x + 1, y - 5), (x + 2, y - 5)}, I[1])
    # the purse
    st = brush([(23, 46), (21, 52), (22, 57)], 1.8, 1.8, 1.8)
    u = p.form(fill([(17, 58), (21, 56), (27, 56), (31, 59), (36, 68), (35, 77), (28, 81), (18, 81), (11, 76), (12, 67)]), ['7f93c4', '53669e', '38467c', '27305a', '1c1f40'], rough=.06, cast=1)
    p.folds(u, ['7f93c4', '53669e', '38467c', '27305a', '1c1f40'], (4, 1.6, (22, 59), (18, 66), (16, 74)), (4, 1.6, (26, 59), (27, 68), (27, 78)), (0, 1.5, (20, 60), (15, 67), (14, 73)))
    p.form(fill([(18, 57), (16, 51, 1), (21, 54), (24, 50, 1), (27, 54), (32, 51, 1), (30, 58)]), ['7f93c4', '53669e', '38467c', '27305a', '1c1f40'], cast=1)
    p.form(brush([(17, 57.6), (24, 59.4), (31, 57.6)], 2.4, 2.6, 2.4), G, cast=1)
    for a in ([(17, 58), (11, 60), (9, 66)], [(17, 58), (12, 63), (13, 69)]):  # its strings, cut
        p.form(brush(a, 1.8, 1.8, 1.8), G[1:], cast=1)
    m = p.part(poly((17, 65), (30, 66), (29, 75), (16, 74)), 'ecdcb4', '1c1f40')  # the post's mark
    p.line([(17, 65), (22.6, 71), (30, 66)], 'a18a84', m)
    p.put(box(22, 70, 2, 2), 'a94343', m)
    # the hand that has it
    a = p.form(tube((56, 52, 6.6), (44, 58, 5), (32, 51, 3.8)), D[:5], rough=.06, cast=3)
    p.folds(a, N, (5, 1.6, (54, 58), (46, 63), (36, 57)))
    p.form(tube((41, 57, 5), (34, 52.6, 4.4)), R('boot'), cast=1)
    fist(p, 28, 50, K, .84, 60)
    # the head
    q = p.form(fill([(62, 46), (57, 52), (46, 54), (37, 49), (36, 44), (46, 44)]), H, cast=2)
    h = p.form(fill([(34, 38), (33, 28), (39, 19), (49, 16), (59, 20), (68, 27, 1), (64, 33), (62, 43), (54, 49), (44, 50), (37, 46)]), H, rough=.06, cast=3)
    p.folds(h, H, (4, 1.9, (50, 18), (57, 27), (55, 42)), (3, 1.7, (56, 21), (62, 28), (59, 42)), (0, 1.8, (38, 23), (46, 18), (54, 20)))
    d = p.put(fill([(33, 38), (34, 29), (40, 24), (48, 26), (51, 35), (48, 44), (41, 47), (35, 44)]), '171026')
    p.put(near(d) & h, H[4])
    f = p.put(fill([(35, 33), (42, 32), (48, 34), (46, 38), (38, 38), (35, 37)]), K[2], d)
    p.put(f - shift(f, 0, 1), K[3])
    for x, y in ((36, 35), (42, 35)):
        p.put({(x, y), (x + 1, y), (x + 2, y)}, 'f0e6d0')
        p.put({(x + 1, y)}, INK)
        p.put({(x - 1, y - 1), (x, y - 1), (x + 1, y - 1), (x + 2, y - 1), (x + 3, y - 1 + (x > 40))}, '171026')
    p.put(fill([(35, 38), (47, 38.6), (46, 44), (41, 47), (36, 44)]), H[2], d)
    p.folds(d, H, (3, 1.4, (36, 41), (41, 42), (46, 40)), (1, 1.3, (36, 39), (41, 39.6), (46, 39)))
    # the knife, along his arm
    kn = p.form(fill([(78, 58, 1), (92, 45), (105, 34, 1), (98, 49), (84, 63, 1)]), I[:5], (.9, .6, .2, -.2), puff=.5, cast=2)
    p.put({z for z in kn if (z[0], z[1] - 1) not in kn}, I[0])
    a = p.form(tube((64, 48, 7.4), (74, 58, 6), (78, 62, 5)), N, rough=.06, cast=3)
    p.folds(a, N, (4, 1.7, (64, 56), (71, 63), (77, 67)), (0, 1.6, (67, 42), (76, 50), (81, 57)))
    p.form(brush([(75, 66), (79, 62), (84, 58)], 4, 4.4, 4), R('boot'), cast=1)
    p.form(brush([(78, 56), (83, 60), (88, 65)], 2.4, 2.8, 2.4), G, cast=1)
    fist(p, 79, 66, K, .82, -40)
    return p


CAST = {'pirate': pirate, 'pirate_gunner': pirate_gunner, 'pirate_captain': pirate_captain, 'turncoat': turncoat, 'turncoat_bowman': turncoat_bowman, 'cutthroat': cutthroat}
