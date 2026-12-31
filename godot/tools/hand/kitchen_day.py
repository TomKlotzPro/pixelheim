"""What a banquet leaves to wash in the castle's kitchen: `python kitchen_day.py` draws assets/world/kitchen_day.png and its json
(KitchenDay stands them on the long table and in the sink)."""
import sys

from kit import WORLD, pack
from things_shapes import *


def left(c, cx):
    """The line round it, an empty pixel all round that, its foot."""
    n = Cel(c.w + 2, c.h + 2)
    n.put(c, 1, 1); ink(n)
    return n, {'foot': [cx + 1, n.h - 2], 'cells': [1, 1]}


def plates(n, lean, seed):
    """`n` of them, as high as somebody dared, and what that one left on the last."""
    w, h = 30, 14 + 2 * n
    c, yy, xx = canvas(w, h)
    g, cx, y = rng(seed), w // 2 - 1, h - 5
    for k in range(n):
        x = cx + lean * (k / n) ** 1.6 + (int(g.integers(0, 3)) - 1) * .7
        m = ellipse(h, w, x, y - 2 * k, 8 - (k % 5 == 3) - (k > n - 3), 2.5)
        c.fill(move(m, 0, 1), 'ivory', 1 + k % 2); c.fill(m, 'ivory', 4); c.fill(m & ~move(m, 1, 1), 'ivory', 5)
        if k % 4 == 1:
            c.fill(move(m, 0, 1) & ~m, 'woad', 3)
    y -= 2 * n - 2
    c.fill(ellipse(h, w, x, y, 4.6, 1.2), 'ivory', 3); c.fill(ellipse(h, w, x - 1, y, 2.4, .8), 'copper', 3)
    c.line(x + 1, y - 1, x + 6, y - 4, C('tar', 4)); c.line(x + 2, y - 1, x + 6, y - 3, C('tar', 2))
    return left(c, cx)


def pans():
    """The big one is face down, sulking; the small one is on it, still stuck to its ladle."""
    w, h = 44, 42
    c, yy, xx = canvas(w, h)
    cx, y = 18, h - 4
    for x, rx, top, ramp in ((cx, 12, 13, 'copper'), (cx + 1, 8, 9, 'blackiron')):
        m = (ellipse(h, w, x, y - 3, rx, top) & (yy <= y - 3)) | ellipse(h, w, x, y - 3, rx + 1, 2.6)
        q = np.hypot((xx - x) / rx + .45, (yy - y + 3) / top + .55)
        c.fill(m, ramp, np.select([q < .3, q < .8, q < 1.2], [4, 3, 2], 1)); c.fill(ellipse(h, w, x, y - 2, rx + 1, 2) & (yy > y - 3), ramp, 1)
        y -= top - 1
        if ramp == 'copper':
            c.line(x + rx - 1, y + 6, x + rx + 6, y + 3, C('copper', 2)); c.line(x + rx - 1, y + 5, x + rx + 6, y + 2, C('copper', 4))
    c.line(cx - 2, y - 1, cx - 9, y - 7, C('oak', 3)); c.line(cx - 2, y - 2, cx - 9, y - 8, C('oak', 4)); c.fill(ellipse(h, w, cx - 1, y - 1, 3, 1.4), 'oak', 3)
    return left(c, cx)


def suds():
    """Up to the elbows, and a plate that has been let go of."""
    w, h = 32, 18
    c, yy, xx = canvas(w, h)
    m = np.zeros((h, w), bool)
    for x, y, r in ((6, 13, 3.4), (11, 11, 4.4), (17, 10, 5), (22, 12, 4), (26, 14, 2.6), (14, 14, 3), (20, 14, 3)):
        m |= ellipse(h, w, x, y, r, r * .9)
    c.fill(ellipse(h, w, 22, 7, 5, 4.4), 'ivory', 3); c.fill(ellipse(h, w, 21.6, 6.6, 4.4, 3.8), 'ivory', 4); c.fill(ellipse(h, w, 22, 7, 2.6, 2.2), 'ivory', 3)
    c.fill(m, 'ice', 3)
    for x, y, r in ((6, 12, 2.4), (11, 10, 3.2), (17, 9, 3.6), (22, 11, 2.8)):
        c.fill(ellipse(h, w, x - .6, y - .6, r, r * .8) & m, 'ice', 4); c.fill(ellipse(h, w, x - 1.4, y - 1.4, r * .5, r * .4) & m, 'ice', 5)
    c.fill(m & ~move(m, -1, -1), 'ice', 2)
    return left(c, 15)


if __name__ == '__main__':
    pack('kitchen_day', {'plates_tower': plates(13, 5, 4), 'plates_pile': plates(7, -2, 9), 'pans_dirty': pans(), 'suds': suds()}, sys.argv[1] if len(sys.argv) > 1 else WORLD)
