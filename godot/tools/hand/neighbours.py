"""What the people across the river leave out of doors (scripts/yards.gd): the baker's flour and who sleeps on it, the
playhouse's bills and its cloud, the carpenter's planks, the bath-keeper's towels and his tub, the counting house's chest.

python -B neighbours.py [folder]: draws the family `neighbours` again from nothing."""
import sys

import things
from things_shapes import *
from things_village import LINEN, WORN, IRON, O, bag, box, cask, grain, head, hung, level, nail, tuft, upright, wheel

CAT = '''
...k..k..........
..kakkak.........
..aaaaaa..bbbb...
..kkaakk.bbabbbb.
..aaawaaabbabbabb
...awwaabbabbabbb
..ccaaabbbbbbbbbc
.cbcbcbcbbbbbbbcc
..cccccccccccccc.'''.split()


def flour():
    """Up since three, and three sacks down. The tabby has the warm one, and the marks of it on its feet."""
    c, yy, xx = canvas(48, 40)
    g = 33
    for x, foot, rx, ry, lean, patch, mark in ((13, g - 1, 7, 7.4, -1, False, True), (32, g - 1, 7, 6.6, 1, True, False)):
        lay(c, bag, x, foot, rx, ry, lean, patch, mark)
    lay(c, bag, 22, g, 7.6, 6, 0, False, True)
    lay(c, lambda n: n.map(14, 11, CAT, {'k': C('umber', 1), 'a': C('crown', 3), 'b': C('crown', 2), 'c': C('crown', 1), 'w': C(LINEN, 5)}))
    c.fill(ellipse(40, 48, 38, g + .5, 6.5, 1.6) & ~c.a, LINEN, 5)          # what ran out of the last one
    c.fill(ellipse(40, 48, 40, g + 1, 4, 1) & (c.c == C(LINEN, 5)), LINEN, 4)
    ink(c)
    return things.done(c, 23)


def bills():
    """Tonight's, and the night's after: whatever they play, the bag is large."""
    c, yy, xx = canvas(46, 48)
    g = 41
    for x in (6, 36):
        upright(c, x, 6, x + 2, g, 3, x)
    level(c, 4, 8, 41, 10, 4, 3); level(c, 5, 30, 40, 32, 3, 5)
    c.rect(9, 11, 35, 29, C(O, 1)); grain(c, box(c, 9, 11, 35, 29), 4, 5)
    def sheet(n, x0, ground, tone):
        n.rect(x0, 11, x0 + 12, 28, C(ground, tone)); n.rect(x0, 11, x0 + 12, 11, C(ground, tone + 1)); n.rect(x0, 28, x0 + 12, 28, C(ground, tone - 1)); n.rect(x0 + 12, 11, x0 + 12, 28, C(ground, tone - 1))
    lay(c, sheet, 8, 'madder', 2)
    c.map(10, 14, ['....s....', '...s.s...', '..s...s..', '.hhhhhhh.', 'hhhhhhhhh', 'hhaaaaahh', 'hhhhyhhhh', '.hhhhhhh.'], {'s': C('hide', 4), 'h': C('hide', 3), 'a': C('hide', 1), 'y': C('gilt', 4)})
    for x, y in ((9, 13), (18, 12), (9, 25), (13, 24), (17, 26), (19, 23)):  # and gold thrown at it
        c.dot(x, y, C('gilt', 4)); c.dot(x + 1, y, C('gilt', 2))
    lay(c, sheet, 23, 'woad', 1)
    c.fill(ellipse(48, 46, 31.5, 15.5, 3, 3) & ~ellipse(48, 46, 33, 14.6, 2.6, 2.6), P, 5)
    c.map(24, 18, ['.w.......', '.www.....', 'wwww.....', '..wwwwww.', '..wwwwwww', '..wwwwwvw', '..w.w.v.v', '..w.w.v.v'], {'w': C(P, 5), 'v': C(P, 3)})
    c.map(32, 25, ['..ww', '.www', '..w.'], {'w': C('woad', 1)})              # its corner has come away
    for x, y in ((9, 12), (19, 12), (24, 12), (34, 12)):
        nail(c, x, y)
    ink(c); tuft(c, 4, g, 2); tuft(c, 37, g, 3)
    return things.done(c, 22)


def cloud():
    """It is painted on both sides, for it turns round between the acts. Its rain is on strings."""
    c, yy, xx = canvas(66, 60)
    g = 53
    lay(c, rod, [(44, 40), (52, 20)], .9, O, 3)                                # what holds it up behind
    shape = np.zeros((60, 66), bool)
    for x, y, rx, ry in ((14, 26, 9, 8), (25, 18, 11, 11), (39, 17, 10, 10), (50, 25, 9, 8), (32, 27, 22, 8)):
        shape |= ellipse(60, 66, x, y, rx, ry)
    shape &= yy <= 32
    def board(n):
        n.fill(shape, P, 4)
        n.fill(shape & ~move(shape, 2, 2), P, 5)
        low = shape & ~move(shape, 0, -5) | (shape & (yy > 27))
        n.fill(low, 'woad', 4); n.fill(shape & ~move(shape, 0, -2), 'woad', 3)
        for x, y, r in ((15, 25, 4), (26, 17, 5), (40, 17, 5), (50, 25, 4)):   # the scene painter's curls, one stroke each
            rod(n, arc(x, y, r, 200, -60, 12), .7, 'woad', 3)
        n.fill(shape & ~move(shape, -1, 0) & (xx > 50), 'woad', 2)
        for x in (22, 43):
            n.rect(x, 9 if x < 30 else 8, x, 32, C('woad', 2))                 # three boards wide, and it shows
    lay(c, board)
    for x, y in ((12, 32), (21, 32), (30, 32), (41, 32), (50, 32)):
        c.rect(x, y + 1, x, y + 3, C(LINEN, 3)); lay(c, lambda n: n.map(x - 1, y + 3 + (x % 3), ['.b.', 'bab', 'bbc', '.c.'], {'a': C('blue', 4), 'b': C('blue', 3), 'c': C('blue', 1)}))
    level(c, 10, 41, 54, 43, 4, 3); level(c, 10, 44, 54, 46, 3, 5)
    for x, t in ((10, 4), (31, 3), (52, 3)):
        upright(c, x, 39, x + 2, 47, t); nail(c, x + 1, 42)
    lay(c, rod, [(53, 43), (62, 40)], 1.1, O, 3)
    wheel(c, 20, 47, 5.6, 6); wheel(c, 45, 47, 5.6, 6, new=2)
    lay(c, cask, 57, 47, 52, 3, .6, (49,)); c.rect(55, 46, 59, 46, C('woad', 4)); lay(c, rod, [(58, 46), (61, 41)], .6, O, 4)      # the pot, still wet
    ink(c); tuft(c, 30, g, 3)
    return things.done(c, 32)


def planks():
    """Four, straight. The fifth is on the ground, and knows why."""
    c, yy, xx = canvas(66, 38)
    g = 31
    for x in (13, 47):
        for a, b in ((x + 1, x - 4), (x + 1, x + 6)):
            rod(c, [(a, 19), (b, g - 1)], 1, O, 2)
        c.rect(x - 2, 26, x + 4, 26, C(O, 1)); level(c, x - 5, 17, x + 7, 19, 3, x)
    for i, (x0, x1, y, ramp, t) in enumerate(((4, 58, 14, 'hide', 4), (7, 61, 11, 'hide', 3), (5, 56, 8, 'hide', 4))):
        lay(c, lambda n: (level(n, x0, y, x1, y + 2, t, i + 2, (), ramp), n.rect(x0, y, x0 + 1, y + 2, C(ramp, 5)), n.rect(x1, y, x1, y + 2, C(ramp, 2))), line=(O, 0))
    def saw(n):
        n.fill(poly(38, 66, [(22, 6), (40, 6), (40, 10), (25, 8)]), 'stone', 4); n.rect(22, 6, 40, 6, C('stone', 5))
        for x in range(26, 41, 2):
            n.dot(x, 9 + (x > 32), C('stone', 2))
        n.map(40, 3, ['.ooo.', 'oo.oo', 'o...o', 'oo.oo', '.ooo.'], {'o': C('madder', 2)})
    lay(c, saw)
    lay(c, level, 24, g, 50, g + 2, 4, 9, (), 'hide')                           # and the one that isn't
    for x, y in ((17, g + 1), (20, g), (9, g + 1), (55, g + 1), (57, g)):        # shavings
        c.map(x, y, ['oO', 'O.'], {'o': C('hide', 5), 'O': C('hide', 3)})
    ink(c); tuft(c, 4, g + 1, 2); tuft(c, 59, g + 1, 2)
    return things.done(c, 32)


def towels():
    """All alike, so that nobody can say he took the wrong one. Somebody has."""
    c, yy, xx = canvas(62, 42)
    x0, x1, g = 8, 51, 36
    rope = lambda x: int(round(9 + 4.4 * 4 * (x - x0) / (x1 - x0) * (1 - (x - x0) / (x1 - x0))))
    for i, x in enumerate((11, 21, 31, 41)):
        def towel(n):
            hung(n, rope, x, 8, 13 if i != 2 else 9, P, 4, i * 1.7)
            y = rope(x)
            n.fill(n.a & ((yy == y + (9 if i != 2 else 5)) | (yy == y + (11 if i != 2 else 7))), 'madder' if i == 2 else 'woad', 3)
        lay(c, towel)
    for x, lean in ((x0 - 2, 0), (x1 - 1, 1)):
        for y in range(5, g + 1):
            for k, t in enumerate((4, 3, 1)):
                c.dot(x + k + lean * (y < 16), y, C(O, t))
        grain(c, box(c, x + 1, 12, x + 1, g), x, 3, True); c.rect(x + lean, 5, x + 1 + lean, 5, C(O, 5))
    ink(c)
    for x in range(x0 + 1, x1):
        c.dot(x, rope(x), C(LINEN, 5 if x % 4 else 3))
    for x in (12, 18, 22, 28, 32, 38, 42, 48):
        c.rect(x, rope(x) - 1, x, rope(x) + 1, C(O, 5))
    y = rope(x0 + 2)
    return things.done(c, 29.5, sway=[[10, y, 40, g - y - 4]])


def bathtub():
    """For the feet, and for those who only came to listen."""
    c, yy, xx = canvas(44, 36)
    cx, y0, g = 21, 16, 28
    cask(c, cx, y0, g, 14, 1, (20, 25), {1: -1, 3: 1}, sawn=.5)
    def water(n, well):
        n.fill(well, 'water', 3); n.fill(well & (yy < y0), 'water', 1); n.rect(cx - 9, y0, cx - 3, y0, C('water', 4)); n.rect(cx + 2, y0 + 1, cx + 8, y0 + 1, C('water', 4))
        for x, y in ((cx - 6, y0 + 1), (cx + 5, y0 - 1), (cx, y0 + 2)):
            ball(n, x, y, 2.6, 1.3, P, (6, 5, 5, 4), well)
    head(c, cx, y0, 15, 4.6, water)
    lay(c, hung, lambda x: y0 + 1, cx + 7, 7, 8, P, 4, 1)                        # a towel over its rim
    c.rect(cx + 7, y0 + 7, cx + 13, y0 + 7, C('woad', 3))
    lay(c, ball, 5, g - 2, 3.4, 2.2, 'hide', (5, 4, 3, 2))                      # the sponge
    ink(c); tuft(c, 8, g + 2, 2)
    return things.done(c, cx, mouths=[[cx - 5, y0 - 3], [cx + 4, y0 - 4]])


def strongbox():
    """Three locks, three keys, three people who don't have lunch together. One coin short."""
    c, yy, xx = canvas(38, 34)
    x0, x1, g = 6, 30, 28
    m = box(c, x0, 12, x1, g)
    c.fill(m, 'slate', 2); c.fill(m & (yy < 14), 'slate', 3); c.rect(x0, 12, x1, 12, C('slate', 4)); c.rect(x0, 18, x1, 18, C('slate', 0)); c.rect(x0, 19, x1, 19, C('slate', 3)); c.rect(x0, g, x1, g, C('slate', 0)); c.rect(x1, 12, x1, g, C('slate', 1))
    for x in (x0 + 2, 17, x1 - 4):
        c.rect(x, 12, x + 2, g, C(IRON, 3)); c.rect(x, 12, x, g, C(IRON, 4)); c.rect(x + 2, 12, x + 2, g, C(IRON, 1))
        for y in (14, 26):
            c.dot(x + 1, y, C('gilt', 3))
        lay(c, lambda n: n.map(x - 1, 17, ['.sss.', '.s.s.', 'ggggg', 'gGkgo', 'ggkgo', '.ooo.'], {'s': C('stone', 4), 'g': C('gilt', 3), 'G': C('gilt', 4), 'o': C('gilt', 1), 'k': INK}))
    lay(c, level, 4, g, 32, g + 2, 3, 4)
    ink(c); tuft(c, 3, g + 2, 2)
    return things.done(c, 18)


PIECES = (flour, bills, cloud, planks, towels, bathtub, strongbox)
if __name__ == '__main__':
    pack('neighbours', {'neighbour_' + f.__name__: f() for f in PIECES}, *sys.argv[1:2])
