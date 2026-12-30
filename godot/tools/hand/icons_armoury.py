"""The armour stands on Odo's list (icons.py): a helm and a breastplate on their figure of wood."""
from things_shapes import *

STEEL = dict(key(stone='012345', cocoa='abcde', timber='.uvwx', hair='.pqr'))


def small(c):
    c.map(1, 1, [
        '....rq44......',
        '...rq55443....',
        '...q5554332...',
        '...45443322...',
        '...12uwwu21...',
        '....3uwvu2....',
        '..44.5443.32..',
        '.443555443322.',
        '.32.5544332.1.',
        '.wv.4544322.vu',
        '....1111111...',
        '......dc......',
        '..eddddccccb..',
        '...cbbbbbaa...'], STEEL)


def large(c):
    import stands
    cel = stands.outfit(*stands.wardrobe()['iron_armor'], gloves=('timber', 3))
    cel.put(stands.hat('iron_helm'), 0, 0)
    cel.c[cel.c == INK] = -1
    top = np.argwhere(cel.a)[:, 0].min()
    cel.c[top + 21:] = -1                                                     # its legs are the post's
    c.put(cel, -10, 1 - top)
    y = 22
    c.rect(12, y, 15, y + 1, C('cocoa', 2)); c.rect(12, y, 12, y + 1, C('cocoa', 3))
    c.rect(6, y + 2, 21, y + 2, C('cocoa', 4)); c.rect(5, y + 3, 22, y + 4, C('cocoa', 2)); c.rect(5, y + 3, 9, y + 4, C('cocoa', 3)); c.rect(19, y + 3, 22, y + 4, C('cocoa', 1))


SMALL = {'home_stands': small}
LARGE = {'home_stands': large}
