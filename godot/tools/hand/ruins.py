"""What the dragon left of the homes, and the frames going up again on the same stones. Built with masonry.py.
A ruin is a ring one cell wide (what still stands is in it) round a floor of ash, flat, open where the door was. In this
order: `ruin` (the ash), `back_wall` (it and the sides), what stood inside, `done` (the near wall), `corners`, `close`."""
from masonry import *
from homes import BROOD, CAT, CHAIR, boots, kite

EMBER = (C('flame', 1), C('flame', 2))
HOT = (C('flame', 2), C('flame', 3))
SUN = (.80, .21)  # how far a shade reaches right and down for each pixel of height, as the game throws them outside


def dim(c, s):
    """Shade on the ash, once: two shades do not add up."""
    s = s & c.flat & ~c.dim
    c.shade(s, -1)
    c.dim |= s


def cast(c, m, low=0, deep=2, foot=None):
    """What `m` keeps from the sun. `low`: it lies, that many px thick; else it stands on `foot` (its last row), `deep` px thick."""
    s = np.zeros_like(m)
    for k in range(1, low + 1):
        s |= move(m, round(k * SUN[0]), round(k * SUN[1]))
    if not low:
        ys, xs = np.nonzero(m)
        foot = ys.max() if foot is None else foot
        up = foot - ys
        for f in (0, .5):  # half steps, so the laid shape has no holes
            px = np.round(xs + up * SUN[0] + f).astype(int)
            for d in (0, .5):
                py = np.round(foot + up * SUN[1] - d).astype(int)
                ok = (px < c.w) & (py < c.h)
                s[py[ok], px[ok]] = True
        for _ in range(deep):
            s |= move(s, 0, -1)
    dim(c, s)


def standing(c, draw, *a, low=0, deep=2, foot=None, **k):
    """A thing in front of others: its own outline, and its shade on the ash."""
    one = Cel(c.w, c.h)
    draw(one, *a, **k)
    cast(c, one.a, low, deep, foot)
    one.outline()
    c.put(one, 0, 0)
    c.flat &= ~one.a


def close(c, p):
    """The outline goes round what stands. Ash has none: it is torn at its edge, and has a lip."""
    c.c[p.y + 1:] = c.c[:2] = c.c[:, :2] = c.c[:, -2:] = -1
    ash = c.flat & c.a
    c.shade(ash & ~(move(c.a, 1, 0) & move(c.a, -1, 0) & move(c.a, 0, -1)), -1)
    c.c = np.where(grow(c.a & ~ash) & ~c.a, INK, c.c)


def puddle(c, p):
    """Where a pail thrown in leaves the ash wet (spells_water's `wet`, 48x24, its middle here): the barest of the floor,
    the nearer the door the better."""
    yy, xx = grid_of(c)
    bare = c.flat & np.isin(c.c // 8, [RAMP['ash'], RAMP['char']])
    spots = [(int((~bare)[np.hypot((xx - x) / 23, (yy - y) / 10) < 1].sum()) + abs(x - c.w // 2) // 8 + (p.y - y) // 6, x, y)
             for y in range(p.top + 26, p.y - 24, 2) for x in range(p.x0 + 26, p.x1 - 25, 2)]
    return list(min(spots)[1:])


def lay(c, m, paint):
    """What `paint(cel)` draws, kept only where `m` is."""
    one = Cel(c.w, c.h)
    paint(one)
    m = m & one.a
    c.c = np.where(m, one.c, c.c)
    c.glow = np.where(m, one.glow, c.glow)


def stones(c, m, seed, base=3, course=5, wide=(5, 10)):
    """Field stones, wherever `m` is."""
    ys, xs = np.nonzero(m)
    if len(ys):
        lay(c, m, lambda o: rubble(o, xs.min(), ys.min(), xs.max(), ys.max(), seed, base, course, wide))


def ember(c, x, y, hot=False):
    """One pixel of fire: orange by day, bright by night."""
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
    """Ash, laid in low drifts: lit where they face the sun, dim behind. `bare`: (x, y, rx, ry), where the wind has swept
    the boards. Where a side fell (`c.gaps`) it goes out over the grass."""
    yy, xx = grid_of(c)
    rag = noise(c.h, c.w, 6, seed + 4, 4) - .5
    m = (xx >= p.x0 + 3) & (xx <= p.x1 - 3) & (yy >= p.top + 8) & (yy <= p.y - 1 - 5 * (rag + .5))
    for left, y0, y1 in c.gaps:
        m |= np.hypot((xx - (p.x0 + 4 if left else p.x1 - 4)) / 13, (yy - (y0 + y1) / 2 - 3) / ((y1 - y0) * .62)) + rag * .9 < .92
    m |= (np.abs(xx - mid + .5) < 10) & (yy > p.y - 9) & (yy <= p.y)
    n = .8 * noise(c.h, c.w, 34, seed, 13) + .2 * noise(c.h, c.w, 13, seed + 1, 6)
    lean = n - move(n, 5, 2, .5)
    lit, dull = np.quantile(lean[m], (.80, .17))
    c.fill(m, 'ash', tidy(np.where(lean > lit, 4, np.where(lean < dull, 2, 3)), m, 2))
    swept = np.zeros_like(m)
    for x, y, rx, ry in bare:
        far = np.hypot((xx - x) / rx, (yy - y) / ry)
        swept |= m & (far + rag * .7 < 1) & (far < 1.1)
    swept = tidy(swept.astype(int), m, 2).astype(bool)
    row = (yy - p.top) % 6
    cut = rng(seed + 2).integers(0, 34, 60)[(yy - p.top) // 6]
    c.fill(swept, 'char', np.where((row == 5) | ((xx + cut) % 34 == 0), 1, 2))
    c.shade(swept & (row == 0) & (noise(c.h, c.w, 12, seed + 5, 6) > .5), 1)
    c.shade(move(swept, 0, -1) & ~swept & m, 1); c.shade(swept & ~move(swept, 0, 1), -1)
    c.flat = m
    return m


COALS = ['''
...ddk...
.dckedkk.
dckehekdk
ckeekkeck
.kk..kk..'''.split(), '''
....ddk......
..dddkkddk...
.ddckeekddkk.
dckkehhekcddk
ckeekkkeekckk
.kk.ckkk.kk..'''.split(), '''
.....ddk..........
...dddkkddk..ddk..
.ddckeekcddkddckk.
ddckehhekkckdckedk
dckeekkeekkeekehck
ckkk.ckkeehhekkkk.
.kk...kk.kkkk.....'''.split()]


def coals(c, *spots):
    """What still glows: charred lumps, fire in their seams. (x, y, how big: 0, 1, 2)."""
    for x, y, k in spots:
        standing_off = len(COALS[k])
        c.map(x, y - standing_off + 1, COALS[k], {'k': (C('char', 0), C('earth', 0)), 'c': (C('char', 1), C('tile', 0)), 'd': C('char', 3), 'e': EMBER, 'h': HOT}, flip=(x + y) % 2 == 1)


def rolled(c, p, left, y0, y1, seed):
    """Where a side fell, its stones went out over the grass."""
    x = p.x0 + 2 if left else p.x1 - 2
    g = rng(seed)
    for dx, k, w, t in ((1, .02, 6, 3), (5, .30, 8, 4), (-5, .36, 5, 3), (0, .60, 9, 3), (7, .72, 5, 4), (-4, .96, 6, 3), (3, 1.08, 6, 4)):
        boulder(c, int(x - w // 2 - dx * (1 if left else -1)), int(y0 + 4 + (y1 - y0 - 6) * k + g.integers(-1, 2)), w, w - 2 - (w > 6), t)


def boulder(c, x, y, w, h, t):
    """One stone; `y` its foot."""
    one = Cel(c.w, c.h)
    for j in range(h):
        for i in range(w):
            if not ((j == 0 or j == h - 1) and i in (0, w - 1) or (j == 0 and i == 1 and w > 5)):
                one.dot(x + i, y - h + 1 + j, C('stone', t + (j < 2 and i < w * .55) - (j >= h - 2) - (i >= w - 2)))
    cast(c, one.a, low=h - 1)
    c.put(one, 0, 0)
    c.flat &= ~one.a
    under = move(one.a, 0, 1) & ~one.a & c.a
    c.shade(under, -1)


def rise(tall):
    """Walls seen from the front and a little above. `tall`: their height at each spot of the ground.
    Gives where their tops show, where their faces do, and the row of the ground each pixel stands on."""
    top, face, row = np.zeros_like(tall, bool), np.zeros_like(tall, bool), np.zeros_like(tall)
    for y in np.flatnonzero(tall.any(1)):  # from the far ones to the near ones
        t = tall[y]
        for k in range(min(int(t.max()), y) + 1):
            on = (t >= k) & (t > 0)
            top[y - k] = np.where(on, t == k, top[y - k]); face[y - k] = np.where(on, t > k, face[y - k]); row[y - k] = np.where(on, y, row[y - k])
    return top, face, row


def sooted(c, face, row, tall, seed):
    """What the fire left on a wall that stood it. Up a high one tongues of soot climb from the floor, here and there, and lean
    the way the smoke went (to the right); over a low one it rolled out, and its upper course is black in places."""
    yy, xx = grid_of(c)
    high = np.max(tall, axis=0)[None, :]
    up = row - yy
    fray = (noise(c.h, c.w, 3, seed + 1, 4) - .5) * 6
    lick = np.clip((noise(c.h, c.w, 11, seed, 400)[0] - .46) / .4, 0, 1)
    climbs = lick[np.clip(xx - np.clip(up, 0, 60) // 3, 0, c.w - 1)] * 46 + fray - 2
    hangs = np.clip((noise(c.h, c.w, 13, seed + 2, 400)[0] - .5) / .4, 0, 1)[xx] * 13 + fray - 2
    far = np.where(high > 14, climbs - up, hangs - (high - up))
    for deep, by in ((0, 0), (5, 1), (13, 1)):
        m = tidy((face & (far > deep)).astype(int), face, 1).astype(bool) & face
        c.c[m] = RAMP['char'] * 8 + np.clip(c.c[m] % 8 - by, 0, 5)


def built(c, tall, seed, holes=()):
    """Broken walls of field stones on the ground plan `tall`, and their shade on the ash."""
    s = np.zeros_like(c.flat)
    for k in range(1, int(tall.max()) + 1):
        s |= move(tall >= k, round(k * SUN[0]), round(k * SUN[1]))
    dim(c, s)
    top, face, row = rise(tall)
    for x, y, w, h in holes:
        face[y:y + h, x:x + w] = False
    stones(c, top, seed, 4, 4, (5, 9)); stones(c, face, seed + 1, 3, 5)
    c.shade(face & (noise(c.h, c.w, 12, seed + 2, 6) > .62), -1)
    c.shade(top & move(face, 0, -1), 1)  # the edge where a top turns into a face
    c.shade(face & move(top, 0, -1), -2)  # and where that face meets the next step down
    sooted(c, face, row, tall, seed + 3)
    c.shade(top & (noise(c.h, c.w, 9, seed + 4, 7) > .6), -1)
    c.flat &= ~(top | face)
    return top, face, row


def back_wall(c, p, points, seed, warm=4, ramp='plaster', holes=(), rooms=()):
    """The far wall, seen from the room it kept, and the two sides that come down from it by steps. `points`: its height along
    it; `holes`: windows [(x, y, w, h)…] one sees through; `rooms`: (x0, x1, ramp, warm), each washed in its own colour."""
    yy, xx = grid_of(c)
    foot, x = p.top + 15, np.arange(c.w)
    h = steps_of(c.w, seed, points) * ((x >= p.x0) & (x <= p.x1))
    tall = np.zeros((c.h, c.w), int)
    tall[foot - 4:foot + 1] = h
    g = rng(seed + 9)
    for left in (True, False):
        a = p.x0 if left else p.x1 - 7
        y = foot + 1
        while y <= p.y - 6:
            n, u = int(g.integers(5, 9)), (y - foot) / (p.y - 6 - foot)
            tall[y:min(y + n, p.y - 5), a:a + 8] = max(3, round(h[a + 3] * .85 * (1 - u) ** 1.7 + 7 * u + int(g.integers(-2, 3))))
            y += n
        for side, y0, y1 in c.gaps:
            if side == left:
                near = np.clip(np.maximum(y0 - yy, yy - y1), 0, 99)[:, a:a + 8]
                tall[:, a:a + 8] = np.where(yy[:, a:a + 8] > foot, np.minimum(tall[:, a:a + 8], near // 3 * 3), tall[:, a:a + 8])
    top, face, row = built(c, tall, seed + 1, holes)
    side = (top | face) & (row > foot)  # the edges of the sides: the left one's in the shade, the right one's in the sun
    c.shade(side & (xx == p.x0 + 7), -2); c.shade(side & (xx == p.x1 - 7), 1); c.shade(side & (xx > p.x1 - 2), -1)
    # the lime holds, but not to the edge
    lime = face & (row == foot) & (xx > p.x0 + 7) & (xx < p.x1 - 7)
    for _ in range(2):
        lime = lime & move(lime, 1, 0) & move(lime, -1, 0) & move(lime, 0, 1)
    lime &= noise(c.h, c.w, 7, seed + 2, 6) + (yy - foot + 12) * .014 > .28
    for a, b, r, w in rooms or ((0, c.w, ramp, warm),):
        lay(c, lime & (xx >= a) & (xx <= b), lambda o: wall(o, p.x0, p.top - 40, p.x1, foot, seed + 3, 0, r, w))
    c.shade(move(lime, 0, 1) & face & ~lime, -1); c.shade(move(lime, 1, 0) & face & ~lime, -1)
    deep = noise(c.h, c.w, 5, seed + 4, 12) - (yy - foot + h[None, :]) / 34  # soot hangs from the broken edge
    near = face & (row == foot)
    c.shade(near & (deep > .22), -1); c.shade(near & (deep > .46), -1); c.shade(near & (yy > foot - 3), -1)
    sooted(c, lime, row, tall, seed + 4)
    for k, (left, y0, y1) in enumerate(c.gaps):
        rolled(c, p, left, y0, y1, seed + 12 + k)
    return near, foot


def stump(c, x, y, h, seed, wide=6, lean=0, hot=1, way=0):
    """A squared post burnt to a slant: ash white down its sunny edge, cracked, red in one of its cracks. `way`: the side
    (1 right, -1 left) where the brace of a beam that is gone still holds."""
    g = rng(seed)
    tip, back = int(g.integers(5, 10)), g.random() < .5  # the slant falls to the left, or to the right
    at = lambda j: x + round(lean * j / h)
    if way:
        n = int(g.integers(6, 9))
        for k in range(n + 1):
            for i in range(4):
                if n - k > 1 or i in (1, 2):
                    c.dot(at(h) + (wide + k if way > 0 else -1 - k), y - h + tip + 12 - k + i, C('char', (3, 2, 1, 0)[i]))
    for j in range(h):
        cut = max(0, j - (h - tip)) * wide // (tip + 1)
        for i in range(wide - cut):
            t = 0 if i >= wide - 2 - cut * back or i == wide - cut - 1 and j > h - tip else (3 + ((j + seed) // 7 % 3 == 0), 2, 1, 1)[i]
            c.dot(at(j) + i + cut * back, y - j, C('char', t))
    j, cracks = 5, []
    while j < h - tip - 2:
        i = int(g.integers(1, 3))
        for k in range(3):
            c.dot(at(j) + i + k, y - j - (k == 2), C('char', 0))
        c.dot(at(j) + i, y - j + 1, C('char', 3)); c.dot(at(j) + i + 1, y - j + 1, C('char', 2))
        cracks.append((i, j)); j += int(g.integers(5, 10))
    for i, j in [cracks[k] for k in g.choice(len(cracks), min(hot, len(cracks)), False)] if cracks else ():
        for dx, dy, h_ in ((0, 0, False), (1, 0, True), (2, 1, True), (2, 2, False), (1, 1, False)):
            ember(c, at(j) + i + dx, y - j - dy, h_)


def fallen(c, x0, y0, x1, y1, seed, wide=6, hot=2):
    """A beam where it fell: its top in the light, its face black, broken off at one end."""
    g = rng(seed)
    n = max(abs(x1 - x0), abs(y1 - y0))
    flat = abs(x1 - x0) >= abs(y1 - y0)
    at = lambda k: (round(x0 + (x1 - x0) * k / n), round(y0 + (y1 - y0) * k / n))
    cracks = np.cumsum(g.integers(6, 12, 30))
    for k in range(n + 1):
        x, y = at(k)
        for i in range(wide):
            if n - k < 5 and (i + k) % 3 >= (n - k + 1) // 2:  # splintered
                continue
            t = 3 if i == 0 else 2 if i < 3 else 0 if i == wide - 1 else 1
            t = 0 if k in cracks and i > 1 else t + (k - 1 in cracks and 0 < i < 4)
            c.dot(x + (0 if flat else i), y + (i if flat else 0), C('char', 4 if i == 0 and (k // 6 + seed) % 3 == 0 else t))
    for k in [q for q in cracks if 4 < q < n - 6][:hot * 2:2]:
        x, y = at(k)
        for i, a in ((2, 0), (3, 0), (4, 1), (3, 1)):
            ember(c, x + (a if flat else i), y + (i if flat else a), i == 3)


def heap(c, x, y, wide, high, seed, base=3):
    """Stones that rolled together: the big ones below."""
    g = rng(seed)
    for r in range(high - 1, -1, -1):
        n = max(1, (wide - r * 6) // 6)
        for i in range(n):
            w = int(g.integers(5, 9)) - r
            boulder(c, int(x + r * 3 + i * 6 + g.integers(0, 2)), int(y - r * 3 - g.integers(0, 2)), w, max(3, w - 3), base + int(g.choice([0, 0, 1, -1])))


def rafter(c, x0, y0, x1, y1, seed):
    """A rib of the roof, still up: the lower on the left first."""
    n = abs(x1 - x0)
    for k in range(n + 1):
        x, y = round(x0 + (x1 - x0) * k / n), round(y0 + (y1 - y0) * k / n)
        for i in range(4):
            c.dot(x, y + i, C('char', ((3 if y1 < y0 else 2) + (k // 8 + seed) % 3 // 2, 1 + (y1 < y0), 1, 0)[i] if (k + seed) % 9 or i == 0 else 0))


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

POT = '''
......h......
......h......
....hhhhh....
...h.....h...
..h...a...h..
..aaaaaaakb..
.kkkkkkkkkkb.
.akakkkkkkkb.
.asakkkkkkkb.
.akakkkkkkbb.
..kkkkkkkbb..
...bbbbbbb...'''.split()


def hearth(c, x, foot, top, seed, wide=30, stack=13, kettle='hair', broken=True):
    """The chimney, alone: a fireplace with its mantel, its stack up to the sky. `kettle`: the ramp of what hangs in it (`stone`,
    iron, is a great pot), or False. Gives back where it smokes."""
    one = Cel(c.w, c.h)
    fireplace(one, x, foot, top, seed, wide, stack, kettle, broken)
    c.shade(move(one.a, 5, 1) & ~one.a & ~c.flat, -1)
    cast(c, one.a & (grid_of(c)[0] < foot + 5), deep=9)
    one.outline()
    c.put(one, 0, 0)
    c.flat &= ~one.a
    return [x + wide // 2, top]


def fireplace(c, x, foot, top, seed, wide, stack, kettle, broken, cold=False):
    """The chimney itself, on a cel of its own (see `hearth`). `cold`: nothing has burnt in it since."""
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
    r = min(9, wide // 2 - 4)
    mouth = (np.abs(xx - mid + .5) <= r) & (yy <= y1 - 1) & (yy >= foot - 13 - np.sqrt(np.clip(r * r - (xx - mid + .5) ** 2, 0, None)) * .35)
    c.fill(grow(mouth) & m & ~mouth, 'stone', np.where(xx < mid, 4, 2))
    c.fill(mouth, 'char', np.where((yy > foot - 5) | (np.abs(xx - mid) > r - 2), 1, 0))
    c.rect(x - 2, foot - 20, x + wide + 1, foot - 17, C('char', 1)); c.rect(x - 2, foot - 20, x + wide - 4, foot - 20, C('char', 3)); c.rect(x - 2, foot - 19, x + wide + 1, foot - 19, C('char', 2)); c.rect(x - 1, foot - 16, x + wide, foot - 16, C('stone', 0))
    if kettle:
        rows, k = (POT, 2) if kettle == 'stone' else (KETTLE, 1)
        c.map(mid - len(rows[0]) // 2, foot - 2 - len(rows), rows, {'h': C('stone', 3), 'k': C(kettle, k), 'a': C(kettle, k + 1), 's': C(kettle, k + 3), 'b': C(kettle, k - 1) if cold else (C(kettle, k - 1), C('hair', 1))})
    if cold:
        c.map(mid - 7, foot, ['....aaa.......', '..aabbbaaa....', 'aabbbbbbbbbaa.', 'bbbbbbbbbbbbbb'], {'a': C('ash', 3), 'b': C('ash', 1)})
    else:
        coals(c, (mid - 7, foot + 3, 1))
        lit = grow(mouth) & m & ~mouth & (yy > foot - 2)  # at night, what the coals reach
        c.glow = np.where(lit, C('tile', 2) + (yy > foot - 2), c.glow)
    c.rect(x + 2, y1, x + wide - 3, y1 + 2, C('stone', 4)); c.rect(x + 2, y1 + 2, x + wide - 3, y1 + 2, C('stone', 2)); c.shade((yy >= y1) & (yy <= y1 + 2) & (np.abs(xx - mid) < 6), -1)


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


def picture(c, x, y):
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


def hollow(c, x, y, w=15, h=13, curtain=None):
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


def shelf(c, x, y, wide, seed):
    """Boards on the wall, and the jars that held."""
    g = rng(seed)
    c.rect(x, y, x + wide - 1, y + 1, C('char', 2)); c.rect(x, y, x + wide - 1, y, C('char', 3)); c.rect(x, y + 2, x + wide - 1, y + 2, C('char', 0))
    k = x + 1
    while k < x + wide - 5:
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
    """The ash of a home of w x h cells, its door in column `col`. `gaps`: (left?, y0, y1), where a side fell."""
    c, p = plot(w, h)
    c.gaps, c.dim = gaps, np.zeros((c.h, c.w), bool)
    floor(c, p, p.door(col), seed, bare)
    return c, p, p.door(col)


def done(c, p, mid, seed, front):
    """The near wall, knee high, open at the door. `front`: its height along it, 11 at most. Gives back the door's opening."""
    x, gap = np.arange(c.w), (mid - 9, mid + 8)
    tall = np.zeros((c.h, c.w), int)
    tall[p.y - 5:p.y + 1] = np.minimum(11, steps_of(c.w, seed + 20, front, 1)) * ((x >= p.x0) & (x <= p.x1) & ((x < gap[0]) | (x > gap[1])))
    built(c, tall, seed + 21)
    c.rect(gap[0] - 1, p.y - 1, gap[1] + 1, p.y, C('stone', 2)); c.rect(gap[0], p.y - 2, gap[1], p.y - 1, C('stone', 4)); c.rect(gap[0] + 5, p.y - 2, gap[1] - 5, p.y - 2, C('stone', 5))
    c.flat[p.y - 2:p.y + 1, gap[0] - 1:gap[1] + 2] = False
    return [gap[0], p.y - 12, gap[1], p.y]


def corners(c, p, seed, back=(41, 32), near=(26, 15)):
    """The four posts of the frame, each burnt to its own height (0: gone)."""
    for x, h, k in ((p.x0, back[0], 0), (p.x1 - 5, back[1], 1)):
        if h:
            standing(c, stump, x, p.top + 16, h, seed + k, lean=2 * k, way=(1 - 2 * k) * (h > 30))
    for x, h, k in ((p.x0, near[0], 2), (p.x1 - 5, near[1], 3)):
        if h:
            standing(c, stump, x, p.y - 3, h, seed + k)


DAISY = {'a': C('plaster', 5), 'b': C('plaster', 3), 'o': C('flame', 3), 'g': C('leaf', 4), 'h': C('leaf', 2)}


def daisy(c, x, y):
    """The first thing to come up through the ash; `y` its foot."""
    c.map(x, y - 6, ['.aa..', 'aoob.', '.bb..', '..g..', 'g.g.g', '.ggh.', '..h..'], DAISY)


def burnt_6x5():
    """The old ones': the chimney, the kettle on its hook, two chairs that nobody has moved apart."""
    c, p, mid = ruin(6, 5, 2, 401, [(False, 76, 98)], [(76, 72, 24, 8), (31, 100, 15, 6)])
    _, foot = back_wall(c, p, [(12, 30), (24, 27), (34, 16), (52, 11), (60, 12), (92, 14), (107, 24)], 402)
    picture(c, 22, foot - 17)
    smoke = hearth(c, 58, foot, 8, 403)
    coals(c, (84, 90, 1), (28, 102, 0))
    standing(c, fallen, 100, p.top + 2, 92, p.top + 36, 406)
    standing(c, Cel.map, 43, foot + 1, CHAIR, dict(CHARRED, c=C('blue', 2))); standing(c, Cel.map, 30, foot + 3, CHAIR, dict(CHARRED, c=C('red', 2)))
    standing(c, daisy, 64, 102, low=1)
    d = done(c, p, mid, 401, [(12, 11), (22, 10), (34, 5), (42, 7), (62, 9), (72, 4), (90, 6), (107, 11)])
    corners(c, p, 404)
    close(c, p)
    return c, p.facts(d, back=foot + 1, pool=puddle(c, p), front=p.y - 17, smoke=[smoke, [88, 86]], fire=[[15, 29, 'post'], [96, 66, 'tongue'], [80, 92, 'pyre'], [32, 104, 'lick']])


def burnt_6x5_b():
    """The young ones': half a gable with its window and its curtain, and the kite, down on a post without a scratch."""
    c, p, mid = ruin(6, 5, 2, 421, [(True, 72, 94)], [(44, 70, 24, 7), (84, 100, 15, 6)])
    foot = p.top + 15
    back_wall(c, p, [(12, 15), (20, 25), (30, 35), (40, 46), (50, 35), (58, 24), (66, 10), (84, 8), (96, 14), (107, 12)], 422,
              holes=[(29, foot - 28, 15, 13)], rooms=[(0, 60, 'lilac', 3), (61, 120, 'plaster', 4)])
    hollow(c, 29, foot - 28, curtain='red')
    beam(c, 12, foot - 9, 60, foot - 9, burnt=True)
    standing(c, rafter, 10, foot - 24, 40, 2, 423); standing(c, rafter, 41, 2, 55, 17, 424)
    coals(c, (34, 76, 1), (80, 104, 0))
    standing(c, bed, 66, foot + 14, 22, 22, 'blue')
    heap(c, 90, 66, 12, 2, 428)
    d = done(c, p, mid, 421, [(12, 6), (22, 9), (34, 11), (42, 8), (62, 5), (72, 8), (90, 11), (107, 8)])
    corners(c, p, 424, (0, 40), (13, 24))
    standing(c, fallen, 22, p.y - 32, 42, p.y - 20, 426)
    standing(c, kite, 96, 4)
    close(c, p)
    return c, p.facts(d, sway=[[29, foot - 28, 7, 17]], back=foot + 1, pool=puddle(c, p), front=p.y - 13, smoke=[[40, 72], [84, 100]], fire=[[31, foot - 44, 'tongue'], [46, 20, 'lick'], [38, 80, 'pyre'], [80, 104, 'lick']])


def burnt_9x5():
    """The big family's: five beds in a row, five pairs of boots by the door. Everybody got out: the boots are only waiting."""
    c, p, mid = ruin(9, 5, 4, 441, [(True, 80, 100)], [(130, 74, 24, 8), (50, 98, 22, 6)])
    _, foot = back_wall(c, p, [(12, 26), (22, 22), (40, 14), (60, 19), (78, 13), (100, 22), (112, 28), (140, 18), (155, 30)], 442)
    x = 21
    for i, cloth in enumerate(BROOD):
        standing(c, bed, x, foot + 13 - i, 15 - i, 21 - i, cloth); x += 18 - i
    smoke = hearth(c, 112, foot, 5, 443, 32, 15, 'blue')
    coals(c, (36, 98, 1), (130, 98, 2))
    heap(c, 142, 80, 12, 2, 448)
    standing(c, fallen, 104, 80, 134, 88, 446)
    standing(c, boots, 96, p.y - 14, deep=1)
    d = done(c, p, mid, 441, [(12, 9), (30, 11), (52, 6), (74, 8), (94, 7), (118, 6), (128, 3), (142, 8), (155, 11)])
    corners(c, p, 444, (36, 45), (17, 28))
    close(c, p)
    return c, p.facts(d, back=foot + 1, pool=puddle(c, p), front=p.y - 17, smoke=[smoke, [138, 94]], fire=[[15, 33, 'post'], [152, 25, 'post'], [118, 98, 'blaze'], [42, 98, 'tongue']])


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


def sod(c, x0, x1, y0, y1, slant, seed):
    """A piece of the roof that came down flat on the ash and tore across: grass does not burn, it goes on growing. `slant`: how far its low edge is to the left."""
    yy, xx = grid_of(c)
    u = (yy - y0) / (y1 - y0)
    rag = (noise(c.h, c.w, 5, seed, 5) - .5) * 9
    m = (yy >= y0 + rag * .4) & (yy <= y1 + rag * .6) & (xx >= x0 - u * slant + rag) & (xx <= x1 - u * slant + rag)
    m &= abs(xx - (x0 + x1) / 2 - 6 + u * 15 + rag * .4) > 1.5
    for x, y in ((x0 - slant // 2 - 7, y0 + 7), (x0 - slant - 5, y1 - 5)):  # the poles it lay on, still under it
        c.rect(x, y, x + 16, y + 3, C('char', 1)); c.rect(x, y, x + 16, y, C('char', 3)); c.rect(x, y + 3, x + 16, y + 3, C('char', 0))
    under = move(m, 0, 1) | move(m, 0, 2)
    c.fill(under & ~m, 'earth', 1)
    n = .5 * noise(c.h, c.w, 9, seed + 1, 6) + .5 * noise(c.h, c.w, 3, seed + 2, 3)
    c.fill(m, 'grass', tidy(np.where(n > .60, 4, np.where(n > .36, 3, 2)), m, 2))
    c.shade(m & ~move(m, 0, -1), -1); c.shade(m & ~move(m, 0, 1), 1)


POPPY = ['.aab.', 'aaabb', 'abkbb', '.bbb.', '..g..', '..gg.', '.gg..']


def poppy(c, x, y, k=0):
    """`y` its foot; `k`: how much shorter its stem is."""
    c.map(x, y - 6 + k, POPPY[:4] + POPPY[4 + k:], {'a': C('red', 4), 'b': C('red', 2), 'k': INK, 'g': C('leaf', 2)})


SAVED = {'a': C('timber', 4), 'b': C('timber', 2), 'c': C('red', 2)}


def burnt_6x4():
    """The meadow roof came down flat, poppies and all, and still flowers; a chair is still drawn up to the stove."""
    c, p, mid = ruin(6, 4, 2, 461, [(False, 66, 86)], [(38, 64, 18, 5)])
    foot = p.top + 15
    m, _ = back_wall(c, p, [(12, 24), (22, 28), (40, 24), (50, 14), (62, 10), (80, 20), (90, 28), (107, 20)], 462, holes=[(24, foot - 18, 9, 9)])
    stones(c, m, 463, 3, 6, (6, 12))  # this one never had any lime
    c.shade(m & (noise(c.h, c.w, 9, 464, 9) > .60), -1); c.shade(m & (grid_of(c)[0] > foot - 3), -1)
    c.map(23, foot - 19, ['...TTTTT...', '.TT.....RR.', '.T.......R.', 'T.........R', 'T.........R', 'Ttt.......R', 'T.........R', 'T.........R', '.T.......R.', '.RR.....RR.', '...RRRRR...'], {'T': C('char', 2), 'R': C('char', 0), 't': C('char', 1)})
    coals(c, (22, 86, 1))
    # the stove, and its pipe going nowhere
    pipe = Cel(c.w, c.h)
    for y in range(8, foot - 8):
        k = 44 + (3 if y < 24 else 0) - (1 if y < 13 else 0)
        for i, t in enumerate((3, 2, 1, 0)):
            pipe.dot(k + i, y, C('stone', t if y not in (24, 25) else t + 1))
    pipe.rect(44, 6, 51, 8, C('stone', 1)); pipe.rect(44, 6, 50, 6, C('stone', 3)); pipe.outline(); c.put(pipe, 0, 0)
    standing(c, Cel.map, 40, foot - 8, STOVE, {'p': C('stone', 3), 'q': C('stone', 2), 'r': C('stone', 0), 'a': C('stone', 3), 'b': C('stone', 1), 'c': C('stone', 0), 'k': C('char', 0), 'e': EMBER})
    standing(c, sod, 72, 106, foot + 3, foot + 24, 9, 465, low=1)
    standing(c, Cel.map, 57, foot, CHAIR, SAVED)
    for x, y, k in ((71, foot + 13, 0), (76, foot + 21, 1), (94, foot + 11, 1), (90, foot + 22, 0), (99, foot + 18, 1)):
        poppy(c, x, y, k)
    d = done(c, p, mid, 461, [(12, 11), (24, 11), (34, 9), (42, 11), (62, 8), (74, 5), (84, 4), (96, 9), (107, 7)])
    corners(c, p, 468, (0, 24), (0, 12))
    close(c, p)
    return c, p.facts(d, back=foot + 1, pool=puddle(c, p), front=p.y - 16, smoke=[[48, 6], [28, 82]], fire=[[104, 45, 'post'], [35, 83, 'pyre']])


def counter(c, x0, x1, y):
    """The shop's: boards on edge, a thick top; `y` its foot."""
    c.rect(x0, y - 14, x1, y, C('char', 1)); c.rect(x0, y - 18, x1, y - 13, C('char', 3)); c.rect(x0, y - 18, x1 - 14, y - 17, C('char', 4)); c.rect(x0, y - 12, x1, y - 12, C('char', 0))
    for x in range(x0 + 6, x1, 8):
        c.rect(x, y - 11, x, y, C('char', 0)); c.rect(x + 1, y - 11, x + 1, y, C('char', 2))


def cloth(c, x0, x1, y, ramp='red'):
    """A bolt of cloth that rolled away and came undone: burnt at its first end, as good as new at the other."""
    for x in range(x0, x1 + 1):
        lift = 1.6 * np.sin((x - x0) / 5.5)
        a, slope_ = y - 9 + round(lift), np.cos((x - x0) / 5.5)
        for j in range(10):
            t = 3 + (slope_ > .75) - (slope_ < -.35) - (j > 8)
            burnt = x - x0 - (j * 7 % 5)
            if burnt >= 0:
                c.dot(x, a + j, C('char', 1) if burnt < 2 else C('plaster', t + 1 - (t > 3)) if j in (2, 7) else C(ramp, t))
    for i, t in enumerate((3, 4, 4, 3, 2, 2, 1)):  # the roll
        c.rect(x1 + i, y - 12, x1 + i, y + 1, C(ramp, t))
    c.map(x1, y, ['.ppppp.', 'prrrrrp', 'prrkrrp', '.prrrp.', '..ppp..'], {'p': C('plaster', 4), 'r': C(ramp, 2), 'k': C(ramp, 0)})


BOTTLE = '''
..k..
..b..
.ab..
.ab..
aabbc
asbbc
asbbc
asbbc
aabbc
.bbb.'''.split()


def bottle(c, x, y, ramp, k=0):
    """`y` its foot; `k`: how much shorter it is than the tallest."""
    c.map(x, y - 9 + k, BOTTLE[:5] + BOTTLE[5 + k:], {'k': C('timber', 4), 'a': C(ramp, 3), 'b': C(ramp, 2), 'c': C(ramp, 1), 's': C(ramp, 5 if ramp == 'leaf' else 4)})


def burnt_9x6():
    """A shop: the counter stands, its scales still level; the bottles that did not burst throw their colours on the ash."""
    c, p, mid = ruin(9, 6, 4, 481, [(False, 84, 106)], [(98, 76, 24, 8), (46, 114, 22, 6)])
    foot = p.top + 15
    back_wall(c, p, [(12, 34), (26, 40), (48, 36), (60, 20), (72, 14), (96, 10), (112, 16), (128, 34), (155, 38)], 482, holes=[(131, foot - 24, 15, 13)])
    hollow(c, 131, foot - 24)
    shelf(c, 20, foot - 9, 36, 483); shelf(c, 22, foot - 22, 28, 484)
    smoke = hearth(c, 80, foot, 10, 485, 30, 14, kettle=False)
    coals(c, (92, 102, 2), (30, 118, 1))
    standing(c, counter, 22, 66, foot + 23, low=9)
    standing(c, Cel.map, 28, foot - 1, SCALES, {'a': C('flame', 2), 'b': C('flame', 1)}); standing(c, Cel.map, 50, foot + 3, ['.aab.', 'aaabb', 'abbbb', 'ccccc'], {'a': C('stone', 5), 'b': C('stone', 3), 'c': C('stone', 1)})
    standing(c, cloth, 27, 63, 101, low=2)
    for x, y, ramp, k in ((112, 110, 'leaf', 0), (122, 113, 'flame', 2), (131, 109, 'blue', 1)):
        standing(c, bottle, x, y, ramp, k)
        for i in range(9 - k):  # the sun goes through it
            c.rect(x + 6 + i, y - 1 + i // 4, x + 6 + i, y + i // 4, C(ramp, 4 if ramp == 'leaf' else 3))
    for x, y1, ramp in ((112, 90, 'blue'), (118, 92, 'petal')):  # and glass that ran, then set
        c.map(x, y1, ['..aab..', '.aaabb.', 'dabbbbd', '.ddddd.'], {'a': C(ramp, 4), 'b': C(ramp, 2), 'd': C('ash', 1)})
    standing(c, fallen, 148, p.top + 8, 122, p.top + 46, 486)
    heap(c, 64, foot + 5, 12, 2, 488)
    d = done(c, p, mid, 481, [(12, 11), (28, 10), (44, 6), (74, 9), (94, 8), (110, 4), (130, 6), (155, 11)])
    corners(c, p, 489, (44, 38), (28, 18))
    close(c, p)
    return c, p.facts(d, back=foot + 1, pool=puddle(c, p), front=p.y - 17, smoke=[smoke, [100, 96]], fire=[[15, 23, 'post'], [152, 29, 'post'], [132, 72, 'tongue'], [100, 102, 'blaze'], [36, 118, 'lick']])


def trough(c, x, y):
    """Full to the lip: `y` its foot."""
    c.map(x, y - 19, [
        '..aaaaaaaaaaaaaaaaaaaaa..', '.aaaaaaaaaaaaaaaaaaaaaab.', 'aakkkkkkkkkkkkkkkkkkkkkbb', 'aakdddddddddddddddddddwbb', 'aadddwwwwwwdddddddddwwwbb', 'aaddwwwssssssswwwwdwwwwbb',
        'aadwwwwwwwwwwwwwwwwwwwwbb', 'aawwwwwwssssswwwwwwwwwwbb', 'aabwwwwwwwwwwwwwwwwwwwbbb', 'baaaaaaaaaaaaaaaaaaaaabbb', '.bbbbbbbbbbbbbbbbbbbbbbc.', '.cbbbbbbcbbbbbbbbcbbbbcc.',
        '.bbbbbbbcbbbbbbbbcbbbbbc.', '.bbbbbbbcbbbbbbbbcbbbbbc.', '.ccccccccccccccccccccccc.', '.bbbbcbbbbbbbbcbbbbbbbcc.', '.bbbbcbbbbbbbbcbbbbbbbbc.', '.gbbbcbbbbbbbbcbbbbbggcc.', '.gggccccccccccccccccgggc.', '..gg................ggg..'],
        {'a': C('stone', 4), 'b': C('stone', 2), 'c': C('stone', 1), 'k': C('water', 0), 'd': C('water', 1), 'w': C('blue', 3), 's': C('blue', 4), 'g': C('leaf', 3)})


APRON = '''
....k.k....
...k...k...
..aaaaaab..
..aaaaaab..
..aaffaab..
k.affffab.k
.kaaffaabk.
.aaaagaaab.
.adddgddab.
.acccccdab.
.acccccdab.
.adddddaab.
.aaaaaaaab.
.aaaaaaaab.
.aaaaaabbb.'''.split()
SHOE = ['.aa.aa.', 'aa...ab', 'a.....b', 'a.....b', 'aa...bb', '.aabbb.']


def burnt_10x6():
    """The smithy: fire is nothing to an anvil. The trough is full, and has the sky in it; there is a flower in the apron's pocket."""
    c, p, mid = ruin(10, 6, 4, 501, [(True, 90, 112)], [(116, 76, 32, 9), (60, 112, 22, 6)])
    foot = p.top + 15
    m, _ = back_wall(c, p, [(12, 28), (24, 32), (50, 22), (62, 12), (84, 10), (96, 20), (140, 24), (158, 36), (171, 38)], 502)
    stones(c, m, 503, 3, 6, (6, 12))
    c.shade(m & (noise(c.h, c.w, 9, 504, 9) > .60), -1); c.shade(m & (grid_of(c)[0] > foot - 3), -1)
    # his tools, in their order, on their board
    rack = Cel(c.w, c.h)
    rack.rect(20, foot - 23, 58, foot - 4, C('char', 2)); rack.rect(20, foot - 23, 58, foot - 23, C('char', 3)); rack.rect(20, foot - 13, 58, foot - 13, C('char', 1)); rack.rect(20, foot - 4, 58, foot - 4, C('char', 0))
    wood, dark, iron, light = C('timber', 5), C('timber', 2), C('stone', 2), C('stone', 5)
    for x, rows in ((23, ['iiiil', 'iiill', '.dd..'] + ['.wd..'] * 10), (31, ['l..l', 'i..i', 'i..i', '.ii.', '.li.'] + ['.li.', 'l..i'] + ['l..i'] * 6), (38, ['.ii.', 'iiil', 'iiil', '.dd.'] + ['.wd.'] * 9),
                    (45, ['l..l', 'il.i', '.ii.', '.li.'] + ['l..i'] * 9), (52, ['iii', 'iil', 'iil', '.d.'] + ['.w.'] * 6)):
        rack.map(x, foot - 20, rows, {'w': wood, 'd': dark, 'i': iron, 'l': light})
    rack.outline(); c.put(rack, 0, 0)
    smoke = hearth(c, 96, foot, 3, 505, 42, 18, kettle=False)
    coals(c, (108, 112, 2))
    standing(c, Cel.map, 66, foot + 2, ANVIL, {'a': C('stone', 5), 'b': C('stone', 2), 'c': C('stone', 1), 'w': C('timber', 4), 'v': C('timber', 2), 'u': C('timber', 1)})
    standing(c, Cel.map, 71, foot - 2, ['......aa.', 'ttttttabb', 'uuuuuuabb', '......bb.'], {'t': C('timber', 5), 'u': C('timber', 2), 'a': C('stone', 3), 'b': C('stone', 1)})
    standing(c, trough, 140, 96)
    standing(c, Cel.map, 114, foot - 31, SHOE, {'a': C('stone', 5), 'b': C('stone', 3)})
    standing(c, Cel.map, 144, foot - 23, APRON, {'a': C('timber', 5), 'b': C('timber', 3), 'c': C('timber', 4), 'd': C('timber', 2), 'k': C('timber', 1), 'g': C('leaf', 3), 'f': C('red', 3)})
    standing(c, fallen, 22, foot + 12, 54, foot + 28, 506); coals(c, (40, foot + 32, 1))
    d = done(c, p, mid, 501, [(12, 7), (30, 10), (52, 13), (74, 9), (94, 11), (120, 7), (140, 5), (171, 13)])
    corners(c, p, 509, (30, 46), (15, 27))
    close(c, p)
    return c, p.facts(d, back=foot + 1, pool=puddle(c, p), front=p.y - 17, smoke=[smoke, [116, 106]], fire=[[15, 37, 'post'], [168, 21, 'post'], [30, 76, 'lick'], [44, foot + 32, 'tongue'], [116, 113, 'blaze']])


def stairs(c, x, foot, n):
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


SIGN = '''
..l...........l..
..l..............
ffffffffffffffffe
fpppppsppspppppqe
fppppsppspppppqqe
fpppppsppsppppqqe
fpwwwwwwwwwwpqqqe
fpabbbbbbbbbpqqke
fppabbbbbbbppqkk.
fpppabbbbbpppkk..
fppppaabbppqkk...
eeeeeeeeeeekk....'''.split()


def burnt_13x8():
    """Sela's: stairs up to nothing, her great pot still on its hook, a table laid for the village with a candle somebody has lit, one bud on the rose."""
    c, p, mid = ruin(13, 8, 6, 521, [(True, 104, 130), (False, 84, 106)], [(118, 76, 40, 10), (44, 134, 26, 8), (178, 138, 28, 8)])
    foot = p.top + 15
    back_wall(c, p, [(12, 38), (30, 34), (64, 42), (84, 34), (94, 14), (136, 12), (150, 26), (164, 44), (196, 38), (206, 20), (219, 28)], 522, holes=[(168, foot - 29, 21, 14)])
    hollow(c, 168, foot - 29, 21, 14, curtain='water')
    for x in (150, 202):
        standing(c, stump, x, foot, 36, 523 + x)
    standing(c, rafter, 146, foot - 37, 214, foot - 37, 526)  # what is left of the floor above
    cups(c, 170, foot - 6, 22)
    picture(c, 76, foot - 25)
    smoke = hearth(c, 94, foot, 4, 524, 46, 20, 'stone')
    coals(c, (84, 128, 2), (164, 118, 2), (36, 142, 1), (150, 148, 1))
    standing(c, stairs, 20, foot, 9)
    standing(c, table, 150, 198, foot + 34)
    for x, ramp in ((156, 'stone'), (166, 'stone'), (186, 'blue')):
        standing(c, Cel.map, x, foot + 15, ['aab.', 'aabb', 'aabb', 'aab.'], {'a': C(ramp, 4 if ramp == 'stone' else 3), 'b': C(ramp, 1)})
    standing(c, Cel.map, 176, foot + 10, ['.f.', '.F.', '.F.', '.w.', '.w.', '.w.', 'www', 'bbb'], {'f': (C('flame', 2), C('flame', 3)), 'F': (C('flame', 3), C('flame', 4)), 'w': C('plaster', 5), 'b': C('stone', 2)})
    standing(c, Cel.map, 138, foot + 26, STOOL, CHARRED); standing(c, Cel.map, 160, foot + 39, STOOL, CHARRED, flip=True)
    for x, y, k in ((26, 88, 0), (34, 96, 0), (22, 98, 1), (44, 90, 1)):  # the staves burnt, the hoops did not
        c.map(x, y, HOOP[k], {'a': C('stone', 1), 'b': C('char', 0)})
    standing(c, fallen, 206, p.top + 12, 182, p.top + 76, 527, 7, 3); standing(c, fallen, 62, 124, 104, 110, 528)
    heap(c, 76, foot + 6, 14, 2, 531)
    d = done(c, p, mid, 521, [(12, 14), (34, 11), (52, 5), (74, 8), (104, 10), (126, 9), (150, 6), (172, 4), (196, 9), (219, 14)])
    corners(c, p, 532, (46, 52), (32, 20))
    standing(c, Cel.map, 128, p.y - 12, SIGN, {'l': C('stone', 1), 'f': C('timber', 4), 'e': C('timber', 2), 'p': C('plaster', 4), 'q': C('plaster', 2), 's': C('water', 3),
                                               'w': C('hair', 2), 'a': C('blue', 3), 'b': C('blue', 2), 'k': C('char', 0)})
    # the rose by the door: black, but for one bud
    for pts in (((103, 166), (100, 156), (102, 148), (98, 140)), ((103, 164), (107, 154), (105, 146)), ((100, 156), (95, 151))):
        for (a, b), (e, f) in zip(pts, pts[1:]):
            c.line(a, b, e, f, C('char', 1)); c.line(a - 1, b, e - 1, f, C('char', 3))
    c.map(96, 135, ['.rr.', 'rrsr', '.ss.', 'gg..', '.gg.'], {'r': C('red', 3), 's': C('red', 2), 'g': C('leaf', 4)})
    c.map(106, 149, ['.gg', 'ghg'], {'g': C('leaf', 4), 'h': C('leaf', 3)})
    close(c, p)
    return c, p.facts(d, lamp=[177, foot + 11], sway=[[168, foot - 29, 7, 18]], back=foot + 1, pool=puddle(c, p), front=p.y - 18, smoke=[smoke, [172, 112], [92, 122]],
                      fire=[[15, 19, 'post'], [216, 15, 'post'], [28, 48, 'lick'], [41, 32, 'tongue'], [56, 16, 'tongue'], [94, 130, 'blaze'], [172, 120, 'pyre'], [40, 143, 'lick']])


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
    """The oak peg that holds a joint."""
    c.dot(x, y, C('pale', 1)); c.dot(x, y - 1, C('pale', 2))


def ladder(c, x, foot, top, lean=.16, wide=11):
    """`lean`: how far it goes to the right for each pixel up. Its outline goes round it, not between its rungs."""
    one, whole = Cel(c.w, c.h), np.zeros((c.h, c.w), bool)
    for y in range(top, foot + 1):
        a = round(x + (foot - y) * lean)
        whole[y, a:a + wide] = y > top + 2
        whole[y, a:a + 2] = whole[y, a + wide - 2:a + wide] = True
        for i, t in ((0, 4), (1, 3), (wide - 2, 4), (wide - 1, 2)):
            one.dot(a + i, y, C('timber', t))
        if (foot - y) % 6 == 4:
            one.rect(a + 2, y, a + wide - 3, y, C('timber', 5)); one.rect(a + 2, y + 1, a + wide - 3, y + 1, C('timber', 2))
    c.shade(whole & c.a, -1)
    c.shade(whole & (move(one.a, 0, 1) | move(one.a, 0, 2)) & c.a, -1)
    c.put(one, 0, 0)
    c.c = np.where(grow(whole) & ~whole, INK, c.c)


def tarp(c, x0, x1, y0, y1, ramp='blue', pitch=15):
    """Oiled cloth thrown over what must stay dry: tied every `pitch` px, it hangs in folds between two ties. It has a patch."""
    yy, xx = grid_of(c)
    v = (yy - y0) / (y1 - y0)
    k = ((xx - x0 - 2 * np.sin(v * 2.4)) % pitch) / pitch
    low = y1 + 3.5 * np.sin(k * np.pi)
    m = (xx >= x0 - 1.5 * np.sin(v * 4)) & (xx <= x1 + 2 * np.sin(v * 3)) & (yy >= y0 - 1.5 * np.sin(k * np.pi)) & (yy <= low)
    deep = np.array([1., .45, .8, .3, .65])[((xx - x0) // pitch).astype(int) % 5]  # no two folds as deep
    fold = np.abs(k - .60) < .24 * np.clip(v - (1 - deep) * .8, 0, 1)
    t = np.where(fold, 1, np.where((move(fold, -1, 0) | move(fold, -2, 0)) & ~fold, 3, 2))
    t = np.where(yy > low - 2, t - 1, np.where((v < .07) | ((k < .12) & (v > .8)), 3, t))
    c.fill(m, ramp, tidy(t, m, 2))
    x, y = int(x0 + (x1 - x0) * .62), int(y0 + (y1 - y0) * .42)
    c.rect(x, y, x + 9, y + 8, C('tile', 3)); c.rect(x, y, x + 9, y, C('tile', 4)); c.rect(x + 9, y, x + 9, y + 8, C('tile', 2)); c.rect(x, y + 8, x + 9, y + 8, C('tile', 2))
    for i in range(0, 10, 3):  # its stitches
        c.dot(x + i, y - 1, C('plaster', 5)); c.dot(x + i, y + 9, C('plaster', 5))
    for x in range(int(x0), int(x1) + 1, pitch):
        c.rect(x, y1 - 2, x + 1, y1 + 6, C('plaster', 3)); c.dot(x, y1 - 1, C('plaster', 5))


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


def raised(w, h, col, seed, step=16, open=(0, 0), inside=None):
    """The skeleton of a home: its floor half laid, its far wall, its near wall with the door left open, rafters up to the
    ridge. `open`: the columns where the roof has not begun; `inside(c, foot)` puts there what already stands within."""
    c, p = plot(w, h)
    yy, xx = grid_of(c)
    c.gaps, c.dim, c.flat = (), np.zeros((c.h, c.w), bool), np.zeros((c.h, c.w), bool)
    mid, y = p.door(col), p.y
    foot, eave, ridge = p.top + 15, y - 35, p.top - 10
    # swept earth, and the first new boards on it
    m = (xx >= p.x0 + 3) & (xx <= p.x1 - 3) & (yy >= foot - 4) & (yy <= y - 6)
    n = .65 * noise(c.h, c.w, 26, seed, 11) + .35 * noise(c.h, c.w, 8, seed + 1, 4)
    c.fill(m, 'earth', tidy(np.where(n > .58, 3, 2), m, 2))
    row = (yy - foot + 60) // 7
    laid = m & (xx > p.x0 + (p.x1 - p.x0) * .40 + np.array([0, 13, 5, 19, 8])[row % 5])
    joint = (xx + np.array([0, 23, 41, 9])[row % 4]) % 46 == 0
    c.fill(laid, 'pale', np.where((yy - foot + 60) % 7 == 6, 0, np.where(joint, 0, 1)))
    c.shade(laid & (row % 3 == 1) & ((yy - foot + 60) % 7 < 2), 1)
    c.shade(m & ~laid & (move(laid, -1, 0) | move(laid, 0, 1) | move(laid, 0, 2)), -1)
    c.shade(m & (yy < foot + 3), -1)
    c.flat = m.copy()
    for x in range(p.x0 + 2, p.x1 - 2, 2 * step):  # the far wall
        pale(c, x, ridge + 3, x, foot, 3, True)
    pale(c, p.x0 + 2, foot - 2, p.x1 - 2, foot - 2, 3, True)
    if inside:
        inside(c, foot)
    # the near wall: stones, sill, posts, braces, plate; then the roof: rafters, a purlin, the ridge
    one = Cel(c.w, c.h)
    posts = [p.x0, p.x1 - 3, mid - 13, mid + 9]
    for a, b in ((p.x0, mid - 13), (mid + 9, p.x1 - 3)):
        k = max(1, round((b - a) / 30))
        posts += [round(a + (b - a) * i / k) for i in range(1, k)]
    pale(one, p.x0, y - 11, mid - 10, y - 11, 4); pale(one, mid + 9, y - 11, p.x1, y - 11, 4)
    for x in sorted(posts):
        pale(one, x, eave + 3, x, y - 8, 4)
    for x, way in ((p.x0 + 4, 1), (p.x1 - 6, -1)):
        pale(one, x, eave + 14, x + 10 * way, eave + 4, 3)
    f = lambda x: int(ridge + 1.5 * np.sin(x / 19))
    for x in range(p.x0 - 3, p.x1 + 2, step):
        if not open[0] <= x <= open[1]:
            pale(one, x + (2 if x < c.w / 2 else -2), f(x) + 2, x, eave + 5, 4)
    z = int(ridge + (eave - ridge) * .5)
    for a, b in ((p.x0 - 1, open[0]), (open[1], p.x1 + 1)) if open[1] else ((p.x0 - 1, p.x1 + 1),):
        pale(one, a, z, b, z, 3)
    c.shade((move(one.a, 7, 9) | move(one.a, 7, 10)) & c.flat, -1)  # their shade on the floor, and their edge
    c.shade(move(one.a, 1, 0) & c.flat & ~one.a, -1); c.shade(move(one.a, 0, 1) & c.flat & ~one.a, -1)
    c.put(one, 0, 0)
    stones(c, (yy > y - 8) & (yy <= y) & (xx >= p.x0) & (xx <= p.x1) & ((xx < mid - 9) | (xx > mid + 8)), seed + 3, 4, 4)
    c.rect(mid - 9, y - 7, mid + 8, y, C('earth', 3)); c.rect(mid - 11, y - 2, mid + 10, y, C('stone', 2)); c.rect(mid - 10, y - 2, mid + 9, y - 1, C('stone', 4))
    pale(c, p.x0 - 5, eave, p.x1 + 5, eave, 4)
    pale(c, p.x0 - 3, ridge, p.x1 + 3, ridge, 4)
    for x, way in ((p.x0 - 1, 1), (p.x1 - 3, -1)):  # the last rafters cross above the ridge
        pale(c, x, ridge + 1, x - 5 * way, ridge - 6, 3)
    for x in range(p.x0 - 3, p.x1 + 2, step):
        if not open[0] <= x <= open[1]:
            peg(c, x + 1, eave + 2); peg(c, x + (3 if x < c.w / 2 else -1), ridge + 2)
    return c, p, mid, eave, ridge


def wattle(c, x0, x1, y0, y1, done=1.):
    """Withies woven between stakes, up to where one has got."""
    top = y1 - int((y1 - y0) * done)
    for x in range(x0 + 2, x1, 6):
        c.rect(x, y0, x + 1, y1, C('timber', 2)); c.rect(x, y0, x, y1, C('timber', 4))
    for y in range(y1, top, -3):
        for x in range(x0, x1 + 1):
            over = ((x - x0 - 2) // 6 + y // 3) % 2
            c.dot(x, y, C('timber', 1)); c.dot(x, y - 1, C('timber', 3 if over else 2)); c.dot(x, y - 2, C('timber', 5 if over else 3))


HAND = ['..a.a.a', '..a.a.a', 'a.aaaaa', '.aaaaa.', '..aaaa.'], ['.a.a.a', '.a.a.a', 'aaaaaa', '..aaa.'], ['.a.a.', 'a...a', '.aaa.', '.aaa.']


def daub(c, x0, x1, y0, y1, seed, hands=()):
    """Lime still wet; whoever passes puts a hand in it. `hands`: (x, y, which, ramp)."""
    yy, xx = grid_of(c)
    m = (xx >= x0) & (xx <= x1) & (yy >= y0) & (yy <= y1)
    n = noise(c.h, c.w, 9, seed, 5)
    c.fill(m, 'plaster', tidy(np.where(n > .60, 5, 4) - (yy < y0 + 3) - (n < .26), m, 2))
    for x, y, k, ramp in hands:
        c.map(x, y, HAND[k], {'a': C(ramp, 3)})


def planks(c, x, y, wide, rows):
    """New ones, stacked by the wall; `y` their foot."""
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


HAT = '''
...aaa....
..aaaab...
..rrrrs...
.aaaaaabb.
aabbbbbbbb'''.split()
LUNCH = '''
.w...r.
..wrr..
.wrwrs.
wrwrwrs
rwrwrws
.rwrws.'''.split()
SPARROW = '''
..aaa....
.aakaa...
kkccaab..
..ccaabb.
.cccaabbb
..cccbb.b
...k.k...'''.split()
PETS = {'a': C('timber', 4), 'b': C('timber', 2), 'c': C('plaster', 5), 'k': INK}
GREEN = {'a': C('pine', 4), 'b': C('pine', 3), 'c': C('pine', 1), 'r': C('red', 2), 'R': C('flame', 2), 't': C('timber', 3)}
WOOD = {'a': C('pale', 4), 'b': C('pale', 2), 'c': C('pale', 1)}
WATER = {'h': C('stone', 1), 'w': C('plaster', 5), 'a': C('timber', 4), 'b': C('timber', 3), 'c': C('timber', 1)}


def raised_6x5():
    """The ridge is up, and the bough is on it, as is only right: they have stopped for lunch, and the sparrows know it."""
    c, p, mid, eave, ridge = raised(6, 5, 2, 541)
    standing(c, tarp, 74, 110, ridge + 1, eave - 12)
    wattle(c, 65, 103, eave + 4, p.y - 12, .7)
    standing(c, Cel.map, 27, ridge - 17, BOUGH, GREEN)
    for x, flip in ((44, False), (54, True), (64, True)):
        standing(c, Cel.map, x, ridge - 7, SPARROW, PETS, flip=flip)
    ladder(c, 14, p.y, ridge + 14)
    standing(c, planks, 72, p.y, 30, 4); standing(c, Cel.map, 86, p.y - 18, LUNCH, {'r': C('red', 3), 's': C('red', 1), 'w': C('plaster', 5)})
    standing(c, Cel.map, 58, eave + 7, HAT, {'a': C('thatch', 4), 'b': C('thatch', 2), 'r': C('blue', 2), 's': C('blue', 1)})
    lamp = lantern(c, 40, eave + 6, left=True)
    close(c, p)
    return c, p.facts([mid - 9, eave + 4, mid + 8, p.y], lamp=lamp, sway=[[74, ridge + 1, 38, eave - ridge - 7], [27, ridge - 17, 11, 15]])


def raised_9x6():
    """The first tiles sit in a row, to see; the wall by the door is still wet, and has everybody's hand in it, and a paw."""
    c, p, mid, eave, ridge = raised(9, 6, 4, 561)
    yy, xx = grid_of(c)
    for z in range(ridge + 6, eave, 6):
        pale(c, p.x0 - 2, z, 74, z, 2)
    first = (xx >= p.x0 - 4) & (xx < 60 - ((eave - yy) // 6) * 9) & (yy > eave - 23) & (yy <= eave)
    tiled(c, first, yy - eave + 120, xx, 5.0 - (xx - 10) / 70, 563, 'tile', .8)
    standing(c, tarp, 104, 152, ridge + 1, eave - 16, 'leaf')
    daub(c, 97, 121, eave + 4, p.y - 12, 566, [(98, eave + 7, 0, 'red'), (106, eave + 9, 0, 'blue'), (115, eave + 7, 1, 'flame'), (101, eave + 15, 1, 'leaf'), (112, eave + 16, 2, 'char')])
    wattle(c, 126, 151, eave + 4, p.y - 12); wattle(c, 46, 70, eave + 4, p.y - 12, .4)
    standing(c, Cel.map, 82, ridge - 17, BOUGH, GREEN)
    standing(c, Cel.map, 86, int(ridge + (eave - ridge) * .5) - 6, CAT, {'a': C('hair', 3), 'b': C('hair', 2), 'k': INK, 'w': C('plaster', 5)})
    ladder(c, 45, p.y, eave - 24)
    standing(c, planks, 14, p.y, 34, 5)
    standing(c, Cel.map, 128, p.y - 6, HORSE, WOOD); standing(c, planks, 122, p.y - 8, 28, 2)
    standing(c, Cel.map, 104, p.y - 6, PAIL, WATER)
    lamp = lantern(c, 72, eave + 6, left=True)
    close(c, p)
    return c, p.facts([mid - 9, eave + 4, mid + 8, p.y], lamp=lamp, sway=[[104, ridge + 1, 50, eave - ridge - 11], [82, ridge - 17, 11, 15]])


BOWL = ['wwwww', 'aaaab', '.aab.']


DRAWN = '''
.......aa........
......a..........
...a..a......aa..
..a.a.a......aa..
.a...aa.........a
a.....a...a.aaaa.
aaaaaaaa...aaa...
.a....a.....a....
.a.aa.a.....a....
.a.aa.a....a.a...
.aaaaaa....a.a...'''.split()


def pile(c, x, y):
    """Tiles, carried up and stacked on edge."""
    for r in range(3):
        for i in range(4 - r):
            a, b = x + i * 7 + r * 3, y - r * 3
            c.rect(a, b - 2, a + 6, b, C('tile', 2)); c.rect(a, b - 2, a + 5, b - 1, C('tile', 3)); c.rect(a, b - 2, a + 4, b - 2, C('tile', 4))


def raised_13x8():
    """The inn: her chimney stood, so there is soup before there is a roof; the rest goes up round it."""
    def soup(c, foot):
        smokes.append(hearth(c, 94, foot, 4, 524, 46, 20, 'stone', broken=False))
        for x in (96, 122):
            standing(c, Cel.map, x, foot + 29, HORSE, WOOD)
        standing(c, planks, 92, foot + 28, 50, 1)
        for x, ramp in ((98, 'blue'), (106, 'tile'), (114, 'leaf'), (129, 'petal')):
            standing(c, Cel.map, x, foot + 23, BOWL, {'w': C('flame', 1), 'a': C(ramp, 3), 'b': C(ramp, 1)})

    smokes = []
    c, p, mid, eave, ridge = raised(13, 8, 6, 581, open=(90, 142), inside=soup)
    yy, xx = grid_of(c)
    for z in range(ridge + 6, eave, 6):
        pale(c, p.x0 - 2, z, 86, z, 2)
    first = (xx >= p.x0 - 4) & (xx < 84 - ((eave - yy) // 6) * 7) & (yy > eave - 35) & (yy <= eave)
    tiled(c, first, yy - eave + 120, xx, 5.0 - (xx - 10) / 90, 585, 'tile', .8)
    standing(c, tarp, 160, 218, ridge + 1, eave - 36, 'water')
    daub(c, 129, 154, eave + 4, p.y - 12, 586); c.map(138, eave + 6, DRAWN, {'a': C('char', 3)})  # a child's idea of the inn
    wattle(c, 159, 185, eave + 4, p.y - 12); wattle(c, 190, 215, eave + 4, p.y - 12, .5)
    standing(c, Cel.map, 72, ridge - 17, BOUGH, GREEN)
    # the scaffold, and what hangs from it
    one = Cel(c.w, c.h)
    for x in (20, 50, 80):
        pale(one, x, eave - 6, x, p.y - 1, 3)
    for k in range(3):
        one.rect(14, eave + 9 + k, 90, eave + 9 + k, C('timber', 5 - k * 2 if k < 2 else 1))
    one.outline(); c.put(one, 0, 0)
    standing(c, pile, 26, eave + 8)
    standing(c, Cel.map, 60, eave + 4, HAT, {'a': C('thatch', 4), 'b': C('thatch', 2), 'r': C('red', 3), 's': C('red', 1)})
    standing(c, planks, 16, p.y, 40, 5)
    ladder(c, 82, p.y, eave - 20); ladder(c, 196, p.y, eave - 10, -.12)
    standing(c, Cel.map, 136, p.y - 6, HORSE, WOOD); standing(c, planks, 130, p.y - 8, 34, 2)
    standing(c, Cel.map, 178, p.y - 6, PAIL, WATER)
    lamp = lantern(c, 128, eave + 6)
    close(c, p)
    return c, p.facts([mid - 9, eave + 4, mid + 8, p.y], smokes, lamp, sway=[[160, ridge + 1, 60, eave - ridge - 30], [72, ridge - 17, 11, 15]])


RUINS = [burnt_6x5, burnt_6x5_b, burnt_9x5, burnt_6x4, burnt_9x6, burnt_10x6, burnt_13x8, raised_6x5, raised_9x6, raised_13x8]
