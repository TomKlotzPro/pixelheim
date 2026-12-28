"""The village square's floor, laid by one mason round its fountain: a picture an age, for the ground's shader to lay.

python -B square.py   writes godot/assets/world/square_2.png (the Village: trodden earth, a ring of field stones),
square_3.png (the Town: the first rings, then what flags there were) and square_4.png (the City: all of them).

A floor is RINGS that open out from the basin, each stone cut to its curve: setts, then flags that grow larger and
looser, moss and grass between them, and past the last nothing but the earth. Clear where the ground shows (its road,
its turf: shaders/meadow.gdshaderinc lays the picture over them), so its edge is its stones', never a frame.
"""
from kit import *
from ground import TUFTS, SPRIGS, FLOWERS, WHITE, GOLD, OCHRE

WIDE, TALL = 336, 208        # 21 cells by 13, from (30, 18): the square's 17 by 9 and two cells round it
SQUASH = .74                 # a circle on the ground, seen from the front and a little above
Y, X = np.mgrid[0:TALL, 0:WIDE]
DX, DY = X + .5 - WIDE / 2, Y + .5 - TALL / 2
FAR = np.hypot(DX, DY / SQUASH)
TURN = np.arctan2(DY / SQUASH, DX)

# Where feet go: from the hall's door, the two ways down, the lane, the avenue and the stalls to the fountain (px off its middle).
WAYS = [[(0, -84), (0, -36)], [(-128, -104), (-124, -74), (-88, -48), (-40, -22)], [(128, -104), (124, -74), (90, -46), (40, -22)],
        [(-168, 42), (-92, 30), (-40, 14)], [(0, 104), (0, 34)], [(146, 30), (100, 22), (42, 8)]]


def near(ways):
    """How far each pixel is from the nearest of `ways`."""
    best = np.full((TALL, WIDE), 1e9)
    for way in ways:
        for (x0, y0), (x1, y1) in zip(way, way[1:]):
            t = np.clip(((DX - x0) * (x1 - x0) + (DY - y0) * (y1 - y0)) / ((x1 - x0) ** 2 + (y1 - y0) ** 2), 0, 1)
            best = np.minimum(best, np.hypot(DX - x0 - t * (x1 - x0), DY - y0 - t * (y1 - y0)))
    return best


def beside(m, dx, dy, fill=-1):
    return move(m, dx, dy, fill)


def middles(ids, n):
    """The middle of each stone."""
    flat = ids.ravel()
    on = flat >= 0
    count = np.maximum(np.bincount(flat[on], minlength=n), 1)
    return np.bincount(flat[on], X.ravel()[on], n) / count, np.bincount(flat[on], Y.ravel()[on], n) / count, count


def laid(rings, seed, sway):
    """Which stone each pixel is of (-1 none) and the ring of each stone. `rings`: how far out the first begins, then
    (thick, wide, unlike) for each, thick and wide in px, `unlike` how much a stone's length strays from its
    neighbours'; `sway`: how far the last ring's joints wander."""
    g = rng(seed)
    r, *rings = rings
    loose = np.clip((FAR - r) / sum(ring[0] for ring in rings), 0, 1) ** 1.5
    far = FAR + (noise(TALL, WIDE, 23, seed + 1) - .5) * 2 * sway * loose + (noise(TALL, WIDE, 9, seed + 2) - .5) * sway * .7 * loose
    along = (noise(TALL, WIDE, 19, seed + 3) - .5) * 2 * sway * loose + (noise(TALL, WIDE, 8, seed + 4) - .5) * sway * .7 * loose
    ids, ring_of = np.full((TALL, WIDE), -1, int), []
    for k, (thick, wide, unlike) in enumerate(rings):
        middle = r + thick / 2
        n = max(6, round(2 * np.pi * middle / wide))
        cuts = np.sort((np.arange(n) + g.uniform(-unlike, unlike, n)) / n * 2 * np.pi)
        turn = np.mod(TURN + along / np.maximum(FAR, 8) + g.uniform(0, 2 * np.pi), 2 * np.pi)
        on = (far >= r) & (far < r + thick)
        ids = np.where(on, len(ring_of) + np.searchsorted(cuts, turn) % n, ids)
        ring_of += [k] * n
        r += thick
    return ids, np.array(ring_of)


# A stone's tones: its joint, its shaded side, its face from dull to pale, its lit side; last its joint where feet have
# trodden dust in it.
SANDY = [('earth', 2), ('earth', 3), ('earth', 4), ('cinders', 5), ('earth', 5), ('plaster', 3), ('plaster', 4), ('earth', 3)]
GREY = [('rime', 1), ('rime', 2), ('rime', 3), ('stone', 3), ('rime', 4), ('stone', 4), ('stone', 5), ('rime', 2)]
SLATE = [('rime', 1), ('stone', 2), ('rime', 2), ('rime', 2), ('rime', 3), ('stone', 3), ('stone', 4), ('stone', 2)]
MOSS = [C('grass', t) for t in range(6)]


def edge(seed, ax, ay, ragged):
    """Under 1 where the paving lies: a rounded oblong, swollen at the mouths of its streets, its rim wandering."""
    out = (np.abs(DX / ax) ** 2.7 + np.abs(DY / ay) ** 2.7) ** (1 / 2.7)
    out = out - .38 * np.exp(-(near(WAYS) / 23) ** 2)
    out = np.where((DY < -40) & (np.abs(DX + 4) < 90), out - .35, out)   # up to the hall's foot
    return out + (noise(TALL, WIDE, 26, seed) - .5) * ragged + (noise(TALL, WIDE, 11, seed + 1) - .5) * ragged * .5


def paint(age, seed, rings, sway, looks, rim, gaps):
    """`looks`: a ring's tones; `rim`: edge()'s half width, half height and raggedness; `gaps`: how many stones are missing
    by the rim, and how many joints are green there."""
    g = rng(seed + 50)
    c = Cel(WIDE, TALL)
    ids, ring_of = laid(rings, seed, sway)
    n = len(ring_of)
    mx, my, size = middles(ids, n)
    ix, iy = np.clip(mx, 0, WIDE - 1).astype(int), np.clip(my, 0, TALL - 1).astype(int)
    bound = edge(seed + 60, *rim)
    walked = np.exp(-(np.minimum(near(WAYS), np.abs(FAR - 44) + 4) / 15) ** 2)
    walked = np.clip(walked + (noise(TALL, WIDE, 17, seed + 61) - .5) * .5, 0, 1)
    damp = np.clip(noise(TALL, WIDE, 34, seed + 62) * 1.1 + bound * .45 - .5 - walked * .7, 0, 1)
    here, feet, wet = bound[iy, ix], walked[iy, ix], damp[iy, ix]

    # Which stones lie: fewer as the rim nears, none past it, nor any the picture's own edge would cut.
    cut = np.unique(np.concatenate([ids[0], ids[-1], ids[:, 0], ids[:, -1]]))
    gone = (here + g.uniform(-.05, .05, n) > 1) | (g.random(n) < np.clip((here - .72) / .28, 0, 1) ** 1.6 * gaps[0]) | (size < 9) | np.isin(np.arange(n), cut)
    ids = np.where((ids >= 0) & ~gone[ids], ids, -1)
    stone = ids >= 0

    # The joints: a pixel at each stone's right and foot, and all round it where it lies loose; its corners off.
    unlike = lambda dx, dy: beside(ids, dx, dy) != ids
    joint = stone & (unlike(-1, 0) | unlike(0, -1))
    slack = g.random(n) < np.clip((here - .45) * 1.1, 0, .8) * gaps[1]
    joint |= stone & slack[ids] & (unlike(1, 0) | unlike(0, 1))
    face = stone & ~joint
    side = lambda dx, dy: ~beside(face, dx, dy, False)
    big = size[ids] > 60
    face &= ~(big & (side(1, 0) | side(-1, 0)) & (side(0, 1) | side(0, -1)))
    side = lambda dx, dy: ~beside(face, dx, dy, False)
    lit, dark = face & (side(1, 0) | side(0, 1)), face & (side(-1, 0) | side(0, -1))

    # A tone a stone, paler where it is walked, duller where it is damp; its sides broken here and there.
    splash = np.exp(-((FAR - 32) / 7) ** 2) * np.clip(.75 + np.cos(TURN - 2.3) * .6 + (noise(TALL, WIDE, 9, seed + 66) - .5), 0, 1.2)
    own = np.round(g.normal(3.1, .62, n) + feet * 1.2 - wet * 1.1 - splash[iy, ix] * 2.4).astype(int)   # dark and wet where the basin spills
    own = np.clip(own, 2, 5)
    tone = own[ids]
    breaks = noise(TALL, WIDE, 4.5, seed + 63)
    code = np.where(lit & ~dark & (breaks < .72), np.minimum(tone + 1, 6), np.where(dark & ~lit & (breaks > .27), np.maximum(tone - 1, 1), tone))
    sheet = np.array([[C(*t) for t in look] for look in looks])
    of = ring_of[ids]
    dusty = walked - splash - bound * .55 + (noise(TALL, WIDE, 8, seed + 65) - .5) * .4 > -.12
    c.c = np.where(face, sheet[of, code], np.where(stone, sheet[of, np.where(dusty, 7, 0)], -1))

    # Here and there one cracked across.
    for i in np.flatnonzero(~gone & (size > 90) & (g.random(n) < .1)):
        px, py, step = ix[i] + int(g.integers(-3, 4)), iy[i] - int(size[i] ** .5 / 2), int(g.choice([-1, 1]))
        for _ in range(int(size[i] ** .5 * .8)):
            if 0 <= py < TALL and 0 <= px < WIDE and ids[py, px] == i and face[py, px]:
                c.dot(px, py, sheet[ring_of[i]][max(own[i] - 2, 1)])
            py += 1
            px += step * int(g.random() < .45)

    # Moss in the joints where nobody treads, over a stone's lip where it is thickest.
    creep = damp + (noise(TALL, WIDE, 6, seed + 64) - .5) * .5
    green = stone & joint & (creep > .42)
    c.c = np.where(green, np.where(beside(face, 0, 1, False), MOSS[1], MOSS[2]), c.c)
    over = face & (creep > .66) & (side(1, 0) | side(-1, 0) | side(0, 1) | side(0, -1))
    c.c = np.where(over, np.where(side(0, 1) | side(1, 0), MOSS[3], MOSS[2]), c.c)

    # Past the last stones the slabs' foot in shadow on the earth, and what took root there.
    c.c = np.where(~stone & beside(face, 0, 1, False), C('earth', 1), c.c)
    key = {'a': MOSS[4], 'b': MOSS[4], 'c': MOSS[2], 'd': MOSS[1], 's': MOSS[1], 'w': C('plaster', 5), 'y': C('thatch', 5), 'o': C('thatch', 3), 'r': C('red', 2), 'l': C('lilac', 2), 'v': C('lilac', 1)}
    return c, dict(ids=ids, bound=bound, walked=walked, damp=damp, face=face, joint=joint, key=key, g=g, stone=stone)


def grow_on(c, said, many, reach=(.8, 1.12)):
    """Tufts and a few flowers rooted in the joints by the rim, thicker outward, none where feet go."""
    g, spots = said['g'], []
    for _ in range(many * 30):
        x, y = int(g.integers(6, WIDE - 6)), int(g.integers(10, TALL - 4))
        if reach[0] < said['bound'][y, x] < reach[1] and said['walked'][y, x] < .22 and not said['face'][y, x] and g.random() < said['damp'][y, x] + .25:
            if all(abs(x - a) + abs(y - b) * 1.6 > 9 for a, b in spots):
                spots.append((x, y))
        if len(spots) == many:
            break
    for x, y in sorted(spots, key=lambda s: s[1]):
        art = (FLOWERS[:3] if g.random() < .16 else TUFTS if g.random() < .5 else SPRIGS)
        rows = art[int(g.integers(len(art)))].split('/')
        if not said['face'][max(0, y - len(rows)):y, max(0, x - 5):x + 5].all():
            c.map(x - len(rows[0]) // 2, y - len(rows) + 1, rows, said['key'], bool(g.integers(2)))


def city():
    """The whole of it: sandstone setts, two rings of slate to tell the circle, then flags to the last wall."""
    rings = [15, (11, 13, .12), (9, 11, .16), (9, 10, .16), (6, 9, .1), (9, 11, .16), (9, 11, .18), (10, 12, .18), (6, 9, .1), (11, 15, .2), (12, 19, .22), (14, 22, .24), (15, 24, .26), (16, 25, .28), (18, 27, .3), (18, 27, .3), (18, 28, .3)]
    looks = [GREY, SANDY, SANDY, SLATE, SANDY, SANDY, SANDY, SLATE] + [SANDY] * 8
    c, said = paint(4, 402, rings, 5.0, looks, (141, 80, .22), (.55, .8))
    doorstep(c, SANDY, 41)
    grow_on(c, said, 34)
    return c


def town():
    """The first rings, grey, and beyond them the flags they had: the rest is trodden earth still."""
    rings = [15, (11, 13, .12), (9, 11, .16), (9, 10, .16), (6, 9, .1), (10, 12, .18), (11, 14, .2), (13, 19, .26), (15, 23, .3), (16, 25, .3), (18, 26, .3), (18, 27, .3), (18, 28, .3)]
    looks = [SANDY, GREY, GREY, SLATE] + [GREY] * 8
    c, said = paint(3, 302, rings, 6.0, looks, (112, 74, .5), (.75, .9))
    doorstep(c, GREY, 31)
    hopscotch(c, said, 214, 136)
    grow_on(c, said, 40, (.7, 1.2))
    return c


def hopscotch(c, said, x, y):
    """Chalked by the children where the flags are broad, its middle line from (x, y) on: no line of it straight, faint where it crosses
    a joint, a square and home coloured in, half of it gone under whoever walks through. The pebble lies where it was last thrown."""
    g = rng(88)
    worn, grit = noise(TALL, WIDE, 10, 77), g.random((TALL, WIDE))
    line = np.zeros((TALL, WIDE), bool)

    def at(a, b):
        return int(round(x + a)), int(round(y + b - a * .16))     # nobody held a ruler to it

    def stroke(points):
        sag, along = g.uniform(-1.3, 1.3), len(points) - 1
        for i, (a, b) in enumerate(points):
            bow, down = sag * np.sin(np.pi * i / along), points[0][0] == points[-1][0]
            px, py = at(a + bow * down, b + bow * (not down))
            line[py:py + 1 + (not down), px:px + 1 + down] = True

    def straight(a0, b0, a1, b1):
        n = max(abs(a1 - a0), abs(b1 - b0))
        stroke([(a0 + (a1 - a0) * i / n, b0 + (b1 - b0) * i / n) for i in range(-1, n + 2)])

    for a, half in ((0, 6), (13, 11), (26, 6), (39, 11)):         # one, two and three, four, five and six
        for b in (-half, half) + ((0,) if half > 6 else ()):
            straight(a, b, a + 13, b)
        straight(a, -max(half, 11 if a else 6), a, max(half, 11 if a else 6))
    straight(52, -11, 52, 11)
    stroke([(52 + np.cos(t) * 11, np.sin(t) * 11) for t in np.linspace(-np.pi / 2, np.pi / 2, 40)])   # home
    slant = (X + Y * 2) % 5 < 2
    u, v = X - x, Y - y + (X - x) * .16
    for m, ramp, tone in (((u > 28) & (u < 38) & (np.abs(v) < 5), 'wine', 4), (np.hypot(u - 53, v) < 9.5, 'blue', 3)):
        c.fill(m & (u != 52) & slant & said['face'] & (worn > .4) & (grit > .2), ramp, tone)
    c.fill(line & ~said['face'] & (c.c >= 0) & (worn > .34) & (grit > .25), 'plaster', 2)
    c.fill(line & said['face'] & (worn > .24) & (grit > .06), 'plaster', 5)
    stone_at(c, g, *at(20, 6), 2.3)
    px, py = at(-7, 9)
    c.rect(px, py + 1, px + 3, py + 1, C('earth', 2)); c.rect(px, py, px + 3, py, C('plaster', 5))


def doorstep(c, look, seed):
    """One broad slab before the hall's door, laid first and the rings cut to it, hollowed where everybody steps."""
    line = (noise(TALL, WIDE, 7, seed) - .5) * 1.6
    slab = (np.abs(DX + 1) < 17.5 + line) & (DY > -76) & (DY < -63.5 + line)
    foot = slab & ~move(slab, 0, -2)
    c.fill(grow(slab), *look[1])
    c.fill(slab, *look[5]); c.fill(slab & ~move(slab, 1, 0), *look[6])
    c.fill(foot, *look[2]); c.fill(move(foot, 0, -1) & ~foot, *look[6])
    c.fill(ellipse(TALL, WIDE, WIDE / 2 - 1, TALL / 2 - 70, 9, 2.6), *look[4])


def village():
    """A ring of field stones, no two alike, on the trodden earth, and a few set toward the hall's door."""
    c, g = Cel(WIDE, TALL), rng(202)
    for ring, (r, n, big) in enumerate(((37, 21, 5.6), (48, 25, 5.0))):
        for k in range(n):
            if g.random() < (.05, .4)[ring]:
                continue
            a = (k + g.uniform(-.16, .16) + ring * .5) / n * 2 * np.pi
            stone_at(c, g, WIDE / 2 + np.cos(a) * r, TALL / 2 + np.sin(a) * r * SQUASH, big * g.uniform(.8, 1.12))
    for x, y in ((-3, -48), (4, -57), (-2, -66), (3, -76), (-62, 12), (-75, 17), (64, 9), (77, 14), (2, 50), (-3, 60)):
        stone_at(c, g, WIDE / 2 + x + g.uniform(-2, 2), TALL / 2 + y + g.uniform(-1, 1), g.uniform(4.2, 5.4))
    return c


def stone_at(c, g, x, y, r):
    """A field stone sunk in the ground: a lump with a flat top, its lit lip, its foot in the earth."""
    a = np.arctan2(Y - y, X - x)
    p = g.uniform(0, 6.28, 2)
    shape = np.hypot(X - x, (Y - y) / .72) < r * (1 + .12 * np.sin(2 * a + p[0]) + .08 * np.sin(3 * a + p[1]))
    t = int(g.choice([3, 3, 4]))
    ramp = 'stone' if g.random() < .7 else 'rime'
    c.fill(move(shape, 0, 1), 'earth', 1)
    c.fill(shape, ramp, t)
    c.fill(shape & ~move(shape, 1, 1), ramp, t + 1)
    c.fill(shape & ~move(shape, -1, -1), ramp, t - 1)


def make(folder=WORLD):
    for age, floor in ((2, village()), (3, town()), (4, city())):
        floor.image().save(os.path.join(folder, 'square_%d.png' % age))


if __name__ == '__main__':
    make()
