"""Ulla's dance, in chalk on the square's paving (scripts/features/tale_dance): where the feet go, each way they point, the curl of an about turn,
the ring that closes as the beat comes, and what is left of it all once it is told. python -B tale_dance.py [folder] packs
assets/world/tale_dance.png and .json."""
import sys
from kit import *

W, F = 'pallor', 'stone'
## A step, toes up: two soles and two heels, one foot ahead of the other, as somebody draws them who has chalked a good many lines on a drill yard.
SOLES = ['.ww..........',
         'wwww.....ww..',
         'wwww....wwww.',
         'wwww....wwww.',
         '.www....wwww.',
         '.wf.....www..',
         '.........fw..',
         '.www.........',
         '.wf.....www..',
         '.........fw..']
CURL = ['.....wwwwwww.....',
        '...ww.......ww...',
        '..w...........w..',
        '.w.............w.',
        '.w...............',
        '.w..........w...w',
        '..w..........w.ww',
        '...ww.........www',
        '.....wwwwww..wwww']


def chalk(rows, turns=0):
    grid_ = np.array([list(r) for r in rows])
    grid_ = np.rot90(grid_, turns)
    c = Cel(grid_.shape[1] + 2, grid_.shape[0] + 2)
    c.map(1, 1, [''.join(r) for r in grid_], {'w': C(W, 5), 'f': C(W, 3)})
    return c


def middle(c):
    return dict(foot=[c.w // 2, c.h // 2], flat=True)


def ring(k):
    """One of the seven widths it closes through, the chalk skipping where the paving dips."""
    c = Cel(42, 30)
    yy, xx = np.mgrid[:30, :42]
    rx, ry = 9.5 + k * 1.6, 7 + k * 1.05
    r = np.hypot((xx - 20.5) / rx, (yy - 14.5) / ry)
    at = (np.arctan2(yy - 14.5, xx - 20.5) * 8 / np.pi).astype(int)
    c.fill((abs(r - 1) < .6 / ry) & ((at % 5 != 2) | (k == 0)), W, 5 if k < 3 else 4)
    return c


def left_over():
    """What nobody washed off: the figure as it was danced, worn by a few hundred feet."""
    c = Cel(74, 42)
    for n, (x, y, t) in enumerate(((58, 29, 0), (26, 28, 1), (9, 8, 0), (41, 9, 3), (58, 8, 2))):
        q = chalk(SOLES, t)
        q.c = np.where(q.c >= 0, C(F, 4), -1)
        keep = rng(40 + n).random((q.h, q.w)) > .3
        q.c = np.where(keep, q.c, -1)
        c.put(q, x - 6, y - 4) if x - 6 >= 1 else c.put(q, 1, y - 4)
    return c


if __name__ == '__main__':
    out = {n: (chalk(SOLES, t),) for n, t in (('u', 0), ('l', 1), ('d', 2), ('r', 3))}
    out['t'] = (chalk(CURL),)
    out = {n: (c, middle(c)) for n, (c,) in out.items()}
    out['ring'] = [ring(k) for k in range(7)], dict(foot=[21, 15], flat=True)
    c = left_over()
    out['left_over'] = c, middle(c)
    pack('tale_dance', out, sys.argv[1] if len(sys.argv) > 1 else WORLD, 512)
