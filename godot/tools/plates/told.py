"""The dragon's night, a picture a way (journal_nights.gd), 172x112 art pixels: hold, march, sit.
`python3 godot/tools/plates/told.py [hold march sit]` paints them into godot/assets/ui/book/told/. In ash.py's hand, with its brushes."""
import math, os, random, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
import ash
from ash import DEEP, DRAKE, GOLD, NIGHT, Plate, brush, fill, flat, mix, near, noise, oval, rgb, stroke, tilt
W, H = ash.W, ash.H = 172, 112
RED, IRON = ['ff7a58', 'e03a2c', 'a8282e', '6e1c30'], ['c9d2ec', '8f9cc4', '5d6a97', '343c66']
# The five that came, by their colours: the harbour, the forges, the mire, the garrison, the wall of ice.
FIVE = ['3f86c4', 'd98a3a', '5f9a58', 'b9bfd2', '9fd8ea']


def ground(pts, seed, tones, f):
    """The paint's reach, each pixel of it the tone f(x, y, slow noise, quick noise) counts to."""
    p = Plate(); w = p.paper(pts, seed, 5); n, m = noise(20, seed + 2), noise(6, seed + 3)
    for q in w: p.px[q] = rgb(tones[max(0, min(len(tones) - 1, int(f(*q, n(*q) - .5, m(*q) - .5))))])
    p.thin = set(p.rim); return p, w

def stars(p, w, seed, many, low, c=(NIGHT[0], NIGHT[0], 'fdf6dc')):
    r = random.Random(seed)
    for _ in range(many):
        x, y = r.randrange(4, W - 4), r.randrange(3, low)
        if (x, y) in w: p.put({(x, y)}, r.choice(c))

def glow(p, x, y, r, on=None):
    for k, c, t in ((1, GOLD[4], .30), (.66, GOLD[3], .34), (.38, GOLD[2], .42)): p.tint(oval(x + .5, y, r * k, r * k * .8) if on is None else oval(x + .5, y, r * k, r * k * .8) & on, c, t)

def lantern(p, x, y, k=1):
    """Stood on the ground at x, y."""
    a = 2 * k; b = 5 * k
    p.part({(x + i, y - j) for i in range(-a, a + 1) for j in range(b + 1)}, GOLD[1], DEEP); p.put({(x + i, y - j) for i in range(-a + 1, a) for j in range(1, b - 1)}, GOLD[0]); p.put({(x + i, y - j) for i in range(-a, a + 1) for j in (0, b)}, GOLD[4]); p.put({(x + i, y - b - 1) for i in range(-a + 1, a)}, GOLD[4])

def flag(p, x, foot, top, c, by=1, wide=11, tall=8, lit=.45):
    """A banner on its pole, blown `by`, the light from under it."""
    p.part({(x, y) for y in range(top, foot)}, '4a3038', DEEP); m = set()
    for i in range(wide):
        up = round(1.3 * math.sin(i * .75 + x)); m |= {(x + by * (i + 1), top + 1 + up + j) for j in range(tall - (2 if i > wide - 3 else 0))}
    p.part(m, c, DEEP); p.put({q for q in m if (q[0], q[1] + 2) not in m}, mix(c, GOLD[1], lit)); p.put({q for q in m if (q[0], q[1] - 1) not in m}, mix(c, DEEP, .35)); p.put({(x, top - 1)}, GOLD[1])
    return m

def puller(p, x, y, robe, hair, rope, skin='f0b27c', k=1.0, hat=None, skirt=False):
    """All their weight on a rope, feet at x, y, leaning away from him; `rope`(x) is how high it hangs."""
    at = lambda *pts: [(x + q[0] * k, y + q[1] * k, *q[2:]) for q in pts]; dark, lit, legs = mix(robe, DEEP, .5), mix(robe, GOLD[1], .5), mix(robe, DEEP, .68)
    p.tint(oval(x - 1, y + 1, 9 * k, 2), DEEP, .5)
    if skirt: p.part(flat(at((-8, -6), (-2.4, -6), (4.4, 0), (-4.4, 0))), dark, DEEP)
    else:
        for c in (at((-5, -6), (1, -4.6), (4.6, 0)), at((-6, -6), (-4.6, -2.6), (-3, 0))): p.part(brush(c, 3.2 * k, 2.8 * k, 2.2 * k), legs, DEEP)
    b = p.part(fill(at((-10.6, -14), (-5, -15), (-2, -6, 1), (-8, -5, 1))), robe, DEEP); p.put({q for q in b if (q[0] - 1, q[1]) not in b or (q[0] - 2, q[1]) not in b}, dark); p.put({q for q in b if (q[0] + 1, q[1]) not in b}, lit)
    c = at((-8.6, -18.2))[0]; h = p.part(oval(*c, 3.3 * k, 3.3 * k), hair, DEEP); p.put({q for q in h if q[0] + .5 - c[0] > .6 * k and q[1] + .5 - c[1] > -1.6 * k}, skin)
    if hat: p.put({q for q in h if q[1] + .5 - c[1] < -.6 * k}, hat); p.put({(round(c[0] + i), round(c[1] - 1.6 * k)) for i in range(-4, 5)}, mix(hat, DEEP, .3))
    for hx, t in ((x + 3.6 * k, dark), (x + .4 * k, lit)):
        p.part(brush([at((-7, -12.4))[0], (hx, rope(hx))], 2.6 * k, 2.4 * k, 2.2 * k), t, DEEP)
    return [(oval(hx + .5, rope(hx) + .5, 1.7, 1.7), skin) for hx in (x + 3.6 * k, x + .4 * k)]


# ---------------------------------------------------------------- the square held: a village, five towns, and the other end of the rope
def hold():
    p, w = ground([(3, 30), (30, 8), (70, 5), (110, 4), (150, 5), (168, 24), (169, 80), (160, 106), (90, 109), (20, 107), (3, 92)], 31, [NIGHT[2], NIGHT[3], NIGHT[4], NIGHT[5]], lambda x, y, n, m: .6 + abs(y - 52) / 24 + 1.3 * n + .5 * m)
    stars(p, w, 5, 26, 40)
    p.put(fill([(0, 62), (16, 50, 1), (30, 58), (46, 46, 1), (62, 57), (80, 50), (100, 60), (172, 56), (172, 80, 1), (0, 80, 1)]), NIGHT[4], w)
    for x, y, a, b in ((6, 58, 16, 9), (28, 56, 15, 10), (50, 57, 14, 8)):
        p.part(flat([(x, y), (x + a, y), (x + a, y + 14), (x, y + 14)]), NIGHT[5], DEEP); r = p.part(flat([(x - 2, y), (x + 3, y - b), (x + a - 3, y - b), (x + a + 2, y)]), NIGHT[3], DEEP); p.put({q for q in r if (q[0], q[1] - 1) not in r}, NIGHT[1]); p.put({q for q in r if (q[0], q[1] + 1) not in r}, GOLD[5])
    # the square, gold where a lantern stands
    sq = fill([(-6, 72, 1), (60, 68), (120, 70), (180, 74, 1), (180, 116, 1), (-6, 116, 1)]) & w; n = noise(7, 44)
    for q in sq:
        d = min(math.hypot(q[0] - x, (q[1] - y) * 2) for x, y in ((91, 82), (0, 98), (44, 112))) + 9 * (n(*q) - .5); p.px[q] = rgb([GOLD[3], GOLD[4], GOLD[5], NIGHT[4], NIGHT[5]][sum(d > k for k in (10, 30, 58, 84))])
    r = random.Random(3)
    for _ in range(64):
        x, y = r.randrange(0, W), r.randrange(73, 110); p.tint({(x + i, y) for i in range(4)} & sq, GOLD[2], .22); p.tint(({(x + i, y + 2) for i in range(4)} | {(x - 1, y + 1), (x + 4, y + 1)}) & sq, DEEP, .45)
    D = lambda *q: list(q)
    # his far wing, up against the stars
    g = p.part(fill(D((136, 50), (138, 26), (128, 6, 1), (148, 3), (171, 2, 1), (171, 52, 1), (160, 44), (156, 54, 1), (146, 46))), DRAKE[4], DEEP)
    for q in g: p.px[q] = rgb(['6a2a45', '49234c', '32204e'][min(2, int(max(0, (74 - q[1]) / 26 + 1.2 * (n(*q) - .5))))])
    for tip in ((171, 20), (171, 48), (157, 53)): b = p.put(brush([(130, 8), ((130 + tip[0]) / 2 + 4, (8 + tip[1]) / 2 - 3), tip], 3, 2, 1), DRAKE[3], g); p.put({q for q in b if (q[0], q[1] + 1) not in b}, DRAKE[2])
    p.cel(brush(D((142, 54), (138, 28), (129, 7)), 8, 6, 3), DRAKE[1:], (1, 0), 2, DEEP); p.part(brush(D((129, 7), (124, 2)), 2.4, 2, 1), GOLD[1], DEEP)
    # the body dug in, all his weight the other way
    body = p.cel(fill(D((104, 84), (106, 66), (118, 54), (138, 46), (158, 46), (176, 52, 1), (176, 116, 1), (150, 103), (124, 99), (110, 94))), DRAKE[1:], (1, -1), 9, DEEP)
    be = p.put(fill(D((104, 84), (106, 70), (113, 64), (118, 74), (124, 90), (136, 101), (120, 99), (109, 93))), GOLD[2], body); p.put({q for q in be if (q[0] + 3, q[1] - 1) not in be}, GOLD[3]); p.put({q for q in be if (q[0] - 2, q[1]) not in be}, GOLD[1])
    for k in range(5): p.put(stroke(D((104 + k * 3.4, 72 + k * 6.6), (110 + k * 3.4, 73 + k * 6), (116 + k * 3.4, 69 + k * 6))), DRAKE[2], be)
    for x, y in ((140, 58), (150, 66), (134, 68), (146, 80), (160, 60), (158, 76), (142, 90), (164, 92)): p.put({(x - 1, y), (x, y + 1), (x + 1, y)}, DRAKE[3], body)
    # two feet planted: the cobbles are coming up
    for x, y in ((136, 104), (113, 102)):
        p.cel(brush(D((x + 12, y - 26), (x + 9, y - 12), (x, y - 3)), 15, 11, 9), DRAKE, (1, -1), 3, DEEP)
        for a in (-7, -2, 3): p.part(brush(D((x + a, y - 2), (x + a - 3.4, y + 2)), 3, 2.4, 1), GOLD[1], DEEP)
    for x, y in ((99, 104), (104, 108), (124, 107), (128, 105)): p.cel(oval(x, y, 2.6, 1.9), [GOLD[2], GOLD[4], GOLD[5], NIGHT[5]], (1, -1), 1, DEEP)
    # the neck, drawn down and not liking it
    nk = p.cel(brush(D((130, 66), (118, 50), (119, 34), (105, 25)), 30, 20, 16), DRAKE[1:], (1, -1), 5, DEEP)
    for a, b, k in ((129, 41, 5), (130, 31, 5), (124, 21, 4.6), (136, 50, 5)): p.part(fill(D((a - 2, b + 4, 1), (a + k + 3, b - k, 1), (a + 2, b + 5, 1))), DRAKE[3], DEEP)
    th = brush(D((109, 62), (106, 48), (107, 38), (101, 32)), 7, 6, 5) & nk; p.put(th, GOLD[3]); p.put({q for q in th if (q[0] - 2, q[1]) not in nk}, GOLD[2])
    for y in (41, 46): p.put(stroke(D((103, y), (108, y + 1.4), (112, y - .6))), DRAKE[2], th)
    # the head: long past his bedtime, and somebody is pulling
    for c, k in ((D((103, 18), (117, 14), (127, 4)), 7), (D((99, 20), (112, 20), (126, 14)), 5)): p.cel(brush(c, k, k * .8, 1), ['fff0c8', 'e6c79c', 'a88a88', '5f4f6c'], (1, -1), 2, DEEP)
    for c in (D((102, 30), (118, 27, 1), (106, 36)), D((100, 34), (113, 36, 1), (100, 40))): p.cel(fill(c), DRAKE[2:] + [DEEP], (1, -1), 1, DEEP)
    jaw = p.cel(fill(D((106, 30), (102, 38), (92, 41.6), (78, 40.6), (67, 38), (64, 35.4), (74, 32), (92, 31))), DRAKE, (1, -1), 2, DEEP)
    p.put(stroke(D((72, 38.6), (84, 39), (95, 37.6))), DRAKE[2], jaw)
    f = p.cel(fill(D((108, 29), (109, 20), (103, 14), (94, 13.6), (87, 18), (78, 21.6), (70, 21.6), (63, 24.6), (60, 30), (62, 34.6), (68, 35.6), (78, 34), (90, 34.6), (101, 34))), DRAKE[1:], (1, -1), 3, DEEP)
    p.put(stroke(D((62, 33), (68, 33.4), (78, 31.6), (90, 32.2), (99, 30))), DRAKE[0], f); p.put(stroke(D((62, 34), (68, 34.6), (78, 32.8), (90, 33.4), (100, 31.4))), DRAKE[4], f)
    for x, y in ((66, 35), (72, 34), (87, 34)): p.part(flat([(x - 1, y - .6), (x + 1.6, y - .6), (x + .4, y + 3)]), 'fff6dc', DRAKE[4])
    p.put(brush(D((63.4, 27.6), (66, 26.4), (68, 27.4)), 1, 1.8, 1), DEEP, f); p.put(stroke(D((70, 24), (78, 24), (86, 21))), DRAKE[1], f); p.put(stroke(D((74, 27), (82, 28.6), (90, 28))), DRAKE[3], f)
    e = p.put(fill(D((89, 23.6), (93, 22), (98, 22.6), (95, 25.4), (91, 25.2))), GOLD[1], f); p.put({(93, 23), (93, 24), (94, 24)}, DEEP, e); p.put(brush(D((86, 22), (92, 18.6), (101, 20)), 2, 4, 2), DRAKE[3], f); p.put(stroke(D((87, 23), (92, 21), (99, 21.6))), DRAKE[4], f); p.put(stroke(D((90, 27), (94, 27.4), (98, 25.6))), DRAKE[3], f)
    for a in ((97, 17), (102, 20), (104, 25), (80, 23)): p.put({a, (a[0] + 1, a[1] + 1), (a[0] + 2, a[1])}, DRAKE[3], f)
    for c in (D((61, 24), (56, 20), (59, 15), (54, 10)), D((59, 27), (52, 25), (53, 20))): p.tint(brush(c, 1, 3, 1.4) & w, 'aeb4d4', .5)
    # the collar, and what is made fast to it
    col = p.cel(brush(D((103, 52), (115, 58), (130, 50)), 7, 8, 7), IRON, (1, -1), 2, DEEP); p.put(brush(D((104, 54), (115, 60.4), (129, 53)), 1, 1.6, 1), GOLD[2], col)
    for x, y in ((106, 52), (112, 55), (119, 55), (126, 51)): p.put({(x, y), (x + 1, y)}, 'f4f7ff', col); p.put({(x, y + 1), (x + 1, y + 1)}, IRON[3], col)
    back, front = lambda x: 77 + (78 - x) * .05 if x < 78 else 77 - (x - 78) * .92, lambda x: 94 + (86 - x) * .05 if x < 86 else 94 - (x - 86) * 1.3
    def rope(f, bend, to):
        m = brush([(-6, f(-6)), (bend / 2, f(bend / 2) + .6), (bend, f(bend))], 2, 2, 2) | flat([(bend, f(bend) - 1), (to, f(to) - 1), (to, f(to) + 1.2), (bend, f(bend) + 1.2)]); p.part(m, 'e6c38a', DEEP); p.put({q for q in m if (q[0], q[1] + 1) not in m}, 'a87a4a')
    # the five who came, and their colours behind them
    for i, c in enumerate(FIVE): flag(p, 6 + i * 15, 84, 38 + (i % 2) * 5, c)
    glow(p, 90, 76, 20); lantern(p, 90, 79); p.put(stroke([(87, 73), (90, 70), (93, 73)]), GOLD[4]); hands = []
    for x, robe, hair, skin, hat, skirt in ((17, '4668b4', '241b30', 'a0663c', None, False), (32, '8a6a9a', 'e9e3e6', 'f6cda6', None, True), (47, '5d8a5a', '6a4a30', 'f0b27c', 'c9a050', False), (62, 'a85a78', 'e0b04a', 'f0b27c', None, True), (76, '6d7aa8', '8f9cc4', 'e8a670', 'c9d2ec', False)): hands += puller(p, x, 88, robe, hair, back, skin, .98, hat, skirt)
    def held(f, bend, to):
        rope(f, bend, to)
        for m, skin in hands: p.put(m, skin); p.put({q for q in m if (q[0], q[1] + 1) not in m}, mix(skin, DEEP, .45))
        hands.clear()
    held(back, 78, 104)
    for x, robe, hair, skin, hat, skirt in ((18, '8a4a30', 'c9562c', 'f0b27c', None, True), (40, '4f8fb0', '8a4428', 'e8a670', 'b9c0d0', False), (84, '5f6a3c', 'd8d4d2', 'c4844e', None, False)): hands += puller(p, x, 108, robe, hair, front, skin, 1.2, hat, skirt)
    # the courier among them, no nearer him than anybody
    p.part(brush([(53, 90), (47, 88), (43, 92), (37, 89)], 3.4, 4, 1.6), RED[1], DEEP); p.put(brush([(52, 89), (47, 87), (43, 90.6), (39, 88.6)], 1, 1.4, 1), RED[0])
    hands += puller(p, 63, 108, '855b45', '5e4038', front, 'e8a670', 1.2); p.part(brush([(51, 91), (54, 92.4), (57, 92)], 3, 3.4, 3), RED[1], DEEP); held(front, 86, 113)
    p.px = {q: c for q, c in p.px.items() if q in w or q[1] < 12 and 112 < q[0] < 152}
    p.tint({q for q in w if q[1] < 16}, NIGHT[5], .25)
    return p


# ---------------------------------------------------------------- up the old road: a long thread of lanterns, and who waits at the end of it
DUSK = ['ffdf94', 'fbb26a', 'ee8a62', 'c9617a', '8f4a80', '5f3c78', '3c2f66', '262653']
ROCK = ['d98a8c', 'a5617e', '74476f', '4d3560', '33264c', '1f1a38']
def march():
    p, w = ground([(3, 24), (28, 7), (70, 4), (112, 5), (150, 4), (168, 20), (169, 84), (158, 107), (90, 109), (20, 107), (3, 88)], 47, DUSK, lambda x, y, n, m: max(0, (76 - y) / 9.2 + (x - 40) / 62 + 1.7 * n + .5 * m))
    stars(p, w, 8, 22, 26, ('fdf6dc', 'e9b7c8', NIGHT[0])); n, m = noise(9, 61), noise(4, 62)
    for c in ([(8, 34), (26, 31), (48, 33)], [(30, 45), (52, 42), (70, 44)], [(4, 54), (18, 52), (36, 54)]): p.put(brush(c, 1, 3, 1) & w, DUSK[1] if c[0][1] > 40 else DUSK[3])
    p.put(oval(66, 72, 11, 11) & w, 'fff3c4'); p.tint((oval(66, 72, 20, 18) - oval(66, 72, 11, 11)) & w, DUSK[0], .4)
    # the moon he is asleep against, or would be
    moon = oval(124, 26, 17, 17) & w; p.tint(oval(124, 26, 24, 23) & w, 'f6dccb', .25); p.put(moon, 'f9ead0'); p.put({q for q in moon if (q[0] + 4, q[1] + 3) not in moon}, 'e8c9bd')
    # the hills behind, and the village gone quiet under them
    p.put(fill([(-6, 84), (14, 77), (34, 80), (56, 72), (80, 80), (100, 120, 1), (-6, 120, 1)]) & w, ROCK[1]); p.put(fill([(-6, 90), (18, 85), (40, 88), (66, 82), (90, 92), (100, 120, 1), (-6, 120, 1)]) & w, ROCK[2])
    for x, y in ((6, 84), (11, 86), (15, 84), (20, 86), (26, 87)): p.put({(x + i, y + j) for i in range(4) for j in range(3)} & w, ROCK[4]); p.put({(x - 1, y), (x, y - 1), (x + 1, y - 2), (x + 2, y - 2), (x + 3, y - 1), (x + 4, y)} | {(x + i, y - 1) for i in range(4)}, ROCK[3]); p.put({(x + 1, y + 1)}, GOLD[1])
    # the mountain: the light of the going sun on every face turned to it
    top = [(44, 120, 1), (52, 98), (64, 84), (72, 68), (84, 60), (91, 46), (101, 45), (107, 40, 1), (121, 42), (136, 41), (143, 44, 1), (152, 56), (164, 60), (180, 72), (180, 120, 1)]
    mt = fill(top) & w; r = random.Random(12); seeds = [(r.randrange(44, 180), r.randrange(28, 118), r.random(), r.random() * 2 - 1) for _ in range(74)]
    for q in mt:
        u, v = q[0] + 9 * (n(*q) - .5), q[1] + 9 * (m(*q) - .5); d = sorted((math.hypot((u - a) * 1.25, v - b), k, lean, u - a) for a, b, k, lean in seeds)[:2]; side = d[0][3] / 7 * (.6 + abs(d[0][2]))
        t = 1.9 + (d[0][1] - .5) * 1.5 + max(-1.1, min(1.1, side)) + (q[0] - 100) / 58 + (q[1] - 60) / 62 + (.9 if d[1][0] - d[0][0] < .9 else 0); p.px[q] = rgb(ROCK[max(0, min(5, int(t)))])
    p.put({q for q in near(mt) & w if (q[0], q[1] + 1) in mt or (q[0] + 1, q[1]) in mt}, ROCK[5]); p.put({q for q in mt if (q[0] - 1, q[1]) not in mt or (q[0], q[1] - 1) not in mt}, ROCK[0])
    # the road, back and forth, and everybody on it
    bends = [(40, 104), (96, 101), (150, 92), (146, 86), (110, 81), (82, 76), (84, 71), (112, 67), (138, 62), (136, 58), (118, 55), (102, 53), (104, 50), (116, 48), (126, 46), (125, 43)]
    way = ash.curve(bends, False, 30); road = {}
    for i, (x, y) in enumerate(way):
        k = 4.4 * (1 - i / len(way)) ** .8 + 1.1
        for q in oval(x, y, k * 1.3, k * .72): road.setdefault(q, i / len(way))
    road = {q: t for q, t in road.items() if q in w}; p.put({(x, y + 1) for x, y in road} - set(road), ROCK[5]); p.put(set(road), 'c98a86'); p.put({q for q in road if (q[0], q[1] + 1) not in road}, '8a5a78'); p.put({q for q in road if (q[0], q[1] - 1) not in road}, 'f0b8a0')
    far, i, side = [], 62, 1
    while i < len(way) - 14:
        t = i / len(way); far.append((way[i], t, side)); i += max(4, round(13 * (1 - t) ** .9)); side = -side
    for (x, y), t, side in far:
        x, y = round(x), round(y); k = 1 - t; tall = max(2, round(8 * k ** 1.15))
        if side > 0: p.tint(oval(x + .5, y - tall, 2 + 5 * k, 2 + 4 * k), GOLD[2], .42)
    bear = {min((f for f in far if f[2] < 0), key=lambda f: abs(f[1] - t))[1]: c for t, c in zip((.2, .36, .5, .62, .74), FIVE)}
    for (x, y), t, side in sorted(far, key=lambda f: f[0][1]):
        x, y = round(x), round(y); k = 1 - t; tall = max(2, round(8 * k ** 1.15)); wide = max(1, round(3.4 * k))
        p.put({(x + i, y - j) for i in range(wide) for j in range(tall)}, ROCK[5]); p.put({(x, y - j) for j in range(1, tall - 1)}, ROCK[2])
        if side > 0: p.put({(x + wide, y - tall + 1)} | ({(x + wide, y - tall), (x + wide + 1, y - tall), (x + wide + 1, y - tall + 1)} if k > .5 else set()), GOLD[0])
        elif t in bear:
            c = bear[t]; up = round(11 * k) + 4; p.put({(x, y - j) for j in range(tall, up + 3)}, DEEP); p.part({(x + 1 + i, y - up + j) for i in range(max(3, round(7 * k))) for j in range(max(2, round(5 * k)))}, c, DEEP)
    # and him, up there, side on against the moon, looking down the road at all of it
    HIM = [DRAKE[2], '5c1f38', '3a1630', '2a1026']; S = lambda *pts: [(125 + q[0], 42 + q[1], *q[2:]) for q in pts]
    for tip, low, c in ((S((27, -31))[0], S((33, -12), (25, -15), (20, -6, 1), (14, -12), (9, -6)), '49234c'), (S((17, -35))[0], S((25, -15), (17, -18), (12, -8, 1), (7, -14), (3, -8)), '7c2639')):
        x, y = S((3, -12))[0]; elbow = ((x + tip[0]) / 2 - 2.5, (y + tip[1]) / 2 - 2.5); g = p.part(fill([(x, y), elbow, (*tip, 1), (*low[0], 1), *low[1:]]), c, DEEP)
        for q in low[:1] + low[2:3]: p.put(stroke([elbow, ((elbow[0] + q[0]) / 2 + 2, (elbow[1] + q[1]) / 2), q[:2]]), DEEP, g)
        p.put(brush([(x, y), elbow, tip], 2.6, 2, 1), DEEP); p.put({(a - 1, b) for a, b in stroke([(x, y), elbow, tip])}, DRAKE[2], g)
    p.cel(brush(S((6, 0), (15, 1.6), (22, 0), (25, 5)), 5, 3.6, 1), HIM, (1, 1), 1, DEEP)
    p.cel(fill(S((-7, 2), (-7, -6), (-3, -13), (4, -14), (10, -9), (11, 2))), HIM, (1, 0), 3, DEEP)
    for a in (S((-9, -25), (-4, -29), (1, -30)), S((-8, -23), (-3, -25), (1, -25))): p.part(brush(a, 2.2, 1.8, 1), 'd8b9a4', DEEP)
    p.cel(brush(S((0, -8), (-1, -15), (-6, -19), (-9, -22)), 9, 6.4, 5), HIM, (1, 0), 2, DEEP)
    p.cel(fill(S((-7, -25), (-12, -26), (-16, -23), (-23, -21.4), (-24, -19, 1), (-16, -18.4), (-21, -16, 1), (-12, -15.6), (-7, -18))), HIM, (1, 1), 1, DEEP)
    x, y = S((-14, -23))[0]; p.put({(x, y), (x + 1, y)}, GOLD[1])
    for i, (x, y) in enumerate(S((-8, -10), (-10, -8), (-12, -6), (-14, -4), (-16, -2), (-18, 0))): p.put({(x, y), (x + 1, y + 1)} if i % 2 else {(x, y), (x + 1, y)}, IRON[i % 2])
    # the near end of it: a crown, a red scarf, and the colours of all of them
    edge = fill([(-6, 100), (20, 96), (52, 101), (76, 106), (92, 120, 1), (-6, 120, 1)]) & w; p.put(edge, ROCK[5]); p.put({q for q in edge if (q[0], q[1] - 1) not in edge}, ROCK[1])
    flag(p, 37, 99, 52, RED[2], 1, 17, 12, .1); p.rows(41, 57, ['g.g.g', 'ggggg', 'ggggg'], {'g': GOLD[1]})
    import iron
    p.rows(6, 71, iron.COURIER.strip('\n').split('\n'), iron.CLOAK); p.rows(18, 65, ['k..k..k', 'gk.k.kg', 'ggkgkgg', 'ggggggg', 'GrGGGrG', 'kGGGGGk'], {'k': DEEP, 'g': GOLD[1], 'G': GOLD[2], 'r': RED[1]}); p.put(near({(x, y) for x in range(18, 25) for y in range(66, 71)}) - {(x, 65) for x in range(18, 25)}, DEEP)
    def lamp(x, y):
        p.tint(oval(x + .5, y + 2, 8, 8), GOLD[2], .35); p.part({(x + i, y + j) for i in (-1, 0, 1) for j in range(5)}, GOLD[1], DEEP); p.put({(x, y + j) for j in (1, 2, 3)}, GOLD[0])
    for x, y, robe, hair, skin, arm, hand, hat in ((45, 101, '6a5870', '5a3b2c', 'd99a6c', [(-3, -9), (-5, -12)], None, 'c9d2ec'), (57, 103, '4a5f88', '8a5a34', 'e8a670', [(4, -6), (6, -5)], None, None), (69, 105, '6b5138', 'e0a04a', 'e8a670', [(4, -8), (6, -11)], lamp, None), (82, 104, '7a4a62', 'e9e3e6', 'e8a670', [(4, -6), (6, -5)], None, None)):
        for a in (-1.6, 2.4): p.part(brush([(x + a, y - 4), (x + a - .4, y - 1), (x + a + .8, y + 1)], 2.4, 2.2, 2.4), mix(robe, DEEP, .6), DEEP)
        ash.soul(p, x, y - 3, robe, hair, skin, arm, hand, hat, 1.25)
    p.px = {q: c for q, c in p.px.items() if q in w}
    return p


# ---------------------------------------------------------------- nobody struck a blow: one lamp, one cheese, and somebody very large
def sit():
    p, w = ground([(3, 28), (26, 8), (70, 4), (112, 5), (150, 5), (168, 24), (169, 82), (158, 107), (90, 109), (20, 107), (3, 90)], 53, [NIGHT[1], NIGHT[2], NIGHT[3], NIGHT[4], NIGHT[5]], lambda x, y, n, m: .7 + (74 - y) / 24 + 1.4 * n + .4 * m)
    n, m = noise(14, 71), noise(5, 72)
    band = {q for q in w if abs(q[1] - 46 + q[0] * .28 + 16 * (n(*q) - .5)) < 9 + 7 * (m(*q) - .5)}; p.tint(band, NIGHT[1], .34); p.tint({q for q in band if abs(q[1] - 46 + q[0] * .28 + 16 * (n(*q) - .5)) < 4}, NIGHT[0], .24)
    stars(p, w, 21, 92, 68); r = random.Random(77)
    for _ in range(60):
        q = r.choice(sorted(band)); p.put({q}, r.choice((NIGHT[0], 'dfe6ff')))
    for x, y in ((34, 20), (64, 30), (96, 12), (20, 44), (148, 16)): p.put({(x, y)}, 'ffffff'); p.tint({(x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)}, 'dfe6ff', .55)
    # the valley with every lamp out
    p.put(fill([(-6, 70), (18, 62), (40, 68), (62, 61), (86, 70), (110, 120, 1), (-6, 120, 1)]) & w, NIGHT[3]); v = p.put(fill([(-6, 76), (20, 72), (48, 75), (78, 72), (110, 120, 1), (-6, 120, 1)]) & w, NIGHT[4])
    for x, y in ((8, 74), (15, 76), (22, 74), (29, 76), (37, 75), (45, 77)): p.put(({(x + i, y + j) for i in range(6) for j in range(4)} | {(x + i, y - 1) for i in range(-1, 7)} | {(x + i, y - 2) for i in range(5)} | {(x + i, y - 3) for i in range(1, 4)}) & w, '0a0c1e'); p.put(({(x + i, y - 3) for i in range(1, 4)} | {(x - 1, y - 1), (x, y - 2)}) & w, NIGHT[1])
    # the top of the mountain
    rk = fill([(-6, 90), (16, 86), (44, 88), (70, 84), (110, 82), (150, 80), (180, 84), (180, 120, 1), (-6, 120, 1)]) & w
    for q in rk: d = math.hypot(q[0] - 58, (q[1] - 95) * 2) + 11 * (m(*q) - .5); p.px[q] = rgb([GOLD[2], GOLD[3], GOLD[4], GOLD[5], NIGHT[4], NIGHT[5]][sum(d > k for k in (8, 19, 33, 52, 86))])
    for _ in range(40):
        x, y = r.randrange(0, W), r.randrange(88, 110); p.tint({(x + i, y) for i in range(r.randrange(3, 7))} & rk, GOLD[2], .16); p.tint({(x + i, y + 1) for i in range(6)} & rk, DEEP, .4)
    D = lambda *q: list(q); SKY = ['8fa6dc', '4a609f']
    # what he is: a hill, until it breathes
    p.cel(brush(D((150, 96), (110, 103), (66, 105), (28, 102), (8, 96)), 15, 8, 1.4), DRAKE[1:], (-1, 1), 2, DEEP)
    body = p.cel(fill(D((92, 92), (94, 72), (108, 56), (130, 47), (152, 50), (168, 62), (178, 82), (178, 104, 1), (150, 103), (112, 100))), DRAKE[2:] + [DEEP], (1, 0), 12, DEEP)
    p.put({q for q in body if math.hypot(q[0] - 58, (q[1] - 95) * 1.1) < 48 + 8 * (m(*q) - .5)}, DRAKE[1]); p.put({q for q in body if math.hypot(q[0] - 58, (q[1] - 95) * 1.1) < 38 + 6 * (m(*q) - .5)}, DRAKE[0])
    for x, y in ((118, 62), (112, 72), (124, 72), (106, 82), (118, 84), (132, 58)): p.put({(x - 1, y), (x, y + 1), (x + 1, y)}, DRAKE[4], body)
    # his wing over him like a blanket
    g = p.part(fill(D((112, 60), (126, 42), (146, 38), (164, 50), (178, 74, 1), (178, 101, 1), (166, 92), (160, 100, 1), (148, 88), (140, 97, 1), (130, 82), (120, 90, 1), (116, 74))), DRAKE[4], DEEP)
    for q in g: d = math.hypot(q[0] - 58, q[1] - 95) + 12 * (m(*q) - .5); p.px[q] = rgb(['8a3340', '6a2a45', '49234c', '2f1f4a'][sum(d > k for k in (66, 82, 100))])
    for tip in ((160, 99), (140, 96), (120, 89), (177, 82)): b = p.put(brush([(124, 46), ((124 + tip[0]) / 2 + 5, (46 + tip[1]) / 2 - 4), tip], 3, 2, 1), DRAKE[3], g); p.put({q for q in b if (q[0] - 1, q[1]) not in b and q[0] < 150}, DRAKE[2])
    p.put({q for q in g if (q[0], q[1] - 1) not in g}, SKY[0]); p.put({q for q in g if (q[0], q[1] - 2) not in g and (q[0], q[1] - 1) in g}, SKY[1])
    # his neck along the ground, and his chin on his own foot
    nk = p.cel(brush(D((126, 66), (112, 62), (104, 74), (98, 84)), 24, 19, 15), DRAKE, (1, 0), 6, DEEP); p.put({q for q in nk if (q[0], q[1] - 1) not in nk and q[0] > 104}, SKY[0])
    for a, b in ((116, 52), (107, 56), (126, 50)): p.part(fill(D((a - 3, b + 4, 1), (a + 2, b - 5, 1), (a + 4, b + 4, 1))), DRAKE[3], DEEP)
    ft = p.cel(brush(D((112, 98), (98, 99), (86, 100)), 11, 10, 8), DRAKE, (1, -1), 2, DEEP)
    for a in (0, 5, 10): p.part(brush(D((83 + a, 101), (80 + a, 104)), 3, 2.4, 1), GOLD[0], DEEP)
    h = p.cel(brush(D((102, 76), (116, 76), (125, 66), (124, 55)), 9, 7.4, 1), ['fff0c8', 'e6c79c', 'a88a88', '5f4f6c'], (1, 1), 2, DEEP)
    for c in (D((109, 72), (111, 79)), D((114, 71), (117, 77)), D((118, 68), (122, 73))): p.put(stroke(c), 'a88a88', h)
    p.cel(fill(D((106, 82), (118, 80, 1), (108, 90))), DRAKE[1:], (1, 0), 1, DEEP)
    f = p.cel(fill(D((110, 88), (110, 79), (103, 73), (95, 74), (89, 79), (81, 83), (74, 84), (69, 88), (69, 94), (73, 97.6), (84, 97.6), (98, 97), (106, 94))), DRAKE, (1, 0), 7, DEEP)
    p.put(stroke(D((70, 93), (78, 94), (88, 92.6), (97, 93.4), (101, 90))), DRAKE[3], f); p.put(brush(D((72, 88), (74.6, 86.6), (76.4, 88)), 1, 1.8, 1), DRAKE[4], f); p.put(stroke(D((80, 86), (87, 84), (92, 80))), GOLD[1], f)
    p.put(stroke(D((90, 86), (94, 88), (99, 86.4))), DEEP, f); p.put(stroke(D((90, 85), (94, 87), (99, 85.4))), DRAKE[3], f); p.put(brush(D((88, 83), (94, 79.6), (101, 81)), 1, 2.6, 1), DRAKE[2], f)
    for c in (D((66, 90), (60, 84), (63, 78), (57, 71)),): p.tint(brush(c, 1, 3, 1.4) & w, 'dfe6ff', .4)
    # the cheese, a good third of it gone already
    ch = p.part(oval(68.5, 100, 7, 4) | {(x, y + 3) for x, y in oval(68.5, 100, 7, 4)}, 'f4b23e', DEEP); tp = p.put(oval(68.5, 100, 7, 4), 'ffe27a'); bite = flat([(68, 100), (77, 97), (77, 104.6)]); p.put(bite & ch, 'd98a2c'); p.put(stroke([(68, 100), (74, 102.4)]), DEEP, ch); p.put(stroke([(68, 100), (75, 98)]), DEEP, ch); p.put({(64, 99), (66, 101), (67, 98), (63, 101)}, 'e09a34', tp)
    # the lamp between them
    for a, c, k in ((22, GOLD[3], .22), (14, GOLD[2], .3), (8, GOLD[1], .35)): p.tint((oval(54.5, 88, a, a * .86) & w) - f, c, k)
    p.cel(oval(54.5, 95, 5, 2), [GOLD[2], GOLD[4], GOLD[5], DEEP], (1, 0), 1, DEEP); gl = p.part({(x, y) for x in range(51, 58) for y in range(85, 95)}, GOLD[1], DEEP); p.put(oval(54.5, 90, 2, 3.6), GOLD[0], gl); p.put({(51, y) for y in range(85, 95)} | {(57, y) for y in range(85, 95)}, GOLD[4]); p.part(fill(D((50, 85, 1), (54.5, 80), (59, 85, 1))), GOLD[3], DEEP); p.put(stroke(D((51, 80), (54, 76), (58, 80))), GOLD[4])
    # and who carried it up: sitting down, and that is all they did
    bk = p.cel(fill(D((28, 104), (26, 93), (30, 83), (37, 80), (43, 84), (46, 94), (49, 101), (47, 105), (36, 106))), ['f0b070', '855b45', '5e4038', '2f2030'], (-1, 0), 5, DEEP); p.put({q for q in bk if (q[0] + 2, q[1]) not in bk}, 'f0b070')
    p.cel(brush(D((40, 103), (49, 99), (50, 105)), 6, 6, 4.6), ['c98a6c', '5f5070', '43385a', '2c2344'], (-1, 0), 2, DEEP); p.cel(brush(D((39, 88), (45, 94), (49, 97)), 5, 4.4, 3.4), ['f0b070', '74503e', '5e4038', '3c2932'], (-1, -1), 1, DEEP); p.part(oval(49.5, 97.4, 1.8, 1.8), 'e8a670', DEEP)
    hd = p.part(oval(37.6, 73.4, 6, 6.2), '4a3030', DEEP); p.put({q for q in hd if q[0] > 39 and q[1] > 71}, 'e8a670'); p.put({q for q in hd if (q[0] + 1, q[1]) not in hd}, 'ffd9a0'); p.put({q for q in hd if q[0] <= 39 and (q[0] + 2, q[1] + 2) in hd and (q[0] - 2, q[1] - 2) not in hd}, '6a4638'); p.put({(41, 73)}, DEEP)
    p.part(brush(D((31, 81), (38, 83), (44, 80)), 4.4, 5, 4), RED[1], DEEP); p.put(stroke(D((36, 81), (41, 81), (45, 79))), RED[0]); sc = p.part(brush(D((32, 82), (27, 90), (22, 98)), 4, 5, 4.4), RED[2], DEEP); p.put({q for q in sc if (q[0] + 1, q[1]) not in sc}, RED[1])
    p.px = {q: c for q, c in p.px.items() if q in w}
    return p


if __name__ == '__main__':
    os.makedirs(f'{HERE}/../../assets/ui/book/told', exist_ok=True)
    made = {'hold': hold, 'march': march, 'sit': sit}
    for n in sys.argv[1:] or made: made[n]().image().save(f'{HERE}/../../assets/ui/book/told/{n}.png')
