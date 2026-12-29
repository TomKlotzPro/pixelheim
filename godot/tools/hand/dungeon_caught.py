"""What the rock round the rooms holds: things nobody has dug out, half seen past the walls. One great thing a look, and a few small.
Each is drawn in the rock's own tones (dungeon_deep.py), bedded in it: its light above, its own dark round it."""
from kit import *

FOOT = {'foot': [1, 1]}


def spline(*pts, n=60):
    """A smooth line through `pts`, as n points."""
    p = np.array([pts[0], *pts, pts[-1]], float)
    out = []
    for i in range(len(pts) - 1):
        a, b, c, d = p[i:i + 4]
        t = np.linspace(0, 1, max(2, n // (len(pts) - 1)), endpoint=False)[:, None]
        out.append(.5 * ((2 * b) + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t ** 2 + (3 * b - a - 3 * c + d) * t ** 3))
    return np.vstack(out + [p[-1:]])


def stroke(c, pts, code, wide=1):
    """A line of the brush, `wide` px (a number, or its two ends' widths)."""
    w = np.linspace(*(wide if isinstance(wide, tuple) else (wide, wide)), len(pts))
    for (x, y), r in zip(pts, w):
        r = max(1, int(round(r)))
        c.rect(int(round(x - (r - 1) / 2)), int(round(y - (r - 1) / 2)), int(round(x - (r - 1) / 2)) + r - 1, int(round(y - (r - 1) / 2)) + r - 1, code)


def bedded(c, ramp, wide=1):
    """The dark it lies in, all round it, a little deeper below."""
    m = c.a.copy()
    for _ in range(wide):
        m = grow(m)
    m |= move(m, 0, 1)
    m[[0, -1]] = False; m[:, [0, -1]] = False
    c.c = np.where(m & ~c.a, C(ramp, 0), c.c)
    return c


def lit(c, ramp, by=1):
    """The light on every upper edge."""
    top = c.a & ~move(c.a, 0, 1)
    c.c = np.where(top & (c.c // 8 == RAMP[ramp]), shift(c.c, by), c.c)
    return c


def spine(c, line, ramp, tone, sizes, step, comb=0):
    """Vertebrae along `line`: (high at one end, high at the other); `comb`: how long their spurs are."""
    at = np.r_[0, np.cumsum(np.hypot(*np.diff(line, axis=0).T))]
    n = int(at[-1] / step)
    for i in range(n):
        x, y = np.interp(i * step, at, line[:, 0]), np.interp(i * step, at, line[:, 1])
        h = sizes[0] + (sizes[1] - sizes[0]) * i / n
        w = max(1, int(round(step - 1.4)))
        c.rect(int(round(x)), int(round(y - h / 2)), int(round(x)) + w - 1, int(round(y + h / 2)) - (h >= 1.5), C(ramp, tone))
        up = int(round(comb * np.sin(np.pi * min(1, .25 + i / n))))
        for j in range(up):
            c.dot(round(x) + w // 2 + (j > 1), round(y - h / 2) - 1 - j, C(ramp, tone - 1))


# ---- the great ones

def whale():
    """It died on the bottom, and the reef grew over it."""
    c, R = Cel(112, 38), 'abyss'
    line = spline((33, 13), (52, 10), (74, 13), (94, 20), (106, 19))
    for i in range(12):  # its ribs, the far ones first
        x, y = line[int(3 + i * 2.6)]
        long = 17 * np.sin(np.pi * (.22 + i / 15)) + 2
        t = np.linspace(0, 1, 26)
        near = np.c_[x + 7.5 * t ** 1.6 - 4.2 * np.sin(np.pi * t), y + 2 + long * t]
        stroke(c, near + [2, 0], C(R, 2)); stroke(c, near, C(R, 4))
    spine(c, line, R, 4, (4.4, 1.6), 4, 4)
    for dy in (-1, 1):  # its flukes' last bones
        stroke(c, spline((104, 19), (107, 19 + dy * 2), (109, 19 + dy * 5), n=9), C(R, 3))
    # the skull: a long low arch, and the bow of its jaw
    c.fill(poly(c.h, c.w, [(3, 23), (8, 17), (16, 12), (25, 9), (32, 9), (34, 13), (31, 17), (24, 17), (14, 20), (7, 24)]), R, 3)
    stroke(c, spline((4, 23), (12, 17), (22, 13), (30, 12)), C(R, 2)); c.rect(27, 14, 29, 15, C(R, 0)); c.dot(28, 13, C(R, 0))
    stroke(c, spline((3, 26), (12, 30), (24, 28), (33, 18)), C(R, 3), (1, 2))
    for i, long in enumerate((9, 11, 10, 7)):  # the hand it swam with
        for j in range(long // 3):
            c.rect(43 + i * 3 + j * 2, 30 + j * 2 - i // 2, 44 + i * 3 + j * 2, 30 + j * 2 - i // 2, C(R, 3))
    stroke(c, [(40, 25), (41, 26), (42, 27), (43, 28)], C(R, 3), 2)
    lit(c, R)
    return bedded(c, R)


def wyrm():
    """Older than the mountain round it. The miners went the other way."""
    c, R = Cel(112, 44), 'lode'
    line = spline((22, 13), (31, 22), (46, 27), (64, 22), (80, 14), (96, 16), (102, 27), (92, 36), (74, 37), (62, 34))
    near = line[:36]
    for i in range(11):
        x, y = line[int(11 + i * 2.1)]
        long = 13 * np.sin(np.pi * (.25 + i / 15)) + 1
        t = np.linspace(0, 1, 20)
        rib = np.c_[x + 5 * t ** 1.5 - 3.4 * np.sin(np.pi * t), y + 2 + long * t]
        stroke(c, rib + [2, -1], C(R, 2)); stroke(c, rib, C(R, 4))
    spine(c, line, R, 4, (3.6, 1.2), 3.6, 3)
    for pts in (((42, 24), (50, 12), (66, 4)), ((66, 4), (78, 3), (90, 6)), ((66, 4), (76, 7), (84, 11)), ((66, 4), (71, 9), (74, 13))):  # the hand that was a wing
        stroke(c, spline(*pts, n=40), C(R, 3 if pts[0][0] == 66 else 4), (2, 1))
    # the skull: long, low, its horns laid back
    c.fill(poly(c.h, c.w, [(2, 15), (6, 11), (12, 9), (18, 7), (23, 9), (24, 13), (20, 16), (12, 16), (5, 17)]), R, 4)
    c.fill(poly(c.h, c.w, [(5, 20), (12, 19), (19, 18), (22, 16), (22, 18), (15, 21), (7, 22)]), R, 3)
    stroke(c, spline((20, 8), (26, 4), (33, 5), n=16), C(R, 5), (2, 1)); stroke(c, spline((21, 10), (28, 9), (34, 12), n=16), C(R, 3), (2, 1))
    c.rect(15, 10, 17, 11, C(R, 0)); c.dot(16, 12, C(R, 0)); c.dot(6, 13, C(R, 1)); c.dot(5, 14, C(R, 1))
    for x in (5, 7, 10, 13):
        c.dot(x, 17 if x < 11 else 17, C(R, 5)); c.dot(x + 1, 18, C(R, 1))
    lit(c, R)
    return bedded(c, R)


def ship():
    """She came up the coast in the last warm autumn there was. The ice shut round her, and has carried her here since."""
    c, R = Cel(84, 58), 'sunk'
    deck = spline((9, 31), (24, 37), (44, 38), (62, 32), (74, 20), n=80)
    keel = spline((13, 43), (26, 50), (44, 51), (60, 45), (70, 33), (74, 20), n=80)
    c.fill(poly(c.h, c.w, [tuple(p) for p in deck] + [tuple(p) for p in keel[::-1]]), R, 1)
    for k in (.2, .42, .64, .84):  # her strakes
        stroke(c, deck * (1 - k) + keel * k, C(R, 0 if k > .3 else 2))
    hole = poly(c.h, c.w, [(30, 40), (37, 39), (41, 43), (38, 48), (31, 47), (28, 43)])  # where it came in
    c.fill(hole, R, 0)
    for x in (31, 34, 37):
        stroke(c, spline((x, 40), (x - 1, 44), (x + 1, 47), n=9), C(R, 2))
    stroke(c, deck, C(R, 3), 2); stroke(c, deck - [0, 1], C(R, 4))
    stroke(c, spline((74, 20), (77, 14), (75, 8), (71, 7), n=26), C(R, 3), (3, 1)); stroke(c, spline((9, 31), (6, 26), (7, 21), n=12), C(R, 3), (3, 1))
    stroke(c, spline((40, 38), (37, 20), (35, 4), n=60), C(R, 3), (3, 2)); c.dot(34, 3, C(R, 4)); c.dot(36, 2, C(R, 3))  # the mast, and where it went
    c.fill(poly(c.h, c.w, [(20, 10), (36, 14), (53, 21), (50, 29), (46, 25), (42, 31), (37, 24), (31, 28), (27, 18), (22, 20)]), R, 2)  # what is left of the sail
    for a, b in (((25, 12), (26, 17)), ((33, 14), (34, 24)), ((41, 17), (42, 28)), ((48, 20), (48, 26))):
        c.line(*a, *b, C(R, 1))
    stroke(c, spline((17, 8), (36, 13), (56, 22), n=60), C(R, 4), 2)
    for a, b in (((35, 5), (12, 30)), ((36, 5), (66, 29))):  # two stays still hold
        for i in range(0, 40):
            if i % 13 != 9:
                c.dot(a[0] + (b[0] - a[0]) * i / 40, a[1] + (b[1] - a[1]) * i / 40, C(R, 2))
    m = grow(c.a) & ~c.a
    m[[0, -1]] = False; m[:, [0, -1]] = False
    c.fill(m, 'floe', 3)  # the ice drew back from her a little, and is clear there
    return c


def grave():
    """One of the first garrison, in the box of slabs they made for the ones they liked."""
    c, R = Cel(66, 26), 'mould'
    c.fill(poly(c.h, c.w, [(4, 6), (61, 5), (62, 22), (4, 22)]), R, 0)
    for x0, x1, y, t in ((3, 21, 2, 3), (20, 43, 1, 4), (42, 63, 2, 3)):  # the lid
        c.fill(poly(c.h, c.w, [(x0, y + 1), (x0 + 2, y), (x1 - 1, y), (x1, y + 2), (x1 - 1, y + 4), (x0 + 1, y + 4)]), R, t)
        c.line(x0 + 1, y + 4, x1 - 1, y + 4, C(R, t - 1)); c.line(x0 + 2, y, x1 - 3, y, C(R, t + 1))
    for x0, x1 in ((2, 6), (60, 64)):
        c.fill(poly(c.h, c.w, [(x0, 6), (x1 - 1, 6), (x1 - 1, 22), (x0, 22)]), R, 3); c.line(x0, 6, x0, 21, C(R, 4)); c.line(x1 - 1, 7, x1 - 1, 22, C(R, 2))
    for x0, x1 in ((3, 18), (19, 40), (41, 62)):
        c.rect(x0, 22, x1, 24, C(R, 2)); c.rect(x0, 22, x1 - 1, 22, C(R, 3))
    B = 'coral'  # and there they lie
    c.map(8, 14, ['..bkcb', '.bbbkc', 'abbbbb', 'abbbbc', '.bbbcc'], {'a': C(B, 3), 'b': C(B, 2), 'c': C(B, 1), 'k': C(R, 0)})
    c.rect(15, 18, 45, 18, C(B, 1))
    for i in range(8):
        x = 18 + i * 2
        c.line(x, 14 + (i > 5), x, 18, C(B, 2 if i % 2 else 1)); c.dot(x, 13 + (i > 5) + (i == 0), C(B, 2))
    c.map(35, 14, ['.bb.', 'bccb', 'bccb', '.bb.'], {'b': C(B, 2), 'c': C(B, 1)})
    for y in (15, 19):
        c.line(39, y + (y < 18), 46, y, C(B, 2)); c.rect(46, y - 1, 47, y, C(B, 2)); c.line(48, y, 55, y + (y > 18), C(B, 1)); c.rect(56, y - 1, 57, y + 1, C(B, 1))
    c.line(17, 20, 33, 20, C('keep', 3)); c.line(17, 21, 31, 21, C('keep', 1)); c.rect(33, 18, 33, 21, C('oldgold', 2)); c.line(34, 20, 37, 20, C('oldgold', 1)); c.dot(38, 20, C('oldgold', 3))  # with what they were good with
    return framed(c)


def king():
    """One they walled up before the hall was done. He is not on any of the lists."""
    c, R, G = Cel(72, 34), 'marble', 'oldgold'
    c.fill(poly(c.h, c.w, [(2, 5), (6, 2), (64, 2), (69, 6), (69, 31), (2, 31)]), 'ink', 0)
    c.line(6, 2, 64, 2, C(R, 1)); c.line(2, 31, 69, 31, C(R, 3)); c.line(69, 7, 69, 31, C(R, 2))
    c.rect(6, 27, 66, 30, C(R, 2)); c.rect(6, 27, 65, 27, C(R, 4)); c.rect(8, 17, 64, 26, C(R, 2)); c.rect(7, 15, 65, 16, C(R, 3)); c.rect(7, 15, 64, 15, C(R, 4))  # his chest
    for i, x in enumerate(range(10, 62, 9)):
        c.rect(x, 18, x + 6, 25, C(R, 1)); c.rect(x, 25, x + 6, 25, C(R, 3)); c.rect(x + 6, 18, x + 6, 25, C(R, 3))
        c.map(x + 2, 19, (['.g.', 'ggg', '.g.', '.g.', 'g.g'], ['ggg', 'g.g', 'ggg', '.g.', '.g.'])[i % 2], {'g': C(R, 3)} if i != 3 else {'g': C(G, 2)})
    # and himself, in stone, on the lid: hands on the hilt
    c.fill(poly(c.h, c.w, [(17, 11), (24, 9), (34, 9), (48, 11), (58, 11), (59, 14), (16, 14)]), R, 3)
    stroke(c, spline((17, 11), (25, 8), (34, 9), (47, 11), (57, 11), n=60), C(R, 5))
    c.fill(poly(c.h, c.w, [(56, 8), (59, 7), (61, 14), (56, 14)]), R, 3); c.line(57, 8, 59, 7, C(R, 5))
    for x in (38, 43, 48, 53):
        c.line(x, 12, x + 2, 14, C(R, 2))
    c.rect(8, 12, 18, 14, C(R, 2)); c.rect(9, 12, 16, 12, C(R, 4))
    c.map(9, 6, ['.....pp..', '..qqqqqp.', '.qrqqqqqs', 'gggrqqqss', '.g.rqqqs.', 'ggg.qqss.'], {'p': C(R, 5), 'q': C(R, 4), 'r': C(R, 2), 's': C(R, 3), 'g': C(G, 3)})
    c.rect(27, 7, 29, 9, C(R, 5)); c.line(24, 8, 46, 9, C(G, 2)); c.line(24, 6, 24, 9, C(G, 3))
    return framed(c)


# ---- the small ones

def ammonite():
    c, R = Cel(22, 21), 'abyss'
    pts = [(11 + (9 - i * .062) * np.cos(i * .115 - .5) * (1 - i / 170), 10 + (8.4 - i * .06) * np.sin(i * .115 - .5) * (1 - i / 170)) for i in range(150)]
    y, x = np.mgrid[0:c.h, 0:c.w]
    c.fill(ellipse(c.h, c.w, 10.6, 10.2, 8.6, 8), R, 3)
    stroke(c, pts, C(R, 1))
    a = np.arctan2(y - 10.2, x - 10.6)
    c.fill(c.a & (np.mod(a * 11 / np.pi + np.hypot(x - 10.6, y - 10.2) * .14, 1) < .3) & (c.c == C(R, 3)) & (np.hypot(x - 10.6, y - 10.2) > 3), R, 2)
    lit(c, R)
    return bedded(c, R)


def anchor():
    c, R = Cel(24, 29), 'abyss'
    stroke(c, spline((15, 6), (12, 14), (9, 23), n=30), C(R, 3), 2)
    stroke(c, spline((2, 16), (4, 22), (9, 25), (15, 24), (20, 20), n=40), C(R, 3), 2)
    c.fill(poly(c.h, c.w, [(1, 17), (4, 13), (6, 18)]), R, 3); c.fill(poly(c.h, c.w, [(18, 21), (22, 17), (22, 22)]), R, 3)
    stroke(c, [(9 + i, 8 + i * .35) for i in range(11)], C(R, 4), 1); c.dot(9, 7, C(R, 4)); c.dot(20, 12, C(R, 4))
    for x, y in ((15, 3), (16, 2), (17, 2), (18, 3), (18, 4), (17, 5), (16, 5), (15, 4)):
        c.dot(x, y, C(R, 3))
    c.dot(5, 20, C('rust', 1)); c.dot(6, 21, C('rust', 2)); c.dot(11, 17, C('rust', 1))
    lit(c, R)
    return bedded(c, R)


def fish():
    """One it caught swimming."""
    c, R = Cel(30, 16), 'abyss'
    line = spline((8, 8), (15, 7), (23, 8), n=24)
    for i, h in enumerate((4, 5, 5, 4, 4, 3, 2, 2)):
        x = 9 + i * 2
        c.line(x, 8 - h, x + 1, 7, C(R, 3)); c.line(x + 1, 9, x, 8 + h, C(R, 3))
    stroke(c, line, C(R, 4))
    c.map(2, 5, ['..bbb.', '.bkbbb', 'bbbbbb', '..bbbb', '.bbbb.', '...b..'], {'b': C(R, 4), 'k': C(R, 0)})
    c.map(23, 4, ['...b.', '..bb.', '.bb..', 'bb...', 'bb...', '.bb..', '..bb.', '...b.'], {'b': C(R, 3)})
    lit(c, R)
    return bedded(c, R)


def jar():
    """Oil, or wine; the sea had it."""
    c, R = Cel(22, 28), 'abyss'
    c.fill(poly(c.h, c.w, [(8, 9), (13, 9), (16, 12), (15, 17), (12, 23), (10, 26), (8, 23), (5, 17), (5, 12)]), R, 3)
    c.fill(c.a & poly(c.h, c.w, [(13, 9), (16, 12), (15, 17), (10, 26), (12, 17)]), R, 2)
    c.rect(9, 4, 12, 9, C(R, 3)); c.rect(12, 5, 12, 9, C(R, 2)); c.rect(8, 3, 13, 4, C(R, 4)); c.rect(13, 4, 13, 4, C(R, 2))
    stroke(c, spline((8, 6), (4, 6), (3, 10), (5, 13), n=20), C(R, 4)); stroke(c, spline((13, 6), (17, 6), (18, 10), (16, 13), n=20), C(R, 2))
    for y in (13, 16):  # the potter's two lines
        c.line(6, y, 15, y, C(R, 1)); c.dot(6, y, C(R, 2))
    c.line(7, 11, 7, 12, C(R, 5)); c.line(8, 18, 9, 22, C(R, 4))
    c.fill(poly(c.h, c.w, [(9, 27), (11, 27), (10, 24)]), R, 1)
    return bedded(c, R)


def urn():
    c, R = Cel(20, 22), 'mould'
    c.fill(ellipse(c.h, c.w, 9, 12, 6.6, 6), R, 4); c.fill(c.a & ellipse(c.h, c.w, 13, 13.6, 5, 6), R, 3); c.rect(6, 4, 12, 6, C(R, 3)); c.rect(5, 3, 13, 4, C(R, 4)); c.rect(6, 18, 12, 19, C(R, 2))
    for i in range(6):
        c.line(3 + i * 2, 10 + (i % 2) * 2, 5 + i * 2, 12 - (i % 2) * 2, C(R, 2))
    c.line(4, 9, 14, 9, C(R, 2)); c.line(12, 4, 10, 8, C(R, 0)); c.line(10, 8, 12, 10, C(R, 0)); c.line(5, 8, 4, 12, C(R, 5))
    return bedded(c, R)


def bones():
    """Nobody made these a box."""
    c, B = Cel(32, 17), 'coral'
    c.map(3, 5, ['..aaaa...', '.abbbbbb.', 'abbbbbkkb', 'bbbbbbkcb', 'bbbbkbbb.', '.cbbbcbcc', '..ccc.c..'], {'a': C(B, 3), 'b': C(B, 2), 'c': C(B, 1), 'k': C('mould', 0)})
    for a, b, t in (((12, 12), (27, 7), 2), ((13, 7), (28, 12), 1), ((11, 14), (22, 14), 1)):
        c.line(*a, *b, C(B, t))
        for x, y in (a, b):
            c.rect(x - 1, y - 1, x, y, C(B, t)); c.dot(x, y - 1, C(B, t + 1))
    return bedded(c, 'mould')


def blade():
    """A sword nobody came back for: the edge is gone, the guard is not."""
    c = Cel(42, 17)
    c.fill(poly(c.h, c.w, [(3, 13), (6, 11), (28, 5), (29, 8), (8, 14)]), 'iron', 1)
    stroke(c, [(5 + i, 12 - i * .27) for i in range(24)], C('iron', 3)); stroke(c, [(9 + i, 12.4 - i * .27) for i in range(15)], C('iron', 0))
    c.fill(poly(c.h, c.w, [(13, 13), (16, 11), (17, 13)]), 'mould', 0)
    stroke(c, spline((27, 2), (29, 6), (30, 11), n=24), C('oldgold', 1), 2); c.line(27, 2, 29, 7, C('oldgold', 3))
    stroke(c, spline((31, 5), (34, 4), (37, 4), n=14), C('hide', 1), 2); c.line(31, 4, 36, 3, C('hide', 2))
    c.rect(37, 2, 39, 5, C('oldgold', 2)); c.rect(37, 2, 38, 2, C('oldgold', 3))
    for x, y in ((11, 11), (19, 9), (24, 8)):
        c.dot(x, y, C('rust', 2)); c.dot(x + 1, y, C('rust', 1))
    return bedded(framed(c), 'mould')


def geode():
    """What one hopes for at every blow."""
    c, R = Cel(38, 26), 'lode'
    c.fill(poly(c.h, c.w, [(2, 18), (5, 11), (9, 9), (12, 4), (20, 3), (24, 6), (31, 7), (35, 13), (34, 20), (26, 23), (9, 23)]), R, 3)
    c.fill(poly(c.h, c.w, [(5, 18), (7, 12), (11, 10), (14, 6), (20, 5), (23, 8), (30, 9), (33, 14), (31, 19), (25, 21), (10, 21)]), 'ink', 0)
    for x, tall, lean, wide in ((9, 5, -1, 2), (13, 9, -1, 3), (18, 12, 0, 4), (24, 8, 1, 3), (28, 5, 1, 2)):  # the tallest in the middle
        for i in range(tall):
            half = wide / 2 * min(1, (tall - i) / 2.4)
            mid = x + lean * i * .3
            for j in range(int(round(mid - half)), int(round(mid + half)) + 1):
                c.dot(j, 21 - i, C('blue', 3 if j < mid - half * .3 else (2 if j < mid + half * .5 else 1)))
        c.dot(x + lean * (tall - 1) * .3, 22 - tall, C('blue', 4)); c.glow[22 - tall, int(x + lean * (tall - 1) * .3)] = C('blue', 4)
    lit(c, R)
    return bedded(c, R)


def fern():
    c, R = Cel(32, 20), 'lode'
    stem = spline((3, 16), (12, 11), (22, 8), (28, 4), n=40)
    for i in range(3, 38, 3):
        x, y = stem[i]
        long = 6.4 * np.sin(np.pi * (.18 + i / 46))
        for s in (-1, 1):
            stroke(c, [(x + j * (.34 if s < 0 else .8), y + s * j * (.94 if s < 0 else .72)) for j in np.arange(0, long, .7)], C(R, 3))
    stroke(c, stem, C(R, 5))
    return bedded(c, R)


def pick():
    """Whoever left it did not come back for it."""
    c = Cel(26, 24)
    stroke(c, spline((6, 21), (13, 12), (18, 6), n=30), C('drift', 1), 2); stroke(c, spline((5, 20), (12, 11), (17, 5), n=30), C('drift', 2))
    stroke(c, spline((6, 5), (12, 3), (19, 5), (23, 12), n=40), C('iron', 1), 3); stroke(c, spline((6, 4), (12, 2), (19, 4), (23, 10), n=40), C('iron', 3))
    for x, y in ((9, 5), (15, 5), (21, 9)):
        c.dot(x, y, C('rust', 2)); c.dot(x + 1, y, C('rust', 1))
    return bedded(framed(c), 'lode')


def shoal():
    """They had turned to go."""
    c = Cel(40, 24)
    one = ['....aa...', '..aabbb.c', '.abbbbbcc', 'akbbbbbc.', '.dbbbddcc', '...dd...c']
    for x, y, flip, t in ((3, 5, False, 1), (18, 2, False, 0), (12, 14, False, 1), (28, 12, False, 0)):
        c.map(x, y, one, {'a': C('hoar', t + 1), 'b': C('hoar', t), 'c': C('hoar', t), 'd': C('hoar', max(0, t - 1)), 'k': C('floe', 0)}, flip)
    m = grow(c.a) & ~c.a
    m[[0, -1]] = False; m[:, [0, -1]] = False
    c.fill(m, 'floe', 1)
    return c


def bubbles():
    """Something breathed out, down there, for one whole winter."""
    c, R = Cel(22, 40), 'floe'
    g = rng(12)
    for i, y in enumerate(range(36, 3, -4)):
        w = 8 - i * .8 + g.uniform(-.6, .6)
        x = 10 + 1.6 * np.sin(i * .9)
        c.fill(ellipse(c.h, c.w, x, y, w, 1.7), R, 2); c.fill(ellipse(c.h, c.w, x - .8, y - .5, w * .72, .8), R, 4 if i % 3 else 3)
        c.fill(ellipse(c.h, c.w, x + 1, y + 1.6, w * .8, .6) & ~c.a, R, 0)
    return framed(c)


def tusk():
    """The mammoths come this way to die. Here is one that did, before there was anyone to say so."""
    c = Cel(42, 46)
    for pts, t, wide in ((((37, 34), (24, 33), (15, 25), (15, 14), (22, 5)), 0, (5, 1)), (((33, 41), (18, 39), (8, 29), (6, 16), (12, 4)), 1, (7, 1))):
        line = spline(*pts, n=110)
        stroke(c, line, C('ivory', t), wide); stroke(c, line - [1, 1], C('ivory', t + 1), (wide[0] - 3, 1))
        for i in (4, 9, 15):  # where it grew out of the bone
            x, y = line[i]
            c.line(x, y - wide[0] // 2 + 1, x + 1, y + wide[0] // 2, C('ivory', 0))
    m = grow(c.a) & ~c.a
    m[[0, -1]] = False; m[:, [0, -1]] = False
    c.fill(m, 'floe', 1)
    return framed(c)


def goose():
    """It stayed a day too long."""
    c = Cel(34, 26)
    far = [(15, 13), (17, 8), (22, 3), (25, 2), (24, 6), (21, 11), (20, 14)]  # the wing beyond it, up
    c.fill(poly(c.h, c.w, far), 'hoar', 1)
    c.fill(poly(c.h, c.w, [(11, 13), (17, 11), (24, 12), (31, 14), (27, 16), (21, 18), (14, 17)]), 'hoar', 1)  # its body, to the tail
    stroke(c, spline((12, 14), (8, 13), (5, 10), (3, 9)), C('hoar', 1), (4, 2))  # its neck, held out before it
    c.rect(3, 7, 5, 7, C('hoar', 2)); c.rect(2, 8, 5, 9, C('hoar', 2)); c.rect(0, 9, 1, 9, C('hoar', 1)); c.dot(1, 8, C('hoar', 1)); c.dot(3, 8, C('hoar', 1))  # its head and beak
    c.fill(poly(c.h, c.w, [(14, 14), (21, 13), (24, 17), (23, 23), (20, 24), (17, 20)]), 'hoar', 2)  # the near wing, down
    for x0, y0, x1, y1 in ((17, 16, 21, 23), (19, 15, 23, 21)):
        c.line(x0, y0, x1, y1, C('hoar', 1))
    c.line(12, 12, 20, 11, C('hoar', 2))
    m = grow(c.a) & ~c.a
    m[[0, -1]] = False; m[:, [0, -1]] = False
    c.fill(m, 'floe', 1)
    return c


def hoard():
    """A purse gone, and the years took the purse."""
    c, R, G = Cel(30, 19), 'marble', 'oldgold'
    c.fill(poly(c.h, c.w, [(3, 13), (6, 6), (14, 3), (23, 5), (27, 11), (25, 16), (6, 16)]), 'ink', 0)
    g = rng(3)
    for i in range(24):
        a = g.uniform(-1, 1)
        x, y = 15 + a * 9.5, 15 - (1 - abs(a) ** 1.5) * 6 * g.random()
        t = int(g.choice([2, 2, 3, 3, 4]))
        c.rect(int(x) - 1, int(y), int(x) + 1, int(y), C(G, t)); c.rect(int(x) - 1, int(y) + 1, int(x) + 1, int(y) + 1, C(G, 1))
    c.dot(12, 9, C(G, 5)); c.glow[9, 12] = C(G, 5); c.dot(19, 12, C(G, 5)); c.glow[12, 19] = C(G, 5)
    c.line(6, 17, 25, 17, C(R, 3))
    return framed(c)


def crown():
    """This one is not on the lists either."""
    c, G = Cel(22, 18), 'oldgold'
    c.map(3, 4, ['c......d.....c', 'gg....cg....cd', 'gcg..cggd..cgd', 'gggg.gggd.gggd', '.gcggggggggdd.', '.gggggggggddd.', '.crccrccrccrd.', '.hhhhhhhhhhhh.', '..h.hhhhhh.h..'], {'c': C(G, 4), 'g': C(G, 3), 'd': C(G, 2), 'h': C(G, 1), 'r': C('wine', 2)})
    for x, y in ((3, 3), (10, 3), (16, 3)):
        c.dot(x, y, C(G, 5))
    return bedded(c, 'marble')


def mallet():
    """A mason's. It is still where the mason wanted it for a moment."""
    c = Cel(28, 18)
    c.fill(poly(c.h, c.w, [(3, 5), (10, 3), (12, 10), (5, 12)]), 'drift', 2); c.line(3, 5, 10, 3, C('drift', 4)); c.line(5, 12, 12, 10, C('drift', 0)); c.line(6, 5, 8, 11, C('drift', 1))
    stroke(c, [(11 + i, 7 + i * -.1) for i in range(12)], C('drift', 3), 1); stroke(c, [(12 + i, 8 + i * -.1) for i in range(11)], C('drift', 1), 1)
    stroke(c, [(10 + i, 14 - i * .12) for i in range(14)], C('iron', 3), 1); stroke(c, [(10 + i, 15 - i * .12) for i in range(13)], C('iron', 1), 1); c.rect(23, 11, 25, 13, C('iron', 2))
    return bedded(framed(c), 'marble')


def framed(cel):
    """One empty pixel all round."""
    for a in (cel.c, cel.glow):
        a[[0, -1]] = -1; a[:, [0, -1]] = -1
    return cel


# the great thing first
CAUGHT = {'sea': (whale, ammonite, anchor, fish, jar), 'crypt': (grave, urn, bones, blade), 'mine': (wyrm, geode, fern, pick), 'ice': (ship, shoal, bubbles, tusk, goose), 'vault': (king, hoard, crown, mallet)}


def caught(look):
    return {'caught' + ('_%d' % i if i else ''): (framed(paint()), FOOT) for i, paint in enumerate(CAUGHT[look])}


if __name__ == '__main__':  # python dungeon_caught.py OUT.png [SCALE]: each look's, on its own rock
    import sys
    from dungeon_deep import DEEP
    k = int(sys.argv[2]) if len(sys.argv) > 2 else 4
    out = Image.new('RGB', (256 * k, len(CAUGHT) * 66 * k))
    for i, (look, paints) in enumerate(CAUGHT.items()):
        strip = Image.new('RGBA', (256, 64), '#000')
        strip.paste(DEEP[look]().picture().convert('RGB').crop((190, 60, 446, 124)))
        x = 2
        for paint in paints:
            im = framed(paint()).image()
            strip.alpha_composite(im, (x, (64 - im.height) // 2)); x += im.width + 5
        out.paste(big(strip.convert('RGB'), k), (0, i * 66 * k))
    out.save(sys.argv[1])
