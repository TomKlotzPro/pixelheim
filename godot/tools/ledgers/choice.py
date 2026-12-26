"""The story's great choice, three pictures of 188 x 104: Morvax at the summit with Maren's letter, the way home, the way back up.
`python choice.py [choice choice_home choice_stay]` paints them into art/."""
import os, sys
from ink import *
from town import *
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../assets/ui/book/ledger')
WHT, DRK = 'fbf0d8', '1a0f24'

# ---------------------------------------------------------------- the question
def choice():
    """Behind him the dragon he keeps asleep; before him forty lamps, and the moon, which he counts too."""
    p = Plate(); p.lamps, p.over = [], []; t = p.torn(12, 11); n = noise(15, 5); flat = lambda x, y: n(x * .4, y * 1.8); K = '150e26'; moon, lamp = (160, 24), (147, 90)
    SKY = ['191a3e', '232450', '313064', '453f78', '61508a', '855f94', 'b0789a', 'd99a9c', 'f3c29a']
    p.tone(t, SKY, lambda x, y: (y - 4) / 8.4 + flat(x, y) * 1.5 - .9 + max(0, 1.5 - math.hypot(x - moon[0], y - moon[1]) / 22) * 1.6)
    # five that shine more than the others: there were five of them
    for x, y in ((96, 6), (109, 10), (121, 5), (130, 13), (141, 8)): p.put({(x, y)}, 'fff6d8'); p.put(near({(x, y)}) & t, '6d64a4')
    for x, y in ((14, 12), (24, 7), (34, 16), (72, 8), (116, 20), (134, 24), (180, 9), (176, 40), (126, 33), (148, 40), (84, 13), (6, 26)): p.put({(x, y)} & t, '8f88c0')
    # the moon, low over the village like one lamp more
    for r, k, c in ((21, .16, 'b87cc0'), (15, .26, 'e89cae')): p.veil(oval(*moon, r, r) & t, c, k)
    m = oval(*moon, 9, 9); p.put(m, 'fff0b8'); p.put(rim(m, -1, 1) | rim(shift(m, 1, -1) & m, -1, 1) & m, 'f3cd8c'); p.put(oval(moon[0] + 2.5, moon[1] - 3, 2, 1.6) | oval(moon[0] - 3, moon[1] + 2, 2.4, 1.8) | {(moon[0] + 4, moon[1] + 3)}, 'f3d594')
    # the ranges, and the valley between them
    for pts, c, e in (([(96, 70, 1), (114, 63), (124, 53, 1), (133, 56), (143, 49, 1), (153, 56), (166, 52, 1), (176, 46, 1), (188, 50, 1), (188, 80, 1), (96, 80, 1)], '7a5a90', 'c98c9c'), ([(100, 72, 1), (118, 63, 1), (128, 60), (138, 57), (150, 57), (164, 55), (174, 51, 1), (188, 55, 1), (188, 90, 1), (100, 90, 1)], '50427a', '7d6296')):
        q = fill(pts) & t; p.put(q, c); p.put(rim(q, 0, -1), e)
    val = fill([(100, 70, 1), (124, 63), (146, 59), (170, 58), (188, 56, 1), (188, 108, 1), (100, 108, 1)]) & t; p.tone(val, ['3b3568', '322d5e', '292552', '201d46', '19173a'], lambda x, y: (y - 58) / 9 + flat(x, y) * 1.6 - .6)
    village(p, val)
    # the road he hasn't taken for fifty years
    for pts, w, c in (([(158, 79), (170, 82), (176, 84.6), (166, 87), (156, 89)], (1, 1.2, 1.6), '8d7fb4'), ([(156, 89), (164, 92.6), (176, 95), (190, 101)], (1.6, 2.6, 5), 'a99bc8')): q = brush(pts, *w) & val; p.put(shift(q, 0, 1) & val, '171434'); p.put(q, c); p.put(rim(q, 0, -1), 'cdbfe0')
    p.veil(oval(lamp[0] + .5, lamp[1], 13, 14) & val - set(p.lamps), 'c8584a', .24); p.veil(oval(lamp[0] + .5, lamp[1], 9.6, 11) & val - set(p.lamps), 'f08a4a', .3)
    fafnyr(p, K)
    # the ledge, its snow, and where the lantern lies on it
    SNOW = ['ffe9b4', 'f3b583', 'a99ac6', '7c78b2', '55558f', '383a6c', '25264f']; far = lambda x, y: math.hypot(x - lamp[0], (y - lamp[1] - 6) * 1.7)
    ledge = fill([(-2, 95), (14, 91), (34, 94), (62, 92), (104, 95), (126, 92), (152, 95), (164, 98), (171, 104), (174, 112, 1), (-2, 112, 1)]); p.put(near(ledge), K); p.tone(ledge, SNOW, lambda x, y: min(3 + (y - 93) / 5 + flat(x, y) * 1.2 - .4, far(x, y) / 9.5))
    p.put(rim(ledge, 0, -1), 'c9bfe6'); p.put({q for q in rim(ledge, 0, -1) if far(*q) < 30}, 'fff3cc')
    man(p, K)
    lantern(p, *lamp, K)
    keep = set().union(*p.over); p.px = {q: c for q, c in p.px.items() if q in t or q in keep}; p.dry(t, 'b9a4dc', keep); assert len(p.lamps) == 40 and all(p.px.get(q) == 'ffeaa0' for q in p.lamps), 'forty lamps, and the moon'; return p

def village(p, on):
    """Forty lamps: count them. With the moon he makes it forty-one."""
    D, F, E = '1b1840', '2b2760', '8079b8'
    big, small, two, spire = ['..EEEE.', '.DDDDDF', 'DDDDDDF', '.yDyDF.'], ['..E..', '.DDF.', 'DDDDF', '.DyF.'], ['..EE..', '.DDDF.', 'DDDDDF', '.yDyF.'], ['..E..', '..D..', '.DDF.', '.DyF.', 'DDDDF', 'DyDyF']
    for x, y, s in ((154, 61, small), (161, 58, spire), (171, 62, two), (175, 57, small), (148, 65, two), (156, 66, big), (166, 67, small), (173, 68, big), (146, 72, small), (152, 73, two), (161, 72, big), (170, 75, two), (178, 74, small)):
        for j, r in enumerate(s):
            for i, ch in enumerate(r):
                if ch == 'y': p.lamps.append((x + i, y + j))
                elif ch != '.': p.put({(x + i, y + j)}, {'D': D, 'F': F, 'E': E}[ch], on)
    for q in ((157, 63), (151, 70), (159, 63), (165, 65), (169, 72), (180, 66), (159, 77), (166, 79), (158, 84), (176, 80), (180, 77), (156, 60), (172, 89), (165, 84), (168, 60), (177, 72), (174, 60), (154, 65)): p.lamps.append(q)
    for q in p.lamps: p.veil(near({q}) & on, 'f08a3c', .55)
    p.put(set(p.lamps), 'ffeaa0')

def fafnyr(p, K):
    """Asleep, all round him: the only one who never asked him to leave."""
    D, EDGE = ['ec7a52', 'c8483c', '98303c', '6d2440', '491b3e', '2e1536'], 'f2a27e'
    back = fill([(-4, 112, 1), (-4, 62), (4, 46), (18, 35), (40, 28), (64, 30), (84, 40), (98, 56), (106, 78), (108, 112, 1)])
    for x, y, a, l in ((3, 48, -128, 6), (11, 40, -118, 7), (21, 34, -108, 8), (76, 35, -62, 8), (86, 42, -50, 7), (94, 51, -38, 6)):
        c, d = math.cos(math.radians(a)), math.sin(math.radians(a)); m = poly((x - d * -3.4, y + c * -3.4), (x + c * l, y + d * l), (x + d * -3.4, y - c * -3.4)); p.flat(m, D[2], K); p.put(rim(m, 1, 0), EDGE)
    p.swell(back, D, K, (.42, -.74, .5), (.97, .8, .42, .02), (54, 78), (62, 54)); p.put(rim(back, 0, -1) | rim(back, 1, -1), EDGE)
    for x, y in ((66, 38), (74, 44), (62, 46), (82, 50), (70, 53), (58, 40), (90, 60), (78, 62)): p.put({(x, y), (x + 1, y + 1), (x + 2, y + 1), (x + 3, y)}, D[3], back)
    # the wing, let down like a tent
    w = fill([(56, 60, 1), (45, 52), (34, 62, 1), (24, 52), (10, 58, 1), (2, 48), (-6, 52, 1), (2, 30), (18, 14), (33, 8, 1), (46, 20), (62, 33), (72, 42, 1)]); p.put(near(w), K); p.tone(w, D, lambda x, y: 3.1 + (36 - x) / 34 + (y - 34) / 44)
    for q, h in (((34, 62), (32, 32)), ((10, 58), (18, 32)), ((-6, 52), (8, 28)), ((56, 60), (46, 34))): b = brush([(33, 10), h, q], 1.6, 2, 1); p.put(shift(b, 1, 0) & w, D[5]); p.put(b & w, D[3]); p.put(rim(b, 0, -1) & w, D[2])
    a = brush([(33, 10), (50, 24), (72, 42)], 3.4, 5, 7); p.flat(a, D[2], K); p.put(rim(a, 1, -1) | rim(a, 0, -1), EDGE); p.put(rim(shift(a, -1, 1) & a, 0, -1) & a, D[1]); c = fill([(32, 12, 1), (29, 8), (30, 3, 1), (34, 7), (37, 11, 1)]); p.flat(c, 'd9c4c0', K); p.put(rim(c, 1, 0), 'fff0d8')
    # neck, and the head on the snow
    k = fill([(36, 74), (48, 62), (64, 60), (84, 72), (90, 112, 1), (40, 112, 1)]); p.swell(k, D, K, (.2, -.85, .45), (.97, .86, .5, .1), (60, 92), (34, 32)); p.put(rim(k, 0, -1), D[1])
    A = lambda *q: [(a[0] * .96 + 8, a[1] * .96 + .5, *a[2:]) for a in q]
    for pts, wd in (([(49, 69), (58, 60), (69, 56)], 5.4), ([(43, 68), (50, 58), (60, 51)], 4.8)):
        m = brush(A(*pts), wd, wd * .8, .6); p.flat(m, 'c9b0b4', K); p.put(rim(m, 0, -1), 'fff2d8'); p.put(rim(m, 0, 1), '8a6c84'); p.put({q for q in m if q[0] % 5 == 1}, '8a6c84')
    for pts in ([(55, 74, 1), (66, 73, 1), (57, 80, 1)], [(56, 80, 1), (68, 83, 1), (56, 87, 1)], [(53, 86, 1), (62, 92, 1), (50, 92, 1)]): m = fill(A(*pts)); p.flat(m, D[3], K); p.put(rim(m, 0, -1), D[1])
    h = fill(A((5, 89), (3, 82), (5, 75), (10, 71.4), (17, 73), (25, 72.6), (32, 67), (39, 63), (48, 63), (55, 69), (59, 78), (57, 88), (48, 95), (34, 97), (16, 97), (8, 94))); p.swell(h, D, K, (.16, -.84, .46), (.9, .5, -.06, -.52), (37, 83), (29, 19)); p.put(rim(h, 0, -1) | rim(h, -1, -1) & {q for q in h if q[1] < 80}, EDGE)
    p.put(stroke(A((4, 86), (12, 89.6), (24, 89), (36, 88), (46, 86.6), (51, 83))), K, h); p.put(stroke(A((5, 88), (13, 91.6), (25, 91), (38, 90), (46, 88.6))), D[4], h)
    lid = fill(A((28, 76), (35, 72), (43, 72), (47, 75), (42, 80), (34, 80.4))) & h; p.put(lid, D[1]); p.put(stroke(A((28, 74), (35, 70), (45, 71))), EDGE, h); e = stroke(A((28, 75.4), (33, 79), (40, 79.4), (46, 75.6))); p.put(e | shift({q for q in e if 39 < q[0] < 50}, 0, 1), K, h); p.put({(37, 79), (36, 80), (42, 80), (42, 81), (47, 80), (48, 81), (51, 78), (52, 79)}, K, h); p.put(brush(A((37, 84), (45, 84), (50, 79)), 1, 2.6, 1) & h, D[1])
    p.put(oval(18.5, 75.5, 1.6, 1.2), K, h); p.put({(16, 73), (17, 73), (18, 73)}, 'ffc49a', h); p.put(fill(A((11, 89, 1), (14.6, 90, 1), (12.6, 94.6, 1))), 'fff0d8', h)
    for x, y in ((27, 79), (31, 83), (24, 83), (39, 91), (49, 89), (57, 80), (58, 88)): p.put({(x, y), (x + 1, y + 1), (x + 2, y)}, D[3], h)
    # and he breathes
    for q, c in ((brush([(18, 71), (22, 64), (15, 58), (20, 51), (29, 49)], 1, 2.6, 2), 'b9a9d2'), (brush([(29, 49), (35, 45), (33, 40), (28, 42)], 2, 1.6, .5), 'b9a9d2')): p.put(q, c); p.put(rim(q, 1, -1) & q, 'f2e9f6')
    p.over.append(set())

def man(p, K):
    """Morvax as everyone knows him, side on; for once his brow asks."""
    S, H, C, R = ['ffdca4', 'f2b472', 'c07c4a', '87493c', '542a38'], ['fff4de', 'd8cee4', 'a69bc8', '716a9e', '454278'], ['6f6488', '4a4268', '332c4e', '231d3c', '181330'], ['e08a4e', '9c4c34', '66303a', '3c1f38']
    B, G = ['ffc4a0', 'dd8468', '9a4650'], 'ffc474'; at, k, deg = (98, 37), .92, 7
    T = lambda *q: turn([(26 - a[0], a[1] - 29, *a[2:]) for a in q], deg, at, k); F = lambda *q: fill(T(*q)); L = lambda *q: stroke(T(*q)); Z = lambda q, a, b, c: brush(T(*q), a * k, b * k, c * k)
    def part(m, tones, *a, **kw): p.put(near(m), K); p.put(m, tones if isinstance(tones, str) else tones[1]); return m
    # the tail of his hair, then his back: broad as a door, and bent
    t = part(F((49, 21), (54, 21), (58, 27), (59, 36), (57, 44), (52, 50, 1), (53, 41), (50, 36), (49.6, 29)), H[2]); p.put(Z([(53, 24), (56, 31), (55, 43)], 1, 2.4, 0) & t, H[1]); p.put(rim(t, -1, 0), H[3])
    b = fill([(78, 57), (71, 62), (65, 72), (61, 87), (59, 112, 1), (132, 112, 1), (126, 96), (120, 80), (114, 68), (104, 60)]); part(b, C); bk = b; p.swell(b, C, K, (.72, -.36, .55), (.97, .72, .3, -.12), (92, 92), (44, 36)); p.put(rim(b, 0, -1) | rim(b, -1, -1), '8f8ac0')
    r = fill([(100, 60, 1), (106, 63, 1), (90, 112, 1), (80, 112, 1)]) & b; p.put(near(r) & b, C[4]); p.put(r, R[1]); p.put(rim(r, 1, -1), R[0]); p.put(rim(r, -1, 1), R[2])
    n = part(F((18, 44), (17, 54), (25, 60), (42, 60), (52, 50), (50, 34), (30, 36)), S[3]); p.put(F((16, 44, 1), (30, 46), (25, 58), (16, 54, 1)) & n, S[2]); p.put(Z([(40, 40), (35, 48), (27, 55)], 1, 2.4, 0) & n, S[4])
    c = part(F((15, 52), (23, 54.6), (33, 54.6), (43, 50.6), (52, 42.6), (57, 46), (55, 53), (45, 60), (32, 63), (20, 61), (13, 57)), C[2]); p.put(Z([(16, 55), (28, 58), (42, 55)], 1, 2.8, 1) & c, C[1]); p.put(rim(c, 1, 0) | {q for q in rim(c, 0, -1) if q[0] > 98}, G); p.put({q for q in rim(c, 0, -1) if q[0] <= 98}, '8f8ac0')
    # the face
    f = part(F((21, 11), (17.4, 16), (16, 20.6), (12.6, 22.6), (14.6, 26), (11.6, 28.4), (11, 30.4), (8.6, 33.4), (8.8, 36), (11.6, 37.4), (14, 38), (12, 40.4, 1), (14.4, 41, 1), (12.6, 42.6), (13.2, 44.4), (10.8, 46.4), (12, 50.6), (17, 52.6), (25, 51.4), (33, 48), (38, 42), (41, 34), (41, 20), (31, 9)), S)
    p.swell(f, S, None, (.88, .02, .42), (.99, .74, .2, -.36), at, (20 * k, 25 * k)); p.put(rim(f, 1, 0), S[0])
    p.put(Z([(33, 33), (28, 37), (23, 42)], 1, 3, 0) & f, S[3]); p.put(Z([(22, 33), (26, 34), (30, 33)], 1, 2.2, 1) & f, S[1]); p.put(L((14, 36.6), (17, 39), (18.4, 43)) | L((18, 32.8), (22, 34), (26, 33.2)) | L((28, 28), (31, 26.6)) | L((28, 30), (31, 31)), S[3], f)
    p.put(L((20, 13.6), (25, 14.4)) | L((18.6, 16.8), (25, 17.6)), S[3], f); p.put(L((13, 41), (16.4, 41.6), (19.4, 42.6)), DRK, f)
    d = F((33, 22, 1), (38, 26, 1), (38, 36), (37, 43), (33, 49), (25, 53), (16, 55), (9.6, 52), (10, 47, 1), (14, 45, 1), (18, 46.4, 1), (21, 44, 1), (24, 42.4, 1), (29, 38, 1), (32, 33, 1)) & (f | near(f)); p.put(near(d) & f, S[4]); p.put(d, H[2]); p.put({q for q in d if q[0] > at[0] + 5}, H[1]); p.put(rim(d, 1, 0) & {q for q in d if q[0] > at[0] + 8}, H[0]); p.put(rim(d, 1, 1) & {q for q in d if q[0] > at[0] + 4}, G)
    for q in ([(14, 47), (15, 51)], [(18, 48), (19, 52)], [(22, 47), (23, 51)], [(34, 30), (34.6, 36)], [(36, 32), (36, 40)]): p.put(L(*q), H[3], d)
    s = F((22, 43.6, 1), (25, 41), (26, 38, 1), (28.4, 40), (31, 37.4, 1), (32.4, 40), (35.4, 40.4, 1), (33.6, 43), (35.4, 46, 1), (32, 46.4), (30, 50.4, 1), (28, 47.6), (24.6, 50.4, 1), (24.6, 46.6)) & f; p.put(near(s) & f, S[3]); p.put(s, B[1]); p.put(Z([(25, 42.4), (28, 41), (32, 41.6)], 1, 2, 1) & s, B[0]); p.put((L((25, 46), (28, 44.4), (31, 45.6), (33, 44.6)) | L((28, 44), (27.6, 47))) & s, B[2])
    e = F((34, 26), (37, 22.6), (41.6, 23.4), (42.6, 28), (39.6, 33), (37, 37), (34.4, 35), (35, 30)); p.put(near(e) & f, S[4]); p.put(e, S[2]); p.put(F((37, 25), (40.4, 25.6), (40.4, 28.6), (37.4, 32), (36.6, 29)) & e, S[4]); p.put(rim(e, 1, 0), S[1])
    h = F((18.4, 17, 1), (20, 10), (26, 5), (35, 2.6), (44, 4.6), (50, 10), (53, 18), (53, 26), (50, 33), (46, 39), (42, 42, 1), (43.4, 36), (43.8, 29), (43.6, 24), (41, 21.4), (36, 21.6), (33, 24.4, 1), (32, 19), (29, 14.6), (24, 13.4)); part(h, H[1])
    p.put(F((40, 2, 1), (56, 12, 1), (55, 34, 1), (42, 43, 1), (43, 34), (43, 26), (45, 20), (42, 11)) & h, H[2])
    for q in ([(21, 13), (28, 8), (39, 7)], [(27, 13), (34, 11), (44, 14)], [(33, 18), (39, 17), (47, 21)]): p.put(Z(q, 1, 2.6, 0) & h, H[0])
    for q in ([(23, 12.6), (31, 9.6), (42, 10)], [(30, 14.6), (37, 14), (47, 18)], [(37, 20.6), (43, 20.6), (49, 25)], [(45, 28), (46, 33), (44, 40)]): p.put(Z(q, 0, 1.4, 0) & h, H[3])
    p.put({q for q in rim(h, 1, -1) if q[0] > at[0] - 8}, 'ffeec0'); q = part(F((48, 21, 1), (52, 19, 1), (54.6, 25, 1), (50, 27.6, 1)), R[1]); p.put(rim(q, 0, -1), R[0])
    # the eye on the lamps, and the brow that has given up scowling
    x, y = map(math.floor, T((21.5, 27))[0]); p.rows(x - 5, y - 1, ['..kkkkkkk.', 'kkkwwwnnkk', '..kwwwnnk.', '...swwnn..', '....sss...'], {'k': DRK, 'w': WHT, 'n': '5f78a8', 's': S[3]}); p.put({(x + 1, y)}, 'ffffff')
    w = F((10.8, 21, 1), (12, 18), (11, 15.4, 1), (14.4, 16.6), (16.4, 15, 1), (19, 17.6), (22.6, 19.6), (26.4, 24.4, 1), (21, 22.4), (15.4, 21)); p.put(near(w) & f, S[4]); p.put(near(w) - f - h, K); p.put(w, H[1]); p.put(Z([(12.6, 18), (17, 18), (22, 21)], 1, 2, 0) & w, H[0])
    # her letter, soft at the folds
    far_ = brush([(138, 77), (144, 74), (146, 70)], 5, 6, 5); part(far_, S[2]); p.put(rim(far_, 1, 1), S[0])
    pg = poly((119, 62), (140, 66), (136, 87), (115, 83)); part(pg, 'fff2cc'); p.put(poly((117.6, 69), (138.8, 73), (137.4, 80), (116.2, 76)) & pg, 'f6dfae'); p.put(line((117.6, 69), (138.8, 73)) | line((116.2, 76), (137.4, 80)), 'd5b47e', pg); p.put(rim(pg, 1, 1), 'fffdf0')
    for i, (a, b) in enumerate(((3, 17), (3, 14), (3, 17), (3, 16), (3, 12), (3, 9))): y0 = 65 + i * 3.1; p.put({q for q in line((119 - i * .55 + a, y0 + a * .19), (119 - i * .55 + b, y0 + b * .19)) if q[0] % 5}, 'a07a5e', pg)
    p.put(oval(131.5, 82.5, 2.4, 2.2) & pg, 'c0362b'); p.put({(130, 81), (131, 81)}, 'f08a66')
    for q in ([(143, 71), (139, 72), (136.6, 74)],): m = brush(q, 3.6, 3.6, 3); p.flat(m, S[1], S[4]); p.put(rim(m, 0, -1), S[0])
    # how long he has been standing there
    for q in ([(66, 71), (69, 65.6), (74, 61.4)], [(76, 60.4), (80, 57.6), (84, 57)], [(63, 79), (64, 75.6), (65, 73.6)]): m = brush(q, 1.6, 4, 2) & grow(bk, 2); p.put(m, 'c4bfe6'); p.put(rim(m, -1, -1), 'fffaff'); p.put(rim(m, 1, 1), '8f88c0')
    # the near arm, and a hand that has only ever held hammers
    a = brush([(82, 73), (83, 92), (93, 100)], 18, 18, 15) | brush([(90, 100), (104, 94), (112, 88)], 15, 13, 10); part(a, C); p.swell(a, C, K, (.6, -.55, .55), (.97, .74, .3, -.14), (92, 90), (24, 24)); p.put({q for q in rim(a, 0, -1) | rim(a, 1, 0) if q[0] > 88}, G); p.put({q for q in rim(a, 0, -1) | rim(a, -1, 0) if q[0] <= 80 and q[1] < 84}, '6f6aa4'); q = poly((76, 80), (85, 78), (87, 88), (78, 90)); p.put(near(q), C[4]); p.put(q, '8a4460'); p.put(rim(q, 1, -1), 'b86474'); p.put({(75, 82), (76, 85), (77, 88), (88, 80), (88, 83), (89, 86), (79, 91), (82, 90), (85, 89), (78, 78), (81, 77), (84, 77)}, 'e8b89c')
    p.put(L((0, 0), (0, 0)) & a, C[4]); q = fill([(105, 86, 1), (112, 82, 1), (117, 91, 1), (109, 96, 1)]); part(q, R[1]); p.put(rim(q, 1, -1), R[0])
    hd = fill([(110, 84), (113, 79), (118, 78), (122, 82), (122, 88), (117, 92), (112, 90)]); part(hd, S[1]); p.swell(hd, S, None, (.7, -.4, .5), (.95, .55, .1, -.3)); th = brush([(114, 81), (119, 77), (123, 75.4)], 4.4, 4, 3); p.flat(th, S[1], S[4]); p.put(rim(th, 0, -1), S[0]); p.put({(123, 75), (124, 75)}, 'ffe9c8')
    p.over.append(set())

def lantern(p, x, y, K):
    """The one he comes out with, every night, to count."""
    g = box(x - 4, y - 6, x + 5, y + 6); p.put(near(g), K); p.put(g, 'fbc262'); p.put(oval(x + .5, y + .5, 3.4, 5), 'ffe396'); p.put(oval(x + .5, y + 1.5, 1.6, 3), 'fffbe4')
    for m in (poly((x - 6, y - 6), (x - 2, y - 11), (x + 3, y - 11), (x + 7, y - 6)), box(x - 6, y + 7, x + 7, y + 10)): p.flat(m, '8a5a48', K); p.put(rim(m, 0, 1), 'ffcf7a'); p.put(rim(m, 0, -1), 'b98a78')
    r = oval(x + .5, y - 13, 4, 4) - oval(x + .5, y - 13, 2.8, 2.8); p.put({q for q in r if q[1] < y - 11}, '8a5a48')

# ---------------------------------------------------------------- « Come home. »
def choice_home():
    """The lamps are lit all the way up, and there are five bowls: four begun, and one that waits."""
    p = Plate(); p.over = []; t = p.torn(71, 11); n = noise(15, 71); flat = lambda x, y: n(x * .4, y * 1.8); K = '2a1420'
    SKY = ['7a6aa8', '9c7cb0', 'c78fa8', 'e8a598', 'f8c08c', 'ffdc98', 'fff0bc']
    p.tone(t, SKY, lambda x, y: (y - 2) / 8 + flat(x, y) * 1.7 - .8 - abs(x - 100) / 90)
    p.put({(28, 12)}, 'ffffff'); p.put(near({(28, 12)}), 'fff0c4'); p.put({(28, 9), (28, 15), (25, 12), (31, 12)}, 'c9b0cc'); p.put({(52, 8), (150, 10), (164, 18)}, 'e0c8dc')
    # the mountain he comes from; he has left the light on
    far = fill([(50, 60, 1), (66, 44), (78, 38, 1), (88, 24), (97, 17, 1), (103, 8, 1), (110, 13), (118, 24, 1), (126, 30), (134, 42, 1), (146, 48), (160, 60, 1)]) & t; M = ['e8b0a8', 'c07c9c', '8f5f92', '6f4a84', '573a74']
    p.rock(far, M, 11, 9, lambda x, y: 2 + (x - 100) / 26 - (y - 34) / 60); p.put(rim(far, -1, -1), 'ffd9a8'); p.put(fill([(96, 18, 1), (103, 7, 1), (110, 13), (113, 19, 1), (107, 17), (103, 21, 1), (100, 17)]) & far, 'fff0dc'); p.put(fill([(104, 12, 1), (110, 13), (113, 19, 1), (107, 17)]) & far, 'e6c0c8')
    p.ink(box(112, 25, 117, 29), M[2:], K, 1); p.ink(poly((110, 25), (112, 22), (117, 22), (119, 25)), ['b98aa8', '8a5c88', '6a4478', '523464'], K, 1); p.put({(114, 26), (114, 27)}, 'ffe88e')
    for pts, w in (([(114, 29), (108, 32), (116, 36), (106, 40)], (1, 1, 1.4)), ([(106, 40), (98, 44), (112, 48), (100, 53)], (1.4, 1.8, 2.4))): q = brush(pts, *w) & far; p.put(q, 'ffd9a8')
    # the square, and the road that comes down to it
    STREET = ['ffe2a8', 'f6bf90', 'dd9c8a', 'bd7c80', '96607a', '6e4668']; street = fill([(-2, 60, 1), (60, 55), (100, 52), (140, 55), (190, 60, 1), (190, 106, 1), (-2, 106, 1)]) & t
    p.tone(street, STREET, lambda x, y: 1.6 + abs(x - 100) / 30 + (y - 60) / 30 + flat(x, y) * 1.1 - .6); road = fill([(97, 52, 1), (104, 52, 1), (112, 62), (128, 82, 1), (72, 82, 1), (88, 62)]) & street; p.step(road, STREET, -1)
    y, k = 58, 0
    while y < 84:
        h = 2.4 + k * .5; w = 6 + k * 1.4
        for i in range(int(188 / w) + 2): x = (i + k % 2 * .5) * w; p.step({(round(x + d), round(y)) for d in range(1, int(w - 1))} & street, STREET, 1)
        y += h; k += 1
    WALL, ROOF, BEAM = ['f8cda0', 'e0a08e', 'bb7a82', '8c5872'], ['e08a78', 'b2566a', '843a58', '5a2848'], '6b4050'; SM = ('fff0dc', 'ecc9c0')
    house(p, 52, 62, 20, 12, 9, 4, WALL, ROOF, 'a86c70', '7a4a60', True, SM, True); pane(p, 58, 54, 4, 4, '7a4a60')
    house(p, 128, 62, 19, 12, 9, 4, WALL, ROOF, 'a86c70', '7a4a60', True, None, True); pane(p, 135, 54, 4, 4, '7a4a60')
    house(p, 14, 76, 36, 24, 17, 5, WALL, ROOF, BEAM, K, True, SM); pane(p, 20, 62, 7, 7, K); door(p, 34, 76, 9, 15, ['b87858', '8a5040', '5e3434', '40222c'], K, GOLD); pane(p, 27, 45, 5, 5, K)
    house(p, 146, 76, 40, 25, 18, 6, WALL, ROOF, BEAM, K); pane(p, 168, 61, 8, 8, K); door(p, 151, 76, 9, 15, ['b87858', '8a5040', '5e3434', '40222c'], K, GOLD); pane(p, 162, 43, 5, 5, K)
    for q in fill([(34, 76, 1), (39, 76, 1), (58, 84, 1), (40, 84, 1)]) & street | fill([(151, 76, 1), (156, 76, 1), (146, 84, 1), (128, 84, 1)]) & street: p.step({q}, STREET, -2)
    for x, f, h in ((92, 55, 8), (109, 55, 8), (86, 61, 12), (117, 61, 12), (76, 71, 20), (130, 71, 20)): lamp(p, x, f, h, True, K if h > 9 else '7a4a60', '6b4050', 'ffe9a0')
    # him, with fifty years in one bag
    p.put(fill([(94, 72), (106, 70), (116, 72), (108, 74.6), (96, 74.4)]) & street, 'a8686f')
    p.rows(92, 47, """
......KKKKKK........
.....KHHHhhhK.......
....KHHhhhhhhK......
....KHhjxxxhhK......
....KhHHxxHHhK......
....KhxKxxKxsK......
....KhxxjjxxsK......
....KhhxXXxhhK......
.....KhhhhhhK.......
...KKKhhhhhhKKK.....
..KccCKhhhhKcccK....
.KcccSCKKKKcccddK...
.KccKcSScccccKddKK..
KWWWKccSScccdKddKbK.
KWRWxKccSSccdKxsKbbK
KWWWKccccSScdKKKKbBK
.KKKKcccccSddK.KBBBK
....KppppKpppK..KKK.
....KooooKoooK......
....KKKKKKKKKK......""", {'K': K, 'H': 'fffaf0', 'h': 'dccfe0', 'x': 'd0905a', 'X': '8a4e3a', 's': '94583c', 'j': 'eab078', 'c': '5a4a60', 'C': '7a6880', 'd': '3e3148', 'S': 'c0683c', 'b': 'dca468', 'B': '9c6a3e', 'p': '4a3646', 'o': '7a4c38', 'W': 'fffaf0', 'R': 'd8402f'})
    # the table, and what is on it
    CLOTH = ['fffaf0', 'fbe9cc', 'e6c6b0', 'c39a9a']; tb = poly((14, 83), (174, 83), (184, 97), (4, 97)); fr = fill([(3, 97, 1), (185, 97, 1), (185, 101, 1)] + [(185 - i * 11.4, 101 + (i % 2) * 2.4) for i in range(1, 16)] + [(3, 101, 1)]); p.put(near(tb | fr), K); p.put(tb, CLOTH[1]); p.put(rim(tb, 0, -1), CLOTH[0]); p.put(fr, CLOTH[2]); p.put({q for q in fr if (q[0] // 5) % 3 == 0}, CLOTH[3]); p.put(box(4, 97, 184, 98), 'd8604a'); p.over += [tb, near(tb), fr, near(fr)]
    BOWL = ['e8b078', 'b9744a', '86492f', '56302a']; STEW = ['ffcf74', 'e8923c', 'b85c2c']
    for i, x in enumerate((28, 60, 94, 128, 160)):
        y = 88; sh = oval(x + 2, y + 5, 12, 3); p.put(sh & tb, CLOTH[2]); b = fill([(x - 10, y - 2, 1), (x + 10, y - 2, 1), (x + 7.4, y + 4), (x + 3.6, y + 6, 1), (x - 3.6, y + 6, 1), (x - 7.4, y + 4)]); p.ink(b, BOWL, K, 2); top = oval(x, y - 2.5, 10, 3.2); p.put(near(top), K); p.put(top, BOWL[0]); st = oval(x, y - 2.2, 8, 2.2); full = i == 2
        p.put(st, STEW[1] if full else STEW[2]); p.put(rim(st, 0, -1), BOWL[2]); p.put({(x - 4, y - 2), (x - 3, y - 2), (x + 1, y - 1), (x + 4, y - 2)}, STEW[0]); p.put({(x - 1, y - 2), (x + 3, y - 1)}, '7aa84a')
        if full: p.put({(x - 5, y - 3), (x, y - 3), (x + 1, y - 3), (x + 5, y - 2)}, 'ffe9b0'); p.ink(brush([(x + 15, y + 1), (x + 15, y + 7)], 1.6, 1.4, 1.4) | oval(x + 15.5, y - 1, 2.6, 3), ['ffffff', 'dcd2dc', 'a899ac', '7a6a80'], K, 1)
        else: s = brush([(x + 2, y - 3), (x + 7 - i * .6, y - 11)], 1.8, 1.6, 1.8); p.flat(s, 'dcd2dc', K); p.put(rim(s, -1, 0), 'ffffff')
    for pts, w in (([(91, 81), (88, 76), (93, 71), (89, 66), (92, 62)], 2.4), ([(98, 82), (101, 77), (97, 73), (100, 69)], 1.8), ([(28, 82), (25, 77), (29, 73)], 1.6), ([(161, 82), (158, 77), (162, 73)], 1.6)): q = brush(pts, 1, w, .6); p.veil(q, 'fffaf0', .72); p.veil(rim(q, -1, 0), 'ffffff', .5)
    cat(p, 40, 74, K); p.over.append(box(40, 74, 50, 86))
    keep = set().union(*p.over); p.px = {q: c for q, c in p.px.items() if q in t or q in keep}; p.fringe(t, keep); return p

# ---------------------------------------------------------------- « Stay with them. »
def choice_stay():
    """The hut, its count on the wall; the dragon round it all; a lantern each for Oskar, Liane and Tam, and him telling them the news."""
    p = Plate(); p.over = []; t = p.torn(33, 11); n = noise(15, 33); flat = lambda x, y: n(x * .4, y * 1.8); K = '10142c'
    SKY = ['141c42', '1b2a58', '234070', '2f5b88', '427b9c', '629cae', '8fc0be']
    p.tone(t, SKY, lambda x, y: (y - 3) / 9 + flat(x, y) * 1.6 - .9)
    for pts, w, c, k in (([(58, 4), (80, 22), (120, 10), (150, 26), (190, 14)], (6, 13, 8), '7fe0b8', .2), ([(66, 6), (86, 17), (122, 7), (152, 20), (190, 9)], (2, 6, 3), 'b8f5cc', .24)): q = brush(pts, *w) & t; p.veil(q, c, k)
    for x, y in ((14, 14), (30, 8), (70, 26), (98, 26), (112, 20), (136, 28), (176, 22), (182, 34), (52, 14), (88, 8)): p.put({(x, y)} & t, 'a9c8e6')
    for x, y in ((104, 9), (118, 18), (131, 9)): p.put({(x, y)} & t, 'ffffff'); p.put(near({(x, y)}) & t, '86b0d8')  # three of the five
    for pts, c, e in (([(-2, 46, 1), (14, 40), (30, 44, 1), (60, 38), (80, 46, 1), (120, 40), (150, 32, 1), (166, 40), (190, 34, 1), (190, 80, 1), (-2, 80, 1)], '3a6488', 'b4dcdc'),): q = fill(pts) & t; p.put(q, c); p.put(rim(q, 0, -1), e)
    SNOW = ['ffedb8', 'f6bd84', 'c9c2de', 'a9b8e0', '7f93c8', '5a6da8', '3c4b84']; L = [(94, 85), (115, 89), (136, 86)]
    far = lambda x, y: min([math.hypot(x - a, (y - b) * 1.5) for a, b in L] + [math.hypot(x - 49, (y - 82) * 1.6) + 4])
    snow = fill([(-2, 74, 1), (20, 72), (60, 76), (100, 74), (150, 76), (190, 72, 1), (190, 106, 1), (-2, 106, 1)]) & t; p.tone(snow, SNOW, lambda x, y: min(3.4 + (y - 76) / 12 + flat(x, y) * 1.4 - .6, far(x, y) / 7.4)); p.put(rim(snow, 0, -1), 'dbe6f8')
    # the dragon, curled round the lot
    D, EDGE = ['f28a5a', 'd4523e', 'a5363e', '772846', '521f44', '33173c'], 'ffb48a'
    back = fill([(62, 90, 1), (66, 68), (78, 50), (98, 38), (124, 34), (150, 40), (170, 54), (178, 74), (174, 92), (150, 98), (100, 96)])
    for x, y, a, l in ((82, 47, -126, 6), (94, 40, -112, 7), (108, 36, -100, 8), (124, 34, -88, 9), (140, 36, -72, 9), (154, 42, -56, 9), (166, 51, -40, 8), (175, 64, -22, 7), (178, 77, -4, 6)):
        c, d = math.cos(math.radians(a)), math.sin(math.radians(a)); m = poly((x + d * 3.2, y - c * 3.2), (x + c * l, y + d * l), (x - d * 3.2, y + c * 3.2)); p.flat(m, D[3], K); p.put(rim(m, -1, -1), 'c86a78')
    p.swell(back, D, K, (-.1, -.55, .4), (.9, .62, .3, -.05), (120, 74), (62, 42)); p.put(rim(back, 0, -1), 'e08a86')
    w = fill([(84, 74, 1), (88, 60), (100, 44), (118, 34, 1), (140, 44), (160, 60), (170, 78, 1), (158, 72), (150, 82, 1), (138, 72), (126, 82, 1), (114, 70), (102, 78, 1), (94, 70)]); p.put(near(w), K); p.tone(w, D, lambda x, y: 2.3 + (y - 60) / 60 + abs(x - 126) / 70)
    for q, h in (((102, 78), (108, 54)), ((126, 82), (122, 56)), ((150, 82), (138, 58))): b = brush([(118, 36), h, q], 1.4, 1.8, 1); p.put(shift(b, 1, 0) & w, D[4]); p.put(b & w, D[1])
    p.put(rim(w, 0, -1), EDGE); c = fill([(116, 36, 1), (114, 31), (117, 27, 1), (120, 32), (122, 37, 1)]); p.flat(c, 'd9c4c0', K); p.put(rim(c, -1, 0), 'fff6e4')
    m = {(x, y) for x, y in back - w if y < 38 + abs(x - 124) * .32 and x > 96} | {(x, y) for x, y in w if y < 42 + (x - 126) ** 2 / 60 and x > 122}; p.put(m, 'c5d2f0'); p.put(rim(m, 0, -1), 'f4f8ff'); p.put(rim(m, 0, 1), '8fa0d2')
    tail = brush([(172, 86), (164, 98), (138, 101), (112, 101), (92, 99)], 15, 9, 3); p.ink(tail, D[1:], K, 2); p.put(rim(tail, 0, -1), EDGE); sp = fill([(94, 100, 1), (84, 103, 1), (80, 96, 1), (86, 95), (94, 96, 1)]); p.ink(sp, D[1:], K, 1)
    # his head, down on his paw
    for pts, wd in (([(163, 73), (174, 66), (182, 60)], 5), ([(158, 71), (166, 62), (174, 55)], 4.4)):
        m = brush(pts, wd, wd * .8, .6); p.flat(m, 'c9b0b4', K); p.put(rim(m, 0, -1), 'fff2d8'); p.put(rim(m, 0, 1), '8a6c84'); p.put({q for q in m if q[0] % 5 == 1}, '8a6c84')
    A = lambda *q: [(a[0] + 113, a[1] - 3, *a[2:]) for a in q]
    h = fill(A((5, 89), (3, 82), (5, 76), (10, 72.4), (17, 74), (25, 73.6), (32, 69), (39, 66), (48, 67), (54, 72), (57, 80), (55, 88), (48, 95), (34, 97), (16, 97), (8, 94))); p.swell(h, D, K, (-.5, -.3, .55), (.88, .5, 0, -.45), (144, 82), (30, 18)); p.put(rim(h, 0, -1) | rim(h, -1, 0), EDGE)
    p.put(stroke(A((4, 86), (12, 89.6), (24, 89), (36, 88), (46, 86.6), (51, 83))), K, h); p.put(stroke(A((5, 88), (13, 91.6), (25, 91), (38, 90), (46, 88.6))), D[4], h)
    lid = fill(A((28, 77), (35, 73), (43, 73), (47, 76), (42, 81), (34, 81.4))) & h; p.put(lid, D[1]); p.put(brush(A((29, 74.6), (36, 72), (45, 73.4)), 1, 2.4, 1) & h, D[0]); p.put(stroke(A((28, 73), (35, 70), (45, 71))), EDGE, h); e = stroke(A((28, 76), (33, 79.4), (40, 79.8), (46, 76))); p.put(e | shift({q for q in e if 145 < q[0] < 157}, 0, 1), K, h); p.put({(144, 78), (143, 79), (149, 80), (149, 81), (154, 79), (155, 80), (158, 77), (159, 78)}, K, h)
    p.put(oval(124.5, 74.5, 1.6, 1.2), K, h); p.put({(122, 72), (123, 72), (124, 72)}, 'ffd0a0', h)
    for x, y in ((130, 77), (134, 82), (128, 82), (143, 88), (152, 86), (160, 78)): p.put({(x, y), (x + 1, y + 1), (x + 2, y)}, D[3], h)
    for q in (brush([(122, 70), (118, 64), (124, 58), (118, 52), (124, 46)], 1, 2.8, 2), brush([(124, 46), (128, 43), (126, 39), (122, 41)], 2, 1.6, .5)): p.put(q, 'b9c4e8'); p.put(rim(q, -1, -1) & q, 'f4f8ff')
    # the hut under its snow
    ST = ['a9b4d8', '7c86b4', '5b6192', '424572', '2c2e54']; wall = box(10, 46, 58, 82); p.put(near(wall), K); p.put(wall, ST[2])
    for j, y in enumerate(range(46, 82, 5)):
        for x in range(6 + j % 2 * 5, 58, 10): c = box(x, y, x + 9, y + 4) & wall; p.put(c, ST[2 if rnd(x, y, 5) > .35 else 1]); p.put(rim(c, -1, -1), ST[1]); p.put((box(x, y + 4, x + 10, y + 5) | box(x + 9, y, x + 10, y + 5)) & wall, ST[3])
    rf = fill([(4, 48, 1), (14, 29, 1), (52, 26, 1), (64, 47, 1), (58, 49), (48, 47), (38, 50), (26, 48), (14, 51)]); p.put(near(rf), K); p.put(rf, 'b4c2ea'); p.put({q for q in rf if q[1] < 40 + flat(*q) * 8}, 'e4ecfb'); p.put(rim(rf, 0, -1), 'ffffff'); p.put(rim(rf, 0, 1) | rim(shift(rf, 0, -1) & rf, 0, 1), '7f93c8')
    ch = box(40, 15, 48, 30); p.ink(ch, ST[1:], K, 2); p.ink(box(39, 13, 49, 16), ['ffffff', 'e4ecfb', 'b4c2ea', '7f93c8'], K, 1)
    for q in (oval(46, 9, 3, 2.4) | oval(50, 6, 4, 3) | oval(57, 5, 5, 3.4),): p.put(q & t, 'a9c0dc'); p.put(rim(q, -1, -1) & t, 'd8e6f4')
    G = ['fffbd6', 'ffe88e', 'fbc658', 'e8963c', 'b0603a']; dr = fill([(42, 82, 1), (42, 64, 1), (44, 60), (48, 58.4), (52, 60), (54, 64, 1), (54, 82, 1)]); p.put(near(dr), K); p.tone(dr, G, lambda x, y: (82 - y) / 9); lf = {q for q in dr if q[0] > 49}; p.put(lf, '7a4a3c'); p.put(rim(lf, -1, 0), K); p.put({(51, 71)}, 'ffe88e')
    wn = box(19, 58, 30, 69); p.put(near(wn), K); p.put(wn, G[1]); p.put(oval(25, 65, 4, 4) & wn, G[0]); p.put(box(24, 58, 25, 69) | box(19, 63, 30, 64), '7a4a3c'); p.put(box(17, 70, 32, 72), 'e4ecfb')
    for x, y in ((33, 55), (13, 73), (24, 74), (34, 74)):  # the count; it stops at forty-one
        for i in range(4): p.put({(x + i * 2, y + j) for j in range(5)} & wall, 'e4ecfb')
        p.put({(x - 1 + i, y + 4 - i // 2) for i in range(8)} & wall, 'e4ecfb')
    # the three, and what each of them left
    for i, (x, y) in enumerate(L):
        s = fill([(x - 7, y + 9), (x - 6, y + 4), (x, y + 2), (x + 7, y + 4), (x + 8, y + 9), (x + 5, y + 11), (x - 4, y + 11)]); p.ink(s, ['c9c2de', '8f98c4', '666c9e', '464a78'], K, 2); p.put({q for q in s if q[1] < y + 5}, 'f6e2c4')
        for r, k in ((13, .14), (8, .2)): p.veil(oval(x + .5, y - 2, r, r) & t, 'ffc060', k)
        g = box(x - 3, y - 6, x + 4, y + 2); p.put(near(g), K); p.put(g, 'fbc262'); p.put(oval(x + .5, y - 1.5, 2.4, 3.4), 'fff3b8'); p.put({(x, y - 1), (x, y - 2), (x, y - 3)}, 'ffffff')
        for m in (poly((x - 4, y - 6), (x - 1, y - 9), (x + 2, y - 9), (x + 5, y - 6)), box(x - 4, y + 2, x + 5, y + 4)): p.flat(m, '8a5a48', K); p.put(rim(m, 0, 1), 'ffcf7a')
        p.put({(x, y - 11), (x - 1, y - 11), (x + 1, y - 11), (x - 2, y - 10), (x + 2, y - 10)}, K)
    # him on his stool, his mug up to them
    p.rows(62, 67, """
.....KKKKKK.........
....KHHHHhhK........
...KHHHHhhhxK.......
...KHHhhxxxxxK......
..KrHhhhxHHHxK......
.KhKhhXhxwKxxXK.....
.KhhKhXhxxxxxxK.....
..KhhKhhjxxXxK..KKK.
..KhhKhhhhhHHK.KmmWK
...KKKKhhhhHK.KKmMWK
..KccccKKKKKKKsxmMK.
.KcccccSScccccCxxKK.
.KccdcccSScccccCK...
KccccdcccSSKKKKK....
KccccdccccSSK.......
KcccccddccccK.......
.KccccccccddKKK.....
.KKddddddppppppK....
..KbbbbbbKppppppK...
..KBK..KBKKKKpppK...
..KBK..KBK..KoooK...
..KBK..KBK..KoooKK..
..KKK..KKK..KKKKKK..""", {'K': K, 'H': 'fff8e8', 'h': 'c9bfe0', 'r': 'b0563a', 'x': 'e8a868', 'X': '94583c', 'w': 'fff8e8', 'j': 'dd8468', 'c': '4a4468', 'C': '7a6480', 'd': '332c50', 'S': 'c0683c', 's': '94583c', 'm': 'c98a4a', 'M': '8f5a34', 'W': 'fff8e8', 'b': 'b07a4a', 'B': '7a4c30', 'p': '3e3a5e', 'o': '6e4636'})
    # Tam's ladle, Oskar's shield, Liane's lily
    q = brush([(104.5, 84), (104, 96)], 1.5, 1.5, 1.5) | oval(105, 82, 3, 2.6); p.flat(q, '5a5f86', K); p.put(rim(q, -1, -1), 'c9d4f0')
    q = fill([(121, 86, 1), (130, 86, 1), (130, 92), (125.5, 99, 1), (121, 92)]); p.ink(q, ['f2b46a', 'c0583a', '8c3630', '5a2230'], K, 2); p.put(box(125, 86, 126, 99) | box(121, 90, 130, 91), 'f7d9a0', q)
    p.put(line((149, 99), (149, 94)), '3f7a5a'); p.rows(145, 87, ['..K.K.K..', '.KwKwKwK.', '.KwwWwwK.', '..KwWwK..', '...KyK...'], {'K': K, 'w': 'c9ecff', 'W': 'ffffff', 'y': '7fd0a0'})
    p.px = {q: c for q, c in p.px.items() if q in t}; p.dry(t, 'a9cbe6'); return p

if __name__ == '__main__':
    for name in sys.argv[1:] or ['choice', 'choice_home', 'choice_stay']: globals()[name]().image().save(os.path.join(OUT, name + '.png'))
