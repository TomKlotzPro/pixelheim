"""Pixelheim from the hill, at each of its five ages: ashes, hamlet, village, town, city. The same view, the same cat, and
beside it a sprout that grows with the place. `python halls.py [0 1 2 3 4]` paints hall_N into art/."""
import os, sys
from ink import *
from town import *
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../assets/ui/book/ledger'); K = '24141f'
SKIES = [['6d6484', '7d7290', '948499', 'b09a9c', 'd4b89c', 'f2dca8'], ['a4c4d0', 'b8d2d0', 'd0dfc8', 'e8e8c0', 'f8ecbc', 'fff4cc'], ['7fb8d4', '98c8d8', 'b4d8da', 'd2e6d6', 'ecf0d2', 'fbf6d8'],
         ['8a9cc8', 'aaa6c8', 'd0b0bc', 'efc0a0', 'fbd694', 'ffedb0'], ['262a5e', '383874', '54488a', '7c5a98', 'b0709a', 'e49890']]
GRADE = [((.80, .74, .84), 8, .42), ((1, 1, .96), 0, .92), ((1, 1.01, .98), 0, 1.06), ((1.05, .94, .80), 2, 1.04), ((.62, .55, .88), 8, 1.12)]
THATCH, RED, SLATE, MOSS, PLUM = ['ffe6a4', 'e6b866', 'b8854a', '80583c'], ['f7a37c', 'd2664e', '9c4046', '6a2c3e'], ['c0cce0', '8c9abc', '646e96', '444a70'], ['cfd884', '98ae5c', '66824a', '445a42'], ['d6a4cc', 'a06a9c', '74487c', '4c305c']
CREAM, STONE = ['fff4d8', 'f2d8ac', 'cfa98a', '9a7664', '6e5050'], ['dedad6', 'b8b2b6', '8c8694', '645e72', '484258']
BEAM = '7f4f3a'

def ruin(p, x, foot, w, h, peak, seed):
    """What the fire left of a house, each its own way: a hearth, a wall with a window in it, two posts and a beam."""
    C, ST = ['8a7c88', '5c4e5e', '3c3042', '281e30'], ['c0b4b6', '948896', '6c6072', '4a4056']; k = seed % 4; side = seed % 2; X = lambda a: x + w - a if side else x + a
    def beam(*pts, w0=2.4, w1=1.8): b = brush(pts, w0, (w0 + w1) / 2, w1); p.flat(b, C[2], K); p.put(rim(b, -1, 0) | rim(b, 0, -1), C[1]); p.put({q for q in rim(b, 0, -1) if q[0] % 3}, C[0])
    m = fill([(x - 2, foot + 1), (x + 3, foot - 3), (x + w * .4, foot - 2), (x + w * .7, foot - 4), (x + w + 2, foot + 1), (x + w * .5, foot + 2)]); p.ink(m, C, K, 2)
    if k in (0, 3):   # the hearth outlived the house
        a = round(X(w * .72)) - 3; c = fill([(a, foot, 1), (a, foot - h * .6, 1), (a + 1, foot - h - peak * .7, 1), (a + 3, foot - h - peak * .5, 1), (a + 6, foot - h - peak * .8, 1), (a + 6, foot, 1)]); p.ink(c, ST, K, 2); p.put({q for q in c if (q[1] - foot) % 3 == 0 or (q[0] - a + (foot - q[1]) // 3 % 2 * 2) % 4 == 0}, ST[2]); o = box(a + 1, foot - 5, a + 5, foot); p.put(o, K); beam((X(1), foot), (X(w * .5), foot - h * .7))
    if k in (1, 3):   # a wall, its window still in it
        c = fill([(X(0), foot, 1), (X(0), foot - h - 2, 1), (X(w * .2), foot - h, 1), (X(w * .34), foot - h * .7, 1), (X(w * .5), foot - h * .8, 1), (X(w * .62), foot - h * .3, 1), (X(w * .66), foot, 1)]); p.ink(c, ST, K, 2); p.put({q for q in c if (q[1] - foot) % 4 == 0}, ST[2]); o = box(round(X(w * .24)) - 1, foot - round(h * .7), round(X(w * .24)) + 2, foot - round(h * .25)); p.put(o, 'c9b6b0'); p.put(near(o) & c, C[2])
    if k in (1, 2): beam((X(w * .7), foot), (X(w * .86), foot - h * 1.2)); beam((X(w * .95), foot), (X(w * .6), foot - h * .9), w0=2)
    if k == 2: beam((X(2), foot), (X(w * .3), foot - h - peak * .6)); beam((X(w * .56), foot), (X(w * .26), foot - h - peak * .7)); beam((X(w * .1), foot - h * .5), (X(w * .5), foot - h * .45), w0=1.8, w1=1.6)

def soul(p, x, y, coat, hair, skin='e8a878', K=K):
    p.rows(x, y - 8, ['.KKK.', 'KhhhK', 'KhssK', 'KcccK', 'KccdK', 'KccdK', '.KkK.'], {'K': K, 'h': hair, 's': skin, 'c': coat, 'd': mix(coat, '2a1a3a', .35), 'k': '4a3440'})

def tent(p, x, foot, w, tones):
    m = poly((x, foot), (x + w / 2, foot - w * .62), (x + w, foot)); p.ink(m, tones, K, 3); p.put(poly((x + w * .36, foot), (x + w / 2, foot - w * .44), (x + w * .62, foot)), '3a2836'); p.put(line((x + w // 2, foot - w * .62), (x + w // 2, foot - w * .62 - 2)), K)

def stall(p, x, foot, stripe):
    for a in (x + 1, x + 14): p.flat(box(a, foot - 9, a + 1, foot), BEAM, K)
    p.ink(box(x, foot - 5, x + 16, foot), ['e8b878', 'c08a58', '8f6040', '64402f'], K, 1); a = fill([(x - 1, foot - 9, 1), (x + 1, foot - 14, 1), (x + 15, foot - 14, 1), (x + 17, foot - 9, 1)]); p.put(near(a), K); p.put(a, 'fff4dc'); p.put({q for q in a if (q[0] - x) // 3 % 2 == 0}, stripe); p.put({(q[0], foot - 9) for q in a if q[1] == foot - 10}, mix(stripe, '3a1a2a', .3))
    for i, c in enumerate(('e8743c', '9cc45a', 'f2c84a', 'd8504a')): p.put(box(x + 2 + i * 3, foot - 7, x + 4 + i * 3, foot - 5), c)

def grade(p, m, mul, add, sat):
    for q in m:
        c = [int(p.px[q][i:i + 2], 16) for i in (0, 2, 4)]; g = sum(c) / 3; p.px[q] = ''.join('%02x' % max(0, min(255, round((g + (v - g) * sat) * k + add))) for v, k in zip(c, mul))

def view(age):
    p = Plate(); t = p.torn(50, 11); n = noise(15, 50); flat = lambda x, y: n(x * .4, y * 1.8); night, lit = age == 4, set()
    p.tone(t, SKIES[age], lambda x, y: y / 7.2 + flat(x, y) * 1.7 - .8 - (max(0, 1 - math.hypot(x - 40, (y - 30) * 1.4) / 60) * -1.2)); sky = dict(p.px)
    if age in (1, 2, 3):
        for c in ([(28, 14, 12, 4), (40, 11, 10, 6), (52, 15, 11, 4)], [(158, 12, 10, 4), (168, 9, 9, 5), (178, 13, 9, 4)][:3]): m = {q for a in c for q in oval(*a) if q[1] < c[0][1] + 4} & t; W = [['fffaf0', 'e4e6dc'], ['ffffff', 'dcebea'], ['fff0dc', 'f0b8a8']][age - 1]; p.put(m, W[0]); p.put(rim(m, 0, 1) | rim(shift(m, 0, -1) & m, 0, 1), W[1])
    if night:
        for q in ((16, 14), (34, 9), (52, 18), (76, 10), (100, 14), (150, 12), (168, 20), (180, 10), (62, 30), (22, 28)): p.put({q} & t, 'd8d0f0')
        m = oval(32, 20, 5, 5) - oval(34.4, 18.6, 4.6, 4.6); p.put(m, 'fff3c8')
    # the mountain it all began on, and the hills round the bowl
    M = ['e4d8e0', 'b9a9c4', '8f80a8', '6d608c', '524872']; mt = fill([(84, 50, 1), (98, 38), (108, 30, 1), (118, 18), (126, 12, 1), (131, 6, 1), (138, 12), (144, 20, 1), (154, 28), (164, 38, 1), (182, 50, 1)]) & t
    p.rock(mt, M, 12, 9, lambda x, y: 1.9 + (x - 130) / 24); p.put(fill([(122, 15, 1), (131, 5, 1), (140, 15, 1), (136, 21), (131, 17), (127, 22, 1), (124, 18)]) & mt, 'fffaf4'); p.put(fill([(132, 8, 1), (140, 15, 1), (136, 21), (133, 17)]) & mt, 'd6cce2'); p.put(rim(mt, -1, -1), 'f6ecec')
    G = ['e0e892', 'b4cf70', '88ad5a', '5f8650', '436650', '304a4a'] if age else ['c0b2b0', 'a09298', '80747f', '62586a', '484056', '342e44']
    for pts, k in (([(-2, 46, 1), (16, 38), (40, 40), (62, 47), (90, 44), (112, 48), (140, 43), (168, 40), (190, 44, 1), (190, 60, 1), (-2, 60, 1)], 2.6), ([(-2, 52, 1), (24, 47), (56, 50), (100, 49), (150, 50), (190, 48, 1), (190, 106, 1), (-2, 106, 1)], 1.2)):
        q = fill(pts) & t; p.tone(q, G, lambda x, y: k + (y - 50) / 30 + flat(x, y) * 1.3 - .6); p.put(rim(q, 0, -1), G[max(0, int(k) - 1)])
    if age:
        for i, x in enumerate(range(4, 188, 7)): r = 2.4 + rnd(i, 7) * 1.6; y = 47 + rnd(i, 8) * 2.6 - (2 if 90 < x < 130 else 0); m = oval(x, y, r * 1.2, r) & t; p.put(m, G[4]); p.put(rim(m, -1, -1), G[2])
    # the road through, the square, the river and its bridge
    R = ['fff0c4', 'f0d298', 'd4ad78', 'a98464'] if age else ['b0a4a4', '948890', '766c7a', '5a5064']
    road = brush([(60, 108), (74, 90), (90, 74), (96, 62), (106, 52), (118, 47)], 14, 9, 3) | brush([(96, 68), (128, 72), (150, 76), (190, 78)], 6, 6, 7) | oval(96, 67, 27, 9.5); road &= t; p.put(near(road) & t, G[3]); p.tone(road, R, lambda x, y: .9 + flat(x, y) * 1.6 - .3); p.put(rim(road, 0, -1), R[2])
    WT = ['d8f0ec', '9cd0d8', '64a4c0', '447ca4'] if age else ['a8a4b4', '7c7a94', '5c5a7a', '444262']; rv = (brush([(196, 54), (172, 60), (156, 72), (162, 88), (184, 108)], 6, 11, 15)) & t; p.put(near(rv) & t, G[4]); p.tone(rv, WT, lambda x, y: 1.4 + flat(x * 1.4, y * 1.3) * 2.2 - .9)
    if age: br = fill([(144, 72, 1), (152, 69), (166, 69), (174, 73, 1), (174, 80, 1), (166, 77), (152, 77), (144, 80, 1)]); p.ink(br, ['f0c890', 'c8955c', '946444', '644034'], K, 2); p.put({q for q in br if q[0] % 4 == 0}, '946444'); p.put(rim(br, 0, 1), '644034')
    else: p.flat(box(146, 70, 151, 79) | box(168, 71, 172, 79), '3c3042', K); p.put(rim(box(146, 70, 151, 79), -1, 0), '8a7c88')
    # every roof there is by then
    HOUSES = [  # x, foot, wide, high, peak, lean, wall, roof, from which age, its panes (x, y, w, h), its door
        (50, 54, 16, 8, 8, 3, CREAM, THATCH, 1, [(54, 48, 3, 3)], (60, 5, 6)), (113, 54, 17, 8, 8, 3, CREAM, RED, 1, [(117, 48, 3, 3)], (123, 5, 6)), (68, 52, 14, 8, 7, 3, CREAM, RED, 4, [(72, 46, 3, 3)], (76, 4, 6)), (157, 55, 16, 8, 8, 3, CREAM, THATCH, 2, [(161, 49, 3, 3)], (166, 5, 6)),
        (18, 58, 17, 9, 9, 3, CREAM, MOSS, 3, [(22, 51, 4, 4)], (28, 5, 7)), (132, 53, 15, 8, 7, 3, CREAM, RED, 4, [(136, 47, 3, 3)], (141, 4, 6)),
        (88, 56, 20, 12, 9, 3, STONE, SLATE, 1, [(91, 48, 3, 4), (102, 48, 3, 4)], (96, 5, 8)),
        (34, 70, 27, 15, 13, 5, CREAM, RED, 1, [(38, 59, 4, 5), (54, 59, 4, 5), (44, 49, 4, 4)], (46, 6, 9)), (135, 68, 21, 11, 10, 4, STONE, SLATE, 1, [], None),
        (158, 91, 36, 13, 11, 4, STONE, SLATE, 3, [(164, 82, 4, 5), (178, 82, 4, 5)], (171, 5, 9)), (119, 93, 24, 13, 12, 4, CREAM, PLUM, 1, [(123, 84, 4, 5)], (133, 6, 9)), (90, 95, 23, 13, 12, 4, CREAM, THATCH, 1, [(94, 86, 4, 5)], (103, 6, 9))]
    for i, (x, f, w, h, k, l, wall, rf, since, panes, dr) in enumerate(HOUSES):
        far = f < 62
        if age < since:
            if age == 0 and since == 1 or age == 0 and i in (3, 5): ruin(p, x, f, w, h, k, i)
            continue
        house(p, x, f, w, h, k, l, wall, rf, BEAM if wall is CREAM else wall[3], K, True, ('fff6e4', 'e4d8cc') if i in (0, 7) and not night else None, far)
        for q in panes: pane(p, *q, K, BEAM, ['e8f0f0', 'a8c4d0', '7c98b4', '5a7094']); lit |= {(q, i)} if night or age == 3 and i in (7, 11, 6) else set()
        if dr: door(p, dr[0], f, dr[1], dr[2], ['c08a5c', '96603f', '6a4030', '482a28'], K)
        if i == 7: p.ink(box(60, 56, 66, 61), ['fff0c4', 'e8b85a', 'b07a3c', '7a4c30'], K, 1); p.put({(62, 58), (63, 58), (62, 59), (63, 59)}, '8a3a34')   # the inn's sign
        if i == 6: b = box(95, 27, 101, 36); p.ink(b, STONE, K, 1); p.ink(poly((93, 28), (98, 19), (103, 28)), SLATE, K, 1); p.put(box(97, 30, 99, 33), 'f2c45a')   # the hall's bell
        if i == 8: o = box(138, 59, 149, 68); p.put(near(o), K); p.put(o, '3a2430'); p.put(oval(143.5, 66, 5, 4) & o, 'd85a34'); p.put(oval(143.5, 67, 3, 3) & o, 'ffc458'); p.ink(box(150, 63, 155, 65) | box(152, 65, 153, 68), ['c8c4cc', '8c8694', '5c566c', '3c364c'], K, 1); [p.put(oval(151 + a, 41 - b, r, r * .8) & t, 'c4b4b8') for a, b, r in ((1, 0, 2), (4, 5, 3), (9, 9, 4))]   # the forge
        if i == 11: a = box(92, 82, 102, 85); p.put(near(a), K); p.put(a, 'fff4dc'); p.put({q for q in a if (q[0] // 2) % 2}, 'd8504a')   # Odo's awning
    if age == 0:
        tent(p, 70, 70, 17, ['fff0d0', 'e0c8a4', 'b49a86', '84706c']); tent(p, 93, 71, 15, ['f0dcc0', 'c8ae98', '9c8480', '70606a'])
        for x, y, k in ((56, 40, 1), (124, 38, 1.2), (150, 52, 1.1), (87, 68, .8)): [p.veil(oval(x + a * k, y - b * k, r * k, r * k * .8) & t, 'cfc0c4', .5) for a, b, r in ((0, 0, 2.4), (3, 6, 3.4), (1, 12, 4.4), (6, 19, 5.6))]
    if age >= 2: stall(p, 68, 70, 'd8504a'); stall(p, 109, 69, '4a86b8'); p.ink(fill([(6, 64, 1), (30, 62, 1), (32, 72, 1), (4, 74, 1)]) & t, ['e6d27c', 'c4aa58', '9a8048', '6f5a40'], G[4], 1); p.put({q for q in fill([(6, 64, 1), (30, 62, 1), (32, 72, 1), (4, 74, 1)]) & t if (q[1] * 3 + q[0] // 3) % 9 < 3}, '7fa04c')
    if age >= 3:   # the fountain, Fafnyr's scale set in it
        b = oval(96, 68, 9, 4); p.put(near(b), K); p.put(b, 'c4c0c8'); p.put(oval(96, 67.4, 7, 2.6), '7cc4d8'); p.ink(box(95, 60, 98, 68), ['f0ecec', 'c4c0c8', '8f8a9a', '66607a'], K, 1); p.put({(93, 62), (92, 64), (91, 66), (99, 62), (100, 64), (101, 66), (96, 57), (94, 59), (98, 59)}, 'ecfaff'); p.put({(96, 61), (96, 62), (95, 62), (97, 62)}, 'd8402f')
    # the hill we look from
    kn = fill([(-2, 80), (18, 77), (42, 82), (62, 91), (76, 106, 1), (-2, 106, 1)]) & t; p.put(near(kn) & t, K); p.tone(kn, G, lambda x, y: 1.6 + (y - 78) / 11 + flat(x, y) * 1.6 - .8 + (x - 30) / 60); p.put(rim(kn, 0, -1), G[0])
    for x, y in ((8, 86), (19, 92), (46, 89), (55, 95), (36, 96), (26, 85)): p.put({(x, y), (x, y - 1), (x + 2, y), (x + 2, y - 2), (x + 4, y), (x + 4, y - 1)} & kn, G[0] if age else G[1])
    if age >= 2: [p.put({(x, y - 2), (x - 1, y - 1), (x + 1, y - 1), (x, y)}, c) or p.put({(x, y - 1)}, 'f8d060') for x, y, c in ((50, 91, 'fff8f0'), (14, 90, 'f4a0b4'), (40, 98, 'fff8f0'), (58, 99, 'f4a0b4'))[:age]]
    k = {q for q in p.px if p.px[q] == K}; grade(p, {q for q in p.px if q not in sky or p.px[q] != sky[q]}, *GRADE[age]); p.inks = {K} | {p.px[q] for q in k}
    # and then what shines by itself
    if night: p.veil(oval(96, 70, 34, 15) & t, 'ff9a48', .2); p.veil(oval(96, 69, 22, 9) & t, 'ffb860', .24)
    if night:
        for i in range(14):
            a = i / 14 * 6.283; x, y = round(96 + math.cos(a) * 21), round(68 + math.sin(a) * 7)
            if x > 88 and y > 70: continue
            p.put({(x, y), (x + 1, y)}, ('f07c8c', 'ffe08a', 'f4a4d0', 'fff4f0')[i % 4]); p.put({(x, y + 1), (x + 1, y + 1)}, '4f8a50')
        for a, b, c in (((61, 50), (78, 58), (95, 36)), ((101, 36), (116, 56), (129, 55))):
            for j, (x, y) in enumerate(curve([a, b, c], False, 40)[::5]): x, y = math.floor(x), math.floor(y); p.put({(x, y)}, 'f4e4d0'); j % 2 and p.put({(x, y + 1), (x + 1, y + 1), (x, y + 2)}, ('e8504a', 'f2c04a', '5aa8d8', '8cc860')[j // 2 % 4])
        p.put(box(98, 11, 99, 19), K); p.put(fill([(99, 11, 1), (107, 12, 1), (104, 14, 1), (107, 16, 1), (99, 16, 1)]), 'e8503f')
    # who is about
    for x, y, c, h in {0: [(81, 75, '8a6a9c', 'e8e0e8'), (92, 76, '5a7a9c', '6a4030'), (76, 78, 'b0784a', '3a2a34')], 1: [(82, 72, '8a6ab0', 'f0e8f0'), (113, 67, '5a86b8', '6a4030')], 2: [(88, 69, '8a6ab0', 'f0e8f0'), (99, 70, '5a86b8', '6a4030'), (72, 86, 'c8584a', 'd8a84a')],
                       3: [(84, 77, '8a6ab0', 'f0e8f0'), (82, 86, '5a86b8', '6a4030'), (70, 88, 'c8584a', 'd8a84a'), (77, 80, '6a9c58', '3a2a34')], 4: [(84, 77, '8a6ab0', 'f0e8f0'), (81, 87, '5a86b8', '6a4030'), (67, 90, 'c8584a', 'd8a84a'), (76, 80, '6a9c58', '3a2a34'), (62, 96, 'd89a4a', 'c4602a'), (74, 98, '4a4a6a', 'e8e0e8')]}[age]: soul(p, x, y, c, h)
    if age == 0:
        for r, k in ((13, .14), (8, .22)): p.veil(oval(87, 75, r, r * .7) & t, 'ff9c4a', k)
        p.rows(85, 70, ['..o..', '.oyo.', '.oyyo', 'oywyo', 'KbKbK'], {'o': 'f0702c', 'y': 'ffc850', 'w': 'fff6d0', 'K': K, 'b': '7a4a34'}); p.put({(82, 66), (92, 64), (88, 61)}, 'ffb05a')
    for (q, i) in sorted(lit): x, y, w, h = q; p.veil(oval(x + w / 2, y + h / 2, w * 1.5, h * 1.4) & t, 'ffa040', .3 if night else .14); pane(p, *q, K, BEAM)
    if night: g = box(138, 59, 149, 68); p.put(oval(143.5, 66, 5, 4) & g, 'e8602c'); p.put(oval(143.5, 67, 3, 3) & g, 'ffd060'); p.put(box(97, 30, 99, 33), 'ffe48a')
    if age >= 2:
        L = [(64, 74, 13), (115, 77, 13), (84, 60, 9), (110, 60, 9)] + ([(74, 88, 16), (150, 84, 14)] if age > 2 else []) + ([(134, 40, 4), (129, 36, 4), (133, 31, 4), (137, 27, 4), (133, 23, 4), (130, 19, 4), (70, 62, 9), (128, 62, 9), (157, 66, 9), (180, 64, 9), (46, 80, 12)] if night else [])
        for x, f, h in L:
            if h > 5: lamp(p, x, f, h, night or age == 3, K, '3e3048', 'ffb04a' if night else 'ffd070')
            else: p.veil(near(near({(x, f - h)}) | {(x, f - h)}) & t, 'ff9c90', .3); p.veil(near({(x, f - h)}) & t, 'ffb060', .7); p.put({(x, f - h)}, 'fff6c0')
    sprout(p, age)
    p.rows(24, 60, """
...K.......K....
..KoK.....KoK...
..KoOK...KOoK...
..KoooKKKoooK...
..KoooooooooK...
.KooOoOoOoooOK..
.KooooOooooOOK..
.KoooooooooOOK..
..KooooooooOK...
...KoooooooK....
..KooOoooOooK...
.KoooOOoOOoooK..
.KooooooooooOK..
KoooOooooOoooOK.
KoooOOooOOoooOKK
KooooooooooooOKoK
KooooooooooooOKOK
KoooooooooooOOKoK
.KooooooooooOOKOK
..KKwwwKKwwwKKOoK
....KKK..KKKKoOK.
.........KKKKKK..""", {'K': K, 'o': {0: 'e08a48', 4: 'c07050'}.get(age, 'f0a050'), 'O': {0: 'b05a34', 4: '8a4444'}.get(age, 'c86c34'), 'w': 'ffe9cc'})
    if night: p.put({(27, 61), (36, 61), (26, 66), (25, 72), (24, 74)}, 'f0a878')
    keep = {q for q in p.px if q not in t}; p.px = {q: c for q, c in p.px.items() if q in t}
    p.dry(t, '9a90d0') if night else p.fringe(t); return p

def sprout(p, age):
    """Planted the week after the fire; nobody said by whom."""
    LF = [['c8f07a', '8cd04a', '4f9a3c', '2f6a34'], ['d4ec8a', 'a0cc5c', '6a9c48', '46703f'], ['cfe88a', '98c45a', '649446', '406a40'], ['f0e88a', 'b8c05a', '7f9046', '566440'], ['8a90b8', '5c6a98', '434f7c', '2e365c']][age]; tr = ['8a6048', '8a6048', '8a6048', '9a6a48', '4a3c5c'][age]
    if age == 0: p.put(box(12, 76, 13, 81), '4f9a3c'); m = oval(10, 75, 2.6, 1.6) | oval(15, 74, 2.8, 1.7); p.put(near(m) - {(12, 76)}, K); p.put(m, LF[1]); p.put(rim(m, 0, -1), LF[0]); return
    foot, h, r = 82, (0, 11, 22, 34, 44)[age], (0, 5, 8, 11.6, 14.6)[age]; w = (0, 1, 2, 3, 4)[age]; k = box(12 - w // 2, foot - h + int(r), 12 - w // 2 + w, foot); p.put(near(k), K); p.put(k, tr); p.put(rim(k, 1, 0), mix(tr, '2a1a2a', .4)) if w > 1 else 0
    m = set()
    for i in range(7): a = i / 7 * 6.283 + .4; m |= oval(12 + math.cos(a) * r * .55, foot - h + math.sin(a) * r * .45, r * .6, r * .52)
    q = noise(max(2.4, r * .5), 5); p.put(near(m), K); p.tone(m, LF, lambda a, b: 1.4 + ((a - 12) + (b - foot + h)) / r * .9 + (q(a, b) - .5) * 2); p.put(rim(m, -1, -1), LF[0])
    if age >= 3: [p.put({(12 + round((rnd(i, 3) - .5) * r * 1.7), foot - h + round((rnd(i, 4) - .5) * r * 1.3))} & m, 'ffd8e0' if age == 4 else 'e8604a') for i in range(9)]
    if age == 4: x, y = 23, foot - h + 12; p.put(box(x, y - 5, x + 1, y), K); p.veil(oval(x + .5, y + 2, 7, 7) & p.px.keys(), 'ffb04a', .22); p.flat(box(x - 1, y, x + 2, y + 4), 'ffe28a', K); p.put({(x, y + 1), (x, y + 2)}, 'fffbe8')

if __name__ == '__main__':
    for a in map(int, sys.argv[1:] or '01234'): view(a).image().save(os.path.join(OUT, 'hall_%d.png' % a))
