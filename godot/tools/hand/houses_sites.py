"""The frames going up on the town's empty plots, and Sela's neighbours' long house again (the other frames are in
ruins.py, whose `raised` builds them all): each the size of the home it becomes, its door where that home's will be.
Run it: it packs them as `houses_sites`."""
from ruins import *


def raised_6x4():
    """A cottage: two bundles of straw are up already, laid on the first laths."""
    c, p, mid, eave, ridge = raised(6, 4, 2, 611)
    yy, xx = grid_of(c)
    for z in range(ridge + 5, eave, 5):
        pale(c, 58, z, p.x1 + 2, z, 2)
    n = noise(c.h, c.w, 5, 612, 3)
    for k, x in enumerate((66, 84)):  # each bundle combed down, cut square at its foot
        m = (np.abs(xx - x - 8) <= 9) & (yy > eave - 15 - 3 * k) & (yy <= eave + 3)
        c.fill(m, 'thatch', 3 + (n > .55) - (xx - x > 14) - (yy > eave + 1) - (yy < eave - 13))
        c.rect(x, eave - 7, x + 16, eave - 7, C('timber', 2))
    standing(c, Cel.map, 40, ridge - 17, BOUGH, GREEN)
    ladder(c, 62, p.y, eave - 20)
    standing(c, planks, 78, p.y, 26, 4)
    standing(c, Cel.map, 30, p.y - 6, PAIL, WATER)
    lamp = lantern(c, 40, eave + 6, left=True)
    close(c, p)
    return c, p.facts([mid - 9, eave + 4, mid + 8, p.y], lamp=lamp, sway=[[40, ridge - 17, 11, 15]])


def raised_4x6():
    """The barn: tall, narrow, and its sailcloth keeps the hay dry."""
    c, p, mid, eave, ridge = raised(4, 6, 2, 621)
    yy, xx = grid_of(c)
    for z in range(ridge + 6, eave, 6):
        pale(c, p.x0 - 2, z, p.x1 + 2, z, 2)
    standing(c, tarp, 12, 50, ridge + 1, eave - 22, 'plaster')
    standing(c, Cel.map, 56, ridge - 17, BOUGH, GREEN)
    ladder(c, 60, p.y, ridge + 30)
    standing(c, planks, 13, p.y, 20, 5)
    lamp = lantern(c, 40, eave + 6, left=True)
    close(c, p)
    return c, p.facts([mid - 9, eave + 4, mid + 8, p.y], lamp=lamp, sway=[[12, ridge + 1, 42, eave - ridge - 17], [56, ridge - 17, 11, 15]])


def raised_9x5():
    """The long house by the west lane, its near end under tiles first: that is where the beds go."""
    c, p, mid, eave, ridge = raised(9, 5, 4, 631)
    yy, xx = grid_of(c)
    for z in range(ridge + 6, eave, 6):
        pale(c, p.x0 - 2, z, 74, z, 2)
    first = (xx >= p.x0 - 4) & (xx < 64 - ((eave - yy) // 6) * 9) & (yy > eave - 23) & (yy <= eave)
    tiled(c, first, yy - eave + 120, xx, 5.0 - (xx - 10) / 70, 633, 'tile', .8)
    standing(c, tarp, 112, 158, ridge + 1, eave - 16)
    standing(c, Cel.map, 88, ridge - 17, BOUGH, GREEN)
    ladder(c, 64, p.y, eave - 22)
    standing(c, Cel.map, 112, p.y - 6, HORSE, WOOD)
    standing(c, planks, 106, p.y - 8, 30, 2); standing(c, planks, 14, p.y, 34, 4)
    lamp = lantern(c, 96, eave + 6)
    close(c, p)
    return c, p.facts([mid - 9, eave + 4, mid + 8, p.y], lamp=lamp, sway=[[112, ridge + 1, 50, eave - ridge - 11], [88, ridge - 17, 11, 15]])


CHALK = '''
.....w.w......
....wwww...ww.
...ww.ww.www..
......w.wwww..
..w...w.wwww..
..w..ww..www..
..w..wwwwww...
.wwwwwwwwwwww.
.w..........w.
..wwwwwwwwww..'''.split()
MALLET = '''
..t..
..t..
..t..
.aab.
aaabb
aabbc
.bbc.'''.split()


def raised_3x3():
    """The fountain on the square, as far as a mason goes without a dragon's scale: the step laid but for its last slabs, the
    basin dug, the next block on the hoist. What it will be stands in chalk on a slate, for whoever asks."""
    c, p = plot(3, 3)
    yy, xx = grid_of(c)
    c.gaps, c.dim, c.flat = (), np.zeros((c.h, c.w), bool), np.zeros((c.h, c.w), bool)
    cx, g = 36, p.y - 23
    ring = lambda y, rx, ry: ((xx - cx) / rx) ** 2 + ((yy - y) / ry) ** 2 <= 1
    n = .6 * noise(c.h, c.w, 9, 641, 5) + .4 * noise(c.h, c.w, 4, 642, 3)
    dug = ring(g, 29 + 3 * (n[g] - .5), 21)
    c.fill(dug, 'earth', tidy(np.where(n > .55, 3, 2), dug, 2))
    turn = np.degrees(np.arctan2((yy - g) / 21, (xx - cx) / 29))
    laid = ~((turn > 8) & (turn < 74))                        # the slabs still to come, before the steps' right
    top, hole = ring(g - 3, 28.5, 20.6) & ~ring(g - 3, 18.5, 12), ring(g - 3, 18.5, 12)
    side = np.any([move(top & laid, 0, k) for k in (1, 2, 3)], axis=0) & ~(top & laid) & (yy > g)
    lit = (xx - cx) / 28.5
    c.fill(side, 'stone', np.where(lit < -.5, 2, 1))
    c.fill(top & laid, 'stone', np.where(lit < .5, 4, 3))
    c.fill(top & laid & ~move(top & laid, 0, 1), 'stone', 5)
    for a in (-162, -128, -96, -62, -28, 98, 128, 156):       # their joints
        k = np.radians(a)
        c.line(cx + 19 * np.cos(k), g - 3 + 12.4 * np.sin(k), cx + 28 * np.cos(k), g - 3 + 20.2 * np.sin(k), C('stone', 2))
    c.fill(hole, 'earth', np.where(yy < g - 10, 0, np.where(n > .5, 1, 0)))
    c.fill(hole & (move(~hole, 0, -1) | move(~hole, 0, -2)), 'earth', 3)
    c.outline()
    # what stands on it: the stones to come, the hoist, the pail, the slate
    def blocks(one):
        for x, y in ((8, 85), (20, 85), (14, 79)):
            one.rect(x, y - 5, x + 10, y, C('stone', 3)); one.rect(x, y - 5, x + 10, y - 4, C('stone', 5)); one.rect(x, y, x + 10, y, C('stone', 1)); one.rect(x + 10, y - 4, x + 10, y, C('stone', 2)); one.rect(x, y - 3, x, y - 1, C('stone', 4))
        one.map(17, 67, MALLET, {'a': C('pale', 4), 'b': C('pale', 2), 'c': C('pale', 1), 't': C('timber', 4)})
    def poles(one):
        pale(one, 38, 12, 54, 53, 3, True)
        pale(one, 32, 12, 15, 57, 3)
        pale(one, 35, 10, 41, 70, 3)
        for y in (14, 16, 18):
            one.rect(31, y, 41, y, C('thatch', 3 + (y == 16)))
    def hung(one):
        one.rect(35, 20, 35, 37, C('thatch', 4)); one.rect(36, 20, 36, 37, C('thatch', 2))
        one.line(35, 37, 29, 42, C('thatch', 3)); one.line(36, 37, 43, 42, C('thatch', 2))
        one.rect(28, 42, 44, 49, C('stone', 3)); one.rect(28, 42, 44, 43, C('stone', 5)); one.rect(28, 49, 44, 49, C('stone', 1)); one.rect(44, 44, 44, 49, C('stone', 2))
        one.rect(31, 42, 32, 49, C('thatch', 3)); one.rect(40, 42, 41, 49, C('thatch', 2))
    def slate(one):
        one.rect(44, 71, 62, 85, C('timber', 3)); one.rect(44, 71, 62, 71, C('timber', 5)); one.rect(44, 71, 44, 85, C('timber', 4)); one.rect(62, 72, 62, 85, C('timber', 1))
        one.rect(46, 73, 60, 83, C('slate', 1)); one.rect(46, 73, 60, 73, C('slate', 0))
        one.map(46, 74, CHALK, {'w': C('plaster', 4)})
    standing(c, poles); standing(c, hung); standing(c, blocks); standing(c, slate)
    standing(c, Cel.map, 34, 79, PAIL, WATER)
    return c, p.facts()


if __name__ == '__main__':
    pack('houses_sites', {f.__name__: f() for f in (raised_6x4, raised_4x6, raised_9x5, raised_3x3)})
