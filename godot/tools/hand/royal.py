"""What stands before the castle, along its avenue and in its park (scripts/features/esplanade): the Five on their plinths, the great
fountain, the stair and its griffins, the gate in the old east wall, and all that a crown's gardener clips, waters and swears at.

python -B royal.py [folder]: draws them all again from nothing: royal.png, royal_lit.png, royal.json."""
import sys
import masonry as M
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


def pieces():
    p = dict(statue_tam=statue('tam', seed=3), statue_oskar=statue('oskar', extra=with_pigeon, seed=4), statue_liane=statue('liane', extra=with_lamp, seed=5),
             statue_morvax=statue('morvax', 19, seed=6), statue_maren=statue('maren', extra=with_scarf, seed=8))
    return dict({name: (cel, dict(cells=[2, 1], **facts)) for name, (cel, facts) in p.items()}, **park.pieces(), **great.pieces())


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
