"""What is in hand on a ruler's afternoon (Afternoons): the goose of the court on her own two feet, a cheese that rolls, three on a table,
a bowl of soup, a tax form folded into a bird, an egg in the grass; and what an afternoon leaves behind it."""
import sys
from things_shapes import *
from things_court import FEATHERS, GOOSE, HONK, LINEN, wheel_
from things_village import tuft

HEAD, BODY = GOOSE[3:7], GOOSE[10:17]
# Her neck along the ground: nobody has ever asked her what it means.
LOW = '''
WWWWWWWWWWWWWWw...
wwWWWWWWWWWWWkWOO.
..vwwwwwwwwwwWWooo
..............ww..'''.split()
LOW_OPEN = LOW[:1] + ['wwWWWWWWWWWWWkWOOO', '..vwwwwwwwwwwWWq..', '..............wwoo']


def feet(c, x, y, step):
    """Two orange feet, one before the other."""
    for k, (dx, up) in enumerate(((0, 0), (2, 0)) if step is None else ((-3, 0), (3, 1)) if step == 0 else ((0, 1), (0, 0)) if step == 1 else ((3, 1), (-3, 0)) if step == 2 else ((0, 0), (0, 1))):
        tone = C('amber', 3 - k)
        c.rect(x + dx + k, y, x + dx + k, y + 2 - up, tone)
        c.rect(x + dx + k, y + 3 - up, x + dx + k + 2, y + 3 - up, tone)


def goose(pose, i):
    c, yy, xx = canvas(34, 28)
    bob = 1 if pose == 'walk' and i % 2 else 0
    feet(c, 11, 22, i if pose == 'walk' or pose == 'low' else None)
    y = 15 + bob * (pose != 'honk')
    if pose == 'low':
        lay(c, lambda n: (n.map(4, 15 + i % 2, BODY, FEATHERS), n.map(14, 16 + i % 2, LOW_OPEN if i % 4 > 1 else LOW, FEATHERS)))
    else:
        up = (0, 1, 0, 1)[i] if pose == 'walk' else (1, 0)[i % 2] if pose == 'honk' else 0
        lay(c, lambda n: (n.map(4 + up * (pose == 'walk'), y - 7 - (pose == 'honk') * up, HONK if pose == 'honk' and i % 2 == 0 else HEAD, FEATHERS),
                          n.map(4 + up * (pose == 'walk'), y - 3 - (pose == 'honk') * up, GOOSE[7:10], FEATHERS), n.map(4, y - 1, ['........WWw.......'], FEATHERS), n.map(4, y, BODY, FEATHERS)))
    ink(c)
    return c


def rolling(i):
    """A whole cheese on its rim: its rind, its holes and the band the mayor tied round it, turning."""
    c, yy, xx = canvas(20, 20)
    ball(c, 9.5, 9.5, 7.5, 7.5, 'straw', (4, 3, 3, 2))
    rim = ellipse(20, 20, 9.5, 9.5, 7.5, 7.5) & ~ellipse(20, 20, 9.5, 9.5, 5.9, 5.9)
    c.fill(rim & (xx + yy > 17), 'straw', 2)
    turn = i * 45
    for a in (0, 180):                                        # the band, in the crown's red
        x, y = np.cos(np.radians(a + turn)), np.sin(np.radians(a + turn))
        c.line(9.5, 9.5, 9.5 + 6.6 * x, 9.5 + 6.6 * y, C('red', 3))
    for a, r in ((60, 4), (140, 3.4), (250, 4.2), (320, 3.2)):
        x, y = 9.5 + r * np.cos(np.radians(a + turn)), 9.5 + r * np.sin(np.radians(a + turn))
        c.dot(int(round(x)), int(round(y)), C('straw', 1)); c.dot(int(round(x)) + 1, int(round(y)), C('straw', 2))
    ink(c)
    return c


def table(kind):
    """One of the three on the long table, on its board, with its number of pegs beside it."""
    c, yy, xx = canvas(22, 20)
    plank(c, 1, 14, 20, 16)
    if kind == 0:
        wheel_(c, 10, 9, 7, 4)
    elif kind == 1:
        wheel_(c, 10, 9, 7, 4)
        m = c.a & (yy < 14) & (xx > 1) & (xx < 20)

        c.fill(m & (yy >= 9), 'wine', 2); c.fill(m & (yy >= 9) & (xx < 8), 'wine', 3); c.fill(m & (yy == 9), 'wine', 4)
    else:
        m = poly(20, 22, [(2, 13), (18, 13), (18, 7), (12, 3)])
        c.fill(m, 'ivory', 4); c.fill(m & (yy > 9), 'ivory', 3); c.fill(m & (xx > 15), 'ivory', 2)
        for x, y in ((8, 9), (11, 6), (13, 10), (15, 8), (6, 12), (11, 12)):
            c.dot(x, y, C('woad', 2)); c.dot(x + 1, y, C('woad', 3))
    ink(c)
    return c


def soup(full):
    """Bram's soup: three spoons deep, two, one, or a clean bowl."""
    c, yy, xx = canvas(22, 18)
    m = ellipse(18, 22, 10.5, 8, 8.5, 8) & (yy >= 8)
    c.fill(m, 'cocoa', 3); c.fill(m & (xx < 7), 'cocoa', 4); c.fill(m & (xx > 14), 'cocoa', 2); c.fill(m & (yy > 13), 'cocoa', 1)
    c.fill(ellipse(18, 22, 10.5, 8, 8.5, 2.6), 'cocoa', 5)
    c.fill(ellipse(18, 22, 10.5, 8, 7.2, 1.9), 'cocoa', 1)
    if full:
        r = (0, .5, .78, 1)[full]
        c.fill(ellipse(18, 22, 10.5, 8 + (3 - full) * .3, 7.2 * r, 1.8 * r), 'amber', 3); c.dot(8, 8, C('amber', 5)); c.dot(12, 8, C('leaf', 3))
    ink(c)
    return c


def paper(i):
    """Form eleven, folded: it flies better than it reads."""
    c, yy, xx = canvas(20, 14)
    up = (0, 2)[i]
    c.fill(poly(14, 20, [(2, 6), (18, 8), (7, 10)]), 'snow', 5)
    c.fill(poly(14, 20, [(7, 8), (18, 8), (6, 12)]), 'snow', 3)
    c.fill(poly(14, 20, [(4, 2 + up), (12, 7), (17, 8), (7, 8)]), 'snow', 4)
    c.line(8, 9, 12, 9, C('slate', 2))
    ink(c)
    return c


def egg(i):
    """An egg where no egg should be: little of it shows."""
    c, yy, xx = canvas(14, 14)
    m = ellipse(14, 14, 6.5, 8, 2.9, 2.4) | ellipse(14, 14, 7.2, 7.4, 2.4, 2.1)
    c.fill(m, 'cream' if 'cream' in RAMP else 'ivory', 4); c.fill(m & (xx + yy < 13), 'ivory', 5); c.fill(m & (yy > 8), 'ivory', 2)
    if i:
        ink(c)
    else:                                                     # lying in the grass, a few blades over it
        for x, top in ((3, 7), (4, 9), (6, 8), (9, 7), (10, 9)):
            c.line(x, top, x, 11, C('leaf', 2 if x % 2 else 3))
        c.rect(3, 11, 10, 11, C('leaf', 1))
    return c


def prize():
    """The cheese that won, under the crown's own ribbon, on a stool nobody may sit on."""
    c, yy, xx = canvas(24, 34)
    plank(c, 4, 19, 19, 21); post(c, 6, 22, 29); post(c, 15, 22, 29, (4, 2, 1))
    wheel_(c, 11.5, 13, 7, 4)
    c.fill(ellipse(34, 24, 11.5, 15, 2.6, 2.6), 'red', 3); c.dot(11, 14, C('amber', 4)); c.dot(12, 15, C('amber', 3))
    c.rect(10, 18, 10, 21, C('red', 3)); c.rect(13, 18, 13, 22, C('red', 2))
    ink(c); tuft(c, 3, 30, 2)
    return c


def feather():
    """What she dropped as she left, run up a stick by a boy."""
    c, yy, xx = canvas(18, 32)
    post(c, 6, 9, 28, (4, 2, 1))
    m = poly(32, 18, [(8, 14), (9, 5), (13, 1), (14, 6), (11, 12)])
    c.fill(m, 'snow', 5); c.fill(m & (xx > 11), 'snow', 3); c.line(8, 14, 12, 4, C('snow', 2))
    c.rect(5, 12, 9, 13, C('red', 3))
    ink(c); tuft(c, 3, 29, 2)
    return c


def coil():
    """The rope of an afternoon, hung up to be proud of."""
    c, yy, xx = canvas(22, 30)
    post(c, 9, 4, 26, (4, 3, 1))
    for r, t in ((7, 2), (5.6, 4), (4.2, 3)):
        m = ellipse(30, 22, 10.5, 12, r, r + 1.5) & ~ellipse(30, 22, 10.5, 12, r - 1.4, r + .1)
        c.fill(m, 'straw', t)
    c.line(14, 17, 16, 23, C('straw', 3))
    ink(c); tuft(c, 6, 27, 2)
    return c


def horseshoe():
    """Forged by two, on a mattress. It would fit a horse with an opinion."""
    c, yy, xx = canvas(20, 30)
    post(c, 8, 4, 26, (4, 3, 1))
    m = ellipse(30, 20, 9.5, 11, 6.5, 7) & ~ellipse(30, 20, 9, 9, 3.4, 6) & ~((yy < 7) & (abs(xx - 10) < 4))
    solid(c, m, 'blackiron', 3)
    for x, y in ((4, 9), (4, 13), (14, 9), (13, 14)):
        c.dot(x, y, C('ember', 3))
    ink(c); tuft(c, 5, 27, 2)
    return c


def hammer():
    """A smith's hammer as whoever stands before the anvil swings it from its right: its head up and over to the left."""
    c, yy, xx = canvas(30, 30)
    top = 8
    for y in range(10, 28):                                   # the shaft, thicker at the hand
        x = int(round(top + 7 * (y - 10) / 17))
        c.rect(x - 1, y, x + (1 if y > 20 else 0), y, C('cocoa', 3)); c.dot(x - 1, y, C('cocoa', 5))
    m = (yy >= 4) & (yy <= 11) & (abs(xx - top) <= 6)
    c.fill(m, 'iron', 3); c.fill(m & (yy < 6), 'iron', 5); c.fill(m & (yy > 9), 'iron', 2); c.fill(m & (abs(xx - top) > 4), 'iron', 4)
    c.fill(m & (xx - top > 4), 'iron', 1); c.rect(top - 1, 4, top, 11, C('iron', 1))
    ink(c)
    return c


def pieces():
    out = {'goose_' + pose: done([goose(pose, i) for i in range(4)], 12) for pose in ('stand', 'walk', 'low', 'honk')}
    out.update({'wheel': done([rolling(i) for i in range(8)], 9), 'paper': done([paper(0), paper(1)], 9), 'soup': done([soup(i) for i in range(4)], 10), 'egg': done([egg(0), egg(1)], 6)})
    out.update({'cheese_%d' % i: done(table(i), 10) for i in range(3)})
    out.update(prize=done(prize(), 12), feather=done(feather(), 7), coil=done(coil(), 10), horseshoe=done(horseshoe(), 9),
               hammer=done(hammer(), 15))
    return out


if __name__ == '__main__':
    pack('afternoon', pieces(), sys.argv[1] if len(sys.argv) > 1 else WORLD)
