"""The walls and the floors of two of the castle's rooms: the winter garden's wet flags round its basin, the kitchen's tiles.

Whole rooms, painted by rooms.py's `shell` (its GREAT); the garden's glass is a piece of its own (furniture_garden.py)."""
from masonry import *

S = 'stone'
BASIN = (208, 60)                                                             # its middle on the garden's floor


def garden_wall(c):
    """What the glass stands on; nothing of it is seen but the foot."""
    ashlar(c, 0, 0, c.w - 1, 31, 43, 3, 8, 23)


def _puddle(c, x, y, rx, ry, seed):
    """Rain that came in, or the can: the sky lies in it."""
    yy, xx = grid_of(c)
    rag = (noise(c.h, c.w, 7, seed, 4) - .5) * .7
    q = np.hypot((xx - x) / rx, (yy - y) / ry) + rag
    c.shade((q < 1.45) & (q >= 1), -1)
    m = q < 1
    c.fill(m, 'slate', 3); c.fill(m & ~move(m, 0, 1), 'slate', 1); c.fill(m & move(m, 0, 1) & ~move(m, 0, 2) & (xx < x + rx * .4), 'slate', 2)
    for dx, dy, n in ((-rx * .4, 0, rx * .5), (rx * .05, ry * .45, rx * .4)):
        c.fill(m & (yy == int(y + dy)) & (xx >= x + dx) & (xx < x + dx + n), 'ice', 4)


def garden_floor(c, worn):
    """Flags that are never dry, moss where nobody treads; round the basin two rings of cut stone, laid by somebody with a string and a nail."""
    from rooms import flags
    flags(c, 131, [(S, 2)], (15, 20), (28, 50))
    yy, xx = grid_of(c)
    edge = np.minimum(np.minimum(xx, c.w - 1 - xx), np.minimum(yy, c.h - 1 - yy))
    joint = c.c // 8 == RAMP['soot']
    c.fill(joint, S, 1)
    c.shade(~joint & (noise(c.h, c.w, 34, 61, 9) < .37), 1)                   # where it has had time to dry
    green = noise(c.h, c.w, 17, 8, 11) + np.clip(1 - edge / 34, 0, 1) * .42
    c.fill(joint & (green > .74), 'moss', 1); c.fill(joint & (green > .92), 'moss', 2); c.fill(move(joint, 0, -1) & ~joint & (green > 1.06), 'moss', 2)
    bx, by = BASIN
    q = np.hypot((xx - bx) / 78, (yy - by) / 43)
    a = (np.degrees(np.arctan2((yy - by) / 43, (xx - bx) / 78)) + 360) % 360
    g = rng(5)
    for lo, hi, n, t in ((.84, 1.0, 40, 3), (.60, .84, 30, 2)):
        ring = (q < hi) & (q >= lo)
        k = (a * n / 360).astype(int)
        tones = t + g.choice([0, 0, 0, 0, -1], n)
        c.fill(ring, S, tones[k])
        c.fill(ring & ((a * n / 360) % 1 < 360 / n * .009 + .012 / lo), S, 1)
        c.fill(ring & (q > hi - .022), S, 1); c.fill(ring & (q < lo + .02) & (yy < by), S, t + 1)
    c.fill((q >= 1) & (q < 1.03), 'soot', 1)
    c.fill((np.abs(q - .845) < .012) & (green > .6), 'moss', 2)
    for x, y, rx, ry, seed in ((146, 133, 18, 5, 3), (222, 121, 15, 4, 7), (280, 104, 9, 3, 11), (46, 40, 12, 3, 13)):
        _puddle(c, x, y, rx, ry, seed)
    x0, y0 = 176, 141                                                         # where it all goes in the end
    c.rect(x0 - 1, y0 - 1, x0 + 17, y0 + 8, C(S, 1)); c.rect(x0, y0, x0 + 16, y0 + 7, C('blackiron', 0))
    for x in range(x0, x0 + 17, 4):
        c.rect(x, y0, x, y0 + 7, C('blackiron', 3))
    c.rect(x0, y0, x0 + 16, y0, C('blackiron', 3)); c.rect(x0, y0 + 7, x0 + 16, y0 + 7, C('blackiron', 2))


ROSE = ['..b..', '.b.b.', 'b.B.b', '.b.b.', '..b..']


def kitchen_wall(c):
    """The castle's cornice, limewash under it, and two rows of glazed tiles nobody has chipped twice in the same place."""
    from rooms import lime
    lime(c, 5, 14, 97, 4, .8, 0)
    c.rect(0, 13, c.w - 1, 28, C('ivory', 2))
    g = rng(29)
    for j in range(2):
        for i in range(c.w // 8 + 1):
            x, y = i * 8, 13 + j * 8
            t = 4 if g.random() < .18 else 3
            c.rect(x, y, x + 6, y + 6, C('ivory', t)); c.rect(x, y, x + 3, y, C('ivory', 4)); c.rect(x + 6, y + 2, x + 6, y + 6, C('ivory', 2))
            if j == 0 and i % 2 == 0:
                c.map(x + 1, y + 1, ROSE, {'b': C('woad', 3), 'B': C('woad', 2)})
            if g.random() < .06:
                c.map(x + 4, y + 4, ['.p', 'pp'], {'p': C('hide', 3)})
    c.rect(0, 11, c.w - 1, 12, C('timber', 3)); c.rect(0, 11, c.w - 1, 11, C('timber', 4)); c.rect(0, 13, c.w - 1, 13, C('timber', 1))
    c.rect(0, 0, c.w - 1, 4, C(S, 3)); c.rect(0, 0, c.w - 1, 0, C(S, 5)); c.rect(0, 3, c.w - 1, 4, C(S, 2)); c.rect(0, 5, c.w - 1, 5, C(S, 0)); c.rect(0, 6, c.w - 1, 6, C('ivory', 2))
    c.rect(0, 29, c.w - 1, 31, C(S, 2)); c.rect(0, 29, c.w - 1, 29, C(S, 4)); c.rect(0, 31, c.w - 1, 31, C(S, 0))


HEARTH = (112, 304)                                                           # the hearth's stone on the kitchen's floor, from and to


def kitchen_floor(c, worn):
    """Square tiles of the valley's clay, scrubbed every night for a generation; stone before the fire, where the fat falls."""
    from rooms import flags
    g = rng(83)
    n = 13
    c.rect(0, 0, c.w - 1, c.h - 1, C('soil', 1))
    for j in range(c.h // n + 1):
        for i in range(-1, c.w // n + 1):
            x, y = max(0, i * n + (j % 2) * (n // 2)), j * n
            dark = g.random() < .13                                           # ochre, not red: the sun through a window turns red clay pink
            c.rect(x, y, x + n - 2, y + n - 2, C('boulder', 2) if dark else C('oak', 3)); c.rect(x, y + n - 2, x + n - 2, y + n - 2, C('oak', 2))
            if g.random() < .3:
                c.rect(x + 1, y, x + int(g.integers(3, 8)), y, C('oak', 3 if dark else 4))
            if g.random() < .07:
                a, b = x + int(g.integers(2, 9)), y + 1
                while b < y + n - 2:
                    c.dot(a, b, C('soil', 1)); b += 1; a += int(g.choice([-1, 0, 1]))
    if worn is not None:
        soft = worn + (noise(c.h, c.w, 26, 3, 9) - .5) * .7
        c.fill((soft > .86) & (c.c == C('oak', 3)), 'oak', 4)                # where everybody walks, they have gone pale
    x0, x1, deep = *HEARTH, 38
    s = Cel(x1 - x0 + 1, deep)
    flags(s, 97, [('ash', 3), ('ash', 3), ('ash', 2)], (14, 18), (24, 40))
    s.rect(0, deep - 4, s.w - 1, deep - 1, C(S, 2)); s.rect(0, deep - 4, s.w - 1, deep - 4, C(S, 3)); s.rect(0, deep - 1, s.w - 1, deep - 1, C(S, 0))
    for x in (0, s.w - 4):
        s.rect(x, 0, x + 3, deep - 1, C(S, 2)); s.rect(x, 0, x, deep - 1, C(S, 3)); s.rect(x + 3, 0, x + 3, deep - 1, C(S, 0))
    for x in range(23, s.w - 8, 31):
        s.rect(x, deep - 3, x, deep - 2, C(S, 1))
    c.put(s, x0, 0)
