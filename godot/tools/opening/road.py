"""Picture 3: five of the village on the mountain path, in the last of the sun. `python road.py` paints it into 3/."""
from paint import *
from people import FIVE
from rooftops import mount, leave
C = {'sky': '2c2862 3f3176 593a85 7a448c 9c5090 c0608a dc7680 ef9176 fbb070 ffca78 ffe092 fff0b6'.split(), 'rock': 'ffc890 f09a7c c8707c 9c5478 77447a 583a74 42326a 33295c'.split(), 'snow': 'fff0c8 ffd2a0 f8a894 d083a0 a070a8 7c61a2 5f5296'.split(), 'fire': 'ffe89a ff9a50 d8505a 8a3a66'.split(),
     'hill': 'ffc88c e89a86 bc7a8c 906490 6c528a 4f437a 3a3566 2b2952'.split(), 'path': 'ffdc9a f0ac74 c47e68 945a62 6a425a 4a3050 342443 241a34'.split(), 'grass': 'ffe08a d8a85c 98805a 645c58 443f52 2f2c44 211d34'.split()}

SUN = (368, 92)
def sky():
    p = Pic(); sx, sy = SUN; every = box(0, 0, W, H)
    f = lambda x, y: min(9.2, (max(0, y + 4) / 138) ** 1.15 * 8.2) * (1 - .16 * min(1, abs(x - sx) / 380)) + 4.2 * math.exp(-((x - sx) / 100) ** 2 - ((y - sy - 10) / 46) ** 2) + (noise(x / 46, y / 3, 3) - .5) * 1.2
    p.tone(every, C['sky'], f); p.runs(every, 9)
    for x, y, w, n, s in ((40, 30, 200, 5, 1), (190, 18, 210, 4, 2), (-30, 54, 170, 5, 3), (140, 62, 170, 4, 4), (0, 84, 150, 3, 5), (210, 88, 130, 3, 6), (60, 102, 190, 3, 7), (330, 40, 150, 4, 8), (300, 70, 90, 2, 9)):  # clouds, lit from under and from the right
        for j in range(n):
            q = abs(j - n * .6) / n; a, b = x + w * (q * .8 + .2 * rnd(j, s)) * .8, x + w - w * (q * .6 + .14 * rnd(j, s, 2)) * .7; hot = 1 - min(1, math.hypot((x + w * .7 - sx) / 260, (y - sy) / 90)); k = j / max(1, n - 1)
            p.put({(i, y + j) for i in range(round(a), round(b))}, C['sky'][min(11, max(1, round(2 + k * 4.4 + hot * 4)))])
    bank(p, [(-6, 74, 30, 13), (22, 64, 24, 15), (46, 54, 22, 17), (70, 60, 20, 13), (92, 68, 20, 10), (116, 73, 20, 8), (142, 76, 20, 6), (10, 78, 40, 9), (60, 74, 44, 10), (34, 44, 14, 10), (56, 42, 11, 8), (84, 55, 10, 7), (104, 64, 10, 6)], ['ffe6a4', 'fbb07c', 'dc7884', '9c5490', '713f86'])
    bank(p, [(214, 40, 16, 6), (232, 35, 15, 8), (250, 38, 15, 7), (270, 42, 18, 5), (238, 43, 36, 5)], ['fff0b8', 'fcc084', 'e88886', 'b46090', '84488a'], (.7, .7), 3)
    p.put(oval(sx, sy, 20, 20), C['sky'][10]); p.put(oval(sx, sy, 16.4, 16.4), C['sky'][11]); p.put(oval(sx, sy, 13, 13), 'fffbe4'); return p
def bank(p, heads, cols, way=(.8, .6), seed=8):
    """A great cloud: `heads` its rolls; its edge is on fire on the side of the sun."""
    whole = set().union(*(oval(*h) for h in heads)); form = {}
    for cx, cy, rx, ry in heads:
        for x, y in oval(cx, cy, rx, ry): u, v = (x + .5 - cx) / rx, (y + .5 - cy) / ry; form[x, y] = u * way[0] + v * way[1] * .6 + math.sqrt(max(0, 1 - u * u - v * v)) * .2
    for x, y in whole:
        k = form[x, y] + (noise(x / 6, y / 2, seed) - .5) * .36; d = next((i for i in range(1, 15) if (round(x + way[0] * i), round(y + way[1] * i)) not in whole), 15)
        p.put({(x, y)}, cols[0 if d < 2 and k > -.1 else 1 if d < 3.6 + 3 * k else 2 if d < 6 + 8 * k else 3 if k > -.16 else 4])
    p.runs(whole, 4); p.tidy(whole)
def pine(p, x, y, h, R, lean=0):
    """A fir, its feet at (x, y), the sun on its right."""
    m = set()
    for i in range(4): t = i / 4; w = h * (.13 + .17 * t); a = y - h + h * .82 * t; b = a + h * .4; m |= poly((x, a), (x + w, b), (x + w * .4, b - 1), (x - w * .4, b - 1), (x - w, b))
    m |= box(round(x) - 1, round(y - h * .12), 2, round(h * .14)); p.put(m, R[1]); p.put({q for q in m if q[0] < x - .5 + (noise(q[1] / 2.2, 3) - .5) * 3}, R[2]); p.put(edge(m, 1, 0), R[0]); return m
def far():
    """The mount ahead; behind, a day's walk of blue hills."""
    p = Pic(); H_ = C['hill']
    for line, k, s in (([(0, 118), (34, 108), (58, 114), (92, 100), (118, 110), (150, 98), (182, 112), (214, 106), (250, 118), (300, 122), (480, 122)], 1.2, 4), ([(0, 130), (44, 124), (80, 129), (130, 120), (176, 130), (230, 124), (290, 132), (480, 134)], 2.2, 14)):
        a = under(line, 0, W, 200); p.tone(a, H_, lambda x, y: k + (y - 104) * .012 - (x > 200) * .5, 1.3, (18, 3), s); p.runs(a, 6); p.put({q for q in edge(a, 0, -1) if noise(q[0] / 9, 1, s) > .42}, H_[0])
    mount(p, 424, 30, 1.72, C, 122, -1, 230, 120, .8, ('d88c94', .32))
    b = under([(0, 146), (60, 142), (130, 147), (210, 141), (300, 146), (390, 140), (480, 144)]); q = {(x, y) for x, y in b if y > 156 or noise(x / 34, y / 2.2, 6) * 1.6 > 1.5 - (y - 140) / 14}; p.tone(q, ['f6b48c', 'dc9088', 'b87890', '946494'], lambda x, y: .2 + (y - 142) * .05, 1.4, (28, 2), 6); p.runs(b, 9); return p
def village(p, x, y):
    """Pixelheim, down there, small enough to put in a pocket, and its lamps coming on."""
    R = 'ffb878 c8685e 8c4664'.split(); wl = 'ffd8a4 c88c90 86608a'.split(); wall = oval(x, y, 34, 9); p.put(near(wall), C['hill'][6]); p.put(wall, wl[2])
    for i in range(20):
        a = x - 28 + (i * 37 % 56); b = y - 6 + (i * 13 % 8); r = p.part(poly((a - 4, b + 1), (a - 1, b - 3), (a + 3, b - 3), (a + 5, b + 1)), R[1 if i % 3 else 2], C['hill'][6]); p.put(edge(r, 0, -1) | edge(r, 1, 0), R[0]); p.put(box(a - 3, b + 1, 7, 3), wl[2]); p.put({(a + 3, b + 1), (a + 3, b + 2)}, wl[1]); i % 2 and p.put({(a, b + 2)}, 'ffe89a')
    t = p.part(box(x + 1, y - 24, 6, 22), wl[1], C['hill'][6]); p.put(box(x + 1, y - 24, 3, 22), wl[2]); p.put(edge(t, 1, 0), wl[0]); r = p.part(poly((x - 1, y - 24), (x + 4, y - 38), (x + 9, y - 24)), 'a07aa4', C['hill'][6]); p.put(edge(r, 1, 0), 'ffc890'); p.put({(x + 3, y - 20), (x + 4, y - 20)}, 'ffe89a')
    low = {q for q in oval(x, y, 35, 10) if q[1] > y + 1}; p.part(low, wl[1], C['hill'][6]); p.put({q for q in low if q[0] < x}, wl[2]); p.put(edge(low, 0, -1), wl[0]); p.put({q for q in low if q[0] % 9 == 0}, wl[2])
    for a in (x - 32, x - 14, x + 12, x + 30): t = p.part(box(a, y - 1, 5, 11), wl[1], C['hill'][6]); p.put(box(a, y - 1, 2, 11), wl[2]); r = p.part(poly((a - 1, y - 1), (a + 2.5, y - 7), (a + 6, y - 1)), R[1], C['hill'][6]); p.put(edge(r, 1, 0), R[0])
def valley():
    p = Pic(); H_ = C['hill']; riv = 'fff0b8 ffc47c d8848a'.split()
    a = under([(0, 160), (50, 154), (110, 160), (170, 156), (240, 166), (310, 170), (390, 178), (480, 176)]); p.tone(a, H_, lambda x, y: 2.8 + (y - 156) * .034 + max(0, x - 200) * .004, 1.5, (20, 3), 9); p.runs(a, 6)
    r = brush([(176, 156), (150, 162), (132, 172), (100, 178), (52, 184), (30, 194), (-10, 200)], 1.6, 6, 11) & a; p.put(r, riv[1]); p.put({q for q in r if noise(q[0] / 7, q[1] / 1.2, 4) > .56}, riv[0]); p.put(edge(r, 0, 1), riv[2]); village(p, 58, 164)
    for i in range(34):
        x = rnd(i, 1, 6) * 330 - 6; y = 172 + rnd(i, 2, 6) * 30 + max(0, x - 200) * .08; 8 < x < 112 and y < 190 or pine(p, x, y, 13 + rnd(i, 3, 6) * 9 + (y - 172) * .3, ('f0a07c', '6a4c7c', '4a3a6c'))
    for x, y, h in ((352, 196, 44), (366, 200, 58), (384, 198, 40), (398, 202, 52), (460, 200, 62), (474, 204, 48), (440, 200, 36), (226, 200, 34), (238, 204, 44), (128, 204, 46), (142, 207, 34)): pine(p, x, y, h, ('ffb880', '5c4070', '40305e'))
    return p
GROUND = [(0, 209), (60, 208), (130, 209), (210, 207), (290, 208), (370, 205), (430, 200), (480, 196)]
def rock(p, x, y, rx, ry, R, seed=0):
    m = fill([(x - rx, y), (x - rx * .7, y - ry * (.7 + .3 * rnd(seed, 1))), (x - rx * .1, y - ry * (1.1 + .3 * rnd(seed, 2))), (x + rx * .6, y - ry * (.8 + .3 * rnd(seed, 3))), (x + rx, y - ry * .1), (x + rx * .8, y + 1, 1), (x - rx * .9, y + 1, 1)]); p.ink(m, R[3])
    for a, b in m: u, v = (a - x) / rx, (y - b) / ry; p.px[a, b] = R[max(0, min(5, math.floor(3.4 - u * 1.5 - v * .7 + (noise(a / 4, b / 3, seed) - .5) * 1.6)))]
    p.put({q for q in edge(m, 1, 0) | edge(m, 0, -1) if q[0] > x - rx * .3}, R[0]); return m
def path():
    """The road up: trodden earth, stones put along it by people who came after others."""
    p = Pic(); P = C['path']; ys = heights(GROUND); a = under(GROUND)
    for x, y in a: d = y - ys.get(x, 208); p.px[x, y] = P[max(0, min(7, math.floor((.2 if d < 1 else 1.1 + d * .13 - .9 * (abs(d - 8 - 2 * noise(x / 40, 1, 5)) < 2.6 + 1.6 * noise(x / 17, 2, 6))) + (noise(x / 15, y / 2.2, 9) - .5) * 1.25)))]
    p.runs(a, 4)
    for i in range(34):
        x = rnd(i, 1, 2) * 480; y = ys.get(int(x), 206) + (4 if i % 3 else 15) + rnd(i, 2, 2) ** 1.4 * 30; w = 2 + rnd(i, 3, 2) * 4 * (.6 + (y - 206) * .03); s = oval(x, y, w, w * .55); p.put(shift(s, -2, 1), P[6 if y > 222 else 5], a); p.put(s, P[3]); p.put(edge(s, 0, -1) | edge(s, 1, 0), P[1 if y < 228 else 2])
    for i in range(30):  # dry grass, where nobody treads
        x = rnd(i, 5, 2) * 480; y = ys.get(int(x), 206) + 1 + (rnd(i, 6, 2) > .6) * 12
        for k in range(-2, 3): p.put(stroke([(x + k, y), (x + k * 1.6 - 1, y - 3 - rnd(i, k, 3) * 4)]), C['grass'][1 if k > 0 else 3])
    for x, r, h in ((10, 9, 8), (24, 6, 5), (344, 7, 6), (438, 12, 11), (456, 8, 7), (474, 13, 14)): rock(p, x, ys.get(x, 205) + 3, r, h, P, x)
    # a cairn: a stone each, for luck; and what the weather has left of a flag
    x, y = 398, 206
    for k, (r, h) in enumerate(((13, 8), (10.6, 7), (8.4, 6), (6, 5), (4, 4))): rock(p, x + (-1) ** k, y - k * 5.4, r, h, P, k + 40)
    p.put(box(x, y - 50, 2, 24), P[5]); p.put(box(x + 1, y - 50, 1, 24), P[0]); f = p.part(poly((x, y - 50), (x - 7, y - 48), (x - 13, y - 49), (x - 10, y - 45), (x - 14, y - 41), (x - 6, y - 41), (x, y - 42)), 'b8485a'); p.put({q for q in f if q[1] > y - 45}, '8a3450'); p.put(edge(f, 0, -1), 'ffb070'); return p
def blades(p, line, n, tall, D):
    ys = heights(line)
    for i in range(n):
        x = rnd(i, 1, 8) * 480; y = ys.get(int(x), 250) + 3; h = tall * (.4 + .8 * rnd(i, 2, 8)); b = brush([(x, y), (x - 1 - h * .1, y - h * .6), (x - 3 - h * .34, y - h)], 2.2, 1.7, .8); p.put(b, D[3] if i % 3 else D[2]); i % 4 == 0 and p.put(edge(b, 1, 0), D[0] if i % 8 else D[1])
def fore():
    """What is nearest is nearly night already."""
    p = Pic(); D = ('ffb070', 'a85a60', '3a2646', '241a36'); line = [(0, 222), (30, 230), (70, 246), (130, 254), (230, 258), (330, 254), (400, 244), (446, 230), (480, 218)]; a = under(line); p.put(a, D[3]); p.put({q for q in a if noise(q[0] / 9, q[1] / 3, 5) > .62}, D[2]); blades(p, line, 170, 17, D); return p
SPEED = 23  # pixels a second, uphill, with a stew
WHO = {'maren': (81, 26, .5), 'morvax': (141, 31.4, .48), 'tam': (201, 23.8, .5), 'oskar': (265, 40.4, .42), 'liane': (332, 40, .42)}  # where, how long their legs, how long a step
def three():
    sheets = []; os.makedirs(HERE + '/3', exist_ok=True); T = 4.35
    for n, (x, l, step) in WHO.items():
        k = 8; f = [FIVE[n](i / k, step) for i in range(k)]; save(sheet(f), f'{HERE}/3/{n}.png'); d = SPEED * T / 2; at = (x - 60, 210 - 134); sheets.append({'file': n + '.png', 'frames': k, 'fps': round(k * SPEED / (2 * l * step), 2), 'at': list(at), 'path': [[round(at[0] - d), at[1], 0], [round(at[0] + d), at[1], T]], 'depth': .8, 'over': 3})
    leave(3, [(sky(), .03), (far(), .1), (valley(), .34), (path(), .8), (fore(), 1)], {'camera': [[2, 18, 0], [50, 13, T]], 'sheets': sheets, 'lights': []})
if __name__ == '__main__': three()
