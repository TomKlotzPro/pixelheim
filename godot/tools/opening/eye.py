"""Picture 6, second half: the eye opens, and a lantern is in it. `python3 eye.py` paints it into 6b/."""
from fafnyr import *
IRIS = 'fff8d0 ffe684 ffc941 fa9f2b e07026 b04426 742430 45152e 260d22'.split()
C = (246, 126); R = 78                                                   # the iris
UP = [(90, 154, 1), (122, 112), (176, 76), (240, 60), (306, 64), (360, 88), (400, 120, 1)]      # the folds the lids slide under
LOW = [(90, 154, 1), (134, 180), (190, 196), (248, 197), (308, 184), (358, 156), (400, 120, 1)]
SHUT = [(90, 154, 1), (134, 170), (190, 180), (248, 178), (308, 164), (358, 142), (400, 120, 1)] # the line where they meet
LANTERN = (.52, .66, .54)                                                # its light comes from in front of him, from below, on our right

def shell(x, y, row, place):
    """Overlapped scales: which one a pixel is on, and how high it stands there. Their round tips point the way `row` grows."""
    i = math.floor(row); u = place + (.5 if i % 2 else 0); v = row - i; k = 2 * (u - math.floor(u)) - 1
    if v > 1 - .42 * k * k: i += 1; u = place + (.5 if i % 2 else 0); v -= 1; k = 2 * (u - math.floor(u)) - 1   # past its tip: the next one, that goes under it
    return (i, math.floor(u)), .55 * (1 - k * k) + .75 * (v + .42 * k * k)
def carve(l, m, coord, base, cols, size, light=LANTERN, line=None):
    """Scales in the round: each lit as the small shield it is, a dark seam where the next begins, a bright lip towards the light."""
    at = {}
    def get(x, y):
        if (x, y) not in at: at[x, y] = shell(x, y, *coord(x, y))
        return at[x, y]
    n = len(cols) - 1
    for x, y in m:
        me, h = get(x, y); (ra, ha), (rb, hb), (da, va), (db, vb) = get(x + 1, y), get(x - 1, y), get(x, y + 1), get(x, y - 1); s = size(x, y)
        dx = ((ha if ra == me else h) - (hb if rb == me else h)) * s; dy = ((va if da == me else h) - (vb if db == me else h)) * s
        q = math.sqrt(dx * dx + dy * dy + 1); lum = (-dx * light[0] - dy * light[1] + light[2]) / q; t = base(x, y) - (lum - .5) * 3.1
        if ra != me and ha > h or da != me and va > h or rb != me and hb > h or db != me and vb > h: t = base(x, y) + 2.6
        elif (ra != me or da != me) and lum > .35: t -= 1.3
        l.px[x, y] = cols[max(0, min(n, math.floor(t)))]
    l.tidy(m)

def lids(k):
    """Where the lids' edges are when the eye is open by `k`: two heights for each column."""
    u, w, s = heights(UP), heights(LOW), heights(SHUT); return {x: (s[i] + (u[i] - s[i]) * k, s[i] + (w[i] - s[i]) * k) for x in range(88, 403) for i in (min(399, max(91, x)),)}
def slit(w):
    """The pupil, `w` wide."""
    cx, cy = C; return fill([(cx + 2, cy - 74, 1), (cx + w * .36, cy - 40), (cx + w * .5, cy), (cx + w * .36, cy + 40), (cx - 2, cy + 74, 1), (cx - w * .36, cy + 40), (cx - w * .5, cy), (cx - w * .36, cy - 40)])
def iris(x, y):
    """Its step in IRIS: threads of gold round the slit, a dark ring, the white of it dark red."""
    dx, dy = x + .5 - C[0], y + .5 - C[1]; r = math.hypot(dx, dy); a = math.atan2(dy, dx)
    if r > R: return 6.2 + (r - R) / 40 + (noise(x / 9, y / 3, 4) - .5) * .8 - max(0, (dx * .5 + dy * .5) / 90)
    t = r / R; thread = noise(a * 15 + 60, r / 44, 3) * .6 + noise(a * 34 + 90, r / 20, 5) * .55
    v = 1.0 + 3.6 * t ** 1.5 + (thread - .55) * (3.4 - 1.4 * t) + (2.2 if t > .93 else 1.1 if t > .87 else 0) - math.cos(a - .9) * .9 * t  # it gathers the light on the side away from it
    return v + (.9 if .30 < t + (thread - .5) * .16 < .37 else 0)

def paint():
    p = Picture('6b', [[26, 18, 0], [26, 14, 2.2]]); op = lids(1); hole = {(x, y) for x, (u, w) in op.items() if 91 <= x < 400 for y in range(round(u), round(w))}
    a = Layer(); a.put(box(0, 0, W, H), RED[7]); a.tone(hole | near(hole), IRIS, iris); a.tidy(hole); p.layer(a, 1)
    fr = []
    for w in (46, 40, 30, 21, 16):
        l = Layer(64, 156, (C[0] - 32, C[1] - 78)); s = slit(w); l.put(near(near(s) | s), IRIS[5], hole); l.put(near(s), IRIS[6], hole); l.put(s, '12061a', hole); l.put({q for q in edge(s, 1, 0) if q[1] > C[1] - 20}, '3a1026', hole); fr.append(l)
    p.sheet('pupil', fr, 1, 0, on=1.2, beat=[.12, .05, .05, .06, 9]); p.j['sheets'][-1]['hold'] = True
    # a lantern, small and far down, and somebody's hand
    fr = []
    for i in range(3):
        l = Layer(34, 44, (258, 78)); l.stamp(264, 82, LAMP, dict(zip('kKhyYwoOr', ('2a1220', '5a2a30', '8a4a34', 'ffd76a', 'fff0a8', 'fffef4', 'ff9a3c', 'd8602c', 'a83c26')))); fr.append(l)
        if i: l.put({(272, 95), (272, 94)} if i == 1 else {(273, 95), (272, 96)}, 'ffffff')
    p.sheet('lantern', fr, 1, 0, fps=7, shine=True)
    # his face
    b = Layer(); face = box(0, 0, W, H) - hole
    def polar(x, y):
        wx, wy = x + (noise(x / 34, y / 34, 11) - .5) * 16, y + (noise(x / 34 + 9, y / 34, 12) - .5) * 14; dx, dy = (wx - C[0]) / 156, (wy - C[1] - 2) / 72; r = math.hypot(dx, dy); return math.log(max(r, .2)) * 5.4 + 8, math.atan2(dy, dx) / 6.2832 * 38 + 50
    def base(x, y):
        d = math.hypot((x - 300) / 250, (y - 205) / 150); brow = max(0, 1 - abs(y - (44 + (x - 240) ** 2 / 2400)) / 26) * (1 if y < 120 else 0); return 1.9 + d * 3.3 + brow * 1.1
    carve(b, face, polar, base, RED, lambda x, y: 9 + math.hypot(x - C[0], (y - C[1]) * 2) / 26)
    b.put(near(hole) & face, RED[7]); p.layer(b, 1)
    fr = []
    for k in (0, .1, .16, .3, .52, .76, .93, 1):
        l = Layer(312, 142, (90, 58)); now = lids(k); up, low = set(), set()
        for x in range(91, 400): (u, w), (c, d) = op[x], now[x]; up |= {(x, y) for y in range(round(u), round(c))}; low |= {(x, y) for y in range(round(d), round(w))}
        carve(l, up, lambda x, y: ((y - op[x][0]) / max(1, now[x][0] - op[x][0]) * 5 + 4, x / 15 + 9), lambda x, y: 2.5 + math.hypot((x - 280) / 150, (y - 190) / 110) * 2.3 - 1.0 * (y - op[x][0]) / max(1, now[x][0] - op[x][0]), RED, lambda x, y: 6)
        carve(l, low, lambda x, y: ((op[x][1] - y) / max(1, op[x][1] - now[x][1]) * 2 + 4, x / 15 + 9.4), lambda x, y: 3 + abs(x - 290) / 110, RED, lambda x, y: 6)
        for x in range(91, 400):
            c, d = map(round, now[x]); t = min(1, (x - 90) / 40, (400 - x) / 40); th = 2 + round(3 * t)
            if k > .05:  # a gold light on what it opens
                l.put({(x, y) for y in range(c - th, c)}, RED[4]); l.put({(x, c - 1)}, RED[7]); l.put({(x, c - th)}, RED[2]); l.put({(x, y) for y in range(d, d + th - 1)}, RED[3]); l.put({(x, d)}, 'ffb070' if noise(x / 6, 1, 3) > .35 and t == 1 else RED[1]); l.put({(x, d + th - 1)}, RED[6])
                for y in range(c, min(d, c + round(7 * t * min(1, k * 1.6)) + 1)): l.px[x, y] = IRIS[min(8, max(4, math.floor(iris(x, y)) + 2))] if (x, y) in hole else RED[7]
            else: l.put({(x, y) for y in range(c - 3, c + 3)}, RED[5]); l.put({(x, c - 1), (x, c)}, '1c0c20'); l.put({(x, c - 4)}, RED[2]); l.put({(x, c + 1)}, RED[3])
        fr.append(l)
    p.sheet('lids', fr, 1, 0, on=.35, beat=[.05, .06, .34, .06, .06, .06, .07, 9], hold=True); p.done()
LAMP = """
......kk......
.....k..k.....
.....k..k.....
....kkkkkk....
...khhhhhhk...
..khhhhhhhhk..
..kkkkkkkkkk..
..kyyyYYyyyk..
..kyYYwwYYyk..
..kyYwwwwYyk..
..koYwwwwYok..
..koYwwwwYok..
..koyYwwYyok..
..kooyyyyook..
..kkkkkkkkkk..
..khhhhhhhhk..
...kkkkkkkk...
"""
if __name__ == '__main__': paint()
