"""What stands in the castle's room for the hero's animals: a hearth an ox could turn in, and by it a place for each of nine kinds,
baskets for whoever has none yet, their names on slates.

Drawn with the rest of the furniture (furniture.py). `lies`: where the one whose place it is lies, on the picture."""
from things_shapes import *
from masonry import ashlar, grid_of
from rooms import strokes, nudge

S, IRON, OAK = 'stone', 'blackiron', 'cocoa'


def _straw(c, m, seed, tones=(3, 2, 4, 1), long=(4, 9), every=9, ramp='thatch'):
    """Straw on `m`: a flat bed of it, then stalks laid every way."""
    yy, xx = grid_of(c)
    g = rng(seed)
    c.fill(m, ramp, tones[0]); c.fill(m & ~move(m, 0, -1), ramp, tones[3]); c.fill(m & ~move(m, 0, 1), ramp, tones[2])
    spots = np.argwhere(m)
    for _ in range(len(spots) // every):
        y, x = spots[int(g.integers(len(spots)))]
        n, dy, t = int(g.integers(*long)), int(g.choice([-1, 0, 0, 1])), tones[int(g.choice([1, 1, 2, 2, 3]))]
        for i in range(n):
            a, b = x + i, y + dy * (i // 3)
            if 0 <= a < c.w and 0 <= b < c.h and m[b, a]:
                c.dot(a, b, C(ramp, t))


def _wicker(c, m, x0, x1, ramp='hide'):
    """A basket's side: withies crossing, light from the left."""
    yy, xx = grid_of(c)
    c.fill(m, ramp, np.where(((xx // 3) + (yy // 2)) % 2 == 0, 3, 2) + (xx < x0 + 6) - (xx > x1 - 8))
    c.fill(m & ~move(m, 0, -1), ramp, 0)


def hearth_great(frame, hall=False):
    """Dressed stone, the arms of nobody over it; three logs, two irons, and on its warm lip the hollow so many have lain in. In the castle's `hall`, the sealed letter over it."""
    from furniture import fire, coals, candle, worn, HEARTH
    c, yy, xx = canvas(98, 66)
    foot, cx = 63, 48.5
    ashlar(c, 20, 3, 77, 33, 131, 3, 6, 15)                                   # the breast, narrower as it goes up
    c.shade((np.abs(xx - cx) > 34 - (33 - yy) * .22) & (yy < 34), -8)
    c.c[(np.abs(xx - cx) > 34 - (33 - yy) * .26) & (yy < 34)] = -1
    c.shade((xx > 72) & (yy < 34), -1); c.shade((np.abs(xx - cx + (noise(66, 98, 5, 9) - .5) * 14) < (yy - 6) * .62) & (yy < 34) & (yy > 8), -1)
    c.rect(18, 1, 79, 4, C(S, 3)); c.rect(18, 1, 79, 1, C(S, 5)); c.rect(18, 4, 79, 4, C(S, 1)); c.rect(24, 2, 73, 2, C('soot', 1))
    ashlar(c, 4, 38, 93, foot, 137, 3, 8, 17)                                 # the jambs
    c.shade((xx > 88) & (yy > 37), -1)
    mouth = (np.abs(xx - cx) <= 31) & (yy > 40) & (yy <= foot - 3) & ~((yy < 44) & (np.abs(xx - cx) > 31 - (yy - 40) * 1.6 + 2))
    c.fill(grow(grow(mouth)) & ~mouth & (yy > 37), S, 4); c.fill(grow(mouth) & ~mouth & (yy > 37), S, 1)
    c.fill(mouth, 'ink', 0)
    q = np.hypot((xx - cx) / 33, (yy - 61) / 20) + (noise(c.h, c.w, 5, 17) - .5) * .22
    for r, t in ((1.0, 0), (.78, 1), (.52, 2)):
        m = mouth & (q < r)
        c.fill(m, 'ember', t); c.glow = np.where(m, C('ember', t), c.glow)
    brick = mouth & (q < .95) & ((yy % 5 == 1) | ((xx + yy // 5 * 5) % 10 == 0))
    c.c = np.where(brick, shift(c.c, -1), c.c)
    coals(c, 26, 71, foot - 5, foot - 3, frame, 15)
    for x, k in ((-15, 2), (0, 0), (15, 4)):
        fire(c, cx + x, foot - 6, frame + k, 1.28 if x == 0 else 1.05, HEARTH)
    lay(c, lambda n: (rod(n, [(27, foot - 6), (55, foot - 4)], 1.7, OAK, 2), rod(n, [(44, foot - 4), (71, foot - 7)], 1.7, OAK, 1), rod(n, [(34, foot - 9), (63, foot - 10)], 1.4, OAK, 1)), line=(OAK, 0))
    for x, y in ((29, foot - 6), (69, foot - 6), (46, foot - 5), (54, foot - 10)):
        c.rect(x, y, x + 2, y, C('ember', 4))
    for x in (22, 74):                                                        # the irons, a ball on each
        c.rect(x, foot - 15, x + 1, foot - 3, C(IRON, 2)); c.rect(x, foot - 15, x, foot - 3, C(IRON, 4)); c.map(x - 1, foot - 19, ['.99.', '9887', '8877', '.77.'], {'9': C('gilt', 3), '8': C('gilt', 2), '7': C('gilt', 1)})
    c.rect(1, 34, 96, 40, C('timber', 2)); c.rect(1, 34, 96, 34, C('timber', 4)); c.rect(1, 35, 96, 35, C('timber', 3)); c.rect(1, 39, 96, 40, C('timber', 1)); c.rect(1, 40, 96, 40, C('timber', 0))
    strokes(c, 3, 36, 94, 39, 27, 24, (9, 24), .3); worn(c, 1, 96, 34, 14)
    for x in (7, 86):                                                         # the corbels it rests on
        c.rect(x, 41, x + 4, 45, C(S, 4)); c.rect(x + 1, 46, x + 3, 47, C(S, 3)); c.rect(x + 4, 41, x + 4, 45, C(S, 2)); c.rect(x, 41, x + 4, 41, C(S, 1))
    for x, t in ((17, 0), (75, 0)):                                           # a horn of plenty of candles would be too much: two
        c.rect(x, 28, x + 5, 33, C('gilt', 1)); c.rect(x, 28, x + 5, 28, C('gilt', 3)); c.rect(x + 1, 29, x + 1, 33, C('gilt', 2)); c.rect(x + 1, 31, x + 4, 31, C('gilt', 0))
    a = candle(c, 19, 27, 5, frame); b = candle(c, 77, 27, 4, frame + 2)
    # what the mantel keeps: a horseshoe, a collar outgrown, a jug of bristles, a ball with teeth in it
    if hall:                                                                  # a bundle of letters nobody has claimed, a mug
        c.map(27, 28, ['wwwwwwww', 'vvwrwwvv', 'wwwrwwww', 'vvvrvvvv', 'wwwrwwwu', 'vvvrvvvu'], {'w': C('ivory', 4), 'v': C('ivory', 3), 'u': C('ivory', 2), 'r': C('red', 2)})
        c.map(64, 28, ['.4433...', '4333244.', '433322.4', '433322.4', '43332244', '3322211.'], {q: C('rust', int(q)) for q in '1234'})
    else:
        c.map(28, 27, ['.dd.dd.', 'dc...cb', 'dc...cb', 'dc...cb', '.dc.cb.', '..dcb..', '.......'][:6], key(blackiron='abcde'))
        c.map(60, 28, ['.334432.', '3......1', '3......1', '.322g21.', '...gG...', '....g...'], {'4': C('wine', 4), '3': C('wine', 3), '2': C('wine', 2), '1': C('wine', 1), 'g': C('gilt', 3), 'G': C('gilt', 1)})
        c.map(68, 29, ['.443.', '43432', '34322', '43221', '.211.'], {'4': C('rust', 4), '3': C('rust', 3), '2': C('rust', 2), '1': C('rust', 1)})
    shield = (np.abs(xx - cx) <= 9) & (yy >= 9) & (yy <= 19) | ellipse(c.h, c.w, cx, 19, 9, 9) & (yy >= 19)   # red and gold, and the print of whoever trod on it wet
    c.fill(grow(shield), 'gilt', 1); c.fill(grow(shield) & ~move(grow(shield), 1, 1), 'gilt', 3); c.fill(shield, 'wine', 2); c.fill(shield & (xx > cx + 3), 'wine', 1); c.fill(shield & (yy == 9), 'wine', 0)
    if hall:
        c.rect(42, 13, 54, 21, C('gilt', 1)); c.map(43, 14, ['eeeeeeeeeee', 'elwwwwwwwle', 'ewlwwwwwlwe', 'ewwlwwwlwwe', 'ewwwrrrwwwe', 'ewwwrrrwwwe', 'eeeeeeeeeee'], {'e': C('hair', 2), 'w': C('plaster', 5), 'l': C('plaster', 1), 'r': C('red', 1)})
    else:
        c.map(43, 12, ['...gg..gg...', '...gg..gg...', '.gg.gg.gg.gg', '.gg......GG.', '....gggg....', '...gggggg...', '...ggggGG...', '....g..G....'], {'g': C('gilt', 2), 'G': C('gilt', 1)})
    c.rect(0, foot - 2, 97, foot, C(S, 3)); c.rect(0, foot - 2, 97, foot - 2, C(S, 5)); c.rect(0, foot, 97, foot, C(S, 1)); worn(c, 0, 97, foot - 2, 12)
    for x in (16, 34, 64, 82):
        c.rect(x, foot - 1, x, foot, C(S, 1))
    c.rect(38, foot - 2, 58, foot - 2, C('ash', 4)); c.rect(41, foot - 1, 55, foot - 1, C('ash', 3))
    return c, a, b


def basket(w, d, up, cloth, seed, chewed=False):
    """Willow, round-cornered, a cushion in it that has taken somebody's shape."""
    from furniture import piece, stand
    c, yy, xx, cx, y1 = piece(w, d, up)
    x0, x1, h = 2, w * 16 - 1, y1 - 1
    mid, half = (x0 + x1) / 2, (x1 - x0) / 2
    lip = h - (8 if w > 1 else 6)                                             # where its front rim runs
    top = 3
    ring = ellipse(c.h, c.w, mid, (top + lip) / 2 + 1, half, (lip - top) / 2 + 1)
    side = (yy >= (top + lip) / 2) & (yy <= h) & (np.abs(xx - mid) <= half - np.maximum(0, yy - lip) * .35) & ((yy > lip) | ring)
    _wicker(c, side | ring, x0, x1)
    hole = ellipse(c.h, c.w, mid, (top + lip) / 2 + 1, half - 3, (lip - top) / 2 - 1)
    c.fill(hole, 'hide', 0)
    cushion = ellipse(c.h, c.w, mid, (top + lip) / 2 + 2, half - 4, (lip - top) / 2 - 2)
    c.fill(cushion, cloth, 2); c.fill(cushion & ~move(cushion, 2, 2), cloth, 1); c.fill(cushion & ~move(cushion, -2, -2), cloth, 3)
    for k, x in enumerate(np.arange(mid - half * .5, mid + half * .5, 7)):     # creased, never a hollow: that was a mouth
        for i in range(5):
            y = int((top + lip) / 2 + 3 + k % 2 * 2 - i // 2)
            c.dot(int(x) + i, y, C(cloth, 1)); c.dot(int(x) + i, y + 1, C(cloth, 3))
    rim = ring & ~ellipse(c.h, c.w, mid, (top + lip) / 2 + 1, half - 3, (lip - top) / 2 - 1)   # plaited over, light where it faces up and left
    c.fill(rim, 'hide', np.where((xx // 3 + yy // 3) % 2 == 0, 4, 3) - (xx > mid + half * .55) + ((yy < top + 3) & (xx < mid)))
    c.fill((yy == lip + 1) & side, 'hide', 1)
    if chewed:
        c.map(int(x0) + 6, lip - 4, ['.dd.', 'dcdd', '.dc.'], {'d': C(cloth, 3), 'c': C(cloth, 1)})
        for x, y in ((x1 - 9, lip - 1), (x1 - 8, lip), (x1 - 10, lip)):
            c.dot(x, y, C('hide', 0))
    return stand(c, w, d, lies=[int(mid), int((top + lip) / 2 + 5)])


def den_cask():
    """The biggest cask of the cellar, emptied by the crowning: on its side, its head out, a blanket dragged in and a hen's feather."""
    from furniture import piece, stand
    c, yy, xx, cx, y1 = piece(3, 1, 30)
    for x in (3, 38):                                                         # the wedges that hold it
        c.fill(poly(c.h, c.w, [(x, y1), (x + 8, y1), (x + (6 if x < 20 else 2), y1 - 7), (x + (3 if x < 20 else -1), y1 - 4)]), OAK, 2); c.rect(x, y1, x + 8, y1, C(OAK, 0))
    r, mx, my = 20.5, 24.5, y1 - 21.5
    back = ellipse(c.h, c.w, mx + .5, my - 4, r - 1, r - .5)
    c.fill(back, 'hide', 2); c.fill(back & ~move(back, 1, 1), 'hide', 4); c.fill(back & (yy < my - r - 1), IRON, 3)
    rim = ellipse(c.h, c.w, mx, my, r, r)
    c.fill(rim, IRON, 1); c.fill(rim & ~move(rim, 1, 1), IRON, 4); c.fill(rim & move(rim, 1, 1) & ~move(rim, 2, 2), IRON, 3)
    wood = ellipse(c.h, c.w, mx, my, r - 2, r - 2)
    ang = np.degrees(np.arctan2(yy - my, xx - mx))
    c.fill(wood, 'hide', 4); c.fill(wood & (xx + yy > mx + my + r * .3), 'hide', 3); c.fill(wood & ((ang + 360) % 17 < 1.8), 'hide', 1)
    hole = ellipse(c.h, c.w, mx, my, r - 5, r - 5)
    c.fill(hole, 'ink', 1); c.fill(hole & (np.hypot(xx - mx - 3, yy - my + 5) < r - 8), 'ink', 0)
    for k in (10, 13):
        c.fill(hole & ~ellipse(c.h, c.w, mx + (13 - k) * .4, my - (15 - k) * .6, r - 21 + k, r - 21 + k) & (yy < my + 6), 'cocoa', 0 if k == 10 else 1)
    bed = hole & (yy > my + 5 + 1.6 * np.sin((xx - mx) / 4.2))
    c.fill(bed, 'moss', 2); c.fill(bed & ~move(bed, 0, 1), 'moss', 4); c.fill(bed & (np.abs((xx - yy * .6) % 9 - 4) < .7), 'moss', 1); c.fill(bed & (xx > mx + 7), 'moss', 1)
    spill = (yy > y1 - 7) & (yy <= y1 - 1) & (np.abs(xx - mx - 1) < 9 + (yy - y1) * .3 + np.sin(xx * .9))
    c.fill(spill, 'moss', 3); c.fill(spill & ~move(spill, 0, -1), 'moss', 0); c.fill(spill & (np.abs((xx - yy * .6) % 9 - 4) < .7), 'moss', 2); c.fill(spill & (xx > mx + 5), 'moss', 1)
    c.map(int(mx) - 14, y1 - 4, ['...34', '.3445', '34553', '1332.', '1....'], {q: C('ivory', int(q) - 1) for q in '12345'})
    c.map(int(mx) - 2, 3, ['.77.', '7887', '.77.'], {'7': C('gilt', 1), '8': C('gilt', 3)})
    return stand(c, 3, 1, lies=[int(mx), y1 - 7], takes=22, low=True)         # nobody wider than 22 px a side gets in, nor sits up


def perch_oak():
    """The fork of an oak, as it grew, on a stone foot; bark where nobody sits, a lead tray for what falls."""
    from furniture import piece, stand
    c, yy, xx, cx, y1 = piece(2, 1, 44, 6)
    tray = ellipse(c.h, c.w, cx, y1 - 3, 15, 3.3)
    c.fill(tray, 'pelt', 1); c.fill(ellipse(c.h, c.w, cx, y1 - 4, 13, 2.2), 'pelt', 3); c.fill(tray & ~move(tray, 1, 1), 'pelt', 4); c.rect(cx - 9, y1 - 3, cx - 4, y1 - 3, C('pelt', 5)); c.rect(cx + 5, y1 - 2, cx + 6, y1 - 2, C('ivory', 3))
    lay(c, lambda n: (solid(n, poly(c.h, c.w, [(cx - 6, y1 - 3), (cx + 6, y1 - 3), (cx + 4, y1 - 9), (cx - 4, y1 - 9)]), S, 3, 2),), line=(S, 0))
    rod(c, [(cx, y1 - 8), (cx - 1, y1 - 22), (cx + 1, y1 - 32)], 2.6, OAK, 2)
    rod(c, [(cx - 1, y1 - 24), (cx + 7, y1 - 30), (cx + 13, y1 - 38)], 1.6, OAK, 2)
    rod(c, [(cx - 17, y1 - 37), (cx - 6, y1 - 35), (cx + 3, y1 - 34), (cx + 16, y1 - 36)], 2.2, OAK, 3)
    for x, y, n in ((cx - 2, y1 - 20, 6), (cx + 1, y1 - 16, 5), (cx - 1, y1 - 30, 4)):
        c.rect(x, y, x, y + n, C(OAK, 1))
    for x in range(cx - 10, cx + 8, 2):                                       # rope, where the claws go
        c.rect(x, y1 - 38, x, y1 - 32, C('hide', 4 if x < cx else 3)); c.dot(x, y1 - 32, C('hide', 1))
    c.map(cx + 12, y1 - 42, ['.mM.', 'mMMm', '.mm.'], {'m': C('moss', 3), 'M': C('moss', 4)}); c.map(cx - 20, y1 - 40, ['mM.', '.mm'], {'m': C('moss', 3), 'M': C('moss', 4)})
    c.map(cx + 7, y1 - 27, ['c', 'c', 'b', 'a', 'a'], key(blackiron='abcde')); c.map(cx + 5, y1 - 23, ['.898.', '88987', '78877'], {'9': C('copper', 4), '8': C('copper', 3), '7': C('copper', 1)})   # a bell, to be left alone
    return stand(c, 2, 1, lies=[cx - 1, y1 - 37])


def ledge_cat():
    """Three boards up the wall, the last of them wide, a red cushion on it: the best seat of the house, and it was meant for books."""
    from furniture import hang
    c, yy, xx = canvas(82, 34)
    for x0, x1, y in ((3, 14, 26), (15, 27, 22), (30, 79, 17)):
        c.rect(x0, y, x1, y + 2, C('timber', 3)); c.rect(x0, y, x1, y, C('timber', 5)); c.rect(x0, y + 2, x1, y + 2, C('timber', 1)); c.rect(x1, y, x1, y + 2, C('timber', 1))
        for x in ((x0 + 3, x1 - 4) if x1 - x0 > 20 else ((x0 + x1) // 2,)):
            for i in range(6 if x1 - x0 > 20 else 3):
                c.rect(x, y + 3 + i, x + (6 if x1 - x0 > 20 else 3) - i - 1, y + 3 + i, C(IRON, 3 if i == 0 else 2)); c.dot(x, y + 3 + i, C(IRON, 4))
        c.rect(x0 + 1, y + 3, x1 - 1, y + 3, C('soot', 1))
    cushion = (yy >= 13) & (yy <= 16) & (np.abs(xx - 54.5) <= 21 - (yy < 14) * 2 - (yy > 15))
    c.fill(cushion, 'wine', 3); c.fill(cushion & (yy == 13), 'wine', 4); c.fill(cushion & (yy >= 16), 'wine', 1); c.fill(cushion & (np.abs(xx - 56) < 11) & (yy <= 13), 'wine', 2)
    for x in (33, 76):
        c.map(x - 1, 14, ['.9.', '998', '.8.', '9.8'], {'9': C('gilt', 3), '8': C('gilt', 1)})
    c.map(66, 20, ['r', 'r', 'r', 'R'], {'r': C('wine', 3), 'R': C('wine', 4)}); c.map(64, 24, ['.234.', '23443', '22332', '.122.'], {q: C('wine', int(q)) for q in '1234'})   # a ball of wool, on its last thread
    c.map(6, 23, ['.lk.', 'lkkk', 'kkkj'], {'l': C('slate', 4), 'k': C('slate', 3), 'j': C('slate', 1)})   # the bowl, on its way to the edge
    return hang(c, 5, lies=[56, 15], low=True)


def slates():
    """Nine, on nine nails, a name chalked on each in the same hand; the lowest hangs askew, somebody stood up to read it."""
    from furniture import hang
    c, yy, xx = canvas(66, 34)
    c.rect(2, 4, 63, 26, C('timber', 2)); c.rect(2, 4, 63, 4, C('timber', 4)); c.rect(2, 4, 2, 26, C('timber', 3)); c.rect(2, 26, 63, 26, C('timber', 0)); c.rect(63, 5, 63, 26, C('timber', 1))
    strokes(c, 3, 5, 62, 25, 19, 40, (8, 20), .3)
    g = rng(23)
    for k in range(9):
        x, y = 5 + (k % 5) * 12 + (k > 4) * 6, 7 + (k > 4) * 10
        w = 9
        c.dot(x + 4, y - 1, C('gilt', 3))
        for j in range(7):
            by = (k == 7) * (j > 3)
            c.rect(x + by, y + j, x + w - 1 + by, y + j, C('slate', 1 if 0 < j < 6 else 2)); c.dot(x + by, y + j, C('slate', 2)); c.dot(x + w - 1 + by, y + j, C('slate', 0))
        a = x + 2
        while a < x + w - 2:                                                  # chalk: the look of a name, no letter of it
            c.dot(a, y + 3 - int(g.integers(0, 2)), C('slate', 5)); c.dot(a, y + 3, C('slate', 4)); a += 1 + int(g.random() < .25)
        c.dot(x + 2, y + 2, C('slate', 5)); c.dot(x + 2, y + 4 - (k % 2), C('slate', 5))
    c.rect(2, 27, 63, 28, C('timber', 3)); c.rect(2, 27, 63, 27, C('timber', 5)); c.rect(3, 29, 62, 29, C('timber', 0)); c.map(48, 25, ['555', '444'], {'5': C('plaster', 5), '4': C('plaster', 3)}); c.map(12, 24, ['.ss.', 'sssr', 'srrr'], {'s': C('rust', 3), 'r': C('rust', 1)})
    return hang(c, 4)


def rug_wool():
    """Two fleeces sewn side by side, before the fire: whoever weighs most has pressed them flat in the middle."""
    w, h = 96, 48
    c = Cel(w + 2, h + 2)
    yy, xx = grid_of(c)
    a = np.arctan2((yy - 24.5) / 21, (xx - 48.5) / 45)
    r = np.hypot((yy - 24.5) / 21, (xx - 48.5) / 45)
    lump = 1 - .055 * np.abs(np.sin(a * 13)) - .05 * np.abs(np.sin(a * 5 + 1))
    m = (r < lump)
    for x, y in ((13, 9), (84, 9), (14, 41), (83, 41)):                       # their legs, out at the corners
        m |= np.hypot((xx - x) / 10, (yy - y) / 5) < 1 - .1 * np.abs(np.sin(xx * 1.1))
    m[0], m[-1], m[:, 0], m[:, -1] = 0, 0, 0, 0
    c.fill(m, 'plaster', 3); c.fill(m & (r + (noise(c.h, c.w, 9, 4) - .5) * .4 > .82), 'plaster', 4)
    c.fill(m & ~move(m, 0, -2), 'plaster', 1); c.fill(m & ~move(m, 0, -1), 'plaster', 0); c.fill(m & ~move(m, 0, 1), 'plaster', 5)
    g = rng(31)
    for _ in range(150):                                                      # curls
        x, y = int(g.integers(4, w - 6)), int(g.integers(4, h - 5))
        if m[y, x] and m[y + 2, x + 3] and r[y, x] > .45:
            c.map(x, y, ['.55', '5.2', '.2.'], {'5': C('plaster', 5), '2': C('plaster', 2)}, g.random() < .5)
    flat = np.hypot((xx - 50) / 25, (yy - 26) / 11) + (noise(c.h, c.w, 7, 8) - .5) * .3 < 1
    c.fill(m & flat & ((yy + xx // 7) % 5 == 0) & (xx % 7 < 5), 'plaster', 2)
    c.fill(m & (np.abs(xx - 48 - np.round(np.sin(yy * .5))) < 1) & (yy % 4 < 2), 'hide', 3)
    return c, {'foot': [c.w // 2, c.h - 1], 'cells': [6, 3], 'flat': True, 'lies': [49, 32]}


def rug_best():
    """The best rug of the castle, and the best cushion on it. They were for the envoys."""
    w, h = 112, 64
    c = Cel(w + 2, h + 2)
    yy, xx = grid_of(c)
    x0, x1, y0, y1 = 5, w - 4, 2, h - 2
    ex, ey = np.minimum(xx - x0, x1 - xx), np.minimum(yy - y0, y1 - yy)
    e = np.minimum(ex, ey)
    body = e >= 0
    c.fill(body, 'wine', 2)
    for d, ramp, t in ((0, 'wine', 0), (1, 'gilt', 1), (2, 'wine', 1), (3, 'wine', 1), (4, 'wine', 1), (5, 'wine', 1), (6, 'wine', 1), (7, 'gilt', 1), (8, 'wine', 0)):
        c.fill(body & (e == d), ramp, t)
    for x in range(x0 + 11, x1 - 8, 12):                                      # in the border, a lozenge and a bud by turns
        for y in (y0 + 3, y1 - 5):
            c.map(x, y, ['.g.', 'g.g', '.g.'] if (x // 12) % 2 else ['.g.', 'gGg', '.g.'], {'g': C('gilt', 1), 'G': C('gilt', 3)})
    for y in range(y0 + 13, y1 - 10, 11):
        for x in (x0 + 3, x1 - 5):
            c.map(x, y, ['.g.', 'gGg', '.g.'], {'g': C('gilt', 1), 'G': C('gilt', 3)})
    cx, cy = (x0 + x1) / 2, (y0 + y1) / 2
    sx, sy = np.abs(xx - cx) // 2 * 2, np.abs(yy - cy) // 2 * 2
    q = sx * .5 + sy
    inner = body & (e > 8)
    for r, ramp, t in ((25, 'gilt', 1), (23, 'wine', 1), (17, 'gilt', 0), (15.5, 'wine', 3), (9, 'gilt', 1), (7, 'wine', 1)):
        c.fill(inner & (q < r), ramp, t)
    for sx_ in (-1, 1):
        for sy_ in (-1, 1):
            c.map(int(cx + sx_ * 38) - 2, int(cy + sy_ * 15) - 2, ['..g..', '.gGg.', 'gG.Gg', '.gGg.', '..g..'], {'g': C('gilt', 1), 'G': C('gilt', 2)})
    c.shade(inner & (noise(c.h, c.w, 13, 6, 3) > .72), 1)
    for y in range(y0, y1 + 1, 2):                                            # the fringe, off its short sides
        for x, by in ((x0 - 1, -1), (x1 + 1, 1)):
            for i in range(3 - (y % 6 == 0)):
                c.dot(x + by * i, y + (i == 2), C('hide', 4 - (by > 0)))
    u, v = np.abs(xx - cx) / 29, np.abs(yy - cy - 1) / 14                      # the cushion: gold, its sides drawn in, a tassel at each corner
    pad = (u < 1 - .1 * (1 - v ** 2)) & (v < 1 - .16 * (1 - u ** 2))
    c.fill(move(pad, 1, 3) & ~pad, 'wine', 0)
    c.fill(pad, 'amber', 3); c.fill(pad & ((xx - cx) / 29 + (yy - cy) / 14 < -.5), 'amber', 4); c.fill(pad & ((xx - cx) / 29 + (yy - cy) / 14 > .7), 'amber', 2)
    c.fill(pad & ~move(pad, 1, 1), 'amber', 5); c.fill(pad & ~move(pad, -1, -1), 'amber', 1)
    soft = move(pad, 2, 2) & move(pad, -2, -2)                                # quilted in lozenges, a knot where the threads cross
    one, two = (xx - int(cx) + 2 * (yy - int(cy))) % 16, (xx - int(cx) - 2 * (yy - int(cy))) % 16
    c.shade(soft & ((one < 2) | (two < 2)), 1); c.fill(soft & (one < 2) & (two < 2), 'amber', 5)
    for a, b in ((-30, -14), (30, -14), (-30, 15), (30, 15)):
        c.map(int(cx + a) - 1, int(cy + b) - 1, ['.R.', 'RrR', 'rrq', 'r.q'], {'R': C('amber', 5), 'r': C('amber', 3), 'q': C('amber', 1)})
    return c, {'foot': [c.w // 2, c.h - 1], 'cells': [7, 4], 'flat': True, 'lies': [int(cx) + 1, int(cy) + 9]}


def straw_bed():
    """For whoever won't have a basket: a truss of it, untied and trodden round and round."""
    w, h = 80, 48
    c = Cel(w + 2, h + 2)
    yy, xx = grid_of(c)
    a = np.arctan2((yy - 26) / 19, (xx - 41) / 36)
    r = np.hypot((yy - 26) / 19, (xx - 41) / 36)
    rag = 1 - .1 * np.abs(np.sin(a * 9 + 2)) - .07 * np.abs(np.sin(a * 23))
    m = r < rag
    m[0], m[-1], m[:, 0], m[:, -1] = 0, 0, 0, 0
    _straw(c, m, 41)
    hollow = np.hypot((yy - 28) / 11, (xx - 42) / 23) + (noise(c.h, c.w, 6, 2) - .5) * .3 < 1
    c.shade(m & hollow & (c.c // 8 == RAMP['thatch']), -1); c.shade(m & hollow & ~move(hollow, 0, -1), 1)
    g = rng(43)
    for _ in range(26):                                                       # stalks that went off on their own
        q, d = g.random() * 6.283, .98 + g.random() * .2
        x, y = int(41 + np.cos(q) * 36 * d), int(26 + np.sin(q) * 19 * d)
        for i in range(int(g.integers(3, 7))):
            if 1 <= x + i < c.w - 1 and 1 <= y + i // 3 < c.h - 1:
                c.dot(x + i, y + i // 3, C('thatch', int(g.integers(2, 5))))
    return c, {'foot': [c.w // 2, c.h - 1], 'cells': [5, 3], 'flat': True, 'lies': [42, 34]}


def nest_great():
    """Branches an arm thick, laid by somebody with a beak; straw, a torn banner, one very large feather."""
    from furniture import piece, stand
    c, yy, xx, cx, y1 = piece(5, 2, 8, 2)
    g = rng(57)
    my = y1 - 17
    outer = ellipse(c.h, c.w, cx, my, 40, 17)
    c.fill(outer, OAK, 0)
    bed = ellipse(c.h, c.w, cx, my - 1, 30, 10.5)
    for ring_, tones in ((0, (1, 2)), (1, (2, 3)), (2, (2, 3, 4))):           # laid round, the later over the earlier
        for k in range(30):
            q = k / 30 * 6.283 + ring_ * .13
            rad = .98 - ring_ * .1
            x, y = cx + np.cos(q) * 40 * rad, my + np.sin(q) * 16.5 * rad
            lean = q + 1.571 + float(g.choice([-.35, .35, .2, -.2]))
            n = float(g.integers(7, 14))
            rod(c, [(x - np.cos(lean) * n, y - np.sin(lean) * n * .42), (x + np.cos(lean) * n, y + np.sin(lean) * n * .42)], .9 + (k % 3 == 0) * .5, 'timber' if k % 4 else 'hide', int(g.choice(tones)))
    c.fill(bed, 'thatch', 1)
    _straw(c, ellipse(c.h, c.w, cx, my + .5, 29, 9.5), 59, (2, 3, 4, 1))
    hollow = ellipse(c.h, c.w, cx + 1, my + 2, 19, 5.5)
    c.shade(hollow & (c.c // 8 == RAMP['thatch']), -1); c.shade((yy < my - 6) & bed, -1)
    c.map(cx - 31, my + 5, ['333332.', '3g3332.', 'ggg3321', '3g33321', '.333.21', '..3...1'], {'3': C('wine', 3), '2': C('wine', 2), '1': C('wine', 1), 'g': C('gilt', 2)})   # the banner's end
    c.map(cx + 21, my - 14, ['......55', '....5543', '...55432', '..554432', '.554432.', '.54432..', '.4432...', '.2.1....', '1.......'], {q: C('ivory', int(q) - 1) for q in '12345'})
    c.c[c.h - 2:] = -1
    return stand(c, 5, 2, lies=[cx, my + 6])


def slab_warm():
    """A slab let into a cradle of iron, coals under it: scorched black where somebody dreams of flying."""
    from furniture import piece, stand, coals
    out = []
    for f in range(4):
        c, yy, xx, cx, y1 = piece(4, 1, 8, 1)
        for x in (5, 29, 54):
            c.rect(x, y1 - 7, x + 2, y1, C(IRON, 2)); c.rect(x, y1 - 7, x, y1, C(IRON, 4)); c.rect(x - 1, y1, x + 3, y1, C(IRON, 1))
        pan = (yy >= y1 - 4) & (yy <= y1 - 1) & (np.abs(xx - cx) < 22)
        c.fill(pan, 'ink', 0); coals(c, cx - 20, cx + 20, y1 - 4, y1 - 2, f, 35, .8); c.rect(cx - 21, y1 - 1, cx + 21, y1 - 1, C(IRON, 3))
        top = ((np.abs(xx - cx) / 32.5) ** 6 + (np.abs(yy - (y1 - 13)) / 8.6) ** 4) < 1
        edge = move(top, 0, 3) & ~top
        c.fill(edge, S, 1); c.fill(edge & (yy == y1 - 2), S, 0); c.fill(top, S, 3); c.fill(top & ~move(top, 1, 1), S, 5); c.fill(top & ~move(top, -1, -1), S, 2)
        burn = np.hypot((xx - cx - 2) / 25, (yy - (y1 - 12)) / 6.5) + (noise(c.h, c.w, 6, 12) - .5) * .3
        c.fill(top & (burn < 1), 'soot', 3); c.fill(top & (burn < .85) & (noise(c.h, c.w, 5, 3) > .62), 'soot', 2)
        for i in range(17):                                                   # and split by it: the crack still holds a little
            x, y = cx - 14 + i, y1 - 9 - (i * 2 // 5) - (i % 5 == 2)
            c.dot(x, y + 1, C('soot', 1)); c.dot(x, y, C('ember', 1 + (f + i) % 3)); c.glow[y, x] = C('ember', 1 + (f + i) % 3)
        for x0, n in ((cx - 27, 6), (cx + 20, 5)):                            # a crack each side
            for i in range(n):
                nudge(c, x0 + i, y1 - 15 + i // 2, -2)
        out.append(c)
    return stand(out, 4, 1, flame=[33, 24], lies=[cx, y1 - 9])


def post_clawed():
    """A stump of the old bridge wound with rope, for claws. The rope is new; the last one went in a week."""
    from furniture import piece, stand
    c, yy, xx, cx, y1 = piece(1, 1, 20)
    foot = ellipse(c.h, c.w, cx, y1 - 2.5, 7.6, 3.4)
    c.fill(foot, OAK, 2); c.fill(foot & ~move(foot, 0, -1), OAK, 0); c.fill(foot & ~move(foot, 1, 1), OAK, 4)
    for i, t in enumerate((4, 4, 3, 3, 3, 2, 2, 1)):
        c.rect(cx - 4 + i, 4, cx - 4 + i, y1 - 4, C('hide', t))
    for y in range(6, y1 - 5, 2):
        for i in range(8):
            nudge(c, cx - 4 + i, y + (i > 4), -1)
    c.fill(ellipse(c.h, c.w, cx - .5, 4, 4.4, 2), OAK, 4); c.fill(ellipse(c.h, c.w, cx - .5, 4, 2.4, 1), OAK, 2)
    for x, y, n in ((cx - 3, 12, 7), (cx - 1, 10, 9), (cx + 1, 13, 6)):       # down to the wood
        c.rect(x, y, x, y + n, C(OAK, 1)); c.dot(x + 1, y + n + 1, C('hide', 5)); c.dot(x + 1, y + n + 2, C('hide', 4))
    c.map(cx + 3, y1 - 9, ['h.', '.h', 'h.', '.h'], {'h': C('hide', 4)})
    return stand(c, 1, 1)


def trough_oak():
    """Hollowed out of one trunk, water one end and turnips the other."""
    from furniture import piece, stand
    c, yy, xx, cx, y1 = piece(3, 1, 4)
    for x in (4, 38):
        c.rect(x, y1 - 4, x + 5, y1, C(OAK, 1)); c.rect(x, y1 - 4, x + 5, y1 - 4, C(OAK, 3))
    body = (yy >= y1 - 13) & (yy <= y1 - 2) & (np.abs(xx - cx) <= 23 - np.maximum(0, yy - y1 + 5) * .8)
    c.fill(body, 'timber', 2); c.fill(body & (yy > y1 - 6), 'timber', 1); c.fill(body & (yy == y1 - 7), 'timber', 3); strokes(c, 3, y1 - 8, 45, y1 - 3, 61, 24, (6, 16), .3)
    lip = ellipse(c.h, c.w, cx, y1 - 13, 23.4, 4.2)
    c.fill(lip, 'timber', 4); c.fill(lip & ~move(lip, 0, -1), 'timber', 2)
    hole = ellipse(c.h, c.w, cx, y1 - 13, 20.5, 2.6)
    c.fill(hole, 'timber', 0); c.fill(hole & (xx < cx - 1) & (yy > y1 - 15), 'blue', 1); c.rect(cx - 16, y1 - 13, cx - 9, y1 - 13, C('blue', 3)); c.rect(cx - 7, y1 - 12, cx - 5, y1 - 12, C('blue', 2)); c.rect(cx - 2, y1 - 16, cx - 1, y1 - 10, C('timber', 3))
    for x, y in ((cx + 3, y1 - 15), (cx + 9, y1 - 14), (cx + 14, y1 - 15)):
        c.map(x, y, ['.pw.', 'pwwv', '.wv.'], {'p': C('petal', 1), 'w': C('ivory', 4), 'v': C('ivory', 2)}); c.dot(x + 1, y - 1, C('moss', 3)); c.dot(x + 2, y - 2, C('moss', 4))
    return stand(c, 3, 1)


def pets():
    from furniture import stand
    burning = [hearth_great(i) for i in range(6)]
    return {'hearth_great': stand([c for c, _, _ in burning], 6, 1, flame=[48, 54], candles=[burning[0][1], burning[0][2]], smoke=[48, 5]),
            'basket_big': basket(3, 1, 12, 'wine', 1, True), 'basket_middling': basket(2, 1, 6, 'tar', 2), 'basket_small': basket(1, 1, 1, 'moss', 3),
            'den_cask': den_cask(), 'perch_oak': perch_oak(), 'ledge_cat': ledge_cat(), 'slates': slates(), 'rug_wool': rug_wool(), 'rug_best': rug_best(), 'straw_bed': straw_bed(),
            'nest_great': nest_great(), 'slab_warm': slab_warm(), 'post_clawed': post_clawed(), 'trough_oak': trough_oak()}
