"""A hand lent at the inn (features/hands/jobs/inn.gd): the four things Sela sends out, on a tray, on a table and asked for on a slip of
paper; the trays; what is left on the floor of one that fell; how somebody waits; and the apron on its peg."""
import sys
from things_shapes import *

DISHES = ('bowl', 'mug', 'cheese', 'pie')


def bowl(c, x=0, y=0):
    """Her stew: nobody has ever finished asking what is in it."""
    h, w = c.a.shape; yy, xx = np.mgrid[0:h, 0:w]
    m = ellipse(h, w, x + 7, y + 4, 6.4, 5.6) & (yy >= y + 4)
    c.fill(m, 'tile', 3); c.fill(m & (xx < x + 4), 'tile', 4); c.fill(m & (xx > x + 10), 'tile', 2); c.fill(m & (yy > y + 7), 'tile', 1)
    c.fill(ellipse(h, w, x + 7, y + 4, 6.4, 2.4), 'tile', 5); c.fill(ellipse(h, w, x + 7, y + 4, 5.2, 1.6), 'amber', 3)
    for a, b, q in ((4, 3, C('amber', 5)), (5, 4, C('amber', 5)), (8, 3, C('leaf', 4)), (9, 5, C('amber', 4)), (7, 5, C('red', 3))): c.dot(x + a, y + b, q)


MUG = '''
..FFFFF...
.FFFFfFf..
.SFfFffs..
.LMMMDdHH.
.LMMMDd.hH
.LhhhhdhhH
.LMMMDd.hH
.LMMMDdHH.
.LhhhhdD..
..DDddd...'''.split()
TIN = dict(F=C('snow', 5), f=C('snow', 3), S=C('amber', 4), s=C('amber', 3), L=C('timber', 5), M=C('timber', 4), D=C('timber', 3), d=C('timber', 2), h=C('slate', 3), H=C('slate', 4))


def mug(c, x=0, y=0): c.map(x, y, MUG, TIN)


CHEESE = '''
.........YY...
......YYYYyR..
...YYYYYyyyR..
.YYYYoYYyyyRr.
YyyyyyyyyyyRr.
yyoyyyyoyywRr.
yyyyyyywwwwrr.
TTTTTTTTTTTTTT
.tttttttttttt.'''.split()
RIND = dict(Y=C('straw', 5), y=C('straw', 4), w=C('straw', 3), o=C('straw', 2), R=C('red', 3), r=C('red', 2), T=C('timber', 4), t=C('timber', 2))


def cheese(c, x=0, y=0): c.map(x, y, CHEESE, RIND)


PIE = '''
....GGGGGG....
..GGgGgGgGgG..
.GgPgPgGgPggn.
GGgGPgPgPgGgnn
nGGggggggggnnd
.PnnnnnnnnnnP.
.pPpPpPpPpPpp.
..pppppppppp..'''.split()
CRUST = dict(G=C('thatch', 5), g=C('thatch', 4), n=C('thatch', 3), d=C('thatch', 1), P=C('wine', 3), p=C('slate', 2))


def pie(c, x=0, y=0):
    c.map(x, y, PIE, CRUST | dict(P=C('lilac', 1), p=C('slate', 3)))


DRAWS = dict(bowl=bowl, mug=mug, cheese=cheese, pie=pie)
SIZES = dict(bowl=(14, 11), mug=(10, 10), cheese=(14, 9), pie=(14, 8))


def dish(name):
    w, h = SIZES[name]; c, yy, xx = canvas(w + 4, h + 4); DRAWS[name](c, 2, 2); ink(c); return c


def tray(w):
    """Of wood, a hand under the middle of it."""
    c, yy, xx = canvas(w + 2, 11); cx = w / 2 + .5
    m = ellipse(11, w + 2, cx, 5, w / 2, 3.6); c.fill(m, 'timber', 2); c.fill(ellipse(11, w + 2, cx, 4, w / 2, 3.4), 'timber', 5); c.fill(ellipse(11, w + 2, cx, 4, w / 2 - 1.4, 2.4), 'timber', 4)
    c.fill(ellipse(11, w + 2, cx - 1, 4.3, w / 2 - 3, 1.4) & (xx < cx), 'thatch', 3); ink(c); return c


def slip(tail):
    """What somebody wants, on a bit of paper cut by hand, its point to whoever it is."""
    c, yy, xx = canvas(28, 28); m = poly(28, 28, [(5, 4), (22, 3), (23, 19), (4, 20)]); deep = m & (yy > 17)
    t = {'down': [(11, 19), (17, 19), (13.5, 25)], 'left': [(5, 9), (5, 15), (0, 12)], 'right': [(22, 9), (22, 15), (27, 12)]}[tail]; t = poly(28, 28, t)
    c.fill(m | t, 'plaster', 4); c.fill(deep, 'plaster', 3); c.fill(m & (yy < 5), 'plaster', 5); c.fill(t & (yy > 20), 'plaster', 3); ink(c); return c


def sigh(i):
    """A breath let out where it can be heard."""
    c, yy, xx = canvas(18, 12); x = 4 + i * 3
    for dx, dy, r in ((0, 5, 2.2 - i * .3), (3, 4, 2.6 - i * .5), (5.4, 6, 1.7 - i * .3)):
        c.fill(ellipse(12, 18, x + dx, dy - i * .6, max(r, .6), max(r * .8, .5)), 'snow', 5 - i)
    return c


def drum(i):
    """Four fingers, one after the other."""
    c, yy, xx = canvas(16, 9)
    for k, (x, y, dx, dy) in enumerate(((3, 5, -2, -2), (6, 3, -1, -2), (9, 3, 1, -2), (12, 5, 2, -2))):
        if (k + i) % 2: c.line(x, y, x + dx, y + dy, C('plaster', 5)); c.dot(x, y + 1, C('amber', 4))
    return c


def spilt(name):
    """Where one fell. Somebody will have to go round it, and everybody will look."""
    c, yy, xx = canvas(28, 14); wet = ellipse(14, 28, 13, 8, 11, 4) | ellipse(14, 28, 20, 10, 5, 2.4) | ellipse(14, 28, 5, 6, 3, 1.5)
    if name == 'bowl':
        c.fill(wet, 'amber', 1); c.fill(wet & (yy < 7), 'amber', 2); c.map(13, 1, ['..KKK..', '.KkkkK.', 'KkkkkkK', '.ccccc.'], dict(K=C('tile', 4), k=C('tile', 3), c=C('tile', 1))); c.dot(7, 8, C('leaf', 4)); c.dot(18, 10, C('red', 3)); c.dot(10, 10, C('amber', 4))
    elif name == 'mug':
        c.fill(wet, 'timber', 1); c.fill(wet & (yy < 7), 'timber', 2); c.map(12, 2, ['.hMMMMMh', 'HhMMMMMh', 'H.hDDDDh', '.HhDDDDh'], TIN); c.fill(ellipse(14, 28, 8, 9, 3.4, 1.2), 'snow', 4)
    elif name == 'cheese':
        c.map(4, 3, CHEESE[:7], RIND); c.map(20, 8, ['YYy', 'yyw'], RIND)
    else:
        c.map(3, 5, ['..GGgG...', 'GGgPPgGn.', 'nggPPPPgn'], CRUST | dict(P=C('lilac', 1))); c.map(14, 4, ['.GgGn..', 'PPgGGn.', 'PPPgggn'], CRUST | dict(P=C('lilac', 1))); c.fill(ellipse(14, 28, 13, 9, 5, 1.6), 'lilac', 0); c.dot(24, 9, C('thatch', 4)); c.dot(2, 10, C('thatch', 3))
    return c


APRON = '''
......BB......
.....B..B.....
....L....L....
...LLLLLLLs...
...LLLLLLls...
...LLLLLLls...
tt.LLLLLlls.tt
.tLLLLLLLllst.
.LLLLLLLLllss.
.LLLLLLLLllss.
.LLPPPPPPPlss.
.LLPLLLLlPlss.
.LLPLLLLlPlss.
.LLPLLLllPlss.
.LLLPPPPPllss.
.LLLLLLLlllss.
.LLLLLLLlllss.
.lLLLLLLlllss.
..llllllllss..'''.split()


def apron():
    """On its peg, and it has been washed, which says something about yesterday."""
    c, yy, xx = canvas(18, 24); c.rect(8, 0, 9, 2, C('timber', 3)); c.map(2, 2, APRON, dict(B=C('blue', 1), L=C('plaster', 5), l=C('plaster', 3), s=C('plaster', 2), P=C('plaster', 2), t=C('plaster', 3))); ink(c); return c


def pieces():
    out = {n: done(dish(n), SIZES[n][0] // 2 + 2) for n in DISHES}
    out.update({'spilt_' + n: done(spilt(n), 14) for n in DISHES}); out.update({'says_' + t: done(slip(t), 14) for t in ('down', 'left', 'right')})
    out.update(tray=done(tray(28), 15), tray_big=done(tray(44), 23), sigh=done([sigh(i) for i in range(3)], 9), drum=done([drum(i) for i in range(2)], 8), apron=done(apron(), 9))
    return out


if __name__ == '__main__':
    pack('hands_inn', pieces(), sys.argv[1] if len(sys.argv) > 1 else WORLD)
