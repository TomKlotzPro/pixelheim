"""The sky, its sun and its moon, and the clouds that drift over it, lit from below."""
from paint import *

def streak(p, x, y, w, rows, cols, seed):
    """A thin cloud: a few long strokes one under the other, light under dark."""
    for j in range(rows):
        k = abs(j - rows * .55) / rows; a = x + w * (k * .7 + .16 * rnd(j, seed)) * .8; b = x + w - w * (k * .7 + .16 * rnd(j, seed, 2)) * .8
        p.put({(i, y + j) for i in range(round(a), round(b))}, cols[min(len(cols) - 1, max(0, rows - 1 - j))])

def sky():
    p = Layer(); (sx, sy), (mx, my) = SUN, MOON; every = box(0, 0, W, H)
    def f(x, y):
        r = math.hypot((x - sx) / 2.5, y - sy); m = math.hypot(x + .5 - mx, y + .5 - my)
        if math.hypot((x - sx) / 1.5, y - sy) < 13: return 11.5
        v = (min(y, 156) / 150) ** 1.2 * 8.9 + 3 * math.exp(-(r / 44) ** 2)
        v += 1.1 * math.exp(-((x - mx) / 46) ** 2 - ((y - my + 6) / 9) ** 2)  # a soft swell of light where the moon will be
        return 8.5 if m < 9.6 else v + (noise(x / 40, y / 3, 3) - .5) * (.7 if 56 < y < 96 and 160 < x < 400 else 1.5)
    p.tone(every, SKY, f); p.runs(every, 9)
    p.put(oval(mx, my, 9.5, 9.5), MOONC[3]); d = oval(mx, my, 7.5, 7.5); p.put(d, MOONC[0]); p.put(d - shift(d, -1, -1), MOONC[1])
    for q in ((-3, -2.6, 2.6, 1.9), (1.6, -3.4, 1.8, 1.4), (2.4, .4, 2.2, 1.7), (-1, 3, 2.2, 1.5)): p.put(oval(mx + q[0], my + q[1], q[2], q[3]), MOONC[2], d)
    p.put(oval(sx, sy, 11, 11), SUNC[2]); p.put(oval(sx, sy, 9.5, 9.5), SUNC[1]); p.put(oval(sx, sy, 7.6, 7.6), SUNC[0])
    return p

def great_bank(p):
    """Asleep on the sea, to the left: quiet inside (the menu stands there), its edge on fire towards the sun. It stands with the mountains, so the clouds and the stars pass behind it."""
    heads = [(-4, 104, 18, 14), (12, 97, 14, 12), (28, 102, 13, 10), (43, 98, 12, 10), (56, 91, 12, 11), (68, 96, 11, 9), (80, 87, 12, 10), (93, 84, 13, 12), (106, 93, 11, 9), (117, 101, 10, 7), (129, 97, 11, 9), (142, 92, 12, 11), (155, 102, 10, 8), (168, 108, 11, 9.4), (180, 118, 9, 7.4), (191, 124, 9, 8), (197, 135, 8, 6.6), (199, 145, 9, 6)]
    small = [(20, 88, 6, 5), (50, 83, 5, 4), (63, 86, 5, 4), (85, 77, 6, 5), (97, 74, 6, 5), (103, 82, 5, 4), (124, 91, 5, 4), (136, 83, 6, 5), (147, 84, 6, 5), (153, 92, 5, 4), (164, 98, 6, 5), (173, 101, 5.4, 5), (178, 109, 5, 4), (188, 115, 5.6, 5), (196, 119, 5, 4.4), (199, 129, 4.6, 4), (203, 139, 4, 3.4)]
    ys = heights([(a[0], a[1]) for a in heads[:-1]] + [(201, 148)]); whole = {(x, y) for x, h in ys.items() for y in range(round(h), SEA + 1) if x < 202}
    whole = {(x, y) for x, y in whole | {q for a in heads + small for q in oval(*a)} if x >= 0 and y <= SEA}; form = {}
    for a in small + heads:  # each roll before the last
        for x, y in oval(*a) & whole: u, v = (x + .5 - a[0]) / a[2], (y + .5 - a[1]) / a[3]; form[x, y] = u * .7 - v * .6 + math.sqrt(max(0, 1 - u * u - v * v)) * .25
    for x, y in whole:
        k = form.get((x, y), 0) + (noise(x / 5, y / 2, 8) - .5) * .3; way = (.9, -.5) if x > 150 else (.55, -.84); d = next((i for i in range(1, 16) if (round(x + way[0] * i), round(y + way[1] * i)) not in whole), 16)
        low = 4 if noise(x / 34, y / 5, 12) > .62 else 3
        p.px[x, y] = BANK[0 if d < 2 and k > -.1 else 1 if d < 3.4 + 3 * k else 2 if d < 7 + 7 * k else low if y > 112 else 4 if k < -.12 else 3]
    p.runs({q for q in whole if q[1] > 110}, 5); p.tidy(whole)
    for x, y in whole:  # where it stands before the sun, its edge burns all the way down
        if x > 164 and y > 104:
            d = next((i for i in range(1, 9) if (round(x + .97 * i), round(y - .26 * i)) not in whole), 9); u = noise(x / 5, y / 2.4, 41)
            if d < 3 + 5 * u: p.px[x, y] = BANK[0 if d < 1.6 + u else 1 if d < 2.4 + 2.6 * u else 2]
    for a in ((204, 131, 54, 2, 5), (198, 142, 84, 3, 6), (190, 147, 110, 2, 7), (262, 138, 66, 2, 8), (236, 126, 36, 1, 9)): streak(p, *a[:4], [BANK[1], BANK[2], BANK[2]], a[4])
    p.put(box(0, SEA + 1, 200, 20), BANK[3])  # behind the sea, should the two layers part

def drift(p, x0, x1, base, h, cols, seed, tops):
    """A long cloud lit from below: its flat foot alight, heaps above it, each with a glowing underside and a cool back; its ends torn by the wind."""
    w = x1 - x0; t = Layer(w + 1, p.h)  # drawn by itself first, so that nothing breaks where the layer wraps
    def high(x):
        u = 2 * (x - x0) / w - 1; return (max(a * math.exp(-((u - c) / b) ** 2) for c, a, b in tops) * .8 + .2) * max(0, 1 - abs(u) ** 4) - .06
    def dens(x, y, fine=1):
        v = (base - y + round(noise(x / 24, 3, seed + 7) * 5 - 4) * 1.5) / h
        return high(x) - max(0, v) + (noise(x / 17, y / 6.4, seed) - .5) * .56 + (noise(x / 8, y / 3.6, seed + 1) - .5) * .26 + fine * ((noise(x / 26, y / 1.2, seed + 2) - .5) * .2 + min(0, v) * 40)
    m = {(x, y) for x in range(round(x0), round(x1)) for y in range(round(base - h * 1.3), round(base) + 3) if dens(x, y) > 0}
    left = set(m)
    while left:  # no crumbs in the sky
        a = [left.pop()]; one = set(a)
        while a: q = a.pop(); n = near({q}) & left; left -= n; one |= n; a += n
        if len(one) < 26: m -= one
    for x, y in m:
        v = max(0, (base - y) / h); g = dens(x, y - 2.6, 0) - dens(x, y + 2.6, 0) + 5.2 / h * (v > 0); hang = next((i for i in range(1, 7) if (x, y + i) not in m), 7)
        k = 3.7 - g * 6.6 - (1 - v) * 1.1 + v * 1.7 + (noise(x / 22, y / 1.6, seed + 5) - .5) * 1.2 - ((3.6 if hang == 1 else 2.2) * noise(x / 13, y / 9, seed + 6) if hang < 3 else 0)
        t.px[x - x0, y] = cols[max(0, min(len(cols) - 1, math.floor(k)))]
    q = set(t.px); t.runs(q, 6); t.tidy(q); p.px.update({((x + x0) % p.w, y): c for (x, y), c in t.px.items()})

def cumulus(p, x0, x1, base, tops, cols, seed, way=(-.72, -.4)):
    """A heap of cloud far off: `tops` its towers (where along it, how high, how wide); the side to the sun on fire, the rest quiet."""
    w = x1 - x0; high = lambda u: max(2, max(h * math.exp(-((u - a) / b) ** 2) for a, h, b in tops) * (1 - abs(2 * u - 1) ** 5)); heads = []; x = x0 + 3
    while x < x1 - 2: h = high((x - x0) / w); r = 3.4 + 4.2 * rnd(round(x), seed) + h * .09; heads.append((x, base - h + r * .5, r * 1.15, r)); x += r * (.9 + .5 * rnd(round(x), seed, 2))
    for i in range(len(heads) * 2): a = heads[i % len(heads)]; heads.append((a[0] + (rnd(i, seed, 3) - .5) * 9, a[1] + (base - a[1]) * (.25 + .5 * rnd(i, seed, 4)), a[2] * 1.05, a[3] * .9))
    whole = {(x, y) for x in range(round(x0), round(x1)) for y in range(round(base - high((x - x0) / w)), round(base))} | {q for a in heads for q in oval(*a)}; whole = {(x, y) for x, y in whole if y < base - noise(x / 9, 1, seed) * 2.4}; form = {}
    for a in sorted(heads, key=lambda a: a[1]):
        for x, y in oval(*a) & whole: u, v = (x + .5 - a[0]) / a[2], (y + .5 - a[1]) / a[3]; form[x, y] = u * way[0] + v * way[1] + math.sqrt(max(0, 1 - u * u - v * v)) * .3
    for x, y in whole:
        k = form.get((x, y), 0) + (noise(x / 5, y / 1.8, seed) - .5) * .4; d = next((i for i in range(1, 15) if (round(x + way[0] * i), round(y + way[1] * i)) not in whole), 15); low = base - y
        t = 0 if d < 2 and k > .7 * noise(x / 3, y / 3.4, seed + 9) else 1 if d < 3 + 4 * k else 2 if d < 6 + 8 * k else 3 if k > .1 else 4 if k > -.45 or low < 4 else 5
        p.px[x % p.w, y] = cols[min(t, 1 if low < 1.6 else 2 if low < 3 + 2 * noise(x / 6, 2, seed) else 5)]
    q = {(x % p.w, y) for x, y in whole}; p.runs(q, 3); p.tidy(q)
def clouds_far():
    p = Layer(840, H, True)
    for a in ((228, 344, 139, ((.3, 26, .16), (.62, 36, .15), (.86, 14, .16)), 1), (470, 606, 128, ((.22, 16, .16), (.5, 34, .14), (.76, 24, .14)), 3), (640, 716, 116, ((.4, 13, .3),), 4), (738, 826, 130, ((.3, 14, .2), (.66, 24, .18)), 5)): cumulus(p, *a[:4], FARC, a[4] * 17)
    for a in ((176, 104, 60, 3, 1), (346, 101, 60, 2, 2), (20, 97, 60, 2, 3), (570, 100, 70, 3, 4), (700, 104, 60, 2, 5)): streak(p, *a[:4], FARC[1:4], a[4])
    return p
NEAR = ((-44, 190, 60, 46, 1, ((-.42, .62, .3), (.05, 1, .26), (.5, .6, .34))), (200, 340, 50, 26, 9, ((-.3, .7, .4), (.3, 1, .36))), (380, 610, 60, 50, 3, ((-.5, .6, .3), (-.08, .8, .24), (.3, 1, .28), (.68, .5, .3))), (622, 792, 55, 32, 14, ((-.35, 1, .34), (.3, .7, .4))))  # from, to, foot, height, seed, and its heaps: where, how high, how wide
def clouds_near():
    p = Layer(840, H, True)
    for *a, seed, tops in NEAR: drift(p, *a, NEARC, seed * 31, tops)
    for a in ((176, 57, 60, 3, 1), (330, 52, 60, 3, 2), (590, 58, 60, 3, 3), (270, 58, 34, 2, 4), (770, 50, 50, 3, 5), (150, 30, 90, 3, 6), (560, 24, 80, 3, 7)): streak(p, *a[:4], NEARC[1:4], a[4])
    return p
