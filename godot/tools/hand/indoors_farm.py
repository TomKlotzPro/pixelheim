"""Inside the farm (assets/data/homes_farm.json): the kitchen everybody ends up in, and the barn; each room's shell and what only that room has.

python -B indoors_farm.py: draws them all again from nothing: indoors_farm.png, _lit.png and .json."""
import farm
import rooms
from furniture import *
from homes import bricks

PALE, STRAW = 'pale', 'thatch'


def windowed(piece_, x, y, w, h, **facts):
    """The same piece, its panes there (in its own pixels, before its outline) and what they throw on the floor."""
    cel, about = piece_
    return cel, dict(about, panes=[x + 2, y + 2, w, h], **facts)


# ---- the farmhouse: honey-coloured lime over brick, tiles of the valley's clay


def farm_wall(c):
    """Lime with ochre stirred in, and under the rail the brick one sees from outside. A row of wheat ears, stencilled by somebody who meant to go right round."""
    rooms.lime(c, 5, 19, 301, 3, .9, 2)
    for was, now in ((('plaster', 3), 3), (('plaster', 4), 4), (('ivory', 2), 2), (('ivory', 1), 2)):
        c.c[c.c == C(*was)] = C(PALE, now)
    for x in range(10, c.w - 8, 16):
        c.map(x, 8, ['.o.o.', 'o.o.o', '.o.o.', '..o..', '..o..'], {'o': C(PALE, 2)})
    yy, xx = rooms.grid_of(c)
    bricks(c, (yy >= 20) & (yy <= 29), 303, 3, 'madder')
    rooms.rail(c, 18); rooms.skirting(c); rooms.plate(c, 31)
    for n, x in enumerate((97, 240)):
        rooms.stud(c, x, 5, 31, 90 + n, 8)


def tomettes(c, worn):
    """Six-sided tiles of the valley's clay, paler along the ways: the farm's third floor, laid on the other two."""
    yy, xx = rooms.grid_of(c)
    wide, high = 13, 10
    best, tile = np.full((c.h, c.w), 99.), np.zeros((c.h, c.w), int)
    for j in range(-1, c.h // high + 2):
        for i in range(-1, c.w // wide + 2):
            dx, dy = np.abs(xx - i * wide - (j % 2) * wide / 2), np.abs(yy - j * high)
            d = np.maximum(dx, dx * .5 + dy * .93)
            m = d < best
            best, tile = np.where(m, d, best), np.where(m, (j + 1) * 64 + i + 1, tile)
    g = rng(305)
    look = g.random(tile.max() + 1)[tile]
    soft = (worn if worn is not None else 0) + (noise(c.h, c.w, 26, 307, 9) - .5) * .8 + (look - .5) * .14   # a tile goes pale whole, or nearly
    c.fill(yy >= 0, 'hide', 3)
    c.fill(look < .22, 'oak', 3); c.fill(look > .95, 'slag', 2)
    c.fill((soft > .72) & (look <= .95), 'hide', 4)
    edge = (tile != move(tile, 1, 0, -1)) | (tile != move(tile, 0, 1, -1))
    c.shade(move(edge, 1, 1) & ~edge & (look > .7) & (look < .8), 1)
    c.fill(edge, 'slag', 2); c.fill(edge & (soft > .72), 'hide', 3)
    c.fill(edge & (noise(c.h, c.w, 9, 309) > .7), 'hide', 2)                  # a joint that has opened
    x0, x1, deep = 7 * 16 - 6, 13 * 16 + 5, 22                                # before the fire: brick laid on edge, where the sparks fall
    s = Cel(x1 - x0 + 1, deep)
    for x in range(0, s.w, 5):
        for y in range(-(x % 2) * 6, deep, 12):
            t = int(g.choice([0, 0, 0, 1, -1]))
            s.rect(x, y, x + 3, y + 10, C('russet', 2) if t < 1 else C('russet', 3)); s.rect(x, y, x, y + 10, C('russet', 3)); s.rect(x + 4, y, x + 4, y + 11, C('russet', 1)); s.rect(x, y + 11, x + 4, y + 11, C('russet', 1))
    s.rect(0, deep - 3, s.w - 1, deep - 1, C('timber', 2)); s.rect(0, deep - 3, s.w - 1, deep - 3, C('timber', 3)); s.rect(0, deep - 1, s.w - 1, deep - 1, C('timber', 0))
    for x in (0, s.w - 3):
        s.rect(x, 0, x + 2, deep - 1, C('timber', 2)); s.rect(x, 0, x, deep - 1, C('timber', 3)); s.rect(x + 2, 0, x + 2, deep - 1, C('timber', 0))
    c.put(s, x0, 0)


COB = ['.gg.', 'gYYg', 'YyYy', 'yYyo', 'Yyyo', '.yo.', '..o.']
COBS = {'g': C('straw', 1), 'Y': C('gilt', 3), 'y': C('gilt', 2), 'o': C('gold', 2)}
ONION = ['.o..', 'ooO.', 'oOOu', '.Ou.']
ONIONS = {'o': C('russet', 4), 'O': C('russet', 3), 'u': C('russet', 2)}
TOWN_LOAF = ['...4454...', '.44545443.', '4454444433', '4343343332', '3333333322', '.22222221.']
CRUSTS = {'1': C('umber', 1), '2': C('umber', 2), '3': C('straw', 2), '4': C('straw', 3), '5': C('straw', 4)}


def cobs(c, x, y, n):
    """Maize plaited by its own leaves, head down."""
    c.rect(x + 1, y - 2, x + 1, y, C('straw', 1))
    for k in range(n):
        lay(c, lambda n_: n_.map(x - (k % 2) * 2, y + k * 4, COB, COBS), line=('madder', 0))


def onions(c, x, y, n):
    c.rect(x + 1, y - 2, x + 1, y, C('straw', 1))
    for k in range(n):
        lay(c, lambda n_: n_.map(x - (k % 2) * 2, y + k * 3, ONION, ONIONS), line=('madder', 0))


def range_farm(frame):
    """Brick, as the house is; an oak across it with a frill somebody irons; the soup on the left, the bread on the right, and what has to dry over both."""
    c, yy, xx = canvas(104, 70)
    foot = 67
    breast = (yy <= 29) & (np.abs(xx - 51.5) < 38 + np.clip(yy - 6, 0, 30) * .42) & (yy >= 5)
    bricks(c, breast, 311, 3, 'madder')
    c.shade(breast & (xx > 51.5 + 30 + np.clip(yy - 6, 0, 30) * .42), -1)
    c.shade(breast & (yy < 9), -1)
    c.rect(10, 1, 93, 5, C(T, 3)); c.rect(10, 1, 93, 1, C(T, 5)); c.rect(10, 2, 93, 2, C(T, 4)); c.rect(10, 5, 93, 5, C(T, 1)); worn(c, 10, 93, 1, 7, 12)
    c.rect(18, 8, 85, 8, C(IRON, 3)); c.rect(18, 9, 85, 9, C(IRON, 1))        # the rail that dries
    for x in (18, 51, 85):
        c.map(x - 1, 6, ['dc', 'dc', 'cb'], K)
    cobs(c, 24, 11, 3); cobs(c, 31, 11, 4); onions(c, 40, 11, 5)
    lay(c, lambda n: bunch(n, 50, 10, 'moss', 3, 12)); lay(c, lambda n: bunch(n, 57, 10, 'khaki', 3, 10))
    onions(c, 64, 11, 4); cobs(c, 71, 11, 4); cobs(c, 78, 11, 3)
    # its two halves under the oak
    jambs = (yy >= 38) & (yy <= foot) & (xx >= 3) & (xx <= 100)
    bricks(c, jambs, 313, 3, 'madder'); c.shade(jambs & (xx > 95), -1); c.shade(jambs & (yy < 42), -1)
    mouth = (xx >= 10) & (xx <= 50) & (yy <= foot - 3) & (yy > 38 + 4 * (np.abs(xx - 30) / 21) ** 4)
    c.fill(grow(mouth) & ~mouth & jambs, 'madder', 0); c.fill(mouth, 'ink', 0)
    q = np.hypot((xx - 30) / 24, (yy - 63) / 24) + (noise(c.h, c.w, 5, 17) - .5) * .2
    for r, t in ((1.0, 0), (.78, 1), (.5, 2)):
        m = mouth & (q < r)
        c.fill(m, 'ember', t); c.glow = np.where(m, C('ember', t), c.glow)
    back = mouth & (q < .95) & ((yy % 5 == 1) | ((xx + yy // 5 * 5) % 10 == 0))
    c.c = np.where(back, shift(c.c, -1), c.c)
    coals(c, 14, 46, foot - 5, foot - 3, frame, 15)
    fire(c, 25, foot - 6, frame, 1.1, HEARTH); fire(c, 38, foot - 6, frame + 3, .85, HEARTH)
    lay(c, lambda n: (rod(n, [(15, foot - 6), (38, foot - 4)], 1.5, OAK, 2), rod(n, [(24, foot - 4), (45, foot - 7)], 1.4, OAK, 1)), line=(OAK, 0))
    for x, y in ((17, foot - 6), (41, foot - 7), (29, foot - 5)):
        c.rect(x, y, x + 2, y, C('ember', 4)); c.glow[y, x:x + 3] = C('ember', 4)
    c.rect(11, 42, 32, 42, C(IRON, 4)); c.rect(11, 43, 32, 43, C(IRON, 1)); c.line(12, 48, 17, 43, C(IRON, 2))                                # the crane, and the soup
    c.line(28, 44, 28, 46, C(IRON, 3)); c.line(28, 46, 24, 49, C(IRON, 3)); c.line(28, 46, 32, 49, C(IRON, 2))
    pot = ellipse(c.h, c.w, 28, 53.4, 6.6, 5) & (yy > 49)
    c.fill(grow(pot), 'ink', 0); c.fill(pot, IRON, 1); c.fill(pot & (xx < 27), IRON, 2); c.fill(pot & (xx < 24) & (yy < 55), IRON, 3)
    lit_ = pot & ~move(pot, 0, -1); c.fill(lit_, 'ember', 3); c.glow = np.where(lit_, C('ember', 3), c.glow)
    c.rect(21, 49, 35, 50, C(IRON, 3)); c.rect(21, 49, 29, 49, C(IRON, 4)); c.rect(23, 48, 33, 48, C('soil', 3)); c.rect(24 + frame % 4 * 2, 48, 26 + frame % 4 * 2, 48, C('straw', 3))
    # the bread oven, its iron door swung wide
    ox, oy = 77, 52
    arch = (np.abs(xx - ox) <= 13) & (yy <= oy + 1) & ((yy > oy - 5) | (np.hypot((xx - ox) / 13.4, (yy - oy + 5) / 8) <= 1)) & (yy > 40)
    ring = grow(grow(arch)) & ~arch & (yy <= oy + 1)
    c.fill(ring, 'russet', 3); c.fill(ring & ((xx + yy) % 5 == 0), 'russet', 1); c.fill(grow(arch) & ~arch & (yy <= oy + 1), 'madder', 0)
    c.fill(arch, 'ember', 1); c.glow = np.where(arch, C('ember', 1), c.glow)
    for r, t in ((.95, 2), (.68, 3), (.42, 4)):
        m = arch & (np.hypot((xx - ox - 3) / 14, (yy - oy) / 10) + (noise(c.h, c.w, 4, 23 + frame % 2) - .5) * .16 < r)
        c.fill(m, 'ember', t); c.glow = np.where(m, C('ember', t), c.glow)
    for x in (ox - 12, ox - 2):
        lay(c, lambda n: n.map(x, oy - 4, TOWN_LOAF, CRUSTS), line=('ember', 0))
    c.rect(ox - 16, oy + 2, ox + 17, oy + 4, C(S, 3)); c.rect(ox - 16, oy + 2, ox + 17, oy + 2, C(S, 4)); c.rect(ox - 16, oy + 4, ox + 17, oy + 4, C(S, 1))
    lay(c, lambda n: (n.rect(ox + 14, 41, ox + 19, oy + 1, C(IRON, 2)), n.rect(ox + 14, 41, ox + 14, oy + 1, C('ember', 3)), n.rect(ox + 19, 41, ox + 19, oy + 1, C(IRON, 1)), n.rect(ox + 15, 41, ox + 19, 41, C(IRON, 4)), n.map(ox + 16, 46, ['98', '87'], K)))
    hole = (np.abs(xx - ox) <= 13) & (yy >= oy + 6) & (yy <= foot - 3)
    c.fill(grow(hole) & jambs, 'madder', 0); c.fill(hole, 'ink', 0)
    for i, (x, y) in enumerate(((65, 61), (71, 61), (77, 61), (83, 61), (68, 57), (74, 57), (80, 57))):
        lay(c, lambda n: n.map(x, y, ['.44.', '4321', '3241', '.11.'], {'1': C(T, 1), '2': C(T, 2), '3': C(T, 3), '4': C(T, 4)}), line=(OAK, 0))
    # the oak, the frill, and what lives on it
    c.rect(1, 29, 102, 36, C(T, 2)); c.rect(1, 29, 102, 29, C(T, 5)); c.rect(1, 30, 102, 30, C(T, 4)); c.rect(1, 31, 102, 31, C(T, 3)); c.rect(1, 35, 102, 35, C(T, 1)); c.rect(1, 36, 102, 36, C(T, 0))
    strokes(c, 3, 32, 100, 34, 27, 24, (9, 24), .3); worn(c, 1, 102, 29, 14, 11); c.rect(1, 30, 1, 35, C(T, 4)); c.rect(102, 30, 102, 36, C(T, 0))
    for i, x in enumerate(range(4, 100, 6)):                                  # linen, a red thread, ironed on Mondays
        c.map(x, 37, ['444443', '444432', 'rrrrRR', '44443.', '.443..'], {'4': C('ivory', 4), '3': C('ivory', 3), '2': C('ivory', 2), 'r': C('madder', 2), 'R': C('madder', 1)})
    f = candle(c, 12, 28, 5, frame); c.map(10, 28, ['.987.7'], K)
    lay(c, lambda n: n.map(18, 23, ['.iih.', 'ihhgg', 'ihhgg', 'hhggf', '.ggf.'], K)); lay(c, lambda n: n.map(25, 22, ['.XWW..', 'XXWWV.', 'XWWWVV', 'XWWWV.', 'WWWVV.', '.WVV..'], K))
    lay(c, lambda n: n.map(85, 21, ['..99..', '.9887.', '998877', '988877', '988877', '.8877.', '.7776.'], K)); lay(c, lambda n: n.map(93, 23, ['.iih.', 'ihhgg', 'ihhgg', 'hhggf', '.ggf.'], K))
    c.rect(1, foot - 2, 102, foot, C(S, 3)); c.rect(1, foot - 2, 102, foot - 2, C(S, 5)); c.rect(1, foot, 102, foot, C(S, 1)); worn(c, 1, 102, foot - 2, 12)
    for x in (22, 54, 81):
        c.rect(x, foot - 1, x, foot, C(S, 1))
    return c, f


def lamb_basket(frame):
    """It was only staying till it was stronger. The basket was the right size, once."""
    c, yy, xx, cx, y1 = piece(2, 1, 13, 2)
    back = ellipse(c.h, c.w, cx, y1 - 9, 15, 4.6)
    c.fill(back, STRAW, 1); c.fill(back & ellipse(c.h, c.w, cx, y1 - 8, 13, 3.6), 'soil', 1)
    beast = farm.sheep(0, 'sleep', frame % 2)
    c.put(beast, cx - 16, y1 - 32)
    wall = (np.abs(xx - cx) < 14.5 - np.clip(yy - y1 + 7, 0, 9) * .35) & (yy >= y1 - 6 + ((xx - cx) / 14) ** 2 * -2) & (yy <= y1)
    c.fill(grow(wall) & (yy <= y1), 'ink', 0)
    weave = ((xx // 3 + yy // 2) % 2 == 0)
    c.fill(wall, STRAW, np.where(weave, 3, 2)); c.shade(wall & (xx > cx + 8), -1); c.shade(wall & (yy == y1), -1)
    rim = wall & ~move(wall, 0, 1); c.fill(rim, STRAW, 4); c.fill(move(rim, 0, 1) & wall, STRAW, 1)
    for x, y, n in ((cx - 9, y1 - 7, 5), (cx - 2, y1 - 6, 4)):               # the wool comes over the edge wherever it can
        c.map(x, y, ['wwwww', 'wwwwv', '.vvv.'], {'w': C('plaster', 5), 'v': C('plaster', 3)})
    c.map(cx + 6, y1 - 9, ['bbbb', '.BB.'], {'b': C('madder', 2), 'B': C('madder', 1)})     # a ribbon, for the visitors
    lay(c, lambda n: n.map(cx + 13, y1 - 7, ['.3.', '.4.', 'iih', 'iih', 'iih', 'iih', 'iig', 'hhg'], {**K, '3': C('hide', 3), '4': C('hide', 4)}))      # and the bottle, still
    return c


def bed_quilt():
    """Pear wood, and a quilt of everybody's old shirts: the lodger's, so the best one."""
    c, y1, x1 = bed_frame(7, 0, 'oak')
    pillow(c, 4, 9, x1 - 2, 14)
    c.rect(3, 15, x1 - 1, 17, C('plaster', 3)); c.rect(3, 17, x1 - 1, 17, C('ivory', 1)); c.rect(3, 15, 10, 15, C('plaster', 4))
    cloths = [('madder', 2), ('ivory', 3), ('water', 2), ('gilt', 2), ('ivory', 2), ('madder', 3), ('straw', 3), ('water', 1), ('ivory', 3), ('moss', 3)]
    g = rng(7)
    for j, y in enumerate(range(18, y1 - 5, 4)):
        for i, x in enumerate(range(3, x1, 4)):
            ramp, t = cloths[(i * 3 + j * 7 + (i * j) % 3) % len(cloths)]
            c.rect(x, y, min(x + 3, x1 - 1), min(y + 3, y1 - 6), C(ramp, t)); c.rect(x, min(y + 3, y1 - 6), min(x + 3, x1 - 1), min(y + 3, y1 - 6), C(ramp, t - 1))
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    quilt = (yy >= 18) & (yy <= y1 - 6) & (xx >= 3) & (xx <= x1 - 1)
    c.shade(quilt & (xx == 3), 1); c.shade(quilt & (xx >= x1 - 2), -1); c.shade(quilt & (yy > y1 - 9), -1); c.shade(quilt & (np.abs(xx - 7 - (yy - 18) * .3) < .8), -1)
    footboard(c, y1, x1, 'oak')
    return stand(c, 1, 2)


def gallery():
    """The hay, up to the beams, and the rail somebody nailed before it. The sun comes in by the hay's own door."""
    c = Cel(98, 34)
    yy, xx = np.mgrid[0:34, 0:98]
    c.rect(1, 1, 96, 15, C(OAK, 0)); c.rect(1, 1, 96, 2, C('ink', 0))
    for x in (10, 34, 88):                                                    # rafters, going up into the dark
        c.line(x, 15, x + 5, 1, C(OAK, 1)); c.line(x + 1, 15, x + 6, 1, C(OAK, 1))
    sky = (xx >= 62) & (xx <= 83) & (yy >= 2) & (yy <= 11)
    c.rect(60, 1, 85, 12, C(T, 3)); c.rect(60, 1, 60, 12, C(T, 4)); c.rect(85, 1, 85, 12, C(T, 1))
    c.fill(sky, 'mist', np.where(yy + xx * .12 < 11.5, 4, 5)); c.fill(sky & (yy > 9 + np.abs(xx - 78) * .16), 'moss', 4)     # and the top of the pear tree
    c.glow = np.where(sky, np.where(yy + xx * .12 < 13, C('blue', 1), C('blue', 0)), c.glow); c.glow[3, 66] = c.glow[4, 79] = C('blue', 4)
    heap = np.where((xx > 60) & (xx < 86), 12.5, 7.5 - 5.2 * np.exp(-((xx - 24) / 17.) ** 2) - 3 * np.exp(-((xx - 54) / 6.) ** 2) - 2 * np.exp(-((xx - 92) / 5.) ** 2))
    st = noise(34, 98, 1.5, 6, 5)
    for off, seed, t in ((0, 5, 2), (3.6, 9, 3), (6.4, 13, 3)):               # three forkfuls deep, the nearest the brightest
        top_ = heap + off + (noise(34, 98, 9, seed, 40) - .5) * 4
        m = (yy >= top_) & (yy <= 15) & (xx >= 1) & (xx <= 96)
        c.fill(m, STRAW, np.where(yy < top_ + 1.3, t + 1 + (off > 0), np.where(st > .64, t + 1, np.where(st < .3, t - 1, t))))
    for x in range(8, 96, 20):                                                # the rail
        c.rect(x, 7, x + 1, 14, C('oak', 4)); c.rect(x + 1, 8, x + 1, 14, C('oak', 2)); c.rect(x + 2, 9, x + 2, 14, C(STRAW, 1))
    c.rect(1, 7, 96, 8, C('oak', 4)); c.rect(1, 8, 96, 8, C('oak', 2)); worn(c, 1, 96, 7, 9, 14)
    for a, b in ((14, 25), (46, 55)):                                         # and the hay leaning on it, over it
        over = (yy >= 6 + ((xx - (a + b) / 2) / (b - a) * 2) ** 2 * 3) & (yy <= 13) & (xx >= a) & (xx <= b)
        c.fill(over, STRAW, np.where(yy < 8, 5, np.where(st > .5, 4, 3)))
    c.rect(1, 15, 96, 20, C(T, 2)); c.rect(1, 15, 96, 15, C(T, 5)); c.rect(1, 16, 96, 16, C(T, 3)); c.rect(1, 20, 96, 20, C(T, 0)); strokes(c, 2, 17, 95, 19, 41, 26, (8, 22), .3); worn(c, 1, 96, 15, 19, 14)
    for x in range(8, 95, 16):                                                # joist ends
        c.rect(x, 21, x + 4, 23, C(T, 1)); c.rect(x, 21, x, 23, C(T, 3)); c.rect(x, 23, x + 4, 23, C(T, 0))
    g = rng(11)
    for x in (4, 17, 21, 24, 37, 49, 52, 70, 73, 90):                         # what comes down
        n = int(g.integers(4, 10))
        for i in range(n):
            c.dot(x + (i > n // 2) * (1 if x % 2 else -1), 13 + i, C(STRAW, 5 if i < 3 else 4 if i < 6 else 3))
    return windowed(hang(c, 6), 62, 2, 22, 10, reach=112)


def ladder_hay():
    """Up to the gallery: seven rungs, the third hollowed; her good shawl on the fifth."""
    c, yy, xx, cx, y1 = piece(1, 1, 30)
    for y in range(6, y1 - 1, 6):
        c.rect(4, y, 13, y, C('oak', 4)); c.rect(4, y + 1, 13, y + 1, C('oak', 1))
    for x, lean in ((3, 1), (13, -1)):
        for y in range(1, y1 + 1):
            a = x + (lean if y < y1 // 2 else 0)
            c.dot(a, y, C('oak', 5 if lean > 0 else 4)); c.dot(a + 1, y, C('oak', 3 if lean > 0 else 2))
    lay(c, lambda n: n.map(6, 18, ['wwwwwx', 'wvwwvx', 'wvwwvx', 'wvwvvx', 'wvwvx.', '.vwvx.', '.fwf..', '.f.f..'], {'w': C('water', 3), 'v': C('water', 2), 'x': C('water', 1), 'f': C('straw', 3)}))
    return stand(c, 1, 1)


def desk_serra():
    """A door on two casks, and from it the fields are run: what each has given, samples tied and named, a purse of seed; and a letter that has stopped at 'gallery'."""
    c, yy, xx, cx, y1 = piece(2, 1, 9)
    for x in (4, 20):
        drum(c, x + 5, 15, y1, 4.4, 1.2, hoops=(17, 23), ramp='oak')
    c.rect(3, 13, 31, 15, C(OAK, 0))
    top(c, 1, 7, 32, 12, 61, 2, 'hide', 4, (9,))
    c.map(3, 7, ['8.', '87'], K)
    lay(c, lambda n: n.map(12, 6, ['.55555555', '5qq5qqq5.', '55555555.', '5qqqq555.', '5555555..'], {'5': C('ivory', 4), 'q': C('ivory', 1)}), line=('hide', 2))
    c.map(20, 1, ['...4', '..44', '.443', '.43.', '43..', '3...', 'k...'], {'4': C('ivory', 4), '3': C('ivory', 2), 'k': INK})                               # a quill off the brown hen
    lay(c, lambda n: n.map(22, 8, ['.vv.', 'wvvu', 'vvuu'], K), line=(OAK, 0))
    lay(c, lambda n: n.map(3, 7, ['WWWWWV', 'ssssss', 'WWWWVV', 'WWWWVV'], {**K, 'W': C('moss', 3), 'V': C('moss', 2)}), line=(OAK, 0))                  # the fields' book
    for k, (x, ramp, t) in enumerate(((26, 'gilt', 3), (29, 'straw', 3))):    # samples, tied
        lay(c, lambda n: (n.rect(x + 1, 5, x + 1, 10, C(ramp, t - 1)), n.map(x, 1 + k, ['a.a', 'aba', 'aba', '.a.', 'rrr'], {'a': C(ramp, t), 'b': C(ramp, t - 1), 'r': C('madder', 2)})), line=(OAK, 0))
    f = candle(c, 9, 6, 4); c.map(7, 7, ['.77.'], K)
    return stand(c, 2, 1, flame=f)


def trunk_letters():
    """The trunk she came with, brass at its corners, and on it all her mother's letters, in the order they were worried."""
    c, yy, xx, cx, y1 = piece(1, 1, 6)
    c.rect(2, 9, 15, y1, C('boot', 2)); c.rect(2, 9, 15, 9, C('boot', 4)); c.rect(2, 10, 2, y1, C('boot', 3)); c.rect(15, 10, 15, y1, C('boot', 0)); c.rect(2, 13, 15, 13, C('boot', 0)); c.rect(2, 14, 15, 14, C('boot', 3)); c.rect(2, y1, 15, y1, C('boot', 0))
    for x in (5, 11):
        c.rect(x, 9, x + 1, y1, C('hide', 3)); c.rect(x + 1, 9, x + 1, y1, C('hide', 1))
    for x, y in ((2, 9), (14, 9), (2, y1 - 1), (14, y1 - 1)):
        c.rect(x, y, x + 1, y + 1, C('gilt', 2)); c.dot(x, y, C('gilt', 3))
    c.map(8, 13, ['98', '87'], K)
    lay(c, lambda n: n.map(4, 3, ['.sssssss', 'qssssssq', 'rrrTrrrr', 'sssTsssq', 'rrrTrrrq', 'TTTTTTTT'], {**K, 'T': C('water', 3)}), line=('boot', 0))
    return stand(c, 1, 1)


def table_farm():
    """Scrubbed since the grandmother: it dips where the bread is cut. Soup, the big loaf, a cheese; and at the near end a place laid for nobody yet."""
    c, yy, xx, cx, y1 = piece(8, 2, 10)
    x0, x1, y0, front = 2, 127, 10, y1 - 13
    # the bench on this side, pushed under
    c.rect(20, y1 - 7, 100, y1 - 5, C('oak', 3)); c.rect(20, y1 - 7, 100, y1 - 7, C('oak', 5)); c.rect(20, y1 - 4, 100, y1 - 4, C('oak', 1)); strokes(c, 21, y1 - 6, 99, y1 - 5, 33, 26, (6, 14), .3)
    for x in (24, 58, 92):
        c.rect(x, y1 - 4, x + 3, y1, C('oak', 2)); c.rect(x, y1 - 4, x, y1, C('oak', 4)); c.rect(x + 3, y1 - 3, x + 3, y1, C('oak', 0))
    for x in (6, 116):
        leg(c, x, front + 2, y1, 7, 'oak', 2); c.rect(x - 2, y1 - 2, x + 8, y1, C('oak', 1)); c.rect(x - 2, y1 - 2, x + 8, y1 - 2, C('oak', 4)); c.rect(x + 1, front + 6, x + 5, front + 6, C('oak', 0))
    top(c, x0, y0, x1, front, 43, 4, PALE, 4, joints=(y0 + 6, y0 + 13))
    c.c = np.where((c.c == C(PALE, 5)) & (yy == front), C(PALE, 5), c.c)
    c.rect(x0 + 8, front + 5, x1 - 8, front + 5, C('oak', 0))
    # flour, dough, and the pin
    flour = ellipse(c.h, c.w, 17, y0 + 9, 12, 5) & (noise(c.h, c.w, 3, 5) > .26)
    c.fill(flour, 'ivory', 4)
    lay(c, lambda n: ball(n, 15, y0 + 7, 6.4, 3.8, 'ivory', (4, 3, 2, 2)), line=(PALE, 1)); c.map(12, y0 + 6, ['q.q.q', '.....'], {'q': C('ivory', 2)})
    lay(c, lambda n: n.map(18, y0 + 13, ['3.444444444.3', '3344444444433', '2.333333333.2'], {q: C('hide', int(q)) for q in '234'}), line=(PALE, 1))
    # the loaf on its board, cut
    lay(c, lambda n: (n.rect(36, y0 + 4, 57, y0 + 12, C('oak', 4)), n.rect(36, y0 + 4, 57, y0 + 4, C('oak', 5)), n.rect(36, y0 + 12, 57, y0 + 12, C('oak', 2))), line=(PALE, 1))
    lay(c, lambda n: n.map(37, y0 + 1, ['....44544....', '..444544543..', '.45444444433.', '4444444443332', '3343333333322', '.33333333222.', '..222222211..'], CRUSTS), line=('oak', 1))
    lay(c, lambda n: n.map(50, y0 + 4, ['.55.', '5443', '5443', '4433', '.33.'], {'5': C('ivory', 4), '4': C('ivory', 3), '3': C('straw', 2)}), line=('oak', 1))
    c.map(40, y0 + 10, ['iiiiiih332', '.hhhhhg22.'], K)
    # the soup, for however many come
    lay(c, lambda n: (ball(n, 68, y0 + 6, 8.4, 5.6, 'russet', (4, 3, 3, 2), within=yy > y0 + 2), n.fill(ellipse(c.h, c.w, 68, y0 + 2.6, 8, 2.6), 'russet', 4), n.fill(ellipse(c.h, c.w, 68, y0 + 2.8, 6.8, 1.8), 'gold', 3), n.map(64, y0 + 2, ['.g...o.', '...o.g.'], {'g': C('moss', 3), 'o': C('gold', 1)}),
                      n.rect(58, y0 + 4, 59, y0 + 6, C('russet', 3)), n.rect(77, y0 + 4, 78, y0 + 6, C('russet', 1)))); c.line(74, y0 + 1, 79, y0 - 5, C(T, 4)); c.line(75, y0 + 1, 80, y0 - 5, C(T, 2))
    # bowls round it, spoons; a jug of milk; the cheese
    for x, y in ((56, y0 + 14), (80, y0 + 14)):
        lay(c, lambda n: n.map(x, y - 2, ['.xYYYYx.', 'xYyyyyYx', 'wxxxxxxw', '.vwwwwv.', '..vvvv..'], {'Y': C('ivory', 4), 'y': C('ivory', 2), 'x': C('ivory', 3), 'w': C('woad', 3), 'v': C('woad', 2)}), line=(PALE, 1)); c.map(x + 10, y - 2, ['.4', '44', '3.', '3.', '2.'], {q: C(T, int(q)) for q in '234'})
    lay(c, lambda n: n.map(85, y0 - 2, ['.444..', '44443.', '.443.4', '44433.4', '444433.4', '4444334.', '444333.', '.3333..'], {'4': C('ivory', 4), '3': C('ivory', 2)}), line=(PALE, 1))
    c.map(86, y0 + 3, ['bbbbb'], {'b': C('woad', 2)})
    lay(c, lambda n: n.map(94, y0 + 5, ['..4444443..', '.444444433.', '4444443r...', '333333rr...', '222222rrr..', '.22222222..'], {'4': C('straw', 4), '3': C('straw', 3), '2': C('wine', 2), 'r': C('straw', 2)}), line=(PALE, 1))
    # the place laid for whoever knocks: a bowl turned down so the dust won't, a folded cloth, a sprig
    lay(c, lambda n: n.map(110, y0 + 5, ['...ww...', '..vvvv..', '.wxxxxw.', 'wYYxxxxw', 'xxxxxxxx'], {'Y': C('ivory', 4), 'x': C('ivory', 3), 'w': C('woad', 3), 'v': C('woad', 2)}), line=(PALE, 1))
    lay(c, lambda n: n.map(120, y0 + 5, ['5544', '5rr4', '5544', '5443'], {'5': C('ivory', 4), '4': C('ivory', 3), '3': C('ivory', 2), 'r': C('madder', 2)}), line=(PALE, 1)); c.map(107, y0 + 5, ['.4', '44', '3.', '3.', '2.'], {q: C(T, int(q)) for q in '234'})
    lay(c, lambda n: n.map(119, y0 - 4, ['.y.y.', 'yYyYy', '.gyg.', '.vgv.', 'wvvvu', '.wvv.'], {'y': C('gilt', 3), 'Y': C('madder', 3), 'g': C('moss', 3), 'w': C('woad', 3), 'v': C('woad', 2), 'u': C('woad', 1)}), line=(PALE, 1))
    f = candle(c, 33, y0 + 2, 5); g = candle(c, 104, y0 + 2, 6, 2)
    for x in (33, 104):
        c.map(x - 2, y0 + 2, ['.8..7.', '877777'], K)
    return stand(c, 8, 2, flame=f, flame2=g, steam=[68, y0 - 2])


def beam_farm():
    """A ham, the garlic, a better ham; the hook at the end is where the third one was till Sunday."""
    from furniture_kitchen import _ham
    c = Cel(34, 34)
    c.rect(3, 2, 30, 7, C(T, 2)); c.rect(3, 2, 30, 2, C(T, 5)); c.rect(3, 3, 30, 3, C(T, 3)); c.rect(3, 7, 30, 7, C(T, 0)); strokes(c, 4, 4, 29, 6, 71, 18, (7, 16), .3)
    for x in (8, 16, 24, 29):
        c.map(x - 1, 7, ['.d', '.c', 'c.'], K)
    _ham(c, 8, 9, .8); _ham(c, 24, 9, .95)
    for k, (dx, dy) in enumerate(((0, 0), (-2, 3), (1, 4), (-1, 7), (1, 9))):
        lay(c, lambda n: n.map(15 + dx, 10 + dy, ['.53.', '5443', '4432', '.32.'], {q: C('ivory', int(q)) for q in '2345'}), line=(OAK, 1))
    return hang(c, 2)


def dresser_farm():
    """The blue plates, for feast days, and the brown hen, who has taken the big bowl and will not discuss it."""
    c, yy, xx, cx, y1 = piece(3, 1, 30)
    c.rect(3, 4, 46, 26, C('oak', 1)); c.rect(4, 5, 45, 26, C('oak', 0))
    c.rect(1, 1, 48, 4, C('oak', 3)); c.rect(1, 1, 48, 1, C('oak', 5)); c.rect(1, 4, 48, 4, C('oak', 1))
    for x in (2, 46):
        c.rect(x, 4, x + 1, y1 - 14, C('oak', 3)); c.rect(x, 4, x, y1 - 14, C('oak', 4))
    for y in (14, 25):
        c.rect(3, y, 46, y + 1, C('oak', 3)); c.rect(3, y, 46, y, C('oak', 4)); c.rect(3, y + 2, 46, y + 2, C(OAK, 0))
    plate_ = {'i': C('ivory', 4), 'h': C('ivory', 3), 'b': C('woad', 3), 'B': C('woad', 2)}
    for i, x in enumerate((6, 15, 24, 33)):
        lay(c, lambda n: n.map(x, 6, ['..iiih..', '.ibbbbh.', 'ibi  ibh', 'ib BB bh', 'ib BB bh', 'ibi  ibh', '.ibbbbh.', '..ihhh..'] if i % 2 == 0 else ['..iiih..', '.ibbbbh.', 'ib    bh', 'ib b  bh', 'ib  b bh', 'ib    bh', '.ibbbbh.', '..ihhh..'], {**plate_, ' ': C('ivory', 4)}), line=('oak', 0))
    lay(c, lambda n: n.map(41, 8, ['.ii.', 'ihh.', 'ihhb', 'ihhb', 'hhg.'], K | {'b': C('ivory', 2)}), line=('oak', 0))
    for i, x in enumerate((6, 12, 18)):                                       # cups on their hooks
        c.dot(x + 1, 16, C(IRON, 3)); lay(c, lambda n: n.map(x, 17, ['iih.', 'bbbh', 'ihhh', '.hh.'], plate_), line=('oak', 0))
    jar(c, 6, 24, 'wine', 3, 5, 3); jar(c, 13, 24, 'gold', 3, 5, 3); jar(c, 20, 24, 'moss', 3, 5, 3)
    bowl = ellipse(c.h, c.w, 35, 21, 8, 4.4) & (yy > 19)
    hen_ = farm.hen('hen_brown')(0, 'sleep', 0)
    c.put(hen_, 35 - 16, 24 - 27)
    c.fill(grow(bowl) & (yy > 19) & (yy < 25), 'ink', 0); c.fill(bowl & (yy < 25), 'ivory', 3); c.fill(bowl & (xx > 38) & (yy < 25), 'ivory', 2); c.fill(bowl & (yy == 20), 'ivory', 4); c.fill(bowl & (yy == 22), 'woad', 3)
    top(c, 1, 26, 48, 29, 51, 2, 'oak', 4)
    c.rect(2, 32, 47, y1, C('oak', 2)); c.rect(2, 32, 47, 32, C('oak', 0))
    for x in (2, 17, 32):
        w = 14 if x < 32 else 15
        panel(c, x + 2, 34, x + w - 1, 38, 'oak', 3); c.map(x + 7, 35, ['98', '87'], K)
        panel(c, x + 2, 41, x + w - 1, y1 - 2, 'oak', 2)
    c.rect(2, 32, 2, y1, C('oak', 4)); c.rect(47, 32, 47, y1, C('oak', 0)); c.rect(2, y1, 47, y1, C('oak', 0))
    lay(c, lambda n: n.map(22, 37, ['.s..', 's.s.', '.s.s', '..s.'], K), line=('oak', 0))
    return stand(c, 3, 1)


def window_farm():
    """Four panes and a sill deep enough for a pie, which is what it is for. Red and white cotton, half drawn."""
    c = Cel(34, 34)
    yy, xx = np.mgrid[0:34, 0:34]
    c.rect(4, 3, 29, 19, C(T, 3)); c.rect(4, 3, 29, 3, C(T, 5)); c.rect(4, 4, 4, 19, C(T, 4)); c.rect(29, 4, 29, 19, C(T, 1)); c.rect(5, 5, 28, 18, C(OAK, 0))
    glass = (xx >= 6) & (xx <= 27) & (yy >= 6) & (yy <= 17)
    c.fill(glass, 'mist', np.where(xx + yy * 1.4 < 20, 5, np.where(xx + yy * 1.4 < 34, 4, 3))); c.glow = np.where(glass, np.where(xx + yy < 22, C('blue', 1), C('blue', 0)), c.glow)
    for x, y in ((12, 8), (22, 10), (19, 7)):
        c.glow[y, x] = C('blue', 4)
    c.rect(16, 6, 17, 18, C(T, 3)); c.rect(16, 6, 16, 18, C(T, 4)); c.rect(17, 6, 17, 18, C(T, 1)); c.rect(6, 12, 27, 12, C(T, 2)); c.rect(6, 11, 27, 11, C(T, 4))
    check = lambda x, y: C('madder', 2) if x % 4 < 2 and y % 4 < 2 else C('madder', 4) if x % 4 < 2 or y % 4 < 2 else C('ivory', 4)
    c.rect(3, 1, 30, 2, C(IRON, 3)); c.rect(3, 2, 30, 2, C(IRON, 1))
    for side in (0, 1):                                                       # drawn back, each by its cord
        for y in range(2, 19):
            n = 8 - abs(y - 2) // 2 if y < 11 else 4 + (y - 11) // 3
            for i in range(n):
                x = i + 3 if side == 0 else 30 - i
                c.dot(x, y, check(x + (0 if side else 1), y))
                if i in (3, 6):
                    c.shade((xx == x) & (yy == y), -1)
            c.dot(n + 3 if side == 0 else 30 - n, y, C('madder', 1) if y > 3 else C('madder', 2))
        c.rect(3 if side == 0 else 27, 11, 6 if side == 0 else 30, 11, C('madder', 1))
    c.rect(3, 19, 30, 21, C(T, 4)); c.rect(3, 19, 30, 19, C(T, 5)); c.rect(3, 21, 30, 21, C(T, 1)); c.rect(5, 22, 28, 22, C(T, 0))
    lay(c, lambda n: n.map(10, 13, ['....s..s.....', '...4444443...', '..44344r443..', '.4444r444433.', '4343434343432', '.iiihhhhhhgg.', '..ihhhhhhg...'], {**K, '4': C('straw', 3), '3': C('straw', 2), '2': C('umber', 2), 'r': C('wine', 2), 's': C('ivory', 4)}), line=(OAK, 0))
    return windowed(hang(c, 2), 6, 6, 22, 12, reach=88)


def rug_rag():
    """Plaited from what was too worn to patch: it has been everybody's trousers."""
    c = Cel(94, 34)
    yy, xx = np.mgrid[0:34, 0:94]
    q = np.hypot((xx - 46.5) / 45.4, (yy - 16) / 14.9)
    bands = [('oak', 2), ('madder', 1), ('hide', 3), ('madder', 2), ('hide', 4), ('water', 1), ('hide', 4), ('madder', 2), ('hide', 3), ('straw', 2)]
    n = len(bands)
    m, turn = q <= 1, np.clip(np.floor((1 - q) * n), 0, n - 1).astype(int)
    for k, (ramp, t) in enumerate(bands):
        c.fill(m & (turn == k), ramp, t)
    along = np.arctan2((yy - 16) * 3.05, xx - 46.5) * (n - turn) * 3.2 + turn * 1.7
    c.shade(m & (np.floor(along) % 5 == 0) & (turn < n - 2), -1)              # the plait
    c.shade(m & (q > .92) & (yy > 16), -1)
    return stand(c, 6, 2, flat=True)


def boots_row():
    """By size: his, hers, a town pair with a heel; and four very small ones, in felt."""
    c, yy, xx, cx, y1 = piece(2, 1, 0)
    c.rect(1, y1 - 2, 32, y1, C('oak', 3)); c.rect(1, y1 - 2, 32, y1 - 2, C('oak', 4)); c.rect(1, y1, 32, y1, C('oak', 1))
    big_ = ['.445.', '.332.', '.332.', '.332.', '.332.', '.3322', '433322', '111111']
    for x, ramp, t, rows in ((2, 'tan', 2, big_), (9, 'tan', 2, big_), (16, 'russet', 3, ['.445', '.332', '.332', '43322', '11111']), (22, 'russet', 3, ['.445', '.332', '.332', '43322', '11111'])):
        lay(c, lambda n: n.map(x - 1, y1 - 2 - len(rows), rows, {'1': C(ramp, 0), '2': C(ramp, t - 1), '3': C(ramp, t), '4': C(ramp, t + 1), '5': C(ramp, t + 1)}))
    for x in (27, 30):
        lay(c, lambda n: n.map(x, y1 - 5, ['.4', '44', '33'], {'3': C('khaki', 3), '4': C('khaki', 5)}))
    return stand(c, 2, 1)


def harvest():
    """What the fields sent up this week: pumpkins, a basket of apples, a sack that is mostly potatoes."""
    c, yy, xx, cx, y1 = piece(3, 1, 10)
    for x, y, r, t in ((10, y1 - 7, 8.5, 3), (22, y1 - 5, 6, 4)):
        def gourd(n):
            ball(n, x, y, r, r * .78, 'gold', (3, 2, 2, 1))
            for k in (-.55, 0, .5):
                n.shade(ellipse(n.h, n.w, x, y, r * .97, r * .74) & (np.abs(xx - x - k * r * np.sqrt(np.clip(1 - ((yy - y) / (r * .78)) ** 2, 0, 1))) < .6), -1)
            n.map(round(x) - 1, round(y - r * .78) - 2, ['.gg', 'gg.', 'gG.'], {'g': C('moss', 3), 'G': C('moss', 2)})
        lay(c, gourd)
    lay(c, lambda n: bag(n, 32, y1 - 15, 46, y1, 3)); c.map(34, y1 - 17, ['..554..554.', '.55445544.4', '4544445443.'], {'5': C('boulder', 4), '4': C('boulder', 3), '3': C('boulder', 2)})
    basket = (np.abs(xx - 28) < 6.5 - (yy - y1 + 7) * .16) & (yy >= y1 - 6) & (yy <= y1)
    lay(c, lambda n: (n.fill(basket, STRAW, np.where((xx // 2 + yy // 2) % 2 == 0, 3, 2)), n.fill(basket & (yy == y1 - 6), STRAW, 4), n.map(22, y1 - 10, ['..aa.aA.aa..', '.aAAaAAaAAa.', 'aAAaAAAaAAAa'], {'a': C('madder', 3), 'A': C('madder', 2)})))
    return stand(c, 3, 1)


def settle_farm():
    """Ash and rush, high-backed against the draught, a fleece over it. He sits down at eight to take his boots off."""
    c, yy, xx, cx, y1 = piece(1, 1, 16, 1)
    for x in (4, 7, 10, 13):
        c.rect(x, 5, x + 1, 22, C(T, 3)); c.rect(x + 1, 5, x + 1, 22, C(T, 1))
    fleece = (xx >= 5) & (xx <= 13) & (yy >= 3) & (yy <= 21 - (np.abs(xx - 9) > 3))
    puff = noise(c.h, c.w, 3, 7)
    c.fill(fleece, 'ivory', np.where(puff > .5, 4, 3)); c.fill(fleece & (xx > 11), 'ivory', 2); c.fill(fleece & (yy > 19), 'ivory', 2)
    c.rect(2, 2, 16, 4, C(T, 3)); c.rect(2, 2, 16, 2, C(T, 5)); c.rect(2, 4, 16, 4, C(T, 1)); c.fill((xx >= 6) & (xx <= 12) & (yy >= 1) & (yy <= 4), 'ivory', np.where(yy < 3, 4, 3))
    rush(c, 4, 22, 14, 25)
    for x in (2, 15):                                                         # its arms
        c.rect(x, 3, x + 1, y1, C(T, 3)); c.rect(x + 1, 4, x + 1, y1, C(T, 1)); c.rect(x - 1, 16, x + 2, 17, C(T, 4)); c.rect(x - 1, 18, x + 2, 18, C(T, 1))
    c.rect(4, 26, 14, 27, C(T, 2)); c.rect(4, 26, 14, 26, C(T, 4)); c.rect(4, 30, 14, 30, C(T, 1))
    return stand(c, 1, 1)


def spinning_wheel():
    """What the lamb pays in rent: a basket of it, and most of a blue sock."""
    c, yy, xx, cx, y1 = piece(2, 1, 14)
    r = np.hypot(xx - 21, yy - 14)
    c.fill((r < 10.4) & (r > 8.2), T, 3); c.fill((r < 10.4) & (r > 9.4) & (xx + yy > 38), T, 1); c.fill((r < 10.4) & (r > 9.4) & (xx + yy < 33), T, 5); c.fill((r <= 8.3) & (r > 7.6), T, 1)
    for k in range(8):
        a = k * np.pi / 4 + .2
        c.line(21 + 2 * np.cos(a), 14 + 2 * np.sin(a), 21 + 8 * np.cos(a), 14 + 8 * np.sin(a), C(T, 4 if k % 2 else 3))
    ball(c, 21, 14, 2.2, 2.2, T, (5, 4, 3, 2))
    c.line(6, 21, 28, 25, C(T, 4)); c.line(6, 22, 28, 26, C(T, 3)); c.line(6, 23, 28, 27, C(T, 1))
    c.line(17, 24, 21, 15, C(T, 4)); c.line(18, 24, 22, 15, C(T, 2)); c.line(8, 23, 5, y1, C(T, 3)); c.line(9, 23, 6, y1, C(T, 1)); c.line(25, 26, 28, y1, C(T, 3)); c.line(26, 26, 29, y1, C(T, 1))
    c.rect(7, 9, 7, 21, C(T, 4)); c.rect(8, 10, 8, 21, C(T, 2)); c.line(8, 14, 13, 8, C('ivory', 3)); lay(c, lambda n: ball(n, 7.5, 7.5, 3.4, 4.2, 'ivory', (5, 4, 3, 2)))
    wool_ = (np.abs(xx - 15) < 6.4) & (yy >= y1 - 6) & (yy <= y1)
    lay(c, lambda n: (ball(n, 12.5, y1 - 7, 3.6, 3, 'ivory', (5, 4, 4, 3)), ball(n, 17.5, y1 - 7.5, 3.8, 3.2, 'ivory', (5, 4, 4, 3)), n.fill(wool_, STRAW, np.where((xx // 2 + yy // 2) % 2 == 0, 3, 2)), n.fill(wool_ & (yy == y1 - 6), STRAW, 4),
                      n.map(18, y1 - 6, ['BBb.', 'BBb.', 'BBb.', 'BBbb', '.BBb'], {'B': C('woad', 2), 'b': C('woad', 1)})))
    return stand(c, 2, 1)


def dairy():
    """The churn, the pails scalded and turned over, a pan set for the cream; and a saucer put down where somebody can find it."""
    c, yy, xx, cx, y1 = piece(1, 2, 8, 0)
    c.rect(2, 13, 15, 29, C(S, 3)); c.rect(2, 13, 15, 13, C(S, 4)); c.rect(2, 13, 2, 29, C(S, 4)); c.rect(2, 29, 15, 30, C(S, 4)); c.rect(2, 31, 15, y1, C(S, 2)); c.rect(9, 31, 9, y1, C(S, 1)); c.rect(2, 36, 15, 36, C(S, 1)); c.rect(2, y1, 15, y1, C(S, 0))
    lay(c, lambda n: (n.fill(ellipse(n.h, n.w, 8.5, 19, 5.8, 3.2), 'russet', 3), n.fill(ellipse(n.h, n.w, 8.5, 18.4, 4.8, 2.3), 'ivory', 4), n.rect(5, 18, 9, 18, C('ivory', 3))), line=(S, 1))
    lay(c, lambda n: drum(n, 8.5, 21, 29, 3.6, .3, hoops=(22, 27), ramp='oak', lift=1), line=(S, 0))
    lay(c, lambda n: (drum(n, 8.5, 5, 14, 3.4, .2, hoops=(7, 12), ramp='oak'), n.rect(8, 1, 8, 5, C(T, 4)), n.rect(5, 4, 12, 5, C('oak', 4))), line=(OAK, 0))
    return stand(c, 1, 2)


def sheaves():
    """The first sheaf cut goes in the corner till the next one is: this year's leans on last year's."""
    c, yy, xx, cx, y1 = piece(2, 2, 6)
    def sheaf(n, x, foot, h, lean, seed, t):
        g = rng(seed)
        waist = foot - h * .46
        for i in range(34):                                                   # stalks fan out above and below the band
            u = (i / 33 - .5) * 2
            tone = max(1, min(5, t + int(g.choice([0, 0, 1, -1])) - (u > .5)))
            n.line(x + u * 5.6, foot, x + lean * .4 + u * 2.6, waist, C(STRAW, max(1, tone - 1)))
            n.line(x + lean * .4 + u * 2.6, waist, x + lean + u * 7.4, foot - h * .8 + abs(u) * 3, C(STRAW, tone))
        for i in range(26):                                                   # and the ears, heavy, outward
            u = (i / 25 - .5) * 2
            ex, ey = x + lean + u * 8 + g.uniform(-1, 1), foot - h * (.98 - .16 * abs(u)) + g.uniform(-1.5, 3)
            n.line(ex, ey, ex - u * .8, ey + 3, C('gilt', 3 if g.random() > .4 else 2)); n.dot(ex, ey - 1, C('straw', 4)); n.dot(ex - u * .8 - .6, ey + 4, C(STRAW, 2))
        n.rect(round(x + lean * .4 - 3), round(waist) - 1, round(x + lean * .4 + 3), round(waist) + 1, C('madder', 2)); n.rect(round(x + lean * .4 - 3), round(waist) - 1, round(x + lean * .4), round(waist) - 1, C('madder', 3))
    lay(c, lambda n: sheaf(n, 10, y1 - 12, 24, 1, 3, 2), line=(OAK, 0))
    lay(c, lambda n: sheaf(n, 23, y1 - 9, 26, -1, 5, 3), line=(OAK, 0))
    lay(c, lambda n: sheaf(n, 11, y1, 25, 1, 9, 4), line=(OAK, 0))
    lay(c, lambda n: n.map(21, y1 - 5, ['.333333.', '34444443', '3iiiiii3', '12222221', '.111111.'], {'1': C(STRAW, 1), '2': C(STRAW, 2), '3': C(STRAW, 3), '4': C(STRAW, 4), 'i': C('gilt', 3)}), line=(OAK, 0))     # what was threshed by hand, for luck
    return stand(c, 2, 2)


def hen_visit(frame):
    """Not allowed in. Eleven years old, and on her fourth broom."""
    c, yy, xx, cx, y1 = piece(1, 1, 4)
    c.put(farm.hen('hen_white')(0, 'idle', frame % 2), cx - 16, y1 - 28)
    return c


FARMHOUSE = 'farmhouse'
LOOKS = {
    FARMHOUSE: (farm_wall, tomettes, 'timber'),
}
SHELLS = {  # look, the room's cells, its fires (px from the inner wall's left end), the cells feet go to
    FARMHOUSE: (FARMHOUSE, 24, 13, [142, 190], [(8, 4), (5, 4), (12, 4), (18, 5), (9, 8)]),
}


def everything():
    rooms.LOOKS.update(LOOKS)
    rooms.SHELLS.update(SHELLS)
    out = {name: rooms.shell(name) for name in SHELLS}
    burning = [range_farm(i) for i in range(6)]
    out['range_farm'] = stand([c for c, _ in burning], 6, 1, burns='hearth', flame=[43, 60], candles=[burning[0][1]], smoke=[51, 4], steam=[28, 44])
    out['hen_visit'] = stand([hen_visit(i) for i in (0, 0, 0, 1, 0, 1, 1, 0)], 1, 1, fps=2)
    out['lamb_basket'] = stand([lamb_basket(i) for i in range(2)], 2, 1, fps=1.5)
    out.update({f.__name__: f() for f in (bed_quilt, gallery, ladder_hay, desk_serra, trunk_letters, table_farm, beam_farm, dresser_farm, window_farm, rug_rag, boots_row, harvest, settle_farm, spinning_wheel, dairy, sheaves)})
    out['covers_quilt'] = bedclothes(bed_quilt, 5, 16, 18, 33, ('plaster', 3))
    return out


if __name__ == '__main__':
    pack('indoors_farm', everything())
