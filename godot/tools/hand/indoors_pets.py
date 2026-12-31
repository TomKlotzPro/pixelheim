"""Inside Hortense's shop and the post house (assets/data/homes_pets.json): each room's shell and what only that room has. The little ones asleep
all over the first are the game's own (pet_*.py, farm.py, fowl.py).

python -B indoors_pets.py: draws them all again from nothing: indoors_pets.png, _lit.png and .json."""
import importlib
import farm
import fowl
import rooms
from furniture import *
from furniture_pets import _straw
from masonry import grid_of
from rooms import boards, dado, flags, lime, plate, rail, skirting, stud

GROUND = {32: 28, 48: 40, 72: 62, 96: 84}                                     # the row an animal stands on, in its cell (pets.py)


def little(c, x, y, kind, act, i=0, age=0, coat=None, flip=False):
    """One of the hero's animals as it is drawn in the world, its feet on row `y`."""
    of = importlib.import_module('pet_' + kind)
    laid(c, of.draw(0, act, i, age, coat or of.COATS[0]), x, y, flip)


def laid(c, b, x, y, flip=False):
    if flip:
        b.c, b.glow = b.c[:, ::-1].copy(), b.glow[:, ::-1].copy()
    c.put(b, x - b.w // 2, y - GROUND[b.w])


# ==== Hortense's: a low clay house where everybody small has the best places

PRINTS = [['a.a.', 'a.aa', '.aaa', '.aa.'], ['.a.a', 'aa.a', 'aaa.', '.aa.'], ['a.a', 'a.a', 'a.a'], ['a..a..a', '.a.a.a.', '..aaa..', '...a...'], ['a.a', '.aa', 'aa.'], ['.a.a.', 'a.a.a', '.aaa.', '.aaa.']]


def hortense_wall(c):
    """Clay limed the yellow of straw. What was left of the front door's blue went on the boards, as high as tails reach; and along the lime, the
    foot of everybody who has gone home with somebody, dipped in the same pot."""
    yy, xx = grid_of(c)
    m = (yy > 4) & (yy < 21)
    n = .75 * noise(c.h, c.w, 38, 31, 9) + .25 * noise(c.h, c.w, 9, 32, 3)
    c.fill(m, 'sand', 3); c.fill(m & (tidy((n > .6).astype(int), m, 2) > 0), 'sand', 4)
    c.fill(m & (tidy(((yy < 7 + (noise(c.h, c.w, 25, 33) - .3) * 6) | (n < .27)).astype(int), m, 2) > 0), 'sand', 2)
    g, x = rng(12), 7
    while x < c.w - 9:
        rows = PRINTS[int(g.choice([0, 1, 0, 1, 2, 3, 4, 5]))]
        c.map(x, int(g.integers(11, 14)) + (len(rows) < 4), rows, {'a': C('woad', 2 if g.random() < .7 else 1)}); x += len(rows[0]) + int(g.integers(3, 8))
    dado(c, 23, 29, 14, 'timber', 2, (7, 12), ('woad', 1)); rail(c, 20); skirting(c); plate(c, 31)
    for _ in range(c.w // 13):                                                # teeth, along the foot of it
        x = int(g.integers(3, c.w - 5)); c.rect(x, 28, x + int(g.integers(1, 3)), 29, C('hide', 3))
    scorched(c, c.w - 20, 33)


def scorched(c, mid, foot):
    """Where somebody small sneezed: the clay baked brown, then black, in tongues; and of the boards' paint, blisters."""
    yy, xx = grid_of(c)
    g = rng(41)
    for half, high, by in ((23, 31, 1), (18, 25, 1), (14, 19, 1), (10, 14, 0), (6, 8, -1)):
        lick = np.interp(np.arange(c.w), np.arange(0, c.w + 8, 4), [(.62 if k % 2 else 1.) * g.uniform(.86, 1.1) for k in range(len(np.arange(0, c.w + 8, 4)))])
        m = (yy > 4) & (yy <= foot) & (yy > foot - high * np.clip(1 - np.abs((xx - mid) / half) ** 1.7, 0, 1) * lick)
        if by > 0:
            c.shade(m, -by); c.fill(m & (yy > 21) & (half < 20), 'timber', 1)
        else:
            c.fill(m, 'cocoa' if by == 0 else 'ink', 0); c.fill(m & (yy < 22) & (xx % 3 == 0) & (by == 0), 'timber', 0)


def burnt(dx, dy, seed, r=25):
    """A blot, ragged all round."""
    h, w = dx.shape
    return np.hypot(dx, dy) + (noise(h, w, 7, seed) - .5) * 15 < r


def hortense_floor(c, worn):
    """Broad boards laid from the door to the fire, scrubbed twice a day until they went the colour of driftwood; straw wherever nobody has swept yet."""
    s = Cel(c.h, c.w)
    boards(s, 37, [('drift', 3), ('drift', 3), ('drift', 3), ('oak', 3)], (12, 17), (54, 118), worn.T, .06)
    c.c = s.c.T.copy()
    yy, xx = grid_of(c)
    x0, x1 = 7 * 16 - 3, 11 * 16 + 2                                          # the bricks before the fire
    c.rect(x0, 0, x1, 25, C('soil', 1))
    for j in range(4):
        for x in range(x0 - (j % 2) * 7, x1, 14):
            a, b = max(x0 + 1, x), min(x1 - 1, x + 12)
            if b > a:
                t = 3 - ((x * 7 + j * 5) % 4 == 0)
                c.rect(a, j * 6 + 1, b, j * 6 + 5, C('soil', t)); c.rect(a, j * 6 + 5, b, j * 6 + 5, C('soil', t - 1)); c.rect(a, j * 6 + 1, a + 4, j * 6 + 1, C('soil', t + 1))
    c.rect(x0, 25, x1, 25, C('drift', 1))
    drift = (np.hypot((xx - 6) / 66, (yy - c.h + 2) / 34) + (noise(c.h, c.w, 9, 51, 5) - .5) * .7 < .8) | (np.hypot((xx - c.w) / 40, (yy - 92) / 44) + (noise(c.h, c.w, 9, 52, 5) - .5) * .7 < .7)
    _straw(c, drift, 53, (2, 3, 4, 1), (4, 9), 12)
    g = rng(54)
    for _ in range(46):                                                       # stalks that went about on somebody's foot
        x, y, n = int(g.integers(2, c.w - 9)), int(g.integers(28, c.h - 3)), int(g.integers(3, 7))
        for i in range(n):
            c.dot(x + i, y + (i // 3) * (1 if x % 2 else -1), C('thatch', 4 if y % 3 else 3))
    for x, y, lean in ((62, 58, -1), (204, 84, 1), (236, 30, -1)):            # three claws at a time
        for k in range(3):
            for i in range(12 - abs(k - 1) * 2):
                nudge(c, x + k * 3 + lean * (i // 3), y + i + k, -1)
    c.shade(burnt(xx - c.w + 20, yy * 1.5, 43, 29), -1); c.shade(burnt(xx - c.w + 20, yy * 2, 43, 22), -1); c.shade(burnt((xx - c.w + 20) * 1.2, yy * 3, 44, 17), -1); c.fill(burnt((xx - c.w + 20) * 1.4, yy * 4, 44, 14), 'cocoa', 0)


def stove_hortense(frame):
    """A clay stove as broad as a cow, limed every spring, warm on every side: whoever was first has the shoulder, whoever came next the bench. Milk
    on the plate; a hoop before the fire, for noses."""
    c, yy, xx, cx, y1 = piece(4, 1, 48)
    P = 'plaster'
    flue = poly(c.h, c.w, [(21, 1), (41, 1), (45, 22), (17, 22)])             # up through the beam
    c.fill(flue, P, 3); c.fill(flue & (xx < 25 - yy * .1), P, 4); c.fill(flue & (xx > 38 + yy * .1), P, 2)
    c.fill(flue & (yy < 9 + (noise(c.h, c.w, 5, 3) - .5) * 6), 'ivory', 1); c.rect(20, 1, 42, 2, C('soot', 1))
    body = ((np.abs(xx - 28) / 25.5) ** 5 + (np.abs(yy - 44) / 24.5) ** 5 < 1) & (yy <= y1 - 6)
    bench = (xx > 44) & (xx <= 63) & (yy >= 39) & (yy <= y1 - 6) & ~((xx > 61) & (yy < 41))
    c.fill(bench, P, 2); c.fill(bench & (yy < 42), P, 4); c.fill(bench & (yy == 42), P, 3); c.fill(bench & (xx > 60), P, 1)
    c.fill(body, P, 3)
    c.fill(body & (np.hypot((xx - 17) / 26, (yy - 27) / 21) < 1), P, 4); c.fill(body & (xx > 46), P, 2); c.fill(body & ~move(body, -1, 0) & (yy > 28), P, 1)
    c.fill(body & ~move(body, 0, 1), P, 5)
    c.fill(body & (tidy((noise(c.h, c.w, 14, 8, 8) < .27).astype(int), body, 2) > 0) & (yy > 30), 'ivory', 2)
    for x, y, n in ((9, 34, 6), (45, 27, 7)):                                 # where the clay dried too fast
        for i in range(n):
            c.dot(x + (i + 1) // 3, y + i, C('ivory', 1))
    band = body & (yy >= 33) & (yy <= 34) & (np.abs(xx - 30) > 16)            # the door's blue again, a finger wide
    c.fill(band, 'woad', 2); c.fill(body & (yy == 36) & (np.abs(xx - 30) > 16) & (xx % 4 < 2), 'woad', 2)
    mouth = (np.abs(xx - 30) <= 12) & (yy <= y1 - 8) & (yy >= 41) & (np.hypot((xx - 30) / 12.6, (yy - 50) / 11) < 1) | (np.abs(xx - 30) <= 12) & (yy >= 50) & (yy <= y1 - 8)
    ring_ = grow(grow(mouth)) & ~mouth & (yy <= y1 - 7)                       # an arch of brick
    c.fill(ring_, 'tile', 2); c.fill(ring_ & (xx + yy < 74), 'tile', 3); c.fill(ring_ & ((xx - yy) % 5 == 0), 'tile', 1); c.fill(mouth, 'ink', 0)
    sooty = body & (np.abs(xx - 30 + (noise(c.h, c.w, 4, 9) - .5) * 7) < (yy - 27) * .7) & (yy < 41) & ~ring_ & (yy > 30)
    c.fill(sooty, 'ivory', 1)
    q = np.hypot((xx - 30) / 14, (yy - 56) / 15) + (noise(c.h, c.w, 4, 7) - .5) * .22
    for r, t in ((1.0, 0), (.76, 1), (.5, 2)):
        m = mouth & (q < r); c.fill(m, 'ember', t); c.glow = np.where(m, C('ember', t), c.glow)
    coals(c, 20, 40, y1 - 11, y1 - 8, frame, 5); fire(c, 30, y1 - 10, frame, .86)
    lay(c, lambda n: rod(n, [(22, y1 - 9), (38, y1 - 11)], 1.1, OAK, 1), line=(OAK, 0)); c.rect(26, y1 - 10, 33, y1 - 10, C('ember', 4))
    c.rect(1, y1 - 5, 64, y1, C(S, 2)); c.rect(1, y1 - 5, 64, y1 - 5, C(S, 4)); c.rect(1, y1 - 4, 64, y1 - 3, C(S, 3)); c.rect(1, y1, 64, y1, C(S, 0)); worn(c, 1, 64, y1 - 5, 7)
    for x in (12, 27, 44, 55):
        c.rect(x, y1 - 4, x, y1, C(S, 1))
    for x0, x1, y in ((17, 43, y1 - 13), (17, 43, y1 - 9)):                   # the hoop
        c.rect(x0, y, x1, y, C(IRON, 3)); c.rect(x0 + 2, y, x0 + 9, y, C(IRON, 4))
    for x in range(17, 44, 13):
        c.rect(x, y1 - 14, x, y1 - 5, C(IRON, 3)); c.rect(x + 1, y1 - 12, x + 1, y1 - 5, C(IRON, 1))
    c.rect(20, 27, 42, 29, C(T, 3)); c.rect(20, 27, 42, 27, C(T, 5)); c.rect(20, 29, 42, 29, C(T, 1)); c.rect(21, 30, 41, 30, C('ivory', 1))   # a shelf let into the clay
    for x, r in ((22, 'rust'), (28, 'woad'), (37, 'ash')):                    # bowls, one a size
        lay(c, lambda n: n.map(x, 24, ['43332', '.322.'], {ch: C(r, int(ch)) for ch in '1234'}), line=(T, 0))
    f = candle(c, 34, 26, 4, frame)
    little(c, 11, 25, 'cat', 'sleep', frame // 3 % 2, 1, 'black', True)       # the shoulder, and the bench
    little(c, 55, 42, 'fox', 'sleep', (frame + 2) // 3 % 2, 0, 'silver')
    return c, f


def bed_hortense(breath):
    """Two pillows. One has always been a cat's. A cover pieced together from every curtain that didn't live, and whoever it was cold for on it."""
    c, yy, xx, cx, y1 = piece(2, 2, 11)
    slats(c, 3, 4, 31, 15, 71, T, 2, (4, 6)); c.rect(2, 3, 32, 5, C(T, 3)); c.rect(2, 3, 32, 3, C(T, 5)); c.rect(4, 6, 30, 6, C(T, 0))
    c.map(12, 8, ['.1.1.1.1.', '1.1.1.1.1'], {'1': C(T, 1)})                   # somebody sharpened their claws here
    for x in (2, 31):
        leg(c, x, 1, y1, 2, T, 2); c.rect(x, 1, x + 1, 2, C(T, 4))
    pillow(c, 5, 11, 15, 17); pillow(c, 18, 11, 29, 17)
    m = (xx >= 4) & (xx <= 30) & (yy >= 18) & (yy <= y1 - 3)
    c.fill(m, 'ivory', 3)
    dyes = [('woad', 1), ('madder', 2), ('ivory', 3), ('moss', 2), ('rust', 3), ('woad', 2), ('ivory', 2), ('madder', 1)]
    order = [0, 2, 1, 6, 3, 5, 2, 4, 7, 2, 0, 1, 4, 6, 5, 2, 3, 0, 6, 1]
    for j in range(4):
        for i in range(5):
            r, t = dyes[order[j * 5 + i]]
            box = m & (xx >= 4 + i * 6 - 1) & (xx < 4 + i * 6 + 5) & (yy >= 20 + j * 5) & (yy < 25 + j * 5)
            c.fill(box, r, t); c.fill(box & ((yy == 20 + j * 5) | (xx == 4 + i * 6 - 1)), r, t + 1); c.fill(box & (xx == 4 + i * 6 + 4) & (yy % 2 == 0), 'ivory', 1)
    c.rect(4, 18, 30, 19, C('plaster', 4)); c.rect(4, 19, 30, 19, C('ivory', 2)); c.shade(m & (xx > 28), -1); c.shade(m & (np.abs(xx - 13 - (yy - 20) * .3) < 1) & (yy > 19), -1)
    footboard(c, y1, 32)
    little(c, 23, 17, 'cat', 'sleep', breath, 0, 'ginger', True)
    little(c, 22, 35, 'dog', 'sleep', 1 - breath, 1, 'russet')
    return stand(c, 2, 2)


def wall_leads():
    """A peg for each, and over it a name: ribbon, cord, plaited hide, a chain; one made to tie up a boat; and one so thin that it must be for a chick."""
    c, yy, xx = canvas(66, 34)
    plank(c, 2, 9, 63, 12, 3); strokes(c, 3, 10, 62, 11, 5, 20, (8, 18), .3); worn(c, 2, 63, 9, 6)
    for n, x in enumerate(range(7, 63, 9)):
        up, wide, words = ((0, 3, 4), (1, 2, 3), (0, 3, 3), (1, 2, 2), (-1, 3, 5), (1, 3, 4), (0, 3, 2))[n]
        y = 4 + up
        c.rect(x - 3, y, x - 3 + wide * 2, 7, C('pale', 4 - n % 2)); c.rect(x - 3, 7, x - 3 + wide * 2, 7, C('pale', 2)); c.rect(x - 2, y + 1, x - 3 + words, y + 1, C('boot', 1))
        if y < 5:
            c.rect(x - 2, y + 2 - (y > 3) * 0, x - 1 + words // 3, y + 2, C('pale', 2))
        c.rect(x, 12, x + 1, 13, C(T, 5)); c.dot(x + 1, 13, C(T, 1))
    leads = [(7, 27, ('madder', 3), 1), (16, 23, ('woad', 3), 1), (25, 28, ('hide', 4), 2), (34, 20, ('ivory', 3), 0), (43, 29, ('iron', 3), 3), (52, 26, ('moss', 3), 1)]
    for x, foot, (r, t), kind in leads:
        far = 3 if kind == 2 else 2
        for y in range(14, foot):
            u = min(far, 1 + (y - 14) // 3)
            for side in (-1, 1):
                if kind == 3:                                                 # links
                    c.dot(x + side * u, y, C(r, t + (y % 3 == 0) - (y % 3 == 2) * 2))
                elif kind == 2:                                               # a rope with a lay to it
                    c.rect(x + side * u - (side > 0), y, x + side * u + (side < 0), y, C(r, t - (y % 3 == 1) - (side > 0)))
                else:
                    c.dot(x + side * u, y, C(r, t - (side > 0) - (kind == 0) * (y % 2)))
        c.rect(x - far + 1, foot, x + far - 1, foot, C(r, t - 1))
        if kind:
            c.map(x - 1, foot, ['898', '.8.'], {'8': C('gilt', 1), '9': C('gilt', 3)})
    for y in range(13, 30):                                                   # the last: round its peg twice, and a knot like a fist
        c.rect(59 - (y > 15) * 1, y, 62, y, C('hide', 4 - (y % 4 == 1) - (y % 4 == 2) * 2))
    c.rect(57, 14, 63, 17, C('hide', 3)); c.rect(57, 14, 62, 14, C('hide', 5)); c.rect(57, 16, 63, 16, C('hide', 1)); c.rect(58, 27, 63, 30, C('hide', 3)); c.rect(58, 27, 61, 27, C('hide', 5)); c.rect(59, 30, 63, 30, C('hide', 1))
    return hang(c, 4)


GLOVE = ['.ccc..', '.bbb..', 'aaaab.', 'aaaaba', 'aaab.a', 'a.ab..', 'a.a.b.', '..a...']     # by the wrist, fingers down


def shelf_fox():
    """What he has had to give back, out of reach of anybody under three feet: a spoon, an egg, left gloves, a candle-end, a wooden duck, a letter."""
    c, yy, xx = canvas(50, 34)
    for x in (6, 40):
        c.map(x, 23, ['4332', '.332', '..32', '...2'], {q: C(OAK, int(q)) for q in '1234'})
    c.rect(2, 20, 47, 22, C(OAK, 3)); c.rect(2, 20, 47, 20, C(OAK, 4)); c.rect(2, 22, 47, 22, C(OAK, 0)); worn(c, 2, 47, 20, 12)
    for x, y, r, t in ((10, 23, 'madder', 2), (19, 24, 'woad', 2), (27, 23, 'hide', 4), (34, 24, 'moss', 2)):
        lay(c, lambda n: n.map(x, y, GLOVE, {'a': C(r, t), 'b': C(r, t - 1), 'c': C('ivory', 3)})); c.dot(x + 2, y - 1, C(IRON, 4))
    lay(c, lambda n: n.map(4, 12, ['.788.', '78887', '78887', '.788.', '..8..', '..88.', '..87.', '..88.'], K))      # the key of somebody's cellar
    lay(c, lambda n: n.map(17, 13, ['.iih.', 'ihhhg', 'hhhhg', 'hhhgf', 'ihhhg', '.hgf.', '..g..'], STEEL))      # a very good tankard, dented by teeth
    lay(c, lambda n: n.map(24, 15, ['.ts.', 'tssr', 'tssr', 'ssrq', '.rq.'], K))
    lay(c, lambda n: n.map(30, 14, ['.44....', '4k43...', '5443.33', '..34433', '..33332', '..2222.'], {**{q: C('straw', int(q) - 1) for q in '2345'}, 'k': INK}))   # a duck on no wheels
    lay(c, lambda n: n.map(38, 12, ['sssssssr', 'srsssrsr', 'ssrrrssq', 'sssWVssq', 'sssVVssq', 'rrrrrrqq'], K))
    lay(c, lambda n: n.map(11, 13, ['.ih.', 'ihhg', '.hg.', '..h.', '..h.', '..hg', '..hg'], STEEL))                       # a spoon
    return hang(c, 3)


def fox_waiting(i):
    c, yy, xx, cx, y1 = piece(1, 1, 6, 4)
    little(c, cx, y1, 'fox', 'sit', i, 0, 'red', True)
    return c


def window_hortense():
    """Curtains that end, both, at the height of a goat."""
    c = Cel(34, 34)
    c.put(rooms.window('plain')[0], 6, 0)
    c.rect(1, 3, 32, 3, C(IRON, 3)); c.rect(1, 4, 32, 4, C(IRON, 1))
    for x0, n, ends in ((2, 7, (17, 19, 18, 15, 16, 14, 15)), (25, 7, (14, 13, 15, 16, 18, 17, 19))):
        for i in range(n):
            t = (3, 2, 2, 3, 1, 2, 1)[i]
            c.rect(x0 + i, 5, x0 + i, ends[i], C('madder', t))
            for y in (8, 13):
                c.dot(x0 + i, y, C('ivory', 3 - (t < 2)))
            c.dot(x0 + i, ends[i], C('madder', 0 if i % 3 else 4))
    return c, {'foot': [17, 33], 'hung': True, 'cells': [2, 0], 'panes': [10, 8, 14, 11]}


def _wicker(c, m, x0, x1):
    """Willow: over two stakes and under two, the stakes showing dark between."""
    yy, xx = grid_of(c)
    c.fill(m, 'hide', np.where((xx // 4 + yy // 2) % 2 == 0, 4, 3) - (yy % 2) + (xx < x0 + 5) - (xx > x1 - 7)); c.fill(m & ((xx - x0) % 4 == 3) & (yy % 4 < 2), 'hide', 1)


def nest(w, up, deep, cloth, who):
    """A basket seen from a little above, its cushion, whoever has it (`who` paints them), and its front over them."""
    c, yy, xx, cx, y1 = piece(w, 1, up, 1)
    x0, x1 = 2, w * 16 + 1
    mid, half = (x0 + x1) / 2, (x1 - x0) / 2
    lip, flat = y1 - deep, 5.6 if w > 1 else 4.6
    bow = np.sqrt(np.clip(1 - ((xx - mid) / (half + .5)) ** 2, 0, 1))
    back = (yy >= lip - flat * bow - 1) & (yy <= lip + 2) & (np.abs(xx - mid) <= half)
    _wicker(c, back, x0, x1); c.fill(back & ~move(back, 0, 2), 'hide', 4); c.fill(back & ~move(back, 0, 1), 'hide', 5)
    hole = ellipse(c.h, c.w, mid, lip, half - 2.5, flat - 1.4)
    c.fill(hole, cloth, 1); c.fill(hole & (yy > lip - 2), cloth, 2); c.fill(hole & (yy > lip) & (xx < mid + 3), cloth, 3)
    who(c, int(mid), lip)
    rim = lip + flat * .55 * bow
    front = (yy >= rim) & (yy <= y1) & (np.abs(xx - mid) <= half - np.maximum(0, yy - lip - 2) * .34 - (yy == y1) * 1.5)
    _wicker(c, front, x0, x1)
    roll = front & (yy < rim + 3)                                             # its edge, plaited thick
    c.fill(roll, 'hide', np.where((xx + yy * 2) % 6 < 3, 5, 3) - (xx > mid + half * .55)); c.fill(front & (yy >= rim + 3) & (yy < rim + 4), 'hide', 0); c.fill(front & (yy >= y1 - 1), 'hide', 1)
    return c


def baskets():
    """Three sizes, and nobody in the one that was meant."""
    def kitten(i):
        return lambda c, x, y: little(c, x + 3, y + 2, 'cat', 'sleep', i, 0, 'grey')

    def cub(i):
        return lambda c, x, y: little(c, x, y + 2, 'bear', 'sleep', i, 0, 'brown')

    def hen(i):                                                               # and what she thinks is hers
        def who(c, x, y):
            laid(c, farm.hen('hen_brown')(0, 'lie', i), x - 7, y + 2)
            little(c, x + 8, y + 2, 'griffin', 'sleep', i, 0, 'gold', True)
        return who
    return {'basket_great': stand([nest(3, 5, 10, 'madder', kitten(i)) for i in (0, 1)], 3, 1, fps=1.2), 'basket_middling': stand([nest(2, 11, 9, 'woad', hen(i)) for i in (0, 1)], 2, 1, fps=1),
            'basket_little': stand([nest(1, 9, 7, 'moss', cub(i)) for i in (0, 1)], 1, 1, fps=1.4)}


def aviary(i):
    """Willow bent into an onion, its door off its hinge: they all sit on top of it, and one inside, by choice."""
    c, yy, xx, cx, y1 = piece(2, 1, 44)
    top_, foot = 15, y1 - 9
    half = np.where(yy < 30, 13.5 * np.sqrt(np.clip(1 - ((yy - 30) / (30. - top_)) ** 2, 0, 1)), 13.5)
    cage = (yy >= top_) & (yy <= foot) & (np.abs(xx - 16.5) <= half)
    c.fill(cage, 'drift', 2); c.fill(cage & (xx > 20) & (yy > 24), 'drift', 1)
    for x in (cx - 5, cx + 6):
        c.rect(x, foot, x + 1, y1, C(OAK, 2)); c.rect(x, foot, x, y1, C(OAK, 3))
    laid(c, farm.sparrow(0, 'idle', (0, 0, 1, 0)[i]), 19, 41)                 # on its perch, inside
    c.rect(8, 41, 25, 41, C('hide', 4)); c.rect(8, 42, 25, 42, C('hide', 1))
    for k in (-1, -.66, -.33, 0, .33, .66, 1):                                # the bars, drawn in to the ring
        for y in range(top_, foot + 1):
            h = 13.5 * np.sqrt(max(0, 1 - ((y - 30) / (30. - top_)) ** 2)) if y < 30 else 13.5
            c.dot(round(16.5 + k * h), y, C('hide', 5 if k < 0 else 4 if k < .6 else 3))
    for y in (30, 38):
        c.rect(3, y, 30, y, C('hide', 4)); c.rect(4, y + 1, 29, y + 1, C('drift', 1)); c.rect(4, y, 12, y, C('hide', 5))
    c.rect(2, foot, 31, foot + 3, C('hide', 3)); c.rect(2, foot, 31, foot, C('hide', 5)); c.rect(2, foot + 3, 31, foot + 3, C('hide', 0)); c.rect(3, foot - 1, 30, foot - 1, C('thatch', 3)); c.rect(6, foot - 2, 20, foot - 2, C('thatch', 4))
    for x in range(4, 30, 5):
        c.rect(x, foot + 1, x, foot + 2, C('hide', 1))
    c.map(15, 9, ['.33.', '3..3', '3..2', '.32.', '.33.', '.22.'], {q: C(IRON, int(q)) for q in '23'})
    little(c, 11, 18, 'owl', 'sleep', i // 2, 0, 'brown')
    laid(c, farm.sparrow(0, 'idle', (0, 1, 0, 0)[i]), 23, 18, True)
    c.rect(2, 32, 5, 32, C(IRON, 3)); c.rect(5, 33, 5, 33, C(IRON, 1)); lantern(c, 2, 34, i)
    return c, [5, 40]


def tub_pond(i):
    """Half a cask, some rain, one lily that came with the frog. The plank is for getting out; it is mostly used for arriving."""
    c, yy, xx, cx, y1 = piece(3, 1, 9)
    body = (yy >= 12) & (yy <= y1) & (np.abs(xx - 26) <= 21.5 - np.maximum(0, yy - 13) * .22) & (np.hypot((xx - 26) / 21.5, (yy - 13) / 13) < 1.02)
    c.fill(body, 'hide', 2)
    for k in range(-5, 6):
        x = 26 + 21 * np.sin(k * .29)
        c.fill(body & (np.abs(xx - x) < .6), 'hide', 0); c.fill(body & (np.abs(xx - x - 1) < .6) & (k < 2), 'hide', 3)
    c.shade(body & (xx > 39), -1)
    hoop = body & (np.abs(yy - 18 - 2.2 * np.sqrt(np.clip(1 - ((xx - 26) / 22.) ** 2, 0, 1))) < .8)
    c.fill(hoop, IRON, 3); c.fill(hoop & (xx > 32), IRON, 1)
    lip = ellipse(c.h, c.w, 26, 11.5, 22, 7); c.fill(lip, 'hide', 4); c.fill(lip & (xx + yy * 2 > 62), 'hide', 3)
    pool = ellipse(c.h, c.w, 26, 11.5, 19.5, 5.2)
    c.fill(pool, 'water', 2); c.fill(pool & (yy < 9), 'water', 1); c.fill(pool & (np.hypot((xx - 19) / 9, (yy - 13) / 2.2) < 1), 'water', 3)
    for k, (x, y) in enumerate(((13, 9), (30, 14), (38, 10))):                # it is never quite still
        a = (i + k) % 4
        c.rect(x + a, y, x + a + 4, y, C('water', 4))
    c.map(33, 11, ['.mmm.mm', 'mMMmmmn', '.nmmnn.'], {'m': C('moss', 3), 'M': C('moss', 4), 'n': C('moss', 1)}); c.map(36, 9, ['.p.', 'pWp'], {'p': C('petal', 3), 'W': C('petal', 4)})
    for x, y, k, flip in ((20 + (0, 1, 1, 0)[i], 13, 0, False), (29 - (0, 0, 1, 1)[i], 10, 1, True)):
        laid(c, fowl.afloat(fowl.CHICKS, fowl.YOUNG, 6)(0, 'idle', (i + k) % 4), x, y, flip)
    laid(c, farm.frog(0, 'idle', (0, 0, 1, 0)[i]), 43, 14, True)
    ramp = poly(c.h, c.w, [(1, y1), (5, y1), (13, 10), (10, 9)])
    lay(c, lambda n: (solid(n, ramp, 'timber', 3, 2), [n.line(3 + k * 2, y1 - 3 - k * 4, 6 + k * 2, y1 - 2 - k * 4, C('timber', 1)) for k in range(4)]))
    return c


def rack_washing(i):
    """Monday's washing, and what goats think of Mondays."""
    c, yy, xx, cx, y1 = piece(3, 1, 24)
    for a, b in ((4, 9), (33, 28)):                                           # two trestles, crossed
        rod(c, [(a, y1), (b, 5)], .9, 'timber', 3); rod(c, [(b + (4 if a < 9 else -4), y1 - 2), (a + (1 if a < 9 else -1), 5)], .8, 'timber', 2)
    for y in (6, 14):
        c.rect(3, y, 34, y + 1, C('timber', 3)); c.rect(3, y, 34, y, C('timber', 5))
    shirt = poly(c.h, c.w, [(8, 7), (19, 7), (22, 12), (19, 13), (18, 11), (18, 24), (9, 24), (9, 11), (7, 13), (5, 12)])
    lay(c, lambda n: (n.fill(shirt, 'plaster', 4), n.fill(shirt & (xx > 15), 'plaster', 2), n.fill(shirt & (xx == 12) & (yy > 11), 'ivory', 2)))
    lay(c, lambda n: (n.rect(24, 7, 27, 16, C('madder', 2)), n.rect(24, 9, 27, 9, C('ivory', 3)), n.rect(24, 12, 27, 12, C('ivory', 3)), n.rect(24, 17, 29, 19, C('madder', 2)), n.rect(24, 7, 24, 18, C('madder', 3))))   # one sock
    little(c, 40, y1, 'ram', 'idle', i, 0, 'white', True)
    hem = [(28, 15), (30, 19), (32, 21 + (i == 1)), (33, 22 + (i in (1, 2)))]
    for (a, b), (d, e) in zip(hem, hem[1:]):                                  # the other, on its way
        for k in range(3):
            c.line(a, b + k, d, e + k, C('woad', 3 - k))
    return c


def post_climb(i):
    """The mast of a boat, roped from top to toe so that they would leave the curtains be. Whoever is up there went up by himself."""
    c, yy, xx, cx, y1 = piece(1, 1, 46, 4)
    foot = ellipse(c.h, c.w, cx, y1 - 2.5, 9, 3.4)
    c.fill(foot, OAK, 2); c.fill(foot & ~move(foot, 0, -1), OAK, 0); c.fill(foot & ~move(foot, 1, 1), OAK, 4)
    for k, t in enumerate((4, 4, 3, 3, 2, 1)):
        c.rect(cx - 3 + k, 20, cx - 3 + k, y1 - 4, C('hide', t))
    for y in range(26, y1 - 6, 2):
        for k in range(6):
            nudge(c, cx - 3 + k, y + (k > 3), -1)
    for y, side, n in ((36, 1, 8), (46, -1, 7)):                              # two pegs, for the way down
        a = cx + (3 if side > 0 else -3 - n); c.rect(a, y, a + n, y + 2, C(T, 3)); c.rect(a, y, a + n, y, C(T, 5)); c.rect(a, y + 2, a + n, y + 2, C(T, 1))
    for x, y, n in ((cx - 2, 40, 6), (cx, 48, 5), (cx + 1, 31, 5)):           # threads that gave
        c.rect(x, y, x, y + n, C(OAK, 1)); c.dot(x + 1, y + n + 1, C('hide', 5))
    c.rect(2, 19, c.w - 4, 22, C(T, 3)); c.rect(2, 19, c.w - 4, 19, C(T, 5)); c.rect(2, 22, c.w - 4, 22, C(T, 1)); c.rect(4, 23, c.w - 6, 23, C(T, 0))
    little(c, cx - 1, 20, 'lion', 'sit', i, 0, 'sand')
    c.rect(c.w - 7, 23, c.w - 7, 30, C('hide', 4)); c.map(c.w - 9, 30, ['.43.', '4332', '3321', '.21.'], {q: C('madder', int(q)) for q in '1234'})   # a ball on a string
    return c


def bowls_row():
    """In order of appetite. The last is a thimble, and it is licked cleaner than any."""
    c, yy, xx, cx, y1 = piece(3, 1, 0)
    for x, w, h, r, t, inside in ((1, 15, 7, 'madder', 2, ('soil', 2)), (18, 11, 6, 'woad', 2, ('plaster', 5)), (31, 8, 5, 'hide', 3, ('soil', 2)), (40, 5, 4, 'moss', 2, ('plaster', 5)), (46, 2, 3, 'gilt', 2, None)):
        def one(n):
            side = (yy > y1 - h) & (yy <= y1) & (np.abs(xx - x - (w - 1) / 2) <= w / 2 - np.maximum(0, yy - y1 + h - 3) * .55)
            n.fill(side, r, t); n.fill(side & (xx < x + w * .3), r, t + 1); n.fill(side & (xx > x + w * .75), r, t - 1)
            rim = ellipse(c.h, c.w, x + (w - 1) / 2, y1 - h + 1, w / 2, max(1.1, w / 6)); n.fill(rim, r, t + 1)
            if inside:
                n.fill(ellipse(c.h, c.w, x + (w - 1) / 2, y1 - h + 1, w / 2 - 1.4, max(.8, w / 6 - 1)), *inside)
        lay(c, one)
    c.map(4, y1 - 8, ['.33.', '3223'], {'3': C('soil', 3), '2': C('soil', 1)})
    return stand(c, 3, 1)


def dragonet_sorry(i):
    """The one who sneezed."""
    c, yy, xx, cx, y1 = piece(1, 1, 8, 3)
    little(c, cx, y1, 'dragonet', 'sleep', i // 2, 0)
    if i:                                                                     # and will again
        c.map(3 - i // 2, 14 - i * 3, ['gg', 'gf'] if i < 3 else ['.f', 'f.'], {'g': C('ash', 4), 'f': C('ash', 3)})
    return c


def bucket_ready():
    """Water, a rag on its rim. It is kept full."""
    c, yy, xx, cx, y1 = piece(1, 1, 3)
    slats(c, 4, 7, 14, y1, 83, 'hide', 2, (3, 4)); c.rect(4, y1, 4, y1, -1); c.rect(14, y1, 14, y1, -1)
    for y in (10, 15):
        c.rect(4, y, 14, y, C(IRON, 3)); c.rect(9, y, 14, y, C(IRON, 1))
    lip = ellipse(c.h, c.w, 9, 6.5, 6.4, 2.8); c.fill(lip, 'hide', 4); c.fill(ellipse(c.h, c.w, 9, 6.5, 4.8, 1.6), 'water', 2); c.rect(6, 6, 9, 6, C('water', 4))
    c.map(11, 5, ['ss.', 'srr', 'srq', 'rrq', '.qp', '.q.'], K)
    return stand(c, 1, 1)


def rug_rag():
    """Everything they have ever torn, plaited, and sewn round and round the first plait."""
    w, h = 96, 48
    c = Cel(w + 2, h + 2)
    yy, xx = grid_of(c)
    dx, dy = np.maximum(0, np.abs(xx - 48.5) - 25) * np.sign(xx - 48.5), yy - 24.5
    d = np.hypot(dx, dy) + (noise(c.h, c.w, 21, 6) - .5) * 1.4
    along = np.where(np.abs(xx - 48.5) <= 25, xx * np.where(dy < 0, 1, -1), np.arctan2(dy, dx) * 14)
    dyes = [('woad', 1), ('hide', 2), ('ivory', 1), ('madder', 1), ('hide', 3), ('woad', 1), ('moss', 2), ('ivory', 1), ('madder', 1), ('woad', 0)]   # from the middle out
    k = np.clip((d / 2.3).astype(int), 0, 9)
    m = d < 22.4
    for n, (ramp, t) in enumerate(dyes):
        ring_ = m & (k == n)
        c.fill(ring_, ramp, t); c.fill(ring_ & (np.floor(along / 3 + n * 1.7) % 3 == 0), ramp, t + 1)
        c.fill(ring_ & (move(k, 0, -1) != k) & (dy > 0), ramp, max(0, t - 1))
    c.fill(m & ~move(m, 0, -1), 'woad', 0)
    tread = m & (np.hypot((xx - 44) / 22, (yy - 15) / 8) + (noise(c.h, c.w, 9, 8) - .5) * .5 < .8)      # where they lie, it has gone flat and pale
    c.shade(tread & (yy % 2 == 0), 1)
    c.c = np.where(m, c.c, -1)
    c.c[0], c.c[-1], c.c[:, 0], c.c[:, -1] = -1, -1, -1, -1
    return c, {'foot': [c.w // 2, c.h - 1], 'cells': [6, 3], 'flat': True}


def bale_seat():
    """A bale nobody has untied yet. Give them a day."""
    c, yy, xx, cx, y1 = piece(1, 1, 0, 1)
    m = (xx >= 2) & (xx <= 17) & (yy >= 3) & (yy <= y1)
    _straw(c, m, 91, (2, 3, 4, 1), (3, 7), 6); c.fill(m & (yy < 8), 'thatch', 4); c.fill(m & (yy < 8) & ((xx + yy * 3) % 7 < 2), 'thatch', 5); c.fill(m & (yy == 8), 'thatch', 1); c.shade(m & (xx > 15), -1)
    for x in (6, 13):
        c.rect(x, 3, x, y1, C('boot', 2)); c.rect(x, 3, x, 7, C('boot', 3))
    return stand(c, 1, 1)


# ==== the post house: what the couriers come home to, between two rounds

ROADS = [('woad', 2), ('soot', 1), ('ash', 3), ('plaster', 4)]                # the sea's, the mine's, the tower's, the pass's


def post_wall(c):
    """Lime; boards of the red the riders wear; and between the two, the edge every letter has."""
    lime(c, 5, 20, 71, 4, .7)
    yy, xx = grid_of(c)
    band = (yy >= 14) & (yy <= 17)
    k = ((xx + 17 - yy) // 4) % 4
    c.fill(band, 'ivory', 4); c.fill(band & (k == 0), 'madder', 2); c.fill(band & (k == 2), 'woad', 2)
    faded = band & (noise(c.h, c.w, 17, 75, 9) > .62)
    c.shade(faded & (k % 2 == 0), 1); c.fill((yy == 18), 'ivory', 1)
    dado(c, 23, 29, 72, 'madder', 1, (9, 15)); rail(c, 20); skirting(c); plate(c, 73)


def post_floor(c, worn):
    """Flags from the old customs yard, hollowed between the door and the table by people in a hurry."""
    flags(c, 74, [('ash', 3), ('ash', 3), ('ash', 3), ('stone', 3)], worn=worn * .62)


DOVES = {'grey': {'a': C('slate', 3), 'b': C('slate', 2), 'c': C('slate', 4), 'g': C('moss', 3), 'v': C('wine', 3), 'y': C('ivory', 3), 'k': INK, 'o': C('rust', 3)},
         'white': {'a': C('plaster', 5), 'b': C('plaster', 3), 'c': C('plaster', 5), 'g': C('plaster', 4), 'v': C('plaster', 4), 'y': C('hide', 4), 'k': INK, 'o': C('rust', 3)},
         'brown': {'a': C('drift', 3), 'b': C('drift', 2), 'c': C('drift', 4), 'g': C('moss', 2), 'v': C('wine', 2), 'y': C('ivory', 3), 'k': INK, 'o': C('rust', 3)}}
UPRIGHT = ['.cc.....', 'ckaa....', 'yagg....', '.vvaaab.', '.caabbab', '..aaaabb']
ROUND = ['..cc....', '.ckaa...', '.ygga...', '.vvaaab.', '.caabbab', '..aaaabb']     # her neck drawn in
BACK = ['...cc...', '..aakc..', '..aggy..', '.vvaaab.', '.caabbab', '..aaaabb']      # looking behind her
LOAF = ['........', '.cca....', 'ybaaa...', '.gvaaaa.', '.caabbab', '..aaaabb']         # asleep, her neck gone


def dove(c, x, y, rows, coat='grey', flip=False, feet=False):
    c.map(x, y, [*rows, '...o.o..'] if feet else rows, DOVES[coat], flip)


def pigeonhole(c, x, y, kind, n, i):
    """One hole, 8 x 6, and what waits in it."""
    c.rect(x, y, x + 7, y + 5, C('cocoa', 0)); c.rect(x, y, x + 7, y, INK); c.rect(x, y, x, y + 5, INK)
    if kind == 'l':                                                           # letters on edge, no two of a height
        for k in range(3 + n % 2):
            a, top_ = x + 1 + k * 2 - (n % 3 == 0 and k > 1), y + 1 + (n * 3 + k * 5) % 3
            c.rect(a, top_, a, y + 5, C('ivory', 4 - (k + n) % 2)); c.rect(a + 1, top_ + 1, a + 1, y + 5, C('ivory', 2))
    elif kind == 'f':                                                         # lying flat, and the last one's seal
        for k in range(2 + n % 2):
            c.rect(x + 1 + (n + k) % 2, y + 5 - k * 2, x + 6 + (k + n) % 2, y + 5 - k * 2, C('ivory', 2)); c.rect(x + 1 + (n + k) % 2, y + 4 - k * 2, x + 6 + (k + n) % 2, y + 4 - k * 2, C('ivory', 4))
        c.dot(x + 4, y + 4 - (1 + n % 2) * 2 + 1, C('madder', 3))
    elif kind == 'p':                                                         # a parcel, string round it
        c.rect(x + 1, y + 2, x + 6, y + 5, C('hide', 3)); c.rect(x + 1, y + 2, x + 6, y + 2, C('hide', 4)); c.rect(x + 3, y + 2, x + 3, y + 5, C('madder', 2)); c.rect(x + 6, y + 3, x + 6, y + 5, C('hide', 1))
    elif kind == 'r':                                                         # two rolled maps
        c.map(x + 1, y + 2, ['.44...', '4214..', '34344.', '.34214'], {q: C('ivory', int(q)) for q in '1234'})
    elif kind == 's':                                                         # from the sea, wrapped, but not for long enough
        c.rect(x + 1, y + 3, x + 6, y + 5, C('ivory', 3)); c.rect(x + 1, y + 3, x + 6, y + 3, C('ivory', 4)); c.map(x + 2, y, ['c.c', 'ccb', '.c.'], {'c': C('mist', 3), 'b': C('mist', 1)})
    elif kind == 'k':                                                         # with thumbs on them
        c.rect(x + 1, y + 2, x + 6, y + 5, C('ivory', 3)); c.rect(x + 1, y + 2, x + 6, y + 2, C('ivory', 4)); c.map(x + 2 + n % 2, y + 3, ['.u.', 'uu.'] if n % 3 else ['..uu', '...u'], {'u': C('soot', 1)})
    elif kind == 'w':                                                         # knitted, for somebody up there
        c.map(x + 1, y + 1, ['.442.', '.442.', '44424', '44442', '.332.'], {q: C('madder', int(q)) for q in '234'})
    elif kind == 'n':                                                         # what a letter is for, if you ask her
        c.map(x, y + 3, ['.t.pp.s.', 'tsqppqst', 'qtqsqtsq'], {**{q: C('ivory', t) for q, t in zip('qrst', (1, 2, 3, 4))}, 'p': C('plaster', 5)})
    elif kind == 'a':
        dove(c, x, y, (UPRIGHT, UPRIGHT, BACK, UPRIGHT)[i], 'grey')
    elif kind == 'b':
        dove(c, x, y + (0, 0, 1, 1)[i] * 0, LOAF, 'brown'); c.shade((grid_of(c)[0] == y + 2) & (grid_of(c)[1] > x + 1) & (grid_of(c)[1] < x + 6) & (i > 1), 1)
    elif kind == 'c':
        dove(c, x, y, (ROUND, UPRIGHT, UPRIGHT, ROUND)[i], 'white', True)


def wall_sorting(i):
    """A hole for every door between the sea and the pass, the four roads each under its colour. The doves were told that the holes were for letters."""
    c, yy, xx, cx, y1 = piece(7, 1, 36)
    top_ = 8                                                                  # above it, those who sit on it
    c.rect(1, top_, 112, top_ + 3, C(T, 3)); c.rect(1, top_, 112, top_, C(T, 5)); c.rect(1, top_ + 3, 112, top_ + 3, C(T, 0)); strokes(c, 2, top_ + 1, 111, top_ + 2, 61, 26, (6, 16), .25)
    c.rect(2, top_ + 4, 111, y1, C(T, 2))
    emblem = [['.ww.w', 'wwwww', '.ww.w'], ['.www.', 'w.w.w', '..w..'], ['w.w.w', 'wwwww', '.www.'], ['..w..', '.www.', 'wwwww']]
    rows = ['lfslpflfl', 'kplfkklrf', 'eanebeefe', 'lwfcflpfl']
    for s, (ramp, t) in enumerate(ROADS):
        x0 = 1 + s * 28
        c.rect(x0 + 1, top_ + 4, x0 + 26, top_ + 8, C(ramp, t)); c.rect(x0 + 1, top_ + 4, x0 + 26, top_ + 4, C(ramp, t + 1)); c.rect(x0 + 1, top_ + 8, x0 + 26, top_ + 8, C(ramp, max(0, t - 1)))
        c.map(x0 + 12, top_ + 5, emblem[s], {'w': C('slate', 2) if s == 3 else C('soot', 1) if s == 2 else C('ivory', 4)})
        c.rect(x0, top_ + 4, x0, y1 - 11, C(T, 4)); c.rect(x0 + 27, top_ + 4, x0 + 27, y1 - 11, C(T, 1))
        for n, kind in enumerate(rows[s]):
            pigeonhole(c, x0 + 1 + (n % 3) * 9, top_ + 10 + (n // 3) * 7, kind, n + s * 2, i)
        for n in range(3):
            c.rect(x0 + 1, top_ + 9 + n * 7, x0 + 26, top_ + 9 + n * 7, C(T, 4 - (n > 0))); c.rect(x0 + 9 + n * 9, top_ + 9, x0 + 9 + n * 9, top_ + 29, C(T, 3 if n < 2 else 1))
    y = top_ + 30
    c.rect(0 + 1, y, 112, y, C(T, 5)); c.rect(1, y + 1, 112, y + 2, C(T, 3)); c.rect(1, y + 2, 112, y + 2, C(T, 1)); worn(c, 1, 112, y, 62)
    for s in range(8):                                                        # drawers, for what is late, early, wet, torn, and string
        x0 = 2 + s * 14
        c.rect(x0, y + 4, x0 + 12, y1 - 2, C(T, 3)); c.rect(x0, y + 4, x0 + 12, y + 4, C(T, 4)); c.rect(x0 + 12, y + 5, x0 + 12, y1 - 2, C(T, 1)); c.rect(x0, y1 - 2, x0 + 12, y1 - 2, C(T, 1)); c.rect(x0 + 13, y + 3, x0 + 13, y1 - 2, C(T, 0))
        c.rect(x0 + 5, y + 6, x0 + 7, y + 6, C('gilt', 3)); c.rect(x0 + 5, y + 7, x0 + 7, y + 7, C('gilt', 1))
    c.rect(2, y1 - 1, 111, y1, C(T, 0)); c.rect(2, y + 3, 111, y + 3, C(T, 0))
    lay(c, lambda n: (n.rect(75, y + 2, 81, y + 5, C('ivory', 4)), n.rect(75, y + 5, 81, y + 5, C('ivory', 2)), n.dot(78, y + 4, C('madder', 3))))   # one that fell behind, last year
    for x, rows_, coat, flip in ((20, (UPRIGHT, BACK, BACK, UPRIGHT)[i], 'brown', True), (66, (LOAF, LOAF, LOAF, LOAF)[i], 'grey', False), (77, (ROUND, ROUND, UPRIGHT, UPRIGHT)[i], 'white', False)):
        dove(c, x, top_ - 6, rows_, coat, flip)
    return c


def stripes(c, m, along):
    """The slanted red and blue of a letter's edge, where `m`; `along`: which way it runs."""
    k = (along // 4) % 4
    c.fill(m, 'ivory', 3); c.fill(m & (k == 0), 'madder', 2); c.fill(m & (k == 2), 'woad', 1)


def runner_post():
    """Woven by three generations of riders with one bad leg each. A letter in the middle; it has been stepped on by everybody it was for."""
    w, h = 40, 78
    c = Cel(w + 2, h + 2)
    yy, xx = grid_of(c)
    m = (xx >= 1) & (xx <= w) & (yy >= 3) & (yy <= h - 2)
    c.fill(m, 'madder', 1); c.fill(m & (yy % 2 == 0) & ((xx + yy // 2 * 3) % 5 < 2), 'madder', 2)
    tread = m & (np.hypot((xx - 20 - 3 * np.sin(yy / 13)) / 9, (yy - 40) / 46) + (noise(c.h, c.w, 9, 21) - .5) * .45 < .82)
    c.shade(tread, 1)
    edge = m & (np.minimum(np.minimum(xx - 1, w - xx), np.minimum(yy - 3, h - 2 - yy)) < 4)
    stripes(c, edge, np.where((yy < 7) | (yy > h - 6), xx, yy + xx)); c.fill(m & (np.minimum(np.minimum(xx - 1, w - xx), np.minimum(yy - 3, h - 2 - yy)) == 4), 'madder', 0)
    for x0, y0, x1, y1, t in ((10, 30, 31, 30, 3), (10, 47, 31, 47, 2), (10, 30, 10, 47, 3), (31, 30, 31, 47, 2)):
        c.rect(x0, y0, x1, y1, C('ivory', t))
    c.line(10, 30, 20, 39, C('ivory', 3)); c.line(31, 30, 21, 39, C('ivory', 3)); c.line(10, 47, 17, 40, C('ivory', 2)); c.line(31, 47, 24, 40, C('ivory', 2)); c.map(19, 37, ['.gg.', 'gggg', 'gggf', '.ff.'], {'g': C('gilt', 3), 'f': C('gilt', 1)})
    for x in range(2, w, 2):                                                  # fringe
        for y, n in ((1, 2), (h - 1, 1 + (x % 3 > 0))):
            c.rect(x, y, x, y + n - 1, C('ivory', 3 - (x % 4 == 0)))
    c.fill(m & ~move(m, 0, -1) & (xx % 2 == 1), 'madder', 0)
    return c, {'foot': [c.w // 2, c.h - 1], 'cells': [3, 5], 'flat': True}


def letter(c, x, y, t=4, seal='madder', w=6):
    lay(c, lambda n: (n.rect(x, y, x + w, y + 3, C('ivory', t)), n.rect(x, y + 3, x + w, y + 3, C('ivory', t - 2)), n.dot(x + 1, y + 1, C('ivory', t - 1)), n.dot(x + w - 1, y + 1, C('ivory', t - 1)), n.map(x + w // 2, y + 1, ['ab'], {'a': C(seal, 3), 'b': C(seal, 1)})), line=('ivory', 0))


FLAMES = [['..-..', '.-+..', '.+*-.', '-+*+.', '.+*+.'], ['.....', '..-..', '.-+-.', '.+*+.', '-+*+.'], ['..-..', '..+-.', '.-*+.', '.+*+-', '.+*+.'], ['.....', '.-...', '.-+..', '-+*+.', '.+*+.']]


def table_sorting(i):
    """Everything goes over this table once. The lamp on it is lit before the shutters are open and put out after everybody else's."""
    c, yy, xx, cx, y1 = piece(5, 1, 25)
    top(c, 1, 21, 80, 29, 31, 3); c.rect(3, 31, 78, y1 - 4, C(T, 2)); c.rect(3, 31, 78, 32, C(T, 0))
    for x in (5, 24, 43, 62):
        c.rect(x, 33, x + 15, y1 - 5, C(T, 3)); c.rect(x, 33, x + 15, 33, C(T, 4)); c.rect(x + 15, 34, x + 15, y1 - 5, C(T, 1)); c.rect(x, y1 - 5, x + 15, y1 - 5, C(T, 1)); c.rect(x + 6, 35, x + 9, 35, C('gilt', 3)); c.rect(x + 6, 36, x + 9, 36, C('gilt', 1))
    for x in (3, 40, 76):
        leg(c, x, 31, y1, 2, T, 2)
    g = rng(33)
    for k in range(17):                                                       # the morning's, tipped out
        a, r = g.uniform(0, 6.28), 1 - k / 17
        letter(c, int(12 + 8 * r * np.cos(a)), int(24 - k * .52 + 3 * r * np.sin(a)), 4 - (k % 4 == 1), ('madder', 'woad', 'madder', 'moss')[k % 4], 5 + k % 2)
    for x in (30, 31):                                                        # wax, and what it is pressed with
        c.rect(x, 19, x, 26, C('madder', 3 - (x > 30)))
    lay(c, lambda n: n.map(33, 21, ['.98.', '.87.', '4332', '3221', '8776'], K))
    lay(c, lambda n: (n.rect(cx - 5, 25, cx + 4, 27, C('gilt', 1)), n.rect(cx - 5, 25, cx + 1, 25, C('gilt', 3)), n.rect(cx - 1, 21, cx, 24, C('gilt', 2)), n.dot(cx - 1, 22, C('gilt', 4)),
                      n.map(cx - 5, 16, ['..788776..', '.78998776.', '7899887766', '.78887766.', '..677766..'], K), n.rect(cx - 3, 14, cx + 2, 15, C('gilt', 1)), n.rect(cx - 3, 14, cx - 1, 14, C('gilt', 3))))
    glass = (np.abs(xx - cx + .5) <= 2.6 + 1.4 * (yy > 6) * (yy < 12)) & (yy >= 1) & (yy <= 13)
    lay(c, lambda n: (n.fill(glass, 'gilt', 2), n.fill(glass & (yy < 7), 'hide', 3), n.fill(glass & (yy < 4), 'hide', 1)))
    c.glow = np.where(glass & (yy > 3), C('flame', 0), c.glow); c.fill(glass & ~move(glass, 1, 0), 'plaster', 4); c.dot(cx + 2, 10, C('plaster', 5))
    c.map(cx - 3, 8, FLAMES[i % 4], FIRE)
    c.rect(59, 9, 59, 25, C('gilt', 2)); c.rect(60, 9, 60, 25, C('gilt', 1)); lay(c, lambda n: n.map(56, 25, ['.888776.', '87777766'], K))              # the scales: a letter, against a pebble that has always weighed the same
    c.line(52, 11, 67, 9, C('gilt', 3)); c.dot(59, 8, C('gilt', 4))
    for x, y in ((52, 11), (67, 9)):
        c.line(x, y, x - 3, y + 8, C('gilt', 1)); c.line(x, y, x + 3, y + 8, C('gilt', 1)); lay(c, lambda n: n.map(x - 4, y + 9, ['788887776', '.6777766.'], K))
    c.rect(50, 18, 55, 19, C('ivory', 4)); c.dot(52, 19, C('madder', 3)); c.map(66, 15, ['.32.', '3321'], {q: C(S, int(q)) for q in '123'})
    for k, (ramp, t) in enumerate(ROADS):                                     # and gone through, a bundle a road
        x, y = 70 + (k % 2) * 1, 24 - k * 3
        lay(c, lambda n: (n.rect(x, y, x + 8, y + 2, C('ivory', 3 + k % 2)), n.rect(x, y + 1, x + 8, y + 1, C('ivory', 2)), n.rect(x + 3, y, x + 4, y + 2, C(ramp, t))), line=('cocoa', 1))
    return c, [cx, 9]


def map_roads():
    """The valley as those who walk it know it: too long on the way up. Red wool from door to door, and four pins, a road's end each."""
    c, yy, xx = canvas(66, 34)
    c.rect(2, 4, 63, 5, C(T, 4)); c.rect(2, 6, 63, 6, C(T, 1)); c.rect(1, 3, 2, 7, C(T, 3)); c.rect(63, 3, 64, 7, C(T, 2))
    m = (xx >= 4) & (xx <= 61) & (yy >= 7) & (yy <= 30) & ~((yy > 28) & (noise(34, 66, 5, 83, 40) > .66)) & ~((xx > 58) & (yy > 27))
    n = noise(34, 66, 13, 81, 8)
    c.fill(m, 'ivory', 3); c.fill(m & (tidy((n > .6).astype(int), m, 2) > 0), 'ivory', 4); c.fill(m & (np.minimum(np.minimum(xx - 4, 61 - xx), 30 - yy) < 2), 'ivory', 2)
    sea = m & (xx + yy * .7 < 28 + 3 * np.sin(yy * .5)) & (xx > 5) & (yy < 29) & (yy > 14)
    c.fill(sea, 'woad', 3); c.fill(sea & ~move(sea, -1, 0), 'woad', 1); c.fill(sea & ((xx + yy * 2) % 9 < 2) & (yy % 4 == 1), 'woad', 4)
    for x, y in ((38, 8), (45, 7), (51, 9), (44, 12)):                        # the pass and its peaks
        c.map(x, y, ['...4...', '..443..', '.43332.', '4333221'], {'4': C('plaster', 5), '3': C('ash', 3), '2': C('ash', 2), '1': C('ash', 1)})
    for x, y in ((29, 9), (34, 11), (27, 13), (40, 24), (45, 25), (50, 24), (36, 26)):
        c.map(x, y, ['.MM.', 'MMmm', 'Mmmn', '.no.'], {'M': C('moss', 3), 'm': C('moss', 2), 'n': C('moss', 1), 'o': C('hide', 1)})
    river = [(47, 16), (42, 18), (38, 17), (33, 21), (26, 22), (20, 24)]
    for a, b in zip(river, river[1:]):
        c.line(*a, *b, C('woad', 2)); c.line(a[0], a[1] + 1, b[0], b[1] + 1, C('woad', 3))
    home, ends = (32, 19), [((16, 18), ROADS[0]), ((56, 22), ROADS[1]), ((22, 10), ROADS[2]), ((48, 13), ROADS[3])]
    for (x, y), _ in ends:                                                    # wool, and it sags
        for k in range(41):
            u = k / 40; c.dot(home[0] + (x - home[0]) * u, home[1] + (y - home[1]) * u + 1.6 * np.sin(u * 3.14), C('madder', 3 if k % 6 else 1))
    for (x, y), (ramp, t) in ends:
        lay(c, lambda q: q.map(x - 1, y - 2, ['21', '10'], {k: C(ramp, max(0, t - 1 + int(k))) for k in '012'}))
    lay(c, lambda q: q.map(home[0] - 2, home[1] - 3, ['.33.', '3332', '4442', '4142'], {'3': C('madder', 3), '2': C('madder', 1), '4': C('plaster', 5), '1': C('cocoa', 0)}))
    c.shade(m & np.isin(xx, (23, 42)), -1); c.shade(m & np.isin(xx, (24, 43)) & (yy % 3 > 0), 1)                                                    # folds
    return hang(c, 4)


def clock_slow(i):
    """Taller than any of them, and older than the guild. Its bob takes its time."""
    c, yy, xx, cx, y1 = piece(1, 1, 31, 1)
    O = OAK
    c.rect(2, 3, 17, 18, C(O, 3)); c.rect(1, 2, 18, 3, C(O, 4)); c.rect(1, 4, 18, 4, C(O, 1)); c.rect(4, 1, 15, 1, C(O, 4)); c.rect(2, 5, 2, 18, C(O, 4)); c.rect(17, 5, 17, 18, C(O, 1)); c.rect(1, 18, 18, 19, C(O, 2)); c.rect(1, 18, 18, 18, C(O, 4))
    d = np.hypot(xx - 9.5, yy - 11)
    c.fill(d < 6.4, 'gilt', 2); c.fill((d < 6.4) & (xx + yy < 19), 'gilt', 3); c.fill(d < 5.3, 'ivory', 4); c.fill((d < 5.3) & (xx + yy > 23), 'ivory', 3)
    for a in range(12):
        c.dot(9.5 + 4.4 * np.sin(a * .5236), 11 - 4.4 * np.cos(a * .5236), C('soot', 2 if a % 3 else 0))
    c.line(9, 11, 7, 9, INK); c.line(9, 11, 9, 7, INK); c.dot(9, 11, C('gilt', 1))
    c.rect(4, 20, 15, y1 - 8, C(O, 2)); c.rect(4, 20, 4, y1 - 8, C(O, 4)); c.rect(15, 20, 15, y1 - 8, C(O, 1)); c.rect(6, 22, 13, y1 - 10, INK); c.rect(6, 22, 6, y1 - 10, C(O, 0))
    x = 9.5 + (-2, 0, 2, 0)[i % 4]
    c.line(9.5, 22, x, y1 - 15, C('gilt', 2)); lay(c, lambda n: n.map(int(x) - 1, y1 - 15, ['.98.', '9887', '8776', '.76.'], K), line=('ink', 0))
    c.rect(12, 23, 12, 26, C('mist', 2)); c.rect(2, y1 - 7, 17, y1, C(O, 2)); c.rect(1, y1 - 8, 18, y1 - 7, C(O, 4)); c.rect(1, y1 - 6, 18, y1 - 6, C(O, 0)); c.rect(5, y1 - 4, 14, y1 - 2, C(O, 3)); c.rect(5, y1 - 2, 14, y1 - 2, C(O, 1)); c.rect(17, y1 - 5, 17, y1, C(O, 0)); c.rect(2, y1, 17, y1, C(O, 0))
    return c


def drawer_nowhere(i):
    """For letters that say « to my uncle, by the river ». It stopped shutting in the spring; whoever has an idea leaves the pencil where it was."""
    c, yy, xx, cx, y1 = piece(2, 1, 25)
    d = 12                                                                    # above it, the candle people think by
    slats(c, 2, d + 8, 31, y1 - 2, 63, 'hide', 2, (9, 14)); top(c, 1, d + 6, 32, d + 9, 64, 2, 'hide', 3)
    for x, y in ((18, 12), (3, 20), (18, 20)):
        y += d
        c.rect(x, y, x + 12, y + 5, C('hide', 3)); c.rect(x, y, x + 12, y, C('hide', 4)); c.rect(x + 12, y + 1, x + 12, y + 5, C('hide', 1)); c.rect(x, y + 6, x + 12, y + 6, C('hide', 0)); c.rect(x + 5, y + 2, x + 7, y + 2, C(IRON, 4)); c.rect(x + 5, y + 3, x + 7, y + 3, C(IRON, 1))
    c.rect(3, d + 11, 16, d + 17, C('cocoa', 0))
    f = candle(c, 17, d + 6, 6, i); lay(c, lambda n: n.map(14, d + 6, ['8777776', '.67766.'], K), line=('hide', 0))
    for k, (x, y) in enumerate(((3, 10), (9, 9), (4, 7), (11, 11), (4, 12), (8, 11))):
        letter(c, x, d + y, 4 - k % 2, ('madder', 'moss', 'woad')[k % 3], 5)
    lay(c, lambda n: (n.rect(2, d + 15, 17, d + 20, C('hide', 3)), n.rect(2, d + 15, 17, d + 15, C('hide', 5)), n.rect(2, d + 20, 17, d + 20, C('hide', 1)), n.rect(8, d + 17, 11, d + 17, C(IRON, 4)), n.rect(8, d + 18, 11, d + 18, C(IRON, 1))), line=('hide', 0))
    letter(c, 23, d + 5, 4, 'woad'); letter(c, 25, d + 3, 3, 'madder', 5); c.line(21, d + 7, 24, d + 9, C('madder', 3)); c.dot(24, d + 9, C('soot', 1))
    for x in (2, 30):
        c.rect(x, y1 - 2, x + 1, y1, C('hide', 1))
    letter(c, 12, y1 - 3, 4, 'moss')
    return c, f


def drawer_undared():
    """Not that anybody would steal them. A corner sticks out, and it is singed."""
    c, yy, xx, cx, y1 = piece(1, 1, 14, 1)
    slats(c, 2, 9, 17, y1 - 2, 66, OAK, 3, (5, 6)); top(c, 1, 5, 18, 9, 66, 2, OAK, 4); c.rect(2, 10, 17, 10, C(OAK, 0)); c.rect(17, 11, 17, y1 - 2, C(OAK, 1)); c.rect(2, y1 - 3, 17, y1 - 2, C(OAK, 1))
    for x in (3, 15):
        c.rect(x, 9, x + 1, y1 - 2, C(IRON, 2)); c.rect(x, 9, x, y1 - 2, C(IRON, 4)); leg(c, x - 1, y1 - 2, y1, 2, OAK, 2)
    lay(c, lambda n: n.map(9, 21, ['.tttt', 'tsssr', 'Kssrr', 'KKsrr'], {**{q: C('ivory', t) for q, t in zip('rst', (2, 3, 4))}, 'K': C('soot', 0)}), line=('ink', 0))
    for side in (-1, 1):                                                      # the chain, from both its corners to the lock
        for k in range(8):
            x, y = 9.5 + side * (8.5 - k), 11 + k * .6
            c.dot(x, y + 1, C(OAK, 0)); c.dot(x, y, C(IRON, 4) if k % 2 else C('ash', 4)); c.dot(x, y - 1, C(IRON, 3) if k % 2 else C(OAK, 1))
    lay(c, lambda n: n.map(7, 13, ['.dcb.', '.d.b.', '99887', '98k77', '98k76', '87766'], {**K, 'k': INK}), line=('ink', 0))
    return stand(c, 1, 1)


def bench_rider(i):
    """He asked to be woken in ten minutes. That was by the clock."""
    c, yy, xx, cx, y1 = piece(2, 1, 9, 2)
    up = i % 2
    c.rect(1, 15, 36, 17, C(T, 3)); c.rect(1, 15, 36, 15, C(T, 5)); c.rect(1, 17, 36, 17, C(T, 0)); worn(c, 1, 36, 15, 68)
    for x in (3, 32):
        leg(c, x, 18, y1, 2, T, 2)
    lay(c, lambda n: (n.rect(12, 19, 22, y1 - 1, C('hide', 2)), n.rect(12, 19, 22, 21, C('hide', 4)), n.rect(12, 22, 22, 22, C('hide', 1)), n.rect(16, 21, 18, 23, C('gilt', 2)), n.rect(14, 18, 19, 18, C('ivory', 4))))   # his satchel, not quite shut
    lay(c, lambda n: (n.rect(1, 10, 8, 14, C('moss', 1)), n.rect(1, 10, 8, 10, C('moss', 3)), n.rect(4, 10, 4, 14, C('hide', 4))))                                    # his blanket, still rolled
    body = poly(c.h, c.w, [(9, 9 - up), (17, 7 - up), (24, 9), (26, 14), (9, 14)])
    lay(c, lambda n: (n.fill(body, 'madder', 2), n.fill(body & (yy < 10 - up), 'madder', 3), n.fill(body & (yy > 12), 'madder', 1)))
    lay(c, lambda n: (n.rect(22, 10, 29, 14, C('drift', 2)), n.rect(22, 10, 29, 10, C('drift', 4)), n.rect(22, 13, 29, 14, C('drift', 1))))
    lay(c, lambda n: n.map(27, 5, ['......44.', '.....4432', '.....4332', '.....4332', '444444322', '443333322', '333333222', '332222221', '222222211'], {q: C('cocoa', int(q)) for q in '1234'}))   # toes up, mud to the ankle
    c.rect(35, 6, 35, 12, C('soil', 3)); c.map(32, 10, ['.b.', 'bbb', '.bb'], {'b': C('soil', 2)})
    lay(c, lambda n: n.map(15, 8 - up, ['.aabb.', 'aabbba', '.bb...'], {'a': C('skin', 3), 'b': C('skin', 2)}), line=('madder', 0))                                  # hands
    lay(c, lambda n: n.map(2, 3 - up, ['...4433...', '..443332..', '..443332..', '..wwwwwv..', '4443333322', '.11111111.'], {**K, **{q: C('hide', int(q)) for q in '1234'}, 'w': C('madder', 2), 'v': C('madder', 1)}))             # his hat, on his face
    return c


def stove_post(i):
    """Cast iron, from the mine's own foundry, with a river on its door. What is dry on the line has been dry since Tuesday."""
    c, yy, xx, cx, y1 = piece(2, 1, 40)
    c.rect(13, 1, 19, 27, C(IRON, 2)); c.rect(13, 1, 14, 27, C(IRON, 4)); c.rect(18, 1, 19, 27, C(IRON, 1))
    for y in (8, 20):
        c.rect(12, y, 20, y + 1, C(IRON, 3)); c.rect(12, y, 15, y, C(IRON, 5) if False else C(IRON, 4)); c.rect(12, y + 2, 20, y + 2, C(IRON, 0))
    c.rect(1, y1 - 3, 32, y1, C(S, 2)); c.rect(1, y1 - 3, 32, y1 - 3, C(S, 4)); c.rect(1, y1, 32, y1, C(S, 0))
    body = (xx >= 3) & (xx <= 30) & (yy >= 30) & (yy <= y1 - 6)
    c.fill(body, IRON, 2); c.fill(body & (xx < 6), IRON, 3); c.fill(body & (xx > 27), IRON, 1)
    c.rect(1, 27, 32, 29, C(IRON, 3)); c.rect(1, 27, 32, 27, C(IRON, 4)); c.rect(1, 29, 32, 29, C(IRON, 0))
    for x in (4, 27):
        c.rect(x, y1 - 5, x + 2, y1 - 3, C(IRON, 1)); c.rect(x, y1 - 5, x, y1 - 3, C(IRON, 3))
    c.rect(8, 32, 25, y1 - 8, C(IRON, 1)); c.rect(8, 32, 25, 32, C(IRON, 4)); c.rect(8, 32, 8, y1 - 8, C(IRON, 4))
    mouth = (xx >= 10) & (xx <= 23) & (yy >= 34) & (yy <= y1 - 10)
    c.fill(mouth, 'ink', 0)
    q = np.hypot((xx - 16.5) / 8, (yy - y1 + 9) / 9) + (noise(c.h, c.w, 3, 5 + i) - .5) * .4
    for r, ramp, t in ((1.15, 'ember', 1), (.9, 'ember', 2), (.68, 'ember', 4), (.42, 'flame', 1), (.25, 'flame', 2)):
        m = mouth & (q < r); c.fill(m, ramp, t); c.glow = np.where(m, C(ramp, t), c.glow)
    for x in (13, 17, 21):                                                    # its bars
        c.rect(x, 34, x, y1 - 10, C(IRON, 1)); c.glow = np.where((xx == x) & mouth, -1, c.glow) if False else c.glow
    c.rect(25, 37, 26, 39, C('gilt', 3)); c.rect(9, y1 - 7, 24, y1 - 7, C('ember', 2 if i % 2 else 1))
    lay(c, lambda n: n.map(3, 19, KETTLE if isinstance(KETTLE, list) else KETTLE[0], K))
    for x, r, t, n_ in ((23, 'ivory', 3, 8), (28, 'madder', 2, 7)):           # his socks
        lay(c, lambda n: n.map(x, 14, ['aab'] * (n_ - 3) + ['aaab', '.aab'], {'a': C(r, t), 'b': C(r, t - 1)}))
    c.line(20, 12, 32, 14, C('hide', 4))
    return c


def bed_wren(breath):
    """Four crates and a door. She says it's the best bed in the valley; she has only ever compared it with stables."""
    c, yy, xx, cx, y1 = piece(2, 2, 13)
    slats(c, 3, 3, 31, 17, 91, 'hide', 2, (6, 9)); c.rect(2, 2, 32, 4, C('hide', 3)); c.rect(2, 2, 32, 2, C('hide', 5)); c.rect(4, 5, 30, 5, C('hide', 0))
    c.map(14, 6, ['.43..32.', '43....21', '43....21', '43....21', '.43..21.', '..3221..'], {q: C(IRON, int(q)) for q in '1234'})       # it has hung the right way up since the fire
    for x in (2, 31):
        leg(c, x, 1, y1, 2, 'hide', 2)
    pillow(c, 8, 13, 25, 19)
    m = (xx >= 4) & (xx <= 30) & (yy >= 20) & (yy <= y1 - 3)
    c.fill(m, 'moss', 1)                                                      # a horse's blanket, and it still thinks so
    c.fill(m & ((xx - 4) % 9 < 2), 'hide', 4); c.fill(m & ((yy - 22) % 8 < 2), 'hide', 4); c.fill(m & ((xx - 4) % 9 < 2) & ((yy - 22) % 8 < 2), 'ivory', 4); c.fill(m & (((xx - 4) % 9 == 4) | ((yy - 22) % 8 == 5)), 'moss', 2)
    c.rect(4, 20, 30, 21, C('plaster', 4)); c.shade(m & (xx > 28), -1); c.shade(m & (np.abs(xx - 20 + (yy - 25) * .4) < 1) & (yy > 23), -1)
    footboard(c, y1, 32)
    c.map(26, y1 - 12, ['bb', 'bb', 'aa'], {'a': C('hide', 1), 'b': C('moss', 0)})                                            # where Turnip had a taste
    return stand(c, 2, 2)


SADDLE = ['...................33...', '..................3443..', '.................34443..', '...33...........344432..', '..3443.........344332...', '..34443......3444332....', '..2344443333444433322...', '...234444444444333221...',
          '...12333333333333221....', '....1122222222222211....', '...2333333332111........', '..23444333332211........', '..23443333332221........', '..23433333332221........', '..23333333332221........', '...2333333322221........',
          '...2333333222211........', '....22233222211.........', '.....111222111..........']


def rail_saddle(i):
    """Her saddle, soaped every night. A nosebag that has been eaten along with what was in it."""
    c, yy, xx, cx, y1 = piece(2, 1, 19)
    for a, b in ((3, 7), (30, 26)):
        rod(c, [(a, y1), (b, 16)], .9, T, 3)
    c.rect(2, 15, 31, 17, C(T, 3)); c.rect(2, 15, 31, 15, C(T, 5)); c.rect(2, 17, 31, 17, C(T, 1))
    pad = (xx >= 4) & (xx <= 25) & (yy >= 9) & (yy <= 26) & ~((yy > 24) & ((xx < 6) | (xx > 23)))
    lay(c, lambda n: (n.fill(pad, 'moss', 2), n.fill(pad & (xx > 19), 'moss', 1), n.fill(pad & ((yy > 23) | (xx < 6) | (xx > 23)), 'ivory', 3), n.fill(pad & (yy > 23) & (xx > 17), 'ivory', 2)))
    lay(c, lambda n: n.map(5, 2, SADDLE, {q: C('hide', int(q)) for q in '1234'}), line=('cocoa', 0))
    c.rect(13, 13, 14, 22, C('cocoa', 2)); c.rect(13, 13, 13, 22, C('cocoa', 4)); lay(c, lambda n: n.map(11, 22, ['.dd..', 'd..c.', 'd..c.', 'ddddc'], K))
    lay(c, lambda n: (n.rect(27, 6, 32, 13, C('ivory', 3)), n.rect(31, 6, 32, 13, C('ivory', 2)), n.map(27, 6, ['x..x..', 'xx.x..'], {'x': -1}), n.rect(27, 11, 32, 11, C('madder', 2))))
    lantern(c, 26, 18, i)
    return c, [29, 24]


def mailbag(c, x0, y0, ramp, t, n, tied=False):
    """Sailcloth, dyed for its road; open, its neck turned down, or tied."""
    yy, xx = grid_of(c)
    mid, half, y1 = x0 + 6.5, 6.5, c.h - 3
    m = (yy >= y0 + 4) & (yy <= y1) & (np.abs(xx - mid) <= half * np.clip(.7 + (yy - y0 - 4) / (y1 - y0) * .45, 0, 1)) & ~((yy == y1) & (np.abs(xx - mid) > half - 1))
    if tied:
        m |= (yy >= y0) & (yy < y0 + 4) & (np.abs(xx - mid) <= 1.6 + (yy == y0) * 1.5)
    else:
        mouth = ellipse(c.h, c.w, mid, y0 + 4, 5.6, 2.6)
        lay(c, lambda q: (q.fill(mouth, ramp, max(0, t - 1)), [q.rect(int(mid) - 4 + k * 3, y0 - (k * 5 + n) % 3, int(mid) - 2 + k * 3, y0 + 5, C('ivory', 4 - k % 2)) for k in range(3)]))
    lay(c, lambda q: (q.fill(m, ramp, t), q.fill(m & (xx < mid - 3) & (yy > y0 + 5), ramp, t + 1), q.fill(m & (xx > mid + 3), ramp, max(0, t - 1)), q.fill(m & (yy > y1 - 2), ramp, max(0, t - 1)),
                      q.fill(m & (np.abs(xx - mid - 1 - (yy - y0) * .1) < .6) & (yy > y0 + 7) & (yy < y1 - 3), ramp, max(0, t - 1))))
    if tied:
        for y in (y0 + 3, y0 + 5):
            c.rect(int(mid) - 2, y, int(mid) + 2, y, C('madder', 2))
        c.map(int(mid), y0 + 6, ['ab', 'bb'], {'a': C('madder', 3), 'b': C('madder', 1)})
    else:
        rim = ellipse(c.h, c.w, mid, y0 + 5, 6, 2.2) & (yy > y0 + 4)
        c.fill(rim, ramp, t + 1); c.fill(rim & (xx > mid + 2), ramp, t)


def sacks_roads(i):
    """What leaves at dawn. The sea's is damp, the mine's marks the floor, the tower's is tied twice and sealed, and the pass's has a mitten."""
    c, yy, xx, cx, y1 = piece(4, 1, 19)
    for x in (1, 32, 63):
        c.rect(x, 1, x + 1, y1, C(T, 2)); c.rect(x, 1, x, y1, C(T, 4))
    c.rect(1, 6, 64, 7, C(T, 3)); c.rect(1, 6, 64, 6, C(T, 5)); c.rect(1, 8, 64, 8, C(T, 0))
    for s, (ramp, t) in enumerate(ROADS):
        x0 = 2 + s * 16
        lay(c, lambda n: (n.rect(x0 + 2, 2, x0 + 11, 8, C(ramp, t)), n.rect(x0 + 2, 2, x0 + 11, 2, C(ramp, t + 1)), n.rect(x0 + 2, 8, x0 + 11, 8, C(ramp, max(0, t - 1))),
                          n.map(x0 + 4, 4, [['.ww.w', 'wwwww', '.ww.w'], ['.www.', 'w.w.w', '..w..'], ['w.w.w', 'wwwww', '.www.'], ['..w..', '.www.', 'wwwww']][s], {'w': C('slate', 2) if s == 3 else C('soot', 1) if s == 2 else C('ivory', 4)})))
        mailbag(c, x0, 13, ramp, t, s, s == 2)
    lay(c, lambda n: n.map(9, 9, ['c..c', 'cccb', '.cb.', '.cb.', '.cb.'], {'c': C('mist', 4), 'b': C('mist', 2)}))
    for x, y in ((18, y1), (22, y1 - 1), (28, y1), (31, y1 - 1), (20, y1 - 3)):
        c.dot(x, y, INK)
    lay(c, lambda n: n.map(58, 18, ['.33.', '3332', '3333', '3322', 'ssss'], {'3': C('madder', 3), '2': C('madder', 1), 's': C('ivory', 4)}))
    lantern(c, 30, 9, i)
    return c, [33, 15]


def parcels_heap():
    """Paper and string hide nothing about a goose."""
    c, yy, xx, cx, y1 = piece(2, 1, 17)
    rod(c, [(27, 1), (22, y1 - 2)], 1.6, 'hide', 3); lay(c, lambda n: (n.fill(poly(c.h, c.w, [(24, 1), (31, 1), (30, 12), (25, 12)]), 'hide', 4), n.fill(poly(c.h, c.w, [(28, 1), (31, 1), (30, 12), (28, 12)]), 'hide', 2), n.rect(24, 9, 30, 9, C('madder', 2))))   # an oar, as anybody can see
    lay(c, lambda n: (n.rect(17, 19, 31, y1, C('hide', 2)), n.rect(17, 17, 31, 19, C('hide', 4)), n.rect(17, 20, 31, 20, C('hide', 0)), n.rect(24, 17, 25, y1, C('madder', 2)), n.rect(30, 20, 31, y1, C('hide', 1))))
    letter(c, 19, 23, 4, 'woad', 5)
    goose = ellipse(c.h, c.w, 10, y1 - 6, 9, 6.4) | poly(c.h, c.w, [(1, y1 - 12), (6, y1 - 7), (2, y1 - 5)])
    neck = poly(c.h, c.w, [(13, y1 - 9), (17, y1 - 9), (17, 9), (12, 9)]) | ellipse(c.h, c.w, 15, 8, 3.4, 3)
    lay(c, lambda n: (n.fill(goose | neck, 'ivory', 2), n.fill((goose | neck) & (xx + yy < 27), 'ivory', 4), n.fill((goose | neck) & (xx * .5 + yy > 34), 'ivory', 1), n.map(18, 7, ['32', '21', '1.'], {q: C('ivory', int(q)) for q in '123'}),
                      [n.dot(x, y, C('ivory', 1)) for x, y in ((6, y1 - 9), (7, y1 - 8), (8, y1 - 7), (13, 14), (14, 15), (11, y1 - 3), (4, y1 - 4))]))
    for x in range(1, 19):                                                    # string, twice round, and a bow at the neck
        if goose[int(y1 - 6 + (x - 10) * .2), x]:
            c.dot(x, y1 - 6 + (x - 10) * .2, C('madder', 2))
    c.rect(12, 14, 17, 14, C('madder', 2)); c.map(9, 13, ['a.a', '.a.', 'a..'], {'a': C('madder', 3)}); c.line(9, y1 - 12, 9, y1 - 1, C('madder', 2))
    return stand(c, 2, 1)


def window_post(i):
    """A casement for the light; and beside it a flap, for those who come in without knocking."""
    c = Cel(37, 34)
    c.put(rooms.window('plain')[0], 1, 0)
    yy, xx = grid_of(c)
    c.rect(24, 9, 34, 19, C(T, 3)); c.rect(24, 9, 34, 9, C(T, 5)); c.rect(24, 9, 24, 19, C(T, 4)); c.rect(34, 10, 34, 19, C(T, 1))
    hole = (xx >= 26) & (xx <= 32) & (yy >= 11) & (yy <= 18)
    c.fill(hole, 'mist', 3); c.glow = np.where(hole, C('blue', 1), c.glow)
    c.rect(26, 11, 32, 13, C(T, 2)); c.rect(26, 11, 32, 11, C(T, 0)); c.rect(26, 13, 32, 13, C(T, 4)); c.rect(26, 14, 32, 14, C('mist', 1))     # the flap, pushed up
    c.rect(23, 20, 35, 21, C(T, 4)); c.rect(23, 22, 35, 22, C(T, 1))
    lay(c, lambda n: dove(n, 27 - (i == 2), 14, [ROUND, ROUND, UPRIGHT, UPRIGHT][i], 'grey'))
    return c


def table_cards(i):
    """A hand nobody has finished, on a wheel nobody has mended. They play for buttons."""
    c, yy, xx, cx, y1 = piece(2, 1, 14)
    d = 7
    c.rect(cx - 3, d + 12, cx + 2, y1 - 2, C(T, 2)); c.rect(cx - 3, d + 12, cx - 2, y1 - 2, C(T, 4)); c.rect(cx - 7, y1 - 2, cx + 6, y1, C(T, 2)); c.rect(cx - 7, y1 - 2, cx + 6, y1 - 2, C(T, 4))
    under = ellipse(c.h, c.w, cx, d + 10, 15.6, 7); lid = ellipse(c.h, c.w, cx, d + 8, 15.6, 7)
    c.fill(under, T, 1); c.fill(lid, T, 3); c.fill(lid & ~move(lid, 0, 1), T, 5); c.fill(lid & (np.hypot((xx - cx) / 11, (yy - d - 8) / 4.6) < 1), T, 4); c.fill(lid & (np.abs(yy - d - 8 - (xx - cx) * .1) < .5), T, 2)
    for x, y, t in ((5, 7, 'madder'), (8, 8, 'madder'), (11, 9, 'madder'), (23, 9, 'woad'), (26, 8, 'woad')):    # one's laid down, the other's holding
        y += d
        c.rect(x, y, x + 2, y + 3, C('ivory', 4)); c.rect(x + 1, y + 1, x + 1, y + 2, C(t, 2)); c.rect(x, y + 4, x + 2, y + 4, C(T, 1))
    for x, y, r in ((17, 11, 'woad'), (15, 12, 'madder'), (20, 11, 'ivory'), (18, 13, 'gilt')):
        c.dot(x, y + d, C(r, 3)); c.dot(x + 1, y + d, C(r, 1))
    lay(c, lambda n: n.map(21, d - 1, TANKARD if isinstance(TANKARD, list) else TANKARD[0], K))
    f = candle(c, 15, d + 7, 5, i); lay(c, lambda n: n.map(13, d + 7, ['877776', '.6766.'], K), line=('hide', 0))
    return c, f


# ==== both


LOOKS = {'hortense': (hortense_wall, hortense_floor, 'timber'), 'post': (post_wall, post_floor, 'timber')}
SHELLS = {  # look, the room's cells, its fires (px from the inner wall's left end), the cells feet go to
    'hortense': ('hortense', 22, 12, [142], [(8, 4), (13, 3), (15, 6), (4, 5)]),
    'post': ('post', 24, 13, [304], [(11, 5), (4, 4), (18, 4), (5, 8)], 11),
}


def everything():
    rooms.LOOKS.update(LOOKS)
    rooms.SHELLS.update(SHELLS)
    out = {name: rooms.shell(name) for name in SHELLS}
    burning = [stove_hortense(i) for i in range(6)]
    out.update({f.__name__: f() for f in (wall_leads, shelf_fox, window_hortense, bucket_ready, bowls_row, rug_rag, bale_seat, runner_post, map_roads, drawer_undared, parcels_heap)})
    out.update(baskets())
    sorting, saddle, sacks, cots = [table_sorting(i) for i in range(4)], [rail_saddle(i) for i in range(4)], [sacks_roads(i) for i in range(4)], [bed_wren(i) for i in (0, 1)]
    lost, cards = [drawer_nowhere(i) for i in range(4)], [table_cards(i) for i in range(4)]
    warm, tucked = bedclothes(lambda: cots[0], 5, 29, 22, 40, ('plaster', 3))
    beds = [bed_hortense(i) for i in (0, 1)]
    covers, facts = bedclothes(lambda: beds[0], 5, 17, 20, 38, ('plaster', 3))
    out.update({
        'stove_hortense': stand([c for c, _ in burning], 4, 1, flame=[30, 54], candles=[burning[0][1]], smoke=[31, 3], burns='hearth'),
        'bed_hortense': ([c for c, _ in beds], dict(beds[0][1], fps=1.2)), 'covers_hortense': (covers, dict(facts, chin=[12, 20])),
        'wall_sorting': stand([wall_sorting(i) for i in range(4)], 7, 1, fps=1.3), 'table_sorting': stand([c for c, _ in sorting], 5, 1, flame=sorting[0][1], reach=110), 'clock_slow': stand([clock_slow(i) for i in range(4)], 1, 1, fps=2),
        'table_cards': stand([c for c, _ in cards], 2, 1, flame=cards[0][1]), 'drawer_nowhere': stand([c for c, _ in lost], 2, 1, flame=lost[0][1]), 'rail_saddle': stand([c for c, _ in saddle], 2, 1, flame=saddle[0][1]), 'sacks_roads': stand([c for c, _ in sacks], 4, 1, flame=sacks[0][1]),
        'bench_rider': stand([bench_rider(i) for i in (0, 1)], 2, 1, fps=.9), 'stove_post': stand([stove_post(i) for i in range(4)], 2, 1, flame=[16, 40], steam=[6, 17], burns='hearth'), 'window_post': ([window_post(i) for i in range(4)], {'foot': [18, 33], 'hung': True, 'cells': [2, 0], 'panes': [5, 8, 14, 11], 'fps': 1.2}),
        'bed_wren': cots[0], 'covers_wren': (warm, tucked),
        'fox_waiting': stand([fox_waiting(i) for i in range(4)], 1, 1, fps=1.5), 'aviary': stand([aviary(i)[0] for i in range(4)], 2, 1, fps=1.5, flame=[5, 40]), 'dragonet_sorry': stand([dragonet_sorry(i) for i in range(4)], 1, 1, fps=1.2), 'tub_pond': stand([tub_pond(i) for i in range(4)], 3, 1, fps=2),
        'rack_washing': stand([rack_washing(i) for i in range(4)], 3, 1, fps=3), 'post_climb': stand([post_climb(i) for i in range(4)], 1, 1, fps=1.5)})
    return out


if __name__ == '__main__':
    pack('indoors_pets', everything())
