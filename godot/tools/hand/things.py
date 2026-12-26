"""What people live with: lamps, wells, stalls, fences, chests, all that stands about a village. One small joke each.

python -B things.py [folder]: draws them all again from nothing: things.png, things_lit.png, things.json."""
import sys
from functools import partial
import things_finds as finds
import things_harbour as harbour
import things_village as village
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


# ------------------------------------------------------------------ the market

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


def baguettes(c, x, y):
    for i, up in enumerate((1, 3, 0)):
        q = x + i * 3
        c.rect(q, y - 6 - up, q + 1, y, C('hair', 3)); c.rect(q + 1, y - 5 - up, q + 1, y, C('hair', 2)); c.dot(q, y - 6 - up, C('hair', 4))
        for k in (1, 4):
            c.dot(q + k % 2, y - 5 - up + k, C('hair', 1))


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
    p.update(stall_greens=stall_greens(), stall_fish=stall_fish(), stall_bread=stall_bread(), stall_cloth=stall_cloth(), stall_empty=stall_empty(),
             stall_greens_2=stall_greens_2(), stall_fish_2=stall_fish_2(), stall_bread_2=stall_bread_2(), stall_cloth_2=stall_cloth_2(),
             notice_board=notice_board(), board_projects=board_projects(), board_wanted=board_wanted())
    return p


# what stands in the snow country too, and how far the snow comes down over its top (-1: it only lies on it)
WINTER = dict(lamp_post=-1, lamp_post_off=-1, lamp_post_left=-1, lamp_post_left_off=-1, lamp_double=-1, lamp_double_off=-1, lamp_ember=-1, lamp_ember_off=-1, signpost=0, well=2, well_small=1, barrel=2, crate=2, crates_stack=1, sack=1, sacks=1,
              stall_greens=2, stall_fish=2, stall_bread=2, stall_cloth=2, stall_empty=2, cart=1, handcart=1, bench=-1, bench_wide=-1, notice_board=2, post_box=1, chopping_block=1, kennel=1, hen_house=2,
              dovecote=1, chest=2, grave_1=1, grave_2=1, grave_3=0, shrine=1, statue=0)


if __name__ == '__main__':
    folder = sys.argv[1] if len(sys.argv) > 1 else WORLD
    p = {**pieces(), **yard.pieces(), **harbour.pieces(), **village.pieces(), **finds.pieces()}
    p.update({name + '_snow': snowed(p[name], sink) for name, sink in WINTER.items()})
    pack('things', p, folder)
    print(len(p), 'pieces')
