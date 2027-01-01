"""Shelters somebody carried here, pitched in the wind and lives in: `python -B tents.py [folder]` draws assets/world/tents.png,
tents_lit.png (what shines of them at night) and tents.json.

A tent is a few sheets hung on what holds them. `Tent.sheet` paints one: its outline, the way it leans, and its folds, each a ridge of
cloth from where it is held to where it lets go; the light on them is worked out from that, so every fold is lit on one side and dark on
the other, and all sixteen stand under one sun. Then the mouth, the dark in it and the one lamp deep in the dark; the rest by hand."""
import sys
from clay import fur
from things_shapes import *
from trees import drape

W, H, G, M = 88, 84, 74, 44  # the canvas, the last row that stands on the ground, the line between the two cells
YY, XX = np.mgrid[0:H, 0:W]
SUN = np.array([-.50, .68, .54]) / np.linalg.norm([-.50, .68, .54])


# ------------------------------------------------------------------ shapes

def smooth(pts, closed=True, k=10):
    """A smooth line through the points; (x, y, 1) is a corner."""
    n, out = len(pts), []
    at = (lambda i: pts[i % n]) if closed else (lambda i: pts[max(0, min(n - 1, i))])
    for i in range(n if closed else n - 1):
        p, a, b, q = (np.array(at(i + j)[:2], float) for j in (-1, 0, 1, 2))
        m0 = b - a if len(at(i)) > 2 else (b - p) / 2
        m1 = b - a if len(at(i + 1)) > 2 else (q - a) / 2
        for j in range(k):
            t = j / k
            out.append((2 * t ** 3 - 3 * t * t + 1) * a + (t ** 3 - 2 * t * t + t) * m0 + (3 * t * t - 2 * t ** 3) * b + (t ** 3 - t * t) * m1)
    return np.array(out if closed else out + [np.array(pts[-1][:2], float)])


def cut(draw):
    """The pixels at least half covered by what `draw(pen, scale)` draws."""
    im = Image.new('L', (W * 8, H * 8))
    draw(ImageDraw.Draw(im))
    return np.array(im.resize((W, H), Image.BOX)) >= 128


def area(*pts):
    return cut(lambda d: d.polygon([(x * 8, y * 8) for x, y in smooth(pts)], fill=255))


def stroke(pts, *r):
    """A bent stick, as thick as `r` (half its width) from its first point to its last."""
    line = smooth(pts, False, 24)
    rs = np.interp(np.linspace(0, 1, len(line)), np.linspace(0, 1, len(r)), r) if len(r) > 1 else np.full(len(line), r[0])
    return cut(lambda d: [d.ellipse(((x - q) * 8, (y - q) * 8, (x + q) * 8, (y + q) * 8), fill=255) for (x, y), q in zip(line, rs)])


def thread(*pts):
    """A line one pixel wide, without elbows."""
    path = []
    for x, y in smooth(pts, False, 40):
        p = (int(np.floor(x)), int(np.floor(y)))
        if not path or path[-1] != p:
            path.append(p)
    i = 1
    while i < len(path) - 1:
        a, b = path[i - 1], path[i + 1]
        if abs(a[0] - b[0]) == 1 and abs(a[1] - b[1]) == 1:
            del path[i]
        else:
            i += 1
    return path


class Fold:
    """A ridge of cloth along `pts`, half as wide as `wide` (from first to last), `high`: how steep its sides are (below 0: a hollow)."""

    def __init__(self, pts, wide, high, ends=(.0, .25)):
        self.line, self.high = smooth(pts, False, 14), high
        t = np.linspace(0, 1, len(self.line))
        self.wide = np.interp(t, np.linspace(0, 1, len(wide)), wide)
        self.much = np.clip(t / max(ends[0], 1e-6), 0, 1) * np.clip((1 - t) / max(ends[1], 1e-6), 0, 1)

    def __call__(self, x, y):
        far = np.hypot(x[..., None] - self.line[:, 0], y[..., None] - self.line[:, 1])
        i = np.argmin(far / self.wide, axis=-1)
        q = np.take_along_axis(far, i[..., None], -1)[..., 0] / self.wide[i]
        return np.where(q < 1, (1 + np.cos(np.pi * np.minimum(q, 1))) / 2, 0) * self.high * self.wide[i] * self.much[i]


# ------------------------------------------------------------------ a tent

LAMP = ["..i..", ".iIi.", "iyYyi", "iyYyi", ".ihi."]
FIRE = ["....f....", "...fF.f..", "..fFFfF..", ".eFYFYFe.", ".cEFYFEc.", "kcckckcck"]
BURNS = {'k': C('char', 0), 'c': C('char', 1), 'e': (C('ember', 2), C('flame', 1)), 'E': (C('flame', 1), C('flame', 2)), 'f': (C('flame', 0), C('flame', 1)), 'F': (C('flame', 1), C('flame', 2)), 'Y': (C('flame', 2), C('flame', 4))}
LIT = {'i': C('blackiron', 1), 'I': C('blackiron', 3), 'h': C('blackiron', 2), 'y': (C('flame', 2), C('flame', 3)), 'Y': (C('flame', 3), C('flame', 4))}

class Tent:
    """`c`: its picture. `through`: the ramp each pixel of cloth takes with the lamp behind it (-1: none comes through);
    `deep`: how deep in a fold it lies."""

    def __init__(self):
        self.c = Cel(W, H)
        self.through, self.deep = np.full((H, W), -1), np.zeros((H, W), int)
        self.flaps, self.smoke, self.wide = [], None, 44

    def sheet(self, m, ramp, lean=(0, .15), folds=(), base=1, steps=(.05, .36, .62, .87), lit=None, wear=(.02, 5, 14), seed=1, line=0, grain=0):
        """`lean`: the way it faces, to the right and up. `wear`: how much its tones wander where they meet, and over how many pixels
        (narrow and tall: hair). `lit`: the ramp it glows in. `line`: the tone of its edge on what lies behind it (None: no edge)."""
        def high(x, y):
            return sum((f(x, y) for f in folds), np.zeros(x.shape))
        x, y = XX + .5, YY + .5
        gx, gy = high(x + .5, y) - high(x - .5, y), high(x, y + .5) - high(x, y - .5)
        n = np.stack([lean[0] - gx, lean[1] + gy, np.ones(x.shape)], -1)
        v = (n @ SUN) / np.linalg.norm(n, axis=-1) + wear[0] * (noise(H, W, wear[1], seed, wear[2]) - .5) * 2 + grain
        t = base + sum((v > s).astype(int) for s in steps)
        t = tidy(t, m, 2)
        if line is not None:
            self.c.c = np.where(grow(m) & ~m & self.c.a, C(ramp, line), self.c.c)
        self.c.fill(m, ramp, t)
        self.through = np.where(m, RAMP[lit] if lit else -1, self.through)
        self.deep = np.where(m, t - int(np.median(t[m])), self.deep)
        return m

    def shade(self, m, by=-1):
        """A tone deeper, by night too."""
        self.c.shade(m, by)
        self.deep = np.where(m, self.deep + by, self.deep)

    def solid(self, m, ramp, t=3, dark=2):
        """A pole, a bone, a stone: lit on its upper left, dark on its lower right, its own dark line on what lies behind."""
        self.c.c = np.where(grow(m) & ~m & self.c.a, INK, self.c.c)
        solid(self.c, m, ramp, t, dark)
        self.through = np.where(m, -1, self.through)
        return m

    def dots(self, pts, *codes):
        """Pixels along a path, the colours in turn: a rope, a row of stitches ('None' leaves the cloth)."""
        for i, (x, y) in enumerate(pts):
            if codes[i % len(codes)] is not None:
                self.c.dot(x, y, codes[i % len(codes)])



    def mouth(self, m, lamp, rings=(3, 5.5, 9, 13, 18), dark=('ink', 0)):
        """The way in, and the dark behind it with one lamp hung deep in it: a breath of warmth round it by day, the whole room by night."""
        self.shade(grow(m) & ~m, -2)
        self.c.fill(m, *dark)
        self.through = np.where(m, -1, self.through)
        far = np.hypot(XX + .5 - lamp[0], (YY + .5 - lamp[1]) * .92)
        self.c.fill(m & (far < 7.5), 'umber', 0)
        self.c.fill(m & (far < 4.6), 'umber', 1)
        self.room = lamp, rings
        ys, xs = np.nonzero(m)
        self.door = [int(xs.min()), int(ys.min()), int(np.ptp(xs)) + 1, int(np.ptp(ys)) + 1]
        self.warm(m)

    def warm(self, m, by=0):
        """What the lamp makes of what it falls on: rings of light round it, each a tone lower, then nothing."""
        (x, y), rings = self.room
        far = np.hypot(XX + .5 - x, (YY + .5 - y) * .92)
        k = 5 - sum((far > r).astype(int) for r in rings) + by
        self.c.glow = np.where(m & (far < rings[-1]) & (k >= 0), RAMP['amber'] * 8 + np.clip(k, 0, 5), np.where(m, -1, self.c.glow))

    def lamp(self, rows=LAMP):
        """A small tin lantern, its flame where `mouth` hung it."""
        x, y = self.room[0]
        self.c.map(int(x) - 2, int(y) - 4, rows, LIT)

    def fire(self):
        """Or a low fire of somebody's, in a hole in the ground."""
        x, y = self.room[0]
        self.c.map(int(x) - 4, int(y) - 5, FIRE, BURNS)

    def stripes(self, m, odd, ramp, lit=None, by=0):
        """The widths of cloth where `odd` are of another dye, in the same folds."""
        on = m & odd
        self.c.fill(on, ramp, self.c.c % 8 + by)
        self.through = np.where(on, RAMP[lit] if lit else self.through, self.through)

    def glowing(self, rings, top=4, flat=1., at=None):
        """The lamp seen through the cloth: rings of it, the folds darker; what is not cloth stands dark against it."""
        x, y = at or self.room[0]
        far = np.hypot(XX + .5 - x, (YY + .5 - y) * flat)
        k = top - sum((far > r).astype(int) for r in rings) + np.clip(self.deep, -2, 1)
        on = (self.through >= 0) & (far < rings[-1]) & (k >= 0) & (self.c.glow < 0) & (self.c.c >= 0) & (self.c.c != INK)
        self.c.glow = np.where(on, self.through * 8 + np.clip(k, 0, SIZE[np.maximum(self.through, 0)] - 1), self.c.glow)

    def wet(self, m, tide, ramp=None, by=-1, seed=4):
        """Where the damp of the ground has climbed into the cloth, under `tide` (x, y points): a tone down, or gone the colour of `ramp`,
        its last edge a darker line."""
        xs, ys = zip(*tide)
        line = np.interp(np.arange(W), xs, ys) + (noise(H, W, 3.4, seed)[0] - .5) * 5
        low = m & (self.through >= 0) & (YY > line)
        if ramp:
            self.c.fill(low, ramp, self.c.c % 8 + by)
            self.deep = np.where(low, self.deep - 1, self.deep)
        else:
            self.shade(low, by)
        self.shade(low & ~move(low, 0, 1) & (XX % 7 > 1), -1)

    def seam(self, m, *pts):
        """Two widths of cloth sewn together: a tone down, a stitch showing here and there."""
        on = np.zeros((H, W), bool)
        for x, y in thread(*pts):
            on[min(max(y, 0), H - 1), min(max(x, 0), W - 1)] = True
        self.shade(on & m, -1)

    def patch(self, m, on, ramp, by=0, stitch=('plaster', 4)):
        """A piece of something else sewn over a tear: it takes the folds of the cloth under it, its stitches round it."""
        m = m & on
        t = np.clip((self.c.c % 8 + 4) // 2 + by, 0, SIZE[RAMP[ramp]] - 1)
        rim = grow(m) & ~m & on
        self.c.shade(rim, -1)
        self.c.fill(m, ramp, t)
        for x, y in zip(*np.nonzero(rim)[::-1]):
            if (x + 2 * y) % 5 == 0:
                self.c.dot(x, y, C(*stitch))

    def rope(self, *pts, ramp='thatch'):
        """A line under strain, twisted: after the outline, for it has none."""
        self.dots(thread(*pts), C(ramp, 3), C(ramp, 3), C(ramp, 1))

    def peg(self, x, y, left=False):
        """What a rope is made fast to: a cut stick driven in aslant, leaning away from the pull; `x`, `y`: where the rope takes it."""
        self.front(lambda n: n.map(x - 1, y - 1, ['ab.', 'ab.', '.ab', '.ab'], {'a': C(T, 4), 'b': C(T, 2)}, flip=left))

    def lying(self, m, sink=2):
        """Snow on `m`: white where it looks up, blue at its foot."""
        solid(self.c, m, 'snow', 4, sink)
        self.through = np.where(m, -1, self.through)

    def valance(self, line, n, deep, ramps, round_too=True, lit=('ember', 'pale')):
        """The edge of a fair's roof: `n` tongues of cloth along `line` ((x, y), left to right), the dyes in turn, a gilt cord where they are sewn on."""
        xs, ys = zip(*smooth(line, False, 24))
        u = np.arange(n + 1) / n
        at = xs[0] + (xs[-1] - xs[0]) * ((1 - np.cos(np.pi * (.12 + .76 * u)) / np.cos(np.pi * .12)) / 2 if round_too else u)
        for i, (a, b) in enumerate(zip(at, at[1:])):
            ya, yb, ym = (np.interp(x, xs, ys) for x in (a, b, (a + b) / 2))
            m = area((a, ya, 1), ((a + b) / 2, ym, 1), (b, yb, 1), (b - .1, yb + deep * .55), ((a + b) / 2, ym + deep), (a + .1, ya + deep * .55))
            t = 3 - (u[i] > .55) - (u[i] > .8)
            self.c.fill(m, ramps[i % 2], t)
            self.c.shade(m & ~move(m, -1, -1), -1)
            self.c.fill(m & ~move(m, 1, 0), ramps[i % 2], t + 1)
            self.through, self.deep = np.where(m, RAMP[lit[i % 2]], self.through), np.where(m, 0, self.deep)
        self.dots(thread(*line), C('gilt', 3), C('gilt', 3), C('gilt', 1))

    def pennon(self, x, y, ramp, long=13):
        """A strip of the same dye at the head of a pole."""
        q = long / 13
        self.front(lambda n: solid(n, area((x, y, 1), (x + 4 * q, y - .8), (x + 8 * q, y + 1), (x + 13 * q, y + .6, 1), (x + 10 * q, y + 3, 1), (x + 13 * q, y + 5.4, 1), (x + 8 * q, y + 5.8), (x + 4 * q, y + 4.2), (x, y + 5, 1)), ramp, 3, 1))

    def front(self, draw):
        """A thing with its own line, before what is there."""
        n = Cel(W, H)
        draw(n)
        ink(n)
        self.c.put(n, 0, 0)
        self.through = np.where(n.a, -1, self.through)


def slices(m, cx, n, turn=0.):
    """Which of the `n` widths a round cloth is sewn of each pixel is on, counted across the half we see."""
    half = np.maximum(1, np.where(m, np.abs(XX + .5 - cx), 0).max(axis=1))[:, None]
    return np.floor((np.arcsin(np.clip((XX + .5 - cx) / half, -1, 1)) / np.pi + .5 + turn / n) * n).astype(int)


def round_(m, cx, much=1.15, up=.3):
    """The way the cloth faces round a pole: to the left on its left, to the right on its right, by how wide `m` is in each row."""
    half = np.maximum(1, np.where(m, np.abs(XX + .5 - cx), 0).max(axis=1))[:, None]
    return np.clip((XX + .5 - cx) / half, -1, 1) * much, np.full((H, W), up)


def ragged(m, seed, deep=3, wide=(2, 4)):
    """A mask whose foot ends in locks of hair, no two alike."""
    g, out, x = rng(seed), m.copy(), 0
    while x < W:
        n, d = int(g.integers(wide[0], wide[1] + 1)), int(g.integers(1, deep + 1))
        for i in range(n):
            col = np.flatnonzero(m[:, min(x + i, W - 1)])
            short = round(d * abs(2 * i + 1 - n) / n)
            if len(col) and short:
                out[col[-1] - short + 1:col[-1] + 1, min(x + i, W - 1)] = False
        x += n
    return out



# ------------------------------------------------------------------ who sleeps where

BOOT = """
.abbc...
.abbc...
.abbc...
.bbbc...
.abbbcc.
abbbbbbc
dddddddd""".split()


def traveller(snowy=False):
    """A small ridge tent of old canvas, left as it stood; one boot was never fetched. `snowy`: a winter later."""
    s = Tent()
    c = s.c
    a, b, fl, fr, bl = (51, 31), (34, 27), (31, 74.6), (65, 73), (17, 66)
    s.solid(stroke([(35, 32), (33.6, 21.5)], 1.2), T, 3)
    s.solid(stroke([(51, 36), (51.6, 25)], 1.3), T, 3)
    slope = area((*b, 1), (42, 32), (*a, 1), (42.5, 53), (*fl, 1), (27, 73.6), (23, 70.4), (*bl, 1), (27.4, 47))
    s.sheet(slope, 'canvas', (-.60, .42), [Fold([(35, 29), (30, 48), (21, 68)], (1.5, 3, 4), -.6), Fold([(49, 32), (41, 52), (28, 73)], (1.5, 3, 4), -.5),
                                           Fold([(42, 33), (36, 52), (25, 71)], (1.5, 3, 3.5), .5), Fold([(37, 29), (43, 35), (50, 33)], (1.5, 2.5, 1.5), -.4)], lit='pale', seed=2)
    s.seam(slope, (42, 32), (35, 52), (24, 71))
    front = area((*a, 1), (57.6, 53), (*fr, 1), (57, 74.2), (46, 74.2), (38, 74.8), (*fl, 1), (42.5, 53))
    s.sheet(front, 'canvas', (.10, -.05), [Fold([(51, 33), (58, 54), (62, 73)], (1, 2, 3), .6)], lit='pale', seed=3)
    s.mouth(area((50.4, 37, 1), (53.6, 52), (58, 74.6, 1), (40, 74.6, 1), (45, 56)), (50.5, 52))
    s.lamp()
    left = area((50.6, 34, 1), (48, 47), (44, 57), (44.5, 64), (45.4, 74.4, 1), (36, 75, 1), (39, 64), (41.5, 56), (46.4, 44))
    s.sheet(left, 'canvas', (-.30, -.1), [Fold([(50, 36), (43.5, 56), (42, 74)], (1, 1.7, 2.8), .8)], lit='pale', seed=5)
    s.dots(thread((40, 57), (43, 58.4), (45.4, 57.4)), C('rust', 3), C('rust', 2))
    s.wet(slope | front | left, [(17, 60), (31, 68), (46, 69), (65, 67)])
    s.patch(area((27, 51, 1), (33, 49, 1), (32, 55.6, 1), (25.4, 57.4, 1)), slope, 'woad', -1)
    if snowy:                                                  # it holds where the cloth sags, and slides to the foot
        s.lying(slope & area((34, 25, 1), (42, 29), (52, 29, 1), (49, 36), (45, 37), (42, 43), (38.6, 41), (36, 46), (33, 44.6), (30, 48), (29, 38)))
        s.lying(slope & area((24, 56), (29, 55), (29, 60), (25, 63), (21, 61)))
        s.lying(area((13, 72.4), (16, 67.4), (21, 68.6), (26, 71), (31, 71.4), (36, 73), (43, 73.4, 1), (44, 75.4, 1), (28, 75.4), (18, 74)))
        s.lying(area((56, 75.4, 1), (57, 73.6), (62, 71.6), (67, 72.4), (73, 73.6, 1), (72, 75.4, 1)))
    c.outline()
    s.glowing((10, 17, 25, 33))
    s.rope((51.8, 27), (62, 46), (73, 63)); s.peg(73, 63)
    s.rope((33.5, 24), (23, 42), (14, 61)); s.peg(14, 61, True)
    s.front(lambda n: n.map(64, 68, BOOT, key(boot='edcba')))
    if snowy:
        s.front(lambda n: solid(n, area((13, 66.4, 1), (15.4, 63.6), (19, 66.4, 1)), 'snow', 4)); s.front(lambda n: solid(n, area((67.6, 68.4, 1), (71.6, 65.6), (75, 68.4, 1)), 'snow', 4))
        c.map(33, 19, ['.www.', 'wwwws'], {'w': C('snow', 5), 's': C('snow', 3)}); c.map(50, 23, ['.www.', 'wwwss'], {'w': C('snow', 5), 's': C('snow', 3)})
    s.flaps, s.wide = [[39, 57, 7, 17]], 48
    return s


def traveller_snow():
    return traveller(True)


BOOTS = ['ab..ab.', 'ab..ab.', 'bb..bb.', 'abb.abb', 'ddd.ddd']
CROWN = ['y....y....y', 'yy..yyy..yy', 'yyyyyyyyyyy', 'yyyyyyyyyyy', 'yyyyyyyyyyy', '...........', 'ggggggggggg']


# before there is a crown, the village's letter
LETTER = ['WWWWWWWWWWW', 'vWWWWWWWWWv', 'WvWWWWWWWvW', 'WWvWWWWWvWW', 'WWWvWrWvWWW', 'WWWWrrrWWWW', 'WWWWWrWWWWW', 'wwwwwwwwwww']


def crown(cloth='red', letter=False):
    """The crown's own, where its people keep a camp somebody else had: a fly of the country's cloth over cream walls, a gold hem, every rope as
    tight as the next, and before the door two boots standing to attention."""
    s = Tent()
    c = s.c
    back, top = (32, 17), (54, 21)                             # the ridge, from its far end to the door's
    for x, y in (back, top):
        s.solid(stroke([(x, y + 6), (x, y - 5)], 1.1), T, 3)
    wall = area((16.4, 45, 1), (37, 53, 1), (38, 74.6, 1), (17.4, 66.6, 1))
    s.sheet(wall, 'canvas', (-.36, .0), [Fold([(x, 47 + (x - 14) * .36), (x + .6, 67 + (x - 14) * .36)], (1.2, 2), .8) for x in (21, 28, 34.6)], lit='pale', seed=2)
    front = area((*top, 1), (70, 53, 1), (68.6, 73.6, 1), (53, 74.6), (38, 74.6, 1), (37, 53, 1))
    s.sheet(front, 'canvas', (.10, .0), [Fold([(65, 50), (64.6, 73)], (1.2, 1.8), .6), Fold([(41.6, 54), (41.4, 74)], (1.2, 1.8), .6)], lit='pale', seed=3)
    s.mouth(area((54, 33, 1), (60, 52), (61, 74.6, 1), (46, 74.6, 1), (47.4, 53)), (53.6, 53))
    s.lamp()
    for k, x in ((-1, 46.6), (1, 60.4)):                       # its two flaps, drawn back and tied at the same height
        flap = area((54 + k * .6, 32, 1), (54 + k * 5, 47), (x + k * .6, 60, 1), (x - k * .6, 74.6, 1), (x + k * 5, 74.4, 1), (x + k * 5.4, 60, 1), (54 + k * 9, 46))
        s.sheet(flap, 'canvas', (.26 * k - .06, -.04), [Fold([(54 + k * 2, 36), (x + k * 3, 60), (x + k * 2.4, 74)], (.8, 1.2, 1.8), .8)], lit='pale', seed=5 + k)
        s.dots(thread((x - k * .4, 60.4), (x + k * 5.2, 59.6)), C('amber', 4), C('amber', 3))
    fly = area((*back, 1), (43, 20.4), (*top, 1), (46.6, 38), (36, 57, 1), (30, 53.8), (25, 53.4), (20, 49.8), (14, 48.4, 1), (23.6, 31))
    folds = [Fold([(33, 19), (26, 34), (17, 48)], (1.4, 2.6, 3), .55), Fold([(36, 20), (31, 34), (21, 50)], (1, 2, 2.6), -.6), Fold([(47, 21), (40, 38), (30, 54)], (1.2, 2.4, 3), .6),
             Fold([(50, 23), (44, 38), (34, 55)], (1, 1.8, 2.4), -.7), Fold([(34, 18), (43, 23), (53, 22)], (1.4, 2.4, 1.4), -.35)]
    s.sheet(fly, 'ember', (-.30, .22), folds, base=0, steps=(.12, .52, .80, .985), wear=(.008, 5, 14), lit='ember', seed=4)
    edge = area((*top, 1), (70, 53, 1), (71, 56.4, 1), (68, 56.6, 1), (54, 27.4, 1), (47.4, 39), (37.4, 57.6, 1), (35.4, 57, 1), (45.6, 37))
    s.sheet(edge, 'ember', (.12, .10), base=-1, lit='ember', seed=6)
    s.dots(thread((14.4, 47.4), (20, 48.8), (25, 52.2), (30, 52.8), (36, 55.8)), C('amber', 4), C('amber', 3), C('amber', 3))
    s.dots(thread((37.8, 56), (48, 37.4), (54, 26.4), (60.4, 38.6), (68.6, 55.2)), C('amber', 3), C('amber', 4), C('amber', 3))
    white = {'W': C('plaster', 5), 'w': C('plaster', 3), 'v': C('plaster', 2), 'r': C('red', 3)}
    for j, row in enumerate(LETTER if letter else CROWN):      # sewn on as the cloth lies, a little aslant
        for i, ch in enumerate(row):
            if ch != '.':
                c.dot(28 + i - j // 3, 32 + j + i // 4, white[ch] if letter else C('amber', '..gyY'.index(ch) + (ch == 'y' and i < 7)))
    c.outline()
    s.glowing((11, 19, 27, 36), 4)
    for x, y in (back, top):
        s.front(lambda n: ball(n, x, y - 6, 1.7, 1.7, 'amber', (5, 4, 3, 2)))
    s.pennon(56, 12, 'ember', 11)
    for (x, y), (px, py) in (((14.6, 48), (15, 62)), ((25, 53), (21, 70)), ((36, 57), (32, 72)), ((69.6, 56), (72.6, 69))):
        s.rope((x, y), ((x + px) / 2 - .4, (y + py) / 2 + 1), (px, py)); s.peg(px, py, px < 44)
    s.front(lambda n: n.map(62, 70, BOOTS, key(boot='edcba')))
    dyed(c, 'ember', cloth)
    s.flaps, s.wide = [[56, 11, 13, 7]], 52
    return s


HALBERD = """
.......b...
......abc..
..a...abc..
.ab...abc..
aabb.aabb..
aabbbbabbbc
aabbbbabbbc
aabb.aabb..
.ab...bc...
..a...bc...
......cc...""".split()
COBBLE = """
.abb.
abbbc
bbccc""".split()


def strongbox(n, x, y):
    """The garrison's pay, still locked."""
    n.rect(x, y, x + 12, y + 9, C(T, 2)); n.rect(x, y, x + 12, y + 2, C(T, 3)); n.rect(x, y, x + 12, y, C(T, 4)); n.rect(x, y + 3, x + 12, y + 3, C(T, 0)); n.rect(x, y + 9, x + 12, y + 9, C(T, 1))
    for i in (1, 11):
        n.rect(x + i, y, x + i, y + 9, C('blackiron', 3)); n.dot(x + i, y, C('blackiron', 4))
    n.map(x + 7, y + 3, ['gg', 'gk', 'dd'], {'g': C('gilt', 3), 'k': INK, 'd': C('gilt', 1)})


def bandit():
    """A lean-to of tarred cloth on one of the garrison's own halberds, somebody's good cloak over the way in."""
    s = Tent()
    c = s.c
    top, low, left, foot, right = (58, 34), (33, 47), (13.6, 69), (42, 74.6), (69, 73.4)
    far = area((*top, 1), (64.6, 54), (*right, 1), (60, 74.6), (*foot, 1), (50, 55))
    s.sheet(far, 'fen', (.1, -.4), [Fold([(59, 36), (65, 56), (67, 73)], (1, 2, 2.5), .5)], base=0, seed=3)
    s.mouth(area((57.6, 39, 1), (62, 54), (65, 74.6, 1), (42, 74.6, 1), (50, 55)), (61, 56), (3.5, 6.5, 10, 14, 20))
    s.lamp()
    s.solid(stroke([(58.4, 74), (58, 23)], 1), T, 2)
    s.front(lambda n: strongbox(n, 53, 65))                    # what they carried off, and have not opened yet
    cloak = area((55.8, 41, 1), (58, 47), (57.4, 58), (59.6, 70.6, 1), (53, 72), (47, 70.8), (43.4, 72, 1), (47, 60), (52, 48))
    s.sheet(cloak, 'wine', (-.05, -.05), [Fold([(56, 42), (53, 56), (50.4, 72)], (1, 1.8, 2.6), .8), Fold([(56.6, 43), (56.4, 58), (57, 71)], (.8, 1.2, 2), .7),
                                          Fold([(55, 44), (49.6, 58), (46, 71)], (.8, 1.4, 1.8), .6)], base=0, lit='ember', seed=9)
    s.dots(((55, 42), (56, 42), (56, 41)), C('gilt', 3), C('gilt', 2), C('gilt', 4))
    near = area((*top, 1), (46, 45.4), (*low, 1), (24, 55.6), (*left, 1), (19, 72), (28, 72.6), (35, 74.4), (*foot, 1), (49.4, 55.6))
    s.sheet(near, 'fen', (-.24, .28), [Fold([(57, 35), (46, 55), (39, 74)], (1.4, 3, 4), .75), Fold([(56, 36), (42, 54), (29, 73)], (1.2, 2.6, 4), -.7),
                                       Fold([(34, 48), (33, 60), (33, 74)], (1.2, 2.4, 3.6), .75), Fold([(33, 48), (26, 61), (21, 71)], (1.2, 2.6, 3.4), -.75),
                                       Fold([(34, 48), (46, 49), (57, 36)], (1.6, 3, 1.6), -.5)], base=0, steps=(.08, .42, .74, .92), seed=4)
    s.seam(near, (46, 46), (39, 60), (35, 74))
    s.patch(area((22, 60, 1), (28, 58, 1), (29, 64, 1), (23, 66, 1)), near, 'weed', 0, ('thatch', 3))
    c.outline()
    s.glowing((5, 8, 12, 17), 5)
    for x, y in ((37, 58), (30, 62), (44, 63)):                # the holes a night shows
        c.glow[y, x] = C('flame', 1)
    s.front(lambda n: n.map(51, 14, HALBERD, {'a': C('silver', 4), 'b': C('silver', 2), 'c': C('silver', 1)}))
    for x, y in ((13, 69), (23, 72), (36, 73)):                # no peg goes into a paved yard
        s.front(lambda n: n.map(x, y - 1, COBBLE, key(stone='.cba')))
    s.flaps, s.wide = [[43, 48, 15, 23]], 48
    return s


CUIRASS = """
..ab...ab....
.aabkkkabbc..
aabbbkbbbbcc.
abbbabbbbbkcc
abbabbbbbkbcc
.abbabbbkkcc.
.abbbabkkbcc.
.abbbbkkbbcc.
..abbkbbbcc..
..kkkkkkkkk..
..aabbbbbcc..
..kkkkkkkkk..
.aabbbbbbbcc.
..bb.bbb.cc..""".split()
AXE = """
.........tu.
........tu..
........tu..
.......tu...
......ctu...
.aab.cctu...
aaabbbccu...
.aabbbccc...
..aabbbcc...
...aabbbc...""".split()


TAIL = """
.ii.
hH..
hHH.
hHHj
hHHj
hHHj
hHHj
.HHj
hHj.
.HHj
.H.j
hj..
.j..""".split()


def bound(s, x0, x1, y, lean=0, ramp='blackiron', n=2):
    """Turns of something round a pole or a tusk, bolted if it is iron."""
    for i in range(n):
        for x in range(x0, x1 + 1):
            u = (x - x0) / max(1, x1 - x0)
            s.c.dot(x, y + i + round((x - x0) * lean), C(ramp, 4 - (u > .3) - (u > .65) - i))


def orc():
    """Hides laced on the tusks of something taller than a man; iron, and what is left of one knight."""
    s = Tent()
    c = s.c
    lpelt = area((44, 25, 1), (44.8, 42), (40, 55), (37.3, 75, 1), (27.3, 75, 1), (26.9, 56), (31.3, 40), (37.6, 30))
    rpelt = area((44, 25, 1), (43.2, 42), (48.5, 55), (51.2, 74.6, 1), (60.7, 74.6, 1), (61.2, 56), (56.7, 40), (50.4, 30))
    s.sheet(rpelt, 'hide', (.30, .16), [Fold([(46.4, 28), (52.7, 50), (54.4, 74)], (1.6, 3, 4), .65), Fold([(48.8, 32), (57.6, 52), (58.3, 72)], (1.6, 2.6, 3), .5), Fold([(45.6, 32), (48.8, 52), (52, 72)], (1, 1.6, 2), .5)], base=0, seed=6)
    hair = fur(1.5, 7, .55, 4)(None, XX - .25 * (YY - 40), YY)
    s.sheet(ragged(lpelt, 3, 4), 'cocoa', (-.2, .1), [Fold([(43.2, 28), (37.6, 48), (33.6, 74)], (2, 4, 5), .3)], base=0, grain=hair, seed=5)
    s.mouth(area((44, 45, 1), (50, 55), (53.6, 74.6, 1), (34.6, 74.6, 1), (38, 55)), (44, 71), (4, 8, 13, 19, 27))
    s.fire()
    s.seam(rpelt, (47.2, 30), (54.4, 44), (56.7, 60), (56, 74))
    for x, y in ((48.8, 33), (52, 38), (54.4, 43), (56, 49), (56.7, 55), (56.7, 61), (56, 67)):   # sewn with gut
        s.dots(((x - 1, y + 1), (x, y), (x + 1, y - 1)), C('ivory', 1), C('ivory', 3), C('ivory', 2))
    s.solid(stroke([(58.1, 75), (62.7, 61), (61.7, 47), (54.4, 34), (44, 26), (36, 18)], 3, 2.7, 2.4, 1.9, 1.4, .5), 'ivory', 2, 1)
    s.solid(stroke([(29.9, 75), (25.3, 61), (26.3, 47), (33.6, 34), (44, 26), (52, 16)], 3, 2.7, 2.4, 1.9, 1.4, .5), 'ivory', 2)
    for pts in (((24.1, 56), (24.8, 62), (26.4, 67)), ((26.4, 48), (28, 43), (30.4, 39)), ((61.6, 66), (63.2, 60), (62.3, 54)), ((59.2, 41), (56.7, 37), (53.6, 34))):   # old ivory splits along its length
        s.dots(thread(*pts), C('ivory', 1), C('ivory', 1), C('ivory', 0), None)
    c.shade((c.c // 8 == RAMP['ivory']) & (YY > 70), -1)
    bound(s, 40, 48, 23, 0, 'thatch', 6)
    bound(s, 22, 29, 50, 0, 'blackiron', 3); bound(s, 58, 64, 51, 0, 'blackiron', 3)
    c.outline()
    s.front(lambda n: n.map(26, 47, CUIRASS, {'a': C('stone', 4), 'b': C('stone', 3), 'c': C('stone', 1), 'k': C('stone', 0)}))
    def block(n):
        ball(n, 66, 70, 5.6, 2.6, T, (5, 4, 4, 3))
        n.rect(61, 70, 71, 74, C(T, 2)); n.rect(61, 70, 63, 74, C(T, 3)); n.rect(69, 70, 71, 74, C(T, 1)); n.dot(65, 72, C(T, 1)); n.dot(65, 73, C(T, 1)); n.dot(67, 71, C(T, 1))
        ball(n, 66, 69, 5.6, 2.2, T, (5, 4, 4, 3))
        n.map(60, 60, AXE, {'a': C('silver', 3), 'b': C('blackiron', 3), 'c': C('blackiron', 1), 't': C(T, 3), 'u': C(T, 1)})
    s.front(block)
    s.front(lambda n: n.map(52, 17, TAIL, {'h': C('jet', 3), 'H': C('jet', 2), 'j': C('jet', 1), 'i': C('blackiron', 4), 'I': C('blackiron', 3)}))   # a horse's
    s.smoke, s.wide, s.flaps = (45, 21), 44, [[51, 19, 6, 11]]
    return s


SAGE = ["...t...", "...t...", "..ttt..", "..rsr..", "..tbt..", ".abcbb.", ".bababc", "ababcbc", ".bcbabc", ".a.b.c."]
LAVENDER = ["..t..", "..t..", ".rsr.", ".t.t.", ".ttu.", "t.t.u", "avbva", "vavbv", ".v.b."]
TANSY = ["...t...", "..rsr..", "..tbt..", ".t.b.t.", ".avbva.", "avbvavb", ".b.v.b."]
DOCK = ["..t..", "..t..", ".rsr.", ".tbt.", ".vbv.", "vavbv", "bvavb", ".bvb.", ".v.b."]


def iva():
    """The healer's: a bell of white linen gone grey at the hem, this summer's herbs drying under its edge."""
    s = Tent()
    c = s.c
    s.solid(stroke([(44, 28), (44, 18)], 1.1), T, 3)
    wall = area((22, 54, 1), (23, 64), (23.6, 73.2, 1), (34, 74.8), (44, 75), (54, 74.8), (64.4, 73.2, 1), (65, 64), (66, 54, 1), (44, 60))
    s.sheet(wall, 'plaster', round_(wall, 44, .8, -.1), [Fold([(26, 56), (27, 74)], (2, 3), .6), Fold([(33, 58), (31, 75)], (2, 3), .6), Fold([(56, 58), (58, 75)], (2, 3), .6), Fold([(62, 56), (62, 74)], (1.6, 2.4), .6)], lit='pale', seed=3)
    bell = area((44, 23, 1), (49, 36), (57, 47), (69, 54, 1), (65, 56.4), (59, 59, 1), (52, 59.6), (44, 61.4, 1), (36, 59.6), (29, 59, 1), (23, 56.4), (19, 54, 1), (31, 47), (39, 36))
    at = [(20, 54), (29, 58.6), (36, 60), (52, 60), (59, 58.6), (68, 54)]
    s.sheet(bell, 'plaster', round_(bell, 44, .95, .42), [Fold([(44, 24), ((44 + x) / 2 * .9 + 4.4, 42), (x, y)], (.8, 2.2, 4), .55) for x, y in at], lit='pale', seed=4)
    s.mouth(area((44, 45, 1), (49, 55), (52.6, 74.8, 1), (35.4, 74.8, 1), (39, 55)), (44, 58))
    s.lamp()
    for k in (-1, 1):
        flap = area(*((44 + k * x, y, *z) for x, y, *z in ((0, 43, 1), (5.4, 54), (7.4, 64), (8.4, 74.8, 1), (16, 75, 1), (12.6, 64), (11, 56), (5, 47))))
        s.sheet(flap, 'plaster', (.25 * k - .1, 0), [Fold([(44 + k * 1, 45), (44 + k * 8, 58), (44 + k * 11, 74)], (.8, 1.6, 3), .7)], lit='pale', seed=5 + k)
    s.wet(c.a, [(20, 66), (34, 68.6), (54, 68.6), (68, 66)], 'ash', 0)
    c.outline()
    s.glowing((12, 20, 28, 37))
    tie = {'t': C('mire', 2), 'u': C('mire', 1), 'r': C('madder', 1), 's': C('madder', 3)}
    for x, y, rows, ramp, t in ((22, 57, SAGE, 'mire', 3), (30, 60, LAVENDER, 'lilac', 1), (53, 60, TANSY, 'amber', 3), (61, 57, DOCK, 'rust', 2)):
        c.map(x, y, rows, {**tie, 'a': C('mire' if rows in (SAGE, DOCK) else ramp, 4 if rows is SAGE else t + 1), 'b': C('mire', 2), 'c': C('mire', 1), 'v': C(ramp, t)})
    def scarf(n):
        for i, (x, y) in enumerate(((45, 18), (46, 18), (47, 19), (48, 19), (49, 19), (50, 18), (51, 18), (52, 19), (53, 20))):
            for j in range(3):
                n.dot(x, y + j, C('madder' if i // 2 % 2 == 0 else 'plaster', 3 if j < 2 else 2) if i // 2 % 2 == 0 else C('plaster', 4 if j < 2 else 2))
    s.front(scarf)
    s.rope((19.5, 56), (16, 64), (14, 70)); s.peg(14, 70, True)
    s.rope((68.5, 56), (72, 64), (74, 70)); s.peg(73, 70)
    s.flaps, s.wide = [[45, 17, 10, 7]], 44
    return s
# ---- the wild ones

PAN = """
...t...
...t...
..kbk..
...b...
...b...
..bbc..
.abbbc.
abkkkbc
abkkkcc
abbkccc
.bbccc.
..ccc..""".split()
BONE = """
..t..
..t..
.a.a.
.aab.
..ab.
..ab.
..ab.
..ab.
.aab.
.a.b.""".split()
LADLE = """
.t.
.t.
.b.
.b.
.b.
.b.
.b.
abc
bbc
.c.""".split()


def goblin():
    """Three houses' washing over a crooked bough, and what rattles when somebody comes."""
    s = Tent()
    c = s.c
    s.solid(stroke([(62, 74), (59, 50), (51, 20)], 1.2, 1.1, .8), 'cocoa', 3)
    blanket = area((49, 25, 1), (57, 24, 1), (61, 40), (66, 60), (70, 73.6, 1), (62, 75), (54, 74.6, 1), (50, 50))
    s.sheet(blanket, 'madder', (.34, .1), [Fold([(52, 26), (58, 48), (60, 74)], (1.4, 2.6, 3.4), .75), Fold([(56, 26), (63, 50), (67, 72)], (1.2, 2.2, 3), .6)], base=0, lit='ember', seed=3)
    s.stripes(blanket, np.isin(((XX - 50) * .30 + (YY - 24) * 1.0).astype(int) % 13, (0, 1, 5)), 'pale', 'pale')
    sacking = area((30, 40, 1), (37, 30), (46, 24.6), (52, 24, 1), (47, 44), (41, 60), (38, 74.8, 1), (30, 75.4), (21, 74.4, 1), (23, 62), (25, 50))
    s.sheet(sacking, 'soil', (-.42, .22), [Fold([(48, 26), (36, 48), (31, 75)], (1.4, 3, 4), .7), Fold([(38, 32), (29, 52), (25, 74)], (1.4, 2.6, 3.4), -.6), Fold([(49, 27), (42, 48), (37, 72)], (1, 2, 2.6), .6)], lit='tan', seed=4)
    s.mouth(area((48.6, 42, 1), (52, 55), (56, 74.8, 1), (39, 74.8, 1), (43, 58)), (49, 57), (3, 6, 10, 14.5, 20))
    s.lamp()
    apron = area((41, 27, 1), (50, 24, 1), (57, 23.6, 1), (59, 38), (58.6, 45, 1), (52, 47.4), (45, 45.4), (39, 47, 1), (39.4, 36))
    s.sheet(apron, 'canvas', (-.12, .1), [Fold([(48, 25), (47, 36), (45, 47)], (1.2, 2.4, 3.4), .6), Fold([(54, 25), (54, 36), (54, 48)], (1.2, 2, 3), .6)], base=0, lit='pale', seed=5)
    s.patch(area((42, 33, 1), (50.4, 32, 1), (51.4, 40, 1), (43, 41.4, 1)), apron, 'slate', 0, ('canvas', 1))
    s.wet(c.a, [(18, 66), (40, 69), (70, 66)])
    s.solid(stroke([(37, 30), (32, 23), (33, 15)], 1.3, .9, .4), 'cocoa', 2)
    s.solid(stroke([(58, 22), (63, 16), (62, 11)], 1, .7, .4), 'cocoa', 2)
    s.solid(stroke([(25, 75), (23.6, 61), (28, 43), (38, 29), (51, 22), (63, 22), (72, 28)], 2.4, 2.2, 2, 1.8, 1.5, 1.1, .6), 'cocoa', 3)
    c.outline()
    s.glowing((7, 12, 17, 23), 4)
    for x, y, rows in ((59, 24, BONE), (64, 24, LADLE), (68, 28, PAN)):
        s.front(lambda n: n.map(x, y, rows, {'t': C('thatch', 2), 'a': C('ivory', 3), 'b': C('stone' if rows is not BONE else 'ivory', 2 if rows is not BONE else 1), 'c': C('stone', 1), 'k': C('blackiron', 1)} | ({'a': C('stone', 4)} if rows is not BONE else {})))
    s.flaps, s.wide = [[58, 25, 16, 16], [40, 38, 18, 9]], 46
    return s


PICK = """
..aaaaa...
.aa...aa..
aa..t..aa.
a...t...a.
....t.....
....t.....
....t.....
....t.....""".split()


def goblin_mine():
    """Planks, tin and sacking over a hole in the rock; the pick on the board is all the sign they can read."""
    s = Tent()
    c = s.c
    rock = area((14, 75, 1), (15, 69), (20, 62), (25, 56, 1), (63, 57, 1), (69, 63), (73, 69), (74, 75, 1))
    c.fill(rock, 'cinder', np.select([XX + YY * .4 < 46, XX + YY * .4 > 92, YY > 70], [3, 1, 1], 2))
    for pts, t in ((((15, 67), (21, 62), (26, 64), (24, 71), (16, 73)), 3), (((19, 62), (25, 57), (30, 60), (26, 64)), 4), (((62, 63), (69, 63), (73, 69), (66, 70)), 2), (((60, 59), (65, 57), (70, 63), (62, 63)), 3)):
        c.fill(poly(H, W, pts) & rock, 'cinder', t)
    s.mouth(area((32, 42, 1), (56, 42, 1), (57, 75, 1), (31, 75, 1)), (43, 74), (5, 10, 16, 22, 29))
    for x in (38, 47):                                          # the ladder goes on down
        c.rect(x, 58, x + 1, 74, C(T, 1)); c.rect(x, 58, x, 74, C(T, 2))
    for y in (61, 66, 71):
        c.rect(40, y, 46, y, C(T, 2)); c.rect(40, y + 1, 46, y + 1, C(T, 0))
    curtain = area((49, 42, 1), (59, 42, 1), (59, 60), (58, 71, 1), (55, 69), (53, 72, 1), (51.6, 58))
    s.sheet(curtain, 'soil', (.1, 0), [Fold([(52, 42), (53, 56), (54, 71)], (1, 1.6, 2), .8), Fold([(56, 42), (57, 56), (57, 71)], (1, 1.4, 1.8), .7)], base=1, lit='tan', seed=6)
    for x0, x1, lean in ((27, 28, 0), (57, 58.6, 0)):           # pit props, and the beam they carry
        s.solid(area((x0, 40, 1), (x0 + 4.6, 40, 1), (x1 + 4.6, 75, 1), (x1 - .6, 75, 1)), 'drift', 3)
    s.solid(area((21, 37, 1), (68, 40.6, 1), (68, 45.6, 1), (21, 42, 1)), 'drift', 3)
    for x, y in ((29, 40), (60, 43)):
        c.dot(x, y, C('blackiron', 1)); c.dot(x + 1, y, C('blackiron', 3))
    top = [(17, 39), (23, 39.6), (29, 39.2), (36, 40.6), (43, 40.4), (50, 41.6), (57, 41.4), (64, 43), (72, 42.4)]
    for i, ((x0, y0), (x1, y1)) in enumerate(zip(top, top[1:])):   # a roof of whatever boards there were
        up = 20 + (0, 2, -1, 1, -2, 2, 0, 3)[i] - i * .2
        a, b = 24 + (x0 - 17) * .72, 24 + (x1 - 17) * .72
        board = area((a, up, 1), (b, up + .4, 1), (x1, y1, 1), (x0, y0, 1))
        s.solid(board, ('drift', 'timber', 'drift', 'drift', 'cocoa', 'drift', 'timber', 'drift')[i], (3, 2, 4, 3, 3, 2, 2, 3)[i], 1)
    tin = area((47, 24, 1), (59, 24.4, 1), (62, 34.6, 1), (48, 35.6, 1))
    s.solid(tin, 'tar', 3)
    c.shade(tin & ((XX - (YY - 25) * .1).astype(int) % 4 == 0), -1)
    c.fill(tin & (noise(H, W, 5, 8, 3) > .72), 'rust', 2)
    for x, y in ((48, 25), (57, 26), (50, 34), (59, 33)):
        c.dot(x, y, C('blackiron', 0))
    sack = area((58, 21, 1), (63, 22, 1), (69, 36), (71, 45, 1), (67, 44), (64.6, 48, 1), (61.6, 44), (61, 34))
    s.sheet(ragged(sack, 5, 2), 'soil', (.12, .35), [Fold([(60, 22), (64, 34), (66, 48)], (1.2, 2, 2.6), .7)], seed=7)
    c.outline()
    s.glowing((6, 11, 16, 22), 3)
    s.front(lambda n: lantern(n, 20, 43, lit=False))            # nobody has filled it since
    def sign(n):
        n.c = np.where(poly(H, W, ((30, 28), (45, 30), (44, 41), (29, 39))), C(T, 2), n.c)
        n.c = np.where(poly(H, W, ((30, 28), (45, 30), (45, 30.6), (30, 28.6))), C(T, 4), n.c)
        n.map(32, 31, PICK, {'a': C('ash', 5), 't': C('ash', 4)})
        n.dot(31, 30, C('blackiron', 4)); n.dot(43, 32, C('blackiron', 4))
    s.front(sign)
    for x, y, r in ((14, 72, 'cinder'), (21, 73, 'rust')):
        s.front(lambda n: n.map(x, y - 1, COBBLE, {'a': C(r, 4), 'b': C(r, 3), 'c': C(r, 1)}))
    s.flaps, s.wide = [[61, 38, 11, 11]], 50
    return s


CANDLE = {'w': (C('plaster', 4), C('amber', 5)), 'W': (C('plaster', 3), C('amber', 3)), 'x': (C('plaster', 1), C('amber', 2)), 'k': C('ink', 0), 'f': (C('flame', 2), C('flame', 3)), 'F': (C('flame', 3), C('flame', 4))}
STUBS = ["....f......", "....F...f..", ".f..w...F..", ".F..wx..wx.", ".wx.wx..wx.", ".wx.wx..Wx.", "wWx.WwxwWwx"]
SMALL_SKULL = ["..www..", ".wwwwx.", "wwwwwxx", "wkkwkkx", "wkkwkkx", ".wxkwx.", "..wxwx."]


def grave():
    """A shroud over the railings of somebody's grave; they light a candle, as they were taught."""
    s = Tent()
    c = s.c
    def railing(x0, x1, tops, lean):
        for i, top in enumerate(tops):
            x = x0 + (x1 - x0) * i / (len(tops) - 1)
            bar = area((x - .9 + lean, top + 5, 1), (x + .9 + lean, top + 5, 1), (x + 1, 75, 1), (x - 1, 75, 1))
            s.solid(bar, 'blackiron', 2, 1)
            head = area((x + lean, top - 1, 1), (x + lean + 2.2, top + 4, 1), (x + lean, top + 6.4, 1), (x + lean - 2.2, top + 4, 1))
            s.solid(head, 'blackiron', 3, 1)
    railing(24.6, 35.4, (31, 26, 22), 2.4)
    railing(52.8, 63.6, (20, 24, 30), -2.4)
    for y0, y1 in ((66, 66),):
        for x in range(24, 65):
            if not 36 < x < 52:
                c.dot(x, y0, C('blackiron', 3)); c.dot(x, y0 + 1, C('blackiron', 1))
    back = area((36, 20, 1), (40, 25.6), (44, 27.6), (48, 25), (52, 18, 1), (56, 50), (55, 75, 1), (33, 75, 1), (32, 50))
    s.sheet(back, 'linen', (-.05, .3), [Fold([(37, 21), (44, 29), (51, 20)], (1.6, 2.4, 1.6), -.6), Fold([(37, 23), (44, 33), (51, 23)], (1.6, 2.4, 1.6), .5), Fold([(38, 27), (44, 38), (50, 27)], (1.6, 2, 1.6), .5)], lit='pale', seed=2)
    s.mouth(area((44, 42, 1), (49.6, 52), (52, 75, 1), (36, 75, 1), (38.4, 52)), (44, 61))
    s.c.map(40, 60, [".f.", ".F.", "wwx", "wWx", "WWx", "xxx"], CANDLE)
    left = area((24.1, 35, 1), (26.9, 28), (29.7, 30), (32, 23), (34.4, 26), (37.9, 19.6, 1), (39.5, 30), (41.6, 40, 1), (40.8, 47), (38.4, 58), (36.8, 71, 1), (34.4, 67), (32, 73.6, 1), (29.7, 69), (26.4, 72, 1), (23.3, 66), (21.3, 69, 1), (22.4, 52))
    s.sheet(ragged(left, 4, 3, (2, 3)), 'linen', (-.40, .16), [Fold([(37.6, 22), (32.8, 46), (28, 71)], (1.4, 3, 4), .8), Fold([(38.4, 24), (37.6, 46), (35.3, 68)], (1.2, 2.4, 3), .7), Fold([(32, 26), (27.3, 46), (23.3, 67)], (1.2, 2.4, 3), .7)], lit='pale', seed=4)
    right = area((64, 34, 1), (61.2, 27), (58.3, 28.6), (56, 21.6), (53.6, 24), (50.4, 17.6, 1), (49.1, 30), (46.8, 40, 1), (47.7, 47), (49.6, 58), (51.2, 72, 1), (53.6, 68), (56, 74, 1), (59.2, 69), (61.6, 72, 1), (64, 65), (66.3, 69, 1), (65.6, 52))
    s.sheet(ragged(right, 6, 3, (2, 3)), 'linen', (.34, .16), [Fold([(50.4, 20), (54.4, 46), (58.3, 72)], (1.4, 3, 4), .8), Fold([(49.6, 24), (51.2, 46), (52.7, 68)], (1.2, 2.4, 3), .7), Fold([(56.7, 24), (61.6, 46), (64, 67)], (1.2, 2.4, 3), .7)], lit='pale', seed=5)
    c.outline()
    s.glowing((8, 13, 18, 24), 4)
    for x, y in ((27, 27), (32, 22), (38, 18), (50, 16), (55, 20), (61, 26)):   # the points have come through the cloth
        s.front(lambda n: n.map(x - 1, y - 3, [".a.", ".ab", "abb", "abb"], {'a': C('blackiron', 4), 'b': C('blackiron', 2)}))
    def slab(n):
        n.rect(20, 70, 34, 74, C('stone', 2)); n.rect(20, 70, 34, 70, C('stone', 4)); n.rect(20, 71, 33, 71, C('stone', 3)); n.rect(32, 72, 34, 74, C('stone', 1)); n.dot(26, 73, C('stone', 1)); n.dot(27, 72, C('stone', 1))
        n.map(22, 63, STUBS, CANDLE)
    s.front(slab)
    s.front(lambda n: n.map(56, 67, SMALL_SKULL, {'w': C('ivory', 3), 'x': C('ivory', 1), 'k': C('ink', 0)}))
    s.flaps, s.wide = [[19, 56, 14, 7]], 46
    return s


ANCHOR = """
......ab.....
.....a..b....
.....a..b....
......ab.....
..rrrrabrrrr.
..sssscbssss.
......ab.....
......ab.....
......ab.....
......ab.....
.a....ab....b
aab...ab...bc
.abb..ab..bbc
..abb.ab.bbc.
...abbabbbc..
....abbbbc...
......bc.....""".split()

KEG = """
..hhhh..
.habcbH.
haabcbbH
haabcbcH
habkcbcH
habbcbcH
.HbbcbH.
..HHHH..""".split()


def pirate():
    """A sail that will not see another gale, on the two oars of the boat it was cut from."""
    s = Tent()
    c = s.c
    for (x0, y0), (x1, y1), t in (((63, 75), (37, 20), 2), ((27, 75), (54, 18), 3)):
        dx, dy = x1 - x0, y1 - y0
        s.solid(stroke([(x0, y0), (x1, y1)], 1.2), T, t)
        n = np.hypot(dx, dy); ux, uy = dx / n, dy / n
        px, py = -uy, ux
        at = lambda k, w: (x1 + ux * k + px * w, y1 + uy * k + py * w)
        s.solid(area((*at(-1, 1), 1), at(5, 3), (*at(13, 2.6), 1), (*at(13, -2.6), 1), at(5, -3), (*at(-1, -1), 1)), 'pale' if t == 3 else T, t, 1)
    far = area((45, 36, 1), (54, 46), (63, 60), (71, 72, 1), (62, 74.6), (54, 74.8, 1), (49, 54))
    s.sheet(far, 'rust', (.36, .12), [Fold([(46, 38), (56, 56), (62, 74)], (1.2, 2.6, 3.4), .7), Fold([(47, 38), (62, 60), (68, 72)], (1.2, 2.2, 2.8), .6)], base=0, steps=(.02, .34, .70, .95), lit='ember', seed=3)
    s.mouth(area((45, 40, 1), (50, 54), (54.6, 75, 1), (36, 75, 1), (40.6, 54)), (46, 57))
    s.lamp()
    near = area((45, 34, 1), (47.4, 42), (43, 54), (39.4, 64), (38, 74.8, 1), (30, 75), (24, 73, 1), (19, 73.6), (13.6, 69, 1), (20, 58), (28, 46), (36, 38))
    s.sheet(near, 'rust', (-.34, .24), [Fold([(45, 36), (38, 54), (34, 75)], (1.4, 3, 4), .75), Fold([(43, 37), (30, 54), (23, 73)], (1.4, 3, 4), -.7), Fold([(44, 36), (33, 52), (28, 74)], (1.2, 2.4, 3), .6), Fold([(40, 38), (25, 56), (17, 69)], (1.2, 2.6, 3), .6)], base=0, steps=(.02, .34, .70, .95), lit='ember', seed=4)
    s.seam(near, (43, 37), (34, 52), (27, 73)); s.seam(near, (38, 40), (27, 53), (19, 70))
    for x, y in ((40, 45), (35, 47), (30, 50.4), (25, 54.6)):   # reef points
        s.dots(((x, y), (x, y + 1), (x - 1, y + 2), (x - 1, y + 3)), C('ivory', 2), C('ivory', 2), C('ivory', 1), None)
    s.patch(area((29, 58, 1), (36, 56, 1), (35, 63.6, 1), (28, 65, 1)), near, 'canvas', -1, ('ivory', 3))
    s.wet(c.a, [(14, 64), (38, 68), (54, 68), (70, 65)])
    bound(s, 42, 48, 32, 0, 'thatch', 5)
    c.outline()
    s.glowing((8, 13, 19, 26), 5)
    for x, y in ((16, 67), (25, 67), (20, 60)):  # what they run by night (a chest here was tried for, and never opened)
        s.front(lambda n: n.map(x, y, KEG, {'h': C('blackiron', 4), 'H': C('blackiron', 2), 'a': C('timber', 4), 'b': C('timber', 3), 'c': C('timber', 2), 'k': INK}))
    s.front(lambda n: n.map(62, 57, ANCHOR, {'a': C('blackiron', 4), 'b': C('blackiron', 2), 'c': C('blackiron', 1), 'r': C('drift', 4), 's': C('drift', 2)}))
    s.rope((47, 35), (60, 46), (68, 57)); s.rope((70, 59), (72, 66), (68, 72), (73, 74.6), (62, 75))
    s.front(lambda n: solid(n, area((48, 33, 1), (53, 31.6), (58, 33.6), (63, 32.8, 1), (60, 36, 1), (62.4, 39, 1), (56, 38.6), (51, 38), (48, 37.4, 1)), 'rust', 3))   # what the last gale left loose
    s.flaps, s.wide = [[50, 30, 14, 10]], 52
    return s
CAPS = ["..aa..", ".abbc.", ".wdwd.", "..wd..", "..wd.."]


def troll():
    """A hollow under an old stump, turfed over; the stone is the door, and nobody else can roll it."""
    s = Tent()
    c = s.c
    hill = area((13, 75, 1), (16, 68), (22, 59), (25, 47), (30, 37), (37, 31), (46, 30), (54, 33), (60, 40), (63.6, 50), (66, 60), (72, 69), (74, 75, 1))
    for x in (18, 23, 26, 31, 57, 61, 66, 70):                 # the turf has not been cut
        y = int(np.argmax(hill[:, x]))
        hill |= stroke([(x + .5, y + 2), (x + (1.6 if x > 44 else -.6), y - 2.4)], .9, .5)
    s.sheet(hill, 'moss', round_(hill, 44, .95, .3), [Fold([(26, 48), (23, 60), (18, 74)], (3, 4, 4), .5), Fold([(33, 36), (28, 50), (26, 72)], (3, 4, 4), .45), Fold([(57, 37), (63, 52), (68, 72)], (3, 4, 4), .45)],
            base=0, steps=(.0, .30, .66, .97), wear=(.2, 4, 3), seed=5)
    face = area((44, 37, 1), (54, 46), (60, 60), (62, 75, 1), (27, 75, 1), (29, 60), (34, 46))   # the earth it was dug in
    s.sheet(face, 'soil', (0, -.2), [], base=0, wear=(.2, 4, 7), seed=3, line=1)
    s.mouth(area((44, 44, 1), (52, 53), (55.6, 75, 1), (32.4, 75, 1), (36, 53)), (42, 71), (4, 8, 13, 19, 27))
    s.fire()
    for x, y, n in ((38, 51, 5), (41, 47, 7), (47, 47, 9), (50, 51, 6)):   # moss hangs where the damp comes through
        s.dots([(x, y + i) for i in range(n)], C('moss', 3), C('moss', 2))
    for pts, r in (([(39, 27), (35, 35), (32, 47), (31, 60), (27, 69), (20.6, 74.6)], (3.4, 2.8, 2.4, 2.1, 1.6, .8)), ([(37, 28), (30, 35), (25.4, 46), (23.4, 58), (17.6, 68)], (2.6, 2.2, 1.7, 1.3, .6)),
                   ([(50, 27), (57, 34), (62, 46), (64, 58), (70, 69)], (2.6, 2.2, 1.7, 1.3, .6)), ([(49, 27), (54, 36), (57, 48), (58, 62), (62, 74)], (3.4, 2.8, 2.4, 2, 1)),
                   ([(43, 29), (41, 37), (43, 44), (41, 51)], (2.4, 1.6, 1.1, .5))):
        s.solid(stroke(pts, *r), 'cocoa', 3)
    stump = area((37, 32), (38, 25), (37.4, 19, 1), (40, 20.4, 1), (41, 15.6, 1), (44, 19, 1), (47, 17, 1), (48.6, 20.6, 1), (51, 19.6, 1), (50.4, 26), (52, 32), (44, 35))
    s.solid(stump, 'cocoa', 3)
    for pts in (((41, 21), (40.4, 27), (39, 32)), ((45, 21), (45, 28), (44, 34)), ((48, 22), (48.4, 27), (50, 32))):
        s.dots(thread(*pts), C('cocoa', 1), C('cocoa', 1), None, C('cocoa', 1))
    drape(c, 'moss', 22, 36, 3, 4, (4, 4, 3, 2)); drape(c, 'moss', 52, 67, 3, 7, (4, 3, 2, 1)); drape(c, 'moss', 37, 42, 3, 2, (4, 3, 3, 2))
    c.outline()
    def door(n):
        m = area((49.6, 75.4, 1), (48, 68), (50.4, 60, 1), (56.6, 55.6, 1), (64, 57.4, 1), (68.6, 63, 1), (69.4, 70), (67.4, 75.4, 1))
        n.fill(m, 'boulder', 3)
        for pts, t in ((((49, 60), (56, 55), (64, 57), (59, 62), (53, 64)), 4), (((59, 62), (64, 56), (70, 63), (70, 71), (64, 70)), 2), (((48, 71), (55, 70), (64, 70), (70, 70), (68, 77), (48, 77)), 1), (((47, 67), (53, 64), (55, 70), (48, 72)), 3)):
            n.fill(poly(H, W, pts) & m, 'boulder', t)
        for a, b in (((53, 64), (59, 62)), ((50, 60), (53, 64))):
            n.line(*a, *b, C('boulder', 5))
        n.line(59, 63, 62, 69, C('boulder', 1)); n.dot(61, 66, C('boulder', 0))
        drape(n, 'moss', 52, 65, 2, 5, (4, 3, 2, 1))
    s.front(door)
    s.front(lambda n: n.map(52, 27, CAPS, {'a': C('copper', 4), 'b': C('copper', 3), 'c': C('copper', 2), 'w': C('ivory', 3), 'd': C('ivory', 1)}))
    s.smoke, s.wide, s.flaps = (45, 17), 50, [[37, 46, 15, 11]]
    return s


def yeti():
    """Blocks of last year's snow and a hide frozen stiff over them, between two ribs of something."""
    s = Tent()
    c = s.c
    dome = area((14.4, 75, 1), (15, 62), (19.6, 47.6), (29, 36), (41, 31), (53, 36), (62.4, 47.6), (66.4, 61), (67, 75, 1))   # wide to the west: the way in is not in its middle
    s.sheet(dome, 'snow', round_(dome, 41, 1.15, .3), base=0, steps=(-.1, .25, .55, .80, .97), wear=(.05, 4, 4), seed=3)
    half = np.maximum(1, np.where(dome, np.abs(XX + .5 - 41), 0).max(axis=1))[:, None]
    u = np.clip((XX + .5 - 41) / half, -1, 1)
    course = sum((YY + 3 * u * u < t).astype(int) for t in (61.6, 57, 48.6, 41, 35))
    block = course * 10 + np.floor((np.arcsin(u) / np.pi + .5) * np.array([6, 6, 5, 5, 4, 3])[course] + np.array([0, .5, .1, .6, .3, 0])[course]).astype(int)
    old = np.isin(block, (1, 13, 21, 35, 4, 42, 24))
    c.fill(dome & old, 'rime', c.c % 8 + 1)
    s.shade(dome & ((block != move(block, -1, 0, 0)) | (block != move(block, 0, -1, 0))), -2)
    s.shade(dome & np.isin(block, (12, 3, 34, 20)), -1)
    s.mouth(area((44, 46, 1), (51.6, 54), (54, 75, 1), (34, 75, 1), (36.4, 54)), (44, 64), (3, 6, 10, 15, 21))
    s.lamp()
    curtain = area((34.6, 47, 1), (41.6, 46, 1), (41, 58), (39.4, 66), (38, 71, 1), (36, 67), (34.4, 70, 1))
    s.sheet(ragged(curtain, 9, 2, (2, 3)), 'pelt', (-.1, 0), [Fold([(39, 47), (38, 58), (36.6, 70)], (1, 1.6, 2), .7)], base=0, seed=8)
    s.solid(stroke([(55.6, 75), (58, 62), (54.6, 50), (46, 42), (40, 41)], 2.5, 2.3, 2, 1.5, .6), 'ivory', 2, 1)
    s.solid(stroke([(32.4, 75), (30, 62), (33.4, 50), (42, 42), (49, 40)], 2.5, 2.3, 2, 1.5, .6), 'ivory', 3)
    hide = area((20, 52, 1), (23.6, 40), (31.4, 30), (41, 25.4), (50.6, 29), (58.4, 39), (62.8, 49.6, 1), (58.4, 48), (55.8, 53.6, 1), (51.4, 47), (46.2, 44.6), (41, 47, 1), (35.8, 45), (31.4, 49), (28, 56, 1), (25.3, 49))
    s.sheet(ragged(hide, 7, 3), 'pelt', round_(hide, 41, .9, .35), [Fold([(39.3, 27), (28.8, 38), (24.5, 52)], (2, 3, 3), .5), Fold([(42.7, 27), (53.2, 38), (58.4, 50)], (2, 3, 3), .5), Fold([(41, 27), (41, 36), (41, 46)], (2, 3, 3), .5)],
            base=0, grain=fur(1.6, 7, .5, 5)(None, XX - .3 * (XX - 41), YY), seed=6)
    for x, y, n in ((28, 55, 6), (31, 49, 4), (36, 45, 5), (41, 46, 7), (46, 44, 4), (51, 47, 5), (56, 53, 6)):   # what the warmth inside has cost it
        s.dots(((x, y + i) for i in range(n)), *(C('ice', 5 if i < n - 2 else 4) for i in range(n)))
        s.dots(((x + 1, y + i) for i in range(n - 3)), C('ice', 3))
    s.lying(area((27.1, 36), (33.2, 27.6), (41, 23.4), (49.7, 26.6), (54.9, 34, 1), (50.6, 31.6), (46.2, 32.4), (41.9, 29.4), (36.7, 32.6), (32.3, 32)))
    s.lying(area((13, 75.4, 1), (14.6, 70), (19, 69), (25, 72), (31, 75.4, 1))); s.lying(area((58, 75.4, 1), (63, 71.6), (69, 69), (73.4, 71), (75, 75.4, 1)))
    c.outline()
    s.smoke, s.wide, s.flaps = (46, 55), 48, [[35, 49, 7, 22]]
    return s


JUG = ["..aa..", "..bb.d", ".abbcd", "abbbcd", "abbbc.", "abbbc.", ".bbc.."]
QUOITS = ["...t...", "...t...", "...t...", ".rrrrr.", "r..t..s", ".rrrrs.", "r..t..s", ".rrrss."]
LOAF = ["..aaaa..", ".abbbbc.", "abdbdbbc", "cbbbbbcc"]
CHEESE = ["..aaaaa..", ".abbbbbb.", "abbbbbbbc", "cddddkkkc", "cddddkkkc", ".cccccc.."]
ONIONS = ["..t..", ".tat.", ".abt.", "tbbab", "ababb", ".bbab", "aabb.", "abbt.", ".bc.."]


def counter(n, x0, x1, y, ramp, t=2):
    """A trestle board across a stall, a cloth to the ground before it."""
    skirt = poly(H, W, ((x0 + 1, y + 3), (x1 - 1, y + 3), (x1 - 1, 74), (x0 + 1, 74)))
    x = x0 + 1
    for i, wide in enumerate((5, 3, 6, 4, 4, 6, 3, 5, 4, 6, 3, 5)):    # it hangs in folds, no two as wide
        for j in range(wide):
            n.fill(skirt & (XX == x + j) & (YY > y + 3 + (i % 3) * (j == wide - 1)), ramp, t + 1 - (j > 0) - (j == wide - 1))
        x += wide
    n.fill(skirt & ~n.a, ramp, t)
    n.shade(skirt & (YY < y + 5), -1); n.shade(skirt & (YY > 72), -1); n.shade(skirt & (XX > x1 - 8), -1)
    n.rect(x0, y, x1, y + 2, C(T, 3)); n.rect(x0, y, x1, y, C(T, 5)); n.rect(x0, y + 2, x1, y + 2, C(T, 1)); n.rect(x1 - 5, y, x1, y, C(T, 4))


def fair_red():
    """The fair's ring toss: a round pavilion with a high shoulder, striped cloth that has been through forty towns."""
    s = Tent()
    c = s.c
    s.solid(stroke([(44, 24), (44, 9)], 1.1), T, 3)
    eave = [(18, 45), (24, 47.6), (34, 49.6), (44, 50.2), (54, 49.6), (64, 47.6), (70, 45)]
    wall = area((22, 46, 1), (22.6, 60), (21.6, 73.4, 1), (32, 74.4), (44, 74.6), (56, 74.4), (66.4, 73.4, 1), (65.4, 60), (66, 46, 1))
    folds = [Fold([(x, 48), (x + (x - 44) * .04, 74)], (1.6, 2.4), .6) for x in (25, 30, 58, 63)]
    s.sheet(wall, 'plaster', round_(wall, 44, .9, -.12), folds, lit='pale', seed=3)
    s.stripes(wall, slices(wall, 44, 9) % 2 == 0, 'madder', 'ember', -1)
    s.mouth(area((31, 47, 1), (57, 47, 1), (57.6, 75, 1), (30.4, 75, 1)), (44, 61), (3, 7, 12, 18, 26))
    s.lamp()
    for k in (-1, 1):                                          # its two curtains, tied back
        s.sheet(area(*((44 + k * x, y, *z) for x, y, *z in ((4, 48, 1), (14.6, 48, 1), (15, 60), (15, 74, 1), (11, 74, 1), (13, 62), (9, 54)))), 'madder', (.3 * k - .1, 0), [Fold([(44 + k * 8, 48), (44 + k * 13, 60), (44 + k * 13, 74)], (1, 1.2, 1.6), .7)], base=0, lit='ember', seed=5)
    roof = area((44, 12.6, 1), (45.6, 21), (50, 30), (58, 38), (70, 45, 1), (64, 47.8), (54, 50), (44, 50.6), (34, 50), (24, 47.8), (18, 45, 1), (30, 38), (38, 30), (42.4, 21))
    s.sheet(roof, 'plaster', round_(roof, 44, .95, .42), [Fold([(44, 14), (44 + (x - 44) * .42, 33), (x, 49)], (.8, 2, 3.4), .5) for x in (24, 34, 44, 54, 64)], lit='pale', seed=4)
    s.stripes(roof, slices(roof, 44, 9) % 2 == 0, 'madder', 'ember', -1)
    s.valance(eave, 9, 6.4, ('madder', 'plaster'))
    c.outline()
    s.glowing((12, 20, 28, 38), 4)
    s.pennon(46, 8, 'madder')
    def stall(n):
        counter(n, 24, 64, 63, 'madder')
        n.map(29, 55, QUOITS, {'t': C(T, 3), 'r': C('thatch', 4), 's': C('thatch', 2)})
        n.map(51, 56, JUG, key(copper='.dcba')); n.map(57, 56, JUG, key(slate='.dcba'))
    s.front(stall)
    s.rope((18.6, 46), (15.6, 60), (14, 70)); s.peg(14, 70, True); s.rope((69.6, 46), (72.6, 60), (74, 70)); s.peg(73, 70)
    s.flaps, s.wide = [[46, 7, 14, 8], [18, 50, 52, 6]], 46
    return s


def fair_teal():
    """The fair's table: a long low marquee on two poles, bread and cheese under it, and somebody's onions."""
    s = Tent()
    c = s.c
    for x in (30, 59):
        s.solid(stroke([(x, 34), (x, 17)], 1.1), T, 3)
    eave = [(14, 46), (24, 48.4), (34, 47.4), (44, 48.6), (54, 47.4), (64, 48.4), (74, 46)]
    s.mouth(area((18, 46, 1), (70, 46, 1), (70, 75, 1), (18, 75, 1)), (44, 60), (3, 8, 14, 21, 30))
    s.lamp()
    c.map(28, 48, ONIONS, key(copper='.cba') | {'t': C('thatch', 2)}); c.map(57, 48, ONIONS, key(copper='.cba') | {'t': C('thatch', 2)}, flip=True)
    for k in (-1, 1):
        s.sheet(area(*((44 + k * x, y, *z) for x, y, *z in ((19, 47, 1), (28, 47, 1), (27.4, 60), (28.4, 74.6, 1), (21, 75, 1), (22.4, 60)))), 'plaster', (.3 * k - .05, -.1), [Fold([(44 + k * 23, 47), (44 + k * 24.4, 74)], (1.4, 2), .7), Fold([(44 + k * 27, 47), (44 + k * 27, 74)], (1.2, 1.6), .7)], lit='pale', seed=5)
    roof = area((30, 22, 1), (37, 26.4), (44.5, 27.8), (52, 26.4), (59, 22, 1), (64, 34), (74, 46, 1), (64, 49), (54, 48), (44, 49.2), (34, 48), (24, 49), (14, 46, 1), (24, 34))
    s.sheet(roof, 'plaster', (np.clip((XX - 44) / 40, -.6, .6), .36), [Fold([(30, 23), (24, 36), (15, 46)], (1, 2, 3), .5), Fold([(30, 24), (30, 36), (29, 48)], (1, 2.4, 3), .6), Fold([(59, 24), (59, 36), (60, 48)], (1, 2.4, 3), .6), Fold([(59, 23), (65, 36), (73, 46)], (1, 2, 3), .5),
                                                                          Fold([(31, 24), (44, 31), (58, 24)], (1.6, 3, 1.6), -.5)], lit='pale', seed=4)
    width = 14 + 60 * np.clip((XX - (14 + (30 - 14) * (46 - YY) / 24)) / np.maximum(1, 60 - 31 * (46 - YY) / 24), 0, .999)
    s.stripes(roof, ((width - 14) / 60 * 11).astype(int) % 2 == 0, 'pool', 'khaki', -1)
    s.valance(eave, 11, 6, ('pool', 'plaster'), False, ('khaki', 'pale'))
    c.outline()
    s.glowing((14, 22, 31, 42), 4, 1.25)
    s.pennon(32, 15, 'pool', 11); s.pennon(61, 15, 'pool', 11)
    def stall(n):
        counter(n, 18, 70, 63, 'pool')
        n.map(23, 60, LOAF, key(rust='..cba') | {'d': C('rust', 5)}); n.map(28, 57, LOAF, key(rust='..cba') | {'d': C('rust', 5)})
        n.map(50, 58, CHEESE, key(straw='.cdba') | {'k': C('straw', 1)}); n.map(62, 56, JUG, key(slate='.dcba'))
    s.front(stall)
    s.flaps, s.wide = [[14, 49, 60, 6]], 52
    return s


PIE = [".abab.", "ababbc", ".ddde."]


def wheel(n, x, y, r):
    """A cart's wheel, off its axle."""
    for a in (0, 45, 90, 135):
        dx, dy = np.cos(np.radians(a)) * (r - 1), np.sin(np.radians(a)) * (r - 1)
        n.line(round(x - dx), round(y - dy), round(x + dx), round(y + dy), C(T, 3))
    solid(n, ellipse(H, W, x, y, r, r) & ~ellipse(H, W, x, y, r - 1.9, r - 1.9), T, 3)
    ball(n, x, y, 1.8, 1.8, T)


def mabel():
    """The sutler's: her cart's own cover, let down on its hoops, with the stove still in it."""
    s = Tent()
    c = s.c
    s.solid(area((30, 34, 1), (30.4, 13, 1), (34, 13, 1), (34, 34, 1)), 'blackiron', 3)
    c.rect(29, 10, 35, 11, C('blackiron', 4)); c.rect(29, 12, 35, 12, C('blackiron', 1)); c.rect(30, 20, 34, 20, C('blackiron', 1)); c.rect(30, 27, 34, 28, C('rust', 3))
    cover = area((16, 70, 1), (15.4, 52), (18.6, 38), (26, 29.4), (31, 30.6), (37, 28.4), (43, 30.6), (50, 28.6, 1), (60, 32), (66, 42), (68.6, 56), (68.6, 75, 1), (42, 75, 1), (29, 73.4))
    hoops = [Fold([(52 - d, 30 - d * .06), (45.6 - d, 36 - d * .05), (41.6 - d * .98, 50 - d * .06), (42 - d, 75 - d * .16)], (1.6, 2.2, 2.4, 2.4), .75, (.0, .05)) for d in (0, 12.6, 24)]
    s.sheet(cover, 'canvas', (-.34, .22), hoops + [Fold([(46 - d, 32), (38.4 - d, 40), (35 - d, 54), (35 - d, 73)], (2, 3, 3.4, 3.4), -.55, (.1, .1)) for d in (0, 12)], lit='pale', seed=4)
    s.patch(area((19.6, 52, 1), (26, 51, 1), (26.4, 58, 1), (20, 59, 1)), cover, 'pool', 0, ('canvas', 5))
    s.wet(cover, [(15, 62), (30, 66), (44, 69), (68, 69)])
    lip = area((44, 75, 1), (43.6, 56), (47, 42), (55.6, 34.6), (63.6, 41), (67, 56), (67, 75, 1))
    s.sheet(lip, 'canvas', (.05, 0), [Fold([(55.6, 46), (55.6 + dx, 46 + dy)], (.8, 2), .9, (.5, .0)) for dx, dy in ((-12, 14), (-11, 3), (-7, -7), (0, -12), (7, -7), (11, 3), (11.6, 14))], lit='pale', seed=5)
    s.mouth(area((47.4, 75, 1), (47, 57), (49.6, 46), (55.6, 40.4), (61, 46), (63.4, 57), (63.4, 75, 1)), (55, 53), (3, 6, 10, 15, 21))
    s.lamp()
    c.outline()
    s.glowing((9, 15, 22, 31), 4)
    s.front(lambda n: wheel(n, 21.6, 66.5, 8.4))
    def board(n):
        n.rect(53, 66, 55, 74, C(T, 2)); n.rect(53, 66, 53, 74, C(T, 3))
        drum(n, 68, 65, 74, 4.6, .9, (67, 72), T)
        n.rect(49, 62, 74, 64, C(T, 3)); n.rect(49, 62, 74, 62, C(T, 5)); n.rect(49, 64, 74, 64, C(T, 1))
        for x in (51, 59, 67):
            n.map(x, 59, PIE, {'a': C('rust', 5), 'b': C('rust', 4), 'c': C('rust', 2), 'd': C('blackiron', 4), 'e': C('blackiron', 2)})
    s.front(board)
    s.smoke, s.wide, s.flaps = (32, 9), 50, [[43, 50, 5, 24]]
    return s


KETTLE = ["...kk....", "..k..k...", "..k..k...", "...cc....", ".aabbbc.d", "abbbbbccd", "abbbbbcc.", "abbbbbcc.", ".bbbbcc.."]
TANKARD = [".wWwWw..", "wWWWWWw.", "oGYGgoo.", "oGYGgo.o", "oGYGgo.o", "oGYGgoo.", "oGGggo..", ".oooo..."]  # as the inn's own board has it (signs.py)


def sela(shut=False):
    """The inn's, while there is no inn: its curtains hung over two of its burnt beams, its sign, its kettle on, a bed made.
    She stands at its east side and Hilda two steps behind her: nothing of it passes its own cells there but a rope, nor to the west,
    where the hero wakes."""
    s = Tent()
    c = s.c
    s.mouth(area((44, 29, 1), (57, 52, 1), (58, 75, 1), (30, 75, 1), (31, 52, 1)), (45, 56), (3.5, 8, 13, 20, 29))
    s.lamp()
    bed = area((31, 67, 1), (43.6, 67, 1), (44.2, 74.6, 1), (30.6, 74.6, 1))
    s.sheet(bed, 'plaster', (-.1, .1), [Fold([(38, 67), (39, 74)], (2, 2.4), .5)], base=0, steps=(.05, .4, .7, .97), seed=4)
    s.stripes(bed, np.isin((XX - 32) % 6, (2, 3)), 'madder'); s.warm(bed, -1)
    pillow = area((33, 63.6, 1), (39, 63.2, 1), (39.6, 67.4, 1), (33, 67.8, 1))
    c.fill(pillow, 'plaster', 3); c.shade(pillow & (YY > 65), -1); s.warm(pillow)
    walls = np.zeros((H, W), bool)
    for k in (-1, 1):                                          # two curtains drawn aside, each in its cord
        at = lambda x, y, *corner: (44 + k * x, y, *corner)
        half = area(at(1, 35, 1), at(6, 45), at(13.4, 59.4, 1), at(10.8, 74.8, 1), at(16.4, 74.8, 1), at(16, 53, 1), at(9, 43))
        s.sheet(half, 'woad', (.24 * k, -.05), [Fold([at(4, 40), at(14.2, 59), at(12.4, 74)], (1, 1, 1.6), .8), Fold([at(15, 61), at(14.8, 74)], (.8, 1.5), .7)], base=0, steps=(.06, .42, .76, .96), wear=(.01, 5, 14), lit='pale', seed=7 + k)
        s.dots(thread(at(13, 59.6), at(16.4, 58.6)), C('gilt', 3), C('gilt', 2))
        s.dots(thread(at(13.6, 60.6), at(13.8, 63.4)), C('gilt', 2), C('gilt', 1))
        walls |= half
    if shut:                                                   # somebody sleeps in it: both let fall over the way in, one lapped on the other
        for k in (1, -1):
            at = lambda x, y, *corner: (44 + k * x, y, *corner)
            half = area(at(-1.4, 30, 1), at(5, 42), at(12, 56), at(13.6, 74.8, 1), at(-2, 74.8, 1))
            s.sheet(half, 'woad', (.16 * k, 0), [Fold([at(2, 42), at(2.6, 74)], (1, 1.5), .7), Fold([at(6, 50), at(8.4, 74)], (1, 1.7), .7)], base=0, steps=(.06, .42, .76, .96), wear=(.01, 5, 14), lit='pale', seed=11 + k)
            walls |= half
    s.wet(walls, [(27, 71.4), (36, 72.4), (52, 72), (61, 71)])
    s.solid(area((43, 11, 1), (44, 12.6, 1), (45, 10.2, 1), (45, 21, 1), (43, 21, 1)), 'char', 2, 1)
    roof = np.zeros((H, W), bool)
    for k in (-1, 1):                                          # and two over the ridge, pulled out to the ropes
        at = lambda x, y, *corner: (44 + k * x, y, *corner)
        side = area(at(0, 17.6, 1), at(4.6, 27.6), at(10, 36.4), at(16.6, 43, 1), at(17.2, 48.6), at(18.6, 55, 1), at(13, 50.4), at(8, 43.8), at(4, 37), at(0, 29.4, 1))
        s.sheet(side, 'woad', (.30 * k, .22), [Fold([at(1, 21), at(7.6, 34), at(16.4, 44)], (1, 1.9, 2.2), .55, (0, 0)), Fold([at(1, 25), at(8, 38.4), at(17, 49)], (1, 1.7, 2.2), .55, (0, 0))],
                base=0, steps=(.06, .42, .76, .96), wear=(.01, 5, 14), lit='pale', seed=5 + k)
        edge = thread(at(0, 30), at(4, 37.4), at(8, 44), at(13, 50.6), at(18, 54.6))
        s.dots([(x, y - 1) for x, y in edge], C('woad', 1))    # a band of white wool woven along its foot
        s.dots(edge, C('plaster', 4 if k < 0 else 3))
        roof |= side
    s.patch(area((30, 41, 1), (35, 37, 1), (38, 41.4, 1), (33, 45.6, 1)), roof, 'canvas', 0, ('plaster', 4))
    for y in (19, 23, 27):                                     # still on their rings
        s.dots(((43, y), (44, y), (43, y + 1), (44, y + 1)), C('gilt', 3), C('gilt', 2), C('gilt', 2), C('gilt', 1))
    c.outline()
    s.glowing((11, 18, 26, 35), 4)
    s.pennon(46, 11, 'plaster', 9)                             # a strip of clean linen: here somebody binds wounds
    s.rope((25.6, 54), (23, 61), (21, 69)); s.peg(20, 69, True)
    s.rope((62.4, 54), (62.8, 61), (62.6, 68)); s.peg(63, 68)
    def sign(n):
        n.line(40, 38, 40, 40, C('blackiron', 3)); n.line(47, 38, 47, 40, C('blackiron', 3))
        n.rect(38, 40, 49, 50, C(T, 2)); n.rect(38, 40, 49, 40, C(T, 4)); n.rect(38, 40, 38, 50, C(T, 3)); n.rect(38, 50, 49, 50, C(T, 1)); n.rect(47, 47, 49, 50, C('char', 1)); n.dot(46, 50, C('char', 1)); n.dot(49, 46, C('char', 1))
        n.map(40, 41, TANKARD, {'w': C('plaster', 4), 'W': C('plaster', 5), 'o': INK, 'g': C('flame', 1), 'G': C('flame', 2), 'Y': C('flame', 3)})
    s.front(sign)
    def hearth(n):
        n.line(50, 47, 50, 58, C('blackiron', 3))              # hung from the ridge on its own chain
        n.map(46, 58, KETTLE, {'k': C('blackiron', 2), 'a': C('blackiron', 4), 'b': C('blackiron', 3), 'c': C('blackiron', 1), 'd': C('blackiron', 4)})
        n.map(46, 69, FIRE, BURNS)
    if not shut:
        s.front(hearth)
    s.smoke, s.wide, s.flaps = (50, 57), 40, [[46, 10, 10, 7], [28, 60, 7, 14]]
    return s


# ------------------------------------------------------------------ the sheet

SLEEPERS = (bandit, crown, fair_red, fair_teal, goblin, goblin_mine, grave, iva, mabel, orc, pirate, sela, traveller, traveller_snow, troll, yeti)


def piece(draw):
    """A tent on its ground, and what the game asks of it: the cloth the wind has (each box from where it hangs), its lamp, its smoke, its way in,
    how wide it stands on the ground and how tall, for its shadow."""
    s = draw()
    lamp = [int(v) for v in s.room[0]]
    cel, facts = done(s.c, M, flaps=s.flaps, lamp=lamp, smoke=s.smoke, door=s.door)
    return cel, dict(facts, wide=s.wide, tall=facts['foot'][1] - 1)


def sela_shut():
    """Hers with its way in let fall, stood over the open one while the hero sleeps in it (SleepScene): no door, so no tent of its own (TentArt.about)."""
    return done(sela(True).c, M)


def camp_fire():
    """A ring of stones the wood has blackened, the burnt sticks laid to the middle. The game lays the coals on its "bed" and stands the flame at "flame"."""
    c = Cel(24, 17)
    c.fill(ellipse(17, 24, 11.5, 9, 7, 4.2), 'char', 1); c.fill(ellipse(17, 24, 11.5, 9.4, 5, 2.6), 'char', 0)
    for a, b, t in (((6, 7), (12, 10), 2), ((17, 7), (11, 10), 1)):
        c.line(*a, *b, C('cocoa', t))
    for x, y, r, t in ((7.6, 4.8, 1.9, 3), (12, 4, 2, 4), (16.4, 5, 1.9, 3), (19, 8.2, 2, 2), (4, 8.2, 2, 4), (17.6, 11.8, 2.1, 2), (5.6, 11.8, 2.1, 3), (11.6, 13, 2.3, 3)):
        lay(c, lambda n: solid(n, ellipse(17, 24, x, y, r, r * .8), 'stone', t, 2))
    c.outline()
    return done(c, 12, flame=[12, 11], bed=[8, 8, 9, 3])


def bedroll():
    """Shaken out by the fire, its head on a pack."""
    c = Cel(30, 15)
    yy, xx = np.mgrid[0:15, 0:30]
    bed = poly(15, 30, ((6, 5), (25, 4), (27, 10), (8, 12)))
    c.fill(bed, 'madder', 3 - (yy > 8) - (xx > 23)); c.fill(bed & (np.abs(xx - 20 - (yy - 4) * .3) < 1), 'canvas', 3)
    c.shade(bed & ((xx + yy * 2) % 9 == 0) & (xx < 18), -1); c.shade(bed & ~move(bed, 0, -1), -1)
    c.fill(poly(15, 30, ((6, 5), (11, 4.8), (13, 11.4), (8, 12))), 'canvas', 4)
    lay(c, lambda n: solid(n, ellipse(15, 30, 5.6, 7, 3.2, 3.6), 'boot', 3)); c.rect(5, 4, 5, 10, C('boot', 1))
    c.outline()
    return done(c, 15)


def camp_log():
    """What they sit on: a length of trunk, its end still pale from the axe."""
    c = Cel(27, 15)
    yy, xx = np.mgrid[0:15, 0:27]
    log = ellipse(15, 27, 5.6, 8, 3, 3.8) | poly(15, 27, ((5, 4), (20, 3), (20, 11), (5, 12))) | ellipse(15, 27, 20.4, 7, 3, 3.8)
    c.fill(log, 'cocoa', np.select([yy + xx * .05 < 6, yy + xx * .05 < 9.6], [4, 3], 1))
    for a, b in (((8, 7), (12, 7)), ((13, 9), (16, 8)), ((7, 10), (10, 10)), ((11, 5), (15, 4))):
        c.line(*a, *b, C('cocoa', 2))
    solid(c, ellipse(15, 27, 20.4, 7, 3, 3.8), 'pale', 3, 1); c.fill(ellipse(15, 27, 20.4, 7.2, 1.2, 1.7), 'pale', 1); c.dot(20, 7, C('pale', 3))
    drape(c, 'moss', 5, 12, 2, 3, (4, 3, 2, 1))
    c.outline()
    return done(c, 13)


def _stands(c, feet, top, ramp, thick, cord):
    """What hangs over a fire hangs from: its poles from their `feet` to where they cross, tied with cord."""
    for (x, y), t in feet:
        way = (top[0] - x) / (y - top[1])
        pole = stroke(((x, y), ((x + top[0]) / 2 + way * 1.2, (y + top[1]) / 2), (top[0] + way * 4, top[1] - 4)), *thick)
        lay(c, lambda n: solid(n, pole, ramp, t, 2))
    if cord:
        c.rect(top[0] - 2, top[1] - 1, top[0] + 2, top[1] + 1, C('straw', 1)); c.rect(top[0] - 2, top[1] - 1, top[0] + 1, top[1] - 1, C('straw', 2))
        c.dot(top[0] - 1, top[1] + 1, C('straw', 0)); c.dot(top[0] + 1, top[1], C('straw', 0))


def cook_pot():
    """The goblins': three crooked sticks, a black pot that fell off somebody's cart, and an old boot in the soup."""
    c = Cel(W, H)
    _stands(c, (((31, 73), 3), ((57, 73), 2)), (44, 38), 'cocoa', (1.3, 1.1, .9), True)
    c.line(44, 40, 44, 45, C('blackiron', 3))
    def pot(n):
        n.fill(ellipse(H, W, 44, 54, 7.6, 5.8) & (YY > 50), 'blackiron', 2)
        n.fill(ellipse(H, W, 42.6, 53, 5.4, 4.4) & (YY > 50), 'blackiron', 3)
        n.fill(ellipse(H, W, 41, 52.6, 1.6, 2) & (YY > 50), 'blackiron', 4)
        n.fill(ellipse(H, W, 45, 56, 6.4, 4.6) & ~ellipse(H, W, 43, 54, 6.6, 4.8) & (YY > 50), 'blackiron', 1)
        n.rect(36, 49, 52, 50, C('blackiron', 3)); n.rect(36, 49, 47, 49, C('blackiron', 4)); n.rect(48, 50, 52, 50, C('blackiron', 1))
    lay(c, pot)
    c.line(37, 48, 43, 45, C('blackiron', 3)); c.line(45, 45, 51, 48, C('blackiron', 2))                # its handle
    c.map(38, 47, ['.jj.jjj.......', 'jkkjkkkj...jj.'], {'j': C('gel', 3), 'k': C('gel', 2)})                # the soup
    lay(c, lambda n: n.map(46, 39, ['.ssssss.', 'aBBBBBbs', 'aBbbbbbb', 'abbb.bb.', 'abba....', 'abba....', 'abba....', 'aLLa....', 'abba....'],
                           {'a': C('boot', 1), 'b': C('boot', 2), 'B': C('boot', 3), 's': C('canvas', 3), 'L': C('canvas', 2)}))
    c.rect(45, 48, 51, 48, C('gel', 2)); c.dot(47, 48, C('gel', 3)); c.dot(50, 48, C('gel', 3))
    c.outline()
    return done(c, 44)


def cook_spit():
    """The orcs': two forked posts and a haunch nobody asks the name of."""
    c = Cel(W, H)
    for x, t in ((28, 3), (60, 2)):
        post = stroke(((x, 73), (x + .4, 62), (x, 53)), 1.6, 1.3, 1.2) | stroke(((x, 55), (x - 2.6, 49)), 1) | stroke(((x, 55), (x + 2.6, 49)), 1)
        lay(c, lambda n: solid(n, post, 'cocoa', t, 2))
    bar = thread((23, 52), (44, 51.4), (65, 52))
    for x, y in bar:
        c.dot(x, y, C('blackiron', 3)); c.dot(x, y + 1, C('blackiron', 1))
    def meat(n):
        body = ellipse(H, W, 43, 52, 9.6, 5.8) | ellipse(H, W, 37.6, 52.6, 6, 5) | area((48, 48), (54, 50.4), (55, 53), (49, 56))
        n.fill(body, 'russet', 2)
        n.fill(ellipse(H, W, 41, 50.4, 9, 4.4) & body, 'russet', 3)
        n.fill(ellipse(H, W, 38.6, 49, 4.4, 1.8) & body, 'russet', 4)
        n.shade(body & (YY > 55), -1)
        for x0, y0, x1, y1 in ((36, 48, 34, 56), (41, 47, 39, 57), (46, 47, 44, 57)):                     # the cuts, crisp at their edges
            n.line(x0, y0, x1, y1, C('russet', 1)); n.line(x0 - 1, y0, x1 - 1, y1, C('russet', 4))
        n.c = np.where(body, n.c, -1)
        n.map(54, 49, ['.pq', 'ppq', 'pp.', 'ppq', '.pq'], {'p': C('ivory', 3), 'q': C('ivory', 2)})
    lay(c, meat)
    c.outline()
    return done(c, 44)


FISH = ['...ss...', '..sSSs..', '..SwSs..', '.sSkSst.', '.sSSStt.', '.SSSSut.', '.SSSuut.', '.sSSuut.', '..SSut..', '..sSut..', '...St...', '..sttt..', '.ss..tt.']


def cook_fish():
    """The pirates': this morning's catch, on sticks stuck in the sand round the fire."""
    c = Cel(W, H)
    K = {'s': C('slate', 3), 'S': C('slate', 4), 'w': C('slate', 5), 't': C('slate', 2), 'u': C('russet', 4), 'k': INK}
    for x0, y0, x1, y1, flip in ((29, 72, 35, 46, False), (59, 72, 53, 46, True)):
        lay(c, lambda n: [n.dot(x, y, C('oak', 3)) for x, y in thread((x0, y0), ((x0 + x1) / 2, (y0 + y1) / 2), (x1, y1))])
        lay(c, lambda n: n.map(int((x0 + x1) / 2) - 3, 49, FISH, K, flip))
    c.outline()
    return done(c, 44)


def cook_kettle():
    """A soldier's, and whoever travels far enough to miss one: three straight irons and a kettle with its lid on."""
    c = Cel(W, H)
    _stands(c, (((32, 73), 4), ((56, 73), 3)), (44, 43), 'blackiron', (.8, .8, .8), False)
    c.line(44, 44, 44, 48, C('blackiron', 4))
    def kettle(n):
        body = ellipse(H, W, 44, 55, 6.6, 5) | area((38, 52, 1), (50, 52, 1), (51, 58, 1), (37, 58, 1))
        n.fill(body, 'oldcopper', 2)
        n.fill(body & (XX < 45) & (YY < 58), 'oldcopper', 3); n.fill(ellipse(H, W, 41, 54, 1.8, 2.6), 'oldcopper', 4)
        n.shade(body & (YY > 57), -1); n.fill(body & (XX > 48), 'oldcopper', 1)
        n.map(50, 51, ['..aa', '.ab.', 'ab..', 'b...'], {'a': C('oldcopper', 3), 'b': C('oldcopper', 2)})   # its spout
        n.rect(39, 50, 49, 51, C('oldcopper', 4)); n.rect(45, 51, 49, 51, C('oldcopper', 2)); n.rect(43, 48, 45, 49, C('oldcopper', 3))
    lay(c, kettle)
    c.line(38, 50, 42, 47, C('blackiron', 3)); c.line(46, 47, 50, 50, C('blackiron', 2))
    c.outline()
    return done(c, 44)


def pieces():
    return {draw.__name__: piece(draw) for draw in SLEEPERS} | {'crown_' + cloth: piece(lambda: crown(cloth)) for cloth in DYES} | {'crown_letter': piece(lambda: crown(letter=True))} | {draw.__name__: draw() for draw in (sela_shut, camp_fire, bedroll, camp_log, cook_fish, cook_kettle, cook_pot, cook_spit)}


if __name__ == '__main__':
    pack('tents', pieces(), *sys.argv[1:2])
