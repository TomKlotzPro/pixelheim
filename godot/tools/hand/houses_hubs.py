"""The houses of the five other places, and three huts by the way: `python houses_hubs.py` draws them all again.

Each place builds with what it has. Saltmere, a port: tarred boards lapped like a boat's, scales, seaweed, a hull for a roof.
Blackiron, a mine on burnt rock: dry stone, iron sheets, pit props, soot. Greyhold, a garrison: dressed stone, slate, banners.
Frostgate, a pass: logs under deep snow. The mountain road: Morvax's forge, half in the rock.
"""
from masonry import *

SUNNY.update({'slate': 3.1, 'rust': 3.3, 'tar': 2.4})


def reach(mask, side):
    """How far each pixel of a mask is from its edge on that side ('down', 'up', 'left', 'right'): 1 on the edge, 0 outside."""
    m = {'down': mask[::-1], 'up': mask, 'left': mask.T, 'right': mask.T[::-1]}[side]
    out, run = np.zeros(m.shape, int), np.zeros(m.shape[1], int)
    for y, row in enumerate(m):
        run = np.where(row, run + 1, 0)
        out[y] = run
    return {'down': out[::-1], 'up': out, 'left': out.T, 'right': out[::-1].T}[side]


def done(cel, p, *facts, **more):
    """Nothing below its ground; the one line round it (what was stuck on the edge has its own already); its facts."""
    cel.c[p.y + 1:] = -1
    cel.c = np.where(grow(cel.a & (cel.c != INK)) & ~cel.a, INK, cel.c)
    cel.c[p.y + 1] = np.where(cel.a[p.y], INK, cel.c[p.y + 1])
    return cel, p.facts(*facts, **more)


def eave(cel, x0, x1, y, seed, deep=6):
    """The roof's shade on the wall under row `y`, ragged at its foot."""
    yy, xx = grid_of(cel)
    m = (xx >= x0) & (xx <= x1) & (yy > y)
    cel.shade(m & (yy <= y + deep + 2 * (noise(cel.h, cel.w, 7, seed) > .5)), -1)


def stuck(cel, x, y, rows, key, flip=False):
    """A map with its own dark line round it, for what stands out from a wall."""
    one = Cel(max(map(len, rows)) + 2, len(rows) + 2)
    one.map(1, 1, rows, key, flip); one.outline()
    cel.put(one, x, y)


# ---- doors and lamps: the town's opening, step and hook; what fills them says where one is

CUT = {'o': (INK, C('flame', 3)), 'O': (C('ink', 1), C('flame', 2))}
HEART = '''
.oo.oo.
oooooOO
ooooooO
.ooooO.
..ooO..
...O...'''.split()
MOON = '''
..oo..
.oo...
oo....
oo....
oooo.o
.ooooO
..OOO.'''.split()
PIKE = '''
..ooo..o
.ooooooO
ooooooO.
.oooooOO
..OOO..O'''.split()
EYE = '''
..aaaa..
.akkkkb.
akhgGgkb
akgGggkb
akGggdkb
akggddkb
.bkkkkb.
..bbbb..'''.split()
SHIP_LAMP = '''
...a...
..a.b..
.aabbb.
aabbbbc
.kGyJk.
akGyJkc
.kGyJk.
aabbbbc
.bbbcc.'''.split()
SHIP_KEY = {'a': C('flame', 3), 'b': C('hair', 2), 'c': C('hair', 1), 'k': C('timber', 0), 'G': (C('plaster', 5), C('flame', 4)),
            'y': (C('plaster', 4), C('flame', 4)), 'J': (C('flame', 3), C('flame', 3))}
DAVY = '''
..a..
.a.c.
.abc.
abbcc
.bcd.
.LLl.
.Lll.
eeffg
.efg.'''.split()
DAVY_KEY = {'a': C('slate', 5), 'b': C('slate', 3), 'c': C('slate', 2), 'd': C('slate', 1), 'e': C('flame', 3), 'f': C('hair', 2), 'g': C('hair', 1),
            'L': (C('flame', 4), C('flame', 4)), 'l': (C('flame', 3), C('flame', 3))}
TURRET = '''
...i...
..iIj..
.iIIjj.
iIIijjj
.kGyYk.
.kyyYk.
.kGyyk.
.kyyYk.
iIijjjj'''.split()
TURRET_KEY = dict(LANTERN_KEY, k=C('stone', 1))
SNOW_LAMP = ['..www..', '.wwwWv.', 'wwwWWvv'] + LANTERN[3:]
SNOW_KEY = dict(LANTERN_KEY, w=C('snow', 5), W=C('snow', 4), v=C('snow', 2))


def hang(cel, x, y, rows, key, left=False):
    """A lamp on its iron hook; `x`, `y`: where the hook leaves the wall. Returns the flame's place."""
    s = -1 if left else 1
    cel.line(x, y, x + 5 * s, y, C('slate', 1)); cel.dot(x, y + 1, C('slate', 1)); cel.dot(x + 5 * s, y + 1, C('slate', 1))
    stuck(cel, x + 5 * s - len(rows[0]) // 2 - 1, y + 1, rows, key)
    return [x + 5 * s, y + 7]


def leaf(cel, cx, y, ramp, step=True):
    """The town's door with nothing on it yet: frame, boards, step. Returns its opening."""
    d = x0, y0, x1, y1 = door(cel, cx, y, ramp, w=17, h=30, step=step)
    cel.c[y0 + 3:y1 + 1, x0:x1 + 1] = cel.c[y0 + 4, x0:x1 + 1]
    return d


def port_door(cel, cx, y, ramp):
    """Cut in two: one talks over the lower half, and the gulls stay out. Its window has been to sea."""
    d = x0, y0, x1, y1 = leaf(cel, cx, y, ramp)
    cel.rect(x0, y0 + 14, x1, y0 + 14, C(ramp, 0)); cel.rect(x0, y0 + 15, x1, y0 + 15, C('plaster', 5)); cel.rect(x0, y0 + 16, x1, y0 + 16, C('plaster', 2))
    cel.map(cx - 4, y0 + 4, EYE, dict(GLASS, a=C('flame', 3), b=C('hair', 1)))
    for i in range(3):
        cel.line(x0, y1 - 2 + i, x1, y0 + 18 + i, C(ramp, (4, 3, 0)[i]))
    for r in (y0 + 5, y0 + 20):
        cel.rect(x0, r, x0 + 2, r + 1, C('slate', 1)); cel.rect(x0, r, x0 + 1, r, C('slate', 4))
    cel.dot(x1 - 2, y0 + 12, C('flame', 3)); cel.dot(x1 - 2, y0 + 13, C('flame', 1))
    return d


def mine_door(cel, cx, y, ramp, days=7):
    """Boards behind a sheet of iron; on them, in chalk, the days since the last fall of rock."""
    d = x0, y0, x1, y1 = leaf(cel, cx, y, ramp)
    for a, b in ((y0 + 4, y0 + 5), (y1 - 8, y1)):
        cel.rect(x0, a, x1, b, C('slate', 2)); cel.rect(x0, a, x1, a, C('slate', 4)); cel.rect(x1 - 3, a, x1, b, C('slate', 1))
    r, n = x0 + 2 + days * 3 % 11, 2 + days % 3  # where it has rusted, and how far it ran
    cel.rect(r, y1 - 7, r + 3, y1 - 7 + n, C('rust', 2)); cel.rect(r + 1, y1 - 6 + n, r + 1 + days % 2, y1 - 4 + n, C('rust', 2)); cel.rect(r, y1 - 7, r + 2, y1 - 7, C('rust', 3))
    for x in range(x0 + 1, x1, 5):
        for r in (y1 - 6, y1 - 1):
            cel.dot(x, r, C('slate', 5)); cel.dot(x + 1, r, C('slate', 1))
    cel.rect(x0 + 8, y0 + 14, x1, y0 + 15, C('slate', 1)); cel.rect(x0 + 8, y0 + 14, x1 - 2, y0 + 14, C('slate', 4))  # the bar
    for k in range(days):
        x = x0 + 1 + k * 2 + (k // 5) * 1 - (k // 5) * 2
        if k % 5 < 4:
            cel.rect(x, y0 + 8, x, y0 + 11, C('plaster', 4))
        else:
            cel.line(x - 9, y0 + 11, x - 1, y0 + 8, C('plaster', 5))
    return d


def guard_door(cel, cx, y, ramp):
    """An arch of dressed stone, oak and studs, a ring to knock with. Returns its opening."""
    yy, xx = grid_of(cel)
    y1, spring = y - 3, y - 24
    hole = (((np.abs(xx - cx) <= 8) & (yy >= spring)) | ((np.hypot(xx - cx, yy - spring) < 8.9) & (yy <= spring))) & (yy <= y1)
    ring = grow(grow(grow(hole))) & (yy <= y1)
    turn = np.degrees(np.arctan2(yy - spring, xx - cx))
    cel.fill(ring, 'stone', np.where(xx < cx, 5, 4) - np.where(yy < spring, turn // 26, yy // 6) % 2)
    cel.fill(grow(hole) & (yy <= y1), 'stone', 0)
    k = np.clip((xx - cx + 8) * 5 // 17, 0, 4)
    t = np.array([3, 2, 2, 2, 1])[k]
    cel.fill(hole, ramp, t + (k != move(k, 1, 0, -1)) * (k < 3) - (k != move(k, -1, 0, -1)))
    cel.shade(hole & ~move(hole, 0, 3), -2)
    for r in (y1 - 24, y1 - 17, y1 - 9, y1 - 2):
        for x in (cx - 7, cx - 3, cx + 1, cx + 5):
            if hole[r, x] and hole[r, x + 1]:
                cel.dot(x, r, C('slate', 5)); cel.dot(x + 1, r, C('slate', 3)); cel.dot(x + 1, r + 1, C(ramp, 0))
    cel.map(cx + 2, y1 - 13, ('.a.', 'a.b', 'a.b', '.b.'), {'a': C('flame', 3), 'b': C('hair', 1)})
    x0, x1 = cx - 8, cx + 8
    cel.rect(x0 - 5, y - 2, x1 + 5, y, C('stone', 2)); cel.rect(x0 - 4, y - 2, x1 + 4, y - 1, C('stone', 4)); cel.rect(x0 + 2, y - 2, x1 - 2, y - 2, C('stone', 5))
    return [x0, y1 - 29, x1, y1]


def snow_door(cel, cx, y, ramp, cut=None):
    """Thick boards in a frame of whole logs, last night's snow on the lintel, and a hole cut out to see who knocks."""
    d = x0, y0, x1, y1 = leaf(cel, cx, y, ramp)
    for a, late in ((x0 - 4, 0), (x1 + 1, 1)):
        for i, t in enumerate((4, 5, 3, 1)):
            cel.rect(a + i, y0 - 2, a + i, y1, C('timber', max(0, t - late)))
        cel.rect(a + 1, y0 + 9, a + 2, y0 + 10, C('timber', 2)); cel.rect(a + 1, y0 + 20, a + 1, y0 + 21, C('timber', 2))
    for j, t in enumerate((4, 3, 3, 1)):
        cel.rect(x0 - 6, y0 - 4 + j, x1 + 6, y0 - 4 + j, C('timber', t))
    for r in (y0 + 5, y1 - 6):
        cel.rect(x0 + 1, r, x1 - 1, r + 2, C(ramp, 3)); cel.rect(x0 + 1, r, x1 - 1, r, C(ramp, 4)); cel.rect(x0 + 1, r + 2, x1 - 1, r + 2, C(ramp, 0))
    if cut:
        cel.map(cx - len(cut[0]) // 2, y0 + 10, cut, CUT)
    cel.dot(x1 - 2, y0 + 17, C('flame', 3)); cel.dot(x1 - 2, y0 + 18, C('flame', 1))
    for j, (a, b, t) in enumerate(((x0 - 2, x0 + 5, 5), (x0 - 5, x1 + 1, 5), (x0 - 7, x1 + 6, 4), (x0 - 7, x1 + 7, 2))):
        cel.rect(a, y0 - 7 + j, b, y0 - 7 + j, C('snow', t))
    cel.rect(x1 - 1, y0 - 6, x1 + 4, y0 - 6, C('snow', 4))
    return d


def post_door(cel, cx, y, ramp):
    """The Post's: letters have their own way in, and it is the brighter one."""
    d = x0, y0, x1, y1 = leaf(cel, cx, y, ramp)
    for r in (y0 + 5, y1 - 4):
        cel.rect(x0, r, x0 + 8, r + 1, C('slate', 1)); cel.rect(x0, r, x0 + 6, r, C('slate', 4))
    stuck(cel, cx - 6, y0 + 11, ('aaaaaaaaab', 'akkkkkkkkb', 'awwwwpkkkb', 'bbbbbbbbbb'), {'a': C('flame', 3), 'b': C('hair', 2), 'k': (INK, C('flame', 4)), 'w': C('plaster', 5), 'p': C('plaster', 2)})
    cel.dot(x1 - 2, y0 + 18, C('flame', 3)); cel.dot(x1 - 2, y0 + 19, C('flame', 1))
    return d


# ---- Saltmere

LIME = dict(GLASS, T=C('plaster', 5), R=C('plaster', 2), t=C('plaster', 3), S=C('plaster', 5), s=C('plaster', 1))  # a window's frame, white-washed
PORTHOLE = '''
...AAAAA...
..AkkkkkB..
.AkcghGgkB.
AkcghGggGkB
AkghGggGgkB
AkhGggGggkB
AkGggGggdkB
AkggGggddkB
.BkgggddkB.
..BkkkkkB..
...BBBBB...'''.split()
BRASS_RING = dict(GLASS, A=C('flame', 3), B=C('hair', 1))
GULL = '''
..www......
.wkwww.....
yyowwwg....
..wwwwggg..
..wwwwwgggg
...wwwwwgkk
....wwww...
....o..o...
....o..o...'''.split()
GULL_KEY = {'w': C('plaster', 5), 'g': C('slate', 3), 'k': INK, 'y': C('hair', 3), 'o': C('hair', 2)}
CRAB = '''
rr.....rr
r.rk.kr.r
.rrwrwrr.
.rRRRRRr.
rRRRRRRdr
.dRRRRdd.
r.d.d.d.r'''.split()
CRAB_KEY = {'r': C('red', 3), 'R': C('red', 2), 'd': C('red', 1), 'k': INK, 'w': C('red', 4)}
FISH = '''
a...b.
.a.b..
..ab..
.aabb.
aaabbc
aaabbc
aaabbc
arabbc
.aabc.
.akbc.
..bc..'''.split()
FISH_KEY = {'a': C('slate', 5), 'b': C('slate', 4), 'c': C('slate', 2), 'r': C('red', 3), 'k': INK}


def clapboard(cel, x0, y0, x1, y1, seed, ramp='tar', base=2):
    """Boards lapped one over the other: each one's foot catches the light and shades the next."""
    g = rng(seed)
    for y in range(y0, y1 + 1, 5):
        x, d = x0, min(y + 4, y1)
        while x <= x1:
            n = int(g.integers(20, 46))
            t, b = base + int(g.choice([0, 0, 0, 0, 1, -1])), min(x + n - 1, x1)
            cel.rect(x, y, b, d, C(ramp, t))
            cel.rect(x, y, b, y, C(ramp, t - 1))
            s = x + int(g.integers(0, max(1, n // 3)))
            cel.rect(s, d, min(b, s + int(n * g.uniform(.35, .8))), d, C(ramp, t + 1))
            cel.rect(b, y, b, d, C(ramp, t - 1))
            x += n


SCALE = np.array([2, 4, 5, 6, 6, 6, 5, 4, 2])  # a scale's round foot, column by column
DROP = np.array([2, 1, 1, 1, 1, 1, 1, 1, 2])  # how far down its line must run to meet the next column's


def scales(cel, mask, down, across, base, seed, ramp='water', busy=.6):
    """Shingles cut round like a fish's scales, 9 wide, 7 a course: one tone each, a line under each foot, light on its lower left."""
    g = rng(seed)
    down, across = down.astype(int), across.astype(int)
    r, v = down // 7, down % 7
    u, u0 = (across + (r % 2) * 4 + 900) % 9, (across + ((r + 1) % 2) * 4 + 900) % 9  # its column in this course, in the one above
    gap = v > SCALE[u]
    r2 = np.where(gap, r + 1, r)
    c = (across + (r2 % 2) * 4 + 900) // 9
    key = np.clip(r2, 0, 39) * 130 + np.clip(c, 0, 129)
    b = np.broadcast_to(base, mask.shape)
    light, count = np.zeros(5200), np.zeros(5200)
    np.add.at(light, key[mask], b[mask]); np.add.at(count, key[mask], 1)
    tone = np.round(light / np.maximum(count, 1)) + g.choice([0] * 8 + [-1, -1, 1], 5200)
    t, d = tone[key], g.random(5200)[key] < busy
    under = np.where(gap, v - SCALE[u], v + 7 - SCALE[u0])  # px below the foot of the scale above
    drop = np.where(gap, DROP[u], DROP[u0])
    t = np.where(under <= drop, t - np.where(d, 2, 1), np.where((under == drop + 1) & d, t - 1, t))
    t = np.where(~gap & (v == SCALE[u]) & d & (u < 5), t + 1, t)
    cel.fill(mask, ramp, t)
    cel.roofed(mask)
    return key


def hull(cel, x0, x1, top, foot, seed):
    """A boat turned over for a roof: keel up, bow to the left. Red lead below its water line, sea green above it, a white
    line between, and the paint going where the weather gets at it. Returns its foot, a row for each column."""
    h, w = cel.h, cel.w
    yy, xx = grid_of(cel)
    x = np.arange(w)
    mid, half = (x0 + x1) / 2, (x1 - x0) / 2
    bow = np.clip((x0 + 25 - x) / 25, 0, 1)
    keel = top + 1.5 * ((x - mid) / half) ** 2
    stem = keel + (foot - 4 - top) * (1 - np.sqrt(np.clip(1 - bow ** 2, 0, 1)))
    rail = foot - 5 * (1 - ((np.clip(x, x0 + 1, x1 - 3) - mid) / half) ** 2)
    m = (xx >= x0) & (xx <= x1 - np.clip((foot - yy) / (foot - top), 0, 1) * 6) & (yy >= stem) & (yy <= rail)
    lay = keel + .55 * (stem - keel)  # the strakes draw in towards the bow, and end on the stem
    v = np.clip((yy - lay) / np.maximum(rail - lay, 1) * 9, 0, 8.99)
    k = v.astype(int)
    last = (k != move(k, 0, -1, 99)) & m   # a strake's lower edge
    first = (k != move(k, 0, 1, 99)) & m
    n = noise(h, w, 30, seed, 9)
    off = rng(seed).integers(-9, 10, 9)[k]  # light changes plank by plank
    lit = np.array([4, 4, 3, 3, 3, 5, 3, 3, 4])[k] + (xx < x0 + 28 + off) - (xx > x1 - 24 + off) - (n < .30)
    for ramp, ks, down in (('tile', (0, 1, 2, 3, 4), 0), ('plaster', (5,), 0), ('water', (6, 7), 0), ('timber', (8,), 0)):
        cel.fill(m & np.isin(k, ks), ramp, np.clip(lit - down, 1, 5))
    flake = m & (noise(h, w, 8, seed + 2, 1.8) > .80) & (k < 8) & (k != 5)  # bare wood where the paint went, along the grain
    cel.fill(flake, 'timber', np.where(k < 5, 4, 3) - (xx > mid))
    cel.roofed(m & (k < 5))
    awake = noise(h, w, 16, seed + 3, 4) > .42
    cel.shade(last, -1); cel.shade(last & awake, -1)
    cel.shade(first & awake & (k > 0) & (xx < mid + 18), 1)
    for i in range(x0, x0 + 27):  # the stem, and the keel it turns into
        y = round(stem[i])
        for j in range(3):
            cel.dot(i + 1, y + j - 1, C('timber', 5 - 2 * (j > 0) - (j > 1)))
    for y in range(round(stem[x0 + 1]) - 12, round(rail[x0 + 1]) + 1):  # its head, square in the eave
        i = x0 + round((rail[x0 + 1] - y) * .22)
        cel.rect(i, y, i + 3, y, C('timber', 3)); cel.dot(i, y, C('timber', 5)); cel.dot(i + 1, y, C('timber', 4)); cel.dot(i + 3, y, C('timber', 1))
    for i in range(x0 + 25, x1 - 3):
        y = round(keel[i])
        for j in range(4):
            cel.dot(i, y - 3 + j, C('timber', (5, 4, 3, 1)[j] - (i > mid + 12) - ((i + 9) % 37 == 0) * 2))
    return rail


NAME = '''
#.#.###.###
#.#...#.#.#
###...#.#.#
#.#...#.#.#
.#....#.###'''.split()  # she was the OLA, and still is, upside down


def post(cel, x, y0, y1):
    """A white corner board."""
    cel.rect(x, y0, x + 2, y1, C('plaster', 4)); cel.rect(x, y0, x, y1, C('plaster', 5)); cel.rect(x + 2, y0, x + 2, y1, C('plaster', 2))


def lifebuoy(cel, cx, cy):
    """Red and white, 11 across; `cx`, `cy` its middle."""
    yy, xx = grid_of(cel)
    d = np.hypot(xx - cx, yy - cy)
    ring = (d < 5.6) & (d > 2.3)
    a = (np.degrees(np.arctan2(yy - cy, xx - cx)) + 22) % 90 < 45
    one = Cel(cel.w, cel.h)
    one.fill(ring, 'plaster', np.where(xx + yy < cx + cy, 5, 3))
    one.fill(ring & a, 'red', np.where(xx + yy < cx + cy, 3, 2))
    one.outline(); cel.put(one, 0, 0)


def creel(cel, x, y):
    """A pot for crabs, `y` its last row, its door open and nobody fooled."""
    yy, xx = grid_of(cel)
    m = ellipse(cel.h, cel.w, x + 7, y, 7.6, 10.5) & (yy <= y)
    cel.fill(m, 'timber', 0)
    cel.fill(m & (((xx - x) % 4 == 0) | ((y - yy) % 4 == 0)), 'timber', np.where(xx < x + 8, 4, 3))
    cel.fill(m & ~(move(m, 1, 0) & move(m, -1, 0) & move(m, 0, 1)), 'timber', np.where(xx < x + 6, 5, 2))
    cel.rect(x, y - 1, x + 14, y, C('timber', 3)); cel.rect(x, y - 1, x + 14, y - 1, C('timber', 4))


def stovepipe(cel, x, top, foot, ramp='slate', w=5):
    """An iron pipe with a hat, `x` its left side. Returns where smoke leaves."""
    cel.rect(x, top + 3, x + w - 1, foot, C(ramp, 2)); cel.rect(x, top + 3, x, foot, C(ramp, 4)); cel.rect(x + 1, top + 3, x + 1, foot, C(ramp, 3))
    cel.rect(x + w - 1, top + 3, x + w - 1, foot, C(ramp, 1))
    for y in range(top + 8, foot - 1, 7):
        cel.rect(x, y, x + w - 1, y, C(ramp, 1))
    cel.rect(x - 1, foot - 1, x + w, foot, C(ramp, 1)); cel.rect(x - 1, foot - 1, x + 1, foot - 1, C(ramp, 4))
    cel.rect(x - 2, top + 1, x + w + 1, top + 2, C(ramp, 2)); cel.rect(x - 1, top, x + w, top, C(ramp, 3)); cel.rect(x - 2, top + 1, x + 1, top + 1, C(ramp, 4))
    return [x + w // 2, top]


def salt_small():
    """A boat too old for the sea keeps the rain off the family she fed."""
    c, p = plot(5, 3)
    y = p.y
    clapboard(c, p.x0 + 3, y - 34, p.x1 - 3, y - 4, 1)
    for x in (p.x0 + 2, p.x1 - 4):
        post(c, x, y - 34, y - 4)
    rubble(c, p.x0 + 1, y - 4, p.x1 - 1, y, 2, 3, 4)
    window(c, 21, y - 25, key=LIME)
    c.rect(20, y - 12, 38, y - 11, C('plaster', 4)); c.rect(20, y - 10, 38, y - 10, C('plaster', 1))
    rail = hull(c, 5, 99, 14, y - 28, 3)
    for x in range(p.x0 + 2, p.x1 - 1):  # her shade on the wall
        r = round(rail[x])
        c.shade((np.mgrid[0:c.h, 0:c.w][1] == x) & (np.mgrid[0:c.h, 0:c.w][0] > r) & (np.mgrid[0:c.h, 0:c.w][0] <= r + 5), -1)
    c.map(27, 45, NAME, {'#': C('plaster', 5)})
    c.map(66, 27, PORTHOLE, BRASS_RING)
    smoke = stovepipe(c, 80, 2, 19)
    c.map(36, 3, GULL, GULL_KEY)
    d = port_door(c, p.door(2), y, 'water')
    lamp = hang(c, 64, y - 26, SHIP_LAMP, SHIP_KEY)
    creel(c, 71, y)
    c.map(76, y - 14, CRAB, CRAB_KEY)
    return done(c, p, d, [smoke], lamp)


MERMAID = '''
....hhhhh....
...hhhHHhh...
...hssssHhH..
..hsssssShH..
..hskskSShH..
..hsssSSShH..
..hh.sSS.hhH.
.hh.sssSS.hH.
.h.ssssSSS.H.
...ss.sSS.S..
...s..ttT.S..
.....ttTTd...
....ttTpTd...
....tTppdd...
....tTTTd....
.....tTTTd...
.tt...tTpd...
ttTTt.tTTd...
.TTpTTTTd....
..dd.ddd.....'''.split()  # a wreck's figurehead: bare wood, a fleck of her paint left here and there
MERMAID_KEY = {'h': C('drift', 2), 'H': C('drift', 1), 's': C('drift', 5), 'S': C('drift', 4), 'k': C('drift', 3), 't': C('drift', 4), 'T': C('drift', 3), 'd': C('drift', 1), 'p': C('tar', 3)}
SHELL = '''
...aa...
.abcacb.
abcacacd
abcacacd
.bbccdd.'''.split()
TAIL = '''
aa......ab
aaa....abc
.aab..abb.
.aaabbbbc.
..aabbbc..
...abbc...
....bbc...
...abbc...
...abbcc..
..aabbbc..
..aabbbcc.
.aaabbbbc.
.aabbbbbcc'''.split()  # a fish that dives into the ridge


def shore_slope(c, x0, x1, top, foot, seed):
    """A slope of round shingles, its ridge capped with scallop shells, bleached like bone."""
    yy, xx = grid_of(c)
    line = top + np.round(2 * np.sin(np.pi * np.clip((xx - x0) / (x1 - x0), 0, 1)) + .8 * np.sin(xx / 17 + seed)).astype(int)
    f = np.clip((yy - line) / (foot - top), 0, 1)
    m = (yy >= line) & (yy <= foot) & (xx >= x0 + 4 * (1 - f)) & (xx <= x1 - 4 * (1 - f))
    base = 3.3 - (xx - x0) / (x1 - x0) - f * .7 + (noise(c.h, c.w, 30, seed, 14) - .5) * 1.2
    scales(c, m, yy - line, xx - x0, base, seed + 1, 'water', np.clip(.2 + .8 * noise(c.h, c.w, 20, seed + 2, 12), 0, 1))
    c.fill((yy > foot) & (yy <= foot + 1) & (xx > x0) & (xx < x1), 'ink', 0)
    eave(c, x0, x1, foot + 1, seed)
    for k, x in enumerate(range(x0 + 4, x1 - 10, 8)):
        late = (x > (x0 + x1) / 2) + (k % 3 == 1)
        c.map(x, line[0, x + 3] - 4 + (k % 4 == 2), SHELL, {'a': C('ivory', 3), 'b': C('ivory', 2 - (late > 1)), 'c': C('ivory', 1), 'd': C('ivory', 0)})
    return m


OILSKIN = '''
....aab....
...aaabb...
..aaaabbb..
.cccccccccc
...........
....abb....
...aahbb...
.aaaahbbbb.
aaaaahbbbbc
aabaahbbcbc
aacaahbbcbc
aacaahbbcbc
abcaahbbcbc
.kkaahbbkk.
...aahbbc..
...aahbbc..
..aaahbbbc.
..aaahbbbc.
..aabhbbcc.
..ccccccc..'''.split()  # a coat and its hat: somebody is not out today
OILSKIN_KEY = {'a': C('flame', 3), 'b': C('flame', 2), 'c': C('flame', 1), 'h': C('hair', 1), 'k': INK}


def thrift(cel, x, y, n, seed):
    """Sea pinks in a white box, `y` the box's top."""
    cel.rect(x, y, x + n - 1, y + 3, C('plaster', 4)); cel.rect(x, y + 3, x + n - 1, y + 3, C('plaster', 1)); cel.rect(x + n - 1, y, x + n - 1, y + 3, C('plaster', 2))
    leafy(cel, [(x + 2 + i * 4, y - 1, 1.6, 4) for i in range((n - 1) // 4)], seed)
    for i in range((n - 1) // 4 + 1):
        a, b = x + i * 4, y - 3 - (i * 5 + seed) % 2
        cel.rect(a, b, a + 1, b, C('petal', 3)); cel.rect(a, b + 1, a + 1, b + 1, C('petal', 2))


def remade(cel, x0, y0, x1, y1, ramp, by=0):
    """What is of stone in that box, in another matter."""
    b = cel.c[y0:y1 + 1, x0:x1 + 1]
    cel.c[y0:y1 + 1, x0:x1 + 1] = np.where(b // 8 == RAMP['stone'], C(ramp, 0) + np.clip(b % 8 + by, 0, SIZE[RAMP[ramp]] - 1), b)


def salt_big():
    """The harbour house: scales for slates, a wreck's wooden lady over the door, her paint all but gone, an oilskin left out to dry."""
    c, p = plot(6, 4)
    y, cx = p.y, p.door(3)
    yy, xx = grid_of(c)
    clapboard(c, p.x0 + 1, y - 40, p.x1 - 1, y - 4, 11, base=3)
    rubble(c, p.x0, y - 4, p.x1, y, 12, 3, 4)
    post(c, p.x0, y - 36, y - 4); post(c, p.x1 - 2, y - 36, y - 4)
    window(c, 20, y - 26, key=LIME)
    shutter(c, 15, y - 26, 12, 5, ramp='plaster'); shutter(c, 35, y - 26, 12, 5, False, 'plaster')
    thrift(c, 19, y - 12, 18, 3)
    shore_slope(c, 6, 113, 15, y - 34, 13)
    smoke = chimney(c, 20, 4, 27, 14); remade(c, 18, 4, 35, 27, 'plaster', 1)
    # the front that comes forward, white boards, under its own scales
    top, half, back = 35, 28, 20
    dx = np.abs(xx - cx); front = top + dx
    for sun in (True, False):
        m = (yy <= front) & (yy > front - back) & (dx <= half) & ((xx <= cx) if sun else (xx > cx))
        scales(c, m, yy, xx - cx + 4, (3.9 if sun else 1.9) - dx / half * .7, 15 + sun, busy=.5)
        c.fill(m & (yy == front - back + 1) & (dx > 1), 'water', 1 if sun else 0)  # the valley
    c.fill((dx <= 1) & (yy <= top) & (yy > top - back), 'plaster', np.where(xx < cx, 5, np.where(xx == cx, 4, 2)))
    face = (yy > front + 2) & (dx <= 23) & (yy <= y - 4)
    keep = Cel(c.w, c.h); clapboard(keep, cx - 23, 30, cx + 23, y - 4, 17, 'plaster', 4)
    c.c = np.where(face, keep.c, c.c); c.glow = np.where(face, -1, c.glow)
    c.shade(face & (yy < front + np.where(xx < cx, 9, 6)), -1); c.shade(face & (yy < front + 5), -1)
    c.shade((xx > cx + 23) & (xx <= cx + 27) & (yy > y - 34), -1)
    rubble(c, cx - 24, y - 4, cx + 24, y, 18, 3, 4)
    for j in range(4):  # white barge boards
        for i in range(half + 1):
            c.dot(cx - i, top + i + j, C('water', (4, 3, 3, 1)[j])); c.dot(cx + i, top + i + j, C('water', (3, 2, 2, 0)[j]))
    c.map(cx - 5, top + 9, PORTHOLE, BRASS_RING)
    d = port_door(c, cx, y, 'red')
    stuck(c, cx - 7, y - 48, MERMAID, MERMAID_KEY)
    lifebuoy(c, cx - 17, y - 20)
    lamp = hang(c, cx + 12, y - 27, SHIP_LAMP, SHIP_KEY)
    stuck(c, 93, y - 32, OILSKIN, OILSKIN_KEY)
    for x, late in ((6, 0), (104, 1)):
        c.map(x, 4, TAIL, {'a': C('timber', 5 - late), 'b': C('timber', 4 - late), 'c': C('timber', 2)})
    return done(c, p, d, [smoke], lamp)


def locks(cel, edge, x0, x1, seed):
    """Seaweed is not cut at the eave: it hangs, in wrung locks, the far ones first."""
    g = rng(seed)
    for deep, tones, step in ((7, (2, 1, 0), 3), (4, (4, 3, 1), 4)):
        x = x0
        while x < x1 - 2:
            w, n = int(g.integers(3, 6)), deep + int(g.integers(-2, 3))
            for i in range(min(w, x1 - x)):
                y0 = round(edge[x + i]) - 7
                y1 = round(edge[x + i]) + n - 3 - int(abs(i - (w - 1) / 2) * 1.6)
                cel.rect(x + i, y0, x + i, y1, C('weed', tones[0] if i == 0 else tones[2] if i == w - 1 else tones[1]))
            x += int(g.integers(step, step + 2))


CAT = '''
a...a.....
aaaaa.....
akaka.....
aawaa.....
.aaaab....
.wwaaab...
.wwaaabb.b
.awaaabb.b
.aaaaabbbb
.waawabbb.'''.split()


def cat(cel, x, y, ramp, a, b):
    """She sits and looks up, `y` her last row."""
    stuck(cel, x, y - 10, CAT, {'a': C(ramp, a), 'b': C(ramp, b), 'k': INK, 'w': C('plaster', 5)})


def tufts(cel, row, x0, x1, seed, lift):
    """A thickness of weed that ends half way down the roof: its locks, here and there, over the one below."""
    g = rng(seed)
    n = noise(1, cel.w, 11, seed + 5)[0]
    x = x0
    while x < x1 - 4:
        w = int(g.integers(3, 6))
        if n[x] > .42:
            tall = int(g.integers(5, 10))
            for i in range(w):
                a = round(row[x + i]) - 2; b = a + tall - int(abs(i - (w - 1) / 2) * 1.6)
                cel.rect(x + i, a + 2 * (i > 0), x + i, b, C('weed', (4, 3, 3, 3, 2)[min(i, 4)] + lift - (x > 70) - (i == w - 1)))
                cel.dot(x + i, b + 1, C('weed', 1))
        x += w


def salt_long():
    """The net-mender's: a shaggy head of seaweed, roped down with stones against the wind. The cat counts the fish."""
    c, p = plot(6, 3)
    y, cx = p.y, p.door(3)
    yy, xx = grid_of(c)
    clapboard(c, p.x0 + 2, y - 40, p.x1 - 2, y - 4, 21, base=3)
    rubble(c, p.x0 + 1, y - 4, p.x1 - 1, y, 22, 3, 4)
    post(c, p.x0 + 1, y - 34, y - 4); post(c, p.x1 - 3, y - 34, y - 4)
    window(c, 23, y - 24, key=LIME)
    shutter(c, 18, y - 24, 12, 5, True, 'plaster'); shutter(c, 38, y - 24, 12, 5, False, 'plaster')
    c.rect(22, y - 11, 39, y - 11, C('plaster', 1))
    # the roof: one round heap, and its coat laid on from the eave up
    x = np.arange(c.w)
    q = np.clip(np.abs(x - 59.5) / 56, 0, 1)
    ridge = 13 + 33 * q ** 5 + 1.5 * np.sin(x / 13)
    edge = y - 30 - 7 * np.exp(-((x - cx) / 15) ** 4) + 1.5 * np.sin(x / 9)
    m = (yy >= ridge) & (yy <= edge) & (xx >= 4) & (xx <= 115)
    f = (yy - ridge) / np.maximum(edge - ridge, 1)
    tone = 3.7 - q * .3 - (xx - 4) / 111 * 1.1 - f * .5 + (noise(c.h, c.w, 22, 25, 12) - .5) * 1.6 + (noise(c.h, c.w, 1.6, 26, 9) - .5) * 1.1
    c.fill(m, 'weed', tidy(np.clip(np.round(tone), 1, 5).astype(int), m, 1))
    c.roofed(m)
    c.shade((yy > edge) & (yy < edge + 9) & (xx > p.x0) & (xx < p.x1), -1)
    locks(c, edge, 5, 114, 24)
    for k, deep in enumerate((.72, .46, .22)):
        row = ridge + deep * (edge - ridge) + 3 * np.sin(x / 8 + k * 2)
        tufts(c, row, 10 + k * 5, 108 - k * 5, 27 + k, 1 if k else 0)
    for x0, x1 in ((26, 19), (47, 43), (88, 91), (103, 109)):  # ropes from the ridge, a stone at the end of each
        a, b = round(ridge[x0]), round(edge[x1]) + 5
        for r in range(a, b):
            t = (r - a) / (b - a)
            r0 = x0 + (x1 - x0) * t ** 1.4
            c.dot(r0, r, C('timber', 4 if (r // 2) % 2 else 2)); c.dot(r0 + 1, r, C('weed', 1))
        stuck(c, x1 - 3, b - 1, ('.aab.', 'aabbc', 'abbcc', '.bcc.'), {'a': C('stone', 4), 'b': C('stone', 3), 'c': C('stone', 2)})
    smoke = chimney(c, 72, 5, 21, 28, 12); remade(c, 70, 5, 85, 21, 'plaster', 1)
    d = port_door(c, cx, y, 'tile')
    lamp = hang(c, 55, y - 26, SHIP_LAMP, SHIP_KEY, left=True)
    c.line(81, y - 23, 103, y - 23, C('timber', 4))
    for x0 in (80, 88, 96):
        stuck(c, x0, y - 24, FISH, FISH_KEY)
    cat(c, 86, y, 'hair', 2, 1)
    return done(c, p, d, [smoke], lamp)


# ---- the lighthouse on the point, in three states

def lighthouse(state):
    """`dark`: years without a light. `mended`: new stones, fresh lime, sea glass that Pip picked off the beach. `lit`."""
    c, p = plot(2, 2, 88)
    y, cx = p.y, 27.5
    yy, xx = grid_of(c)
    top = 38
    t = np.clip((yy - top) / (y - 6 - top), 0, 1)
    hw = 11 + 6 * t ** 1.4
    u = (xx - cx) / hw
    body = (np.abs(u) <= 1) & (yy >= top) & (yy <= y - 5)
    wave = (noise(c.h, c.w, 5, 31, 3) - .5) * .22
    lit = np.select([u + wave < -.72, u + wave < -.05, u + wave < .42, u + wave < .78], [4, 5, 4, 3], 2)
    bow = np.round(2.2 * np.sqrt(np.clip(1 - u ** 2, 0, 1)))
    band = np.zeros_like(body)
    for a, b in ((44, 55), (69, 81), (95, 106)):
        band |= (yy - bow >= a) & (yy - bow <= b)
    old = state == 'dark'
    c.fill(body, 'plaster', lit - old)
    c.fill(body & band, 'red', np.clip(lit - 2 - old * (noise(c.h, c.w, 6, 32) > .5), 0, 4))
    edge = body & (band != move(band, 0, 1))
    c.shade(edge & ~band, -1)
    if old:  # the sea has had its lime
        n = noise(c.h, c.w, 8, 33, 6)
        bare = body & (n > .66)
        c.fill(bare, 'stone', np.clip(lit - 1 - ((yy % 5 == 0) | ((xx + (yy // 5) % 2 * 4) % 8 == 0)) * 1, 0, 4))
        c.shade(bare & ~move(bare, 0, 1), -1)
        for x0, y0, x1, y1 in ((33, 57, 30, 64), (30, 64, 33, 70), (33, 70, 31, 77), (20, 84, 23, 91)):
            c.line(x0, y0, x1, y1, C('ink', 1))
    for wx, wy in ((31, 58), (20, 74)):  # the stair's little windows, climbing
        c.map(wx, wy, ('.aa.', 'akkb', 'agGb', 'aggb', 'aggb', 'SSSS'), dict(unlit(GLASS) if old else GLASS, a=C('stone', 4), b=C('stone', 1), S=C('stone', 5)))
    # its foot
    rubble(c, 9, y - 6, 46, y, 34, 3, 4)
    d = port_door(c, 28, y, 'blue')
    if old:
        c.glow[:] = -1  # nobody in
        for a, b in ((-16, -11), (-26, -22)):
            beam(c, 18, y + a, 37, y + b, 3)
    # the gallery, on its corbels
    gy = 36
    c.rect(14, gy + 2, 41, gy + 4, C('stone', 2)); c.rect(14, gy + 2, 24, gy + 4, C('stone', 3))
    for x in range(15, 41, 5):
        c.rect(x, gy + 5, x + 1, gy + 6, C('stone', 3 if x < 28 else 1))
    c.rect(11, gy - 1, 44, gy + 1, C('stone', 3)); c.rect(11, gy - 1, 44, gy - 1, C('stone', 5)); c.rect(11, gy + 1, 44, gy + 1, C('stone', 1))
    # the lantern room
    c.rect(18, 14, 37, gy - 2, C('slate', 1))
    pane = (xx >= 19) & (xx <= 36) & (yy >= 15) & (yy <= gy - 7)
    c.rect(18, gy - 6, 37, gy - 2, C('plaster', 4 - old)); c.rect(18, gy - 6, 18, gy - 2, C('plaster', 5 - old)); c.rect(33, gy - 6, 37, gy - 2, C('plaster', 2)); c.rect(18, gy - 6, 37, gy - 6, C('stone', 5 - old))
    if old:
        c.fill(pane, 'ink', 0)
        c.fill(pane & (noise(c.h, c.w, 4, 35) > .62), 'blue', 0)
        c.map(19, 15, ('ggh...', 'gh....', 'h.....'), {'g': C('blue', 1), 'h': C('blue', 2)})
    else:
        bit = np.array(['water', 'leaf', 'blue', 'water', 'petal', 'water', 'flame', 'blue'])
        for i in range(19, 37, 3):
            for j in range(15, gy - 7, 4):
                m = pane & (xx >= i) & (xx < i + 3) & (yy >= j) & (yy < j + 4)
                ramp = bit[(i * 5 + j * 3) % 8]
                c.fill(m, ramp, SIZE[RAMP[ramp]] - 2 - (i > 29) - (i + j) % 2)
        if state == 'lit':
            r = np.hypot(xx - 27.5, (yy - 22) * 1.1)
            c.fill(pane & (r < 7.5), 'flame', 3); c.fill(pane & (r < 4.5), 'flame', 4)
            c.glow = np.where(pane, np.where(r < 5, C('flame', 4), np.where(r < 9, C('flame', 3), C('flame', 2))), c.glow)
    for i in (19, 25, 30, 36):  # its bars
        m = (xx == i) & (yy >= 14) & (yy <= gy - 6)
        c.fill(m, 'slate', 1 if i > 25 else 2)
    # its cap
    cap = ellipse(c.h, c.w, 27.5, 14, 13, 9.6) & (yy <= 14)
    c.fill(cap, 'red', np.select([xx + yy * .5 < 27, xx + yy * .3 < 36], [3, 2], 1) - old)
    if old:
        c.fill(cap & (noise(c.h, c.w, 5, 36, 4) > .5), 'rust', 2)
    c.roofed(cap)
    for i in (-7, 0, 6):
        for r in range(5, 14):
            c.dot(27.5 + i * np.sqrt(max(0, 1 - ((14 - r) / 9.6) ** 2)) * 1.1, r, C('red', 1 - old))
    c.rect(13, 14, 42, 15, C('red', 1)); c.rect(13, 14, 30, 14, C('red', 3 - old))
    c.rect(26, 2, 29, 5, C('flame', 2) if not old else C('rust', 2)); c.rect(26, 2, 27, 3, C('flame', 4) if not old else C('rust', 4)); c.rect(29, 3, 29, 5, C('hair', 1))
    # the rail
    for x in range(11, 46, 4):
        if old and x in (31, 35):
            continue
        c.rect(x, gy - 9, x, gy - 2, C('slate', 2 if x < 28 else 1))
    c.rect(11, gy - 10, 44 if not old else 30, gy - 10, C('slate', 4)); c.rect(11, gy - 6, 44 if not old else 27, gy - 6, C('slate', 2))
    if old:
        c.line(31, gy - 9, 35, gy - 5, C('slate', 3))
        c.map(37, gy - 5, ('.abab.a', 'bababab', '.babab.'), {'a': C('thatch', 4), 'b': C('thatch', 2)})  # nobody minds the gull up here
        stuck(c, 35, gy - 14, GULL, GULL_KEY, True)
    return done(c, p, d, [], None, **({'beam': [28, 22]} if state == 'lit' else {}))


# ---- Blackiron

GRATE = '''
AAAAAAAAAAB
AkkkkkkkkkB
AkhGkghGgkB
AkGgkhGggkB
AkgdkGggdkB
AkkkkkkkkkB
AkhGkgGgdkB
AkGgkGgddkB
AkgdkgdddkB
SSSSSSSSSSSS'''.split()
IRON = dict(GLASS, A=C('slate', 3), B=C('slate', 1), S=C('basalt', 5))
PICKS = '''
.aab.......ccc.
aa..b.....cccdd
a....t...tcccdd
......t.t..cdd.
.......t....d..
......t.t......
.....t...t.....
....t.....t....
...t.......t...
..t.........t..'''.split()
CAGE = '''
....a....
...aba...
..a.b.a..
.a..b..a.
.a.yy..a.
.aokyy.a.
.a.yyyya.
.a..yyza.
.a..b.za.
.attttta.
.aabbbba.'''.split()
ROCK = ('.aab..', 'aabbc.', 'abbbcd', 'bbccdd')


def drystone(cel, x0, y0, x1, y1, seed, base=3):
    """Burnt rock laid flat on burnt rock, nothing between but the dark."""
    rubble(cel, x0, y0, x1, y1, seed, base, 5, (7, 15), 0)
    remade(cel, x0, y0, x1, y1, 'basalt')


def pitch(cel, x0, x1, top, foot, seed, sag=2.0, hip=4):
    """A front slope to cover. Returns its mask, the ridge's row in each column, how far down it is (0..1)."""
    yy, xx = grid_of(cel)
    line = top + np.round(sag * np.sin(np.pi * np.clip((xx - x0) / (x1 - x0), 0, 1)) + .8 * np.sin(xx / 17 + seed)).astype(int)
    f = np.clip((yy - line) / (foot - top), 0, 1)
    return (yy >= line) & (yy <= foot) & (xx >= x0 + hip * (1 - f)) & (xx <= x1 - hip * (1 - f)), line, f


def sheets(cel, mask, down, across, light, seed, tall=17, wide=16):
    """Iron sheets, each its own age: rust, grey, or a colour it had elsewhere. Ribs run down them, and show at the ends;
    each laps the one below, and bleeds on it."""
    g = rng(seed)
    down, across = np.asarray(down).astype(int), np.asarray(across).astype(int) + 400
    r = down // tall
    a = across + (r * 11) % wide
    v, u = down % tall, a % wide
    key = (r * 41 + a // wide) % 199
    kind, age = g.choice([0, 0, 0, 1, 1, 2], 199)[key], g.choice([0, 0, 0, 1, -1], 199)[key]
    n = noise(cel.h, cel.w, 3, seed, 4)
    t = np.round(light).astype(int) + age
    ends = (v < 4 + 3 * n) | (v > tall - 6 - 4 * n)
    rib = (v > 1) & (v < tall - 1)
    t = t - ((u % 4 == 3) & (ends | (age < 0)) & rib) + ((u % 4 == 0) & (v < 5 + 4 * n) & (age >= 0) & rib)
    t = np.where((u == wide - 1) & rib, t - 1, t)
    t = np.where(v == 0, t + 1, np.where(v == tall - 1, t - 2, t))
    for k, ramp in enumerate(('rust', 'slate', 'water')):
        cel.fill(mask & (kind == k), ramp, np.clip(t - (k == 2), 0, 4))
    bleed = mask & (kind > 0) & (v > tall - 2 - 7 * noise(cel.h, cel.w, 2.2, seed + 1, 40))
    cel.fill(bleed, 'rust', np.clip(t, 1, 4))
    cel.roofed(mask)
    cel.shade((v == 1) & (r > 0) & mask, -1)


def prop(cel, x, y0, y1):
    """A pit prop: a round trunk with its bark half on, wedged under a plank."""
    for i, t in enumerate((4, 4, 3, 2, 1)):
        cel.rect(x + i, y0, x + i, y1, C('timber', t))
    cel.rect(x + 1, y0 + 7, x + 2, y0 + 13, C('timber', 2)); cel.rect(x + 2, y0 + 20, x + 3, y0 + 24, C('timber', 2))
    cel.rect(x - 2, y0 - 2, x + 6, y0, C('timber', 3)); cel.rect(x - 2, y0 - 2, x + 5, y0 - 2, C('timber', 5)); cel.rect(x - 2, y0, x + 6, y0, C('timber', 1))


def gable_front(cel, cx, top, half, back, steep):
    """A house that shows us its gable: rows of the front edge, and the two sides of its roof that run back from it."""
    yy, xx = grid_of(cel)
    dx = np.abs(xx - cx)
    front = top + np.round(dx * steep).astype(int)
    roof = (yy <= front) & (yy > front - back) & (dx <= half)
    return front, dx, roof & (xx <= cx), roof & (xx > cx)


def rakes(cel, cx, top, half, steep, tones=((5, 4, 3, 1), (3, 2, 2, 0))):
    """The boards along such a gable's edge."""
    for i in range(half + 1):
        for j in range(4):
            y = top + round(i * steep) + j
            cel.dot(cx - i, y, C('timber', tones[0][j])); cel.dot(cx + i, y, C('timber', tones[1][j]))


def tub(cel, x, y, seed):
    """A tub from the mine, retired: earth in it, and what grows there. `y`: its wheels' last row."""
    for i in range(17):
        lean = 1 if i in (0, 16) else 0
        cel.rect(x + i, y - 11 + lean * 2, x + i, y - 3, C('rust', 3 - (i > 10) - (i % 5 == 4) + (i % 5 == 0)))
    cel.rect(x - 1, y - 12, x + 17, y - 11, C('slate', 3)); cel.rect(x - 1, y - 12, x + 9, y - 12, C('slate', 4)); cel.rect(x, y - 3, x + 16, y - 3, C('rust', 1))
    for wx in (x + 1, x + 10):
        stuck(cel, wx, y - 6, ('.aab.', 'abkbc', 'akkkc', 'bbkcc', '.bcc.'), {'a': C('slate', 4), 'b': C('slate', 3), 'c': C('slate', 1), 'k': C('slate', 0)})
    leafy(cel, [(x + 2 + i * 4, y - 14, 2.2, 7) for i in range(4)], seed)
    for i, (a, b) in enumerate(((1, 17), (5, 19), (9, 16), (13, 18), (15, 15))):
        cel.rect(x + a, y - b, x + a + 1, y - b, C('petal', 4)); cel.rect(x + a, y - b + 1, x + a + 1, y - b + 1, C('petal', 3 - i % 2))


def iron_small():
    """The lamp man's, black to the gutters; and the canary, who is out of the mine for good."""
    c, p = plot(4, 3)
    y, cx = p.y, 43
    yy, xx = grid_of(c)
    top, half, back, steep = 32, 37, 22, .74
    front, dx, sun, lee = gable_front(c, cx, top, half, back, steep)
    drystone(c, p.x0 + 1, y - 32, p.x1 - 1, y, 41, 3)
    face = (yy > front + 2) & (dx <= half - 5) & (yy < y - 30)
    keep = Cel(c.w, c.h); boards(keep, p.x0, 30, p.x1, y - 30, 42, 'timber', 2, 6)
    c.c = np.where(face, keep.c, c.c)
    c.shade(face & (yy < front + 8), -1)
    beam(c, p.x0 + 1, y - 33, p.x1 - 1, y - 33, 4)
    c.shade((yy > y - 30) & (yy < y - 25), -1)
    sheets(c, sun, dx, front - yy, 3.6 - dx / half, 43, 19, 12); sheets(c, lee, dx, front - yy, 2.0 - dx / half * .6, 44, 19, 12)
    c.fill((dx <= 1) & (yy <= top) & (yy > top - back - 1), 'slate', np.where(xx < cx, 5, np.where(xx == cx, 3, 1)))
    rakes(c, cx, top, half, steep, ((4, 3, 2, 0), (2, 1, 1, 0)))
    c.map(36, 42, PICKS, {'a': C('slate', 5), 'b': C('slate', 4), 'c': C('slate', 4), 'd': C('slate', 2), 't': C('timber', 5)})
    for x in (p.x0, p.x1 - 4):
        prop(c, x, y - 29, y)
    d = mine_door(c, p.door(1), y, 'rust', 7)
    window(c, 59, y - 27, GRATE, key=IRON)
    c.map(16, y - 26, CAGE, {'a': C('slate', 5), 'b': C('slate', 3), 'y': C('flame', 3), 'z': C('flame', 2), 'o': C('hair', 2), 'k': INK, 't': C('timber', 4)})
    tub(c, 52, y, 45)
    lamp = hang(c, 47, y - 28, DAVY, DAVY_KEY)
    # the stove's pipe goes out by the wall and up, as it can
    c.rect(75, 59, 80, 63, C('rust', 2)); c.rect(75, 59, 80, 59, C('rust', 4)); c.rect(75, 63, 80, 63, C('rust', 0))
    smoke = stovepipe(c, 78, 20, 63, 'rust', 4)
    c.rect(75, 40, 82, 40, C('slate', 3)); c.rect(75, 41, 82, 41, C('slate', 1))
    return done(c, p, d, [smoke], lamp)


def iron_long():
    """Where the shift sleeps: a roof of what the mine threw out, on the mine's own props. Four hooks, three lamps."""
    c, p = plot(5, 3)
    y = p.y
    yy, xx = grid_of(c)
    drystone(c, p.x0 + 1, y - 36, p.x1 - 1, y, 51, 3)
    for x in (21, 73):
        window(c, x, y - 22, GRATE, key=IRON)
    d = mine_door(c, p.door(2), y, 'timber', 4)
    m, line, f = pitch(c, 5, 98, 14, y - 33, 52)
    sheets(c, m, yy - line, xx, 3.9 - (xx - 5) / 93 * 1.3 - f * .5, 55, 15, 15)
    c.fill((yy > y - 33) & (yy <= y - 32) & (xx > 6) & (xx < 98), 'ink', 0)
    eave(c, 6, 97, y - 32, 53, 8)
    for x in range(9, 95):
        t = 4 - (x > 50) - ((x + 3) % 12 == 0) * 2
        for j in range(3):
            c.dot(x, line[0, x] - 2 + j, C('slate', t - j + (j == 0)))
    for x, r in ((16, 42), (40, 47), (62, 41), (84, 46)):
        stuck(c, x, r, ROCK, {k: C('basalt', 5 - i) for i, k in enumerate('abcd')})
    smoke = [stovepipe(c, 24, 2, 20), stovepipe(c, 76, 5, 22, 'rust')]
    for k, x in enumerate((13, 35, 64, 86)):
        prop(c, x, y - 29, y)
        if k == 2:  # one is still down there
            c.map(x + 1, y - 24, ('.a.', '.a.', 'c.a', 'aab'), {'a': C('slate', 5), 'b': C('slate', 3), 'c': C('slate', 4)})
        else:
            stuck(c, x - 1, y - 24, DAVY, DAVY_KEY)
    return done(c, p, d, smoke, [37, y - 17])


def iron_thatch():
    """Straw as black as the coal, new where the rain came in; and a winding wheel for the sweet peas to climb."""
    c, p = plot(5, 3)
    y = p.y
    yy, xx = grid_of(c)
    drystone(c, p.x0 + 1, y - 40, p.x1 - 1, y, 61, 3)
    window(c, 20, y - 23, GRATE, key=IRON)
    m, _, edge = straw(c, 4, 99, 14, y - 30, 63, brows=[(52, 14, 5)], hip=20, ramp='blackstraw', sun=.1)
    c.shade(m & (yy < edge - 5), -1)
    c.c = np.where(m & (c.c // 8 == RAMP['timber']), C('blackstraw', 4), c.c)  # new rods on old straw
    st, up = noise(c.h, c.w, 1.3, 64, 10), noise(1, c.w, 2, 65)[0]
    new = m & (yy > 26 + 3 * up) & (yy < 42 + 8 * up) & (xx > 21 + 3 * noise(c.h, 1, 1, 66, 3)[:, :1]) & (xx < 43 + 4 * noise(c.h, 1, 1, 67, 3)[:, :1])
    c.fill(new, 'thatch', np.where(st > .6, 4, np.where(st < .25, 2, 3)))
    c.shade(move(new, 0, 1) & ~new & m, -1)
    smoke = chimney(c, 70, 3, 25, 68); remade(c, 68, 3, 85, 25, 'basalt')
    d = mine_door(c, p.door(2), y, 'rust', 8)
    lamp = hang(c, 41, y - 26, DAVY, DAVY_KEY, left=True)
    r, turn = np.hypot(xx - 80, yy - (y - 10)), np.degrees(np.arctan2(yy - (y - 10), xx - 80)) % 60
    wheel = Cel(c.w, c.h)
    wheel.fill((r < 10) & (r > 7), 'slate', np.where(xx + yy < 80 + y - 14, 4, np.where(xx + yy < 80 + y - 4, 3, 2)))
    wheel.fill((r <= 7) & (np.minimum(turn, 60 - turn) * r < 48), 'slate', 3); wheel.fill(r < 2.3, 'rust', 4)
    wheel.outline(); c.put(wheel, 0, 0)
    leafy(c, [(90, y - 3, 3, 14), (89, y - 9, 2.5, 10), (86, y - 15, 2.6, 10), (81, y - 18, 2.4, 8), (76, y - 19, 1.6, 4), (86, y - 1, 2, 6)], 69)
    for a, b, k in ((88, 5, 0), (91, 9, 1), (85, 13, 0), (88, 17, 1), (81, 19, 0), (76, 20, 1), (90, 1, 0)):
        ramp = ('petal', 'lilac')[k]
        c.rect(a, y - b, a + 1, y - b, C(ramp, 3)); c.rect(a, y - b + 1, a + 1, y - b + 1, C(ramp, 2))
    return done(c, p, d, [smoke], lamp)


# ---- Greyhold

LANCET = '''
...SSS...
..SkkkD..
.SkgGkkD.
.SkGhgkD.
.SkhGgkD.
.SkGgdkD.
.SkkkkkD.
.SkGhgkD.
.SkhGgkD.
.SkGgdkD.
.SkggdkD.
.SkgddkD.
SSSSSSSSS
DDDDDDDDD'''.split()
SLOT = '''
.SS.
SkkD
SkGD
SkgD
SkGD
SkgD
SkgD
SkdD
SkdD
SSSS'''.split()
DRESSED = dict(GLASS, S=C('stone', 5), D=C('stone', 1))
TOWER = '''
y.y.y
yyyyy
.yzz.
.ykz.
.ykz.
yyzzz'''.split()


def banner(cel, x, y, w, h, late=0, ramp='red'):
    """The garrison's cloth, hung from a rod: folds, a gold hem, the tower. Returns its box, for the wind."""
    for i in range(w):
        t = (3, 3, 2, 2, 3, 2, 2, 1, 2, 1, 1, 1)[i * 12 // w] - late
        tail = round(4 * (1 - abs(i - (w - 1) / 2) / (w / 2)))
        cel.rect(x + i, y, x + i, y + h - 1 - tail, C(ramp, t))
        cel.rect(x + i, y + h - 3 - tail, x + i, y + h - 2 - tail, C('flame', 2 - (i > w * .6)))
    cel.rect(x - 1, y - 1, x + w, y - 1, C('timber', 4)); cel.rect(x, y, x + w - 1, y, C(ramp, 1))
    cel.map(x + w // 2 - 2, y + h // 3, TOWER, {'y': C('flame', 3), 'z': C('flame', 2), 'k': C(ramp, 0)})
    return [x - 1, y, w + 2, h]


def crenels(cel, x0, x1, y, base=3, merlon=7, gap=5, tall=7):
    """The teeth of a wall whose top is row `y`; evenly set, whole at both ends."""
    n = max(1, round((x1 - x0 + 1 + gap) / (merlon + gap)))
    for i in range(n):
        a = x0 + round(i * (x1 - x0 + 1 - merlon) / max(1, n - 1)); b = a + merlon - 1
        cel.rect(a, y - tall, b, y, C('stone', base)); cel.rect(a, y - tall, b, y - tall + 1, C('stone', base + 2)); cel.rect(a, y - tall, a, y, C('stone', base + 1))
        cel.rect(b, y - tall + 1, b, y, C('stone', base - 1)); cel.rect(a, y - tall + 2, b, y - tall + 2, C('stone', base - 1))


def corbels(cel, x0, x1, y, base=3):
    """The row of little arches under a wall's overhang: `y` its top row; 6 px high."""
    cel.rect(x0, y, x1, y + 1, C('stone', base + 1)); cel.rect(x0, y + 2, x1, y + 5, C('stone', 0))
    for x in range(x0, x1 - 2, 6):
        cel.rect(x, y + 2, x + 2, y + 4, C('stone', base)); cel.rect(x, y + 2, x, y + 5, C('stone', base + 1)); cel.rect(x + 2, y + 2, x + 2, y + 4, C('stone', base - 1))


def cone(cel, cx, top, foot, half, seed):
    """A witch's hat of slates."""
    yy, xx = grid_of(cel)
    f = np.clip((yy - top) / (foot - top), 0, 1)
    hw = 1 + (half - 1) * f ** 1.12
    sag = np.round(2.5 * np.sqrt(np.clip(1 - ((xx - cx) / half) ** 2, 0, 1)))
    m = (yy >= top) & (yy <= foot + sag - 1) & (np.abs(xx - cx) <= hw)
    u = (xx - cx) / np.maximum(hw, 1)
    base = SUNNY['slate'] + .8 - (u + 1) * 1.25 + (noise(cel.h, cel.w, 9, seed) - .5) * .6
    tiled(cel, m, yy - top - sag * f + 6, u * half * 1.15 + 60, base, seed + 1, 'slate', .6, SLATE)
    cel.shade(m & ~move(m, 0, -1), -2)
    cel.rect(cx - 1, top - 4, cx, top, C('flame', 2)); cel.rect(cx - 1, top - 4, cx - 1, top - 1, C('flame', 4))
    return m


def drum(cel, cx, half, y0, y1, seed, base=3):
    """A round tower's wall."""
    yy, xx = grid_of(cel)
    ashlar(cel, cx - half, y0, cx + half, y1, seed, base, 7, 12)
    m = (xx >= cx - half) & (xx <= cx + half) & (yy >= y0) & (yy <= y1)
    u = (xx - cx) / half + (noise(cel.h, cel.w, 6, seed, 4) - .5) * .2
    cel.shade(m & (u < -.35), 1); cel.shade(m & (u > .35), -1); cel.shade(m & (u > .78), -1)


CLOAK = '''
.....t.....
....abc....
...abbbc...
...abgbc...
..aabcbbc..
..abbcbbc..
..abccbcc..
.aabcbbcbc.
.abbcbbcbc.
.abccbbcbcc
aabcbbbcbbc
abb.bbc.bc.'''.split()


def pennant(cel, x, y):
    """On its pole, `x`, `y` the pole's top; it flies to the right."""
    cel.map(x + 1, y, ('aab....', 'aaabb..', 'aaabbbb', 'aaabb..', 'aab....'), {'a': C('red', 3), 'b': C('red', 2)})
    return [x, y, 9, 6]


CREST = '''
aaaaaaaaaaaa
abbbbbbccccd
abybybyccccd
abyyyyyccccd
abbyzzcccccd
abbyzzcccccd
abyyzzzccccd
.abbbbccccd.
.abbbbcccdd.
..abbbcccd..
...abbccd...
....addd....'''.split()


def keep():
    """The old keep, and the small proud castle the garrison built round its knees. A sentry's cloak dries on the wall."""
    c, p = plot(9, 5, 60)
    y, cx = p.y, p.door(4)
    yy, xx = grid_of(c)
    # the old keep behind
    ashlar(c, 56, 30, 112, 90, 71, 3, 6, 11)
    c.shade((xx >= 98) & (xx <= 112) & (yy >= 30) & (yy < 90), -1); c.shade((xx >= 56) & (xx < 62) & (yy >= 30) & (yy < 90), 1)
    m, _, _ = pitch(c, 60, 108, 9, 27, 72, sag=0, hip=17)
    tiled(c, m, yy - 9, xx, 4.0 - (xx - 60) / 48 * 1.8, 73, 'slate', .6, SLATE)
    c.rect(77, 7, 91, 9, C('slate', 4)); c.rect(77, 9, 91, 9, C('slate', 2))
    corbels(c, 54, 114, 30); crenels(c, 54, 114, 30, 3, 7, 6, 6)
    c.rect(84, 2, 84, 8, C('timber', 4))
    sway = [pennant(c, 84, 2)]
    for x in (65, 80, 95):
        window(c, x, 41, LANCET, key=DRESSED)
    leafy(c, [(60, 67, 5, 26), (58, 58, 3.6, 18), (57, 49, 3, 12), (62, 43, 2.4, 8), (70, 71, 4, 16), (64, 60, 2.4, 8)], 74, (2, 3, 4))
    # the wall, and its towers
    ashlar(c, 34, 80, 133, y, 75, 3, 7, 14)
    c.shade((yy > y - 5) & (xx >= 34) & (xx <= 133), -1)
    crenels(c, 36, 131, 80, 3, 7, 5, 7)
    c.rect(34, 81, 133, 82, C('stone', 5)); c.rect(34, 83, 133, 83, C('stone', 1))
    for k, x in enumerate((26, 141)):
        drum(c, x, 14, 62, y, 76 + k)
        corbels(c, x - 16, x + 16, 58)
        c.shade((np.abs(xx - x) <= 16) & (xx > x + 6) & (yy >= 58) & (yy < 64), -1)
        ashlar(c, x - 16, 48, x + 16, 57, 78 + k, 3, 5, 9)
        c.shade((xx >= x - 16) & (xx < x - 6) & (yy >= 48) & (yy < 58), 1); c.shade((xx <= x + 16) & (xx > x + 6) & (yy >= 48) & (yy < 58), -1)
        c.shade((np.abs(xx - x) <= 16) & (yy >= 48) & (yy < 53), -1)
        cone(c, x, 13, 47, 19, 80 + k)
        window(c, x - 2, 74, SLOT, key=DRESSED); window(c, x - 6 if k else x + 1, 100, SLOT, key=DRESSED)
        c.rect(x, 3, x, 8, C('timber', 4)); sway.append(pennant(c, x, 3))
    # the gate
    ashlar(c, 60, 72, 107, y, 82, 4, 7, 13)
    c.shade((xx > 96) & (xx <= 107) & (yy >= 72), -1)
    corbels(c, 58, 109, 72, 4); crenels(c, 58, 109, 72, 4, 8, 6, 8)
    c.shade((xx > 107) & (xx < 113) & (yy > 84), -1)
    gate = ((np.abs(xx - cx + .5) < 11) & (yy >= y - 22) & (yy <= y)) | (np.hypot(xx - cx + .5, (yy - (y - 22)) * 1.05) < 11) & (yy <= y - 22)
    far = np.hypot(xx - cx + .5, yy - (y - 22))
    arch = (far < 16.6) & (yy < y - 22) | (np.abs(xx - cx + .5) < 16) & (yy >= y - 22) & (yy <= y)
    turn = np.degrees(np.arctan2(y - 22 - yy, cx - .5 - xx))  # 0 at its left foot, 180 at its right
    stone = np.where(yy < y - 22, 40 + (turn + 10) // 20, (yy - y) // 6)
    c.fill(arch, 'stone', 1)
    ring = arch & move(arch, 0, 1) & move(arch, 1, 0) & move(arch, -1, 0) | arch & (yy > y - 3)
    c.fill(ring, 'stone', np.where(xx < cx + 3, 5, 4) - (stone % 2 == 0))
    c.fill(ring & ((stone != move(stone, 1, 0)) & (yy < y - 22) | (stone != move(stone, 0, 1)) & ((yy >= y - 22) | (np.abs(xx - cx) > 10))), 'stone', 2)
    c.fill(grow(gate) & (yy <= y), 'stone', 0)
    # the hall behind it: flags, a runner, a fire at the far end
    c.fill(gate, 'ink', 0)
    far = (yy - (y - 13)) / 13  # now 0 at the back of the floor, 1 on the sill
    floor = gate & (yy >= y - 13)
    c.fill(floor, 'stone', np.where(far > .55, 1, 0))
    runner = floor & (np.abs(xx - cx + .5) < 3 + 3.6 * far)
    c.fill(runner, 'red', np.where(far > .6, 2, np.where(far > .25, 1, 0))); c.fill(runner & ~move(runner, 1, 0) | runner & ~move(runner, -1, 0), 'flame', np.where(far > .6, 2, 0))
    c.rect(cx - 2, y - 17, cx + 1, y - 14, C('flame', 0)); c.rect(cx - 1, y - 16, cx, y - 14, C('flame', 2))
    warm = np.hypot((xx - cx + .5) / 12, (yy - y + 15) / 15) + (noise(c.h, c.w, 4, 83) - .5) * .4
    c.glow = np.where(gate, np.where(warm < .45, C('flame', 4), np.where(warm < .8, C('flame', 3), np.where(warm < 1.2, C('flame', 2), C('flame', 1)))), c.glow)
    c.glow = np.where(runner, C('red', 2), c.glow)
    bars = Cel(c.w, c.h)  # the portcullis, never quite down
    for x in range(cx - 10, cx + 11, 4):
        r = y - 24 + (abs(x - cx) < 7) * 2
        bars.rect(x, y - 33, x, r, C('slate', 4)); bars.rect(x + 1, y - 33, x + 1, r - 1, C('slate', 2))
    for r in (y - 31, y - 27):
        bars.rect(cx - 11, r, cx + 10, r, C('slate', 3))
    c.c = np.where(bars.a & gate, bars.c, c.c); c.glow = np.where(bars.a & gate, C('timber', 1), c.glow)
    c.rect(cx - 17, y - 2, cx + 16, y, C('stone', 3)); c.rect(cx - 16, y - 2, cx + 15, y - 2, C('stone', 5)); c.rect(cx - 16, y - 1, cx + 15, y - 1, C('stone', 4))
    stuck(c, cx - 7, y - 56, CREST, {'a': C('flame', 3), 'd': C('hair', 2), 'b': C('red', 2), 'c': C('red', 1), 'y': C('flame', 3), 'z': C('flame', 2)})
    lamp = hang(c, cx + 17, y - 26, TURRET, TURRET_KEY); hang(c, cx - 18, y - 26, TURRET, TURRET_KEY, left=True)
    for x, r, n in ((13, y, 7), (22, y, 4), (128, y, 6), (148, y, 5), (36, 81, 5), (100, y, 4)):
        moss(c, x, r, n)
    c.line(113, 62, 126, 64, C('timber', 4))
    sway.append([113, 62, 13, 14])
    stuck(c, 113, 62, CLOAK, {'a': C('slate', 3), 'b': C('slate', 2), 'c': C('slate', 1), 'g': C('gilt', 3), 't': C('timber', 4)})
    return done(c, p, [cx - 10, y - 30, cx + 9, y], [], lamp, sway=sway)


def pot(cel, x, y, seed, ramp='red'):
    """Somebody's helmet, turned over, with earth in it. `y`: its last row."""
    leafy(cel, [(x + 4, y - 7, 3, 12)], seed)
    for a, b in ((1, 9), (5, 10), (7, 7)):
        cel.rect(x + a, y - b, x + a + 1, y - b, C(ramp, 3)); cel.rect(x + a, y - b + 1, x + a + 1, y - b + 1, C(ramp, 2))
    cel.map(x, y - 5, ('aaabbbbcc', '.aabbbcc.', '.abbbbcc.', '..abbcc..', '...bcc...'), {'a': C('slate', 5), 'b': C('slate', 3), 'c': C('slate', 2)})
    cel.rect(x, y - 5, x + 8, y - 5, C('flame', 2)); cel.rect(x, y - 5, x + 3, y - 5, C('flame', 3))


def shield(cel, cx, cy):
    """Round, quartered in gold, 13 across."""
    yy, xx = grid_of(cel)
    d = np.hypot(xx - cx, yy - cy)
    one = Cel(cel.w, cel.h)
    late = xx + yy > cx + cy
    one.fill(d <= 6, 'slate', np.where(late, 2, 4)); one.fill(d <= 4.6, 'red', np.where(late, 1, 2)); one.fill((d <= 4.6) & ((np.abs(xx - cx) < 1) | (np.abs(yy - cy) < 1)), 'flame', np.where(late, 2, 3))
    one.fill(d <= 1.6, 'flame', 3)
    one.outline(); cel.put(one, 0, 0)


def spear(cel, x, y0, y1, lean, broom=False):
    """Its foot at `x`, `y1`; it leans `lean` px a row. A broom is the same thing, better employed."""
    one = Cel(cel.w, cel.h)
    for y in range(y0, y1 + 1):
        a = round(x + (y1 - y) * lean)
        one.dot(a, y, C('timber', 5)); one.dot(a + 1, y, C('timber', 3))
    a = round(x + (y1 - y0) * lean)
    if broom:
        one.map(a - 3, y0 - 7, ('.bb.bb.', 'abbabbc', 'aabbabc', 'aababbc', '.aabbc.', '..rrr..', '..abc..'), {'a': C('thatch', 5), 'b': C('thatch', 4), 'c': C('thatch', 2), 'r': C('red', 2)})
    else:
        one.map(a - 2, y0 - 7, ('..a...', '..ab..', '.aabb.', '.aabb.', '.aabb.', '..ab..', '..cd..'), {'a': C('slate', 5), 'b': C('slate', 3), 'c': C('flame', 3), 'd': C('hair', 1)})
    one.outline(); cel.put(one, 0, 0)


def slates(cel, x0, x1, top, foot, seed, sag=1.5, hip=4):
    """A slope of blue slates, its ridge of lead."""
    yy, xx = grid_of(cel)
    m, line, f = pitch(cel, x0, x1, top, foot, seed, sag, hip)
    base = 4 - (xx - x0) / (x1 - x0) * 1.3 - f * .6 + (noise(cel.h, cel.w, 28, seed, 13) - .5) * 1.1
    tiled(cel, m, yy - line, xx - x0, base, seed + 1, 'slate', np.clip(.15 + .8 * noise(cel.h, cel.w, 20, seed + 2, 12), 0, 1), SLATE)
    if hip > 8:
        cel.shade(m & (xx > x1 - (hip + 7) * (1 - f) - 4), -1)
    cel.fill((yy > foot) & (yy <= foot + 1) & (xx > x0) & (xx < x1), 'ink', 0)
    eave(cel, x0, x1, foot + 1, seed)
    for x in range(x0 + hip - 1, x1 - hip + 2):
        for j in range(3):
            cel.dot(x, line[0, x] - 2 + j, C('slate', 5 - j - (x > (x0 + x1) / 2) - ((x - x0) % 11 == 0)))
    return m, line


def guard_a():
    """The watch's west house: boards built out over the wall to look down from. Two spears and a broom."""
    c, p = plot(4, 3)
    y, cx = p.y, p.door(2)
    yy, xx = grid_of(c)
    ashlar(c, 15, 52, 72, y, 91, 3, 7, 13)
    c.shade((yy > y - 4) & (xx >= 15) & (xx <= 72), -1)
    boards(c, 10, 34, 77, 55, 92, 'timber', 3, 6)
    c.shade((yy >= 34) & (yy < 55) & (xx > 58) & (xx <= 77), -1)
    for x in (17, 38, 59):
        c.map(x, 42, ('TTTTTTTTTTTT', 'TkkkkkkkkkkR', 'TkoooooooqkR', 'TkooqooooqkR', 'TkooqooooqkR', 'SSSSSSSSSSSS'), GLASS)
    beam(c, 9, 53, 78, 53, 4); beam(c, 9, 35, 78, 35, 3)
    c.shade((yy > 56) & (yy < 63) & (xx >= 15) & (xx <= 72), -1); c.shade((yy > 56) & (yy < 60) & (xx >= 15) & (xx <= 72), -1)
    for x in range(15, 73, 14):
        beam(c, x, 57, x, 62, 3)
    slates(c, 5, 82, 10, 34, 93, 1, 24)
    for x in (28, 58):
        c.rect(x, 5, x + 1, 9, C('flame', 2)); c.rect(x, 5, x, 7, C('flame', 4))
    d = guard_door(c, cx, y, 'red')
    lamp = hang(c, cx + 12, y - 26, TURRET, TURRET_KEY)
    for x, broom in ((18, False), (25, False), (32, True)):
        spear(c, x, y - 21, y - 1, 0, broom)
    c.rect(15, y - 17, 36, y - 16, C('timber', 4)); c.rect(15, y - 15, 36, y - 15, C('timber', 0))  # the rack
    shield(c, 23, y - 6)
    return done(c, p, d, [], lamp)


BELL = '''
....k....
...abb...
..aabbc..
..aabbc..
..aabbc..
..aabbc..
.aaabbcc.
aaaabbccc
bbbbbcccc
....k....'''.split()


def guard_b():
    """Its east house: a bell, a turret to keep out of the rain in, and an old boot to ring with."""
    c, p = plot(4, 3)
    y, cx = p.y, p.door(2)
    yy, xx = grid_of(c)
    ashlar(c, 14, 34, 73, y, 101, 3, 7, 13)
    c.shade((yy > y - 4) & (xx >= 14) & (xx <= 73), -1); c.shade((xx > 66) & (xx <= 73) & (yy > 40), -1)
    corbels(c, 12, 75, 34); crenels(c, 12, 60, 34, 3, 7, 5, 7)
    # the bell, under its own little roof
    c.rect(19, 13, 20, 33, C('timber', 4)); c.rect(21, 13, 21, 33, C('timber', 1)); c.rect(35, 13, 36, 33, C('timber', 3)); c.rect(37, 13, 37, 33, C('timber', 1))
    c.rect(17, 14, 39, 15, C('timber', 4)); c.rect(17, 16, 39, 16, C('timber', 1))
    for j in range(9):
        c.rect(27 - j * 14 // 8 - 1, 5 + j, 28, 5 + j, C('slate', 4 - (j % 4 == 3))); c.rect(29, 5 + j, 29 + j * 14 // 8 + 1, 5 + j, C('slate', 2 - (j % 4 == 3)))
    stuck(c, 23, 15, BELL, {'a': C('flame', 3), 'b': C('flame', 2), 'c': C('hair', 1), 'k': C('slate', 1)})
    # the turret at the corner
    drum(c, 68, 10, 28, 52, 102, 3)
    for j in range(8):
        c.rect(58 + j, 53 + j, 78 - j, 53 + j, C('stone', (4, 2, 3, 2, 3, 2, 1, 1)[j]))
    cone(c, 68, 8, 29, 14, 103)
    window(c, 65, 35, SLOT, key=DRESSED)
    c.rect(68, 2, 68, 6, C('timber', 4))
    sway = [pennant(c, 68, 2)]
    window(c, cx - 13, 38, LANCET, key=DRESSED)
    d = guard_door(c, cx, y, 'red')
    lamp = hang(c, cx + 12, y - 24, TURRET, TURRET_KEY)
    c.rect(33, 27, 33, y - 16, C('timber', 4)); c.rect(34, 27, 34, y - 16, C('timber', 1))
    stuck(c, 30, y - 17, ('.aab...', '.aab...', '.aab...', '.aabb..', '.aabbbb', '.kkkkkk'), {'a': C('timber', 3), 'b': C('timber', 2), 'k': C('timber', 0)})
    return done(c, p, d, [], lamp, sway=sway)


def guard_town():
    """Pixelheim's own guardhouse: a shed, and then it was promoted. New slates but for one patch, a red door far too good for it, a bell to
    ring for supper, and the spears where anybody can see that there are two, and a broom."""
    c, p = plot(4, 2, 46)
    y, cx = p.y, p.door(2)
    yy, xx = grid_of(c)
    boards(c, 17, 36, 71, y - 8, 131, 'timber', 3, 6)
    ashlar(c, 16, y - 9, 72, y, 132, 3, 5, 11)
    c.shade((xx > 62) & (xx <= 72) & (yy > 36), -1); c.shade((yy > y - 3) & (xx >= 16) & (xx <= 72), -1)
    for x in (16, 69):
        beam(c, x, 36, x, y - 9, 4)
    slates(c, 9, 80, 15, 38, 133, 2, 14)
    c.rect(60, 27, 68, 33, C('timber', 3)); c.rect(60, 27, 68, 27, C('timber', 4)); c.rect(60, 30, 68, 30, C('timber', 1)); c.rect(68, 27, 68, 33, C('timber', 1))
    c.rect(22, 5, 23, 16, C('timber', 4)); c.rect(34, 5, 35, 16, C('timber', 2)); c.rect(19, 2, 38, 3, C('slate', 4)); c.rect(30, 2, 38, 3, C('slate', 2)); c.rect(19, 4, 38, 4, C('ink', 0))
    stuck(c, 24, 4, BELL[1:], {'a': C('flame', 3), 'b': C('flame', 2), 'c': C('hair', 1), 'k': C('slate', 1)})
    d = guard_door(c, cx, y, 'red')
    lamp = hang(c, cx + 11, y - 24, TURRET, TURRET_KEY)
    for x, broom in ((19, False), (25, False), (31, True)):
        spear(c, x, y - 17, y - 1, 0, broom)
    c.rect(17, y - 13, 34, y - 12, C('timber', 4)); c.rect(17, y - 11, 34, y - 11, C('timber', 0))
    return done(c, p, d, [], lamp)


def steps(cel, x, y0, y1, w, late=0):
    """A stepped gable seen from its end: a stair of blocks up to the ridge."""
    for r in range(y0, y1, 7):
        cel.rect(x, r, x + w - 1, r + 6, C('stone', 3 - late)); cel.rect(x, r, x + w - 1, r + 2, C('stone', 5 - late)); cel.rect(x + w - 1, r, x + w - 1, r + 6, C('stone', 1)); cel.rect(x, r + 6, x + w - 1, r + 6, C('stone', 1))
        cel.rect(x, r, x, r + 5, C('stone', 4 - late))


def grey_house():
    """The cook's: moss and slates between two stepped gables, geraniums in two old helmets."""
    c, p = plot(5, 3)
    y, cx = p.y, p.door(2)
    ashlar(c, 13, 48, 90, y, 111, 3, 7, 14)
    c.shade((grid_of(c)[0] > y - 4) & (grid_of(c)[1] >= 13) & (grid_of(c)[1] <= 90), -1)
    window(c, 17, y - 25, LANCET, key=DRESSED); window(c, 28, y - 25, LANCET, key=DRESSED); window(c, 76, y - 25, LANCET, key=DRESSED)
    slates(c, 12, 91, 15, y - 33, 113, 1.5, 2)
    steps(c, 9, 11, y - 32, 8); steps(c, 87, 11, y - 32, 8, 1)
    for x, r, n in ((19, 53, 7), (47, 46, 5), (63, 53, 6), (80, 39, 5)):
        moss(c, x, r, n)
    smoke = chimney(c, 72, 3, 20, 114, 12)
    d = guard_door(c, cx, y, 'blue')
    lamp = hang(c, cx + 12, y - 26, TURRET, TURRET_KEY)
    pot(c, 76, y, 115); pot(c, 22, y, 116, 'petal')
    return done(c, p, d, [smoke], lamp)


def grey_house_b():
    """The sergeant's: its stepped gable to the street, his colours over the door, leeks in three helmets."""
    c, p = plot(5, 3)
    y, cx = p.y, p.door(2)
    yy, xx = grid_of(c)
    front, dx, sun, lee = gable_front(c, cx, 13, 42, 11, .92)
    for m, lit in ((sun, 4.2), (lee, 2.4)):
        tiled(c, m, dx, front - yy + 40, lit - dx / 42 * .8, 120, 'slate', .6, SLATE)
    tall = [(0, 7), (1, 13), (2, 19), (3, 25), (4, 31), (5, 37)]
    face = np.zeros((c.h, c.w), bool)
    for k, half in tall:
        face |= (dx <= half) & (yy >= 11 + k * 7)
    face &= yy <= y
    keep = Cel(c.w, c.h); ashlar(keep, cx - 37, 11, cx + 37, y, 121, 3, 7, 14)
    c.c = np.where(face, keep.c, c.c)
    c.shade(face & (yy > y - 4), -1); c.shade(face & (xx > cx + 26), -1)
    top = face & ~move(face, 0, 1)
    for j, t in enumerate((5, 5, 1)):
        c.fill(move(top, 0, j) & face, 'stone', t - (xx > cx) * (j < 2))
    window(c, cx - 11, 26, LANCET, key=DRESSED); window(c, cx + 1, 26, LANCET, key=DRESSED)
    window(c, 21, y - 26, LANCET, key=DRESSED); window(c, 74, y - 26, LANCET, key=DRESSED)
    d = guard_door(c, cx, y, 'timber')
    sway = [banner(c, cx - 5, 42, 10, 14)]
    lamp = hang(c, cx + 12, y - 26, TURRET, TURRET_KEY)
    for k, x in enumerate((16, 26, 77)):
        pot(c, x, y, 125 + k, 'plaster')
    return done(c, p, d, [], lamp, sway=sway)


# ---- Frostgate


def logs(cel, x0, y0, x1, y1, seed, base=3):
    """Round logs lying one on the other: a lit back, a dark seam, a knot now and then; at the corners, their cut ends."""
    g = rng(seed)
    for y in range(y0, y1 + 1, 6):
        t = base + int(g.choice([0, 0, 0, 0, 1, -1]))
        for j, k in enumerate((0, 1, 0, 0, -1, -2)):
            if y + j <= y1:
                cel.rect(x0, y + j, x1, y + j, C('timber', t + k))
        if y + 2 <= y1:  # the light runs along some of its back
            a = x0 + int(g.integers(0, max(1, (x1 - x0) // 2)))
            cel.rect(a, y + 1, min(x1, a + int(g.integers(8, 26))), y + 1, C('timber', t + 2))
            a = int(g.integers(x0 + 3, x1 - 3))
            cel.rect(a, y + 2, a + 2, y + 3, C('timber', t - 1)); cel.dot(a + 1, y + 2, C('timber', t - 2))
        if y + 5 <= y1 + 1:
            for x, late in ((x0 - 3, 0), (x1 - 3, 1)):
                cel.map(x, y, ('ebbbbe', 'baaaac', 'baddac', 'baadac', 'caaaac', 'ecccce'), {'a': C('timber', 5 - late), 'b': C('timber', 3 - late), 'c': C('timber', 1), 'd': C('timber', 3), 'e': C('timber', 0)})


def lobes(n, base, seed, x0, x1, deep=(2, 6), wide=(5, 10)):
    """Where snow ends: round lips of all sizes, side by side. A row for each of `n` columns."""
    g, out, x = rng(seed), np.full(n, float(base)), x0
    xs = np.arange(n)
    while x < x1:
        r, d = g.uniform(*wide), g.uniform(*deep)
        out = np.maximum(out, base + d * np.sqrt(np.clip(1 - ((xs - x - r) / r) ** 2, 0, 1)))
        x += r * 1.7
    return out


def snow(cel, mask, seed):
    """A thick coat: bright on its back, blue in its hollows, bluer still under its lip."""
    down, up, right = reach(mask, 'down'), reach(mask, 'up'), reach(mask, 'right')
    soft, fine = noise(cel.h, cel.w, 17, seed, 8), noise(cel.h, cel.w, 5, seed + 1, 3)
    t = np.where(soft > .62, 5, np.where(soft < .34, 3, 4))
    t = np.where(right < 4 + 7 * fine, np.minimum(t, 3), t)
    t = np.where(down <= 5 + 3 * fine, np.minimum(t, 3), t)
    t = np.where(up <= 2, 5 - (right < 9), t)
    t = np.where(down <= 3, 2, np.where((down <= 4) & (fine > .5), 2, t))
    t = np.where(down <= 1, 1, t)
    cel.fill(mask, 'snow', tidy(t, mask, 2))


def icicles(cel, foot, xs, seed):
    """Under the eave; `foot`: the row they hang from, a number or one a column."""
    g = rng(seed)
    for x in xs:
        n, y = int(g.integers(2, 8)), int(foot if np.isscalar(foot) else foot[x])
        for j in range(n):
            cel.dot(x, y + j, C('snow', 4 if j < n - 1 else 5))
            if n > 4 and j < n - 3:
                cel.dot(x + 1, y + j, C('snow', 2))


def snow_slope(c, x0, x1, top, foot, seed, thick=5):
    """A front slope of dark shakes under its winter."""
    yy, xx = grid_of(c)
    m, line, f = pitch(c, x0, x1, top, foot, seed, 2, 5)
    tiled(c, m, yy - line, xx, 2.9 - (xx - x0) / (x1 - x0) * 1.1, seed + 1, 'timber', .7, SLATE)
    c.fill((yy > foot) & (yy <= foot + 1) & (xx > x0) & (xx < x1), 'ink', 0)
    eave(c, x0, x1, foot + 1, seed, 7)
    x = np.arange(c.w)
    end = np.clip(np.minimum(x - x0 - 3, x1 - 3 - x) / 13, 0, 1)
    crest = line[0] - thick + 10 * (1 - np.sqrt(1 - (1 - end) ** 2)) + 1.3 * np.sin(x / 7 + seed)
    lip = lobes(c.w, foot - 6, seed + 2, x0 - 2, x1 - 4)
    s = (yy >= crest) & (yy <= lip) & (xx >= x0 - 1 + 4 * (1 - f)) & (xx <= x1 + 1 - 4 * (1 - f))
    c.shade(move(s, 0, 2) & ~s & m, -1)
    snow(c, s, seed + 3)


HEARTH = '''
TTTTTTTTTTTTTTR
TkkkkkktkkkkkkR
TkhGgGgtgghGgkR
TkGggghtghGggkR
TkgggGgtGggGdkR
TtttttttttttttR
TkGggGdthGgGgkR
TkgGgggtGggGdkR
TkggGddtgggddkR
wwwwwwwwwwwwwwwv
WWWWWWWWWWWWWWWv
.vvvvvv.vvvvvvv.'''.split()  # a window with the snow on its sill
SNOWED = dict(GLASS, w=C('snow', 5), W=C('snow', 4), v=C('snow', 2))
ROBIN = '''
..bbb..
.bkbbb.
yrrbbbb
.rrrbbbb
.rrrbb.b
..wwb...
..o.o...'''.split()
ROBIN_KEY = {'b': C('timber', 3), 'k': INK, 'r': C('hair', 2), 'w': C('plaster', 4), 'y': C('flame', 2), 'o': C('timber', 1)}


def woodpile(cel, x, y, n, rows, seed):
    """Split logs, their ends to us, and a loaf of snow on top. `y`: its last row."""
    g = rng(seed)
    for r in range(rows):
        for k in range(n - r % 2):
            a, b, t = x + k * 6 + r % 2 * 3, y - 5 - r * 5, int(g.integers(0, 2))
            cel.map(a, b, ('.bbbb.', 'baaaac', 'baadac', 'badaac', 'caaacc', '.cccc.'), {'a': C('timber', 5 - t), 'b': C('timber', 3), 'c': C('timber', 1), 'd': C('timber', 3 - t)})
    yy, xx = grid_of(cel)
    top = y - rows * 5 + 1
    snow(cel, ellipse(cel.h, cel.w, x + n * 3 - .5, top, n * 3 + 1.5, 5.5) & (yy <= top + 1 + (np.sin(xx * .9) > .2)), seed)


SKIS = '''
..a...a......
.ab..ab......
abc.abc......
abc.abc....k.
abc.abc...k.k
www.www...kkk
rrs.rrs....t.
www.www....t.
abc.abc....t.
abc.abc....t.
abc.abc....t.
abc.abc....t.
kkk.kkk....t.
kiikiik....t.
kkk.kkk....t.
abc.abc....t.
abc.abc....t.
abc.abc....t.
abc.abc....t.
abc.abc...iii
abc.abc..i.t.i
abc.abc...iii
abc.abc....t.
abc.abc....t.
abc.abc....t.'''.split()
SKIS_KEY = {'a': C('blue', 5), 'b': C('blue', 4), 'c': C('blue', 2), 'w': C('plaster', 5), 'r': C('red', 3), 's': C('red', 1), 'k': C('timber', 0), 'i': C('slate', 4), 't': C('timber', 5)}


def frost_house():
    """Deep eaves, deeper snow; skis by the door, and a wreath on it because it is always nearly winter's end."""
    c, p = plot(5, 3)
    y, cx = p.y, p.door(2)
    yy, xx = grid_of(c)
    top, half, back, steep = 29, 47, 15, .66
    front, dx, sun, lee = gable_front(c, cx, top, half, back, steep)
    logs(c, 17, y - 29, 86, y - 4, 131, 3)
    rubble(c, 14, y - 4, 89, y, 132, 3, 4)
    face = (yy > front + 2) & (dx <= 36) & (yy < y - 29)
    keep = Cel(c.w, c.h); boards(keep, 10, 25, 94, y - 29, 133, 'timber', 3, 6)
    c.c = np.where(face, keep.c, c.c)
    c.shade(face & (yy < front + 9), -1)
    beam(c, 15, y - 31, 88, y - 31, 4)
    c.shade((yy > y - 28) & (yy < y - 22) & (xx >= 14) & (xx <= 89), -1)
    rakes(c, cx, top, half, steep, ((4, 3, 2, 0), (3, 2, 1, 0)))
    for i in range(6, half - 2, 7):  # the boards are cut in points
        for s in (-1, 1):
            a = round(i * steep)
            c.rect(cx + s * i - 1, top + a + 3, cx + s * i + 1, top + a + 4, C('timber', 3 if s < 0 else 2)); c.dot(cx + s * i, top + a + 5, C('timber', 2 if s < 0 else 1))
    x = np.arange(c.w)
    soft = top + np.sqrt((x - cx) ** 2 + 30) * steep
    lip = lobes(c.w, 0, 134, 4, 98, (1.5, 4.5), (5, 9)) + front[0] - 3
    end = np.clip(np.minimum(x - 3, 101 - x) / 8, 0, 1)
    s = (yy >= soft - back - 9 + 9 * (1 - np.sqrt(1 - (1 - end) ** 2))) & (yy <= lip) & (np.abs(xx - cx) <= half + 1)
    c.fill((sun | lee), 'timber', 1)
    snow(c, s, 135)
    c.shade(s & (xx > cx + 2) & (yy > soft - back - 5), -1)
    icicles(c, front[0] + 4, (7, 9, 14, 21, 88, 95, 97), 136)
    window(c, cx - 5, 42, ATTIC)
    window(c, 21, y - 23, HEARTH, key=SNOWED)
    d = snow_door(c, cx, y, 'red')
    w = Cel(c.w, c.h); r = np.hypot(xx - cx + .5, yy - (y - 18))
    w.fill((r < 4.6) & (r > 1.6), 'pine', np.where(xx + yy < cx + y - 18, 4, 2)); w.rect(cx - 2, y - 14, cx + 1, y - 13, C('red', 3)); w.dot(cx - 4, y - 19, C('red', 4)); w.dot(cx + 3, y - 20, C('red', 3))
    c.put(w, 0, 0)
    lamp = hang(c, cx + 12, y - 27, SNOW_LAMP, SNOW_KEY)
    stuck(c, 74, y - 27, SKIS, SKIS_KEY)
    return done(c, p, d, [], lamp)


def frost_hut():
    """A hut nobody would find but for its smoke. The robin found it."""
    c, p = plot(3, 2)
    y, cx = p.y, p.door(1)
    yy, xx = grid_of(c)
    logs(c, 17, y - 29, 54, y, 141, 3)
    x = np.arange(c.w)
    q = np.clip(np.abs(x - 35.5) / 30, 0, 1)
    crest = 14 + 30 * (1 - np.sqrt(1 - q ** 2.6)) + 1.2 * np.sin(x / 6)
    lip = lobes(c.w, y - 33, 142, 4, 62, (3, 7), (6, 10))
    lip = np.where(np.abs(x - cx) < 12, np.minimum(lip, y - 30), lip)
    s = (yy >= crest) & (yy <= lip) & (xx >= 5) & (xx <= 66)
    c.shade((yy > lip) & (yy < lip + 5), -1)
    c.fill((yy > lip - 2) & (yy <= y - 29) & (xx >= 11) & (xx <= 60) & ~s, 'timber', 1)
    snow(c, s, 143)
    hole = ellipse(c.h, c.w, 51, 25, 6.5, 4) & s
    c.fill(hole, 'timber', np.where(yy < 24, 1, 2)); c.shade(hole & ((xx % 4) == 0), -1)
    smoke = stovepipe(c, 49, 3, 26, 'rust', 4)
    icicles(c, lip + 1, (8, 11, 19, 21, 53, 58, 60), 144)
    d = snow_door(c, cx, y, 'pine', HEART)
    stuck(c, 25, 7, ROBIN, ROBIN_KEY)
    for a in (12, 57):  # drifts against the wall
        m = ellipse(c.h, c.w, a, y + 1, 8, 9) & (yy <= y)
        snow(c, m, 145 + a)
    return done(c, p, d, [smoke], None)


def dome(cel, cx, foot, half, tall):
    """Copper gone green, in gores, a bright band at its foot; new sheets where the old ones went. Returns its mask."""
    yy, xx = grid_of(cel)
    m = ellipse(cel.h, cel.w, cx, foot, half, tall) & (yy <= foot)
    up = np.clip((foot - yy) / tall, 0, 1)
    u = (xx - cx) / np.maximum(half * np.sqrt(np.clip(1 - up ** 2, .0004, 1)), 1)
    a = np.degrees(np.arcsin(np.clip(u, -1, 1))) + 90  # round the dome, from its left edge to its right
    gore, inside = (a // 22.5).astype(int), a % 22.5
    light = np.array([3, 4, 5, 4, 3, 3, 2, 1, 1])[np.clip(gore, 0, 8)]
    ring = ((foot - yy) == round(tall * .38)) | ((foot - yy) == round(tall * .72))
    t = light - (inside < 22.5 / np.maximum(half * np.cos(np.radians(a - 90)) * .39, 1.2)) - ring
    cel.fill(m, 'water', np.clip(t, 1, 5))
    new = m & (((gore == 5) & (up > .38) & (up < .72)) | ((gore == 1) & (up < .38)))
    cel.fill(new, 'copper', np.where(gore == 5, 2, 4) - ring - (inside < 3))
    return m


def scope(cel, x0, y0):
    """The telescope, from its eyepiece at (`x0`, `y0`) up to the left: three draws of old brass, a strip of cloth tied round the joint.
    Returns the box of its loose end, for the wind."""
    yy, xx = grid_of(cel)
    far, off = (x0 - xx) + (y0 - yy), (xx - x0) - (yy - y0)
    half = np.select([far < 9, far < 12, far < 28, far < 32, far < 52], [2, 5, 4, 7, 6], 8)
    ring = ((far >= 9) & (far < 12)) | ((far >= 28) & (far < 32)) | (far >= 52)
    m = (far >= 0) & (far <= 58) & (np.abs(off) <= half)
    f = off / half
    one = Cel(cel.w, cel.h)
    one.fill(m, 'thatch', np.select([f > .55, f > .05, f > -.5], [5, 4, 3], 2) - ((far % 58) < 1))
    one.fill(m & ring, 'copper', np.select([f > .4, f > -.3], [4, 3], 2))
    one.fill(m & (far > 56), 'blue', np.where(off > 0, 4, 3))
    one.fill((far >= 36) & (far < 41) & (np.abs(off) <= 7), 'madder', np.where(off > 1, 2, 1))
    a, b = x0 - 23, y0 - 17
    one.map(a, b, ('.rrR', '.rrR', '.rR.', 'rrR.', 'rrR.', '.rrR', '.rrR', '..rR', '..r.'), {'r': C('madder', 2), 'R': C('madder', 1)})
    one.outline(); cel.put(one, 0, 0)
    return [a, b, 6, 11]


STAR = '''
.....a.....
.....a.....
....aab....
aaaaaabbbbb
..aaaabbb..
...aaabb...
...aabbb...
..aab.bbb..
..a.....b..'''.split()


def observatory():
    """Linnea's. She sweeps the dome before she sees to the path, and has tied up the telescope's joint with an old strip of cloth."""
    c, p = plot(7, 4)
    y, cx = p.y, p.door(3)
    yy, xx = grid_of(c)
    logs(c, 16, y - 29, 119, y - 6, 151, 3)
    rubble(c, 13, y - 5, 122, y, 152, 3, 4)
    window(c, 19, y - 25, HEARTH, key=SNOWED); window(c, 102, y - 25, HEARTH, key=SNOWED)
    snow_slope(c, 5, 60, 50, y - 32, 153, 5); snow_slope(c, 76, 130, 50, y - 32, 154, 5)
    icicles(c, y - 30, (8, 11, 18, 27, 33, 104, 111, 117, 124, 127), 155)
    # the round house in the middle
    drum(c, cx, 25, 40, y, 156, 3)
    c.shade((xx > cx + 25) & (xx < cx + 31) & (yy > y - 30), -1)
    corbels(c, cx - 27, cx + 27, 44)
    for x in (cx - 20, cx + 12):
        window(c, x, 57, LANCET, key=DRESSED)
    m = dome(c, cx, 40, 30, 31)
    slit = (np.abs(xx - (cx - 7) + (40 - yy) * .16) < 4.4) & m & (yy < 38) & (yy > 12)
    c.fill(grow(slit) & m, 'rust', np.where(xx < cx - 7, 4, 1)); c.fill(slit, 'ink', 1)
    c.glow = np.where(slit, np.where(yy > 31, C('flame', 4), np.where(yy > 21, C('flame', 3), C('flame', 2))), c.glow)
    c.rect(cx - 32, 39, cx + 32, 42, C('copper', 3)); c.rect(cx - 32, 39, cx + 32, 39, C('copper', 5)); c.rect(cx - 32, 42, cx + 32, 42, C('copper', 1)); c.rect(cx + 14, 39, cx + 32, 41, C('copper', 2))
    # what she has not swept yet
    s = m & (xx > cx + 9) & (yy > 22 + 5 * noise(1, c.w, 5, 158)[0]) & (yy < 39) & (((xx - cx) / 30) ** 2 + ((yy - 40) / 31) ** 2 > .52)
    snow(c, s, 159)
    c.rect(cx + 15, 37, cx + 33, 39, C('snow', 4)); c.rect(cx + 15, 39, cx + 33, 39, C('snow', 2))
    sway = [scope(c, cx - 2, 37)]
    d = snow_door(c, cx, y, 'blue', MOON)
    stuck(c, cx - 6, y - 43, STAR, {'a': C('flame', 3), 'b': C('flame', 1)})
    lamp = hang(c, cx + 13, y - 27, SNOW_LAMP, SNOW_KEY)
    # the wind's cups, and the broom where she left it
    c.rect(118, 24, 118, 52, C('timber', 4)); c.rect(119, 24, 119, 52, C('timber', 1))
    c.line(111, 25, 126, 23, C('slate', 3))
    for a, b in ((109, 24), (117, 21), (125, 22)):
        c.map(a, b, ('ab', 'ab', '.b'), {'a': C('copper', 4), 'b': C('copper', 2)})
    spear(c, 31, 44, 62, .16, True)
    return done(c, p, d, [], lamp, sway=sway)


ANTLERS = '''
a.....a.........a.....a
aa...aa.........aa...aa
.a.a.a...........a.a.a.
.aaa.a.a.......a.a.aaa.
..aabaaa.......aaabaa..
....abaab.....baaba....
.....abbaa...aabba.....
.......abbbkbbba.......
.........bbbbb.........
.........bcccb.........
..........bcb..........
...........b...........'''.split()


AXE = '''
..........tt
.........ttu
........ttu.
.......ttu..
......ttu...
.aab.ttu....
aaabbtu.....
aabbbub.....
aabbbbb.....
.abbbc......
..bbc.......'''.split()


def lodge(step):
    """Gunnar's, for the hunters of the pass. `down`: its timber and its first two logs. `half`: walls, and a roof begun.
    `up`: a fire in it."""
    c, p = plot(4, 2, 42)
    y, cx = p.y, p.door(2)
    yy, xx = grid_of(c)
    if step == 'down':
        rubble(c, 13, y - 5, 74, y, 161, 3, 4)
        logs(c, 16, y - 17, 71, y - 6, 162, 4)
        for x, r in ((14, 30), (38, 34), (69, 27)):
            beam(c, x, r, x, y - 6, 4, lift=1)
        beam(c, 12, 30, 40, 30, 4, lift=1); beam(c, 17, 48, 38, 32, 3, lift=1)
        for a, w in ((12, 9), (37, 10), (68, 8)):
            snow(c, ellipse(c.h, c.w, a + w / 2 - .5, 29 if a < 60 else 27, w / 2 + 1, 3.4) & (yy <= (29 if a < 60 else 27)), 163 + a)
        woodpile(c, 44, y, 5, 2, 165)
        stuck(c, 53, y - 25, AXE, {'a': C('slate', 5), 'b': C('slate', 3), 'c': C('slate', 2), 't': C('timber', 5), 'u': C('timber', 3)})
        stuck(c, 15, 39, ('ppppppppp', 'ppppkpppq', 'pppkkkppq', 'ppkkkkkpq', 'pppkpkppq', 'pppkpkppq', 'ppppppppq', '.qqqqqqqq'), {'p': C('plaster', 5), 'q': C('plaster', 3), 'k': C('blue', 2)})  # the plan of it
        return done(c, p, None)
    logs(c, 16, y - 29, 71, y - 5, 166, 3)
    rubble(c, 13, y - 4, 74, y, 167, 3, 4)
    if step == 'half':
        x0, x1, top, foot = 6, 81, 14, y - 32
        m, line, f = pitch(c, x0, x1, top, foot, 168, 1, 4)
        c.fill(m, 'ink', 1)
        for x in range(9, 80, 9):  # rafters, new and pale
            beam(c, x + (43 - x) * .08, top, x, foot, 3, lift=1)
        for r in (top, top + 13, foot - 3):
            beam(c, x0 + 3, r, x1 - 3, r, 3, lift=1)
        sh = m & (xx < 40 - (yy - top) * .25 + 5 * (noise(c.h, 1, 6, 169)[:, :1] > .5))
        tiled(c, sh, yy - line, xx, 3.4 - f * .5, 170, 'timber', .7, SLATE)
        lip = lobes(c.w, foot - 16, 171, 4, 38)
        crest = line[0] - 4
        snow(c, (yy >= crest) & (yy <= lip) & (xx >= 8) & (xx < 34 - (yy - top) * .25), 172)
        eave(c, x0, x1, foot + 1, 173, 5)
        c.rect(cx - 9, y - 30, cx + 8, y - 2, C('ink', 0)); beam(c, cx - 12, y - 33, cx + 11, y - 33, 3, lift=1); beam(c, cx - 12, y - 33, cx - 12, y - 2, 3, lift=1); beam(c, cx + 9, y - 33, cx + 9, y - 2, 3, lift=1)
        c.rect(22, y - 22, 34, y - 13, C('ink', 0)); beam(c, 20, y - 24, 36, y - 24, 2, lift=1); beam(c, 20, y - 13, 36, y - 13, 2, lift=1); beam(c, 20, y - 24, 20, y - 13, 2, lift=1); beam(c, 35, y - 24, 35, y - 13, 2, lift=1)
        for r in range(8, y - 1):  # the ladder
            a = 60 + (y - r) * .16
            for i, t in ((0, 5), (1, 3), (8, 4), (9, 2)):
                c.dot(a + i, r, C('timber', t))
            c.dot(a - 1, r, INK); c.dot(a + 10, r, INK)
            if r % 6 == 2:
                c.rect(round(a) + 2, r, round(a) + 7, r, C('timber', 5)); c.rect(round(a) + 2, r + 1, round(a) + 7, r + 1, C('timber', 1))
        return done(c, p, [cx - 9, y - 30, cx + 8, y - 2])
    window(c, 19, y - 25, HEARTH, key=SNOWED)
    snow_slope(c, 5, 82, 15, y - 32, 175, 5)
    icicles(c, y - 30, (8, 10, 15, 20, 33, 71, 76, 79), 176)
    smoke = chimney(c, 17, 4, 25, 177, 12); snow(c, ellipse(c.h, c.w, 23, 4, 8, 3) & (yy <= 4) & (yy > 1), 178)
    d = snow_door(c, cx, y, 'timber', HEART)
    lamp = hang(c, cx + 13, y - 27, SNOW_LAMP, SNOW_KEY)
    stuck(c, cx - 12, y - 44, ANTLERS, {'a': C('thatch', 5), 'b': C('thatch', 3), 'c': C('timber', 3), 'k': C('thatch', 2)})
    return done(c, p, d, [smoke], lamp)


# ---- the mountain road

LINK = ('.aab..', 'ab.bb.', 'a...bc', 'a...bc', 'a...bc', 'bb.bc.', '.bcc..')
EDGE = ('ab', 'ab', 'bb', 'bc', 'bc')
IRON_KEY = {'a': C('tar', 4), 'b': C('tar', 2), 'c': C('tar', 1)}


def chain(cel, pts):
    """Links as big as a fist, one flat, one on edge, their middles at the points given."""
    for k, (x, y) in enumerate(pts):
        rows = EDGE if k % 2 else LINK
        stuck(cel, round(x - len(rows[0]) / 2) - 1, round(y - len(rows) / 2) - 1, rows, IRON_KEY)


def pillar(cel, x, w, top, foot, g, base, lean=0.0, cut=0, long=(12, 30), ramp='cinder'):
    """One column of basalt, as the rock cooled into: its left face in the sun, its front, its right face, a joint; cracked
    across here and there, a piece now and then out of line with the one under it. `top`: the row it is broken off at, its
    flat top seen from a little above; `cut`: how much lower that top is on the right than on the left."""
    a, b = max(1, round(w * .3)), max(1, round(w * .3))
    r1, out = foot, 0
    while r1 >= top:
        r0 = max(top, r1 - int(g.integers(*long)))
        if r0 - top < 9:
            r0 = top
        t, tilt, run = base + int(g.choice([0, 0, 0, 1, -1])), int(g.integers(0, 4)), w * g.choice([.5, .8, 1, 1])
        for y in range(r0, r1 + 1):
            x0 = x + out + round(lean * (foot - y))
            for i in range(w):
                back = round(i * cut / w)  # the far edge of its top, then the near one
                near = (3 if a <= i < w - b else 2) + back
                k = y - r0
                tone = t + 1 if i < a else t if i < w - b else t - 1
                if r0 == top:
                    if k < back + (i == 0 or i >= w - 2):
                        continue
                    if k < near:
                        tone = 5 - (i > w * .6) - (base < 3) * (i > w * .3)
                elif k == (i * tilt) // w and i < run:
                    tone = t - 2
                elif k == (i * tilt) // w + 1 and i < min(run, w * .6):
                    tone += 1
                if i == w - 1 and not (r0 == top and k < near):
                    tone = t - 2
                cel.dot(x0 + i, y, C(ramp, tone))
        r1 = r0 - 1
        out = int(g.choice([0, 0, -1, 1])) if out == 0 else 0


def pillars(cel, x, tops, foot, seed, base, wide=(6, 10), lean=0.0, long=(12, 30)):
    """Columns side by side from `x`, broken off at the rows `tops` (a number, or (a number, how much its top slants), or
    (a number, that, its width)). Returns where the next would stand."""
    g = rng(seed)
    for top in tops:
        top, cut, w = (tuple(top) + (0, 0))[:3] if isinstance(top, tuple) else (top, int(g.integers(0, 3)), 0)
        w = w or int(g.integers(*wide))
        pillar(cel, x, w, top, foot, g, base, lean, cut, long)
        x += w
    return x


ANVIL = '''
..............aa.
.aaaaaaaaaaaaaab.
aabbbbbbbbbbbbb..
.bbbbbbbbbbbbc...
...cbbbbbbc......
.....bbbc........
.....abbc........
....abbbbc.......
...abbbbbbc......
..tttttttttt.....
..tuuutuuutv.....
..tuuutuuutv.....'''.split()
TUB = '''
.........tu...
........tu.u..
..aaaaatuaut..
.awwwwtuWWuac.
.abWWWWWWWccc.
.aabbbbbbbbcc.
.iiiiiiiijjjj.
.aabbbbbbbbcc.
.aabbbbbbbbcc.
.iiiiiiiijjjj.
.aabbbbbbbbcc.
..abbbbbbbcc..'''.split()  # tongs left in it
TOOLS = '''
iiiiiiiiiiiiii
j.j..t...jjj..
j.j..t...j.j..
j.j..t...j.j..
.j...t...j.j..
j.j..t...jj...
j.j.jjj..j....
j.j.jjj.......
jj............'''.split()  # tongs, a hammer, a horseshoe on their rail
SLAG = '''
.......aa.........
.....aabbb..aa....
....abbcbbcabbc...
..aabbcckbbcbbcc..
.abbbckebbccbkbcc.
abbcbbkkbbcbbcebcc
bbccbbcckbbccbkbcc'''.split()


def morvax_forge():
    """The old smith cut his forge in the living rock: a hearth under an arch, a grate he has never let down, two flues over
    it, two round vents higher up, under the ledge. Whoever looks twice sees what the rock looks like. He says it already did.
    The chain he made for a dragon hangs by the door, one link cut."""
    c, p = plot(7, 4)
    y, cx = p.y, p.door(3)
    yy, xx = grid_of(c)
    P = lambda *q: poly(c.h, c.w, q)
    # the face he cut, back under the ledge: hewn in broad flats, in the shade
    face = P((26, y), (26, 40), (110, 40), (112, y))
    c.fill(face, 'cinder', 2)
    for q, by in ((((26, 40), (50, 40), (47, 70), (50, y), (26, y)), 1), (((86, 40), (110, 40), (112, y), (93, y), (96, 74)), -1)):
        m = P(*q) & face
        c.shade(m, by)
    for x, r, n in ((35, 70, 5), (38, 92, 4), (52, 56, 4), (54, 50, 3), (84, 68, 4), (88, 76, 6), (99, 72, 5), (80, 52, 3)):  # his pick's marks
        c.line(x, r, x - 1, r + n, C('cinder', 1 if x < 60 else 0)); c.line(x + 1, r, x, r + n, C('cinder', 4 if x < 50 else 3 if x < 90 else 2))
    # the mountain over it, in columns, broken off short: the ledge
    column = np.arange(c.w)
    under = 45 + np.abs(column - cx) * .15 + np.array([0, 1, -1, 2, 0, 1, -1])[(column // 7) % 7]  # its foot: lower at its ends
    crown = Cel(c.w, c.h)
    pillars(crown, 38, [26, 17, 15, 21, 18, 24], 64, 307, 1, (8, 13), 0, (30, 50))
    pillars(crown, 25, [(33, 1, 9), (25, 2, 7), (23, 1, 11), (31, 1, 6), (26, 2, 10), (20, 2, 8), (24, 1, 12), (33, 0, 6), (28, 2, 9), (36, 1, 9)], 64, 302, 2, long=(22, 40))
    crown.c[yy > under[None, :]] = -1
    lip = crown.a & ~move(crown.a, 0, -1)
    crown.shade(move(lip, 0, -1), -1); crown.fill(lip, 'cinder', 0)
    shadow, near = np.zeros(c.a.shape, bool), np.zeros(c.a.shape, bool)
    for r in range(1, 10):
        shadow |= move(crown.a, r // 3, r)
        near |= move(crown.a, 0, min(r, 4))
    c.shade(face & shadow, -1); c.shade(face & near, -1)
    # soot: over the flues, over each vent
    for x, foot, half in ((61, 60, 5), (75, 60, 5), (43, 52, 6), (92, 53, 6)):
        c.shade(face & (yy > 44) & (yy < foot) & (np.abs(xx - x + (foot - yy) * .12) < half - (foot - yy) * .16 + 1.6 * noise(c.h, c.w, 3, 313, 5)), -1)
    # two round vents, holes in the rock behind a cross of iron: the draught that feeds the fire
    for ex, ey, late in ((43, 57, 0), (92, 58, 1)):
        r = np.hypot(xx - ex, yy - ey)
        sun = xx + yy - ex - ey
        c.fill(r < 7.6, 'cinder', np.where(sun > 5, 4 - late, np.where(sun > 0, 3 - late, 1)))  # a cut edge catches the light below, not above
        c.fill(r < 6.1, 'ink', 0)
        fire = (r < 5.4) & (yy > ey)
        c.fill(fire, 'flame', 0); c.glow = np.where(fire, np.where((yy > ey + 2) & (r < 4.5), C('flame', 2), C('flame', 1)), c.glow)
        for bar in ((xx == ex - 2) | (xx == ex + 2), yy == ey - 1, yy == ey + 3):
            c.fill(bar & (r < 6.1), 'tar', 1)
    c.put(crown, 0, 0)
    # the arch he built in it, of dressed stone, black over the fire
    mouth = (((np.abs(xx - cx + .5) < 11) & (yy >= y - 20)) | (np.hypot(xx - cx + .5, (yy - (y - 20)) * 1.05) < 11) & (yy <= y - 20)) & (yy <= y)
    r, turn = np.hypot(xx - cx + .5, (yy - (y - 20)) * 1.02), np.arctan2(y - 20 - yy, xx - cx + .5) / np.pi * 9
    ring = (r < 16.5) & (yy <= y - 20) & ~mouth
    c.fill(grow(ring) & (yy <= y - 20), 'cinder', 0)
    wedge = np.floor(turn).astype(int)
    c.fill(ring, 'ash', 3 - (wedge < 4) - ((wedge % 3 == 1) & (wedge != 4)))
    c.shade(ring & (r > 15.3) & (wedge > 3), 1)
    c.fill(ring & (np.abs(turn % 1 - .5) > .44), 'ash', 1)
    for k, r0 in enumerate(range(y - 19, y + 1, 5)):  # its jambs: a long stone, a short one
        w = 7 if k % 2 else 5
        for x0, x1, t in ((cx - 11 - w, cx - 12, 3 - (k == 2)), (cx + 11, cx + 10 + w, 2 - (k == 1))):
            c.rect(x0, r0, x1, min(y, r0 + 4), C('ash', t)); c.rect(x0, r0, x1, r0, C('ash', t + 1)); c.rect(x0, min(y, r0 + 4), x1, min(y, r0 + 4), C('ash', t - 2)); c.rect(x1, r0, x1, min(y, r0 + 4), C('ash', t - 1))
    c.shade((ring | (grow(ring) & ~mouth)) & (np.abs(xx - cx + 1) < 5 + 5 * noise(c.h, c.w, 3, 311)), -1)
    c.shade(ring & (r < 11.5 + 2.5 * noise(c.h, c.w, 3, 312)), -1)
    # two flues over it, each under its own stone
    for x, t in ((57, 0), (71, 1)):
        c.rect(x - 1, 59, x + 9, 60, C('ash', 2 - t)); c.rect(x - 1, 59, x + 6, 59, C('ash', 3 - t))
        c.rect(x, 61, x + 8, 64, INK)
        c.glow[63:65, x + 2:x + 7] = C('flame', 0)
    # inside: his hearth, the light it throws on the wall behind it and along the floor
    c.fill(mouth, 'ink', 0)
    for wide, tall, day, night in ((10.5, 15, C('rust', 0), C('rust', 1)), (9, 12, C('rust', 1), C('flame', 0)), (6.5, 8.5, C('rust', 2), C('flame', 1))):
        m = mouth & (np.hypot((xx - cx + .5) / wide, (yy - (y - 9)) / tall) < 1)
        c.c = np.where(m, day, c.c); c.glow = np.where(m, night, c.glow)
    floor, lane = mouth & (yy > y - 5), np.abs(xx - cx + .5) - (yy - y + 5) * 1.1
    c.fill(floor, 'rust', np.where(lane < 2, 4, np.where(lane < 5, 3, 1)))
    c.glow = np.where(floor, np.where(lane < 2, C('flame', 2), np.where(lane < 5, C('flame', 1), C('flame', 0))), c.glow)
    c.map(cx - 7, y - 16, ('''
.....r........
.....rr..r....
..r..ror.r....
..rr.roorr.r..
..rorroyorrr..
.rroooyyyoror.
.rooyywwyyoor.
kkkkkkkkkkkkkk
KKKkKKKkKKKkKK
kKKKkKKKkKKKkK
KKkKKKkKKKkKKK
'''.split()), {'r': (C('flame', 0), C('flame', 1)), 'o': (C('flame', 1), C('flame', 2)), 'y': (C('flame', 2), C('flame', 3)), 'w': (C('flame', 3), C('flame', 4)), 'k': C('ink', 0), 'K': C('cinder', 1)})
    # the grate, drawn up
    for x in range(cx - 9, cx + 10, 4):
        for r0 in range(y - 32, y - 21):
            if mouth[r0, x]:
                c.dot(x, r0, C('tar', 3)); c.dot(x + 1, r0, C('tar', 1))
        c.dot(x, y - 21, C('tar', 3))
    c.rect(cx - 10, y - 25, cx + 9, y - 25, C('tar', 3)); c.rect(cx - 10, y - 24, cx + 9, y - 24, C('tar', 1))
    # its two flanks, standing before it: a spire to each, then lower and lower to the ground
    pillars(c, 7, [39, (22, 1), (9, 5, 8), (25, 2), 37], y, 303, 3, (6, 9), -.03)
    pillars(c, 3, [(69, 1, 8), (55, 2, 10), (60, 1, 7), (80, 2, 9)], y, 304, 3)
    pillars(c, 98, [(41, 1, 7), (27, 2, 7), (14, 5, 8), (31, 1, 7)], y, 305, 2, lean=.03)
    pillars(c, 103, [(78, 2, 9), (62, 1, 8), (56, 2, 6), (71, 1, 5)], y, 306, 2)
    # his tools, and what hot iron leaves behind it
    stuck(c, 34, 71, TOOLS, {'i': C('tar', 1), 'j': C('tar', 3), 't': C('timber', 3)})
    stuck(c, 17, y - 13, ANVIL, {'a': C('tar', 5), 'b': C('tar', 3), 'c': C('tar', 1), 't': C('timber', 3), 'u': C('timber', 2), 'v': C('timber', 1)})
    stuck(c, 89, y - 13, TUB, {'a': C('timber', 4), 'b': C('timber', 3), 'c': C('timber', 1), 'i': C('tar', 3), 'j': C('tar', 1), 'w': C('water', 3), 'W': C('water', 2), 't': C('tar', 4), 'u': C('tar', 2)})
    stuck(c, 113, y - 8, SLAG, {'a': C('soot', 3), 'b': C('soot', 2), 'c': C('soot', 1), 'k': C('soot', 0), 'e': (C('ember', 3), C('flame', 1))})
    c.rect(105, 45, 109, 46, C('tar', 3)); c.rect(105, 47, 109, 47, INK)
    chain(c, [(107 + round(1.5 * np.sin(r / 14)), r) for r in range(51, y - 8, 6)])
    stuck(c, 103, y - 5, ('.aabb.', 'a....b', '....bb', 'abbbc.'), IRON_KEY)
    for x, r, n in ((57, 32, 2), (12, 67, 2), (31, 78, 1), (115, 61, 2)):  # dry grass, where a ledge holds a little earth
        for i in range(-n, n + 1):
            c.line(x + i, r, x + i * 2, r - 4 + abs(i) - (i == 0), C('weed', 3 - (i > 0) - (x > 90)))
    # it goes down into the ground as rock does: no ruled line at its foot, but at the arch
    bite = np.maximum(0, np.where(np.abs(column - cx) > 20, 5.5 * noise(1, c.w, 8, 206)[0] - 1.2, 0).round())
    c.c[yy > y - bite] = -1
    return done(c, p, [cx - 11, y - 30, cx + 10, y], [(61, 63), (75, 63)], [cx, y - 10])  # the lamp is its fire


# ---- by the way

BOOTS = ('''
aaab..
.aab..
.aab..
.aabb.
.aaabb
.kkkkk'''.split(), '''
aaab.
.aab.
.aab.
.aabb
.kkkk'''.split())
LETTER = '''
TTTTTTTTTTTTTTTT
TpwwwwwwwwwwwwqR
TwpwwwwwwwwwwqwR
TwwpwwwwwwwwqwwR
TwwwpwwrrwwqwwwR
TwwwwprrrrqwwwwR
TwwwwwrrsswwwwwR
TwwwwwwsswwwwwwR
TwwwwwwwwwwwwwwR
TRRRRRRRRRRRRRRR'''.split()
LETTER_KEY = {'T': C('timber', 5), 'R': C('timber', 1), 'w': C('plaster', 5), 'p': C('plaster', 2), 'q': C('plaster', 2), 'r': C('red', 2), 's': C('red', 1)}


def waystation():
    """The Post's hut, half way along a road. Whoever wears out a pair of boots getting here leaves them under the eave."""
    c, p = plot(3, 2)
    y, cx = p.y, p.door(0)
    wall(c, 9, y - 34, 61, y - 5, 211, 8)
    rubble(c, 8, y - 6, 62, y, 212, 3, 4)
    for x in (8, 32, 60):
        beam(c, x, y - 32, x, y - 6)
    window(c, 41, y - 28, ATTIC)
    straw(c, 3, 68, 9, y - 29, 213, brows=[(cx, 13, 6)], hip=14, sun=.3)
    for x, kind, ramp, t in ((35, 0, 'timber', 4), (43, 1, 'red', 3), (51, 0, 'slate', 4)):
        stuck(c, x, y - 8 - len(BOOTS[kind]), BOOTS[kind], {'a': C(ramp, t), 'b': C(ramp, t - 1), 'k': C('timber', 0), 't': C('plaster', 3)})
    leafy(c, [(46, y - 14, 1.4, 5)], 214); c.rect(46, y - 17, 47, y - 16, C('flame', 3))  # one has been here a while
    d = post_door(c, cx, y, 'blue')
    stuck(c, cx - 9, y - 44, LETTER, LETTER_KEY)
    lamp = lantern(c, 58, y - 27)
    return done(c, p, d, [], lamp)


FROG = '''
.wk.wk.
abbbbbb
bbbbbbc
.bccbb.
bb...bb'''.split()


def stilt_hut():
    """Pike the ferryman's: on legs over the mire, his punt tied under it, the roof gone to moss and flowers."""
    c, p = plot(3, 3)
    y, cx = p.y, p.door(0)
    yy, xx = grid_of(c)
    deck = y - 23
    # the legs, and what is between them
    for x, lean, late in ((15, -.10, 0), (31, .02, 1), (44, -.04, 1), (56, .10, 0)):
        for r in range(deck, y + 1):
            a = x + (r - deck) * lean
            for i, t in enumerate((4, 3, 2, 1)):
                c.dot(a + i, r, C('timber', t - late - (r > y - 7)))
    beam(c, 17, deck + 14, 32, deck + 5, 2); beam(c, 45, deck + 5, 57, deck + 14, 2)
    punt = Cel(c.w, c.h)
    m = poly(c.h, c.w, ((28, y - 9), (64, y - 9), (60, y - 1), (33, y - 1)))
    punt.fill(m, 'timber', np.where(yy < y - 6, 3, 2)); punt.rect(27, y - 9, 65, y - 8, C('timber', 5)); punt.rect(33, y - 5, 61, y - 5, C('timber', 1)); punt.rect(30, y - 7, 62, y - 7, C('timber', 0))
    punt.outline(); c.put(punt, 0, 0)
    # the hut leans on its own chimneyless good humour
    boards(c, 9, deck - 32, 57, deck - 1, 221, 'timber', 2, 5)
    c.shade((yy > deck - 32) & (yy < deck - 22) & (xx >= 9) & (xx <= 57), -1)
    stuck(c, 40, deck - 20, [r.replace('T', 'U').replace('R', 'V') for r in ATTIC], key=dict(GLASS, U=C('timber', 5), V=C('timber', 3)))
    c.rect(39, deck - 9, 53, deck - 8, C('timber', 4)); c.rect(39, deck - 7, 53, deck - 7, C('timber', 1))
    c.rect(7, deck, 61, deck + 3, C('timber', 3)); c.rect(7, deck, 61, deck, C('timber', 5)); c.rect(7, deck + 3, 61, deck + 3, C('timber', 0))
    for x in range(15, 61, 7):
        c.rect(x, deck + 1, x, deck + 2, C('timber', 1))
    m, _, edge = straw(c, 3, 68, 10, deck - 25, 223, brows=[(cx, 13, 5)], hip=16, sun=-.4)
    green = m & (noise(c.h, c.w, 11, 224, 7) > .44) & (yy < edge - 3)
    c.c = np.where(green & (c.c // 8 == RAMP['thatch']), C('leaf', 0) + np.clip(c.c % 8 + 1, 2, 5), c.c)
    c.roofed(m & (yy < edge - 3))
    d = leaf(c, cx, deck - 1, 'water', step=False)
    c.map(cx - 4, d[1] + 8, PIKE, CUT)
    for r in (d[1] + 4, d[3] - 5):
        c.rect(d[0], r, d[0] + 11, r + 1, C('slate', 1)); c.rect(d[0], r, d[0] + 5, r, C('slate', 4))
    c.dot(d[2] - 2, d[1] + 15, C('flame', 3)); c.dot(d[2] - 2, d[1] + 16, C('flame', 1))
    for r in range(deck - 22, deck):  # a crook, and its light over the water
        c.dot(59, r, C('timber', 4)); c.dot(60, r, C('timber', 1))
    c.line(60, deck - 23, 64, deck - 23, C('timber', 4)); c.dot(64, deck - 22, C('timber', 2))
    one = Cel(9, 11); one.map(1, 1, LANTERN, LANTERN_KEY); one.outline(); c.put(one, 60, deck - 21)
    lamp = [64, deck - 16]
    stuck(c, 36, deck - 7, FROG, {'a': C('leaf', 5), 'b': C('leaf', 4), 'c': C('leaf', 3), 'w': C('plaster', 5), 'k': INK})
    for x, r in ((17, 20), (30, 26), (44, 17), (52, 28), (58, 22), (38, 12)):  # cotton grass
        c.dot(x, r + 1, C('leaf', 5)); c.rect(x, r - 1, x + 1, r, C('plaster', 5)); c.dot(x + 1, r, C('plaster', 3))
    for r in range(deck + 4, y + 1):  # the ladder
        for i, t in ((13, 5), (14, 3), (25, 4), (26, 2)):
            c.dot(i, r, C('timber', t))
        if r % 5 == 1:
            c.rect(15, r, 24, r, C('timber', 4)); c.rect(15, r + 1, 24, r + 1, C('timber', 1))
    return done(c, p, d, [], lamp)


DOVE = '''
..ww....
.wkww...
ywwwww..
..wwwggw
..wwwwgg
...www..
...o.o..'''.split()


SEAL = '''
..aaab..
.aabbbb.
aabhhbbc
abhhhhbc
abbhhbbc
.bbbbcc.
..bccc..'''.split()


def post_house():
    """Where letters wait: its front is one, flap, seal and all; the seal is red glass, lit all night. A perch for those who bring them."""
    c, p = plot(2, 2, 40)
    y, cx = p.y, p.door(1)
    boards(c, 11, y - 32, 47, y - 5, 231, 'timber', 3, 5, upright=False)
    rubble(c, 10, y - 5, 48, y, 232, 3, 4)
    c.rect(11, y - 50, 47, y - 32, C('plaster', 4)); c.rect(11, y - 50, 47, y - 47, C('plaster', 2)); c.rect(38, y - 46, 47, y - 32, C('plaster', 3))
    for x0, x1, late in ((11, 29, 0), (47, 29, 1)):
        beam(c, x0, y - 50, x1, y - 39, 2, lift=-late)
    beam(c, 10, y - 33, 48, y - 33, 3); beam(c, 10, y - 50, 10, y - 33, 2); beam(c, 47, y - 50, 47, y - 33, 2)
    slope(c, 5, 52, y - 64, y - 50, 233, 'tile', sag=1)
    stuck(c, 25, y - 43, SEAL, {'a': C('red', 3), 'b': (C('red', 2), C('red', 3)), 'c': (C('red', 1), C('red', 2)), 'h': (C('red', 4), C('flame', 4))})
    beam(c, 4, y - 35, 10, y - 35, 2); c.map(4, y - 42, DOVE, {'w': C('plaster', 5), 'g': C('slate', 4), 'k': INK, 'y': C('hair', 3), 'o': C('hair', 2)})
    # the box: its flap, a letter that would not go in
    stuck(c, 11, y - 24, ('''
..aaaaaaa..
.aabbbbbbc.
aabbbbbbbbc
abkkkkkkkbc
abbbbbbbbbc
abwwwwwwbbc
abwppppqbbc
abwppppqbbc
abbbbbbbbbc
abbbbbbbbbc
accccccccccc'''.split()), {'a': C('red', 3), 'b': C('red', 2), 'c': C('red', 1), 'k': INK, 'w': C('plaster', 5), 'p': C('plaster', 4), 'q': C('plaster', 2)})
    c.map(14, y - 27, ('''
..www..
.wwwpw.
.wwpww.
.wpwww.'''.split()), {'w': C('plaster', 5), 'p': C('plaster', 2)})
    c.rect(16, y - 11, 18, y - 5, C('timber', 3)); c.rect(16, y - 11, 16, y - 5, C('timber', 5)); c.rect(18, y - 11, 18, y - 5, C('timber', 1))
    d = post_door(c, cx, y, 'red')
    return done(c, p, d, [], [29, y - 39])


HOUSES = {'salt_big': salt_big, 'salt_long': salt_long, 'salt_small': salt_small,
          'lighthouse_dark': lambda: lighthouse('dark'), 'lighthouse_mended': lambda: lighthouse('mended'), 'lighthouse_lit': lambda: lighthouse('lit'),
          'iron_small': iron_small, 'iron_long': iron_long, 'iron_thatch': iron_thatch, 'keep': keep, 'guard_a': guard_a, 'guard_b': guard_b, 'guard_town': guard_town,
          'grey_house': grey_house, 'grey_house_b': grey_house_b,
          'frost_house': frost_house, 'frost_hut': frost_hut, 'observatory': observatory,
          'lodge_down': lambda: lodge('down'), 'lodge_half': lambda: lodge('half'), 'lodge_up': lambda: lodge('up'),
          'morvax_forge': morvax_forge, 'waystation': waystation, 'stilt_hut': stilt_hut, 'post_house': post_house}


if __name__ == '__main__':
    pack('houses_hubs', {n: f() for n, f in HOUSES.items()})
