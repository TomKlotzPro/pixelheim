"""The glass island (features/isle_smoke): its black sand and its pools, the small volcano with the glassblower's mouth in its foot,
the globes hung along every path, the crooked tree, and who sits in the hot water. `python isle_smoke.py` draws assets/world/isle_smoke."""
from things_village import *

FAMILY = 'isle_smoke'
SKETCH = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../maps-src/isle_smoke.txt')
K = 'basalt'
# The colours of glass, as Glass.GRAINS has them: a ramp each.
GLASS = ('soul', 'gold', 'jelly', 'scorched', 'umbra', 'ice')
CONE = (17, 12.6)                                                    # the middle of its foot, in cells
# Each pool: its middle and its two halves, in cells.
POOLS = ((8.0, 13.4, 2.7, 1.8), (11.5, 16.7, 1.9, 1.2), (26.9, 8.9, 1.7, 1.1))


def land():
    rows = open(SKETCH, encoding='utf-8').read().split('map\n')[1].split('\n')
    return np.array([[ch == 's' for ch in row.ljust(34, '_')[:34]] for row in rows[:26]])


def blur(a, n):
    for axis in (0, 1):
        k = np.ones(2 * n + 1) / (2 * n + 1)
        a = np.apply_along_axis(lambda v: np.convolve(np.pad(v, n, 'edge'), k, 'valid'), axis, a)
    return a


def ground():
    """All of it seen from above, flat: sand as black as it comes, warmer towards the fire, raked by the wind, wet at the sea."""
    cells = land()
    m = np.kron(cells, np.ones((16, 16)))
    h, w = m.shape
    c = Cel(w, h)
    yy, xx = np.mgrid[0:h, 0:w]
    soft = blur(blur(m, 6), 5)
    shape = soft + (noise(h, w, 9, 3) - .5) * .12
    c.fill(shape > .46, 'cinder', 2)                                  # wet, where the sea has just been
    c.fill(shape > .56, 'soot', 0)
    dry = shape > .68
    n, fine = noise(h, w, 46, 11, 20), noise(h, w, 13, 12, 5)
    c.fill(dry, 'jet', np.where(n + fine * .3 > .78, 2, 1))
    warm = ellipse(h, w, CONE[0] * 16, CONE[1] * 16 + 20, 176, 92) & dry
    ember = np.hypot((xx - CONE[0] * 16) / 178., (yy - CONE[1] * 16 - 20) / 94.) + (fine - .5) * .5
    c.fill(warm & (ember < .8), K, np.where(n + fine * .3 > .8, 1, 0))
    c.fill(warm & (ember < .34), K, np.where(fine > .45, 2, 1))
    g = rng(5)
    for _ in range(120):                                              # the wind's rake: long bent strokes, a light one over its shade
        x, y, long = int(g.integers(20, w - 60)), int(g.integers(20, h - 20)), int(g.integers(14, 46))
        for i in range(long):
            yy0 = y + int(round(2.2 * np.sin(i / 9. + x)))
            if x + i < w and 0 < yy0 < h - 1 and dry[yy0, x + i] and dry[yy0 + 1, x + i]:
                c.c[yy0, x + i] = shift(c.c[yy0, x + i], 1)
    for _ in range(230):                                              # glass that did not make it: a glint and its dark
        x, y = int(g.integers(20, w - 20)), int(g.integers(20, h - 20))
        if dry[y, x]:
            r = GLASS[int(g.integers(len(GLASS)))]
            c.dot(x, y, C(r, 3)); c.dot(x + 1, y, C(r, 2)); c.dot(x + 1, y + 1, C('jet', 0))
            if g.random() < .3:
                c.glow[y, x] = C(r, 3)
    path(c, dry)
    for i, p in enumerate(POOLS):
        cx, cy, rx, ry = [round(v * 16) for v in p]
        one = Cel(rx * 2 + 40, ry * 2 + 40)
        pool(one, rx + 20, ry + 20, rx, ry, i)
        c.put(one, cx - rx - 20, cy - ry - 20)
    c.c[0, 0] = c.c[-1, -1] = -1
    return c, {'foot': [0, 0], 'lies': [0, 0]}


PATHS = ([(17, 21.4), (17, 18.6), (16.4, 16.4), (17, 14.2)], [(16.6, 16.6), (13.6, 15.2), (11.6, 13.6)], [(17, 18.4), (20, 17.8), (23.4, 18.6)], [(16.8, 17.2), (13.6, 18.4), (8.6, 17.6), (4.6, 14.6)])


def path(c, dry):
    """Trodden: crushed glass and cinder, paler than the sand."""
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    near = np.full((c.h, c.w), 99.)
    for pts in PATHS:
        for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
            a, d = np.array([x0, y0]) * 16, np.array([x1 - x0, y1 - y0]) * 16
            t = np.clip(((xx - a[0]) * d[0] + (yy - a[1]) * d[1]) / (d @ d), 0, 1)
            near = np.minimum(near, np.hypot(xx - a[0] - t * d[0], yy - a[1] - t * d[1]))
    edge = near + (noise(c.h, c.w, 7, 31) - .5) * 7
    fine = noise(c.h, c.w, 6, 32, 3)
    c.fill(dry & (edge < 11), K, 1)
    c.fill(dry & (edge < 9), K, np.where(fine > .68, 3, 2))


def pool(c, cx, cy, rx, ry, seed):
    """Water the colour of a kingfisher, in a collar of stones that it has whitened itself."""
    h, w = c.h, c.w
    yy, xx = np.mgrid[0:h, 0:w]
    wob = (noise(h, w, 11, 60 + seed) - .5) * .32
    q = np.hypot((xx - cx) / rx, (yy - cy) / ry) + wob
    c.fill(q < 1.22, K, 1)
    c.fill(q < 1.13, 'silt', np.where(yy < cy, 2, 4))
    c.fill((q < 1.06) & (yy < cy), 'silt', 1)
    c.fill(q < 1.0, 'water', 2)
    c.fill(q < .9, 'water', 3)
    c.fill((q < .66) & (noise(h, w, 15, 70 + seed, 4) > .36), 'water', 4)
    c.fill((q < .5) & (noise(h, w, 13, 80 + seed, 3) > .66), 'water', 5)
    g = rng(90 + seed)
    for k in range(int((rx + ry) / 3.4)):                             # the collar's own stones
        a = k / int((rx + ry) / 3.4) * np.pi * 2 + g.uniform(-.1, .1)
        x, y, r = cx + np.cos(a) * rx * 1.07, cy + np.sin(a) * ry * 1.09, g.uniform(2.6, 5)
        ball(c, x, y + 1, r + 1, r * .75 + 1, K, (0, 0, 0, 0))
        ball(c, x, y, r, r * .72, K if k % 3 else 'silt', (4, 3, 2, 1))


def cone():
    """She is small, and takes it seriously. Gullies run from the lip to the foot; the lip is broken on the side she coughs."""
    w, h = 268, 190
    c, yy, xx = canvas(w, h)
    cx, top, base = 130, 16, 164
    v = np.clip((yy - top) / float(base - top), 0, 1)
    half = 19 + 101 * v ** 1.55 + 5 * np.sin(v * 7)
    u = (xx - cx - 5 * (1 - v)) / half
    foot = base + 16 * np.sqrt(np.clip(1 - u ** 2, 0, 1)) + (noise(h, w, 10, 2) - .5) * 5
    rough = (noise(h, w, 9, 7) - .5) * .1 * (.4 + v)
    lip = top + 4 * np.sin(u * 2.6 + .5) + (noise(h, w, 6, 3) - .5) * 5
    m = (np.abs(u) < 1 + rough) & (yy > lip) & (yy < foot)
    along = u * 4.3 + (noise(h, w, 46, 5) - .5) * 2.6 * (.3 + v) + (noise(h, w, 15, 6) - .5) * .9
    fold = along - np.floor(along)                                    # each rib: lit on its left, dark past its back
    deep = np.array([.7, 1, .6, .9, .7, 1, .6, 1, .8, .7, 1, .7])[np.clip(np.floor(along).astype(int) + 6, 0, 11)]
    light = 2.0 - u * 1.2 + np.where(fold < .5, .75, -.7) * deep * (.3 + .8 * np.sin(np.clip(v, .05, .95) * np.pi)) + (noise(h, w, 22, 9, 8) - .5) * 1.7
    c.fill(m, 'cinder', np.clip(np.round(light), 0, 4))
    c.c = tidy(c.c, c.a, 2)
    step = np.sin(v * 21 + u * 2 + noise(h, w, 20, 14) * 5)            # old flows stopped here
    c.shade(m & (step > .95) & (v > .3) & (noise(h, w, 17, 15) > .5), -1)
    moss = m & (v > .6) & (u < -.1) & (noise(h, w, 13, 21, 5) > .68) & (fold < .5)
    c.fill(moss, 'moss', np.where(noise(h, w, 5, 22) > .5, 3, 2))
    rim = m & (yy < lip + 5)
    c.fill(rim, 'cinder', np.where(u < .1, 4, 3))
    bowl = ellipse(h, w, cx + 6, top + 4, 17, 5.5) & (yy < top + 9)
    c.fill(bowl, 'rust', 1); inner = ellipse(h, w, cx + 6, top + 5, 13, 4)
    c.fill(inner, 'flame', np.where(yy > top + 5, 2, 1)); c.fill(ellipse(h, w, cx + 4, top + 6, 7, 1.8), 'flame', 3)
    for m2 in (inner,):
        c.glow = np.where(m2, c.c, c.glow)
    for pts in ([(cx + 15, top + 7), (cx + 18, top + 18), (cx + 16, top + 30), (cx + 21, top + 44), (cx + 20, top + 52)], [(cx + 18, top + 22), (cx + 25, top + 33), (cx + 27, top + 41)]):
        for (x0, y0), (x1, y1) in zip(pts, pts[1:]):                  # what ran over last time, still red in its crack
            n = int(abs(y1 - y0)) + 1
            for i in range(n + 1):
                x, y = round(x0 + (x1 - x0) * i / n), round(y0 + (y1 - y0) * i / n)
                c.dot(x + 1, y, C('rust', 0)); c.dot(x, y, C('flame', 1)); c.glow[y, x] = C('flame', 1 + (i % 5 < 3))
    mouth(c, cx, base + 15)
    g = rng(4)
    for k in range(34):                                               # what has rolled down, and stayed
        uu = g.uniform(-1.0, 1.0)
        x = cx + uu * 118; y = base + 15 * np.sqrt(max(0, 1 - uu * uu)) + g.uniform(-3, 4)
        if abs(x - cx) > 24:
            r = g.uniform(2, 6.5)
            ball(c, x, y - r * .4, r, r * .72, 'cinder', (4, 3, 2, 1))
    ink(c)
    return done(c, cx, mouth=[cx, base], lip=[cx + 6, top + 4])


def mouth(c, cx, foot):
    """The glassblower's: an arch of her own bricks in the mountain's foot, and the mountain in it."""
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    def arch(half, up):
        return ((np.abs(xx - cx) <= half) & (yy > foot - up + half) & (yy <= foot)) | (ellipse(c.h, c.w, cx, foot - up + half, half, half) & (yy <= foot))
    c.fill(arch(24, 44), K, 0)
    ring = arch(22, 42)
    ang = np.degrees(np.arctan2(foot - 20 - yy, xx - cx))
    course = np.where(yy > foot - 20, (yy // 6) * 1., 40 + ang // 19)
    lit = np.select([xx < cx - 8, xx < cx + 8], [4, 3], 2)
    c.fill(ring, 'rust', lit - (course % 3 == 0))
    seam = ring & ((course != move(course, 0, 1)) | (course != move(course, 1, 0)))
    c.fill(seam, 'rust', 1)
    c.fill(arch(15, 35), 'rust', 0)
    for half, up, t in ((14, 33, 0), (12, 27, 1), (9, 20, 2), (6, 12, 3)):
        a = arch(half, up)
        c.fill(a, 'flame', t); c.glow = np.where(a, c.c, c.glow)
    for x in (-11, -4, 3, 10):                                        # coals at the sill
        ball(c, cx + x, foot - 1, 4, 2.6, 'ember', (4, 3, 2, 1))
    sill = (np.abs(xx - cx) < 25) & (yy > foot) & (yy < foot + 4)
    c.fill(sill, K, np.where(yy == foot + 1, 4, 2))


# Where each globe of the piece under way hangs: [x, y, how wide, its grain], for its light when the mountain throws sparks.
HUNG = []


def globe(c, x, y, r, ramp, cord=4):
    """Blown, not bought: a skin of colour, thick at its foot, the day caught in its shoulder; lit, it is all light."""
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    c.rect(round(x), round(y - r - cord), round(x), round(y - r), C('canvas', 3))
    m = ellipse(c.h, c.w, x, y, r, r)
    q = np.hypot((xx - x) / r + .35, (yy - y) / r + .4)
    c.fill(m, ramp, np.select([q < .45, q < 1.0, q < 1.28], [3, 2, 1], 2))
    c.fill(m & ~move(m, 0, -1), ramp, 3)
    c.glow = np.where(m, np.where(q < 1.2, C(ramp, 3), C(ramp, 2)), c.glow)
    if r > 2:
        c.dot(x - r * .45, y - r * .5, C('plaster', 5)); c.glow[int(y - r * .5), int(x - r * .45)] = C('plaster', 5)
    c.rect(round(x) - (r > 3), round(y - r), round(x) + (r > 3), round(y - r), C('copper', 3))
    HUNG.append([round(x), round(y), round(r), GLASS.index(ramp)])


def pole(k):
    """Driftwood, and on it what she made that week."""
    HUNG.clear()
    c, yy, xx = canvas(48, 60)
    g, m = 54, 23
    rod(c, [(m + 1, g), (m - 1, 30), (m, 10)], 1.6, 'drift', 3)
    arms = ([(m, 13), (m + 15, 9)], [(m - 1, 18), (m - 15, 14)]) if k % 2 == 0 else ([(m, 11), (m - 15, 8)], [(m, 19), (m + 14, 15)])
    for a in arms:
        rod(c, a, 1.1, 'drift', 3)
    ink(c)
    hang = [(arms[0][1], 4.4, 5), ((arms[0][0][0] * .45 + arms[0][1][0] * .55, arms[0][1][1] + 2), 2.6, 11), (arms[1][1], 3.6, 4)]
    if k > 1:
        hang.append(((arms[1][0][0] * .5 + arms[1][1][0] * .5, arms[1][1][1] + 2), 2.6, 10))
    for i, ((x, y), r, cord) in enumerate(hang):
        globe(c, x, y + cord + r, r, GLASS[(k * 2 + i) % len(GLASS)], cord)
    return done(c, m, sway=[2, 2, 44, 34], globes=list(HUNG))


def tree():
    """The crooked tree: nothing has grown on it since the mountain, so she hangs there what came out wrong. Her favourites."""
    HUNG.clear()
    c, yy, xx = canvas(150, 128)
    g, m = 120, 72
    limbs = [([(m - 2, g), (m - 7, g - 26), (m + 4, g - 50), (m - 2, g - 72)], 5), ([(m - 4, g - 34), (m - 30, g - 52), (m - 52, g - 56), (m - 62, g - 68)], 2.6),
             ([(m + 3, g - 46), (m + 26, g - 60), (m + 44, g - 58), (m + 60, g - 72)], 2.8), ([(m - 2, g - 70), (m - 22, g - 84), (m - 36, g - 100)], 2.2),
             ([(m - 1, g - 70), (m + 14, g - 88), (m + 34, g - 98)], 2.2), ([(m - 30, g - 52), (m - 40, g - 70)], 1.5), ([(m + 28, g - 60), (m + 30, g - 78)], 1.5)]
    for pts, r in limbs:
        rod(c, pts, r, 'boot', 2)
    for dx in (-13, -7, 8, 15):
        rod(c, [(m - 2, g - 7), (m + dx, g)], 2.2, 'boot', 2)
    ink(c)
    g2 = rng(8)
    spots = [(-62, -66), (-50, -55), (-38, -52), (-22, -46), (-36, -98), (-24, -84), (-40, -68), (14, -86), (34, -96), (24, -58), (44, -57), (60, -70), (30, -76), (4, -74)]
    for i, (dx, dy) in enumerate(spots):
        x, y, r = m + dx, g + dy, [3, 4.4, 2.6, 3.6][i % 4]
        cord = int(g2.integers(4, 11)); ramp = GLASS[int(g2.integers(len(GLASS)))]
        globe(c, x, y + cord + r, r, ramp, cord)
        odd = ellipse(c.h, c.w, x + (1.8 if i % 2 else -2), y + cord + r * 2.1, r * .62, r * .9)   # and it sagged
        if i % 3 != 2:
            c.fill(odd, ramp, 2); c.fill(odd & ~move(odd, 1, 1), ramp, 3); c.glow = np.where(odd, C(ramp, 3), c.glow)
    return done(c, m, sway=[8, 6, 136, 84], globes=list(HUNG), slots=[[m - 46, g - 54], [m + 52, g - 64], [m - 30, g - 92], [m + 20, g - 90], [m + 36, g - 59], [m - 15, g - 42]])


def bench():
    """Where she sits: two rails for the pipe, a bucket, the jars of grain in a row, and a scorched cushion."""
    c, yy, xx = canvas(64, 44)
    g = 37
    for x in (7, 50):
        post(c, x, g - 15, g, (4, 3, 1))
    level(c, 4, g - 18, 56, g - 14, 4, 3, (9, 51))
    level(c, 8, g - 7, 52, g - 4, 3, 5)
    c.fill(ellipse(c.h, c.w, 22, g - 20, 9, 3), 'wine', np.where(yy < g - 20, 3, 2))
    rod(c, [(34, g - 21), (61, g - 24)], .9, 'silver', 2)
    for i, r in enumerate(GLASS):
        x = 10 + i * 7
        c.rect(x, g - 13, x + 4, g - 8, C(r, 2)); c.rect(x, g - 13, x, g - 8, C(r, 3)); c.rect(x, g - 14, x + 4, g - 14, C('copper', 2))
        c.glow[g - 11, x + 1] = C(r, 2)
    ink(c)
    return done(c, 30)


def rack():
    """Her pipes, and on the shelf what is cooling and must not be looked at."""
    c, yy, xx = canvas(44, 50)
    g = 44
    post(c, 5, 10, g, (4, 3, 1)); post(c, 35, 10, g, (4, 3, 1))
    level(c, 3, 9, 39, 12, 4, 2); level(c, 5, g - 9, 37, g - 6, 3, 7)
    for i in range(4):
        x = 11 + i * 6
        c.rect(x, 13, x, 33 - i % 2 * 3, C('silver', 3)); c.rect(x + 1, 13, x + 1, 33 - i % 2 * 3, C('silver', 1)); c.rect(x, 13, x + 1, 17, C('timber', 3))
    ink(c)
    for i, r in enumerate((3.2, 2.6, 3.6)):
        globe(c, 12 + i * 9, g - 10 - r, r, GLASS[(i * 2 + 1) % 6], 0)
    return done(c, 20)


FACE = '''
.....gffffg.....
...gffFFFfffg...
..gfFFFffffffg..
.gfFffffffffffg.
.gffrrRffRrrffg.
gffrRRrrrrRrrffG
gffrrrrrrrrrrfgG
gffrkkkrrkkkrfgG
.gfrrrrrrrrrrgG.
.gffrrRRrrrrfgG.
..gffrnrrnrfgG..
..gfffrnnrffgG..
.gffFffffffffgG.
gfFFffffffffffgG
fFFffffffffffggG
fFfffffffffffggG'''.split()
# One eye, then the other: he has seen you, and would rather not discuss it.
AWAKE = {7: 'gffrwkrrrwkrrfgG'}
SIDE = {7: 'gffrkkkrrrwkrfgG'}
TOWEL = ['..TTTTt.', '.TTTTttt', '.tttttts']


def bather(frame, old=False, hat=False, towel=False):
    """Up to the shoulders, eyes shut, and not to be disturbed; now and then one eye opens."""
    c, yy, xx = canvas(32, 34)
    rows = list(FACE)
    for i, row in (AWAKE if frame == 3 else SIDE if frame == 2 else {}).items():
        rows[i] = row
    fur = ('pelt', 1) if old else ('canvas', 0)
    c.map(8, 10 + frame % 2, rows, {'g': C(fur[0], 2 + fur[1]), 'f': C(fur[0], 3 + fur[1]), 'F': C(fur[0], 4 + fur[1]), 'G': C(fur[0], 1 + fur[1]),
                                   'r': C('madder', 3), 'R': C('madder', 4), 'k': C('madder', 0), 'n': C('madder', 1), 'w': C('plaster', 4)})
    y = 10 + frame % 2
    if towel:
        c.map(12, y - 2, TOWEL, {'T': C('plaster', 5), 't': C('plaster', 4), 's': C('woad', 3)})
    if hat:                                                           # somebody's glass, which went too far
        c.map(8, y - 7, '....ssssss.... ...ssSsssdd... ...sSSsssdd... ...sSssssdd... ...sssssddd... ..aaaaaaaaaa.. .ssSSSsssssdd. ..dddddddddd..'.split(),
              {'s': C('ice', 3), 'S': C('ice', 5), 'd': C('ice', 1), 'a': C('umbra', 2)})
    c.c[26:] = -1                                                     # the water's edge takes the rest
    ink(c)
    c.c[26:] = -1
    for x0, x1, yw, t in ((6, 25, 26, 5), (4, 9, 27, 4), (22, 28, 27, 4), (10, 21, 28, 4)):
        c.rect(x0, yw, x1, yw, C('water', t))
    return c


def rock(k):
    c, yy, xx = canvas(44, 40)
    g = 33
    for dx, r, ry in (((-7, 9, 8), (5, 11, 12), (13, 6, 5)), ((-4, 12, 9), (9, 7, 7)), ((0, 8, 17), (8, 6, 9), (-8, 6, 6)))[k]:
        x = 20 + dx
        m = poly(c.h, c.w, [(x - r, g), (x - r * .9, g - ry * .6), (x - r * .3, g - ry * 1.3), (x + r * .4, g - ry * 1.15), (x + r, g - ry * .5), (x + r, g)])
        c.fill(m, K, np.select([xx < x - r * .25, xx < x + r * .45], [3, 2], 1)); c.fill(m & ~move(m, 1, 2), K, 4)
    ink(c)
    return done(c, 20)


def stone():
    """Flat, warm, and worn in two places by an elbow and a pile of other people's letters."""
    c, yy, xx = canvas(34, 30)
    g = 24
    m = poly(c.h, c.w, [(3, g), (4, g - 7), (9, g - 11), (24, g - 12), (29, g - 8), (30, g)])
    c.fill(m, 'cinder', np.where(yy < g - 6, 3, 1)); c.fill(m & ~move(m, 1, 1), 'cinder', 4)
    for i, (x, y) in enumerate(((11, g - 13), (12, g - 15), (10, g - 17))):
        c.rect(x, y, x + 9, y + 1, C('plaster', 4)); c.rect(x, y + 1, x + 9, y + 1, C('plaster', 2)); c.rect(x + 9, y, x + 9, y + 1, C('plaster', 3))
    c.rect(14, g - 17, 15, g - 17, C('red', 2))
    ink(c)
    return done(c, 17)


def pieces():
    out = {'ground': ground(), 'cone': cone(), 'tree': tree(), 'bench': bench(), 'rack': rack(), 'stone': stone()}
    out.update({'pole_%d' % k: pole(k) for k in range(4)})
    out.update({'rock_%d' % k: rock(k) for k in range(3)})
    for name, how in (('bather', {}), ('towel', {'towel': True}), ('elder', {'old': True}), ('elder_hat', {'old': True, 'hat': True})):
        out[name] = ([bather(f, **how) for f in range(4)], {'foot': [16, 27]})
    return out


if __name__ == '__main__':
    pack(FAMILY, pieces())
