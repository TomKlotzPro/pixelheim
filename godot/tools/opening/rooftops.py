"""Pictures 1 and 7: the same roofs of Pixelheim, at nightfall and the night the dragon woke. `python rooftops.py [1] [7]` paints them into 1/ and 7/."""
import json, sys
from paint import *

# ---------------------------------------------------------------- the same things under two skies, light to dark
DUSK = {'sky': '14173f 1a1d4e 24255f 33306f 483a7e 634688 825390 a3628f c37489 df8b82 f3a97f fccb8c'.split(),
        'rock': 'f6b096 d48490 a5648c 795086 5a437c 443870 322e60 25254f'.split(), 'snow': 'ffe3c4 fbbfa8 dd98a4 ab82ae 8272ac 655f9e 4d4d8a'.split(), 'fire': 'ffd08a f08a5a b8485a 7a3560'.split(),
        'mist': 'e0a0a0 bd8aa4 9674a0 766499 5c5490'.split(), 'far': 'd8949c a07098 7e5f92 634f88 4c427a 3a366a'.split(),
        'roof': 'ffb898 cc6c72 a04f6a 7a3f62 583156 3f2648 2d1d3b'.split(), 'slate': 'e8b8c4 9a8cbc 716ea4 53538e 3d3f77 2d305f 21244a'.split(), 'wall': 'ffc8a8 cf9ca4 a07c9c 786290 584d7e 40396a 2f2c56'.split(),
        'beam': 'c88478 7c5266 553a56 3b2946 2a1e38'.split(), 'stone': 'f4b8a4 b08fa6 867299 645a88 494574 353360'.split(), 'iron': '9a8cbc 4a4470 322d56 221f42'.split(), 'leaf': 'b89c8c 6c7c84 48606f 32475f 24334e 1a233f'.split(),
        'pane': '8c86bc 565a98 3c4280 2c3068'.split(), 'bell': 'ffc48a c07a58 7c4a58'.split()}
FIRE = {'sky': '1d0f24 30142c 4c1a30 6e2130 962a2e bd382b dd4f29 f26d2b fb9338 ffb850 ffda78 fff1b4'.split(),
        'rock': 'ff9a54 c94a34 8c2e34 602334 451c32 32162c 241026 1a0c20'.split(), 'snow': 'ffb868 e0643c a63c38 782c3a 582438 401c32 2c142a'.split(), 'fire': 'fff4b0 ffb440 f2602a a82c2c'.split(),
        'mist': 'ffa850 e8702e b84a30 843430 5c2632'.split(), 'far': 'ffac5a c0502e 8c3430 642832 471f32 321830'.split(),
        'roof': 'ffc268 e0672f a83e30 782c34 542234 3a1a2e 281426'.split(), 'slate': 'ffd088 c8704a 8a4648 5e3444 42283f 2f1e36 22162c'.split(), 'wall': 'ffcc80 d87840 a04c3c 72363e 50283a 381e32 28162a'.split(),
        'beam': 'f08a48 90442f 5c2c32 3c1f2e 281628'.split(), 'stone': 'ffc078 b0604a 7e4448 583444 3e283c 2b1c32'.split(), 'iron': 'e07a40 5a3040 3a2034 241428'.split(), 'leaf': 'f08c40 8c4a34 5a3436 3c2834 2a1c2e 1e1426'.split(),
        'pane': 'c86038 7a3438 50263a 381c34'.split(), 'bell': 'fff0a0 f0a040 a8502c'.split()}
GLOW = 'fffbe4 fff0b4 ffd878 ffb04c ec7c3c b04e40'.split()

# ---------------------------------------------------------------- the mount: the title's own, seen from its foot
TOP = [(216, 162), (240, 155), (262, 151), (284, 145), (300, 143), (314, 136), (326, 130), (333, 122), (341, 115), (347, 112), (384, 110), (389, 103), (392, 99), (396, 90), (401, 82), (403, 75), (408, 68), (412, 64), (416, 66), (420, 70), (427, 71), (432, 67), (436, 61), (440, 62), (444, 68), (449, 78), (456, 86), (461, 93), (471, 100), (478, 107), (490, 112), (500, 120), (514, 126), (530, 134), (546, 138), (560, 144)]
SPURS = [[(412, 64), (404, 82), (396, 98), (384, 114), (362, 130), (330, 146), (306, 176)], [(408, 78), (398, 106), (380, 130), (360, 152), (350, 176)], [(417, 67), (412, 90), (402, 112), (392, 136), (384, 176)], [(421, 72), (420, 96), (412, 122), (408, 148), (406, 176)], [(430, 70), (430, 92), (432, 120), (430, 176)],
         [(437, 61), (443, 84), (452, 108), (456, 140), (458, 176)], [(443, 70), (458, 94), (474, 118), (482, 150), (486, 176)], [(456, 88), (482, 112), (502, 138), (514, 176)], [(484, 111), (516, 132), (540, 154), (552, 176)], [(347, 113), (334, 128), (312, 142), (284, 156), (270, 176)], [(364, 114), (352, 132), (330, 152), (318, 176)], [(330, 128), (304, 146), (262, 160)], [(422, 104), (424, 130), (420, 176)], [(446, 104), (440, 130), (444, 176)], [(500, 122), (526, 150), (530, 176)]]
def at(line, y):
    for (a, b), (c, d) in zip(line, line[1:]):
        if b <= y <= d: return a + (c - a) * (y - b) / max(1, d - b)
    return line[-1][0] if y > line[-1][1] else None
def jag(y, i, step):
    """Noise with corners: rock breaks, it does not melt."""
    a = y / step; j = math.floor(a); u = a - j; return rnd(j, i, 21) * (1 - u) + rnd(j + 1, i, 21) * u - .5
def mount(p, cx, cy, k, C, line=128, light=-1, foot=200, last=62, deep=1.0):
    """Its crater at (cx, cy), `k` times the title's. Snow above `line`; every spur has a side to the light (`light` -1: left) and a side away from it, a gully between two; below `last` the day has gone from it."""
    T = lambda q: (cx + (q[0] - 424) * k, cy + (q[1] - 66) * k); top = [T(q) for q in TOP]; m = {q for q in poly(*top, (top[-1][0], foot), (top[0][0], foot)) if 0 <= q[0] < W and 0 <= q[1] < H}
    m |= {(x, y - 1) for x, y in m if (x, y - 1) not in m and noise(x / 3, 0, 31) > .6}; spurs = [[T(q) for q in l] for l in SPURS if not (l[0][1] > 100 and 395 < l[0][0] < 480)]; rows = {}
    for x, y in m: rows.setdefault(y, []).append(x)
    born = {}
    for y, xs in sorted(rows.items()):
        way = sorted((v, i) for i, v in enumerate(at(l, y) for l in spurs) if v is not None); s = []; more = []
        for n, (v, i) in enumerate(way):
            lo, hi = way[n - 1][0] if n else v - 30, way[n + 1][0] if n + 1 < len(way) else v + 30; d = (jag(y + i * 5, i, 15) * 10 + jag(y, i + 40, 5) * 3) * min(1, (y - cy + 6) / 30); new = spurs[i][0][1]; s.append((max(v - (v - lo) * .4, min(v + (hi - v) * .4, v + d)), 1.0 if new < cy + 14 * k else min(1, .05 + (y - new) / (17 * k)), i))
        for (a, _, i), (b, _, j) in zip(s, s[1:]):  # where a gully has opened wide a smaller spur begins in it, and grows as it goes down
            if b - a > 21: born.setdefault((i, j), y)
            g = min(1, .06 + (y - born[i, j]) / 26) * max(0, min(1, (b - a - 5) / 9)) if (i, j) in born else 0
            if g > .03: more.append((a + (b - a) * (.5 + (.24 * rnd(i, j, 2) - .1) * g) + jag(y, i * 31 + j + 80, 9) * 5 * g, g, 99))
        s = sorted(s + more); up = (y - cy) / k  # how far down from the crater, in the title's pixels
        for x in xs:
            a = max((v for v in s if v[0] <= x), default=None); b = min((v for v in s if v[0] > x), default=None); wob = noise(x / 2.6, y / 7, 8) - .5; big = noise(x / 20, y / 26, 18) - .5
            if a is None: lit, t, r = light < 0, .4, .8
            elif b is None: lit, t, r = light > 0, .4, .8
            else:
                u = (x - a[0]) / max(1, b[0] - a[0]) + wob * .16; h = a[1] / (a[1] + b[1]) + (x - cx) * .0012 * -light
                if u < h: lit, t, r = light > 0, u / h, a[1]  # the right side of the spur on the left: from its crest down into the gully
                else: lit, t, r = light < 0, (1 - u) / (1 - h), b[1]
            day = max(0, 1 - max(0, up) / last); crest = t < .26 and r > .3; f = (1.7 - 1.7 * day - (.7 if crest else 0) + t * .8 if lit else 4.5 - .5 * t + .5 * day) + big * .5 + wob * .3
            haze = min(.86, max(0, up - 40) / 62); f = f * (1 - haze * deep) + 2.6 * haze * deep
            sl = (line - 66) + (noise(x / 9, 3, 12) - .5) * 14 + (t - .5) * 20 + (4 if lit else -6) + wob * 6
            p.px[x, y] = C['snow'][max(0, min(6, math.floor(f + .5)))] if up < sl else C['rock'][max(0, min(7, math.floor(f + 1.5)))]
    p.tidy(m); p.runs(m, 2)
    for _ in range(2): p.px.update({(x, y): p.px[x, y - 1] for x, y in m if (x, y - 1) in m and (x, y + 1) in m and p.px[x, y - 1] == p.px[x, y + 1] != p.px[x, y]})  # no rung of one pixel
    rim = {q for q in m if (q[0] + light, q[1]) not in m or (q[0], q[1] - 1) not in m and noise(q[0] / 5, 2, 3) > .3}; p.put({q for q in rim if (q[1] - cy) / k < last}, C['snow'][0])
    cr = fill([T(q) for q in ((411, 66), (415, 67, 1), (420, 71), (428, 72), (433, 68, 1), (437, 63), (436, 68), (430, 74.6), (421, 75), (413, 71))]) & m
    p.put(cr, C['rock'][5]); p.put({q for q in cr if (q[0], q[1] - 1) not in cr}, C['rock'][7]); g = oval(*T((424.5, 73.6)), 7.4 * k, 1.9 * k) & cr; p.put(g, C['fire'][3]); p.put(oval(*T((425, 74)), 4.6 * k, 1.1 * k) & g, C['fire'][2]); p.put(oval(*T((425.6, 74.2)), 2.2 * k, .6 * k) & g, C['fire'][1]); return m, T

# ---------------------------------------------------------------- roofs, walls and windows
def tiles(p, m, o, u, v, cw, ch, ramp, base, seed=0, vary=1.3, grade=lambda s, t: 0):
    """A roof's courses: from `o`, `u` runs along the ridge and `v` down the slope, both one pixel long on the picture."""
    det = u[0] * v[1] - u[1] * v[0]
    for x, y in m:
        a, b = x + .5 - o[0], y + .5 - o[1]; s, t = (a * v[1] - b * v[0]) / det, (u[0] * b - u[1] * a) / det; r = math.floor(t / ch); c = s / cw + .5 * (r % 2); i = math.floor(c); e = (c - i) * cw; d = t - r * ch
        f = base + (rnd(i, r, seed) - .5) * vary + grade(s, t); round_ = ch > 4 and (e < 1.2 or e > cw - 1.2)
        f += 1.5 if d < 1 + round_ else .8 if e < 1 else -.7 if d > ch - 1.1 and ch > 3 else 0
        p.put({(x, y)}, ramp[max(1, min(len(ramp) - 1, math.floor(f)))])
def gable(p, C, ax, ay, hw, rh, foot, dx, dy, roof='roof', base=2.2, wall=2.4, cw=6, ch=4, seed=0, over=3, timber=True, line=INK, lit=-1):
    """A house: its gable to us, the point of it at (ax, ay); its roof goes back by (dx, dy)."""
    s = 1 if dx > 0 else -1; k = rh / hw; ex = hw + over; ey = rh + over * k; wall, base = (wall + 1, base + .6) if C is FIRE else (wall, base)
    side = p.part(poly((ax + s * hw, ay + rh), (ax + s * hw + dx, ay + rh + dy), (ax + s * hw + dx, foot), (ax + s * hw, foot)), C['wall'][min(6, int(wall) + 2)], line)
    r = poly((ax, ay), (ax + dx, ay + dy), (ax + s * ex + dx, ay + ey + dy), (ax + s * ex, ay + ey)); p.part(r, C[roof][3], line); n = math.hypot(dx, dy); l = math.hypot(ex, ey)
    tiles(p, r, (ax, ay), (dx / n, dy / n), (s * ex / l, ey / l), cw, ch, C[roof], base, seed, grade=lambda a, b: b / l * 1.1 + a / n * .5)
    p.put({q for q in side if (q[0], q[1] - 3) in r or (q[0], q[1] - 2) in r}, C['wall'][6])
    g = p.part(poly((ax - hw, ay + rh), (ax, ay), (ax + hw, ay + rh), (ax + hw, foot), (ax - hw, foot)), C['wall'][3], line)
    for x, y in g: p.px[x, y] = C['wall'][max(1, min(6, math.floor(wall + (x - ax) * .012 * -lit + (y - ay - rh) * .012 + (noise(x / 7, y / 4, seed + 3) - .5) * 1.2)))]
    p.runs(g, 3)
    if timber:
        T = lambda *a: p.put(poly(*a) & g, C['beam'][2]); b = ay + rh
        for y in (b, b + 34, b + 68): T((ax - hw, y), (ax + hw, y), (ax + hw, y + 3), (ax - hw, y + 3))
        for x in (ax - hw, ax + hw - 3, ax - 1.5): T((x, ay), (x + 3, ay), (x + 3, foot), (x, foot))
        for a, c in ((ax - hw + 3, ax - hw * .45), (ax + hw - 3, ax + hw * .45)): p.put(brush([(a, b + 34), ((a + c) / 2, b + 18), (c, b + 3)], 2.4, 2.4, 2.4) & g, C['beam'][2])
        bm = {q for q in g if p.px[q] == C['beam'][2]}; p.put({q for q in bm if (q[0], q[1] - 1) not in bm or (q[0] + lit, q[1]) not in bm}, C['beam'][1]); p.put({q for q in g if (q[0], q[1] - 1) in bm and q not in bm}, C['wall'][5])
    sh = {q for q in g if q[1] < ay + (abs(q[0] + .5 - ax)) * k + 5}; p.put(sh - {q for q in g if p.px[q] in C['beam']}, C['wall'][5])
    for e in (-1, 1):  # the barge boards
        bb = poly((ax, ay - 3), (ax + e * ex, ay + ey - 2), (ax + e * ex, ay + ey + 2.4), (ax, ay + 1.6)); p.part(bb, C['beam'][2], line); p.put(edge(bb, 0, -1), C[roof][0 if e == lit else 1])
    p.put(stroke([(ax, ay - 4), (ax + dx, ay + dy - 1)]), C[roof][0]); return g, r
def window(p, C, x, y, w, h, shutters=None, cross=True, box_=False, heart=True):
    """A window not lit yet: the lamps come on in sheets. (x, y) is the pane's corner."""
    if shutters: 
        for a in (x - 2 - shutters, x + w + 2):
            s = p.part(box(a, y - 1, shutters, h + 2), C['leaf'][2]); p.put({q for q in s if q[1] % 3 == 0}, C['leaf'][3]); p.put(edge(s, -1, 0), C['leaf'][1]); heart and p.stamp(a + shutters // 2 - 2, y + h // 3, 'k.k\nkkk\n.k.', {'k': C['pane'][3]})
    f = p.part(box(x - 1, y - 1, w + 2, h + 2), C['beam'][1]); m = box(x, y, w, h); p.put(m, C['pane'][2]); p.put({q for q in m if q[0] - x + q[1] - y < (w + h) * .3}, C['pane'][1]); p.put({q for q in m if (q[0] - x) + (q[1] - y) == round((w + h) * .3) + 1}, C['pane'][0])
    if cross: p.put(box(x + w // 2, y, 1, h) | box(x, y + h // 2 - 1, w, 1), C['beam'][2])
    s = p.part(box(x - 3, y + h + 1, w + 6, 2), C['stone'][1]); p.put(edge(s, 0, -1), C['stone'][0])
    if box_: b = p.part(box(x - 2, y + h - 1, w + 4, 4), C['beam'][1]); p.put({(a, c) for a in range(x - 3, x + w + 3) for c in range(y + h - 5, y + h - 1) if rnd(a, c, 5) > .35}, C['leaf'][2]); p.put({(a, c) for a in range(x - 2, x + w + 2) for c in range(y + h - 5, y + h - 2) if rnd(a, c, 8) > .8}, C['roof'][1])
def lit(w, h, cross=True, frames=3, k=1.0):
    """The same window with somebody home: dark, a first flicker, then warm."""
    out = []
    for n in range(frames):
        p = Pic(w + 6, h + 5); m = box(3, 1, w, h); G = GLOW[2:] if n == 0 else GLOW[1:] if n == 1 else GLOW
        for x, y in m: d = math.hypot((x + .5 - 3 - w / 2) / w, (y + .5 - 1 - h * .62) / h); p.px[x, y] = G[min(3, math.floor(d * 5.2 * k))]
        if cross: p.put(box(3 + w // 2, 1, 1, h) | box(3, h // 2, w, 1), 'c4683c' if n else '8a4a44')
        if n: p.put(box(1, h + 2, w + 4, 1), GLOW[2] if n > 1 else GLOW[3]); p.put(box(2, 1, 1, h) | box(3 + w, 1, 1, h), GLOW[4])
        out.append(p)
    return sheet(out)
def chimney(p, C, x, y, w, h, pots=1):
    c = p.part(box(x, y, w, h), C['stone'][3])
    for a, b in c: r = (b - y) // 4; i = (a - x + (r % 2) * 3) // 6; p.px[a, b] = C['stone'][max(1, min(5, 2 + round(rnd(i, r, x) * 1.6) + (1 if a > x + w * .6 else 0) + (2 if (b - y) % 4 == 3 or (a - x + (r % 2) * 3) % 6 == 5 else 0)))]
    p.put(edge(c, -1, 0), C['stone'][0]); t = p.part(box(x - 2, y - 3, w + 4, 3), C['stone'][2]); p.put(edge(t, 0, -1) | edge(t, -1, 0), C['stone'][0])
    for i in range(pots): q = p.part(box(x + 2 + i * 7, y - 9, 5, 6), C['roof'][2]); p.put(edge(q, -1, 0), C['roof'][0]); p.put(box(x + 1 + i * 7, y - 9, 7, 1), C['roof'][1])

# ---------------------------------------------------------------- the picture, layer by layer
def sky(C, fire=False):
    p = Pic(); every = box(0, 0, W, H)
    if not fire:
        f = lambda x, y: min(11.4, (max(0, y - 2) / 142) ** 1.35 * 10.6 * (1 - .3 * min(1, abs(x - 110) / 420)) + 2 * math.exp(-((x - 120) / 110) ** 2 - ((y - 134) / 26) ** 2) + (noise(x / 46, y / 3, 3) - .5) * 1.3)
        p.tone(every, C['sky'], f); p.runs(every, 9)
        for i in range(120):
            x, y = int(rnd(i, 1) * W), int(rnd(i, 2) ** 1.7 * 120); p.put({(x, y)}, 'fff4dc' if rnd(i, 3) > .82 else 'a8a4d8' if rnd(i, 4) > .4 else '6c6cb0')
            if rnd(i, 5) > .93: p.put(near({(x, y)}), '8a88c8')
        for x, y, w, n, s in ((20, 118, 190, 4, 1), (-20, 132, 150, 3, 2), (150, 126, 120, 2, 3), (330, 96, 160, 3, 4), (380, 112, 120, 2, 5), (60, 96, 90, 2, 6), (0, 146, 240, 3, 7)):  # thin clouds, lit from under
            for j in range(n):
                q = abs(j - n * .55) / n; a, b = x + w * (q * .7 + .16 * rnd(j, s)) * .8, x + w - w * (q * .7 + .16 * rnd(j, s, 2)) * .8; p.put({(i, y + j) for i in range(round(a), round(b))}, ('6a4a8c', 'b2668e', 'f29a84', 'ffc490')[min(3, j + 4 - n - (x > 300))])
    else:
        f = lambda x, y: 1 + (y / 175) ** 1.1 * 8 + 4.6 * math.exp(-((x - 250) / 150) ** 2 - ((y - 120) / 62) ** 2) + (noise(x / 34, y / 7 + x / 90, 3) - .5) * 5 + (noise(x / 11, y / 3, 9) - .5) * 1.4
        p.tone(every, C['sky'], f); p.runs(every, 5)
    return p
# as the mountain has him: forty pixels, his head on his paws, his wing over him like a blanket
SLEEPER = """
.................kk.....................
...............kkrRk....................
..............krwwdRk...................
.............krwwwwdRk.k................
...hk.......krwwwwwwdRkRk.k.............
..hhk......krwwwwvwwwdRrRkRk............
..hk.hk...krrwwwvwwwvwdrrrRrk...........
.khkhhk..krRrwwvwwwvwwwdrrrrRk..........
kRrkhkkkkrRrrwvwwwvwwwvwdrrrrrk.........
Rrrrrkrrrrrrrdwwwvwwwvwwwdrrrrrk........
Rrkkrrrrrdrrrrddwvwwwvwwwdrrrrrrk....kk.
errrrrrrdrrrrrrddddwwvwddrrrrrrrkk.kkRrk
kddddddddrRrrrrrrrddddddrrrrrrrrrrkRRrk.
.kkkkkkkddddddddddddddddddddddddddddkk..
"""
SLEEP = dict(k='4e2444', R='f08a72', r='b8465a', d='7e2e50', w='662a50', v='82385c', h='f0ccb0', e='ffb050')
def far_mount(C, fire=False):
    p = Pic(); m, T = mount(p, 292, 40, 1.56, C, 118 if not fire else 96, -1, 215, 46 if not fire else 62)
    if not fire:  # somebody large and red, asleep on its shoulder: you could take him for a rock
        p.stamp(184, 98, SLEEPER, SLEEP)
    b = under([(0, 152), (50, 146), (110, 150), (170, 143), (240, 150), (310, 145), (380, 151), (430, 144), (480, 148)]); q = {(x, y) for x, y in b if y > 160 or noise(x / 30, y / 2.2, 6) * 1.5 > 1.5 - (y - 142) / 16}; p.tone(q, C['mist'], lambda x, y: .4 + (y - 146) * .07, 1.5, (26, 2), 6); p.runs(b, 9); return p
FAR = [(-8 + i * 22 + int(rnd(i, 7) * 8), 133 + int(rnd(i, 8) * 11) + (4 if 150 < i * 22 < 330 else 0), 11 + int(rnd(i, 9) * 5)) for i in range(23)]
NEARER = [(20, 168, 18, 24, 'roof'), (190, 148, 17, 26, 'roof'), (240, 154, 18, 22, 'slate'), (294, 147, 18, 24, 'roof'), (336, 150, 17, 24, 'roof'), (446, 160, 19, 26, 'slate')]
def town(C, fire=False):
    p = Pic()
    for i, (x, y, w) in enumerate(FAR):  # far roofs, one behind the other
        g = p.part(poly((x - w, y + 10), (x, y), (x + w, y + 10), (x + w, 230), (x - w, 230)), C['far'][3], C['far'][5]); p.put({q for q in g if q[1] > y + 16 + noise(q[0] / 6, 1) * 5}, C['far'][4]); r = p.part(poly((x, y - 1), (x + 15, y - 1), (x + 15 + w, y + 11), (x + w + 1, y + 11)) | poly((x - w - 1, y + 11), (x, y - 1), (x + w + 1, y + 11), (x + w - 2, y + 11), (x, y + 2), (x - w + 2, y + 11)), C['far'][2], C['far'][5]); p.put({q for q in r if (q[0], q[1] - 1) not in r}, C['far'][0 if i % 3 else 1]); p.put({q for q in r if q[1] % 3 == 0 and q[0] > x}, C['far'][3])
        if i % 3 == 1: h = p.part(box(x + 9, y - 6, 4, 7), C['far'][3], C['far'][5]); p.put(edge(h, -1, 0), C['far'][1])
        p.put(box(x - 1, y + 7, 3, 4), C['far'][5])
    tower(p, C)
    for i, (x, y, w, d, k) in enumerate(NEARER): gable(p, C, x, y, w, int(w * .9), 240, d, -2, k, 2.6, 3, 5, 3, i, 2, False, C['far'][5]); p.put(box(x - 2, y + 11, 5, 6), C['pane'][3]); p.put(box(x, y + 11, 1, 6), C['beam'][2])
    return p
def town_lamps(base, k):
    """The far windows, a few more at each frame."""
    spots = [(x - 1, y + 7, 3, 4) for x, y, _ in FAR] + [(x - 2, y + 11, 5, 6) for x, y, *_ in NEARER]; order = sorted(range(len(spots)), key=lambda i: rnd(i, 3, 9)); out = []
    seen = [i for i in order if base.px.get((spots[i][0] + 1, spots[i][1] + 1)) in (DUSK['far'][5], DUSK['pane'][3])]
    for f in range(k):
        p = copy(base)
        for i in seen[:2 + round(len(seen) * f / (k - 1))]:
            x, y, w, h = spots[i]; spill(p, x + w / 2, y + h / 2, 7 if w < 5 else 10, 'ff9c50', box(x, y, w, h)); p.put(box(x, y, w, h), GLOW[2]); p.put(box(x, y + h - 2, w, 2), GLOW[3])
            if w > 3: p.put(box(x + 2, y, 1, h), 'c4683c')
        out.append(only(base, p, 0, 124, W, 66))
    return sheet(out)
def bell(p, C, x, y, deg, on=None):
    """The bell, hanging from (x, y), swung by `deg`."""
    B = lambda *q: turn(q, deg, (x, y)); m = fill(B((-2, 0, 1), (2, 0, 1), (3.6, 3), (4, 7), (6.4, 10, 1), (-6.4, 10, 1), (-4, 7), (-3.6, 3))); m = m if on is None else m & on
    p.put(near(m) & (on or near(m)), C['iron'][3]); p.put(m, C['bell'][1]); p.put(m - shift(m, -2, 0), C['bell'][2]); p.put(m - shift(m, 1, 0), C['bell'][0]); c = oval(*B((0, 11.4))[0], 1.4, 1.4); p.put(c if on is None else c & on, C['bell'][2])
def tower(p, C, x=150, y=60, bell_=True):
    """The bell tower, as on the title: slate spire, two arches, a clock."""
    b = p.part(box(x - 14, y + 58, 28, 150), C['wall'][3])
    for a, c in b: r = (c - y) // 5; i = (a - x + 40 + (r % 2) * 4) // 8; p.px[a, c] = C['wall'][max(1, min(5, math.floor(1.6 + (a - x + 14) * .09 + rnd(i, r, 4) * .9 + (1 if (c - y) % 5 == 4 else 0))))]
    p.put(edge(b, -1, 0), C['wall'][0]); t = p.part(box(x - 13, y + 42, 26, 14), C['wall'][3]); p.put({q for q in t if q[0] > x + 4}, C['wall'][4]); p.put(edge(t, -1, 0), C['wall'][0])
    ar = oval(x, y + 47, 9, 5) | box(x - 9, y + 47, 18, 9); p.part(ar, C['pane'][3], C['wall'][1]); p.put({q for q in ar if q[0] > x + 5}, C['iron'][3])
    if bell_: bell(p, C, x, y + 43, 0, ar)
    for h, w in ((56, 17), (40, 16)): c = p.part(box(x - w, y + h, 2 * w, 3), C['stone'][2]); p.put(edge(c, 0, -1) | edge(c, -1, 0), C['stone'][0])
    s = p.part(poly((x, y - 10), (x + 4, y + 14), (x + 18, y + 40), (x - 18, y + 40), (x - 4, y + 14)), C['slate'][3]); tiles(p, s, (x, y), (1, 0), (0, 1), 5, 4, C['slate'], 1.8, 3, 1, lambda a, b: a * .11); p.put(edge(s, -1, 0), C['slate'][0]); p.part(box(x - 1, y - 20, 2, 11), C['iron'][1]); p.part(box(x - 3, y - 16, 6, 2), C['iron'][1])
    c = p.part(oval(x, y + 72, 7, 7), C['stone'][1], C['beam'][2]); p.put(oval(x, y + 72, 5.4, 5.4), C['stone'][0]); p.put(stroke([(x, y + 72), (x, y + 68)]) | stroke([(x, y + 72), (x + 3, y + 74)]), C['beam'][3])
GOOSE = '''
..kkk...........
.kkkkk........k.
kk.kkk.....kkkk.
....kkk..kkkkk..
....kkkkkkkkkk..
....kkkkkkkkk...
.....kkkkkkk....
.......kkk......
kk......k......k
kkkkkkkkkkkkkkkk
kk......k......k
'''
MAIN = (376, 148, 24, 26)  # her window
SMALL = [(34, 172, 12, 16), (357, 192, 12, 16), (408, 192, 12, 16)]
def houses(C, fire=False):
    p = Pic()
    gable(p, C, 40, 128, 34, 37, 274, 70, -5, 'slate', 2.2, 3, 7, 5, 1); window(p, C, *SMALL[0], 7); chimney(p, C, 84, 106, 13, 26)
    gable(p, C, 318, 166, 21, 21, 274, -46, -3, 'roof', 2.6, 3.2, 6, 4, 2, 3, False)
    g, r = gable(p, C, 388, 94, 41, 45, 274, 74, -7, 'roof', 2, 2.6, 7, 5, 3); window(p, C, *MAIN, None, True, True); chimney(p, C, 430, 68, 15, 34, 2)
    c = p.part(oval(388.5, 124, 6, 6), C['beam'][1]); p.put(oval(388.5, 124, 4.6, 4.6), C['pane'][2]); p.put(box(388, 119, 1, 10) | box(384, 123, 10, 1), C['beam'][2])
    for w in SMALL[1:]: window(p, C, *w, 7)
    # her side wall: a window that looks at nothing, a lamp over the lane, ivy
    window(p, C, 446, 160, 12, 16); p.put(box(429, 150, 9, 1) | box(437, 150, 1, 3), C['iron'][3]); l = p.part(box(434, 153, 7, 9), C['iron'][1]); p.put(box(435, 154, 5, 7), C['pane'][1]); p.put(box(433, 152, 9, 1), C['iron'][0])
    for i in range(150):
        x, y = 466 + (rnd(i, 1, 4) - .5) * 30, 272 - rnd(i, 2, 4) ** .8 * 128; w = 15 * ((y - 130) / 130) ** .7
        if abs(x - 468) < w: q = oval(x, y, 2.6, 2.2); p.put(near(q), C['leaf'][5], set(p.px)); p.put(q, C['leaf'][3 if i % 3 else 2]); p.put(edge(q, -1, -1), C['leaf'][1 if i % 4 == 0 else 2])
    # a goose for a weathercock
    p.part(box(388, 82, 1, 9), C['iron'][2]); p.stamp(380, 72, GOOSE, {'k': C['iron'][2]}); G = {(380 + i, 72 + j) for j, r_ in enumerate(GOOSE.strip('\n').split('\n')) for i, ch in enumerate(r_) if ch == 'k'}; p.put(edge(G, -1, 0) | edge(G, 0, -1), C['iron'][0])
    return p
def ridge(C, fire=False):
    """The roof next to ours: the cat's."""
    p = Pic(); m = poly((116, 158), (330, 158), (358, 270), (84, 270)); p.part(m, C['roof'][3])
    dark = (lambda s, t: t * .02 + max(0, s - 90) * .004) if not fire else (lambda s, t: 1 + t * .024 - 2.1 * math.exp(-((s - 100) / 70) ** 2 - (t / 26) ** 2)); tiles(p, m, (116, 158), (1, 0), (0, 1), 11, 8, C['roof'], 2.5, 12, 1.5, dark)
    for x, y, w in ((262, 206, 9), (150, 222, 12), (294, 230, 7), (232, 246, 10), (166, 182, 6)):  # moss, where one row looks out from under another
        q = fill([(x, y + 1), (x + w * .3, y - 1.4), (x + w * .7, y - .6), (x + w, y + 1), (x + w * .8, y + 3.4), (x + w * .45, y + 2.6), (x + w * .2, y + 4)]); p.put(q, C['leaf'][3], m); p.put(edge(q, 0, -1), C['leaf'][1]); p.put(edge(q, 0, 1), C['roof'][5])
    for i in range(20): b = p.part(fill([(114 + i * 10.8, 160.4), (115 + i * 10.8, 155), (120 + i * 10.8, 153.4), (124.4 + i * 10.8, 155), (125.4 + i * 10.8, 160.4)]), C['roof'][2]); p.put(edge(b, 0, -1), C['roof'][0]); p.put({q for q in b if q[1] > 158}, C['roof'][4])
    for a, b in (((116, 160), (84, 270)), ((330, 160), (358, 270))): e = p.part(brush([a, b], 3, 3, 3), C['beam'][2]); p.put(edge(e, -1, 0), C['roof'][0 if a[0] < 200 else 2])
    # the sweep's ladder
    for a in (306, 316): e = p.part(poly((a, 159), (a + 2, 159), (a + 8, 270), (a + 6, 270)), C['beam'][1]); p.put(edge(e, -1, 0), C['roof'][1])
    for k in range(14): y = 165 + k * 8; e = p.part(box(307 + round((y - 159) * .054), y, 10, 2), C['beam'][1]); p.put(edge(e, 0, -1), C['roof'][1])
    # a dormer: ours, perhaps
    x, y = DORMER[0] - 8, DORMER[1] - 14; f = p.part(poly((x, y + 14), (x + 15, y), (x + 30, y + 14), (x + 30, y + 42), (x, y + 42)), C['wall'][3]); p.put({q for q in f if q[0] > x + 22}, C['wall'][4]); p.put({q for q in f if q[1] < y + 6 + abs(q[0] - x - 14.5) * .95}, C['wall'][5])
    for a in (-1, 1): e = p.part(poly((x + 15, y - 6), (x + 15 + a * 21, y + 13), (x + 15 + a * 21, y + 17), (x + 15, y - 1)), C['roof'][2 if a < 0 else 3]); p.put(edge(e, 0, -1), C['roof'][0 if a < 0 else 1]); p.put({q for q in e if (q[0] - x) % 5 == 0}, C['roof'][4])
    window(p, C, *DORMER); chimney(p, C, 280, 130, 19, 30, 2); return p
DORMER = (180, 186, 14, 15)

# ---------------------------------------------------------------- what lives: little pictures over the big one
def spill(p, cx, cy, r, c, but=(), low=0, on=None, seed=3):
    """Lamplight on what is round it: two rings, their edges broken along the rows."""
    for x in range(int(cx - r * 1.2), int(cx + r * 1.2) + 1):
        for y in range(int(cy - r), int(cy + r) + 1):
            if (x, y) in p.px and (x, y) not in but and (on is None or (x, y) in on) and p.px[x, y] != INK:
                d = math.hypot((x + .5 - cx) / 1.15, y + .5 - cy + (low if y > cy else 0)) / r + (noise(x / 5, y / 1.6, seed) - .5) * .28
                if d < 1: p.px[x, y] = mix(p.px[x, y], c, .42 if d < .5 else .26 if d < .76 else .12)
def only(base, p, x, y, w, h):
    """The pixels of `p` that are not the base's, from the corner (x, y)."""
    o = Pic(w, h); o.px = {(a - x, b - y): c for (a, b), c in p.px.items() if x <= a < x + w and y <= b < y + h and base.px.get((a, b)) != c}; return o
def copy(p): q = Pic(p.w, p.h); q.px = dict(p.px); return q
def pane(p, x, y, w, h, n, cross=True):
    """Somebody lights the lamp: `n` 0 a flicker, 1 lit."""
    G = GLOW[2:] if n == 0 else GLOW
    for a, b in box(x, y, w, h): d = math.hypot((a + .5 - x - w / 2) / w, (b + .5 - y - h * .6) / h); p.px[a, b] = G[min(3, math.floor(d * 5))]
    if cross: p.put(box(x + w // 2, y, 1, h) | box(x, y + h // 2 - 1, w, 1), 'c4683c' if n else '8a4a44')
    p.put(box(x - 3, y + h + 1, w + 6, 1), GLOW[2] if n else GLOW[4]); p.put(box(x - 1, y, 1, h) | box(x + w, y, 1, h), GLOW[4 if n else 5])
def lamp(base, w, reach=17, cross=True):
    """A window's two frames, with the light it throws on its own wall."""
    x, y, a, b = w; R = reach + 6; out = []
    for n in (0, 1): p = copy(base); spill(p, x + a / 2, y + b / 2, reach * (.7 + .3 * n), 'ff9c50', box(x, y, a, b)); pane(p, x, y, a, b, n, cross); out.append(only(base, p, x - R, y - R, a + 2 * R, b + 2 * R))
    return sheet(out), (x - R, y - R)
def smoke(w, h, k, cols, seed=0, wind=10, fat=5.0, n=7):
    """A chimney's: puffs that rise, roll, thin out and are gone. It goes round without a seam."""
    out = []
    for f in range(k):
        p = Pic(w, h); puffs = []
        for i in range(n): u = (i + f / k) / n; puffs.append((u, w * .35 + wind * u ** 1.4 + math.sin(u * 7 + seed) * 3.4 * u ** .6, h - 3 - u * (h - 8), 1.6 + fat * math.sin(math.pi * min(1, u * 1.04) ** .7) ** .9 * (.8 + .4 * rnd(i, seed))))
        for u, x, y, r in sorted(puffs, reverse=True):
            m = oval(x, y, r * 1.12, r); j = min(len(cols) - 3, int(u * (len(cols) - 2))); p.put(m, cols[j + 1]); p.put(m - shift(m, -1.0, -1), cols[j + 2]); p.put(m - shift(m, 1, 1), cols[j])
        p.px = {q: c for q, c in p.px.items() if isinstance(q[0], int)}; out.append(p)
    return sheet(out)

def leave(n, layers, j):
    out = os.path.join(HERE, str(n)); os.makedirs(out, exist_ok=True)
    for i, (p, d) in enumerate(layers): save(p, f'{out}/{i}.png')
    json.dump({'layers': [[f'{i}.png', d] for i, (_, d) in enumerate(layers)], **j}, open(f'{out}/{n}.json', 'w'), indent=1)
def shutters(p, C, k):
    """Her two shutters, `k` from 1 (flat on the wall) through 0 (edge on) to -1 (shut)."""
    x, y, w, h = MAIN; n = round(abs(k) * 12)
    for s in (-1, 1):
        hinge = x - 2 if s < 0 else x + w + 1; a = (hinge - n if s < 0 else hinge + 1) if k > 0 else (hinge + 1 if s < 0 else hinge - n); m = box(a, y - 1, max(2, n), h + 2); m = p.ink(m, C['leaf'][2]); p.put({q for q in m if q[1] % 3 == 0}, C['leaf'][3]); p.put(edge(m, -1, 0), C['leaf'][1])
        if n > 7: p.stamp(a + n // 2 - 2, y + 7, 'kk.kk\nkkkkk\n.kkk.\n..k..', {'k': C['pane'][3] if k > 0 else GLOW[2]})
def evening(base, C):
    """She looks at the mountain, and shuts it out."""
    from cast import old
    x, y, w, h = MAIN; out = []; X, Y, A, B = x - 34, y - 26, w + 68, h + 52
    for i, k in enumerate((1, 1, 1, .7, .12, -.35, -.72, -1)):
        p = copy(base); open_ = 1 if k > 0 else 1 + k; sp = 34 * (.35 + .65 * open_) if k > -1 else 9; spill(p, x + w / 2, y + h / 2, sp, 'ff9c50', box(x, y, w, h)); pn = box(x, y, w, h)
        for a, b in pn: d = math.hypot((a - x - 19) / 24, (b - y - 5) / 26); p.px[a, b] = GLOW[min(4, math.floor(d * 4.4))]
        p.put(box(x, y + 9, 5, 1), GLOW[4]); p.put(box(x + 1, y + 5, 2, 4) | box(x + 4, y + 7, 1, 2), GLOW[4]); o = Pic(); old(o, x + 4 - (i == 1), y + 9 + (i > 2)); p.put({q for q in near(set(o.px)) if q in pn}, '7c3c4c'); 
        for q, c in o.px.items():
            if q in pn: p.px[q] = c
        p.put(box(x - 1, y - 1, w + 2, 1) | box(x - 1, y, 1, h) | box(x + w, y, 1, h), GLOW[4]); shutters(p, C, k)
        if 2 <= i <= 5:  # her arms, out to them
            for s in (-1, 1):
                r = {2: 20, 3: 18, 4: 12, 5: 8}[i]; q = brush([(x + 12 + s * 5, y + 22), (x + 12 + s * (r + 5) / 2, y + 21), (x + 12 + s * r, y + 17)], 5, 4.4, 4); p.ink(q, 'b493dc'); p.put(edge(q, 0, 1), '8468b4'); p.ink(oval(x + 12 + s * (r + 1), y + 16, 2, 2), 'fbd3a4')
        p.put(box(x - 3, y + h + 1, w + 6, 1), GLOW[2] if k > -.5 else base.px[x, y + h + 1]); out.append(only(base, p, X, Y, A, B))
    return sheet(out), (X, Y)
def hang(base):
    """The lamp over the lane."""
    out = []
    for k in (0, 1): p = copy(base); m = box(435, 154, 5, 7); spill(p, 437.5, 158, 17 + k, 'ff9c50', box(433, 152, 9, 10)); p.put(m, GLOW[2]); p.put(box(436, 155, 3, 5), GLOW[1]); p.put(box(437, 156 - k, 1, 4), GLOW[0]); out.append(only(base, p, 418, 138, 40, 44))
    return sheet(out), (418, 138)
def snore(k=8, w=16, h=30):
    """What his nose sends up: a thread, no more."""
    out = []
    for f in range(k):
        p = Pic(w, h)
        for i in range(5): u = (i + f / k) / 5; r = .7 + 1.7 * math.sin(math.pi * min(1, u * 1.1)); p.put(oval(3 + 7 * u + 1.6 * math.sin(u * 8), h - 2 - u * (h - 6), r, r), ('ffb08a', 'e0909a', 'b878a0', '8a689c', '6a5c94')[min(4, int(u * 5))])
        out.append(p)
    return sheet(out)
def one():
    from cast import cat
    C = DUSK; L = [sky(C), far_mount(C), town(C), houses(C), ridge(C)]; out = HERE + '/1/'; S = []
    def add(name, sh, frames, at, over, **k): save(sh, out + name + '.png'); S.append({'file': name + '.png', 'frames': frames, 'at': list(at), 'depth': DEPTH[over], 'over': over, **k})
    add('town_lamps', town_lamps(L[2], 6), 6, (0, 124), 2, on=.4, beat=[1.2, 1.2, 1.1, 1.1, 1.1, 9])
    grey = 'e8b0ac b888ac 8c70a2 6c5c98 544c88 443f7a'.split()
    add('smoke_far', smoke(30, 46, 8, grey, 2, 9, 3.6), 8, (78, 50), 3, fps=5); add('smoke_right', smoke(34, 56, 8, grey, 5, 12, 4.4), 8, (424, 6), 3, fps=5)
    sh, a = evening(L[3], C); add('evening', sh, 8, a, 3, on=1.2, beat=[1.1, .5, .35, .3, .22, .25, .3, 9])
    for i, (w, on, r) in enumerate(((SMALL[0], .7, 17), (SMALL[2], 2.6, 17), (SMALL[1], 5.2, 17))): sh, a = lamp(L[3], w, r); add(f'lamp{i}', sh, 2, a, 3, on=on, fps=7)
    sh, a = hang(L[3]); add('hang', sh, 2, a, 3, on=1.9, fps=6); add('snore', snore(), 8, (180, 80), 1, fps=4)
    sh, a = lamp(L[4], DORMER, 26); add('dormer', sh, 2, a, 4, on=4.0, fps=7)
    add('smoke_near', smoke(40, 70, 8, grey, 1, 14, 5.6), 8, (276, 56), 4, fps=5)
    add('cat', sheet([cat(i / 8) for i in range(8)] + [cat(0, -1)]), 9, (212, 124), 4, beat=[.5, .16, .2, .16, .3, .16, .2, .16, .9])
    leave(1, list(zip(L, DEPTH)), {'camera': [[14, 30, 0], [16, 28, 1.2], [30, 0, 6.9]], 'sheets': S, 'lights': []})
DEPTH = (.04, .12, .36, .62, 1)
def burst(base, C):
    """The same shutters, from the inside, all at once; and she is the only one who does not look surprised."""
    from cast import old
    x, y, w, h = MAIN; out = []; X, Y, A, B = x - 34, y - 26, w + 68, h + 52
    for k in (-1, -.3, .5, 1, .8, 1):
        p = copy(base); pn = box(x, y, w, h); open_ = k > 0
        if open_: spill(p, x + w / 2, y + h / 2, 30, 'ff9c50', pn)
        for a, b in pn: d = math.hypot((a - x - 19) / 24, (b - y - 5) / 26); p.px[a, b] = GLOW[min(5, 1 + math.floor(d * 4.4))]
        o = Pic(); old(o, x + 3, y + 9 + (0 if k == 1 else 1), True); p.put({q for q in near(set(o.px)) if q in pn}, '5a2030'); p.px.update({q: c for q, c in o.px.items() if q in pn})
        p.put(box(x - 1, y - 1, w + 2, 1) | box(x - 1, y, 1, h) | box(x + w, y, 1, h), GLOW[4]); shutters(p, C, k); out.append(only(base, p, X, Y, A, B))
    return sheet(out), (X, Y)
def ring(C, k=8, x=150, y=60):
    """The belfry, and the bell going from side to side."""
    out = []
    for f in range(k): p = Pic(24, 20); ar = shift(oval(x, y + 47, 9, 5) | box(x - 9, y + 47, 18, 9), 12 - x, -y - 40); p.put(ar, C['pane'][3]); p.put({q for q in ar if q[0] > 17}, C['iron'][3]); bell(p, C, 12, 3, 40 * math.sin(2 * math.pi * f / k), ar); out.append(p)
    return sheet(out)
def seven():
    from wings import beats, body, throat, faces, breath, blaze
    from cast import fury
    C = FIRE; L = [sky(C, True), far_mount(C, True), town(C, True), houses(C, True), ridge(C, True)]; out = HERE + '/7/'; S = []
    for w in SMALL + [(446, 160, 12, 16)]: spill(L[3], w[0] + w[2] / 2, w[1] + w[3] / 2, 15, 'ff9c50', box(*w)); pane(L[3], *w, 1)
    spill(L[4], DORMER[0] + 7, DORMER[1] + 7, 24, 'ff9c50', box(*DORMER)); pane(L[4], *DORMER, 1)
    def add(name, sh, frames, at, over, **k): save(sh, out + name + '.png'); S.append({'file': name + '.png', 'frames': frames, 'at': list(at), 'depth': k.pop('depth', DEPTH[over]), 'over': over, **k})
    # Fafnyr: what he does in six seconds. He roars, and the shutters fly; he fills his chest; he shows them
    air = [[0, 10, 0], [0, 14, .85], [0, 9, 1.05], [2, 10, 1.6], [6, 6, 2.05], [-3, 12, 2.2], [0, 13, 3.0], [0, 10, 4.1], [0, 13, 5.2], [0, 10, 6.65]]; go = lambda x, y: [[a + x, b + y, t] for a, b, t in air]
    for n, side in (('wing_l', 0), ('wing_r', 1)): sh, k, a = beats(side); add(n, sh, k, go(*a)[0][:2], 1, depth=.2, fps=5, path=go(*a))
    bod = body(); save(bod, out + 'body.png'); S.append({'file': 'body.png', 'frames': 1, 'at': [0, 10], 'path': go(0, 0), 'depth': .2, 'over': 1}); sh, k, a = throat(bod); add('throat', sh, k, go(*a)[0][:2], 1, depth=.2, on=1.45, beat=[.12, .14, .16, .16, 1.9, .2, .2, .2, .2], gone=True, path=go(*a), shine=True)
    sh, a = faces([(-7, 0), (-20, 0), (-32, 0), (-20, 0), (-9, 0), (-5, 0), (-24, 0), (-33, 0), (-22, 0), (-10, 0), (-7, 0), (-7, 1), (-7, 0)]); add('head', sh, 13, go(*a)[0][:2], 1, depth=.2, on=0, beat=[.8, .07, .55, .1, .3, .28, .06, 1.95, .1, .12, .75, .13, 9], path=go(*a))
    fr = [breath(i, 4, .12 + i * .16) for i in range(5)] + [breath(i % 4, 4) for i in range(5, 14)] + [breath(i % 4, 4, 1, (i - 13) * .24) for i in range(14, 18)]
    add('breath', sheet(fr), len(fr), (0, 45), 1, depth=.2, on=2.18, fps=9, gone=True, shine=True)
    add('fire_a', blaze(52, 58, 8, 1, 4), 8, (238, 106), 1, depth=.3, fps=9, shine=True); add('fire_b', blaze(52, 50, 8, 5, 4), 8, (292, 114), 1, depth=.3, fps=9, shine=True); add('fire_c', blaze(114, 78, 8, 8, 7), 8, (15, 54), 2, on=3.0, loop=True, fps=9, shine=True); add('fire_d', blaze(34, 40, 8, 3, 3), 8, (116, 118), 2, on=3.2, loop=True, fps=9, shine=True)
    add('bell', ring(C), 8, (138, 100), 2, fps=9); sh, a = burst(L[3], C); add('burst', sh, 6, a, 3, on=0, beat=[1.05, .07, .07, .1, .1, 9])
    add('cat', sheet([fury(i / 4) for i in range(4)]), 4, (227, 119), 4, fps=9)
    leave(7, list(zip(L, DEPTH)), {'camera': [[24, 4, 0], [23, 8, .95], [25, 9, 1.05], [21, 8, 1.15], [23, 9, 1.3], [23, 11, 2.2], [26, 12, 2.3], [20, 10, 2.42], [25, 12, 2.54], [22, 11, 2.7], [22, 14, 6.65]], 'sheets': S, 'lights': [], 'embers': {'over': 4, 'flakes': 80, 'wind': -18, 'rise': 30, 'color': 'ffb850'}})
if __name__ == '__main__':
    for n in sys.argv[1:] or ('1', '7'): {'1': one, '7': seven}[n]()
