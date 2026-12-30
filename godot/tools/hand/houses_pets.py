"""Hortense's shop, 5 x 4, and what stands in its yard: `python houses_pets.py` packs the house as `houses_pets`, the yard's things as
`pets_yard`. Built with masonry.py. The little ones in its window are the game's own (scripts/features/pet_shop): `straw` says where they lie."""
import things_village as things
from homes import *

PAW = '''
...oo..oo...
..oWwo.oWwo.
..owwo.owwo.
.ooooooooooo
oWwowwwwowwo
owwoWwwwwowo
.oowwwwwwwoo
..owwwwwwwo.
...owwowwo..
....oo..oo..'''.split()
VANE = '''
..........k.........
.........kkk........
.k.......k.......k..
.kk.....k........kk.
..kkkkkkk..kk..kkkkk
...kkkkkk...kkkkkkk.
...kk..kk....k..k...
...k....k...k....k..
sssssssssssssssssssh
..........h.........
..........h.........
..........h.........
..........h.........'''.split()


def hurdle(c, x0, x1, y0, y1):
    """A woven panel: withies in and out of their stakes."""
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            u = ((x - x0) // 5 + (y - y0) // 2) % 2
            c.dot(x, y, C('hide', (4 if u else 3) - ((y - y0) % 2) * 2 - (x > x0 + (x1 - x0) * .7)))
    for x in range(x0 + 2, x1, 5):
        c.dot(x, y0 - 1, C('hide', 3)); c.dot(x, y0 - 2, C('hide', 4))
    c.rect(x0, y1, x1, y1, C('hide', 0))


def bedding(c, x0, x1, top, foot, seed, over=2):
    """Loose straw, heaped to its ends, a few stalks over its edge."""
    g = rng(seed)
    x = np.arange(c.w)
    line = top + 1.6 * np.sin((x - x0) / 5.) + 1.2 * np.sin((x - x0) / 2.3 + 1) - 2.5 * np.abs((x - (x0 + x1) / 2) / ((x1 - x0) / 2)) ** 3
    yy, xx = grid_of(c)
    m = (yy >= line) & (yy <= foot) & (xx >= x0) & (xx <= x1)
    n = noise(c.h, c.w, 2.4, seed, 1.3)
    c.fill(m, 'straw', tidy(np.where(yy < line + 1, 4, np.where(n > .62, 3, np.where(n > .34, 2, 1))), m, 1))
    for _ in range(int((x1 - x0) / 3)):
        a, b, long = int(g.integers(x0 + 1, x1 - 4)), int(g.integers(top + 1, foot)), int(g.integers(3, 6))
        c.line(a, b, a + long, b - int(g.integers(0, 3)), C('straw', 4 if g.random() < .5 else 3))
    for _ in range(int((x1 - x0) / 6)):
        a = int(g.integers(x0 + 1, x1 - 1))
        c.line(a, foot, a + int(g.integers(-1, 2)), foot + int(g.integers(1, over + 1)), C('straw', 3))


def lamplit(yy, xx, x, y):
    """A room by night, seen from the street: one small lamp at (x, y), and what is left of its light on the back wall."""
    far = np.hypot(xx - x, (yy - y) * 1.3)
    return np.where(far < 6, C('flame', 1), np.where(far < 13, C('hair', 1), np.where(far < 21, C('flame', 0), C('hair', 0))))


def pet_shop():
    """Half a stable, half a shop: a long hat of reeds pulled low over one wide window, where whoever is for sale is asleep. The door is in two
    halves, the lower one kept shut: they get out."""
    c, p = plot(5, 4)
    yy, xx = grid_of(c)
    y = p.y
    wall(c, p.x0, y - 42, p.x1, y - 7, 701, 9, 'earth', 5)
    rubble(c, p.x0, y - 8, p.x1, y, 702, 3, 4)
    c.shade((xx > p.x1 - 4) & (yy > y - 36), -1)
    beam(c, p.x0, y - 36, p.x0, y - 9); beam(c, p.x1 - 2, y - 36, p.x1 - 2, y - 9)
    # ---- the window: nobody stands in it, they lie
    a, b, top, foot = 57, 87, y - 29, y - 12
    c.rect(a - 3, top - 3, b + 3, foot + 2, C('timber', 2)); c.rect(a - 3, top - 3, b + 3, top - 2, C('timber', 4)); c.rect(a - 3, top - 3, a - 2, foot, C('timber', 4)); c.rect(b + 3, top - 2, b + 3, foot + 2, C('timber', 0))
    dark = np.zeros((c.h, c.w), bool); dark[top:foot + 1, a:b + 1] = True
    c.fill(dark, 'cocoa', np.where(yy < top + 3, 0, np.where(xx < a + 3, 0, 1)))
    c.glow = np.where(dark, lamplit(yy, xx, a + 2, top + 4), c.glow)
    bedding(c, a, b, foot - 6, foot, 703, 2)
    hay = (c.c // 8 == RAMP['straw']) & (yy > top) & (yy <= foot + 2)
    c.glow = np.where(hay, RAMP['gold'] * 8 + np.clip(c.c % 8, 1, 4), c.glow)
    c.rect(a - 5, foot + 1, b + 4, foot + 3, C('timber', 4)); c.rect(a - 5, foot + 1, b + 4, foot + 1, C('timber', 5)); c.rect(a - 5, foot + 4, b + 4, foot + 4, C('timber', 1))
    for x in (a + 4, a + 11, a + 19, a + 26):
        c.dot(x, foot + 1, C('straw', 4)); c.dot(x + 1, foot + 2, C('straw', 3)); c.dot(x + 1, foot + 3, C('straw', 2))
    hurdle(c, a - 2, b + 2, foot + 5, y)
    # ---- the reeds
    straw(c, 4, 99, p.top - 8, y - 35, 704, brows=[(72, 19, 5)], hip=20, sun=.35)
    smoke = chimney(c, 76, 16, 45, 705, 11)
    c.map(24, 21, VANE, {'k': INK, 's': C('stone', 2), 'h': C('stone', 1)})
    # ---- the door in two halves
    d = door(c, p.door(1), y, 'woad')
    half = (yy >= d[1]) & (yy < d[1] + 14) & (xx >= d[0]) & (xx <= d[2])
    c.fill(half, 'cocoa', np.where(yy < d[1] + 3, 0, 1)); c.glow = np.where(half, lamplit(yy, xx, d[2] + 3, d[1] + 6), c.glow)
    c.rect(d[0], d[1] + 14, d[2], d[1] + 15, C('woad', 4)); c.rect(d[0], d[1] + 16, d[2], d[1] + 16, C('woad', 0))
    lamp = lantern(c, 47, y - 31)
    # ---- the board: no letters, one paw
    c.rect(3, y - 32, 14, y - 31, C('stone', 1)); c.rect(3, y - 32, 14, y - 32, C('stone', 3))
    board = Cel(c.w, c.h)
    for x in (7, 17):
        board.dot(x, y - 30, C('stone', 3)); board.dot(x, y - 29, C('stone', 1))
    board.rect(4, y - 28, 20, y - 14, C('madder', 1)); board.rect(4, y - 28, 20, y - 28, C('madder', 3)); board.rect(4, y - 28, 4, y - 14, C('madder', 2)); board.rect(4, y - 14, 20, y - 14, C('madder', 0))
    board.map(6, y - 26, PAW, {'o': C('madder', 0), 'W': C('plaster', 5), 'w': C('plaster', 4)})
    board.outline(); c.put(board, 0, 0)
    close(c, p, d)
    return c, p.facts(d, [smoke], lamp, straw=[(a + b) // 2, foot - 2])


def pet_perch():
    """For whoever flies, one day. So far a sparrow has the use of it, and has left word of it down the post."""
    c, yy, xx = things.canvas(34, 44)
    things.upright(c, 15, 9, 17, 37, 3, 1); things.level(c, 5, 8, 27, 10, 4, 2)
    c.rect(6, 7, 26, 7, C('hide', 4)); c.rect(9, 7, 10, 10, C('hide', 2)); c.rect(21, 7, 22, 10, C('hide', 2))  # rope, for the claws
    c.line(11, 17, 15, 12, C('oak', 2)); c.line(21, 17, 17, 12, C('oak', 1))
    c.rect(15, 11, 15, 14, C('plaster', 5)); c.dot(16, 13, C('plaster', 4)); c.dot(16, 18, C('plaster', 4))
    for x in (26, 27):
        c.dot(x, 11, C('stone', 2)); c.dot(x, 13, C('stone', 2))
    c.map(23, 15, ['aabbbcc', '.abbbc.', '..bbc..'], {'a': C('copper', 4), 'b': C('copper', 2), 'c': C('copper', 1)}); c.rect(24, 14, 28, 14, C('straw', 3))
    things.ink(c); things.tuft(c, 11, 37, 2); things.tuft(c, 18, 37, 2)
    return things.done(c, 16)


def wicker(c, x0, x1, y0, y1):
    """A low basket's side: withies crossing, light from the left, a plaited rim."""
    yy, xx = grid_of(c)
    mid, half = (x0 + x1) / 2, (x1 - x0) / 2
    m = (yy >= y0) & (yy <= y1) & (np.abs(xx - mid) <= half - (yy - y0) * .22)
    c.fill(m, 'hide', np.where(((xx // 2) + (yy // 2)) % 2 == 0, 4, 3) + (xx < x0 + 5) - (xx > x1 - 6) - (yy == y1))
    c.fill((yy >= y0 - 1) & (yy <= y0) & (np.abs(xx - mid) <= half + 1), 'hide', np.where((xx // 2) % 2 == 0, 5, 3))


def pet_basket():
    """Somebody's. The blanket is chewed at one corner."""
    c, yy, xx = things.canvas(32, 26)
    c.fill(ellipse(26, 32, 15.5, 12, 10.5, 4.2), 'hide', 1)
    c.fill(ellipse(26, 32, 15.5, 12.6, 9, 3), 'madder', np.where(xx < 13, 3, 2)); c.rect(9, 12, 15, 12, C('madder', 4)); c.rect(17, 14, 22, 14, C('madder', 1))
    c.fill((yy >= 9) & (yy <= 10) & (np.abs(xx - 15.5) < 8), 'hide', np.where((xx // 2) % 2 == 0, 3, 2))
    wicker(c, 4, 27, 14, 20)
    c.map(18, 12, ['aaab.', 'aabbb', '.abab', '.b.a.'], {'a': C('madder', 3), 'b': C('madder', 2)})
    things.ink(c); things.tuft(c, 3, 20, 2); things.tuft(c, 24, 20, 2)
    return things.done(c, 15)


def basket_shut():
    """Whoever comes next, under a cloth: two breaths asleep, then something pushes, and looks where it is."""
    out = []
    for lift, look in ((0, 0), (1, 0), (3, 0), (4, 1)):
        c, yy, xx = things.canvas(32, 32)
        wicker(c, 5, 26, 19, 27)
        dome = ellipse(32, 32, 15.5, 19, 10.5, 7 + lift * .4) & (yy <= 20)
        bump = ellipse(32, 32, 20 - lift * .5, 14 - lift, 3.6 + lift * .3, 3.5 + lift * .5) & (yy <= 20) if lift > 1 else dome
        cloth = dome | bump
        c.fill(cloth, 'woad', np.where(xx + yy * .8 < 23, 3, np.where(xx + yy * .5 < 33, 2, 1)))
        c.shade(cloth & (np.abs((xx - 15.5) - (yy - 12) * .5) < 1), -1); c.shade(cloth & (np.abs((xx - 9) + (yy - 14) * .4) < 1), 1)
        for x in range(6, 26, 5):
            c.fill((yy >= 20) & (yy <= 23 - (x // 5) % 2) & (np.abs(xx - x - 1) <= 2), 'woad', np.where(xx > x + 1, 1, 2)); c.dot(x, 20, C('woad', 3))
        if look:  # the hem goes up a finger: a dark gap, and what is in it
            c.rect(18, 17, 25, 20, C('cocoa', 0)); c.rect(18, 16, 25, 16, C('woad', 3)); c.dot(20, 18, C('gold', 4)); c.dot(23, 18, C('gold', 4))
        things.ink(c)
        out.append(c)
    return things.done(out, 15)


if __name__ == '__main__':
    pack('houses_pets', {'pet_shop': pet_shop()})
    pack('pets_yard', {f.__name__: f() for f in (pet_perch, pet_basket, basket_shut)})
