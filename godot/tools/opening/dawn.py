"""Picture 9, the ending's last: first light, and the courier going on, the satchel full, the cat too. The lamps along the road go out one by one: they have done their night. `python dawn.py` paints it into 9/."""
from paint import *
from rooftops import only, copy, spill, smoke, leave
SKY = '22305f 30467a 456294 6680ac 8d9abd b7aec2 dcb9b8 f4c4a2 fdd694 ffe69c fff3bc fffbe4'.split()
FAR = 'ffe9b4 f4cfa8 dbb4ae b89fb4 988fb4 7f82ae 6a74a2'.split()                   # what lies between us and it: air
LAND = 'fff0a8 e6d084 b9b672 8aa070 678a74 4e7474 3e6070 324c64 283a54'.split()
GRASS = 'fff2a0 dfd070 a8b25c 749454 4f7853 38605a 2a4a54 20374a 182840'.split()
ROAD = 'fff0bc f6d49a dcae82 b88a78 906c74 6c546c 4c405e 332d4a'.split()
COAT = 'ffd894 b5835e 86604f 644650 463243 2e2336'.split()
LEATHER = 'ffdc98 cc8a50 98593f 693d3b 42293a'.split()
SCARF = 'ffb878 f0603f c63a40 8c2846 5a1e3c'.split()
WOOD = 'ffdf9c c69566 936852 694853 463444 2f2438'.split()
STONE = 'ffeec0 d8c0a8 a898a4 7c7896 5a5c80 414468'.split()
SUN = (306, 112)

def sky():
    p = Pic(); sx, sy = SUN; every = box(0, 0, W, H)
    f = lambda x, y: min(10.4, (max(0, y + 6) / 122) ** 1.2 * 8.3 * (1 - .2 * min(1, abs(x - sx) / 380))) + 3.4 * math.exp(-((x - sx) / 86) ** 2 - ((y - sy) / 40) ** 2) + (noise(x / 50, y / 3, 11) - .5) * 1.2
    p.tone(every, SKY, f); p.runs(every, 9)
    for i in range(26): x, y = int(rnd(i, 1, 8) * 300), int(rnd(i, 2, 8) ** 1.6 * 46); p.put({(x, y)}, 'e8ecf4' if rnd(i, 3, 8) > .6 else '8a9cc4')          # the last of the stars
    for x, y, w, n, s in ((30, 34, 190, 4, 1), (230, 22, 220, 5, 2), (-40, 60, 170, 5, 3), (170, 58, 140, 3, 4), (330, 52, 170, 4, 5), (60, 82, 150, 3, 6), (230, 80, 90, 2, 7), (350, 80, 150, 3, 8)):  # clouds, lit from under
        for j in range(n):
            q = abs(j - n * .6) / n; a, b = x + w * (q * .8 + .2 * rnd(j, s, 5)) * .8, x + w - w * (q * .6 + .14 * rnd(j, s, 6)) * .7; hot = 1 - min(1, math.hypot((x + w / 2 - sx) / 260, (y - sy) / 110)); k = j / max(1, n - 1)
            p.put({(i, y + j) for i in range(round(a), round(b))}, ('7c86b4', 'c49cb4', 'f4b098', 'ffd48c', 'fff0b0')[min(4, max(0, round(k * 2.6 + hot * 2.2)))])
    return p
def sun():
    """It comes up while we look."""
    p = Pic(44, 44); p.put(oval(22, 22, 21, 21), 'fff0a8'); p.put(oval(22, 22, 17, 17), 'fff9d8'); p.put(oval(22, 22, 13, 13), 'fffef4'); return p
def rise(p, top, ramp, base, seed, foot=H, drop=26, rough=1.2, k=(16, 2), x0=0, x1=W, lip=1):
    """A piece of country: its head in the light, its foot in the mist."""
    m = level(under(top, x0, x1, foot)); ys = {}
    for x, y in m: ys[x] = min(ys.get(x, foot), y)
    p.tone(m, ramp, lambda x, y: base + min(2.4, (y - ys[x]) / drop * 2) - 1.1 * math.exp(-((x - SUN[0]) / 120) ** 2), rough, k, seed); p.runs(m, 5)
    if lip: p.put({(x, y) for x, y in ys.items() if noise(x / 13, 1, seed) > .24}, ramp[0]); p.put({(x, y + 1) for x, y in ys.items() if noise(x / 13, 1, seed) > .5}, ramp[1])
    return m
def mist(p, x, y, w, n, cols, seed):
    for j in range(n): q = abs(j - n * .55) / n; a, b = x + w * (q * .6 + .16 * rnd(j, seed, 3)) * .8, x + w - w * (q * .6 + .16 * rnd(j, seed, 4)) * .8; p.put({(i, y + j) for i in range(round(a), round(b))}, cols[min(len(cols) - 1, j * len(cols) // n)])
def far():
    """The sea, the lighthouse at Saltmere still lit, the white peaks: everywhere the bag has been."""
    p = Pic()
    for x, y, k, t in ((196, 84, .95, 4), (228, 74, 1.0, 3), (166, 92, 1.0, 4), (256, 90, 1.1, 3), (138, 100, 1.3, 4)):  # the Frostgate
        m = {(a, b) for b in range(y, 126) for a in range(math.floor(x - (b - y) * k - 3 * noise(b / 4, 1, x)), math.ceil(x + (b - y) * k * 1.1 + 3 * noise(b / 4, 2, x)))}; p.put(near(m), FAR[t], set(p.px)); p.put(m, FAR[t])
        lit_ = {(a, b) for a, b in m if a > x + (b - y) * .22 * math.sin(b / 5 + x) + (noise(a / 4, b / 6, x) - .5) * 9}; p.put(lit_, FAR[t - 2]); p.tidy(m); p.put(edge(m, 1, 0) | edge(m, 1, -1), FAR[0])
    s = box(0, 110, 176, 40); p.tone(s, FAR, lambda x, y: 4.4 - (x / 176) * 2.2 - (y - 110) / 60 + (noise(x / 22, y / 1.4, 6) - .5) * 1.6); p.runs(s, 8); p.put({(x, 110) for x in range(0, 170)}, FAR[1])
    for i in range(46): x, y = int(rnd(i, 1, 3) ** .7 * 170), 112 + int(rnd(i, 2, 3) * 20); p.put(box(x, y, 3 + int(rnd(i, 4, 3) * 9), 1), FAR[0 if x > 90 else 1])
    c = p.part(fill([(20, 128, 1), (24, 110), (34, 104), (58, 101), (74, 106), (80, 116), (90, 128, 1)]), FAR[5], FAR[6]); p.put({q for q in c if q[0] > 62 + (noise(q[1] / 4, 1, 4) - .5) * 14}, FAR[3]); p.put(edge(c, 1, 0) | edge(c, 0, -1), FAR[1])
    t = p.part(poly((44, 102), (45.4, 78), (52.6, 78), (54, 102)), FAR[2], FAR[6]); [p.put({q for q in t if a <= q[1] < a + 5}, 'c88890') for a in (83, 93)]; p.put({q for q in t if q[0] < 48}, FAR[4]); p.put(edge(t, 1, 0), FAR[0]); p.part(box(43, 76, 12, 2), FAR[5], FAR[6]); p.part(box(46, 70, 6, 6), 'fff4c0', FAR[6]); p.part(poly((44, 70), (49, 64), (54, 70)), 'b87888', FAR[6])
    rise(p, [(60, 126), (110, 121), (170, 116), (230, 120), (290, 116), (350, 119), (420, 113), (480, 116)], FAR, 3.4, 2, 160, 30, 1.3, (22, 2)); mist(p, 90, 122, 300, 4, FAR[1:3], 4); return p
BENDS = [(300, 128), (286, 131), (318, 137), (330, 143), (286, 150), (262, 156), (258, 166), (262, 184)]
LAMPS = [(303, 127, 2), (280, 131, 2), (326, 135, 3), (322, 147, 4), (276, 150, 5)]
def valley():
    p = Pic(); rise(p, [(0, 132), (60, 127), (130, 133), (200, 128), (300, 126), (380, 130), (480, 122)], LAND, 2.5, 3, 190, 26); trees(p, ((22, 131, 9), (32, 133, 11), (150, 134, 8), (160, 134, 10), (396, 131, 9), (404, 131, 11), (430, 129, 9)), 2)
    rise(p, [(0, 146), (90, 141), (190, 148), (250, 146), (330, 139), (410, 142), (480, 134)], LAND, 3.1, 5, 200, 24); [mist(p, *q, 5, ('fff0c0', 'fbdcb0', 'e8c6b0'), i) for i, q in enumerate(((-20, 136, 170), (120, 139, 150), (340, 132, 170)))]
    r = brush(BENDS[:5], 2, 3, 5) | brush(BENDS[4:], 5, 9, 14); p.put(shift(r, 0, 1), LAND[5]); p.put(r, ROAD[1]); p.put({q for q in r if (q[0] - 1, q[1]) not in r or (q[0], q[1] - 1) not in r and q[1] < 150}, ROAD[0]); p.put({q for q in edge(r, 1, 0)}, ROAD[2])
    farm(p, 372, 133, 1); farm(p, 118, 138, 0); trees(p, ((60, 148, 13), (74, 150, 16), (88, 149, 12), (206, 151, 12), (218, 152, 15), (348, 146, 13), (360, 147, 17), (440, 141, 14), (454, 141, 18), (470, 140, 15)), 4)
    rise(p, [(0, 163), (80, 158), (170, 166), (240, 176), (300, 170), (380, 156), (480, 152)], LAND, 4.0, 7, 220, 26); [mist(p, *q, 6, ('fbe6bc', 'eccfae', 'c8bca0'), i + 5) for i, q in enumerate(((-30, 153, 180), (90, 156, 130), (330, 148, 180)))]; r = brush([(258, 166), (252, 178), (246, 196)], 9, 13, 18); p.put(r, ROAD[2]); p.put(edge(r, -1, 0), ROAD[0]); trees(p, ((20, 166, 20), (40, 167, 26), (128, 168, 18), (400, 163, 22), (420, 162, 28), (446, 160, 21)), 5); return p
def trees(p, them, deep):
    for i, (x, y, h) in enumerate(them):
        if i % 3: m = {(a, b) for b in range(y - h, y + 2) for a in range(math.floor(x - (b - y + h) * .27 - (b % 4 < 2)), math.ceil(x + (b - y + h) * .27 + (b % 4 < 2)) + 1)}   # a fir
        else: m = oval(x, y - h * .5, h * .36, h * .42) | oval(x - h * .2, y - h * .36, h * .26, h * .28) | oval(x + h * .24, y - h * .38, h * .26, h * .28) | box(x, y - 3, 2, 5)
        p.put(near(m), LAND[min(8, deep + 2)], set(p.px)); p.put(m, LAND[min(8, deep + 1)]); p.put({q for q in m if (q[0] + 2, q[1]) not in m}, LAND[deep - 1]); p.put(edge(m, 1, 0), LAND[0 if deep < 5 else 1])
def farm(p, x, y, lit_):
    w = p.part(box(x, y - 5, 12, 7), FAR[2], LAND[6]); r = p.part(poly((x - 2, y - 5), (x + 2, y - 11), (x + 11, y - 11), (x + 14, y - 5)), 'c87868', LAND[6]); p.put(edge(r, 0, -1) | edge(r, 1, 0), 'ffd0a0'); p.put(edge(w, 1, 0), FAR[0]); p.put(box(x + 3, y - 3, 2, 3), 'fff0a0' if lit_ else LAND[5]); p.put(box(x + 8, y - 14, 2, 4), LAND[5])
def lamps(base):
    """One by one, the furthest first."""
    out = []
    for f in range(6):
        p = copy(base)
        for i, (x, y, r) in enumerate(LAMPS): h = 3 + r; p.put(box(x, y - h, 1, h), LAND[7]); i >= f and spill(p, x + 1, y - h, 4 + r * 2, 'fff0a0'); p.put(box(x - (r > 3), y - h - 2, 2 + (r > 3), 2 + (r > 3)), 'fffbe0' if i >= f else LAND[5])
        out.append(only(base, p, 262, 108, 80, 52))
    return sheet(out)
def near_():
    """The hill we stand on, and the road over it."""
    p = Pic(); g = rise(p, [(0, 182), (70, 178), (150, 184), (230, 188), (300, 184), (380, 174), (480, 166)], GRASS, 2.8, 9, H, 34, 1.8, (9, 2))
    r = poly((52, 270), (118, 236), (170, 210), (214, 194), (230, 187), (262, 186), (270, 194), (276, 210), (290, 236), (316, 270)) & g; r = level({q for q in r if noise(q[0] / 7, q[1] / 5, 4) > .14 or (q[0] - 4, q[1]) in r and (q[0] + 4, q[1]) in r})
    p.tone(r, ROAD, lambda x, y: 1.6 + (y - 186) / 34 - (x - 190) / 150, 1.7, (17, 2), 8); p.runs(r, 5); p.put(edge(r, 1, 0) | shift(edge(r, 1, 0), 1, 0), GRASS[5]); p.put(edge(r, -1, 0), ROAD[0])
    for a, b in (((120, 262), (222, 192)), ((262, 264), (250, 192))):  # what the wagons left
        t = brush([a, ((a[0] + b[0]) / 2 + (6 if a[0] < 200 else -2), (a[1] + b[1]) / 2 + 4), b], 9, 5, 2.6) & r; t = {q for q in t if noise(q[0] / 9, q[1] / 3, 2) > .3}; p.put(t, ROAD[3]); p.put(edge(t, 0, 1), ROAD[1])
    for i in range(34):
        x, y = int(60 + rnd(i, 1, 7) * 250), int(192 + rnd(i, 2, 7) * 74); w = 2 + (y - 186) / 26
        if (x, y) in r and (x + 5, y) in r: s = p.put(oval(x, y, w, w * .6), STONE[3]); p.put(edge(s, 1, -1) | edge(s, 0, -1), STONE[1]); p.put(shift(edge(s, 0, 1), 0, 1), ROAD[5])
    for i in range(210):  # its grass, tuft by tuft, the light on their tips
        x, y = int(rnd(i, 1, 4) * W), int(176 + rnd(i, 2, 4) ** .8 * 94)
        if (x, y) in g and not {(x - 3, y), (x + 3, y), (x, y - 4)} & r: h = 2 + (y - 170) / 22; c = i % 3; [p.put(stroke([(x + d, y), (x + d * 1.5 + 1, y - h * (.7 + .3 * (d == 0)))]), GRASS[min(8, 4 + c)]) for d in (-1, 0, 2)]; p.put({(x + 1, round(y - h))}, GRASS[c])
    for i in range(38):
        x, y = int(rnd(i, 1, 14) * W), int(190 + rnd(i, 2, 14) * 60)
        if (x, y) in g and not {(x - 3, y), (x + 3, y)} & r: c = ('fff6e8', 'e8a0c0', 'b49ce0', 'ffd45c')[i % 4]; p.put({(x, y - 4), (x - 1, y - 3), (x + 1, y - 3), (x, y - 2)}, c); p.put({(x, y - 3)}, 'ffd45c' if i % 4 else 'f0a04c'); p.put({(x, y - 1), (x, y)}, GRASS[6])
    post(p, 392, 200); return p
CARVED = ('..k..\n.kkk.\n..k..\nk.k.k\n.kkk.', 'k.k.k\nkkkkk\n.kkk.\n.k.k.\n.kkk.', 'kk...\n.kkk.\n..k.k\n.k..k\nk....', 'k.k.k\n.kkk.\nkk.kk\n.kkk.\nk.k.k', '..k..\n..k..\n.kkk.\n.k.kk\nkk..k')
def post(p, x, y):
    """The five ways, as on the title's hill."""
    m = p.part(box(x - 3, y - 96, 7, 98), WOOD[3]); p.put({q for q in m if q[0] > x}, WOOD[2]); p.put(edge(m, 1, 0), WOOD[0]); p.part(poly((x - 4, y - 96), (x, y - 101), (x + 5, y - 96)), WOOD[2])
    for i, (h, s, w) in enumerate(((90, -1, 40), (75, 1, 38), (60, -1, 36), (45, 1, 40), (31, -1, 34))):
        a = [(x - 9 * s, y - h), (x + (w - 6) * s, y - h + (i % 2) - 1), (x + w * s, y - h + 5.5), (x + (w - 6) * s, y - h + 11), (x - 9 * s, y - h + 11 - (i % 2))]; b = p.part(poly(*a), WOOD[2]); p.tone(b, WOOD, lambda u, v: 1.9 + (v - y + h) / 9 - (u - x) / 90, 1.3, (10, 1), i + 3); p.runs(b, 4); p.put(edge(b, 0, -1) | edge(b, 1, 0), WOOD[0]); p.put(edge(b, 0, 1), WOOD[4]); p.stamp(x + s * (w // 2 + 2) - 2, y - h + 3, CARVED[i], {'k': WOOD[5]}); p.put({(x, y - h + 3), (x + 1, y - h + 3)}, STONE[1])
    for a in (-8, -4, 3, 7): p.put(stroke([(x + a, y + 3), (x + a * 1.4, y - 5 - abs(a) % 3)]), GRASS[5]); p.put({(x + round(a * 1.4), y - 5 - abs(a) % 3)}, GRASS[1])
    p.put(box(x - 24, y - 20, 1, 5), STONE[5]); lantern(p, x - 24, y - 12, False)
def lantern(p, x, y, on):
    g = p.part(box(x - 3, y, 7, 9), 'fff2b0' if on else STONE[3], STONE[5]); p.put(edge(g, 1, 0), 'ffffff' if on else STONE[1]); p.part(poly((x - 4, y), (x, y - 4), (x + 1, y - 4), (x + 5, y)), STONE[4], STONE[5]); p.part(box(x - 4, y + 9, 9, 2), STONE[4], STONE[5])
    if on: p.put(box(x - 1, y + 2, 3, 6), 'ffd060'); p.put(box(x, y + 3, 1, 4), 'fffdf0')
def last(base):
    """The one on the post is the last to go."""
    out = []
    for on in (1, .8): p = copy(base); spill(p, 368.5, 193, 26 * on, 'ffd478'); lantern(p, 368, 188, True); out.append(only(base, p, 336, 160, 66, 62))
    return sheet(out)
def front():
    """What stands between us and the light: long grass, and dew on it."""
    p = Pic()
    for i in range(190):
        x = (rnd(i, 1, 21) ** 1.0) * W; side = min(x, W - x) / W; h = 16 + 44 * max(0, .62 - side * 2.1) + 18 * rnd(i, 2, 21); y = 276; b = (rnd(i, 3, 21) - .62) * h * .7; m = brush([(x, y), (x + b * .3, y - h * .55), (x + b, y - h)], 3.4, 2.4, .8); p.put(m, GRASS[7 if i % 3 else 6]); p.put({q for q in edge(m, 1, 0) if q[1] < y - h * .45}, GRASS[2 if i % 4 else 1])
        if i % 9 == 0: q = (round(x + b), round(y - h)); p.put({q, (q[0] + 1, q[1]), (q[0], q[1] + 1), (q[0] + 1, q[1] + 1)}, 'fffbe0')
    return p

# ---------------------------------------------------------------- who goes there
def cloth(p, m, base=2, cut=(.42, .8), seed=3):
    p.part(m, COAT[base]); xs = [q[0] for q in m]; lo, hi = min(xs), max(xs) + 1
    for q in m: u = (q[0] + .5 - lo) / (hi - lo) + (noise(q[0] / 4, q[1] / 9, seed) - .5) * .16; p.px[q] = COAT[min(5, base + 1) if u < cut[0] else base if u < cut[1] else base - 1]
    p.tidy(m); p.put(edge(m, 1, 0), COAT[0]); p.put(edge(m, -1, 0), COAT[min(5, base + 2)]); return m
CW, CH = 150, 136
def courier(f, k=8):
    """From behind, walking, a long way still to go: eight moments of two steps."""
    p = Pic(CW, CH); t = f / k * 2 * math.pi; x, y = 84 + 1.2 * math.sin(t), 118; up = 1.6 * math.cos(2 * t); A = lambda *pts: [(x + a, y + b - up * min(1, -b / 30), *e) for a, b, *e in pts]
    sh = fill([(84, 118), (70, 122), (34, 129), (6, 134, 1), (22, 135, 1), (60, 130), (96, 121)]); p.put(sh, ROAD[4]); p.put({q for q in sh if (q[0], q[1] - 2) not in sh and q[0] < 60}, ROAD[3])   # a long shadow, towards us
    legs = []
    for s, a in ((-1, t), (1, t + math.pi)):
        d, l = math.cos(a), max(0, -math.sin(a)); legs.append((d, s, 84 + s * 7.4, 118 - 4 * d - 9 * l, l))
    for d, s, fx, fy, l in sorted(legs, reverse=True):  # the one further off first
        hip = (x + s * 6.4, y - 40 - up); knee = ((hip[0] + fx) / 2 + s * 1.4, (hip[1] + fy) / 2 - 1); m = brush([hip, knee, (fx, fy - 13)], 13, 11.6, 10.4); p.part(m, COAT[4]); p.put({q for q in m if q[0] > fx + 1}, COAT[3]); p.put(edge(m, 1, 0), COAT[1])
        b = fill([(fx - 6.2, fy - 19, 1), (fx + 6, fy - 19, 1), (fx + 5.6, fy - 8), (fx + 6.8, fy - 3), (fx + 6, fy, 1), (fx - 6, fy, 1), (fx - 7, fy - 3), (fx - 5.6, fy - 9)]); p.part(b, LEATHER[3]); p.put({q for q in b if q[0] > fx - 1}, LEATHER[2]); p.put(edge(b, 1, 0), LEATHER[0]); p.put(box(round(fx - 6), round(fy - 19), 13, 2) & b, LEATHER[1]); p.put({q for q in b if q[1] >= fy - 2}, COAT[5])
        if l > .25: q = fill([(fx - 5, fy - 7 * l - 1), (fx + 5, fy - 7 * l - 1), (fx + 5.6, fy - .5), (fx - 5.6, fy - .5)]) & b; p.put(q, COAT[5]); p.put(edge(q, 0, -1), LEATHER[2])     # the sole, as the foot leaves the ground
    w = 2.2 * math.sin(t); h = 1.8 * math.cos(t)
    c = cloth(p, fill(A((-12, -68, 1), (-13.6, -48), (-18, -34), (-23 + w, -21 + h, 1), (-12, -18.6 - h * .4), (0, -20 + h * .3), (12, -18.6 + h * .4), (23 + w, -21 - h, 1), (18, -34), (13.6, -48), (12, -68, 1))))        # the coat, its tails swinging
    for (a, b, d), tone in ((((-7, -46), (-10, -34), (-13 + w, -20)), 4), (((0, -46), (.6, -34), (1 + w, -20)), 5), (((7, -46), (10, -34), (13 + w, -20)), 3)): p.put(stroke(A(a, b, d)), COAT[tone], c)
    p.put({q for q in c if (q[0] - 1, q[1]) not in c or (q[0], q[1] + 1) not in c}, COAT[4]); bl = {q for q in c if round(y - 51 - up) <= q[1] <= round(y - 49 - up)}; p.put(bl, LEATHER[3]); p.put({q for q in bl if q[0] > x + 2}, LEATHER[1])
    s = math.cos(t); a = cloth(p, brush(A((-14, -73), (-20 - s, -58), (-19 - 2 * s, -45 + 3 * s)), 9, 8.6, 7), 3); hd = p.part(oval(x - 19 - 2 * s, y - 41 + 3 * s - up, 3.6, 3.8), LEATHER[2]); p.put(edge(hd, 1, 0), LEATHER[1])                # this arm swings
    b = cloth(p, brush(A((14, -73), (21, -60), (16, -50)), 9, 8.6, 7), 2)
    # the bag, as full as it goes: letters, a loaf in a cloth, somebody's parcel
    by = 1.4 * abs(math.cos(t)); g = lambda *pts: A(*[(u + w * .3, v + by, *e) for u, v, *e in pts])
    for (u, v), d in (((12, -51), -14), ((21, -52), 6), ((30, -50), 20)): at_ = g((u, v))[0]; e = p.part(poly(*turn([(-7, -6), (7, -6), (7, 9), (-7, 9)], d, at_)), 'f0d8c4'); p.put({q for q in e if q[0] > at_[0] + 1}, 'fff2d8'); p.put(stroke(turn([(-7, -6, 1), (0, 1, 1), (7, -6, 1)], d, at_)), 'c4a09c', e); p.put(edge(e, 1, 0) | edge(e, 0, -1), 'fffbe8'); q = turn([(0, 1)], d, at_)[0]; p.put(box(round(q[0]) - 1, round(q[1]) - 1, 3, 3), 'c83c3c', e)
    m = p.part(fill(g((5, -47, 1), (35, -49, 1), (37, -38), (35, -26), (22, -23.4), (8, -25), (4, -34))), LEATHER[2]); p.put({q for q in m if q[0] > x + 27}, LEATHER[1]); p.put({q for q in m if q[1] > y - 30 + by - up}, LEATHER[3])
    fl = p.part(fill(g((4, -47, 1), (36, -49.4, 1), (37, -41), (21, -34.6), (4, -38))), LEATHER[2], LEATHER[4]); p.put({q for q in fl if q[0] > x + 21}, LEATHER[1]); p.put(edge(fl, 0, -1) | edge(m, 1, 0) | edge(fl, 1, 0), LEATHER[0]); bk = g((20, -38))[0]; p.part(box(round(bk[0]), round(bk[1]), 4, 6), 'ffd070', LEATHER[4])
    cape = cloth(p, fill(A((-11, -84), (-18, -74), (-19.4, -66), (-9, -61.4), (0, -60), (9, -61.4), (19.4, -66), (18, -74), (11, -84), (0, -87)))); p.put(stroke(A((-6, -78), (-8.4, -63))) | stroke(A((5, -78), (7.4, -62))), COAT[4], cape)
    st = brush(A((-12, -81), (2, -68), (18, -52)), 3, 3, 3) & (cape | c); p.put(shift(st, 0, 1) & (cape | c), COAT[4]); p.put(st, LEATHER[2]); p.put(edge(st, 1, 0) & cape, LEATHER[1])
    scarf(p, f, k, *A((-7, -82))[0]); n = p.part(fill(A((-11, -86), (-9.4, -80), (0, -77.4), (10, -80), (12, -86), (8, -89.6), (-8, -89.6))), SCARF[2]); p.put({q for q in n if q[0] > x + 3}, SCARF[1]); p.put(edge(n, 1, 0), SCARF[0]); p.put(stroke(A((-9, -83), (0, -80.4), (10, -83.4))), SCARF[3], n); p.put(edge(n, 0, 1), SCARF[3])
    j = .7 * math.sin(t); d = cloth(p, fill(A((-9.6, -87), (-12.4, -95), (-10.4, -104), (-4.6, -110), (2 + j, -112), (9, -109), (12.6, -102), (12.6, -93), (9.6, -86), (0, -83)))); p.put(stroke(A((2 + j, -111), (0, -102), (1, -92), (0, -84))), COAT[4], d); p.put(stroke(A((-6.6, -88), (-1, -85.4), (6.6, -87.6))), COAT[4], d); p.put({q for q in edge(d, 0, -1) if q[0] > x - 1}, COAT[0]); return p
def scarf(p, f, k, x, y):
    t = f / k * 2 * math.pi; x = round(x)
    for y0, long, w, rise_, late, dark in ((y + 5, 48, 7, -4, 1.9, 1), (y, 68, 9.4, 4, 0, 0)):
        cols = {}
        for i in range(long): s = i / long; a = s * 6.8 - t - late; v = y0 - rise_ * s ** 1.3 * 2 + (1 + 5.6 * s) * math.sin(a) * min(1, s * 4); wide = w * (.8 + .3 * math.sin(min(1, s * 1.4) * math.pi * .6)); cols[x - i] = (round(v - wide / 2), round(v + wide / 2), math.cos(a))
        m = {(u, v) for u, (a, b, _) in cols.items() for v in range(a, b)}; end = min(cols); a, b = cols[end][:2]; m |= {(end - 1 - i, v + e) for v in range(a, b - 1, 3) for i in range(3) for e in (0, 1)}; p.put(near(m), INK); p.put(m, SCARF[1 + dark])
        for u, (a, b, c) in cols.items():
            for v in range(a, b): j, l = v - a, b - 1 - v; p.px[u, v] = SCARF[min(4, (0 if j < 2 and c > .1 else 1 if l > 2 else 2) + (0 if c > -.2 else 1) + dark)]
        p.tidy(m)
def cat(f, k=8):
    """His tail up like a flag: he has decided it is his road."""
    p = Pic(44, 58); t = f / k * 2 * math.pi; O = 'ffe6a4 f0984c cf7040 95483f 5a3044'.split(); x, y = 19, 52; s = math.sin(t); b_ = .7 * math.cos(2 * t)
    def leg(q, d, up, w, c): m = brush([(q, y - 12), (q + 1, y - 6), (q + d * 1.4, y - 1.6 - up)], w + 1.4, w, w - .6); p.part(m, O[c], O[4]); p.put(edge(m, 1, 0), O[c - 1]); return m
    leg(x + 8, -s, 3 + 2 * max(0, s), 3.4, 3); leg(x + 11.6, s, 3 + 2 * max(0, -s), 3.4, 2)                                                                        # the fore legs, further on
    for e, c in ((-1, 2), (1, 1)): m = p.part(poly((x + 11 + e * 6.4, y - 34 - b_), (x + 11 + e * 1.2, y - 28 - b_), (x + 11 + e * 6.6, y - 25 - b_)), O[c]); p.put(edge(m, 1, 0), O[0])
    h = p.part(oval(x + 11.5, y - 24 - b_, 7.4, 6.4), O[2], O[4]); p.put({q for q in h if q[0] > x + 11}, O[1]); p.put(edge(h, 1, 0), O[0]); [p.put(stroke([(x + 11 + a, y - 30 - b_), (x + 11 + a * .8, y - 27 - b_)]), O[3], h) for a in (-3, 0, 3)]
    b = p.part(fill([(x - 5, y - 18), (x + 2, y - 21 - b_), (x + 11, y - 20 - b_), (x + 15, y - 14), (x + 12, y - 8), (x + 4, y - 6), (x - 6, y - 7)]), O[2], O[3]); p.put({q for q in b if q[1] < y - 14}, O[1]); p.put(edge(b, 1, 0) | {q for q in edge(b, 0, -1) if q[0] > x + 3}, O[0]); [p.put(stroke([(x + a, y - 19), (x + a + 2, y - 14), (x + a + 1, y - 9)]), O[3], b) for a in (3, 7, 11)]
    leg(x + 5, s, 2 * max(0, -s), 4.6, 2); r = p.part(oval(x - 1, y - 12, 7.6, 7.4), O[2], O[3]); p.put({q for q in r if q[0] > x}, O[1]); p.put(edge(r, 1, 0) | {q for q in edge(r, 0, -1) if q[0] > x}, O[0]); [p.put(stroke([(x - 6, y - a), (x, y - a + 1.4), (x + 5, y - a)]), O[3], r) for a in (15, 11)]
    leg(x - 3, -s, 2 * max(0, s), 5, 2); tl = brush([(x - 2, y - 17), (x - 5 - s, y - 27), (x - 6 + s, y - 37), (x - 1 + 2 * s, y - 43)], 5, 4.8, 3.8); p.part(tl, O[2], O[4]); p.put({q for q in tl if (q[0] - 2, q[1]) in tl}, O[1]); p.put(edge(tl, 1, 0), O[0]); p.put({q for q in tl if q[1] % 7 < 2}, O[3]); p.put({q for q in tl if q[1] < y - 41}, 'fff0d0'); p.outline(); q = Pic(44, 58); q.put(fill([(20, 52), (10, 54), (0, 57, 1), (8, 57.6, 1), (24, 54)]), ROAD[4]); q.lay(p); return q
GOOSE = ('k.....k\n.k...kk\n..kkk..', '.......\nkkkkkkk\n..kk...', '.......\n..kkkk.\n.k...k.\nk.....k', '.......\nkkkkkkk\n..kk...')
def geese(f, k=8):
    """They have the same idea."""
    p = Pic(96, 40)
    for i, (x, y) in enumerate(((66, 13), (56, 8), (56, 18), (46, 4), (46, 23), (36, 0), (36, 28), (26, 33))): p.stamp(x, y, GOOSE[(f // 2 + i) % 4], {'k': '34427a'})
    return p
if __name__ == '__main__':
    out = HERE + '/9/'; os.makedirs(out, exist_ok=True); L = [sky(), far(), valley(), near_(), front()]; D = (.03, .1, .34, .8, 1); S = []
    def add(name, sh, frames, at, over, **k): save(sh, out + name + '.png'); S.append({'file': name + '.png', 'frames': frames, 'at': list(at), 'depth': k.pop('depth', D[over]), 'over': over, **k})
    add('sun', sun(), 1, (SUN[0] - 22, 98), 0, path=[[SUN[0] - 22, 103, 0], [SUN[0] - 22, 80, 11]]); add('geese', sheet([geese(i) for i in range(8)]), 8, (120, 50), 0, fps=8, path=[[50, 46, 0], [200, 24, 11]])
    add('lamps', lamps(L[2]), 6, (262, 108), 2, on=0, beat=[1.6, 1.2, 1.2, 1.2, 1.2, 9]); add('smoke', smoke(22, 34, 8, 'fff0c8 f4d0b0 d8b4b4 b49cb4 948cb0 8086ac'.split(), 3, 7, 2.6), 8, (372, 88), 2, fps=5)
    add('last', last(L[3]), 2, (336, 160), 3, fps=6, until=8.4)
    add('cat', sheet([cat(i) for i in range(8)]), 8, (232, 158), 3, fps=9, path=[[232, 155, 0], [236, 148, 11]]); add('courier', sheet([courier(i) for i in range(8)]), 8, (92, 100), 3, fps=7.4, path=[[108, 95, 0], [114, 87, 11]])
    leave(9, list(zip(L, D)), {'camera': [[10, 22, 0], [42, 8, 11]], 'sheets': S, 'lights': []})
