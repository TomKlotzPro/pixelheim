"""Picture 6, first half: the chain, and the link that gives. `python3 chain.py` paints it into 6a/."""
from summit import *
FE = 'eef4fb b4c2de 8693b8 5f6a92 454d74 32365a 232444 171631'.split()   # iron under the moon
HOT = 'ffd9a0 f2965a b85a44 7a3a44'.split()                              # the same where the fire in him reaches it
TILT, MID_ = -12, (236, 128); T = 25                                     # the chain's slope, the middle of the link that gives, how thick the iron is
MOONL, FIRE = (-.42, -.74, .52), (.70, .58, .42)

def place(pts, x=0, y=0, deg=0): return turn(turn(pts, deg, (x, y)), TILT, MID_)
PIVOT = (-60, 0)                                                         # the ring hangs there, from the link before it
def loop(a=80, b=31, gap=0, arm=0, left=0, fall=0):
    """A link's middle line, from the crack round to the crack. `arm`, `left`: how far the two sides of the crack are bent out, in degrees; `fall`: how far the whole ring has swung down."""
    c = a - b; bend = lambda q, at, d: turn([(q[0] - at[0], q[1] - at[1])], d, at)[0]; arc = [(math.sin(i * .5236) * b, -math.cos(i * .5236) * b) for i in range(1, 6)]
    pts = [bend(q, (-c, -b), -left) for q in ((-gap / 2, -b), (-a * .3, -b))] + [(-c, -b)] + [(-c - x, y) for x, y in arc] + [(-c, b), (0, b), (c, b)] + [(c + x, y) for x, y in arc[::-1]] + [(c, -b)] + [bend(q, (c, -b), arm) for q in ((a * .3, -b), (gap / 2, -b))]
    return [bend(q, PIVOT, fall) for q in pts]
def iron(l, t, seed=0, snow_=True):
    """Wrought iron, fifty winters old: hammered flats, rust where it rubs, the moon above it, his fire below."""
    m = set(t); l.put(near(m) | near(near(m)), '100e22')
    def f(q): x, y = q; return .7 + (1 - lit(t[q], MOONL)) * 4.4 + (noise(x / 9, y / 7, 21 + seed) - .5) * 1.5
    l.tone(m, FE, lambda x, y: f((x, y)), .35, (6, 3), seed); l.tidy(m)
    for q in m:
        w = lit(t[q], FIRE); n = noise(q[0] / 7, q[1] / 5, 31 + seed)
        if w > .93: l.px[q] = HOT[1] if w > .985 and n > .4 else HOT[2]
        elif w > .84 and n > .36: l.px[q] = HOT[3]
        elif noise(q[0] / 6, q[1] / 5, 41 + seed) > .80 and lit(t[q], MOONL) < .8: l.px[q] = '6e4650'
    e = edge(m, 0, -1) | edge(m, -1, -1); l.put(e, FE[0]); l.put({(x, y + 1) for x, y in e} & m, FE[1]); e = (edge(m, 0, 1) | edge(m, 1, 0)) - e; l.put({q for q in e if lit(t[q], FIRE) > .5}, HOT[1])
    if snow_:  # the snow that lies along it
        for x, y in edge(m, 0, -1):
            if t[x, y][2] and abs(lit(t[x, y], (0, -1, 0))) > .8 and noise(x / 12, 2, 51 + seed) > .42: k = 2 + round(3 * noise(x / 5, 3, 52 + seed)); l.put({(x, y - j) for j in range(-1, k)}, SNOW[0]); l.put({(x, y - k)}, SNOW[1]); l.put({(x, y + 1)}, SNOW[2])
    return m
def side(x): return [(x - 78, 0), (x, 0), (x + 78, 0)]
def ends(l, k):
    """The chain on one side of the link that gives (k -1 the rock's, 1 his): a link seen from its edge, and the ring past it."""
    iron(l, tube(place(loop(), 268 * k), *[T] * 17), 5 + k); iron(l, tube(place(side(134 * k)), *[T + 2] * 3), 8 + k)

def crack(l, m, w, seed=1):
    """A line of night through the upper bar; `w` how wide."""
    pts = place([(3, -46), (-2, -40), (3, -34), (-3, -28), (1, -22), (-2, -17)]); s = stroke(pts)
    for i in range(1, w): s |= shift(s, 1, 0)
    l.put(s, '0c0a1c', m); return s
def fly(j, seed, v0, v1, up):
    """One thing that flies off: where it is after `t`."""
    cx, cy = place([(0, -31)])[0]; a, v = rnd(j, 1, seed) * 6.283, v0 + (v1 - v0) * rnd(j, 2, seed); return lambda t: (cx + math.cos(a) * v * t, cy + math.sin(a) * v * t * .8 - up * t + 460 * t * t)
def sparks(i):
    """What flies off when it goes."""
    l = Layer(230, 200, (122, 16)); cx, cy = place([(0, -31)])[0]; t = (i + .5) * .055
    if i < 2:  # the instant itself
        pts = [(cx + math.cos(k * .3927 + .2) * r, cy + math.sin(k * .3927 + .2) * r * .85) for k in range(16) for r in [(34, 20)[i] * (.55 + .45 * rnd(k, i, 9)) if k % 2 == 0 else (10, 6)[i]]]; l.put(poly(*pts), 'f28f30'); l.put(poly(*[(cx + (x - cx) * .8, cy + (y - cy) * .8) for x, y in pts]), 'ffd25e'); l.put(poly(*[(cx + (x - cx) * .5, cy + (y - cy) * .5) for x, y in pts]), 'fffef4')
    for j in range(64):
        life = .2 + .32 * rnd(j, 3, 3)
        if t > life: continue
        at = fly(j, 3, 50, 380, 40); h = t / life; col = ('fffef4', 'ffe88e', 'ffc04a', 'f28f30', 'cb5c2c')[min(4, int(h * 5))]; l.put(stroke([at(max(0, t - .022)), at(t - .01), at(t)], 8), 'f28f30' if h < .6 else '93392f'); x, y = map(math.floor, at(t)); l.put(box(x, y, 2, 2) if j % 4 == 0 and h < .7 else {(x, y)}, col)
    return l
def drops(i):
    """The snow of fifty winters, off the iron at last; and two splinters of the link."""
    l = Layer(330, 176, (90, 60)); t = (i + .3) * .07
    for j in range(52):
        u = max(0, t - .12 * rnd(j, 6, 5)); x, y = place([(-150 + 300 * rnd(j, 1, 5), -44 if j % 4 else 20)])[0]; x += (rnd(j, 4, 5) - .5) * (14 + 90 * u); y += (rnd(j, 2, 5) - .5) * 9 - 26 * u + 520 * u * u * (.6 + .6 * rnd(j, 3, 5)); r = (.8 + 4.2 * rnd(j, 5, 5) ** 2) * (1 - t * .8)
        if r > .5: m = oval(x, y, r * 1.3, r); l.put(m, SNOW[1]); l.put({q for q in m if (q[0], q[1] - 1) not in m}, SNOW[0]); l.put({q for q in m if (q[0], q[1] + 1) not in m and r > 1.4}, SNOW[2])
    for j in (2, 5): x, y = map(math.floor, fly(j, 8, 120, 160, 130)(t)); l.put(near(box(x, y, 4, 3)), '100e22'); l.put(box(x, y, 4, 3), FE[2]); l.put(box(x, y, 3, 1), FE[0])
    return l

def paint():
    p = Picture('6a', [[20, 18, 0], [34, 12, 2.6]])
    a = Layer(); sky(a); p.layer(a, .05)
    b = Layer(); peaks(b, [(20, 150, 1, .1), (176, 158, 1.1, .1), (78, 122, .85, .14), (128, 142, .9, .2), (46, 146, 1, .1), (222, 168, 1.2, 0)], 240, ['7d98c6', '5d7bb0', '435e95', '324c7f', '283f72', '203466'], 4)
    for y0, k, size in ((186, 3, 8), (198, 9, 13), (216, 12, 18)): bank(b, y0, 244, CLOUD[2:], k, size)
    p.layer(b, .3)
    # his side, behind, rising: something very large is about to stand up
    h = Layer(236, 210, (250, 40)); m = fill([(256, 254, 1), (272, 190), (304, 134), (362, 90), (430, 66), (500, 58), (500, 254, 1)]); e = ball(430, 240, 180, 184, SKY); fire = lambda x, y: max(0, 1 - math.hypot((x - 480) / 120, (y - 236) / 90))
    carve(h, m, round_(430, 240, 182, 186, 15, 21), lambda x, y: 6.1 + (1 - e(x, y)) * 2.2 - fire(x, y) * 2.3, RED, lambda x, y: 9, lambda x, y: (-.3, -.62, .72)); t = edge(m, 0, -1) | edge(m, -1, 0); h.put(t, MOON2); h.put(shift(t, 1, 1) & m, RED[3])
    p.sheet('him', [h], .6, 1, path=[[236, 46, 0], [236, 44, 1.2], [236, 36, 2.0], [236, 24, 2.6]])
    c = Layer(); m = under([(-5, 232), (60, 224), (150, 230), (260, 238), (360, 232), (485, 226)]); c.tone(m, SNOW, lambda x, y: 1.6 + (y - 226) / 9, 1.5, (24, 4), 6); c.runs(m, 4); p.layer(c, .8)
    l = Layer(230, 170, (0, 60)); ends(l, -1); left = l; r = Layer(230, 150, (250, 0)); ends(r, 1)
    fr = []
    for i, (w, how) in enumerate(((0, {}), (1, {}), (2, {}), (0, dict(gap=6, arm=3, left=1)), (0, dict(gap=12, arm=14, left=4, fall=1)), (0, dict(gap=16, arm=30, left=7, fall=5)), (0, dict(gap=18, arm=36, left=8, fall=15)), (0, dict(gap=18, arm=36, left=8, fall=27)), (0, dict(gap=18, arm=36, left=8, fall=33)), (0, dict(gap=18, arm=36, left=8, fall=30)))):
        f = Layer(236, 196, (124, 44)); t = tube(place(loop(**how), 0, (0, 0, 0, 0, 0, 1, 5, 12, 17, 15)[i]), *[T] * 21); m = iron(f, t, 1, i < 3)
        if w: s = crack(f, m, w); f.put(shift(s, 1, 0) & m - s, FE[1] if w < 2 else 'ffc04a')
        fr.append(f)
    p.sheet('link', fr, 1, 2, on=.8, beat=[.02, .5, .38, .05, .05, .06, .08, .08, .1, 9], hold=True)
    p.sheet('left', [left], 1, 2, path=[[0, 60, 0], [0, 60, 1.76], [-6, 64, 1.84], [-9, 74, 1.96], [-10, 84, 2.1], [-10, 82, 2.2], [-10, 84, 2.3]])
    p.sheet('right', [r], 1, 2, path=[[250, 0, 0], [250, 0, 1.76], [262, -4, 1.80], [310, -16, 1.92], [400, -40, 2.1], [500, -60, 2.3]])
    p.sheet('drops', [drops(i) for i in range(9)], 1, 2, on=1.71, fps=14, gone=True); p.sheet('sparks', [sparks(i) for i in range(9)], 1, 2, on=1.71, fps=18, gone=True, shine=True); p.done()
if __name__ == '__main__': paint()
