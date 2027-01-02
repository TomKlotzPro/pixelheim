"""Inside Mirelle's bank (assets/data/homes_bank.json): its shell and what only that room has.

python -B indoors_bank.py: draws them all again from nothing: indoors_bank.png, _lit.png and .json."""
import rooms
from furniture import *
from indoors_baths import runner, window_barred
from indoors_pets import map_roads
from masonry import grid_of

L, G, BI, W = 'moult', 'gilt', 'blackiron', 'woad'
FULL = ((0, 0, 0), (1, 0, 0), (2, 2, 1), (3, 3, 3))                            # the three chests, as the savings stand
ROOM = (20, 11, 10)                                                           # its cells, and the column of its door


def bank_wall(c):
    """Cut stone, as on the front, under a moulded cornice; a blue band with a line of gold at the height of a counter, oak below it."""
    yy, xx = grid_of(c)
    w = c.w
    row = (yy - 7) // 7
    u = xx + (row % 2) * 9
    block = (u // 18) * 7 + row * 13
    t = 4 - ((block * 31) % 7 == 0).astype(int)
    c.fill(yy >= 0, L, np.where(((yy - 7) % 7 == 6) | (u % 18 == 0), 3, t))
    c.rect(0, 0, w - 1, 1, C(L, 5)); c.rect(0, 2, w - 1, 2, C(L, 3)); c.rect(0, 3, w - 1, 5, C(L, 4)); c.rect(0, 6, w - 1, 6, C(L, 2))
    for x in range(2, w, 8):                                                  # its teeth
        c.rect(x, 3, x + 3, 5, C(L, 5)); c.rect(x + 3, 3, x + 3, 5, C(L, 3)); c.rect(x, 5, x + 3, 5, C(L, 3))
    c.rect(0, 15, w - 1, 15, C(G, 3)); c.rect(0, 16, w - 1, 16, C(G, 1)); c.rect(0, 17, w - 1, 19, C(W, 1)); c.rect(0, 19, w - 1, 19, C(W, 0))
    c.rect(0, 20, w - 1, 28, C('oak', 2)); c.rect(0, 20, w - 1, 20, C('oak', 4))
    for x in range(0, w, 16):                                                 # a panel to a flag of the floor
        c.rect(x + 2, 22, x + 13, 27, C('oak', 1)); c.rect(x + 2, 22, x + 13, 22, C('oak', 0)); c.rect(x + 2, 22, x + 2, 27, C('oak', 0)); c.rect(x + 3, 27, x + 13, 27, C('oak', 3)); c.rect(x + 13, 23, x + 13, 27, C('oak', 3))
    c.rect(0, 29, w - 1, 31, C('oak', 1)); c.rect(0, 29, w - 1, 29, C('oak', 3)); c.rect(0, 31, w - 1, 31, C('oak', 0))


def bank_floor(c, worn):
    """Large pale flags, hardly two tones of one quarry, smoother from the door to the counter; a blue border keeps them off the walls."""
    yy, xx = grid_of(c)
    row = yy // 16
    u = xx + (row % 2) * 16
    a, b = u % 32, yy % 16
    c.fill(yy >= 0, L, 3 + (((u // 32) * 7 + row * 11) % 5 == 0))
    soft = (worn + (noise(c.h, c.w, 9, 71, 7) - .5) * .5 > .72) & (a < 30) & (a > 1) & (b < 14) & (b > 1)
    c.fill(tidy(soft.astype(int), yy >= 0, 3) > 0, L, 4)
    c.fill((a == 31) | (b == 15), L, 2)
    g = rng(37)
    for i in range(0, c.w, 32):                                               # a flag in three has its vein
        for j in range(0, c.h, 16):
            if g.random() < .34:
                x, y = i - (j // 16 % 2) * 16 + int(g.integers(4, 18)), j + int(g.integers(4, 10))
                for k in range(int(g.integers(5, 10))):
                    c.dot(x + k, y + k // 3, C(L, 2))
    k = np.minimum(np.minimum(xx, c.w - 1 - xx), np.minimum(yy, c.h - 1 - yy))
    c.fill(k < 6, W, 1); c.fill(k == 5, G, 2); c.fill(k == 0, W, 0); c.fill((k == 2) & ((xx + yy) % 6 < 3), W, 2)


def sun_bank():
    """The barred window again, lying on the flags: warm by day, the moon's by night."""
    c = Cel(3 * 16 + 2, 2 * 16 + 2)
    yy, xx = grid_of(c)
    at_ = xx - 3 - (yy - 3) * .55
    m = (yy >= 3) & (yy <= 30) & (at_ >= 0) & (at_ < 25) & (at_.astype(int) % 5 != 4) & (np.abs(yy - 16.5) > .6)
    c.fill(m, L, 5)
    c.glow = np.where(m, C('slate', 3), c.glow)
    ys, xs = np.nonzero(c.a)
    return c, {'foot': [c.w // 2, c.h - 1], 'cells': [3, 2], 'flat': True, 'panes': [int(xs.min()), int(ys.min()), int(xs.max() - xs.min() + 1), int(ys.max() - ys.min() + 1)], 'shafts': []}


def heap(c, x0, x1, y, high, seed):
    """Coins, `high` at the middle, their lowest row on `y`: gold, each a dash of light with its edge under it."""
    g = rng(seed)
    mid, half = (x0 + x1) / 2, (x1 - x0) / 2 + .5
    for x in range(x0, x1 + 1):
        up = max(1, int(round(high * (1 - ((x - mid) / half) ** 2) + g.random() * min(2.2, high * .5) - .4)))
        for k in range(up):
            c.dot(x, y - k, C(G, 2 + int((x + k * 2) % 3 == 0) - int((x + k) % 4 == 3)))
        c.dot(x, y - up + 1, C(G, 4 if x < mid + 2 else 3))
        if g.random() < .16:
            c.glow[y - up + 1, x] = C(G, 3)


def coffer(c, x, y, full, seed):
    """A chest of oak and iron, its lid back against the wall: bare boards in it, a floor of coins, half, or more than it shuts on."""
    c.rect(x, y - 21, x + 25, y - 12, C('oak', 1)); c.rect(x, y - 22, x + 25, y - 21, C('oak', 3)); c.rect(x + 1, y - 20, x + 24, y - 13, C('oak', 0))   # the lid, its inside to us
    for a in (x + 4, x + 20):
        c.rect(a, y - 22, a + 1, y - 12, C(BI, 3)); c.rect(a + 1, y - 21, a + 1, y - 12, C(BI, 1))
    c.rect(x, y - 21, x, y - 12, C('oak', 3)); c.rect(x + 25, y - 21, x + 25, y - 12, C('oak', 0))
    c.rect(x + 1, y - 12, x + 24, y - 10, C('tar', 0))                        # what one looks into
    if full:
        heap(c, x + 1, x + 24, y - 10, (1, 4, 8)[full - 1], seed)
    c.rect(x, y - 9, x + 25, y, C('oak', 2)); c.rect(x, y - 9, x + 25, y - 9, C('oak', 4)); c.rect(x, y - 9, x, y, C('oak', 4)); c.rect(x + 25, y - 8, x + 25, y, C('oak', 0)); c.rect(x + 1, y - 5, x + 24, y - 5, C('oak', 1)); c.rect(x, y, x + 25, y, C('oak', 0))
    for a in (x + 4, x + 20):
        c.rect(a, y - 9, a + 1, y, C(BI, 3)); c.rect(a + 1, y - 8, a + 1, y, C(BI, 1)); c.dot(a, y - 7, C(G, 3)); c.dot(a, y - 3, C(G, 3))
    c.map(x + 11, y - 8, ['gggG', 'gkkG', 'gGGo'], {'g': C(G, 3), 'G': C(G, 2), 'o': C(G, 1), 'k': C('tar', 0)})
    if full == 3:                                                             # the lid won't, any more
        for k, (a, b) in enumerate(((x + 2, y - 7), (x + 8, y - 4), (x + 22, y - 8), (x + 15, y + 2), (x + 6, y + 2), (x + 23, y + 1))):
            c.rect(a, b, a + 2, b, C(G, 4)); c.rect(a, b + 1, a + 2, b + 1, C(G, 1)); c.glow[b, a:a + 3] = C(G, 2)


def sack(c, x, y):
    c.map(x, y - 9, ['...kk...', '..abb...', '...kk...', '..abbb..', '.abbbbc.', 'abbbbbcc', 'abbgbbcc', 'abbbbbcc', '.bbbccc.'],
          {'k': C('madder', 2), 'a': C('hide', 4), 'b': C('hide', 3), 'c': C('hide', 2), 'g': C(G, 3)})


def ingot(c, x, y):
    """A bar of it, its end to us."""
    c.map(x, y - 4, ['.YggggG.', 'YgggggGo', 'GGGGGGoo', 'oooooooo'], {'Y': C(G, 5), 'g': C(G, 4), 'G': C(G, 2), 'o': C(G, 0)})
    c.glow[y - 4, x + 1:x + 7] = C(G, 3)


def crown(c, x, y):
    c.map(x, y - 6, ['o..o..o', 'YooYooY', 'YgYgYgG', 'YgrgrgG', 'ogggGGo', '.ooooo.'], {'Y': C(G, 5), 'g': C(G, 4), 'G': C(G, 2), 'r': C('madder', 3), 'o': C(G, 0)})


def cup(c, x, y):
    c.map(x, y - 7, ['oYgGGo', 'oYgGGo', '.ogGo.', '..oo..', '..gG..', '.ogGo.', '.oooo.'], {'Y': C(G, 5), 'g': C(G, 4), 'G': C(G, 2), 'o': C(G, 0)})


def ingots(c, x, y, rows):
    """Bars laid like bricks, `rows` high, the bottom row on `y`."""
    for k in range(rows):
        for i in range(rows - k):
            ingot(c, x + k * 4 + i * 8, y - k * 4)


def drift(c, line, y, seed):
    """What no chest holds any more: coins as they fell, to the height `line` ((column, height), ...) has over row `y`."""
    g = rng(seed)
    xs = np.arange(line[0][0], line[-1][0] + 1)
    up = np.interp(xs, *zip(*line)) + noise(1, len(xs), 9, seed)[0] * 2.4 - 1.2
    steep = np.gradient(np.convolve(np.pad(up, 4, 'edge'), np.ones(9) / 9, 'valid'))
    for x, h, s in zip(xs, up, steep):
        for k in range(max(1, int(round(h)))):
            deep = 1 if k < 2 else 0                                           # its foot is in its own shade
            away = 1 if s < -.35 and (x + k) % 2 else 0                        # and so is the side the lamp doesn't see
            c.dot(x, y - k, C(G, max(1, 3 + int((x + k * 2) % 5 == 0) - int((x * 2 + k) % 7 == 3) - deep - away)))
        c.dot(x, y - max(1, int(round(h))) + 1, C(G, 5 if s > -.2 else 4))
    for _ in range(len(xs) // 3):                                              # some lie flat, and catch the light
        i = int(g.integers(1, len(xs) - 3))
        k = int(g.random() * max(1, min(up[i:i + 3]) - 2))
        c.rect(xs[i], y - k - 1, xs[i] + 2, y - k - 1, C(G, 5)); c.rect(xs[i], y - k, xs[i] + 2, y - k, C(G, 2))
        if g.random() < .4:
            c.glow[y - k - 1, xs[i]:xs[i] + 3] = C(G, 3)


def asleep(c, x, y):
    """The cat of her page: nobody let it in, and it fits between no two of these bars."""
    c.map(x, y - 8, ['..k...k.........', '.kok.kokkkkk....', '.koooooaoaook...', '.kooookaoaoaook.', 'kokokooaoaoaoakk', 'koooowooooaoaook', '.kwwwwkkooooaook', '..kkkkwwkkkaaak.', '......kkkkkkkk..'],
          {'k': C('rust', 0), 'o': C('rust', 4), 'a': C('rust', 2), 'w': C('ivory', 4)})


def strongroom(pile):
    """Three chests against the wall, and a shelf of boxes with somebody's name on each: behind bars, and behind a lock as large as a loaf.
    `pile`: what the hero has put in the bank, 0 to 6; from 4 on the chests are lost under it."""
    c, yy, xx, cx, y1 = piece(6, 2, 34)
    w, wall, x1 = c.w, 34, c.w - 2
    c.rect(1, 2, x1, wall, C('tar', 3)); c.rect(1, wall + 1, x1, y1 - 1, C('tar', 2))
    for k, y in enumerate(range(2, wall, 7)):                                 # dark courses, the lamp's light on the middle of them
        c.rect(1, y + 6, x1, y + 6, C('tar', 2))
        for x in range(1 + (k % 2) * 8, x1, 16):
            c.rect(x, y, x, y + 6, C('tar', 2))
    c.shade((yy <= wall) & (((xx - cx) / 40) ** 2 + ((yy - 8) / 24) ** 2 < 1), 1)
    for y in range(wall + 1, y1, 10):
        c.rect(1, y, x1, y, C('tar', 1))
    c.rect(1, wall, x1, wall + 1, C('tar', 1))
    c.rect(6, 15, w - 8, 16, C('oak', 3)); c.rect(6, 15, w - 8, 15, C('oak', 4)); c.rect(6, 17, w - 8, 17, C('tar', 1))                            # the shelf
    for k, (x, n, ramp) in enumerate(((8, 11, 'oak'), (21, 9, W), (32, 12, 'cocoa'), (54, 10, 'oak'), (66, 12, 'madder'), (80, 9, W))):
        y = 14 - (6 if k % 2 else 8)
        c.rect(x, y, x + n, 14, C(ramp, 2)); c.rect(x, y, x + n, y, C(ramp, 4)); c.rect(x + n, y + 1, x + n, 14, C(ramp, 0)); c.rect(x, 14, x + n, 14, C(ramp, 0)); c.rect(x + n // 2 - 1, y + 3, x + n // 2 + 1, y + 4, C(G, 3)); c.dot(x + n // 2 + 1, y + 4, C(G, 1))
    c.rect(4, wall + 8, w - 6, wall + 13, C('tar', 4)); c.rect(4, wall + 14, w - 6, wall + 17, C('tar', 2)); c.rect(4, wall + 13, w - 6, wall + 13, C('tar', 5)); c.rect(4, wall + 18, w - 6, wall + 18, C('tar', 0))   # the step they stand on, out of the damp
    c.rect(cx, 2, cx, 4, C(BI, 1)); c.map(cx - 2, 5, ['.ggG.', 'gFFfG', 'gFYFG', '.gGG.'], {'g': C(G, 3), 'G': C(G, 1), 'F': C('flame', 3), 'Y': C('flame', 4), 'f': C('flame', 2)}); c.glow[6:8, cx - 1:cx + 2] = C('flame', 4)
    for k, x in enumerate((6, 36, 66)):
        coffer(c, x, wall + 10, FULL[min(pile, 3)][k], 11 + k)
    if pile == 3:
        for x, y in ((33, 55), (60, 56), (93 - 8, 57)):
            sack(c, x - 4, y)
    if pile == 4:                                                             # no edge to any of the chests now, and bars to keep it from rolling
        drift(c, ((4, 17), (18, 29), (33, 22), (48, 31), (64, 22), (79, 29), (92, 17)), 58, 21)
        ingots(c, 7, 63, 3); ingots(c, 66, 63, 3); ingot(c, 45, 14)
    if pile == 5:                                                             # and no lids
        drift(c, ((3, 24), (16, 33), (30, 34), (50, 45), (66, 36), (80, 34), (94, 22)), 62, 23)
        crown(c, 15, 31)
        ingots(c, 5, 64, 3); ingots(c, 66, 64, 3); ingot(c, 45, 14); ingot(c, 46, 10)
    if pile == 6:                                                             # a hill, past the shelf, with the lamp for a moon
        drift(c, ((2, 28), (12, 36), (24, 38), (37, 50), (46, 52), (56, 50), (68, 39), (84, 35), (95, 26)), 63, 25)
        crown(c, 12, 29); cup(c, 75, 27)
        ingots(c, 4, 65, 3); ingots(c, 68, 65, 3); asleep(c, 38, 15)
    shade = Cel(w, c.h)                                                       # the bars, and what they throw on what is behind them
    top_, low = y1 - 31, y1
    for x in range(3, w - 4, 6):
        for y in range(top_ + 3, low):
            if c.a[y, x + 2]:
                nudge_(c, x + 2, y)
    for x in range(3, w - 3, 6):
        shade.rect(x, top_ + 2, x, low, C(BI, 4)); shade.rect(x + 1, top_ + 2, x + 1, low, C(BI, 1)); shade.rect(x, top_ - 1, x, top_ + 1, C(BI, 4)); shade.dot(x + 1, top_ + 1, C(BI, 1))
    for y in (top_ + 1, top_ + 15, low - 2):
        shade.rect(1, y, x1, y, C(BI, 4)); shade.rect(1, y + 1, x1, y + 1, C(BI, 2)); shade.rect(1, y + 2, x1, y + 2, C(BI, 0))
    for x in (1, x1 - 2, 36, 60):                                             # the corner posts, and the gate's
        shade.rect(x, top_ - 1, x + 2, low, C(BI, 3)); shade.rect(x, top_ - 1, x, low, C(BI, 4)); shade.rect(x + 2, top_, x + 2, low, C(BI, 1))
    shade.rect(55, top_ + 11, 61, top_ + 20, C(G, 2)); shade.rect(55, top_ + 11, 61, top_ + 11, C(G, 4)); shade.rect(55, top_ + 11, 55, top_ + 20, C(G, 4)); shade.rect(61, top_ + 12, 61, top_ + 20, C(G, 1)); shade.rect(55, top_ + 20, 61, top_ + 20, C(G, 1))
    shade.map(57, top_ + 13, ['.kk', '.kk', '.k.', '.k.'], {'k': C('tar', 0)})
    c.put(shade, 0, 0)
    c.rect(1, 2, 2, top_ - 1, C(BI, 3)); c.rect(1, 2, 1, top_ - 1, C(BI, 4)); c.rect(3, 2, 3, top_ - 1, C('tar', 1))                                # its side, from above
    return stand(c, 6, 2, flame=[cx, 7])


def nudge_(c, x, y):
    c.dot(x, y, int(shift(c.c[int(y), x], -1)))


def counter_bank(frame):
    """Oak with a slab of slate on it. The scales are level, the book is open at today, and the lamp has never been lent to anybody."""
    c, yy, xx, cx, y1 = piece(5, 1, 20)
    a, b, s = 2, 79, 21
    c.rect(a + 1, s + 5, b - 1, y1, C('oak', 2)); c.rect(a + 1, s + 5, a + 1, y1, C('oak', 4)); c.rect(b - 1, s + 5, b - 1, y1, C('oak', 0)); c.rect(a + 1, s + 5, b - 1, s + 5, C('oak', 0))
    for k, x in enumerate(range(a + 4, b - 12, 15)):                          # five panels, the middle one with the coin of the sign outside
        c.rect(x, s + 7, x + 12, y1 - 2, C(W if k % 2 == 0 else 'oak', 1)); c.rect(x, s + 7, x + 12, s + 7, C('oak', 0)); c.rect(x, s + 7, x, y1 - 2, C('oak', 0)); c.rect(x + 1, y1 - 2, x + 12, y1 - 2, C('oak', 4)); c.rect(x + 12, s + 8, x + 12, y1 - 2, C('oak', 3))
    c.map(cx - 3, s + 8, ['.gggg.', 'gYYggG', 'gYggGG', 'gggGGo', '.GGGo.'], {'Y': C(G, 4), 'g': C(G, 3), 'G': C(G, 2), 'o': C(G, 1)})
    c.rect(a + 1, y1, b - 1, y1, C('oak', 0))
    c.rect(a, s - 5, b, s + 1, C('slate', 3)); c.rect(a, s - 5, b, s - 5, C('slate', 2)); c.rect(a, s + 1, b, s + 1, C('slate', 5)); c.rect(a, s + 2, b, s + 3, C('slate', 2)); c.rect(a, s + 4, b, s + 4, C('slate', 1))
    for x, y, n in ((9, s - 3, 7), (29, s - 1, 9), (58, s - 2, 8), (70, s, 6)):
        c.rect(x, y, x + n, y, C('slate', 4))
    # ---- the scales, at her right hand
    x = 23
    c.rect(x - 4, s - 2, x + 4, s - 1, C(G, 2)); c.rect(x - 4, s - 2, x + 4, s - 2, C(G, 4)); c.rect(x - 3, s, x + 5, s, C('slate', 1)); c.rect(x, 4, x, s - 3, C(G, 4)); c.rect(x + 1, 4, x + 1, s - 3, C(G, 1)); c.map(x - 1, 1, ['.gG.', 'gYgG', '.GG.'], {'Y': C(G, 4), 'g': C(G, 3), 'G': C(G, 2)})
    c.rect(x - 7, 6, x + 8, 6, C(G, 3)); c.rect(x - 6, 7, x + 7, 7, C(G, 1))
    for p in (x - 7, x + 8):
        for y in range(8, 14):
            c.dot(p - (y - 7) // 2, y, C(G, 1)); c.dot(p + (y - 7) // 2, y, C(G, 1))
        c.rect(p - 3, 14, p + 3, 14, C(G, 4)); c.rect(p - 2, 15, p + 2, 15, C(G, 2)); c.rect(p - 1, 16, p + 1, 16, C(G, 0))
    # ---- the book
    c.rect(cx - 2, s - 5, cx + 17, s, C('madder', 1)); c.rect(cx - 1, s - 5, cx + 7, s - 1, C('plaster', 5)); c.rect(cx + 8, s - 5, cx + 16, s - 1, C('plaster', 4)); c.rect(cx + 8, s - 5, cx + 8, s - 1, C('plaster', 2))
    for y in (s - 4, s - 2):
        c.rect(cx + 1, y, cx + 5, y, C('soot', 4)); c.rect(cx + 10, y, cx + 14, y, C('soot', 4))
    c.rect(cx + 10, s, cx + 11, s + 3, C('madder', 3))
    # ---- a pile on its way to the strongroom
    for p, n in ((63, 4), (69, 2)):
        for i in range(n):
            c.rect(p, s - 1 - i, p + 4, s - 1 - i, C(G, 2 + i % 2)); c.dot(p, s - 1 - i, C(G, 3 + i % 2)); c.dot(p + 4, s - 1 - i, C(G, 1))
        c.rect(p + 1, s - 1 - n, p + 3, s - 1 - n, C(G, 4)); c.rect(p + 1, s, p + 5, s, C('slate', 1))
    # ---- the lamp under its glass
    x = 5
    c.rect(x - 2, s - 2, x + 4, s - 1, C(G, 2)); c.rect(x - 2, s - 2, x + 4, s - 2, C(G, 4)); c.rect(x, 9, x + 1, s - 3, C(G, 3)); c.rect(x + 1, 9, x + 1, s - 3, C(G, 1))
    c.rect(x - 1, 9, x + 2, 9, C('flame', 3 + frame % 2)); c.glow[9, x - 1:x + 3] = C('flame', 4 - frame % 2)
    for p0, q0, p1, q1 in ((x - 1, 4, x + 2, 5), (x - 2, 6, x + 3, 7), (x - 3, 8, x + 4, 8)):
        c.rect(p0, q0, p1, q1, C('ember', 3)); c.rect(p0, q0, p0 + 1, q1, C('flame', 2)); c.rect(p1, q0, p1, q1, C('ember', 2))
        c.glow[q0:q1 + 1, p0:p1 + 1] = C('flame', 2); c.glow[q0:q1 + 1, p0 + 1:p1] = C('flame', 3)
    c.rect(x, 3, x + 1, 3, C(G, 3))
    return c


def map_caravan(out):
    """The post's own map, bought fair: its pins taken out, and one of hers, with a blue head, at home or a good way up the road."""
    c, facts = map_roads()
    x, y = (47, 14) if out else (33, 14)
    lay(c, lambda q: q.map(x, y, ['.bbb.', 'bBwbd', 'bBbbd', 'bbbdd', '.ddd.', '..i..', '..i..'], {'b': C(W, 3), 'B': C(W, 4), 'w': C('plaster', 5), 'd': C(W, 1), 'i': C('tar', 3)}))
    return c, facts


def letter_boxes():
    """Two slots, for paper that is worth more than it weighs: what goes in on the left comes out on the right, in another town."""
    c = Cel(34, 34)
    for k, (x, ramp) in enumerate(((2, W), (18, 'madder'))):
        c.rect(x, 7, x + 13, 25, C('oak', 2)); c.rect(x, 7, x + 13, 7, C('oak', 4)); c.rect(x, 7, x, 25, C('oak', 4)); c.rect(x + 13, 8, x + 13, 25, C('oak', 0)); c.rect(x, 25, x + 13, 25, C('oak', 0))
        c.rect(x + 2, 10, x + 11, 22, C(ramp, 2)); c.rect(x + 2, 10, x + 11, 10, C(ramp, 1)); c.rect(x + 2, 10, x + 2, 22, C(ramp, 1)); c.rect(x + 3, 22, x + 11, 22, C(ramp, 3))
        c.rect(x + 3, 13, x + 10, 15, C(G, 3)); c.rect(x + 3, 13, x + 10, 13, C(G, 4)); c.rect(x + 3, 15, x + 10, 15, C(G, 1)); c.rect(x + 4, 14, x + 9, 14, C('tar', 0))
        c.map(x + 5, 18, ['gG', 'Go'], {'g': C(G, 4), 'G': C(G, 2), 'o': C(G, 1)})
        c.rect(x - 1, 5, x + 14, 6, C('oak', 3)); c.rect(x - 1, 5, x + 14, 5, C('oak', 5))
    c.map(22, 9, ['WWWWWW', 'WwwwwW', 'WWrrWW', 'wWrrWw'], {'W': C('plaster', 5), 'w': C('plaster', 3), 'r': C('madder', 3)})                     # one sticks out, sealed
    return hang(c, 2)


def runner_bank():
    """The counting house's runner, in her blue."""
    c, facts = runner()
    green = (c.c >= 0) & (c.c // 8 == RAMP['pine'])
    c.c = np.where(green, RAMP[W] * 8 + c.c % 8, c.c)
    return c, facts


def everything():
    rooms.LOOKS['bank'] = (bank_wall, bank_floor, L)
    rooms.SHELLS['bank'] = ('bank', ROOM[0], ROOM[1], [], [(ROOM[2], 6)], ROOM[2])
    return {
        'bank': rooms.shell('bank'), 'window_barred': window_barred(), 'sun_bank': sun_bank(), **{'strongroom_%d' % n: strongroom(n) for n in range(7)},
        'counter_bank': stand([counter_bank(i) for i in range(2)], 5, 1, fps=3, flame=[5, 8]), 'map_caravan_home': map_caravan(False), 'map_caravan_out': map_caravan(True),
        'letter_boxes': letter_boxes(), 'runner_bank': runner_bank(),
    }


if __name__ == '__main__':
    pack('indoors_bank', everything())
