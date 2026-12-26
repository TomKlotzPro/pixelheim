"""The wild camps' tents, 48x48: goblin (the forest), orc (the Ash Fields), troll (the Deepwood), goblin_mine (Blackiron).
`python wild.py` writes out/<name>.png by day, out/<name>_lit.png (what shines at night), out/wild.json."""
import json, math, os
from PIL import Image, ImageDraw
N, OUT = 48, '2e2036'
HERE = os.path.dirname(os.path.abspath(__file__))

# ---------------------------------------------------------------- shapes: sets of pixels (after tools/portraits/kit.py)
def rgba(c): return tuple(int(c[i:i + 2], 16) for i in (0, 2, 4)) + (255,)

def curve(pts, closed=True, k=12):
    """A smooth line through the points; (x, y, 1) is a sharp corner."""
    n, out = len(pts), []
    P = (lambda i: pts[i % n]) if closed else (lambda i: pts[max(0, min(n - 1, i))])
    for i in range(n if closed else n - 1):
        p, a, b, q = P(i - 1), P(i), P(i + 1), P(i + 2)
        d = (b[0] - a[0], b[1] - a[1])
        m0 = d if len(a) > 2 else ((b[0] - p[0]) / 2, (b[1] - p[1]) / 2)
        m1 = d if len(b) > 2 else ((q[0] - a[0]) / 2, (q[1] - a[1]) / 2)
        for j in range(k):
            t = j / k; t2, t3 = t * t, t * t * t
            h = (2 * t3 - 3 * t2 + 1, t3 - 2 * t2 + t, -2 * t3 + 3 * t2, t3 - t2)
            out.append(tuple(h[0] * a[e] + h[1] * m0[e] + h[2] * b[e] + h[3] * m1[e] for e in (0, 1)))
    if not closed: out.append(tuple(pts[-1][:2]))
    return out

def _cut(draw):
    S = 8; im = Image.new('L', (N * S, N * S)); draw(ImageDraw.Draw(im), S)
    d = im.resize((N, N), Image.BOX).load()
    return {(x, y) for x in range(N) for y in range(N) if d[x, y] >= 128}

def fill(*pts): return _cut(lambda d, S: d.polygon([(x * S, y * S) for x, y in curve(pts)], fill=255))

def brush(pts, a, b=None, c=None):
    """A tapered stroke: its widths at the start, the middle and the end."""
    b = a if b is None else b; c = b if c is None else c; path = curve(pts, False, 24)
    def draw(d, S):
        for i, (x, y) in enumerate(path):
            t = i / (len(path) - 1); w = (a * (1 - t) * (1 - 2 * t) + 4 * b * t * (1 - t) + c * t * (2 * t - 1)) / 2
            if w > 0: d.ellipse(((x - w) * S, (y - w) * S, (x + w) * S, (y + w) * S), fill=255)
    return _cut(draw)

def stroke(*pts):
    """A one-pixel line, its elbows taken out."""
    path = []
    for x, y in curve(pts, False, 48):
        p = (math.floor(x), math.floor(y))
        if not path or path[-1] != p: path.append(p)
    i = 1
    while i < len(path) - 1:
        a, b = path[i - 1], path[i + 1]
        if abs(a[0] - b[0]) == 1 and abs(a[1] - b[1]) == 1: del path[i]
        else: i += 1
    return set(path)

def oval(cx, cy, rx, ry): return {(x, y) for x in range(N) for y in range(N) if ((x + .5 - cx) / rx) ** 2 + ((y + .5 - cy) / ry) ** 2 <= 1}
def box(x, y, w, h): return {(x + i, y + j) for i in range(w) for j in range(h)}
def near(m): return {(x + a, y + b) for x, y in m for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1))} - m
def moved(m, dx, dy): return {(x + dx, y + dy) for x, y in m}

# ---------------------------------------------------------------- a tent
# what the lantern makes of a cloth's own colour, near it to far from it; the last ring is the dark
LAMP = [(1.30, 1.06, .62), (1.14, .84, .48), (.95, .60, .40), (.70, .39, .35), (.46, .25, .32)]
ROOM = ['fff2ae', 'ffcb62', 'ee9242', 'b25a35', '6e3434']  # the room behind the door
GLINT = ['f4b866', 'c67f4a', '87503f']  # wood and stone it falls on

def warm(c, k):
    r, l = rgba(c), LAMP[k]
    return '%02x%02x%02x' % tuple(min(255, round((r[i] * .8 + (255, 214, 150)[i] * .2) * l[i])) for i in range(3))

class Tent:
    """px: colours laid flat; web: cloth, [its five tones, the day's tone, how deep in a fold]; lit: what shines at night."""
    def __init__(s): s.px, s.web, s.lit, s.bare, s.info = {}, {}, {}, {}, {}
    def put(s, m, c, on=None):
        for p in set(m) if on is None else set(m) & set(on):
            s.px[p] = c; s.web.pop(p, None); s.lit.pop(p, None)
        return m
    def cut(s, m):
        for p in m: s.px.pop(p, None); s.web.pop(p, None); s.lit.pop(p, None)
    def cloth(s, m, dye, tone=1, line=None):
        """A piece of cloth over what is there; dye is five tones, or (x, y) -> five tones; line: its edge on what lies behind."""
        if line: s.put(near(m) & set(s.px), line)
        for p in m: s.px[p] = None; s.web[p] = [dye(*p) if callable(dye) else dye, tone, 0]; s.lit.pop(p, None)
        return m
    def tone(s, m, k, on=None):
        """The day's light on it: k is the tone itself."""
        for p in m:
            if p in s.web and (on is None or p in on): s.web[p][1] = k
    def fold(s, m, k=1, on=None):
        """A crease, a seam, a shadow of its own: k tones deeper, by day and by night."""
        for p in m:
            if p in s.web and (on is None or p in on): s.web[p][2] += k
    def stick(s, pts, a, b, c, dye, line=OUT):
        """A pole: lit on its upper left, dark on its lower right."""
        m = brush(pts, a, b, c); s.put(near(m) & set(s.px), line); s.put(m, dye[1])
        s.put({p for p in m if (p[0] + 1, p[1] + 1) not in m}, dye[2]); s.put({p for p in m if (p[0] - 1, p[1] - 1) not in m and (p[0] + 1, p[1] + 1) in m}, dye[0])
        return m
    def rows(s, x, y, text, pal, on=None, lit=None):
        """Pixels by hand, a letter a colour; lit: the letters' colours at night."""
        for j, r in enumerate(text):
            for i, ch in enumerate(r):
                p = (x + i, y + j)
                if ch not in pal or (on is not None and p not in on): continue
                s.put({p}, pal[ch])
                if lit and ch in lit: s.lit[p] = lit[ch]
    def shine(s, m, at, rings, dye):
        """What the lantern falls on (the room behind the door, a post, a sign): dye by rings round it, dark past the last."""
        for p in m:
            k = sum(math.hypot(p[0] + .5 - at[0], p[1] + .5 - at[1]) > r for r in rings)
            if k < len(dye): s.lit[p] = dye[k]
    def of(s, *dyes): return {p for p, c in s.px.items() if c in sum(dyes, [])}
    def lamp(s, at, rings, flat=1.0):
        """The lantern inside: the cloth shines by rings round it (their radii), its folds darker."""
        for p, (dye, _, f) in s.web.items():
            d = math.hypot(p[0] + .5 - at[0], (p[1] + .5 - at[1]) * flat); k = sum(d > r for r in rings) + max(0, f)
            if k < len(LAMP): s.lit[p] = warm(dye[1], k)
    def day(s):
        im = Image.new('RGBA', (N, N)); all_ = set(s.px)
        for p, c in s.bare.items(): im.putpixel(p, rgba(c))
        for p in near(all_):
            if 0 <= p[0] < N and 0 <= p[1] < N: im.putpixel(p, rgba(OUT))
        for p, c in s.px.items():
            if p in s.web: d, t, f = s.web[p]; c = d[max(0, min(4, t + f))]
            if 0 <= p[0] < N and 0 <= p[1] < N: im.putpixel(p, rgba(c))
        return im
    def night(s):
        im = Image.new('RGBA', (N, N))
        for p, c in s.lit.items(): im.putpixel(p, rgba(c))
        return im

# ---------------------------------------------------------------- dyes: five tones, light to dark
WHITE = ['fff6e0', 'f3dccb', 'd3b0b3', 'a58199', '6f5579']
PINK = ['f9bda4', 'ea9384', 'c26b75', '914b69', '5f3557']
RED = ['ea6450', 'd14447', 'a63048', '772647', '4f1d3d']
SACK = ['f8eabf', 'e4ca94', 'c2a176', '967660', '664b5b']
INK = ['6f8fb8', '56729f', '465a87', '3b456f', '2f3157']
BLUE = ['aab6ec', '808ed6', '6069b5', '484b8e', '363568']
PETAL = ['fff3bb', 'ffdb70', 'e2ac52', 'ab7c57', '6f5261']
WOOD = ['e4b577', 'bb8452', '8b5940', '603d40', '402941']
LEAF = ['cfe570', '8fc34c', '5c9443', '3d6846', '2c4644']
ROPE = ['f4e2b4', 'd0a96f', '997150', '6b4c4a', '45304a']
STEEL = ['f4f7f4', 'c5ceda', '8f99b2', '606486', '403c5a']
HIDE = ['e09564', 'bd6646', '964639', '6b323a', '442034']
TORN = ['fbe0b4', 'f2c594', 'b37458', '7f4a4a', '4f2c3d']
RAG = ['f27a60', 'd3483f', 'a32f40', '702341', '481b39']
IVORY = ['fff8dc', 'f0dfb3', 'd2b286', 'a07d69', '654a56']
IRONWOOD = ['8a8096', '5b5069', '3f344c', '2d2339', '20182b']
PELT = ['ecca86', 'c89d63', '9a7350', '6b4b46', '47323d']
MOSS = ['d6e06a', '9fbf45', '6a9240', '45693f', '2f4a40']
PINE = ['8fd06a', '55a552', '357c4e', '265a4b', '213f42']
BARK = ['c58f5e', '96643f', '6e4538', '4c2f36', '33213a']
STONE = ['cfcfc0', 'a3a49f', '7c7c84', '58566a', '3c384e']
CANVAS = ['dedad2', 'b7b2b3', '8d8793', '625c70', '443f55']
SOOT = ['5c3a45', '422c3d', '2f2032']
DARK = ['5a4060', '442f50', '30203f', '20152d', '170f22']

# ---------------------------------------------------------------- the forest's goblins
def goblin():
    t = Tent()
    # three crossed branches, one with its leaves still on; the long bough carries somebody's spoons
    t.stick([(29, 22), (29, 13), (27, 5)], 2.4, 2, 1.7, WOOD)
    t.stick([(25, 22), (30, 13.6), (35, 8.6)], 2.4, 2, 1.7, WOOD)
    t.rows(33, 4, ['...a', '.aab', 'abbc', 'bcc.'], dict(zip('abc', LEAF))); t.rows(35, 10, ['ab..', 'bbb.', '.bcc'], dict(zip('abc', LEAF)))
    for x, y in ((10, 13), (14, 16), (18, 14)): t.bare |= {p: OUT for p in box(x, 11, 1, y - 11)}
    spoon = ['.b.', '.b.', '.c.', 'abb', 'abc', '.c.']
    for x, y, dye in ((9, 13, STEEL), (13, 16, WOOD), (17, 14, STEEL)): t.rows(x, y, spoon, dict(zip('abc', dye)))
    t.stick([(30, 22), (22, 12), (9.6, 9.6)], 2.8, 2.6, 1.7, WOOD)
    # the tablecloth, on the left, in the light
    def check(x, y):
        j = y // 3; i = (x + 2 * j) // 3; j = (y - (i - 14) // 2) // 3
        return (WHITE, PINK, RED)[i % 2 + j % 2]
    table = t.cloth(fill((25, 19), (21, 26), (16.4, 33), (13, 39), (8.8, 44.4, 1), (13.4, 45), (19, 47, 1), (24, 47, 1), (28, 30), (29, 19)), check, 1)
    t.fold(brush([(27, 28), (23, 37), (20.4, 47)], 2, 2.4, 2.4), 1, table)
    # the flour sack, on the right
    sack = t.cloth(fill((28, 18), (26, 30), (28, 47, 1), (33, 46.6), (38.8, 44.4, 1), (36.6, 36), (34.4, 28), (31, 19)), SACK, 1, RED[4])
    t.tone(fill((35, 26), (36.4, 37), (37, 48), (42, 48), (40, 24)), 2, sack); t.tone(fill((36.6, 28), (36.9, 38), (37, 48), (42, 48), (40, 24)), 3, sack)
    # half of the mill's stamp, the rest behind the curtain
    t.rows(32, 32, ['ii...', '..i..', '.i.i.', 'i..i.', '.i..i', 'i...i', '.i.i.', 'i..i.', '..i..', 'ii...'], {'i': INK[1]})
    # the door
    hole = t.put(fill((26, 25, 1), (21.6, 36), (18.4, 47, 1), (29, 47, 1), (29.4, 38), (30, 25, 1)), DARK[3])
    t.put(fill((17, 47, 1), (20, 44.4), (25, 43), (29, 44), (30, 47, 1)), DARK[2], hole)
    t.fold(near(hole), 2, table)
    # who is in
    face = ['g.......g', 'gg.ggg.gg', '.ggggggg.', '.gekgkeg.', '.geegeeg.', '..ggggg..', '.ggggggg.']
    t.shine(hole, (25, 37), (4.2, 6.6, 9), ROOM)
    t.rows(20, 37, face, {'g': '41604a', 'e': 'ffe66b', 'k': DARK[4]}, hole, {'g': '45262c', 'e': 'fffbe2', 'k': '45262c'})
    # the curtain: a shawl round the top, and its other half at the door, tied back
    def flower(x, y):
        for cx, cy in ((25, 25), (28, 21), (31, 25), (29, 32), (29, 43)):
            if (x, y) == (cx, cy): return RED
            if abs(x - cx) + abs(y - cy) == 1: return PETAL
        return BLUE
    flap = t.cloth(fill((26.4, 27, 1), (28.4, 33), (27.8, 38.4), (26, 46.6, 1), (28.6, 47.2), (31.4, 46.6, 1), (30, 38.4), (31.4, 33), (32, 27, 1)), flower, 1, BLUE[4])
    t.fold(brush([(31, 27), (30.6, 33), (29.6, 38), (30.4, 47)], 1.4, 1.4, 1.4), 1, flap)
    t.rows(28, 38, ['aab', 'bb.'], {'a': ROPE[0], 'b': ROPE[1]})
    cap = t.cloth(fill((26, 17.4, 1), (23.4, 22), (20, 27.4, 1), (21.8, 28.6), (23.4, 27.4, 1), (25.4, 29), (27.6, 28, 1), (29.6, 29.4), (31.6, 27.8, 1), (33.4, 28.6), (35.4, 27, 1), (33, 22), (31, 17.4, 1)), flower, 1, BLUE[4])
    t.fold(moved(cap, 0, 1) | moved(cap, 0, 2), 1, table | sack | flap)
    t.tone(brush([(26, 18), (23.4, 23), (21, 28)], .8, 2.4, 2), 0, cap); t.tone(fill((30, 16), (31.4, 22), (32, 32), (42, 32), (38, 16)), 2, cap); t.tone(fill((31, 16), (33.6, 23), (34, 32), (42, 32), (38, 16)), 3, cap)
    t.fold(brush([(28, 18), (26, 23), (25.4, 28)], 1.4, 1.2, .8), 1, cap)
    t.fold(box(20, 17, 14, 2), 1, cap)
    # what holds it: a lashing, and stitches by somebody in a hurry
    t.rows(25, 16, ['.aabb.', 'abaabc', '.bbbc.'], dict(zip('abc', ROPE)))
    for a, b in (((21.5, 26), (20.5, 30)), ((23.5, 26.6), (23.8, 30)), ((32.6, 26), (33.4, 31)), ((35.6, 27), (35, 31))): t.put(stroke(a, b), ROPE[0])
    t.put(box(5, 44, 1, 3), WOOD[1]); t.bare |= {p: ROPE[2] for p in stroke((8.4, 42), (6, 44))}
    t.lamp((25, 38), (7.5, 12, 18, 25))
    t.info = {'flaps': [[26, 29, 6, 18], [8, 14, 13, 9]], 'lamp': [25, 37], 'smoke': None, 'door': [19, 27]}
    return t

# ---------------------------------------------------------------- the Ash Fields' orcs
def orc():
    t = Tent()
    # black poles through the smoke hole, iron on their tips
    for a, b, c in (((21, 23), (17.6, 17), (12.6, 12)), ((29, 23), (32, 17), (36, 11.6))): t.stick([a, b, c], 2.4, 2.4, 2, IRONWOOD)
    for x, y, r in ((10, 8, ['a...', 'ab..', '.bb.', '.bcc']), (35, 7, ['...a', '..ab', '.bbc', 'ccc.'])): t.rows(x, y, r, dict(zip('abc', STEEL)))
    # the horned standard
    t.stick([(22, 22), (21.6, 15), (22, 9)], 2, 2, 2, IRONWOOD)
    t.rows(15, 3, ['.a.........a.', 'ab.........ba', 'abc.......abc', '.abb.abb.bbc.', '..bcbabbcbc..', '...ccabbccc..', '.....kbk.....', '.....bbc.....', '.....cbc.....'], dict(zip('abcd', IVORY)) | {'k': DARK[4]})
    # the hide: a skirt pegged to the ground
    skirt = t.cloth(fill((15, 24), (12, 34), (9, 44.4, 1), (13, 46), (20, 47, 1), (35, 47, 1), (38.8, 44.2, 1), (37, 34), (34, 24)), HIDE, 1)
    t.tone(fill((19, 24), (19, 36), (19.6, 48), (42, 48), (42, 24)), 2, skirt); t.tone(fill((36, 24), (36.4, 47), (42, 47), (42, 24)), 3, skirt)
    # somebody ate a piece of the hem
    bite = (box(13, 40, 3, 1) | box(12, 41, 5, 2) | box(10, 43, 2, 1) | box(13, 43, 3, 1) | box(17, 43, 2, 1) | box(10, 44, 9, 3)) & skirt
    t.cloth(near(bite) & skirt, TORN, 0); t.put(bite, DARK[3])
    # the door, supper on its hook
    hole = t.put(fill((29.6, 28), (26, 31), (24.6, 37), (24.4, 47, 1), (34.6, 47, 1), (34.2, 37), (32.8, 31)), DARK[3])
    t.put(fill((22, 47, 1), (25, 44), (29.6, 42.8), (34, 44), (36, 47, 1)), DARK[2], hole)
    t.shine(hole, (29.4, 41), (4.2, 6.8, 9.4), ROOM)
    t.rows(26, 30, ['...k...', '...k...', '.aab...', 'aabbc..', 'abbbc..', 'abbcc..', '.bccw..', '....www', '....ww.'], {'k': STEEL[3], 'a': 'f0906a', 'b': 'c85c48', 'c': '8a3640', 'w': IVORY[0]}, hole,
        {'k': '7a3a30', 'a': 'a84a32', 'b': '8a3a30', 'c': '5c262e', 'w': 'c98452'})
    # a mantle over its shoulders, parted by the tusks
    mantle = t.cloth(fill((18.4, 20, 1), (14, 25), (9.4, 31, 1), (11.4, 31), (12.6, 33.4, 1), (15, 31.4), (17, 33.6, 1), (19.6, 31), (21.4, 32, 1), (24, 28), (29.6, 25), (34.4, 28.4), (35.4, 33, 1), (36.8, 31.6), (38.8, 32.6, 1), (36, 26), (32, 20, 1), (25, 18.6)), HIDE, 1, HIDE[4])
    t.tone(brush([(17.6, 22), (14.6, 26.6), (11.4, 30)], 1.6, 3, 2), 0, mantle); t.tone(fill((27, 17), (31.6, 25), (33, 36), (42, 36), (40, 17)), 2, mantle); t.tone(fill((32, 19), (35.4, 27), (36.6, 36), (42, 36), (40, 19)), 3, mantle)
    t.fold(moved(mantle, 0, 1) | moved(mantle, 0, 2), 1, skirt)
    t.fold(brush([(20.6, 24), (19, 28), (18, 33)], .8, 1.8, .8), 1, mantle)
    # soot, blown down its shoulders from the smoke hole
    for pts, w in (([(19, 20), (24, 20), (32, 20)], 3.4), ([(19, 21), (17, 24), (15.4, 27.4)], 3), ([(24, 21), (22.6, 24), (22, 27)], 2.6), ([(31, 21), (33, 24), (34.6, 28)], 3)):
        t.put(brush(pts, w, w * .8, .6 if pts[2][1] > 21 else w), SOOT[1], mantle)
    t.put(oval(25, 20, 5.6, 1.5) & mantle, DARK[4])
    t.fold(near(bite), 1, skirt); t.lamp((29, 40), (9, 14, 20, 26)); t.shine(bite, (18, 46), (4, 7), ROOM)
    # the rag, down over the smoke hole's lip
    wave = lambda m: {(x + (y in (15, 16, 17)), y) for x, y in m}
    rag = t.cloth(wave(box(24, 12, 5, 7) | {(24, 19), (25, 19), (27, 19), (28, 19), (25, 20), (28, 20), (28, 21)}), RAG, 1, OUT)
    t.tone(wave(box(24, 12, 1, 9)), 0); t.fold(wave(box(26, 13, 1, 6) | box(28, 12, 1, 11)), 1); t.put(box(24, 12, 5, 1), IVORY[2])
    # the tusks, crossed over the door
    for s, pts in ((-1, [(36, 47.4), (36.8, 39.6), (35.2, 33), (31.2, 28.6), (25, 23.4)]), (1, [(22.2, 47.4), (21.6, 39.6), (23.4, 33), (27.6, 29), (34, 24.4)])):
        m = brush(pts, 4.4, 3, 1) & box(0, 0, N, 47); t.put(near(m) & set(t.px), OUT); t.put(m, IVORY[1])
        t.put({p for p in m if (p[0] - 1, p[1]) not in m or (p[0], p[1] - 1) not in m}, IVORY[0]); t.put({p for p in m if (p[0] + 1, p[1]) not in m or (p[0], p[1] + 1) not in m and p[1] < 46}, IVORY[2])
        t.lit |= {p: 'e79a55' for p in m if p[1] > 31 and (p[0] + s, p[1]) not in m}
    # the note about it
    t.rows(12, 34, ['aanb', 'iiib', 'aaab', 'iiab', 'abbb'], {'a': 'fff3d4', 'b': 'e2c795', 'i': 'a5876f', 'n': STEEL[3]})
    t.info = {'flaps': [[24, 13, 6, 9]], 'lamp': [29, 40], 'smoke': [22, 19], 'door': [25, 34]}
    return t

# ---------------------------------------------------------------- the Deepwood's trolls
def boulder(t, m, top):
    """A stone lit from the upper left; top: where its face turns up to the sky."""
    t.put(near(m) & set(t.px), OUT); t.put(m, STONE[2]); t.put(m & top, STONE[1])
    t.put({p for p in m if (p[0] - 1, p[1]) not in m or (p[0], p[1] - 1) not in m} & top, STONE[0])
    t.put({p for p in m if not {(p[0] + 1, p[1]), (p[0] + 2, p[1] + 1), (p[0], p[1] + 2)} <= m}, STONE[3])

def green(t, pts, a, b, c, dye=PINE):
    """A frond of fern or a bough of needles, notched on its under side."""
    m = brush(pts, a, b, c); m -= {p for p in m if (p[0], p[1] + 1) not in m and (p[0] + p[1]) % 2 and (p[0], p[1] - 1) in m}
    t.put(near(m) & set(t.px), dye[4]); t.put(m, dye[2]); t.put({p for p in m if (p[0], p[1] + 1) in m}, dye[1]); t.put({p for p in m if (p[0], p[1] - 1) not in m and (p[0], p[1] + 1) in m}, dye[0])

def moss(t, m, on):
    m = m & on; t.put(m, MOSS[1]); t.put({p for p in m if (p[0], p[1] - 1) not in m}, MOSS[0])
    t.put({p for p in m if (p[0], p[1] + 1) not in m}, MOSS[2]); t.fold({(x, y + 1) for x, y in m}, 1, on)

def troll():
    t = Tent()
    # a young pine torn up whole and laid across two boulders: its roots low on the left, its green high on the right
    for pts in ([(15, 21), (11.6, 17), (13, 10.6)], [(14, 22), (11, 20.4), (10, 15.6)]): t.stick(pts, 4, 2.4, 1, BARK)
    t.stick([(13, 23.2), (24, 15.4), (36, 7.6)], 6.6, 6.4, 3.6, BARK)
    for pts, w in (([(30, 12), (34, 14.6), (38, 14.4)], 4.6), ([(31, 9), (35, 11), (38.4, 9.4)], 4.6), ([(32, 7.4), (35.4, 7.6), (38, 5.6)], 4), ([(33, 7), (35, 5), (36.8, 3.2)], 3)): green(t, pts, w * .8, w, .8)
    # the dark under it, that could hold a cow
    hole = t.put(fill((13, 25, 1), (34, 20, 1), (33, 47, 1), (13, 47, 1)), DARK[3]); t.put(fill((13, 47, 1), (15, 43.6), (23.5, 42), (32, 43.6), (33, 47, 1)), DARK[2], hole)
    # the boulders
    boulder(t, fill((8.8, 41), (9.4, 34), (13.4, 32), (17, 35.6), (18.4, 42), (17.8, 47, 1), (9.2, 47, 1)), fill((6, 28), (16, 28), (14, 38), (12, 46), (6, 46)))
    boulder(t, fill((31.4, 47, 1), (30.8, 42), (32, 35), (33.4, 29), (36, 27), (38.6, 32), (38.8, 40), (38.2, 47, 1)), fill((28, 20), (37, 20), (34.6, 31), (33.6, 44), (28, 46)))
    hole = {p for p in hole if t.px[p] in DARK}
    # the hide thrown over, shaggy, a fringe of it in the doorway
    m = fill((15.4, 20.6, 1), (19.8, 17.4), (25, 13.6), (30.8, 9, 1), (33.6, 15), (36.8, 22), (38.8, 30), (38.8, 36.4, 1), (36.6, 34), (34.8, 38.6, 1), (32.8, 34), (31.8, 29), (29.4, 24.6), (24.8, 23), (20.4, 25), (18, 30), (16.6, 35), (14.8, 39, 1), (12.6, 35), (11, 37.6, 1), (10.4, 34.4), (8.9, 36, 1), (9.2, 32), (12, 26))
    for x, l in ((19, 3), (21, 2), (23, 3), (26, 2), (28, 3), (30, 2), (17, 2)):
        y = max(q for p, q in m if p == x and (x, q + 1) in hole); m |= box(x, y + 1, 1, l) | box(x + 1, y + 1, 1, l - 1)
    hide = t.cloth(m, PELT, 1, PELT[4])
    t.tone(fill((12, 20), (30, 7), (32, 12), (31, 18), (22, 21.6), (17, 26), (14.4, 34), (9, 42), (8, 28)), 0, hide)
    t.tone(fill((33, 10), (34.6, 20), (35, 42), (42, 42), (42, 8)), 2, hide); t.tone(fill((36.4, 16), (37.4, 26), (37.6, 42), (42, 42), (42, 10)), 3, hide)
    t.fold(brush([(19.6, 24), (17.6, 29), (15.4, 36)], .6, 1.8, 1), 1, hide); t.fold(brush([(31.6, 18), (32.6, 24), (34, 31)], .6, 1.8, .8), 1, hide)
    t.fold({p for p in hide if (p[0], p[1] + 1) in hole or (p[0], p[1] + 2) in hole}, 1)
    for x, y in ((26, 14), (29, 12), (23, 17), (27, 18), (13, 27), (11, 31), (30, 20)): t.fold({(x, y), (x, y + 1), (x + 1, y + 1), (x + 1, y + 2)}, 1, hide)
    # moss and a fern have made it theirs
    moss(t, fill((14, 20.6), (18, 17), (23, 13), (24, 15), (23, 18.6, 1), (21.6, 17.6), (20.4, 22, 1), (19, 20), (17.4, 24.6, 1), (16, 23), (14, 26, 1), (13, 24)), hide)
    moss(t, fill((33.4, 15), (36.6, 20), (38, 23), (36.6, 24.4), (36, 27, 1), (35, 23), (33, 21, 1)), hide)
    t.rows(16, 8, ['.aa.......aa.', 'a.bb..a..bb.a', 'b..bb.a.bb..b', '....bbabb....', '....cbbbc....', '.....cbc.....', '......c......'], dict(zip('abc', PINE)))
    # a bed as wide as the room, and a lantern, small in a room like that
    bed = fill((17, 47, 1), (18, 42), (21, 40.6), (26, 39), (30, 40.4), (32, 43), (32, 47, 1)) & hole; pillow = fill((18, 40), (20, 38.6), (22.6, 40), (22.4, 42.6), (18.4, 43)) & hole
    t.shine(hole, (25, 33), (4, 7.6, 12), ROOM)
    t.put(bed, '3d3459'); t.put({p for p in bed if (p[0], p[1] - 1) not in bed}, '5d5380'); t.put({p for p in bed if p[0] in (25, 28)}, '4d446c'); t.put(pillow, '8d8198'); t.put({p for p in pillow if (p[0], p[1] + 1) not in pillow}, '5f5474')
    t.lit |= {p: '74383a' for p in bed} | {p: 'e58f4a' for p in bed if (p[0], p[1] - 1) not in bed} | {p: 'ffd078' for p in pillow} | {p: 'b8693f' for p in pillow if (p[0], p[1] + 1) not in pillow}
    t.rows(24, 26, ['.k.', '.k.', '.k.', '.i.', 'iii', 'gge', 'gee', 'gee', 'iii'], {'k': DARK[0], 'i': '7c6a78', 'g': 'f0dc9c', 'e': 'c4a468'}, hole, {'k': '8a4a34', 'i': '8a4a34', 'g': 'fffff0', 'e': 'fff6c4'})
    t.lamp((25, 33), (0, 0, 10.6, 14.6, 19)); t.lit |= {(x, y): c for x, y in set(t.px) - set(t.web) - hole for d, c in ((1, 'd08a52'), (2, '8d5547')) if y > 34 and ((x + d, y) in hole or (x - d, y) in hole) and t.px[x, y] in STONE}
    # its bedtime storybook, very small and much loved
    t.rows(33, 29, ['..s..', '.s.s.', 'cbbb.', 'cmbmp', 'cmmmp', 'cbmbp', 'cbbbp', '.pppp', '..r..', '..r..'], {'s': ROPE[1], 'b': '6db1e2', 'c': '3f74b0', 'm': 'ffe07c', 'p': 'fff3d4', 'r': RAG[1]},
        lit={'b': '4f77a4', 'c': '39507f', 'm': 'f0c169', 'p': 'd8b487', 'r': 'a5433e'})
    # mushrooms at its foot
    red = {'a': 'f58a63', 'b': 'd8473f', 'c': '98304a', 'w': 'fff3dc', 's': 'e8d2b0', 't': 'b3937f'}
    t.rows(33, 41, ['.aab..', 'abwbbc', 'bwbbbc', '..sst.', '..sst.', '..sst.'], red); t.rows(3, 44, ['.abb.', 'awbbc', '..s..'], red); t.rows(8, 43, ['.aab.', 'abwbc', '..st.', '..st.'], red); t.rows(40, 44, ['.ab.', 'awbc', '.st.'], red)
    t.info = {'flaps': [[33, 29, 5, 10]], 'lamp': [25, 32], 'smoke': None, 'door': [18, 30]}
    return t

# ---------------------------------------------------------------- Blackiron's goblins
def goblin_mine():
    t = Tent(); lamp = (24.5, 34.4)
    # the walls, and the door
    walls = t.cloth(fill((12, 24, 1), (36, 24, 1), (36, 34), (37.6, 47, 1), (10.4, 47, 1), (12, 34)), CANVAS, 1)
    t.tone({p for p in walls if (p[0] - 2, p[1]) not in walls}, 0); t.tone(box(33, 20, 9, 28), 3, walls); t.fold(box(8, 28, 32, 4), 1, walls)
    hole = t.put(fill((17, 27, 1), (31, 27, 1), (32, 47, 1), (16, 47, 1)), DARK[3]); t.put(fill((15, 47, 1), (18, 44), (24, 43), (30, 44), (33, 47, 1)), DARK[2], hole)
    t.shine(hole, lamp, (4.4, 7.6, 11), ROOM)
    # the door's canvas, tied back to its prop
    flap = t.cloth(fill((25, 27, 1), (28, 32), (29.4, 38), (27.6, 46.6, 1), (30, 47), (33, 46.6, 1), (33, 27, 1)), CANVAS, 1, CANVAS[4])
    t.fold(brush([(31, 28), (31, 33), (31.2, 38), (31, 47)], 2, 2.2, 1.8), 1, flap)
    # two pit props
    for pts in ([(17, 28), (16.8, 36), (16.4, 47.6)], [(33.4, 28), (33.6, 36), (34, 47.6)]): t.stick(pts, 4, 4, 4, WOOD)
    t.rows(29, 37, ['aaabbb', '.bbbcc'], {'a': ROPE[0], 'b': ROPE[1], 'c': ROPE[2]})
    gable = t.cloth(fill((24, 11, 1), (38, 26, 1), (10, 26, 1)), CANVAS, 2); t.tone(box(25, 8, 16, 20), 3, gable)
    # the roof, a slope to either side of its ridge
    right = t.cloth(fill((24, 4.4, 1), (29.4, 10.6), (38.9, 15.6, 1), (38.9, 21, 1), (35.4, 21, 1), (30, 17.4), (24, 12.4, 1)), CANVAS, 2, CANVAS[4])
    left = t.cloth(fill((24.4, 4.4, 1), (18.6, 10.6), (8.8, 15.6, 1), (8.8, 20, 1), (12.6, 20, 1), (18, 17.4), (24.4, 12.4, 1)), CANVAS, 1, CANVAS[4])
    t.tone(fill((25, 3), (24, 8), (18, 13), (8, 19), (6, 14)), 0, left); t.tone(fill((33.6, 10), (33, 18), (35, 30), (42, 30), (42, 10)), 3, right)
    t.fold(brush([(28, 9), (27.6, 13), (28.6, 17)], .6, 1.6, 1), 1, right)
    # the crossbeam, and a sign along it, very neat but for one word
    t.stick([(14.4, 25.6), (24, 26), (34.4, 25.6)], 6.4, 6.4, 6.4, WOOD)
    sign = box(11, 20, 27, 7); t.put(near(sign) & set(t.px), OUT); t.put(sign, 'ecd6a2'); t.put(box(11, 26, 27, 1), 'c9a572')
    t.lamp(lamp, (6, 11, 16, 22)); t.shine(sign | t.of(WOOD, ROPE), lamp, (9.6, 12, 15), GLINT)
    t.rows(12, 21, ['k.k.kk...k...k.k.k..k.kkk', 'rrrrrrr..kk.kk.k.kk.k.k..', '.kk.k.k..k.k.k.k.k.kk.kk.', 'rrrrrrr..k...k.k.k..k.k..', 'k.k.kk...k...k.k.k..k.kkk'], {'k': '4a3549', 'r': 'b8423f'})
    # coal, by the hand: somebody has been up there
    hand = ['..a.a.', 'a.a.a.', 'aaaaa.', '.aaaaa', '.aaa..']
    for x, y in ((17, 10), (9, 15)): t.rows(x, y, hand, {'a': SOOT[1]}, left)
    # the miner's lantern
    t.rows(22, 29, ['..k..', '.k.k.', '.iii.', 'iiiii', 'igggi', 'igeei', 'igeei', 'iiiii'], {'k': STEEL[2], 'i': STEEL[3], 'g': 'fff0b4', 'e': 'e2b95e'},
        lit={'g': 'fffff2', 'e': 'fff3b0', 'i': '7d4636', 'k': '7d4636'})
    # a pickaxe, put down for a minute
    haft = t.stick([(10.4, 47), (12.8, 42), (15.4, 36)], 2, 2, 2, [WOOD[2], WOOD[2], WOOD[3]]); head = t.stick([(10.6, 35.4), (16.4, 34.8), (20.6, 40)], 1, 2.8, 1, STEEL)
    t.shine(head | haft, lamp, (5, 7.6, 10.6), GLINT); t.fold(box(10, 32, 4, 9), 2, walls)
    # coal
    coal = dict(zip('abcd', ('8a8399', '554e66', '383148', '282136')))
    t.rows(35, 43, ['.aab.', 'abbbc', 'bbccd', 'bccdd'], coal); t.rows(40, 45, ['ab.', 'bcd'], coal)
    # its ropes, from the eaves to their pegs
    for a, b in (((7.4, 21), (4, 44)), ((40, 21), (43, 43))): t.bare |= {p: ROPE[2] for p in stroke(a, b)}
    t.put(box(3, 44, 1, 3), WOOD[1])
    t.info = {'flaps': [[27, 39, 4, 8]], 'lamp': [24, 34], 'smoke': None, 'door': [19, 30]}
    return t

# ---------------------------------------------------------------- the four
TENTS = {'goblin': (goblin,), 'orc': (orc,), 'troll': (troll,), 'goblin_mine': (goblin_mine,)}

def check(name, day, lit, info):
    """The brief's rules, on the finished pictures."""
    solid = lambda im: {(x, y) for x in range(N) for y in range(N) if im.getpixel((x, y))[3]}
    d, l = solid(day), solid(lit); x0, x1 = info['door']
    assert all(set(im.getchannel('A').getdata()) <= {0, 255} for im in (day, lit)), name + ': a half-clear pixel'
    assert l <= d, name + ': light outside the tent'
    assert any(y == N - 1 for _, y in d) and min(y for _, y in d) > 0, name + ': off its ground line, or flush with the top'
    assert all(8 <= x <= 39 or 1 <= x <= 46 and (y >= N - 5 or day.getpixel((x, y)) == rgba(ROPE[2])) for x, y in d), name + ': wider than its two cells'  # but for a guy rope
    assert len(info['flaps']) <= 2 and all(0 <= x and 0 <= y and x + w <= N and y + h <= N for x, y, w, h in info['flaps']), name + ': a flap off the canvas'
    assert 8 <= x0 < x1 <= 39 and all(p is None or tuple(p) in d for p in (info['lamp'], info['smoke'])), name + ': a door or a lamp off the tent'

if __name__ == '__main__':
    out = os.path.join(HERE, 'out'); os.makedirs(out, exist_ok=True); made, lines = {}, {}
    for name, (draw, *_) in TENTS.items():
        t = draw(); made[name] = t.day(), t.night(); lines[name] = t.info; check(name, *made[name], t.info)
        made[name][0].save(os.path.join(out, name + '.png')); made[name][1].save(os.path.join(out, name + '_lit.png'))
    with open(os.path.join(out, 'wild.json'), 'w') as f: f.write('{\n' + ',\n'.join('  "%s": %s' % (n, json.dumps(v)) for n, v in lines.items()) + '\n}\n')
