"""Inside the Frostgate's houses (assets/data/homes_frostgate.json): each room's shell and what only that room has.

python -B indoors_frostgate.py: draws them all again from nothing: indoors_frostgate.png, _lit.png and .json."""
import rooms
from furniture import *

FUR = key(ivory='01234')
WOAD = key(woad='abcde', madder='ABCDE', ivory='pqrst', straw='uvwxy')


# ---- walls of whole trunks


def trunks(c, y0, courses, ramp, t, seed, stuffed, long=(110, 190)):
    """Whole trunks lying one on another, their backs in the light; the gaps `stuffed` ((ramp, tone)) with what was at hand, and never quite to the end."""
    g = rng(seed)
    y = y0
    for h in courses:
        x = -int(g.integers(0, 70))
        while x < c.w:
            n = int(g.integers(*long)); n = c.w - x if c.w - x - n < 50 else n
            k = t + int(g.choice([0, 0, 0, -1]))
            for j in range(h):
                c.rect(x, y + j, x + n - 1, y + j, C(ramp, max(0, k + (1 if j == 1 else 0 if j < h * .6 else -1 if j < h - 1 else -2))))
            c.rect(x, y, x, y + h - 2, C(ramp, max(0, k - 2))); c.rect(x + 1, y + 1, x + 1, y + h - 3, C(ramp, k + 1))
            a = x + int(g.integers(4, 26))
            while a < x + n - 14:                                             # where the axe left it round, and the light runs along it
                m = int(g.integers(9, 30)); c.rect(a, y + 1, min(a + m, x + n - 3), y + 1, C(ramp, k + 2)); a += m + int(g.integers(10, 46))
            for _ in range(n // 55):                                          # a split along the grain, a knot
                a, m, j = x + int(g.integers(6, n - 24)), int(g.integers(8, 19)), y + h // 2
                c.rect(a, j, a + m, j, C(ramp, max(0, k - 1))); c.rect(a + 3, j + 1, a + m + 2, j + 1, C(ramp, k + 1))
                a = x + int(g.integers(6, n - 12)); c.map(a, y + 2, ['.dd.', 'dkkd', '.dd.'], {'d': C(ramp, k - 1), 'k': C(ramp, max(0, k - 2))})
            x += n
        x = 0
        while x < c.w:                                                        # moss, wool, a rag: whatever stopped the draught that night
            n = int(g.integers(7, 24))
            for i in range(x, min(c.w, x + n)):
                c.dot(i, y + h - 1, C(stuffed[0], stuffed[1] - (i % 5 == 3)))
            x += n + int(g.integers(2, 11))
        y += h


def ends(c, w, h, ramp, t):
    """The trunks' cut ends, crossed at the four corners, seen from above: the walls hold because they lean on each other."""
    end = {'a': C(ramp, t + 2), 'b': C(ramp, t), 'c': C(ramp, t - 1), 'd': C(ramp, t + 1), 'e': C(ramp, max(0, t - 2))}
    left, right, low = 24, w * 16 - 25, h * 16 + 5
    for y in (10, low - 2):
        for x0, x1, late in ((left - 6, left - 1, 0), (right + 1, right + 6, 1)):
            c.rect(x0, y, x1, y + 5, end['b']); c.rect(x0, y, x1, y, end['d']); c.rect(x0, y + 5, x1, y + 5, end['e'])
            c.rect(x0 if not late else x1, y + 1, x0 if not late else x1, y + 4, end['a' if not late else 'c'])
    for x in (left, right - 5):
        c.rect(x, 3, x + 5, 7, end['b']); c.rect(x, 3, x + 5, 3, end['a']); c.rect(x + 5, 4, x + 5, 7, end['e'])
        c.rect(x, low + 5, x + 5, low + 8, end['c']); c.rect(x, low + 8, x + 5, low + 8, end['e'])


# ---- Linnea's: honey pine, wool in the gaps, a painted board run round under the beam by somebody who had a whole winter


def skis_wall(c):
    trunks(c, 11, (7, 7, 7), 'timber', 3, 301, ('ivory', 2))
    c.rect(0, 5, c.w - 1, 10, C('woad', 1)); c.rect(0, 5, c.w - 1, 5, C('woad', 0)); c.rect(0, 10, c.w - 1, 10, C('ivory', 2)); c.rect(0, 11, c.w - 1, 11, C('timber', 1))
    g = rng(303)
    for x in range(c.w):                                                      # a vine: it went on until the paint did
        c.dot(x, round(7.5 + 1.3 * np.sin(x / 4.6)), C('ivory', 2))
    x = 7
    while x < c.w - 6:
        up = np.sin(x / 4.6) > 0
        c.map(x - 1, 6 if up else 7, ['rR', 'rr'], {'r': C('madder', 2), 'R': C('madder', 3)}); c.dot(x + 2, 8 if up else 7, C('straw', 2)); c.dot(x - 3, 7 if up else 8, C('woad', 3))
        x += 12 + int(g.integers(4, 8))
    c.rect(0, 31, c.w - 1, 31, C('timber', 0)); plate(c, 305, 'timber', 3)


def skis_floor(c, w):
    """Pine a hand and a half wide, scrubbed with sand every Saturday since there was a floor."""
    rooms.boards(c, 311, [('hide', 3), ('hide', 3), ('oak', 3), ('soil', 3)], (8, 11), (70, 150), w, .14)


plate = rooms.plate

TILES = [  # what the potter painted from memory: a fir, a sprig, a ring of berries, a bird going away
    ['..b..', '.bab.', '..b..', '.bab.', 'bbabb', '..b..'], ['.b.b.', 'bab.b', '..bb.', '.b.ab', '..b..', '..b..'],
    ['..a..', '.b.b.', 'a...a', '.b.b.', '..a..', '.....'], ['.....', 'b...b', 'ab.ba', '.bab.', '..b..', '.....']]


def stove_tiled(frame):
    """A tiled stove as tall as the house, a kettle in its warming hole, and along its side the shelf one sleeps on when it is really cold."""
    c, yy, xx, cx, y1 = piece(5, 1, 42)
    g = rng(321)
    P, B = 'plaster', 'woad'
    x0, x1 = 4, 43
    # its body: five tiles across, five up
    for j in range(5):
        for i in range(5):
            x, y = x0 + i * 8, 9 + j * 8
            t = 4 - (i == 4) - (i == 3 and j % 2)
            c.rect(x, y, x + 7, y + 7, C(P, t)); c.rect(x + 7, y, x + 7, y + 7, C(P, t - 2)); c.rect(x, y + 7, x + 7, y + 7, C(P, t - 2)); c.dot(x, y, C(P, 5)); c.rect(x + 1, y, x + 2, y, C(P, 5)); c.dot(x, y + 1, C(P, 5))
            c.map(x + 1, y + 1, TILES[int(g.integers(4)) if (i + j) % 2 else 1 + 2 * int(g.integers(2)) - (i + j) // 2 % 2], {'a': C(B, 1), 'b': C(B, 2 + (i < 2))})
    # its crown, up to the beam, and the foot it stands on
    c.rect(x0 - 1, 5, x1 + 1, 8, C(P, 3)); c.rect(x0 - 1, 5, x1 + 1, 5, C(P, 5)); c.rect(x0 - 1, 8, x1 + 1, 8, C(P, 1)); c.rect(x1 - 5, 6, x1 + 1, 7, C(P, 2))
    for x in range(x0, x1, 5):
        c.map(x, 6, ['.b.', 'bab'], {'a': C(B, 1), 'b': C(B, 2)})
    c.rect(x0 + 2, 1, x1 - 2, 4, C(P, 3)); c.rect(x0 + 2, 1, x1 - 2, 1, C(P, 4)); c.rect(x0 + 2, 4, x1 - 2, 4, C(P, 1)); c.rect(x1 - 7, 2, x1 - 2, 3, C(P, 2))
    # the warming hole
    hole = (xx >= 16) & (xx <= 31) & (yy >= 11) & (yy <= 23) & (np.hypot((xx - 23.5) / 8.2, (yy - 17) / 6.4) < 1.16)
    c.fill(grow(hole), P, 1); c.fill(hole, 'cocoa', 0); c.rect(17, 23, 30, 23, C(P, 2)); c.rect(17, 24, 30, 24, C(P, 5))
    kettle = {q: C('copper', int(q)) for q in '12345'}
    c.map(18, 12, ['....bb.....', '...b..b....', '..b....b...', '..2345322.3', '.234543212.', '.23443321..', '.12333221..', '.11222211..', '..111111...'], {**kettle, 'b': C(IRON, 3)})
    # its mouth, the iron leaf swung back
    mouth = (xx >= 14) & (xx <= 32) & (yy >= 29) & (yy <= 46) & (np.hypot((xx - 23) / 9.6, (yy - 38) / 9) < 1.12)
    c.fill(grow(grow(mouth)), IRON, 2); c.fill(grow(mouth), IRON, 1); c.fill(mouth, 'ink', 0)
    q = np.hypot((xx - 23) / 10, (yy - 45) / 13) + (noise(c.h, c.w, 4, 7) - .5) * .2
    for r, t in ((1.0, 0), (.8, 1), (.56, 2)):
        m = mouth & (q < r)
        c.fill(m, 'ember', t); c.glow = np.where(m, C('ember', t), c.glow)
    coals(c, 15, 31, 42, 46, frame, 5); fire(c, 23, 44, frame, .8)
    lay(c, lambda n: (rod(n, [(16, 44.5), (29, 46)], 1.0, OAK, 2), rod(n, [(19, 46), (31, 43.5)], .9, OAK, 1)), line=(OAK, 0))
    c.map(33, 29, ['ddcb', 'dccb', 'dcab', 'dccb', 'dccb', 'd8cb', 'd9cb', 'dccb', 'dccb', 'dcab', 'dccb', 'dccb', 'dccb', 'cbba'], K)
    # its foot
    rubble(c, x0 - 1, 49, x1 + 1, y1, 323, 3, 5, (8, 14)); c.rect(x0 - 2, 48, x1 + 2, 49, C(P, 3)); c.rect(x0 - 2, 48, x1 + 2, 48, C(P, 5)); c.rect(x0 - 2, 50, x1 + 2, 50, C(S, 0))
    c.rect(x0 - 1, y1, x1 + 1, y1, C(S, 0)); c.rect(15, 48, 30, 48, C('ash', 3)); c.rect(18, 49, 27, 49, C('ash', 4))
    # the shelf along it: whitewashed brick, warm right through
    a, b = 45, 79
    c.rect(a, 32, b, 42, C(P, 3)); c.rect(a, 32, b, 32, C(P, 4)); c.rect(a, 42, b, 43, C(P, 4)); c.rect(a, 44, b, y1, C(P, 3)); c.rect(b, 33, b, y1, C(P, 2)); c.rect(a, 44, b, 44, C(P, 1))
    for i in range(4):
        x = a + 1 + i * 9
        c.rect(x - 1, 45, x - 1, 46, C(P, 1))
    arch = (xx >= 50) & (xx <= 74) & (yy >= 47) & (yy <= y1) & (np.hypot((xx - 62) / 13, (yy - 55) / 8.6) < 1.1)   # the wood, kept where it dries
    c.fill(grow(arch) & (yy <= y1), P, 1); c.fill(arch, 'ink', 0)
    ring = {q: C('hide', int(q)) for q in '1234'}
    for x, y, log in ((52, 51, LOG), (58, 52, SPLIT), (64, 51, LOG), (69, 52, LOG), (57, 48, LOG), (63, 47, SPLIT)):
        n = Cel(c.w, c.h); n.map(x, y, log, ring); n.c = np.where(arch | (n.c < 0), n.c, -1); c.put(n, 0, 0)
    c.rect(a, y1, b, y1, C(P, 1)); c.rect(a - 1, 32, a - 1, y1, C(P, 1))
    # a sheepskin, a pillow in blue ticking, the blanket nobody folds
    skin = (xx >= 49) & (xx <= 78) & (yy >= 31) & (yy <= 45 + (noise(c.h, c.w, 4, 17, 60) * 4).astype(int)) & ~((yy < 33) & ((xx < 51) | (xx > 76)))
    c.fill(grow(skin), 'ivory', 0); c.fill(skin, 'ivory', 3); curls = noise(c.h, c.w, 3, 19, 2)
    c.fill(skin & (curls > .6), 'ivory', 4); c.fill(skin & (curls < .34), 'ivory', 2); c.fill(skin & (yy > 42), 'ivory', 2); c.fill(skin & (yy > 42) & (curls > .5), 'ivory', 3); c.fill(skin & ~move(skin, 0, -1), 'ivory', 1)
    lay(c, lambda n: (n.rect(47, 28, 58, 36, C(P, 4)), n.rect(47, 28, 57, 28, C(P, 5)), n.rect(47, 36, 58, 36, C(P, 2)), [n.rect(x, 28, x, 36, C(B, 2 if x < 55 else 1)) for x in (49, 52, 55)]), line=('ivory', 0))
    lay(c, lambda n: n.map(64, 28, ['.RRRRRRRRrr', 'Rrrrrrrrrrq', 'wwwwwwwwwwq', 'rrrrrrrrrqq', 'qqqqqqqqqqq', 'RRRRRRRRrrr', 'rrrrrrrrrrq', 'wwwwwwwwwwq', 'rrrrrrrrrqq', '.qqqqqqqqq.'], {'R': C('madder', 3), 'r': C('madder', 2), 'q': C('madder', 1), 'w': C('ivory', 3)}), line=('ivory', 0))
    return c


def bed_box():
    """A bed in a cupboard, its doors folded back: painted the winter they were seven and nine, one half each. It has never once been cold."""
    c, yy, xx, cx, y1 = piece(2, 2, 26)
    B, R_ = 'woad', 'madder'
    c.rect(3, 10, 30, y1 - 2, C(OAK, 1))
    c.rect(8, 11, 25, 34, C('ink', 0)); c.rect(9, 13, 25, 34, C(OAK, 0))                                                # the dark in there, a string of dried apple
    for x in (12, 16, 20):
        c.rect(x, 13, x, 26, C(OAK, 1))
    for i, x in enumerate(range(10, 25, 3)):
        c.dot(x, 14 + (i in (1, 2, 3)), C('rust', 4)); c.dot(x + 1, 14 + (i in (1, 2, 3)), C('ivory', 1))
    for x0, late in ((3, 0), (26, 1)):                                                                                  # its doors, each its own hand
        c.rect(x0, 10, x0 + 4, y1 - 9, C(B, 2 - late)); c.rect(x0, 10, x0, y1 - 9, C(B, 3 - late)); c.rect(x0 + 4, 10, x0 + 4, y1 - 9, C(B, 0))
        for y, n in ((14, 12), (29, 11)):
            c.rect(x0 + 1, y, x0 + 3, y + n, C(R_, 2 - late)); c.rect(x0 + 1, y, x0 + 3, y, C(R_, 0)); c.rect(x0 + 1, y + n, x0 + 3, y + n, C(R_, 3))
            c.dot(x0 + 2, y + 3, C('ivory', 3)); c.dot(x0 + 1, y + 5, C('straw', 2)); c.dot(x0 + 3, y + 5, C('straw', 2)); c.rect(x0 + 2, y + 4, x0 + 2, y + 8, C('moss', 3)); c.dot(x0 + 1 + 2 * late, y + 8, C('moss', 3))
    pillow(c, 9, 27, 25, 33)
    c.rect(8, 34, 25, 37, C('plaster', 3)); c.rect(8, 37, 25, 37, C('ivory', 1)); c.rect(8, 34, 17, 34, C('plaster', 4))
    c.rect(8, 38, 25, y1 - 6, C(B, 1))                                                                                   # squares of every coat the family ever wore out
    tones = [(R_, 2), ('ivory', 2), (B, 2), ('straw', 1), (R_, 1), (B, 1), ('moss', 2), ('ivory', 3)]
    g = rng(331)
    for j, y in enumerate(range(38, y1 - 5, 4)):
        last = -1
        for i, x in enumerate(range(8, 26, 5)):
            k = int(g.integers(len(tones)))
            k = (k + 3) % len(tones) if k == last else k
            last = k
            ramp, t = tones[k]
            c.rect(x, y, min(25, x + 4), min(y1 - 6, y + 3), C(ramp, max(0, t - (x > 20)))); c.rect(x, y, min(25, x + 4), y, C(ramp, t + (x < 20))); c.dot(min(25, x + 4), min(y1 - 6, y + 3), C(ramp, max(0, t - 1)))
    c.shade((xx >= 8) & (xx <= 25) & (yy >= 38) & (yy <= y1 - 6) & (np.abs(xx - 14 - (yy - 38) * .3) < .6), -1)
    # its foot, and the boards it goes back into
    c.rect(2, y1 - 8, 31, y1 - 1, C(B, 2)); c.rect(2, y1 - 8, 31, y1 - 8, C(B, 4)); c.rect(2, y1 - 7, 31, y1 - 7, C(B, 3)); c.rect(2, y1 - 1, 31, y1 - 1, C(B, 0)); worn(c, 2, 31, y1 - 8, 7, 6)
    for x in (5, 18):
        c.rect(x, y1 - 6, x + 10, y1 - 3, C(R_, 2)); c.rect(x, y1 - 6, x + 10, y1 - 6, C(R_, 0)); c.rect(x, y1 - 3, x + 10, y1 - 3, C(R_, 3))
        c.map(x + 2, y1 - 6, ['..w.w..', 'm.wyw.m', '.mmmmm.'], {'w': C('ivory', 3), 'y': C('straw', 3), 'm': C('moss', 3)})
    for x in (2, 29):
        for i, t in enumerate((3, 2, 0)):
            c.rect(x + i, 6, x + i, y1, C(B, t))
        c.rect(x, y1 - 1, x + 2, y1, C(OAK, 1))
    # its brow: cut with a fretsaw, a heart in the middle because the saw was borrowed until Sunday
    brow = (yy >= 3 + np.round(4.4 * (np.abs(xx - 16.5) / 15) ** 1.6)) & (yy <= 11 + np.round(1.4 * np.cos((xx - 16.5) * np.pi / 3.5))) & (xx >= 2) & (xx <= 31)
    c.fill(brow, B, 2); c.fill(brow & ~move(brow, 0, 1), B, 4); c.fill(brow & move(brow, 0, 1) & ~move(brow, 0, 2), B, 3); c.fill(brow & ~move(brow, 0, -1), B, 0); c.fill(brow & (xx > 27), B, 1)
    c.map(13, 6, ['rR.rr.', 'RrrrrR', '.rrrr.', '..rr..'][:4], {'R': C(R_, 3), 'r': C(R_, 2)})
    for x, w in ((6, 1), (23, -1)):
        c.map(x, 8, ['.w.y', 'mwm.'] if w > 0 else ['y.w.', '.mwm'], {'w': C('ivory', 3), 'y': C('straw', 2), 'm': C('moss', 3)})
    return stand(c, 2, 2)


def skis_trestles(frame):
    """His, for tonight: one done, one still drying sole up. The wax smells of pine and of the time she set fire to it."""
    c, yy, xx, cx, y1 = piece(4, 1, 12)
    for x in (9, 47):                                                                                                   # the trestles
        for a, b in ((x, x - 3), (x + 6, x + 9)):
            c.line(a, 13, b, y1, C(T, 3)); c.line(a + 1, 13, b + 1, y1, C(T, 1))
        c.rect(x - 1, 21, x + 7, 21, C(T, 2)); c.rect(x - 1, 22, x + 7, 22, C(T, 0))
        c.rect(x - 3, 9, x + 9, 13, C(T, 2)); c.rect(x - 3, 9, x + 9, 9, C(T, 4)); c.rect(x - 3, 13, x + 9, 13, C(T, 0))
    def ski(n, y, sole):
        a, b = 3, 62
        ramp, t = ('rust', 3) if sole else ('blue', 3)
        n.rect(a, y, b - 8, y + 3, C(ramp, t)); n.rect(a, y, b - 8, y, C(ramp, 4)); n.rect(a, y + 3, b - 8, y + 3, C(ramp, t - 2))
        for i, d in enumerate((0, 0, 1, 1, 2, 4, 5)):                                                                   # the tip, steamed and bent over a barrel
            n.rect(b - 7 + i, y - d, b - 7 + i, y + 3 - d - (i > 4), C(ramp, t)); n.dot(b - 7 + i, y - d, C(ramp, 4)); n.dot(b - 7 + i, y + 3 - d - (i > 4), C(ramp, t - 2))
        if sole:
            n.rect(a + 1, y + 1, 40, y + 1, C('rust', 5)); n.rect(a + 1, y + 2, b - 9, y + 2, C('rust', 2)); n.rect(24, y + 1, 29, y + 1, C('ivory', 4))
        else:
            n.rect(a + 2, y + 1, b - 9, y + 2, C('madder', 2)); n.rect(a + 2, y + 1, b - 9, y + 1, C('madder', 3)); n.rect(26, y, 36, y + 3, C('boot', 2)); n.rect(26, y, 36, y, C('boot', 3)); n.rect(26, y + 3, 36, y + 3, C('boot', 1)); n.rect(28, y - 2, 34, y, C('boot', 3)); n.rect(28, y - 2, 34, y - 2, C('boot', 4)); n.dot(32, y, C('gilt', 3))
    lay(c, ski, 5, False); lay(c, ski, 12, True)
    lay(c, lambda n: n.map(19, 8, ['.444.', '34443', '33332', '.222.'], {q: C('hide', int(q)) for q in '234'}))         # the cork
    lay(c, lambda n: n.map(41, 7, ['.ccc.', 'c+-+c', 'dcccb', 'dccbb', 'dccbb'], K))                                     # the tin, still soft
    lay(c, lambda n: n.map(6, 14, ['3344333', '3343332', '3433322', '3333422', '.332.2.', '.3...2.'], {q: C('linen', int(q) + 1) for q in '234'}))   # the rag
    c.rect(53, 7, 57, 8, C('gilt', 1)); c.rect(53, 7, 56, 7, C('gilt', 3)); f = candle(c, 54, 6, 4, frame)
    return c, f


def wheel_wool():
    """The wheel, worn bright where a foot goes; what comes off it is grey, white, and once, by mistake, a very loud blue."""
    c, yy, xx, cx, y1 = piece(2, 1, 14)
    r = np.hypot(xx - 11, yy - 12.5)
    for x0, x1_ in ((6, 3), (20, 22), (14, 15)):                                                                        # its legs, splayed
        rod(c, [(x0, 21), (x1_, y1)], .8, T, 2)
    c.line(5, 26, 17, 27, C(T, 1))
    c.map(3, 19, ['44..................', '333444..............', '222333444...........', '.11222333444........', '....11222333444.....', '.......111222334....', '..........1112233...', '.............1112...'], {q: C(T, int(q)) for q in '1234'})
    c.fill((r < 10.3) & (r > 7.6), T, 3); c.fill((r < 10.3) & (r > 9.4) & (xx + yy < 22), T, 5); c.fill((r < 8.6) & (r > 7.6) & (xx + yy > 23), T, 4); c.fill((r < 10.3) & (r > 9.3) & (xx + yy > 27), T, 1)
    for a in range(0, 180, 30):                                                                                         # eight turned spokes
        dx, dy = np.cos(np.radians(a + 14)) * 7.6, np.sin(np.radians(a + 14)) * 7.6
        c.line(11 - dx, 12.5 - dy, 11 + dx, 12.5 + dy, C(T, 2 + (a % 60 == 0)))
    c.fill(r < 2.2, T, 4); c.dot(11, 12, C(T, 1)); c.dot(12, 13, C(T, 1))
    c.rect(20, 13, 21, 20, C(T, 3)); c.rect(20, 13, 20, 20, C(T, 4)); c.rect(18, 14, 24, 15, C(T, 2)); c.rect(18, 14, 24, 14, C(T, 4)); c.rect(19, 12, 23, 13, C('ivory', 3)); c.rect(19, 13, 23, 13, C('ivory', 1))   # flyer and bobbin
    c.line(11, 2, 21, 12, C('ivory', 2))
    rod(c, [(26, 21), (27, 6)], .7, T, 3); lay(c, lambda n: (ball(n, 27, 5, 4, 5, 'ivory', (4, 3, 2, 1)), n.rect(24, 7, 29, 7, C('madder', 2))))   # the distaff
    lay(c, lambda n: (n.map(20, y1 - 9, ['..sss.aaa..', '.srrrsabbba.', 'sssrrabaabbc', 'srrsrabbabbc', '.rrrr.bbbc..'], {'s': C('ivory', 4), 'r': C('ivory', 2), 'a': C('woad', 3), 'b': C('woad', 2), 'c': C('woad', 1)}),
                      n.rect(19, y1 - 5, 31, y1, C('hide', 2)), [n.rect(x, y1 - 4 + (x // 3) % 2 * 2, x + 1, y1 - 4 + (x // 3) % 2 * 2, C('hide', 4)) for x in range(20, 30, 3)], n.rect(19, y1 - 5, 31, y1 - 5, C('hide', 4)), n.rect(19, y1, 31, y1, C('hide', 0))))   # the basket
    return stand(c, 2, 1)


def table_two(frame):
    """Her breakfast and his supper, off the same pot, at the same six o'clock."""
    c, yy, xx, cx, y1 = piece(2, 2, 8)
    for x in (4, 27):
        leg(c, x, 25, y1, 3, T, 2)
    c.rect(5, 25, 28, 29, C(T, 1)); c.rect(5, 29, 28, 29, C(T, 0))
    top(c, 2, 9, 31, 24, 341, 3, T, 3, (16,))
    cloth = (xx >= 6) & (xx <= 27) & (yy >= 9) & (yy <= 28)                                                              # a runner in red check, mended in blue
    c.fill(cloth, 'ivory', 3); c.fill(cloth & (((xx - 6) % 6 < 2) ^ (yy % 6 < 2)), 'madder', 3); c.fill(cloth & ((xx - 6) % 6 < 2) & (yy % 6 < 2), 'madder', 2); c.fill(cloth & (yy > 24), 'ivory', 2); c.fill(cloth & (yy > 24) & ((xx - 6) % 6 < 2), 'madder', 1); c.fill(cloth & (yy == 28), 'ivory', 1); c.fill(cloth & (yy == 24), 'ivory', 4)
    c.rect(24, 21, 26, 22, C('woad', 2))
    for x, y, lid in ((7, 12, False), (20, 17, True)):                                                                    # one steaming, one under a plate for whoever is late
        lay(c, lambda n: n.map(x, y, ['.45554.', '4ssssr3', '4rsssr3', '3333332', '.22221.'] if not lid else ['...9...', '.45554.', '4555554', '3333332', '.22221.'], {**K, **{q: C('ash', int(q)) for q in '12345'}}), line=('madder', 0))
        c.map(x + 7 if not lid else x - 2, y + 1, ['g', 'h', 'h', 'i'], STEEL)
    lay(c, lambda n: n.map(18, 6, ['..44..', '.4333b', '.3443b', '.baab.', '.44443', '.44432', '..332.'], {**{q: C('plaster', int(q) + 1) for q in '234'}, 'a': C('woad', 2), 'b': C('woad', 3)}), line=('madder', 0))   # the milk
    c.rect(13, 12, 16, 13, C('gilt', 1)); c.rect(13, 12, 15, 12, C('gilt', 3)); f = candle(c, 14, 11, 4, frame)
    return c, f


def mitten(c, x, y, h, ramp, t, left):
    """One mitten hung by its cuff: `h` px from peg to tip."""
    w = max(3, round(h * .62))
    cuff = max(1, round(h * .24))
    c.rect(x, y, x + w - 1, y + h - 1, C(ramp, t)); c.rect(x, y, x, y + h - 2, C(ramp, t + 1)); c.rect(x + w - 1, y + 1, x + w - 1, y + h - 2, C(ramp, t - 1)); c.rect(x + 1, y + h - 1, x + w - 2, y + h - 1, C(ramp, t - 1))
    c.dot(x, y + h - 1, -1); c.dot(x + w - 1, y + h - 1, -1); c.rect(x, y, x + w - 1, y + cuff - 1, C('ivory', 3)); c.rect(x + w - 1, y, x + w - 1, y + cuff - 1, C('ivory', 1))
    n, a = max(2, h // 3), y + cuff + max(1, h // 6)
    for i in range(n):
        for k in range(max(1, w // 4)):
            c.dot(x - 1 - k if left else x + w + k, a + i + (k if i else 0), C(ramp, t + (left and i == 0) - (not left)))


def mittens_line():
    """Every size there is, smallest first; and one pair over that nobody on the pass will own up to."""
    c = Cel(82, 34)
    sag = lambda x: 8 + int(round(1.6 * np.sin((x - 3) / 75 * np.pi)))
    for x in range(3, 79):
        c.dot(x, sag(x), C('hide', 4)); c.dot(x, sag(x) + 1, C(T, 0))
    for x in (3, 78):
        c.dot(x, 7, C(IRON, 4)); c.dot(x, 8, C(IRON, 1))
    x = 7
    for h, ramp, t in ((5, 'madder', 2), (6, 'woad', 2), (7, 'straw', 1), (8, 'moss', 2), (15, 'pelt', 3)):
        w = max(3, round(h * .62)); thumb = max(1, w // 4)
        for left in (True, False):
            at = x + (thumb if left else 0)
            lay(c, lambda n: mitten(n, at, sag(at) + 1, h, ramp, t, left), line=(OAK, 0))
            c.rect(at + w // 2, sag(at) - 1, at + w // 2, sag(at) + 1, C('hide', 4))
            if h > 12:                                                                                                    # its tip, worn through and darned in red
                c.map(at + 2, sag(at) + 11, ['r.r.r', '.r.r.', 'r.r.r'], {'r': C('madder', 3)})
                c.rect(at, sag(at) + 7, at + w - 1, sag(at) + 7, C('ivory', 3)); c.rect(at, sag(at) + 9, at + w - 1, sag(at) + 9, C('woad', 2))
            x = at + w + (0 if left else thumb) + (1 if left else 3)
    return hang(c, 5)


def slate_notes():
    """Chalk in two hands, one round, one in a hurry, each under the last; there is a corner nobody ever rubs out."""
    c = Cel(34, 34)
    c.rect(3, 7, 29, 25, C(T, 3)); c.rect(3, 7, 29, 7, C(T, 5)); c.rect(3, 7, 3, 25, C(T, 4)); c.rect(3, 25, 29, 25, C(T, 1)); c.rect(29, 8, 29, 25, C(T, 1))
    c.rect(5, 9, 27, 23, C('slate', 0)); c.rect(5, 9, 27, 9, C('ink', 0)); c.rect(6, 19, 15, 22, C('slate', 1))
    g = rng(351)
    for k, (y, a, b, round_) in enumerate(((11, 7, 19, 1), (14, 13, 25, 0), (17, 7, 15, 1), (20, 17, 24, 0))):
        x = a
        while x < b:
            n = int(g.integers(2, 5))
            for i in range(min(n, b - x)):
                c.dot(x + i, y + ((i % 2) if round_ else (i == n - 1)), C('slate', 5 if round_ else 4))
            x += n + 1
    c.map(23, 17, ['5.5', '555', '.5.'], {'5': C('madder', 4)})
    c.line(28, 25, 26, 30, C('hide', 3)); c.rect(26, 28, 26, 30, C('plaster', 5))
    c.rect(15, 5, 17, 6, C(IRON, 3)); c.dot(16, 5, C(IRON, 4))
    return hang(c, 2)


FERN = ['i.......', '.i.i....', 'i.ii....', '.iii..i.', 'i.iii.i.', '.i.iiii.', 'iii.iiii']


def window_frost(kind):
    """Small panes, frost grown up them in ferns; the sill has a candle for whoever is still on the pass, or a lily that likes the draught."""
    c = Cel(22, 34)
    paint = 'madder'
    c.rect(1, 4, 20, 21, C(paint, 2)); c.rect(1, 4, 20, 4, C(paint, 4)); c.rect(1, 4, 1, 21, C(paint, 3)); c.rect(20, 5, 20, 21, C(paint, 0)); c.rect(3, 6, 18, 20, C(OAK, 0))
    day = {'a': C('ice', 4), 'b': C('ice', 3), 'c': C('ice', 2)}
    for y in range(7, 20):
        for x in range(4, 18):
            q = 'a' if x + y < 17 else 'b' if x + y < 27 else 'c'
            c.dot(x, y, day[q]); c.glow[y, x] = C('blue', 1 if x + y < 26 else 0)
    ice = (C('ice', 5), C('hoar', 3)); rime = (C('hoar', 4), C('hoar', 2))
    for x, y, flip in ((4, 13, False), (10, 13, True), (4, 7, False)) if kind == 'candle' else ((4, 13, False), (10, 13, True), (10, 7, True)):   # frost: from the corners in
        c.map(x, y, FERN if y > 7 else FERN[::-1][:4], {'i': ice if y > 7 else rime}, flip)
    for y in range(17, 20):
        for x in range(4, 18):
            if (x * 3 + y * 5) % 7 < 4 - (19 - y):
                c.map(x, y, ['i'], {'i': ice})
    c.rect(10, 6, 11, 20, C(paint, 2)); c.rect(10, 6, 10, 20, C(paint, 3)); c.rect(11, 7, 11, 20, C(paint, 0)); c.rect(4, 13, 17, 13, C(paint, 1))
    c.rect(1, 21, 20, 22, C(T, 3)); c.rect(1, 21, 20, 21, C(T, 5)); c.rect(2, 23, 19, 23, C(T, 0))
    if kind == 'candle':
        c.rect(13, 20, 16, 21, C('gilt', 1)); c.rect(13, 20, 15, 20, C('gilt', 3)); candle(c, 14, 19, 4)
    else:
        c.map(12, 10, ['..w.w...', '.wiyiw..', '..wyw.w.', '...m.wyw', '.m.m..w.', '.mmm.m..', '..mmmm..', '.rrrrrr.', '.rqqqqp.', '..rqqp..', '..rqpp..'], {'w': (C('ice', 5), C('hoar', 4)), 'i': (C('ice', 3), C('hoar', 3)), 'y': (C('straw', 3), C('straw', 2)), 'm': C('moss', 2), 'r': C('tan', 3), 'q': C('tan', 2), 'p': C('tan', 1)})
    return c, {'foot': [11, 33], 'hung': True, 'panes': [4, 7, 14, 13]}


def dresser_painted():
    """Blue, then red, then flowers on the red: it was a plain cupboard until the winter of the long snow. Salves above, everybody's scarves below."""
    c, yy, xx, cx, y1 = piece(2, 1, 32)
    B, R_ = 'woad', 'madder'
    c.rect(4, 6, 29, y1 - 1, C(B, 2)); c.rect(4, 6, 4, y1 - 1, C(B, 3)); c.rect(29, 6, 29, y1 - 1, C(B, 0)); c.rect(6, 8, 27, 24, C('ink', 0)); c.rect(7, 9, 27, 24, C(OAK, 0))
    for y in (15, 24):
        c.rect(6, y, 27, y, C(B, 3)); c.rect(6, y + 1, 27, y + 1, C(B, 0))
    for x, ramp, t in ((8, 'ash', 4), (13, 'tan', 3), (18, 'ash', 3), (23, 'moss', 3)):                                      # salves, a rag tied over each
        jar(c, x, 14, ramp, t, 4, 5); c.rect(x, 9, x + 3, 9, C((R_, B, 'ivory', R_)[x % 4], 3))
    for k, x in enumerate((7, 14, 21)):                                                                                    # plates on their rims
        lay(c, lambda n: n.map(x, 17, ['.4554.', '45aa53', '4aaaa3', '45aa53', '.3332.'], {**{q: C('plaster', int(q)) for q in '2345'}, 'a': C((B, R_, B)[k], 2)}), line=(OAK, 0))
    c.rect(4, 26, 29, 28, C(B, 2)); c.rect(3, 26, 30, 26, C(B, 4)); c.rect(3, 27, 30, 27, C(B, 3)); c.rect(3, 28, 30, 28, C(B, 0)); worn(c, 3, 30, 26, 9, 5)
    for x in (6, 17):
        c.rect(x, 31, x + 9, y1 - 4, C(R_, 2)); c.rect(x, 31, x + 9, 31, C(R_, 0)); c.rect(x, 31, x, y1 - 4, C(R_, 0)); c.rect(x + 1, y1 - 4, x + 9, y1 - 4, C(R_, 3)); c.rect(x + 9, 32, x + 9, y1 - 4, C(R_, 3))
        c.map(x + 2, 33, ['..w..', '.wyw.', '..w..', 'm.m.m', '.mmm.', '..m..', '..m..'], {'w': C('ivory', 3), 'y': C('straw', 3), 'm': C('moss', 3)})
    c.dot(15, 38, C('gilt', 3)); c.dot(17, 38, C('gilt', 3))
    c.map(18, y1 - 7, ['.g', 'gg', 'gh', '.g', 'gg', 'g.'], {'g': C('woad', 3), 'h': C('ivory', 3)})                           # a scarf, caught in the door
    c.rect(4, y1 - 2, 29, y1, C(B, 1)); c.rect(4, y1, 29, y1, C(B, 0)); c.rect(11, y1 - 1, 22, y1, C('ink', 0))
    c.rect(2, 4, 31, 6, C(B, 2)); c.rect(2, 4, 31, 4, C(B, 4)); c.rect(2, 6, 31, 6, C(B, 0))
    for x in range(4, 30, 5):
        c.dot(x, 5, C('straw', 2)); c.dot(x + 2, 5, C(R_, 3))
    lay(c, lambda n: n.map(6, 0, ['...22222....', '..2333332...', '.233443331..', '.222222222..'], {q: C('hide', int(q)) for q in '1234'}))   # a hatbox, a basket
    lay(c, lambda n: n.map(20, 1, ['.w.a.w..', 'wwaaaww.', '34343432'], {'w': C('ivory', 3), 'a': C('madder', 3), **{q: C('thatch', int(q)) for q in '234'}}))
    return stand(c, 2, 1)


def poles_snow():
    """What stands by the door: poles, a shovel, two snowshoes, and a broom for whoever comes in without knocking it off."""
    c, yy, xx, cx, y1 = piece(1, 1, 22)
    def shoe(n, x, y):
        m = ellipse(n.h, n.w, x, y, 3.6, 7)
        n.fill(m, T, 4); n.fill(ellipse(n.h, n.w, x, y, 2.6, 6), OAK, 1)
        for j in range(-5, 6, 2):
            for i in range(-2, 3):
                if ellipse(n.h, n.w, x, y, 2.6, 6)[y + j, x + i]:
                    n.dot(x + i, y + j, C('hide', 4))
        n.rect(x, y - 5, x, y + 5, C('hide', 4)); n.line(x, y + 7, x, y + 10, C(T, 4))
    lay(c, lambda n: (n.line(4, 3, 6, y1, C(T, 4)), n.map(2, y1 - 7, ['.ccc.', 'c.c.c', '.ccc.'], K), n.rect(3, 2, 5, 4, C('madder', 3))))
    lay(c, lambda n: (n.line(13, 2, 11, y1, C(T, 4)), n.map(9, y1 - 7, ['.ccc.', 'c.c.c', '.ccc.'], K), n.rect(12, 1, 14, 3, C('madder', 3))))
    lay(c, shoe, 8, 13)
    lay(c, lambda n: (n.rect(1, y1 - 6, 16, y1 - 1, C(T, 2)), n.rect(1, y1 - 6, 16, y1 - 6, C(T, 4)), n.rect(1, y1 - 1, 16, y1 - 1, C(T, 0)), n.rect(1, y1 - 3, 16, y1 - 3, C(T, 1)), n.rect(4, y1 - 5, 5, y1 - 4, C('ice', 4)), n.rect(9, y1, 14, y1, C('ice', 3))))
    return stand(c, 1, 1)


def boots_row():
    """Toes to the warm, biggest to smallest, stuffed with last week's news."""
    c, yy, xx, cx, y1 = piece(2, 1, 2)
    c.rect(2, y1 - 1, 31, y1, C(T, 2)); c.rect(2, y1 - 1, 31, y1 - 1, C(T, 4)); c.rect(2, y1, 31, y1, C(T, 0))
    boot = ['..sr.r..', '.srsrr..', '.3443...', '.2332...', '.3432...', '.3332...', '.3322...', '.33321..', '.333332.', '.2222221', '.1111111']
    for x, by, cut, ramp in ((23, 0, 5, 'tan'), (13, 1, 3, 'boot'), (3, 0, 0, 'boot')):                                     # his, hers, and one pair kept from when they were small
        rows = boot[:3] + boot[3 + cut:]
        for back in (1, 0):
            lay(c, lambda n: n.map(x + back * 2, y1 - 1 - len(rows) - back, rows, {**{q: C(ramp, max(0, int(q) - by - back)) for q in '1234'}, 's': C('ivory', 4 - back), 'r': C('ivory', 2)}))
    return stand(c, 2, 1)


def rug_rag():
    """Woven from what was past mending: every stripe was somebody's sleeve."""
    w, h = 4 * 16, 3 * 16
    c = Cel(w + 2, h + 2)
    yy, xx = rooms.grid_of(c)
    pull = np.round((noise(c.h, c.w, 30, 361) - .5) * 2.4).astype(int)
    m = (xx >= 5) & (xx <= w - 4) & (yy >= 3 + pull) & (yy <= h - 2 + pull)
    g = rng(363)
    dyes = [('madder', 1), ('ivory', 1), ('woad', 1), ('madder', 2), ('linen', 1), ('woad', 0), ('ivory', 2), ('moss', 1), ('woad', 2)]
    x, last = 5, -1
    while x < w - 3:
        n, k = int(g.integers(2, 7)), int(g.integers(len(dyes)))
        k = (k + 1) % len(dyes) if k == last else k
        last = k
        s = m & (xx >= x) & (xx < x + n)
        c.fill(s, *dyes[k]); c.fill(s & ((yy + x) % 6 == 0), dyes[k][0], dyes[k][1] + 1); c.fill(s & ((yy + x) % 6 == 3), dyes[k][0], max(0, dyes[k][1] - 1)); c.fill(s & (xx == x + n - 1), dyes[k][0], max(0, dyes[k][1] - 1))
        x += n
    c.fill(m & ~move(m, 0, -1), 'woad', 0); c.fill(m & ~move(m, 0, 1), 'ivory', 1)
    for y in range(5, h - 3, 3):
        for x, way in ((4, -1), (w - 3, 1)):
            for i in range(1 + int(g.integers(0, 3))):
                c.dot(max(1, min(c.w - 2, x + i * way)), y, C('ivory', 2 - (i > 1)))
    return c, {'foot': [c.w // 2, c.h - 1], 'cells': [4, 3], 'flat': True}


def rug_fleece(w=3, h=2, ramp='ivory', t=3, seed=371):
    """A fleece, whole, its curls gone flat where somebody sits and thinks."""
    c = Cel(w * 16 + 2, h * 16 + 2)
    yy, xx = rooms.grid_of(c)
    cx, cy = c.w / 2 - .5, c.h / 2 - .5
    a = np.arctan2((yy - cy) / (h * 8 - 2), (xx - cx) / (w * 8 - 2))
    r = np.hypot((yy - cy) / (h * 8 - 2), (xx - cx) / (w * 8 - 2))
    edge = .72 + .34 * np.abs(np.sin(a * 2)) ** 2 + .16 * (np.cos(a) < -.93) + .12 * (np.cos(a) > .97) - .05 * np.abs(np.sin(a * 11)) - .04 * np.abs(np.sin(a * 5 + 1))
    m = r < edge
    m[0], m[-1], m[:, 0], m[:, -1] = 0, 0, 0, 0
    curls = noise(c.h, c.w, 4, seed, 3)
    c.fill(m, ramp, t); c.fill(m & (curls > .62), ramp, t + 1); c.fill(m & (curls < .32), ramp, t - 1)
    c.fill(m & (r > edge - .16) & (curls < .55), ramp, t - 1); c.fill(m & (np.hypot((xx - cx - 3) / (w * 4), (yy - cy) / (h * 4)) < 1) & (curls > .4), ramp, t - 1 + (curls > .62))
    c.fill(m & ~move(m, 0, -1), ramp, t - 2); c.fill(m & ~move(m, -1, 0), ramp, t - 2)
    return c, {'foot': [c.w // 2, c.h - 1], 'cells': [w, h], 'flat': True}


def painted(piece, ramp):
    """One of ours, given a coat of paint: its wood in `ramp`."""
    cel, facts = piece
    was = cel.c // 8 == RAMP[T]
    cel.c = np.where(was, RAMP[ramp] * 8 + np.clip(cel.c % 8 - 1, 0, 4), cel.c)
    return cel, facts


def skis():
    stoves, tables, trestles = [stove_tiled(i) for i in range(6)], [table_two(i) for i in range(4)], [skis_trestles(i) for i in range(4)]
    return {'stove_tiled': stand(stoves, 5, 1, flame=[23, 40], burns='hearth', steam=[29, 12]), 'bed_box': bed_box(), 'covers_box': bedclothes(bed_box, 10, 27, 37, 50, ('plaster', 3)),
            'skis_trestles': stand([c for c, _ in trestles], 4, 1, flame=trestles[0][1]), 'table_two': stand([c for c, _ in tables], 2, 2, flame=tables[0][1], steam=[10, 10]),
            'wheel_wool': wheel_wool(), 'mittens_line': mittens_line(), 'slate_notes': slate_notes(), 'window_frost': window_frost('lily'), 'window_vigil': window_frost('candle'),
            'dresser_painted': dresser_painted(), 'poles_snow': poles_snow(), 'boots_row': boots_row(), 'rug_rag': rug_rag(), 'rug_fleece': rug_fleece(),
            'chair_right_painted': painted(chair('right'), 'madder'), 'chair_left_painted': painted(chair('left'), 'woad')}


# ---- the hut: split pine on end, moss in every gap, rounds of the same trees underfoot; room for one, and one


def hut_wall(c):
    """Trunks split and stood on end, their flat side in. The moss was put in to stop the wind, and has moved in."""
    g = rng(401)
    x = -4
    while x < c.w:
        n, t = int(g.integers(9, 15)), 2 + int(g.random() < .35)
        for i in range(n - 1):
            c.rect(x + i, 4, x + i, 31, C('russet', max(0, t + (1 if i == 0 else 0 if i < n * .62 else -1 if i < n - 2 else -2))))
        for _ in range(int(g.integers(1, 4))):                                # the wedge went crooked here and there
            y, m = int(g.integers(6, 20)), int(g.integers(5, 11)); a = x + int(g.integers(2, n - 3))
            c.rect(a, y, a, y + m, C('russet', max(0, t - 1))); c.rect(a + 1, y + 2, a + 1, y + m - 1, C('russet', t + 1 if g.random() < .5 else t))
        if g.random() < .4:
            c.map(x + 2, int(g.integers(9, 23)), ['.dd.', 'dkkd', 'dkkd', '.dd.'], {'d': C('russet', t - 1), 'k': C('russet', 0)})
        a = x + n - 1
        c.rect(a, 4, a, 31, C('moss', 0))
        y = 4 + int(g.integers(0, 5))
        while y < 31:
            m = int(g.integers(3, 9))
            for j in range(y, min(31, y + m)):
                c.dot(a, j, C('moss', 2 if j < y + 2 else 1))
            if m > 5:                                                         # and swells where it is happy
                c.rect(a - 1, y + 1, a - 1, y + m - 3, C('moss', 2)); c.dot(a - 1, y + 1, C('moss', 3)); c.rect(a + 1, y + 2, a + 1, y + m - 3, C('moss', 1))
            y += m + int(g.integers(0, 4))
        x += n
    yy, xx = rooms.grid_of(c)
    low = yy > 29.5 - 2.6 * noise(c.h, c.w, 7, 403, 60)
    c.fill(low, 'moss', 1); c.fill(low & ~move(low, 0, 1) & (noise(c.h, c.w, 4, 405) > .42), 'moss', 2); c.rect(0, 31, c.w - 1, 31, C('moss', 0))
    plate(c, 407, 'russet', 2)


def hut_floor(c, w):
    """Rounds sawn off the same pines, set in earth and trodden level; the rings are still counting."""
    yy, xx = rooms.grid_of(c)
    c.fill(xx >= 0, 'soil', 1); c.fill(noise(c.h, c.w, 9, 411) > .7, 'moss', 1)
    g = rng(413)
    discs = []
    for r in (9.5, 8, 6.6, 5.4, 4.4, 3.4, 2.5):
        for _ in range(2600):
            x, y = g.uniform(-3, c.w + 3), g.uniform(-2, c.h + 2)
            if all(np.hypot(x - a, (y - b) * 1.14) > r + q + .3 for a, b, q in discs):
                discs.append((x, y, r))
    for x, y, r in discs:
        far = np.hypot(xx - x, (yy - y) * 1.14)
        m = far <= r
        lived = w[int(np.clip(y, 0, c.h - 1)), int(np.clip(x, 0, c.w - 1))] > .3
        ramp = ('hide', 'hide', 'soil')[int(g.integers(3))]; t = 2 + int(lived and ramp == 'hide')
        c.fill(m, ramp, t); c.fill(m & (far > r - 1) & (xx + yy > x + y - r * .4), 'soil', 1 if r > 3 else 2)
        if r > 5:
            turn = np.arctan2(yy - y, xx - x) + g.uniform(0, 6.28)
            c.fill(m & (np.abs(far - r * .55) < .5) & (np.sin(turn) > -.2), 'soil', 2 if t > 2 else 1)
            if g.random() < .4:                                               # dried, and split to the heart
                a = g.uniform(0, 6.28); c.line(x, y, x + np.cos(a) * (r - 2), y + np.sin(a) * (r - 2) * .85, C('soil', 1))


ROBIN = {  # one bird, a hand high on a good day: how it stands, and what it is thinking about
    'left': ['..nnnn...', '.nnnnnn..', 'rrknnnnn.', 'yrrrnnnnm', '.rrrrnnmm', '.rrrwbmmm', '..rwwbm..', '...www...', '...l.l...'],
    'up': ['yrknnn...', '.rrnnnn..', 'rrrrnnnn.', 'rrrrnnnnm', '.rrrrnnmm', '.rrrwbmmm', '..rwwbm..', '...www...', '...l.l...'],
    'peck': ['.........', '.....nnm.', '....nnnmm', '..nnnnmmm', '.nnnnbmm.', 'rknrrwb..', 'rrrrwww..', 'y.rrww...', '...l.l...'],
    'round': ['...nnnn..', '..nnnnnn.', '.nnnnnkrr', 'mnnnnrrry', 'mmnnrrrr.', 'mmmbwrrr.', '..mbwwr..', '...www...', '...l.l...']}
FEATHERS = {'n': C('hide', 2), 'm': C('hide', 1), 'b': C('ash', 3), 'k': C('ink', 0), 'r': C('ember', 4), 'w': C('ivory', 4), 'y': C('straw', 2), 'l': C('russet', 0)}


def table_robin(frame):
    """A slab off the biggest one that fell. A cup at one end, a thimble at the other, and between them the owner of the house."""
    c, yy, xx, cx, y1 = piece(2, 1, 14)
    for x in (6, 24):
        leg(c, x, 19, y1, 4, 'russet', 2)
    c.rect(8, 23, 25, 24, C('russet', 1))
    m = (yy >= 13) & (yy <= 21) & (xx >= 2 + np.abs(yy - 16) // 3) & (xx <= 31 - np.abs(yy - 17) // 2)
    c.fill(m, 'hide', 3); c.fill(m & (yy == 13), 'hide', 4); c.fill(m & (yy >= 19), 'russet', 1); c.fill(m & (yy == 19), 'russet', 2); c.fill(m & (yy == 21), 'russet', 0)
    for y, a, b in ((15, 5, 17), (17, 12, 27), (16, 22, 28)):
        c.rect(a, y, b, y, C('hide', 2))
    lay(c, lambda n: n.map(4, 10, ['.4554..', '4rrrr4.', '35443.3', '354433.', '.3322..'], {**{q: C('moss', int(q) - 1) for q in '2345'}, 'r': C('cocoa', 1)}), line=('russet', 0))     # his cup
    lay(c, lambda n: n.map(27, 13, ['454', '343', '232'], {q: C('gilt', int(q) - 1) for q in '2345'}), line=('russet', 0))                                                            # and the thimble
    for x, y in ((13, 18), (17, 17), (20, 18), (22, 16), (15, 16)):
        c.dot(x, y, C('straw', 3))
    how = ('round', 'round', 'round', 'round', 'left', 'left', 'up', 'left', 'peck', 'left', 'peck', 'left', 'left', 'round')[frame]
    lay(c, lambda n: n.map(15, 7, ROBIN[how], FEATHERS), line=('russet', 0))
    return c


def stove_pot(frame):
    """An iron pot of a stove on three feet, its pipe out through the roof, where somebody warms both feet on it before breakfast."""
    c, yy, xx, cx, y1 = piece(2, 1, 44)
    I = IRON
    rubble(c, 2, y1 - 4, 31, y1, 421, 2, 5, (9, 14)); c.rect(1, y1 - 9, 32, y1 - 4, C(S, 2)); c.rect(1, y1 - 9, 32, y1 - 9, C(S, 3)); c.rect(1, y1 - 4, 32, y1 - 4, C(S, 0)); c.rect(12, y1 - 9, 12, y1 - 5, C(S, 1)); c.rect(23, y1 - 7, 23, y1 - 5, C(S, 1)); c.rect(14, y1 - 7, 21, y1 - 6, C('ash', 2))
    c.rect(18, 1, 23, 24, C('rust', 2)); c.rect(18, 1, 19, 24, C('rust', 3)); c.rect(18, 1, 18, 24, C('rust', 4)); c.rect(23, 1, 23, 24, C('rust', 1)); c.rect(22, 1, 22, 24, C('rust', 1))      # the pipe, gone the colour of the bird
    for y in (6, 16):
        c.rect(17, y, 24, y + 1, C(I, 3)); c.rect(17, y, 21, y, C(I, 4)); c.rect(17, y + 2, 24, y + 2, C(I, 0))
    for x0, x1_ in ((9, 7), (24, 26), (16, 16)):
        c.rect(min(x0, x1_), 46, max(x0, x1_) + 1, 47, C(I, 1)); c.rect(x1_, 47, x1_ + 1, y1 - 7, C(I, 2)); c.rect(x1_, 47, x1_, y1 - 7, C(I, 3))
    pot = (np.hypot((xx - 16.5) / 11.4, (yy - 36) / 11.6) <= 1) & (yy >= 26)
    c.fill(pot, I, 2)
    lit = np.hypot((xx - 12) / 11.4, (yy - 32) / 11.6)
    c.fill(pot & (lit < .8), I, 3); c.fill(pot & (np.hypot((xx - 9) / 2.2, (yy - 31.5) / 3.4) < 1), I, 4); c.fill(pot & (lit > 1.16), I, 1); c.fill(pot & (lit > 1.42), I, 0); c.fill(pot & ~move(pot, 0, -1), I, 0)
    c.rect(5, 34, 28, 35, C(I, 3)); c.rect(5, 34, 17, 34, C(I, 4)); c.rect(5, 36, 28, 36, C(I, 1))
    c.rect(6, 24, 27, 26, C(I, 2)); c.rect(6, 24, 27, 24, C(I, 4)); c.rect(6, 26, 27, 26, C(I, 0)); c.rect(24, 25, 27, 25, C(I, 1))
    mouth = (np.abs(xx - 16.5) <= 6.5) & (yy >= 29) & (yy <= 41) & ~((np.abs(xx - 16.5) > 5.5) & ((yy == 29) | (yy == 41)))          # its door, on the latch
    c.fill(grow(mouth), I, 0); c.fill(mouth, 'ember', 1); c.glow = np.where(mouth, C('ember', 1), c.glow)
    q = np.hypot((xx - 16.5) / 7, (yy - 41) / 9) + (noise(c.h, c.w, 3, 423) - .5) * .2
    m = mouth & (q < .8); c.fill(m, 'ember', 2); c.glow = np.where(m, C('ember', 2), c.glow)
    coals(c, 11, 22, 38, 41, frame, 7); fire(c, 16, 40, frame, .52)
    for x in (13, 17, 21):
        c.rect(x, 29, x, 41, C(I, 1)); c.glow[29:42, x] = -1
    c.rect(24, 34, 26, 35, C('gilt', 3)); c.dot(26, 35, C('gilt', 1))
    for x in (10, 13):                                                                                                                # breath holes
        c.rect(x, 27, x + 1, 27, C('ember', 4)); c.glow[27, x:x + 2] = C('ember', 4)
    lay(c, lambda n: n.map(5, 15, ['....cc....', '...c..c...', '..c....c..', '..3322....', '.4333221.2', '43332221.1', '433222111.', '.3222211..'], {**{q: C('copper', int(q)) for q in '1234'}, 'c': C(I, 3)}))
    lay(c, lambda n: (n.rect(24, 8, 28, 8, C(I, 4)), n.map(25, 9, ['srs', 'rsr', 'srs', 'rsr', 'srs', 'q.q'], {'r': C('madder', 3), 's': C('madder', 2), 'q': C('ivory', 3)})), line=('russet', 0))   # a scarf, drying; it would go round a thumb
    return c


def bed_log():
    """Four posts he felled, one blanket he knitted, and across the foot a second one, a hand wide, for a guest who sleeps standing up."""
    c, y1, x1 = bed_frame(6, 0, 'russet')
    for x in (2, x1 - 1):
        c.map(x, 0, ['44', '43'], {q: C('hide', int(q)) for q in '34'})
    pillow(c, 4, 8, x1 - 2, 13)
    c.rect(3, 14, x1 - 1, 17, C('ivory', 2)); c.rect(3, 17, x1 - 1, 17, C('ivory', 1)); c.rect(3, 14, 10, 14, C('ivory', 3))
    blanket(c, 3, 18, x1 - 1, y1 - 6, 'moss', 2, 431, 3, ('moss', 3))
    footboard(c, y1, x1, 'russet')
    c.rect(10, y1 - 9, 15, y1 - 4, C('madder', 2)); c.rect(10, y1 - 9, 15, y1 - 9, C('madder', 3)); c.rect(10, y1 - 7, 15, y1 - 7, C('ivory', 3)); c.rect(10, y1 - 4, 15, y1 - 4, C('madder', 1)); c.dot(11, y1 - 3, C('ivory', 2)); c.dot(13, y1 - 3, C('ivory', 2)); c.dot(15, y1 - 3, C('ivory', 2))
    return stand(c, 1, 2)


def hat_nest():
    """His good hat, on its peg, brim up: moss, down, a hair or two of his own, and post."""
    c = Cel(20, 34)
    c.rect(9, 5, 10, 7, C('hide', 4)); c.dot(10, 7, C('hide', 2))
    for i in range(6):
        c.dot(9 - i, 8 + i, C('hide', 3)); c.dot(10 + i, 8 + i, C('hide', 2))
    c.map(3, 12, ['....w....h.h..', '..mM.wmMm.h...', '.mMMmmMMwMmMt.', 'tMmmMMmwmMMmmt'], {'m': C('moss', 2), 'M': C('moss', 3), 'w': C('ivory', 4), 't': C('straw', 1), 'h': C('straw', 2)})
    c.map(1, 16, ['444444443333333322', '.3333333322222221.', '....bbbbbbbbbb....', '....RRrrrrrrqq....', '....RRrrrrrrqq....', '....4333322221....', '....4333322211....', '.....43322221.....', '.....33311221.....', '......22..21......'], {**{q: C('slate', int(q)) for q in '1234'}, 'b': C('slate', 0), 'R': C('madder', 3), 'r': C('madder', 2), 'q': C('madder', 1)})
    c.map(11, 11, ['iiiii', 'ihhii', 'iimmi', 'iimmi'], {'i': C('ivory', 4), 'h': C('ivory', 2), 'm': C('madder', 3)})
    return hang(c, 1)


def tally_silence():
    """A board ruled for a whole winter."""
    c = Cel(18, 34)
    c.rect(2, 6, 15, 26, C('russet', 3)); c.rect(2, 6, 15, 6, C('russet', 4)); c.rect(2, 26, 15, 26, C('russet', 1)); c.rect(15, 7, 15, 26, C('russet', 1)); c.rect(4, 8, 13, 24, C('ink', 1)); c.rect(4, 8, 13, 8, C('ink', 0))
    for i in range(4, 14):
        c.dot(i, 10 + (i % 4 < 2), C('slate', 4))
    for y in (17, 22):
        for x in (6, 8, 10, 12):
            c.dot(x, y, C('slate', 1))
    c.rect(5, 13, 5, 16, C('ivory', 4)); c.map(7, 12, ['..i..', 'i.i.i', '.iii.', '..i..', '..i..'], {'i': C('ivory', 3)})
    return hang(c, 1)


def shelf_birds():
    """Every robin he has carved: the first might be a potato. They get better, and then there is one that looks at you."""
    c = Cel(34, 34)
    c.rect(2, 21, 31, 22, C('russet', 3)); c.rect(2, 21, 31, 21, C('russet', 4)); c.rect(2, 23, 31, 23, C('russet', 0))
    for x in (6, 26):
        c.map(x, 23, ['22', '21', '1.'], {q: C('russet', int(q)) for q in '12'})
    wood = {'a': C('hide', 5), 'b': C('hide', 4), 'c': C('hide', 3), 'd': C('hide', 2), 'r': C('ember', 4), 'k': C('ink', 0), 'y': C('straw', 1), 'R': C('ember', 3)}
    for x, rows in ((3, ['..ab..', '.aabb.', 'aabbbc', 'abbbcc', '.bccc.']), (10, ['.ab...', 'yabb.c', '.abbcc', '.bbcc.', '..cc..']), (17, ['.abb..', 'yabbb.c', '.aabbcc', '.abbcc.', '..bcc..', '..d.d..']), (25, ['.bbb..', 'ykbbb..', '.rrbbcd', '.rrrbcc', '..aac..', '..d.d..'])):
        lay(c, lambda n: n.map(x, 21 - len(rows), rows, wood), line=('russet', 0))
    for x, ramp in ((7, 'straw'), (13, 'thatch'), (24, 'straw')):                                                                      # millet and a sunflower, for the long nights
        c.rect(x, 5, x, 8, C('hide', 3)); c.map(x - 2, 8, ['.3443', '34433', '34332', '.332.', '..2..'] if x != 13 else ['.434.', '4ddd3', '3dDd4', '4ddd3', '.343.'], {**{q: C(ramp, int(q) - (ramp == 'straw')) for q in '234'}, 'd': C('cocoa', 1), 'D': C('cocoa', 2)})
    return hang(c, 2)


def bench_carving(frame):
    """Half a log on four pegs, and on it a very small chair with nothing wrong with it. He says he is practising."""
    c, yy, xx, cx, y1 = piece(2, 1, 12)
    for x in (5, 26):
        leg(c, x, 18, y1, 3, 'russet', 2)
    m = (xx >= 2) & (xx <= 31) & (yy >= 13) & (yy <= 21)
    c.fill(m, 'hide', 3); c.fill(m & (yy == 13), 'hide', 4); c.fill(m & (yy > 17), 'russet', 1); c.fill(m & (yy == 18), 'russet', 2); c.fill(m & (yy == 21), 'russet', 0)
    c.rect(6, 15, 13, 15, C('hide', 2)); c.rect(18, 16, 27, 16, C('hide', 2))
    lay(c, lambda n: n.map(12, 4, ['5..5...', '5555...', '5..4...', '5444...', '555554.', '5444443', '4....3.', '4.4..3.', '..4..3.'], {q: C('hide', int(q)) for q in '345'}), line=('russet', 0))
    for x, y in ((8, 16), (21, 15), (24, 17), (10, 14)):                                                                               # shavings, up here and all over his boots
        c.map(x, y, ['.5', '54'], {q: C('hide', int(q)) for q in '45'})
    for x, y in ((9, y1), (14, y1 - 2), (17, y1), (21, y1 - 1)):
        c.map(x, y - 1, ['.5', '54'], {q: C('hide', int(q)) for q in '45'})
    c.map(20, 13, ['ggh...', '...rrr'], {'g': C('ash', 5), 'h': C('ash', 4), 'r': C('madder', 2)})
    c.rect(4, 13, 7, 14, C('gilt', 1)); c.rect(4, 13, 6, 13, C('gilt', 3)); f = candle(c, 5, 12, 3, frame)
    return c, f


def window_robin():
    """One pane rubbed clear from the inside, one from the outside, and a small round door, because it used to knock."""
    c = Cel(24, 34)
    P = 'pine'
    c.rect(1, 4, 22, 21, C(P, 2)); c.rect(1, 4, 22, 4, C(P, 4)); c.rect(1, 4, 1, 21, C(P, 3)); c.rect(22, 5, 22, 21, C(P, 0)); c.rect(3, 6, 20, 20, C('russet', 0))
    for y in range(7, 20):
        for x in range(4, 20):
            c.dot(x, y, C('ice', 4 if x + y < 18 else 3 if x + y < 29 else 2)); c.glow[y, x] = C('blue', 1 if x + y < 28 else 0)
    ice, rime = (C('ice', 5), C('hoar', 3)), (C('hoar', 4), C('hoar', 2))
    for x, y, rows, flip in ((4, 13, FERN, False), (12, 13, FERN, True), (12, 7, FERN[::-1][:5], True), (4, 7, FERN[::-1][:3], False)):
        c.map(x, y, rows, {'i': ice if y > 7 else rime}, flip)
    yy, xx = rooms.grid_of(c)
    clear = np.hypot(xx - 7.5, (yy - 12.5) * 1.05) < 3.1
    c.fill(clear, 'ice', 3); c.glow = np.where(clear, C('blue', 1), c.glow); c.fill(clear & (xx + yy < 19), 'ice', 4)
    c.rect(11, 6, 12, 20, C(P, 2)); c.rect(11, 6, 11, 20, C(P, 3)); c.rect(12, 7, 12, 20, C(P, 0))
    flap = np.hypot(xx - 16.5, (yy - 16.5)) < 3.6
    c.fill(flap, P, 3); c.glow = np.where(flap, -1, c.glow); c.fill(np.hypot(xx - 16.5, yy - 16.5) < 2.3, 'ink', 0); c.fill(flap & (yy == 13), P, 4); c.rect(14, 20, 19, 20, C('russet', 4))
    c.rect(1, 21, 22, 22, C('russet', 3)); c.rect(1, 21, 22, 21, C('russet', 5)); c.rect(2, 23, 21, 23, C('russet', 0))
    lay(c, lambda n: n.map(4, 19, ['.ss.s.', '455553', '.4433.'], {'s': C('straw', 2), **{q: C('plaster', int(q) - 1) for q in '345'}}), line=('russet', 0))
    return c, {'foot': [12, 33], 'hung': True, 'panes': [4, 7, 16, 13]}


def chair_barrel():
    """A herring cask with a side sawn out and a fleece dropped in: he has never got up from it in one go."""
    c, yy, xx, cx, y1 = piece(1, 1, 12)
    tub_ = (xx >= 1) & (xx <= 16) & (yy >= 3) & (yy <= y1) & ~((yy < 5) & ((xx < 3) | (xx > 14))) & ~((yy > y1 - 2) & ((xx < 3) | (xx > 14)))
    c.fill(tub_, 'hide', 2)
    for x, t in ((1, 3), (2, 4), (5, 1), (9, 1), (12, 1), (13, 1), (14, 1), (15, 1), (16, 0)):
        c.fill(tub_ & (xx == x), 'hide', t)
    c.fill(tub_ & (yy == 3), 'hide', 5); c.fill(tub_ & (yy == 4), 'hide', 4)
    inside = (xx >= 4) & (xx <= 13) & (yy >= 6) & (yy <= 17)
    c.fill(inside, 'russet', 0)
    fleece = (xx >= 3) & (xx <= 14) & (yy >= 7 + (xx % 5 == 0)) & (yy <= 20 + (xx % 3 > 0))
    curls = noise(c.h, c.w, 3, 441)
    c.fill(fleece, 'ivory', 3); c.fill(fleece & (curls > .6), 'ivory', 4); c.fill(fleece & (curls < .36), 'ivory', 2); c.fill(fleece & (yy == 15), 'ivory', 1); c.fill(fleece & (xx > 12), 'ivory', 1); c.fill(fleece & (yy > 19), 'ivory', 1)
    for y in (22, y1 - 2):
        c.fill(tub_ & (yy == y), IRON, 2); c.fill(tub_ & (yy == y) & (xx < 7), IRON, 4)
    return stand(c, 1, 1)


def wood_wall():
    """Split birch to the shoulder; it is how he counts what is left of winter."""
    c, yy, xx, cx, y1 = piece(2, 1, 16)
    c.rect(3, 6, 30, y1, C('ink', 0))
    g = rng(451)
    y, j = y1 - 5, 0
    while y > 2:
        x = 2 + (j % 2) * 3
        while x < 27:
            k = int(g.integers(4)); t = int(g.random() < .4)
            rows = [['.3443.', '344443', '343343', '344433', '.3332.'], ['444443', '343433', '.34333', '..332.'], ['..443.', '.34443', '344333', '333322'], ['.3443.', '344333', '343332', '.3322.']][k]
            c.map(x, y + (5 - len(rows)), rows, {q: C('hide', int(q) - t) for q in '234'}); c.rect(x + 1, y + 4, x + 4, y + 4, C('russet', 0))
            x += 6
        y -= 4; j += 1
    for x in (1, 30):
        leg(c, x, 3, y1, 3, 'russet', 2)
    return stand(c, 2, 1)


def rug_braid():
    """Plaited out of rags and sewn round and round until the rags ran out, or the winter."""
    w, h = 4 * 16, 3 * 16
    c = Cel(w + 2, h + 2)
    yy, xx = rooms.grid_of(c)
    far = np.hypot((xx - c.w / 2 + .5) / (w / 2 - 1.5), (yy - c.h / 2 + .5) / (h / 2 - 2))
    turn = np.arctan2(yy - c.h / 2, xx - c.w / 2) / np.pi + 1
    for k, (ramp, t) in enumerate((('madder', 2), ('ivory', 1), ('moss', 1), ('madder', 1), ('ivory', 1), ('moss', 2), ('moss', 1))):
        m = (far <= 1) & (np.clip((far * 7).astype(int), 0, 6) == k)
        c.fill(m, ramp, t); c.fill(m & ((turn * (5 + 5 * k) + far * 7) % 1 < .16), ramp, max(0, t - 1)); c.fill(m & (far * 7 % 1 > .74), ramp, max(0, t - 1)); c.fill(m & (far * 7 % 1 < .3) & (xx + yy < c.w / 2 + c.h / 2), ramp, t + 1)
    c.fill((far <= 1) & (far > .965), 'moss', 0)
    return c, {'foot': [c.w // 2, c.h - 1], 'cells': [4, 3], 'flat': True}


def tracks_robin():
    """Ash, and who has been through it."""
    c = Cel(50, 18)
    foot = {'i': C('ash', 2)}
    for x, y, flip in ((3, 3, 0), (9, 7, 1), (15, 4, 0), (21, 8, 1), (28, 6, 0), (34, 10, 1), (41, 9, 0)):
        c.map(x, y, ['i.i', '.i.', '.i.'] if not flip else ['.i.', '.i.', 'i.i'], foot)
    return c, {'foot': [25, 17], 'cells': [3, 1], 'flat': True}


def hut():
    tables, stoves, benches = [table_robin(i) for i in range(14)], [stove_pot(i) for i in range(6)], [bench_carving(i) for i in range(4)]
    return {'table_robin': stand(tables, 2, 1, steam=[7, 11], fps=2.5), 'stove_pot': stand(stoves, 2, 1, flame=[16, 36], burns='hearth', steam=[14, 18]),
            'bed_log': bed_log(), 'covers_log': bedclothes(bed_log, 5, 16, 17, 32, ('ivory', 2)), 'hat_nest': hat_nest(), 'tally_silence': tally_silence(), 'shelf_birds': shelf_birds(),
            'bench_carving': stand([c for c, _ in benches], 2, 1, flame=benches[0][1]), 'window_robin': window_robin(), 'chair_barrel': chair_barrel(), 'wood_wall': wood_wall(), 'rug_braid': rug_braid(), 'tracks_robin': tracks_robin()}


LOOKS = {'skis': (skis_wall, skis_floor, 'timber'), 'hut': (hut_wall, hut_floor, 'russet')}
SHELLS = {  # look, the room's cells, its fires (px from the inner wall's left end), the cells feet go to
    'skis': ('skis', 20, 12, [20], [(6, 4), (12, 6), (15, 4)]),
    'hut': ('hut', 13, 10, [48], [(4, 4), (8, 5), (9, 3)], 6),
}
CROSSED = {'skis': ('timber', 2)}


def everything():
    rooms.LOOKS.update(LOOKS)
    rooms.SHELLS.update(SHELLS)
    out = {}
    for name in SHELLS:
        out[name] = rooms.shell(name)
        if name in CROSSED:
            ends(out[name][0], *SHELLS[name][1:3], *CROSSED[name])
    out.update(skis())
    out.update(hut())
    return out


if __name__ == '__main__':
    pack('indoors_frostgate', everything())
