"""The four corners of the courier's house, 188 x 104, each at its hour of the day: the bench in the morning, the barrel in
the afternoon's shade, the trophies by the evening's fire, the still at night. `python rooms.py [workbench ...]`."""
import os, sys
from ink import *
from town import *
from places import SLEEPER, BRASS, OAK, IRON, coin
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../assets/ui/book/ledger'); RUST = ('f0a050', 'c86c34', 'ffe9cc')

def boards(p, m, tones, K, wide=9, seed=1, down=True):
    """Planks: a joint each `wide`, a few nails, a bit of grain."""
    for q in m:
        a, b = q if down else (q[1], q[0]); i = a // wide
        if a % wide == 0: p.step({q}, tones, 1)
        elif (b * 3 + i * 29 + a % wide * 11) % 47 < 7 and a % wide in (3, 6): p.step({q}, tones, 1)
def floor(p, m, tones, f, y0):
    p.tone(m, tones, f); y, k = y0, 0
    while y < 110:
        w = 34 + k * 7; p.step({(x, y) for x in range(200)} & m, tones, 1); p.step({(round(i * w + (k % 2) * w * .5 + rnd(k, i) * 7), v) for i in range(8) for v in range(y, y + 3 + k)} & m, tones, 1); y += 3 + k; k += 1
def bottle(p, x, foot, r, liquid, K, neck=4, full=.62, cork='c88a54'):
    """A round flask: glass, what is in it, its cork, the window in its side."""
    b = oval(x, foot - r, r, r) & box(-9, -9, 220, foot); n = box(round(x - max(1, r * .34)), round(foot - 2 * r - neck), round(x + max(1, r * .34)), round(foot - 2 * r + 2)); g = b | n; p.put(near(g), K); p.put(g, 'c4dce4'); p.put(rim(g, 1, 1), '8caac0')
    l = {q for q in b if q[1] > foot - 2 * r * full}; p.cel(l, liquid, 2); p.put({q for q in l if q[1] == min(a[1] for a in l)}, liquid[0]); p.put({(round(x - r * .5), round(foot - r * 1.35)), (round(x - r * .5), round(foot - r * 1.35) + 1), (round(x - r * .5) + 1, round(foot - r * 1.35) - 1)}, 'ffffff')
    c = box(min(q[0] for q in n), round(foot - 2 * r - neck - 2), max(q[0] for q in n) + 1, round(foot - 2 * r - neck)); p.put(near(c), K); p.put(c, cork); return g
def jar(p, x, foot, w, h, c, K): m = box(x, foot - h, x + w, foot); p.ink(m, c, K, 1); p.ink(box(x + 1, foot - h - 2, x + w - 1, foot - h), ('f0d8a8', 'c8a070', '94684c'), K, 1); p.put(box(x + 1, foot - h + 3, x + w - 1, foot - 2), 'fff4d4')
def end(p, t, dry=None):
    keep = set().union(*p.over); p.px = {q: c for q, c in p.px.items() if q in t or q in keep}; p.dry(t, dry, keep) if dry else p.fringe(t, keep); return p
def begin(seed): p = Plate(); p.over = []; t = p.torn(seed, 11); n = noise(15, seed); return p, t, lambda x, y: n(x * .4, y * 1.8)

def workbench():
    """Everything in its place, chalked round so that it finds its way back; one of the places is the cat's."""
    p, t, flat = begin(31); K = '2c1a24'; p.inks = {K}
    W = ['fff0c8', 'f8dca8', 'eac08c', 'd29e7a', 'ae7a6c', '805860']; p.tone(t, W, lambda x, y: .8 + math.hypot((x - 26) / 1.7, y - 34) / 24 + flat(x, y) * 1.1 - .5)
    # the beam, and what dries on it
    bm = box(-1, 9, 189, 16) & t; p.ink(bm, OAK, K, 2); boards(p, bm, OAK, K, 60, down=False)
    for x, cs, l in ((56, ('8cbc5c', '5c8c48', '3c6440'), 8), (151, ('c8a0d8', '9468b0', '64447c'), 9), (163, ('f0c860', 'c8923c', '8a5c34'), 7)):
        m = fill([(x, 17, 1), (x - 3, 19 + l * .5), (x - 4, 19 + l), (x, 18 + l), (x + 4, 19 + l), (x + 3, 19 + l * .5)]); p.ink(m, cs, K, 2); p.put({(x - 2, 18 + l), (x + 1, 17 + l), (x + 3, 18 + l)}, cs[0]); p.put(box(x - 1, 16, x + 2, 18), 'f2dfb4')
    # the window on the lane, open
    fr = box(14, 22, 47, 55); p.ink(fr, OAK, K, 2); w = box(17, 25, 44, 52); p.put(near(w), K); p.tone(w, ['dff2ee', 'c4e6e8', 'a4d2e0'], lambda x, y: (52 - y) / 9 - .6 + flat(x, y)); p.put(fill([(16, 44, 1), (26, 40), (36, 43), (45, 38, 1), (45, 53, 1), (16, 53, 1)]) & w, '9cc468'); p.put(fill([(16, 49, 1), (30, 46), (45, 49, 1), (45, 53, 1), (16, 53, 1)]) & w, '78a44e')
    house(p, 23, 48, 10, 6, 6, 3, ['fff0d0', 'f0d0a0', 'cc9c7c', '9c6c60'], ['f0906c', 'cc5c48', '9c4040', '6e2c38'], '8a5a4c', '5a3a34', True, None, True)
    p.put((box(30, 25, 31, 52) | box(17, 38, 44, 39)), OAK[2]); p.ink(box(11, 55, 50, 58), OAK, K, 1)
    # the board of tools
    b = box(64, 21, 144, 52); p.ink(b, OAK[1:], K, 2); boards(p, b, OAK, K, 10, down=False); chalk = 'f6dcb4'
    def tool(m, tones, wood=()):
        p.put(grow(m, 2) - grow(m) - near(b) & b, chalk); p.put(near(m), K); p.cel(m - set(wood), tones, 1); wood and p.cel(set(wood), ['f4cc90', 'cc9458', '94603c'], 1)
    h = box(77, 26, 87, 31); s = box(81, 30, 84, 44); tool(h | s, IRON, s)
    m = brush([(98, 26), (94, 34), (97, 47)], 1.6, 2, 2) | brush([(96, 26), (100, 34), (96, 47)], 1.6, 2, 2); tool(m, IRON)
    m = (oval(110, 32, 5.4, 6) - oval(110, 31, 2.8, 3.6)) - box(103, 35, 117, 40) | box(105, 32, 107, 37) | box(113, 32, 115, 37); tool(m, IRON); p.put({(106, 30), (113, 30), (106, 34), (113, 34)}, K)
    c = {(i, y) for y, r in enumerate(CAT.split('\n')) for i, ch in enumerate(r) if ch != '.'}; c = {(a * 2 + u + 121, b_ * 2 + v + 26) for a, b_ in c for u in (0, 1) for v in (0, 1)}; p.put((grow(c) - c) & b, chalk); p.put(c & b, OAK[2]); p.put(rim(c, 0, 1) & b, OAK[1])  # its place; it is not in it
    # the bench
    leg = OAK[1:]; [p.ink(box(x, 74, x + 8, 103), leg, K, 2) for x in (18, 160)]; p.ink(box(14, 93, 174, 97), leg, K, 1)
    under = box(27, 75, 159, 92); p.put(under, '4c3038'); p.put({q for q in under if q[1] < 79}, '38222e')
    top = box(6, 65, 182, 74); p.put(near(top), K); p.tone(box(6, 65, 182, 70), OAK, lambda x, y: .1 + max(0, x - 60) / 70 + flat(x / 3, y * 2) * .9 - .2); p.put(box(6, 70, 182, 74), OAK[2]); p.put(box(6, 65, 182, 66), OAK[0]); p.put({(x, 70) for x in range(6, 182)}, OAK[3]); p.put({(x, y) for x, y in box(6, 71, 182, 74) if (x * 3 + y * 17) % 41 < 8}, OAK[3])
    # under it: ingots, a bucket, a book that holds up nothing for once
    for x, y in ((34, 92), (44, 92), (39, 87)): p.ink(poly((x, y), (x + 1.4, y - 4), (x + 7.6, y - 4), (x + 9, y)), IRON, K, 1)
    bk = poly((60, 81), (76, 81), (74, 93), (62, 93)); p.ink(bk, OAK, K, 2); p.put({q for q in bk if q[1] in (84, 89)}, IRON[1]); p.put(box(61, 81, 76, 83), '8cc4d8'); p.put({(64, 81), (65, 81), (70, 82)}, 'ffffff')
    for x, c, h in ((90, ('f0826c', 'b84844', '782c3a'), 12), (95, ('f0cc7c', 'c8964a', '8a5c34'), 10), (100, ('8cc088', '58905c', '386048'), 13)): p.ink(box(x, 93 - h, x + 4, 93), c, K, 1); p.put(box(x, 93 - h + 2, x + 4, 93 - h + 3), BRASS[0])
    for x, c in ((114, ('c8acd8', '9470ac', '644878')), (124, ('f4dcac', 'd4ac74', '9c7450')), (134, ('a8d4a0', '70a470', '487050'))): jar(p, x, 93, 7, 9, c, K)
    # on it, the forge's half
    st = fill([(57, 65, 1), (58, 58), (85, 58), (86, 65, 1)]); p.ink(st, ['d8a06c', 'a86c48', '74463c', '4c2c34'], K, 2); p.put({q for q in st if q[1] in (67, 63) and q[0] % 5}, '74463c')
    an = fill([(59, 45, 1), (87, 45, 1), (87, 50, 1), (79, 52), (77, 55), (83, 58, 1), (61, 58, 1), (67, 55), (65, 52), (57, 50), (45, 45.6, 1)]); p.ink(an, IRON, K, 2); p.put(rim(an, 0, -1), 'e4e8f4')
    p.veil(oval(73, 43, 15, 9) - an, 'ff9c3c', .34); p.veil(oval(73, 43, 9, 5.4) - an, 'ffc45c', .4); bl = poly((63, 42), (83, 42), (87, 43.6), (83, 45), (63, 45)); p.put(near(bl), K); p.put(bl, 'ffae3c'); p.put({q for q in bl if q[0] > 73}, 'ffe88c'); p.put({q for q in bl if q[0] < 67}, 'e0643c'); hl = box(55, 42, 63, 45); p.ink(hl, OAK, K, 1)
    p.put({(81, 38), (86, 36), (77, 35), (90, 41), (70, 37)}, 'ffe88c')
    # and the brewer's
    mo = fill([(144, 55, 1), (160, 55, 1), (158, 61), (155, 65, 1), (149, 65, 1), (146, 61)]); ps = brush([(164, 44), (155, 55)], 3, 2.4, 2); p.ink(ps, ['fff4dc', 'e0ccb4', 'ac9490'], K, 1); p.ink(mo, ['f4ece4', 'd4c8cc', '9c90a4', '706880'], K, 2); p.put(box(144, 55, 160, 57), 'fffaf0'); p.put(box(146, 54, 156, 56), '7cb458'); p.put({(148, 53), (152, 53), (150, 53)}, 'a8d46c')
    bottle(p, 172, 65, 5, ['ffb0a0', 'e0584c', 'a4303c', '6c1c30'], K); bottle(p, 136, 65, 4, ['b8f0c4', '64bc80', '3c8060', '285848'], K, 3)
    # the plans, and what lies on them
    pl = poly((88, 67), (130, 67), (132, 70), (86, 70)); p.put(near(pl), K); p.put(pl, 'e4f0f4'); p.put({q for q in pl if q[1] == 68 and q[0] % 3}, '88a8c8'); r = oval(131, 67, 2.4, 3); p.ink(r, ['ffffff', 'dce8ee', 'a8bccc'], K, 1); p.rows(97, 56, SLEEPER, {'K': K, 'o': RUST[0], 'O': RUST[1], 'k': K, 'p': 'e0707a', 'w': RUST[2]})
    # the morning comes in across it all
    p.inks |= {OAK[0]}; p.veil({q for q in poly((47, 24), (47, 50), (118, 104), (164, 104)) & t if q[1] < 70} - box(64, 21, 144, 54), 'fff0b4', .26)
    p.over += [top | near(top)]; return end(p, t)

def storage():
    """Safe and weightless: the barrel keeps nothing down, not even the cat."""
    p, t, flat = begin(47); K = '1e1428'; p.inks = {K}
    W = ['c8f0dc', '94ccc0', '6c9ca4', '547488', '46546e', '383c58', '2a2a44']; p.tone(t, W, lambda x, y: 1.3 + math.hypot((x - 94) / 1.25, (y - 34) / 1.05) / 13 + flat(x, y) * .9 - .4)
    for j, y in enumerate(range(6, 84, 9)):   # a wall of field stones, seen where the light finds their edges
        for i, x in enumerate(range(-6 + j % 2 * 9, 190, 18)):
            a = rnd(i, j, 3) * 4; e = rim(fill([(x + 1, y + 2), (x + 6 + a, y), (x + 15, y + 1), (x + 16.6, y + 5), (x + 10, y + 8), (x + 2, y + 7)]), 1, 1); p.step({q for q in e if q[0] % 7} & t, W, 1)
    fl = box(0, 82, 188, 104) & t; F = ['e4e4bc', 'b8b494', '8c8478', '685e68', '4c4458', '383248', '282438']; floor(p, fl, F, lambda x, y: .9 + math.hypot((x - 94) / 1.9, (y - 84) * 1.3) / 12 + flat(x, y) * .8 - .4, 84)
    WD = ['e0b088', 'ac7858', '7c5048', '54343e', '38243a']
    # the stairs above, and what lives under them
    for i in range(7):
        x, y = 134 + i * 9, 62 - i * 10; m = box(x, y, 200, y + 3) & t; ri = box(x + 2, y + 3, x + 10, y + 11) & t; p.ink(ri, WD[1:], K, 1); p.ink(m, WD, K, 1)
    s = poly((132, 66), (200, -8), (200, 2), (140, 68)) & t; p.ink(s, WD[1:], K, 2)
    for i, (x, h, c) in enumerate(((158, 24, ('d8788c', 'a44c68', '703050')), (166, 30, ('e8c078', 'b88848', '805438')), (174, 22, ('7cacc8', '4c789c', '344c74')))): m = box(x, 90 - h, x + 7, 90) & t; p.ink(m, c, K, 2); e = oval(x + 3.5, 90 - h, 3.5, 2); p.ink(e, c, K, 1); p.put(oval(x + 3.5, 90 - h, 1.6, .9), c[2])
    # shelves of what will keep
    for y in (38, 62):
        m = box(8, y, 56, y + 3) & t; p.ink(m, WD, K, 1); p.ink(poly((50, y + 4), (54, y + 4), (50, y + 9)), WD[1:], K, 1)
    for x, f, w, h, c in ((13, 38, 8, 12, ('f8a878', 'd0644c', '903848')), (24, 38, 8, 9, ('f4dc8c', 'd0a04c', '906838')), (35, 38, 7, 13, ('b4dc94', '74a864', '4c7450')), (45, 38, 7, 8, ('d8b4dc', 'a078b4', '6c5088'))): jar(p, x, f, w, h, c, K)
    ch = fill([(12, 62, 1), (12, 55), (20, 51), (28, 54), (31, 62, 1)]); p.ink(ch, ['fff0a8', 'f0c45c', 'c08c40', '8c5c38'], K, 2); p.put(oval(18, 58, 1.8, 1.6) | oval(24, 57, 1.2, 1.2), 'c08c40'); [p.ink(oval(x, 58, 3.4, 3.6), ('ffa08c', 'd84c44', '982c3c'), K, 1) for x in (37, 45)]; p.put({(37, 53), (38, 53), (45, 53), (46, 53)}, '5c9450'); p.ink(oval(41.5, 53, 3.2, 3.2), ('ffa08c', 'd84c44', '982c3c'), K, 1)
    for x, w, h, c in ((10, 21, 20, ('f0d8ac', 'c8a478', '94705c', '644858')), (30, 19, 16, ('dcc4a4', 'b09070', '806458', '584454'))):
        m = fill([(x + 1, 93, 1), (x - 1, 93 - h * .5), (x + w * .34, 93 - h), (x + w * .66, 93 - h), (x + w + 1, 93 - h * .5), (x + w - 1, 93, 1)]); p.ink(m, c, K, 3); k = fill([(x + w * .5 - 4, 93 - h - 5, 1), (x + w * .5 + 4, 93 - h - 4, 1), (x + w * .5 + 2.4, 93 - h + 1), (x + w * .5 - 2.4, 93 - h + 1)]); p.ink(k, c, K, 1); p.put({(a, 93 - h) for a in range(round(x + w * .5 - 3), round(x + w * .5 + 3))}, 'd8584a')
    cr = box(120, 78, 146, 97); p.ink(cr, WD, K, 2); [p.put(box(120, y, 146, y + 1), WD[3]) for y in (84, 90)]; p.ink(line((122, 95), (144, 80)) | shift(line((122, 95), (144, 80)), 0, 1), WD, K, 1); p.put({(123 + i * 3, 77 - i % 2) for i in range(7)} | {(124 + i * 3, 76 - i % 3) for i in range(6)}, 'f0d078')
    # the barrel, its light, and all that is in it
    for r, k in ((44, .12), (32, .14), (21, .2)): p.veil((oval(94, 36, r, r * .92) | poly((94 - r * .5, 50), (94 + r * .5, 50), (108, 62), (80, 62))) & t, 'd4fff0', k)
    ba = fill([(75, 60, 1), (113, 60, 1), (118, 79), (112, 98, 1), (76, 98, 1), (70, 79)]); p.ink(ba, ['f0c08c', 'c08450', '8c5840', '5c3638'], K, 4)
    for a, k in ((-13, 1.35), (-6.5, 1.2), (0, 1), (6.5, 1.2), (13, 1.35)): p.put({(round(94 + a * (1 + .16 * math.sin((y - 60) / 38 * math.pi))), y) for y in range(60, 98)}, '6c4038', ba)
    for y in (65, 88):
        h = {(x, yy) for x, yy in ba if y <= yy - (3 - ((x - 94) / 22) ** 2 * 3) < y + 4}; p.put(near(h) & ba, K); p.put(h, IRON[1]); p.put({q for q in h if q[0] < 84}, IRON[0]); p.put({q for q in h if q[0] > 106}, IRON[2]); p.put({(80, y + 3), (94, y + 5), (108, y + 3)}, 'eef4fc')
    mo = oval(94, 60, 19.5, 5); p.put(near(mo), K); p.put(mo, 'd8a068'); p.put(rim(mo, 0, -1), 'ffe0b0'); i = oval(94, 60.2, 17, 3.6); p.put(near(i), K); p.tone(i, ['ffffff', 'e0fff4', 'a8ecd8'], lambda x, y: math.hypot(x - 94, (y - 60) * 4) / 7)
    a = p.inks; p.inks = set(); p.veil(rim(ba, 0, -1) | {q for q in ba if q[1] < 63}, 'c8fff0', .4); p.inks = a
    # afloat
    sw = fill(turn([(-1.6, -20, 1), (0, -23, 1), (1.6, -20, 1), (1.6, 0, 1), (-1.6, 0, 1)], 38, (66, 40))); p.ink(sw, ('f4faff', 'bcd0e4', '7c90b4'), K, 1); gu = fill(turn([(-5, 0, 1), (5, 0, 1), (5, 2, 1), (-5, 2, 1)], 38, (66, 40))); p.ink(gu, BRASS, K, 1); gr = fill(turn([(-1, 2, 1), (1, 2, 1), (1, 7, 1), (-1, 7, 1)], 38, (66, 40))); p.ink(gr, ('c8644c', '94404c', '642c40'), K, 1)
    bo = fill([(118, 24, 1), (126, 26, 1), (124, 34), (130, 40), (128, 44, 1), (115, 40, 1)]); p.ink(bo, ('e0a068', 'b06c44', '7c4438', '502c34'), K, 2); p.put({q for q in bo if q[1] == 28}, 'f4dcac'); p.put(rim(bo, 0, 1), '502c34')
    g = bottle(p, 92, 53, 4.4, ['ffb8c8', 'e4587c', 'a83060', '6c2048'], K, 3); ap = oval(109, 48, 4, 4); p.ink(ap, ('ffb090', 'e05444', 'a02c3c'), K, 2); p.put({(109, 42), (110, 42)}, '5c3a34'); p.put({(111, 42), (112, 41), (112, 42)}, '7cbc58')
    p.rows(74, 44, ['KKKKKKKKK', 'KvvvvvvwK', 'KvyyvvvwK', 'KvyyvvvwK', 'KvvvvvvwK', 'KVVVVVVwK', 'KKKKKKKKK'], {'K': K, 'v': 'a878cc', 'V': '6c4894', 'w': 'fff8e4', 'y': 'ffd870'}); coin(p, 107, 35, 3, 1.6, K); coin(p, 76, 12, 3, 1.6, K)
    p.rows(84, 14, ['.K....K..........KKK.', 'KoK..KoK........KoOK.', 'KooKKooK.........KoK.', 'KooooooOKKKKKKKKKKoK.', 'KKKooKKooOooOooOoooK.', 'KooppoooooOooOooooK..', 'KwwwwwoooooooooooOK..', '.KKwwwwooooooooOOOK..', '...KKwwwwwwwwwwwKK...', '...KoKwKKKKKKKoKwK...', '...KoKwK.....KoKwK...', '...KwKwK.....KwKwK...', '....K.K.......K.K....'], {'K': K, 'o': 'fcb868', 'O': 'dc7c3c', 'p': 'e0707a', 'w': 'fff6e4'})
    for x, y in ((71, 20), (118, 53), (110, 13), (72, 54), (128, 50), (60, 24)): p.put({(x, y)}, 'ffffff'); p.put(near({(x, y)}) - set(q for q in p.px if p.px[q] == K), 'b8f0e0')
    p.over += [ba | near(ba)]; return end(p, t, 'a4b0c4')

WATCHER = """
..KK......KK..
..KoK....KoK..
.KoooKKKKoooK.
.KooooooooooK.
.KooOooooOooK.
.KoooooooooooK
.KooooooooooOK
..KooooooooOK.
.KoooooooooOOK
KoooOoooooOooK
KooooooooooooK
KooOoooooooOOK
KooooooooooooK
KoooooooooooOK
.KooooooooooOKKK
.KwooooooowOoooK
..KKKKKKKKKKKKK.""".strip('\n')

def trophies():
    """The mantel by the evening's fire, a brass plate for each of seven. The cat has a trophy of its own, and has stood it where it can see it."""
    p, t, flat = begin(58); K = '24101c'; p.inks = {K}
    W = ['ffc47c', 'e8945c', 'c06c50', '92504c', '683a48', '482a3e', '301e34']; p.tone(t, W, lambda x, y: .5 + math.hypot((x - 94) / 1.6, (y - 88) / 1.2) / 15 + flat(x, y) * .9 - .4); boards(p, {q for q in t if q[1] < 84}, W, K, 12)
    p.step(box(0, 12, 188, 13) & t, W, 1); p.step(box(0, 13, 188, 14) & t, W, -1)
    fl = {q for q in t if q[1] >= 84}; floor(p, fl, ['ffd89c', 'f0a868', 'c47c54', '925448', '663a40', '442838', '2c1a2c'], lambda x, y: .2 + math.hypot((x - 94) / 2, (y - 90) * 1.5) / 11 + flat(x, y) * .8 - .3, 86)
    ST = ['f8dcb8', 'd8a88c', 'a87c78', '785868', '503c54', '342840']
    # the chimney's breast, stone by stone
    su = box(44, 75, 144, 100); p.put(near(su), K); p.put(su, ST[3])
    for j, y in enumerate(range(75, 100, 6)):
        for i, x in enumerate(range(38 + j % 2 * 6, 150, 12)):
            m = {(a, b) for a, b in box(x + 1, y + 1, x + 12, y + 6) if (a, b) in su} - {(x + 1, y + 1), (x + 11, y + 1), (x + 1, y + 5), (x + 11, y + 5)}; k = min(3, int(abs(x + 6 - 94) / 17)); p.cel(m, ST[k:k + 4] if k < 3 else ST[2:], 2, (1 if x < 88 else -1, 1))
    op = fill([(64, 101, 1), (64, 88), (72, 81), (94, 79), (116, 81), (124, 88), (124, 101, 1)]); p.put(near(op) | near(grow(op)), K); p.tone(op, ['fff0a8', 'ffc85c', 'f0863c', 'b04a34', '702c34', '401c2c'], lambda x, y: math.hypot((x - 94) / 1.35, (y - 97) / 1.2) / 5 + flat(x, y) - .3)
    for a, h, w in ((-13, 9, 5), (12, 10, 5), (-6, 14, 7), (6, 13, 7), (0, 17, 8)): m = fill([(94 + a - w * .5, 99, 1), (94 + a - w * .56, 95), (94 + a - w * .1, 99 - h * .6), (94 + a + (a % 3 - 1), 99 - h, 1), (94 + a + w * .3, 99 - h * .55), (94 + a + w * .55, 95), (94 + a + w * .5, 99, 1)]); p.put(m, 'ff9c3c'); p.put(shrink(m), 'ffdc6c'); p.put({q for q in shrink(m, 2) if q[1] > 90}, 'fffbd0')
    for a, b, r in ((78, 100, 0), (92, 98, 0)): m = brush([(a, b), (a + 18, b - 2)], 4, 4, 4); p.ink(m, ('c87848', '7c4038', '4c2430'), K, 1); e = oval(a, b, 2, 2.2); p.ink(e, ('ffd894', 'e8a060', 'b06c44'), K, 1)
    # the mantel and the shelf over it, a plate under each place
    WD = ['ffd094', 'd8945c', 'a4644a', '6e4040', '482a38']
    for x0, x1, y, h in ((34, 154, 70, 5), (48, 140, 40, 4)):
        for a in (x0 + 9, x1 - 14): c = fill([(a, y + h, 1), (a + 5, y + h, 1), (a + 5, y + h + 8), (a + 2, y + h + 5), (a, y + h + 3)]); y < 50 and p.ink(c, WD[1:], K, 1)
        m = box(x0, y, x1, y + h); p.put(near(m), K); p.put(m, WD[2]); p.put(box(x0, y, x1, y + 1), WD[1]); p.put(rim(m, 0, 1), WD[0]); p.put({q for q in m if (q[0] * 3 + q[1] * 19) % 43 < 8 and q[1] not in (y, y + h - 1)}, WD[3])
    for x, y in ((66, 40), (94, 40), (122, 40), (52, 70), (80, 70), (108, 70), (136, 70)): m = box(x - 4, y + 1, x + 4, y + 3 + (y > 50)); p.put(m, BRASS[1]); p.put(rim(m, 0, 1), BRASS[0]); p.put(rim(m, 0, -1), BRASS[2]); p.put({(x - 4, y + 1), (x + 3, y + 1)}, BRASS[3])
    # candles, and what the light does round them
    for x, y, h in ((53, 40, 7), (135, 40, 5), (42, 70, 7)):
        for r, k in ((9, .16), (5, .24)): p.veil(oval(x + .5, y - h - 3, r, r) & t, 'ffc45c', k)
        m = box(x - 1, y - h, x + 2, y - 1); p.ink(m, ('fffaec', 'f4e0c4', 'c8a498'), K, 1); p.ink(box(x - 3, y - 1, x + 4, y), BRASS, K, 1); p.put({(x, y - h - 1)}, K); p.put({(x, y - h - 2), (x, y - h - 3), (x - 1, y - h - 2), (x + 1, y - h - 2), (x, y - h - 4)}, 'ffdc6c'); p.put({(x, y - h - 2)}, 'fffbe0')
    v = fill([(145, 70, 1), (144, 66), (147, 62, 1), (151, 62, 1), (154, 66), (152, 70, 1)]) ; p.rows(142, 48, ['..KK...KK..', '.KpppKKppK.', '.KpypKpypK.', '..KpKKKppK.', '..KgKpKKK..', 'KKKgKppK...', 'KbbKgKpK...', '.KKKgKgK...', '...KggK....', '...KggK....', '...KKgK....', '....KgK....', '....KgK....', '....KgK....'], {'K': K, 'p': 'f0a888', 'y': 'ffe08c', 'g': '9c9c5c', 'b': 'a8b46c'}); p.ink(v, ('b4dce0', '6ca4b4', '447488', '305064'), K, 2)
    # his chair, and the road hung up beside it
    RED_ = ['f07c64', 'b84850', '883448', '582440']; [p.ink(box(x, 96, x + 3, 100), WD[1:], K, 1) for x in (8, 35)]
    bk = fill([(9, 92, 1), (8, 66), (11, 57), (23, 53), (34, 57), (37, 66), (36, 92, 1)]); p.ink(bk, RED_, K, 3, (1, 1)); [p.put({(x, y), (x + 1, y)}, RED_[3]) or p.put({(x, y - 1)}, RED_[0]) for x, y in ((16, 63), (23, 61), (30, 63), (19, 70), (27, 70))]
    th = fill([(7, 66, 1), (9, 57), (15, 53), (20, 54, 1), (21, 78, 1), (8, 79, 1)]); p.ink(th, ['a8d0dc', '6c98b8', '486c94', '344c74'], K, 2, (1, 0)); p.put({q for q in th if q[1] in (62, 63, 71, 72)}, 'f4dcac'); p.put({(x, 80) for x in range(8, 21, 2)}, 'f4dcac')
    se = box(11, 80, 35, 88); p.ink(se, ['ffa07c', 'd8605c', 'a04450', '702c42'], K, 2, (1, -1)); ba = box(9, 88, 37, 96); p.ink(ba, RED_, K, 2, (1, -1))
    for x in (5, 33): m = fill([(x, 96, 1), (x, 80), (x + 3.5, 76.4), (x + 7, 80), (x + 7, 96, 1)]); p.ink(m, RED_, K, 2, (1, -1)); p.put(oval(x + 3.5, 80.4, 1.8, 1.8), RED_[3])
    p.ink(box(158, 24, 184, 27) & t, WD[1:], K, 1); [p.ink(box(x, 27, x + 2, 30), BRASS, K, 1) for x in (164, 176)]
    ha = fill([(155, 37, 1), (160, 35), (162, 29), (169, 28), (171, 34), (175, 37, 1), (165, 39)]); p.ink(ha, ['e0a868', 'a87048', '784a40', '503038'], K, 2, (-1, 1)); p.put({q for q in ha if q[1] in (34,)}, 'd8504a')
    p.put(line((177, 30), (170, 46)) | line((177, 30), (182, 46)), '784a40'); sa = fill([(167, 46, 1), (184, 46, 1), (183, 58), (175, 60), (168, 58)]) & t; p.ink(sa, ['f0b478', 'b87850', '845044', '5c343c'], K, 2, (-1, 1)); fp = fill([(167, 46, 1), (184, 46, 1), (182, 53), (175, 55), (169, 53)]) & t; p.put(near(fp) & sa, K); p.put({(175, 54), (176, 54), (175, 55), (176, 55)}, BRASS[0])
    for x in (150, 162): bo = fill([(x, 81, 1), (x + 6, 81, 1), (x + 6, 88), (x + 11, 91), (x + 10, 95, 1), (x, 95, 1)]); p.ink(bo, ['e09c64', 'a4644a', '704044', '4a2a38'], K, 2, (-1, 0)); p.put(box(x, 81, x + 6, 82), 'f4d4a8'); p.put(box(x, 94, x + 10, 95), '4a2a38')
    for x, y in ((158, 78), (166, 77)): p.veil(brush([(x, y), (x + 2, y - 4), (x - 1, y - 8), (x + 1, y - 12)], 1.6, 2, 1) & t, 'fff0dc', .4)
    # the cat's: a fine perch, taken in the spring; and the cat, who never tires of it
    p.ink(box(124, 91, 142, 97), WD, K, 1); p.put(box(130, 93, 136, 95), BRASS[1]); p.rows(125, 81, ['.........KK.......', 'KK..K.K.KwwKK.....', 'KwK.KwKwKwwwwK....', '.KwKwKwKwwwKwK....', '.KwwwwwwwwwwwK....', '.KwKwKwKwwwwK.....', 'KwK.KwKwKwwK......', 'KK..K.K.KKK.......', '.....KK...........', '.....KK...........'], {'K': K, 'w': 'fff4dc'})
    rg = oval(92, 101.4, 25, 3.4); p.put(near(rg), K); p.tone(rg, ['e8705c', 'b84850', '7c3048'], lambda x, y: (y - 98) / 2.4); p.put({q for q in rg if q in rim(shrink(rg), 0, -1)}, 'f8c878')
    p.rows(82, 86, WATCHER, {'K': K, 'o': 'c06a38', 'O': '843c30', 'w': 'f0c8a0'}); c = {(82 + i, 86 + j) for j, r in enumerate(WATCHER.split('\n')) for i, h in enumerate(r) if h in 'oO'}; p.put(rim(c, 0, -1), 'ffd884'); p.put(rim(c, 1, 0) | rim(c, -1, 0), 'f8a854')
    p.over += [rg | near(rg), c | near(c)]; return end(p, t, 'b08a8c')

def nook():
    """Two of a brew, and the one better: night, a still, one drop on its way; somebody is counting them."""
    p, t, flat = begin(66); K = '140f2c'; p.inks = {K}
    W = ['ffd8b0', 'f0a0a0', 'b878ac', '7c60ac', '54509c', '3c407c', '2a2f62', '1e2048']; p.tone(t, W, lambda x, y: .7 + math.hypot((x - 94) / 1.3, (y - 56) / 1.05) / 11.5 + flat(x, y) * .9 - .4)
    for j, y in enumerate(range(4, 82, 9)):
        for i, x in enumerate(range(-6 + j % 2 * 9, 190, 18)): a = rnd(i, j, 8) * 4; e = rim(fill([(x + 1, y + 2), (x + 6 + a, y), (x + 15, y + 1), (x + 16.6, y + 5), (x + 10, y + 8), (x + 2, y + 7)]), 1, 1); p.step({q for q in e if q[0] % 7} & t, W, 1)
    # the round window: the moon, the mountain, one lamp nobody else has noticed
    fr = oval(29, 30, 16, 16); w = oval(29, 30, 12.6, 12.6); p.ink(fr, ['a89cd4', '746cac', '504c88', '383766'], K, 2, (1, 1)); p.put(near(w), K); p.tone(w, ['2a3878', '3c50a0', '5a74c4', '86a0e0'], lambda x, y: (y - 18) / 7 + flat(x, y) - .4); p.put(fill([(14, 44, 1), (24, 31), (29, 26, 1), (36, 34), (44, 42, 1)]) & w, '232a5c'); p.put(poly((26, 29), (29, 26), (32, 30), (29, 29)) & w, 'c8d8ff'); p.put(oval(22, 24, 3.4, 3.4), 'fff8dc'); p.put(oval(23.4, 23, 2.6, 2.6), '4660b0'); p.put({(33, 21), (37, 27), (28, 20)}, 'e8f0ff'); p.put({(34, 35)}, 'ffd060'); p.veil(near({(34, 35)}), 'ffb040', .5); p.put((box(29, 18, 30, 43) | box(16, 30, 42, 31)) & w, '504c88')
    p.veil(poly((40, 34), (18, 46), (52, 82), (78, 82)) & t - fr, 'a8c0ff', .14)
    # jars on the shelf at the right, and what hangs over them
    m = box(134, 42, 182, 45) & t; WD = ['f0a88c', 'a86c78', '744c6c', '4c3658', '342846']; p.ink(m, WD, K, 1); p.ink(poly((138, 46), (143, 46), (138, 52)), WD[1:], K, 1)
    for x, w_, h, c in ((137, 7, 11, ('e8b0d0', 'a86ca8', '6c4888')), (147, 8, 8, ('a8d8d0', '5c9cac', '3c6c8c')), (158, 7, 13, ('f0c898', 'b8846c', '7c586c')), (168, 8, 9, ('b4b8f0', '7478c0', '4c5090'))): jar(p, x, 42, w_, h, c, K)
    for x, cs in ((77, ('8cb4a0', '50807c', '34566a')), (111, ('c898c8', '885c9c', '5c4078'))): m = fill([(x, 5, 1), (x - 3, 11), (x - 4, 18), (x, 16), (x + 4, 18), (x + 3, 11)]) & t; p.ink(m, cs, K, 2)
    # the light of it
    for r, k in ((40, .1), (28, .14), (18, .2)): p.veil(oval(94, 60, r, r * .95) & t, 'ffb890', k)
    # copper: over from each side, and down to the one in the middle
    CU = ['ffe0b0', 'f0a068', 'b8644c', '7c3c44', '4c2438']
    for s_ in (-1, 1):
        q = brush([(94 + s_ * 43, 50), (94 + s_ * 43, 30), (94 + s_ * 33, 19), (94 + s_ * 22, 26), (94 + s_ * 20, 38), (94 + s_ * 11, 41)], 4, 4, 4); p.put(near(q), K); p.cel(q, CU, 1, (-s_, 1))
    bo = fill([(82, 44, 1), (81, 32), (86, 24), (94, 21), (102, 24), (107, 32), (106, 44, 1), (97, 48, 1), (91, 48, 1)]); p.ink(bo, CU, K, 4, (-1, -1)); p.put(rim(bo, 0, 1), CU[1]); p.put(box(81, 34, 108, 35) & bo, CU[3]); p.put(box(81, 35, 108, 36) & bo, CU[0]); [p.put({(x, 37)}, CU[3]) for x in (84, 89, 94, 99, 104)]; fn = oval(94, 18.6, 3, 2.6); p.ink(fn, CU, K, 1); p.ink(box(92, 47, 96, 51), CU, K, 1)
    g = oval(94, 29.6, 3.4, 3.4); p.put(near(g), CU[4]); p.put(g, 'fff4dc'); p.put(line((94, 30), (96, 28)), 'c03c3c')
    # the table
    tb = box(10, 80, 178, 86); p.put(near(tb), K); p.tone(tb, ['ffd4a4', 'e89c80', 'b06c74', '744c70', '4c3860', '352a4c'], lambda x, y: .3 + abs(x - 94) / 17 + (y > 83) + flat(x / 3, y * 2) * .8 - .3); p.put({q for q in tb if q[1] == 80 and abs(q[0] - 94) < 44}, 'ffe4bc'); fr2 = {q for q in box(16, 87, 172, 104) & t}; p.tone(fr2, ['a4647c', '744c70', '4c3860', '352a4c', '241d3c'], lambda x, y: .4 + abs(x - 94) / 19 + (y - 87) / 9); boards(p, fr2, ['a4647c', '744c70', '4c3860', '352a4c', '241d3c'], K, 14); p.put({(x, 87) for x in range(16, 172)} & fr2, K)
    # the two that go in, over their little flames
    RD = ['ffb4b0', 'e85c6c', 'a83458', '6c2050']
    for x in (51, 137):
        p.veil(oval(x, 74, 9, 7), '88b0ff', .22); f = fill([(x - 2.4, 77, 1), (x - 2.6, 74), (x, 69.6, 1), (x + 2.6, 74), (x + 2.4, 77, 1)]); p.put(near(f) - box(0, 77, 188, 99), '4468d8'); p.put(f, '9cc8ff'); p.put(oval(x, 75.4, 1.2, 1.8), 'ffffff'); p.ink(box(x - 4, 77, x + 5, 80), BRASS, K, 1)
        for a in (-9, 8): p.put(box(x + a, 67, x + a + 2, 80), K); p.put(box(x + a + (a < 0), 67, x + a + 1 + (a < 0), 80), IRON[1])
        p.put(box(x - 10, 66, x + 11, 68), K); bottle(p, x + .5, 66, 6.4, RD, K, 3, .55, CU[1]); [p.put({q}, 'ffe0dc') for q in ((x - 1, 62), (x + 3, 60), (x + 1, 58))]
    # and the one that comes out: twice as red, and lit
    B = ['fff4d0', 'ffb884', 'f0586c', 'b42c58']; gl = oval(94, 68.6, 12, 11.4) & box(0, 0, 188, 80); nk = box(91, 53, 98, 60); al = gl | nk; p.put(near(al), K); p.put(al, 'e4e4f8'); p.put(rim(al, 1, 0), 'a8acd8'); lq = {q for q in gl if q[1] > 64}; p.tone(lq, B, lambda x, y: math.hypot(x - 94, (y - 74) * 1.3) / 4.4 - .2); p.put({q for q in lq if q[1] == 65}, 'ffe4d0'); p.put({(86, 63), (85, 64), (85, 65), (87, 62), (85, 66)}, 'ffffff'); p.put({(90, 71), (98, 69), (96, 76)}, 'ffffff'); p.ink(box(90, 52, 99, 54), ('ffffff', 'e4e4f8', 'a8acd8'), K, 1); p.put(box(92, 52, 97, 54), K)
    p.put({(94, 55), (94, 56), (93, 57), (94, 57), (95, 57), (93, 58), (94, 58), (95, 58)}, 'ff5c70'); p.put({(93, 57)}, 'ffe4e0')
    for x, y in ((78, 56), (112, 58), (75, 70), (114, 72), (81, 47)): p.put(near({(x, y)}), 'ffb884'); p.put({(x, y)}, 'ffffff')
    # who counts the drops
    p.rows(63, 67, ['.KK.....KK..', '.KoK...KoK..', '.KooKKKooK..', 'KoooOoOoooK.', 'KowwoooWWoK.', 'KowKKowKKoK.', 'KowKKowKKoK.', 'KoowopowooK.', '.KowwwwwoKK.', 'KKKwKKKwKKK.', 'KwwwK.KwwwK.', 'KwKwK.KwKwK.', '.KKK...KKK..'], {'K': K, 'o': 'f0985c', 'O': 'b85c48', 'w': 'fff0d8', 'W': 'fff0d8', 'p': 'e8708c'})
    # the book it is written in, and the light one reads it by
    pg = poly((150, 78), (152, 70), (163, 72), (174, 70), (176, 78), (163, 80)) & grow(t); p.ink(pg, ['ffe8c8', 'd8b4b4', '9c84a8'], K, 1); p.put(line((163, 72), (163, 79)), K); [p.put(box(x, y, x + 7, y + 1) & pg, '8c6c94') for x in (154, 166) for y in (73, 75, 77)]
    for r, k in ((8, .16), (4.6, .24)): p.veil(oval(26, 66, r, r), 'ffc45c', k)
    p.ink(box(24, 70, 28, 79), ('fff4e0', 'd8c0cc', '9488b0'), K, 1); p.ink(box(21, 79, 31, 80), BRASS, K, 1); p.put({(25, 69), (26, 69)}, K); p.put({(25, 68), (26, 68), (25, 67), (26, 67), (26, 66), (25, 66), (26, 65)}, 'ffdc6c'); p.put({(25, 68), (26, 67)}, 'fffbe0'); p.put({(28, 73), (28, 74), (28, 75)}, 'fff4e0')
    p.over += [tb | near(tb)]; return end(p, t, '9c98c4')

if __name__ == '__main__':
    for n in sys.argv[1:] or ['workbench', 'storage', 'trophies', 'nook']: globals()[n]().image().save(os.path.join(OUT, n + '.png'))
