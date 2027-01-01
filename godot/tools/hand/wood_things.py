"""What woodcutting leaves about (features/trade_wood/): a log seen from its end, of each wood, for the stack in Gudrun's yard;
the peg Bertil marks a young tree's place with; the board on his fence, where he counts what fell on it; and what the
trade's page keeps of two bridges: a sheep's bell with her wool in its strap, and the fare box of a ferry."""
import sys
from things_village import *

ENDS = {'ash': ('khaki', 'straw', 3), 'oak': ('timber', 'timber', 4), 'fir': ('russet', 'straw', 3), 'yew': ('russet', 'ember', 3), 'burnt': ('cinder', 'cinder', 3)}


def end(kind):
    bark, heart, tone = ENDS[kind]
    c = Cel(13, 13)
    yy, xx = np.mgrid[-1:12, -1:12]
    d = np.hypot(xx - 5, yy - 5)
    c.fill(d < 4.6, bark, 2)
    c.fill((d < 4.6) & (xx + yy < 8), bark, 4)
    pale = ('straw', 4) if kind != 'burnt' else ('cinder', 2)
    c.fill(d < 3.4, *pale)
    c.fill((d < 3.4) & (xx + yy < 9), pale[0], pale[1] + 1)
    c.fill((d > 1.6) & (d < 2.4) & (xx + yy > 9), pale[0], pale[1] - 1)
    c.rect(5, 6, 6, 7, C(heart, tone)); c.line(7, 5, 9, 3, C(pale[0], pale[1] - 1))
    ink(c)
    return c, dict(foot=[6, 11])


def peg():
    """A hazel peg, its top chalked, a red thread round it."""
    c = Cel(9, 15)
    c.rect(3, 4, 5, 11, C('timber', 3)); c.rect(3, 4, 3, 11, C('timber', 4)); c.rect(5, 5, 5, 11, C('timber', 2))
    c.rect(3, 2, 5, 4, C('ivory', 4)); c.dot(5, 4, C('ivory', 3)); c.dot(4, 12, C('timber', 2))
    c.rect(3, 6, 5, 6, C('ember', 3)); c.dot(6, 7, C('ember', 2)); c.dot(6, 8, C('ember', 2))
    ink(c)
    return c, dict(foot=[4, 12])


def tally():
    """Three boards on two stakes. What is chalked on them is the game's (FelledLayer)."""
    c = Cel(38, 30)
    for x in (5, 30):
        c.rect(x, 4, x + 2, 27, C('timber', 2)); c.rect(x, 4, x, 27, C('timber', 4))
    for y, t in ((5, 3), (11, 2), (17, 3)):
        c.rect(2, y, 35, y + 5, C('cocoa', t)); c.rect(2, y, 35, y, C('cocoa', t + 1)); c.rect(2, y + 5, 35, y + 5, C('cocoa', max(t - 1, 0)))
        for x in (6, 31):
            c.dot(x, y + 2, C('ivory', 3))
    c.line(13, 8, 18, 8, C('cocoa', 2)); c.line(23, 14, 27, 14, C('cocoa', 1)); c.line(10, 20, 14, 20, C('cocoa', 2))
    ink(c)
    return c, dict(foot=[18, 27])


def bell():
    """A sheep's bell on its strap, a tuft of wool caught in the buckle."""
    c = Cel(25, 24)
    yy, xx = np.mgrid[:24, :25]
    d = np.hypot((xx - 11) / 1.25, yy - 8)
    c.fill((d < 6.4) & (d > 4.2) & (yy < 12), 'russet', 2)
    c.fill((d < 6.4) & (d > 5.4) & (yy < 9), 'russet', 4)
    for y, half in enumerate((2, 3, 4, 4, 4, 5, 5, 6)):
        c.rect(11 - half, 12 + y, 11 + half, 12 + y, C('oldgold', 3))
        c.rect(11 - half, 12 + y, 11 - half + 2, 12 + y, C('oldgold', 5)); c.rect(11 + half - 1, 12 + y, 11 + half, 12 + y, C('oldgold', 1))
    c.rect(5, 19, 17, 19, C('oldgold', 2)); c.rect(9, 10, 13, 11, C('oldgold', 4)); c.rect(10, 20, 12, 21, C('iron', 3))
    for x, y, r, t in ((17, 8, 3.2, 3), (19, 6, 2.4, 4), (16, 5, 2.4, 4), (18, 9, 1.6, 2)):
        c.fill(np.hypot(xx - x, yy - y) < r, 'ivory', t)
    c.dot(16, 4, C('ivory', 5)); c.dot(19, 5, C('ivory', 5)); c.dot(15, 9, C('ivory', 2))
    ink(c)
    return c, dict(foot=[11, 21])


def farebox():
    """A ferry's fare box, its slot worn; before it the coin, and the paper it was twisted in."""
    c = Cel(28, 24)
    c.rect(4, 6, 20, 18, C('oak', 2)); c.rect(4, 6, 6, 18, C('oak', 3)); c.rect(19, 7, 20, 18, C('oak', 1))
    c.rect(3, 3, 21, 7, C('oak', 4)); c.rect(3, 3, 21, 3, C('oak', 5)); c.rect(3, 7, 21, 7, C('oak', 1))
    c.rect(9, 5, 15, 5, C('jet', 1)); c.rect(8, 5, 8, 5, C('oak', 3))
    for x in (4, 20):
        c.rect(x, 9, x, 17, C('iron', 3))
    c.rect(10, 10, 14, 14, C('iron', 3)); c.rect(10, 10, 14, 10, C('iron', 5)); c.rect(12, 12, 12, 13, C('jet', 1))
    c.line(4, 15, 9, 15, C('oak', 1)); c.line(15, 17, 19, 17, C('oak', 1))
    for y, (a, b) in enumerate(((20, 23), (18, 25), (18, 25), (19, 24))):
        c.rect(a, 17 + y, b, 17 + y, C('ivory', 4 if y < 2 else 3))
    c.dot(25, 16, C('ivory', 5)); c.dot(18, 16, C('ivory', 5)); c.dot(21, 17, C('ivory', 3))
    c.rect(20, 18, 23, 20, C('gilt', 3)); c.rect(20, 18, 21, 18, C('gilt', 5)); c.dot(23, 20, C('gilt', 2))
    ink(c)
    return c, dict(foot=[13, 20])


if __name__ == '__main__':
    pack('wood_things', {**{'end_' + kind: end(kind) for kind in ENDS}, 'peg': peg(), 'tally': tally(), 'bell': bell(), 'farebox': farebox()}, sys.argv[1] if len(sys.argv) > 1 else WORLD)
