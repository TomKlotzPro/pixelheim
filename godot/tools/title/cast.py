"""Who is in it: the courier and the scarf, the cat, a dragon far off, a letter gone with the wind."""
from paint import *

def edge(m, a, b): return {q for q in m if (q[0] + a, q[1] + b) not in m}
def tail(p, x0, y0, long, w, t, rise, amp, dark=0):
    """One end of the scarf, all of the wind in it: a wave that runs out along it, light where it turns up to the sun."""
    cols = {}
    for x in range(math.ceil(long)):
        s = x / long; a = s * 6.9 - t; y = y0 - rise * s ** 1.3 + (1 + amp * s) * math.sin(a) * min(1, s * 5); wide = w * (.82 + .3 * math.sin(min(1, s * 1.4) * math.pi * .6)); cols[x0 - x] = (round(y - wide / 2), round(y + wide / 2), math.cos(a), s)
    m = {(x, y) for x, (a, b, *_) in cols.items() for y in range(a, b)}; end = min(cols); a, b = cols[end][:2]
    m |= {(end - 1 - i, y) for y in range(a, b, 2) for i in range(2)}; p.ink(m, SCARF[1 + dark])
    for x, (a, b, c, s) in cols.items():
        lit = c > -.15
        for y in range(a, b):
            j, k = y - a, b - 1 - y; v = (0 if j == 0 and lit else 1 if k > 1 or lit and k > 0 else 2) + (0 if lit or j == 0 else 1) + dark
            p.px[x, y] = SCARF[min(3, v)]
        if .08 < s < .92 and b - a > 3: p.px[x, round((a + b) / 2 + c * .9)] = SCARF[2 if lit and not dark else 3]
    for y in range(a, b, 2): p.put({(end - 1, y), (end - 2, y)}, SCARF[1 + dark])
def courier_frame(k):
    """From behind, turned to the valley, the weight on the right leg. The sun is ahead, to the left: a line of light down that side, the rest in shade."""
    p = Layer(104, 60); x, y = 52, 60; t = k / 6 * math.tau; s, c = math.sin(t), math.cos(t); A = lambda *pts: [(x + a, y + b, *e) for a, b, *e in pts]
    # legs: the right one bears, the left one rests
    r = p.ink(poly(*A((.8, -18), (7.2, -18), (7, -7), (1.6, -7))), COAT[4]); p.put({q for q in r if q[0] < x + 4}, COAT[3]); l = p.ink(fill(A((-6, -18, 1), (.2, -18, 1), (-3, -8, 1), (-8.4, -8, 1), (-7.4, -13))), COAT[4]); p.put({q for q in l if (q[0] - 2, q[1]) not in l}, COAT[2]); p.put(edge(l, -1, 0), COAT[1])
    for m in (fill(A((1, -9, 1), (7.8, -9, 1), (7.6, -3), (9, -1.6), (9, 0, 1), (.8, 0, 1))), fill(A((-9.2, -10, 1), (-2.6, -9.4, 1), (-4, -4), (-4.6, -1, 1), (-13.4, -1, 1), (-13.4, -3), (-9.6, -5)))):
        p.ink(m, LEATHER[2]); p.put({q for q in m if (q[0] - 2, q[1]) not in m}, LEATHER[1]); p.put(edge(m, -1, 0) | edge(m, 0, -1), LEATHER[0]); p.put({q for q in edge(m, 0, -1) if q[0] > x + 4}, LEATHER[1]); p.put(edge(m, 0, 1), COAT[4])
    # the coat, its tails in the wind
    f = s * 1.1; co = p.ink(fill(A((-7.4, -36), (-7.2, -27), (-8.6, -21), (-15.6 - c, -14 + f, 1), (-10.6, -12.4 + f * .4), (-5.6, -13.4 - f * .3), (-1, -11.8), (3, -12.8), (8, -12), (11.4, -13.4, 1), (9.6, -20), (7.6, -28), (7.4, -37), (0, -39))), COAT[2])
    p.put({q for q in co if q[0] > x + 3 + (q[1] - y + 30) * .12}, COAT[3]); p.put({q for q in co if q[0] > x + 6.4 + (q[1] - y + 30) * .14}, COAT[4]); p.put({q for q in co if (q[0] - 3, q[1]) not in co and q[1] > y - 27}, COAT[1]); p.put(edge(co, -1, 0), COAT[0])
    for pts, tone in (([(.6, -23), (0, -16), (-.6 - c * .4, -11)], COAT[4]), ([(-4, -23), (-6.4, -16), (-10.6 - c * .8, -13)], COAT[3]), ([(5, -22), (6, -15), (7, -10)], COAT[4]), ([(-1.4, -21), (-2.4, -14), (-3.6 - c * .5, -10)], COAT[1])): p.put(stroke(A(*pts)), tone, co)
    p.put({q for q in co if (q[0], q[1] + 1) not in co}, COAT[4]); b = {q for q in co if y - 25 <= q[1] <= y - 24}; p.put(b, LEATHER[2]); p.put({q for q in b if q[0] < x - 4}, LEATHER[1])
    # left arm, thumb in the strap; right arm down behind the bag
    a = p.ink(brush(A((-6.6, -34), (-11.6, -27.6), (-7.4, -23)), 5.4, 5, 3.6), COAT[2]); p.put(edge(a, -1, 0) | edge(a, 0, -1), COAT[0]); p.put(edge(a, 1, 0) | edge(a, 0, 1), COAT[3]); p.put(edge(edge(a, 9, 0), -2, 0) & a, COAT[1]); p.put(edge(a, -1, 0), COAT[0])
    a = p.ink(brush(A((7, -34), (10.4, -28), (10.8, -21)), 5, 4.8, 4), COAT[3]); p.put(edge(a, 1, 0) | edge(a, 0, 1), COAT[4]); p.put({(x + 8, y - 33), (x + 9, y - 32)}, COAT[2])
    # the bag, and the corner of a letter
    e = p.ink(poly(*A((4.6, -21), (8.6, -31.4), (18.6, -27.6), (15, -19))), PAPER[0]); p.put(edge(e, 1, 0) | {q for q in e if q[0] > x + 15}, PAPER[1]); p.put(stroke(A((8.6, -30.6, 1), (11.6, -25, 1), (17.8, -26.6, 1))), PAPER[1], e); p.put(box(x + 11, y - 27, 2, 2), PAPER[2])
    st = stroke(A((-5, -36, 1), (4.4, -23, 1))) & (co | set(p.px)); p.put({(i, j + 1) for i, j in st}, COAT[4]); p.put(st, LEATHER[1]); p.put({(i - 1, j) for i, j in st if j < y - 25}, LEATHER[0])
    g = p.ink(fill(A((3.4, -22.4, 1), (15.6, -23.6, 1), (17, -15), (15.6, -12.4), (6, -11.4), (3.8, -13.4))), LEATHER[1]); p.put({q for q in g if q[0] > x + 13}, LEATHER[2]); p.put({q for q in g if q[1] > y - 14}, LEATHER[2])
    p.put(stroke(A((3.6, -18), (9.4, -15.4), (16.4, -18.6))), LEATHER[2], g); p.put(edge(g, 0, -1) | edge(g, -1, 0), LEATHER[0]); p.put(box(x + 9, y - 17, 2, 3), LEATHER[0]); p.put({(x + 9, y - 15), (x + 10, y - 15)}, FLOWER[1])
    # a short cape, the scarf round the neck and out in the wind, the hood
    ca = p.ink(fill(A((-7, -37), (-10.4, -30.6), (-9, -28.6), (-3, -27.4), (3, -27.2), (9.4, -29), (10.6, -31.4), (7.4, -38), (0, -40))), COAT[2]); p.put({q for q in ca if q[0] > x + 2}, COAT[3]); p.put({q for q in ca if q[0] > x + 7}, COAT[4]); p.put({q for q in ca if (q[0] - 3, q[1]) not in ca}, COAT[1]); p.put(edge(ca, 0, 1), COAT[4]); p.put(edge(ca, -1, 0), COAT[0])
    p.put(stroke(A((-3.4, -34), (-4, -30.4))) | stroke(A((4, -34), (4.6, -29.6))), COAT[4], ca)
    tail(p, x - 3, y - 34, 31, 5, t + 1.9, -3.4, 2.6, 1); tail(p, x - 3, y - 37, 44, 6.4, t, 4, 4.4)
    n = p.ink(fill(A((-7.6, -38.6), (-5.4, -34.6), (0, -33.4), (5.8, -34.6), (7.8, -38.6), (5, -41), (-5, -41))), SCARF[1]); p.put(edge(n, 0, 1), SCARF[3]); p.put({q for q in n if q[0] > x + 3}, SCARF[2]); p.put(stroke(A((-6.6, -37), (-1, -35.4), (6.4, -36.8))), SCARF[2], n); p.put({q for q in edge(n, 0, -1) | edge(n, -1, 0) if q[0] < x}, SCARF[0])
    h = p.ink(fill(A((-6.6, -40), (-7.6, -45), (-5.6, -50.4), (-1, -53.4), (4, -54), (9.6 + s * .4, -52.6 - c * .4, 1), (7.8, -48.6), (7.6, -43.6), (6, -38.4), (0, -36.8), (-5, -38))), COAT[2])
    p.put({q for q in h if q[0] > x + 1.4 + (q[1] - y + 45) * -.1}, COAT[3]); p.put({q for q in h if q[0] > x + 4.8}, COAT[4]); p.put({q for q in h if (q[0] - 3, q[1] - 1) not in h}, COAT[1]); p.put(edge(h, -1, 0) | {q for q in edge(h, 0, -1) if q[0] < x + 2}, COAT[0])
    p.put(stroke(A((7.6, -52), (2.6, -49.4), (1.4, -44), (1, -38.6))), COAT[4], h); p.put(stroke(A((-3.6, -40), (-2.6, -38.4), (1, -37.6))), COAT[4], h)
    return p

CATS = ['''
...k.....k........
..kok...kok.......
..kOok.kodk.......
..kOpokopdk.......
..kOodododk.......
.kOoodododdk......
.kOoooooooodk.....
.kOekooookedk.....
.kOekooookedk.....
.kowwwpwwwodk.....
..kowwkwwwdk......
...kkwwwwkk.......
...kOowwodk.......
..kOoowwoodk......
..kOowwwwodk......
.kOoowwwwoodk.....
.kOdowwwwodok.....
.kOoowwwwoddk.....
.kOdoowwoodok.....
.kwwookkoowwk.....
..kkkkkkkkkk......
''', '''
.kkk..
kOok..
kook..
.kook.
..kook
..kodk
.kkodk
kood k
kodkk.
kkk...
''', '''
...kkk
..kook
..kodk
.kook.
kook..
kodk..
kodkk.
kood k
.kkodk
...kk.
''', '''
......
.kkk..
kOook.
kkkook
..kodk
..kodk
.kkodk
kooddk
kodkk.
kkk...
''']
def cat_frame(k):
    """Everybody looks at the valley; he looks at you."""
    p = Layer(24, 22); pal = {'k': INKC[0], 'o': CAT[1], 'O': CAT[0], 'd': CAT[2], 'w': CAT[4], 'e': CAT[5], 'p': CAT[3]}
    p.stamp(14, 11, CATS[{1: 2, 2: 3}.get(k, 1)].replace(' ', 'd'), pal); p.stamp(2, 1, CATS[0].replace('e', 'o') if k == 3 else CATS[0], pal)
    if k == 3: p.put({(5, 9), (6, 9), (11, 9), (12, 9)}, INKC[0]); p.put({(6, 8), (11, 8)}, CAT[1])
    return p

def dragon_frame(k):
    """Far off, so no line round it: the body like a rope, the wings up, across, down."""
    p = Layer(48, 36); a = (1, .6, .1, -.55, -.35, .35)[k]; x, y = 25, 21 - a * 1.6; S = 1 if a > 0 else 1.05
    def wing(X, Y, L):
        P = lambda u, v: (X + u, Y - v * a * L * S - (1 - abs(a)) * u * -.12); pts = [P(0, 0), P(3, 9), P(1, 15), P(-8, 21), P(-9, 15), P(-14, 13), P(-12.6, 8), P(-16, 4), P(-10, 1), P(-7, -1)]
        return poly(*pts), [(P(1, 15), P(-14, 13)), (P(1, 15), P(-16, 4)), (P(1, 15), P(-8, 21))]
    far, _ = wing(x + 6, y - 1, .86); p.put(far, RED[3])
    body = brush([(3, y + 2.4 + a), (10, y + 3.6), (18, y + 1), (26, y + .4)], .9, 2.6, 5.6) | brush([(24, y + .4), (31, y + .6), (36, y - 3), (40, y - 5)], 5.6, 4.4, 2.6); p.put(body, RED[2]); p.put(edge(body, 0, -1), RED[1]); p.put(edge(body, 0, 1), RED[3])
    p.put(poly((3, y + a - .6), (6, y + 2.4 + a), (2.6, y + 5 + a), (0, y + 1.4 + a)), RED[2]); p.put(poly((38, y - 7), (41, y - 7.4), (46.4, y - 4), (45, y - 2.6), (39, y - 3)), RED[2]); p.put({(39, round(y - 8)), (38, round(y - 8)), (37, round(y - 9)), (40, round(y - 7)), (41, round(y - 7))}, RED[0]); p.put({(42, round(y - 6))}, FLOWER[1])
    p.put(brush([(21, y + 3), (18, y + 5.6), (14, y + 5)], 2.4, 1.6, 1), RED[3]); w, ribs = wing(x + 3, y, 1); p.put(near(w) & body, RED[4]); p.put(w, RED[1 if a < 0 else 2])
    for q in ribs: p.put(stroke([(*c, 1) for c in q]), RED[3 if a < 0 else 1], w)
    p.put(edge(w, 1, 0) | edge(w, 0, -1), RED[0 if a < 0 else 1]); return p
def letter_frame(k):
    """Over and over, light as it is."""
    p = Layer(16, 16); turn_ = (0, .5, 1, .5, 0, .55)[k]; deg = (-14, -34, -52, 28, 12, 40)[k]; back = k in (3, 4); h = 3.8 * (1 - turn_ * .8)
    pts = turn([(-5.4, -h), (5.4, -h), (5.4, h), (-5.4, h)], deg, (8, 8)); m = p.ink(poly(*pts), PAPER[0]); p.put(edge(m, 0, 1), PAPER[1])
    c = turn([(-5.4, -h), (0, h * .3), (5.4, -h)] if not back else [(-5.4, h), (0, -h * .1), (5.4, h)], deg, (8, 8)); p.put(stroke([(*q, 1) for q in c]), PAPER[1], m)
    if not back: s = turn([(0, h * .3)], deg, (7.5, 7.5))[0]; p.put(box(round(s[0]), round(s[1]), 2, 2 if turn_ < .9 else 1), PAPER[2], m)
    return p
def courier(): return sheet([courier_frame(k) for k in range(6)])
def cat(): return sheet([cat_frame(k) for k in range(4)])
def dragon(): return sheet([dragon_frame(k) for k in range(6)])
def letter(): return sheet([letter_frame(k) for k in range(6)])
