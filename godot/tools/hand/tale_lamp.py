"""What "Ten Past Nine" shows on the red house's second floor (houses_quarter.py's tall_house_red, its left window up there), and the bell at the
end of the widow's very long candle-snuffer. python -B tale_lamp.py packs assets/world/tale_lamp.png and .json; scripts/features/tale_lamp
hangs them. A `foot` here is where the piece is held: the window's own upper left pane, or the bell's ring."""
from kit import *

GLOW, WARM, DEEPER = C('flame', 3), C('flame', 2), C('flame', 1)
K = {'#': C('ink', 0), 'H': C('stone', 5), 'h': C('stone', 4), 'j': C('stone', 2), 'F': C('skin', 4), 'f': C('skin', 3), 's': C('skin', 2), 'e': C('ink', 0),
     'B': C('jet', 2), 'b': C('jet', 1), 'W': C('plaster', 4), 'w': C('plaster', 2), 'g': C('flame', 2), 'G': C('flame', 3), 'o': C('flame', 1),
     'L': C('stone', 5), 'l': C('stone', 3), 'p': C('blue', 2), 'P': C('blue', 3), 'Y': C('gilt', 3), 'y': C('gilt', 2), 'O': C('gilt', 1)}


def watch(down):
    """Both casements pushed out, her candle behind her, and the widow over the sill, her two hands on something nobody can hold steady."""
    c = Cel(29, 19)
    c.rect(9, 2, 19, 15, K['#'])
    c.rect(10, 3, 18, 14, WARM)
    c.rect(10, 3, 18, 6, GLOW)
    for x, lean in ((4, 1), (20, 0)):  # the two leaves, seen edge on
        rows = ['####.', '#PL#.', '#pL##', '#LLL#', '#pPL#', '#ppL#', '#LLL#', '#pPL#', '#ppL#', '#LLL#', '.##L#', '...##']
        c.map(x, 2, [r[::-1] for r in rows] if lean == 0 else rows, K)
    c.map(10, 4 + down, ['...hh....', '..hHHj...', '..HHHHj..', '.HffffHj.', '.hfeffej.', '..fffsj..', '..sffs...'], K)
    c.map(9, 11 + down, ['.bBWWWBBb..', 'bBBwWWBBBb.'], K)
    c.rect(8, 14, 20, 15, K['L'])
    c.rect(8, 16, 20, 16, K['l'])
    c.map(11, 13, ['ff...ff', 'sf...fs'], K)
    return c


WIDOW = '......... ......... .xx.xxx.. xxxxxxxx. xx.xxxxx. ...xxxxxx ...xxxxx. ....xxx.. ..xxxxxx. .xxxxxxxx xxxxxxxxx xxxxxxxxx'.split()
GIRL = '......... ......... ......... ...xxxx.. ..xxxxxx. .xxxxxxxx ..xxxxx.. .xxxxxx.. ..xxxxx.. ...xxx... ..xxxxxx. .xxxxxxxx'.split()
SPOON = {7: 'xxxxxxx..', 8: 'x.xxxxx..', 9: 'xx.xxx...', 10: '.xxxxxxx.'}


def supper(f):
    """That window and the next once the girl has gone up: a shadow in each, over the one table, the small one with a hat on and a spoon."""
    c = Cel(28, 14)
    girl = [SPOON.get(y, row) if f else row for y, row in enumerate(GIRL)]
    for x0, who in ((1, WIDOW), (18, girl)):
        for y in range(12):
            for x in range(9):
                bar = x == 4 or y in (4, 9)
                c.dot(x0 + x, 1 + y, C('ink', 0) if bar else C('umber', 1) if who[y][x] == 'x' else (GLOW if y < 7 else WARM))
    return c


def bell():
    c = Cel(13, 13)
    c.map(2, 2, ['...YO....', '...YO....', '..YYyO...', '..YyyO...', '.YYyyyO..', '.YYyyyO..', 'YYYyyyyO.', 'yOOOOOOOO'], K)
    c.outline()
    return c


def hark():
    """Something over there: three strokes of chalk, as one draws a sound."""
    c = Cel(13, 15)
    for r, tone in ((2, 5), (6, 5), (10, 4)):
        for a in range(-10, 11):
            t = a / 10 * .9
            c.dot(1 + r * np.cos(t), 7 + r * .62 * np.sin(t), C('plaster', tone))
    return c


if __name__ == '__main__':
    pack('tale_lamp', {'watch': ([watch(0), watch(1)], {'foot': [10, 3]}), 'supper': ([supper(0), supper(1)], {'foot': [1, 1]}), 'bell': (bell(), {'foot': [6, 9]}), 'hark': (hark(), {'foot': [1, 7]})})
