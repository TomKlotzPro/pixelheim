"""The evening of a banquet in the castle's hall: the high table under the crown's cloth, two long tables down the nave with a
place laid for everybody, what is carried in from the kitchen, candles, the season's garlands, the players' boards.

Drawn with the rest of the furniture (furniture.py). A long table is seen from its foot: whoever eats at it sits on either
side of it, so its picture is sorted by its far end and everybody at it is in front of it."""
from things_shapes import *
from masonry import grid_of

IRON, OAK, PEWTER = 'blackiron', 'cocoa', 'tar'
LINEN = 'ivory'

# ---------------------------------------------------------------- small things, by hand: a letter a tone
F = {**key(rust='UVWXYZ', gilt='56789', wine='FGHIJ', moss='KLMNO', tar='uvwxyz', ivory='abcde', tan='pqrst', umber='12340'), 'k': INK,
     'B': C('leaf', 3), 'C': C('leaf', 4), 'D': C('leaf', 5), 'R': C('red', 2), 'S': C('red', 3), 'T': C('red', 1), '!': C('hair', 2), '+': C('hair', 3), '-': C('hair', 1)}
PLATE = ['.zzyy.', 'zyxxyx', 'yxxxxw', '.xwww.']                       # a pewter plate from a little above
CUP = ['.zyx', 'yGGw', 'zyxw', 'yyxw', '.xw.']
CUP_LEFT = ['zyx.', 'yGGw', 'zyxw', 'yyxw', '.xw.']
SPOON = ['zy', '.x', '.x', '.w']
ON_PLATES = [['.WX.', 'VWWC'], ['DC.t', 'CBss'], ['.89.', 'S788'], ['tts.', 'srXW'], ['XWCD', '.VB.'], ['.ts.', 'sr+!'], ['SRe.', 'RTdd'], ['W89.', 'VV8D'], ['.CD.', 'tsBC'], ['XX.t', 'VWsr']]
LEFT_ON_PLATES = [['....', '.dc.'], ['..d.', '.s..'], ['.d..', '..c.'], ['....', 'V.c.'], ['.c..', '.ds.'], ['....', '.B..'], ['..c.', 'd...'], ['....', '..8.'], ['.s..', '....'], ['d...', '..V.']]
CRUST = [['.ts.', 'tssr', '.rq.'], ['ts.', 'srq'], ['.tts', 'tdds', 'rssr'], ['tt', 'sr']]
APPLE = ['.L.', 'JIH', 'IHG', '.G.']
SALT = ['.e.', 'yed', 'yxw', '.w.']


def linen(c, m, light=4):
    """A cloth seen from above: bright, its folds from the press still in it, its far side towards the light."""
    c.fill(m, LINEN, light)
    c.fill(m & ~move(m, -1, 0), LINEN, light - 1)


# ---------------------------------------------------------------- the tables

SEATS = [18, 44, 70, 96, 122]                                             # where a long table's guests sit, down its picture
LONG = 142


def long_table(kind, state):
    """Nine feet of oak under a white cloth and a red runner, seen from its foot; five places on each side. `state`: 'laid' (clean plates),
    'served', 'left' (bones, crumbs, a spill). `kind`: no two tables were laid by the same hand."""
    c, yy, xx = canvas(34, LONG + 20)
    y1 = LONG + 16
    for x in (4, 27):                                                     # its two near feet
        c.rect(x, y1 - 5, x + 2, y1, C(OAK, 2)); c.rect(x, y1 - 5, x, y1, C(OAK, 4)); c.rect(x + 2, y1 - 5, x + 2, y1, C(OAK, 0))
    c.rect(2, 2, 31, LONG, C(LINEN, 4)); c.rect(31, 2, 31, LONG, C(LINEN, 2)); c.rect(30, 2, 30, LONG, C(LINEN, 3)); c.rect(2, 2, 31, 2, C(LINEN, 3))
    for y in (31 + kind * 5, 64 - kind * 3, 110 + kind * 4):              # the folds it was kept in
        c.rect(3, y, 29, y, C(LINEN, 3))
    for x, y, n in ((2, 14, 6), (2, 52, 8), (2, 104, 7), (31, 30, 7), (31, 78, 6), (31, 118, 8)):      # where it turns over the edge
        c.rect(x, y, x, y + n, C(LINEN, 1 if x > 9 else 3))
    drop = LONG + 10
    c.rect(2, LONG + 1, 31, drop, C(LINEN, 3)); c.rect(2, LONG, 31, LONG, C(LINEN, 4)); c.rect(2, LONG + 1, 31, LONG + 1, C(LINEN, 2))
    for x, w in ((5, 1), (9, 0), (23, 1), (28, 1)):                       # what hangs of it, in folds
        c.rect(x, LONG + 2, x + w, drop, C(LINEN, 2)); c.dot(x - 1, LONG + 3, C(LINEN, 4))
    for x in range(2, 32):
        low = drop + (1 if (x + 2) % 9 in (3, 4, 5) else 0)
        c.dot(x, low, C(LINEN, 2)); c.dot(x, drop - 1, C('wine', 2) if x % 2 else C(LINEN, 2))
    c.rect(12, 2, 21, drop + 1, C('wine', 2)); c.rect(12, 2, 12, drop + 1, C('gilt', 2)); c.rect(21, 2, 21, drop + 1, C('gilt', 1)); c.rect(13, 2, 13, drop, C('wine', 3)); c.rect(20, 2, 20, drop, C('wine', 1))
    for y in range(9, LONG - 4, 13):                                      # lozenges, as on the great carpet
        c.map(15, y, ['.7..', '7.7.', '.6..'], F)
    c.rect(12, LONG + 1, 21, LONG + 1, C('wine', 1)); c.rect(13, LONG + 2, 20, drop, C('wine', 1)); c.rect(13, LONG + 2, 14, drop, C('wine', 2))
    c.rect(12, drop + 1, 21, drop + 1, C('gilt', 2)); c.map(12, drop + 2, ['7.7.7.7.7.', '6...6...6.'], F)
    c.map(15, LONG + 4, ['7..7', '8778', '7887'], F)
    g = rng(31 + kind)
    for i, y in enumerate(SEATS):
        for side in (0, 1):
            n = i * 2 + side + kind * 3
            px, py = (4, y - 6) if not side else (24, y - 6)
            lay(c, lambda n_: n_.map(px, py, PLATE, F), line=(LINEN, 1))
            food = {'laid': None, 'served': ON_PLATES[n % 10], 'left': LEFT_ON_PLATES[n % 10]}[state]
            if food:
                c.map(px + 1, py + 1, food, F)
            cx, cy = (6 + n % 2, y - 14 + n % 3) if not side else (24 - n % 2, y - 14 + (n + 1) % 3)
            if state == 'left' and n % 5 == 2:                            # one has gone over
                c.map(cx - 1, cy + 2, ['.GH..', 'GHHG.', '.GG..'], F)
                lay(c, lambda n_: n_.map(cx, cy + 1, ['zyyyx', 'yxxxG', '.wwwx'], F), line=(LINEN, 1))
            else:
                lay(c, lambda n_: n_.map(cx, cy, CUP if side else CUP_LEFT, F), line=(LINEN, 1))
            if state != 'laid' or n % 3 == 0:
                c.map(11 - n % 2 if not side else 21 + n % 2, y - 2 + n % 3, CRUST[n % 4][:2 if state == 'left' else 3], F)
            if state == 'laid':
                c.map(3 if not side else 30, y - 1, ['z', 'y', 'x'], F)
            if state == 'left':
                for _ in range(4):
                    c.dot(px + int(g.integers(-1, 8)), py + int(g.integers(-3, 8)), C('tan', int(g.integers(2, 4))))
    c.c[:, :2] = -1
    return pieced(c, 16)


def pieced(cels, foot, **facts):
    """Its line and an empty pixel round it. Sorted by its far end (`foot` on the first row): everybody at it is in front."""
    many = cels if isinstance(cels, list) else [cels]
    out = []
    for one in many:
        n = Cel(one.w + 4, one.h + 4)
        n.put(one, 2, 2)
        ink(n)
        out.append(n)
    ys, xs = np.nonzero(np.any([c.a for c in out], axis=0))
    return done(out if isinstance(cels, list) else out[0], foot + 2, **{k: [v[0] + 2, v[1] + 2] for k, v in facts.items()})


def bench_long():
    """What they sit on, the length of the table: one plank, polished by those who came before."""
    c, yy, xx = canvas(11, LONG + 8)
    for x in (2, 7):
        c.rect(x, LONG, x + 1, LONG + 5, C(OAK, 2)); c.rect(x, LONG, x, LONG + 5, C(OAK, 3))
    c.rect(1, 2, 9, LONG - 1, C('oak', 3)); c.rect(1, 2, 1, LONG - 1, C('oak', 4)); c.rect(9, 2, 9, LONG - 1, C('oak', 1)); c.rect(8, 2, 8, LONG - 1, C('oak', 2))
    g = rng(5)
    for _ in range(26):                                                   # its grain runs the way it does
        x, y, n = int(g.integers(3, 8)), int(g.integers(3, LONG - 14)), int(g.integers(5, 13))
        c.rect(x, y, x, y + n, C('oak', 2 if g.random() < .7 else 4))
    c.rect(1, LONG, 9, LONG + 2, C('oak', 2)); c.rect(1, LONG, 9, LONG, C('oak', 5)); c.rect(1, LONG + 2, 9, LONG + 2, C('oak', 0))
    return pieced(c, 5)


CROWN = ['..8...8...8..', '..7...8...7..', '.878.878.878.', '.888888888887', '.877777777776', '..R7.7R7.7R..', '.87777777776.']
SEAL = ['88888888888', '8eeeeeeeee7', '8deeeeeeed7', '8edeeeeede7', '8eedeRedee7', '8eeeTRTeee7', '77777777777']
SWAGS = [2, 32, 63, 93, 124]
HIGH = [14, 35, 56, 77, 98, 119, 140]                                     # its seven places across, the hero's the middle one


def table_high(crowned, state):
    """The high table, across the foot of the throne: white linen, and the crown's red cloth down to the floor (the courier's, before there
    was a crown), hung in swags between gold cords."""
    c, yy, xx = canvas(156, 37)
    y0, y1, ym = 3, 33, 17                                                # its far edge, the floor, where the cloth turns over
    c.rect(2, y0, 153, ym, C(LINEN, 4)); c.rect(2, y0, 153, y0, C(LINEN, 3)); c.rect(152, y0, 153, ym, C(LINEN, 3))
    for x in (38, 74, 117):
        c.rect(x, y0 + 1, x, ym - 1, C(LINEN, 3))
    body = (xx >= 2) & (xx <= 153) & (yy > ym) & (yy <= y1)
    fold = np.array([2, 1, 1, 1, 1, 0, 0, 1, 1, 2, 1, 1, 1, 0, 1, 1, 1, 1, 0])[(xx + (xx // 19) * 3) % 19]
    c.fill(body, 'red', fold); c.fill(body & (yy == ym + 1), 'red', 0)
    c.rect(2, ym, 153, ym, C('gilt', 3)); c.rect(2, ym - 1, 153, ym - 1, C(LINEN, 3))
    c.fill(body & (yy >= y1 - 2), 'gilt', np.where(fold > 0, 2, 1)); c.fill(body & (yy == y1 - 2), 'gilt', np.where(fold > 0, 3, 2)); c.fill(body & (yy == y1), 'gilt', np.where(fold > 0, 1, 0))
    for x0 in SWAGS:                                                      # the linen's own hem over it, in swags
        x = np.arange(x0, min(154, x0 + 31))
        deep = ym + 2 + (np.sin((x - x0) / 30 * np.pi) * 3.4).astype(int)
        for a, b in zip(x, deep):
            c.rect(a, ym + 1, a, b, C(LINEN, 3 if (a - x0) % 9 > 1 else 2)); c.dot(a, b, C(LINEN, 2)); c.dot(a, b + 1, C('red', 0)); c.dot(a, ym + 1, C(LINEN, 4))
    for x in SWAGS[1:]:                                                   # and a gold cord with its tassel where two meet
        c.map(x - 2, ym, ['.898.', '.797.', '..8..', '.787.', '.787.', '.676.'], F)
    mark = CROWN if crowned else SEAL
    c.map(78 - len(mark[0]) // 2, ym + 6, mark, F)
    for i, x in enumerate(HIGH):
        if i == 3:                                                        # the hero's: gilt, and a glass
            lay(c, lambda n: n.map(x - 3, y0 + 5, ['.9988..', '9877787', '8777776', '.87666.'], F), line=(LINEN, 1))
        else:
            lay(c, lambda n: n.map(x - 3, y0 + 5 + i % 2, PLATE, F), line=(LINEN, 1))
        food = {'laid': None, 'served': ON_PLATES[(i * 3 + 1) % 10], 'left': LEFT_ON_PLATES[i]}[state]
        if food:
            c.map(x - 2, y0 + 6 + (i % 2 if i != 3 else 0), food, F)
        lay(c, lambda n: n.map(x + 6, y0 + 3 + i % 2, CUP if i != 3 else ['8.8', '9H8', '887', '.7.', '876'], F), line=(LINEN, 1))
        if state != 'laid' and i % 2 == 0:
            c.map(x - 8, y0 + 9, CRUST[i // 2][:3 if state == 'served' else 2], F)
    if state == 'left':
        g = rng(77)
        for _ in range(26):
            c.dot(int(g.integers(5, 150)), int(g.integers(y0 + 3, ym - 1)), C('tan', int(g.integers(2, 4))))
    c.c[:, :2] = -1; c.c[:, 154:] = -1
    from furniture import stand
    return stand(c, 9, 1)


def chair_high(hero=False):
    """What stands behind the high table: seven chairs with a red back. The hero's has a gilt frame, a taller back, and a cushion, for the view."""
    w, h = (22, 34) if hero else (18, 26)
    c, yy, xx = canvas(w, h)
    a, b = 2, w - 3
    back = (xx >= a + 2) & (xx <= b - 2) & (yy >= 5) & (yy <= h - 10)
    if hero:
        back |= ellipse(h, w, (a + b) / 2, 6.5, (b - a) / 2 - 2, 4.6) & (yy < 7)
    frame = grow(back) | move(grow(back), 0, -1) | move(grow(back), 0, 1)
    ramp, t = ('gilt', 2) if hero else (OAK, 3)
    c.fill(frame, ramp, t); c.fill(frame & ~move(frame, 1, 1), ramp, t + 1); c.fill(frame & ~move(frame, -1, -1), ramp, t - 1)
    c.fill(back, 'wine', 2); c.fill(back & ~move(back, 1, 1), 'wine', 1); c.fill(back & (xx > b - 5), 'wine', 1); c.fill(back & (xx == a + 4), 'wine', 3)
    for y in range(9, h - 11, 5):                                         # its buttons
        for x in ((w // 2 - 4, w // 2 + 3) if hero else (w // 2 - 3, w // 2 + 2)):
            c.dot(x + (y // 5) % 2, y, C('gilt', 2))
    for x in (a, b - 2):
        c.rect(x, 5 if not hero else 7, x + 2, h - 3, C(ramp, t)); c.rect(x, 5 if not hero else 7, x, h - 3, C(ramp, t + 1)); c.rect(x + 2, 6 if not hero else 8, x + 2, h - 3, C(ramp, t - 1))
        lay(c, lambda n: n.map(x, 2 if not hero else 4, ['.8.', '887', '776'], F))
    if hero:
        lay(c, lambda n: n.map(w // 2 - 4, 0, ['8..8..8', '87.8.87', '8878887', '7777776'], F))
    c.rect(a, h - 9, b, h - 7, C('wine', 3)); c.rect(a, h - 7, b, h - 7, C('wine', 1)); c.rect(a, h - 6, b, h - 5, C(ramp, t - 1))
    n = Cel(w + 4, h + 4); n.put(c, 2, 2); ink(n)
    return done(n, w // 2 + 2)


# ---------------------------------------------------------------- lights

def candles_three(frame, left=(5, 6, 4)):
    """Three candles on one gilt stem, one a finger shorter; `left`: how much there is of each by now."""
    from furniture import candle
    c, yy, xx = canvas(19, 30)
    y1 = 26
    c.map(5, y1 - 3, ['..787..', '.88777.', '8777766'], F)
    c.rect(8, y1 - 13, 9, y1 - 3, C('gilt', 2)); c.rect(8, y1 - 13, 8, y1 - 3, C('gilt', 3)); c.map(7, y1 - 9, ['8876', '7766'], F)
    c.map(2, y1 - 15, ['7............7', '87..........87', '.87..8887..77.', '..8778..7787..'], F)
    c.map(1, y1 - 16, ['8877......8877'], F); c.map(6, y1 - 15, ['.8877.'], F)
    at = [candle(c, x, y, n, frame + i) for i, (x, y, n) in enumerate(((2, y1 - 17, left[0]), (8, y1 - 16, left[1]), (12, y1 - 17, left[2])))]
    return c, at[1]


def candle_low(frame, n=5):
    """One candle in a pewter dish; it has been burning a while."""
    from furniture import candle
    c, yy, xx = canvas(13, 18)
    c.map(2, 11, ['.zyyyx..', 'zyxxxxw.', '.xwwwv.x', '......x.'], F)
    at = candle(c, 5, 11, n, frame)
    c.dot(4, 11, C(LINEN, 3)); c.dot(7, 11, C(LINEN, 2))
    return c, at


# ---------------------------------------------------------------- the season's green: leaves on a cord, what flowers or ripens then among them

def sprigs(season):
    """What a garland is tied of: the leaves, then what is stuck between them, each a few pixels by hand."""
    leaf = {'spring': [('leaf', 3, 4, 5)], 'summer': [('leaf', 2, 3, 4)], 'autumn': [('rust', 2, 3, 4), ('amber', 1, 2, 3), ('moss', 2, 3, 4)], 'winter': [('pine', 1, 2, 3), ('pine', 2, 3, 4)]}[season]
    key_ = lambda *tones: {ch: C(*t) for ch, t in zip('abcde', tones)}
    bloom = {'spring': [(['.a.', 'aba', '.a.'], key_(('petal', 3), ('gilt', 3))), (['aa', 'ab'], key_(('petal', 4), ('petal', 2))), (['.a', 'ab'], key_(('lilac', 3), ('lilac', 1)))],
             'summer': [(['.aa.', 'abba', 'abba', '.ac.'], key_(('gilt', 3), ('cocoa', 2), ('gilt', 2))), (['.a.', 'aba', '.b.'], key_(('red', 2), ('red', 1))), (['aa', 'ab'], key_(('blue', 3), ('blue', 1)))],
             'autumn': [(['.aa', 'aab', 'abb'], key_(('wine', 3), ('wine', 1))), (['a..', 'ba.', '.ba', '..b'], key_(('thatch', 5), ('thatch', 3))), (['.c.', 'aab', 'abb'], key_(('hair', 2), ('hair', 1), ('moss', 2)))],
             'winter': [(['ab', 'bb'], key_(('red', 3), ('red', 1))), (['a.a', '.b.', 'a.a'], key_(('hoar', 4), ('hoar', 3))), (['.c.', 'aab', 'abb'], key_(('hair', 3), ('hair', 2), ('leaf', 3)))]}[season]
    return leaf, bloom


def tied(c, path, season, seed, thick=2, blooms=6):
    """A garland along `path`: small leaves off it both ways, darker under, lit over; then what is stuck in it."""
    leaf, bloom = sprigs(season)
    g = rng(seed)
    n = Cel(c.w, c.h)
    for i, (x, y) in enumerate(path):
        for _ in range(2):
            ramp, lo, mid, hi = leaf[int(g.integers(0, len(leaf)))]
            a, b = int(g.integers(-thick, thick + 1)), int(g.integers(-1, thick + 1))
            tone = lo if b > thick - 1 else hi if b < 0 or a < -1 else mid
            n.dot(x + a, y + b, C(ramp, tone)); n.dot(x + a + (1 if a >= 0 else -1), y + b, C(ramp, tone)); n.dot(x, y, C(ramp, lo))
    for i in range(blooms):
        x, y = path[int((i + .5 + (g.random() - .5) * .4) * len(path) / blooms)]
        rows, k = bloom[(i + seed) % len(bloom)]
        n.map(x - 1, y - 1 + i % 2, rows, k)
    ink(n)
    c.put(n, 0, 0)


def garland(season):
    """Round a pillar's head and down both its sides, tied by whoever was tall enough."""
    c = Cel(34, 34)
    ring = [(6 + i, 8 + round(np.sin(i / 21 * np.pi) * 6)) for i in range(22)]
    seed = {'spring': 3, 'summer': 8, 'autumn': 12, 'winter': 21}[season]
    tied(c, [(6, 8 + i) for i in range(17)], season, seed + 1, 1, 3); tied(c, [(27, 8 + i) for i in range(14)], season, seed + 2, 1, 2)
    tied(c, ring, season, seed, 2, 5)
    return done(c, 16)


def swag(season):
    """One of the five that hang along the high table's front."""
    c = Cel(40, 18)
    tied(c, [(5 + i, 5 + round(np.sin(i / 30 * np.pi) * 5)) for i in range(31)], season, {'spring': 5, 'summer': 2, 'autumn': 9, 'winter': 14}[season], 2, 6)
    return done(c, 20)


def posy(season):
    """What grows then, in the jug it was picked in."""
    c = Cel(22, 26)
    leaf, bloom = sprigs(season)
    g = rng({'spring': 4, 'summer': 7, 'autumn': 5, 'winter': 9}[season])
    n = Cel(22, 26)
    for i in range(46):
        a, r = g.random() * np.pi, g.random() ** .6 * 7
        ramp, lo, mid, hi = leaf[int(g.integers(0, len(leaf)))]
        x, y = int(10 + np.cos(a) * r * 1.05), int(14 - np.sin(a) * r * 1.1)
        n.rect(x, y, x + 1, y, C(ramp, hi if x < 9 and y < 10 else mid if y < 13 else lo))
    for i, (x, y) in enumerate(((5, 10), (12, 8), (9, 5), (15, 11), (8, 11), (12, 12))):
        rows, k = bloom[i % len(bloom)]
        n.map(x - 1, y - 1, rows, k)
    ink(n); c.put(n, 0, 0)
    lay(c, lambda n_: n_.map(6, 13, ['tssrrrrq', 'ssrrrrqp', '.srrrrq.', '.ssrrqq.', 'ssrrrrqp', 'ssrrrrqp', '.srrrqp.'], F))
    return done(c, 10)


# ---------------------------------------------------------------- what is eaten. Each stands on its dish, whose foot is the table

def dish(w=30, h=26):
    c, yy, xx = canvas(w, h)
    return c, yy, xx, w // 2 - 1, h - 5


def platter(c, cx, y, rx, ry=2.8, ramp=PEWTER, t=4):
    """An oval dish seen from a little above: its rim lit on the left, its well in shade."""
    m = ellipse(c.h, c.w, cx, y, rx, ry)
    c.fill(move(m, 0, 1), ramp, t - 2); c.fill(m, ramp, t); c.fill(ellipse(c.h, c.w, cx + .3, y + .1, rx - 1.8, ry - 1.1), ramp, t - 1)
    c.fill(m & ~move(m, 1, 1), ramp, t + 1)


def served(c, cx):
    n = Cel(c.w + 2, c.h + 2); n.put(c, 1, 1); ink(n)
    return done(n, cx + 1)


def dish_greens():
    c, yy, xx, cx, y = dish(26, 22)
    for x, dy, r in ((6, -5, 3.6), (12, -7, 4.4), (18, -5, 3.6)):
        ball(c, x, y + dy, r, r * .8, 'leaf', (5, 4, 4, 3))
    c.map(3, y - 9, ['..D..C..D.D..C..', '.DC.DCCD.DCCDC..', 'DCCDCBCDCBCCBCD.', 'CBCCBDCBCDCBDCCB', '.BCDCBBCBCCBCBB.'], F)
    c.map(8, y - 6, ['SR', 'Re'], F); c.map(15, y - 7, ['SR', 'Re'], F); c.map(12, y - 4, ['ee', 'RS'], F)
    bowl = ellipse(c.h, c.w, 11.5, y - 2, 9.5, 5) & (yy >= y - 3)
    c.fill(bowl, 'timber', 3); c.fill(bowl & (yy == y - 3), 'timber', 5); c.fill(bowl & (xx > 15), 'timber', 2); c.fill(bowl & (yy >= y + 1), 'timber', 1); c.fill(bowl & (yy == y) & (xx < 14), 'timber', 4)
    return served(c, 11)


def dish_lamb():
    c, yy, xx, cx, y = dish(28, 22)
    platter(c, cx, y - 1, 11.5, 3)
    c.map(4, y - 8, ['.........VWXW...', '......VWXYYYXV..', 'e..VWXYYZYYXXWV.', 'edVWXYYYXXXXWWV.', 'eesWXXXXXWWWWVU.', '.e.VVWWWWWWVVU..', '....VVVVVVVUU...'], F)
    c.map(8, y - 7, ['...D...D', '..D.D.D.'], F)                                               # rosemary
    for x, a in ((2, '89'), (5, '98'), (17, '89'), (20, '98')):
        lay(c, lambda n: n.map(x, y - 3, ['.9%s' % a[0], '9877', '.76.'], F), line=('rust', 0))
    c.map(10, y - 2, ['CB.DC.B'], F)
    return served(c, cx)


def dish_strawberries():
    c, yy, xx, cx, y = dish(24, 24)
    heap = ['......CD.....', '.....CSRC....', '...CDRSRTD...', '..CSRCRRCSR..', '.CRSRTDSRCRC.', 'DSRTCSRTCRSRT', 'RRTRSRRTRRTRT']
    c.map(4, y - 13, heap, F)
    for x, dy in ((7, -8), (11, -10), (13, -7), (9, -7), (15, -8)):
        c.dot(x, y + dy, C('gilt', 3))
    bowl = ellipse(c.h, c.w, 10.5, y - 6, 8.5, 4) & (yy >= y - 6)
    c.fill(bowl, 'mist', 4); c.fill(bowl & (xx > 13), 'mist', 2); c.fill(bowl & (yy == y - 6), 'mist', 5); c.fill(bowl & (yy >= y - 3), 'mist', 1)
    c.map(8, y - 3, ['.332.', '.342.', '34432'], {q: C('mist', int(q)) for q in '1234'})
    c.map(2, y - 6, ['ee', '.ed'], F)
    return served(c, 10)


def dish_fish():
    """From Saltmere, the length of an arm, caught that morning; it still looks surprised."""
    c, yy, xx, cx, y = dish(32, 18)
    platter(c, cx, y - 1, 13.5, 3)
    K = {**{q: C('slate', int(q)) for q in '12345'}, 'm': C('mist', 5), 'n': C('mist', 3), 'o': C('mist', 4), 'e': INK, 'r': C('coral', 2)}
    c.map(3, y - 9, ['.........2323.........', '......12333332111.....', '...12234444333322...12', '.122344555443333221232', '1me345n4n4n4n433222232', '12r44onononoon33221.21', '.2oooomomomoonn211...1', '...nnoooooonnn21......'], K)
    for x in (9, 15):                                                                              # lemon, laid on
        lay(c, lambda n: n.map(x, y - 7, ['.99.', '9ee8', '.88.'], F), line=('slate', 1))
    c.map(4, y - 1, ['CD.B'], F); c.map(21, y - 1, ['D.CB'], F)
    return served(c, cx)


def dish_melons():
    c, yy, xx, cx, y = dish(28, 22)
    platter(c, cx, y - 1, 11.5, 2.8)
    ball(c, 8, y - 7, 5.4, 5.2, 'moss', (4, 4, 3, 2))
    for x in (5, 8, 11):
        c.line(x, y - 11, x - (x < 8) + (x > 8), y - 3, C('moss', 2))
    c.dot(8, y - 12, C('moss', 1)); c.dot(9, y - 13, C('moss', 1))
    for x, dy in ((13, 0), (17, 1)):                                                               # two slices leaning on it
        lay(c, lambda n: n.map(x, y - 10 + dy, ['..+N', '.++N', '+!+N', '!!+N', '!+!N', '+!+N', '.++N', '..+N'], {**F, 'N': C('moss', 3)}), line=('hair', 0))
        c.dot(x + 1, y - 7 + dy, C(LINEN, 4))
    return served(c, cx)


def dish_soup():
    """Cold, green, in the good tureen. One is told it is meant to be."""
    c, yy, xx, cx, y = dish(28, 24)
    bowl = ellipse(c.h, c.w, 12.5, y - 6, 10, 7) & (yy >= y - 7)
    c.fill(bowl, 'mist', 4); c.fill(bowl & (xx > 16), 'mist', 3); c.fill(bowl & (xx > 19), 'mist', 2); c.fill(bowl & (yy > y - 2), 'mist', 2)
    c.fill(bowl & (yy == y - 3), 'blue', 2); c.map(7, y - 4, ['.b.b.b.b', 'b.b.b.b.'], {'b': C('blue', 1)})
    top = ellipse(c.h, c.w, 12.5, y - 8, 10, 2.8)
    c.fill(top, 'mist', 5); c.fill(ellipse(c.h, c.w, 12.6, y - 7.7, 8, 1.8), 'leaf', 5); c.fill(ellipse(c.h, c.w, 14, y - 7.4, 6, 1.2), 'leaf', 4)
    c.map(8, y - 9, ['.e.D..', 'ee...D'], F)
    c.rect(1, y - 6, 2, y - 4, C('mist', 4)); c.rect(23, y - 6, 24, y - 4, C('mist', 2)); c.dot(1, y - 5, C('mist', 2))
    lay(c, lambda n: (n.line(17, y - 9, 22, y - 17, C(PEWTER, 4)), n.line(18, y - 9, 23, y - 17, C(PEWTER, 2)), n.dot(22, y - 18, C(PEWTER, 5))))
    c.map(8, y, ['.2222222.', '233333321'], {q: C('mist', int(q)) for q in '123'})
    return served(c, 12)


def crust(c, cx, y, rx, h, lattice=True, flat=.36):
    """A raised pie: its side pinched all round, its lid gold, darker where the oven was hotter."""
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    lid = ellipse(c.h, c.w, cx, y - h, rx, rx * flat)
    side = np.zeros_like(lid)
    for k in range(h + 1):
        side |= move(lid, 0, k)
    c.fill(side, 'pale', 2); c.fill(side & (xx > cx + rx * .35), 'pale', 1); c.fill(side & ((xx + 2) % 4 == 0) & (yy > y - h + 1), 'umber', 2); c.fill(side & ~move(side, 0, -1), 'umber', 1)
    c.fill(lid, 'pale', 3); c.fill(lid & (np.hypot((xx - cx) / rx + .4, (yy - y + h) / (rx * flat) + .5) < .8), 'pale', 4)
    rim = lid & ~ellipse(c.h, c.w, cx, y - h, rx - 2, rx * flat - 1.3)
    c.fill(rim, 'pale', np.where((xx + yy) % 4 < 2, 4, 2))
    if lattice:
        inside = ellipse(c.h, c.w, cx, y - h, rx - 2, rx * flat - 1.3)
        c.fill(inside & ((xx + yy * 2) % 6 < 2), 'wine', 2); c.fill(inside & ((xx - yy * 2) % 6 < 1), 'pale', 4)


def dish_pies():
    c, yy, xx, cx, y = dish(32, 22)
    platter(c, cx, y - 1, 13, 2.8)
    crust(c, 20, y - 3, 6.6, 3)
    n = Cel(c.w, c.h); crust(n, 10, y - 2, 7.6, 4, lattice=False)
    n.map(7, y - 7, ['..4..', '.4.4.', '4.4.4'], {'4': C('umber', 1)})
    ink(n); c.put(n, 0, 0)
    return served(c, cx)


def dish_game():
    """A pheasant, roast, with its own tail put back by a cook who has seen it done."""
    c, yy, xx, cx, y = dish(34, 26)
    platter(c, cx - 2, y - 1, 12, 3)
    T_ = {**{q: C('chestnut', int(q)) for q in '1234'}, 'w': C(LINEN, 3)}
    lay(c, lambda n: n.map(17, y - 14, ['........34', '..34..3443', '.3443.4w23', '34w34w3w2.', '3434w432..', '4w343w42..', '343432....', '.3321.....'], T_))
    c.map(4, y - 8, ['.....VWWV.......', '...VWXYYXWV.....', '.VWXYYZYYXXWV...', '.WXYYYYXXXXWWVed', 'VWXXYXXXXWWWVUee', '.VWWXXWWWWVVUeed', '..VVWWVVVVUU..e.'], F)
    c.map(8, y - 4, ['V...', '.VV.'], F)
    for x in (2, 6, 18):
        lay(c, lambda n: n.map(x, y - 3, ['.JH.', 'JIHG', '.HG.'], F), line=('rust', 0))
    c.map(11, y - 2, ['DC.BCD'], F)
    return served(c, cx - 2)


def dish_pumpkins():
    c, yy, xx, cx, y = dish(30, 26)
    platter(c, cx, y - 1, 12.5, 3)
    for x, r, t in ((8, 5, (3, 2, 2, 1)), (20, 5, (3, 2, 1, 1)), (11, 5.4, (4, 3, 2, 1)), (17, 5.4, (3, 3, 2, 1)), (14, 5.4, (4, 3, 2, 2))):
        ball(c, x, y - 7, r, 6.6, 'hair', t)
    for x in (9, 12, 16, 19):
        c.line(x, y - 11, x - (x < 14) + (x > 14), y - 2, C('hair', 1))
    c.fill(ellipse(c.h, c.w, 14, y - 12, 6, 2), 'hair', 0); c.fill(ellipse(c.h, c.w, 14, y - 11.6, 5, 1.4), 'flame', 2); c.map(11, y - 12, ['.e..D.'], F)
    lay(c, lambda n: n.map(19, y - 16, ['...L..', '..!M..', '.+!!-.', '+!!--.', '.---..'], F))         # its lid, set aside on it
    return served(c, cx)


def pot(c, cx, y, r, inside):
    """Iron, black, as wide as it is high, two ears and three feet; what is in it comes to the brim."""
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    ball(c, cx, y - r * .8, r, r * .86, IRON, (4, 3, 2, 1), yy > y - r * 1.25)
    c.fill(ellipse(c.h, c.w, cx, y - r * 1.25, r * .94, 2.8), IRON, 4); inside(ellipse(c.h, c.w, cx, y - r * 1.2, r * .94 - 1.6, 1.8))
    for x in (cx - r * .7, cx + r * .6):
        c.rect(int(x), y - 1, int(x) + 1, y + 1, C(IRON, 1))
    c.map(int(cx - r - 1), int(y - r), ['43', '4.', '32'], {q: C(IRON, int(q)) for q in '234'}); c.map(int(cx + r), int(y - r), ['32', '.2', '21'], {q: C(IRON, int(q)) for q in '123'})


def ladle(c, x, y, up=9):
    lay(c, lambda n: (n.line(x, y, x + 4, y - up, C('timber', 4)), n.line(x + 1, y, x + 5, y - up, C('timber', 2))))


def dish_stew():
    """The long stew. It went on at the first snow; nobody has seen the bottom of it since."""
    c, yy, xx, cx, y = dish(28, 28)
    def inside(m):
        c.fill(m, 'rust', 2); c.fill(m & (xx < cx), 'rust', 3)
    pot(c, cx, y, 9, inside)
    c.map(8, y - 13, ['.+!.D..Y.', 'WX.Y.+!W.'], F)
    ladle(c, 16, y - 12)
    return served(c, cx)


def dish_pot():
    """Sela's own, off its hook. She has walked beside it all the way from the inn."""
    c, yy, xx, cx, y = dish(28, 26)
    b = ellipse(c.h, c.w, cx, y - 6, 9.5, 7.6) & (yy > y - 11)
    c.fill(b, 'tan', 2); c.fill(b & (xx < cx - 2), 'tan', 3); c.fill(b & (xx > cx + 4), 'tan', 1); c.fill(b & (yy > y - 1), 'tan', 0); c.fill(b & (np.hypot(xx - cx + 5, yy - y + 8) < 1.8), 'tan', 4)
    c.fill(b & (yy == y - 6), 'umber', 1); c.fill(b & (yy == y - 5) & (xx % 4 < 2), LINEN, 2)
    m = ellipse(c.h, c.w, cx, y - 11, 9.5, 2.8)
    c.fill(m, 'tan', 3); c.fill(m & (xx < cx), 'tan', 4); c.fill(ellipse(c.h, c.w, cx, y - 10.7, 7.6, 1.8), 'hair', 1); c.fill(ellipse(c.h, c.w, cx - 1, y - 10.4, 5.4, 1.1), 'hair', 2)
    c.map(8, y - 12, ['.W..D...', 'XWe.X.CD'], F)
    ladle(c, 15, y - 11, 8)
    return served(c, cx)


def dish_roast():
    c, yy, xx, cx, y = dish(32, 24)
    platter(c, cx, y - 1, 13.5, 3.2)
    c.map(5, y - 10, ['.........VWXWV.....', '.....VWWXYYYXXWV...', '..VWXYYZZYYXXXWWV..', '.VWXYYYYYXXXXWWWVU.', '.WXYYYXXXXXWWWWVVU.', 'VWXXXXXXWWWWWVVVUU.', '.VWWWXWWWWWVVVVUU..', '..VVWWWVVVVVUUUU...', '....VVVVVVUUU......'], F)
    for x in (10, 15, 20):                                                                         # the string it was tied with
        c.line(x, y - 8 + abs(x - 14) // 4, x + 1, y - 3, C(LINEN, 3))
    lay(c, lambda n: n.map(1, y - 5, ['ee..', 'eded', '.deed', 'ed..'], F))                         # the bone
    for x in (3, 18, 22):
        lay(c, lambda n: n.map(x, y - 3, ['.89.', '9877', '.76.'], F), line=('rust', 0))
    c.map(9, y - 2, ['DC.+!.BD'], F)
    return served(c, cx)


def dish_oranges():
    c, yy, xx, cx, y = dish(28, 26)
    for x, dy in ((7, -4), (13, -4), (19, -4), (10, -9), (16, -9), (13, -14)):
        n = Cel(c.w, c.h); ball(n, x, y + dy, 3.4, 3.2, 'hair', (4, 3, 2, 2)); ink(n); c.put(n, 0, 0)
        c.dot(x, y + dy - 2, C('leaf', 2))
    c.map(14, y - 19, ['.CD', 'CB.'], F); c.map(5, y - 8, ['DC', '.B'], F); c.map(20, y - 9, ['CD', 'B.'], F)
    bowl = ellipse(c.h, c.w, 12.8, y - 2, 11, 3.6) & (yy >= y - 2)
    c.fill(bowl, 'timber', 3); c.fill(bowl & (yy == y - 2), 'timber', 5); c.fill(bowl & (xx > 17), 'timber', 2); c.fill(bowl & (yy >= y + 1), 'timber', 1)
    return served(c, 12)


def dish_wine():
    """Hot, with everything in it that the cook could reach."""
    c, yy, xx, cx, y = dish(30, 26)
    b = ellipse(c.h, c.w, cx, y - 6, 11, 6.6) & (yy > y - 8)
    c.fill(b, 'copper', 3); c.fill(b & (xx < cx - 3), 'copper', 4); c.fill(b & (xx > cx + 4), 'copper', 2); c.fill(b & (yy > y - 2), 'copper', 1); c.fill(b & (np.hypot(xx - cx + 6, yy - y + 5) < 1.6), 'copper', 5)
    m = ellipse(c.h, c.w, cx, y - 8, 11, 3)
    c.fill(m, 'copper', 4); c.fill(m & (xx > cx), 'copper', 3); c.fill(ellipse(c.h, c.w, cx, y - 7.7, 9, 2), 'wine', 1); c.fill(ellipse(c.h, c.w, cx - 2, y - 7.8, 6, 1.2), 'wine', 2)
    for x, dy in ((8, -9), (15, -8), (19, -9)):
        c.map(x, y + dy, ['+8+', '.+.'], F)
    c.map(12, y - 9, ['11'], F); c.map(9, y, ['.11111111.', '1222222221'], {q: C('copper', int(q)) for q in '12'})
    ladle(c, 17, y - 8, 8)
    return served(c, cx)


def dish_bread():
    c, yy, xx, cx, y = dish(30, 18)
    c.rect(3, y - 2, 25, y, C('timber', 3)); c.rect(3, y - 2, 25, y - 2, C('timber', 4)); c.rect(3, y, 25, y, C('timber', 1))
    B_ = {**{q: C('umber', int(q)) for q in '1234'}, '5': C('tan', 4), 'w': C(LINEN, 4)}
    lay(c, lambda n: n.map(3, y - 9, ['...455..455....', '.4554.4554.455.', '455443455443554', '443324433244332', '332243322433221', '.2221122211221.'], B_))   # plaited
    lay(c, lambda n: n.map(17, y - 6, ['.4554..', '455443.', '4443332', '.22221.'], B_)); lay(c, lambda n: n.map(21, y - 4, ['.455.', '45443', '.2221'], B_))
    for x, dy in ((6, -8), (11, -8), (15, -7)):
        c.dot(x, y + dy, C(LINEN, 4))
    return served(c, cx)


def dish_cheese():
    c, yy, xx, cx, y = dish(30, 20)
    c.rect(2, y - 1, 26, y, C('timber', 3)); c.rect(2, y - 1, 26, y - 1, C('timber', 4)); c.rect(2, y, 26, y, C('timber', 1))
    n = Cel(c.w, c.h); lid = ellipse(c.h, c.w, 10, y - 8, 7.6, 2.8)
    for k in range(7):
        n.fill(move(lid, 0, k), 'straw', 2)
    n.fill(n.a & (xx > 13), 'straw', 1); n.fill(lid, 'straw', 3); n.fill(lid & (xx < 9), 'straw', 4)
    a = np.arctan2((yy - y + 8) / .36, xx - 10)
    n.c[(a > .1) & (a < 1.15) & n.a & (yy >= y - 8) & (xx > 12)] = -1
    n.fill(n.a & (xx >= 10) & (xx <= 13) & (yy > y - 7), 'straw', 4); n.dot(11, y - 4, C('straw', 2)); n.dot(12, y - 2, C('straw', 2))
    ink(n); c.put(n, 0, 0)
    lay(c, lambda n: n.map(16, y - 6, ['....45', '..4455', '445532', '333222', '333222'], {q: C('straw', int(q) - 1) for q in '2345'}))
    lay(c, lambda n: n.map(22, y - 4, ['JI.', 'IHJ', '.JH'], F), line=('wine', 0)); c.map(6, y - 9, ['.g', 'g.'], {'g': C('leaf', 3)})
    return served(c, cx)


def dish_wheel_pie():
    """As wide as a cart's wheel: they had to take the oven's door off. A crown in the crust."""
    c, yy, xx, cx, y = dish(48, 28)
    platter(c, cx, y - 1, 21.5, 4.2, 'gilt', 2)
    crust(c, cx, y - 3, 18.6, 6, lattice=False, flat=.3)
    ring = ellipse(c.h, c.w, cx, y - 9, 14.4, 3.7) & ~ellipse(c.h, c.w, cx, y - 9, 13.4, 2.9)
    c.fill(ring, 'umber', 2)
    c.map(cx - 5, y - 12, ['1..1.1.1..1', '31.313.1.13', '31111111113', '.333333333.'], {'1': C('umber', 1), '3': C('pale', 5)})
    for x, dy in ((cx - 11, -9), (cx + 11, -9)):                                                   # leaves cut out of what was left of it
        c.map(x - 1, y + dy, ['.4.', '454', '.2.'], {'4': C('pale', 4), '5': C('pale', 5), '2': C('umber', 1)})
    return served(c, cx)


def dish_swan():
    """All of sugar. It took Perrine four nights. Nobody dares."""
    c, yy, xx, cx, y = dish(34, 32)
    platter(c, cx, y - 1, 13, 3.2, 'mist', 3)
    W_ = {**{q: C('snow', int(q)) for q in '2345'}, 'o': C('hair', 2), 'k': INK, '8': C('gilt', 3), '7': C('gilt', 2)}
    lay(c, lambda n: n.map(5, y - 21, ['...8.8.8............', '...78887............', '..55554.............', '.5k5544.............', 'oo55443.............', '.o.544..............', '...544......5.......', '...554.....555......', '....554..55545.5....', '.....5455545555.55..', '....55554555455455..', '..5554454554554554..', '.55545545545545544..', '.5554454455455443...', '.4555444444444433...', '.345444444444332....', '..33344433333322....', '...33333222222......'], W_))
    c.map(7, y - 1, ['5.4.45..4.54.4'], W_)
    return served(c, cx)


def dish_seven():
    """One big pan with nothing in it to please anybody, and round it seven little bowls, for whoever knows better."""
    c, yy, xx, cx, y = dish(34, 24)
    def bowl(x, v, ramp, t):
        c.map(x, v, ['.dedc.', 'dooooc', 'ceddcb', '.cbba.'], {**F, 'o': C(ramp, t)}); c.dot(x + 2, v + 1, C(ramp, t + 1))
    for x, v, ramp, t in ((3, y - 13, 'moss', 2), (13, y - 15, 'straw', 4), (23, y - 13, 'gilt', 2)): bowl(x, v, ramp, t)
    m = ellipse(c.h, c.w, cx, y - 6, 11, 4.4)
    c.fill(move(m, 0, 2), IRON, 1); c.fill(move(m, 0, 1), IRON, 2); c.fill(m, IRON, 3); c.fill(m & ~move(m, 1, 1), IRON, 4)
    w = ellipse(c.h, c.w, cx, y - 6, 9, 3); c.fill(w, 'rust', 1); c.fill(w & (xx < cx + 2), 'rust', 2)
    c.map(9, y - 8, ['.67..CD.ts.', '67.tsC.67.D', '.CD.67.ts6.', '..ts.DC.7..'], F)
    c.rect(26, y - 5, 31, y - 4, C(IRON, 3)); c.rect(26, y - 5, 31, y - 5, C(IRON, 4))
    for x, v, ramp, t in ((1, y - 6, 'ivory', 4), (4, y - 1, 'tar', 1), (13, y + 1, 'wine', 2), (22, y - 1, 'umber', 2)): bowl(x, v, ramp, t)
    return served(c, cx)


def cloche():
    """What is under it is nobody's business before seven."""
    c, yy, xx, cx, y = dish(28, 22)
    platter(c, cx, y - 1, 11.5, 2.8)
    dome = ellipse(c.h, c.w, cx, y - 2, 9.4, 9) & (yy <= y - 2)
    q = np.hypot((xx - cx) / 9.4 + .4, (yy - y + 2) / 9 + .5)
    c.fill(dome, 'silver', np.select([q < .32, q < .75, q < 1.15], [4, 3, 2], 1)); c.fill(dome & (yy == y - 2), 'silver', 1); c.fill(dome & (yy == y - 3) & (xx < cx + 3), 'silver', 4)
    c.map(cx - 1, y - 13, ['98', '87'], F)
    return served(c, cx)


# ---------------------------------------------------------------- for those who play, and for who pours

def boards_players():
    """Three boards on trestles, a cloth along the front: high enough to be seen from, low enough to fall off."""
    from furniture import piece, stand
    c, yy, xx, cx, y1 = piece(4, 2, 2, 2)
    c.rect(2, 4, 67, y1 - 9, C('oak', 3))
    for y in range(4, y1 - 9, 6):
        c.rect(2, y, 67, y, C('oak', 4)); c.rect(2, y + 5, 67, y + 5, C('oak', 1))
    g = rng(8)
    for _ in range(26):
        x, y, n = int(g.integers(4, 56)), int(g.integers(5, y1 - 11)), int(g.integers(5, 12))
        c.rect(x, y, x + n, y, C('oak', 2 if g.random() < .7 else 4))
    for x, y in ((24, 4), (47, 10), (15, 16)):
        c.rect(x, y, x, y + 5, C('oak', 1))
    m = (xx >= 2) & (xx <= 67) & (yy >= y1 - 9) & (yy <= y1)
    fold = np.array([2, 1, 1, 1, 0, 1, 1, 2, 1, 1, 0])[(xx * 2 // 3) % 11]
    c.fill(m, 'wine', fold + 1); c.fill(m & (yy == y1 - 9), 'gilt', 3); c.fill(m & (yy == y1 - 8), 'wine', 0); c.fill(m & (yy >= y1 - 1), 'gilt', np.where(fold > 0, 2, 1))
    c.map(cx - 4, y1 - 6, ['8..8..8', '8878887', '7777776'], F)
    return stand(c, 4, 2)


def boards_drinks():
    """Two barrels on a trestle, one tapped, and every jug in the village."""
    from furniture import piece, stand, leg, top
    c, yy, xx, cx, y1 = piece(3, 1, 20)
    for x in (4, 43):
        leg(c, x, y1 - 12, y1, 3, OAK, 2)
    c.rect(7, y1 - 4, 44, y1 - 3, C(OAK, 1))
    top(c, 2, y1 - 17, 48, y1 - 12, 41, 3, OAK, 3)
    for x in (10, 26):
        def cask(n):
            m = ellipse(c.h, c.w, x, y1 - 23, 7, 7.4)
            n.fill(m, 'timber', 2); n.fill(m & (np.abs(xx - x) % 4 < 1), 'timber', 1); n.fill(m & (np.hypot(xx - x + 3, yy - y1 + 26) < 4), 'timber', 3)
            n.fill(m & ~ellipse(c.h, c.w, x, y1 - 23, 5.4, 5.8), IRON, 3); n.fill(m & ~move(m, 1, 1), IRON, 4)
        lay(c, cask)
    lay(c, lambda n: n.map(25, y1 - 19, ['87', '77', '6.'], F))
    for x, y, rows in ((36, -20, ['.zyx.', '.yxw.', 'zyxxwx', 'yyxwwx', 'yyxxwx', '.xwww.']), (42, -18, ['.tssq', '.srqp', 'tsrrq', 'srrqp', '.rqp.'])):
        lay(c, lambda n: n.map(x, y1 + y, rows, F))
    for x in (17, 32):
        lay(c, lambda n: n.map(x, y1 - 16, CUP, F))
    return stand(c, 3, 1)


# ---------------------------------------------------------------- in a hand

def cup_up():
    """A cup, as somebody holds it up (over the hero's own hand)."""
    c = Cel(9, 10)
    c.map(2, 2, ['8GG7', '9887', '8877', '.77.'], F)
    ink(c)
    return done(c, 4)


def banquet():
    out = {'bench_long': bench_long(), 'chair_high': chair_high(), 'chair_high_hero': chair_high(True), 'cloche': cloche(), 'cup_up': cup_up(),
           'boards_players': boards_players(), 'boards_drinks': boards_drinks()}
    for state in ('laid', 'served', 'left'):
        for kind in (0, 1):
            out['table_long_%d_%s' % (kind + 1, state)] = long_table(kind, state)
        out['table_high_' + state], out['table_high_crown_' + state] = table_high(False, state), table_high(True, state)
    for season in ('spring', 'summer', 'autumn', 'winter'):
        out['garland_' + season], out['swag_' + season], out['posy_' + season] = garland(season), swag(season), posy(season)
    for one in (dish_greens, dish_lamb, dish_strawberries, dish_fish, dish_melons, dish_soup, dish_pies, dish_game, dish_pumpkins, dish_stew, dish_pot, dish_roast, dish_oranges, dish_wine, dish_bread, dish_cheese, dish_wheel_pie, dish_swan, dish_seven):
        out[one.__name__] = one()
    for name, draw, w in (('candles_three', candles_three, 9), ('candles_three_2', lambda i: candles_three(i, (3, 4, 2)), 9), ('candles_three_3', lambda i: candles_three(i, (1, 2, 1)), 9), ('candle_low', candle_low, 6)):
        lit = [draw(i) for i in range(4)]
        out[name] = pieced([c for c, _ in lit], w, flame=lit[0][1])
    for name, (w, d) in {'table_long': (2, 9), 'bench_long': (1, 9), 'boards_players': (4, 2)}.items():  # the cells they take, and how far over their foot they are sorted
        for n in out:
            if n.startswith(name):
                out[n][1].update(cells=[w, d], far=out[n][0].h - 4)
    for n in out:  # its foot is before its cells: whoever stands against it is before it
        if n.startswith('table_high'):
            out[n][1].update(far=8)
    for _, about in out.values():
        about.setdefault('cells', [1, 1])
    return out
