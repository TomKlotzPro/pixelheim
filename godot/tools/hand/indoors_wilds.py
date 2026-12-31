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


def bunk(dye, stripe, seed, ramp='oak', cloth=('ivory', 2)):
    """The Post's bunk: its letter on the headboard, a trade blanket with the road's own colour woven in at both ends."""
    def bed():
        c, y1, x1 = bed_frame(10, 0, ramp)
        c.map(4, 6, SEAL, SEAL_KEY)
        pillow(c, 4, 13, x1 - 2, 18)
        c.rect(3, 19, x1 - 1, 20, C('plaster', 3)); c.rect(3, 20, x1 - 1, 20, C('ivory', 1))
        blanket(c, 3, 21, x1 - 1, y1 - 6, *cloth, seed, 3, (dye, stripe))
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


# ---- the garrison's road: everything in line, and one slipper


def grey_wall(c):
    """The hold's own stone, painted to the belt in the regiment's red. Above that, nobody could agree."""
    rooms.stones(c, 5, 31, 44, 3, 7, (11, 20), 0)
    yy, xx = grid_of(c)
    paint = (yy >= 20) & (yy <= 31) & (c.c % 8 > 0)
    c.c = np.where(paint, C('wine', 0) + np.clip(c.c % 8 - 1, 1, 3), c.c)
    c.c = np.where((yy >= 20) & (yy <= 31) & ~paint, C('wine', 0), c.c)
    gone = paint & (noise(c.h, c.w, 9, 14) > .74) & (yy > 23)                 # where the bench and the scabbards rub
    c.c = np.where(gone, C(S, 2), c.c)
    c.rect(0, 19, c.w - 1, 19, C('ivory', 3)); c.rect(0, 20, c.w - 1, 20, C('wine', 0))
    frieze(c, 6)
    c.shade((np.abs(xx - 90) < 30 - (yy - 5) * .5) & (yy > 11) & (yy < 18) & (noise(c.h, c.w, 9, 2) > .35), -1)
    c.rect(0, 31, c.w - 1, 31, C('soot', 1)); rooms.plate(c, 14, 'timber', 1)
    for x in (58, 134):                                                       # what holds the beam: a stone, not a post
        c.rect(x, 5, x + 7, 8, C(S, 4)); c.rect(x, 5, x + 7, 5, C(S, 5)); c.rect(x + 1, 9, x + 6, 10, C(S, 3)); c.rect(x + 2, 11, x + 5, 11, C(S, 2)); c.rect(x + 7, 6, x + 7, 8, C(S, 2)); c.rect(x, 9, x, 9, C(S, 1)); c.rect(x + 7, 9, x + 7, 9, C(S, 1))


def grey_floor(c, worn):
    """Flags, swept twice a day whether they need it or not."""
    rooms.flags(c, 57, [(S, 2), (S, 2), (S, 1), (S, 2), (S, 2), (S, 2)], (11, 16), (17, 32), worn)


def hearth_guard(frame):
    """Field cooking, indoors: a spear, two forks, and a helmet that was somebody's."""
    c, yy, xx, cx, y1 = piece(3, 1, 36)
    hood = (yy >= 2) & (yy <= 17) & (np.abs(xx - 24.5) <= 9.5 + (yy - 2) * .75)
    grid = Cel(c.w, c.h)
    rooms.stones(grid, 2, y1, 61, 3, 6, (8, 14), 0)
    c.c = np.where(hood, grid.c, c.c)
    c.shade(hood & (xx > 32), -1); c.fill(hood & (np.abs(xx - 24.5) > 8.6 + (yy - 2) * .75), S, 1)
    for x0, x1 in ((2, 10), (39, 47)):
        jamb = (xx >= x0) & (xx <= x1) & (yy >= 21) & (yy <= y1)
        c.c = np.where(jamb, grid.c, c.c); c.rect(x0, 22, x0, y1, C(S, 4)); c.rect(x1, 22, x1, y1, C(S, 1))
    c.rect(1, 17, 48, 21, C(OAK, 2)); c.rect(1, 17, 48, 17, C(OAK, 4)); c.rect(1, 21, 48, 21, C(OAK, 0)); worn(c, 1, 48, 17, 8); strokes(c, 2, 18, 47, 20, 5, 40, (6, 14), .3)
    lay(c, lambda n: n.map(19, 6, ['..FFFFFFF..', '.HHHHHHHHG.', 'HIHHsHsHsHG', 'HIHHsssssHG', 'HHHHsqqqsHG', 'HHHGqqqqqGG', '.HHGqqkqqG.', '.HGGqqkqqG.', '..GGqqkqqF.', '...GFFFFF..', '....FFF....'], {**K, 'F': C('wine', 0), 'G': C('wine', 1), 'H': C('wine', 2), 'I': C('wine', 3)}))      # the hold, on what was a buckler
    for x, y, rows in ((4, 11, ['.dc.', 'dccb', 'cbba', '9887']), (40, 9, ['p', 'q', 'q', 'q', 'q', 'q'])):
        lay(c, lambda n: n.map(x, y, rows, K))
    c.map(9, 13, ['.TT.', 'TUUS'], {q: C('tile', t) for q, t in zip('STU', (1, 2, 3))}); c.rect(8, 15, 13, 16, C(OAK, 3))
    mouth = (xx >= 11) & (xx <= 38) & (yy >= 22) & (yy <= y1 - 2)
    c.fill(mouth, 'soot', 1); c.fill(mouth & (yy < 26), 'soot', 0)
    for y in range(26, y1 - 2, 5):
        c.fill(mouth & (yy == y), 'soot', 0)
    glass(c, mouth & (np.hypot((xx - 24.5) / 13, (yy - y1 + 2) / 14) < 1), ('ember', 0), ('ember', 0)); glass(c, mouth & (np.hypot((xx - 24.5) / 9, (yy - y1 + 2) / 8) < 1), ('ember', 1), ('ember', 1))
    c.rect(11, y1 - 2, 38, y1, C(S, 2)); c.rect(11, y1 - 2, 38, y1 - 2, C(S, 4)); c.rect(11, y1, 38, y1, C(S, 1))
    coals(c, 14, 35, y1 - 4, y1 - 2, frame, 31)
    lay(c, lambda n: (n.rect(13, y1 - 5, 22, y1 - 3, C('cocoa', 2)), n.rect(13, y1 - 5, 22, y1 - 5, C('cocoa', 4)), n.map(34, y1 - 6, ['.33.', '3443', '3443', '.33.'], {q: C('hide', int(q)) for q in '34'}), n.rect(26, y1 - 5, 34, y1 - 3, C('cocoa', 2)), n.rect(26, y1 - 5, 33, y1 - 5, C('cocoa', 4))), line=('cocoa', 0))
    fire(c, 24.5, y1 - 4, frame, .9)
    for x in (13, 36):                                                        # the forks, and the spear across them
        c.rect(x, 29, x, y1 - 3, C(IRON, 3)); c.dot(x - 1, 27, C(IRON, 4)); c.dot(x + 1, 27, C(IRON, 3)); c.dot(x, 28, C(IRON, 3)); c.dot(x - 1, 28, C(IRON, 3)); c.dot(x + 1, 28, C(IRON, 2))
    c.rect(5, 26, 38, 26, C('hide', 4)); c.rect(5, 27, 38, 27, C('hide', 2)); lay(c, lambda n: n.map(37, 24, ['..dd.....', 'c.dddddd.', 'dccccccce', 'b.bbbbbb.', '..bb.....'], K)); c.rect(3, 25, 5, 28, C('wine', 2)); c.rect(3, 25, 5, 25, C('wine', 3))
    c.rect(21, 28, 21, 30, C(IRON, 4)); c.rect(28, 28, 28, 30, C(IRON, 4))
    lay(c, lambda n: n.map(18, 31, ['cddddddddddc', '.ddccccccbb.', '.dcccccccbb.', '.dccccccbba.', '..cccccbba..', '...cbbbaa...', '.....ba.....'], K))
    brew = ['3443433443', '4334434334'][frame % 2]
    c.map(19, 31, [brew], {'3': C('amber', 2), '4': C('amber', 3)}); c.dot((21, 24, 27, 22, 25, 26)[frame % 6], 30, C('amber', 4))
    return c


def spear_rail():
    """A cloak that has been out in all of it, drying on what it goes with; and the shirt that weighs more than the man."""
    c, yy, xx = canvas(34, 34)
    for x in (3, 30):
        c.rect(x, 9, x, 13, C(IRON, 2)); c.rect(x, 9, x, 9, C(IRON, 4))
    c.rect(2, 10, 28, 10, C('hide', 4)); c.rect(2, 11, 28, 11, C('hide', 2)); lay(c, lambda n: n.map(27, 8, ['..e..', 'cdddc', 'dcccc', 'cbbb.', '..b..'], K)); c.rect(1, 9, 3, 12, C('wine', 1))
    cloth = poly(c.h, c.w, [(8, 9), (13, 9), (16, 13), (18, 29), (13, 31), (8, 29), (3, 31), (4, 14)])
    folds = np.array([2, 3, 3, 2, 1, 2, 3, 3, 2, 2, 1, 1, 2, 2, 1, 1, 0])
    lay(c, lambda n: (n.fill(cloth, 'wine', folds[np.clip(xx - 2 + (yy > 20) * ((yy - 20) // 5), 0, 16)]), n.fill(cloth & (yy > 26), 'wine', 1), n.fill(cloth & (yy > 28), 'wine', 0),
                      n.map(5, 8, ['..43343..', '.4343342.', '433423432', '32.323.22'], {q: C('hide', int(q)) for q in '234'})))
    mail = poly(c.h, c.w, [(20, 10), (28, 10), (30, 16), (27, 17), (27, 27), (21, 27), (21, 17), (18, 16)])
    lay(c, lambda n: n.fill(mail, 'slate', np.where((xx + yy) % 2 == 0, 4, 3) - (xx > 25) - (yy > 23)))
    c.rect(22, 9, 26, 11, C(IRON, 1)); c.rect(21, 20, 27, 21, C('boot', 2)); c.rect(21, 20, 27, 20, C('boot', 3)); c.rect(24, 20, 25, 21, C('gilt', 3))
    return hang(c, 2)


def window_slit():
    """Wide enough for an arrow or, on a good morning, for the sun."""
    c, yy, xx = canvas(18, 34)
    c.rect(2, 6, 15, 28, C(S, 3)); c.rect(2, 6, 15, 7, C(S, 4)); c.rect(2, 6, 2, 28, C(S, 4)); c.rect(15, 7, 15, 28, C(S, 1)); c.rect(2, 27, 15, 28, C(S, 4)); c.rect(2, 28, 15, 28, C(S, 1))
    for y in (13, 20):
        c.rect(3, y, 4, y, C(S, 1)); c.rect(13, y, 14, y, C(S, 1))
    c.fill(poly(c.h, c.w, [(5, 8), (12, 8), (12, 26), (5, 26)]), S, 1); c.rect(5, 8, 5, 26, C(S, 2)); c.rect(5, 26, 12, 26, C(S, 4))
    pane = (xx >= 7) & (xx <= 10) & (yy >= 9) & (yy <= 25)
    for m, day, night in ((pane, ('mist', 4), ('blue', 1)), (pane & (yy < 14), ('mist', 5), ('blue', 1)), (pane & (yy > 19), ('slate', 4), ('blue', 0)), (pane & (yy > 21) & (xx + yy > 30), ('slate', 3), ('ink', 2)), (pane & (yy > 23), ('leaf', 1), ('ink', 2))):
        glass(c, m, day, night)
    c.map(8, 11, ['p'], {'p': (C('plaster', 5), C('gilt', 3))})
    out, facts = hang(c, 1)
    return out, dict(facts, panes=[9, 11, 4, 17])


COW = ['1.1..........', '111..........', '1.1111111111.', '111.......1.1', '..1..11...1.1', '..1.111...1.1', '..1.......1..', '..111111111..', '..1.1...1.1..', '..1.1...1.1..']


def slate_cow():
    """The duty slate: the days, five by five, and then a cow."""
    c, yy, xx = canvas(32, 34)
    c.rect(2, 7, 29, 28, C(OAK, 2)); c.rect(2, 7, 29, 7, C(OAK, 4)); c.rect(2, 7, 2, 28, C(OAK, 3)); c.rect(2, 28, 29, 28, C(OAK, 0))
    c.rect(4, 9, 27, 26, C('slate', 0)); c.fill((yy >= 9) & (yy <= 26) & (xx >= 4) & (xx <= 27) & (noise(34, 32, 7, 5) > .6), 'slate', 1); c.rect(4, 9, 27, 9, C('ink', 2))
    chalk = C('plaster', 4)
    for k in range(3):
        x = 5 + k * 8
        for i in range(4):
            c.rect(x + i * 2, 11, x + i * 2, 14, C('plaster', 5))
        for i, y in enumerate((14, 13, 13, 12, 12, 11, 11)):
            c.dot(x + i, y, C('plaster', 3))
    for i in range(3):
        c.rect(5 + i * 2, 18, 5 + i * 2, 21, chalk)
    c.map(13, 16, COW, {'1': chalk}); c.rect(20, 29, 23, 29, C('plaster', 5))
    return hang(c, 1)


def boots_line():
    """Four pairs, toes to the line. The last is a slipper, also to the line."""
    c, yy, xx, cx, y1 = piece(2, 1, 1)
    boot = {q: C('boot', int(q)) for q in '01234'}
    for i, x in enumerate((2, 10, 18)):
        lay(c, lambda n: n.map(x, y1 - 10, ['43.43', '32.32', '43.43', '32.32', '32.32', '32.32', '332332', '432432', '221221', '000000'], boot))
        c.dot(x, y1 - 7, C('gilt', 2)); c.dot(x + 3, y1 - 7, C('gilt', 2))
    lay(c, lambda n: n.map(26, y1 - 4, ['.44..', '4334.', '43334', '33332', '11111'], {q: C('madder', int(q)) for q in '1234'})); c.map(27, y1 - 5, ['pp', 'pq'], {'p': C('plaster', 4), 'q': C('plaster', 3)})
    c.rect(1, y1, 32, y1, C('ivory', 3)); c.dot(9, y1, -1); c.dot(24, y1, -1)                                                             # and here is the line
    return stand(c, 2, 1)


def table_war(frame):
    """A campaign table: it folds, when anybody can remember how. Black's queen is a button."""
    c, yy, xx, cx, y1 = piece(2, 2, 8)
    for x in (4, 24):
        lay(c, lambda n: (rod(n, [(x, 24), (x + 5, y1 - 1)], 1, OAK, 3), rod(n, [(x + 5, 24), (x, y1 - 1)], 1, OAK, 2)))
    c.rect(8, 32, 26, 33, C(OAK, 2)); c.rect(8, 32, 26, 32, C(OAK, 3))
    top(c, 1, 9, 32, 24, 17, 3, OAK, 3, (16,))
    for x in (1, 30):
        for y in (9, 22):
            c.rect(x, y, x + 2, y + 2, C('gilt', 2)); c.rect(x, y, x + 2, y, C('gilt', 4))
    c.rect(8, 10, 25, 22, C('umber', 1)); c.rect(8, 10, 25, 10, C('umber', 3))
    for j in range(5):
        for i in range(5):
            c.rect(9 + i * 3, 12 + j * 2, 11 + i * 3, 13 + j * 2, C('tan', 3) if (i + j) % 2 == 0 else C('umber', 2))
    c.rect(24, 11, 24, 21, C('umber', 2))
    for x, y in ((9, 10), (15, 10), (21, 10), (18, 13)):                      # Black: river clay, baked
        c.map(x, y, ['a.', 'ab', 'bb'], {'a': C('slate', 2), 'b': C('ink', 1)}); c.rect(x, y + 3, x + 1, y + 3, C('ink', 0))
    for x, y in ((9, 17), (12, 18), (18, 18), (21, 17), (15, 15)):            # White: the other bank
        c.map(x, y, ['a.', 'ab', 'aa'], {'a': C('plaster', 5), 'b': C('plaster', 3)}); c.rect(x, y + 3, x + 1, y + 3, C('ink', 1))
    lay(c, lambda n: n.map(11, 8, ['.dd.', 'dkkc', 'dccb', '.bb.'], {'d': C('gilt', 5), 'c': C('gilt', 3), 'b': C('gilt', 2), 'k': C('gilt', 0)}), line=('cocoa', 0))   # her majesty
    lay(c, lambda n: n.map(2, 14, ['pwwwp', 'wpwpw', 'wwrww', 'wwwww'], SEAL_KEY), line=('cocoa', 0))                                          # his last move, by post
    candle(c, 28, 16, 6, frame)
    return c


def drum_seat():
    """It beats the advance. It has also been sat on in every town between here and the sea."""
    c, yy, xx, cx, y1 = piece(1, 1, 0)
    drum(c, 8.5, 5, y1, 6, .2, (), 'wine', -1, ())
    for x in (3, 9):
        c.line(x, 8, x + 3, y1 - 2, C('ivory', 4 if x < 9 else 3)); c.line(x + 3, y1 - 2, x + 5, 8, C('ivory', 3 if x < 9 else 2))
    for y in (6, y1 - 1):
        c.rect(2, y, 14, y + 1, C('gilt', 2)); c.rect(2, y, 9, y, C('gilt', 4)); c.rect(13, y, 14, y + 1, C('gilt', 0))
    skin_ = ellipse(c.h, c.w, 8.5, 4.6, 6.6, 2.8)
    c.fill(skin_, 'ivory', 3); c.fill(skin_ & ~move(skin_, 1, 1), 'gilt', 4); c.fill(skin_ & ~move(skin_, -1, -1), 'gilt', 2); c.fill(ellipse(c.h, c.w, 7.5, 4.4, 3, 1.2), 'ivory', 4)
    return stand(c, 1, 1)


def bench_shield():
    """It has stopped more soup than arrows."""
    c, yy, xx, cx, y1 = piece(2, 1, 5)
    for x in (4, 28):
        leg(c, x, 13, y1, 2, OAK, 2)
    top(c, 1, 9, 32, 14, 27, 2, OAK, 3)
    disc = ellipse(c.h, c.w, 15.5, 8, 12.4, 5.6)
    lay(c, lambda n: (n.fill(move(disc, 0, 1), IRON, 1), n.fill(disc, IRON, 4), n.fill(ellipse(c.h, c.w, 15.5, 8, 10.8, 4.6), 'wine', 2), n.fill(ellipse(c.h, c.w, 15.5, 8, 10.8, 4.6) & (xx < 16) & (yy < 9), 'wine', 3), n.fill(ellipse(c.h, c.w, 15.5, 8.4, 3.4, 1.7), 'gilt', 1), n.fill(ellipse(c.h, c.w, 15.5, 7.8, 3.2, 1.6), 'gilt', 3)))
    for x, y, rows in ((6, 2, TANKARD), (12, 0, None), (20, 3, LOAF)):
        if rows is not None:
            lay(c, lambda n: n.map(x, y, rows, {**K, **CRUST}))
    return stand(c, 2, 1)


def rug_camp():
    """It has been under a general. The corner was mended with what the drummer had left of his trousers."""
    c, yy, xx = canvas(84, 56)
    m = (xx >= 3) & (xx <= 80) & (yy >= 2) & (yy <= 53)
    n = noise(56, 84, 14, 4, 5)
    c.fill(m, 'wine', 1); c.fill(m & (n > .6), 'wine', 2); c.fill(m & (yy % 3 == 0) & (n < .4), 'wine', 0)
    edge = np.minimum(np.minimum(xx - 3, 80 - xx), np.minimum(yy - 2, 53 - yy))
    c.fill(m & (edge == 4), 'ivory', 2); c.fill(m & (edge == 6), 'slate', 3); c.fill(m & (edge == 7), 'slate', 2)
    for x in range(12, 78, 10):                                               # a keep, all along both ends
        for y in (13, 41):
            c.map(x - 3, y, ['1.1.1', '11111', '.111.', '.1.1.'], {'1': C('ivory', 1)})
    patch = (xx >= 66) & (xx <= 78) & (yy >= 40) & (yy <= 51)
    c.fill(patch, 'slate', 2); c.fill(patch & (yy % 3 == 1), 'slate', 3)
    for x in range(65, 80, 2):
        c.dot(x, 39, C('ivory', 3)); c.dot(65, 39 + (x - 65), C('ivory', 3))
    c.rect(3, 53, 80, 53, C('wine', 0))
    for y in range(3, 53, 2):                                                 # its fringe
        c.dot(2, y, C('ivory', 2)); c.dot(1, y, C('ivory', 1)); c.dot(81, y, C('ivory', 2)); c.dot(82, y, C('ivory', 1))
    return c, {'foot': [42, 55], 'cells': [4, 2], 'flat': True}


def grey_left(c, a, b, d):
    c.map(5, a - 5, ['.....98.', '....987.', '999887..', '88776...', '.7......'], K); c.map(14, a - 3, ['iih', 'iki', 'ihh'], {**K, 'i': C('ivory', 4), 'h': C('ivory', 2)}); c.map(18, a - 3, ['iih', 'kih', 'ihk'], {**K, 'i': C('ivory', 4), 'h': C('ivory', 2)}); c.map(23, a - 5, ['.mm.', 'mllm', 'pppp', 'pqqr', 'pqqr', 'qqrr'], {**K, 'm': C('leaf', 2), 'l': C('leaf', 3), 'p': C('tile', 3), 'q': C('tile', 2), 'r': C('tile', 1)})
    c.line(5, b, 13, b - 6, C('hide', 4)); c.line(6, b, 14, b - 6, C('hide', 2)); c.map(6, b - 3, ['3..', '.3.', '..3'], {'3': C('hide', 3)}); jar(c, 16, b, 'slate', 2, 6, 6); c.dot(18, b - 3, C('gilt', 4)); c.dot(20, b - 2, C('madder', 3)); c.map(24, b - 5, ['.eee', 'eddc', 'eddc', 'ddcc', '.ccb'], K)
    c.map(5, d - 4, ['wwpwwp', 'wwpwwp', 'wwwpwwwp', 'pppppppp'], {'w': C('slate', 4), 'p': C('slate', 2)}); lying(c, 15, d, (6, 4), 6); c.map(23, d - 5, ['.3443', '34433', '43332', '33322', '.222.'], {q: C('hide', int(q)) for q in '234'})


def grey():
    beds = bunk('wine', 2, 9, 'timber', ('slate', 3))
    fires, tables = ([f(i) for i in range(n)] for f, n in ((hearth_guard, 6), (table_war, 4)))
    return {'hearth_guard': stand(fires, 3, 1, flame=[24, 44], burns='hearth', steam=[24, 28]), 'table_war': stand(tables, 2, 2, flame=[28, 9]),
            'bed_grey': beds(), 'covers_grey': bedclothes(beds, 5, 16, 21, 36, ('plaster', 3)), 'shelf_left_grey': left_shelf(6, grey_left),
            **{f.__name__: f() for f in (spear_rail, window_slit, slate_cow, rug_camp, boots_line, drum_seat, bench_shield)}}


# ---- the high road: snow at the sill, and somebody waiting


def frost_wall(c):
    """Whole trunks, laid round, moss rammed in between them every autumn."""
    g = rng(83)
    c.rect(0, 5, c.w - 1, 31, C('oak', 1))
    for j, y in enumerate(range(11, 32, 7)):
        h = min(7, 32 - y)
        for i, t in enumerate((3, 4, 3, 3, 2, 1, 0)[:h]):
            c.rect(0, y + i, c.w - 1, y + i, C('oak', t))
        strokes(c, 0, y + 1, c.w - 1, y + h - 2, 90 + j, 46, (8, 26), .4)
        for _ in range(3):
            x = int(g.integers(6, c.w - 10)); c.map(x, y + 2, ['.11.', '1331', '.11.'], {'1': C('oak', 1), '3': C('oak', 2)})
        x = 0
        while x < c.w:                                                        # the moss
            n = int(g.integers(5, 16)); t = int(g.integers(1, 4)); c.rect(x, y + h - 1, x + n - 3, y + h - 1, C('moss', t))
            if t > 2:
                c.rect(x + 1, y + h - 2, x + n - 5, y + h - 2, C('moss', 2))
            x += n
    frieze(c, 6)
    yy, xx = grid_of(c)
    c.rect(0, 31, c.w - 1, 31, C('oak', 0)); rooms.plate(c, 19, 'oak', 2)


def frost_floor(c, worn):
    """Pine, scrubbed with sand till it is the colour of bread; and what came in with the last one through the door."""
    rooms.boards(c, 91, [('hide', 3), ('hide', 3), ('hide', 2), ('drift', 4), ('hide', 3)], (7, 9), (52, 110), worn, .14)
    yy, xx = grid_of(c)
    x0, y0 = 6.5 * 16, c.h + 4
    d = np.hypot((xx - x0) / 1.55, (yy - y0) * 1.2) + (noise(c.h, c.w, 9, 23) - .5) * 14
    c.shade(d < 31, -1); c.fill(d < 21, 'snow', 3); c.fill(d < 18, 'snow', 4); c.fill(d < 11, 'snow', 5)
    c.fill((xx > c.w - 14 + noise(c.h, c.w, 7, 4)[:, :1] * 8) & (yy > c.h - 8 + (c.w - xx) * .3), 'snow', 4)


def stove_tiles(frame):
    """Every tile painted by hand, one winter to a side. The warm ledge belongs to the mittens."""
    c, yy, xx, cx, y1 = piece(2, 1, 38)
    c.rect(2, y1 - 3, 31, y1, C(S, 2)); c.rect(2, y1 - 3, 31, y1 - 3, C(S, 4)); c.rect(2, y1, 31, y1, C(S, 1))
    shade_ = np.array([4, 5, 5, 5, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 3, 3, 3, 3, 3, 2, 2, 2])
    body = (xx >= 4) & (xx <= 29) & (yy >= 14) & (yy <= y1 - 4)
    c.fill(body, 'plaster', shade_[np.clip(xx - 4, 0, 25)])
    crest = (yy >= 13 - 7.5 * np.sqrt(np.clip(1 - ((xx - 16.5) / 11.5) ** 2, 0, 1))) & (yy <= 13) & (np.abs(xx - 16.5) < 11.5)
    c.fill(crest, 'plaster', 4); c.fill(crest & (xx > 21), 'plaster', 3); c.fill(crest & ~move(crest, 1, 1), 'plaster', 5); c.fill(crest & move(~crest, 0, 2) & ~move(~crest, 0, 1) & crest, POST, 3)
    c.map(13, 9, ['..b.b..', '.bbbbb.', 'b.bab.b', '..bbb..'], {'b': C(POST, 2), 'a': C('madder', 3)})
    for y in range(18, y1 - 3, 5):                                            # the joints, and what is painted between
        c.rect(4, y, 29, y, C('mist', 2))
    for i, x in enumerate(range(9, 29, 5)):
        c.rect(x, 14, x, y1 - 4, C('mist', 2))
    for j, y in enumerate(range(14, y1 - 6, 5)):
        for i, x in enumerate(range(4, 29, 5)):
            if (i + j) % 2 == 0:
                c.map(x + 1, y + (j > 0), ['.b.', 'bab', '.b.'], {'b': C(POST, 3 if i < 4 else 2), 'a': C(POST, 1)})
            else:
                c.dot(x + 2, y + 1 + (j > 0), C(POST, 4 if i < 4 else 3))
    for y, x0, x1 in ((12, 2, 31), (27, 2, 31)):
        c.rect(x0, y, x1, y + 2, C('plaster', 4)); c.rect(x0, y, x1, y, C('plaster', 5)); c.rect(x0, y + 1, x1, y + 1, C(POST, 2)); c.rect(x0, y + 2, x1, y + 2, C('mist', 2)); c.rect(26, y, x1, y, C('plaster', 3))
    c.shade(body & (yy == 30), -1)
    c.rect(9, 33, 24, y1 - 5, C('gilt', 2)); c.rect(9, 33, 24, 33, C('gilt', 4)); c.rect(9, 33, 9, y1 - 5, C('gilt', 4)); c.rect(24, 34, 24, y1 - 5, C('gilt', 0)); c.rect(9, y1 - 5, 24, y1 - 5, C('gilt', 1))
    mouth = (xx >= 11) & (xx <= 22) & (yy >= 35) & (yy <= y1 - 7)
    c.fill(mouth, 'soot', 0); glass(c, mouth & (np.hypot((xx - 16.5) / 8, (yy - y1 + 7) / 10) < 1), ('ember', 0), ('ember', 0))
    coals(c, 12, 21, y1 - 9, y1 - 7, frame, 41); fire(c, 16.5, y1 - 8, frame, .66)
    lay(c, lambda n: (n.rect(4, 34, 8, y1 - 6, C('gilt', 3)), n.rect(4, 34, 4, y1 - 6, C('gilt', 5)), n.rect(8, 35, 8, y1 - 6, C('gilt', 1)), n.map(5, 38, ['.4.', '424', '.4.'], {'4': C('gilt', 5), '2': C('gilt', 1)})), line=('timber', 0))
    mitten = ['.43.', '4332', '4333', '4332', '.321']
    for x, ramp in ((4, 'madder'), (24, 'moss')):
        lay(c, lambda n: (n.map(x, 22, mitten, {q: C(ramp, int(q)) for q in '1234'}), n.rect(x + 1, 21, x + 2, 21, C('plaster', 4))), line=(POST, 0))
    lay(c, lambda n: n.map(12, 23, CUPS, K), line=(POST, 0))
    return c


def window_frost():
    """Ferns of ice from corner to corner, and in them a hole the size of a nose."""
    c, yy, xx = canvas(34, 34)
    c.rect(3, 6, 30, 28, C(POST, 2)); c.rect(3, 6, 30, 6, C(POST, 4)); c.rect(3, 6, 3, 28, C(POST, 4)); c.rect(30, 7, 30, 28, C(POST, 0)); c.rect(3, 28, 30, 28, C(POST, 0))
    pane = (xx >= 6) & (xx <= 27) & (yy >= 9) & (yy <= 25)
    c.rect(5, 8, 28, 26, C(POST, 0)); glass(c, pane, ('ice', 4), ('blue', 1)); glass(c, pane & (yy > 18), ('ice', 3), ('blue', 1))
    rime = {'5': (C('snow', 5), C('ice', 4)), '4': (C('ice', 5), C('blue', 3))}
    def fern(x, y, dx, dy, n):
        for i in range(n):                                                    # its stem, and a barb to each side at every other step
            for q in range((n - i + 1) // 2 + 1 if i % 2 == 0 else 1):
                for ux, uy in ((dx, 0), (0, dy)):
                    u, v = x + i * dx + ux * q, y + i * dy + uy * q
                    if 6 <= u <= 27 and 9 <= v <= 25:
                        c.map(u, v, ['5' if q < 3 else '4'], rime)
    for spot in ((6, 25, 1, -1, 12), (27, 9, -1, 1, 11), (6, 9, 1, 1, 6), (27, 25, -1, -1, 4)):
        fern(*spot)
    hole = np.hypot(xx - 20.5, (yy - 19.5) * 1.1) < 3.9
    glass(c, hole, ('mist', 5), ('ice', 3)); clear = np.hypot(xx - 20.5, (yy - 19.5) * 1.1) < 2.9
    glass(c, clear, ('slate', 4), ('blue', 0)); glass(c, clear & (yy > 20), ('snow', 4), ('blue', 2)); c.map(20, 18, ['p'], {'p': (C('slate', 5), C('gilt', 4))})
    c.rect(16, 8, 17, 26, C(POST, 2)); c.rect(16, 8, 16, 26, C(POST, 4)); c.rect(1, 27, 32, 30, C(POST, 2)); c.rect(1, 29, 32, 29, C(POST, 1)); c.rect(1, 30, 32, 30, C(POST, 0))
    drift = (yy <= 28) & (yy >= 26 + np.abs(np.sin(xx / 5.2)) * 1.6) & (xx >= 2) & (xx <= 31)
    c.fill(drift, 'snow', 4); c.fill(drift & (yy == 28), 'snow', 3); c.fill(drift & ~move(drift, 0, 1), 'snow', 5)
    out, facts = hang(c, 2)
    return out, dict(facts, panes=[8, 11, 22, 17], moon=True)


def box_dog():
    """It was for candles. There are four worn places in the lid."""
    c, yy, xx, cx, y1 = piece(1, 1, 0)
    top(c, 2, 5, 15, 9, 25, 2, 'oak', 3); c.rect(3, 10, 14, y1, C('oak', 2)); c.rect(3, 10, 14, 10, C('oak', 0)); c.rect(3, 13, 14, 13, C('oak', 1)); c.rect(14, 11, 14, y1, C('oak', 1)); c.rect(3, y1, 14, y1, C('oak', 0))
    for x in (4, 7, 10, 13):
        c.rect(x, 6, x, 7, C('oak', 5)); c.dot(x, 8, C('oak', 1))
    c.map(5, 11, ['h..h.h', '.h.h.h', '.h..h.', '..h.h.'], {'h': C('hide', 4)})
    return stand(c, 1, 1)


def fur_big():
    """Whatever it was, it was large, and it is over it."""
    c, yy, xx = canvas(84, 46)
    a = np.arctan2((yy - 22.5) * 1.7, xx - 41.5)
    q = np.hypot((xx - 41.5) / 37, (yy - 22.5) / 18.5) + .10 * np.cos(a * 4 + .5) + .05 * np.sin(a * 7)
    m = q < .96
    g = rng(12)
    c.fill(m, 'pelt', 2)
    ys, xs = np.nonzero(m)
    for i in g.permutation(len(xs))[:len(xs) // 9]:                           # hair by hair, away from the back
        x, y = int(xs[i]), int(ys[i]); w = float(a[y, x]); n = int(g.integers(5, 10)); inner = q[y, x]
        t = 4 if inner < .34 and g.random() < .5 else 3 if inner < .66 else 2 if g.random() < .5 else 1
        for k in range(n):
            u, v = int(round(x + np.cos(w) * k)), int(round(y + np.sin(w) * k * .6 + k * .25))
            if 1 <= u < c.w - 1 and 1 <= v < c.h - 1 and q[v, u] < 1.04:
                c.dot(u, v, C('pelt', min(4, max(0, t - (k == n - 1)))))
    c.shade(move(c.a, 0, 0) & ~move(c.a, 0, -1), -1)
    return c, {'foot': [42, 45], 'cells': [4, 2], 'flat': True}


def snow_marks():
    """How high it came, year by year. The last one was cut from above."""
    c, yy, xx = canvas(16, 34)
    c.rect(4, 5, 11, 31, C('hide', 3)); c.rect(4, 5, 4, 31, C('hide', 4)); c.rect(11, 5, 11, 31, C('hide', 1)); c.rect(4, 31, 11, 31, C('hide', 0)); strokes(c, 5, 6, 10, 30, 6, 30, (4, 6), .4)
    for y, n in ((27, 7), (24, 5), (21, 8), (17, 5), (14, 7), (9, 8)):
        c.rect(4, y, 3 + n, y, C('umber', 0)); c.rect(4, y + 1, 3 + n, y + 1, C('snow', 4)); c.dot(3 + n, y, C('umber', 1))
    c.map(8, 5, ['..1', '.1.', '1..'], {'1': C('umber', 0)}); c.map(9, 22, ['11', '.1'], {'1': C('umber', 1)}); c.map(9, 12, ['1.1', '1.1'], {'1': C('umber', 1)})
    return hang(c, 1)


def skis():
    """Two that are a pair, and one snowshoe, that was."""
    c, yy, xx, cx, y1 = piece(1, 1, 33)
    for x, lean in ((4, 0), (8, 1)):
        lay(c, lambda n: ([n.rect(x + lean * (y < 20), y, x + 2 + lean * (y < 20), y, C('tan', 3 if y % 9 else 2)) for y in range(5, y1)], n.rect(x + lean, 5, x + lean, 19, C('tan', 5)), n.rect(x, 20, x, y1 - 1, C('tan', 4)), n.map(x + lean - 1, 2, ['44..', '.443', '..43'], {'4': C('tan', 5), '3': C('tan', 3)}),
                          n.rect(x, 28, x + 2, 32, C('boot', 2)), n.rect(x, 29, x + 2, 29, C('boot', 4)), n.dot(x + 2, 31, C('gilt', 3)), n.rect(x + lean, 9, x + 2 + lean, 10, C(POST, 2))))
    shoe = ellipse(c.h, c.w, 13, 26, 3.6, 8.5)
    lay(c, lambda n: (n.fill(shoe, 'hide', 0), n.fill(shoe & (((xx + yy) % 3 == 0) | ((xx - yy + 60) % 3 == 0)), 'hide', 3), n.fill(shoe & grow(~shoe), 'umber', 3), n.fill(shoe & grow(~shoe) & (xx < 12), 'umber', 4), n.rect(13, 34, 13, y1 - 3, C('umber', 3)), n.rect(11, 26, 15, 26, C('boot', 2))))
    return stand(c, 1, 1)


def birch(c, x0, x1, y0, y1, seed):
    """A birch's bark, upright: white, with its own handwriting."""
    n = x1 - x0
    for x in range(x0, x1 + 1):
        r = (x - x0) / max(1, n); c.rect(x, y0, x, y1, C('plaster', 3 if r < .1 else 5 if r < .4 else 4 if r < .7 else 3 if r < .9 else 2))
    g = rng(seed)
    for _ in range((n * (y1 - y0)) // 16 + 1):
        x, y, k = int(g.integers(x0, x1 - 1)), int(g.integers(y0, y1 + 1)), int(g.integers(1, 4)); c.rect(x, y, min(x1, x + k), y, C('soot', 1))


def table_frost(frame):
    """A birch, sat round. A bottle for the cold, and for Thursdays."""
    c, yy, xx, cx, y1 = piece(2, 1, 13)
    birch(c, 4, 29, 15, y1, 3); c.shade((yy > 15) & (yy < 19) & (c.a), -1); c.c = np.where((yy == y1) & ((xx < 6) | (xx > 27)), -1, c.c)
    for x in (4, 16, 27):
        c.map(x, y1 - 2, ['.4.', '443'], {'4': C('plaster', 4), '3': C('plaster', 2)})
    lid = ellipse(c.h, c.w, 16.5, 14, 14.4, 5.6)
    c.fill(move(lid, 0, 1), 'hide', 1); c.fill(lid, 'hide', 4)
    for r in (11.4, 8.4, 5.4, 2.6):
        ring_ = ellipse(c.h, c.w, 16, 14, r, r * .38); c.fill(ring_ & ~ellipse(c.h, c.w, 16, 14, r - .9, (r - .9) * .36), 'hide', 3)
    c.fill(lid & ~move(lid, 1, 1), 'plaster', 5)
    lay(c, lambda n: n.map(6, 2, ['.hh.', '.77.', '.ll.', '.ml.', 'nmll', 'nmml', 'nwwl', 'nwwl', 'nmll', '.lll'], {'h': C('hide', 3), '7': C('madder', 2), 'l': C('moss', 1), 'm': C('moss', 2), 'n': C('moss', 4), 'w': C('ivory', 4)}), line=('hide', 0))
    for x, y in ((12, 13), (16, 15), (12, 9)):
        c.map(x, y, ['p.p', 'pap', '.p.'], {'p': C('mist', 5), 'a': C('amber', 3)}); c.rect(x, y + 3, x + 2, y + 3, C('hide', 2))
    lay(c, lambda n: lantern(n, 20, 3, frame), line=('hide', 0))
    return c


def log_seat():
    """The next one along from the table."""
    c, yy, xx, cx, y1 = piece(1, 1, 0)
    birch(c, 3, 14, 6, y1, 7); c.c = np.where((yy == y1) & ((xx < 4) | (xx > 13)), -1, c.c)
    lid = ellipse(c.h, c.w, 8.5, 5.4, 6.4, 3)
    c.fill(move(lid, 0, 1), 'hide', 1); c.fill(lid, 'hide', 4); c.fill(ellipse(c.h, c.w, 8.5, 5.4, 3.6, 1.6), 'hide', 3); c.fill(ellipse(c.h, c.w, 8.5, 5.4, 1.6, .8), 'hide', 4); c.fill(lid & ~move(lid, 1, 1), 'plaster', 5)
    return stand(c, 1, 1)


def sledge():
    """The winter post. One harness, a dog's size, and nobody is allowed to tidy it."""
    c, yy, xx, cx, y1 = piece(3, 1, 12)
    lay(c, lambda n: (n.rect(6, y1 - 2, 44, y1 - 1, C('oak', 3)), n.rect(6, y1 - 1, 44, y1 - 1, C('oak', 1)), n.map(1, y1 - 8, ['.44..', '4.33.', '....3', '...43', '..43.', '.443.', '4433.', '.3333'], {'4': C('oak', 4), '3': C('oak', 3)})))
    for x in (12, 26, 40):
        c.rect(x, y1 - 6, x + 1, y1 - 2, C('oak', 2)); c.rect(x, y1 - 6, x, y1 - 2, C('oak', 4))
    top(c, 8, y1 - 9, 45, y1 - 6, 31, 1, 'oak', 3)
    def parcel(x0, y0, x1, y, t, string='madder'):
        lay(c, lambda n: (n.rect(x0, y0, x1, y, C('hide', t)), n.rect(x0, y0, x1, y0 + 1, C('hide', t + 1)), n.rect(x1 - 1, y0 + 2, x1, y, C('hide', t - 1)), n.rect((x0 + x1) // 2, y0, (x0 + x1) // 2, y, C(string, 2)), n.rect(x0, (y0 + y) // 2 + 1, x1, (y0 + y) // 2 + 1, C(string, 2)), n.map((x0 + x1) // 2 - 1, y0 - 1, ['r.r', '.r.'], {'r': C(string, 3)})))
    parcel(30, y1 - 19, 42, y1 - 10, 3); parcel(12, y1 - 17, 20, y1 - 10, 2, POST); parcel(33, y1 - 25, 40, y1 - 20, 2, POST)
    lay(c, lambda n: n.map(21, y1 - 16, ['..3333..', '.33334ee', '33334eed', '22222edd', '22222dd2', '.111111.'], {**{q: C('madder', int(q)) for q in '1234'}, 'e': C('gold', 4), 'd': C('gold', 3)}))       # a cheese, one slice short
    lay(c, lambda n: (n.rect(13, y1 - 21, 19, y1 - 18, C('ivory', 4)), n.rect(13, y1 - 19, 19, y1 - 19, C(POST, 2)), n.rect(13, y1 - 21, 19, y1 - 21, C('plaster', 5))))
    lay(c, lambda n: (rod(n, [(8, y1 - 7), (4, y1 - 4), (6, y1 - 11), (10, y1 - 12)], .9, 'boot', 3), n.map(3, y1 - 4, ['98', '87'], K)))    # the harness, greased, and its bell
    return stand(c, 3, 1)


def birch_logs():
    """Two winters' worth, or one long one."""
    c, yy, xx, cx, y1 = piece(2, 1, 7)
    end = ['.1333.', '134433', '343443', '344343', '334433', '.3331.']
    q = {'1': C('soot', 1), '3': C('hide', 3), '4': C('hide', 4)}
    for j, (y, xs) in enumerate(((y1 - 6, (2, 9, 16, 22)), (y1 - 12, (5, 12, 19)), (y1 - 18, (9, 16)))):
        for x in xs:
            lay(c, lambda n: (n.rect(x + 3, y, x + 9, y + 5, C('plaster', 3)), n.rect(x + 3, y, x + 9, y, C('plaster', 5)), n.rect(x + 7, y + 2, x + 8, y + 2, C('soot', 1)), n.map(x, y, end, q)), line=('soot', 0))
    return stand(c, 2, 1)


def frost_left(c, a, b, d):
    c.map(5, a - 5, ['...ww..', '..rrr..', '.rRRrr.', '.rRrrr.', 'wwwwwww'], {'w': C('plaster', 4), 'r': C('madder', 2), 'R': C('madder', 3)}); jar(c, 14, b, 'madder', 2, 6, 6); c.map(14, a - 2, ['bbb.bbb', 'bpb.bpb'], {'b': C('boot', 3), 'p': C('soot', 0)}); c.rect(13, a - 1, 13, a - 1, C('boot', 2)); c.rect(17, a - 1, 17, a - 1, C('boot', 3))
    c.map(23, a - 5, ['.rr..', 'rrr..', '.rrrr', '.rrrr', '.r..r'], {'r': C('tile', 3)}); c.dot(25, a - 3, C('plaster', 4))       # a horse, carved on the way
    c.map(4, b - 5, ['.4433.', '444333', '443332', '.4332.', '..22..'], {q: C('hide', int(q)) for q in '234'}); books(c, 22, b, (2, 5), 14, 7)
    lying(c, 5, d, (3, 6), 7); c.map(15, d - 4, ['.gg.', 'gGGg', 'gGgg', '.gg.'], {'g': C('moss', 2), 'G': C('moss', 4)}); c.map(22, d - 5, ['.ww...', '.ww...', '.wwwww', '.wwwww', '.mmmmm'], {'w': C('slate', 4), 'm': C('madder', 2)})


def frost():
    def beds():
        c, facts = bunk('woad', 2, 10, 'oak', ('plaster', 3))()
        yy, xx = grid_of(c)
        quilt = (yy >= 24) & (yy <= 41) & (xx >= 5) & (xx <= 16) & ((c.c // 8 == RAMP['plaster']) | (c.c // 8 == RAMP['woad']))
        t = c.c % 8 - 3
        for k, (ramp, tone) in enumerate((('woad', 2), ('plaster', 4), ('woad', 3), ('madder', 2))):
            c.c = np.where(quilt & ((xx // 3 + (yy // 3) * 3) % 4 == k), C(ramp, 0) + np.clip(tone + np.clip(t, -1, 1), 0, 5), c.c)
        return c, facts
    fires, tables = ([f(i) for i in range(n)] for f, n in ((stove_tiles, 6), (table_frost, 4)))
    return {'stove_tiles': stand(fires, 2, 1, flame=[16, 44], burns='hearth'), 'table_frost': stand(tables, 2, 1, flame=[23, 9]),
            'bed_frost': beds(), 'covers_frost': bedclothes(beds, 5, 16, 21, 36, ('plaster', 3)), 'shelf_left_frost': left_shelf(7, frost_left),
            **{f.__name__: f() for f in (window_frost, box_dog, fur_big, snow_marks, skis, log_seat, sledge, birch_logs)}}


# ---- old Pike's, on its legs over the mire


def pike_wall(c):
    """Planks set upright, as in a boat; the ferry's own green on them as far as the tin went. The pole that worked for forty years holds up the lamps."""
    g, x = rng(140), 0
    while x < c.w:
        n = int(g.integers(7, 12)); t = 3 + (g.random() < .2)
        c.rect(x, 5, x + n - 1, 31, C('mould', t)); c.rect(x, 5, x, 31, C('mould', t + 1)); c.rect(x + n - 2, 5, x + n - 2, 31, C('mould', t - 1)); c.rect(x + n - 1, 5, x + n - 1, 31, C('mould', 0))
        for _ in range(3):
            a, b, m = x + int(g.integers(1, n - 2)), int(g.integers(7, 24)), int(g.integers(4, 9)); c.rect(a, b, a, b + m, C('mould', t - 1))
        c.dot(x + 2, 8, C('mould', 0)); c.dot(x + 2, 28, C('mould', 0))
        x += n
    yy, xx = grid_of(c)
    paint = (yy > 15) & (noise(c.h, c.w, 10, 9) + (yy - 24) * .035 > .42)
    t = c.c % 8
    c.c = np.where(paint, C('reef', 0) + np.clip(t - 1, 0, 3), c.c)
    c.fill(paint & ~move(paint, 0, 1) & (t > 2), 'reef', 4)
    wet = (yy > 31 - noise(c.h, c.w, 9, 17)[4:5, :] * 7) & (yy <= 31)
    c.fill(wet, 'moss', 1); c.fill(wet & ~move(wet, 0, 1), 'moss', 3); c.fill(wet & (noise(c.h, c.w, 4, 5) > .6), 'moss', 2)
    c.rect(46, 9, 118, 10, C('hide', 3)); c.rect(46, 9, 118, 9, C('hide', 4)); c.rect(46, 11, 118, 11, C('mould', 0)); c.rect(116, 8, 120, 11, C(IRON, 2)); c.rect(116, 8, 120, 8, C(IRON, 4))
    for x in (52, 84, 111):
        c.map(x, 7, ['.4', '4.', '3.', '32', '.2'], {q: C(IRON, int(q)) for q in '234'})
    rooms.plate(c, 24, 'mould', 2)


def pike_floor(c, worn):
    """Deck, not floor. Between two boards one sees where one would be."""
    rooms.boards(c, 151, [('mould', 3), ('mould', 3), ('mould', 2), ('mould', 3), ('oak', 2)], (7, 10), (44, 96), worn, .15)
    g = rng(152)
    yy, xx = grid_of(c)
    seam = (c.c == C('soot', 1)) | (c.c == C('soot', 0)) | (c.c == C('ink', 2))
    for _ in range(9):                                                        # a gap, and the mire through it
        y0, x, n = int(g.integers(6, c.h - 6)), int(g.integers(4, c.w - 34)), int(g.integers(12, 30))
        row = [y for y in range(y0 - 5, y0 + 6) if 0 <= y < c.h and len(set(c.c[y, x:x + n] // 8)) == 1 and (c.c[y, x:x + n] % 8 <= 1).mean() > .8]
        if row:
            y = row[0]; c.rect(x, y, x + n, y, C('pool', 1)); c.rect(x + 1, y + 1, x + n - 1, y + 1, C('pool', 2)); c.rect(x + 4, y + 1, x + 4 + n // 4, y + 1, C('pool', 4))
    edge = np.minimum(np.minimum(xx, c.w - 1 - xx), np.minimum(yy + 6, c.h - 1 - yy))
    damp = edge < noise(c.h, c.w, 8, 33) * 9 - 3.4
    c.fill(damp, 'moss', 1); c.fill(damp & (noise(c.h, c.w, 4, 8) > .5), 'moss', 2); c.fill(damp & ~move(damp, 1, 1) & (noise(c.h, c.w, 5, 2) > .45), 'moss', 3)


def hatch_water(frame):
    """His cellar, his larder and his company. Something slow goes by under it, and has right of way."""
    c, yy, xx, cx, y1 = piece(3, 2, 1)
    c.rect(1, 1, 48, y1, C('umber', 2)); c.rect(1, 1, 48, 1, C('umber', 4)); c.rect(1, 1, 1, y1, C('umber', 3)); c.rect(48, 2, 48, y1, C('umber', 0)); c.rect(1, y1 - 1, 48, y1, C('umber', 1)); c.rect(1, y1 - 2, 48, y1 - 2, C('umber', 3))
    for x in (3, 45):
        for y in (3, y1 - 4):
            c.dot(x, y, C(IRON, 4)); c.dot(x + 1, y + 1, C(IRON, 1))
    hole = (xx >= 5) & (xx <= 44) & (yy >= 4) & (yy <= y1 - 4)
    c.fill(hole, 'pool', 1); c.fill(hole & (yy > 13), 'pool', 2); c.fill(hole & (yy < 8), 'umber', 0); c.fill(hole & (yy < 7) & (xx % 9 < 7), 'umber', 1); c.fill(hole & (xx < 8), 'pool', 0)
    depth = noise(c.h, c.w, 10, 6, 3)
    c.fill(hole & (depth > .62) & (yy > 9), 'pool', 1)
    at = -26 + frame * 7                                                      # a long back, all of it, from one side to the other
    for i in range(34):
        x, half = at + i, 3.6 * np.sin(np.pi * min(1, (i + 2) / 30)) ** .6 if i < 28 else 1.4 + (i - 28) * .5
        y = 19 + 1.8 * np.sin((i + frame * 2) / 6.5)
        for v in range(int(np.floor(y - half)), int(np.ceil(y + half)) + 1):
            if 5 <= x <= 44 and 9 <= v <= y1 - 5:
                c.dot(x, v, C('pool', 0))
        if 5 <= x <= 44 and i % 4 == 1 and 4 < i < 28:
            c.dot(x, round(y - half * .5), C('reef', 2))
        if 5 <= x <= 44 and 3 < i < 27:
            c.dot(x, round(y - half + 1), C('tide', 1))
    for x, y, n in ((10, 12, 9), (28, 15, 11), (14, 24, 13), (32, 27, 8), (22, 10, 6)):
        a = x + (frame % 4 in (1, 2)) * 2 - (frame % 4 == 3); c.rect(a, y, a + n, y, C('pool', 4 if y < 20 else 3)); c.rect(a + 2, y + 1, a + n - 3, y + 1, C('pool', 3))
    c.map(37, y1 - 11, ['.44.', '4344', '4443', '.33.'], {q: C('leaf', int(q)) for q in '34'}); c.map(36, y1 - 12, ['p'], {'p': C('plaster', 5)})      # a lily pad, and what flowers on it
    c.map(8, y1 - 9, ['.3.', '343', '33.'], {q: C('leaf', int(q)) for q in '34'})
    for x in (20, 27):                                                        # two rungs, and then one's own judgement
        c.rect(x, 4, x + 1, 15, C('umber', 3 if x < 24 else 2))
    for y in (7, 11):
        c.rect(21, y, 27, y, C('umber', 4)); c.rect(21, y + 1, 27, y + 1, C('umber', 1))
    return c


def chair_rocking(frame):
    """It rocks by itself. There is a line tied to the arm, and a bell on the line."""
    c, yy, xx, cx, y1 = piece(1, 1, 18, 13)
    k = (1, 0, -1, 0)[frame % 4]
    ramp = 'timber'
    x0 = cx - 8
    q = lambda y: round(k * (y1 - y) / 13)                                    # what is high goes further
    lay(c, lambda n: ([n.rect(x0 + x, y1 - 2 - (abs(x - 7.5) > 5) - (abs(x - 7.5) > 7) - (k if x < 4 else -k if x > 11 else 0), x0 + x, y1 - 1 - (abs(x - 7.5) > 5) - (abs(x - 7.5) > 7) - (k if x < 4 else -k if x > 11 else 0), C(ramp, 3 if x < 8 else 2)) for x in range(0, 16)],))
    lay(c, lambda n: (rod(n, [(x0 + 4, y1 - 3), (x0 + 3 + q(y1 - 12), y1 - 12)], .8, ramp, 3), rod(n, [(x0 + 11, y1 - 3), (x0 + 11 + q(y1 - 12), y1 - 12)], .8, ramp, 2)))
    lay(c, lambda n: (rod(n, [(x0 + 11 + q(y1 - 12), y1 - 12), (x0 + 14 + q(y1 - 32), y1 - 31)], 1.2, ramp, 3), [n.rect(x0 + 8 + round((y1 - 12 - y) * .15) + q(y), y, x0 + 11 + round((y1 - 12 - y) * .15) + q(y), y, C('moss', 2 if y % 5 else 1)) for y in range(y1 - 28, y1 - 12)],
                      n.rect(x0 + 11 + q(y1 - 32), y1 - 32, x0 + 15 + q(y1 - 32), y1 - 31, C(ramp, 4))))
    lay(c, lambda n: (n.rect(x0 + 1 + q(y1 - 13), y1 - 14, x0 + 12 + q(y1 - 13), y1 - 12, C('moss', 3)), n.rect(x0 + 1 + q(y1 - 13), y1 - 12, x0 + 12 + q(y1 - 13), y1 - 12, C('moss', 1)), n.rect(x0 + 1 + q(y1 - 13), y1 - 14, x0 + 8 + q(y1 - 13), y1 - 14, C('moss', 4)), [n.rect(x0 + x + q(y1 - 13), y1 - 14, x0 + x + q(y1 - 13), y1 - 12, C('ivory', 3)) for x in (3, 8)]))
    a, b = x0 + 1 + q(y1 - 20), y1 - 20
    lay(c, lambda n: (n.rect(a, b, a + 12, b + 1, C(ramp, 4)), n.rect(a, b + 1, a + 12, b + 1, C(ramp, 2)), n.rect(a + 1, b + 2, a + 2, y1 - 15, C(ramp, 3))))
    tip = (x0 - 9 + q(y1 - 30), y1 - 28 + k)
    c.line(a + 3, b, *tip, C('hide', 4)); c.line(a + 3, b + 1, tip[0] + 2, tip[1] + 1, C('hide', 1))
    c.map(tip[0] - 1 + (frame % 4 == 1), tip[1] + 1, ['.9.', '998', '887', '.k.'], K)
    c.line(tip[0], tip[1] + 5, x0 - 10, y1 - 9, C('plaster', 3)); c.dot(x0 - 10, y1 - 9, C('madder', 3)); c.dot(x0 - 10, y1 - 8, C('madder', 2))
    return c


def lamp_kind(c, x, y, kind, on, frame):
    """Five lamps, from five boats."""
    glow = {'A': (C('gilt', 4), C('flame', 3 + (frame % 4 == 1))), 'B': (C('plaster', 5), C('flame', 4)), 'O': (C('gilt', 3), C('flame', 2))} if on else {'A': C('pool', 2), 'B': C('pool', 3), 'O': C('pool', 1)}
    rows, metal = {
        'round': (['..dc..', '.d..b.', '.dccb.', 'dOAAOc', 'dABBAc', 'dABBAc', 'dOAAOc', '.dccb.', 'dccccb'], IRON),
        'tall': (['.dc.', 'd..b', 'dccb', 'cABc', 'cABc', 'cABc', 'cABc', 'cOAc', 'dccb', 'cbbb'], 'gilt'),
        'horn': (['..d...', '..c...', '.dcb..', 'dcccb.', 'dOAAb.', 'dABAb.', 'dOAAb.', 'dcccbb'], 'umber'),
        'ship': (['..dc...', '.d..b..', 'dccccb.', '.dccb..', 'OAABBAO', 'OAABBAO', '.OAABO.', '.dccb..', 'dccccbb'], 'copper'),
        'tin': (['.dc.', 'dccb', 'd.cb', 'cc.b', 'd.cb', 'cc.b', 'dccb'], 'slate')}[kind]
    lay(c, lambda n: n.map(x, y, rows, {**{q: C(metal, t) for q, t in zip('bcd', (1, 3, 4))}, **glow}), line=('umber', 0))


def lanterns_row(frame):
    """One for every boat he has outlived. Two are lit, for whoever might be late."""
    c = Cel(74, 36)
    for x, y, kind, on in ((3, 10, 'round', True), (18, 11, 'tin', False), (31, 10, 'tall', False), (45, 10, 'ship', True), (61, 11, 'horn', False)):
        c.rect(x + 2, 8, x + 2, y, C(IRON, 3)); lamp_kind(c, x, y, kind, on, frame)
    return c


def window_frog(frame):
    """The frog was here first, and pays nothing either."""
    c, yy, xx = canvas(28, 34)
    arch = (np.abs(xx - 13.5) <= 10.5) & (yy >= 14 - 8.5 * np.sqrt(np.clip(1 - ((xx - 13.5) / 10.8) ** 2, 0, 1))) & (yy <= 26)
    c.fill(arch, 'water', 2); c.fill(arch & ~move(arch, 1, 1), 'water', 4); c.fill(arch & (xx > 22), 'water', 1)
    pane = (np.abs(xx - 13.5) <= 7.8) & (yy >= 14 - 5.8 * np.sqrt(np.clip(1 - ((xx - 13.5) / 8.2) ** 2, 0, 1))) & (yy <= 24)
    far = 17.5 + np.sin(xx / 2.1) * 1.2
    for m, day, night in ((pane, ('mist', 4), ('blue', 1)), (pane & (yy < 12), ('mist', 5), ('blue', 1)), (pane & (yy > far), ('fen', 4), ('blue', 0)), (pane & (yy > far + 2.4), ('fen', 3), ('ink', 2)), (pane & (yy > 21), ('pool', 3), ('blue', 1))):
        glass(c, m, day, night)
    c.map(8, 22, ['w.ww', '..w.'], {'w': (C('mist', 5), C('reef', 3))}); c.rect(13, 8, 14, 24, C('water', 3)); c.rect(14, 8, 14, 24, C('water', 1)); c.rect(6, 16, 21, 16, C('water', 3))
    c.rect(1, 25, 26, 28, C('umber', 3)); c.rect(1, 25, 26, 25, C('umber', 5)); c.rect(1, 28, 26, 28, C('umber', 0)); c.map(3, 28, ['3', '2', '2'], {'2': C('moss', 2), '3': C('moss', 3)}); c.map(5, 28, ['2', '1'], {'1': C('moss', 1), '2': C('moss', 2)})
    out_ = frame % 8 in (2, 3)
    lay(c, lambda n: n.map(18, 20, ['.4..4.', '.k44k.', '444443', '433333' if not out_ else '4lll33', '34..43' if not out_ else '3lll43'], {'k': INK, 'l': C('leaf', 5), '4': C('leaf', 4), '3': C('leaf', 3)}), line=('umber', 0))
    return c


def stove_pike(frame):
    """Brick as far as the brick went, then clay. The soup has been going since the bridge was built."""
    c, yy, xx, cx, y1 = piece(2, 1, 36)
    pipe(c, 20, 5, 22, IRON, 6, (12,))
    for x, ramp, h in ((18, 'madder', 0), (26, 'slate', 1)):                  # drying: they are a pair by now
        lay(c, lambda n: n.map(x, 14 + h, ['43.', '43.', '33.', '332', '.22'], {q: C(ramp, int(q)) for q in '234'}))
    brick = (xx >= 2) & (xx <= 31) & (yy >= 26) & (yy <= y1)
    c.fill(brick, 'tile', 0)
    for j, y in enumerate(range(26, y1 + 1, 4)):
        for x in range(2 - (j % 2) * 4, 32, 8):
            t = 1 + ((x + j * 3) % 5 == 0) + (x < 9); c.rect(max(2, x), y, min(31, x + 6), min(y1, y + 2), C('tile', t)); c.rect(max(2, x), y, min(31, x + 5), y, C('tile', t + 1))
    clay = brick & (noise(c.h, c.w, 9, 4) + (yy - 34) * .02 > .56)
    c.fill(clay, 'umber', 3); c.fill(clay & ~move(clay, 1, 1), 'umber', 4); c.shade(brick & (xx > 27), -1)
    c.fill(brick & (yy > y1 - 3) & (noise(c.h, c.w, 5, 6) > .4), 'moss', 2)
    c.rect(1, 23, 32, 25, C(IRON, 2)); c.rect(1, 23, 32, 23, C(IRON, 4)); c.rect(1, 25, 32, 25, C(IRON, 0))
    mouth = (np.abs(xx - 13.5) <= 7) & (yy <= y1 - 3) & (yy >= 30) & ~((yy < 34) & (np.hypot((xx - 13.5) / 7.6, (yy - 35) / 5) > 1))
    c.fill(grow(mouth), 'tile', 0); c.fill(mouth, 'soot', 0); glass(c, mouth & (np.hypot((xx - 13.5) / 8, (yy - y1 + 3) / 11) < 1), ('ember', 0), ('ember', 0))
    coals(c, 8, 19, y1 - 5, y1 - 3, frame, 51); fire(c, 13.5, y1 - 5, frame, .74)
    q = {**K, '3': C('amber', 2), '4': C('amber', 3)}
    lay(c, lambda n: n.map(4, 13, ['.cddccccccb.', 'c3434334343b', 'dcccccccccbb', 'dccccccccbba', 'dccccccccbba', 'dccccccccbba', '.cccccccbba.', '..cbbbbbaa..', '..b......a..'], q))
    lay(c, lambda n: rod(n, [(12, 14), (16, 6)], .7, 'hide', 4)); c.dot((6, 8, 10, 7, 9, 13)[frame % 6], 13, C('amber', 4)); c.map(7, 14 - (frame % 6 in (1, 2)), ['55'], {'5': C('leaf', 4)})
    return c


def bed_ferry():
    """The ferry's front half. It never touched bottom, and it does not now."""
    c, y1, x1 = bed_frame(10, 0, 'umber')
    yy, xx = grid_of(c)
    c.map(5, 6, ['....33...', '3.33443..', '33344k44.', '3.33443..', '....33...'], {'3': C('water', 2), '4': C('water', 4), 'k': INK})          # his name, as he writes it
    pillow(c, 4, 13, x1 - 2, 18); c.rect(3, 19, x1 - 1, 20, C('plaster', 3)); c.rect(3, 20, x1 - 1, 20, C('ivory', 1))
    blanket(c, 3, 21, x1 - 1, y1 - 6, 'moss', 2, 13, 3, ('ivory', 2))
    footboard(c, y1, x1, 'umber')
    c.rect(1, 12, 1, y1 - 7, C('umber', 5)); c.rect(x1 + 1, 12, x1 + 1, y1 - 7, C('umber', 3))                                                   # her gunwales
    for y in range(y1 - 5, y1 - 1):                                           # and her bow, where a bed has feet
        a = (y - y1 + 6); c.rect(1, y, a // 2, y, -1) if a > 2 else None
    lay(c, lambda n: n.map(x1 - 5, y1 - 8, ['.44.', '4..3', 'dccb', 'cccb', '.bb.'], {**K, '4': C('hide', 4), '3': C('hide', 2)}))                   # the bailer, in case
    return stand(c, 1, 2)


def eel_traps():
    """Willow, wide where one goes in, and narrow where one would like to go out."""
    c, yy, xx, cx, y1 = piece(2, 1, 9)
    def trap(n, x, y, long, fat):
        for i in range(long):
            half = fat * (1 - .74 * (i / long) ** 1.3)
            for b in range(int(round(y - half)), int(round(y + half)) + 1):
                d = (b - y) / max(.1, half); n.dot(x + i, b, C('hide', (4 if d < -.35 else 3 if d < .35 else 2) - (abs((d * 3.2) % 1 - .5) < .17) - 2 * (i % 6 == 4)))
        ring_ = ellipse(n.h, n.w, x, y, 2.3, fat + .6); n.fill(ring_, 'hide', 5); n.fill(ellipse(n.h, n.w, x + .3, y, 1.4, fat - .9), 'soil', 0)
        n.rect(x + long - 2, round(y - 1), x + long, round(y + 1), C('hide', 1)); n.rect(x + long - 1, round(y - 2), x + long - 1, round(y + 2), C('madder', 2))
    for x, y, long, fat in ((9, y1 - 19, 21, 3.2), (6, y1 - 13, 24, 3.7), (4, y1 - 5, 27, 4.6)):
        lay(c, lambda n: trap(n, x, y, long, fat))
    c.rect(4, y1, 30, y1, C('mould', 1))
    return stand(c, 2, 1)


def slate_fares():
    """What it costs to be taken across, for whoever is made like what."""
    c, yy, xx = canvas(28, 34)
    c.rect(1, 6, 26, 29, C('umber', 2)); c.rect(1, 6, 26, 6, C('umber', 4)); c.rect(1, 6, 1, 29, C('umber', 3)); c.rect(1, 29, 26, 29, C('umber', 0)); c.rect(3, 8, 24, 27, C('slate', 0)); c.rect(3, 8, 24, 8, C('ink', 2))
    q = {'w': C('plaster', 4), 'y': C('gilt', 4), 'x': C('gilt', 3), 't': C('leaf', 4)}
    coin = ['yy', 'yx']
    c.map(6, 9, ['.w.', 'www', 'www', '.w.', 'w.w'], q); c.map(14, 11, coin, q)
    c.map(4, 16, ['w......', 'wwwwwww', '.wwwww.', '.w...w.'], q); c.map(14, 17, coin, q); c.map(18, 17, coin, q)
    c.map(5, 21, ['ww..', '.w..', '.www', '.www', '..w.', '..w.'], q); c.map(13, 23, ['.ww.w', 'wwww.', '.ww.w'], q); c.map(20, 21, ['...t', '..t.', 't.t.', '.t..'], q)
    return hang(c, 1)


def table_pike(frame):
    """A thwart on two kegs. The jar is not to be shaken."""
    c, yy, xx, cx, y1 = piece(2, 1, 13)
    for x in (7, 26):
        drum(c, x, 19, y1, 4.4, .8, (23,), 'umber')
    top(c, 1, 14, 32, 20, 63, 2, 'umber', 3)
    c.shade((yy == 21), -1)
    lay(c, lambda n: (n.rect(5, 4, 14, 16, C('reef', 1)), n.rect(5, 4, 5, 15, C('reef', 3)), n.rect(14, 5, 14, 16, C('reef', 0)), n.rect(6, 2, 13, 3, C('hide', 3)), n.rect(6, 2, 10, 2, C('hide', 4)), n.rect(6, 16, 13, 16, C('reef', 0))), line=('ink', 1))
    x, y = [(8, 10), (9, 8), (11, 7), (12, 9), (11, 11), (9, 12)][frame % 6]
    halo = np.hypot(xx - x - .5, yy - y - .5)
    inside = (xx >= 6) & (xx <= 13) & (yy >= 5) & (yy <= 15)
    glass(c, inside, ('reef', 1), ('reef', 1)); glass(c, inside & (halo < 5), ('reef', 2), ('reef', 2)); glass(c, inside & (halo < 3), ('reef', 4), ('reef', 4)); glass(c, inside & (halo < 1.6), ('snow', 5), ('snow', 5))
    tail = [(6, 12), (8, 11), (9, 9), (11, 8), (12, 10), (11, 12)][frame % 6]; c.map(tail[0], tail[1], ['5'], {'5': (C('ice', 5), C('ice', 5))})
    c.map(6, 5, ['w', 'w', 'w'], {'w': (C('plaster', 5), C('ice', 4))})
    lay(c, lambda n: n.map(18, 12, ['cddddddb', '.ccccbb.', '..cbba..'], K), line=('umber', 0)); c.rect(19, 12, 24, 12, C('amber', 2))
    lay(c, lambda n: n.map(27, 10, ['.dc.', 'dccb', 'dccb', 'cbba'], K), line=('umber', 0))
    return c


def bell_ferry():
    """Ring for the ferry. It is thirty yards away, and so is the bell."""
    c, yy, xx, cx, y1 = piece(1, 1, 22)
    c.rect(7, 6, 10, y1, C('umber', 2)); c.rect(7, 6, 7, y1, C('umber', 4)); c.rect(10, 6, 10, y1, C('umber', 0)); c.rect(5, y1 - 3, 12, y1, C('umber', 2)); c.rect(5, y1 - 3, 12, y1 - 3, C('umber', 4)); c.rect(5, y1, 12, y1, C('umber', 0)); c.map(4, y1 - 1, ['.22.', '3223'], {q: C('moss', int(q)) for q in '23'})
    c.rect(3, 4, 14, 6, C('umber', 3)); c.rect(3, 4, 14, 4, C('umber', 5)); c.rect(3, 6, 14, 6, C('umber', 1))
    lay(c, lambda n: n.map(1, 8, ['..99..', '.9988.', '.9987.', '.9887.', '.9887.', '998877', '888777', '..77..'], K))
    c.line(4, 16, 4, 25, C('hide', 4)); c.map(3, 25, ['.4.', '434', '333', '3.3'], {q: C('hide', int(q)) for q in '34'})
    return stand(c, 1, 1)


def mat_reed():
    """Reeds, plaited green. It has gone the colour of tea."""
    c, yy, xx = canvas(60, 34)
    m = (xx >= 2) & (xx <= 57) & (yy >= 2) & (yy <= 31) & ~(((xx < 4) | (xx > 55)) & (yy % 3 == 0))
    c.fill(m, 'weed', 2); c.fill(m & ((xx // 5 + yy // 3) % 2 == 0), 'weed', 3); c.fill(m & (yy % 3 == 0), 'weed', 1)
    for y in (8, 25):
        c.fill(m & (yy >= y) & (yy < y + 2), 'water', 1)
    c.fill(m & (yy == 31), 'khaki', 0)
    return c, {'foot': [30, 33], 'cells': [3, 2], 'flat': True}


def pike():
    many = {f.__name__: [f(i) for i in range(n)] for f, n in ((hatch_water, 14), (chair_rocking, 4), (lanterns_row, 4), (window_frog, 8), (stove_pike, 6), (table_pike, 6))}
    window, facts = hang(many['window_frog'], 1, fps=2)
    return {'hatch_water': stand(many['hatch_water'], 3, 2, fps=2), 'chair_rocking': stand(many['chair_rocking'], 1, 1, fps=2), 'stove_pike': stand(many['stove_pike'], 2, 1, flame=[13, 42], burns='hearth', steam=[9, 11]),
            'lanterns_row': (many['lanterns_row'], {'foot': [37, 35], 'cells': [4, 0], 'hung': True, 'flame': [6, 15], 'flame2': [48, 15]}), 'window_frog': (window, dict(facts, panes=[8, 11, 17, 16])),
            'table_pike': stand(many['table_pike'], 2, 1, flame=[10, 10], burns='ice', fps=3), 'bed_ferry': bed_ferry(), 'covers_ferry': bedclothes(bed_ferry, 5, 16, 21, 36, ('plaster', 3)),
            **{f.__name__: f() for f in (eel_traps, slate_fares, bell_ferry, mat_reed)}}


# ---- the hut on the mire: let, since the spring, to a heron


def mire_wall(c):
    """Boards gone the green of the water, under a coat of cream somebody was proud of. The ivy has asked nobody."""
    g, y = rng(170), 5
    for h in (7, 7, 7, 6):
        x = -int(g.integers(0, 40))
        while x < c.w:
            n = int(g.integers(40, 90)); t = 2 + (g.random() < .25)
            c.rect(x, y, x + n - 1, y + h - 2, C('weed', t)); c.rect(x, y, x + n - 1, y, C('weed', t + 1)); c.rect(x, y + h - 1, x + n - 1, y + h - 1, C('weed', 0)); c.rect(x + n - 1, y, x + n - 1, y + h - 2, C('weed', 1)); c.dot(x + 2, y + 3, C('weed', 0))
            strokes(c, x + 1, y + 1, x + n - 2, y + h - 2, int(g.integers(9999)), 70, (7, 18), .3)
            x += n
        y += h
    yy, xx = grid_of(c)
    coat = (noise(c.h, c.w, 15, 71, 8) + (18 - yy) * .016 > .47) & (yy > 5) & (yy < 30)
    t = c.c % 8
    c.c = np.where(coat, C('linen', 0) + np.clip(t + 2, 2, 4), c.c)
    c.fill(coat & ~move(coat, 0, -1), 'weed', 1); c.fill(coat & ~move(coat, 0, 1) & (t > 1), 'linen', 5)
    wet = (yy > 30 - noise(c.h, c.w, 9, 7)[3:4, :] * 8) & (yy <= 31)
    c.fill(wet, 'moss', 1); c.fill(wet & ~move(wet, 0, 1), 'moss', 3)
    for x0, y0, way, n in ((0, 6, 1, 34), (c.w - 1, 8, -1, 22), (2, 14, 1, 14)):  # the ivy, along the beam and down
        x, y = x0, y0
        for i in range(n):
            x += way; y = min(24, max(5, y + int(g.choice([0, 0, 1, -1])))); c.dot(x, y, C('soil', 1))
            if i % 2 == 0:
                a, b = x, y + int(g.integers(-1, 3)); q = int(g.integers(1, 4)); c.map(a, b, ['.3.', '343', '.2.'], {'2': C('leaf', q - 1), '3': C('leaf', q), '4': C('leaf', q + 1)})
    c.rect(0, 31, c.w - 1, 31, C('weed', 0)); rooms.plate(c, 34, 'weed', 2)


def mire_floor(c, worn):
    """Dust, but for where they danced: round the table, twice, and out by the door."""
    rooms.boards(c, 181, [('weed', 2), ('weed', 2), ('drift', 2), ('weed', 1)], (7, 10), (40, 88), None, .16)
    yy, xx = grid_of(c)
    for x0, y0, a, b, seed in ((8, 86, 24, 17, 3), (152, 26, 19, 14, 5)):     # where it has let go, and what came up
        d = np.hypot((xx - x0) / a, (yy - y0) / b) + (noise(c.h, c.w, 7, seed) - .5) * .5
        c.fill(d < 1.12, 'weed', 0); c.fill(d < 1, 'pool', 1); c.fill((d < .86), 'pool', 2); c.fill((d < .8) & (yy % 5 == 1) & (noise(c.h, c.w, 6, seed + 1) > .5), 'pool', 4)
        edge = (d < 1.2) & (d >= 1.05) & (noise(c.h, c.w, 5, seed + 2) > .42); c.fill(edge, 'moss', 2); c.fill(edge & ~move(edge, 1, 1), 'moss', 3)
    trail = [(round(112 + 43 * np.cos(np.radians(a))), round(63 + 27 * np.sin(np.radians(a))), a + 90) for a in range(-150, 210, 24)]
    trail += [(68 - i * 3, 72 + i * 5, 115) for i in range(1, 5)]
    for i, (x, y, a) in enumerate(trail):                                     # his flat, hers with a heel
        dx, dy = np.cos(np.radians(a)), np.sin(np.radians(a))
        for side, tone in ((-3.4, 0), (3.4, 1)):
            u, v = x - dy * side + dx * (i % 2) * 2, y + dx * side * .8 + dy * (i % 2) * 2
            for k in range(-2, 3):
                if tone and k == 0:
                    continue
                p, q = round(u + dx * k), round(v + dy * k)
                if 0 <= p < c.w - 1 and 0 <= q < c.h:
                    c.dot(p, q, C('soil', 1)); c.dot(p + (abs(dy) >= abs(dx)), q + (abs(dy) < abs(dx)) if q + 1 < c.h else q, C('soil', 1))


HERON_HEAD = ['.......kkkk.......', '.....wwwwkkkk.....', 'yyyyywwewww..kkk..', '..zzzzwwwww.....k.', '.......wwww.......']
HERON = ['........www.......', '........wwg.......', '.......wwg........', '......wwg.........', '......wwg.........', '......wwgg........', '.......wwggss.....', '.......wkwgssss...', '........wkssssss..', '........wwstssssss', '.........wsttssssd', '.........wssttttdd', '..........sssstttd', '...........ssssddd', '............dssddk',
         '.............ddkk.', '.............ll.k.', '.............l....', '.............l....', '............ll....', '.............l....', '.............l....', '............lll...']
PLUMES = {'k': C('ink', 1), 'w': C('plaster', 4), 'g': C('ash', 3), 's': C('slate', 3), 't': C('slate', 4), 'd': C('slate', 1), 'y': C('gilt', 4), 'z': C('gilt', 2), 'l': C('khaki', 3), 'e': C('gilt', 5)}


def nest_heron(frame):
    """A good double bed. He has had it done up. He is standing in the middle of it on one leg, and considers the matter closed."""
    c, yy, xx, cx, y1 = piece(2, 2, 26)
    brass, dull = {q: C('gilt', int(q)) for q in '01234'}, C('gilt', 1)
    for x in (2, 30):                                                         # brass, once
        c.rect(x, 20, x + 1, y1, C('gilt', 2)); c.rect(x, 20, x, y1, C('gilt', 3)); c.map(x - 1, 17, ['.33.', '3432', '2321'], brass)
    c.rect(3, 23, 30, 24, C('gilt', 2)); c.rect(3, 23, 30, 23, C('gilt', 3))
    for x in range(7, 28, 5):
        c.rect(x, 25, x, 36, C('gilt', 2)); c.rect(x + 1, 25, x + 1, 36, C('gilt', 0))
    quilt = (yy >= 38) & (yy <= y1 - 5) & (xx >= 3) & (xx <= 30)
    c.fill(quilt, 'plaster', 3)
    for j in range(5):
        for i in range(7):
            ramp, t = (('madder', 1), ('ivory', 3), ('water', 1), ('ivory', 2))[(i + j * 3) % 4]; m = quilt & ((xx - 3) // 4 == i) & ((yy - 38) // 4 == j); c.fill(m, ramp, t); c.fill(m & ((xx - 3) % 4 == 3), ramp, max(0, t - 1))
    c.shade(quilt & (xx > 25), -1)
    straw = np.hypot((xx - 16.5) / 15.2, (yy - 41) / 7.6) + (noise(c.h, c.w, 5, 9) - .5) * .22
    c.fill(straw < 1, 'thatch', 1)
    g = rng(77)
    for _ in range(150):                                                      # reed by reed, round and round
        a, r = g.random() * 2 * np.pi, .42 + g.random() * .62
        x, y = 16.5 + 14.6 * r * np.cos(a), 41 + 7.2 * r * np.sin(a)
        n, dx, dy = int(g.integers(4, 8)), -np.sin(a), np.cos(a) * .42
        t = 3 if (np.cos(a) < .3 and np.sin(a) < .4) else 2
        t += g.random() < .22
        for k in range(n):
            u, v = round(x + dx * k), round(y + dy * k)
            if 2 <= u <= 31 and 32 <= v <= 50:
                c.dot(u, v, C('thatch' if g.random() < .85 else 'khaki', min(4, t)))
    c.fill(np.hypot((xx - 16.5) / 7.6, (yy - 40) / 2.9) < 1, 'soil', 1); c.fill((np.hypot((xx - 16.5) / 7.6, (yy - 40) / 2.9) < 1) & (yy > 40), 'thatch', 1)
    c.rect(2, y1 - 6, 31, y1 - 5, C('gilt', 2)); c.rect(2, y1 - 6, 31, y1 - 6, C('gilt', 3)); c.rect(3, y1 - 4, 30, y1 - 1, C('ink', 0))
    for x in range(7, 28, 5):
        c.rect(x, y1 - 4, x, y1 - 1, dull)
    c.rect(2, y1 - 1, 31, y1 - 1, C('gilt', 1))
    for x in (2, 30):
        c.rect(x, y1 - 8, x + 1, y1, C('gilt', 2)); c.rect(x, y1 - 8, x, y1, C('gilt', 3)); c.map(x - 1, y1 - 10, ['.33.', '3432'], brass)
    head = [(0, 0), (0, 0), (0, 0), (0, 1), (0, 1), (1, 1), (1, 1), (0, 0)][frame % 8]
    blink = frame % 8 in (2, 5)
    lay(c, lambda n: (n.map(4, 15, HERON, PLUMES), n.map(4 + head[0], 10 + head[1], HERON_HEAD, {**PLUMES, 'e': C('ash', 3) if blink else PLUMES['e']})), line=('ink', 0))
    if not blink:
        c.dot(4 + head[0] + 7, 10 + head[1] + 2, INK)
    return c


def reeds_in(kind):
    """They came up through the floor, and nobody told them."""
    def one(frame):
        c, yy, xx, cx, y1 = piece(1, 1, (22, 28, 14)[kind], 3)
        g = rng(200 + kind)
        c.fill(np.hypot((xx - cx) / 8.6, (yy - y1 + 2) / 3) < 1, 'pool', 1); c.fill((np.hypot((xx - cx) / 8.6, (yy - y1 + 2) / 3) < 1) & (yy == y1 - 3), 'pool', 3)
        blades = sorted(((int(g.integers(4, c.w - 5)), int(g.integers(12, c.h - 6)), float(g.normal(0, 2.4))) for _ in range((9, 11, 8)[kind])), key=lambda b: -b[1])
        for i, (x, high, lean) in enumerate(blades):
            sway = (0, 1, 1, 0)[(frame + i // 3) % 4]
            for k in range(high):
                v = k / high; u = x + (lean + sway) * v * v
                c.dot(round(u), y1 - 2 - k, C('leaf', 5 if v > .8 else 4 if v > .4 else 3 if i % 2 else 2)); c.dot(round(u) + 1, y1 - 2 - k, C('leaf', 3 if v > .4 else 2)) if v < .6 else None
            if i in (0, 2, 5) and kind != 2:                                  # bulrushes
                u, v = round(x + lean + sway), y1 - 2 - high; c.rect(u - 1, v, u + 1, v + 6, C('umber', 2)); c.rect(u - 1, v, u - 1, v + 5, C('umber', 3)); c.rect(u + 1, v + 1, u + 1, v + 6, C('umber', 1)); c.rect(u, v - 2, u, v - 1, C('khaki', 4))
        return c
    return stand([one(i) for i in range(4)], 1, 1, fps=3)


def table_two(frame):
    """Laid for two. The candles went down on their own; somebody sees to the lamp."""
    c, yy, xx, cx, y1 = piece(2, 2, 9)
    c.rect(14, 26, 18, y1 - 2, C('timber', 2)); c.rect(14, 26, 14, y1 - 2, C('timber', 4)); c.rect(18, 26, 18, y1 - 2, C('timber', 0))
    lay(c, lambda n: (n.rect(9, y1 - 2, 23, y1 - 1, C('timber', 2)), n.rect(9, y1 - 2, 18, y1 - 2, C('timber', 4)), n.map(7, y1 - 2, ['33', '22'], K), n.map(24, y1 - 2, ['22', '11'], K)))
    lid = ellipse(c.h, c.w, 16.5, 16, 15.2, 7.4)
    fall = np.zeros_like(lid)
    for k in range(1, 9):                                                     # the cloth, down to where it was ironed
        fall |= move(lid, 0, k)
    fold = np.array([3, 4, 4, 3, 2, 3, 4, 3, 3, 2])[(xx + (yy > 24)) % 10]
    c.fill(fall & (yy > 14), 'linen', 0); c.fill(fall & (yy > 14), 'plaster', np.where(fold > 2, fold - 1 + (xx < 14), 1)); hem = fall & ~move(fall, 0, -2); c.fill(hem & (xx % 4 < 2), 'plaster', 1); c.fill(fall & ~move(fall, 0, -4) & move(fall, 0, -3), 'water', 1)
    c.fill(lid, 'plaster', 4); c.fill(lid & (xx > 23), 'plaster', 3); c.fill(lid & ~move(lid, 1, 1), 'plaster', 5); c.fill(ellipse(c.h, c.w, 16.5, 16, 12.8, 5.9) & ~ellipse(c.h, c.w, 16.5, 16, 12, 5.3), 'water', 2)
    for x, y in ((3, 14), (22, 14)):
        plate_ = ellipse(c.h, c.w, x + 3.5, y + 2, 4.2, 2.4); c.fill(move(plate_, 0, 1), 'mist', 2); c.fill(plate_, 'mist', 4); c.fill(plate_ & ~move(plate_, 1, 1), 'plaster', 5); c.fill(ellipse(c.h, c.w, x + 3.5, y + 2, 2.2, 1.1), 'mist', 3)
    for x in (9, 23):
        c.map(x, 7 + (x > 9) * 2, ['m.m', 'mWm', '.m.', '.m.', 'mmm'], {'m': C('mist', 5), 'W': C('wine', 3)})
    c.map(12, 20, ['999', '.8.', '.8.'], {q: C('gilt', int(q) - 5) for q in '89'}); c.map(18, 20, ['9.9', '989', '.8.'], {q: C('gilt', int(q) - 5) for q in '89'})
    lit = [('-', '~'), ('~', '~'), ('-', '+'), ('~', '-')][frame % 4]
    lay(c, lambda n: n.map(13, 3, ['..pp..', '.p..q.', '.p-+q.'.replace('-', lit[0]), 'p.~~.q', '.p-~q.'.replace('-', lit[1]), '.9887.', '..87..', '.9887.', '998877', '988776', '.7776.'], K), line=('timber', 1))
    return c


def chair_fallen():
    """It went over backwards, and was not missed."""
    c, yy, xx, cx, y1 = piece(1, 1, 0, 4)
    lay(c, lambda n: (rod(n, [(8, y1 - 9), (22, y1 - 7)], .9, 'timber', 3), rod(n, [(8, y1 - 2), (23, y1 - 2)], .9, 'timber', 3), [n.rect(x, y1 - 8, x + 1, y1 - 2, C('timber', t)) for x, t in ((13, 3), (17, 2), (21, 3))]))
    lay(c, lambda n: (n.rect(6, y1 - 12, 9, y1 - 1, C('khaki', 2)), n.rect(6, y1 - 12, 6, y1 - 1, C('khaki', 4)), [n.dot(7 + y % 2, y, C('khaki', 1)) for y in range(y1 - 11, y1 - 1)], n.rect(9, y1 - 12, 9, y1 - 1, C('timber', 1))))
    lay(c, lambda n: (rod(n, [(5, y1 - 11), (2, y1 - 13)], .8, 'timber', 4), rod(n, [(5, y1 - 2), (2, y1 - 3)], .8, 'timber', 3)))
    return stand(c, 1, 1)


def garland_party():
    """Paper lanterns on a string, from whatever it was they were so pleased about. Two have never gone out."""
    def one(frame):
        c = Cel(70, 36)
        line = lambda x: 7 + round(3.6 * abs(np.sin((x - 2) / 65 * np.pi * 2)))
        for x in range(2, 68):
            c.dot(x, line(x), C('hide', 4)); c.dot(x, line(x) + 1, C('soil', 1))
        for i, (x, ramp, on) in enumerate(((7, 'madder', False), (19, 'gold', True), (32, 'water', False), (45, 'tile', True), (58, 'leaf', False))):
            y = line(x) + 2; ramp_ = {q: C(ramp, int(q)) for q in '01234'}
            if on:
                ramp_ = {q: (C(ramp, int(q) + 1), C('flame', min(4, int(q) + (frame % 4 == i % 4)))) for q in '01234'}
            lay(c, lambda n: n.map(x - 4, y, ['..000..', '.33221.', '3443221', '2332110', '3443221', '2332110', '.33221.', '..000..', '...0...'], ramp_), line=('soil', 0))
        return c
    return [one(i) for i in range(4)], {'foot': [35, 35], 'cells': [4, 0], 'hung': True, 'flame': [18, 15], 'flame2': [44, 15]}


def hat_nail():
    """Up where nobody reaches. It was thrown, and it is a very good throw."""
    c, yy, xx = canvas(20, 34)
    c.rect(12, 7, 13, 8, C(IRON, 4)); c.dot(13, 8, C(IRON, 1))
    lay(c, lambda n: n.map(2, 7, ['.....344....', '....34433...', '...3444332..', '...3443332..', '..777766666.', '..344333322.', '34443333222.', '.33333322221', '...2222211..'], {**{q: C('hide', int(q)) for q in '1234'}, '7': C('madder', 3), '6': C('madder', 1)}))
    lay(c, lambda n: n.map(3, 3, ['..5', '.54', '54.', '4..'], {q: C('mist', int(q)) for q in '45'}))                                         # the feather is somebody else's
    return hang(c, 1)


def window_mire():
    """It does not shut. There is no longer an inside for it to keep."""
    c, yy, xx = canvas(34, 34)
    c.rect(4, 6, 29, 27, C('linen', 4)); c.rect(4, 6, 29, 6, C('linen', 5)); c.rect(4, 6, 4, 27, C('linen', 5)); c.rect(29, 7, 29, 27, C('linen', 2)); c.rect(4, 27, 29, 27, C('linen', 2))
    pane = (xx >= 7) & (xx <= 26) & (yy >= 9) & (yy <= 24)
    hill = 18 + np.sin(xx / 3.2) * 1.6
    for m, day, night in ((pane, ('mist', 4), ('blue', 1)), (pane & (yy < 13), ('mist', 5), ('blue', 1)), (pane & (yy > hill), ('fen', 4), ('blue', 0)), (pane & (yy > hill + 2.6), ('fen', 3), ('ink', 2)), (pane & (yy > 22), ('pool', 3), ('blue', 1))):
        glass(c, m, day, night)
    c.map(20, 10, ['.pp.', 'pppp', 'pppp', '.pp.'], {'p': (C('mist', 5), C('gilt', 5))}); c.map(21, 23, ['ww'], {'w': (C('mist', 5), C('gilt', 4))})
    for x in (9, 12, 24):                                                     # bulrushes, looking in
        c.map(x, 15 + x % 4, ['1', '1', '1', '2', '2', '2', '2', '2'][:25 - (15 + x % 4)], {'1': (C('umber', 1), C('ink', 0)), '2': (C('leaf', 2), C('ink', 0))})
    c.rect(16, 8, 17, 25, C('linen', 4)); c.rect(17, 8, 17, 25, C('linen', 2)); c.rect(7, 16, 26, 16, C('linen', 3)); c.rect(2, 26, 31, 29, C('linen', 3)); c.rect(2, 26, 31, 26, C('linen', 5)); c.rect(2, 29, 31, 29, C('linen', 1))
    g = rng(31)
    for x, y in ((3, 9), (4, 13), (3, 17), (6, 7), (10, 6), (4, 21), (14, 7), (5, 25), (9, 27), (13, 28)):
        q = int(g.integers(2, 5)); lay(c, lambda n: n.map(x - 1, y - 1, ['.3.', '343', '.2.'], {'2': C('leaf', q - 1), '3': C('leaf', q), '4': C('leaf', q + 1)}), line=('leaf', 0))
    out, facts = hang(c, 2)
    return out, dict(facts, panes=[9, 11, 20, 16], moon=True)


def pot_lily(frame):
    """Under the drip. It has made the best of it."""
    c, yy, xx, cx, y1 = piece(1, 1, 5, 1)
    lay(c, lambda n: n.map(3, y1 - 9, ['.44333322221.', '4433333222211', '4433333222211', '4333332222111', '.33333222211.', '.33332222111.', '..333222211..', '...22221111..'], {q: C('copper', int(q)) for q in '1234'}))
    c.rect(1, y1 - 7, 2, y1 - 5, C('copper', 3)); c.rect(16, y1 - 7, 17, y1 - 5, C('copper', 1))
    rim = ellipse(c.h, c.w, 9.5, y1 - 10, 7.4, 2.8)
    c.fill(rim, 'copper', 4); c.fill(ellipse(c.h, c.w, 9.5, y1 - 9.8, 6.2, 2), 'pool', 2); c.rect(5, y1 - 10, 7, y1 - 10, C('pool', 4))
    lay(c, lambda n: (n.map(9, y1 - 11, ['.4443', '44433', '.333.'], {q: C('leaf', int(q)) for q in '34'}), n.map(7, y1 - 15, ['..w..', 'w.w.w', 'wwyww', '.wyw.', '..v..'], {'w': C('plaster', 5), 'y': C('gilt', 4), 'v': C('plaster', 3)})), line=('leaf', 0))
    drop = (frame % 6)
    if drop < 4:
        c.rect(5, 1 + drop * 3, 5, 2 + drop * 3, C('mist', 5))
    else:
        c.map(3, y1 - 12, ['p...p', '.p.p.'] if drop == 4 else ['.....', 'p...p'], {'p': C('mist', 5)})
    return c


def boot_one():
    """A left one. Wherever the other is, it is dancing."""
    c, yy, xx, cx, y1 = piece(1, 1, 0)
    lay(c, lambda n: n.map(4, y1 - 11, ['.4433..', '.4332..', '.4332..', '.4332..', '.4332..', '.43332.', '.443332.', '44333332', '43333322', '22222221', '11.1111.'], {q: C('boot', int(q)) for q in '1234'}))
    lay(c, lambda n: n.map(3, y1 - 13, ['.3.4.', '343.3', '.3.3.'], {q: C('leaf', int(q)) for q in '34'}), line=('leaf', 0)); c.dot(8, y1 - 7, C('gilt', 3))
    return stand(c, 1, 1)


def fish_six():
    """Six, by size, on a clean board. Rent."""
    c, yy, xx, cx, y1 = piece(2, 1, -4)
    top(c, 1, 4, 32, 9, 88, 1, 'weed', 3)
    x = 3
    for n, ramp in ((3, 'slate'), (3, 'tide'), (4, 'slate'), (4, 'slate'), (5, 'tide'), (6, 'slate')):
        c.rect(x, 5, x + 1 + (n > 4), 5 + n - 2, C(ramp, 4)); c.rect(x + 1 + (n > 4), 5, x + 1 + (n > 4), 5 + n - 2, C(ramp, 2)); c.dot(x, 5, INK); c.map(x - (n < 5), 5 + n - 1, ['1.1'] if n > 3 else ['11'], {'1': C(ramp, 3)})
        x += 4 + (n > 3) + (n > 5)
    return stand(c, 2, 1)


def fiddle_case():
    """The case is here. The fiddle is not."""
    c, yy, xx, cx, y1 = piece(1, 1, 8, 5)
    lid = poly(c.h, c.w, [(3, 3), (10, 2), (14, 4), (18, 2), (24, 4), (25, 10), (18, 12), (14, 10), (10, 12), (3, 10)])
    lay(c, lambda n: (n.fill(lid, 'boot', 2), n.fill(lid & ~move(lid, 1, 1), 'boot', 4), n.fill(move(lid, 0, 0) & (np.hypot((xx - 14) / 9.5, (yy - 7) / 3.2) < 1), 'madder', 1)))
    box = poly(c.h, c.w, [(3, 12), (10, 11), (14, 13), (18, 11), (24, 13), (25, 19), (18, 21), (14, 19), (10, 21), (3, 19)])
    lay(c, lambda n: (n.fill(move(box, 0, 2), 'boot', 1), n.fill(box, 'boot', 3), n.fill(box & move(box, 1, 1) & move(box, -1, -1), 'madder', 2), n.fill(ellipse(c.h, c.w, 8.5, 16, 3.6, 2.6) | ellipse(c.h, c.w, 14, 16, 3, 2) | ((yy >= 15) & (yy <= 16) & (xx >= 16) & (xx <= 22)), 'madder', 0)))
    c.map(19, 18, ['9'], K); c.line(5, 20, 9, 18, C('gold', 3))
    return stand(c, 1, 1)


def mire():
    nests, tables, pots = ([f(i) for i in range(n)] for f, n in ((nest_heron, 8), (table_two, 4), (pot_lily, 6)))
    return {'nest_heron': stand(nests, 2, 2, fps=2), 'table_two': stand(tables, 2, 2, flame=[16, 6], reach=96), 'pot_lily': stand(pots, 1, 1, fps=5), 'garland_party': garland_party(),
            **{'reeds_in_%d' % (k + 1): reeds_in(k) for k in range(3)}, **{f.__name__: f() for f in (chair_fallen, hat_nail, window_mire, boot_one, fish_six, fiddle_case)}}


LOOKS = {  # its wall, its floor, what the other walls' tops are made of
    'hut_salt': (salt_wall, salt_floor, 'drift'),
    'hut_black': (black_wall, black_floor, 'cocoa'),
    'hut_grey': (grey_wall, grey_floor, 'timber'),
    'hut_frost': (frost_wall, frost_floor, 'oak'),
    'stilts_pike': (pike_wall, pike_floor, 'cocoa'),
    'stilts_mire': (mire_wall, mire_floor, 'weed'),
}
SHELLS = {  # look, the room's cells, its fires (px from the inner wall's left end), the cells feet go to, its door's column
    'hut_salt': ('hut_salt', 15, 10, [84], [(6, 3), (3, 4), (10, 4)], 7),
    'hut_black': ('hut_black', 15, 10, [88], [(6, 4), (3, 5), (9, 5)], 10),
    'hut_grey': ('hut_grey', 15, 11, [90], [(8, 4), (5, 7), (11, 5)], 9),
    'hut_frost': ('hut_frost', 14, 10, [76], [(6, 5), (3, 4), (9, 4)], 8),
    'stilts_pike': ('stilts_pike', 15, 11, [128], [(9, 4), (4, 5), (11, 6)], 11),
    'stilts_mire': ('stilts_mire', 14, 10, [], [(7, 4), (5, 5), (8, 7)], 5),
}


def everything():
    rooms.LOOKS.update(LOOKS)
    rooms.SHELLS.update(SHELLS)
    return {**{name: rooms.shell(name) for name in SHELLS}, **salt(), **black(), **grey(), **frost(), **pike(), **mire()}


if __name__ == '__main__':
    pack('indoors_wilds', everything())
