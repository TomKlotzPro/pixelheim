"""What the other places live with: the harbour, the mine, the fort, the pass, the old road. One small joke each.

python -B places.py [folder]: draws them all again from nothing, places_walls.py's and places_ways.py's too: places.png, places_lit.png, places.json."""
import sys
import places_bridges as bridges
import places_walls as walls
import places_ways as ways
from places_walls import M, LEAF, lined, stand, stones
from places_ways import crust, lump, tuft
from things_shapes import *
from places_fort import ballista, banner, brazier, campfire, forge_stack, mined, slag, tent_mess
from places_harbour import afloat, anchor, bollard, buoy, ship
from places_snow_road import cairn, fur_rack, ice_block, kite_tree, logs_seat, scarecrow_reach, ski_rack, sledge, snowman, stairs_rock, wreck_cart

R, W = 'rust', 'water'
BIRD = {'w': C(P, 5), 's': C(S, 3), 'S': C(S, 1), 'o': C('hair', 2), 'k': INK}
GULL = ['..ww......', '.wkww.....', 'oowww.....', '..wwwsss..', '..wwwwsssS', '...wwwwsS.', '....ww....', '....o.o...']
FUR = {'o': C('hair', 2), 'O': C('hair', 1), 'w': C(P, 5), 'k': INK, 'y': C('flame', 4)}
CAT = ['o.o......', 'ooo......', 'oko....o.', 'ooow...oO', '.ooo....O', '.oooo..oO', '.ooooooO.', '.oooooOO.', '.wowoOO..']


# ------------------------------------------------------------------ the harbour

def hull(c, x0, x1, sheer, keel, ramp, t, lift=4, room=5, stripe=None):
    """A clinker boat from its side and a little above: its ends rise by `lift`, `room` px of its inside show."""
    yy, xx = M.grid_of(c)
    u = np.clip((xx - (x0 + x1) / 2) / ((x1 - x0) / 2), -1, 1)
    near = np.round(sheer - lift * np.abs(u) ** 2.4)
    far, low = np.round(near - room * np.sqrt(1 - u ** 2)), np.round(keel - (keel - sheer + lift) * np.abs(u) ** 5)
    span = (xx >= x0) & (xx <= x1)
    inside, side = span & (yy >= far) & (yy < near), span & (yy >= near) & (yy <= low)
    c.fill(inside, T, np.where(yy > far + 2, 1, 0))
    for k in (-.42, .08, .5):                                 # its benches
        x = int((x0 + x1) / 2 + k * (x1 - x0) / 2)
        c.fill(inside & (xx >= x) & (xx < x + 4), T, np.where(xx == x, 4, 3))
    c.fill(inside & (yy == far), T, 4)
    d = (yy - near) / 4
    tone = t + (u < -.45) * 1 - (u > .45) * 1 - (d >= 2) * 1
    c.fill(side, ramp, tone)
    c.shade(side & ((yy - near) % 4 == 3), -1)
    if stripe:
        c.fill(side & (yy - near >= 2) & (yy - near <= 3), stripe, 4 - (u > .45))
    c.fill(side & (yy - near < 2), T, np.where(yy == near, 5, 3) - (u > .5))
    return near


def boat_1():
    """Two people and a picnic; for now a gull."""
    def paint(c):
        hull(c, 4, 37, 26, 37, 'red', 2, stripe=P)
        c.line(12, 27, 31, 14, C(T, 4)); c.line(12, 28, 31, 15, C(T, 2)); c.rect(29, 11, 33, 14, C(T, 5)); c.rect(30, 14, 33, 15, C(T, 3))
        c.put(lined(GULL, BIRD), 0, 12)
    return afloat(paint, 44, 42, 34, 20.5, [2, 1])


def boat_2():
    """A sail that has been mended more often than the boat has been out."""
    def paint(c):
        yy, xx = M.grid_of(c)
        hull(c, 6, 39, 48, 59, 'blue', 2, stripe=P)
        post(c, 21, 6, 45, (5, 3, 1))
        sail = poly(c.h, c.w, [(24, 9), (27, 9), (37, 36), (36, 41), (24, 42)])
        c.fill(sail, P, np.where(xx < 27, 5, np.where(xx + yy < 62, 4, 3))); c.fill(sail & ((yy - xx // 4) % 9 == 0), P, 2)
        c.rect(27, 30, 31, 34, C('red', 3)); c.rect(27, 34, 31, 34, C('red', 2)); c.rect(26, 21, 28, 24, C(W, 3)); c.dot(29, 32, C(P, 5))
        jib = poly(c.h, c.w, [(19, 14), (19, 40), (9, 41)])
        c.fill(jib, P, np.where(xx > 16, 5, 4)); c.fill(jib & ((yy + xx) % 11 == 0), P, 3)
        c.line(22, 43, 38, 42, C(T, 4)); c.line(22, 44, 38, 43, C(T, 2))
        c.map(23, 4, ['rrrr..', 'RRRrrr', 'rrrr..'], {'r': C('red', 2), 'R': C('red', 3)})
    return afloat(paint, 48, 64, 56, 22.5, [2, 1], sway=[[9, 9, 30, 34]])


def boat_3():
    """The one that goes out every night, and the one who waits for it every morning."""
    def paint(c):
        yy, xx = M.grid_of(c)
        post(c, 44, 4, 36, (5, 3, 1)); c.line(46, 8, 55, 28, C('thatch', 3))
        hull(c, 4, 57, 34, 46, W, 2, 5, 6, P)
        c.rect(30, 15, 42, 33, C(P, 4)); c.rect(30, 15, 32, 33, C(P, 5)); c.rect(40, 15, 42, 33, C(P, 3)); c.rect(30, 29, 42, 33, C(T, 2)); c.rect(30, 29, 42, 29, C(T, 4))   # its house
        c.rect(33, 19, 39, 25, C(T, 3)); c.rect(34, 20, 38, 24, C('blue', 1)); c.rect(34, 20, 35, 21, C('blue', 3)); c.rect(36, 20, 36, 24, C(T, 3)); c.glow[20:25, 34:39] = C('flame', 3); c.glow[20:25, 36] = -1
        c.rect(28, 12, 44, 14, C('red', 2)); c.rect(28, 12, 39, 12, C('red', 3)); c.rect(28, 15, 44, 15, C('red', 1)); c.rect(30, 16, 42, 16, C(P, 2))
        net(c, ellipse(c.h, c.w, 21, 31, 8, 7) & (yy < 34))
        for x, y in ((14, 28), (22, 24), (27, 29)):
            ball(c, x, y, 1.7, 1.7, 'hair', (4, 3, 2, 1))
        c.put(lined(['b..bbb.', 'bbBwwkb', '.bBwwwb', 'bb.bbb.'], {'b': C('blue', 2), 'B': C('blue', 3), 'w': C('blue', 4), 'k': INK}), 15, 23)
        c.put(lined(CAT, FUR), 3, 18)
        c.put(lined(['.i..', 'iiij', 'GYYj', 'GYYj', 'iijj'], {'i': C(S, 3), 'j': C(S, 1), 'G': (C(P, 5), C('flame', 4)), 'Y': (C('flame', 3), C('flame', 4))}), 45, 8)
    return afloat(paint, 64, 52, 42, 30.5, [3, 1], flame=[48, 11])

def net(c, m, folds=0):
    """Hemp in a wide mesh over its own shadow; `folds`: how far apart it falls in pleats."""
    yy, xx = M.grid_of(c)
    fall = np.sin(xx / folds * 2 * np.pi + yy / 9) if folds else yy * 0
    c.fill(m, 'thatch', np.where(fall > .3, 1, 0))
    c.fill(m & (((xx + yy) % 7 == 0) | ((xx - yy) % 7 == 0)), 'thatch', np.where(fall > -.4, 4, 2))
    c.fill(m & ~move(m, 0, 1), 'thatch', 5)

def net_rack():
    """Nets drying, and what they caught that nobody ordered: a star."""
    c, yy, xx = canvas(48, 40)
    g = 34
    m = (xx > 9) & (xx < 38) & (yy >= 11) & (yy <= 26 + 3 * np.sin(xx / 4.2) - (xx > 30) * 3)
    net(c, m, 11)
    for x in (8, 37):
        post(c, x, 7, g, (5, 3, 1)); c.dot(x + 1, 6, C(T, 5))
    plank(c, 5, 9, 42, 11, 4)
    for x in range(11, 38, 5):                                # corks
        y = int(26 + 3 * np.sin(x / 4.2) - (x > 30) * 3)
        ball(c, x, y + 1, 1.8, 1.6, ('hair', 'red')[x % 2], (4, 3, 2, 1))
    c.map(20, 16, ['...o...', '..oOo..', 'oOOwOoo', '.ooOoo.', '.oo.oo.', 'oo...oo'], {'o': C('hair', 2), 'O': C('hair', 3), 'w': C('hair', 4)})
    ink(c)
    return stand(c, 23.5, [2, 1], sway=[[10, 12, 28, 18]])


def fish_rack():
    """Stockfish. One tail sticks out of the wrong place."""
    c, yy, xx = canvas(48, 46)
    g = 40
    for x0, x1 in ((7, 11), (13, 9), (35, 38), (41, 37)):
        c.line(x0, g, x1, 13, C(T, 3)); c.line(x0 + 1, g, x1 + 1, 13, C(T, 1))
    for y in (15, 27):
        plank(c, 6, y, 42, y + 1, 4); c.rect(6, y + 1, 42, y + 1, C(T, 2))
        for k, x in enumerate(range(12, 36, 5)):
            if (y, k) != (27, 3):
                c.map(x, y + 2, ['b.b', '.b.', 'bBb', 'BwB', 'Bwb', 'BwB', 'bBb', '.k.'][:8 - (k * y) % 2], {'b': C('blue', 1), 'B': C('blue', 2), 'w': C('blue', 4), 'k': C('blue', 0)})
    ink(c)
    c.put(lined(GULL[:2] + ['bowww.....'] + GULL[3:], {**BIRD, 'b': C('blue', 2)}), 24, 5)
    c.map(20, 7, ['b.b', '.bB', '..b'], {'b': C('blue', 1), 'B': C('blue', 3)})
    return stand(c, 24, [2, 1])


def lobster_pots():
    """Two pots, one tenant. It has a claw out and opinions."""
    c = Cel(30, 36)
    g = 30
    for y, x0 in ((g, 5), (g - 11, 7)):
        q = Cel(30, 36)
        yy, xx = M.grid_of(q)
        m = (((xx - x0 - 8.5) / 8.6) ** 2 + ((yy - y) / 11.5) ** 2 <= 1) & (yy <= y)
        q.fill(m, T, 1)
        q.fill(m & ((yy - y) % 3 == 0), T, 3); q.fill(m & ((xx - x0) % 6 == 2), T, np.where(xx < x0 + 8, 5, 3))
        q.fill(m & ~move(m, 0, 1), T, 5); q.rect(x0, y - 1, x0 + 17, y, C(T, 4)); q.rect(x0, y, x0 + 17, y, C(T, 2))
        q.fill(ellipse(36, 30, x0 + 8.5, y - 5, 2.8, 2.8), T, 4); q.fill(ellipse(36, 30, x0 + 8.5, y - 5, 1.8, 1.8), 'ink', 0)
        ink(q); c.put(q, 0, 0)
    c.put(lined(['r..r.', 'rR.rr', 'rRrrr', '.rrr.', '..r..', '..rr.'], {'r': C('red', 2), 'R': C('red', 3)}), 18, 6)
    ink(c)
    return stand(c, 14, [1, 1])


# ------------------------------------------------------------------ the fort

def weapon_rack():
    """A spear, a sword, an axe, and the weapon they use every day."""
    c, yy, xx = canvas(52, 50)
    g = 44
    for x in (6, 42):
        post(c, x, 17, g, (5, 3, 1)); c.dot(x + 1, 16, C(T, 5))
    plank(c, 4, 22, 46, 24, 3)

    def hang(paint):
        q = Cel(c.w, c.h); paint(q); ink(q); c.put(q, 0, 0)

    def sword(q):
        q.rect(11, 24, 13, g - 7, C(S, 4)); q.rect(11, 24, 11, g - 6, C(S, 5)); q.rect(13, 24, 13, g - 7, C(S, 1))
        q.rect(8, 22, 16, 23, C('thatch', 4)); q.rect(8, 23, 16, 23, C('thatch', 2)); post(q, 11, 16, 21, (3, 2, 1)); ball(q, 12, 14, 1.8, 1.8, 'thatch', (5, 4, 3, 2))

    def spear(q):
        post(q, 20, 12, g - 4, (5, 4, 2)); q.map(18, 3, ['...a...', '..aab..', '.aaabb.', 'aaaabbb', '.aaabb.', '..aab..'], {'a': C(S, 5), 'b': C(S, 2)})
        q.map(18, 9, ['.rRRr..', '..rRr..', '.rr.rr.', '.r...r.'], {'r': C('red', 2), 'R': C('red', 3)})

    def axe(q):
        post(q, 28, 10, g - 4, (5, 4, 2)); q.map(27, 12, ['.....ab.', '....aab.', 'aaaaabbb', 'aaaaabbb', 'aaaaabbb', '....aab.', '.....ab.'], {'a': C(S, 4), 'b': C(S, 2)}); q.rect(34, 13, 34, 17, C(S, 5))

    def broom(q):
        post(q, 38, 8, 30, (5, 4, 2)); solid(q, poly(c.h, c.w, [(37, 29), (41, 29), (44, g - 3), (34, g - 3)]), 'thatch', 4)
        for x in (36, 39, 42):
            q.rect(x, 35 + x % 4, x, g - 3, C('thatch', 2))
        q.rect(36, 29, 42, 31, C('red', 2)); q.rect(36, 29, 40, 29, C('red', 3))
    for paint in (sword, spear, axe, broom):
        hang(paint)
    plank(c, 4, g - 6, 46, g - 3, 3)
    ink(c)
    return stand(c, 25.5, [2, 1])


# ------------------------------------------------------------------ the old road

def milestone():
    """It says how far. Somebody has corrected it."""
    c, yy, xx = canvas(26, 30)
    g = 24
    m = (xx >= 6) & (xx <= 17) & (yy <= g) & ((yy >= 12) | (((xx - 11.5) / 6.2) ** 2 + ((yy - 12) / 7) ** 2 <= 1))
    c.fill(m, S, np.where(xx < 8, 5, np.where(xx < 15, 4, 2))); c.fill(m & (yy > g - 3), S, 2); c.shade(m & ~move(m, 0, 1) & (xx < 14), 1)
    for x in (9, 11, 13):
        c.rect(x, 9, x, 14, C(S, 1)); c.rect(x + 1, 9, x + 1, 14, C(S, 5))
    c.line(8, 13, 15, 10, C('red', 2)); c.rect(9, 17, 14, 17, C('red', 2)); c.dot(13, 16, C('red', 2)); c.dot(13, 18, C('red', 2)); c.dot(12, 15, C('red', 2)); c.dot(12, 19, C('red', 2))
    crust(c, m, 10, 17, 3, 5)
    tuft(c, 3, g, 7); tuft(c, 15, g, 8)
    ink(c)
    return stand(c, 11.5, [1, 1])


def shrine_road():
    """For those on the road: a candle nobody has ever seen anybody light."""
    c, yy, xx = canvas(34, 52)
    g, cx = 46, 16
    c.rect(8, g - 4, 24, g, C(S, 3)); c.rect(8, g - 4, 24, g - 4, C(S, 5)); c.rect(8, g, 24, g, C(S, 1)); c.rect(22, g - 3, 24, g, C(S, 1))
    c.rect(11, 31, 21, g - 5, C(S, 3)); c.rect(11, 31, 12, g - 5, C(S, 5)); c.rect(19, 31, 21, g - 5, C(S, 1)); c.rect(11, 32, 21, 32, C(S, 1))
    c.map(13, 34, ['.sss.', 'sS.Ss', 'sSSSs', 'sS.Ss', '.sss.'], {'s': C(S, 1), 'S': C(S, 4)})
    c.rect(8, 14, 24, 31, C(S, 3)); c.rect(8, 14, 9, 31, C(S, 5)); c.rect(23, 14, 24, 31, C(S, 1)); c.rect(7, 29, 25, 31, C(S, 4)); c.rect(7, 29, 25, 29, C(S, 5)); c.rect(7, 31, 25, 31, C(S, 1))
    niche = ways.arch(c, cx, 5, 16, 21, 28)
    c.fill(grow(niche) & (yy < 29), S, np.where(xx < cx, 1, 4)); c.fill(niche, 'ink', 0); c.glow = np.where(niche, C('flame', 1), c.glow)
    halo = ellipse(52, 34, 16, 23, 3.6, 4.4) & niche
    c.fill(halo, 'timber', 1); c.glow = np.where(halo, C('flame', 2), c.glow)
    c.rect(15, 25, 17, 28, C(P, 5)); c.rect(17, 25, 17, 28, C(P, 3)); c.glow[25:29, 15:18] = C('flame', 3)
    c.map(15, 20, ['.y.', '.Y.', 'yYo', 'yYo', '.y.'], {'y': (C('flame', 3), C('flame', 4)), 'Y': (C('flame', 4), C('flame', 4)), 'o': (C('flame', 1), C('flame', 3))})
    c.map(19, 25, ['p.w', '.l.', 'lbl', '.b.'], {'p': C('petal', 2), 'w': C(P, 5), 'l': C(LEAF, 4), 'b': C('blue', 2)})
    tiles(c, (yy >= 5) & (yy <= 14) & (np.abs(xx - cx) <= 1.5 + (yy - 4) * 1.02), 5, 14, 6, 'tile', 4, light=lambda x, y: 4 if x < 14 else 3 if x < 20 else 2)
    ball(c, cx, 4, 1.8, 1.8, S, (5, 4, 3, 2))
    c.rect(8, g - 6, 9, g - 5, C('petal', 2)); c.rect(23, g - 5, 24, g - 5, C(P, 5))
    crust(c, c.a, 18, 24, 3, 6); tuft(c, 5, g, 3); tuft(c, 23, g, 4)
    ink(c)
    return stand(c, 16.5, [1, 1], flame=[16, 22])


# ---- what is left of the old kingdom: pale dressed stone, a band of carving, and everything that grows on it

def broken(c, x0, x1, tops, g, seed, base=4):
    """A piece of old wall: `tops` (x, y): from that column on, how high it still stands."""
    yy, xx = M.grid_of(c)
    top, g_ = np.full(c.w, g + 1), rng(seed)
    for x, y in tops:
        top[x:] = y
    top[x1 + 1:] = g + 1
    whole = top.copy()
    for x in range(x0, x1 + 1):                               # no corner has come through whole
        for s in (-1, 1):
            if whole[x + s] > whole[x] + 2:
                bite = int(g_.integers(1, 4))
                for k in range(bite + 1):
                    top[x - s * k] = max(top[x - s * k], whole[x] + bite - k)
    for x in range(x0 + 5, x1 - 5, 7):                        # nor any edge straight
        n, d = int(g_.integers(2, 5)), int(g_.integers(0, 3))
        if whole[x] == whole[x + n]:
            top[x:x + n] = np.maximum(top[x:x + n], whole[x] + d)
    m = (xx >= x0) & (xx <= x1) & (yy >= top[None, :]) & (yy <= g)
    ys = int(min(y for _, y in tops))
    stones(c, x0, ys, x1, g, seed, [6] * ((g - ys) // 6 + 1), base, .5, (8, 13), m)
    c.shade(m & ~move(m, 0, 1), 1); c.shade(m & (xx == x0), 1); c.shade(m & (xx > x1 - 3), -1); c.shade(m & (yy > g - 3), -1)
    return m


def carving(c, m, y):
    """The kingdom's band: lozenges between two fillets."""
    yy, xx = M.grid_of(c)
    b = m & (yy >= y) & (yy < y + 7)
    c.fill(b, S, 3); c.fill(b & ((yy == y) | (yy == y + 6)), S, 5)
    d = np.abs((xx % 8) - 3.5) + np.abs(yy - y - 3)
    c.fill(b & (d < 2.6) & (yy > y) & (yy < y + 6), S, 1); c.fill(b & (d < 1.6) & (yy > y) & (yy < y + 6), S, 4)


def ivy(c, spots, seed):
    M.leafy(c, spots, seed, (2, 3, 4, 5))


def ruin_wall(kind):
    c, yy, xx = canvas(50, 50)
    g = 42
    if kind == 1:                                             # a window, and the sky in it
        m = broken(c, 8, 39, ((8, 14), (15, 8), (30, 14), (35, 26)), g, 3)
        hole = ways.arch(c, 23, 5, 15, 21, 31)
        c.fill(grow(hole) & ~hole, S, np.where((xx < 23) & (yy > 15), 2, 5)); c.c[hole] = -1
        carving(c, m, 33); crust(c, m, 8, 34, 3, 4); ivy(c, [(36, 30, 3, 14), (37, 37, 3, 14), (33, 40, 3, 10)], 5)
        foot = 24
    elif kind == 2:                                           # knee high, and a seat for whoever passes
        m = broken(c, 8, 39, ((8, 24), (16, 30), (26, 24), (33, 30)), g, 7)
        crust(c, m, 14, 39, 3, 6); ivy(c, [(10, 28, 3, 12), (10, 36, 2.6, 10)], 8)
        c.map(28, 17, ['..w.', '.wyw', '..w.', '..g.', '.gg.', '..g.', '..g.'], {'w': C(P, 5), 'y': C('flame', 3), 'g': C(LEAF, 4)})
        foot = 24
    elif kind == 3:                                           # a niche: the king who stood in it has gone, a thrush has not
        m = broken(c, 8, 25, ((8, 10), (20, 16)), g, 11)
        hole = ways.arch(c, 15.5, 4, 17, 21, 30)
        c.fill(hole, S, 1); c.fill(hole & (xx < 14), S, 0); c.rect(11, 31, 20, 31, C(S, 5))
        c.map(12, 26, ['.tt...', 'ktttt.', '.wwtTt', '.wwTT.', 'hhhhhh'], {'t': C(T, 3), 'T': C(T, 1), 'k': INK, 'w': C(P, 4), 'h': C('thatch', 3)})
        carving(c, m, 34); crust(c, m, 8, 24, 3, 4); ivy(c, [(23, 20, 2.4, 10), (24, 28, 2.6, 12), (23, 37, 2.8, 12)], 9)
        foot = 17
    else:                                                     # what is left of what was left
        m = broken(c, 8, 41, ((8, 36), (15, 30), (24, 36), (36, 60)), g, 13)
        lump(c, [(33, g), (33, 36), (38, 33), (43, 36), (43, g)], (37, 37), S, 3.4, seed=1); crust(c, m, 12, 30, 3, 6)
        for x in (12, 27, 31):
            c.map(x, 28 if x == 12 else 31, ['.r.', 'rkr', '.r.', '.g.', '.g.'], {'r': C('red', 3), 'k': INK, 'g': C(LEAF, 3)})
        foot = 25.5
    for k, x in enumerate(range(5, int(foot * 2 - 8), 9)):
        tuft(c, x, g, k + kind * 5)
    ink(c)
    return stand(c, foot, [1 if kind == 3 else 2, 1])


CROWN = ['a.a.a', 'aaaaa', '.....', 'aaaaa']


def ruin_arch():
    """It led somewhere. Half of it still does; a birch has taken the place of the other half."""
    c, yy, xx = canvas(70, 76)
    g, cx, half = 68, 34.5, 13
    crown, spring = 24, 38
    left, right = broken(c, 10, 21, ((10, 26),), g, 17), broken(c, 48, 59, ((48, 40), (54, 46)), g, 19)
    q = Cel(c.w, c.h); hole = walls.voussoirs(q, cx, half, crown, spring, g, 8, 5)
    ang = np.degrees(np.arctan2(spring - yy, xx - cx))
    kept = q.a & (yy < spring + 2) & (ang > 62 + 6 * np.sin(yy / 2.)) | (q.a & (yy >= spring) & (xx < cx))
    c.c = np.where(kept, q.c, c.c)
    walls.recode(c, S, S)
    for a in (c.c, c.glow):
        a[hole] = -1
    for m, x in ((left, 10), (right, 48)):                    # capitals
        carving(c, m, spring + 2)
    c.map(13, 54, CROWN, {'a': C(S, 1)}); c.map(14, 55, CROWN[:2], {'a': C(S, 5)}); c.map(13, 54, CROWN, {'a': C(S, 1)})
    whole = c.a.copy()
    crust(c, whole, 10, 30, 3, 6); crust(c, whole, 30, 42, 4, 9); crust(c, whole, 48, 59, 3, 8)
    ivy(c, [(12, 34, 3, 12), (11, 42, 2.8, 12), (12, 50, 2.6, 10), (11, 62, 3, 12), (24, 24, 2.6, 9), (57, 52, 2.6, 10), (58, 61, 3, 13)], 5)
    # the birch
    for y in range(18, 41):
        x = 53 + (y < 30) + (y < 23)
        c.dot(x, y, C(P, 5)); c.dot(x + 1, y, C(P, 3))
        if y % 5 == 0:
            c.dot(x, y, INK)
    c.line(54, 28, 49, 21, C(P, 3)); c.line(55, 27, 60, 22, C(P, 3))
    M.leafy(c, [(55, 13, 5, 34), (49, 18, 3.6, 18), (61, 19, 3.6, 18), (55, 20, 3.4, 14)], 12, (3, 4, 5, 6))
    lump(c, [(38, g), (38, 63), (42, 60), (46, 63), (46, g)], (41, 63), S, 3.4, seed=1)
    for k, x in enumerate((6, 14, 20, 37, 45, 56)):
        tuft(c, x, g, k)
    ink(c)
    return stand(c, 35, [3, 1], ('opening', 22, crown, 47, g))


def ruin_pillar(fallen=False):
    c, yy, xx = canvas(48, 60)
    g = 52
    flute = np.array([5, 4, 2, 5, 4, 2, 4, 3, 1, 2, 1, 1])
    if not fallen:                                            # it still holds up the sky
        m = (xx >= 10) & (xx <= 21) & (yy >= 12) & (yy <= g - 5) & (yy >= 12 + np.array([0, 0, 1, 1, 0, 2, 4, 4, 7, 7, 8, 8])[np.clip(xx - 10, 0, 11)])
        c.fill(m, S, flute[np.clip(xx - 10, 0, 11)]); c.shade(m & ((yy == 26) | (yy == 38)), -2); c.shade(m & ((yy == 27) | (yy == 39)), 1)
        for y, a, b in ((g - 5, 9, 22), (g - 2, 7, 24)):
            c.rect(a, y, b, y + 2, C(S, 3)); c.rect(a, y, b - 3, y, C(S, 5)); c.rect(a, y + 2, b, y + 2, C(S, 1))
        crust(c, m, 10, 21, 3, 2); ivy(c, [(20, 46, 3, 12), (17, 40, 2.4, 9), (13, 34, 2.4, 9), (11, 28, 2.2, 8), (14, 22, 2, 7)], 4)
        tuft(c, 5, g, 1); tuft(c, 20, g, 2)
        foot, cells = 16, [1, 1]
    else:                                                     # and the others lie as they fell, a drum behind the next
        for x, w, y in ((30, 10, g), (18, 11, g), (6, 10, g)):
            q = Cel(48, 60)
            m = (xx >= x + 4) & (xx <= x + w + 3) & (yy >= y - 13) & (yy <= y)
            q.fill(m, S, np.array([5, 4, 2, 5, 4, 2, 4, 3, 1, 3, 2, 1, 1, 1])[np.clip(yy - y + 13, 0, 13)])
            end = ellipse(60, 48, x + 4, y - 6.5, 3.6, 6.8)
            q.fill(end, S, 4); q.fill(end & ~move(end, 1, 1), S, 5); q.fill(ellipse(60, 48, x + 4, y - 6.5, 1, 1.8), S, 1)
            if x != 18:
                crust(q, q.a, x + 5, x + w + 3, 4, x)
            ink(q); c.put(q, 0, 0)
        for k, x in enumerate((3, 15, 27, 39)):
            tuft(c, x, g, k + 4)
        foot, cells = 24, [2, 1]
    ink(c)
    return stand(c, foot, cells)


SPIRAL = '''
..aaaaa..
.a.....a.
a..aaa..a
a.a...a.a
a.a.a.a.a
a.a.aaa.a
a..a...a.
.a..aaa..
..a......
...aaaaa.'''.split()


def standing_stone():
    """Older than the kingdom. The mark has never been carved: it was there."""
    c, yy, xx = canvas(32, 52)
    g = 46
    m = lump(c, [(6, g), (5, 30), (8, 14), (13, 6), (19, 8), (23, 20), (24, 36), (23, g)], (14, 24), S, 2.6)
    halo = ellipse(52, 32, 14, 23, 7.5, 8.5) & m
    c.glow = np.where(halo, C('blue', 0), c.glow)
    c.map(10, 19, SPIRAL, {'a': (C(W, 4), C('blue', 4))}); c.map(11, 20, SPIRAL, {'a': C(S, 1)}); c.map(10, 19, SPIRAL, {'a': (C(W, 4), C('blue', 3))})
    crust(c, m, 7, 18, 4, 3); ivy(c, [(21, 42, 2.6, 9)], 3)
    for k, x in enumerate((3, 10, 17, 22)):
        tuft(c, x, g, k + 2)
    ink(c)
    return stand(c, 14.5, [1, 1], flame=[14, 24])


# ------------------------------------------------------------------

def pieces():
    out = {draw.__name__: draw() for draw in (
        boat_1, boat_2, boat_3, ship, net_rack, fish_rack, lobster_pots, anchor, bollard, buoy, forge_stack, slag, brazier, weapon_rack, ballista, tent_mess,
        sledge, snowman, ice_block, cairn, ski_rack, fur_rack, milestone, shrine_road, campfire, logs_seat, kite_tree, scarecrow_reach, ruin_arch, standing_stone, stairs_rock, wreck_cart)}
    out.update(campfire_out=campfire(True), banner_red=banner('wine', 2), banner_grey=banner('slate', 2, True), ruin_pillar_1=ruin_pillar(), ruin_pillar_2=ruin_pillar(True))
    out.update({'ruin_wall_%d' % k: ruin_wall(k) for k in (1, 2, 3, 4)})
    out.update(mined())
    return out


if __name__ == '__main__':
    out = {**walls.pieces(), **ways.pieces(), **bridges.pieces(), **pieces()}
    print(len(out), 'pieces')
    pack('places', out, sys.argv[1] if len(sys.argv) > 1 else WORLD)
