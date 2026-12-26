"""The small life round the houses: washing, flowers, kitchen gardens, toys, hens, tools, water, graves. things.py packs them."""
from functools import cache

from clay import Clay, Joint, Skin
from great import folded, skull, wing
from things_shapes import *

LEAF = key(leaf='...dcba')
HEN = '''
..rr....
.wwwr...
owkww...
.wwwww.w
rwwwwwww
.wwwvwwv
..wwvvv.'''.split()
HENS = {'w': C(P, 5), 'v': C(P, 3), 'r': C('red', 2), 'o': C('flame', 1), 'k': INK}


# ------------------------------------------------------------------ small houses

def kennel():
    """A good dog, off duty."""
    c, yy, xx = canvas(30, 32)
    g, cx = 25, 13
    wall = (yy >= 13) & (yy <= g) & (np.abs(xx - cx) <= 8)
    c.fill(wall, T, np.where(xx < cx - 2, 4, np.where(xx < cx + 4, 3, 2)))
    for y in (16, 20, 24):
        c.fill(wall & (yy == y), T, np.where(xx < cx, 2, 1))
    door = ((yy >= 15) & (yy <= g) & (np.abs(xx - cx) <= 5)) | ellipse(32, 30, cx, 15.5, 5.4, 3.8)
    c.fill(door, 'ink', 0)
    for i in range(3):                                        # two boards for a roof
        c.line(cx - 11, 15 + i, cx, 4 + i, C('tile', (5, 4, 2)[i])); c.line(cx + 11, 15 + i, cx, 4 + i, C('tile', (4, 3, 1)[i]))
    gable = (yy < 13) & (yy > 7) & (np.abs(xx - cx) < yy - 7) & ~door
    c.fill(gable, T, 3)
    c.map(cx - 2, 9, ['w...w', 'wwwww', 'w...w'], {'w': C(P, 5)})
    lay(c, lambda n: n.map(cx - 5, g - 8, ['..wwwwoo...', '.BwwwwooOB.', 'BBwkwwokoBB', 'BBwwwwwooBB', 'BB.wwkkw.BB', '.B.wwpvv.B.', '..wwwwwww..', '.wwww.wwwv.', '.wwv...wwv.'],
                           {'B': C('hair', 0), 'o': C('hair', 2), 'O': C('hair', 1), 'w': C(P, 5), 'v': C(P, 3), 'k': INK, 'p': C('red', 3)}))
    ink(c)
    return done(c, cx)


def hen_house():
    """On legs, because of the fox. The notice is for him."""
    w, h = 46, 42
    c, yy, xx = canvas(w, h)
    g = 35
    for x in (9, 33):
        post(c, x, 26, g, (4, 2, 1))
    c.rect(7, 15, 36, 27, C(T, 3))
    for y in (18, 21, 24, 27):
        c.rect(7, y, 36, y, C(T, 1)); c.rect(7, y - 2, 36, y - 2, C(T, 4))
    c.rect(33, 15, 36, 27, C(T, 2)); c.rect(7, 15, 36, 16, C(T, 1))
    c.rect(11, 18, 17, 27, C('ink', 0)); c.rect(12, 17, 16, 17, C('ink', 0))
    ramp = poly(h, w, [(11, 28), (17, 28), (15, g), (7, g)])
    c.fill(ramp, T, 4); c.fill(ramp & (yy % 3 == 0), T, 2)
    c.rect(21, 18, 29, 24, C(T, 5)); c.rect(22, 19, 28, 23, C('ink', 0))
    lay(c, lambda n: n.map(20, 17, HEN, HENS))
    c.rect(21, 24, 30, 24, C(T, 5)); c.rect(21, 25, 30, 25, C(T, 1))
    lay(c, lambda n: n.map(31, 19, ['wwwww', 'owwwo', 'oowoo', 'rkokr', 'wrrrw'], {'w': C(P, 5), 'o': C('hair', 2), 'r': C('red', 2), 'k': INK}))
    c.map(12, 22, ['.ww.', 'wwww', 'wwwv', '.vv.'], {'w': C(P, 5), 'v': C(P, 3)})
    thatch(c, poly(h, w, [(10, 4), (33, 4), (40, 16), (3, 16)]), 4)
    ink(c)
    return done(c, 21.5)


def thatch(c, m, seed):
    """Straw: tones meet along it, a rod holds the ridge, its foot is cut thick."""
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    ys, xs = np.nonzero(m)
    top, foot, mid = ys.min(), ys.max(), (xs.min() + xs.max()) / 2
    fall = noise(c.h, c.w, 1.4, seed, 7)
    t = 4 - (xx > mid + (foot - top) * .7) + np.where(fall > .7, 1, np.where(fall < .28, -1, 0))
    c.fill(m, 'thatch', tidy(np.where(m, t, 0), m))
    c.fill(m & (yy > foot - 3), 'thatch', np.where(xx % 3 == 0, 2, 3)); c.fill(m & (yy == foot - 3), 'thatch', 5); c.fill(m & (yy == foot), 'thatch', 1)
    c.fill(m & (yy < top + 3), 'thatch', 5); c.fill(m & (yy == top + 3), 'thatch', 2)
    c.fill(m & (yy == top + 1) & (xx % 4 < 2), T, 2)


def dovecote():
    """A house for the post's oldest hands. One of them is late."""
    w, h = 32, 58
    c, yy, xx = canvas(w, h)
    cx, g = 15, 51
    post(c, cx - 1, 30, g - 1, (5, 3, 1))
    for i in range(4):
        c.line(cx - 5 + i, 31, cx - 1, 35 - i, C(T, 2)); c.line(cx + 5 - i, 31, cx + 1, 35 - i, C(T, 1))
    body = (yy >= 13) & (yy <= 29) & (np.abs(xx - cx) <= 7)
    c.fill(body, 'water', np.where(xx < cx - 4, 4, np.where(xx < cx + 4, 3, 2)))
    c.shade(body & (yy < 16), -1)
    for x in (cx - 4, cx + 4):
        c.shade(body & (xx == x) & (yy > 15), -1)
    for x, y in ((cx - 6, 16), (cx + 2, 16), (cx - 2, 24)):    # its doors
        c.rect(x, y + 1, x + 4, y + 4, C(P, 4)); c.rect(x + 1, y, x + 3, y, C(P, 5))
        c.rect(x + 1, y + 1, x + 3, y + 4, C('ink', 0))
    for y in (21, 29):
        plank(c, cx - 9, y, cx + 9, y + 1, 4); c.rect(cx - 9, y + 1, cx + 9, y + 1, C(T, 2))
    roof = poly(h, w, [(cx - 1, 3), (cx + 1, 3), (cx + 10, 14), (cx - 10, 14)])
    tiles(c, roof, cx - 11, 15, 5, 'tile', 3, {(0, 1): ('tile', 5)}, lambda x, y: 4 if x < cx - 1 else 3 if x < cx + 4 else 2)
    ball(c, cx, 3, 1.6, 1.8, 'thatch', (5, 4, 3, 2))
    dove = {'w': C(P, 5), 'v': C('lilac', 3), 'k': INK, 'o': C('flame', 1)}
    lay(c, lambda n: n.map(cx + 1, 23, ['..ww.', '.wkwo', 'wwww.', 'vwwww', '.vvww', 'v.ww.'], dove))
    lay(c, lambda n: n.map(cx - 9, 23, ['.ww...', 'okww..', '.wwwww', '.wvvvw', '..www.', '..o.o.'], dove))
    c.map(cx - 5, 18, ['ww.', 'kwo', 'www'], dove)
    for dx, r, t in ((-4, 5, 4), (3, 4, 3), (0, 5, 4)):
        ball(c, cx + dx, g - 1, r * .62, 1.9, S, (t + 1, t, t - 1, t - 2))
    ink(c)
    return done(c, cx)


# ------------------------------------------------------------------ on a line

SOCK = ['aabb.', 'bbbb.', 'aabb.', 'bbbb.', 'aabbb', '.bbbb']
TEDDY = '''
oo...oo
oOo.oOo
.ooooo.
.okoko.
.ooboo.
..oOo..
.oooooo
oowwwoo
o.www.o
.oowoo.
.oo.oo.
.oO.Oo.'''.split()
SHIRT = '''
..bB..Bb...
.bbbBBbbbn.
bbbbbbbbbbn
wwwwwwwwwwv
bb.bbbbb.bn
wv.wwwww.wv
...bbbbn...
...wwwwv...
...bbbbn...
...wwwwv...'''.split()
TROUSERS = '''
.rRRrrrrx.
.RRrrrrrx.
.RrBBrrrx.
.RrBbrrxx.
.RRrrrrxx.
.Rrrxrrxx.
.Rrx.Rrx..
.Rrx.Rrx..
.wwv.wwv..'''.split()
PAN = '''
...hH....
...hH....
...hH....
...hH....
..ssrrr..
.s11111r.
s11tttttR
s1tttttSR
r1ttttSSR
r1tttSSSR
.RtSSSSR.
..RRRRR..'''.split()
HELMET = '''
......sSSSrr..
......sSSSrr..
hhhh.ssSSSrrr.
HHHHHssSrSrrR.
.HHHHssSSSrrR.
.....sSSSSrrR.
....ssSSSSrrRR'''.split()
METAL = {'s': C(S, 5), 'S': C(S, 4), 'r': C(S, 3), 'R': C(S, 2), 't': C(S, 2), '1': C(S, 1), 'h': C(S, 4), 'H': C(S, 2)}


def quilt(c, x, w, h, rope):
    """Squares of everything they still had."""
    cloth = [('red', 3), ('thatch', 5), ('blue', 3), ('leaf', 5), ('petal', 3), ('water', 4), (P, 4), ('lilac', 3), ('hair', 3)]
    for i in range(w):
        top = rope(x + i) + 1
        for j in range(h + int(round(1.3 * np.sin(i / 5 + .4)))):
            q = cloth[(i // 5 * 4 + j // 5 * 7) % 9]
            c.dot(x + i + j * j // 90, top + j, C(q[0], q[1] - (i % 5 == 4 or j % 5 == 4) - (np.sin((i - j * .3) / 2.6) < -.6)))


def washing(which):
    """A line between two posts. Its box of cloth swings; the posts don't."""
    w, h = 62, 42
    c, yy, xx = canvas(w, h)
    x0, x1, g = 8, 51, 36
    rope = lambda x: int(round(9 + 5 * 4 * (x - x0) / (x1 - x0) * (1 - (x - x0) / (x1 - x0))))
    def sheet(n):
        for i in range(18):
            top = rope(11 + i) + 1
            for j in range(15 + int(round(1.5 * np.sin(i / 5.5)))):
                f = np.sin((i - j * .28) / 2.5)
                n.dot(11 + i + j * j // 80, top + j, C(P, max(2, (5 if f > -.1 else 4 if f > -.62 else 3) - (i > 14) - (j > 12 and f < 0))))
        n.map(19, 22, ['r.r', 'rRr', '.r.'], {'r': C('red', 2), 'R': C('red', 3)})
    red = {**key(red='.xrR'), 'w': C(P, 4), 'v': C(P, 2), 'B': C('blue', 3), 'b': C('blue', 2)}
    hang = {'a': C(P, 5), 'b': C('water', 3)}, {'a': C('flame', 3), 'b': C('red', 2)}, {'a': C('thatch', 5), 'b': C('leaf', 3)}
    bear = {'o': C('hair', 1), 'O': C('hair', 2), 'w': C('hair', 3), 'k': INK, 'b': INK}
    if which == 1:
        lay(c, sheet)
        lay(c, lambda n: n.map(31, rope(35) + 1, TROUSERS, red))
        lay(c, lambda n: n.map(41, rope(42) + 1, SOCK, hang[0])); lay(c, lambda n: n.map(45, rope(46) + 1, SOCK, hang[1]))
        pegs = (12, 27, 33, 38, 42, 46)
    if which == 2:
        lay(c, lambda n: n.map(12, rope(17) + 1, SHIRT, {'b': C('blue', 2), 'B': C('blue', 3), 'n': C('blue', 1), 'w': C(P, 5), 'v': C(P, 3)}))
        lay(c, lambda n: n.map(24, rope(27) + 1, TEDDY, bear))
        lay(c, lambda n: n.map(32, rope(36) + 1, SHIRT, {'b': C('leaf', 5), 'B': C('leaf', 6), 'n': C('leaf', 3), 'w': C('leaf', 4), 'v': C('leaf', 3)}))
        lay(c, lambda n: n.map(44, rope(45) + 1, SOCK, hang[2]))
        pegs = (15, 19, 25, 30, 35, 39, 45)
    if which == 3:
        lay(c, quilt, 11, 20, 15, rope)
        lay(c, lambda n: n.map(33, rope(36) - 1, PAN, METAL))
        for x, i in ((42, 1), (46, 0)):
            lay(c, lambda n: n.map(x, rope(x + 1) + 1, SOCK[:4] + ['aabb.'], hang[i]))
        pegs = (12, 21, 30, 43, 47)
    for x, t in ((x0 - 2, (5, 3, 1)), (x1 - 1, (4, 3, 1))):
        post(c, x, 6, g, t); c.rect(x - 1, 8, x + 3, 8, C(T, 4)); c.rect(x - 1, 9, x + 3, 9, C(T, 1))
    ink(c)
    for x in range(x0 + 1, x1 - 1):
        c.dot(x, rope(x), C('thatch', 5 if x % 3 else 4))
    for x in pegs:
        c.rect(x, rope(x) - 1, x, rope(x) + 1, C(T, 5)); c.dot(x + 1, rope(x), C(T, 2))
    y = rope(x0 + 2)
    return done(c, 29.5, sway=[[10, y, 40, g - y - 4]])


CLOTHS = [('rust', 3), (P, 3), ('slate', 3), ('straw', 2), ('moss', 4), ('wine', 3), ('tar', 4), ('tan', 3)]   # what the sun leaves of red, blue and yellow


def garland(dx, dy, sag, seed, lanterns):
    """A string of flags from one knot to the next, `dx` further on and `dy` lower. Cut from whatever was left over, and it
    has hung out a whole summer: no two alike, some torn, some gone. `lanterns`: how far along (0 to 1) a paper one hangs."""
    c, g = Cel(dx + 24, abs(dy) + sag + 44), rng(seed)
    x0, y0 = 12, 8 + max(0, -dy)
    at = lambda t: (x0 + dx * t, y0 + dy * t + sag * 4 * t * (1 - t))
    way = np.array([at(k / 400) for k in range(401)])
    far = np.concatenate([[0], np.cumsum(np.hypot(*np.diff(way, axis=0).T))])
    top = {}
    for x, y in way:
        top.setdefault(int(round(x)), int(round(y)))
    held = [far[int(t * 400)] for t in lanterns]
    along, last = 7.0, -1
    while along < far[-1] - 6:
        x = int(round(np.interp(along, far, way[:, 0])))
        fate, k = g.random(), int(g.integers(len(CLOTHS)))
        k = (k + 1) % len(CLOTHS) if k == last else k
        if fate > .1 and min(abs(along - h) for h in held) > 8:
            (ramp, t), last = CLOTHS[k], k
            long = (3, 5, 8, 9, 7, 4, 2) if fate > .4 else (5, 8, 8, 4) if fate > .25 else (4, 6, 7, 4, 5, 2)   # whole, turned by the wind, torn
            def flag(n):
                for i, deep in enumerate(long):
                    for j in range(deep):
                        n.dot(x - len(long) // 2 + i, top.get(x - len(long) // 2 + i, 0) + 1 + j, C(ramp, t + (i == 0 and j > 0) - (i == len(long) - 1 or j == 0)))
            lay(c, flag, line=(ramp, 0))
        along += float(g.uniform(9.5, 13.5))
    for (x, y), (nx, ny) in zip(way, way[1:]):                # the string over their hems
        c.line(round(x), round(y), round(nx), round(ny), C('thatch', 1))
    for x in list(top)[::7]:
        c.dot(x, top[x], C('thatch', 3))
    glow = []
    for k, h in enumerate(held):
        x = int(round(np.interp(h, far, way[:, 0])))
        ramp = ('pale', 'rust', 'pale')[k % 3]
        lay(c, lambda n: n.map(x - 3, top[x] + 1, PAPER_LANTERN, {'k': C(T, 1), 'a': (C(ramp, 4), C('flame', 4)), 'b': (C(ramp, 3), C('flame', 3)), 'c': (C(ramp, 2), C('flame', 2))}), line=(T, 0))
        glow.append([x, top[x] + 5])
    return done(c, x0 if dy > 0 else x0 + dx, flames=glow, sway=[[2, 2, dx + 20, abs(dy) + sag + 40]], tied=[[x0, y0], [x0 + dx, y0 + dy]])


PAPER_LANTERN = ['...k...', '..kkk..', '.abbbc.', 'aabbbcc', 'abbbbbc', 'aabbbcc', '.abbbc.', '..kkk..', '...k...']


# ------------------------------------------------------------------ flowers and vegetables

TULIP = ['.o.O.', 'ooOOP', 'oOOOP', 'oOOPP', '.OPP.']
STAR = ['.o.o.', 'ooOoo', '.OyO.', 'ooOoo', '.o.o.']
SUN = ['..o.o..', '.ooOoo.', 'oo212oO', '.o111O.', 'oO121OO', '.OOoOO.', '..O.O..']
BACK = ['..o.o..', '.oOoOo.', 'oOgggOO', '.oggGO.', 'OOgGGOO', '.OOOOO.', '..O.O..']


def mound(c, cx, foot, rx, ry):
    ball(c, cx, foot - ry * .4, rx, ry, 'leaf', (5, 4, 3, 2))
    c.c[foot + 1:], c.c = -1, c.c
    for k, x in enumerate(range(int(cx - rx) + 1, int(cx + rx) - 1, 3)):
        c.map(x, foot - 3 - (k * 2) % 4, ['d..', 'dd.', '.d.'] if k % 2 else ['..c', '.cc', '.c.'], LEAF)


def stones_row(c, x0, x1, y):
    """Round stones that keep a bed together."""
    for a, b, h, t in ((x0, x0 + 4, 4, 4), (x0 + 6, x0 + 9, 3, 3), (x0 + 11, x1 - 1, 4, 3)):
        lay(c, ball, (a + b) / 2, y - h / 2 + .5, (b - a) / 2 + .4, h / 2 + .2, S, (min(5, t + 1), t, t - 1, t - 2))


def flowerbed(kind):
    c, yy, xx = canvas(28, 30)
    g = 24
    lay(c, mound, 13.5, g - 2, 7.6, 5)
    if kind == 'red':
        look = key(red='.PO.o'), {'o': C('petal', 4), 'O': C('petal', 3), 'P': C('petal', 2)}
        for x, y, i in ((12, 9, 0), (7, 12, 1), (16, 12, 0), (11, 15, 0)):
            c.rect(x + 2, y + 5, x + 2, g - 5, C('leaf', 4)); lay(c, lambda n: n.map(x, y, TULIP, look[i]))
    if kind == 'blue':
        for x, y, i in ((8, 10, 0), (14, 9, 1), (6, 15, 1), (16, 14, 0), (11, 14, 0)):
            lay(c, lambda n: n.map(x, y, STAR, {'o': C('blue', 3 - i), 'O': C('blue', 2 - i), 'y': C('flame', 3)}))
    if kind == 'yellow':                                      # they all look at the sun, but one
        for x, y, m in ((5, 9, SUN), (14, 7, BACK), (10, 14, SUN)):
            c.rect(x + 3, y + 7, x + 3, g - 4, C('leaf', 4))
            lay(c, lambda n: n.map(x, y, m, {'o': C('flame', 3), 'O': C('flame', 2), '1': C(T, 1), '2': C(T, 2), 'g': C('leaf', 5), 'G': C('leaf', 3)}))
    lay(c, stones_row, 6, 22, g - 1)
    ink(c)
    return done(c, 13.5)


def planter(kind=1):
    """Half a barrel; the other half is a bath, on Saturdays. The third is lavender, and what would not fit in with it."""
    c, yy, xx = canvas(36, 36)
    g, cx = 28, 12
    drum(c, cx, 21, g, 6, .6, (25,), T, 0, (-.5, .05, .6))
    solid(c, ellipse(36, 36, cx, 21, 6.6, 1.8), T, 4, 2)
    if kind == 1:
        lay(c, mound, cx, 20, 7, 4.6)
        for x, y, r, t in ((6, 15, 'petal', 3), (11, 12, 'lilac', 3), (15, 15, 'petal', 3), (10, 17, 'petal', 4)):
            c.map(x, y, ['.o.', 'oOo', '.o.'], {'o': C(r, t), 'O': C('flame', 3)}); c.dot(x + 2, y + 1, C(r, t - 1)); c.dot(x + 1, y + 2, C(r, t - 1))
    if kind == 2:
        lay(c, mound, cx, 20, 7, 3)
        for x, y in ((10, 6), (5, 10), (15, 10)):
            c.rect(x + 2, y + 5, x + 2, 18, C('leaf', 4)); lay(c, lambda n: n.map(x, y, TULIP, {'o': C('flame', 3), 'O': C('flame', 2), 'P': C('flame', 1)}))
    if kind == 3:
        lay(c, mound, cx, 21, 6.4, 2.6)
        lavender(c, cx, 20, ((-7, 9), (-4, 12), (-1, 10), (2, 13), (5, 11), (7, 8)))
        clay(c, 22, 31, 3)
        lay(c, mound, 22, 24, 3.6, 2.6); c.map(20, 21, ['w.w', '.y.', 'w.w'], {'w': C(P, 5), 'y': C('straw', 2)})
    ink(c)
    return done(c, cx)


def lavender(c, x, y, stems):
    """Its spikes, each (how far off, how high)."""
    for k, (dx, up) in enumerate(stems):
        c.line(x + dx, y - up + 4, x + dx // 2, y, C('leaf', 3 + k % 2))
        c.map(x + dx - 1, y - up, ['.o', 'oO', 'oO', 'Oo', '.O'][:4 + k % 2], {'o': C('lilac', 2 - k % 2), 'O': C('lilac', 1)})


def clay(c, cx, g, r):
    """A clay pot: its lip, and the salt on it where it dries."""
    def one(n):
        for y in range(g - r * 2 + 1, g + 1):
            half = r - (y - g + r * 2 - 1) * .2
            for x in range(int(round(cx - half)), int(round(cx + half)) + 1):
                n.dot(x, y, C('copper', 4 if x < cx - half * .4 else 3 if x < cx + half * .4 else 2))
        n.rect(cx - r - 1, g - r * 2 - 1, cx + r + 1, g - r * 2, C('copper', 3)); n.rect(cx - r - 1, g - r * 2 - 1, cx, g - r * 2 - 1, C('copper', 4)); n.rect(cx - r, g - r * 2 + 1, cx + r, g - r * 2 + 1, C('copper', 1))
    lay(c, one)


def tubs():
    """By the hall's wall, where whoever goes by has left one: a bay in a jar, clipped by eye, and a pot of daisies."""
    c, yy, xx = canvas(34, 46)
    g = 38
    c.rect(13, 14, 14, 25, C(T, 3)); c.rect(14, 14, 14, 25, C(T, 1))
    lay(c, ball, 13, 11, 6.6, 6.2, 'leaf', (5, 4, 3, 2))
    for x, y in ((9, 8), (13, 6), (15, 11), (11, 13)):
        c.map(x, y, ['ab', '.c'], LEAF)
    def jar(n):
        for y in range(25, g - 1):
            half = 3 + 2.6 * np.sin(np.pi * min(1, (y - 24) / 11) ** .8)
            for x in range(int(round(13.5 - half)), int(round(13.5 + half)) + 1):
                f = (x - 13.5) / half
                n.dot(x, y, C('tar', 4 if f < -.45 else 3 if f < .25 else 2))
        n.rect(9, 24, 18, 25, C('tar', 4)); n.rect(9, 25, 18, 25, C('tar', 2)); n.map(11, 28, ['5', '5', '4'], {'5': C('tar', 5), '4': C('tar', 4)})
    lay(c, jar)
    clay(c, 22, g + 2, 3)
    lay(c, mound, 22, g - 4, 4, 3); c.map(20, g - 8, ['w.w..', '.y.w.', 'w.w.w', '...w.'], {'w': C(P, 5), 'y': C('straw', 2)})
    ink(c)
    return done(c, 12)


def oak_bench():
    """Planks let into the oak's own roots, the year they gave up moving it. It stops short on the swing's side."""
    c, yy, xx = canvas(52, 34)
    cx, cy, up = 24, 9, 8                                     # the trunk's middle at the seat's height, and that height
    ring = lambda r: [(cx + r * np.cos(a), cy + r * .74 * np.sin(a)) for a in np.radians((-4, 60, 120, 143))]
    out, mid, inn = ring(22), ring(18.4), ring(14.6)
    seat = poly(34, 52, out + inn[::-1])
    for (x, y), t in zip((out[0], out[1], out[2], out[3]), (2, 3, 3, 3)):
        x, y = int(round(x)) - (x > cx) * 2, int(round(y))
        post(c, x, y, y + up, (t, t - 1, t - 2))
    c.fill(np.any([move(seat, 0, k) for k in (1, 2)], axis=0) & ~seat, T, 1)
    side = np.arctan2((yy - cy) / .74, xx - cx)
    c.fill(seat, T, np.where(side < np.radians(60), 3, 4))
    c.fill(seat & ~move(seat, 0, -1), T, np.where(side < np.radians(60), 2, 3)); c.fill(seat & ~move(seat, 0, 1), T, np.where(side < np.radians(60), 4, 5))
    for (x0, y0), (x1, y1) in zip(mid, mid[1:]):              # two planks wide, mitred at the turns
        c.line(round(x0), round(y0), round(x1), round(y1), C(T, 2))
    for p, q in ((out[1], inn[1]), (out[2], inn[2])):
        c.line(round(p[0]), round(p[1]), round(q[0]), round(q[1]), C(T, 1))
    ink(c)
    return done(c, cx)


def long_table():
    """What everybody brought: a pie, bread, a jug, pears, and the candle for later. A plank to sit on before it."""
    c, yy, xx = canvas(62, 44)
    g = 36
    for x in (9, 29, 48):
        post(c, x, 22, g - 3, (3, 2, 1))
    top = poly(44, 62, [(8, 14), (52, 14), (55, 21), (5, 21)])
    c.fill(top, P, 4); c.fill(top & (yy == 14), P, 5); c.fill(top & (xx > 42), P, 3)
    for x0, x1 in ((21, 19), (38, 39)):                       # it was folded in a chest all year
        c.line(x0, 14, x1, 21, C(P, 3))
    foot = 25 + np.round(1.4 * np.sin(xx / 5.2 + .8) + .8 * np.sin(xx / 2.3)).astype(int)
    hang = (yy > 21) & (yy <= foot) & (xx >= 5) & (xx <= 55)
    c.fill(hang, P, np.where(np.sin(xx / 2.6 + .4) > .1, 3, 2)); c.fill(hang & (xx > 42), P, 2); c.fill(hang & (yy == foot - 1), 'madder', 3); c.fill(hang & (yy == foot), P, 2)
    lay(c, ball, 16, 14, 5.4, 3.2, 'tan', (4, 3, 2, 1)); c.map(12, 12, ['.1..1..1.', '1..1..1..'], {'1': C('tan', 1)}); c.rect(11, 17, 21, 17, C(S, 4)); c.rect(12, 18, 20, 18, C(S, 2))   # the pie in its dish
    lay(c, lambda n: n.map(23, 6, ['.ss..', 'sSSr.', '.SSrr', 'sSSr.r', 'sSSRr.', 'sSSR..', 'sSSR..', '.SR...'], {'s': C('tar', 5), 'S': C('tar', 4), 'r': C('tar', 3), 'R': C('tar', 2)}))
    lay(c, ball, 33, 14.6, 4.4, 2.6, 'tan', (4, 3, 2, 1)); lay(c, ball, 38, 16, 3.8, 2.4, 'tan', (4, 3, 2, 1))                                          # bread
    for x in (31, 34, 37, 39):
        c.line(x, 13 + (x > 36), x + 1, 15 + (x > 36), C('tan', 1))
    c.rect(43, 10, 44, 15, C(P, 5)); c.rect(44, 11, 44, 15, C(P, 3)); c.map(43, 7, ['f.', 'Ff', 'f.'], {'f': (C('flame', 3), C('flame', 3)), 'F': (C('flame', 4), C('flame', 4))}); c.rect(41, 16, 46, 16, C(S, 3))
    for x, y in ((48, 14), (50, 16), (47, 17)):               # pears
        lay(c, ball, x, y, 1.8, 2, 'khaki', (5, 4, 3, 2)); c.dot(x, y - 3, C(T, 1))
    c.rect(26, 18, 30, 18, C(S, 4)); c.rect(27, 19, 31, 19, C(S, 2)); c.rect(40, 19, 43, 19, C(S, 4))
    plank(c, 9, 30, 51, 33, 3); c.rect(9, 31, 51, 31, C(T, 3)); c.rect(24, 30, 24, 33, C(T, 2))      # the plank
    for x in (13, 44):
        post(c, x, 34, g, (3, 2, 1))
    ink(c)
    return done(c, 30, flame=[43, 8])


def fire_bowl():
    """The forge's own work, three feet and a rim, with half an apple tree in it."""
    c, yy, xx = canvas(32, 34)
    g, cx = 28, 15
    for x, x1 in ((cx - 6, cx - 9), (cx + 6, cx + 9)):
        c.line(x, 20, x1, g, C(S, 1)); c.line(x + 1, 20, x1 + 1, g, C(S, 0))
    ball(c, cx, 17, 9.6, 7, S, (3, 2, 1, 0), yy > 15)
    solid(c, ellipse(34, 32, cx, 15.6, 10, 3), S, 3, 1)
    c.fill(ellipse(34, 32, cx, 15.6, 8.4, 2), 'cocoa', 0)
    for x0, y0, x1, y1 in ((8, 16, 17, 12), (22, 16, 13, 12), (11, 17, 20, 15)):
        c.line(x0, y0, x1, y1, C('cocoa', 2)); c.line(x0, y0 - 1, x1, y1 - 1, C('cocoa', 3))
    c.rect(cx - 6, 20, cx - 4, 20, C(S, 4))
    ink(c)
    return done(c, cx)


def pot(which):
    c, yy, xx = canvas(22, 30)
    g, cx = 24, 10
    if which == 3:                                            # it lost its brother, and took up gardening
        c.rect(10, 12, 10, 16, C('leaf', 4)); c.dot(11, 14, C('leaf', 5)); c.dot(9, 15, C('leaf', 5))
        lay(c, lambda n: n.map(8, 8, ['.w.w.', 'wwyww', '.yYy.', 'wwyww', '.w.w.'], {'w': C(P, 5), 'y': C('flame', 3), 'Y': C('flame', 2)}))
        lay(c, lambda n: n.map(6, 16, ['4433321..', '5333221..', '.y3y21...', '.33y21...', '.y3322...', '.33332321.', '4433333322', '3333333221', '1111111111'], {**WOOD, 'y': C('thatch', 5)}))
        ink(c)
        return done(c, 10)
    body = (yy >= g - 6) & (yy <= g) & (np.abs(xx - cx) <= 4 - (yy - g + 6) * .28)
    c.fill(body, 'tile', np.where(xx < cx - 1, 4, np.where(xx < cx + 2, 3, 2)))
    c.rect(cx - 4, g - 8, cx + 4, g - 7, C('tile', 4)); c.rect(cx - 4, g - 8, cx, g - 8, C('tile', 5)); c.rect(cx - 4, g - 6, cx + 4, g - 6, C('tile', 1)); c.rect(cx + 2, g - 8, cx + 4, g - 7, C('tile', 3))
    if which == 1:
        lay(c, mound, cx, g - 9, 5, 3.6)
        for x, y in ((6, 11), (11, 10), (8, 8)):
            c.map(x, y, ['.r.', 'rRr', '.x.'], {'r': C('red', 3), 'R': C('red', 4), 'x': C('red', 1)})
        c.line(cx + 1, g - 4, cx + 2, g - 1, C('tile', 0))
    else:                                                     # lavender
        for k, (x, y) in enumerate(((7, 9), (10, 6), (13, 8), (8, 12), (12, 11))):
            c.line(x, y + 5, cx, g - 9, C('leaf', 3 + k % 2))
            c.map(x, y, ['.o', 'oO', 'oO', 'Oo', '.O'], {'o': C('lilac', 2), 'O': C('lilac', 1)})
        c.map(cx - 2, g - 4, ['k.k', '...', 'kkk'], {'k': C('tile', 1)})
    ink(c)
    return done(c, cx)


def kitchen_garden(age, mole=False):
    """One bed, one cell: sown, up, half grown, ready."""
    c, yy, xx = canvas(28, 34)
    x0, x1, y0, g = 6, 21, 14, 28
    c.rect(x0, y0, x1, g, C('earth', 1))
    for y in (y0 + 3, y0 + 7, y0 + 11):
        for x in range(x0, x1 + 1):
            c.dot(x, y + (x // 5) % 2, C('earth', 0)); c.dot(x, y - 1 + (x // 5) % 2, C('earth', 2))
    c.rect(x0, y0, x1, y0 + 1, C(T, 3)); c.rect(x0, y0, x1, y0, C(T, 5)); c.rect(x0, y0 + 2, x1, y0 + 2, C('earth', 0))
    if age == 1:
        lay(c, lambda n: n.map(7, 11, ['www', 'wow', 'wow', '.1.', '.1.', '.1.'], {'w': C(P, 5), 'o': C('hair', 2), '1': C(T, 3)}))
    if mole:                                                  # someone disagrees with the plan
        ball(c, 15, 23, 4, 2.6, 'earth', (4, 3, 2, 1))
        lay(c, lambda n: n.map(11, 16, ['..NNn...', '.NNnnnn.', '.wknwkn.', 'NwwpwwnN'.replace('N', 'n'), 'nnpPpnnx', 'pp.nn.pp', 'pp....pp'], {'N': C(S, 3), 'n': C(S, 2), 'x': C(S, 1), 'w': C(P, 5), 'k': INK, 'p': C('petal', 3), 'P': C('petal', 4)}))
    if age == 2:
        for k, (x, y) in enumerate(((7, 17), (12, 17), (17, 17), (7, 22), (12, 22), (17, 22))):
            c.map(x, y, (['a.b', '.b.', '.c.'], ['.ab', 'ab.', '.c.'], ['ab.', '.bb', '.c.'])[(k * 2 + k // 3) % 3], LEAF)
    if age == 3:
        for k, (x, y) in enumerate(((6, 13), (12, 12), (17, 13), (8, 18), (14, 18))):
            lay(c, lambda n: n.map(x, y, ['.a.b.', 'abcba', '.bcb.', '..d..'] if k % 2 else ['ab.b', 'babc', '.bcd', '.dd.'], LEAF))
    if age == 4:
        def cabbage(n, x, y, r):
            ball(n, x, y, r + .4, r, 'leaf', (6, 5, 4, 3)); n.line(x, y - r + 1, x - 1, y + r - 1, C('leaf', 3)); n.line(x, y + 1, x + r - 1, y, C('leaf', 3))
        lay(c, cabbage, 9, 16, 3.2)
        for x in (15, 19):
            c.map(x - 1, 11, ['a.b', 'bab', '.b.', '.c.'], LEAF); c.map(x - 1, 15, ['OOo', '.o.'], {'O': C('hair', 3), 'o': C('hair', 2)})
        lay(c, cabbage, 17.5, 22, 3.4)
        c.map(7, 21, ['e....', '.vv.e', 'vVVve', 'wwwww'], {'v': C('petal', 2), 'V': C('petal', 1), 'w': C(P, 4), 'e': C(P, 5)})
    c.rect(x0, g - 2, x1, g, C(T, 3)); c.rect(x0, g - 2, x1, g - 2, C(T, 5)); c.rect(x0, g, x1, g, C(T, 1))
    for x, t in ((x0, 5), (x1 - 1, 4)):
        c.rect(x, g - 4, x + 1, g, C(T, t)); c.rect(x + 1, g - 3, x + 1, g, C(T, t - 3))
    ink(c)
    return done(c, 13.5)


# ------------------------------------------------------------------ toys and tools

def swing():
    """The knight has been called in to supper. The helmet stays on watch."""
    c, yy, xx = canvas(46, 42)
    g = 36
    post(c, 7, 6, g); post(c, 35, 6, g, (4, 3, 1))
    plank(c, 4, 6, 40, 8, 4)
    for x in (16, 28):
        c.rect(x, 9, x, 28, C('thatch', 4)); c.rect(x, 12, x, 12, C('thatch', 2)); c.rect(x, 20, x, 20, C('thatch', 2))
    plank(c, 14, 29, 30, 31, 4)
    lay(c, lambda n: n.map(14, 21, HELMET, METAL))
    ink(c)
    return done(c, 22)


def kite(frame):
    """It has seen the sea, and says so to everyone."""
    c, yy, xx = canvas(34, 48)
    cx, cy = 16, 12
    m = poly(48, 34, [(cx, 2), (cx + 7, cy - 1), (cx, 23), (cx - 7, cy - 1)])
    left, high = xx < cx, yy < cy - 1
    c.fill(m, 'red', np.where(left, 3, 2)); c.fill(m & (left != high), 'flame', np.where(left, 3, 2))
    c.fill(m & (xx == cx), T, 3); c.fill(m & (yy == cy - 1), T, 3)
    c.map(cx - 4, cy + 1, ['.k...k.', '.k...k.', '.......', '..k.k..', '...k...'], {'k': INK})
    pts = [(cx + round((1 + i * .22) * np.sin(i / 3.2 + frame * np.pi / 2)), 24 + i) for i in range(18)]
    for i, (x, y) in enumerate(pts):
        c.dot(x, y, C('thatch', 4))
        if i in (4, 9, 14):
            r, t = (('water', 4), ('red', 3), ('flame', 3))[i // 5]
            c.map(x - 2, y - 1, ['o...o', 'ooOoo', 'o...o'], {'o': C(r, t), 'O': C(r, t - 1)})
    ink(c)
    return c


def toy_boat():
    """Its captain is a ladybird."""
    c, yy, xx = canvas(24, 26)
    c.rect(9, 3, 9, 16, C(T, 4)); c.rect(10, 13, 10, 16, C(T, 2))
    c.map(10, 3, ['a.....', 'aab...', 'daab..', 'bdabb.', 'bbdabb', 'cbbdab', 'ccbbda', '.ccccc'], LEAF)
    c.map(3, 15, ['5.........55', '555555555554', '.rrrrrrrrrx.', '.4444333332.', '..44333322..', '...222211...'], {**WOOD, 'r': C('red', 2), 'x': C('red', 1)})
    lay(c, lambda n: n.map(4, 12, ['.rr.', 'rkrk', 'rrrk'], {'r': C('red', 3), 'k': INK}))
    ink(c)
    return done(c, 9)


def bucket():
    c, yy, xx = canvas(20, 24)
    cx, g = 9, 18
    rod(c, arc(cx, 10, 4.6, 180, 0, squash=.9), .7, S, 3)
    for y in range(10, g + 1):
        half = 5 - (y - 10) * .2
        for x in range(int(round(cx - half)), int(round(cx + half)) + 1):
            f = (x - cx) / half
            c.dot(x, y, C(S, 3 if f < 0 else 2) if y in (12, 16) else C(T, (4 if f < -.4 else 3 if f < .3 else 2 if f < .75 else 1) - (x % 3 == 0)))
    solid(c, ellipse(24, 20, cx, 10, 5.2, 1.7), T, 4, 1); c.fill(ellipse(24, 20, cx, 10, 4, .9), 'water', 3); c.rect(cx - 3, 10, cx - 1, 10, C('water', 5))
    ink(c)
    return done(c, cx)


def broom():
    """Leaning on whatever wall is there."""
    c, yy, xx = canvas(22, 32)
    rod(c, [(13, 4), (8, 18)], .9, T, 4)
    c.map(2, 17, ['...rrrr..', '..5454322', '.55443432', '.54543332', '5445433.2', '54.4343.2', '4.43.3..2'], {**key(thatch='012345'), 'r': C('red', 2)})
    ink(c)
    return done(c, 7)


def anvil():
    """On a stump, with a horseshoe that brought luck to nobody's foot."""
    c, yy, xx = canvas(28, 28)
    g = 22
    drum(c, 13, 14, g, 5.6, -.3, (), T, 0, (-.5, .1, .6))
    solid(c, ellipse(28, 28, 13, 14, 6, 1.8), T, 4, 1)
    c.map(4, 5, ['....5555555554', '.555444444443.', '55444333333332', '.4333322222221', '...322222221..', '.....2221.....', '....322211....', '...33222211...', '...22111110...'], {str(i): C(S, i) for i in range(6)})
    c.map(18, 17, ['.ss.', 's..s', 't..t', 't..t'], {'s': C(S, 4), 't': C(S, 2)})
    ink(c)
    return done(c, 13)


def grindstone():
    c, yy, xx = canvas(30, 30)
    g = 24
    c.line(8, 14, 6, g, C(T, 4)); c.line(9, 14, 7, g, C(T, 2)); c.line(19, 14, 21, g, C(T, 3)); c.line(20, 14, 22, g, C(T, 1))
    disc, face = ellipse(30, 30, 14, 12, 7.3, 7.3), ellipse(30, 30, 14, 12, 5.2, 5.2)
    side = (xx - 14) + (yy - 12)
    c.fill(disc, S, np.where(side < -4, 5, np.where(side < 5, 4, 2))); c.fill(face, S, 3); c.fill(face & ~move(face, 1, 1), S, 2); c.fill(face & ~move(face, -1, -1), S, 4)
    plank(c, 6, 13, 22, 15, 4); c.rect(13, 12, 15, 14, C('thatch', 4)); c.dot(14, 13, C('thatch', 1))
    c.rect(23, 13, 25, 13, C(S, 3)); c.rect(25, 13, 25, 17, C(S, 2)); c.rect(24, 17, 27, 18, C(T, 4))
    ink(c)
    return done(c, 14)


def cauldron():
    """Soup for a whole street."""
    c, yy, xx = canvas(28, 30)
    g, cx = 24, 13
    for x, t in ((8, 2), (17, 1)):
        c.rect(x, g - 2, x + 1, g, C(S, t))
    ball(c, cx, 17, 7.6, 6.4, S, (3, 2, 1, 0), yy > 11)
    solid(c, ellipse(30, 28, cx, 12, 7.8, 2.6), S, 2, 1)
    c.fill(ellipse(30, 28, cx, 12, 6.4, 1.6), 'hair', 2)
    c.map(8, 11, ['.OOo.', 'O....'], {'O': C('hair', 3), 'o': C('hair', 4)}); c.map(15, 12, ['ga', '.g'], {'g': C('leaf', 5), 'a': C('leaf', 6)})
    rod(c, [(16, 11), (20, 3)], .8, T, 4)
    c.map(4, 14, ['s', 't', 't'], {'s': C(S, 3), 't': C(S, 1)}); c.map(22, 14, ['s', 't', 't'], {'s': C(S, 2), 't': C(S, 0)})
    ink(c)
    return done(c, cx)


def milk_churn():
    """Full to the lid, and a little over."""
    c, yy, xx = canvas(20, 28)
    g, cx = 22, 9
    for y in range(6, g + 1):
        half = 3 if y < 8 else 2.4 if y < 11 else min(4.6, 2.4 + (y - 10) * .8)
        for x in range(int(round(cx - half)), int(round(cx + half)) + 1):
            f = (x - cx) / half
            c.dot(x, y, C(S, (5 if f < -.45 else 4 if f < 0 else 3 if f < .6 else 2) - (y in (8, 14, g))))
    c.map(4, 10, ['.s', 's.', 's.', '.s'], {'s': C(S, 3)}); c.map(13, 10, ['s.', '.s', '.s', 's.'], {'s': C(S, 2)})
    c.rect(8, 4, 10, 5, C(S, 3)); c.dot(8, 4, C(S, 5))
    c.map(8, 7, ['www', 'www', '.ww', '.wW', '.ww', '..w', '..w', '..w', '..W'], {'w': C(P, 5), 'W': C(P, 4)})
    ink(c)
    return done(c, cx)


# ------------------------------------------------------------------ water

def well_small():
    """Older than the village. It has never been dry, and never let anyone forget it."""
    w, h = 30, 40
    c, yy, xx = canvas(w, h)
    cx, top, g = 14, 22, 33
    body = (np.abs(xx - cx) <= 8) & (yy >= top) & (yy <= g - 3.3 + np.sqrt(np.clip(1 - ((xx - cx) / 8.6) ** 2, 0, 1)) * 3.2)
    c.fill(body, S, 1)
    for y, row in ((26, ((-8, 0, 4), (1, 5, 3), (6, 8, 1))), (30, ((-8, -5, 3), (-4, 3, 4), (4, 8, 2)))):
        for x0, x1, t in row:                                 # its stones, a dark joint between them
            sag = np.round(3 * np.sqrt(np.clip(1 - ((xx - cx) / 9) ** 2, 0, 1)) - 3)
            solid(c, body & (xx - cx >= x0) & (xx - cx <= x1) & (yy - sag >= y) & (yy - sag <= y + 2 + (y > 26)), S, t, 1)
    rim, mouth = ellipse(h, w, cx, top, 8.8, 3.9), ellipse(h, w, cx, top + .3, 5.9, 2.2)
    c.fill(rim, S, np.where(xx + yy * 2 < cx + top * 2 - 5, 5, np.where((xx - cx) + (yy - top) * 2 > 6, 3, 4)))
    c.fill(mouth, 'ink', 0); c.fill(mouth & (yy > top + 1), 'water', 2)
    post(c, cx - 8, 9, top + 1, (5, 3)); post(c, cx + 7, 9, top + 1, (4, 2))
    plank(c, cx - 9, 7, cx + 9, 9, 4); c.rect(cx - 2, 6, cx + 2, 10, C('thatch', 4)); c.rect(cx - 1, 6, cx - 1, 10, C('thatch', 5)); c.rect(cx + 1, 6, cx + 1, 10, C('thatch', 2)); c.rect(cx + 2, 6, cx + 2, 10, C('thatch', 3))
    lay(c, lambda n: n.map(cx - 3, 11, ['..sss..', '.s...s.', '4WWWWW2', 'ccccccc', '4443221', '.ccccc.'], {**WOOD, 's': C(S, 3), 'c': C(S, 3), 'W': C('water', 4)}))
    c.rect(cx - 7, 29, cx - 5, 29, C('leaf', 5)); c.rect(cx - 7, 30, cx - 6, 30, C('leaf', 3)); c.rect(cx + 3, 31, cx + 5, 31, C('leaf', 4))
    ink(c)
    return done(c, cx)


@cache
def stone_wyrm(z=.76):
    """Fafnyr as the village's mason remembers him, in clay (clay.py), then in stone: his neck arched over the water, his tail round the rock."""
    stone = lambda base=1, steps=(-.4, 0, .42, .85), **k: Skin(S, base, steps, **k)
    hide, horn, spike = stone(group='hide'), stone(2, (-.15, .3, .75), group='horn'), stone(2, (0, .6))
    c = Clay(80, 78, (42, 66), np.pi - .5)
    c.deep = .15
    at = lambda *p: tuple(np.array(p, float) * z)
    ball = lambda p, size, skin: c.ball(Joint(at(*p)), at(*size), skin)
    limb = lambda pts, thick, skin: c.limb([at(*p) for p in pts], at(*thick), skin)
    ball((-7, 8, 0), (9, 8, 7.6), hide)
    neck, thick = np.array(((-6, 9, 0), (1, 13, 0), (4, 22, 0), (0, 31, 0), (2, 39, 0), (9, 42, 0)), float), (8, 7.6, 6, 4.6, 4, 3.6)
    limb(neck, thick, hide)
    for i in range(1, 5):                                     # the crest down the back of his neck
        for k in (0, .5):
            p, q = neck[i] * (1 - k) + neck[i + 1] * k, neck[i + 1] - neck[i]
            q, r = q / np.linalg.norm(q), thick[i] * (1 - k) + thick[i + 1] * k
            out = np.array((-q[1], q[0], 0))
            limb((p + out * (r - 1), p + out * (r + 3.4) - q * 1.6), (2, .5), spike)
    skull(c, Joint(at(11, 40.5, 0)).to(0, 0, 0, pitch=-.75), .84, stone(group='head'), stone(2, (-.1, .5), group='jaw'), horn, jaw=.42, eye=['.kk', 'kk.'], key={'k': C(S, 0)},
          horns=((-1, 3, 2), (-6.5, 4.4, 3.4), (-12, 4.2, 4.4), (-16, 6.4, 4.6)))
    for k in (1, -1):
        limb(((3, 14, 5.4 * k), (9, 8.5, 6.6 * k), (7.5, 1.5, 6.4 * k)), (3.8, 2.8, 2.5), hide.like(group='arm%d' % k))
        ball((-6, 7, 6.4 * k), (6.8, 6.8, 3.6), hide.like(group='leg%d' % k))
        limb(((-4, 3, 8 * k), (3, 1.4, 8.2 * k)), (2.8, 2.4), hide.like(group='leg%d' % k))
        for f, s in ((9.5, 6.4), (5, 8.2)):
            for t in (-1.9, .6):
                limb(((f, 1, s * k + t), (f + 2.6, .2, s * k + t * 1.2)), (1.6, .7), horn.like(group=None))
    limb(((-14, 7, 0), (-20, 3.4, -4), (-18, 1, -12), (-8, -1.5, -16), (2, -3, -15)), (5, 3.8, 3, 2.4, 1.5), hide.like(group='tail'))
    c.sheet([at(*p) for p in ((1, -3, -15), (4, .2, -14.6), (10, -4, -13.6), (3, -6.4, -14.6))], spike)
    skin, bone = stone(1, (-.35, .1, .6), grain=folded, group='sail'), stone(2, (-.3, .1, .6), group='sail')
    for k, p, sail in ((1, (-1, 21, 4), ((0, 0, 0), (-1, 11, 3), (1, 22, 6), (-11, 30, 9), (-15, 20, 8), (-13, 9, 6), (-7, -4, 1))),
                       (-1, (-3, 20, -5), ((0, 0, 0), (-5, 11, 3), (-8, 22, 5), (-26, 27, 7), (-26, 13, 6), (-18, 2, 5), (-8, -8, 1)))):
        wing(c, Joint(at(*p)), k, [at(*q) for q in sail], skin, bone, horn)
    o = c.paint()
    o.c = np.where((o.c < 0) | (o.c == INK), o.c, C(S, 0) + np.clip(o.c % 8, 0, 5))   # his teeth too
    o.glow[:] = -1
    return o


def fountain(frame):
    """What the village asked its mason for was a dragon. He gave it water to pour, and two steps to sit on while it does."""
    w, h = 72, 88
    c, yy, xx = canvas(w, h)
    cx, g = 35, 62                                            # the middle of its foot, on the ground
    def tier(up, tall, rx, ry, joints):
        """A round of slabs: its top, `up` + `tall` off the ground, and the side it shows us."""
        top = ellipse(h, w, cx, g - up - tall, rx, ry)
        side = np.any([move(top, 0, k) for k in range(1, tall + 1)], axis=0) & ~top
        turn = (xx - cx) / rx
        c.fill(top, S, np.where(turn < .62, 4, 3))
        c.fill(top & ~move(top, 0, -1), S, np.where(turn < .5, 5, 4))   # the lip of the step, worn
        c.fill(side, S, np.where(turn < -.6, 2, np.where(turn < .4, 1, 0)))
        c.fill(side & ~move(top, 0, 1) & ~move(top, 0, 2), S, np.where(turn < -.6, 3, np.where(turn < .4, 2, 1)))
        for x in joints:                                      # its slabs, cut toward the middle
            low = int(round(g - up - tall + ry * np.sqrt(1 - (x / rx) ** 2)))
            for k in range(-4, tall + 1):
                px, py = int(round(cx + x * (1 + min(0, k) * .02))), low + k
                if (top | side)[py, px]:
                    c.dot(px, py, C(S, 0 if side[py, px] else 2))
        return top, side
    tier(0, 3, 28.5, 20.6, (-23, -9, 7, 20))
    tier(3, 3, 24.5, 17, (-16, 0, 14))
    wall, rx, ry = 7, 20.5, 13.2
    top, side = tier(6, wall, rx, ry, ())
    c.fill(side & ~move(top, 0, 1), S, np.where(xx < cx - 9, 3, np.where(xx < cx + 8, 2, 1)))
    y0 = g - 6 - wall                                         # the middle of the rim, where the water stands
    for x in range(-17, 19, 5):                               # its panels
        sag = y0 + ry * np.sqrt(1 - (x / rx) ** 2)
        for k in range(2, wall):
            c.dot(cx + x, int(sag) + k, C(S, 1 if x < 8 else 0)); c.dot(cx + x + 1, int(sag) + k, C(S, 4 if x < -6 else 3 if x < 8 else 2))
    c.fill(ellipse(h, w, cx, y0, 17.8, 10.8), S, 2)
    pool = ellipse(h, w, cx, y0 + 1, 17, 10)
    c.fill(pool, 'water', 3); c.fill(pool & (yy < y0 - 4), 'water', 2); c.fill(pool & ~move(pool, 0, 2), 'water', 1)
    def shine(x, y, n, tone=4):                               # light on the water, which shines at night too
        for i in range(int(x), int(x) + n):
            if pool[y, i]:
                c.dot(i, y, C('water', tone)); c.glow[y, i] = C('water', tone - 1)
    for k, (x, y, n) in enumerate(((cx - 3, y0 + 9, 8), (cx - 14, y0 + 6, 5), (cx + 7, y0 + 7, 6), (cx - 13, y0 - 1, 4), (cx - 5, y0 + 6, 5))):
        x += (0, 1, 2, 2, 1, 0)[(frame + k * 2) % 6]
        shine(x, y, n); shine(x + n // 2, y, 2, 5)
    for k, (x, y) in enumerate(((cx - 8, y0 + 8), (cx + 3, y0 + 7), (cx + 11, y0 + 5))):  # wishes
        if (frame + k * 2) % 6:
            c.dot(x, y, C('gold', 3)); c.dot(x + 1, y, C('gold', 4))
    lay(c, ball, cx + 6, y0 - 1, 11, 5, S, (3, 2, 2, 1))      # the rock he sits on
    c.map(cx + 11, y0 + 2, ['.ab.', 'bccb'], LEAF); c.map(cx - 3, y0 + 1, ['ab.', 'bcb'], LEAF)
    wyrm = stone_wyrm()
    left, top = cx + 7 - 42, y0 - 2 - 66
    c.put(wyrm, left, top)
    snout = np.argwhere(wyrm.a[:40])                          # the tip of his snout: the leftmost of his head
    snout = snout[snout[:, 1] <= snout[:, 1].min() + 3].max(0)
    x0, y1 = left + snout[1] - 1, top + snout[0]
    x2, y2 = x0 - 3, y0 + 4
    for i, y in enumerate(range(y1, y2 + 1)):                 # the water he pours, and where it falls
        x = int(round(x0 + (x2 - x0) * (i / (y2 - y1 + 1)) ** .45))
        for k in range(3):
            t = (5 if (i - frame * 2) % 6 < 3 else 4) - (k == 2)
            c.dot(x + k, y, C('water', t)); c.glow[y, x + k] = C('water', t - 1)
    r = 1 + frame % 3
    shine(x2 - r - 1, y2 + 1, 2, 5); shine(x2 + 2 + r, y2 + 1, 2, 5); shine(x2, y2 + 2, 3, 5)
    for x, y, n in ((cx - 21, g + 8, 4), (cx + 12, g + 13, 5), (cx - 6, g + 16, 3)):  # moss on the steps
        c.map(x, y, ['b' * n, 'c' * (n - 1)], LEAF)
    ink(c)
    return c


def trough():
    """For the horses, says the sign. There is no sign, says the duck."""
    c, yy, xx = canvas(42, 28)
    g = 22
    m = (yy >= 12) & (yy <= g) & (np.abs(xx - 19) <= 15 - (yy > g - 2)) & ~((yy == 12) & (np.abs(xx - 19) > 14))
    c.fill(m, T, np.where(yy < 14, 4, np.where(yy < g - 3, 3, 2))); c.fill(m & (xx > 29), T, 2); c.fill(m & (xx > 32), T, 1)
    for x, y, n in ((6, 17, 9), (17, 16, 7), (12, 20, 11), (25, 19, 5)):
        c.rect(x, y, x + n, y, C(T, 1)); c.rect(x, y + 1, x + n - 2, y + 1, C(T, 4 if x < 20 else 3))
    water = ellipse(28, 42, 19, 13, 12.8, 1.9)
    c.fill(ellipse(28, 42, 19, 13, 14.6, 2.7), T, 5); c.fill(water, 'water', 2); c.rect(9, 13, 14, 13, C('water', 4)); c.rect(25, 14, 29, 14, C('water', 4))
    lay(c, lambda n: n.map(17, 5, ['.ggg.....', 'okgg.....', 'ogGg...nn', '.www..nnn', '.bbbbbbvv', '.bbvvvbv.', '..bbbbb..'], {'g': C('water', 3), 'G': C('water', 1), 'k': C(P, 5), 'o': C('flame', 2), 'w': C(P, 5), 'b': C(P, 4), 'v': C(P, 2), 'n': C(T, 1)}))
    c.rect(16, 13, 25, 13, C('water', 5)); c.rect(17, 14, 23, 14, C('water', 3))
    ink(c)
    return done(c, 19)


# ------------------------------------------------------------------ the quest's own

COIN = ['.YY.', 'YyyO', 'YyoO', '.OO.']
GOLD = {'Y': C('flame', 4), 'y': C('flame', 3), 'o': C('flame', 2), 'O': C('flame', 1)}


def pouch():
    c, yy, xx = canvas(24, 22)
    g = 16
    lay(c, ball, 9, g - 4, 5.2, 4.6, T, (4, 3, 2, 1))
    lay(c, lambda n: n.map(6, 4, ['4.4.3', '44433', '.yyo.'], {'4': C(T, 4), '3': C(T, 2), 'y': C('flame', 3), 'o': C('flame', 1)}))
    for x, y in ((13, g - 6), (15, g - 3), (11, g - 3)):
        lay(c, lambda n: n.map(x, y, COIN, GOLD))
    return done(c, 11)


def letter():
    """Sealed with a heart. It has come a long way to lie here."""
    c, yy, xx = canvas(22, 18)
    face = ['vwwwwwwwwwwwv', 'wvwwwwwwwwwvw', 'wwvvw.w.wvvww', 'wwwwvrvrvwwww', 'wwwwwrRrwwwwW', 'wwwwwwrwwwwWW', 'WWWWWWWWWWWWW', 'VVVVVVVVVVVVV']
    for j, row in enumerate(face):                            # it lies a little askew
        for i, ch in enumerate(row):
            c.dot(4 + i, 5 + j - (i + 1) // 5, {'w': C(P, 5), 'v': C(P, 2), 'W': C(P, 4), 'V': C(P, 3), 'r': C('red', 2), 'R': C('red', 4), '.': C(P, 5)}[ch])
    ink(c)
    return done(c, 10.5)


def grave(which):
    """Mossy and leaning, or new and visited, or a knight's, who still hopes for a better hat."""
    c, yy, xx = canvas(28, 32)
    g, cx = 26, 13
    if which < 3:
        lean = (0, -1, 1)[which]
        wide = 6 if which == 1 else 5.4
        for y in range(9 if which == 1 else 12, g):
            top = 15 if which == 1 else 17
            half = wide * np.sqrt(max(0, 1 - ((top - y) / (top - 8.5 if which == 1 else 6)) ** 2)) if y < top else wide
            o = lean * (g - y) // 9
            for x in range(int(round(cx - half)), int(round(cx + half)) + 1):
                f = (x - cx) / wide
                c.dot(x + o, y, C(S, 4 if f < -.5 else 3 if f < .5 else 2 if f < .85 else 1))
        c.fill(c.a & ~move(c.a, 1, 1), S, 5); c.fill(c.a & ~move(c.a, -1, -1), S, 1)
        for y, n in ((16, 5), (18, 7), (20, 4)):
            c.rect(cx - n // 2 - (which == 1) * (g - y) // 9, y, cx + n // 2 - (which == 1) * (g - y) // 9, y, C(S, 1))
        if which == 1:
            c.map(6, 9, ['..mm', '.mMMm', 'mMM..', 'MM...', 'M....'], {'m': C('leaf', 5), 'M': C('leaf', 3)}); c.map(14, 22, ['.mmm', 'mMMMm', 'MMMMM'], {'m': C('leaf', 5), 'M': C('leaf', 3)})
        else:
            for x, y, r, t in ((5, 19, 'petal', 3), (9, 21, 'flame', 3), (3, 22, 'blue', 3), (7, 23, 'petal', 4)):
                c.rect(x + 1, y + 2, x + 1, g - 1, C('leaf', 4)); c.map(x, y, ['.o.', 'oOo', '.o.'], {'o': C(r, t), 'O': C('flame', 3 if r != 'flame' else 1)})
    else:
        post(c, cx - 1, 9, g - 1, (4, 3, 1)); plank(c, cx - 5, 14, cx + 5, 16, 3)
        lay(c, lambda n: n.map(cx - 5, 4, ['...345...', '..34554..', '.3455443.', '.34444432', '.3kkkkk32', '.34443321', '..443321.'], {**{str(i): C(S, i) for i in range(6)}, 'k': INK}))
        c.map(cx - 1, 1, ['.r.r', 'rRr.', '.r..'], {'r': C('red', 2), 'R': C('red', 3)})
    ball(c, cx, g, 8, 2.4, 'earth', (4, 3, 2, 1), yy <= g)
    for x, h in ((5, 3), (7, 2), (18, 3), (20, 2), (13, 1)):
        c.line(x, g, x + (x > 12) * 2 - 1, g - h, C('grass', 4)); c.dot(x, g, C('grass', 2))
    ink(c)
    return done(c, cx)


def shrine():
    """A stone, a candle, and the bun somebody could have eaten."""
    c, yy, xx = canvas(28, 34)
    g, cx = 28, 13
    m = (yy >= 9) & (yy <= g) & (np.abs(xx - cx) <= 6) | ellipse(34, 28, cx, 10, 6.4, 5.4) & (yy < 11)
    c.fill(m, S, np.where(xx < cx - 3, 4, np.where(xx < cx + 4, 3, 2))); c.fill(m & ~move(m, 1, 1), S, 5); c.fill(m & ~move(m, -1, -1), S, 1)
    niche = (yy >= 11) & (yy <= 21) & (np.abs(xx - cx) <= 3) | ellipse(34, 28, cx, 11.5, 3.4, 3)
    c.fill(niche, 'ink', 1)
    c.glow = np.where(niche, C('flame', 0), c.glow); c.glow = np.where(niche & (np.hypot(xx - cx, yy - 13) < 3.2), C('flame', 1), c.glow)
    c.rect(cx - 1, 16, cx + 1, 21, C(P, 5)); c.rect(cx + 1, 17, cx + 1, 21, C(P, 3)); c.dot(cx - 1, 18, C(P, 3))
    c.map(cx - 1, 11, ['.f.', '.F.', 'fFf', '.G.'], {'f': (C('flame', 2), C('flame', 3)), 'F': (C('flame', 4), C('flame', 4)), 'G': (C('flame', 3), C('flame', 4))})
    plank(c, cx - 8, 22, cx + 8, 24, 4, S)
    ball(c, cx + 5, 21, 2.6, 1.9, 'hair', (4, 3, 2, 1), yy < 22)
    c.map(4, 20, ['.p.', 'pyp', '.p.'], {'p': C('petal', 3), 'y': C('flame', 3)})
    c.rect(cx - 6, 25, cx + 6, g, C(S, 2)); c.rect(cx - 6, 25, cx - 2, g, C(S, 3)); c.rect(cx - 6, 25, cx + 6, 25, C(S, 1))
    for x, y, n in ((5, 7, 3), (6, 27, 4), (16, 26, 3)):
        c.rect(x, y, x + n, y, C('leaf', 5)); c.rect(x, y + 1, x + n - 1, y + 1, C('leaf', 3))
    ink(c)
    return done(c, cx, flame=[cx, 13])


def statue():
    """To the first courier. The pigeon is not part of it; it is only there every day."""
    w, h = 40, 60
    c, yy, xx = canvas(w, h)
    g, cx = 53, 19
    line = (S, 1)
    lay(c, lambda n: n.map(cx + 4, 23, ['....44....', '..4444444.4', '4443332.443', '333.....32.', '.........2.'], {str(i): C(S, i) for i in range(6)}))   # the scarf, in a wind of stone
    for x in (cx - 4, cx + 1):
        c.rect(x, 38, x + 3, 41, C(S, 3)); c.rect(x, 38, x, 41, C(S, 4)); c.rect(x + 3, 38, x + 3, 41, C(S, 1))
    cloak = poly(h, w, [(cx - 4, 25), (cx + 4, 25), (cx + 7, 38), (cx - 7, 38)])
    def cloth(n):
        n.fill(cloak, S, np.where(xx < cx - 3, 4, np.where(xx < cx + 3, 3, 2))); n.fill(cloak & ~move(cloak, 1, 1), S, 5); n.fill(cloak & ~move(cloak, -1, -1), S, 1)
        for x0, x1 in ((cx - 2, cx - 4), (cx + 2, cx + 3)):
            n.line(x0, 31, x1, 37, C(S, 2 if x0 < cx else 1)); n.line(x0 - 1, 31, x1 - 1, 37, C(S, 4 if x0 < cx else 3))
    lay(c, cloth, line=line)
    c.line(cx - 4, 27, cx + 4, 33, C(S, 1)); c.line(cx - 4, 26, cx + 4, 32, C(S, 5))       # strap and satchel
    lay(c, lambda n: (n.rect(cx + 2, 31, cx + 9, 36, C(S, 3)), n.rect(cx + 2, 31, cx + 9, 31, C(S, 5)), n.rect(cx + 2, 33, cx + 9, 33, C(S, 1)), n.rect(cx + 8, 32, cx + 9, 36, C(S, 2)), n.rect(cx + 5, 33, cx + 6, 34, C(S, 5))), line=line)
    lay(c, rod, [(cx - 4, 27), (cx - 8, 25), (cx - 9, 20)], 1.6, S, 4, line=line)          # the arm that holds up the letter
    lay(c, lambda n: n.map(cx - 14, 13, ['55555555', '52555525', '55255255', '55522555', '55555554', '44444443'], {str(i): C(S, i) for i in range(6)}))
    lay(c, ball, cx, 19.5, 6, 6, S, (5, 4, 3, 2), line=line)                                # hood, face
    face = ellipse(h, w, cx - .5, 21, 3.8, 3.4)
    c.fill(face, S, 5); c.fill(face & ~move(face, 0, 1), S, 2); c.fill(face & (xx > cx + 1), S, 4)
    c.map(cx - 3, 20, ['k..k', 'k..k', '....', '.xx.'], {'k': C(S, 0), 'x': C(S, 2)})
    lay(c, lambda n: (n.rect(cx - 4, 25, cx + 4, 26, C(S, 4)), n.rect(cx - 4, 26, cx + 4, 26, C(S, 2))), line=line)
    for y, t in ((42, 5), (43, 4), (44, 2)):
        c.rect(cx - 8, y, cx + 8, y, C(S, t))
    c.rect(cx - 7, 45, cx + 7, g - 3, C(S, 3)); c.rect(cx - 7, 45, cx - 5, g - 3, C(S, 4)); c.rect(cx + 4, 45, cx + 7, g - 3, C(S, 2)); c.rect(cx - 7, 45, cx + 7, 45, C(S, 1))
    c.rect(cx - 9, g - 2, cx + 9, g, C(S, 3)); c.rect(cx - 9, g - 2, cx + 9, g - 2, C(S, 5)); c.rect(cx - 9, g, cx + 9, g, C(S, 1))
    c.map(cx - 3, 46, ['yyyyyyy', 'yOyyyOo', 'yyOyOyo', 'ooooooo'], {'y': C('thatch', 4), 'O': C('thatch', 1), 'o': C('thatch', 2)})
    lay(c, lambda n: n.map(cx - 3, 8, ['..gg...', '.ogkg..', '..GgG..', '..ggggb', '...ggbb', '...c.c.'], {'g': C('lilac', 2), 'G': C('leaf', 3), 'k': INK, 'o': C('flame', 2), 'b': C('lilac', 1), 'c': C('hair', 2)}))
    for x, y, k in ((cx - 9, g - 1, 3), (cx + 4, 43, 4), (cx - 6, 37, 2)):
        c.rect(x, y, x + k, y, C('leaf', 5)); c.rect(x, y + 1, x + k - 1, y + 1, C('leaf', 3))
    ink(c)
    return done(c, cx)


# ------------------------------------------------------------------ all of them

def pieces():
    p = dict(kennel=kennel(), hen_house=hen_house(), dovecote=dovecote(), planter=planter(), planter_2=planter(2), planter_3=planter(3), tubs=tubs(), oak_bench=oak_bench(), long_table=long_table(), fire_bowl=fire_bowl(), swing=swing(), kite=done([kite(f) for f in range(4)], 16), toy_boat=toy_boat(),
             bucket=bucket(), broom=broom(), anvil=anvil(), grindstone=grindstone(), cauldron=cauldron(), milk_churn=milk_churn(), well_small=well_small(), fountain=done([fountain(f) for f in range(6)], 35),
             trough=trough(), pouch=pouch(), letter=letter(), shrine=shrine(), statue=statue(),
             garland_oak=garland(112, -49, 10, 8, (.3, .76)), garland_lamp=garland(150, 36, 13, 3641, (.385, .62, .84)), garland_dragon=garland(152, 16, 10, 23, (.27, .7)))
    for n in (1, 2, 3):
        p['washing_%d' % n], p['pot_%d' % n], p['grave_%d' % n] = washing(n), pot(n), grave(n)
    for n in (1, 2, 3, 4):
        p['kitchen_garden_%d' % n] = kitchen_garden(n)
    p['kitchen_garden_1_2'] = kitchen_garden(1, True)
    for kind in ('red', 'blue', 'yellow'):
        p['flowerbed_' + kind] = flowerbed(kind)
    return p
