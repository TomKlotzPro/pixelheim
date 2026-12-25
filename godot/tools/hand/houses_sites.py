"""The frames going up on the town's empty plots, and Sela's neighbours' long house again (the other frames are in
ruins.py, whose `raised` builds them all): each the size of the home it becomes, its door where that home's will be.
Run it: it packs them as `houses_sites`."""
from ruins import *

BOUGH_KEY = {'a': C('pine', 4), 'b': C('pine', 3), 'c': C('pine', 1), 'r': C('red', 2), 'R': C('flame', 2), 't': C('timber', 3)}
PAIL_KEY = {'h': C('stone', 1), 'w': C('plaster', 5), 'a': C('timber', 4), 'b': C('timber', 3), 'c': C('timber', 1)}
HORSE_KEY = {'a': C('pale', 4), 'b': C('pale', 2), 'c': C('pale', 1)}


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
    c.map(40, ridge - 17, BOUGH, BOUGH_KEY)
    standing(c, ladder, 62, p.y, eave - 20)
    standing(c, planks, 78, p.y, 26, 4)
    standing(c, Cel.map, 30, p.y - 6, PAIL, PAIL_KEY)
    close(c, p)
    return c, p.facts([mid - 9, eave + 4, mid + 8, p.y], sway=[[40, ridge - 17, 11, 15]])


def raised_4x6():
    """The barn: tall, narrow, and its sailcloth keeps the hay dry."""
    c, p, mid, eave, ridge = raised(4, 6, 2, 621)
    yy, xx = grid_of(c)
    for z in range(ridge + 6, eave, 6):
        pale(c, p.x0 - 2, z, p.x1 + 2, z, 2)
    tarp(c, 12, 50, ridge + 1, eave - 22, 625, 'plaster')
    c.map(56, ridge - 17, BOUGH, BOUGH_KEY)
    standing(c, ladder, 60, p.y, ridge + 30)
    standing(c, planks, 13, p.y, 20, 5)
    close(c, p)
    return c, p.facts([mid - 9, eave + 4, mid + 8, p.y], sway=[[12, ridge + 1, 39, eave - ridge - 14], [56, ridge - 17, 11, 15]])


def raised_9x5():
    """The long house by the west lane, its near end under tiles first: that is where the beds go."""
    c, p, mid, eave, ridge = raised(9, 5, 4, 631)
    yy, xx = grid_of(c)
    for z in range(ridge + 6, eave, 6):
        pale(c, p.x0 - 2, z, 74, z, 2)
    first = (xx >= p.x0 - 4) & (xx < 64 - ((eave - yy) // 6) * 9) & (yy > eave - 23) & (yy <= eave)
    tiled(c, first, yy - eave + 120, xx, 5.0 - (xx - 10) / 70, 633, 'tile', .8)
    tarp(c, 112, 158, ridge + 1, eave - 9, 635)
    c.map(88, ridge - 17, BOUGH, BOUGH_KEY)
    standing(c, ladder, 64, p.y, eave - 22)
    standing(c, Cel.map, 112, p.y - 6, HORSE, HORSE_KEY)
    standing(c, planks, 106, p.y - 8, 30, 2); standing(c, planks, 14, p.y, 34, 4)
    close(c, p)
    return c, p.facts([mid - 9, eave + 4, mid + 8, p.y], sway=[[112, ridge + 1, 47, eave - ridge - 3], [88, ridge - 17, 11, 15]])


if __name__ == '__main__':
    pack('houses_sites', {f.__name__: f() for f in (raised_6x4, raised_4x6, raised_9x5)})
