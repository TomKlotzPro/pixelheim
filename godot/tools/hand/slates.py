"""What a place is short of, chalked on the slate by its counter, and Old Pike's honey stand (needs numpy and Pillow; run it to
draw assets/world/slates.png again).

`stand` is the slate on its two legs, blank: the world lays two of the `chalk_<thing>` on it, at its `chalks`, and `rubbed`
over one that is seen to for today. `tag_<thing>` is the same picture on a small slate of its own, for the counter's list and
the map's page.
"""
from things_shapes import *

WIDE, HIGH = 11, 9
# Each thing as one draws it in chalk: w the stroke, g a lighter one.
CHALK = {
    'trade_cheese': ['.......www.', '....www..ww', '.www......w', 'wwwwwwwwwww', 'w.........w', 'w.ww....w.w', 'w.ww..w...w', 'w.........w', 'wwwwwwwwwww'],
    'trade_wool': ['...wwwww...', '..w.g...w..', '.w.g.www.w.', '.wg.w...ww.', '.w.w.ggg.w.', '.ww.g...ww.', '..w.g.gg.w.', '...wwwww..w', '........ww.'],
    'trade_herring': ['.w.w...w.w.', '.www...www.', '..w.....w..', '.wwwwwwwww.', 'wgggggggggw', 'w.........w', 'wgggggggggw', 'w.........w', '.wwwwwwwww.'],
    'trade_lemons': ['......ww...', '.....w.....', '...wwwww...', '..w.....w..', 'ww..g....ww', 'w..g......w', 'ww.......ww', '..w.....w..', '...wwwww...'],
    'trade_oil': ['.....w.....', '....w.w....', '....www....', '.....g.....', '..wwwww..ww', '.w.....ww..', 'w.......w..', 'w......w...', '.wwwwww....'],
    'trade_honey': ['..wwwwwww..', '..w.w.w.w..', '...wwwww...', '..w.....w..', '.w.......w.', '.w.ggggg.w.', '.w.ggggg.w.', '.w.......w.', '..wwwwwww..'],
    'trade_cider': ['..ww.ww....', '.w..w..w...', '.wwwwwww...', '.w.....www.', '.w.g.g.w..w', '.w.g.g.w..w', '.w.g.g.www.', '.w.....w...', '.wwwwwww...'],
    'trade_furs': ['ww.......ww', 'w.wwwwwww.w', '.w.......w.', '..w.g.g.w..', '..w..g..w..', '..w.g.g.w..', '.w.......w.', 'w.www.www.w', 'ww...w...ww'],
    'sea_glass': ['...wwwww...', '.ww.....w..', 'w...gg...w.', 'w..g......w', 'w.g.......w', 'w........w.', '.w.....gw..', '..w...gw...', '...wwww....'],
    'marsh_reed': ['..w.....w..', '..w....www.', '.www...www.', '.www...www.', '.www....w..', '..w..g..w..', '..w.g...w..', '..wg....w..', '..w.....w..'],
    'fresh_fish': ['...........', '...wwww...w', '.ww....w.ww', 'w.w..g..w.w', 'w....g....w', '.w...g..w.w', '..ww...w.ww', '...www....w', '...........'],
    'ember_shard': ['.g...w...g.', '....w.w....', '..g.w.w.g..', '...w...w...', '...w.g.w...', '..w..g..w..', '..w..g..w..', '...w...w...', '....www....'],
    'deep_root': ['..w..w..w..', '...w.w.w...', '...wwwww...', '..w.....w..', '..wgg...w..', '...w...w...', '...w.g.w...', '....w.w....', '.....w.....'],
    'forest_herb': ['.....w.....', '....www....', '.ww..w..ww.', '.www.w.www.', '...wwwww...', '.ww..w..ww.', '.www.w.www.', '...wwwww...', '.....w.....'],
}
INKS = {'w': C('plaster', 5), 'g': C('slate', 4)}
NIGHT, DUST = C('tar', 1), C('tar', 2)


def chalk(name):
    assert len(CHALK[name]) == HIGH and all(len(r) == WIDE for r in CHALK[name]), name
    cel = Cel(WIDE + 2, HIGH + 2)
    cel.map(1, 1, CHALK[name], INKS)
    return cel


def slate(c, x0, y0, x1, y1):
    """A slate in its frame of wood, and the grey of whatever was rubbed out before."""
    c.rect(x0, y0, x1, y1, C('oak', 3))
    c.rect(x0, y0, x1, y0, C('oak', 4)); c.rect(x0, y0, x0, y1, C('oak', 4))
    c.rect(x0, y1, x1, y1, C('oak', 2)); c.rect(x1, y0 + 1, x1, y1, C('oak', 2))
    c.rect(x0 + 1, y0 + 1, x1 - 1, y1 - 1, NIGHT)
    for x, y in ((x0 + 1, y1 - 1), (x1 - 3, y0 + 1)):
        c.rect(x, y, x + 2, y, DUST)


def stand():
    c = Cel(25, 38)
    for x, way in ((4, -1), (18, 1)):  # its legs, a little apart
        c.rect(x, 28, x + 1, 31, C('oak', 2)); c.rect(x + (way > 0), 31, x + 1 + (way > 0), 35, C('oak', 2))
        c.rect(x, 28, x, 31, C('oak', 3))
    c.rect(6, 31, 17, 31, C('oak', 1))
    slate(c, 3, 4, 19, 28)
    c.rect(5, 16, 17, 16, DUST)
    c.rect(9, 2, 13, 3, C('oak', 3)); c.rect(9, 2, 13, 2, C('oak', 4))  # one carries it by this
    c.line(21, 9, 21, 17, C('linen', 3)); c.rect(20, 18, 21, 20, C('plaster', 5)); c.dot(21, 20, C('plaster', 3)); c.dot(20, 8, C('oak', 1))  # the chalk, on its string
    c.outline()
    return c, {'foot': [12, 35], 'chalks': [[4, 5], [4, 16]]}


def rubbed():
    """A sleeve went over it."""
    c = Cel(WIDE + 2, HIGH + 2)
    c.map(1, 1, ['..gggg.....', '.gg...gggg.', '...ggg...gg', '.gggg..gg..', '...ggggg...', '.gg....gggg', '..ggggg..g.', '.....ggg...', '..ggg......'], {'g': DUST})
    return c, {'foot': [6, 10]}


def tag(name):
    c = Cel(WIDE + 8, HIGH + 8)
    slate(c, 2, 2, WIDE + 5, HIGH + 5)
    c.map(4, 4, CHALK[name], INKS)
    c.outline()
    return c, {'foot': [9, 15]}


def honey_stand():
    """A plank on two stumps, three jars and a comb on it, a cloth that was a sail."""
    c = Cel(44, 35)
    for x in (4, 33):
        c.rect(x, 18, x + 6, 31, C('bog', 2)); c.rect(x, 18, x + 1, 31, C('bog', 3)); c.rect(x + 5, 18, x + 6, 31, C('bog', 1))
        c.rect(x + 2, 22, x + 3, 27, C('bog', 1)); c.rect(x - 1, 31, x + 7, 31, C('bog', 1))
    c.rect(11, 20, 32, 29, C('oak', 0))
    cloth = poly(35, 44, [(7, 18), (36, 18), (35, 26), (31, 24.4), (27, 27), (22, 25), (17, 27.4), (12, 24.6), (8, 26.6)])
    c.fill(cloth, 'canvas', 4)
    for x0, x1 in ((12, 11), (17, 18), (22, 22), (27, 26), (31, 32)):
        c.line(x0, 19, x1, 25, C('canvas', 3))
    for x in (9, 15, 20, 25, 30):
        c.rect(x, 21, x + 1, 22, C('amber', 2))
    c.rect(2, 15, 41, 17, C('drift', 3)); c.rect(2, 15, 41, 15, C('drift', 4)); c.rect(2, 17, 41, 17, C('drift', 2)); c.rect(2, 18, 41, 18, C('drift', 1))
    jar = ['.wwwww.', 'wwwwwvv', '.rrrrr.', '.5444r.', '5544433', '5z44433', '5z44433', '5444433', '.44333.']
    k = key(amber='...345', plaster='...vwz', ember='..r')
    c.map(5, 6, jar, k); c.map(14, 6, jar, k); c.map(9, 2, [], k); c.map(32, 6, jar, k)
    c.map(23, 9, ['.444444.', '45x45x44', '4x45x45x', '4454x443', '.333333.', '..2..2..'], key(amber='..2345', gold='..x'))  # a comb, on its dish
    c.rect(22, 14, 31, 14, C('plaster', 3)); c.rect(23, 14, 27, 14, C('plaster', 4))
    c.outline()
    return c, {'foot': [22, 31]}


if __name__ == '__main__':
    pieces = {'stand': stand(), 'rubbed': rubbed(), 'honey_stand': honey_stand()}
    for thing in CHALK:
        pieces['chalk_' + thing] = (chalk(thing), {'foot': [6, 10]})
        pieces['tag_' + thing] = tag(thing)
    pack('slates', pieces)
