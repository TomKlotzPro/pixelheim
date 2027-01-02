"""The rock the rooms under the ground were cut in, as one half sees it past their walls: a section through it, as a spade leaves one.
One picture a look (`deep`), closed on itself both ways and larger than a screen, so that nothing in it is seen twice at once: a few great things well apart, and quiet between them.
The game lays it behind every coping and lets it go under with the distance (dungeon.gdshader); its alpha is how much of a pixel the dark takes, for what still shines a little further in."""
from kit import *
from dungeon_rock import *

WIDE, TALL = 512, 384  # a screen is 427 by 240


def by(m, dx, dy):
    """A mask or a map moved by whole pixels, what leaves on one side coming in on the other."""
    return np.roll(m, (dy, dx), (0, 1))


def swell(m, times=1):
    for _ in range(times):
        m = m | by(m, 1, 0) | by(m, -1, 0) | by(m, 0, 1) | by(m, 0, -1)
    return m


def cloud(ny, nx, seed):
    """Value noise in 0..1 over the whole section, closed on itself."""
    return ring(TALL, ny, nx, seed, WIDE)


def near(d, size):
    """The shortest way round, `size` px round."""
    return (d + size / 2) % size - size / 2


class Section(Cel):
    """The rock behind a whole screen, closed on itself both ways, in one matter. `under`: how much of each pixel the dark takes as it goes under (1: all of it)."""

    def __init__(self, ramp):
        super().__init__(WIDE, TALL)
        self.yy, self.xx = np.mgrid[0:TALL, 0:WIDE].astype(float)
        self.ramp, self.under = ramp, np.ones((TALL, WIDE))
        self.fill(self.yy >= 0, ramp, 1)

    def lay(self, mask, tone):
        self.fill(mask, self.ramp, tone)

    def by(self, mask, more):
        """`more` tones over what is there."""
        self.c = np.where(mask, shift(self.c, more), self.c)

    def shape(self, *pts):
        """A shape with corners, wherever it shows."""
        im = Image.new('1', (WIDE, TALL))
        pen = ImageDraw.Draw(im)
        xs, ys = zip(*pts)
        for oy in range(-TALL * 2, TALL * 3, TALL):
            for ox in range(-WIDE * 2, WIDE * 3, WIDE):
                if max(xs) + ox >= 0 and min(xs) + ox < WIDE and max(ys) + oy >= 0 and min(ys) + oy < TALL:
                    pen.polygon([(round(x + ox), round(y + oy)) for x, y in pts], fill=1, outline=1)
        return np.array(im)

    def trace(self, pts, wide=1):
        """A line of the brush through `pts`, `wide` px or from one width to another."""
        m = np.zeros((TALL, WIDE), bool)
        p = np.array(pts, float)
        at = np.r_[0, np.cumsum(np.hypot(*np.diff(p, axis=0).T))]
        steps = np.arange(0, at[-1], .5)
        a, z = wide if isinstance(wide, tuple) else (wide, wide)
        for s, x, y in zip(steps, np.interp(steps, at, p[:, 0]), np.interp(steps, at, p[:, 1])):
            r = max(1, int(round(a + (z - a) * s / at[-1])))
            m[np.ix_(np.arange(round(y - (r - 1) / 2), round(y - (r - 1) / 2) + r) % TALL, np.arange(round(x - (r - 1) / 2), round(x - (r - 1) / 2) + r) % WIDE)] = True
        return m

    def smooth(self, times=2):
        """Takes the teeth off a slow edge: each pixel the middle one of the nine round it."""
        for _ in range(times):
            self.c = np.sort(np.stack([by(self.c, dx, dy) for dx in (-1, 0, 1) for dy in (-1, 0, 1)]), 0)[4]

    def tidy(self, times=2):
        for _ in range(times):
            n = [by(self.c, dx, dy) for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))]
            lone = np.all([k != self.c for k in n], axis=0)
            st = np.sort(np.stack(n), axis=0)
            self.c = np.where(lone, np.where(st[1] == st[2], st[1], np.where(st[2] == st[3], st[2], st[1])), self.c)

    def picture(self):
        im = np.array(self.image())
        im[..., 3] = np.round(self.under * 255)
        return Image.fromarray(im)


def broken_line(pts, seed, off=.17, least=7):
    """What breaks goes through `pts` by corners of every size: each stretch bends off its middle until it is short."""
    g = rng(seed)

    def cut(a, b):
        long = np.hypot(b[0] - a[0], b[1] - a[1])
        if long < least or long < 26 and g.random() < .45:
            return [a]
        at, by_ = g.uniform(.3, .7), g.uniform(-off, off) * 1.4
        m = (a[0] + (b[0] - a[0]) * at - (b[1] - a[1]) * by_, a[1] + (b[1] - a[1]) * at + (b[0] - a[0]) * by_)
        return cut(a, m) + cut(m, b)
    return [q for a, b in zip(pts, pts[1:]) for q in cut(a, b)] + [pts[-1]]


def ice_deep():
    """How deep the ice goes: clear planes one behind the other, two lights a long way in, and the day the whole of it cracked."""
    s, g = Section('floe'), rng(411)
    # its planes stand steep, long and narrow, as it froze; a few are great ones
    p = np.array([((i + .5 * (j % 2) + g.uniform(-.46, .46)) * WIDE / 8, (j + g.uniform(-.44, .44)) * TALL / 4) for j in range(4) for i in range(8)])
    great = g.choice([-900, 0, 0, 1100, 2600], len(p))
    d = []
    for (cx, cy), more in zip(p, great):
        dx, dy = near(s.xx - cx, WIDE), near(s.yy - cy, TALL)
        d.append(((dx + dy * .42) * 1.75) ** 2 + (dy + dx * .1) ** 2 - more)
    k = np.argmin(np.array(d), 0)
    glow = np.max([much * np.clip(1 - np.hypot(near(p[:, 0] - x, WIDE) / rx, near(p[:, 1] - y, TALL) / ry), 0, 1) for x, y, rx, ry, much in ((168, 92, 150, 128, 3.5), (408, 296, 130, 104, 3))], 0)
    t = np.clip(np.round(1.5 + glow + g.uniform(-.7, .7, len(p))), 1, 4).astype(int)
    t[17] = 3  # the one under the first light has some of it, or it is a hole in it
    t = t[k]
    for i, (cx, cy) in enumerate(p):  # each is cut once more, where it turns from the light
        t = np.where((k == i) & (near(s.xx - cx, WIDE) + near(s.yy - cy, TALL) * g.uniform(-.1, .9) > g.uniform(-8, 20)), np.maximum(t - 1, 1), t)
    # and planes that lie deeper still, seen through these
    for x, y, long, wide, way in ((40, -10, 210, 34, 1.12), (118, 60, 250, 16, 1.2), (262, 30, 190, 40, 1.05), (330, 190, 230, 22, 1.16), (470, 120, 180, 30, 1.24)):
        dx, dy, nx, ny = np.cos(way) * long, np.sin(way) * long, wide, -wide * .36
        t = np.where(s.shape((x, y), (x + nx, y + ny), (x + nx * .8 + dx, y + ny + dy * .94), (x + dx, y + dy)), np.minimum(t + 1, 4), t)
    s.lay(s.yy >= 0, t)
    edge = (k != by(k, 1, 0)) | (k != by(k, 0, 1))
    s.lay(edge & (cloud(9, 11, 412) > .46), np.minimum(t + 1, 5))
    s.tidy()
    s.under = np.where(t >= 3, .55, np.where(t == 2, .8, 1))
    # the crack: it splintered what it ran through, gapes where it turns, and here and there its lower lip has the light
    crack = broken_line([(0, 262), (74, 236), (150, 194), (206, 206), (290, 150), (366, 122), (424, 138), (470, 212), (512, 262)], 425)
    arms = [broken_line(q, 430 + i) for i, q in enumerate((((150, 194), (168, 246), (156, 300), (184, 352)), ((366, 122), (398, 74), (392, 28)), ((290, 150), (316, 196), (352, 214)), ((74, 236), (52, 190), (66, 160)), ((470, 212), (446, 262), (452, 292))))]
    for line, often, long in ((crack, .7, (18, 54)), (arms[0], .5, (12, 30)), (arms[1], .4, (12, 26))):
        for (x0, y0), (x1, y1) in zip(line, line[2:]):
            if g.random() < often:
                to = np.arctan2(y1 - y0, x1 - x0) + g.choice([-1, 1]) * g.uniform(.6, 1.2)
                far = g.uniform(*long)
                s.by(s.shape((x0, y0), (x1, y1), (x0 + np.cos(to) * far, y0 + np.sin(to) * far)), 1)
    m = np.zeros(s.c.shape, bool)
    for q in arms:
        m |= s.trace(q, (2, 1))
    wide = s.trace(crack, 2)
    for i in range(2, len(crack) - 3, 7):
        wide |= s.trace(crack[i:i + 3], (2, 4)) | s.trace(crack[i + 2:i + 5], (4, 2))
    m |= wide
    lip = (by(m, 0, 1) | by(m, 1, 0)) & ~m
    s.by(lip, 1); s.lay(lip & by(wide, 0, 1) & (cloud(13, 17, 426) > .5), np.where(t >= 2, 5, 4)); s.lay(m, 0)
    s.tidy(1)
    return s


def beds(s, lines):
    """Which bed each pixel lies in, and how far under its top: `lines`, each bed's own top along the section, the highest first."""
    tops = np.array(lines)
    k = (s.yy[None] >= tops[:, None, :]).sum(0) - 1
    k = np.where(k < 0, len(tops) - 1, k)
    return k, near(s.yy - tops[k, s.xx.astype(int)], TALL)


def aslant(s, high, rise, ny, nx, seed):
    """Noise drawn out and laid aslant: it climbs `rise` px from one side to the other, and closes all the same. `high`: the height it is laid at."""
    return ring(abs(rise), ny, nx, seed, WIDE)[((high + s.xx * rise / WIDE) % abs(rise)).astype(int), s.xx.astype(int)]


def bent(high, seed, *swings):
    """A bed's top about `high`: `swings`: (how many round the section, how far)."""
    g, x = rng(seed), np.arange(WIDE) * 2 * np.pi / WIDE
    return np.round(high + sum(far * np.sin(x * n + g.uniform(0, 6.28)) for n, far in swings))


def cobble(s, x, y, w, h, tone, seed):
    """A stone the ground has closed on: round shouldered, its back in what light there is, its seat dark."""
    g = rng(seed)
    a = np.linspace(0, 2 * np.pi, 9, endpoint=False) + g.uniform(0, .6)
    r = g.uniform(.84, 1.06, 9)
    m = s.shape(*[(x + np.cos(t) * w / 2 * q, y + np.sin(t) * h / 2 * q) for t, q in zip(a, r)])
    s.lay(swell(m) & ~m, 0); s.lay(m, tone)
    s.lay(m & (near(s.xx - x, WIDE) * .5 + near(s.yy - y, TALL) > h * .16), tone - 1)
    s.lay(m & ~by(m, 0, 1) & (near(s.xx - x, WIDE) < w * .22), tone + 1)


def block(s, x0, y0, x1, y1, tone, seed, chip=.4):
    """A dressed stone: its arris in the light, its foot in the shade, a corner gone."""
    g = rng(seed)
    q = [(x0 + g.uniform(0, 1), y0 + g.uniform(0, 1)), (x1 - g.uniform(0, 1), y0 + g.uniform(0, 1.4)), (x1 - g.uniform(0, 1), y1), (x0 + g.uniform(0, 1), y1)]
    if g.random() < chip:
        i, n = int(g.integers(0, 4)), g.uniform(2.5, 5)
        (x, y), (ax, ay), (bx, by_) = q[i], q[i - 1], q[(i + 1) % 4]
        q[i:i + 1] = [(x + np.sign(ax - x) * n * (abs(ax - x) > 3), y + np.sign(ay - y) * n * (abs(ay - y) > 3)), (x + np.sign(bx - x) * n * (abs(bx - x) > 3), y + np.sign(by_ - y) * n * (abs(by_ - y) > 3))]
    m = s.shape(*q)
    s.lay(m, tone)
    s.lay(m & ~(by(m, 0, -1) & by(m, -1, 0)), tone - 1)
    s.lay(m & ~by(m, 0, 1), tone + 1)


def walling(s, rows, seed, tones=(3, 2, 3, 3, 2), long=(15, 27)):
    """Courses of an old wall, from the top down: (from where, to where, its top, how high)."""
    g = rng(seed)
    for a, z, y, high in rows:
        s.lay(s.shape((a - 1, y), (z + 1, y), (z + 1, y + high), (a - 1, y + high)), 0)
        x = a
        while x < z - 7:
            w = min(g.uniform(*long), z - x)
            w = z - x if z - x - w < 9 else w
            block(s, x + .5, y + 1, x + w - 1, y + high - 1, int(g.choice(tones)), int(g.integers(0, 9999)))
            x += w


def rootlet(s, x, y, way, long, wide, seed):
    """It feels its way round what it meets, thins, parts, and ends."""
    g, pts, d = rng(seed), [(x, y)], way
    for i in range(int(long / 5)):
        d += .55 * (way - d) + g.uniform(-.5, .5)
        x, y = x + np.cos(d) * 5, y + np.sin(d) * 5
        pts.append((x, y))
    if wide > 1.6:
        for at, side in ((.3, 1), (.52, -1), (.74, 1)):
            q = pts[int(len(pts) * at)]
            rootlet(s, *q, way + side * g.uniform(.5, .95), long * (1 - at) * g.uniform(.6, .9), max(1, wide * (1 - at) * .75), seed * 3 + int(at * 100))
    m = s.trace(pts, (wide, 1))
    s.lay((by(m, 1, 1) | by(m, 0, 1)) & ~m, 0)
    s.lay(m, 3)
    if wide > 1.6:
        s.lay(m & ~by(m, 0, 1) & by(m, 0, -1), 4)
    s.lay(m & ~by(m, -1, 0) & by(m, 1, 0) & (wide > 1.6), 2)


def crypt_deep():
    """Four hundred years of a garrison, laid one on the other: earth thrown down by the barrow, a floor that burnt, a stream's bed, and the walls they built on."""
    s = Section('mould')
    tops = [bent(h, 440 + i, *q) for i, (h, q) in enumerate(((14, ((1, 9), (3, 3))), (96, ((1, 11), (2, 5))), (108, ((1, 11), (2, 6))), (190, ((1, 7), (2, 7), (5, 2))), (300, ((1, 8), (3, 5))), (312, ((1, 8), (3, 4)))))]
    k, down = beds(s, tops)
    s.lay(s.yy >= 0, np.array((1, 3, 2, 1, 0, 2))[k])
    # what the barrow tipped lies aslant in the first, long and thin; clay below it shrank, and broke upright
    lens = aslant(s, s.yy, 192, 10, 3, 451)
    s.lay((k == 0) & (lens > .63), 2); s.lay((k == 0) & (lens < .34), 0)
    lens = aslant(s, s.yy, -TALL, 17, 3, 452)
    s.lay((k == 3) & (lens > .62), 2); s.lay((k == 3) & (lens < .33), 0)
    s.lay((k == 5) & (cloud(13, 4, 453) > .6), 1); s.lay((k == 2) & (cloud(11, 5, 454) > .64), 3)
    s.smooth()
    s.lay(((k == 1) | (k == 5) | (k == 2)) & (down < 1) & (cloud(5, 23, 455) > .4), 3); s.lay((k == 1) & (down < 1) & (cloud(5, 23, 455) > .4), 4)
    g = rng(456)
    for x in (36, 118, 171, 254, 338, 402, 489):
        y = tops[2][x] + 1
        s.lay(s.trace(broken_line([(x, y), (x + g.uniform(-7, 7), y + g.uniform(24, 62))], 457 + x)), 0)
    # the stream's bed: deep in the middle, its greatest stones the lowest
    x = near(s.xx - 128, WIDE) / 112
    bed = (np.abs(x) < 1) & (down >= 0) & (k == 3) & (down < 40 * np.clip(1 - x * x, 0, 1) ** .7)
    s.lay(bed, 0)
    for i in range(150):
        u, v = g.uniform(-1, 1), np.sqrt(i / 150)
        x = 128 + u * 108
        size = 4 + 9 * v + g.uniform(-1, 2)
        cobble(s, x, tops[3][int(x) % WIDE] + 38 * (1 - u * u) ** .7 * v + 2, size * g.uniform(1.1, 1.5), size, int(g.choice((1, 2, 2, 3))), 460 + i)
    for i, (x, y, w, h) in enumerate(((300, 52, 17, 11), (60, 58, 11, 8), (470, 160, 15, 10), (424, 34, 9, 6))):
        cobble(s, x, y, w, h, 2, 660 + i)
    # the yard's great elm, which came past the footing for water
    rootlet(s, 306, 122, .66, 196, 7, 70); rootlet(s, 262, 168, 2.62, 128, 5, 71)
    # that footing: plumb on the one side, robbed of its stone on the other
    walling(s, ((247, 268, 108, 11), (245, 288, 119, 12), (246, 307, 131, 11), (245, 302, 142, 13), (238, 330, 155, 13), (230, 352, 168, 15)), 571)
    # an older one yet, of what lay in the fields, half of it gone
    for i, (x, y, w, h) in enumerate(((58, 356, 27, 17), (86, 359, 31, 21), (117, 355, 28, 18), (72, 341, 25, 14), (101, 341, 30, 16), (146, 360, 26, 16), (188, 364, 22, 12), (226, 361, 15, 9))):
        cobble(s, x, y, w, h, (2, 1, 2, 2, 1, 1, 1, 1)[i], 700 + i)
    # a cellar under the cellars: it has been filled by its own roof
    x, y, r = 414, 280, 44
    walling(s, ((x - r - 22, x - r + 3, y - 16, 13), (x - r - 34, x - r + 3, y - 3, 12), (x - r - 30, x - r + 3, y + 9, 13), (x - r - 40, x - r + 4, y + 22, 14)), 573)
    walling(s, ((x + r - 3, x + r + 26, y - 4, 13), (x + r - 3, x + r + 40, y + 9, 13), (x + r - 4, x + r + 33, y + 22, 14)), 574)
    dx, dy = near(s.xx - x, WIDE), near(s.yy - y, TALL)
    hole = (np.hypot(dx, dy * 1.12) < r + 1) & (dy < 1) | (np.abs(dx) < r - 2) & (dy >= 0) & (dy < 37)
    s.lay(hole, 0)
    slope = lambda u: 1 - .5 * u - 4 * np.sin(u / 11)  # from where its stone came out
    s.lay(hole & (dy > slope(dx)), 1); s.lay(hole & (dy > slope(dx) + 13 + 4 * np.sin(dx / 7)), 2)
    for i in range(52):
        u = g.uniform(-.84, .84) * r
        yy = slope(u) + 1 + (34 - slope(u)) * (i / 52) ** 2
        w = g.uniform(6, 15)
        if abs(u) + w / 2 < r - 3 and np.hypot(u, yy * 1.12) < r - 5 or yy > 0 and abs(u) + w / 2 < r - 4:
            cobble(s, x + u, y + min(yy, 32), w, w * g.uniform(.55, .8), int(g.choice((2, 2, 3) if i < 34 else (1, 2))), 600 + i)
    n = 13
    for i in range(n):
        if i in (9, 10):
            continue
        a, z = np.pi * (1 + i / n) + .03, np.pi * (1 + (i + 1) / n) - .03
        out, sunk = r + 12 + (i == n // 2) * 4 + g.uniform(-1, 1), (0, 3)[i > 10] + (i == 8) * 4
        m = s.shape(*[(x + np.cos(t) * q, y + sunk + np.sin(t) * q / 1.12) for t, q in ((a, r), (a, out), (z, out), (z, r))])
        s.lay(swell(m) & ~m, 0); s.lay(m, 3 if i < 6 else 2); s.lay(m & ~by(m, 0, 1), 4 if i < 9 else 3); s.lay(m & ~by(m, 0, -1), 1)
    s.under = np.where(s.c % 8 >= 4, .8, 1)
    return s


def scallop(s, x, y, r, turn, tone):
    dx, dy = near(s.xx - x, WIDE), near(s.yy - y, TALL)
    u, v = dx * np.cos(turn) + dy * np.sin(turn), dy * np.cos(turn) - dx * np.sin(turn)
    a, far = np.arctan2(u, -v), np.hypot(u, v * 1.1)
    m = (far < r * (1 + .05 * np.cos(a * 12))) & (np.abs(a) < 1.25) | (np.abs(u) < r * .42) & (np.abs(v) < 1.6)
    s.lay(swell(m) & ~m, 0); s.lay(m, tone)
    s.lay(m & (np.mod(a * 2.6 + .5, 1) < .36) & (far > r * .3), tone - 1); s.lay(m & (far > r - 1.6) & (dy < 0), tone + 1)


def whelk(s, x, y, r, turn, tone):
    dx, dy = near(s.xx - x, WIDE), near(s.yy - y, TALL)
    u, v = dx * np.cos(turn) + dy * np.sin(turn), dy * np.cos(turn) - dx * np.sin(turn)
    f = (u + r) / (2.4 * r)
    half = r * .62 * f * (1 + .16 * np.cos(f * 26))
    m = (f > 0) & (f < 1) & (np.abs(v) < half) & ~((f > .82) & (v > 0))
    s.lay(swell(m) & ~m, 0); s.lay(m, tone); s.lay(m & (v > half * .25), tone - 1)
    s.lay(m & (np.mod(f * 4.2 + v / r * .5, 1) < .2), tone - 1); s.lay(m & ~by(m, 0, 1), tone + 1)


def cockle(s, x, y, r, turn, tone):
    dx, dy = near(s.xx - x, WIDE), near(s.yy - y, TALL)
    u, v = dx * np.cos(turn) + dy * np.sin(turn), dy * np.cos(turn) - dx * np.sin(turn)
    far = np.hypot(u / r, v / (r * .62))
    m = far < 1
    s.lay(swell(m) & ~m, 0); s.lay(m, tone); s.lay(m & (np.mod(np.hypot(u + r, v) / r * 2.1, 1) < .3), tone - 1); s.lay(m & ~by(m, 0, 1), tone + 1)


def sea_deep():
    """What the tides laid down, one way as they came and the other as they went, a bed of nothing but shells, and the sea that is taking it all back."""
    s, g = Section('abyss'), rng(701)
    x = np.arange(WIDE) * 2 * np.pi / WIDE
    sway = 11 * np.sin(x + .4) + 5 * np.sin(2 * x + 2.1) + 2 * np.sin(5 * x + 4)
    heights = (4, 41, 52, 96, 128, 164, 173, 226, 262, 274, 322, 352)
    tops = [np.round(h + sway * (.85 + .2 * np.cos(h * .07)) + ring(1, 1, 17, 702 + i, WIDE)[0] * 5) for i, h in enumerate(heights)]
    k, down = beds(s, tops)
    s.lay(s.yy >= 0, np.array((1, 3, 1, 2, 1, 3, 1, 2, 0, 2, 1, 2))[k])
    # each tide's sand lies aslant on the last one's, and the slant turns with it
    t = s.c % 8
    for bed, rise, ny in ((0, 256, 17), (2, -320, 24), (3, 384, 23), (6, -256, 18), (7, 320, 19), (9, -320, 21), (10, 256, 15)):
        grain = aslant(s, down, rise, ny, 4, 715 + bed)
        s.lay((k == bed) & (grain > .64), t + 1); s.lay((k == bed) & (grain < .33), np.maximum(t - 1, 0))
    s.smooth()
    s.lay((down < 2) & np.isin(k, (1, 5, 9)) & (cloud(5, 17, 716) > .34), 4); s.by((down < 1) & np.isin(k, (3, 7, 11, 0)) & (cloud(5, 17, 717) > .5), 1)
    s.lay((down < 1) & np.isin(k, (2, 6, 8, 10)), 0)
    # the shells, whole ones and broken ones, where one storm left them
    shell = lambda u: tops[4][int(u) % WIDE] + 17
    shells = (np.abs(near(s.xx - 300, WIDE)) < 150) & (np.abs(s.yy - tops[4][s.xx.astype(int)] - 17) < 15 * np.clip(1 - (near(s.xx - 300, WIDE) / 150) ** 2, 0, 1) ** .6)
    s.lay(shells, 0)
    for row, (n, off, small, large) in enumerate(((12, 0, 6, 9), (13, -5, 9, 12), (12, 7, 9, 12))):
        for i in range(n):
            u = -1 + 2 * (i + .5 + g.uniform(-.2, .2)) / n
            r = g.uniform(small, large) * (1 - .45 * u * u)
            (scallop, whelk, scallop, cockle)[(i * 3 + row) % 4](s, 300 + u * 144, shell(300 + u * 144) + off * (1 - u * u) + g.uniform(-2, 2), r, g.uniform(-1.1, 1.1), (1, 3, 2)[row] + (i % 3 == 0))
    # the wet comes down out of them, and lies along the first bed it can't get through
    for x0, long, wide, seed in ((232, 60, 17, 1), (338, 92, 24, 2), (404, 44, 12, 3)):
        y0 = shell(x0) + 13
        run = broken_line([(x0, y0), (x0 + g.uniform(-9, 9), y0 + long * .5), (x0 + g.uniform(-14, 14), y0 + long)], 720 + seed, .1, 12)
        m = s.shape((x0 - wide * 1.6, y0 - 3), (x0 + wide * 1.6, y0 - 3), (x0 + wide * .4, y0 + wide), (x0 - wide * .4, y0 + wide)) | s.trace(run, (wide, 5))
        end = run[-1]
        m |= (np.abs(near(s.xx - end[0], WIDE)) < wide * 2.6) & (np.abs(s.yy - end[1] - (sway[s.xx.astype(int)] - sway[int(end[0]) % WIDE]) * .8) < 4 * np.clip(1 - np.abs(near(s.xx - end[0], WIDE)) / wide / 2.6, 0, 1) ** .5)
        s.by(m, -1); s.by(s.trace(run, (wide * .45, 2)), -1)
        s.lay(m & ~by(m, 1, 0) & by(m, -2, 0) & (cloud(19, 9, 725 + seed) > .56), 4)
    # and further in, where it has made itself room
    m = s.shape(*broken_line([(30, 330), (24, 306), (37, 287), (58, 279), (72, 262), (96, 252), (124, 256), (140, 270), (166, 276), (178, 294), (171, 318), (180, 331)], 731, .15, 9),
                *broken_line([(168, 341), (140, 349), (98, 353), (58, 347)], 734, .05, 9))
    s.lay(swell(m) & ~m, 1); s.lay(m, 0)
    far = s.shape(*broken_line([(60, 322), (66, 296), (88, 284), (104, 268), (122, 274), (128, 300), (148, 312), (150, 322)], 732, .12, 9)) & m
    s.lay(far, 1); s.lay(s.shape(*broken_line([(84, 322), (92, 304), (108, 296), (118, 322)], 733, .12, 8)) & m, 2)
    water = m & (s.yy >= 322)
    s.lay(water, 1); s.lay(water & (s.yy > 336), 0); s.lay(m & (s.yy == 322) & ((s.xx < 78) | (s.xx > 90) & (s.xx < 139) | (s.xx > 146)), 4)
    for x0, y0, long in ((52, 326, 25), (98, 325, 31), (136, 328, 22), (74, 331, 15), (112, 333, 19)):
        s.lay(water & (s.yy == y0) & (s.xx >= x0) & (s.xx < x0 + long), 3)
    lip = m & ~by(m, 0, -1) | ~m & by(m, 0, 1)
    s.lay(lip & (s.yy > 324), 3)
    s.tidy(1)
    s.under = np.where(shells, .65, np.where(s.c % 8 >= 4, .75, 1))
    return s


def mine_deep():
    """Beds the mountain folded, and broke; the black seam they came for; what they took of it, and the gallery nobody goes back to."""
    s, g = Section('lode'), rng(731)
    way = s.yy * 2 * np.pi / TALL
    faults = [x0 + far * np.sin(way + turn) + 5 * np.sin(3 * way + turn) + 1.5 * np.sin(11 * way) for x0, far, turn in ((198, 32, 0), (450, 26, 2))]
    slip = np.where((s.xx > faults[0]) & (s.xx < faults[1]), 19, 0)
    thick, tones = (26, 13, 40, 24, 9, 35, 18, 51, 11, 30, 21, 44, 15, 47), (1, 2, 1, 0, 2, 1, 2, 1, 3, 1, 2, 1, 2, 0)
    x = np.arange(WIDE) * 2 * np.pi / WIDE
    fold = 34 * np.sin(x + .5) + 11 * np.sin(2 * x + 1.3) + 3 * np.sin(5 * x)
    u = np.round(s.yy - fold[None, :] + slip) % TALL
    ends = np.cumsum((0,) + thick)
    assert ends[-1] == TALL
    k = np.searchsorted(ends, u, 'right') - 1
    down = u - ends[k]
    s.lay(s.yy >= 0, np.array(tones)[k])
    lens = cloud(37, 4, 732)[u.astype(int), s.xx.astype(int)]
    t = s.c % 8
    s.lay(lens > .67, t + 1); s.lay(lens < .28, np.maximum(t - 1, 0))
    s.smooth()
    s.by((down < 1) & (cloud(5, 21, 733) > .42), 1)
    long = np.array((61, 34, 83, 47, 29, 71, 41, 97, 27, 59, 38, 88, 33, 90))[k]
    s.lay((np.mod(s.xx + k * 23 + 4 * np.sin(k * 2.1 + down * .22), long) < 1) & (cloud(7, 9, 734) > .5), 0)
    for fault in faults:  # where it slipped
        m = np.abs(s.xx - fault) < 1
        s.lay(m, 0); s.by(by(m, 1, 0) & ~m, 1)
    # the seam: black, and wherever it broke it gives the lamp back
    swells = 13 + 7 * np.sin(x * 2 + .8) + 4 * np.sin(x * 5 + 2)
    seam = (near(u - 168, TALL) > -swells[s.xx.astype(int)] * .5) & (near(u - 168, TALL) < swells[s.xx.astype(int)])
    s.fill(swell(seam) & ~seam, 'lode', 0); s.fill(seam, 'blackiron', 1)
    p = np.argwhere(seam)
    for i in range(170):
        y, x0 = p[int(g.integers(0, len(p)))]
        w, a = g.uniform(5, 13), g.uniform(-.5, .5)
        q = [(x0 + np.cos(a + v) * w * h, y + np.sin(a + v) * w * .6 * h) for v, h in zip(np.arange(5) * 1.257, g.uniform(.6, 1, 5))]
        m = s.shape(*q) & seam
        s.fill(m, 'blackiron', int(g.choice((1, 1, 2, 2)))); s.fill(m & ~by(m, 0, 1), 'blackiron', 3); s.fill(m & ~by(m, 0, -1), 'blackiron', 0)
    glint = np.zeros_like(seam)
    for i in range(16):
        y, x0 = p[int(g.integers(0, len(p)))]
        w = g.uniform(3, 6.5)
        m = s.shape((x0, y - w * .7), (x0 + w, y), (x0 + w * .2, y + w * .6), (x0 - w * .7, y + w * .1)) & seam
        s.fill(m, 'blue', 1); s.fill(m & (near(s.xx - x0, WIDE) + near(s.yy - y, TALL) < 0), 'blue', 2); s.fill(m & ~by(m, 0, 1) & ~by(m, 1, 0), 'blue', 3)
        glint |= m
    s.under = np.where(glint, .35, np.where(seam, .8, 1))

    def timber(pts, wide, tone=1):
        """A beam, squared with an axe."""
        (x0, y0), (x1, y1) = pts
        way = np.arctan2(y1 - y0, x1 - x0)
        nx, ny = -np.sin(way) * wide / 2, np.cos(way) * wide / 2
        m = s.shape((x0 + nx, y0 + ny), (x1 + nx, y1 + ny), (x1 - nx, y1 - ny), (x0 - nx, y0 - ny))
        s.fill(swell(m) & ~m, 'lode', 0); s.fill(m, 'drift', tone); s.fill(m & ~(by(m, 0, 1) & by(m, 1, 0)), 'drift', tone + 1); s.fill(m & ~(by(m, 0, -1) & by(m, -1, 0)), 'drift', tone - 1)
        s.fill(s.trace([(x0 + (x1 - x0) * .2, y0 + (y1 - y0) * .2), (x0 + (x1 - x0) * .66, y0 + (y1 - y0) * .66)]) & m, 'drift', tone - 1)

    # what they took of it: the slot stands open, on the props they wedged in it
    top = lambda x0: 168 + fold[int(x0) % WIDE] - slip[int(168 + fold[int(x0) % WIDE]) % TALL, int(x0) % WIDE]
    q = [(38, top(38) + 3), (60, top(60) - 9), (96, top(96) - 13), (134, top(134) - 12), (168, top(168) - 5), (178, top(178) + 6), (150, top(150) + 15), (104, top(104) + 18), (62, top(62) + 14)]
    m = s.shape(*broken_line(q + q[:1], 741, .1, 10))
    s.fill(m, 'lode', 0); s.under[m] = 1
    s.fill(swell(m) & ~m & (by(m, 0, 1)), 'lode', 3)
    for x0, lean in ((72, 4), (107, -3), (141, 5)):
        timber(((x0, top(x0) - 10), (x0 + lean, top(x0) + 15)), 6)
    # a gallery older than the maps: frame after frame of it, to where the roof came in
    x0, y0 = 262, 306
    q = [(x0 - 12, y0 + 40), (x0 - 16, y0 + 8), (x0 - 4, y0 - 7), (x0 + 60, y0 - 8), (x0 + 124, y0 - 4), (x0 + 158, y0 - 12), (x0 + 176, y0 + 10), (x0 + 172, y0 + 40)]
    m = s.shape(*broken_line(q + q[:1], 742, .07, 12))
    s.fill(m, 'lode', 0); s.under[m] = 1
    s.fill(m & (cloud(23, 17, 743) > .6) & (s.xx < x0 + 128), 'lode', 1)
    s.fill(by(m, 0, 1) & ~m, 'lode', 3)
    for i in range(3):
        timber(((x0 + i * 34, y0 - 1 + i % 2), (x0 + 33 + i * 34, y0 + (i == 2) * 3)), 6)
    timber(((x0 + 104, y0 + 3), (x0 + 137, y0 + 25)), 6)
    for i in range(4):
        timber(((x0 + 3 + i * 34, y0 + 4 + i // 3 * 2), (x0 + 3 + i * 34 + (0, 1, -1, 3)[i], y0 + 38)), 6)
    for i in range(3):  # its back is boarded
        for j in range(2):
            m = s.shape((x0 + 8 + i * 34, y0 + 11 + j * 10), (x0 + 31 + i * 34, y0 + 11 + j * 10 + (i + j) % 2), (x0 + 31 + i * 34, y0 + 16 + j * 10), (x0 + 8 + i * 34, y0 + 16 + j * 10))
            if (i, j) != (1, 1):
                s.fill(m, 'drift', 0); s.fill(m & ~by(m, 0, 1), 'drift', 1)
    for i in range(38):
        a = g.uniform(0, 1)
        w = g.uniform(6, 17) * (1 - a * .3)
        cobble(s, x0 + 172 - a * 62, y0 + 38 - (1 - a) * 40 * g.random() ** .8, w, w * .7, int(g.choice((1, 2, 2, 3))), 750 + i)
    return s


def vault_deep():
    """The mountain itself, black and close-grained, with gold running in it: that is why the kings dug here. And what the first of them built, before the others built over it."""
    s, g = Section('marble'), rng(761)
    p = np.array([((i + .5 * (j % 2) + g.uniform(-.44, .44)) * WIDE / 7, (j + g.uniform(-.42, .42)) * TALL / 6) for j in range(6) for i in range(7)])
    d = np.array([(near(s.xx - cx, WIDE) + near(s.yy - cy, TALL) * .3) ** 2 + (near(s.yy - cy, TALL) * 1.35) ** 2 - more for (cx, cy), more in zip(p, g.choice((-500, 0, 700, 1500), len(p)))])
    k = np.argmin(d, 0)
    t = g.choice((1, 2, 2, 2, 3), len(p))[k]
    for i, (cx, cy) in enumerate(p):
        a = g.uniform(.5, 1.4)
        lie = near(s.xx - cx, WIDE) * np.cos(a) + near(s.yy - cy, TALL) * np.sin(a)
        t = np.where((k == i) & (lie > g.uniform(6, 22)), np.maximum(t - 1, 0), np.where((k == i) & (lie < -g.uniform(18, 30)), t + 1, t))
    s.lay(s.yy >= 0, t)
    edge = (k != by(k, 1, 0)) | (k != by(k, 0, 1))
    s.lay(edge & (cloud(9, 12, 762) > .4), 0); s.by(by(edge & (cloud(9, 12, 762) > .4), 1, 1), 1)
    s.tidy(1)
    # the gold: two runs of it, thick where the rock gaped
    gold = np.zeros(s.c.shape, bool)
    for q, seed in (([(0, 60), (70, 96), (136, 92), (214, 148), (280, 214), (356, 226), (430, 300), (512, 60 + TALL)], 770), ([(318, 0), (352, 48), (414, 74), (440, 126), (498, 158), (528, 210)], 771)):
        run = broken_line(q, seed, .13, 9)
        for i in range(0, len(run) - 2, 2):
            wide = (1, 2, 3, 5, 3, 2)[i // 2 % 6]
            m = s.trace(run[i:i + 3], (wide, (1, 2, 3, 5, 3, 2)[(i // 2 + 1) % 6]))
            s.lay(swell(m) & ~gold & ~m, 0); gold |= m
            if i % 10 == 4:
                x, y = run[i]
                gold |= s.trace(broken_line([(x, y), (x + g.uniform(16, 44), y + g.choice((-1, 1)) * g.uniform(18, 52))], seed + i, .2, 8))
    s.fill(gold, 'oldgold', 2); s.fill(gold & ~by(gold, 0, 1) & (cloud(17, 23, 772) > .4), 'oldgold', 3); s.fill(gold & ~by(gold, 0, -1) & by(gold, 0, 1), 'oldgold', 1)
    s.under = np.where(gold, .55, 1)
    # the first king's wall: great blocks, a carved course, pillars that carry nothing now
    out = [(18, 212), (30, 178), (22, 152), (58, 140), (62, 118), (232, 116), (262, 132), (250, 158), (274, 178), (268, 214), (286, 236), (236, 258), (120, 262), (72, 248)]
    inside = s.shape(*out)
    y = 118
    for row, high in enumerate((16, 15, 9, 17, 16, 17, 16, 17, 16)):
        x = 8 - row % 2 * 17 + g.uniform(-3, 3)
        while x < 300:
            w = g.uniform(26, 40) if row != 2 else 24
            if inside[int(y + high / 2) % TALL, int(x + w / 2) % WIDE] and (row, int(x) // 40) not in ((4, 2), (6, 5)):
                s.under[s.shape((x, y), (x + w, y), (x + w, y + high), (x, y + high))] = 1
                s.lay(s.shape((x - 1, y - 1), (x + w, y - 1), (x + w, y + high), (x - 1, y + high)), 0)
                block(s, x, y, x + w - 2, y + high - 2, int(g.choice((2, 3, 3))), int(g.integers(0, 9999)), .3)
                if row == 2:  # its carved course
                    for i in range(3):
                        m = s.shape((x + 3 + i * 7, y + 4), (x + 6 + i * 7, y + 1), (x + 9 + i * 7, y + 4), (x + 6 + i * 7, y + 6))
                        s.lay(m, 1)
                        if (int(x) + i) % 4 == 0:
                            s.fill(m & ~by(m, 0, -1), 'oldgold', 3); s.under[m] = .55
            x += w
        y += high
    for x, y0, y1 in ((104, 158, 256), (186, 158, 250)):
        m = s.shape((x, y0), (x + 15, y0), (x + 15, y1), (x, y1))
        s.lay(swell(m) & ~m, 0); s.lay(m, 3); s.lay(m & (near(s.xx - x, WIDE) >= 12), 2); s.lay(m & (near(s.xx - x, WIDE) < 1), 4); s.under[m] = 1
        for dx in (4, 8, 12):
            s.lay(m & (near(s.xx - x, WIDE) == dx), 1)
        for dy, more, high in ((0, 3, 4), (4, 1, 3), (y1 - y0 - 5, 3, 5)):
            c = s.shape((x - more, y0 + dy), (x + 15 + more, y0 + dy), (x + 15 + more, y0 + dy + high), (x - more, y0 + dy + high))
            s.lay(swell(c) & ~c, 0); s.lay(c, 3); s.lay(c & ~by(c, 0, 1), 4); s.lay(c & ~by(c, 0, -1), 1)
    # between them a blind arch, bricked up in his son's day
    x, y = 153, 200
    dx, dy = near(s.xx - x, WIDE), near(s.yy - y, TALL)
    far = np.hypot(dx, dy)
    ringed = (far < 27) & (dy < 1) | (np.abs(dx) < 27) & (dy >= 0) & (dy < 52)
    hole = (far < 19) & (dy < 1) | (np.abs(dx) < 19) & (dy >= 0) & (dy < 52)
    s.lay(ringed, 3); s.lay(ringed & ~hole & (np.mod(np.arctan2(dy, dx) * 3.2, 1) < .12) & (dy < 0), 1); s.lay(ringed & ~by(ringed, 0, 1) & ~hole, 4); s.lay(hole, 0)
    for row in range(8):
        for i in range(5):
            x0, y0 = x - 24 + i * 11 + row % 2 * 5, y - 16 + row * 9
            m = s.shape((x0, y0), (x0 + 9, y0), (x0 + 9, y0 + 7), (x0, y0 + 7)) & hole & ~swell(~hole)
            if (row, i) not in ((1, 2), (2, 2), (2, 3)):
                s.lay(m, 1 + (row * 3 + i) % 4 // 3); s.lay(m & ~by(m, 0, 1), 2)
    # and a second of its halls, of which there is a corner
    for row, (a, z) in enumerate(((392, 452), (380, 470), (372, 486), (384, 500))):
        x = a
        while x < z:
            w = g.uniform(24, 36)
            y0 = 322 + row * 16
            s.lay(s.shape((x - 1, y0 - 1), (x + w, y0 - 1), (x + w, y0 + 16), (x - 1, y0 + 16)), 0)
            block(s, x, y0, x + w - 2, y0 + 14, int(g.choice((2, 2, 3))), int(g.integers(0, 9999)), .5)
            s.under[s.shape((x, y0), (x + w, y0), (x + w, y0 + 16), (x, y0 + 16))] = 1
            x += w
    return s


def forge_deep():
    """The peak Morvax cut his forge in: basalt that cooled in columns, seen on their ends, and in some of the joints it never did cool."""
    b, (y, x) = Band(W), np.mgrid[0:W, 0:W].astype(float)
    g = rng(251)
    # nearly regular, as columns are: a lattice, shaken
    at = np.array([((i + .5 * (j % 2)) * W / 8 + g.uniform(-4, 4), j * W / 9 + g.uniform(-3.4, 3.4)) for j in range(9) for i in range(8)])
    round_ = lambda d: (d + W / 2) % W - W / 2
    d = np.sort(np.stack([np.hypot(round_(x - cx), round_(y - cy) * 1.12) for cx, cy in at]), 0)
    k = np.argmin(np.stack([np.hypot(round_(x - cx), round_(y - cy) * 1.12) for cx, cy in at]), 0)
    joint = d[1] - d[0] < 1.5
    tone = g.choice([1, 1, 2, 2, 2, 3], len(at))[k]
    b.fill(b.yy >= 0, 'cinder', b.whole(tone))
    # each end broke off at its own height: lit from the upper left, dark under the lower right
    b.fill(b.whole(ring(W, 17, 19, 252) + .02 * (round_(x - at[k][..., 0]) + round_(y - at[k][..., 1])) < .3), 'cinder', b.whole(np.minimum(tone + 1, 3)))
    b.fill(b.whole(ring(W, 13, 15, 253) - .02 * (round_(x - at[k][..., 0]) + round_(y - at[k][..., 1])) < .26), 'cinder', b.whole(np.maximum(tone - 1, 0)))
    tidy_band(b, 2)
    gap = b.whole(joint)
    b.fill(~gap & move(gap, 1, 0) & b.whole(ring(W, 11, 9, 254) > .35), 'cinder', b.whole(np.minimum(tone + 1, 4)))
    b.fill(~gap & move(gap, 0, 1) & b.whole(ring(W, 11, 9, 254) > .35), 'cinder', b.whole(np.minimum(tone + 1, 4)))
    b.fill(gap, 'cinder', 0)
    # where it is still hot: along two ways down through the rock
    heat = np.zeros((W, W))
    for px, py, way, long, seed in ((6, 20, .72, 92, 1), (84, 70, .35, 70, 2), (30, 96, -.5, 34, 3)):
        h, a = rng(260 + seed), way
        for i in range(long):
            a = way + .8 * np.sin(i * .09 + seed) + h.normal(0, .1)
            px, py = px + np.cos(a), py + np.sin(a)
            heat = np.maximum(heat, np.clip(1 - np.hypot(round_(x - px), round_(y - py)) / 9, 0, 1) * min(1, i / 12 + .3, (long - i) / 16 + .3))
    hot = joint & (heat > .22)
    b.fill(grow(b.whole(hot & (heat > .5))) & ~gap, 'ember', 1)
    b.fill(b.whole(hot), 'ember', b.whole(np.select([heat > .62, heat > .4], [4, 3], 2)))
    b.fill(b.whole(hot & (heat > .74)), 'flame', b.whole(np.where(heat > .88, 2, 1)))
    return b


DEEP = {'sea': sea_deep, 'crypt': crypt_deep, 'mine': mine_deep, 'ice': ice_deep, 'vault': vault_deep}


def forge(folder=WORLD):
    """Round Morvax's forge (scripts/room_yard.gd), which is a room, not a dungeon."""
    forge_deep().piece(0, 0, W, W).image().crop((1, 1, W + 1, W + 1)).convert('RGB').save(os.path.join(folder, 'forge_rock.png'))


def deep(look, folder=WORLD):
    """Round a look's halls (DungeonArt.deep); and what burns in it, where anything does (`light`: what it adds, its alpha how many others burn before it)."""
    rock = DEEP[look]()
    rock.picture().save(os.path.join(folder, look + '_rock.png'))
    if hasattr(rock, 'light'):
        Image.fromarray(rock.light).save(os.path.join(folder, look + '_rock_lit.png'))


if __name__ == '__main__':  # one of them, by day and as the game's dark leaves it: python dungeon_deep.py LOOK OUT.png [SCALE]
    import sys
    k = int(sys.argv[3]) if len(sys.argv) > 3 else 2
    one = DEEP[sys.argv[1]]().picture().convert('RGB')
    out = Image.new('RGB', (WIDE * k, TALL * k * 2))
    out.paste(big(one, k), (0, 0))
    out.paste(big(Image.fromarray((np.array(one) * (.5, .48, .62)).astype(np.uint8)), k), (0, TALL * k))
    out.save(sys.argv[2])
