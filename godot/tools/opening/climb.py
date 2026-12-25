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
.......m............
......mww...........
...m..mwww.m........
..mrm.wwwwmrm....h..
.mrrrwwwwwwrrm..hmm.
mrrrrwwwwwwrrrrrrrrr
rrrrrrrrrrrrrrrkkrr.
.dddddddddddddddddd.
"""

def paint():
    p = Picture('5', [[27, 22, 0], [27, 8, 10.4]])
    a = Layer(); sky = box(0, 0, W, 230); a.tone(sky, NIGHT[::-1], lambda x, y: 6.4 - y / 34 + x / 400, .8, (60, 3), 5)
    for i in range(170): x, y = rnd(i, 1, 9) * W, rnd(i, 2, 9) ** 1.2 * 170; a.put({(int(x), int(y))}, ('364c7e', '5d7bb0', 'a9c3e2')[int(rnd(i, 3, 9) ** 2 * 3)])
    for x, y in ((62, 40), (150, 22), (228, 62), (428, 30), (120, 92)): a.put(near({(x, y)}), '4d6799'); a.put({(x, y)}, 'eef5fb')
    p.layer(a, 0)
    b = Layer(); top = [(-5, 146, 1), (14, 133, 1), (24, 138, 1), (44, 120, 1), (58, 134, 1), (70, 129, 1), (92, 143, 1), (108, 137, 1), (128, 150, 1), (440, 150, 1), (456, 116, 1), (468, 126, 1), (485, 108, 1)]; m = under(top, foot=220); hs = heights(top)
    b.tone(m, FAR, lambda x, y: 2.2 + (1.4 if hs.get(x + 2, 140) > hs.get(x - 2, 140) else -1) + (noise(x / 5 + y / 12, y / 9, 4) - .5) * 2 + (y - 130) / 30); b.runs(m, 2); b.tidy(m); p.layer(b, .2)
    c = Layer(); M = Mount(); seen = M.seen; m = {q for q in seen if q[1] < H}
    c.tone(m, SNOW, lambda x, y: 1.5 + (1 - M.lum[x, y]) * 5.2 + max(0, 60 - seen[x, y][1]) / 40, .5, (8, 3), 7); c.runs(m, 3); c.tidy(m)
    e = edge(m, 0, -1) | edge(m, -1, 0); c.put({q for q in e if q[0] < 330 and q[1] < 150}, SNOW[0])
    road = M.road(ROAD); snow = dict(c.px)
    for x, y, v in road:
        if v and (x, y) in snow and snow[x, y] in SNOW: i = SNOW.index(snow[x, y]); c.px[x, y] = SNOW[min(9, i + 2)]; c.px[x, y + 1] = SNOW[max(0, i - 1)]
    c.stamp(338, 30, HE, {'m': 'b0c7e4', 'w': '511c3c', 'r': '8f2a38', 'd': '4c1a36', 'h': 'e4cfae', 'k': '34142f'})  # up there, asleep, and no bigger than that
    p.layer(c, .5)
    for i, (k, t) in enumerate(zip(PLACE, OUT)):
        x, y, _ = next(q for q in road[abs(ROAD[1][0] - ROAD[0][0]) * 2:] if q[0] == k)
        p.sheet(f'spark{i + 1}', [spark(c, x, y, j) for j in (0, 1, 0, 2)], .5, 2, fps=4 + i % 3, shine=True, **({'until': t} if t else {}))
        if t: p.sheet(f'out{i + 1}', [spark(c, x, y, j) for j in (3, 4, 2, 4, 5, 6)], .5, 2, on=t, beat=[.07, .16, .1, .16, .3, .7], gone=True, shine=True)
    d = Layer(); m = under([(-5, 222), (30, 230), (80, 244), (150, 254), (300, 256), (390, 246), (440, 232), (485, 220)]); d.tone(m, SNOW[5:], lambda x, y: .8 + (y - 226) / 12, 1, (20, 3), 9); d.runs(m, 4); cols = SNOW[3], SNOW[8], SNOW[9]
    for x, y, h in ((6, 236, 44), (24, 240, 30), (38, 238, 20), (54, 246, 26), (474, 234, 50), (456, 240, 34), (440, 240, 22), (424, 246, 28)): pine(d, x, y, h, cols)
    p.layer(d, 1); p.j['snow'] = {'flakes': 70, 'wind': -6, 'color': 'cfdff0'}; p.done(); return c
if __name__ == '__main__': paint()
