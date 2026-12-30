"""What stands in a room where armour is kept: the figure that wears it (stands.py), and the place one will stand in.

Drawn with the rest of the furniture (furniture.py). `wears`: where the upper left of the figure's cell lies, on the picture; the
game lays the outfit there (HeroArt.on_stand)."""
from things_shapes import *

OAK, S = 'cocoa', 'stone'


def _foot(c, mid, y1, ramp, tones, wide=9.8, deep=3.4):
    """A round block, turned: its top, its lit rim, its side. Gives the top's mask."""
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    top = ((xx - mid) / wide) ** 2 + ((yy - (y1 - 6)) / deep) ** 2 <= 1
    side = top | move(top, 0, 1) | move(top, 0, 2) | move(top, 0, 3)
    c.fill(side, ramp, np.where(xx < mid - wide * .45, tones[1], np.where(xx > mid + wide * .5, tones[3], tones[2])))
    c.fill(top, ramp, tones[0]); c.fill(top & ~move(top, 0, -1), ramp, tones[0] + 1)
    return top


def _bare(cel):
    """Without its line, to be drawn with the rest's."""
    cel.c[cel.c == INK] = -1
    return cel


def outfit_stand():
    """A figure of turned limewood on a round foot, the height of whoever it was made for. It never complains of the weight."""
    from furniture import piece, stand
    import rig
    import stands
    c, yy, xx, cx, y1 = piece(1, 1, 19, 4)
    _foot(c, cx - .5, y1, OAK, (2, 3, 1, 0))
    x, y = cx - rig.CELL // 2, y1 - 44
    for cel in (stands.figure(('timber', 3), ('timber', 3)), stands.hat()):
        lay(c, lambda n: n.put(_bare(cel), x, y))
    return stand(c, 1, 1, wears=[x, y])


def outfit_place():
    """Where one will stand: a round of the floor's own stone a hand high, dusted, and a brass plate with nobody's name on it."""
    from furniture import piece, stand
    c, yy, xx, cx, y1 = piece(1, 1, 0, 4)
    top = _foot(c, cx - .5, y1, S, (3, 3, 2, 1))
    c.fill(top & (((xx - cx + .5) / 6) ** 2 + ((yy - (y1 - 6)) / 1.6) ** 2 <= 1), S, 2)
    c.rect(cx - 3, y1 - 2, cx + 2, y1 - 1, C('gilt', 2)); c.rect(cx - 3, y1 - 2, cx + 1, y1 - 2, C('gilt', 3))
    return stand(c, 1, 1)


def runner():
    """Red cloth between the two rows, gold along both its edges, from the door to whoever is being saluted."""
    w, h = 22 * 16, 32
    c = Cel(w + 2, h + 2)
    c.rect(4, 3, w - 3, 30, C('wine', 1))
    for a, b in ((3, 1), (30, -1)):
        c.rect(4, a, w - 3, a, C('wine', 0)); c.rect(4, a + 2 * b, w - 3, a + 2 * b, C('gilt', 1)); c.rect(4, a + 4 * b, w - 3, a + 4 * b, C('wine', 2))
    for x in range(14, w - 12, 24):
        c.map(x, 14, ['..r..', '.rgr.', 'rg.gr', '.rgr.', '..r..'], {'r': C('wine', 2), 'g': C('gilt', 1)})
    g = rng(12)
    for _ in range(18):                                                       # where it is walked on
        x, y = int(g.integers(10, w - 30)), int(g.integers(10, 24))
        c.rect(x, y, x + int(g.integers(5, 15)), y, C('wine', 2 if y % 2 else 0))
    for x in (4, w - 3):
        c.rect(x, 3, x, 30, C('gilt', 1))
    for y in range(4, 30, 2):
        for x, b in ((3, -1), (w - 2, 1)):
            c.dot(x, y, C('hide', 4)); y % 6 == 0 and c.dot(x + b, y, C('hide', 4))
    return c, {'foot': [c.w // 2, c.h - 1], 'cells': [22, 2], 'flat': True}


def _shield(c, m, ramp, seed):
    """A board of painted wood in an iron rim, lit from the upper left."""
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    ys, xs = np.nonzero(m)
    t = 2 + ((xx - xs.min()) + (yy - ys.min()) < (np.ptp(xs) + np.ptp(ys)) * .36) - ((xx - xs.min()) + (yy - ys.min()) > (np.ptp(xs) + np.ptp(ys)) * .72)
    c.fill(m, ramp, t)
    rim = m & ~shrink(m)
    c.fill(rim, 'iron', np.where(t > 2, 5, np.where(t < 2, 2, 3)))


def shrink(m):
    return m & move(m, 1, 0) & move(m, -1, 0) & move(m, 0, 1) & move(m, 0, -1)


def shields():
    """Three that came back. The middle one carries the sealed letter; the last was mended by somebody in a hurry."""
    from furniture import hang
    c = Cel(50, 34)
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    left, right = ((xx - 8.5) ** 2 + (yy - 15.5) ** 2 <= 49), ((xx - 41) / 6.2) ** 2 + ((yy - 15) / 7.4) ** 2 <= 1
    heart = poly(c.h, c.w, [(17, 5), (32, 5), (32, 16), (29, 22), (24.5, 26), (20, 22), (17, 16)])
    lay(c, lambda n: _shield(n, left, 'pine', 1)); lay(c, lambda n: _shield(n, right, 'amber', 2)); lay(c, lambda n: _shield(n, heart, 'red', 3))
    ball(c, 8.5, 15.5, 2.4, 2.4, 'iron', (5, 4, 3, 2))
    for x, y in ((8, 10), (8, 21), (3, 15), (14, 15)):
        c.dot(x, y, C('iron', 4))
    c.map(20, 10, ['eeeeeeeeee', 'elwwwwwwle', 'ewlwwwwlwe', 'ewwlrrlwwe', 'ewwwrrwwwe', 'eeeeeeeeee'], {'e': C('gilt', 3), 'w': C('plaster', 5), 'l': C('plaster', 1), 'r': C('red', 1)})
    c.line(38, 9, 43, 21, C('amber', 1)); c.rect(38, 13, 43, 15, C('iron', 2)); c.rect(38, 13, 43, 13, C('iron', 4))
    for x in (38, 43):
        c.dot(x, 14, C('iron', 5))
    return hang(c, 3)


def whet_table():
    """Where a blade gets its edge back: three stones, coarse to fine, the oil, and the rag that has done all of them."""
    from furniture import piece, stand, top, leg
    c, yy, xx, cx, y1 = piece(2, 1, 6)
    for x in (4, 27):
        leg(c, x, 13, y1, 3, OAK, 2)
    c.rect(6, 17, 27, 18, C(OAK, 1)); c.rect(6, 17, 27, 17, C(OAK, 2))
    top(c, 1, 8, 32, 12, 5, 2, OAK, 3)
    for x, w, t in ((4, 6, 2), (11, 5, 3), (17, 4, 4)):
        lay(c, lambda n: (n.rect(x, 7, x + w, 9, C(S, t)), n.rect(x, 7, x + w, 7, C(S, min(5, t + 1)))), line=(OAK, 0))
    lay(c, lambda n: n.map(24, 3, ['.kk.', '.hh.', 'gyyg', 'yYyo', 'yYyo', 'yyoo'], dict(k=C(OAK, 1), h=C('ivory', 4), g=C('water', 4), y=C('amber', 3), Y=C('amber', 5), o=C('amber', 2))))
    lay(c, lambda n: n.map(29, 9, ['www.', 'wvww', '.vwv', '.v.v'], dict(w=C('ivory', 4), v=C('ivory', 2))), line=(OAK, 0))
    return stand(c, 2, 1)


def rail_bare():
    """The pegs before Odo has sold anybody the right to hang a sword on them."""
    from furniture import pegs
    c, f = pegs(3)
    return c, {k: v for k, v in f.items() if k != 'places'}


def armoury():
    return {f.__name__: f() for f in (outfit_stand, outfit_place, rail_bare, runner, shields, whet_table)}
