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

LOOKS = {'skis': (skis_wall, skis_floor, 'timber')}
SHELLS = {  # look, the room's cells, its fires (px from the inner wall's left end), the cells feet go to
    'skis': ('skis', 20, 12, [20], [(6, 4), (12, 6), (15, 4)]),
}
CROSSED = {'skis': ('timber', 2)}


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


def everything():
    rooms.LOOKS.update(LOOKS)
    rooms.SHELLS.update(SHELLS)
    out = {}
    for name in SHELLS:
        out[name] = rooms.shell(name)
        ends(out[name][0], *SHELLS[name][1:3], *CROSSED[name])
    out.update(skis())
    return out


if __name__ == '__main__':
    pack('indoors_frostgate', everything())
