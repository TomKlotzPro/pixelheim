"""What lies ready in the village's streets for whoever lends a hand (features/hands/jobs): the dough of the second bake, rising in
its trough by the bakery's oven (ovens.gd)."""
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


def pieces():
    return dict(trough=done(trough(), 18))


if __name__ == '__main__':
    pack('hands_street', pieces(), sys.argv[1] if len(sys.argv) > 1 else WORLD)
