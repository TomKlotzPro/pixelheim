"""The climb to the Frostgate: Liane's cairns with their bowls, cold and lit, the banks the storm throws across the pass, the wands that say
where the road went, and the flame a gust eats in the lantern. python -B climb.py [folder] packs assets/world/climb.png, _lit.png and .json.
The game lays them: scripts/features/climb/."""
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


def bank(seed, wide=46, tall=17, end=0):
    """What the wind had in its hands when it got tired: steep under the lip, long behind."""
    c = Cel(wide + 6, tall + 9)
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    foot = c.h - 3
    v = (xx - 3) / wide
    n = noise(c.h, c.w, 9, seed, 40)[0]
    arch = np.clip(1 - np.abs(v * 2 - 1) ** 3.2, 0, 1)
    if end:
        arch = np.clip(np.where(end > 0, 1 - v, v) * 1.25, 0, 1) ** .7 * (arch > 0)
    top = np.round(foot - tall * arch * (.8 + .32 * n[None, :]))
    m = (yy >= top) & (yy <= foot) & (arch > .06)
    d = yy - top
    lip = 3 + np.round(2 * n[None, :])
    c.fill(m, 'snow', np.select([d <= 1, d <= lip + 2, d <= lip + 5, d <= lip + 8], [5, 4, 2, 3], 4))
    c.fill(m & (d > lip + 2) & (d <= lip + 4) & ((xx + yy) % 5 > 1), 'ice', 3)   # the blue under the lip
    ribs = m & (d > lip + 8) & ((yy * 2 + np.round(5 * np.sin(xx / 6 + seed))) % 7 == 0)
    c.fill(ribs, 'snow', 3)
    c.fill(m & (yy == foot), 'snow', 3)
    return c, dict(foot=[c.w // 2, foot])


def wand():
    """Cut to a man's height the first winter. They have been cutting longer ones since."""
    c, yy, xx = canvas(30, 40)
    g = 35
    lay(c, lambda n: rod(n, [(9, g), (11, 7)], .9, 'umber', 3))
    rag = Cel(c.w, c.h)
    rag.map(12, 7, ['aab.........', 'aaabbb..bb..', '.abbbbaabbb.', '..bbccbbbbbb', '....c..ccbb.', '..........c.'], key(wine='.cba'))
    ink(rag); c.put(rag, 0, 0)
    c.rect(10, 5, 12, 5, C('snow', 5)); c.rect(10, 6, 11, 6, C('snow', 4))
    drift(c, 4, 15, g, 3)
    c.c[g + 1:] = -1
    return stand(c, 9, [1, 1], soil='snow', sway=[[12, 6, 14, 9]])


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
    out = {'cairn': cairn(False), 'cairn_lit': cairn(True), 'wand': wand()}
    for i, seed in enumerate((3, 11, 23, 41)):
        out['bank_%d' % i] = bank(seed)
    out['bank_west'], out['bank_east'] = bank(7, 34, 12, -1), bank(9, 34, 12, 1)
    for size, frames in FLAMES.items():
        out['flame_%d' % size] = [flame(rows) for rows in frames], dict(foot=[4, 8])
    return out


if __name__ == '__main__':
    out = pieces()
    print(len(out), 'pieces')
    pack('climb', out, sys.argv[1] if len(sys.argv) > 1 else WORLD, 256)
