"""What stands in the rooms: hearths, beds, counters, shelves, tables, a forge, a still, a telescope. Old oak, iron, copper, wool.

python -B furniture.py [folder]: draws them all again from nothing: furniture.png, furniture_lit.png, furniture.json."""
import sys
from things_shapes import *
from masonry import rubble
from rooms import strokes, nudge
from named import GIVEN

# ---- letters for what is placed by hand, one a tone, from dark to light; * + - ~ shine
K = key(timber='012345', cocoa='ABCDE', blackiron='abcde', ash='.fghij', ivory='pqrst', wine='FGHIJ', tar='uvwxyz', moss='KLMNO', rust='UVWXYZ', gilt='6789=')
FIRE = {ch: (C('flame', t), C('flame', t)) for ch, t in zip('~-+*', (1, 2, 3, 4))}
K.update(FIRE)
STEEL = {**K, **key(tar='.fghij')}
IRON, OAK = 'blackiron', 'cocoa'


def piece(w, d, up, wide=0):
    """A clear canvas for what stands on w x d cells and rises `up` px over them (`wide`: px it leans out each side).
    Returns it, its grids, its middle column and the last row to paint."""
    c, yy, xx = canvas(w * 16 + 2 + 2 * wide, d * 16 + up + 2)
    return c, yy, xx, w * 8 + wide, c.h - 3


def stand(cels, w, d, **facts):
    """The outline, and an empty pixel all round it; facts that are points move with the picture."""
    out = []
    for one in cels if isinstance(cels, list) else [cels]:
        c = Cel(one.w + 4, one.h + 2)
        c.put(one, 2, 2)
        ink(c)
        out.append(c)
    points = {k: ([[x + 2, y + 2] for x, y in v] if isinstance(v[0], list) else [v[0] + 2, v[1] + 2]) if isinstance(v, list) else v for k, v in facts.items()}
    return (out if isinstance(cels, list) else out[0]), dict({'foot': [c.w // 2, c.h - 1], 'cells': [w, d]}, **points)


def hang(cels, w, **facts):
    """On the wall's face: the canvas is the wall's 32 px, `foot` the wall's own."""
    return stand(cels, w, 0, hung=True, **facts)


# ---- joinery


def worn(c, x0, x1, y, seed, gap=8):
    """An edge that hands and buckets have rubbed: its lit line, broken here and there."""
    g = rng(seed)
    x = x0 + int(g.integers(2, gap))
    while x < x1 - 2:
        n = int(g.integers(1, 4))
        for i in range(n):
            nudge(c, x + i, y, -1)
        x += n + int(g.integers(4, gap + 7))


def top(c, x0, y0, x1, y1, seed, edge=3, ramp=T, t=3, joints=()):
    """A thick board seen from a little above: its grain, the corner that catches the light at row `y1`, its edge under it."""
    c.rect(x0, y0, x1, y1, C(ramp, t))
    for y in joints:
        c.rect(x0, y, x1, y, C(ramp, t - 1))
    strokes(c, x0 + 1, y0, x1 - 1, y1 - 1, seed, 40, (6, 17), .4)
    c.rect(x0, y0, x0, y1, C(ramp, t + 1)); c.rect(x0, y1, x1, y1, C(ramp, t + 1)); worn(c, x0, x1, y1, seed)
    c.rect(x0, y1 + 1, x1, y1 + edge, C(ramp, t - 1)); strokes(c, x0 + 1, y1 + 1, x1 - 1, y1 + max(1, edge - 1), seed + 1, 30, (5, 14), .2)
    c.rect(x0, y1 + 1, x0, y1 + edge - 1, C(ramp, t)); c.rect(x1, y1 + 1, x1, y1 + edge, C(ramp, t - 2)); c.rect(x0, y1 + edge, x1, y1 + edge, C(ramp, t - 2))


def leg(c, x, y0, y1, w=3, ramp=T, t=2):
    """A squared leg: the shade of what it carries on its head, its foot scuffed."""
    for i in range(w):
        c.rect(x + i, y0, x + i, y1, C(ramp, t + (i == 0) - (i == w - 1)))
    c.rect(x, y0, x + w - 1, y0 + 1, C(ramp, max(0, t - 2))); c.rect(x + w - 1, y1 - 1, x + w - 1, y1, C(ramp, 0))


def slats(c, x0, y0, x1, y1, seed, ramp=T, t=2, wide=(5, 8)):
    """The face of a thing made of upright boards, no two of one width, close enough for one line of dark."""
    g = rng(seed)
    x = x0
    while x <= x1:
        w = int(g.integers(wide[0], wide[1] + 1)); w = x1 - x + 1 if x1 - x + 1 - w < wide[0] else w
        k = t - (g.random() < .25)
        c.rect(x, y0, x + w - 1, y1, C(ramp, k)); c.rect(x + w - 1, y0, x + w - 1, y1, C(ramp, max(0, k - 1 - (g.random() < .3))))
        if g.random() < .5:
            a = y0 + int(g.integers(0, max(1, y1 - y0 - 2))); c.rect(x, a, x, min(y1, a + int(g.integers(3, 9))), C(ramp, k + 1))
        a, b = x + 1 + int(g.integers(0, max(1, w - 2))), y0 + int(g.integers(0, max(1, y1 - y0 - 3)))
        c.rect(a, b, a, min(y1, b + int(g.integers(2, 6))), C(ramp, max(0, k - 1)))
        x += w


def panel(c, x0, y0, x1, y1, ramp=T, t=2):
    """A sunk panel: dark under its upper left edge, lit on its lower right one."""
    c.rect(x0, y0, x1, y1, C(ramp, t)); c.rect(x0, y0, x1, y0, C(ramp, max(0, t - 2))); c.rect(x0, y0, x0, y1, C(ramp, max(0, t - 2)))
    c.rect(x0 + 1, y1, x1, y1, C(ramp, t + 1)); c.rect(x1, y0 + 1, x1, y1, C(ramp, t + 1))


# ---- fire

BLAZE = [  # six frames of tongues: (middle, half width, height, lean)
    [(-5, 2.6, 7, 1), (0, 3.8, 14, -1), (5, 2.6, 9, 1)], [(-5, 2.6, 10, 0), (0, 3.8, 12, 1), (5, 2.6, 7, 2)], [(-4, 2.8, 9, -1), (1, 3.8, 13, 2), (6, 2.2, 5, 0)],
    [(-5, 2.6, 6, -1), (0, 4.0, 14, 1), (5, 2.6, 10, -1)], [(-5, 2.6, 9, 1), (-1, 3.8, 12, -1), (5, 2.6, 7, 0)], [(-6, 2.2, 5, 0), (-1, 3.8, 13, -2), (4, 2.8, 9, 1)]]


HEARTH = [  # the same, along two logs: it licks round what hangs over it
    [(-8, 2.5, 9, 1), (-4, 3.2, 9, 1), (1, 3.4, 8, 0), (5, 3.0, 9, -1), (8, 2.4, 12, -1)], [(-8, 2.5, 11, 1), (-3, 3.4, 8, 0), (1, 3.0, 9, -1), (5, 3.2, 8, 1), (8, 2.4, 10, 0)],
    [(-7, 2.7, 13, 0), (-3, 3.0, 9, -1), (1, 3.4, 8, 1), (6, 3.0, 8, 0), (9, 2.2, 8, -1)], [(-8, 2.4, 10, -1), (-4, 3.2, 8, 0), (0, 3.2, 9, 1), (4, 3.2, 8, 0), (8, 2.6, 11, 1)],
    [(-9, 2.2, 8, 1), (-5, 3.2, 9, 0), (0, 3.4, 8, -1), (4, 3.0, 9, 1), (8, 2.6, 13, 0)], [(-8, 2.6, 12, -1), (-4, 3.0, 8, 1), (0, 3.4, 9, 0), (5, 3.2, 8, -1), (9, 2.2, 9, 0)]]


def fire(c, cx, y, frame, size=1.0, tongues=BLAZE):
    """Flames standing on row `y`: four flat tones, one inside the other. It shines."""
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    for ramp, t, k in (('ember', 4, 1.0), ('flame', 1, .8), ('flame', 2, .56), ('flame', 3, .32)):
        m = np.zeros((c.h, c.w), bool)
        for x, half, high, lean in tongues[frame % len(tongues)]:
            v = (y - yy) / (high * size * (.35 + .65 * k))
            m |= (v >= 0) & (v <= 1) & (np.abs(xx - cx - x * size - lean * np.clip(v, 0, 1) ** 2 * 1.4) <= half * size * k * np.clip(1 - v, 0, 1) ** .62 + (k > .5) * .2)
        c.fill(m, ramp, t)
        c.glow = np.where(m, C(ramp, t), c.glow)


def candle(c, x, y, high=4, frame=0):
    """Tallow, two wide, its foot on row `y`, run down one side; its flame leans one way, then the other. It shines."""
    c.rect(x, y - high + 1, x, y, C('ivory', 4)); c.rect(x + 1, y - high + 1, x + 1, y, C('ivory', 2)); c.dot(x, y, C('ivory', 3))
    c.dot(x, y - high, INK)
    c.map(x, y - high - 4, [['-.', '+-', '*+', '+~'], ['.-', '-+', '+*', '~+'], ['..', '-.', '*+', '+~'], ['.~', '.-', '+*', '~+']][frame % 4], FIRE)
    return [x, y - high - 2]


def coals(c, x0, x1, y0, y1, frame, seed, heat=1.0):
    """A bed of embers: black lumps with fire between them, whitest in the middle. It breathes with `frame`."""
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    mid, half = (x0 + x1) / 2, (x1 - x0) / 2
    bed = (xx >= x0) & (xx <= x1) & (yy <= y1) & (yy >= y1 - (y1 - y0) * np.sqrt(np.clip(1 - ((xx - mid) / (half + 1)) ** 2, 0, 1)) + (noise(c.h, c.w, 3, seed) - .5) * 2)
    hot = (1 - np.abs(xx - mid) / (half + 1)) * heat + (noise(c.h, c.w, 3, seed + 1 + frame % 4) - .5) * .5
    for lo, ramp, t in ((-9, 'ember', 1), (.12, 'ember', 2), (.32, 'ember', 4), (.55, 'flame', 1), (.8, 'flame', 2)):
        m = bed & (hot > lo)
        c.fill(m, ramp, t); c.glow = np.where(m, C(ramp, t), c.glow)
    g = rng(seed)
    for _ in range((x1 - x0) * (y1 - y0) // 13):
        x, y = int(g.integers(x0, x1 - 2)), int(g.integers(y0, y1 + 1))
        if bed[y, min(x + 2, c.w - 1)] and bed[y, x]:
            c.rect(x, y, x + 2, y, C('char', 1)); c.rect(x + 1, y + 1, x + 2, min(y + 1, y1), C('char', 0))


# ---- hearths and lamps

POT = ['...bbbbb...', '..b.....b..', '.cdddddccb.', '..beedccb..', '.bdccbbbba.', '.bdccbbbba.', '.bccbbbbaa.', '..bbbbbaa..']
KETTLE = ['....bccb.....', '...b....b....', '...b....b....', '....bddb.....', '..bdccccb.bb.', '.bdccbbbbbba.', '.bdcbbbbbba..', '.bccbbbbba...', '..bbbbbba....']
JUG = ['..xxx..', '.xwwxv.', '..xw..v', '.yxxwv.', 'yyxxwvv', 'yxxxwv.', 'yxxwwv.', '.xwwv..']
PLATE = ['..iihh..', '.ihhhhg.', 'ihgggghg', 'ihgiihhf', 'hhgihhhf', 'hhghhhgf', '.ghhhgf.', '..gfff..']
TANKARD = ['.hiih..', '.hggf..', 'hihggff', 'higggf.f', 'higggff.', 'hhggff..']
COPPER = ['........b........', '.......b.b.......', '.....bb...bb.....', '..44444444444443.', '.3aa2a22aa2a2a21.', '..3222222222221..', '..3455433322221..', '..3455333322211..', '..2344333222211..', '...23332222111...', '....222221111....']
CU = {**K, **{str(t): C('copper', t) for t in range(6)}, 'a': C('umber', 3)}
LADLE = ['.d.', '.c.', '.c.', '.c.', '.c.', '.c.', '.c.', 'ddc', 'dcb', '.b.']


def hearth(frame, home=False, pot=False):
    """Sela's: field stones, a mantel out of one tree, an iron arm and the pot that is never empty. At home: a kettle, a letter kept;
    with the `pot` bought for it, copper, as wide as the fire, something good in it."""
    c, yy, xx = canvas(46, 58)
    foot = 55
    rubble(c, 9, 8, 36, 26, 61, 2, 6, (7, 13))                               # the breast, and the flue it was cut open at
    c.shade((xx >= 34) & (xx <= 36) & (yy > 8) & (yy < 27), -1)
    c.shade((np.abs(xx - 22 + (noise(58, 46, 4, 3) - .5) * 8) < (yy - 9) * .55) & (yy < 27), -1)
    c.rect(9, 2, 36, 7, C(S, 2)); c.rect(9, 2, 36, 2, C(S, 3)); c.rect(12, 4, 33, 7, INK); worn(c, 9, 36, 2, 5); c.rect(9, 8, 36, 8, C(S, 0)); c.rect(12, 7, 33, 7, C('soot', 0))
    for x in (17, 26, 32):
        c.rect(x, 2, x, 3, C(S, 1))
    rubble(c, 3, 33, 42, foot, 68, 2, 7, (8, 13))                             # the jambs
    c.shade((xx >= 40) & (yy > 32), -1)
    mouth = (xx >= 11) & (xx <= 34) & (yy <= foot - 2) & (yy > 32) & ~((yy == 33) & ((xx < 13) | (xx > 32)))
    c.fill(grow(mouth) & ~mouth & (yy > 32), S, 1); c.fill(mouth, 'ink', 0)
    q = np.hypot((xx - 22.5) / 14, (yy - 53) / 18) + (noise(c.h, c.w, 4, 7) - .5) * .22   # its back, lit by the fire: soot, then brick
    for r, t in ((1.0, 0), (.76, 1), (.5, 2)):
        m = mouth & (q < r)
        c.fill(m, 'ember', t); c.glow = np.where(m, C('ember', t), c.glow)
    brick = mouth & (q < .92) & ((yy % 4 == 1) | ((xx + yy // 4 * 4) % 8 == 0))
    c.c = np.where(brick, shift(c.c, -1), c.c)
    coals(c, 14, 31, 50, foot - 2, frame, 5)
    fire(c, 22, 51, frame, 1, HEARTH)
    lay(c, lambda n: (rod(n, [(14, 50), (30, 52)], 1.1, OAK, 2), rod(n, [(17, 52.5), (28, 49.5)], 1.0, OAK, 1)), line=(OAK, 0))
    c.rect(29, 51, 30, 52, C('hide', 4)); c.rect(16, 51, 24, 51, C('ember', 4))
    for x in (12, 33):                                                        # the irons
        c.rect(x, 48, x, foot - 2, C(IRON, 3)); c.dot(x, 47, C(IRON, 4))
    c.rect(11, 35, 25, 35, C(IRON, 3)); c.rect(11, 36, 25, 36, C(IRON, 1)); c.line(11, 40, 15, 36, C(IRON, 2))          # the arm, and what hangs on it
    c.dot(22, 36, C(IRON, 3)); c.dot(23, 37, C(IRON, 2))
    if pot:
        c.map(14, 36, COPPER, CU)
        for x in range(18, 27):                                               # its belly, lit from below
            c.c[46, x], c.glow[46, x] = C('ember', 3), C('ember', 4)
        for k, x in enumerate((18, 22, 26)):                                  # and what comes off it
            up = (frame + 2 * k) % 6
            for y in range(37 - up, 39 - up):
                if y > 33:
                    c.dot(x + (y // 2) % 2, y, C('ash', 3 - (up > 2)))
        lay(c, lambda n: n.map(5, 34, LADLE, K), line=(S, 0))
    else:
        c.map(16 if home else 17, 36 if home else 37, KETTLE if home else POT, K)
        for x in range(19, 26):                                               # its belly, lit from below
            c.c[44, x], c.glow[44, x] = C('ember', 3), C('ember', 4)
    c.rect(2, foot - 1, 43, foot, C(S, 2)); c.rect(2, foot - 1, 43, foot - 1, C(S, 3)); c.rect(2, foot, 43, foot, C(S, 1)); worn(c, 2, 43, foot - 1, 8)  # the stone one warms one's feet on
    c.rect(15, foot - 1, 15, foot, C(S, 0)); c.rect(31, foot - 1, 31, foot, C(S, 0)); c.rect(18, foot - 1, 27, foot - 1, C('ash', 4)); c.rect(20, foot, 25, foot, C('ash', 3))
    c.rect(2, 26, 43, 32, C(T, 2)); c.rect(2, 26, 43, 26, C(T, 4)); c.rect(2, 27, 43, 27, C(T, 3)); c.rect(2, 31, 43, 32, C(T, 1)); c.rect(2, 32, 43, 32, C(T, 0))
    strokes(c, 3, 28, 42, 31, 7, 24, (7, 18), .3); worn(c, 2, 43, 26, 4); c.rect(2, 27, 2, 30, C(T, 3)); c.rect(43, 27, 43, 31, C(T, 0))
    c.line(27, 29, 36, 30, C(T, 0)); c.shade((yy == 33) & ~mouth, -1)
    if home:
        c.map(5, 16, ['..2.3..', '3.2.2.3', '.323.2.', '..232..', '..qrq..', '.rsrqp.', '.rrrqp.', '.rrqqp.', '..qqp..', '..qpp..'][:10], K)      # twigs in a cracked mug
        f = candle(c, 15, 25, 3, frame)
        c.map(20, 20, ['.sssssr', 'srsssrr', 'ssrsrsq', 'sssrssq', 'rrrrrqq', '.q.....'][:5] + ['qqqqqqq'], K)                                  # the letter
        c.map(30, 19, ['.dcb.', 'd...b', 'd...b', 'dcccb', '.....', '34443', '23332'], K)
        return c, f
    c.map(4, 18, PLATE, K); c.map(29, 18, JUG, K)
    f = candle(c, 14, 24, 3, frame); c.map(13, 25, ['8987'], K); candle(c, 25, 25, 5, frame + 2)
    c.map(18, 21, ['.443.', '43332', '42231', '43332', '22221'], K)                                                                          # a box for the spills
    lay(c, lambda n: n.map(5, 33, LADLE, K), line=(S, 0)); lay(c, lambda n: n.map(37, 33, ['.c.', '.c.', '.c.', '.c.', '.c.', '.c.', 'dcb', 'd.b', 'd.b'], K), line=(S, 0))
    return c, f


def wall_lamp(frame):
    """An iron bracket; a tin dish behind the candle throws its light back."""
    c = Cel(18, 34)
    c.map(4, 8, ['...ghg...', '..ghihg..', '.ghijihg.', '.ghiihhf.', '.ghihhgf.', '.gghhhgf.', '..hhhgf..', '..gggff..', '.cddddcb.', '..bcccb..', '....cb...', '....b....'], K)
    f = candle(c, 8, 15, 4, frame)
    return c, f


def forge_hearth(frame):
    """The hood has drunk forty years of smoke; a bar is coming to heat; the tongs know their hook."""
    c, yy, xx = canvas(52, 56)
    foot = 53
    rubble(c, 1, 4, 50, 24, 90, 2, 6, (7, 13))
    lean = 14 - (yy - 4) * .68
    hood = (yy >= 4) & (yy <= 23) & (xx >= 1 + lean) & (xx <= 50 - lean)
    c.c = np.where(hood, c.c, -1)
    c.shade(hood & (xx > 50 - lean - 5), -1); c.shade(hood & (xx < 1 + lean + 2), 1)
    c.shade(hood & (np.abs(xx - 25 + (noise(56, 52, 5, 2) - .5) * 10) < (yy - 6) * .7), -1)
    c.rect(15, 1, 36, 5, C(S, 2)); c.rect(15, 1, 36, 1, C(S, 3)); c.rect(18, 3, 33, 5, INK); worn(c, 15, 36, 1, 5); c.rect(24, 1, 24, 2, C(S, 1))
    rubble(c, 2, 25, 49, foot, 91, 2, 7, (8, 14))
    c.shade((xx >= 47) & (yy > 24), -1)
    mouth = (xx >= 7) & (xx <= 44) & (yy >= 25) & (yy <= 35)
    c.fill(mouth, 'ink', 0)
    q = np.hypot((xx - 25) / 21, (yy - 36) / 13) + (noise(c.h, c.w, 4, 17) - .5) * .25
    for r, t in ((1.0, 0), (.74, 1), (.48, 2)):
        m = mouth & (q < r)
        c.fill(m, 'ember', t); c.glow = np.where(m, C('ember', t), c.glow)
    coals(c, 9, 42, 29, 35, frame, 21, 1.15)
    fire(c, 24, 31, frame, .55)
    bar = [((28, 32), ('flame', 3)), ((31, 31), ('flame', 1)), ((34, 30), ('ember', 3))]
    for (x, y), (ramp, t) in bar:
        c.rect(x, y, x + 3, y + 1, C(ramp, t)); c.glow[y:y + 2, x:x + 4] = C(ramp, t)
    c.rect(37, 29, 48, 30, C(IRON, 3)); c.rect(37, 30, 48, 30, C(IRON, 1))
    c.rect(1, 23, 50, 25, C(IRON, 2)); c.rect(1, 23, 50, 23, C(IRON, 4)); c.rect(1, 25, 50, 25, C(IRON, 0)); worn(c, 1, 50, 23, 6)          # the band that holds the hood
    for x in (5, 15, 25, 35, 45):
        c.dot(x, 24, C(IRON, 4))
    c.rect(2, 36, 49, 37, C(S, 3)); c.rect(2, 36, 49, 36, C(S, 4)); worn(c, 2, 49, 36, 12); c.rect(2, 38, 49, 38, C(S, 0))
    for x in (12, 27, 39):
        c.rect(x, 36, x, 37, C(S, 1))
    pit = (np.hypot((xx - 25) / 7.5, (yy - 50) / 8) < 1) & (yy <= 51)                                                                       # where the ash falls
    c.fill(grow(pit) & ~pit & (yy < 52), S, 3); c.fill(pit, 'ink', 0); m = pit & (yy > 48 - (np.abs(xx - 25) < 4)); c.fill(m, 'ember', 1); c.glow = np.where(m, C('ember', 2), c.glow)
    c.rect(20, 51, 30, 51, C('ash', 3))
    lay(c, lambda n: n.map(41, 39, ['.dc..', '.dc..', 'd..b.', 'd..b.', '.db..', '.dc..', 'd..b.', 'd..b.', 'd..b.', 'd..b.', '.d.b.'], K), line=(S, 0))
    lay(c, lambda n: n.map(5, 39, ['..c..', '..c..', '..c..', '..c..', '..c..', '..c..', '.dcb.', '.d.b.', '.d.b.'], K), line=(S, 0))
    c.rect(2, foot, 49, foot, C(S, 0))
    return c


def cauldron(frame, other=False):
    """Black iron on three legs, crusted where it boiled over; what is in it moves by itself. The other one is copper, its ladle in it."""
    c, yy, xx, cx, y1 = piece(1, 1, 10, 1)
    ramp, brew_ = ('copper', 'umber') if other else (IRON, 'moss')
    tone = 2 if other else 4
    for x in (4, 9, 14):
        c.rect(x, 20, x + 1, y1, C(IRON, 1)); c.dot(x, y1, C(IRON, 3))
    coals(c, 4, 15, y1 - 2, y1, frame + other, 9 + other)
    ball(c, 9.5, 15.5, 8.4, 7.6, ramp, (tone + other, tone - 1 + other, tone - 2 + other, tone - 2), within=yy > 8)
    c.fill(ellipse(c.h, c.w, 9.5, 9, 7.6, 2.9), ramp, 3 - other); c.fill(ellipse(c.h, c.w, 9.5, 8.6, 7.6, 2.6) & ~ellipse(c.h, c.w, 9.5, 9.2, 7, 2.4), ramp, 4 - other)
    brew = ellipse(c.h, c.w, 9.5, 9.2, 6.4, 2.2)
    c.fill(brew, brew_, 2 - other); c.glow = np.where(brew, C(brew_, 3), c.glow)
    light = brew & (noise(c.h, c.w, 3, 30 + frame + 7 * other, 1.5) > .56)
    c.fill(light, brew_, 3 - other); c.glow = np.where(light, C(brew_, 4), c.glow)
    x = (6, 11, 8, 13)[(frame + other) % 4]
    c.map(x - 1, 8, ['.O.', 'ONO'], {q: (C(brew_, t - other), C(brew_, t + 1)) for q, t in zip('NO', (3, 4))})
    c.rect(6, 21, 13, 21, C('ember', 1)); c.glow[21, 6:14] = C('ember', 2)
    if other:
        c.rect(5, 13, 5, 17, C('copper', 5)); lay(c, lambda n: rod(n, [(6, 9), (2, 1)], .7, IRON, 4), line=(IRON, 0))
        return c
    c.rect(6, 12, 6, 14, C('moss', 1)); c.rect(7, 12, 7, 13, C('moss', 0))    # where it boiled over
    c.rect(4, 14, 4, 18, C(IRON, 4))
    lay(c, lambda n: rod(n, [(13, 9), (17, 1)], .7, 'hide', 3), line=(IRON, 0))
    return c


def still(frame):
    """Copper, beaten round by hand and mended twice; the worm runs through a tub of cold water; one drop at a time."""
    c, yy, xx, cx, y1 = piece(2, 1, 20)
    rubble(c, 2, 25, 17, y1, 30, 2, 4, (5, 8))                                # the furnace
    c.rect(2, 24, 17, 25, C(S, 3)); c.rect(2, 24, 17, 24, C(S, 4)); c.rect(6, 28, 13, y1 - 1, INK)
    coals(c, 7, 12, y1 - 4, y1 - 1, frame, 3); fire(c, 9.5, y1 - 2, frame, .28)
    cu = 'copper'
    ball(c, 9.5, 18.5, 7.4, 6.4, cu, (4, 3, 2, 1))
    c.rect(4, 22, 15, 22, C(cu, 1)); c.rect(5, 15, 13, 15, C(cu, 2)); c.rect(5, 14, 11, 14, C(cu, 4))
    rod(c, [(9.5, 12), (9.5, 7), (11, 4), (14, 3), (18, 5), (24, 11)], 1.6, cu, 3)
    c.rect(8, 10, 11, 11, C(cu, 4)); c.rect(10, 11, 12, 11, C(cu, 1)); c.map(6, 17, ['.55', '55.', '5..'], {'5': C(cu, 5)}); c.map(11, 17, ['1..1', '.22.', '1..1'], {'1': C(cu, 0), '2': C(cu, 1)})
    slats(c, 19, 13, 31, y1 - 3, 31, 'hide', 2, (4, 6)); c.shade((xx > 28) & (yy > 12) & (yy < y1 - 2), -1)                                 # the worm tub
    for y in (16, 25):
        c.rect(19, y, 31, y, C(IRON, 3)); c.rect(26, y, 31, y, C(IRON, 1)); c.rect(19, y + 1, 31, y + 1, C('hide', 0))
    c.rect(19, 11, 31, 13, C('hide', 3)); c.rect(20, 11, 30, 12, C('tar', 2)); c.rect(21, 11, 25, 11, C('tar', 4)); c.rect(23, 9, 25, 12, C(cu, 2)); c.rect(23, 9, 23, 12, C(cu, 4))
    c.rect(17, 27, 19, 28, C(cu, 3)); c.rect(17, 28, 19, 28, C(cu, 1))
    lay(c, lambda n: n.map(15, y1 - 6, ['..y..', '..y..', '.yzx.', 'y89xx', 'y888x', '.777.'], K), line=(S, 0))
    c.dot(17, (29, 30, 31, 29)[frame % 4] - (frame % 4 == 3), C('gilt', 4))
    return c


def candelabra(frame):
    """Wrought iron, taller than whoever lights it; the tallow has run on one side for years."""
    c, yy, xx, cx, y1 = piece(1, 1, 18)
    c.rect(8, 12, 8, y1 - 3, C(IRON, 4)); c.rect(9, 12, 9, y1 - 3, C(IRON, 1))
    c.map(4, y1 - 4, ['...ddc....', '..d.dc.c..', '.dc.db.bc.', 'dc..cb..bb', 'c...b....b'], K)
    c.map(3, 9, ['c..........b', 'd...dcc....b', 'dc.d.dc.c.cb', '.dcc.dc.bcb.', '..dcccbbbb..', '....dcbb....', '.....cb.....'], K)
    c.map(6, 21, ['.dc.', 'dccb', '.cb.'], K)
    flames = [candle(c, x, y, h, frame + n) for n, (x, y, h) in enumerate(((3, 9, 3), (8, 10, 6), (13, 9, 4)))]
    c.dot(3, 10, C('ivory', 2)); c.rect(14, 10, 14, 12, C('ivory', 2)); c.dot(9, 11, C('ivory', 2))
    return c, flames[1]


# ---- beds: the head against the wall, the foot towards us


def blanket(c, x0, y0, x1, y1, ramp, t, seed, fall=5, bands=None):
    """Wool over someone's hollow: lit on its left, one deep fold from the turned-down edge, its end falling over the foot.
    `bands`: (ramp, tone) of the threads woven across it."""
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    m = (xx >= x0) & (xx <= x1) & (yy >= y0) & (yy <= y1)
    c.fill(m, ramp, t)
    if bands:
        for y in (y0 + 3, y0 + 5, y1 - fall - 4, y1 - fall - 2):
            c.fill(m & (yy == y), *bands)
    fold = xx - x0 - 5 - seed % 3 - (yy - y0) * .34
    deep = np.clip(1 - (yy - y0) / (y1 - fall - y0), 0, 1)
    c.shade(m & (fold >= 0) & (fold < .6 + 2.6 * deep), -1); c.shade(m & (fold >= -1) & (fold < 0) & (deep > .25), 1)
    c.shade(m & (xx == x0), 1); c.shade(m & (xx >= x1 - 1) & (yy > y0 + 1), -1); c.shade(m & (yy > y1 - fall), -1)
    c.fill(m & (yy == y1 - fall) & (xx < x1 - 1), ramp, t + 1); worn(c, x0, x1 - 2, y1 - fall, seed, 4)


def pillow(c, x0, y0, x1, y1, t=4):
    """Linen stuffed with down, with the hollow of a head in it."""
    c.rect(x0 + 1, y0, x1 - 1, y1, C('plaster', t)); c.rect(x0, y0 + 1, x1, y1 - 1, C('plaster', t))
    c.rect(x0 + 1, y1, x1 - 1, y1, C('ivory', 1)); c.rect(x1, y0 + 2, x1, y1 - 1, C('ivory', 2)); c.rect(x0 + 2, y1 - 1, x1 - 1, y1 - 1, C('ivory', 2))
    mid = (x0 + x1) // 2
    c.rect(mid - 1, y0 + 1, mid + 3, y0 + 1, C('ivory', 2)); c.rect(mid - 2, y0 + 2, mid + 2, y0 + 2, C('plaster', t - 1)); c.rect(mid - 1, y0 + 3, mid + 1, y0 + 3, C('plaster', t - 1)); c.dot(x0 + 1, y0 + 1, C('ivory', 2)); c.dot(x1 - 1, y0 + 1, C('ivory', 2))


def bed_straw():
    """A tick of straw on the ground, a sack for a pillow, a blanket that was a coat."""
    c, yy, xx, cx, y1 = piece(1, 2, 2, 1)
    m = (xx >= 2) & (xx <= 17) & (yy >= 3) & (yy <= y1) & ~((xx < 3) & (yy < 5)) & ~((xx > 16) & (yy > y1 - 2)) & ~((xx > 15) & (yy < 4))
    c.fill(m, 'hide', 4); c.fill(m & (noise(c.h, c.w, 5, 5, 3) > .6), 'hide', 3); c.fill(m & (xx >= 16), 'hide', 2); c.fill(m & (yy >= y1 - 1), 'hide', 1)
    for x, y, n in ((1, 10, 2), (17, 15, 2), (0, 24, 3), (6, 4, 4), (12, y1 - 1, 3), (3, y1 - 2, 4)):      # straw where the seams gave
        c.rect(x, y, x + n, y, C('thatch', 3))
    c.map(4, 5, ['..rrrrrr...', '.rrrrrqrrr.', 'rrrrqqrrrrq', 'rrrrrrrrrqq', 'rrqrrrrrqqq', '.qqrrrqqqq.', '..11qq111..'], {**K, '1': C('hide', 1)})
    blanket(c, 2, 13, 17, y1 - 4, 'soot', 2, 3, 4)
    c.rect(10, 22, 15, 26, C('boot', 1)); c.rect(10, 22, 15, 22, C('boot', 2)); c.rect(3, 15, 3, 24, C('soot', 3)); c.rect(4, 13, 13, 13, C('soot', 3))
    return stand(c, 1, 2)


def bed_frame(up, wide=0, ramp=T):
    """Head- and footboard, a rail each side. Returns the canvas and its last row."""
    c, yy, xx, cx, y1 = piece(1, 2, up, wide)
    x1 = c.w - 3
    slats(c, 3, 4, x1 - 1, up + 4, 40 + up, ramp, 2, (3, 5))
    for x in (2, x1 - 1):
        leg(c, x, 2, y1, 2, ramp, 2); c.rect(x, 1, x + 1, 2, C(ramp, 4))
    c.rect(2, 3, x1, 4, C(ramp, 3)); c.rect(2, 3, x1, 3, C(ramp, 4)); c.rect(4, 5, x1 - 2, 5, C(ramp, 0))
    c.rect(4, up + 3, x1 - 2, y1 - 3, C(ramp, 0))
    return c, y1, x1


def footboard(c, y1, x1, ramp=T):
    c.rect(2, y1 - 6, x1, y1 - 1, C(ramp, 2)); c.rect(2, y1 - 6, x1, y1 - 6, C(ramp, 4)); c.rect(2, y1 - 5, x1, y1 - 5, C(ramp, 3)); strokes(c, 3, y1 - 4, x1 - 1, y1 - 2, 6, 22, (4, 10), .2); worn(c, 2, x1, y1 - 6, 5, 5)
    c.rect(2, y1 - 1, x1, y1 - 1, C(ramp, 0))
    for x in (2, x1 - 1):
        leg(c, x, y1 - 5, y1, 2, ramp, 2)


def bed_plain():
    """An inn bed: planed boards, a clean sheet turned down, a wool blanket that scratches and is warm."""
    c, y1, x1 = bed_frame(6)
    pillow(c, 4, 8, x1 - 2, 13)
    c.rect(3, 14, x1 - 1, 17, C('plaster', 3)); c.rect(3, 17, x1 - 1, 17, C('ivory', 1)); c.rect(3, 14, 10, 14, C('plaster', 4)); c.rect(9, 16, 13, 16, C('ivory', 2))
    blanket(c, 3, 18, x1 - 1, y1 - 6, 'slate', 1, 11, 3, ('slate', 3))
    footboard(c, y1, x1)
    return stand(c, 1, 2)


def bed_good():
    """A better one: a carved head, a woven cover older than the house."""
    c, y1, x1 = bed_frame(8, 0, OAK)
    c.map(6, 5, ['..E..E..', '.DCEECD.', 'EC.DD.CE', '.DC..CD.'], K)
    pillow(c, 4, 10, x1 - 2, 15)
    c.rect(3, 16, x1 - 1, 18, C('plaster', 3)); c.rect(3, 18, x1 - 1, 18, C('ivory', 1))
    blanket(c, 3, 19, x1 - 1, y1 - 6, 'rust', 2, 12, 3, ('rust', 3))
    footboard(c, y1, x1, OAK)
    return stand(c, 1, 2)


def bed_canopy():
    """Four posts and heavy wool, tied back; it keeps the warmth in and the draughts out."""
    c, yy, xx, cx, y1 = piece(1, 2, 24, 3)
    c.rect(4, 9, 19, y1 - 5, C('wine', 0))
    for x in (6, 9, 13, 16):
        c.rect(x, 11, x, 24, C('wine', 1))
    pillow(c, 5, 25, 18, 30)
    c.rect(5, 31, 18, 33, C('plaster', 3)); c.rect(5, 33, 18, 33, C('ivory', 1))
    blanket(c, 5, 34, 18, y1 - 6, 'wine', 1, 14, 3, ('wine', 2))
    for x, way in ((2, 1), (21, -1)):                                         # the hangings, drawn in at the middle by a cord
        for y in range(9, y1 - 6):
            n = 6 - (3 if 28 <= y <= 32 else 2 if 25 <= y <= 36 else 0) - (y > 40)
            for i in range(n):
                c.dot(x + way * i, y, C('wine', (3, 2, 1, 2, 1, 0)[i] - (way < 0)))
        c.rect(min(x, x + way * 2), 30, max(x, x + way * 2), 31, C('gilt', 2)); c.dot(x + way * 2, 32, C('gilt', 1))
    c.rect(4, y1 - 5, 19, y1 - 1, C(OAK, 2)); c.rect(4, y1 - 5, 19, y1 - 5, C(OAK, 4)); c.rect(4, y1 - 1, 19, y1 - 1, C(OAK, 0))
    for x in (2, 20):
        leg(c, x, 8, y1, 2, OAK, 3)
    c.rect(1, 3, 22, 10, C('wine', 1)); c.rect(1, 3, 22, 4, C(OAK, 3)); c.rect(1, 3, 22, 3, C(OAK, 4)); c.rect(1, 5, 22, 5, C('wine', 0))
    for i, x in enumerate(range(1, 23, 3)):
        c.rect(x, 6, x, 10 + i % 2, C('wine', 2)); c.rect(x + 2, 6, min(22, x + 2), 9, C('wine', 0))
    c.rect(1, 9, 22, 9, C('gilt', 1))
    for x in (2, 20):
        c.map(x, 1, ['43', '32'], {q: C(OAK, int(q)) for q in '234'})
    return stand(c, 1, 2)


def bedclothes(bed, x0, x1, chin, y1, under):
    """What goes over whoever sleeps in `bed`, on that bed's own canvas: the bed open, its covers thrown back to the foot, then the same covers
    drawn up round them, twice, a breath apart. `x0`, `x1`: inside its rails; `chin`: the last row of their head; `y1`: where the footboard hides the rest."""
    cel, facts = bed()
    yy, xx = np.mgrid[0:cel.h, 0:cel.w]
    side = (xx - (x0 + x1) / 2) / ((x1 - x0 + 1) / 2)                          # -1 at the left rail, 1 at the right one
    thrown = Cel(cel.w, cel.h)
    inside = (xx >= x0) & (xx <= x1) & (yy <= y1)
    thrown.fill(inside & (yy > chin), *under); thrown.shade(inside & (yy > chin) & (np.abs(side + .1) < .45) & (yy < y1 - 5), -1); thrown.shade(inside & (yy > chin) & (xx == x1), -1)
    heap = np.where(inside & (yy >= y1 - 4 - (side < .2)), cel.c[y1 - 3], -1)
    thrown.c = np.where(heap >= 0, heap, thrown.c); thrown.shade((heap >= 0) & (yy == y1 - 4 - (side < .2)), 1); thrown.shade((heap >= 0) & (yy == y1), -1)
    out = [thrown]
    for breath in (0, 1):
        c = Cel(cel.w, cel.h)
        rise = np.round((2.2 + breath * (yy < chin + 9)) * np.clip(1 - side ** 2 * 1.05, 0, 1)).astype(int)  # they are round, the cover goes over them
        top = chin + 3 - rise
        m = inside & (yy >= top)
        c.c = np.where(m, cel.c[np.clip(yy + rise, chin + 6, y1), xx], -1)
        c.shade(m & (side > -.75) & (side < -.3), 1); c.shade(m & (side > .45), -1); c.shade(m & (side > .8), -1)
        c.shade(m & (np.abs(side - .05) < .1) & (yy > chin + 10), -1)           # between their legs
        c.shade(m & (yy == y1 - 3) & (np.abs(np.abs(side) - .4) < .25), 1)      # and their feet
        c.fill(m & (yy < top + 3), *under); c.fill(m & (yy < top + 3) & (side > .5), under[0], under[1] - 1); c.fill(m & (yy == top) & (side < .3), under[0], under[1] + 1)
        c.shade(m & (yy == top + 3), -1)
        out.append(c)
    return out, dict(facts, chin=[cel.w // 2, chin], inside=[x0, x1, y1])


# ---- counters


def bar(seed, ramp=T, front=True):
    """Three cells of it: a thick top rubbed pale by elbows, a boarded front between two posts."""
    c, yy, xx, cx, y1 = piece(3, 1, 16)
    if front:
        slats(c, 4, 22, 45, y1 - 1, seed, ramp, 2, (5, 8))
        c.rect(4, 21, 45, 22, C(ramp, 0))
    for x in (2, 45):
        leg(c, x, 21, y1, 3, ramp, 2)
    c.rect(2, y1 - 1, 47, y1, C(ramp, 1)); c.rect(2, y1 - 1, 47, y1 - 1, C(ramp, 2)); c.rect(2, y1, 47, y1, C(ramp, 0))
    top(c, 2, 15, 47, 19, seed, 2, ramp)
    return c


CASK = ['....33333....', '..334443322..', '.34bccccb322.', '34b4343322b2.', '3bc4433322cb1', '3bc4333322cb1', '3bc3343322cb0', '3bc4333221cb0', '3bc3333221cb0', '.2bc332221cb.', '.12bccccccb..', '..112222110..', '....11111....']
LOAF = ['...33443...', '..3444443..', '.344334432.', '33433443322', '23333333221', '.222222211.']
CRUST = {q: C('umber' if q in '123' else 'tan', int(q) - (q == '4')) for q in '1234'}


def counter_inn():
    """Two casks on their cradles, a brass tap each, a tankard, a rag; the edge is hollow where Sela leans."""
    c = bar(21)
    for x in (4, 19):
        c.rect(x + 1, 16, x + 11, 17, C(T, 1)); c.rect(x + 1, 16, x + 11, 16, C(T, 2))
        lay(c, lambda n: n.map(x, 4, CASK, K), line=(T, 0))
        c.map(x + 5, 12, ['=9', '98', '.7', '.8'], K)
    lay(c, lambda n: n.map(34, 11, TANKARD, K), line=(T, 0))
    c.map(41, 16, ['.srs..', 'srrqrq', '.qrqpq', '...q.p'], K)
    c.rect(20, 19, 29, 19, C(T, 5)); c.rect(9, 26, 9, 28, C(T, 0))
    return stand(c, 3, 1)


def counter_inn_2():
    """Where she cuts the bread: a board, the long knife, bowls one in the other, a crock of dripping."""
    c = bar(35)
    c.rect(5, 16, 19, 18, C('hide', 4)); c.rect(5, 18, 19, 18, C('hide', 2))
    lay(c, lambda n: n.map(6, 11, LOAF, CRUST), line=(T, 0)); c.map(14, 14, ['.44', '433', '432'], CRUST)
    c.map(19, 18, ['iiiihh23', '.hhhg.22'], K)
    lay(c, lambda n: n.map(29, 11, ['srrrrqp', 'qqqqqpp', 'srrrrqp', 'qqqqqpp', 'srrrqqp', '.qqqpp.'], K), line=(T, 0))
    lay(c, lambda n: n.map(39, 9, ['.srrq.', 'qqqqpp', 'XXWWWV', 'XWWWVV', 'XWWVVU', '.WWVV.', '.VVVU.'], K), line=(T, 0))
    return stand(c, 3, 1)


def counter_shop():
    """The ledger open at today and the candle it is read by, scales that have weighed thirty years of nails, a parcel tied for someone."""
    c = bar(43, OAK)
    lay(c, lambda n: n.map(5, 5, ['......9......', '......8......', '.98888888887.', '.8....8....7.', '.8....8....7.', '7.8...8...6.7', '87777.8.77766', '.777..8..666.', '......7......', '....88777....', '...8877766...'], K), line=(OAK, 0))
    c.map(20, 13, ['.sssss.sssssr', 'srrqrssrqrrsr', 'ssssrrsrssssr', 'srqrrsrqrrqrr', 'qrrrrqrrrrrqq', '.qqqqqqqqqqq.'], K)
    lay(c, lambda n: n.map(39, 10, ['44W4443', '33W3332', '44W4443', 'WWWWWVV', '33W3332', '33W3322', '22V2221'], {**K, '4': C('hide', 4), '3': C('hide', 3), '2': C('hide', 2), '1': C('hide', 1)}), line=(OAK, 0))
    c.rect(33, 16, 37, 17, C('gilt', 1)); c.rect(33, 16, 36, 16, C('gilt', 3)); f = candle(c, 35, 15, 5)
    return stand(c, 3, 1, flame=f)


def counter_shop_2():
    """Cheese under its cloth, eggs in straw, a ham."""
    c = bar(47, OAK)
    lay(c, lambda n: n.map(4, 10, ['...4444443..', '.4444444333.', '444444443332', '344433333322', '333333332222', '.3222222221.', '..22222221..'], {q: C('pale', int(q) - 1) for q in '1234'}), line=(OAK, 0))
    c.map(12, 11, ['kkkk', '1111', '2221'], {'k': C('pale', 0), '1': C('pale', 1), '2': C('pale', 2)})
    lay(c, lambda n: n.map(19, 11, ['..ss.sr...', '.ssrssrsr.', 'MsrMrsMrrL', '3232323221', '2323232321', '.22222211.'], {**K, 'M': C('khaki', 3), 'L': C('khaki', 2), '3': C('hide', 3), '2': C('hide', 2), '1': C('hide', 1)}), line=(OAK, 0))
    lay(c, lambda n: n.map(32, 9, ['.......ss', '......ssr', '.YXXXWr..', 'YXXXXWW..', 'XXXWWWV..', 'XWWWWVV..', '.WWVVV...', '..VVV....'], K), line=(OAK, 0))
    return stand(c, 3, 1)


def counter_smith():
    """A bench hit as often as the iron: a blade waiting for its edge, a helmet half beaten out, bar stock under it."""
    c = bar(55, T, False)
    c.rect(5, 22, 44, c.h - 5, C(OAK, 0)); c.rect(5, 28, 44, 28, C(T, 2)); c.rect(5, 29, 44, 29, C(T, 0))
    for i, (x, n, t) in enumerate(((7, 21, 3), (9, 24, 2), (8, 17, 4))):
        c.rect(x, 25 + i, x + n, 25 + i, C(IRON, t)); c.dot(x, 25 + i, C(IRON, 4))
    c.map(34, 23, ['..cc.', '.dcbb', 'dccba', 'dcbba', '.bba.'], K)
    c.map(4, 16, ['..iiiiiiiiiiih..', '23hhhhhhhhhhhhhg', '..ggggggggggggf.'], STEEL)
    lay(c, lambda n: n.map(23, 12, ['ddd...', 'dcc23.', 'ccc.23', 'cbb..2', 'bb....'], K), line=(T, 0))
    lay(c, lambda n: n.map(35, 10, ['...yyxx...', '..yzyxxw..', '.yzyyxxww.', '.yyyxxxwv.', '.yyxxxwwv.', 'xxxxxwwwvv', '...cbb....'], K), line=(T, 0))
    c.rect(18, 17, 21, 18, C(T, 1)); c.rect(29, 17, 33, 17, C(T, 1))
    return stand(c, 3, 1)


# ---- shelves

BINDINGS = [('wine', 1), ('tar', 2), ('moss', 1), ('tan', 1), (OAK, 2), ('rust', 2), ('khaki', 1), ('hide', 3), ('tar', 1), ('wine', 2), ('hide', 1)]


def books(c, x, y, widths, seed, high=7):
    """Bindings on row `y`: cloth and calf, rubbed at the head, a title in gold on one in three; the last one leans."""
    g = rng(seed)
    for w in widths:
        ramp, t = BINDINGS[int(g.integers(len(BINDINGS)))]
        h = high - int(g.integers(0, 3))
        for i in range(w):
            c.rect(x + i, y - h + 1, x + i, y, C(ramp, max(0, t + (i == 0) - (i == w - 1 and w > 2))))
        c.rect(x, y - h + 1, x + w - 1, y - h + 1, C(ramp, t + 1))
        if g.random() < .4 and w > 2:
            c.rect(x + 1, y - h + 3, x + w - 2, y - h + 3, C('gilt', 1))
        x += w
    return x


def lying(c, x, y, sizes, seed):
    """A few laid flat, one on the other."""
    g = rng(seed)
    for k, n in enumerate(sizes):
        ramp, t = BINDINGS[int(g.integers(len(BINDINGS)))]
        a, b = x + int(g.integers(0, 2)), y - k * 2
        c.rect(a, b - 1, a + n, b, C(ramp, t)); c.rect(a, b - 1, a + n, b - 1, C(ramp, t + 1)); c.rect(a + n, b, a + n, b, C('ivory', 1))


def jar(c, x, y, ramp, t, w=5, h=6):
    """Old glass under a cloth lid: what is in it stops short of the top."""
    c.rect(x, y - h + 1, x + w - 1, y, C(ramp, t)); c.rect(x, y - h + 1, x + w - 1, y - h + 2, C('tar', 3)); c.rect(x, y - h + 1, x, y, C(ramp, t + 1)); c.rect(x + w - 1, y - h + 2, x + w - 1, y, C(ramp, max(0, t - 1)))
    c.rect(x + 1, y - h + 2, x + 1, y - 2, C('tar', 4)); c.rect(x, y - h, x + w - 1, y - h, C('hide', 3)); c.rect(x + 1, y - h - 1, x + w - 2, y - h - 1, C('hide', 4))


def bottle(c, x, y, ramp, t, h=8):
    c.rect(x, y - h + 4, x + 2, y, C(ramp, t)); c.rect(x + 1, y - h + 1, x + 1, y - h + 3, C(ramp, t)); c.rect(x, y - h + 4, x, y - 1, C(ramp, t + 2)); c.rect(x + 2, y - h + 5, x + 2, y, C(ramp, max(0, t - 1))); c.dot(x + 1, y - h, C('hide', 3))


def crock(c, x, y, w=6, h=6, ramp='ash', t=3):
    """Salt-glazed stoneware."""
    c.rect(x, y - h + 2, x + w - 1, y, C(ramp, t)); c.rect(x + 1, y - h + 1, x + w - 2, y - h + 1, C(ramp, t - 2)); c.rect(x, y - h + 2, x + w - 1, y - h + 2, C(ramp, t + 1)); c.rect(x, y - h + 2, x, y - 1, C(ramp, t + 1)); c.rect(x + w - 2, y - h + 3, x + w - 1, y, C(ramp, t - 1)); c.rect(x + 1, y - h + 4, x + w - 3, y - h + 4, C(ramp, t - 1))


def carcass(w=2, seed=1, ramp=OAK):
    """An open dresser of dark oak, three boards deep in shade. Returns it and the rows things stand on."""
    c, yy, xx, cx, y1 = piece(w, 1, 20)
    x1 = w * 16 - 1
    c.rect(2, 3, x1, y1, C(ramp, 2)); c.rect(4, 5, x1 - 2, y1 - 3, C(ramp, 0))
    for x in range(8 + seed % 3, x1 - 3, 6):
        c.rect(x, 5, x, y1 - 3, C('ink', 0))
    c.rect(2, 3, 2, y1, C(ramp, 4)); c.rect(3, 3, 3, y1, C(ramp, 2)); c.rect(x1, 3, x1, y1, C(ramp, 0)); c.rect(x1 - 1, 3, x1 - 1, y1, C(ramp, 2))
    for y in (14, 24, y1 - 2):
        c.rect(4, y, x1 - 2, y, C(ramp, 4)); worn(c, 4, x1 - 2, y, seed + y, 6); c.rect(4, y + 1, x1 - 2, y + 1, C(ramp, 2)); c.rect(4, y + 2, x1 - 2, y + 2, C('ink', 0)) if y < y1 - 2 else None
    c.rect(2, y1 - 1, x1, y1, C(ramp, 1))
    c.rect(1, 1, x1 + 1, 3, C(ramp, 3)); c.rect(1, 1, x1 + 1, 1, C(ramp, 4)); worn(c, 1, x1 + 1, 1, seed, 7); c.rect(1, 3, x1 + 1, 3, C(ramp, 1)); c.rect(2, 4, x1, 4, C(ramp, 0))
    return c, (13, 23, y1 - 3)


def shelf_goods():
    """Cloth by the bolt, rope, lamp oil, nails, a pair of boots: what a village runs out of."""
    c, (a, b, d) = carcass(2, 1)
    for x, w, ramp, t in ((5, 6, 'tar', 2), (12, 5, 'rust', 2), (18, 6, 'khaki', 2)):
        c.rect(x, a - 4, x + w - 1, a, C(ramp, t)); c.rect(x, a - 4, x + w - 1, a - 4, C(ramp, t + 1)); c.rect(x, a - 1, x + w - 1, a, C(ramp, t - 1)); c.rect(x + w - 1, a - 3, x + w - 1, a - 1, C(ramp, t + 2)); c.rect(x + 1, a - 2, x + 3, a - 2, C(ramp, t - 1))
    c.map(25, a - 5, ['.dc.', 'd..b', 'cddb', 'dssb', 'dsrb', 'cbba'], K)
    c.map(5, b - 5, ['.4433.', '43..32', '4.33.2', '4.32.2', '33..21', '.2221.'], {q: C('hide', int(q)) for q in '1234'}); crock(c, 13, b, 6, 6); bottle(c, 21, b, 'tar', 1, 7); bottle(c, 25, b, 'moss', 1, 6)
    c.map(5, d - 5, ['.32..32.', '.32..32.', '.32..32.', '.322.322', '43224322', '11111111'], {q: C('boot', int(q)) for q in '1234'})
    c.rect(16, d - 5, 27, d, C('hide', 2)); c.rect(16, d - 5, 27, d - 5, C('hide', 4)); c.rect(16, d - 4, 27, d - 4, C(OAK, 0)); c.rect(21, d - 3, 21, d, C('hide', 0)); c.map(18, d - 2, ['cc...cc', '.b....b'], K); c.rect(16, d - 3, 16, d, C('hide', 3))
    return stand(c, 2, 1)


def shelf_bread():
    """Yesterday's below, today's above; a round cheese, folded cloths."""
    c, (a, b, d) = carcass(2, 5)
    c.map(4, a - 5, LOAF, CRUST); c.map(16, a - 5, LOAF, CRUST, flip=True)
    for i, x in enumerate((6, 9, 12, 14)):
        c.line(x, b - 7 + i % 2, x + 3, b - 3, C('tan', 3 - i % 2)); c.line(x + 1, b - 7 + i % 2, x + 4, b - 3, C('tan', 2 - i % 2)); c.line(x + 2, b - 6 + i % 2, x + 4, b - 3, C('umber', 1))
    c.rect(5, b - 3, 18, b, C('khaki', 1)); c.rect(5, b - 3, 18, b - 3, C('khaki', 3)); c.map(5, b - 2, ['3232323232322', '2323232323211'], {q: C('khaki', int(q)) for q in '123'}); crock(c, 21, b, 7, 6, 'tan', 2)
    c.map(4, d - 5, ['..33332...', '.3444333..', '3444443332', '3333333222', '2222222211', '.1111111..'], {q: C('tan', int(q)) for q in '1234'})
    for k, (n, ramp) in enumerate(((11, 'ivory'), (10, 'ivory'), (11, 'tar'))):
        c.rect(16, d - 1 - k * 2, 16 + n, d - k * 2, C(ramp, 2)); c.rect(16, d - 1 - k * 2, 16 + n, d - 1 - k * 2, C(ramp, 3)); c.rect(16 + n, d - k * 2, 16 + n, d - k * 2, C(ramp, 1))
    return stand(c, 2, 1)


def shelf_jars():
    """Roots, salts, things that must stay in the dark; each has its slip of paper."""
    c, (a, b, d) = carcass(2, 9)
    for x, ramp, t in ((5, 'rust', 2), (11, 'khaki', 2), (17, 'moss', 1), (23, 'tan', 1)):
        jar(c, x, a, ramp, t, 5, 6); c.rect(x + 2, a - 2, x + 3, a - 1, C('ivory', 2))
    for x, ramp, t, h in ((5, 'moss', 1, 8), (9, 'tar', 1, 7), (13, 'umber', 1, 8), (27, 'wine', 1, 6)):
        bottle(c, x, b, ramp, t, h)
    c.map(17, b - 5, ['..zyyx.', '.zxxxwx', 'zOxxxww.x', 'yOMxxw..x', '.NMMMv..', '..mmv...'], {**K, 'm': C('moss', 1)})
    crock(c, 5, d, 8, 7); jar(c, 15, d, 'cinder', 1, 6, 7); c.rect(17, d - 3, 19, d - 1, C('ivory', 2)); crock(c, 23, d, 5, 5, 'hide', 3)
    return stand(c, 2, 1)


def shelf_books():
    """Read, all of them; some twice."""
    c, (a, b, d) = carcass(2, 2)
    x = books(c, 5, a, (3, 4, 3, 3, 4), 11, 8); lying(c, x + 1, a, (6, 5), 5)
    lying(c, 5, b, (9, 8, 9), 7); books(c, 17, b, (4, 3, 4), 14, 8)
    x = books(c, 5, d, (4, 3, 4, 4), 19, 8); c.map(x + 1, d - 5, ['.cb...', '.sr...', '.srq..', '.srq..', '88887.', '.7776.'], K)
    return stand(c, 2, 1)


def shelf_books_2():
    """The other half of the same library: rolled charts, a brass quadrant, a gap where one is out on loan."""
    c, (a, b, d) = carcass(2, 7)
    x = books(c, 5, a, (3, 3, 4), 17, 8); books(c, x + 4, a, (4, 3, 3), 23, 7)
    c.map(5, b - 7, ['.....8...', '...889...', '..8.8.8..', '.8..8..7.', '8...8...7', '98888887.', '...87....', '..8877...'], K); books(c, 17, b, (4, 4, 3), 29, 8)
    for x, y, n in ((5, d - 1, 11), (6, d - 3, 10), (5, d - 5, 9)):
        chart_roll(c, x, y, n, 2 - (y == d - 3)); c.rect(x, y + 1, x + n - 1, y + 1, C('ivory', 1))
    books(c, 19, d, (3, 3, 3), 37, 8)
    return stand(c, 2, 1)


def bunch(c, x, y, ramp, t, h=7):
    """A handful of something, hung head down to dry."""
    c.rect(x + 1, y, x + 2, y + 1, C('khaki', 2)); c.dot(x + 1, y + 2, C('hide', 4)); c.dot(x + 2, y + 2, C('hide', 3))
    for j in range(h - 3):
        w = (2, 3, 3, 2, 1)[min(4, j)] if h > 6 else (2, 3, 2, 1)[min(3, j)]
        for i in range(-w // 2 + 1, w // 2 + 2):
            c.dot(x + 1 + i, y + 3 + j, C(ramp, t + (i < 1) - ((i + j) % 3 == 0)))


def shelf_herbs():
    """Sage, yarrow, rue, hung to dry; under them forty small drawers and only she knows which."""
    c, (_, b, d) = carcass(2, 4)
    c.rect(4, 6, 29, 6, C('hide', 2))
    for i, (ramp, t) in enumerate((('moss', 2), ('khaki', 3), ('gloom', 3), ('moss', 3), ('rust', 2))):
        bunch(c, 5 + i * 5, 6, ramp, t, 7 + i % 2)
    crock(c, 5, b, 6, 6, 'tan', 2); c.map(13, b - 5, ['....34', '...34.', '..34..', 'chhhhg', '.hggf.', '.hggf.'], {**K, '3': C('hide', 3), '4': C('hide', 4)}); jar(c, 22, b, 'moss', 1, 6, 6)
    for y in (d - 5, d - 2):
        for x in range(4, 29, 5):
            c.rect(x, y, x + 4, y + 2, C(OAK, 2)); c.rect(x, y, x + 4, y, C(OAK, 3)); c.rect(x + 4, y, x + 4, y + 2, C(OAK, 0)); c.dot(x + 2, y + 1, C('gilt', 2))
    return stand(c, 2, 1)


CUP = ['8998777', '7988776', '.98776.', '..876..', '...7...', '..877..']


def shelf_trophies():
    """What Pixelheim has won: a cup nobody may drink from, a horn, a pike's jaw, colours folded for good."""
    c, (a, b, d) = carcass(2, 3)
    c.map(5, a - 5, CUP, K); c.map(14, a - 4, [r.translate(str.maketrans('6789', 'ghij')) for r in CUP[1:]], K); c.map(23, a - 5, ['.ss.', 'srrq', 'srrq', '.rq.', '3332', '2221'], K)
    c.map(5, b - 6, ['srr.........', '.srrq....878', '..srrq..878.', '...srrrrr8..', '....qrrrq...', '..22222222..', '..11111111..'], K); c.map(20, b - 6, ['hiihhhg', 'hGGvvwg', 'hGGvvwg', '.hGvwg.', '.hGvgg.', '..hgg..', '...g...'], K)
    c.rect(5, d - 5, 15, d, C('wine', 1)); c.rect(5, d - 5, 15, d - 5, C('wine', 3)); c.rect(5, d - 3, 15, d - 3, C('wine', 0)); c.rect(5, d - 2, 15, d - 2, C('wine', 2)); c.rect(9, d - 5, 10, d, C('gilt', 1))
    c.map(18, d - 5, ['3444444443', '2332222332', '2323333232', '2323993232', '2332222332', '1111111111'], K)
    return stand(c, 2, 1)


def shelf_trophies_2():
    """The pike of the year of the flood, a captain's sword, three medals under glass."""
    c, (a, b, d) = carcass(2, 6)
    c.rect(4, a - 7, 28, a, C('hide', 2)); c.rect(4, a - 7, 28, a - 7, C('hide', 3)); c.rect(4, a, 28, a, C('hide', 0))
    c.map(5, a - 6, ['.......LMMM.........', '...MMNNNNMMMLL...M..', 'NNNNNNMMMMMMMLLLMML.', '.kNNMMMMLMMLMLLLLK..', 'OOONNNMMMMLLLLL.LLK.', '...OOOO..ONN......K.'], {**K, 'k': INK})
    c.rect(6, b - 2, 27, b - 2, C('tar', 5)); c.rect(6, b - 1, 26, b - 1, C('tar', 2)); c.map(20, b - 4, ['8..', '7..', '833', '722', '7..'], K); c.rect(9, b, 10, b, C(OAK, 3)); c.rect(24, b, 25, b, C(OAK, 3))
    c.rect(5, d - 6, 27, d, C(OAK, 3)); c.rect(6, d - 5, 26, d - 1, C('wine', 0)); c.rect(5, d - 6, 27, d - 6, C(OAK, 4))
    for x, q in ((8, 'WX98'), (15, 'wx98'), (22, 'GHih')):
        c.map(x, d - 5, [q[0] + q[1], q[0] + q[1], q[2] + q[3], q[3] + q[3]], K)
    return stand(c, 2, 1)


def shelf_narrow(kind):
    """One cell of the same dresser, for a run of three."""
    c, (a, b, d) = carcass(1, 8)
    if kind == 1:
        crock(c, 5, a, 7, 6, 'tan', 2)
        c.map(5, b - 6, PLATE[:7], K)
        for k in range(3):
            c.rect(5, d - 1 - k * 2, 11, d - k * 2, C('ivory', 1)); c.rect(5, d - 1 - k * 2, 12, d - 1 - k * 2, C('ivory', 3 - (k == 0)))
    elif kind == 3:                                                           # the cottage's whole library
        books(c, 4, a, (3, 2, 4), 12, 8); books(c, 4, b, (2, 4, 3), 23, 8); lying(c, 4, d, (9, 8, 9), 7)
    else:
        books(c, 5, a, (3, 3, 3), 31, 8)
        lying(c, 4, b, (8, 7), 9)
        bottle(c, 5, d, 'tar', 1, 8); bottle(c, 9, d, 'umber', 1, 7)
    return stand(c, 1, 1)


# ---- tables and seats

DISH = ['.ihhhg.', 'ihgggfg', 'hgggfgf', '.fgggf.']
BOWL = ['.3443.', '4XWWV3', '433332', '.2221.']
CUPS = ['.iih.', 'hFFFg', 'ihhgf', 'ihhgf', '.hgf.']


def round_top(c, cx, cy, rx, ry, seed, edge=3, t=3):
    """A round of planks, its edge as thick as a wrist."""
    m = ellipse(c.h, c.w, cx, cy, rx, ry)
    c.fill(m, T, t)
    for y in (cy - ry * .42, cy + ry * .22):
        c.fill(m & (np.mgrid[0:c.h, 0:c.w][0] == int(y)), T, t - 1)
    strokes(c, int(cx - rx), int(cy - ry), int(cx + rx), int(cy + ry), seed, 34, (6, 15), .4)
    c.fill(m & ~move(m, 0, -1), T, t + 1); c.fill(m & ~move(m, 1, 0) & (np.mgrid[0:c.h, 0:c.w][1] < cx), T, t + 1)
    under = m
    for i in range(1, edge + 1):
        low = move(m, 0, i)
        c.fill(low & ~under, T, t - 1 - (i == edge)); under = under | low
    c.shade(under & ~m & (np.mgrid[0:c.h, 0:c.w][1] > cx + rx * .6), -1)
    return under


def pedestal(c, cx, y0, y1):
    """One turned post on two sledge feet."""
    c.rect(cx - 9, y1 - 2, cx + 9, y1, C(T, 1)); c.rect(cx - 9, y1 - 2, cx + 9, y1 - 2, C(T, 3)); c.rect(cx - 9, y1, cx + 9, y1, C(T, 0))
    for i, t in enumerate((3, 3, 2, 2, 1, 0)):
        c.rect(cx - 3 + i, y0, cx - 3 + i, y1 - 3, C(T, t))
    c.rect(cx - 3, y0, cx + 2, y0 + 1, C(T, 0)); c.rect(cx - 4, y1 - 4, cx + 3, y1 - 3, C(T, 2)); c.rect(cx - 4, y1 - 4, cx, y1 - 4, C(T, 4))


def table_round():
    """Somebody's supper, half eaten; the rings of thirty years of mugs in the wood."""
    c, yy, xx, cx, y1 = piece(2, 2, 8)
    pedestal(c, cx, 28, y1)
    round_top(c, cx, 18, 15, 9.4, 3)
    ring = ellipse(c.h, c.w, 24, 21, 3, 2)
    c.shade(ring & ~ellipse(c.h, c.w, 24, 21, 2, 1.1), -1)
    lay(c, lambda n: n.map(7, 18, DISH, K), line=(T, 1)); c.map(9, 18, ['.2.', '342'], CRUST)
    lay(c, lambda n: n.map(20, 9, TANKARD, K), line=(T, 1))
    lay(c, lambda n: n.map(12, 23, BOWL, K), line=(T, 1))
    c.map(18, 25, ['hg', '.g', '.3', '.2'][:2], K); c.map(16, 12, ['ih', 'hg'], K)
    c.rect(15, 14, 18, 15, C('gilt', 1)); c.rect(15, 14, 17, 14, C('gilt', 2))
    f = candle(c, 16, 13, 4)
    return stand(c, 2, 2, flame=f)


def table_round_2():
    """A linen cloth with a mended corner, a jug of cider, the crust nobody wanted."""
    c, yy, xx, cx, y1 = piece(2, 2, 8)
    pedestal(c, cx, 28, y1)
    round_top(c, cx, 18, 15, 9.4, 8)
    cloth = poly(c.h, c.w, [(cx - 14, 17), (cx - 1, 9), (cx + 13, 17), (cx + 1, 27)])
    c.fill(cloth, 'ivory', 2); c.fill(cloth & ~move(cloth, 0, -1), 'ivory', 1); c.fill(cloth & ~move(cloth, 0, 1), 'ivory', 3)
    c.shade(cloth & (np.abs(xx - cx + (yy - 18) * .4) < .6), -1); c.map(23, 17, ['rq', 'qq'], K)
    lay(c, lambda n: n.map(10, 9, JUG, K), line=(T, 1))
    lay(c, lambda n: n.map(6, 17, CUPS, K), line=('ivory', 0)); lay(c, lambda n: n.map(22, 11, CUPS, K), line=('ivory', 0))
    lay(c, lambda n: n.map(14, 20, DISH, K), line=('ivory', 0)); c.map(16, 20, ['.3.', '432'], CRUST); c.map(12, 22, ['h.', 'h2'], K)
    c.rect(19, 12, 21, 12, C('gilt', 1)); f = candle(c, 19, 11, 3, 1)
    return stand(c, 2, 2, flame=f)


def trestle(c, x, y0, y1):
    """Two crossed legs and the foot they are pegged in, seen from the end."""
    leg(c, x, y0, y1, 4, T, 2)
    c.rect(x - 1, y1 - 2, x + 4, y1, C(T, 1)); c.rect(x - 1, y1 - 2, x + 3, y1 - 2, C(T, 3)); c.rect(x - 1, y1, x + 4, y1, C(T, 0))


def table_long():
    """Eight sit at it when it rains; today five have."""
    c, yy, xx, cx, y1 = piece(4, 2, 6)
    c.rect(8, 26, 59, 29, C(OAK, 0)); c.rect(8, y1 - 5, 59, y1 - 4, C(T, 1)); c.rect(8, y1 - 5, 59, y1 - 5, C(T, 2))
    trestle(c, 6, 26, y1); trestle(c, 56, 26, y1)
    top(c, 2, 7, 63, 23, 17, 3, T, 3, (12, 18))
    c.shade(ellipse(c.h, c.w, 52, 20, 3, 2) & ~ellipse(c.h, c.w, 52, 20, 2, 1.1), -1)
    for x, y in ((5, 8), (27, 17), (48, 9)):
        lay(c, lambda n: n.map(x, y, DISH, K), line=(T, 1))
    c.map(7, 9, ['.3.', '432'], CRUST); c.map(29, 18, ['s.s', '.r.'], K)
    lay(c, lambda n: n.map(12, 17, BOWL, K), line=(T, 1)); lay(c, lambda n: n.map(39, 18, BOWL, K), line=(T, 1))
    lay(c, lambda n: n.map(27, 8, LOAF, CRUST), line=(T, 1)); c.map(39, 13, ['iiih23'], K)
    lay(c, lambda n: n.map(57, 6, TANKARD, K), line=(T, 1)); lay(c, lambda n: n.map(4, 15, TANKARD, K), line=(T, 1)); lay(c, lambda n: n.map(52, 13, CUPS, K), line=(T, 1))
    lay(c, lambda n: n.map(14, 6, JUG, K), line=(T, 1))
    for x in (22, 44):
        c.rect(x - 2, 13, x + 2, 14, C('gilt', 1)); c.rect(x - 2, 13, x + 1, 13, C('gilt', 2))
    f, g = candle(c, 22, 12, 4), candle(c, 44, 12, 5, 2)
    return stand(c, 4, 2, flame=f, flame2=g)


def table_council():
    """The valley, drawn by people who walked it; stones on its corners, a dagger where the road stops."""
    c, yy, xx, cx, y1 = piece(5, 3, 10)
    c.rect(7, 46, 76, 50, C(OAK, 0))
    for x in (4, 74):
        leg(c, x, 44, y1, 5, OAK, 2); c.rect(x - 1, y1 - 3, x + 5, y1, C(OAK, 1)); c.rect(x - 1, y1 - 3, x + 4, y1 - 3, C(OAK, 3)); c.rect(x, 50, x + 4, 50, C(OAK, 4)); c.rect(x, 51, x + 4, 51, C(OAK, 0))
    c.rect(9, y1 - 5, 73, y1 - 3, C(OAK, 1)); c.rect(9, y1 - 5, 73, y1 - 5, C(OAK, 2))
    top(c, 2, 11, 79, 42, 29, 4, OAK, 3, (18, 26, 34))
    sheet = (xx >= 20) & (xx <= 60) & (yy >= 15) & (yy <= 37) & ~((xx < 23) & (yy > 35)) & ~((xx > 58) & (yy < 17))
    n = noise(c.h, c.w, 9, 12, 5)
    c.fill(sheet, 'ivory', np.where(n > .36, 3, 2)); c.fill(sheet & ~move(sheet, 0, -1), 'ivory', 1); c.fill(sheet & ~move(sheet, -1, 0), 'ivory', 1)
    c.fill(sheet & ((xx == 33) | (xx == 47)), 'ivory', 2)
    river = [(26, 17), (28, 21), (34, 23), (37, 28), (45, 30), (52, 35)]
    for a, b in zip(river, river[1:]):
        c.line(*a, *b, C('tar', 3))
    for x, y in ((40, 19), (44, 17), (48, 20), (52, 18), (43, 22)):          # the mountain
        c.map(x, y, ['..h..', '.h.h.', 'h...h'], {'h': C('hide', 1)})
    for x, y in ((24, 27), (27, 30), (23, 31), (29, 26)):
        c.map(x, y, ['mm', '.m'], {'m': C('moss', 2)})
    c.map(33, 27, ['rr', 'rr'], {'r': C('wine', 2)}); c.map(50, 27, ['rr', 'rr'], {'r': C('wine', 2)})
    for i, x in enumerate(range(36, 50, 3)):
        c.dot(x, 25 + i % 2, C('hide', 2)); c.dot(x + 1, 25 + i % 2, C('hide', 2))
    lay(c, lambda n: n.map(20, 33, ['.cdd.', 'ccccb', '.bbb.'], {'b': C(S, 1), 'c': C(S, 2), 'd': C(S, 3)}), line=(OAK, 0)); lay(c, lambda n: n.map(56, 14, ['.dd.', 'dccb', '.bb.'], {'b': C(S, 1), 'c': C(S, 2), 'd': C(S, 3)}), line=(OAK, 0))
    lay(c, lambda n: n.map(53, 23, ['...8', '..77', '.h..', 'g...'], K), line=('ivory', 1))
    c.map(5, 27, ['.sssss.sssss', 'srqqrsrqqqrs', 'srrrrsrrqrrs', 'srqrrqrrrrrs', 'srrqrqsqqrrs', 'qrrrrqrrrrqq', '1111111111111'], {**K, '1': C('wine', 1)})      # the minutes
    lay(c, lambda n: n.map(8, 36, ['.w.', 'wvw', 'vvu'], K), line=(OAK, 0)); c.line(10, 36, 14, 31, C('ivory', 3)); c.dot(14, 30, C('ivory', 4))
    c.map(65, 30, ['.sssssss', 'srrqqrrs', 'srqqqrrs', 'srrrrWrq', '.qqqqVqq'], K); c.map(68, 22, ['sssss.', 'srrrrs', 'qqqqqq'], K)
    lay(c, lambda n: n.map(72, 14, CUPS, K), line=(OAK, 0)); lay(c, lambda n: n.map(64, 37, CUPS, K), line=(OAK, 0)); lay(c, lambda n: n.map(27, 38, CUPS, K), line=(OAK, 0))
    for x in (12, 65):
        c.rect(x - 2, 21, x + 3, 22, C('gilt', 1)); c.rect(x - 2, 21, x + 2, 21, C('gilt', 3)); c.rect(x, 19, x + 1, 20, C('gilt', 2))
    f, g = candle(c, 12, 18, 6), candle(c, 65, 18, 4, 2)
    return stand(c, 5, 3, flame=f, flame2=g)


def rush(c, x0, y0, x1, y1):
    """A seat of twisted rush, sagging, darker where its four sides meet."""
    c.rect(x0, y0, x1, y1, C('thatch', 2))
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            if (x + 2 * y) % 5 == 0 or abs((x - x0) / (x1 - x0) - (y - y0) / max(1, y1 - y0)) < .09:
                c.dot(x, y, C('thatch', 1))
    c.rect(x0, y0, x1 - 3, y0, C('thatch', 3)); c.rect(x0, y1, x1, y1, C('thatch', 1))


def chair(side):
    """Oak, three slats, a rush seat. `side`: where it looks."""
    c, yy, xx, cx, y1 = piece(1, 1, 8)
    if side in ('front', 'back'):
        for x in (5, 8, 11):                                                  # the slats
            c.rect(x, 4, x + 1, 13, C(T, 3 if side == 'back' else 2)); c.rect(x + 1, 4, x + 1, 13, C(T, 1))
        if side == 'front':
            rush(c, 4, 13, 13, 16); c.rect(3, 17, 14, 18, C(T, 2)); c.rect(3, 17, 14, 17, C(T, 3)); c.rect(3, 18, 14, 18, C(T, 1))
            c.rect(6, 21, 11, 21, C(T, 1))
            for x in (3, 13):
                leg(c, x, 18, y1, 2, T, 3); c.rect(x, 2, x + 1, 13, C(T, 3)); c.rect(x + 1, 2, x + 1, 13, C(T, 1))
        else:
            rush(c, 4, 12, 13, 15); c.rect(4, 16, 13, 17, C(T, 2)); c.rect(4, 17, 13, 17, C(T, 0)); c.rect(4, 21, 13, 21, C(T, 1))
            for x in (5, 8, 11):
                c.rect(x, 5, x + 1, 13, C(T, 3)); c.rect(x + 1, 5, x + 1, 13, C(T, 1))
            for x in (3, 13):
                leg(c, x, 2, y1, 2, T, 3); c.rect(x, 2, x, 3, C(T, 4))
        c.rect(2, 2, 15, 5, C(T, 3)); c.rect(2, 2, 14, 2, C(T, 5 if side == 'back' else 4)); c.rect(2, 5, 15, 5, C(T, 1)); c.rect(15, 3, 15, 5, C(T, 1)); c.dot(2, 2, -1); c.dot(15, 2, -1); worn(c, 2, 15, 2, 3, 4)
        return stand(c, 1, 1)
    a = 12 if side == 'left' else 3                                           # the column of its back
    for x in ((4, 12) if side == 'left' else (4, 12)):
        leg(c, x, 16, y1, 2, T, 2)
    c.rect(5, 20, 12, 20, C(T, 1))
    rush(c, 3 if side == 'left' else 5, 12, 12 if side == 'left' else 14, 15); c.rect(3, 16, 14, 17, C(T, 2)); c.rect(3, 16, 14, 16, C(T, 3)); c.rect(3, 17, 14, 17, C(T, 1))
    leg(c, a, 2, 16, 3, T, 3); c.rect(a, 1, a + 2, 3, C(T, 4)); c.rect(a + 2, 1, a + 2, 3, C(T, 2)); c.rect(a, 8, a + 2, 8, C(T, 1))
    return stand(c, 1, 1)


def stool():
    """Three legs: it stands on any floor."""
    c, yy, xx, cx, y1 = piece(1, 1, 0)
    for x, y in ((4, y1), (12, y1), (8, y1 - 2)):
        leg(c, x, 6, y, 2, T, 1 if x == 8 else 2)
    seat = ellipse(c.h, c.w, 8.5, 5.5, 6.6, 3.6)
    c.fill(move(seat, 0, 2), T, 1); c.fill(move(seat, 0, 1), T, 2); c.fill(seat, T, 3); c.fill(seat & ~move(seat, 1, 1), T, 4); c.fill(ellipse(c.h, c.w, 9, 6, 3.4, 1.2), T, 2); c.rect(6, 4, 10, 4, C(T, 4))
    return stand(c, 1, 1)


def bench():
    """A settle: its back keeps the draught off, its seat is a chest, someone's shawl is still on it."""
    c, yy, xx, cx, y1 = piece(2, 1, 10)
    slats(c, 4, 4, 29, 14, 71, T, 2, (5, 7)); c.rect(4, 5, 29, 5, C(T, 0))
    c.rect(2, 2, 31, 4, C(T, 3)); c.rect(2, 2, 31, 2, C(T, 4)); worn(c, 2, 31, 2, 9); c.rect(2, 4, 31, 4, C(T, 1))
    for x in (2, 29):
        leg(c, x, 3, y1, 3, T, 2)
    top(c, 4, 13, 29, 16, 73, 2)
    panel(c, 5, 20, 15, y1 - 2); panel(c, 18, 20, 28, y1 - 2); c.rect(16, 19, 17, y1 - 1, C(T, 2)); c.rect(17, 19, 17, y1 - 1, C(T, 1)); c.rect(5, y1 - 1, 28, y1, C(T, 1)); c.rect(5, y1, 28, y1, C(T, 0)); c.rect(5, 19, 28, 19, C(T, 1))
    for x in (2, 29):
        c.rect(x, 9, x + 2, 11, C(T, 3)); c.rect(x, 9, x + 2, 9, C(T, 5)); c.rect(x + 2, 10, x + 2, 11, C(T, 1))
    c.map(20, 3, ['.yxxxxxw.', 'yxxxxxxwv', 'yxwxxwxwv', 'yxwxxwxwv', 'yxwxxwxwv', 'yxxxxwxwv', 'zyzyzyzyx', 'yxxwxxxwv', 'yxxwxxwwv', 'xxwwxwwvv', 'yxxxxxxxwv', 'xxwwwwwwvv', '.w.v.w.v'], K)
    return stand(c, 2, 1)


# ---- small pieces


def nightstand():
    """A drawer that sticks, a candle for reading, the book."""
    c, yy, xx, cx, y1 = piece(1, 1, 10)
    c.rect(3, 17, 14, y1 - 2, C(T, 2)); c.rect(3, 17, 3, y1 - 2, C(T, 3)); c.rect(14, 17, 14, y1 - 2, C(T, 1))
    panel(c, 5, 19, 12, 22); c.rect(8, 20, 9, 21, C('gilt', 2)); c.dot(9, 21, C('gilt', 0))
    for x in (3, 13):
        leg(c, x, y1 - 3, y1, 2)
    top(c, 2, 11, 15, 15, 5, 2)
    lying(c, 8, 13, (5, 5), 4)
    c.map(3, 13, ['.8887', '87776'], K)
    f = candle(c, 5, 12, 4)
    return stand(c, 1, 1, flame=f)


def leaves(c, m, seed, ramp='moss', every=5, long=3):
    """A crown leaf by leaf: dark ones first, those that see the light last."""
    g, (ys, xs) = rng(seed), np.nonzero(m)
    x0, x1, y0, y1 = xs.min(), xs.max(), ys.min(), ys.max()
    c.fill(m, ramp, 0)
    for k in range(3):
        pick = g.permutation(len(xs))[:len(xs) // every]
        for i in pick:
            x, y = int(xs[i]), int(ys[i])
            light = 1.25 - ((x - x0) / (x1 - x0 + 1) * .55 + (y - y0) / (y1 - y0 + 1) * .75)
            if light < k * .3 + .05:
                continue
            way = 1 if g.random() < .5 else -1
            for j in range(long):
                c.dot(x + way * j, y - (j > 0), C(ramp, 1 + k + (light > .75 and j == 0)))


def plant_1():
    """A bay tree in a crock: she has it from her mother."""
    c, yy, xx, cx, y1 = piece(1, 1, 14, 2)
    c.rect(10, 15, 11, 22, C('hide', 2)); c.rect(10, 15, 10, 22, C('hide', 3))
    crown = ellipse(c.h, c.w, 10.5, 9, 6.6, 6.4) | ellipse(c.h, c.w, 7, 11.5, 4.2, 3.8) | ellipse(c.h, c.w, 14.5, 11, 3.8, 4) | ellipse(c.h, c.w, 11, 5, 3.6, 3.4)
    leaves(c, crown, 4, 'moss', 5, 2)
    c.rect(5, 21, 16, y1, C('tan', 1)); c.rect(5, 21, 16, 22, C('tan', 2)); c.rect(6, 21, 15, 21, C('soil', 1)); c.rect(5, 22, 5, y1 - 1, C('tan', 2)); c.rect(5, 23, 16, 23, C('tan', 0)); c.rect(14, 24, 16, y1, C('tan', 0)); c.rect(5, y1, 5, y1, -1); c.rect(16, y1, 16, y1, -1); c.rect(7, 26, 12, 26, C('tan', 2))
    return stand(c, 1, 1)


def plant_2():
    """Sage and chives in a chipped pot, cut every morning."""
    c, yy, xx, cx, y1 = piece(1, 1, 5)
    m = poly(c.h, c.w, [(3, 7), (6, 3), (9, 5), (13, 3), (15, 8), (13, 12), (5, 12)])
    leaves(c, m, 9, 'moss', 4, 2)
    for x, y, lean in ((5, 1, -1), (7, 2, 0), (10, 1, 0), (12, 2, 1), (14, 4, 1)):
        c.line(x, y, x - lean * 2, 11, C('moss', 3)); c.dot(x, y, C('khaki', 4))
    c.rect(4, 11, 13, y1, C('hide', 2)); c.rect(4, 11, 13, 12, C('hide', 3)); c.rect(5, 11, 12, 11, C('soil', 1)); c.rect(4, 13, 13, 13, C('hide', 0)); c.rect(4, 13, 4, y1 - 1, C('hide', 3)); c.rect(12, 14, 13, y1, C('hide', 1)); c.map(10, 12, ['1', '1'], {'1': C('hide', 0)}); c.dot(4, y1, -1); c.dot(13, y1, -1)
    return stand(c, 1, 1)


LOG = ['.1111.', '144432', '143341', '143431', '244331', '.1111.']
SPLIT = ['..443..', '.44333.', '4433332', '1122211', '.11111.']


def log_basket():
    """Beech, split last autumn: the ends show how dry it is."""
    c, yy, xx, cx, y1 = piece(1, 1, 4)
    ring = {q: C('hide', int(q)) for q in '1234'}
    for x, y, log in ((8, 1, SPLIT), (3, 2, LOG), (6, 5, SPLIT), (10, 5, LOG)):
        lay(c, lambda n: n.map(x, y, log, ring), line=('cocoa', 0))
    c.rect(2, 10, 15, y1, C('hide', 1))
    for j, y in enumerate(range(10, y1 + 1, 2)):                              # willow, over one and under one
        for x in range(2, 16, 4):
            a = x + (j % 2) * 2
            c.rect(a, y, min(15, a + 2), y, C('hide', 3 - (x > 9))); c.rect(a, y + 1, min(15, a + 2), min(y1, y + 1), C('hide', 2))
    c.rect(2, 9, 15, 10, C('hide', 3)); c.rect(2, 9, 12, 9, C('hide', 4)); c.rect(2, 11, 15, 11, C('hide', 0)); c.rect(15, 11, 15, y1, C('hide', 0)); c.rect(3, y1, 14, y1, C('hide', 0)); c.dot(2, y1, -1); c.dot(15, y1, -1)
    return stand(c, 1, 1)


def strongbox():
    """Iron on oak on iron. There are two keys, and two people who do not speak."""
    c, yy, xx, cx, y1 = piece(1, 1, 0)
    top(c, 2, 2, 15, 5, 3, 1, OAK, 3); c.rect(2, 7, 15, y1, C(OAK, 2)); strokes(c, 3, 8, 14, y1 - 1, 3, 24, (4, 9), .2); c.rect(2, 7, 15, 7, C(OAK, 0))
    for x in (3, 12):
        c.rect(x, 2, x + 2, y1, C(IRON, 2)); c.rect(x, 2, x, y1, C(IRON, 4)); c.rect(x + 2, 2, x + 2, y1, C(IRON, 0))
        c.dot(x + 1, 3, C(IRON, 4)); c.dot(x + 1, 9, C(IRON, 4)); c.dot(x + 1, y1 - 2, C(IRON, 4))
    c.rect(2, y1, 15, y1, C(IRON, 1)); c.map(7, 6, ['ddcb', 'dccb', 'c0cb', 'c0cb', 'bbba'], {**K, '0': INK})
    return stand(c, 1, 1)


def bag(c, x0, y0, x1, y1, t=3):
    """A sack of meal: sackcloth, slumped to one side, its neck tied with what was at hand."""
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    mid, half = (x0 + x1) / 2, (x1 - x0) / 2
    m = (yy >= y0 + 3) & (yy <= y1) & (np.abs(xx - mid) <= half * np.clip(.62 + (yy - y0 - 3) / (y1 - y0) * .62, 0, 1)) & ~((yy == y1) & ((xx == x0) | (xx == x1)))
    c.fill(m, 'hide', t); c.fill(m & (xx > mid + half * .35), 'hide', t - 1); c.fill(m & (xx < mid - half * .4) & (yy < y1 - 2), 'hide', t + 1); c.fill(m & (yy >= y1 - 1), 'hide', t - 1)
    n = int(mid)
    c.rect(n - 1, y0, n + 2, y0 + 1, C('hide', t + 1)); c.dot(n + 2, y0, C('hide', t)); c.rect(n - 1, y0 + 2, n + 1, y0 + 2, C('boot', 1)); c.rect(n, y0 + 4, n, y0 + 7, C('hide', t - 1)); c.rect(n + 2, y0 + 3, n + 2, y0 + 5, C('hide', t - 1))


def sacks_in():
    """Barley, two of them, and a third half empty."""
    c, yy, xx, cx, y1 = piece(2, 1, 6)
    lay(c, lambda n: bag(n, 9, 1, 22, y1 - 3)); lay(c, lambda n: bag(n, 2, 6, 15, y1)); lay(c, lambda n: bag(n, 18, 10, 30, y1, 2))
    c.map(6, 14, ['r.r.', '.rr.', 'r.r.'], {'r': C('hide', 2)})
    return stand(c, 2, 1)


def chest_in():
    """An oak chest under a barrel lid, black iron, no paint: it has been in the same corner for three owners."""
    c, yy, xx, cx, y1 = piece(1, 1, 3, 1)
    lid = (yy >= 2) & (yy <= 9) & (xx >= 2) & (xx <= 17) & ~((yy == 2) & ((xx < 4) | (xx > 15))) & ~((yy == 3) & ((xx < 3) | (xx > 16)))
    c.fill(lid, OAK, 3); c.fill(lid & (yy < 5), OAK, 4); c.fill(lid & (yy > 7), OAK, 2); strokes(c, 3, 3, 16, 8, 5, 24, (5, 12), .3)
    c.rect(2, 10, 17, y1, C(OAK, 2)); c.rect(2, 10, 17, 10, C(OAK, 0)); c.rect(17, 11, 17, y1, C(OAK, 1)); c.rect(2, y1, 17, y1, C(OAK, 0)); strokes(c, 3, 11, 16, y1 - 1, 6, 24, (4, 10), .2)
    for x in (3, 14):
        c.rect(x, 2, x + 1, y1, C(IRON, 2)); c.rect(x, 3, x, y1 - 1, C(IRON, 4)); c.dot(x, 6, C(IRON, 1)); c.dot(x, 13, C(IRON, 1))
    c.map(8, 8, ['dddc', 'dkkb', 'cckb', '.bb.'], K)
    return stand(c, 1, 1)


def chart_roll(c, x, y, n=11, t=2):
    """A rolled chart lying on what is under it."""
    c.rect(x, y, x + n, y + 1, C('ivory', t)); c.rect(x, y, x + n, y, C('ivory', t + 1)); c.rect(x + n, y, x + n, y + 1, C('hide', 2)); c.dot(x + n // 2, y, C('wine', 2)); c.dot(x + n // 2, y + 1, C('wine', 1))


def desk():
    """Accounts on the left, letters on the right, a mug on the letters."""
    c, yy, xx, cx, y1 = piece(2, 1, 10)
    c.rect(3, 17, 30, y1 - 2, C(OAK, 0))
    for a, b in ((2, 12), (22, 31)):
        c.rect(a, 17, b, y1 - 1, C(OAK, 2)); c.rect(a, 17, a, y1 - 1, C(OAK, 3)); c.rect(b, 17, b, y1 - 1, C(OAK, 1)); c.rect(a, y1, b, y1, C(OAK, 0))
        for y in (18, 22):
            panel(c, a + 2, y, b - 2, y + 2, OAK, 2); c.rect((a + b) // 2, y + 1, (a + b) // 2 + 1, y + 1, C('gilt', 2))
    top(c, 2, 10, 31, 15, 23, 2, OAK, 3)
    c.map(6, 10, ['.ssssssssss', 'srrqrrsrqrs', 'srqrrqrrrrs', 'qqqqqqqqqqq'], K)
    c.map(19, 8, ['.w.', 'wvw', 'vvu'], K); c.line(20, 9, 22, 7, C('ivory', 2)); c.dot(23, 6, C('ivory', 3))
    c.map(22, 12, ['sssss', 'rqqrs', 'qqqqq'], K)
    c.rect(27, 12, 30, 13, C('gilt', 1)); c.rect(27, 12, 29, 12, C('gilt', 2)); f = candle(c, 28, 11, 3)
    return stand(c, 2, 1, flame=f)


def desk_small():
    """The right hand's: deal, one drawer, its short leg stood on a law. The ink has dried; the ruler is the mayor's."""
    c, yy, xx, cx, y1 = piece(2, 1, 8)
    c.rect(6, 15, 27, 20, C(OAK, 0)); leg(c, 4, 15, y1, 3, OAK, 3); leg(c, 26, 15, y1 - 3, 3, OAK, 2)
    c.rect(24, y1 - 2, 31, y1, C('wine', 2)); c.rect(24, y1 - 2, 31, y1 - 2, C('wine', 3)); c.rect(25, y1 - 1, 31, y1 - 1, C('ivory', 3)); c.rect(24, y1, 31, y1, C('wine', 1))
    panel(c, 10, 15, 22, 20, OAK, 2); c.rect(15, 17, 17, 17, C('gilt', 3)); c.rect(15, 18, 17, 18, C('gilt', 1))
    top(c, 2, 7, 30, 12, 31, 2, OAK, 4)
    c.map(6, 7, ['.sssssss', 'srrqrrrs', 'srqrrqs.', 'ssssss..'], K)
    c.rect(15, 11, 23, 11, C('thatch', 4)); c.rect(15, 12, 23, 12, C('thatch', 2))
    for x in (17, 19, 21):
        c.dot(x, 11, C('thatch', 1))
    c.map(18, 7, ['.w.', 'wvw', 'vvu'], K); c.line(19, 7, 22, 3, C('ivory', 3)); c.dot(22, 3, C('ivory', 4))
    c.rect(25, 10, 29, 10, C('gilt', 2)); f = candle(c, 26, 9, 2)
    return stand(c, 2, 1, flame=f)


def named(name):
    """What the mayor gave with a name, on a nail at home (named.py)."""
    draw, w, h = GIVEN[name]
    wide = 1 + (w > 14)
    c = Cel(wide * 16 + 2, 34)
    x, y = (c.w - w) // 2, (11 if h < 20 else 6)
    draw(c, x, y)
    c.rect(c.w // 2 - 1, y - 2, c.w // 2, y - 2, C(IRON, 4)); c.rect(c.w // 2 - 1, y - 1, c.w // 2, y - 1, C(IRON, 2))
    return hang(c, wide)


def named_two():
    """The first two on one nail's width of wall, where a hut has no more."""
    c = Cel(18, 34)
    GIVEN['page'][0](c, 1, 9); c.dot(6, 9, C(IRON, 2)); c.dot(6, 8, C(IRON, 4))
    GIVEN['key'][0](c, 9, 15)
    c.rect(12, 13, 13, 13, C(IRON, 4)); c.rect(12, 14, 13, 14, C(IRON, 2))
    return hang(c, 1)


def named_three():
    """All three together, for as long as the hero lives there: the page, and the key and the whistle under it."""
    c = Cel(22, 34)
    GIVEN['page'][0](c, 5, 4); c.rect(10, 2, 11, 2, C(IRON, 4)); c.rect(10, 3, 11, 3, C(IRON, 2))
    for x, draw in ((1, 'key'), (11, 'whistle')):
        GIVEN[draw][0](c, x, 19)
        mid = x + GIVEN[draw][1] // 2
        c.rect(mid, 17, mid + 1, 17, C(IRON, 4)); c.rect(mid, 18, mid + 1, 18, C(IRON, 2))
    return hang(c, 1)


def desk_reading():
    """Three nights of the same page: the folio, the brass ring she measures with, tallow on everything."""
    c, yy, xx, cx, y1 = piece(3, 2, 10)
    c.rect(6, 31, 43, 34, C(OAK, 0)); c.rect(6, y1 - 5, 43, y1 - 4, C(OAK, 1)); c.rect(6, y1 - 5, 43, y1 - 5, C(OAK, 2))
    for x in (4, 42):
        leg(c, x, 30, y1, 4, OAK, 2)
    top(c, 2, 11, 47, 28, 37, 3, OAK, 3, (17, 23))
    lying(c, 5, 16, (9, 8, 9, 7), 3)
    c.map(15, 15, ['.sssssss.sssssss.', 'srqqqqrsrsqqqqrs.', 'srrrrrrsrrqrrqrss', 'srqqrqrsrsqrrqrs.', 'srrqqrrsrrqqqrrs.', 'srqqqqrsrsrrrrrs.', 'srrrrrrqrrrrrrrq.', 'qqqqqqqqqqqqqqqqq', '.1111111111111111'], {**K, '1': C('wine', 1)})
    chart_roll(c, 5, 22, 10); chart_roll(c, 7, 25, 12, 1)
    lay(c, lambda n: n.map(37, 19, ['.9988.', '9....7', '8.98.7', '8..8.7', '7....6', '.7766.'], K), line=(OAK, 1))
    c.map(26, 25, ['ssssss.', 'rqrqqrs', 'qqqqqqq'], K)
    for x, y, h, n in ((40, 16, 2, 1), (44, 17, 1, 2)):
        candle(c, x, y, h, n)
    c.rect(33, 14, 38, 15, C('ivory', 2)); c.rect(33, 15, 37, 15, C('ivory', 1)); f = candle(c, 35, 13, 4)
    return stand(c, 3, 2, flame=f)


def globe():
    """The world as they thought it was: the south is mostly brown varnish."""
    c, yy, xx, cx, y1 = piece(1, 1, 10)
    c.rect(4, y1 - 1, 13, y1, C(OAK, 2)); c.rect(4, y1 - 1, 13, y1 - 1, C(OAK, 4)); c.rect(4, y1, 13, y1, C(OAK, 0)); c.rect(7, 17, 10, y1 - 2, C(OAK, 2)); c.rect(7, 17, 7, y1 - 2, C(OAK, 3)); c.rect(10, 17, 10, y1 - 2, C(OAK, 0)); c.rect(6, 20, 11, 20, C(OAK, 3))
    world = ball(c, 8.5, 9, 6.4, 6.4, 'tar', (4, 3, 2, 1))
    land = world & (noise(c.h, c.w, 5, 12, 4) > .56)
    q = np.hypot((xx - 8.5) / 6.4 + .42, (yy - 9) / 6.4 + .5)
    c.fill(land, 'khaki', np.select([q < .5, q < .98, q < 1.3], (4, 3, 2), 1))
    for x, y in arc(8.5, 9, 7.4, 100, 285, 40):
        c.dot(int(round(x)), int(round(y)), C('gilt', 2 if y < 9 else 1))
    c.rect(1, 10, 3, 10, C(OAK, 3)); c.rect(14, 10, 15, 10, C(OAK, 2)); c.rect(8, 16, 9, 16, C('gilt', 2))
    return stand(c, 1, 1)


# ---- the forge


def tub(c, x0, x1, y0, y1, seed):
    """Staves held by two hoops, water in it."""
    slats(c, x0, y0 + 3, x1, y1, seed, 'hide', 2, (3, 4)); c.rect(x1 - 1, y0 + 3, x1, y1, C('hide', 1)); c.rect(x0, y0, x1, y0 + 3, C('hide', 3)); c.rect(x0, y0, x1, y0, C('hide', 4))
    c.rect(x0 + 2, y0 + 1, x1 - 2, y0 + 3, C('tar', 1)); c.rect(x0 + 2, y0 + 1, x1 - 2, y0 + 1, C('tar', 0)); c.rect(x0 + 3, y0 + 3, x0 + 7, y0 + 3, C('tar', 3)); c.rect(x0, y0 + 4, x1, y0 + 4, C('hide', 3)); c.rect(x0, y0 + 5, x1, y0 + 5, C('hide', 0))
    for y in (y0 + 7, y1 - 2):
        c.rect(x0, y, x1, y, C(IRON, 3)); c.rect(x0, y, x0 + 3, y, C(IRON, 4)); c.rect(x1 - 3, y, x1, y, C(IRON, 1)); c.rect(x0, y + 1, x1, y + 1, C('hide', 0))


def quench_tub():
    """Black water: every blade of the valley has hissed in it once."""
    c, yy, xx, cx, y1 = piece(1, 1, 6)
    tub(c, 2, 15, 6, y1, 13)
    lay(c, lambda n: (n.line(8, 8, 12, 1, C(IRON, 3)), n.line(9, 8, 14, 2, C(IRON, 2)), n.dot(12, 1, C(IRON, 4))), line=('hide', 0))
    return stand(c, 1, 1)


def bellows():
    """Ox hide on two boards; the handle has the shape of one hand."""
    c, yy, xx, cx, y1 = piece(1, 1, 7, 1)
    for x in (4, 14):
        leg(c, x, 8, y1, 2, T, 2)
    c.rect(4, y1 - 3, 15, y1 - 2, C(T, 1)); c.rect(4, y1 - 3, 15, y1 - 3, C(T, 2))
    bag = poly(c.h, c.w, [(3, 10), (15, 6), (16, 17), (3, 14)])
    c.fill(bag, 'boot', 2)
    for x in (6, 10, 14):                                                     # pleats
        c.fill(bag & (xx == x), 'boot', 1); c.fill(bag & (xx == x + 1), 'boot', 3)
    c.line(2, 9, 16, 5, C('hide', 4)); c.line(2, 10, 16, 6, C('hide', 2)); c.line(2, 14, 16, 17, C('hide', 3)); c.line(2, 15, 16, 18, C('hide', 1))
    for x, y in ((5, 9), (9, 8), (13, 7)):
        c.dot(x, y, C('gilt', 2))
    c.rect(1, 11, 3, 13, C(IRON, 2)); c.rect(1, 11, 3, 11, C(IRON, 4)); c.rect(15, 3, 17, 4, C('hide', 4)); c.rect(16, 5, 17, 5, C('hide', 2)); c.rect(17, 1, 18, 3, C('hide', 3))
    c.shade(bag & (yy > 13), -1)
    return stand(c, 1, 1)


def anvil_in():
    """Worn bright where the hammer falls, on the foot of an oak that was already old when they cut it."""
    c, yy, xx, cx, y1 = piece(1, 1, 5, 2)
    c.rect(5, 11, 16, y1, C('boot', 2)); c.rect(5, 11, 6, y1, C('boot', 3)); c.rect(14, 11, 16, y1, C('boot', 1)); c.rect(9, 13, 9, y1 - 1, C('boot', 1)); c.rect(12, 15, 12, y1, C('boot', 1))
    c.rect(4, y1 - 1, 17, y1, C('boot', 1)); c.rect(4, y1 - 1, 8, y1 - 1, C('boot', 3)); c.rect(5, 9, 16, 11, C('hide', 3)); c.rect(5, 11, 16, 11, C('hide', 1)); c.rect(5, 9, 5, 10, C('hide', 4))
    c.rect(5, 15, 16, 16, C(IRON, 2)); c.rect(5, 15, 9, 15, C(IRON, 4)); c.rect(5, 17, 16, 17, C('boot', 0))
    c.map(1, 2, ['.......yyyyyyyyyyyx', 'deeyyxxxxxxxxxxxxxw', '.ddddddddddddddddcb', '...cccccccccccccbb.', '.......ccccccb.....', '.......dcccbb......', '......dcccccbb.....', '.....dccccccccb....'], K)
    lay(c, lambda n: n.map(11, 0, ['ddc....', 'dcc2344', '.bb....'], K), line=(IRON, 0))
    return stand(c, 1, 1)


SWORD = ['..i..', '..ih.', '..ih.', '..ih.', '..ih.', '..ih.', '..ih.', '..ih.', '..ih.', '..hg.', '87776', '..2..', '..1..', '..8..']
AXE = ['.hhc..', 'ihgcg.', 'ihgcgg', 'ihgcg.', '.hhc..', '...2..', '...2..', '...2..', '...2..', '...2..', '...2..', '...1..']
HAMMER = ['dddcc', 'dcccb', '..2..', '..2..', '..2..', '..2..', '..1..', '..1..']
SPEAR = ['.i.', 'ihg', 'ihg', 'ihg', '.h.', '.c.'] + ['.3.'] * 9 + ['.2.'] * 8
BILL = ['...i', '..ih', 'iihh', 'hhhg', '.hgg', '..ig', '...c'] + ['...3'] * 9 + ['...2'] * 7
SHIELD = ['....ddcc....', '..dd331bcc..', '.d3322132cb.', '.d3322132cb.', 'd332dddc22cb', 'd332decc12cb', 'c332dccb12bb', 'c322cbbb12bb', '.c2322121bb.', '.c2321121ba.', '..cc221bba..', '....bbba....']
HIDES = {**STEEL, '1': C('hide', 1), '2': C('hide', 2), '3': C('hide', 3), '4': C('hide', 4)}


def rack(c, x0, x1, y):
    """A board on the wall with its pegs."""
    c.rect(x0, y, x1, y + 2, C(OAK, 2)); c.rect(x0, y, x1, y, C(OAK, 4)); c.rect(x0, y + 2, x1, y + 2, C(OAK, 0)); worn(c, x0, x1, y, x0 + y)
    for x in range(x0 + 3, x1 - 1, 7):
        c.dot(x, y + 1, C(IRON, 4)); c.dot(x, y + 2, C(IRON, 1))


def weapon_wall():
    """Finished, not yet fetched. One of them is a ladle; it was the hardest to make."""
    c = Cel(50, 34)
    rack(c, 2, 47, 8)
    for x, thing in ((4, SWORD), (10, [r.replace('7', 'd').replace('8', 'e').replace('6', 'b') for r in SWORD]), (17, AXE)):
        lay(c, lambda n: n.map(x, 10, thing, STEEL), line=(OAK, 0))
    lay(c, lambda n: n.map(25, 11, SHIELD, HIDES))
    lay(c, lambda n: n.map(39, 10, LADLE, K), line=(OAK, 0)); lay(c, lambda n: n.map(43, 10, ['..c.', '..c.', '.dcb', 'd..b', 'd..b', 'c..b', '.d.b', '..b.'], K), line=(OAK, 0))
    return hang(c, 3)


def tool_wall():
    """Every tool has its nail, and its shadow in soot where it always hangs."""
    c = Cel(34, 34)
    rack(c, 2, 31, 8)
    for x, thing in ((3, HAMMER), (9, ['.dc..', '.dc..', 'd..b.', 'd..b.', '.db..', '.dc..', 'd..b.', 'd..b.', 'd..b.', 'd..b.', 'd..b.', '.d.b.']), (15, ['cccb', 'dcbb', '.2..', '.2..', '.2..', '.1..']), (21, ['.d.', '.d.', '.c.', '.c.', '.c.', '.b.', '.2.', '.3.', '.2.', '.1.']), (25, ['.dcb.', 'd...b', 'd...b', 'c...b', 'dc.cb', 'c...b'])):
        lay(c, lambda n: n.map(x, 10, thing, K), line=(OAK, 0))
    lay(c, lambda n: n.map(25, 18, ['.dcb.', 'd...b', 'd...b', 'c...b', 'dc.cb', 'c...b'], K), line=(OAK, 0))
    return hang(c, 2)


def arms_wall():
    """Spears for a watch of six; there are four of them left, and one bill."""
    c = Cel(50, 34)
    for x, thing in ((4, SPEAR), (11, SPEAR), (18, BILL), (38, SPEAR), (45, SPEAR)):
        lay(c, lambda n: n.map(x - 1, 7, thing, HIDES), line=(OAK, 0))
    rack(c, 2, 47, 24)
    c.rect(2, 14, 47, 15, C(OAK, 2)); c.rect(2, 14, 47, 14, C(OAK, 3)); c.rect(2, 16, 47, 16, C(OAK, 0))
    for x in (4, 11, 21, 38, 45):
        c.dot(x - 1, 14, C(IRON, 4)); c.dot(x + 1, 14, C(IRON, 2)); c.rect(x, 15, x, 15, C(IRON, 3))
    lay(c, lambda n: n.map(25, 10, SHIELD, HIDES))
    return hang(c, 3)


def arms_rail():
    """Three swords, one with no hilt; a mail shirt."""
    c = Cel(34, 34)
    rack(c, 2, 31, 8)
    for x, rows in ((3, SWORD), (9, SWORD[:10] + ['..c..', '..c..'])):
        lay(c, lambda n: n.map(x, 10, rows, STEEL), line=(OAK, 0))
    mail = poly(c.h, c.w, [(17, 11), (21, 10), (26, 10), (30, 11), (31, 16), (28, 16), (28, 26), (19, 26), (19, 16), (16, 16)])
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    lay(c, lambda n: n.fill(mail, 'soot', np.where((xx + yy) % 2 == 0, 4, 3) - (xx > 25) - (yy > 22)))
    c.rect(22, 10, 25, 11, C(IRON, 0)); c.rect(19, 19, 28, 20, C('boot', 2)); c.rect(19, 19, 28, 19, C('boot', 3)); c.rect(23, 19, 24, 20, C('gilt', 2))
    return hang(c, 2)


def armour_stand():
    """A captain's harness on a cross of oak, its dents hammered out and its straps new."""
    c, yy, xx, cx, y1 = piece(1, 1, 15, 1)
    c.rect(9, 24, 10, y1 - 1, C(OAK, 2)); c.rect(9, 24, 9, y1 - 1, C(OAK, 3)); c.rect(4, y1 - 1, 15, y1, C(OAK, 1)); c.rect(4, y1 - 1, 15, y1 - 1, C(OAK, 3))
    c.map(3, 1, [
        '......hhgg......', '.....hihggf.....', '....hiihggff....', '....hihhggff....', '....kkkkkkkk....', '....hihkkgff....', '....hihhggff....', '.....hhkgff.....', '......ffff......',
        '..iihh2332hggf..', '.ihhhghhhggfgff.', 'ihhggihhiggfgggf', 'hhgg.ihhigggfggf', 'hgg..ihhiggg.gff', '.gf..ihhiggf.ff.', '.hg..hihiggf.gf.', '.hg..hhhigff.gf.', '.gf..1311131.ff.', '.....hgghgff....', '....ihgghggff...', '....hggfhggff...', '....hgf..hgff...', '....2g....gf2...'], {**STEEL, '1': C('boot', 1), '2': C('boot', 2), '3': C('gilt', 1)})
    return stand(c, 1, 1)


def armour_stand_2():
    """A sergeant's: a kettle hat, a padded coat, a breastplate that was somebody else's first."""
    c, yy, xx, cx, y1 = piece(1, 1, 15, 1)
    c.rect(9, 24, 10, y1 - 1, C(OAK, 2)); c.rect(9, 24, 9, y1 - 1, C(OAK, 3)); c.rect(4, y1 - 1, 15, y1, C(OAK, 1)); c.rect(4, y1 - 1, 15, y1 - 1, C(OAK, 3))
    c.map(3, 2, [
        '.....ihhg.......', '....ihhhgg......', '....ihhhgg......', '..iihhhhhggff...', '...ggggffffff...', '......22........', '......32........', '......21........',
        '..3322211122211.', '.332.hhhhgg.2111', '.332ihhhhggf2111', '.321ihhhhggf2.11', '.321ihhhhggf2.10', '..2.ihhhhggf..1.', '....hhhhgggf....', '....11117111....', '....33232221....', '....33232221....', '...332322211....', '...3323222110...', '...2.2.11.1.0...'],
        {**STEEL, '0': C('boot', 0), '1': C('hide', 1), '2': C('hide', 2), '3': C('hide', 3), '7': C('gilt', 1)})
    return stand(c, 1, 1)


def dummy():
    """Sacking over straw on an oak post. It has been killed about four thousand times."""
    c, yy, xx, cx, y1 = piece(1, 1, 16, 2)
    c.rect(10, 20, 11, y1 - 1, C(T, 2)); c.rect(10, 20, 10, y1 - 1, C(T, 3)); c.rect(11, 20, 11, y1, C(T, 1)); c.rect(5, y1 - 1, 16, y1, C(T, 1)); c.rect(5, y1 - 1, 16, y1 - 1, C(T, 3))
    c.rect(1, 12, 20, 13, C(T, 2)); c.rect(1, 12, 20, 12, C(T, 4)); c.rect(1, 14, 20, 14, C(T, 0))
    ball(c, 10.5, 5, 4.2, 4.6, 'hide', (4, 4, 3, 2)); c.rect(8, 9, 13, 9, C('boot', 1)); c.rect(9, 10, 12, 10, C('hide', 2))
    body = poly(c.h, c.w, [(5, 11), (16, 11), (17, 16), (15, 23), (6, 23), (4, 16)])
    c.fill(body, 'hide', 3); c.fill(body & (xx > 13), 'hide', 2); c.fill(body & (xx < 6), 'hide', 4); c.fill(body & (yy > 21), 'hide', 1)
    c.fill(body & (noise(c.h, c.w, 3, 5) > .68), 'hide', 2)
    for x, y in ((7, 23), (9, 24), (12, 24), (14, 23), (2, 13), (19, 13), (18, 15), (3, 15)):                                            # straw
        c.rect(x, y, x, y + 2, C('thatch', 4 if x < 11 else 3))
    c.line(7, 13, 12, 18, C('boot', 0)); c.line(8, 13, 13, 18, C('thatch', 3)); c.line(13, 15, 9, 21, C('boot', 0)); c.rect(5, 19, 16, 19, C('boot', 2)); c.line(9, 1, 11, 8, C('hide', 2)); c.line(12, 4, 13, 7, C('boot', 1))
    return stand(c, 1, 1)


# ---- on the walls


def frame(c, x0, y0, x1, y1, ramp='gilt', t=2):
    """A picture's frame, two wide, rubbed at the corners."""
    c.rect(x0, y0, x1, y1, C(ramp, t)); c.rect(x0, y0, x1, y0, C(ramp, t + 1)); c.rect(x0, y0, x0, y1, C(ramp, t + 1)); c.rect(x0, y1, x1, y1, C(ramp, t - 1)); c.rect(x1, y0, x1, y1, C(ramp, t - 1))
    c.rect(x0 + 2, y0 + 2, x1 - 2, y1 - 2, C('ink', 0)); c.rect(x0 + 1, y0 + 1, x1 - 1, y0 + 1, C(ramp, t - 1)); c.rect(x0 + 1, y0 + 1, x0 + 1, y1 - 1, C(ramp, t - 1))


SITTERS = {  # under old varnish: what is left is a face, a collar, a hand
    'portrait_1': ['BBBBBBBBBB', 'BBB1111BBB', 'BB112211BB', 'BB123321BB', 'BB13s321BB', 'BB133321BB', 'BB143341BB', 'BBB4444BBB', 'BBtt44uuBB', 'Bttuttuu0B', 'ttuuttuuu0', 'tuu3suuu00', 'uuu33uu000'],
    'portrait_2': ['BBBBBBBBBB', 'BBBB000BBB', 'BBB00000BB', 'BB003s300B', 'BB003320BB', 'BB003330BB', 'BBB0230BBB', 'BBBw22wBBB', 'BBwWwwWwBB', 'BwWWWWWwwB', 'BWWWWWWWwB', 'WWW3s3WWww', 'WWWWWWWwww'],
    'portrait_3': ['aaaaaabbbb', 'aaabbbbbbb', 'abbbbcbbbb', 'bbbbcdcbbb', 'bbbcddecbb', 'bbcdeeeebb', 'bcdeeffefb', 'cdeeffffff', 'deefffggff', 'ggffgggggf', 'hhgggghhgg', 'hiihhhhhhg', 'iiiihhhhhh']}
VARNISH = {
    'portrait_1': {'B': C('cocoa', 0), '0': C('jet', 0), '1': C('hide', 1), '2': C('umber', 2), '3': C('umber', 3), 's': C('umber', 4), '4': C('hide', 2), 't': C('tar', 1), 'u': C('tar', 0)},
    'portrait_2': {'B': C('cocoa', 0), '0': C('hide', 0), '2': C('umber', 2), '3': C('umber', 3), 's': C('umber', 4), 'w': C('wine', 0), 'W': C('wine', 1)},
    'portrait_3': {'a': C('hide', 3), 'b': C('hide', 2), 'c': C('tar', 3), 'd': C('tar', 4), 'e': C('tar', 2), 'f': C('tar', 1), 'g': C('moss', 1), 'h': C('moss', 0), 'i': C('hide', 1)}}


def portrait(name):
    c = Cel(18, 34)
    frame(c, 2, 7, 15, 23, 'gilt' if name != 'portrait_3' else OAK, 1 if name != 'portrait_3' else 3)
    c.map(4, 9, SITTERS[name], VARNISH[name])
    return hang(c, 1)


def banner(ramp, device, letters):
    """Heavy cloth on an iron rod, faded where the light reaches it, its foot frayed."""
    c = Cel(18, 34)
    yy, xx = np.mgrid[0:34, 0:18]
    m = (xx >= 3) & (xx <= 14) & (yy >= 8) & (yy <= 28 - np.abs(xx - 8.5) * .5 + (noise(34, 18, 2, 3) > .6))
    fold = np.array([2, 2, 3, 2, 2, 1, 2, 3, 2, 2, 1, 1])[np.clip(xx - 3, 0, 11)]
    c.fill(m, ramp, fold); c.fill(m & (yy == 8), ramp, 1); c.fill(m & ((xx == 4) | (xx == 13)), ramp, 1)
    c.map(4, 12, device, letters)
    c.shade(m & ((xx == 8) | (xx == 13)) & (yy > 9), -1)
    c.fill(m & ~move(m, 0, -1), 'gilt', 1)
    c.rect(1, 6, 16, 7, C(IRON, 2)); c.rect(1, 6, 16, 6, C(IRON, 4)); c.rect(1, 6, 2, 7, C('gilt', 2)); c.rect(15, 6, 16, 7, C('gilt', 1))
    return hang(c, 1)


def coat_pegs():
    """A cloak still wet at the hem, a hat, a satchel: somebody is in."""
    c = Cel(34, 34)
    rack(c, 2, 31, 8)
    cloak = poly(c.h, c.w, [(6, 10), (10, 10), (13, 16), (14, 29), (3, 29), (3, 17)])
    yy, xx = np.mgrid[0:34, 0:34]
    lay(c, lambda n: (n.fill(cloak, 'tar', np.array([2, 2, 2, 1, 1, 2, 2, 2, 1, 1, 1, 0])[np.clip(xx - 3, 0, 11)]), n.fill(cloak & (yy > 26), 'tar', 1), n.map(6, 10, ['yxxw', 'xvvw', '.8..'], K)))
    lay(c, lambda n: n.map(15, 10, ['...333...', '..34432..', '..33322..', '..11111..', '344333222', '.2222211.'], HIDES))
    lay(c, lambda n: (n.line(27, 10, 24, 18, C('boot', 1)), n.line(28, 10, 30, 18, C('boot', 1)), n.map(23, 18, ['33333332', '34333322', '32222221', '33373322', '33333322', '22222211'], {'1': C('boot', 1), '2': C('boot', 2), '3': C('boot', 3), '4': C('boot', 4), '7': C('gilt', 2)})))
    return hang(c, 2)


def pans():
    """Copper for sauces, iron for the rest, garlic."""
    c = Cel(34, 34)
    c.rect(2, 9, 31, 10, C(IRON, 2)); c.rect(2, 9, 31, 9, C(IRON, 4)); c.rect(2, 11, 31, 11, C(IRON, 0))
    for x in (5, 13, 20, 27):
        c.map(x, 10, ['c.', 'c.', 'cb'], K)
    copper = {q: C('copper', int(q)) for q in '12345'}
    lay(c, lambda n: n.map(2, 12, ['...3...', '...3...', '...2...', '..343..', '.45432.', '4543321', '3433221', '3332211', '.32211.', '..111..'], copper))
    lay(c, lambda n: n.map(10, 12, ['...d...', '...c...', '...c...', '...c...', '..dcc..', '.dccbb.', 'dccbbba', 'ccbbbba', 'cbbbbaa', '.bbbaa.', '..aaa..'], K))
    lay(c, lambda n: n.map(18, 12, ['..3..', '..3..', '.343.', '45321', '43321', '33211', '.211.'], copper))
    lay(c, lambda n: n.map(24, 12, ['..34..', '.3443.', '.srr..', 'srrq3.', '.rq.sr', '.srrrq', 'srrqq.', 'rrq.sr', '.q.srq', '..srrq', '..rqq.', '...3..'], HIDES))
    return hang(c, 2)


def star_chart():
    """Parchment, pinned at three corners; the fourth has let go. The circles do not quite agree."""
    c = Cel(34, 34)
    yy, xx = np.mgrid[0:34, 0:34]
    m = (xx >= 2) & (xx <= 31) & (yy >= 7) & (yy <= 26) & ~((xx > 28) & (yy > 51 - xx + 2))
    n = noise(34, 34, 8, 4, 5)
    c.fill(m, 'ivory', np.where(n > .62, 3, 2)); c.fill(m & ((yy == 26) | (xx == 31)), 'ivory', 1); c.fill(m & ((yy == 7) | (xx == 2)), 'ivory', 3)
    for cx, cy, r in ((13, 16, 8), (13, 16, 5), (21, 17, 7)):
        for x, y in arc(cx, cy, r, 0, 360, 60):
            c.dot(int(round(x)), int(round(y)), C('hide', 2) if r != 5 else C('ivory', 1))
    for pts in ([(6, 11), (9, 14), (13, 13), (16, 18), (12, 21)], [(19, 11), (23, 14), (27, 12), (25, 19)]):
        for a, b in zip(pts, pts[1:]):
            c.line(*a, *b, C('tar', 3))
        for x, y in pts:
            c.dot(x, y, C('tar', 1)); c.dot(x + 1, y, C('tar', 1))
    c.map(12, 15, ['98', '87'], K)
    for y in (22, 24):
        c.rect(20, y, 25 + y % 3, y, C('hide', 2))
    c.map(27, 23, ['...q', '..qr', '.qrp'], K)
    for x, y in ((3, 8), (30, 8), (3, 25)):
        c.dot(x, y, C(IRON, 1)); c.dot(x, y - 1, C(IRON, 4))
    return hang(c, 2)


def tally_wall():
    """Days, cut in the stone with a nail, five by five; the last count stops at three."""
    c = Cel(38, 36)
    g = rng(6)
    for j, (y, n) in enumerate(((9, 3), (15, 3), (21, 2))):                   # the oldest are filling with soot
        for k in range(n):
            x, last = 4 + k * 11 + int(g.integers(0, 2)), j == 2 and k == n - 1
            for i in range(3 if last else 4):
                a, t = y + int(g.integers(0, 2)), 4 - (j == 0)
                c.rect(x + i * 2, a, x + i * 2, a + 3, C(S, t))
            if not last:
                c.line(x - 1, y + 4, x + 7, y, C(S, 4 - (j == 0)))
    return c, {'foot': [19, 35], 'cells': [2, 0], 'hung': True}


# ---- the great rooms


def high_seat(c, x0, x1, y0, y1, ramp, t):
    """A carved seat with a tall back, its cushions worn to the thread."""
    c.rect(x0, y0 + 2, x1, y1 - 8, C(OAK, 2)); c.rect(x0 + 3, y0 + 5, x1 - 3, y1 - 14, C(ramp, t)); c.rect(x0 + 3, y0 + 5, x1 - 3, y0 + 5, C(ramp, t - 1)); c.rect(x1 - 4, y0 + 5, x1 - 3, y1 - 14, C(ramp, t - 1)); c.rect(x0 + 4, y0 + 7, x0 + 4, y1 - 16, C(ramp, t + 1))
    mid = (x0 + x1) // 2
    c.rect(mid - 3, y0, mid + 4, y0 + 1, C(OAK, 3)); c.rect(mid - 1, y0 - 1, mid + 2, y0 - 1, C(OAK, 4)); c.rect(x0, y0 + 2, x1, y0 + 2, C(OAK, 4)); worn(c, x0, x1, y0 + 2, x0); c.rect(x0 + 2, y0 + 4, x1 - 2, y0 + 4, C(OAK, 0))
    c.map(mid - 1, y0 + 1, ['.77.', '7887', '.77.'], K)
    c.rect(x0 + 2, y1 - 13, x1 - 2, y1 - 9, C(ramp, t)); c.rect(x0 + 2, y1 - 13, x1 - 2, y1 - 13, C(ramp, t + 1)); c.rect(x0 + 5, y1 - 11, x1 - 5, y1 - 11, C(ramp, t - 1)); c.rect(x0 + 2, y1 - 9, x1 - 2, y1 - 9, C(ramp, t - 1))
    c.rect(x0 + 2, y1 - 8, x1 - 2, y1 - 3, C(OAK, 1)); c.rect(x0 + 2, y1 - 8, x1 - 2, y1 - 8, C(OAK, 3)); panel(c, x0 + 5, y1 - 6, x1 - 5, y1 - 4, OAK, 2)
    for x in (x0, x1 - 2):
        leg(c, x, y0 + 3, y1, 3, OAK, 2); c.rect(x, y1 - 16, x + 2, y1 - 14, C(OAK, 3)); c.rect(x, y1 - 16, x + 2, y1 - 16, C(OAK, 4)); c.rect(x, y1 - 13, x + 2, y1 - 13, C(OAK, 0)); c.rect(x, y0 + 1, x + 1, y0 + 2, C('gilt', 1))


def thrones():
    """Two high seats on one step. The smaller one is the one that is used."""
    c, yy, xx, cx, y1 = piece(3, 2, 14)
    rubble(c, 1, y1 - 7, 48, y1, 44, 2, 7, (10, 17)); c.rect(1, y1 - 12, 48, y1 - 8, C(S, 3)); c.rect(1, y1 - 8, 48, y1 - 8, C(S, 4)); worn(c, 1, 48, y1 - 8, 3); c.rect(1, y1 - 7, 48, y1 - 7, C(S, 0))
    for x in (17, 34):
        c.rect(x, y1 - 12, x, y1 - 9, C(S, 2))
    high_seat(c, 4, 24, 3, y1 - 9, 'wine', 1); high_seat(c, 28, 45, 8, y1 - 9, 'tar', 2)
    return stand(c, 3, 2)


def treasure():
    """What was brought back over the years, and never counted."""
    c, yy, xx, cx, y1 = piece(3, 1, 10)
    heap = (yy <= y1) & (yy > y1 - 9 * np.sqrt(np.clip(1 - ((xx - 28) / 20) ** 2, 0, 1)) + (noise(c.h, c.w, 4, 3) - .5) * 4)
    n = noise(c.h, c.w, 2.2, 7, 1.4)
    c.fill(heap, 'gilt', tidy(np.where(n > .62, 2, np.where(n < .36, 0, 1)) + ((yy < y1 - 5) & (xx < 30) & (n > .7)), heap))
    c.rect(2, 12, 20, y1, C(OAK, 2)); strokes(c, 3, 13, 19, y1 - 1, 12, 26, (4, 12), .2); c.rect(2, 12, 20, 12, C(OAK, 4)); c.rect(2, y1, 20, y1, C(OAK, 0)); c.rect(20, 12, 20, y1, C(OAK, 0))
    c.rect(4, 11, 19, 12, C('gilt', 1)); c.map(4, 9, ['....788....76..', '..78888.7788876', '788777887777766'], K)
    c.rect(2, 3, 20, 8, C(OAK, 1)); c.rect(2, 3, 20, 3, C(OAK, 3)); c.rect(3, 8, 19, 8, C(OAK, 0))                                      # the lid, thrown back
    for x in (4, 16):
        c.rect(x, 3, x + 1, 8, C(IRON, 2)); c.rect(x, 12, x + 1, y1, C(IRON, 2)); c.rect(x, 12, x, y1, C(IRON, 4)); c.rect(x, 3, x, 8, C(IRON, 3))
    c.map(9, 14, ['ddcb', 'dkcb', 'bbba'], K)
    lay(c, lambda n: n.map(24, 7, ['.98..', '.87..', '..8..', '.988.', '..8..', '..7..', '.877.', '98776'], K), line=('gilt', 0))
    lay(c, lambda n: (rod(n, [(32, 21), (45, 8)], 1.4, 'ivory', 2), n.rect(44, 7, 46, 8, C('hide', 2)), n.dot(38, 15, C('wine', 2))), line=('gilt', 0))
    lay(c, lambda n: (n.line(30, 9, 34, 22, C('tar', 5)), n.line(31, 9, 35, 22, C('tar', 2)), n.map(28, 7, ['.8..', '888.', '.888'], K)), line=('gilt', 0))
    lay(c, lambda n: n.map(41, 18, ['.33..', '3443.', '34332', '33322', '.221.'], HIDES), line=('gilt', 0))
    return stand(c, 3, 1)


def telescope():
    """Brass and walnut, taller than she is; the eyepiece is the only part that shines."""
    c, yy, xx, cx, y1 = piece(2, 2, 14)
    for (x0, y0), (x, y) in (((16, 24), (16, y1 - 8)), ((15, 24), (5, y1 - 1)), ((18, 24), (28, y1 - 1))):                                # three legs
        lay(c, lambda n: rod(n, [(x0, y0), (x, y)], 1.3, OAK, 2 if x != 16 else 1), line=(OAK, 0))
        c.rect(x - 1, y, x + 1, y + 1, C(IRON, 2))
    c.line(9, 38, 24, 38, C(IRON, 2)); c.rect(14, 21, 19, 25, C('gilt', 1)); c.rect(14, 21, 18, 21, C('gilt', 3)); c.rect(14, 25, 19, 25, C('gilt', 0))
    tube = [(6, 28), (13, 21), (27, 7)]
    lay(c, lambda n: (rod(n, [tube[0], tube[1]], 1.8, 'gilt', 2), rod(n, [tube[1], tube[2]], 3.0, OAK, 2), rod(n, [(12, 22), (13, 21)], 3.2, 'gilt', 1), rod(n, [(19, 15), (20, 14)], 3.4, 'gilt', 1), rod(n, [(26, 8), (28, 6)], 3.6, 'gilt', 1)), line=('gilt', 0))
    c.line(12, 19, 24, 7, C(OAK, 4)); c.rect(5, 28, 7, 30, C('gilt', 1)); c.rect(5, 28, 6, 28, C('gilt', 4)); c.line(25, 3, 31, 9, C('gilt', 3)); c.line(27, 4, 30, 7, C('tar', 3))
    c.rect(20, 24, 22, 27, C('gilt', 1)); c.rect(20, 24, 21, 24, C('gilt', 2))
    return stand(c, 2, 2)


def dragon_chain():
    """Links as thick as an arm, and the collar, open. The stone it is set in has worn smooth on one side."""
    c, yy, xx, cx, y1 = piece(2, 1, 6, 1)
    rubble(c, 23, 8, 35, y1, 15, 3, 8, (12, 14), 1); c.rect(23, 7, 35, 8, C(S, 4)); c.rect(23, 9, 23, y1 - 1, C(S, 4)); c.rect(35, 8, 35, y1, C(S, 1)); c.rect(23, y1, 35, y1, C(S, 1)); c.shade((xx > 29) & (yy > 15), -1)
    lay(c, lambda n: n.map(26, 10, ['.dddc.', 'dc..cb', 'd....b', 'c....b', 'cb..ba', '.cbba.'], K))
    for x, y in ((21, 15), (16, 17), (11, 16)):                               # links, one flat and one on edge
        lay(c, lambda n: n.map(x, y, ['.ddccc.', 'dc...cb', 'cb...ba', '.bbbba.'], K))
        c.dot(x + 1, y + 2, C('rust', 2)); c.dot(x + 4, y + 3, C('rust', 1))
    lay(c, lambda n: n.map(2, 9, ['...dddccc....', '.ddeeddcccb..', '.dd......ccb.', 'dd........cb.', 'dc........bb.', 'dc.........b.', 'cc...........', 'ccb........dc', '.cbb.....dccb', '..cbbbccccbb.', '....bbbbbb...'], K))
    for x, y in ((4, 18), (9, 18), (3, 13)):
        c.dot(x, y, C('rust', 2)); c.dot(x + 1, y, C('rust', 2))
    return stand(c, 2, 1)


# ---- what the game itself lays, hangs and reads there


def pegs(w):
    """A board of pegs with nothing on it: the courier's own arms hang there, a cell each."""
    c = Cel(w * 16 + 2, 34)
    c.rect(2, 7, w * 16 - 1, 10, C(OAK, 2)); c.rect(2, 7, w * 16 - 1, 7, C(OAK, 4)); worn(c, 2, w * 16 - 1, 7, w); c.rect(2, 10, w * 16 - 1, 10, C(OAK, 0))
    strokes(c, 3, 8, w * 16 - 2, 9, w, 30, (5, 12), .2)
    for i in range(w):
        for x in (i * 16 + 5, i * 16 + 13):
            c.dot(x, 8, C(IRON, 4)); c.dot(x, 9, C(IRON, 2)); c.dot(x, 10, C(IRON, 1))
    return hang(c, w, places=[[i * 16 + 9, 25] for i in range(w)])


def shelf_own():
    """A cabinet for what is won: four bays lined with red felt, each a little wider than a thing won, a strip of brass under each."""
    c, yy, xx, cx, y1 = piece(3, 1, 27)
    x1, rows = 47, ((5, 21), (24, y1 - 2))
    c.rect(2, 3, x1, y1, C(OAK, 2))
    for top, foot in rows:
        for a, b in ((4, 23), (26, x1 - 2)):
            bay = (xx >= a) & (xx <= b) & (yy >= top) & (yy <= foot)
            c.fill(bay, 'wine', 1); c.fill(bay & (noise(c.h, c.w, 6, 21 + top + a) > .56), 'wine', 0)
            c.rect(a, top, b, top + 2, C('wine', 0)); c.rect(a, top, b, top, C('ink', 0)); c.rect(a, top, a, foot, C('ink', 0)); c.rect(a + 1, foot - 1, b, foot, C('wine', 2))
    c.rect(24, 5, 24, y1 - 2, C(OAK, 3)); c.rect(25, 5, 25, y1 - 2, C(OAK, 1))
    c.rect(2, 3, 2, y1, C(OAK, 4)); c.rect(3, 3, 3, y1, C(OAK, 2)); c.rect(x1, 3, x1, y1, C(OAK, 0)); c.rect(x1 - 1, 3, x1 - 1, y1, C(OAK, 2))
    for _top, foot in rows:
        c.rect(4, foot + 1, x1 - 2, foot + 1, C(OAK, 4)); worn(c, 4, x1 - 2, foot + 1, 12 + foot, 7); c.rect(4, foot + 2, x1 - 2, foot + 2, C(OAK, 1))
        for x in (14, 36):
            c.rect(x - 4, foot + 2, x + 3, foot + 2, C('gilt', 2)); c.dot(x - 3, foot + 2, C('gilt', 4)); c.dot(x + 3, foot + 2, C('gilt', 1))
    c.rect(1, 1, x1 + 1, 3, C(OAK, 3)); c.rect(1, 1, x1 + 1, 1, C(OAK, 4)); worn(c, 1, x1 + 1, 1, 15, 7); c.rect(1, 3, x1 + 1, 3, C(OAK, 1)); c.rect(2, 4, x1, 4, C(OAK, 0))
    return stand(c, 3, 1, places=[[x, foot + 1] for _top, foot in rows for x in (14, 36)])


SOWN = [  # one trough each: (ramp, tone, how high, its flower or none), from the left
    (('moss', 2, 6, None), ('khaki', 2, 8, ('gilt', 3)), ('moss', 3, 5, None), ('moss', 2, 7, ('ivory', 3))),
    (('moss', 3, 5, None), ('moss', 2, 8, ('gloom', 3)), ('khaki', 2, 5, None), ('moss', 2, 6, ('gloom', 4))),
    (('khaki', 3, 7, None), ('moss', 2, 5, ('ivory', 4)), ('moss', 3, 7, None), ('khaki', 2, 6, None)),
    (('moss', 2, 7, ('wine', 3)), ('moss', 3, 6, None), ('khaki', 2, 8, ('gilt', 3)), ('moss', 2, 5, None))]


def herb_trough(n):
    """Oak lined with lead, and in it what heals: sage, yarrow, rue, hyssop, never the same end to end."""
    c, yy, xx, cx, y1 = piece(2, 1, 5)
    g = rng(40 + n)
    c.rect(2, 9, 31, 12, C('soil', 1)); c.rect(2, 9, 31, 9, C('soil', 2))
    for k, (ramp, t, high, bloom) in enumerate(SOWN[n - 1]):
        x0 = 3 + k * 7 + int(g.integers(0, 2))
        for i in range(0, 7):                                                 # stems, the middle ones longest, each with its few leaves
            x, h = x0 + i, high - abs(i - 3) // 2 - int(g.integers(0, 3))
            lean = (i > 4) - (i < 2)
            c.line(x, 11, x + lean, 11 - h, C(ramp, max(0, t - 1 + (i % 3 == 0))))
            for y in range(11 - h, 11, 2):
                c.dot(x + (1 if (y + i) % 4 < 2 else -1), y, C(ramp, min(4, t + (y < 7))))
            if bloom and i % 2 == 1:
                c.dot(x + lean, 10 - h, C(*bloom)); c.dot(x + lean, 11 - h, C(bloom[0], max(0, bloom[1] - 1)))
    for x in range(2, 32, 3):
        if g.random() < .5:
            c.rect(x, 11, x + 1, 12, C('moss', 1 + int(g.integers(0, 2))))
    top(c, 2, 12, 31, 13, 50 + n, 1, OAK, 3); slats(c, 2, 15, 31, y1, 60 + n, OAK, 2, (6, 10))
    c.rect(2, 15, 31, 15, C(OAK, 0)); c.rect(2, y1, 31, y1, C(OAK, 0))
    for x in (3, 29):
        c.rect(x, 13, x + 1, y1, C(IRON, 2)); c.rect(x, 13, x, y1 - 1, C(IRON, 4)); c.dot(x, 17, C(IRON, 0))
    return stand(c, 2, 1)


def desk_orders(shut):
    """Captain Hale's: the gate and its road under a dagger, a cup gone dry, and his order book, shut on the last page he wrote."""
    c, yy, xx, cx, y1 = piece(3, 2, 10)
    c.rect(6, 31, 43, 34, C(OAK, 0)); c.rect(6, y1 - 5, 43, y1 - 4, C(OAK, 1)); c.rect(6, y1 - 5, 43, y1 - 5, C(OAK, 2))
    for x in (4, 42):
        leg(c, x, 30, y1, 4, OAK, 2)
    top(c, 2, 11, 47, 28, 41, 3, OAK, 3, (16, 22))
    c.map(5, 13, ['..rrrrrrrrrrrrrr', '.rssssqsssssssss', 'rssssqssssssrsss', 'rsqqsqqsssrrrsss', 'rssssssqssrqrsss', 'rsssqsssqqsssrss', 'rssssssssssqssss', 'rsrssssssssssqss', 'qrrrrrrrrrrrrrrr', '.1111111111111.1'], {**K, '1': C(OAK, 1)})
    c.map(13, 12, ['...8.', '..1..', '.787.', '..h..', '..i..', '.h...'], {**K, '1': C('boot', 2)})
    lay(c, lambda n: n.map(6, 24, ['.hii.', 'hFFFg', '.hgf.'], K), line=(OAK, 1))
    if shut:
        c.rect(25, 15, 36, 24, C('boot', 1)); c.rect(25, 15, 36, 15, C('boot', 3)); c.rect(25, 15, 26, 24, C('boot', 0)); c.rect(28, 17, 34, 17, C('gilt', 1)); c.rect(28, 22, 34, 22, C('gilt', 1)); c.rect(28, 17, 28, 22, C('gilt', 1)); c.rect(34, 17, 34, 22, C('gilt', 1))
        c.rect(36, 18, 37, 21, C('gilt', 2)); c.dot(37, 21, C('gilt', 0)); c.rect(25, 25, 36, 25, C('ivory', 2)); c.rect(25, 26, 36, 26, C('boot', 0)); c.rect(37, 16, 37, 25, C(OAK, 1))
    else:
        c.map(21, 15, ['.sssssss.sssssss.', 'srrrrqrsrsrrrrrs.', 'srqqrqrsrsqqrqrss', 'srqqqqrsrsqrqqrs.', 'srrqrqrsrsrrrrrs.', 'srqqqrrsrsqqrrrs.', 'srqrqqrsrsrrrrrs.', 'srrrrrrqrrrrrrrq.', 'qqqqqqqqqqqqqqqqq', '.1111111111111111'], {**K, '1': C('boot', 1)}); c.rect(29, 23, 29, 26, C('wine', 2))
    c.rect(40, 24, 45, 25, C('gilt', 0)); c.rect(40, 24, 44, 24, C('gilt', 2)); f = candle(c, 42, 23, 5)
    c.map(40, 14, ['..s..', '.sr..', '.r...', 'vwv..', 'uvu..'], K)
    return stand(c, 3, 2, flame=f)


def desk_counting():
    """Mirelle's, by the hall's wall in any weather: her book, her piles, the box the piles go into, a cloth to deaden the coins."""
    c, yy, xx, cx, y1 = piece(1, 2, 2)
    c.rect(4, 25, 13, 29, C(OAK, 0))
    for x in (2, 13):
        leg(c, x, 24, y1, 3, OAK, 2)
    top(c, 2, 2, 15, 22, 61, 3, OAK, 3, (9, 16))
    c.rect(3, 12, 14, 21, C('moss', 1)); c.rect(3, 12, 14, 12, C('moss', 2)); c.rect(3, 21, 14, 21, C('moss', 0))
    c.map(3, 3, ['sssss.sssss', 'srrqssrrrqs', 'srqqssrqrrs', 'srrqssrrqqs', 'srqrssrqrrs', 'srrrrqrrrrs', 'qqqqqqqqqqq', '.11111W1111'], {**K, '1': C(OAK, 1)})
    for x, y, h in ((4, 19, 4), (7, 20, 2), (4, 15, 1)):
        for k in range(h):
            c.rect(x, y - k, x + 1, y - k, C('gilt', 1 + (k == h - 1) + k % 2)); c.dot(x + 1, y - k, C('gilt', 0 if k < h - 1 else 2))
    c.rect(9, 14, 14, 20, C(IRON, 1)); c.rect(9, 14, 14, 16, C(IRON, 3)); c.rect(9, 14, 14, 14, C(IRON, 4)); c.rect(9, 17, 14, 17, C('ink', 0)); c.rect(11, 17, 12, 18, C('gilt', 2))
    f = candle(c, 12, 11, 3)
    return stand(c, 1, 2, flame=f)


def notice_dagger():
    """Put up in a hurry, by somebody with one hand to spare and nothing to pin it with but this."""
    c = Cel(18, 16)
    c.map(2, 3, ['.rrrrrrrrrrr.', 'rsssssssssssr', 'rsqqrqqqrqqsr', 'rsssssssssssr', 'rsqqqrqqqrssr', 'rsssssssssss.', 'rsqqrqqsssssr', 'rrssssssssrr.', '.qrrrrrrrrq..'], K)
    c.map(8, 0, ['.8.', '.1.', '717', '.h.', '.i.', '.h.', '.1.'], {**K, '1': C('boot', 2)})
    out = Cel(21, 19)
    out.put(c, 2, 2)
    ink(out)
    return out, {'foot': [10, 18], 'cells': [1, 1]}


def coal_bed(frame):
    """Where the long work is heated: a stone trough no higher than a knee, no hood over it, the tongs where he let go of them."""
    c, yy, xx, cx, y1 = piece(3, 1, 8)
    rubble(c, 2, 15, 47, y1, 131, 2, 5, (7, 13))
    c.shade((xx >= 44) & (yy > 14), -1); c.rect(2, y1, 47, y1, C(S, 0))
    c.rect(2, 2, 47, 15, C(S, 2)); c.rect(2, 2, 47, 2, C(S, 4)); c.rect(2, 3, 47, 3, C(S, 3)); c.rect(2, 2, 3, 15, C(S, 3)); worn(c, 2, 47, 2, 14)
    trough = (xx >= 5) & (xx <= 44) & (yy >= 4) & (yy <= 12)
    c.fill(trough, 'ink', 0); c.fill(trough & (yy < 6), 'ember', 0)
    coals(c, 6, 43, 4, 12, frame, 33, 1.2)
    fire(c, 16, 9, frame, .42); fire(c, 33, 10, frame + 3, .34)
    for x, n, ramp, t in ((22, 9, 'flame', 2), (23, 7, 'flame', 3)):                                                                            # a bar coming to heat
        c.rect(x, 9 + (x > 22), x + n, 9 + (x > 22), C(ramp, t)); c.glow[9 + (x > 22), x:x + n + 1] = C(ramp, t)
    c.rect(2, 13, 47, 14, C(S, 3)); c.rect(2, 13, 47, 13, C(S, 4)); worn(c, 2, 47, 13, 18); c.rect(2, 15, 47, 15, C(S, 1)); c.rect(2, 16, 47, 16, C(S, 0))
    for x in (9, 21, 30, 41):
        c.rect(x, 13, x, 15, C(S, 1))
    lay(c, lambda n: (n.line(34, 10, 41, 15, C(IRON, 3)), n.line(35, 9, 42, 14, C(IRON, 4)), n.line(41, 15, 45, 20, C(IRON, 3)), n.line(42, 14, 44, 21, C(IRON, 2))), line=(S, 0))
    c.rect(33, 9, 35, 10, C('flame', 1)); c.glow[9:11, 33:36] = C('flame', 1)
    return c


def cask_end(c, x, y, r, turned, tap=False):
    """A cask on its side, its head to us: the hoop, the staves' ends, the boards of the head set back in them, a batten across."""
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    back = ellipse(c.h, c.w, x, y - 3, r - .4, r - .2)
    c.fill(back, 'hide', 1); c.fill(back & ~move(back, 1, 1), 'hide', 3); c.fill(back & (yy < y - r) & (yy > y - r - 2), IRON, 2)
    rim = ellipse(c.h, c.w, x, y, r, r)
    c.fill(rim, IRON, 1); c.fill(rim & ~move(rim, 1, 1), IRON, 4); c.fill(rim & move(rim, 1, 1) & ~move(rim, 2, 2), IRON, 3)
    wood = ellipse(c.h, c.w, x, y, r - 1, r - 1)
    c.fill(wood, 'hide', 3); c.fill(wood & (xx + yy > x + y + r * .7), 'hide', 2)
    head = ellipse(c.h, c.w, x, y, r - 2, r - 2)
    across = (xx - x) * np.cos(turned) + (yy - y) * np.sin(turned)
    c.fill(head, 'hide', 2); c.fill(head & (np.abs((across + 20) % 4) < .75), 'hide', 1); c.fill(head & ~move(head, 1, 1), 'cocoa', 1)
    along = (yy - y) * np.cos(turned) - (xx - x) * np.sin(turned)
    c.fill(head & (np.abs(along) < 1.2), 'hide', 3); c.fill(head & (along >= 1.2) & (along < 2.1), 'hide', 0)
    c.dot(int(x), int(y) + 3, C('cocoa', 0))
    if tap:
        c.map(int(x) - 1, int(y) + 2, ['=9', '98', '.7', '.8'], K)


def casks():
    """Three on a cradle: cider, cider, and one of vinegar that was cider."""
    c, yy, xx, cx, y1 = piece(2, 1, 13)
    for x in (3, 14, 26):
        c.rect(x, y1 - 3, x + 3, y1, C(OAK, 1)); c.rect(x, y1 - 3, x + 3, y1 - 3, C(OAK, 3))
    c.rect(2, y1 - 1, 31, y1, C(OAK, 1)); c.rect(2, y1 - 1, 31, y1 - 1, C(OAK, 2))
    lay(c, lambda n: cask_end(n, 17, 11, 7.2, .5), line=('cocoa', 0))
    lay(c, lambda n: cask_end(n, 9, 21, 7.4, -.35, True), line=('cocoa', 0)); lay(c, lambda n: cask_end(n, 24.5, 21, 7.4, .12), line=('cocoa', 0))
    return stand(c, 2, 1)


BEDS = [  # what grows where in the raised bed: (middle x, middle y, how it grows, ramp, tone, height, its flower or none)
    (10, 11, 'spire', 'moss', 2, 8, ('gloom', 3)), (24, 10, 'dome', 'khaki', 2, 4, None), (38, 11, 'blade', 'moss', 3, 7, ('ivory', 3)), (54, 10, 'fern', 'moss', 2, 8, None),
    (7, 21, 'dome', 'moss', 2, 4, ('gilt', 3)), (20, 22, 'blade', 'khaki', 3, 5, None), (33, 21, 'dome', 'moss', 3, 4, None), (45, 21, 'spire', 'khaki', 2, 6, ('wine', 3)), (57, 23, 'dome', 'moss', 1, 4, ('ivory', 4))]


def grown(c, x, y, how, ramp, t, high, bloom, g):
    """One plant with its foot on row `y`, in the way its kind has."""
    if how == 'dome':
        c.rect(x - 2, y - 1, x + 2, y, C(ramp, max(0, t - 2))); c.rect(x - 2, y - 2, x + 1, y - 1, C(ramp, t - 1)); c.rect(x - 1, y - 3, x + 1, y - 2, C(ramp, t)); c.dot(x - 1, y - 3, C(ramp, t + 1)); c.dot(x + 2, y - 2, C(ramp, t))
        if bloom and g.random() < .45:
            c.dot(x, y - 3, C(*bloom)); c.dot(x + 2, y - 2, C(bloom[0], bloom[1] - 1))
        return
    for i, lean in enumerate((-2, 0, 2, 1, -1) if how == 'blade' else (0,)):
        h = high - abs(lean) - int(g.integers(0, 2))
        c.line(x + (lean > 0), y, x + lean, y - h, C(ramp, max(0, t - 1 + (lean <= 0)))); c.dot(x + lean, y - h, C(ramp, t + 1))
    if how == 'blade':
        if bloom and g.random() < .4:
            c.rect(x, y - high - 1, x + 1, y - high, C(*bloom)); c.dot(x + 1, y - high, C(bloom[0], bloom[1] - 1))
        return
    for k in range(1, high):
        side = 1 if k % 2 else -1
        if how == 'fern':
            w = 1 + (high - k) // 3
            for i in range(1, w + 1):
                c.dot(x + side * i, y - k - (i == w), C(ramp, t + (side < 0) - (k < 3)))
        elif k < high * .55:
            c.dot(x + side, y - k, C(ramp, t)); c.dot(x + side * 2, y - k - 1, C(ramp, t - (side > 0)))
        elif bloom:
            c.dot(x, y - k, C(*bloom)); c.dot(x + side, y - k, C(bloom[0], max(0, bloom[1] - 1 + (side < 0))))


def herb_bed():
    """Oak boards round the best soil of the valley, higher than a hare reaches; the labels are in Vex's hand, so nobody can read them."""
    c, yy, xx, cx, y1 = piece(4, 2, 9)
    c.rect(2, 6, 63, 9, C(OAK, 2)); c.rect(2, 6, 63, 6, C(OAK, 4)); worn(c, 2, 63, 6, 4, 9); c.rect(2, 9, 63, 9, C(OAK, 0))
    soil = (xx >= 4) & (xx <= 61) & (yy >= 9) & (yy <= 31)
    n = noise(c.h, c.w, 5, 19)
    c.fill(soil, 'soil', tidy(np.where(n > .62, 2, np.where(n < .3, 0, 1)), soil, 2)); c.fill(soil & (yy < 11), 'soil', 0)
    c.rect(2, 6, 3, 31, C(OAK, 3)); c.rect(2, 6, 2, 31, C(OAK, 4)); c.rect(62, 6, 63, 31, C(OAK, 2)); c.rect(62, 7, 62, 31, C(OAK, 1))
    g = rng(23)
    for y in range(13, 32):
        for x in sorted(range(6, 60), key=lambda _: g.random())[:11]:
            far = sorted((((x - bx) * .8) ** 2 + ((y - 4 - by) * 1.25) ** 2 + float(g.integers(0, 14)), i) for i, (bx, by, *_) in enumerate(BEDS))
            if far[1][0] - far[0][0] > 16 and g.random() < .82:
                grown(c, x, y, *BEDS[far[0][1]][2:], g)
    for x, y in ((16, 30), (40, 18), (50, 31)):                               # the labels
        c.rect(x + 1, y - 3, x + 1, y, C('hide', 2)); c.rect(x, y - 6, x + 3, y - 3, C('ivory', 3)); c.rect(x, y - 6, x + 3, y - 6, C('ivory', 4)); c.rect(x + 1, y - 4, x + 2, y - 4, C('ivory', 0)); c.dot(x + 3, y - 3, C('ivory', 1))
    lay(c, lambda n: n.map(28, 23, ['.43.', '.43.', '.32.', '..d.', '.dcb', '.dcb', '.dcb', '..b.'], K), line=('soil', 0))
    slats(c, 2, 34, 63, y1, 81, OAK, 2, (9, 15)); top(c, 2, 31, 63, 32, 83, 1, OAK, 3)
    c.rect(2, 34, 63, 34, C(OAK, 0)); c.rect(2, y1, 63, y1, C(OAK, 0))
    for x in (2, 31, 61):
        c.rect(x, 31, x + 2, y1, C(OAK, 3)); c.rect(x, 31, x, y1, C(OAK, 4)); c.rect(x + 2, 32, x + 2, y1, C(OAK, 1)); c.dot(x + 1, 35, C(IRON, 1))
    for x, y in ((9, 33), (10, 34), (24, 33), (47, 33), (48, 34), (55, 33)):  # what leans over the edge
        c.dot(x, y, C('moss', 2 + x % 2))
    return stand(c, 4, 2)


def laid():
    return {**{'pegs_%d' % w: pegs(w) for w in (2, 3)}, **{'herb_trough_%d' % n: herb_trough(n) for n in range(1, 5)}, 'shelf_own': shelf_own(), 'casks': casks(), 'herb_bed': herb_bed(),
            'coal_bed': stand([coal_bed(i) for i in range(4)], 3, 1, flame=[24, 9]),
            'desk_small': desk_small(), **{'named_' + name: named(name) for name in GIVEN}, 'named_two': named_two(), 'named_three': named_three(),
            'desk_orders': desk_orders(False), 'desk_orders_shut': desk_orders(True), 'desk_counting': desk_counting(), 'notice_dagger': notice_dagger()}


def everything():
    burning = [hearth(i) for i in range(6)]
    kettle = [hearth(i, True) for i in range(6)]
    lamps = [wall_lamp(i) for i in range(4)]
    tall = [candelabra(i) for i in range(4)]
    out = {f.__name__: f() for f in (
        bed_straw, bed_plain, bed_good, bed_canopy, counter_inn, counter_inn_2, counter_shop, counter_shop_2, counter_smith,
        shelf_goods, shelf_bread, shelf_jars, shelf_books, shelf_books_2, shelf_herbs, shelf_trophies, shelf_trophies_2,
        table_round, table_round_2, table_long, table_council, stool, bench, nightstand, plant_1, plant_2, log_basket, strongbox, chest_in, sacks_in, desk, desk_reading, globe,
        anvil_in, quench_tub, bellows, weapon_wall, tool_wall, arms_wall, arms_rail, armour_stand, armour_stand_2, dummy, coat_pegs, pans, star_chart, tally_wall,
        thrones, treasure, telescope, dragon_chain)}
    out.update({'shelf_narrow_%d' % k: shelf_narrow(k) for k in (1, 2, 3)})
    out.update({'chair_' + k: chair(k) for k in ('front', 'back', 'left', 'right')})
    out.update({n: portrait(n) for n in SITTERS})
    out['banner_red'] = banner('wine', ['....77....', '...7887...', '..78..87..', '.78....87.', '..........', '....77....', '...7887...', '..78..87..', '.78....87.'], K)
    out['banner_blue'] = banner('tar', ['...ghg....', '..gh......', '.gh.......', '.gh....h..', '.gh.......', '..gh...g..', '...ghhg...'], K)
    out['hearth'] = stand([c for c, _ in burning], 2, 1, flame=[22, 47], candles=[burning[0][1], [25, 17]], smoke=[22, 5])
    out['hearth_home'] = stand([c for c, _ in kettle], 2, 1, flame=[22, 47], candles=[kettle[0][1]], smoke=[22, 5])
    out['hearth_home_pot'] = stand([hearth(i, True, True)[0] for i in range(6)], 2, 1, burns='hearth', flame=[22, 47], candles=[kettle[0][1]], smoke=[22, 5])
    out['wall_lamp'] = hang([c for c, _ in lamps], 1, flame=lamps[0][1])
    out['forge_hearth'] = stand([forge_hearth(i) for i in range(4)], 3, 1, flame=[24, 31], smoke=[24, 4])
    out['cauldron'] = stand([cauldron(i) for i in range(4)], 1, 1, flame=[9, 10])
    out['cauldron_2'] = stand([cauldron(i, True) for i in range(4)], 1, 1, flame=[9, 10])
    out['still'] = stand([still(i) for i in range(4)], 2, 1, flame=[9, 32])
    out['candelabra'] = stand([c for c, _ in tall], 1, 1, flame=tall[0][1], reach=70)
    for bed, x0, x1, chin, y1, under in ((bed_straw, 4, 19, 14, 31, ('hide', 3)), (bed_plain, 5, 16, 17, 32, ('plaster', 3)), (bed_good, 5, 16, 19, 34, ('plaster', 3)), (bed_canopy, 7, 20, 34, 50, ('plaster', 3))):
        out['covers_' + bed.__name__[4:]] = bedclothes(bed, x0, x1, chin, y1, under)
    out.update(laid())
    from furniture_lived import lived  # here, as they draw with what is above
    from furniture_royal import royal
    from furniture_pets import pets
    from furniture_hall import hall
    from furniture_chamber import chamber, library
    from furniture_garden import garden
    from furniture_kitchen import kitchen
    from furniture_armoury import armoury
    from furniture_banquet import banquet
    out.update(lived())
    out.update(royal())
    out.update(pets())
    out.update(hall())
    out.update(chamber())
    out.update(library())
    out.update(garden())
    out.update(kitchen())
    out.update(armoury())
    out.update(banquet())
    return out


if __name__ == '__main__':
    pack('furniture', everything(), sys.argv[1] if len(sys.argv) > 1 else WORLD)
