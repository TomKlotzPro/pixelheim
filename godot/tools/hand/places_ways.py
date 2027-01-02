"""The ways in and over: caves, a mine, a cellar, the road's own gate, steps in the rock, bridges and jetties."""
from places_walls import M, LEAF, lined, planks, stand
from things_shapes import *

R = 'rust'


# ------------------------------------------------------------------ rock

def lump(c, pts, heart, ramp=S, base=2.8, only=True, seed=0):
    """A rock cut in planes: from its `heart` to each of its sides one flat tone, by how that side looks at the light."""
    h, w = c.h, c.w
    whole = poly(h, w, pts) & only
    if seed:                                                  # where it stands before another rock
        c.fill(grow(whole) & c.a & ~whole, ramp, 0)
    n, (hx, hy) = len(pts), heart
    around = sum((pts[i][0] * pts[(i + 1) % n][1] - pts[(i + 1) % n][0] * pts[i][1]) for i in range(n)) > 0
    tone = np.full((h, w), 2)
    for (x0, y0), (x1, y1) in zip(pts, pts[1:] + pts[:1]):
        nx, ny = (y1 - y0, x0 - x1) if around else (y0 - y1, x1 - x0)
        d = np.hypot(nx, ny) or 1
        tone = np.where(poly(h, w, [(hx, hy), (x0, y0), (x1, y1)]), int(np.clip(round(base - 1.9 * (.7 * nx + .7 * ny) / d), 0, 4)), tone)
    c.fill(whole, ramp, tidy(tone, whole, 2))
    t = c.c % 8
    c.shade(whole & (t >= 3) & (move(t, 1, 1) < t) & move(whole, 1, 1) & (t < 5), 1)  # an edge that catches it
    c.shade(whole & ~move(whole, 0, -1) & (np.mgrid[0:h, 0:w][0] > hy), -1)
    return whole


def crust(c, m, x0, x1, deep, seed, ramp=LEAF, tones=(5, 4, 3, 2)):
    """What lies on a rock's top: turf, moss, snow; ragged below, lit above."""
    h, w = c.h, c.w
    n = noise(h, w, 3, seed, 60)[0]
    for x in range(max(0, x0), min(w, x1 + 1)):
        rows = np.nonzero(m[:, x])[0]
        if len(rows):
            d = int(round(deep * (.55 + .9 * n[x]) * min(1, (x - x0 + 1.5) / 4, (x1 - x + 1.5) / 4)))
            for j in range(d):
                c.dot(x, rows[0] + j, C(ramp, tones[min(len(tones) - 1, int(j / max(1, d) * len(tones)))]))


def tuft(c, x, y, seed, ramp=LEAF, n=5, t=4):
    """A handful of grass at something's foot."""
    g = rng(seed)
    for i in range(n):
        k, lean = int(g.integers(2, 5)), int(g.integers(-1, 2))
        for j in range(k):
            c.dot(x + i + (lean if j > 1 else 0), y - j, C(ramp, t - (i % 2) + (j == k - 1)))


def cave_mouth():
    """In the hills: a crooked hole under a brow of rock, roots for a curtain."""
    c, yy, xx = canvas(72, 66)
    g = 60
    lump(c, [(8, g), (6, 42), (10, 24), (18, 13), (29, 10), (37, 17), (40, 34), (38, g)], (22, 27))
    lump(c, [(34, g), (35, 28), (40, 20), (51, 18), (60, 26), (65, 42), (64, g)], (50, 34), seed=1)
    c.shade((yy > 34) & (yy < 41) & (xx > 18) & (xx < 54) & c.a, -1)                  # what the brow keeps from the sun
    hole = arch(c, 35, 10, 30, 42, g, 2.5)
    c.fill(hole, 'ink', 0); c.fill(hole & ~move(hole, -3, 0) & (yy > 38), S, 0); c.fill(hole & ~move(hole, -2, 0) & (yy > 40), S, 1)
    under = poly(66, 72, [(17, 30), (54, 28), (51, 36), (42, 35), (34, 38), (25, 35), (19, 36)])
    c.fill(under & ~hole, S, 1); c.fill(under & hole, 'ink', 0)
    brow = lump(c, [(13, 27), (16, 20), (30, 17), (46, 15), (57, 20), (58, 27), (50, 32), (40, 30), (30, 34), (19, 32)], (34, 22), base=3.7)
    c.fill(brow & ~move(brow, 0, -3), S, 1)
    lump(c, [(4, g), (3, 51), (7, 43), (15, 40), (22, 45), (24, 54), (23, g)], (13, 50), seed=1)
    lump(c, [(47, g), (47, 53), (52, 47), (61, 45), (68, 52), (69, g)], (56, 54), seed=1)
    lump(c, [(42, g), (43, 56), (47, 54), (51, 56), (52, g)], (46, 58), seed=1)
    m = c.a
    crust(c, m, 9, 35, 6, 3); crust(c, m, 38, 62, 5, 9); crust(c, move(m, 0, 0) & (yy > 40), 4, 19, 4, 5); crust(c, m & (yy > 44) & (xx > 50), 51, 66, 3, 7)
    crust(c, brow, 14, 27, 3, 4); crust(c, brow, 41, 57, 3, 6)
    for x, k in ((28, 9), (31, 5), (40, 11), (43, 6)):               # roots, come through the roof
        y0 = int(np.nonzero(brow[:, x])[0].max())
        for j in range(k):
            c.dot(x + (j > k // 2) * (1 if x % 2 else -1), y0 + j, C(T, 4 if j < 2 else 3 if j < k - 2 else 2))
    M.leafy(c, [(24, 9, 4, 22), (17, 13, 3, 14), (30, 11, 3, 13)], 6, (2, 3, 4, 5))    # a bush that has found a foothold
    for x, s_ in ((2, 1), (22, 2), (53, 3), (65, 4)):
        tuft(c, x, g, s_)
    for x, y in ((8, 37), (61, 40)):
        c.map(x, y, ['.w.', 'wyw', '.w.', '.g.', 'gg.'], {'w': C(P, 5), 'y': C('flame', 2), 'g': C(LEAF, 4)})
    ink(c)
    return stand(c, 36, [3, 2], ('door', 26, 32, 45, g))

def arch(c, cx, half, crown, spring, foot, rough=0):
    """The dark of a way in, its sides as rough as the rock's."""
    n = (noise(c.h, c.w, 4, 9) - .5) * rough
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    return (np.abs(xx - cx) + n <= half) & (yy <= foot) & ((yy >= spring) | (((xx - cx) / (half + .4)) ** 2 + ((yy - spring) / (spring - crown + .4)) ** 2 + n * .1 <= 1))


def cave_sea():
    """At the cliff's foot: a low arch the tide goes in by, weed for a curtain, and somebody's barrel left to be found."""
    c, yy, xx = canvas(70, 62)
    g = 56
    a = lump(c, [(6, g), (5, 42), (8, 31), (16, 27), (23, 18), (33, 16), (41, 7), (51, 8), (57, 19), (59, 31), (65, 41), (64, g)], (36, 28))
    hole = arch(c, 34, 9.5, 27, 38, g, 3)
    c.fill(hole, 'ink', 0); c.fill(hole & (yy > g - 14), 'water', 0); c.fill(hole & (yy > g - 6), 'water', 1)
    for x0, x1, y, t in ((27, 34, g - 3, 3), (33, 41, g - 7, 2), (28, 31, g - 10, 1), (36, 42, g - 1, 4), (26, 30, g - 1, 4)):
        c.rect(x0, y, x1, y, C('water', t))
    b = lump(c, [(4, g), (3, 47), (8, 39), (17, 38), (24, 46), (25, g)], (13, 47), seed=1)
    d = lump(c, [(44, g), (45, 46), (52, 36), (61, 38), (66, 48), (66, g)], (54, 47), seed=1)
    wet = c.a & (c.c // 8 == RAMP[S]) & (yy > g - 13 + noise(62, 70, 5, 4) * 4)    # where the last tide stood
    c.c = np.where(wet, RAMP['water'] * 8 + np.clip(c.c % 8, 0, 3), c.c)
    for x, y in ((8, 45), (11, 43), (14, 46), (54, 44), (58, 42), (50, 48), (18, 43), (60, 46)):
        c.dot(x, y, C(P, 4)); c.dot(x + 1, y, C(P, 3)); c.dot(x, y + 1, C(S, 2))
    g_ = rng(6)
    for x in range(25, 44):                                   # weed
        k, y0 = int(g_.integers(3, 10)), int(np.nonzero(hole[:, min(x, 43)])[0].min()) if hole[:, x].any() else 40
        for j in range(k if x % 3 else 0):
            c.dot(x + (j > 5), y0 - 2 + j, C('pine', 4 - min(3, j // 3) - x % 2))
    crust(c, a, 14, 34, 4, 3, 'pine', (5, 4, 3, 2)); crust(c, a, 42, 56, 3, 8, 'pine', (5, 4, 3, 2))
    keg = Cel(70, 62)
    drum(keg, 13, g - 11, g, 4.6, 1.3, (g - 9, g - 3)); keg.fill(ellipse(62, 70, 13, g - 11, 4.6, 1.6), T, 4)
    keg.map(11, g - 7, ['x.x', '.x.', 'x.x'], {'x': C(T, 1)}); ink(keg); c.put(keg, 0, 0)
    ink(c)
    return stand(c, 34.5, [3, 2], ('door', 25, 27, 43, g), soil='sand')


def cave_ice():
    """In the pass: teeth of ice, and a cold light far in."""
    c, yy, xx = canvas(70, 70)
    g = 64
    a = lump(c, [(7, g), (6, 48), (10, 34), (16, 28), (21, 15), (27, 12), (31, 18), (40, 4), (47, 9), (52, 24), (60, 33), (64, 50), (62, g)], (33, 32))
    hole = arch(c, 34, 9, 33, 43, g, 2)
    c.fill(grow(grow(hole)), 'blue', np.where(xx < 34, 3, 2)); c.fill(hole, 'blue', 0)
    deep = ellipse(70, 70, 35, g - 5, 7, 12) & hole
    c.fill(deep, 'blue', 1); c.glow = np.where(deep, C('blue', 1), c.glow)
    deep = ellipse(70, 70, 36, g - 4, 4, 7) & hole
    c.fill(deep, 'blue', 2); c.glow = np.where(deep, C('blue', 2), c.glow)
    b = lump(c, [(4, g), (5, 50), (12, 41), (20, 43), (25, 54), (25, g)], (14, 50), seed=1)
    d = lump(c, [(43, g), (45, 52), (50, 43), (59, 44), (66, 54), (66, g)], (53, 53), seed=1)
    ice = lump(c, [(44, g), (46, 48), (50, 37), (55, 45), (56, g)], (50, 46), 'blue', 2.4, seed=1)
    ice2 = lump(c, [(18, g), (17, 54), (21, 47), (25, 53), (25, g)], (21, 53), 'blue', 2.4, seed=1)
    snow = (5, 5, 4, 3, 2)
    crust(c, a, 9, 61, 11, 3, 'snow', snow); crust(c, b, 4, 17, 7, 5, 'snow', snow); crust(c, d, 56, 66, 6, 7, 'snow', snow)
    for x, k in ((26, 9), (29, 5), (32, 11), (35, 7), (38, 12), (41, 6)):  # its teeth
        y0 = int(np.nonzero(hole[:, x])[0].min()) - 2
        for j in range(k):
            c.dot(x, y0 + j, C('blue', 4 if j < k - 2 else 3)); c.dot(x + 1, y0 + j, C('blue', 3 if j < k - 3 else -1)) if j < k - 3 else None
    for x0, x1 in ((3, 20), (54, 67)):                        # drifts at its foot
        q = ellipse(70, 70, (x0 + x1) / 2, g + 1, (x1 - x0) / 2, 6) & (yy <= g)
        c.fill(q, 'snow', np.where(yy < g - 3, 5, np.where(yy < g - 1, 4, 3)))
    ink(c)
    return stand(c, 34.5, [3, 2], ('door', 26, 33, 43, g), soil='snow')


def mine_mouth():
    """Blackiron's: pit timber round the dark, rails running out of it, a lamp."""
    c, yy, xx = canvas(72, 70)
    g = 64
    a = lump(c, [(7, g), (5, 47), (9, 33), (18, 30), (21, 17), (31, 12), (47, 13), (54, 20), (56, 31), (65, 36), (68, 50), (67, g)], (32, 30), 'keep', 3.1)
    b = lump(c, [(4, g), (5, 50), (12, 42), (20, 46), (22, g)], (12, 52), 'keep', 3.1, seed=1)
    d = lump(c, [(50, g), (51, 48), (58, 40), (67, 48), (69, g)], (58, 50), 'keep', 3.1, seed=1)
    for x, y in ((13, 33), (56, 28), (62, 52), (9, 54)):      # a vein shows
        c.map(x, y, ['.oO', 'oOo', '.x.'], {'o': C(R, 3), 'O': C(R, 5), 'x': C(R, 1)})
    c.rect(25, 30, 47, g, INK); c.rect(27, 33, 45, 36, C('ink', 1)); 
    c.rect(20, 23, 52, 29, C(T, 1))
    planks(c, (yy >= 22) & (yy <= 28) & (xx >= 24) & (xx <= 48), 36, 4, 1)
    for x0, x1 in ((22, 26), (46, 50)):                       # the props
        post(c, x0, 30, g, (5, 4, 3, 2, 1)); c.rect(x0, 44, x1, 44, C(T, 1))
    for y, x0, x1 in ((28, 18, 54),):                         # the cap
        plank(c, x0, y, x1, y + 5, 3); c.rect(x0, y + 1, x1, y + 1, C(T, 5))
        for x in (x0, x1 - 1):
            c.rect(x, y + 1, x + 1, y + 4, C(T, 5)); c.dot(x, y + 2, C(T, 2))
        for x in (24, 48):
            c.dot(x, y + 3, C(S, 4)); c.dot(x + 1, y + 3, C(S, 1))
    for i in range(6):                                        # the braces
        c.line(27 + i, 34, 27, 34 + i, C(T, 3 - (i > 3))); c.line(45 - i, 34, 45, 34 + i, C(T, 2 - (i > 3)))
    for y in range(47, g, 5):                                 # rails and sleepers, nearer and nearer
        c.rect(30, y, 41, y + 1, C(T, 1 + (y > 50) + (y > 57)))
    c.rect(33, 42, 33, g, C(S, 3)); c.rect(34, 42, 34, g, C(S, 1)); c.rect(38, 42, 38, g, C(S, 4)); c.rect(39, 42, 39, g, C(S, 1))   # as far apart as the line's (rails)
    c.shade((xx > 26) & (xx < 46) & (yy < 48) & (yy > 41), -1)
    c.map(31, 21, ['s.....s', 'ts...st', '.tt.tt.', '..ttt..', '.ttott.', 'tt...tt'], {'s': C(S, 5), 't': C(T, 5), 'o': C(T, 2)})
    lamp = Cel(9, 13); lantern(lamp, 1, 1); ink(lamp); c.put(lamp, 53, 32)
    ink(c)
    return stand(c, 36, [3, 2], ('door', 27, 34, 45, g), soil=None, flame=[57, 39])


def kings_steps():
    """Behind the forge, up to where the old kings sat: broad steps, hollow in the middle, that turn behind a shoulder of rock. Their ring is cut beside the
    first; what comes down from up there is warm, and the snow on the last ones knows it."""
    c, yy, xx = canvas(72, 84)
    g = 76
    far = lump(c, [(24, 46), (23, 22), (30, 9), (40, 5), (46, 16), (47, 44)], (34, 26), 'keep', 1.7)                 # what is behind: the mountain, in its own shade
    gap = poly(84, 72, [(38, 30), (41, 17), (47, 9), (55, 14), (54, 34), (40, 36)])                                  # and the turn they take
    c.fill(gap, 'ink', 0)
    c.glow = np.where(gap & (yy > 15), C('rust', 1), c.glow); c.glow = np.where(gap & (yy > 24), C('rust', 2), c.glow)                                   # of a night, a red breath over the last step
    y = g
    for i, (deep, half, mid) in enumerate(((8, 17, 34), (7, 16, 34), (7, 15, 35), (6, 14, 36), (6, 12, 37), (5, 11, 38), (5, 9, 40), (4, 8, 41), (4, 7, 43))):
        y -= deep
        for x in range(mid - half, mid + half + 1):
            worn = round((2 if i < 5 else 1) * max(0, 1 - ((x - mid) / (half * .7)) ** 2))
            for k in range(deep + 2):
                t = (5 if k == 0 else 4) if k < deep * .55 else 2 if k < deep - 1 else 1
                c.dot(x, y + worn + k, C('keep', max(0, t - (i > 5) - (x > mid + half * .6))))
        if i in (1, 3, 6):                                    # a stone gone from its edge
            c.rect(mid - half + 2, y, mid - half + 4 + i % 3, y + 2, C('keep', 1))
        if i > 4:
            for x in range(mid - half, mid + half - 3):
                if (x * 7 + i) % 5:
                    c.dot(x, y, C('snow', 5)); c.dot(x, y + 1, C('snow', 3))
    a = lump(c, [(3, g), (4, 50), (9, 36), (15, 27), (24, 22), (29, 33), (25, 50), (17, 62), (17, g)], (14, 50), 'keep', 2.6, seed=1)
    b = lump(c, [(51, g), (53, 56), (49, 42), (47, 24), (53, 14), (61, 20), (66, 38), (69, 56), (68, g)], (60, 46), 'keep', 2.1, seed=1)
    d = lump(c, [(2, g), (4, 62), (10, 57), (17, 63), (20, g)], (10, 67), 'keep', 2.8, seed=1)
    ring = np.hypot(xx - 14, yy - 46)
    c.fill((ring > 3.2) & (ring < 5.2) & a & (np.abs(xx - yy + 30) > 1), 'oldgold', np.where(xx + yy < 60, 4, 2))
    crust(c, far & (xx < 42), 27, 41, 4, 9, 'snow', (5, 4, 3, 3)); crust(c, a, 9, 28, 4, 3, 'snow', (5, 5, 4, 3)); crust(c, b, 48, 62, 5, 5, 'snow', (5, 5, 4, 3))
    for x, seed in ((4, 2), (18, 5), (52, 7), (63, 3)):
        tuft(c, x, g, seed, 'dry', n=4, t=3)
    ink(c)
    return stand(c, 34.5, [3, 2], ('door', 20, 50, 49, g), soil='slag')


def cellar_door(opened=False):
    """A trapdoor in its stone frame: two leaves and a ring. Open, steps go down, and one smells apples."""
    c, yy, xx = canvas(44, 36)
    x0, x1, y0, g = 6, 37, 16, 31
    kerb = [(6, 15, 13, 18, 3), (14, 16, 20, 18, 4), (21, 15, 30, 18, 3), (31, 16, 38, 18, 2),                       # the far stones, then the sides, then the near ones:
            (5, 19, 8, 23, 4), (6, 24, 8, 28, 3), (35, 19, 37, 21, 2), (35, 22, 38, 28, 3),                          # no two in line, and one has sunk
            (5, 29, 12, 32, 3), (13, 29, 22, 31, 4), (23, 29, 29, 32, 3), (30, 29, 37, 31, 2)]
    for u0, v0, u1, v1, k in kerb:
        c.rect(u0, v0, u1, v1, C(S, k)); c.rect(u0, v0, u1 - 1, v0, C(S, k + 1)); c.rect(u0, v0, u0, v1 - 1, C(S, k + 1))
        c.rect(u0 + 1, v1, u1, v1, C(S, k - 1)); c.rect(u1, v0, u1, v1, C(S, k - 2))
    for x, y in ((6, 15), (38, 16), (5, 32), (12, 32), (23, 32), (37, 31), (5, 19), (30, 15)):                       # corners gone
        c.c[y, x] = -1
    c.line(17, 29, 18, 31, C(S, 1)); c.line(25, 15, 24, 17, C(S, 1))
    a, b, t, f = x0 + 3, x1 - 3, y0 + 2, g - 3
    if opened:
        c.rect(a, t, b, f, INK)
        for k in range(4):
            c.rect(a + 1, t + 1 + k * 3, b - 1, t + 1 + k * 3, C(S, 4 - k)); c.rect(a + 1, t + 2 + k * 3, b - 1, t + 2 + k * 3, C(S, max(0, 2 - k)))
        for left in (True, False):                            # its leaves stand up either side
            lx0, lx1 = (2, 8) if left else (35, 41)
            m = poly(36, 44, [(lx0, 6), (lx1, 9 if left else 6), (lx1, f), (lx0, f - 3 if left else f)] if left else [(lx0, 9), (lx1, 6), (lx1, f - 3), (lx0, f)])
            c.fill(m, T, 3 if left else 2); c.fill(m & (xx % 3 == 1), T, 1); c.fill(m & ~move(m, 0, 1), T, 5 if left else 4)
            c.rect(lx0, 13, lx1, 13, C(S, 2)); c.rect(lx0, 22, lx1, 22, C(S, 2))
    else:
        planks(c, (xx >= a) & (xx <= b) & (yy >= t) & (yy <= f), 21, 4)
        c.rect(21, t, 21, f, C(T, 0))
        for y in (t + 1, f - 2):
            c.rect(a, y, 18, y + 1, C(S, 1)); c.rect(a, y, 18, y, C(S, 4)); c.rect(25, y, b, y + 1, C(S, 1)); c.rect(25, y, b, y, C(S, 3))
        c.map(17, t + 4, ['.aa', 'a..', 'a.b', '.bb'], {'a': C(S, 5), 'b': C(S, 2)}); c.map(24, t + 4, ['aa.', '..b', 'a.b', 'bb.'], {'a': C(S, 5), 'b': C(S, 2)})
    c.fill((xx > 28) & (xx < 34) & (yy < 18) & c.a, 'moss', np.where(yy < 17, 4, 2)); c.fill((xx < 8) & (yy > 24) & (yy < 28) & c.a, 'moss', np.where(xx < 7, 3, 2))
    ink(c)
    for x, y, seed, n in ((3, g, 3, 4), (10, g + 2, 6, 3), (20, g + 1, 5, 3), (33, g + 1, 8, 5), (38, 24, 4, 2), (2, 22, 9, 2)):   # the grass closes over it
        tuft(c, x, y, seed, n=n, t=3)
    return stand(c, 21.5, [2, 1], flat=not opened)


def gate_barred(opened=False):
    """The road's own gate: three oak bars, a chain, a lock as big as a loaf."""
    c, yy, xx = canvas(64, 44)
    g = 38
    if opened:                                                # its two leaves, swung out towards us
        for x0, s_ in ((12, 1), (51, -1)):
            for y in (13, 20, 27):
                for i in range(4):
                    for k in range(9):
                        c.dot(x0 + s_ * k, y + i + k // 2, C('red', (2, 1, 1, 0)[i]) if k == 7 and i < 3 else C(T, (4, 3, 2, 1)[i] - (s_ < 0)))
            x = x0 + s_ * 9 - (s_ < 0)
            post(c, x, 13, g, (5, 3, 1) if s_ > 0 else (4, 2, 1)); c.dot(x + 1, 12, C(T, 5))
        for i in range(9):                                    # the chain, let go
            c.dot(23 + i % 2, 25 + i, C(S, 5 if i % 3 else 2))
        c.put(lined(['.sss.', 's...s', '....s', 'yYYYo', 'YYkYo', 'ooooO'], {'s': C(S, 4), 'y': C('thatch', 5), 'Y': C('thatch', 4), 'o': C('thatch', 3), 'O': C('thatch', 2), 'k': INK}), 20, 31)
    else:
        for y in (15, 23, 31):
            for i in range(4):
                for x in range(12, 52):
                    c.dot(x, y + i, C('red', (2, 1, 1, 0)[i]) if (x in (26, 27, 28, 37, 38, 39)) and y == 23 and i < 3 else C(T, (4, 3, 2, 1)[i]))
        for x, t in ((17, 0), (31, 0), (45, -1)):
            post(c, x, 11, g - 2, (5 + t, 3 + t, 1)); c.dot(x + 1, 10, C(T, 5))
        for x in range(23, 42):                               # the chain, and its lock
            y = 25 + int(round(4 * np.sin((x - 23) / 18 * np.pi)))
            c.dot(x, y, C(S, 5 if x % 3 else 2)); c.dot(x, y + 1, C(S, 2 if x % 3 else 1))
        c.put(lined(['..sss..', '.s...s.', '.s...s.', 'yYYYYoo', 'YYYkYoo', 'YYkkkoo', 'YYYkYoO', 'oooooOO'], {'s': C(S, 4), 'y': C('thatch', 5), 'Y': C('thatch', 4), 'o': C('thatch', 3), 'O': C('thatch', 2), 'k': INK}), 28, 25)
    for x in (7, 52):                                         # its two posts
        post(c, x, 9, g - 2, (5, 4, 3, 2, 1)); c.rect(x, 7, x + 4, 8, C(T, 5)); c.rect(x + 1, 6, x + 3, 6, C(T, 5)); c.rect(x, 12, x + 4, 13, C(S, 3)); c.rect(x, 13, x + 4, 13, C(S, 1))
        ball(c, x - .5, g - 1.5, 3, 2.4, S); ball(c, x + 5, g - 1.3, 3, 2.2, S, (4, 3, 2, 1))
    ink(c)
    return stand(c, 31.5, [3, 1], *([('opening', 25, 10, 40, g)] if opened else []))


# ------------------------------------------------------------------ over the water


def pieces():
    out = {'cave_mouth': cave_mouth(), 'cave_sea': cave_sea(), 'cave_ice': cave_ice(), 'mine_mouth': mine_mouth(), 'kings_steps': kings_steps(), 'cellar_door': cellar_door(), 'cellar_door_open': cellar_door(True),
           'gate_barred': gate_barred(), 'gate_barred_open': gate_barred(True)}
    return out
