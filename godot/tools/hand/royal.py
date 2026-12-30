"""What stands before the castle, along its avenue and in its park (scripts/features/esplanade): the Five on their plinths, the great
fountain, the stair and its griffins, the gate in the old east wall, and all that a crown's gardener clips, waters and swears at.

python -B royal.py [folder]: draws them all again from nothing: royal.png, royal_lit.png, royal.json."""
import sys
import royal_five as five
import royal_great as great
import royal_park as park
from royal_great import step, top
from things_village import *

G = 'gilt'


# ------------------------------------------------------------------ the Five

PIGEON = ['..ab....', '.kabc...', 'ygbcc...', '.lLccc..', '.accccb.', '.accbbbd', '..aabbdd', '...r.r..']
BIRD = {'a': C('slate', 4), 'b': C('slate', 2), 'c': C('slate', 3), 'd': C('slate', 1), 'g': C('leaf', 2), 'l': C('lilac', 1), 'L': C('lilac', 2), 'k': INK, 'y': C(P, 4), 'r': C('red', 2)}
STONE_LAMP = ['...h...', '..lsm..', '.lssmd.', 'lssmmdd', '.gGGg.m', '.gYYg.m', '.gYYg.m', '.gGGg.m', 'lssmmdd', '.smmdd.']


def plinth(c, cx, g, high):
    """Two slabs and what stands between them, a plate let into it; `high` off the ground. Gives the row the feet stand on."""
    y = g - high
    top(c, cx - 14, g - 7, cx + 14, g - 5); step(c, cx - 14, g - 4, cx + 14, g)
    c.rect(cx - 11, y + 4, cx + 11, g - 5, C(S, 3)); c.rect(cx - 11, y + 4, cx - 10, g - 5, C(S, 4)); c.rect(cx + 8, y + 4, cx + 11, g - 5, C(S, 2)); c.rect(cx - 11, y + 4, cx + 11, y + 4, C(S, 1))
    c.rect(cx - 11, g - 5, cx + 11, g - 5, C(S, 1))
    top(c, cx - 13, y - 5, cx + 13, y - 1); step(c, cx - 13, y, cx + 13, y + 3)
    m = (y + 5 + g - 6) // 2
    c.rect(cx - 6, m - 2, cx + 6, m + 2, C(G, 2)); c.rect(cx - 6, m - 2, cx + 5, m - 2, C(G, 4)); c.rect(cx - 6, m - 1, cx - 6, m + 2, C(G, 3)); c.rect(cx - 5, m + 2, cx + 6, m + 2, C(G, 1)); c.rect(cx + 6, m - 1, cx + 6, m + 2, C(G, 1))
    for x0, x1, yy in ((-4, -2, -1), (0, 3, -1), (-3, 0, 1), (2, 4, 1)):
        c.rect(cx + x0, m + yy, cx + x1, m + yy, C(G, 0))
    return y - 2


def aged(c, seed, y1, much=5):
    """Fifty winters: damp in what looks up on the north side, a streak where the rain runs, a chip or two."""
    r, ledge = rng(seed), []
    cut = c.c // 8 == RAMP[S]
    up = cut & ~move(cut, 0, 1)
    for y, x in np.argwhere(up):
        if y < y1 and c.a[y + 2, x] and up[y, x - 1:x + 2].sum() > 1:
            ledge.append((x, y))
    for i in r.choice(len(ledge), much, replace=False):
        x, y = ledge[i]
        for k in range(int(r.integers(2, 4))):
            if up[y, min(c.w - 1, x + k)]:
                c.dot(x + k, y, C('moss', 3)); c.dot(x + k, y + 1, C('moss', 2))


def statue(who, high=16, extra=None, seed=1):
    body = five.FIVE[who]()
    c, yy, xx = canvas(72, 104)
    g, cx = 95, 36
    foot = plinth(c, cx, g, high)
    ink(c)
    # what it throws on its own plinth
    c.shade(ellipse(c.h, c.w, cx + 2, foot, 12, 2.4) & (c.c != INK), -1)
    aged(body, seed, 44)
    c.put(body, cx - 32, foot - 71)
    facts = extra(c, cx, foot) if extra else None
    for x, y, n in ((cx - 13, foot - 3, 5), (cx + 7, foot - 3, 4), (cx - 14, g - 7, 4), (cx - 2, foot - 3, 0)):
        if n:
            moss(c, x, y, n)
    c.map(cx + 12, g - 3, ['m.', 'mm'], {'m': C('moss', 2)})
    tuft(c, cx - 14, g, 3); tuft(c, cx + 10, g, 2)
    return done(c, cx, **(facts or {}))


def with_pigeon(c, cx, foot):
    c.put(five_line(PIGEON, BIRD), cx - 4, foot - 56)


def five_line(rows, letters):
    n = Cel(len(rows[0]) + 2, len(rows) + 2)
    n.map(1, 1, rows, letters)
    ink(n)
    return n


def with_lamp(c, cx, foot):
    """The only stone lantern in the Reach that has to be filled."""
    x, y = cx - 19, foot - 47
    k = dict(five.HEAD, g=(C(S, 4), C('flame', 2)), G=(C('pale', 4), C('flame', 3)), Y=(C('flame', 3), C('flame', 4)))
    n = Cel(c.w, c.h)
    n.map(x, y, STONE_LAMP, k); ink(n); c.put(n, 0, 0)
    return dict(flame=[x + 2, y + 5])


SCARF = ['.r.......r.', 'rRRRyRRRyRr', '.rrRyRRRyr.', '..rrrrrrRr.', '......RRr..', '......yyr..', '......RRr..', '......RRr..', '......yyr..', '......RRr..', '......r.r..']


def with_scarf(c, cx, foot):
    """Red and straw, two needles' widths; nobody has owned up to it."""
    lay(c, lambda n: n.map(cx - 6, foot - 35, SCARF, {'R': C('madder', 3), 'r': C('madder', 2), 'y': C('thatch', 4)}))


def empty():
    """The plinth he came off."""
    c, yy, xx = canvas(48, 40)
    foot = plinth(c, 23, 32, 16)
    c.map(16, foot - 3, ['.342..231.', '34422.4431', '3331..3321'], key(stone='012345'))   # what stayed: the soles of two boots
    ink(c)
    for x, y, n in ((10, foot - 2, 7), (26, foot - 3, 8), (9, 25, 6), (14, foot + 3, 5)):
        moss(c, x, y, n)
    tuft(c, 9, 32, 4); tuft(c, 14, 32, 3); tuft(c, 33, 32, 4)
    return done(c, 23)


def fallen():
    """Oskar, flat on his back since nobody remembers when. The grass has gone round him, out of respect."""
    him = five.oskar(armed=False)
    n = Cel(him.h, him.w)                                     # head to the left: turned over its corner, the light stays where it was
    n.c, n.glow = him.c.T.copy(), him.glow.T.copy()
    y0, y1, x0, x1 = *np.nonzero(n.a.any(1))[0][[0, -1]], *np.nonzero(n.a.any(0))[0][[0, -1]]
    c, yy, xx = canvas(int(x1 - x0) + 16, int(y1 - y0) + 16)
    c.put(n, 8 - x0, 8 - y0)
    g = 8 + y1 - y0
    aged(c, 9, g, 6)
    r = rng(5)
    for x in range(24, c.w):                                  # sunk into it, up to the beard
        col = np.nonzero(c.a[:, x])[0]
        if len(col):
            k = int(col.max()) - 1 - int(round(1.2 + np.sin(x / 3.1)))
            c.c[k:, x] = -1
    for x in range(24, c.w - 8, 5):
        col = np.nonzero(c.a[:, x])[0]
        if len(col):
            tuft(c, x - 1, int(col.max()) - 1, 2 + int(r.integers(0, 3)))
    for x, y in ((6, 9), (46, 31), (54, 9)):                  # daisies, where he can't reach
        lay(c, lambda q: q.map(x, y, ['.a.', 'aba', '.a.'], {'a': C(P, 5), 'b': C('amber', 4)}), line=('grass', 1))
    return done(c, c.w // 2)


def pieces():
    p = dict(statue_tam=statue('tam', seed=3), statue_oskar=statue('oskar', extra=with_pigeon, seed=4), statue_liane=statue('liane', extra=with_lamp, seed=5),
             statue_morvax=statue('morvax', 19, seed=6), statue_maren=statue('maren', extra=with_scarf, seed=8), plinth=empty())
    return dict({name: (cel, dict(cells=[2, 1], **facts)) for name, (cel, facts) in p.items()}, statue_fallen=(lambda q: (q[0], dict(cells=[4, 2], **q[1])))(fallen()), **park.pieces(), **great.pieces())


def sheet(p, path, wide=300, k=4, ground=(132, 185, 75, 255)):
    """All of them side by side, large: to look at."""
    x = y = row = 4
    placed = []
    for name, (cel, facts) in p.items():
        im = (cel[0] if isinstance(cel, list) else cel).image()
        if x + im.width > wide:
            x, y, row = 4, y + row + 4, 0
        placed.append((im, x, y)); x, row = x + im.width + 4, max(row, im.height)
    out = Image.new('RGBA', (wide, y + row + 4), ground)
    for im, x, y in placed:
        out.alpha_composite(im, (x, y))
    big(out.convert('RGB'), k).save(path)


if __name__ == '__main__':
    p = pieces()
    if len(sys.argv) > 2 and sys.argv[1] == 'look':           # python royal.py look OUT.png [names' first letters ...]
        sheet({n: q for n, q in p.items() if len(sys.argv) < 4 or n.startswith(tuple(sys.argv[3:]))}, sys.argv[2])
    else:
        pack('royal', p, sys.argv[1] if len(sys.argv) > 1 else WORLD)
        print(len(p), 'pieces')
