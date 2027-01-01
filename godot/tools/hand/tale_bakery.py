"""One Night Off (features/tale_bakery/): the ovens as whoever runs them sees them, a whole screen of it, what is baked there, and the sisters'
table in the street.

python -B tale_bakery.py: draws it all again from nothing: assets/world/bakery_night.png (the room, the window's glass left open for the
sky), bakery_bread.png and .json (every loaf at every stage of its crust, the dough, the fires, the smoke), tale_bakery.png and .json (the
table, the goose in the window)."""
import os

from PIL import ImageOps

from furniture import *
from homes import bricks
from indoors_quarter import limed
from rooms import grid_of, plate

# The crust, from the trough to a very dark idea: what each tone of a loaf drawn in 'thatch' is at that stage.
CRUST = [
    [('canvas', 2), ('canvas', 3), ('canvas', 4), ('pallor', 4), ('pallor', 5), ('snow', 5)],
    [('tan', 2), ('pale', 2), ('pale', 3), ('pale', 4), ('pale', 5), ('snow', 5)],
    [('umber', 1), ('amber', 2), ('amber', 2), ('amber', 3), ('gilt', 3), ('gold', 5)],
    [('cocoa', 0), ('russet', 1), ('russet', 2), ('russet', 3), ('russet', 4), ('tan', 3)],
    [('cocoa', 0), ('cocoa', 1), ('cocoa', 2), ('hide', 2), ('cocoa', 3), ('hide', 3)],
    [('ink', 0), ('jet', 0), ('jet', 1), ('jet', 2), ('jet', 3), ('ash', 2)]]
SHAPES = ['round', 'long', 'plait', 'cottage', 'goose']
WIDE, HIGH = 54, 36
MOUTHS = (162, 234, 306)
HALF, SPRING, SILL = 29, 92, 126


def baked(c, stage):
    """The same loaf with another crust."""
    n = Cel(c.w, c.h)
    n.c = c.c.copy()
    for t, to in enumerate(CRUST[stage]):
        n.c[c.c == C('thatch', t)] = C(*to)
    return n


def slash(c, x, y, rows, w):
    """A baker's cut: it opened as it rose, pale within, its lip lit."""
    for j, i in enumerate(rows):
        c.rect(x + i, y + j, x + i + w - 1, y + j, C('thatch', 5)); c.dot(x + i + w, y + j, C('thatch', 1))


def loaf(shape, small=False):
    c = Cel(WIDE, HIGH)
    g, mid = HIGH - 3, WIDE // 2
    b = lambda *a, t=(5, 4, 3, 2): ball(c, *a, 'thatch', t)
    flat = lambda: c.c.__setitem__((slice(g + 1, None), slice(None)), -1)
    if shape == 'round':
        b(mid, g - 8, 20, 13)
        flat(); c.rect(mid - 15, g, mid + 15, g, C('thatch', 1))
        for x in (-10, -1, 8):
            slash(c, mid + x, g - 17 + abs(x + 1) // 3, (2, 1, 1, 0, 0, 0, 1, 1), 2)
    elif shape == 'long':
        b(mid, g - 5, 25, 7)
        flat(); c.rect(mid - 20, g, mid + 20, g, C('thatch', 1))
        for x in range(-19, 18, 8):
            slash(c, mid + x, g - 10, (4, 3, 2, 1, 0), 3)
    elif shape == 'plait':
        yy, xx = grid_of(c)
        for k in range(7):                                                    # a strand over, a strand under, fattest in the middle
            x, up = mid - 15 + k * 5, 3 - abs(k - 3)
            for by, high in ((-1, g - 9 - up * .8), (1, g - 4.5)):
                u, v = (xx - x) * .8 + (yy - high) * .6 * by, (yy - high) * .8 - (xx - x) * .6 * by
                m = (u / 6.4) ** 2 + (v / (4.2 + up * .25)) ** 2 <= 1
                def strand(n):
                    n.fill(m, 'thatch', 3); n.fill(m & (v < -.6), 'thatch', 4); n.fill(m & (v < -2.4) & (u < 1), 'thatch', 5); n.fill(m & (v > 2.2), 'thatch', 2)
                lay(c, strand, line=('thatch', 1))
        flat(); c.rect(mid - 15, g, mid + 15, g, C('thatch', 1))
    elif shape == 'cottage':
        b(mid, g - 6, 18, 10)
        lay(c, lambda n: ball(n, mid, g - 19, 10.5, 7.6, 'thatch', (5, 4, 3, 2)), line=('thatch', 1))
        flat(); c.rect(mid - 13, g, mid + 13, g, C('thatch', 1))
        c.rect(mid - 1, g - 26, mid + 1, g - 25, C('thatch', 1)); c.dot(mid, g - 24, C('thatch', 1))
        for x in (-12, -5, 4, 11):
            slash(c, mid + x, g - 10, (0, 0, 0, 0, 0), 1)
    else:                                                                     # the goose, which had views on its portrait
        ball(c, mid + 4, g - 7, 18, 9, 'thatch', (5, 4, 3, 2))
        tail = poly(c.h, c.w, [(mid + 17, g - 11), (mid + 25, g - 19), (mid + 22, g - 7)])
        c.fill(tail, 'thatch', 3); c.line(mid + 18, g - 12, mid + 24, g - 18, C('thatch', 4))
        for i, (x, y, r) in enumerate([(-11, -11, 5.0), (-13, -15, 4.2), (-14, -19, 3.8), (-13, -22, 3.6)]):
            ball(c, mid + x, g + y, r, r, 'thatch', (4, 4, 3, 2))
        ball(c, mid - 14, g - 26, 5.6, 4.6, 'thatch', (5, 4, 3, 2))
        c.fill(poly(c.h, c.w, [(mid - 18, g - 27), (mid - 25, g - 25), (mid - 18, g - 23)]), 'thatch', 2); c.line(mid - 24, g - 25, mid - 19, g - 25, C('thatch', 1))
        c.dot(mid - 15, g - 27, C('thatch', 0))                               # a currant
        lay(c, lambda n: ball(n, mid + 7, g - 9, 11, 5.4, 'thatch', (5, 4, 3, 2)), line=('thatch', 1))
        for x in (3, 8, 13):
            c.line(mid + x, g - 6, mid + x + 3, g - 9, C('thatch', 1))
        flat(); c.rect(mid - 9, g, mid + 16, g, C('thatch', 1))
    ink(c)
    return c


TINY = {'round': ['..555..', '.54443.', '5444332', '4333322'], 'long': ['.........', '.5455454.', '544444433', '.3333222.'], 'plait': ['.5.5.5.5.', '545454543', '434343432', '.2.2.2.2.'],
        'cottage': ['..544..', '..433..', '.54443.', '5444332', '3333222'], 'goose': ['.54......', '244......', '..4......', '..454445.', '..4444432', '...33322.']}


def tiny(shape):
    """The same on the cooling shelf."""
    c = Cel(13, 9)
    rows_ = TINY[shape]
    c.map((13 - len(rows_[0])) // 2, 8 - len(rows_), rows_, {str(t): C('thatch', t) for t in range(6)})
    ink(c)
    return c


DOUGH = (110, 50)


def dough(rise, pressed=0):
    """The batch on the table: it breathes (`rise` 0 to 4); under two fists it goes flat and wide, and takes a moment about it."""
    c = Cel(*DOUGH)
    mid, g = 55, 45
    rx, ry = (35 + rise * .8, 13 + rise * 3) if not pressed else (46 - pressed * 3, 8 + pressed * 2)
    m = ellipse(c.h, c.w, mid, g - ry * .62, rx, ry)
    ball(c, mid, g - ry * .62, rx, ry, 'pallor', (5, 5, 4, 3))
    yy, xx = grid_of(c)
    c.fill(m & (yy > g - 3), 'pallor', 2)
    c.c[g + 1:] = -1
    if pressed:
        for x in (-17, 17):
            d = ellipse(c.h, c.w, mid + x, g - ry - 1, 10, 5) & m
            c.fill(d, 'pallor', 3); c.fill(d & ~move(d, 0, 1), 'pallor', 2); c.fill(d & ~move(d, 0, -1), 'snow', 5)
            for k in (-5, -1, 3):
                c.rect(mid + x + k, int(g - ry - 2), mid + x + k, int(g - ry), C('pallor', 2))
    else:                                                                     # where it was folded over itself
        fold = [(mid - 20 + k, g - ry * 1.05 + 5 + (k - 18) ** 2 / 70) for k in range(0, 37)]
        for x, y in fold:
            c.dot(x, y, C('pallor', 3)); c.dot(x, y + 1, C('snow', 5))
    ink(c)
    return c


def blaze(frame, size):
    """What burns at the back of an oven, by how hard it is fed."""
    c = Cel(58, 40)
    coals(c, 3, 54, 33, 38, frame, 41, .9 + size * .4)
    for x, s in ((15, .8), (29, 1.0), (43, .8)):
        fire(c, x, 37, frame + x % 5, size * s)
    return c


def smoke(frame):
    """A curl of it, and another on its way."""
    c = Cel(40, 34)
    for k in range(3):
        up = (frame * 3 + k * 11) % 33
        r = 2.2 + up * .13
        x = 20 + [0, 3, 5, 3, 0, -3, -5, -3][(up // 4 + k * 3) % 8]
        if up < 29:
            ball(c, x, 31 - up, r, r * .85, 'ash', (4, 4, 3, 2))
    return c


def night():
    """The bakery's back wall with the three ovens, the board, the window and the table's near edge: 427 by 240, as large as the view."""
    c = Cel(427, 240)
    yy, xx = grid_of(c)
    limed(c, 0, 70, 611)
    wall = (yy > 66) & (yy < 172)
    bricks(c, wall, 612, 2); c.shade(wall & (yy < 69), -1); c.shade(wall & (yy > 150), -1)
    c.rect(0, 64, 426, 66, C('oak', 3)); c.rect(0, 64, 426, 64, C('oak', 4)); c.rect(0, 66, 426, 66, C('oak', 1))
    for x0, x1 in ((0, 5), (116, 121), (347, 352), (421, 426)):               # the posts
        c.rect(x0, 8, x1, 169, C('oak', 2)); c.rect(x0, 8, x0, 169, C('oak', 4)); c.rect(x1, 8, x1, 169, C('oak', 0))
    c.rect(0, 0, 426, 9, C('oak', 2)); c.rect(0, 9, 426, 9, C('oak', 0)); c.rect(0, 8, 426, 8, C('oak', 1)); strokes(c, 0, 1, 426, 7, 33, 40, (12, 40))

    # the ovens: one great limed shoulder, three mouths
    dx = np.abs(xx - 234)
    top_ = 24 + np.round(16 * (dx / 112.) ** 3.2)
    body = (dx <= 110) & (yy >= top_) & (yy <= 128)
    c.fill(grow(grow(body)) & ~body & (yy < 128), 'plaster', 0)
    q = (xx - 234) / 112. * .55 + (yy - 76) / 62.
    c.fill(body, 'plaster', np.select([q < -.95, q < .25, q < .85], [4, 3, 2], 2)); c.fill(body & (xx > 334), 'plaster', 1)
    for x, y, rx, ry, s in ((130, 62, 10, 7, 1), (270, 40, 12, 6, 2), (338, 100, 8, 12, 3), (196, 118, 6, 8, 4)):
        gone = body & (np.hypot((xx - x) / rx, (yy - y) / ry) + (noise(c.h, c.w, 7, 650 + s, 4) - .5) * .9 < 1)
        bricks(c, gone, 660 + s, 2); c.fill(body & ~gone & move(gone, 0, 1), 'plaster', 4)
    for cx in MOUTHS:
        warm = body & (np.hypot((xx - cx) / (HALF + 15), (yy - SPRING - 2) / (HALF + 14)) + (noise(c.h, c.w, 9, 637 + cx) - .5) * .1 < 1)
        c.fill(warm, 'pale', 4)
    for cx in MOUTHS:
        mouth = (np.abs(xx - cx) <= HALF) & (yy >= SPRING) & (yy <= SILL) | (np.hypot(xx - cx, (yy - SPRING) * .98) < HALF + .4) & (yy < SPRING)
        ring = mouth
        for _ in range(7):
            ring = grow(ring)
        ring &= (yy <= SILL) & body
        turn = np.degrees(np.arctan2(SPRING - yy, cx - xx))
        brick = np.where(yy < SPRING, (turn + 4) // 12 % 2, yy // 6 % 2).astype(int)
        c.fill(grow(ring) & (yy <= SILL), 'tile', 0); c.fill(ring, 'tile', np.where(xx < cx + 6, 3, 2) + brick)
        joint = np.where(yy < SPRING, (turn + 4) % 12 < 1.6, yy % 6 == 0)
        c.fill(ring & joint, 'tile', 1)
        c.fill(grow(mouth) & (yy <= SILL), 'tile', 0); c.fill(mouth, 'ink', 0)
        heat = np.hypot((xx - cx) / (HALF + 4), (yy - SILL + 4) / 52)
        for r, t in ((1.05, 0), (.86, 1), (.62, 2)):
            c.fill(mouth & (heat < r), 'ember', t)
        floor_ = mouth & (yy > SILL - 8)
        c.fill(floor_, 'tile', 2); c.fill(floor_ & (yy == SILL - 7), 'ember', 4); c.fill(floor_ & ((xx - cx) * 1.0 % 15 < 1), 'tile', 1)
    # the sill, one long stone worn by trays
    c.rect(118, 127, 350, 135, C('stone', 3)); c.rect(118, 127, 350, 128, C('stone', 5)); c.rect(118, 134, 350, 135, C('stone', 1)); c.rect(118, 136, 350, 138, C('tile', 0))
    for x in (157, 196, 252, 290, 331):
        c.rect(x, 127, x, 134, C('stone', 2))
    for cx in MOUTHS:
        c.rect(cx - 20, 127, cx + 20, 127, C('pale', 5)); c.rect(cx - 24, 128, cx + 24, 128, C('pale', 4))

    # the shelf over them: salt, yeast, a candle
    c.rect(168, 21, 300, 24, C('oak', 3)); c.rect(168, 21, 300, 21, C('oak', 5)); c.rect(168, 24, 300, 24, C('oak', 1)); c.rect(168, 25, 300, 26, C('plaster', 1))
    for x, ramp in ((176, 'slate'), (192, 'wine'), (274, 'ivory'), (288, 'moss')):
        lay(c, lambda n: n.map(x, 10, ['..4444..', '.333332.', '..4332..', '.443322.', '44333322', '44333322', '43333322', '43333321', '43333221', '.332221.', '..2221..'], {k: C(ramp, int(k)) for k in '1234'}))
    for x in (210, 224, 238, 252):
        lay(c, lambda n: ball(n, x, 17, 6, 4.4, 'canvas', (5, 4, 3, 2)))
    # the board for the orders
    lay(c, lambda n: (n.rect(8, 12, 112, 147, C('oak', 3)), n.rect(8, 12, 112, 13, C('oak', 5)), n.rect(8, 12, 9, 147, C('oak', 4)), n.rect(111, 14, 112, 147, C('oak', 1)), n.rect(8, 146, 112, 147, C('oak', 1)), n.rect(12, 16, 108, 143, C('tar', 1))))
    face = (xx >= 12) & (xx <= 108) & (yy >= 16) & (yy <= 143)
    c.fill(face & (noise(c.h, c.w, 30, 91, 12) > .68), 'slate', 1)            # wiped with a sleeve
    c.rect(12, 16, 108, 16, C('tar', 0)); c.rect(12, 16, 12, 143, C('tar', 0))
    lay(c, lambda n: (n.rect(20, 148, 100, 151, C('oak', 3)), n.rect(20, 148, 100, 148, C('oak', 5)))); c.rect(30, 146, 38, 147, C('ivory', 4)); c.rect(44, 146, 48, 147, C('petal', 3)); c.rect(74, 144, 88, 147, C('canvas', 3)); c.rect(74, 144, 88, 144, C('canvas', 5))

    # the window: its glass is left open, the sky goes by behind it
    lay(c, lambda n: (n.rect(358, 13, 417, 61, C('oak', 3)), n.rect(358, 13, 417, 14, C('oak', 5)), n.rect(358, 13, 359, 61, C('oak', 4)), n.rect(416, 15, 417, 61, C('oak', 1))))
    c.rect(354, 60, 419, 63, C('oak', 4)); c.rect(354, 60, 419, 60, C('oak', 5)); c.rect(354, 63, 419, 64, C('oak', 1))
    c.c[17:58, 363:414] = -1
    c.rect(387, 15, 389, 60, C('oak', 3)); c.rect(387, 15, 387, 60, C('oak', 5)); c.rect(389, 15, 389, 60, C('oak', 1))
    c.rect(362, 36, 414, 37, C('oak', 3)); c.rect(362, 36, 414, 36, C('oak', 4))
    c.rect(362, 16, 414, 16, C('oak', 0)); c.rect(362, 16, 362, 58, C('oak', 0))
    # the clock: its hands are the game's
    face = np.hypot(xx - 387, yy - 84) < 14.5
    lay(c, lambda n: n.fill(np.hypot(xx - 387, yy - 84) < 15.4, 'oak', 3)); c.fill(face, 'oak', 1); c.fill(np.hypot(xx - 387, yy - 84) < 12.6, 'ivory', 3); c.fill((np.hypot(xx - 387, yy - 84) < 12.6) & (xx + yy < 464), 'ivory', 4)
    for k in range(12):
        c.dot(387 + round(10.6 * np.sin(k * np.pi / 6)), 84 - round(10.6 * np.cos(k * np.pi / 6)), C('wine', 1) if k % 3 == 0 else C('ivory', 1))
    # where they cool: three shelves of three
    lay(c, lambda n: (n.rect(356, 104, 418, 160, C('oak', 2)), n.rect(359, 107, 415, 157, C('oak', 0))))
    for y in (123, 140, 157):
        c.rect(356, y, 418, y + 3, C('oak', 3)); c.rect(356, y, 418, y, C('oak', 5)); c.rect(356, y + 3, 418, y + 3, C('oak', 0))
    for x in (356, 416):
        c.rect(x, 104, x + 2, 166, C('oak', 3)); c.rect(x, 104, x, 166, C('oak', 4)); c.rect(x + 2, 104, x + 2, 166, C('oak', 1))
    lay(c, lambda n: [solid(n, ellipse(c.h, c.w, x, 167, 17, 13) | (np.abs(xx - x) < 15) & (yy > 165) & (yy < 176), 'canvas', 3) for x in (24, 62)])
    lay(c, lambda n: solid(n, ellipse(c.h, c.w, 92, 166, 16, 11), 'canvas', 3))
    for x, y in ((24, 155), (62, 155)):
        lay(c, lambda n: (n.rect(x - 5, y - 5, x + 5, y - 2, C('canvas', 4)), n.rect(x - 4, y - 1, x + 4, y, C('madder', 2))))
    for x, y in ((20, 163), (58, 163), (88, 164)):
        c.map(x, y, ['...a...', 'a..a..a', '.a.a.a.', '..aaa..', '...a...', '...a...'], {'a': C('canvas', 1)})

    far = np.hypot((xx - 234) / 172., (yy - 96) / 104.) + (noise(c.h, c.w, 26, 771, 18) - .5) * .05
    c.shade((far > 1) & (c.c != INK) & ~((xx >= 12) & (xx <= 108) & (yy >= 16) & (yy <= 143)), -1)                                     # the fire's light gets so far
    # the table, its near edge ours
    c.rect(0, 171, 426, 171, INK)
    c.fill(yy > 171, 'hide', 4)
    for y, t in ((172, 5), (193, 3), (194, 5), (216, 3), (217, 5)):
        c.rect(0, y, 426, y, C('hide', t))
    strokes(c, 0, 174, 426, 237, 701, 90, (14, 44), .3)
    drift = noise(c.h, c.w, 46, 702, 15) + .5 * noise(c.h, c.w, 12, 703, 5) - np.hypot((xx - 233) / 210., (yy - 204) / 46.) * .55
    c.fill((yy > 173) & (tidy((drift > .52).astype(int), yy > 173, 3) > 0), 'hide', 5); c.fill((yy > 173) & (tidy((drift > .66).astype(int), yy > 173, 3) > 0), 'pallor', 4)
    lay(c, lambda n: [ball(n, 54, 205, 27, 12, 'slate', (4, 3, 3, 2)), ball(n, 54, 199, 27, 8, 'slate', (4, 3, 2, 2)), n.fill(ellipse(c.h, c.w, 54, 199, 24, 6), 'slate', 1), n.fill(ellipse(c.h, c.w, 54, 200, 22, 5), 'snow', 5), n.fill(ellipse(c.h, c.w, 49, 197, 12, 4), 'pallor', 5)])   # the flour
    lay(c, lambda n: (n.rect(362, 195, 412, 203, C('tan', 2)), n.rect(362, 195, 412, 196, C('tan', 4)), n.rect(362, 202, 412, 203, C('tan', 1)), n.rect(353, 197, 361, 201, C('madder', 2)), n.rect(413, 197, 421, 201, C('madder', 2)), n.rect(353, 197, 361, 197, C('madder', 3)), n.rect(413, 197, 421, 197, C('madder', 3))))   # the pin
    return c


def peel():
    """What goes in after them: its blade under the loaf, its handle in our hands."""
    c = Cel(44, 82)
    c.rect(20, 18, 23, 80, C('hide', 4)); c.rect(20, 18, 20, 80, C('hide', 5)); c.rect(23, 18, 23, 80, C('hide', 2))
    blade = poly(c.h, c.w, [(3, 3), (40, 3), (40, 12), (26, 20), (17, 20), (3, 12)])
    c.fill(blade, 'hide', 4); c.fill(blade & ~move(blade, 0, 1), 'hide', 5); c.fill(blade & ~move(blade, 0, -1), 'hide', 2); strokes(c, 8, 6, 36, 12, 91, 30, (5, 12))
    c.rect(20, 58, 23, 62, C('madder', 2)); c.rect(20, 58, 20, 62, C('madder', 3)); ink(c)
    return c


def ring():
    """Chalk round the one chosen."""
    c = Cel(62, 20)
    yy, xx = grid_of(c)
    far = np.hypot((xx - 31) / 28., (yy - 10) / 7.5)
    c.fill((far < 1.04) & (far > .9) & (noise(c.h, c.w, 4, 5) > .2), 'ivory', 4)
    return c


def roofs():
    """What the window sees: the quarter's roofs against the sky, one light in them."""
    c = Cel(51, 41)
    c.fill(poly(41, 51, [(0, 41), (0, 29), (9, 22), (18, 30), (18, 27), (31, 16), (43, 27), (43, 31), (50, 28), (50, 41)]), 'midnight', 0)
    c.rect(12, 19, 14, 26, C('midnight', 0)); c.rect(35, 14, 38, 24, C('midnight', 0)); c.rect(30, 27, 32, 30, C('amber', 3))
    return c


# ---- the street: two chairs the sisters' side of a table, all of them looking at it


def folk(sheet, column, row=0):
    im = np.asarray(Image.open(os.path.join(WORLD, 'folk', sheet + '.png')).convert('RGBA'))
    return Image.fromarray(im[row * 48:row * 48 + 48, column * 48:column * 48 + 48])


def wake(im):
    """Perrine with her eyes open: the one place anybody sees it."""
    skin = im.getpixel((23, 18))
    y = next(y for y in range(17, 23) if im.getpixel((21, y))[:3] == im.getpixel((22, y))[:3] != skin[:3] and im.getpixel((23, y)) == skin)
    for x, lid in ((22, 21), (25, 26)):
        im.putpixel((x, y - 1), im.getpixel((x, y))); im.putpixel((lid, y), skin)


def table(odette=None, perrine=None, bread=True, lean=False, tilt=0):
    """`odette`, `perrine`: the column of their sheet to sit there, None for a chair nobody is on."""
    im = Image.new('RGBA', (64, 52))
    back = Cel(64, 52)
    for x in (14, 34):
        lay(back, lambda n: (n.rect(x, 18, x + 15, 21, C('oak', 3)), n.rect(x, 18, x + 15, 18, C('oak', 5)), n.rect(x, 22, x + 1, 46, C('oak', 3)), n.rect(x + 14, 22, x + 15, 46, C('oak', 2)), n.rect(x + 2, 26, x + 13, 28, C('oak', 3)), n.rect(x + 2, 34, x + 13, 37, C('straw', 2)), n.rect(x + 2, 37, x + 13, 37, C('straw', 1))))
    im.alpha_composite(back.image())
    for who, column, x in (('odette', odette, 1 if lean else -2), ('perrine', perrine, 18)):
        if column is None:
            continue
        body = folk(who, column)
        if lean and who == 'odette':                                          # asleep: her head on the other's shoulder, who was already
            chin = 20
            head, rest = body.crop((0, 0, 48, chin)), body.crop((0, chin, 48, 48))
            body = Image.new('RGBA', (48, 48)); body.alpha_composite(rest, (0, chin)); body.alpha_composite(head, (4, 2 + tilt))
        elif who == 'perrine' and not lean:
            wake(body)
        im.alpha_composite(body, (x, 3))
    front = Cel(64, 52)
    def cloth(n):
        n.rect(8, 35, 55, 41, C('plaster', 4)); n.rect(8, 35, 55, 35, C('plaster', 5)); n.rect(8, 42, 55, 46, C('plaster', 2)); n.rect(8, 42, 55, 42, C('plaster', 3))
        for x in range(10, 55, 6):
            n.rect(x, 36, x + 1, 41, C('madder', 3)); n.rect(x, 42, x + 1, 46, C('madder', 2))
        n.rect(8, 38, 55, 38, C('madder', 3)); n.rect(10, 47, 12, 50, C('oak', 2)); n.rect(51, 47, 53, 50, C('oak', 2))
    lay(front, cloth)
    for x, ramp in ((12, 'tile'), (46, 'slate')):
        lay(front, lambda n: n.map(x, 34, ['.555.', '54443', '44433', '.332.'], {k: C(ramp, int(k) - 1) for k in '2345'}), line=('hide', 1))
    im.alpha_composite(front.image())
    if bread:
        im.alpha_composite(small_round(), (24, 29))
    return im


def parasol():
    """Put up over the two of them when it rains, its pole behind their chairs: the bakery cart's stripes."""
    im = Cel(78, 76)
    lay(im, lambda n: (n.rect(38, 20, 40, 72, C('oak', 3)), n.rect(38, 20, 38, 72, C('oak', 5)), n.rect(40, 20, 40, 72, C('oak', 2))))
    def canvas(n):
        for y in range(4, 24):
            half = 36 * min(1.0, ((y - 3) / 17.0) ** 0.55)
            for x in range(-int(half), int(half) + 1):
                across = float(np.arcsin(max(-1.0, min(1.0, x / half)))) / np.pi + 0.5
                stripe = min(8, int(across * 9))
                if y > 20 and (x + 36) % 8 in (0, 7) or y > 22 and (x + 36) % 8 in (1, 6):        # its edge in scallops
                    continue
                tone = 4 - int(across > 0.55) - int(across > 0.8) + int(across < 0.25 and y < 17) - int(y > 18)
                n.dot(39 + x, y, C('madder' if stripe % 2 == 0 else 'plaster', tone if stripe % 2 else tone - 1))
    lay(im, canvas)
    lay(im, lambda n: (n.rect(38, 1, 40, 3, C('gilt', 3)), n.dot(38, 1, C('gilt', 5))))
    return im


def small_round():
    """Their loaf, a bit cut off it."""
    c = Cel(17, 12)
    ball(c, 8, 7, 6.4, 4.4, 'thatch', (5, 4, 3, 2)); c.c[11:] = -1
    for x in (4, 7, 10):
        c.line(x + 1, 4, x, 7, C('thatch', 5))
    ink(c)
    return baked(c, 2).image()


def varnished():
    """The goose on its shelf in the window: it will outlive us all."""
    c = Cel(23, 20)
    lay(c, lambda n: n.map(3, 3, ['..44............', '.4544...........', '224444..........', '..3443.......44.', '...443.....4443.', '...4444554444333', '...4455444443332', '...34444433333..', '....333322222...'], {k: C('amber', int(k) - 1) for k in '2345'}))
    c.dot(6, 4, C('ink', 0))
    return c


def strip(path, pieces):
    """`pieces`: {name: [image, one a frame]}, each on a row of its own, and the json that says where (WorldArt)."""
    # A clear pixel all round, so no piece touches its neighbour.
    pieces = {name: ([ImageOps.expand(i, 1, (0, 0, 0, 0)) for i in frames], [foot[0] + 1, foot[1] + 1]) for name, (frames, foot) in pieces.items()}
    wide, high = max(sum(i.width for i in f) for f, _ in pieces.values()), sum(f[0].height for f, _ in pieces.values())
    whole, about, y = Image.new('RGBA', (wide, high)), {}, 0
    for name, (frames, foot) in pieces.items():
        for i, im in enumerate(frames):
            whole.paste(im, (i * im.width, y))
        about[name] = {'at': [0, y, *frames[0].size], 'frames': len(frames), 'foot': foot}
        y += frames[0].height
    whole.save(os.path.join(WORLD, path + '.png'))
    write(os.path.join(WORLD, path + '.json'), about)


if __name__ == '__main__':
    night().image().save(os.path.join(WORLD, 'bakery_night.png'))
    middle = [WIDE // 2, HIGH - 2]
    bread = {s: ([baked(loaf(s), k).image() for k in range(6)], middle) for s in SHAPES}
    bread.update({'tiny_' + s: ([baked(tiny(s), k).image() for k in range(6)], [6, 8]) for s in SHAPES})
    bread['dough'] = [dough(r).image() for r in range(5)] + [dough(0, p).image() for p in (1, 2)], [55, 46]
    bread.update({'fire_%d' % i: ([blaze(f, s).image() for f in range(6)], [29, 39]) for i, s in enumerate((1.0, 1.5, 1.25))})
    bread['smoke'] = [smoke(f).image() for f in range(11)], [20, 33]
    bread['peel'] = [peel().image()], [22, 81]
    bread['ring'] = [ring().image()], [31, 15]
    bread['roofs'] = [roofs().image()], [25, 40]
    strip('bakery_bread', bread)
    # the columns of a folk sheet: 0 to 2 a breath, 3 a blink, 10 a hand held out, 16 to 18 glad
    foot = [32, 51]
    strip('tale_bakery', {
        **{'talk_%d' % i: ([table(a, b)], foot) for i, (a, b) in enumerate(((10, 17), (16, 11), (17, 10), (11, 16)))},
        'table': ([table(bread=False)], foot), 'table_shy': ([table(0, 0), table(1, 1)], foot), 'table_both': ([table(10, 17), table(16, 11), table(17, 10), table(11, 16)], foot),
        'table_asleep': ([table(3, 0, lean=True), table(3, 0, lean=True, tilt=1)], foot), 'goose': ([varnished().image()], [11, 12]), 'parasol': ([parasol().image()], [39, 73])})
