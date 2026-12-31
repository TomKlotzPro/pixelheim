"""Inside the huts out in the wild country (assets/data/homes_wilds.json): the Post's four on its roads, one carpenter's work, each left as
its road leaves it, and the two on stilts in the marsh. Each room's shell, and what only that room has.

python -B indoors_wilds.py: draws them all again from nothing: indoors_wilds.png, _lit.png and .json."""
import rooms
from furniture import *
from furniture_lived import WOOL
from masonry import grid_of

POST = 'woad'                                                                 # the Post's blue, on whatever is the Post's in every hut
SEAL = ['pwwwwwwwp', 'wpwwwwwpw', 'wwpwrwpww', 'wwwrrrwww', 'wwwwrwwww']
SEAL_KEY = {'w': C('plaster', 4), 'p': C('plaster', 2), 'r': C('madder', 2)}


# ---- what the four huts share


def bare_hung(c, w, **facts):
    """On the wall, with no line round it (hang draws one): paint, a net, what is thinner than a line. The canvas is w cells and 6 px wide, 36 high."""
    return c, dict({'foot': [c.w // 2, 35], 'cells': [w, 0], 'hung': True}, **facts)


def glass(c, m, day, night, tone=0):
    """Panes on `m`: `day`, `night`, a ramp and a tone each; they shine at both hours."""
    c.fill(m, *day)
    c.glow = np.where(m, C(*night), c.glow)


def bunk(dye, stripe, seed, ramp='oak'):
    """The Post's bunk: its letter on the headboard, a trade blanket with the road's own colour woven in at both ends."""
    def bed():
        c, y1, x1 = bed_frame(10, 0, ramp)
        c.map(4, 6, SEAL, SEAL_KEY)
        pillow(c, 4, 13, x1 - 2, 18)
        c.rect(3, 19, x1 - 1, 20, C('plaster', 3)); c.rect(3, 20, x1 - 1, 20, C('ivory', 1))
        blanket(c, 3, 21, x1 - 1, y1 - 6, 'ivory', 2, seed, 3, (dye, stripe))
        footboard(c, y1, x1, ramp)
        return stand(c, 1, 2)
    return bed


def left_shelf(seed, fill):
    """Take one, leave one: the same blue shelf in every hut, never the same things."""
    c, rows = carcass(2, seed, POST)
    fill(c, *rows)
    c.rect(11, 0, 21, 5, C(POST, 0)); c.map(12, 1, SEAL[:4], SEAL_KEY)
    return stand(c, 2, 1)


def frieze(c, y):
    """The Post's band under the beam, in every hut: blue, with its white line."""
    c.rect(0, y, c.w - 1, y + 4, C(POST, 2)); c.rect(0, y, c.w - 1, y, C(POST, 1)); c.rect(0, y + 5, c.w - 1, y + 5, C(POST, 0)); c.rect(0, y + 3, c.w - 1, y + 3, C('plaster', 4))


# ---- the coast road: what the sea leaves half way up


def salt_wall(c):
    """Ship's planking, limed by whoever was kept in by the rain; tar to the knee, because the sea has long arms."""
    g, y = rng(31), 5
    c.rect(0, 5, c.w - 1, 29, C('linen', 4))
    for h in (6, 6, 5, 4):
        x = -int(g.integers(0, 40))
        while x < c.w:
            n = int(g.integers(38, 84)); t = 4 + (g.random() < .3)
            c.rect(x, y, x + n - 1, y + h - 2, C('linen', t)); c.rect(x, y, x + n - 1, y, C('linen', 5)); c.rect(x, y + h - 1, x + n - 1, y + h - 1, C('linen', 2))
            c.rect(x + n - 1, y, x + n - 1, y + h - 2, C('linen', 2))
            for a in (x + 2, x + n - 4):
                c.dot(a, y + 2, C('linen', 2))
            strokes(c, x + 1, y + 1, x + n - 2, y + h - 2, int(g.integers(9999)), 90, (8, 20), .3)
            x += n
        y += h
    frieze(c, 6)
    c.rect(0, 25, c.w - 1, 31, C('tar', 1)); c.rect(0, 25, c.w - 1, 25, C('tar', 3)); c.rect(0, 26, c.w - 1, 26, C('tar', 2)); c.rect(0, 31, c.w - 1, 31, C('tar', 0))
    strokes(c, 0, 27, c.w - 1, 30, 7, 40, (6, 15), .5)
    yy, xx = grid_of(c)
    rime = (yy > 28 - noise(c.h, c.w, 11, 5)[0] * 5) & (yy < 31) & (noise(c.h, c.w, 7, 6, 2) > .55)  # where it dried, white
    c.fill(rime, 'linen', 3)
    rooms.plate(c, 4, 'drift', 3)
    rooms.stud(c, 105, 5, 31, 61, 8, 'drift', 3)


def salt_floor(c, worn):
    """Boards the tide brought, no two from one ship; and the beach, which comes in under the door with everybody."""
    rooms.boards(c, 23, [('drift', 2), ('drift', 2), ('hide', 1), ('drift', 3), ('hide', 2)], (6, 9), (34, 84), worn, .2)
    yy, xx = grid_of(c)
    x0, y0 = 5.5 * 16, c.h + 3
    d = np.hypot((xx - x0) / 1.7, (yy - y0) * 1.25) + (noise(c.h, c.w, 9, 3) - .5) * 13
    for reach, t in ((27, 1), (24, 2), (15, 3)):
        c.fill(d < reach, 'sand', t)
    c.shade((d < 24) & (d > 15) & (yy % 8 == 7) & (noise(c.h, c.w, 6, 9) > .5), -1)
    for x, y in ((80, 84), (92, 77), (83, 70), (95, 90)):                     # who came in last, and in what boots
        c.map(x, y, ['.11', '111', '111', '.1.', '111'], {'1': C('sand', 1)})
    corner = (xx > c.w - 20 + noise(c.h, c.w, 7, 4)[:, :1] * 8) & (yy > c.h - 9 + (c.w - xx) * .3)
    c.fill(corner, 'sand', 2)


def salt_fire(c, cx, y, frame, size, tongues=BLAZE):
    """Driftwood burns the colour of the water it came out of."""
    yy, xx = grid_of(c)
    for ramp, t, k in (('water', 2, 1.0), ('water', 3, .82), ('water', 4, .62), ('flame', 3, .46), ('flame', 4, .24)):
        m = np.zeros((c.h, c.w), bool)
        for x, half, high, lean in tongues[frame % len(tongues)]:
            v = (y - yy) / (high * size * (.35 + .65 * k))
            m |= (v >= 0) & (v <= 1) & (np.abs(xx - cx - x * size - lean * np.clip(v, 0, 1) ** 2 * 1.4) <= half * size * k * np.clip(1 - v, 0, 1) ** .62 + (k > .5) * .2)
        glass(c, m, (ramp, t), (ramp, t))


def pipe(c, x, y0, y1, ramp=IRON, w=6, rings=()):
    """A stove's pipe, up through the ceiling: riveted lengths one in the other."""
    for i in range(w):
        c.rect(x + i, y0, x + i, y1, C(ramp, (3, 4, 3, 2, 2, 1, 1, 0)[i if w > 5 else i + 1]))
    for y in rings:
        c.rect(x - 1, y, x + w, y + 1, C(ramp, 3)); c.rect(x - 1, y, x + 2, y, C(ramp, 4)); c.rect(x - 1, y + 2, x + w, y + 2, C(ramp, 0))


def stove_salt(frame):
    """A ship's own stove, saved with the crew; the kettle is the Post's."""
    c, yy, xx, cx, y1 = piece(2, 1, 36)
    c.rect(1, y1 - 2, 32, y1, C(S, 2)); c.rect(1, y1 - 2, 32, y1 - 2, C(S, 4)); c.rect(1, y1, 32, y1, C(S, 1)); worn(c, 1, 32, y1 - 2, 5)   # a slab of ballast
    for x in (11, 22):
        c.rect(x, y1 - 2, x, y1, C(S, 1))
    for x in (7, 24):
        c.rect(x, y1 - 7, x + 1, y1 - 3, C(IRON, 3)); c.rect(x + 2, y1 - 7, x + 2, y1 - 3, C(IRON, 0)); c.rect(x - 1, y1 - 3, x + 2, y1 - 3, C(IRON, 2))
    pipe(c, 14, 5, 24, IRON, 6, (9, 17))
    ball(c, 16.5, 36, 12.4, 10.4, IRON, (4, 3, 2, 1))
    c.rect(7, 26, 26, 27, C(IRON, 1)); c.rect(4, 23, 29, 25, C(IRON, 2)); c.rect(4, 23, 29, 23, C(IRON, 4)); c.rect(4, 25, 29, 25, C(IRON, 0)); worn(c, 4, 29, 23, 9)
    c.rect(8, 45, 25, 46, C(IRON, 2)); c.rect(8, 45, 18, 45, C(IRON, 4))
    mouth = (np.abs(xx - 16.5) <= 7.6) & (yy <= 43) & (yy >= 30) & ~((yy < 33) & (np.hypot((xx - 16.5) / 8.2, (yy - 34) / 4.4) > 1))
    c.fill(grow(grow(mouth)), IRON, 3); c.fill(grow(mouth), IRON, 0); c.fill(grow(grow(mouth)) & ~grow(mouth) & (xx < 14), IRON, 4)
    c.fill(mouth, 'ink', 2)
    deep = mouth & (np.hypot((xx - 16.5) / 9, (yy - 43) / 10) < 1)
    glass(c, deep, ('pool', 1), ('pool', 1))
    coals(c, 11, 22, 41, 43, frame, 12)
    salt_fire(c, 16.5, 42, frame, .82)
    for x in (12, 16, 20):
        c.rect(x, 43, x + 1, 43, C(IRON, 3))
    c.map(27, 34, ['.98', '98.', '87.', '7..'], K)                           # its latch
    enamel = {**K, **key(woad='abcde')}
    lay(c, lambda n: n.map(1, 14, KETTLE, enamel)); c.map(5, 20, ['.e.', 'e..'], enamel)
    lay(c, lambda n: n.map(22, 17, ['.....3', '....3.', 'e33333', 'dccccb', 'dcccbb', '.cbbb.'], {**K, '3': C('hide', 4)}))                   # a pan of something with a spoon in it
    return c


def drift_heap():
    """Firewood that has been to sea. One piece was a stag's for a while."""
    c, yy, xx, cx, y1 = piece(2, 1, 3)
    for pts, r, t in (([(3, 9), (13, 5), (24, 8)], 1.4, 2), ([(28, 4), (25, 8), (27, 15)], 1.2, 2), ([(4, 12), (15, 9), (30, 11)], 2.0, 3), ([(9, 9), (7, 6), (4, 4)], 1.0, 3),
                      ([(5, 16), (17, 13), (29, 15)], 2.2, 4), ([(18, 12), (20, 7), (18, 4)], 1.1, 4), ([(20, 7), (24, 5)], .9, 4), ([(4, 14), (10, 13)], 1.2, 4)):
        lay(c, lambda n: rod(n, pts, r, 'drift', t))
    c.map(2, 16, ['.5', '54', '.4'], {'5': C('drift', 5), '4': C('drift', 3)}); c.rect(11, 14, 18, 14, C('drift', 5)); c.rect(17, 9, 24, 9, C('drift', 4))
    lay(c, lambda n: n.map(12, 14, ['.445.', '45434', '43.34', '45434', '.333.'], {q: C('hide', int(q)) for q in '345'}))                   # an end of rope
    return stand(c, 2, 1)


def net_floats():
    """A net hung up to dry some years ago; the glass balls hold what light there is."""
    c = Cel(38, 36)
    yy, xx = grid_of(c)
    cord = 9 + 3.2 * np.abs(np.sin((xx - 3) / 32 * np.pi * 2))
    foot = 20 + 6 * np.sin((xx + 4) / 38 * np.pi) + 2 * np.sin(xx / 3.1)
    m = (xx >= 3) & (xx <= 34) & (yy >= cord) & (yy <= foot)
    mesh = m & (((xx + yy) % 6 == 0) | ((xx - yy + 42) % 6 == 0))
    c.fill(mesh, 'hide', 1); c.fill(mesh & ((xx + yy) % 6 == 0) & ((xx - yy + 42) % 6 == 0), 'hide', 0)
    c.fill((xx >= 3) & (xx <= 34) & (np.abs(yy - cord) < .8), 'hide', 3); c.fill((xx >= 3) & (xx <= 34) & (np.abs(yy - cord - 1) < .5), 'hide', 1)
    for x in (3, 18, 34):
        c.map(x - 1, 7, ['.4.', '43.', '.1.'], {q: C(IRON, int(q)) for q in '134'})
    for x in (7, 11, 23, 28):                                                 # corks
        y = int(cord[0, x])
        lay(c, lambda n: n.map(x, y - 1, ['443', '332'], {q: C('hide', int(q)) for q in '234'}))
    for x, y, r, ramp in ((10, 21, 3.7, 'tide'), (20, 24, 4.3, 'reef'), (29, 19, 3.2, 'amber')):
        ball_ = Cel(c.w, c.h)
        ball(ball_, x, y, r, r, ramp, (5, 4, 3, 2)); ball_.map(int(x - r * .5), int(y - r * .6), ['pp', 'p.'], {'p': C('plaster', 5)}); ball_.c = np.where(ellipse(c.h, c.w, x + r * .3, y + r * .45, r * .4, r * .3), C(ramp, 4), ball_.c)
        ink(ball_); c.put(ball_, 0, 0)
        c.rect(int(x), int(y - r - 1), int(x), int(y - r), C('hide', 3))
    lay(c, lambda n: n.map(15, 13, ['..4..', '..43.', '44433', '.433.', '.3.32', '3...2'], {q: C('tile', int(q)) for q in '234'}), line=('drift', 0))
    return bare_hung(c, 2)


def window_port():
    """Out of the ship the stove came out of. It still looks for the horizon, and from here finds it."""
    c, yy, xx = canvas(34, 34)
    q = np.hypot(xx - 16.5, yy - 16.5)
    lit = (xx - 16.5) + (yy - 16.5)
    ring = q <= 12.2
    c.fill(ring, 'tarnish', 3); c.fill(ring & (lit < -6), 'tarnish', 5); c.fill(ring & (lit > 7), 'tarnish', 2); c.fill(ring & (np.abs(q - 9.6) < .7), 'tarnish', 1)
    for a in range(0, 360, 60):
        x, y = 16.5 + 11 * np.cos(np.radians(a + 30)), 16.5 + 11 * np.sin(np.radians(a + 30))
        c.dot(round(x), round(y), C('tarnish', 5)); c.dot(round(x), round(y) + 1, C('tarnish', 1))
    pane = q <= 8.8
    for m, day, night in ((pane, ('mist', 4), ('blue', 1)), (pane & (yy < 13), ('mist', 5), ('blue', 1)), (pane & (yy > 11) & (np.sin(xx / 2.6) + (yy - 13) * .9 < .2) & (xx < 20) & (yy < 15), ('mist', 5), ('blue', 1)),
                          (pane & (yy >= 19), ('tide', 3), ('blue', 0)), (pane & (yy == 19), ('tide', 4), ('blue', 2)), (pane & (yy > 21) & ((xx + yy * 3) % 7 < 3), ('tide', 4), ('blue', 1)), (pane & (q > 7.6), ('mist', 2), ('ink', 2))):
        glass(c, m, day, night)
    c.map(19, 15, ['.p.', 'pp.', 'pp3', '333'], {'p': (C('plaster', 5), C('blue', 2)), '3': (C('drift', 1), C('ink', 2))})
    c.map(11, 10, ['..w', '.w.', 'w..'], {'w': (C('mist', 5), C('blue', 3))})
    out, facts = hang(c, 2)
    return out, dict(facts, panes=[10, 10, 17, 17])


def oilskins():
    """Yellow, so as to be seen; still running on to the floor."""
    c, yy, xx = canvas(18, 34)
    c.rect(3, 6, 14, 7, C('drift', 2)); c.rect(3, 6, 14, 6, C('drift', 4))
    q = {**{q: C('amber', int(q)) for q in '1234'}, '0': C('gold', 0), 'g': C('gold', 1), 'k': C('drift', 0)}
    lay(c, lambda n: n.map(1, 13, ['.....3443.....', '...33444332...', '..3343443322..', '.334334432222.', '.34g3344322g2.', '334g334332g221', '334g334332g221', '334g334332g221', '334g334332g2g1', '33.g334332g2g.', '.k.g334332g0k.', '...3334332g...',
                                   '...33343322...', '..333343322g..', '..g3334332gg..'], q), line=('gold', 0))
    c.rect(9, 15, 9, 27, C('gold', 1)); c.dot(7, 18, C('gold', 0)); c.dot(7, 22, C('gold', 0)); c.dot(7, 26, C('gold', 0))
    lay(c, lambda n: n.map(3, 7, ['...344....', '..34433...', '..33332...', '.2222221..', '4433333322', '.1......1.'], q), line=('gold', 0))      # the hat that goes with it
    c.dot(4, 30, C('mist', 4)); c.dot(11, 31, C('mist', 4))
    return hang(c, 1)


def rope_mat():
    """Forty fathoms that had held long enough, coiled flat and sewn by somebody with a winter to get through."""
    c, yy, xx = canvas(68, 46)
    q = np.hypot((xx - 33.5) / 31, (yy - 22.5) / 20.5)
    a = np.arctan2((yy - 22.5) * 1.5, xx - 33.5)
    turn = q * 8.2 + a / (2 * np.pi)                                          # one spiral from the middle out
    m = q < 1
    c.fill(m, 'hide', 3); c.fill(m & (turn % 1 < .24), 'hide', 1); c.fill(m & (turn % 1 > .74), 'hide', 4)
    lay_ = (np.round(turn * 5 + a * 9 * np.maximum(1, np.floor(turn))) % 3 == 0) & (turn % 1 >= .24)
    c.fill(m & lay_, 'hide', 2)
    for k in (3, 6):                                                          # two turns dyed with what was left of the blue
        c.fill(m & (np.floor(turn) == k) & (turn % 1 >= .24), POST, 1); c.fill(m & (np.floor(turn) == k) & lay_, POST, 0); c.fill(m & (np.floor(turn) == k) & (turn % 1 > .74), POST, 2)
    c.fill(m & ~move(m, 0, -1), 'hide', 0)
    return c, {'foot': [34, 45], 'cells': [4, 2], 'flat': True}


def table_salt(frame):
    """A hatch cover on two kegs, a lantern that has been over the side twice, supper."""
    c, yy, xx, cx, y1 = piece(2, 2, 9)
    for x in (9, 25):
        drum(c, x, 27, y1, 5.4, 1.2, (30, 37), 'drift')
    c.shade((yy > 26) & (yy < 30), -1)
    top(c, 1, 11, 32, 25, 14, 3, 'drift', 3, (15, 20))
    for x in (1, 29):
        for y in (11, 23):
            c.rect(x, y, x + 3, y + 2, C(IRON, 3)); c.rect(x, y, x + 3, y, C(IRON, 4)); c.dot(x + 1, y + 1, C(IRON, 1))
    c.map(14, 26, ['4....4', '.4334.'], {q: C('hide', int(q)) for q in '34'})
    lay(c, lambda n: (n.rect(5, 15, 16, 22, C('ivory', 3)), n.rect(5, 15, 5, 22, C('ivory', 4)), n.rect(5, 22, 16, 22, C('ivory', 1)), n.map(7, 16, ['ttt.....', 'tttt....', 'tttt.w..', '.ttt..w.', '..tt...w'], {'t': C('tide', 4), 'w': C('madder', 2)})), line=('drift', 1))    # the coast, as far as here
    lay(c, lambda n: n.map(18, 19, ['.xyyx....', 'xyzyyxx.x', 'xyyyyxxxx', '.xxxww..x'], {**K, **key(slate='uvwxyz')}), line=('drift', 1)); c.dot(19, 20, INK)       # a herring
    lay(c, lambda n: n.map(26, 13, CUPS, K), line=('drift', 1))
    lay(c, lambda n: lantern(n, 16, 7, frame), line=('drift', 0))
    return c


def keg():
    """Nothing in it. That is why one may sit on it."""
    c, yy, xx, cx, y1 = piece(1, 1, 0)
    drum(c, 8.5, 5, y1, 5.4, 1.1, (8, 13), 'drift')
    lid = ellipse(c.h, c.w, 8.5, 5, 6, 2.6)
    c.fill(lid, 'canvas', 3); c.fill(lid & (xx > 10), 'canvas', 2); c.fill(lid & ~move(lid, 1, 1), 'canvas', 4); c.fill(~lid & move(lid, 0, 1), 'canvas', 1); c.rect(6, 5, 10, 5, C('canvas', 2))
    return stand(c, 1, 1)


def crab_pot(frame):
    """Willow and tarred string. The lodger came with it."""
    c, yy, xx, cx, y1 = piece(1, 1, 5, 1)
    dome = (np.hypot((xx - 9.5) / 8.2, (yy - y1) / 16.4) <= 1) & (yy <= y1)
    c.fill(dome, 'soil', 0)
    crab = {q: C('tile', int(q)) for q in '1234'}
    up = frame % 4 in (1, 2)
    c.map(5, y1 - 7 - up, ['32.....32', '2.......2'], crab); c.map(5, y1 - 5, ['3.44433.3', '.4443332.', '.3333322.', '2.2.2.2.2'], crab); c.dot(8, y1 - 6, C('tile', 3)); c.dot(11, y1 - 6, C('tile', 3))
    for x in range(2, 18, 3):                                                 # its ribs, bent over to the ring at the top
        for y in range(y1 - 16, y1 + 1):
            a = 9.5 + (x - 9.5) * np.sqrt(np.clip(1 - ((y1 - y) / 16.4) ** 2, 0, 1))
            c.dot(round(a), y, C('hide', 3 if x < 12 else 2))
    for y in (y1 - 13, y1 - 9, y1 - 2, y1):
        row = dome & (yy == y)
        c.fill(row, 'hide', 4); c.fill(row & (xx % 3 == 1), 'hide', 2)
    c.rect(6, y1 - 17, 13, y1 - 16, C('hide', 4)); c.rect(6, y1 - 15, 13, y1 - 15, C('hide', 1)); c.map(12, y1 - 18, ['.34.', '3..3', '...3'], {q: C('drift', int(q)) for q in '34'})
    return c


def salt_cask():
    """What the road was built for."""
    c, yy, xx, cx, y1 = piece(1, 1, 6)
    drum(c, 8.5, 9, y1, 6, 1.3, (12, 19), 'drift')
    rim = ellipse(c.h, c.w, 8.5, 9, 6.6, 3)
    c.fill(rim, 'drift', 4); c.fill(ellipse(c.h, c.w, 8.5, 9.2, 5.4, 2.2), 'drift', 1)
    heap = poly(c.h, c.w, [(4, 9), (7, 5), (9, 4), (12, 7), (14, 10), (8, 11)])
    c.fill(heap, 'snow', 4); c.fill(heap & (xx > 9), 'snow', 3); c.fill(heap & (xx < 8) & (yy < 8), 'snow', 5)
    lay(c, lambda n: (rod(n, [(10, 7), (15, 1)], .8, 'hide', 4)), line=('drift', 1))
    return stand(c, 1, 1)


def post_marks(frame):
    """What is left of a mast, stood up again: whoever takes the coast road cuts a mark in it, and somebody has to keep a light on it."""
    c, yy, xx, cx, y1 = piece(1, 1, 36, 8)
    for i, t in enumerate((4, 4, 3, 3, 3, 2, 2, 1, 1)):
        c.rect(cx - 5 + i, 7 + (i < 2) + (i > 6), cx - 5 + i, y1 - (i in (0, 8)), C('drift', t))
    strokes(c, cx - 4, 9, cx + 2, y1 - 1, 9, 26, (4, 6), .4)
    c.rect(cx - 4, 7, cx + 2, 8, C('drift', 5)); c.rect(cx - 2, 7, cx + 1, 7, C('drift', 2))
    for y in (y1 - 9, y1 - 7, y1 - 5):                                       # a turn of rope, for the look of it
        c.rect(cx - 5, y, cx + 3, y, C('hide', 4)); c.rect(cx - 5, y + 1, cx + 3, y + 1, C('hide', 2)); c.dot(cx - 5, y, C('hide', 3)); c.rect(cx + 2, y, cx + 3, y + 1, C('hide', 1))
    dark = {'d': C('drift', 0), 'w': C('drift', 5)}
    for x, y, rows in ((-3, 11, ['d.d', '.d.']), (0, 13, ['d', 'd', 'd']), (-4, 16, ['.d..d', 'dddd.', '.d..d']), (-3, 21, ['ddd', '.d.', 'd.d']), (1, 21, ['d', 'd']), (-4, 26, ['..d..', '.dd..', 'ddddd', '.ddd.']), (-3, 32, ['d.d.d', 'd.d.d']), (-4, 36, ['.dd', 'd..', '.dd'])):
        c.map(cx + x, y, rows, dark)
    c.rect(cx - 11, 13, cx - 5, 13, C(IRON, 4)); c.rect(cx - 10, 14, cx - 6, 14, C(IRON, 1)); c.rect(cx - 7, 15, cx - 6, 15, C(IRON, 2)); c.dot(cx - 6, 16, C(IRON, 2))
    lay(c, lambda n: lantern(n, cx - 13, 14, frame))
    return c


def salt_left(c, a, b, d):
    c.map(4, a - 4, ['4.....4', '.33433.', '4343433', '.32223.', '3.2.2.3'], {q: C('hide', int(q)) for q in '234'})   # a crab's, one size smaller than the crab
    c.map(14, a - 4, ['.yyyyyyy..', 'yzpzpyyxhh', 'yphhhpyxhg', '.xxxxxxx..'], {**K, 'p': C('plaster', 4), 'h': C('hide', 4), 'g': C('hide', 2)}); c.rect(25, a - 3, 28, a, C('ivory', 2)); c.rect(25, a - 3, 25, a, C('ivory', 4)); c.dot(26, a - 4, INK)
    lay(c, lambda n: n.map(5, b - 6, ['.WWW.', '.VVV.', '.XWWW', 'WXWWV', 'WWWWV', '.WWV.', '.WVV.'], K), line=(POST, 0)); jar(c, 13, b, 'moss', 2, 6, 7); books(c, 21, b, (4, 3), 12, 8)
    c.map(5, d - 5, ['.44443.', '4433332', '4333322', '4333222', '.32221.'], {q: C('hide', int(q)) for q in '1234'}); c.map(14, d - 4, ['.xxyx.', 'xyzyxw', 'xyyxwv', '.wwvv.'], {**K, **key(tide='uvwxyz')}); lying(c, 21, d, (6, 5), 5)


def salt():
    beds = bunk('tide', 3, 5)
    fires, tables, pots, posts = ([f(i) for i in range(n)] for f, n in ((stove_salt, 6), (table_salt, 4), (crab_pot, 4), (post_marks, 4)))
    return {'stove_salt': stand(fires, 2, 1, flame=[16, 38], burns='hearth', steam=[13, 16]), 'table_salt': stand(tables, 2, 2, flame=[19, 13]), 'crab_pot': stand(pots, 1, 1, fps=2), 'post_marks': stand(posts, 1, 1, flame=[6, 20]),
            'bed_salt': beds(), 'covers_salt': bedclothes(beds, 5, 16, 21, 36, ('plaster', 3)), 'shelf_left_salt': left_shelf(3, salt_left),
            **{f.__name__: f() for f in (drift_heap, net_floats, window_port, oilskins, rope_mat, keg, salt_cask)}}


# ---- the pit road: white walls, and everybody who came off the shift


def black_wall(c):
    """Whitewashed every spring by the first shift, and thoroughly used by all the others."""
    rooms.lime(c, 5, 31, 12, 3, .5, 1)
    yy, xx = grid_of(c)
    climb = noise(c.h, c.w, 13, 6)
    c.shade((yy > 24 - climb * 6) & (yy < 31), -1); c.shade((yy > 30 - climb * 7) & (yy < 31), -1)
    c.shade((np.abs(xx - 88) < 25 - (yy - 5) * .8 + climb * 6) & (yy > 5) & (yy < 24), -1)   # over the stove
    frieze(c, 6)
    rooms.skirting(c, 'cocoa', 1); rooms.plate(c, 9, 'cocoa', 2)
    rooms.stud(c, 2, 5, 31, 21, 0, 'cocoa', 2); rooms.stud(c, c.w - 9, 5, 31, 22, 0, 'cocoa', 2)


def black_floor(c, worn):
    """Sleepers off the old line, tarred; its last eleven yards of rail are still in use."""
    rooms.boards(c, 71, [('cinder', 2), ('cinder', 2), ('cinder', 1), ('cinder', 2), ('cocoa', 1), ('cinder', 1), ('cinder', 2)], (9, 12), (30, 58), worn, .05)
    yy, xx = grid_of(c)
    for x in range(90, c.w, 15):
        c.rect(x, 30, x + 6, 52, C('cocoa', 2)); c.rect(x, 30, x + 6, 30, C('cocoa', 3)); c.rect(x, 52, x + 6, 53, C('cocoa', 0)); c.rect(x + 6, 31, x + 6, 52, C('cocoa', 1))
        strokes(c, x, 32, x + 5, 51, x, 24, (4, 6), .3)
    for y in (35, 46):
        c.rect(88, y, c.w - 1, y, C(IRON, 5 if y == 35 else 4)); c.rect(88, y + 1, c.w - 1, y + 1, C(IRON, 3)); c.rect(88, y + 2, c.w - 1, y + 2, C(IRON, 1)); c.rect(88, y + 3, c.w - 1, y + 3, C('cocoa', 0))
    c.rect(83, 32, 89, 50, C('cocoa', 3)); c.rect(83, 32, 83, 50, C('cocoa', 4)); c.rect(89, 33, 89, 50, C('cocoa', 1)); c.rect(83, 51, 89, 52, C('cocoa', 0)); c.rect(83, 38, 89, 39, C(IRON, 2)); c.rect(83, 45, 89, 46, C(IRON, 2))   # the end of the line
    dust = (noise(c.h, c.w, 8, 12) > .68) & (np.hypot((xx - 136) / 46, (yy - 46) / 17) < 1.1)
    c.fill(dust & (c.c // 8 != C(IRON, 0) // 8), 'char', 1)
    for x, y in ((139, 57), (144, 60), (132, 59), (112, 57), (104, 31), (78, 40), (72, 26)):
        c.map(x, y, ['.4.', '210', '.0.'], {q: C('char', int(q)) for q in '0124'})
    for x, y in ((133, 86), (124, 79), (134, 71), (125, 64)):                 # somebody came in and did not wipe them
        c.map(x, y, ['.11', '111', '111', '.1.', '111'], {'1': C('char', 1)})


def stove_boiler(frame):
    """It drove the lift until it was asked to slow down. Now it does soup."""
    c, yy, xx, cx, y1 = piece(2, 1, 36)
    c.rect(2, y1 - 2, 31, y1, C(S, 2)); c.rect(2, y1 - 2, 31, y1 - 2, C(S, 4)); c.rect(2, y1, 31, y1, C(S, 1)); c.rect(12, y1 - 2, 12, y1, C(S, 1)); c.rect(23, y1 - 2, 23, y1, C(S, 1))
    pipe(c, 14, 5, 18, IRON, 6, (9,))
    r = np.clip(np.abs(xx - 16.5) / 11.8, 0, 1)
    body = (np.abs(xx - 16.5) <= 11.8) & (yy <= y1 - 3) & (yy >= 25 - 8.5 * np.sqrt(1 - r * r))
    tones = np.array([2, 3, 4, 5, 4, 4, 3, 3, 3, 2, 2, 2, 2, 2, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0])
    c.fill(body, 'copper', tones[np.clip(xx - 5, 0, 23)])
    c.fill(body & (yy < 20) & (xx < 17) & (xx > 9), 'copper', 4)
    for y in (25, 33, y1 - 5):                                                # bands of iron, a rivet every hand
        c.rect(5, y, 28, y + 2, C(IRON, 2)); c.rect(5, y, 21, y, C(IRON, 4)); c.rect(5, y + 2, 28, y + 2, C(IRON, 0)); c.rect(26, y, 28, y + 1, C(IRON, 1))
        for x in range(7, 28, 4):
            c.dot(x, y + 1, C(IRON, 5 if x < 17 else 3))
    dial = ellipse(c.h, c.w, 10.5, 29.5, 3.6, 3.6)
    c.fill(dial, 'gilt', 2); c.fill(ellipse(c.h, c.w, 10.5, 29.5, 2.7, 2.7), 'plaster', 4)
    c.line(10, 30, *((12, 28), (12, 29), (12, 28), (11, 27), (12, 28), (12, 29))[frame % 6], C('madder', 2)); c.dot(10, 30, INK)
    lay(c, lambda n: n.map(20, 27, ['.434.', '4...3', '3.d.2', '3...2', '.222.'], {**{q: C('madder', int(q) - 1) for q in '234'}, 'd': C(IRON, 4)}))                   # the wheel that must not be turned
    c.map(7, 10, ['.99.', '9887', '9887', '7776', '.87.', '.87.', '9887', '.87.'], K)                                                      # her whistle
    mouth = (np.abs(xx - 16.5) <= 7) & (yy <= y1 - 6) & (yy >= y1 - 16) & ~((yy < y1 - 13) & (np.hypot((xx - 16.5) / 7.6, (yy - y1 + 13) / 3.4) > 1))
    c.fill(grow(grow(mouth)), IRON, 2); c.fill(grow(mouth), IRON, 0); c.fill(mouth, 'soot', 0)
    glass(c, mouth & (np.hypot((xx - 16.5) / 8, (yy - y1 + 6) / 9) < 1), ('ember', 0), ('ember', 0))
    coals(c, 11, 22, y1 - 9, y1 - 6, frame, 15)
    fire(c, 16.5, y1 - 8, frame, .62)
    lay(c, lambda n: (n.rect(2, y1 - 16, 7, y1 - 6, C(IRON, 3)), n.rect(2, y1 - 16, 2, y1 - 6, C(IRON, 5)), n.rect(2, y1 - 6, 7, y1 - 6, C(IRON, 1)), n.dot(4, y1 - 14, C(IRON, 5)), n.dot(4, y1 - 8, C(IRON, 5)), n.rect(5, y1 - 12, 5, y1 - 10, C('gilt', 2))))   # its door, wide open
    return c


HAND = {'big': ['..1.1...', '1.1.1.1.', '1.1.1.1.', '1.1.1.1.', '1111111.', '.111111.', '.1111111', '.111111.', '..1111..'], 'mid': ['.1.1..', '.1.1.1', '11.1.1', '111111', '.11111', '.11111', '..111.'],
        'boy': ['.1.1.', '11.11', '11111', '.1111', '.111.'], 'small': ['1.1.', '1111', '.111', '.11.']}


def hands_wall():
    """Where the shift leans while it takes its boots off. One hand has been coming here since it was small."""
    c = Cel(38, 36)
    for x, y, who, t, ramp in ((2, 9, 'big', 2, 'cinder'), (12, 13, 'mid', 3, 'cinder'), (4, 20, 'mid', 1, 'char'), (19, 10, 'big', 1, 'char'), (13, 22, 'big', 2, 'char'),
                               (22, 26, 'small', 4, 'cinder'), (25, 22, 'boy', 3, 'cinder'), (28, 17, 'boy', 2, 'cinder'), (31, 11, 'mid', 1, 'char')):
        rows = HAND[who]
        c.map(x, y, rows, {'1': C(ramp, t)}); c.dot(x + 2, y + len(rows) // 2 + 1, C(ramp, t + 1))
    c.rect(14, 30, 15, 31, C('cinder', 3)); c.rect(20, 18, 20, 20, C('cinder', 2))                                                          # it ran
    return bare_hung(c, 2)


def helmets(frame):
    """A helmet that is alight is going down. One that isn't is home."""
    c = Cel(26, 34)
    rack(c, 2, 23, 8)
    q = {**{q: C('hide', int(q)) for q in '01234'}, 'd': C('gilt', 2), 'e': C('gilt', 3), 'p': C('soot', 1)}
    for x, on in ((2, True), (13, False)):
        lay(c, lambda n: n.map(x, 12, ['...344..', '..34433.', '.3444332', '.343dd32', '.33dppe1', '4333dd21', '.2222211', '.4....1.', '.4....1.', '..4..1..'], q), line=('cocoa', 0))
        if on:
            c.map(x + 3, 15, ['.aa.', 'abba', '.aa.'], {'a': (C('gilt', 3), C('flame', 2 + (frame % 4 == 1))), 'b': (C('flame', 4), C('flame', 4))})
    return c


def window_soot():
    """Four panes. One has been wiped, with a sleeve, by somebody who wanted to know."""
    c, yy, xx = canvas(24, 34)
    c.rect(2, 6, 21, 28, C(IRON, 2)); c.rect(2, 6, 21, 6, C(IRON, 4)); c.rect(2, 6, 2, 28, C(IRON, 4)); c.rect(2, 28, 21, 28, C(IRON, 0))
    grime = noise(34, 24, 6, 8)
    for x in (4, 13):
        for y in (8, 18):
            pane = (xx >= x) & (xx <= x + 6) & (yy >= y) & (yy <= y + 8)
            glass(c, pane, ('cinder', 4), ('char', 1)); glass(c, pane & (grime > .5), ('cinder', 3), ('char', 0)); glass(c, pane & (yy > y + 5), ('cinder', 3), ('char', 0))
    wiped = (np.hypot((xx - 16) / 4.4, (yy - 12) / 4.8) < 1) & (xx >= 13) & (xx <= 19) & (yy >= 8) & (yy <= 16)
    for m, day, night in ((wiped, ('mist', 4), ('blue', 1)), (wiped & (yy < 11), ('mist', 5), ('blue', 1)), (wiped & (yy > 13), ('mist', 3), ('blue', 0))):
        glass(c, m, day, night)
    c.map(14, 13, ['..3..', '.333.', '33333'], {'3': (C('slate', 2), C('ink', 2))}); c.map(17, 10, ['p'], {'p': (C('plaster', 5), C('gilt', 3))})
    c.rect(1, 29, 22, 30, C('cocoa', 3)); c.rect(1, 29, 22, 29, C('cocoa', 4)); c.rect(5, 28, 8, 28, C('char', 2))
    out, facts = hang(c, 1)
    return out, dict(facts, panes=[15, 10, 7, 9])


def table_drum(frame):
    """A drum the lift's cable came on. Dominoes, cut out of coal and out of bone; the double six went home in a pocket."""
    c, yy, xx, cx, y1 = piece(2, 2, 9)
    ball(c, 16.5, y1 - 6, 13.5, 5.6, 'timber', (3, 2, 2, 1)); c.fill(ellipse(c.h, c.w, 16.5, y1 - 7.5, 13, 5), 'timber', 2); c.fill(ellipse(c.h, c.w, 16.5, y1 - 9, 10, 4), 'timber', 0)
    for x in range(9, 25, 4):
        c.rect(x, 20, x + 3, y1 - 8, C('timber', 3 if x < 14 else 2 if x < 20 else 1)); c.rect(x + 3, 20, x + 3, y1 - 8, C('timber', 0))
    c.shade((yy < 28) & (yy > 18), -1)
    lid = ellipse(c.h, c.w, 16.5, 14.5, 15.4, 7.6)
    c.fill(move(lid, 0, 3), 'timber', 0); c.fill(move(lid, 0, 2), 'timber', 1); c.fill(lid, 'timber', 3)
    for y in (10, 14, 18):
        c.fill(lid & (yy == y), 'timber', 2)
    c.fill(lid & ~move(lid, 1, 1), 'timber', 5); c.fill(ellipse(c.h, c.w, 16.5, 14.5, 3, 1.8), 'timber', 1); c.fill(ellipse(c.h, c.w, 16.5, 15, 1.8, 1), 'soot', 0)
    for a in (35, 145, 215, 325):
        c.dot(round(16.5 + 12 * np.cos(np.radians(a))), round(14.5 + 5.6 * np.sin(np.radians(a))), C(IRON, 4))
    bone = {'i': C('ivory', 4), 'h': C('ivory', 3), 'k': INK, 'c': C('char', 1), 'w': C('plaster', 4)}
    for x, y, rows in ((5, 14, ['iih', 'kik']), (8, 16, ['ccc', 'wcw']), (11, 18, ['iih', 'iki']), (15, 18, ['ccc', 'cwc']), (19, 17, ['iih', 'kih']), (22, 15, ['ccc', 'cwc'])):
        lay(c, lambda n: n.map(x, y, rows, bone), line=('timber', 1))
    lay(c, lambda n: n.map(24, 9, ['dccb', 'dccb', 'cbba'], K), line=('timber', 1)); c.rect(25, 9, 26, 9, C('char', 0))
    lay(c, lambda n: n.map(8, 9, ['iih', 'kik'], bone), line=('timber', 1)); lay(c, lambda n: n.map(12, 8, ['ih', 'ki'], bone), line=('timber', 1))
    glow = [('-', '~'), ('~', '-'), ('-', '+'), ('~', '~')][frame % 4]
    lay(c, lambda n: n.map(16, 2, ['..dc..', '.d..c.', '.9887.', '.dccb.', '.p-*q.'.replace('-', glow[0]), '.p+-q.'.replace('-', glow[1]), '.dccb.', '988877', '877766'], K), line=('timber', 0))
    return c


def coal_tub():
    """Full every morning. The rails go out under the wall."""
    c, yy, xx, cx, y1 = piece(2, 1, 11, 1)
    heap = (yy >= 9 - 5.4 * np.sqrt(np.clip(1 - ((xx - 17.5) / 15) ** 2, 0, 1)) + noise(c.h, c.w, 4, 3) * 3) & (yy < 13) & (np.abs(xx - 17.5) < 15)
    c.fill(heap, 'char', 1)
    for x, y in ((8, 7), (13, 5), (18, 4), (23, 6), (27, 8), (11, 9), (16, 8), (21, 9), (5, 9), (25, 10), (30, 10), (14, 11)):
        c.map(x, y, ['.55', '432', '321'], {q: C('char', int(q)) for q in '12345'})
    side = (yy >= 11) & (yy <= y1 - 4) & (xx >= 2 + (yy - 11) * .28) & (xx <= 33 - (yy - 11) * .28)
    c.fill(side, 'rust', 2); c.fill(side & (yy < 13), 'rust', 4); c.fill(side & (yy == 13), 'rust', 0); c.fill(side & (yy > y1 - 7), 'rust', 1); c.fill(side & (xx > 27), 'rust', 1)
    c.fill(side & (noise(c.h, c.w, 5, 7) > .62) & (yy > 13), 'rust', 3)
    for x in (4, 17, 30):
        c.rect(x, 13, x + 1, y1 - 5, C(IRON, 2)); c.rect(x, 13, x, y1 - 5, C(IRON, 4)); c.dot(x, 15, C(IRON, 5)); c.dot(x, y1 - 7, C(IRON, 5))
    c.rect(9, 17, 13, 17, C('plaster', 3)); c.rect(9, 19, 12, 19, C('plaster', 3)); c.rect(21, 17, 21, 20, C('plaster', 3)); c.rect(23, 17, 23, 20, C('plaster', 3)); c.rect(25, 17, 25, 20, C('plaster', 3))            # whose it is, in chalk
    for x in (8, 26):
        w = ellipse(c.h, c.w, x + .5, y1 - 4, 4.2, 4.2)
        c.fill(w, IRON, 2); c.fill(w & ~move(w, 1, 1), IRON, 4); c.fill(ellipse(c.h, c.w, x + .5, y1 - 4, 2.6, 2.6), IRON, 0); c.fill(ellipse(c.h, c.w, x + .5, y1 - 4, 1.4, 1.4), IRON, 4)
    return stand(c, 2, 1)


def cage_canary(frame):
    """Eleven years underground, and a pension of seed."""
    c, yy, xx, cx, y1 = piece(1, 1, 26)
    c.rect(4, y1 - 1, 13, y1, C(IRON, 2)); c.rect(4, y1 - 1, 13, y1 - 1, C(IRON, 4)); c.rect(8, 27, 9, y1 - 2, C(IRON, 2)); c.rect(8, 27, 8, y1 - 2, C(IRON, 4))
    dome = (np.abs(xx - 8.5) <= 6.6) & (yy >= 14 - 8 * np.sqrt(np.clip(1 - ((xx - 8.5) / 6.8) ** 2, 0, 1))) & (yy <= 24)
    c.fill(dome, 'slate', 1); c.fill(dome & (yy < 12), 'slate', 0)
    c.rect(3, 19, 14, 19, C('timber', 3))
    x, y, look = [(4, 16, 0), (4, 16, 0), (4, 16, 1), (4, 16, 0), (8, 15, 1), (9, 16, 1), (9, 16, 1), (9, 16, 0)][frame % 8]
    bird = ['.433', '6433', '.332', '..12'] if not look else ['334.', '3346', '233.', '21..']
    c.map(x, y - 1, bird, {**{q: C('gold', int(q)) for q in '1234'}, '6': C('tile', 3)}); c.dot(x + (2 if look else 1), y - 1, INK)
    for a in range(2, 16, 3):
        top_ = int(np.ceil(14 - 8 * np.sqrt(max(0, 1 - ((a - 8.5) / 6.8) ** 2))))
        c.rect(a, top_, a, 24, C(IRON, 5 if a < 7 else 4 if a < 11 else 3))
    c.fill(dome & ~move(dome, 0, 1), IRON, 5); c.rect(2, 13, 15, 13, C(IRON, 4)); c.rect(1, 24, 16, 26, C('timber', 3)); c.rect(1, 24, 16, 24, C('timber', 5)); c.rect(1, 26, 16, 26, C('timber', 1))
    c.map(7, 2, ['.44.', '4..3', '.44.'], {q: C(IRON, int(q) + 1) for q in '34'}); c.rect(8, 5, 9, 5, C(IRON, 3)); c.rect(12, 22, 13, 23, C('plaster', 4))
    return c


def washstand():
    """Enamel, once white. The soap has gone over to the other side."""
    c, yy, xx, cx, y1 = piece(1, 1, 12, 1)
    for x in (3, 15):
        leg(c, x, 17, y1, 2, 'timber', 2)
    c.rect(4, y1 - 5, 15, y1 - 4, C('timber', 2)); c.rect(4, y1 - 5, 15, y1 - 5, C('timber', 3)); top(c, 1, 13, 18, 17, 21, 2, 'timber', 3)
    bowl_ = ellipse(c.h, c.w, 9.5, 12, 7.2, 3.6)
    c.fill(move(bowl_, 0, 2), 'plaster', 2); c.fill(move(bowl_, 0, 1), 'plaster', 3); c.fill(bowl_, 'plaster', 5); c.fill(bowl_ & ~move(bowl_, 0, -1) & (yy > 12), POST, 2)
    c.fill(ellipse(c.h, c.w, 9.5, 12, 5.7, 2.4), 'char', 1); c.rect(6, 11, 9, 11, C('char', 3)); c.dot(12, 13, C('char', 3))
    lay(c, lambda n: n.map(13, 5, ['.443.', '4334k', '.33.k', '.433k', '4333.', '4332.', '.322.'], {**{q: C('plaster', int(q)) for q in '234'}, 'k': C(POST, 2)}))
    lay(c, lambda n: n.map(2, 14, ['3221', '2211'], {q: C('char', int(q)) for q in '123'}), line=('timber', 1))                               # that is the soap
    lay(c, lambda n: n.map(6, 18, ['4444433', '4444433', '4442433', '4222233', '4212143', '.21212.', '.1...1.'], {**{q: C('plaster', int(q)) for q in '34'}, '2': C('cinder', 3), '1': C('char', 2)}), line=('timber', 0))
    return stand(c, 1, 1)


def black_left(c, a, b, d):
    coal = {q: C('char', int(q)) for q in '12345'}
    lay(c, lambda n: n.map(5, a - 4, ['..553.', '.54432', '543321', '332211', '.2111.'], coal), line=(POST, 0)); c.map(13, a - 5, ['.dc.', 'd..c', '9887', 'p-+q', '9887', '8776'], {**K, '-': C('ivory', 2), '+': C('ivory', 3)})
    c.map(20, a - 4, ['.4433332.', '433443321', '43433.221', '4333.2221', '.33222211'], {q: C('hide', int(q)) for q in '1234'}); c.rect(24, a - 2, 25, a - 1, C('char', 1))
    c.map(5, b - 6, ['..44..', '.4443.', '443433', '434343', '443433', '.3432.', '.2222.'], {q: C('slate', int(q)) for q in '234'}); c.line(7, b, 8, b - 5, C('moss', 3)); c.map(6, b - 4, ['1.1.', '.11.', '1.1.'], {'1': C('moss', 2)})   # a fern that was here before the hill
    jar(c, 14, b, 'gold', 2, 5, 6); c.map(21, b - 5, ['.VV.....', 'WWWVV...', 'XWVVUWWV', 'WVVVUVVU', '.VVU.UU.'], K)
    lying(c, 5, d, (7, 5), 9); c.map(16, d - 5, ['.dccb.', 'dcccbb', 'cddcbb', 'cccbba', '.bbba.'], K); c.map(24, d - 4, ['.43.', '4332', '3321', '.21.'], {q: C('tile', int(q)) for q in '1234'}); c.dot(25, d - 5, C('moss', 2))


def black():
    def beds():
        c, facts = bunk('rust', 2, 8)()
        c.map(7, 17, ['.1121.', '112211', '.1221.'], {'1': C('cinder', 4), '2': C('cinder', 2)})                                             # a head, in negative
        return c, facts
    fires, lamps, tables, cages = ([f(i) for i in range(n)] for f, n in ((stove_boiler, 6), (helmets, 4), (table_drum, 4), (cage_canary, 8)))
    return {'stove_boiler': stand(fires, 2, 1, flame=[16, 42], burns='hearth', steam=[8, 9]), 'helmets': hang(lamps, 1, flame=[6, 16]), 'table_drum': stand(tables, 2, 2, flame=[18, 7]), 'cage_canary': stand(cages, 1, 1, fps=2),
            'bed_black': beds(), 'covers_black': bedclothes(beds, 5, 16, 21, 36, ('plaster', 3)), 'shelf_left_black': left_shelf(4, black_left),
            **{f.__name__: f() for f in (hands_wall, window_soot, coal_tub, washstand)}}


LOOKS = {  # its wall, its floor, what the other walls' tops are made of
    'hut_salt': (salt_wall, salt_floor, 'drift'),
    'hut_black': (black_wall, black_floor, 'cocoa'),
}
SHELLS = {  # look, the room's cells, its fires (px from the inner wall's left end), the cells feet go to, its door's column
    'hut_salt': ('hut_salt', 15, 10, [84], [(6, 3), (3, 4), (10, 4)], 7),
    'hut_black': ('hut_black', 15, 10, [88], [(6, 4), (3, 5), (9, 5)], 10),
}


def everything():
    rooms.LOOKS.update(LOOKS)
    rooms.SHELLS.update(SHELLS)
    return {**{name: rooms.shell(name) for name in SHELLS}, **salt(), **black()}


if __name__ == '__main__':
    pack('indoors_wilds', everything())
