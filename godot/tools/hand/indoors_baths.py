"""Inside the baths and the counting house, over the river (assets/data/homes_baths.json): each room's shell and what only that room has.

python -B indoors_baths.py: draws them all again from nothing: indoors_baths.png, _lit.png and .json."""
import rooms
from furniture import *
from masonry import ashlar, grid_of

S, P, CU = 'stone', 'plaster', 'copper'


def depth(c, x0, y0, x1, y1, cut):
    """How far into a rectangle with its four corners cut off slantwise each pixel is; under 0 outside it."""
    yy, xx = grid_of(c)
    a, b = np.minimum(xx - x0, x1 - xx), np.minimum(yy - y0, y1 - yy)
    return np.minimum(np.minimum(a, b), (a + b - cut) / 1.414)


# ---- the baths: eight walls, a pool under the dome


BATHS = (23, 13, 11)                                                          # its cells, and the column of its door
POOL = (7, 4, 9, 5)                                                           # the pool's cells


def frieze(c, m, along, k, seed=0):
    """Glazed tiles, blue on white, six deep, as on the front: `along` counts the pixels down the band, `k` across it (0..5)."""
    c.fill(m, P, 4); c.fill(m & ((k == 0) | (k == 5)), 'woad', 2)
    i, tile = along % 6, (along // 6) % 2
    d = np.abs(i - 2) + np.abs(k - 2.5)
    c.fill(m & (tile == 0) & (d < 2.6) & (k > 0) & (k < 5), 'woad', 2); c.fill(m & (tile == 0) & (d < 1.6), 'water', 3)
    c.fill(m & (tile == 1) & (np.abs(np.abs(i - 2) - np.abs(k - 2.5)) < .6) & (k > 0) & (k < 5) & (i < 5), 'woad', 3)


def bath_wall(c):
    """Lime above, turquoise tiles to the height of a wet shoulder, and the copper pipe that sings, from one hot basin to the other."""
    yy, xx = grid_of(c)
    c.rect(0, 5, c.w - 1, 13, C(P, 4)); c.fill((yy >= 5) & (yy < 13) & (tidy((noise(c.h, c.w, 38, 51, 9) > .6).astype(int), yy >= 5, 2) > 0), P, 3)
    c.rect(0, 0, c.w - 1, 4, C(P, 4)); c.rect(0, 0, c.w - 1, 0, C(P, 5)); c.rect(0, 3, c.w - 1, 3, C(P, 3)); c.rect(0, 4, c.w - 1, 4, C(P, 1)); c.rect(0, 5, c.w - 1, 5, C('ivory', 2))
    frieze(c, (yy >= 11) & (yy <= 16), xx, yy - 11)
    g = rng(17)
    for j, y in enumerate(range(17, 30, 4)):                                  # small tiles, no two of one kiln
        for x in range(-3 * (j % 2), c.w, 6):
            t = 3 if g.random() < .16 else 2
            c.rect(x, y, x + 5, y + 3, C('water', t)); c.rect(x, y + 3, x + 5, y + 3, C('water', 1)); c.rect(x + 5, y, x + 5, y + 3, C('water', 1))
            if g.random() < .3:
                c.rect(x, y, x + 2, y, C('water', t + 1))
    c.rect(0, 29, c.w - 1, 31, C(P, 3)); c.rect(0, 29, c.w - 1, 29, C(P, 5)); c.rect(0, 31, c.w - 1, 31, C(P, 1))


def pipe(c, x0, x1, y):
    """Copper on the wall, held every three paces; it has dripped green at one joint."""
    for k, t in enumerate((3, 4, 2, 1)):
        c.rect(x0, y + k, x1, y + k, C(CU, t))
    c.shade((grid_of(c)[0] > y + 3) & (grid_of(c)[0] < y + 6) & (grid_of(c)[1] >= x0) & (grid_of(c)[1] <= x1 + 2), -1)
    for x in range(x0 + 14, x1 - 8, 37):
        c.rect(x, y - 1, x + 2, y + 4, C(CU, 2)); c.rect(x, y - 1, x, y + 4, C(CU, 4)); c.rect(x + 2, y, x + 2, y + 4, C(CU, 1))


def bath_floor(c, worn):
    """Pale stone laid slantwise, a small blue key at each crossing; a tiled band along the walls and another round the pool. Where people climb out it is wet."""
    yy, xx = grid_of(c)
    mid = c.w // 2
    g = rng(23)
    p, q = xx - mid + yy - 8, xx - mid - yy + 8
    n = 32
    slab = (p // n) * 31 + (q // n)
    tone = {int(k): int(g.choice([0, 0, 0, 0, -1])) for k in np.unique(slab)}
    lay = np.vectorize(lambda k: tone[int(k)])(slab)
    c.fill(yy >= 0, P, 4); c.fill(lay < 0, 'pale', 4)
    c.fill(yy >= 0, 'ash', 5); c.fill(lay < 0, 'ash', 4)
    a, b = p % n, q % n
    c.shade((a == 0) | (b == 0), -1)
    c.shade(((a == 1) | (b == n - 1)) & (noise(c.h, c.w, 17, 9) > .52) & (lay == 0), 0)
    for _ in range(26):                                                       # a vein in the stone, slantwise like the slabs
        x, y, long = int(g.integers(8, c.w - 20)), int(g.integers(6, c.h - 14)), int(g.integers(5, 13))
        for i in range(long):
            if i % 5 != 3:
                rooms.nudge(c, x + i, y + i // 2, -1)
    u, v = (a + n // 2) % n - n // 2, (b + n // 2) % n - n // 2
    dx, dy = np.abs((u + v) / 2), np.abs((u - v) / 2)
    key_ = np.maximum(dx, dy) <= 2.5
    c.fill(key_, 'woad', 3); c.fill(key_ & (np.maximum(dx, dy) <= 1.5), 'woad', 2); c.fill(key_ & (dy <= 2.5) & (((u - v) / 2) > 1.6), 'woad', 1)
    if worn is not None:
        c.shade((worn + (noise(c.h, c.w, 26, 24, 8) - .5) * .7 > 1.0) & (c.c == C('ash', 4)), 1)
    edge = depth(c, 0, 0, c.w - 1, c.h - 1, 32)
    k = np.floor(edge).astype(int)
    along = np.where((yy < 32) & (np.minimum(xx, c.w - 1 - xx) < 32) | (yy > c.h - 33) & (np.minimum(xx, c.w - 1 - xx) < 32), xx, np.where((xx < 12) | (xx > c.w - 13), yy, xx))
    frieze(c, (k >= 4) & (k < 10), along, k - 4)
    c.fill((k == 10) | (k == 3), 'ash', 3)
    x0, y0 = (POOL[0] - 2) * 16, (POOL[1] - 2) * 16
    out = -depth(c, x0, y0, x0 + POOL[2] * 16 - 1, y0 + POOL[3] * 16 - 1, 24)
    wet = (out > 0) & (out < 4 + (noise(c.h, c.w, 21, 31, 5) - .5) * 9)
    for x, y, dx, dy, n in ((76, 58, -5, 1, 5), (214, 88, -4, 4, 5)):        # bare feet, to the warm bench and to the towels
        for i in range(n):
            a, b_ = x + dx * i + (i % 2) * (dy != 1), y + dy * i + (i % 2) * 3 * (dy == 1)
            wet |= (np.abs(xx - a) <= 1) & (np.abs(yy - b_) <= (dy != 1)) | (xx == a) & (yy == b_)
    c.shade(wet & (c.c // 8 == RAMP['ash']), -1)


def bath_shell():
    """Eight walls seen from inside: the back three stand up, the others are only their tops."""
    w, h, out = BATHS
    c = Cel(w * 16, h * 16 + 16)
    yy, xx = grid_of(c)
    inner, deep, cut = (w - 4) * 16, (h - 4) * 16, 32
    x1, y1 = 32 + inner - 1, 48 + deep - 1
    ground = Cel(inner, deep)
    gy, gx = grid_of(ground)
    worn_ = np.zeros((deep, inner))
    for a, b in ((4, 6), (18, 6), (11, 9), (6, 9), (16, 9)):
        ax, ay, bx, by = (out - 1.5) * 16, deep, (a - 1.5) * 16, (b - 1.5) * 16
        k = np.clip(((gx - ax) * (bx - ax) + (gy - ay) * (by - ay)) / ((bx - ax) ** 2 + (by - ay) ** 2), 0, 1)
        worn_ = np.maximum(worn_, 1 - np.hypot(gx - ax - k * (bx - ax), gy - ay - k * (by - ay)) / 34)
    bath_floor(ground, worn_)
    c.put(ground, 32, 48)
    floor_ = depth(c, 32, 48, x1, y1, cut) >= 0
    c.c = np.where(floor_, c.c, -1)
    face = Cel(inner, 32)
    bath_wall(face)
    pipe(face, 88, inner - 89, 22)
    walls = np.zeros((c.h, c.w), bool)
    for x in range(inner):                                                    # the two that stand slantwise: the same wall, each upright of it lower than the last
        a = min(x, inner - 1 - x)
        top_ = 16 + max(0, cut - a)
        by = -1 if x < cut else 0
        for y in range(32):
            c.dot(32 + x, top_ + y, int(shift(face.c[y, x], by)))
        walls[top_:top_ + 32, 32 + x] = True
    for x in (32 + cut, x1 - cut):                                            # the corner between two of them
        c.rect(x, 21, x, 46, C(P, 2 if x < 100 else 5))
        for y in range(27, 45):
            c.dot(x, y, C('water', 1 if x < 100 else 4))
    c.shade(floor_ & move(walls, 0, 3) & ~walls, -1); c.shade(floor_ & move(walls, 2, 1) & ~walls & (xx < 100), -1)
    room = floor_ | walls
    far = np.full((c.h, c.w), 99.)
    for dy in range(-9, 10):
        for dx in range(-9, 10):
            far = np.minimum(far, np.where(move(room, dx, dy), np.hypot(dx, dy), 99))
    rag = (noise(c.h, c.w, 7, 5) - .5) * 3
    d = np.ceil(far).astype(int)
    m = ~room & (far + np.where(far > 4, rag, 0) < 8.6)
    c.fill(m, S, np.array((4, 4, 3, 3, 2, 2, 1, 1, 0, 0, 0))[np.clip(d, 0, 10)])
    away = (yy < 60) | (xx < 60)                                              # their edges on the room look away from the light
    c.shade(m & away, -1)
    slant = (np.minimum(xx, c.w - 1 - xx) < 58) & ((yy < 78) | (yy > c.h - 58))
    s = np.where(slant, np.where((xx < c.w // 2) == (yy < c.h // 2), xx - yy, xx + yy), np.where((yy < 20) | (yy > c.h - 26), xx, yy))
    c.shade(m & (s % 15 == 4) & (d < 7), -1)
    c.put(rooms.threshold(S), out * 16 - 9, (h - 1) * 16 - 1)
    return c, {'foot': [w * 8, h * 16 + 15], 'room': [w, h], 'look': 'baths'}


KHATAM = ['....W....', '.WWWWWWW.', '.WWWWWWW.', '.WWWWWWW.', 'WWWWWWWWW', '.WWWWWWW.', '.WWWWWWW.', '.WWWWWWW.', '....W....']
KHATAM_SMALL = ['...W...', '.WWWWW.', '.WWWWW.', 'WWWWWWW', '.WWWWW.', '.WWWWW.', '...W...']
STARLET = ['..W..', '.WWW.', 'WWWWW', '.WWW.', '..W..']


def eight_star(c, cx, cy, r):
    """Two squares, one turned on the other."""
    yy, xx = grid_of(c)
    dx, dy = np.abs(xx - cx), np.abs(yy - cy)
    return (np.maximum(dx, dy) <= r) | (dx + dy <= r * 1.42)


BOWLS = ((34, 40), (112, 58), (97, 31))                                       # the candles afloat, each in its copper bowl


def pool(frame, frames=8):
    """The whole pool: a marble lip with a line of tiles in it, two steps down, a star at the bottom that the water never leaves quite still.
    Four rows of the light's own stars lie on it, fallen through the dome."""
    c = Cel(POOL[2] * 16 + 2, POOL[3] * 16 + 6)
    yy, xx = grid_of(c)
    x0, x1, y0, y1 = 2, c.w - 3, 2, c.h - 7
    turn = 2 * np.pi * frame / frames
    lip = depth(c, x0, y0, x1, y1, 24)
    R = lip >= 0
    side = (move(R, 0, 4) | move(R, 0, 2)) & ~R
    c.fill(side, P, 2); c.fill(side & move(R, 0, 1), P, 1); c.fill(side & (xx > c.w * .7), P, 1)
    c.fill(R, P, 4); c.fill(R & ~move(R, 1, 1), P, 5); c.fill(R & (lip > 6.6), P, 3)
    along = np.where((lip < 9) & (np.abs(yy - (y0 + y1) / 2) < 26), yy, xx)
    band = (lip >= 3) & (lip < 6)
    c.fill(band, 'woad', 2); c.fill(band & (along % 4 < 2), 'water', 4); c.fill(band & (along % 4 < 2) & (lip >= 5), 'water', 3)
    for k in range(14, c.w, 19):                                              # its joints
        c.shade(R & (lip < 3) & (xx == k), -1)
    inside = lip >= 8
    water = inside & move(inside, 0, 11)
    wall_ = inside & ~water                                                   # down to the water: small tiles, darker as they go
    c.fill(wall_, 'water', 3); c.fill(wall_ & ~move(inside, 0, 2), 'water', 4)
    c.fill(wall_ & move(inside, 0, 8), 'water', 2)
    c.shade(wall_ & ((yy - 10) % 4 == 3), -1); c.shade(wall_ & ((xx + (yy // 4 % 2) * 3) % 6 == 0) & ((yy - 10) % 4 != 3), -1)
    c.fill(inside & ~move(inside, 0, 1), P, 1)
    # ---- what lies under the water: it wavers
    wave = np.round(1.25 * np.sin(yy * .47 + turn)).astype(int)
    wx = xx + wave
    d2 = np.minimum(np.minimum(wx - 10, c.w - 11 - wx), np.minimum(yy - 21, y1 - 8 - yy))
    d2 = np.minimum(d2, (np.minimum(wx - 10, c.w - 11 - wx) + np.minimum(yy - 21, y1 - 8 - yy) - 18) / 1.414)
    c.fill(water, 'water', 4); c.fill(water & (d2 >= 6), 'water', 3); c.fill(water & (d2 >= 13), 'water', 2)
    for lo in (6, 13):                                                        # the edge of each step, and its riser on the far side
        c.fill(water & (d2 >= lo) & (d2 < lo + 1), 'water', 5 if lo == 6 else 4)
        c.fill(water & (d2 >= lo + 1) & (d2 < lo + 4) & (yy < 40), 'water', 2 if lo == 6 else 1)
    cx, cy = c.w // 2, 21 + (y1 - 8 - 21) // 2 + 2
    w = Cel(c.w, c.h)
    for x, r in ((cx, 11), (cx - 32, 5), (cx + 32, 5)):
        for k, (ramp, t) in ((0, ('water', 5)), (1, ('woad', 1)), (3, ('woad', 2)), (5, ('water', 4)), (6, ('woad', 1)), (8, ('water', 5))):
            if r - k > 0:
                w.fill(eight_star(w, x, cy, r - k), ramp, t)
    w.fill((np.abs(yy - cy) < 1) & (np.abs(xx - cx) > 17) & (np.abs(xx - cx) < 25), 'water', 4)
    sunk = np.take_along_axis(w.c, np.clip(wx, 0, c.w - 1), 1)
    c.c = np.where(water & (sunk >= 0) & (d2 >= 13), sunk, c.c)
    # ---- what lies on it
    shade = water & (~move(water, 3, 0) | ~move(water, 0, 3) | ~move(water, 2, 2))
    c.shade(shade, -1)
    a, b = noise(c.h, c.w, 13, 301, 3.4), noise(c.h, c.w, 13, 302, 3.4)
    swell = (a - .5) * np.cos(turn) + (b - .5) * np.sin(turn)
    gleam = tidy((swell > .235).astype(int), water, 2) > 0
    c.shade(water & gleam & ~shade, 1)
    for k, (x, y) in enumerate(((52, 30), (84, 26), (116, 36), (60, 52), (90, 60), (124, 48), (22, 52))):
        dx = int(np.round(1.2 * np.sin(y * .47 + turn)))
        c.map(x + dx, y, (KHATAM_SMALL, STARLET)[k % 2], {'W': C(P, 5)})
    # by night the lamps on it keep it blue
    c.glow = np.where(water, np.where(c.c // 8 == RAMP['water'], C('water', 0) + np.clip(c.c % 8 - 1, 0, 3), np.where(c.c // 8 == RAMP[P], C('water', 3), C('water', 0))), c.glow)
    flames = []
    for k, (x, y) in enumerate(BOWLS):
        bob = int(np.round(.7 * np.sin(turn + k * 2.1)))
        for i, (n, t) in enumerate(((7, 2), (5, 2), (5, 1), (3, 2), (3, 1))):  # the flame, lying broken in the water
            s = int(np.round(1.4 * np.sin(turn + i * 1.3 + k)))
            z = y + 5 + i * 2 + bob
            for q in range(n):
                px = x - n // 2 + q + s
                if 0 <= z < c.h and water[z, px]:
                    c.dot(px, z, C('straw', 3 if i < 2 else 2)); c.glow[z, px] = C('flame', t)
        c.map(x - 5, y + bob, ['.4444443321.', '433222221110', '.3322211110.', '...221110...'], {q: C(CU, int(q)) for q in '01234'})
        flames.append(candle(c, x, y + bob, 4, frame + k))
    ink(c)
    return c, flames


def parts(c, rows):
    """The rows `rows` of a picture as a piece of its own, an empty one over and under them."""
    out = Cel(c.w, rows[1] - rows[0] + 3)
    for a, b in ((out.c, c.c), (out.glow, c.glow)):
        a[1:-1] = b[rows[0]:rows[1] + 1]
    return out


def pool_pieces():
    """Its far lip and the wall under it, still; and the rest, that moves: whoever sits on the lip has their feet between the two."""
    whole = [pool(i) for i in range(8)]
    split = 21
    far = parts(whole[0][0], (1, split - 1))
    near = [parts(c, (split, c.h - 2)) for c, _ in whole]
    flames = whole[0][1]
    return {'pool_far': (far, {'foot': [far.w // 2, far.h - 1], 'cells': [POOL[2], 1]}),
            'pool': (near, {'foot': [near[0].w // 2, near[0].h - 1], 'cells': [POOL[2], POOL[3] - 1], 'fps': 4, 'flame': [flames[0][0], flames[0][1] - split + 1], 'flame2': [flames[1][0], flames[1][1] - split + 1], 'steam': [60, 8]})}


def boiler(frame):
    """Beaten out of one sheet, banded with brass, mended once: it heats the pool, the bench and the basins, and it sings before anybody is up."""
    c, yy, xx, cx, y1 = piece(3, 1, 40)
    mid = 24.5
    for y in range(1, 13):                                                    # the flue
        for x, t in zip(range(21, 29), (2, 4, 4, 3, 3, 2, 2, 1)):
            c.dot(x, y, C(CU, t))
    c.rect(19, 8, 30, 10, C('gilt', 2)); c.rect(19, 8, 26, 8, C('gilt', 3)); c.rect(19, 10, 30, 10, C('gilt', 0)); c.rect(28, 8, 30, 10, C('gilt', 1))
    half = np.where(yy < 22, 17.6 * np.sqrt(np.clip(1 - ((22 - yy) / 11) ** 2, 0, 1)), 17.6 - np.clip(yy - 33, 0, 9) * .7)
    body = (np.abs(xx - mid) <= half) & (yy >= 11) & (yy <= 38)
    q = (xx - mid) / np.maximum(half, 1)
    c.fill(body, CU, np.select([q < -.84, q < -.6, q < -.42, q < -.3, q < .1, q < .56], [2, 3, 4, 4, 3, 2], 1))
    c.fill(body & (q > -.42) & (q < -.3) & (yy > 15) & (yy < 31), CU, 5); c.shade(body & (yy < 14), -1)
    for y in (20, 33):                                                        # two bands of brass and their rivets
        band = body & (yy >= y) & (yy <= y + 2)
        c.fill(band, 'gilt', np.select([q < -.6, q < -.25, q < .3], [2, 3, 2], 1)); c.fill(band & (yy == y + 2), 'gilt', np.where(q < 0, 1, 0))
        for x in range(9, 42, 5):
            c.dot(x, y + 1, C('gilt', 4 if x < 22 else 2)); c.dot(x + 1, y + 1, C('gilt', 0))
    c.rect(29, 25, 36, 30, C(CU, 1)); c.rect(29, 25, 35, 29, C(CU, 3)); c.rect(29, 25, 35, 25, C(CU, 4))
    for x, y in ((30, 26), (34, 26), (30, 28), (34, 28)):
        c.dot(x, y, C(CU, 1))
    y = y1 - 24                                                               # out to the wall's pipe, a flange either side
    for x0, x1 in ((2, 8), (41, 47)):
        for k, t in enumerate((3, 4, 2, 1)):
            c.rect(x0, y + k, x1, y + k, C(CU, t))
        a = x0 + (3 if x0 < 20 else 2); c.rect(a, y - 1, a + 1, y + 4, C('gilt', 2)); c.rect(a, y - 1, a, y + 3, C('gilt', 3)); c.dot(a + 1, y + 4, C('gilt', 0))
    # ---- the oven it stands on, glazed white, one course of blue
    c.rect(3, 40, 46, y1, C(P, 3)); c.rect(3, 40, 4, y1, C(P, 4)); c.rect(44, 40, 46, y1, C(P, 2))
    for j, y in enumerate(range(44, y1, 4)):
        c.rect(3, y, 46, y, C(P, 2))
        for x in range(8 + j % 2 * 5, 46, 10):
            c.rect(x, y + 1, x, min(y1, y + 3), C(P, 2))
    c.rect(3, 41, 46, 42, C('woad', 2))
    for x in range(4, 46, 4):
        c.rect(x, 41, x + 1, 42, C('water', 4))
    c.rect(2, 37, 47, 39, C(P, 4)); c.rect(2, 37, 47, 37, C(P, 5)); c.rect(2, 39, 47, 39, C(P, 2)); c.rect(2, 40, 47, 40, C(P, 1)); c.rect(3, y1, 46, y1, C(P, 1))
    way = (np.abs(xx - mid) <= 8.5) & (yy <= y1) & (yy >= 45) & ((yy > 49) | (np.hypot((xx - mid) / 8.5, (yy - 50) / 5.6) <= 1))
    c.fill(grow(grow(way)) & (yy <= y1), 'blackiron', 2); c.fill(grow(grow(way)) & ~move(grow(grow(way)), 1, 1) & (yy <= y1), 'blackiron', 4)
    c.fill(way, 'ink', 0)
    glow = np.hypot((xx - mid) / 9, (yy - y1) / 9)
    for lim, t in ((1.0, 0), (.8, 1), (.56, 2)):
        m = way & (glow < lim)
        c.fill(m, 'ember', t); c.glow = np.where(m, C('ember', t), c.glow)
    coals(c, 17, 32, y1 - 3, y1, frame, 7)
    fire(c, 24, y1 - 1, frame, .68)
    c.fill(way & ((xx < 17) | (xx > 32)) & (yy > 48), 'ink', 0)
    c.rect(35, 46, 42, y1, C('blackiron', 2)); c.rect(35, 46, 42, 46, C('blackiron', 4)); c.rect(35, 46, 35, y1, C('blackiron', 3)); c.rect(42, 47, 42, y1, C('blackiron', 0)); c.rect(35, 50, 42, 50, C('blackiron', 1))   # its door, never shut
    for x, y in ((37, 48), (40, 48), (37, 53), (40, 53)):
        c.dot(x, y, C('blackiron', 4))
    return c


def basin(frame, right=False):
    """Marble, worn into a hollow by four hundred elbows, under a tap that has never quite been shut. This one is hot. So is the other."""
    c, yy, xx, cx, y1 = piece(2, 1, 12)
    d = depth(c, 3, 10, 30, 19, 4)
    under = (yy > 15) & (yy <= y1 - 3) & (np.abs(xx - 16.5) <= 13.5 - np.clip(yy - 17, 0, 99) ** 1.5 * .33)
    q = (xx - 16.5) / 13
    c.fill(under, P, np.select([q < -.6, q < -.1, q < .5], [4, 3, 3], 2)); c.shade(under & (np.abs(xx - 16.5).astype(int) % 5 == 2), -1); c.fill(under & move(d >= 0, 0, 1) & (yy > 18), P, 1)
    c.rect(12, y1 - 4, 21, y1 - 2, C(P, 3)); c.rect(12, y1 - 4, 13, y1 - 2, C(P, 4)); c.rect(20, y1 - 4, 21, y1 - 2, C(P, 1)); c.rect(12, y1 - 4, 21, y1 - 4, C(P, 1))
    c.rect(9, y1 - 1, 24, y1, C(P, 3)); c.rect(9, y1 - 1, 24, y1 - 1, C(P, 5)); c.rect(9, y1, 24, y1, C(P, 1))
    lip = d >= 0
    c.fill(lip, P, 4); c.fill(lip & ~move(lip, 1, 1), P, 5); c.fill(lip & ~move(lip, -1, -1), P, 3)
    hole = d >= 2
    c.fill(hole, P, 2); water = hole & move(hole, 0, 1)
    c.fill(water, 'water', 3); c.fill(water & ~move(water, 0, 1), 'water', 1); c.fill(water & move(~water, -4, 0), 'water', 4)
    r = (frame % 4) / 4                                                       # the ring under the thread, going out
    ring = np.hypot((xx - 16.5) / 2.2, yy - 15)
    c.fill(water & (np.abs(ring - 1 - r * 3.2) < .55), 'water', 5 if r < .6 else 4)
    for k, t in enumerate((4, 3, 1)):                                         # the tap, down from the pipe
        c.rect(15 + k, 6, 15 + k, 9, C(CU, t))
    c.rect(13, 6, 20, 7, C('gilt', 2)); c.rect(13, 6, 17, 6, C('gilt', 3)); c.rect(13, 7, 20, 7, C('gilt', 1)); c.map(15, 9, ['432', '421'], {q: C(CU, int(q)) for q in '1234'})
    for y in range(11, 16):
        c.dot(16, y, C('water', 5 if (y - frame) % 4 else 4)); c.dot(17, y, C('water', 3))
    if right:                                                                 # a towel over the edge
        t = (xx >= 22) & (xx <= 28) & (yy >= 13 - (xx - 22) // 5) & (yy <= 24 - (xx == 22))
        c.fill(t, P, 4); c.fill(t & (xx == 22), P, 5); c.fill(t & (xx >= 27), P, 2); c.fill(t & (np.isin(yy, (20, 22))), 'woad', 2); c.fill(t & (yy == 18), P, 3)
    else:                                                                     # a brass bowl, and the soap
        lay(c, lambda n: n.map(5, 8, ['.34443.', '3222221', '.33221.', '..221..'], {q: C('gilt', int(q)) for q in '1234'}), line=('gilt', 0))
        lay(c, lambda n: n.map(24, 11, ['.443.', '43332', '.222.'], {q: C('khaki', int(q) + 1) for q in '234'}), line=('khaki', 1))
    return c


def window_dome():
    """High and pointed, a lattice in it: the light comes in, the street does not."""
    c = Cel(20, 34)
    yy, xx = grid_of(c)
    def arch(half, top_, foot):
        return (np.abs(xx - 9.5) <= half) & (yy <= foot) & (yy >= top_) & (np.abs(xx - 9.5) <= (yy - top_ + .7) * 1.05 + (yy > top_ + 2) * 1.4)
    out, mid, glass = arch(8.5, 2, 21), arch(7, 4, 20), arch(5.5, 6, 19)
    c.fill(out, P, 5); c.fill(out & ~move(out, -1, 0), P, 2); c.fill(out & (yy >= 20), P, 3)
    c.fill(mid, 'woad', 2); c.fill(mid & ~move(mid, 1, 1), 'woad', 1)
    day = np.select([yy + xx * .5 < 15, yy + xx * .5 < 20], [C('ice', 5), C('ice', 4)], C('ice', 3))
    c.c = np.where(glass, day, c.c); c.glow = np.where(glass, np.where(yy + xx * .5 < 14, C('blue', 1), C('blue', 0)), c.glow)
    bars_ = glass & (((xx + yy) % 5 == 0) | ((xx - yy + 1) % 5 == 0))
    c.fill(bars_, 'woad', 1)
    c.rect(1, 21, 18, 22, C(P, 4)); c.rect(1, 21, 18, 21, C(P, 5)); c.rect(1, 22, 18, 22, C(P, 1))
    c, facts = hang(c, 1)
    return c, {**facts, 'panes': [6, 8, 12, 14]}


def robes():
    """Five hooks, four robes, still damp."""
    c = Cel(50, 34)
    yy, xx = grid_of(c)
    c.rect(2, 7, 47, 9, C('oak', 3)); c.rect(2, 7, 47, 7, C('oak', 5)); c.rect(2, 9, 47, 9, C('oak', 1))
    def robe(n, x, ramp, t, stripe, long):
        m = (yy >= 11) & (yy <= 11 + long - ((xx - x) % 3 == 1)) & (np.abs(xx - x) <= np.minimum(1 + (yy - 11) * .8, 3.6))
        n.fill(m, ramp, t); n.fill(m & (xx <= x - 3), ramp, t + 1); n.fill(m & (xx == x) & (yy > 15), ramp, t - 1); n.fill(m & (xx >= x + 2), ramp, t - 1); n.fill(m & (xx == x + 1) & (yy > 20), ramp, t + 1)
        if stripe:
            n.fill(m & np.isin(yy, (9 + long, 6 + long)), *stripe)
        n.rect(x, 9, x, 11, C('gilt', 3))
    for x, *look in ((6, P, 4, ('woad', 2), 17), (15, 'water', 2, (P, 4), 15), (34, P, 4, ('madder', 2), 16), (43, 'madder', 2, (P, 3), 17)):
        lay(c, lambda n: robe(n, x, *look))
    c.map(24, 9, ['.g.', '.g.', '.gG', '.GG'], {'g': C('gilt', 3), 'G': C('gilt', 1)})
    lay(c, lambda n: n.map(22, 14, ['WWWWWWW', 'WbWbbWw', 'wwwwwww'], {'W': C(P, 5), 'w': C(P, 2), 'b': C('soot', 2)}), line=(P, 1))   # a card on the empty one
    return hang(c, 3)


def slate_days():
    """The bookings, in chalk: a tune, the same tune, and a day with nothing on it, underlined twice."""
    c = Cel(18, 34)
    c.rect(2, 6, 15, 20, C('oak', 3)); c.rect(2, 6, 15, 6, C('oak', 5)); c.rect(2, 6, 2, 20, C('oak', 4)); c.rect(15, 7, 15, 20, C('oak', 1)); c.rect(3, 20, 15, 20, C('oak', 1))
    c.rect(4, 8, 13, 18, C('tar', 1)); c.rect(4, 8, 13, 8, C('tar', 0))
    chalk = {'w': C(P, 4), 'v': C('tar', 4)}
    for y in (9, 13):
        c.map(5, y, ['.w..w...', '.w.ww.vv', 'ww......'], chalk)
    c.rect(6, 16, 12, 16, C(P, 4)); c.rect(5, 18, 11, 18, C(P, 4))
    c.rect(8, 4, 8, 6, C('blackiron', 2)); c.dot(8, 3, C('blackiron', 3))
    return hang(c, 1)


def linen(c, x, y, w, looks):
    """Towels folded in a pile, its foot on row `y`, the lowest first: two rows each, a stripe on some."""
    for i, look in enumerate(looks):
        ramp, t = {'w': (P, 4), 'b': ('woad', 2), 't': ('water', 3), 'm': ('madder', 2)}[look]
        z = y - i * 3
        c.rect(x, z - 2, x + w - 1, z, C(ramp, t)); c.rect(x, z - 2, x + w - 1, z - 2, C(ramp, t + 1)); c.rect(x, z, x + w - 1, z, C(ramp, t - 2 if look == 'w' else t - 1)); c.rect(x + w - 1, z - 1, x + w - 1, z, C(ramp, t - 2 if look == 'w' else t - 1))
        if look == 'w':
            c.rect(x + 2, z - 1, x + 3, z - 1, C('woad', 3))


def towels():
    """The towels, folded by somebody who has never once looked at what he dries."""
    c, yy, xx, cx, y1 = piece(2, 1, 24)
    c.rect(2, 3, 31, y1, C('oak', 3)); c.rect(4, 6, 29, y1 - 3, C('oak', 0))
    c.rect(2, 3, 3, y1, C('oak', 4)); c.rect(2, 3, 2, y1, C('oak', 5)); c.rect(30, 3, 31, y1, C('oak', 2)); c.rect(31, 3, 31, y1, C('oak', 1))
    rows_ = (16, 27, y1 - 4)
    for y, piles in zip(rows_, (('wbw', 'www', 'twt'), ('ttt', 'wbw', 'www'), ('www', 'bbw', 'wm'))):
        for x, looks in zip((5, 13, 21), piles):
            linen(c, x, y, 8, looks)
        c.rect(4, y + 1, 29, y + 2, C('oak', 3)); c.rect(4, y + 1, 29, y + 1, C('oak', 5)); c.rect(4, y + 3, 29, y + 3, C('oak', 0) if y < y1 - 5 else C('oak', 2))
    c.rect(1, 1, 32, 4, C('oak', 4)); c.rect(1, 1, 32, 1, C('oak', 5)); c.rect(1, 4, 32, 4, C('oak', 1)); c.rect(2, 5, 31, 5, C('oak', 0))
    c.rect(2, y1 - 1, 31, y1, C('oak', 2)); c.rect(2, y1, 31, y1, C('oak', 0))
    return stand(c, 2, 1)


def bench_warm(frame):
    """Marble with a fire under it, for the backs of people who have carried things."""
    c, yy, xx, cx, y1 = piece(3, 1, 4)
    c.rect(2, 2, 47, 10, C(P, 4)); c.rect(2, 2, 47, 2, C(P, 5)); c.rect(2, 2, 2, 10, C(P, 5)); c.rect(2, 9, 47, 9, C(P, 5)); c.rect(2, 10, 47, 11, C(P, 2)); c.rect(47, 3, 47, 11, C(P, 2))
    for x in (17, 33):
        c.rect(x, 3, x, 9, C(P, 3))
    c.rect(20, 5, 29, 5, C(P, 3)); c.rect(36, 6, 41, 6, C(P, 3))
    c.rect(3, 12, 46, y1, C('water', 2)); c.rect(3, 12, 46, 12, C('water', 0)); c.rect(3, 13, 46, 13, C('water', 3)); c.rect(45, 13, 46, y1, C('water', 1)); c.rect(3, y1, 46, y1, C('water', 0))
    for x in range(6, 46, 5):
        c.rect(x, 13, x, y1, C('water', 1))
    for x in (11, 24, 37):                                                    # the three mouths of its flue
        m = (np.abs(xx - x) <= 3) & (yy <= y1) & (yy >= 14) & ((yy > 15) | (np.abs(xx - x) <= 2))
        c.fill(grow(m) & (yy <= y1), P, 3); c.fill(m, 'ember', 0)
        for lo, ramp, t in ((16, 'ember', 1), (17 + (frame + x) % 2, 'ember', 3)):
            k = m & (yy >= lo); c.fill(k, ramp, t); c.glow = np.where(k, C(ramp, t), c.glow)
        n = (x * 7 + frame) % 4 - 1
        for i in (n, n - 3):
            if abs(i) <= 2:
                c.dot(x + i, y1, C('flame', 2)); c.glow[y1, x + i] = C('flame', 2)
    linen(c, 4, 8, 9, 'wb')
    return c


def lemon_tree():
    """In a glazed tub, by the heat. One lemon."""
    from furniture_garden import _crown
    c, yy, xx, cx, y1 = piece(1, 1, 34, 8)
    rod(c, [(cx, y1 - 13), (cx - 1, 26), (cx + 1, 18)], 1.0, OAK, 3)
    for x, y, r, seed in ((cx - 5, 20, 7.5, 41), (cx + 6, 17, 7.5, 43), (cx, 10, 9.0, 47)):
        _crown(c, x, y, r, seed, .9)
    for x, y in ((cx - 7, 13), (cx + 4, 5), (cx + 9, 14)):                    # it is in flower as well, to be on the safe side
        c.map(x, y, ['.w.', 'wgw', '.w.'], {'w': C(P, 5), 'g': C('straw', 3)})
    c.map(cx - 3, 18, ['..g..', '.543.', '55433', '54433', '.332.', '..2..'], {**{q: C('straw', int(q) - 1) for q in '2345'}, 'g': C('leaf', 1)})
    pot = (yy >= y1 - 13) & (yy <= y1) & (np.abs(xx - cx + .5) <= 8.6 - np.clip(yy - y1 + 9, 0, 99) * .22)
    q = (xx - cx + .5) / 8.6
    c.fill(pot, P, np.select([q < -.7, q < .1, q < .6], [5, 4, 3], 2))
    band = pot & (yy >= y1 - 8) & (yy <= y1 - 3)
    c.fill(band, 'woad', np.where(q < .3, 2, 1)); k = (xx - cx + 30) % 6
    c.fill(band & (np.abs(k - 3) + np.abs(yy - y1 + 5.5) < 2.6), P, np.where(q < .3, 5, 3)); c.fill(pot & (yy == y1), P, 1)
    c.rect(cx - 10, y1 - 14, cx + 9, y1 - 12, C(P, 4)); c.rect(cx - 10, y1 - 14, cx + 6, y1 - 14, C(P, 5)); c.rect(cx - 10, y1 - 12, cx + 9, y1 - 12, C(P, 1)); c.rect(cx + 7, y1 - 14, cx + 9, y1 - 13, C(P, 2)); c.rect(cx - 7, y1 - 14, cx + 6, y1 - 14, C('soil', 1))
    return stand(c, 1, 1)


CLOG = ['.443......', '43k433....', '4333344332', '3333333321', '22222222..', '.11...11..']


def clogs():
    """Six pairs, on their rack by the door. There are never six people in."""
    c, yy, xx, cx, y1 = piece(3, 1, 8)
    for x in (3, 45):
        leg(c, x, 6, y1, 2, 'oak', 2)
    for y in (11, 21):
        c.rect(2, y, 47, y + 2, C('oak', 3)); c.rect(2, y, 47, y, C('oak', 5)); c.rect(2, y + 2, 47, y + 2, C('oak', 1)); worn(c, 2, 47, y, 40 + y, 7)
    for i in range(6):
        x, y = 4 + i % 3 * 15, (11, 21)[i // 3]
        ramp = 'woad' if i == 5 else ('hide', 'tan', 'hide', 'boot', 'hide')[i]
        tone_ = {q: C(ramp, int(q) - (ramp in ('tan', 'boot')) - (ramp == 'woad')) for q in '1234'}
        for dx, dy in ((3, -2), (0, 0)):
            lay(c, lambda n: n.map(x + dx, y - 5 + dy, CLOG, {**tone_, 'k': C('cocoa', 0)}), line=(ramp, 0))
    return stand(c, 3, 1)


def counter_linen():
    """Where one is handed a towel by a man with his eyes shut. A bell, for those who creep in."""
    c, yy, xx, cx, y1 = piece(2, 1, 12)
    slats(c, 3, 17, 30, y1 - 1, 77, 'oak', 3, (5, 7)); c.rect(3, 17, 30, 18, C('oak', 1)); c.rect(3, y1 - 1, 30, y1, C('oak', 1)); c.rect(3, y1, 30, y1, C('oak', 0))
    c.rect(2, 10, 31, 14, C(P, 4)); c.rect(2, 10, 31, 10, C(P, 5)); c.rect(2, 14, 31, 14, C(P, 5)); c.rect(2, 15, 31, 16, C(P, 2)); c.rect(12, 12, 19, 12, C(P, 3))
    linen(c, 4, 12, 9, 'wbww'); linen(c, 14, 13, 8, 'tw')
    c.map(24, 8, ['...g...', '..ggG..', '.gYgGG.', '.ggGGG.', 'GGGGGGo'], {'g': C('gilt', 3), 'Y': C('gilt', 4), 'G': C('gilt', 2), 'o': C('gilt', 0)})
    return stand(c, 2, 1)


def lantern_star(frame):
    """Brass, pierced with stars by somebody patient."""
    c, yy, xx, cx, y1 = piece(1, 1, 12)
    q = (xx - 8.5) / 6.5
    body = (yy >= 11) & (yy <= y1 - 3) & (np.abs(xx - 8.5) <= 5.6 - np.abs(yy - 17) * .22)
    c.fill(body, 'gilt', np.select([q < -.5, q < .1, q < .5], [3, 2, 2], 1))
    for x, y in ((5, 14), (8, 13), (11, 14), (6, 18), (10, 18), (8, 16), (5, 21), (8, 21), (11, 21)):
        c.dot(x, y, C('flame', 3)); c.glow[y, x] = C('flame', 3 + (frame + x + y) % 2); c.dot(x + 1, y, C('flame', 2)); c.glow[y, x + 1] = C('flame', 2)
    cap = (yy >= 5) & (yy <= 11) & (np.abs(xx - 8.5) <= (yy - 4) * .95)
    c.fill(cap, 'gilt', np.select([q < -.2, q < .3], [3, 2], 1)); c.rect(3, 11, 14, 11, C('gilt', 1)); c.map(6, 1, ['.gG.', 'g..G', '.gG.', '.gG.'], {'g': C('gilt', 3), 'G': C('gilt', 1)})
    c.rect(3, y1 - 2, 14, y1, C('gilt', 2)); c.rect(3, y1 - 2, 9, y1 - 2, C('gilt', 3)); c.rect(3, y1, 14, y1, C('gilt', 0))
    return c


def bed_linen():
    """Very straight, under the largest of the towels, made the way one folds the others."""
    c, y1, x1 = bed_frame(8, 4, 'oak')
    pillow(c, 5, 9, x1 - 3, 15, 5)
    c.rect(3, 16, x1 - 1, 19, C(P, 4)); c.rect(3, 19, x1 - 1, 19, C(P, 2)); c.rect(3, 16, 14, 16, C(P, 5))
    yy, _ = grid_of(c)
    blanket(c, 3, 20, x1 - 1, y1 - 6, P, 4, 11, 3, ('woad', 2))
    cover = (c.c // 8 == RAMP[P]) & (yy > 19)
    c.fill(cover & np.isin(yy, (27, 28)), 'water', 2)
    footboard(c, y1, x1, 'oak')
    return stand(c, 1, 2)


def stars_floor(rx, ry, seed):
    """What the dome lets through: its ring of holes round the great one, lying aslant on the floor; the moon's by night."""
    w, d = -(-(rx * 2 + 9) // 16), -(-(ry * 2 + 9) // 16)
    c = Cel(w * 16 + 2, d * 16 + 2)
    cx, cy = c.w // 2, c.h // 2
    def star(x, y, rows_, t):
        c.map(x - len(rows_) // 2, y - len(rows_) // 2, rows_, {'W': (C(P, 5), C('slate', t))})
    for k in range(8):
        a = np.pi * (k + .5) / 4
        star(cx + round(rx * np.cos(a)), cy + round(ry * np.sin(a)), (KHATAM_SMALL, STARLET)[(k + seed) % 2], 3 if (k + seed) % 2 == 0 else 2)
    star(cx, cy, KHATAM, 4)
    ys, xs = np.nonzero(c.a)
    return c, {'foot': [c.w // 2, c.h - 1], 'cells': [w, d], 'flat': True, 'panes': [int(xs.min()), int(ys.min()), int(xs.max() - xs.min() + 1), int(ys.max() - ys.min() + 1)], 'shafts': []}


def mat_slats():
    """Slats of larch, for wet feet."""
    c = Cel(34, 15)
    for y in range(2, 12, 3):
        c.rect(2, y, 31, y + 1, C('oak', 4)); c.rect(2, y + 1, 31, y + 1, C('oak', 3)); worn(c, 2, 31, y, 60 + y, 5)
    for x in (5, 27):
        for y in range(4, 12, 3):
            c.rect(x, y, x + 1, y, C('oak', 1))
        for y in range(2, 12, 3):
            c.dot(x, y, C('blackiron', 2))
    return stand(c, 2, 1, flat=True)


def baths():
    return {
        'baths': bath_shell(), **pool_pieces(), 'boiler': stand([boiler(i) for i in range(6)], 3, 1, flame=[24, 50], burns='hearth', steam=[24, 2]),
        'basin_hot': stand([basin(i) for i in range(4)], 2, 1, fps=6, steam=[16, 12]), 'basin_hot_too': stand([basin(i, True) for i in range(4)], 2, 1, fps=6, steam=[16, 12]),
        'window_dome': window_dome(), 'robes': robes(), 'slate_days': slate_days(), 'towels': towels(), 'bench_warm': stand([bench_warm(i) for i in range(4)], 3, 1, fps=3, burns='fire', flame=[24, 17]),
        'lemon_tree': lemon_tree(), 'clogs': clogs(), 'counter_linen': counter_linen(), 'lantern_star': stand([lantern_star(i) for i in range(4)], 1, 1, fps=4, flame=[8, 17]),
        'bed_linen': bed_linen(), 'covers_linen': bedclothes(bed_linen, 5, 24, 19, 34, (P, 3)), 'mat_slats': mat_slats(),
        'stars_1': stars_floor(27, 14, 0), 'stars_2': stars_floor(24, 13, 1),
    }


def everything():
    return {**baths()}


if __name__ == '__main__':
    pack('indoors_baths', everything())
