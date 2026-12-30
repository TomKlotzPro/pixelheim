"""What stands in the castle's hall: a dais, the courier's throne, pillars, stained glass, cloths with the sealed letter.

Drawn with the rest of the furniture (furniture.py)."""
from things_shapes import *
from masonry import ashlar, grid_of
from rooms import strokes, carpet

S, IRON, OAK = 'stone', 'blackiron', 'cocoa'
LETTER = ['eeeeeeeeee', 'elwwwwwwle', 'ewlwwwwlwe', 'ewwlwwlwwe', 'ewwwrrwwwe', 'ewwwrrwwwe', 'eeeeeeeeee']
LETTER_KEY = {'e': C('hair', 2), 'w': C('plaster', 5), 'l': C('plaster', 1), 'r': C('red', 1)}
WIDE = 112


def _carpet(c, x0, x1, y0, y1):
    """The red cloth of the way up: a gilt line and a dark one down each side, small lozenges along the middle."""
    c.rect(x0, y0, x1, y1, C('wine', 1))
    for a, b in ((x0, 1), (x1, -1)):
        c.rect(a, y0, a, y1, C('wine', 0)); c.rect(a + 2 * b, y0, a + 2 * b, y1, C('gilt', 1)); c.rect(a + 4 * b, y0, a + 4 * b, y1, C('wine', 2))
    mid = (x0 + x1) // 2
    for y in range(y0 + 5, y1 - 3, 12):
        c.map(mid - 2, y, ['..r..', '.rgr.', 'rg.gr', '.rgr.', '..r..'], {'r': C('wine', 2), 'g': C('gilt', 1)})


def dais():
    """Two steps up to the seat, broad ones: whoever comes with a story to settle can sit on them."""
    c = Cel(WIDE + 2, 66)
    g = rng(5)
    for y0, y1, inset in ((1, 46, 7), (52, 57, 3)):                            # what one treads on: great slabs
        c.rect(1 + inset, y0, WIDE - inset, y1, C(S, 4))
        for k, y in enumerate(range(y0, y1 + 1, 15)):
            for x in range(1 + inset + (k % 2) * 14, WIDE - inset, 28):
                w = min(27, WIDE - inset - x)
                if g.random() < .5:
                    c.rect(x + 1, y, x + w - 1, min(y1, y + 13), C(S, 3))
                c.rect(x, y, x, min(y1, y + 14), C(S, 2))
            c.rect(1 + inset, min(y1, y + 14), WIDE - inset, min(y1, y + 14), C(S, 2))
        c.rect(1 + inset, y1, WIDE - inset, y1, C('plaster', 4))
        strokes(c, 2 + inset, y0, WIDE - inset - 1, y1 - 1, 8 + y0, 90, (5, 11), .3)
    for y, inset in ((47, 7), (58, 3)):                                        # the risers, in their own shade
        c.rect(1 + inset, y, WIDE - inset, y + 4, C(S, 1)); c.rect(1 + inset, y, WIDE - inset, y, C(S, 0)); c.rect(1 + inset, y + 4, WIDE - inset, y + 4, C('ink', 1))
        for x in range(1 + inset + 11, WIDE - inset, 22):
            c.rect(x, y + 1, x, y + 3, C(S, 0))
    for x, y0, y1 in ((7, 1, 50), (WIDE - 6, 1, 50), (3, 52, 61), (WIDE - 2, 52, 61)):
        c.rect(x, y0, x, y1, INK)
    c.rect(4, 63, WIDE - 3, 63, C('soot', 1))
    x0, x1 = WIDE // 2 - 21, WIDE // 2 + 22
    carpet(c, x0, x1, 1, 63, -6)                                               # the hall's floor goes on with it, to the door (rooms.py)
    for y in (47, 58):                                                         # it goes down each step
        c.shade((grid_of(c)[0] >= y) & (grid_of(c)[0] < y + 5) & (grid_of(c)[1] >= x0) & (grid_of(c)[1] <= x1), -1)
    return c, {'foot': [c.w // 2, c.h - 1], 'cells': [7, 4], 'flat': True}


def rug_royal():
    """A length of the red cloth for the square, the day of the crown; a fringe where it ends."""
    w, h = 48, 96
    c = Cel(w + 2, h + 2)
    _carpet(c, 3, 46, 1, h - 5)
    c.rect(3, h - 7, 46, h - 6, C('gilt', 1)); c.rect(3, h - 5, 46, h - 5, C('wine', 0))
    for x in range(3, 47, 2):
        c.rect(x, h - 4, x, h - 3 + (x % 6 == 1), C('hide', 4))
    return c, {'foot': [c.w // 2, c.h - 1], 'cells': [3, 6], 'flat': True}


def throne():
    """Oak, gilt and red velvet; the sealed letter over it, and the old satchel on its arm, where a hand finds it."""
    c, yy, xx = canvas(46, 64)
    cx, y1 = 22.5, 61
    back = (np.abs(xx - cx) <= 14) & (yy >= 14) & (yy <= y1 - 8) | (np.hypot((xx - cx) / 14.5, (yy - 14) / 9) <= 1) & (yy < 15)
    c.fill(back, OAK, 2); c.fill(back & ~move(back, 1, 0), OAK, 4); c.fill(back & ~move(back, -1, 0), OAK, 0); c.fill(back & ~move(back, 0, 1), OAK, 4)
    seat = (np.abs(xx - cx) <= 10) & (yy >= 18) & (yy <= y1 - 14)
    c.fill(seat, 'wine', 2); c.fill(seat & (xx > cx + 5), 'wine', 1); c.fill(seat & (yy < 20), 'wine', 1); c.fill(seat & (np.abs(xx - cx) > 9.4), 'gilt', 1); c.fill(seat & (yy == 18), 'gilt', 2)
    for k, y in enumerate(range(24, y1 - 15, 6)):                              # it is buttoned
        for x in range(16 + (k % 2) * 4, 31, 8):
            c.dot(x, y, C('wine', 0)); c.dot(x - 1, y - 1, C('wine', 3)); c.dot(x + 1, y + 1, C('wine', 1))
    c.map(18, 8, LETTER, LETTER_KEY)
    for x in (8, 35):                                                          # its two posts, a gilt ball on each
        c.rect(x, 12, x + 2, y1 - 6, C(OAK, 3)); c.rect(x + 2, 12, x + 2, y1 - 6, C(OAK, 1)); c.rect(x, 12, x, y1 - 6, C(OAK, 4))
        c.map(x - 1, 7, ['.98..', '98877', '88776', '.776.', '.77..'], {'9': C('gilt', 3), '8': C('gilt', 2), '7': C('gilt', 1), '6': C('gilt', 0)})
    c.rect(18, 3, 27, 5, C('gilt', 1)); c.rect(18, 3, 26, 3, C('gilt', 3)); c.map(20, 0, ['..98..', '.9887.', '988877'], {'9': C('gilt', 3), '8': C('gilt', 2), '7': C('gilt', 1)})
    c.rect(11, y1 - 16, 34, y1 - 10, C('wine', 2)); c.rect(11, y1 - 16, 34, y1 - 16, C('wine', 4)); c.rect(12, y1 - 10, 33, y1 - 10, C('wine', 1)); c.rect(27, y1 - 14, 34, y1 - 11, C('wine', 1))
    c.rect(9, y1 - 9, 36, y1 - 3, C(OAK, 2)); c.rect(9, y1 - 9, 36, y1 - 9, C('gilt', 2)); c.rect(9, y1 - 3, 36, y1 - 3, C(OAK, 0)); c.rect(20, y1 - 7, 25, y1 - 5, C(OAK, 3)); c.rect(12, y1 - 7, 17, y1 - 5, C(OAK, 1)); c.rect(28, y1 - 7, 33, y1 - 5, C(OAK, 1))
    for x in (6, 35):                                                          # the arms, and the feet under them
        c.rect(x, y1 - 21, x + 4, y1 - 18, C(OAK, 3)); c.rect(x, y1 - 21, x + 4, y1 - 21, C(OAK, 5)); c.rect(x, y1 - 18, x + 4, y1 - 18, C(OAK, 1)); c.rect(x, y1 - 20, x + 1, y1 - 19, C('gilt', 2))
        c.rect(x + 1, y1 - 17, x + 3, y1, C(OAK, 2)); c.rect(x + 1, y1 - 17, x + 1, y1, C(OAK, 4)); c.rect(x + 3, y1 - 17, x + 3, y1, C(OAK, 0)); c.rect(x, y1 - 1, x + 4, y1, C('gilt', 1))
    lay(c, lambda n: (n.rect(35, 40, 39, 41, C('boot', 3)), n.rect(34, 42, 34, 47, C('boot', 3)), n.rect(40, 42, 40, 47, C('boot', 2)), n.map(33, 47, ['3333333332', '3433333322', '3222222221', '3333733322', '3333333322', '.22222221.'], {'1': C('boot', 1), '2': C('boot', 2), '3': C('boot', 3), '4': C('boot', 4), '7': C('gilt', 2)})))
    return stand(c, 3, 2)


def pillar(kind=''):
    """One of the hall's, drums of pale stone a cart carried one by one. On one of them somebody has moved in."""
    up = 10 if kind else 0
    c, yy, xx = canvas(26, 72 + up)
    y1, cx, top = c.h - 3, 12.5, 14 + up
    shaft = (np.abs(xx - cx) <= 6.6) & (yy >= top) & (yy <= y1 - 6)
    turn = np.clip((xx - cx) / 6.6, -1, 1)
    c.fill(shaft, S, np.select([turn < -.75, turn < -.2, turn < .35, turn < .75], [3, 4, 3, 2], 1))
    for k, y in enumerate(range(top + 11, y1 - 8, 12)):
        c.fill(shaft & (yy == y), S, np.where(turn < .3, 2, 0))
    for y, half, h, t in ((y1 - 5, 9, 3, 3), (y1 - 2, 11, 3, 2), (top - 4, 8, 4, 3), (top - 9, 11, 5, 3)):
        c.rect(int(cx - half + .5), y, int(cx + half), y + h - 1, C(S, t)); c.rect(int(cx - half + .5), y, int(cx + half) - 2, y, C(S, 5)); c.rect(int(cx + half) - 2, y + 1, int(cx + half), y + h - 1, C(S, t - 2)); c.rect(int(cx - half + .5), y + h - 1, int(cx + half), y + h - 1, C(S, 1))
    c.rect(5, top + 1, 20, top + 2, C('gilt', 1)); c.rect(5, top + 1, 14, top + 1, C('gilt', 3))
    if kind:                                                                   # asleep, its head under its wing
        lay(c, lambda n: n.map(6, 7, ['...3443.....', '..344443....', '.344544433..', '.3445554433.', '.33444433322', '..333332211.', '...o..o.....'], {**{q: C('ash', t) for q, t in zip('12345', (1, 2, 3, 4, 5))}, 'o': C('rust', 3)}))
    return stand(c, 1, 1)


DAY = {'sky': ('blue', 4), 'high': ('blue', 3), 'sun': ('gilt', 4), 'glow': ('flame', 3), 'far': ('slate', 2), 'snow': ('mist', 5), 'hill': ('leaf', 3), 'near': ('leaf', 2), 'road': ('gilt', 3), 'base': ('red', 2), 'gem': ('flame', 2)}


def window_royal(turned=False):
    """Stained glass in a pointed arch: a sun, the mountain, and the road that goes there."""
    c = Cel(22, 34)
    yy, xx = grid_of(c)
    frame = (xx >= 1) & (xx <= 20) & (yy >= 11) & (yy <= 29) | (np.hypot((xx - 10.5) / 10.2, (yy - 12) / 10.5) <= 1) & (yy <= 12)
    c.fill(frame, S, 3); c.fill(frame & ~move(frame, 1, 0), S, 5); c.fill(frame & ~move(frame, -1, 0), S, 1); c.fill(frame & ~move(frame, 0, 1), S, 5)
    glass = (xx >= 5) & (xx <= 16) & (yy >= 11) & (yy <= 26) | (np.hypot((xx - 10.5) / 6.4, (yy - 12) / 7.5) <= 1) & (yy <= 12)
    c.fill(grow(glass), 'ink', 1)
    x = 21 - xx if turned else xx
    peak = np.abs(x - 12) * 1.3 + 11
    way = 10.5 + 2.6 * np.sin((yy - 15) * .62)
    sun = np.hypot(x - 7.5, yy - 10)
    kinds = [('base', yy > 23), ('road', (yy > 16) & (np.abs(x - way) < .5 + (yy - 15) * .16)), ('near', yy > 20), ('hill', yy > 17 + (x > 12)), ('snow', (yy >= peak) & (yy < 14)), ('far', yy >= peak), ('sun', sun < 2), ('glow', sun < 3.4), ('high', yy < 9), ('sky', yy > 0)]
    left = glass.copy()
    for name, where in kinds:
        ramp, t = DAY[name]
        here = left & where
        c.c = np.where(here, np.vectorize(lambda v: v)(C(ramp, t)), c.c)
        dark = here & ((x * 3 + yy * 5) % 7 < 2)                               # no two panes of one glass
        c.c = np.where(dark, C(ramp, max(0, t - 1)), c.c)
        left &= ~where
    for gx in (7, 10, 14):
        c.dot(gx, 25, C('gilt', 3))
    c.fill(glass & ((yy == 17) | (yy == 23) | ((xx == 10 + turned) & ((yy < 17) & (yy > 12)))), 'soot', 1)
    c.rect(1, 28, 20, 29, C(S, 4)); c.rect(1, 28, 20, 28, C(S, 5)); c.rect(1, 30, 20, 30, C(S, 0))
    return c, {'foot': [11, 33], 'cells': [1, 0], 'hung': True, 'panes': [5, 6, 12, 21], 'stained': True}


def banner_letter():
    """The castle's own cloth."""
    c = Cel(18, 34)
    yy, xx = grid_of(c)
    m = (xx >= 2) & (xx <= 15) & (yy >= 8) & (yy <= 30 - np.abs(np.abs(xx - 8.5) - 3.5) * 1.3)
    c.fill(m, 'wine', np.array([2, 2, 3, 2, 2, 1, 2, 3, 2, 2, 2, 1, 1, 1])[np.clip(xx - 2, 0, 13)]); c.fill(m & (yy == 8), 'wine', 0)
    c.fill(m & ((xx == 3) | (xx == 14)), 'gilt', 1); c.fill(m & ~move(m, 0, -1), 'gilt', 2)
    c.map(4, 13, LETTER, LETTER_KEY)
    c.rect(0, 6, 17, 7, C(IRON, 2)); c.rect(0, 6, 17, 6, C(IRON, 4)); c.rect(0, 6, 1, 7, C('gilt', 2)); c.rect(16, 6, 17, 7, C('gilt', 1))
    return hang(c, 1)


def cloth_royal():
    """What hangs behind the seat, a night-blue wool in deep folds, sewn with small gold stamps."""
    c = Cel(82, 34)
    yy, xx = grid_of(c)
    m = (xx >= 2) & (xx <= 79) & (yy >= 7) & (yy <= 31)
    fold = np.sin(xx / 1.45) + .7 * np.sin(xx / 4.7 + 1) + (yy - 20) * .02
    c.fill(m, 'tar', np.select([fold > 1.05, fold > -.35, fold > -1.2], [3, 2, 1], 0))
    for k, y in enumerate((13, 19, 25)):
        for x in range(8 + (k % 2) * 5, 76, 10):
            c.map(x, y, ['gg', 'gg'], {'g': C('gilt', 1)}); c.dot(x, y, C('gilt', 2))
    c.fill(m & (yy >= 29), 'gilt', np.where(fold > 0, 2, 1)); c.fill(m & (yy == 31), 'gilt', 0)
    for x in range(2, 80, 13):                                                 # the pelmet over it
        w = min(12, 79 - x)
        for i in range(w + 1):
            c.rect(x + i, 5, x + i, 9 + int(round(2.4 * np.sin(np.pi * i / max(1, w)))), C('wine', 2 if i < w * .6 else 1))
            c.dot(x + i, 10 + int(round(2.4 * np.sin(np.pi * i / max(1, w)))), C('gilt', 2))
    c.rect(1, 3, 80, 4, C('gilt', 1)); c.rect(1, 3, 80, 3, C('gilt', 3))
    return hang(c, 5)


def map_realm():
    """The realm on a stand, hung from a rail as wide as three men: what the crown looks at before it sends anybody anywhere."""
    c, yy, xx = canvas(48, 46)
    y1 = c.h - 3
    for x in (3, 42):                                                          # two posts, each on a foot, a gilt ball on top
        c.rect(x, 5, x + 2, y1 - 3, C(OAK, 3)); c.rect(x, 5, x, y1 - 3, C(OAK, 4)); c.rect(x + 2, 5, x + 2, y1 - 3, C(OAK, 1)); c.rect(x - 2, y1 - 2, x + 4, y1, C(OAK, 2)); c.rect(x - 2, y1 - 2, x + 3, y1 - 2, C(OAK, 4)); c.rect(x - 2, y1, x + 4, y1, C(OAK, 0))
        c.map(x - 1, 1, ['.98..', '98877', '88776', '.776.'], {'9': C('gilt', 3), '8': C('gilt', 2), '7': C('gilt', 1), '6': C('gilt', 0)})
    c.rect(3, y1 - 7, 44, y1 - 5, C(OAK, 2)); c.rect(3, y1 - 7, 44, y1 - 7, C(OAK, 4)); c.rect(3, y1 - 5, 44, y1 - 5, C(OAK, 0))
    c.rect(1, 6, 46, 8, C(OAK, 3)); c.rect(1, 6, 46, 6, C(OAK, 5)); c.rect(1, 8, 46, 8, C(OAK, 1)); c.rect(1, 6, 1, 8, C('gilt', 2)); c.rect(46, 6, 46, 8, C('gilt', 1))
    x0, x1, y0, y2 = 5, 42, 10, 35
    sheet = (xx >= x0) & (xx <= x1) & (yy >= y0) & (yy <= y2)
    lay(c, lambda n: n.fill(sheet, 'ivory', 3))
    for x in (8, 16, 24, 32, 39):                                              # the rings it hangs by
        c.dot(x, 9, C('gilt', 2)); c.dot(x, 10, C('gilt', 1))
    land = noise(c.h, c.w, 7, 33, 5)
    c.fill(sheet & (land > .52) & (yy > 21), 'khaki', 4); c.fill(sheet & (yy < 21) & (yy > 15) & (land > .3), 'ivory', 2)
    sea = sheet & (yy > 31 + 1.6 * np.sin(xx * .38 + 1))
    c.fill(sea, 'water', 3); c.fill(sea & ~move(sea, 0, 1), 'water', 4)
    river = [(41, 21), (33, 22), (24, 21), (14, 22), (10, 25), (9, 33)]
    for a, b in zip(river, river[1:]):
        c.line(*a, *b, C('water', 2))
    for x, y, h in ((7, 18, 5), (12, 18, 6), (17, 18, 5), (33, 17, 5), (37, 18, 6), (23, 19, 9)):   # the mountains, the great one in the middle
        for i in range(h):
            c.rect(x - i // 2 - (i > 2), y - h + i + 1, x + i // 2 + (i > 2), y - h + i + 1, C('stone', 3)); c.rect(x + 1, y - h + i + 1, x + i // 2 + (i > 2), y - h + i + 1, C('stone', 1)) if i > 1 else None
        c.dot(x, y - h + 1, C('ivory', 4)); c.dot(x, y - h + 2, C('ivory', 4))
    for x, y in ((34, 25), (37, 24), (39, 27), (35, 28), (38, 30), (32, 27)):   # the woods
        c.map(x, y, ['.m.', 'mmn'], {'m': C('leaf', 3), 'n': C('leaf', 2)})
    c.rect(21, 25, 27, 28, C('stone', 2)); c.rect(21, 25, 27, 25, C('stone', 4)); c.map(21, 23, ['s.r.r.s', 's.rrr.s'], {'s': C('stone', 3), 'r': C('red', 2)})   # home, walls and roofs
    for a, b in (((24, 24), (24, 19)), ((20, 27), (13, 27)), ((28, 27), (33, 24))):
        c.line(*a, *b, C('hide', 2))
    for x, y in ((13, 26), (34, 23), (29, 15), (15, 15), (31, 30)):             # its pins, a red head each
        c.dot(x, y, C('red', 2)); c.dot(x, y - 1, C('red', 3)); c.dot(x + 1, y - 1, C('red', 1)); c.dot(x, y + 1, C('ink', 1))
    c.fill(sheet & (xx == x1), 'ivory', 1); c.fill(sheet & (xx == x0), 'ivory', 4)
    c.rect(x0 - 1, y2, x1 + 1, y2 + 2, C(OAK, 3)); c.rect(x0 - 1, y2, x1 + 1, y2, C(OAK, 5)); c.rect(x0 - 1, y2 + 2, x1 + 1, y2 + 2, C(OAK, 1)); c.rect(x0 - 2, y2, x0 - 2, y2 + 2, C('gilt', 2)); c.rect(x1 + 2, y2, x1 + 2, y2 + 2, C('gilt', 1))
    return stand(c, 3, 1)


def cushion():
    """What the crown is brought on, held in two hands: red wool, a gilt tassel at each corner."""
    c = Cel(18, 10)
    c.map(1, 1, ['..RRRRRRRRRRRR..', '.RrrrrrrrrrrrrW.', 'gRrrrrrrrrrrrrWg', 'nRrrrrrrrrrrrWWn', '.wRrrrrrrrrrrWW.', '..wwWWWWWWWWWw..', '.g............n.'],
          {'R': C('red', 3), 'r': C('red', 2), 'W': C('wine', 2), 'w': C('wine', 1), 'g': C('gilt', 3), 'n': C('gilt', 1)})
    return stand(c, 1, 1)


def crown():
    """The village's, as the hero will wear it (hero.py's `village_crown`, from the front)."""
    c = Cel(13, 9)
    c.map(1, 1, ['s....y....g', 'tG..yGg..gn', 'yG..GRg..gn', 'yVGgGrgGBgn', 'nvnnnnnnbnm', 'yGGGGggggnm'],
          {'y': C('gilt', 5), 'G': C('gilt', 4), 'g': C('gilt', 3), 'n': C('gilt', 2), 'm': C('gilt', 1), 'R': C('red', 4), 'r': C('red', 2), 'V': C('leaf', 5), 'v': C('leaf', 3),
           'B': C('water', 4), 'b': C('water', 2), 's': C('iron', 5), 't': C('iron', 3)})
    return stand(c, 1, 1)


def royal():
    from furniture import stand as _stand, hang as _hang                       # late: furniture.py draws these with its own
    globals().update(stand=_stand, hang=_hang)
    return {'dais': dais(), 'rug_royal': rug_royal(), 'throne': throne(), 'pillar': pillar(), 'pillar_nest': pillar('pigeon'), 'window_royal': window_royal(), 'window_royal_2': window_royal(True),
            'banner_letter': banner_letter(), 'cloth_royal': cloth_royal(), 'map_realm': map_realm(), 'cushion': cushion(), 'crown': crown()}
