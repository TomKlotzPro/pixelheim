"""The jewel case on Odo's list (icons.py): a casket open on its green velvet, a necklace in its lid and rings before it."""
from things_shapes import *

CASE = key(chestnut='012345', gilt='.efgG', underwood='.tuvw', madder='.qrR', silver='.lmM', ivory='...iI')
RING_RED = ['.Rr.', '.qr.', 'M..m', '.ml.']
RING_GOLD = ['.II.', '.iI.', 'G..f', '.fe.']


def small(c):
    c.map(1, 1, [
        '..4333333332..',
        '.4ttttttttt31.',
        '.3tf.ttt.fu21.',
        '.3ttfttttfu21.',
        '.3tttfttfuu21.',
        '.3ttttgGuuu21.',
        '.3ttttRruuu21.',
        '.3uuuuqruuu21.',
        '44444444444433',
        '3ttRrtttMMtt21',
        '3uMqrmuGuufu21',
        '33333gGG333332',
        '2222222f222221',
        '.111111111111.'], CASE)


def large(c):
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    lid = (xx >= 3) & (xx <= 24) & (yy >= 1) & (yy <= 14) & ~((yy == 1) & ((xx < 5) | (xx > 22))) & ~((yy == 2) & ((xx == 3) | (xx == 24)))
    c.fill(lid, 'chestnut', 2); c.fill(lid & ~move(lid, 1, 1), 'chestnut', 4); c.fill(lid & ~move(lid, -1, 0), 'chestnut', 1)
    inner = (xx >= 5) & (xx <= 22) & (yy >= 3) & (yy <= 14)
    c.fill(inner, 'underwood', 2); c.fill(inner & (xx + yy < 18), 'underwood', 3); c.fill(inner & ~move(inner, 1, 1), 'underwood', 1)
    c.map(9, 4, ['f........e', '.f......e.', '..f....e..', '...fgGe...', '....Rr....', '...Rrrq...', '...rrqq...', '....rq....'], CASE)
    c.rect(1, 15, 26, 25, C('chestnut', 2)); c.rect(1, 15, 1, 25, C('chestnut', 4)); c.rect(26, 15, 26, 25, C('chestnut', 0))
    c.rect(1, 15, 26, 15, C('gilt', 2)); c.rect(1, 15, 14, 15, C('gilt', 4))
    c.rect(3, 16, 24, 20, C('underwood', 2)); c.rect(3, 16, 24, 16, C('underwood', 1)); c.rect(3, 20, 24, 20, C('underwood', 3))
    for x, ring in ((4, RING_GOLD), (12, RING_RED), (20, RING_GOLD)):
        c.map(x, 16, ring, CASE)
    c.rect(1, 21, 26, 21, C('chestnut', 4)); c.rect(1, 25, 26, 25, C('chestnut', 1))
    c.map(11, 21, ['Gggffe', '.g22e.', '..ge..'], CASE)
    c.rect(2, 26, 4, 26, C('chestnut', 1)); c.rect(23, 26, 25, 26, C('chestnut', 0))


SMALL = {'home_jewels': small}
LARGE = {'home_jewels': large}
