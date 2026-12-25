"""The hill we stand on: grass in tufts, flowers, a path, the signpost; and the blades before everything."""
from paint import *
from valley import ribbon
CREST = [(0, 268), (60, 267), (120, 264), (200, 258), (270, 250), (330, 241), (380, 235), (430, 233), (480, 234), (530, 239), (560, 244)]

def tuft(p, x, y, h, light, mid, dark, seed, on=None, wide=2):
    """A fan of blades bent by the wind: its foot dark, its tips in the light."""
    for i in range(-wide, wide + 1):
        l = max(2, round(h * (1 - abs(i) / (wide + 1.6)) * (.75 + .5 * rnd(i, seed)))); b = i * .55 - 1.2 - rnd(i, seed, 2) * .8
        for k in range(l): q = (round(x + i + b * (k / l) ** 2 * h * .32), round(y - k)); p.put({q}, light if k >= l - max(1, l // 3) else mid if k > l // 3 else dark, on)
TUFTS = ["""
l..l..
.m.m.l
.mmdm.
""", """
..l...l
l.l..l.
.mm.m.l
.mdmmm.
..ddd..
""", """
l......l..
ll..l..l..
.ml.l.ml.l
.mm.mmm.ml
..mdmmdmm.
...dddddd.
""", """
.l......l...
.ll...l.l...
..ml..l.ml.l
l.mm.ml.m.ll
ll.mdmm.mdm.
.mmmddmmddm.
...ddddddd..
"""]
def clump(p, x, y, size, ground, seed, on):
    """A tuft put down by hand, a shade to either side of the ground it grows in."""
    text = TUFTS[size].strip('\n').split('\n'); w = len(text[0]); k = HILL.index(ground) if ground in HILL else 3; pal = {'l': HILL[max(0, k - 1)], 'm': HILL[min(8, k + 1)], 'd': HILL[min(8, k + 2)]}
    for j, r in enumerate(text):
        for i, ch in enumerate(r if seed > .3 else r[::-1]):
            if ch != '.': p.put({(x - w // 2 + i, y - len(text) + 1 + j)}, pal[ch], on)

def flower(p, x, y, h, c):
    """A small one, its foot in a tuft: 0 a daisy, 1 a buttercup, 2 a poppy (few: the scarf is the red one), 3 a bell."""
    p.put(box(x, y - h + 1, 1, h), HILL[5]); a, b = x, y - h - 1
    if c == 0: p.put({(a - 1, b), (a + 1, b), (a, b - 1), (a, b + 1)}, FLOWER[0]); p.put({(a, b)}, FLOWER[1])
    elif c == 1: p.put({(a - 1, b), (a, b), (a + 1, b), (a - 1, b - 1), (a + 1, b - 1)}, FLOWER[1]); p.put({(a, b), (a, b + 1)}, LEATHER[0])
    elif c == 2: p.put({(a - 1, b), (a, b), (a + 1, b), (a, b - 1), (a + 1, b - 1), (a - 1, b - 1), (a, b + 1)}, FLOWER[2]); p.put({(a - 1, b - 1)}, SCARF[0]); p.put({(a, b + 1), (a + 1, b)}, SCARF[2])
    else: p.put({(a, b - 1), (a - 1, b), (a, b), (a + 1, b + 1), (a, b + 1), (a - 1, b - 2)}, FLOWER[3]); p.put({(a - 1, b - 2)}, FLOWER[0])
    tuft(p, x + 1, y + 1, 3, HILL[2], HILL[3], HILL[5], x * 7 + y, wide=1)
def drift(p, cx, cy, w, h, n, c, seed, on):
    """Flowers grow together: thick in the middle, a few that strayed."""
    got = []
    for i in range(n * 4):
        a, r = rnd(i, seed) * math.tau, rnd(i, seed, 2) ** .8; x, y = round(cx + math.cos(a) * r * w), round(cy + math.sin(a) * r * h)
        if len(got) < n and (x, y) in on and all(abs(x - u) + abs(y - v) * 1.4 > 5 for u, v in got): got.append((x, y))
    for x, y in sorted(got, key=lambda q: q[1]): flower(p, x, y, 2 + int(rnd(x, y, 3) * 3), c)

MARKS = ['..x..\n.xxx.\n..x..\n.xxx.', 'x.x.x\nxxxxx\nx...x\nxx.xx', '.xxx.\nx.x.x\n..x..\n..x..', 'x.x.x\n.xxx.\n.xxx.\nx.x.x', '..x..\n.x.x.\nx.x.x\nxxxxx']  # a light, a keep, a pick, a flake, a mountain
def signpost(p, x, y):
    post = poly((x - 1.6, y - 60), (x + 2.2, y - 61), (x + 3, y), (x - 2.4, y)); p.ink(post, WOOD[1]); p.put({q for q in post if q[0] > x + .6}, WOOD[2]); p.put({q for q in post if (q[0] - 1, q[1]) not in post}, WOOD[0]); p.put({(x, y - 57 + i * 9 + j) for i in range(6) for j in range(4)}, WOOD[2], post)
    p.stamp(x - 4, y - 69, '..kkk....\n.kbbbk...\nykkbbbk..\n.krrbddkk\n.krrrdddk\n..kwwwkk.\n...k.k...', {'k': INKC[0], 'b': COAT[1], 'd': COAT[2], 'r': FLOWER[2], 'w': FLOWER[0], 'y': FLOWER[1]})  # a robin, going nowhere
    for i, (h, d, l, lean) in enumerate(((58, -1, 24, 1), (49, 1, 22, -1.4), (40, -1, 21, -1), (31, 1, 23, 1.2), (22, -1, 18, .6))):
        a = y - h; m = poly((x + d * -3, a), (x + d * l, a + lean), (x + d * (l + 4), a + 3.6 + lean), (x + d * l, a + 7 + lean), (x + d * -3, a + 7)); p.ink(m, WOOD[1])
        p.put({q for q in m if (q[0], q[1] - 1) not in m}, WOOD[0]); p.put({q for q in m if (q[0], q[1] + 1) not in m}, WOOD[2]); p.put({q for q in m if (q[0] * 2 + q[1] * 7 + i) % 17 == 0 or (q[1] - a) == 4 and (q[0] + i * 5) % 11 < 3}, WOOD[2])
        p.put({(x, a + 2), (x, a + 5)}, WOOD[4]); mx = round(x + d * (l * .62)) - 2; p.stamp(mx, a + 1 + round(lean * .6), MARKS[i], {'x': WOOD[4]})
    p.put({(x - 3, y), (x - 4, y + 1), (x + 4, y), (x + 5, y + 1)}, INKC[0])
def stone(p, x, y, w, h, seed):
    m = fill([(x, y, 1), (x + w * .06, y - h * .6), (x + w * .34, y - h), (x + w * .7, y - h * .86), (x + w, y - h * .3), (x + w, y, 1)]); p.ink(m, STONE[1]); p.put({q for q in m if (q[0] - 2, q[1] - 2) in m}, STONE[2]); p.put({q for q in m if (q[0] + 2, q[1]) not in m or (q[0], q[1] + 2) not in m}, STONE[3]); p.put({q for q in m if (q[0], q[1] - 1) not in m and q[0] < x + w * .7}, STONE[0]); p.tidy(m)

def hill():
    p = Layer(); m = under(CREST); top = heights(CREST); d = lambda x, y: y - top.get(max(0, min(559, x)), 240)
    # big quiet swells first: light on the crest, deeper towards us
    p.tone(m, HILL, lambda x, y: 1.15 + max(0, d(x, y)) ** .85 * .115 + max(0, 330 - x) * .0016 + (noise(x / 46, y / 9, 7) - .5) * 1.9); p.runs(m, 9); p.put({q for q in m if d(*q) < 1}, HILL[0])
    # the path we came by
    path = ribbon([(500, 330, 52), (470, 296, 34), (438, 272, 22), (414, 253, 14), (398, 243, 9), (380, 238, 6), (366, 238, 4), (356, 240, 3)]) & m; p.tone(path, EARTH, lambda x, y: .6 + d(x, y) * .012 + (noise(x / 12, y / 2.6, 13) - .5) * 1.5); p.runs(path, 5)
    p.put({q for q in path if (q[0] - 1, q[1]) not in path or (q[0], q[1] - 1) not in path}, EARTH[2]); p.put({(x, y) for x, y in m - path if (x - 1, y) in path or (x, y - 1) in path}, HILL[1])
    for i in range(26):
        a, b = 380 + int(rnd(i, 41) * 130), 240 + int(rnd(i, 42) * 60)
        if {(a, b), (a + 2, b)} <= path: p.put({(a, b), (a + 1, b)}, EARTH[2]); p.put({(a, b - 1)}, EARTH[0])
    # long shadows, down and to the right: ours, the post's, the cat's
    dark = {**{HILL[i]: HILL[min(8, i + 2)] for i in range(9)}, EARTH[0]: EARTH[2], EARTH[1]: EARTH[2]}
    for s in (poly((397, 239), (408, 238), (436, 250), (468, 262), (470, 268), (440, 260), (410, 247)), poly((462, 237), (466, 237), (560, 269), (560, 274)), poly((426, 239), (436, 238), (450, 245), (446, 248))): [p.px.__setitem__(q, dark.get(p.px[q], p.px[q])) for q in s & m]
    # tufts, row after row, larger as they come near; the odd one catches the light
    for r, deep in enumerate((4, 9, 15, 22, 30, 39, 49, 60, 72)):
        step = 17 + r * 1.5
        for i in range(int(W / step) + 2):
            x = round((i + rnd(i, r, 3) * .9 - .4) * step); y = round(top.get(max(0, min(559, x)), 240) + deep + rnd(i, r, 4) * 6)
            if (x, y) in m and not ({(x, y), (x + 4, y), (x - 4, y)} & path) and rnd(i, r, 9) > .18: clump(p, x, y, min(3, (r + 1) // 2 + (rnd(i, r, 6) > .75)), p.px[x, y], rnd(i, r, 5), m)
    for x, y in sorted(path):  # the verge leans over the path
        if (x - 1, y) not in path and (x * 3 + y * 5) % 13 == 0 and d(x, y) > 6: clump(p, x, y, 0 if y < 262 else 1, HILL[3], .9, m)
    signpost(p, 462, 238); stone(p, 474, 243, 13, 7, 1); stone(p, 484, 245, 8, 5, 2); stone(p, 452, 241, 6, 4, 3)
    for x, y in ((460, 240), (470, 241), (476, 246), (488, 247), (454, 243)): tuft(p, x, y, 5, HILL[1], HILL[3], HILL[5], x)
    for i, a in enumerate(((342, 252, 26, 8, 13, 0), (376, 262, 16, 6, 8, 1), (300, 262, 18, 6, 9, 3), (240, 269, 24, 6, 11, 0), (172, 273, 26, 5, 9, 2), (120, 274, 18, 4, 7, 3), (448, 246, 7, 4, 4, 0), (410, 268, 14, 7, 7, 0), (486, 262, 14, 7, 8, 3), (70, 276, 24, 5, 9, 0), (272, 257, 8, 3, 3, 1), (532, 256, 22, 8, 10, 0), (20, 278, 20, 6, 8, 2))): drift(p, *a, i * 13 + 5, m - path)
    return p
CORNFLOWER = """
..k.k.k..
.kvkvkvk.
kvvvvvvvk
.kvvwvvk.
kvvwdwvvk
.kvvwvdk.
kvvdvddvk
.kdkdkdk.
..k.k.k..
"""
DAISY = """
...kkk...
..kwwwk..
.kkwwskk.
kwwwywwwk
kwwyyywsk
kwwwywssk
.kkwwskk.
..kwssk..
...kkk...
"""
def grass():
    """Clumps, not a hedge: tall in the two corners, low between, and the hill seen through them. All lean with the wind."""
    p = Layer()
    clumps = [(30, 104, 36, 36), (76, 84, 26, 28), (112, 66, 17, 19), (150, 54, 11, 14), (200, 50, 10, 13), (254, 50, 10, 13), (306, 50, 9, 12), (356, 50, 9, 12), (440, 52, 10, 13), (474, 64, 16, 18), (506, 84, 26, 28), (546, 104, 34, 34)]
    for c, (cx, long, n, wide) in enumerate(clumps):
        cy = 326
        for i in range(n):
            u = (i * 7 % n + .5) / n * 2 - 1; back = i < n * .42; l = long * (1 - .4 * u * u) * (.58 + .46 * rnd(i, c, 1)); b = u * long * .2 - l * (.18 + .14 * rnd(i, c, 2)); x = cx + u * wide * .6
            m = brush([(x, cy), (x + b * .16, cy - l * .52), (x + b, cy - l)], 3.6, 2.6, .8); t = (5 if back else 7) + (rnd(i, c, 3) > .6); p.put(m, HILL[min(8, t)])
            if back or rnd(i, c, 4) > .66: p.put({q for q in m if (q[0] - 1, q[1]) not in m and q[1] < cy - l * .4}, HILL[t - (3 if rnd(i, c, 5) > .6 else 2)])
    # and a few flowers that lean into the picture
    for x, y, h, c in ((84, 300, 42, 3), (100, 301, 30, 0), (74, 300, 57, 0), (122, 301, 27, 3), (492, 300, 41, 0), (481, 300, 28, 3), (40, 300, 74, 3), (512, 300, 58, 3), (540, 300, 72, 0)):
        b = -h * .2; st = stroke([(x + 3, 326), (x + b * .2 + 1, y - h * .4), (x + b, y - h)]); p.put(shift(st, 1, 0), HILL[8]); p.put(st, HILL[4]); p.stamp(round(x + b) - 4, round(y - h) - 5, DAISY if c == 0 else CORNFLOWER, {'k': INKC[0], 'v': FLOWER[3], 'd': SLATE[2] if c else SCARF[2], 'w': FLOWER[0], 's': PAPER[1], 'y': FLOWER[1]})
    return p
