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


CAST = {'golem': golem}
