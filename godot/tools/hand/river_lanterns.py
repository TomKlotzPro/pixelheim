"""The lanterns the village sets on its river on a festival's evening: paper round a candle, on a chip of wood, three shapes of them, what the
water makes of each, and the handcart that brings them down to the bank. python -B river_lanterns.py [folder] packs assets/world/river_lanterns.png,
_lit.png and .json. The game lays them: scripts/features/river_lanterns/river_lanterns.gd."""
import sys
from things_village import *

O_ = 'oak'
# Paper from its folds to where the candle is: by day, and lit.
PAPER = {ch: (C('pale', day), C(ramp, lit)) for ch, day, ramp, lit in (('b', 2, 'amber', 2), ('c', 3, 'amber', 3), ('d', 4, 'amber', 4), ('e', 4, 'amber', 5), ('f', 5, 'flame', 4))}
PAPER.update(o=C(O_, 1), O=C(O_, 3), t=C(O_, 4), u=C(O_, 2))
SHAPES = {
    'drum': ['.ooooo.',
             'bcdddcb',
             'cdeeedc',
             'cdeeedc',
             'cdefedc',
             'bdefedb',
             'bcdddcb',
             '.ooooo.'],
    'box': ['OoooooO',
            'ocdddco',
            'ocdeddo',
            'odeeedo',
            'odefedo',
            'ocefeco',
            'OoooooO'],
    'petals': ['c..d..c',
               'cc.d.cc',
               'ccdedcc',
               'cdeeedc',
               'bdefedb',
               '.cefec.',
               '..ccc..'],
}
LIT = 'bcdef'


def flickers(rows, frame):
    """Its candle leans: the brightest of it a pixel aside, or lower."""
    if frame == 0:
        return rows
    out = [r.replace('f', 'e') for r in rows]
    y = max(j for j, r in enumerate(rows) if 'f' in r) - (frame == 1)
    x = rows[y].index('f') if 'f' in rows[y] else len(rows[y]) // 2
    x += 1 if frame == 1 else -1
    if out[y][x] in LIT:
        out[y] = out[y][:x] + 'f' + out[y][x + 1:]
    return out


def afloat(rows, frame):
    c = Cel(15, 16)
    top = 12 - len(rows)
    c.map(4, top, flickers(rows, frame), PAPER)
    c.map(3, 12, ['ttttttttt', '.uuuuuuu.'], PAPER)
    ink(c)
    return c


def below(wide, frame):
    """What the water makes of it: bars of its light, each a little aside from the last, narrower and dimmer as they come nearer."""
    c = Cel(17, 22)
    sway = (0, 1, 0, -1)
    bars = ((1, wide, 4), (2, wide, 4), (3, wide - 1, 3), (5, wide - 1, 3), (6, wide - 3, 3), (8, wide - 2, 3), (10, wide - 3, 2), (12, wide - 4, 2), (15, wide - 5, 2), (18, wide - 6, 1))
    for k, (y, long, tone) in enumerate(bars):
        aside = 0 if k == 0 else sway[(k + frame) % 4]
        long = max(long - ((k + frame) % 3 == 0 and k > 2), 1)
        x = 8 - long // 2 + aside
        y += (k > 6 and frame % 2)
        c.rect(x, y, x + long - 1, y, C('amber', tone))
        if long > 3 and tone > 2:
            c.dot(x, y, C('amber', tone - 1)); c.dot(x + long - 1, y, C('amber', tone - 1))
    return c


def handcart_of():
    """The village's handcart, with this evening's lanterns in it. Its lamp is the one they are lit from."""
    c, yy, xx = canvas(52, 44)
    g = 38
    lay(c, rod, [(35, 28), (38, 10)], .8, O, 4)
    lay(c, lambda n: n.map(33, 9, ['OttttO'], PAPER))
    for name, x, y in (('drum', 5, 13), ('petals', 22, 12), ('box', 13, 11), ('drum', 27, 17), ('petals', 9, 18), ('box', 19, 19)):
        lay(c, lambda n: n.map(x, y, SHAPES[name], PAPER))
    glow = c.glow.copy()
    level(c, 7, 26, 35, 28, 4, 3); level(c, 7, 29, 35, 30, 3, 5)
    for x in (7, 33):
        upright(c, x, 23, x + 2, 31, 4 - x // 20); nail(c, x + 1, 26)
    for i, t in enumerate((4, 2)):
        c.line(35, 28 + i, 44, 25 + i, C(O, t))
    c.rect(43, 24, 45, 24, C(O, 5)); c.rect(37, 30, 38, g, C(O, 2)); c.rect(37, 30, 37, g, C(O, 4))
    wheel(c, 19, 32, 6.2, 4)
    ink(c)
    c.glow = np.where(np.isin(c.c // 8, [RAMP['pale']]), glow, -1)
    return done(c, 25, lamp=[20, 20])


def pieces():
    out = {'handcart': handcart_of()}
    for name, rows in SHAPES.items():
        cels, facts = done([afloat(rows, f) for f in range(3)], 7)
        out[name] = (cels, dict(facts, foot=[facts['foot'][0], facts['foot'][1] - 1]))
    out['wet'] = ([below(7, f) for f in range(4)], dict(foot=[8, 1]))
    return out


if __name__ == '__main__':
    pack('river_lanterns', pieces(), sys.argv[1] if len(sys.argv) > 1 else WORLD)
