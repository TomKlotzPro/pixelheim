"""What lies ready in the village's streets for whoever lends a hand (features/hands/jobs): the dough of the second bake, rising in
its trough by the bakery's oven (ovens.gd); Osmund's hat on the square with its hole, the music box played behind it, its handle
by quarters, the roll of paper he feeds it from, and the coins (hat.gd)."""
import sys
from things_shapes import *


def trough():
    """The second bake, rising under a cloth it has nearly lifted off, and her spare apron over the end."""
    c, yy, xx = canvas(36, 28)
    # two crossed legs at each end
    for x in (7, 25): rod(c, [(x - 2, 26), (x + 4, 17)], .9, 'timber', 2); rod(c, [(x + 4, 26), (x - 2, 17)], .9, 'timber', 3)
    # the dough, over the brim, and the cloth on it
    ball(c, 17, 11, 11, 6.4, 'plaster', (5, 4, 4, 3), yy < 15)
    cloth = ellipse(28, 36, 15, 10, 11.4, 6.6) & (yy < 15) & (xx < 23 - (yy - 5) * .4)
    c.fill(cloth, 'snow', 4); c.fill(cloth & ((xx + yy // 3) % 5 == 1), 'madder', 2); c.fill(cloth & (yy % 5 == 3), 'madder', 3); c.fill(cloth & ((xx + yy // 3) % 5 == 1) & (yy % 5 == 3), 'madder', 1); c.fill(cloth & ~move(cloth, 0, 1) & ~move(cloth, 1, 0), 'snow', 5)
    c.fill(cloth & ~move(cloth, -1, 0), 'snow', 3)
    body = poly(28, 36, [(2, 13), (32, 13), (29, 21), (5, 21)])
    c.fill(body, 'timber', 3); c.fill(body & (yy < 15), 'timber', 4); c.fill(body & (yy == 13), 'timber', 5); c.fill(body & (yy > 18), 'timber', 2); c.fill(body & (yy == 21), 'timber', 1)
    for x, y, w in ((8, 17, 7), (19, 18, 6), (13, 20, 5)): c.rect(x, y, x + w, y, C('timber', 2 if y < 20 else 1))
    # the apron, thrown over the end of it
    c.map(25, 11, ['.PPPP.', 'PPPPPp', 'PPPPPp', 'PPPPpp', 'PPPPpp', 'PwwwPp', 'PwPwpp', 'PwwwPp', 'PPPPpp', '.pppp.', '..t...', '..t...', '.t....'], dict(P=C('plaster', 5), p=C('plaster', 3), w=C('plaster', 2), t=C('plaster', 3)))
    ink(c); return c


def hat(full):
    """Crown down on the paving, the hole in its side, `full` of nothing, of a few coins, or heaped."""
    c, yy, xx = canvas(22, 20)
    crown = poly(20, 22, [(5, 7), (16, 7), (15, 14), (13, 15), (8, 15), (6, 14)])
    c.fill(crown, 'moss', 2); c.fill(crown & (xx < 10), 'moss', 3); c.fill(crown & (xx < 8) & (yy < 13), 'moss', 4); c.fill(crown & ((xx > 13) | (yy > 14)), 'moss', 1)
    band = crown & (yy > 9) & (yy < 12)
    c.fill(band, 'madder', 3); c.fill(band & (xx > 11), 'madder', 2); c.fill(band & (yy == 10) & (xx < 9), 'madder', 4)
    brim = ellipse(20, 22, 10.5, 6.5, 8.6, 3.4)
    c.fill(brim, 'moss', 3); c.fill(brim & ~move(brim, 1, 1), 'moss', 4); c.fill(brim & ~move(brim, -1, -1), 'moss', 1)
    c.fill(ellipse(20, 22, 10.5, 6.5, 5.6, 1.9), 'moss', 0)
    for x, y, t in [(), ((7, 7, 2), (9, 6, 3), (11, 7, 3), (13, 7, 2)), ((6, 6, 2), (7, 5, 3), (8, 6, 3), (9, 4, 3), (10, 5, 4), (11, 6, 3), (11, 4, 4), (12, 5, 3), (13, 6, 2), (14, 6, 1))][full]:
        c.rect(x, y, x + 1, y + (1 if full > 1 else 0), C('gilt', t))
    # the hole, and daylight through it
    c.rect(13, 12, 14, 13, C('moss', 0)); c.rect(14, 13, 14, 13, C('plaster', 4))
    ink(c); return c


def box(turned):
    """The music box on its strap: the paper goes in by the brass lip on its right; its handle `turned` by quarters."""
    c, yy, xx = canvas(24, 26)
    for x in (4, 15): c.rect(x, 5, x, 9, C('boot', 3)); c.rect(x + 1, 5, x + 1, 9, C('boot', 1))
    body = (xx >= 4) & (xx <= 18) & (yy >= 9) & (yy <= 20)
    c.fill(body, 'timber', 3); c.fill(body & (yy == 9), 'timber', 5); c.fill(body & (xx == 4), 'timber', 4); c.fill(body & (yy > 18), 'timber', 1); c.fill(body & (xx > 16), 'timber', 2)
    c.rect(6, 12, 16, 12, C('timber', 2)); c.rect(6, 16, 16, 16, C('timber', 2))
    for x, y in ((4, 9), (4, 20), (16, 9), (16, 20)): c.rect(x, y, x, y, C('gilt', 3))
    lip = (xx >= 17) & (xx <= 19) & (yy >= 7) & (yy <= 21)
    c.fill(lip, 'gilt', 3); c.fill(lip & (xx == 17), 'gilt', 4); c.fill(lip & (xx == 19), 'gilt', 1); c.rect(17, 7, 19, 7, C('gilt', 4))
    wheel = ellipse(26, 24, 10.5, 14.5, 2.6, 2.6)
    c.fill(wheel, 'gilt', 2); c.fill(wheel & ~move(wheel, 1, 1), 'gilt', 4); c.fill(wheel & ~move(wheel, -1, -1), 'gilt', 1)
    dx, dy = ((0, -1), (1, 0), (0, 1), (-1, 0))[turned]
    for i in range(1, 4): c.rect(10 + dx * i, 14 + dy * i, 10 + dx * i, 14 + dy * i, C('blackiron', 3))
    x, y = 10 + dx * 4, 14 + dy * 4
    c.rect(x, y, x + 1, y + 1, C('red', 2)); c.rect(x, y, x, y, C('red', 4))
    ink(c); return c


def roll():
    """What is still to play, wound on its stick."""
    c, yy, xx = canvas(16, 24)
    c.rect(7, 2, 8, 20, C('timber', 3)); c.rect(8, 2, 8, 20, C('timber', 2)); c.rect(7, 2, 8, 2, C('timber', 5))
    drum = (xx >= 4) & (xx <= 11) & (yy >= 5) & (yy <= 17)
    c.fill(drum, 'plaster', 4); c.fill(drum & (xx < 6), 'plaster', 5); c.fill(drum & (xx > 9), 'plaster', 3); c.fill(drum & (yy == 17), 'plaster', 2)
    for x, y in ((5, 8), (7, 12), (6, 15), (8, 9)): c.rect(x, y, x + 1, y, C('plaster', 1))
    ink(c); return c


def curl():
    """The played end of it, which winds itself up again."""
    c, yy, xx = canvas(12, 22)
    m = (xx >= 3) & (xx <= 7) & (yy >= 3) & (yy <= 16)
    c.fill(m, 'plaster', 4); c.fill(m & (xx == 4), 'plaster', 5); c.fill(m & (xx > 5), 'plaster', 3); c.fill(m & (xx == 7), 'plaster', 2); c.fill(m & (yy == 16), 'plaster', 2)
    c.rect(4, 2, 6, 2, C('plaster', 3)); c.rect(5, 2, 5, 2, C('plaster', 1))
    ink(c); return c


def coin(turned):
    c, yy, xx = canvas(12, 12)
    w = (3, 2, 0, 2)[turned]
    m = ellipse(12, 12, 5.5, 6, w + .6, 3.1)
    c.fill(m, 'gilt', 3); c.fill(m & ~move(m, 1, 1), 'gilt', 4); c.fill(m & ~move(m, -1, -1), 'gilt', 1)
    ink(c); return c


def coin_down():
    c, yy, xx = canvas(12, 10)
    m = ellipse(10, 12, 5.5, 5, 3.2, 1.6)
    c.fill(m, 'gilt', 3); c.fill(m & ~move(m, 0, -1), 'gilt', 1); c.fill(m & ~move(m, 1, 1), 'gilt', 4)
    ink(c); return c


def note(two):
    """What comes out of the box as it is played."""
    c, yy, xx = canvas(12, 14)
    for x in (3, 7) if two else (4,):
        c.rect(x - 1, 9, x, 10, C('flame', 2)); c.rect(x - 1, 9, x - 1, 9, C('flame', 3)); c.rect(x + 1, 4, x + 1, 10, C('flame', 2))
    if two: c.rect(4, 3, 8, 4, C('flame', 3))
    else: c.rect(6, 4, 7, 5, C('flame', 3)); c.rect(7, 6, 7, 6, C('flame', 2))
    ink(c); return c


def pieces():
    return dict(trough=done(trough(), 18), hat=done([hat(i) for i in range(3)], 11), box=done([box(i) for i in range(4)], 11), roll=done(roll(), 8), curl=done(curl(), 5),
                coin=done([coin(i) for i in range(4)], 6), coin_down=done(coin_down(), 6), note=done([note(i) for i in range(2)], 5))


if __name__ == '__main__':
    pack('hands_street', pieces(), sys.argv[1] if len(sys.argv) > 1 else WORLD)
