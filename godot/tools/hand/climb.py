"""The climb to the Frostgate: Liane's cairns with their bowls, cold and lit, the banks the storm throws across the pass, the wands that say
where the road went, and the flame a gust eats in the lantern. python -B climb.py [folder] packs assets/world/climb.png, _lit.png and .json.
The game lays them: scripts/features/climb/."""
import os
import re
import sys
from places_matter import *
from places_snow_road import capped, drift

S, GREY = 'stone', 'ash'
G = 58


def bowl(n, lit):
    """Beaten out of one sheet, by somebody who meant it to be there after them."""
    yy, xx = np.mgrid[0:n.h, 0:n.w]
    y = G - 38
    m = ellipse(n.h, n.w, 26, y, 12, 9) & (yy >= y)
    n.fill(m, 'blackiron', np.select([xx < 19, xx < 27, xx < 33], [4, 3, 2], 1))
    n.fill(m & (yy >= y + 7), 'blackiron', 1)
    for x in (18, 26, 34):                                    # rivets
        n.dot(x, y + 3, C('blackiron', 5))
    n.rect(13, y - 1, 39, y, C('blackiron', 4)); n.rect(14, y - 1, 30, y - 1, C('blackiron', 5)); n.rect(36, y - 1, 39, y, C('blackiron', 2))
    n.rect(17, y + 9, 20, y + 10, C('blackiron', 2)); n.rect(32, y + 9, 35, y + 10, C('blackiron', 1))
    if lit:
        coals = ellipse(n.h, n.w, 26, y - 1, 10, 3) & (yy < y - 1)
        n.fill(coals, 'ember', np.where((xx * 7 + yy * 5) % 9 < 4, 3, 2))
        n.glow = np.where(coals, n.c, n.glow)
        n.dot(20, y - 3, C('flame', 2)); n.dot(27, y - 3, C('flame', 1)); n.dot(31, y - 3, C('flame', 2))
    else:
        cap = ellipse(n.h, n.w, 25, y - 1, 11, 5) & (yy < y)
        n.fill(cap, 'snow', np.where(xx < 27, 5, np.where(xx < 33, 4, 3)))


def cairn(lit):
    """Dry stone, no mortar, fifty winters. She put the big ones at the bottom, and then the bigger ones."""
    c, yy, xx = canvas(54, 64)
    stones = ((5, G, 15, 9, S), (31, G, 15, 9, GREY), (17, G + 1, 17, 10, S), (8, G - 8, 15, 8, GREY), (29, G - 8, 13, 8, S), (20, G - 9, 12, 7, GREY),
              (10, G - 15, 13, 7, S), (28, G - 15, 12, 7, GREY), (20, G - 16, 11, 6, S), (13, G - 21, 14, 7, GREY), (25, G - 21, 13, 7, S))
    for k, (x, y, w, h, ramp) in enumerate(stones):
        q = Cel(c.w, c.h)
        rock(q, x, y, w, h, k * 5 + 2, ramp, 3)
        if k in ((0, 1) if lit else (0, 1, 3, 4, 6, 9)):
            capped(q, q.a, 3, k, .42)
        ink(q); c.put(q, 0, 0)
    lay(c, lambda n: bowl(n, lit))
    if not lit:
        drift(c, 2, 24, G, 5)
        for x, tall in ((15, 3), (22, 5), (29, 2), (36, 4)):  # what ran down the iron and thought better of it
            c.rect(x, G - 37, x, G - 37 + tall, C('ice', 5)); c.dot(x, G - 37 + tall, C('ice', 4))
    c.c[G + 1:] = -1
    if not lit:
        c.glow[:] = -1
    return stand(c, 26, [2, 1], soil='snow')


RULES = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'scripts', 'state', 'climb.gd')


def lines():
    """The banks as the rules lay them (Climb.BANKS): each its corners, in cells."""
    text = re.search(r'BANKS: Array\[Array\] = \[(.*?)\n\]', open(RULES, encoding='utf-8').read(), re.S).group(1)
    return [[(int(x), int(y)) for x, y in re.findall(r'Vector2i\((\d+), (\d+)\)', line)] for line in text.strip().split('\n')]


UP = 42                                                       # how high over the first row of its cells a bank's picture goes


def bank(corners, seed):
    """What the wind had in its hands when it got tired: steep under the lip, long behind. One picture for the whole of it, laid by the
    column: `cell` is the cell its left edge and its row 0, less UP, stand on."""
    x0, x1, y0, y1 = corners[0][0], corners[-1][0], min(y for _, y in corners), max(y for _, y in corners)
    wide, high = (x1 - x0 + 1) * 16, (y1 - y0 + 1) * 16
    c = Cel(wide + 2, high + UP + 12)
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    x = np.arange(c.w)
    cells = [int(np.interp(i, [a for a, _ in corners], [b for _, b in corners]) + .5) for i in range(x0, x1 + 1)]
    line = np.interp(x, [(i + .5) * 16 for i in range(len(cells))], [(row - y0) * 16 + UP + 15 for row in cells])
    line = np.convolve(np.pad(line, 14, 'edge'), np.ones(29) / 29, 'valid')
    n = noise(8, c.w, 21, seed, 9)[3]; fine = noise(8, c.w, 7, seed + 5, 9)[3]
    ends = np.clip(np.minimum(x - 1, c.w - 2 - x) / 26, 0, 1) ** .55
    foot = np.round(line + 1 + 3 * (fine - .5))
    tall = (19 + 11 * n + 3 * fine) * ends
    top = np.round(foot - tall)
    d, up = yy - top[None, :], foot[None, :] - yy
    m = (d >= 0) & (up >= 0) & (tall[None, :] > 2)
    lip = np.round(5 + 4 * n + 2 * fine)[None, :]             # the crest, curling over what it has hollowed out
    hollow = lip + np.round(3 + 4 * fine)[None, :]
    c.fill(m, 'snow', 2)                                      # a wall in its own shade: chest high, and it has to be read as one
    c.fill(m & (up <= np.round(4 + 5 * n)[None, :]), 'snow', 3)
    c.fill(m & (d <= lip), 'snow', 4); c.fill(m & (d <= 2), 'snow', 5)
    c.fill(m & (d > lip) & (d <= hollow), 'snow', 1)
    c.fill(m & (d > lip) & (d <= lip + 1) & ((xx + yy) % 9 > 1), 'snow', 0)
    ribs = (np.round(yy * 2 + 3 * np.sin(xx / 9 + seed) + xx * .32) % 13 < 3) & (d > hollow + 1) & (up > 1)
    c.fill(m & ribs & (up > 6), 'snow', 3); c.fill(m & ribs & (up <= 6), 'snow', 4)
    c.fill(m & (up == 0) & ((xx * 5 + seed) % 11 > 2), 'snow', 1)
    c.fill(m & (up <= 1) & (fine[None, :] > .55), 'snow', 4)  # and where it runs out over the road
    for k in range(c.w // 23):
        a, wide_ = int(9 + k * 23 + 13 * fine[(k * 23) % c.w]), 5 + k % 4 * 2
        if a + wide_ < c.w - 12:
            y = int(foot[a]) + 2 + k % 3
            c.rect(a, y, a + wide_, y, C('snow', 4)); c.rect(a + 2, y + 1, a + wide_ + 3, y + 1, C('snow', 3))
    c.c[:, 0] = c.c[:, -1] = -1
    return c, dict(foot=[0, UP], cell=[x0, y0])


RAG = ['aab.........', 'aaabbb..bb..', '.abbbbaabbb.', '..bbccbbbbbb', '....c..ccbb.', '..........c.']
RAG_UP = ['....b.', '...ab.', '..aab.', '..abbb', '.aabbc', '.abbc.', 'aabbc.', 'abbb..', 'aabbb.', '.abbbc', '.aabbc', '..abc.', '.aabc.', '.abbc.']


def wand(way):
    """Cut to a man's height the first winter. They have been cutting longer ones since. Its rag flies the `way` the road goes from there
    (-1 west, 1 east, 0 on up the pass): whoever is lost reads it as an arrow, so it is one."""
    c, yy, xx = canvas(34, 46)
    g = 41
    x, top = (22 if way < 0 else 11), (13 if way else 18)
    tip = x + (way or .5) * 2
    lay(c, lambda n: rod(n, [(x, g), (tip, top)], .9, 'umber', 3))
    rag, tip = Cel(c.w, c.h), int(tip)
    rows = RAG_UP if way == 0 else RAG if way > 0 else [row[::-1] for row in RAG]
    at = (tip - 2, top - 13) if way == 0 else (tip + 1 if way > 0 else tip - 12, top)
    rag.map(at[0], at[1], rows, key(red='.cba'))
    ink(rag); c.put(rag, 0, 0)
    if way:
        c.rect(tip - 1, top - 2, tip + 1, top - 2, C('snow', 5)); c.rect(tip - 1, top - 1, tip, top - 1, C('snow', 4))
    drift(c, x - 5, x + 6, g, 3)
    c.c[g + 1:] = -1
    box = [tip - 3, top - 14, 8, 14] if way == 0 else [tip + 1 if way > 0 else tip - 13, top - 1, 13, 9]
    return stand(c, x, [1, 1], soil='snow', sway=[box], **({'rooted': True} if way == 0 else {}))


# The flame in the lantern, whole to all but gone, three frames of each: it stands higher than its glass while it is strong.
FLAMES = {
    4: (['...r...', '...o...', '..oyo..', '..oyo..', '.oywyo.', '.oywyo.', '.rywyr.', '..ryr..'], ['....r..', '...o...', '..oyo..', '.ooyo..', '.oywyo.', '.oywyo.', '.rywyr.', '..ryr..'], ['..r....', '..o....', '..oyo..', '..oyoo.', '.oywyo.', '.oywyo.', '.rywyr.', '..ryr..']),
    3: (['.......', '.......', '...r...', '...o...', '..oyo..', '..ywy..', '..ywy..', '...r...'], ['.......', '.......', '....r..', '...o...', '..oyo..', '..ywy..', '..ywy..', '...r...'], ['.......', '.......', '..r....', '...o...', '..oyo..', '..ywy..', '..ywy..', '...r...']),
    2: (['.......', '.......', '.......', '.......', '...r...', '...y...', '..oyo..', '...r...'], ['.......', '.......', '.......', '.......', '....r..', '...y...', '..oyo..', '...r...'], ['.......', '.......', '.......', '.......', '..r....', '...y...', '..oyo..', '...r...']),
    1: (['.......', '.......', '.......', '.......', '.......', '.......', '...o...', '...r...'], ['.......', '.......', '.......', '.......', '.......', '...r...', '...o...', '...r...'], ['.......', '.......', '.......', '.......', '.......', '.......', '...r...', '...r...']),
}


def flame(rows):
    c = Cel(9, 10)
    c.map(1, 1, rows, {'w': C('flame', 4), 'y': C('flame', 3), 'o': C('flame', 2), 'r': C('flame', 1)})
    return c


def pieces():
    out = {'cairn': cairn(False), 'cairn_lit': cairn(True), 'wand': wand(1), 'wand_west': wand(-1), 'wand_up': wand(0)}
    for i, corners in enumerate(lines()):
        out['bank_%d' % i] = bank(corners, 3 + i * 8)
    for size, frames in FLAMES.items():
        out['flame_%d' % size] = [flame(rows) for rows in frames], dict(foot=[4, 8])
    return out


if __name__ == '__main__':
    out = pieces()
    print(len(out), 'pieces')
    pack('climb', out, sys.argv[1] if len(sys.argv) > 1 else WORLD, 1024)
