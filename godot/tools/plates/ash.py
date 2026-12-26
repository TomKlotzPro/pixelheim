"""Chapter plates 0, 1, 7, 9 and 10: ink and wash for the courier's book, 184 by 136 art pixels, shown at 3x.
`python3 godot/tools/plates/ash.py [n ...]` paints them into godot/assets/ui/book/plates/. Needs Pillow and the portraits' kit."""
import math, os, random, sys
from PIL import Image, ImageDraw
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.append(f'{HERE}/../portraits')
from kit import curve, turn
W, H = 184, 136
INK = '2a1a1c'

def rgb(c): return tuple(int(c[i:i + 2], 16) for i in (0, 2, 4)) if isinstance(c, str) else tuple(c)
def mix(a, b, t): a, b = rgb(a), rgb(b); return tuple(round(p + (q - p) * t) for p, q in zip(a, b))

def _drawn(box, draw, S=4):
    x0, y0, x1, y1 = (max(-12, math.floor(box[0]) - 2), max(-12, math.floor(box[1]) - 2), min(W + 12, math.ceil(box[2]) + 2), min(H + 12, math.ceil(box[3]) + 2))
    if x1 <= x0 or y1 <= y0: return set()
    im = Image.new('L', ((x1 - x0) * S, (y1 - y0) * S)); draw(ImageDraw.Draw(im), lambda x, y: ((x - x0) * S, (y - y0) * S), S)
    d = im.resize((x1 - x0, y1 - y0), Image.BOX).load()
    return {(x, y) for x in range(x0, x1) for y in range(y0, y1) if d[x - x0, y - y0] >= 128}

def box(pts, r=0): return min(p[0] for p in pts) - r, min(p[1] for p in pts) - r, max(p[0] for p in pts) + r, max(p[1] for p in pts) + r

def fill(pts):
    """A smooth shape; (x, y, 1) is a sharp corner."""
    c = curve(pts); return _drawn(box(c), lambda d, at, S: d.polygon([at(*q) for q in c], fill=255))

def flat(pts): return _drawn(box(pts), lambda d, at, S: d.polygon([at(*q[:2]) for q in pts], fill=255))

def brush(pts, a, b, c):
    """A tapered stroke: its widths at the start, the middle and the end."""
    path = curve(pts, False, 16)
    def draw(d, at, S):
        for i, (x, y) in enumerate(path):
            t = i / (len(path) - 1); w = (a * (1 - t) * (1 - 2 * t) + 4 * b * t * (1 - t) + c * t * (2 * t - 1)) / 2
            if w > 0: d.ellipse((*at(x - w, y - w), *at(x + w, y + w)), fill=255)
    return _drawn(box(path, max(a, b, c)), draw)

def oval(cx, cy, rx, ry): return {(x, y) for x in range(math.floor(cx - rx), math.ceil(cx + rx) + 1) for y in range(math.floor(cy - ry), math.ceil(cy + ry) + 1) if ((x + .5 - cx) / rx) ** 2 + ((y + .5 - cy) / ry) ** 2 <= 1}

def stroke(pts):
    """A pen line, one pixel, its elbows taken out."""
    path = []
    for x, y in curve(pts, False, 24):
        q = (math.floor(x), math.floor(y))
        if not path or path[-1] != q: path.append(q)
    i = 1
    while i < len(path) - 1:
        a, b = path[i - 1], path[i + 1]
        if abs(a[0] - b[0]) == 1 and abs(a[1] - b[1]) == 1: del path[i]
        else: i += 1
    return set(path)

def near(m): return {(x + a, y + b) for x, y in m for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1))} - m

def noise(scale, seed):
    """Smooth noise over the plate, 0 to 1."""
    r = random.Random(seed); w, h = int(W / scale) + 4, int(H / scale) + 4
    im = Image.new('L', (w, h)); im.putdata([r.randrange(256) for _ in range(w * h)]); d = im.resize((int(w * scale), int(h * scale)), Image.BICUBIC).load()
    return lambda x, y: d[max(0, min(W + 9, x)), max(0, min(H + 9, y))] / 255

class Plate:
    most = 44
    def __init__(s): s.px, s.thin = {}, set()
    def put(s, m, c, on=None):
        c = rgb(c)
        for q in m:
            if 0 <= q[0] < W and 0 <= q[1] < H and (on is None or q in on): s.px[q] = c; s.thin.discard(q)
        return m
    def part(s, m, c, line=INK):
        """A thing in front: inked round, then its colour."""
        s.put(near(m), line); return s.put(m, c)
    def cel(s, m, tones, by=(1, 1), deep=3, line=INK):
        """A thing in four tones, light to dark, the light coming from the side `by` points away from."""
        if line: s.put(near(m), line)
        s.put(m, tones[1]); a, b = by; c, d = round(a * deep), round(b * deep); a, b = round(a), round(b)
        s.put({(x, y) for x, y in m if (x + c, y + d) not in m}, tones[2]); s.put({(x, y) for x, y in m if (x - a, y - b) not in m}, tones[0]); s.put({(x, y) for x, y in m if (x + a, y + b) not in m}, tones[3]); return m
    def tint(s, m, c, k):
        """Light or shade laid over what is there."""
        for q in m:
            if q in s.px: s.px[q] = mix(s.px[q], c, k)
    def rows(s, x, y, text, pal):
        for j, r in enumerate(text):
            for i, ch in enumerate(r):
                if ch not in '. ' and 0 <= x + i < W and 0 <= y + j < H: s.px[(x + i, y + j)] = rgb(pal[ch])
    def image(s):
        """The picture, its colours brought down to `most` of them: the closest pairs join, then each goes to the nearest that stayed."""
        count = {}
        for c in s.px.values(): count[c] = count.get(c, 0) + 1
        far = lambda a, b: 2 * (a[0] - b[0]) ** 2 + 4 * (a[1] - b[1]) ** 2 + 3 * (a[2] - b[2]) ** 2 + 5 * (a[0] - a[2] - b[0] + b[2]) ** 2; left = dict(count)
        near_ = lambda a: min((far(a, b) * left[a] ** .3, b) for b in left if b != a); best = {a: near_(a) for a in left}
        while len(left) > s.most:
            a = min(best, key=lambda k: best[k]); b = best.pop(a)[1]; left[b] += left.pop(a)
            for k in best:
                if k == b or best[k][1] == a: best[k] = near_(k)
        to = {c: min(left, key=lambda k: far(c, k)) for c in count}; s.px = {q: to[c] for q, c in s.px.items()}; im = Image.new('RGBA', (W, H))
        for q, c in s.px.items(): im.putpixel(q, c + (128 if q in s.thin else 255,))
        return im
    def paper(s, pts, seed, deep=7):
        """The paint's own reach: whole inside, its edge as the brush left it, thin where it dried."""
        m = fill(pts); n, left = noise(5, seed), set(m)
        for i in range(deep):
            rim = {q for q in left if any(k not in left for k in ((q[0] + 1, q[1]), (q[0] - 1, q[1]), (q[0], q[1] + 1), (q[0], q[1] - 1)))}
            left -= rim; m -= {q for q in rim if n(*q) < .62 * (1 - i / deep)}
        out, todo = set(), [(-1, -1)]  # no holes: paper shows only from the edge in
        while todo:
            q = todo.pop()
            if q in out or q in m or not (-1 <= q[0] <= W and -1 <= q[1] <= H): continue
            out.add(q); todo += [(q[0] + 1, q[1]), (q[0] - 1, q[1]), (q[0], q[1] + 1), (q[0], q[1] - 1)]
        m = {(x, y) for x in range(W) for y in range(H)} - out
        s.wash = {q for q in m if sum(k in m for k in ((q[0] + 1, q[1]), (q[0] - 1, q[1]), (q[0], q[1] + 1), (q[0], q[1] - 1))) > 1}
        n = noise(4, seed + 1); s.rim = {q for q in s.wash if n(*q) > .5 and any((q[0] + a, q[1] + b) not in s.wash for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1), (1, 1), (-1, -1), (1, -1), (-1, 1)))}
        return s.wash

def tilt(deg, at, by=1, to=1): return lambda *pts: turn([(q[0] * by * to, q[1] * by, *q[2:]) for q in pts], deg, at)

# ---------------------------------------------------------------- 0. The Night of Ash: two of them came through the fire with something in their teeth
EMBER = ['fffae0', 'ffe388', 'f9b545', 'ec6f3b', 'b93d35']
CLOAK = ['f0a860', '855b45', '5e4038', '3c2932', '271a2c']
TIMBER = ['f0a860', 'c06c40', '86463f', '4e2c42']
MOON = 'c4d2f0'
CAT0 = '''.....................kkk.
....k.......k.......kOOdk
....kk.....kk.......kOodk
....kOkkkkkOk.......kOok.
....kOododoOkkkkkkkkkOdk.
....kokkokkokOOdOOdOOook.
....kowwpwwokoodoodoodook
..kkkkkkkkkkkkkkodoodoodk
.kffffffffffkkffkoooooodk
kfkfFffFffFfffFkoooooddk.
kssffFffFffkkFFkkwwwooodk
.kssssssssk..kkkkwwwooodk
..kkkkkkkk.kookkkkookkodk
.....kook..kwwk..kook.kok
.....kwwk...kk...kwwk.kwk
.....kkkk........kkkk.kkk'''.split('\n')

def blaze(p, tongues, on=None):
    """One body of fire out of many tongues (x, y, wide, high, lean): red at its edge, white at its heart."""
    out = set()
    for k, c in zip((1, .8, .58, .36, .18), EMBER[::-1]):
        for x, y, a, h, l in tongues:
            a, h, l = a * (.35 + .65 * k), h * k, l * k
            out |= p.put(fill([(x - a * .5, y + 2, 1), (x - a * .58, y - h * .2), (x - a * .2, y - h * .48), (x + l * .5 - a * .1, y - h * .8), (x + l, y - h, 1), (x + l * .25 + a * .2, y - h * .7), (x + a * .46, y - h * .4), (x + a * .6, y - h * .16), (x + a * .5, y + 2, 1)]), c, on)
    return out

def beams(p, on, *lines, w=2, c='33202e', lit=None):
    """The dark timbers of a wall, the fire along their upper edge."""
    for (a, b), (e, f) in lines:
        d = math.hypot(e - a, f - b); u, v = (b - f) / d * w / 2, (e - a) / d * w / 2; m = p.put(flat([(a + u, b + v), (e + u, f + v), (e - u, f - v), (a - u, b - v)]) & on, c)
        if lit and abs(e - a) > abs(f - b): p.put({q for q in near(m) & on if (q[0], q[1] + 1) in m}, lit)

def zero():
    p = Plate(); p.most = 68; w = p.paper([(18, 18), (44, 7), (70, 8), (92, 12), (116, 14), (142, 12), (166, 16), (177, 44), (178, 104), (171, 126), (96, 131), (22, 129), (8, 116), (7, 60)], 29)
    n, m = noise(22, 15), noise(7, 16); far = lambda q: min(math.hypot(q[0] - 148, (q[1] - 62) * .8), 10 + math.hypot((q[0] - 94) * .8, (q[1] - 86) * 1.1))
    for q in w: d = far(q) + 24 * (n(*q) - .5) + 7 * (m(*q) - .5); p.px[q] = rgb(['d0742f', 'a4502f', '7c3c40', '583050', '3c3866', '34477f'][sum(d > k for k in (22, 31, 42, 53, 66))])
    p.thin = set(p.rim); r = random.Random(4); sky = {q for q in w if p.px[q] == rgb('34477f')}
    for _ in range(44): x, y = r.randrange(8, 100), r.randrange(8, 66); p.put({(x, y)}, r.choice((NIGHT[0], NIGHT[0], 'fdf3d2')), sky)
    # the moon, and him across it
    for a, k in ((22, .18), (16, .25)): p.tint(oval(47, 21, a, a) & w, NIGHT[0], k)
    mo = p.put(oval(47, 21, 12, 12), 'fdf3d2'); p.put(mo - oval(45, 19.4, 11.4, 11.4), 'e0d6d8'); p.put((oval(40, 26, 3, 2.2) | oval(52, 13, 2.4, 1.6) | oval(39, 15, 1.6, 1.4)) & mo, 'e6dcd8')
    glow = lambda q: math.hypot((q[0] - 112) / 1.3, q[1] - 80) + 8 * (m(*q) - .5)
    wing = [(8, -7), (25, -25), (47, -37, 1), (70, -34), (91, -20, 1), (82, -4), (90, 14, 1), (76, 11), (69, 27, 1), (56, 14), (44, 29, 1), (30, 15), (8, 16)]
    at = (80, 33); B = tilt(-36, at, .62); R_, L_ = tilt(-11, at, .66), tilt(-25, at, .62); left = lambda k: [(-a, b * .62 + 3, *c) for a, b, *c in k]; him, dark = set(), [DRAKE[2], DRAKE[3], DRAKE[4], DEEP]
    p.cel(brush(B((1, 24), (4, 38), (17, 48), (33, 50)), 7, 4, 1.4), dark, (0, -1), 1, DEEP); p.part(fill(B((31, 53), (31, 44, 1), (45, 50, 1), (39, 57, 1))), DRAKE[3], DEEP)
    for T, S in ((L_, left), (R_, lambda k: k)):
        g = p.part(fill(T(*S(wing))), DRAKE[4], DEEP); him |= g
        for q in g: k = glow(q); p.px[q] = rgb(['8a3438', '6a2a45', '45214a', '2c1d48', '1c1838'][sum(k > t for t in (30, 38, 48, 60))])
        for tip in ((91, -20), (90, 14), (69, 27), (44, 29)): b = p.put(brush(T(*S([(47, -36), ((47 + tip[0]) / 2 + 3, (tip[1] - 36) / 2 - 3), tip])), 2, 1.4, 1), DRAKE[4], g); p.put({q for q in b if (q[0], q[1] + 1) not in b and glow(q) < 62}, DRAKE[2])
        him |= p.cel(brush(T(*S([(6, 0), (25, -21), (47, -35)])), 6, 4.4, 2.6), dark, (0, -1), 1, DEEP) | p.part(brush(T(*S([(47, -36), (51, -42)])), 1.6, 1.6, 1), 'e6c79c', DEEP)
    for a in ([(-8, 18), (-13, 26), (-9, 33)], [(9, 16), (15, 23), (12, 31)]): him |= p.cel(brush(B(*a), 7, 5, 3), dark, (0, -1), 1, DEEP)
    p.cel(brush([(80, 34), (76, 24), (68, 20), (60, 21)], 10, 7, 6), dark, (0, -1), 2, DEEP)
    body = p.cel(fill(B((-9, -8), (-12, 2), (-9, 14), (-3, 25), (2, 29), (7, 21), (11, 8), (9, -7), (0, -13))), dark, (0, -1), 4, DEEP)
    belly = p.put(fill(B((-7, -11), (-10, 2), (-8, 13), (-1, 27), (3, 18), (4, 6), (2, -9))), GOLD[3], body); p.put({q for q in belly if (q[0] - 2, q[1] + 2) not in belly}, GOLD[2]); p.put({q for q in belly if (q[0] + 2, q[1] - 2) not in belly}, 'a4502f')
    for k in range(6): p.put(stroke(B((-11, -7 + k * 5.4), (-1, -4 + k * 5.4), (9, -7 + k * 5.4))), DRAKE[3], belly)
    K = tilt(6, (56, 20), .86)
    for a in ([(-1, -5), (4, -11), (12, -14), (20, -15)], [(3, -3), (9, -8), (17, -9), (24, -7)]): him |= p.cel(brush(K(*a), 4, 3, 1), ['fff0c8', 'e6c79c', 'a88a88', '5f4f6c'], (0, 1), 1, DEEP)
    hd = p.cel(fill(K((6, -4), (0, -6.6), (-5, -6), (-8, -3), (-14, -2.6), (-18, -4), (-20.6, -1), (-19, 2.4), (-15, 5), (-7, 7), (1, 7), (7, 5))), dark, (0, -1), 3, DEEP); p.put(stroke(K((-19, 2), (-12, 2.4), (-5, 3.6), (-3, 2))), DEEP, hd)
    p.part(fill(K((1, -1), (9, -4, 1), (7, 1), (11, 5, 1), (2, 5))), DRAKE[3], DEEP); x, y = map(math.floor, K((-6, -2))[0]); p.put({(x, y), (x + 1, y)}, GOLD[1]); p.put({(x, y - 1), (x + 1, y - 1), (x + 2, y - 1)}, DEEP)
    # the house on the left: the sparks have only just found it
    up = lambda x, a, b: b + abs(x - a) * 1.05; wl = p.part(flat([(9, 122), (9, 91), (25, 72), (41, 91), (41, 122)]), '263263', DEEP)
    p.put({q for q in wl if q[0] < 17 + 3 * (m(*q) - .5)}, NIGHT[3]); p.put({q for q in wl if q[0] > 28 + 5 * (m(*q) - .5)}, '3a2648'); p.put({q for q in wl if q[0] > 36 + 3 * (m(*q) - .5)}, GOLD[5])
    beams(p, wl, ((8, 92), (42, 92)), ((8, 107), (42, 107)), ((10, 90), (10, 122)), ((25, 70), (25, 122)), ((40, 90), (40, 122)), ((25, 80), (14, 92)), ((25, 80), (36, 92)), ((11, 106), (23, 94)), ((39, 106), (27, 94)), c=NIGHT[5])
    fire = blaze(p, [(29, 77, 7, 9, -2), (34, 82, 9, 17, -3), (40, 88, 8, 13, -2)])
    rl = p.part(flat([(3, 97), (25, 68), (47, 97), (42, 98), (25, 76), (8, 98)]), NIGHT[4], DEEP); p.put({q for q in rl if (q[0], q[1] - 2) not in rl and q[0] < 25}, MOON); p.put({q for q in rl if (q[0], q[1] - 2) not in rl and q[0] > 24}, GOLD[2]); p.put({q for q in rl if q[0] > 26 and m(*q) > .55}, GOLD[4])
    # the one at the end of the lane
    wm = p.part(flat([(94, 91), (118, 91), (118, 105), (94, 105)]), TIMBER[2], DEEP); p.put({q for q in wm if q[0] > 108}, TIMBER[1]); beams(p, wm, ((94, 92), (118, 92)), ((95, 91), (95, 105)), ((103, 91), (103, 105)), ((110, 91), (110, 105)), ((96, 104), (102, 93)))
    fire |= blaze(p, [(94, 84, 8, 12, -3), (99, 82, 10, 21, -6), (105, 81, 9, 15, -2), (110, 82, 12, 27, -6), (117, 86, 8, 14, -3)])
    rm = p.part(flat([(90, 92), (96, 80), (116, 80), (122, 92)]), '4a2436', DEEP); p.put({q for q in rm if (q[0] * 2 - q[1]) % 11 < 5 and q[1] < 90}, DRAKE[2]); p.put({q for q in rm if (q[0] * 2 - q[1]) % 11 < 3 and q[1] < 88}, GOLD[2]); p.put({q for q in rm if q[1] == 86}, '4a2436'); p.put({q for q in rm if (q[0], q[1] - 1) not in rm}, EMBER[1]); p.put({q for q in near(rm) if (q[0], q[1] + 1) in rm}, EMBER[1])
    p.part(flat([(113, 96), (117, 96), (117, 101), (113, 101)]), GOLD[1], DEEP)
    # the lane, up between them
    gr = {q for q in w if q[1] > 104}; lane = flat([(74, 104), (122, 104), (152, 122), (170, 134), (6, 134), (40, 119)]); path = fill([(136, 121), (151, 121), (138, 127), (114, 129), (108, 124)])
    for q in gr:
        d = min(math.hypot((q[0] - 134) / 1.7, (q[1] - 117) * 1.7), 7 + math.hypot((q[0] - 106) / 1.1, (q[1] - 104) * 1.5)) + 5 * (m(*q) - .5); k = sum(d > k for k in (8, 17, 26, 35, 47)); k = min(k, 0 if q in path else k)
        c = [GOLD[2], GOLD[3], 'a4553a', GOLD[4], GOLD[5], '35284e'][k] if q in lane else ['a4553a', GOLD[4], '6a3344', GOLD[5], '35284e', NIGHT[4]][k]
        p.px[q] = rgb(c) if q not in lane or (q[0] + (q[1] // 3) * 3) % 7 and q[1] % 3 else mix(c, DEEP, .25)
    # where the water came from
    st = p.part(fill([(7, 109, 1), (31, 109, 1), (30, 118), (27, 122), (19, 123.6), (11, 122), (8, 118)]), '263263', DEEP); p.put({q for q in st if q[0] < 13}, NIGHT[3]); p.put({q for q in st if q[0] > 25}, '3a2648'); p.put({q for q in st if q[0] > 28}, GOLD[5])
    for y, o in ((114, 0), (118, 4), (122, 0)): p.put(stroke([(6, y - 1), (19, y + 1), (32, y - 1)]), NIGHT[4], st); p.put({(x, y - j) for x in range(8 + o, 33, 7) for j in (0, 1, 2)}, NIGHT[4], st)
    lip = p.part(oval(19, 108, 13, 4.4), '3a4c85', DEEP); p.put({q for q in lip if q[0] < 18 and (q[0], q[1] - 1) not in lip}, MOON); p.put({q for q in lip if q[0] > 26}, GOLD[3]); p.part(oval(19, 108, 9.4, 2.4), NIGHT[4], NIGHT[5]); p.put(oval(16, 108.5, 3, 1.2), 'fdf3d2')  # with the moon still in it
    # the big one, going up like paper
    fire |= blaze(p, [(115, 93, 9, 14, -3), (121, 87, 11, 27, -7), (127, 80, 9, 19, -2), (133, 73, 14, 40, -10), (141, 65, 10, 26, -2), (150, 61, 17, 47, -8), (157, 67, 11, 28, -1), (164, 73, 14, 43, -9), (170, 81, 9, 22, 1), (176, 88, 10, 28, -4)])
    top = lambda x: 58 + abs(x - 148) * 1.12
    wr = p.part(flat([(122, 121), (122, 88), (148, 58), (174, 88), (174, 121)]), TIMBER[1], DEEP)
    for q in wr: d = (q[1] - top(q[0])) / 12 + 1.1 * (m(*q) - .5) + (q[0] - 122) / 70; p.px[q] = rgb(TIMBER[max(0, min(3, int(d)))])
    beams(p, wr, ((121, 89.5), (175, 89.5)), ((121, 105), (175, 105)), ((123, 88), (123, 121)), ((173, 88), (173, 121)), ((148, 56), (148, 105)), ((130, 105), (130, 121)), ((154, 105), (154, 121)), ((148, 72), (133, 89)), ((148, 72), (163, 89)), ((135, 89), (135, 105)), ((161, 89), (161, 105)), ((124, 104), (134, 91)), ((172, 104), (162, 91)), w=2.4, lit='d98a4c')
    for x, y, a, b in ((138, 93, 7, 9), (151, 93, 7, 9), (161, 109, 8, 8)): win = p.part(flat([(x, y), (x + a, y), (x + a, y + b), (x, y + b)]), GOLD[2], DEEP); blaze(p, [(x + 2, y + b, 4, b * .9, -1), (x + 5.4, y + b, 5, b * 1.1, 0)], win); p.put({q for q in win if q[0] == x + a // 2 or q[1] == y + 4}, DEEP)
    dr = p.part(fill([(136, 122, 1), (136, 112), (139, 108), (143, 107), (147, 108), (150, 112), (150, 122, 1)]), GOLD[3], DEEP); p.put(oval(143, 117, 5, 8), GOLD[2], dr); p.put(oval(143, 119, 3, 6), GOLD[1], dr)
    bd = p.part(flat([(111, 97), (148, 52), (185, 97), (179, 99), (148, 62), (117, 99)]), '42202f', DEEP); p.put({q for q in bd if m(*q) > .54}, DRAKE[2]); p.put({q for q in bd if m(*q) > .64}, GOLD[2]); p.put({q for q in bd if (q[0], q[1] - 2) not in bd}, EMBER[1]); p.put({q for q in near(bd) if (q[0], q[1] + 1) in bd or (q[0], q[1] + 2) in bd}, EMBER[1])
    # the cat has saved what matters
    p.rows(109, 108, CAT0, FUR | {'f': 'a9c8e4', 'F': '6c8cc0', 's': 'f4fbff', 'k': DEEP})
    # and so has the courier
    hero(p, 56, 126)
    # what the wind takes
    r = random.Random(21)
    for i in range(96):
        a = r.random() ** 1.5; x, y = (r.gauss(144, 15) - a * 26, 58 - a * 52) if i % 3 else (r.gauss(100, 9) - a * 18, 74 - a * 40); q = (int(x), int(y))
        if q in w and q not in him: p.put({q} | ({(q[0] - 1, q[1] - 1)} if i % 4 == 0 else set()), EMBER[r.choice((1, 1, 2, 2, 3))])
    over = w | him | near(him) | fire | bd | near(bd) | rl | near(rl); p.px = {q: c for q, c in p.px.items() if q in over}
    return p

SLOP = """...KK..........KK.....
..KWLK........KWWK....
...KK.........KWLOK.KK
.........KKK..KWLOKKWL
..KK....KWWWK.KWLBK.KK
.KWWK..KWWLLBKKWLBK...
.KWLBKKWWLLLBBKWLBBK..
.KWLLBWWLLLBBBWLLBOK..
.KWLLLWLLLBBBWLLLBOK..
KWLLLLLLLBBBBLLLBBDK..
KLLLLLLLBBBBLLLBBDDK..
.KKDLLLBBBBBBBBDDKK...
...KKKKKKKKKKKKKK.....""".split('\n')

def ribbon(p, x, y, long, wide, sway, turns, at, rise, tones):
    """Cloth in the wind, streaming left: light where it swings up, dark where it swings down, a fringe at its end."""
    m = {}
    for i in range(long):
        t = i / long; a = at + turns * t; top = y - rise * t + sway * (.3 + t) * math.sin(a)
        for j in range(round(wide * (.86 + .24 * math.sin(a + 1.4)))):
            if i < long - 3 or j % 2 == 0: m[(x - i, round(top) + j)] = 1 + (math.cos(a) > .45) - (math.cos(a) < -.35)
    p.put(near(set(m)), DEEP)
    for q, k in m.items(): p.px[q] = rgb(tones[min(3, k + ((q[0], q[1] + 1) not in m)) if (q[0], q[1] - 1) in m else max(0, k - 1)])

def hero(p, x, y):
    """Whoever it is, running: feet at x, y, the fire in front and the moon behind."""
    A = lambda *pts: [(x + a, y + b, *c) for a, b, *c in pts]; R = ['ff7a58', 'e03a2c', 'a8282e', '6e1c30']; BOOT = ['f0a860', '94603c', '684029', '402820']
    def edge(m): p.put({q for q in m if (q[0] - 1, q[1]) not in m}, MOON); p.put({q for q in m if (q[0] + 1, q[1]) not in m}, EMBER[2])
    def warm(m, k=4): p.put({q for q in m if (q[0] + k, q[1]) not in m}, 'b07a4e')
    p.tint(oval(x - 14, y + 1.5, 34, 2.4), DEEP, .6)  # the shadow the fire throws behind
    for a, b, c in ((6, 0, 5), (36, 0, 4), (-7, 2, 3)): q = p.put(oval(x + a, y + b, c, 1.5), '4668b4'); p.put({k for k in q if (k[0], k[1] - 1) not in q}, 'a9d4f0')  # what is spilt already
    # legs: one pushes, one reaches
    edge(p.cel(brush(A((0, -21), (-9, -14), (-19, -11)), 7, 5.6, 4.4), ['8f7f9c', '594c6c', '43385a', '2c2344'], (-1, 0), 1, DEEP)); edge(p.cel(fill(A((-22, -14, 1), (-17, -13), (-16, -7), (-13, -1), (-14, 1, 1), (-19, 0), (-23, -7))), BOOT, (-1, 0), 1, DEEP)); p.put(stroke(A((-21, -11), (-16, -10))), BOOT[3])
    p.cel(brush(A((3, -20), (15, -21), (21, -11)), 8, 6.6, 4.8), ['c98a6c', '5f5070', '43385a', '2c2344'], (-1, 0), 2, DEEP); F = tilt(-14, (x + 22, y - 7)); bt = p.cel(fill(F((-4, -5, 1), (3, -5), (4, -1), (10, 0), (11, 4, 1), (-4, 4, 1))), BOOT, (-1, 0), 1, DEEP); p.put({q for q in bt if (q[0], q[1] + 1) not in bt}, BOOT[3]); p.put(stroke(F((-4, -2.4), (3, -2.4))), BOOT[3], bt)
    # the scarf, all of the run in it
        # the cloak, blown back
    co = p.cel(fill(A((3, -40), (-3, -31), (-14, -25.4), (-28, -24, 1), (-22, -19), (-19, -14, 1), (-12, -17), (-6, -12, 1), (1, -15), (7, -11, 1), (13, -19), (17, -28), (17, -36), (12, -40))), CLOAK, (-1, 0), 6, DEEP); warm(co)
    for c in ([(3, -33), (-7, -25), (-24, -21)], [(4, -31), (-3, -22), (-12, -17)], [(9, -28), (7, -20), (4, -14)]): p.put(stroke([(a, b - 1, *d) for a, b, *d in A(*c)]), 'a87450', co); p.put(stroke(A(*c)), CLOAK[4], co)
    edge(co); ribbon(p, x + 4, y - 40, 32, 5, 2.4, 6, 1.2, 0, R[1:] + [DEEP]); ribbon(p, x + 5, y - 44, 52, 6.4, 4.4, 9, 3.4, 5, R)
    # satchel, and the strap across
    S = tilt(16, (x + 1, y - 20)); st = brush(A((13, -36), (8, -30), (2, -24)), 2.8, 2.8, 2.8) & co; p.put({(a, b + k) for a, b in st for k in (1, 2)} & co, CLOAK[3]); p.put(st, 'c98f58')
    sa = p.cel(fill(S((-6, -5), (6, -5), (7, 4), (4, 6.4), (-5, 6.4), (-7, 4))), ['f0b468', 'a8673a', '744430', '402820'], (-1, 0), 2, DEEP); p.put(stroke(S((-7, -1), (0, 2.4), (7, -1))), '402820', sa); a, b = map(math.floor, S((0, 2.4))[0]); p.put({(a, b), (a + 1, b)}, GOLD[1])
    # the bucket, and what is left of the water
    B = tilt(-14, (x + 41, y - 17)); pail = p.cel(fill(B((-7.4, -7, 1), (7.4, -7, 1), (5.4, 8, 1), (-5.4, 8, 1))), ['f0b468', 'a8673a', '744430', '4c2c30'], (-1, 0), 3, DEEP)
    for a in (-2, 4): p.put(stroke(B((-7, a), (0, a + 1), (7, a))), 'c8d4ea', pail)
    p.rows(x + 29, y - 36, SLOP, {'K': DEEP, 'O': EMBER[1], 'W': 'f4fbff', 'L': 'a9d4f0', 'B': '7ab4e8', 'D': '4668b4'})
    p.put(stroke(B((-7.4, -7), (-6, -14), (-2, -18), (4, -14), (7.4, -7))), DEEP)
    ar = p.cel(brush(A((10, -35), (18, -27), (30, -32)), 7.4, 6.4, 5), CLOAK, (0, 1), 2, DEEP); p.put({q for q in ar if (q[0], q[1] - 3) not in ar and q[0] > x + 14}, 'b07a4e'); p.put({q for q in ar if (q[0], q[1] - 1) not in ar and q[0] > x + 14}, EMBER[2]); p.cel(oval(x + 32.5, y - 32, 3, 3), TAN, (-1, 0), 1, DEEP)
    # the hood, and the letter
    hd = p.cel(fill(A((21, -55), (17, -60), (11, -61.6), (5, -60), (-1, -56), (-8, -52, 1), (-1, -51), (2, -47), (4, -40), (12, -37), (20, -41), (22, -48))), CLOAK, (-1, 0), 5, DEEP); warm(hd, 9)
    p.put(stroke(A((-4, -54), (4, -56.4), (10, -51), (11, -40))), 'a87450', hd); p.put(stroke(A((-5, -53), (3, -55), (8.6, -50), (9.6, -40))), CLOAK[4], hd); edge(hd)
    p.put(fill(A((21, -56), (18, -51), (18, -45), (20, -40), (24, -44), (24, -51))) & hd, CLOAK[4]); p.put(stroke(A((20, -57), (17, -51), (17, -45), (19, -40))), CLOAK[0], hd)
    f = {(x + a, y - 53 + b) for b, (l, r) in enumerate(((21, 22), (21, 23), (21, 23), (21, 23), (21, 24), (21, 25), (21, 24), (21, 23), (21, 23), (21, 22), (21, 23), (20, 23), (20, 22))) for a in range(l, r + 1)}
    p.part(f, 'e8a670', DEEP); p.put({q for q in f if q[0] < x + 22}, 'a8654c'); p.put({q for q in f if (q[0] + 1, q[1]) not in f and q[1] < y - 45}, 'ffd9a0'); p.put({(x + 22, y - 50), (x + 22, y - 49)}, DEEP)
    L = tilt(-9, (x + 30.4, y - 43)); le = p.part(flat(L((-6.6, -4.2), (6.6, -4.2), (6.6, 4.2), (-6.6, 4.2))), 'fdf3d2', DEEP); p.put({q for q in le if (q[0], q[1] + 1) not in le}, 'f0c890'); p.put(stroke(L((-6, -4), (0, 1), (6, -4))), 'c09a6c', le); a, b = map(math.floor, L((0, .8))[0]); p.put({(a, b), (a + 1, b), (a, b + 1), (a + 1, b + 1)}, 'c8402c', le)
    ne = p.part(brush(A((4, -41), (11, -37.4), (18, -39.6)), 5, 5.6, 4), R[1], DEEP); p.put({q for q in ne if (q[0], q[1] - 1) not in ne}, R[0]); p.put({q for q in ne if (q[0], q[1] + 1) not in ne}, R[2])

# ---------------------------------------------------------------- 1. Out of the Ashes: the one warm thing in a cold hearth is the cat
SKY = ['fdf3d2', 'ece5d8', 'd3ced1', 'b7b3bf', '9a96a8']
CHAR = ['8b7f88', '574b58', '3b303d', '241b28']
STONE = ['dcd6cf', 'b4adb0', '8c848f', '615868']
ASH = ['efe9de', 'd0c9c8', 'ada5ac', '857c8a']
LILAC = ['d9cfe6', 'b2a4cc', '887ba8', '5c5078']
SILVER = ['fffdf4', 'ebe5ea', 'c4bad2', '9484ae']
FACE = ['ffe6c8', 'f6cda6', 'd99f80', 'a4685c']
FUR = {'k': '3a1c1c', 'O': 'ffc25e', 'o': 'f0902e', 'd': 'c05c22', 'w': 'fdebcf', 'g': '8cb03e', 'p': 'd97a6a', 'e': '3a1c1c'}
CAT = '''...k............k...
..kOk..........kok..
..kOpk........kpdk..
..kOpOkkkkkkkkopdk..
.kOOOodoodoodoooodk.
.kOOoodoodoodoooodk.
.kOoeeeeooooeeeeodk.
.kOowgkwoooowgkwodk.
.kOoooowwppwwoooodk.
.kOoddowwkkwwoddodk.
..koooowwwwwwoooodk.
...kkooowwwwoookk...
...kOooowwwwooodk...
..kOodoowwwwoododk..
..kOoodowwwwodoodk..
.kOooooowwwwooooodk.
.kOoddooowwoooddodk.
.kOooookooookoooodk.
.kOooookooookoooodk.
..kkoookwwwwkoookk..
....kkkwwkkwwkkk....'''.split('\n')

def one():
    p = Plate(); p.most = 56; w = p.paper([(12, 20), (40, 8), (92, 10), (140, 6), (172, 14), (178, 60), (174, 112), (160, 128), (100, 127), (40, 130), (10, 122), (6, 70)], 11)
    n, m = noise(20, 3), noise(7, 4)
    for q in w:  # a sky just clearing
        y = min(H, q[1] * 2); d = math.hypot((q[0] - 48) / 1.25, (q[1] - 22) * 1.3) + 44 * (n(q[0], y) - .5) + 12 * (m(q[0], y) - .5)
        p.px[q] = rgb(SKY[sum(d > k for k in (24, 42, 66, 96))])
    # the village behind, what's left: no ink so far off
    p.put(fill([(0, 84), (20, 74), (52, 78), (90, 66), (130, 72), (190, 60), (190, 104, 1), (0, 104, 1)]), 'b0abba', w)
    for c in ([(20, 74), (23, 60), (17, 48), (25, 34), (20, 14)], [(174, 70), (170, 56), (175, 42), (168, 28)]): p.tint(brush(c, 2, 5, 11) & w, 'a9a4b4', .5)
    for h in (flat([(9, 98), (9, 74), (13, 74), (13, 64), (17, 57), (21, 64), (21, 74), (23, 72), (34, 72), (36, 77), (36, 98)]), flat([(172, 92), (172, 76), (177, 68), (182, 76), (182, 92)])): p.put(h, 'a19cb0', w)
    p.put(flat([(21, 74), (23, 71), (34, 71), (37, 77)]) | stroke([(17, 57), (17, 51)]) | flat([(18, 51), (22, 52), (18, 54)]) | flat([(12, 65), (17, 57), (22, 65)]), '8b869c', w); p.put({(x + i, y + j) for x, y in ((16, 68), (25, 81), (31, 81), (13, 81)) for i in (0, 1) for j in (0, 1, 2)}, '77728a', w)
    g = {q for q in w if q[1] > 97 + 3 * math.sin(q[0] / 17)}; n = noise(13, 8)
    for q in g:
        d = math.hypot((q[0] - 66) / 2.6, q[1] - 112) + 22 * (n(*q) - .5); p.px[q] = rgb(ASH[sum(d > k for k in (12, 26, 46))])
    for m in (fill([(36, 118), (56, 112), (118, 112), (130, 117), (118, 123), (60, 124)]), fill([(114, 105), (140, 102), (172, 103), (179, 107), (150, 110), (118, 110)]), fill([(4, 112), (18, 107), (30, 112), (48, 120), (44, 126), (14, 126)])): p.put(m & g, ASH[3]); p.put({q for q in near(m) & g if (q[0] + q[1]) % 2}, ASH[3])
    r = random.Random(12)
    for _ in range(26):  # what a roof comes to
        x, y, a = r.randrange(52, 172), r.randrange(110, 126), r.choice((1.4, 2, 3)); c = flat(turn([(-a, -1), (a, -.6), (a, 1), (-a, 1)], r.randrange(-40, 40), (x, y))) & g; p.put(c, CHAR[r.choice((1, 1, 2))]); p.put({q for q in c if (q[0], q[1] - 1) not in c}, CHAR[0])
    p.thin = set(p.rim) & {q for q in w if p.px[q] not in map(rgb, CHAR)}
    # the wall that was behind her
    wall = flat([(38, 101), (40, 74), (45, 70), (48, 60), (56, 62), (60, 52), (70, 55), (76, 45), (88, 48), (94, 42), (106, 50), (114, 46), (128, 56), (128, 101)]); p.part(wall, CHAR[2])
    n = noise(6, 21); p.put({q for q in wall if n(*q) > .62}, CHAR[1]); p.put({q for q in wall if n(*q) < .3}, CHAR[3]); p.put({q for q in wall if (q[0], q[1] - 1) not in wall}, CHAR[0])
    p.tint(fill([(26, 6, 1), (62, 6, 1), (112, 100, 1), (46, 100, 1)]) & w, 'fff3cc', .16); p.tint(fill([(34, 6, 1), (50, 6, 1), (92, 100, 1), (60, 100, 1)]) & w, 'fff3cc', .16)  # the light finds her
    # two rafters that held
    for c, wd in (([(118, 60), (92, 36), (54, 4)], (7, 6, 5)), ([(10, 108), (38, 58), (66, 3)], (8, 7, 6))):
        b = p.cel(brush(c, *wd), CHAR, (1, .6), 2); r = random.Random(len(b)); path = curve(c, False, 11)
        for i, (x, y) in enumerate(path[1:-1]): p.put(stroke([(x - 2, y + r.choice((-1, 0, 1))), (x + 2, y + r.choice((0, 1, 2)))]), CHAR[3 if i % 2 else 0], b)
    # the chimney stood: stone does that
    ch = flat([(119, 104), (121, 66), (127, 44), (128, 22), (133, 22), (133, 14), (142, 13), (143, 18), (149, 18), (150, 9), (157, 10), (158, 26), (159, 44), (167, 66), (170, 104)]); p.part(ch, STONE[3]); r = random.Random(5); y = 8
    while y < 104:
        h, x = r.choice((7, 8, 9)), 112 - r.randrange(9)
        while x < 176:
            a = r.choice((9, 11, 13, 15)); k = 1 if x + a / 2 < 146 else 2
            st = fill([(x + 1, y + 1.4), (x + a * .5, y + .6), (x + a - .6, y + 1.2), (x + a - .4, y + h * .5), (x + a - .8, y + h - .4), (x + a * .5, y + h), (x + .8, y + h - .5), (x + .4, y + h * .5)]) & ch
            p.put(st, mix(STONE[k], STONE[k + 1], r.choice((0, .3, .6)))); p.put({q for q in st if (q[0] - 1, q[1]) not in st or (q[0], q[1] - 1) not in st}, STONE[k - 1]); x += a
        y += h
    p.cel(flat([(114, 62), (173, 60), (174, 68), (114, 70)]), STONE, (1, 1), 2)
    hole = p.part(fill([(127, 104, 1), (127, 84), (132, 76), (145, 73), (158, 76), (163, 84), (163, 104, 1)]), CHAR[3]); p.put(fill([(127, 104, 1), (128, 92), (134, 82), (131, 104, 1)]), CHAR[2], hole)
    p.put(fill([(126, 104, 1), (134, 99), (146, 97), (156, 99), (164, 104, 1)]), ASH[2], hole)
    p.part(brush([(150, 97), (157, 95), (159, 100), (148, 101)], 4, 4, 3), FUR['d'], FUR['k']); p.rows(135, 80, CAT, FUR)
    # Maren, kneeling where her floor was
    hair = p.part(fill([(82, 43), (70, 46), (62, 58), (58, 74), (48, 92), (37, 108), (31, 119, 1), (43, 114), (46, 120, 1), (54, 112), (60, 118, 1), (66, 102), (76, 86), (84, 68)]), SILVER[1])
    for c, k, t in (([(72, 47), (63, 62), (58, 80), (44, 100), (35, 114)], 4, 0), ([(78, 50), (69, 66), (63, 88), (54, 104), (48, 115)], 3, 0), ([(84, 58), (78, 72), (72, 90), (64, 106)], 6, 2), ([(75, 50), (66, 66), (60, 86), (48, 104), (41, 114)], 1.3, 3), ([(80, 54), (72, 70), (67, 90), (58, 108)], 1.3, 3)): p.put(brush(c, 0, k, 0), SILVER[t], hair)
    dress = p.cel(fill([(76, 66), (68, 76), (64, 90), (56, 104), (50, 117, 1), (117, 117, 1), (118, 109), (110, 102), (97, 100), (92, 88), (92, 74), (86, 65)]), LILAC, (1, 1), 6)
    for c in ([(66, 98), (76, 106), (92, 108)], [(60, 110), (74, 114), (88, 113)], [(98, 104), (107, 108), (114, 114)], [(72, 80), (69, 90), (64, 98)]): p.put(brush(c, 0, 2.4, 0), LILAC[3], dress)
    p.put(brush([(84, 104), (98, 106), (108, 111)], 1, 3, 1), LILAC[0], dress)
    T = tilt(20, (86, 56), 1.14); o = lambda x, y: tuple(map(math.floor, T((x, y))[0]))
    q = p.part(brush(T((-7, -5), (-12, -13), (-22, -22)), 1, 5, 1), 'b8743f'); p.put(brush(T((-6, -6), (-12, -14), (-22, -22)), 0, 2, 0), 'e3a868', q); p.put(stroke(T((-6, -4), (-12, -12), (-21, -21))), '7a4630', q); p.put(set(stroke(T((-14, -17), (-13, -14)))) | set(stroke(T((-15, -10), (-14, -13)))), INK)
    f = p.part(fill(T((-3, -8), (4, -9), (7.4, -5), (7.6, -1.4), (11, 3.4, 1), (8, 5), (8.6, 7.2), (7, 8.8), (6.6, 12), (2, 12.4), (-4, 8))), FACE[1])
    p.put(fill(T((-4, 2), (0, 7), (5, 10.6), (6, 13), (-3, 12))), FACE[2], f); p.put(fill(T((3, -8), (6.6, -4), (6.6, -2), (3.6, -2.4))), FACE[0], f); p.put(fill(T((1.6, 3.6), (4, 3.4), (4.4, 5.6), (2, 6))), 'eeaa94', f)
    p.put(stroke(T((2.6, -.2), (4.6, .8), (6.6, .2))), INK, f); p.put(stroke(T((2.2, -3.2), (5, -4.2), (7.4, -3))), SILVER[2], f); p.put(stroke(T((4.6, 7.6), (6.4, 8), (8.4, 7))), FACE[3], f); p.put(stroke(T((3.4, 2.4), (5.6, 3.2), (8.2, 2.2))) | {o(8.6, .6)}, 'd9a441'); p.put(stroke(T((-3, -.4), (2, .6))), 'd9a441', f)
    hc = p.part(fill(T((6.4, -9), (1, -13), (-8, -11), (-12, -2), (-12, 8), (-15, 20), (-13, 30, 1), (-8, 24), (-6, 32, 1), (-3, 18), (-3.6, 9), (-2, 2), (1, -5))), SILVER[1])
    for c, k, t in (([(3, -11), (-7, -7), (-9, 4), (-12, 20)], 3, 0), ([(-3, -4), (-5, 8), (-6, 26)], 3, 2), ([(1, -10), (-6, -3), (-8, 10), (-12, 26)], 1.3, 3), ([(4, -9.6), (-2, -5), (-4.6, 4), (-5, 20)], 1.3, 3)): p.put(brush(T(*c), 0, k, 0), SILVER[t], hc)
    # five letters in a dented tin
    tin = p.cel(fill([(95, 91, 1), (118, 90, 1), (120, 96), (120, 105, 1), (97, 107, 1), (96, 100)]), ['d6d6e0', 'a3a2b6', '7a7892', '504c68'], (1, 1), 4); p.put(flat([(97, 92), (117, 91), (117, 93), (97, 94)]), CHAR[3])
    for a, q in ((-40, (98, 87)), (40, (117, 86)), (-20, (102, 83)), (20, (113, 82)), (0, (107.5, 81))): e = p.part(flat(turn([(-6, -4.6), (6, -4.6), (6, 10), (-6, 10)], a, q)) - {k for k in tin if k[1] > 92}, 'f8eccb' if a < 1 else 'e6d5ac'); p.put(stroke(turn([(-6, -4.6), (0, 1), (6, -4.6)], a, q)), 'b99a6c', e); c = tuple(map(math.floor, turn([(0, 1)], a, q)[0])); p.put({c, (c[0] + 1, c[1]), (c[0], c[1] + 1), (c[0] + 1, c[1] + 1)}, 'c8402c', e)
    p.put(near(tin) & {k for k in near(tin) if k[1] > 94}, INK); p.put(stroke([(96, 94), (119, 93)]), 'd6d6e0'); p.put(brush([(100, 99), (107, 103), (114, 98)], 1, 3, 1), '7a7892', tin); p.put(stroke([(102, 100), (107, 102), (112, 99)]), '504c68', tin)
    p.cel(brush([(79, 73), (81, 88), (97, 95)], 11, 10, 7), LILAC, (1, 1), 4); p.put(stroke([(80, 90), (86, 93)]) | stroke([(84, 88), (88, 91)]), LILAC[3]); p.cel(fill([(96, 91), (102, 91), (106, 94), (103, 98), (97, 99)]), FACE, (1, 1), 2); p.put(stroke([(102, 93), (105, 94)]) | stroke([(101, 96), (104, 96)]), FACE[3])
    p.part(flat([(124, 113), (131, 108), (147, 108), (143, 113)]), CHAR[3], CHAR[1]); p.cel(flat([(110, 119), (121, 108), (134, 110), (124, 122)]), STONE, (1, 1), 2)  # her hearthstone, lifted
    # one green
    for x, y, a, b in ((20, 118, 9, 5), (38, 120, 8, 4.4)): p.cel(oval(x, y, a, b), STONE, (1, 1), 3)
    p.part(brush([(29, 119), (28.6, 112), (30, 107)], 2, 2, 1.4), '6fae3c'); p.part(fill([(29.6, 108), (24, 107), (21, 102, 1), (27, 102)]), 'b8e060', '2c5228'); p.part(fill([(30, 107), (31, 101), (38, 98, 1), (36, 105)]), '8ccc48', '2c5228')
    return p

# ---------------------------------------------------------------- 7. The Night of Bells: he came for the lights, and somebody has brought the goose
NIGHT = ['7f97cf', '4a609f', '2f4079', '212c5a', '161d3f', '0e1128']
GOLD = ['fffae0', 'ffe388', 'f9b545', 'd0742f', '8a4436', '54304a']
DRAKE = ['ffbe62', 'ec6f3b', 'b93d35', '7c2639', '471b3a']
DEEP = '120d22'
LAMPS = ((92, 90), (134, 99), (118, 114), (66, 114), (50, 99))

def soul(p, x, y, robe, hair, skin='f0b27c', arm=None, hand=None, hat=None, k=1.0):
    """Somebody small, their feet at x, y, their face to the sky, gold on the side the lamps are."""
    d = 1 if x < 92 else -1; at = lambda *pts: [(x + .5 + a * d * k, y + 1 + b * k) for a, b in pts]; dark = mix(robe, DEEP, .5)
    if arm: p.part(brush(at((1, -7), *arm), 2.6, 2.4, 2), dark, DEEP)
    b = p.part(flat(at((-2.4, -8.6), (2.4, -8.6), (3.6, 0), (-3.6, 0))), robe, DEEP); p.put({q for q in b if (q[0] - x - 1) * d < 0}, dark); p.put({q for q in b if (q[0] + d, q[1]) not in b}, mix(robe, GOLD[1], .6))
    h = p.part(oval(*at((0, -10.6))[0], 2.7 * k, 2.7 * k), hair, DEEP); p.put({q for q in h if (q[0] + .5 - x - .5) * d * .9 - (q[1] - y + 10.6 * k) > 1.1}, skin)
    if hat: p.put(brush(at((-3.6, -10.4), (-1.6, -14), (1.4, -14.4)), 1.6, 3, 1.6), hat)
    if arm: x, y = map(math.floor, at(arm[-1])[0]); p.put({(x, y), (x + d, y), (x, y - 1), (x + d, y - 1)}, skin)
    if hand: hand(x, y)

def house(p, x, y, w, h, up, near_=False):
    """A roof and a wall in the dark, the square's gold on them."""
    lit = 1 if x + w / 2 < 92 else -1; wall = p.part(flat([(x, y), (x + w, y), (x + w, y + h), (x, y + h)]), NIGHT[4], DEEP); p.put({q for q in wall if (q[0] - x - w / 2) * lit > w * .1}, GOLD[5]); p.put({q for q in wall if (q[0] + lit, q[1]) not in wall}, GOLD[4])
    roof = p.part(flat([(x - 2, y), (x + 3, y - up), (x + w - 3, y - up), (x + w + 2, y)]), NIGHT[3], DEEP); p.put({q for q in roof if (q[0] + q[1] * 2) % 5 == 0}, NIGHT[4]); p.put({q for q in roof if (q[0], q[1] - 1) not in roof}, NIGHT[1]); p.put({q for q in roof if (q[0], q[1] + 1) not in roof}, GOLD[4])
    p.put({(x + w // 2 + i, y + 3 + j) for i in (0, 1) for j in (0, 1, 2)}, DEEP)

def seven():
    p = Plate(); w = p.paper([(20, 40), (44, 26), (68, 30), (92, 34), (116, 30), (142, 26), (166, 38), (177, 66), (175, 112), (164, 129), (96, 133), (22, 129), (8, 116), (7, 66)], 23)
    n, m = noise(22, 5), noise(7, 6)
    for q in w: d = abs(q[1] - 74) + 26 * (n(*q) - .5) + 8 * (m(*q) - .5); p.px[q] = rgb(NIGHT[2 if d < 12 else 3 if d < 44 else 4])
    p.thin = set(p.rim); r = random.Random(9)
    for _ in range(34): x, y = r.randrange(10, 174), r.randrange(12, 62); p.put({(x, y)}, r.choice((NIGHT[0], NIGHT[0], GOLD[1])), w)
    p.put(fill([(0, 74), (22, 60), (40, 66), (58, 54, 1), (76, 64), (108, 66), (128, 52, 1), (146, 64), (166, 58), (190, 70), (190, 92, 1), (0, 92, 1)]), NIGHT[3], w); p.put({q for q in w if 78 < q[1]}, NIGHT[4])
    # the square: five pools of gold
    sq = oval(92, 103, 66, 23) & w
    for q in sq:
        d = min(math.hypot((q[0] - x), (q[1] - y - 2) * 2.1) for x, y in LAMPS) + 3 * (m(*q) - .5); c = [GOLD[2], GOLD[3], GOLD[4], GOLD[5], NIGHT[3]][sum(d > k for k in (6, 11, 18, 27))]
        p.px[q] = rgb(c) if (q[0] + (q[1] // 3) * 3) % 6 and q[1] % 3 else mix(c, DEEP, .22)
    for h in ((10, 84, 17, 11, 8), (30, 80, 16, 10, 8), (50, 77, 13, 8, 7), (120, 77, 13, 8, 7), (137, 80, 16, 10, 8)): house(p, *h)
    # him, from below: only the lamps light him
    D = tilt(-3, (92, 41)); M = lambda pts: [(-q[0], *q[1:]) for q in pts]; glow = lambda q: math.hypot((q[0] - 92) / 1.7, q[1] - 104)
    tail = p.cel(brush(D((3, 30), (16, 50), (42, 46), (56, 30)), 9, 6, 1), DRAKE[1:], (0, -1), 2, DEEP); p.part(fill(D((52, 34), (54, 26, 1), (62, 22, 1), (62, 31, 1), (57, 37))), DRAKE[2], DEEP)
    wing = [(8, -7), (25, -25), (47, -37, 1), (70, -34), (91, -20, 1), (82, -4), (90, 14, 1), (76, 11), (69, 27, 1), (56, 14), (44, 29, 1), (30, 15), (12, 25)]
    for S in (lambda k: k, M):
        g = p.part(fill(D(*S(wing))), DRAKE[4], DEEP)
        for q in g: k = glow(q) + 9 * (m(*q) - .5); p.px[q] = rgb(['93383f', '6a2a45', '49234c', '32204e', '23204a'][sum(k > t for t in (40, 50, 62, 77))])
        for tip in ((91, -20), (90, 14), (69, 27), (44, 29)): b = p.put(brush(D(*S([(47, -36), ((47 + tip[0]) / 2 + 3, (tip[1] - 36) / 2 - 3), tip])), 3, 2, 1), DRAKE[3], g); p.put({q for q in b if (q[0], q[1] + 1) not in b and glow(q) < 84}, DRAKE[2])
        p.cel(brush(D(*S([(8, -2), (25, -21), (47, -35)])), 8, 6, 4), DRAKE[1:], (0, -1), 2, DEEP); p.part(brush(D(*S([(47, -36), (50, -41)])), 2, 2, 1), GOLD[1], DEEP)
    body = p.cel(fill(D((-13, 0), (-17, 10), (-14, 24), (-7, 35), (0, 38), (7, 35), (14, 24), (17, 10), (13, 0))), DRAKE[1:], (0, -1), 12, DEEP)
    belly = p.put(fill(D((-8, 6), (-10, 16), (-8, 28), (0, 36), (8, 28), (10, 16), (8, 6))), GOLD[2], body); p.put({q for q in belly if q[1] < 56}, GOLD[3]); p.put({q for q in belly if q[1] > 66}, GOLD[1])
    for k in range(6): p.put(stroke(D((-9, 9 + k * 5), (0, 11.6 + k * 5), (9, 9 + k * 5))), DRAKE[2], belly)
    for S in (lambda k: k, M):
        p.cel(fill(D(*S([(10, 20), (18, 20), (22, 30), (17, 37), (11, 34)]))), DRAKE, (0, -1), 4, DEEP); p.cel(brush(D(*S([(17, 34), (20, 40), (19, 43)])), 6, 5, 6), DRAKE, (0, -1), 2, DEEP)
        for a in (14.6, 18.6, 22.6): p.part(brush(D(*S([(a, 43), (a - .6, 47)])), 2.6, 2, 1), GOLD[1], DEEP)
    neck = p.cel(brush(D((0, -14), (0, -4), (0, 8)), 15, 15, 20), DRAKE[1:], (0, -1), 3, DEEP)
    col = p.part(fill(D((-13, 0, 1), (0, 5), (13, 0, 1), (13, 6, 1), (0, 12), (-13, 6, 1))), '6d7aa8', DEEP); p.put({q for q in col if (q[0], q[1] + 2) not in col}, GOLD[2]); p.put({q for q in col if (q[0], q[1] - 1) not in col}, 'a9b6dc')
    p.part(oval(*D((0, 10))[0], 4.4, 4.4), 'a9b6dc', DEEP); p.put(oval(*D((0, 10.6))[0], 2.2, 2.2), 'c8402c')
    # and he looks: his head on one side, like a dog that has met a goose
    T = tilt(9, (91, 24), 1.08)
    for S in (lambda k: k, M):
        p.cel(fill(T(*S([(8, -4), (16, -11, 1), (16, -4), (22, -2, 1), (17, 3), (19, 9, 1), (8, 9)]))), DRAKE[1:] + [DEEP], (0, -1), 2, DEEP)
        p.cel(brush(T(*S([(5, -9), (11, -13), (15, -17), (14.6, -22)])), 7, 5, 1), ['fff0c8', 'e6c79c', 'a88a88', '5f4f6c'], (0, -1), 2, DEEP)
    f = p.part(fill(T((0, -11), (6, -12), (10, -7), (13, -2, 1), (10, 2), (10.6, 6), (7, 10), (7.4, 15), (5, 19), (0, 20), (-5, 19), (-7.4, 15), (-7, 10), (-10.6, 6), (-10, 2), (-13, -2, 1), (-10, -7), (-6, -12))), DRAKE[2], DEEP)
    p.put(fill(T((-12, -4), (0, -14), (12, -4), (4, -5), (0, -2), (-4, -5))), DRAKE[3], f); p.put(fill(T((-11, 4), (-6, 5), (-3, 9), (0, 10), (3, 9), (6, 5), (11, 4), (8, 21), (-8, 21))), DRAKE[1], f); p.put(fill(T((-8, 15), (-3, 13), (3, 13), (8, 15), (5, 21), (-5, 21))), DRAKE[0], f)
    for y in (-6, -2, 2): p.put(stroke(T((-2, y - 1), (0, y + 1), (2, y - 1))), DRAKE[4], f)
    for S in (lambda k: k, M):
        e = p.put(fill(T(*S([(3, 2.6), (6, -2 - (S is not M)), (10, -1.4), (9.6, 1.8), (6.4, 3.8)]))), GOLD[1], f); x, y = map(math.floor, T(*S([(5.8, 1.6)]))[0]); p.put({(x, y - 1), (x, y), (x, y + 1), (x + 1, y), (x + 1, y + 1), (x + 1, y - 1)}, DEEP, e); up = 2.4 if S is not M else 0; p.put(brush(T(*S([(2.6, 1.6 - up * .5), (6, -2.6 - up * .4), (11, -1.6)])), 1, 1.6, 1), DEEP, f); p.put(brush(T(*S([(3, -1.6 - up), (7, -5 - up), (12, -3 - up * .4)])), 1.4, 2.6, 1), DRAKE[4], f)
        p.put(oval(*T(*S([(3.8, 14.2)]))[0], 1.5, 1.1), DEEP); p.put(brush(T(*S([(4.6, 18.4), (4.4, 21.4)])), 2.4, 2, 1), GOLD[0])
    p.put(stroke(T((-6.6, 17), (-3, 18.4), (0, 17.8), (3, 18.4), (6.6, 17))), DRAKE[4], f)
    him = {q for q in p.px if q[1] < 40 and p.px[q] in map(rgb, DRAKE + [])}; p.tint({q for q in him if q[1] < 16 + 5 * m(*q)}, NIGHT[4], .4)
    p.part(brush([(104, 40), (112, 36), (113, 29), (118, 26), (121, 30), (118, 32)], 1, 3, 1.4), 'aeb4d4', NIGHT[4])
    # five lanterns
    for x, y in LAMPS:
        for rx, c, k in ((12, GOLD[3], .28), (8, GOLD[2], .35)): p.tint(oval(x + .5, y - 10, rx, rx), c, k)
    def lantern(x, y):
        p.part({(x, y - i) for i in range(6)}, GOLD[5], DEEP); g = p.part({(x + i, y - 6 - j) for i in range(-3, 4) for j in range(8)} - {(x + i, y - 6 - j) for i in (-3, 3) for j in (0, 7)}, GOLD[1], DEEP); p.put(oval(x + .5, y - 9, 2, 3), GOLD[0], g); p.put({(x + i, y - 14) for i in range(-3, 4)} | {(x + i, y - 15) for i in (-1, 0, 1)} | {(x + i, y - 6) for i in range(-2, 3)}, GOLD[4])
    def pail(x, y): p.part({(x + i, y + j) for i in range(-1, 3) for j in range(4)} - {(x - 1, y + 3), (x + 2, y + 3)}, '7f8cb0', DEEP); p.put({(x + i, y) for i in range(-1, 3)}, 'd4ecf6')
    def cheese(x, y): c = p.part(flat([(x - 4, y), (x + 3, y - 4), (x + 4, y), (x + 4, y + 3), (x - 4, y + 3)]), 'ffd75e', DEEP); p.put({(x + 1, y + 1), (x - 2, y + 1), (x + 2, y - 1)}, GOLD[3], c)
    def goose(x, y):  # she has never been afraid of anything
        p.rows(x - 4, y - 13, ['....kkk..', '...kwwwk.', '..kwkwwk.', '.oowwwwk.', '..kkwwwk.', '...kwwk..', '...kwwk..', '...kwwkkk', '..kwwwwwwk', '.kwwwwwwwk', '.kwwwwwsk.', '..kwwssk..', '...kkkk...', '...o.o....'], {'k': DEEP, 'w': 'ffffff', 'o': 'f48a2c', 's': 'cfc3dc'})
    p.put(oval(92.5, 106, 14, 5) & sq, GOLD[4]); p.put(oval(92.5, 106, 9, 3) & sq, GOLD[3])
    out = [(lantern, k) for k in LAMPS] + [(goose, (92, 107))] + [(lambda x, y, a=a: soul(p, x, y, *a[2:]), a[:2]) for a in (
        (31, 109, '4668b4', '241b30', 'a0663c', [(3, -11), (3, -16)], cheese), (77, 105, LILAC[1], SILVER[0], 'f6cda6'), (110, 106, '6fb0d8', '8a4428', 'e8a670', [(4, -9), (6, -12)]),
        (145, 110, '7fb8e0', 'c9562c', 'f0b27c', [(3, -9), (6, -14)], None, 'b9c0d0', .85), (49, 120, '5d8a5a', '6a4a30', 'f0b27c', [(4, -10), (5, -13)], pail), (134, 120, 'a85a78', 'e0b04a', 'f0b27c', [(4, -5), (5, -3)], pail))]
    for draw, k in sorted(out, key=lambda k: k[1][1]): draw(*k)
    # the courier, and a roof on either hand: the bell is still swinging, the cat has seen worse
    C = lambda *pts: [(q[0] - 9, q[1] + 2, *q[2:]) for q in pts]
    p.part(brush(C((90, 120), (84, 118), (78, 121), (71, 117)), 3, 4, 1.4), 'e03a2c', DEEP); p.part(set(C(*[(x, y) for x in (89, 90, 94, 95) for y in range(130, 132)])), DEEP, DEEP)
    c = p.part(flat(C((89, 119), (96, 119), (98.6, 130), (86.4, 130))), '5c4038', DEEP); p.put({q for q in c if q[0] > 86} | {q for q in c if (q[0], q[1] - 1) not in c}, 'c98a4c'); p.put(stroke(C((90, 120), (97, 126))), 'b07840')
    p.part(fill(C((92.5, 110), (96, 113), (96.6, 118), (88.4, 118), (89, 113))), '74503e', DEEP); p.put(stroke(C((93, 110), (95, 113), (96, 117))), 'e0a060'); p.part(brush(C((89, 119), (92.5, 120), (96, 119)), 3, 3, 3), 'e03a2c', DEEP); p.part(fill(C((95, 124, 1), (101, 124, 1), (101, 129), (95, 129))), 'b07840', DEEP); p.put(set(C((98, 126), (96, 126), (97, 126), (99, 126))), '6b4630')
    for roof, top in ((fill([(-6, 140, 1), (-6, 112, 1), (18, 104, 1), (50, 128, 1), (52, 140, 1)]), 18), (fill([(190, 140, 1), (190, 116, 1), (160, 108, 1), (134, 129, 1), (132, 140, 1)]), 160)):
        q_ = p.part(roof & w, NIGHT[4], DEEP); p.put({q for q in q_ if (q[1] - abs(q[0] - top) // 2) % 5 == 0}, NIGHT[5]); p.put({q for q in q_ if (q[0], q[1] - 1) not in roof}, GOLD[3] if False else NIGHT[1]); p.put({q for q in q_ if (q[0], q[1] - 1) not in roof and (q[0] > 18 if top == 18 else q[0] < 160)}, GOLD[3])
    for x in (153, 167): p.cel({(x + i, y) for i in (0, 1, 2) for y in range(90, 111)}, [GOLD[3], GOLD[5], NIGHT[4], NIGHT[4]], (1, 0), 1, DEEP)
    p.cel(flat([(149, 91), (161, 79), (174, 91)]), [NIGHT[1], NIGHT[3], NIGHT[4], NIGHT[4]], (1, 1), 4, DEEP); B = tilt(24, (161, 92)); b = p.cel(fill(B((-2, 0, 1), (2, 0, 1), (4, 5), (4.6, 10), (7, 13, 1), (-7, 13, 1), (-4.6, 10), (-4, 5))), [GOLD[1], GOLD[2], GOLD[3], GOLD[4]], (1, -1), 3, DEEP); p.part(oval(*B((0, 14.6))[0], 1.8, 1.8), GOLD[3], DEEP)
    p.rows(15, 92, ['k.....k', 'kk...kk', 'kkkkkkk', 'kgkkgkk', 'kkkkkkk', '.kkkkk.', '.kkkkkh', 'kkkkkkh', 'kkkkkkh', 'kkkkkkh', 'kkkkkkh', 'kkkkkk.'], {'k': DEEP, 'g': GOLD[1], 'h': GOLD[3]})
    return p

# ---------------------------------------------------------------- 9. The First Lamp: everyone is here, and one of them is holding his breath
LAMP = (84, 42)
BRONZE = ['ffe08a', 'd99a3c', '9a5f2c', '5a3424']
FROST = ['d6e8ff', '92b4e8', '5c7ec2', '34508c']
TAN = ['e8b07c', 'c4844e', '94593a', '5e3630']
GREY = ['d8d4d2', 'a8a4a8', '78737e', '4a4553']
COAT = ['8a7a78', '5f5058', '41363f', '2a2229']

def face(p, T, skin, by):
    """A head side on, its nose to +x: lit on the side of the lamp."""
    m = p.cel(fill(T((-2, -12), (4, -12.6), (8, -10), (9.4, -6), (9, -3.4), (10.4, -1), (13.6, 3.6, 1), (10.4, 5), (9.6, 5.8), (10.8, 7.4), (9.6, 8.6), (10.4, 10), (9, 11.4), (9.2, 13.6), (6, 15.4), (0, 13.4), (-5, 9), (-6, 2), (-6, -6))), skin, by, 5, None)
    p.put(near(m), '1a1018', {q for q in near(m)}); return m

def nine():
    p = Plate(); p.most = 60; lit, eyes = [], []; w = p.paper([(14, 12), (60, 8), (120, 8), (170, 8), (180, 40), (177, 100), (168, 128), (100, 131), (30, 130), (8, 118), (6, 60)], 31)
    m = noise(9, 7); far = lambda q: math.hypot(q[0] - LAMP[0], (q[1] - LAMP[1]) * 1.05) + 7 * (m(*q) - .5); K, L, R = '1a1018', (-1, 1), (1, 0)
    for q in w: d = far(q); p.px[q] = rgb(['c98a4a', 'a0683e', '7c4e38', '5c3a34', '43303a', '342a3c'][sum(d > k for k in (15, 24, 35, 48, 66))])
    # him: too big for the light, his cheeks full, and very careful
    p.cel(fill([(126, 38), (127, 29), (132, 24), (139, 24.6), (143, 30), (143, 37)]), DRAKE[1:] + [DEEP], R, 4, K)
    g = p.cel(fill([(117, 46), (116, 40), (122, 34), (130, 35.4), (138, 34), (145, 26), (156, 19), (168, 14), (196, 12, 1), (196, 100, 1), (176, 84), (163, 75), (151, 73), (140, 74), (130, 71), (121, 64), (117, 57)]), DRAKE[1:] + [DEEP], R, 7, K)
    p.put(brush([(125, 37), (136, 38), (144, 30), (154, 23)], 1, 3, 1), DRAKE[1], g); p.put(brush([(158, 46), (164, 56), (161, 70)], 1, 5, 1), DRAKE[3], g); p.put(brush([(138, 38), (145, 31), (154, 31), (160, 37)], 1, 3.4, 1), DRAKE[3], g)
    ck = oval(134, 61, 9, 8); p.put(ck, 'd4503a', g); p.put({q for q in ck if (q[0] + 2, q[1] + 2) not in ck}, DRAKE[3], g); p.put(brush([(127, 60), (129, 56), (134, 54)], 1, 2.4, 1), DRAKE[1], g); p.put(stroke([(142, 53), (145, 60), (142, 68)]), DEEP, g)
    for x, y in ((134, 45), (150, 52), (154, 60), (130, 48), (164, 34), (168, 42), (170, 28), (172, 56), (168, 68)): p.put({(x - 1, y), (x, y + 1), (x + 1, y)}, DRAKE[3], g)
    p.put(oval(121.5, 40.6, 2.6, 1.9), DEEP, g); p.put(stroke([(118, 51), (124, 53.4), (128, 51.6)]), DEEP, g); p.part(fill([(122, 53, 1), (125.4, 53, 1), (123.8, 58, 1)]), 'fff0c8', DEEP)
    for c in ([(120, 51.4), (114, 52), (111.6, 54.4), (114, 57), (120, 57.6)], [(120, 45), (114, 45.4), (110.8, 48), (113, 50.4), (120, 50.8)]): p.cel(fill(c), ['f2935a', 'd2553a', 'a8382f', DRAKE[3]], (1, -1), 2, DEEP)
    # the gate's beam, and its hook
    beam = p.cel(flat([(6, 5), (178, 3), (178, 12), (6, 14)]), ['c89a6a', '8a6248', '5c4038', '3a2a2c'], (0, -1), 3, K)
    for x in range(10, 176, 9): p.put(stroke([(x, 8 + x % 3), (x + 6, 8 + x % 3)]), '5c4038', beam)
    horn = p.cel(brush([(158, 18), (168, 10), (181, 3)], 9, 7, 3), ['fff0c8', 'e6c79c', 'a88a88', '5f4f6c'], R, 3, K); horn |= near(horn)
    # them, one behind the other
    def bust(x, y, robe, k=1): p.cel(fill([(x - 40, 140, 1), (x - 32 * k, y + 36), (x - 14 * k, y + 21), (x + 4, y + 21), (x + 12 * k, y + 36), (x + 15 * k, 140, 1)]), robe, L, 6, K)
    T = tilt(-10, (41, 48), 1.3); bust(41, 48, COAT, 1.1); f = face(p, T, TAN, L)
    h = p.cel(fill(T((8.6, -9.6), (4, -14), (-3, -15.6), (-11, -12), (-15, -4), (-17, 5, 1), (-12, 5), (-15, 13, 1), (-9, 11), (-9, 17, 1), (-5, 9), (-5.4, 3), (-2.4, 1), (-2.4, -6), (3, -9))), SILVER, L, 3, K)
    for c in ([(6, -11), (-2, -11), (-9, -6), (-13, 2)], [(1, -9), (-6, -5), (-10, 3), (-12, 9)]): p.put(brush(T(*c), 0, 1.4, 0), SILVER[2], h)
    b = p.cel(fill(T((9.6, 6), (12, 8.4), (10, 9.4), (11.6, 13), (13, 19, 1), (7, 20), (1, 17), (-3, 10), (-3.4, 4), (0, 8), (4, 9), (7, 7))), SILVER, L, 3, K); p.put(stroke(T((8, 9.4), (10, 9.2))), K, b); p.put(stroke(T((3, 11), (5, 16), (8, 18.6))), SILVER[2], b)
    p.part(brush(T((3.4, -4), (7.6, -6), (12, -4)), 1.6, 3.4, 1.4), SILVER[0], '94593a'); lit += [f | h | b]; eyes += [T((6.2, -1.6))[0]]; p.put(brush(T((-1, 1), (2, 3.4), (4, 5.6)), 1, 3, 1), 'd07858', f)
    T = tilt(-10, (19, 92), 1.16); bust(19, 92, COAT); f = face(p, T, FACE[1:] + ['7a4a50'], L); h = p.cel(fill(T((7, -11), (6, -18, 1), (1, -14), (-2, -20, 1), (-5, -14), (-11, -17, 1), (-11, -9), (-17, -6, 1), (-12, 0), (-15, 6, 1), (-8, 8), (-5, 2), (-2, -6))), GREY, L, 3, K); lit += [f | h]; eyes += [T((5.8, -1.4))[0]]; p.put(brush(T((4, -4), (7, -5), (10, -4)), 1, 2, 1), GREY[0]); p.put(stroke(T((5, 9), (8, 9), (10, 7.6))), K, f)
    # Maren doesn't step back
    p.cel(fill([(58, 62), (48, 70), (43, 86), (40, 108), (32, 126), (28, 140, 1), (64, 140, 1), (62, 112), (60, 94)]), SILVER, L, 7, K); p.cel(fill([(26, 140, 1), (36, 124), (54, 106), (66, 104), (78, 116), (84, 130), (86, 140, 1)]), LILAC, L, 8, K)
    T = tilt(-14, (61, 83), 1.36); q = p.part(brush(T((-6, -5), (-13, -12), (-22, -20)), 1.2, 5, 1.2), 'b8743f', K); p.put(brush(T((-6, -5), (-12, -12), (-21, -20)), 0, 2.4, 0), 'e3a868', q)
    p.cel(fill(T((-4, 8), (5, 12), (4, 20), (-8, 22))), FACE, L, 5, K); f = face(p, T, FACE, L); p.put(fill(T((5, -10), (8.6, -6), (8.4, -3), (4, -4))) | fill(T((9.4, -1), (12.8, 3.4), (9.6, 4), (8.4, 2))) | fill(T((3.4, 5), (7, 3.8), (8.4, 6), (5, 8.4))), FACE[0], f); p.put(fill(T((-4, 4), (1, 8), (6, 12), (6, 15), (-3, 13))), FACE[2], f)
    h = p.cel(fill(T((6.6, -11), (1, -15.6), (-8, -13), (-13, -3), (-13, 10), (-17, 26), (-15, 42, 1), (-9, 30), (-7, 38, 1), (-4, 22), (-5, 10), (-4, 2), (-1, -5))), SILVER, L, 5, K)
    for c in ([(3, -13), (-6, -6), (-9, 6), (-12, 30)], [(4, -11.6), (-3, -6), (-6.4, 4), (-7, 24)]): p.put(stroke(T(*c)), SILVER[3], h)
    x, y = map(math.floor, T((7.4, .4))[0]); p.put(stroke(T((3.4, -4.8), (6.4, -6.4), (9.4, -5.6))), SILVER[2], f); p.rows(x - 3, y - 3, ['.gggg.', 'gwwwwg', 'gwwkkg', 'gwwkkg', 'gwwwwg', '.gggg.'], {'g': 'd99a2c', 'w': 'fff6d8', 'k': K}); p.put({(x + 1, y - 1)}, 'ffffff'); p.put(stroke(T((-4, -.6), (2.6, .2))), 'd99a2c', f - h)
    p.put(stroke(T((5, 9.8), (8, 9.6), (10, 8.2))), FACE[3], f)
    # on the far side: Wenna, who is laughing already
    T = tilt(12, (148, 104), 1.2, -1); p.cel(fill([(122, 140, 1), (128, 130), (142, 122), (160, 124), (174, 140, 1)]), ['7f97cf', '4a609f', '2f4079', '212c5a'], R, 6, K); f = face(p, T, FACE, R); wen = [(f, 2.4, .8)]
    for a, b in ((-13, 6), (-13, -1), (-10, -8), (-4, -13), (3, -14.6), (8, -12), (-8, 10), (-7, 0), (-3, -7), (3, -10)): c = T((a, b))[0]; wen += [(p.cel(oval(*c, 5, 4.6), SILVER, R, 2, K), 1.5, .5)]; p.put({(math.floor(c[0]) + i, math.floor(c[1])) for i in (0, 1)}, SILVER[2])
    p.put(stroke(T((4, -.4), (6.4, -2), (9, -.6))), K, f); p.part(oval(*T((12, 3.4))[0], 3, 2.8), 'f0a088', FACE[3]); p.put(fill(T((3, 7), (7, 8.4), (11, 7), (9.6, 12.4), (5, 12))), '5a2430', f); p.put(fill(T((5, 10.6), (8.6, 10.8), (7, 12.4))), 'd8607a', f); p.put(brush(T((1, 4), (3, 5.4), (5, 6)), 1, 2.4, 1), 'f0a088', f)
    # her arms, up to the lamp
    for c, k in (([(104, 122), (103, 98), (99, 79)], (15, 12, 9)), ([(68, 124), (90, 110), (87, 82)], (20, 14, 10))):
        v = p.cel(brush(c, *k), LILAC, (1, 1), 5, K); x, y = c[2]; p.put(brush([(x + 1, y + 7), (x + 3, y + 18), (c[1][0] - 1, c[1][1] + 4)], 0, 2.4, 0), LILAC[3], v); cf = p.part(oval(x, y - 1, k[2] * .56, 2.6), LILAC[3], K); p.put({q for q in near(cf) if q[1] > y - 1}, LILAC[0])
    # Pip, underneath: his helmet has the lamp in it
    p_, p = p, Plate(); p.cel(fill([(66, 140, 1), (72, 128), (90, 124), (104, 128), (110, 140, 1)]), ['a9d4ee', '6fb0d8', '4680b0', '2c527c'], (0, 1), 4, K); p.part(brush([(100, 104), (107, 102.6), (113, 100.4)], 3.4, 3, 4), GREY[1], K)
    p.cel(fill([(78, 110), (77, 118), (81, 113), (98, 113), (103, 118), (102, 110)]), ['ffb45c', 'e07c3c', 'a8502c', '6a2f28'], (0, 1), 2, K); f = p.cel(fill([(79, 110), (78, 118), (82, 126), (90.5, 130), (99, 126), (103, 118), (102, 110)]), ['ffe6c8', 'ffd2a6', 'e6a880', 'b06c58'], (0, 1), 4, K)
    pan = p.cel(flat([(76, 98), (103, 96), (104, 109), (78, 111)]) | oval(89.6, 97.6, 13.6, 4), GREY, (0, 1), 4, K); p.put(oval(89.6, 97.4, 11.6, 2.8), GREY[0], pan); p.put(brush([(86, 96), (91, 98.4), (96, 97)], 1, 2.4, 1), 'ffffff', pan)
    p.part(oval(90, 104, 3, 3.6), 'ffd23c', GREY[2]); p.put(oval(90, 104, 1.6, 2.2), 'fffbe8')  # the lamp again
    for x in (85.5, 95.5): p.put(oval(x, 115.4, 3, 3), 'fffdf4', f); x = math.floor(x); p.put({(x + i, y) for i in (0, 1) for y in (113, 114, 115)}, K); p.put({(x + 1, 113)}, 'ffffff'); p.put(stroke([(x - 3, 113), (x, 112), (x + 3, 113)]), K, f)
    p.part(oval(90.5, 118.4, 2.2, 1.6), 'ffc89c', 'e09470'); p.put(oval(82.4, 120, 2, 1.4) | oval(98.6, 120, 2, 1.4), 'f29a80', f); p.put(fill([(84.6, 121), (90.5, 122.6), (96.4, 121), (94, 126.6), (87, 126.6)]), '6a2430', f); p.put({(x, 122) for x in (86, 87, 88, 91, 92, 93, 94)} | {(x, 123) for x in (87, 88, 91, 92, 93)}, 'fffdf4', f)
    kid = {(x + 14, y): c for (x, y), c in p.px.items()}; p = p_; p.px.update(kid)
    # only as far as the light reaches
    her = set().union(*(m_ for m_, _, _ in wen)); closer = lambda q: 28 if q in kid else 12 if q in her else 0  # Pip has pushed to the front
    reach = lambda q: [1, .86, .71, .56, .42, .29, .18][sum(far(q) - closer(q) > t for t in (36, 48, 60, 73, 87, 102))]
    p.px = {q: tuple(min(255, round(c * k * reach(q) + a)) for c, k, a in zip(v, (1.08, .88, .62), (6, 4, 16))) for q, v in p.px.items()}
    top = {}  # what is in front keeps its own edge
    for i, (m_, _, _) in enumerate(wen): top.update(dict.fromkeys(m_, i))
    for i, (m_, far_, k) in enumerate([(m_, 1.7, 0) for m_ in lit] + wen):  # the edge of a face that looks at the lamp
        for x, y in m_ & w:
            d = math.hypot(LAMP[0] - x, LAMP[1] - y); (k == 0 or top[(x, y)] == i - len(lit)) and (round(x + far_ * (LAMP[0] - x) / d), round(y + far_ * (LAMP[1] - y) / d)) not in m_ and p.tint({(x, y)}, 'ffb45c', k or .3 + .3 * reach((x, y)))
    for x, y in eyes: p.rows(math.floor(x), math.floor(y) - 1, ['kkkkk', '.wwko', '.wwkk', '..kk.'], {'k': K, 'w': 'f0d8a8', 'o': 'ffe388'})
    p.rows(24, 119, ['gk..kg', 'gk..kg'], {'g': 'a8d048', 'k': '4f7a2c'}); p.put({(23, 119), (30, 119), (23, 120), (30, 120)}, 'a8d048')
    p.rows(15, 64, ['..kkkk...', '.kyyyyk..', 'kyyykyoo.', 'kYyyyyk..', '.kYyyyyk.', 'kYYyyyyk.', 'kkYYyyk..', '..kkkk...'], {'k': K, 'y': 'e8b034', 'Y': 'a8702a', 'o': 'd0642a'})
    for x in (99, 109): p.put({(x + i, y) for i in range(-3, 3) for y in (114, 115, 116)} - {(x - 3, 116), (x + 2, 116), (x, 114), (x + 1, 114), (x, 115), (x + 1, 115)}, 'ffe6b8'); p.put({(x + 1, 113)}, 'fffbe8')
    p.put({(x, 122) for x in (100, 101, 102, 105, 106, 107, 108)} | {(x, 123) for x in (101, 102, 105, 106, 107)}, 'ffe6b8')
    for r_, k in ((19, .16), (13, .3)): p.tint(oval(84.5, 41, r_, r_), 'ffb84a', k)
    I = '2a1410'; p.put(stroke([(84, 12), (87, 15), (86, 18), (84, 20)]) | stroke([(84, 9), (84, 12)]), I); p.part(oval(84.5, 21.5, 2.6, 2.2) - oval(84.5, 21.5, 1.2, 1), BRONZE[2], I)
    p.cel(fill([(73, 30, 1), (76, 26), (81, 23), (86, 23.4), (88.4, 26.4), (91, 25.4), (96, 30, 1)]), BRONZE, (0, -1), 2, I); p.put({(88, 27), (89, 28), (87, 28)}, BRONZE[3]); dr = p.part(flat([(73, 31), (66, 34), (66, 55), (73, 52)]), BRONZE[1], I); p.put(flat([(71.6, 34), (68, 35.6), (68, 52), (71.6, 50.4)]), 'e8a85a', dr); p.put(stroke([(69, 38), (69, 44)]), 'ffd98a', dr)
    gl = p.part(flat([(75, 31), (94, 31), (93, 51), (76, 51)]), 'e89a48', I); p.put(oval(84.5, 43, 8, 8.6), 'ffc860', gl); p.put(oval(84.5, 43.4, 5, 6.4), 'ffeaa0', gl); p.put(fill([(84.5, 36, 1), (87, 42), (86.6, 45), (84.5, 46.6), (82.4, 45), (82, 42)]), 'fffbe8', gl); p.put(fill([(84.5, 42), (85.8, 44), (84.5, 46), (83.2, 44)]), 'ff9a3c', gl); p.put({(84, 46), (84, 47), (84, 48)}, I); p.part(flat([(81, 49), (88, 49), (87, 51), (82, 51)]), BRONZE[2], I)
    for a in ([(75, 31), (76, 42), (76, 51)], [(94, 31), (92, 40), (93, 51)]): p.part(brush(a, 2, 2, 2), BRONZE[1], I)
    p.cel(fill([(73, 52, 1), (96, 52, 1), (94, 57, 1), (83, 57), (80, 55.4), (77, 57), (75, 56.6, 1)]), BRONZE, (0, 1), 2, I)
    # two old hands under it, not afraid
    HAND = ['ffe9b8', 'f0ba74', 'bc7844', '74402c']
    p.cel(brush([(99, 78), (100, 70), (99, 63)], 5, 4.6, 6), HAND, (1, 0), 2, I); p.cel(fill([(94, 57), (97, 54), (101, 55), (103, 59), (101, 64), (97, 65), (94, 61)]), HAND, (1, 1), 2, I); p.cel(brush([(99, 57), (96, 55), (92, 55.4)], 3.4, 3.2, 3), HAND, (0, 1), 1, I)
    p.cel(brush([(87, 81), (86, 74), (84, 67)], 5.4, 5, 7), HAND, (1, 0), 2, I); a = p.cel(fill([(72, 55), (74, 60), (78, 65), (84, 68), (89, 65), (90, 60), (88, 57.6), (80, 58.4), (76, 57)]), HAND, (1, 1), 3, I)
    for c in ([(75, 60), (82, 61)], [(78, 63), (84, 64)]): p.put(stroke(c), HAND[3], a)
    p.cel(brush([(88, 63), (88, 57), (85.6, 53.6)], 4.2, 3.8, 3.2), HAND, (1, 0), 1, I)
    # his eyes on the wick, and one thread of flame: there. small.
    fin = p.cel(fill([(167, 52), (176, 43, 1), (176, 51), (186, 50, 1), (180, 58), (187, 66, 1), (176, 65), (168, 62)]), ['a03632', '7a282c', '561a26', DEEP], R, 3, DEEP)
    for c in ((175, 46), (183, 52), (183, 64)): p.put(stroke([(168, 57), c]), '421320', fin)
    red = {'k': DEEP, 'r': 'b03a30', 'y': 'f8c440', 'o': 'd08a2c', 'w': 'fffbe8'}
    p.rows(141, 33, ['..kkkkkkk.......', '.krrrrrrrkkk....', 'krkkkkkrrrrrkk..', 'kkykkyykkkkrrrk.', 'kyykkyyyyyykkkkk', 'kywkkyyyyyyyyook', '.kykkyyyyyyyook.', '..kkkyyyyyoook..', '....kkkkkkkk....'], red)
    p.rows(130, 27, ['....kkkkk.', '..kkrrrrrk', '.krrrkkkkk', 'kkkkyykkyk', 'koyyyykkyk', 'koyyyykwyk', '.koyykkkk.', '..kkkkkk..'], red); p.rows(161, 25, ['.k..', 'kbk.', 'kbbk', 'kwbk', '.kk.'], {'k': DEEP, 'b': '9cc4dc', 'w': 'f4fbff'})
    th = {(math.floor(x), math.floor(y)) for x, y in curve([(111, 51), (106, 50.8), (100, 48.4), (94, 48.6), (89, 46.4), (86, 46.4)], False, 24)}; p.tint(near(near(near(th) | th) | th), 'ffb84a', .3); p.put({(x, y + 1) for x, y in th if 91 < x < 107}, 'ff8a34')
    for x, y in th: p.put({(x, y)}, 'fff6c8' if x < 99 else 'ffe07a' if x < 106 else 'ffb040')
    over = w | beam | near(beam) | horn; p.px = {q: v for q, v in p.px.items() if q in over}; p.thin = {q for q in p.rim if q not in beam and q not in horn and q[1] > 16}
    return p

# ---------------------------------------------------------------- 10. After the last page: one long table, and the empty chair is yours
DUSK = ['ffeab0', 'ffcf92', 'f9a888', 'd98a9c', 'a97cae', '7a6aa6']
INK10 = '33182a'
CLOTH = ['fffbea', 'f8ebcc', 'e3c8b0', 'bb9298']
WOOD = ['d99a5c', 'a4683c', '74432e', '4a2a26']

def guest(p, x, y, skin, robe, eyes='dot', mouth='smile', look=0, wide=9):
    """Somebody at the table, facing us: shoulders and a face; the hair is laid on after."""
    p.cel(fill([(x - wide, 92, 1), (x - wide + .6, y + 13), (x - wide * .5, y + 8), (x + wide * .5, y + 8), (x + wide - .4, y + 13), (x + wide, 92, 1)]), robe, (1, 1), 3, INK10)
    f = p.cel(oval(x, y, 6.4, 7.4), skin, (1, 1), 2, INK10); p.put({(x + d * a, y + 3) for d in (-1, 1) for a in (4, 5)}, mix(skin[1], 'f0604c', .45), f)
    for e in (x - 3 + look, x + 3 + look): p.put({'dot': {(e, y), (e, y + 1)}, 'shut': {(e - 1, y + 1), (e, y), (e + 1, y + 1)}}[eyes], INK10, f)
    x += look; p.put({(x, y + 2), (x + 1, y + 2)}, skin[2], f); up = {(x - 3, y + 4), (x + 3, y + 4)}
    p.put({'smile': up | {(x + i, y + 5) for i in (-2, -1, 0, 1, 2)}, 'laugh': {(x + i, y + 4) for i in range(-3, 4)} | {(x + i, y + 5) for i in range(-2, 3)} | {(x - 1, y + 6), (x, y + 6), (x + 1, y + 6)}}[mouth], '7a2c34', f)
    if mouth == 'laugh': p.put({(x + i, y + 4) for i in range(-2, 3)}, 'fff6e0', f); p.put({(x, y + 6), (x - 1, y + 6)}, 'e0605c', f)
    return f

def cheers(p, pts, robe, skin, what='mug', side=1):
    """An arm up, and what it holds."""
    p.cel(brush(pts, 7, 5.6, 4.6), robe, (1, 1), 2, INK10); x, y = map(math.floor, pts[-1][:2])
    if what == 'ladle': p.part(brush([(x, y + 3), (x + 1, y - 8), (x + 2, y - 15)], 1.4, 1.4, 1.4), GREY[1], INK10); p.cel(fill([(x - 2, y - 19, 1), (x + 8, y - 19, 1), (x + 7, y - 14), (x + 3, y - 12.6), (x - 1, y - 14)]), GREY, (1, 1), 2, INK10); p.put({(x + i, y - 19) for i in range(-1, 8)}, 'f08a3c')
    else:
        p.part(brush([(x + 3.5 * side, y - 6), (x + 7 * side, y - 4), (x + 3.5 * side, y - 1)], 1.3, 1.3, 1.3), WOOD[1], INK10); p.cel(flat([(x - 3, y - 8), (x + 4, y - 8), (x + 4, y + 1), (x - 3, y + 1)]), WOOD, (1, 0), 2, INK10); p.put({(x + i, y - 2) for i in range(-3, 5)}, GREY[1])
        p.part(oval(x - 1.6, y - 9, 2.4, 2) | oval(x + 2, y - 9.6, 2.8, 2.4), 'fffbea', INK10); p.put({(x - 2, y - 7), (x - 2, y - 6), (x + 3, y - 7)}, 'fffbea')
    p.cel(oval(x, y + .6, 2.6, 2.4), skin, (1, 1), 1, INK10)

def ten():
    p = Plate(); w = p.paper([(14, 16), (60, 8), (120, 8), (170, 14), (180, 60), (176, 110), (160, 130), (104, 134), (52, 134), (14, 130), (8, 116), (6, 60)], 47); n, m = noise(26, 5), noise(8, 6)
    for q in w: d = 62 - q[1] + 14 * (n(q[0], min(H, q[1] * 2)) - .5) + 4 * (m(q[0], min(H, q[1] * 2)) - .5); p.px[q] = rgb(DUSK[sum(d > k for k in (8, 17, 27, 37, 48))])
    # the mountain, quiet, with its one light; the square, every window lit: no ink so far off
    hill = p.put(fill([(100, 74, 1), (118, 58), (130, 50), (139, 38), (145, 31, 1), (150, 38), (155, 43), (164, 54), (176, 60), (192, 70, 1), (192, 78, 1), (100, 78, 1)]), 'ab86ac', w) & w; p.put(fill([(145, 31, 1), (139, 38), (130, 50), (118, 58), (100, 74, 1), (126, 70), (138, 58), (140, 50), (145, 44)]), 'd39fae', hill); p.put(fill([(145, 31, 1), (141, 36), (138, 41, 1), (142, 39.6), (145, 43, 1), (148, 39), (152, 40, 1), (149, 36)]), 'fbe9dc', hill); p.tint(oval(154, 52, 3, 3) & hill, 'ffe58c', .45); p.put({(154, 52), (154, 51)}, 'fff6c8')
    for x, y, a, h, r, c in ((0, 48, 22, 26, 10, 0), (62, 50, 20, 24, 9, 1), (24, 45, 22, 30, 12, 1), (44, 51, 22, 24, 9, 0), (80, 46, 19, 28, 11, 0), (97, 53, 17, 20, 8, 1), (166, 50, 20, 26, 10, 0)):
        p.put(flat([(x, y), (x + a, y), (x + a, y + h), (x, y + h)]), ('dea398', 'cf969c')[c], w); p.put({(x + a - 6 + i, y - r + j) for i in range(3) for j in range(-4, 3)}, 'a8748c', w); rf = p.put(flat([(x - 2, y + 1), (x + 4, y - r), (x + a - 4, y - r), (x + a + 2, y + 1)]), ('b56c7c', 'a07092')[c], w) & w
        p.put({q for q in rf if (q[1] - y) % 4 == 0 and (q[0] + q[1]) % 3}, ('a05a70', '8c6084')[c]); p.put({q for q in rf if (q[0], q[1] - 1) not in rf}, 'eab0a4')
        for i in (4, a - 7): p.put(flat([(x + i, y + 4), (x + i + 3, y + 4), (x + i + 3, y + 9), (x + i, y + 9)]), 'ffe894', w)
    for q in w:
        if q[1] > 84: p.px[q] = rgb(['eab48e', 'd3958c', 'b0748c', '8c5e80'][sum(math.hypot((q[0] - 78) / 2.2, q[1] - 112) + 8 * (m(*q) - .5) > k for k in (14, 24, 34))]) if (q[0] + (q[1] // 4) * 4) % 8 and q[1] % 4 else rgb('a87088')
    paint = dict(p.px)
    # five lanterns on a line, and every colour there is
    rope = curve([(4, 9), (46, 23), (92, 27), (138, 21), (180, 6)], False, 40); p.put({(math.floor(x), math.floor(y)) for x, y in rope}, INK10)
    for x, y in ((4, 9), (180, 6)): p.part(oval(x, y, 1.6, 1.6), 'e8b078', INK10)
    for i, c in zip(range(3, 160, 6), ['e0463a', 'f6c23c', '5fa84a', '4a8cc8', '8a5cb8', 'f08a3c'] * 5):
        x, y = rope[i]
        if all(abs(x - k) > 7 for k in (20, 56, 92, 128, 162)): p.part(flat([(x - 2.4, y + 1), (x + 2.6, y + 1), (x, y + 6.4)]), c, INK10)
    for k in (20, 56, 92, 128, 162):
        y = min(rope, key=lambda q: abs(q[0] - k))[1] + 7
        for r, t in ((13, .22), (9, .3)): p.tint(oval(k + .5, y, r, r) & w, 'ffe07a', t)
        p.part({(k, math.floor(y) - i) for i in (4, 5, 6)}, INK10, INK10); p.cel(oval(k + .5, y, 4.6, 4.2), ['fffbe0', 'ffe88a', 'ffc64a', 'e8923a'], (0, 1), 3, INK10)
    # everyone, and they have seen you
    at = lambda x, y, k=1.12: (lambda *pts: [(x + a * k, y + b * k, *r) for a, b, *r in pts]); PALE, PLAIN, TANN, BROWN = FACE, ['ffdca8', 'f4b872', 'd08a50', 'a05a38'], ['f0bf86', 'd99a60', 'b87446', '8a4e36'], ['dc9f66', 'b87547', '94593a', '6a3a2c']
    GINGER, BLACK, WHITE = ['ffb060', 'ee7c34', 'b8522c', '7c3024'], ['6a5a78', '3c3048', '261c2e', '1a1220'], ['ffffff', 'f3e9e2', 'd3c3c8', 'a894a4']; BLUE = ['6d9af0', '3f6cc4', '2c4c96', '1e3468']; DARK = ['7c6e78', '54485a', '3a3040', '261e2c']
    x, y = 43, 61; K = at(x, y); p.cel(oval(x + 1, y - 11, 4.6, 4), GINGER, (1, 1), 2, INK10); guest(p, x, y, PLAIN, WHITE, 'dot', 'laugh'); p.cel(fill(K((-6.6, 2), (-7, -4), (-2, -8), (3, -8), (7, -4), (6.8, 2), (4.6, -3.4), (-2, -4))), GINGER, (1, 1), 2, INK10)
    x, y = 60, 64; K = at(x, y); guest(p, x, y, BROWN, BLUE, 'dot', 'laugh'); p.cel(fill(K((-6.6, 1), (-7, -5), (0, -9), (7, -5), (6.6, 1), (5, -2.4), (-5, -2.4))), BLACK, (1, 1), 2, INK10); p.put({(x + d * i, y + j) for d in (-1, 1) for i, j in ((6, 4), (5, 5), (5, 6), (4, 6), (4, 7))} | {(x + i, y + 7) for i in range(-4, 5)}, BLACK[1])
    x, y = 119, 62; K = at(x, y); guest(p, x, y, PLAIN, DARK, 'dot', 'laugh'); p.cel(fill(K((-6, 1), (-9, -1, 1), (-6.4, -4), (-8, -9, 1), (-3, -7), (0, -11, 1), (2, -7), (7, -9, 1), (6.4, -4), (9, -2, 1), (6, 1), (4, -3.4), (-4, -3.4))), GREY, (1, 1), 2, INK10)
    x, y = 104, 61; K = at(x, y); guest(p, x, y, TANN, DARK, 'dot', 'smile', -1, 11); p.cel(brush([(110, 64), (113, 68), (112, 77)], 3, 4.4, 1.4), SILVER, (1, 1), 2, INK10); p.part(oval(111, 65, 1.6, 1.6), WOOD[1], INK10); p.cel(fill(K((-6.2, 0), (-7, -5), (-2, -9), (4, -8.6), (7.4, -4), (7.2, 1), (5.8, 2), (5.6, -2), (-4, -4.4))), SILVER, (1, 1), 2, INK10); p.cel(fill(K((-5.4, 4), (-2, 4), (0, 3.4), (3, 4), (5.6, 3), (5, 9), (0, 12), (-4.6, 9))), SILVER, (1, 1), 2, None); p.put({(x - 3, y + 6), (x - 2, y + 7), (x - 1, y + 7), (x, y + 7), (x + 1, y + 6)}, '7a2c34'); p.put({(x + i, y - 2) for i in (-6, -5, -4, -3, 1, 2, 3)} | {(x + 1, y - 3), (x + 2, y - 3), (x + 3, y - 3)}, SILVER[0])
    p.cel(brush([(95, 85), (104, 81), (114, 84)], 7, 7, 7), DARK, (0, 1), 3, INK10); p.cel(oval(111, 82, 3, 2.4), TANN, (1, 1), 1, INK10)
    x, y = 88, 64; K = at(x, y); p.cel(fill(K((-7, -3), (-3, -9), (3, -9), (7, -3), (8.6, 10), (8, 20), (-8, 20), (-8.6, 10))), SILVER, (1, 1), 3, INK10); f = guest(p, x, y, ['ffeed6', 'fcdab8', 'ecb894', 'cf9078'], ['e4d8f4', 'b8a4da', '8c78b4', '604f88'])
    for e in (x - 3, x + 3): p.put({(e + i, y + j) for i in (-1, 0, 1) for j in (-1, 2)} | {(e + i, y + j) for i in (-2, 2) for j in (0, 1)}, 'd9962c', f)
    q = p.part(brush(K((-5, -5), (-9, -11), (-10, -18)), 1, 4.4, 1), 'c07c44', INK10); p.put(brush(K((-5, -5), (-8.6, -11), (-9.6, -17)), 0, 2, 0), 'e8b078', q); p.cel(fill(K((0, -8.6), (-6, -6), (-7.6, 3), (-7, 15), (-5.4, 8), (-5.4, 0), (0, -5.4))) | fill(K((0, -8.6), (6, -6), (7.6, 3), (7, 15), (5.6, 8), (5.6, 0), (1, -5.4))), SILVER, (1, 1), 2, INK10)
    x, y = 17, 67; K = at(x, y); guest(p, x, y, PALE, FROST, 'shut', wide=10); p.cel(fill(K((-5.6, 4), (-2, 4), (0, 3.4), (2, 4), (5.6, 4), (4.6, 12), (0, 18, 1), (-4.6, 12))), SILVER, (1, 1), 2, INK10); p.put({(x - 2, y + 6), (x - 1, y + 7), (x, y + 7), (x + 1, y + 7), (x + 2, y + 6)}, '7a2c34'); p.put({(x + i, y + j) for i in (0, 1) for j in (2, 3)}, 'f0957c'); K = at(x, y - 2)
    p.cel(fill(K((-6.4, -5), (-4, -14), (2, -19), (9, -18, 1), (5.4, -12), (6.6, -5))), FROST, (1, 1), 3, INK10); p.put(brush(K((-5, -6.4), (0, -7), (6, -6.4)), 2.4, 2.4, 2.4), WOOD[1]); p.put({(x + i, y - 10 + j) for i in (0, 1) for j in (0, 1)}, 'ffd86a'); p.cel(fill(K((-13, -.6), (-7, -5), (0, -5.6), (7, -5), (13, -.6), (6, -2.8), (-6, -2.8))), FROST, (0, 1), 2, INK10)
    cheers(p, [(25, 82), (31, 74), (31, 61)], FROST, PALE); cheers(p, [(48, 80), (52, 73), (51.6, 61)], WHITE, PLAIN, 'ladle'); cheers(p, [(67, 81), (72, 74), (71, 63)], BLUE, BROWN, side=-1); cheers(p, [(125, 78), (132, 70), (133, 58)], DARK, PLAIN)
    p.rows(128, 39, ['..kkkk....', '.kyyyyk...', 'kykyyyyk..', 'ooyyyYYYk.', 'okyyyyYYYk', '.kyyyyyYk.', '..kkkkkk..'], {'k': INK10, 'y': 'ffe04a', 'Y': 'e8a82c', 'o': 'f0782c'})
    # Pip, who can nearly see over
    x, y = 77, 80; K = at(x, y); guest(p, x, y, PLAIN, ['b4dcf4', '74b4e0', '4a84b8', '305a88'], 'dot', 'laugh', 0, 7); p.put({(x + 1, y + 4)}, '7a2c34'); p.put(fill(K((-6, 0), (-6, -4), (6, -4), (6, 0), (4, -2.4), (-4, -2.4))), 'e07c3c'); p.part(brush([(70, 74), (59, 75)], 1.6, 1.6, 2.6), GREY[1], INK10); pan = p.cel(flat(K((-7, -2.6), (-6.4, -9.4), (6.4, -9.4), (7, -2.6))), GREY, (1, 1), 3, INK10); p.put({(x - 4, y - 8), (x - 3, y - 8), (x - 4, y - 7)}, 'ffffff', pan)
    # him, asleep among the plates
    p.cel(fill([(196, 60, 1), (180, 58), (164, 66), (158, 80), (164, 96), (196, 100, 1)]), DRAKE[1:] + [DEEP], (1, 1), 6, INK10)
    # the table; the goose would like the cloth
    top = p.part(flat([(5, 88), (190, 88), (190, 97), (2, 97)]), CLOTH[0], INK10); hem = [(x, 114 + 2 * math.sin(x / 5)) for x in range(50, 192, 2)]; cl = p.part(flat([(2, 98), (190, 98)] + hem[::-1] + [(48, 113), (43, 116), (37, 121), (35, 119), (35, 113), (26, 110), (14, 111), (3, 110)]), CLOTH[1], INK10)
    for x in range(58, 184, 11): p.put(brush([(x, 99), (x + 1, 107), (x - 1, 116)], 0, 3, 3), CLOTH[2], cl); p.put(stroke([(x + 3, 100), (x + 3, 114)]), CLOTH[0], cl)
    for a, c in ((8, 2), (18, 2), (28, 0), (35, 2), (42, 0), (49, 2), (55, 0)): p.put(brush([(a, 99), ((a + 36) / 2 + 1, 109), (36, 119)] if 22 < a < 60 else [(a, 99), (a + 2, 114)], 2.4 if c else 1, 1.4, 1), CLOTH[c], cl)
    p.put({q for q in cl if q[1] < 100}, CLOTH[2]); p.put({q for q in cl if (q[0], q[1] + 2) not in cl}, 'e0705c', cl)
    p.part(stroke([(11, 124), (16, 129)]) | stroke([(17, 123), (23, 128)]) | {(16, 128), (17, 128), (18, 129), (17, 130), (18, 130), (23, 127), (24, 127), (25, 128), (24, 129), (25, 129)}, 'f48a2c', INK10)
    g = p.cel(fill([(2, 118, 1), (8, 117), (14, 114), (19, 115), (21, 119), (18, 124), (12, 126), (7, 124), (6, 121)]), ['ffffff', 'f8f2f8', 'd4c8e4', 'a494bc'], (0, -1), 3, INK10); p.put(stroke([(8, 119), (11, 122), (16, 122)]), 'b8a8d0', g)
    nk = p.part(brush([(17, 119), (23, 119), (30, 118)], 6, 3, 3) | oval(30, 117.4, 3.4, 3), 'ffffff', INK10); p.put({q for q in near(nk) if q in g}, 'ffffff'); p.put({q for q in nk if (q[0], q[1] + 1) not in nk and q not in g}, 'd4c8e4'); p.part(flat([(33, 116), (38, 118), (37, 121), (33, 119)]), 'f48a2c', INK10); p.put({(31, 117), (31, 116), (30, 115), (29, 115)}, INK10)
    p.cel({(170 + i, y) for i in range(4) for y in range(118, 129)}, WOOD, (1, 0), 1, INK10)
    def plate(x, y, c=None, r=6): p.cel(oval(x, y, r, 2.2), ['ffffff', 'e9e4ee', 'bcb4cc', '8a80a4'], (0, 1), 1, INK10); c and p.cel(oval(x, y - 1.6, r - 2, 2.4), c, (1, 1), 1, INK10)
    plate(17, 93, ['ffd28a', 'd98e44', 'a8602c', '6e3a22'], 7); plate(101, 92, ['c8e078', '88b84a', '5a8a38', '385c2c'], 6.6)
    for i in range(5): p.cel(oval(116 + (i % 2) - (i == 4), 95 - i * 2.4, 5.4, 1.9), ['ffffff', 'e9e4ee', 'bcb4cc', '8a80a4'], (0, 1), 1, INK10)
    p.cel(fill([(31, 84, 1), (48, 84, 1), (49, 90), (45, 95), (34, 95), (30, 90)]), ['8a7f90', '5a5064', '3c3448', '2a2234'], (1, 1), 3, INK10); p.cel(oval(39.5, 84.6, 8.4, 2.4), ['ffc05a', 'ee8434', 'b8522c', '7c3024'], (0, 1), 1, INK10); p.put({(36, 84), (42, 85)}, '88b84a')
    p.cel(flat([(52, 95), (52, 90), (68, 90), (68, 95)]), ['ffe070', 'ffd24a', 'e8a22c', 'b0701e'], (1, 1), 2, INK10); p.part(flat([(52, 89), (62, 83), (68, 86), (68, 89)]), 'fff2b0', INK10); p.put({(55, 92), (56, 92), (55, 93), (56, 93), (59, 91), (60, 91)}, 'c8801e')
    p.rows(111, 79, ['.kk...kk.', 'kwwk.kwwk', 'kwwwwwwwk', 'kwwkkkwwk', '.kk...kk.'], {'k': INK10, 'w': 'fffbea'})
    for x in (70, 82): p.part({(x + i, y) for i in range(4) for y in (87, 88)}, PLAIN[1], INK10); p.put({(x + i, 87) for i in (0, 2)}, PLAIN[0])
    # his head: chin down, smiling at something
    D = lambda *pts: [(q[0] + 4, *q[1:]) for q in pts]
    f = p.part(fill(D((119, 86), (120, 79), (126, 74), (133, 75), (140, 73), (147, 66), (157, 60), (170, 56), (196, 54, 1), (196, 104, 1), (172, 101), (152, 100), (132, 99), (123, 96), (119, 92))), DRAKE[1], INK10); brow = {}
    for x, y in f: brow[x] = min(y, brow.get(x, y))
    for x, y in f: d = y - brow[x] + 3 * (m(x, y) - .5) - (x < 128) * 2; d < 4 and p.put({(x, y)}, 'ff9a4c'); d > 13 and p.put({(x, y)}, 'd85a34')
    jaw = p.put({q for q in f if q[1] > 91 + (q[0] < 132) - (q[0] > 156) * (q[0] - 156) * .3}, DRAKE[2]); p.put({q for q in jaw if (q[0], q[1] + 3) not in f}, DRAKE[3])
    p.put(stroke(D((119, 91), (128, 92), (140, 91.4), (150, 91.6), (156, 88), (158, 85))), INK10, f); p.part(fill(D((128, 92, 1), (131.4, 92, 1), (129.6, 97, 1))), 'fff0c8', INK10); p.put(oval(129, 81.4, 1.8, 1.2), INK10)
    fin = p.cel(fill([(168, 74), (174, 65, 1), (175, 72), (184, 69, 1), (181, 77), (190, 80, 1), (181, 85), (184, 92, 1), (174, 89), (169, 83)]), DRAKE[1:] + [DEEP], (1, 1), 3, INK10)
    for a in ((173, 69), (181, 73), (184, 80), (180, 88)): p.put(stroke([(169, 79), a]), DRAKE[3], fin)
    p.put(oval(155, 80, 8, 5), 'f4803e', f); p.put(brush([(149, 77), (155, 75), (161, 77)], 1, 2, 1), 'ff9a4c', f); p.put(stroke([(146, 79), (149, 83), (155, 84.6), (161, 83), (164, 79)]) | stroke([(149, 83), (147, 85)]) | stroke([(155, 84), (155, 87)]) | stroke([(161, 83), (163, 85)]), INK10, f)
    for x, y in D((136, 84), (132, 88), (140, 88), (134, 79), (146, 90), (160, 72), (150, 74)): p.put({(x - 1, y), (x, y + 1), (x + 1, y)}, DRAKE[2], f)
    p.cel(brush(D((162, 61), (171, 50), (182, 46)), 10, 7, 2), ['fffbe6', 'f0d8ac', 'c8a490', '8a6a7c'], (1, 1), 3, INK10); 
    for a in ([(168, 55), (173, 60)], [(173, 50), (178, 54)], [(179, 47), (182, 51)]): p.put(stroke(a), 'b8907c')
    # and who sleeps on whom
    fur = [FUR['O'], FUR['o'], FUR['d'], '8a3a1c']; c = p.cel(fill(D((133, 74), (134, 67), (141, 63), (149, 64), (152, 69), (149, 72), (142, 75))), fur, (1, 1), 2, INK10); p.cel(fill(D((130, 72), (130, 66, 1), (133, 67), (136, 67), (139, 65, 1), (139.6, 72), (135, 75))), fur, (1, 1), 1, INK10); p.put({(136, 71), (137, 71), (140, 71), (141, 71)}, INK10); p.put({(138, 73), (139, 73)}, FUR['w'])
    for a in (146, 149, 152): p.put(stroke([(a, 64), (a + 1, 68)]), FUR['d'], c)
    # the chair nobody has taken: yours
    for y in (95, 103, 111): p.cel(fill([(68, y), (78, y - 1.6), (88, y), (88, y + 4), (78, y + 2.6), (68, y + 4)]), WOOD, (0, 1), 1, INK10)
    for x in (65, 87): p.cel({(x + i, y) for i in range(4) for y in range(91, 134)}, WOOD, (1, 0), 1, INK10); p.cel(oval(x + 1.5, 89.4, 2.4, 2.2), WOOD, (1, 1), 1, INK10)
    p.cel(flat([(64, 118), (92, 118), (92, 122), (64, 122)]), WOOD, (0, 1), 1, INK10)
    for c in ([(66, 95), (68, 103), (67, 110)], [(65, 95), (62, 105), (58, 115)]): sc = p.part(brush(c, 4, 4.4, 5), 'e03a2c', INK10); p.put({q for q in sc if (q[0] - 1, q[1]) not in sc}, 'ff7a58'); p.put({q for q in sc if (q[0], q[1] + 2) not in sc}, 'ffd2b0')
    p.part(brush([(63, 93), (67, 95), (71, 93)], 4, 4.6, 4), 'e03a2c', INK10); p.put(stroke([(63, 93), (66, 94)]), 'ff7a58')
    p.part(stroke([(90, 92), (98, 100), (101, 108)]) | stroke([(89, 93), (92, 100), (93, 108)]), 'b07840', INK10); p.part(flat([(94, 104), (101, 103), (102, 108), (94, 108)]), 'f8eccb', INK10); p.cel(fill([(90, 107, 1), (104, 107, 1), (105, 118), (102, 121), (92, 121), (89, 118)]), ['e0a060', 'b87a40', '8a5230', '5c3426'], (1, 1), 3, INK10); p.put(stroke([(90, 111), (97, 115), (104, 111)]), '5c3426'); p.put({(97, 115), (96, 115), (97, 116), (96, 116)}, 'ffd86a')
    p.most = 64; p.px = {q: v for q, v in p.px.items() if q in w or q[0] < 172 or q[1] < 34}; p.thin = {q for q in p.rim if p.px[q] == paint[q]}
    return p

if __name__ == '__main__':
    plates = {'0': zero, '1': one, '7': seven, '9': nine, '10': ten}
    for n in sys.argv[1:] or plates: plates[n]().image().save(f'{HERE}/../../assets/ui/book/plates/{n}.png')
