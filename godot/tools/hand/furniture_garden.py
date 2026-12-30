"""What stands in the castle's winter garden: its glass from end to end, a round basin, orange trees in tubs, ferns, the herbs' beds.

Drawn with the rest of the furniture (furniture.py). `glasshouse`: the wall of glass, whose sky is the hour's own (GlassWall)."""
from things_shapes import *
from masonry import ashlar, grid_of
from rooms import strokes

S, IRON, OAK = 'stone', 'blackiron', 'cocoa'
BAYS = (0, 44, 88, 132, 176, 240, 284, 328, 372, 415)                         # its posts, the middle bay the widest
LEAVES = (['.3.', '343', '.32', '..1'], ['.43', '3432', '.321'], ['34.', '443', '.32', '.1.'], ['..3.', '.343', '3432', '.21.'], ['.34', '342', '21.'])
GRAPES = ['3232', '2321', '.21.', '.2..']


def _leaf(c, x, y, g, ramp='leaf', lift=0):
    """One leaf or two, no two alike, light where the day falls on them."""
    c.map(int(x), int(y), LEAVES[int(g.integers(len(LEAVES)))], {q: C(ramp, int(q) + lift) for q in '1234'}, g.random() < .5)


def _outside(c, w, deep):
    """What the panes show: a pale sky in flat bands, two clouds, the mountain a long way off, and the tops of the park's trees."""
    yy, xx = grid_of(c)
    every = yy < deep
    soft = yy + (noise(c.h, c.w, 60, 5, 9) - .5) * 9
    c.fill(every, 'ice', np.select([soft < 13, soft < 21], [3, 4], 4))
    for x, y, rx, ry in ((70, 17, 25, 4), (88, 14, 14, 5), (52, 19, 16, 3), (296, 12, 22, 4), (312, 9, 13, 4), (276, 14, 13, 3), (206, 24, 20, 3)):
        c.fill(ellipse(c.h, c.w, x, y, rx, ry) & every, 'ice', 5); c.fill(ellipse(c.h, c.w, x, y + 2, rx, ry - 1) & ~ellipse(c.h, c.w, x, y, rx, ry) & every, 'ice', 3)
    ridge = 25 - 15 * np.exp(-((xx - 208) / 21) ** 2) - 6 * np.exp(-((xx - 176) / 17) ** 2) - 7 * np.exp(-((xx - 247) / 21) ** 2) - 3 * np.exp(-((xx - 120) / 40) ** 2) - 4 * np.exp(-((xx - 340) / 46) ** 2) + (noise(c.h, c.w, 6, 9, 60) - .5) * 4
    peak = every & (yy >= ridge)
    c.fill(peak, 'slate', 4); c.fill(peak & (np.sin(xx * .7 + yy * .5) + (xx - 208) * .03 > .5), 'slate', 3)
    c.fill(peak & (yy < 16 + (noise(c.h, c.w, 4, 11, 9) - .5) * 7), 'ice', 5)
    far = every & (yy >= 30 + 2.4 * np.sin(xx / 15) + (noise(c.h, c.w, 9, 21, 60) - .5) * 5)
    c.fill(far, 'deep', 4); c.fill(far & ~move(far, 0, 1), 'deep', 5)
    g = rng(77)
    for k in range(46):                                                       # the near ones, round heads and a pine or two
        x, r = k * 9 + int(g.integers(-3, 4)), int(g.integers(5, 9))
        y = deep - int(g.integers(0, 5)) + abs(x - 208) * -.012
        if k % 7 == 3:
            for j in range(13):
                c.fill((yy == int(y) - 13 + j) & (np.abs(xx - x) <= j * .42 + (j % 3 == 2)) & every, 'deep', 2); c.fill((yy == int(y) - 13 + j) & (xx <= x) & (xx >= x - j * .42) & every, 'deep', 3)
            continue
        crown = ellipse(c.h, c.w, x, y, r, r * .8) & every
        c.fill(crown, 'deep', 2); c.fill(crown & ellipse(c.h, c.w, x - 2, y - 2, r - 1, r * .7), 'deep', 3); c.fill(crown & ellipse(c.h, c.w, x - 3, y - 3, r - 4, r * .35), 'deep', 4)


def glass_wall():
    """Glass in thin iron from end to end, on a foot of dressed stone; a vine from each side holds the wires by now."""
    from furniture import stand
    w, h, deep = 416, 48, 40
    c, yy, xx = canvas(w, h)
    _outside(c, w, deep)
    g = rng(41)
    for a, b in zip(BAYS, BAYS[1:]):                                          # no two panes of one glass, a streak of light down some
        n = 7 if b - a > 50 else 5
        for i in range(n):
            x0, x1 = a + 2 + (b - a - 2) * i // n, a + 2 + (b - a - 2) * (i + 1) // n
            for y0, y1 in ((3, 7), (8, 19), (20, 29), (30, 39)):
                pane = (xx >= x0) & (xx < x1) & (yy >= y0) & (yy <= y1)
                t = g.random()
                c.shade(pane, 1 if t < .12 else -1 if t > .87 and y0 > 3 else 0)
                if .3 < t < .42 and y0 > 7:
                    for k in range(5):
                        c.rect(x0 + 5 - k, y0 + 1 + k, x0 + 6 - k, y0 + 1 + k, C('ice', 5))
            if i:
                c.rect(x0 - 1, 3, x0 - 1, deep - 1, C(IRON, 2))
        for y in (20, 30):
            c.rect(a, y, b, y, C(IRON, 2))
        mid, half = (a + b) / 2 + .5, (b - a) / 2 - 1                         # the head of each bay, an arch, iron leaves in its corners
        rise = 9 if n == 5 else 11
        curve = 8 + rise * (1 - np.sqrt(np.clip(1 - ((xx - mid) / half) ** 2, 0, 1)))
        c.fill((np.abs(xx - mid) <= half) & (yy >= 8) & (yy >= curve - .6) & (yy < curve + 1.4), IRON, 1)
        c.fill((np.abs(xx - mid) <= half) & (yy >= 8) & (yy >= curve - 1.6) & (yy < curve - .6), IRON, 3)
        for x, side in ((a + 4, 1), (b - 5, -1)):
            c.map(x - 1, 9, ['3.3', '.2.', '3.2'], {'3': C(IRON, 3), '2': C(IRON, 2)}, side < 0)
    if True:                                                                  # the middle bay's fan
        for deg in (30, 60, 90, 120, 150):
            c.line(208, 19, 208 + 24 * np.cos(np.radians(deg)), 19 - 9 * np.sin(np.radians(deg)), C(IRON, 2))
        c.fill(ellipse(h, w, 208, 19, 5, 3) & (yy <= 19), IRON, 2); c.fill(ellipse(h, w, 208, 19, 3, 2) & (yy <= 19), 'gilt', 2)
    for y, t in ((0, 1), (1, 4), (2, 2), (7, 3), (8, 1)):                      # the ridge and the rail under it
        c.rect(0, y, w - 1, y, C(IRON, t))
    for x in BAYS:
        x = min(x, w - 3)
        c.rect(x, 1, x + 2, deep, C(IRON, 2)); c.rect(x, 1, x, deep, C(IRON, 4)); c.rect(x + 2, 1, x + 2, deep, C(IRON, 0))
        c.rect(x - 1, 18, x + 3, 19, C(IRON, 3)); c.rect(x - 1, 19, x + 3, 19, C(IRON, 1)); c.dot(x + 1, 18, C('gilt', 2))
    ashlar(c, 0, deep, w - 1, h - 1, 43, 3, 8, 23)
    c.rect(0, deep, w - 1, deep, C(S, 5)); c.rect(0, deep + 1, w - 1, deep + 1, C(S, 4)); c.rect(0, deep + 2, w - 1, deep + 2, C(S, 1)); c.rect(0, h - 1, w - 1, h - 1, C(S, 0))
    for k in range(26):                                                       # damp, and what likes it
        x, y = int(g.integers(2, w - 8)), int(g.integers(deep + 3, h - 2))
        c.rect(x, y, x + int(g.integers(1, 5)), y, C('moss', 3)); c.rect(x + 1, y + 1, x + int(g.integers(1, 4)), y + 1, C('moss', 2))
    for root, way in ((46, 1), (370, -1)):                                    # the vines
        for k, (dx, y0) in enumerate(((0, h - 2), (3, h - 2))):
            x = root + dx
            for y in range(h - 2, 6, -1):
                x += (y % 9 == k * 4) * (1 if (y // 9) % 2 else -1)
                c.rect(x, y, x + (k == 0), y, C('cocoa', 3 - k)); c.dot(x + (k == 0), y, C('cocoa', 1))
        for k in range(150):                                                  # thick at the head of the post, thin where the wires end
            q = g.random() ** 1.7
            x = root + way * (q * 118 - 24)
            droop = (1 - q) * 11 * g.random() + 3 * abs(np.sin(x / 13.0))
            if q < .16 and g.random() < .6:
                droop += g.random() * 26
            _leaf(c, x, 1 + droop, g, lift=-1 if g.random() < .5 else 0)
        for x, y in ((24, 13), (47, 12), (78, 10)):
            c.map(root + way * x, y, GRAPES, {q: C('shroud', int(q)) for q in '123'})
    glass = c.c // 8 == RAMP['ice']
    c.glow = np.where(glass & (yy > 13) & (yy < 18) & (np.abs(xx - 262 + (yy - 15) * 9) < 26) & (noise(h, w, 4, 71, 9) > .5), C('ice', 3), c.glow)   # a rag of cloud with the moon behind it
    moon = ellipse(h, w, 264, 13, 5.4, 5.4)
    c.glow = np.where(moon & glass, np.where(ellipse(h, w, 262.6, 12.2, 4.6, 4.9), C('pallor', 5), C('pallor', 4)), c.glow)
    c.glow = np.where(ellipse(h, w, 262, 14, 1.4, 1) & moon & glass | ellipse(h, w, 265, 11, 1, .8) & moon & glass, C('pallor', 4), c.glow)
    far = rng(303)
    for k in range(70):                                                       # stars, thinner toward the mountain, a few of them large
        x, y = int(far.integers(4, w - 4)), int(3 + far.random() ** 1.5 * 22)
        if not glass[y, x] or np.hypot(x - 264, y - 13) < 11:
            continue
        c.glow[y, x] = C('ice', 5 if k % 3 else 4)
        if k % 9 == 0:
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                if glass[y + dy, x + dx]:
                    c.glow[y + dy, x + dx] = C('ice', 2)
    n = Cel(w + 2, h + 2)
    n.put(c, 1, 1)
    return n, {'foot': [n.w // 2, n.h - 1], 'cells': [26, 0], 'hung': True, 'panes': [1, 1, w, deep], 'glasshouse': list(BAYS)}


def basin_round(frame):
    """The round basin, a bowl on a stem in it, and one thread of water that has been falling since the masons left."""
    from furniture import piece
    c, yy, xx, cx, y1 = piece(6, 3, 24)
    my, rx, ry = y1 - 29, 45.7, 19.7
    outer = ellipse(c.h, c.w, cx, my, rx, ry)
    side = (move(outer, 0, 8) | move(outer, 0, 4)) & ~outer
    turn = (xx - cx) / rx
    c.fill(side, S, np.select([turn < -.7, turn < -.1, turn < .5, turn < .82], [3, 3, 2, 1], 0)); c.fill(side & move(outer, 0, 1), S, 0); c.fill(side & move(outer, 0, 3) & ~move(outer, 0, 1), S, np.where(turn < .1, 3, 1))
    for k in range(-8, 9):                                                    # it was laid in blocks
        x = int(cx + rx * np.sin(k * .19 + .05))
        c.fill(side & (xx == x) & ~move(outer, 0, 3), S, 1 if k < 3 else 0)
    c.fill(outer, S, 4); c.fill(outer & ~move(outer, 1, 1), S, 5); c.fill(outer & ~move(outer, -1, -1), S, 3)
    inner = ellipse(c.h, c.w, cx, my, rx - 6, ry - 4.4)
    for deg in range(8, 360, 23):                                             # the joints of its rim
        a = np.radians(deg)
        c.line(cx + (rx - 5) * np.cos(a), my - (ry - 3.6) * np.sin(a), cx + (rx - 1) * np.cos(a), my - (ry - .8) * np.sin(a), C(S, 2))
    c.fill(inner, S, 1); c.fill(inner & (xx > cx) & (yy > my), S, 2)
    water = inner & move(inner, 0, 3)
    c.fill(water, 'pool', 2); c.fill(water & ~move(water, 0, 4), 'pool', 1); c.fill(water & ~move(water, 0, 2), 'pool', 0)
    wave = np.round(1.6 * np.sin(yy * .95 + frame * np.pi / 4)).astype(int)
    for x, half in ((-30, 3), (-19, 3), (-8, 2), (9, 2), (18, 3), (29, 3)):    # the panes, lying in it
        c.fill(water & (np.abs(xx - cx - x - wave) <= half) & (yy % 3 != 1) & (yy > my - 11) & (yy < my + 12 - abs(x) * .2), 'pool', 4 if x < 12 else 3)
    for k, (x, y) in enumerate(((-9, 11), (-5, 13), (6, 12))):                 # three coins at the bottom; one of them winks now and then
        c.map(cx + x, my + y, ['98', '87'], {'9': C('gilt', 4 if frame % 8 == k * 3 else 3), '8': C('gilt', 2), '7': C('gilt', 1)})
    r = (frame % 8) / 8
    for q in (r, (r + .5) % 1):                                               # the rings of what falls
        d = np.hypot((xx - cx) / 2.3, yy - my - 4)
        c.fill(water & (np.abs(d - 3 - q * 9) < .55 - q * .15), 'pool', 5 if q < .6 else 4)
    for x, y, f in ((-24, 5, 0), (-17, 9, 1), (23, 8, 0)):                     # lilies
        pad = ellipse(c.h, c.w, cx + x, my + y, 5.2, 2.3) & ~((xx > cx + x) & (np.abs(yy - my - y) < .6))
        c.fill(move(pad, 0, 1) & water, 'pool', 0); c.fill(pad, 'leaf', 3); c.fill(pad & (xx + yy < cx + x + my + y - 1), 'leaf', 4); c.fill(pad & ~move(pad, 0, -1), 'leaf', 2)
    c.map(cx - 26, my + 1, ['..5..', '.545.', '54g45', '.333.'], {'5': C('petal', 4), '4': C('petal', 3), '3': C('petal', 1), 'g': C('gilt', 3)})
    c.map(cx + 11, my + 5 - (frame % 8 in (3, 4)), ['.oo..', 'oOOo.', '.oo.o'] if frame % 8 < 4 else ['.oo..', 'oOOoo', '.oo..'], {'o': C('hair', 1), 'O': C('hair', 2)})   # and somebody who lives there
    stem = (np.abs(xx - cx) <= 2.6 + 2.6 * np.clip((yy - my - 1) / 5, 0, 1) ** 2) & (yy > my - 20) & (yy <= my + 5)
    c.fill(stem, S, np.select([xx < cx - 1, xx < cx + 1.5], [4, 3], 1)); c.fill(stem & (yy == my - 8), S, 1); c.fill(stem & (yy == my - 9), S, 4)
    bowl = ellipse(c.h, c.w, cx, my - 22, 14.5, 4)
    under = ellipse(c.h, c.w, cx, my - 21, 14, 7) & (yy > my - 21)
    c.fill(under, S, np.select([xx < cx - 8, xx < cx + 4, xx < cx + 9], [4, 3, 2], 1)); c.fill(under & ~move(under, 0, -1), S, 1)
    c.fill(bowl, S, 4); c.fill(bowl & ~move(bowl, 0, 1), S, 5); hole = ellipse(c.h, c.w, cx, my - 22, 12, 2.6)
    c.fill(hole, 'pool', 3); c.fill(hole & ~move(hole, 0, 1), 'pool', 1); c.rect(cx - 8 + frame % 3, my - 22, cx - 3 + frame % 3, my - 22, C('pool', 5))
    c.rect(cx - 1, my - 29, cx + 1, my - 23, C('oldcopper', 3)); c.rect(cx - 1, my - 29, cx - 1, my - 23, C('oldcopper', 4)); c.map(cx - 2, my - 31, ['.44.', '4332', '.32.'], {q: C('oldcopper', int(q)) for q in '234'})
    for x, y0, y2 in ((cx - 13, my - 19, my + 1), (cx + 12, my - 19, my + 2), (cx + 3, my - 16, my + 8)):   # it spills over at three places
        for y in range(y0, y2):
            if (y - frame) % 4:
                c.dot(x, y, C('pool', 5 if (y - frame) % 4 == 1 else 4))
        c.rect(x - 1, y2, x + 1, y2, C('pool', 5))
    return c


def _crown(c, cx, cy, r, seed, squash=.94):
    """A clipped head of dark glossy leaves: clumps from the shade up to the light, a few leaves that shine."""
    g = rng(seed)
    clumps = [(cx + np.cos(a) * r * .55, cy + np.sin(a) * r * .5 * squash, r * .52) for a in np.linspace(.4, 6.7, 8)[:-1]] + [(cx, cy, r * .62)]
    clumps.sort(key=lambda q: -(q[0] + q[1]))
    yy, xx = grid_of(c)
    for x, y, k in clumps:
        rag = k + (noise(c.h, c.w, 3, int(x * 7 + y)) - .5) * 2.6
        m = np.hypot(xx - x, (yy - y) / squash) < rag
        lit = np.hypot(xx - x + k * .35, (yy - y) / squash + k * .4)
        c.fill(m, 'leaf', np.select([lit < k * .55, lit < k * .98], [3, 2], 1))
    m = c.c // 8 == RAMP['leaf']
    for _ in range(int(r * 2.2)):
        x, y = int(cx + g.normal(-r * .2, r * .42)), int(cy + g.normal(-r * .22, r * .42))
        if 0 < y < c.h - 2 and 0 < x < c.w - 3 and m[y, x] and m[y + 1, x + 1]:
            c.map(x, y, ['44', '.3'] if g.random() < .5 else ['.4', '43'], {'4': C('leaf', 4), '3': C('leaf', 3)})


ORANGE = {'4': C('hair', 4), '3': C('hair', 3), '2': C('hair', 2), '1': C('hair', 1)}


def orange_tree(kind):
    """An orange tree in its tub of oak, one ring of iron on it for every winter it was carried in. It is never alone: something is in flower while the rest is ripe."""
    from furniture import piece, stand
    tall = (46, 39)[kind]
    c, yy, xx, cx, y1 = piece(2, 1, tall, 4)
    r, cy = (17, 15)[kind], (19, 17)[kind]
    rod(c, [(cx, y1 - 13), (cx - 1 + kind * 2, y1 - 22), (cx, cy + 6)], 1.2, OAK, 3); rod(c, [(cx, cy + 10), (cx - 6, cy + 1)], .7, OAK, 2); rod(c, [(cx, cy + 9), (cx + 6, cy)], .7, OAK, 1)
    _crown(c, cx, cy, r, 5 + kind)
    for x, y in (((-9, -6), (3, -10), (-3, 1), (9, -2), (-12, 4), (5, 8), (-6, 10)), ((-7, -7), (6, -5), (0, 2), (-10, 3), (8, 6)))[kind]:
        c.map(cx + x - 1, cy + y - 1, ['.33.', '3432', '2322', '.21.'], ORANGE); c.dot(cx + x + 1, cy + y - 2, C('leaf', 1))
    for x, y in (((-14, -2), (8, -9), (1, 6), (12, 5)), ((-3, -11), (10, 0), (-6, 8)))[kind]:
        c.map(cx + x, cy + y, ['.5', '54', '.5'], {'5': C('petal', 4), '4': C('gilt', 3)})
    x0, x1, y0 = cx - 11, cx + 10, y1 - 14                                    # the tub
    for x in (x0, x1 - 2):
        c.rect(x, y1 - 1, x + 2, y1, C(OAK, 0))
    c.rect(x0, y0, x1, y1 - 2, C('oak', 3)); c.rect(x0 + 3, y0 + 2, x1 - 3, y1 - 3, C('oak', 2)); strokes(c, x0 + 3, y0 + 2, x1 - 3, y1 - 3, 9 + kind, 18, (4, 10), .3)
    for x in (x0 + 7, x0 + 14):
        c.rect(x, y0 + 2, x, y1 - 3, C('oak', 1))
    c.rect(x0, y0, x0, y1 - 2, C('oak', 4)); c.rect(x1, y0, x1, y1 - 2, C('oak', 1)); c.rect(x0, y1 - 2, x1, y1 - 2, C('oak', 0))
    c.rect(x0 - 1, y0 - 1, x1 + 1, y0, C('oak', 4)); c.rect(x0 - 1, y0 - 1, x1 + 1, y0 - 1, C('oak', 5)); c.rect(x0 + 2, y0 - 1, x1 - 2, y0 - 1, C('soil', 1)); c.rect(x0 - 1, y0 + 1, x1 + 1, y0 + 1, C('oak', 1))
    for y in (y0 + 4, y1 - 5):
        c.rect(x0, y, x1, y, C(IRON, 2)); c.rect(x0, y, x0 + 8, y, C(IRON, 3)); c.dot(x0 + 1, y, C(IRON, 4)); c.dot(x1 - 1, y, C(IRON, 1))
    for x in (x0 - 1, x1 - 1):
        c.map(x, y0 - 4, ['.9.', '987', '.7.'], {'9': C('gilt', 3), '8': C('gilt', 2), '7': C('gilt', 1)})
    if kind == 0:
        c.map(cx + 8, y1 - 3, ['.33.', '3432', '2322', '.21.'], ORANGE)       # one that came down by itself
    return stand(c, 2, 1)


def _frond(c, x, y, way, long, rise, ramp, t, wide=2.4):
    """An arching frond, leaflets both sides, its tip over the edge of the pot."""
    n = int(long * 1.6)
    for i in range(n + 1):
        k = i / n
        a, b = x + way * long * k, y - rise * np.sin(k * 2.35) * (1 - k * .18)
        half = wide * np.sin(np.pi * min(1, .12 + k * .95)) + .4
        for side in (-1, 1):
            for j in range(1, int(round(half)) + 1):
                if (i + j) % 2 == 0:
                    c.dot(round(a - way * j * .4), round(b + side * j), C(ramp, t + (side < 0) - (k < .2)))
        c.dot(round(a), round(b), C(ramp, max(0, t - 1 + (k > .7))))


def fern(kind):
    """A fern that liked it here at once; its pot has moss on the side that sees no sun."""
    from furniture import piece, stand
    c, yy, xx, cx, y1 = piece(1, 1, 20 - kind * 5, 8)
    y = y1 - 9
    for way, long, rise, t in (((-1, 13, 14, 1), (1, 13, 15, 1), (-1, 8, 19, 2), (1, 8, 20, 2), (1, 3, 21, 2), (-1, 15, 8, 2), (1, 15, 8, 2), (-1, 11, 11, 3), (1, 10, 12, 3), (-1, 4, 16, 3), (1, 13, 4, 3), (-1, 12, 3, 3)),
                               ((-1, 13, 9, 1), (1, 13, 10, 1), (-1, 7, 14, 2), (1, 6, 14, 2), (-1, 15, 5, 2), (1, 14, 5, 2), (-1, 9, 8, 3), (1, 9, 8, 3), (1, 3, 12, 3)))[kind]:
        _frond(c, cx, y, way, long, rise, 'leaf', t, 2.6)
    pot = (yy >= y1 - 9) & (yy <= y1) & (np.abs(xx - cx + .5) <= 6.6 - (yy - y1 + 9) * .22)
    c.fill(pot, 'rust', np.select([xx < cx - 4, xx < cx + 1, xx < cx + 4], [4, 3, 2], 1)); c.fill(pot & (yy == y1), 'rust', 0)
    c.rect(cx - 7, y1 - 10, cx + 6, y1 - 8, C('rust', 3)); c.rect(cx - 7, y1 - 10, cx + 5, y1 - 10, C('rust', 4)); c.rect(cx - 7, y1 - 8, cx + 6, y1 - 8, C('rust', 1)); c.rect(cx + 4, y1 - 10, cx + 6, y1 - 9, C('rust', 2))
    for x, k in ((cx + 2, 4), (cx + 4, 2), (cx - 5, 1)):
        c.rect(x, y1 - k, x + 1, y1 - 1, C('moss', 3)); c.dot(x, y1 - k, C('moss', 4))
    for way in (-1, 1):                                                       # two of them hang in front of it
        _frond(c, cx + way * 2, y1 - 9, way, 9, 1.5, 'leaf', 4 if way < 0 else 3, 1.6)
    return stand(c, 1, 1)


def _blade(c, pts, half, ramp='leaf', t=3):
    """A great leaf along `pts`: its rib light, the side to the sky a tone over the other, torn here and there."""
    n = 40
    P0, P1, P2 = [np.array(p, float) for p in pts]
    for i in range(n + 1):
        k = i / n
        p = P0 * (1 - k) ** 2 + 2 * P1 * k * (1 - k) + P2 * k * k
        d = 2 * (P1 - P0) * (1 - k) + 2 * (P2 - P1) * k
        d = d / max(.01, np.hypot(*d))
        w = half * np.sin(np.pi * min(1, .08 + k * .92)) ** .75
        for s in np.arange(-w, w + .01, .5):
            if i % 9 == 4 and abs(s) > w * .55:
                continue
            x, y = p[0] - d[1] * s, p[1] + d[0] * s
            up = (-d[1] * s * .6 + d[0] * s) < 0
            c.dot(round(x), round(y), C(ramp, t + (1 if up else -1)))
    for i in range(n + 1):
        k = i / n
        p = P0 * (1 - k) ** 2 + 2 * P1 * k * (1 - k) + P2 * k * k
        c.dot(round(p[0]), round(p[1]), C(ramp, t + 2 if k > .1 else t))


def broadleaf():
    """It came as a leaf in a sailor's hat. Nobody has told it that it will meet the roof."""
    from furniture import piece, stand
    c, yy, xx, cx, y1 = piece(2, 1, 48, 6)
    y = y1 - 12
    for pts, half, t in ((((cx, y), (cx + 4, 20), (cx + 17, 13)), 4.6, 2), (((cx, y), (cx - 5, 16), (cx - 17, 10)), 4.8, 2), (((cx, y), (cx + 1, 14), (cx - 3, 3)), 4.4, 2), (((cx, y), (cx + 11, 27), (cx + 20, 34)), 4.6, 3),
                          (((cx, y), (cx - 10, 24), (cx - 20, 33)), 4.8, 3), (((cx, y), (cx + 3, 26), (cx + 10, 22)), 3.6, 3), (((cx, y), (cx - 3, 31), (cx - 9, 27)), 3.2, 3)):
        _blade(c, pts, half, 'leaf', t)
    pot = (yy >= y1 - 12) & (yy <= y1) & (np.abs(xx - cx + .5) <= 9 * np.sqrt(np.clip(1 - ((yy - y1 + 7) / 10) ** 2, 0, 1)) + .5)
    c.fill(pot, 'tar', np.select([xx < cx - 5, xx < cx + 1, xx < cx + 5], [4, 3, 2], 1)); c.fill(pot & ((yy == y1 - 8) | (yy == y1 - 4)), 'tar', np.where(xx < cx, 2, 1)); c.fill(pot & (yy == y1), 'tar', 0)
    c.fill(pot & (yy > y1 - 8) & (yy < y1 - 4) & ((xx + yy) % 6 < 2), 'ivory', 3)
    c.rect(cx - 8, y1 - 13, cx + 7, y1 - 12, C('tar', 4)); c.rect(cx - 8, y1 - 11, cx + 7, y1 - 11, C('tar', 1)); c.rect(cx - 6, y1 - 13, cx + 5, y1 - 13, C('soil', 1))
    return stand(c, 2, 1)


SOWN = {  # what grows in each of the bed's three squares: how, ramp, tone, height, its flower or none; a row at the back, one before it
    0: ((('spire', 'moss', 3, 9, ('gloom', 4)), ('dome', 'khaki', 3, 4, None))), 1: ((('blade', 'leaf', 3, 7, ('petal', 2)), ('dome', 'leaf', 2, 4, ('gilt', 3)))), 2: ((('fern', 'leaf', 3, 10, ('gilt', 3)), ('dome', 'moss', 3, 4, ('ivory', 4))))}


def herb_square(step):
    """Three squares of the best soil of the valley in a kerb of the castle's stone. Bare, it is raked, and one stick has a label."""
    from furniture import piece, stand, grown
    c, yy, xx, cx, y1 = piece(6, 2, 4)
    x0, x1, y0, front = 2, 95, 5, y1 - 7
    c.rect(x0, y0, x1, front, C(S, 4)); c.rect(x0, y0, x1, y0, C(S, 5)); c.rect(x0, y0, x0, front, C(S, 5)); c.rect(x1, y0 + 1, x1, front, C(S, 2))
    ashlar(c, x0, front + 1, x1, y1, 63, 2, 7, 19); c.rect(x0, front, x1, front, C(S, 5)); c.rect(x0, front + 1, x1, front + 1, C(S, 1)); c.rect(x0, y1, x1, y1, C(S, 0)); c.shade((xx > 80) & (yy > front), -1)
    g = rng(17)
    for k in range(3):
        a, b = x0 + 3 + k * 31, x0 + 30 + k * 31
        bed = (xx >= a) & (xx <= b) & (yy >= y0 + 3) & (yy <= front - 2)
        c.fill(bed, 'soil', 2)
        for j, y in enumerate(range(y0 + 7, front - 2, 5)):                   # raked, by somebody who was thinking of something else
            furrow = np.round(y + 1.2 * np.sin(xx / 8.0 + j * 1.9 + k))
            c.fill(bed & (yy == furrow), 'soil', 1); c.fill(bed & (yy == furrow - 1), 'soil', 3)
        c.rect(a, y0 + 3, b, y0 + 4, C('soil', 0)); c.rect(a, y0 + 3, a, front - 2, C('soil', 0)); c.rect(b + 1, y0 + 2, b + 1, front - 2, C(S, 3)); c.rect(a - 1, front - 1, b + 1, front - 1, C(S, 5))
        if step == 0 or (step == 1 and k == 1):
            continue
        for row, y in enumerate((y0 + 11, y0 + 16, y0 + 22)):
            how = SOWN[k][0 if row == 0 or (row == 1 and k != 1) else 1]
            wide = 4 if how[0] != 'dome' else 6
            for x in range(a + 3 + row % 2 * 2, b - 4, wide + (step == 1) * 3):
                grown(c, x + int(g.integers(0, 2)), y + int(g.integers(0, 2)), how[0], how[1], how[2] - (row == 0), max(3, how[3] - (step == 1) * 3), how[4] if step > 1 else None, g)
    if step == 0:                                                             # three pots on the kerb waiting for whoever comes, and the rake
        for x, t in ((8, 0), (18, 0), (71, 1)):
            c.map(x, front - 6 + t, ['4333332', '3322221', '.33322.', '.33221.', '.33221.', '.2221..'], {q: C('rust', int(q)) for q in '1234'}); c.rect(x + 1, front - 6 + t, x + 5, front - 6 + t, C('soil', 0))
        lay(c, lambda n: (rod(n, [(58, y0 + 5), (90, front + 2)], .6, 'hide', 4), n.map(52, y0 + 1, ['b..b..b..b', 'cbbcbbcbbc', '.dcccccd..'], key(blackiron='abcde'))))
    x = 45 if step < 2 else 47                                                # the label
    c.rect(x, front - 15, x, front - 6, C('hide', 3)); c.map(x - 4, front - 21, ['555555554', '5q5qq5q54', '544444443', '333333332'], {**{t: C('ivory', int(t) - 1) for t in '2345'}, 'q': C('ivory', 1)})
    return stand(c, 6, 2)


def drying_frame():
    """Ash poles and two rails: sage, yarrow, rue, all head down, and a hook for the one that ran out."""
    from furniture import piece, stand, bunch
    c, yy, xx, cx, y1 = piece(3, 1, 26)
    for x in (4, 43):
        c.rect(x - 2, y1 - 1, x + 4, y1, C(OAK, 2)); c.rect(x - 2, y1 - 1, x + 4, y1 - 1, C(OAK, 4)); post(c, x, 3, y1 - 2, (4, 3, 1), 'hide')
        c.map(x, 1, ['.4.', '432'], {q: C('hide', int(q)) for q in '234'})
    c.rect(1, 5, 48, 6, C('hide', 3)); c.rect(1, 5, 48, 5, C('hide', 5)); c.rect(1, 7, 48, 7, C('hide', 0))
    for i, (ramp, t, n) in enumerate((('moss', 3, 12), ('khaki', 3, 10), ('gloom', 3, 13), ('moss', 4, 11), ('rust', 3, 9), ('khaki', 4, 12))):
        if i != 4:
            lay(c, lambda k: bunch(k, 9 + i * 6, 8, ramp, t, n))
    c.map(33, 8, ['.d', '.d', 'c.', '.c'], key(blackiron='abcde'))
    c.rect(5, y1 - 9, 44, y1 - 8, C('hide', 3)); c.rect(5, y1 - 9, 44, y1 - 9, C('hide', 4)); c.rect(5, y1 - 7, 44, y1 - 7, C('hide', 1))
    for x, ramp in ((9, 'rust'), (17, 'tar'), (34, 'rust')):
        lay(c, lambda k: k.map(x, y1 - 15, ['.4432.', '433321', '433221', '433221', '.3221.'], {q: C(ramp, int(q)) for q in '1234'}))
    lay(c, lambda k: k.map(24, y1 - 13, ['.4.4.4.', '4343432', '3232321', '.23221.'], {q: C('thatch', int(q)) for q in '1234'}))
    return stand(c, 3, 1)


def garden_seat():
    """A stone seat, warm by eleven; half an orange on it, and a book left open on its face."""
    from furniture import piece, stand
    c, yy, xx, cx, y1 = piece(3, 1, 4)
    for x in (6, 37):
        c.map(x - 1, y1 - 9, ['44433331', '.433321.', '.43321..', '.43321..', '.433321.', '44333321', '43333221', '22222110'], {q: C(S, int(q)) for q in '01234'})
    c.rect(2, y1 - 15, 47, y1 - 10, C(S, 4)); c.rect(2, y1 - 15, 47, y1 - 15, C(S, 5)); c.rect(2, y1 - 15, 2, y1 - 10, C(S, 5)); strokes(c, 3, y1 - 14, 46, y1 - 12, 8, 26, (4, 10), .4)
    c.rect(2, y1 - 11, 47, y1 - 9, C(S, 2)); c.rect(2, y1 - 11, 47, y1 - 11, C(S, 3)); c.rect(2, y1 - 9, 47, y1 - 9, C(S, 0)); c.rect(47, y1 - 14, 47, y1 - 9, C(S, 1))
    for x, n in ((3, 5), (41, 4)):
        c.rect(x, y1 - 9, x + n, y1 - 9, C('moss', 3)); c.rect(x + 1, y1 - 10, x + n - 1, y1 - 10, C('moss', 4))
    lay(c, lambda n: n.map(12, y1 - 17, ['...uvw....', '.uvvvwwx..', 'uvvvwwxxxu', 'tttttttttt'], {'u': C('woad', 1), 'v': C('woad', 2), 'w': C('woad', 3), 'x': C('woad', 2), 't': C('ivory', 3)}))
    lay(c, lambda n: n.map(31, y1 - 16, ['.3332.', '345542', '244431', '.2211.'], {**ORANGE, '5': C('gilt', 4)})); c.map(38, y1 - 13, ['33.', '.23', '.2.'], ORANGE)
    return stand(c, 3, 1)


def crook_lamp(frame):
    """An iron crook set in the flags, a lantern on the end of it for the late round with the can."""
    from furniture import piece, candle
    c, yy, xx, cx, y1 = piece(1, 1, 32, 3)
    c.fill(ellipse(c.h, c.w, cx - 4, y1 - 1.5, 4.5, 2), S, 3); c.fill(ellipse(c.h, c.w, cx - 4, y1 - 1.5, 4.5, 2) & (yy == y1), S, 1); c.rect(cx - 7, y1 - 3, cx - 3, y1 - 3, C(S, 4))
    q = [(cx - 4, y1 - 2), (cx - 4, 9), (cx - 3, 5), (cx, 3), (cx + 3, 4), (cx + 4, 7)]
    for (a, b), (d, e) in zip(q, q[1:]):
        c.line(a, b, d, e, C(IRON, 3)); c.line(a + 1, b, d + 1, e, C(IRON, 1))
    c.rect(cx - 4, 12, cx - 4, y1 - 6, C(IRON, 4)); c.map(cx - 8, y1 - 22, ['.dd.', 'd..d', '...d', '.dd.'], key(blackiron='abcde'))
    x, y = cx + 1, 8
    c.map(x, y, ['...c...', '..ddc..', '.dddcb.', 'dddccbb', 'c.....b', 'c.....b', 'c.....b', 'c.....b', 'c.....b', 'c.....b', 'dddccbb', '.ccbbb.'], key(blackiron='abcde'))
    for j in range(6):
        for i in range(5):
            c.dot(x + 1 + i, y + 4 + j, C('plaster', 4 if i < 2 else 3))
    f = candle(c, x + 3, y + 9, 2, frame)
    for a, b in ((1, 5), (1, 8), (5, 6), (5, 7), (2, 9)):
        c.glow[y + b, x + a] = C('flame', 1)
    return c, f


def potting_table():
    """Where it all begins: three seedlings, a ball of twine, a straw hat, and the pots nobody has broken yet."""
    from furniture import piece, stand, top, leg
    c, yy, xx, cx, y1 = piece(3, 1, 10)
    for x in (4, 42):
        leg(c, x, y1 - 14, y1, 3, OAK, 2)
    c.rect(5, y1 - 4, 43, y1 - 3, C(OAK, 3)); c.rect(5, y1 - 4, 43, y1 - 4, C(OAK, 4)); c.rect(5, y1 - 2, 43, y1 - 2, C(OAK, 0))
    pot = ['4333332', '3322221', '.33322.', '.33221.', '.2221..']
    for x, y in ((10, y1 - 9), (18, y1 - 9), (14, y1 - 12), (30, y1 - 9)):
        lay(c, lambda n: n.map(x, y, pot, {q: C('rust', int(q)) for q in '1234'}))
    top(c, 2, y1 - 20, 47, y1 - 16, 31, 2, OAK, 3)
    for x, n in ((7, 5), (15, 7), (23, 4)):                                   # by the light they grow a finger a week
        lay(c, lambda k: k.map(x, y1 - 21, ['43332', '33221', '.321.'], {q: C('rust', int(q)) for q in '1234'}))
        c.line(x + 2, y1 - 22, x + 2 - (n > 6), y1 - 21 - n, C('leaf', 3)); c.map(x, y1 - 23 - n, ['4..4.', '.4343', '..3..'], {'4': C('leaf', 5), '3': C('leaf', 4)})
    lay(c, lambda n: n.map(30, y1 - 21, ['.55.', '5454', '4543', '.33.'], {'5': C('thatch', 5), '4': C('thatch', 4), '3': C('thatch', 2)}))
    lay(c, lambda n: n.map(36, y1 - 23, ['...4443...', '..444332..', '..rrrrrq..', '4444333332', '.33333222.'], {**{q: C('thatch', int(q)) for q in '234'}, 'r': C('wine', 3), 'q': C('wine', 2)}))
    return stand(c, 3, 1)


def watering_can():
    from furniture import stand
    c = Cel(18, 16)
    c.map(1, 1, ['......33.........', '.....3..3........', '....3....3.......', '...4444443....34.', '...4322221...34..', '...4332221..32...', '3..4332221.32....', '.334332221321....', '..34332221.......', '...4332221.......', '...4332211.......', '...3322211.......', '....11111........'], {q: C('copper', int(q)) for q in '1234'}, True)
    return stand(c, 1, 1)


def lemon_pot():
    """The small one: three lemons, and it is very proud of them."""
    from furniture import piece, stand
    c, yy, xx, cx, y1 = piece(1, 1, 26, 4)
    rod(c, [(cx, y1 - 9), (cx, 14)], .8, OAK, 3)
    _crown(c, cx, 12, 10.5, 31)
    for x, y in ((-5, -2), (3, -5), (4, 4)):
        c.map(cx + x - 1, 12 + y - 1, ['.55', '554', '543', '.3.'], {'5': C('straw', 4), '4': C('straw', 3), '3': C('straw', 2)}); c.dot(cx + x + 1, 12 + y - 2, C('leaf', 1))
    body = (yy >= y1 - 10) & (yy <= y1) & (np.abs(xx - cx + .5) <= 7 - (yy - y1 + 10) * .2)
    c.fill(body, 'rust', np.select([xx < cx - 4, xx < cx + 1, xx < cx + 4], [4, 3, 2], 1)); c.fill(body & (yy == y1), 'rust', 0); c.fill(body & (yy == y1 - 5), 'rust', np.where(xx < cx, 2, 1))
    c.rect(cx - 8, y1 - 11, cx + 7, y1 - 9, C('rust', 3)); c.rect(cx - 8, y1 - 11, cx + 5, y1 - 11, C('rust', 4)); c.rect(cx - 8, y1 - 9, cx + 7, y1 - 9, C('rust', 1)); c.rect(cx - 5, y1 - 11, cx + 4, y1 - 11, C('soil', 1))
    return stand(c, 1, 1)


def cauldron_arbour(frame):
    """An iron arbour the vine took over in one spring; under it a cauldron, two shelves of jars, and a smell nobody asks about."""
    from furniture import piece, coals, jar
    c, yy, xx, cx, y1 = piece(4, 1, 46, 2)
    for x in (4, cx * 2 - 6):
        c.rect(x, 14, x + 1, y1, C(IRON, 3)); c.rect(x + 1, 14, x + 1, y1, C(IRON, 1)); c.rect(x - 1, y1 - 1, x + 2, y1, C(IRON, 2))
    curve = [(4 + (cx * 2 - 10) * k / 24, 15 - 11 * np.sin(np.pi * k / 24)) for k in range(25)]
    for (a, b), (d, e) in zip(curve, curve[1:]):
        c.line(a, b, d, e, C(IRON, 3)); c.line(a, b + 1, d, e + 1, C(IRON, 1))
    for y, x0, x1 in ((y1 - 22, 6, 22), (y1 - 9, 6, 22)):                      # the jars, on two boards between the irons
        c.rect(x0, y, x1, y + 1, C(OAK, 3)); c.rect(x0, y, x1, y, C(OAK, 4)); c.rect(x0, y + 2, x1, y + 2, C(OAK, 0))
    c.rect(22, y1 - 24, 23, y1, C(OAK, 2)); c.rect(22, y1 - 24, 22, y1, C(OAK, 4))
    for x, y, ramp, t, w, h in ((7, y1 - 23, 'moss', 2, 5, 8), (13, y1 - 23, 'wine', 2, 4, 6), (18, y1 - 23, 'tar', 2, 4, 9), (7, y1 - 10, 'gilt', 1, 5, 7), (13, y1 - 10, 'gloom', 2, 5, 9), (19, y1 - 10, 'rust', 2, 3, 6)):
        lay(c, lambda n: jar(n, x, y, ramp, t, w, h))
    kx = 46                                                                   # the cauldron, on three legs over its coals
    for x in (kx - 9, kx, kx + 8):
        c.rect(x, y1 - 8, x + 1, y1, C(IRON, 1)); c.dot(x, y1, C(IRON, 3))
    coals(c, kx - 7, kx + 7, y1 - 3, y1, frame, 13)
    ball(c, kx, y1 - 12, 11, 9.4, IRON, (4, 3, 2, 1), within=yy > y1 - 20)
    c.fill(ellipse(c.h, c.w, kx, y1 - 19, 10, 3.2), IRON, 3); c.fill(ellipse(c.h, c.w, kx, y1 - 19.4, 10, 3) & ~ellipse(c.h, c.w, kx, y1 - 18.8, 9.4, 2.8), IRON, 4)
    brew = ellipse(c.h, c.w, kx, y1 - 18.8, 8.6, 2.4)
    c.fill(brew, 'moss', 3); c.fill(brew & ~move(brew, 0, 1), 'moss', 1); c.glow = np.where(brew, C('moss', 3), c.glow)
    for k, (x, y) in enumerate(((-4, 0), (2, 1), (5, -1), (-1, -1))):
        if (frame + k) % 4 < 2:
            c.map(kx + x, y1 - 20 + y - (frame + k) % 4, ['.5', '54'], {'5': (C('mire', 5), C('mire', 5)), '4': (C('moss', 4), C('moss', 4))})
    c.line(kx, 7, kx, y1 - 27, C(IRON, 2)); c.map(kx - 3, y1 - 27, ['..d..', '.d.c.', 'd...c'], key(blackiron='abcde')); c.line(kx - 3, y1 - 24, kx - 9, y1 - 19, C(IRON, 2)); c.line(kx + 2, y1 - 24, kx + 8, y1 - 19, C(IRON, 1))
    c.line(kx + 5, y1 - 28, kx + 1, y1 - 19, C('hide', 4)); c.line(kx + 6, y1 - 28, kx + 2, y1 - 19, C('hide', 2))   # its spoon
    g = rng(57)
    for k in range(120):
        q = g.random()
        i = int(q * 23)
        x, y = curve[i]
        _leaf(c, x - 2 + g.normal(0, 1.5), max(1, y - 3 + abs(g.normal(0, 2.4))), g, lift=-1 if g.random() < .45 else 0)
    for k in range(22):                                                       # and down its two feet
        _leaf(c, (2 if k % 2 else cx * 2 - 8) + g.normal(0, 1.3), 13 + 17 * g.random() ** 1.6, g, lift=-1 if g.random() < .5 else 0)
    for x, y in ((13, 13), (30, 9), (59, 12)):
        c.map(x, y, GRAPES, {q: C('shroud', int(q)) for q in '123'})
    return c


def garden():
    from furniture import stand
    lamps = [crook_lamp(i) for i in range(4)]
    return {'glass_wall': glass_wall(), 'basin_round': stand([basin_round(i) for i in range(8)], 6, 3), 'orange_tree_1': orange_tree(0), 'orange_tree_2': orange_tree(1), 'lemon_pot': lemon_pot(),
            'fern_pot_1': fern(0), 'fern_pot_2': fern(1), 'broadleaf': broadleaf(), **{'herb_square_%d' % n: herb_square(n) for n in range(3)}, 'drying_frame': drying_frame(), 'garden_seat': garden_seat(),
            'crook_lamp': stand([c for c, _ in lamps], 1, 1, flame=lamps[0][1]), 'potting_table': potting_table(), 'watering_can': watering_can(),
            'cauldron_arbour': stand([cauldron_arbour(i) for i in range(4)], 4, 1, flame=[46, 45])}
