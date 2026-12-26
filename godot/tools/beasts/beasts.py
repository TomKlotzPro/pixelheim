"""The beasts of the bestiary: slime, king_slime, wolf, crab, frost_wolf, yeti, frost_mammoth, frost_drake. A function a
beast, each the one the world shows, seen close; draw.py draws them."""
from hand import *

THROUGH = (.5, .5, .45)  # the light in a jelly: it goes in at the upper left and gathers low on the other side


def jelly(p, m, tones, lift=0., rough=.12):
    p.form(m, tones, rough=rough, grit=(9, 3), light=THROUGH, lift=lift, cast=0)
    p.put(m - shift(m, 3, 2), tones[4])
    p.put(m - shift(m, 2, 1), tones[2])
    p.put(m - shift(m, -2, 0), tones[2])


def bubble(p, x, y, r, tones):
    b = oval(x + .5, y + .5, r, r)
    p.put(near(b) & set(p.px), tones[4])
    p.put(b, tones[3])
    p.put({(x - int(r) + 1, y - int(r) + 1)}, tones[0])


def slime():
    """Heavy, clear, and full of other people's things: as it parts in two, so does the letter in it."""
    p, g = Beast(), R('gel')
    big = fill([(5, 91), (4, 80), (8, 66), (17, 52), (30, 44), (43, 43), (54, 48), (62, 58), (66, 69), (70, 80), (78, 87.4), (86, 87), (90, 95), (52, 95), (30, 94.6), (10, 95)])
    small = fill([(82, 90), (84, 80), (89, 71.6), (97, 68), (104, 72), (108, 81), (109, 90), (105, 95), (94, 94.6), (86, 95)])
    strand = tube((62, 62, 5), (70, 73, 1.8), (78, 76, 1.2), (86, 75, 2.4))
    foot = set().union(*(oval(x, 94, r, 2.2) for x, r in ((10, 7), (27, 8), (45, 7), (62, 9), (91, 7), (104, 6))))
    m = {q for q in big | small | strand | foot if q[1] < 96}
    jelly(p, m, g)
    wet = lambda c, k: mix(c, g[3], k)
    # the letter, its seal whole, torn where the jelly parts
    at = lambda *q: turn(q, -14, (35, 70))
    e = poly(*at((-16, -10), (15, -10), (13, -5), (16, -1), (12, 4), (14, 10), (-16, 10)))
    p.put(near(e), g[4], m)
    p.put(e, wet('f0e0bd', .16))
    p.put(e - shift(e, 1, 1), wet('fff9e4', .06))
    p.put(e - shift(e, -1, -2), wet('d2bb9b', .3))
    p.line(at((-15, -9), (-1, 2), (13, -8)), wet('a18a84', .3), e)
    p.line(at((-15, 9), (-4, 0)), wet('d2bb9b', .4), e)
    s = p.put(oval(*at((-1, 2))[0], 3, 2.8), 'a94343', e)
    p.put(s - shift(s, 1, 1), 'cf5f44')
    p.put(s - shift(s, -1, -1), '7a2f43')
    t = p.put(poly(*turn([(-4, -5), (5, -5), (6, 6), (-3, 5), (-5, 1), (-2, -1)], 18, (97, 82))), wet('f0e0bd', .22), m)
    p.put(near(t) & small, g[4])
    p.put(t - shift(t, -1, -1), wet('d2bb9b', .35))
    # a bone, a coin
    b = p.put(tube((46, 88, 1.6), (62, 83, 1.4)) | oval(45, 86.6, 2, 1.8) | oval(46, 90, 2, 1.8) | oval(62.6, 81, 2, 1.8) | oval(64, 84.4, 2, 1.8), wet('d2bb9b', .34), m)
    p.put(b - shift(b, 1, 1), wet('fff9e4', .2))
    p.put(b - shift(b, -1, -1), g[4])
    c = p.put(oval(16, 85.6, 4.2, 3.8), wet('cf963c', .2), m)
    p.put(near(c) & m, g[4])
    p.put(c - shift(c, 1, 1), wet('fff0a6', .1))
    p.put(oval(16, 85.6, 2.2, 2), wet('95603a', .2))
    for x, y, r in ((57, 74, 2.4), (62, 66, 1.4), (23, 88, 1.4), (53, 57, 1.4), (101, 76, 1.4), (12, 74, 1.4)):
        bubble(p, x, y, r, g)
    p.put(brush([(13, 67), (18, 57), (27, 50)], 1.2, 4.4, 2), g[0], m)
    p.put(brush([(32, 47.6), (37, 46.6)], 2, 2.6, 1.4), g[0], m)
    p.put(brush([(88, 79), (91, 74), (96, 71.6)], 1, 2.8, 1.2), g[0], m)
    p.put({(x, 94) for x in range(8, 106) if (x // 5) % 3}, g[1], m)
    return p


def eye(p, x, y, rows, c, glint='fff0b0'):
    p.stamp(x, y, rows, {'k': INK, 'o': c, 'h': glint, 'd': mix(c, INK, .5)})


def wolf():
    """On the hunt: low, one foot held back from the ground. The blue on its tooth is a postman's."""
    p, C = Beast(), R('pelt')
    D, S = C[1:], C[2:] + C[-1:]
    tail = tube((92, 54, 4.6), (99, 63, 6), (104, 77, 6.6), (103, 89, 3.8), (99, 97, 1)) | tufts([(94, 50), (103, 60), (109, 78)], 6, 6, 5, 50, 1) | tufts([(99, 96), (97, 82), (93, 69)], 5, 5, 5, -60, 2)
    p.form(tail, D, rough=.22, flow=65, grit=(9, 2))
    p.folds(tail, D, (0, 2, (100, 74), (102, 84), (100, 94)), (4, 1.6, (96, 62), (100, 72), (100, 82)))
    far = tube((80, 62, 9), (72, 75, 6), (78, 89, 3.4), (73, 100, 3.2)) | oval(70, 101, 5.4, 2.8)
    p.form(far, S, rough=.15, flow=70)
    arm = tube((36, 62, 7.4), (27, 76, 4.8), (19, 83, 3.3), (15.6, 91, 3.2)) | oval(14, 93, 4.2, 3)
    p.form(arm, S, rough=.15, flow=60)
    p.put({(11, 95), (13, 95), (16, 95)}, INK)
    body = tube((42, 58, 14), (54, 56, 16), (66, 55, 13.6), (79, 55, 12), (88, 57, 11)) | tufts([(76, 65), (62, 69), (50, 72)], 6, 6, 6, -50, 4)
    p.form(body, D, rough=.24, flow=12, grit=(10, 2.2), fall=.3)
    leg = fill([(73, 49), (84, 45), (95, 50), (98, 62), (93, 72), (84, 77), (75, 73), (70, 61)]) | tube((84, 72, 7), (90, 87, 3.9), (84, 99, 3.5)) | oval(80.6, 101, 6.2, 3) | tufts([(93, 88), (92, 78)], 2, 4, 3, 30, 3)
    p.form(leg, D, rough=.2, flow=58, grit=(9, 2.2), fall=.2)
    p.folds(leg, D, (3, 2, (76, 56), (80, 66), (88, 72)), (3, 1.4, (88, 52), (93, 60), (90, 70)), (0, 1.6, (77, 54), (84, 50), (89, 52)), (3, 1.4, (86, 78), (88, 88), (84, 98)), (0, 1.4, (81, 74), (86, 84), (87, 91)))
    # the shoulders, and the hair up on them
    mane = tube((56, 48, 13), (45, 51, 14), (34, 53, 13)) | tufts([(32, 42), (42, 35.6), (54, 35), (68, 41)], 9, 10, 6, 50, 5) | tufts([(66, 42), (68, 50), (65, 58)], 3, 9, 9, 62, 8) | tufts([(56, 66), (46, 69), (34, 68), (26, 64)], 7, 7, 6, -30, 6)
    p.form(mane, D, rough=.3, flow=40, grit=(10, 2.4), cast=3, line=C[5])
    p.folds(mane, D, (4, 2, (40, 40), (50, 42), (62, 50)), (4, 1.8, (42, 48), (52, 52), (61, 60)), (0, 1.8, (42, 38), (52, 39), (62, 45)), (0, 1.6, (40, 45), (48, 47), (57, 54)), (3, 1.8, (38, 54), (45, 62), (48, 70)), (1, 1.6, (34, 58), (38, 64), (39, 70)))
    fore = fill([(41, 55), (49, 54), (54, 61), (52, 70), (47, 76), (41, 73), (37, 64)]) | tube((45, 73, 6), (44, 88, 3.9), (42, 100, 3.6)) | oval(38.6, 101, 6.2, 3)
    p.form(fore, D, rough=.2, flow=78, grit=(9, 2), soft=True)
    p.folds(fore, D, (3, 1.6, (46, 64), (47, 78), (45, 94)), (0, 1.4, (40, 64), (42, 78), (41, 92)))
    for x in (34, 37, 40, 76, 79, 82, 66, 69):
        p.put({(x, 103), (x, 102)}, INK)
        p.put({(x - 1, 101), (x - 2, 101)}, D[1])
    # the head
    p.form(fill([(20, 44), (17.6, 31, 1), (24, 36), (28, 43)]), S, soft=False)
    ruff = fill([(28, 44), (38, 42), (44, 50), (43, 62), (34, 71), (24, 70), (18, 64), (22, 54)]) | tufts([(40, 42), (45, 52), (43, 64), (34, 72), (22, 70)], 7, 8, 9, 34, 7)
    p.form(ruff, C[:5], rough=.24, flow=50, grit=(8, 2.4), line=C[4], lift=-.16)
    p.folds(ruff, C, (3, 1.8, (30, 50), (37, 56), (39, 66)), (3, 1.6, (27, 58), (31, 64), (32, 72)))
    jaw = p.form(fill([(6, 60), (14, 61.4), (22, 62), (28, 60), (27, 66), (20, 67), (12, 65.4), (7, 63.4)]), C[1:], cast=1)
    head = fill([(37, 45), (31, 40), (25, 39.6), (20, 42.4), (16, 47), (10, 50.2), (5, 51.6), (2.4, 54.6), (3.6, 58.6), (9, 60.6), (16, 61.4), (23, 63), (30, 60), (36, 54)])
    p.form(head, C[:5], rough=.14, flow=20, grit=(8, 2), lift=-.1, cast=1)
    p.put(fill([(20, 42), (26, 40), (33, 43), (36, 48), (30, 47), (24, 45), (18, 47)]), C[3], head)
    p.folds(head, C, (2, 1.6, (24, 42), (29, 43), (34, 47)), (0, 2.4, (6, 57), (12, 57.6), (20, 58.6)), (1, 1.6, (22, 50), (28, 52), (33, 50)), (3, 1.5, (9, 53), (14, 51.6), (18, 49)))
    p.put(fill([(17, 49), (21, 46), (26, 47), (27, 50), (22, 52)]), C[4], head)
    eye(p, 18, 46, 'kkkkk..\n.khookk\n..kkkk.', 'f5cd4e')
    p.line([(17, 46), (21, 44.6), (26, 46)], INK, head)
    p.put(fill([(3, 52.6), (5.4, 51.4), (8, 52.4), (7, 55), (4.4, 55.6), (3, 54.6)]), INK)
    p.put({(4, 52), (5, 52)}, C[2])
    p.line([(4, 58.6), (10, 60.4), (17, 61), (23, 62.4), (26, 60)], INK, head | jaw)
    for x in (8, 12, 18):
        p.put({(x, 61), (x, 62), (x + 1, 61)}, 'fff9e4')
    ear = p.form(fill([(26, 44), (26.4, 27, 1), (32.4, 34), (36.6, 45)]), D, soft=False, rough=.12)
    p.put(fill([(28.6, 43), (28, 32, 1), (32.4, 37), (33.6, 43)]), '6e3a44', ear)
    p.put(fill([(28.6, 43), (28.4, 35, 1), (30.6, 38), (31, 43)]), 'a4553f', ear)
    rag = p.part(fill([(8, 61, 1), (15, 61.6, 1), (16, 68), (14.4, 75, 1), (12.6, 71, 1), (11, 77, 1), (8.4, 70), (6.6, 72, 1), (7, 65)]), '3a57a0', INK)
    p.put(rag - shift(rag, 2, 1), '558dcc')
    p.put(rag - shift(rag, -2, 0), '27306a')
    p.put({(11, 66), (12, 66), (11, 67)}, 'f0c655')
    return p


CAST = {'slime': slime, 'wolf': wolf}
