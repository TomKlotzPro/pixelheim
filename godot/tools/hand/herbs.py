"""Ten plants with manners (features/trade_herbs/): each as it stands where it grows, and large, pressed on its sheet of Hessa's herbarium
with a strip of paper across the stem. And what came of them: bunches drying at Ana's window, Mira's red wool, the garden by the shrine."""
import sys
from icons_flasks import petals
from things_village import *


# ------------------------------------------------------------------ how a plant is drawn

def curve(*pts, n=40):
    """A bent line through its ends, drawn towards the points between them (Bezier)."""
    out = []
    for u in np.linspace(0, 1, n):
        p = [np.array(q, float) for q in pts]
        while len(p) > 1:
            p = [(1 - u) * a + u * b for a, b in zip(p, p[1:])]
        out.append(tuple(p[0]))
    return out


def stem(c, way, r0, r1, ramp, tones=(4, 3, 2)):
    """Along `way`, r0 thick at its first point to r1 at its last; lit on its left."""
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    for i, (x, y) in enumerate(way):
        r = r0 + (r1 - r0) * i / max(1, len(way) - 1)
        near = np.hypot(xx - x, yy - y) <= max(r, .55)
        u = (xx - x) / max(r, .6)
        c.fill(near, ramp, np.select([u < -.3, u < .45], tones[:2], tones[2]))


def leaf(c, x, y, angle, long, wide, ramp, tones=(4, 3, 2), teeth=0, belly=.42, vein=True):
    """One leaf from its foot at x, y towards `angle` (degrees, 0 to the right, 90 up): the half towards the light is lighter."""
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    a = np.radians(angle)
    out, side = (xx - x) * np.cos(a) - (yy - y) * np.sin(a), (xx - x) * np.sin(a) + (yy - y) * np.cos(a)
    t = np.clip(out / long, 0, 1)
    half = wide * np.where(t < belly, np.sqrt(np.clip(t / belly, 0, 1)), np.clip((1 - t) / (1 - belly), 0, 1) ** .75)
    if teeth: half = half * (1 - .26 * ((t * teeth) % 1))
    m = (out >= 0) & (out <= long) & (np.abs(side) <= np.maximum(half, .5))
    up = side * (1 if np.cos(a) >= 0 else -1) < 0
    c.fill(m, ramp, np.where(up, tones[0], tones[1]))
    if vein and long > 5: c.fill(m & (np.abs(side) < .55) & (t < .86), ramp, tones[2])
    return m


def flower(c, x, y, r, n, ramp, tones=(4, 3, 2), heart=('amber', 4), wide=.42, turn=0, belly=.62, eye=1.2):
    petals(c, x, y, [(turn + 360 / n * k, r, r * wide, belly) for k in range(n)], ramp, tones)
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    if heart: c.fill(np.hypot(xx - x, yy - y) <= eye, *heart)


def rim(c, ramp, t):
    """Its own line, in its own darkest."""
    out = Cel(c.w, c.h)
    edge = grow(c.a) & ~c.a
    out.fill(edge, ramp, t)
    out.put(c, 0, 0)
    return out


# ------------------------------------------------------------------ pressed: 92 x 118, upright, the foot at the bottom

def p_nettle(c):
    way = curve((46, 114), (43, 80), (49, 44), (45, 16)); stem(c, way, 2.2, 1.1, 'mire', (4, 3, 2))
    for k, (y, long) in enumerate(((92, 20), (74, 26), (55, 25), (38, 20), (25, 13))):
        x = min(way, key=lambda p: abs(p[1] - y))[0]
        for s in (0, 180): leaf(c, x, y, s + (1 if s == 0 else -1) * (12 + k * 7), long, long * .32, 'pine', (4, 3, 2), teeth=7)
        for s in (-1, 1): [c.fill(ellipse(c.h, c.w, x + s * (2 + j * 2), y + 1 + j * 1.8, 1.3, 1), 'mire', 4 - j % 2) for j in range(3)]
    for a in (70, 110, 90): leaf(c, 45, 17, a, 11, 3, 'pine', (4, 3, 2), teeth=4)


def p_lookaway(c):
    stem(c, curve((40, 114), (44, 84), (38, 60), (52, 36)), 1.9, 1.1, 'mire')
    for x, y, a, l in ((40, 108, 158, 28), (41, 106, 24, 30), (40, 100, 128, 26), (42, 98, 52, 24)): leaf(c, x, y, a, l, l * .2, 'leaf', (4, 3, 2))
    flower(c, 52, 33, 21, 8, 'lilac', (4, 3, 2), ('amber', 4), .3, 11, .66, 4.2); yy, xx = np.mgrid[0:c.h, 0:c.w]; d = np.hypot(xx - 52, yy - 33); c.fill(d < 3, 'amber', 5); c.fill((d >= 3) & (d < 4.3) & ((xx + yy) % 3 == 0), 'amber', 2)
    stem(c, curve((42, 82), (32, 74), (28, 62)), 1, .8, 'mire'); leaf(c, 28, 63, 102, 13, 3.4, 'lilac', (3, 2, 1)); leaf(c, 28, 64, 74, 8, 2.6, 'mire', (4, 3, 2))


def p_clover(c):
    for k, (foot, mid, top, r) in enumerate((((46, 114), (40, 84), (24, 62), 12), ((46, 114), (48, 80), (47, 40), 15), ((47, 114), (58, 92), (70, 70), 12), ((46, 114), (34, 104), (18, 94), 9))):
        stem(c, curve(foot, mid, top), 1.3, .8, 'mire')
        for j in range(4 if k == 1 else 3):
            a = (45 if k == 1 else 90) + j * (90 if k == 1 else 120) + k * 7
            x, y = top[0] + np.cos(np.radians(a)) * r * .52, top[1] - np.sin(np.radians(a)) * r * .52
            m = ellipse(c.h, c.w, x, y, r * .5, r * .5); yy, xx = np.mgrid[0:c.h, 0:c.w]
            c.fill(m, 'leaf', np.where(xx + yy < x + y - 1, 4, 3)); n = np.abs(np.hypot(xx - top[0], yy - top[1]) - r * .56) < .9; c.fill(m & n, 'leaf', 5); c.line(top[0], top[1], x, y, C('leaf', 2))
    stem(c, curve((47, 114), (64, 74), (68, 38)), 1.1, .9, 'mire'); yy, xx = np.mgrid[0:c.h, 0:c.w]
    for r, t in ((8, 2), (6.4, 3), (4, 4)): petals(c, 68, 32, [(a, r + 1, 1.5, .7) for a in range(0, 360, 24)], 'petal', (t, t, max(1, t - 1)))


def p_mayi(c):
    way = curve((50, 114), (52, 84), (44, 56), (47, 34)); stem(c, way, 2, 1.6, 'mire')
    for x, y, a, l in ((50, 104, 160, 30), (51, 100, 20, 32), (49, 86, 148, 26), (50, 80, 36, 26), (47, 66, 156, 20), (46, 60, 28, 20)): leaf(c, x, y, a, l, l * .2, 'pine', (4, 3, 2), teeth=5)
    yy, xx = np.mgrid[0:c.h, 0:c.w]; m = ellipse(c.h, c.w, 47, 31, 9, 8); c.fill(m, 'mire', np.where(xx + yy < 74, 4, 3)); c.fill(m & ((xx + yy) % 4 == 0) & ((xx - yy) % 4 == 0), 'mire', 1)
    for k, a in enumerate(range(20, 165, 9)): r = np.radians(a); c.line(47 + np.cos(r) * 6, 26 - np.sin(r) * 2, 47 + np.cos(r) * 15, 26 - np.sin(r) * 17, C('lilac', (2, 3, 1)[k % 3])); c.line(46.4 + np.cos(r) * 6, 26 - np.sin(r) * 2, 46.4 + np.cos(r) * 13, 26 - np.sin(r) * 14, C('lilac', (3, 2, 2)[k % 3]))


def p_grumble(c):
    for a, l in ((118, 34), (96, 42), (74, 40), (54, 30), (142, 24)): leaf(c, 46, 48, a, l, l * .17, 'leaf', (4, 3, 2))
    for s in (-1, 1): stem(c, curve((46, 50), (46 + s * 12, 66), (46 + s * 16, 84), (46 + s * 9, 104)), 3.6, .7, 'madder', (4, 3, 2))
    stem(c, curve((46, 46), (47, 66), (43, 86), (47, 112)), 7.4, .8, 'madder', (4, 3, 2)); yy, xx = np.mgrid[0:c.h, 0:c.w]
    for y, l in ((54, 9), (60, 7), (68, 7), (76, 5), (84, 4)): c.line(46 - l + 3, y, 46 + l // 2, y + 1, C('madder', 1))
    for x, y, x2, y2 in ((52, 62, 62, 66), (40, 70, 30, 74), (49, 78, 58, 84), (42, 88, 36, 94)): c.line(x, y, x2, y2, C('madder', 3)); c.line(x2, y2, x2 + np.sign(x2 - x) * 4, y2 + 4, C('madder', 2))


def p_lily(c):
    way = curve((46, 114), (38, 88), (50, 62), (46, 40)); stem(c, way, 1.9, 1.5, 'mire'); yy, xx = np.mgrid[0:c.h, 0:c.w]
    for x, y, rx, ry, s in ((24, 92, 17, 11, 1), (70, 98, 16, 10, -1)):
        m = ellipse(c.h, c.w, x, y, rx, ry) & ~poly(c.h, c.w, [(x + s * 3, y), (x + s * 20, y - 5), (x + s * 20, y + 4)]); c.fill(m, 'pine', np.where(yy < y - 1, 4, 3)); [c.fill(m & (np.abs((yy - y) * np.cos(a) - (xx - x) * np.sin(a)) < .5) & ((xx - x) * np.cos(a) + (yy - y) * np.sin(a) > 0), 'pine', 2) for a in np.radians((20, 70, 120, 170, 220, 270, 320))]; stem(c, curve((46, 112), ((46 + x) / 2, 110), (x, y)), .8, .8, 'mire')
    for r, n, turn, t in ((25, 9, 0, (4, 3, 2)), (19, 8, 20, (5, 4, 3)), (12, 7, 5, (5, 4, 3))): petals(c, 46, 36, [(turn + 360 / n * k, r, r * .25, .58) for k in range(n)], 'ice', t)
    c.fill(np.hypot(xx - 46, yy - 36) < 4, 'amber', 4); c.fill(np.hypot(xx - 45, yy - 35) < 2.2, 'amber', 5)


def p_frost(c):
    way = curve((50, 114), (54, 80), (36, 50), (44, 10)); stem(c, way, 1.5, .7, 'ice', (4, 3, 2))
    for k, (x, y) in enumerate(way[3:-1:2]):
        l = 27 * np.sin(np.pi * (.12 + .8 * k / 18)) ** .8
        for s in (-1, 1):
            a = 90 - s * (58 - k * 1.1); leaf(c, x, y, a, l, 1.9, 'ice', (4, 3, 2), vein=False)
            for j in range(2, int(l / 4)):
                u = j * 4 / l; px, py = x + np.cos(np.radians(a)) * l * u, y - np.sin(np.radians(a)) * l * u
                for t in (-1, 1): b = np.radians(a + t * 46); n = 4.4 * (1 - u) + 1; c.line(px, py, px + np.cos(b) * n, py - np.sin(b) * n, C('ice', 3 if t > 0 else 4))


def p_samphire(c):
    def part(x, y, a, l, r, left):
        r2 = np.radians(a); n = max(2, int(l / 6))
        for j in range(n):
            px, py = x + np.cos(r2) * l * j / n, y - np.sin(r2) * l * j / n; leaf(c, px, py, a, l / n + 1.6, r, 'grass', (4, 3, 2), belly=.6, vein=False)
        ex, ey = x + np.cos(r2) * l, y - np.sin(r2) * l
        if left:
            for s in (-1, 1): part(x + np.cos(r2) * l * .55, y - np.sin(r2) * l * .55, a + s * 42, l * .62, r * .82, left - 1)
            part(ex, ey, a + 5, l * .6, r * .86, left - 1)
        else: c.dot(ex, ey, C('petal', 2)); c.dot(ex, ey - 1, C('petal', 1))
    part(46, 114, 92, 44, 3, 3)


def p_moss(c):
    """Cushions nearly black, and the small coals it holds up, each nodding on its thread: too fine for a line round them."""
    g = rng(11); back, front = ((22, 88, 15, 11), (44, 82, 18, 13), (68, 87, 16, 11)), ((14, 97, 11, 8), (33, 98, 15, 10), (56, 98, 16, 10), (77, 97, 12, 8))
    def threads(n, low, high):
        for k in range(n):
            x = 9 + (k + .5) * 74 / n + g.integers(-2, 3); base = 92 - 9 * np.cos((x - 46) / 24); top = base - g.integers(low, high); way = 1 if k % 3 else -1
            path = curve((x, base), (x - way, (base + top) / 2), (x + way, top - 3), (x + 4 * way, top)); [c.dot(round(px), round(py), C('rust', 2 + (i < 22))) for i, (px, py) in enumerate(path)]
            tx, ty = round(x + 4 * way), round(top); t = 1 + k % 2; c.dot(tx, ty, C('flame', t)); c.dot(tx + way, ty + 1, C('flame', t)); c.dot(tx, ty + 1, C('flame', t + 1)); c.dot(tx + way, ty + 2, C('flame', 0)); c.dot(tx, ty + 2, C('flame', t))
    def cushions(all_):
        yy, xx = np.mgrid[0:c.h, 0:c.w]; part = Cel(c.w, c.h)
        for x, y, rx, ry in all_:
            m = ellipse(c.h, c.w, x, y, rx, ry); u = (xx - x) / rx * .6 + (yy - y) / ry; part.fill(m, 'mire', np.select([u < -.35, u < .35], (2, 1), 0))
            for _ in range(int(rx * 2.6)):
                a, r = g.uniform(0, 2 * np.pi), g.uniform(.1, .95); px, py = x + np.cos(a) * r * rx, y + np.sin(a) * r * ry; t = 3 if np.cos(a) * r * .6 + np.sin(a) * r < -.3 else 2 if np.sin(a) * r < .4 else 1
                part.line(px, py, px - 1.6, py - 2.4, C('mire', t)); part.line(px, py, px + 1.6, py - 2.4, C('mire', t))
        c.put(rim(part, 'mire', 0), 0, 0)
    threads(9, 26, 40); cushions(back); threads(11, 15, 30); cushions(front); threads(8, 8, 15)


def p_forget(c):
    for a, l in ((158, 22), (24, 24), (130, 26), (54, 22)): leaf(c, 45, 110, a, l, l * .17, 'leaf', (4, 3, 2))
    for k, (mid, top) in enumerate((((40, 84), (27, 58)), ((48, 80), (48, 40)), ((56, 86), (68, 62)), ((44, 90), (37, 74)))):
        way = curve((45, 112), mid, top); stem(c, way, 1.2, .7, 'mire'); leaf(c, way[20][0], way[20][1], 150 if k % 2 else 32, 11, 2.3, 'leaf', (4, 3, 2))
        for dx, dy, r in ((0, 0, 6.2), (-8, 4, 5.2), (8, 3, 5.2), (-3, -8, 5), (6, -7, 4.4))[:5 if k < 3 else 2]: flower(c, top[0] + dx, top[1] + dy, r, 5, 'blue', (3, 2, 1), ('amber', 4), .5, k * 17 + dx * 5, .6, 1.3); c.dot(round(top[0] + dx), round(top[1] + dy), C('amber', 5))


PRESSED = {'nettle': (p_nettle, (46, 88), -4), 'lookaway': (p_lookaway, (43, 90), 5), 'clover': (p_clover, (46, 96), -3), 'may_i': (p_mayi, (50, 92), 4), 'grumbler': (p_grumble, (46, 62), -5),
           'eleven_lily': (p_lily, (45, 78), 3), 'frost_fern': (p_frost, (50, 92), -4), 'samphire': (p_samphire, (46, 96), 4), 'ember_moss': (p_moss, (46, 92), -3), 'forget_me_not': (p_forget, (45, 98), 4)}


def sheet(name):
    """Her paper, the plant on it a little faded, its shade, and the strip that holds it: two dabs of glue, never straight."""
    draw, (sx, sy), tilt = PRESSED[name]
    c = Cel(132, 172)
    h, w = c.h, c.w
    yy, xx = np.mgrid[0:h, 0:w]
    g = rng(sum(map(ord, name)))
    edge = np.cumsum(g.integers(-1, 2, 400)); edge = np.clip(edge - np.round(np.convolve(edge, np.ones(21) / 21, 'same')).astype(int), -1, 1)
    page = (xx >= 2 + np.maximum(0, edge[yy])) & (xx <= w - 3 - np.maximum(0, edge[yy + 190])) & (yy >= 2 + np.maximum(0, edge[xx + 20])) & (yy <= h - 3 - np.maximum(0, edge[xx + 210]))
    c.fill(page, 'plaster', 4)
    c.fill(page & ~(move(page, 0, -2) & move(page, -2, 0)), 'plaster', 3); c.fill(page & (np.abs(yy - h * .5) < .6) & (xx % 7 < 5), 'plaster', 3)
    for k in range(5): x, y = int(g.integers(8, w - 8)), int(g.integers(8, h - 8)); c.fill(np.hypot(xx - x, yy - y) < 1.2 + k % 2, 'pale', 3)
    plant = Cel(92, 118); draw(plant)
    line = {'grumbler': ('madder', 0), 'ember_moss': None, 'frost_fern': ('ice', 1), 'eleven_lily': ('ice', 0), 'samphire': ('grass', 0)}.get(name, ('leaf', 1))
    plant = rim(plant, *line) if line else plant
    big_ = Cel(w, h); big_.put(plant, 20, 10)
    c.fill(move(big_.a, 2, 2) & ~big_.a & page, 'plaster', 3); c.fill(move(big_.a, 1, 1) & ~big_.a & page, 'plaster', 2)
    c.put(big_, 0, 0)
    a = np.radians(tilt); cx, cy = sx + 20, sy + 10
    u, v = (xx - cx) * np.cos(a) + (yy - cy) * np.sin(a), -(xx - cx) * np.sin(a) + (yy - cy) * np.cos(a)
    strip = (np.abs(u) < 22 + (yy % 3 == 0)) & (np.abs(v) < 4.2)
    c.fill(move(strip, 1, 2) & ~strip, 'plaster', 2); c.fill(strip, 'plaster', 5); c.fill(strip & (v > 3.1), 'plaster', 3); c.fill(strip & (np.abs(u) > 17) & (np.abs(v) < 2.4), 'pale', 4); c.fill(strip & (np.abs(u) < 12) & (np.abs(v) < .6) & (np.floor(u) % 4 != 0), 'umber', 2)
    ink(c)
    return c, dict(foot=[66, 170])


# ------------------------------------------------------------------ where they grow

def out(draw, w, h):
    c = Cel(w + 3, h + 3); draw(c)
    ink(c)
    return c


def w_nettle(bent):
    """Broad toothed leaves in pairs, well apart on a stem that shows between them: drawn narrow and close, it was a little fir."""
    def d(c):
        way = curve((14, 31), (13, 22), (14 + bent * 2, 5 + bent * 2)); stem(c, way, 1.2, .8, 'mire', (4, 3, 2))
        for y, long, up in ((25, 8.5, 12), (18, 11.5, 24), (11, 8.5, 34)):
            x = min(way, key=lambda q: abs(q[1] - y))[0]
            for s in (0, 180): leaf(c, x, y, s + (1 if s == 0 else -1) * (up - bent * 30), long, long * .36, 'grass', (3, 1, 0), teeth=4, vein=False)
            if y < 20: [c.dot(int(x + s * 3), int(y + 2 + j), C('mire', 4 - j % 2)) for s in (-1, 1) for j in range(3 if s < 0 else 2)]
        for a in (55, 125, 90): leaf(c, *way[-1], a, 4, 1.5, 'grass', (4, 3, 2), vein=False)
    return out(d, 28, 32)


def w_lookaway(open_):
    def d(c):
        stem(c, curve((11, 24), (12, 18), (10, 10 if open_ else 12)), .8, .6, 'mire'); [leaf(c, 11, 24, a, 8, 2, 'leaf', (4, 3, 2), vein=False) for a in (160, 22, 128, 54)]
        if open_: flower(c, 11, 9, 7.4, 8, 'lilac', (4, 3, 2), ('amber', 5), .34, 11, .6, 2)
        else: leaf(c, 10, 13, 92, 8.4, 2.8, 'lilac', (3, 2, 1)); leaf(c, 9, 14, 104, 5, 1.8, 'mire', (4, 3, 2), vein=False); leaf(c, 11, 14, 74, 5, 1.8, 'mire', (4, 3, 2), vein=False)
    return out(d, 23, 28)


def trefoil(c, x, y, r, angles):
    """Its leaves round their stalk, each with the pale crook on it, the ones towards the light lighter."""
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    for a in angles:
        px, py = x + np.cos(np.radians(a)) * r * .95, y - np.sin(np.radians(a)) * r * .8
        m = ellipse(c.h, c.w, px, py, r * .86, r * .76); c.fill(m, 'leaf', np.where((xx - px) + (yy - py) < .4, 4, 3))
        if r > 2.5: c.fill(m & (np.abs(np.hypot(xx - x, (yy - y) * 1.15) - r * .95) < .55), 'leaf', 5)
    c.dot(round(x), round(y), C('leaf', 1))


def w_clover(up):
    """Four leaves, and it knows it; off the ground, the two roots it goes on."""
    def d(c):
        y0 = 19 - up * 2
        stem(c, curve((12, y0), (13, y0 - 6), (12, y0 - 10)), .6, .5, 'mire'); stem(c, curve((12, y0), (8, y0 - 1), (5, y0 - 5)), .5, .5, 'mire'); stem(c, curve((12, y0), (17, y0 - 1), (19, y0 - 6)), .5, .5, 'mire')
        trefoil(c, 5, y0 - 6, 2.2, (90, 210, 330)); trefoil(c, 19, y0 - 7, 2.2, (90, 210, 330)); trefoil(c, 12, y0 - 11, 3.9, (45, 135, 225, 315))
        if up: c.line(11, y0, 9, y0 + 3, C('pale', 2)); c.line(13, y0, 15, y0 + 3, C('pale', 2))
    return out(d, 24, 24)


def w_mayi(bow):
    """A thistle of good family. It thinks it over standing up."""
    def d(c):
        tip = [(13, 9), (16, 9), (21, 13)][bow]; way = curve((12, 31), (12, 20), (12 + bow, 11), tip); stem(c, way, 1, .9, 'mire')
        for i, a, l in ((6, 158, 9), (8, 22, 9), (16, 150, 7.4), (19, 30, 7.4)): leaf(c, *way[i], a, l, 2.2, 'pine', (4, 3, 2), teeth=3, vein=False)
        x, y = tip; turn = [0, 24, 62][bow]
        c.fill(ellipse(c.h, c.w, x, y, 3.3, 3), 'mire', 4); c.fill(ellipse(c.h, c.w, x + .8, y + .8, 2.4, 2), 'mire', 3)
        for k, a in enumerate(range(35, 150, 16)): r = np.radians(a - turn); c.line(x + np.cos(r) * 2.4, y - np.sin(r) * 2, x + np.cos(r) * 6.4, y - np.sin(r) * 7, C('lilac', (2, 3, 1)[k % 3]))
    return out(d, 31, 34)


def w_grumbler(k):
    """The earth over it, breathing. Nobody has ever heard it say anything nice."""
    def d(c):
        rise = [0, 1.4, 3, 5.4, 8][k]; yy, xx = np.mgrid[0:c.h, 0:c.w]; m = ellipse(c.h, c.w, 16, 30, 12.5, 5 + rise * .7) & (yy < 31); c.fill(m, 'soil', np.where((xx - 16) * .5 + (yy - 28) * 1.3 < -3.4, 4, 3)); c.fill(m & (yy > 28), 'soil', 2)
        for x, y in ((8, 28), (21, 27), (24, 29), (12, 26)): c.rect(x, y - int(rise * .4), x + 1, y - int(rise * .4), C('soil', 5))
        top = 27 - rise * 1.3
        if k > 2: stem(c, [(16, top + j) for j in range(0, int(rise))], 2.8, 3.4, 'madder', (4, 3, 2)); c.line(14, int(top + 3), 17, int(top + 3), C('madder', 1))
        for a, l in ((140, 9), (112, 12), (88, 13), (62, 12), (36, 9)): leaf(c, 16, top, a, l, 2.2, 'leaf', (4, 3, 2), vein=False)
    return out(d, 33, 34)


def root_out():
    def d(c):
        for a, l in ((130, 8), (104, 11), (80, 11), (54, 8)): leaf(c, 11, 12, a, l, 2, 'leaf', (4, 3, 2), vein=False)
        stem(c, curve((11, 12), (12, 20), (9, 28)), 3.4, .7, 'madder', (4, 3, 2)); stem(c, curve((11, 15), (16, 20), (17, 26)), 1.5, .5, 'madder', (4, 3, 2)); stem(c, curve((11, 15), (6, 19), (5, 23)), 1.4, .5, 'madder', (4, 3, 2)); c.line(9, 15, 12, 15, C('madder', 1)); c.line(10, 19, 12, 19, C('madder', 1))
    return out(d, 23, 32)


def w_lily(k):
    c = Cel(33, 26); yy, xx = np.mgrid[0:26, 0:33]
    for x, y, rx, ry in ((8, 20, 6.4, 2.8), (25, 21, 6, 2.6)): m = ellipse(26, 33, x, y, rx, ry); c.fill(m, 'pine', np.where(yy < y, 4, 3)); c.line(x, y, x + 5, y - 1, C('pine', 2))
    stem(c, [(16, y) for y in range(13, 23)], .8, .8, 'mire')
    if k == 0: leaf(c, 16, 15, 90, 9, 2.8, 'ice', (3, 2, 1)); leaf(c, 15, 16, 104, 6, 1.9, 'mire', (4, 3, 2), vein=False); leaf(c, 17, 16, 76, 6, 1.9, 'mire', (4, 3, 2), vein=False)
    else:
        r = 8 if k == 1 else 11
        petals(c, 16, 13, [(180 + a, r, 2.6, .6) for a in ((20, 50, 90, 130, 160) if k == 1 else (-8, 20, 48, 75, 105, 132, 160, 188))], 'ice', (4, 3, 2)); petals(c, 16, 13, [(180 + a, r * .7, 2, .6) for a in (35, 70, 110, 145)], 'ice', (5, 4, 3)); c.fill(ellipse(26, 33, 16, 12, 2, 1.5), 'amber', 5)
        if k == 2: c.glow = np.where(c.a & ((c.c // 8 == RAMP['ice']) | (c.c // 8 == RAMP['amber'])), c.c, -1)
    glow = c.glow.copy() if k == 2 else None
    ink(c)
    if k == 2: c.glow = glow
    return c


def w_frost(k):
    """Drawn by the cold on a pane, a quarter at a time; whole first."""
    c = Cel(21, 23); far = [40, 10, 20, 30][k]
    for way, l, arms in ((curve((1, 21), (5, 17), (10, 11), (17, 1)), 5.6, (104, -14)), (curve((8, 21), (12, 20), (16, 17), (19, 12)), 3.2, (96, -20))):
        for i, (x, y) in enumerate(way[:far]):
            if i % 5 == 3:
                for a in arms:
                    r = np.radians(a); q = l * np.sin(np.pi * (.22 + .7 * i / 40)); c.line(x, y, x + np.cos(r) * q, y - np.sin(r) * q, C('ice', 3)); c.dot(x + np.cos(r) * q, y - np.sin(r) * q, C('ice', 5))
        for x, y in way[:far]: c.dot(x, y, C('ice', 5))
    c.glow = c.c.copy()
    return c


def sash():
    """An old glazed door somebody means to hang one day, up to its panel in the snow: the coldest glass in Frostgate."""
    c = Cel(30, 50); yy, xx = np.mgrid[0:50, 0:30]
    c.rect(2, 3, 27, 46, C('timber', 3)); c.rect(2, 3, 3, 46, C('timber', 4)); c.rect(2, 3, 27, 3, C('timber', 5)); c.rect(26, 4, 27, 46, C('timber', 2))
    c.rect(5, 6, 24, 28, C('ice', 0)); g = (xx >= 5) & (xx <= 24) & (yy >= 6) & (yy <= 28); c.fill(g & ((xx + yy) % 23 < 4) & (xx + yy > 20), 'ice', 1); c.rect(5, 6, 24, 6, C('timber', 1)); c.rect(5, 6, 5, 28, C('timber', 1))
    c.rect(5, 32, 24, 43, C('timber', 2)); c.rect(7, 34, 22, 41, C('timber', 3)); c.rect(7, 34, 22, 34, C('timber', 1)); c.rect(7, 34, 7, 41, C('timber', 1)); c.rect(23, 30, 24, 31, C('amber', 3))
    c.fill((yy < 4) & (yy >= 3 - (np.sin(xx * .55) > -.2)) & (xx > 1) & (xx < 28), 'ice', 5)
    ink(c)
    c.fill(ellipse(50, 30, 14.5, 46.5, 13.5, 2.9) & (yy < 49), 'ice', 4); c.fill(ellipse(50, 30, 12, 45.6, 10, 1.7), 'ice', 5)
    return c, dict(foot=[14, 47])


def w_samphire():
    def d(c):
        for x, a, l in ((8, 110, 9), (12, 92, 12), (16, 72, 10), (11, 128, 7), (15, 52, 7)):
            r = np.radians(a); bx, by = x, 18
            for j in range(3): px, py = bx + np.cos(r) * l * j / 3, by - np.sin(r) * l * j / 3; leaf(c, px, py, a, l / 3 + 1.4, 1.5, 'grass', (5, 4, 3), vein=False)
            leaf(c, bx + np.cos(r) * l * .5, by - np.sin(r) * l * .5, a - 48, l * .5, 1.2, 'grass', (4, 3, 2), vein=False); c.dot(bx + np.cos(r) * (l + .6), by - np.sin(r) * (l + .6), C('petal', 2))
    return out(d, 26, 21)


def w_wave(k):
    """The sea, as far as it comes."""
    c = Cel(40, 18); yy, xx = np.mgrid[0:18, 0:40]; lip = 5 + k * 2 + np.round(np.sin(xx * .4 + k) * 1.2)
    m = (yy >= lip) & (yy < 16) & (np.abs(xx - 19.5) < 18 - np.abs(yy - 10) * .7); c.fill(m, 'water', 3); c.fill(m & (yy < lip + 1), 'water', 5); c.fill(m & (yy == lip + 3) & ((xx + k * 3) % 9 < 4), 'water', 4)
    return c


TUFTS = ((5, 14, 4, 3), (11, 12, 4.6, 3.6), (18, 13, 4.6, 3.4), (24, 14.5, 3.6, 2.6), (8, 16, 4, 2.4), (15, 16.4, 5, 2.6), (21, 16.6, 4, 2.2))


def tufts(c, all_, scale=1, ramp='cinder', tones=(4, 3, 2)):
    """Cushions of a moss that came back first: black as what it grows on, and lit from inside."""
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    for x, y, rx, ry in all_:
        x, y, rx, ry = (v * scale for v in (x, y, rx, ry))
        m = ellipse(c.h, c.w, x, y, rx, ry); u = (xx - x) / rx + (yy - y) / ry
        c.fill(m, ramp, np.select([u < -.6, u < .25], tones[:2], tones[2])); c.fill(m & (u > .95), 'rust', 2); c.fill(m & (u < .2) & ((xx * 3 + yy * 5) % 11 == 0), 'rust', 3)


def w_moss(k):
    """Black as what it grows on, a green one sees at the second look, and a hundred small coals held up on threads."""
    c = out(lambda c: tufts(c, TUFTS, ramp='mire', tones=(2, 1, 0)), 29, 21)
    for i, (x, top) in enumerate(((3, 10), (5, 8), (7, 9), (9, 6), (10, 8), (12, 7), (14, 5), (15, 8), (17, 7), (19, 6), (20, 8), (22, 7), (24, 9), (26, 10))):
        c.line(x, 13 - (i % 3), x, top + 1, C('rust', 2)); c.dot(x, top, C('flame', 1 + (i * 2 + k) % 3))
        if i % 3 == 1: c.dot(x + 1, top, C('flame', 0))
    c.glow = np.where(c.c // 8 == RAMP['flame'], c.c, -1); return c


def w_forget():
    def d(c):
        for a in (165, 20, 130, 50): leaf(c, 9, 14, a, 6, 1.4, 'leaf', (4, 3, 2), vein=False)
        for x, y in ((5, 7), (10, 4), (14, 8), (8, 10)):
            c.line(9, 14, x, y, C('mire', 3)); [c.dot(x + dx, y + dy, C('blue', 3 if dy < 0 or dx < 0 else 2)) for dx, dy in ((-1, 0), (1, 0), (0, -1), (0, 1))]; c.dot(x, y, C('amber', 5))
    return out(d, 20, 18)


# ------------------------------------------------------------------ what came of them

def bunches():
    """Hung head down at the window, out of the cat's reach."""
    c = Cel(38, 24); c.line(2, 3, 35, 3, C('timber', 3)); c.line(2, 2, 35, 2, C('timber', 4))
    for x, ramp, t, tip in ((8, 'pine', (4, 3, 2), None), (18, 'leaf', (4, 3, 2), ('lilac', 3)), (28, 'mire', (4, 3, 2), ('petal', 2))):
        def one(n, x=x, ramp=ramp, t=t, tip=tip):
            for j, a in enumerate((-116, -108, -99, -90, -82, -73, -64)): leaf(n, x, 6, a, (10, 13, 11, 14, 11, 13, 9)[j], 1.15, ramp, (t[j % 2], t[1 + j % 2], t[2]), vein=False)
            if tip: [n.rect(int(x + np.cos(np.radians(a)) * 11), int(7 + np.sin(np.radians(a)) * 11), int(x + np.cos(np.radians(a)) * 11) + 1, int(7 + np.sin(np.radians(a)) * 11) + 1, C(*tip)) for a in (62, 78, 92, 106, 120)]
        lay(c, one); c.rect(x - 1, 4, x + 1, 7, C('red', 2)); c.dot(x - 1, 5, C('red', 3))
    ink(c)
    return c, dict(foot=[18, 22])


def red_wool():
    """It was RED. It is now."""
    c = Cel(50, 38)
    for x in (4, 44): c.rect(x, 5, x + 1, 33, C('timber', 3)); c.rect(x, 5, x, 33, C('timber', 4))
    c.rect(3, 6, 46, 7, C('timber', 4)); c.rect(3, 7, 46, 7, C('timber', 2))
    for k, x in enumerate((9, 17, 25, 33)):
        def skein(n, x=x, k=k):
            long = (19, 22, 18, 21)[k]; m = ellipse(38, 50, x + 3, 8 + long / 2, 3.6, long / 2); n.fill(m, 'red', 2); yy, xx = np.mgrid[0:38, 0:50]; n.fill(m & (xx < x + 2.4), 'red', 3); n.fill(m & (xx > x + 4.6), 'red', 1); n.fill(m & ((xx + yy // 3) % 3 == 0) & (xx > x + .5), 'red', 1); n.rect(x + 1, 12, x + 5, 13, C('plaster', 4))
        lay(c, skein)
    for x, y in ((12, 33), (20, 34), (29, 33)): c.rect(x, y, x + 2, y, C('red', 2))
    ink(c)
    return c, dict(foot=[24, 33])


def garden(age, winter=False):
    """A bed of remedies, edged with split hazel: just sown (-1), what came up, in leaf, in flower; and asleep under straw."""
    w, h = 68, 48
    c = Cel(w, h); yy, xx = np.mgrid[0:h, 0:w]
    bed = (xx > 2) & (xx < w - 4) & (yy > 21) & (yy < 44); c.fill(bed, 'soil', 3); c.fill(bed & (yy % 6 < 2), 'soil', 2); c.fill(bed & (yy % 6 == 3) & (xx % 5 != 0), 'soil', 4)
    def hazel(y):
        for x in range(3, w - 3, 8): c.rect(x, y - 4, x + 1, y + 1, C('timber', 3)); c.dot(x, y - 4, C('timber', 5))
        for j, t in ((0, 4), (-2, 3)): [c.line(x, y + j - (i % 2), x + 7, y + j - ((i + 1) % 2), C('timber', t)) for i, x in enumerate(range(3, w - 9, 8))]
    hazel(22)
    kinds = [('sage', 9, 30), ('lavender', 22, 30), ('marigold', 36, 30), ('foxglove', 50, 29), ('daisy', 15, 40), ('thyme', 30, 40), ('balm', 43, 40), ('marigold', 57, 40)]
    for k, (kind, x, y) in enumerate(kinds):
        def clump(n, kind=kind, x=x, y=y, k=k):
            if winter:
                n.fill(ellipse(h, w, x, y, 5.6, 2.8), 'straw', 3); [n.line(x - 5 + j * 2, y + 1 - j % 2, x - 3 + j * 2, y - 2, C('straw', 4 if j % 2 else 5)) for j in range(5)]; return
            if age == 0: n.rect(x, y - 2, x, y + 1, C('leaf', 3)); leaf(n, x, y - 1, 28 + k * 7 % 20, 4, 1, 'leaf', (5, 4, 3), vein=False); leaf(n, x, y, 152 - k * 5 % 20, 3, .9, 'leaf', (4, 4, 3), vein=False); return
            s = .62 if age == 1 else 1
            ramp = {'sage': 'mire', 'lavender': 'pine', 'thyme': 'pine', 'balm': 'grass'}.get(kind, 'leaf'); tall = {'foxglove': 7, 'lavender': 8, 'sage': 7, 'thyme': 5}.get(kind, 6) * s
            for a in range(15, 170, 22): leaf(n, x, y + 1, a, tall * (1.1 - abs(a - 90) / 400), 1.7 * s + .2, ramp, (4, 3, 2), vein=False)
            if age < 2: return
            if kind == 'lavender':
                for j, (dx, top) in enumerate(((-6, 9), (-4, 12), (-2, 10), (0, 14), (2, 11), (4, 13), (6, 9))): n.line(x + dx * .5, y - 5, x + dx, y - top + 4, C('pine', 4)); [n.dot(x + dx, y - top + q, C('lilac', (3, 2, 3, 1)[(q + j) % 4])) for q in range(5)]; n.dot(x + dx - (j % 2), y - top + 2, C('lilac', 2))
            elif kind == 'marigold': [(n.fill(ellipse(h, w, x + dx, y + dy, 2.1, 1.8), 'amber', 3), n.fill(ellipse(h, w, x + dx - .4, y + dy - .4, 1.3, 1), 'amber', 4), n.dot(x + dx, y + dy, C('rust', 3))) for dx, dy in ((-4, -5), (0, -8), (4, -5))]
            elif kind == 'daisy': [(n.fill(ellipse(h, w, x + dx, y + dy, 1.9, 1.6), 'plaster', 5), n.dot(x + dx, y + dy, C('amber', 4))) for dx, dy in ((-4, -6), (1, -8), (5, -5), (-1, -4))]
            elif kind == 'foxglove':
                for dx, t in ((-4, 12), (1, 16), (5, 11)):
                    n.line(x + dx, y - 4, x + dx, y - t, C('leaf', 4))
                    for q in range(0, t - 4, 2): n.rect(x + dx - (q // 2 % 2), y - 5 - q, x + dx + 1 - (q // 2 % 2) * (q < t - 7), y - 5 - q, C('petal', 2 if q % 4 else 3)); n.dot(x + dx + (q // 2 % 2), y - 4 - q, C('petal', 1))
            elif kind == 'thyme': [n.dot(x + dx, y + dy, C('petal', 3)) for dx, dy in ((-4, -2), (-2, -4), (0, -5), (2, -4), (4, -2), (1, -2))]
            elif kind == 'sage': [n.dot(x + dx, y + dy, C('blue', 2)) for dx, dy in ((-3, -6), (0, -8), (3, -7), (-1, -5))]
        if age >= 0: lay(c, clump, line=('leaf', 0) if not winter else ('straw', 1))
    hazel(44)
    ink(c)
    return c, dict(foot=[33, 45])


def roomy(pieces):
    """One empty pixel more all round, and the foot moved with it."""
    out = {}
    for name, (cels, facts) in pieces.items():
        wide = []
        for c in cels if isinstance(cels, list) else [cels]:
            n = Cel(c.w + 2, c.h + 2); n.put(c, 1, 1); n.glow[1:-1, 1:-1] = c.glow; wide.append(n)
        out[name] = (wide, dict(facts, foot=[facts['foot'][0] + 1, facts['foot'][1] + 1]))
    return out


if __name__ == '__main__':
    to = sys.argv[1] if len(sys.argv) > 1 else WORLD
    f = lambda *cels: list(cels)
    pack('herbs', roomy({
        'nettle': (f(w_nettle(0), w_nettle(1)), dict(foot=[14, 30])), 'lookaway': (f(w_lookaway(False), w_lookaway(True)), dict(foot=[11, 25])), 'clover': (f(w_clover(0), w_clover(1)), dict(foot=[10, 18])),
        'may_i': (f(w_mayi(0), w_mayi(1), w_mayi(2)), dict(foot=[12, 32])), 'grumbler': ([w_grumbler(k) for k in range(5)], dict(foot=[16, 31])), 'root_out': (root_out(), dict(foot=[10, 29])),
        'eleven_lily': (f(w_lily(0), w_lily(1), w_lily(2)), dict(foot=[16, 23])), 'frost_fern': ([w_frost(k) for k in range(4)], dict(foot=[10, 21])), 'samphire': (w_samphire(), dict(foot=[12, 18])),
        'wave': ([w_wave(k) for k in range(4)], dict(foot=[19, 14])), 'ember_moss': ([w_moss(k) for k in range(3)], dict(foot=[14, 18])), 'forget_me_not': (w_forget(), dict(foot=[9, 15])),
        'sash': sash(), 'bunches': bunches(), 'red_wool': red_wool(), 'garden': ([garden(-1)[0], garden(0)[0], garden(1)[0], garden(2)[0], garden(2, True)[0]], dict(foot=[33, 45]))}), to)
    pack('herbarium', {name: sheet(name) for name in PRESSED}, to)
