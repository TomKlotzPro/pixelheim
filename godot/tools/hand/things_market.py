"""The market: a length of dyed cloth on two posts, a board one looks over, and the day's goods. No two are hung alike.

Every stall keeps the same cells and the same foot (HamletArt.WIDE: two cells), and its keeper stands behind the board."""
from things_shapes import *

X0, X1, TOP, G = 10, 43, 44, 57                               # the board's ends, its upper row, the ground
UP = 10                                                       # how much higher than its goods ask the cloth hangs: the keeper's face shows between


# ------------------------------------------------------------------ cloth

def cloth(c, back, front, ramp, t, sag=3, drop=3, seed=1, stripe=None, folds=((.08, .2), (.34, .27), (.6, .7), (.92, .8))):
    """Thrown over a pole and tied down to two posts; between them it does as it likes. back, front: the two ends of its
    upper and of its lower edge. `stripe`: (ramp, tone, places from 0 to 1), a thread wide. Washed out where the sun lies longest."""
    (ax, ay), (bx, by), (px, py), (qx, qy) = *back, *front
    g, yy, xx = rng(seed), *np.mgrid[0:c.h, 0:c.w]
    u = (xx - px) / (qx - px)
    k = np.clip((xx - ax) / (bx - ax), 0, 1)
    side = np.maximum((ax - xx) / max(ax - px, 1), (xx - bx) / max(qx - bx, 1))
    head = ay + (by - ay) * k + sag * 1.4 * k * (1 - k) + np.clip(side, 0, 1) * (np.where(xx < ax, py - ay, qy - by))
    foot = py + (qy - py) * u + sag * 4 * u * (1 - u)
    uneven = np.concatenate([[int(g.integers(-1, 2))] * int(g.integers(4, 9)) for _ in range(c.w // 4 + 1)])[:c.w][None, :]
    within, v = (u >= 0) & (u <= 1), (yy - head) / np.maximum(foot - head, 1)
    face, hem = within & (yy >= np.round(head)) & (yy <= np.round(foot)), within & (yy > np.round(foot)) & (yy <= np.round(foot) + drop + uneven)
    bleached = np.sin(xx * .31 + seed * 2.1) + np.sin(yy * .5 + xx * .12 + seed) > .95
    tone = t + (v < .17) + (bleached & (v > .3) & (v < .9))
    for a, b in folds:                                        # it is pulled towards its knots
        off = (u - (a + (b - a) * v)) * (qx - px)
        tone = tone - ((np.abs(off) < .55) & (v > .22)) + ((np.abs(off + 1) < .5) & (v > .4))
    c.fill(face, ramp, np.clip(tone, 0, 9))
    c.fill(hem, ramp, np.clip(t - 1 - (u > .72), 0, 9))
    c.fill(hem & ~move(hem, 0, 1), ramp, t - 2 if t > 1 else 0)
    if stripe:
        for at in stripe[2]:
            line = np.abs(u - at) * (qx - px) < .5
            c.fill(face & line, stripe[0], stripe[1]); c.fill(hem & line, stripe[0], stripe[1] - 1)
    return face, hem


def patch(c, x, y, w, h, ramp, t):
    """Mended with what there was: big stitches all round."""
    c.rect(x, y, x + w - 1, y + h - 1, C(ramp, t)); c.rect(x, y + h - 1, x + w - 1, y + h - 1, C(ramp, t - 1))
    for i in range(0, w, 2):
        c.dot(x + i, y - 1, C(P, 3)); c.dot(x + i, y + h, C(P, 2))
    for j in range(0, h, 2):
        c.dot(x - 1, y + j, C(P, 3)); c.dot(x + w, y + j, C(P, 2))


def posts(c, left, right, hem, up):
    """The two uprights, their heads above the cloth, dark where it shades them."""
    for x, top, tones in ((X0 + 1, left, (4, 2)), (X1 - 2, right, (3, 1))):
        for i, t in enumerate(tones):
            c.rect(x + i, top, x + i, TOP + up, C(T, t)); c.rect(x + i, hem, x + i, hem + 5, C(T, max(0, t - 1)))


# ------------------------------------------------------------------ what the board lies on

def boarded(c, gap=None):
    """Old planks, none as wide as the next."""
    x, tones, widths = X0 + 1, (2, 3, 2, 2, 3, 1, 2, 2), (5, 4, 6, 3, 5, 4, 5, 4)
    for k, (t, w) in enumerate(zip(tones, widths)):
        e = min(x + w - 1, X1 - 1)
        c.rect(x, TOP + 3, e, G - (k % 3 == 1), C(T, t)); c.rect(e, TOP + 3, e, G - (k % 3 == 1), C(T, t - 1))
        if k == gap:
            c.rect(x, TOP + 3, e - 1, G, C('ink', 0))
        x = e + 1
    c.rect(X0 + 1, TOP + 3, X1 - 1, TOP + 3, C(T, 0))
    c.rect(X0 + 1, G - 4, X1 - 1, G - 4, C(T, 3)); c.rect(X0 + 1, G - 3, X1 - 1, G - 3, C(T, 0))


def trestles(c):
    """Two trestles, and the dark that lives under a table."""
    c.rect(X0 + 2, TOP + 3, X1 - 2, G - 2, C('ink', 0))
    for x, s in ((X0 + 3, 1), (X1 - 5, -1)):
        for k, (a, t) in enumerate(((0, 4), (5, 2))):
            for i in range(2):
                c.line(x + s * 2 + i, TOP + 3, x + s * (a - 1) + i, G, C(T, t - i))
        c.rect(min(x, x + s * 4), G - 5, max(x, x + s * 4) + 1, G - 5, C(T, 3))


def casks(c):
    """The board lies on two casks."""
    c.rect(X0 + 12, TOP + 3, X1 - 12, G - 3, C('ink', 0))
    for x in (X0 + 6, X1 - 6):
        drum(c, x, TOP + 3, G, 5, .8, (TOP + 6, G - 3), T, -1, (-.4, .2, .7))


def board(c, t=3):
    plank(c, X0, TOP, X1, TOP + 2, t)
    for x in (X0 + 9, X0 + 23):
        c.dot(x, TOP + 1, C(T, t - 2)); c.dot(x + 1, TOP + 1, C(T, t - 1))


def runner(c, x0, x1, deep, ramp=P, t=4, seed=2):
    """A linen over the board's edge, its foot as it fell."""
    g, low = rng(seed), deep
    for x in range(x0, x1 + 1):
        if (x - x0) % 5 == 4:
            low = deep + int(g.integers(-1, 2))
        crease = (x - x0) % 7 == 5
        c.rect(x, TOP, x, TOP + low, C(ramp, t - crease - (x > x1 - 3)))
        c.dot(x, TOP, C(ramp, t + 1)); c.dot(x, TOP + low, C(ramp, t - 1 - crease))


SHUT = {}                                                     # while `shut_up` draws: the sheet (ramp, tone, seed) over the goods


def sheeted(c, goods, ramp, t, seed):
    """The day's goods gone under a sheet: it goes from the top of one to the next, falls over the board's edge and is tied round."""
    n, yy, xx = canvas(c.w, c.h)
    goods(n)
    tops = np.where(n.a.any(axis=0), n.a.argmax(axis=0), TOP).astype(float)
    tops[:X0 + 1], tops[X1:] = TOP, TOP
    top = np.min([np.roll(tops, d) + abs(d) * .5 for d in range(-14, 15)], axis=0) - 1.5
    top = np.maximum(top, TOP - 2 - 2.4 * np.minimum(xx[0] - X0, X1 - xx[0]))   # it slides off at the ends
    g, low = rng(seed), []
    while len(low) < c.w:
        low += [TOP + 6 + int(g.integers(-1, 2))] * int(g.integers(4, 8))
    low = np.array(low[:c.w])
    slope = np.convolve(top, [-1, -1, 0, 1, 1], 'same')        # down to the right: away from the light
    m = (xx >= X0) & (xx <= X1) & (yy >= np.round(top)) & (yy <= low)
    pleat = ((xx + seed) % 7 == 3) & (yy > TOP)
    tone = t - (slope > .8) + (slope < -.8) * (yy < TOP) + (yy <= np.round(top) + 1) - (yy > TOP) - pleat - (xx > X1 - 3)
    c.fill(m, ramp, np.clip(tone, 0, 9))
    for x in range(X0 + 3, X1 - 2, 9):                        # it hangs in folds from what it covers
        c.fill(m & (np.abs(xx - x - (yy - TOP) * .25) < .6) & (yy > top + 4) & (yy < TOP), ramp, max(0, t - 1))
    c.fill(m & (yy == low), ramp, max(0, t - 2))
    c.rect(X0, TOP + 2, X1, TOP + 2, C('thatch', 2))
    for x in (X0 + 8, X1 - 9):                                # the cord's two knots, their ends
        c.rect(x, TOP + 1, x + 1, TOP + 3, C('thatch', 3)); c.dot(x, TOP + 4, C('thatch', 2)); c.dot(x + 2, TOP + 4, C('thatch', 1))


def shut_up(draw, *sheet):
    """`draw`'s stall when nobody keeps it: its goods under a `sheet`, what stood before it taken in."""
    SHUT['by'] = sheet
    try:
        return draw()
    finally:
        SHUT.clear()


def lantern(c, x, y):
    """Hung out for the evening: iron, four panes, a wick."""
    c.map(x - 2, y, ['..j..', '..j..', '.jIj.', 'jgggj', 'jgfgj', 'jgggj', '.jjj.'], {**key(stone='.jI'), 'g': (C(P, 3), C('flame', 3)), 'f': (C(P, 5), C('flame', 5))})


def stall(hang, goods, under=boarded, foot=None, up=UP, lamp=None, **facts):
    """Two posts, a board, its goods, then the cloth over them. `foot`: what leans against it, on the ground before it.
    `lamp`: a visitor's, who sells on after dark: a lantern from the cloth, at this column. `facts`: done's."""
    c, yy, xx = canvas(62, 64 + up)
    if SHUT:
        shown, foot = goods, None
        goods = lambda c: lay(c, sheeted, shown, *SHUT['by'], line=(SHUT['by'][0], 0))
    def part(draw, down=up):
        n = Cel(62, 64)
        draw(n)
        c.put(n, 0, down)
        return n
    part(under)
    posts(c, 14, 15, 29, up)
    part(board)
    part(goods)
    over = part(hang, 0)
    ink(c)
    if lamp:
        y = int(np.nonzero(over.a[:, lamp])[0].max()) + 1
        lay(c, lantern, lamp, y)
        facts['flame'] = [lamp, y + 4]
    if foot:
        part(foot)
    return done(c, 27, **facts)


# ------------------------------------------------------------------ goods

def cabbage(c, x, y, r=3.6):
    ball(c, x, y, r + .4, r, 'moss', (4, 3, 2, 1))
    c.line(x - 1, y - r + 1, x - 1, y + r - 2, C('leaf', 5)); c.line(x - 1, y, x - r + 1, y - 1, C('leaf', 5)); c.line(x, y + 1, x + r - 1, y - 1, C('moss', 4))


def loaf(c, x, y, rx=4.6, ry=3.2):
    ball(c, x, y, rx, ry, 'pale', (4, 3, 2, 1))
    for i in (-2, 0, 2):
        c.line(x + i, y - 2, x + i + 1, y, C('pale', 1))


def baguettes(c, x, y):
    for i, up in enumerate((1, 3, 0)):
        q = x + i * 3
        c.rect(q, y - 6 - up, q + 1, y, C('pale', 3)); c.rect(q + 1, y - 5 - up, q + 1, y, C('pale', 2)); c.dot(q, y - 6 - up, C('pale', 4))
        for k in (1, 4):
            c.dot(q + k % 2, y - 5 - up + k, C('pale', 1))


def wicker(c, x0, x1, y0, y1, taper=.25):
    """A basket seen from its side, its rim lit."""
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    m = (yy >= y0) & (yy <= y1) & (xx >= x0 + (yy - y0) * taper) & (xx <= x1 - (yy - y0) * taper)
    c.fill(m, 'thatch', np.where((xx // 2 + yy) % 2 == 0, 3, 2) - (xx > x1 - 3) - (yy == y1))
    c.fill(m & (yy == y0), 'thatch', 4); c.fill(m & (yy == y0) & (xx > x0 + (x1 - x0) * .7), 'thatch', 3)


def tray(c, x0, x1, y):
    """A shallow box tipped towards whoever passes: what is in it is laid first."""
    c.rect(x0, y, x1, y + 2, C(T, 3)); c.rect(x0, y, x1, y, C(T, 4)); c.rect(x0, y + 2, x1, y + 2, C(T, 1)); c.rect(x1, y, x1, y + 2, C(T, 1))


def heap(c, spots, r, ramp, tones):
    """Round things in a heap, the ones at the back first."""
    for x, y in spots:
        lay(c, ball, x, y, r, r - .1, ramp, tones, line=(ramp, 0))


LEEK = '''
c.b.c
bcacb
.bab.
.cbc.
..b..
.wbw.
.wwv.
.wwv.
.wwv.'''.split()


def stall_greens():
    """Cut this morning: there is still earth on the leeks."""
    leek = {'a': C('moss', 4), 'b': C('moss', 3), 'c': C('moss', 2), 'w': C(P, 5), 'v': C(P, 3)}
    def goods(c):
        for x, y in ((13.5, 38.5), (19.5, 38), (16.5, 41)):
            lay(c, cabbage, x, y, 3.2, line=('moss', 0))
        tray(c, 10, 22, 42)
        heap(c, ((26, 38), (30, 37.6), (24.6, 41), (28.4, 40.8), (32, 41)), 2.2, 'wine', (4, 3, 2, 1))
        for x, y in ((30, 37), (28, 40)):
            c.dot(x, y - 1, C('red', 3))
        heap(c, ((28.2, 38.6),), 2.1, 'straw', (4, 3, 2, 1))
        tray(c, 23, 33, 42)
        for x in (34, 38, 36):
            lay(c, lambda n: n.map(x, 33 + (x == 36), LEEK, leek), line=('moss', 0))
        wicker(c, 34, 42, 40, 45)
    def hang(c):
        cloth(c, ((13, 16), (41, 17)), ((8, 27), (46, 26)), 'moss', 3, 2, 3, 3)
        patch(c, 31, 20, 5, 4, 'weed', 3)
    def foot(c):                                              # a sack of roots, and what rolled out of it
        yy, xx = np.mgrid[0:c.h, 0:c.w]
        lay(c, lambda n: (ball(n, 46, 53, 4.6, 5, 'ash', (4, 3, 2, 1), yy < 58), n.rect(43, 48, 48, 49, C('ash', 1)), n.rect(43, 47, 48, 47, C('ash', 4)), n.rect(44, 48, 47, 48, C('soil', 1))))
    return stall(hang, goods, casks, foot)


SEA = '''
.....ssss.....s.
..sSSSSSSSs..ss.
.SkSSSSSSSSsss..
.SSvvvvvvvvSss..
..vwwwwwwv...ss.
....vv........s.'''.split()
OPEN = '''
.....ssss.....s.
..sSSSSSSSs..ss.
.SkSSSSSSSSsss..
.SSvrrrrrrvSss..
..vrRRRRrv...ss.
...vvrrv......s.'''.split()
FISHES = {'s': C('slate', 2), 'S': C('slate', 4), 'w': C('silver', 4), 'v': C('silver', 3), 'k': INK, 'r': C('wine', 3), 'R': C('wine', 1)}
ASLEEP = '''
.1..1..........
.21121.2222....
.22222222222...
12k2k2222222211
.12221222222221
..1111122222221
2222222221111..'''.split()


def slab(c, y0, y1):
    """Slate, wet: the light lies on it in long strokes."""
    c.rect(X0 + 2, y0, X1 - 2, y1, C('slate', 1)); c.rect(X0 + 2, y0, X1 - 2, y0, C('slate', 2))
    for x, y, n in ((14, y0 + 1, 6), (31, y0 + 2, 7), (22, y1 - 1, 5), (36, y1 - 2, 4)):
        c.rect(x, y, x + n, y, C('slate', 3))


def stall_fish():
    """One is open already, for whoever cooks tonight. Under the table it is cool, and somebody knows it."""
    def under(c):
        trestles(c)
        c.map(19, 50, ASLEEP, {'1': C('umber', 0), '2': C('umber', 1), 'k': INK})
        c.rect(26, 51, 30, 51, C('umber', 2)); c.rect(28, 52, 31, 52, C('umber', 2)); c.dot(20, 51, C('umber', 2)); c.dot(23, 51, C('umber', 2))
    def goods(c):
        slab(c, 32, 43)
        for x, y, rows in ((12, 31, SEA), (26, 32, SEA), (12, 37, OPEN)):
            lay(c, lambda n: n.map(x, y, rows, FISHES), line=('slate', 0))
        c.rect(36, 40, 39, 41, C(T, 2)); c.rect(36, 40, 39, 40, C(T, 4)); c.rect(30, 40, 35, 40, C('silver', 4)); c.rect(31, 41, 35, 41, C('silver', 2))
    def hang(c):
        cloth(c, ((13, 17), (41, 15)), ((8, 28), (45, 25)), 'slate', 3, 3, 2, 5, ('slate', 4, (.13, .87)))
    def foot(c):                                              # the bucket that keeps the slate wet
        def pail(n):
            drum(n, 47, 51, 57, 3.4, .3, (53,), S, -1, ())
            n.fill(ellipse(n.h, n.w, 47, 51, 3.8, 1.3), 'slate', 3); n.rect(45, 50, 47, 50, C('slate', 4))
        lay(c, pail)
    return stall(hang, goods, under, foot)


def stall_bread():
    """Out of the oven before the cock was up."""
    def goods(c):
        runner(c, 10, 43, 6, P, 4)
        for x, y in ((14.6, 36.4), (23, 36), (18.6, 39)):
            lay(c, loaf, x, y, 4.8, 3.7, line=('pale', 0))
        wicker(c, 9, 28, 40, 45, .4)
        lay(c, baguettes, 32, 39, line=('pale', 0))
        wicker(c, 30, 41, 38, 45)
    def hang(c):
        cloth(c, ((13, 15), (41, 16)), ((8, 25), (46, 28)), 'tan', 2, 2, 3, 8)
    def foot(c):                                              # flour, for tomorrow's
        yy, xx = np.mgrid[0:c.h, 0:c.w]
        def flour(n):
            ball(n, 6.5, 52.4, 4.6, 5.6, P, (5, 4, 3, 2), yy < 58); n.map(4, 45, ['4.4.3', '.443.', '.tt..'], {'4': C(P, 4), '3': C(P, 2), 't': C('thatch', 2)}); n.line(5, 49, 4, 52, C(P, 2))
        lay(c, flour)
    return stall(hang, goods, boarded, foot)


def bolt(c, x, y, wide, ramp, t):
    """Wool on its roll, its end towards us."""
    c.rect(x + 2, y, x + wide, y + 5, C(ramp, t)); c.rect(x + 2, y, x + wide, y, C(ramp, t + 1)); c.rect(x + 2, y + 4, x + wide, y + 5, C(ramp, t - 1))
    c.map(x, y, ['.bab.', 'bacab', 'acbca', 'acbca', 'bacab', '.bab.'], {'a': C(ramp, t + 1), 'b': C(ramp, t - 1), 'c': C(ramp, t)})


def folded(c, x, y, ramp, t, wide=12):
    """A cloth folded over and over: its round side is on the left."""
    c.rect(x + 1, y, x + wide - 1, y, C(ramp, t + 1)); c.rect(x, y + 1, x + wide - 1, y + 1, C(ramp, t)); c.rect(x + 1, y + 2, x + wide - 1, y + 2, C(ramp, t - 1))


def stall_cloth():
    """Wool by the ell. Half the awning is rolled up: one buys a colour by daylight."""
    def goods(c):
        lay(c, bolt, 11, 38, 13, 'wine', 2, line=('wine', 0))
        lay(c, bolt, 13, 32, 11, 'straw', 2, line=('straw', 0))
        for x, y, ramp, t in ((28, 41, 'slate', 3), (29, 38, 'moss', 2), (28, 35, 'ash', 4)):
            lay(c, folded, x, y, ramp, t, 13, line=(ramp, 0))
    def under(c):
        boarded(c)
    def length(c):                                            # one length hangs down to be felt between two fingers
        for x in range(17, 27):
            low = 55 - (x in (17, 26)) - (x % 4 == 1)
            c.rect(x, TOP - 1, x, low, C('slate', 3 - (x > 23) - (x == 20) + (x == 18))); c.dot(x, 51, C('slate', 5)); c.dot(x, 53, C('slate', 5)); c.dot(x, low, C('slate', 1))
        c.rect(17, TOP - 1, 26, TOP - 1, C('slate', 4))
    def hang(c):
        if not SHUT:
            lay(c, length)
        cloth(c, ((13, 15), (28, 15)), ((8, 27), (27, 27)), 'ash', 4, 2, 3, 4, ('wine', 2, (.24, .32)), ((.1, .2), (.6, .7)))
        c.rect(26, 15, 44, 18, C('ash', 4)); c.rect(26, 15, 44, 15, C('ash', 5))
        for j, t in enumerate((5, 4, 4, 2)):                  # the roll, two cords round it
            c.rect(27 - (j in (1, 2)), 18 + j, 45 + (j in (1, 2)), 18 + j, C('ash', t))
        for x in (31, 41):
            c.rect(x, 17, x, 22, C('wine', 2)); c.dot(x + 1, 23, C('wine', 2))
    def foot(c):                                              # wool as it came, in balls
        for x, y, ramp, t in ((46, 51.4, 'wine', 2), (49.4, 53, 'straw', 2), (44.6, 53.4, 'slate', 3)):
            lay(c, ball, x, y, 2.4, 2.3, ramp, (t + 1, t, t - 1, 0), line=(ramp, 0))
        lay(c, wicker, 42, 52, 54, 57)
    return stall(hang, goods, under, foot, up=5)


def stall_empty():
    """Nobody has set anything out here for a long time."""
    def goods(c):
        c.rect(15, 43, 21, 43, C('ash', 3)); c.rect(17, 42, 24, 42, C('ash', 2)); c.dot(30, 43, C('thatch', 2)); c.dot(34, 43, C('thatch', 3)); c.dot(35, 43, C('thatch', 2))
    def hang(c):
        cloth(c, ((13, 17), (40, 15)), ((8, 30), (45, 24)), 'ash', 3, 4, 2, 11)
        c.map(33, 20, ['.xx.', 'xxxx', '.xx.'], {'x': C('ash', 0)})
        patch(c, 19, 22, 5, 4, 'cinder', 3)
    def foot(c):
        lay(c, lambda n: (n.rect(28, 46, 33, 52, C(P, 4)), n.rect(28, 52, 32, 52, C(P, 2)), n.dot(30, 45, C(S, 4)), n.rect(29, 48, 32, 48, C(T, 2)), n.rect(29, 50, 31, 50, C(T, 2))), line=(T, 0))
    return stall(hang, goods, with_a_gap, foot, lamp=45)


def with_a_gap(c):
    boarded(c, 4)


# ------------------------------------------------------------------ the visitors' (market day)

def stall_greens_2():
    """Pepper, smoke and salt: one smells it before one sees it."""
    def goods(c):
        for x, ramp, t in ((14, 'straw', 3), (22, 'rust', 3), (30, 'moss', 2), (38, 'soil', 3)):
            def open_sack(n):
                ball(n, x, 41.4, 3.9, 4, 'ash', (4, 3, 2, 1)); n.rect(x - 3, 38, x + 3, 38, C('ash', 5)); n.rect(x + 1, 38, x + 3, 38, C('ash', 3))
                n.map(x - 3, 33, ['...a...', '..aab..', '..aab..', '.aaabb.', 'aaabbbc'], {'a': C(ramp, t + 1), 'b': C(ramp, t), 'c': C(ramp, t - 1)})
            lay(c, open_sack, line=('soil', 0))
            c.rect(x - 4, 44, x + 4, 44, C(T, 4))
        for x, n, ramp, t in ((18, 3, 'wine', 2), (34, 3, 'ash', 4)):   # sausages, garlic: they hang from the pole
            for k in range(n):
                lay(c, ball, x, 28.5 + k * 2.8, 1.5, 1.7, ramp, (t + 1, t, t - 1, t - 1), line=(ramp, 0))
    def hang(c):
        c.line(5, 21, 1, 57, C(T, 4)); c.line(6, 21, 2, 57, C(T, 2))
        cloth(c, ((13, 15), (41, 16)), ((4, 22), (46, 27)), 'khaki', 3, 3, 3, 6, ('khaki', 1, (.1, .9)))
    return stall(hang, goods, trestles, lamp=45)


def stall_fish_2():
    """The pike hangs highest. It was the biggest, and knew it."""
    def goods(c):
        slab(c, 34, 43)
        for x, y, rows in ((19, 33, SEA), (18, 39, SEA)):
            lay(c, lambda n: n.map(x, y, rows, FISHES), line=('slate', 0))
        def pike(n):                                          # by the tail, from a hook
            n.map(13, 31, ['.t.t.', '.ttt.', '..t..', '.sSw.', 'fsSw.', '.sSwf', '.sSw.', '.sSw.', '.sSw.', 'fsSw.', '.skw.', '.sSw.', '..Sv.'],
                  {'t': C('khaki', 1), 's': C('khaki', 1), 'S': C('khaki', 3), 'w': C('khaki', 5), 'f': C('khaki', 2), 'k': INK, 'v': C('khaki', 4)})
        lay(c, pike, line=('khaki', 0))
        for x, y in ((37, 40), (40, 40), (38.5, 38.4)):       # mussels
            lay(c, ball, x, y, 1.7, 1.4, 'jet', (4, 3, 2, 1), line=('jet', 0))
        wicker(c, 35, 42, 41, 45)
    def hang(c):
        cloth(c, ((13, 15), (41, 17)), ((8, 25), (46, 28)), 'tar', 3, 2, 3, 9, None, ((.1, .24), (.45, .4), (.9, .78)))
        patch(c, 36, 20, 4, 4, 'slate', 2)
    return stall(hang, goods, casks, lamp=45)


def stall_bread_2():
    """A wheel of cheese, a wedge gone. The honey is behind it, where small hands do not reach."""
    def goods(c):
        def cheese(n):
            yy, xx = np.mgrid[0:n.h, 0:n.w]
            top, side = ellipse(n.h, n.w, 18, 36.5, 7.4, 2.7), (np.abs(xx - 18) <= 7) & (yy >= 37) & (yy <= 42)
            n.fill(side, 'straw', np.where(xx < 16, 2, np.where(xx < 21, 1, 0))); n.fill(top, 'straw', 3); n.fill(top & (xx + yy < 52), 'straw', 4)
            wedge = poly(n.h, n.w, [(18, 37), (24, 38.4), (24, 43), (18, 43)])  # what is gone: one sees the heart of it
            n.fill(wedge & (side | top), 'straw', 3); n.fill(wedge & (xx < 19), 'straw', 4)
            for x, y in ((21, 39), (20, 41), (23, 41)):
                n.dot(x, y, C('straw', 1))
        for x in (29, 34):
            lay(c, lambda n: (n.rect(x, 34, x + 3, 40, C('amber', 1)), n.rect(x, 35, x + 1, 39, C('amber', 2)), n.rect(x - 1, 31, x + 4, 33, C(P, 3)), n.rect(x, 31, x + 2, 31, C(P, 4)), n.rect(x, 33, x + 4, 33, C('wine', 2))), line=('amber', 0))
        lay(c, cheese, line=('straw', 0))
        for x, y in ((31, 41), (36, 40), (40, 41.4)):
            lay(c, loaf, x, y, 3.4, 2.7, line=('pale', 0))
    def hang(c):
        cloth(c, ((13, 16), (41, 16)), ((8, 28), (46, 26)), 'rust', 2, 3, 3, 13, ('tan', 3, (.12, .86)))
    def under(c):
        trestles(c)
        lay(c, wicker, 19, 34, 51, 57, line=('thatch', 0)); c.rect(21, 50, 32, 51, C(P, 3)); c.rect(21, 50, 27, 50, C(P, 4))
    return stall(hang, goods, under, lamp=9)


HATS = {
    'felt': ('...443...\n..44332..\n..43332..\n.kkkkkkk.\n443333221\n.2222111.', key(cocoa='.1234') | {'k': C('cocoa', 0)}),
    'straw': ('...554...\n..55443..\n..54433..\n.rrrrrrr.\n555444332\n.3332222.', {'5': C('straw', 4), '4': C('straw', 3), '3': C('straw', 2), '2': C('straw', 1), 'r': C('wine', 2)}),
    'hunter': ('....f...\n...ff...\n..4f33..\n.443332.\n.kkkkkk.\n44333221', key(moss='.1234') | {'k': C('moss', 0), 'f': C(P, 4)}),
    'cap': ('..4433..\n.443332.\n.433322.\n44443333\n33332222', {'4': C('slate', 4), '3': C('slate', 3), '2': C('slate', 2)}),
}


def hat(c, x, y, which):
    rows, k = HATS[which]
    c.map(x, y, rows.split('\n'), k)


def stall_cloth_2():
    """Hats from the other end of the road. One tries them on when nobody is looking."""
    def goods(c):
        c.rect(X0 + 2, 20, X1 - 2, 20, C(T, 3)); c.rect(X0 + 2, 21, X1 - 2, 21, C(T, 1))
        for x, y, which in ((12, 22, 'cap'), (34, 21, 'hunter')):
            lay(c, hat, x, y, which)
        for x in (18, 34):                                    # two heads of wood
            c.rect(x, 41, x + 1, 43, C(T, 2))
        lay(c, hat, 29, 38, 'straw')
        lay(c, hat, 14, 38, 'felt')
    def hang(c):
        cloth(c, ((13, 15), (41, 16)), ((8, 25), (46, 27)), 'chest', 3, 2, 2, 14)
    def foot(c):                                              # the box they came in
        lay(c, lambda n: (n.rect(3, 50, 13, 57, C('umber', 2)), n.rect(3, 50, 5, 57, C('umber', 3)), n.rect(11, 50, 13, 57, C('umber', 1)), n.rect(2, 47, 14, 49, C('umber', 3)), n.rect(2, 47, 11, 47, C('umber', 4)), n.rect(2, 49, 14, 49, C('umber', 1)), n.rect(7, 47, 8, 57, C('wine', 2))))
    return stall(hang, goods, boarded, foot, lamp=9)


# ------------------------------------------------------------------ the crown's other places' (market day, once they have joined)

HERRING = '.t.t. .ttt. ..t.. .sSw. .sSw. .sSw. .sSw. .skw. ..v..'.split()


def stall_salt():
    """Saltmere's: split, salted and hung by the tail, the way they have always kept the winter out."""
    def goods(c):
        c.rect(X0 + 2, 20, X1 - 2, 20, C('thatch', 3)); c.rect(X0 + 2, 21, X1 - 2, 21, C('thatch', 1))
        for x, down, ramp in ((12, 0, 'silver'), (17, 1, 'amber'), (32, 0, 'silver'), (37, 1, 'amber')):
            lay(c, lambda n: n.map(x, 20 + down, HERRING, {'t': C(ramp, 1), 's': C(ramp, 1), 'S': C(ramp, 2), 'w': C(ramp, 4), 'k': INK, 'v': C(ramp, 3)}), line=('slate', 0))
        def salt(n):                                          # a tub of it, and the scoop
            drum(n, 37, 39, 45, 4.4, .3, (43,), T, -1, ()); n.fill(ellipse(n.h, n.w, 37, 39, 3.8, 1.9), P, 5); n.rect(37, 39, 40, 40, C(P, 4))
        lay(c, salt)
    def hang(c):
        cloth(c, ((13, 16), (41, 15)), ((8, 26), (46, 27)), 'woad', 3, 3, 3, 17, (P, 4, (.2, .5, .8)))
    return stall(hang, goods, casks, lamp=45)


def stall_coal():
    """Blackiron's: a hundredweight of the dark, and nails by the pound. The scales have been wiped, once."""
    def goods(c):
        for x, y, r in ((14, 40, 3), (19, 38.6, 3.4), (24, 40, 3), (17, 42, 2.8), (22, 42, 2.8)):
            lay(c, ball, x, y, r, r - .5, 'jet', (4, 3, 2, 1), line=('jet', 0))
        for x, y in ((13, 39), (18, 37), (23, 39), (21, 41)):  # where it was split, it shines
            c.dot(x, y, C('slate', 4)); c.dot(x + 1, y, C('slate', 3))
        for x, h in ((30, 0), (36, 1)):                       # two kegs of nails, heads up
            def keg(n):
                drum(n, x, 39 - h, 45, 2.9, .3, (41 - h, 44), T, -1, ()); n.fill(ellipse(n.h, n.w, x, 39 - h, 2.8, 1.3), S, 1)
                for i in (-2, 0, 2):
                    n.dot(x + i, 38 - h - (i == 0), C(S, 5)); n.dot(x + i, 39 - h - (i == 0), C(S, 3))
            lay(c, keg)
        c.rect(40, 32, 40, 43, C(S, 3)); c.rect(37, 32, 43, 32, C(S, 4)); c.rect(36, 35, 38, 35, C('amber', 2)); c.rect(42, 34, 44, 34, C('amber', 2)); c.dot(37, 33, C(S, 3)); c.dot(37, 34, C(S, 3)); c.dot(43, 33, C(S, 3))
    def hang(c):
        cloth(c, ((13, 15), (41, 16)), ((8, 26), (46, 27)), 'cinder', 3, 2, 3, 21)
        patch(c, 18, 19, 5, 4, 'rust', 2); patch(c, 34, 21, 4, 3, 'ash', 2)
    def foot(c):                                              # the sack that was too heavy to lift
        yy, xx = np.mgrid[0:c.h, 0:c.w]
        lay(c, lambda n: (ball(n, 47, 53, 5, 5, 'ash', (3, 2, 1, 1), yy < 58), n.rect(43, 48, 51, 50, C('jet', 2)), n.rect(44, 47, 47, 48, C('jet', 3)), n.dot(45, 47, C('slate', 4))))
    return stall(hang, goods, boarded, foot, lamp=45)


def sheaf(c, x, y, tall, ramp='thatch', t=3):
    """Reeds bound at the waist, their heads brown."""
    for i in range(-3, 4):
        top = y - tall + abs(i) + (i % 2)
        c.line(x + i * 3 // 2, top, x + i // 2, y - 6, C(ramp, t + 1 - (i > 0) - (i > 2))); c.line(x + i // 2, y - 6, x + i, y, C(ramp, t - (i > 0)))
        if i % 2:
            c.rect(x + i * 3 // 2, top - 2, x + i * 3 // 2, top + 1, C('umber', 3 - (i > 0)))
    c.rect(x - 2, y - 7, x + 2, y - 6, C('wine', 2)); c.dot(x - 2, y - 7, C('wine', 3))


def stall_reeds():
    """The Mirefen's: reeds, and what one does with reeds of a winter evening."""
    def goods(c):
        lay(c, sheaf, 16, 43, 13, line=('thatch', 0))
        def hat(n):                                           # a hat, that has a buyer already
            n.map(24, 31, ['...444...', '..44433..', '..44332..', '.uuuuuuu.', '444433322', '.3332222.'], {'4': C('thatch', 4), '3': C('thatch', 3), '2': C('thatch', 2), 'u': C('moss', 2)})
        lay(c, hat, line=('thatch', 0))
        for x0, x1, y in ((22, 31, 39), (33, 42, 37)):
            lay(c, wicker, x0, x1, y, 45, .3, line=('thatch', 0))
        c.rect(34, 36, 41, 36, C('moss', 3)); c.rect(35, 35, 38, 35, C('moss', 4))
    def hang(c):
        cloth(c, ((13, 17), (41, 15)), ((7, 28), (46, 25)), 'khaki', 2, 4, 2, 23)
    def foot(c):
        lay(c, sheaf, 48, 57, 17)
    return stall(hang, goods, trestles, foot, lamp=45)


def stall_loaves():
    """Greyhold's: garrison bread, laid in courses. It has been leant on, and nothing moved."""
    def goods(c):
        def wall(n):
            for row, (y, first, count) in enumerate(((40, 12, 4), (36, 15, 3), (32, 18, 2))):
                for k in range(count):
                    x, t = first + k * 6, 3 - (k == count - 1)
                    n.rect(x, y, x + 5, y + 3, C('pale', t)); n.rect(x, y, x + 4, y, C('pale', t + 1)); n.rect(x, y + 3, x + 5, y + 3, C('pale', t - 1)); n.rect(x + 5, y, x + 5, y + 3, C('pale', 0)); n.dot(x + 2, y + 1, C('pale', t - 1))
        lay(c, wall, line=('pale', 0))
        c.rect(12, 44, 35, 44, C(T, 4))
        def mallet(n):                                        # for whoever would like a slice
            n.rect(37, 38, 42, 41, C(T, 3)); n.rect(37, 38, 41, 38, C(T, 4)); n.rect(37, 41, 42, 41, C(T, 1)); n.rect(39, 33, 40, 37, C(T, 4)); n.rect(40, 33, 40, 37, C(T, 2))
        lay(c, mallet, line=(T, 0))
    def hang(c):
        cloth(c, ((13, 15), (41, 15)), ((8, 26), (46, 26)), 'silver', 2, 2, 3, 27, ('slate', 2, (.1, .3, .7, .9)))
    return stall(hang, goods, boarded, lamp=45)


def stall_wool():
    """The Frostgate's: fleeces as they came off, and the same in balls for those with time."""
    def goods(c):
        for x, y, rx, ry in ((17, 39.6, 6.4, 4.4), (15, 35.4, 4.6, 3.2)):
            def fleece(n):
                ball(n, x, y, rx, ry, P, (5, 4, 3, 2))
                for i in range(-int(rx) + 2, int(rx) - 1, 3):
                    n.dot(x + i, y - 1 + (i % 2), C(P, 3)); n.dot(x + i + 1, y + (i % 2), C(P, 3)); n.dot(x + i + 1, y - 2 + (i % 2), C(P, 5))
            lay(c, fleece, line=('ash', 0))
        for x, y, ramp in ((27, 41, 'wine'), (33, 41, 'slate'), (39, 41, 'straw'), (30, 37, 'moss'), (36, 37, 'rust')):
            lay(c, ball, x, y, 2.8, 2.7, ramp, (4, 3, 2, 1), line=(ramp, 0))
            c.line(x - 2, y + 1, x + 1, y - 2, C(ramp, 4)); c.line(x - 1, y + 2, x + 2, y - 1, C(ramp, 1))
    def hang(c):
        cloth(c, ((13, 16), (41, 16)), ((8, 27), (46, 27)), 'plaster', 3, 3, 3, 31, ('wine', 2, (.08, .92)))
    def foot(c):                                              # a bale, corded
        lay(c, lambda n: (n.rect(43, 49, 53, 57, C(P, 3)), n.rect(43, 49, 53, 50, C(P, 5)), n.rect(51, 51, 53, 57, C(P, 2)), n.rect(46, 49, 46, 57, C('thatch', 2)), n.rect(50, 49, 50, 57, C('thatch', 1)), n.rect(43, 53, 53, 53, C('thatch', 2))))
    return stall(hang, goods, trestles, foot, lamp=45)


def pieces():
    return dict(stall_greens=stall_greens(), stall_fish=stall_fish(), stall_bread=stall_bread(), stall_cloth=stall_cloth(), stall_empty=stall_empty(),
                stall_greens_shut=shut_up(stall_greens, 'khaki', 3, 2), stall_fish_shut=shut_up(stall_fish, 'ash', 3, 5),
                stall_bread_shut=shut_up(stall_bread, 'plaster', 3, 1), stall_cloth_shut=shut_up(stall_cloth, 'tan', 3, 4),
                stall_greens_2=stall_greens_2(), stall_fish_2=stall_fish_2(), stall_bread_2=stall_bread_2(), stall_cloth_2=stall_cloth_2(),
                stall_salt=stall_salt(), stall_coal=stall_coal(), stall_reeds=stall_reeds(), stall_loaves=stall_loaves(), stall_wool=stall_wool())
