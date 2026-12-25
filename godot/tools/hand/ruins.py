"""What the dragon left of the homes, and the frames going up again on the same stones. Built with masonry.py.
A ruin is a ring one cell wide (what still stands is in it) round a floor of ash, flat, open where the door was."""
from masonry import *
from homes import BROOD, CHAIR, boots, close, kite, standing

EMBER = (C('flame', 1), C('flame', 2))
HOT = (C('flame', 2), C('flame', 3))


def lay(c, m, paint):
    """What `paint(cel)` draws, kept only where `m` is."""
    one = Cel(c.w, c.h)
    paint(one)
    m = m & one.a
    c.c = np.where(m, one.c, c.c)
    c.glow = np.where(m, one.glow, c.glow)


def stones(c, m, seed, base=3, course=5, wide=(5, 10)):
    ys, xs = np.nonzero(m)
    if len(ys):
        lay(c, m, lambda o: rubble(o, xs.min(), ys.min(), xs.max(), ys.max(), seed, base, course, wide))


def ember(c, x, y, hot=False):
    c.map(x, y, ['a'], {'a': HOT if hot else EMBER})


def steps_of(w, seed, points, jitter=2):
    """A broken wall's height at each column: `points` [(x, height)…] joined, then cut into stones."""
    x = np.arange(w)
    h = np.interp(x, [a for a, _ in points], [b for _, b in points])
    g = rng(seed)
    out, i = np.zeros(w), 0
    while i < w:
        n = int(g.integers(3, 7))
        out[i:i + n] = np.round(h[min(i + n // 2, w - 1)] + g.integers(-jitter, jitter + 1))
        i += n
    return np.where(h > 0, np.maximum(out, 0), 0).astype(int)


def floor(c, p, mid, seed, bare=()):
    """Ash: one quiet grey, a few drifts, soot along the walls. `bare`: (x, y, rx, ry), where the wind has swept the boards."""
    yy, xx = grid_of(c)
    m = (xx >= p.x0 + 3) & (xx <= p.x1 - 3) & (yy >= p.top + 10) & (yy <= p.y - 3)
    n = .7 * noise(c.h, c.w, 38, seed, 15) + .3 * noise(c.h, c.w, 11, seed + 1, 5)
    rag = (noise(c.h, c.w, 7, seed + 4, 3) - .5) * .8
    t = np.where(n > .60, 4, 3)
    edge = np.minimum(np.minimum(xx - p.x0 - 6, p.x1 - 6 - xx), np.minimum(yy - p.top - 14, p.y - 11 - yy)) + (noise(c.h, c.w, 9, seed + 3, 6) - .5) * 9
    edge = np.where((np.abs(xx - mid + .5) < 13 - (p.y - yy) * .2) & (yy > p.top + 40), 9, edge)
    t = np.where(edge < 4, np.minimum(t, 3) - 1, t)
    c.fill(m, 'ash', tidy(t, m, 2))
    c.shade(move(m & (t == 4), 0, 1) & (t == 3) & m, -1)  # a drift has a thickness
    swept = np.zeros_like(m)
    for x, y, rx, ry in bare:
        swept |= m & (np.hypot((xx - x) / rx, (yy - y) / ry) + rag < 1)
    swept = tidy(swept.astype(int), m, 2).astype(bool)
    row = (yy - p.top) % 6
    cut = rng(seed + 2).integers(0, 34, 60)[(yy - p.top) // 6]
    c.fill(swept, 'char', np.where((row == 5) | ((xx + cut) % 34 == 0), 1, 2))
    c.shade(swept & (row == 0) & (noise(c.h, c.w, 12, seed + 5, 6) > .5), 1)
    c.shade(move(swept, 0, -1) & ~swept & m, 1); c.shade(swept & ~move(swept, 0, 1), -1)
    c.shade(m & (edge < -.5), -1)
    return m


def embers(c, seed, *spots):
    """What still glows under the ash: (x, y, how far they scatter, how many)."""
    g = rng(seed)
    for x0, y0, r, n in spots:
        for k in range(n):
            x, y = int(x0 + g.normal() * r), int(y0 + g.normal() * r * .45)
            c.rect(x - 1, y - (k % 3 == 0), x + 2, y + 1, C('char', 1)); c.rect(x, y + 2, x + 2, y + 2, C('ash', 2))
            ember(c, x, y); ember(c, x + 1, y, k % 2 == 0)
            if k % 3 == 0:
                ember(c, x + 1, y + 1)


def spill(c, p, left, y0, y1, seed):
    """Where a side fell, its stones went out over the grass, and a little ash after them."""
    yy, xx = grid_of(c)
    x, y = (p.x0 + 2 if left else p.x1 - 2), (y0 + y1) / 2 + 2
    m = np.hypot((xx - x) / 9, (yy - y) / ((y1 - y0) / 2)) + (noise(c.h, c.w, 6, seed, 4) - .5) * .8 < .85
    c.fill(m, 'ash', np.where(xx * (1 if left else -1) > (x - 4 if left else -x - 4), 3, 2))
    g = rng(seed + 1)
    for dx, k, w, t in ((-1, .05, 6, 3), (3, .3, 7, 4), (-5, .38, 5, 3), (0, .62, 8, 3), (5, .8, 5, 4), (-4, .98, 6, 3), (2, 1.1, 5, 3)):
        boulder(c, int(x - w // 2 - dx * (1 if left else -1)), int(y0 + 4 + (y1 - y0 - 6) * k + g.integers(-1, 2)), w, w - 2 - (w > 6), t)


def boulder(c, x, y, w, h, t):
    """One stone; `y` its foot."""
    for j in range(h):
        for i in range(w):
            if (j == 0 or j == h - 1) and i in (0, w - 1) or (j == 0 and i == 1 and w > 5):
                continue
            c.dot(x + i, y - h + 1 + j, C('stone', t + (j < 2 and i < w * .55) - (j >= h - 2) - (i >= w - 2)))
    c.rect(x + 1, y + 1, x + w - 1, y + 1, C('char', 1))


def back_wall(c, p, points, seed, warm=4, ramp='plaster', holes=()):
    """The far wall, seen from the room it kept: lime inside, broken along its top, soot running up it. `points`: its
    height along it; `holes`: windows [(x, y, w, h)…] one sees through. Its foot is the back of the ring."""
    yy, xx = grid_of(c)
    foot = p.top + 15
    h = steps_of(c.w, seed, points)
    m = (yy <= foot) & (yy > foot - h[None, :]) & (xx >= p.x0) & (xx <= p.x1)
    for x, y, w, hh in holes:
        m &= ~((xx >= x) & (xx < x + w) & (yy >= y) & (yy < y + hh))
    stones(c, m, seed + 1, 3, 5)
    # the lime holds, but not to the edge
    far = m.copy()
    for _ in range(2):
        far = far & move(far, 1, 0) & move(far, -1, 0) & move(far, 0, 1)
    lime = far & (noise(c.h, c.w, 6, seed + 2, 5) + (yy - foot + 10) * .012 > .36)
    lay(c, lime, lambda o: wall(o, p.x0, p.top - 40, p.x1, foot, seed + 3, 0, ramp, warm))
    c.shade(move(lime, 0, 1) & m & ~lime, -1); c.shade(move(lime, 1, 0) & m & ~lime, -1)
    deep = noise(c.h, c.w, 5, seed + 4, 12) - (yy - foot + h[None, :]) / 34  # soot hangs from the broken edge
    c.shade(m & (deep > .18), -1); c.shade(m & (deep > .42), -1); c.shade(m & (yy > foot - 3), -1)
    rim = m & ~move(m, 0, 1)
    c.shade(rim & (xx < c.w * .6), 1)
    return m, foot


def side_walls(c, p, seed, gaps=()):
    """The two sides, seen from above: the tops of their stones, open where they fell (`gaps`: (left?, y0, y1))."""
    yy, xx = grid_of(c)
    g = noise(c.h, c.w, 7, seed, 6)
    for left in (True, False):
        a, b = (p.x0, p.x0 + 7) if left else (p.x1 - 7, p.x1)
        m = (xx >= a + (0 if left else (g > .62))) & (xx <= b - ((g > .62) if left else 0)) & (yy >= p.top + 9) & (yy <= p.y - 5)
        for side, y0, y1 in gaps:
            if side == left:
                m &= ~((yy >= y0 + 2 * (g > .5)) & (yy <= y1 - 2 * (g > .5)))
        stones(c, m, seed + 1 + left, 4 if left else 3, 6, (4, 7))
        inside = move(m, 1 if left else -1, 0) & ~m  # its shade, or its light, on the ash
        c.shade(inside, -2 if left else -1)
        ends = move(m, 0, 1) & ~m & (xx >= a) & (xx <= b)
        for k in range(4):  # where it stops one sees how thick it was
            c.fill(move(ends, 0, k) & ~m, 'stone', 1 if k < 3 else 0)


def front_wall(c, p, gap, points, seed):
    """The near wall, knee high: its face, the light on its top, open at the door (`gap`: its first and last column)."""
    yy, xx = grid_of(c)
    h = steps_of(c.w, seed, points, 1)[None, :]
    on = (xx >= p.x0) & (xx <= p.x1) & ((xx < gap[0]) | (xx > gap[1]))
    face = on & (yy <= p.y) & (yy > p.y - h)
    top = on & (yy <= p.y - h) & (yy > p.y - h - 4) & (h > 2)
    stones(c, top, seed + 1, 4, 5, (7, 12)); stones(c, face, seed + 2, 3, 5); c.shade(face, -1); c.shade(face & move(top, 0, 2) & ~move(top, 0, 1), 1)
    c.shade(face & (noise(c.h, c.w, 14, seed + 3, 6) > .68), -1)
    c.rect(gap[0] - 1, p.y - 1, gap[1] + 1, p.y, C('stone', 2)); c.rect(gap[0], p.y - 2, gap[1], p.y - 1, C('stone', 4)); c.rect(gap[0] + 5, p.y - 2, gap[1] - 5, p.y - 2, C('stone', 5))


def stump(c, x, y, h, seed, wide=5, lean=0, hot=2):
    """A post burnt to a point: ash white on its sunny edge, cracked, still red in its cracks."""
    g = rng(seed)
    cracks = np.cumsum(g.integers(4, 9, 14))
    tip = 5 + int(g.integers(0, 4))
    for j in range(h):
        thin = max(0, j - (h - tip)) * (wide - 1) // tip
        a = x + round(lean * j / h)
        for i in range(wide - thin):
            t = 0 if i == wide - thin - 1 else (3, 2, 1, 1, 0)[i]
            if j in cracks and i > (j % 3):
                t = 0
            elif j + 1 in cracks and 0 < i < 3:
                t += 1
            c.dot(a + i, y - j, C('char', t))
        if (j // 3) % 4 == seed % 4:
            c.dot(a, y - j, C('char', 4))
    for j in g.choice(cracks[cracks < h - 5], min(hot, (cracks < h - 5).sum()), False) if hot else ():
        a = x + round(lean * j / h)
        ember(c, a + 2, y - j, True); ember(c, a + 3, y - j)
        ember(c, a + 2, y - j + 1)


def fallen(c, x0, y0, x1, y1, seed, wide=5, hot=3):
    """A beam where it fell."""
    g = rng(seed)
    n = max(abs(x1 - x0), abs(y1 - y0))
    flat = abs(x1 - x0) >= abs(y1 - y0)
    for k in range(n + 1):
        x, y = round(x0 + (x1 - x0) * k / n), round(y0 + (y1 - y0) * k / n)
        for i in range(wide):
            if (k < 3 and i > k + 1) or (n - k < 3 and i < 2 - (n - k)):
                continue
            t = (3, 2, 1, 1, 0)[min(i, 4)]
            t = 0 if k % 5 == 0 and i else t + (k % 5 == 1 and i in (1, 2))
            c.dot(x + (0 if flat else i), y + (i if flat else 0), C('char', 4 if i == 0 and g.random() < .15 else t))
    for _ in range(hot):
        k = int(g.integers(4, n - 4)) // 5 * 5
        x, y = round(x0 + (x1 - x0) * k / n), round(y0 + (y1 - y0) * k / n)
        for i in (1, 2, 3):
            ember(c, x + (0 if flat else i), y + (i if flat else 0), i == 2)


def heap(c, x, y, wide, high, seed, base=3):
    """Stones that rolled together: the big ones below."""
    g = rng(seed)
    for r in range(high - 1, -1, -1):
        n = max(1, (wide - r * 6) // 6)
        for i in range(n):
            w = int(g.integers(5, 9)) - r
            boulder(c, int(x + r * 3 + i * 6 + g.integers(0, 2)), int(y - r * 3 - g.integers(0, 2)), w, max(3, w - 3), base + int(g.choice([0, 0, 1, -1])))


KETTLE = '''
.....h.....
.....h.....
....hhh....
...h...h...
...h.a.h...
..hakkkbh..
k.akkkkkb..
kkaskkkkkb.
.kaskkkkkb.
..kkkkkkbb.
...bbbbbb..'''.split()


def hearth(c, x, foot, top, seed, wide=30, stack=13, kettle=True, broken=True):
    """The chimney, alone: a fireplace with its mantel, its stack up to the sky. Gives back where it smokes."""
    yy, xx = grid_of(c)
    mid = x + wide // 2
    y1 = foot + 4
    shoulder = foot - 27
    half = np.where(yy >= shoulder, wide / 2, np.clip(wide / 2 - (shoulder - yy) * .9, stack / 2, wide / 2))
    m = (xx >= mid - half) & (xx < mid + half) & (yy >= top) & (yy <= y1)
    if broken:
        m &= ~((yy < top + 7 - steps_of(c.w, seed, [(mid - 9, 7), (mid, 5), (mid + 9, 0)], 1)[None, :]))
    stones(c, m, seed + 1, 3, 5, (5, 10))
    c.shade(m & (xx >= mid + half - 4), -1); c.shade(m & (xx < mid - half + 2), 1)
    if not broken:
        c.rect(mid - stack // 2 - 3, top, mid + stack // 2 + 3, top + 5, C('stone', 2)); c.rect(mid - stack // 2 - 3, top, mid + stack // 2 + 3, top + 2, C('stone', 4))
        c.rect(mid - stack // 2, top, mid + stack // 2, top + 1, INK); c.rect(mid - stack // 2 - 3, top + 6, mid + stack // 2 + 3, top + 6, C('stone', 0))
    # soot out of its mouth, up the breast
    lick = np.abs(xx - mid + 2 * np.sin(yy / 5)) < 9 - (foot - 16 - yy) * .28 + (noise(c.h, c.w, 4, seed + 2, 7) - .5) * 5
    c.shade(m & lick & (yy < foot - 14), -1); c.shade(m & lick & (yy < foot - 14) & (yy > foot - 26), -1)
    r = 9
    mouth = (np.abs(xx - mid + .5) <= r) & (yy <= y1 - 1) & (yy >= foot - 13 - np.sqrt(np.clip(r * r - (xx - mid + .5) ** 2, 0, None)) * .35)
    c.fill(grow(mouth) & m & ~mouth, 'stone', np.where(xx < mid, 4, 2))
    c.fill(mouth, 'char', np.where((yy > foot - 5) | (np.abs(xx - mid) > r - 2), 1, 0))
    c.rect(x - 2, foot - 20, x + wide + 1, foot - 17, C('char', 1)); c.rect(x - 2, foot - 20, x + wide - 4, foot - 20, C('char', 3)); c.rect(x - 2, foot - 19, x + wide + 1, foot - 19, C('char', 2)); c.rect(x - 1, foot - 16, x + wide, foot - 16, C('stone', 0))
    if kettle:
        c.map(mid - 5, foot - 13, KETTLE, {'h': C('stone', 3), 'k': C('hair', 1), 'a': C('hair', 2), 's': C('hair', 4), 'b': C('hair', 0)})
    for i, (dx, dy) in enumerate(((-6, 0), (-5, 0), (-4, 1), (-2, 0), (-1, 1), (0, 1), (2, 0), (3, 1), (5, 0), (6, 1))):
        ember(c, mid + dx, foot + 1 + dy, i % 3 == 1)
    c.rect(x + 2, y1, x + wide - 3, y1 + 2, C('stone', 4)); c.rect(x + 2, y1 + 2, x + wide - 3, y1 + 2, C('stone', 2)); c.shade((yy >= y1) & (yy <= y1 + 2) & (np.abs(xx - mid) < 6), -1)
    return [mid, top]


def bed(c, x, y, wide=14, deep=20, quilt='red'):
    """A bed with its head to the wall, `y` its foot's row: its pillow, and a quilt of squares the fire has been at."""
    x1, head = x + wide - 1, y - deep
    c.rect(x + 1, head + 4, x1 - 1, y - 4, C('plaster', 3)); c.rect(x + 2, head + 4, x1 - 2, head + 6, C('plaster', 5)); c.rect(x + 2, head + 7, x1 - 2, head + 7, C('plaster', 2))
    for j in range(head + 9, y - 3):
        for i in range(x + 1, x1):
            hole = np.hypot((i - x1 + 1) / (wide * .5), (j - y + 5) / 6) + .12 * np.sin(i * 1.7 + j)
            t = 3 - ((i - x) // 4 + (j - head) // 4) % 2 - (i > x1 - 3)
            c.dot(i, j, C('char', 1) if hole < .8 else C('char', 3) if hole < 1 else C(quilt, t + (j == head + 9)))
    for top, foot, t in ((head - 4, head + 3, 2), (y - 5, y, 2)):  # head, then foot
        c.rect(x, top, x1, foot, C('timber', t)); c.rect(x, top, x1, top, C('timber', t + 2)); c.rect(x, top, x, foot, C('timber', t + 1)); c.rect(x1, top, x1, foot, C('timber', t - 2))
        c.rect(x + 2, top + 2, x1 - 2, foot - 2, C('timber', t + 1)); c.rect(x + 2, top + 2, x1 - 2, top + 2, C('timber', t - 1))
        c.dot(x, top - 1, C('timber', 5)); c.dot(x1, top - 1, C('timber', 3))
    c.rect(x + 2, y, x1 - 2, y, C('char', 1))


STOOL = '''
aaa........
aba........
aba........
aba........
aaaaaaaa...
abbbbbbbc..
.bbbbbbbcc.
.b.b....bc.
.b.b....b..
.b......b..
.b......b..'''.split()
CHARRED = {'a': C('timber', 3), 'b': C('timber', 1), 'c': C('char', 1)}


def picture(c, x, y, big=False):
    """Still straight on its nail."""
    c.dot(x + 4, y - 3, INK); c.dot(x + 3, y - 2, INK); c.dot(x + 5, y - 2, INK); c.dot(x + 2, y - 1, INK); c.dot(x + 6, y - 1, INK)
    c.map(x, y, ['ffffffffe', 'fssssssse', 'fssssusse', 'fshsssuse', 'fhhhshhse', 'fgghhhgge', 'fgggggwge', 'eeeeeeeee'],
          {'f': C('flame', 2), 'e': C('flame', 0), 's': C('blue', 4), 'u': C('plaster', 5), 'h': C('tile', 3), 'g': C('grass', 3), 'w': C('plaster', 4)})


def cups(c, x, y, wide=20):
    """A shelf, and what did not fall from it."""
    c.rect(x, y, x + wide - 1, y + 1, C('char', 2)); c.rect(x, y, x + wide - 6, y, C('char', 3)); c.rect(x, y + 2, x + wide - 1, y + 2, C('char', 0))
    c.map(x + 1, y - 5, ['.aab.', 'aaabb', 'abbbb', '.aab.', '.aab.'], {'a': C('blue', 3), 'b': C('blue', 1)})
    c.map(x + 8, y - 3, ['aab.', 'aabb', 'aab.'], {'a': C('plaster', 5), 'b': C('plaster', 2)})
    if wide > 17:
        c.map(x + 14, y - 3, ['aab.', 'aabb', 'aab.'], {'a': C('petal', 3), 'b': C('petal', 1)})


def hollow(c, x, y, w=15, h=13, seed=0, curtain=None):
    """A window's frame round the hole (which is left clear), charred, its cross broken."""
    for a, b, e, f, t in ((x - 1, y - 2, x + w, y - 1, 2), (x - 2, y - 2, x - 1, y + h, 2), (x + w, y - 1, x + w + 1, y + h, 0), (x - 3, y + h, x + w + 2, y + h + 1, 3), (x - 3, y + h + 2, x + w + 2, y + h + 2, 0)):
        c.rect(a, b, e, f, C('char', t))
    c.rect(x + w // 2, y, x + w // 2 + 1, y + h // 2, C('char', 1)); c.rect(x, y + h // 2, x + w // 2 - 2, y + h // 2 + 1, C('char', 1)); c.rect(x, y + h // 2, x + w // 2 - 2, y + h // 2, C('char', 2))
    if curtain:
        for j in range(h + 3):
            n = 5 - (j > 5) - (j > 11)
            for i in range(n + int(1.4 * np.sin(j / 3))):
                c.dot(x + i, y + j, C(curtain, 3 - (i % 3 == 2) - (j > h) + (i == 0)))
            if j > h - 1:
                c.dot(x + n, y + j, C('char', 1))


def shelf(c, x, y, wide, seed, jars=True):
    """Boards on the wall, and the jars that held."""
    g = rng(seed)
    c.rect(x, y, x + wide - 1, y + 1, C('char', 2)); c.rect(x, y, x + wide - 1, y, C('char', 3)); c.rect(x, y + 2, x + wide - 1, y + 2, C('char', 0))
    k = x + 1
    while jars and k < x + wide - 5:
        ramp, h = ('blue', 'leaf', 'petal', 'flame', 'water')[int(g.integers(5))], int(g.integers(4, 8))
        if g.random() < .72:
            c.rect(k, y - h + 1, k + 3, y - 1, C(ramp, 2)); c.rect(k, y - h + 1, k, y - 1, C(ramp, 3)); c.rect(k + 3, y - h + 1, k + 3, y - 1, C(ramp, 1)); c.rect(k, y - h, k + 3, y - h, C('timber', 3))
        k += int(g.integers(5, 8))


ANVIL = '''
......aaaaaaaaaaa.
aaaaaaaaaaaaaaaaab
.bbbbaabbbbbbbbbbb
...bbbbbbbbbbbbcc.
.....bbbbbbbbcc...
.......bbbbcc.....
.......abbbcc.....
......aabbbbcc....
....aabbbbbbbccc..
...wwwwwwwwwwwwww.
...wvwwvvvvvvvvuu.
...wvvvvvvvvvvvuu.
...wwvvvvvvvvvuuu.
...wvvvvvvvvvvvuu.
...wvvvvvvvvvvvuu.
...uuuuuuuuuuuuuu.'''.split()
SCALES = '''
......a......
.aaaaaaaaaaa.
.b....a....b.
b.b...a...b.b
aaa...a...aaa
.a....a....a.
.....aaa.....
....aaaaa....'''.split()


def ruin(w, h, col, seed, gaps=(), bare=()):
    """Floor and sides of a home of w x h cells; what stood in it is laid by each."""
    c, p = plot(w, h)
    floor(c, p, p.door(col), seed, bare)
    side_walls(c, p, seed + 10, gaps)
    for k, (left, y0, y1) in enumerate(gaps):
        spill(c, p, left, y0, y1, seed + 12 + k)
    return c, p, p.door(col)


def done(c, p, mid, seed, front):
    gap = (mid - 9, mid + 8)
    front_wall(c, p, gap, front, seed + 20)
    return [gap[0], p.y - 12, gap[1], p.y]


def corners(c, p, seed, back=(41, 32), near=(26, 15)):
    """The four posts of the frame, each burnt to its own height (0: gone)."""
    for x, h, k in ((p.x0, back[0], 0), (p.x1 - 4, back[1], 1)):
        if h:
            stump(c, x, p.top + 16, h, seed + k, lean=2 * k)
    for x, h, k in ((p.x0, near[0], 2), (p.x1 - 4, near[1], 3)):
        if h:
            stump(c, x, p.y - 6, h, seed + k)


def burnt_6x5():
    """The old ones': the chimney, the kettle on its hook, two chairs that nobody has moved apart."""
    c, p, mid = ruin(6, 5, 2, 401, [(False, 76, 98)], [(74, 70, 24, 9), (36, 101, 15, 6)])
    m, foot = back_wall(c, p, [(12, 30), (24, 26), (34, 13), (52, 9), (60, 12), (92, 14), (107, 24)], 402)
    picture(c, 21, foot - 17)
    smoke = hearth(c, 58, foot, 8, 403)
    embers(c, 411, (74, foot + 10, 7, 4), (92, 84, 4, 4), (32, 92, 5, 3), (66, 96, 4, 2))
    standing(c, fallen, 99, p.top + 4, 91, p.top + 36, 406)
    standing(c, Cel.map, 43, foot + 1, CHAIR, dict(CHARRED, c=C('blue', 1))); standing(c, Cel.map, 30, foot + 3, CHAIR, dict(CHARRED, c=C('red', 1)))
    d = done(c, p, mid, 401, [(12, 13), (22, 10), (34, 5), (42, 7), (62, 9), (72, 4), (90, 6), (107, 12)])
    corners(c, p, 404)
    close(c, p)
    return c, p.facts(d, back=foot + 1, front=p.y - 17, smoke=[smoke, [70, 88]], fire=[[15, 20], [106, 28], [94, 70], [60, 84], [15, 88], [84, 96]])


def burnt_6x5_b():
    """The young ones': half a gable with its window and its curtain, and the kite, down on a post without a scratch."""
    c, p, mid = ruin(6, 5, 2, 421, [(True, 72, 94)], [(48, 66, 22, 7), (84, 100, 15, 6)])
    foot = p.top + 15
    back_wall(c, p, [(12, 20), (20, 32), (32, 46), (40, 50), (50, 42), (58, 26), (66, 10), (84, 8), (96, 14), (107, 12)], 422, holes=[(29, foot - 28, 15, 13)])
    hollow(c, 29, foot - 28, curtain='red')
    beam(c, 12, foot - 9, 60, foot - 9, burnt=True)
    embers(c, 431, (48, foot + 9, 6, 4), (30, 92, 5, 4), (84, 98, 5, 3))
    standing(c, bed, 66, foot + 14, 24, 23, 'blue')
    heap(c, 90, 66, 12, 2, 428)
    d = done(c, p, mid, 421, [(12, 6), (22, 9), (34, 11), (42, 8), (62, 5), (72, 8), (90, 11), (107, 8)])
    corners(c, p, 424, (0, 40), (13, 24))
    standing(c, fallen, 22, p.y - 32, 42, p.y - 20, 426)
    standing(c, kite, 96, 4)
    close(c, p)
    return c, p.facts(d, sway=[[29, foot - 28, 7, 17]], back=foot + 1, front=p.y - 13, smoke=[[52, 70], [84, 92]], fire=[[40, foot - 48], [58, foot - 26], [104, 20], [30, 98], [76, 90], [94, 100]])


def burnt_9x5():
    """The big family's: five beds in a row, five pairs of boots by the door. Everybody got out: the boots are only waiting."""
    c, p, mid = ruin(9, 5, 4, 441, [(True, 80, 100)], [(128, 72, 26, 9), (58, 98, 24, 6)])
    m, foot = back_wall(c, p, [(12, 26), (22, 22), (40, 12), (60, 17), (78, 10), (100, 20), (112, 26), (140, 18), (155, 30)], 442)
    x = 21
    for i, cloth in enumerate(BROOD):
        standing(c, bed, x, foot + 13 - i, 15 - i, 21 - i, cloth); x += 18 - i
    smoke = hearth(c, 112, foot, 5, 443, 32, 15)
    embers(c, 451, (126, foot + 10, 7, 4), (112, 92, 7, 4), (60, 98, 7, 4), (34, 88, 4, 2))
    heap(c, 140, 100, 12, 3, 448)
    standing(c, fallen, 98, 97, 130, 86, 446)
    d = done(c, p, mid, 441, [(12, 9), (30, 12), (52, 6), (74, 8), (94, 7), (118, 7), (128, 3), (142, 8), (155, 13)])
    corners(c, p, 444, (36, 45), (17, 28))
    standing(c, boots, 95, p.y - 10)
    close(c, p)
    return c, p.facts(d, back=foot + 1, front=p.y - 17, smoke=[smoke, [60, 92]], fire=[[15, 24], [152, 16], [44, foot], [112, 92], [30, 98], [15, 104], [146, 100]])


STOVE = '''
....pppp....
....pqqr....
.aaaaaaaaaa.
abbbbbbbbbbc
.bbbbbbbbbc.
.bkkkkkkkbc.
.bkeekekkbc.
.bkkeeekkbc.
.bkkkkkkkbc.
.bbbbbbbbbc.
.bbbbbbbbbc.
.cccccccccc.
.b........c.'''.split()


def sod(c, cx, cy, rx, ry, seed, poppies):
    """The roof came down whole here: grass does not burn. It goes on growing."""
    yy, xx = grid_of(c)
    e = np.hypot((xx - cx) / rx, (yy - cy) / ry) + (noise(c.h, c.w, 5, seed, 4) - .5) * .7
    m = e < 1
    c.fill(move(m, 0, 2) | move(m, 0, 1) | m, 'earth', 1); c.fill(move(m, 0, 2) & ~move(m, 0, 1) & ~m, 'earth', 0)
    n = noise(c.h, c.w, 1.8, seed + 1, 4) - (xx - cx) / rx * .3 - (yy - cy) / ry * .25
    c.fill(m, 'grass', np.where(n > .62, 4, np.where(n > .30, 3, 2)))
    for x, y in poppies:
        c.dot(x, y + 1, C('grass', 1)); c.dot(x, y + 2, C('grass', 1))
        c.map(x - 1, y - 1, ['.a.', 'aba', '.c.'], {'a': C('red', 3), 'b': C('red', 2), 'c': C('red', 1)})


SAVED = {'a': C('timber', 4), 'b': C('timber', 2), 'c': C('red', 2)}


def burnt_6x4():
    """The meadow roof fell in, poppies and all, and still flowers in the ash; its chair came down on its four feet."""
    c, p, mid = ruin(6, 4, 2, 461, [(False, 66, 86)], [(58, 64, 20, 5)])
    foot = p.top + 15
    m, _ = back_wall(c, p, [(12, 24), (22, 28), (40, 24), (50, 14), (62, 10), (80, 22), (90, 30), (107, 20)], 462, holes=[(24, foot - 18, 9, 9)])
    lime = c.c // 8 == RAMP['plaster']
    stones(c, m, 463, 3, 6, (6, 12))  # this one never had any lime
    c.shade(m & (noise(c.h, c.w, 6, 464, 12) > .56), -1)
    c.map(23, foot - 19, ['...TTTTT...', '.TT.....RR.', '.T.......R.', 'T.........R', 'T.........R', 'Ttt.......R', 'T.........R', 'T.........R', '.T.......R.', '.RR.....RR.', '...RRRRR...'], {'T': C('char', 2), 'R': C('char', 0), 't': C('char', 1)})
    sod(c, 76, 80, 15, 7, 465, [(70, 77), (78, 80), (84, 78), (74, 83)]); sod(c, 34, 74, 10, 5, 466, [(31, 72), (37, 75)])
    embers(c, 471, (84, foot + 10, 6, 3), (52, 86, 5, 3))
    standing(c, Cel.map, 51, foot - 1, CHAIR, SAVED)
    # the stove, and its pipe going nowhere
    for y in range(12, foot - 8):
        k = 78 + (3 if y < 26 else 0) - (1 if y < 17 else 0)
        for i, t in enumerate((3, 2, 1, 0)):
            c.dot(k + i, y, C('stone', t if y not in (26, 27) else t + 1))
    c.rect(78, 10, 85, 12, C('stone', 1)); c.rect(78, 10, 84, 10, C('stone', 3))
    standing(c, Cel.map, 74, foot - 8, STOVE, {'p': C('stone', 3), 'q': C('stone', 2), 'r': C('stone', 0), 'a': C('stone', 3), 'b': C('stone', 1), 'c': C('stone', 0), 'k': C('char', 0), 'e': EMBER})
    d = done(c, p, mid, 461, [(12, 12), (24, 13), (34, 9), (42, 11), (62, 8), (74, 5), (84, 4), (96, 9), (107, 7)])
    corners(c, p, 468, (0, 24), (0, 12))
    close(c, p)
    return c, p.facts(d, back=foot + 1, front=p.y - 16, smoke=[[81, 10], [40, 84]], fire=[[60, foot], [104, 36], [92, 78], [46, 82], [20, 84]])


def counter(c, x0, x1, y):
    c.rect(x0, y - 14, x1, y, C('char', 1)); c.rect(x0, y - 18, x1, y - 13, C('char', 3)); c.rect(x0, y - 18, x1 - 14, y - 17, C('char', 4)); c.rect(x0, y - 12, x1, y - 12, C('char', 0))
    for x in range(x0 + 6, x1, 8):
        c.rect(x, y - 11, x, y, C('char', 0)); c.rect(x + 1, y - 11, x + 1, y, C('char', 2))


def burnt_9x6():
    """A shop: the counter stands, its scales still level; the bottles that did not burst have the sun in them."""
    c, p, mid = ruin(9, 6, 4, 481, [(False, 84, 106)], [(98, 74, 26, 9), (50, 112, 24, 6)])
    foot = p.top + 15
    m, _ = back_wall(c, p, [(12, 34), (26, 40), (48, 36), (60, 20), (72, 14), (96, 10), (112, 14), (140, 30), (155, 34)], 482, holes=[(133, foot - 22, 15, 13)])
    hollow(c, 133, foot - 22)
    shelf(c, 20, foot - 9, 36, 483); shelf(c, 22, foot - 22, 28, 484)
    smoke = hearth(c, 80, foot, 10, 485, 30, 14, kettle=False)
    embers(c, 491, (94, foot + 11, 8, 5), (126, 94, 6, 5), (50, 110, 7, 4), (76, 94, 5, 2))
    standing(c, counter, 22, 66, foot + 23)
    standing(c, Cel.map, 28, foot - 1, SCALES, {'a': C('flame', 2), 'b': C('flame', 1)})
    standing(c, Cel.map, 50, foot + 3, ['.aab.', 'aaabb', 'abbbb', 'ccccc'], {'a': C('stone', 5), 'b': C('stone', 3), 'c': C('stone', 1)})
    for x, y1, ramp in ((108, 88, 'blue'), (112, 90, 'leaf'), (118, 86, 'petal'), (74, 92, 'water'), (98, 106, 'flame'), (60, 104, 'blue')):  # glass that ran, then set
        c.map(x, y1, ['.aa..', 'abba.', '.bbbb'], {'a': C(ramp, 3), 'b': C(ramp, 2)})
    standing(c, fallen, 148, p.top + 8, 118, p.top + 44, 486, 6)
    heap(c, 64, foot + 5, 12, 2, 488)
    d = done(c, p, mid, 481, [(12, 14), (28, 11), (44, 6), (74, 9), (94, 8), (110, 4), (130, 6), (155, 12)])
    corners(c, p, 489, (44, 38), (28, 18))
    close(c, p)
    return c, p.facts(d, back=foot + 1, front=p.y - 17, smoke=[smoke, [120, 92]], fire=[[15, 14], [152, 20], [50, 40], [70, 96], [124, 84], [40, 112], [146, 108]])


def trough(c, x, y):
    """Full to the lip: `y` its foot."""
    c.map(x, y - 19, [
        '..aaaaaaaaaaaaaaaaaaaaa..', '.aaaaaaaaaaaaaaaaaaaaaab.', 'aakkkkkkkkkkkkkkkkkkkkkbb', 'aakdddddddddddddddddddwbb', 'aadddwwwwwwdddddddddwwwbb', 'aaddwwwssssssswwwwdwwwwbb',
        'aadwwwwwwwwwwwwwwwwwwwwbb', 'aawwwwwwssssswwwwwwwwwwbb', 'aabwwwwwwwwwwwwwwwwwwwbbb', 'baaaaaaaaaaaaaaaaaaaaabbb', '.bbbbbbbbbbbbbbbbbbbbbbc.', '.cbbbbbbcbbbbbbbbcbbbbcc.',
        '.bbbbbbbcbbbbbbbbcbbbbbc.', '.bbbbbbbcbbbbbbbbcbbbbbc.', '.ccccccccccccccccccccccc.', '.bbbbcbbbbbbbbcbbbbbbbcc.', '.bbbbcbbbbbbbbcbbbbbbbbc.', '.gbbbcbbbbbbbbcbbbbbggcc.', '.gggccccccccccccccccgggc.', '..gg................ggg..'],
        {'a': C('stone', 4), 'b': C('stone', 2), 'c': C('stone', 1), 'k': C('water', 0), 'd': C('water', 1), 'w': C('blue', 3), 's': C('blue', 4), 'g': C('leaf', 3)})


def burnt_10x6():
    """The smithy: fire is nothing to an anvil. The trough is full, and has the sky in it."""
    c, p, mid = ruin(10, 6, 4, 501, [(True, 90, 112)], [(116, 76, 32, 9), (60, 112, 22, 6)])
    foot = p.top + 15
    m, _ = back_wall(c, p, [(12, 28), (24, 32), (50, 22), (62, 12), (84, 10), (96, 20), (140, 24), (158, 36), (171, 38)], 502)
    stones(c, m, 503, 3, 6, (6, 12))
    c.shade(m & (noise(c.h, c.w, 6, 504, 12) > .52), -1)
    # his tools, in their order, on a rail
    c.rect(20, foot - 20, 52, foot - 19, C('char', 2)); c.rect(20, foot - 20, 52, foot - 20, C('char', 3))
    i0, i1 = C('stone', 4), C('stone', 0)
    for x, kind in ((23, 0), (30, 1), (37, 2), (44, 0), (49, 1)):
        c.rect(x, foot - 18, x, foot - 9, i0 if kind == 1 else C('timber', 4)); c.rect(x + 1, foot - 18, x + 1, foot - 9, i1)
        if kind == 0:
            c.map(x - 2, foot - 9, ['aaaaab', 'aaaaab', '.bbbb.'], {'a': C('stone', 3), 'b': C('stone', 0)})
        elif kind == 1:
            c.map(x - 1, foot - 10, ['a..a', 'a..a', '.aa.'], {'a': C('stone', 3)})
        else:
            c.map(x - 2, foot - 10, ['aaaab', '.aab.', '..b..'], {'a': C('stone', 3), 'b': C('stone', 0)})
    smoke = hearth(c, 96, foot, 3, 505, 42, 18, kettle=False)
    embers(c, 511, (116, foot + 11, 9, 6), (42, 82, 6, 4), (96, 104, 6, 3), (132, 108, 6, 3))
    standing(c, Cel.map, 66, foot + 2, ANVIL, {'a': C('stone', 5), 'b': C('stone', 2), 'c': C('stone', 1), 'w': C('timber', 4), 'v': C('timber', 2), 'u': C('timber', 1)})
    standing(c, Cel.map, 71, foot - 2, ['......aa.', 'ttttttabb', 'uuuuuuabb', '......bb.'], {'t': C('timber', 5), 'u': C('timber', 2), 'a': C('stone', 3), 'b': C('stone', 1)})
    standing(c, trough, 140, 96)
    standing(c, fallen, 22, foot + 8, 52, foot + 24, 506, 6)
    d = done(c, p, mid, 501, [(12, 7), (30, 10), (52, 13), (74, 9), (94, 11), (120, 7), (140, 5), (171, 13)])
    corners(c, p, 509, (30, 46), (15, 27))
    close(c, p)
    return c, p.facts(d, back=foot + 1, front=p.y - 17, smoke=[smoke, [60, 100]], fire=[[15, 28], [168, 12], [40, foot + 14], [90, 100], [130, 108], [24, 104]])


def stairs(c, x, foot, n, seed):
    """Up to a floor that is gone."""
    for i in range(n):
        a, t = x + i * 5, foot + 6 - i * 5
        c.rect(a, t - 5, a + 4, foot + 8, C('char', 1)); c.rect(a, t - 5, a + 4, t - 4, C('timber', 3 - (i > n // 2))); c.rect(a, t - 5, a + 3, t - 5, C('timber', 4 - (i > n // 2)))
        c.rect(a, t - 3, a, foot + 8, C('char', 0)); c.rect(a + 2, t - 2, a + 2, foot + 8, C('char', 2 if i % 2 else 1))
    for i in range(n - 2):  # the hand-rail
        a, t = x + i * 5, foot - i * 5
        if i % 2 == 0:
            c.rect(a + 2, t - 11, a + 2, t, C('char', 2))
        for k in range(5):
            c.dot(a + 2 + k, t - 12 - k, C('timber', 3)); c.dot(a + 2 + k, t - 11 - k, C('char', 0))


def table(c, x0, x1, y):
    """Long enough for the village."""
    c.rect(x0, y - 15, x1, y - 8, C('char', 2)); c.rect(x0, y - 15, x1, y - 15, C('char', 4)); c.rect(x0, y - 14, x1 - 9, y - 12, C('char', 3)); c.rect(x0, y - 7, x1, y - 6, C('char', 0))
    for x in (x0 + 2, x1 - 5):
        c.rect(x, y - 5, x + 3, y, C('char', 1)); c.rect(x, y - 5, x, y, C('char', 3))


HOOP = ['''
...aaaaaa...
.aa......bb.
a..........b
a..........b
.bb......bb.
...bbbbbb...'''.split(), '''
..aaaa..
aa....bb
a......b
bb....bb
..bbbb..'''.split()]


def burnt_13x8():
    """Sela's: stairs up to nothing, her great pot still on its hook, a table laid for the village, and one bud on the rose."""
    c, p, mid = ruin(13, 8, 6, 521, [(True, 104, 130), (False, 84, 106)], [(118, 76, 40, 10), (44, 134, 26, 8), (178, 138, 28, 8)])
    foot = p.top + 15
    m, _ = back_wall(c, p, [(12, 38), (30, 34), (64, 40), (78, 22), (92, 12), (136, 12), (150, 26), (164, 44), (196, 38), (206, 20), (219, 28)], 522, holes=[(168, foot - 29, 21, 14)])
    hollow(c, 168, foot - 29, 21, 14, curtain='water')
    for x in (150, 202):
        stump(c, x, foot, 30, 523 + x, hot=1)
    cups(c, 170, foot - 6, 22)
    picture(c, 62, foot - 26)
    smoke = hearth(c, 94, foot, 4, 524, 46, 20)
    embers(c, 533, (117, foot + 11, 10, 7), (84, 112, 10, 6), (186, 112, 8, 6), (44, 134, 8, 4), (150, 140, 8, 4))
    standing(c, stairs, 20, foot, 9, 525)
    standing(c, table, 150, 198, foot + 34)
    for x, ramp in ((156, 'stone'), (166, 'stone'), (186, 'blue')):
        standing(c, Cel.map, x, foot + 15, ['aab.', 'aabb', 'aabb', 'aab.'], {'a': C(ramp, 4 if ramp == 'stone' else 3), 'b': C(ramp, 1)})
    standing(c, Cel.map, 176, foot + 13, ['.w.', '.w.', '.w.', 'www', 'bbb'], {'w': C('plaster', 5), 'b': C('stone', 2)})
    standing(c, Cel.map, 138, foot + 26, STOOL, CHARRED); standing(c, Cel.map, 160, foot + 39, STOOL, CHARRED, flip=True)
    for x, y, k in ((26, 88, 0), (34, 96, 0), (22, 98, 1), (44, 90, 1)):  # the staves burnt, the hoops did not
        c.map(x, y, HOOP[k], {'a': C('stone', 3), 'b': C('stone', 1)})
    standing(c, fallen, 206, p.top + 12, 180, p.top + 80, 527, 7, 5); standing(c, fallen, 62, 120, 104, 106, 528, 6, 4)
    heap(c, 76, foot + 6, 14, 2, 531)
    d = done(c, p, mid, 521, [(12, 14), (34, 11), (52, 5), (74, 8), (104, 10), (126, 9), (150, 6), (172, 4), (196, 9), (219, 14)])
    corners(c, p, 532, (46, 52), (32, 20))
    # the rose by the door: black, but for one bud
    for pts in (((103, 166), (100, 156), (102, 148), (98, 140)), ((103, 164), (107, 154), (105, 146)), ((100, 156), (95, 151))):
        for (a, b), (e, f) in zip(pts, pts[1:]):
            c.line(a, b, e, f, C('char', 1)); c.line(a - 1, b, e - 1, f, C('char', 3))
    c.map(96, 135, ['.rr.', 'rrsr', '.ss.', 'gg..', '.gg.'], {'r': C('red', 3), 's': C('red', 2), 'g': C('leaf', 4)})
    c.map(106, 149, ['.gg', 'ghg'], {'g': C('leaf', 4), 'h': C('leaf', 3)})
    close(c, p)
    return c, p.facts(d, sway=[[168, foot - 29, 7, 18]], back=foot + 1, front=p.y - 18, smoke=[smoke, [190, 110], [70, 112]],
                      fire=[[15, 10], [216, 6], [64, foot - 40], [178, foot - 42], [150, 94], [110, 130], [60, 100], [196, 120], [30, 126]])


# ---- going up again: new pale timber on the old stones


def pale(c, x0, y0, x1, y1, wide=3, far=False):
    """A new beam, sawn this week. `far`: at the back of the house, a tone cooler."""
    tones = [t - far for t in {2: (4, 2), 3: (4, 3, 1), 4: (5, 4, 3, 1), 5: (5, 4, 3, 3, 1)}[wide]]
    flat = abs(x1 - x0) >= abs(y1 - y0)
    for i, t in enumerate(tones):
        if flat:
            c.line(x0, y0 + i, x1, y1 + i, C('pale', t))
        else:
            c.line(x0 + i, y0, x1 + i, y1, C('pale', t))


def peg(c, x, y):
    c.dot(x, y, C('pale', 1)); c.dot(x, y - 1, C('pale', 2))


def ladder(c, x, foot, top, lean=.16, wide=11):
    for y in range(top, foot + 1):
        a = round(x + (foot - y) * lean)
        for i, t in ((0, 4), (1, 2), (wide - 2, 3), (wide - 1, 1)):
            c.dot(a + i, y, C('timber', t))
        if (foot - y) % 6 == 4:
            c.rect(a + 2, y, a + wide - 3, y, C('timber', 5)); c.rect(a + 2, y + 1, a + wide - 3, y + 1, C('timber', 1))


def tarp(c, x0, x1, y0, y1, seed, ramp='blue'):
    """Oiled cloth tied over what must stay dry: it sags between the rafters and lifts at its corners."""
    yy, xx = grid_of(c)
    u = (xx - x0) / (x1 - x0)
    low = y1 + 2.5 * np.sin(((xx - x0) % 13) / 13 * np.pi)
    m = (xx >= x0 + (yy - y0) * -.04) & (xx <= x1 + (yy - y0) * .05) & (yy >= y0) & (yy <= low)
    k = (xx - x0 + ((yy - y0) * .04).astype(int)) % 13  # over a rafter it is taut, between two it hangs
    base = 2 if ramp == 'blue' else 4
    slack = noise(c.h, c.w, 13, seed, 9)
    t = base + (k < 3) - ((k > 7) & (slack > .36)) - (u > .8)
    c.fill(m, ramp, tidy(np.where(yy > low - 2, t - 1, t), m, 2))
    c.shade(m & (yy == y0), 1)
    c.shade((yy > low) & (yy < low + 4) & (xx >= x0) & (xx <= x1), -1)
    patch = m & (np.abs(xx - x0 - (x1 - x0) * .3) < 5) & (np.abs(yy - y0 - (y1 - y0) * .55) < 4)
    c.fill(patch, 'plaster', 4); c.shade(patch & ~(move(patch, 1, 1) & move(patch, -1, -1)), -2)
    for x in (x0 + 1, (x0 + x1) // 2, x1 - 1):
        y = int(np.flatnonzero(m[:, x])[-1])
        c.line(x, y, x + (2 if x > (x0 + x1) / 2 else -2), y + 7, C('plaster', 3))


BOUGH = '''
.....a.....
.....a.....
....abc....
....abc....
...aabbc...
..a.bbc.c..
...aabbc...
..aabbbbc..
.a.abbbc.c.
..aabbbcc..
.aabbbbbbc.
a.a.bbc.c.c
....rr.....
...rRrRr...
..r..R..r..
.....t.....
.....t.....'''.split()


def raised(w, h, col, seed, step=13):
    """The skeleton of a home: its floor half laid, its far wall, its near wall with the door left open, rafters up to the ridge."""
    c, p = plot(w, h)
    yy, xx = grid_of(c)
    mid, y = p.door(col), p.y
    foot, eave, ridge = p.top + 15, y - 35, p.top - 10
    # swept earth, and the first new boards
    m = (xx >= p.x0 + 3) & (xx <= p.x1 - 3) & (yy >= p.top + 10) & (yy <= y - 6)
    n = .65 * noise(c.h, c.w, 26, seed, 11) + .35 * noise(c.h, c.w, 8, seed + 1, 4)
    c.fill(m, 'earth', tidy(np.where(n > .58, 3, 2), m, 2))
    laid = m & (xx > p.x0 + (p.x1 - p.x0) * .42 + 9 * (((yy - p.top) // 5) % 3 - 1))
    lay(c, laid, lambda o: boards(o, p.x0, p.top, p.x1, y, seed + 2, 'timber', 2, 6, upright=False))
    c.shade(m & ~laid & (move(laid, -1, 0) | move(laid, 0, 1)), -1)
    c.shade(m & (yy < foot + 5), -1)
    side_walls(c, p, seed + 10)
    # the far wall
    for x in range(p.x0 + 2, p.x1 - 2, 2 * step):
        pale(c, x, ridge + 3, x, foot + 1, 3, True)
    # the near wall: stones, sill, posts, braces, plate
    stones(c, (yy > y - 8) & (yy <= y) & (xx >= p.x0) & (xx <= p.x1) & ((xx < mid - 9) | (xx > mid + 8)), seed + 3, 4, 4)
    c.rect(mid - 9, y - 7, mid + 8, y, C('earth', 3)); c.rect(mid - 11, y - 2, mid + 10, y, C('stone', 2)); c.rect(mid - 10, y - 2, mid + 9, y - 1, C('stone', 4))
    pale(c, p.x0, y - 11, mid - 10, y - 11, 4); pale(c, mid + 9, y - 11, p.x1, y - 11, 4)
    posts = [p.x0, p.x1 - 3, mid - 13, mid + 9]
    for a, b in ((p.x0, mid - 13), (mid + 9, p.x1 - 3)):
        k = max(1, round((b - a) / 30))
        posts += [round(a + (b - a) * i / k) for i in range(1, k)]
    for x in sorted(posts):
        pale(c, x, eave + 3, x, y - 8, 4)
    pale(c, p.x0 + 4, eave + 13, p.x0 + 13, eave + 4, 3); pale(c, p.x1 - 6, eave + 13, p.x1 - 15, eave + 4, 3)
    # the roof: rafters, two purlins, the ridge
    f = lambda x: int(ridge + 1.5 * np.sin(x / 19))
    for x in range(p.x0 - 3, p.x1 + 2, step):
        pale(c, x + (2 if x < c.w / 2 else -2), f(x) + 2, x, eave + 5, 3)
    for k in (.36, .70):
        z = int(ridge + (eave - ridge) * k)
        pale(c, p.x0 - 1, z, p.x1 + 1, z, 2)
    pale(c, p.x0 - 5, eave, p.x1 + 5, eave, 4)
    pale(c, p.x0 - 3, ridge, p.x1 + 3, ridge, 4)
    for x in range(p.x0 - 3, p.x1 + 2, step):
        peg(c, x + 1, eave + 2); peg(c, x + (3 if x < c.w / 2 else -1), ridge + 2)
    return c, p, mid, eave, ridge


def planks(c, x, y, wide, rows):
    for r in range(rows):
        a = x + (r * 7) % 4
        c.rect(a, y - r * 3 - 2, a + wide, y - r * 3 - 1, C('pale', 4 - r % 2)); c.rect(a, y - r * 3 - 2, a + wide, y - r * 3 - 2, C('pale', 5 - r % 2)); c.rect(a, y - r * 3, a + wide, y - r * 3, C('pale', 1))
        c.rect(a + wide - 1, y - r * 3 - 2, a + wide, y - r * 3 - 1, C('pale', 3))


HORSE = '''
aaaaaaaaaaaaaaaaaa
bbbbbbbbbbbbbbbbbb
..ac..........ac..
..ac..........ac..
.ac.ac.......ac.ac
.ac..ac.....ac..ac
ac...ac.....ac...a'''.split()
PAIL = '''
.hhhhh.
h.....h
wwwwwww
abbbbbc
abbbbbc
.abbbc.
.abbbc.'''.split()


def raised_6x5():
    """The ridge is up, and the bough is on it, as is only right."""
    c, p, mid, eave, ridge = raised(6, 5, 2, 541)
    tarp(c, 74, 113, ridge + 1, eave - 8, 543)
    c.map(20, ridge - 17, BOUGH, {'a': C('pine', 4), 'b': C('pine', 3), 'c': C('pine', 1), 'r': C('red', 2), 'R': C('flame', 2), 't': C('timber', 3)})
    standing(c, ladder, 14, p.y, ridge + 16)
    standing(c, planks, 72, p.y, 30, 4)
    standing(c, Cel.map, 64, p.y - 6, PAIL, {'h': C('stone', 1), 'w': C('plaster', 5), 'a': C('timber', 4), 'b': C('timber', 3), 'c': C('timber', 1)})
    close(c, p)
    return c, p.facts([mid - 9, eave + 4, mid + 8, p.y], sway=[[74, ridge + 1, 40, eave - ridge - 2], [20, ridge - 17, 11, 15]])


def raised_9x6():
    """Half its roof already has its laths, and the first tiles sit on them in a row, to see."""
    c, p, mid, eave, ridge = raised(9, 6, 4, 561)
    yy, xx = grid_of(c)
    for z in range(ridge + 6, eave, 6):
        pale(c, p.x0 - 2, z, 74, z, 2)
    first = (xx >= p.x0 - 4) & (xx < 60 - ((eave - yy) // 6) * 9) & (yy > eave - 23) & (yy <= eave)
    tiled(c, first, yy - eave + 120, xx, 5.0 - (xx - 10) / 70, 563, 'tile', .8)
    tarp(c, 104, 160, ridge + 1, eave - 12, 565, 'plaster')
    c.map(78, ridge - 17, BOUGH, {'a': C('pine', 4), 'b': C('pine', 3), 'c': C('pine', 1), 'r': C('red', 2), 'R': C('flame', 2), 't': C('timber', 3)})
    standing(c, ladder, 56, p.y, eave - 24)
    standing(c, Cel.map, 110, p.y - 6, HORSE, {'a': C('pale', 4), 'b': C('pale', 2), 'c': C('pale', 1)})
    standing(c, planks, 104, p.y - 8, 32, 2); standing(c, planks, 14, p.y, 34, 5)
    standing(c, Cel.map, 140, p.y - 6, PAIL, {'h': C('stone', 1), 'w': C('plaster', 5), 'a': C('timber', 4), 'b': C('timber', 3), 'c': C('timber', 1)})
    close(c, p)
    return c, p.facts([mid - 9, eave + 4, mid + 8, p.y], sway=[[104, ridge + 1, 57, eave - ridge - 6], [78, ridge - 17, 11, 15]])


def raised_13x8():
    """The inn: the chimney first, since there is soup to be made; the rest goes up round it."""
    c, p, mid, eave, ridge = raised(13, 8, 6, 581)
    yy, xx = grid_of(c)
    smoke = chimney(c, 150, 8, ridge + 30, 583, 16)
    pale(c, 140, ridge, 176, ridge, 4)
    for z in range(ridge + 6, eave, 6):
        pale(c, p.x0 - 2, z, 86, z, 2)
    first = (xx >= p.x0 - 4) & (xx < 88 - ((eave - yy) // 6) * 7) & (yy > eave - 35) & (yy <= eave)
    tiled(c, first, yy - eave + 120, xx, 5.0 - (xx - 10) / 90, 585, 'tile', .8)
    tarp(c, 172, 224, ridge + 1, eave - 18, 587)
    c.map(110, ridge - 17, BOUGH, {'a': C('pine', 4), 'b': C('pine', 3), 'c': C('pine', 1), 'r': C('red', 2), 'R': C('flame', 2), 't': C('timber', 3)})
    standing(c, ladder, 70, p.y, eave - 36); standing(c, ladder, 196, p.y, eave - 6, -.12)
    standing(c, Cel.map, 136, p.y - 6, HORSE, {'a': C('pale', 4), 'b': C('pale', 2), 'c': C('pale', 1)})
    standing(c, planks, 130, p.y - 7, 36, 3); standing(c, planks, 14, p.y, 40, 6)
    standing(c, Cel.map, 178, p.y - 6, PAIL, {'h': C('stone', 1), 'w': C('plaster', 5), 'a': C('timber', 4), 'b': C('timber', 3), 'c': C('timber', 1)})
    close(c, p)
    return c, p.facts([mid - 9, eave + 4, mid + 8, p.y], [smoke], sway=[[172, ridge + 1, 53, eave - ridge - 12], [110, ridge - 17, 11, 15]])


RUINS = [burnt_6x5, burnt_6x5_b, burnt_9x5, burnt_6x4, burnt_9x6, burnt_10x6, burnt_13x8, raised_6x5, raised_9x6, raised_13x8]
