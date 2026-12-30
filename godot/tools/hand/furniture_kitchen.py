"""What stands in the castle's kitchen: a hearth for an ox, the coppers over it in order of size, the long scrubbed table, the sink, the hams, the larder.

Drawn with the rest of the furniture (furniture.py). `hearth_kitchen_0..2`: a pan for one egg, then the pot, then the roast and the bread oven open."""
from things_shapes import *
from masonry import ashlar

S, IRON, OAK, PALE = 'stone', 'blackiron', 'cocoa', 'hide'
COPPER = {q: C('copper', int(q)) for q in '12345'}
LOAF = ['..4443..', '.443443.', '43344332', '33433322', '.222222.']


def copper(c, x, y, r):
    """One pan by its handle from the rail at `y`: the light sits upper left on it, the fire comes up from under."""
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    drop = int(3 + r * .55)
    c.rect(x, y + 1, x, y + drop, C('copper', 1)); c.dot(x, y + 1, C('copper', 4)); c.rect(x, y + 2, x, y + drop - 1, C('copper', 3))
    cy = y + drop + r
    disc = np.hypot(xx - x, yy - cy) <= r + .2
    c.fill(grow(disc), 'copper', 0); c.fill(disc, 'copper', 2)
    c.fill(disc & (np.hypot(xx - x + r * .3, yy - cy + r * .35) < r * .72), 'copper', 3); c.fill(disc & (np.hypot(xx - x + r * .42, yy - cy + r * .48) < r * .3), 'copper', 5)
    c.fill(disc & ~move(disc, 0, -1) & (xx > x - r * .5), 'copper', 4)


def hearth_kitchen(step, frame):
    """You could roast an ox in it. So far, an egg."""
    from furniture import fire, coals, worn, HEARTH, POT, KETTLE, K
    c, yy, xx = canvas(132, 70)
    foot, cx = 67, 65.5
    ashlar(c, 5, 3, 126, 30, 151, 3, 7, 17)                                   # the hood, narrower as it goes up
    lean = np.abs(xx - cx) > 60 - (30 - yy) * .32
    c.c[lean & (yy < 31)] = -1; c.shade((xx > 112) & (yy < 31), -1)
    c.shade((np.abs(xx - 60 + (noise(70, 132, 6, 9) - .5) * 22) < (yy - 8) * 1.5) & (yy < 31) & (yy > 10) & (yy % 9 > 0), -1)
    c.rect(8, 1, 123, 4, C(S, 3)); c.rect(8, 1, 123, 1, C(S, 5)); c.rect(8, 4, 123, 4, C(S, 1))
    c.rect(16, 7, 115, 7, C(IRON, 3)); c.rect(16, 8, 115, 8, C(IRON, 1))      # the rail, and what hangs on it: eight, less one
    x = 19.0
    for k in range(8):
        r = 2.3 + k * .62
        x += r
        if k == 5:
            clean = (np.hypot(xx - round(x), yy - (7 + int(3 + r * .55) + r)) <= r + .2) | ((xx == round(x)) & (yy > 10) & (yy < 16))
            c.fill(clean & (yy < 30), S, 4); c.fill(clean & ~move(clean, -1, -1) & (yy < 30), S, 5); c.map(round(x) - 1, 8, ['.d.', '.c.', 'c..'], key(blackiron='abcde'))   # the smoke has drawn round it
        else:
            copper(c, round(x), 7, r)
        x += r + 2.6
    ashlar(c, 4, 37, 21, foot, 157, 3, 8, 13); ashlar(c, 102, 37, 127, foot, 163, 3, 8, 15); c.shade((xx > 122) & (yy > 36), -1)   # its feet, the broad one with the oven in it
    mouth = (xx >= 23) & (xx <= 100) & (yy > 37) & (yy <= foot - 3) & (yy > 37 + 5 * (np.abs(xx - 61.5) / 39) ** 4)
    c.fill(grow(grow(mouth)) & ~mouth & (yy > 36), S, 4); c.fill(grow(mouth) & ~mouth & (yy > 36), S, 1)
    c.fill(mouth, 'ink', 0)
    big = step > 0
    q = np.hypot((xx - 61.5) / (42 if big else 31), (yy - 65) / (25 if big else 18)) + (noise(c.h, c.w, 5, 17) - .5) * .2
    for r, t in ((1.0, 0), (.78, 1), (.5, 2)):
        m = mouth & (q < r)
        c.fill(m, 'ember', t); c.glow = np.where(m, C('ember', t), c.glow)
    brick = mouth & (q < .95) & ((yy % 5 == 1) | ((xx + yy // 5 * 5) % 10 == 0))
    c.c = np.where(brick, shift(c.c, -1), c.c)
    a, b = (30, 93) if big else (46, 76)
    coals(c, a, b, foot - 5, foot - 3, frame, 15)
    for x, k, s in (((44, 2, 1.0), (62, 0, 1.45), (79, 4, 1.15)) if big else ((61, 0, 1.05), (54, 3, .7))):
        fire(c, x, foot - 6, frame + k, s, HEARTH)
    if big:
        lay(c, lambda n: (rod(n, [(35, foot - 6), (68, foot - 4)], 1.8, OAK, 2), rod(n, [(54, foot - 4), (89, foot - 7)], 1.8, OAK, 1), rod(n, [(42, foot - 9), (78, foot - 10)], 1.4, OAK, 1)), line=(OAK, 0))
        for x, y in ((37, foot - 6), (86, foot - 6), (56, foot - 5), (66, foot - 10)):
            c.rect(x, y, x + 2, y, C('ember', 4))
    else:
        lay(c, lambda n: (rod(n, [(50, foot - 5), (72, foot - 4)], 1.5, OAK, 2), rod(n, [(55, foot - 7), (70, foot - 8)], 1.2, OAK, 1)), line=(OAK, 0))
        # one pan, one egg
        for x in (82, 92):
            c.rect(x, foot - 7, x, foot - 3, C(IRON, 3))
        lay(c, lambda n: n.map(79, foot - 10, ['..555.........', '.555g555......', 'd5555555dccccc', '.cbbbbbbb.....', '..aaaaaa......'], {**key(blackiron='abcde'), '5': C('ivory', 5), 'g': C('gilt', 3)}))
    for x in (26, 96):                                                        # the irons, and the spit across them
        c.rect(x, foot - 22, x + 1, foot - 3, C(IRON, 2)); c.rect(x, foot - 22, x, foot - 3, C(IRON, 4)); c.map(x - 1, foot - 25, ['c..b', 'dccb'], key(blackiron='abcde')); c.rect(x - 1, foot - 3, x + 2, foot - 3, C(IRON, 1))
    c.rect(24, foot - 23, 99, foot - 23, C(IRON, 4)); c.rect(24, foot - 22, 99, foot - 22, C(IRON, 1)); c.map(99, foot - 25, ['.d', 'cd', 'c.', 'cc'], key(blackiron='abcde'))
    if step > 1:                                                              # a joint tied in nine places, going round since this morning
        y = foot - 22
        m = ellipse(c.h, c.w, 67, y, 14.5, 5.6) | ellipse(c.h, c.w, 60, y, 9, 6.4)
        for x in (48, 83):
            lay(c, lambda n: n.map(x, y - 2, ['.55.', '5544', '4443', '.43.'], {q: C('ivory', int(q)) for q in '345'}))
        c.fill(grow(m), 'rust', 0); c.fill(m, 'rust', 2); c.fill(m & move(m, 0, -4) & move(m, 2, 0), 'rust', 3)
        c.fill(m & ellipse(c.h, c.w, 61, y - 3, 7, 1.6), 'rust', 4); c.fill(m & ellipse(c.h, c.w, 58, y - 4, 2.6, .9), 'rust', 5); c.fill(m & ~move(m, 0, -1), 'ember', 3)
        for x in range(53, 81, 5):
            c.fill(m & (xx == x + ((yy - y) ** 2 > 12)), 'hide', 4); c.fill(m & (xx == x + 1 + ((yy - y) ** 2 > 12)), 'rust', 1)
    if big:                                                                   # the pot, on its chain
        c.line(35, 39, 35, foot - 21, C(IRON, 3)); c.line(35, foot - 21, 31, foot - 17, C(IRON, 3)); c.line(35, foot - 21, 40, foot - 17, C(IRON, 2))
        pot = ellipse(c.h, c.w, 35.5, foot - 12, 7.6, 6) & (yy > foot - 17)
        c.fill(grow(pot), 'ink', 0); c.fill(pot, IRON, 1); c.fill(pot & (xx < 34), IRON, 2); c.fill(pot & (xx < 31) & (yy < foot - 10), IRON, 3); c.fill(pot & ~move(pot, 0, -1), 'ember', 2)
        c.rect(28, foot - 17, 43, foot - 16, C(IRON, 3)); c.rect(28, foot - 17, 36, foot - 17, C(IRON, 4)); c.rect(29, foot - 18, 42, foot - 18, C('soil', 3)); c.rect(31 + frame % 4 * 2, foot - 18, 33 + frame % 4 * 2, foot - 18, C('soil', 5))
    ox, oy = 114, foot - 12                                                   # the oven: shut, or open on its loaves
    arch = (np.abs(xx - ox) <= 8) & (yy <= oy + 5) & (yy >= oy - 7) & ~((yy < oy - 2) & (np.hypot((xx - ox) / 8.6, (yy - oy + 2) / 5.4) > 1))
    c.fill(grow(grow(arch)), S, 4); c.fill(grow(arch), S, 1)
    if step > 1:
        c.fill(arch, 'ember', 1); c.glow = np.where(arch, C('ember', 2), c.glow); hot = arch & (yy > oy)
        c.fill(hot, 'ember', 3); c.glow = np.where(hot, C('ember', 3 + (frame % 4 == 2)), c.glow)
        for x in (ox - 7, ox):
            c.map(x, oy, LOAF, {q: C('straw', int(q) - 1) for q in '234'})
    else:
        c.fill(arch, IRON, 2); c.fill(arch & ~move(arch, 1, 1), IRON, 4); c.fill(arch & ~move(arch, -1, -1), IRON, 1); c.rect(ox - 7, oy, ox + 7, oy, C(IRON, 1)); c.map(ox + 3, oy + 1, ['99', '87'], {'9': C('gilt', 3), '8': C('gilt', 2), '7': C('gilt', 1)})
    c.rect(1, 30, 130, 37, C('timber', 2)); c.rect(1, 30, 130, 30, C('timber', 4)); c.rect(1, 31, 130, 31, C('timber', 3)); c.rect(1, 36, 130, 36, C('timber', 1)); c.rect(1, 37, 130, 37, C('timber', 0))
    from rooms import strokes
    strokes(c, 3, 32, 128, 35, 27, 30, (9, 24), .3); worn(c, 1, 130, 30, 14)
    for x in (8, 118):
        c.rect(x, 38, x + 4, 42, C(S, 4)); c.rect(x + 1, 43, x + 3, 44, C(S, 3)); c.rect(x + 4, 38, x + 4, 42, C(S, 2)); c.rect(x, 38, x + 4, 38, C(S, 1))
    c.rect(0, foot - 2, 131, foot, C(S, 3)); c.rect(0, foot - 2, 131, foot - 2, C(S, 5)); c.rect(0, foot, 131, foot, C(S, 1)); worn(c, 0, 131, foot - 2, 12)
    for x in (20, 46, 83, 108):
        c.rect(x, foot - 1, x, foot, C(S, 1))
    return c


def _ham(c, x, y, s):
    """A ham in its string, the rind outward."""
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    body = ellipse(c.h, c.w, x, y + 9 * s, 5.2 * s, 6.6 * s) | ((np.abs(xx - x) <= 1.4 * s + np.clip(yy - y - 1, 0, 9) * .22) & (yy >= y + 1) & (yy < y + 8 * s))
    c.fill(grow(body), 'cocoa', 0); c.fill(body, 'rust', 2); c.fill(body & (xx < x + 1.2 * s), 'rust', 3); c.fill(body & ellipse(c.h, c.w, x - 1.6 * s, y + 8 * s, 1.7 * s, 3.4 * s), 'rust', 4)
    cut = body & (yy > y + 12.4 * s)
    c.fill(cut, 'ivory', 3); c.fill(cut & (yy > y + 13.4 * s), 'wine', 3)
    for d in (5, 9):
        c.fill(body & (yy == int(y + d * s)), 'ivory', 2)
    c.rect(int(x), y - 2, int(x), y + 1, C('ivory', 2))


def beam_hams():
    """Hams, garlic, thyme, a rope of sausages; and a hook with a note on it."""
    from furniture import hang, bunch
    c = Cel(82, 34)
    c.rect(2, 3, 79, 8, C('timber', 2)); c.rect(2, 3, 79, 3, C('timber', 4)); c.rect(2, 4, 79, 4, C('timber', 3)); c.rect(2, 8, 79, 8, C('timber', 0))
    from rooms import strokes
    strokes(c, 4, 5, 78, 7, 77, 18, (8, 20), .3)
    for x in (4, 74):                                                         # two iron straps hold it to the wall
        c.rect(x, 1, x + 3, 10, C(IRON, 2)); c.rect(x, 1, x, 10, C(IRON, 4)); c.rect(x + 3, 1, x + 3, 10, C(IRON, 0)); c.dot(x + 1, 3, C(IRON, 4)); c.dot(x + 1, 8, C(IRON, 4))
    for x in (14, 26, 38, 47, 55, 63, 70):
        c.map(x - 1, 8, ['.d', '.c', 'c.'], key(blackiron='abcde'))
    _ham(c, 14, 10, 1.0); _ham(c, 26, 10, 1.15)
    c.map(37, 11, ['.d', 'd.', 'dc'], key(blackiron='abcde'))                  # the bare one
    lay(c, lambda n: n.map(34, 14, ['4444443', '4q44q43', '44qq443', '4q4q443', '4443332'], {'4': C('ivory', 4), '3': C('ivory', 3), '2': C('ivory', 2), 'q': C('cocoa', 2)}))
    for k, (dx, dy) in enumerate(((0, 0), (-3, 3), (2, 3), (-1, 6), (3, 7), (-3, 9), (1, 11), (-1, 14))):   # garlic, on its own plait
        lay(c, lambda n: n.map(45 + dx, 11 + dy, ['.53.', '5443', '4432', '.32.'], {q: C('ivory', int(q)) for q in '2345'}), line=('cocoa', 1))
    lay(c, lambda n: bunch(n, 55, 10, 'moss', 3, 13)); lay(c, lambda n: bunch(n, 62, 10, 'khaki', 3, 11))
    for k in range(5):
        lay(c, lambda n: n.map(68 + (k % 2) * 2, 11 + k * 3, ['.443.', '43322', '.221.'], {q: C('tile', int(q) - 1) for q in '1234'}), line=('cocoa', 0))
    return hang(c, 5)


def counter_long():
    """Scrubbed white by three generations of forearms. The stools live under it."""
    from furniture import piece, stand, top, leg, K, JUG
    c, yy, xx, cx, y1 = piece(8, 2, 8)
    x0, x1, y0, front = 2, 127, 8, y1 - 15
    for x in (26, 60, 94):                                                    # the stools, tucked in
        c.fill(ellipse(c.h, c.w, x + 4, y1 - 9, 6.5, 2.2), OAK, 3); c.fill(ellipse(c.h, c.w, x + 4, y1 - 10, 6.5, 2), OAK, 4); c.shade(ellipse(c.h, c.w, x + 4, y1 - 9, 7, 3) & (yy < y1 - 9), -1)
        for d in (-1, 8):
            c.rect(x + d, y1 - 7, x + d + 1, y1, C(OAK, 2)); c.rect(x + d, y1 - 7, x + d, y1, C(OAK, 3))
        c.rect(x + 1, y1 - 4, x + 7, y1 - 4, C(OAK, 1))
    for x in (6, 118):
        leg(c, x, front + 2, y1, 6, 'oak', 2); c.rect(x - 1, y1 - 2, x + 6, y1, C('oak', 1)); c.rect(x - 1, y1 - 2, x + 6, y1 - 2, C('oak', 3)); c.rect(x - 1, front + 8, x + 6, front + 9, C('oak', 3))
    top(c, x0, y0, x1, front, 43, 4, PALE, 4, joints=(44, 87))
    g = rng(3)
    c.rect(x0 + 6, front + 1, x1 - 6, front + 2, C('oak', 0))
    flour = ellipse(c.h, c.w, 41, y0 + 9, 12, 4.4) & (noise(c.h, c.w, 3, 5) > .24)
    c.fill(flour, 'ivory', 4); c.fill(flour & ellipse(c.h, c.w, 39, y0 + 8, 7, 2.4), 'ivory', 5)
    lay(c, lambda n: (ball(n, 38, y0 + 6, 5.5, 3.6, 'ivory', (5, 4, 3, 2)),))
    lay(c, lambda n: n.map(46, y0 + 12, ['3.444444444.3', '3344444444433', '2.333333333.2'], {q: C('hide', int(q)) for q in '234'}))
    lay(c, lambda n: (n.rect(8, y0 + 4, 26, y0 + 12, C('oak', 4)), n.rect(8, y0 + 4, 26, y0 + 4, C('oak', 5)), n.rect(8, y0 + 12, 26, y0 + 12, C('oak', 2))))   # the board, a loaf, what cut it
    lay(c, lambda n: n.map(10, y0 + 4, LOAF, {q: C('straw', int(q) - 1) for q in '234'})); lay(c, lambda n: n.map(19, y0 + 6, ['.44', '443', '433', '.22'], {q: C('straw', int(q)) for q in '234'}))
    c.map(13, y0 + 10, ['ddddddccc', '.dddddbbb'], key(blackiron='abcde'))
    lay(c, lambda n: n.map(70, y0 + 3, ['..55.55..', '.55455455.', '4444444443', '4333333332', '.33333322.', '..222222..'], {**{q: C('tar', int(q)) for q in '234'}, '5': C('ivory', 5)}))   # eggs, and one that got away
    lay(c, lambda n: n.map(64, y0 + 11, ['.5.', '554', '.4.'], {'5': C('ivory', 5), '4': C('ivory', 3)}))
    for x, y in ((95, y0 + 3), (104, y0 + 6)):                                # two cabbages, and leeks that will not lie straight
        lay(c, lambda n: (ball(n, x, y + 3, 4.8, 4.2, 'leaf', (5, 4, 3, 2)), n.map(x - 3, y + 1, ['.4.4.', '3.5.3', '.4.4.'], {q: C('leaf', int(q)) for q in '345'})))
    for k in range(3):
        lay(c, lambda n: (rod(n, [(112 - k, y0 + 5 + k * 3), (117, y0 + 6 + k * 3)], 1.0, 'ivory', 4), rod(n, [(117, y0 + 6 + k * 3), (124, y0 + 4 + k * 4)], 1.2, 'leaf', 3 + k % 2)))
    return stand(c, 8, 2)


def sink_stone():
    """One block of stone, hollowed by a mason with time on his hands; the tap has dripped since."""
    from furniture import piece, stand
    c, yy, xx, cx, y1 = piece(3, 1, 12)
    for x in (4, 38):
        ashlar(c, x, y1 - 6, x + 8, y1, 201 + x, 2, 7, 9)
    ashlar(c, 2, y1 - 15, 47, y1 - 6, 203, 3, 12, 60); c.rect(2, y1 - 6, 47, y1 - 6, C(S, 0)); c.rect(2, y1 - 19, 47, y1 - 14, C(S, 4)); c.rect(2, y1 - 19, 47, y1 - 19, C(S, 5)); c.rect(2, y1 - 13, 47, y1 - 13, C(S, 2)); c.rect(47, y1 - 18, 47, y1 - 6, C(S, 1))
    c.rect(6, y1 - 18, 28, y1 - 15, C(S, 1)); c.rect(7, y1 - 17, 27, y1 - 15, C('pool', 3)); c.rect(7, y1 - 17, 27, y1 - 17, C('pool', 1)); c.rect(9, y1 - 16, 13, y1 - 16, C('pool', 5)); c.rect(20, y1 - 15, 23, y1 - 15, C('pool', 5))
    lay(c, lambda n: n.map(12, y1 - 26, ['.99899.', '...8...', '..9887.', '..98.87', '..98..7', '..98...'], {'9': C('gilt', 3), '8': C('gilt', 2), '7': C('gilt', 1)}))
    c.dot(18, y1 - 19, C('pool', 5))
    for k in range(3):                                                        # plates, washed
        lay(c, lambda n: (n.rect(32, y1 - 17 - k * 2, 43, y1 - 16 - k * 2, C('ivory', 4)), n.rect(32, y1 - 16 - k * 2, 43, y1 - 16 - k * 2, C('ivory', 2)), n.rect(35, y1 - 17 - k * 2, 37, y1 - 17 - k * 2, C('woad', 3))), line=('slate', 1))
    lay(c, lambda n: n.map(8, y1 - 15, ['4344344', '4344342', '3344342', '4334342', '4344332', '3344342', '4344.42', '..34...'], {'4': C('ivory', 4), '3': C('wine', 3), '2': C('ivory', 2)}))   # a cloth, over the edge
    return stand(c, 3, 1)


def larder_cheese():
    """A larder with its doors open. One wheel of cheese; somebody has been."""
    from furniture import piece, stand, jar, crock, top
    c, yy, xx, cx, y1 = piece(3, 1, 36)
    y0 = 4
    c.rect(9, y0, 40, y1, C(OAK, 2)); c.rect(11, y0 + 4, 38, y1 - 4, C('ink', 0)); c.rect(12, y0 + 5, 38, y1 - 5, C(OAK, 0))
    c.rect(7, y0 - 2, 42, y0 + 1, C(OAK, 3)); c.rect(7, y0 - 2, 42, y0 - 2, C(OAK, 5)); c.rect(7, y0 + 2, 42, y0 + 2, C(OAK, 0)); c.rect(9, y0 + 3, 9, y1, C(OAK, 4)); c.rect(40, y0 + 3, 40, y1, C(OAK, 1)); c.rect(9, y1 - 3, 40, y1, C(OAK, 2)); c.rect(9, y1 - 3, 40, y1 - 3, C(OAK, 4)); c.rect(9, y1, 40, y1, C(OAK, 0))
    a, b, d = y0 + 15, y0 + 31, y1 - 5
    for y in (a, b):
        c.rect(11, y, 38, y + 1, C(OAK, 3)); c.rect(11, y, 38, y, C(OAK, 4)); c.rect(11, y + 2, 38, y + 2, C('ink', 0))
    jar(c, 13, a - 1, 'wine', 3, 5, 7); jar(c, 19, a - 1, 'gilt', 2, 5, 7); jar(c, 25, a - 1, 'moss', 2, 5, 7)
    lay(c, lambda n: n.map(31, a - 5, ['.4444.', '434343', '333332', '.2222.'], {q: C('straw', int(q)) for q in '234'}))
    r = np.hypot(xx - 23.5, yy - b + 7.5)                                    # the wheel, on its edge, so whoever passes sees who has been
    wheel = (r < 7.4) & (yy < b)
    c.fill(wheel, 'straw', 3); c.fill(wheel & (np.hypot(xx - 21, yy - b + 10) < 4.4), 'straw', 4); c.fill(wheel & (r > 5.9), 'wine', 2); c.fill(wheel & (r > 5.9) & (xx + yy < b + 14), 'wine', 3)   # red wax round it
    c.rect(20, b - 4, 21, b - 4, C('gilt', 1)); c.dot(25, b - 11, C('gilt', 1)); c.dot(23, b - 7, C('gilt', 2))
    for x, y in ((31.2, b - 11), (31.6, b - 6.6)):                            # two good bites, one under the other
        tooth = np.hypot(xx - x, yy - y) < 2.9
        c.fill(grow(tooth) & wheel, 'straw', 5); c.fill(tooth & wheel, OAK, 0)
    c.rect(12, b - 1, 37, b - 1, C('hide', 4)); c.rect(16, b - 1, 31, b - 1, C('hide', 2)); lay(c, lambda n: n.map(32, b - 3, ['.4.', '443'], {'4': C('straw', 4), '3': C('straw', 2)}))
    crock(c, 13, d, 8, 9, 'tan', 3); crock(c, 22, d, 7, 7, 'ash', 3)
    lay(c, lambda n: n.map(30, d - 5, ['.wx.wx..', 'wxxwxxwx', '34343432', '23232322', '.222222.'], {'w': C('wine', 4), 'x': C('wine', 3), **{q: C('thatch', int(q)) for q in '234'}}))
    for x0, side_ in ((1, 1), (41, -1)):                                      # its doors, thrown open
        c.rect(x0, y0 + 5, x0 + 7, y1 - 2, C(OAK, 3)); c.rect(x0, y0 + 5, x0 + 7, y0 + 5, C(OAK, 4)); c.rect(x0 + (7 if side_ > 0 else 0), y0 + 5, x0 + (7 if side_ > 0 else 0), y1 - 2, C(OAK, 1)); c.rect(x0, y1 - 2, x0 + 7, y1 - 2, C(OAK, 0))
        for y, z in ((y0 + 9, y0 + 24), (y0 + 28, y1 - 6)):
            c.rect(x0 + 2, y, x0 + 5, z, C(OAK, 2)); c.rect(x0 + 2, y, x0 + 5, y, C(OAK, 1)); c.rect(x0 + 2, z, x0 + 5, z, C(OAK, 4))
        c.map(x0 + (0 if side_ > 0 else 6), y0 + 25, ['98', '87'], {'9': C('gilt', 3), '8': C('gilt', 2), '7': C('gilt', 1)})
    for x, y in ((22, y1), (27, y1 - 1), (33, y1)):                            # crumbs
        c.dot(x, y, C('straw', 4))
    return stand(c, 3, 1)


def crate_greens():
    """From Joss, with his love and a snail."""
    from furniture import piece, stand
    c, yy, xx, cx, y1 = piece(2, 1, 6)
    for x, y, r in ((8, y1 - 13, 5), (17, y1 - 14, 5.4), (26, y1 - 13, 5)):
        lay(c, lambda n: (ball(n, x, y, r, r * .9, 'leaf', (5, 4, 3, 2)), n.map(int(x) - 2, int(y) - 2, ['.4.4.', '3.5.3', '.4.4.'], {q: C('leaf', int(q)) for q in '345'})))
    for y in (y1 - 11, y1 - 6, y1 - 1):
        c.rect(2, y - 3, 31, y, C('oak', 3)); c.rect(2, y - 3, 31, y - 3, C('oak', 4)); c.rect(2, y, 31, y, C('oak', 1)); c.rect(2, y + 1, 31, y + 1, C('ink', 0)) if y < y1 - 1 else None
    for x in (3, 28):
        c.rect(x, y1 - 14, x + 2, y1, C('oak', 2)); c.rect(x, y1 - 14, x, y1, C('oak', 4)); c.dot(x + 1, y1 - 12, C(IRON, 3)); c.dot(x + 1, y1 - 3, C(IRON, 3))
    lay(c, lambda n: n.map(19, y1 - 19, ['.333', '3223', '3232', '.33hh'], {'3': C('tan', 3), '2': C('tan', 2), 'h': C('hide', 4)}))   # the snail
    return stand(c, 2, 1)


def kitchen():
    from furniture import stand
    hearths = {'hearth_kitchen_%d' % n: stand([hearth_kitchen(n, i) for i in range(6)], 8, 1, flame=[62, 58], smoke=[62, 5], **({'steam': [35, 47]} if n else {})) for n in range(3)}
    return {**hearths, 'beam_hams': beam_hams(), 'counter_long': counter_long(), 'sink_stone': sink_stone(), 'larder_cheese': larder_cheese(), 'crate_greens': crate_greens()}
