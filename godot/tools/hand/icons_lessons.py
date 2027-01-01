"""What a smith is taught on, as the pack shows it (tale_smithing_*.json): each small and large (icons.py packs them)."""
from icons_food import rows
from things_shapes import *


SHARE = rows('''
..........22..
.........2332.
........23432.
.......234402.
......2344432.
.....23444321.
....234444321.
...2344444021.
..23455444321.
.234555443321.
2345544433321.
.11222333321..
....1112221...''', iron='012345')


def share(c):
    """A ploughshare off the anvil: its edge bright where the earth will keep it so, two holes for its bolts."""
    c.fill(poly(28, 28, [(1.5, 21), (19, 2), (25.5, 3), (25.5, 21), (17, 25.5)]), 'iron', 3)
    c.fill(poly(28, 28, [(1.5, 21), (19, 2), (21, 2.4), (9, 21), (5, 22)]), 'iron', 5)
    c.fill(poly(28, 28, [(9, 21), (21, 2.4), (23, 2.7), (14.5, 20)]), 'iron', 4)
    c.fill(poly(28, 28, [(2, 21.4), (6, 22), (17, 22.6), (25.5, 18), (25.5, 21), (17, 25.5)]), 'iron', 2)
    c.fill(poly(28, 28, [(6, 22.6), (17, 24), (25.5, 20), (25.5, 21.5), (17, 25.8)]), 'iron', 1)
    for y in (8, 15): c.rect(21, y, 22, y + 1, C('iron', 0)); c.rect(21, y + 2, 22, y + 2, C('iron', 4))


HEADS = rows('''
..4....4....4.
.453..453..453
.453..453..453
45324532.45322
45324532.45322
45324532.45322
.42..42....42.
.42..42....42.
abaabaabaabaab
.bb..bb....bb.
.32..32....32.
.32..32....32.
.21..21....21.''', iron='.12345', umber='..ab')


def heads(c):
    """Ten of them tied in a row; five show. Nobody could say which was the first."""
    for x, y in ((4.5, 4), (9.5, 2.5), (14.5, 1.5), (19.5, 2.5), (24, 4)):
        c.fill(poly(28, 28, [(x, y), (x + 2.4, y + 7), (x + .9, y + 13), (x - .9, y + 13), (x - 2.4, y + 7)]), 'iron', 3)
        c.fill(poly(28, 28, [(x, y), (x, y + 13), (x - .9, y + 13), (x - 2.4, y + 7)]), 'iron', 5)
        c.rect(int(x) - 1, int(y) + 13, int(x), 24, C('iron', 2)); c.rect(int(x) - 1, int(y) + 13, int(x) - 1, 24, C('iron', 4))
    for y, t in ((18, 3), (19, 2), (21, 3), (22, 2)): c.rect(2, y, 25, y, C('umber', t))
    for x in range(3, 26, 3): c.dot(x, 18, C('umber', 4)); c.dot(x, 21, C('umber', 4))


PLAIN = rows('''
............45
...........453
..........453.
.........453..
........453...
.......453....
......453.....
.1...453......
.321453.......
..3253........
...323........
..ab.32.......
.ab...1.......
ab............''', iron='.12345', umber='..ab')


def plain(c):
    """A sword with nothing on it, which is the whole idea."""
    c.fill(poly(28, 28, [(26, 1.5), (26, 4.5), (11, 19.5), (8, 16.5), (23, 1.5)]), 'iron', 3)
    c.fill(poly(28, 28, [(26, 1.5), (9.5, 18), (8, 16.5), (23, 1.5)]), 'iron', 5)
    c.line(24, 4, 11, 17, C('iron', 2))
    c.line(4, 13, 14, 23, C('iron', 1)); c.line(4, 12, 15, 23, C('iron', 3)); c.line(5, 12, 15, 22, C('iron', 4))
    for k in range(7): c.rect(2 + k, 24 - k, 3 + k, 24 - k, C('umber', 3 if k % 2 else 2)); c.dot(3 + k, 25 - k, C('umber', 1))
    c.rect(1, 24, 3, 26, C('iron', 2)); c.dot(1, 24, C('iron', 5))


SMALL = {'ploughshare': SHARE, 'ten_spearheads': HEADS, 'plain_sword': PLAIN}
LARGE = {'ploughshare': share, 'ten_spearheads': heads, 'plain_sword': plain}
