"""What the year sets out on Pixelheim's square (scripts/features/year/): the children's thing of each season, and what stands in the
middle of the ring at its feast. python -B things_year.py [folder] packs assets/world/year.png, year_lit.png and year.json."""
import sys
import things_village as village
from things_shapes import *


def heap(c, cx, cy, rx, ry, seed, tones=(5, 4, 3, 2), rough=.24):
    """Snow somebody has rolled: round, but not turned on a wheel."""
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    n = (noise(c.h, c.w, 5, seed) - .5) * rough
    m = np.hypot((xx - cx) / rx, (yy - cy) / ry) + n <= 1
    q = np.hypot((xx - cx) / rx + .42, (yy - cy) / ry + .5) + n
    c.fill(m, 'snow', np.select([q < .6, q < 1.04, q < 1.34], tones[:3], tones[3]))
    return m


def year_snowman():
    """The children's, and it is the courier: the bag is one of Joss's old ones, the hat is the bucket from the well."""
    c, yy, xx = canvas(34, 40)
    g, cx = 35, 16
    for pts in (((10, 20), (4, 15)), ((6, 17), (6, 13)), ((22, 20), (28, 17)), ((26, 18), (29, 21))):
        c.line(*pts[0], *pts[1], C('cocoa', 2))
    heap(c, cx - 5, g, 5, 2, 11); heap(c, cx + 6, g, 4, 1.8, 12)
    heap(c, cx, g - 5, 8, 6.2, 1)
    c.shade((np.hypot((xx - cx - 1) / 6, (yy - g + 11) / 2) < 1) & c.a, -1)
    heap(c, cx, g - 14, 6, 5, 2)
    c.shade((np.hypot((xx - cx - 1) / 4.4, (yy - g + 18.6) / 1.4) < 1) & c.a, -1)
    heap(c, cx + .5, g - 21, 4.3, 4, 3)
    for x, y in ((cx - 1, g - 22), (cx + 2, g - 22), (cx - 2, g - 14), (cx - 2, g - 11)):
        c.dot(x, y, INK)
    c.map(cx, g - 21, ['.oOO', '..xo'], {'O': C('hair', 3), 'o': C('hair', 2), 'x': C('hair', 1)})
    c.line(cx - 5, g - 17, cx + 5, g - 9, C(T, 2)); c.line(cx - 4, g - 17, cx + 5, g - 10, C(T, 3))
    lay(c, lambda n: (n.rect(cx + 3, g - 9, cx + 9, g - 5, C('boot', 3)), n.rect(cx + 3, g - 9, cx + 9, g - 8, C('boot', 4)), n.rect(cx + 3, g - 4, cx + 9, g - 4, C('boot', 1)), n.dot(cx + 6, g - 7, C('amber', 4))))

    def bucket(n):
        n.fill(poly(n.h, n.w, [(cx - 3, g - 30), (cx + 3, g - 31), (cx + 5, g - 24), (cx - 4, g - 24)]), T, 3)
        n.fill(poly(n.h, n.w, [(cx + 1, g - 31), (cx + 3, g - 31), (cx + 5, g - 24), (cx + 2, g - 24)]), T, 2)
        n.line(cx - 4, g - 25, cx + 5, g - 25, C(S, 3)); n.line(cx - 3, g - 30, cx + 2, g - 30, C(T, 4))
    lay(c, bucket)
    ink(c)
    return done(c, cx)


LEAVES = (('rust', 4), ('rust', 3), ('amber', 3), ('tile', 3), ('amber', 2), ('hair', 2), ('tile', 2))


def year_leaves():
    """An afternoon's raking, and one boot: somebody is in there."""
    c, yy, xx = canvas(52, 46)
    g, cx = 41, 22
    dice = rng(7)
    m = np.zeros((c.h, c.w), bool)
    for ex, ey, rx, ry in ((cx, g - 4, 17, 6), (cx - 2, g - 9, 12, 7), (cx - 3, g - 13, 7, 5), (cx + 9, g - 6, 9, 5), (cx - 12, g - 3, 7, 4)):
        m |= ellipse(c.h, c.w, ex, ey, rx, ry)
    m &= yy <= g
    c.fill(m, 'rust', np.where((xx - cx) * .55 + (yy - g + 9) * 1.1 > 4, 2, 3))
    spots = [(int(dice.integers(4, 42)), int(dice.integers(g - 18, g))) for _ in range(64)]
    for x, y in sorted(spots, key=lambda p: p[1]):
        if not (m[y, x] and m[y, min(x + 2, c.w - 1)]):
            continue
        low = (x - cx) * .55 + (y - g + 9) * 1.1 > 4
        ramp, tone = LEAVES[int(dice.integers(len(LEAVES)))]
        rows = (['.Oo', 'oo.'], ['Oo', '.o'], ['oO.', '.oo'])[int(dice.integers(3))]
        c.map(x, y, rows, {'o': C(ramp, tone - low), 'O': C(ramp, tone + 1 - low)})
    c.c[~m] = -1
    # the boot, its sole to us
    lay(c, lambda n: (n.rect(cx + 14, g - 5, cx + 17, g - 1, C('boot', 2)), n.rect(cx + 16, g - 8, cx + 19, g, C('boot', 3)), n.rect(cx + 16, g - 8, cx + 16, g, C('boot', 4)),
                      n.rect(cx + 17, g - 3, cx + 19, g - 2, C('boot', 1))))
    # the rake, stood in it
    rod(c, [(cx - 13, g - 30), (cx - 7, g - 14)], .9, T, 4)
    lay(c, lambda n: (n.line(cx - 18, g - 29, cx - 9, g - 32, C(T, 3)), n.line(cx - 18, g - 28, cx - 9, g - 31, C(T, 1)),
                      [n.line(x, g - 30 - (x - cx + 18) // 3, x - 1, g - 33 - (x - cx + 18) // 3, C(T, 4)) for x in range(cx - 18, cx - 8, 3)]))
    ink(c)
    for x, y, ramp, tone in ((3, g, 'amber', 3), (45, g - 1, 'rust', 3), (48, g, 'tile', 3), (1 + 1, g - 3, 'rust', 3)):
        c.map(x, y, ['oO'], {'o': C(ramp, tone), 'O': C(ramp, tone + 1)})
    return done(c, cx + 1)


def year_kite(frame):
    """The two old aprons, up at last. The end of the string is in a hand that isn't drawn here."""
    c = Cel(46, 92)
    dx, dy = ((0, 0), (1, -1), (2, 0), (1, 1))[frame]
    c.put(village.kite(frame), 10 + dx, 1 + dy)
    x0, y0, x1, y1 = 26 + dx, 15 + dy, 4, 88
    for i in range(141):
        f = i / 140
        x, y = x0 + (x1 - x0) * f + 7 * np.sin(np.pi * f), y0 + (y1 - y0) * f
        if not c.a[int(round(y)), int(round(x))]:
            c.dot(int(round(x)), int(round(y)), C('linen', 3))
    return c


def year_flowers():
    """The winter's last bean pole, everybody's ribbons, and what the meadow had on the fourth evening."""
    c, yy, xx = canvas(52, 84)
    g, cx = 79, 25
    post(c, cx - 1, 24, g - 6, (5, 4, 2))
    for i, y in enumerate(range(30, g - 12, 5)):
        r, t = (('madder', 3), ('woad', 3), ('wine', 3))[i % 3]
        c.line(cx - 1, y + 2, cx + 1, y, C(r, t)); c.line(cx - 1, y + 3, cx + 1, y + 1, C(r, t - 1))
    for side, far, low, ramp in ((-1, 18, 52, 'madder'), (-1, 12, 62, 'amber'), (1, 11, 63, 'woad'), (1, 18, 54, 'wine')):
        pts = [(cx + side * (3 + (far - 3) * np.sin(np.pi / 2 * i / 24)), 25 + (low - 25) * (i / 24) ** 1.6) for i in range(25)]
        for (a, b), (d, e) in zip(pts, pts[1:]):
            c.line(int(a), int(b), int(d), int(e), C(ramp, 3 if side < 0 else 2)); c.line(int(a), int(b) + 1, int(d), int(e) + 1, C(ramp, 2 if side < 0 else 1))
    # the wreath
    ring = [(cx + 8 * np.cos(a), 25 + 3.4 * np.sin(a)) for a in np.linspace(0, 2 * np.pi, 13)[:-1]]
    for i, (x, y) in enumerate(ring):
        ball(c, x, y, 3, 2.6, 'leaf', (5, 4, 3, 2))
    for i, (x, y) in enumerate(ring):
        r, t = (('petal', 3), ('amber', 4), ('lilac', 3), ('petal', 4))[i % 4]
        c.map(int(x) - 1, int(y) - 1 + i % 2, ['.o.', 'oxo', '.o.'], {'o': C(r, t), 'x': C('amber', 5 if r != 'amber' else 2)})
    c.map(cx - 2, 17, ['.oo..', 'ooxo.', '.ooo.', '..s..', '..s..'], {'o': C('petal', 4), 'x': C('amber', 4), 's': C('leaf', 3)})
    # the tub it stands in
    lay(c, lambda n: (drum(n, cx, g - 9, g, 9, 1, (g - 7, g - 2)), n.fill(ellipse(n.h, n.w, cx, g - 9, 8.4, 2), 'soil', 1)))
    for i, x in enumerate(range(cx - 7, cx + 8, 3)):
        r, t = (('petal', 3), ('amber', 4), ('lilac', 3))[i % 3]
        c.map(x - 1, g - 13 + i % 2, ['.o.', 'oxo', 'lol', '.l.'], {'o': C(r, t), 'x': C('amber', 5 if r != 'amber' else 2), 'l': C('leaf', 3 + i % 2)})
    ink(c)
    return done(c, cx)


def year_cask():
    """Odo's cider, kept in the well's coldest water. It has been guarded since noon by people with mugs."""
    c, yy, xx = canvas(42, 40)
    g, cx = 35, 19
    lay(c, lambda n: (drum(n, cx, g - 24, g - 6, 6.4, 1.8, (g - 22, g - 17, g - 11)), n.fill(ellipse(n.h, n.w, cx, g - 24, 5.8, 1.9), T, 4), n.fill(ellipse(n.h, n.w, cx + 1, g - 23.8, 4.4, 1.2), T, 3)))
    lay(c, lambda n: (n.rect(cx - 1, g - 15, cx + 1, g - 14, C('copper', 3)), n.dot(cx, g - 16, C('copper', 4)), n.dot(cx, g - 13, C('copper', 2))))
    lay(c, lambda n: (drum(n, cx, g - 8, g, 12, 1.2, (g - 6, g - 2), seams=(-.86, -.6, -.32, 0, .3, .58, .84)), n.fill(ellipse(n.h, n.w, cx, g - 8, 11.4, 2.6), 'water', 3)))
    # the foot of the cask stands in it
    lay(c, lambda n: drum(n, cx, g - 13, g - 8, 7.4, .6, (g - 11,)), line=('water', 1))
    for x, y, one in ((cx - 10, g - 11, 0), (cx + 7, g - 10, 1), (cx - 4, g - 7, 1)):
        c.map(x, y, (['.oo.', 'oxxz', 'xzzz'], ['oo.', 'xxz'])[one], {'o': C('ice', 5), 'x': C('ice', 4), 'z': C('ice', 3)})
    # two mugs on its rim, one of them waiting
    for x in (cx - 14, cx + 10):
        lay(c, lambda n, x=x: (n.rect(x, g - 12, x + 3, g - 8, C(S, 3)), n.rect(x, g - 12, x, g - 8, C(S, 4)), n.rect(x + 3, g - 12, x + 3, g - 8, C(S, 1)), n.rect(x + 1, g - 12, x + 2, g - 12, C('ivory', 3))))
    ink(c)
    return done(c, cx)


def pumpkin(n, cx, cy, rx, ry, seed=0):
    m = ball(n, cx, cy, rx, ry, 'hair', (3, 2, 2, 1))
    yy, xx = np.mgrid[0:n.h, 0:n.w]
    for f in (-.62, -.24, .2, .6):
        rib = np.abs(xx - cx - f * rx * np.sqrt(np.clip(1 - ((yy - cy) / ry) ** 2, 0, 1))) < .55
        n.fill(rib & m, 'hair', 1)
    n.fill(m & (np.hypot((xx - cx) / rx + .45, (yy - cy) / ry + .45) < .32), 'hair', 4)
    n.rect(int(cx), int(cy - ry - 2), int(cx) + 1, int(cy - ry + 1), C('leaf', 2)); n.dot(int(cx) - 1, int(cy - ry - 2), C('leaf', 3))


def year_harvest():
    """The last sheaf, and what came out of the kitchen gardens. The big one has a name; nobody has dared to cook it."""
    c, yy, xx = canvas(54, 56)
    g, cx = 51, 26
    dice = rng(5)

    def sheaf(n):
        for i in range(26):
            f = (i / 25 - .5) * 2
            top = cx + f * 10 + dice.normal() * .7, g - 32 + abs(f) * 5 + dice.integers(0, 3)
            waist, foot = (cx + f * 3.6, g - 16), (cx + f * 7.5, g - 1)
            t = 4 if f < -.35 else 3 if f < .4 else 2
            t += int(dice.integers(-1, 2)) * (i % 3 == 0)
            for a, b in ((top, waist), (waist, foot)):
                n.line(int(a[0]), int(a[1]), int(b[0]), int(b[1]), C('thatch', t)); n.line(int(a[0]) + 1, int(a[1]) + 1, int(b[0]) + 1, int(b[1]), C('thatch', max(1, t - 1)))
            x, y = int(top[0]), int(top[1])
            n.map(x - 1, y - 3, ['.o.', 'oOo', 'oO.', '.o.'], {'o': C('thatch', min(5, t + 1)), 'O': C('thatch', t)})
        n.rect(cx - 5, g - 17, cx + 5, g - 15, C('madder', 3)); n.rect(cx - 5, g - 15, cx + 5, g - 15, C('madder', 1)); n.rect(cx - 5, g - 17, cx, g - 17, C('madder', 4))
        n.map(cx + 2, g - 16, ['mm.m', '.mmm', '.m.m', 'm..m'], {'m': C('madder', 3)})
    lay(c, sheaf)
    lay(c, pumpkin, cx - 12, g - 5, 7, 5.4)
    lay(c, pumpkin, cx + 11, g - 4, 5.6, 4.4)
    lay(c, pumpkin, cx + 1, g - 3, 4.4, 3.4)
    ink(c)
    return done(c, cx)


def year_lantern():
    """Snowballs, a candle end, and very cold hands."""
    c, yy, xx = canvas(36, 38)
    g, cx = 33, 17
    c.map(cx - 9, g - 19, ['h' * 19] * 17, {'h': (C('snow', 1), C('flame', 1))})
    c.c[~(np.abs(xx - cx) <= (yy - g + 23) * .5)] = -1
    c.glow[~(np.abs(xx - cx) <= (yy - g + 23) * .5)] = 0
    rows = ((5, 0, 13), (4, 6, 10.4), (3, 12, 7.4), (2, 17.4, 4), (1, 22.4, 0))
    c.map(cx - 2, g - 11, ['.w.', 'wYw', 'yYy', 'YYY', 'yYy'], {'w': (C('snow', 1), C('flame', 2)), 'y': (C('snow', 2), C('flame', 3)), 'Y': (C('snow', 2), C('flame', 4))})
    for many, up, half in rows:
        for i in range(many):
            x = cx - half + (2 * half * i / (many - 1) if many > 1 else 0)
            heap(c, x, g - 3 - up, 3.1, 3, 20 + many * 7 + i, (5, 4, 3, 2), .1)
    ink(c)
    return done(c, cx, flame=[cx, g - 9])


def pieces():
    kites = done([year_kite(f) for f in range(4)], 4)
    return {'year_kite': kites, **{f.__name__: f() for f in (year_snowman, year_leaves, year_flowers, year_cask, year_harvest, year_lantern)}}


if __name__ == '__main__':
    pack('year', pieces(), sys.argv[1] if len(sys.argv) > 1 else WORLD)
