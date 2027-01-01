"""The journal's jar: Sela's counter by candlelight, the big glass jar on its cloth, Pip's slate with the two counts he lost; its stones;
the pen's ring round the chosen one. Ink and wash, as the chapter plates (ash.py, whose brushes these are), shown at 3x.
`python3 godot/tools/plates/jar.py [folder]` paints them into godot/assets/ui/book/jar/ and writes jar.json, where BookSheet reads what lies
where: `marks.inside` is the jar's, [left, right] of each row from its floor up, in the page's pixels; PebbleHeap lays the stones in it."""
import json, math, os, random, re, sys
from PIL import Image
import ash
from ash import Plate, brush, fill, flat, mix, near, noise, oval, rgb, stroke
ash.W, ash.H = W, H = 188, 178
AT = (18, 28)          # where the plate lies on the page
FLOOR, LINE = 143, '2a1a1c'
WALL = ['a5673f', '84503a', '673d35', '4d2e31', '38222c', '291926']
WOOD = ['f2c27e', 'd79b5c', 'b67a46', '91603c', '6d4533', '4c2f2c']
LINEN = ['fff8e4', 'efdfbd', 'd1b795', 'a48a7c']
RED = ['ef7a58', 'c8402e', '8e2a2a', '5c1d26']
BRASS = ['ffe9a0', 'e0ab4a', 'a8722f', '6b4128']
INSIDE = ['edc888', 'd6aa70', 'ba9163', '9e7d5b', '846c58', '6d5f59']
BOW = [  # tied by Nell, so it is straight
    '..kkkk.......kkkk..', '.kAAABk.....kAABBk.', 'kABBBBBk...kABBBBCk', 'kABkkBBBkkkABBkkBCk', 'kBBk.kBBABBBBk.kBCk', 'kBBBkkBBBBBCCkkBBCk', '.kBBBBBBBBBCBBBBCk.', '..kkCCCkBBBkCCCkk..',
    '....kkkABkBBkkk....', '.....kABk.kBBk.....', '....kABBk..kBBk....', '....kABk...kBCk....', '...kABBk....kBCk...', '...kABk.....kBCk...', '...kkkk......kkk...']
# light, its own, shade, deep, the line round it, its glint
STONES = [('fffdf2', 'f4e8cf', 'd8c4a8', 'a78f88', '5e4648', 'ffffff'), ('77738f', '45405a', '2e283d', '1f1a2c', '120d1a', 'c4c6de'), ('cfcac8', 'a29da4', '7c7786', '5b5565', '352e3c', 'f0eeec')]
# three of a size for each thing one may weigh: wide, high
SIZES = [(12, 9), (13, 10), (11, 9), (15, 11), (17, 11), (14, 12), (20, 13), (18, 14), (17, 15)]
CELL, RING = (23, 18), (34, 29)


def shrink(m): return {q for q in m if all(k in m for k in ((q[0] + 1, q[1]), (q[0] - 1, q[1]), (q[0], q[1] + 1), (q[0], q[1] - 1)))}


GLASS = fill([(60, 44, 1), (60, 49), (51, 55), (45, 66), (44, 100), (44, 134), (47, 146), (57, 151), (92, 153), (127, 151), (137, 146), (140, 134), (140, 100), (139, 66), (133, 55), (124, 49), (124, 44, 1)])


def room(p, w, n, m):
    """What is behind it: a boarded wall, a shelf, the candle's light going out over them in steps."""
    far = lambda q: math.hypot((q[0] - 24) / 1.25, q[1] - 84) + 12 * (n(*q) - .5) + 6 * (m(*q) - .5)
    for q in w: p.px[q] = rgb(WALL[sum(far(q) > k for k in (17, 31, 50, 76, 108))])
    for x in (36, 71, 113, 149):
        p.tint({(a, y) for a in (x, x + 1) for y in range(0, 126)} & w, '1c1020', .45); p.tint({(x + 2, y) for y in range(0, 126)} & w, 'e8a868', .14)
    for k in range(16):
        r = random.Random(k); x, y, l = r.randrange(8, 176), r.randrange(8, 118), r.randrange(8, 22); p.tint(stroke([(x, y), (x + 1, y + l / 2), (x, y + l)]) & w, '1c1020', .22)
    # the shelf, and what an inn keeps on one
    for x0, x1 in ((4, 54), (134, 186)):
        top = flat([(x0, 47), (x1, 47), (x1, 50), (x0, 50)]) & w; p.put(top, '8a5638' if x0 < 9 else '5a3833'); p.put({q for q in top if q[1] == 47}, 'c88a52' if x0 < 9 else '7d4e3c'); p.tint({(x, y) for x in range(x0, x1) for y in range(51, 55)} & w, '170c18', .5)
        for x in (x0 + 9, x1 - 12): p.put(flat([(x, 50), (x + 3, 50), (x + 3, 57), (x + 1, 59)]) & w, '452a2e')
    def flask(x, y, a, h, tones, neck=3):
        b = p.part(fill([(x - neck / 2, y - h, 1), (x + neck / 2, y - h, 1), (x + neck / 2, y - h * .62), (x + a, y - h * .42), (x + a, y, 1), (x - a, y, 1), (x - a, y - h * .42), (x - neck / 2, y - h * .62)]) & w, tones[1], '1d1220')
        p.put({q for q in b if q[0] < x - a * .45}, tones[0]); p.put({q for q in b if q[0] > x + a * .35}, tones[2]); p.put({(math.floor(x - a * .55), yy) for yy in range(math.floor(y - h * .32), math.floor(y - 2))}, tones[3]); p.put({(xx, y - h - 1) for xx in range(math.floor(x - 1), math.floor(x + 2))} & w, 'a8764c')
    flask(151, 46, 5, 17, ['5c7a5e', '3f5b4c', '2b4040', '9cb58a']); flask(163, 46, 4, 13, ['9a6a3c', '774b31', '52332c', 'd6a45e']); flask(174, 46, 5, 20, ['6d5170', '503a58', '362740', 'a486a4'])
    for k, (a, t) in enumerate(((8, 0), (7.4, 1), (6.8, 0))):
        b = p.part(fill([(22 - a, 41 - k * 4, 1), (22 + a, 41 - k * 4, 1), (22 + a * .6, 46 - k * 4), (22 - a * .6, 46 - k * 4)]) & w, LINEN[1 + t], '3a2428'); p.put({q for q in b if q[0] > 22 + a * .3}, LINEN[3]); p.put({q for q in b if (q[0], q[1] - 1) not in b}, LINEN[0])
    mug = p.part(flat([(38, 35), (47, 35), (47, 46), (38, 46)]), '8b8290', '3a2428'); p.put({q for q in mug if q[0] < 41}, 'c7bcc0'); p.put({q for q in mug if q[0] > 44}, '5f566a'); p.put({q for q in mug if q[1] in (37, 44)}, '5f566a')


def counter(p, w, n, m):
    """Its top, thick oak that elbows have rubbed, and the light the jar lets through onto it."""
    top = {q for q in w if q[1] >= 124}; far = lambda q: math.hypot((q[0] - 26) / 1.9, (q[1] - 132) * 1.5) + 14 * (n(*q) - .5)
    for q in top: p.px[q] = rgb(WOOD[1 + sum(far(q) > k for k in (15, 34, 58, 84))])
    p.put({q for q in top if q[1] == 124}, '3a222a'); p.tint({q for q in top if q[1] in (125, 126)}, 'ffd898', .22)
    for y in (139, 156): p.put({q for q in top if q[1] == y and m(*q) < .8}, '5a3830'); p.tint({q for q in top if q[1] == y + 1}, 'ffd898', .25)
    for k in range(40):
        r = random.Random(100 + k); x, y, l = r.randrange(6, 170), r.randrange(127, 166), r.randrange(6, 26)
        if y not in (138, 139, 140, 155, 156, 157): p.tint({(x + i, y) for i in range(l)} & top, 'ffe0a0' if k % 3 == 0 else '33202a', .2)
    for cx, cy in ((158, 160), (30, 163)):  # where mugs have stood
        ring = oval(cx, cy, 10, 3.4) - oval(cx, cy, 8.6, 2.5); p.tint(ring & top, '33202a', .32)
    front = {q for q in w if q[1] >= 168}; p.put(front, '5b3830'); p.put({q for q in front if q[1] == 168}, '2c1a22'); p.tint({q for q in front if q[0] < 74}, 'd78a4c', .3)
    # the candle through the glass and the pebbles: a long warm patch on the far side
    for pts, k in (([(134, 149), (152, 143), (181, 146), (186, 153), (160, 158), (138, 157)], .3), ([(140, 150), (156, 146), (174, 148), (170, 153), (150, 155)], .38)): p.tint(fill(pts) & top, 'ffd07a', k)
    p.tint(fill([(44, 148), (92, 143), (140, 148), (144, 156), (96, 166), (50, 158)]) & top, '1c1020', .42)


def cloth(p):
    """One of her good napkins, folded in four, so it leaves no ring on the wood."""
    c = fill([(33, 149, 1), (88, 139, 1), (153, 148, 1), (152, 151, 1), (99, 165, 1), (95, 165, 1), (33, 152, 1)]); p.cel(c, LINEN, (.6, .8), 2, LINE)
    up = lambda q, a: (q[0] - 33) * .0 + a
    for a, b in (((39, 151), (96, 162.5)), ((42, 149.6), (98, 160.8)), ((97, 162.5), (148, 150)), ((95, 160.8), (145, 148.8))): p.put(stroke([a, ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2), b]) & c, RED[1])
    p.tint(fill([(50, 147), (92, 142), (136, 147), (138, 152), (94, 158), (52, 153)]) & c, '4a3040', .34)


def candle(p, w):
    """The light it is all seen by."""
    for r, k in ((31, .12), (22, .16), (13, .24)): p.tint(oval(24, 84, r, r) & w, 'ffdc8c', k)
    dish = p.cel(fill([(12, 134, 1), (37, 134, 1), (34, 139), (15, 139)]), BRASS, (.7, .6), 2, LINE); p.put({q for q in dish if q[1] == 134}, BRASS[0])
    grip = p.part(stroke([(36, 134), (42, 131), (43, 136), (37, 138)]), BRASS[1], LINE)
    sock = p.cel(flat([(19, 127), (29, 127), (30, 134), (18, 134)]), BRASS, (1, 0), 2, LINE)
    wax = p.cel(fill([(20, 95, 1), (28.6, 94, 1), (29, 127, 1), (20, 127, 1)]), ['fffbe8', 'f6e4bc', 'dcb98a', 'b08a6c'], (1, 0), 2, LINE); p.put({q for q in wax if q[1] < 99}, 'ffeeb4')
    p.put(stroke([(20, 100), (18, 104), (18, 110)]) | stroke([(19, 100), (19, 108)]), 'f6e4bc'); p.put(stroke([(29, 103), (30, 107), (30, 113)]), 'dcb98a')
    p.put({(24, 92), (24, 93), (24, 91)}, '3a1e22')
    f = p.put(fill([(24, 74, 1), (27.6, 82), (27.4, 89), (24, 92.6), (20.6, 89), (20.8, 83)]), 'f9a83c'); p.put(fill([(24, 77, 1), (26.6, 84), (26, 89.6), (24, 91.6), (22, 89.6), (21.8, 84.4)]), 'ffdc70'); p.put(fill([(24, 82, 1), (25.6, 87), (24, 90.6), (22.6, 87)]), 'fffbe0')


def slate(p):
    """Pip counts on it. Nell counts after him."""
    frame = p.cel(flat([(147, 109), (180, 115), (173, 152), (140, 146)]), ['e0a566', 'b07844', '7c5036', '4e3130'], (.7, .8), 2, LINE)
    face = p.put(flat([(150, 113), (176, 117.6), (170, 148), (144, 143)]), '3d4150'); p.put({q for q in face if (q[0] - 1, q[1]) not in face or (q[0], q[1] - 1) not in face}, '252733'); p.tint({q for q in face if q[0] + q[1] * .4 < 207}, '8f9cb0', .2)
    at = lambda u, v: (150.5 + u * 25 - v * 5.6, 114 + u * 4.6 + v * 29)
    def five(u, v, k, c):
        for i in range(min(k, 4)): p.put(stroke([at(u + i * .088, v), at(u + i * .088 + .01, v + .17)]) & face, c)
        if k > 4: p.put(stroke([at(u - .05, v + .14), at(u + .32, v + .03)]) & face, c)
    for row, k in ((.1, (5, 5)), (.37, (5, 3))):  # the two he lost, rubbed at and struck through
        for i, kk in enumerate(k): five(.1 + i * .46, row, kk, '9aa2b2')
        p.tint(fill([at(.08, row + .02), at(.5, row - .01), at(.9, row + .04), at(.88, row + .15), at(.4, row + .17)]) & face, 'c9d2dc', .16); p.put(stroke([at(.04, row + .11), at(.5, row + .06), at(.95, row + .1)]) & face, 'f2f4f0')
    five(.14, .68, 5, 'fbfaf2')  # hers
    for a in ((177, 156), (178, 156), (179, 156), (180, 157), (181, 157)): p.put({a, (a[0], a[1] + 1)}, 'f4f0e4')
    p.put({(x, 158 + (x > 179)) for x in range(177, 183)}, '8c7c84')


def jar(p):
    """Glass: what is behind it seen greener and paler, its walls, its thick floor, its mouth."""
    p.put(near(GLASS), LINE)
    inner = set(GLASS)
    for k in range(4): inner = shrink(inner)
    n, m = noise(21, 61), noise(7, 62); back = dict(p.px)  # the light of the candle gathers in it
    for q in GLASS: p.px[q] = mix(INSIDE[sum(math.hypot((q[0] - 30) / 1.25, (q[1] - 92) * .7) + 12 * (n(*q) - .5) + 3 * (m(*q) - .5) > k for k in (22, 37, 54, 72, 88))], back[q], .12)
    p.tint({q for q in inner if q[1] in (127, 128)}, '4a2c2c', .3); p.tint({q for q in inner if q[1] > 128}, '6b4038', .2); p.tint({q for q in inner if q[1] == 129}, 'ffe2a0', .25)
    wall = GLASS - inner; rim = GLASS - shrink(GLASS)
    p.tint(wall, '54707a', .34); p.put({q for q in rim if q[0] < 92}, 'e6f4e6'); p.put({q for q in rim if q[0] >= 92}, 'a5bcb4')
    hem = {q for q in inner if any(k not in inner for k in ((q[0] - 1, q[1]), (q[0] + 1, q[1])))}; p.tint(hem, 'f4ffec', .3)
    p.tint(fill([(122, 64), (130, 72), (132, 104), (130, 136), (123, 141), (127, 104)]) & inner, 'ffd890', .34)
    # its floor, thick as a thumb: the light goes round in it
    base = {q for q in GLASS if q[1] >= FLOOR + 1}; p.put(base, '8fb2a6'); p.put({q for q in base if q[1] > FLOOR + 5}, '5f8486'); p.put({q for q in base if q[1] == FLOOR + 1}, 'd9ecd4'); p.put(stroke([(55, 149), (92, 151), (129, 149)]), 'cfe4cc')
    for x, l, c in ((52, 13, 'fffbe0'), (70, 6, 'ffe09a'), (101, 15, 'ffcf7c'), (124, 8, 'ffe09a')): p.put({(x + i, FLOOR + 3 + (i > l - 3)) for i in range(l)} & base, c)
    p.put({q for q in GLASS if (q[0], q[1] + 1) not in GLASS}, '3f5d66')
    # the mouth, seen from a little above
    ring = oval(92, 37, 39, 7.6); lip = p.part(ring | {(x, y + k) for x, y in ring for k in range(1, 6)}, 'a9c6bc', LINE)
    p.put({q for q in lip if q[0] < 84}, 'd3e6d8'); p.put({q for q in lip if q[0] > 116}, '7b9b9a'); p.put({q for q in lip if (q[0], q[1] - 1) not in lip}, 'f3fff0')
    hole = oval(92, 37, 34, 4.8); p.put(near(hole) & lip, '6f908f'); p.put(hole, '4a4a50'); p.put({q for q in hole if q[1] > 38}, '77796b'); p.put({q for q in hole if (q[0], q[1] + 1) not in hole}, 'e9f7e4')
    for pts in ([(56, 41), (64, 44.6), (80, 46.8)], [(56, 42), (65, 45.6), (88, 47.8)]): p.put(stroke(pts) & lip, 'fbfff4')
    p.put(stroke([(108, 46.8), (120, 44.4), (128, 40.6)]) & lip, 'ffe09a')


def plate():
    p = Plate(); p.most = 76
    w = p.paper([(20, 11), (54, 6), (94, 8), (136, 5), (170, 11), (182, 34), (180, 84), (183, 130), (176, 163), (132, 171), (92, 169), (50, 172), (14, 165), (5, 126), (8, 82), (4, 40)], 41, 7)
    n, m = noise(24, 51), noise(6, 52); room(p, w, n, m); counter(p, w, n, m); paint = dict(p.px); p.thin = {q for q in p.rim}
    cloth(p); candle(p, w); jar(p); slate(p)
    p.px = {q: v for q, v in p.px.items() if q in w}; p.thin = {q for q in p.rim if q in p.px and p.px[q] == paint.get(q)}
    return p


def front():
    """What shines before the stones: the window down its side, and what hangs at its neck. Some of it only half there."""
    im = Image.new('RGBA', (W, H)); px = im.load()
    def put(m, c, a=255):
        for q in m: px[q] = rgb(c) + (a,)
    put(fill([(54, 68), (61, 63), (66, 64), (62, 74), (60, 88), (60, 108), (55, 108), (54, 88)]) & GLASS, 'f6fff2', 66)
    put(fill([(68, 62), (71, 62), (66, 76), (64.6, 96), (62.6, 96), (64, 76)]) & GLASS, 'f6fff2', 50)
    for pts in ([(50, 66), (49, 82), (49, 97)], [(51, 64), (50, 80), (50, 92)], [(49, 103), (49, 111)], [(53, 60), (58, 55), (64, 53)]): put(stroke(pts), 'fffff6')
    for pts in ([(135, 78), (136, 100), (135, 122)], [(134, 128), (133, 137)]): put(stroke(pts), 'ffe6ae', 210)
    # the red thread, three times round, its bow, the tag
    thread = Plate(); sag = lambda x: 47.4 + 4.6 * math.sqrt(max(0, 1 - ((x - 92) / 33.6) ** 2)); band = {(x, y) for x in range(59, 126) for y in range(44, 60) if sag(x + .5) <= y < sag(x + .5) + 5}
    thread.part(band, RED[1], LINE); thread.put({q for q in band if (q[0], q[1] - 1) not in band}, RED[0]); thread.put({q for q in band if (q[0] - 2 * (q[1] - math.floor(sag(q[0] + .5)))) % 6 == 0}, RED[2]); thread.put({q for q in band if (q[0], q[1] + 1) not in band}, RED[2])
    string = stroke([(112, 56), (115, 62), (114, 67)]); thread.part(string, RED[1], LINE)
    tag = thread.cel(fill([(109, 66, 1), (115, 63, 1), (121, 67, 1), (118, 89, 1), (103, 87, 1)]), ['fffbea', 'f6e7c2', 'd9bd8e', 'a98862'], (.8, .8), 2, LINE); thread.put({(114, 67), (115, 67), (114, 68), (115, 68)}, LINE)
    peb = fill([(106.6, 78), (110, 73.4), (115.4, 74), (117, 78.6), (113, 82.4), (108, 82)]); thread.put(peb, '3a2414'); thread.put(shrink(peb), 'fffbea'); thread.put({q for q in shrink(peb) if q[0] + q[1] * .4 > 142.6}, '3a2414')
    thread.rows(69, 46, BOW, {'A': RED[0], 'B': RED[1], 'C': RED[2], 'k': LINE})
    for q, c in thread.px.items(): px[q] = c + (255,)
    return im


def stone(k, tones, seed):
    """One of them: worn by the water, lit from the upper left, a vein in some."""
    (w, h), r = SIZES[k], random.Random(seed); light, own, shade, deep, line, glint = tones
    turn_ = r.uniform(-.5, .5); pts = []
    for i in range(9):
        a = math.tau * i / 9 + turn_; d = r.uniform(.9, 1.04); pts.append((math.cos(a) * d, math.sin(a) * d))
    c = ash.curve(pts); x0, x1, y0, y1 = min(q[0] for q in c), max(q[0] for q in c), min(q[1] for q in c), max(q[1] for q in c)
    m = flat([((x - x0) / (x1 - x0) * w + 2, (y - y0) / (y1 - y0) * h + 2) for x, y in c]); m = {(x - 2, y - 2) for x, y in m if 0 <= x - 2 < w and 0 <= y - 2 < h}
    p = {}; inner = shrink(m); slant = r.uniform(-.35, .35)
    for q in m:
        u, v = (q[0] + .5 - w / 2) / (w / 2), (q[1] + .5 - h / 2) / (h / 2); lit = -(u * .5 + v * .86) + .1 * math.sin(u * 5 + seed)
        p[q] = light if lit > .42 else own if lit > -.14 else shade if lit > -.58 else deep
        if k % 3 == 1 and abs(v - slant * 2 * u - .1 * math.sin(u * 4) - .05) < 1.1 / h: p[q] = shade if tones is STONES[0] else light if lit > -.3 else own
        if k % 3 == 2 and r.random() < .09: p[q] = shade if p[q] in (light, own) else own
    for q in m - inner: p[q] = line
    gx, gy = round(w * .3), max(2, round(h * .24)); p[(gx, gy)] = p[(gx + 1, gy)] = glint
    if w > 12: p[(gx - 1, gy + 1)] = glint
    return p


def stones():
    im = Image.new('RGBA', (CELL[0] * len(SIZES) * len(STONES), CELL[1])); px = im.load()
    for row, tones in enumerate(STONES):
        for k in range(len(SIZES)):
            for (x, y), c in stone(k, tones, 11 + k).items(): px[(row * len(SIZES) + k) * CELL[0] + x + 1, y + 1] = rgb(c) + (255,)
    return im


def rings():
    """The red pen round each size of them, not quite closed, as the book's other rings."""
    w, h = RING; im = Image.new('RGBA', (w * len(SIZES), h)); px = im.load()
    for k, (a, b) in enumerate(SIZES):
        line = stroke([(w / 2 + (a / 2 + 3.2 + t / 260) * math.cos(math.radians(t - 120)), h / 2 + (b / 2 + 3 + t / 260) * math.sin(math.radians(t - 120))) for t in range(0, 401, 20)])
        for x, y in near(line): px[k * w + x, y] = rgb('fff3d2') + (255,)
        for x, y in line: px[k * w + x, y] = rgb('c43c22') + (255,)
    return im


def tag():
    """The jar's own, on its red thread from the screen's edge: what flies to the jar is said on it. Its middle is laid again as its words ask."""
    w, h = 40, 21; p = Plate(); body = flat([(1, 3), (4, 1), (35, 1), (35, 18), (4, 18), (1, 16)]); p.cel(body, ['fffbea', 'f6e7c2', 'e2c998', 'a98862'], (.8, .8), 1, LINE)
    for x, y in ((32, 9), (33, 9), (32, 10), (33, 10)): p.put({(x, y)}, LINE)
    p.put({(x, 9) for x in range(34, 40)}, RED[1]); p.put({(x, 10) for x in range(34, 40)}, RED[2]); p.put({(x, y) for x in range(37, 40) for y in (8, 11)}, LINE)
    im = Image.new('RGBA', (w, h)); px = im.load()
    for (x, y), c in p.px.items():
        if x < w and y < h: px[x, y] = c + (255,)
    return im


def inside():
    rows = []
    for y in range(FLOOR, 54, -1):
        xs = sorted(x for x, yy in GLASS if yy == y); rows.append([xs[0] + 4 + AT[0], xs[-1] - 4 + AT[0]])
    return rows


def main(out):
    os.makedirs(out + '/jar', exist_ok=True)
    plate().image().save(out + '/jar/plate.png', optimize=True); front().save(out + '/jar/front.png', optimize=True); stones().save(out + '/jar/stones.png', optimize=True); rings().save(out + '/jar/ring.png', optimize=True); tag().save(out + '/jar/tag.png', optimize=True)
    doc = {'scale': 3, 'page': [427, 240], 'places': {'jar/plate.png': list(AT), 'jar/front.png': list(AT)}, 'stamps': {'jar/ring.png': [RING[0] // 2, RING[1] // 2], 'jar/stones.png': [1, 1], 'jar/tag.png': [0, 0]}, 'strips': {'jar/ring.png': [*RING, len(SIZES)], 'jar/stones.png': [*CELL, len(SIZES) * len(STONES)]}, 'slices': {'jar/tag.png': [5, 4, 9, 4]},
           'marks': {'floor': FLOOR + AT[1], 'inside': inside(), 'sizes': [list(s) for s in SIZES],
                     # the page beside it: what people say, the chosen one's face with its name beside, its words, and where `Today` begins
                     'page': {'x': 234, 'says': 27, 'rule': 41, 'face': 49, 'beside': 44, 'name': 55, 'said': 99, 'between': 8, 'under': 4.5, 'today': 172, 'ends': 199},
                     # the tag a pebble flies to: how far down the screen, its middle, where the stone rests on it and its words begin, and what its thread takes
                     'tag': {'top': 36, 'middle': 10, 'stone': 13, 'words': 25, 'end': 13},
                     'large': {'page': {'says': 24.5, 'rule': 42, 'name': 51, 'said': 95, 'between': 7.5, 'under': 6, 'today': 164}}}}
    with open(out + '/jar.json', 'w') as f: f.write(re.sub(r'\[\s+([^\[\]{}]*?)\s+\]', lambda m: '[' + re.sub(r'\s*\n\s*', ' ', m.group(1)) + ']', json.dumps(doc, indent=1)) + '\n')


if __name__ == '__main__':
    main(sys.argv[1] if len(sys.argv) > 1 else ash.HERE + '/../../assets/ui/book')
