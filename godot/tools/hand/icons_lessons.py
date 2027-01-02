"""What a smith and a joiner are taught on, as the pack shows it (tale_smithing_*.json, tale_joinery_*.json): each small and large (icons.py packs them)."""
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


CHAIR = rows('''
..e........e..
..edddddddde..
..ecbbbbbbce..
..edddddddde..
..e........e..
..e........e..
.eddddddddddc.
.eeeeeeeeeeeec
.bbbbbbbbbbbbb
..d...cc...d..
..d...cc...d..
..d...cc......
......cc......
......ba......''', pale='.abcde')


def chair(c):
    """Three legs, all of them on the ground."""
    for x in (6, 20): c.rect(x, 1, x + 2, 15, C('pale', 4)); c.rect(x, 1, x, 15, C('pale', 5)); c.rect(x + 2, 2, x + 2, 15, C('pale', 2))
    for y, t in ((3, 5), (4, 4), (5, 4), (6, 3), (7, 2)): c.rect(9, y, 19, y, C('pale', t))
    for y, t in ((10, 4), (11, 2)): c.rect(9, y, 19, y, C('pale', t))
    c.map(13, 4, ['k.k', 'kkk', '.k.'], {'k': C('cocoa', 2)})
    c.fill(poly(28, 28, [(5, 14), (23.5, 14), (25.5, 18), (2.5, 18)]), 'pale', 4); c.fill(poly(28, 28, [(5, 14), (23.5, 14), (24, 15), (4.6, 15)]), 'pale', 5); c.rect(3, 18, 24, 19, C('pale', 2)); c.rect(3, 18, 24, 18, C('pale', 3))
    for x, y in ((5, 24), (20, 24), (12, 26)): c.rect(x, 20, x + 2, y, C('pale', 3)); c.rect(x, 20, x, y, C('pale', 4)); c.rect(x + 2, 20, x + 2, y, C('pale', 1))


BEAM = rows('''
...........de.
..........ddee
.........dddeb
........dddeb.
.......dddeb..
......dddeb...
.....dddeb....
....dddeb.....
...dddeb......
.ccddeb.......
cbcceb........
cbbcb.........
.ccb..........''', pale='.abcde')


def beam(c):
    """Straight, its tenon cut at the near end, a peg through the far one."""
    c.fill(poly(28, 28, [(21, 1.5), (26.5, 4.5), (11.5, 23.5), (4.5, 18.5)]), 'pale', 4)
    c.fill(poly(28, 28, [(21, 1.5), (23, 2.5), (7.4, 20.6), (4.5, 18.5)]), 'pale', 5)
    c.fill(poly(28, 28, [(24.4, 3.4), (26.5, 4.5), (26.5, 7.6), (11.5, 26.5), (11.5, 23.5)]), 'pale', 2)
    c.fill(poly(28, 28, [(4.5, 18.5), (11.5, 23.5), (11.5, 26.5), (4.5, 21.5)]), 'pale', 3)
    c.fill(poly(28, 28, [(3.4, 20), (8, 23.2), (5.6, 26), (1.4, 23)]), 'pale', 4); c.line(2, 23, 6, 26, C('pale', 1))
    c.rect(20, 6, 21, 7, C('cocoa', 1)); c.dot(20, 6, C('cocoa', 3))
    for a, b, d, e in ((9, 18, 15, 11), (13, 18, 22, 7)): c.line(a, b, d, e, C('pale', 3))


DOOR = rows('''
....dddddd....
..ddeeeeeedd..
.ddcebebebcdb.
.dcebebebebcb.
.dceeeeeeeecb.
.dcebccccbecb.
.dcebcbbcbecb.
.dcebccccbecb.
.dceeeeeeegcb.
.dcebebebebcb.
.dcebebebebcb.
.dcebebebebcb.
.dccccccccccb.
.bbbbbbbbbbbb.''', pale='.abcde', gilt='...g')


def door(c):
    """Pale oak, round at the top, a carved sheaf where hands will go."""
    yy, xx = np.mgrid[:28, :28]; out = (np.abs(xx - 13.5) <= 10.5) & (yy <= 26) & (yy >= 1 + np.round((np.abs(xx - 13.5) / 10.5) ** 2.4 * 7)); inner = (np.abs(xx - 13.5) <= 8) & (yy <= 24) & (yy >= 3.6 + np.round((np.abs(xx - 13.5) / 8.) ** 2.4 * 6))
    c.fill(out, 'pale', 3); c.fill(out & (xx < 6), 'pale', 4); c.fill(out & (xx > 21), 'pale', 2); c.fill(inner, 'pale', 4)
    for x in range(8, 21, 4): c.fill(inner & (xx == x), 'pale', 2); c.fill(inner & (xx == x + 1), 'pale', 5)
    c.rect(6, 12, 21, 13, C('pale', 2)); c.rect(6, 11, 21, 11, C('pale', 5)); c.map(10, 14, ['..g..', '.gGg.', 'gGgGg', '.gGg.', '..g..', '..g..'], {'g': C('pale', 1), 'G': C('pale', 5)})
    c.rect(18, 15, 19, 16, C('gilt', 3)); c.dot(18, 15, C('gilt', 5)); c.rect(3, 26, 24, 26, C('pale', 1))


JACKET = rows('''
....cbbc......
..cccbbcbb....
.ccccbbcbbb...
.ccccybcbbb...
cccccbbcbabb..
cc.ccybcb.ab..
cc.cccbcb.wrrw
cc.ccybcb.rrrr
cc.cccbcb.wrrw
c..ccybcb..ab.
...cccbcb..a..
...cccbcb.....
...cbbbbb.....''', slate='..abc', gilt='....y', plaster='....w', tile='...r')


def jacket(c):
    """Bram's: buttoned where there is a button, and one elbow newer than the rest."""
    for m, t in (([(7, 4), (3.5, 8), (1.5, 15), (2, 24), (6.4, 24), (7.4, 14), (9, 9)], 3), ([(21, 4), (24.5, 8), (26.5, 15), (26, 24), (21.6, 24), (20.6, 14), (19, 9)], 2)): c.fill(poly(28, 28, m), 'slate', t + 1)
    for m, t in (([(8.5, 3), (19.5, 3), (20, 12), (19.5, 26), (8.5, 26), (8, 12)], 2), ([(8.5, 3), (12, 3), (11.4, 14), (11.4, 26), (8.5, 26), (8, 12)], 3), ([(17, 8), (19.6, 8), (19.5, 26), (17, 26)], 1)): c.fill(poly(28, 28, m), 'slate', t + 1)
    for x in (8, 19): c.rect(x, 11, x, 24, C('slate', 1))
    c.rect(1, 22, 6, 23, C('slate', 2)); c.rect(22, 22, 26, 23, C('slate', 2)); c.rect(9, 25, 19, 25, C('slate', 2))
    c.rect(21, 13, 26, 18, C('tile', 3)); c.rect(21, 13, 23, 15, C('tile', 4))
    for x, y in ((21, 12), (24, 12), (20, 16), (22, 19), (25, 19)): c.dot(x, y, C('plaster', 5))
    c.fill(poly(28, 28, [(10.4, 2), (17.6, 2), (16, 8), (14, 11), (12, 8)]), 'slate', 2); c.fill(poly(28, 28, [(12, 2), (16, 2), (14, 8)]), 'slate', 1)
    for y in (14, 18): c.dot(14, y, C('gilt', 4)); c.dot(14, y + 1, C('slate', 1))
    c.dot(14, 22, C('plaster', 4))


CAPE = rows('''
....ccccc.....
...ccyccbb....
....cccbb.....
...cccbcbb....
...ccbccba....
..cccbccbba...
..ccbbccbba...
.cccbbccbbaa..
.ccbbbcccbba..
.ccbbbcccbba..
cccbbccccbbaa.
dddbbccccbbdd.
.dddddddddd...''', red='.abc', gilt='....y', blue='...d')


def cape(c):
    """The hero's own, half the size, with a hem let down. The village's red, whatever the hero went for."""
    c.fill(poly(28, 28, [(10, 4), (18, 4), (22, 12), (25, 24), (20, 26), (14, 24.6), (8, 26), (3, 24), (6, 12)]), 'red', 2)
    c.fill(poly(28, 28, [(10, 4), (13, 4), (10, 14), (8.6, 26), (3, 24), (6, 12)]), 'red', 3); c.fill(poly(28, 28, [(18, 6), (22, 12), (25, 24), (20, 26), (19, 14)]), 'red', 1)
    c.fill(poly(28, 28, [(3, 22), (8, 24), (14, 22.6), (20, 24), (25, 22), (25, 24), (20, 26), (14, 24.6), (8, 26), (3, 24)]), 'blue', 3)
    c.fill(poly(28, 28, [(9, 2), (19, 2), (20, 6), (14, 8), (8, 6)]), 'red', 3); c.rect(13, 6, 14, 7, C('gilt', 4)); c.dot(14, 7, C('gilt', 2))
    for x in (12, 16): c.rect(x, 11, x, 20, C('red', 1))


QUILT = rows('''
.......bbwwg..
..bbwwttwwggo.
bbbwwwtttmmgo.
bwwtttmmmwwmo.
wwwttrrmmbbwo.
wttmmrrwwbbbo.
ttmmmwwwbbttwo
mmmwwbbwttttwo
mwwbbbtttmmwoo
.wwbbtttmmmwo.
...bwttmmwwo..
......tmww....''', blue='...b', plaster='.o..w', thatch='....t', moss='...m', amber='....g', red='..r')


def quilt(c):
    """Folded in four, a square of every house on it, and one of the red."""
    c.fill(poly(28, 28, [(2, 8), (21, 3), (25.6, 8), (25.6, 22), (6.4, 26), (2, 21)]), 'plaster', 2)
    for j in range(4):
        for i in range(5):
            x, y = 2 + i * 4, 8 + j * 4 - i; ramp, t = [('blue', 3), ('thatch', 4), ('moss', 3), ('plaster', 4), ('lilac', 1), ('tile', 3), ('water', 3)][(i * 3 + j * 5) % 7]
            if (i, j) == (2, 2): ramp, t = 'red', 2
            c.rect(x, y, x + 3, y + 3, C(ramp, t)); c.rect(x, y, x + 3, y, C(ramp, t + 1)); c.rect(x + 3, y, x + 3, y + 3, C(ramp, t - 1))
    for i in range(6): c.rect(21, 7 + i * 3, 25, 8 + i * 3, C(['blue', 'thatch', 'tile', 'plaster', 'moss', 'water'][i], 2)); c.rect(21, 9 + i * 3, 25, 9 + i * 3, C('plaster', 1))


SMALL = {'ploughshare': SHARE, 'ten_spearheads': HEADS, 'plain_sword': PLAIN, 'tomas_chair': CHAIR, 'straight_beam': BEAM, 'hall_door': DOOR, 'bram_jacket': JACKET, 'pip_cape': CAPE, 'maren_quilt': QUILT}
LARGE = {'ploughshare': share, 'ten_spearheads': heads, 'plain_sword': plain, 'tomas_chair': chair, 'straight_beam': beam, 'hall_door': door, 'bram_jacket': jacket, 'pip_cape': cape, 'maren_quilt': quilt}
