"""Where the village's business is done, 188 x 104 each: Mirelle's counting table (its coins higher each time), the bounty
board on the square. `python places.py [bank_0 .. bank_3 bounties]` paints them into art/."""
import os, sys
from ink import *
from town import *
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../assets/ui/book/ledger')
BRASS, OAK, IRON = ['fff2b0', 'f0c060', 'bc8038', '7e4c2a', '4c2c24'], ['f4c084', 'cc8650', '98593a', '6a3a30', '44242a'], ['b4bacc', '7c82a0', '50547a', '343654']

SLEEPER = """
.......KKKKKKK......
..KK.KKoooOoooKK....
.KoKKoooOoooOoooK...
.KooooooOoooOoooOK..
KoooooKooooooooooOK.
KkkoookKooooooooooK.
KoopooooKoooooooOOK.
.KwwwoooKooooooOOKoK
..KKKwwwwKOOOOOOKooK
....KKKKKKooooooooK.
.........KKKKKKKKK..""".strip('\n')

def coin(p, x, y, w=5, h=2.2, K=INK):
    """A coin flat on the table, its thickness under it."""
    top = oval(x, y, w, h); side = shift(top, 0, 1) | shift(top, 0, 2); p.put(near(side | top), K); p.put(side, BRASS[2]); p.put({q for q in side if q[0] < x - w * .3}, BRASS[1]); p.put({q for q in side if q[0] > x + w * .5}, BRASS[3]); p.put(top, BRASS[1]); p.put(rim(top, -1, -1), BRASS[0]); p.put(oval(x + .5, y, w * .45, h * .4), BRASS[2])

def stack(p, x, foot, n, seed, K=INK, w=5):
    """`n` coins, none quite on the last."""
    at = [(x + round((rnd(seed, i) - .5) * 1.7), foot - 2 - i * 3) for i in range(n)]
    m = set().union(*(oval(a, b, w, 2.2) | shift(oval(a, b, w, 2.2), 0, 1) | shift(oval(a, b, w, 2.2), 0, 2) for a, b in at)); p.put(near(m), K)
    for a, b in at:
        top = oval(a, b, w, 2.2); s = shift(top, 0, 1) | shift(top, 0, 2); p.put(s, BRASS[2]); p.put({q for q in s if q[0] < a - w * .35}, BRASS[1]); p.put({q for q in s if q[0] > a + w * .5}, BRASS[3]); p.put(rim(s, 0, 1), BRASS[3]); p.put(top, BRASS[1])
    a, b = at[-1]; top = oval(a, b, w, 2.2); p.put(rim(top, -1, -1) | rim(top, 0, -1), BRASS[0]); p.put(oval(a + .5, b + .3, w * .45, .9), BRASS[2])

def bank(level):
    """Scales, strongbox, abacus, and her hand with one coin more: idle gold is lazy gold."""
    p = Plate(); p.over = []; t = p.torn(21, 11); n = noise(15, 21); flat = lambda x, y: n(x * .4, y * 1.8); K = '24131e'; p.inks = {K}
    W = ['8ec4a4', '64a490', '478678', '346a66', '285054', '1f3a44']; p.tone(t, W, lambda x, y: 1.5 + math.hypot((x - 34) / 1.5, y - 34) / 23 + flat(x, y) * 1.1 - .6)
    for x in range(6, 188, 13):   # the paper on her wall: little sheaves
        for y in range(8 + x // 13 % 2 * 7, 80, 14):
            for q in ((x, y), (x, y + 1), (x - 1, y - 1), (x + 1, y - 1), (x, y + 2)):
                if p.px.get(q) in W[:5]: p.px[q] = W[W.index(p.px[q]) + 1]
    # the window, and the caravan out on the road
    w = fill([(16, 46, 1), (16, 20, 1), (20, 11), (31, 7), (42, 11), (46, 20, 1), (46, 46, 1)]); fr = grow(w, 3); p.put(near(fr), K); p.cel(fr, OAK, 2); p.put(near(w), K); p.tone(w, ['fff8dc', 'ffeebc', 'ffe0a0', 'f8c88c'], lambda x, y: (y - 6) / 10 + flat(x, y) - .4)
    p.put(fill([(16, 34, 1), (24, 31), (34, 33), (46, 29, 1), (46, 47, 1), (16, 47, 1)]) & w, 'a9c878'); p.put(fill([(16, 40, 1), (28, 37), (46, 39, 1), (46, 47, 1), (16, 47, 1)]) & w, '86aa5c'); p.put(brush([(14, 45), (28, 42), (48, 36)], 4, 3, 2) & w, 'f0d8a0')
    if level: p.rows(26, 32, ['..KKKKK....', '.KWwwwwK...', '.KWWwwwKKK.', 'KKBBBBBKhhK', 'KBbbbbbhhhK', '.KoKKoKhKhK', '..K..K.K.K.'], {'K': '5a3a34', 'W': 'fffaf0', 'w': 'e6d2b8', 'B': 'b8703c', 'b': '8f5230', 'h': '7a4e3a', 'o': 'e8b85a'})
    p.put(box(30, 7, 32, 47) & w | box(16, 24, 47, 26) & w, OAK[2]); p.put(box(30, 7, 31, 47) & w, OAK[1]); s = box(11, 48, 52, 52); p.ink(s, OAK, K, 2)
    # her ledgers, one a year
    sh = box(125, 35, 184, 38); p.ink(sh & t, OAK, K, 1); x = 128; i = 0
    while x < 178:
        a, h = 4 + round(rnd(i, 3) * 3), 15 + round(rnd(i, 4) * 6); c = (['e8826a', 'b04a44', '7c2e3a'], ['f0cc7c', 'c8964a', '8a5c34'], ['8ab4d8', '5078b0', '34507e'], ['c8a4d4', '8c64a4', '5c3f74'], ['a8d08a', '6c9c58', '446a48'])[(i * 2 + 3) % 5]
        if i != 5: b = box(x, 34 - h, x + a, 34) & t; p.ink(b, c, K, 1); p.put({q for q in b if q[1] in (34 - h + 3, 31)}, BRASS[1])
        else: b = poly((x - 1, 33), (x + 5, 14), (x + 9, 15), (x + 4, 34)) & t; p.ink(b, c, K, 1); a = 9
        x += a + 1; i += 1
    # the table goes on past the paint
    tb = poly((-1, 74), (189, 74), (189, 88), (-1, 88)); fr = box(3, 88, 185, 100); tb = {q for q in tb if q in t or 2 < q[0] < 185}; p.put(near(tb | fr), K); p.tone(tb, OAK, lambda x, y: .7 + math.hypot((x - 30) / 3, (y - 78)) / 17 + flat(x / 3, y * 2) * 1.1 - .3); p.put(rim(tb, 0, -1), OAK[0]); p.cel(fr, OAK[1:], 3); p.put(box(3, 88, 185, 89), K); p.put({q for q in fr if (q[0] * 3 + q[1] * 17) % 41 < 9 and q[1] % 4 == 1}, OAK[3])
    d = box(66, 91, 122, 99); p.put(near(d), OAK[4]); p.put(d, OAK[2]); p.put(rim(d, 0, -1), OAK[1]); r = oval(94, 95, 5, 2.6) - oval(94, 94, 3, 1.4); p.put(near(r), K); p.put(r, BRASS[1]); p.over += [tb, fr, near(tb | fr)]
    p.step(poly((20, 74), (58, 74), (84, 88), (34, 88)) & tb, OAK, -1)
    # the strongbox: shut, ajar, open, and not to be shut again
    x0, x1, y0, y1 = 134, 176, 54, 82; b = box(x0, y0, x1, y1); p.ink(b, ['a8745c', '7a4c44', '583438', '3c232e'], K, 4)
    for a in (x0, x0 + 13, x1 - 17, x1 - 4): p.ink(box(a, y0, a + 4, y1), IRON, K, 1); p.put({(a + 1, y0 + 3), (a + 1, y1 - 4)}, 'e4e8f4')
    p.ink(box(x0, y1 - 4, x1, y1), IRON, K, 1); lk = box(151, 58, 160, 68); up = (0, 5, 12, 14)[level]
    if up:
        ins = box(x0 + 1, y0 - 5 - up, x1 - 1, y0 + 1); p.put(near(ins), K); p.put(ins, '3a2030'); p.put(box(x0 + 1, y0 - 5 - up, x1 - 1, y0 - 3 - up), '583438'); cs = [(x0 + 4 + i * 5, y0 - 1 - (rnd(i, 9) * (level * 1.4))) for i in range(8)]
        if level > 1:
            hp = fill([(x0 + 1, y0 + 2, 1), (x0 + 6, y0 - 4 - level), (x0 + 20, y0 - 8 - level * 2), (x1 - 8, y0 - 5 - level), (x1 - 1, y0 + 2, 1)]); heap(p, hp, 5, K)
        else:
            for a, c in cs: coin(p, a, c - 1, 3.6, 1.6, K)
        ld = fill([(x0 - 1, y0 - 4 - up, 1), (x0, y0 - 14 - up, 1), (x0 + 8, y0 - 20 - up), (x1 - 8, y0 - 20 - up), (x1, y0 - 14 - up, 1), (x1 + 1, y0 - 4 - up, 1)])
        if level == 1: ld = {q for q in ld if q[1] > y0 - 20}
        under = dict(p.px); p.ink(ld, ['a8745c', '7a4c44', '583438', '3c232e'], K, 4)
        for a in (x0, x0 + 13, x1 - 17, x1 - 4): m = box(a, 0, a + 4, 99) & ld; p.put(near(m) & ld, K); p.put(m, IRON[1]); p.put(rim(m, -1, 0), IRON[0]); p.put(rim(m, 1, 0), IRON[2])
        p.put(rim(ld, 0, -1), 'c8967c')
        if level > 1: heap(p, hp, 5, K)
    else:
        ld = fill([(x0 - 1, y0, 1), (x0, y0 - 6), (x0 + 6, y0 - 11), (x1 - 6, y0 - 11), (x1, y0 - 6), (x1 + 1, y0, 1)]); p.ink(ld, ['a8745c', '7a4c44', '583438', '3c232e'], K, 4)
        for a in (x0, x0 + 13, x1 - 17, x1 - 4): m = box(a, 0, a + 4, 99) & ld; p.put(near(m) & ld, K); p.put(m, IRON[1]); p.put(rim(m, -1, 0), IRON[0]); p.put(rim(m, 1, 0), IRON[2])
        p.put(rim(ld, 0, -1), 'c8967c')
    p.ink(lk, BRASS, K, 1); p.put({(155, 62), (155, 63), (156, 62), (156, 63), (155, 64), (155, 65)}, K)
    # the abacus: she has never needed it; she likes the noise
    f = box(20, 50, 58, 80); p.put(near(f), K); p.cel(f, OAK, 1); inn = box(23, 53, 55, 77); p.put(inn, '4a7a72'); p.put(near(inn) & f, K)
    for j in range(5):
        y = 55 + j * 5; p.put(box(23, y, 55, y + 1), 'e6d2b0'); c = (['ffa98c', 'd8584a', '943440'], ['fff0b0', 'e8b04a', 'a8703a'], ['b4dcf0', '5f98c8', '3c6294'])[j % 3]; k = (level * 2 + j * 3 + (j == 2)) % 6
        for i in range(6): a = 24 + i * 4 + (0 if i < k else 7); m = box(a, y - 1, a + 3, y + 2); p.put(m, c[1]); p.put({(a, y - 1), (a + 1, y - 1)}, c[0]); p.put({(a + 2, y + 1), (a + 1, y + 1)}, c[2]); p.put({(a + 3, b) for b in range(y - 1, y + 2)}, '2f4f50')
    # the scales; what is in the right-hand pan wins, a little more each time
    lean = (-5, -2, 2, 5)[level]; cx = 95; ends = [(cx - 19, 32 - lean), (cx + 19, 32 + lean)]
    p.ink(fill([(cx - 11, 82, 1), (cx - 9, 78), (cx, 76), (cx + 9, 78), (cx + 11, 82, 1)]), BRASS, K, 2); p.ink(box(cx - 1, 34, cx + 2, 77), BRASS, K, 1); p.ink(oval(cx + .5, 55, 3, 2.4), BRASS, K, 1)
    b = brush([ends[0], (cx, 31), ends[1]], 2, 3.4, 2); p.ink(b, BRASS, K, 1); p.ink(oval(cx + .5, 31, 3.4, 3.4), BRASS, K, 1); p.ink(oval(cx + .5, 26, 1.8, 2.2), BRASS, K, 1); p.put(line((cx, 34), (cx + lean * .5, 42)), K)
    for i, (ex, ey) in enumerate(ends):
        py = ey + 23; p.put(line((ex, ey + 1), (ex - 9, py)) | line((ex, ey + 1), (ex + 9, py)), '8a5a38'); pan = fill([(ex - 11, py, 1), (ex + 11, py, 1), (ex + 7, py + 4), (ex, py + 5.4), (ex - 7, py + 4)])
        if i == 0: p.ink(box(ex - 6, py - 7, ex + 1, py), IRON, K, 1); p.ink(box(ex - 4, py - 9, ex - 1, py - 7), IRON, K, 1); p.ink(box(ex + 2, py - 4, ex + 6, py), IRON, K, 1)
        else:
            for a, h in ((-4, (1, 1, 2, 3)[level]), (4, (0, 1, 2, 3)[level]), (0, (0, 1, 2, 4)[level])): h and stack(p, ex + a, py + 1, h, a + 40, K, 3.6)
        p.ink(pan, BRASS, K, 2); p.put(rim(pan, 0, -1), BRASS[0]); p.put({(ex, ey), (ex, ey + 1)}, K)
    # her hand, and one coin more
    ex, ey = ends[1]; hx, hy = ex + 10, (19, 20, 21, 22)[level]; A = lambda *q: [(hx + a, hy + b, *c) for a, b, *c in q]; S = ['e8ac74', 'b87a4c', '885238', '5c3430', '3c2028']; Y = ['ffe48a', 'e8b440', 'b4803a', '7a5230']
    sl = fill(A((22, -13, 1), (34, -22), (60, -34, 1), (60, -6, 1), (40, 0), (27, 3, 1))) & (t | grow(t, 1)); p.ink(sl, Y, K, 4); p.put(brush(A((34, -8), (46, -14), (60, -18)), 0, 2.4, 1) & sl, Y[2])
    h = fill(A((25, -9), (17, -9), (8, -7), (3, -3), (5, 2), (11, 5), (20, 4), (28, -1))); p.ink(h, S, K, 2); g = fill(A((20, -10, 1), (24, -11, 1), (28, 1, 1), (24, 3, 1))); p.ink(g, BRASS, K, 1)
    for q in ([(9, -6), (2, -4), (-3, 2)], [(12, 3), (5, 5), (0, 6)]): m = brush(A(*q), 4.4, 4, 3); p.put(near(m) - h, K); p.put(near(m) & h, S[3]); p.put(m, S[1]); p.put(rim(m, 0, -1), S[0])
    m = brush(A((14, 4), (9, 7), (8, 10)), 3.6, 3.4, 3); p.put(near(m), K); p.put(m, S[2]); p.put(line(*A((10, -2), (15, -3))), S[3], h); c = oval(hx - 4, hy + 5, 3.4, 3.8); p.ink(c, BRASS, K, 1); p.put({(hx - 5, hy + 4), (hx - 5, hy + 5)}, 'fffbe0')
    # what is out on the table
    for i, (x, foot, h) in enumerate([[(64, 85, 1), (76, 86, 1), (121, 86, 1)], [(66, 86, 3), (120, 86, 4), (110, 87, 2), (78, 87, 1)], [(65, 85, 7), (76, 87, 5), (128, 87, 6), (116, 88, 3), (54, 87, 3)], [(63, 84, 10), (75, 87, 7), (128, 87, 8), (118, 88, 4), (53, 87, 5), (12, 87, 7), (178, 88, 3)]][level]): stack(p, x, foot, h, i * 7 + level, K)
    if level == 3: p.rows(144, 30, SLEEPER, {'K': K, 'o': 'f0a050', 'O': 'c86c34', 'k': K, 'p': 'e0707a', 'w': 'ffe9cc'})
    else:   # until there is enough to sleep on, it waits underneath, and tries
        q = (57, 68, 39)[level]; p.rows(q, 87, ['..KKKKK..', '.KwKwKwK.', 'KwwKwKwwK', 'KwwwwwwwK', 'KowwwwwoK', '.KoooooK.', '.KOOOOoK.', '.KoooooK.', '.KoOOOOK.', '.KoooooK.', '.KOOOOoK.', '.KoooooK.', '.KoOOOOK.'], {'K': K, 'w': 'ffeed6', 'o': 'f0a050', 'O': 'c86c34'}); p.over.append(box(q, 87, q + 9, 100))
    keep = set().union(*p.over); p.px = {q: c for q, c in p.px.items() if q in t or q in keep}; p.fringe(t, keep); return p

GOB = """
................KKKKKK................
...............KeeeeeeK...............
.K............KeeggggegK............K.
KeKKK.........KegggggggK.........KKKgK
KepeeKK......KeggggggggK......KKggpgK.
.KepppeKKK...KgKKgggKKgK...KKKggppgK..
..KepppppeKKKggKwKgKwKggKKKgggpppgK...
...KKepppppeggggwKgwKgggggpppppgKK....
.....KKeeeegggggggeegggggggggKK.......
.......KKKKggggggeeegggggKKKK.........
...........KgKggggGgggKgK.............
...........KgKKKKKKKKKKgK.............
............KKwwKwwwKwwK..............
............KggKKKKKKKgK..............
.............KKggggggKK...............
..........KKKRRKKKKKKRRKKK............
.........KRRRRRRRRRRRRRRrrK...........
.........KrrrRRRRRRrrrrrrrK...........
..........KKKrrrrrrrrrKKKK............
.........KegKbbbbbbbbbKggK............
........KegKBbbbbbbbbbBKggK...........
.......KegK.KbbbbbbbbbK.KggK..........
.......KgK..KBKKKKKKKBK..KgK..........
......KKgK..KbbbyybbbbK..KgKK.........
.....KgggK..KBbbbbbbbBK..KgggK........
......KKK...KbBbBbBbBbK...KKK.........
............KKKKKKKKKKK...............
.............KegK.KggK................
.............KegK.KggK................
...........KKoooK.KoooKK..............
..........KoooooK.KooooooK............
..........KKKKKKK.KKKKKKKK............""".strip('\n')

def bounties():
    """The board on the square at lamp-lighting. One of the wanted has come to see how he came out, and is delighted."""
    p = Plate(); p.over = []; t = p.torn(92, 11); n = noise(15, 92); flat = lambda x, y: n(x * .4, y * 1.8); K = '20142a'; p.inks = {K}
    SKY = ['4c4a88', '6c5c9c', '966fa4', 'c68a9e', 'eeaa90', 'fccb90', 'ffe6a8']; p.tone(t, SKY, lambda x, y: (y - 2) / 8.4 + flat(x, y) * 1.7 - .8)
    p.put({(20, 14)}, 'ffffff'); p.put(near({(20, 14)}), 'c9b4dc'); p.put({(168, 12), (150, 7), (44, 8)}, 'c9b4dc')
    WALL, RF = ['e8b094', 'c08a86', '96667c', '6e4a6c'], ['b0627c', '8a4468', '643256', '452446']; FAINT_ = '4a2c50'
    for x, f, w, h, k, l in ((2, 66, 24, 18, 13, 5), (30, 62, 18, 13, 10, 4), (150, 62, 17, 13, 10, 4), (166, 67, 26, 19, 14, 5)):
        house(p, x, f, w, h, k, l, WALL, RF, '7a4c64', FAINT_, True, ('ffe6d4', 'e0b8b8') if x == 30 else None, w < 20); pane(p, x + 5, f - 9, 4, 5, FAINT_)
    ST = ['ffdca0', 'f0b890', 'cc928c', 'a4727e', '7c5470', '573c5e']; sq = fill([(-2, 62, 1), (60, 60), (130, 60), (190, 62, 1), (190, 106, 1), (-2, 106, 1)]) & t; p.tone(sq, ST, lambda x, y: 1.5 + math.hypot((x - 60) / 2.4, y - 84) / 16 + flat(x, y) * 1.2 - .7)
    y, k = 63, 0
    while y < 104:
        h = 2.8 + k * .5; w = 6 + k * 1.4
        for i in range(int(188 / w) + 2): x = (i + k % 2 * .5) * w; p.step({(round(x + d), round(y)) for d in range(1, int(w - 1))} & sq, ST, 1)
        y += h; k += 1
    p.put(fill([(48, 90), (110, 87), (160, 91), (152, 96), (60, 96)]) & sq, ST[4])
    # the board
    O = ['f0b47c', 'c47e4e', '8e5438', '5e3430', '3c2028']
    for x in (52, 142): q = box(x, 20, x + 6, 93); p.ink(q, O, K, 2); p.put({a for a in q if (a[1] * 5 + a[0]) % 13 == 0}, O[3])
    b = box(57, 27, 143, 82); p.put(near(b), K)
    for j, y in enumerate(range(27, 82, 9)):
        m = box(57, y, 143, min(82, y + 9)); p.cel(m, O[1:], 1); p.put({q for q in m if (q[0] * 2 + q[1] * 31 + j * 13) % 47 < 10 and q[1] % 4 == 1}, O[3]); p.put(box(57, y, 143, y + 1), O[1]); p.put(box(57, min(81, y + 8), 143, min(82, y + 9)), O[4])
    r = poly((44, 26), (54, 11), (146, 11), (156, 26)); p.ink(r, ['e0866c', 'b0525a', '7e3650', '54263e'], K, 3)
    for q in r:
        if (26 - q[1]) % 5 == 0 and (q[0] + (26 - q[1]) // 5 % 2 * 4) % 8 < 6: p.px[q] = '54263e'
    p.put(rim(r, 0, -1), 'ffb48c')
    # what is pinned to it
    PA = ['fff8e0', 'f2dfb4', 'd8bc88', 'a88a60']
    def sheet(x, y, w, h, deg):
        c = [(a, b, 1) for a, b in ((-w / 2, 0), (w / 2, 0), (w / 2, h), (-w / 2, h))]; m = fill(turn(c, deg, (x, y))); p.put(shift(m, 1, 2) & (b | m), O[4]); p.ink(m, PA, K, 1); p.put(rim(m, 1, 1), PA[2]); fr_ = fill(turn([(a * .74, h * .1 + b * .62, 1) for a, b, _ in c], deg, (x, y))); p.put(fr_, 'e4c890'); q = (round(x), round(y) + 1); p.put({q, (q[0] + 1, q[1]), (q[0], q[1] + 1), (q[0] + 1, q[1] + 1)}, 'd8402f'); p.put({q}, 'ffb09a')
        for k_ in (.78, .88): p.put({a for a in line(*[(u, v) for u, v in turn([(-w * .3, h * k_), (w * (.3 if k_ < .8 else .1), h * k_)], deg, (x, y))]) if a[0] % 4}, '9c7450', m)
        return round(x), round(y + h * .42)
    x, y = sheet(72, 32, 22, 26, -5); p.rows(x - 8, y - 6, ['..K.......K....', '.KwK.....KwK...', '.KwwKKKKKwwK...', '.KwwwwwwwwwK...', '.KwKwwwwKwwwKKK', '.KwwwwwwwwwwwkK', '..KwwwwwwwwwKK.', '..KKwwKwKwKK...', '.KwwKwwwwwK....', 'KwwwwKKKKK.....'], {'K': '4a4a70', 'w': 'b4c4e8', 'k': '2a2a48'})
    x, y = sheet(127, 31, 23, 27, 4); p.rows(x - 8, y - 6, ['......y.y.y.....', '......yyyyy.....', '....KKKKKKKK....', '...KWaaaaaaaK...', '..KWaaaaaaaaaK..', '..KaaKaaaaKaaK..', '.KaaaaaaaaaaaaK.', '.KaaaaKKKKaaaaK.', 'KaaaaaaaaaaaaaAK', 'KAaaaaaaaaaaaAAK', '.KKKKKKKKKKKKKK.'], {'K': '1f5460', 'a': '58b8bc', 'A': '35868e', 'W': 'c8f4ee', 'y': 'e8a838'})
    x, y = sheet(100, 30, 27, 33, 1); p.rows(x - 10, y - 7, ['.......KKKKK.........', 'K.....KeggggK......K.', 'KgKK..KgggggK...KKgK.', '.KggKKgKggKggKKKggK..', '..KKggggggggggggKK...', '....KKgggeegggKK.....', '......KgKKKKgK.......', '......KgwKwwgK.......', '.......KggggK........', '......KRRRRRRK.......', '.....KRrrrrrrRK......', '......KKbbbbKK.......'], {'K': '2c4a24', 'g': '7cbc48', 'e': 'b0e070', 'w': 'fff8dc', 'R': 'd8483c', 'r': 'a42c34', 'b': '8a2c34'})
    x, y = sheet(73, 60, 19, 20, 6); p.rows(x - 6, y - 5, ['..KKKKKK...', '.KwwwwwwK..', 'KwwwwwwwwK.', 'KwKKwwKKwK.', 'KwKKwwKKwK.', '.KwwKKwwK..', '..KwKwKK...', '..KKKKK....'], {'K': '4a3c4c', 'w': 'f4ecd8'})
    # the dragon's has been taken down; somebody pinned a flower there
    m = poly((117, 58), (138, 60), (137, 65), (131, 63), (127, 67), (122, 64), (116, 66)); p.ink(m, PA, K, 1); p.put({(119, 61), (120, 61), (135, 62)}, 'd8402f'); p.put(line((127, 70), (128, 78)), '4f8a4a'); p.put({(129, 75), (130, 74), (126, 76)}, '6cac58'); p.rows(124, 65, ['..KKK..', '.KpKpK.', 'KppyppK', 'KKyoyKK', 'KppyppK', '.KpKpK.', '..KKK..'], {'K': K, 'p': 'fff2f6', 'y': 'f8c040', 'o': 'd88028'})
    # the lamp just lit, and what it does to the board
    for rr, kk in ((34, .1), (22, .12), (13, .18)): p.veil(oval(34, 42, rr, rr) & t, 'ffb850', kk)
    q = box(32, 48, 36, 92); p.ink(q, ['8a7088', '5a4660', '3e3048', '2a1f36'], K, 2); p.ink(box(29, 90, 39, 94), ['8a7088', '5a4660', '3e3048', '2a1f36'], K, 1); g = fill([(29, 36, 1), (39, 36, 1), (37, 48, 1), (31, 48, 1)]); p.put(near(g), K); p.put(g, 'ffd468'); p.put(oval(34, 42.6, 3, 4.4), 'fff4bc'); p.put({(34, 41), (34, 42), (34, 43), (33, 43)}, 'ffffff'); p.ink(poly((27, 36), (32, 30), (36, 30), (41, 36)), ['8a7088', '5a4660', '3e3048', '2a1f36'], K, 1); p.put({(33, 28), (34, 28), (33, 29), (34, 29)}, K)
    # and him, on a crate, with his best smile
    c = box(96, 88, 118, 99); p.ink(c, O, K, 2); p.put(box(96, 93, 118, 94), O[3]); p.put(line((97, 98), (117, 89)), O[3], c)
    p.rows(88, 57, GOB, {'K': K, 'g': '6cb040', 'e': 'a8dc64', 'G': '4a8438', 'p': 'd88a7c', 'w': 'fff8e0', 'R': 'f0604a', 'r': 'b03038', 'b': 'a03a3e', 'B': '702838', 'y': 'f4c84c', 'o': '8a5a3c'})
    # Nell, who would like his autograph; and the goose, who would like it too
    p.rows(143, 73, ['....KKKKKK....', '..KKgGGGGgKK..', '.KgGGGGGGGGgK.', 'KgvGGGGGGGGvgK', 'KgKgGGGGGGgKgK', 'KgKssssssgKKgK', '.KKsKssKssK.K.', '..KsKssKssK...', '..KjssssjsK...', '...KsKKssK....', '....KKKKK.....', '..KKpppppKK...', '.KspKpppKpsK..', 'KWWKpppppKssK.', 'KWWKpppppKKK..', '.KKKpppppK....', '..KqqqqqqqK...', '..KqqqqqqqK...', '...KKsKsKK....', '....KsKsK.....', '...KbbKbbK....', '...KKKKKKK....'], {'K': K, 'g': 'd8a845', 'G': 'f4d26f', 'v': '8a4a9a', 's': 'f8c48c', 'j': 'f09a80', 'p': 'f090b4', 'q': 'c8648c', 'W': 'fff8e0', 'b': '7a4a34'})
    p.rows(160, 78, ['...KKKK.........', '..KwwwwK........', '..KwKwwK........', 'KKowwwwK........', 'KooKwwwK........', '.KK.KwwK........', '....KwwK........', '....KwwK........', '...KwwwwKKKKKK..', '..KwwwwwwwwwwwKK', '..KwwwwssssswwwK', '..KwwwsssssswwK.', '...KwwwwwwwwKK..', '....KKwwwwKK....', '......KoKoK.....', '.....KooKooK....', '.....KKKKKKK....'], {'K': K, 'w': 'fffaf0', 's': 'c9bcd8', 'o': 'f0a040'})
    p.over += [near(r) | r]; keep = set().union(*p.over); p.px = {q: c for q, c in p.px.items() if q in t or q in keep}; p.fringe(t, keep); return p

def heap(p, m, seed, K):
    """Coins past counting."""
    p.put(near(m), K); p.put(m, BRASS[1])
    for j, y in enumerate(range(min(q[1] for q in m), max(q[1] for q in m) + 3, 2)):
        for i, x in enumerate(range(min(q[0] for q in m) - 2, max(q[0] for q in m) + 5, 6)):
            x += j % 2 * 3 + round(rnd(i, j, seed) * 2); c = oval(x, y, 3.4, 1.8) & m; p.put(shift(c, 0, 1) & m, BRASS[3]); p.put(c, BRASS[1 if rnd(i, j, seed + 1) > .3 else 2]); p.put(rim(oval(x, y, 3.4, 1.8), -1, -1) & m, BRASS[0])

if __name__ == '__main__':
    for name in sys.argv[1:] or ['bank_0', 'bank_1', 'bank_2', 'bank_3', 'bounties']:
        (bank(int(name[-1])) if name[:4] == 'bank' else globals()[name]()).image().save(os.path.join(OUT, name + '.png'))
