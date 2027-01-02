"""The council table seen from its head, 188 x 134: the realm on its map, two candles, a paper to sign, a cheese somebody
has started, and at the far end the one councillor who is never late. Whoever of the guard serves has left something of
theirs there, each a picture of its own laid over it (CouncilScreen): the captain's gloves, two mugs that match, some
knitting, the key of a gate that has no hinges, a lantern lit at noon, a spear with a cork on its point, an arrow in the
cheese, a wooden cow. `python council.py`
paints them into the game, then `python facts.py`."""
import os, sys
from ink import *
from town import *
from places import BRASS, OAK, IRON
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../assets/ui/book/ledger'); K = '24121e'
WIDE, TALL, EYE = 188, 134, (94, 21)                 # the picture, and the point its lines run to
WALL = ['e8ac68', 'c48450', '96604a', '704648', '503648', '382844', '261c36']
FLOOR = ['a0684a', '784a44', '563644', '3c283e', '281c34']
PAPER = ['fff6d6', 'f6e2b0', 'e2c48c', 'bc9664', '8a6848']
RED = ['d8583c', 'b83a38', '8a2a38', '5a1c30']
WINE = ['9c4a44', '6a2c3a', '4c2032']
WAX = ['fffbe6', 'f4e2c0', 'd0ac90']
LETTER = ['lllllllllll', 'dllllllllld', 'ldllllllldl', 'lldllllldll', 'llldlrldlll', 'llllrrrllll', 'lllllrlllll', 'ddddddddddd']
GUARD = ('captain', 'twins', 'nan', 'john', 'wick', 'spears', 'bows', 'shields')

def at(x, z, up=0):
    """A place on the table: `x` across it, `z` away (1 its near edge), `up` over it."""
    return EYE[0] + x / z, EYE[1] + (103 - up) / z

def quad(x0, x1, z0, z1): return poly(at(x0, z0), at(x1, z0), at(x1, z1), at(x0, z1))

def glow(p, x, y, on, wide=1.0):
    for r, k in ((19, .1), (12, .14), (7, .2), (4, .3)): p.veil(oval(x + .5, y, r * wide, r * wide) & on, 'ffc45c', k)

def candle(p, x, foot, tall, on):
    """A brass stick, its wax run down one side."""
    top = foot - 11; glow(p, x, top - tall - 3, on)
    p.ink(oval(x + .5, foot - 1, 5.6, 2.4), BRASS[1:], K, 1); p.ink(box(x - 1, foot - 9, x + 2, foot - 2), BRASS, K, 1); p.ink(oval(x + .5, foot - 5.5, 2.4, 1.6), BRASS, K, 1); p.ink(oval(x + .5, top + 1, 4.6, 1.7), BRASS, K, 1)
    m = box(x - 1, top - tall, x + 2, top + 1) | {(x + 2, top - tall + 2), (x + 2, top - tall + 3)}; p.ink(m, WAX, K, 1)
    p.put({(x, top - tall - 1)}, K); f = {(x, top - tall - i) for i in range(2, 9)} | box(x - 1, top - tall - 6, x + 2, top - tall - 1) | {(x + 2, top - tall - 3), (x + 2, top - tall - 4)}; p.put(f, 'ffa838'); p.put({(x, top - tall - i) for i in (2, 3, 4, 5, 6)} | {(x - 1, top - tall - 3), (x + 1, top - tall - 3), (x + 1, top - tall - 4)}, 'ffe07c'); p.put({(x, top - tall - i) for i in (2, 3, 4)}, 'fffbe0')

def side_chair(p, s, z0, z1, on):
    """One of the council's along the table's side `s`, its back to the wall: a studded back in its frame."""
    side = lambda a, b, up, low: poly(at(s * 126, a, up), at(s * 126, b, up), at(s * 126, b, low), at(s * 126, a, low)) & on
    w = OAK[1:]; d = (z1 - z0) * .16; m = side(z0, z1, 52, -30); p.put(near(m) & on, K); p.put(m, w[2]); p.put(side(z0, z1, 52, 45), w[1]); p.put(rim(m, 0, -1), w[0]); p.put(rim(m, 1 if s < 0 else -1, 0), w[1])
    b = side(z0 + d, z1 - d, 42, -30); p.put(b, WINE[1]); p.put(rim(b, 0, -1) | rim(b, s, 0), WINE[2]); p.put({q for q in b if (q[0] + q[1]) % 6 == 0 and (q[0] - q[1]) % 6 == 0}, WINE[0])
    for z in (z0, z1):
        x, y = at(s * 126, z, 56); f = oval(x, y, 2, 2) & on; p.put(near(f) & on, K); p.put(f, BRASS[2]); p.put(rim(f, -1, -1), BRASS[1])

def window(p, x, on):
    """The night outside, tall and narrow."""
    w = fill([(x - 7, 45, 1), (x - 7, 17, 1), (x - 5, 11), (x, 7), (x + 5, 11), (x + 7, 17, 1), (x + 7, 45, 1)]); f = grow(w, 2); st = [WALL[1], WALL[2], WALL[3], WALL[4]]; p.put(near(f) & on, WALL[5]); p.cel(f, st, 1, (1 if x < 94 else -1, 1)); p.put(near(w), K); p.tone(w, ['5a6cae', '42539a', '303f80', '232e64'], lambda a, b: (45 - b) / 10 + (rnd(a // 5, b // 3) - .5) * .7); return w

def leads(p, x, w): p.put({(a, b) for a, b in w if a == x or (b - 9) % 9 == 0}, '3a3048')

def cheese(p, x, y, table):
    """Started, and not by its owner."""
    C = ['fff4b4', 'ffde78', 'f2ba4a', 'c88632', '8a5228']; rx, ry, h = 16, 6.6, 9
    p.step(oval(x + 2, y + h + 2, 24, 8) & table, OAK, 1)
    bd = oval(x, y + h - .5, 21, 8.4); p.ink(bd | shift(bd, 0, 1) | shift(bd, 0, 2), ['c88c5c', '9a6040', '6c3f34', '44262a'], K, 1); p.put(rim(bd, 0, -1), 'e8b47c'); p.put({q for q in bd if q[0] % 7 == 3 and q[1] > y + 4}, '8a5238')
    ray = lambda deg: (x + rx * math.cos(math.radians(deg)), y + ry * math.sin(math.radians(deg))); a0, a1 = 8, 72
    top = poly((x, y), *[ray(d) for d in range(a1, 361 + a0, 8)]); arc = [ray(d) for d in range(a1, 181, 6)]; side = poly(*arc, *[(a, b + h) for a, b in reversed(arc)]); cut = poly((x, y), ray(a0), (ray(a0)[0], ray(a0)[1] + h), (x, y + h))
    p.put(near(top | side | cut), K); p.put(side, C[3]); p.put({q for q in side if q[0] < x - rx * .55}, C[4]); p.put(side & shift(top, 0, 2), C[2]); p.put(cut, C[1]); p.put(rim(cut, 1, 0) | rim(cut, 0, 1), C[2]); p.put(top, C[1]); p.put(rim(top, -1, -1), C[0]); p.put({q for q in top if q[1] > y + 1 and q[0] < x - 3}, C[2]); p.put(line((x, y), ray(a0)) & top, C[0])
    for a, b, r in ((x + 5, y + 3, 1.5), (x + 11, y + 6, 1.7), (x + 4, y + 7, 1.1)): p.put(oval(a, b, r, r) & cut, C[3]); p.put({(math.floor(a), math.floor(b + r))} & cut, C[0])
    for a, b, r in ((x - 7, y - 2, 1.8), (x + 3, y - 4, 1.4), (x - 1, y + 2, 1.2)): p.put(oval(a, b, r * 1.4, r * .7) & top, C[3])
    # the wedge it lost is on its way out
    wd = poly((x + 17, y + 13), (x + 27, y + 9), (x + 29, y + 14)); wf = poly((x + 17, y + 13), (x + 29, y + 14), (x + 29, y + 19), (x + 17, y + 18)); p.step(oval(x + 24, y + 19, 9, 2.4) & table, OAK, 1); p.put(near(wd | wf), K); p.put(wf, C[2]); p.put(wd, C[1]); p.put(rim(wd, -1, -1), C[0]); p.put({(x + 21, y + 16), (x + 22, y + 16), (x + 26, y + 17)}, C[3])
    p.put({(x + 33, y + 17), (x + 36, y + 14), (x + 34, y + 12)} & table, C[1])

def paper(p, table):
    """What is to be signed, the ink and a goose's feather."""
    s = poly((77, 118), (108, 120.6), (106, 101), (83, 99)); p.step(shift(s, 1, 1) & table - s, OAK, 1); p.put(near(s), K); p.put(s, PAPER[0]); p.put({q for q in s if q[1] > 117 or q[0] < 81}, PAPER[1])
    for i, (a, b) in enumerate(((87, 102), (86, 103), (85, 103), (84, 97), (83, 100))): y = 103 + i * 3; p.put({(x, y + (x - 84) // 14) for x in range(a, b) if (x * 7 + i * 5) % 11 > 1} & s, '8a6454')
    w = oval(100, 116, 3, 2.4); p.ink(w, RED, K, 1); p.put({(99, 115)}, 'ffb08c')
    p.step(oval(120, 116, 7, 3) & table, OAK, 1); b = fill([(114, 115, 1), (115, 109), (118, 107.6), (121, 109), (122, 115, 1)]); p.ink(b, ['9cb8d8', '5c74a4', '3c4a7c', '262c54'], K, 2); p.ink(box(116, 106, 120, 108), IRON, K, 1)
    f = fill([(119, 105), (121, 98), (126, 89), (134, 82), (133, 90), (128, 98), (121, 105)]); p.ink(f, ['ffffff', 'e8e4ec', 'b8b4cc', '8c88a8'], K, 2); p.put(stroke([(118, 106), (122, 99), (127, 91), (133, 83)]) & grow(f), 'a49cb8')
    p.put({(129, 95), (130, 94), (126, 98)}, K)

def realm(p, table):
    """The map, weighed down by nobody, and the crown's pennons on it."""
    lie = lambda u, v: at(-52 + 104 * u, 1.19 + 1.06 * v); m = quad(-52, 52, 1.19, 2.25); n = noise(9, 71); p.step(shift(m, 1, 2) & table - m, OAK, 1); p.put(near(m), K)
    p.tone(m, PAPER, lambda x, y: .35 + math.hypot((x - 94) / 2, y - 76) / 26 + (n(x, y) - .5) * .9)
    land = lambda pts: fill([lie(*q) for q in pts]) & m
    sea = land([(-.1, -.1, ), (.2, -.06), (.17, .2), (.23, .38), (.1, .55), (.08, .8), (-.1, .9)]); p.put(sea, '9cc8cc'); p.put(sea - shift(sea, 1, 0) | sea - shift(sea, 0, -1), '6c9cb0'); p.put({q for q in sea if q[1] % 4 == 1 and (q[0] + q[1]) % 7 < 3}, 'c4e0d8')
    wood = land([(.66, .02), (.98, 0), (1.02, .5), (.84, .56), (.7, .4)]); p.put(wood, 'c4cc8c')
    for i in range(17):
        u, v = .7 + rnd(i, 3) * .27, .06 + rnd(i, 4) * .44; x, y = lie(u, v); c = oval(x, y, 2.5, 1.9) & wood; p.put(c, '7c9c58'); p.put(rim(c, -1, -1), 'a8c074'); p.put(rim(c, 0, 1), '587848')
    for a, b in zip(((.2, .3), (.34, .36), (.4, .5), (.52, .56)), ((.34, .36), (.4, .5), (.52, .55), (.57, .62))): p.put(line(lie(*a), lie(*b)) & m, '6c9cb0')
    for u, v, s in ((.3, .68, 3.2), (.43, .73, 3.4), (.74, .73, 3.6), (.59, .63, 5), (.88, .66, 3)):
        x, y = lie(u, v); h = poly((x - s, y), (x, y - s * 1.3), (x + s, y)); p.put(near(h) & m, '7c5c50'); p.put(h, 'd8c4b0'); p.put({q for q in h if q[0] >= x}, 'a48c84'); p.put({q for q in h if q[1] < y - s * .8}, 'fff8ea')
    for a, b in (((.5, .4), (.27, .46)), ((.5, .4), (.83, .47)), ((.5, .4), (.66, .16)), ((.5, .4), (.36, .12))):
        p.put({q for i, q in enumerate(sorted(line(lie(*a), lie(*b)), key=lambda q: q[0])) if i % 3} & m, 'b05848')
    x, y = lie(.5, .4); x, y = round(x), round(y); p.rows(x - 5, y - 6, ['r...r...r..', 'rr.rrr.rr..', 'KwKKwKKwK..', 'KwwwwwwwK..', 'KwwKKwwwK..', 'KKKKKKKKK..'], {'r': RED[1], 'K': '5c4040', 'w': 'f0e4d8'})
    # its two ends would sooner be a roll
    for z, k in ((1.19, 1), (2.25, 0)):
        (x0, y), (x1, _) = at(-53, z), at(53, z); r = box(round(x0), round(y) - 1 - k, round(x1) + 1, round(y) + 1 + k); p.put(near(r), K); p.put(r, PAPER[1]); p.put(rim(r, 0, -1), PAPER[0]); p.put(rim(r, 0, 1), PAPER[3])
    for u, v, c in ((.27, .46, RED), (.83, .47, RED), (.35, .13, RED), (.68, .2, ['8c8098', '5c5068', '40364c', '2c2436'])):
        x, y = lie(u, v); x, y = round(x), round(y); h = 9 if v > .4 else 11; p.put(near(box(x, y - h, x + 1, y + 1)) & m, K); f = poly((x + 1, y - h), (x + 7, y - h + 2.4), (x + 1, y - h + 5)); p.ink(f, c, K, 1); p.put(box(x, y - h, x + 1, y + 1), 'f0d8a0'); p.put({(x, y - h - 1)}, BRASS[1])

def glove(p, x, y, deg, flip=1):
    """Red leather, a wide cuff with a gold hem, lying as it fell."""
    B = ['ec8050', 'c4443c', '94303a', '5e1e30']; lie = lambda pts: [(x + a, y + b * .74, *c) for a, b, *c in turn([(q[0] * flip, *q[1:]) for q in pts], deg, (0, 0), 1.2)]
    th = brush(lie([(-3, 3), (-7, 0), (-8.6, -5)]), 1.9, 2, 1.5); palm = fill(lie([(-5, 5, 1), (5, 5, 1), (5.6, -4), (0, -5.4), (-5.4, -4)])); fs = [brush(lie([(a, -3), (a * 1.05, -7), (a * 1.1, -b)]), 2.2, 2.2, 1.9) for a, b in ((-4.2, 8.8), (-1.4, 10.4), (1.4, 10.2), (4.2, 8.4))]; cuff = fill(lie([(-4.6, 4, 1), (4.6, 4, 1), (8.4, 14, 1), (-8.4, 14, 1)])); hem = fill(lie([(-7.8, 12, 1), (7.8, 12, 1), (8.6, 14.6, 1), (-8.6, 14.6, 1)])); band = fill(lie([(-4.8, 3.4, 1), (4.8, 3.4, 1), (5, 5.2, 1), (-5, 5.2, 1)]))
    whole = th | palm | cuff | hem | set().union(*fs); p.put(near(whole), K); p.cel(th, B, 1); p.cel(palm | set().union(*fs), B, 2)
    for f, g in zip(fs, fs[1:]): p.put({q for q in near(f) & g if q not in palm}, B[2])
    p.cel(cuff, B, 2); p.cel(hem, BRASS, 1); p.put(band, BRASS[2]); return whole

def things(p, who, table):
    if 'captain' in who:
        p.step(oval(154, 111, 22, 8) & table, OAK, 1); glove(p, 153, 101, -66, -1); glove(p, 149, 110, -52)
    if 'twins' in who:
        for x, s in ((107, -1), (115, 1)):
            h = {(x + s * 4, 61), (x + s * 5, 62), (x + s * 5, 63), (x + s * 4, 64)}; b = box(x - 3, 59, x + 3, 66); p.put(near(h) | near(b), K); p.put(h, IRON[1]); p.ink(b, IRON, K, 1); p.put(box(x - 3, 58, x + 3, 60), 'fff4dc'); p.put({(x - 2, 57), (x + 1, 57), (x, 57)}, 'fff4dc'); p.put({(x + 2, 59), (x - 3, 59)}, 'd8c8b8')
    if 'nan' in who:
        W = ['c4e4d4', '7cbcaa', '4c8478', '2f5456']; p.step(oval(48, 94, 10, 3.4) & table, OAK, 1); b = oval(46, 88, 7, 6.6)
        for a, c in (((37, 76), (50, 92)), ((57, 77), (43, 92))): n = line(a, c); p.put(near(n), K); p.put(n, 'f4e2bc'); p.ink(box(a[0] - 1, a[1] - 1, a[0] + 1, a[1] + 1), BRASS, K, 1)
        p.cel(b, W, 2); p.put(near(b), K); [p.put(stroke(c) & b, W[k]) for c, k in (([(39, 86), (45, 83), (52, 85)], 0), ([(39, 89), (46, 86), (53, 88)], 2), ([(40, 92), (47, 89), (53, 91)], 0), ([(42, 94), (47, 92), (52, 93)], 2))]
        th = stroke([(51, 93), (55, 95), (58, 92), (62, 95)]); p.put(shift(th, 0, 1) - b, K); p.put(th - b, W[1])
    if 'john' in who:
        r = oval(64.5, 99, 5, 4) - oval(64.5, 99, 2.7, 2); sh = poly((68, 98), (83, 92), (84, 94), (69, 100)); b = poly((78, 95), (80, 94), (82, 97.6), (80, 98.6)) | poly((81.6, 93.6), (84, 92.6), (86, 96), (84, 97)); m = r | sh | b; p.put(shift(m, 1, 2) - m, '6c5a50'); p.ink(m, IRON, K, 1)
    if 'wick' in who:
        x, foot = 139, 92; p.step(oval(x, foot, 9, 3) & table, OAK, 1); glow(p, x, foot - 7, {q for q in p.px if q[1] < 124}, .8)
        r = oval(x + .5, foot - 17, 3, 3) - oval(x + .5, foot - 17, 1.8, 1.8); p.put(near(r), K); p.put(r, IRON[1]); p.ink(poly((x - 4, foot - 12), (x - 1, foot - 16), (x + 2, foot - 16), (x + 5, foot - 12)), IRON, K, 1); g = box(x - 3, foot - 11, x + 4, foot - 2); p.put(near(g), K); p.tone(g, ['fffbdc', 'ffe07c', 'ffb03c'], lambda a, b: math.hypot(a - x, b - foot + 6) / 2.4); p.put(box(x - 3, foot - 11, x - 2, foot - 2) | box(x + 3, foot - 11, x + 4, foot - 2), IRON[2]); p.ink(box(x - 4, foot - 2, x + 5, foot), IRON, K, 1)

    if 'spears' in who:  # along the table's edge, the cork still on
        sh = box(12, 120, 62, 122); p.step(shift(sh, 1, 2) & table, OAK, 1); hd = fill([(61, 119), (66, 117.4), (72, 121), (66, 123.6), (61, 122.6)]); tie = box(58, 119, 61, 123); ck = box(69, 119, 74, 123)
        p.put(near(sh | hd | tie | ck) & (table | near(table)), K); p.put(sh, 'b87c4c'); p.put({q for q in sh if q[1] == 120}, 'e0ac70'); p.cel(hd, IRON, 1); p.cel(tie, RED, 1); p.cel(ck, ['f4d8a4', 'd8a868', 'a47444', '6c4830'], 1); p.put({(71, 121), (72, 120)}, '8a5c38')
    if 'bows' in who:  # right in the middle of it: they never miss
        sh = stroke([(33, 97), (29, 86), (24, 73)]); fl = poly((25, 78), (21, 77), (18, 68), (22, 70)) | poly((26, 78), (29, 74), (26, 65), (23, 69)); p.put(near(sh | fl), K); p.put(sh, 'e0b078'); p.cel(fl, ['ffffff', 'dfe4ec', 'a4b4a0', '6c8468'], 1)
        p.put({(20, 72), (21, 73), (22, 74), (27, 70), (27, 71), (27, 72)}, '6f9a4c'); p.put({(32, 98), (33, 98), (34, 98), (31, 97), (35, 97)}, '8a5228')
    if 'shields' in who:  # what they practised against
        cow = ['.h..........', 'hwww........', 'wkwwbbwwbbwt', 'nnwwbbbwwbwt', '.wwwwbwwwwwt', '...wwwwbbww.', '...wwwwbwuw.', '...bw....bw.', '...dd....dd.']; x, y = 69, 55
        p.step(box(70, 64, 84, 66) & table, OAK, 1); p.put(near({(x + i, y + j) for j, r in enumerate(cow) for i, ch in enumerate(r) if ch != '.'}), K); p.rows(x, y, cow, {'w': 'f4e6d0', 'b': '7c4c40', 'h': 'f0c060', 'n': 'e89c88', 't': 'c4a890', 'u': 'f0b0a0', 'd': '6a4a44', 'k': K})

def view(who=()):
    p = Plate(WIDE, TALL); t = p.torn(83, 11); n = noise(15, 83); flat = lambda x, y: n(x * .4, y * 1.8); p.inks = {K}; fires = ((59, 45), (129, 47)); lit = lambda x, y: min(math.hypot((x - a) / 1.25, y - b) for a, b in fires)
    # the hall's wall, course by course, and the floor
    wall = {q for q in t if q[1] < 61}; p.tone(wall, WALL, lambda x, y: .7 + lit(x, y) / 13 + flat(x, y) * .9 - .4)
    for x, y in wall:
        j = y // 9
        if y % 9 == 0 or (x + j % 2 * 9) % 18 == 0: p.step({(x, y)}, WALL, 1)
        elif y % 9 == 1 and (x * 5 + j) % 13 < 6: p.step({(x, y)}, WALL, -1)
    fl = {q for q in t if q[1] >= 61}; p.tone(fl, FLOOR, lambda x, y: .6 + lit(x, y - 8) / 21 + flat(x, y) * .8 - .4); p.step({q for q in fl if math.floor((q[0] - 94) / (q[1] - 21) * 3.1) != math.floor((q[0] - 93) / (q[1] - 21) * 3.1)}, FLOOR, 1)
    # two windows on the night, the moon in one and the keep in the other; between them the letter on its cloth
    a, b = window(p, 38, t), window(p, 150, t); m = oval(36, 19, 3.6, 3.6) & a; p.veil(oval(36, 19, 6, 6) & a, 'a8b8e0', .3); p.put(m, 'fdf6dc'); p.put(oval(37.4, 20.2, 1.4, 1.2) & m, 'e0d8c4'); p.put({(42, 28), (34, 31), (40, 14), (152, 14), (146, 22), (155, 27)}, 'dfe8f8')
    k = (box(147, 30, 153, 46) | poly((146, 30), (150, 21), (154, 30)) | box(143, 38, 157, 46)) & b; p.put(k, '191f42'); p.put({(149, 34), (149, 35), (145, 41), (154, 41), (154, 42)}, 'ffc860'); leads(p, 38, a - m); leads(p, 150, b - k)
    bn = fill([(83, 4, 1), (106, 4, 1), (106, 36, 1), (94.5, 41, 1), (83, 36, 1)]) & t; p.put(near(bn) & t, K); p.tone(bn, RED, lambda x, y: 1.35 + math.sin((x - 81) * .56) * .8); p.put({q for q in bn if q[1] in (6, 7) or q[0] in (84, 104)}, BRASS[2]); p.rows(89, 16, LETTER, {'l': PAPER[0], 'd': PAPER[2], 'r': RED[1]})
    # the council's chairs, and who sits in the last
    for s in (-1, 1): side_chair(p, s, 1.86, 2.34, t); side_chair(p, s, 1.22, 1.56, t)
    w = OAK[1:]; bk = fill([(83, 64, 1), (83, 38, 1), (87, 35), (94.5, 33.6), (102, 35), (106, 38, 1), (106, 64, 1)]); p.ink(bk, w, K, 2); inn = box(86, 41, 103, 64); p.put(inn, WINE[1]); p.put(rim(inn, 0, -1) | rim(inn, -1, 0), WINE[2]); p.put({(x, y) for x, y in inn if (x + y) % 6 == 0 and (x - y) % 6 == 0}, WINE[0]); [p.ink(oval(x, 36.5, 2, 2), BRASS, K, 1) for x in (83.5, 105.5)]
    cat(p, 90, 50, K, ('f0a050', 'c86c34', 'ffe9cc'))
    # the table, its boards running away from us
    tb = quad(-90, 90, 1, 2.64); fr = box(3, 124, 185, 131); p.put(near(tb | fr), K); p.tone(tb, OAK, lambda x, y: .25 + math.hypot((x - 94) / 1.9, y - 72) / 27 + flat(x / 2, y) * .8 - .4)
    p.step({q for q in tb if math.floor((q[0] - 94) / (q[1] - 21) * 5.4) != math.floor((q[0] - 93) / (q[1] - 21) * 5.4)}, OAK, 1); p.put(rim(tb, 0, -1), OAK[1]); p.cel(fr, OAK[1:], 3); p.put(box(3, 124, 185, 125), K); p.put({q for q in fr if (q[0] * 3 + q[1] * 17) % 41 < 9 and q[1] % 3 == 1}, OAK[3])
    table = set(tb); realm(p, table); candle(p, 59, 74, 9, t | tb); candle(p, 129, 74, 6, t | tb); cheese(p, 38, 100, table); paper(p, table); things(p, who, table)
    keep = tb | fr | near(tb | fr); p.px = {q: c for q, c in p.px.items() if q in t or q in keep}; p.fringe(t, keep); return p

def laid(who, bare):
    """What `who` of them has left on the table, alone."""
    p = view((who,)); p.px = {q: c for q, c in p.px.items() if bare.px.get(q) != c}; return p

if __name__ == '__main__':
    bare = view(); bare.image().save(os.path.join(OUT, 'council.png'))
    for one in GUARD: laid(one, bare).image().save(os.path.join(OUT, 'council_%s.png' % one))
