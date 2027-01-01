"""Inside Greyhold (assets/data/homes_greyhold.json): the sergeant's house, alive and swept; the cook's and the two watches, as the garrison
left them one evening. Each room's shell, and what only that room has.

python -B indoors_greyhold.py: draws them all again from nothing: indoors_greyhold.png, _lit.png and .json."""
import rooms
from furniture import *
from indoors_maren import round_room
from kit import RAMP, SIZE
from masonry import ashlar, boards as planks, grid_of, leafy
from things_village import barrel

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


# ---- the three shut rooms: everything still on duty, nobody relieved


ASLEEP = {'timber': 'minefield', 'cocoa': 'minefield', 'oak': 'minefield', 'umber': 'minefield', 'soil': 'minefield', 'hide': 'moult', 'pale': 'moult', 'tan': 'moult', 'canvas': 'moult', 'thatch': 'moult', 'straw': 'moult', 'ivory': 'pallor',
          'plaster': 'pallor', 'stone': 'keep', 'copper': 'cinders', 'rust': 'cinders', 'gilt': 'oldhide', 'amber': 'oldhide', 'madder': 'chest', 'wine': 'chest', 'red': 'chest', 'tile': 'chest', 'petal': 'chest', 'moss': 'linen', 'leaf': 'linen',
          'pine': 'linen', 'khaki': 'linen', 'blue': 'sunk', 'woad': 'sunk', 'lilac': 'sunk', 'water': 'sunk', 'tar': 'keep', 'slate': 'keep', 'springing': 'linen', 'hair': 'cinders', 'mist': 'frost', 'ember': 'char', 'flame': 'char'}
DUST = [C('keep', 3), C('frost', 3), C('frost', 4)]


def faded(c):
    """The same picture fifty years on: its colours are gone."""
    ramp, tone = c.c // 8, c.c % 8
    for a, b in ASLEEP.items():
        c.c = np.where((c.c >= 0) & (ramp == RAMP[a]), RAMP[b] * 8 + np.minimum(tone, SIZE[RAMP[b]] - 1), c.c)
    c.glow[:] = -1
    return c


def dusted(c, seed):
    """And blue dust on whatever looks up at the ceiling."""
    solid = c.a & (c.c != INK)
    over = c.a & (c.c == INK)
    up = solid & ((~move(c.a, 0, 1)) | (move(over, 0, 1) & ~move(c.a, 0, 2)))
    n = noise(c.h, c.w, 5, seed, 2)
    c.c = np.where(up & (n > .3), DUST[2], c.c)
    c.c = np.where(move(up, 0, 1) & solid & (n > .55), DUST[1], c.c)
    return c


def asleep(piece, seed):
    """One of the country's pieces of furniture, forgotten in here."""
    one, facts = piece
    many = [dusted(faded(c), seed) for c in (one if isinstance(one, list) else [one])]
    return many[0], {k: v for k, v in facts.items() if k not in ('flame', 'flame2', 'candles', 'burns', 'steam')}


def cobweb(c, x, y, dx, dy, r, seed=1):
    """In a corner at (x, y), towards (dx, dy): four threads, and what still hangs between them."""
    turns = (1.5, 1.05, .58, .08)
    end = lambda k, q: (x + dx * np.cos(turns[k]) * q, y + dy * np.sin(turns[k]) * q)
    for j, q in enumerate((.42, .72, .95)):
        for k in range(3):
            if (j * 3 + k + seed) % 5 == 0:
                continue
            (x0, y0), (x1, y1) = end(k, r * q), end(k + 1, r * q)
            mx, my = x + ((x0 + x1) / 2 - x) * .84, y + ((y0 + y1) / 2 - y) * .84
            c.line(x0, y0, mx, my, C('keep', 4)); c.line(mx, my, x1, y1, C('keep', 4))
    for k in range(4):
        c.line(x, y, *end(k, r * (1, .86, .92, 1)[k]), C('frost', 4))


def dust_floor(c, worn, seed, wide, high, thin, clean, joint, lone=()):
    """A tiled floor under its dust: `thin` the pair it shows through a little of it, `clean` the pair where something still walks (worn > .6)."""
    yy, xx = grid_of(c)
    m = np.ones((c.h, c.w), bool)
    dark = (xx // wide + yy // high) % 2 == 0
    line = (xx % wide == wide - 1) | (yy % high == high - 1)
    edge = np.minimum(np.minimum(xx, c.w - 1 - xx) / 46, np.minimum(yy, c.h - 1 - yy) / 26)
    path = tidy((worn + (noise(c.h, c.w, 9, seed, 5) - .5) * .5 > .62).astype(int), m, 3) > 0
    drift = tidy((edge + (noise(c.h, c.w, 30, seed + 1, 10) - .5) * 1.5 < .34).astype(int), m, 3) > 0
    c.c = np.where(dark, C(*thin[0]), C(*thin[1])); c.c = np.where(line, C(*joint[0]), c.c)
    c.c = np.where(drift, np.where(line & (noise(c.h, c.w, 8, seed + 2, 4) > .5), C(*thin[0]), DUST[1]), c.c)
    c.c = np.where(drift & ~move(drift, 0, -1), C(*thin[0]), c.c); c.c = np.where(drift & ~move(drift, 0, 1) & (noise(c.h, c.w, 6, seed + 3) > .4), DUST[2], c.c)
    c.c = np.where(path, np.where(line, C(*joint[1]), np.where(dark, C(*clean[0]), C(*clean[1]))), c.c)
    rim = path & ~move(path, 0, 1)
    c.c = np.where(move(rim, 0, -1) & (noise(c.h, c.w, 6, seed + 4) > .35), DUST[2], c.c); c.shade(rim, -1)


def prints(c, pts, code, every=11):
    """Paws, two by two, from one point to the next."""
    side = 1
    for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
        n = max(1, int(np.hypot(x1 - x0, y1 - y0) // every))
        for i in range(n):
            x, y = x0 + (x1 - x0) * i / n, y0 + (y1 - y0) * i / n
            nx, ny = -(y1 - y0), x1 - x0
            k = side * 2.4 / max(1, np.hypot(nx, ny)); side = -side
            c.map(int(x + nx * k), int(y + ny * k), ['a.a', '...', '.a.', 'aaa'], {'a': code})


# ---- the cook's: the pot stays warm regardless


def cook_wall(c):
    """Smoke over blue, over two rows of glazed tiles with a flower on every other one. Three have come off, and been put on one side."""
    rooms.lime(c, 5, 13, 31, 3, 1., 1); faded(c)
    c.rect(0, 14, c.w - 1, 29, C('keep', 2))
    g = rng(12)
    for j in range(2):
        for i, x in enumerate(range(0, c.w, 8)):
            y = 15 + j * 8
            if (i, j) in ((7, 1), (25, 0), (26, 1), (33, 1)):
                c.rect(x, y, x + 6, y + 6, C('minefield', 2)); c.rect(x, y, x + 6, y, C('minefield', 1)); continue
            t = int(g.choice([3, 3, 3, 2]))
            c.rect(x, y, x + 6, y + 6, C('frost', t)); c.rect(x, y, x + 5, y, C('frost', 4)); c.rect(x, y + 6, x + 6, y + 6, C('frost', t - 1))
            if (i + j) % 2:
                c.map(x + 1, y + 1, ['..a..', '.aba.', 'ab.ba', '.aba.', '..a..'], {'a': C('woad', 1), 'b': C('woad', 2)})
    rooms.rail(c, 12, 'minefield', 4); rooms.skirting(c, 'minefield', 3); rooms.plate(c, 9, 'minefield', 2)


def cook_floor(c, worn):
    """Red tiles and cream ones, if one asks the dog, who keeps a path open from the door to the pot. The mouse's is the ruled line."""
    dust_floor(c, worn, 33, 14, 10, (('keep', 3), ('frost', 3)), (('soil', 3), ('moult', 3)), (('keep', 2), ('soil', 1)))
    prints(c, [(92, 104), (60, 92), (40, 66), (44, 40)], C('keep', 2)); prints(c, [(110, 100), (160, 112), (200, 112)], C('keep', 2))


def hearth_cobb(frame):
    """A cauldron for eighty on legs as thick as a wrist, its ladle still in it, and coals under it that nobody has told to go out."""
    c, yy, xx = canvas(102, 78)
    foot, cx = 75, 50
    hood = poly(c.h, c.w, [(25, 6), (76, 6), (91, 36), (10, 36)])
    c.fill(hood, 'pallor', 2); c.fill(hood & (xx - cx > 9 + (yy - 6) * .75), 'pallor', 1); c.fill(hood & (cx - xx > 17 + (yy - 6) * .62), 'pallor', 3)
    soot_ = hood & (np.abs(xx - cx - 2) + (noise(c.h, c.w, 9, 5) - .5) * 14 < (yy - 4) * .8)
    c.fill(tidy(soot_.astype(int), hood, 2) > 0, 'silt', 1)
    c.rect(20, 2, 81, 6, C('keep', 3)); c.rect(20, 2, 81, 2, DUST[2]); c.rect(20, 6, 81, 6, C('keep', 1)); c.rect(26, 4, 75, 4, INK)
    ashlar(c, 5, 44, 20, foot, 411, 3, 6, 11); ashlar(c, 81, 44, 96, foot, 413, 3, 6, 11); faded(c); c.shade((yy > 43) & ((xx == 20) | (xx > 93)), -1)
    c.rect(21, 44, 80, foot - 2, INK); c.rect(21, foot - 1, 80, foot, C('keep', 2)); c.rect(3, foot - 1, 98, foot, C('keep', 3)); c.rect(3, foot - 1, 98, foot - 1, C('keep', 4)); c.rect(3, foot, 98, foot, C('keep', 1))
    q = np.hypot((xx - cx) / 31, (yy - 73) / 30) + (noise(c.h, c.w, 5, 7) - .5) * .16
    inside = (xx > 20) & (xx < 81) & (yy > 43) & (yy < foot - 1)
    for r, t in ((1.0, 0), (.74, 1)):
        m = inside & (q < r)
        c.fill(m, 'ember', t); c.glow = np.where(m, C('ember', t), c.glow)
    c.c = np.where(inside & (q < 1) & ((yy % 5 == 1) | ((xx + yy // 5 * 5) % 10 == 0)), shift(c.c, -1), c.c)
    coals(c, 27, 73, foot - 7, foot - 2, frame, 5)
    fire(c, 38, foot - 4, frame, .42, HEARTH); fire(c, 63, foot - 4, frame + 2, .36, HEARTH)

    def pot(n):
        belly = ellipse(n.h, n.w, cx, 54, 23.5, 14.5) & (yy > 45)
        n.rect(33, 63, 36, foot - 3, C(IRON, 1)); n.rect(64, 63, 67, foot - 3, C(IRON, 1)); n.rect(33, 63, 33, foot - 3, C(IRON, 3))
        n.fill(belly, IRON, 1)
        n.fill(belly & (np.hypot((xx - cx + 9) / 13, (yy - 52) / 6.5) < 1), IRON, 2); n.fill(belly & (np.hypot((xx - cx + 13) / 5.5, (yy - 51) / 2.6) < 1), IRON, 3)
        low = belly & ~move(belly, 0, -2) & (np.abs(xx - cx) < 17)
        n.fill(low, 'ember', 2); n.glow = np.where(low, C('ember', 3), n.glow)
        n.fill(ellipse(n.h, n.w, cx, 45, 24, 4.4), IRON, 2); n.fill(ellipse(n.h, n.w, cx, 44.4, 24, 4.2), IRON, 4)
        broth = ellipse(n.h, n.w, cx, 45, 21, 2.9)
        n.fill(broth, 'amber', 2); n.fill(broth & (yy < 44), 'amber', 1); n.fill(broth & (np.hypot((xx - cx + 6) / 9, (yy - 46) / 1.2) < 1), 'amber', 3); n.glow = np.where(broth, n.c, n.glow)
        for k, (a, b) in enumerate(((36, 45), (45, 46), (57, 44), (64, 46))):
            if (frame + k * 2) % 6 < 3:
                n.c[b, a:a + 2] = n.glow[b, a:a + 2] = C('amber', 4)
        for x in (25, 73):
            n.map(x, 49, ['dcb', 'c.b', 'c.b', '.b.'], K)
    lay(c, pot)
    c.rect(3, 36, 98, 43, C('minefield', 2)); c.rect(3, 36, 98, 36, DUST[2]); c.rect(3, 37, 98, 37, C('minefield', 4)); c.rect(3, 38, 98, 38, C('minefield', 3)); c.rect(3, 42, 98, 43, C('minefield', 1)); c.rect(3, 44, 98, 44, INK); strokes(c, 6, 39, 95, 41, 7, 30, (8, 22), 0)
    lay(c, lambda n: (rod(n, [(59, 45), (69, 27), (77, 12)], 1.5, 'minefield', 4), n.map(75, 6, ['.dd.', 'd..c', '...c', '..cb'], K)))
    c.map(56, 42, ['.dcc.', 'dcccb', 'dccbb'], K)
    lay(c, lambda n: (n.rect(5, foot - 12, 22, foot - 10, C('minefield', 3)), n.rect(5, foot - 12, 22, foot - 12, DUST[2]), n.rect(7, foot - 9, 9, foot, C('minefield', 2)), n.rect(18, foot - 9, 20, foot, C('minefield', 1)), n.rect(5, foot - 5, 26, foot - 3, C('minefield', 3)), n.rect(5, foot - 5, 26, foot - 5, DUST[1]),
                      n.rect(23, foot - 2, 25, foot, C('minefield', 1))))   # the step he climbed to stir it
    cobweb(c, 21, 45, 1, 1, 11); cobweb(c, 10, 35, 1, -1, 9, 3); cobweb(c, 80, 45, -1, 1, 12, 2)
    return c


def stack(c, x, y, n, tones=(4, 2)):
    """`n` bowls one in another, the last one's foot at row `y`."""
    for k in range(n):
        c.rect(x, y - 2 - k * 2, x + 6, y - 2 - k * 2, C('pallor', tones[0] - (k % 3 == 1))); c.rect(x + 1, y - 1 - k * 2, x + 5, y - 1 - k * 2, C('pallor', tones[1]))
    c.rect(x + 2, y, x + 4, y, C('pallor', 1)); c.rect(x + 1, y - 2 * n, x + 4, y - 2 * n, DUST[2])


def bowls_eighty():
    """Seventy-nine of one kind. The eightieth has a red band, a shelf's best place, and holds twice as much."""
    c, yy, xx, cx, y1 = piece(5, 1, 40)
    c.rect(3, 3, 78, y1 - 17, C('minefield', 0)); c.rect(3, 3, 78, 3, C('minefield', 1))
    for x0, x1 in ((2, 5), (76, 79)):
        c.rect(x0, 1, x1, y1, C('minefield', 2)); c.rect(x0, 1, x0, y1, C('minefield', 4)); c.rect(x1, 1, x1, y1, C('minefield', 1))
    c.rect(1, 0, 80, 2, C('minefield', 3)); c.rect(1, 0, 80, 0, DUST[2]); c.rect(1, 2, 80, 2, C('minefield', 1))
    for j, y in enumerate((14, 26, 38)):
        c.rect(6, y, 75, y + 1, C('minefield', 3)); c.rect(6, y + 1, 75, y + 1, C('minefield', 1))
        for i in range(8):
            if j == 1 and i in (3, 4):
                continue
            stack(c, 8 + i * 8 + (i > 3) * 3, y - 1, (4, 3, 4, 4, 3, 4, 4, 2, 4)[(i + j * 3) % 9])
    c.map(34, 17, ['ppppppppppppp', 'psssssssssssq', 'pRRRRRRRRRRrq', '.srsrsrsrsrq.', '.qrrrrrrrrqq.', '..qqrrrrqqp..', '....qqqqp....'], {**K, 'p': C('pallor', 3), 'q': C('pallor', 2), 'r': C('pallor', 3), 's': C('pallor', 4), 'R': C('madder', 3)})
    c.rect(34, 24, 46, 24, C('minefield', 1)); c.map(35, 26, ['sssssssssss', 'srqqrqrqqrs'], K)
    c.rect(3, 40, 78, 42, C('minefield', 3)); c.rect(1, 40, 80, 40, DUST[1]); c.rect(1, 41, 80, 41, C('minefield', 4)); c.rect(1, 42, 80, 42, C('minefield', 2))
    c.rect(4, 43, 77, y1 - 2, C('minefield', 1))
    for a, b in ((7, 28), (30, 51), (53, 74)):
        panel(c, a, 44, b, y1 - 3, 'minefield', 2)
        c.rect((a + b) // 2, 48, (a + b) // 2 + 1, 48, C('oldhide', 3))
    c.rect(2, y1 - 1, 79, y1, C('minefield', 1)); c.rect(2, y1 - 1, 79, y1 - 1, C('minefield', 3))
    cobweb(c, 75, 3, -1, 1, 10); cobweb(c, 6, 41, 1, 1, 0.1)
    return stand(c, 5, 1)


def slate_menu():
    """Tomorrow's: a bowl that steams, four lines, and one of them struck out. The chalk is on its string."""
    c = Cel(34, 34)
    c.line(12, 6, 17, 2, C('minefield', 1)); c.line(22, 6, 17, 2, C('minefield', 1)); c.map(16, 1, ['dc', 'cb'], K)
    c.rect(3, 6, 30, 28, C('minefield', 3)); c.rect(3, 6, 30, 6, DUST[2]); c.rect(3, 28, 30, 28, C('minefield', 1)); c.rect(30, 7, 30, 28, C('minefield', 1)); c.rect(3, 7, 3, 28, C('minefield', 4))
    c.rect(5, 8, 28, 26, C('sunk', 0)); c.rect(5, 8, 28, 8, C('ink', 0)); c.rect(6, 22, 27, 25, C('sunk', 1)); c.rect(9, 23, 20, 24, C('sunk', 0))
    w, u = C('frost', 4), C('frost', 3)
    c.map(7, 10, ['..w..w..', '.w..w...', '........', 'wuuuuuuw', '.wuuuuw.', '..wwww..'], {'w': w, 'u': C('sunk', 2)})
    for x, y, run in ((17, 11, 'wwuwwu.wwu'), (17, 14, 'wuw.wwuw'), (7, 19, 'wwuw.wuwwuw.wwuww'), (7, 22, 'wuww.wwu')):
        for i, ch in enumerate(run):
            if ch != '.':
                c.dot(x + i, y + (i % 3 == 1), w if ch == 'w' else u)
    c.line(6, 20, 25, 18, w)
    c.line(28, 27, 29, 29, C('moult', 3)); c.rect(29, 30, 29, 31, C('frost', 4))
    return hang(c, 2)


def window_geranium():
    """Cobb put them out on the sill in two old helmets. They waited a year or two, then broke a pane and came in."""
    c = Cel(82, 34)
    yy, xx = np.mgrid[0:34, 0:82]
    c.rect(6, 5, 75, 24, C('keep', 3)); c.rect(6, 5, 75, 5, DUST[2]); c.rect(6, 5, 7, 24, C('keep', 4)); c.rect(75, 6, 75, 24, C('keep', 1))
    for x in (13, 34, 55):
        c.fill((xx >= x - 1) & (xx <= x + 14) & (yy >= 7) & (yy <= 21), 'ink', 0)
        for j in range(13):
            for i in range(14):
                c.map(x + i, 8 + j, ['l' if i in (4, 9) or j in (4, 9) else 'abbcccdde'[min(8, (i + j) // 3)]], rooms.GLASS_IN)
        c.map(x + 1, 9, ['..w', '.w.', 'w..'], rooms.GLASS_IN)
    hole = poly(34, 82, [(38, 13), (43, 11), (48, 14), (47, 21), (36, 21)])
    c.fill(hole, 'ink', 0)
    c.rect(3, 22, 78, 25, C('keep', 4)); c.rect(3, 22, 78, 22, DUST[2]); c.rect(3, 25, 78, 25, C('keep', 1))
    lay(c, lambda n: n.map(18, 17, HELM_TUB, STEEL_)); lay(c, lambda n: n.map(53, 17, HELM_TUB, STEEL_))
    vines = [(24, 13, 5, 26), (30, 16, 4, 16), (42, 17, 6, 34), (50, 15, 4, 16), (60, 13, 5, 26), (36, 22, 5, 22), (46, 24, 5, 24), (40, 28, 5, 26), (34, 31, 5, 20), (54, 27, 3.4, 12), (49, 31, 4, 16)]
    leafy(c, vines, 71, (2, 3, 4), ramp='leaf')
    heads(c, [(22, 8), (28, 12), (39, 11), (46, 17), (57, 8), (63, 11), (35, 20), (43, 25), (52, 23), (37, 27), (30, 28), (48, 28)])
    c.c[32:] = -1
    return window_in(hang(c, 5), 13, 8, 56, 12)


BLOOM = ['.4a.', '4a33', 'a332', '.32.']


def heads(c, spots):
    """Geraniums, each a fist of petals: lit from the upper left, one leaf of shade under it."""
    k = {'4': C('red', 3), 'a': C('ember', 4), '3': C('red', 2), '2': C('red', 1)}
    for x, y in spots:
        c.map(x, y + 1, ['....', '....', '...1', '.111'], {'1': C('leaf', 1)}); c.map(x, y, BLOOM, k)


def geranium_sink():
    """The stone sink they came down into. There was a little water in it; there is a lot of geranium."""
    c, yy, xx, cx, y1 = piece(4, 1, 10)
    c.rect(2, 14, 63, y1, C('keep', 3)); c.rect(2, 14, 63, 15, C('keep', 4)); c.rect(2, 16, 63, 16, C('keep', 1)); c.rect(62, 14, 63, y1, C('keep', 1)); c.rect(2, y1 - 1, 63, y1, C('keep', 1)); c.rect(2, 17, 3, y1 - 2, C('keep', 4))
    for x in (22, 43):
        c.rect(x, 17, x, y1 - 2, C('keep', 2))
    c.rect(28, 21, 35, 24, C('keep', 2)); c.rect(30, 25, 30, y1, C('fen', 2)); c.rect(31, 27, 31, y1, C('fen', 1))
    leafy(c, [(10, 10, 6, 34), (22, 8, 7, 46), (36, 8, 7, 46), (50, 10, 6, 36), (30, 15, 6, 22), (16, 17, 4, 14), (44, 18, 5, 18), (56, 16, 4, 12), (42, 25, 3.5, 10)], 73, (2, 3, 4))
    heads(c, [(6, 7), (13, 4), (20, 8), (27, 3), (34, 7), (41, 3), (47, 9), (54, 8), (31, 13), (15, 15), (45, 17), (41, 20)])
    c.c[y1 + 1:] = -1
    return stand(c, 4, 1)


def geranium_floor():
    """And on over the tiles, towards the pot, a hand's breadth a year."""
    c, yy, xx = canvas(84, 34)
    for pts in ([(3, 2), (14, 9), (30, 12), (48, 11), (66, 17), (80, 16)], [(14, 9), (20, 20), (34, 25), (47, 30)], [(48, 11), (56, 4), (64, 5)]):
        for a, b in zip(pts, pts[1:]):
            c.line(*a, *b, C('leaf', 1)); c.line(a[0], a[1] + 1, b[0], b[1] + 1, C('pine', 1))
    leafy(c, [(8, 5, 5, 20), (20, 11, 5, 20), (32, 13, 5, 20), (22, 20, 4, 12), (34, 25, 4, 14), (46, 12, 4.4, 14), (57, 7, 3.6, 9), (62, 16, 4, 11), (46, 29, 3, 7), (76, 17, 2.4, 5)], 77, (2, 3, 4))
    heads(c, [(12, 3), (24, 8), (37, 10), (31, 22), (53, 4), (61, 13)])
    for x, y in ((70, 24), (58, 25), (41, 19), (73, 10)):
        c.dot(x, y, C('red', 2)); c.dot(x + 1, y, C('red', 1))
    c.c[[0, -1]] = -1; c.c[:, [0, -1]] = -1
    return c, {'foot': [44, 33], 'cells': [5, 2], 'flat': True}


def table_cook():
    """Everything out for the morning: the board, the knife, eighty spoons, an apron folded in four. And the salt, still dry."""
    c, yy, xx, cx, y1 = piece(6, 2, 4)
    c.rect(8, 29, 89, 31, C('minefield', 1)); c.rect(9, y1 - 4, 88, y1 - 3, C('minefield', 1)); c.rect(9, y1 - 4, 88, y1 - 4, C('minefield', 2))
    for x in (5, 47, 88):
        leg(c, x, 28, y1, 4, 'minefield', 3)
    top(c, 2, 5, 95, 26, 85, 3, 'minefield', 3, (12, 19))
    flat = (xx >= 3) & (xx <= 94) & (yy >= 6) & (yy <= 22)
    dust = tidy((flat & (noise(c.h, c.w, 17, 41, 6) > .3)).astype(int), flat, 3) > 0
    c.c = np.where(dust, DUST[0], c.c); c.c = np.where(dust & (noise(c.h, c.w, 15, 43, 5) > .62), DUST[1], c.c)
    c.rect(2, 5, 95, 5, DUST[2])
    lay(c, lambda n: (n.rect(9, 11, 31, 20, C('moult', 3)), n.rect(9, 11, 31, 11, C('moult', 4)), n.rect(9, 20, 31, 20, C('moult', 1)), n.rect(6, 14, 8, 17, C('moult', 2))), line=('minefield', 1))
    for a in (12, 26):
        c.line(a, 13, a + 2, 17, C('moult', 2))
    lay(c, lambda n: n.map(13, 13, ['.hhhhhhhhh......', 'hhggggggggb2222.', '..gggggggfb21112'], {'h': C('iron', 4), 'g': C('iron', 3), 'f': C('iron', 2), 'b': C('oldhide', 3), '2': C('minefield', 2), '1': C('minefield', 1)}), line=('moult', 1))
    lay(c, lambda n: (n.rect(39, 9, 50, 11, C('minefield', 3)), n.rect(39, 9, 50, 9, C('minefield', 4)), n.rect(39, 12, 50, 18, C('minefield', 2)), n.rect(39, 12, 39, 18, C('minefield', 3)), n.rect(41, 10, 48, 11, C('ivory', 4)), n.rect(42, 9, 46, 9, C('plaster', 5)), n.rect(43, 14, 46, 16, C('ivory', 3)), n.rect(39, 4, 50, 8, C('minefield', 2)), n.rect(39, 4, 50, 4, DUST[2])))
    for x, y in ((54, 14), (56, 17), (53, 18)):
        c.dot(x, y, C('ivory', 4))

    def crock_(n):
        for x, y, t in ((61, 2, 4), (64, 0, 3), (67, 1, 4), (70, 2, 3), (63, 4, 3), (68, 4, 2)):
            n.rect(x, y, x + 1, y + 2, C('moult', t)); n.rect(x + (x < 66), y + 3, x + (x < 66), 10, C('moult', 2))
        n.rect(60, 9, 71, 20, C('pallor', 2)); n.rect(60, 9, 71, 9, C('pallor', 4)); n.rect(60, 10, 62, 20, C('pallor', 3)); n.rect(70, 10, 71, 20, C('pallor', 1)); n.rect(60, 13, 71, 14, C('woad', 1))
    lay(c, crock_)

    def apron(n):
        n.rect(76, 14, 91, 23, C('pallor', 3)); n.rect(76, 14, 91, 14, C('pallor', 4)); n.rect(78, 24, 91, 31, C('pallor', 3)); n.rect(78, 24, 91, 24, C('pallor', 2)); n.rect(83, 25, 83, 31, C('pallor', 2)); n.rect(88, 25, 88, 31, C('pallor', 2)); n.rect(78, 31, 91, 31, C('pallor', 1)); n.rect(76, 19, 91, 19, C('pallor', 2))
        n.rect(85, 26, 86, 27, C('minefield', 1))
    lay(c, apron)
    return stand(c, 6, 2)


def bowl_dog():
    """Licked every evening for fifty years by one dog after another: the only thing in here without any dust."""
    c, yy, xx, cx, y1 = piece(1, 1, 0)
    c.fill(ellipse(c.h, c.w, 8.5, y1 - 3, 6.4, 3.6), 'soil', 3); c.fill(ellipse(c.h, c.w, 8.5, y1 - 4, 6.4, 2.6), 'soil', 5); c.fill(ellipse(c.h, c.w, 8.5, y1 - 4, 4.8, 1.7), 'soil', 2); c.rect(6, y1 - 3, 10, y1 - 3, C('soil', 4))
    return stand(c, 1, 1)


MOUSE = ['.......oo.oo.', '.......opmop.', '...mmmmmMMMm.', '..mmmmmmMMeMm', '.mmmmmmmmMMMn', '.mmmmmmmmmMb.', '..bbbmmmbbb..', '...n.n..n.n..']


def mouse_stores(frame):
    """Three heaps on three saucers: whole, broken, and for guests. She goes back and forth, one grain at a time, and has never eaten in between."""
    c, yy, xx, cx, y1 = piece(4, 1, 13)
    grain = [C('straw', 3), C('straw', 2), C('straw', 1)]

    def sack_(n):
        body = ellipse(n.h, n.w, 54, y1 - 9, 10.5, 9) & (yy <= y1 - 1)
        n.fill(body, 'moult', 2); n.fill(body & (np.hypot((xx - 51) / 7, (yy - y1 + 12) / 4.6) < 1), 'moult', 3); n.fill(body & (xx > 60), 'moult', 1); n.rect(47, y1 - 20, 57, y1 - 17, C('moult', 3)); n.rect(55, y1 - 20, 57, y1 - 17, C('moult', 2)); n.rect(48, y1 - 17, 56, y1 - 16, C('cinders', 2)); n.rect(47, y1 - 20, 57, y1 - 20, DUST[2])
        n.rect(55, y1 - 9, 59, y1 - 5, C('pallor', 3)); n.rect(55, y1 - 5, 59, y1 - 5, C('pallor', 1))
    lay(c, sack_)
    c.map(39, y1 - 5, ['....a', '..aab', '.aabb', 'aabbb', 'abbcc'], dict(zip('abc', grain)))
    for k, (x, high, wide) in enumerate(((32, 6, 5), (19, 5, 4), (7, 3, 3))):
        z = y1 - 10
        lay(c, lambda n: (n.rect(x - 6, z, x + 4, z, C('pallor', 4)), n.rect(x - 5, z + 1, x + 3, z + 1, C('pallor', 2)), n.rect(x - 3, z + 2, x + 1, z + 2, C('pallor', 1))))
        for j in range(high):
            half = wide * (j + 1) // high
            c.rect(x - 1 - half, z - high + j, x - 1 + half, z - high + j, grain[min(2, (k == 1) + (j > high // 2))]); c.dot(x - half, z - high + j, grain[0 if k != 1 else 1])
    c.map(4, y1 - 15, ['..4.', '.443', '4434'], {'4': C('gilt', 3), '3': C('gilt', 2)})   # the guests get cheese
    x, right, full = ((33, 1, 0), (33, 1, 1), (27, 0, 1), (18, 0, 1), (13, 0, 1), (13, 0, 0), (20, 1, 0), (28, 1, 0))[frame]
    y = y1 - 7 - (frame in (3, 7))
    lay(c, lambda n: n.map(x, y, MOUSE, {'m': C('hide', 3), 'M': C('hide', 4), 'b': C('hide', 2), 'o': C('hide', 3), 'p': C('petal', 1), 'e': INK, 'n': C('petal', 2)}, flip=not right))
    tail = [(x, y + 5), (x - 2, y + 6), (x - 5, y + 5), (x - 7, y + 6)] if right else [(x + 12, y + 5), (x + 14, y + 6), (x + 17, y + 5), (x + 19, y + 6)]
    for a, b in zip(tail, tail[1:]):
        c.line(*a, *b, C('petal', 0))
    if full:
        a = x + 12 if right else x - 1
        c.rect(a, y + 5, a + 1, y + 6, grain[0])
    return c


def cook():
    return {'hearth_cobb': stand([hearth_cobb(i) for i in range(6)], 6, 1, flame=[50, 68], smoke=[50, 5], steam=[46, 42], burns='hearth'),
            'mouse_stores': (lambda p: (p[0], {**p[1], 'fps': 3}))(stand([mouse_stores(i) for i in range(8)], 4, 1)),
            'old_sacks': asleep(sacks_in(), 3), 'old_casks': asleep(casks(), 4), 'old_stool': asleep(stool(), 5), 'old_barrel': asleep(barrel(), 6),
            **{f.__name__: f() for f in (bowls_eighty, slate_menu, window_geranium, geranium_sink, geranium_floor, table_cook, bowl_dog)}}


# ---- the west watch: a game of cards, a lantern, and whatever comes up the road


def west_wall(c):
    """Boards the weather has had at from both sides, over a course of field stones."""
    planks(c, 0, 5, c.w - 1, 20, 17, 'oldhide', 2, 11)
    rubble(c, 0, 24, c.w - 1, 29, 23, 3, 6, (9, 17)); faded(c)
    rooms.rail(c, 21, 'minefield', 4); rooms.skirting(c, 'keep', 2); rooms.plate(c, 19, 'minefield', 2)


def west_floor(c, worn):
    """Slates as long as a man, laid across. The dust has drifted to the walls; round the table it never settled."""
    yy, xx = grid_of(c)
    slabs(c, 37, [('keep', 2), ('keep', 2), ('keep', 2), ('iron', 1)], 52, 12, C('keep', 1), None, .37)
    line = c.c == C('keep', 1)
    m = np.ones((c.h, c.w), bool)
    edge = np.minimum(np.minimum(xx, c.w - 1 - xx) / 58, np.minimum(yy, c.h - 1 - yy) / 30)
    for seed, high, code, rim in ((3, .62, DUST[0], C('keep', 4)), (8, .27, DUST[1], DUST[2])):
        drift = tidy((edge + (noise(c.h, c.w, 34, seed, 9) - .5) * 1.3 + worn * .8 < high).astype(int), m, 3) > 0
        c.c = np.where(drift & ~(line & (noise(c.h, c.w, 9, seed + 1, 3) > .45)), code, c.c)
        c.c = np.where(drift & ~move(drift, 0, 1) & (noise(c.h, c.w, 7, seed + 2) > .45), rim, c.c)
    prints(c, [(196, 88), (176, 66), (152, 58)], C('keep', 1)); prints(c, [(24, 34), (52, 60), (94, 72)], C('keep', 1))


def lookout():
    """The whole road, from the ford to the gate, in five panes. At night there is one lit window in all of it."""
    c = Cel(130, 34)
    c.rect(2, 5, 127, 22, C('minefield', 2)); c.rect(2, 5, 127, 5, DUST[2]); c.rect(2, 22, 127, 22, C('minefield', 0))
    n, x0, y0 = 110, 10, 8
    far = noise(2, n, 13, 5)[0] * 5 + noise(2, n, 5, 6)[0] * 1.5
    near = noise(2, n, 26, 9)[0] * 4
    stars = {(9, 1), (27, 3), (48, 0), (63, 2), (88, 1), (101, 3)}
    for i in range(n):
        for j in range(12):
            day, night = C('mist', 4 if j < 3 else 3), C('blue', 0 if j < 5 else 1)
            if (i, j) in stars:
                night = C('mist', 4)
            if j > 7 - far[i]:
                day, night = C('frost', 3), C('sunk', 1)
            if j > 9.4 - near[i]:
                day, night = C('linen', 3), C('sunk', 0)
            if j > 10.6 - near[(i + 40) % n] * .5:
                day, night = C('linen', 2), C('ink', 2)
            bend = [58 + 26 * np.sin(q * .62) * (12 - q) / 9 for q in (j, j + .8)]
            if j > 6 and min(bend) - (j - 6) * .5 < i < max(bend) + .6 + (j - 6) * .5:
                day, night = C('ivory', 3), C('sunk', 2)
            if (i, j) in ((89, 7), (90, 7), (89, 8), (90, 8)):
                day, night = C('tile', 2), C('amber', 3)
            c.c[y0 + j, x0 + i], c.glow[y0 + j, x0 + i] = day, night
    for i in range(6):                                                        # the mullions
        x = x0 - 2 + i * 22
        c.rect(x, 6, x + 1, 21, C('minefield', 3)); c.rect(x + 1, 6, x + 1, 21, C('minefield', 1)); c.glow[6:22, x:x + 2] = -1
    c.rect(8, 7, 121, 7, INK); c.rect(8, 20, 121, 20, INK)
    for i in (1, 3):
        c.map(x0 + i * 22 + 1, 8, ['...w', '..w.', '.w..'], {'w': C('mist', 5)})
    c.rect(0, 23, 129, 26, C('minefield', 3)); c.rect(0, 23, 129, 23, DUST[2]); c.rect(0, 26, 129, 26, C('minefield', 1))
    lay(c, lambda k: (rod(k, [(84, 21), (94, 20)], 1.7, 'oldhide', 3), rod(k, [(95, 20), (103, 19)], 1.2, 'oldhide', 4)))   # the glass, put down for a minute
    cobweb(c, 10, 8, 1, 1, 8); cobweb(c, 119, 8, -1, 1, 7, 2)
    return window_in(hang(c, 8), 10, 8, 110, 12)


def rack_watch():
    """Room for nine. Two spears and a broom; of the others, only where the dust didn't fall."""
    c, yy, xx, cx, y1 = piece(3, 1, 40)
    c.rect(4, 5, 45, y1 - 6, C('keep', 3)); c.rect(4, 5, 45, 6, C('keep', 2))
    for x in (8, 17, 21, 30, 38, 42):                                         # those that went
        c.rect(x, 9, x, y1 - 7, C('minefield', 1)); c.map(x - 1, 6, ['.a.', 'aaa', 'aaa', '.a.'], {'a': C('minefield', 1)})
    for y in (18, y1 - 14):
        c.rect(2, y, 47, y + 2, C('minefield', 3)); c.rect(2, y, 47, y, DUST[2]); c.rect(2, y + 2, 47, y + 2, C('minefield', 1)); c.rect(4, y + 3, 45, y + 3, C('keep', 1))
    for x in (12, 34):
        lay(c, lambda n: n.map(x - 1, 1, SPEAR, STEEL) or n.rect(x, 20, x, y1 - 4, C('hide', 3)))
    lay(c, lambda n: (n.rect(25, 2, 26, y1 - 14, C('hide', 4)), n.rect(26, 2, 26, y1 - 14, C('hide', 2)), n.map(22, y1 - 15, ['..1111..', '.443322.', '44343322', '43433232', '43433232', '4.43.232', '3..3.2.2'], {q: C('thatch', int(q)) for q in '1234'})))
    for x in (2, 45):
        c.rect(x, 4, x + 2, y1, C('minefield', 2)); c.rect(x, 4, x, y1, C('minefield', 4)); c.rect(x + 2, 4, x + 2, y1, C('minefield', 1)); c.rect(x, 4, x + 2, 4, DUST[2])
    c.rect(2, y1 - 5, 47, y1 - 2, C('minefield', 2)); c.rect(2, y1 - 5, 47, y1 - 5, DUST[1]); c.rect(2, y1 - 2, 47, y1 - 2, C('minefield', 1))
    cobweb(c, 44, 7, -1, 1, 9, 2)
    return stand(c, 3, 1)


def table_cards(frame):
    """Nobody has got up for good. The lantern was filled; the four coppers are Dunn's; one hand is better than it looks."""
    c, yy, xx, cx, y1 = piece(3, 2, 12)
    pedestal(c, cx, 32, y1)
    round_top(c, cx, 20, 22.6, 12.4, 3)
    c.shade(ellipse(c.h, c.w, cx, 19, 13, 6.4) & ~ellipse(c.h, c.w, cx, 19, 12, 5.6), -1)
    hand(c, 9, 10, ((0, 1), (4, 0), (8, 0)), CARD[:5] + CARD[-2:]); hand(c, 4, 19, ((0, 0), (4, 1)), CARD[:5] + CARD[-2:]); hand(c, 33, 16, ((0, 0), (4, 0), (8, 1)), CARD[:5] + CARD[-2:])
    hand(c, 16, 24, ((0, 1), (4, 0), (8, 0), (12, 1)))
    hand(c, 25, 15, ((0, 0),), ['iiiii', 'ihihi', 'ihhhi', 'iihii', 'iiiii', 'qqqqq'])                                                         # what was led
    for x, y in ((15, 19), (19, 20), (17, 17), (21, 17)):                     # what is in the middle
        c.map(x, y, ['ab', 'bc'], {'a': C('copper', 5), 'b': C('copper', 3), 'c': C('copper', 1)})
    lay(c, lambda n: n.map(37, 8, TANKARD, K), line=(T, 1)); lay(c, lambda n: n.map(35, 24, TANKARD, K), line=(T, 1))
    lay(c, lambda n: lantern(n, 26, 4, frame, True)); c.map(27, 1, ['.dd.', 'd..d', 'd..d'], K)
    return c


CARD = ['iiiii', 'irrri', 'irori', 'irrri', 'irori', 'irrri', 'iiiii', 'qqqqq']


def hand(c, x, y, places, card=CARD):
    """Cards held by somebody and put down as they were: face down, each half over the one before."""
    k = {'i': C('ivory', 4), 'q': C('ivory', 1), 'r': C('madder', 2), 'o': C('madder', 3), 'h': C('red', 2)}
    for dx, dy in places:
        lay(c, lambda n: n.map(x + dx, y + dy, card, k), line=(T, 0))


def stool_tipped():
    """Somebody stood up in a hurry, fifty years ago."""
    c, yy, xx, cx, y1 = piece(1, 1, 2)
    for a, b, t in (((8, 5), (15, 3), 3), ((9, 9), (16, 9), 1), ((8, 14), (15, 16), 2)):
        lay(c, lambda n: (n.line(*a, *b, C(T, t)), n.line(a[0], a[1] + 1, b[0], b[1] + 1, C(T, max(0, t - 1)))), line=(T, 0))
    seat = ellipse(c.h, c.w, 5.5, 10, 3.4, 7.2)
    lay(c, lambda n: (n.fill(move(seat, 2, 0), T, 1), n.fill(seat, T, 3), n.fill(seat & ~move(seat, 1, 1), T, 4), n.fill(ellipse(n.h, n.w, 5.8, 10.4, 1.4, 3.4), T, 2)), line=(T, 0))
    return stand(c, 1, 1)


def register():
    """The watch's book, on its slope. A line an hour, and every line says the same thing."""
    c, yy, xx, cx, y1 = piece(2, 1, 12)
    for x in (4, 27):
        leg(c, x, 16, y1, 3, 'minefield', 3)
    c.rect(7, y1 - 4, 26, y1 - 3, C('minefield', 1))
    c.rect(2, 7, 31, 18, C('minefield', 3)); c.rect(2, 7, 31, 7, DUST[2]); c.rect(2, 17, 31, 20, C('minefield', 1)); c.rect(2, 16, 31, 16, C('minefield', 4)); c.rect(2, 8, 2, 15, C('minefield', 4))
    lay(c, lambda n: n.map(8, 5, ['.ssssssss.ssssss.', 'srrrrrrrsrrrrrsss', 'sssssssssrsssssss', 'srrrrrrrsrrrrrsss', 'sssssssssrsssssss', 'srrrrrrrsrrrsssss', 'sssssssssrsssssss', 'srrrrrrrsrsssssss', 'qqqqqqqqqqqqqqqqq'], {'s': C('pallor', 4), 'r': C('pallor', 2), 'q': C('pallor', 1)}))
    lay(c, lambda n: n.map(27, 6, ['.ba', '.ba', 'dcc', 'dcb', 'dcb'], {'a': C('pallor', 4), 'b': C('pallor', 3), 'c': C('sunk', 1), 'd': C('sunk', 2)}))
    return stand(c, 2, 1)


def hourglass(frame):
    """As tall as a drummer. It is said to hold one watch."""
    c, yy, xx, cx, y1 = piece(1, 1, 18)
    glass, sand = C('mist', 2), (C('straw', 3), C('straw', 2), C('straw', 1))
    half = lambda y: 5 if abs(y - 17) > 9 else max(.6, 5 * np.sqrt(abs(y - 17) / 9))
    for y in range(7, 28):
        h = half(y)
        c.rect(int(round(8.5 - h)), y, int(round(8.5 + h)), y, C('sunk', 1))
        c.dot(round(8.5 - h), y, C('mist', 3)); c.dot(round(8.5 + h), y, C('sunk', 2))
        if 13 <= y <= 16 or y >= 21:
            r = h - 1 if y < 17 else min(h - 1, (y - 20) * 1.1)
            if r > 0:
                c.rect(int(round(8.5 - r)), y, int(round(8.5 + r)), y, sand[1]); c.rect(int(round(8.5 - r)), y, int(8), y, sand[0]); c.dot(round(8.5 + r), y, sand[2])
    c.rect(6, 9, 6, 12, C('mist', 4))
    if frame in (3, 4):                                                       # the grain
        c.dot(8, 18 + (frame - 3) * 2, sand[0])
    for y in (3, 28):
        c.rect(1, y, 16, y + 2, C('minefield', 3)); c.rect(1, y, 16, y, DUST[2] if y == 3 else C('minefield', 4)); c.rect(1, y + 2, 16, y + 2, C('minefield', 1))
    for x in (2, 15):
        c.rect(x, 6, x, 27, C('minefield', 3 if x == 2 else 1))
    return c


def brazier_cold():
    """It went out by itself. The kettle has been on ever since."""
    c, yy, xx, cx, y1 = piece(2, 1, 14)
    for a, b in ((8, 4), (24, 28), (16, 16)):
        c.line(a, 18, b, y1, C(IRON, 2)); c.line(a + 1, 18, b + 1, y1, C(IRON, 1))
    basket = ellipse(c.h, c.w, 16.5, 14, 13, 8.4) & (yy >= 12)
    c.fill(basket, IRON, 1); c.shade(basket & (xx < 12), 1)
    for x in range(6, 29, 4):
        c.rect(x, 13, x, 20, C('ink', 0))
    c.fill(ellipse(c.h, c.w, 16.5, 12, 13.4, 3.6), IRON, 3); c.fill(ellipse(c.h, c.w, 16.5, 12.2, 11.4, 2.5), 'keep', 3); c.fill(ellipse(c.h, c.w, 14, 12, 6, 1.4), 'frost', 4)
    k = Cel(c.w, c.h); k.map(11, 1, KETTLE, K); ink(faded(k)); c.put(k, 0, 0)
    dusted(c, 9); cobweb(c, 27, 11, 1, -1, 0.1)
    c.line(22, 5, 29, 11, C('frost', 4)); c.line(21, 8, 27, 11, C('keep', 4))
    return stand(c, 2, 1)


def drum_watch():
    """To be beaten when somebody comes. The dust on it is even, but for one evening walk."""
    c, yy, xx, cx, y1 = piece(2, 2, 2)
    top_, r, ry = 11, 15.4, 7.6
    body = (np.abs(xx - cx) <= r) & (yy > top_) & (yy <= y1 - 8 + 7.4 * np.sqrt(np.clip(1 - ((xx - cx) / r) ** 2, 0, 1)))
    c.fill(body, 'chest', np.array([3, 2, 2, 2, 1, 1, 0, 0])[np.clip(((xx - cx + r) * 8 / (2 * r + 1)).astype(int), 0, 7)])
    rim = lambda y, h, t: (lambda m: (c.fill(m, 'minefield', t), c.fill(m & (xx < cx - 6), 'minefield', t + 1), c.fill(m & (xx > cx + 9), 'minefield', t - 1)))((np.abs(xx - cx) <= r) & (yy > y + ry * np.sqrt(np.clip(1 - ((xx - cx) / r) ** 2, 0, 1)) - h) & (yy <= y + ry * np.sqrt(np.clip(1 - ((xx - cx) / r) ** 2, 0, 1))))
    for i, x in enumerate(range(-14, 15, 7)):                                 # its cords
        a, b = cx + x, min(cx + 14, cx + x + (4 if i % 2 == 0 else -4))
        dip = lambda q: 6 * np.sqrt(max(0, 1 - ((q - cx) / r) ** 2))
        c.line(a, top_ + dip(a), b, y1 - 9 + dip(b), C('moult', 4)); c.line(b, y1 - 9 + dip(b), min(cx + 14, a + 7), top_ + dip(min(cx + 14, a + 7)), C('moult', 3))
    rim(y1 - 7, 3, 2)
    skin = ellipse(c.h, c.w, cx, top_, r + .3, ry)
    c.fill(move(skin, 0, 2), 'minefield', 2); c.fill(move(skin, 0, 2) & (xx < cx - 5), 'minefield', 3); c.fill(skin, 'minefield', 4); c.fill(ellipse(c.h, c.w, cx, top_, r - 1.4, ry - 1.2), 'moult', 4); c.fill(ellipse(c.h, c.w, cx + 1, top_ - 1, r - 4, ry - 3), 'pallor', 4)
    for x, y in ((6, 13), (11, 10), (16, 11), (21, 8), (25, 9)):
        c.map(x, y, ['a.a', '.a.', 'aaa'], {'a': C('moult', 2)})
    return stand(c, 2, 2)


def arrows():
    """Four hundred, counted. The feathers have gone to line a nest in the other tower."""
    c, yy, xx, cx, y1 = piece(2, 1, 14)
    for x, y in ((7, 6), (11, 4), (15, 7), (19, 5), (23, 4), (27, 7)):        # those behind
        c.rect(x, y, x, 17, C('moult', 1))
    for i, (x, y, dye) in enumerate(((5, 6, 'chest'), (9, 8, 'pallor'), (13, 5, 'pallor'), (17, 8, 'sunk'), (21, 7, 'pallor'), (25, 5, 'chest'), (29, 8, 'pallor'))):
        def one(n):
            n.rect(x, y - 1, x, 17, C('moult', 4))
            if i not in (2, 4):                                               # these two have been to the nest
                n.rect(x - 1, y, x - 1, y + 5, C(dye, 4)); n.rect(x + 1, y + 1, x + 1, y + 6, C(dye, 2))
        lay(c, one, line=('ink', 0))
    c.rect(2, 16, 31, y1, C('minefield', 2)); c.rect(2, 16, 31, 16, DUST[2]); c.rect(2, 17, 31, 17, C('minefield', 3))
    for y in (22, 27):
        c.rect(2, y, 31, y, C('minefield', 0)); c.rect(2, y + 1, 31, y + 1, C('minefield', 3))
    for x in (2, 28):
        c.rect(x, 17, x + 3, y1, C('minefield', 3)); c.rect(x + 3, 17, x + 3, y1, C('minefield', 1))
    c.rect(2, y1, 31, y1, C('minefield', 1))
    return stand(c, 2, 1)


def west():
    shut = [table_cards(i) for i in range(4)]
    return {'table_cards': stand(shut, 3, 2, flame=[29, 10], burns='fire'), 'hourglass': (lambda p: (p[0], {**p[1], 'fps': 2}))(stand([hourglass(i) for i in range(8)], 1, 1)), 'old_cloaks': asleep(coat_pegs(), 8), 'stool_warm': stool(),
            **{f.__name__: f() for f in (lookout, rack_watch, stool_tipped, register, brazier_cold, drum_watch, arrows)}}


# ---- the east watch: round, under the bell. Everything squared off for an inspection that is still expected


def east_wall(c):
    """Lime over the turret's stones, and a band of blue drawn round it, twice, the second time straighter."""
    limewashed(c, 0, 21, 61); faded(c)
    yy, xx = grid_of(c)
    low = yy >= 22
    c.fill(low, 'sunk', 2); c.fill(low & (noise(c.h, c.w, 15, 63, 6) > .6), 'sunk', 1); c.fill(yy == 22, 'pallor', 4); c.fill(yy == 23, 'sunk', 1)
    c.fill(low & (noise(c.h, c.w, 7, 64, 4) > .74) & (yy < 29), 'pallor', 2)   # where it has flaked
    c.fill(yy > 28, 'minefield', 3); c.fill(yy == 29, 'minefield', 4); c.fill(yy == 31, 'minefield', 1); c.fill(yy < 2, 'minefield', 2)


def east_floor(c, worn, cx, cy):
    """Boards, swept by the dog's tail. Across them the chalk line that heels are to touch."""
    yy, xx = grid_of(c)
    planks(c, 0, 0, c.w - 1, c.h - 1, 67, 'minefield', 3, 10)
    c.shade((worn + (noise(c.h, c.w, 20, 68, 7) - .5) * .6 > .8), 1)
    edge = 1 - np.hypot((xx - cx) / 107, (yy - cy) / 78)
    for seed, high, code, rim in ((5, .2, DUST[0], C('keep', 4)), (9, .1, DUST[1], DUST[2])):
        drift = tidy((edge + (noise(c.h, c.w, 26, seed, 9) - .5) * .34 < high).astype(int), np.ones((c.h, c.w), bool), 3) > 0
        c.c = np.where(drift, code, c.c); c.c = np.where(drift & ~move(drift, 0, 1) & (noise(c.h, c.w, 7, seed + 2) > .45), rim, c.c)
    c.fill((yy >= 128) & (yy <= 129) & (np.abs(xx - cx) < 92) & (noise(c.h, c.w, 4, 71, 2) > .3), 'pallor', 4)
    for x in (56, 88, 184, 216):                                              # where each of the four stands
        c.rect(x, 126, x, 131, C('pallor', 4))


def slit():
    """A window for an arrow. It has let in rain, a wasp, and the light of some eighteen thousand mornings."""
    c = Cel(18, 34)
    c.rect(2, 4, 15, 22, C('keep', 4)); c.rect(2, 4, 15, 4, DUST[2]); c.rect(13, 5, 15, 22, C('keep', 2)); c.rect(2, 5, 3, 22, C('keep', 3))
    c.rect(4, 6, 13, 20, INK)
    for j in range(13):
        for i in range(8):
            day, night = (C('mist', 5 if j < 3 else 4), C('blue', 1)) if j < 7 + (i > 4) else (C('frost', 3), C('sunk', 1)) if j < 10 - (i < 3) else (C('linen', 3), C('sunk', 0))
            if (i, j) in ((2, 1), (6, 4)):
                night = C('mist', 4)
            c.c[7 + j, 5 + i], c.glow[7 + j, 5 + i] = day, night
    c.rect(1, 21, 16, 24, C('keep', 4)); c.rect(1, 21, 16, 21, DUST[2]); c.rect(1, 24, 16, 24, C('keep', 1))
    return window_in(hang(c, 1), 5, 7, 8, 13)


def bell_rope():
    """It comes down from the turret through a hole worn oval. Nobody is to pull it unless somebody comes."""
    c, yy, xx, cx, y1 = piece(1, 1, 42, 4)
    c.rect(4, 1, 21, 5, C('minefield', 3)); c.rect(4, 1, 21, 1, DUST[2]); c.rect(4, 5, 21, 5, C('minefield', 1)); c.rect(9, 3, 15, 5, C('ink', 0))
    oval = lambda y, r: ellipse(c.h, c.w, 12.5, y, r, r * .42)
    for y, r in ((y1 - 4, 10), (y1 - 6, 8.4), (y1 - 8, 6.6)):                 # coiled as the book says, each turn inside the last
        m = oval(y, r)
        lay(c, lambda n: (n.fill(m, 'hide', 4), n.fill(m & ((xx - yy) % 4 == 0), 'hide', 2), n.fill(m & ~move(m, 0, -1), 'hide', 2), n.fill(oval(y, r - 2.4), 'hide', 1)), line=('hide', 0))
    def fall(n):
        for y in range(3, y1 - 8):
            n.rect(12, y, 13, y, C('hide', 4)); n.dot(12 + (y // 2) % 2, y, C('hide', 2))
    lay(c, fall, line=('ink', 0))
    def wool(n):                                                              # what hands hold: wool, in three colours, as good as new
        for y in range(17, 34):
            r = 2 if 18 <= y <= 32 else 1
            ramp, t = (('madder', 3), ('ivory', 4), ('woad', 3))[(y - 17) // 3 % 3]
            n.rect(12 - r, y, 13 + r, y, C(ramp, t)); n.dot(12 - r, y, C(ramp, min(t + 1, SIZE[RAMP[ramp]] - 1))); n.rect(12 + r, y, 13 + r, y, C(ramp, t - 1))
    lay(c, wool, line=('ink', 0))
    return stand(c, 1, 1)


def bunk_square(creased=False):
    """Made for the inspection: its corners folded twice, its blanket drawn so flat that the dust lies on it like a second one."""
    c, y1, x1 = bed_frame(6, 0, 'minefield')
    c.rect(3, 9, x1 - 1, y1 - 6, C('pallor', 3))
    c.rect(4, 8, x1 - 2, 13, C('pallor', 4)); c.rect(4, 13, x1 - 2, 13, C('pallor', 2)); c.rect(x1 - 2, 8, x1 - 2, 13, C('pallor', 2))
    c.rect(3, 16, x1 - 1, y1 - 6, C('sunk', 2)); c.rect(3, 16, x1 - 1, 17, C('pallor', 4)); c.rect(3, 18, x1 - 1, 18, C('sunk', 1)); c.rect(3, 19, 3, y1 - 6, C('sunk', 3)); c.rect(x1 - 1, 19, x1 - 1, y1 - 6, C('sunk', 1))
    for y in (22, 24):
        c.rect(3, y, x1 - 1, y, C('pallor', 3))
    if creased:                                                               # somebody turned round in it three times
        yy, xx = grid_of(c)
        nest = ellipse(c.h, c.w, 9, 21, 4.8, 3.4)
        c.fill(nest, 'sunk', 1); c.fill(nest & ~move(nest, 0, -1), 'sunk', 3); c.fill(nest & ~move(nest, 0, 1), 'sunk', 0)
        for x, y in ((6, 21), (10, 20), (11, 22), (8, 23)):
            c.rect(x, y, x + 1, y, C('oldhide', 4))
    else:
        c.rect(5, 27, x1 - 3, y1 - 7, C('sunk', 3)); c.rect(5, 27, x1 - 3, 27, DUST[2]); c.rect(5, y1 - 7, x1 - 3, y1 - 7, C('sunk', 1))
    footboard(c, y1, x1, 'minefield')
    return stand(c, 1, 2)


BOOT = ['.aaaaa...', '.hhkko...', '.bwkko...', '.bwkko...', '.bwkko...', '.bkkkoo..', '.bkkkkkoo', '.bkkkwwko', '.kkkkkkko', 'sssssssss']
WAX = {'a': C('cocoa', 3), 'h': C('cocoa', 2), 'b': C('tar', 3), 'k': C('tar', 1), 'o': C('tar', 0), 'w': C('mist', 5), 's': C('cocoa', 1)}


def boots(pair=True):
    """Heels to the chalk. The only thing in here with no dust on it."""
    c, yy, xx = canvas(20, 14)
    for x, y in (((8, 1), (2, 2)) if pair else ((2, 2),)):
        lay(c, lambda n: n.map(x, y, BOOT, WAX), line=('ink', 0))
    if not pair:                                                              # and where the other would be, chalked round
        for x, y in ((12, 2), (13, 2), (14, 2), (15, 2), (11, 4), (11, 6), (11, 8), (11, 10), (12, 11), (14, 11), (16, 11), (18, 10), (18, 8), (17, 7), (16, 5), (16, 3)):
            c.dot(x, y, C('pallor', 4))
    return c, {'foot': [10, 13], 'cells': [1, 1], 'flat': True}


def kit_laid():
    """Everything a guard owns, squared on a blanket."""
    c, yy, xx = canvas(52, 32)
    c.rect(1, 1, 50, 30, C('chest', 1)); c.rect(2, 2, 49, 29, C('chest', 2)); c.rect(4, 4, 47, 27, C('chest', 3)); c.rect(5, 5, 46, 26, C('chest', 2))
    for x in range(2, 50, 2):
        c.dot(x, 1, C('moult', 4)); c.dot(x, 30, C('moult', 3))
    def put(x, y, rows, k):
        lay(c, lambda n: n.map(x, y, rows, k), line=('chest', 0))
    put(7, 7, ['.iih.', 'iihhg', 'ihhgg', '.hgg.', '..g..', '..i..', '..h..', '..h..', '..h..', '..g..'], K)                      # a spoon
    put(14, 7, ['ppppppp', 'pqqqqqo', 'p.p.p.o', 'p.p.p.o', 'p.p...o'], {'p': C('moult', 4), 'q': C('moult', 3), 'o': C('moult', 2)})   # a comb, one tooth short
    put(14, 15, ['EEDDDDD', 'DDDCCCC', '...BB..'], STEEL_)                                                                            # a razor
    put(25, 7, ['.ssssss.', 'srrrrrrq', 'srrrrrrq', 'srrrrrrq', 'qqqqqqqq'], {'s': C('pallor', 4), 'r': C('pallor', 3), 'q': C('pallor', 1)})   # a shirt, folded
    put(25, 14, ['.ssssss.', 'srrrrrrq', 'srrrrrrq', 'qqqqqqqq'], {'s': C('sunk', 3), 'r': C('sunk', 2), 'q': C('sunk', 1)})
    for i in range(4):                                                        # buttons
        c.map(37 + i % 2 * 4, 8 + i // 2 * 4, ['ab', 'bc'], {'a': C('gilt', 4), 'b': C('gilt', 3), 'c': C('gilt', 1)})
    put(36, 17, ['ooooooooo', 'oaabaaabo', 'obaaabaao', 'ooooooooo'], {'o': C('oldhide', 2), 'a': C('oldhide', 4), 'b': C('oldhide', 3)})   # a biscuit, for emergencies
    for x in range(8, 33, 3):                                                 # a belt
        c.rect(x, 23, x + 2, 24, C('cocoa', 3)); c.dot(x + 1, 23, C('cocoa', 1))
    c.map(32, 22, ['ggg', 'g.g', 'g.g', 'ggg'], {'g': C('gilt', 3)})
    return c, {'foot': [26, 31], 'cells': [3, 2], 'flat': True}


def desk_letter(frame):
    """A letter home, stopped at the second line. The candle was for finishing it by."""
    c, yy, xx, cx, y1 = piece(2, 1, 12)
    for x in (3, 27):
        leg(c, x, 17, y1, 3, 'minefield', 3)
    top(c, 2, 9, 31, 17, 73, 3, 'minefield', 3)
    c.rect(2, 9, 31, 9, DUST[2])
    page = ['ssssssssssss', 'srrsrrrrssss', 'ssssssssssss', 'ssrrrsrrsrrs', 'ssssssssssss', 'srrsrrssssss', 'ssssssssssss', 'qqqqqqqqqqqq']
    lay(c, lambda n: n.map(8, 8, page, {'s': C('pallor', 4), 'r': C('sunk', 0), 'q': C('pallor', 2)}), line=('minefield', 1))
    c.line(17, 13, 23, 9, C('pallor', 4)); c.line(16, 14, 18, 12, C('ink', 0))   # the pen, put down where it stopped
    c.rect(25, 15, 29, 16, C('gilt', 1)); c.rect(25, 15, 28, 15, C('gilt', 3))
    return c, candle(c, 26, 14, 6, frame)


def nest(frame):
    """Mud, straw, and the feathers of two arrows."""
    c = Cel(22, 34)
    for i, x in enumerate((4, 9, 14)):
        up = (0, 1, 0, 0, 0, 0)[(frame + i * 2) % 6]
        beak = (['.y.y.', '.yry.'] if up else ['.....', '.yy..'])
        lay(c, lambda n: n.map(x, 6 - up, beak + ['dddd.', 'ddddd', 'mddd.', 'mmmd.'], {'y': C('amber', 3), 'r': C('red', 2), 'd': C('blue', 1), 'm': C('rust', 2)}), line=('ink', 0))
    yy, xx = grid_of(c)
    cupped = ellipse(c.h, c.w, 10.5, 11, 9, 7) & (yy >= 11)
    n_ = noise(c.h, c.w, 4, 81)
    lay(c, lambda n: (n.fill(cupped, 'soil', 3), n.fill(cupped & (n_ > .55), 'soil', 2), n.fill(cupped & (n_ < .3), 'soil', 4), n.fill(cupped & (xx > 14), 'soil', 1)), line=('ink', 0))
    c.rect(2, 11, 19, 11, C('thatch', 4))
    c.line(17, 11, 20, 6, C('moult', 4)); c.line(18, 11, 20, 8, C('sunk', 3)); c.line(3, 11, 1, 8, C('pallor', 4))
    return c


def board_orders():
    """Inspection: tomorrow. The word has been gone over so often that it is cut into the slate."""
    c = Cel(34, 34)
    c.rect(4, 4, 29, 21, C('minefield', 3)); c.rect(4, 4, 29, 4, DUST[2]); c.rect(4, 21, 29, 21, C('minefield', 1)); c.rect(6, 6, 27, 19, C('tar', 1)); c.rect(6, 6, 27, 6, C('tar', 0))
    yy, xx = grid_of(c)
    c.fill((yy > 11) & (yy < 18) & (xx > 7) & (xx < 26) & (noise(c.h, c.w, 6, 85) > .4), 'tar', 2)
    for x, y, n in ((9, 8, 6), (17, 8, 4), (9, 10, 3), (14, 10, 8)):
        c.rect(x, y, x + n - 1, y, C('keep', 4))
    for x, y, n in ((9, 13, 5), (16, 13, 8), (9, 16, 9)):
        c.rect(x, y, x + n - 1, y, C('pallor', 4)); c.rect(x + 1, y + 1, x + n - 2, y + 1, C('pallor', 4))
    c.rect(24, 20, 26, 21, C('pallor', 4))
    return hang(c, 2)


def bench_wax():
    """A tin of black, two brushes, and a rag ironed for the purpose."""
    c, yy, xx, cx, y1 = piece(2, 1, 4)
    for x in (4, 26):
        leg(c, x, 13, y1, 3, 'minefield', 3)
    top(c, 2, 7, 31, 12, 91, 3, 'minefield', 3)
    lay(c, lambda n: n.map(5, 4, ['.kkkk.', 'k0000k', 'dkkkkb', 'dccccb', '.cccb.'], {'k': C('tar', 3), '0': C('ink', 0), 'd': C('madder', 3), 'c': C('madder', 2), 'b': C('madder', 1)}), line=('ink', 0))
    for x in (13, 21):
        lay(c, lambda n: n.map(x, 6, ['4433332', '3332222', '1010101'], {'4': C('oak', 4), '3': C('oak', 3), '2': C('oak', 2), '1': C('tar', 1), '0': C('tar', 2)}), line=('ink', 0))
    return stand(c, 2, 1)


def east():
    desks, chicks = [desk_letter(i) for i in range(4)], stand([nest(i) for i in range(6)], 1, 0, hung=True)
    return {'watch_east': round_room('watch_east', 17, 13, (107, 78), 2.5, east_wall, east_floor, 'keep', [(8, 4), (5, 5), (11, 5)]),
            'desk_letter': stand([c for c, _ in desks], 2, 1, flame=desks[0][1], burns='fire'), 'nest': (chicks[0], {**chicks[1], 'fps': 3}),
            'bunk_square': bunk_square(), 'bunk_dog': bunk_square(True), 'boots_pair': boots(), 'boot_one': boots(False), 'old_broom': asleep(broom_corner(), 12),
            **{f.__name__: f() for f in (slit, bell_rope, kit_laid, board_orders, bench_wax)}}


LOOKS = {
    'sergeant': (sergeant_wall, sergeant_floor, 'stone'),
    'cook': (cook_wall, cook_floor, 'keep'),
    'watch_west': (west_wall, west_floor, 'keep'),
}
SHELLS = {  # look, the room's cells, its fires (px from the inner wall's left end), the cells feet go to, the door's column
    'sergeant': ('sergeant', 20, 12, [120], [(9, 4), (5, 4), (14, 5), (14, 8)]),
    'cook': ('cook', 22, 13, [128], [(8.4, 4)]),
    'watch_west': ('watch_west', 20, 11, [], [(8, 6), (12, 5)]),
}


def everything():
    rooms.LOOKS.update(LOOKS)
    rooms.SHELLS.update(SHELLS)
    return {**{name: rooms.shell(name) for name in SHELLS}, **sergeant(), **cook(), **west(), **east()}


if __name__ == '__main__':
    pack('indoors_greyhold', everything())
