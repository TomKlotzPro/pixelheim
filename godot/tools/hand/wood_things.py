"""What woodcutting leaves about (features/trade_wood/): a log seen from its end, of each wood, for the stack in Gudrun's yard;
the peg Bertil marks a young tree's place with; and the board on his fence, where he counts what fell on it."""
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
    c.fill(d < 1.3, heart, tone)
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


if __name__ == '__main__':
    pack('wood_things', {**{'end_' + kind: end(kind) for kind in ENDS}, 'peg': peg(), 'tally': tally()}, sys.argv[1] if len(sys.argv) > 1 else WORLD)
