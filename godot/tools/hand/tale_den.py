"""The Night Guard (features/tale_den): the pale stones chalked in the street, the goose and her nest, the hatch by the Town Hall; and under it the
children's den, a cellar as tall as a grown-up's knees: one lantern, a crate, blankets, a slot of window at the height of everybody's boots.

python -B tale_den.py: draws them all again from nothing: tale_den.png and indoors_den.png, each with its _lit.png and .json."""
import rooms
from furniture import *
from masonry import grid_of
from rooms import earth, nudge, plate, stones
from things_court import FEATHERS, GOOSE, HONK
from things_village import done, lay, tuft

CHALK = C('plaster', 5)


# ==== in the street

def slab(seed, ring=False, sunk=0):
    """A light paving stone, and the line of chalk a child has run round it. `ring`: one that bites. `sunk`: how far it has gone under."""
    c, yy, xx = canvas(20, 18)
    g = rng(seed)
    pts = [(3 + g.integers(0, 2), 4), (9, 3 + g.integers(0, 2)), (16, 3 + g.integers(0, 2)), (17, 9), (16 - g.integers(0, 2), 14), (10, 15 - g.integers(0, 2)), (3, 14), (2, 9)]
    m = poly(18, 20, pts)
    t = (4, 2, 1)[sunk]
    c.fill(m, 'stone' if sunk else 'pale', t); c.fill(m & ~move(m, 1, 1), 'stone' if sunk else 'pale', min(5, t + 1)); c.fill(m & ~move(m, -1, -1), 'stone' if sunk else 'pale', max(0, t - 1))
    if sunk < 2:
        c.fill(m & ~move(m, 0, -1), 'stone', 1)
        x, y = int(g.integers(5, 9)), int(g.integers(6, 9))
        c.line(x, y, x + 3, y + 2, C('stone' if sunk else 'pale', max(0, t - 1))); c.dot(x + 5, y + 5, C('stone' if sunk else 'pale', max(0, t - 1)))
    if not sunk:
        edge = grow(m) & ~m
        c.fill(edge & ((xx * 3 + yy * 5 + seed) % 11 > 1), 'plaster', 5)
    if ring:
        r = np.hypot((xx - 9.5) / 5.4, (yy - 9) / 4.2)
        c.fill((r < 1.12) & (r > .74) & ((xx + yy * 2) % 9 > 0), 'madder', 2)
        c.fill((r < .30), 'madder', 2)
    return c, {'foot': [10, 9]}


def goal(seed):
    """Home: three rings of chalk, a child's, none of them closed."""
    c, yy, xx = canvas(28, 22)
    r = np.hypot((xx - 13.5) / 11.5, (yy - 10.5) / 8.4) + (noise(22, 28, 7, seed) - .5) * .12
    c.fill(((np.abs(r - .95) < .06) | (np.abs(r - .58) < .07)) & ((xx * 5 + yy * 3) % 13 > 1), 'plaster', 5)
    return c, {'foot': [14, 11]}


PLAIN = ['........WWW......', '.......WWWWWw....'] + GOOSE[4:]


def goose(pose, i=0):
    """The one Pip means. `pose`: on her nest looking away, something heard, looking; or up and coming."""
    c, yy, xx = canvas(34, 32)
    g = 27
    if pose == 'run':
        up = i % 2
        rows = ['....W.................', '..WWWW................', '.WWWWWWWWW............', '.vWwwwWWWWWW....WWW...', '..WWwwwwWWWWWWWWWWkW..', '...vwwwwwwwWWWWWWWWOOo', '....vvwwvvv...wwwwoqq.']
        if i in (1, 3):
            rows[4:7] = ['..WWwwwwWWWWWWWWWWkWO.', '...vwwwwwwwWWWWWWWOOo.', '....vvwwvvv...wwwwqqoo']
        y = g - 11 - up
        wing = poly(32, 34, [(8, y + 4), (17, y + 4), (12 - i, y - 8 + i % 2 * 3), (5 - i % 2, y - 6)])
        lay(c, lambda n: (n.fill(wing, 'snow', 4), n.fill(wing & (xx < 9), 'snow', 3), n.fill(wing & ((xx + yy) % 4 == 0) & (yy < y), 'snow', 2)))
        lay(c, lambda n: n.map(4, y, rows, FEATHERS))
        for k, x in enumerate((11, 15)):
            dx = ((-3, 3), (0, 0), (3, -3), (0, 0))[i % 4][k]
            c.line(x, y + 7, x + dx, g - 1, C('amber', 2)); c.rect(x + dx, g, x + dx + 2, g, C('amber', 3))
        ink(c)
        return c
    if pose == 'stand':
        lay(c, lambda n: n.map(6, 9 - i, PLAIN[:14], FEATHERS))
        for x in (12, 16):
            c.line(x, 23 - i, x, g - 1, C('amber', 2)); c.rect(x, g, x + 2, g, C('amber', 3))
        ink(c)
        return c
    straw = (np.hypot((xx - 14) / 12.5, (yy - 23) / 4.6) + (noise(32, 34, 4, 3) - .5) * .25 < 1)
    lay(c, lambda n: (n.fill(straw, 'thatch', 2), n.fill(straw & (yy < 21), 'thatch', 1), n.fill(straw & (xx < 9) & (yy > 20), 'thatch', 3)))
    top = {'away': 7, 'up': 4, 'look': 5, 'gone': None}[pose]
    rows = list(PLAIN)
    if pose == 'look' and i:
        rows[1:5] = HONK
    top is None or lay(c, lambda n: (n.map(6, top, rows[:9], FEATHERS), [n.map(6, y, [rows[7]], FEATHERS) for y in range(top + 9, 14)], n.map(6, 14, rows[8:14], FEATHERS)))
    brim = straw & (yy > 21)
    lay(c, lambda n: (n.fill(brim, 'thatch', 3), n.fill(brim & (xx > 18), 'thatch', 2), n.fill(brim & (yy > 25), 'thatch', 1)))
    for a in range(9):
        x = 3 + a * 23 // 8
        c.line(x, 23 + a % 3, x + (-3 if a % 2 else 3), 21 + a % 2 * 4, C('thatch', 4 if a % 3 else 5))
    ink(c)
    tuft(c, 28, g, 2)
    return c


def feather():
    c, yy, xx = canvas(14, 12)
    c.map(2, 2, ['......WW', '...WWWWw', '..WWwWw.', '.WWWww..', '.Www....', 'q.......'], FEATHERS)
    ink(c)
    return done(c, 7)


def hatch(ajar):
    """An old coal hatch let into the paving: three boards, a ring, and chalk on it from a hand that takes its work seriously."""
    c, yy, xx = canvas(34, 30)
    c.rect(4, 12, 29, 27, C('stone', 2)); c.rect(4, 12, 29, 12, C('stone', 4)); c.rect(4, 12, 4, 27, C('stone', 3)); c.rect(4, 27, 29, 27, C('stone', 0)); c.rect(29, 13, 29, 27, C('stone', 1))
    for x, y in ((11, 12), (20, 12), (9, 27), (23, 27)):
        c.dot(x, y, C('stone', 0))
    if ajar:
        c.rect(6, 14, 27, 25, C('ink', 0)); warm = (yy >= 17) & (yy <= 25) & (xx >= 8) & (xx <= 25)
        for k, tone in ((0, 1), (3, 2), (6, 3)):
            m = warm & (yy >= 17 + k // 2 * 2)
            c.fill(m & (np.abs(xx - 16.5) < 9 - (25 - yy) * .5), 'amber', min(3, tone)); c.glow = np.where(m & (np.abs(xx - 16.5) < 9 - (25 - yy) * .5), C('amber', min(4, tone + 1)), c.glow)
        for y in (19, 22, 25):                                # the ladder
            c.rect(12, y, 21, y, C('oak', 1))
        c.rect(12, 16, 12, 25, C('oak', 2)); c.rect(21, 16, 21, 25, C('oak', 1))
        lid = poly(30, 34, [(5, 13), (28, 13), (27, 3), (6, 3)])
        lay(c, lambda n: (n.fill(lid, 'oak', 2), n.fill(lid & (yy == 3), 'oak', 4), n.fill(lid & (xx % 8 == 5), 'oak', 0), n.fill(lid & (yy > 11), 'oak', 1)))
    else:
        c.rect(6, 14, 27, 25, C('oak', 3))
        for x in (6, 13, 20):
            c.rect(x, 14, x, 25, C('oak', 4)); c.rect(x + 6, 14, x + 6, 25, C('oak', 1))
        for y in (16, 23):
            c.rect(7, y, 26, y, C('blackiron', 2)); c.rect(7, y, 11, y, C('blackiron', 3))
        c.rect(6, 25, 27, 25, C('oak', 1))
        c.map(22, 18, ['.ii.', 'i..i', 'i..i', '.ii.'], {'i': C('blackiron', 4)})
        c.map(9, 18, ['w...w..', '.w.w...', '..w..w.', '.w.w...', 'w...w..'], {'w': CHALK})
    ink(c)
    return done(c, 17)


# ==== under it

def den_wall(c):
    """The Town Hall's own footings. Somebody has limed as much as they could reach, which isn't much, for drawing on."""
    stones(c, 3, 31, 61, 2, 6, (9, 17))
    yy, xx = grid_of(c)
    c.shade(yy < 9 + (noise(c.h, c.w, 21, 34) - .5) * 9, -1); c.shade(yy > 28, -1)
    edge = (noise(c.h, c.w, 8, 71) - .5) * 5
    for x0, x1 in ((2, 50), (122, 142)):
        m = (xx > x0 + edge) & (xx < x1 - edge) & (yy > 3 + edge * .5) & (yy < 30 + edge * .4)
        c.fill(m, 'ivory', 2); c.fill(m & (noise(c.h, c.w, 15, 72, 7) > .48), 'plaster', 3); c.fill(m & ~move(m, 0, -1), 'ivory', 1)
    plate(c, 12, 'cocoa', 2)


def den_floor(c, worn):
    """Earth, swept: Nell has a rule about it."""
    earth(c, 23, worn)
    yy, xx = grid_of(c)
    c.shade(np.hypot((xx - c.w / 2) / (c.w * .46), (yy - c.h * .45) / (c.h * .56)) + (noise(c.h, c.w, 15, 24) - .5) * .25 > 1, -1)


def window_boots(i):
    """A slot under the hall's wall: the whole village goes by in it, up to the ankle."""
    c = Cel(40, 34)
    c.rect(1, 5, 38, 20, C('stone', 1)); c.rect(1, 5, 38, 5, C('stone', 3)); c.rect(1, 20, 38, 21, C('stone', 4)); c.rect(1, 22, 38, 22, C('stone', 0))
    yy, xx = grid_of(c)
    hole = (xx >= 4) & (xx <= 35) & (yy >= 8) & (yy <= 18)
    c.fill(hole, 'mist', 3); c.fill(hole & (yy < 11), 'mist', 2); c.glow = np.where(hole, C('blue', 1), c.glow); c.glow = np.where(hole & (yy < 11), C('blue', 0), c.glow)
    c.rect(4, 17, 35, 18, C('stone', 3))
    for x, r in (((i * 5 + 1) % 44 - 4, 'boot'), ((34 - i * 3) % 46 - 5, 'madder')):  # a step at a time
        for k, lift in ((0, i % 2), (5, 1 - i % 2)):
            for a, b, code in ((0, 2, C(r, 2)), (1, 1, C(r, 3))):
                for px in range(x + k + a, x + k + b + 1):
                    for py in range(8, 16 - lift):
                        if 4 <= px <= 35:
                            c.dot(px, py, code)
            for px in range(x + k, x + k + 5):
                if 4 <= px <= 35:
                    c.dot(px, 16 - lift, C('ink', 0)); c.dot(px, 15 - lift, C(r, 2))
    for x in (11, 19, 27):
        c.rect(x, 8, x, 18, C('blackiron', 1)); c.rect(x + 1, 8, x + 1, 18, C('blackiron', 3))
    return c


def map_ours():
    """The village as it is: the barrel, where Pip fell, the goose's, Mum, and the places marked with a stroke, which are no."""
    c = Cel(36, 34)
    yy, xx = grid_of(c)
    m = (xx > 1 + (noise(34, 36, 5, 3) > .6)) & (xx < 34) & (yy > 4) & (yy < 29 - (noise(34, 36, 6, 4) > .55))
    c.fill(m, 'canvas', 4); c.fill(m & (yy > 25), 'canvas', 3); c.fill(m & (xx < 4), 'canvas', 5); c.fill(m & (xx % 11 == 1), 'canvas', 3)
    for x in range(3, 33):                                    # the river, in blue, and it goes off the edge
        c.dot(x, 24 + (x // 5) % 2, C('woad', 2)); c.dot(x, 25 + (x // 5) % 2, C('woad', 3))
    ch = {'k': C('soot', 1), 'r': C('ember', 3), 'b': C('woad', 1), 'y': C('amber', 2)}
    c.map(12, 8, ['...k...', '..kkk..', '.k...k.', 'kkkkkkk', 'k..k..k', 'k..k..k'], ch)
    c.map(25, 8, ['.k.', 'kkk', 'k.k'], ch); c.map(5, 8, ['.kk.', 'k..k', 'kkkk', 'k..k', '.kk.'], ch)
    c.map(5, 17, ['.k.', 'kkk', 'k.k'], ch); c.map(27, 16, ['rr..', '.r..', '.rrr', '.rr.'], ch)
    c.map(14, 18, ['.rr.rr.', 'rrrrrrr', '.rrrrr.', '..rrr..', '...r...'], ch)
    for p in ((8, 15), (10, 16), (12, 16), (21, 17), (23, 15), (24, 13)):
        c.dot(*p, C('ember', 3))
    for x in (4, 31):
        c.dot(x, 6, C('blackiron', 4))
    return c


def table_crate(i):
    """A crate, a lantern, a tin with everything in it: a marble, a tooth, a bent medal, somebody's button."""
    c, yy, xx, cx, y1 = piece(2, 1, 16)
    c.rect(2, 13, 31, 19, C('oak', 4)); c.rect(2, 13, 31, 13, C('oak', 5)); c.rect(2, 16, 31, 16, C('oak', 3)); c.rect(2, 20, 31, y1, C('oak', 2))
    for y in (24, 28):
        c.rect(2, y, 31, y, C('oak', 0)); c.rect(2, y + 1, 31, y + 1, C('oak', 3))
    for x in (2, 29):
        c.rect(x, 20, x + 2, y1, C('oak', 3)); c.rect(x + 2, 20, x + 2, y1, C('oak', 1))
    c.map(12, 24, ['bbbb.', '.bbbb', 'bbb..'], {'b': C('woad', 1)})
    lay(c, lambda n: (n.rect(18, 14, 27, 17, C('iron', 3)), n.rect(18, 14, 27, 14, C('iron', 5)), n.rect(27, 15, 27, 17, C('iron', 1)), n.rect(19, 12, 26, 13, C('iron', 1)),
                      n.map(19, 11, ['.g...r..', 'ggwmmrr.'], {'g': C('gilt', 3), 'r': C('madder', 3), 'w': C('ivory', 4), 'm': C('soul', 2)})))
    lay(c, lambda n: (n.rect(6, 6, 12, 15, C('blackiron', 2)), n.rect(7, 4, 11, 5, C('blackiron', 3)), n.rect(8, 2, 10, 2, C('blackiron', 3)), n.dot(7, 3, C('blackiron', 3)), n.dot(11, 3, C('blackiron', 3)), n.rect(5, 15, 13, 16, C('blackiron', 3))))
    for y in range(7, 15):
        for x in range(7, 12):
            t = 4 if abs(x - 9) + abs(y - 11 - i % 2) < 2 else 3 if abs(x - 9) + abs(y - 11) < 4 else 2
            c.dot(x, y, C('flame', t)); c.glow[y, x] = C('flame', t)
    return c


def nest(ramp, t, other):
    """Two blankets and whatever was soft."""
    c, yy, xx = canvas(34, 20)
    m = (np.abs((xx - 16.5) / 14.2) ** 3 + np.abs((yy - 9.5) / 7) ** 3 + (noise(20, 34, 6, t + 9) - .5) * .3 < 1)
    c.fill(m, ramp, t); c.fill(m & (xx + yy < 15), ramp, t + 1); c.fill(m & (yy > 14), ramp, t - 1); c.fill(m & ((xx - yy) % 12 < 2), other, 3)
    lay(c, lambda n: pillow(n, 3, 3, 14, 10, 3))
    ink(c)
    return c, {'foot': [17, 19], 'flat': True, 'cells': [2, 1]}


def asleep(hair, ht, coat, warm, breath, plait):
    """A watchman of eight, on duty. Covered, there is a tuft of hair to say who."""
    c, yy, xx = canvas(36, 24)
    up = breath
    body = ellipse(24, 36, 20, 14 - up * .5, 11, 5.4 + up * .5)
    if warm:
        m = ellipse(24, 36, 20.5, 14 - up * .5, 12.5, 6.6 + up * .5)
        lay(c, lambda n: (n.fill(m, 'moss', 2), n.fill(m & (xx + yy * 1.6 < 36), 'moss', 3), n.fill(m & (yy > 17), 'moss', 1), n.fill(m & ((xx - yy // 2) % 9 < 2), 'plaster', 3), n.fill(m & (yy > 18), 'moss', 1)))
    else:
        lay(c, lambda n: (n.fill(body, coat, 3), n.fill(body & (yy < 11), coat, 4), n.fill(body & (yy > 16), coat, 1)))
        lay(c, lambda n: (n.rect(25, 14, 32, 17, C('timber', 2)), n.rect(25, 14, 32, 14, C('timber', 3)), n.rect(31, 13, 33, 17, C('boot', 1)), n.rect(31, 13, 32, 14, C('boot', 3))))
        c.rect(15, 15, 18, 16, C('skin', 3))
    lay(c, ball, 9, 11, 6, 5.6, hair, (min(4, ht + 1), ht, ht, ht - 1))
    c.map(6, 11, ['.sssss.', 'sSSSSSs', '.SkkSkk', '.SSSSSs', '..sSSs.'], {'s': C('skin', 2), 'S': C('skin', 3), 'k': C('skin', 0)})
    if plait:
        lay(c, lambda n: n.map(2, 12, ['hH', 'Hh', 'hH', 'rr'], {'h': C(hair, ht), 'H': C(hair, ht + 1), 'r': C('red', 2)}))
    ink(c)
    return c


DRAWN = {  # charcoal, by somebody who wasn't there. K is the stick, a is its smudge; one thing each in colour
    'oath': ['...kk......', '..k..k.kkkk', '...kk.k...k', '....kkk...k', '..kkk.k...k', '....k.k...k', '...k.kkkkkk', '..k...k....', '..k...k....'],
    'sea': ['..........kk', '.kk..kkkk..k', 'k..kk....kk.', '.k.k.kk..k..', '..k......k.k', '.b.bb.bb.bb.', 'b.b..b..b..b', '.....k......', '....kkk.....'],
    'forge': ['..kkkkkk...', '.k......k..', '.k.r..r.k.k', '.k......kk.', 'kkkkkkkkk..', '..k....k...', '..k....k..k', '.kk....kk.k', '.........kk'],
    'keep': ['k.k.k......', 'kkkkk..kk..', 'k...k.k..k.', 'k.y.k..kk..', 'k...k.kkkkk', 'k...k..k...', 'kkkkk.k.k..', '.......w...', '.kkkkkkkkk.'],
    'frost': ['..k.....k..', '.kkk...kkk.', '..k..k..k..', '....k.k....', '.b.k...k.b.', '..k.....k..', '.k..kkk..k.', '..kk...kk..', '.b..b.b..b.'],
    'dragon': ['.......k.k...', '.k....kkkkk..', 'kk...k.....k.', '.kk.k..k...kk', '..kk.......r.', '..k......kk..', '..kkkkkkk....', '..k..k.k.k...', '.kk..k.k..kk.'],
    'crown': ['y..y..y', 'yy.y.yy', 'yyyyyyy', '..kkk..', '..k.k..', '.kkkkk.', 'k..k..k', '..k.k..', '.k...k.'],
}


def charcoal(name):
    c = Cel(16, 34)
    rows = DRAWN[name]
    key_ = {'k': C('soot', 1), 'r': C('ember', 3), 'b': C('woad', 1), 'y': C('amber', 2), 'w': C('soot', 2)}
    c.map((16 - len(rows[0])) // 2, 3, rows, key_)
    return c, {'foot': [8, 33], 'hung': True, 'cells': [1, 0]}


def badge():
    """A button on a bit of red wool. One is given; it isn't asked for."""
    c = Cel(12, 34)
    lay(c, lambda n: (n.map(3, 6, ['rr.rr', '.rrr.', '..r..'], {'r': C('madder', 3)}), ball(n, 5, 12, 3.4, 3.4, 'gilt', (4, 3, 3, 1)), n.dot(4, 12, C('gilt', 0)), n.dot(6, 12, C('gilt', 0))))
    ink(c)
    return c, {'foot': [6, 33], 'hung': True, 'cells': [1, 0]}


LOOKS = {'den': (den_wall, den_floor, 'stone')}
SHELLS = {'den': ('den', 13, 9, [], [(6, 4), (4, 4), (8, 4)], 6)}


def street():
    out = {'stone_%d' % i: slab(5 + i * 7) for i in range(3)}
    out.update({'ring_%d' % i: slab(5 + i * 7, True) for i in range(3)})
    out.update({'sunk_%d' % i: slab(5, False, i + 1) for i in range(2)})
    out['goal'] = goal(4)
    for pose, n in (('away', 1), ('up', 1), ('look', 2), ('run', 4), ('stand', 2), ('gone', 1)):
        out['goose_' + pose] = [goose(pose, i) for i in range(n)], {'foot': [14, 28]}
    out['feather'] = feather()
    out['hatch_shut'], out['hatch_open'] = hatch(False), hatch(True)
    return out


def under():
    rooms.LOOKS.update(LOOKS)
    rooms.SHELLS.update(SHELLS)
    out = {'den': rooms.shell('den')}
    out['window_boots'] = [window_boots(i) for i in range(12)], {'foot': [20, 33], 'hung': True, 'cells': [2, 0], 'panes': [4, 8, 32, 11], 'fps': 2.2}
    out['map_ours'] = map_ours(), {'foot': [18, 33], 'hung': True, 'cells': [2, 0]}
    out['table_crate'] = stand([table_crate(i) for i in range(4)], 2, 1, flame=[9, 11], reach=150)
    out['nest_pip'], out['nest_nell'] = nest('madder', 2, 'plaster'), nest('woad', 2, 'ivory')
    for who, look in (('pip', ('hair', 2, 'blue')), ('nell', ('thatch', 4, 'petal'))):
        for warm in (0, 1):
            out['asleep_%s%s' % (who, '_warm' if warm else '')] = [asleep(*look, warm, b, who == 'nell') for b in (0, 1)], {'foot': [18, 22], 'fps': .7}
    out.update({'charcoal_' + name: charcoal(name) for name in DRAWN})
    out['badge'] = badge()
    return out


if __name__ == '__main__':
    pack('tale_den', street())
    pack('indoors_den', under())
