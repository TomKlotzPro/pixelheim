"""What stands, hangs and lies under the ground: what every place has in its own matter, then each place's own."""
from things_shapes import *
from dungeon_rock import moss, framed, stone

T = 'soil'  # wood that has been down here a long while

IRON = {'i': C('stone', 2), 'I': C('stone', 4), 'j': C('stone', 1), 'J': C('stone', 0), 'k': INK}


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


# ---- what every place has


def stair_down(ramp, lip=3, trim=None, step=None):
    """Steps that go away from us into the dark, each lower and darker than the last, hollowed where everybody has trodden."""
    c, yy, xx = canvas(34, 34)
    c.rect(1, 1, 32, 32, C(ramp, 0))
    g = rng(41)
    for x0, x1 in ((1, 10), (10, 23), (23, 33)):
        stone(c, [(x0 + .3, .6), (x1 - .9, .6), (x1 - .9, 4.6), (x0 + .3, 4.6)], ramp, lip, 410 + x0, turn=.3, chip=.5)
    for left, cuts in ((True, (5.6, 13, 24, 33)), (False, (5.6, 17, 26, 33))):
        for y0, y1 in zip(cuts, cuts[1:]):
            x0, x1 = (.6, 4.6 - (y0 > 20) * .8) if left else (28.4 + (y0 > 20) * .8, 32.4)
            stone(c, [(x0, y0), (x1, y0), (x1, y1 - 1), (x0, y1 - 1)], ramp, lip - (not left), 420 + int(y0) + left, turn=.4, chip=.5)
    c.rect(5, 5, 28, 32, INK)
    r, y = step or ramp, 32
    for k, tall in enumerate((7, 6, 5, 4, 3)):
        a, b, t = 5 + k * 3 // 2, 28 - k * 3 // 2, lip + 1 - k
        for x in range(a, b + 1):
            hollow = int(round(1.5 * np.sin(np.pi * (x - a) / (b - a)) ** 2)) if tall > 3 else 0
            y0 = y - tall + 2 + hollow
            shade = 1 if x > b - 4 + k // 2 else 0
            c.rect(x, y0, x, y, C(r, max(0, t - shade)))
            c.dot(x, y0, C(r, t if shade else t + 1))
        if tall > 4:
            x = int(g.integers(a + 3, b - 6)); c.rect(x, y - tall + 2, x + 1, y - tall + 3 + k % 2, INK)
        y -= tall
    for x, y0, t in ((9, 24, 1), (21, 30, 2), (23, 24, 1)):  # what has rolled down it
        c.map(x, y0, ['ab', 'bk'], {'a': C(ramp, t + 1), 'b': C(ramp, t), 'k': INK})
    if trim:
        for x in range(3, 31):
            if (x * 7) % 23 > 5:
                c.dot(x, 3, C(*trim))
        for y in range(4, 32):
            if (y * 5) % 19 > 6:
                c.dot(3, y, C(*trim)); c.dot(30, y, C(trim[0], trim[1] - 1))
    return c, {'foot': [17, 33], 'cells': [2, 2], 'lies': 'stand', 'cell': [1, 1]}


def stair_up(ramp, lip=3, trim=None, step=None, near='fen'):
    """Steps that climb away from us to a doorway, and the day in it: a pale sky, far hills, what grows at the threshold."""
    c, yy, xx = canvas(34, 52)
    hole = doorway(c, 16.5, 14, 9.6, 9, 50, 5.4, ramp, lip, 51)
    if trim:
        c.fill(grow(hole) & ~hole & (yy < 28) & (noise(52, 34, 5, 52) > .36), *trim)
    sky = hole & (yy < 29)
    x = xx - 16.5
    day = lambda m, r, t: (c.fill(m, r, t), c.glow.__setitem__(m, c.c[m]))
    day(sky, 'mist', np.where(yy < 11 + 1.2 * np.sin(x / 2.6), 2, 3)); day(sky & (yy >= 11) & (np.abs(yy - 15 - .16 * x) < 1.2 - (np.abs(x - 2) > 4)), 'mist', 4)
    day(sky & (yy > 20 - 2.6 * np.exp(-((x + 5) / 4.) ** 2) + .1 * x), 'mist', 1)
    day(sky & (yy > 23.4 + 1.4 * np.sin(x / 3 + 1)), 'mist', 0)
    for px, n in ((8, 4), (9, 6), (10, 3), (13, 2), (18, 3), (20, 2), (22, 4), (23, 7), (24, 5), (25, 3)):
        for j in range(n):
            if hole[27 - j, px]:
                c.dot(px, 27 - j, C(near, 2 if j < n - 1 else 3)); c.glow[27 - j, px] = c.c[27 - j, px]
    r, y = step or ramp, 50
    for k, tall in enumerate((5, 5, 5, 4, 4)):  # nearest first: each is a little nearer to the day
        t = (1, 1, 2, 2, 3)[k]
        for px in range(7, 27):
            worn_ = int(round(1.3 * np.sin(np.pi * (px - 7) / 19) ** 2))
            y0, right = y - tall + 1 + worn_, px > 23
            c.rect(px, y - tall + 1, px, y, C(r, max(0, t - 1))); c.rect(px, y0, px, y0 + 1, C(r, t + 1 - right)); c.dot(px, y, C(r, 0)); c.rect(px, y0 + 2, px, y - 1, C(r, t - right))
        y -= tall
    c.rect(9, y + 1, 24, y + 1, C('mist', 2)); c.glow[y + 1, 9:25] = C('mist', 2); c.rect(11, y + 5, 20, y + 5, C('mist', 1)); c.glow[y + 5, 11:21] = C('mist', 1)
    c.outline()
    return framed(c), {'foot': [17, 51], 'cells': [2, 2], 'lies': 'stand'}


def gate(ramp, shut, bar=('blackiron', 3), lock=('oldgold', 2), lip=3, trim=None):
    """An arch one cell wide in the rock; its bars let down, or drawn up into it."""
    c, yy, xx = canvas(30, 38)
    hole = doorway(c, 14.5, 14, 8.6, 9, 36, 4.4, ramp, lip, 31)
    if trim:
        c.fill(grow(hole) & ~hole & (yy < 37) & (noise(38, 30, 5, 32) > .36), *trim)
    c.fill(hole & (xx > 21) & (yy > 10), ramp, 0)
    r, t = bar
    for k, x in enumerate((8, 12, 16, 20)):
        y0, y1 = (5, 36) if shut else (5, (11, 9, 11, 10)[k])
        for y in range(y0, y1 + 1):
            bent = 1 if shut and k == 2 and 23 < y < 31 else 0
            if hole[y, x]:
                c.dot(x + bent, y, C('rust', 2) if (k, y // 4) in ((0, 7), (1, 3), (2, 8), (3, 5)) else C(r, t + 1 if y < 24 else t)); c.dot(x + 1 + bent, y, C(r, 0)) if hole[y, x + 1] else None
        if not shut:
            c.dot(x, y1 + 1, C(r, t))
    for y in (14, 29) if shut else (7,):
        for x in range(6, 24):
            if hole[y, x]:
                c.dot(x, y, C(r, t + 1) if (x + y) % 17 else C('rust', 2)); c.dot(x, y + 1, C(r, 0))
    if shut:
        c.rect(12, 19, 17, 25, INK); c.rect(13, 20, 16, 24, C(*lock)); c.rect(13, 20, 16, 20, C(lock[0], lock[1] + 1)); c.rect(16, 21, 16, 24, C(lock[0], lock[1] - 1)); c.rect(14, 22, 14, 23, INK)
    return stand(c, cells=(1, 1) if shut else (0, 0))


def chest(wood, band, is_open, tones=3):
    """A chest that has been carried a long way: two iron bands, irons on its corners, a lid that has sunk a little. `wood` and `band`: its matters."""
    key = dict({'k': INK, 'l': C(band, 0)}, **{k: C(wood, max(0, tones + d)) for k, d in zip('abcde', (2, 1, 0, -1, -2))}, **{k: C(band, t) for k, t in zip('HIJKL', (5, 4, 3, 2, 1))})
    key.update({k: C('oldgold', t) for k, t in zip('Gygz', (4, 3, 2, 1))})
    rows = CHEST_LID + CHEST[9:] if is_open else CHEST
    c = canvas(22, len(rows) + 4)[0]
    c.map(2, 2, rows, key)
    if is_open:  # a coin or two catches what light there is
        for y, row in enumerate(rows):
            for x, k in enumerate(row):
                if k == 'G':
                    c.glow[y + 2, x + 2] = key['G']
    return stand(c)


def barrel(wood=T, tones=0):
    c, yy, xx = canvas(20, 24)
    drum(c, 9.5, 4, 22, 6.2, 1.8, hoops=(7, 8, 17, 18), ramp=wood, lift=tones)
    top = ellipse(24, 20, 9.5, 4, 6.6, 2.4)
    c.fill(top, wood, np.where(xx + yy < 12, 4 + tones, 3 + tones)); c.fill(ellipse(24, 20, 9.5, 4, 4.6, 1.4), wood, 1 + tones)
    c.fill(ellipse(24, 20, 9.5, 4.4, 4.2, 1.1), wood, 2 + tones)
    return stand(c)


def crate(wood=T, tones=0):
    """Two boards of its front have sprung, and its foot has stood in the wet."""
    c, yy, xx = canvas(20, 22)
    c.rect(2, 3, 17, 20, C(wood, 2 + tones))
    c.rect(2, 3, 17, 7, C(wood, 4 + tones)); c.rect(3, 5, 16, 5, C(wood, 3 + tones)); c.rect(2, 7, 17, 7, C(wood, 1 + tones))  # its lid, from above
    c.line(11, 3, 12, 6, C(wood, 1 + tones))
    for k in range(3):
        plank(c, 4, 9 + k * 4, 15, 12 + k * 4, 3 + tones - (k == 1), wood)
    c.fill(poly(22, 20, [(10, 13), (15, 13), (15, 15), (12, 16), (11, 14.6)]), wood, 0); c.dot(11, 13, C(wood, 1 + tones)); c.line(12, 16, 14, 16, C(wood, 4 + tones))
    for i in range(10):  # the brace
        c.dot(5 + i, 19 - i, C(wood, 4 + tones)); c.dot(6 + i, 19 - i, C(wood, 2 + tones)); c.dot(6 + i, 20 - i, C(wood, 1 + tones))
    post(c, 2, 8, 20, (4 + tones, 3 + tones, 1 + tones), wood); post(c, 15, 8, 20, (4 + tones, 3 + tones, 1 + tones), wood)
    c.rect(2, 8, 17, 8, C(wood, 4 + tones)); c.rect(2, 20, 17, 20, C(wood, 1 + tones))
    c.shade((yy >= 18) & (yy < 20 + np.sin(xx * .9)) & c.a, -1)
    for x, y in ((3, 10), (3, 18), (16, 10), (16, 18)):
        c.dot(x, y, C('blackiron', 2))
    return stand(c)


def torch(frame, cuff=S, flame='flame'):
    """A torch in an iron cuff, on a wall."""
    c, yy, xx = canvas(18, 34)
    post(c, 7, 15, 25, (4, 3, 1), T)
    c.rect(6, 13, 11, 15, C(cuff, 2)); c.rect(6, 13, 11, 13, C(cuff, 4)); c.rect(10, 14, 11, 15, C(cuff, 1))
    c.rect(5, 20, 11, 21, C(cuff, 1)); c.rect(5, 20, 8, 20, C(cuff, 3)); c.rect(7, 26, 8, 26, C(cuff, 1))
    c.outline()
    fire(c, 8.5, 13, frame, 9, 3.3, flame)
    return framed(c)


# ---- the sea cave

BRASS = {'g': C('oldgold', 3), 'G': C('oldgold', 5), 'd': C('oldgold', 2), 'D': C('oldgold', 1), 'k': INK, 'i': C('stone', 2), 'I': C('stone', 4), 'j': C('stone', 1)}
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
            c.dot(px, top + j, C('fen', 3 if j % 7 < 4 else 2)); c.dot(px + 1, top + j, C('fen', 1 if j % 4 else 2))
            if j % 4 == 2 and j < n - 2:  # a leaf to one side
                s = -1 if (j // 4 + k) % 2 else 2
                c.dot(px + s, top + j, C('fen', 4 if j < 6 else 3)); c.dot(px + s, top + j + 1, C('fen', 2))
        c.dot(px, top + n, C('fen', 2))
    c.c = np.where(move(c.a, 1, 1) & ~c.a, C('reef', 0), c.c)
    return hung(c, line=False)


STAR = """
....a....
....b....
...abb...
aabbbbbcc
..bbbcc..
..abbbc..
..bb.bc..
.ab...cc.
.b.....c.""".split()
def shells():
    """Mussels, a hand's width of them, where the rock was."""
    c = Cel(18, 18)
    key_ = {'a': C('slate', 4), 'b': C('slate', 2), 'c': C('slate', 1), 'd': C('slate', 0), 'p': C('cinders', 5), 'q': C('cinders', 3)}
    c.map(3, 5, ['..aab......', '.abbc..aab.', 'abbcd.abbcd', 'bbcd..abcd.', '.dd.aabcd..', '...abbccd..', '...bbccd...', 'pq..ddd.pq.'], key_)
    c.outline(C('silt', 1))
    return laid(c)


def starfish():
    c = Cel(18, 18)
    c.map(5, 5, STAR, {'a': C('rust', 3), 'b': C('rust', 2), 'c': C('rust', 1)})
    c.outline(C('silt', 1))
    return laid(c)


def puddle(w, blobs, seed, ramp='slate', rim=('silt', 1), tone=1):
    """Water left behind: a dark shore, one calm tone, the light in level strokes."""
    c, yy, xx = canvas(w, 18)
    n = noise(18, w, 5, seed) - .5
    m = np.zeros((18, w), bool)
    for x, y, rx, ry in blobs:
        m |= ((xx - x) / rx) ** 2 + ((yy - y) / ry) ** 2 + n * .9 < 1
    m[:, [0, 1, -2, -1]] = False; m[[0, 1, -2, -1]] = False
    c.fill(grow(m), *rim); c.fill(m, ramp, tone); c.fill(m & ~move(m, 0, 1), ramp, tone - 1)
    x0, x1 = np.nonzero(m.any(0))[0][[0, -1]]
    y = int(np.nonzero(m.any(1))[0].mean())
    for dy, a, b, t in ((0, .16, .5, 3), (2, .5, .8, 2), (-2, .52, .7, 1)):
        for x in range(int(x0 + (x1 - x0) * a), int(x0 + (x1 - x0) * b)):
            if m[y + dy, x]:
                c.dot(x, y + dy, C(ramp, tone + t))
    return laid(c)


def net():
    """A net hung to dry by somebody who meant to come back; a glass float still in it."""
    c, yy, xx = canvas(34, 34)
    top = lambda x: 5 + 3.4 * np.sin(np.pi * (x - 2) / 30)
    foot = lambda x: 25 + 3 * np.sin(np.pi * (x - 2) / 30) - 3.5 * np.sin(np.pi * (x - 2) / 10) ** 2
    m = (yy >= top(xx)) & (yy <= foot(xx)) & (xx >= 2) & (xx <= 31)
    u, v = (xx + yy) % 6, (xx - yy) % 6
    c.fill(m & ((u == 0) | (v == 0)), 'cinders', np.where((u == 0) & (v == 0), 4, np.where(xx < 16, 3, 2)))
    for x in range(2, 32):
        c.dot(x, round(top(x)), C('cinders', 4)); c.dot(x, round(top(x)) + 1, C('cinders', 1))
    for x, y in ((2, 5), (31, 5), (16, 8)):
        c.rect(x - 1, y - 2, x, y, C('timber', 4)); c.dot(x, y, C('timber', 1))
    ball(c, 23, 21, 3.4, 3.4, 'reef', (4, 3, 2, 1))
    c.dot(22, 19, C('water', 5))
    for x, y in ((6, 27), (12, 24), (28, 27)):
        c.rect(x, y, x + 1, y + 1, C('cinders', 2)); c.dot(x, y, C('cinders', 4))
    return hung(c, line=False)


def rib(w=26, h=50):
    """One rib of a ship, standing out of the sand, as whales' do."""
    c, yy, xx = canvas(w, h)
    pts = [(6, h - 2), (5, h - 14), (6, h - 26), (10, h - 37), (17, h - 45), (22, h - 47)]
    m = rod(c, pts, 2.3, 'soil', 3)
    for y in (h - 32, h - 21, h - 11):  # the pegs its planks were held by
        x = np.nonzero(m[y])[0]
        c.dot(x[1], y, C('timber', 0)); c.dot(x[1] + 1, y, C('stone', 3))
    c.shade(m & (yy > h - 10), -1)
    for x, y in ((4, h - 9), (6, h - 7), (5, h - 5)):
        c.map(x, y, ['pq', 'qr'], {'p': C('cinders', 5), 'q': C('cinders', 4), 'r': C('cinders', 2)})
    for x, y, n in ((9, h - 36, 7), (13, h - 41, 5), (18, h - 44, 4)):
        for j in range(n):
            c.dot(x + (j // 3) % 2, y + j, C('fen', 3 if j % 3 else 4)); c.dot(x + 1 + (j // 3) % 2, y + j, C('fen', 2))
    c.c[h - 2:] = -1
    sand = (yy >= h - 4) & (yy < h - 1) & (np.abs(xx - 6.5) < 5.5 - (h - 2 - yy) * 1.2)
    c.fill(sand, 'silt', np.where(yy < h - 3, 4, 3))
    return stand(c, bed=sand)


def anchor():
    """It held."""
    c, yy, xx = canvas(28, 38)
    rod(c, [(14, 14), (14, 34)], 1.6, S, 2)
    rod(c, arc(14, 25, 9, 200, 340, 14), 1.7, S, 2)
    for s in (-1, 1):
        c.fill(poly(38, 28, [(14 + s * 11, 23), (14 + s * 6, 28), (14 + s * 11, 31)]), S, 3 if s < 0 else 1)
    c.rect(6, 17, 22, 19, C(T, 3)); c.rect(6, 17, 22, 17, C(T, 4)); c.rect(6, 19, 22, 19, C(T, 1)); c.rect(12, 16, 16, 20, C(S, 2)); c.rect(12, 16, 12, 20, C(S, 3))
    q = np.hypot(xx - 14, yy - 10)
    c.fill((q < 4.7) & (q > 3.1), S, np.where(xx + yy < 22, 3, 1))
    for x, y0, y1 in ((13, 21, 23), (15, 23, 28), (6, 27, 29), (20, 29, 31), (22, 25, 26), (11, 32, 33)):  # it rusts in runs
        c.fill((xx == x) & (yy >= y0) & (yy <= y1) & c.a, 'rust', np.where(yy < y1, 2, 1))
    for x, n in ((8, 6), (9, 4), (18, 5)):  # weed, from the last high water
        for y in range(18, 18 + n):
            c.dot(x + (y % 5 == 0), y, C('fen', 2 if y < 21 else 1))
    sand = (yy >= 35) & (yy <= 36) & (np.abs(xx - 14) < 8 + (yy - 35) * 2)
    c.fill(sand, 'silt', np.where(yy < 36, 4, 3))
    return stand(c, bed=sand)


def wreck():
    """The bow of a boat driven into the rock, keel up in the sand; its name still to be read: she was called Hope."""
    w, h = 66, 66
    c, yy, xx = canvas(w, h)
    # the far side's ribs, bare
    for x0, up in ((14, 30), (24, 36), (34, 40), (44, 42)):
        rod(c, [(x0, h - 10), (x0 + 1, h - 10 - up * .5), (x0 + 5, h - 10 - up)], 1.4, 'soil', 1)
    # the near side: planks bent up to the stem
    stem = lambda y: 60 - ((h - 2 - y) / 46.) ** 2 * 6
    for k in range(6):
        y0 = lambda x: h - 7 - k * 6 - (x / 62.) ** 2 * (6 + k * 2.4)
        gone = (6, 14, 9, 20, 27, 38)[k]
        m = (yy >= y0(xx)) & (yy < y0(xx) + 6) & (xx >= gone + ((yy * 7) % 3)) & (xx <= stem(yy)) & (yy < h - 1)
        t = 3 - (k == 1) + (k == 4)
        c.fill(m, 'soil', np.where(yy < y0(xx) + 1, t + 1, np.where(yy >= y0(xx) + 5, 0, np.where((noise(h, w, 9, 70 + k, 2) > .62), t - 1, t))))
        for x in range(gone + 5, 58, 11):
            y = int(y0(x)) + 3
            c.dot(x, y, C('stone', 4)); c.dot(x, y + 1, C('soil', 0))
    rod(c, [(59, h - 2), (60, h - 22), (57, h - 40), (54, h - 50)], 2, 'soil', 4)
    c.shade((yy > h - 12) & c.a, -1)
    film = (yy > h - 16) & c.a & (noise(h, w, 6, 81, 4) > .56)
    c.c = np.where(film, C('fen', 0) + np.clip(c.c % 8, 0, 3), c.c)
    # her name, half of it under weed
    for i, ch in enumerate(('w.w .ww ww. w.w', 'w.w w.w w.w w..', 'www w.w ww. ...', 'w.w w.w w.. w..', 'w.. ww. ... ww.')):
        for j, q in enumerate(ch):
            if q == 'w':
                c.dot(34 + j, h - 31 + i - j // 5, C('cinders', 4 if i < 2 else 3))
    for x0, y0, n in ((52, h - 50, 12), (30, h - 34, 5), (12, h - 14, 6)):
        for j in range(n):
            c.dot(x0 + (j // 3) % 2, y0 + j, C('fen', 3 if j % 4 else 2)); c.dot(x0 + 1 + (j // 3) % 2, y0 + j, C('fen', 1))
    for x, y in ((20, h - 9), (24, h - 7), (41, h - 8), (46, h - 10), (50, h - 7)):
        c.map(x, y, ['.pp.', 'pkqr', 'qqr.'], {'p': C('cinders', 5), 'q': C('cinders', 4), 'r': C('cinders', 2), 'k': C('soil', 0)})
    c.c[h - 1:] = -1
    sand = (yy >= h - 4 + 1.5 * np.sin(xx / 5.)) & (yy <= h - 2) & (xx > 4) & (xx < 63)
    c.fill(sand, 'silt', np.where(yy < h - 3, 4, 3))
    return stand(c, cells=(4, 1), bed=sand)


def sea_things():
    out = {'lamp': ([sea_lamp(k) for k in range(6)], {'foot': [9, 33], 'cells': [0, 0], 'lies': 'face', 'flame': [8, 12]}),
           'stair_down': stair_down('reef'), 'stair_up': stair_up('reef'), 'gate_shut': gate('reef', True), 'gate_open': gate('reef', False),
           'chest': chest('soil', 'tar', False, 2), 'chest_open': chest('soil', 'tar', True, 2), 'barrel': barrel('soil'), 'crate': crate('soil'),
           'weed_1': weed(1, [(4, 16, 2), (8, 22, -1), (12, 13, 1)]), 'weed_2': weed(2, [(3, 9, 1), (7, 14, 2), (13, 19, -2)]), 'weed_3': weed(3, [(6, 26, 3), (11, 10, 0)]),
           'net': net(), 'rib': rib(), 'anchor': anchor(), 'phosphor': phosphor(), 'wreck': wreck(), 'shells': shells(), 'starfish': starfish(), 'driftwood': driftwood(),
           'puddle_1': puddle(18, [(9, 9, 6.4, 3)], 1, 'reef'), 'puddle_2': puddle(34, [(11, 9, 9, 3.4), (18, 10, 10, 3.6), (25, 8.6, 6, 2.4)], 2, 'reef'), 'puddle_3': puddle(18, [(8, 8, 5, 2.6), (10, 10, 5.4, 3)], 3, 'reef'),
           'crack_1': crack(0, C('silt', 1), C('silt', 4)), 'damp_1': damp(1, 'silt', 2, 4), 'damp_2': damp(4, 'silt', 2, 4),
           'pebbles_1': pebbles(((5, 7, 5, 'reef', 2), (10, 9, 3, 'silt', 2), (12, 6, 4, 'silt', 1))), 'pebbles_2': pebbles(((8, 8, 6, 'reef', 1), (13, 11, 3, 'reef', 2)))}
    c = block_of('reef')
    barnacles(c, ((5, 14), (7, 16), (5, 17), (20, 20)))
    for x, y, n in ((4, 19, 5), (17, 22, 6)):
        moss(c, x, y, n)
    out['boulder'] = stand(c)
    return out


# ---- the garrison's crypt

SKULL = """
..bbbcc..
.bbbbbccd
abbbbbccd
bckkbbccd
ckkkbcckd
.dkbbbcd.
..cbcbd..
..d.d.d..
bbccbbbccbd
dddddddddcd
cbbbccbbccd
ddddddddddd""".split()
HELM = """
...IiiJ....
..IiiijJ...
.IIiiijjJ..
.IiiiijjJ..
IIIIiiijjjJ
.JJJJJJJJJ.
..rr..qq...
.rrrqqqqx..""".split()
URN = """
...bc....
..abbcd..
...bc....
.aabbccd.
abbbbbccd
dddddddddd
abbbbbccd
.abbbccd.
..abccd..
...bcd...
..abccd..""".split()
BONE = {'a': C('cinders', 5), 'b': C('cinders', 4), 'c': C('cinders', 3), 'd': C('cinders', 1), 'k': INK, 'I': C('stone', 3), 'i': C('stone', 2), 'j': C('stone', 1), 'J': C('stone', 0),
        'r': C('timber', 2), 'q': C('timber', 1), 'x': C('timber', 0)}


def niche(rows, x, light=False):
    """An arched hole in the wall for one soldier: what was left of him to put there. A stub of candle still burns before some."""
    c, yy, xx = canvas(18, 34)
    ax = np.abs(xx - 8.5)
    hole = ((ax / 5.7) ** 2 + ((yy - 12) / 5.6) ** 2 <= 1) | ((ax < 5.7) & (yy >= 12) & (yy <= 23))
    ring_ = ((ax / 7.7) ** 2 + ((yy - 12) / 8.) ** 2 <= 1) | ((ax < 7.7) & (yy >= 12) & (yy <= 23))
    c.fill(ring_, S, np.where((yy + xx < 13) | (xx < 2), 3, np.where(xx > 13, 1, 2))); c.fill(ring_ & ~move(ring_, 0, 1) & (xx < 9), S, 4)
    for x0, y0, x1, y1 in ((3, 7, 4, 8), (13, 7, 12, 8), (1, 14, 2, 14), (14, 12, 15, 12), (14, 19, 15, 19), (7, 4, 7, 5)):
        c.line(x0, y0, x1, y1, C(S, 0))
    c.fill(hole, 'ink', 0)
    c.fill(hole & (xx > 12) & (yy > 9), 'stone', 0)
    c.map(x, 24 - len(rows), rows, dict(BONE, **(dict(a=C('earth', 3), b=C('earth', 2), c=C('earth', 1), d=C('earth', 0)) if rows is URN else {})))
    c.rect(1, 24, 16, 26, C(S, 2)); c.rect(1, 24, 13, 24, C(S, 4)); c.rect(14, 24, 16, 24, C(S, 3)); c.rect(1, 26, 16, 26, C(S, 0)); c.rect(5, 26, 7, 26, C(S, 1)); c.dot(16, 25, C(S, 0)); c.rect(2, 27, 15, 27, INK)
    if light:
        c.rect(12, 21, 13, 23, C('plaster', 3)); c.dot(13, 22, C('plaster', 1)); c.dot(12, 24, C('plaster', 3)); c.dot(12, 25, C('plaster', 2))
        for y, t in ((20, 3), (19, 4), (18, 2)):
            c.dot(12, y, C('flame', t)); c.glow[y, 12] = C('flame', t)
    return hung(c, line=False, **({'flame': [12, 18]} if light else {}))


def banner(cloth, sign, rod_=T, fringe=None):
    """Cloth on a rod, its folds straight; its sign sewn on, eight wide."""
    c, yy, xx = canvas(18, 34)
    c.rect(1, 4, 16, 5, C(rod_, 3)); c.rect(1, 4, 16, 4, C(rod_, 5)); c.rect(1, 5, 16, 5, C(rod_, 1))
    foot = 25 + np.array([0, 0, 0, 4, 4, 3, 1, 0, 3, 4, 4, 1, 0, 2, 3, 0, 0, 0])
    m = (yy >= 6) & (yy <= foot[None, :]) & (xx >= 3) & (xx <= 14)
    fold = np.array([0, 0, 0, 1, 0, -1, 0, 1, 0, 0, -1, 0, 1, 0, -1, 0, 0, 0])[None, :]
    r, t = cloth
    c.fill(m, r, np.where(yy < 7, t - 1, np.where((yy < 11) | (yy > 21), t + fold, t)))
    c.fill(m & ((xx == 3) | (xx == 14)), r, np.where(xx < 9, t + 1, t - 1))
    c.map(5, 10, sign, {'a': C(fringe or 'cinders', 5), 'b': C(fringe or 'cinders', 4), 'c': C(fringe or 'cinders', 2), 'k': C(r, 0)})
    if fringe:
        c.fill(m & ~move(m, 0, -1), fringe, 4); c.fill(move(m & ~move(m, 0, -1), 0, 1) & (xx % 2 == 0), fringe, 2)
    for x, y, n in ((7, 23, 3), (12, 21, 5), (4, 20, 2)):  # torn
        c.c[y:y + n, x] = -1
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


def web(flip):
    """In a corner: a few threads and what still hangs between them."""
    c, yy, xx = canvas(18, 18)
    spokes = [(1.45, 15), (1.05, 12), (.6, 13), (.12, 15)]
    end = lambda k, r: (1 + np.cos(spokes[k][0]) * r, 1 + np.sin(spokes[k][0]) * r)
    for r, gone in ((5, None), (8.6, 0), (12, 1)):  # the rungs, that sag towards the corner
        for k in range(3):
            if k == gone:
                continue
            (x0, y0), (x1, y1) = end(k, r), end(k + 1, r)
            mx, my = (x0 + x1) / 2 * .86 + .14, (y0 + y1) / 2 * .86 + .14
            c.line(x0, y0, mx, my, C(S, 3)); c.line(mx, my, x1, y1, C(S, 3))
    for k, (_, r) in enumerate(spokes):
        c.line(1, 1, *end(k, r), C(S, 4))
    x, y = end(1, 12)
    c.line(x, y, x, y + 4, C(S, 3))
    if flip:
        c.c = c.c[:, ::-1].copy()
    return hung(framed(c), line=False)


KNIGHT = """
....cbbbbbcd...
...cbaabbbccd..
...cbkkkkkbcd..
...cbaabbbcdd..
....daabbcdd...
..aabbddddbbcc.
.aabbbbebbbbccd
.abbcbbebbcbccd
.abbccaebcccbcd
.abbcdeeeedcbcd
..abbcbbebbccd.
..abbcbbebbccd.
..abbcbbebcccd.
..abbcbbebcccd.
..abbcabebcbcd.
..abbcabebcbcd.
...abcabebcbd..
...abcabebcbd..
...abcabebcbd..
...abbabebcbd..
...abbabebccd..
...abbbbebccd..
...bbbccccccd..
..dddddddddddd.""".split()


def tomb():
    """The captain, in stone, in the mantle he was buried in; four hundred years have worn his face away."""
    c, yy, xx = canvas(34, 54)
    c.rect(3, 2, 30, 36, C(S, 3)); c.rect(3, 2, 30, 2, C(S, 5)); c.rect(3, 3, 3, 36, C(S, 4)); c.rect(30, 3, 30, 36, C(S, 1))
    c.rect(6, 5, 27, 33, C(S, 1)); c.rect(6, 5, 27, 5, C(S, 0)); c.rect(6, 5, 6, 33, C(S, 0)); c.rect(7, 33, 27, 33, C(S, 2)); c.rect(27, 6, 27, 33, C(S, 2))
    c.map(9, 7, KNIGHT, WORN)
    c.rect(3, 37, 30, 38, C(S, 4)); c.rect(3, 37, 22, 37, C(S, 5)); c.rect(4, 39, 29, 39, C(S, 0))
    c.rect(5, 40, 28, 48, C(S, 2)); c.rect(3, 49, 30, 51, C(S, 2)); c.rect(3, 49, 30, 49, C(S, 4)); c.rect(3, 51, 30, 51, C(S, 0))
    for x in (6, 14, 22):  # three arches, a worn shield under the middle one
        m = ((np.abs(xx - x - 2.5) < 3) & (yy >= 43) & (yy <= 48)) | (np.hypot(xx - x - 2.5, yy - 43) < 3)
        c.fill(m, S, 0); c.fill(m & ~move(m, 1, 0), S, 1)
    c.map(14, 42, ['abbcd', 'abccd', 'abccd', '.bcd.', '..d..'], WORN)
    c.rect(26, 40, 28, 48, C(S, 1))
    for pts in ([(22, 2), (24, 5), (23, 9), (26, 13)], [(30, 26), (27, 28), (25, 32)], [(9, 37), (10, 41), (9, 44)]):
        for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
            c.line(x0, y0 + 1, x1, y1 + 1, C(S, 4)); c.line(x0, y0, x1, y1, C(S, 0))
    c.c[2:4, 28:31] = -1; c.c[2, 27] = -1  # a corner gone
    moss(c, 3, 36, 6); moss(c, 24, 49, 6); moss(c, 3, 20, 2)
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
        post(c, x, 8, 40, (4, 3, 2, 1), 'soil')
        c.rect(x - 1, 38, x + 4, 40, C(S, 2)); c.rect(x - 1, 38, x + 4, 38, C(S, 4))
    plank(c, 2, 4, 31, 8, 3, 'soil'); c.rect(2, 8, 31, 8, C('soil', 0))
    for i in range(6):
        c.dot(7 + i, 14 - i, C('soil', 4)); c.dot(8 + i, 14 - i, C('soil', 2)); c.dot(26 - i, 14 - i, C('soil', 3)); c.dot(25 - i, 14 - i, C('soil', 1))
    c.rect(14, 9, 19, 11, C(S, 2)); c.rect(14, 9, 19, 9, C(S, 4))
    c.map(10, 11, BELL, dict(BRASS, G=C('oldgold', 4), g=C('oldgold', 2), d=C('oldgold', 1), D=C('oldgold', 0)))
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
........ab.........
.......aabb........
......aabbcc.......
.....aabkkkcd......
.....abkkkkkcd.....
.....abkkkkkcd.....
.....abkkkkkcd.....
.....aabkkkccd.....
......aabkccd......
...aabbbabcccdd....
..aabbbbbabccccd...
.aabbbbbbbbcbcccd..
.aabccbbbbbcbcdccd.
.abbcdabbbbcd.ccdd.
.abbcdabkbbcd.ccdd.
.aabbdabbkbcdbccd..
..aabbdabbcdbccdd..
...aabbdbcdbccdd...
....aabbeebccdd....
....dabbeebccd.....
.....ddaeebdd......
...abbbbeebb.......
...dddddeeddd......
.....abceedbcd.....
.....abceedbcd.....
....aabceedbccd....
....aabceedbccd....
....abbceedcbcd....
....abbceedcbcd....
...aabbceedcbbcd...
...aabbceedcbbcd...
...abbbceddcbbcd...
...abbbcdcdcbbkd...
...dddddddddddddd..""".split()


def statue():
    """One who mourns, hooded, over a sword. Half of its guard has gone; the hood is empty, or it is deep."""
    c = Cel(26, 50)
    planes(c, (([(2, 38), (22, 38), (22, 47), (3, 47)], 2), ([(18, 38), (22, 38), (22, 47), (19, 47)], 1), ([(2, 36), (22, 36), (21, 39), (3, 39)], 3)), S,
           (((2, 36, 17, 36), 4), ((3, 39, 21, 39), 0), ((3, 47, 22, 47), 0)), ([(7, 39), (8, 42), (6, 45)],))
    c.c[46:48, 2:4] = -1; c.c[36, 20:23] = -1
    c.map(3, 3, STATUE, WORN)
    moss(c, 3, 36, 7); moss(c, 5, 13, 3); moss(c, 15, 47, 6)
    return stand(c, foot=12)


def bones(k):
    """Nobody put these away. The one: a skull, and what it rested on. The other: a rib cage gone over on its side."""
    c = Cel(18, 18)
    key = dict(BONE, a=C('ash', 5), b=C('ash', 4), c=C('ash', 3), d=C('ash', 1))
    if k:
        long_bone(c, 9, 13, 15, 10)
        c.map(2, 5, SKULL[:8], key)
        c.dot(11, 5, key['c']); c.rect(12, 6, 13, 6, key['b'])
    else:
        back = [6, 5, 4, 4, 4, 4, 5, 5, 6, 6, 7, 8, 9, 10]
        for x, n in ((2, 6), (5, 9), (8, 9), (11, 6)):
            for j in range(n):
                c.dot(x + 2 + round(1.6 * np.sin(np.pi * j / 9)), back[x] + 1 + j, C('ash', 5 if j < 3 else 4 if j < n - 2 else 3))
        for x, y in enumerate(back):
            c.dot(x + 2, y, C('ash', 5 if x % 3 else 4)); c.dot(x + 2, y + 1, C('ash', 3))
        for x in (2, 5, 8, 11):  # the spine's own thorns
            c.dot(x + 2, back[x] - 1, C('ash', 4))
    c.outline(C(S, 0))
    return laid(c)


def drain():
    c, yy, xx = canvas(18, 18)
    c.rect(3, 4, 14, 13, C(S, 1)); c.rect(3, 4, 14, 4, C(S, 0)); c.rect(3, 4, 3, 13, C(S, 0)); c.rect(4, 13, 11, 13, C(S, 3)); c.rect(14, 5, 14, 11, C(S, 3))
    c.rect(4, 5, 13, 12, INK)
    for x in (5, 8, 11):
        c.rect(x, 5, x, 12, C('blackiron', 3)); c.rect(x + 1, 5, x + 1, 12, C('blackiron', 1)); c.dot(x, 7 + x % 4, C('rust', 2))
    c.rect(4, 9, 13, 9, C('blackiron', 2))
    moss(c, 10, 13, 4)
    return laid(c)


CRACKS = [[[(4, 4), (8, 7), (9, 11), (14, 14)], [(8, 7), (12, 4)]], [[(1, 12), (5, 10), (8, 11), (12, 7), (16, 6)], [(8, 11), (10, 14)]], [[(2, 3), (6, 6), (7, 10), (11, 12), (15, 12)], [(7, 10), (4, 14)]]]


def crack(which, dark, light):
    """A crack that knows where it goes, the light on its far lip."""
    c = Cel(18, 18)
    for shift_, code in ((1, light), (0, dark)):
        for pts in CRACKS[which]:
            for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
                c.line(x0, y0 + shift_, x1, y1 + shift_, code)
    return laid(c)


def rubble_heap(ramp, stones):
    """Dressed stones fallen from the wall: (x, y of its foot, width, height, tone, lean)."""
    c = Cel(30, 26)
    for i, (x, y, w, h, t, lean) in enumerate(stones):
        pts = [(x - w / 2 + lean, y - h), (x + w / 2 + lean, y - h + lean * .3), (x + w / 2, y), (x - w / 2, y - lean * .3)]
        c.fill(grow(poly(26, 30, pts)) & c.a, ramp, 0)
        stone(c, pts, ramp, t, 800 + i, turn=.8, chip=.7)
    moss(c, 5, 15, 5); moss(c, 18, 22, 4)
    return stand(c)


def crypt_things():
    return {'lamp': ([torch(k) for k in range(6)], {'foot': [9, 33], 'cells': [0, 0], 'lies': 'face', 'flame': [9, 9]}),
            'stair_down': stair_down(S), 'stair_up': stair_up(S), 'gate_shut': gate(S, True), 'gate_open': gate(S, False),
            'chest': chest('soil', S, False, 2), 'chest_open': chest('soil', S, True, 2), 'barrel': barrel('soil'), 'crate': crate('soil'), 'boulder': rubble_heap(S, ((8, 23, 11, 8, 2, 1), (21, 23, 12, 7, 2, -1), (15, 16, 12, 8, 3, 2), (25, 24, 6, 4, 3, 1), (4, 24, 5, 4, 1, 0))),
            'niche_skull': niche(SKULL, 4, light=True), 'niche_urn': niche(URN, 4), 'niche_helm': niche(HELM, 3), 'banner': banner(('slate', 2), TOWER),
            'web_left': web(False), 'web_right': web(True), 'tomb': tomb(), 'bell': bell(), 'candles': candles(), 'statue': statue(), 'bones_1': bones(0), 'bones_2': bones(1),
            'drain': drain(), 'crack_1': crack(0, C(S, 0), C(S, 3)), 'crack_2': crack(1, C(S, 0), C(S, 3)), 'crack_3': crack(2, C(S, 0), C(S, 3)), 'damp_1': damp(2, S, 1, 3), 'damp_2': damp(5, S, 1, 3),
            'broken_1': broken(S, 2, *SHATTERED[0]), 'broken_2': broken(S, 2, *SHATTERED[1]), 'puddle_1': puddle(18, [(8, 8.6, 5.4, 2.6), (11, 10, 4.4, 2.4)], 7, rim=(S, 1))}


# ---- the mine

def shining(c, x, y, ramp, t):
    """A pixel that keeps its light in the dark."""
    c.dot(x, y, C(ramp, t))
    c.glow[int(y), int(x)] = C(ramp, t)


def chunk(c, x, y, r, ramp, seed, glint=None):
    """A lump with corners: three planes and, if it is ore, one spark. Black iron is dark."""
    low = -1 if ramp == S else 0
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    g = rng(seed)
    m = poly(c.h, c.w, [(x + r * np.cos(k), y + r * .86 * np.sin(k)) for k in np.linspace(0, 6.28, 7)[:6] + g.uniform(-.3, .3, 6)])
    c.fill(grow(m) & ~m & c.a, ramp, 0)
    c.fill(m, ramp, low + np.where(yy - y < -.25 * r - .3 * (xx - x), 4, np.where((xx - x) > .25 * r + .3 * (yy - y), 1, 2 + (g.random() < .4))))
    if glint:
        px, py = int(x - r * .3), int(y - r * .35)
        shining(c, px, py, glint, 4); shining(c, px + 1, py, glint, 3)
        c.dot(px, py + 1, C(glint, 2))


def mine_lamp(frame):
    """A basket of coals on a chain. The rock behind it is black with a hundred years of them."""
    c = Cel(18, 34)
    for y in range(1, 8):
        c.rect(8, y, 9 - y % 2, y, C('blackiron', 3 - y % 2))
    c.line(7, 8, 3, 15, C('blackiron', 3)); c.line(10, 8, 14, 15, C('blackiron', 1)); c.rect(7, 8, 10, 8, C('blackiron', 2))
    c.map(2, 16, BASKET, BLACK)
    c.outline()
    fire(c, 8.5, 15, frame, 7, 3.8)
    return framed(c)


def timbering(post_):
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
        c.rect(5, 23, 12, 24, C('blackiron', 2)); c.rect(5, 23, 9, 23, C('blackiron', 4)); c.dot(7, 24, C('rust', 2)); c.dot(11, 24, C('blackiron', 0))
        c.rect(4, 31, 13, 32, C('pit', 2)); c.rect(3, 31, 9, 31, C('pit', 4)); c.rect(3, 32, 4, 32, C('pit', 3)); c.rect(4, 30, 13, 30, C(T, 0))
    return hung(c, line=False)


def prop_free():
    """A prop in the middle of a hall, wedged tight between a board and a sole: it holds, tonight."""
    c, yy, xx = canvas(24, 46)
    c.fill(poly(46, 24, [(8, 6), (16, 6), (15, 43), (8, 43)]), T, np.select([xx < 9, xx < 13, xx < 15], [4, 3, 2], 1))
    for x, y, n in ((11, 10, 12), (13, 24, 10), (10, 32, 8), (9, 19, 4)):  # it has begun to split
        for j in range(n):
            c.dot(x + (j > n // 2), y + j, C(T, 0 if 1 < j < n - 1 else 1))
            if 2 < j < n - 1:
                c.dot(x + (j > n // 2) + 1, y + j, C(T, 4 if x < 12 else 3))
    for y in (21, 23):  # a rope's turns, where a lamp hangs on other days
        c.line(8, y, 15, y + 1, C('cinders', 3)); c.line(8, y + 1, 15, y + 2, C('cinders', 1))
    c.rect(16, 23, 16, 28, C('cinders', 2))
    c.fill(poly(46, 24, [(2, 3), (21, 2), (21, 5), (2, 6)]), T, 3); c.line(2, 3, 21, 2, C(T, 5)); c.line(2, 6, 21, 5, C(T, 1)); c.line(5, 5, 11, 5, C(T, 2)); c.rect(19, 3, 21, 3, C(T, 2))
    c.fill(poly(46, 24, [(12, 7), (19, 6), (19, 8), (13, 9)]), T, 5); c.line(13, 9, 19, 8, C(T, 1))  # the wedge
    c.fill(poly(46, 24, [(3, 41), (20, 41), (21, 44), (2, 44)]), T, 2); c.line(3, 41, 20, 41, C(T, 4)); c.line(8, 41, 15, 41, C(T, 1)); c.line(2, 44, 21, 44, C(T, 0))
    for x, y, w, t in ((18, 43, 5, 2), (5, 42, 4, 3)):
        stone(c, [(x - w / 2, y - 1), (x - w * .2, y - w * .6), (x + w * .3, y - w * .5), (x + w / 2, y), (x + w * .2, y + 1), (x - w * .3, y + 1)], 'pit', t, 610 + x, turn=1, chip=0)
    return stand(c)


def vein(seed, crack_, lumps):
    """Ore in the rock: a dark crack, and lumps (x, y, size) that have grown in it; sparks where a lamp finds them."""
    c = Cel(18, 34)
    for (x0, y0), (x1, y1) in zip(crack_, crack_[1:]):
        c.line(x0, y0, x1, y1, C('pit', 0)); c.line(x0, y0 + 1, x1, y1 + 1, C('pit', 1))
    for i, (x, y, r) in enumerate(lumps):
        c.fill(ellipse(34, 18, x + .3, y + .3, r + 1.3, r + 1.2), 'pit', 0)
        chunk(c, x, y, r, 'stone', seed + i, 'blue' if r > 1.8 else None)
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
            chunk(c, x, y, r, ('stone', 'pit', 'stone')[k], 30 + i, (None, 'oldgold', 'blue')[k])
        c.rect(2, 11, 27, 12, C(S, 2)); c.rect(2, 11, 27, 11, C(S, 4)); c.rect(2, 12, 27, 12, C(S, 0))
    else:
        c.rect(4, 9, 25, 10, C('ink', 0)); c.rect(3, 8, 26, 8, C(S, 3)); c.rect(3, 9, 3, 10, C(S, 3)); c.rect(26, 9, 26, 10, C(S, 1))
        c.map(17, 4, ['..kk..', '.kabk.', 'kabbbk', 'kbbbck'], {'k': INK, 'a': C('cinders', 4), 'b': C('cinders', 3), 'c': C('cinders', 2)})  # a hat, left in it
    for x in (8, 21):
        w = ellipse(32, 30, x, 26.5, 3.4, 3.2)
        c.fill(w, S, np.where(xx + yy < x + 26, 3, 1)); c.dot(x, 26, C(S, 5)); c.dot(x, 27, C(S, 0))
    c.rect(11, 25, 18, 26, C(S, 1))
    return stand(c)


def ore_heap():
    """What the last shift tipped here and nobody came back for: the great pieces have rolled out along the floor."""
    c = Cel(28, 24)
    for i, (x, y, r, k) in enumerate(((13, 7.6, 4.6, 0), (8.6, 11.4, 4.4, 0), (17.4, 12.4, 4.2, 0), (5.6, 16.6, 3.6, 1), (12.4, 15.6, 4.8, 0), (20.4, 17, 3.2, 0), (17, 18.4, 3.4, 1), (4.8, 20.2, 2.4, 2), (8.6, 20.2, 3, 0), (13.4, 20.4, 2.6, 2), (22.6, 20.4, 2, 2), (19.4, 20.6, 2.2, 0))):
        chunk(c, x, y, r, ('blackiron', 'stone', 'pit')[k], 50 + i, 'blue' if i in (0, 4, 5) else None)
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
            c.dot(x, y, C('cinders', max(0, t - (x % 3 == 2) * 2)))
    for y in range(22, 38):
        c.dot(18, y, C('cinders', 4 if y % 3 else 2)); c.dot(19, y, C('cinders', 2))
    c.rect(33, 16, 35, 17, C(S, 2)); c.rect(35, 10, 36, 17, C(S, 2)); c.rect(35, 10, 35, 17, C(S, 4)); c.rect(33, 9, 36, 10, C(T, 4))
    plank(c, 3, 6, 34, 9, 3, T)
    return stand(c, cells=(2, 1))


PICK = """
...iIIIij...
.iIIi54iijj.
iIij.54..ijj
iij..54...jj
ij...54....j
.....54.....""".split()
def tools():
    """A pick and a spade on their nails, where somebody meant to find them again."""
    c = Cel(18, 34)
    c.map(1, 10, PICK, dict(WOOD, **IRON))
    c.rect(6, 16, 6, 28, C(T, 5)); c.rect(7, 16, 7, 28, C(T, 2)); c.rect(6, 24, 7, 25, C('thatch', 3))
    c.map(10, 14, SPADE, dict(IRON, h=C(T, 4), w=C(T, 2)))
    return hung(c)


def powder():
    """Black powder. A line of red lead for those who cannot read."""
    c, f = barrel('soil', 0)
    for x in range(3, c.w - 3):
        for y, t in ((11, 3), (12, 2)):
            if c.c[y, x] >= 0 and c.c[y, x] != INK and (x * 5 + y * 3) % 11:
                c.dot(x, y, C('rust', t))
    c.map(10, 1, ['..t', '.t.', 't..'], {'t': C('cinders', 5)})
    return c, f


def bend(c, cx, cy):
    """Rails that turn a quarter round (`cx`, `cy`): two sleepers fanned out under them, then the iron, each a clean step at a time."""
    at = lambda r, a: (cx + r * (-1 if cx > 8 else 1) * np.cos(a), cy + r * (-1 if cy > 8 else 1) * np.sin(a))
    put = lambda x, y, tone, ramp: c.dot(x + 1, y + 1, C(ramp, tone)) if 0 <= x < 16 and 0 <= y < 16 else None
    for a in (.42, 1.15):
        across = abs(np.sin(a)) < .7                          # which of its long sides looks up
        for r in np.arange(2.2, 13.8, .5):
            x, y = (int(round(v)) for v in at(r, a))
            for k, t in enumerate((4, 2, 0)):
                put(*((x, y + k - 1) if across else (x + k - 1, y)), t, T)
    for r in (5.5, 10.5):
        line = list(dict.fromkeys(tuple(int(round(v)) for v in at(r, a)) for a in np.linspace(0, np.pi / 2, 120)))
        for p in line[1:-1]:                                  # no step has a corner to it
            i = line.index(p)
            if abs(line[i - 1][0] - line[i + 1][0]) == abs(line[i - 1][1] - line[i + 1][1]) == 1:
                line.remove(p)
        for i, (x, y) in enumerate(line):                     # its shade: beside it where it runs down, under it where it runs across
            (x0, y0), (x1, y1) = line[max(0, i - 1)], line[min(len(line) - 1, i + 1)]
            put(*((x + 1, y) if abs(y1 - y0) > abs(x1 - x0) else (x, y + 1)), 0, S)
        for x, y in line:
            put(x, y, 4 if (x + y * 3) % 13 < 3 else 3, S)


def rails(mask):
    """Two rails on their sleepers by which neighbours carry on (N 1, E 2, S 4, W 8); three ways meet on an iron plate."""
    c, yy, xx = canvas(18, 18)
    y, x = yy - 1., xx - 1.
    inside = (x >= 0) & (x < 16) & (y >= 0) & (y < 16)
    ways_ = [b for b in (1, 2, 4, 8) if mask & b]
    corner = {3: (15.5, -.5), 6: (15.5, 15.5), 12: (-.5, 15.5), 9: (-.5, -.5)}
    if mask in corner:
        bend(c, *corner[mask])
        return laid(c, cell=[1, 1])
    runs = []  # (across, along, where)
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
    c.fill(iron, S, np.where((x + y * 3) % 13 < 3, 4, 3))
    if len(ways_) == 1:  # the end of the line: a baulk of timber across it
        flat = mask & 10
        a, b = (3, 12) if flat else (3, 12)
        k = {1: 10, 2: 4, 4: 4, 8: 10}[mask]
        box = (k, a, k + 2, b) if flat else (a, k, b, k + 2)
        c.rect(box[0] + 1, box[1] + 1, box[2] + 1, box[3] + 1, C(T, 3)); c.rect(box[0] + 1, box[1] + 1, box[2] + 1, box[1] + 1, C(T, 5)); c.rect(box[0] + 1, box[3] + 1, box[2] + 1, box[3] + 1, C(T, 0))
    return laid(c, cell=[1, 1])


def chips(ramp):
    """What a pick has brought down and nobody has shovelled away: one great splinter, and what flew off it, well apart."""
    c = Cel(18, 18)
    for pts, t in (([(2, 9), (5, 6), (10, 7), (11, 10), (7, 12), (3, 12)], 0), ([(11, 13), (14, 11), (16, 13), (14, 15), (12, 15)], -1), ([(11, 3), (14, 2), (15, 5), (12, 5)], 0)):
        m = poly(18, 18, pts)
        c.fill(move(m, 0, 1) & ~m, ramp, 1)
        c.fill(m, ramp, 3 + t); c.fill(m & ~move(m, 1, 1), ramp, 4 + t); c.fill(m & ~move(m, -1, -1), ramp, 2)
    for x, y in ((4, 15), (8, 3), (2, 5)):
        c.dot(x, y, C(ramp, 4)); c.dot(x + 1, y, C(ramp, 2))
    return laid(c)


def frame_gate(shut):
    """The ore cage's gate: a frame of timber, iron laths that fold away."""
    c, yy, xx = canvas(30, 38)
    c.rect(6, 7, 23, 36, INK)
    for x in range(6, 24):
        for y in range(7, 37):
            if shut and ((x + y) % 7 == 0 or (x - y) % 7 == 0):
                c.dot(x, y, C('blackiron', 4 if x < 15 else 3))
                if y < 36 and c.c[y + 1, x] == INK:
                    c.dot(x, y + 1, C('blackiron', 0))
    if shut:
        for x in (6, 14, 22):
            c.rect(x, 7, x, 36, C(S, 3)); c.rect(x + 1, 7, x + 1, 36, C(S, 1))
        c.rect(12, 20, 17, 25, C('oldgold', 2)); c.rect(12, 20, 17, 20, C('oldgold', 4)); c.rect(14, 22, 15, 24, INK)
    else:  # folded away against its post
        for x, y in ((6, 8), (8, 7), (10, 9)):
            c.rect(x, y, x, 36, C(S, 2)); c.rect(x + 1, y, x + 1, 36, C(S, 0))
            for j in range(y + 3, 36, 7):
                c.dot(x, j, C(S, 4))
    for x in (2, 24):
        post(c, x, 6, 36, (4, 3, 2, 1), T)
    plank(c, 1, 2, 28, 6, 3, T); c.rect(1, 6, 28, 6, C(T, 0))
    for x, y in ((4, 4), (25, 4)):
        c.dot(x, y, C(S, 4)); c.dot(x + 1, y + 1, C(T, 1))
    return stand(c, cells=(1, 1) if shut else (0, 0))


def mine_things():
    out = {'rail_%d' % m: rails(m) for m in range(16)}
    out.update({'lamp': ([mine_lamp(k) for k in range(6)], {'foot': [9, 33], 'cells': [0, 0], 'lies': 'face', 'flame': [8, 13]}),
                'stair_down': stair_down('pit', step=T), 'stair_up': stair_up('pit', step=T), 'gate_shut': frame_gate(True), 'gate_open': frame_gate(False),
                'chest': chest('soil', 'blackiron', False, 2), 'chest_open': chest('soil', 'blackiron', True, 2), 'barrel': powder(), 'crate': crate(),
                'prop': timbering(True), 'beam': timbering(False), 'prop_free': prop_free(),
                'vein_1': quartz(),
                'vein_2': vein(8, [(1, 26), (6, 20), (10, 18), (16, 9)], [(5, 23, 2.6), (10, 19, 3.1), (13, 13, 2.2), (4, 18, 1.5), (14, 20, 1.5)]), 'vein_3': pocket(),
                'cart_full': tub(True), 'cart_empty': tub(False), 'ore_heap': ore_heap(), 'winch': winch(), 'cage': cage(), 'tools': tools(),
                'rubble': chips('pit'), 'board': board(), 'dust_1': damp(3, 'pit', 2, 3), 'dust_2': damp(7, 'pit', 2, 3), 'pebbles_1': pebbles(((5, 7, 5, 'blackiron', 2), (10, 9, 3, 'blackiron', 1), (12, 5, 3, 'pit', 3))), 'pebbles_2': pebbles(((7, 8, 6, 'pit', 2), (12, 11, 4, 'pit', 3), (13, 6, 3, 'blackiron', 2))), 'crack_1': crack(0, C('pit', 1), C('pit', 4)), 'crack_2': crack(1, C('pit', 1), C('pit', 4)),
                'puddle_1': puddle(18, [(9, 9, 6.2, 3)], 12, rim=('rust', 1))})
    out['boulder'] = stand(block_of('pit'))
    return out


# ---- the ice cave

I = 'glacier'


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
    """An iron cresset driven into the ice. What it melts by day has frozen on its foot by morning."""
    c = Cel(18, 34)
    c.map(3, 9, CRESSET, BLACK)
    c.outline()
    for x, y0, n in ((7, 22, 6), (9, 21, 9), (11, 19, 3), (6, 20, 2)):
        for j in range(n):
            c.dot(x, y0 + j, C(I, 5 if j < n * .6 else 4)); c.dot(x + 1, y0 + j, C(I, 3)) if j < n - 2 else None
    fire(c, 8.5, 12, frame, 9, 3)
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
    for x in range(1, 17):
        n = 1 + int(1.4 + 1.3 * np.sin(x * .8 + seed))
        c.rect(x, 1, x, n, C(I, 5)); c.dot(x, n + 1, C(I, 4))
    return hung(c, line=False)


def mammoth():
    """Something walked in here before there were kings. The ice is clear in this place, and it is not a rock."""
    c, yy, xx = canvas(50, 34)
    n = noise(34, 50, 5, 91, 7) - .5
    window = (np.abs(xx - 24.5) / 23.6) ** 3 + (np.abs(yy - 17) / 15.6) ** 3 + n * .34 < 1
    P = lambda *pts: poly(34, 50, pts)
    c.fill(window, I, 3)
    c.fill(window & (P((1, 1), (18, 1), (7, 15), (1, 15)) | P((40, 33), (49, 18), (49, 33)) | P((21, 33), (29, 24), (33, 24), (26, 33))), I, 4)
    far = P((20.6, 18), (24, 18), (23.6, 28), (20.4, 28)) | P((34.6, 18), (38, 18), (37.4, 28), (34.2, 28))
    c.fill(far & window, I, 2)
    body = P((19, 12), (21, 7), (25, 3.4), (30, 3.6), (35, 7.4), (41, 10.4), (45, 15), (46, 22), (45.4, 30), (40.6, 30), (40, 23), (31, 22.4), (30, 30.4), (25, 30.4), (24.6, 22), (20, 19))
    head = ellipse(34, 50, 16.6, 10.4, 5, 6.4)
    trunk = P((11.6, 11), (16, 14), (14.4, 20), (12.6, 25), (12.8, 28), (15.4, 28.4), (15, 30.6), (10.8, 30.2), (9.2, 26), (10, 18))
    hang = 23 + 1.7 * np.sin(xx * 1.7) + 1.1 * np.sin(xx * .8 + 1)  # its coat, down to its knees
    beast = (body | head | trunk | ((yy > 15) & (yy < hang) & (xx > 20) & (xx < 46))) & window
    c.fill(beast, I, 1)
    c.fill(beast & (yy > 17.6 + 1.4 * np.sin(xx / 3.) + (xx < 25) * 2) & (yy < hang + 1) & (xx > 21), I, 0)
    c.fill(ellipse(34, 50, 20, 12, 1.7, 3.2) & (xx + yy * .4 > 23.6), I, 0)  # its ear
    c.fill(beast & ~move(beast, 0, 1) & (xx > 11), I, 2)
    c.fill(beast & (yy > 28 + n * 4), I, 2)  # its feet are lost in the white of the ice
    for (x0, y0), (x1, y1) in zip([(13, 16), (10, 21), (6, 22), (3, 18)], [(10, 21), (6, 22), (3, 18), (3, 17)]):
        c.line(x0, y0 + 1, x1, y1 + 1, C(I, 2)); c.line(x0, y0, x1, y1, C(I, 5))
    for pts in ([(33, 1), (35, 5), (33, 9), (36, 14)], [(35, 5), (40, 6), (42, 4)], [(48, 19), (43, 24), (42, 28)]):
        for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
            c.line(x0, y0, x1, y1, C(I, 4))
    c.fill(window & ~move(window, 1, 1), I, 5); c.fill(window & ~move(window, -1, 0), I, 2)
    return hung(c, line=False)


DRAGON = """
................aab.
.............aabbc..
..........aaabbc....
........aabbcc......
.....aaabbbbbb......
...aabbbbkkbbbbc....
..abbbbbkkkkbbbcc...
.abbbbbbckkkbbbccc..
abbcbbbbbcccbbbccd..
abkkcbbbbbbbbbcccd..
bbccccccccccbbccdd..
bcddd.d.d.ddccddd...
.d...........ddd....""".split()


def bones_ice():
    """A young dragon's, curled where it lay down. The snow has been kind to it."""
    c, yy, xx = canvas(56, 46)
    for x, h, lean in ((46, 15, 3), (40, 22, 4), (33, 27, 5), (26, 29, 5), (19, 26, 5)):
        rod(c, [(x + 3, 42), (x - lean + 1, 42 - h * .45), (x - lean + 3, 42 - h * .85), (x + 3, 42 - h)], 1.35, 'cinders', 4)
    rod(c, [(17, 15), (27, 12), (38, 16), (47, 25), (52, 35)], 1.7, 'cinders', 5)
    for x, y in ((21, 13), (26, 11), (31, 12), (36, 14), (41, 18), (45, 22), (49, 28)):
        c.rect(x, y - 3, x + 1, y - 1, C('cinders', 5)); c.dot(x + 1, y - 1, C('cinders', 2))
    c.c[41:] = -1
    c.outline(C(I, 0))
    c.map(1, 28, DRAGON, {'a': C('cinders', 6), 'b': C('cinders', 5), 'c': C('cinders', 3), 'd': C('cinders', 1), 'k': C('cinders', 0)})
    snowed(c, c.a & (yy < 30), 2)
    d = 40 + 2.2 * np.sin(xx / 5.2) + 1.2 * np.sin(xx / 2.3)
    m = (yy >= d) & (yy <= 43) & (np.abs(xx - 27.5) < 26 - (43 - yy) * .8)
    c.fill(m, I, np.where(yy < d + 1.2, 5, np.where(yy < 43, 4, 3)))
    return stand(c, cells=(3, 1), bed=m)


def crystal():
    """It has a light of its own, and no warmth."""
    c = Cel(36, 44)
    lit, t = ('blue', 4, 3), (4, 2, 1)
    prism(c, 25, 40, 20, 7, 5, t, 'blue', lit); prism(c, 9, 40, 17, 6, -5, t, 'blue', lit)
    prism(c, 17, 40, 35, 10, 1, t, 'blue', lit); prism(c, 24, 41, 11, 5, 2, t, 'blue', lit); prism(c, 11, 41, 11, 5, -2, t, 'blue', lit)
    yy, xx = np.mgrid[0:44, 0:36]
    m = (yy >= 38 + 1.4 * np.sin(xx / 3.)) & (yy <= 41) & (np.abs(xx - 17) < 14 - (41 - yy))
    c.fill(m, I, np.where(yy < 40, 5, 4))
    return stand(c, bed=m, flame=[17, 22])


def crystal_small():
    c = Cel(22, 24)
    lit, t = ('blue', 4, 3), (4, 2, 1)
    prism(c, 14, 20, 11, 5, 3, t, 'blue', lit); prism(c, 6, 20, 9, 4, -2, t, 'blue', lit); prism(c, 10, 21, 16, 6, 0, t, 'blue', lit)
    yy, xx = np.mgrid[0:24, 0:22]
    m = (yy >= 20) & (yy <= 21) & (np.abs(xx - 10) < 8 - (21 - yy))
    c.fill(m, I, np.where(yy < 21, 5, 4))
    return stand(c, bed=m, flame=[10, 14])


def pane(w, pts):
    """Clear black ice in the floor: one sees a long way down."""
    c, yy, xx = canvas(w, 18)
    m = poly(18, w, pts)
    c.fill(grow(m) & ~m & (move(m, -1, -1) | move(m, 0, -1)), I, 5)
    c.fill(m, I, 1); c.fill(m & (yy > 7.5 + 1.6 * np.sin(xx / 4.)), I, 0); c.fill(m & ~move(m, 0, -1), I, 2); c.fill(m & ~move(m, 0, 1), I, 2)
    x0, x1 = min(p[0] for p in pts), max(p[0] for p in pts)
    for f, y, n in ((.3, 11, 5), (.42, 9, 3), (.72, 10, 4)):
        for j in range(n):
            px = int(x0 + (x1 - x0) * f + j)
            if m[y - j, px]:
                c.dot(px, y - j, C(I, 3)); c.dot(px + 1, y - j, C(I, 2)) if m[y - j, px + 1] else None
    return laid(c)


def drift(seed):
    """Snow the draught has laid down."""
    c, yy, xx = canvas(18, 18)
    f = (xx - 2) / 13
    top, low = 8.6 - 2.6 * np.sin(f * np.pi) + .8 * np.sin(f * 5 + seed), 9.6 + 1.8 * np.sin(f * np.pi) + .7 * np.sin(f * 6 + seed * 2)
    m = (yy >= top) & (yy <= low) & (xx > 1) & (xx < 16)
    c.fill(m, I, np.where(yy < top + 1.4, 5, 4)); c.fill(m & ~move(m, 0, -1), I, 2)
    return laid(c)


def ice_things():
    def cold(piece, lid):
        """Snow on whatever has stood here a winter, blown to one side: `lid`, its rows from the top."""
        cel, facts = piece
        yy_, xx_ = np.mgrid[0:cel.h, 0:cel.w]
        low = lid + 2 - np.round(xx_ * 2 / cel.w) + np.round(2 * noise(1, cel.w, 4, cel.w + lid))
        inner = cel.a & (cel.c != INK)
        cel.fill(inner & (yy_ < low), I, np.where(yy_ < low - 1, 5, 4))
        return cel, facts
    return {'lamp': ([ice_lamp(k) for k in range(6)], {'foot': [9, 33], 'cells': [0, 0], 'lies': 'face', 'flame': [8, 9]}),
            'stair_down': stair_down(I), 'stair_up': stair_up(I, near=I), 'gate_shut': gate(I, True), 'gate_open': gate(I, False),
            'chest': cold(chest('soil', S, False, 2), 3), 'chest_open': chest('soil', S, True, 2), 'barrel': cold(barrel('soil'), 4), 'crate': cold(crate('soil'), 5), 'boulder': ice_block(),
            'icicles_1': icicles(1, [(3, 4, 13), (8, 5, 22), (13, 4, 10)]), 'icicles_2': icicles(2, [(4, 5, 17), (9, 3, 9), (14, 4, 15)]), 'icicles_3': icicles(3, [(2, 3, 7), (6, 4, 11), (12, 6, 26)]),
            'frozen': mammoth(), 'bones': bones_ice(), 'crystal': crystal(), 'crystal_small': crystal_small(), 'plate_1': pane(18, [(2, 7), (7, 4), (12, 5), (15, 9), (12, 13), (6, 12)]), 'plate_2': pane(34, [(2, 8), (8, 4), (15, 5), (21, 3), (31, 7), (28, 11), (19, 12), (13, 14), (6, 12)]),
            'crack_1': crack(0, C(I, 1), C(I, 5)), 'crack_2': crack(1, C(I, 1), C(I, 5)), 'crack_3': crack(2, C(I, 1), C(I, 5)), 'drift_1': drift(6), 'drift_2': drift(13)}


# ---- the kings' vault

R, G = 'regal', 'oldgold'
GOLD = {'x': C(G, 0), 'z': C(G, 1), 'g': C(G, 2), 'y': C(G, 3), 'Y': C(G, 4), 'W': C(G, 5), 'k': INK,
        'r': C('wine', 2), 'R': C('wine', 3), 'q': C('wine', 1), 'b': C('slate', 2), 'B': C('slate', 3), 'l': C('water', 2), 'L': C('water', 4)}
ARM = """
yYYyyyyyggzz
xzzzzzzzzzxx
.yYyggggzzx.
..yyggggzx..
...ygzzzx...
.....yz.....
....yygz....
.....yz.....
...yYyggz...
..yYyggzzx..
...yggzzx...
.....gz.....
.....zx.....
......x.....""".split()


def king_lamp(frame):
    """A bronze bowl of oil at the end of a short arm. Somebody still fills it."""
    c = Cel(18, 34)
    c.map(3, 14, ARM, GOLD)
    c.dot(5, 16, C('reef', 3)); c.dot(5, 17, C('reef', 2)); c.dot(11, 24, C('reef', 2))  # its bronze has run green
    c.outline()
    fire(c, 8.5, 13, frame, 9, 3.2)
    return framed(c)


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
def armour(there):
    """Nobody in it: they were emptied and set here to keep watch. Not `there`: this one has left its boots and its helm."""
    c = Cel(26, 42)
    key_ = dict(GOLD, **IRON)
    key_.update({'4': C('soil', 3)})
    c.map(3, 1, ARMOUR if there else [('.' * (17 if i > 7 else 15) + row[17 if i > 7 else 15:]) if i < 24 else row for i, row in enumerate(ARMOUR)], key_)
    c.rect(4, 32, 21, 38, C(R, 2)); c.rect(4, 32, 21, 33, C(R, 3)); c.rect(4, 32, 16, 32, C(R, 4)); c.rect(4, 35, 21, 35, C(G, 2)); c.rect(13, 35, 15, 35, C(R, 0)); c.rect(4, 38, 21, 38, C(R, 0)); c.rect(19, 34, 21, 38, C(R, 1))
    c.map(8, 31, ['.kkkkkkkk.'], {'k': C(R, 1)})
    c.c[32, 21] = -1
    if not there:
        c.map(3, 26, FALLEN_HELM, key_)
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


CUP = """
yYYYYyz
gyYyygz
.yYyyz.
..yyz..
...y...
..yyz..
.yYyygz""".split()


def hoard():
    """Gold, as a dragon left it: with the hollow it slept in. Under all of it is somebody's crown."""
    c, yy, xx = canvas(44, 36)
    g = rng(91)
    top = lambda x: 15 + ((x - 21) / 19.) ** 2 * 14 + 3.4 * np.exp(-((x - 25) / 5.) ** 2) - 2 * np.exp(-((x - 13) / 4.) ** 2)
    m = (yy >= top(xx)) & (yy <= 32) & (xx >= 3) & (xx <= 40)
    c.fill(m, G, 1); c.fill(m & (yy < top(xx) + 9 - (xx - 12) * .22), G, 2); c.fill(m & (xx > 24) & (yy > 22 + (34 - xx) * .5), G, 0)
    coin = lambda x, y, t: c.map(int(x), int(y), ['.ab', 'bbc'], {'a': C(G, t + 1), 'b': C(G, t), 'c': C(G, max(0, t - 2))})
    for x in range(4, 38, 3):  # its crest, a slide down its flank, its foot: the coins one can count
        coin(x + int(g.integers(0, 2)), top(x + 1) - 1 + int(g.integers(0, 2)), 3 if x < 26 else 2)
    for x, y in ((9, 22), (13, 24), (12, 27), (17, 28), (22, 21), (26, 24), (31, 25), (33, 29), (28, 30), (22, 30), (6, 29)):
        coin(x, y, 3 if x < 22 else 2)
    for x in (3, 8, 14, 19, 25, 30, 36):
        coin(x, 31, 2 if x < 22 else 1)
    c.c[33:] = -1
    c.line(33, 8, 36, 22, C(S, 4)); c.line(34, 8, 37, 22, C(S, 1)); c.map(30, 5, ['y..Y.', '.yYYz', '..gz.'], GOLD); c.map(32, 1, ['.Y.', 'YqY', '.y.', '.y.'], GOLD)
    c.map(6, 18, CUP, GOLD); c.map(23, 13, CROWN, dict(GOLD, r=C(G, 0), b=C(G, 0)))
    for x, y, k in ((18, 26, 'q'), (29, 28, 'l')):
        c.map(x, y, ['.%s.' % k.upper() if k == 'l' else '.r.', k * 3, '.%s.' % k], GOLD)
    for x, y in ((10, 21), (31, 13), (23, 21), (16, 30), (35, 25), (26, 29)):
        if c.c[y, x] >= 0:
            shining(c, x, y, G, 5)
    return stand(c, cells=(2, 1))


def throne():
    """Too big for any of them. The dust has had it longer than the kings."""
    c, yy, xx = canvas(38, 54)
    c.rect(2, 44, 35, 50, C(R, 2)); c.rect(2, 44, 35, 45, C(R, 4)); c.rect(2, 47, 35, 47, C(G, 2)); c.rect(2, 47, 18, 47, C(G, 3)); c.rect(2, 50, 35, 50, C(R, 1)); c.rect(33, 45, 35, 50, C(R, 1))
    back = (np.abs(xx - 18.5) < 10.6) & (yy >= 8) & (yy <= 40) | (np.hypot((xx - 18.5) / 10.6, (yy - 9) / 6.4) < 1)
    c.fill(back, G, np.where(xx < 18, 3, 2)); c.fill(back & ~move(back, 1, 1), G, 5); c.fill(back & ~move(back, -1, 0), G, 0)
    inner = (np.abs(xx - 18.5) < 7.4) & (yy >= 10) & (yy <= 34) | (np.hypot((xx - 18.5) / 7.4, (yy - 11) / 4.4) < 1)
    c.fill(grow(inner), G, 0)
    c.fill(inner, 'wine', np.where((xx - 18.5) + (yy - 20) * .3 < -4, 2, 1)); c.fill(inner & ~move(inner, 1, 1), 'wine', 0)
    for y in (14, 20, 26):  # buttons
        for x in (14, 18, 22):
            c.dot(x + (y == 20) * 2, y, C('wine', 0)); c.dot(x + (y == 20) * 2, y - 1, C('wine', 3))
    c.rect(9, 33, 28, 38, C('wine', 2)); c.rect(9, 33, 28, 34, C('wine', 3)); c.fill((yy >= 33) & (yy < 35) & (np.abs(xx - 17.5) < 5), 'wine', 1); c.rect(9, 38, 28, 38, C('wine', 0))
    c.rect(8, 39, 29, 43, C(G, 2)); c.rect(8, 39, 29, 39, C(G, 4)); c.rect(8, 43, 29, 43, C(G, 0))
    for x in (4, 27):  # its arms end in a scroll
        c.rect(x, 27, x + 6, 43, C(G, 2)); c.rect(x, 27, x, 43, C(G, 4)); c.rect(x + 6, 28, x + 6, 43, C(G, 0)); c.rect(x, 26, x + 6, 28, C(G, 4)); c.rect(x + 1, 28, x + 6, 28, C(G, 1))
        c.map(x, 22, ['.YYyg..', 'YYyyygz', 'Yyxxggz', 'yygggzz', '.yggzz.'], GOLD)
    c.map(13, 1, ['....Y....', '.Y.YYy.y.', '.YyYYyyz.', 'YYqYxYqyz', 'gyyyyyygz'], GOLD)
    for x0, y0 in ((8, 6), (27, 6)):
        c.map(x0 - 1, y0 - 3, ['.Y.', 'YYz', '.y.'], GOLD)
    for x, n in ((10, 6), (19, 4), (25, 2)):  # dust on the seat
        c.rect(x, 33, x + n, 33, C('ash', 2))
    return stand(c, cells=(2, 1))


def carpet(k, v=0):
    """The kings' red, nine pieces row by row; its ends have a fringe. `v`: where the years have worn it through."""
    col, row = (k - 1) % 3, (k - 1) // 3
    y, x = np.mgrid[0:16, 0:16]
    far = np.full((16, 16), 99)
    side = np.minimum(x if col == 0 else far, 15 - x if col == 2 else far)
    end = np.minimum(y if row == 0 else far, 15 - y if row == 2 else far)
    d = np.minimum(side, end - 2)
    a = np.abs(x - 7.5) + np.abs(y - 7.5)
    W_ = 'wine'
    code = np.where(((x + y) % 16 == 0) | ((x - y) % 16 == 15), C(W_, 0), C(W_, 1))
    code = np.where(a < 4, C(W_, 0), code)
    code = np.where(a < 2, C(G, 1), code)
    code = np.select([d == 0, d == 1, d == 2, d == 3, d == 4, d == 5], [C(W_, 0), C(G, 1), C(G, 2), C(G, 1), C(W_, 0), C(W_, 2)], code)
    if v:  # worn from the middle out, never at a piece's edge, so that no seam shows
        n = noise(16, 16, 5, 400 + k * 5 + v) + np.minimum(0, np.minimum.reduce([x, 15 - x, y, 15 - y]) - 3) * .12
        code = np.where((n > .56) & (d > 3), C(W_, 1), code); code = np.where((n > .72) & (d > 3), C('soil', 1), code)
        code = np.where((n > .72) & (np.roll(n, 1, 0) <= .72) & (d > 3), C(W_, 0), code)
    fringe = np.where((x * 7 + v * 5 + k) % 11 == 3, -1, np.where(end == 0, C(G, 1), C(G, 2)))
    return laid(tile_of(np.where(d >= 0, code, np.where((x % 2 == 0) & (side >= 1), fringe, -1))), cell=[1, 1])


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


def vault_things():
    def gilded(piece):
        """Gold corners."""
        cel, facts = piece
        for x, y in ((2, 2), (cel.w - 5, 2), (2, cel.h - 5), (cel.w - 5, cel.h - 5)):
            cel.map(x, y, ['YYy', 'Yyg', 'ygz'], GOLD)
        return cel, facts
    trim = (G, 2)
    out = {'carpet_%d%s' % (k, '_%d' % (v + 1) if v else ''): carpet(k, v) for k in range(1, 10) for v in range(3)}
    out.update({'lamp': ([king_lamp(k) for k in range(6)], {'foot': [9, 33], 'cells': [0, 0], 'lies': 'face', 'flame': [9, 8]}),
                'stair_down': stair_down(R, trim=trim), 'stair_up': stair_up(R, trim=trim), 'gate_shut': gate(R, True, trim=trim), 'gate_open': gate(R, False, trim=trim),
                'chest': chest(T, G, False, 2), 'chest_open': chest(T, G, True, 2), 'barrel': barrel('soil'), 'crate': gilded(crate('pit')), 'boulder': drum_stone(),
                'armour': armour(True), 'armour_gone': armour(False), 'urn': urn(), 'banner': banner(('wine', 2), KINGS, G, G), 'pilaster': column(),
                'gold_heap': hoard(), 'throne': throne(), 'dust_1': gold_dust(1, [(4, 5), (10, 10)]), 'dust_2': gold_dust(5, [(8, 6)]), 'crack_1': crack(0, C(R, 0), C(R, 4)), 'crack_2': crack(1, C(R, 0), C(R, 4)), 'crack_3': crack(2, C(R, 0), C(R, 4)),
                'broken_1': broken(R, 3, *SHATTERED[0]), 'broken_2': broken(R, 3, *SHATTERED[1]), 'inlay_1': inlay(.7), 'inlay_2': inlay(.45), 'inlay_3': inlay(None)})
    return out


def planes(c, faces_, ramp, ridges=(), seams=()):
    """Stone as a mason or the frost leaves it: flat planes (corners, tone); `ridges`, worn edges that catch the light; `seams`, cracks with a lit lip."""
    for pts, t in faces_:
        c.fill(poly(c.h, c.w, pts), ramp, t)
    for (x0, y0, x1, y1), t in ridges:
        c.line(x0, y0, x1, y1, C(ramp, t))
    for pts in seams:
        for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
            c.line(x0 + 1, y0, x1 + 1, y1, C(ramp, 3)); c.line(x0, y0, x1, y1, C(ramp, 0))


def block_of(ramp, dark=0):
    """A boulder that came down and has not moved since: broader than it is high, one plane to the lamp, one that never sees it."""
    c = Cel(28, 26)
    planes(c, (([(5, 11), (10, 4), (18, 3), (21, 9), (13, 12)], 4 - dark), ([(5, 11), (13, 12), (12, 23), (5, 23), (3, 17)], 3 - dark),
               ([(13, 12), (21, 9), (20, 23), (12, 23)], 2 - dark), ([(18, 3), (22, 6), (25, 13), (25, 20), (22, 23), (20, 23), (21, 9)], 1)), ramp,
           (((6, 10, 10, 4), 5 - dark), ((11, 4, 17, 3), 5 - dark), ((6, 12, 13, 12), 4 - dark), ((13, 13, 12, 17), 3 - dark), ((22, 9, 24, 13), 2 - dark), ((4, 18, 5, 21), 2 - dark)),
           ([(16, 5), (15, 10), (17, 14), (16, 18)],))
    return c


WORN = {'e': C(S, 4), 'a': C(S, 4), 'b': C(S, 3), 'c': C(S, 2), 'd': C(S, 1), 'k': C(S, 0)}


def phosphor():
    """A basin the tide fills twice a day: the sea's own fire stays in it, and shines for nobody."""
    c, yy, xx = canvas(40, 26)

    def rocks(spots, seed):
        for i, (x, y, w, h, t) in enumerate(spots):
            pts = [(x - w / 2, y - h * .4), (x - w * .22, y - h), (x + w * .3, y - h * .88), (x + w / 2, y - h * .3), (x + w * .36, y), (x - w * .36, y)]
            c.fill(grow(poly(26, 40, pts)) & c.a, 'reef', 0)
            stone(c, pts, 'reef', t, seed + i, turn=1, chip=0)
    rocks(((10, 11, 9, 7, 1), (19, 10, 12, 8, 2), (29, 11, 9, 6, 1)), 700)
    a = np.arctan2(yy - 15, xx - 20)
    r = np.hypot((xx - 20) / 15.5, (yy - 14.6) / 6.6) / (1 + .12 * np.sin(a * 3 + 1) + .07 * np.sin(a * 5))
    water = r < 1
    c.fill(grow(water) & ~water, 'reef', 0)
    c.fill(water, 'water', np.where(r < .46, 4, np.where(r < .74, 3, 2)))
    for x, y, n, t in ((10, 14, 5, 4), (17, 12, 8, 5), (22, 15, 7, 5), (13, 17, 6, 4), (27, 13, 4, 4)):
        c.rect(x, y, x + n - 1, y, C('water', t))
    c.glow = np.where(water, c.c, c.glow)
    rocks(((5, 20, 8, 9, 2), (12, 24, 8, 5, 2), (30, 24, 8, 5, 1), (35, 20, 8, 8, 1)), 710)
    lip = c.a & (c.glow < 0) & grow(c.glow >= 0) & (c.c % 8 > 0)  # its light on the stones
    c.fill(lip, 'water', 1)
    c.glow = np.where(lip, C('water', 2), c.glow)
    return stand(c, cells=(2, 1), flame=[19, 13])


def driftwood():
    """A tree from another country, white with salt."""
    c = Cel(34, 18)
    rod(c, [(18, 11), (22, 14), (27, 14)], 1, 'cinders', 3); rod(c, [(10, 10), (8, 5)], .9, 'cinders', 4)
    rod(c, [(3, 12), (10, 10), (18, 11), (27, 8), (31, 4)], 1.7, 'cinders', 4)
    for x0, y0, n in ((7, 11, 6), (16, 11, 5), (24, 9, 4)):
        c.line(x0, y0, x0 + n, y0 - (x0 > 20), C('cinders', 2))
    c.outline(C('silt', 1))
    return laid(c)


def barnacles(c, spots):
    """A crust of them, grey, tight in a hollow: never two alike side by side."""
    for i, (x, y) in enumerate(spots):
        c.map(x, y, (['pq', 'rx'], ['pp', 'qx'], ['p', 'x'])[i % 3], {'p': C('cinders', 5), 'q': C('cinders', 4), 'r': C('cinders', 3), 'x': C('reef', 0)})


def long_bone(c, x0, y0, x1, y1):
    """A bone between two points: a knuckle at each end, lit from above."""
    n = int(max(abs(x1 - x0), abs(y1 - y0)))
    for i in range(n + 1):
        x, y = round(x0 + (x1 - x0) * i / n), round(y0 + (y1 - y0) * i / n)
        c.dot(x, y, C('ash', 5)); c.dot(x, y + 1, C('ash', 3))
    for x, y in ((x0, y0), (x1, y1)):
        c.rect(x, y - 1, x + 1, y - 1, C('ash', 5)); c.rect(x, y, x + 1, y, C('ash', 4)); c.rect(x, y + 1, x + 1, y + 1, C('ash', 2))


BLACK = {'i': C('blackiron', 2), 'I': C('blackiron', 4), 'j': C('blackiron', 1), 'J': C('blackiron', 0), 'k': INK,
         'o': (C('flame', 0), C('flame', 0)), 'O': (C('flame', 1), C('flame', 1)), 'w': (C('flame', 2), C('flame', 2)), 'q': (C('red', 0), C('red', 0))}


BASKET = """
IIiiiiiiiiijjj
kkkkkkkkkkkkkk
IOwiOOiowiOqij
.IOoiOwiOOioj.
.IqoiooiqOioj.
..Iqoiqoioqj..
..IiiiiiiiiJ..
....ijjjjJ....""".split()


CAGE = """
......kk......
.....k..k.....
......kk......
....iIIIij....
..iI.i..j.ij..
.iI..i..j..jj.
.I...i..j...j.
.i...i..j...j.
.i...i..j...j.
.i...i..j...j.
.i...i..j...j.
.i.TT.TTTTTTj.
.i...i..j...j.
.iIIIIiiijjjj.
..kkkkkkkkkk..""".split()


def cage():
    """They carried a bird down here to know when to run. Its cage is still on its hook."""
    c, yy, xx = canvas(18, 34)
    c.fill((xx >= 4) & (xx <= 14) & (yy >= 11) & (yy <= 19), 'ink', 0)
    c.rect(8, 1, 9, 4, C('blackiron', 2))
    c.map(2, 5, CAGE, {'k': C('blackiron', 2), 'i': C('rust', 2), 'I': C('rust', 4), 'j': C('rust', 1), 'T': C('soil', 2)})
    c.dot(6, 18, C('cinders', 5)); c.dot(7, 18, C('cinders', 3))  # one feather
    c.outline()
    return framed(c), {'foot': [9, 33], 'cells': [0, 0], 'lies': 'face'}


def quartz():
    """A seam of quartz through the rock, and in the quartz what they dug for."""
    c, yy, xx = canvas(18, 34)
    band = lambda top, low: poly(34, 18, top + low[::-1])
    a = band([(0, 5), (3, 6), (6, 10), (10, 11)], [(0, 9), (2, 12), (5, 16), (10, 18)]) | band([(8, 15), (12, 15), (14, 19), (17, 20)], [(8, 21), (11, 22), (13, 26), (17, 26)])
    a &= (xx > 0) & (xx < 17)
    c.fill(grow(a) & ~a & (xx > 0) & (xx < 17), 'pit', 0)
    c.line(9, 11, 12, 8, C('pit', 0)); c.line(9, 10, 12, 7, C('ash', 2))
    u = xx * .8 + yy * .5 + noise(34, 18, 4, 31) * 3  # it breaks across
    k = np.digitize(u, (6.5, 10.5, 13.5, 18.5, 22.5))
    c.fill(a, 'ash', np.array([3, 2, 4, 2, 3, 2])[k]); c.fill(a & ~move(a, 0, 1), 'ash', 4); c.fill(a & ((k != move(k, 1, 0, 0)) & move(a, 1, 0) | ~move(a, 0, -1)), 'ash', 1)
    for x, y, rows_ in ((3, 10, ['yy.', 'ggz']), (11, 19, ['.y.', 'yyg', '.gz'])):
        c.map(x, y, rows_, {'y': C('oldgold', 4), 'g': C('oldgold', 2), 'z': C('oldgold', 1)})
    shining(c, 12, 19, 'oldgold', 4)
    return hung(c, line=False)


CRESSET = """
.I...ii...j.
.I...ii...j.
.II..ii..jj.
..IiiiiiijJ.
...IiiiijJ..
....IiijJ...
.....ij.....
.....Ij.....
.....Ij.....
....IiijJ...
.....Ij.....
.....Ij.....
.....Ij.....
.....Ij.....
.....jJ.....""".split()


def ice_block():
    """Fallen from the roof: clear through, but for the break it will part along."""
    c = Cel(30, 28)
    planes(c, (([(9, 5), (16, 2), (22, 7), (14, 10)], 5), ([(3, 14), (9, 5), (14, 10), (11, 24), (5, 23)], 3), ([(14, 10), (19, 15), (18, 25), (11, 24)], 2), ([(14, 10), (22, 7), (26, 16), (23, 23), (18, 25), (19, 15)], 1)), I,
           (((9, 5, 16, 2), 5), ((14, 10, 11, 23), 5), ((14, 10, 19, 15), 4), ((19, 15, 18, 24), 3), ((9, 6, 4, 13), 5), ((22, 8, 25, 15), 2), ((6, 21, 11, 16), 4), ((11, 16, 18, 22), 3)))
    yy, xx = np.mgrid[0:28, 0:30]
    m = (yy >= 23 + np.sin(xx / 2.6)) & (yy <= 25) & (np.abs(xx - 14) < 13 - (25 - yy))
    c.fill(m, I, np.where(yy < 25, 5, 4))
    return stand(c, bed=m)


FALLEN_HELM = """
...rR....
..kkkkkk.
.kIIiiijk
kIIiiijjk
kkkkiiijk
kzygkiijk
.kiijjjk.
..kkkkkk.""".split()


def drum_stone():
    """A length of column, come down with the piece of roof it was holding."""
    c, yy, xx = canvas(30, 22)
    for y, t in zip(range(3, 19), (4, 5, 3, 2, 4, 3, 1, 3, 2, 1, 2, 1, 0, 1, 1, 0)):
        c.rect(8, y, 26 - (y * 5) % 3 - (y > 14) * 2, y, C(R, t))
    end = ellipse(22, 30, 8, 10.5, 5.4, 8.2)
    c.fill(end, R, 3); c.fill(end & ~move(end, 1, 1), R, 5); c.fill(end & ~move(end, -1, -1), R, 1); c.fill(ellipse(22, 30, 8.5, 11, 1.6, 2.2), R, 0)
    for pts in ([(4, 7), (7, 9), (6, 14)], [(17, 3), (16, 8), (19, 12), (18, 18)]):
        for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
            c.line(x0 + 1, y0, x1 + 1, y1, C(R, 4)); c.line(x0, y0, x1, y1, C(R, 0))
    c.rect(21, 3, 23, 3, C(G, 2)); c.rect(22, 4, 23, 7, C(G, 3)); c.rect(23, 8, 23, 12, C(G, 1))  # what is left of its gold ring
    return stand(c)


def doorway(c, cx, y_arch, rx, ry, foot, thick, ramp, lip, seed):
    """The stones round an opening, cut to fit once: they have moved since. Returns the opening."""
    g = rng(seed)
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    hole = ellipse(c.h, c.w, cx, y_arch, rx, ry) | ((np.abs(xx - cx) < rx) & (yy >= y_arch) & (yy <= foot))
    c.fill(grow(grow(hole)) & (yy <= foot), ramp, 0)
    cuts = np.cumsum([0] + list(g.uniform(.7, 1.3, 7))); cuts = cuts / cuts[-1] * np.pi
    for i, (a, b) in enumerate(zip(cuts, cuts[1:])):  # over the arch, from its right to its left; the middle one is its key
        out = thick + g.uniform(-.9, .3) + (1.2 if i == 3 else 0)
        at = lambda k, r: (cx + np.cos(k) * (rx + r), y_arch - np.sin(k) * (ry + r))
        stone(c, [at(a + .05, out), at((a + b) / 2, out + .5), at(b - .05, out), at(b - .05, -1), at(a + .05, -1)], ramp, lip - (1 if i < 3 else 0) - (g.random() < .25), seed + i, turn=.3, chip=.45)
    for side in (-1, 1):  # its two sides, in stones long and short
        y, k = y_arch + 1, 0
        while y < foot:
            h = min(foot - y + 1, int(g.integers(5, 9)))
            h = h if foot - y - h > 3 else foot - y + 1
            w = thick - (1.6 if (k + (side > 0)) % 2 else 0) + g.uniform(-.4, .3)
            x0, x1 = (cx - rx - w, cx - rx + 1) if side < 0 else (cx + rx - 1, cx + rx + w)
            stone(c, [(x0, y + .3), (x1, y + .3), (x1, y + h - 1), (x0, y + h - 1)], ramp, lip - (side > 0) - (k == 1), seed + 20 + k * 2 + side, turn=.4, chip=.5)
            y += h; k += 1
    c.c = np.where(hole, INK, c.c)
    return hole


def damp(seed, ramp, tone, light):
    """A place that never dries: darker, and along one side the light finds it wet."""
    c, yy, xx = canvas(34, 18)
    a = np.arctan2((yy - 9) * 2, xx - 17)
    m = np.hypot((xx - 17) / 12.5, (yy - 9) / 5) < 1 + .16 * np.sin(a * 2 + seed) + .12 * np.sin(a * 5 + seed * 3)
    c.fill(m & (xx > 0) & (xx < 33) & (yy > 0) & (yy < 17), ramp, tone)
    for f, dy, n in ((.3, 2, 5), (.46, 3, 3), (.62, -1, 4)):
        for i in range(n):
            x, y = int(33 * f) + i, 9 + dy
            if m[y, x]:
                c.dot(x, y, C(ramp, light))
    return laid(c)


def broken(ramp, tone, gap, run):
    """A flag something heavy has come down on: it has parted along one line, and a side of it has sunk. `gap`: the opening; `run`: where the crack goes on."""
    c = Cel(18, 18)
    for (x0, y0), (x1, y1) in zip(run, run[1:]):
        c.line(x0, y0 + 1, x1, y1 + 1, C(ramp, tone + 1)); c.line(x0, y0, x1, y1, C(ramp, max(0, tone - 2)))
    m = poly(18, 18, gap)
    c.fill(move(m, 0, 1) & ~m, ramp, tone + 1)
    c.fill(m, ramp, max(0, tone - 2)); c.fill(m & ~move(m, 0, -1), ramp, max(0, tone - 1))
    return laid(c)


SHATTERED = (([(1, 11), (5, 8), (9, 7), (13, 8), (16, 6), (13, 10), (8, 10), (5, 11)], [(9, 9), (10, 12), (8, 15)]),
             ([(2, 5), (6, 6), (9, 9), (13, 10), (16, 13), (11, 13), (7, 10), (5, 8)], [(8, 9), (11, 6), (15, 5)]))


def pebbles(spots):
    """(x, y, width, ramp, tone): stones trodden into the floor."""
    c = Cel(18, 18)
    for x, y, w, ramp, t in spots:
        m = ellipse(18, 18, x, y, w / 2, w * .32)
        c.fill(move(m, 0, 1) & ~m, ramp, t - 1); c.fill(m, ramp, t); c.fill(m & ~move(m, 0, 1) & (np.arange(18)[None, :] < x + w * .3), ramp, t + 1)
    return laid(c)


def board():
    """A board trodden half under: there was a way here."""
    c, yy, xx = canvas(34, 18)
    m = poly(18, 34, [(3, 7), (27, 4), (30, 8), (27, 9), (24, 8.6), (5, 11.6)])
    c.fill(m, T, 2); c.fill(m & ~move(m, 0, 1), T, 4); c.fill(m & ~move(m, 0, -1), T, 1); c.line(8, 8, 19, 7, C(T, 1)); c.line(14, 9, 25, 7, C(T, 3))
    c.dot(6, 9, C('blackiron', 3)); c.dot(25, 6, C('blackiron', 3)); c.dot(6, 10, C('rust', 1))
    c.c[noise(18, 34, 4, 77) + (yy > 8) * .12 > .74] = -1  # what the floor has taken back
    return laid(framed(c))


def inlay(left):
    """A lozenge let into the floor. `left`: how much of its gold has not been trodden or prised out; None: somebody had a chisel."""
    c, yy, xx = canvas(18, 18)
    d = np.abs(xx - 8.5) + np.abs(yy - 8.5)
    c.fill(d <= 6, R, 2 if left is None else 1); c.fill(d < 3, R, 2)
    if left is None:
        c.fill((d <= 5) & (yy < 8), R, 1); c.line(5, 10, 8, 13, C(R, 4)); c.line(9, 13, 11, 11, C(R, 4)); c.map(7, 8, ['bbc.', '.ccb', '..bc'], {'b': C(R, 3), 'c': C(R, 1)})
    else:
        c.fill((d == 4) & (noise(18, 18, 3, 140 + int(left * 10)) < left), G, np.where(yy < 8, 3, 2))
    return laid(c)


SPADE = """
.IiiJ.
...h..
...h..
...w..
...h..
...w..
...w..
...h..
..IiJ.
.IIiij
.IiiiJ
.IiiiJ
.jiijJ
..iiJ.
...J..""".split()


def pocket():
    """A pocket cut square into the rock, ore still at the back of it, and the wedge where it was left."""
    c, yy, xx = canvas(18, 34)
    hole = poly(34, 18, [(3, 12), (9, 10.5), (15, 11.5), (15.4, 20), (13, 23), (4, 22.5), (2.4, 17)])
    c.fill(grow(hole), 'pit', 1); c.fill(hole, 'ink', 0)
    c.fill(hole & ~move(hole, -2, 0), 'pit', 2); c.fill(hole & ~move(hole, 0, -2), 'pit', 3); c.fill(hole & ~move(hole, 0, -1), 'pit', 4)
    for i, (x, y, r) in enumerate(((5.6, 15, 1.4), (11, 17.6, 1.9), (7.4, 18.4, 2.3))):
        chunk(c, x, y, r, 'blackiron', 40 + i, 'blue' if i == 2 else None)
    c.rect(11, 8, 12, 14, C(S, 1)); c.rect(11, 8, 11, 13, C(S, 3)); c.rect(10, 7, 13, 8, C(S, 2)); c.rect(10, 7, 12, 7, C(S, 4))
    for x, y in ((2, 25), (5, 26), (8, 25)):  # the pick's marks, all from one hand
        c.line(x, y, x + 2, y + 2, C('pit', 1)); c.line(x + 1, y, x + 3, y + 2, C('pit', 4))
    return hung(c, line=False)


CHEST = """
..bHJaaaaabbbHJb..
.aaHJaaaaaaabHJbb.
aabHJbbbbbbbbHJbbc
abbIKbbbbbbccIKbcc
bbbIKbccbbbbbIKccd
bccIKccHIIJccIKccd
ccdIKcdIJJKdcIKcdd
JIIIIIIIkkKIIIIJKL
kkkkkkkIkkKkkkkkkk
edeKLeeIJJKeeKLeee
dccJKcdJKKLdcJKccd
dcbJKbccddccbJKccd
dccJKccccbbccJKcdd
eedKLeedeeeedKLeee
dbcJKbbcccbbcJKccd
JccJKcccbcccdJKcdK
IJdJKcddccdcdJKdKL
KLLLLeeeeeeeeLLLLL""".split()


CHEST_LID = """
..IIIIIIIIIIIIJJ..
.IddddddddddddddK.
IdeKLeeeeeeeeKLeeK
IeeKLeeeeeeeeKLeeK
IeeKLkeeeeeeeKLeeK
JeeKLkkkkkkkkKLekL
JekKLkkkkkkkkKLkkL
Jkkkkkkkkkkkkkkkkl
JkkkkkkkkkkkkkkkkL
kkkkkkkkzgkkkkkkkk
kkkkkzgGygzkkzkkkk
kkkzgygzgyGgzgzkkk
kkzgyGgyzgzgygyzkk
kzgzgygzgygzGgzgzk
JIIIIIIIIIIIIIIJKL""".split()
