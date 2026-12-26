"""What stands, hangs and lies under the ground: what every place has in its own matter, then each place's own."""
from things_shapes import *
from dungeon_rock import ellipse, noise

IRON = {'i': C('stone', 2), 'I': C('stone', 4), 'j': C('stone', 1), 'J': C('stone', 0), 'k': INK}


def framed(cel):
    """One empty pixel all round."""
    for a in (cel.c, cel.glow):
        a[[0, -1]] = -1; a[:, [0, -1]] = -1
    return cel


def stand(cel, cells=(1, 1), foot=None, bed=None, **more):
    """A thing that stands: its outline, one empty pixel round it, its foot on the edge under its last row.
    `bed`: a mask, the sand or snow it rises out of, which takes no line."""
    ys, xs = np.nonzero(cel.a)
    x0, x1, y0, y1 = xs.min(), xs.max(), ys.min(), ys.max()
    out = Cel(int(x1 - x0) + 5, int(y1 - y0) + 5)
    out.c[2:-2, 2:-2], out.glow[2:-2, 2:-2] = cel.c[y0:y1 + 1, x0:x1 + 1], cel.glow[y0:y1 + 1, x0:x1 + 1]
    soft = np.zeros_like(out.a) if bed is None else np.pad(bed[y0:y1 + 1, x0:x1 + 1], 2) & out.a
    out.c = np.where(grow(out.a & ~soft) & ~out.a, INK, out.c)
    more = {k: [int(v[0] + 2 - x0), int(v[1] + 2 - y0)] for k, v in more.items()}
    return out, dict({'foot': [int((cel.w // 2 if foot is None else foot) + 2 - x0), out.h - 1], 'cells': list(cells), 'lies': 'stand'}, **more)


def hung(cel, line=True, **more):
    """A thing on a wall's face, drawn on the face's own canvas."""
    if line:
        cel.outline()
    return framed(cel), dict({'foot': [cel.w // 2, cel.h - 1], 'cells': [0, 0], 'lies': 'face'}, **more)


def laid(cel, **more):
    return framed(cel), dict({'foot': [cel.w // 2, cel.h - 1], 'cells': [0, 0], 'lies': 'floor'}, **more)


def fire(c, x, y, frame, high=10, wide=3.2, ramp='flame'):
    """A flame standing on (x, y), one of six: it leans, stretches and never goes out."""
    lean = np.sin(frame * np.pi / 3)
    tall = high + (0, 1, 2, 0, -1, 1)[frame]
    for j in range(tall):
        f = j / tall
        half = wide * np.sqrt(np.sin(np.pi * min(1, .22 + .78 * (1 - f) ** 1.25)))
        half = max(.4, half * (1.06 if f < .5 else 1))
        mid = x + lean * 1.9 * f * f + .5 * np.sin(f * 5 + frame * np.pi / 3) * f
        for i in range(int(np.ceil(mid - half)), int(np.floor(mid + half)) + 1):
            q = abs(i - mid) / half + f * .55
            t = 4 if q < .42 and f < .55 else 3 if q < .85 else 2 if q < 1.25 else 1
            c.dot(i, y - j, C(ramp, t))
            c.glow[y - j, i] = C(ramp, t)


def rocky(cx, cy, rx, ry, w, h, ramp, seed, tones=(5, 4, 3, 2, 1), square=2.4):
    """A boulder: one big form cut in planes, its top in the light."""
    c, yy, xx = canvas(w, h)
    dx, dy = (xx - cx) / rx, (yy - cy) / ry
    lump = .10 * np.sin(np.arctan2(dy, dx) * 3 + seed) + .06 * np.sin(np.arctan2(dy, dx) * 5 + seed * 2)
    m = np.abs(dx) ** square + np.abs(dy) ** square <= (1 - lump) ** square
    m &= yy <= h - 2
    n = noise(h, w, 3, seed) - .5
    light = -.45 * dx - .78 * dy + n * .35
    c.fill(m, ramp, np.select([light > .72, light > .34, light > -.12, light > -.55], tones[:4], tones[4]))
    return c, m, xx, yy


# ---- what every place has


def stair_down(ramp, lip=3, trim=None, step=None):
    """Steps that go away from us into the dark: each lower, narrower and darker than the last."""
    c, yy, xx = canvas(34, 34)
    c.rect(1, 1, 32, 32, C(ramp, lip))
    c.rect(1, 1, 32, 1, C(ramp, lip + 1)); c.rect(1, 1, 1, 32, C(ramp, lip + 1))
    c.rect(32, 2, 32, 32, C(ramp, lip - 2))
    for k, x in enumerate((9, 17, 26)):
        c.rect(x, 1, x, 4, C(ramp, lip - 2))
    for y in (8, 16, 24):
        c.rect(1, y, 4, y, C(ramp, lip - 2)); c.rect(29, y + 2, 32, y + 2, C(ramp, lip - 2))
    c.rect(5, 5, 28, 32, INK)
    y = 32
    for k, tall in enumerate((6, 5, 5, 4, 4)):
        a, b, t = 5 + k, 28 - k, 4 - k
        code = lambda q: C(step or ramp, q) if q >= 0 else C('ink', 0)
        c.rect(a, y - tall + 1, b, y, code(t - 1))
        c.rect(a, y - tall + 1, b, y - tall + 2, code(t))
        c.rect(a, y, b, y, code(t - 3))
        c.rect(b - 3, y - tall + 1, b, y - 1, code(t - 2))
        y -= tall
    if trim:
        c.rect(3, 3, 30, 3, C(*trim)); c.rect(3, 3, 3, 32, C(*trim)); c.rect(30, 3, 30, 32, C(trim[0], trim[1] - 1))
    return c, {'foot': [17, 33], 'cells': [2, 2], 'lies': 'stand', 'cell': [1, 1]}


def stair_up(ramp, lip=3, trim=None, step=None):
    """Steps that climb away from us to a doorway with the day in it: the way out, seen from across a dark room."""
    c, yy, xx = canvas(34, 52)
    ax = np.abs(xx - 16.5)
    arch = ((ax / 9.6) ** 2 + ((yy - 14) / 9.) ** 2 <= 1) | ((ax < 9.6) & (yy >= 14) & (yy < 28))
    wall = ((ax / 15.) ** 2.4 + (np.abs(yy - 15) / 13.) ** 2.4 <= 1) | ((ax < 15) & (yy >= 15) & (yy <= 50))
    ang = np.arctan2(15 - yy, xx - 16.5)
    joint = ((np.floor(ang * 2.2 + .5) != np.floor(np.roll(ang, 1, 1) * 2.2 + .5)) & (yy < 16)) | ((yy >= 16) & (yy % 7 == 2))
    c.fill(wall, ramp, np.where(joint, lip - 2, np.where((ax > 12.4) & (xx < 16) | (yy < 5), lip + 1, np.where((xx > 26), lip - 1, lip))))
    c.fill(wall & grow(arch) & ~arch, ramp, lip - 2)
    far = np.hypot((xx - 16.5) * 1.05, yy - 24)
    c.fill(arch, 'blue', np.select([far < 8, far < 13], [4, 3], 2))
    c.glow = np.where(arch, c.c, c.glow)
    y = 50
    for k, tall in enumerate((5, 5, 5, 4, 4)):  # nearest first: each step up is a little nearer to the day
        t = (1, 2, 2, 3, 3)[k]
        c.rect(5, y - tall + 1, 28, y, C(step or ramp, t))
        c.rect(5, y - tall + 1, 28, y - tall + 2, C(step or ramp, t + 2))
        c.rect(5, y, 28, y, C(step or ramp, max(0, t - 2)))
        c.rect(25, y - tall + 1, 28, y - 1, C(step or ramp, t))
        y -= tall
    c.rect(7, y, 26, y, C('blue', 4)); c.glow[y, 7:27] = C('blue', 4)
    if trim:
        c.fill(wall & grow(grow(arch)) & ~arch & (yy < 28), *trim)
    c.outline()
    return framed(c), {'foot': [17, 51], 'cells': [2, 2], 'lies': 'stand'}


def gate(ramp, shut, bar=('stone', 2), lock=('flame', 2), lip=3):
    """An arch one cell wide in the rock; its bars let down, or drawn up into it."""
    c, yy, xx = canvas(30, 38)
    hole = ellipse(38, 30, 14.5, 14, 8.6, 9) | ((np.abs(xx - 14.5) < 8.7) & (yy >= 14) & (yy <= 36))
    frame = (ellipse(38, 30, 14.5, 14, 13.4, 13) | ((np.abs(xx - 14.5) < 13) & (yy >= 14) & (yy <= 36))) & ~hole
    ang = np.arctan2(14 - yy, xx - 14.5)
    joint = (np.floor(ang * 2.2 + .5) != np.floor(np.roll(ang, 1, 1) * 2.2 + .5)) & (yy < 15)
    c.fill(frame, ramp, np.where(joint | ((yy >= 16) & (yy % 7 == 1)), lip - 2, np.where((xx < 5) | (yy < 6), lip + 1, np.where(xx > 24, lip - 1, lip))))
    c.fill(hole, 'ink', 0)
    r, t = bar
    for x in (8, 12, 16, 20):
        y0, y1 = (6, 36) if shut else (5, 10)
        for y in range(y0, y1 + 1):
            if hole[y, x]:
                c.dot(x, y, C(r, t + 1)); c.dot(x + 1, y, C(r, t - 1)) if hole[y, x + 1] else None
        if not shut:
            c.dot(x, y1 + 1, C(r, t + 2))
    for y in (15, 28) if shut else (7,):
        for x in range(6, 24):
            if hole[y, x]:
                c.dot(x, y, C(r, t + 2)); c.dot(x, y + 1, C(r, t - 1))
    if shut:
        c.rect(13, 20, 17, 24, C(*lock)); c.rect(13, 20, 17, 20, C(lock[0], lock[1] + 1)); c.rect(15, 22, 15, 23, INK)
    return stand(c, cells=(1, 1) if shut else (0, 0))


def chest(wood, band, is_open, tones=3, inside=('flame', 3)):
    """A chest of the place: `wood` and `band` its matters."""
    c, yy, xx = canvas(22, 28 if is_open else 22)
    y = c.h - 2
    B = lambda t: C(band, t)
    body = 9
    if is_open:  # the lid thrown back, what it hid shining
        c.rect(3, y - 23, 18, y - 9, C(wood, tones - 2)); c.rect(3, y - 23, 18, y - 22, B(4)); c.rect(4, y - 21, 17, y - 11, C(wood, 0))
        for x in (3, 18):
            c.rect(x, y - 23, x, y - 9, B(3))
        c.rect(2, y - 11, 19, y - 8, INK)
        for i, x in enumerate(range(4, 18, 2)):
            t = (2, 3, 2, 4, 3, 2, 3)[i]
            for px, py, q in ((x, y - 9, t), (x + 1, y - 9, t - 1), (x, y - 10 - i % 2, min(4, t + 1))):
                c.dot(px, py, C(inside[0], q)); c.glow[py, px] = C(inside[0], q)
    else:
        for j in range(8):  # the lid, a little domed
            a = 2 if j else 3
            t = (tones + 2, tones + 1, tones + 1, tones, tones, tones - 1, tones - 1, tones - 2)[j]
            c.rect(a, y - 17 + j, 21 - a, y - 17 + j, C(wood, t))
        c.rect(3, y - 17, 18, y - 17, B(5)); c.rect(2, y - 10, 19, y - 9, B(3)); c.rect(2, y - 10, 19, y - 10, B(4)); c.rect(2, y - 9, 19, y - 9, B(1))
    c.rect(2, y - 8, 19, y, C(wood, tones)); c.rect(2, y - 8, 19, y - 8, C(wood, tones - 2)); c.rect(2, y - 4, 19, y - 4, C(wood, tones - 1)); c.rect(2, y - 3, 19, y - 3, C(wood, tones + 1))
    c.rect(2, y, 19, y, B(1)); c.rect(2, y - 1, 19, y - 1, B(3))
    for x, t in ((2, 4), (6, 4), (14, 3), (18, 3)):
        top = y - 8 if is_open else y - 16
        c.rect(x, top, x, y, B(t)); c.rect(x + 1, top, x + 1, y, B(t - 2))
    c.rect(9, y - 11 if not is_open else y - 8, 12, y - 5, B(3)); c.rect(9, y - 11 if not is_open else y - 8, 12, y - 11 if not is_open else y - 8, B(5)); c.rect(10, y - 8, 11, y - 7, INK)
    return stand(c)


def barrel(wood=T, tones=0, hoop=S):
    c, yy, xx = canvas(20, 24)
    drum(c, 9.5, 4, 22, 6.2, 1.8, hoops=(7, 8, 17, 18), ramp=wood, lift=tones)
    top = ellipse(24, 20, 9.5, 4, 6.6, 2.4)
    c.fill(top, wood, np.where(xx + yy < 12, 4 + tones, 3 + tones)); c.fill(ellipse(24, 20, 9.5, 4, 4.6, 1.4), wood, 1 + tones)
    c.fill(ellipse(24, 20, 9.5, 4.4, 4.2, 1.1), wood, 2 + tones)
    return stand(c)


def crate(wood=T, tones=0):
    c, yy, xx = canvas(20, 22)
    c.rect(2, 3, 17, 20, C(wood, 2 + tones))
    c.rect(2, 3, 17, 7, C(wood, 4 + tones)); c.rect(3, 5, 16, 5, C(wood, 3 + tones)); c.rect(2, 7, 17, 7, C(wood, 1 + tones))  # its lid, from above
    for k in range(3):
        plank(c, 4, 9 + k * 4, 15, 12 + k * 4, 3 + tones - (k == 1), wood)
    for i in range(10):  # the brace
        c.dot(5 + i, 19 - i, C(wood, 4 + tones)); c.dot(6 + i, 19 - i, C(wood, 2 + tones)); c.dot(6 + i, 20 - i, C(wood, 1 + tones))
    post(c, 2, 8, 20, (4 + tones, 3 + tones, 1 + tones), wood); post(c, 15, 8, 20, (4 + tones, 3 + tones, 1 + tones), wood)
    c.rect(2, 8, 17, 8, C(wood, 4 + tones)); c.rect(2, 20, 17, 20, C(wood, 1 + tones))
    return stand(c)


def torch(frame, cuff=S, flame='flame'):
    """A torch in an iron cuff, on a wall."""
    c, yy, xx = canvas(18, 34)
    post(c, 7, 15, 25, (4, 3, 1))
    c.rect(6, 13, 11, 15, C(cuff, 2)); c.rect(6, 13, 11, 13, C(cuff, 4)); c.rect(10, 14, 11, 15, C(cuff, 1))
    c.rect(5, 20, 11, 21, C(cuff, 1)); c.rect(5, 20, 8, 20, C(cuff, 3)); c.rect(7, 26, 8, 26, C(cuff, 1))
    c.outline()
    fire(c, 8.5, 13, frame, 9, 3.3, flame)
    return framed(c)


# ---- the sea cave

BRASS = {'g': C('crown', 3), 'G': C('crown', 5), 'd': C('crown', 2), 'D': C('crown', 1), 'k': INK, 'i': C('stone', 2), 'I': C('stone', 4), 'j': C('stone', 1)}
SHIP_LAMP = '''
...jIIj....
..jk..kj...
..j...jj...
...ggd.....
..gGgdD....
.gGggddD...
.kkkkkkk...
.g.....D...
.g.....D...
.g.....D...
.g.....D...
.g.....D...
.kkkkkkk...
.gGggddD...
..dddDD....'''.split()
PANES = [['34443', '34443', '24442', '23432', '12321'], ['23443', '34443', '34442', '23432', '12321'], ['23432', '34443', '34443', '23442', '12321'],
         ['34432', '34443', '24443', '23432', '12321'], ['23432', '24443', '34443', '24432', '12321'], ['23443', '34443', '34443', '23432', '12321']]


def sea_lamp(frame):
    """A ship's lantern, its brass gone green on one side; the ship did not need it any more."""
    c = Cel(18, 34)
    c.map(4, 3, SHIP_LAMP, BRASS)
    c.rect(1, 4, 6, 4, C('timber', 3)); c.rect(1, 5, 6, 5, C('timber', 1)); c.dot(1, 4, C('timber', 5))
    for j, row in enumerate(PANES[frame]):
        for i, ch in enumerate(row):
            t = int(ch)
            c.dot(6 + i, 10 + j, C('flame', max(2, t))); c.glow[10 + j, 6 + i] = C('flame', t)
    c.dot(10, 8, C('water', 3)); c.dot(11, 8, C('water', 2)); c.dot(10, 16, C('water', 3))
    c.outline()
    return framed(c)


def weed(seed, strands, top=2):
    """Weed hung from the lip of the rock: ribbons that turn, light on one side."""
    c = Cel(18, 34)
    g = rng(seed)
    for k, (x, n, lean) in enumerate(strands):
        w = 0.0
        for j in range(n):
            w += .5 * np.sin(j * .55 + k * 2 + seed)
            px = int(round(x + lean * j / n + w * .7))
            t = 3 if j < n * .3 else 4 if (j + k) % 5 else 5
            c.dot(px, top + j, C('leaf', t)); c.dot(px + 1, top + j, C('leaf', 2 if j % 4 else 3))
            if j % 4 == 2 and j < n - 2:  # a leaf to one side
                s = -1 if (j // 4 + k) % 2 else 2
                c.dot(px + s, top + j, C('leaf', 4)); c.dot(px + s, top + j + 1, C('leaf', 3))
        c.dot(px, top + n, C('leaf', 3))
    c.c = np.where(move(c.a, 1, 1) & ~c.a, C('reef', 0), c.c)
    return hung(c, line=False)


SHELL = '''
...bbb...
.bbabcbb.
babacbcbc
bbabcbcbc
.babcbcc.
..bbccc..
...ddd...'''.split()
WHELK = '''
..a...
.abb..
.babb.
abbbbc
abbkkc
.bbkc.
..cc..'''.split()
STAR = '''
.....aa.....
.....abc....
....abbc....
aabbbabbbbbc
.abbababbbc.
..cbbabbbc..
...bbbabbc..
..abbccabbc.
..abc...bbc.
.abc.....cc.
.cc.........'''.split()
FISH = '''
............kk....kk
..kkkk..k.k.k.kkkkak
.kaaaakkakakakakkaak
kaakaabbabababababak
kaaaaakkakakakakkaak
.kkkkk..k.k.k.k.kkak
.................kkk'''.split()


def shells():
    c = Cel(18, 18)
    c.map(3, 3, SHELL, {'a': C('petal', 4), 'b': C('petal', 3), 'c': C('petal', 2), 'd': C('petal', 1)})
    c.map(10, 9, WHELK, {'a': C('plaster', 5), 'b': C('plaster', 4), 'c': C('plaster', 2), 'k': C('petal', 1)})
    c.outline(C('silt', 1))
    return laid(c)


def starfish():
    c = Cel(18, 18)
    c.map(3, 3, STAR, {'a': C('hair', 4), 'b': C('hair', 2), 'c': C('hair', 1)})
    c.outline(C('silt', 1))
    return laid(c)


def fish_bones():
    """Somebody's dinner."""
    c = Cel(34, 18)
    c.map(6, 5, FISH, {'a': C('plaster', 4), 'b': C('plaster', 3), 'k': C('silt', 1)})
    c.outline(C('silt', 1))
    return laid(c)


def puddle(w, blobs, seed, ramp='water', rim=('silt', 1), tone=2):
    """Water left behind: a dark shore, one calm tone, the light in two level strokes."""
    c, yy, xx = canvas(w, 18)
    n = noise(18, w, 4, seed) - .5
    m = np.zeros((18, w), bool)
    for x, y, rx, ry in blobs:
        m |= ((xx - x) / rx) ** 2 + ((yy - y) / ry) ** 2 + n * .7 < 1
    m[:, [0, 1, -2, -1]] = False; m[[0, 1, -2, -1]] = False
    c.fill(grow(m), *rim)
    c.fill(m, ramp, tone)
    c.fill(m & ~move(m, 0, 1), ramp, tone - 1); c.fill(m & move(~m, 0, 2) & move(m, 0, 1), ramp, tone - 1)
    x, y = blobs[0][0], blobs[0][1]
    for dx, dy, k in ((-3, 0, 5), (0, 2, 4), (-1, -1, 2)):
        for i in range(k):
            if m[int(y + dy), int(x + dx + i)]:
                c.dot(x + dx + i, y + dy, C(ramp, tone + (2 if dy else 3)))
    return laid(c)


def net():
    """A net hung to dry by somebody who meant to come back; a glass float still in it."""
    c, yy, xx = canvas(34, 34)
    top = lambda x: 5 + 3.4 * np.sin(np.pi * (x - 2) / 30)
    foot = lambda x: 25 + 3 * np.sin(np.pi * (x - 2) / 30) - 3.5 * np.sin(np.pi * (x - 2) / 10) ** 2
    m = (yy >= top(xx)) & (yy <= foot(xx)) & (xx >= 2) & (xx <= 31)
    u, v = (xx + yy) % 5, (xx - yy) % 5
    c.fill(m & ((u == 0) | (v == 0)), 'thatch', np.where((u == 0) & (v == 0), 4, np.where(xx < 16, 3, 2)))
    for x in range(2, 32):
        c.dot(x, round(top(x)), C('thatch', 4)); c.dot(x, round(top(x)) + 1, C('thatch', 1))
    for x, y in ((2, 5), (31, 5), (16, 8)):
        c.rect(x - 1, y - 2, x, y, C('timber', 4)); c.dot(x, y, C('timber', 1))
    ball(c, 23, 21, 3.4, 3.4, 'water', (5, 4, 3, 2))
    c.dot(22, 19, C('plaster', 5))
    for x, y in ((6, 27), (12, 24), (28, 27)):
        c.rect(x, y, x + 1, y + 1, C('hair', 1)); c.dot(x, y, C('hair', 2))
    return hung(c, line=False)


def rib(w=26, h=50):
    """One rib of a ship, standing out of the sand, as whales' do."""
    c, yy, xx = canvas(w, h)
    pts = [(6, h - 2), (5, h - 14), (6, h - 26), (10, h - 37), (17, h - 45), (22, h - 47)]
    m = rod(c, pts, 2.3, T, 2)
    for y in (h - 32, h - 21, h - 11):  # the pegs its planks were held by
        x = np.nonzero(m[y])[0]
        c.dot(x[1], y, C('timber', 0)); c.dot(x[1] + 1, y, C('stone', 3))
    c.shade(m & (yy > h - 10), -1)
    for x, y in ((4, h - 9), (6, h - 7), (5, h - 5)):
        c.map(x, y, ['pq', 'qr'], {'p': C('plaster', 4), 'q': C('plaster', 3), 'r': C('plaster', 1)})
    for x, y, n in ((9, h - 36, 7), (13, h - 41, 5), (18, h - 44, 4)):
        for j in range(n):
            c.dot(x + (j // 3) % 2, y + j, C('leaf', 4 if j % 3 else 5)); c.dot(x + 1 + (j // 3) % 2, y + j, C('leaf', 2))
    c.c[h - 2:] = -1
    sand = (yy >= h - 4) & (yy < h - 1) & (np.abs(xx - 6.5) < 5.5 - (h - 2 - yy) * 1.2)
    c.fill(sand, 'silt', np.where(yy < h - 3, 4, 3))
    return stand(c, bed=sand)


def anchor():
    """It held."""
    c, yy, xx = canvas(26, 34)
    I = 'stone'
    rod(c, [(13, 6), (13, 30)], 1.6, I, 2)
    rod(c, arc(13, 21, 9, 200, 340, 14), 1.7, I, 2)
    for s in (-1, 1):
        c.fill(poly(34, 26, [(13 + s * 11, 19), (13 + s * 6, 24), (13 + s * 11, 27)]), I, 3 if s < 0 else 1)
    c.rect(6, 10, 20, 12, C('timber', 3)); c.rect(6, 10, 20, 10, C('timber', 5)); c.rect(6, 12, 20, 12, C('timber', 1))
    q = np.hypot(xx - 13, yy - 5)
    c.fill((q < 3.6) & (q > 1.6), I, np.where(xx + yy < 18, 4, 2))
    for x, y, t in ((9, 16, 1), (12, 20, 1), (18, 27, 1), (8, 27, 1), (13, 25, 2)):
        c.rect(x, y, x + 1, y + 1, C('hair', t))
    c.map(14, 28, ['.pp.', 'pkqr', 'qqr.'], {'p': C('plaster', 4), 'q': C('plaster', 3), 'r': C('plaster', 1), 'k': INK})
    sand = (yy >= 31) & (yy <= 32) & (np.abs(xx - 13) < 8 + (yy - 31) * 2)
    c.fill(sand, 'silt', np.where(yy < 32, 4, 3))
    return stand(c, bed=sand)


CLAM = '''
.......aabaab........
....aabbbabbbaab.....
...abbcbbabbcbbbab...
..abbcbbbabbbcbbbbc..
.abbcbbbbabbbbcbbbbc.
.abbbbcbbabbbcbbbbcc.
.addddddddddddddddcc.
.kpppppqqwwqqpppppk..
.kppqqqwWWWwqqqpppk..
.kpqqqqwWWwwqqqqppk..
.kkppqqqwwwqqqpppkk..
.babkkpppppppppkkcbc.
.bbabbkkkkkkkkkbbccc.
..babbbabbabbbabbcc..
..bbabbabbabbabbbcc..
...ccbbbcbbcbbbccd...
.....cccccccccdd.....'''.split()


def pearl():
    """A clam as big as a bucket, not quite shut: the only thing down here that makes its own light."""
    c = Cel(24, 22)
    c.map(1, 4, CLAM, {'a': C('lilac', 4), 'b': C('lilac', 2), 'c': C('lilac', 1), 'd': C('lilac', 0), 'k': INK, 'p': (C('petal', 1), C('petal', 0)), 'q': (C('petal', 2), C('petal', 1)),
                       'w': (C('water', 5), C('water', 4)), 'W': (C('plaster', 5), C('water', 5))})
    return stand(c, flame=[11, 12])


def wreck():
    """The bow of a boat driven into the rock, keel up in the sand; its name still to be read: she was called Hope."""
    w, h = 66, 66
    c, yy, xx = canvas(w, h)
    # the far side's ribs, bare
    for x0, up in ((14, 30), (24, 36), (34, 40), (44, 42)):
        rod(c, [(x0, h - 10), (x0 + 1, h - 10 - up * .5), (x0 + 5, h - 10 - up)], 1.4, T, 1)
    # the near side: planks bent up to the stem
    stem = lambda y: 60 - ((h - 2 - y) / 46.) ** 2 * 6
    for k in range(6):
        y0 = lambda x: h - 7 - k * 6 - (x / 62.) ** 2 * (6 + k * 2.4)
        gone = (6, 14, 9, 20, 27, 38)[k]
        m = (yy >= y0(xx)) & (yy < y0(xx) + 6) & (xx >= gone + ((yy * 7) % 3)) & (xx <= stem(yy)) & (yy < h - 1)
        t = 3 - (k == 1) + (k == 4)
        c.fill(m, T, np.where(yy < y0(xx) + 1, t + 1, np.where(yy >= y0(xx) + 5, 0, np.where((noise(h, w, 9, 70 + k, 2) > .62), t - 1, t))))
        for x in range(gone + 5, 58, 11):
            y = int(y0(x)) + 3
            c.dot(x, y, C('stone', 4)); c.dot(x, y + 1, C(T, 0))
    rod(c, [(59, h - 2), (60, h - 22), (57, h - 40), (54, h - 50)], 2, T, 4)
    c.shade((yy > h - 12) & c.a, -1)
    film = (yy > h - 16) & c.a & (noise(h, w, 6, 81, 4) > .56)
    c.c = np.where(film, C('leaf', 1) + np.clip(c.c % 8, 0, 3), c.c)
    # her name, half of it under weed
    for i, ch in enumerate(('w.w www www www', 'w.w w.w w.w w..', 'www w.w www ww.', 'w.w w.w w.. w..', 'w.w www w.. www')):
        for j, q in enumerate(ch):
            if q == 'w':
                c.dot(34 + j, h - 31 + i - j // 5, C('plaster', 4 if i < 3 else 3))
    for x0, y0, n in ((52, h - 50, 12), (30, h - 34, 5), (12, h - 14, 6)):
        for j in range(n):
            c.dot(x0 + (j // 3) % 2, y0 + j, C('leaf', 5 if j % 4 == 0 else 4)); c.dot(x0 + 1 + (j // 3) % 2, y0 + j, C('leaf', 2))
    for x, y in ((20, h - 9), (24, h - 7), (41, h - 8), (46, h - 10), (50, h - 7)):
        c.map(x, y, ['.pp.', 'pkqr', 'qqr.'], {'p': C('plaster', 4), 'q': C('plaster', 3), 'r': C('plaster', 1), 'k': INK})
    sand = (yy >= h - 4 + 1.5 * np.sin(xx / 5.)) & (yy <= h - 2) & (xx > 4) & (xx < 63)
    c.fill(sand, 'silt', np.where(yy < h - 3, 4, 3))
    return stand(c, cells=(4, 1), bed=sand)


def sea_things():
    out = {'lamp': ([sea_lamp(k) for k in range(6)], {'foot': [9, 33], 'cells': [0, 0], 'lies': 'face', 'flame': [8, 12]}),
           'stair_down': stair_down('reef'), 'stair_up': stair_up('reef'), 'gate_shut': gate('reef', True), 'gate_open': gate('reef', False),
           'chest': chest('timber', 'crown', False, 2), 'chest_open': chest('timber', 'crown', True, 2), 'barrel': barrel(tones=-1), 'crate': crate(tones=-1),
           'weed_1': weed(1, [(4, 16, 2), (8, 22, -1), (12, 13, 1)]), 'weed_2': weed(2, [(3, 9, 1), (7, 14, 2), (13, 19, -2)]), 'weed_3': weed(3, [(6, 26, 3), (11, 10, 0)]),
           'net': net(), 'rib': rib(), 'anchor': anchor(), 'pearl': pearl(), 'wreck': wreck(), 'shells': shells(), 'starfish': starfish(), 'bones': fish_bones(),
           'puddle_1': puddle(18, [(9, 9, 5, 3.2)], 1), 'puddle_2': puddle(34, [(13, 9, 9, 4.4), (23, 10, 6, 3.4)], 2), 'puddle_3': puddle(18, [(8, 8, 4.4, 4.2), (11, 11, 3.6, 3)], 3)}
    c, m, xx, yy = rocky(11.5, 13, 10, 9.6, 24, 24, 'reef', 3)
    c.map(4, 13, ['.pp...', 'pkqpp.', 'qqpkqr', '.rqqr.'], {'p': C('plaster', 4), 'q': C('plaster', 3), 'r': C('plaster', 1), 'k': C('reef', 0)})
    c.fill(m & (yy > 16) & (noise(24, 24, 4, 5) > .5), 'leaf', np.clip(c.c % 8, 0, 3))
    out['boulder'] = stand(c)
    out['crack_1'] = crack(0, C('silt', 1), C('silt', 4))
    return out


# ---- the garrison's crypt

SKULL = """
.aaaab.
aaaabbc
aaabbbc
akkakkc
akkakkc
.abkbc.
.bababc
..ccc..""".split()
HELM = """
....r.....
...rRr....
..iIIij...
.iIIiijj..
.IIiiijj..
.kkkjkkk..
.Iikjkij..
.Iiikijj..
..iikij...""".split()
URN = """
...yz....
..abbc...
...bc....
.aabbcc..
abbbbbcd.
yyyyyyyz.
abbbbbcd.
.abbbcd..
..abcd...
...bc....
..abbcd..""".split()
BONE = {'y': C('thatch', 4), 'z': C('thatch', 2), 'a': C('plaster', 4), 'b': C('plaster', 3), 'c': C('plaster', 1), 'k': INK, 'r': C('red', 1), 'R': C('red', 2), 'i': C('stone', 2), 'I': C('stone', 4), 'j': C('stone', 1)}


def niche(rows, x, seed, light=False):
    """An arched hole in the wall for one soldier. A stub of candle still burns before some of them."""
    c, yy, xx = canvas(18, 34)
    ax = np.abs(xx - 8.5)
    hole = ((ax / 5.7) ** 2 + ((yy - 12) / 5.6) ** 2 <= 1) | ((ax < 5.7) & (yy >= 12) & (yy <= 23))
    ring_ = ((ax / 7.7) ** 2 + ((yy - 12) / 8.) ** 2 <= 1) | ((ax < 7.7) & (yy >= 12) & (yy <= 23))
    c.fill(ring_, S, np.where((yy + xx < 14) | (xx < 2), 4, np.where(xx > 14, 2, 3))); c.fill(ring_ & ~move(ring_, 0, 1) & (xx < 12), S, 4)
    for x0, y0, x1, y1 in ((3, 7, 4, 8), (13, 7, 12, 8), (1, 13, 2, 13), (14, 13, 15, 13), (1, 19, 2, 19), (14, 19, 15, 19), (6, 4, 6, 5), (11, 4, 11, 5)):
        c.line(x0, y0, x1, y1, C(S, 1))
    c.fill(hole, 'ink', 0)
    c.fill(hole & (yy > 15), 'ink', 1)
    c.fill(hole & ((yy == 23) | (xx > 13)), S, 1)
    c.map(x, 23 - len(rows), rows, dict(BONE, **(dict(a=C('tile', 4), b=C('tile', 3), c=C('tile', 2), d=C('tile', 1)) if rows is URN else {})))
    c.rect(1, 24, 16, 26, C(S, 3)); c.rect(1, 24, 16, 24, C(S, 5)); c.rect(1, 26, 16, 26, C(S, 1)); c.rect(2, 27, 15, 27, C(S, 0))
    if light:
        c.rect(12, 20, 13, 23, C('plaster', 4)); c.dot(13, 21, C('plaster', 2)); c.dot(12, 24, C('plaster', 4))
        for y, t in ((19, 3), (18, 4), (17, 2)):
            c.dot(12, y, C('flame', t)); c.glow[y, 12] = C('flame', t)
        c.dot(13, 19, C('flame', 2)); c.glow[19, 13] = C('flame', 2)
    return hung(c, line=False, **({'flame': [12, 18]} if light else {}))


def banner(cloth, sign, seed, torn=True, rod_=T, fringe=None):
    """Cloth on a rod, its folds straight; its sign sewn on, eight wide."""
    c, yy, xx = canvas(18, 34)
    c.rect(1, 4, 16, 5, C(rod_, 3)); c.rect(1, 4, 16, 4, C(rod_, 5)); c.rect(1, 5, 16, 5, C(rod_, 1))
    foot = 25 + (np.array([0, 0, 0, 4, 4, 3, 1, 0, 3, 4, 4, 1, 0, 2, 3, 0, 0, 0]) if torn else np.round(3 - np.abs(np.arange(18) - 8.5) * .55).astype(int))
    m = (yy >= 6) & (yy <= foot[None, :]) & (xx >= 3) & (xx <= 14)
    fold = np.array([0, 0, 0, 1, 0, -1, 0, 1, 0, 0, -1, 0, 1, 0, -1, 0, 0, 0])[None, :]
    r, t = cloth
    c.fill(m, r, np.where(yy < 7, t - 1, np.where((yy < 11) | (yy > 21), t + fold, t)))
    c.fill(m & ((xx == 3) | (xx == 14)), r, np.where(xx < 9, t + 1, t - 1))
    c.map(5, 10, sign, {'a': C(fringe or 'thatch', 5), 'b': C(fringe or 'thatch', 4), 'c': C(fringe or 'thatch', 2), 'k': C(r, 0)})
    if fringe:
        c.fill(m & ~move(m, 0, -1), fringe, 4); c.fill(move(m & ~move(m, 0, -1), 0, 1) & (xx % 2 == 0), fringe, 2)
    if torn:
        for x, y, n in ((7, 23, 3), (12, 21, 5), (4, 20, 2)):
            for j in range(n):
                c.c[y + j, x] = -1
    for x in (4, 9, 13):
        c.rect(x, 5, x, 6, C(rod_, 4))
    return hung(c)


TOWER = """
b.bb.bbc
bbbbbbcc
.abbbbc.
.abkkbc.
.abkkbc.
.abbbbc.
.abbbbc.
.abkkbc.
abbkkbcc
bbbkkbcc""".split()
KINGS = """
a..aa..b
ab.ab.bb
abbabbbc
abbbbbbc
bbbbbbcc
........
cccccccc""".split()


WEB = """
aabaaabaaaabaaa.
abb..ab...ab....
aababb...ab.....
b..babaabb......
a.ab.ba..b......
aab...bab.......
ab....abb.......
a...aab..b......
baaab..b........
a..ab...b.......
a.ab....k.......
bab....kkk......
aa.....krk......
ab.....k.k......
a...............
a...............""".split()


def web(flip):
    """In a corner, from its own upper corner out; somebody still lives in it."""
    c = Cel(18, 18)
    c.map(1, 1, WEB, {'a': C(S, 4), 'b': C(S, 3), 'k': INK, 'r': C('red', 2)}, flip=flip)
    return hung(c, line=False)


KNIGHT = """
..aaaa......................
.abbbba...aaaaaaaaaa...aa.a.
abbccbba.abbbbbbbbbba.abbabc
abckcbbbabccbbbbbbbbbabkbbbc
abbbbbbbabaacbaaaaaabbabbbbc
abbbbbabbbbaacaaaaaaacabbbcc
abbbbbabbbbaacaaaaaaacabbbcc
abckcbbbabaacbcccccccbabbbbc
abbccbbbabccbbbbbbbbbabkbbbc
.abbbbac.cbbbbbbbbbbc.abbabc
..cccc....cccccccccc...cc.c.""".split()


def tomb():
    """The captain, in stone, his sword under his hands; his dog at his feet, as he asked."""
    c, yy, xx = canvas(34, 44)
    c.rect(1, 8, 32, 27, C(S, 3)); c.rect(1, 8, 32, 8, C(S, 5)); c.rect(1, 8, 1, 27, C(S, 4)); c.rect(32, 9, 32, 27, C(S, 1))
    c.rect(3, 10, 30, 25, C(S, 2)); c.rect(3, 10, 30, 10, C(S, 1)); c.rect(3, 10, 3, 25, C(S, 1)); c.rect(3, 25, 30, 25, C(S, 3))
    key = {'a': C(S, 5), 'b': C(S, 4), 'c': C(S, 1), 'k': C(S, 0)}
    c.map(3, 13, KNIGHT, key)
    c.rect(1, 28, 32, 29, C(S, 4)); c.rect(1, 28, 32, 28, C(S, 5)); c.rect(1, 30, 32, 30, C(S, 0))
    c.rect(2, 31, 31, 40, C(S, 2)); c.rect(1, 41, 32, 42, C(S, 3)); c.rect(1, 41, 32, 41, C(S, 4)); c.rect(1, 42, 32, 42, C(S, 1))
    for x in (4, 11, 18, 25):  # a row of little arches, one with his shield in it
        m = ((np.abs(xx - x - 2) < 2.6) & (yy >= 34) & (yy <= 40)) | (np.hypot(xx - x - 2, yy - 34) < 2.7)
        c.fill(m, S, 0); c.fill(m & ~move(m, 1, 0), S, 1)
        c.rect(x + 5, 32, x + 5, 40, C(S, 4))
    c.map(18, 34, ['bBbbx', 'bBWbx', 'bWWWx', '.bWx.', '..x..'], {'b': C('blue', 1), 'B': C('blue', 2), 'x': C('blue', 0), 'W': C('thatch', 4)})
    c.rect(28, 31, 31, 40, C(S, 1))
    for x, y in ((2, 27), (3, 28), (2, 29), (4, 29)):
        c.dot(x, y, C('leaf', 3))
    return stand(c, cells=(2, 2))


BELL = """
......DD......
.....dGgD.....
....dGggdD....
...dGggggdD...
...gGgggddD...
...gGgggddD...
..dgGgggddDD..
..dGgggdkdDD..
..gGgggkdddD..
.dgGggdkdddDD.
.gGGgggdkdddD.
gGGGgggggdddDD
kkkkkkkkkkkkkk
.....dDDD.....
......DD......""".split()


def bell():
    """It rang the watch; it cracked the night it rang for the dragon."""
    c, yy, xx = canvas(34, 42)
    for x in (3, 27):
        post(c, x, 8, 40, (4, 3, 2, 1))
        c.rect(x - 1, 38, x + 4, 40, C(S, 2)); c.rect(x - 1, 38, x + 4, 38, C(S, 4))
    plank(c, 2, 4, 31, 8, 3); c.rect(2, 8, 31, 8, C(T, 0))
    for i in range(6):
        c.dot(7 + i, 14 - i, C(T, 4)); c.dot(8 + i, 14 - i, C(T, 2)); c.dot(26 - i, 14 - i, C(T, 3)); c.dot(25 - i, 14 - i, C(T, 1))
    c.rect(14, 9, 19, 11, C(S, 2)); c.rect(14, 9, 19, 9, C(S, 4))
    c.map(10, 11, BELL, dict(BRASS, G=C('crown', 4), g=C('crown', 2), d=C('crown', 1), D=C('crown', 0)))
    for y in range(26, 36):  # its rope, frayed where hands took it
        c.dot(17 + (y > 30), y, C('thatch', 4 if y % 2 else 2))
    c.rect(17, 35, 19, 36, C('thatch', 4)); c.dot(17, 37, C('thatch', 2)); c.dot(19, 37, C('thatch', 3))
    return stand(c, cells=(2, 1))


def candles(frame=0):
    """Candles set down on the flags, run together; somebody comes still."""
    c, yy, xx = canvas(18, 22)
    c.fill(ellipse(22, 18, 8.5, 18.5, 6.6, 2), 'plaster', np.where(xx < 9, 4, 3)); c.fill(ellipse(22, 18, 8.5, 18.5, 6.6, 2) & (yy > 19), 'plaster', 1)
    tops = ((4, 13), (8, 9), (12, 14))
    for x, y in tops:
        post(c, x - 1, y, 18, (5, 4, 2), 'plaster')
        c.dot(x + 1, y + 2, C('plaster', 4))
    c.outline()
    for k, (x, y) in enumerate(tops):
        for j, t in enumerate((3, 4, 4, 2)[:4 - (k + frame) % 2]):
            c.dot(x, y - 1 - j, C('flame', t)); c.glow[y - 1 - j, x] = C('flame', t)
        c.dot(x + 1, y - 2, C('flame', 2)); c.glow[y - 2, x + 1] = C('flame', 2)
    return framed(c), {'foot': [9, 21], 'cells': [1, 1], 'lies': 'stand', 'flame': [8, 6]}


STATUE = """
.......kkkkk.......
......kabbbck......
.....kabbbbbck.....
.....kakkkkkck.....
.....kabkbkbck.....
.....kabbkbbck.....
......kabbbck......
....kkkkcbckkkk....
...kabbkkkkkabck...
..kabbbbbbbbbbbck..
..kabcabbbbbcbbck..
..kabcabbabbcbbck..
..kabcabababcbbck..
..kabckabbbckbbck..
..kabbkabbbckbbck..
...kbbckkkkkabbk...
...kabbkaackabck...
....kkabbabbbkk....
...kabbkaackabbk...
....kkkkaackkkk....
...kabbkaackbbck...
...kabbkaackbbck...
...kabbkaackbbck...
...kabckaackabck...
...kabckaackabck...
...kabckaackabck...
...kabckaackabck...
...kkkkkaackkkkk...
...kabckabckabck...
..kaabckkbkkaabck..
..kkkkkkkkkkkkkkk..""".split()


def statue():
    """One of the watch, in stone, leaning on his sword; it has lost its nose and kept its post."""
    c, yy, xx = canvas(26, 44)
    c.map(3, 3, STATUE, {'a': C(S, 5), 'b': C(S, 3), 'c': C(S, 1), 'k': C(S, 0)})
    c.rect(3, 34, 21, 42, C(S, 3)); c.rect(3, 34, 21, 34, C(S, 5)); c.rect(3, 35, 21, 35, C(S, 4)); c.rect(3, 41, 21, 42, C(S, 1)); c.rect(20, 35, 21, 41, C(S, 1))
    for x, n in ((6, 3), (10, 5), (16, 2)):
        c.rect(x, 38, x + n - 1, 38, C(S, 1))
    for x, y, n in ((4, 12, 3), (3, 33, 5), (15, 33, 3), (9, 3, 3)):
        c.rect(x, y, x + n - 1, y, C('leaf', 3)); c.dot(x + 1, y - 1, C('leaf', 4))
    return stand(c)


BONES = ["""
..aa......
.abbaaaaa.
..bbbbbba.
.ab....ba.
..........
...aa.aa..
..aabbabb.
.aabkbkbc.
.abbkbkbc.
..bbbkbc..
...babac..""".split(), """
a.........a.
aabbbbbbbaa.
.a........a.
....a..a..a.
...ab.ab.ab.
..ab.ab.ab..
..abababab..
...bababbb..
....cc.cc...""".split()]


def bones(k):
    c = Cel(18, 18)
    c.map(3, 3, BONES[k], BONE)
    c.outline(C(S, 0))
    return laid(c)


def drain():
    c, yy, xx = canvas(18, 18)
    c.rect(3, 4, 14, 13, C(S, 1)); c.rect(3, 4, 14, 4, C(S, 0)); c.rect(3, 4, 3, 13, C(S, 0)); c.rect(4, 13, 14, 13, C(S, 4)); c.rect(14, 5, 14, 13, C(S, 3))
    c.rect(4, 5, 13, 12, INK)
    for x in (5, 8, 11):
        c.rect(x, 5, x, 12, C(S, 3)); c.rect(x + 1, 5, x + 1, 12, C(S, 1))
    c.dot(6, 12, C('leaf', 3)); c.dot(9, 5, C('leaf', 3)); c.dot(9, 6, C('leaf', 2))
    return laid(c)


CRACKS = ([[(2, 5), (6, 8), (8, 12), (14, 14)], [(6, 8), (11, 6)]], [[(3, 14), (6, 9), (11, 8), (14, 3)], [(11, 8), (14, 11)], [(6, 9), (3, 7)]])


def crack(which, dark, light):
    """A crack that knows where it goes, the light on its far lip."""
    c = Cel(18, 18)
    for shift_, code in ((1, light), (0, dark)):
        for pts in CRACKS[which]:
            for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
                c.line(x0, y0 + shift_, x1, y1 + shift_, code)
    return laid(c)


def rubble_heap(ramp, seed, tones=3):
    """Dressed stones fallen from the wall."""
    c, yy, xx = canvas(24, 24)
    for x, y, w, h, t in ((4, 13, 9, 7, 0), (12, 11, 9, 8, 0), (8, 5, 10, 8, 1), (2, 18, 6, 4, -1), (10, 17, 7, 5, 0), (17, 18, 5, 4, 0)):
        c.rect(x, y, x + w - 1, y + h - 1, C(ramp, tones + t - 1)); c.rect(x, y, x + w - 1, y + 2, C(ramp, tones + t + 1)); c.rect(x + w - 1, y + 1, x + w - 1, y + h - 1, C(ramp, tones + t - 2)); c.rect(x, y + h - 1, x + w - 1, y + h - 1, C(ramp, tones + t - 3))
    return stand(c)


def watcher(awake):
    """A stone has gone from the wall, and something in there would like to be left alone."""
    c = Cel(18, 34)
    c.rect(3, 20, 14, 25, C(S, 0)); c.rect(4, 20, 13, 25, INK); c.rect(3, 21, 14, 24, INK); c.rect(4, 26, 13, 26, C(S, 4))
    if awake:
        for x in (7, 10):
            shining(c, x, 23, 'flame', 2)
    return framed(c)


def crypt_things():
    return {'watcher': ([watcher(True), watcher(False)], {'foot': [9, 33], 'cells': [0, 0], 'lies': 'face'}),
            'lamp': ([torch(k) for k in range(6)], {'foot': [9, 33], 'cells': [0, 0], 'lies': 'face', 'flame': [9, 9]}),
            'stair_down': stair_down(S), 'stair_up': stair_up(S), 'gate_shut': gate(S, True), 'gate_open': gate(S, False),
            'chest': chest('timber', S, False, 2), 'chest_open': chest('timber', S, True, 2), 'barrel': barrel(tones=-1), 'crate': crate(tones=-1), 'boulder': rubble_heap(S, 3),
            'niche_skull': niche(SKULL, 5, 1, light=True), 'niche_urn': niche(URN, 4, 2), 'niche_helm': niche(HELM, 5, 3), 'banner': banner(('blue', 1), TOWER, 4),
            'web_left': web(False), 'web_right': web(True), 'tomb': tomb(), 'bell': bell(), 'candles': candles(), 'statue': statue(), 'bones_1': bones(0), 'bones_2': bones(1),
            'drain': drain(), 'crack_1': crack(0, C(S, 0), C(S, 3)), 'crack_2': crack(1, C(S, 0), C(S, 3)), 'puddle_1': puddle(18, [(9, 9, 5.4, 3.4)], 7, rim=(S, 1), tone=1)}


# ---- the mine

ORES = {'gold': ('crown', 'crown'), 'iron': ('stone', 'blue')}


def shining(c, x, y, ramp, t):
    """A pixel that keeps its light in the dark."""
    c.dot(x, y, C(ramp, t))
    c.glow[int(y), int(x)] = C(ramp, t)


def chunk(c, x, y, r, ramp, seed, glint=None):
    """A lump with corners: three planes and, if it is ore, one spark. Black iron is dark."""
    low = -1 if ramp == S else 0
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    g = rng(seed)
    a = np.sort(g.uniform(0, 6.28, 6)) + .2
    m = poly(c.h, c.w, [(x + r * np.cos(k), y + r * .86 * np.sin(k)) for k in np.linspace(0, 6.28, 7)[:6] + g.uniform(-.3, .3, 6)])
    c.fill(grow(m) & ~m & c.a, ramp, 0)
    c.fill(m, ramp, low + np.where(yy - y < -.25 * r - .3 * (xx - x), 4, np.where((xx - x) > .25 * r + .3 * (yy - y), 1, 2 + (g.random() < .4))))
    if glint:
        px, py = int(x - r * .3), int(y - r * .35)
        shining(c, px, py, glint, 4); shining(c, px + 1, py, glint, 3)
        c.dot(px, py + 1, C(glint, 2))


def mine_lamp(frame):
    """An oil lamp before a dish of beaten brass: it throws all it has forward."""
    c, yy, xx = canvas(18, 34)
    c.rect(8, 1, 9, 6, C(S, 1)); c.dot(8, 1, C(S, 3))
    q = np.hypot(xx - 8.5, yy - 11.5)
    dish = q < 7
    c.fill(dish, 'crown', np.where(xx + yy < 18, 4, np.where(xx + yy < 24, 2, 1)))
    c.fill(q < 5.8, 'crown', np.where(q < 3.9, 4, 3))
    c.glow = np.where(q < 5.8, np.where(q < 3.9, C('flame', 3), C('flame', 2)), c.glow)
    c.map(5, 18, ['.iIIij.', 'iIiiijj', 'iIiiijj', '.ijjjj.', '..jjj..'], IRON); c.rect(12, 19, 14, 19, C(S, 2)); c.dot(14, 18, C(S, 3))
    c.outline()
    fire(c, 8.5, 17, frame, 7, 1.7)
    return framed(c)


def timbering(post_, seed=0):
    """The gallery's timbers: a cap beam that runs on from cell to cell, and the prop that carries it."""
    c, yy, xx = canvas(18, 34)
    for y, t in ((1, 5), (2, 4), (3, 3), (4, 3), (5, 3), (6, 1)):
        c.rect(1, y, 16, y, C(T, t))
    c.rect(1, 7, 16, 8, C('ink', 0))
    for x, y, n in ((3, 3, 5), (9, 4, 6), (12, 2, 3), (2, 5, 4)):  # the grain, and where the saw slipped
        c.rect(x, y, x + n, y, C(T, 2))
    if post_:
        for y in range(7, 33):
            for x, t in zip(range(5, 13), (4, 4, 3, 3, 3, 2, 2, 1)):
                c.dot(x, y, C(T, t))
            c.dot(4, y, INK); c.dot(13, y, INK); c.dot(14, y, INK)
        c.rect(3, 7, 14, 9, C(T, 3)); c.rect(3, 7, 14, 7, C(T, 4)); c.rect(3, 9, 14, 9, C(T, 1)); c.rect(2, 7, 2, 9, INK); c.rect(15, 7, 15, 9, INK)
        c.rect(4, 10, 13, 10, INK)
        for x, y, n in ((8, 12, 6), (10, 19, 8), (7, 26, 5)):  # it has begun to split
            for j in range(n):
                c.dot(x + (j > n // 2), y + j, C(T, 1))
        c.rect(5, 23, 12, 24, C(S, 2)); c.rect(5, 23, 9, 23, C(S, 4)); c.dot(7, 24, C(S, 0)); c.dot(11, 24, C(S, 0))
        for x in (6, 8, 10):  # somebody counted the days
            c.rect(x, 14, x, 18, C('plaster', 3))
        c.line(5, 18, 11, 14, C('plaster', 4))
        c.rect(3, 30, 14, 32, C(S, 2)); c.rect(3, 30, 14, 30, C(S, 3)); c.rect(12, 31, 14, 32, C(S, 1)); c.rect(3, 29, 14, 29, C(T, 0))
    return hung(c, line=False)


def prop_free():
    """A prop in the middle of a hall, with its headboard and a wedge: it holds, tonight."""
    c, yy, xx = canvas(22, 46)
    plank(c, 2, 2, 19, 6, 4); c.rect(2, 2, 2, 6, C(T, 5)); c.rect(5, 4, 11, 4, C(T, 3))
    c.rect(6, 7, 15, 8, C(T, 3)); c.rect(6, 8, 15, 8, C(T, 1))
    for y in range(9, 41):
        for x, t in zip(range(7, 15), (5, 4, 3, 3, 3, 2, 2, 1)):
            c.dot(x, y, C(T, t))
    for x, y, n in ((10, 12, 7), (12, 22, 9), (9, 31, 6)):
        for j in range(n):
            c.dot(x + (j > n // 2), y + j, C(T, 1))
    c.rect(7, 18, 14, 20, C('thatch', 2))  # a rope's turns, where a lamp hangs on other days
    for y in (18, 20):
        c.rect(7, y, 11, y, C('thatch', 4))
    c.fill(ellipse(46, 22, 10.5, 41, 7.5, 2.8), S, np.where(yy < 40, 4, np.where(xx > 13, 1, 2)))
    c.rect(7, 38, 14, 40, C(T, 1))
    return stand(c)


def vein(kind, seed, crack_, lumps):
    """Ore in the rock: a dark crack, and lumps (x, y, size) that have grown in it; sparks where a lamp finds them."""
    c = Cel(18, 34)
    ramp, glint = ORES[kind]
    for (x0, y0), (x1, y1) in zip(crack_, crack_[1:]):
        c.line(x0, y0, x1, y1, C('pit', 0)); c.line(x0, y0 + 1, x1, y1 + 1, C('pit', 1))
    for i, (x, y, r) in enumerate(lumps):
        c.fill(ellipse(34, 18, x + .3, y + .3, r + 1.3, r + 1.2), 'pit', 0)
        chunk(c, x, y, r, ramp, seed + i, glint if r > 1.8 else None)
    return hung(c, line=False)


def geode():
    """The rock is hollow here, and somebody lilac lives in it."""
    c, yy, xx = canvas(18, 34)
    n = noise(34, 18, 4, 17) - .5
    q = np.hypot((xx - 8.5) / 6.8, (yy - 18) / 7.6) + n * .3
    c.fill(q < 1.12, 'pit', 0)
    c.fill((q >= .92) & (q < 1.12) & (xx + yy > 25), 'pit', 4)
    for x, y, tall, w, lean in ((5, 21, 8, 3, -1), (12, 21, 9, 3, 1), (8, 23, 13, 4, 0), (4, 23, 5, 3, -1), (12, 24, 6, 3, 1), (8, 25, 5, 4, 0)):
        prism(c, x, y, tall, w, lean, (4, 2, 0), 'lilac')
    for x, y in ((8, 12), (12, 14), (4, 15)):
        shining(c, x, y, 'lilac', 4)
    return hung(c, line=False)


def tub(full):
    """An ore cart, end on to the rails it came by: iron straps, a dent, four small wheels."""
    c, yy, xx = canvas(30, 32)
    side = poly(32, 30, [(3, 12), (26, 12), (23, 25), (6, 25)])
    c.fill(side, 'stone', np.where(xx < 9, 3, np.where(xx > 20, 1, 2)))
    for y in (17,):
        c.fill(side & (yy == y), S, np.where(xx < 14, 1, 0)); c.fill(side & (yy == y + 1), S, np.where(xx < 14, 4, 2))
    for x0, x1 in ((8, 9), (14, 15), (20, 21)):
        c.fill(side & (xx == x0), 'pit', 3); c.fill(side & (xx == x1), 'pit', 1)
        for y in (14, 22):
            c.dot(x0, y, C('pit', 5))
    c.fill(side & (yy > 21) & (noise(32, 30, 4, 7, 2) > .5), 'pit', 2)
    c.rect(2, 10, 27, 12, C(S, 2)); c.rect(2, 10, 27, 10, C(S, 5)); c.rect(2, 11, 20, 11, C(S, 4)); c.rect(2, 12, 27, 12, C(S, 0))
    if full:
        for i, (x, y, r, k) in enumerate(((6, 9, 3, 0), (22, 9, 3.2, 1), (11, 7, 3.6, 2), (18, 6, 3.6, 0), (14, 9, 3, 1), (25, 10, 2, 2), (4, 10, 2, 1), (14, 4, 2.8, 1))):
            chunk(c, x, y, r, ('stone', 'pit', 'stone')[k], 30 + i, (None, 'crown', 'blue')[k])
        c.rect(2, 11, 27, 12, C(S, 2)); c.rect(2, 11, 27, 11, C(S, 4)); c.rect(2, 12, 27, 12, C(S, 0))
    else:
        c.rect(4, 9, 25, 10, C('ink', 0)); c.rect(3, 8, 26, 8, C(S, 3)); c.rect(3, 9, 3, 10, C(S, 3)); c.rect(26, 9, 26, 10, C(S, 1))
        c.map(17, 4, ['..kk..', '.kabk.', 'kabbbk', 'kbbbck'], {'k': INK, 'a': C('thatch', 4), 'b': C('thatch', 3), 'c': C('thatch', 2)})  # a hat, left in it
    for x in (8, 21):
        w = ellipse(32, 30, x, 26.5, 3.4, 3.2)
        c.fill(w, S, np.where(xx + yy < x + 26, 3, 1)); c.dot(x, 26, C(S, 5)); c.dot(x, 27, C(S, 0))
    c.rect(11, 25, 18, 26, C(S, 1))
    return stand(c)


def ore_heap():
    """A heap by the rail, waiting for a cart; the good pieces on top, as always."""
    c = Cel(28, 24)
    for i, (x, y, r, k) in enumerate(((13, 11, 4, 1), (6, 17, 4, 0), (20, 17, 4.2, 1), (13, 17, 4.4, 2), (4, 20, 2.4, 1), (23, 20, 2.4, 0), (17, 20, 3, 0), (10, 20, 3, 1), (17, 11, 3.4, 0), (9, 12, 3.4, 2), (13, 6, 3.2, 2))):
        chunk(c, x, y, r, ('stone', 'pit', 'stone')[k], 50 + i, (None, 'crown', 'blue')[k])
    return stand(c)


def winch():
    """The windlass over the old shaft: its rope goes down, and something still pulls on it now and then."""
    c, yy, xx = canvas(38, 44)
    hole = ellipse(44, 38, 18.5, 37, 13, 4.6)
    c.fill(grow(grow(hole)), S, np.where(yy < 36, 3, 2)); c.fill(hole, 'ink', 0); c.fill(hole & ~move(hole, 0, 2), 'pit', 0)
    for x0, s in ((4, 1), (30, -1)):
        for i, t in enumerate((4, 3, 1)):
            c.line(x0 - 2 * s + i, 40, x0 + 1 + i, 9, C(T, t)); c.line(x0 + 4 * s + i, 40, x0 + 1 + i, 9, C(T, t - 1))
        c.rect(x0 - 1, 28, x0 + 4, 29, C(T, 2))
    for y, t in zip(range(13, 21), (4, 5, 4, 3, 3, 2, 2, 1)):  # the drum
        c.rect(5, y, 32, y, C(T, t))
    for x in range(11, 26):  # rope on it
        for y, t in zip(range(12, 22), (3, 5, 4, 4, 3, 3, 3, 2, 2, 1)):
            c.dot(x, y, C('thatch', max(0, t - (x % 3 == 2) * 2)))
    for y in range(22, 38):
        c.dot(18, y, C('thatch', 4 if y % 3 else 2)); c.dot(19, y, C('thatch', 2))
    c.rect(33, 16, 35, 17, C(S, 2)); c.rect(35, 10, 36, 17, C(S, 2)); c.rect(35, 10, 35, 17, C(S, 4)); c.rect(33, 9, 36, 10, C(T, 4))
    plank(c, 3, 6, 34, 9, 3)
    return stand(c, cells=(2, 1))


CANARY = """
......kk......
.....k..k.....
......kk......
....iIIIij....
..iI.i..j.ij..
.iI..i..j..jj.
.I...i..j...j.
.i.yyi..j...j.
.i.yky..j...j.
.ioyyyy.j...j.
.i.yyyYYj...j.
.i..yYYYYY..j.
.i.TTsTsTTTTj.
.i...i..j...j.
.iIIIIiiijjjj.
..kkkkkkkkkk..""".split()


def canary():
    """She sings. As long as she sings, one goes on."""
    c, yy, xx = canvas(18, 34)
    inside = (xx >= 4) & (xx <= 14) & (yy >= 11) & (yy <= 20)
    c.fill(inside, 'ink', 0)
    c.rect(8, 1, 9, 4, C(S, 1))
    c.map(2, 5, CANARY, {'k': C(S, 1), 'i': C('crown', 2), 'I': C('crown', 4), 'j': C('crown', 1), 'y': C('flame', 3), 'Y': C('flame', 2), 'o': C('hair', 2), 'T': C(T, 3), 's': C('hair', 1)})
    c.dot(6, 13, INK)
    c.outline()
    return framed(c), {'foot': [9, 33], 'cells': [0, 0], 'lies': 'face'}


PICK = """
...iIIIij...
.iIIi54iijj.
iIij.54..ijj
iij..54...jj
ij...54....j
.....54.....""".split()
HAT = """
..aab..
.aabbc.
.abbbc.
aabbbcc
ddddddde""".split()


def tools():
    """A pick on its nail, and the hat of whoever it belonged to, a stub of candle still on the brim."""
    c = Cel(18, 34)
    c.map(1, 10, PICK, dict(WOOD, **IRON))
    c.rect(6, 16, 6, 28, C(T, 5)); c.rect(7, 16, 7, 28, C(T, 2)); c.rect(6, 24, 7, 25, C('thatch', 3))
    c.map(10, 18, HAT, {'a': C('thatch', 4), 'b': C('thatch', 3), 'c': C('thatch', 1), 'd': C('thatch', 4), 'e': C('thatch', 2)})
    c.rect(12, 16, 12, 18, C('plaster', 5)); c.dot(13, 18, C('plaster', 3))
    return hung(c)


def powder():
    """Black powder. The mark is for those who read; the cat's skull is for those who don't."""
    c, f = barrel(tones=-1)
    c.map(7, 10, ['.pppp.', 'pkppkp', 'pkppkp', '.pqqp.', '.pkkp.'], {'p': C('red', 3), 'q': C('red', 2), 'k': INK})
    c.map(10, 1, ['..t', '.t.', 't..'], {'t': C('thatch', 4)})
    return c, f


def rails(mask):
    """Two rails on their sleepers by which neighbours carry on (N 1, E 2, S 4, W 8); three ways meet on an iron plate."""
    c, yy, xx = canvas(18, 18)
    y, x = yy - 1., xx - 1.
    inside = (x >= 0) & (x < 16) & (y >= 0) & (y < 16)
    ways_ = [b for b in (1, 2, 4, 8) if mask & b]
    runs = []  # (across, along, where)
    corner = {3: (15.5, -.5), 6: (15.5, 15.5), 12: (-.5, 15.5), 9: (-.5, -.5)}
    if mask in corner:
        cx, cy = corner[mask]
        runs.append((np.hypot(x - cx, y - cy) - 8, np.arctan2(np.abs(y - cy), np.abs(x - cx)) * 8 * 16 / 12.57, inside))
    else:
        if mask & 5 or not mask:
            runs.append((x - 7.5, y, inside & ((y < 11) | bool(mask & 4)) & ((y > 4) | bool(mask & 1) | (not mask))))
        if mask & 10:
            runs.append((y - 7.5, x, inside & ((x < 11) | bool(mask & 2)) & ((x > 4) | bool(mask & 8))))
    for across, along, where in runs:
        tie = where & (np.abs(across) <= 5.6) & (along % 8 >= 1.5) & (along % 8 < 4.6)
        c.fill(tie, T, np.where(~move(tie, 1, 1), 4, np.where(~move(tie, -1, -1), 0, 2)))
    plate = (np.hypot(x - 7.5, y - 7.5) < 7.2) & (len(ways_) > 2)
    c.fill(plate, S, np.where(x + y < 11, 3, 2)); c.fill(plate & (np.hypot(x - 7.5, y - 7.5) > 6.2), S, np.where(x + y < 15, 4, 1))
    iron = np.zeros((18, 18), bool)
    for across, along, where in runs:
        iron |= where & (np.abs(np.abs(across) - 2.5) < .5 + 1e-6) & ((across > 0) | (np.abs(across + 2.5) < .5))
    c.fill((move(iron, 0, 1) | move(iron, 1, 0)) & ~iron & inside, S, 0)
    c.fill(iron, S, np.where((x + y * 3) % 13 < 3, 5, 4))
    if len(ways_) == 1:  # the end of the line: a baulk of timber across it
        flat = mask & 10
        a, b = (3, 12) if flat else (3, 12)
        k = {1: 10, 2: 4, 4: 4, 8: 10}[mask]
        box = (k, a, k + 2, b) if flat else (a, k, b, k + 2)
        c.rect(box[0] + 1, box[1] + 1, box[2] + 1, box[3] + 1, C(T, 3)); c.rect(box[0] + 1, box[1] + 1, box[2] + 1, box[1] + 1, C(T, 5)); c.rect(box[0] + 1, box[3] + 1, box[2] + 1, box[3] + 1, C(T, 0))
    return laid(c, cell=[1, 1])


def chips(seed, ramp, n=9, low=1):
    """Splinters of rock on the ground."""
    c = Cel(18, 18)
    g = rng(seed)
    for _ in range(n):
        c.map(int(g.integers(2, 13)), int(g.integers(3, 14)), [['ab', 'cd'], ['.a.', 'abc', '.d.'], ['ab.', 'cbd'], ['a', 'c']][int(g.integers(4))],
              {'a': C(ramp, low + 3), 'b': C(ramp, low + 2), 'c': C(ramp, low + 1), 'd': C(ramp, low - 1)})
    return laid(c)


def frame_gate(shut):
    """The ore cage's gate: a frame of timber, iron laths that fold away."""
    c, yy, xx = canvas(30, 38)
    c.rect(6, 7, 23, 36, INK)
    for x in range(6, 24):
        for y in range(7, 37):
            if (shut or x < 10) and ((x + y) % 7 == 0 or (x - y) % 7 == 0):
                c.dot(x, y, C(S, 4 if x < 15 else 2))
                if y < 36 and c.c[y + 1, x] == INK:
                    c.dot(x, y + 1, C(S, 0))
    if shut:
        for x in (6, 14, 22):
            c.rect(x, 7, x, 36, C(S, 4)); c.rect(x + 1, 7, x + 1, 36, C(S, 1))
        c.rect(12, 20, 17, 25, C('crown', 2)); c.rect(12, 20, 17, 20, C('crown', 4)); c.rect(14, 22, 15, 24, INK)
    for x in (2, 24):
        post(c, x, 6, 36, (4, 3, 2, 1))
    plank(c, 1, 2, 28, 6, 3); c.rect(1, 6, 28, 6, C(T, 0))
    for x, y in ((4, 4), (25, 4)):
        c.dot(x, y, C(S, 4)); c.dot(x + 1, y + 1, C(T, 1))
    return stand(c, cells=(1, 1) if shut else (0, 0))


def mine_things():
    out = {'rail_%d' % m: rails(m) for m in range(16)}
    out.update({'lamp': ([mine_lamp(k) for k in range(6)], {'foot': [9, 33], 'cells': [0, 0], 'lies': 'face', 'flame': [8, 13]}),
                'stair_down': stair_down('pit', step=T), 'stair_up': stair_up('pit', step=T), 'gate_shut': frame_gate(True), 'gate_open': frame_gate(False),
                'chest': chest(S, 'crown', False, 1), 'chest_open': chest(S, 'crown', True, 1), 'barrel': powder(), 'crate': crate(),
                'prop': timbering(True), 'beam': timbering(False), 'prop_free': prop_free(),
                'vein_1': vein('gold', 3, [(1, 10), (5, 15), (11, 17), (16, 25)], [(4, 12, 1.7), (7, 17, 2.7), (12, 18, 1.8), (13, 23, 2.3), (3, 18, 1.3)]),
                'vein_2': vein('iron', 8, [(1, 26), (6, 20), (10, 18), (16, 9)], [(5, 23, 2.6), (10, 19, 3.1), (13, 13, 2.2), (4, 18, 1.5), (14, 20, 1.5)]), 'vein_3': geode(),
                'cart_full': tub(True), 'cart_empty': tub(False), 'ore_heap': ore_heap(), 'winch': winch(), 'canary': canary(), 'tools': tools(),
                'rubble': chips(5, 'pit', 9, 1), 'crack_1': crack(0, C('pit', 1), C('pit', 4)), 'crack_2': crack(1, C('pit', 1), C('pit', 4)),
                'puddle_1': puddle(18, [(9, 9, 5.6, 3.4)], 12, 'water', ('pit', 0), 1)})
    c, m, xx, yy = rocky(11.5, 12, 9.5, 9, 24, 24, 'pit', 8, square=1.7)
    out['boulder'] = stand(c)
    return out


# ---- the ice cave

I = 'ice'


def prism(c, x, y, tall, w, lean, tones=(5, 3, 1), ramp=I, lit=None):
    """A crystal: one side in the light, one in the shade, a point. `lit`: (ramp, tone, tone) it shines with."""
    top = y - tall
    L = [(x - w / 2, y), (x + lean - w / 2, top + w * .8), (x + lean - w * .1, top), (x + w * .08, y)]
    R = [(x + w * .08, y), (x + lean - w * .1, top), (x + lean + w / 2, top + w * 1.1), (x + w / 2, y)]
    l, r = poly(c.h, c.w, L), poly(c.h, c.w, R)
    both = l | r
    c.fill(grow(both) & ~both & c.a, ramp, 0)
    c.fill(r, ramp, tones[1]); c.fill(r & ~move(r, -1, 0), ramp, tones[2]); c.fill(l, ramp, tones[0] - 1); c.fill(l & ~move(l, 1, 0), ramp, tones[0])
    if lit:
        c.glow = np.where(r, C(lit[0], lit[2]), np.where(l, C(lit[0], lit[1]), c.glow))
        c.glow = np.where(r & ~move(r, -1, 0), -1, c.glow)


def snowed(c, m, n=2):
    """Snow on the upper edges of `m`."""
    for k in range(n):
        top = m & move(~m, 0, k + 1) & (move(m, 0, k) if k else m)
        c.fill(top, I, 5 if k < n - 1 else 4)


def ice_lamp(frame):
    """A dish of seal oil set in the ice; the ice drinks the light and gives it back."""
    c, yy, xx = canvas(18, 34)
    q = np.hypot((xx - 8.5) / 7.6, (yy - 15.5) / 11.) + .05 * np.sin(xx * 1.9) + (0, .02, .04, .02, 0, -.02)[frame]
    streak = np.isin(xx, (3, 6, 11, 14))
    out = q < 1
    c.fill(out, I, np.where(q > .82, 2, 3) + streak)
    c.glow = np.where(q < .70, C('flame', 2), np.where(q < .86, C('tile', 4), c.glow))
    c.glow = np.where(streak & (q < .78), C('flame', 3), np.where(streak & (q < .94), C('tile', 5), c.glow))
    hole = (((xx - 8.5) / 4.6) ** 2 + ((yy - 14.) / 5.2) ** 2 <= 1) | ((np.abs(xx - 8.5) < 4.6) & (yy >= 14) & (yy <= 21))
    c.fill(grow(hole) & ~hole, I, np.where((xx < 9) & (yy < 18), 5, 4)); c.glow = np.where(grow(hole) & ~hole, C('flame', 4), c.glow)
    c.fill(hole, 'tile', 1)
    c.map(5, 20, ['abbbbbbc', '.abbbbc.', '..bccc..'], {'a': C('earth', 4), 'b': C('earth', 3), 'c': C('earth', 1)})
    c.rect(4, 23, 13, 24, C(I, 5)); c.rect(4, 24, 13, 24, C(I, 4))
    fire(c, 8.5, 19, frame, 8, 2.1)
    return framed(c)


def icicles(seed, spears):
    """(x, width, length): cones hung from the lip, light down their left side."""
    c, yy, xx = canvas(18, 34)
    for x, w, n in spears:
        for j in range(n):
            f = 1 - j / n
            half = w / 2 * f ** .8
            for i in range(int(round(x - half)), int(round(x + half)) + 1):
                u = (i - x) / max(half, .5)
                c.dot(i, 1 + j, C(I, 5 if u < -.25 or f < .12 else 4 if u < .35 else 2))
            c.dot(int(round(x + half)) + 1, 2 + j, C(I, 0))
    c.rect(1, 1, 16, 2, C(I, 5)); c.rect(1, 3, 16, 3, C(I, 4))
    return hung(c, line=False)


def mammoth():
    """It walked in here before there were kings. The ice is clear in this place, and its eye is open."""
    c, yy, xx = canvas(50, 34)
    n = noise(34, 50, 6, 91, 9) - .5
    pane_ = (np.abs(xx - 24.5) / 23.8) ** 3.4 + (np.abs(yy - 17.5) / 15.4) ** 3.4 + n * .22 < 1
    c.fill(pane_, I, np.where((xx + yy * .8 + n * 9) % 34 < 7, 4, 3))
    c.fill(pane_ & ~move(pane_, 1, 1), I, 5); c.fill(pane_ & ~move(pane_, -1, -1), I, 1)
    blob = lambda x, y, rx, ry: ellipse(34, 50, x, y, rx, ry)
    body = blob(33, 16, 11.5, 8) | blob(26, 13.5, 7, 7.4) | blob(19, 13, 5.6, 6.6) | blob(18.5, 8, 4, 3.4)
    coat = (yy > 19) & (yy < 24.5 + 2.4 * np.sin(xx * 1.7)) & (xx > 22) & (xx < 44)
    legs = np.zeros_like(body)
    for x, y1 in ((25, 31), (30, 29), (37, 29), (41, 31)):
        legs |= (np.abs(xx - x) < 2.1) & (yy > 19) & (yy < y1)
    trunk = np.zeros_like(body)
    for x, y, r in ((14.5, 15, 2.6), (13.5, 18, 2.3), (13, 21, 2), (13, 24, 1.8), (13.5, 27, 1.5), (15, 29, 1.2), (17, 29, 1.0)):
        trunk |= blob(x, y, r, 2.2)
    far = legs & ((np.abs(xx - 30) < 3) | (np.abs(xx - 37) < 3))
    c.fill(legs & pane_, I, 1); c.fill(far & pane_, I, 0)
    c.fill((body | coat | trunk) & pane_, I, 1)
    c.fill((blob(27, 9, 7, 3.6) | blob(18, 7.5, 3.4, 2.6) | blob(35, 11, 7, 3)) & body, I, 2)
    c.fill(coat & ~body & pane_, I, 0); c.fill(coat & (yy > 21), I, 0); c.fill((xx > 41) & body, I, 0)
    c.fill(blob(23.5, 13.5, 2.2, 3.6), I, 0); c.fill(blob(23, 12.5, 1.4, 2.4), I, 1)
    for pts, t in (([(15, 19), (10, 23), (6, 25), (3, 23), (3, 19)], 4), ([(17, 19), (13, 25), (9, 28), (5, 28), (4, 25)], 5)):
        for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
            c.line(x0, y0 + 1, x1, y1 + 1, C(I, t - 2)); c.line(x0, y0, x1, y1, C(I, t))
    c.dot(16, 12, C(I, 5)); c.dot(17, 12, INK); c.glow[12, 16] = C('flame', 3); c.glow[12, 17] = C('flame', 1)
    for x0, y0, k in ((46, 8, 9), (43, 4, 5)):  # the light on the ice, before all that
        for j in range(k):
            c.dot(x0 - j, y0 + j, C(I, 5)); c.dot(x0 + 1 - j, y0 + j, C(I, 4))
    c.line(29, 2, 31, 6, C(I, 5)); c.line(31, 6, 30, 9, C(I, 5)); c.line(31, 6, 35, 8, C(I, 4))
    return hung(c, line=False)


DRAGON = """
aa.......aaa......
.aab...aabbc......
..abbaabbc........
...abbbbbaaaa.....
..aabbbbbbbbaaaa..
.abbbkkbbbbbbbbbaa
.abbkkkkbbbbbbkbbb
..bbkkkbbbbcbbbbbc
..cbbbbbbccccccccc
...cbbbck.w.w.w.w.
....cbbbk.........
.....cbbbaaaaaaa..
......ccbbbbbbbbb.
........cccccccc..""".split()


def bones_ice():
    """A young dragon's, curled where it fell asleep."""
    c, yy, xx = canvas(56, 46)
    for k, (x, h, lean) in enumerate(((46, 15, 3), (40, 22, 4), (33, 27, 5), (26, 29, 5), (19, 26, 5))):
        rod(c, [(x + 3, 42), (x - lean + 1, 42 - h * .45), (x - lean + 3, 42 - h * .85), (x + 3, 42 - h)], 1.35, 'plaster', 3)
    rod(c, [(17, 15), (27, 12), (38, 16), (47, 25), (52, 35)], 1.7, 'plaster', 4)
    for x, y in ((21, 13), (26, 11), (31, 12), (36, 14), (41, 18), (45, 22), (49, 28)):
        c.rect(x, y - 3, x + 1, y - 1, C('plaster', 4)); c.dot(x + 1, y - 1, C('plaster', 1))
    c.c[41:] = -1
    c.outline(C(I, 0))
    c.map(3, 28, DRAGON, {'a': C('plaster', 5), 'b': C('plaster', 3), 'c': C('plaster', 1), 'k': INK, 'w': C('plaster', 5)})
    snowed(c, c.a & (yy < 30), 2)
    d = 40 + 2.2 * np.sin(xx / 5.2) + 1.2 * np.sin(xx / 2.3)
    m = (yy >= d) & (yy <= 43) & (np.abs(xx - 27.5) < 26 - (43 - yy) * .8)
    c.fill(m, I, np.where(yy < d + 1.2, 5, np.where(yy < 43, 4, 3)))
    return stand(c, cells=(3, 1), bed=m)


def crystal():
    """It has a light of its own, and no warmth."""
    c = Cel(36, 44)
    lit = ('water', 5, 4)
    prism(c, 25, 40, 20, 7, 5, (5, 3, 1), 'water', lit); prism(c, 9, 40, 17, 6, -5, (5, 3, 1), 'water', lit)
    prism(c, 17, 40, 35, 10, 1, (5, 4, 2), 'water', ('water', 5, 4)); prism(c, 24, 41, 11, 5, 2, (5, 3, 2), 'water', lit); prism(c, 11, 41, 11, 5, -2, (5, 4, 2), 'water', lit)
    c.line(17, 12, 14, 30, C('plaster', 5)); c.glow[12:31, 14:18] = np.where(c.c[12:31, 14:18] == C('plaster', 5), C('plaster', 5), c.glow[12:31, 14:18])
    yy, xx = np.mgrid[0:44, 0:36]
    m = (yy >= 38 + 1.4 * np.sin(xx / 3.)) & (yy <= 41) & (np.abs(xx - 17) < 14 - (41 - yy))
    c.fill(m, I, np.where(yy < 40, 5, 4))
    return stand(c, bed=m, flame=[17, 22])


def crystal_small():
    c = Cel(22, 24)
    prism(c, 14, 20, 11, 5, 3, (5, 3, 1), 'water', ('water', 5, 4)); prism(c, 6, 20, 9, 4, -2, (5, 3, 1), 'water', ('water', 5, 4)); prism(c, 10, 21, 16, 6, 0, (5, 4, 2), 'water', ('water', 5, 4))
    yy, xx = np.mgrid[0:24, 0:22]
    m = (yy >= 20) & (yy <= 21) & (np.abs(xx - 10) < 8 - (21 - yy))
    c.fill(m, I, np.where(yy < 21, 5, 4))
    return stand(c, bed=m, flame=[10, 14])


def pane(w, blobs):
    """Clear black ice in the floor: one sees a long way down."""
    c, yy, xx = canvas(w, 18)
    m = np.zeros((18, w), bool)
    for x, y, rx, ry in blobs:
        m |= ((xx - x) / rx) ** 2 + ((yy - y) / ry) ** 2 <= 1
    c.fill(grow(m), I, 5); c.fill(m, I, 1); c.fill(m & ~move(m, 0, 2), I, 0); c.fill(m & ~move(m, -1, -1), I, 2)
    x, y = int(blobs[0][0]), int(blobs[0][1])
    for k, n in ((-3, 5), (0, 3), (2, 5)):
        for j in range(n):
            if m[y + 2 - j, x + k + j]:
                c.dot(x + k + j, y + 2 - j, C(I, 3 if k else 4))
    return laid(c)


def drift(seed):
    """Snow the draught has laid down."""
    c, yy, xx = canvas(18, 18)
    n = noise(18, 18, 5, seed) - .5
    m = ((xx - 8.5) / 6.8) ** 2 + ((yy - 10) / 4.) ** 2 + n * .9 < 1
    m[:, [0, 1, -2, -1]] = False
    c.fill(m, I, 5); c.fill(m & ~move(m, 0, -1), I, 3); c.fill(m & ~move(m, 0, -2) & move(m, 0, -1), I, 4)
    c.dot(4, 4, C(I, 5)); c.dot(13, 5, C(I, 5))
    return laid(c)


def ice_things():
    c, m, xx, yy = rocky(13, 14, 11, 10.5, 28, 28, I, 5, (5, 4, 3, 2, 1), 2.6)
    # a fish in it, as surprised as on the day
    c.map(6, 11, ['...bbb.....', '.bbbbbbb..b', 'bwkbbbbbbbb', 'bkkbbcbbbbb', '.bobbbcbb.b', '...bbb.....'], {'b': C(I, 1), 'c': C(I, 2), 'w': C(I, 5), 'k': INK, 'o': C(I, 0)})
    for j in range(9):
        c.dot(19 - j, 6 + j, C(I, 5)) if m[6 + j, 19 - j] else None
    snowed(c, m & (yy < 9), 3)
    boulder = stand(c)

    def cold(piece, lid):
        """Snow on whatever has stood here a winter: `lid`, its rows from the top."""
        cel, facts = piece
        yy_, xx_ = np.mgrid[0:cel.h, 0:cel.w]
        inner = cel.a & (cel.c != INK)
        top = inner & (yy_ < 2 + lid + 1.4 * np.sin(xx_ * 1.1))
        cel.fill(top, I, np.where(yy_ < 1 + lid, 5, 4))
        return cel, facts
    return {'lamp': ([ice_lamp(k) for k in range(6)], {'foot': [9, 33], 'cells': [0, 0], 'lies': 'face', 'flame': [8, 15]}),
            'stair_down': stair_down(I), 'stair_up': stair_up(I), 'gate_shut': gate(I, True), 'gate_open': gate(I, False),
            'chest': cold(chest('timber', S, False, 2), 3), 'chest_open': chest('timber', S, True, 2), 'barrel': cold(barrel(tones=-1), 4), 'crate': cold(crate(tones=-1), 5), 'boulder': boulder,
            'icicles_1': icicles(1, [(3, 4, 13), (8, 5, 22), (13, 4, 10)]), 'icicles_2': icicles(2, [(4, 5, 17), (9, 3, 9), (14, 4, 15)]), 'icicles_3': icicles(3, [(2, 3, 7), (6, 4, 11), (12, 6, 26)]),
            'frozen': mammoth(), 'bones': bones_ice(), 'crystal': crystal(), 'crystal_small': crystal_small(), 'plate_1': pane(18, [(7.5, 8, 5, 4), (10.5, 10, 4.4, 3.6)]), 'plate_2': pane(34, [(11, 8, 8, 5), (21, 10, 9, 4.6)]),
            'crack_1': crack(0, C(I, 1), C(I, 5)), 'crack_2': crack(1, C(I, 1), C(I, 5)), 'drift_1': drift(6), 'drift_2': drift(13)}


# ---- the kings' vault

R, G = 'regal', 'crown'
GOLD = {'x': C(G, 0), 'z': C(G, 1), 'g': C(G, 2), 'y': C(G, 3), 'Y': C(G, 4), 'W': C(G, 5), 'k': INK,
        'r': C('red', 2), 'R': C('red', 3), 'q': C('red', 1), 'b': C('blue', 2), 'B': C('blue', 3), 'l': C('water', 3), 'L': C('water', 5)}
ARM = """
........gYYYyz..
........zyggz...
.........54.....
.........54.....
.......yYYYyg...
......yYYyyygz..
......YzzWYyyz..
......yYYyyygz..
......YzzWYyyz..
......yYYyyygz..
......gyzgzzz...
.....yYyg54.....
....RYYgz54.....
...RRrrqz.4.....
...Rrrqq........
.yYYyrqz........
yYYyyyg.........
yYyzzyg.........
yyyyygz.........
gyygggz.........
.gggzz..........""".split()


def king_lamp(frame):
    """A golden arm comes out of the wall and holds the torch. It has never tired; it does not look as if it would let go."""
    c, yy, xx = canvas(18, 34)
    c.map(1, 11, ARM, dict(GOLD, **{'5': C(T, 4), '4': C(T, 2)}))
    c.outline()
    fire(c, 11, 11, frame, 9, 3)
    return framed(c)


KING = """
..y...yy...y..
.yYy.yYYy.yYz.
.yYYyyYYyyYYz.
.gyyyyyyyyygz.
.zzzzzzzzzzzz.
..abbbbbbbbc..
.abbbbbbbbbbc.
.abcccbbcccbc.
.abkkkbbkkkbc.
.abbbbabbbbbc.
.cabbbabbbbcc.
.cbbbbabcbbbc.
.cabbaabbcbac.
..cakkkkkkac..
..cabbaabbac..
..ccababbacc..
...cabababc...
....cababc....
.....cccc.....""".split()
CARVED = dict(GOLD, a=C(R, 5), b=C(R, 3), c=C(R, 1), k=C(R, 0))


def awake():
    """The same king as on the wall, `on` face_3. This one has opened his eyes."""
    c = Cel(18, 34)
    for x, look_ in ((5, 'kkk/kYW/zyk'), (10, 'kkk/kYW/zyk')):
        c.map(x, 14, look_.split('/'), {'k': INK, 'z': C(R, 1), 'y': (C(G, 2), C('flame', 1)), 'Y': (C(G, 3), C('flame', 2)), 'W': (C(G, 5), C('flame', 4))})
    return hung(c, line=False, on=[3, 0])


ARMOUR = """
.......rRr........i.
......rRRrq......iIj
.......rqq.......iIj
......kkkkk.....iiIj
.....kIIiijk...iIIij
.....kIiiijk..iIIiij
.....kgYygzk..jiiiij
.....kkkkkkk....jIj.
.....kIkikjk.....4..
.....kIiiijk.....4..
......kiijk......4..
...kkkkgzzkkkk...4..
..kIiigkkkgiijk..4..
.kIIiijgYgIIiijk.4..
.kIiijIIYijIiijk.4..
.kgYgkIIiijkgYzk.4..
..kIikIiiijkIijk.4..
..kIikIiiijkIijkk4..
..kgzkgYygzkgzkIij..
..kIikkkkkkkIIiiij..
..kIikrqkrqk.kkkj...
..kggkrqkrqk.....4..
...kkkrqkrqk.....4..
.....kIijIijk....4..
.....kIijIijk....4..
.....kgYzgYzk....4..
.....kIijIijk....4..
.....kIijIijk....4..
.....kIijIijk....4..
....kIiijIiijk...4..
....kkkkkkkkkk...4..""".split()
TURNED = """
.........rRr........
........rRRrq.......
.........rqq........
.....kkkkkk.........
....kIIiiijk........
...kIiiiiijk........
...kgYygyggzk.......
...kEkEkkiijk.......
...kIkikkiijk.......
....kIiiiijk........
.....kkiijk.........""".split()


def armour(turned):
    """Nobody in it: they were emptied and set here to keep watch. `turned`: this one was looking the other way before."""
    c = Cel(26, 42)
    key_ = dict(GOLD, **IRON)
    key_.update({'4': C(T, 3), 'E': (C('flame', 0), C('flame', 2))})
    c.map(3, 1, (TURNED if turned else ARMOUR[:11]) + ARMOUR[11:], key_)
    if turned:  # its halberd did not move
        c.map(3, 1, [row[:13].replace(row[:13], '.' * 13) + row[13:] for row in ARMOUR[:11]], key_)
    c.rect(4, 32, 21, 38, C(R, 2)); c.rect(4, 32, 21, 33, C(R, 4)); c.rect(4, 32, 21, 32, C(R, 5)); c.rect(4, 35, 21, 35, C(G, 3)); c.rect(14, 35, 21, 35, C(G, 2)); c.rect(4, 38, 21, 38, C(R, 1)); c.rect(20, 34, 21, 38, C(R, 1))
    c.map(8, 31, ['.kkkkkkkk.'], {'k': C(R, 1)})
    return stand(c, foot=13)


def urn():
    """What was left of a queen's reign: honey, letters, one glove."""
    c, yy, xx = canvas(22, 28)
    half = np.interp(np.arange(28), [2, 4, 5, 7, 8, 12, 17, 22, 24, 25, 26], [1.4, 2.4, 4.4, 4.6, 3.4, 7.4, 7.2, 3.6, 3.4, 5.4, 5.6])[:, None]
    m = (yy >= 2) & (yy <= 26) & (np.abs(xx - 10.5) <= half)
    f = (xx - 10.5) / half
    c.fill(m, R, np.select([f < -.72, f < -.3, f < .3, f < .72], [4, 5, 3, 2], 1))
    for y, t in ((5, 4), (6, 3), (7, 1), (12, 3), (13, 2), (18, 3), (25, 4), (26, 2)):
        c.fill(m & (yy == y), G, np.select([f < -.3, f < .3], [t, t - 1], t - 2))
    c.fill(m & (yy < 5), G, np.where(xx < 11, 4, 2))
    for x in range(4, 18, 3):  # a row of small flames round its belly
        c.dot(x, 16, C(G, 3)); c.dot(x, 15, C(G, 4)); c.dot(x + 1, 16, C(G, 2))
    for s_ in (-1, 1):
        rod(c, [(10.5 + s_ * 4, 9), (10.5 + s_ * 8, 9), (10.5 + s_ * 8, 13)], .6, G, 3)
    return stand(c)


CROWN = """
..W..Y..z..
.yy.YYz.zz.
.yYyyYzyyz.
.yYYYYYyyz.
.yrYbYrybz.
.gzzzzzzzx.""".split()


def column():
    """Between two kings: a flat column, fluted, gold at its head and at its foot."""
    c, yy, xx = canvas(18, 34)
    for i, t in enumerate((4, 3, 1, 4, 3, 1, 4, 2, 1, 0)):
        c.rect(4 + i, 9, 4 + i, 27, C(R, t))
    c.rect(3, 8, 3, 32, C(R, 0)); c.rect(14, 8, 15, 32, C(R, 0))
    for y, a, b, t in ((1, 1, 16, 4), (2, 1, 16, 3), (3, 1, 16, 1), (4, 2, 15, 3), (5, 2, 15, 4), (6, 3, 14, 2), (7, 4, 13, 3), (8, 4, 13, 1), (27, 4, 13, 3), (28, 3, 14, 4), (29, 3, 14, 2)):
        c.rect(a, y, b, y, C(G, t)); c.rect((a + b) // 2 + 2, y, b, y, C(G, t - 1))
    for x in (2, 13):  # its two scrolls
        c.map(x, 4, ['Yyy', 'YzY', '.yz'], GOLD)
    c.rect(2, 30, 15, 32, C(R, 3)); c.rect(2, 30, 15, 30, C(R, 5)); c.rect(12, 31, 15, 32, C(R, 1)); c.rect(2, 32, 15, 32, C(R, 1))
    return hung(c, line=False)


MOUSE = """
....W.W..
....YYY..
...nn.nn.
...nmmmn.
...mkmkm.
t.mMmmmmp
tmMMmmmm.
.ttmmmm..""".split()
CUP = """
yYYYYyz
gyYyygz
.yYyyz.
..yyz..
...y...
..yyz..
.yYyygz""".split()


def hoard():
    """Gold, as a dragon left it: with the hollow it slept in. The heir to all this has found a ring that fits."""
    c, yy, xx = canvas(44, 36)
    g = rng(91)
    top = lambda x: 15 + ((x - 21) / 19.) ** 2 * 14 + 3.4 * np.exp(-((x - 25) / 5.) ** 2) - 2 * np.exp(-((x - 13) / 4.) ** 2)
    m = (yy >= top(xx)) & (yy <= 32) & (xx >= 3) & (xx <= 40)
    c.fill(m, G, np.where(xx < 18, 2, 1))
    for y in range(12, 33, 2):
        for x in range(2 + (y // 2) % 2 * 2, 40, 4):
            px, py = x + int(g.integers(-1, 2)), y + int(g.integers(-1, 1))
            if top(px + 1) - 1 <= py <= 31 and 3 <= px <= 37:
                t = 1 if px < 22 else 0
                c.map(px, py, [['.ab.', 'abbc', '.cc.'], ['abbc', '.cc.'], ['ab', 'bc', 'c.']][int(g.choice([0, 0, 1, 2]))], {'a': C(G, 4 + t), 'b': C(G, 2 + t), 'c': C(G, t)})
    c.fill(c.a & (yy > 32), G, 1); c.c[33:] = -1
    c.map(27, 12, CROWN, dict(GOLD)); c.map(5, 19, CUP, GOLD)
    c.line(33, 8, 36, 22, C(S, 4)); c.line(34, 8, 37, 22, C(S, 2)); c.map(30, 5, ['y..Y.', '.yYYz', '..gz.'], GOLD); c.map(32, 1, ['.Y.', 'YrY', '.y.', '.y.'], GOLD)
    for x, y, k in ((18, 27, 'r'), (28, 28, 'b'), (11, 30, 'l'), (35, 27, 'r')):
        c.map(x, y, ['.%s.' % k.upper(), '%s%s%s' % (k.upper(), k, k), '.%s.' % k], GOLD)
    c.map(14, 5, MOUSE, dict(GOLD, m=C(S, 2), M=C(S, 3), n=C('petal', 2), p=C('petal', 2), t=C('petal', 1)))
    for x, y in ((9, 20), (30, 13), (22, 22), (16, 30), (36, 24), (25, 30)):
        if c.c[y, x] >= 0:
            shining(c, x, y, G, 5)
    return stand(c, cells=(2, 1))


def throne():
    """Too big for any of them. The spiders have had it longer than the kings."""
    c, yy, xx = canvas(38, 54)
    c.rect(2, 44, 35, 50, C(R, 2)); c.rect(2, 44, 35, 45, C(R, 4)); c.rect(2, 47, 35, 47, C(G, 2)); c.rect(2, 47, 18, 47, C(G, 3)); c.rect(2, 50, 35, 50, C(R, 1)); c.rect(33, 45, 35, 50, C(R, 1))
    back = (np.abs(xx - 18.5) < 10.6) & (yy >= 8) & (yy <= 40) | (np.hypot((xx - 18.5) / 10.6, (yy - 9) / 6.4) < 1)
    c.fill(back, G, np.where(xx < 18, 3, 2)); c.fill(back & ~move(back, 1, 1), G, 5); c.fill(back & ~move(back, -1, 0), G, 0)
    inner = (np.abs(xx - 18.5) < 7.4) & (yy >= 10) & (yy <= 34) | (np.hypot((xx - 18.5) / 7.4, (yy - 11) / 4.4) < 1)
    c.fill(grow(inner), G, 0)
    c.fill(inner, 'red', np.where((xx - 18.5) + (yy - 20) * .3 < -4, 2, 1)); c.fill(inner & ~move(inner, 1, 1), 'red', 0)
    for y in (14, 20, 26):  # buttons
        for x in (14, 18, 22):
            c.dot(x + (y == 20) * 2, y, C('red', 0)); c.dot(x + (y == 20) * 2, y - 1, C('red', 3))
    c.rect(9, 33, 28, 38, C('red', 2)); c.rect(9, 33, 28, 34, C('red', 3)); c.fill((yy >= 33) & (yy < 35) & (np.abs(xx - 17.5) < 5), 'red', 1); c.rect(9, 38, 28, 38, C('red', 0))
    c.rect(8, 39, 29, 43, C(G, 2)); c.rect(8, 39, 29, 39, C(G, 4)); c.rect(8, 43, 29, 43, C(G, 0))
    for x in (4, 27):  # arms that end in a dragon's head
        c.rect(x, 27, x + 6, 43, C(G, 2)); c.rect(x, 27, x, 43, C(G, 4)); c.rect(x + 6, 28, x + 6, 43, C(G, 0)); c.rect(x, 26, x + 6, 28, C(G, 4)); c.rect(x + 1, 28, x + 6, 28, C(G, 1))
        c.map(x - 1, 23, ['Y.....z.', 'yY...yz.', '.yYyyyz.', '.yryyrz.', '.yYyyyz.', '..YWWz..', '...zz...'], GOLD)
    c.map(13, 1, ['....W....', '.Y.YYy.y.', '.YyYYyyz.', 'YYrYBYryz', 'gyyyyyygz'], GOLD)
    for x0, y0 in ((8, 6), (27, 6)):
        c.map(x0 - 1, y0 - 3, ['.Y.', 'YYz', '.y.'], GOLD)
    for pts in ([(10, 26), (13, 30), (11, 34)], [(10, 22), (16, 27), (10, 37)]):  # the spider's
        for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
            c.line(x0, y0, x1, y1, C(S, 4))
    c.line(9, 24, 15, 33, C(S, 3))
    return stand(c, cells=(2, 1))


def carpet(k):
    """The kings' red, nine pieces row by row; its ends have a fringe."""
    col, row = (k - 1) % 3, (k - 1) // 3
    y, x = np.mgrid[0:16, 0:16]
    far = np.full((16, 16), 99)
    side = np.minimum(x if col == 0 else far, 15 - x if col == 2 else far)
    end = np.minimum(y if row == 0 else far, 15 - y if row == 2 else far)
    d = np.minimum(side, end - 2)
    a = np.abs(x - 7.5) + np.abs(y - 7.5)
    code = np.where(((x + y) % 16 == 0) | ((x - y) % 16 == 15), C('red', 0), C('red', 1))
    code = np.where(a < 4, C('red', 2), np.where(a < 5, C('red', 0), code))
    code = np.where(a < 2, C(G, 2), code)
    code = np.select([d == 0, d == 1, d == 2, d == 3, d == 4, d == 5], [C('red', 0), C(G, 1), C(G, 3), C(G, 2), C('red', 0), C('red', 2)], code)
    c = tile_of(np.where(d >= 0, code, np.where((x % 2 == 0) & (side >= 1), np.where(end == 0, C(G, 1), C(G, 3)), -1)))
    return laid(c, cell=[1, 1])


def tile_of(code):
    c = Cel(18, 18)
    c.c[1:-1, 1:-1] = code
    return c


def gold_dust(seed, coins):
    """It gets everywhere."""
    c = Cel(18, 18)
    g = rng(seed)
    for _ in range(14):
        c.dot(8.5 + g.normal(0, 3.2), 9 + g.normal(0, 2.6), C(G, int(g.choice([2, 3, 3, 4]))))
    for x, y in coins:
        c.map(x, y, ['.ab.', 'abbc', '.cc.'], {'a': C(G, 5), 'b': C(G, 3), 'c': C(G, 1)})
        shining(c, x + 1, y, G, 5)
    return laid(c)


def fallen():
    """One of the kings' heads, come off its wall. It landed on its good side."""
    rows = [''.join(r) for r in zip(*[row for row in KING[::-1]])]
    c = Cel(26, 22)
    c.map(3, 4, [r.ljust(19, '.') for r in rows], CARVED)
    c.c[4:8, 19:23] = -1
    return stand(c)


def vault_things():
    def gilded(piece):
        """Gold corners, and the seal nobody broke."""
        cel, facts = piece
        for x, y in ((2, 2), (cel.w - 5, 2), (2, cel.h - 5), (cel.w - 5, cel.h - 5)):
            cel.map(x, y, ['YYy', 'Yyg', 'ygz'], GOLD)
        cel.map(cel.w // 2 - 2, cel.h // 2, ['.rR.', 'rRrq', 'rrqq', '.qq.'], GOLD)
        return cel, facts
    trim = (G, 3)
    out = {'carpet_%d' % k: carpet(k) for k in range(1, 10)}
    out.update({'lamp': ([king_lamp(k) for k in range(6)], {'foot': [9, 33], 'cells': [0, 0], 'lies': 'face', 'flame': [11, 7]}),
                'stair_down': stair_down(R, trim=trim), 'stair_up': stair_up(R, trim=trim), 'gate_shut': gate(R, True, (G, 2), ('red', 2)), 'gate_open': gate(R, False, (G, 2)),
                'chest': chest('red', G, False, 1), 'chest_open': chest('red', G, True, 1, inside=(G, 3)), 'barrel': barrel('pit', 0, G), 'crate': gilded(crate('pit')), 'boulder': fallen(),
                'armour': armour(False), 'armour_turned': armour(True), 'urn': urn(), 'banner': banner(('red', 1), KINGS, 6, False, G, G), 'pilaster': column(), 'king_awake': awake(),
                'gold_heap': hoard(), 'throne': throne(), 'dust_1': gold_dust(1, [(4, 5), (10, 10)]), 'dust_2': gold_dust(5, [(8, 6)]), 'crack_1': crack(0, C(R, 0), C(R, 4))})
    return out
