"""What the new quarter's houses leave out of doors, each its own and nobody else's: `python quarter_yard.py` draws and packs it
all as `quarter_yard`. Yards.QUARTER says where each stands."""
from things_village import *
from houses_quarter import CRUST, LONG_LOAF, ROUND_LOAF, bloom
from trees import broad, roots


def quarter_cherry():
    """At the head of the street, and in flower most of the year: nobody has had the heart to tell it. The bench round it
    was the first thing the whole quarter agreed on."""
    y = 63
    c = broad(66, 66, 971, roots(33, y, 3, 6, 6) + [
        [(32, 47, 2.1), (22, 41, 1.7), (14, 37, 1)], [(33, 45, 2), (43, 40, 1.6), (50, 37, 1)], [(33, y - 1, 3.3), (32, 52, 2.8), (34, 42, 2.6), (32, 28, 1.7)]], [
        (33, 24, 18, 14, -.2), (14, 32, 8, 7, .02), (50, 32, 8, 7, -.03), (44, 20, 11, 10, .02), (34, 11, 14, 9, .1), (21, 18, 12, 10, .14), (33, 25, 13, 8, .06), (20, 33, 10, 6, .08), (43, 33, 10, 6, .04)],
        'petal', dark=1, bright=4)
    fx, fy = c.foot

    def seat(n):
        yy, xx = np.mgrid[0:n.h, 0:n.w]
        ring = (np.hypot((xx - fx) / 17, (yy - fy + 9) / 4.6) <= 1) & (np.hypot((xx - fx) / 10, (yy - fy + 9) / 2) > 1) & ~((np.abs(xx - fx) < 4) & (yy < fy - 9))
        for x in (-14, -5, 5, 13):
            n.rect(fx + x, fy - 8, fx + x + 2, fy - 1 - (abs(x) > 9), C(O, 3)); n.rect(fx + x, fy - 8, fx + x, fy - 1 - (abs(x) > 9), C(O, 4)); n.rect(fx + x + 2, fy - 8, fx + x + 2, fy - 1 - (abs(x) > 9), C(O, 1))
        n.fill(move(ring, 0, 1) | move(ring, 0, 2), O, 1)
        n.fill(ring, O, np.where(xx < fx - 6, 5, np.where(xx < fx + 8, 4, 3)) - (np.degrees(np.arctan2((yy - fy + 9) * 3.6, xx - fx)).astype(int) % 45 < 5))

    lay(c, seat)
    for x, up, t in ((-22, 1, 3), (-20, 0, 4), (-8, 1, 4), (0, 0, 3), (9, 1, 4), (20, 1, 3), (23, 0, 4), (17, 0, 2)):  # what has come down
        c.dot(fx + x, fy - up, C('petal', t)); c.dot(fx + x + 1, fy - up, C('petal', max(1, t - 1)))
    return c, dict(foot=[int(fx), int(fy)], sway=[[1, 1, c.w - 2, 40]], rooted=True)


ROBE = '''
..eeeeeeeeeee..
.eekeeekeeekee.
eeeeekeeekeeeef
eekeeeeeeeeekff
.fffsteeftsfff.
.rrrsteeftssst.
.rrrstekftssst.
.rrrsteeftssst.
rrrssteeftsssst
rrrsstekftsssst
rrrssteeftsssst
rrsssteeftsstst
rrssstekftsstst
rrssstteeftsstt
eeeeeeefeeeeeef
ekeekeeefekeekf
.fffffffffffff.'''.split()


TAIL = '''
.445s..
.4453..
.44533.
.3453s.
..453..
..4533.
..345s.
...453.
...4533
...345s
....453
....445
.s...45
.ss..44
..34543
...333.'''.split()


def quarter_costumes():
    """The playhouse's wash day: the king, the fool, and what is left of the dragon."""
    c, yy, xx = canvas(62, 42)
    x0, x1, g = 8, 51, 36
    rope = lambda x: int(round(8 + 4 * 4 * (x - x0) / (x1 - x0) * (1 - (x - x0) / (x1 - x0))))
    lay(c, lambda n: n.map(11, rope(18) + 1, ROBE, {'e': C('plaster', 5), 'f': C('plaster', 3), 'k': INK, 'r': C('wine', 4), 's': C('wine', 3), 't': C('wine', 2)}), line=('wine', 1))

    def fool(n):
        for j, row in enumerate(SHIRT):
            for i, ch in enumerate(row):
                if ch != '.':
                    n.dot(28 + i, rope(34) + 1 + j, C('amber' if (i < 6) == (j < 7) else 'woad', int(ch) - (1 if (i < 6) == (j < 7) else 2)))
    lay(c, fool)
    lay(c, lambda n: n.map(42, rope(45) + 1, TAIL, dict(key(pine='..2345'), s=C('madder', 2))))
    for x, lean in ((x0 - 2, 0), (x1 - 1, 1)):
        for y in range(4, g + 1):
            for i, t in enumerate((4, 3, 1)):
                c.dot(x + i + lean * (y < 16), y, C(O, t))
        c.rect(x + lean, 4, x + 1 + lean, 4, C(O, 5))
    ink(c)
    for x in range(x0 + 1, x1):
        c.dot(x, rope(x), C(LINEN, 5 if x % 4 else 3))
    for x in (14, 22, 31, 37, 44, 46):
        c.rect(x, rope(x) - 1, x, rope(x) + 1, C(O, 5)); c.dot(x + 1, rope(x) + 1, C(O, 2))
    return done(c, 29.5, sway=[[10, rope(10), 40, g - rope(10) - 4]])


def quarter_trunk():
    """The players' trunk: a paper crown, a wooden sword, a ruff, and one feather that has been six different birds."""
    c, yy, xx = canvas(40, 40)
    lay(c, lambda n: [n.rect(8, 9, 31, 17, C('timber', 1)), n.rect(8, 7, 31, 9, C(O, 3)), n.rect(9, 7, 30, 7, C(O, 5)), n.rect(8, 8, 8, 17, C(O, 4)), n.rect(31, 8, 31, 17, C(O, 1))])  # the lid, thrown back
    lay(c, lambda n: [n.line(27, 20, 33, 4, C('pale', 5)), n.line(28, 20, 34, 4, C('pale', 3)), n.line(28, 13, 33, 15, C('amber', 3)), n.line(28, 14, 33, 16, C('amber', 1))])

    def feather(n):
        for i in range(15):
            x = 13 - round(4 * np.sin(i / 9)) - i // 6
            n.rect(x - 1, 19 - i, x + 1 - (i > 12), 19 - i, C('water', 3)); n.dot(x - 1, 19 - i, C('water', 4)); n.dot(x + 1, 19 - i, C('water', 2))
        n.map(6, 4, ['.aab.', 'aggcb', 'agGcb', '.bbb.'], {'a': C('water', 4), 'b': C('water', 2), 'c': C('blue', 1), 'g': C('gilt', 4), 'G': C('gilt', 2)})
    lay(c, feather)
    lay(c, lambda n: n.map(15, 12, ['a..a..a..', 'aa.aa.ab.', 'aaaaaaab.', 'acaaacab.', 'aaaaaabb.'], {'a': C('amber', 4), 'b': C('amber', 2), 'c': C('madder', 2)}))

    def chest_(n):
        n.rect(6, 18, 33, 33, C(O, 3)); n.rect(6, 18, 33, 18, C(O, 5)); n.rect(6, 19, 33, 19, C(O, 4)); n.rect(6, 25, 33, 25, C(O, 1)); n.rect(6, 26, 33, 26, C(O, 4)); n.rect(6, 32, 33, 33, C(O, 1)); n.rect(33, 18, 33, 33, C(O, 1)); n.rect(6, 18, 6, 32, C(O, 5))
        for x in (10, 27):
            n.rect(x, 18, x + 2, 33, C('madder', 2)); n.rect(x, 18, x, 33, C('madder', 3)); n.rect(x + 2, 18, x + 2, 33, C('madder', 1)); n.dot(x + 1, 21, C('gilt', 4)); n.dot(x + 1, 29, C('gilt', 3))
        n.map(17, 22, ['ggg.', 'gkgh', 'gkgh', '.gh.'], {'g': C('gilt', 3), 'h': C('gilt', 1), 'k': INK})
    lay(c, chest_)
    lay(c, lambda n: n.map(12, 16, ['.a5a5a5a5a5a.', 'a5b5b5b5b5b5a', '5b.b5b5b5b.b5', '...b.b.b.b...'], {'a': C('plaster', 5), '5': C('plaster', 4), 'b': C('plaster', 2)}), line=('plaster', 1))
    return done(c, 19.5)


def quarter_bread_cart():
    """The baker's round: twice about the quarter at seven, and home with nothing but the crumbs. The mice know the hour."""
    c, yy, xx = canvas(56, 48)
    lay(c, lambda n: [n.line(39, 28, 51, 25, C(O, 5)), n.line(39, 29, 51, 26, C(O, 3)), n.line(39, 30, 51, 27, C(O, 1)), n.rect(46, 28, 47, 41, C(O, 3)), n.rect(47, 28, 47, 41, C(O, 1))])
    for x in (11, 36):
        lay(c, lambda n: [n.rect(x, 9, x + 1, 25, C(O, 4)), n.rect(x + 1, 9, x + 1, 25, C(O, 2))])
    inside = box(c, 13, 13, 35, 26)
    c.fill(inside, 'timber', np.where(yy < 16, 0, 1))
    c.rect(13, 19, 35, 19, C(O, 4)); c.rect(13, 20, 35, 20, C(O, 1))
    for x, z, rows in ((14, 14, ROUND_LOAF), (22, 14, ROUND_LOAF), (29, 14, ROUND_LOAF), (13, 21, LONG_LOAF), (24, 21, LONG_LOAF)):
        rows = [r[:35 - x + 1] for r in rows]
        c.map(x, z + 5 - len(rows), rows, {k: v[0] if isinstance(v, tuple) else v for k, v in CRUST.items()})

    def body(n):
        n.rect(9, 26, 39, 35, C('madder', 2)); n.rect(9, 26, 39, 26, C(O, 5)); n.rect(9, 27, 39, 27, C(O, 2)); n.rect(9, 28, 39, 28, C('madder', 3)); n.rect(9, 34, 39, 35, C('madder', 1)); n.rect(39, 26, 39, 35, C('madder', 1))
        n.rect(12, 30, 36, 30, C('gilt', 3)); n.rect(12, 32, 36, 32, C('gilt', 1))
    lay(c, body)

    def top(n):
        for x in range(7, 42):
            sag = round(2.4 * np.sin(np.pi * (x - 7) / 34))
            k = (x - 7) // 5 % 2
            for j in range(5 + sag, 13):
                n.dot(x, 11 - j + 2, C('plaster' if k else 'madder', (5 if k else 3) - (x > 32) - (j < 7) * 0))
            for j in range(3 + (1 if (x - 7) % 5 in (1, 2, 3) else 0)):
                n.dot(x, 9 + j, C('plaster' if k else 'madder', (3 if k else 2) - (x > 32)))
    lay(c, top)
    n = Cel(c.w, c.h); wheel(n, 24, 36, 8, 8); c.put(n, 0, 0)
    return done(c, 29)


def quarter_flowers():
    """What no longer fits on the blue house's sills. Take one, says the look she gives you. Take two."""
    c, yy, xx = canvas(52, 50)
    for k, (x0, x1, z) in enumerate(((13, 36, 23), (9, 40, 32), (5, 44, 41))):
        lay(c, lambda n: [n.rect(x0 + 1, z, x0 + 3, 44, C(O, 3)), n.rect(x0 + 3, z, x0 + 3, 44, C(O, 1)), n.rect(x1 - 3, z, x1 - 1, 44, C(O, 2)), n.rect(x1 - 1, z, x1 - 1, 44, C(O, 1)),
                          n.rect(x0, z, x1, z + 2, C('woad', 3)), n.rect(x0, z, x1, z, C('woad', 4)), n.rect(x0, z + 2, x1, z + 2, C('woad', 1))])
        for i, x in enumerate(range(x0 + 1, x1 - 5, 8)):
            bloom(c, x + (i + k) % 2, z - 1, i + 2 * k + (i > 1))
    return done(c, 24.5)


def quarter_planks():
    """Seven years it lies there, turned every spring: the lid is weighted so that nobody hurries it. What leans on it is the next one's belly."""
    c, yy, xx = canvas(38, 40)
    for r, z in enumerate(range(31, 13, -5)):
        for x in (7, 16, 26):
            c.rect(x, z - 1, x + 2, z, C(O, 2)); c.rect(x, z - 1, x, z, C(O, 3))
        a, b = 5 + r % 2, 30 - r % 3
        t = (3, 4, 3, 4)[r % 4]
        lay(c, lambda n: [n.rect(a, z - 4, b, z - 2, C('pale', t)), n.rect(a, z - 4, b, z - 4, C('pale', t + 1)), n.rect(a, z - 2, b, z - 2, C('pale', t - 2)), n.rect(a + 14 + r * 2, z - 3, a + 19 + r, z - 3, C('pale', t - 1))])
    lay(c, lambda n: [n.rect(4, 8, 31, 11, C('slate', 3)), n.rect(4, 8, 31, 8, C('slate', 5)), n.rect(4, 11, 31, 11, C('slate', 1)), *[n.rect(x, 9, x, 11, C('slate', 1)) for x in (12, 19, 26)]])
    lay(c, lambda n: n.map(20, 3, ['..aaab..', '.aaaabb.', 'aaabbbbc', 'aabbbbcc'], {'a': C('stone', 4), 'b': C('stone', 3), 'c': C('stone', 1)}))
    lay(c, lambda n: n.map(7, 14, ['....ac....', '..aaacbb..', '.aaaacbbb.', '.aaaacbbb.', '.aaaacbbb.', '..aaacbb..', '...aacb...', '...aacb...', '..aaacbb..', '.aaaacbbb.', 'aaaaacbbbd', 'aaaaacbbbd', 'aaaaacbbbd', 'aaaaacbbbd', 'aaaaacbbdd', '.aaaacbdd.', '..aaacdd..'],
                              {'a': C('pale', 5), 'b': C('pale', 4), 'c': C('pale', 2), 'd': C('pale', 2)}))
    return done(c, 18)


THINGS = [quarter_cherry, quarter_costumes, quarter_trunk, quarter_bread_cart, quarter_flowers, quarter_planks]

if __name__ == '__main__':
    pack('quarter_yard', {f.__name__: f() for f in THINGS})
