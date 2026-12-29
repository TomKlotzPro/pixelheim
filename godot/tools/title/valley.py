"""The valley: Pixelheim in its wall, the river that goes round it to the sea, its bridge, fields and woods."""
from paint import *
LAMPS, SMOKE = [], []

def ribbon(pts, k=24):
    """A band through (x, y, width) points."""
    path = curve([q[:2] for q in pts], False, k)
    def draw(d, at, S):
        for i, q in enumerate(path):
            j = min(i // k, len(pts) - 2); t = i / k - j; r = (pts[j][2] * (1 - t) + pts[j + 1][2] * t) * S / 2; x, y = at(*q); d.ellipse((x - r, y - r * .8, x + r, y + r * .8), fill=255)
    return raster(path, max(q[2] for q in pts), draw)

# ---------------------------------------------------------------- what grows
def crown(p, x, y, r, t, seed, cols=TREE, up=1.0, on=None, calm=False):
    """A tree from above its foot at (x, y): heaps of leaves, each lit on the side of the sun. `t` its middle tone."""
    n = len(cols) - 1; T = lambda k: cols[max(0, min(n, t + k))]; heaps = [(-.1, -1.5, .62), (.5, -1.2, .56), (-.62, -1.05, .56), (.12, -.85, .66), (.66, -.62, .46), (-.4, -.52, .52)]; j = lambda i, k: (rnd(i, seed, k) - .5) * .22
    puffs = [(x + (a + j(i, 1)) * r, y + (b + j(i, 2)) * r * up, c * r) for i, (a, b, c) in enumerate(heaps)]; m = {q for a, b, c in puffs for q in oval(a, b, c, c * .94)}
    m |= {q for a, b in m for q, k in (((a, b - 1), .56), ((a - 1, b), .7), ((a + 1, b), .7)) if q not in m and rnd(*q, seed) > k}; p.put(m, T(1), on)  # leaves, not a ball
    for a, b, c in puffs:
        p.put(oval(a - c * (.08 if calm else .16), b - c * (.1 if calm else .16), c * (.88 if calm else .8), c * (.8 if calm else .72)), T(0), on)
        if calm and b > y - r * 1.15: continue
        if b < y - r * .8 * up or r > 5 and a < x: p.put(oval(a - c * .34, b - c * .36, c * .5, c * .4), T(-1), on)
    if calm: p.put({(a, b) for a, b in m if (a - 1, b - 1) not in m and b < y - r * .9 and a < x + r * .5 and noise(a / 3, b / 3, seed) > .3}, T(-1), on)  # the sun has gone round behind: only their left shoulders hold it
    if calm: p.put({(a, b) for a, b in m if a - x + (b - y + r) * .9 > r * .9 + 1.4 * math.sin(a * 1.3) + 1.2 * math.sin(b * 1.7)}, T(1), on)
    p.put({(a, b) for a, b in m if (a, b + 1) not in m or (a + 1, b) not in m and b > y - r}, T(2), on); p.tidy({q for q in m if on is None or q in on}); return m
def fir(p, x, y, h, t, cols=TREE):
    for j in range(h):
        w = (j % 4 + 1) * .5 + j * .24; m = {(i, y - h + j) for i in range(round(x - w), round(x + w) + 1)}; p.put(m, cols[min(6, t + 1)]); p.put({q for q in m if q[0] < x - w * .2}, cols[t]); p.put({min(m)}, cols[max(0, t - 1)])
def poplar(p, x, y, h, t): m = oval(x, y - h * .46, 2.1, h * .46) | {(round(x), round(y - h)), (round(x), round(y - h) - 1)}; p.put(m, TREE[t]); p.put({q for q in m if q[0] >= x}, TREE[t + 1]); p.put({q for q in m if (q[0] - 1, q[1]) not in m and q[1] < y - h * .3}, TREE[max(0, t - 2)])
def shade(p, x, y, w, h, on):
    """The long shadow of the evening, down and to the right."""
    dark = {**{FIELD[i]: FIELD[min(6, i + 2)] for i in range(7)}, EARTH[0]: EARTH[2], EARTH[1]: EARTH[2]}
    for i in range(w):
        for j in range(h):
            q = (round(x + i), round(y + i * .22 + j))
            if q in on and p.px.get(q) in dark and not (i > w - 3 and j): p.px[q] = dark[p.px[q]]

# ---------------------------------------------------------------- what is built
def lamp(x, y, kind='w'): LAMPS.append((x, y, kind))
def pane(p, x, y, on=True):
    p.put({(x, y), (x, y + 1)}, WALL[4])
    if on: lamp(x, y)
def house(p, x, y, w, wall, roof, cols, win=(), door=None, chim=None, g=4, beams=False, near_light=False):
    """A steep roof, its gable to the evening sun on the left, its long side to us. (x, y): the foot of its left corner. `win`: columns with a window."""
    A = WGLOW if near_light else WALL; G = WGLOW if near_light == 2 else WALL  # its gable looks at the square only from the square's right
    for j in range(wall): p.put(box(x, y - j, g, 1), G[0]); p.put(box(x + g, y - j, w - g, 1), A[2 if j == wall - 1 else 1])
    p.put(box(x + w - 1, y - wall + 1, 1, wall), A[2]); p.put(box(x, y, w, 1), WALL[3])
    if beams: p.put(box(x + g, y - wall + 1, 1, wall) | box(x + g + (w - g) // 2, y - wall + 1, 1, wall), WALL[3])
    for j in range(roof):
        k = g / 2 * j / max(1, roof - 1); a, b, yy = x + g - k, x + w - k, y - wall - j; p.put({(i, yy) for i in range(round(x + k), round(a))}, G[0]); row = {(i, yy) for i in range(round(a), round(b) + 1)}
        p.put(row, cols[3 if j == 0 else 0 if j == roof - 1 else 2 if j == 1 else 1]); p.put({q for q in row if j > 1 and (q[0] * 3 + j * 5) % 7 == 0 and j < roof - 1}, cols[2]); p.put({(round(b), yy)}, cols[2 if j else 3]); p.put({(round(a), yy)}, cols[0] if j else cols[3])
    for c in win: pane(p, x + c, y - wall + 2)
    if door is not None: p.put(box(x + door, y - 2, 2, 3), WALL[4])
    if chim is not None: c = (x + chim, y - wall - roof - 1); p.put(box(c[0], c[1], 2, 4), STONE[2]); p.put(box(c[0], c[1], 1, 4), STONE[1]); p.put({c, (c[0] + 1, c[1])}, STONE[3]); SMOKE.append((c[0], c[1] - 1))
def dormer(p, x, y, cols):
    p.put({(x - 1, y - 1), (x, y - 1)}, cols[0]); p.put({(x + 1, y - 1)}, cols[3]); p.put({(x - 1, y), (x - 1, y + 1)}, WALL[0]); p.put({(x + 1, y), (x + 1, y + 1)}, WALL[2]); pane(p, x, y)
def gabled(p, x, y, w, wall, roof, cols, win=(), door=None, deep=5, high=None, near_light=False):
    """The same, its gable to us: one side of the roof alight, the other already dark."""
    A = WGLOW if near_light else WALL; c = (w - 1) / 2; h = lambda i: round((roof + 1) * (1 - abs(i - c) / (c + 1.3)))
    for e in range(deep, -1, -1):
        for i in range(-1, w + 1):
            left = i < c; yy = y - wall - h(i) - e; p.put({(x + i, yy), (x + i, yy + 1)}, cols[(0 if e == deep or e == 0 else 1) if left else (3 if e == 0 else 2)])
    for i in range(w):
        p.put(box(x + i, y - wall - h(i) + 2, 1, wall + h(i) - 1), A[1]); p.put({(x + i, y)}, WALL[3])
    p.put(box(x, y - wall + 1, 1, wall - 1), A[0]); p.put(box(x + w - 1, y - wall + 1, 1, wall - 1), A[2])
    for i in win: pane(p, x + i, y - wall + 2)
    if high is not None: pane(p, x + round(c), y - wall - high)
    if door is not None: p.put(box(x + door, y - 2, 2, 3), WALL[4])
def turret(p, x, y, w, h, cap, cols, flag=False):
    """A round tower of the wall, a cone on it."""
    for i in range(w): p.put(box(x + i, y - h + 1, 1, h), STONE[(0, 1, 1, 2, 3, 3)[min(5, i * 6 // w)]])
    p.put(box(x, y - h + 1, w, 1), STONE[3]); p.put(box(x, y - h + 3, max(1, w // 2), 1), STONE[0]); c = x + (w - 1) / 2
    for j in range(cap):
        r = (w / 2 + .8) * (j + 1) / cap; row = {(i, y - h - cap + 1 + j) for i in range(round(c - r), round(c + r) + 1)}; p.put(row, cols[1]); p.put({q for q in row if q[0] > c + r * .15}, cols[2]); p.put({min(row)}, cols[0]); p.put({max(row)}, cols[3])
    p.put({(round(c), y - h // 2), (round(c), y - h // 2 + 1)}, STONE[4])
    if flag: t = y - h - cap; p.put(box(round(c), t - 3, 1, 4), STONE[4]); p.put({(round(c) - 1, t - 3), (round(c) - 2, t - 3), (round(c) - 3, t - 2), (round(c) - 1, t - 2), (round(c) - 2, t - 2)}, SCARF[1])

C, R = (284, 199), (53, 19)  # the ring of the wall
def ring(x, k=1): return C[1] + k * R[1] * math.sqrt(max(0, 1 - ((x + .5 - C[0]) / R[0]) ** 2))
def rampart(p, x0, x1, back=False):
    for x in range(x0, x1):
        y = round(ring(x, -1 if back else 1)); t = (x - C[0] + R[0]) / (2 * R[0]); h = 4 if back else 7
        for j in range(h): p.put({(x, y - j)}, STONE[2 if back else min(3, int(.7 + t * 2.3 + (j == 0) + (noise(x / 2.4, (y - j) / 1.2, 5) > .72)))])
        p.put({(x, y - h)}, STONE[0 if t < .55 or back else 1]);
        if x % 4 < 2: p.put({(x, y - h - 1)}, STONE[1 if back else min(3, int(1 + t * 2))])
        if not back: p.put({(x, y + 1)}, FIELD[5])
def scaffold(p, x, y, w, h):
    """Poles on either side of what the masons are at, planks across, and the jib that lifts their stone."""
    for a in (x - 2, x + w + 1): p.put(box(a, y - h - 4, 1, h + 5), WOOD[2])
    for j in range(5, h + 4, 7): p.put(box(x - 3, y - j, w + 6, 1), WOOD[1]); p.put(box(x - 2, y - j + 1, w + 4, 1), WOOD[3], p.px.keys())
    p.put(stroke([(x + w + 1, y - h - 4), (x + w + 7, y - h - 9)]), WOOD[2]); p.put(box(x + w + 7, y - h - 9, 1, 6), WOOD[3]); p.put(box(x + w + 6, y - h - 3, 3, 2), STONE[0])
def bell_tower(p, x, y, h=31):
    """The thing you find the town by. Under 31 the masons are still at it, `h` high so far."""
    w = 11
    for i in range(w): p.put(box(x + i, y - h + 1, 1, h), WALL[0 if i < 3 else 1 if i < 7 else 2])
    p.put(box(x + w - 1, y - h + 1, 1, h), WALL[3]); p.put(box(x - 1, y - h, w + 2, 1), STONE[3]); p.put(box(x, y - h + 1, 5, 1), STONE[1])
    for j in (12, 22):
        if j < h: p.put(box(x, y - j, w, 1), STONE[2]); p.put(box(x, y - j, 4, 1), WALL[0])
    for i, j in ((3, 17), (7, 9), (4, 5)):
        if j < h - 2: pane(p, x + i, y - j)
    if h < 31: return scaffold(p, x, y, w, h)
    p.put(box(x + 4, y - 27, 4, 4), STONE[1]); p.put({(x + 5, y - 26), (x + 6, y - 26), (x + 5, y - 25), (x + 6, y - 25)}, WALL[0]); p.put({(x + 5, y - 26), (x + 6, y - 25)}, WALL[4])  # the clock
    b = y - h - 1
    for i in range(w): p.put(box(x + i, b - 8, 1, 9), WALL[0 if i < 2 else 1 if i < 7 else 2])
    for i in (2, 6): p.put(box(x + i, b - 6, 3, 6), WALL[4]); p.put({(x + i + 1, b - 7)}, WALL[4])
    p.put({(x + 3, b - 4), (x + 3, b - 3), (x + 2, b - 2), (x + 3, b - 2), (x + 4, b - 2)}, FLOWER[1]); lamp(x + 7, b - 4); p.put(box(x - 1, b - 9, w + 2, 1), STONE[3])
    for j in range(17):
        r = 6.4 * ((j + 1) / 17) ** 1.25; c = x + 5; row = {(i, b - 26 + j) for i in range(round(c - r), round(c + r) + 1)}; p.put(row, SLATE[1]); p.put({q for q in row if q[0] > c}, SLATE[2]); p.put({min(row)}, SLATE[0]); p.put({max(row)}, SLATE[3])
        if j % 4 == 3: p.put({q for q in row if (q[0] + j) % 3 == 0}, SLATE[2])
    p.put(box(x + 5, b - 30, 1, 4), STONE[3]); p.put({(x + 4, b - 30), (x + 3, b - 31), (x + 5, b - 31), (x + 6, b - 30)}, FLOWER[1])

def valley(age=4):
    """`age`: how far the place has come since the fire, the title's 4 (tools/ledgers/halls.py paints the five)."""
    p = Layer(); LAMPS.clear(); SMOKE.clear()
    far = under([(196, 216), (203, 204), (204, 190), (211, 178), (207, 169), (216, 164), (232, 162), (258, 163), (300, 162), (350, 164), (400, 162), (450, 163), (500, 160), (560, 162)], 196, W, H); land = far | under([(0, 226), (40, 221), (90, 218), (140, 217), (176, 214), (200, 208)], 0, 202, H)
    p.tone(land, FIELD, lambda x, y: .5 + max(0, y - 162) * .042 + max(0, 230 - x) * .008 + (noise(x / 26, y / 3.4, 9) - .5) * 1.7); p.runs(land, 7)
    # fields: strips of hay and plough, hedges between
    for pts, a, b, s in (([(238, 170), (262, 165), (282, 167), (268, 176), (246, 180)], 1, 0, .25), ([(268, 165), (304, 164), (316, 169), (286, 172)], 2, 1, .1), ([(310, 164), (346, 165), (356, 172), (322, 172)], 0, 1, -.1), ([(350, 165), (392, 164), (404, 171), (364, 173)], 2, 3, .12),
                         ([(330, 175), (352, 175), (364, 182), (344, 188)], 1, 2, -.5), ([(360, 176), (400, 174), (414, 181), (374, 185)], 0, 1, .16), ([(398, 165), (440, 164), (456, 172), (410, 172)], 1, 0, .06), ([(408, 175), (452, 174), (470, 181), (424, 184)], 3, 2, .1),
                         ([(356, 198), (392, 193), (412, 199), (404, 208), (364, 210)], 1, 0, .2), ([(370, 214), (416, 206), (440, 214), (430, 226), (384, 228)], 2, 1, -.16)):
        m = fill([(*q, 1) for q in pts]); p.put(m, FIELD[a]); p.put({q for q in m if (q[1] * 2 + round(q[0] * s)) % 6 < 2}, FIELD[b]); edge = {q for q in m if (q[0], q[1] + 1) not in m}; p.put({(x, y + 1) for x, y in edge}, FIELD[4])
        for x, y in sorted(edge):
            if noise(x / 2, y, 3) > .55 and x % 3 == 0: p.put({(x, y), (x + 1, y), (x, y - 1), (x + 1, y - 1)}, TREE[2]); p.put({(x, y - 1)}, TREE[1])
    # the five roads
    for r in ([(262, 184, 2), (250, 176, 1.6), (256, 168, 1.3), (264, 162, 1)], [(318, 186, 2), (342, 182, 1.6), (360, 174, 1.4), (384, 168, 1.2), (392, 161, 1)], [(360, 174, 1.4), (404, 178, 1.4), (440, 172, 1.2), (470, 160, 1)]): p.put(ribbon(r) | stroke([q[:2] for q in r]), EARTH[0], land)
    # the river: down from the mountains, once round the town, out to sea
    rv = ribbon([(470, 176, 2), (436, 184, 3), (404, 188, 4), (372, 191, 6), (355, 197, 9), (350, 208, 11), (345, 220, 12), (326, 231, 11), (290, 238, 11), (256, 235, 11), (230, 226, 10), (213, 213, 9), (207, 200, 8), (214, 189, 7), (220, 180, 7), (212, 172, 8), (198, 167, 9), (188, 164, 10)]) & land
    p.put({(x, y + 1) for x, y in rv} | {(x - 1, y) for x, y in rv}, FIELD[1], land); p.put({(x, y - 1) for x, y in rv}, FIELD[5], land)
    p.tone(rv, RIVER, lambda x, y: .5 + max(0, y - 172) * .026 + max(0, x - 214) * .008 + (noise(x / 9, y / 1.4, 3) - .5) * 1.9); p.runs(rv, 3); p.put({q for q in rv if (q[0], q[1] - 1) in land - rv and q[0] > 212}, RIVER[5])
    for x, y in rv:
        v = noise(x / 4, y / 1.1, 21) - abs(x + .5 - SUN[0]) / 15
        if (x, y - 1) in rv and v > .22: p.px[x, y] = GLINT[0 if v > .44 else 1]
    for x, y, n in ((343, 215, 6), (331, 224, 5), (292, 233, 5), (256, 230, 4), (318, 229, 4)):  # lamps, twice: once in the water
        if not age and x != 292: continue  # but only the one fire, in the ashes
        for i in range(n): w = 2 + int(3 * rnd(x, i)); p.put({(x - w // 2 + j + int(rnd(i, x) * 2), y + i * 2) for j in range(w)}, WARMW[0 if i < 2 else 1], rv)
    # the road up to us, over the bridge
    p.put(ribbon([(356, 212, 3), (368, 217, 4), (378, 224, 5), (372, 234, 6), (352, 243, 8), (360, 256, 10)]), EARTH[1], land); p.put(ribbon([(356, 211, 1.4), (368, 216, 2), (378, 223, 2.4), (371, 233, 3), (351, 242, 4), (358, 256, 5)]), EARTH[0], land)
    # woods: behind the town, and dark and quiet at the left
    for i in range(46):
        x, y = 412 + rnd(i, 1) * 160, 176 + i * 1.25; crown(p, x, y + 6, 4 + rnd(i, 3) * 2.6 + i * .04, min(5, 2 + i // 16), i) if i % 3 else fir(p, round(x), round(y + 7), 11 + i // 6, min(5, 3 + i // 20))
    for i in range(58): x = (i * 61 + rnd(i, 11) * 30) % 218 - 5; y = 228 + i * .66 - (x - 100) * .02; p.put(box(round(x) - 1, round(y) - 1, 2, 4), TREE[6], land); crown(p, x, y, (5.4 + 3.4 * rnd(i, 13)) * (1 + i * .006), 3 if i < 20 else 4, i + 50, on=land, calm=True)
    for x, y, h in ((78, 264, 21), (71, 266, 16), (131, 261, 19), (138, 262, 14), (172, 259, 15), (206, 252, 18), (213, 253, 13)): fir(p, x, y, h, 4)  # and in front, so that one sees it is a wood
    for x, y, r, t in ((236, 178, 3, 2), (243, 183, 3.4, 2), (229, 172, 2.4, 2), (346, 172, 2.6, 2), (396, 186, 3, 2), (402, 189, 3.4, 2), (226, 206, 3.6, 2), (221, 213, 3, 3), (360, 196, 3.4, 2), (232, 240, 4.6, 3), (242, 244, 5, 3), (222, 240, 5, 3), (300, 248, 4.4, 3), (312, 247, 5, 3), (388, 200, 3, 2), (418, 202, 4, 3)): shade(p, x, y - 1, int(r * 4), 2, land - rv); crown(p, x, y, r, t, int(x))
    for x, y, h in ((355, 190, 11), (361, 189, 12), (368, 188, 11), (386, 187, 10), (446, 180, 9), (452, 179, 9)): shade(p, x + 1, y - 1, h + 6, 1, land - rv); poplar(p, x, y, h, 2)
    farm = lambda x, y: (house(p, x, y, 8, 3, 4, ROOF, (5,), g=3), shade(p, x + 8, y - 1, 7, 2, land - rv)); age > 1 and farm(378, 181); farm(424, 171)
    town(p, age); mist = {FIELD[i + 1]: MIST[i] for i in range(3)}
    LAMPS[:] = [l for l in LAMPS if l[2] != 'w' or p.px[l[0], l[1]] == p.px[l[0], l[1] + 1] == WALL[4]]  # only the windows one can see
    SMOKE[:] = [q for q in SMOKE if p.px[q[0], q[1] + 1] == STONE[3]]
    for x, y in land:
        if 163 < y < 236 and noise(x / 34, y / 2.2, 77) > (.6 if age == 4 else .78) and p.px[x, y] in mist: p.px[x, y] = mist[p.px[x, y]]
    return p

def stall(p, x, y, c):
    p.put({(x, y - 1), (x, y - 2), (x + 6, y - 1), (x + 6, y - 2)}, WOOD[3]); p.put(box(x, y - 1, 7, 2), WOOD[2]); p.put({(x + i, y - 2) for i in (1, 2, 4)}, FLOWER[1]); p.put({(x + 3, y - 2), (x + 5, y - 2)}, FLOWER[2])
    for i in range(8): p.put({(x - 1 + i, y - 4), (x - 1 + i, y - 5)}, c if i % 2 else WALL[0]); p.put({(x - 1 + i, y - 3)}, WALL[2] if i % 2 == 0 else c)
def folk(p, x, y, coat): p.put({(x, y - 3)}, WGLOW[0]); p.put({(x, y - 2), (x, y - 1), (x + 1, y - 1)}, coat); p.put({(x, y)}, INKC[0])
def sheep(p, x, y): p.put({(x, y), (x + 1, y), (x + 2, y), (x, y - 1), (x + 1, y - 1), (x + 2, y - 1)}, WALL[0]); p.put({(x + 2, y)}, WALL[2]); p.put({(x - 1, y - 1)}, INKC[0]); p.put({(x + 3, y + 1), (x + 4, y + 1), (x + 2, y + 1), (x + 1, y + 1)}, FIELD[5])

def ruin(p, x, y, w, n):
    """What the fire left of a house: one gable with its window, the hearth and its chimney, a low wall between, and a few coals."""
    side = n % 2; high = lambda i: (4 + (6 - abs(i - 3) * 2 if i < 6 else 0) - (rnd(i, n) > .7)) if i < 6 else 2 + (rnd(i, n) > .5) if i < w - 1 else 4
    p.put(box(x - 1, y, w + 3, 2), FIELD[5])
    for i in range(w):
        a = x + (w - 1 - i if side else i); h = high(i); p.put(box(a, y - h + 1, 1, h), WALL[(1 if side else 0) if i < 3 else 1 if i < 6 else 2]); p.put({(a, y - h)}, WALL[4])
    a = x + (w - 4 if side else 3); p.put(box(a, y - 4, 1, 2), WALL[4]); c = x + (1 if side else w - 5); h = 9 + n % 4
    for i in range(3): p.put(box(c + i, y - h + 1, 1, h), STONE[1 + i])
    p.put(box(c - 1, y - h, 5, 1), STONE[3]); p.put(stroke([(x + w * .3, y - 5, 1), (x + w * .8, y - 1, 1)]), WALL[4])
    m = x + w // 2; p.put({(m, y), (m + 1, y)}, LAVA[1]); p.put({(m + 2, y), (m - 1, y), (m + 1, y - 1)}, LAVA[2]); SMOKE.append((c + 1, y - h - 1))
def tent(p, x, y, w, side):
    """Canvas over a pole: its open end lit by the fire (`side` 1: at its right), its long side running off into the dark."""
    k = w * .6; a, c = (x + w - k, x + w) if side > 0 else (x, x + k); m = (a + c) / 2; h = round(k * 1.02); back = m - side * (w - k)
    p.put(poly((m, y - h), (back, y - h + 1), (back - side * k * .42, y), (m - side * k * .5, y + 1)), WALL[2]); p.put(stroke([(m, y - h, 1), (back, y - h + 1, 1)]), WALL[1])
    p.put(poly((m, y - h), (c + .6, y + 1), (a - .6, y + 1)), WGLOW[0]); p.put(poly((m, y - h), (a - .6 if side > 0 else c + .6, y + 1), (m, y + 1)), WGLOW[1]); p.put(poly((m, y - h * .62), (m + 1.7, y + 1), (m - 1.7, y + 1)), WALL[4]); p.put({(math.floor(m), y - h - 1)}, WOOD[1])

def broken(p, draw):
    """The wall `draw` puts up, as the fire left it: stretches of it down, their stones gone from the top."""
    was = dict(p.px); draw(); rows = {}
    for (x, y), c in p.px.items():
        if was.get((x, y)) != c: rows.setdefault(x, []).append(y)
    for x, ys in rows.items():
        for y in sorted(ys)[:max(0, round((noise(x / 6, 3, 78) - .4) * 15))]: p.px[x, y] = was[x, y]
def camp(p):
    """The first nights: tents round one fire, and everybody who stayed."""
    for a, b, c in ((14, 5.6, 2), (10, 4, 1), (6, 2.4, 0)): p.put(oval(281.5, 205.6, a, b), POOL[c])
    tent(p, 257, 205, 15, 1); tent(p, 291, 206, 15, -1); tent(p, 268, 198, 12, 1)
    p.put(box(279, 207, 5, 1), INKC[0]); p.put(box(280, 204, 3, 3) | {(281, 203), (282, 203), (281, 202)}, LAVA[1]); p.put({(281, 206), (281, 205), (280, 206), (282, 206)}, LAVA[0]); lamp(281, 204, 'f')
    for x, y, c in ((274, 206, SCARF[1]), (276, 209, SLATE[3]), (287, 209, FLOWER[3]), (289, 206, CAT[1])): folk(p, x, y, c)

def town(p, age=4):
    """Every house put down by hand, every window somebody's; `age`: only what stands by then."""
    inside = {(x, y) for x in range(C[0] - R[0], C[0] + R[0]) for y in range(170, 222) if ring(x, -1) <= y <= ring(x)}
    def plot(since, what, x, y, w, *a, top=None, **k):
        """A house from the age it goes up; before that nothing, or what the fire left of it."""
        if age >= since: what(p, x, y, w, *a, **k); top and dormer(p, *top)
        elif age == 0 and since < 3: ruin(p, x, y, w, x)
    wall = lambda *a: rampart(p, *a) if age else broken(p, lambda: rampart(p, *a))
    wall(C[0] - R[0] + 6, C[0] + R[0] - 6, True); p.put(inside, EARTH[2])
    if 0 < age < 3: p.tone(inside, FIELD, lambda x, y: 2.6 + (noise(x / 7, y / 2.4, 15) - .5) * 1.8)  # gardens, where nobody has built yet
    sq = oval(281, 204, 20, 7.6); floor = POOL if age > 1 else EARTH; p.put(sq, floor[1]); p.put(oval(280, 203.4, 12, 4), floor[0]); p.put({q for q in sq if (q[0], q[1] - 1) not in sq or (q[0] - 1, q[1]) not in sq}, floor[2]); p.put({(x, y) for x, y in sq if (x + y * 3) % 11 == 0 and p.px[x, y] == floor[1]}, floor[2])
    keep = lambda x, y, w, h, cap, cols, flag=False: turret(p, x, y, w, h if age else h - 4 - x % 3, cap if age else 0, cols, flag and age > 3)
    keep(257, 186, 7, 12, 7, SLATE); keep(309, 186, 7, 12, 7, SLATE)
    plot(3, house, 246, 188, 12, 4, 6, ROOF, (), g=4, top=(253, 181, ROOF)); plot(2, gabled, 262, 188, 10, 4, 6, SLATE, (2, 7), deep=3, high=2); plot(1, house, 273, 189, 13, 4, 6, ROOF, (6, 9), chim=8); plot(4, house, 298, 188, 12, 4, 6, ROOF, (), chim=8, top=(304, 181, ROOF)); plot(3, gabled, 312, 190, 10, 4, 6, SLATE, (2, 7), deep=3, high=2)
    if age: crown(p, 262, 197, 3.6, 2, 5); crown(p, 268, 196, 3, 2, 6)
    plot(2, gabled, 235, 199, 11, 5, 7, ROOF, (2, 8), deep=4, high=2); plot(1, house, 247, 195, 13, 5, 7, SLATE, (6, 10), chim=8, near_light=1)
    if age > 1: stall(p, 266, 201, FLOWER[2]); stall(p, 275, 199, SLATE[1])
    if age: bell_tower(p, 285, 197, (0, 9, 17, 26, 31)[age])
    else: ruin(p, 285, 197, 11, 5)
    plot(3, house, 325, 198, 10, 4, 6, SLATE, (6,), g=3); plot(1, house, 299, 197, 14, 5, 7, SLATE, (6, 11), chim=10, near_light=1, top=(307, 188, SLATE)); plot(3, gabled, 314, 200, 10, 5, 7, ROOF, (2, 7), deep=4, high=2)
    plot(1, house, 246, 206, 15, 5, 7, ROOF, (6, 9, 12), chim=10, near_light=1); plot(1, gabled, 302, 208, 13, 6, 8, ROOF, (2, 10), door=5, deep=4, high=2, near_light=2)
    if age > 2: p.put(oval(281, 205, 4.6, 2), STONE[1]); p.put(oval(281, 204.6, 3.2, 1.1), RIVER[2]); p.put(box(280, 200, 2, 4), STONE[2]); p.put({(280, 200), (279, 201), (282, 201)}, RIVER[0])
    elif age: p.put(oval(281, 204.6, 3, 1.6), STONE[1]); p.put(oval(281, 204.2, 1.8, .8), RIVER[5]); p.put(box(278, 201, 1, 3) | box(283, 201, 1, 3), WOOD[3]); p.put(box(278, 200, 6, 1), WOOD[1])  # a well, before there is a fountain
    else: camp(p)
    for x, y, c in ((270, 206, SCARF[1]), (274, 205, SLATE[2]), (287, 203, CAT[1]), (292, 206, SLATE[3]), (277, 208, FLOWER[3]), (288, 208, SCARF[2]))[:age + 2 if age else 0]: folk(p, x, y, c)
    for x, y, since in ((264, 205, 2), (272, 209, 3), (290, 209, 4), (298, 204, 2), (281, 199, 3)):
        if age < since: continue
        p.put(box(x, y - 6, 1, 7), INKC[0]); p.put({(x - 1, y - 7), (x, y - 7), (x + 1, y - 7), (x, y - 8)}, INKC[0]); p.put({(x, y - 6), (x - 1, y - 6), (x + 1, y - 6)}, POOL[0]); lamp(x, y - 6, 'l')
    wall(C[0] - R[0], C[0] + R[0]); keep(228, 206, 8, 15, 9, ROOF); keep(253, 218, 8, 13, 8, ROOF, True); keep(293, 220, 8, 13, 8, ROOF)
    # the gate, and the bridge from it
    for i in range(12): p.put(box(322 + i, 200, 1, 15), STONE[1 if i < 4 else 2 if i < 9 else 3])
    p.put({(322 + i, 199) for i in range(12) if i % 4 < 2}, STONE[1]); p.put(box(325, 207, 6, 8) | box(326, 206, 4, 1), WALL[4]); p.put(box(326, 212, 4, 3), POOL[1]); p.put(box(322, 203, 12, 1), STONE[3]); age > 1 and lamp(324, 208, 'l')
    keep(316, 216, 7, 15, 7, ROOF, True); keep(333, 215, 7, 15, 7, ROOF)
    deck = lambda x: 213 - round(3 * math.sin(max(0, min(1, (x - 338) / 22)) * math.pi))
    for x in range(338, 362):
        y = deck(x); p.put({(x, y - 2)}, STONE[1]); p.put({(x, y - 3)}, STONE[0]); p.put(box(x, y - 1, 1, 2), EARTH[0]); p.put({(x, y + 1)}, STONE[0]); p.put({(x, y + 2)}, STONE[1]); p.put(box(x, y + 3, 1, 219 - y), STONE[2 if x < 356 else 3])
    for cx in (345, 354):
        a = {(x, y) for x in range(cx - 3, cx + 4) for y in range(212, 222) if ((x - cx) / 3.4) ** 2 + ((y - 218) / 4.4) ** 2 <= 1 or abs(x - cx) < 3.4 and y >= 218}; p.put(near(a) & box(330, 200, 40, 19), STONE[3]); p.put(a, RIVER[5]); p.put({q for q in a if q[1] > 218}, RIVER[4]); p.put({q for q in a if q[1] == 219}, RIVER[2])
    if age > 1: p.put(box(342, 204, 1, 7), INKC[0]); p.put({(341, 203), (342, 203), (343, 203), (342, 202)}, INKC[0]); p.put({(341, 204), (342, 204), (343, 204)}, POOL[0]); lamp(342, 204, 'l')
    for x, y in ((304, 226), (311, 228), (318, 225), (266, 227), (384, 212), (390, 215), (398, 211), (376, 199), (384, 197))[:age * 3]: sheep(p, x, y)
