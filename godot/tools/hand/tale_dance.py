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
    """What nobody washed off: the figure as it was danced, gone over again by whoever passes with a bit of chalk. Each print has the
    paving's shade along its lower side, or chalk on pale stone at noon is nothing at all."""
    c = Cel(78, 46)
    steps = ((50, 31, 0), (30, 31, 1), (30, 9, 0), (50, 9, 3))
    for n, (x, y, t) in enumerate(steps):
        q = chalk(SOLES, t)
        q.c[1 + n, 2 + n * 2] = -1                                 # a little of it gone, never a hole in a sole
        under = Cel(q.w, q.h)
        under.c = np.where(q.a, C('earth', 1), -1)
        for dx, dy in ((1, 1), (0, 1)):
            c.put(under, x - q.w // 2 + dx, y - q.h // 2 + dy)
        c.put(q, x - q.w // 2, y - q.h // 2)
    for x, y, t in ((62, 20, 1), (18, 20, 3)):                     # and where she wrote which way it went
        for i in range(7):
            c.dot(x - 3 + i, y, C(W, 4))
        for i in (1, 2):
            s = -1 if t == 1 else 1
            c.dot(x + s * 3 - s * i, y - i, C(W, 4)); c.dot(x + s * 3 - s * i, y + i, C(W, 4))
    return c


if __name__ == '__main__':
    out = {n: (chalk(SOLES, t),) for n, t in (('u', 0), ('l', 1), ('d', 2), ('r', 3))}
    out['t'] = (chalk(CURL),)
    out = {n: (c, middle(c)) for n, (c,) in out.items()}
    out['ring'] = [ring(k) for k in range(7)], dict(foot=[21, 15], flat=True)
    c = left_over()
    out['left_over'] = c, middle(c)
    pack('tale_dance', out, sys.argv[1] if len(sys.argv) > 1 else WORLD, 512)
