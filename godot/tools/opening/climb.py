"""Picture 5: one by one the lanterns went out. The whole mount, white, at night; five sparks on its path. `python3 climb.py` paints it into 5/."""
from brushes import *
NIGHT = '0a0e2c 0c1335 101a40 14214c 1a2959 203466 283f72'.split()
SNOW = 'f4f9fc d3e2f2 b0c7e4 8dabd4 6c8bbf 5170a6 3f5a8f 304678 253663 1c2950'.split()
FAR = '5170a6 435e95 364c7e 2c3f6e 24345f 1c2950'.split()
TOP = (96, 190)                                                          # where the summit stands on the plan: x from the middle, depth
NEAR, FARZ = -230, 330                                                   # the plan's depths, a row every two
FALL = .19                                                               # how much of the depth we see from up here

def height(x, z):
    """How high the ground is there: a cone worn hollow, and the ridges that run down from its top."""
    a, b = x - TOP[0], (z - TOP[1]) * .9; r = math.hypot(a, b); t = math.atan2(b, a)
    t += (noise(x / 60 + 9, z / 60 + 9, 1) - .5) * .9 + (noise(x / 22 + 9, z / 22 + 20, 2) - .5) * .22
    h = 152 * math.exp(-(max(r, 7) / 150) ** 1.0) - max(0, 7 - r) * .8
    e = min(1, r / 42) * math.exp(-(r / 170) ** 1.5); v = 0
    for n, k, g, s in ((1.7, 46, .5, 3), (3.9, 18, 1.0, 4), (9.0, 5, 2.2, 5)): v += k * (1 - abs(2 * noise(t * n + 40, math.log(r + 8) * g + 9, s) - 1)) ** 1.3
    return h + v * e + 9 * noise(x / 75 + 30, z / 60 + 30, 6)
def shown(x, z, h): return 238 - h - z * FALL                             # its row in the picture

class Mount:
    """The ground as a plan of heights, what of it we see, and how the moon lies on it."""
    def __init__(s):
        n, m = W, (FARZ - NEAR) // 2; s.g = g = [[height(x - 240, NEAR + z * 2) for x in range(n)] for z in range(m)]; L = (-.78, .46, -.42); s.seen = seen = {}; low = [H + 2] * n
        for z in range(1, m - 1):
            for x in range(1, n - 1):
                h = g[z][x]; y = math.floor(shown(0, NEAR + z * 2, h))
                if y >= low[x]: continue
                nx, nz = -(g[z][x + 1] - g[z][x - 1]) / 2, -(g[z + 1][x] - g[z - 1][x]) / 4; lum = (nx * L[0] + L[1] + nz * L[2]) / math.sqrt(nx * nx + 1 + nz * nz)
                for i in range(4, 80, 4):  # what stands between it and the moon
                    a, c = x + round(L[0] * i), z + round(L[2] * i / 2)
                    if not (0 <= a < n and 0 <= c < m): break
                    if g[c][a] > h + i * L[1] + 1: lum = min(lum, .1); break
                for k in range(max(0, y), low[x]): seen[x, k] = (lum, h, z)
                low[x] = y
        s.lum = {(x, y): sum(v) / len(v) for x, y in seen for v in [[seen[q][0] for q in ((x + a, y + b) for a in (-1, 0, 1) for b in (-3, -2, -1, 0, 1, 2, 3)) if q in seen]]}
    def h(s, x, z):
        x, z = x + 240, (z - NEAR) / 2; i, j = max(0, min(W - 2, int(x))), max(0, min(len(s.g) - 2, int(z))); u, v = x - i, z - j; g = s.g
        return (g[j][i] * (1 - u) + g[j][i + 1] * u) * (1 - v) + (g[j + 1][i] * (1 - u) + g[j + 1][i + 1] * u) * v
    def road(s, legs):
        """A path that climbs from height to height, leg by leg, [(x, height), ...]: where the slope has that height, on the side we see."""
        out = []; z = None
        for (x0, h0), (x1, h1) in zip(legs, legs[1:]):
            n = abs(x1 - x0) * 2
            for i in range(n):
                x, h = x0 + (x1 - x0) * i / n, h0 + (h1 - h0) * i / n; c = [q for q in range(NEAR, TOP[1]) if s.h(x, q) < h <= s.h(x, q + 1)]
                if not c: continue
                z = min(c, key=lambda q: abs(q - z)) if z is not None else c[-1]; y = shown(x, z, h); v = s.seen.get((math.floor(x + 240), math.floor(y))); out.append((math.floor(x + 240), math.floor(y), bool(v) and abs(v[2] * 2 + NEAR - z) < 16))
        return out
ROAD = [(238, 34), (-140, 58), (136, 80), (-66, 97), (112, 114), (34, 128), (84, 142)]

OUT = [4.5, 2.9, 7.1, 5.9, None]                                          # the second each goes out, from the first of the line to the last: she is the last
PLACE = [292, 275, 259, 241, 222]                                        # where they are on the road's second leg

def pine(l, x, y, h, cols):
    """A small pine under snow, its left side in the moon."""
    m = set()
    for j in range(h):
        w = (j % 5 + 1.6) * (.45 + j / h * 1.15) * h / 26 + .4; m |= {(i, y - h + j) for i in range(round(x - w), round(x + w) + 1)}
    l.put(m, cols[1]); l.put({q for q in m if q[0] > x + 1}, cols[2]); l.put({q for q in m if (q[0], q[1] - 1) not in m and q[0] <= x + 2}, cols[0]); l.put(box(x, y, 1, 3), cols[2])
def spark(c, x, y, k):
    """A lantern a league away: `k` 0..2 burning, 3 a last flare, 4 5 6 going."""
    l = Layer(25, 19, (x - 12, y - 10)); r = (6.5, 7.4, 6.9, 9.5, 5, 3, .4)[k]
    far = lambda q: math.hypot(q[0] - x - .5, (q[1] - y - .8) * 1.5) + (noise(q[0] / 2.2, q[1] / 1.6, 9) - .5) * 3.2
    for q in box(x - 11, y - 8, 24, 17):
        d = far(q); under_ = c.px.get(q, SNOW[3])
        if d < r * .5: l.put({q}, mix(under_, 'ffc26a', .82))
        elif d < r: l.put({q}, mix(under_, 'ffa860', .42))
    if k < 6: l.put({(x + 3, y - 1), (x + 3, y), (x + 3, y + 1), (x + 4, y)}, '3a2438'); l.put({(x + 3, y - 2)}, 'c87a50')
    if k < 5: l.put(near(box(x, y - 1, 2, 2)), 'ffe08a' if k != 4 else 'e08a4a'); l.put(box(x, y - 1, 2, 2), 'fffdf0' if k != 4 else 'ffd890')
    if k == 3: l.put({(x, y - 4), (x + 1, y - 3), (x, y + 2), (x - 3, y), (x + 4, y - 1)}, 'fff0b8')
    if k == 5: l.put({(x, y)}, 'ff9a4c'); l.put({(x, y - 3), (x + 1, y - 5)}, SNOW[4])
    if k == 6: l.put({(x, y)}, 'a85a50'); l.put({(x + 1, y - 5), (x, y - 7), (x + 1, y - 8)}, SNOW[4])
    return l
HE = """
..................s.................
................s.mm................
...............mmmwwm.s.............
..........s...mmwwwwwmm.............
........s.mmmmmwwwwwwwwm.s..........
......s.mmrrrrrwwwwwwwwwrm..........
.....mmmrrrrrrrrwwwwwwwwrrm.s...h...
...smrrrrrrrrrrrrwwwwwwwrrrm...hh...
..mmrrrrrrrrrrrrrrrwwwwrrrrrmmmmm...
.mrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrmm.
mrrrrddrrrrrrrrrrrrrrrrrrrrrrrrkkrrm
ddrrrrdddrrrrrrrrrrrrrrrdddrrrrrrrrd
.dddddddddddddddddddddddddddddddddd.
"""
LIP = [(278, 42), (288, 33), (296, 24), (301, 17, 1), (307, 27), (317, 35), (330, 37), (342, 34), (350, 28), (355, 20, 1), (362, 28), (372, 35), (384, 39)]
def mouth(M, m):
    """The mount's own summit, the one the village sees: two horns, and between them a line of fire. The fire comes back, pixel by pixel."""
    top = heights(LIP); fire = {}
    for x in range(279, 384):
        y0 = round(top[x])
        for y in range(y0): m.discard((x, y))
        for y in range(y0, y0 + 46):  # a ridge comes down from each horn; the moon is on its left
            d = y - y0; a = 301 - (y - 17) * .42 + (jag(y / 6, 3) - .5) * 9; b = 355 + (y - 20) * .12 + (jag(y / 5, 4) - .5) * 9; c = 326 + (jag(y / 7, 5) - .5) * 14
            v = .93 if x < a else .34 + max(0, x - a - 14) / 90 if x < c else .74 if x < b else .26
            k = min(1, max(0, 1 - d / 46) * 1.8); M.lum[x, y] = v * k + M.lum.get((x, y), v) * (1 - k); M.seen.setdefault((x, y), (0, 200)); m.add((x, y))
        if 303 < x < 353:
            e = abs(x - 329); hot = ('e0702c', 'a83c26', '6a2432', '3a1c40', '1c1440') if e < 11 else ('b8432c', '6a2432', '3a1c40', '1c1440') if e < 18 else ('6a2432', '3a1c40')
            fire.update({(x, y0 - 1 - k): q for k, q in enumerate(hot)}); fire[x, y0] = 'e8a088' if e < 11 else 'b87c94' if e < 18 else SNOW[2]
    return fire
def shelf(c, m):
    """Where he sleeps: a step of snow on its shoulder, and he is no bigger than that."""
    for x in range(166, 216):
        y0 = 104 + max(0, 176 - x); low = next(y for y in range(H) if (x, y) in m)
        for y in range(y0, low + 2): c.px[x, y] = SNOW[0] if y == y0 else SNOW[min(4, (2 if x < 196 else 3) + (y - y0) // 5)]
    c.stamp(175, 91, HE, {'s': '8f2a38', 'm': 'a9c0dd', 'w': '5c2040', 'r': '8f2a38', 'd': '3e1a38', 'h': 'e4cfae', 'k': '24102a'})
def tiny(c, m):
    """Pines at its foot, no taller than a grain of rice."""
    for i in range(130):
        a, b = ((70, 188), (438, 190), (26, 176), (250, 206), (396, 206))[i % 5]; x, y = int(a + (rnd(i, 1, 6) + rnd(i, 2, 6) - 1) * 62), int(b + (rnd(i, 3, 6) + rnd(i, 4, 6) - 1) * 15); h = 3 + int(rnd(i, 5, 6) * 3)
        if (x, y) in m and (x, y - h - 2) in m: c.put({(x, y - j) for j in range(h)} | {(x - 1, y), (x + 1, y), (x + 1, y - 1), (x - 1, y - 1)}, SNOW[8]); c.put({(x, y - h), (x - 1, y - 2)}, SNOW[1]); c.put({(x + 2, y + 1), (x + 3, y + 1)}, SNOW[6])

def paint():
    p = Picture('5', [[27, 14, 0], [27, 2, 10.4]])
    a = Layer(); sky = box(0, 0, W, 230); a.tone(sky, NIGHT[::-1], lambda x, y: 6.4 - y / 34 + x / 400, .8, (60, 3), 5)
    for i in range(170): x, y = rnd(i, 1, 9) * W, rnd(i, 2, 9) ** 1.2 * 170; a.put({(int(x), int(y))}, ('364c7e', '5d7bb0', 'a9c3e2')[int(rnd(i, 3, 9) ** 2 * 3)])
    for x, y in ((62, 40), (150, 22), (228, 62), (428, 30), (120, 92)): a.put(near({(x, y)}), '4d6799'); a.put({(x, y)}, 'eef5fb')
    p.layer(a, 0)
    b = Layer(); peaks(b, [(8, 128, .9, .1), (118, 134, 1.1, .1), (44, 112, .85, .15), (76, 126, .9, .2), (468, 98, .8, .1), (452, 120, .9, .15), (22, 136, 1, .1)], 220, FAR, 3); p.layer(b, .2)
    c = Layer(); M = Mount(); seen = M.seen; m = {q for q in seen if q[1] < H}; fire = mouth(M, m)
    c.tone(m, SNOW, lambda x, y: 1.4 + (1 - M.lum[x, y]) * 5.0 + max(0, 60 - seen[x, y][1]) / 40 + 2.3 * min(1, max(0, (y + (x - 240) * .12 - 82) / 46)), .5, (8, 3), 7); c.runs(m, 3); c.tidy(m); c.runs(m, 3, True); c.tidy(m)
    e = edge(m, 0, -1) | edge(m, -1, 0); c.put({q for q in e if q[0] < 330 and q[1] < 150}, SNOW[0])
    road = M.road(ROAD); snow = dict(c.px)
    for x, y, v in road:
        if v and (x, y) in snow and snow[x, y] in SNOW: i = SNOW.index(snow[x, y]); c.px[x, y] = SNOW[min(9, i + 2)]; c.px[x, y + 1] = SNOW[max(0, i - 1)]
    c.px.update(fire); tiny(c, m); shelf(c, m)
    p.layer(c, .5)
    for i, (k, t) in enumerate(zip(PLACE, OUT)):
        x, y, _ = next(q for q in road[abs(ROAD[1][0] - ROAD[0][0]) * 2:] if q[0] == k)
        p.sheet(f'spark{i + 1}', [spark(c, x, y, j) for j in (0, 1, 0, 2)], .5, 2, fps=4 + i % 3, shine=True, **({'until': t} if t else {}))
        if t: p.sheet(f'out{i + 1}', [spark(c, x, y, j) for j in (3, 4, 2, 4, 5, 6)], .5, 2, on=t, beat=[.07, .16, .1, .16, .3, .7], gone=True, shine=True)
    d = Layer(); m = under([(-5, 222), (30, 230), (80, 244), (150, 254), (300, 256), (390, 246), (440, 232), (485, 220)]); d.tone(m, SNOW[5:], lambda x, y: .8 + (y - 226) / 12, 1, (20, 3), 9); d.runs(m, 4); cols = SNOW[3], SNOW[8], SNOW[9]
    for x, y, h in ((6, 236, 44), (24, 240, 30), (38, 238, 20), (54, 246, 26), (474, 234, 50), (456, 240, 34), (440, 240, 22), (424, 246, 28)): pine(d, x, y, h, cols)
    p.layer(d, 1); p.j['snow'] = {'flakes': 70, 'wind': -6, 'color': 'cfdff0'}; p.done(); return c
if __name__ == '__main__': paint()
