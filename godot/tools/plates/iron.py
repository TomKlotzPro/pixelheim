"""Three plates of the courier's book, 184x136 art pixels: 3 Blackiron, 4 Greyhold, 8 Coming Home.
`python3 godot/tools/plates/iron.py [3 4 8]` paints them into godot/assets/ui/book/plates/. Needs Pillow and the portraits' kit."""
import math, os, random, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, os.path.join(HERE, '..', 'portraits'))
from PIL import Image
import kit
from kit import brush, fill, near, oval, stroke
W, H = 184, 136; kit.N = W  # the kit draws on a square: this one, its foot cut at H
INK, FAINT = '24140f', '5a4238'  # the book's ink wet, and watered for the middle distance

# ---------------------------------------------------------------- masks and noise
ALL = {(x, y) for x in range(W) for y in range(H)}
def shift(m, dx, dy): return {(x + dx, y + dy) for x, y in m}
def grow(m, k=1):
    for _ in range(k): m = m | near(m)
    return m
def shrink(m, k=1):
    for _ in range(k): m = {(x, y) for x, y in m if (x + 1, y) in m and (x - 1, y) in m and (x, y + 1) in m and (x, y - 1) in m}
    return m
def box(x0, y0, x1, y1): return {(x, y) for x in range(x0, x1) for y in range(y0, y1)}
def poly(*pts): return fill([(*q, 1) for q in pts])
def line(*pts):
    """A pen line through the points, as long as you like."""
    m = set()
    for (a, b), (c, d) in zip(pts, pts[1:]): k = max(1, round(math.hypot(c - a, d - b) / 12)); m |= stroke([(a + (c - a) * i / k, b + (d - b) * i / k) for i in range(k + 1)])
    return m
def rnd(*k): return random.Random(hash(k)).random()  # hash of ints: the same every run

def noise(scale, seed):
    """Smooth, 0 to 1."""
    seen = {}
    def g(a, b):
        if (a, b) not in seen: seen[a, b] = rnd(a, b, seed)
        return seen[a, b]
    def at(x, y):
        x, y = x / scale, y / scale; i, j = math.floor(x), math.floor(y); u, v = x - i, y - j; u, v = u * u * (3 - 2 * u), v * v * (3 - 2 * v)
        return (g(i, j) * (1 - u) + g(i + 1, j) * u) * (1 - v) + (g(i, j + 1) * (1 - u) + g(i + 1, j + 1) * u) * v
    return at

def torn(seed, deep=17):
    """Where the paint stops, short of the paper's edge: the brush went across, so the sides are in fingers and top and foot in swells."""
    a, b, c = noise(23, seed), noise(5, seed + 1), noise(3, seed + 2)
    m = {(x, y) for x, y in ALL if min(x - 1, W - 2 - x) > deep * (a(x, y) * .55 + c(x * .12, y) * .55 - .1) and min(y - 1, H - 2 - y) > deep * .8 * (a(x, y) * .7 + b(x, y) * .3 - .12)}
    return {q for q in m if len(near({q}) & m) > 1}

# ---------------------------------------------------------------- paint
class Plate(kit.Pic):
    def tone(s, m, tones, f):
        """Each pixel of `m` its tone: f(x, y) counts down the ramp."""
        for q in m: s.put({q}, tones[max(0, min(len(tones) - 1, math.floor(f(*q))))])
    def cel(s, m, tones, turn=2, light=(-1, -1)):
        """A round thing in four tones, lit from `light`."""
        a, b = light; s.put(m, tones[1]); s.put(m - shift(m, a * turn, b * turn), tones[2]); s.put(m - shift(m, a, b), tones[3]); s.put(m - shift(m, -a, -b), tones[0])
        return m
    def ink(s, m, tones, line=INK, turn=2, light=(-1, -1)):
        """The same, inked round."""
        s.put(near(m), line); return s.cel(m, tones, turn, light)
    def tidy(s, m):
        """The kit's, but a tie falls the same way every run (a set of strings has no order)."""
        for p in sorted(m):
            q = [s.px[r] for r in near({p}) & m]
            if q and s.px[p] not in q: s.px[p] = max(sorted(set(q)), key=q.count)
    def swell(s, m, tones, line=INK, light=(-.52, -.62, .58), cuts=(.93, .6, .12, -.36)):
        """A full form in five tones by where it lies in its own box, with a little light come back on its dark side."""
        xs, ys = [q[0] for q in m], [q[1] for q in m]; c = ((min(xs) + max(xs) + 1) / 2, (min(ys) + max(ys) + 1) / 2)
        s.put(near(m), line); s.ball(m, c, (max(xs) + 1 - c[0], max(ys) + 1 - c[1]), tones, cuts, light); s.tidy(m); k = -1 if light[0] < 0 else 1
        s.put({q for q in m - shift(m, k, -1) if s.px[q] == tones[4]}, tones[3]); return m
    def rock(s, m, tones, size, seed, f):
        """Broken stone: facets that each catch the light their own way, cracked here and there; f(x, y) is the tone it starts from."""
        wx, wy = noise(size * 1.3, seed + 5), noise(size * 1.3, seed + 6)
        for x, y in m:
            u, v = x + (wx(x, y) - .5) * size * 1.5 + y * .25, y * 1.3 + (wy(x, y) - .5) * size * 1.5; i, j = math.floor(u / size), math.floor(v / size); seen = []
            for a in (i - 1, i, i + 1):
                for b in (j - 1, j, j + 1): c, d = (a + rnd(a, b, seed)) * size, (b + rnd(b, a, seed + 1)) * size; seen.append((math.hypot(u - c, v - d), a, b, (u - c) + (v - d)))
            seen.sort(); (d, a, b, lean), (e, c, k, _) = seen[:2]; t = f(x, y) + (rnd(a, b, seed + 2) - .5) * 1.7 + max(-1, min(1, lean / size)) * .9
            if e - d < 1.1 and rnd(min(a, c), min(b, k), max(a, c), max(b, k)) > .35: t += 1.5 if (b, a) < (k, c) else -.8
            s.put({(x, y)}, tones[max(0, min(len(tones) - 1, math.floor(t)))])
    def veil(s, m, colour, k):
        """Thin paint over what is there already: smoke, steam, a lamp's glow."""
        for q in m & s.px.keys(): c = s.px[q]; s.px[q] = ''.join('%02x' % round(int(c[i:i + 2], 16) * (1 - k) + int(colour[i:i + 2], 16) * k) for i in (0, 2, 4)) + c[6:]
    def fringe(s, t, but=()):
        """The wet edge of a wash: the paper comes through it, `but` for what is drawn there in ink."""
        a = t - shrink(t) - set(but); b = shrink(t) - shrink(t, 2) - set(but)
        for m, k in ((a, '70'), (b, 'b4')):
            for q in m:
                if len(s.px.get(q, '')) == 6: s.px[q] += k
    def stamp(s, x, y, text, pal):
        """Typed pixels, a letter each."""
        s.rows(x, y, text.strip('\n').split('\n'), pal)
    def image(s):
        im = Image.new('RGBA', (W, H))
        for (x, y), c in s.px.items():
            if 0 <= x < W and 0 <= y < H: im.putpixel((x, y), kit.rgba(c) if len(c) == 6 else tuple(int(c[i:i + 2], 16) for i in (0, 2, 4, 6)))
        return im

# ---------------------------------------------------------------- the people, a letter a pixel
CLOAK = {'K': INK, 'a': 'a9805f', 'b': '7f5c47', 'c': '5f4238', 'd': '452e2b', 'R': 'e8553a', 'r': 'c0362b', 'q': '84202a', 'S': 'd99a58', 's': 'a86c38', 't': '6e4322', 'W': 'fff6dc', 'w': 'dcc69a', 'P': '75647a', 'p': '4d3f55', 'B': '6b4530', 'o': '43291f'}
COURIER = """
...............KKK........
..............KaabK.......
.............KaabbcK......
............KaabbbccK.....
............KabbbbccK.....
............KabbbbcdK.....
...KKKK.....KabbbbcdK.....
.KKRRRRKK..KKbbbbccdK.....
KRRRrrRRRKKRRRRrrqcKK.....
KrqqKKrRRRRRRrrrrqqcK.....
.KKK.KKrrrrRRRrrqqqcdK....
.KKRRRRRqqqqKKqqqKKccdK...
KRRRrrqqKKKKKabbbbbbccdK..
KrqqKKKK..KaabbbbbbbccdK..
.KKK......KabbbbsbbbccdK..
..........KabbbbbsbbbcdK..
..........KabbbbbbsKKKKKK.
..........KabbbbbbKWWWwwwK
..........KabbbbbbKSSSSstK
..........KabbbbbcKSSssstK
..........KbbbbbbcKSsssttK
..........KbbbbbccKssttttK
..........KcbbbbccdKKKKKK.
...........KccbbccddK.....
............KKddddKKK.....
.............KPpKPpK......
.............KPpKPpK......
............KBoKKBoK......
............KKKK.KKKK....."""
BRAM = """
......KKKKKKK.............
.....KHHhhhhhK............
....KHHhhhhhhhK...........
....KHhhhhhhhhK...........
....KhhhhhhhhhxK..........
....KhhhhhjxjjxK..........
....KhhhhjxxeixK..........
....KjhhjyxxeixxK.........
....KjjjyxxxxxxxK.........
.....KKbbyxxzzzK..........
....KBBKbbbbbbKK..........
...KABBBKKKKBBBK..........
..KABBBBBBBBBBBBK.........
..KABBBBBBBCBBBBBKK.......
..KBBBBBBBCCBBBBBBxK......
..KBBCBBBBCKCBBBBxxK......
..KBBCBBBBCKKCCCCKK.......
..KBBCBBBCCK..............
..KCBCBBBCCK..............
..KKCCCCCCDK..............
...KTTTUKTTUK.............
...KTTTUKTTUK.............
...KTTUKKTTUK.............
..KTTTUK.KTTUK............
..KTTUK...KTTUK...........
..KKKKK...KKKKK...........
.KOooooK..KOoooK..........
.KKKKKKK..KKKKKK.........."""
CANARY = """
.....K...K...
....KYK.KYK..
....KYYKYyK..
.KKKKYYYYyK..
KWYYYYYYyyKKK
oYKYYYYYyyyyK
KYYYYYYyyKKK.
.KKYYyyKK....
...KKKK......"""
CAGE = """
....KKK....
....K.K....
...KyyyK...
..KyK.KyK..
.KyK.K.KyK.
.KyK.K.KyKKKK
.KyK.K.KyKy.K
.KyK.K.KyKy.K
.KyK.K.KyKyKK
.KyyyyyyyKKK.
.KzzzzzzzK...
.KKKKKKKKK..."""
LANTERN = """
...KKK...
..K...K..
..KKKKK..
.KmmnnnK.
KKKKKKKKK
KYWWYYyzK
KYWWWYyzK
KYWfWYyzK
KYYfYYyzK
KYYYYyyzK
KKKKKKKKK
.KmmnnnK.
..KKKKK.."""

# ---------------------------------------------------------------- 3: the mine that would like a word
def blackiron():
    p = Plate(); n, f, t = noise(13, 31), noise(4, 32), torn(33); flat = lambda x, y: n(x * .45, y * 1.7)
    COAL = ['a89590', '7f6f75', '5a4f5d', '403748', '2b2431', '1b151f']; GLOW = ['fff0ae', 'f6c86a', 'd2934a', '96603c', '5f3a34', '3a2228']
    SKY = ['e9b684', 'dd9c6c', 'cb8058', 'b2684e', '985348']; EARTH = ['f3cf8c', 'dcae70', 'bd8950', '94633f', '6b4436', '4a2e2c']; RUST = ['ec9f72', 'c4633f', '9a452f', '6b2c28', '451c20']
    PLANK = ['fff0c4', 'ebcb8d', 'c29660', '8f6544', '5a3c30']; DIM = ['d8c2a0', 'b39775', '86684f', '5f4639', '3c2a28']; WOOD = ['a87850', '7a5038', '523428', '33201f']; IRON = ['c9c4c4', '8a8088', '5c525e', '3a3240']
    lamp = (51, 50); far = lambda x, y, k=1: math.hypot(x - lamp[0], (y - lamp[1]) * k)
    # the evening, thin; the miners' camp a long way off
    p.tone({q for q in t if q[1] < 100}, SKY, lambda x, y: (y - 6) / 19 + flat(x, y) * 1.6 - .7)
    p.put(fill([(0, 82), (8, 66), (18, 58), (28, 64), (40, 54), (60, 66), (60, 100), (0, 100)]) & t, '8f5049'); p.put(fill([(0, 94), (10, 84), (24, 86), (40, 78), (60, 100), (0, 104)]) & t, '74403f'); p.fringe(t)
    # the hill, its crags, what still grows on it, the winding wheel over the back
    earth = fill([(0, 110), (30, 103), (66, 99), (112, 98), (150, 101), (184, 107), (184, 140, 1), (0, 140, 1)]); yard = earth & t
    hill = fill([(6, 114, 1), (12, 102), (17, 90, 1), (24, 82), (29, 68, 1), (36, 60), (40, 44, 1), (49, 36), (55, 24, 1), (67, 20), (76, 13, 1), (92, 14), (103, 9, 1), (117, 13), (130, 12, 1), (140, 19), (152, 23, 1), (158, 37), (167, 46, 1), (170, 62), (177, 74, 1), (178, 92), (181, 112, 1)]) - earth
    for x, y, h, k in ((60, 22, 15, -1), (67, 18, 12, -1), (33, 63, 14, -1)):
        p.put(stroke([(x, y + 3), (x + k, y - h)]), '4a3436')
        for i in range(3, h, 3): p.put(stroke([(x + k * i / h, y - i + 1), (x - (h - i) * .45 - 1, y - i + 4)]) | stroke([(x + k * i / h, y - i + 1), (x + (h - i) * .45 + 1, y - i + 4)]), '4a3436')
    for q in (((149, 40), (159, 10)), ((174, 62), (163, 10)), ((153, 30), (168, 30)), ((155, 22), (166, 22)), ((153, 30), (166, 22)), ((168, 30), (155, 22))): m = line(*q); p.put(m | shift(m, 1, 0), '6b423f')
    p.put(oval(161.5, 9, 7, 7) - oval(161.5, 9, 5.4, 5.4) | stroke([(155, 9), (167, 9)]) | stroke([(161, 3), (161, 15)]) | stroke([(157, 5), (166, 14)]) | stroke([(166, 5), (157, 14)]), '6b423f'); p.put(oval(161.5, 9, 1.6, 1.6), '4a3436')
    p.put(near(hill), INK); p.rock(hill, COAL, 12, 5, lambda x, y: 1.5 + (x - 40) / 65 + (y - 10) / 80 + n(x, y) * .9)
    halo = {(x, y) for x, y in hill if far(x, y) < 33 + f(x, y) * 7}; p.rock(halo, GLOW, 12, 5, lambda x, y: far(x, y) / 8.4 - .4)
    for r, k in ((30, .16), (23, .18), (16, .2)): p.veil({(x, y) for x, y in t - hill - near(hill) if y < 100 and far(x, y) < r + f(x, y) * 4}, 'ffe08a', k)
    p.put({q for q in near(hill) if far(*q) < 27}, '8a5630')
    # the throat, propped
    mouth = fill([(66, 86), (62, 66), (70, 46), (88, 35), (110, 31), (132, 34), (150, 45), (158, 65), (155, 86), (138, 95), (112, 97), (84, 95)])
    p.put(near(mouth), INK); p.put(mouth, '342530'); p.put(shrink(mouth, 4), '241820'); p.put(shrink(mouth, 9), '150e15')
    for a, b, c, d in ((85, 46, 91, 93), (131, 46, 137, 93), (80, 41, 142, 47)): p.ink(box(a, b, c, d), WOOD, '0e080c', 2)
    for a, b, c, d in ((95, 54, 98, 84), (124, 54, 127, 84), (93, 51, 129, 54)): p.put(box(a, b, c, d), '34211f'); p.put(box(a, b, a + 1, d) if c - a < 9 else box(a, b, c, b + 1), '4f3329')
    # who is home
    for x in (102, 116): p.put(oval(x + 1.5, 64, 6.4, 5), '2c0c14'); p.put(oval(x + 1.5, 64, 4, 3), '74161a'); p.put(oval(x + 1.5, 64, 2.7, 1.9), 'f5452c'); p.put({(x + 1, 63), (x + 1, 64)}, 'ffd08a')
    # boards somebody nailed across it, and what is left of them
    rim = grow(mouth, 6) - mouth
    for up, row in ((1, ((68, 9, 19), (79, 8, 14), (89, 9, 20), (100, 8, 12), (110, 9, 16), (121, 8, 11), (131, 9, 19), (142, 8, 14), (151, 8, 18))), (-1, ((69, 9, 15), (81, 8, 11), (136, 9, 13), (147, 8, 16)))):
        for x, w, d in row:
            y = (min if up > 0 else max)(q[1] for q in mouth if q[0] == min(155, x + 3)) - 6 * up; e = lambda v: y + v * up; T = PLANK if x < 96 else DIM
            m = p.ink(poly((x, e(3)), (x + w, e(3)), (x + w, e(d - 3 - x % 3)), (x + w * .62, e(d + 5)), (x + w * .42, e(d)), (x, e(d + 1 - x % 4))), T, INK, 3)
            p.put(stroke([(x + 3, e(4)), (x + 3 + x % 2, e(d - 2))]) & shrink(m), T[2]); p.put({(x + w // 2, round(e(8)))}, INK)
    p.put(near(rim), INK, mouth | hill); p.rock(rim & hill, COAL, 8, 9, lambda x, y: .5 + (x - 60) / 48 + (y - 30) / 60); p.rock(rim & halo, GLOW, 8, 9, lambda x, y: far(x, y) / 9.5 - .7)
    # the yard, by the lamp's light
    p.tone(yard, EARTH, lambda x, y: far(x - 12, y - 6, 1.1) / 21 - 2.2 + flat(x, y) * 1.7)
    p.put(oval(60, 120, 13, 2.4) & yard, EARTH[4]); p.put(oval(82, 122, 13, 2.2) & yard, EARTH[4]); p.fringe(yard & box(0, 97, W, H), grow(hill))
    # rails for a tongue
    tongue = fill([(101, 80, 1), (123, 80, 1), (128, 94), (137, 108), (139, 121), (128, 131), (111, 133), (95, 128), (89, 115), (96, 98)])
    p.ink(tongue, RUST, INK, 4)
    for i in range(7):
        y = 84 + i * 3.2 + i * i * .62; w = 12 + i * 3.1; c = 112 + (y - 84) * .06; p.ink(poly((c - w / 1.7, y), (c + w / 1.7, y), (c + w / 1.6, y + 1.6 + i * .35), (c - w / 1.6, y + 1.6 + i * .35)), ['c08455', '935e3e', '66402e', '452822'], '451c20', 1)
    for k in (-1, 1):
        r = brush([(112 + k * 6, 80), (112 + k * 8, 95), (113 + k * 14, 112), (113 + k * 17, 127)], 1.4, 2, 3); p.put(near(r), '451c20', tongue); p.put(r, 'b9a79c'); p.put(r - shift(r, 1, 0), 'fbecca'); p.put(r - shift(r, -1, 0), '6f6068')
    # a cart nobody came back for
    p.put(oval(162, 121, 17, 4) & yard, '4a2e2c')
    for x, y, r in ((154, 98, 5), (161, 95, 6), (169, 98, 5)): p.ink(oval(x, y, r, r * .8), COAL[1:5], INK, 2)
    p.ink(poly((145, 100), (178, 100), (173, 117), (150, 117)), ['a8705a', '6e4a4a', '4d343c', '35242e'], INK, 3); p.put(box(145, 100, 178, 102), '8d6a62'); p.put({(x, 108) for x in range(150, 175, 5)}, 'c08a6c')
    p.stamp(157, 84, CAGE, {'K': INK, 'y': 'f0b94c', 'z': 'a8702c'})
    for x in (154, 169): p.ink(oval(x, 119, 4, 4), IRON, INK, 1); p.put(oval(x, 119, 1.3, 1.3), INK)
    for x, y in ((139, 126), (145, 128), (30, 124), (36, 127), (24, 117), (82, 127)): p.ink(oval(x, y, 2.6, 2), COAL[1:5], INK, 1)
    # the lamp, the two of them, and the one who knows better
    p.put(stroke([(62, 37), (56, 35), (51, 37), (51, 40)]) | stroke([(62, 38), (57, 36)]), INK)
    p.stamp(47, 39, LANTERN, {'K': INK, 'm': 'a89aa0', 'n': '5a4e54', 'W': 'fffbe0', 'Y': 'ffe784', 'y': 'f7b944', 'z': 'd48632', 'f': 'f0702c'})
    p.stamp(36, 92, COURIER, CLOAK)
    SKIN = kit.SKIN['brown']; p.stamp(66, 94, BRAM, {'K': INK, 'H': '8a8494', 'h': '463e4b', 'j': '26182a', 'x': SKIN[1], 'y': SKIN[2], 'z': SKIN[3], 'e': 'f2e4c8', 'i': INK, 'b': '4a2a26', 'A': '86b4f0', 'B': '4a78c8', 'C': '32549a', 'D': '223a70', 'T': '9a7650', 'U': '664a34', 'O': '7a5038', 'o': '4a2f26'})
    c = p.ink(oval(89, 109, 7, 9), ['fff0a0', 'f9cf52', 'dd9a30', 'a4662a'], INK, 3)
    for x, y, r in ((87, 105, 1.7), (91, 110, 2), (86, 112, 1.4), (90, 115, 1.2)): p.put(oval(x, y, r, r), 'b87428', c); p.put(oval(x + .8, y + .8, r, r) & oval(x, y, r, r), 'dd9a30', c)
    p.stamp(71, 63, CANARY, {'K': INK, 'W': 'fffbe0', 'Y': 'ffe04e', 'y': 'e8a52c', 'o': 'f07a2c'}); p.put({(86, 66), (87, 66), (89, 65), (92, 63), (86, 70), (88, 71)}, 'ffe04e')
    return p

# ---------------------------------------------------------------- 4: fifty years on the same spot
BEARER = """
.............KKK.........................
............KaabK........................
...........KaabbcK.......................
..........KaabbbccK......................
..........KabbbbccK......................
..........KabbbbcdK......................
..KKKK....KabbbbcdK............KKKKKKKKKKKK
KKRRRRKK..KbbbbccKK............KWWWWWWWWWwK
RRRrrRRRKKKRRRrrqK.............KwWWWWWWWwWK
rqqKKrRRRRRRRrrrqcK......KKKKK.KWwWWWWWwWwK
KKK.KKrrrrRRRrrqqccKKKKKKaabbbKKWWwWWWwWWwK
KKRRRRqqqqqKqqqqKccbbaaaaabbbccKWWWrRrWWWwK
RRrrqqKKKKKKbbbbccbbbbbbbbccccKKWWWrrqWWWwK
qqKKKK....KabbbbbccccccccKKKKK.KWWWWqWWWwwK
KK.......KaabbbbbbccdKKKK......KwwwwwwwwwwK
.........KabbbbsbbbcdK.........KKKKKKKKKKKK
.........KabbbbbsbbcdK...................
.........KabbbbbbsKKKKKK.................
.........KabbbbbbKWWWwwwK................
.........KabbbbbbKSSSSstK................
.........KabbbbbcKSSssstK................
.........KbbbbbbcKSsssttK................
.........KbbbbbccKssttttK................
.........KcbbbbccdKKKKKK.................
..........KccbbccddK.....................
...........KKddddKKK.....................
............KPpKPpK......................
............KPpKPpK......................
...........KBoKKBoK......................
...........KKKK.KKKK....................."""
ROBIN = """
.....bbbbb.....
....bbbbbbb....
...rrkbbbbbb...
.yyrrrrbbbbb...
...rrrrrbbbbb..
..rrrrrrbbBBBb.
..rrrrrrwbbBBBb
...rrrrwwbbbBBB
.h.wrrwwwbb..B.
hHhhHhhHhhhHhh.
.hhHhhHhhhHhhhh
h.hhhHhhHhhh.h."""
TOWER = """
###..###..###
###..###..###
#############
#############
.###########.
..#########..
..####.####..
..###...###..
..###...###..
..###...###..
.####...####.
#############"""

def leaves(p, spots, tones, line=INK):
    """Small leaves one over the other, each with its lit side; the heap inked round."""
    cut = [[(0, 0), (1, 0), (2, 0), (0, 1), (1, 1), (2, 1), (1, 2)], [(1, 0), (0, 1), (1, 1), (2, 1), (1, 2), (2, 2)], [(0, 0), (1, 0), (1, 1), (2, 1), (3, 1), (2, 2)]]
    got = {}
    for i, (x, y) in enumerate(spots):
        k = cut[int(rnd(i, x, 9) * 3)]; T = tones[int(rnd(i, x, y) * len(tones))]
        for j, (a, b) in enumerate(k): got[x + a, y + b] = T[0 if j < 2 else 1]
        for q in ((x + 3, y + 2), (x + 2, y + 3)): got[q] = T[2]
    if line: p.put(near(set(got)), line)
    for q, c in got.items(): p.put({q}, c)

def greyhold():
    p = Plate(); n, f, t = noise(14, 41), noise(4, 42), torn(44); flat = lambda x, y: n(x * .45, y * 1.7)
    SKY = ['fff3c9', 'fbdfae', 'f2c5ab', 'dfbcbc', 'c4c3ce', 'abbacb']; FAR = ['b3b6c6', '98a2b8']
    STONE = ['c3ccd4', '9fadbd', '7d8da3', '5f6f89', '46536f', '323a56']; WARM = ['ffe3c6', 'e9c3b4', 'bfa9b2', '8f90a6', '66708c', '46536f']; DARK = ['3a4263', '2b3050', '1f213b', '15152a']
    STEEL = ['fff6e6', 'd5dce2', 'a3b1c2', '71819b', '46536f']; RED = ['d48f7d', 'b25c52', '8a3f42', '622a37']; WOOD = ['b98f70', '8f654c', '654434', '452e2c']
    sun = (25, 68)
    # first light
    p.tone({q for q in t if q[1] < 112}, SKY, lambda x, y: math.hypot((x - sun[0]) * .62, (y - sun[1]) * (1 if y < sun[1] else 1.6)) / 13 + flat(x, y) * .9 - .4); p.put(oval(*sun, 7.5, 7.5) & t, 'fffbe6')
    p.put((fill([(0, 78), (12, 72), (24, 76), (40, 66), (52, 70), (74, 62), (90, 100), (0, 104)]) | box(44, 56, 49, 72) | box(43, 54, 45, 57) | box(47, 54, 50, 57)) & t, FAR[0])
    p.put(fill([(0, 92), (18, 82), (34, 86), (56, 78), (80, 84), (90, 106), (0, 106)]) & t, FAR[1])
    # the keep, what stands of it
    arch = fill([(86, 116, 1), (85, 60), (94, 40), (108, 31), (123, 28), (138, 31), (152, 40), (160, 60), (160, 116, 1)])
    keep = poly((60, 112), (61, 62), (64, 61), (64, 50), (70, 50), (70, 41), (75, 40), (76, 29), (83, 28), (84, 20), (92, 21), (92, 8), (101, 8), (101, 14), (108, 14), (108, 7), (117, 7), (117, 14), (125, 14), (125, 9), (129, 8), (131, 12), (134, 14), (141, 14), (141, 7), (150, 7), (150, 13), (157, 13), (157, 5), (166, 6), (166, 12), (173, 12), (173, 4), (184, 4), (184, 112)); keep = {q for q in keep if q[0] < 158 or q in t}
    row = lambda y: y // 7; col = lambda x, y: (x + row(y) % 2 * 6) // 12
    p.put({q for q in near(keep) if q[0] < 172 or q[1] < 10}, INK); lit = lambda x, y: x < 70 + f(x, y) * 9 + (56 - y) * .3
    for x, y in keep:
        joint = y % 7 == 6 or (x + row(y) % 2 * 6) % 12 == 11; T = WARM if lit(x, y) else STONE
        v = .9 + (x - 60) / 48 + (rnd(col(x, y), row(y), 4) - .5) * 1.5 + n(x, y) * .7 + (y - 60) / 90 + 2.4 * max(0, 1 - math.hypot((x - 88) / 22, (y - 50) / 30)); v += 1.5 if joint else -.6 if (y % 7 == 0 or (x + row(y) % 2 * 6) % 12 == 0) and rnd(col(x, y), row(y), 7) > .35 else 0
        if rnd(col(x, y), row(y), 12) > .965 and not joint: v = 5
        p.put({(x, y)}, T[max(0, min(5, math.floor(v)))])
    ring = {(x, y) for x, y in grow(arch, 7) - arch if y < 112}; p.put(near(ring), INK, keep)
    for x, y in ring:
        g = math.atan2(y - 62, x - 123) if y < 62 else (y - 62) / 38 * (1 if x > 123 else -1); k = math.floor(g / .235); e = g / .235 - k; T = WARM if x < 88 else STONE
        p.put({(x, y)}, T[max(0, min(5, math.floor(.5 + (x - 80) / 55 + (rnd(k, 5) - .5) * 1.3 + (1.7 if e < .11 else 0))))])
    p.put(near(arch), INK); p.tone(arch, DARK, lambda x, y: 1.1 + (x - 90) / 60 + (y - 60) / 60 + n(x, y) * .8 - (.9 if x < 96 else 0))
    for x in range(92, 160, 9): p.put(box(x, 20, x + 3, 42 + x % 4) & arch, '544a68'); p.put(box(x, 20, x + 1, 42 + x % 4) & arch, '84728a'); p.put({(x + 1, 42 + x % 4), (x + 1, 43 + x % 4), (x + 1, 44 + x % 4)}, '8a5a5c')
    p.put(box(84, 36, 164, 38) & arch, '544a68'); p.put(box(84, 36, 164, 37) & arch, '84728a')
    # the road to it
    road = fill([(0, 108), (40, 103), (84, 107), (130, 109), (184, 108), (184, 140, 1), (0, 140, 1)]) & t
    p.tone(road, ['ffe6c4', 'ecccb8', 'c9b6b8', 'a3a3b4', '7e879f', '5f6b86'], lambda x, y: x / 42 + (y - 104) / 26 + flat(x, y) * 1.5 - .5)
    for i in range(26):
        x, y = 8 + int(rnd(i, 3, 5) * 168), 108 + int(rnd(i, 4, 5) * 24); p.put(line((x, y), (x + 4 + i % 5, y)) & road, '7e879f' if x > 60 else 'c9b6b8')
    for a, b in (((66, 119), (122, 123)), ((130, 119), (180, 122))): p.put(fill([(a[0], a[1] - 1), (b[0], b[1] - 4), (b[0] + 5, b[1]), (b[0], b[1] + 3), (a[0], a[1] + 3)]) & road, '5f6b86')
    p.fringe(t, grow(keep) & box(0, 0, 168, 100))
    # its spear, its pennant with no wind to hold it
    p.ink(fill([(169, 17, 1), (176, 19), (181, 25), (180, 34), (182, 44, 1), (177, 41, 1), (175, 47, 1), (172, 40, 1), (169, 42, 1)]), RED, INK, 3); p.put(line((173, 21), (175, 30), (174, 38)) | line((178, 26), (177, 37)), RED[2])
    p.ink(box(166, 14, 169, 124), WOOD, INK, 1); p.swell(fill([(167.5, 1, 1), (172, 10), (169.5, 17, 1), (165.5, 17, 1), (163, 10)]), STEEL); p.put(line((167, 4), (167, 15)), STEEL[3])
    # legs, the far arm, the coat of Greyhold
    for k in (-1, 1):
        c = 125 + k * 9; p.swell(fill([(c - 7, 90), (c + 7, 90), (c + 6, 104), (c + 5, 120), (c - 5, 120), (c - 6, 104)]), STEEL); p.swell(oval(c, 106, 7.5, 5), STEEL); p.put(line((c - 6, 107), (c + 6, 107)), STEEL[3])
        p.swell(fill([(c - 8 + k, 124, 1), (c - 7 + k, 119), (c + k, 117), (c + 7 + k, 119), (c + 9 + k, 124, 1)]), STEEL[1:] + ['323a56'])
    p.swell(brush([(147, 68), (155, 78), (160, 87)], 11, 10, 8), STEEL); p.swell(brush([(161, 88), (165, 81), (167, 75)], 8, 8, 7), STEEL); p.swell(oval(160, 88, 6, 5.5), STEEL)
    p.swell(fill([(162, 66), (171, 65), (174, 70), (173, 77), (163, 78), (161, 72)]), STEEL)
    for y in (69, 72, 75): p.put(line((166, y), (172, y)), STEEL[4])
    coat = p.ink(fill([(107, 62, 1), (143, 62, 1), (145, 74), (142, 84), (148, 99, 1), (143, 96, 1), (139, 103, 1), (133, 97, 1), (128, 104, 1), (122, 97, 1), (117, 102, 1), (111, 96, 1), (102, 100, 1), (108, 84), (105, 74)]), RED, INK, 4)
    for q in (((112, 88), (108, 97)), ((121, 88), (120, 97)), ((131, 88), (133, 98)), ((139, 87), (143, 96)), ((110, 66), (112, 80)), ((140, 68), (138, 80))): p.put(line(*q) & coat, RED[2])
    p.stamp(119, 70, TOWER, {'#': 'f3e2d4'}); p.put({q for q in box(128, 70, 132, 82) if p.px.get(q) == 'f3e2d4'}, 'd2b5ae')
    p.ink(fill([(106, 82), (125, 86), (144, 82), (144, 87), (125, 91), (106, 87)]), WOOD, INK, 1); p.ink(box(122, 84, 129, 92), ['fbe3a4', 'd9a85a', '9a6a38', '6a4428'], INK, 1); p.put(box(124, 86, 127, 90), WOOD[3])
    # the hand it has just raised
    p.swell(brush([(107, 70), (100, 80), (93, 88)], 11, 10, 9), STEEL)
    p.swell(fill([(80, 72), (95, 72), (99, 86), (93, 93), (84, 88)]), STEEL); p.swell(oval(93, 90, 6.5, 6), STEEL)
    for a, b, w in (((93, 52), (96, 40), 4.2), ((89, 51), (90, 34), 4.6), ((84, 51), (84, 33), 4.6), ((80, 53), (78, 37), 4.4)):
        m = p.swell(brush([a, ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2), b], w, w, w - .6), STEEL)
        for u in (.38, .72): y = round(a[1] + (b[1] - a[1]) * u); p.put({q for q in m if q[1] == y}, STEEL[3])
    p.swell(fill([(78, 52), (87, 49), (96, 51), (97, 60), (93, 66), (83, 66), (78, 60)]), STEEL); p.swell(brush([(81, 62), (75, 58), (72, 51)], 5, 4.6, 3.6), STEEL)
    p.put(line((82, 56), (88, 54), (93, 55)) | line((83, 60), (85, 63)), STEEL[3]); p.swell(fill([(79, 65), (96, 65), (99, 74, 1), (89, 77), (77, 74, 1)]), STEEL); p.put(line((79, 72), (89, 74), (97, 72)), STEEL[3])
    # shoulders, neck, helm, and nobody in it
    for x in (106, 146): p.swell(oval(x, 66, 10, 8.5), STEEL); p.put(line((x - 8, 69), (x, 71), (x + 8, 69)), STEEL[3])
    p.swell(fill([(114, 56), (137, 56), (141, 63), (125, 67), (109, 63)]), STEEL)
    p.ink(brush([(131, 28), (141, 21), (150, 29), (150, 42), (146, 52)], 4, 9, 2), RED, INK, 3); p.put(line((135, 26), (143, 26), (147, 35), (147, 45)), RED[2]); p.put({(148, 24), (152, 33), (149, 48)}, INK)
    p.swell(fill([(114, 58), (112, 46), (115, 34), (127, 25, 1), (136, 32), (140, 42), (139, 54), (134, 61), (118, 61)]), STEEL)
    face = fill([(111, 44, 1), (130, 41, 1), (134, 46), (133, 53), (127, 58), (118, 58), (113, 54)]); p.put(near(face), STEEL[3]); p.put(near(near(face) | face) & box(112, 50, 136, 62), STEEL[0]); p.put(face, '15101f')
    p.stamp(114, 45, ROBIN, {'b': 'a87a56', 'B': '74503c', 'k': '15101f', 'y': 'f0b84a', 'r': 'ec6a3e', 'w': 'f0e2cc', 'h': 'b08a50', 'H': 'e0bf78'}); p.put({(114, 57), (116, 58), (121, 59), (119, 58), (126, 58), (128, 59)}, 'e0bf78')
    v = p.swell(fill([(135, 37), (128, 27), (116, 22), (99, 25, 1), (105, 33), (113, 40), (124, 43), (134, 43)]), STEEL); p.put(line((110, 34), (119, 39), (130, 40)), INK)
    for x, y in ((104, 27), (107, 27), (106, 30), (110, 28), (109, 31)): p.put({(x, y)}, STEEL[4])
    p.swell(oval(134.5, 41, 3.4, 3.4), STEEL); p.put({(134, 40), (134, 41)}, STEEL[4])
    # fifty autumns
    FALL = (('e8a25c', 'c9743f', '8a4530'), ('d98a6a', 'b0524a', '743039'), ('f0cb84', 'd19c4e', '8f6434'), ('c06a5a', '92404a', '5f2838'))
    for c, y, w, k in ((106, 57, 10, 34), (147, 58, 9, 30), (122, 22, 6, 9)): leaves(p, [(round(c + (rnd(i, c) * 2 - 1) * w - 1), round(y + abs(rnd(i, c) * 2 - 1) * 5 - rnd(i, c + 1) * 3.4)) for i in range(k)], FALL)
    leaves(p, [(90, 83), (93, 82), (95, 84)], FALL)
    for x, y in ((70, 40), (65, 60), (103, 48), (72, 82), (66, 74), (100, 92)): leaves(p, [(x, y)], FALL)
    for i in range(22): x, y = 60 + int(rnd(i, 31) * 118), 113 + int(rnd(i, 32) * 17); (x, y) in road and leaves(p, [(x, y)], FALL, None)
    # ivy to the knees, and up the spear, which moves even less
    IVY = (('a9c29a', '6f9280', '3f5f5c'), ('8fae8e', '587c70', '324d50'), ('7c9a84', '486a64', '2a4147'), ('d98a6a', 'a8524c', '6a2f3a'))
    leaves(p, [(round(c + (rnd(i, c, 1) * 2 - 1) * (7 + rnd(i, c, 3) * 4) - 1), round(121 - rnd(i, c, 2) ** 1.6 * 15)) for c in (116, 134) for i in range(46)], IVY)
    leaves(p, [(165 + round(math.sin(i * 1.3) * 2.4), 121 - i * 2) for i in range(19)], IVY)
    leaves(p, [(x + round(math.sin(i * .9 + x) * 1.6), y + i * 3) for x, y, k in ((97, 17, 5), (103, 13, 3), (145, 15, 4), (152, 14, 7), (158, 14, 4)) for i in range(k)], IVY, FAINT)
    p.stamp(33, 89, BEARER, {**CLOAK, 'a': 'd9a67e'})
    return p

# ---------------------------------------------------------------- 8: the shortest walk of the whole road
PIP = """
.......KKKKKKKKKK.....
......KaabbbbbbbcK....
.....KaabbbbbbbbccK...
.....KabbbbbbddbccKKKK
.....KabbbbbbdcbccbbcK
.....KabbbbbbbbbccKKKK
....KaabbbbbbbbbbccK..
....KdddddddddddddKK..
....KoOOOOOOOOOOOKssK.
....KOssssssssOOOKsSK.
.....KsKKssKKssSOKKKK.
....KssKKssKKssSsSKLMK
....KssWWssWWssSsSKLMK
....KnsssssssssSKKKLMK
.....KsKwKwKsssSKKLLMK
.....KssKKKssssSKLLMK.
......KKssssssSKLLMK..
........KKKKKKLLLMK...
.......KLLLLLLLLMK....
......KLLLLLLLLMK.....
.....KLLKLLLLLMK......
....KLLKKLLLLLMK......
...KssK.KLLLLMMK......
...KKK..KBBBBBBK......
........KTTTKTTK......
........KTTTKTTK......
........KTTKKTTK......
.......KBBBKKBBBK.....
.......KKKKK.KKKKK...."""
BOWL = """
................KK.
....KKKKKKKKKK.KsK.
..KKeeeeeeeeeeKsKK.
.KeeooOoogooooesoeK
.KeoOooooOooogooowK
.KwwooogoooOoowwbK.
..KbwwwwwwwwwwbbK..
..KcbbbbbbbbbbccK..
...KKcbbbbbbccKK...
.....KKKKKKKKK....."""
SELA = """
....KKKK...
...KooOOK..
...KoOOOK..
..KKKOOKKK.
.KoooOOOOO.
KooOOOOOOO.
KoOssssOOO.
KosssssssO.
KsKssKsssO.
KssssssssO.
KssnsssssK.
.KsmmmssK..
..KsssSK...
.KwwwwwwK..
KwwwwwwwwK."""
CAT = """
.K....K..
KoK..KoK.
KooKKooK.
KoooooooK
KokookooK
KooppoooK
.KwwwwoK.
.KoooooK."""
BRAM_PEEKS = """
..KKKKKK..
.KhhhhhhK.
KHhhhhhhhK
KhhhhhhhhK
jhjxxxxxjK
jjxKxxKxxK
jxxxxxxxxK
jyxxyyxxxK
.KyyKKKyK.
.KKyyyyKK.
KBBKKKKBBK
KBBBBBBBBK"""
NELL = """
...KKKKK...
.KKgGGGGKK.
KgvGGGGGvgK
KgKGsssGKgK
KgKsKsKsKgK
.K.sssss.K.
...KsmsK...
..KpppppK.."""
MAREN = """
..KKKK..
.KwwwwK.
KwwwwwwK
KwssssvK
KwksgkvK
KwsssSvK
KvVVVVvK
KVVVVVVK"""
MAYOR = """
...KttK.
..KmmtfK
.KmmmmmK
KmmmmmmmK
.KssssK.
.KksskK.
.KuuuuK.
.KnnnnK.
KnnnnnnK"""

def home():
    p = Plate(); n, t = noise(14, 81), torn(88); flat = lambda x, y: n(x * .45, y * 1.7)
    SKY = ['a98bb0', 'c994aa', 'e3a19c', 'f3b98e', 'fbd696', 'fff0bc']; FAR = 'c08a9a'; STREET = ['ffd9a0', 'f3b48c', 'd9948a', 'b8747e', '935a70', '6d425c', '4d2f48']
    WALL = ['f6c29c', 'd99c8e', 'b97a82', '8f5a70', '66405c']; ROOF = ['cf7278', 'a34f62', '7c3852', '562742']; BEAM = ['8d5a58', '6b4050', '4e2d42', '361f33']; GOLD = ['fffbd6', 'ffe88e', 'fbc658', 'e09540']
    SOOT = ['8a6470', '55424f', '3d2f3d', '2a202d', '1c1520']; TAN = kit.SKIN['tan']; HAIR = ['fffaf0', 'ece2e4', 'c9b8cc', '9a86ae', '66527e']; RUST = ['d9845c', 'b05a3c', '7e3c30', '522626']; SACK = ['e6b878', 'c18f54', '906038', '5f3c26']
    # evening
    p.tone({q for q in t if q[1] < 100}, SKY, lambda x, y: (y - 2) / 14.5 + flat(x, y) * 1.5 - .6 + (x - 90) / 160)
    p.put((fill([(26, 100, 1), (26, 62), (38, 56, 1), (50, 64), (100, 62), (101, 40, 1), (105, 30, 1), (109, 40, 1), (110, 60), (128, 54, 1), (140, 62), (184, 56), (184, 100, 1)])) & t, FAR)
    p.stamp(150, 12, '..a..\n..a..\naaaaa\n..a..\n..a..', {'a': 'fff0bc'}); p.put({(152, 14)}, 'ffffff'); p.fringe(t)
    # the square
    street = fill([(0, 98), (30, 90), (90, 86), (184, 90), (184, 140, 1), (0, 140, 1)]) & t
    p.tone(street, STREET, lambda x, y: .9 + (y - 88) / 12 + flat(x, y) * 1.2 + abs(x - 126) / 60 - .5)
    y, k = 90, 0
    while y < 134:
        h = 3 + k * .55; w = 7 + k * 1.3
        for i in range(int(W / w) + 2):
            x = (i + k % 2 * .5) * w; m = {(round(x + d), round(y)) for d in range(1, int(w - 1))} & street
            for q in m: c = p.px[q]; p.px[q] = STREET[min(6, STREET.index(c) + 1)]
        y += h; k += 1
    def house(x, foot, w, h, lean, peak, far, smokes=True):
        """A timbered front; its door is somebody else's business."""
        L = FAINT if far else INK
        c, d = round(x + w * .62) if smokes else -99, 4 if far else 6; p.ink(box(c, foot - h - peak - d, c + d, foot - h), WALL[1:], L, 1); p.ink(box(c - 1, foot - h - peak - d - 1, c + d + 1, foot - h - peak - d + 1), WALL[1:], L, 1)
        puff = [(1, 4, 1.6), (3, 8, 2.3), (7, 11, 3), (12, 14, 3.6), (18, 15, 3)][:3 if far else 5]; m = set().union(*(oval(c + d / 2 + u, foot - h - peak - d - v, r * 1.2, r) for u, v, r in puff)); p.veil(m, 'fff0dc', .5); p.veil(m - shift(m, 1, -1), 'fff0dc', .4)
        m = p.ink(box(x, foot - h, x + w, foot), WALL, L, 3)
        for a in (x + 1, x + w - 3): p.put(box(a, foot - h, a + 2, foot) & m, BEAM[0 if far else 1])
        p.put(box(x, foot - h + 8, x + w, foot - h + (10 if not far else 9)) & m, BEAM[0 if far else 1]); p.put(line((x + 2, foot - h + 9), (x + 8, foot - h)) | line((x + w - 3, foot - h + 9), (x + w - 9, foot - h)), BEAM[0 if far else 1])
        r = p.ink(poly((x - 4, foot - h + 3), (x + lean, foot - h - peak), (x + w - lean, foot - h - peak), (x + w + 4, foot - h + 3)), ROOF, L, 4)
        for q in r:
            if (q[1] - foot + h) % 5 == 0 and (q[0] + (q[1] // 5) % 2 * 3) % 6 < 4 and p.px[q] in ROOF[:3]: p.px[q] = ROOF[min(3, ROOF.index(p.px[q]) + 1)]
    def door(x, foot, w, h, crack, side, far):
        """Open a crack: the light, then the leaf. The caller puts somebody in between."""
        L = FAINT if far else INK; p.ink(box(x - 1, foot - h - 1, x + w + 1, foot), BEAM, L, 1); g = box(x, foot - h, x + w, foot); p.tone(g, GOLD, lambda a, b: (foot - b) / h * 1.3 + .1)
        leaf = box(x + crack, foot - h, x + w, foot) if side > 0 else box(x, foot - h, x + w - crack, foot)
        def shut():
            p.put(near(leaf) & g, L); p.cel(leaf, BEAM, 2); a = x + crack if side > 0 else x
            for i in range(a + 3, a + w - crack, 4): p.put({(i, b) for b in range(foot - h, foot)}, BEAM[2])
            p.put({(a + (1 if side > 0 else w - crack - 2), foot - h // 2)}, GOLD[2])
            for q in grow(g, 3 if far else 5) - g:
                if p.px.get(q) in WALL: p.px[q] = WALL[max(0, WALL.index(p.px[q]) - 1)]
        return shut
    def beam(*pts):
        """What falls out of a door on to the stones."""
        for q in fill([(*c, 1) for c in pts]) & street: p.px[q] = STREET[max(0, STREET.index(p.px[q]) - 2)] if p.px[q] in STREET else p.px[q]
    def pane(x, y, w, h, L): p.ink(box(x, y, x + w, y + h), GOLD, L, 1); p.put(box(x + w // 2, y, x + w // 2 + 1, y + h) | box(x, y + h // 2, x + w, y + h // 2 + 1), BEAM[0])
    house(91, 89, 28, 27, 5, 13, True, False); shut = door(108, 89, 9, 15, 7, 1, True); p.put(box(109, 86, 115, 89), '6a5a62'); p.stamp(108, 77, MAYOR, {'K': FAINT, 'm': 'c9c6cc', 't': '3aa58c', 'f': 'fff6e8', 's': 'e0a070', 'k': INK, 'u': '5a3626', 'n': '6a5a62'}); shut(); beam((108, 89), (115, 89), (118, 102), (104, 102))
    house(119, 90, 30, 31, 6, 15, True); pane(138, 73, 6, 8, FAINT); shut = door(125, 90, 11, 17, 8, 1, True); p.put(box(126, 86, 133, 90), 'a58cc8'); p.stamp(125, 78, MAREN, {'K': FAINT, 'w': HAIR[0], 's': 'f4c49a', 'S': 'd99a78', 'k': INK, 'g': 'e0b04a', 'v': HAIR[2], 'V': 'a58cc8'}); shut(); beam((125, 90), (133, 90), (136, 103), (120, 103))
    house(148, 100, 40, 42, 5, 20, False); pane(152, 65, 7, 9, INK); shut = door(159, 100, 16, 27, 10, 1, False)
    p.put(box(161, 90, 168, 100), 'c4562f'); p.stamp(159, 92, CAT, {'K': INK, 'o': 'e8974a', 'k': INK, 'p': 'e0707a', 'w': 'fff0dc'}); p.stamp(159, 77, SELA, {'K': INK, 'o': 'e98a4c', 'O': 'c4562f', 's': 'f4bd82', 'S': 'd98c50', 'n': 'd98c50', 'm': '8a3a34', 'w': 'fff6ec'}); shut(); beam((159, 100), (169, 100), (148, 127), (108, 121)); beam((161, 101), (167, 101), (142, 124), (116, 120))
    house(-6, 114, 38, 50, 4, 26, False); shut = door(6, 114, 20, 34, 11, -1, False)
    p.put(box(16, 92, 26, 114), '32549a'); p.stamp(15, 80, BRAM_PEEKS, {'K': INK, 'H': '8a8494', 'h': '463e4b', 'j': '26182a', 'x': 'b87547', 'y': '74402f', 'B': '4a78c8'}); p.ink(fill([(18, 104), (23, 104), (27, 114, 1), (14, 114, 1)]), ['f2a8c0', 'e58fae', 'c06a90', '8f4a70'], INK, 2); p.stamp(15, 96, NELL, {'K': INK, 'g': 'd8a845', 'G': 'f4d26f', 'v': '8a4a9a', 's': 'f4b872', 'm': '8a3a34', 'p': 'e58fae'}); shut(); beam((15, 114), (26, 114), (66, 136), (30, 136))
    # the paint gives out before the village does
    wall = grow(t, 5) - box(0, 0, 3, H) - box(181, 0, W, H)
    for q in [q for q in p.px if (q[0] < 22 or q[0] > 166) and q not in (wall if q[1] < 116 else t)]: del p.px[q]
    p.fringe(wall & box(0, 30, W, 116), box(22, 0, 168, H)); p.fringe(t & box(0, 100, W, H), box(8, 0, 178, 117))
    # him: soot, rust and white, and too big for the street; the light is all in front of him
    L = (1, -1); RIM = ['f0a880'] + SOOT[1:]; CUFF = ['e8a878', '94614a', '6e4438', '4a2c28']; BOOT = ['d9946a', '7a4e3c', '55352e', '361f20', '24140f']
    p.put(fill([(44, 126), (88, 126), (92, 134), (84, 140), (26, 140), (30, 131)]) & street, STREET[6])
    for x in (45, 68): p.ink(fill([(x, 102, 1), (x + 18, 102, 1), (x + 16, 120, 1), (x + 1, 120, 1)]), ['a8706a', '5a4148', '40303a', '2a202d'], INK, 5, L)
    for x, k in ((44, -1), (68, 1)):
        q = [(x + 1, 116, 1), (x + 17, 116, 1), (x + 15, 123), (x + 18, 127), (x + 19 + 2 * max(k, 0), 134, 1), (x - 1 + 2 * min(k, 0), 134, 1), (x, 127), (x + 3, 123)]; m = p.ink(fill(q), BOOT, INK, 4, L)
        p.put(line((x + 9, 119), (x + 9, 129)), BOOT[3]); p.ink(poly((x + 4, 129), (x + 14, 129), (x + 15, 134), (x + 3, 134)), BOOT[1:], INK, 2, L); p.ink(fill([(x - 1, 113, 1), (x + 18, 113, 1), (x + 19, 118, 1), (x - 1, 118, 1)]), CUFF, INK, 2, L)
    m = p.ink(brush([(91, 55), (98, 68), (103, 87)], 17, 15, 11), RIM, INK, 4, L); p.put((line((93, 70), (99, 73)) | line((96, 77), (103, 79))) & m, SOOT[3]); p.ink(fill([(97, 86, 1), (110, 84, 1), (111, 90, 1), (98, 92, 1)]), CUFF, INK, 2, L)
    coat = p.swell(fill([(42, 47), (54, 41), (76, 41), (89, 46), (95, 56), (93, 70), (87, 83), (89, 95), (94, 106, 1), (80, 111), (68, 106, 1), (65, 110, 1), (50, 112), (37, 107, 1), (40, 96), (42, 83), (36, 70), (34, 57)]), SOOT, INK, (.5, -.5, .6), (.985, .5, .1, -.5)); p.put(coat - shift(coat, -1, 1), RIM[0])
    for q in (((66, 86), (67, 106)), ((54, 90), (50, 108)), ((78, 89), (82, 108)), ((70, 60), (74, 72), (72, 82)), ((58, 74), (54, 82))): p.put(line(*q) & coat, SOOT[4])
    # his strap and belt, and what he holds where she can't see it
    p.ink(brush([(83, 45), (66, 63), (45, 80)], 6, 6, 6) & coat, RUST, SOOT[4], 2, L); p.ink(fill([(41, 81), (64, 85), (88, 80), (88, 86), (64, 91), (41, 87)]), RUST, INK, 2, L)
    for i in range(7): p.put({(79 - i * 5, 50 + round(i * 4.7))}, 'f0c07a')
    p.ink(poly((60, 74), (77, 71), (79, 81), (62, 85)), ['fff6e0', 'ecdab4', 'cdb488', 'a08660'], INK, 2, L); p.put(line((61, 75), (70, 79), (76, 72)), 'a08660'); p.ink(oval(70, 79, 2, 2), ['e8654a', 'c0362b', '84202a', '84202a'], 'a08660', 1)
    p.ink(brush([(39, 54), (30, 67), (29, 77)], 16, 15, 13), RIM, INK, 4, L); m = p.ink(brush([(29, 78), (41, 84), (53, 82)], 14, 12, 10), RIM, INK, 4, L); p.put(line((33, 74), (28, 80), (31, 85)) & m, SOOT[3])
    p.ink(fill([(51, 76, 1), (56, 76, 1), (57, 88, 1), (52, 89, 1)]), CUFF, INK, 1, L)
    p.ink(fill([(57, 78), (64, 76), (69, 78), (69, 85), (63, 88), (57, 87)]), TAN, INK, 2, L)
    for y in (79, 82, 85): p.put(line((64, y), (68, y)), TAN[4])
    # the collar; his head, bowed to what is steaming down there
    p.ink(fill([(48, 41), (64, 37), (82, 40), (88, 47), (66, 53), (43, 48)]), RIM, INK, 3, L)
    def bow(*q, a=.27): return [(66 + (x - 66) * math.cos(a) - (y - 38) * math.sin(a), 38 + (x - 66) * math.sin(a) + (y - 38) * math.cos(a), *r) for x, y, *r in q]
    p.ink(fill([(78, 20), (87, 20), (87, 26), (91, 29), (95, 33), (96, 37), (94, 39), (90, 38), (88, 39), (88, 44), (78, 44)]), TAN, INK, 2, L); p.put({(82, 29), (83, 30), (84, 30), (85, 30), (86, 29)}, INK); p.put({(91, 37), (92, 37), (86, 36), (87, 35)}, TAN[3]); p.put({(82, 33), (83, 34), (84, 34)}, TAN[2])
    m = p.ink(fill(bow((75, 32), (81, 35), (87, 34), (92, 36), (91, 42), (87, 47), (80, 48), (74, 44))), HAIR, INK, 3, L)
    for q in (((79, 37), (81, 45)), ((84, 37), (85, 45)), ((89, 38), (88, 43))): p.put(line(*bow(*q)) & m, HAIR[2])
    m = p.ink(fill([(80, 39), (86, 38), (90, 40), (92, 43), (87, 45), (80, 44)]), HAIR, HAIR[3], 1, L); p.put({q for q in near(m) if q[0] > 88}, INK); p.ink(brush([(82, 22), (88, 21), (92, 26)], 3.4, 5, 1.8), HAIR, INK, 1, L)
    hair = p.swell(fill(bow((51, 36), (48, 25), (53, 14), (64, 8), (75, 10), (81, 17), (78, 25), (79, 33), (74, 41), (62, 44), (54, 42))), HAIR, INK, (.45, -.6, .62), (.8, .3, -.2, -.6))
    for q, c, w in (([(80, 17), (68, 20), (57, 35)], 2, 2.6), ([(66, 9), (56, 17), (52, 32)], 2, 2.2), ([(77, 26), (68, 31), (58, 39)], 2, 2.6), ([(75, 12), (63, 16), (55, 33)], 0, 2), ([(77, 22), (68, 26), (58, 37)], 0, 2), ([(75, 37), (67, 38), (59, 41)], 0, 1.6)): p.put(brush(bow(*q), 0, w, .8), HAIR[c], hair)
    for q in (((66, 24), (57, 36)), ((58, 22), (54, 34)), ((70, 33), (60, 40)), ((51, 24), (52, 34))): p.put(line(*bow(*q)) & hair, HAIR[3])
    p.ink(fill(bow((70, 24), (74, 21), (77, 24), (76, 30), (73, 34), (71, 31))), TAN, INK, 1, L); p.put(line(*bow((73, 25), (74, 30))), TAN[3])
    m = p.ink(brush([(54, 40), (47, 50), (48, 62), (54, 72)], 7, 11, 2), HAIR, INK, 3, L)
    for q in (((52, 43), (45, 52), (47, 64)), ((55, 44), (49, 53), (51, 65))): p.put(line(*q) & m, HAIR[3])
    p.ink(fill([(50, 36), (58, 38), (57, 43), (49, 41)]), RUST, INK, 1, L)
    # one bag
    p.put(oval(103, 122, 16, 3) & street, STREET[6]); m = p.ink(fill([(92, 104), (100, 101), (112, 103), (117, 113), (113, 121), (102, 123), (92, 121), (88, 113)]), SACK, INK, 4, L)
    p.put(line((97, 104), (95, 112), (98, 120)) | line((108, 104), (111, 112)), SACK[3]); p.ink(poly((99, 110), (107, 109), (108, 116), (100, 117)), RUST, SACK[3], 1, L); p.ink(fill([(98, 102), (103, 97), (109, 101), (106, 104), (100, 105)]), SACK, INK, 1, L)
    p.ink(fill([(99, 93), (108, 92), (110, 97), (107, 101), (100, 101), (98, 97)]), TAN, INK, 2, L); p.put(line((103, 95), (103, 100)) | line((106, 95), (106, 100)), TAN[4])
    # supper, and who thought of it
    p.put(oval(148, 122.5, 11, 2) & street, STREET[4]); p.put(oval(126, 124, 11, 2) & street, STREET[4])
    p.stamp(136, 94, PIP, {'K': INK, 'W': 'ffffff', 'a': 'f6efe8', 'b': 'c0bcc4', 'c': '8a8494', 'd': '6a6270', 'o': 'f09a5c', 'O': 'c4562f', 's': 'f4b872', 'S': 'd98c50', 'n': 'd98c50', 'w': 'fff6ec', 'L': '9bd0ee', 'M': '6a9cc8', 'T': '8a6248', 'B': '5a3a2c'})
    for q, w, k in (([(127, 114), (121, 105), (128, 95), (119, 83), (123, 70), (118, 58), (108, 55), (103, 46), (97, 44), (95, 40)], 3.6, .85), ([(133, 114), (129, 108), (134, 101), (129, 94), (133, 86)], 2.4, .7), ([(121, 113), (117, 107), (120, 101), (117, 95)], 2, .7)): p.veil(brush(q, 1, w, .8), 'fff8e2', k)
    p.stamp(117, 114, BOWL, {'K': INK, 'e': 'f0c890', 'w': 'c98f58', 'b': '96603a', 'c': '6a4028', 'o': 'e8873c', 'O': 'c4552a', 'g': '8fae52', 's': 'd8b480'})
    return p

PLATES = {3: blackiron, 4: greyhold, 8: home}

if __name__ == '__main__':
    for k in map(int, sys.argv[1:] or PLATES):
        im = PLATES[k]().image(); im.save(f'{HERE}/../../assets/ui/book/plates/{k}.png'); assert not any(im.getpixel(q)[3] for q in ((0, 0), (W - 1, 0), (0, H - 1), (W - 1, H - 1))), 'the paper shows at the corners'; print(k, len({c for _, c in im.getcolors(9999)}), 'colours')
