"""Far away: the Ashen Mount and who sleeps on it, the snow behind; then the sea, the lighthouse, the keep and the mine."""
from paint import *
from sky import great_bank

def at(line, y):
    for (a, b), (c, d) in zip(line, line[1:]):
        if b <= y <= d: return a + (c - a) * (y - b) / max(1, d - b)
    return line[-1][0] if y > line[-1][1] else None
def pleats(p, m, spurs, cols, f, seed, light=1.3, dark=1.5, half=lambda x: .5, soft=lambda y: 1, wave=5):
    """A mountain: spurs run down it; each has a side to the light and a side away from it, a gully between two."""
    rows = {}; m = {(x, y) for x, y in m if 0 <= x < W and 0 <= y < H}
    for x, y in m: rows.setdefault(y, []).append(x)
    n = len(cols) - 1
    for y, xs in rows.items():
        s = sorted(v + (noise(i * 9, y / 5, seed) - .5) * wave for i, v in enumerate(at(l, y) for l in spurs) if v is not None)
        for x in xs:
            a = max((v for v in s if v <= x), default=None); b = min((v for v in s if v > x), default=None); wob = noise(x / 2.6, y / 8, seed + 3) - .5
            if a is None: k = -light
            elif b is None: k = dark
            else:
                t = (x - a) / (b - a); h = half(x) + wob * .4; k = dark * (1.2 if t < h * .5 else .7) if t < h else -light * (.6 if t < h + .25 else 1.1)
            p.px[x, y] = cols[max(0, min(n, math.floor(f(x, y) + k * soft(y) + wob * .9)))]
    p.tidy(m)

def snow(p, x, y, l, r, seed):
    """Far, so simple: one side in the light, one not, a crooked ridge between them."""
    line = lambda d, w: [(x + d * w * u, y + v + (noise(u * 9, v, seed + d) - .5) * 5 * (u > 0)) for u, v in ((0, 0), (.1, 5), (.22, 9), (.34, 16), (.5, 21), (.68, 29), (.84, 34), (1, 44))]
    m = {q for q in poly(*reversed(line(-1, l)), *line(1, r)[1:]) if q[1] < 162 and 0 <= q[0] < W}; ridge = [(x, y), (x + r * .05, y + 7), (x - 2, y + 14), (x + r * .14, y + 24), (x + r * .06, y + 34), (x + r * .2, 164)]
    for a, b in m:
        d = a - (at(ridge, b) or x) + (noise(a / 3, b / 2, seed) - .5) * 5; w = 1 + (b - y) * .34; hz = min(1, max(0, b - y - 20) / 16)
        k = (0 if d > -w * .8 or noise(a / 5, (b + a * .7) / 4, seed + 5) > .42 else 1) if d < 0 else (3 if d < w or noise(a / 5, (b - a * .7) / 4, seed + 6) > .5 else 2); p.px[a, b] = SNOW[min(4, max(0, round(k * (1 - hz * .5) + hz * .9)))]
    p.tidy(m)

def sleeper(p, rock):
    """In the hollow of its shoulder, somebody large and red, asleep: a back that could be a rock, a wing laid along it, a tail that hangs down the cliff."""
    top = lambda m: {q for q in m if (q[0], q[1] - 1) not in m}; foot = lambda m: {q for q in m if (q[0], q[1] + 1) not in m}
    lip = under([(338, 125), (346, 121), (354, 119.4), (363, 119), (374, 118.6), (384, 118), (394, 116), (402, 113)], 338, 402, 128) & rock  # the rock he lies on
    p.tone(lip, MOUNT, lambda x, y: 1.7 + (x - 340) * .026 + (y - 119) * .34 + (noise(x / 3, y / 2, 3) - .5) * 1.8); p.tidy(lip)
    b = fill([(353, 117, 1), (354, 111), (360, 106.6), (368, 105.6), (376, 102.6), (383, 103.6), (388, 109), (389, 119, 1)]); p.put(b, RED[2]); p.put({q for q in b if q[0] > 384 or q[1] > 116}, RED[3]); p.put(top(b), RED[1])
    p.put(stroke([(371, 118), (370.6, 113.4), (375, 110.4), (381, 111)]), RED[3], b)
    w = fill([(360, 110, 1), (361.6, 104), (365.6, 99.4, 1), (372, 100.6), (380, 101.4), (388, 100.6), (396, 97, 1), (391, 104.6), (384, 108.4, 1), (379, 109), (375, 112, 1), (370, 111), (366, 113, 1), (362.6, 111.4)])  # its tip stands out behind him
    p.put(near(w) & b, RED[3]); p.put(w, RED[1]); p.put({q for q in w if q[1] > 104.6 + (q[0] - 366) * .1}, RED[2])
    for q in ((393, 101), (384, 107.6), (375, 111.4)): p.put(stroke([(365.6, 100, 1), ((365.6 + q[0]) / 2, (100 + q[1]) / 2 - .8), (*q, 1)]), RED[3], w)
    p.put(top(w), RED[0]); p.put(stroke([(365.4, 99.6, 1), (362, 104), (360.4, 109, 1)]), RED[0]); p.put({(365, 98), (366, 98)}, MOUNT[1])
    g = brush([(371, 117), (360, 118), (348, 118.8)], 5, 4.2, 3.4) | {(345, 119), (344, 119)}; p.put(near(g) & b, RED[3]); p.put(g, RED[2]); p.put(foot(g), RED[4]); p.put({(345, 118), (347, 120), (349, 120)}, MOUNT[1])  # a paw, for a pillow
    n = brush([(362, 111), (356, 109.4), (351, 113)], 8, 6.4, 4.6) | fill([(354, 110.6), (349.6, 109.8), (345.4, 112), (341, 114), (340.8, 116), (345, 117.4), (354, 117.2)]); p.put(near(n) & b, RED[3]); p.put(n, RED[1]); p.put(top(n), RED[0]); p.put({q for q in n if q[1] > 114 and q[0] > 351} | foot(n), RED[2])
    for x, y in ((353, 109), (356, 107), (359, 106)): p.put({(x, y - 1), (x, y - 2), (x + 1, y - 1)}, RED[1])
    p.put({(346, 114), (347, 114), (348, 113), (342, 115)}, RED[4]); p.put(stroke([(342, 116.6), (347, 116.2)]), RED[3], n)
    for q in ([(350, 110), (353, 107), (356, 105.6)], [(348, 110), (350, 106.6), (352.6, 104.8)]): p.put(stroke(q), MOUNT[1])
    t = brush([(388, 113), (386, 118.4), (376, 120.8)], 6, 4.6, 3.6) | brush([(376, 120.8), (364, 122), (354, 123.4)], 3.6, 3, 2.4) | brush([(354, 123.4), (347, 125.2), (345.6, 129), (349, 132)], 2.4, 1.9, 1); p.put(near(t) & rock, MOUNT[5]); p.put(t, RED[2]); p.put(top(t), RED[1]); p.put({(350, 130), (351, 131), (350, 131), (351, 132), (350, 132), (349, 131)}, RED[1])

def range_():
    p = Layer(); great_bank(p)
    for a in ((352, 126, 40, 40, 3), (238, 134, 30, 34, 4), (268, 122, 36, 34, 1), (318, 113, 40, 44, 2), (520, 110, 50, 60, 5)): snow(p, *a)
    top = [(216, 162), (240, 155), (262, 151), (284, 145), (300, 143), (314, 136), (326, 130), (333, 122), (341, 116), (348, 113), (358, 114), (374, 116), (385, 112), (389, 104), (392, 99), (396, 90), (401, 82), (403, 75), (408, 68), (412, 64), (416, 66), (420, 70), (427, 71), (432, 67), (436, 61), (440, 62), (444, 68), (449, 78), (456, 86), (461, 93), (471, 100), (478, 107), (490, 112), (500, 120), (514, 126), (530, 134), (546, 138), (560, 144)]
    m = poly(*top, (560, 176), (216, 176)); m |= {(x, y - 1) for x, y in m if (x, y - 1) not in m and noise(x / 2.2, 0, 31) > .62}
    spurs = [[(412, 64), (404, 82), (396, 98), (384, 114), (362, 130), (330, 146), (306, 176)], [(408, 78), (398, 106), (380, 130), (360, 152), (350, 176)], [(417, 67), (412, 90), (402, 112), (392, 136), (384, 176)], [(421, 72), (420, 96), (412, 122), (408, 148), (406, 176)], [(430, 70), (430, 92), (432, 120), (430, 176)],
             [(437, 61), (443, 84), (452, 108), (456, 140), (458, 176)], [(443, 70), (458, 94), (474, 118), (482, 150), (486, 176)], [(456, 88), (482, 112), (502, 138), (514, 176)], [(484, 111), (516, 132), (540, 154), (552, 176)], [(347, 113), (334, 128), (312, 142), (284, 156), (270, 176)], [(364, 114), (352, 132), (330, 152), (318, 176)], [(330, 128), (304, 146), (262, 160)], [(422, 104), (424, 130), (420, 176)], [(446, 104), (440, 130), (444, 176)], [(500, 122), (526, 150), (530, 176)]]
    haze = lambda y: max(.3, 1 - max(0, y - 112) / 52)
    pleats(p, m, spurs, MOUNT, lambda x, y: 3.5 + (x - 400) * .007 - max(0, y - 118) * .035, 5, 1.7, 1.5, lambda x: max(.2, min(.85, .4 + (x - 400) * .0034)), haze)
    # the crater: its far wall lit from below, a tongue of fire that has nearly gone out
    cr = fill([(410, 66), (415, 66, 1), (420, 70), (428, 71), (434, 66, 1), (437, 63), (436, 69), (430, 75), (421, 76), (413, 72)]); p.put(cr, LAVA[2]); p.put({q for q in cr if (q[0], q[1] + 2) in cr and (q[0], q[1] - 1) in cr}, LAVA[1]); p.put(oval(424, 73, 5, 1.6), LAVA[0], cr)
    p.put(stroke([(422, 75), (421, 82), (418, 88), (418, 96)]), LAVA[2]); p.put(stroke([(422, 75), (421, 82), (419, 87)]), LAVA[1]); p.put({(410, 65), (411, 64), (412, 63), (413, 64), (435, 61), (436, 60), (437, 60), (438, 61)}, MOUNT[0])
    # and on its shoulder, somebody large and red, asleep
    for x, y in m:  # the rock round the fire warms when the light goes
        if p.px[x, y] in MOUNT[:7] and math.hypot((x - 423) / (1.25 if y > 72 else 1), (y - 72) / 1.25) + 5 * noise(x / 3, y / 5, 8) < 17: p.px[x, y] = EMBER[MOUNT.index(p.px[x, y])]
    sleeper(p, m)
    return p

LIGHTHOUSE = '''
...k...
..kkk..
.kkkkk.
.kgggk.
.kgggk.
kkkkkkk
.wwwss.
.wwwss.
.tttuu.
.tttuu.
.tttuu.
.wwwss.
.wwwss.
.wwwss.
.tttuu.
.tttuu.
.tttuu.
.wwwss.
wwwwsss
wwwwsss
'''
def tower(p, x, y, w, h, cols, broken=False):
    m = box(x, y - h, w, h); p.put(m, cols[1]); p.put({q for q in m if q[0] >= x + w * .62}, cols[2]); p.put(box(x, y - h, 1, h), cols[0]); p.put({(x + i, y - h - 1) for i in range(0, w, 2)}, cols[1])
    if broken: [p.px.pop((x + i, y - h - 1 + j), None) for i in range(w) for j in range(int(1 + (i / w) ** 1.6 * broken))]
def greyhold(p):
    """On its crag: one tower whole, one not, a red rag still up."""
    k = poly((440, 160), (446, 154), (449, 153), (452, 145), (457, 143), (459, 137), (463, 134), (491, 133), (494, 138), (499, 140), (501, 147), (508, 150), (516, 160))
    pleats(p, k, [[(463, 134), (458, 148), (450, 160)], [(470, 135), (469, 146), (464, 160)], [(480, 134), (482, 148), (478, 160)], [(490, 134), (494, 146), (492, 160)], [(499, 141), (506, 160)]], FARH, lambda x, y: 2.6 + (x - 470) * .02 - max(0, y - 150) * .05, 6, 1.0, 1.2, lambda x: .45, lambda y: 1, 3); p.put({q for q in k if (q[0], q[1] - 1) not in k}, FARH[1])
    for x, y, r in ((447, 158, 3), (453, 160, 3.4), (461, 160, 3), (470, 161, 3.4), (488, 160, 3), (498, 160, 3.6), (506, 161, 3)): m = oval(x, y - r, r, r); p.put(m, FARH[3]); p.put({q for q in m if q[0] + q[1] < x + y - r - 1}, FARH[2])
    tower(p, 463, 135, 28, 9, CHALK[1:]); tower(p, 465, 136, 8, 22, CHALK[1:]); tower(p, 484, 136, 7, 17, CHALK[1:], 6); p.put(box(476, 129, 4, 6), CHALK[4]); p.put({(476, 129), (479, 129)}, CHALK[2]); p.put({(468, 119), (468, 120), (487, 125), (487, 126)}, CHALK[4])
    p.put(box(469, 106, 1, 8), CHALK[4]); p.put({(468, 107), (467, 107), (466, 107), (468, 108), (467, 108), (466, 108), (465, 108), (464, 108), (466, 109), (465, 109)}, ROOF[2])
def lands():
    p = Layer(); sea = box(0, SEA, W, 100); sx = SUN[0]
    p.tone(sea, SEAC, lambda x, y: (y - SEA) ** .66 * .42 + min(2.4, abs(x - sx) / 46) + (noise(x / 26, y / 1.5, 11) - .5) * 1.3); p.runs(sea, 7)
    for y in range(SEA, 250):
        for x in range(sx - 60, sx + 60):
            v = noise(x / (4 + (y - SEA) * .08), y / 1.1, 21) - abs(x + .5 - sx) / (8 + (y - SEA) * .34) * .42
            if v > .3: p.px[x, y] = GLINT[0 if v > .48 else 1]
    p.runs(sea, 3)
    for x, y in ((60, 158), (150, 161), (20, 166)): p.stamp(x, y - 5, '..w....\n.wws...\n.wwss..\nwwwsss.\n..k....\nkkkkkk.', {'w': SEAC[1], 's': SEAC[2], 'k': SEAC[6]})  # sails, going home
    # the coast: low blue lands, one behind the other
    a = under([(232, 158), (244, 152), (262, 149), (292, 152), (322, 150), (352, 154), (392, 150), (430, 147), (470, 149), (512, 145), (560, 147)], 232, W, 200); p.tone(a, FARH, lambda x, y: .4 + (y - 148) * .12 + abs(x - 250) * .003, 1, (16, 2.4), 5); p.runs(a, 4)
    b = under([(258, 164), (284, 159), (320, 162), (356, 158), (400, 162), (440, 157), (490, 160), (560, 156)], 258, W, 200)
    p.tone(b, FARH, lambda x, y: 1.7 + (y - 158) * .08, 1.2, (12, 2), 15); p.runs(b, 4); p.put({(x, y) for x, y in b if (x, y - 1 - int(noise(x / 3, 1, 4) * 2.4)) not in b}, FARH[3])
    # Saltmere on its white head of land, the light at the end
    c = fill([(233, 160, 1), (235, 152, 1), (238, 149), (246, 147), (258, 147), (266, 151), (276, 157, 1), (270, 162, 1), (250, 164)]); p.put(c, CHALK[1]); p.tone(c, CHALK, lambda x, y: 1 + (x - 246) * .07 + noise(x / 1.6, y / 6, 4) * 1.6 - .8); p.put({q for q in c if (q[0], q[1] - 1) not in c or (q[0], q[1] - 2) not in c}, FARH[1]); p.tidy(c)
    p.stamp(240, 128, LIGHTHOUSE, {'k': CHALK[4], 'g': CHALK[2], 'w': CHALK[0], 's': CHALK[2], 't': SLATE[1], 'u': SLATE[2]})
    for x, y in ((251, 151), (256, 149), (261, 152), (267, 155), (256, 155)): p.stamp(x, y - 4, '.tt..\nttttu\nwwwss\nwwwss', {'t': SLATE[1], 'u': SLATE[2], 'w': CHALK[0], 's': CHALK[2]})
    k = Layer(); greyhold(k); p.px.update({(x - 7, y): c for (x, y), c in k.px.items()})  # clear of the frame's edge
    # Blackiron: a wheel over a hole, two chimneys and what comes out of them
    sm = [(381, 131, 2, 1.8), (378.6, 128, 3, 2.4), (374, 126, 4, 3), (367.6, 126, 5, 3.4), (359.6, 127.6, 5.4, 3.2), (351, 130, 5, 2.6), (343, 132, 4, 1.8), (336.6, 133, 3, 1)]
    for x, y, rx, ry in reversed(sm):
        for q in oval(x, y, rx, ry): u, v = (q[0] + .5 - x) / rx, (q[1] + .5 - y) / ry; p.px[q] = FARC[2 if u * .7 + v * .7 < -.5 else 3 if u * .6 + v < -.05 else 4 if u * .5 + v < .6 else 5]
    g = under([(352, 160), (364, 153), (380, 150), (404, 151), (420, 157)], 352, 420, 162); p.put(g, FARH[3]); p.put({q for q in g if (q[0], q[1] - 1) not in g}, FARH[2])
    p.put(box(380, 133, 3, 18), CHALK[4]); p.put(box(380, 133, 1, 18), CHALK[3]); p.put(box(386, 138, 2, 13), CHALK[4]); p.put(poly((388, 152), (388, 146), (392, 142), (398, 142), (402, 146), (402, 152)), CHALK[4]); p.put(box(391, 142, 7, 1), CHALK[3])
    for q in ([(364, 152), (368, 135)], [(373, 152), (369, 135)], [(366, 146), (372, 146)], [(367, 141), (371, 141)]): p.put(stroke(q), CHALK[4])
    p.put(oval(369, 134, 3, 3) - oval(369, 134, 1.8, 1.8), CHALK[4]); return p
