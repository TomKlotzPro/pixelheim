"""The options' pages: what stands for each of their tabs (96 x 96), the line a bead slides on, the stamp of a thing that is on."""
import os, sys
from ink import *
from town import *
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../assets/ui/book/ledger')

def line_():
    """A ruled line in ink, a tick a step, the first and the last taller."""
    p = Plate(80, 9)
    p.put(box(4, 4, 76, 5), '5a3a26'); p.put({(x, 5) for x in range(5, 76) if (x * 7) % 23 < 15}, 'b08a5c')
    for i in range(11): x = 5 + round(i * 6.9); tall = i in (0, 5, 10); p.put(box(x, 1 if tall else 2, x + 1, 8 if tall else 7), '5a3a26'); p.put({(x + 1, 7 if tall else 6)}, 'b08a5c')
    return p
def bead():
    """A drop of red sealing wax, worn round by thumbs."""
    p = Plate(9, 11); p.put(shift(oval(4.5, 5.5, 4, 4.6), 0, 1) & box(0, 0, 9, 11), 'b99a62'); m = oval(4.5, 5, 3.2, 4); p.put(near(m), '4a1420'); p.cel(m, ['ff9c7c', 'dc4a34', 'b02c30', '841e2c'], 2); p.put({(3, 2), (3, 3), (4, 2)}, 'ffe4d0'); p.put({(4, 5), (4, 6), (5, 5), (5, 6)}, 'b02c30'); return p
def slid_coin():
    """A gold piece pushed along the line by a thumb: its milled edge, its rim, and a cut gem struck in the middle."""
    p = Plate(12, 12); m = oval(5.5, 5.5, 4.4, 4.4); p.put(shift(m, 1, 1), 'b99a62'); p.put(near(m), '4a2a1c'); p.cel(m, ['fff0a8', 'f2bc48', 'd08c30', 'a05c28'], 1)
    i = oval(5.5, 5.5, 2.9, 2.9); p.put(near(i) & m, 'c48030'); p.put(i, 'f6cc60'); p.put({(5, 3), (4, 4), (5, 4), (4, 5)}, 'fff0a8'); p.put({(6, 5), (5, 6), (6, 6), (6, 7)}, 'c88430'); return p
def on():
    """Struck square and full of ink, the tick left in the paper's colour."""
    p = Plate(26, 13); m = box(0, 0, 25, 12) - {(0, 0), (24, 0), (0, 11), (24, 11)}; p.put(shift(m, 1, 1), 'cdb27c'); p.put(m, '9c2430'); i = box(1, 1, 24, 11) - {(1, 1), (23, 1), (1, 10), (23, 10)}; p.put(i, 'cc3e34'); p.put(rim(i, 0, -1), 'e8705a'); p.put(box(3, 2, 22, 3) | box(3, 9, 22, 10), 'a82c30'); p.put(box(3, 2, 4, 10) | box(21, 2, 22, 10), 'a82c30')
    t = brush([(8.4, 5.6), (11, 8)], 1.8, 2, 2.2) | brush([(11, 8), (13.6, 5), (17, 3)], 2.2, 2, 1.6); p.put(shift(t, 1, 1) & i, '841e2c'); p.put(t, 'fff4da'); return p
def off():
    """Only where the stamp would go: a dashed outline in thin ink."""
    p = Plate(26, 13); e = [(x, 0) for x in range(1, 24)] + [(24, y) for y in range(1, 11)] + [(x, 11) for x in range(23, 0, -1)] + [(0, y) for y in range(10, 0, -1)]
    p.put({q for i, q in enumerate(e) if i % 5 < 3}, 'a07c50'); p.put(box(3, 3, 22, 9), 'f0dfb8'); p.put(box(9, 6, 16, 7), 'c8a878'); return p

K = '26142a'; WOOD = ['ffd898', 'e8a458', 'b86c3c', '7c4034', '50283a']
def blot(seed, tones, at=(48, 48), r=41):
    """A round wash, let go where the brush ran dry."""
    p = Plate(96, 96); a, b, c = noise(19, seed), noise(6, seed + 1), noise(15, seed + 2); m = {(x, y) for x, y in p.all if math.hypot(x + .5 - at[0], (y + .5 - at[1]) * 1.04) < r + (a(x, y) - .5) * 16 + (b(x * .3, y) - .5) * 7}
    m = {q for q in m if len(near({q}) & m) > 1}; p.tone(m, tones, lambda x, y: math.hypot(x - at[0] + 12, y - at[1] + 14) / 13 + c(x * .5, y * 1.6) * 1.2 - .5); p.t = m; return p
def frayed(p, m, was, at, way, seed):
    """What comes in from off the picture (a sleeve, a paw), let go past `at` going `way`, its outline with it, and what `was` there is seen: in streaks, where the brush ran dry."""
    a, b = way
    for q in near(m) | m:
        if (q[0] - at[0]) * a + (q[1] - at[1]) * b > rnd(math.floor(((q[1] - at[1]) * a - (q[0] - at[0]) * b) / 1.7), 0, seed) * 8 - 1: p.px.pop(q, None); p.px.update({q: was[q]} if q in was else {})
def done(p): p.fringe(p.t, {q for q in p.t if q in p.kept}); return p
def note(p, x, y, c, two=False):
    """A quaver, or a pair of them."""
    h = oval(x, y, 3, 2.4); m = h | box(round(x) + 1, round(y) - 11, round(x) + 3, round(y)); m |= (shift(h, 9, -1) | box(round(x) + 10, round(y) - 12, round(x) + 12, round(y) - 1) | poly((x + 1, y - 13), (x + 12, y - 14), (x + 12, y - 10), (x + 1, y - 9))) if two else fill([(x + 2, y - 12, 1), (x + 5, y - 9), (x + 8, y - 5, 1), (x + 5, y - 6), (x + 2, y - 7, 1)])
    p.put(near(m), K); p.put(m, c[1]); p.put(rim(m, -1, -1), c[0]); p.kept |= m | near(m)

def opt_sound():
    """A lute that has been on the road, and somebody who knows the song."""
    p = blot(11, ['ffd8b8', 'f8b4a0', 'e08c94', 'b86c90', '8c5488']); p.kept = set(); deg, at = 38, (37, 60); F = lambda *q: fill(turn(q, deg, at)); L = lambda *q: line(*[c[:2] for c in turn(q, deg, at)])
    nk = F((-4, -20, 1), (4, -20, 1), (3.4, -55, 1), (-3.4, -55, 1)); hd = F((-4.4, -54, 1), (4.4, -54, 1), (8, -70, 1), (0, -71, 1)); bd = F((-5, -27, 1), (-14, -16), (-21.6, 2), (-18, 16), (0, 24), (18, 16), (21.6, 2), (14, -16), (5, -27, 1))
    for y in (-58, -63, -67):
        for sx, w in ((-7, 1), (10, 1)): q = turn([(sx + (-58 - y) * .28, y)], deg, at)[0]; m = oval(q[0], q[1], 2.2, 2.2); p.ink(m, ('fff4d8', 'e0c4a0', 'a88468'), K, 1); p.kept |= m | near(m)
    p.ink(hd, WOOD[1:], K, 2); p.put(near(bd) | near(near(bd) | bd), K); p.swell(bd, WOOD, K, cuts=(.96, .66, .2, -.2)); p.ink(nk, ['8c5444', '683a40', '482838', '2e1a2c'], K, 1); p.kept |= bd | nk | hd | grow(near(bd)) | near(nk) | near(hd)
    for k in (-14, -7, 7, 14): p.put(L((k * .3, -24), (k * 1.15, -4), (k * .95, 20)) & bd, WOOD[2]) if abs(k) > 9 else None
    rs = F((0, -13), (6, -11.4), (7, -5), (5, 1), (0, 2.4), (-5, 1), (-7, -5), (-6, -11.4)); p.put(near(rs), 'ffe8b8'); p.put(rs, '3c2032'); ce = turn([(0, -5)], deg, at)[0]
    for i in range(8): a = i / 8 * 6.283; p.put({(math.floor(ce[0] + math.cos(a) * 4), math.floor(ce[1] + math.sin(a) * 4))}, 'b86c3c')
    p.put({(math.floor(ce[0]), math.floor(ce[1]))}, 'e8a458'); br = F((-10, 11, 1), (10, 11, 1), (8.6, 14.4, 1), (-8.6, 14.4, 1)); p.ink(br, ['8c5444', '683a40', '482838'], K, 1)
    for y in (-30, -36, -42, -48): p.put(L((-3, y), (3, y)) & nk, 'e0b070')
    for x in (-2.4, 0, 2.4): p.put(L((x * 1.6, 11), (x, -54)) & (bd | nk | rs), 'fff8e4'); p.put(L((x * 1.6, 11), (x, -54)) & nk, 'd0a088')
    note(p, 17, 27, ('7c4c88', '5c3470')); note(p, 60, 79, ('d85c64', 'a83850')); note(p, 34, 20, ('4c84a8', '34608c'), True)
    p.rows(69, 57, ['.KK.......KK...', '.KoKK...KKoK...', '.KooOKKKOooK...', '.KooooOoooooK..', 'KooooooooooooK.', 'KoKKooooooKKoK.', 'KooKKooooKKooK.', 'KoowwwppwwwooK.', 'KoowwKKKKwwooK.', '.KowKrrrrKwoK..', '..KKKrrrrKKKK..', '..KoKKKKKKooOK.', '.KooowwwwoooOOK', '.KooowwwwooOoOK', '.KooowwwwooooOK', '.KooOowwoOoOoOK', '.KoooowwooooOOK', '.KwwKooooKwwOOK', '.KwwwKKKKwwwOK.', '..KKKK..KKKKK..'], {'K': K, 'o': 'f4a454', 'O': 'cc6c38', 'w': 'fff0d4', 'p': 'e0707a', 'r': 'c83c4c'}); p.kept |= box(69, 57, 84, 77)
    return done(p)

def opt_display():
    """Far things, near: the mountain, the last lamps, and what goes round it of a morning for the pleasure of it."""
    p = blot(23, ['f4ecc8', 'c8e0d0', '94c4c8', '6c9cb8', '54789c']); p.kept = set(); BR = ['fff4c0', 'f4c45c', 'c08038', '804c2c', '50302c']
    ax, ay, bx, by = 60, 37, 6, 90; d = math.hypot(bx - ax, by - ay); u, v = (bx - ax) / d, (by - ay) / d
    def tube(a, b, ra, rb, c): q = lambda t, r: (ax + u * t - v * r, ay + v * t + u * r, 1); m = fill([q(a, ra), q(b, rb), q(b, -rb), q(a, -ra)]); p.ink(m, c, K, 4); p.kept |= m | near(m); return m
    LE = ['c87858', '94504c', '643444', '40243a']
    tube(54, 64, 9.4, 9, LE); tube(62, 67, 11.4, 11.4, BR); tube(45, 57, 14.6, 13.4, BR); tube(54, 57, 15.4, 15.4, BR); tube(20, 45, 29, 18.6, LE); tube(42, 46, 20.6, 20, BR)
    o = oval(ax, ay, 32, 32); p.ink(o, BR, K, 3); p.kept |= o | near(o); p.put(oval(ax, ay, 29, 29) - oval(ax, ay, 28, 28), BR[3]); g = oval(ax, ay, 26.6, 26.6); p.put(near(g), K)
    p.tone(g, ['8cc4e4', 'acd8e8', 'd0e8e0', 'f4ecc8', 'fcdca4'], lambda x, y: (y - 12) / 8.4 + noise(12, 4)(x * .4, y * 2) - .5); p.put(oval(46, 27, 4.6, 4.6) & g, 'fffbe4')
    for x, y, w in ((74, 20, 7), (69, 22, 5), (79, 23, 6)): p.put(oval(x, y, w, 2) & g, 'ffffff')
    m = fill([(32, 58, 1), (46, 40), (53, 30), (60, 17, 1), (66, 27), (76, 41), (90, 58, 1)]) & g; p.put(near(m) & g, '6c6c9c'); p.put(m, 'a4a0cc'); p.put(fill([(60, 17, 1), (66, 27), (76, 41), (90, 58, 1), (64, 58, 1), (66, 44), (60, 32)]) & g, '7c78ac'); p.put(fill([(60, 17, 1), (66, 27), (69, 33, 1), (64, 30), (61, 35, 1), (57, 29), (52, 33, 1), (55, 27)]) & g, 'ffffff'); p.put(fill([(60, 17, 1), (66, 27), (69, 33, 1), (64, 30), (62, 32, 1)]) & g, 'd4dcf4')
    p.put(fill([(28, 50, 1), (42, 46), (58, 50), (74, 46), (92, 50, 1), (92, 70, 1), (28, 70, 1)]) & g, '8cb85c'); p.put(fill([(28, 57, 1), (44, 53), (62, 56), (92, 53, 1), (92, 70, 1), (28, 70, 1)]) & g, '6c984c'); p.put(brush([(60, 66), (56, 57), (63, 51), (60, 46), (64, 41)], 5, 3, 1.4) & g, 'f4dca4')
    for x, y in ((42, 54), (71, 53), (49, 58)): p.rows(x, y - 6, ['..KKK..', '.KrrrK.', 'KrrrRRK', 'KKKKKKK', '.KwywK.', '.KwwwK.'], {'K': '4c3040', 'r': 'e07050', 'R': 'a84440', 'w': 'fff0d0', 'y': 'f8b848'})
    p.rows(68, 25, ['.K.........K....', 'KrK.......KrK...', 'KrrK.....KrrK...', 'KrrrKKKKKrrrKKK.', 'KrRrrrrrrrRrKrrK', '.KKrrrrrrrKKrryK', '..KyKrrrrryrrrKK', '...K.KKKrrrrrK..', 'KK......KKKKK...', 'KrKKK.KKrK......', '.KrrrKrrK.......', '..KKKKKK........'][0:8], {'K': '5c2c44', 'r': 'e8604c', 'R': 'a83c44', 'y': 'f8c868'})
    p.put({q for q in g if abs(q[0] - q[1] - 42) < 2 and q[1] < 24} | {q for q in g if q[0] - q[1] == 46 and q[1] < 24}, 'f4ffff')
    for x, y in ((37, 31), (36, 34), (36, 37)): p.put({(x, y)}, 'ffffff')
    return done(p)

def opt_access():
    """The same page, and what one sees of it with the right pair on."""
    p = blot(37, ['dcecb8', 'b4d498', '84b484', '5c9078', '44706c'], r=46); p.kept = set(); T = lambda q, at, deg=-7: fill(turn(q, deg, at))
    pg = T([(-31, -38, 1), (31, -38, 1), (31, 38, 1), (-31, 38, 1)], (46, 49)); p.put(shift(pg, 2, 3), '7c6448'); p.ink(pg, ['ffffff', 'fff6dc', 'ecd8b0', 'c4a47c'], K, 2); p.kept |= pg | near(pg) | shift(pg, 2, 3)
    for y in range(-32, 36, 5):
        for a, b in ((-26, -14), (-11, 3), (6, 14), (17, 25)) if y % 2 else ((-26, -6), (-3, 9), (12, 25)):
            if y > 28 and a > -4: continue
            p.put({q for q in line(*[c[:2] for c in turn([(a, y), (b, y)], -7, (46, 49))])} & pg, 'a88c78')
    GD = ['fff0b0', 'e8b048', 'a86c34', '6c4030']
    for cx, cy, G in ((27, 52, ['....KK....', '....KK....', '...KKKK...', '...KKKK...', '..KK..KK..', '..KK..KK..', '..KKKKKK..', '.KKKKKKKK.', '.KK....KK.', '.KK....KK.', 'KKKK..KKKK', 'KKKK..KKKK']), (63, 47, ['..KKKKK..', '.KKKKKKK.', '.KK...KK.', '......KK.', '..KKKKKK.', '.KKKKKKK.', 'KKK...KK.', 'KK....KK.', 'KKK..KKK.', '.KKKKKKKK', '..KKKK.KK'])):
        o = oval(cx, cy, 16.6, 16.6); p.put(shift(o, 2, 3) & pg, 'd8bc90'); p.put(near(o), K); p.cel(o, GD, 1); g = oval(cx, cy, 13.8, 13.8); p.put(near(g), K); p.put(g, 'fffef4'); p.put({q for q in g if (q[0] - cx) * .7 + (q[1] - cy) * .7 > 8}, 'dceef0'); p.kept |= o | near(o)
        p.rows(cx - 5, cy - 6, G, {'K': '3c2030'}); p.put({(round(cx - 10), round(cy - 5)), (round(cx - 9), round(cy - 7)), (round(cx - 10), round(cy - 6)), (round(cx - 8), round(cy - 8))}, 'c8e8f0')
    b = brush([(42.6, 46), (45, 42.6), (48.6, 44)], 3, 3, 3); p.ink(b, GD, K, 1); a1 = brush([(12, 46), (7, 38), (9, 28)], 2.6, 2.4, 2); p.ink(a1, GD, K, 1); a2 = brush([(79, 43), (86, 34), (85, 24)], 2.6, 2.4, 2); p.ink(a2, GD, K, 1); p.kept |= b | near(b) | a1 | near(a1) | a2 | near(a2)
    tl = brush([(97, 88), (84, 84), (74, 87), (62, 86), (57, 78)], 8, 7.4, 6); p.put(near(tl), K); p.cel(tl, ['f8b464', 'f0a050', 'c86c34', '9c4c30'], 1); p.put({q for q in tl if (q[0] // 4) % 3 == 0 and q[0] > 62}, 'c86c34'); p.put({q for q in tl if q[1] < 80 and q[0] < 62}, 'fff0d4'); p.kept |= tl | near(tl)
    return done(p)

def opt_keys():
    """A pad, three keys, a finger on one of them; and another's on another."""
    p = blot(53, ['e4d8f0', 'c0b4e0', '988cc8', '7468a4', '584c84']); p.kept = set(); Z = ['8c94b8', '5c6090', '40406c', '2c2a50']
    bd = fill([(14, 16), (24, 11), (34, 14), (44, 11), (54, 16), (60, 34), (57, 43), (50, 42), (43, 34), (25, 34), (18, 42), (11, 43), (8, 34)]); p.ink(bd, Z, K, 3); p.put(rim(bd, 0, -1), 'b4bcdc'); p.kept |= bd | near(bd)
    c = box(20, 18, 23, 28) | box(16, 21, 27, 25); p.put(near(c), K); p.put(c, 'd4d8ec'); p.put(rim(c, 1, 1), '9c9cc0')
    for x, y, t in ((46, 18, ('ffe490', 'f0b040')), (51, 23, ('ffa890', 'dc5044')), (41, 23, ('a8d8f4', '4c88c8')), (46, 28, ('b8ec94', '5cac54'))): m = oval(x + .5, y + .5, 2.4, 2.4); p.put(near(m), K); p.put(m, t[1]); p.put(rim(m, -1, -1), t[0])
    for x in (28, 38): m = oval(x + .5, 30.5, 3.4, 3.2); p.ink(m, ['b4bcdc', '7478a4', '50507c', '3c3a60'], K, 1)
    AR = ['...K...', '..KKK..', '.KKKKK.', 'KKKKKKK', '..KKK..', '..KKK..', '..KKK..']; tr = [''.join(AR[6 - j][i] for j in range(7)) for i in range(7)]; lf = [''.join(AR[j][i] for j in range(7)) for i in range(7)]
    for x, dn, art in ((7, 2, lf), (35, 0, AR), (63, 4, tr)):
        y = 58 + dn; s_ = box(x, y + 4, x + 24, 88) - {(x, 87), (x + 23, 87)}; f = box(x, y, x + 24, y + 21) - {(x, y), (x + 23, y), (x, y + 20), (x + 23, y + 20)}; p.put(shift(s_, 2, 2), '4c4278'); p.put(near(s_ | f), K); p.put(s_, 'c0a078'); p.put({q for q in s_ if q[1] > 85}, '94745c'); p.put(f, 'fff8e4'); p.put(rim(f, 1, 0) | rim(f, 0, 1), 'ecd8b0'); i = box(x + 3, y + 2, x + 21, y + 17); p.put(near(i) - {(x + 2, y + 1)}, 'f4e6c4'); p.put(i, 'fffcf0'); p.rows(x + 8, y + 6, art, {'K': '3c2430'}); p.kept |= s_ | f | near(s_ | f) | shift(s_, 2, 2)
    # the courier's glove
    was = dict(p.px); GL = ['f4b878', 'c88048', '94543c', '643438', '40242e']; sl = fill([(80, 22, 1), (92, 34, 1), (94, 22), (93, 1, 1), (79, 1, 1)]); p.ink(sl, ['6c9cc8', '44709c', '304c78', '243458'], K, 3); frayed(p, sl, was, (86, 10), (0, -1), 7); cf = fill([(75, 25, 1), (82, 16, 1), (95, 30, 1), (88, 39, 1)]); p.ink(cf, ['ffa080', 'dc5c4c', 'a43c48', '6c2840'], K, 2); p.kept |= sl | near(sl) | cf | near(cf)
    for q, w in (([(84, 40), (84, 48), (79, 53)], 7), ([(79, 41), (77, 50), (72, 54)], 7.4)): m = brush(q, w, w, w - 1.4); p.ink(m, GL[1:], K, 1); p.kept |= m | near(m)
    hn = fill([(76, 26), (86, 35), (87, 44), (78, 47), (68, 46), (62, 40), (66, 30)]); fg = brush([(68, 40), (66, 50), (68, 60), (70, 66)], 9, 7.4, 6.4); th = brush([(65, 36), (57, 42), (56, 50)], 7, 6.4, 5); p.ink(th, GL, K, 2); m = hn | fg; p.ink(m, GL, K, 3); p.put(line((72, 45), (75, 40)) | line((78, 45), (80, 41)), GL[3], hn); p.kept |= m | near(m) | th | near(th)
    # and the other
    was = dict(p.px); pw = brush([(-3, 77), (6, 71), (13, 68)], 12, 11, 11); p.put(near(pw), K); p.cel(pw, ['f8b464', 'f0a050', 'c86c34', '9c4c30'], 2); p.put({q for q in pw if q[0] > 11}, 'fff0d4'); p.put({q for q in pw if q[0] in (2, 3, 7)}, 'c86c34'); p.put({(17, y) for y in (64, 65, 66)} | {(18, y) for y in (69, 70, 71)}, K); frayed(p, pw, was, (5, 72), (-.87, .49), 3); p.kept |= pw | near(pw)
    return done(p)

def dry(im):
    """What passes off the sheet (a tail) ends as the wash does, where the brush ran dry, not on a straight edge."""
    im = im.convert('RGBA'); w, h = im.size; px = im.load(); n = noise(5, 91)
    for i in range(max(w, h)):
        far = 1 + int(n(i, 7) * 6)
        for x, y in [(k, i) for k in range(far)] + [(w - 1 - k, i) for k in range(far)] if i < h else []: px[x, y] = (0, 0, 0, 0)
        for x, y in [(i, k) for k in range(far)] if i < w else []: px[x, y] = (0, 0, 0, 0)
    return im

if __name__ == '__main__':
    for n in sys.argv[1:] or ['line', 'bead', 'slid_coin', 'on', 'off', 'opt_sound', 'opt_display', 'opt_access', 'opt_keys']:
        im = globals()[{'line': 'line_'}.get(n, n)]().image()
        (dry(im) if n == 'opt_access' else im).save(os.path.join(OUT, n + '.png'))
