"""Inside Greyhold (assets/data/homes_greyhold.json): the sergeant's house, alive and swept; the cook's and the two watches, as the garrison
left them one evening. Each room's shell, and what only that room has.

python -B indoors_greyhold.py: draws them all again from nothing: indoors_greyhold.png, _lit.png and .json."""
import rooms
from furniture import *
from masonry import ashlar, grid_of

STEEL_ = key(tar='.ABCDE')                                                    # a helmet's: E is where the light lands


def slabs(c, seed, quarry, wide, high, joint, worn=None, off=.5):
    """Flags cut to one size and laid to a line, course on course; what tells them apart is their stone, a lit edge, a chipped corner."""
    g = rng(seed)
    c.rect(0, 0, c.w - 1, c.h - 1, joint)
    for j, y in enumerate(range(0, c.h, high)):
        for x in range(-int(j % 2 * wide * off), c.w, wide):
            ramp, t = quarry[int(g.integers(len(quarry)))]
            c.rect(x, y, x + wide - 2, y + high - 2, C(ramp, t))
            a = int(g.integers(3, wide // 2 + 3)); c.rect(x + 1, y, x + a, y, C(ramp, t + 1))
            a = int(g.integers(3, wide - 6)); c.rect(x + a, y + high - 2, x + wide - 2, y + high - 2, C(ramp, t - 1))
            k = int(g.integers(9))
            if k < 3:                                                         # a corner gone
                a, b = (x, x + wide - 2)[k % 2], (y, y + high - 2)[k // 2]
                c.dot(a, b, joint); c.dot(a + (1 if k % 2 == 0 else -1), b, joint)
            if k in (4, 5):                                                   # a crack
                a, b = x + int(g.integers(5, wide - 5)), y + 1
                while b < y + high - 2:
                    nudge(c, a, b, -1); b += 1; a += int(g.choice([-1, 0, 0, 1]))
            for _ in range(2):                                                # a scratch
                a, b = x + int(g.integers(3, wide - 6)), y + int(g.integers(2, high - 3))
                for i in range(int(g.integers(2, 5))):
                    nudge(c, a + i, b, -1)
    if worn is not None:
        c.shade((worn + (noise(c.h, c.w, 22, seed + 1, 7) - .5) * .7 > .95) & (c.c != joint), 1)


def limewashed(c, y0, y1, seed, soft=True):
    """Field stones under forty coats of lime: only their edges are left to see."""
    rooms.stones(c, y0, y1, seed, 3, 7, (9, 19), 1)
    yy, t = grid_of(c)[0], c.c % 8
    m = (yy >= y0) & (yy <= y1)
    c.fill(m, 'plaster', np.where(t >= 4, 4, 3)); c.fill(m & (t <= 1), 'ivory', 2)
    c.fill(m & (t == 2), 'plaster', 2)


def window_in(piece, x, y, w, h):
    """A window's glass on the canvas it was drawn on, now that the picture has its border."""
    piece[1]['panes'] = [x + 2, y + 2, w, h]
    return piece


# ---- the sergeant's: everything in line, everything swept


def sergeant_wall(c):
    """Lime over the stones, and a dado the green of a leek, its white line drawn with a spirit level: the only straight one in Greyhold."""
    limewashed(c, 5, 20, 7)
    rooms.dado(c, 23, 29, 5, 'moss', 3, (9, 14)); rooms.rail(c, 20, 'ivory', 3); c.rect(0, 23, c.w - 1, 23, C('moss', 1))
    rooms.skirting(c, 'cocoa', 3); rooms.plate(c, 11, 'cocoa', 2)


def sergeant_floor(c, worn):
    """Big flags laid to a line, and swept twice a day."""
    slabs(c, 21, [('drift', 3), ('drift', 3), ('drift', 3), ('drift', 3), ('basalt', 3), ('hide', 3)], 32, 16, C('drift', 1), worn)


TOWER_SHIELD = ['.ddddddddddd.', 'dRRRRRRRRRrrd', 'dRRgRRgRRgrrd', 'dRRgggggGgrrd', 'dRRRgggGRRrrd', 'dRRRggkGRRrrd', 'dRRRggkGRRrrd', '.dRRgggGRrrd.', '.dRgggggGrrd.', '..dRRRRRrrd..', '...dRRRrrd...', '....dRrrd....', '.....ddd.....']
COLOURS = {'d': C('gilt', 1), 'R': C('madder', 2), 'r': C('madder', 1), 'g': C('gilt', 3), 'G': C('gilt', 2), 'k': C('madder', 0)}
HELM_POT = ['...b......b...', '...b......b...', '...b......b...', 'EEEDDDDDDCCCB.', '.BAAAAAAAAAB..', '..DEDDCCCCBB..', '..DEDDCCCCBB..', '...DDCCCCBB...', '....CCCBBB....']


def cup(c, x, y, ramp, t, ribbon):
    """First prize, on its foot at row `y`."""
    lay(c, lambda n: n.map(x, y - 7, ['.5443.', '354423', '3.543r', '.244r.', '..32..', '..32..', '.4332.'], {**{q: C(ramp, max(0, t - 4 + int(q))) for q in '2345'}, 'r': C(*ribbon)}))


def hearth_sergeant(frame):
    """Laid square, the irons level. The pot is a helmet: it did as much for anybody. Over it the tower of the house, and what the leeks have won."""
    c, yy, xx = canvas(54, 64)
    foot, cx = 61, 26
    ashlar(c, 12, 4, 41, 31, 211, 3, 6, 11)
    c.shade((xx >= 39) & (yy < 32) & (yy > 3), -1); c.shade((np.abs(xx - cx + (noise(64, 54, 4, 3) - .5) * 7) > (32 - yy) * .5 + 3) & (yy < 32) & (yy > 14), -1)
    c.rect(10, 1, 43, 5, C(S, 3)); c.rect(10, 1, 43, 1, C(S, 5)); c.rect(10, 5, 43, 5, C(S, 1)); c.rect(14, 3, 39, 4, INK)
    lay(c, lambda n: n.map(20, 9, TOWER_SHIELD, COLOURS))
    ashlar(c, 3, 36, 50, foot, 213, 3, 6, 12); c.shade((xx >= 48) & (yy > 35), -1)
    mouth = (xx >= 11) & (xx <= 42) & (yy <= foot - 2) & (yy > 37 + 5 * (np.abs(xx - 26.5) / 16) ** 4)
    c.fill(grow(grow(mouth)) & ~mouth & (yy > 35), S, 4); c.fill(grow(mouth) & ~mouth & (yy > 35), S, 1); c.fill(mouth, 'ink', 0)
    q = np.hypot((xx - 26.5) / 17, (yy - 59) / 21) + (noise(c.h, c.w, 4, 7) - .5) * .2
    for r, t in ((1.0, 0), (.76, 1), (.5, 2)):
        m = mouth & (q < r)
        c.fill(m, 'ember', t); c.glow = np.where(m, C('ember', t), c.glow)
    brick = mouth & (q < .95) & ((yy % 4 == 1) | ((xx + yy // 4 * 4) % 8 == 0))
    c.c = np.where(brick, shift(c.c, -1), c.c)
    coals(c, 16, 37, foot - 5, foot - 2, frame, 5)
    fire(c, 26, foot - 4, frame, 1, HEARTH)
    lay(c, lambda n: (rod(n, [(17, foot - 4), (36, foot - 4)], 1.1, OAK, 2), rod(n, [(19, foot - 3), (34, foot - 3)], 1.0, OAK, 1)), line=(OAK, 0))
    c.rect(18, foot - 4, 20, foot - 4, C('ember', 4)); c.rect(31, foot - 3, 33, foot - 3, C('ember', 4))
    for x in (13, 40):                                                        # the irons, and a spear across them
        c.rect(x, foot - 17, x, foot - 2, C(IRON, 3)); c.rect(x + 1, foot - 17, x + 1, foot - 2, C(IRON, 1)); c.map(x - 1, foot - 19, ['d..b', 'dccb'], K)
    c.rect(9, foot - 18, 44, foot - 18, C('hide', 4)); c.rect(9, foot - 17, 44, foot - 17, C('hide', 1)); c.map(4, foot - 20, ['..ED.', '.EDDC', 'EDDCC', '.CCB.', '..B..'], STEEL_)
    c.map(20, foot - 17, HELM_POT, {**K, **STEEL_})
    for x in range(24, 31):                                                   # its crown, lit from below
        c.c[foot - 9, x], c.glow[foot - 9, x] = C('ember', 3), C('ember', 4)
    c.rect(2, foot - 1, 51, foot, C(S, 3)); c.rect(2, foot - 1, 51, foot - 1, C(S, 5)); c.rect(2, foot, 51, foot, C(S, 1)); worn(c, 2, 51, foot - 1, 8)
    for x in (18, 35):
        c.rect(x, foot - 1, x, foot, C(S, 1))
    c.rect(1, 29, 52, 35, C(T, 2)); c.rect(1, 29, 52, 29, C(T, 4)); c.rect(1, 30, 52, 30, C(T, 3)); c.rect(1, 34, 52, 35, C(T, 1)); c.rect(1, 35, 52, 35, C(T, 0))
    strokes(c, 3, 31, 50, 33, 7, 24, (7, 18), .3); worn(c, 1, 52, 29, 4)
    for x in (6, 45):
        c.rect(x, 36, x + 2, 39, C(S, 4)); c.rect(x + 2, 36, x + 2, 39, C(S, 1)); c.rect(x, 36, x + 2, 36, C(S, 0))
    cup(c, 3, 28, 'copper', 3, ('madder', 2)); cup(c, 34, 28, 'copper', 3, ('woad', 2)); cup(c, 11, 28, 'gilt', 3, ('madder', 2))
    f = candle(c, 46, 28, 5, frame)
    return c, f


def leek(c, x, y, h, stripe=0):
    """One leek at attention, its foot at row `y`: white to the belt, then its leaves in one plane like a hand of cards, the outer ones bent."""
    shaft = h // 2
    neck, high = y - shaft, h - shaft
    for lean, long, droop, t in ((-46, .78, 3, 2), (46, .8, 3.4, 2), (-29, .95, 1.4, 3), (30, .92, 1.6, 2), (-10, 1.06, 0, 4), (11, 1.0, .6, 3)):
        def leaf(n):
            for i in range(31):
                u = i / 30 * long
                px, py = x + 1.2 + high * 1.12 * u * np.sin(np.radians(lean)), neck + 1 - high * u * np.cos(np.radians(lean)) + droop * u ** 4
                for k in range(3 if u < .55 else 2 if u < .85 else 1):
                    n.dot(round(px) + k - (u < .55), round(py), C('leaf', t + (k == 0) - (k == 2)))
        lay(c, leaf, line=('leaf', 1 if t > 2 else 0))
    for i, t in enumerate((5, 4, 3, 2)):
        c.rect(x + i, neck + 1, x + i, y, C('ivory' if i else 'plaster', t))
    c.rect(x, neck, x + 3, neck + 1, C('leaf', 5)); c.rect(x + 3, neck, x + 3, neck + 1, C('leaf', 4)); c.rect(x + 1, neck + 2, x + 2, neck + 3, C('leaf', 6))
    for k in range(stripe):                                                   # its rank
        c.rect(x, neck + 6 + k * 2, x + 3, neck + 6 + k * 2, C('madder', 3)); c.dot(x + 3, neck + 6 + k * 2, C('madder', 2))


HELM_TUB = ['EEEEDDDDDDCCCCB', '.BBBBBBBBBBBBB.', '..DEDDDCCCCBB..', '..DEDDDCCCCBB..', '..DDDDCCCCBBB..', '...DDCCCCBBB...', '....CCCCBBB....']


def leek_parade():
    """Five helmets in a row, and what stands in them: by height, the tallest on the right, a rod beside him that settles arguments."""
    c, yy, xx, cx, y1 = piece(5, 1, 32)
    for x in (5, 72):
        leg(c, x, y1 - 7, y1, 3, OAK, 2)
    top(c, 2, y1 - 12, 78, y1 - 9, 61, 2, OAK, 3)
    c.rect(8, y1 - 3, 71, y1 - 2, C(OAK, 1)); c.rect(8, y1 - 3, 71, y1 - 3, C(OAK, 2))
    for k, (h, stripes) in enumerate(((17, 0), (20, 0), (22, 0), (25, 1), (30, 2))):
        x = 3 + k * 14
        leek(c, x + 6, y1 - 16, h, stripes)
        c.rect(x + 2, y1 - 17, x + 12, y1 - 16, C('soil', 2)); c.rect(x + 3, y1 - 17, x + 6, y1 - 17, C('soil', 3))
        lay(c, lambda n: n.map(x, y1 - 16, HELM_TUB, STEEL_))
        if k in (1, 3):                                                       # two have met something
            c.rect(x + 8, y1 - 13, x + 9, y1 - 12, C('tar', 1))
    c.rect(75, 3, 76, y1 - 12, C('pale', 3)); c.rect(76, 3, 76, y1 - 12, C('pale', 1))
    for y in range(5, y1 - 13, 4):
        c.dot(75, y, C('madder', 1))
    return stand(c, 5, 1)


def desk_roll(frame):
    """An officer's desk that folds, unfolded since. The roll lies open: a page of names in one hand, a line a day in another."""
    c, yy, xx, cx, y1 = piece(3, 1, 14)
    for a, b in ((5, 14), (34, 43)):
        c.line(a, y1, b, 21, C(OAK, 3)); c.line(a + 1, y1, b + 1, 21, C(OAK, 1)); c.line(b, y1, a, 21, C(OAK, 2)); c.line(b + 1, y1, a + 1, 21, C(OAK, 1))
    c.rect(9, y1 - 4, 39, y1 - 3, C(OAK, 1)); c.rect(9, y1 - 4, 39, y1 - 4, C(OAK, 2))
    top(c, 2, 11, 47, 19, 37, 3, OAK, 3, (15,))
    for x in (2, 45):                                                         # its brass corners
        c.rect(x, 19, x + 2, 21, C('gilt', 1)); c.rect(x, 19, x + 1, 19, C('gilt', 3))
    page = ['.sssssss.sssssss.', 'srqrqrqsrsqqqqss.', 'ssqrqrqsrsssssss.', 'srqrqrqsrsqqqsss.', 'ssqrqrqsrsssssss.', 'srqrqrqsrsssssss.', 'ssssssssrssssssss', 'qqqqqqqqqqqqqqqqq', '.www.........www.']
    lay(c, lambda n: n.map(13, 10, page, {**K, 'w': C('madder', 1)}), line=(OAK, 1))
    lay(c, lambda n: n.map(33, 9, ['..s.', '..rs', '.sr.', '.r..', 'xyw.', 'yxwv', 'xwwv'], K), line=(OAK, 1))
    lay(c, lambda n: n.map(4, 12, ['.EED.', 'EDDCC', 'BBBBB', '.DCB.'], STEEL_), line=(OAK, 1))   # a thimble of a helmet: the paperweight
    c.rect(40, 14, 44, 15, C('gilt', 1)); c.rect(40, 14, 43, 14, C('gilt', 3)); f = candle(c, 41, 13, 5, frame)
    return c, f


def roll_board():
    """Forty hooks for forty tags, painted once a year. Two of them hang there."""
    c = Cel(50, 34)
    c.rect(3, 6, 46, 26, C(OAK, 2)); c.rect(3, 6, 46, 6, C(OAK, 4)); c.rect(3, 6, 3, 26, C(OAK, 3)); c.rect(46, 7, 46, 26, C(OAK, 0)); c.rect(3, 26, 46, 26, C(OAK, 0))
    c.rect(5, 8, 44, 24, C('moss', 1)); c.rect(5, 8, 44, 8, C('moss', 0)); c.rect(5, 8, 5, 24, C('moss', 0))
    for j in range(4):
        for i in range(10):
            x, y = 7 + i * 4 - (i > 4) + (i > 4), 10 + j * 4
            c.dot(x, y, C(IRON, 4)); c.dot(x, y + 1, C(IRON, 0))
    for x in (7, 11):
        lay(c, lambda n: n.map(x - 1, 11, ['886', '987', '.7.'], K), line=('moss', 0))
    c.map(22, 3, ['.89.', '8..7', '.77.'], K)
    return hang(c, 3)


def pegs_two():
    """Two pegs. The second is a foot lower, and newer. What hangs from it was cut down from the same cloth."""
    c = Cel(50, 34)
    yy, xx = np.mgrid[0:34, 0:50]
    c.rect(2, 7, 28, 9, C(OAK, 2)); c.rect(2, 7, 28, 7, C(OAK, 4)); c.rect(2, 9, 28, 9, C(OAK, 0)); c.rect(33, 13, 47, 15, C('hide', 3)); c.rect(33, 13, 47, 13, C('hide', 4)); c.rect(33, 15, 47, 15, C('hide', 0))
    def cloak(n, x, y, w, h):
        m = poly(n.h, n.w, [(x + w * .32, y), (x + w * .68, y), (x + w - 1, y + h * .3), (x + w, y + h), (x, y + h), (x + 1, y + h * .3)])
        fold = np.array([3, 2, 2, 1, 2, 3, 2, 1, 1, 2, 2, 1, 0])[np.clip(((xx - x) * 13 // max(1, w)), 0, 12)]
        n.fill(m, 'madder', fold); n.fill(m & (yy == y + h), 'madder', 0); n.fill(m & (yy == y), 'madder', 1); n.map(int(x + w // 2 - 1), int(y + 2), ['98', '87'], K)
    lay(c, lambda n: cloak(n, 3, 10, 13, 18)); lay(c, lambda n: cloak(n, 34, 16, 9, 11))
    lay(c, lambda n: n.map(18, 9, ['...DDDC...', '..EDDDCC..', '..EDDCCB..', '.DDDCCCBB.', 'EEDDDDCCCB', '..kkkkkk..'], {**STEEL_, 'k': C('hide', 1)}))
    lay(c, lambda n: n.map(43, 15, ['..33.', '..3..', '..3..', '.332.', '43332', '43322', '43322', '.222.'], {q: C('copper', int(q)) for q in '234'}))   # a saucepan: helmets come in one size
    return hang(c, 3)


def window_sill():
    """Two lancets in a thick wall, and on the sill the next generation, each in its own eggshell."""
    c = Cel(34, 34)
    yy, xx = np.mgrid[0:34, 0:34]
    c.rect(2, 5, 31, 21, C(S, 3)); c.rect(2, 5, 31, 5, C(S, 5)); c.rect(2, 5, 2, 21, C(S, 4)); c.rect(31, 6, 31, 21, C(S, 1))
    glass = {**rooms.GLASS_IN}
    for x in (6, 19):
        arch = (xx >= x) & (xx <= x + 8) & (yy <= 19) & (yy >= 8) & ~((yy < 10) & (np.abs(xx - x - 4) > yy - 7))
        c.fill(grow(arch), 'ink', 0); c.fill(grow(arch) & ~arch & (xx < x), S, 1)
        for j in range(12):
            for i in range(9):
                if arch[8 + j, x + i]:
                    c.map(x + i, 8 + j, ['l' if i == 4 or j in (4, 8) else 'aabbbcdde'[min(8, (i + j) // 2)]], glass)
        c.map(x + 1, 10, ['..w', '.w.', 'w..'], glass)
    c.rect(1, 20, 32, 23, C(S, 3)); c.rect(1, 20, 32, 20, C(S, 5)); c.rect(1, 23, 32, 23, C(S, 0)); c.rect(12, 21, 12, 22, C(S, 1)); c.rect(24, 21, 24, 22, C(S, 1))
    for x, h in ((3, 4), (9, 5), (15, 3), (21, 6), (27, 5)):
        c.line(x + 1, 19 - 2, x, 19 - h, C('leaf', 4)); c.line(x + 1, 19 - 2, x + 2, 20 - h, C('leaf', 5))
        lay(c, lambda n: n.map(x, 17, ['4.4', '443', '.3.'], {q: C('ivory', int(q)) for q in '34'}), line=(S, 1))
    return window_in(hang(c, 2), 6, 8, 22, 8)


def bed_sergeant():
    """Iron, narrow, made so that a coin would jump on it. The blanket was a red cloak; its pockets are turned out, and empty."""
    c, y1, x1 = bed_frame(8, 0, IRON)
    pillow(c, 4, 10, x1 - 2, 15)
    c.rect(3, 16, x1 - 1, 18, C('plaster', 3)); c.rect(3, 18, x1 - 1, 18, C('ivory', 1))
    blanket(c, 3, 19, x1 - 1, y1 - 6, 'madder', 1, 12, 3)
    c.rect(3, 20, x1 - 2, 20, C('madder', 2)); c.map(8, 21, ['98', '87'], K)
    for x in (5, 12):
        c.rect(x, 26, x + 3, 26, C('madder', 0)); c.rect(x + 1, 27, x + 3, 28, C('ivory', 3)); c.rect(x + 1, 28, x + 3, 28, C('ivory', 1))
    footboard(c, y1, x1, IRON)
    return stand(c, 1, 2)


def bed_lad():
    """A camp bed out of the stores, and the pains somebody has taken with its corners. He has taken his boots to bed again."""
    c, y1, x1 = bed_frame(6, 0, 'hide')
    pillow(c, 4, 8, x1 - 2, 13)
    c.rect(3, 14, x1 - 1, 17, C('plaster', 3)); c.rect(3, 17, x1 - 1, 17, C('ivory', 1))
    blanket(c, 3, 18, x1 - 1, y1 - 6, 'moss', 2, 11, 3, ('ivory', 2))
    footboard(c, y1, x1, 'hide')
    return stand(c, 1, 2)


def table_three():
    """Laid for three. Two of the bowls are used. The third is turned down over its spoon, and washed with the others."""
    c, yy, xx, cx, y1 = piece(3, 2, 2)
    c.rect(7, 25, 42, 27, C(T, 0)); c.rect(8, y1 - 4, 41, y1 - 3, C(T, 1)); c.rect(8, y1 - 4, 41, y1 - 4, C(T, 2))
    for x in (4, 41):
        leg(c, x, 24, y1, 4, T, 2)
    top(c, 2, 4, 47, 22, 83, 3, T, 3, (10, 16))
    bowl = ['.ghhhg.', 'g.....f', 'hiihhgf', '.hhggf.', '..gff..']
    for x, y in ((5, 11), (38, 11)):
        lay(c, lambda n: n.map(x, y, bowl, {**K, '.': C('umber', 2)}), line=(T, 1)); c.rect(x + 2, y + 1, x + 4, y + 1, C('umber', 3))
        c.map(x + (8 if x < 20 else -3), y, ['hg', 'hg', '.g', '.g', '.f'], K)
    lay(c, lambda n: n.map(21, 6, ['..hhg..', '.hiihgf', 'hihhhgf', 'ggggggf'], K), line=(T, 1)); c.map(29, 5, ['yxw', 'yxw', 'xwv'], K)       # the third: face down, a cup by it
    lay(c, lambda n: n.map(17, 15, LOAF, CRUST), line=(T, 1)); lay(c, lambda n: n.map(31, 12, JUG, K), line=(T, 1))
    return stand(c, 3, 2)


def broom_corner():
    """Two buckets, and a broom worn slant by one man always sweeping the same way."""
    c, yy, xx, cx, y1 = piece(2, 1, 20)
    lay(c, lambda n: (rod(n, [(25, 1), (22, 21)], .8, 'hide', 3),))
    lay(c, lambda n: n.map(16, 20, ['....2112..', '..34433222', '.344343322', '.343433232', '3434332322', '343.332321', '3.3.3.2321', '......2.21'], {q: C('thatch', int(q)) for q in '1234'}))
    for x, y in ((2, y1), (9, y1 - 3))[::-1]:
        lay(c, lambda n: n.map(x, y - 11, ['..bbbbbb..', '.b......b.', 'b........b', '3wxwwwwwv2', '3vyxwwvvu2', '4433332221', 'cccccbbbba', '4433332221', '.433332221', '.cccbbbba.', '.33332221.'], {**K, '4': C('oak', 4), '3': C('oak', 3), '2': C('oak', 2), '1': C('oak', 1)}))
    return stand(c, 2, 1)


def bell_helmet():
    """The garrison sold its bell. This is what is rung at six: a helmet with a dent for each morning, and the ladle it is rung with."""
    c, yy, xx, cx, y1 = piece(1, 1, 15)
    lay(c, lambda n: n.rect(2, y1 - 2, 9, y1, C(OAK, 2)) or n.rect(2, y1 - 2, 9, y1 - 2, C(OAK, 3)))
    lay(c, lambda n: n.rect(4, 2, 6, y1 - 3, C(OAK, 2)) or n.rect(4, 2, 4, y1 - 3, C(OAK, 4)) or n.rect(6, 2, 6, y1 - 3, C(OAK, 1)))
    lay(c, lambda n: n.rect(3, 3, 15, 4, C(OAK, 3)) or n.rect(3, 4, 15, 4, C(OAK, 1)) or n.line(7, 7, 9, 5, C(OAK, 2)))
    c.rect(12, 5, 12, 6, C('hide', 4))
    lay(c, lambda n: n.map(7, 7, ['....DDC....', '...EDDCC...', '..EDDDCCB..', '..DDDCCCB..', '..DDDCCBB..', '.DDDCCCCBB.', 'EEEDDDDCCCB'], STEEL_)); c.map(11, 10, ['A.', '.A'], STEEL_)
    c.rect(12, 15, 12, 16, C('hide', 2)); lay(c, lambda n: n.map(11, 17, ['g.', 'h.', 'g.', 'h.', 'ihg', 'hgf', '.f.'], K))
    return stand(c, 1, 1)


def rug_rags():
    """Plaited from uniforms past mending, round and round. One still finds a button in it."""
    c, yy, xx = canvas(100, 46)
    u, v = (xx - 49.5) / 48.5, (yy - 22) / 21.5
    r = 1 - (np.abs(u) ** 2.5 + np.abs(v) ** 2.5) ** .4
    a = np.arctan2(v, u)
    x0 = 0.
    for k, (ramp, t, wide) in enumerate((('madder', 1, .1), ('madder', 2, .1), ('hide', 4, .07), ('moss', 2, .1), ('moss', 3, .1), ('ivory', 2, .07), ('tar', 2, .1), ('tar', 3, .1), ('hide', 4, .07), ('madder', 2, .3))):
        m = (r >= x0) & (r < x0 + wide)
        c.fill(m, ramp, t)
        c.fill(m & (np.sin(a * 2 * (22 - k * 2) + (k % 2) * 1.6) > .8), ramp, max(0, t - 1))   # where one strand goes under the next
        x0 += wide
    c.fill((r >= 0) & (r < .035), 'madder', 0)
    for x, y in ((27, 30), (64, 11), (73, 31)):
        c.map(x, y, ['98', '87'], K)
    return c, {'foot': [50, 45], 'cells': [6, 3], 'flat': True}


def sergeant():
    fires, desks = [hearth_sergeant(i) for i in range(6)], [desk_roll(i) for i in range(4)]
    return {'hearth_sergeant': stand([c for c, _ in fires], 3, 1, flame=[26, 52], candles=[fires[0][1]], smoke=[26, 4], burns='hearth'),
            'desk_roll': stand([c for c, _ in desks], 3, 1, flame=desks[0][1]),
            'covers_sergeant': bedclothes(bed_sergeant, 5, 16, 19, 34, ('plaster', 3)), 'covers_lad': bedclothes(bed_lad, 5, 16, 17, 32, ('plaster', 3)),
            **{f.__name__: f() for f in (leek_parade, roll_board, pegs_two, window_sill, bed_sergeant, bed_lad, table_three, broom_corner, rug_rags, bell_helmet)}}


LOOKS = {
    'sergeant': (sergeant_wall, sergeant_floor, 'stone'),
}
SHELLS = {  # look, the room's cells, its fires (px from the inner wall's left end), the cells feet go to, the door's column
    'sergeant': ('sergeant', 20, 12, [120], [(9, 4), (5, 4), (14, 5), (14, 8)]),
}


def everything():
    rooms.LOOKS.update(LOOKS)
    rooms.SHELLS.update(SHELLS)
    return {**{name: rooms.shell(name) for name in SHELLS}, **sergeant()}


if __name__ == '__main__':
    pack('indoors_greyhold', everything())
