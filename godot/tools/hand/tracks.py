"""What Hortense's story leaves about: small prints, a sausage somebody dropped, and the cart that lost its wheel with everything that got
out of it. python -B tracks.py [folder] packs assets/world/tracks.png, _lit.png and .json. The game lays them: scripts/features/tracks/."""
import sys
from places_matter import *
from places_ways import tuft
from things_village import crate_box, grain, nail, straw, wheel

O = 'oak'
G = 66                                                        # the ground the cart stands on
LEAN = .11                                                    # how far it goes down towards the wheel it hasn't got


def within(n, x0, y0, x1, y1):
    yy, xx = np.mgrid[0:n.h, 0:n.w]
    return (xx >= x0) & (xx <= x1) & (yy >= y0) & (yy <= y1)


def leaning(n):
    """The whole of `n` let down column by column, as the axle is."""
    for x in range(n.w):
        by = int(round((x - 30) * LEAN))
        for a in (n.c, n.glow):
            col = np.roll(a[:, x], by)
            if by > 0:
                col[:by] = -1
            elif by < 0:
                col[by:] = -1
            a[:, x] = col


def leaned(c, draw):
    n = Cel(c.w, c.h)
    draw(n)
    leaning(n)
    ink(n)
    c.put(n, 0, 0)


def dealer_cart(frame=0, mended=False):
    """Painted once a year until the year it wasn't. It carries what other people were sorry they bought.
    `mended`: as it stands in her meadow (drill.py), on two wheels, its shutter up, its crates sold for what was in them."""
    c, yy, xx = canvas(104, 84)
    x0, x1, floor = 20, 80, G - 15

    def under(n):                                             # as dark as two small ones could wish
        m = (xx > x0 + 3) & (xx < x1 - 1) & (yy > floor - 3) & (yy <= G - 1)
        n.fill(m, 'ink', 0)
        n.fill(m & (yy > G - 3) & ((xx + yy) % 3 == 0), 'moss', 1)
    lay(c, under)

    def body(n):
        side = within(n, x0, 25, x1, floor)
        cols = (xx - x0) // 6
        old = np.array([3, 2, 3, 3, 2, 3, 2, 2, 3, 2, 3])[np.clip(cols, 0, 10)]
        n.fill(side, 'moss', old)
        n.fill(side & ((xx - x0) % 6 == 0), 'moss', 1); n.fill(side & ((xx - x0) % 6 == 1), 'moss', old + 1)
        worn = side & (noise(n.h, n.w, 6, 11, 9) > .66) & (yy > 34)
        n.fill(worn & ((xx - x0) % 6 > 1), O, 2 + (yy < 44))  # where the paint has given up
        n.shade(side & (yy < 29), -1)
        # The cage's side: bars, the dark, the straw, and its little gate hanging by one hinge.
        n.rect(x0 + 5, 29, x0 + 29, floor - 4, C(O, 1)); n.rect(x0 + 6, 30, x0 + 28, floor - 5, C('ink', 0))
        straw(n, x0 + 6, x0 + 28, floor - 5, 5)
        for x in range(x0 + 9, x0 + 18, 4):
            n.rect(x, 30, x, floor - 6, C('blackiron', 3)); n.dot(x, 31, C('blackiron', 4))
        n.rect(x0 + 5, 28, x0 + 29, 29, C(O, 4)); n.rect(x0 + 5, 29, x0 + 29, 29, C(O, 2))
        # The other end: a shutter, shut, with a horseshoe nailed on for luck.
        n.rect(x0 + 35, 30, x0 + 54, floor - 6, C(O, 2)); n.rect(x0 + 35, 30, x0 + 54, 30, C(O, 4)); n.rect(x0 + 35, 30, x0 + 35, floor - 6, C(O, 4))
        for x in (x0 + 41, x0 + 48):
            n.rect(x, 31, x, floor - 6, C(O, 1)); n.rect(x + 1, 31, x + 1, floor - 6, C(O, 3))
        n.rect(x0 + 36, 33, x0 + 53, 34, C('blackiron', 2)); n.rect(x0 + 36, 33, x0 + 50, 33, C('blackiron', 3))
        n.map(x0 + 42, 37, ['.aab.', 'a...b', 'a...b', 'a...b', 'a...b'], {'a': C('blackiron', 4), 'b': C('blackiron', 2)})
        if mended:
            wares(n, x0 + 35, 30, x0 + 54, floor - 6)
            for x, y in ((x0 + 1, 41), (x0 + 30, 32)):        # new boards over the worst of it
                n.rect(x, y, x + 5, y + 4, C('straw', 3)); n.rect(x, y, x + 5, y, C('straw', 4)); n.rect(x, y + 4, x + 5, y + 4, C(O, 2)); nail(n, x + 1, y + 2); nail(n, x + 4, y + 2)
        for x, t in ((x0 - 1, 4), (x0 + 31, 3), (x1 - 1, 3)):
            n.rect(x, 24, x + 2, floor + 1, C(O, t)); n.rect(x + 2, 24, x + 2, floor + 1, C(O, t - 2)); nail(n, x + 1, 27); nail(n, x + 1, floor - 2)
        plank(n, x0 - 3, floor, x1 + 3, floor + 3, 3, O)
        grain(n, within(n, x0, floor + 1, x1, floor + 1), 4, 1)
    leaned(c, body)

    def gate(n):                                              # it swings open, and nobody has shut it since
        if mended:
            return
        n.rect(x0 + 24, 34, x0 + 33, 35, C(O, 4)); n.rect(x0 + 24, floor - 5, x0 + 33, floor - 4, C(O, 3))
        for x in range(x0 + 24, x0 + 34, 3):
            n.rect(x, 34, x, floor - 4, C('blackiron', 3))
        n.rect(x0 + 33, 33, x0 + 34, floor - 3, C(O, 3))
    leaned(c, gate)

    def roof(n):
        half = (x1 - x0) / 2 + 5
        mid = (x0 + x1) / 2
        u = (xx - mid) / half
        top = 9 + np.round(np.abs(u) ** 2.4 * 9)
        low = 25 + np.where((xx - 14) % 8 < 6, 1, 0)          # its hem is cut in tongues
        m = (np.abs(u) <= 1) & (yy >= top) & (yy <= low)
        band = ((xx - 14) // 8) % 2 == 0
        t = 4 - (yy > top + 6) - (yy > top + 12) + (yy < top + 2) - (u > .55) * 1
        t = creased(t, n, 28, 14, ((96, 11), (70, 9)))
        t = creased(t, n, 60, 13, ((108, 12), (82, 10)))
        t = np.clip(t, 1, 5)
        n.fill(m & band, 'wine', np.clip(t, 1, 4)); n.fill(m & ~band, 'silt', t)
        n.fill(m & (yy >= 23) & (yy == low), 'ink', 1)
        patch(n, 45, 13, 8, 6, 'straw', 3, .15)
        if mended:
            patch(n, 62, 15, 9, 6, 'slate', 3, -.1)
        n.fill(m & (noise(n.h, n.w, 7, 23, 5) > .74) & (yy < 16), 'moss', 3)
    leaned(c, roof)

    if mended:
        return on_its_wheels(c, x0, x1, floor, frame)
    # The good wheel, and where the other should be: the axle on two flat stones.
    lay(c, lambda n: rod(n, [(66, floor + 7), (76, floor + 9)], 1.5, O, 2))
    for x, y, w, t in ((66, G - 3, 13, 2), (68, G - 6, 10, 3)):
        lay(c, lambda n: (n.rect(x, y, x + w, y + 2, C('ash', t)), n.rect(x + 1, y, x + w - 2, y, C('ash', t + 1)), n.rect(x + 2, y + 2, x + w, y + 2, C('ash', t - 1))))
    lay(c, lambda n: wheel(n, 32, G - 10, 9.6, 8, new=3))

    def lost(n):                                              # it lies where it fell, short of a third of itself
        wheel(n, 89, G - 8, 8.4, 8)
        gone = poly(n.h, n.w, [(89, G - 8), (84, G - 22), (102, G - 20), (100, G - 9)])
        n.c[gone] = -1
        n.rect(88, G - 9, 90, G - 7, C(O, 4)); n.dot(89, G - 8, C('blackiron', 1))
    lay(c, lost)
    lay(c, lambda n: rod(n, [(84, G + 1), (94, G + 3)], 1, O, 3)); lay(c, lambda n: rod(n, [(76, G + 4), (82, G + 2)], 1, O, 2))
    # What hangs off its front: the lantern, and a cage a bird has thought better of.
    lay(c, lambda n: rod(n, [(x0 - 1, 25), (x0 - 9, 24)], 1, O, 3))
    lantern(c, x0 - 14, 26, frame)
    lay(c, lambda n: rod(n, [(x0 - 1, floor + 1), (6, G - 1)], 1.2, O, 3))         # the shaft; the mule has gone home
    c.c[G + 6:] = -1
    for k, x in enumerate((22, 40, 47, 58, 73, 97)):
        tuft(c, x, G + (x > 90), k + 2)
    ink(c)
    return c


def wares(n, x0, y0, x1, y1):
    """Her shutter up: a shelf of leads, a bowl, a brush, and what was promised as a bone."""
    n.rect(x0, y0, x1, y1, C(O, 1)); n.rect(x0 + 1, y0 + 1, x1 - 1, y1 - 1, C('ink', 0))
    n.rect(x0 + 1, y0 + 9, x1 - 1, y0 + 9, C(O, 4)); n.rect(x0 + 1, y0 + 10, x1 - 1, y0 + 10, C(O, 2))
    for x, ramp in ((x0 + 3, 'wine'), (x0 + 7, 'slate')):     # leads, hung up by the handle
        n.map(x, y0 + 2, ['aa.', 'a.a', 'a.a', '.a.', '.a.', '.a.'], {'a': C(ramp, 4)})
    n.map(x0 + 12, y0 + 5, ['.ww.', 'wwww', 'vvvv', '.vv.'], {'w': C('wine', 4), 'v': C('wine', 2)})           # a ball of wool
    n.map(x0 + 3, y0 + 13, ['baaaab', '.bccb.'], {'a': C('silt', 5), 'b': C('silt', 3), 'c': C('silt', 2)})      # a bowl
    n.map(x0 + 12, y0 + 12, ['a..a.', 'aaaaa', 'a..a.'], {'a': C('ivory', 4)})
    n.rect(x0 - 1, y1 - 1, x1 + 1, y1 + 1, C(O, 4)); n.rect(x0 - 1, y1 + 1, x1 + 1, y1 + 1, C(O, 2))           # the counter
    n.rect(x0 - 1, y0 - 2, x1 + 2, y0 + 1, C('moss', 4)); n.rect(x0 - 1, y0 - 2, x1 + 2, y0 - 2, C('moss', 5)); n.rect(x0 - 1, y0 + 1, x1 + 2, y0 + 1, C('moss', 2))


def on_its_wheels(c, x0, x1, floor, frame):
    """Both of them, the one on the right of new wood, and a stone before it so that it stays where it is put."""
    lay(c, lambda n: wheel(n, 32, G - 10, 9.6, 8, new=3))

    def fresh(n):
        wheel(n, 69, G - 10, 9.6, 8)
        yy, xx = np.mgrid[0:n.h, 0:n.w]
        n.shade(np.hypot(xx - 69, yy - G + 10) < 8.4, 1)
    lay(c, fresh)
    lay(c, lambda n: (n.rect(79, G - 4, 85, G, C('ash', 2)), n.rect(80, G - 5, 84, G - 3, C('ash', 4)), n.rect(80, G, 85, G, C('ash', 1))))
    lay(c, lambda n: rod(n, [(x0 - 1, 25), (x0 - 9, 24)], 1, O, 3))
    lantern(c, x0 - 14, 26, frame)
    lay(c, lambda n: rod(n, [(x0 - 1, floor + 1), (6, G - 1)], 1.2, O, 3))

    def coil(n):                                              # the rope, hung on the shaft: three turns, its strands going round
        yy, xx = np.mgrid[0:n.h, 0:n.w]
        d, a = np.hypot((xx - 13) / 5.4, (yy - G + 4) / 6.6), np.arctan2(yy - G + 4, xx - 13)
        n.fill((d <= 1) & (d > .44), 'thatch', 4 - ((xx - 13) + (yy - G + 4) > 2) + (np.sin(a * 8) > .4) * 1 - (np.abs((1 - d) / .28 % 1 - .5) > .36) * 2)
        n.rect(17, G, 20, G + 1, C('thatch', 3)); n.rect(20, G - 1, 22, G + 1, C('wine', 4))
    lay(c, coil)
    c.c[G + 6:] = -1
    for k, x in enumerate((26, 42, 58, 78)):
        tuft(c, x, G, k + 2)
    ink(c)
    return c


def cart():
    frames, about = done([dealer_cart(k) for k in range(3)], 50, flame=[13, 34], ground=[50, G])
    about['foot'] = about.pop('ground')                       # it stands on its wheel: what broke off lies nearer us
    return frames, about


def crate_empty():
    """Straw, warm on one side."""
    c, yy, xx = canvas(30, 36)
    crate_box(c, 6, 19, seed=6, pale=0, lid=False)
    straw(c, 6, 19, 18, 3)
    ink(c)
    return done(c, 13)


def crate_tipped():
    """On its side, its slats sprung from the inside."""
    c, yy, xx = canvas(36, 34)
    g = 28
    c.rect(6, g - 13, 25, g, C(O, 3)); c.rect(6, g - 13, 25, g - 12, C(O, 5)); c.rect(6, g - 13, 7, g, C(O, 4)); c.rect(24, g - 11, 25, g, C(O, 1)); c.rect(6, g - 1, 25, g, C(O, 2))
    c.rect(8, g - 11, 23, g - 2, C('ink', 0))
    straw(c, 8, 20, g - 2, 8)
    for x in (10, 20):
        c.rect(x, g - 11, x + 1, g - 2, C(O, 3)); c.rect(x + 1, g - 11, x + 1, g - 2, C(O, 1))
    lay(c, lambda n: rod(n, [(14, g - 10), (12, g - 3)], 1, O, 3)); lay(c, lambda n: rod(n, [(17, g + 1), (29, g + 3)], 1, O, 3))
    ink(c)
    tuft(c, 5, g, 2); tuft(c, 26, g, 5)
    return done(c, 16)


SAUSAGE = '''
...........kk
.........aabk
.......aHHabb
.....aHHabbbc
...aHHabbbbc.
..wHabbbbcc..
.wwabbbcc....
.wwbccc......
..ww.........'''.split()


def sausage():
    """One bite out of it, by somebody whose mouth was too small for the plan."""
    c = Cel(17, 13)
    c.map(2, 2, SAUSAGE, {'a': C('ember', 4), 'H': C('ember', 5), 'b': C('ember', 3), 'c': C('ember', 2), 'k': C('ember', 1), 'w': C('petal', 3)})
    ink(c)
    return done(c, 8)


# The prints: a puppy's, and the kitten's who goes with it. Pressed in, so ink alone; the game lays them faint.
PRINTS = {'paw_dog': ['.a.a.', 'a.a.a', '.aaa.', '.aaa.'], 'paw_cat': ['a.a', '.a.', 'aaa']}


def pressed(rows):
    c = Cel(len(rows[0]) + 2, len(rows) + 2)
    c.map(1, 1, rows, {'a': C('ink', 1)})
    return c, dict(foot=[c.w // 2, c.h // 2])


def aside(rows):
    """The same, going left."""
    return [''.join(r[x] for r in rows) for x in range(len(rows[0]))]


def eyes(ramp, wide):
    """Two of them, under the cart; they shine a little, as eyes do."""
    c = Cel(wide + 4, 4)
    for x in (1, wide + 1):
        c.rect(x, 1, x + 1, 2, C(ramp, 4)); c.dot(x + 1, 2, C(ramp, 2)); c.dot(x, 1, C('ivory', 5))
    c.glow = np.where(c.c >= 0, c.c, c.glow)
    return c, dict(foot=[wide // 2 + 2, 2])


def pieces():
    out = dict(dealer_cart=cart(), crate_empty=crate_empty(), crate_tipped=crate_tipped(), sausage=sausage(), eyes_dog=eyes('amber', 5), eyes_cat=eyes('leaf', 4))
    for name, rows in PRINTS.items():
        out[name] = pressed(rows)
        out[name + '_side'] = pressed(aside(rows))
    return out


if __name__ == '__main__':
    out = pieces()
    print(len(out), 'pieces')
    pack('tracks', out, sys.argv[1] if len(sys.argv) > 1 else WORLD, 256)
