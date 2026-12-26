"""What people live with: lamps, wells, stalls, fences, chests, all that stands about a village. One small joke each.

python -B things.py [folder]: draws them all again from nothing: things.png, things_lit.png, things.json."""
import sys
from functools import partial
import things_harbour as harbour
import things_yard as yard
from things_shapes import *

# ------------------------------------------------------------------ light

DRAGON = '''
.5........
.45.......
..455554..
.4444k4445
.444444444
.34kwkwkwk
.33rrrrr..
..2333332.'''.split()


def crook(c, x, top, frame, lit, flip=False):
    """A shepherd's crook that ends in a small dragon: it carries the light now. `x`: the post's left column."""
    s, mid = (-1 if flip else 1), x + 1
    rod(c, arc(mid + s * 4.4, top + 6.4, 4.6, 0 if flip else 180, 118 if flip else 62), 1.5)
    hx = mid - 13 if flip else mid + 4
    c.map(hx, top - 1, DRAGON, {**WOOD, 'w': C(P, 5), 'r': C('red', 2)}, flip=flip)
    lx = mid - 14 if flip else mid + 8
    c.dot(lx + 3, top + 7, C(S, 2))
    lantern(c, lx, top + 8, frame, lit)
    return [lx + 3, top + 14]


def cobble_foot(c, cx, y):
    """Three round stones that hold a post up. `y`: their last row."""
    ball(c, cx - 4, y - 1.5, 3.2, 2.1, S, (4, 3, 2, 1))
    ball(c, cx + 4, y - 1.2, 3.2, 1.9, S, (3, 2, 2, 1))
    ball(c, cx + .5, y - .8, 3.2, 1.7, S, (4, 3, 2, 1))


def lamp_post(frame=0, lit=True, left=False):
    c, yy, xx = canvas(44, 50)
    x, top, g = 30 if left else 10, 5, 43
    post(c, x, top + 6, g - 1)
    flame = crook(c, x, top, frame, lit, left)
    cobble_foot(c, x + 1, g)
    ink(c)
    return c, x + 1, flame


def lamp_double(frame=0, lit=True):
    c, yy, xx = canvas(56, 50)
    x, top, g = 26, 5, 43
    post(c, x, top + 5, g - 1)
    a = crook(c, x, top, (frame + 2) % 4, lit, flip=True)
    b = crook(c, x, top, frame, lit)
    ball(c, x + 1, top + 3, 1.6, 1.6, 'thatch', (5, 4, 3, 2))
    cobble_foot(c, x + 1, g)
    ink(c)
    return c, x + 1, a, b


def lamp_wall(frame=0, lit=True, left=False):
    """On a wall: the same small dragon leans out of its plate to see who comes in."""
    c, yy, xx = canvas(24, 30)
    plate, heart = (16, 8) if left else (2, 11)
    c.map(6 if left else 4, 3, DRAGON, {**WOOD, 'w': C(P, 5), 'r': C('red', 2)}, flip=left)
    post(c, plate, 4, 11, (4, 2) if left else (5, 3)); c.dot(plate, 6, C(S, 5)); c.dot(plate, 10, C(S, 5))
    c.dot(heart, 11, C(S, 2))
    lantern(c, heart - 3, 12, frame, lit)
    ink(c)
    return c, heart, [heart, 18]


CAGE = '''
......5......
.....54......
.....53......
...5555443...
..555444332..
.55.......32.
55.........32
5...........2
5...........2
4...........2
4...........1
44.........21
.444.....221.
..444433321..
...4333221...
.....421.....'''.split()
COAL = ['..yyo..', '.yYYoo.', 'yYYYoor', 'yYYooor', 'oYoooxr', '.ooorx.', '..xrx..']


def ember(frame, lit):
    """The dragon's ember beats like a heart: one frame of its light, and the sooty air round it."""
    beat = (0, 1, 0, -1)[frame]
    k = {'Y': (C('flame', 3), C('flame', min(4, 4 + beat))), 'y': (C('flame', 2), C('flame', 3 + (beat > 0))), 'o': (C('flame', 1), C('flame', 2 + (beat > 0))), 'r': (C('red', 2), C('flame', 1)), 'x': (C('red', 1), C('flame', 0 + (beat > 0)))}
    return k if lit else {'Y': C(S, 2), 'y': C(S, 2), 'o': C(S, 1), 'r': C(S, 0), 'x': C('red', 0)}


def lamp_ember(frame=0, lit=True):
    """The lamps of the road: a brass cage, and in it an ember of the dragon."""
    c, yy, xx = canvas(30, 50)
    x, g = 13, 43
    post(c, x, 19, g - 1)
    c.rect(x, 24, x + 2, 24, C('thatch', 5)); c.rect(x, 25, x + 2, 25, C('thatch', 2))
    air = ellipse(50, 30, 14, 11.5, 5.8, 5.6)
    c.fill(air, 'ink', 1)
    if lit:
        c.glow = np.where(air, C('flame', 0), c.glow)
    c.map(11, 8, COAL, ember(frame, lit))
    for y in range(7, 17):                                    # two bars in front, bent as a cage's are
        bend = (abs(y - 11.5) > 3) + (abs(y - 11.5) > 4)
        c.dot(11 + bend, y, C('thatch', 4)); c.dot(17 - bend, y, C('thatch', 2))
    c.map(8, 3, CAGE, key(thatch='012345'))
    cobble_foot(c, x + 1, g)
    ink(c)
    return c, x + 1, [14, 11]


# ------------------------------------------------------------------ wood

def picket(c, x, top, foot, tones=(5, 4, 4, 2), ramp=T):
    """Four wide, round-headed."""
    for i, t in enumerate(tones):
        c.rect(x + i, top + (i in (0, 3)), x + i, foot, C(ramp, t))


def fence(n, winter=False):
    """One cell of picket fence. Which neighbours are fence too: N=1, E=2, S=4, W=8. Half a picket on the border: the neighbour has the other half.
    What runs north goes away from us: one sees the top of its rail, nailed half way up the neighbour's post (so draw the back row first)."""
    c, yy, xx = canvas(48, 48)
    X, Y = 16, 16
    for y in (5, 10):
        for bit, x0, x1 in ((2, 8, 20), (8, -5, 8)):
            if n & bit:
                c.rect(X + x0, Y + y, X + x1, Y + y, C(T, 3)); c.rect(X + x0, Y + y + 1, X + x1, Y + y + 1, C(T, 1))
    if n & 2:
        picket(c, X + 14, Y + 4, Y + 14)
    if n & 8:
        picket(c, X - 2, Y + 4, Y + 14)
    lay(c, picket, X + 6, Y + 2, Y + 14)
    if n & 10 or not n:
        for y in (5, 10):
            c.dot(X + 7, Y + y, C(T, 1))
    if winter:
        snow(c, 0, 2)
    if n & 1:                                                 # over this post's head and the neighbour's foot
        c.rect(X + 7, Y - 10, X + 7, Y + 5, C(T, 5)); c.rect(X + 8, Y - 10, X + 8, Y + 5, C(T, 3))
        if winter:
            c.rect(X + 7, Y - 10, X + 7, Y + 3, C('snow', 5)); c.rect(X + 8, Y - 10, X + 8, Y + 3, C('snow', 3))
        c.rect(X + 7, Y - 11, X + 8, Y - 11, C(T, 1)); c.rect(X + 7, Y + 6, X + 8, Y + 6, C(T, 1))
        c.dot(X + 7, Y - 9, C(S, 3)); c.dot(X + 7, Y + 4, C(S, 3))
        for y in (Y - 1, Y, Y + 1):
            c.dot(X + 6, y, INK); c.dot(X + 9, y, INK)
    rail = c.a & (yy < Y + 1) & (np.abs(xx - X - 7.5) < 1)    # bare over the neighbour's post: no line of its own there
    ink(c)
    c.c[(yy < Y - 1) & ~rail & c.a & (np.abs(xx - X - 7.5) < 3)] = -1
    c.c[:, :X], c.c[:, X + 16:] = -1, -1
    return done(c, X + 8, cut=(X, X + 15))


def gate(shut, winter=False):
    """It hangs between two halves of picket, so it stands in a run of fence as any cell does. A bell on it, because of the hen."""
    c, yy, xx = canvas(48, 48)
    X, Y = 16, 16
    bell = lambda n, x, y: n.map(x, y, ['.y.', 'yYo', 'YYo'], {'y': C('flame', 3), 'Y': C('flame', 2), 'o': C('flame', 1)})
    picket(c, X + 14, Y + 4, Y + 14); picket(c, X - 2, Y + 4, Y + 14)
    def leaf(n):
        for i in range(10):
            x = X + 3 + i
            n.rect(x, Y + 1 + (0, 0, 0, 1, 2)[int(abs(i - 4.5))], x, Y + 13, C(T, (5, 4, 2)[i % 3] - (i > 7)))
        for y in (6, 11):
            n.rect(X + 3, Y + y, X + 12, Y + y, C(T, 4)); n.rect(X + 3, Y + y + 1, X + 12, Y + y + 1, C(T, 1))
        n.map(X + 6, Y + 3, ['k.k', 'kkk', '.k.'], {'k': C(T, 0)})
    if shut:
        lay(c, leaf)
        lay(c, bell, X + 10, Y + 8)
    else:                                                     # swung away from us: seen on its edge
        lay(c, lambda n: (n.rect(X + 3, Y - 5, X + 4, Y + 12, C(T, 4)), n.rect(X + 5, Y - 6, X + 5, Y + 9, C(T, 2)), n.rect(X + 4, Y - 6, X + 4, Y - 6, C(T, 5))))
        lay(c, bell, X + 6, Y - 2)
    if winter:
        snow(c, 0, 2)
    ink(c)
    c.c[:, :X], c.c[:, X + 16:] = -1, -1
    return done(c, X + 8, cut=(X, X + 15))


def signpost():
    """Two ways to go, and a robin who knows a third."""
    c, yy, xx = canvas(44, 44)
    x, g = 20, 39
    post(c, x, 9, g - 1)
    for pts, y in (([(12, 12), (32, 11), (36, 15), (32, 19), (12, 19)], 12), ([(31, 21), (13, 22), (9, 25), (13, 29), (31, 28)], 22)):
        solid(c, poly(44, 44, pts), T, 4, 2)
    dark = {'x': C(T, 1)}
    c.map(15, 14, ['..x..', '.xxx.', 'xxxxx', '.x.x.'], dark); c.map(23, 14, ['xx.xxx.x', '........', 'xxx.xx..'], dark)
    c.map(24, 23, ['...x..', '.xxxx.', 'xxxxxx'], dark); c.map(13, 24, ['xxx.xx.x', '........', '..xx.xxx'], dark)
    for y in (13, 23):
        c.dot(x + 1, y, C(S, 5)); c.dot(x + 1, y + 4, C(S, 5))
    c.map(18, 3, ['.bbb..', 'cbkbb.', '.rrbbb', '.rwbb.', '..k...'], {'b': C(T, 3), 'k': INK, 'c': C('flame', 1), 'r': C('hair', 2), 'w': C(P, 4)})
    cobble_foot(c, x + 1, g)
    ink(c)
    return done(c, x + 1)


# ------------------------------------------------------------------ water

def well():
    """Its roof was mended with what the neighbours had left. The frog was here first."""
    w, h = 48, 58
    c, yy, xx = canvas(w, h)
    cx, top, g = 23, 36, 52
    curve = np.sqrt(np.clip(1 - ((xx - cx) / 17) ** 2, 0, 1)) * 4.4
    body = (np.abs(xx - cx) <= 16) & (yy >= top) & (yy <= g - 4.6 + curve)
    c.fill(body, S, 0)
    for y, row in ((41, ((-16, 6, 4), (-10, 9, 4), (-1, 9, 3), (8, 6, 2), (14, 4, 2))), (46, ((-17, 5, 3), (-13, 8, 4), (-5, 10, 3), (5, 7, 3), (12, 6, 1))), (51, ((-14, 8, 3), (-6, 8, 4), (2, 9, 3), (11, 6, 2)))):
        for dx, n, t in row:
            mid = dx + n / 2
            sag = 4.4 * np.sqrt(max(0, 1 - (mid / 17) ** 2)) - 4.4
            u, v = np.abs(xx - cx - mid + .5), np.abs(yy - y - sag)
            solid(c, body & (u < n / 2) & (v < 2.4) & ~((u > n / 2 - 1) & (v > 1.4)), S, t, 1)
    rim, mouth = ellipse(h, w, cx, top, 16.7, 6.4), ellipse(h, w, cx, top + .4, 12, 3.8)
    c.shade(body & move(rim, 0, 2) & ~rim, -1)
    c.fill(rim, S, 4)
    c.fill(rim & (xx + yy * 2 < cx + top * 2 - 8), S, 5)
    c.fill(rim & ((xx - cx) * .7 + (yy - top) * 1.6 > 8), S, 3)
    for px, py in ((9, 39), (15, 41), (24, 42), (33, 40), (38, 37)):
        c.dot(px, py, C(S, 2)); c.dot(px + (px > cx) * 2 - 1, py - 1, C(S, 2))
    c.fill(mouth, 'ink', 0)
    c.fill(mouth & (yy > top + .5), 'water', 1); c.rect(cx - 6, top + 3, cx - 2, top + 3, C('water', 4))
    post(c, 7, 14, top + 2, (5, 4, 3, 1)); post(c, 36, 14, top + 2, (4, 3, 2, 1))
    plank(c, 11, 20, 35, 22, 3)
    for x in range(18, 28):
        c.rect(x, 19, x, 23, C('thatch', (4, 2, 3)[x % 3]))
    c.rect(23, 24, 23, 26, C('thatch', 4))
    drum(c, 23, 29, 37, 4.6, .6, (31, 35), T, 0, (-.4, .15, .6))
    c.fill(ellipse(h, w, 23, 29, 4.8, 1.5), 'water', 4); c.rect(20, 28, 23, 28, C('water', 5))
    c.line(18, 28, 22, 25, C(S, 3)); c.line(28, 28, 24, 25, C(S, 2))
    m = poly(h, w, [(13, 4), (33, 4), (43, 18), (3, 18)])
    odd = {(0, 3): ('tile', 3), (1, 4): ('tile', 4), (1, 3): ('thatch', 4), (0, 1): ('water', 2)}
    tiles(c, m | ((yy > 16) & (yy < 20) & (xx > 2) & (xx < 44)), 2, 19, 7, 'water', 5, odd, lambda x, y: 4 if x < 16 else 3 if x < 32 else 2)
    solid(c, (yy > 1) & (yy < 6) & (xx > 11) & (xx < 35) & ~((yy == 2) & ((xx == 12) | (xx == 34))), 'water', 3, 1)
    c.map(8, 35, ['.gg..gg.', 'gkgggkgG', 'gggggggG', 'gGGGGGGd', '.dGGGGd.'], {'g': C('leaf', 5), 'G': C('leaf', 4), 'd': C('leaf', 2), 'k': INK})
    ink(c)
    return done(c, cx)


# ------------------------------------------------------------------ the market

RIM = '''
...5555554...
.55iiiiiii44.
55ijjjjjjji44
444kkkkkkk443
1114444443111
...1111111...'''.split()


def barrel(top='lid'):
    """Shut; or full of rain, and of who swims in it; or of apples."""
    w, h = 26, 34
    c, yy, xx = canvas(w, h)
    cx, y0, g = 12, 14, 29
    drum(c, cx, y0, g, 5.8, 1.6, (18, 25), seams=(-.62, -.12, .4, .8))
    inside = {'i': C('water', 1), 'j': C('water', 2), 'k': C('water', 3)} if top == 'open' else {'i': C(T, 3), 'j': C(T, 2), 'k': C(T, 3)}
    c.map(cx - 6, y0 - 2, RIM, {**WOOD, **inside})
    if top == 'open':
        c.rect(cx - 3, y0 + 1, cx, y0 + 1, C('water', 4))
        c.map(cx - 2, y0 - 6, ['.yyy.', 'yyykyo', 'yyyyoo', '.yyy..', 'yyyyyd', 'dyyyd.'], {'y': C('flame', 3), 'k': INK, 'o': C('flame', 1), 'd': C('flame', 2)})
    if top == 'apples':
        apples(c)
        lay(c, lambda n: (n.rect(6, 15, 18, 16, C(T, 4)), n.rect(16, 15, 18, 16, C(T, 2)), n.rect(6, 15, 8, 15, C(T, 5))), line=(T, 0))
    ink(c)
    return done(c, cx)


def crate_front(c, x, y, w=14, h=14, t=3):
    """One wooden box, its top seen from a little above. Its left upper corner at x, y."""
    c.rect(x, y, x + w - 1, y + 3, C(T, t + 1)); c.rect(x, y, x + w - 1, y, C(T, min(5, t + 2)))
    c.rect(x + 1, y + 2, x + w - 2, y + 2, C(T, t))
    y += 4
    c.rect(x, y, x + w - 1, y + h - 5, C(T, t - 1))
    for i in range(4, w - 3, 3):
        c.rect(x + i, y + 2, x + i, y + h - 7, C(T, t - 2))
    for i, tt in enumerate((t + 1, t, t - 2)):                # the brace
        c.line(x + 2, y + h - 8 + i, x + w - 3, y + 1 + i, C(T, tt))
    c.rect(x, y + h - 6, x + w - 1, y + h - 5, C(T, t)); c.rect(x, y + h - 5, x + w - 1, y + h - 5, C(T, t - 2))
    c.rect(x, y, x + w - 1, y + 1, C(T, t)); c.rect(x, y, x + w - 1, y, C(T, t - 2)); c.rect(x, y + 1, x + w - 1, y + 1, C(T, t))
    for px, a, b in ((x, t + 1, t), (x + w - 2, t, t - 2)):
        c.rect(px, y + 1, px, y + h - 5, C(T, a)); c.rect(px + 1, y + 1, px + 1, y + h - 5, C(T, b))
    for px in (x, x + w - 2):
        c.dot(px, y + 2, C(S, 4)); c.dot(px, y + h - 7, C(S, 4))


def crate():
    c, yy, xx = canvas(24, 24)
    crate_front(c, 4, 4)
    ink(c)
    return done(c, 11)


STRIPE = 6


def awning(c, x0, x1, y0, y1, a, b):
    """Cloth in two colours, its foot in round scallops. a, b: (ramp, tone) of a lit stripe."""
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    for k, x in enumerate(range(x0, x1, STRIPE)):
        ramp, t = (a, b)[k % 2]
        hem = y1 + np.select([(xx == x) | (xx == x + STRIPE - 1), (xx == x + 1) | (xx == x + STRIPE - 2)], [1, 3], 3)
        slant = (yy - y0 < 2) & ((xx < x0 + 2 - (yy - y0)) | (xx > x1 - 3 + (yy - y0)))
        m = (xx >= x) & (xx < min(x + STRIPE, x1)) & (yy >= y0) & (yy <= hem) & ~slant
        tone = np.where(yy < y0 + 2, t + 1, np.where(yy >= y1 - 1, t - 1, t)) - (xx > x1 - 9)
        c.fill(m, ramp, tone)
        c.fill(m & (xx == x + STRIPE - 1), ramp, np.maximum(tone - 1, 0))
        c.fill(m & (yy == hem), ramp, np.maximum(tone - 1, 0))


def stall(a, b, goods, front=None):
    """Two cells wide: two posts, a counter one looks over, an awning. Between them the air is free: the keeper stands behind it."""
    w, h = 46, 52
    c, yy, xx = canvas(w, h)
    x0, x1, g = 6, 40, 45
    post(c, x0 + 1, 16, 34); post(c, x1 - 5, 16, 34, (4, 2, 1))
    c.rect(x0 + 1, 35, x1 - 2, g, C(T, 2))
    for x in range(x0 + 1, x1 - 1, 5):
        c.rect(x, 36, x, g, C(T, 3)); c.rect(min(x + 4, x1 - 2), 36, min(x + 4, x1 - 2), g, C(T, 1))
    c.rect(x0 + 1, 35, x1 - 2, 36, C(T, 1))
    plank(c, x0 + 1, 40, x1 - 2, 42, 3)
    plank(c, x0, 32, x1 - 1, 34, 4)                           # the counter
    if front:
        front(c)
    goods(c)
    awning(c, x0 - 1, x1 + 1, 6, 17, a, b)
    ink(c)
    return done(c, 23)


VEG = {'a': C('leaf', 6), 'b': C('leaf', 5), 'c': C('leaf', 4), 'd': C('leaf', 3), 'g': C('leaf', 5), 'G': C('leaf', 3), 'o': C('hair', 2), 'O': C('hair', 3), 'q': C('hair', 1), 'w': C(P, 5), 'W': C(P, 3), 'k': INK, 'p': C('petal', 2)}
RABBIT = '''
.ww...ww.
.wpw.wpw.
.wpw.wpw.
..wpwpw..
.wwwwwwW.
wwkwwwkwW
wwwwpwwwW
.wwwwwwW.
.wwwwwWW.'''.split()


def stall_greens():
    """A rabbit has understood before anyone else that this is a shop."""
    def goods(c):
        lay(c, cabbage, 11, 28, 3.8)
        lay(c, lambda n: n.map(17, 23, RABBIT, VEG))
        lay(c, lambda n: n.map(20, 30, ['OOOo.g', 'oOOoGg', '.....G'], VEG))
        for x, y in ((33.5, 26), (30.4, 29.6), (36, 29.8)):
            lay(c, ball, x, y, 2.6, 2.4, 'red', (4, 3, 2, 1)); c.dot(int(x), int(y) - 2, C('leaf', 4)); c.dot(int(x) + 1, int(y) - 2, C('leaf', 3))
    return stall(('leaf', 4), (P, 4), goods)


def stall_fish():
    """The day's catch, and the one who comes every day."""
    def front(c):
        c.rect(23, 36, 36, 45, C('ink', 0))
        c.map(24, 38, PEEK, FUR)
    def goods(c):
        for x in range(8, 38):                                # a bed of ice
            c.rect(x, 28 - (x * 5 % 7 < 3), x, 31, C('blue', 4)); c.dot(x, 28 - (x * 5 % 7 < 3), C(P, 5)); c.dot(x, 31, C('blue', 3))
        lay(c, lambda n: n.map(11, 21, FISH, SALMON, flip=True))
        lay(c, lambda n: n.map(10, 27, FISH, SCALES))
        lay(c, lambda n: n.map(25, 24, CRAB, key(red='.xrR')))
    return stall(('blue', 2), (P, 4), goods, front)


def stall_bread():
    """Loaves still warm. A crumb is a feast if one is a sparrow."""
    def goods(c):
        lay(c, baguettes, 9, 29)
        c.rect(8, 27, 17, 31, C('thatch', 3)); c.rect(8, 27, 17, 27, C('thatch', 5)); c.rect(16, 28, 17, 31, C('thatch', 1)); c.rect(18, 26, 18, 31, INK)
        for x in range(9, 17, 2):
            c.dot(x, 29, C('thatch', 2)); c.dot(x + 1, 30, C('thatch', 2)); c.dot(x, 31, C('thatch', 2))
        lay(c, loaf, 25, 25, 4.4, 3)
        lay(c, loaf, 22, 29, 3.4, 2.6)
        lay(c, loaf, 29, 29, 3.6, 2.8)
    s, about = stall(('tile', 3), (P, 4), goods)
    c = Cel(s.w, s.h + 6)
    lay(c, lambda n: n.map(24, 2, SPARROW, BIRD))
    c.put(s, 0, 6)
    return c, dict(foot=[about['foot'][0], about['foot'][1] + 6])


def stall_cloth():
    """One length hangs down to be admired; a moth admires it too."""
    def front(c):
        c.rect(11, 32, 20, 43, C('water', 3)); c.rect(11, 32, 12, 43, C('water', 4)); c.rect(19, 33, 20, 43, C('water', 2))
        for y in (36, 41):
            c.rect(11, y, 20, y, C('thatch', 5)); c.rect(17, y, 20, y, C('thatch', 4))
        for x in range(11, 21, 2):
            c.dot(x, 44, C('thatch', 4))
        c.map(14, 38, ['k.k', 'kkk', '.k.'], {'k': C(T, 1)})
        c.map(24, 37, ['w...w', 'wwkww', '.vkv.'], {'w': C(P, 5), 'v': C(P, 3), 'k': C(T, 1)})
    def goods(c):
        for x, y, ramp, t in ((23, 29, 'red', 3), (24, 25, 'flame', 3), (23, 21, 'blue', 3)):
            lay(c, folded, x, y, ramp, t)
        c.rect(11, 27, 20, 31, C('water', 4)); c.rect(11, 27, 20, 28, C('water', 5)); c.rect(19, 29, 20, 31, C('water', 2))
        lay(c, lambda n: folded(n, 10, 23, 'petal', 3))
    return stall(('lilac', 2), (P, 4), goods, front)


def stall_empty():
    """Shut for so long that a snail has nearly crossed the counter."""
    def goods(c):
        c.map(21, 24, SNAIL, {'h': C('hair', 3), 'H': C('hair', 2), 'o': C('hair', 1), 'E': C(P, 4), 'e': C(P, 5), 'k': INK})
        for x in range(9, 21, 3):
            c.rect(x, 32, x + 1, 32, C(P, 4))
    s, about = stall((T, 4), (P, 3), goods)
    s.map(8, 6, ['wwwww', 'wrrrw', 'wrrrw', 'wwwww'], {'w': C(P, 2), 'r': C('red', 2)})
    return s, about


# ------------------------------------------------------------------ the quest's own

def chest(opened=False):
    """Round-lidded, brass-bound, a heart for a keyhole: one wants to open it."""
    w, h = 32, 40
    c, yy, xx = canvas(w, h)
    x0, x1, y, y1 = 6, 25, 23, 32
    brass = 'thatch'
    c.rect(x0, y, x1, y1, C('tile', 2)); c.rect(x0, y, x0 + 8, y1 - 1, C('tile', 3))
    for yb in (26, 29):
        c.rect(x0, yb, x1, yb, C('tile', 1))
    c.rect(x0, y1, x1, y1, C('tile', 1))
    dome = (yy >= 13) & (yy <= 22) & (np.abs(xx - 15.5) <= 9.5 - np.array([3, 1.5, .6])[np.clip(yy - 13, 0, 2)] * (yy < 16))
    straps = (x0 + 1, x1 - 3)
    if opened:
        back = (yy >= 7) & (yy <= 20) & (np.abs(xx - 15.5) <= 9.5 - np.array([3, 1.5, .6])[np.clip(yy - 7, 0, 2)] * (yy < 10))
        c.fill(back, 'tile', 1); c.fill(back & ~move(back, 0, 1), brass, 4); c.fill(back & move(back, 0, 1) & ~move(back, 0, 2), brass, 2)
        c.shade(back & (yy > 14), -1)
        for x in straps:
            c.fill(back & (xx >= x) & (xx <= x + 2) & (yy > 8), brass, 2)
        gold = ellipse(h, w, 15.5, 22, 8.6, 6) & (yy < 23)
        q = (xx - 15.5) / 8 + (yy - 20) / 5
        c.fill(gold, 'flame', np.where(q < -.5, 3, np.where(q < .6, 2, 1)))
        for gx, gy in ((9, 20), (13, 18), (18, 17), (21, 20), (16, 20), (12, 21), (19, 21)):
            c.map(gx - 1, gy - 1, ['.YY', 'Yy.', '.oo'], {'Y': C('flame', 4), 'y': C('flame', 3), 'o': C('flame', 1)})
        c.map(14, 14, ['.r.', 'rRr', '.x.'], {'r': C('red', 3), 'R': C('red', 4), 'x': C('red', 1)})
        c.glow = np.where(gold, np.where(c.c % 8 == 4, C('flame', 3), np.where(c.c % 8 == 3, C('flame', 2), C('flame', 1))), c.glow)
    else:
        c.fill(dome, 'tile', np.where(yy < 15, 5, np.where(yy < 18, 4, np.where(yy < 21, 3, 2))) - (xx > 21))
        c.shade(dome & ((yy == 17) | (yy == 20)), -1)
        for x in straps:
            c.fill(dome & (xx >= x) & (xx <= x + 2), brass, np.where(yy < 16, 5, np.where(yy < 20, 4, 3)) - (xx == x + 2))
        c.rect(x0, 21, x1, 22, C(brass, 4)); c.rect(x0, 22, x1, 22, C(brass, 2))
    for x in straps:
        post(c, x, y, y1, (4, 3, 2), brass)
    c.rect(x0, y, x1, y, C(brass, 5)); c.rect(16, y, x1, y, C(brass, 3))
    c.map(13, 20 if not opened else 23, ['.yYYo.', 'yYYYYo', 'YkYkYo', 'YkkkoO', 'YYkooO', '.oOOO.'], {'y': C(brass, 5), 'Y': C(brass, 4), 'o': C(brass, 3), 'O': C(brass, 2), 'k': INK})
    ink(c)
    return done(c, 15)


FISH = '''
....bbbb...bb
.bBBBBBBbbbb.
BkBnBBBBBBb..
wwwnwwwwwbbb.
..wwwwww...bb'''.split()


SCALES = {'b': C('blue', 1), 'B': C('blue', 2), 'w': C(P, 5), 'n': C('blue', 0), 'k': INK}


PEEK = '''
o.....o....
oo...oo..oo
ooOoOoo..OO
oyOoOyO..oo
oykoykO..OO
owwpwwO..oo
.owwwoooooO
.oooooooOO.'''.split()


FUR = {'o': C(S, 3), 'O': C(S, 1), 'w': C(P, 5), 'y': C('flame', 3), 'k': INK, 'p': C('petal', 2)}


SPARROW = '''
.bb...
cbkb..
.wbbB.
.wwbBB
..wbb.
..k.k.'''.split()


BIRD = {'b': C(T, 3), 'B': C(T, 1), 'w': C(P, 4), 'k': INK, 'c': C('thatch', 3)}


def cabbage(c, x, y, r=3.6):
    ball(c, x, y, r + .4, r, 'leaf', (6, 5, 4, 3))
    c.line(x, y - r + 1, x - 1, y + r - 1, C('leaf', 3)); c.line(x - 1, y, x - r + .6, y - 1, C('leaf', 4)); c.line(x, y + 1, x + r - 1, y, C('leaf', 3))


def loaf(c, x, y, rx=4.6, ry=3.2):
    ball(c, x, y, rx, ry, 'hair', (4, 3, 2, 1))
    for i in (-2, 0, 2):
        c.line(x + i, y - 2, x + i + 1, y, C('hair', 1))


def crate_open(goods='eggs'):
    """Eggs in straw: one of them is early. Or oranges: one of them is somebody's ball."""
    c, yy, xx = canvas(28, 28)
    crate_front(c, 6, 11)
    egg = {'w': C(P, 5), 'v': C(P, 4), 'V': C(P, 2)}
    if goods == 'eggs':
        for x in (5, 15):
            lay(c, lambda n: n.map(x, 6, ['.ww..', 'wwww.', 'wwwwv', 'wwwvv', 'wwvvV', '.vVV.'], egg))
        lay(c, lambda n: n.map(9, 3, ['..yyy..', '.yyyyy.', '.ykykk.', '.yyoo..', '.yyyyy.', 'w.ww.ww', 'wwwwwwv', '.wwwwv.'], {'y': C('flame', 3), 'o': C('flame', 1), 'k': INK, **egg}))
    else:
        lay(c, ball, 10, 6, 2.6, 2.6, 'hair', (4, 3, 2, 1)); c.map(9, 3, ['ab.', '.c.'], {'a': C('leaf', 5), 'b': C('leaf', 4), 'c': C('leaf', 3)})
        lay(c, lambda n: n.map(13, 2, TOY_BALL, {'w': C(P, 5), 'v': C(P, 3), 'r': C('red', 2), 'R': C('red', 1)}))
        for x in (7.6, 13, 18.2):
            lay(c, ball, x, 10, 2.6, 2.6, 'hair', (4, 3, 2, 1))
    c.rect(6, 12, 19, 13, C('thatch', 4)); c.rect(6, 14, 19, 14, C('thatch', 2))
    for x, y, t in ((5, 13, 4), (7, 11, 5), (9, 12, 5), (10, 13, 3), (12, 12, 5), (14, 13, 3), (15, 11, 5), (17, 12, 5), (18, 13, 3), (20, 12, 4), (8, 15, 4), (13, 15, 4), (17, 15, 3)):
        c.dot(x, y, C('thatch', t))
    ink(c)
    return done(c, 13)


def crates_stack():
    """Stacked by somebody in a hurry: "this way up" stands on its head."""
    c, yy, xx = canvas(30, 44)
    low, high, box = Cel(30, 44), Cel(30, 44), Cel(30, 44)
    crate_front(low, 5, 24, 16, 15); ink(low)
    crate_front(high, 8, 12, 13, 13, 4)
    high.rect(10, 18, 18, 22, C(T, 4)); high.map(10, 18, ['bbbbbbbbb', '.b.....b.', '.b.....b.', 'bbb...bbb', '.b.....b.'], {'b': C(T, 0)}); ink(high)
    box.rect(10, 6, 17, 12, C('thatch', 4)); box.rect(10, 6, 17, 7, C('thatch', 5)); box.rect(16, 8, 17, 12, C('thatch', 3)); box.rect(13, 6, 14, 12, C('red', 2)); box.rect(13, 6, 13, 12, C('red', 3))
    box.map(11, 3, ['rr.rr', 'rRrRr', '.rRr.'], {'r': C('red', 2), 'R': C('red', 3)}); ink(box)
    for q in (low, high, box):
        c.put(q, 0, 0)
    return done(c, 13)


def bag(c, x, foot, rx, ry, tie, patch=False):
    """A tied sack, its belly on the ground. `x`: its middle."""
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    y = foot - ry + 1
    m = (ellipse(c.h, c.w, x, y, rx, ry) | ((np.abs(xx - x) <= rx - 1) & (yy >= y) & (yy <= foot))) & (yy <= foot)
    q = np.hypot((xx - x) / rx + .4, (yy - y) / ry + .5)
    c.fill(m, P, np.select([q < .6, q < 1.1, q < 1.45], [5, 4, 3], 2))
    top = int(y - ry)
    c.map(x - 2, top - 3, ['4.4.3', '44443', '.ttt.'], {'4': C(P, 4), '3': C(P, 2), 't': C(tie, 2)})
    c.line(x - 1, top + 1, x - 2, top + 4, C(P, 2)); c.line(x + 1, top + 1, x + 2, top + 3, C(P, 2))
    if patch:
        c.map(x - 1, y, ['BBBBb', 'Bbbbb', 'Bbbbb', 'bbbbn'], {'b': C('blue', 2), 'B': C('blue', 3), 'n': C('blue', 1)})
        for px, py in ((x - 2, y - 1), (x + 4, y - 1), (x - 2, y + 4), (x + 4, y + 4)):
            c.dot(px, py, C(P, 1))


def sack():
    c, yy, xx = canvas(24, 26)
    bag(c, 11, 21, 6, 6.5, 'red', True)
    ink(c)
    return done(c, 11)


def sacks():
    """Flour for the winter, and the mouse who keeps the count."""
    c, yy, xx = canvas(40, 36)
    for x, foot, rx, ry, tie in ((19, 20, 6, 6.5, 'blue'), (12, 30, 6.4, 7, 'red'), (26, 30, 6.4, 6.6, 'leaf')):
        b = Cel(40, 36); bag(b, x, foot, rx, ry, tie, x == 26); ink(b); c.put(b, 0, 0)
    m = Cel(40, 36); m.map(27, 13, ['.gg..gg', '.gpgggp', '..gkgkg', '.gggggo', 'gggggg.'], {'g': C(S, 3), 'p': C('petal', 2), 'k': INK, 'o': C('petal', 1)}); ink(m); c.put(m, 0, 0)
    return done(c, 19)


def basket():
    """For a visit: a cloth, and more than one can eat."""
    c, yy, xx = canvas(24, 26)
    rod(c, arc(11, 13, 6, 180, 0), .8, 'thatch', 3)
    loaf(c, 9, 13, 3.6, 2.8); ball(c, 14, 13, 2.4, 2.4, 'red', (4, 3, 2, 1)); c.dot(14, 11, C('leaf', 5))
    m = (yy >= 14) & (yy <= 20) & (np.abs(xx - 11) <= 6.6 - (yy - 14) * .28)
    c.fill(m, 'thatch', np.where((xx // 2 + yy) % 2 == 0, 4, 3) - (xx > 14) - (yy > 18))
    c.fill(m & (yy == 14), 'thatch', 5); c.fill(m & (xx <= 5), 'thatch', 4)
    c.map(12, 14, ['wrwrw', 'rwrwr', '.rwr.', '..r..'], {'w': C(P, 5), 'r': C('red', 2)})
    ink(c)
    return done(c, 11)


def wheel(c, x, y, r):
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    d, a = np.hypot(xx - x, yy - y), np.arctan2(yy - y, xx - x)
    c.fill(d < r + 1, 'ink', 0)
    side, spokes = (xx - x) + (yy - y), 6 if r > 7 else 4
    c.fill((d < r) & (d > r - 2.3), T, np.where(side < -r * .5, 5, np.where(side > r * .5, 2, 3)))
    spoke = np.abs((a / (2 * np.pi / spokes) + spokes + (.75 if spokes == 6 else .5)) % 1 - .5) * d * 6 / spokes < .62
    c.fill((d <= r - 2.3) & spoke, T, 4)
    c.fill(d < 1.7, 'thatch', 4); c.dot(x, y, C('thatch', 2))


def parcel(c, x0, y0, x1, y1, ramp, t, tie):
    c.rect(x0 - 1, y0 - 1, x1 + 1, y1 + 1, INK)
    c.rect(x0, y0, x1, y1, C(ramp, t)); c.rect(x0, y0, x1, y0 + 1, C(ramp, t + 1)); c.rect(x1 - 1, y0 + 2, x1, y1, C(ramp, t - 1))
    mid = (x0 + x1) // 2
    c.rect(mid, y0, mid + 1, y1, C(tie, 2)); c.rect(mid, y0, mid, y1, C(tie, 3)); c.rect(x0, y0 + 4, x1, y0 + 4, C(tie, 2))
    c.map(mid - 2, y0 - 2, ['oo..oo', 'oOooOo', '..OO..'], {'o': C(tie, 3), 'O': C(tie, 2)})


def cart():
    """The post's own: parcels, a hat box, and a sack that has lost a letter."""
    c, yy, xx = canvas(66, 50)
    g = 42
    lay(c, parcel, 14, 14, 25, 25, 'thatch', 4, 'red')
    def hatbox(n):
        n.rect(28, 14, 38, 25, C('lilac', 2)); n.rect(28, 14, 30, 25, C('lilac', 3)); n.rect(36, 14, 38, 25, C('lilac', 1)); n.rect(27, 14, 39, 14, INK)
        n.rect(27, 11, 39, 13, C('lilac', 3)); n.rect(28, 10, 38, 10, C('lilac', 4)); n.rect(27, 13, 39, 13, C('lilac', 1))
        n.map(31, 7, ['yy.yy', 'yYyYy', '.yYy.'], {'y': C('flame', 3), 'Y': C('flame', 1)})
    lay(c, hatbox)
    mailbag(c)
    rod(c, [(50, g - 14), (63, g - 1)], 1.2)                 # the shaft, resting on the grass
    plank(c, 11, 25, 52, 31, 4); c.rect(11, 28, 52, 28, C(T, 2)); c.rect(11, 29, 52, 29, C(T, 4))
    for x in (11, 24, 38, 50):
        post(c, x, 23, 32, (5, 3, 1))
    c.rect(14, 33, 16, g, C(T, 2)); c.rect(14, 33, 14, g, C(T, 4))
    wheel(c, 32, 34, 8.4)
    lay(c, lambda n: n.map(49, g - 3, ['.wwwwww', 'wvwwvww', 'wwvvwwW', 'wwrwwW.'], {'w': C(P, 5), 'v': C(P, 2), 'r': C('red', 2), 'W': C(P, 3)}))
    ink(c)
    return done(c, 33)


def pumpkin(c, x, y, rx, ry):
    m = ball(c, x, y, rx, ry, 'hair', (4, 3, 2, 1))
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    for f in (-.45, .1, .6):
        c.shade(m & (np.abs(xx - x - f * rx * np.sqrt(np.clip(1 - ((yy - y) / ry) ** 2, 0, 1))) < .5), -1)
    c.rect(x, int(y - ry) - 1, x + 1, int(y - ry), C('leaf', 3)); c.dot(x + 1, int(y - ry) - 2, C('leaf', 5))


def handcart():
    """Pumpkins, the biggest one on top because nobody dared say anything."""
    c, yy, xx = canvas(48, 40)
    g = 34
    for q in ((14, 19, 5, 4), (27, 19, 5, 4), (20, 13, 7, 6)):
        n = Cel(48, 40); pumpkin(n, *q); ink(n); c.put(n, 0, 0)
    plank(c, 7, 22, 33, 26, 4); c.rect(7, 24, 33, 24, C(T, 2))
    post(c, 7, 19, 27); post(c, 31, 19, 27)
    for i, t in enumerate((4, 2)):
        c.line(33, 24 + i, 42, 21 + i, C(T, t))
    c.rect(41, 20, 43, 20, C(T, 5)); c.rect(35, 26, 36, g, C(T, 2)); c.rect(35, 26, 35, g, C(T, 4))
    wheel(c, 18, 28, 6.2)
    ink(c)
    return done(c, 21)


def wheelbarrow():
    """Autumn's leaves, and a hedgehog who was not asked."""
    c, yy, xx = canvas(40, 32)
    g = 26
    for i, t in enumerate((4, 2)):
        c.line(10, 20 + i, 33, 15 + i, C(T, t))
    c.rect(24, 19, 25, g, C(T, 2)); c.rect(24, 19, 24, g, C(T, 4))
    ball(c, 18, 12, 8, 4, 'hair', (3, 2, 2, 1))
    for x, y, r, t in ((11, 11, 'tile', 4), (14, 9, 'hair', 3), (23, 11, 'tile', 3), (25, 12, 'thatch', 4), (12, 13, 'red', 2)):
        c.map(x, y, ['.o', 'oo'], {'o': C(r, t)})
    lay(c, lambda n: n.map(14, 5, ['...1.1.1...', '..1111111..', '.13113111..', '11311311444', '113113114k4.', '.1111114444k', '..44..444..'], {'1': C(T, 1), '3': C(T, 3), '4': C('skin', 3), 'k': INK}))
    m = poly(32, 40, [(8, 14), (28, 12), (25, 20), (12, 20)])
    solid(c, m, T, 4, 2); c.shade(m & (yy == 16), -1)
    wheel(c, 9, 22, 3.6)
    ink(c)
    return done(c, 18)


def baguettes(c, x, y):
    for i, up in enumerate((1, 3, 0)):
        q = x + i * 3
        c.rect(q, y - 6 - up, q + 1, y, C('hair', 3)); c.rect(q + 1, y - 5 - up, q + 1, y, C('hair', 2)); c.dot(q, y - 6 - up, C('hair', 4))
        for k in (1, 4):
            c.dot(q + k % 2, y - 5 - up + k, C('hair', 1))


def log_end(c, x, y, r=3.2):
    ball(c, x, y, r, r, T, (2, 1, 1, 0))
    m = ellipse(c.h, c.w, x, y, r - .9, r - .9)
    c.fill(m, T, 4); c.fill(m & ~move(m, 1, 1), T, 5); c.dot(x, y, C(T, 2)); c.dot(x + 1, y, C(T, 3))


def woodpile(snowed=False):
    """Stacked for the winter. Somebody has already moved in."""
    c, yy, xx = canvas(42, 30)
    g = 24
    for row, n in enumerate((5, 4, 3)):
        for i in range(n):
            if (row, i) != (1, 2):
                log_end(c, 8 + row * 3 + i * 6, g - 2.6 - row * 5.2)
    hole = ellipse(30, 42, 23, g - 7.8, 2.6, 2.6)
    c.fill(hole, 'ink', 0); c.dot(22, g - 8, C('flame', 4)); c.dot(24, g - 8, C('flame', 4))
    if snowed:
        snow(c)
    ink(c)
    return done(c, 20)


def chopping_block():
    c, yy, xx = canvas(26, 30)
    g = 25
    drum(c, 11, 18, g, 6.4, -.6, (), T, -1, (-.7, -.2, .3, .7))
    top = ellipse(30, 26, 11, 17.4, 6.8, 2.8)
    solid(c, top, T, 4, 1); c.fill(ellipse(30, 26, 11, 17.4, 4, 1.4) & ~ellipse(30, 26, 11, 17.4, 2.6, .8), T, 3)
    rod(c, [(11, 11), (20, 5)], .9, T, 4)
    lay(c, lambda n: n.map(6, 9, ['.5443..', '.5433..', '.54433.', '.54433.', '5544332', '5544332', '5443322', '4433322'], {str(i): C(S, i) for i in range(6)}))
    c.map(18, 23, ['45..', '.454', '44..'], WOOD); c.map(1, 24, ['.5.', '454'], WOOD)
    ink(c)
    return done(c, 11)


def ladder():
    """One rung is new; one is broken, and somebody kind has tied it up."""
    c, yy, xx = canvas(22, 44)
    g = 38
    for i, y in enumerate(range(9, g - 1, 5)):
        for x in range(6, 14):
            sag = int(i == 4 and 7 < x < 12)
            c.dot(x, y + sag, C(T, 5 if i == 2 else 4)); c.dot(x, y + 1 + sag, C(T, 3 if i == 2 else 2))
        if i == 4:
            c.map(8, y, ['R.r', 'rRr', 'r.r'], {'r': C('red', 2), 'R': C('red', 3)})
    for y in range(5, g + 1):
        for x, t in ((4, (5, 3)), (13, (4, 1))):
            c.dot(x, y, C(T, t[0])); c.dot(x + 1, y, C(T, t[1]))
    ink(c)
    return done(c, 9)


def bench(wide=False):
    """Room for one, or for two who get on. The wide one keeps a book somebody means to come back for."""
    c, yy, xx = canvas(44, 26)
    x1, g = (33 if wide else 18), 20
    for x in (6, x1 - 3):
        post(c, x, 8, g - 6, (4, 2, 1)); post(c, x, g - 4, g, (4, 2, 1))
    plank(c, 4, 6, x1, 11, 3)
    plank(c, 4, 14, x1, 17, 4)
    c.rect(4, 15, x1, 15, C(T, 4))
    mid = (4 + x1) // 2
    c.map(mid - 2, 7, ['.x.x.', 'xxxxx', '.xxx.', '..x..'], {'x': C(T, 0)})
    if wide:
        lay(c, lambda n: n.map(24, 11, ['.bbbbb', 'bBBBbn', 'wwwwwn', 'nnnnnn'], {'b': C('blue', 2), 'B': C('blue', 3), 'n': C('blue', 1), 'w': C(P, 5)}))
    ink(c)
    return done(c, mid + .5)


def table():
    """Soup, bread, cheese. The bite in the cheese is nobody's; the tail under the cloth is somebody's."""
    c, yy, xx = canvas(44, 36)
    g = 30
    post(c, 7, 22, g, (4, 2, 1)); post(c, 32, 22, g, (3, 2, 1))
    top = poly(36, 44, [(7, 14), (34, 14), (37, 20), (4, 20)])
    c.fill(top, P, 5); c.fill(top & (xx > 28), P, 4)
    c.rect(4, 21, 37, 24, C(P, 4)); c.rect(29, 21, 37, 24, C(P, 3))
    for x in range(4, 38, 4):
        c.rect(x, 21, x + 1, 24, C('red', 2 if x < 28 else 1)); c.rect(x + 1, 25, min(x + 2, 36), 25, C(P, 3))
    c.rect(4, 22, 37, 22, C('red', 3)); c.rect(28, 22, 37, 22, C('red', 2))
    lay(c, lambda n: n.map(7, 12, ['.oOOoo.', 'boooooB', 'bbbbbBB', '.bbbBB.', '..BBB..'], {'o': C('hair', 2), 'O': C('hair', 4), 'b': C('blue', 3), 'B': C('blue', 1)}))
    lay(c, loaf, 20, 15, 4.4, 3.2)
    lay(c, lambda n: n.map(26, 12, ['...yy.', '.yyyo.', 'yyyyy.', 'YoYYYY', 'YYYoYY'], {'y': C('flame', 4), 'Y': C('flame', 3), 'o': C('flame', 1)}))
    lay(c, lambda n: n.map(32, 8, ['.ss.', 'sSSt', 'sSSt', 'sSSt', 'sSSt', 'sSSt', '.tt.'], {'s': C(S, 5), 'S': C(S, 3), 't': C(S, 1)}))
    c.map(15, 26, ['p...', '.p..', '.pp.', '...p'], {'p': C('petal', 2)})
    ink(c)
    return done(c, 20.5)


PAPER = {'w': C(P, 5), 'v': C(P, 3), 'l': C(P, 1), 'r': C('red', 2), 'g': C('water', 3), 'G': C('water', 4), 'k': INK, 'y': C('thatch', 5), 'o': C('hair', 2), 'O': C('hair', 1), 'b': C('blue', 3), 'B': C('blue', 1),
         'n': C('blue', 2), 'd': C('lilac', 0), 'D': C('lilac', 1), 'Y': C('flame', 2), 'F': C('flame', 3), 'e': C('leaf', 4), 't': C('thatch', 4)}
BLUEPRINT = '''
rnnnnnnnnnnnnr
nnnnnnwnnnnnnn
nnnnnwnwnnwnnn
nnnnwnnnwnwnnn
nnnwnnnnnwwnnn
nnwwwwwwwwwwnn
nnnwnnnnnnwnnn
nnnwnwwnwnwnnn
nnnwnwwnnnwnnn
nnnwwwwwwwwnnn
nnnnnnnnnnnnnn
nwwwwwwwwwwwBB
nnnnnnnnnnnBb.'''.split()
WANTED = '''
yyyyyyryyyyyy
yrryrryrryrry
yyyyyyyyyyyyy
yydyyyyyyydyy
yyddyyyyyddyy
yyddddddddDyy
yydFFdddFFDyy
yydFkdddkFDyy
yyddddddddDyy
yydwdwwwdwDyy
yyyddddddDyyt
yyyyyyyyyyy..
yyllyYFylyy..
yyyyyYYyyt...'''.split()


def board(sheets, ramp, odd):
    """Two posts, some planks and a small roof with one tile of another colour. `sheets`: (x, y, rows), pinned in this order."""
    c, yy, xx = canvas(44, 44)
    g = 38
    post(c, 6, 12, g, (5, 3, 1)); post(c, 33, 12, g, (4, 2, 1))
    plank(c, 7, 12, 34, 29, 3)
    for y in (18, 24):
        c.rect(9, y, 32, y, C(T, 1))
    for x, y, rows in sheets:
        lay(c, lambda n: n.map(x, y, rows, PAPER))
    roof = poly(44, 44, [(8, 5), (33, 5), (38, 12), (3, 12)])
    tiles(c, roof, 3, 13, 6, ramp, 9, {(0, 2): (odd, 3)}, lambda x, y: 4 if x < 18 else 3)
    solid(c, (yy > 3) & (yy < 7) & (xx > 6) & (xx < 35), ramp, 4, 2)
    ink(c)
    return done(c, 20.5)


def notice_board():
    """Work, a wanted slime, a lost cat drawn by a child, and one page that is tired of hanging there."""
    return board([(10, 14, ['wwwrwww', 'wwwwwww', 'wlllllw', 'wwwwwww', 'wllllww', 'wlllllw', 'wwwwwwv', 'wllwwvv']),
                  (19, 14, ['wwwwrwwww', 'wwwGGGwww', 'wwGgggGww', 'wwgkgkgww', 'wggggggGw', 'wwwwwwwww', 'wkwkkwkkw', 'wwwwwwwww']),
                  (18, 24, ['yyryyy', 'yoyyoy', 'yooooy', 'yokoky', 'yyooyy']),
                  (27, 23, ['r......', 'bbb....', 'bbbbb..', '.bBbbbb', '.bbBbb.', '..bbb..', '...b...'])], 'tile', 'water')


def board_projects():
    """What the village means to build: the plan, the tiles to choose from, and a child's own idea of a house."""
    return board([(9, 15, BLUEPRINT),
                  (25, 14, ['wwwrwwww', 'wFFwwwww', 'wFFwrwww', 'wwwrrrww', 'wwrrrrrw', 'wwwoooww', 'weeokoee']),
                  (25, 24, ['oo.gg.yy', 'OO.nn.tt', 'OO.nn.tt'])], 'water', 'tile')


def board_wanted():
    """Whoever it is has read the notice, and did not agree: a corner is bitten off. The slime is ticked: done."""
    return board([(8, 15, ['wwrww', 'wwwww', 'kwkwk', 'kwkwk', 'wkkkw', 'wwkww', 'wwwww']),
                  (28, 16, ['wwrwww', 'wwbbww', 'wbbbbw', 'bkbbkb', 'bbbbbb', 'wwwwww', 'wwwwwe', 'ewwwew', 'weeeww']),
                  (14, 14, WANTED)], 'tile', 'thatch')


def post_box():
    """It is always a little fuller than it can hold."""
    c, yy, xx = canvas(30, 38)
    g, cx = 32, 12
    post(c, cx - 1, 20, g, (5, 3, 1))
    m = ((yy > 8) & (yy < 22) & (np.abs(xx - cx) <= 6)) | ellipse(38, 30, cx, 9, 6.3, 5.4) & (yy < 10)
    c.fill(m, 'red', np.where(xx < cx - 2, 3, np.where(xx < cx + 3, 2, 1)))
    c.fill(m & ~move(m, 1, 1) & (yy < 9), 'red', 4)
    c.rect(cx - 6, 21, cx + 6, 21, C('red', 0)); c.rect(cx - 6, 20, cx + 6, 20, C('red', 1))
    envelope = {'k': INK, 'w': C(P, 5), 'v': C(P, 2), 'r': C('red', 2), 'W': C(P, 4)}
    lay(c, lambda n: (n.map(cx - 1, 7, ['wwwww', 'wwwwW'], envelope), n.map(cx - 5, 9, ['kkkkkkkkk', 'wvwwwvWkw', 'wwvwvwWkw', 'wwwrwwWkW'], envelope)))
    c.rect(cx - 6, 13, cx + 6, 13, C('red', 0)); c.rect(cx - 6, 14, cx + 6, 14, C('red', 1))
    c.map(cx - 1, 16, ['yY', 'Yo', 'ko'], {'y': C('flame', 4), 'Y': C('flame', 2), 'o': C('flame', 1), 'k': C('red', 0)})
    lay(c, lambda n: n.map(cx + 5, g - 4, ['.wwwww', 'wvwwvw', 'wwvrwW', 'wwwwW.'], envelope))
    c.map(cx - 5, g - 1, ['.g.', 'gGg'], {'g': C('leaf', 5), 'G': C('leaf', 3)})
    ink(c)
    return done(c, cx)


def flagpole(frame):
    """The village's flag: a letter, because that is what came first after the fire."""
    c, yy, xx = canvas(40, 66)
    x, g = 8, 59
    for i, t in enumerate((5, 3, 1)):
        c.rect(x + i, 7, x + i, g - 1, C(T, t))
    ball(c, x + 1, 5, 2.2, 2.2, 'thatch', (5, 4, 3, 2))
    for i in range(20):
        a = i / 20 * 2 * np.pi * 1.1 - frame * np.pi / 2
        dy = round(1.5 * np.sin(a) * min(1, i / 6))
        t = 3 + (np.cos(a) > .35) - (np.cos(a) < -.5)
        for j in range(13):
            if i < 17 or abs(j - 6) >= (i - 16) * 1.2:       # a swallow's tail
                c.dot(x + 4 + i, 9 + j + dy, C('water', t - (j == 12)))
        if 5 <= i <= 13:
            for j in range(3, 10):
                u = i - 9
                mark = j == 3 + max(0, 4 - abs(u)) and j < 8
                c.dot(x + 4 + i, 9 + j + dy, C(P, (2 if mark else 5 if t > 2 else 4)))
        if 8 <= i <= 10:
            c.dot(x + 4 + i, 9 + 7 + dy, C('red', 2)); c.dot(x + 4 + i, 9 + 6 + dy, C('red', 3 if i == 9 else 2))
    c.rect(x, 9, x + 2, 9, C('thatch', 4)); c.rect(x, 20, x + 2, 20, C('thatch', 4))
    cobble_foot(c, x + 1, g)
    ink(c)
    return c


BEE = ['.ww', 'ykyk', 'yky.']


def beehive():
    c, yy, xx = canvas(30, 32)
    g, cx = 26, 14
    for x in (8, 18):
        post(c, x, 21, g, (4, 2, 1))
    plank(c, 6, 20, 22, 21, 3)
    for y in range(4, 20):
        half = 7.2 * np.sqrt(max(0, 1 - ((15 - y) / 12.5) ** 2)) if y < 15 else 7.2 - (y - 15) * .1
        for x in range(int(round(cx - half)), int(round(cx + half)) + 1):
            f = (x - cx) / max(half, 1)
            t = 5 if f < -.4 else 4 if f < .3 else 3
            c.dot(x, y, C('thatch', t - (0, 1, 2)[y % 3] + (y % 3 == 2 and (x + y) % 4 == 0)))
    c.map(12, 15, ['.kkk.', 'kkkkk', 'kkkkk', 'kkkkk'], {'k': C('ink', 0)})
    for x, y, f in ((21, 6, False), (2, 12, True)):
        c.map(x, y, BEE, {'w': C('blue', 4), 'y': C('flame', 3), 'k': INK}, flip=f)
    ink(c)
    return done(c, cx)


SCARE = '''
.........kkkk............
........kttttk...........
.......kTTttttk.....kkk..
.....kkkRRRRrrkkk..knnnk.
....kTTTTTttttttsk.knenkk
.....kkkOooooqkkk..knnnyk
......kOooooooqk...knnnk.
......kOkoookoqk...kNnk..
......kooookooqk..kNnk...
......kookkkkoqk..kyk....
.......kqoooqqk...kyk....
kkkkkkkkrRRRrrkkkkkkkkkkk
4444444BBrRrrbb4444444443
2222222BBBrrbbb2222222221
y.y.kkkBBbbbbbnkkkkk.y.y.
.y.y..kBbbYbbbnk....y.y..
......kBBbbbbbnk.........
......kBbYYbbbnk.........
......kBbYYbbnnk.........
......kBBbbYbbnk.........
......kBbbbbbnnk.........
......kknbnbnbkk.........
.......kyk43kyk..........
.........k43k............
.........k43k............
.........k43k............
.........k43k............
.........k43k............'''.split()


def scarecrow():
    """It scares nobody. The crow has asked twice whether it is warm enough."""
    c, yy, xx = canvas(33, 36)
    c.map(4, 4, SCARE, {'t': C('thatch', 4), 'T': C('thatch', 5), 's': C('thatch', 2), 'R': C('red', 3), 'r': C('red', 2), 'o': C('hair', 2), 'O': C('hair', 3), 'q': C('hair', 1), 'k': INK, 'n': C('lilac', 0), 'N': C('lilac', 1),
                          'e': C(P, 5), 'y': C('thatch', 4), 'B': C('blue', 3), 'b': C('blue', 2), 'Y': C('flame', 2), '4': C(T, 4), '3': C(T, 2), '2': C(T, 3), '1': C(T, 1)} | {'n': C('blue', 1)})
    ink(c)
    return done(c, 15)


def apples(c):
    """One has a lodger."""
    for x, y, r in ((9, 8, 2.7), (15, 8, 2.7), (6.8, 12, 2.5), (17.2, 12, 2.5), (12, 11.6, 3.1)):
        lay(c, ball, x, y, r, r - .1, 'red', (4, 3, 2, 1))
    for x, y in ((9, 5), (15, 5), (12, 8)):
        c.rect(x, y, x, y + 1, C(T, 0))
    lay(c, lambda n: n.map(11, 2, ['.ggg.', 'gkgkg', 'ggggG', '.GG..'], {'g': C('leaf', 5), 'G': C('leaf', 4), 'k': INK}))


SALMON = {'b': C('tile', 3), 'B': C('tile', 4), 'w': C('skin', 4), 'n': C('tile', 2), 'k': INK}


CRAB = '''
.Rr.....Rr.
R..k...k..r
Rr.r...r.rr
.rr.rrr.rr.
..rRRRRrx..
.rRRRrrrrx.
r.xrrrrxx.x
.x.x...x.x.'''.split()


SNAIL = '''
..........e.e
...hhhh...e.e
..hhHHHo..eee
.hhHooHHo.EkE
.hHHohHHo.EEE
.HHHHHHoo.EE.
.EHHHHooEEEE.
eEEEEEEEEEE..'''.split()


def folded(c, x, y, ramp, t):
    """A cloth folded over and over: its round side is on the left."""
    c.rect(x + 1, y, x + 11, y, C(ramp, t + 1)); c.rect(x, y + 1, x + 11, y + 1, C(ramp, t)); c.rect(x + 1, y + 2, x + 11, y + 2, C(ramp, t - 1))
    c.rect(x + 10, y, x + 11, y + 2, C(ramp, t - 1))


def mailbag(c):
    """Open, because it no longer shuts."""
    envelope = {'w': C(P, 5), 'v': C(P, 2), 'r': C('red', 2), 'W': C(P, 4)}
    lay(c, lambda n: n.map(46, 7, ['wwwwww', 'vwwwvW', 'wvwvwW', 'wwrwwW', 'wwwwwW', 'wwwwwW'], envelope))
    lay(c, lambda n: n.map(41, 9, ['wwwwwww', 'wvwwwvW', 'wwvwvwW', 'wwwrwwW', 'wwwwwwW'], envelope))
    def sacking(n):
        ball(n, 46, 20, 5.8, 6.4, 'water', (5, 4, 3, 2))
        n.rect(41, 13, 51, 15, C('water', 4)); n.rect(41, 13, 47, 13, C('water', 5)); n.rect(41, 15, 51, 15, C('water', 2)); n.rect(49, 13, 51, 14, C('water', 3))
        n.map(43, 18, ['wwwwwww', 'wvwwwvw', 'wwvrvww', 'wwwwwww'], envelope)
    lay(c, sacking)


GOOSE = '''
..wwww..
.wwkwww.
ooowwwW.
.oowwwW.
...wwW..
...wwW..
...wwW..
..wwwW..
.wwwwWW.
.wwwwWW.
wwwwwWWW'''.split()


FROG = '''
.gg...gg.
gwkg.gwkg
ggggggggG
gkkkkkkkG
.gGGGGGG.'''.split()


def stall_greens_2():
    """The second one of a market. The goose is not a customer."""
    def goods(c):
        def carrots(n):
            for x in (10, 13, 16):
                n.map(x - 1, 20, ['a.b', 'bab', '.b.'], VEG); n.rect(x - 1, 23, x + 1, 28, C('hair', 2)); n.rect(x - 1, 23, x - 1, 28, C('hair', 3)); n.dot(x + 1, 25, C('hair', 1))
        lay(c, carrots)
        def box(n):
            plank(n, 8, 27, 18, 29, 4); plank(n, 8, 30, 18, 31, 3); post(n, 8, 27, 31, (5, 3)); post(n, 17, 27, 31, (3, 1))
        lay(c, box)
        lay(c, lambda n: n.map(18, 21, GOOSE, {'w': C(P, 5), 'W': C(P, 3), 'o': C('flame', 1), 'k': INK}))
        for x, y in ((28, 24.5), (32, 24.5), (36, 24.5), (30, 27.5), (34, 27.5), (32, 30.3)):
            lay(c, ball, x, y, 2, 1.9, 'lilac', (3, 2, 1, 0))
        c.map(31, 20, ['.sa.', 'aabb'], {**VEG, 's': C(T, 1)})
    return stall((P, 4), ('leaf', 4), goods)


def stall_fish_2():
    """The one that did not get away. The kitten has never been so lucky."""
    def front(c):
        lay(c, lambda n: n.map(13, 36, ['o..o....', 'oooo....', 'oOoo....', 'oooo...o', 'ooooo..o', 'oOOoo..o', 'ooooo..o', 'oOOooooo', 'ooooooo.', '.oo.o...'], {'o': C('hair', 2), 'O': C('hair', 1)}))
    def goods(c):
        yy, xx = np.mgrid[0:c.h, 0:c.w]
        def trout(n):
            tail = poly(n.h, n.w, [(33, 27), (42, 20), (40, 26), (43, 32), (37, 31)])
            fin = poly(n.h, n.w, [(15, 24), (20, 20), (26, 21), (28, 24)])
            body = ellipse(n.h, n.w, 20, 27, 16.6, 4.8)
            solid(n, tail | fin, S, 2, 1)
            n.fill(body, S, np.where(yy < 25, 3, 4)); n.fill(body & (yy == 23), S, 5)
            n.fill(body & (yy > 25) & (yy < 28) & (xx > 12), 'petal', 3); n.fill(body & (yy == 27) & (xx > 12), 'petal', 2); n.fill(body & (yy > 28), P, 5)
            n.fill(body & (yy > 30), P, 3)
            for x, y in ((16, 24), (20, 25), (24, 24), (28, 25)):
                n.dot(x, y, C(S, 1))
            n.map(6, 24, ['.ww.', 'wkkw', 'wkkw', '.ww.'], {'w': C(P, 5), 'k': INK}); n.rect(12, 24, 12, 30, C(S, 1)); n.rect(13, 25, 13, 29, C(S, 5)); n.rect(4, 29, 7, 29, C(S, 1))
        lay(c, trout)
    return stall((P, 4), ('blue', 2), goods, front)


def stall_bread_2():
    """Cakes. One tier is already somebody's."""
    def goods(c):
        lay(c, lambda n: n.map(8, 25, PIE, {**key(hair='.1234', blue='.bB'), '1': C('hair', 0), '2': C('hair', 1), '3': C('hair', 2), '4': C('hair', 3), '5': C('hair', 4), 'r': C('red', 2)}))
        def cake(n):
            for x0, x1, y0, y1, ramp, t in ((22, 34, 28, 31, 'petal', 3), (24, 32, 24, 27, 'hair', 3)):
                n.rect(x0, y0, x1, y1, C(ramp, t)); n.rect(x1 - 2, y0, x1, y1, C(ramp, t - 1)); n.rect(x0, y1, x1, y1, C(ramp, t - 1))
                n.rect(x0, y0, x1, y0, C(P, 5))
                for x in range(x0, x1 + 1, 2):
                    n.dot(x, y0 + 1, C(P, 5 if x < x1 - 2 else 4))
            n.rect(26, 21, 30, 23, C(P, 5)); n.rect(29, 21, 30, 23, C(P, 3)); n.map(27, 18, ['.s', 'rR', 'rr'], {'s': C(T, 1), 'r': C('red', 2), 'R': C('red', 4)})
        lay(c, cake)
        lay(c, lambda n: n.map(31, 21, ['gg.gg', 'gpgpg', 'kgkgg', 'pgggG', '.ggG.', '.gggG'], {'g': C(S, 3), 'G': C(S, 2), 'p': C('petal', 2), 'k': INK}))
    return stall((P, 4), ('hair', 2), goods)


def stall_cloth_2():
    """Hats. One of them has already been bought, by the look of it."""
    def front(c):
        for k, y in enumerate(range(32, 43, 2)):
            c.rect(11, y, 15, y + 1, C('red', 2) if k % 2 == 0 else C(P, 5)); c.rect(14, y, 15, y + 1, C('red', 1) if k % 2 == 0 else C(P, 3))
        for x in (11, 13, 15):
            c.dot(x, 44, C(P, 5))
    def goods(c):
        def straw(n):
            n.rect(13, 28, 14, 31, C(T, 3)); n.rect(11, 31, 16, 31, C(T, 2))
            n.map(8, 22, ['...4555...', '..455443..', '..455443..', '..RRRrrr..', '4555444433', '.33332222.'], {**key(thatch='012345'), 'R': C('red', 3), 'r': C('red', 2)})
        lay(c, straw)
        lay(c, lambda n: n.map(19, 27, FROG, {'g': C('leaf', 5), 'G': C('leaf', 3), 'w': C(P, 5), 'k': INK}))
        lay(c, lambda n: n.map(19, 19, ['.....Ll..', '....Lll..', '...Lylll.', '...LlllD.', '..LlllyD.', '..yyyyyy.', 'LLLlllDDD'], {'L': C('lilac', 3), 'l': C('lilac', 2), 'D': C('lilac', 1), 'y': C('flame', 3)}))
        lay(c, lambda n: n.map(29, 22, ['...ww...', '..wwwW..', '..wwWW..', '.bBbbbn.', 'bBBbbbbn', 'bBbbbbbn', 'bbbbbbnn', 'wwwwwwWW', 'wWwWwWwW', 'wwwwwwWW'], {'w': C(P, 5), 'W': C(P, 3), 'b': C('blue', 2), 'B': C('blue', 3), 'n': C('blue', 1)}))
    return stall((P, 4), ('petal', 2), goods, front)


PIE = '''
....55555....
..554r454r3..
.54r454r4543.
5445445445432
5454545343232
.32323232321.
..BBBBBBbb...'''.split()


TOY_BALL = '''
..wwr..
.wwrrR.
wwrrRww
wrrrwwv
rrRwwvv
.Rwwvv.
..wvv..'''.split()


# ------------------------------------------------------------------ all of them

def lamp(draw):
    """A lamp's four frames, and the same lamp out."""
    first = draw(0)
    lit = done([draw(f)[0] for f in range(4)], first[1], flame=first[2], **({'flame2': first[3]} if len(first) > 3 else {}))
    out = draw(0, False)
    return lit, done(out[0], out[1], flame=out[2])


def pieces():
    p = {}
    for name, draw in (('lamp_post', lamp_post), ('lamp_post_left', partial(lamp_post, left=True)), ('lamp_double', lamp_double),
                       ('lamp_wall', lamp_wall), ('lamp_wall_left', partial(lamp_wall, left=True)), ('lamp_ember', lamp_ember)):
        p[name], p[name + '_off'] = lamp(draw)
    for n in range(16):
        p['fence_%d' % n], p['fence_%d_snow' % n] = fence(n), fence(n, True)
    p.update(gate_shut=gate(True), gate_open=gate(False), gate_shut_snow=gate(True, True), gate_open_snow=gate(False, True), signpost=signpost(), well=well(),
             barrel=barrel(), barrel_open=barrel('open'), barrel_apples=barrel('apples'), crate=crate(),
             stall_greens=stall_greens(), stall_fish=stall_fish(), stall_bread=stall_bread(), stall_cloth=stall_cloth(), stall_empty=stall_empty(),
             stall_greens_2=stall_greens_2(), stall_fish_2=stall_fish_2(), stall_bread_2=stall_bread_2(), stall_cloth_2=stall_cloth_2(),
             crate_open=crate_open(), crate_open_2=crate_open('oranges'), crates_stack=crates_stack(), sack=sack(), sacks=sacks(), basket=basket(), cart=cart(), handcart=handcart(), wheelbarrow=wheelbarrow(),
             woodpile=woodpile(), woodpile_snow=woodpile(True), chopping_block=chopping_block(), ladder=ladder(), bench=bench(), bench_wide=bench(True), table=table(),
             notice_board=notice_board(), board_projects=board_projects(), board_wanted=board_wanted(), post_box=post_box(), flagpole=done([flagpole(f) for f in range(4)], 9), beehive=beehive(), scarecrow=scarecrow(),
             chest=chest(), chest_open=chest(True))
    return p


# what stands in the snow country too, and how far the snow comes down over its top (-1: it only lies on it)
WINTER = dict(lamp_post=-1, lamp_post_off=-1, lamp_post_left=-1, lamp_post_left_off=-1, lamp_double=-1, lamp_double_off=-1, lamp_ember=-1, lamp_ember_off=-1, signpost=0, well=2, well_small=1, barrel=2, crate=2, crates_stack=1, sack=1, sacks=1,
              stall_greens=2, stall_fish=2, stall_bread=2, stall_cloth=2, stall_empty=2, cart=1, handcart=1, bench=-1, bench_wide=-1, notice_board=2, post_box=1, chopping_block=1, kennel=1, hen_house=2,
              dovecote=1, chest=2, grave_1=1, grave_2=1, grave_3=0, shrine=1, statue=0)


if __name__ == '__main__':
    folder = sys.argv[1] if len(sys.argv) > 1 else WORLD
    p = {**pieces(), **yard.pieces(), **harbour.pieces()}
    p.update({name + '_snow': snowed(p[name], sink) for name, sink in WINTER.items()})
    pack('things', p, folder)
    print(len(p), 'pieces')
