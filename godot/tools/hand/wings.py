"""The three shops of the village once their owner has paid for a wing (Holdings.grown): each room as it was, pixel for pixel, its east wall
opened between two posts, a sill where it stood, and past it a bay nobody has worn yet, with what the money brought into it.

On a sheet of their own, which their layouts name (`sheet` in interiors.json).
python -B wings.py [folder]: draws them all again from nothing: wings.png, wings_lit.png, wings.json."""
import sys
import rooms as R
from furniture import *
from furniture_garden import _blade
from masonry import ashlar, grid_of

BAY = 7                                                                       # how many cells each of them gained


# ---- the shells


def odo_wall(c):
    """New boards, the lime still white on them: no nail where a shelf hung, no rub of sacks."""
    g, y = rng(27), 5
    for h in (6, 5, 6, 5, 3):
        x = int(g.integers(-30, 0))
        while x < c.w:
            n = int(g.integers(30, 62))
            c.rect(x, y, x + n - 1, y + h - 1, C('plaster', 3 if g.random() < .3 else 4))
            c.rect(x, y + h - 1, x + n - 1, y + h - 1, C('ivory', 2)); c.rect(x + n - 1, y, x + n - 1, y + h - 1, C('ivory', 1))
            strokes(c, x, y, x + n - 2, y + h - 2, int(g.integers(9999)), 90, (6, 15), .4)
            x += n
        y += h
    R.skirting(c, 'timber', 3); R.plate(c, 13, 'timber', 3)


def odo_floor(c):
    R.boards(c, 33, [('hide', 3), ('hide', 3), ('timber', 3)], (7, 9), (40, 90), None, .2)


def hilda_wall(c):
    """Stone out of the same quarry, chosen this time: larger, squarer, the mortar still pale; one winter's smoke over the new fire."""
    R.stones(c, 5, 31, 37, 3, 7, (9, 17), 1)
    yy, xx = grid_of(c)
    c.shade(yy > 28, -1)
    c.shade((yy > 4) & (np.abs(xx - 56) + (noise(c.h, c.w, 7, 58) - .5) * 16 < 30 - yy), -1)
    R.plate(c, 14, 'cocoa', 3)


def hilda_floor(c):
    R.flags(c, 47, [('ash', 3), ('ash', 3), ('ash', 2)], (13, 18), (20, 38))


def vex_wall(c):
    ashlar(c, 0, 5, c.w - 1, 31, 139, 3, 7, 16)
    R.plate(c, 15, 'deep', 2)


def vex_floor(c):
    """Flags laid to be watered: moss in their joints where nobody walks, a grating, what did not run off."""
    yy, xx = grid_of(c)
    R.flags(c, 53, [('ash', 3), ('ash', 3), ('ash', 4)], (11, 15), (15, 27))
    joint = c.c == C('soot', 2)
    c.fill(joint & (noise(c.h, c.w, 17, 54) > .52), 'moss', np.where(noise(c.h, c.w, 5, 55) > .5, 2, 1))
    for x, y, rx, ry in ((66, 92, 9, 2.8), (92, 40, 8, 2.4)):
        pool = ellipse(c.h, c.w, x, y, rx, ry) | ellipse(c.h, c.w, x + rx * .6, y + 2, rx * .6, ry * .7)
        c.fill(pool, 'slate', 2); c.fill(pool & ~move(pool, 0, 1), 'slate', 1); c.fill(pool & (np.abs(yy - y + (xx - x) * .2) < .8) & (xx < x + 3), 'slate', 4)
    c.rect(85, 88, 98, 95, C('soot', 1)); c.rect(86, 89, 97, 94, INK)
    for x in range(87, 98, 3):
        c.rect(x, 89, x, 94, C(IRON, 3))


def iron_edge(c, x, y0, y1):
    """The glasshouse's east wall from above: a kerb, its painted frame, the edge of its panes."""
    c.rect(x, y0, x + 7, y1, C('stone', 1)); c.rect(x + 5, y0, x + 7, y1, C('stone', 0))
    c.rect(x, y0, x, y1, C('deep', 4)); c.rect(x + 1, y0, x + 2, y1, C('ice', 3)); c.rect(x + 3, y0, x + 3, y1, C('deep', 1)); c.rect(x + 4, y0, x + 4, y1, C('deep', 0))
    for y in range(y0 + 3, y1, 21):
        c.rect(x, y, x + 3, y + 2, C('deep', 2)); c.rect(x, y, x + 3, y, C('deep', 4)); c.rect(x + 1, y + 6, x + 1, y + 10, C('ice', 5))


def sill(c, x, y0, y1, ramp):
    """Where the wall stood, let in flush: a board laid across the ends of the others, or a row of thin slabs, rubbed pale where one goes through."""
    g, y = rng(y1), y0
    yy, xx = grid_of(c)
    hue, high, edge = ('ash', (15, 25), ('soot', 2)) if ramp == 'stone' else ('hide', (38, 60), ('cocoa', 1))
    band = (xx >= x + 2) & (xx <= x + 7) & (yy >= y0) & (yy <= y1)
    c.fill(band, hue, 2)
    for side in (x + 1, x + 8):                                               # no lit side: it lies, it doesn't stand
        c.rect(side, y0, side, y1, C(*edge))
    while y <= y1:
        n = min(int(g.integers(*high)), y1 - y + 1)
        c.rect(x + 2, y + n - 1, x + 7, y + n - 1, C(*edge))
        if ramp != 'stone':
            for a, b in ((x + 4, y + 2), (x + 5, y + n - 4)):
                c.dot(a, min(b, y1), C('cocoa', 0))
        y += n
    c.shade(band & (np.abs(yy - (y0 + y1) / 2 + 8) < 40 + (noise(c.h, c.w, 5, 71) - .5) * 26), 1)
    for _ in range(9):
        a, b = x + int(g.integers(2, 7)), int(g.integers(y0 + 20, y1 - 40)); c.rect(a, b, a + 1, b, C(hue, 4))


def jamb(c, x, ramp):
    """The end of the old wall, left standing against the back one and made good: an oak with its braces, or quoins under a corbel."""
    if ramp == 'stone':
        for k, y in enumerate(range(20, 48, 7)):                              # long and short, as a mason turns a corner
            w = 7 if k % 2 == 0 else 5
            c.rect(x - w, y, x + w - 1, y + 6, C(S, 3)); c.rect(x - w, y, x + w - 2, y, C(S, 5)); c.rect(x - w, y, x - w, y + 5, C(S, 4)); c.rect(x + w - 1, y, x + w - 1, y + 6, C(S, 1)); c.rect(x - w, y + 6, x + w - 1, y + 6, C(S, 1))
        for k, w in enumerate((12, 11, 9)):
            c.rect(x - w, 17 + k * 2, x + w - 1, 18 + k * 2, C(S, 3)); c.rect(x - w, 17 + k * 2, x + w - 1, 17 + k * 2, C(S, 4 + (k == 0))); c.rect(x + w - 2, 17 + k * 2, x + w - 1, 18 + k * 2, C(S, 1))
        c.rect(x - 9, 23, x + 8, 23, C(S, 0))
        return
    for k in range(12):                                                       # the braces, bent in the tree
        y = 22 + round((11 - k) * (1 + .5 * (1 - k / 11)))
        for side in (-1, 1):
            for i, by in enumerate((1, 0, 0, -2)):
                c.dot(x + side * (4 + k) - (side > 0), y - 2 + i, C(T, 3 + by - (side > 0 and by > -2)))
    for i, t in enumerate((1, 4, 3, 3, 3, 3, 2, 2, 1, 0)):
        c.rect(x - 5 + i, 16, x - 5 + i, 48, C(T, t))
    for a, y0, y1 in ((-2, 24, 33), (1, 21, 29), (0, 35, 44), (-3, 38, 45)):
        c.rect(x + a, y0, x + a, y1, C(T, 2))
    for y in (19, 23):
        c.dot(x - 1, y, C(T, 0)); c.dot(x, y, C(T, 4))
    c.rect(x - 7, 46, x + 6, 50, C(S, 2)); c.rect(x - 7, 46, x + 6, 46, C(S, 4)); c.rect(x - 7, 47, x - 6, 49, C(S, 3)); c.rect(x + 5, 47, x + 6, 50, C(S, 1)); c.rect(x - 7, 50, x + 6, 50, C(S, 0))


def grown(name, wall, floor, post, coping, glazed=False):
    """The shell of `name` with its bay: `post` is what its posts and its sill are of, `coping` the new walls' tops."""
    old, about = R.shell(name)
    w, h = about['room']
    x0, wide, deep = (w - 2) * 16, BAY * 16, (h - 4) * 16
    c = Cel((w + BAY) * 16, h * 16 + 16)
    c.c[:, :x0] = old.c[:, :x0]
    face, ground = Cel(wide, 32), Cel(wide, deep)
    wall(face); floor(ground)
    yy, xx = grid_of(ground)
    ground.shade(yy < 3 + (noise(deep, wide, 13, 81) > .5) * 2, -1)
    c.put(face, x0, 16); c.put(ground, x0, 48)
    for kind, n, x, y in (('top', wide, x0, 8), ('front', wide, x0, (h - 1) * 16), ('side_right', deep, x0 + wide, 48), ('side_right', 32, x0 + wide, 16)):
        s = Cel(n, 8)
        R.coping(s, 7 + x + y, coping)
        c.put(R.turned(s, kind), x, y)
    for kind, x, y in (('tr', x0 + wide, 0), ('br', x0 + wide, (h - 1) * 16)):
        s = Cel(16, 16)
        R.corner(s, kind, coping)
        c.put(s, x, y)
    if glazed:
        iron_edge(c, x0 + wide, 16, (h - 1) * 16 - 1)
    sill(c, x0 + 3, 48, (h - 1) * 16 - 1, post)
    jamb(c, x0 + 8, post)
    return c, {'foot': [(w + BAY) * 8, h * 16 + 15], 'room': [w + BAY, h], 'look': about['look']}


def post_oak(frame, ivy=False):
    """What holds the roof at the front end of the opening: an oak on a stone, a lantern for both rooms. At Vex's something has begun to climb it."""
    c, yy, xx, cx, y1 = piece(1, 1, 42, 5)
    for i, t in enumerate((4, 3, 3, 3, 2, 2, 1, 0)):
        c.rect(cx - 4 + i, 4, cx - 4 + i, y1 - 4, C(T, t))
    c.rect(cx - 6, 2, cx + 5, 5, C(T, 3)); c.rect(cx - 6, 2, cx + 5, 2, C(T, 4)); c.rect(cx - 6, 5, cx + 5, 5, C(T, 1)); c.rect(cx + 5, 3, cx + 5, 5, C(T, 1)); c.rect(cx - 4, 6, cx + 3, 7, C(T, 1))
    for x, a, b, t in ((-2, 12, 21, 2), (0, 25, 36, 2), (-3, 32, 40, 2), (1, 14, 19, 1), (-1, 41, 48, 2), (1, 40, 47, 1)):
        c.rect(cx + x, a, cx + x, b, C(T, t))
    c.rect(cx - 4, 33, cx - 4, 42, C(T, 5))
    for y in (10, 13):
        c.dot(cx - 1, y, C(T, 0)); c.dot(cx, y, C(T, 4))
    c.rect(cx - 6, y1 - 4, cx + 5, y1, C(S, 2)); c.rect(cx - 6, y1 - 4, cx + 5, y1 - 4, C(S, 4)); c.rect(cx - 6, y1 - 3, cx - 5, y1 - 1, C(S, 3)); c.rect(cx + 4, y1 - 3, cx + 5, y1, C(S, 1)); c.rect(cx - 6, y1, cx + 5, y1, C(S, 0)); c.rect(cx - 4, y1 - 4, cx + 3, y1 - 4, C(S, 1))
    if ivy:
        g = rng(7)
        for k in range(30):
            y = y1 - 5 - k
            x = cx - 1 + 3.2 * np.sin(k / 4.2)
            c.dot(round(x), y, C('pine', 1))
            if k % 3 != 2:
                side = 1 if k % 2 else -1
                lay(c, lambda n: n.map(round(x) + (1 if side > 0 else -3), y - 1, ['.43', '432', '.2.'] if g.random() < .6 else ['43.', '332'], {q: C('pine', int(q)) for q in '1234'}, side > 0), line=('pine', 0))
    c.rect(cx + 4, 18, cx + 9, 18, C(IRON, 4)); c.rect(cx + 4, 19, cx + 8, 19, C(IRON, 1)); c.dot(cx + 5, 20, C(IRON, 2)); c.dot(cx + 4, 21, C(IRON, 2))
    lay(c, lambda n: lantern(n, cx + 6, 19, frame))
    return c, [cx + 9, 25]


# ---- Odo's: the overflow

ROPE = ['.4433.', '43..32', '4.33.2', '4.32.2', '33..21', '.2221.']


def shelf_rail():
    """To the ceiling, and mostly crocks: thirty of them cost hardly more than ten. The ladder runs on a brass rail; so does Odo, when the shop is shut."""
    c, yy, xx, cx, y1 = piece(4, 1, 29)
    x1, rows, hides = 63, (14, 24, 34, y1 - 2), {q: C('hide', int(q)) for q in '1234'}
    c.rect(2, 3, x1, y1, C(OAK, 2)); c.rect(4, 5, x1 - 2, y1 - 3, C(OAK, 0))
    for x in range(9, x1 - 3, 7):
        c.rect(x, 5, x, y1 - 3, C('ink', 0))
    for y in rows:
        c.rect(4, y, x1 - 2, y, C(OAK, 4)); worn(c, 4, x1 - 2, y, y, 9); c.rect(4, y + 1, x1 - 2, y + 1, C(OAK, 2)); c.rect(4, y + 2, x1 - 2, y + 2, C('ink', 0) if y < rows[-1] else C(OAK, 1))
    a, b, d, e = (y - 1 for y in rows)
    for x in (23, 43):
        c.rect(x, 5, x, y1 - 3, C(OAK, 3)); c.rect(x + 1, 5, x + 1, y1 - 3, C(OAK, 1))
    for x in (5, 11, 17, 25, 37, 45, 51, 57):                                 # the gap is the one he has sold
        crock(c, x, a, 5, 6)
    for x, folds in ((5, ('wine', 'tar', 'wine')), (26, ('moss', 'wine', 'tar')), (46, ('tar', 'moss', 'wine'))):
        for k, ramp in enumerate(folds):
            n = 14 - k % 2
            c.rect(x, b - 1 - k * 2, x + n, b - k * 2, C(ramp, 2)); c.rect(x, b - 1 - k * 2, x + n, b - 1 - k * 2, C(ramp, 3)); c.rect(x + n, b - 1 - k * 2, x + n, b - k * 2, C(ramp, 1)); c.rect(x + 4, b - 1 - k * 2, x + 5, b - k * 2, C('ivory', 1))
    c.map(5, d - 5, ROPE, hides); c.map(13, d - 5, ROPE, hides)
    for x in (26, 34):
        c.map(x, d - 6, ['..b..', '.b.b.', '.344.', '34432', '45432', '33321', '.221.'], {**{q: C('copper', int(q)) for q in '12345'}, 'b': C(IRON, 3)})
    for x in (46, 54):
        c.map(x, d - 5, ['.32.', '.32.', '.32.', '.322', '4322', '1111'], {q: C('boot', int(q)) for q in '1234'})
    c.rect(5, e - 6, 20, e, C('hide', 2)); c.rect(5, e - 6, 20, e - 6, C('hide', 4)); c.rect(5, e - 4, 20, e - 4, C('hide', 1)); c.rect(12, e - 5, 13, e, C('hide', 1)); c.rect(5, e - 5, 5, e, C('hide', 3))
    for x in (26, 34):                                                        # two small casks of lamp oil
        c.rect(x, e - 6, x + 6, e, C('tan', 1)); c.rect(x, e - 6, x + 1, e, C('tan', 2)); c.rect(x + 6, e - 6, x + 6, e, C('tan', 0)); c.rect(x, e - 5, x + 6, e - 5, C(IRON, 3)); c.rect(x, e - 1, x + 6, e - 1, C(IRON, 2))
    c.rect(45, e - 5, 60, e, C('khaki', 2)); c.rect(45, e - 5, 60, e - 5, C('khaki', 3)); c.rect(52, e - 5, 53, e, C('khaki', 1))
    c.rect(2, 3, 2, y1, C(OAK, 4)); c.rect(3, 3, 3, y1, C(OAK, 2)); c.rect(x1, 3, x1, y1, C(OAK, 0)); c.rect(x1 - 1, 3, x1 - 1, y1, C(OAK, 2))
    c.rect(1, 1, x1 + 1, 3, C(OAK, 3)); c.rect(1, 1, x1 + 1, 1, C(OAK, 4)); worn(c, 1, x1 + 1, 1, 27, 8); c.rect(1, 3, x1 + 1, 3, C(OAK, 1)); c.rect(2, 4, x1, 4, C(OAK, 0))
    c.rect(3, 4, x1 - 1, 4, C('gilt', 3)); c.rect(3, 5, x1 - 1, 5, C('gilt', 1))

    def steps(n):
        for y in range(y1):                                                   # it leans: a little wider at its foot
            k = (y1 - 1 - y) / y1
            l, r = round(44 + 2 * k), round(56 - k)
            if y > 2:
                n.rect(l, y, l + 1, y, C(T, 3)); n.dot(l, y, C(T, 4)); n.rect(r, y, r + 1, y, C(T, 2)); n.dot(r + 1, y, C(T, 1))
        for y in range(8, y1 - 2, 6):
            k = (y1 - 1 - y) / y1
            n.rect(round(44 + 2 * k) + 2, y, round(56 - k) - 1, y, C(T, 4)); n.rect(round(44 + 2 * k) + 2, y + 1, round(56 - k) - 1, y + 1, C(T, 1))
        for x in (45, 55):
            n.map(x, 3, ['98', '9.', '8.'], K)
        for x in (43, 56):
            n.map(x, y1 - 2, ['.dc.', 'dcbb', '.bb.'], K)
    lay(c, steps, line=(OAK, 0))
    return stand(c, 4, 1)


UNLIT = LANTERN[:4] + ['.hHhgJ.', '.hhggJ.', '.hgggJ.', '.gggJJ.'] + LANTERN[8:]


def counter_lanterns():
    """Five lanterns on a rail, one lit to show that they all would be; under them cloth by the bolt, all of it mustard. The price has been written again, lower."""
    c, yy, xx, cx, y1 = piece(4, 1, 27)
    slats(c, 4, 32, 61, y1 - 1, 57, OAK, 2, (5, 8)); c.rect(4, 31, 61, 32, C(OAK, 0))
    for x in (2, 61):
        leg(c, x, 31, y1, 3, OAK, 2)
    c.rect(2, y1 - 1, 63, y1, C(OAK, 1)); c.rect(2, y1 - 1, 63, y1 - 1, C(OAK, 2)); c.rect(2, y1, 63, y1, C(OAK, 0))
    top(c, 2, 25, 63, 29, 59, 2, OAK)
    for x in (2, 62):
        c.rect(x, 3, x, 26, C(OAK, 4)); c.rect(x + 1, 3, x + 1, 26, C(OAK, 1))
    c.rect(1, 1, 64, 3, C(OAK, 3)); c.rect(1, 1, 64, 1, C(OAK, 4)); worn(c, 1, 64, 1, 61, 8); c.rect(1, 3, 64, 3, C(OAK, 1))
    dark = {**key(stone='Jji.I'), 'g': C('tar', 1), 'h': C('tar', 2), 'H': C('tar', 4)}
    for i, x in enumerate((7, 18, 29, 40, 51)):
        c.rect(x + 3, 3, x + 3, 4, C(IRON, 3))
        if i == 1:
            lay(c, lambda n: lantern(n, x, 5))
        else:
            lay(c, lambda n: n.map(x, 5, UNLIT, dark))

    def bolt(n, x, y, ramp, t):
        n.map(x, y, ['.4443.', '433332', '432232', '432332', '332222', '.2221.'], {q: C(ramp, max(0, t - 3 + int(q))) for q in '1234'})
    for x, y, ramp, t in ((4, 22, 'khaki', 3), (10, 22, 'khaki', 3), (16, 22, 'khaki', 3), (22, 22, 'khaki', 3), (7, 17, 'khaki', 3), (13, 17, 'wine', 2), (19, 17, 'khaki', 3)):
        lay(c, lambda n: bolt(n, x, y, ramp, t), line=(OAK, 0))
    c.rect(31, 26, 42, 38, C('khaki', 3)); c.rect(31, 26, 31, 38, C('khaki', 4)); c.rect(35, 30, 35, 38, C('khaki', 2)); c.rect(39, 30, 39, 38, C('khaki', 2)); c.rect(42, 26, 42, 38, C('khaki', 1)); c.rect(31, 30, 42, 30, C('khaki', 4)); c.rect(31, 36, 42, 36, C('wine', 2)); c.rect(31, 38, 42, 38, C('khaki', 1))
    for i in range(3):                                                        # folded, and folded again
        y = 26 - i * 2
        c.rect(46 + i % 2, y, 57, y + 1, C('khaki', 3)); c.rect(46 + i % 2, y, 57, y, C('khaki', 4)); c.rect(57, y, 57, y + 1, C('khaki', 1))
    lay(c, lambda n: n.map(47, 27, ['sssssss', 'srwrwrs', 'swrwrrs', 'srrrrrs', 'sVVVVVs', 'sssssss'], {**K, 'w': C('wine', 2)}), line=(OAK, 0))
    c.rect(33, 27, 40, 27, C('hide', 4)); c.dot(35, 27, C('hide', 1)); c.dot(38, 27, C('hide', 1))
    return stand(c, 4, 1, flame=[21, 11], through=True)


ANCHOR = ['.....ddd.....', '....d...c....', '....d...c....', '.....ddc.....', '.....dcb.....', '3333343333332', '2222232222221', '.....dcb.....', '.....dcb.....', '.....dcb.....', '.....dXb.....', '.....dcb.....', '.....dcb.....',
          '.....dcb.....', 'd....dcb....b', 'dc...dcb...cb', 'dXc..dcb..ccb', '.dcc.dcb.ccb.', '..dccdcccXb..', '...dXcccbb...', '.....cbb.....']
COCK = ['...WW..........', '..XWWW......99.', '..999W.....998.', '.9988......9887', '77988.....98877', '..9988...988876', '..V99888888876.', '...9988888877..', '...998888877...', '....98887776...', '.....887776....', '.......76......', '......78.......']


def oddities():
    """What nobody will ever buy, on red cloth and behind a rope: an anchor, five days from the sea; the cock of a steeple that has another; a harp with the strings it has left."""
    c, yy, xx, cx, y1 = piece(3, 1, 31)
    c.rect(2, 32, 47, 35, C('wine', 2)); c.rect(2, 32, 47, 32, C('wine', 1)); c.rect(2, 35, 47, 35, C('wine', 3)); c.rect(2, 36, 47, y1, C(OAK, 2)); c.rect(2, 36, 47, 37, C(OAK, 0)); c.rect(2, 41, 47, 41, C(OAK, 0)); c.rect(2, 42, 47, 42, C(OAK, 3)); c.rect(2, y1, 47, y1, C(OAK, 0)); strokes(c, 3, 38, 46, y1 - 1, 9, 24, (5, 12), .3)
    for x in range(3, 46, 8):                                                 # the cloth over the edge
        c.rect(x, 36, x + 3, 37, C('wine', 2)); c.rect(x + 1, 38, x + 2, 38, C('wine', 1)); c.rect(x, 36, x, 37, C('wine', 3))
    lay(c, lambda n: n.map(3, 12, ANCHOR, {**K, '3': C('hide', 3), '2': C('hide', 2), '1': C('hide', 1), '4': C('hide', 4)}))
    c.rect(23, 14, 24, 33, C(IRON, 3)); c.rect(24, 14, 24, 33, C(IRON, 1)); c.rect(20, 32, 27, 33, C(OAK, 3)); c.rect(20, 33, 27, 33, C(OAK, 1))
    lay(c, lambda n: n.map(18, 21, ['99.......99', '98777777787', '.7.......7.'], K))      # its two arms, no letters left on them
    lay(c, lambda n: n.map(17, 1, COCK, K))

    def harp(n):
        for (a, b), (d, e) in (((32, 13), (34, 16)), ((34, 16), (42, 32))):  # the box, its pillar, the neck between them
            for k in range(3):
                n.line(a + k, b, d + k, e, C('chestnut', (4, 3, 1)[k]))
        n.rect(43, 9, 43, 32, C('chestnut', 4)); n.rect(44, 9, 44, 32, C('chestnut', 2))
        for x, y in ((32, 12), (33, 10), (34, 9), (36, 9), (38, 10), (40, 10), (42, 8), (43, 6)):
            n.rect(x, y, x + 1, y + 2, C('chestnut', 3)); n.dot(x, y, C('chestnut', 4)); n.dot(x + 1, y + 2, C('chestnut', 1))
        n.map(43, 3, ['99.', '998', '.87'], K)
        n.rect(39, 32, 45, 33, C('chestnut', 2)); n.rect(39, 32, 45, 32, C('chestnut', 4))
    lay(c, harp)
    for x, n in ((38, 10), (41, 16)):
        c.rect(x, 13, x, 13 + n, C('gilt', 3))
    c.map(35, 12, ['8.', '8.', '.8', '8.'], K)                                  # one that has let go
    for x in (2, 46):                                                         # the rope
        c.rect(x, 29, x + 1, y1, C('gilt', 2)); c.rect(x + 1, 29, x + 1, y1, C('gilt', 0)); c.rect(x - 1, 27, x + 2, 29, C('gilt', 3)); c.rect(x + 1, 29, x + 2, 29, C('gilt', 1)); c.dot(x, 27, C('gilt', 4)); c.rect(x - 1, y1, x + 2, y1, C('gilt', 1))
    for x in range(4, 46):
        y = 32 + int(round(5.4 * np.sin((x - 3) / 43 * np.pi)))
        c.rect(x, y, x, y + 1, C('madder', 3 if x % 4 < 2 else 2)); c.dot(x, y + 2, C('madder', 0))
    return stand(c, 3, 1)


def buckets():
    """A gross of them, one in the other, up to where he stopped; it has begun to lean."""
    c, yy, xx, cx, y1 = piece(1, 1, 24, 3)
    shade = lambda f: 4 if f < -.62 else 3 if f < .05 else 2 if f < .6 else 1

    def one(n, x, y, high):                                                   # its rim on row `y`; the lowest alone shows its whole side
        for j in range(high):
            half = 6.5 - j * .2
            for i in range(round(x - half), round(x + half)):
                n.dot(i, y + 2 + j, C('tar', shade((i - x + .5) / half)))
        n.rect(x - 7, y, x + 6, y + 1, C('tar', 3)); n.rect(x - 7, y, x + 2, y, C('tar', 5)); n.rect(x + 3, y, x + 6, y, C('tar', 4)); n.rect(x - 7, y + 1, x + 6, y + 1, C('tar', 2))
    for k, by in enumerate((0, 0, 0, 1, 1, 0, -1)):
        lay(c, lambda n: one(n, cx + by, y1 - 11 - k * 4, 10 if k == 0 else 3))
    for x, t in ((cx - 7, 4), (cx + 5, 2)):                                   # the lowest one's ears
        c.rect(x, y1 - 9, x + 1, y1 - 7, C(IRON, t)); c.dot(x, y1 - 8, C(IRON, 0))
    x, y = cx - 1, y1 - 36                                                    # into the last, and its handle down
    c.fill(ellipse(c.h, c.w, x - .5, y, 6.8, 2), 'tar', 5); c.fill(ellipse(c.h, c.w, x - .5, y + .4, 5.3, 1.2), 'ink', 0); c.fill(ellipse(c.h, c.w, x + 1, y + .9, 3, .6), 'tar', 1)
    lay(c, lambda n: [n.dot(round(a), round(b), C('hide', 3) if abs(a - x) < 2.5 else C(IRON, 4)) for a, b in arc(x - .5, y, 7, 12, 168, 40, -.8)], line=('tar', 0))
    return stand(c, 1, 1)


# ---- Hilda's: the second fire

LOGS = {q: C('hide', int(q)) for q in '1234'}


def forge_second(frame):
    """The new one: a hood of beaten plate on a copper band, a mouth wide enough for a ploughshare, and a ploughshare in it. Its wood lies dry under it."""
    c, yy, xx = canvas(52, 58)
    foot = 55
    lean = np.clip(15 - (yy - 7) * .9, 0, 15)
    hood = (yy >= 7) & (yy <= 24) & (xx >= 1 + lean) & (xx <= 50 - lean)
    c.fill(hood, IRON, 2); c.fill(hood & (xx < 21 - (24 - yy) * .1), IRON, 3); c.fill(hood & (xx > 50 - lean - 7), IRON, 1); c.fill(hood & (xx < 1 + lean + 2), IRON, 4)
    for a, b in ((22, 17), (30, 35)):                                         # where its plates are lapped and riveted
        c.line(a, 8, b, 23, C(IRON, 0)); c.line(a + 1, 8, b + 1, 23, C(IRON, 4))
        for k in range(1, 5):
            c.dot(a + (b - a) * k / 5 - 2, 8 + 3 * k, C(IRON, 4))
    c.rect(18, 1, 33, 8, C(IRON, 2)); c.rect(18, 1, 19, 8, C(IRON, 4)); c.rect(20, 1, 24, 8, C(IRON, 3)); c.rect(31, 1, 33, 8, C(IRON, 1)); c.rect(17, 6, 34, 7, C('copper', 3)); c.rect(17, 6, 28, 6, C('copper', 4)); c.rect(17, 8, 34, 8, C('copper', 1))
    c.rect(1, 22, 50, 25, C('copper', 2)); c.rect(1, 22, 50, 22, C('copper', 4)); worn(c, 1, 50, 22, 7, 7); c.rect(1, 25, 50, 25, C('copper', 0)); c.rect(44, 23, 50, 24, C('copper', 1))
    for x in range(4, 50, 6):
        c.dot(x, 23, C('copper', 5)); c.dot(x, 24, C('copper', 0))
    ashlar(c, 2, 26, 49, foot, 93, 3, 7, 13)
    c.shade((xx >= 46) & (yy > 25), -1)
    mouth = (xx >= 6) & (xx <= 45) & (yy >= 26) & (yy <= 37)
    c.fill(mouth, 'ink', 0)
    q = np.hypot((xx - 25) / 22, (yy - 38) / 14) + (noise(c.h, c.w, 4, 19) - .5) * .25
    for r, t in ((1.0, 0), (.76, 1), (.5, 2)):
        m = mouth & (q < r)
        c.fill(m, 'ember', t); c.glow = np.where(m, C('ember', t), c.glow)
    coals(c, 8, 43, 31, 37, frame, 45, 1.2)
    fire(c, 15, 34, frame, .58); fire(c, 34, 34, frame + 2, .66)
    for x, y, row in ((19, 30, '2233'), (19, 31, '122333'), (20, 32, '112233'), (22, 33, '11222')):   # the share, white at its point
        for i, ch in enumerate(row):
            c.dot(x + i, y, C('flame', int(ch))); c.glow[y, x + i] = C('flame', int(ch))
    c.rect(1, 38, 50, 40, C(S, 4)); c.rect(1, 38, 50, 38, C(S, 5)); worn(c, 1, 50, 38, 15); c.rect(1, 40, 50, 40, C(S, 2)); c.rect(1, 41, 50, 41, C(S, 0))
    for x in (11, 24, 38):
        c.rect(x, 39, x, 40, C(S, 2))
    store = (xx >= 11) & (xx <= 40) & (yy >= 44) & (yy <= 53) & ~((yy == 44) & ((xx < 13) | (xx > 38)))
    c.fill(grow(store) & ~store, S, 2); c.fill(store, 'ink', 0)
    for x, y in ((12, 48), (18, 48), (24, 48), (30, 48), (35, 48), (15, 45), (27, 45)):
        lay(c, lambda n: n.map(x, y, LOG, LOGS), line=('cocoa', 0))
    c.rect(2, foot, 49, foot, C(S, 0))
    lay(c, lambda n: n.map(44, 42, ['.dc.', '.dc.', '.dc.', 'd..b', 'd..b', 'd..b', 'd..b', '.d.b'], K), line=(S, 0))
    return c


def rack_finished():
    """Finished, each with the slip of whoever fetches it on market day. The swords are in front; the hinges pay for them."""
    c, yy, xx, cx, y1 = piece(3, 1, 23)
    for x in (2, 45):
        leg(c, x, 2, y1, 3, T, 2); c.rect(x - 1, y1 - 1, x + 3, y1, C(T, 1)); c.rect(x - 1, y1 - 1, x + 3, y1 - 1, C(T, 3))
    c.rect(5, 6, 44, 21, C(OAK, 0)); c.rect(5, 6, 44, 6, C('ink', 0))
    for x in range(10, 44, 7):
        c.rect(x, 7, x, 21, C('ink', 0))
    c.rect(1, 2, 48, 5, C(T, 3)); c.rect(1, 2, 48, 2, C(T, 4)); worn(c, 1, 48, 2, 33); c.rect(1, 5, 48, 5, C(T, 1))
    c.rect(4, 22, 45, 24, C(T, 3)); c.rect(4, 22, 45, 22, C(T, 4)); worn(c, 4, 45, 22, 35); c.rect(4, 24, 45, 24, C(T, 0))
    for x in (7, 14):
        lay(c, lambda n: n.map(x, 7, SWORD[::-1], STEEL), line=('ink', 0))
    lay(c, lambda n: n.map(20, 7, ['......ihhh.', '...ihhhggg.', '..ihhgg..g.', '.ihhg....2.', 'ihg......3.', 'ig.......2.', 'g.......32.', '........3..', '.......32..', '.......3...', '......32...', '......2....'], STEEL), line=('ink', 0))   # a scythe
    lay(c, lambda n: n.map(32, 7, SHIELD, HIDES), line=('ink', 0))
    for x, y in ((8, 11), (15, 12), (29, 13), (41, 14)):                       # the slips
        c.map(x, y, ['sr', 'sr', 'rq'], K)
    c.rect(4, 32, 45, 34, C(T, 2)); c.rect(4, 32, 45, 32, C(T, 4)); c.rect(4, 34, 45, 34, C(T, 0))
    for x in (6, 13, 20):                                                     # horseshoes, by the set
        lay(c, lambda n: n.map(x, 26, ['.dccb.', 'dc..bb', 'd....b', 'd....b', 'dd..bb'], K), line=('ink', 0))
    lay(c, lambda n: n.map(28, 26, ['ddddddc...', 'dckccckcb.', 'dcccccckcb', 'dcbbbbbb..', 'dc........'], K), line=('ink', 0))          # a gate's hinge
    lay(c, lambda n: n.map(39, 25, ['.ddc.', 'dcccb', 'dccbb', 'dccbb', 'dcbbb', '.bbb.'], K), line=('ink', 0))
    return stand(c, 3, 1)


def bench_apprentice():
    """The apprentice's own. On its board their first horseshoe, which fits no horse; their nails, each straighter than the last; what they mean to make one day. Supper is in the cloth."""
    c, yy, xx, cx, y1 = piece(2, 1, 25)
    x1 = 31
    c.rect(4, 2, 29, 19, C('hide', 3)); c.rect(4, 2, 29, 2, C('hide', 4)); c.rect(4, 2, 4, 19, C('hide', 4)); c.rect(29, 3, 29, 19, C('hide', 1)); c.rect(4, 10, 29, 10, C('hide', 2)); strokes(c, 5, 3, 28, 18, 41, 40, (5, 12), .2)
    lay(c, lambda n: n.map(6, 4, ['.dcc..', 'dc.bb.', 'd...bb', 'dd...b', '.d..bb', '.dc...'], K), line=('hide', 0))
    for i, bent in enumerate((['d.', 'cc', '.c', 'c.', 'b.'], ['d.', 'c.', '.c', '.b', '.b'], ['dd', 'c.', 'c.', 'b.', 'b.'])):
        c.map(14 + i * 3, 4, bent, K)
    lay(c, lambda n: (n.rect(23, 4, 27, 12, C('ivory', 3)), n.rect(23, 4, 27, 4, C('ivory', 4)), n.rect(25, 5, 25, 10, C('soot', 1)), n.rect(24, 9, 26, 9, C('soot', 1))), line=('hide', 1))
    lay(c, lambda n: n.map(8, 11, ['dddcc', 'dcccb', '..3..', '..3..', '..2..', '..2..', '..2..'], K), line=('hide', 0))
    c.rect(5, 27, x1 - 3, y1 - 1, C(T, 0))
    for x in (3, x1 - 5):
        leg(c, x, 25, y1, 4, 'hide', 3)
    c.rect(4, y1 - 5, x1 - 2, y1 - 4, C('hide', 3)); c.rect(4, y1 - 5, x1 - 2, y1 - 5, C('hide', 4)); c.rect(4, y1 - 3, x1 - 2, y1 - 3, C(T, 0))
    for x, n in ((9, 9), (10, 7)):                                            # bar stock, short ends of it
        c.rect(x, y1 - 7 + (x - 9), x + n, y1 - 7 + (x - 9), C(IRON, 3 + (x > 9)))
    top(c, 2, 18, x1, 23, 91, 3, 'hide', 4)
    lay(c, lambda n: n.map(14, 15, ['yyyyyyx', '.dddcb.', '..cb...', '.dcbb..'], K), line=('hide', 1))    # an anvil the size of a hand
    lay(c, lambda n: n.map(22, 14, ['..F.F..', '...G...', '.GHGHG.', 'GHsHsGF', 'HGHGHGF', 'GsGsGFF', '.GFGFF.'], K), line=('hide', 1))
    c.rect(5, 20, 9, 21, C('gilt', 1)); c.rect(5, 20, 8, 20, C('gilt', 3)); f = candle(c, 7, 19, 4)
    return stand(c, 2, 1, flame=f)


def coal_bin():
    """Blackiron's best, by the cart: the shovel stands up in it by itself."""
    c, yy, xx, cx, y1 = piece(1, 1, 10)
    heap = (yy <= 17) & (yy >= 8 + np.abs(xx - 8) * .55 + (noise(c.h, c.w, 3, 61) - .5) * 3) & (xx >= 3) & (xx <= 14)
    c.fill(heap, 'char', 1); c.fill(heap & (noise(c.h, c.w, 2.4, 62) > .55), 'char', 2); c.fill(heap & ~move(heap, 0, 1), 'char', 3); c.fill(heap & (noise(c.h, c.w, 2.4, 63) < .3), 'char', 0)
    lay(c, lambda n: (n.line(10, 10, 13, 1, C('hide', 3)), n.line(11, 10, 14, 1, C('hide', 1)), n.rect(12, 1, 15, 1, C('hide', 4))), line=('char', 0))
    slats(c, 2, 16, 15, y1, 63, T, 2, (3, 5)); c.rect(2, 15, 15, 16, C(T, 3)); c.rect(2, 15, 15, 15, C(T, 4)); c.rect(2, y1, 15, y1, C(T, 0)); c.rect(2, 21, 15, 21, C(IRON, 2)); c.rect(2, 21, 6, 21, C(IRON, 4))
    for x, y in ((4, 14), (8, 14), (12, 14)):
        c.rect(x, y, x + 1, y, C('char', 3))
    return stand(c, 1, 1)


def pier(frame):
    """What is left of Hilda's east wall at its front end, squared and capped; a lantern on it, and the height of a horse's back worn smooth."""
    c, yy, xx, cx, y1 = piece(1, 1, 42, 5)
    for k, y in enumerate(range(8, y1 - 4, 7)):
        w, y2 = (6 if k % 2 == 0 else 5), min(y + 6, y1 - 4)
        c.rect(cx - w, y, cx + w - 1, y2, C(S, 3)); c.rect(cx - w, y, cx + w - 2, y, C(S, 5)); c.rect(cx - w, y, cx - w, y2, C(S, 4)); c.rect(cx + w - 2, y + 1, cx + w - 1, y2, C(S, 1)); c.rect(cx - w, y2, cx + w - 1, y2, C(S, 1))
    c.rect(cx - 4, 24, cx - 1, 27, C(S, 4)); c.rect(cx - 3, 31, cx, 33, C(S, 4))
    c.rect(cx - 8, 3, cx + 7, 7, C(S, 3)); c.rect(cx - 8, 3, cx + 6, 3, C(S, 5)); c.rect(cx - 8, 3, cx - 8, 6, C(S, 4)); c.rect(cx + 6, 4, cx + 7, 7, C(S, 1)); c.rect(cx - 8, 7, cx + 7, 7, C(S, 1)); c.rect(cx - 6, 8, cx + 5, 8, C(S, 0))
    c.rect(cx - 7, y1 - 4, cx + 6, y1, C(S, 2)); c.rect(cx - 7, y1 - 4, cx + 5, y1 - 4, C(S, 4)); c.rect(cx - 7, y1 - 3, cx - 6, y1 - 1, C(S, 3)); c.rect(cx + 5, y1 - 3, cx + 6, y1, C(S, 1)); c.rect(cx - 7, y1, cx + 6, y1, C(S, 0))
    c.rect(cx + 6, 18, cx + 9, 18, C(IRON, 4)); c.rect(cx + 5, 19, cx + 9, 19, C(IRON, 1))
    lay(c, lambda n: lantern(n, cx + 6, 20, frame))
    return c, [cx + 9, 26]


# ---- Vex's: the glasshouse

BARS = (1, 25, 49, 73, 94)                                                    # its posts, in the picture


def glass_wall_vex():
    """Four lights of old panes in green paint, over a kerb: the sky, the tops of the lane's trees. One pane is a plank since the plant leant on it, and the plant goes on along the ridge."""
    c, yy, xx = canvas(98, 34)
    pane = (xx >= 1) & (xx <= 96) & (yy >= 2) & (yy <= 22)
    soft = yy + (noise(34, 98, 40, 15, 9) - .5) * 7
    c.fill(pane, 'ice', np.where(soft < 9, 3, 4))
    for x, y, rx, ry in ((16, 8, 9, 2.4), (23, 6, 7, 2.6), (62, 9, 10, 2.2), (55, 7, 6, 2)):
        c.fill(ellipse(34, 98, x, y, rx, ry) & pane, 'ice', 5)
    g = rng(83)
    for k in range(13):
        x, r = k * 8 + int(g.integers(-2, 3)), int(g.integers(4, 7))
        crown = ellipse(34, 98, x, 23 - int(g.integers(0, 3)), r, r * .85) & pane
        c.fill(crown, 'deep', 4); c.fill(crown & ~move(crown, 1, 1), 'deep', 5); c.fill(crown & (yy > 20), 'deep', 3)
    sky = pane & (c.c // 8 == RAMP['ice'])
    c.glow = np.where(sky, np.where(yy < 11, C('blue', 1), C('blue', 0)), np.where(pane, C('ink', 2), c.glow))
    moon = ellipse(34, 98, 37, 8, 3.3, 3.3)
    c.glow = np.where(moon & sky, C('pallor', 5), c.glow); c.glow = np.where(ellipse(34, 98, 38.4, 9, 1.3, 1.3) & sky, C('pallor', 4), c.glow)
    for x, y in ((6, 5), (14, 12), (21, 8), (45, 13), (53, 6), (66, 11), (69, 5)):
        if sky[y, x]:
            c.glow[y, x] = C('blue', 4)
    for a, b in zip(BARS, BARS[1:]):
        for i in range(3):                                                    # three panes across, two high, no two of one glass
            x0 = a + 3 + i * 7
            for y0, y2 in ((4, 11), (13, 21)):
                t, one = g.random(), (xx >= x0) & (xx < x0 + 6) & (yy >= y0) & (yy <= y2)
                c.c = np.where(one & sky, shift(c.c, 1 if t < .2 else -1 if t > .8 else 0), c.c)
                if .3 < t < .55:
                    for k in range(4):
                        c.c[y0 + 1 + k, x0 + 4 - k] = C('ice', 5); c.glow[y0 + 1 + k, x0 + 4 - k] = C('blue', 2)
            if i:
                c.rect(x0 - 1, 3, x0 - 1, 21, C('deep', 2))
        c.rect(a, 12, b, 12, C('deep', 2))
    lay(c, lambda n: (n.rect(59, 13, 65, 20, C('hide', 3)), n.rect(59, 13, 65, 13, C('hide', 4)), n.rect(59, 17, 65, 17, C('hide', 1)), n.dot(60, 15, C('hide', 0)), n.dot(64, 15, C('hide', 0)), n.dot(60, 19, C('hide', 0)), n.dot(64, 19, C('hide', 0))), line=('deep', 0))
    for y, t in ((1, 4), (2, 3), (3, 1), (22, 4), (23, 2), (24, 1)):
        c.rect(1, y, 96, y, C('deep', t))
    for x in BARS:
        c.rect(x, 1, x + 2, 24, C('deep', 2)); c.rect(x, 1, x, 24, C('deep', 4)); c.rect(x + 2, 2, x + 2, 24, C('deep', 0))
    ashlar(c, 1, 25, 96, 32, 149, 3, 8, 19)
    c.rect(1, 25, 96, 25, C(S, 5)); c.rect(1, 26, 96, 26, C(S, 4)); c.rect(1, 27, 96, 27, C(S, 1)); c.rect(1, 32, 96, 32, C(S, 0))
    for _ in range(9):
        x, y = int(g.integers(3, 88)), int(g.integers(28, 32)); c.rect(x, y, x + int(g.integers(1, 5)), y, C('moss', 2))
    sag = lambda x: 4 + int(round(1.6 * np.sin(x / 9.0)))
    for x in range(24, 97):                                                   # the plant's stem, along the ridge
        c.rect(x, sag(x), x, sag(x) + 1, C('moss', 3)); c.dot(x, sag(x) + 2, C('moss', 1))
    for x, dx, dy, half, t in ((90, -7, 13, 3.0, 2), (80, -9, 9, 2.7, 3), (69, -6, 11, 2.7, 2), (58, -9, 6, 2.4, 3), (47, -5, 9, 2.3, 2), (36, -8, 6, 2.1, 3)):
        lay(c, lambda n: _blade(n, ((x, sag(x)), (x - 1, sag(x) + dy * .7), (x + dx, sag(x) + dy)), half, 'pine', t), line=('pine', 0))
    lay(c, lambda n: n.map(21, 6, ['..43..', '.4332.', '43X32.', '43XW21', '.3XW2.', '..V2..'], {**K, **{q: C('pine', int(q)) for q in '1234'}}), line=('pine', 0))      # its one bud, shut
    return c, {'foot': [49, 33], 'hung': True, 'cells': [6, 0], 'panes': [1, 2, 74, 21], 'shafts': [13, 37, 61], 'reach': 84, 'moon': True}


def plant_great():
    """It was given a pot its size, in spring. Nobody has asked it to stop."""
    c, yy, xx, cx, y1 = piece(1, 1, 41, 9)
    G, tie = 'pine', {'a': C('ivory', 3), 'b': C('ivory', 1)}
    leaf = lambda pts, half, t: lay(c, lambda n: _blade(n, pts, half, G, t), line=(G, 0))
    for pts, half in ((((cx, 38), (cx + 7, 22), (cx + 15, 29)), 4.2), (((cx, 30), (cx - 7, 15), (cx - 16, 23)), 4.2), (((cx, 20), (cx + 7, 6), (cx + 15, 13)), 3.8), (((cx, 12), (cx - 6, 4), (cx - 15, 9)), 3.2)):
        leaf(pts, half, 1)
    rod(c, [(cx, y1 - 10), (cx + 1, y1 - 22), (cx - 1, y1 - 32), (cx + 1, 12), (cx - 2, 7), (cx - 12, 5), (cx - 18, 5)], 2.2, 'moss', 2)
    for x, y in ((cx - 2, 42), (cx - 1, 37), (cx - 2, 31), (cx - 2, 26), (cx - 1, 20), (cx, 15)):      # where leaves have been
        c.rect(x, y, x + 3, y, C('moss', 1)); c.rect(x, y + 1, x + 2, y + 1, C('moss', 3))
    c.rect(cx + 4, 8, cx + 4, y1 - 9, C('hide', 4)); c.rect(cx + 5, 8, cx + 5, y1 - 9, C('hide', 1))             # its stake, and what ties it
    for y in (17, 28, 39):
        c.map(cx - 2, y, ['aaaaaaa.', '.bbbbbba', '......a.'], tie)
    for pts, half in ((((cx, 44), (cx - 9, 31), (cx - 16, 43)), 4.4), (((cx, 35), (cx + 9, 29), (cx + 15, 42)), 4.0), (((cx, 23), (cx - 8, 21), (cx - 15, 34)), 3.6)):
        leaf(pts, half, 3)
    pot = (yy >= y1 - 9) & (yy <= y1) & (np.abs(xx - cx + .5) <= 6.4 - (yy - y1 + 9) * .2)
    c.fill(pot, 'rust', np.select([xx < cx - 4, xx < cx + 1, xx < cx + 4], [4, 3, 2], 1)); c.fill(pot & (yy == y1), 'rust', 0)
    c.rect(cx - 7, y1 - 11, cx + 6, y1 - 9, C('rust', 3)); c.rect(cx - 7, y1 - 11, cx + 5, y1 - 11, C('rust', 4)); c.rect(cx - 7, y1 - 9, cx + 6, y1 - 9, C('rust', 1)); c.rect(cx + 4, y1 - 11, cx + 6, y1 - 10, C('rust', 2)); c.rect(cx - 5, y1 - 11, cx + 4, y1 - 11, C('soil', 1))
    c.line(cx - 2, y1 - 8, cx, y1 - 4, INK); c.line(cx, y1 - 4, cx - 2, y1, INK); c.rect(cx - 6, y1 - 5, cx + 5, y1 - 5, C(IRON, 3)); c.rect(cx - 6, y1 - 4, cx + 5, y1 - 4, C(IRON, 1))  # it has burst it, and been hooped
    c.map(cx - 1, y1 - 3, ['.43', '43.', '3..', '.3.'], {q: C('hide', int(q)) for q in '34'})
    return stand(c, 1, 1)


def still_small(frame):
    """For what may not wait for the other: a copper egg on three legs, a wick, a bottle that fills by the drop."""
    c, yy, xx, cx, y1 = piece(1, 1, 13, 1)
    for a, b in ((4, 2), (8, 8), (11, 13)):
        c.line(a, 19, b, y1, C(IRON, 3)); c.line(a + 1, 19, b + 1, y1, C(IRON, 1))
    c.rect(6, y1 - 2, 9, y1, C('gilt', 1)); c.rect(6, y1 - 2, 8, y1 - 2, C('gilt', 3)); fire(c, 7.5, y1 - 3, frame, .3)
    c.rect(2, 19, 13, 20, C(IRON, 3)); c.rect(2, 20, 13, 20, C(IRON, 1))
    ball(c, 7.5, 14, 5.6, 5, 'copper', (4, 3, 2, 1)); c.map(5, 12, ['.55', '55.'], {'5': C('copper', 5)}); c.rect(3, 15, 12, 15, C('copper', 1))
    rod(c, [(7.5, 9), (8, 5), (11, 3), (15, 6), (15.5, 14)], 1.1, 'copper', 3)
    lay(c, lambda n: n.map(13, 17, ['.33.', '.zy.', 'zyyx', 'zLLl', 'yLll', 'LLll', '.ll.'], {**K, '3': C('hide', 3), 'L': (C('gloom', 3), C('gloom', 4)), 'l': (C('gloom', 2), C('gloom', 3))}), line=(IRON, 0))
    return c


def everything():
    forges = [forge_second(i) for i in range(4)]
    out = {'shop_2': grown('shop', odo_wall, odo_floor, 'timber', 'timber'), 'smith_2': grown('smith', hilda_wall, hilda_floor, 'stone', 'stone'),
           'alchemist_2': grown('alchemist', vex_wall, vex_floor, 'timber', 'stone', True)}
    out.update({f.__name__: f() for f in (shelf_rail, counter_lanterns, oddities, buckets, rack_finished, bench_apprentice, coal_bin, glass_wall_vex, plant_great)})
    out['forge_hearth_2'] = stand(forges, 3, 1, burns='hearth', flame=[24, 34], smoke=[25, 2])
    for name, draw in (('post_pier', pier), ('post_oak', post_oak), ('post_oak_ivy', lambda i: post_oak(i, True))):
        burning = [draw(i) for i in range(4)]
        out[name] = stand([c for c, _ in burning], 1, 1, flame=burning[0][1])
    out['still_small'] = stand([still_small(i) for i in range(4)], 1, 1, burns='fire', flame=[7, 25])
    return out


if __name__ == '__main__':
    pack('wings', everything(), sys.argv[1] if len(sys.argv) > 1 else WORLD)
