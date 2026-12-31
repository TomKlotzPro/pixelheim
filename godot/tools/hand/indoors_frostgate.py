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
    sag = lambda x: 10 + int(round(1.6 * np.sin((x - 3) / 75 * np.pi)))
    for x in range(3, 79):
        c.dot(x, sag(x), C('hide', 4)); c.dot(x, sag(x) + 1, C(T, 0))
    for x in (3, 78):
        c.dot(x, 9, C(IRON, 4)); c.dot(x, 10, C(IRON, 1))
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


FERN = ['i.......', '.i...i..', 'i.i.i...', '.iii..i.', 'i.iii.i.', '.i.iiii.', 'iiiiiiii']


def frost(c, x, y, rows, lamp, flip=False):
    """Ferns of ice, white by day; at night blue, and gold where the candle at `lamp` finds them."""
    for j, row in enumerate(rows):
        for i, q in enumerate(row[::-1] if flip else row):
            if q == 'i' and c.c[y + j, x + i] // 8 == RAMP['ice']:
                far = np.hypot(x + i - lamp[0], y + j - lamp[1])
                c.dot(x + i, y + j, C('ice', 5)); c.glow[y + j, x + i] = C('flame', 3) if far < 3.4 else C('amber', 4) if far < 5 else C('copper', 4) if far < 6.4 else C('hoar', 2 if j > 1 else 1)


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
    lamp = (14, 14) if kind == 'candle' else (40, 14)
    for x, y, rows, flip in ((4, 13, FERN, False), (10, 13, FERN, True), (4, 7, FERN[::-1][2:5], False), (10, 7, FERN[::-1][3:6], True)):
        frost(c, x, y, rows, lamp, flip)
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
    """Two poles and a snowshoe, dripping in their tray. The other shoe is still up on the pass."""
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
    for x, h, ramp, t in ((3, 11, 'boot', 3), (14, 9, 'tan', 2), (25, 5, 'boot', 2)):                                      # his, hers, and one pair kept from when they were small
        n_ = 5 if h > 6 else 3                                                                                             # how thick the leg, how long the toe
        for dx, dark in ((3 if h > 6 else 2, 1), (0, 0)):
            def boot(n):
                y0 = y1 - 1 - h
                n.rect(x + dx, y0, x + dx + n_ - 1, y1 - 2, C(ramp, t - dark)); n.rect(x + dx, y0, x + dx, y1 - 2, C(ramp, t + 1 - dark)); n.rect(x + dx + n_ - 1, y0 + 2, x + dx + n_ - 1, y1 - 5, C(ramp, t - 1 - dark))
                n.rect(x + dx + n_, y1 - 4 + (h < 6), x + dx + n_ + 1, y1 - 2, C(ramp, t - dark)); n.rect(x + dx + 1, y1 - 2, x + dx + n_ + 1, y1 - 2, C(ramp, max(0, t - 2)))
                n.rect(x + dx, y0, x + dx + n_ - 1, y0 + (h > 6), C('ivory', 4 - dark)); n.dot(x + dx + n_ - 1, y0 + (h > 6), C('ivory', 2))
            lay(c, boot)
    return stand(c, 2, 1)


def trough_lilies():
    """Frost lilies, as far from the stove as the room goes: she grows them for coughs. They shut if one opens the oven."""
    c, yy, xx, cx, y1 = piece(2, 1, 16)
    B = 'woad'
    c.rect(3, y1 - 10, 30, y1 - 7, C('cocoa', 0)); c.rect(4, y1 - 10, 29, y1 - 8, C('cocoa', 1))
    for x0, y0, x1_ in ((7, 9, 8), (12, 4, 13), (18, 8, 17), (22, 3, 21), (27, 9, 26)):
        c.line(x1_, y1 - 9, x0, y0 + 4, C('pine', 2)); c.line(x1_ + 1, y1 - 9, x0 + 1, y0 + 5, C('pine', 1))
        for way in (-1, 1):                                                                                                # leaves, thin as knives
            c.line(x1_, y1 - 9, x1_ + way * 3, y1 - 15, C('pine', 3 if way < 0 else 2))
    white, blue, eye = (C('ice', 5), C('ice', 5)), (C('ice', 3), C('hoar', 3)), (C('straw', 3), C('straw', 3))
    for x, y, rows in ((7, 9, ['w...w', 'wi.iw', '.wyw.', '.iwi.', '..b..']), (12, 4, ['..w..', 'w.w.w', 'wiyiw', '.wiw.', '..b..']), (18, 8, ['.w.w.', '.wiw.', '.iwi.', '..b..']), (22, 3, ['w.w.w', 'wiwiw', '.wyw.', '.iwi.', '..b..']), (27, 9, ['..w..', 'w.w.w', 'wiyiw', '.iwi.', '..b..'])):
        lay(c, lambda n: n.map(x - 2, y, rows, {'w': white, 'i': blue, 'y': eye, 'b': C('pine', 3)}), line=('ice', 0))
    c.rect(2, y1 - 8, 31, y1 - 1, C(B, 2)); c.rect(2, y1 - 8, 31, y1 - 8, C(B, 4)); c.rect(2, y1 - 7, 31, y1 - 7, C(B, 3)); c.rect(2, y1 - 1, 31, y1 - 1, C(B, 0)); c.rect(30, y1 - 7, 31, y1 - 1, C(B, 1)); worn(c, 2, 31, y1 - 8, 7, 7)
    for x in (6, 14, 22):
        c.map(x, y1 - 6, ['..r..r.', 'm.mrm.m', '.mmmmm.'], {'r': C('madder', 3), 'm': C('ivory', 3)})
    for x in (4, 27):
        c.rect(x, y1, x + 2, y1, C(B, 0))
    return stand(c, 2, 1, flame=[17, 9], burns='ice')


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


def rug_fleece(w=3, h=2, ramp='ivory', t=3, seed=371, grain=4):
    """A fleece, whole, its curls gone flat where somebody sits and thinks."""
    c = Cel(w * 16 + 2, h * 16 + 2)
    yy, xx = rooms.grid_of(c)
    cx, cy = c.w / 2 - .5, c.h / 2 - .5
    u, v = (xx - cx) / (w * 8 - 2), (yy - cy) / (h * 8 - 2)
    ragged = (noise(c.h, c.w, 3, seed + 5) - .5) * .14
    m = np.hypot(u / .86, v / .74) < 1 + ragged                                 # its back, four legs, where the neck was and the tail
    for a, b in ((-.66, -.72), (-.66, .72), (.6, -.72), (.6, .72)):
        m |= np.hypot((u - a) / .2, (v - b) / .3) < 1 + ragged * 2
    m |= np.hypot((u + .84) / .16, v / .34) < 1 + ragged; m |= (np.abs(v) < .1) & (u > .8) & (u < .99)
    curls = noise(c.h, c.w, grain, seed, 3)
    c.fill(m, ramp, t); c.fill(m & (curls > .62), ramp, t + 1); c.fill(m & (curls < .32), ramp, t - 1)
    c.fill(m & (np.abs(v + (noise(c.h, c.w, 7, seed + 9) - .5) * .3) < .13) & (np.abs(u) < .8), ramp, t - 1)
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
            'dresser_painted': dresser_painted(), 'poles_snow': poles_snow(), 'trough_lilies': trough_lilies(), 'boots_row': boots_row(), 'rug_rag': rug_rag(), 'rug_fleece': rug_fleece(),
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
    for x, y, rows, flip in ((4, 13, FERN, False), (12, 13, FERN, True), (12, 7, FERN[::-1][2:6], True), (4, 7, FERN[::-1][3:5], False)):
        frost(c, x, y, rows, (40, 14), flip)
    yy, xx = rooms.grid_of(c)
    clear = np.hypot(xx - 7.5, (yy - 13) * 1.05) < 2.9
    c.fill(clear, 'ice', 3); c.glow = np.where(clear, C('blue', 1), c.glow); c.fill(clear & (xx + yy < 19), 'ice', 4); c.glow = np.where(clear & (xx + yy < 19), C('blue', 2), c.glow)
    c.rect(11, 6, 12, 20, C(P, 2)); c.rect(11, 6, 11, 20, C(P, 3)); c.rect(12, 7, 12, 20, C(P, 0))
    flap = {'P': C(P, 4), 'p': C(P, 3), 'q': C(P, 1), 'k': C('ink', 0), 'o': C('russet', 4)}
    c.map(13, 12, ['..PPPP..', '.PpkkpP.', 'Ppkkkkpq', 'Pkkkkkkq', 'Ppkkkkpq', '.ppkkpq.', '..pppq..', '.oooooo.'], flap); c.glow[12:20, 13:21] = np.where(c.c[12:20, 13:21] // 8 == RAMP['ice'], c.glow[12:20, 13:21], -1)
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


# ---- the lodge: whole pines on a stone foot, a fire in the middle that has not been out since the first snow, and a bed for whoever it finds


def lodge_wall(c):
    """Two pines to a wall, too big to be brought down now; the stones under them came with the river."""
    trunks(c, 5, (10, 10), 'oak', 2, 501, ('soil', 2), (170, 260))
    rubble(c, 0, 25, c.w - 1, 31, 503, 2, 7, (10, 18)); c.rect(0, 25, c.w - 1, 25, C(S, 0)); c.rect(0, 31, c.w - 1, 31, C(S, 0))
    plate(c, 505, 'oak', 2)


FIRESIDE = (96, 38, 208, 94)  # where its floor is stone, in the ground's own pixels


def lodge_floor(c, w):
    """Planks as wide as a sledge; and slabs round the fire, because it spits."""
    rooms.boards(c, 511, [('oak', 2), ('oak', 2), ('hide', 2), ('soil', 2)], (12, 16), (100, 190), w, .1)
    x0, y0, x1, y1 = FIRESIDE
    yy, xx = rooms.grid_of(c)
    laid = Cel(c.w, c.h)
    rooms.flags(laid, 513, [('stone', 1), ('soot', 3), ('ash', 2)], (11, 15), (17, 30), w)
    step = (noise(c.h, c.w, 13, 515) - .5) * 9
    m = (xx >= x0 + np.round(step)) & (xx <= x1 + np.round(step)) & (yy >= y0 + np.round(step * .5)) & (yy <= y1 + np.round(step * .5)) & (np.hypot(np.clip(np.abs(xx - (x0 + x1) / 2) - 44, 0, 99) / 12, np.clip(np.abs(yy - (y0 + y1) / 2) - 16, 0, 99) / 12) < 1.05)
    c.fill(grow(m), 'soil', 0); c.c = np.where(m, laid.c, c.c)


def hearth_open(frame):
    """A fire one walks round. The pot over it has been going since the first snow, and by now it is mostly itself."""
    c, yy, xx, cx, y1 = piece(5, 2, 36)
    I = IRON
    mid = 40.5
    outer = (np.abs(xx - mid) <= 38) & (yy >= 39) & (yy <= 59) & (np.abs(xx - mid) + np.abs(yy - 49) * 1.0 <= 43)
    inner = (np.abs(xx - mid) <= 31) & (yy >= 43) & (yy <= 54) & (np.abs(xx - mid) + np.abs(yy - 48.5) * 1.0 <= 34)
    front = np.zeros_like(outer)
    for k in range(1, 9):
        front |= move(outer, 0, k)
    front &= ~outer & (yy <= y1)
    stone_ = Cel(c.w, c.h)
    rubble(stone_, 0, 36, c.w - 1, y1, 521, 3, 8, (9, 15))
    c.c = np.where(front, stone_.c, c.c); c.shade(front, -1); c.shade(front & (yy >= y1 - 1), -1); c.shade(front & (xx > 66), -1)
    c.fill(outer, S, 2)
    for a in range(0, 360, 24):                                                                                                       # the kerb, stone by stone
        dx, dy = np.cos(np.radians(a)), np.sin(np.radians(a))
        c.fill(outer & ~inner & (np.abs((xx - mid) * dy * .42 - (yy - 49) * dx) < .55) & ((xx - mid) * dx + (yy - 49) * dy * 2 > 0), S, 1)
    c.fill(outer & ~move(outer, 0, 1), S, 3); c.fill(outer & ~move(outer, 0, -1), S, 3); c.fill(outer & (yy > 54) & (np.abs(xx - mid) < 20) & (noise(c.h, c.w, 9, 525) > .4), S, 3); c.fill(outer & (xx > 72), S, 1)
    c.fill(grow(inner) & ~inner, S, 1); c.fill(inner, 'ash', 1); c.fill(inner & (yy < 45), 'ink', 0)
    coals(c, 14, 67, 44, 54, frame, 9, 1.2)
    for a, b, r, ramp in (((15, 49), (36, 46), 2.0, OAK), ((66, 49), (45, 46), 2.0, OAK), ((20, 53), (59, 51), 2.2, 'boot')):          # pine from the pile, laid to meet in the middle
        lay(c, lambda n: rod(n, [a, b], r, ramp, 1), line=('ink', 0))
    fire(c, 27, 51, (frame + 2) % 6, 1.05); fire(c, 54, 51, (frame + 4) % 6, 1.0); fire(c, 40, 52, frame, 1.3, HEARTH)
    def pole(n, x0, y0, x1, y1_):
        n.line(x0, y0, x1, y1_, C(I, 3)); n.line(x0 + 1, y0, x1 + 1, y1_, C(I, 1))
    lay(c, lambda n: pole(n, 41, 4, 41, 22), line=('ink', 0))                                                                          # the hook
    lay(c, lambda n: (pole(n, 40, 3, 11, 55), pole(n, 42, 3, 70, 55)), line=('ink', 0))                                                # three legs, one behind the fire
    lay(c, lambda n: (n.rect(38, 2, 44, 4, C(I, 3)), n.rect(38, 2, 42, 2, C(I, 4)), n.rect(38, 5, 44, 5, C(I, 0))), line=('ink', 0))
    belly = (np.hypot((xx - 41) / 13.4, (yy - 28) / 10.6) <= 1) & (yy >= 24)
    pot = Cel(c.w, c.h)
    far = np.hypot((xx - 37) / 13.4, (yy - 26) / 10.6)
    pot.fill(belly, I, 2); pot.fill(belly & (far < .62), I, 3); pot.fill(belly & (far > 1.12), I, 1); pot.fill(belly & ~move(belly, 0, -1), 'ember', 2); pot.fill(belly & move(belly, 0, -1) & ~move(belly, 0, -2) & (np.abs(xx - 41) < 8), I, 1)
    rim = np.hypot((xx - 41) / 14, (yy - 22.5) / 3.6) <= 1
    pot.fill(rim, I, 3); pot.fill(rim & (yy < 22) & (xx < 44), I, 4); soup = np.hypot((xx - 41) / 11.6, (yy - 22.6) / 2.4) <= 1
    pot.fill(soup, 'amber', 2); pot.fill(soup & (yy > 23), 'amber', 3)
    for i, (x, y) in enumerate(((35, 22), (39, 24), (44, 22), (47, 23), (41, 22))):                                                    # carrot, leek, something with an opinion
        pot.dot(x + (frame // 2 + i) % 2, y, C(('ember', 'moss', 'amber', 'ember', 'moss')[i], (4, 4, 4, 4, 3)[i]))
    pot.line(48, 22, 55, 12, C(T, 4)); pot.line(49, 22, 56, 12, C(T, 2))
    pot.ink() if hasattr(pot, 'ink') else ink(pot)
    c.put(pot, 0, 0); c.glow = np.where(pot.c >= 0, -1, c.glow)
    for x, ramp in ((14, 'ash'), (22, 'ash'), (60, 'tan')):                                                                            # bowls kept warm on the kerb
        lay(c, lambda n: n.map(x, 54, ['.3443.', '3wwww3', '233332', '.2222.'], {**{q: C(ramp, int(q)) for q in '234'}, 'w': C('amber', 2)}), line=(S, 0))
    return c


def bed_fur():
    """Gunnar's: four trunks and what he had from when he still hunted. He says thank you to it, out loud, every night."""
    c, yy, xx, cx, y1 = piece(2, 2, 14)
    c.rect(4, 5, 29, 22, C('oak', 2)); c.rect(4, 5, 29, 5, C('oak', 4)); c.rect(4, 6, 29, 6, C('oak', 3)); c.rect(4, 11, 29, 11, C('oak', 1)); c.rect(4, 12, 29, 12, C('oak', 3)); c.rect(4, 16, 29, 16, C('oak', 0))
    c.map(11, 7, ['.....w......', '....www.w...', '...wwllwww..', '..wllllllww.'], {'w': C('ivory', 3), 'l': C('oak', 4)})              # the pass, cut in it
    c.rect(5, 16, 28, y1 - 6, C('oak', 0))
    pillow(c, 7, 14, 26, 21)
    c.rect(6, 22, 27, 25, C('wine', 2)); c.rect(6, 22, 27, 22, C('wine', 3)); c.rect(6, 25, 27, 25, C('wine', 1))
    fur = (xx >= 5) & (xx <= 28) & (yy >= 25 + (noise(c.h, c.w, 4, 531, 60) * 3).astype(int)) & (yy <= y1 - 7)
    curls = noise(c.h, c.w, 4, 533, 7)
    c.fill(fur, 'pelt', 3); c.fill(fur & (curls > .62), 'pelt', 4); c.fill(fur & (curls < .36), 'pelt', 2); c.fill(fur & (xx > 24), 'pelt', 2); c.fill(fur & ~move(fur, 0, 1), 'pelt', 5); c.fill(fur & (np.abs(xx - 15 - (yy - 25) * .2) < 1), 'pelt', 2)
    c.rect(3, y1 - 8, 30, y1 - 1, C('oak', 2)); c.rect(3, y1 - 8, 30, y1 - 8, C('oak', 4)); c.rect(3, y1 - 7, 30, y1 - 7, C('oak', 3)); c.rect(3, y1 - 4, 30, y1 - 4, C('oak', 1)); c.rect(3, y1 - 1, 30, y1 - 1, C('oak', 0)); worn(c, 3, 30, y1 - 8, 5, 7)
    for x in (2, 28):
        c.rect(x, 3, x + 3, y1, C('oak', 2)); c.rect(x, 3, x, y1, C('oak', 3)); c.rect(x + 3, 3, x + 3, y1, C('oak', 0)); c.map(x, 2, ['.44.', '4543', '3432'], {q: C('hide', int(q)) for q in '2345'})
        c.rect(x, y1, x + 3, y1, C('oak', 0))
    return stand(c, 2, 2)


def bunk(ramp, t, seed, made=False):
    """A cot for whoever the pass gives back: every one of them has been slept in by somebody who hadn't expected to."""
    c, y1, x1 = bed_frame(6, 0, 'oak')
    pillow(c, 4, 8, x1 - 2, 13)
    if made:                                                                                                                          # waiting: the blanket folded, socks on the pillow
        c.rect(4, 14, x1 - 2, y1 - 6, C('ivory', 2)); c.rect(4, 14, 10, 14, C('ivory', 3)); c.rect(x1 - 3, 15, x1 - 2, y1 - 6, C('ivory', 1))
        c.rect(3, 23, x1 - 1, y1 - 6, C(ramp, t)); c.rect(3, 23, x1 - 1, 23, C(ramp, t + 1)); c.rect(3, 26, x1 - 1, 26, C(ramp, t - 1)); c.rect(3, 28, x1 - 1, 28, C('ivory', 2))
    else:
        c.rect(3, 14, x1 - 1, 17, C('plaster', 3)); c.rect(3, 17, x1 - 1, 17, C('ivory', 1)); c.rect(3, 14, 10, 14, C('plaster', 4))
        blanket(c, 3, 18, x1 - 1, y1 - 6, ramp, t, seed, 3, ('ivory', 2))
    footboard(c, y1, x1, 'oak')
    return stand(c, 1, 2)


def bed_bunk():
    return bunk('madder', 2, 541)


def antlers(c, x, y, big=0):
    """A pair, 17 wide, on their bit of board, a paper tag on a string."""
    a = {'a': C('ivory', 4), 'b': C('ivory', 2), 'c': C('tan', 2), 'o': C('oak', 4), 'p': C('oak', 1), 't': C('plaster', 4), 'r': C('madder', 3)}
    c.map(x, y, ['a..a.........a..b', 'a..a.a.....a.a..b', '.a.a.a.....a.a.b.', '.aaaab.....aaabb.', '...aab.....aab...', '....aab...aab....', '.....aabbabb.....', '......ooooo......', '......opppo......'], a)
    c.map(x + 13, y + 6, ['r..', 'ttt', 'tbt'], a)


def coat(c, x, y, w, h, ramp, t, trim=None):
    """Hung by its loop, still in the shape of who was in it."""
    yy, xx = rooms.grid_of(c)
    m = (yy >= y) & (yy < y + h) & (np.abs(xx - x) <= np.clip(w / 2 * (.55 + (yy - y) * .22), 0, w / 2))
    c.fill(m, ramp, t); c.fill(m & (xx < x - w / 4), ramp, t + 1); c.fill(m & (xx > x + w / 4), ramp, t - 1); c.fill(m & (np.abs(xx - x) < .6) & (yy > y + 2), ramp, t - 1)
    c.fill(m & ((xx == x - w // 2 + 2) | (xx == x + w // 2 - 2)) & (yy > y + h // 3), ramp, max(0, t - 2)); c.fill(m & (yy == y + h - 1), ramp, max(0, t - 2))
    if trim:
        c.fill(m & (yy < y + 3), *trim); c.fill(m & (yy == y + h - 2), *trim)


def antlers_coats():
    """Three pairs in a row, each with a tag that says where it lay; and what the last ones in came in under."""
    c = Cel(66, 34)
    lay(c, lambda n: coat(n, 11, 14, 13, 17, 'pine', 2, ('ivory', 3)), line=('oak', 0))
    lay(c, lambda n: coat(n, 33, 14, 14, 18, 'hide', 3, ('pelt', 4)), line=('oak', 0))
    lay(c, lambda n: (n.rect(49, 13, 52, 28, C('madder', 2)), n.rect(49, 13, 49, 28, C('madder', 3)), [n.rect(49, y, 52, y, C('ivory', 3)) for y in (22, 26)], n.map(49, 29, ['r.rr', 'r..r'], {'r': C('madder', 2)}), n.rect(53, 13, 55, 22, C('madder', 1)), n.rect(53, 19, 55, 19, C('ivory', 2))), line=('oak', 0))
    for x in (3, 25, 47):
        lay(c, lambda n: antlers(n, x, 5), line=('oak', 0))
    c.rect(60, 12, 60, 14, C(IRON, 4)); lay(c, lambda n: lantern(n, 57, 14), line=('oak', 0))
    return hang(c, 4, flame=[60, 20])


def ropes_wall():
    """Forty fathoms, coiled the way his mother did; an axe for the ice, snow glasses, and a lamp he takes down every time the wind changes."""
    c = Cel(50, 34)
    yy, xx = rooms.grid_of(c)
    c.rect(2, 6, 47, 8, C('oak', 3)); c.rect(2, 6, 47, 6, C('oak', 4)); c.rect(2, 8, 47, 8, C('oak', 0))
    for x, ramp, t, deep in ((9, 'thatch', 3, 7.6), (21, 'madder', 2, 6.4)):
        def coil(n):
            for r, d in ((5.4, 0), (4.2, -1), (3.0, 0)):
                m = np.hypot((xx - x) / r, (yy - 10 - deep) / (deep * r / 5.4)) <= 1
                n.fill(m, ramp, t + d); n.fill(m & (xx < x - 1) & (yy < 10 + deep), ramp, t + d + 1)
            hollow = np.hypot((xx - x) / 1.9, (yy - 10 - deep) / (deep * .42)) <= 1
            n.c = np.where(hollow, -1, n.c); n.rect(x - 2, 10, x + 2, 12, C(ramp, t - 1)); n.rect(x - 2, 10, x + 2, 10, C(ramp, t + 1)); n.rect(x, 7, x, 9, C(IRON, 4))
        lay(c, coil, line=('oak', 0))
    lay(c, lambda n: (n.line(32, 9, 30, 27, C(T, 4)), n.line(33, 9, 31, 27, C(T, 2)), n.map(28, 8, ['..ee....', '.eddddd.', 'ed....ce', 'd.......'], {'e': C('ash', 5), 'd': C('ash', 4), 'c': C('ash', 3)})), line=('oak', 0))
    c.rect(41, 8, 41, 10, C(IRON, 4)); lay(c, lambda n: lantern(n, 38, 11), line=('oak', 0))
    return c, {'foot': [25, 33], 'hung': True, 'flame': [41, 17]}


def window_lodge():
    """Snow to half way up it. On the sill inside, a lamp for whoever is still out; it has never once been for nobody."""
    c = Cel(26, 34)
    P = 'oak'
    c.rect(1, 4, 24, 21, C(P, 3)); c.rect(1, 4, 24, 4, C(P, 5)); c.rect(1, 4, 1, 21, C(P, 4)); c.rect(24, 5, 24, 21, C(P, 1)); c.rect(3, 6, 22, 20, C(P, 0))
    drift_ = lambda x: 13 + int(round(1.6 * np.sin(x / 3.1) - x * .14))
    for y in range(7, 20):
        for x in range(4, 22):
            if y >= drift_(x):
                far = np.hypot(x - 12, y - 15); c.dot(x, y, C('snow' if y == drift_(x) else 'ice', 5 if y == drift_(x) else 4 if y < drift_(x) + 3 else 3)); c.glow[y, x] = C('flame', 3) if far < 3.4 else C('amber', 4) if far < 4.6 else C('copper', 4 if y == drift_(x) else 3) if far < 6.4 else C('hoar', 2 if y == drift_(x) else 1)
            else:
                c.dot(x, y, C('ice', 3 if x + y < 19 else 2)); c.glow[y, x] = C('blue', 1 if x + y < 20 else 0)
    frost(c, 4, 7, ['iii.i', 'ii.i.', 'i.i..', 'i....'], (12, 15)); frost(c, 17, 7, ['i.iii', '.i.ii', '...ii', '....i'], (12, 15))
    for x in (9, 16):
        c.rect(x, 6, x, 20, C(P, 3)); c.rect(x + 1, 7, x + 1, 20, C(P, 0))
    c.rect(1, 21, 24, 22, C(P, 3)); c.rect(1, 21, 24, 21, C(P, 5)); c.rect(2, 23, 23, 23, C(P, 0))
    c.rect(11, 20, 14, 21, C('gilt', 1)); c.rect(11, 20, 13, 20, C('gilt', 3)); candle(c, 12, 19, 4)
    return c, {'foot': [13, 33], 'hung': True, 'panes': [4, 7, 18, 13]}


def pegs_lost():
    """A peg each, a name under it. The last has no name yet, only dry socks."""
    c = Cel(82, 34)
    c.rect(2, 6, 79, 8, C('oak', 3)); c.rect(2, 6, 79, 6, C('oak', 5)); c.rect(2, 8, 79, 8, C('oak', 0)); worn(c, 2, 79, 6, 551, 14)
    for x, name in ((9, True), (41, True), (73, False)):
        c.rect(x - 1, 9, x, 11, C('oak', 5)); c.dot(x, 11, C('oak', 2))
        c.rect(x - 6, 6, x - 2, 8, C('plaster', 4)); c.rect(x - 6, 8, x - 2, 8, C('ivory', 1))
        if name:
            c.rect(x - 5, 7, x - 3, 7, C('slate', 2))
    lay(c, lambda n: (n.map(3, 11, ['...5555...', '..544443..', '.54444433.', 'wwwwwwwwww', 'wvwwvwwvwv'], {**{q: C('russet', int(q)) for q in '345'}, 'w': C('ivory', 4), 'v': C('ivory', 2)}), n.rect(10, 16, 12, 22, C('madder', 2)), n.rect(10, 16, 10, 22, C('madder', 3)), n.rect(10, 20, 12, 20, C('ivory', 3))), line=('oak', 0))
    lay(c, lambda n: n.map(35, 11, ['.....b.....', '...bb.bb...', '..b.....b..', '.b.......b.', '.444444443.', '4333333332.', '4333yy3332.', '4333yy3332.', '.33333332..', '.22222222..'], {**{q: C('tan', int(q)) for q in '234'}, 'b': C('boot', 2), 'y': C('gilt', 3)}), line=('oak', 0))
    lay(c, lambda n: n.map(68, 12, ['rrr..rrr', 'www..www', 'rrr..rrr', 'www..www', 'wwv..wwv', 'wwwv.wwwv', '.wwv..wwv'], {'r': C('madder', 3), 'w': C('ivory', 4), 'v': C('ivory', 2)}), line=('oak', 0))
    return hang(c, 5)


def lectern_book(frame):
    """A stump with a slope cut in it, and the book: one line each, in whatever hand could still hold a pen."""
    c, yy, xx, cx, y1 = piece(1, 1, 18)
    trunk = (np.abs(xx - 8.5) <= 4.2 + np.clip(yy - 25, 0, 9) * .55) & (yy >= 15) & (yy <= y1)
    c.fill(trunk, 'oak', 2); c.fill(trunk & (xx < 7), 'oak', 3); c.fill(trunk & (xx < 5), 'oak', 4); c.fill(trunk & (xx > 11), 'oak', 1); c.fill(trunk & (xx == 9) & (yy > 18), 'oak', 1); c.fill(trunk & (yy == y1), 'oak', 0)
    lay(c, lambda n: (n.rect(1, 8, 16, 14, C('oak', 3)), n.rect(1, 8, 16, 8, C('oak', 5)), n.rect(1, 15, 16, 16, C('oak', 1))), line=('oak', 0))
    c.map(2, 6, ['.www..www..w', 'wwwwvwwwwww.', 'wkkwvwkkkww.', 'wwwwvwwwwww.', 'wkkkvwkkwww.', 'wwwwvwwwwww.', 'wkwwvwwwwww.', 'vvvvvvvvvvv.'], {'w': C('plaster', 5), 'v': C('ivory', 1), 'k': C('slate', 3)})
    c.map(11, 1, ['...i', '..ii', '..i.', '.ii.', '.i..', 'b...', 'b...'], {'i': C('ice', 4), 'b': C('slate', 2)})
    c.rect(14, 9, 16, 11, C('gilt', 1)); c.rect(14, 9, 15, 9, C('gilt', 3)); f = candle(c, 14, 8, 3, frame)
    return c, f


def sledge_rescue(frame):
    """Ash runners, a bed of blankets, a bell. It goes out empty and in a hurry; it comes home slow."""
    c, yy, xx, cx, y1 = piece(4, 1, 16)
    H = 'hide'
    rod(c, [(12, y1 - 1), (60, y1 - 1)], .9, H, 3); rod(c, [(12, y1 - 1), (6, y1 - 4), (3, y1 - 10), (6, y1 - 15), (10, y1 - 13)], .9, H, 3)                       # a runner, steamed and bent
    c.rect(12, y1, 61, y1, C(IRON, 3)); c.rect(12, y1, 30, y1, C(IRON, 4))
    for x in (17, 31, 45, 57):
        c.rect(x, y1 - 8, x + 1, y1 - 2, C(H, 3)); c.rect(x + 1, y1 - 8, x + 1, y1 - 2, C(H, 1))
    c.rect(10, y1 - 11, 62, y1 - 8, C(H, 3)); c.rect(10, y1 - 11, 62, y1 - 11, C(H, 5)); c.rect(10, y1 - 8, 62, y1 - 8, C(H, 1))
    for x in (22, 36, 50):
        c.rect(x, y1 - 10, x, y1 - 9, C(H, 1))
    def roll(n, x, w, ramp, t, bands):
        n.rect(x, y1 - 19, x + w, y1 - 12, C(ramp, t)); n.rect(x, y1 - 19, x + w, y1 - 18, C(ramp, t + 1)); n.rect(x, y1 - 12, x + w, y1 - 12, C(ramp, t - 1))
        for b in bands:
            n.rect(x + b, y1 - 19, x + b + 1, y1 - 12, C('ivory', 3)); n.rect(x + b, y1 - 12, x + b + 1, y1 - 12, C('ivory', 1))
    lay(c, lambda n: roll(n, 24, 23, 'madder', 2, (4, 17)), line=('oak', 0))
    lay(c, lambda n: n.map(22, y1 - 20, ['..ppppp', '.pqqpqq', 'pqqqqqq', 'pqqrqqr', 'pqrqqrr', 'pqqqrqr', '.qrqqrr', '..rrrr.'], {'p': C('pelt', 5), 'q': C('pelt', 4), 'r': C('pelt', 2)}), line=('oak', 0))       # a fur, rolled
    lay(c, lambda n: (n.rect(51, y1 - 21, 59, y1 - 12, C('oak', 3)), n.rect(51, y1 - 21, 52, y1 - 12, C('oak', 4)), n.rect(58, y1 - 21, 59, y1 - 12, C('oak', 1)), [n.rect(51, y, 59, y, C(IRON, 4 if y < y1 - 15 else 3)) for y in (y1 - 19, y1 - 14)], n.rect(54, y1 - 23, 56, y1 - 22, C('boot', 3))), line=('oak', 0))     # the small cask
    c.line(47, y1 - 13, 62, y1 - 21, C('thatch', 3))
    lay(c, lambda n: (n.rect(12, y1 - 22, 12, y1 - 12, C(IRON, 3)), n.rect(12, y1 - 22, 17, y1 - 22, C(IRON, 4)), lantern(n, 14, y1 - 21, frame)), line=('oak', 0))
    for x, y in ((61, y1 - 2), (55, y1 - 3), (20, y1 - 3)):                                                                             # it has not all melted
        c.map(x - 2, y, ['.w.', 'www'], {'w': C('ice', 5)})
    return c, [17, y1 - 15]


def tub_toes():
    """Hot water, a fistful of pine needles, and room for ten."""
    c, yy, xx, cx, y1 = piece(1, 1, 0)
    tub(c, 2, 15, 3, y1, 561)
    c.rect(4, 4, 13, 6, C('blue', 3)); c.rect(4, 4, 13, 4, C('blue', 1)); c.rect(6, 6, 10, 6, C('ice', 3)); c.dot(11, 5, C('moss', 4)); c.dot(6, 5, C('moss', 3))
    return stand(c, 1, 1, steam=[9, 3])


def seat_fur():
    """A round of trunk with a back left on it, and the fleece one is told to sit on before one is told anything else."""
    c, yy, xx, cx, y1 = piece(1, 1, 12)
    c.rect(3, 3, 14, y1, C('oak', 2)); c.rect(3, 3, 4, y1, C('oak', 4)); c.rect(13, 3, 14, y1, C('oak', 1)); c.rect(3, 3, 14, 3, C('hide', 4)); c.rect(4, 4, 13, 4, C('hide', 3)); c.rect(3, y1, 14, y1, C('oak', 0))
    for x, y in ((6, 21), (10, 23), (8, 25)):
        c.rect(x, y, x, y + 2, C('oak', 1))
    fleece = (xx >= 2) & (xx <= 15) & (yy >= 6 + (xx % 4 == 0)) & (yy <= 19 + (xx % 3 > 0) * 2)
    curls = noise(c.h, c.w, 3, 571)
    c.fill(fleece, 'pelt', 4); c.fill(fleece & (curls > .6), 'pelt', 5); c.fill(fleece & (curls < .36), 'pelt', 3); c.fill(fleece & (yy == 14), 'pelt', 2); c.fill(fleece & (xx > 13), 'pelt', 2); c.fill(fleece & (yy > 18), 'pelt', 2)
    return stand(c, 1, 1)


def table_pass():
    """The pass, drawn on a hide and corrected every spring: red for where he found somebody, and one blue, where somebody found him."""
    c, yy, xx, cx, y1 = piece(3, 2, 6)
    for x in (4, 42):
        leg(c, x, 22, y1, 4, 'oak', 2)
    c.rect(6, 24, 43, 26, C('oak', 1)); c.rect(6, 26, 43, 26, C('oak', 0))
    top(c, 2, 5, 47, 22, 581, 4, 'oak', 3, (24,))
    m = (xx >= 7 + (yy % 7 == 2)) & (xx <= 38 - (yy % 5 == 1)) & (yy >= 6) & (yy <= 19)
    lay(c, lambda n: (n.fill(m, 'tan', 4), n.fill(m & (yy == 19), 'tan', 3), n.fill(m & (xx > 36), 'tan', 3)), line=('oak', 0))
    c.map(10, 7, ['......i........i.....', '.....iki......iki....', '....ik.ki..i.ik.ki...', '...ik...kiiki.k..ki..', '..ik.....k...k....ki.', '.k..................k'], {'i': C('tan', 2), 'k': C('boot', 2)})
    for i, (x, y) in enumerate(((10, 17), (12, 16), (14, 16), (16, 15), (18, 15), (20, 14), (22, 15), (24, 16), (26, 15), (28, 14), (30, 13), (32, 13), (34, 12))):
        c.dot(x, y, C('slate', 2))
    for x, y in ((14, 14), (20, 12), (27, 13), (31, 11)):
        c.map(x, y, ['R', 'k'], {'R': C('ember', 3), 'k': C('boot', 1)})
    c.map(24, 13, ['B', 'k'], {'B': C('woad', 2), 'k': C('boot', 1)})
    lay(c, lambda n: n.map(40, 7, ['.899.', '8www7', '9wRw8', '8wkw7', '.777.'], {**{q: C('gilt', int(q) - 6) for q in '789'}, 'w': C('plaster', 4), 'R': C('ember', 3), 'k': C('slate', 1)}), line=('oak', 0))   # his compass
    lay(c, lambda n: n.map(41, 14, ['.ihg.', 'hFFFg', 'ihhgf', 'ihhgf', '.hgf.'], K), line=('oak', 0))
    return stand(c, 3, 2)


def logs_great():
    """Next week, the week after, and the one after that."""
    c, yy, xx, cx, y1 = piece(3, 1, 22)
    g = rng(591)
    for j, (y, n, x0) in enumerate(((y1 - 4, 5, 6), (y1 - 12, 4, 10), (y1 - 20, 3, 15), (y1 - 27, 2, 20))):
        for i in range(n):
            x, r = x0 + i * 9 + int(g.integers(0, 2)), 4.4
            t = int(g.random() < .4)
            def end(q):
                far = np.hypot(xx - x, yy - y)
                q.fill(far <= r, 'hide', 3 - t); q.fill((far <= r) & (far > r - 1.1), 'oak', 1); q.fill((far <= r) & (far > r - 1.1) & (xx + yy < x + y - 1), 'oak', 3)
                q.fill((np.abs(far - 1.9) < .5) & (xx + yy > x + y - 2), 'hide', 2 - t); q.dot(x, y, C('hide', 1)); q.fill((far < r - 1.2) & (xx + yy < x + y - 3), 'hide', 4 - t)
            lay(c, end, line=('oak', 0))
    c.rect(2, y1 - 1, 47, y1, C('oak', 0))
    lay(c, lambda n: (n.line(43, y1 - 26, 39, y1 - 9, C(T, 4)), n.line(44, y1 - 26, 40, y1 - 9, C(T, 2)), n.map(35, y1 - 11, ['.eeed', 'eeddd', 'edddc', '.dcc.'], {'e': C('ash', 5), 'd': C('ash', 4), 'c': C('ash', 3)})), line=('oak', 0))
    return stand(c, 3, 1)


def string_toe():
    """From the foot of his bed, across the floor and out under the door."""
    w, h = 9 * 16, 7 * 16
    c = Cel(w + 2, h + 2)
    at = [(9, 1), (28, 10), (40, 34), (47, 62), (74, 84), (108, 94), (136, 108)]
    for (x0, y0), (xa, ya), (xb, yb), (x3, y3) in zip([at[0]] + at[:-2], at[:-1], at[1:], at[2:] + [at[-1]]):
        for k in np.linspace(0, 1, 60):
            q = [.5 * (2 * a + (b - o) * k + (2 * o - 5 * a + 4 * b - d) * k * k + (3 * a - o - 3 * b + d) * k ** 3) for o, a, b, d in ((x0, xa, xb, x3), (y0, ya, yb, y3))]
            c.dot(q[0], q[1] + 1, C('oak', 0)) if c.c[int(round(q[1])) + 1, int(round(q[0]))] < 0 else None
            c.dot(q[0], q[1], C('ivory', 2 if int(q[0] + q[1]) % 9 else 4))
    c.map(7, 1, [".r.r.", ".rrr."], {"r": C("madder", 3)})
    return c, {'foot': [c.w // 2, c.h - 1], 'cells': [9, 7], 'flat': True}


def lodge():
    books_, sledges = [lectern_book(i) for i in range(4)], [sledge_rescue(i % len(FLAMES)) for i in range(4)]
    return {'hearth_open': stand([hearth_open(i) for i in range(6)], 5, 2, flame=[41, 46], burns='hearth', steam=[43, 21]), 'bed_fur': bed_fur(), 'covers_fur': bedclothes(bed_fur, 8, 29, 25, 39, ('wine', 2)),
            'bed_bunk': bed_bunk(), 'covers_bunk': bedclothes(bed_bunk, 5, 16, 17, 32, ('plaster', 3)), 'bunk_blue': bunk('woad', 1, 543), 'bunk_made': bunk('moss', 2, 545, True),
            'antlers_coats': antlers_coats(), 'ropes_wall': ropes_wall(), 'window_lodge': window_lodge(), 'pegs_lost': pegs_lost(), 'lectern_book': stand([c for c, _ in books_], 1, 1, flame=books_[0][1]),
            'sledge_rescue': stand([c for c, _ in sledges], 4, 1, flame=sledges[0][1]), 'tub_toes': tub_toes(), 'seat_fur': seat_fur(), 'table_pass': table_pass(), 'logs_great': logs_great(), 'rug_fur': rug_fleece(5, 2, 'pelt', 3, 595, 9), 'string_toe': string_toe()}


LOOKS = {'skis': (skis_wall, skis_floor, 'timber'), 'hut': (hut_wall, hut_floor, 'russet'), 'lodge': (lodge_wall, lodge_floor, 'oak')}
SHELLS = {  # look, the room's cells, its fires (px from the inner wall's left end), the cells feet go to
    'skis': ('skis', 20, 12, [20], [(6, 4), (12, 6), (15, 4)]),
    'hut': ('hut', 13, 10, [48], [(4, 4), (8, 5), (9, 3)], 6),
    'lodge': ('lodge', 24, 13, [], [(7, 5), (16, 8), (15, 4), (5, 4)], 11),
}
CROSSED = {'skis': ('timber', 2), 'lodge': ('oak', 2)}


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
    out.update(lodge())
    return out


if __name__ == '__main__':
    pack('indoors_frostgate', everything())
