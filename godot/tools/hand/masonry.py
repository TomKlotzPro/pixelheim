"""How every house is built: plots, walls, beams, windows, doors, roofs, chimneys. Light from the upper left.

A house, in this order: `c, p = plot(6, 5)`; its walls; the windows and what hangs on them; the roof (it shades the
wall under its eave); the chimney; the door; what stands before it; `c.outline()`; `p.facts(...)`.
"""
from kit import *

# ---- where a house stands


class Plot:
    """Its footprint on the canvas. x0, x1: its first and last column; y: the last row it paints (the outline lies under
    it); top: the footprint's first row. The roof's ridge may rise `rise` px above `top`."""

    def __init__(self, w, h, rise):
        self.cells, self.x0, self.x1 = [w, h], 12, 11 + w * 16
        self.top, self.y = rise + 1, rise + h * 16 - 1
        self.foot = [12 + w * 8, rise + h * 16 + 1]

    def door(self, col):
        """The middle of a column of cells."""
        return 12 + col * 16 + 8

    def facts(self, door=None, chimneys=(), lamp=None, sign=None, sway=(), **more):
        return dict({'cells': self.cells, 'foot': self.foot, 'door': door, 'chimneys': [list(q) for q in chimneys],
                     'lamp': lamp, 'sign': sign, 'sway': [list(q) for q in sway]}, **more)


def plot(w, h, rise=40):
    """A clear canvas for a house of w x h cells, 12 px of margin each side."""
    return Cel(w * 16 + 24, rise + h * 16 + 2), Plot(w, h, rise)


def grid_of(cel):
    return np.mgrid[0:cel.h, 0:cel.w]


# ---- walls


def beam(cel, x0, y0, x1, y1, wide=3, burnt=False, lift=0):
    """A squared timber from end to end: lit on its upper left edge, dark on the other. `lift=1`: new pale wood."""
    tones = {2: (4, 2), 3: (4, 3, 1), 4: (4, 3, 3, 1), 5: (4, 3, 3, 2, 1)}[wide]
    flat = abs(x1 - x0) >= abs(y1 - y0)
    for i, t in enumerate(tones):
        t = max(0, t - 2) if burnt else t + lift
        if flat:
            cel.line(x0, y0 + i, x1, y1 + i, C('timber', t))
        else:
            cel.line(x0 + i, y0, x1 + i, y1, C('timber', t))


def rubble(cel, x0, y0, x1, y1, seed, base=3, course=5, wide=(5, 11), mortar=None):
    """Field stones in dark mortar: no two alike, each lit on its top left, some asleep in one tone."""
    g = rng(seed)
    cel.rect(x0, y0, x1, y1, C('stone', max(0, base - 2) if mortar is None else mortar))
    cel.roof[max(0, int(y0)):int(y1) + 1, max(0, int(x0)):int(x1) + 1] = -2  # stone on slates is a stack, not more roof
    y = y0
    while y <= y1:
        h = min(course + int(g.integers(-1, 2)), y1 - y + 1)
        x = x0 - int(g.integers(0, 5))
        while x <= x1:
            w = int(g.integers(*wide))
            t = base + int(g.choice([0, 0, 0, 0, 1, -1, -1]))
            lit = g.random() < .6
            for j in range(max(1, h - 1)):
                for i in range(w - 1):
                    if i in (0, w - 2) and j in (0, h - 2) and h > 3 and not (i == 0 and j and g.random() < .3):
                        continue
                    tt = t + (lit and j == 0 and 0 < i < w * .6) - (j == h - 2 and h > 3 and i > 1) - (i == w - 2 and w > 5 and j > 0)
                    if x0 <= x + i <= x1 and y + j <= y1:
                        cel.dot(x + i, y + j, C('stone', tt))
            x += w
        y += h


def ashlar(cel, x0, y0, x1, y1, seed, base=3, course=7, wide=14):
    """Dressed stone, for whoever could pay for it: level courses, tight joints, a few blocks lighter or darker."""
    g = rng(seed)
    for k, y in enumerate(range(y0, y1 + 1, course)):
        x = x0 - (k % 2) * (wide // 2)
        while x <= x1:
            t = base + int(g.choice([0, 0, 0, 0, 0, 1, -1]))
            a, b, d = max(x, x0), min(x + wide - 1, x1), min(y + course - 1, y1)
            if a <= b:
                cel.rect(a, y, b, d, C('stone', t))
                cel.rect(a, d, b, d, C('stone', t - 1)); cel.rect(b, y, b, d, C('stone', t - 1))
                if g.random() < .55 and b - a > 4:
                    cel.rect(a, y, a + (b - a) // 2, y, C('stone', t + 1))
            x += wide


def wall(cel, x0, y0, x1, y1, seed, shade_to=6, ramp='plaster', warm=4):
    """Lime plaster: one warm tone, a cooler foot, the eave's shadow on top."""
    h, w = cel.h, cel.w
    m = np.zeros((h, w), bool)
    m[y0:y1 + 1, x0:x1 + 1] = True
    yy = np.mgrid[0:h, 0:w][0]
    n = .6 * noise(h, w, 13, seed, 7) + .4 * noise(h, w, 4, seed + 1, 3)
    t = np.full((h, w), warm)
    t[n > .66] = warm + 1
    t[(n < .33) | (yy > y1 - 3 - 4 * noise(h, w, 6, seed + 2))] = warm - 1
    t[yy < y0 + shade_to + (noise(h, w, 9, seed + 3) > .5)] = warm - 2
    t[yy < y0 + 2] = warm - 3
    cel.fill(m, ramp, tidy(t, m, 2))
    return m


def boards(cel, x0, y0, x1, y1, seed, ramp='timber', base=3, wide=5, upright=True):
    """Planks side by side, upright or lying: each its own age, a dark joint, a nail here and there."""
    g = rng(seed)
    a, b = (x0, x1) if upright else (y0, y1)
    p = a
    while p <= b:
        n = wide + int(g.integers(-1, 2))
        t = base + int(g.choice([0, 0, 0, 1, -1]))
        q = min(p + n - 1, b)
        if upright:
            cel.rect(p, y0, q, y1, C(ramp, t)); cel.rect(p, y0, p, y1, C(ramp, t + 1)); cel.rect(q, y0, q, y1, C(ramp, t - 2))
            if g.random() < .5:  # one long crack, never across
                k, s = int(g.integers(p + 1, max(p + 2, q))), int(g.integers(y0, y1 + 1))
                cel.rect(k, s, k, min(y1, s + int(g.integers(4, 10))), C(ramp, t - 1))
        else:
            cel.rect(x0, p, x1, q, C(ramp, t)); cel.rect(x0, p, x1, p, C(ramp, t + 1)); cel.rect(x0, q, x1, q, C(ramp, t - 2))
            k = int(g.integers(x0, x1 + 1))
            cel.rect(k, p, k, q, C(ramp, t - 2))
        p += n


# ---- windows, shutters, doors
# A letter with two codes shines: (by day, at night). `unlit(...)` is the same window with nobody home.

GLASS = {
    'T': C('timber', 4), 'R': C('timber', 1), 't': C('timber', 2), 'S': C('timber', 5), 's': C('timber', 2), 'k': C('timber', 0),
    'g': (C('blue', 1), C('flame', 3)), 'G': (C('blue', 2), C('flame', 3)), 'h': (C('blue', 3), C('flame', 4)),
    'd': (C('blue', 0), C('flame', 2)), 'c': (C('plaster', 4), C('flame', 3)), 'C': (C('plaster', 2), C('flame', 2)),
    'o': (C('ink', 0), C('flame', 3)), 'O': (C('ink', 1), C('flame', 2)), 'q': (C('timber', 1), C('flame', 2)),
}
CASEMENT = '''
TTTTTTTTTTTTTTR
TkkkkkktkkkkkkR
TccghGgtgghccCR
TcghGggtghGgcCR
TchGgggthGggcCR
TcGggdgtGggdgCR
TtttttttttttttR
TghGggdthGgggdR
ThGgggdtGggggdR
TGggcddtgggcddR
TggcCddtggcCddR
SSSSSSSSSSSSSSSS
ssssssssssssssss'''.split()
ATTIC = '''
...TTTTT...
..TkkkkkR..
.TkgGtggkR.
TkgGhtggdkR
TkGhgtgGdkR
TkttttttttR
TkhGgtgGdkR
TkGggtGgdkR
TkggdtgddkR'''.split()
SLIT = '''
TTTTTTT
TkkkkkR
TkhGgkR
TkGgdkR
TkggdkR
TkttttR
TkhGgkR
TkGgdkR
TkggdkR
TkgddkR
SSSSSSSS
ssssssss'''.split()
OPEN = '''
TTTTTTTTTTTTTTTTTTTTR
TkkkkkkkkkkkkkkkkkkkR
TkooooooooooooooooooR
TkoooqqoooooooqqooooR
TkoooqOoooooooqOooooR
TkooooooooooooooooooR
TkoqqqqqqqqqqqqqqqooR
TkooOoooOooooOooOoooR
TkoOOooOOoooOOoOOoooR
TkooooooooooooooooooR
TkooooooooooooooooooR'''.split()
LOAF = '''
....wwwww.....
..wbbcbbbcw...
.wbwbbcbbbcc..
wbbbwbbcbbbcd.
bbcbbwbbcbbcdd
bbbcbbbbbcbcdd
.cccccccccddd.'''.split()
LOAF_KEY = {'w': (C('hair', 4), C('hair', 3)), 'b': (C('hair', 3), C('hair', 2)), 'c': (C('hair', 2), C('hair', 1)), 'd': (C('hair', 1), C('hair', 0))}


def unlit(key):
    return {k: v[0] if isinstance(v, tuple) else v for k, v in key.items()}


def window(cel, x, y, rows=CASEMENT, lit=True, key=GLASS):
    """`x`, `y`: its frame's top left. CASEMENT 16 x 13, ATTIC 11 x 9, SLIT 8 x 12, OPEN 21 x 11."""
    cel.map(x, y, rows, key if lit else unlit(key))
    cel.up(x, x + len(rows[0]) - 1, y + len(rows) - 2)


def shutter(cel, x, y, h, w=5, lit=True, ramp='water'):
    """A plank shutter folded back on the wall; `lit`: the one on the window's left."""
    a, b, c = (4, 3, 2) if lit else (3, 2, 1)
    cel.rect(x, y, x + w - 1, y + h - 1, C(ramp, b))
    cel.rect(x, y, x, y + h - 1, C(ramp, a))
    cel.rect(x, y, x + w - 1, y, C(ramp, a))
    cel.rect(x + w - 1, y, x + w - 1, y + h - 1, C(ramp, c - 1))
    cel.rect(x + w // 2, y + 1, x + w // 2, y + h - 2, C(ramp, c))
    for yy in (y + 2, y + h - 4):
        cel.rect(x + 1, yy, x + w - 2, yy, C(ramp, c))
        cel.dot(x + 1, yy + 1, C(ramp, a))


def door(cel, cx, y, ramp='blue', w=18, h=30, step=True, stone=False):
    """A shut plank door, `cx` its middle, `y` the last row painted: frame, five planks, two straps, a latch, a worn step.
    Returns its opening [x0, y0, x1, y1]."""
    x0, x1, y1 = cx - w // 2, cx - w // 2 + w - 1, y - (3 if step else 0)
    y0 = y1 - h + 1
    if stone:
        cel.rect(x0 - 3, y0 - 4, x1 + 3, y1, C('stone', 2)); cel.rect(x0 - 3, y0 - 4, x1 + 3, y0 - 3, C('stone', 4)); cel.rect(x0 - 3, y0 - 4, x0 - 2, y1, C('stone', 4))
        cel.up(x0 - 3, x1 + 3, y0 - 4)
        for k in range(y0 + 3, y1, 7):
            cel.rect(x0 - 3, k, x0 - 1, k, C('stone', 2)); cel.rect(x1 + 1, k, x1 + 3, k, C('stone', 1))
    else:
        cel.rect(x0 - 3, y0 - 3, x1 + 3, y1, C('timber', 2)); cel.rect(x0 - 3, y0 - 3, x1 + 3, y0 - 2, C('timber', 4))
        cel.rect(x0 - 3, y0 - 3, x0 - 2, y1, C('timber', 4)); cel.rect(x1 + 3, y0 - 2, x1 + 3, y1, C('timber', 0))
        cel.up(x0 - 3, x1 + 3, y0 - 3)
    cel.rect(x0, y0, x1, y1, C(ramp, 2))
    n = w / 5
    for i in range(5):
        a, b = int(x0 + i * n), int(x0 + (i + 1) * n) - 1
        t = (3, 2, 2, 2, 1)[i]
        cel.rect(a, y0, b, y1, C(ramp, t)); cel.rect(a, y0, a, y1, C(ramp, t + (i < 3))); cel.rect(b, y0, b, y1, C(ramp, t - 1))
    cel.rect(x0, y0, x1, y0 + 2, C(ramp, 0))  # the lintel's shade
    for k in (y0 + 6, y1 - 6):
        cel.rect(x0, k, x1 - 4, k + 1, C('stone', 1)); cel.rect(x0, k, x0 + 5, k, C('stone', 3))
    cel.dot(x1 - 2, y0 + h // 2, C('flame', 3)); cel.dot(x1 - 2, y0 + h // 2 + 1, C('flame', 1))
    if step:
        cel.rect(x0 - 5, y - 2, x1 + 5, y, C('stone', 2)); cel.rect(x0 - 4, y - 2, x1 + 4, y - 1, C('stone', 4)); cel.rect(x0 + 2, y - 2, x1 - 2, y - 2, C('stone', 5))
    return [x0, y0, x1, y1]


# ---- what hangs on a wall

LANTERN = '''
..iii..
.iIIij.
IIIiijj
.GYYyJ.
.GyyYJ.
.GyyYJ.
.YyYYJ.
iiijjjJ
.ijjjJ.'''.split()
LANTERN_KEY = {'i': C('stone', 2), 'I': C('stone', 4), 'j': C('stone', 1), 'J': C('stone', 0),
               'G': (C('plaster', 5), C('flame', 4)), 'y': (C('flame', 3), C('flame', 4)), 'Y': (C('plaster', 3), C('flame', 3))}


def lantern(cel, x, y, left=False):
    """By the door, on its iron hook; `x`, `y`: where the hook leaves the wall (`left`: it hangs to the left of it).
    Returns the flame's place, for "lamp"."""
    s = -1 if left else 1
    cel.line(x, y, x + 5 * s, y, C('stone', 1)); cel.dot(x, y + 1, C('stone', 1)); cel.dot(x + 5 * s, y + 1, C('stone', 1))
    one = Cel(9, 11); one.map(1, 1, LANTERN, LANTERN_KEY); one.up(2, 6, 2); one.outline()
    x0 = x + 5 * s - 4
    cel.put(one, x0, y + 1)
    return [x0 + 4, y + 6]


def bracket(cel, x, y, left=False):
    """An iron arm to hang a board 18 x 14 from; `x`: the wall it leaves. Returns the board's top middle, for "sign"."""
    s = -1 if left else 1
    cel.line(x, y, x + 20 * s, y, INK); cel.line(x + s, y - 1, x + 18 * s, y - 1, C('stone', 2)); cel.up(min(x, x + 18 * s) + 1, max(x, x + 18 * s) - 1, y - 1); cel.dot(x + 4 * s, y - 1, C('stone', 4))
    cel.dot(x + 21 * s, y - 1, INK); cel.dot(x + 21 * s, y - 2, C('stone', 2))  # its curl
    cel.line(x, y + 5, x + 5 * s, y + 1, INK)
    return [x + 11 * s, y + 1]


def leafy(cel, spots, seed, tones=(3, 4, 5), flowers=None, ramp='leaf'):
    """Climbers and small bushes: overlapping leaves of three pixels, dark ones first. `spots`: (x, y, radius, how many)."""
    g, was = rng(seed), cel.c.copy()
    shape = [((0, 0), (1, 0), (0, 1)), ((0, 0), (1, 0), (1, 1)), ((0, 0), (0, 1), (1, 1)), ((0, 0), (1, 0), (2, 0), (1, 1))]
    for k, t in enumerate(tones):
        for x, y, r, n in spots:
            for _ in range(int(n * (1.3 - .4 * k))):
                a, d = g.random() * 6.28, r * np.sqrt(g.random())
                px, py = x + d * np.cos(a) - k * .5, y + d * np.sin(a) - k * .6
                for dx, dy in shape[g.integers(4)]:
                    cel.dot(px + dx, py + dy, C(ramp, t))
    cel.leafy = np.where(cel.c != was, cel.c, cel.leafy)
    for x, y in flowers or []:
        cel.dot(x, y, C('red', 4)); cel.dot(x + 1, y, C('red', 3)); cel.dot(x, y + 1, C('red', 3)); cel.dot(x + 1, y + 1, C('red', 2))


def flower_box(cel, x, y, w, seed):
    """Under a window: `y` the box's top."""
    cel.rect(x, y, x + w - 1, y + 3, C('timber', 3)); cel.rect(x, y, x + w - 1, y, C('timber', 4)); cel.rect(x, y + 3, x + w - 1, y + 3, C('timber', 1))
    n = max(2, w // 4)
    leafy(cel, [(x + 2 + i * (w - 5) / (n - 1), y - 1, 1.7, 5) for i in range(n)], seed,
          flowers=[(x + 1 + int(i * (w - 4) / (n - 1)), y - 2 - (i * 7 + seed) % 2) for i in range(n)])


# ---- roofs

LIP = np.array([3, 4, 5, 5, 5, 4, 3])  # a tile's round foot: the last row it covers, column by column
SLATE = np.array([4, 5, 5, 5, 5, 5, 5])  # a slate's: square, one corner gone
SUNNY = {'tile': 4.9, 'stone': 3.2, 'water': 2.9, 'woad': 2.7, 'madder': 2.7, 'wine': 2.9, 'timber': 3.6, 'leaf': 4.0, 'lilac': 2.4}  # each matter's tone where the sun falls


def tiled(cel, mask, down, across, base, seed, ramp='tile', busy=None, lip=LIP):
    """Lays round-footed tiles on `mask`. `down`: px from the ridge, `across`: px along the course;
    `base`: each pixel's tone, read at the tile's middle so light changes from tile to tile.
    `busy` (0..1): how drawn each tile is; the others only hint at their course. Returns each pixel's course, tile and tone."""
    g = rng(seed)
    down, across = down.astype(int), across.astype(int)
    r, v = down // 6, down % 6
    u = (across + (r % 2) * 3 + 700) % 7
    gap = v > lip[u]
    r2 = np.where(gap, r + 1, r)
    c = (across + (r2 % 2) * 3 + 700) // 7
    # one tone a tile: the light there, and its own age
    rows, cols = 60, 160
    age = g.choice([0] * 9 + [-1, -1, 1], (rows, cols))
    clump = np.kron(g.random((20, 40)), np.ones((3, 4)))[:rows, :cols]
    age = np.where(clump > .8, np.minimum(age, 0) - (g.random((rows, cols)) > .7), age)
    drawn = g.random((rows, cols))
    rr, cc = np.clip(r2, 0, rows - 1), np.clip(c, 0, cols - 1)
    key = rr * cols + cc
    light = np.zeros(rows * cols)
    count = np.zeros(rows * cols)
    b = np.broadcast_to(base, mask.shape)
    np.add.at(light, key[mask], b[mask])
    np.add.at(count, key[mask], 1)
    tile_tone = np.round(light / np.maximum(count, 1)).reshape(rows, cols) + age
    t = tile_tone[rr, cc]
    want = .62 if busy is None else np.broadcast_to(busy, mask.shape)
    d = drawn[rr, cc] < want
    t = np.where(gap, t - 2, t)
    t = np.where(~gap & (v == 0), t - np.where(d, 2, 1), t)
    t = np.where(~gap & (u == 6) & (v > 0) & d, t - 1, t)
    t = np.where(~gap & (v == lip[u]) & d & (u < 5), t + 1, t)
    cel.fill(mask, ramp, t)
    cel.roofed(mask)
    return rr, cc, t


def slope(cel, x0, x1, top, foot, seed, ramp='tile', hip=0, sag=2.5, lip=LIP, ridge=None, sun=0.0):
    """A whole front slope: tiles, ridge, the dark under its foot, its shade on the wall. `x0`, `x1`: the ends of its foot;
    `top`, `foot`: rows; `hip`: px each end draws in at the top; `sag`: how tired the ridge is; `ridge`: the ridge tiles'
    ramp. Returns (mask, course, tile, tone): what accidents need (`np.isin(course * 100 + tile, [...])`)."""
    h, w = cel.h, cel.w
    yy, xx = grid_of(cel)
    mid, half = (x0 + x1) / 2, (x1 - x0) / 2
    line = top + np.round(sag * np.sin(np.pi * np.clip((xx - x0) / (x1 - x0), 0, 1)) + (sag > 0) * .8 * np.sin(xx / 17 + seed)).astype(int)
    down = yy - line
    f = np.clip(down / (foot - top), 0, 1)
    left, right = x0 + (hip or 4) * (1 - f), x1 - (hip or 4) * (1 - f)
    m = (down >= 0) & (yy <= foot) & (xx >= left) & (xx <= right)
    s = SUNNY[ramp]
    base = s + sun - (xx - x0) / (x1 - x0) * .28 * s - f * .75 + (noise(h, w, 34, seed, 15) - .5) * .9
    rr, cc, tone = tiled(cel, m, down, xx - x0, base, seed + 1, ramp, np.clip(.15 + .8 * noise(h, w, 22, seed + 2, 12), 0, 1), lip)
    if hip:  # the end that looks away from the sun
        cel.shade(m & (xx > x1 - (hip + 5) * (1 - f) - 3) & (hip > 8), -1)
    under = m & ~move(m, 0, -1)
    cel.shade(under & (yy > foot - 2), -2)
    eave = (yy > foot) & (yy <= foot + 1) & (xx >= x0 + 1) & (xx <= x1 - 1)
    cel.fill(eave, 'ink', 0)
    cel.shade((yy > foot + 1) & (yy <= foot + 6) & (xx >= x0) & (xx <= x1), -1)
    ramp2 = ridge or ramp
    r0, r1 = int(x0 + (hip or 4)) - 1, int(x1 - (hip or 4)) + 1
    for x in range(r0, r1 + 1):
        k = (x - r0) % 10
        for j in range(4):
            t = SUNNY[ramp2] + (.6, -.3, -1.2, -3)[j] - (x > mid) * .9 - (k == 9) * 2 + (k == 0 and j < 2)
            cel.dot(x, line[0, x] - 3 + j + (k == 0), C(ramp2, round(t)))
    return m, rr, cc, tone


def moss(cel, x, y, n):
    """A cushion `n` wide sitting on a tile's foot at row `y`."""
    for i in range(n):
        tall = 1 + (0 < i < n - 1) + (n > 5 and 1 < i < n - 2)
        for j in range(tall):
            cel.dot(x + i, y - j, C('leaf', 3 + (j == tall - 1) + (j == tall - 1 and i < n / 2)))


def gable(cel, cx, top, half, back, seed, ramp='tile', lip=LIP):
    """A roof that comes towards us: courses run back, so they stand upright; one side in the sun, one in the shade.
    `top`: the point of its front; `half`: how far each side falls (45 degrees); `back`: how far it runs into the roof behind.
    Paint the face under it afterwards, where `yy > front + 2`; then `barge`. Returns `front`, the row of its edge at each column."""
    yy, xx = grid_of(cel)
    dx = np.abs(xx - cx)
    front = top + dx
    s = SUNNY[ramp]
    for sun in (True, False):
        m = (yy <= front) & (yy > front - back) & (dx <= half) & ((xx <= cx) if sun else (xx > cx))
        lit = s + .1 - dx / half * .5 if sun else s * .5 - dx / half * .6
        tiled(cel, m, dx, yy - front + 70, lit + (noise(cel.h, cel.w, 9, seed) - .5) * 1.1, seed + 1 + sun, ramp, .55, lip)
    cel.fill((dx <= 1) & (yy <= top) & (yy > top - back - 1), ramp, np.where(xx < cx, round(s + 1), np.where(xx == cx, round(s), round(s - 2))))
    return front


def barge(cel, cx, top, half, burnt=False):
    """The two boards along a gable's edge, crossed at the top."""
    for j in range(4):
        for i in range(half + 1):
            cel.dot(cx - i, top + i + j, C('timber', (5, 4, 3, 1)[j] - 3 * burnt))
            cel.dot(cx + i, top + i + j, C('timber', (3, 2, 2, 0)[j] - 2 * burnt))
    for i in range(3):
        cel.dot(cx - 1 + i // 2, top - i, C('timber', 5))


def straw(cel, x0, x1, top, foot, seed, brows=(), hip=15, sun=.25, ramp='thatch', cap=True):
    """A whole hat of thatch: three thicknesses, a cut foot 6 px deep, a cap held by hazel rods, its shade on the wall.
    `x0`, `x1`: the ends of its foot; `top`, `foot`: rows; `brows`: (x, half width, lift) where it lifts over a window.
    Returns (mask, ridge, foot): the last two a row for each column."""
    h, w = cel.h, cel.w
    yy, xx = grid_of(cel)
    x = np.arange(w)
    a, b = x - x0, x1 - x
    ridge = top + 2.0 * np.sin(x / 21 + seed) + 26 * np.clip(np.maximum(hip - a, hip - b) / hip, 0, 1) ** 2.2
    edge = foot + 1.2 * np.sin(x / 11 + seed) + 0 * x
    for bx, bw, up in brows:
        edge = edge - up * np.exp(-((x - bx) / bw) ** 4)
    end = np.clip((top + 35 - yy) / 35, 0, 1) ** 1.6 * (hip - 2)
    m = (yy >= ridge) & (yy <= edge) & (xx >= x0 + end) & (xx <= x1 - end)
    m &= ~((yy > edge - 4) & ((xx < x0 + 2) | (xx > x1 - 2)))
    cel.shade((yy > edge) & (yy < edge + 6) & (xx > x0) & (xx < x1), -2)
    thick = max(2, (foot - top) / 17)
    d = (yy - ridge) / np.maximum(edge - ridge, 1)
    lean = ((xx - (x0 + x1) / 2) * d * .10).astype(int)
    st = noise(h, w + 60, 1.35, seed, 13)[yy, np.clip(xx - lean + 30, 0, w + 59)] - .5
    soft = noise(h, w, 26, seed + 1, 15) - .5
    layer = (d * thick + (noise(h, w, 9, seed + 2) - .5) * .25) % 1
    v = 3.75 - d * .75 + sun - (xx - x0) / (x1 - x0) * .65 + soft * 1.5 + st * 1.5 - (layer < .13) * 1.0 + (layer > .86) * .5
    cel.fill(m, ramp, tidy(np.clip(np.round(v), 1, 5).astype(int), m, 1))
    for bx, bw, up in brows:
        near = m & (np.exp(-((xx - bx) / (bw * 1.2)) ** 4) > .3) & (yy > edge - 13) & (yy < edge - 4)
        cel.shade(near & (xx < bx) & (noise(h, w, 2, seed + 3, 6) > .35), 1)
        cel.shade(near & (xx > bx + 8) & (noise(h, w, 2, seed + 4, 6) > .3), -1)
    cel.roofed(m)
    lip = m & (yy > edge - 6)
    ends = noise(h, w, 1.3, seed + 5, 4)
    cel.fill(lip, ramp, np.where(yy > edge - 1, 0, np.where(yy > edge - 5, np.where(ends > .62, 2, 1), np.where(ends > .4, 5, 4))))
    if cap:
        k = m & (yy < ridge + 9 + 2.6 * np.abs(((xx + 3) % 14) / 7 - 1))
        cel.fill(k, ramp, np.clip(np.round(4.4 - (yy - ridge) / 9 - (xx - x0) / (x1 - x0) + (noise(h, w, 1.5, seed + 6, 6) - .5) * 1.4), 2, 5))
        cel.shade(move(k, 0, 1) & ~k & m, -2); cel.shade(move(k, 0, 2) & ~move(k, 0, 1) & ~k & m, -1)
        for x_ in range(int(x0 + hip + 2), int(x1 - hip - 1)):
            z = x_ % 14
            z = z if z < 7 else 14 - z
            cel.dot(x_, ridge[x_] + 2 + z * .7, C('timber', 2)); cel.dot(x_, ridge[x_] + 7 - z * .7, C('timber', 2))
    return m, ridge, edge


def chimney(cel, x, top, foot, seed, w=14):
    """A stack of field stones with a lip round its foot; `x`: its left side, `top`: its cap's row.
    Returns where smoke leaves it, for "chimneys"."""
    yy, xx = grid_of(cel)
    x1 = x + w - 1
    rubble(cel, x, top + 5, x1, foot, seed, 3, 5, (5, 9))
    body = (yy >= top + 5) & (yy <= foot)
    cel.shade(body & (xx >= x1 - 3) & (xx <= x1), -1); cel.shade(body & (xx >= x) & (xx <= x + 1), 1)
    cel.fill((yy >= foot - 2) & (yy <= foot) & (xx >= x - 1) & (xx <= x1 + 1), 'stone', np.where(yy == foot - 2, 3, 1))
    cel.rect(x - 2, top, x1 + 2, top + 5, C('stone', 2)); cel.rect(x - 2, top, x1 + 2, top + 2, C('stone', 4))
    cel.rect(x + 1, top, x1 - 1, top + 1, INK)
    cel.up(x - 2, x, top, 2); cel.up(x1, x1 + 2, top, 2)
    cel.rect(x - 2, top + 6, x1 + 2, top + 6, C('stone', 0))
    return [x + w // 2, top]


# ---- where it meets the ground


def rooted(cel, y, seed, door=None, ramp='grass', wild=.4, tall=5):
    """No wall ends on a ruled line: its last stones sit a little high or low, weeds lean on them (`wild`: how often,
    `tall`: how high). `y`: the last row painted, the outline is under it. The `door`'s step (its facts) stays as built."""
    g = rng(seed)
    x, end = np.flatnonzero(cel.a[y])[[0, -1]]
    while x <= end:
        n = int(g.integers(4, 9))
        run = np.arange(x, min(x + n, end + 1))
        x, dice = x + n, g.random()
        if (door and door[0] - 6 <= run[-1] and run[0] <= door[2] + 6) or not cel.a[y, run].all():
            continue
        if dice < wild:
            up = g.integers(2, tall + 1)
            for i, k in enumerate(run):
                h = max(1, round(up * np.sin(np.pi * (i + .6) / len(run)) + g.integers(-1, 2)))
                for j in range(h + 1):
                    cel.dot(k, y + 1 - j, C(ramp, 1 if j == 0 else 2 if j < h else 3 + (i < len(run) * .6)))
        elif dice < wild + .3:
            cel.c[y + 1, run], cel.c[y, run], cel.glow[y, run] = -1, INK, -1


# ---- after the dragon


def soot(cel, mask, seed, deep=2):
    """Fire licked it: tones go down in tongues, `deep` at the foot of the mask, less at its ragged top."""
    n = noise(cel.h, cel.w, 5, seed, 8)
    cel.shade(mask & (n > .30), -1)
    if deep > 1:
        cel.shade(mask & (n > .55), -(deep - 1))


if __name__ == '__main__':
    import tempfile  # each way of building, side by side: what the others can call
    out = []
    for k, (ramp, lip) in enumerate((('tile', LIP), ('stone', SLATE), ('water', LIP), ('woad', LIP), ('madder', LIP), ('wine', LIP), (None, None))):
        c, p = plot(6, 5)
        wall(c, p.x0, p.y - 36, p.x1, p.y, 10 + k) if k % 3 else rubble(c, p.x0, p.y - 36, p.x1, p.y, 10 + k)
        for x in (p.x0, p.x1 - 2):
            beam(c, x, p.y - 36, x, p.y)
        window(c, p.x1 - 30, p.y - 26, lit=k != 2); shutter(c, p.x1 - 35, p.y - 26, 12)
        if ramp:
            slope(c, p.x0 - 5, p.x1 + 5, p.top - 14, p.y - 35, 20 + k, ramp, hip=0 if k % 2 else 18, lip=lip)
        else:
            straw(c, p.x0 - 7, p.x1 + 7, p.top - 14, p.y - 33, 30, brows=[(p.x1 - 22, 11, 6)])
        smoke = chimney(c, p.x1 - 30, p.top - 30, p.top + 12, 40 + k)
        lamp = lantern(c, p.door(2) + 13, p.y - 30)
        d = door(c, p.door(2), p.y, ('woad', 'madder', 'timber')[k % 3])
        c.outline()
        out.append((c, p.facts(d, [smoke], lamp)))
    im = Image.new('RGBA', (3 * 124, 2 * 126), (132, 185, 75, 255))
    for k, (c, f) in enumerate(out):
        im.alpha_composite(c.image(), (k % 3 * 124, k // 3 * 126))
        assert f['door'][3] < f['foot'][1] and not c.a[-1].any() and not c.a[0].any()
    big(im.convert('RGB'), 3).save(os.path.join(tempfile.gettempdir(), 'masonry.png'))
