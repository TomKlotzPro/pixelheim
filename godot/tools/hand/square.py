"""The village square's floor, laid by one mason round its fountain: a picture an age, for the ground's shader to lay.

python -B square.py   writes godot/assets/world/square_0.png (the Ashes: the ash the feet have not swept, the cart's
wheels, where the buckets went), square_1.png (the Hamlet: the ways, and where the tent stood), square_2.png (the
Village: trodden earth, a ring of field stones), square_3.png (the Town: the first rings, then what flags there were)
and square_4.png (the City: all of them).

A floor of stone is RINGS that open out from the basin, each stone cut to its curve: setts, then flags that grow larger and
looser, moss and grass between them, and past the last nothing but the earth. Clear where the ground shows (its road,
its turf: shaders/meadow.gdshaderinc lays the picture over them), so its edge is its stones', never a frame.
"""
from kit import *
from ground import TUFTS, SPRIGS, FLOWERS, WHITE, GOLD, OCHRE

WIDE, TALL = 368, 304        # 23 cells by 19, from (29, 15): the fountain in its middle
SQUASH = .74                 # a circle on the ground, seen from the front and a little above
Y, X = np.mgrid[0:TALL, 0:WIDE]
DX, DY = X + .5 - WIDE / 2, Y + .5 - TALL / 2
LOW = DY - 34                # off the square's own middle: it runs further below the fountain than above it
WELL = (-88, 96)             # the old well's, whose turf stays
FAR = np.hypot(DX, DY / SQUASH)
TURN = np.arctan2(DY / SQUASH, DX)

# Where feet go: from the hall's door, the two ways down, the lane, the south street and the stalls to the fountain (px off its middle).
WAYS = [[(0, -84), (0, -36)], [(-128, -104), (-124, -74), (-88, -48), (-40, -22)], [(128, -104), (124, -74), (90, -46), (40, -22)],
        [(-184, 42), (-92, 30), (-40, 14)], [(6, 152), (-4, 96), (0, 34)], [(120, 96), (112, 30), (42, 8)]]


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
    out = (np.abs(DX / ax) ** 3.4 + np.abs(LOW / ay) ** 3.4) ** (1 / 3.4)
    out = out - .38 * np.exp(-(near(WAYS) / 23) ** 2)
    out = np.maximum(out, 1.5 - .5 * np.hypot((DX - WELL[0]) / 23, (DY - WELL[1]) / 30))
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
    rings = [15, (11, 13, .12), (9, 11, .16), (9, 10, .16), (6, 9, .1), (9, 11, .16), (9, 11, .18), (10, 12, .18), (6, 9, .1), (11, 15, .2), (12, 19, .22), (14, 22, .24), (15, 24, .26), (16, 25, .28), (18, 27, .3), (18, 27, .3), (18, 28, .3)] + [(18, 28, .3)] * 3
    looks = [GREY, SANDY, SANDY, SLATE, SANDY, SANDY, SANDY, SLATE] + [SANDY] * 11
    c, said = paint(4, 402, rings, 5.0, looks, (166, 110, .22), (.55, .8))
    doorstep(c, SANDY, 41)
    grow_on(c, said, 48)
    return c


def town():
    """The first rings, grey, and beyond them the flags they had: the rest is trodden earth still."""
    rings = [15, (11, 13, .12), (9, 11, .16), (9, 10, .16), (6, 9, .1), (10, 12, .18), (11, 14, .2), (13, 19, .26), (15, 23, .3), (16, 25, .3), (18, 26, .3), (18, 27, .3), (18, 28, .3)] + [(18, 28, .3)] * 3
    looks = [SANDY, GREY, GREY, SLATE] + [GREY] * 11
    c, said = paint(3, 302, rings, 6.0, looks, (150, 102, .45), (.75, .9))
    doorstep(c, GREY, 31)
    hopscotch(c, said, 230, 184)
    grow_on(c, said, 60, (.7, 1.2))
    return c


def hopscotch(c, said, x, y):
    """Chalked by the children where the flags are broad, its middle line from (x, y) on: no line of it straight, faint where it crosses
    a joint, a square and home coloured in, some of it gone under whoever walks through. The stick lies where it was dropped."""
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
    c.fill(line & ~said['face'] & (c.c >= 0) & (worn > .2) & (grit > .12), 'rime', 3)
    c.fill(line & said['face'] & (worn > .14) & (grit > .06), 'plaster', 5)
    px, py = at(-7, 9)
    c.rect(px, py + 1, px + 3, py + 1, C('rime', 1)); c.rect(px, py, px + 3, py, C('plaster', 5))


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
    for x, y in ((-3, -48), (4, -57), (-2, -66), (3, -76), (-62, 12), (-75, 17), (64, 9), (77, 14), (2, 50), (-3, 60), (4, 71), (-2, 83), (3, 95), (-4, 106), (2, 118), (-2, 131), (3, 143)):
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


# Before the stones (px off the middle): where forty people walk from the hall to the tent and to the well, and out by the
# lanes; and the cart, that came in by the west lane and stood at the hall's door.
FEET = [[(-2, -60), (6, -40), (36, -20), (58, 10), (66, 34), (64, 62)], [(4, -40), (-8, -6), (-30, 28), (-60, 60)], [(66, 62), (24, 67), (-60, 64)], [(14, 66), (10, 152)],
        [(-60, 60), (-100, 34), (-184, 40)], [(4, -44), (70, -54), (184, -60)]]
EARTH = [(2, 5, 19, 8), (3, 12.6, 18, 5.4), (0, 11, 3, 2), (0, 18, 23, 1), (2.2, 0, 2.8, 5.4), (18, 0, 3, 5), (21, 4, 2, 2)]      # the bare ground, in the picture's cells
CART = [(-184, 34), (-128, 33), (-92, 26), (-58, 12), (-34, -10), (-22, -34), (-16, -58)]


def bare():
    m = np.zeros((TALL, WIDE), bool)
    for x, y, w, h in EARTH:
        m[int(y * 16):int((y + h) * 16), int(x * 16):int((x + w) * 16)] = True
    m[14 * 16:17 * 16, 5 * 16:7 * 16] = False                 # the well's turf, and the great lamp's
    m[14 * 16:15 * 16, 20 * 16:21 * 16] = False
    return m


def well_in(seed):
    """The bare ground but for its verge, which the shader draws: its turf hangs over it."""
    m = bare()
    far = m.astype(int)
    for _ in range(13):
        m = m & move(m, 1, 0, True) & move(m, -1, 0, True) & move(m, 0, 1, True) & move(m, 0, -1, True)
        far += m
    return far > 1 + noise(TALL, WIDE, 15, seed) * 12 + noise(TALL, WIDE, 5, seed + 1) * 2


def curve(points, steps=26):
    """A smooth way through `points`, a point about a pixel."""
    p = np.array([points[0], *points, points[-1]], float)
    t = np.linspace(0, 1, steps, endpoint=False)[:, None]
    return np.concatenate([.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t ** 2 + (3 * b - a - 3 * c + d) * t ** 3) for a, b, c, d in zip(p, p[1:], p[2:], p[3:])])


def wheels(c, points, apart, seed):
    """The two ruts of a cart: each dark, its far lip lit, lost here and there where feet have crossed it since."""
    line = curve(points)
    ahead = np.gradient(line, axis=0)
    out = np.stack([-ahead[:, 1], ahead[:, 0] * SQUASH], 1) / np.maximum(np.hypot(*ahead.T), .01)[:, None]
    gone = noise(TALL, WIDE, 15, seed) > .68
    for side in (-1, 1):
        rut = np.zeros((TALL, WIDE), bool)
        at = (line + out * side * apart / 2 + (WIDE / 2, TALL / 2)).astype(int)
        for x, y in at[(at[:, 0] >= 0) & (at[:, 1] >= 0)]:
            rut[y:y + 2, x:x + 2] = True
        rut &= ~gone & bare()
        c.fill(move(rut, 1, 1) & ~rut, 'earth', 6)
        c.fill(rut, 'earth', 3)
        c.fill(rut & ~move(rut, 0, 1) & ~move(rut, 1, 0), 'earth', 2)


def trodden_earth(seed, ash=None):
    """The square's earth before it had stones, pale where feet go. `ash`: how thick it blew, 0..1 a pixel, swept to the sides
    by who walks there."""
    c = Cel(WIDE, TALL)
    far = np.where(DX < 0, 138, 156)
    here = (np.abs(DX / far) ** 3 + np.abs(LOW / 102) ** 3) ** (1 / 3) + (noise(TALL, WIDE, 34, seed, 20) - .5) * .5 + (noise(TALL, WIDE, 9, seed + 1, 5) - .5) * .16 < 1
    way = near(FEET)
    feet = np.exp(-(way / 14) ** 2)
    big, small = noise(TALL, WIDE, 40, seed + 2, 11) - .5, noise(TALL, WIDE, 8, seed + 3, 3) - .5
    tone = feet + big * .7 + small * .24
    ground = well_in(seed + 4)
    c.fill(here & ground, 'earth', np.select([(way + small * 9 < 4) & (big > .06), tone > .3], [6, 5], 4))
    if ash is not None:
        lies = ash - feet * .95 + big * .8 + small * .34
        c.fill(ground & (lies > .34), 'cinders', np.select([lies > .8, lies > .56], [3, 4], 5))
    c.c = tidy(c.c, c.c >= 0, 2)
    return c


def damp(c, spots, seed):
    """Where water was spilt: (x, y, half as wide) off the middle, darker at its heart."""
    wander = (noise(TALL, WIDE, 11, seed, 5) - .5) * .9
    q = np.min([np.hypot((DX - x) / r, (DY - y) / (r * .4)) for x, y, r in spots], axis=0) + wander
    c.fill(q < 1, 'soil', np.where(q < .6, 3, 4))
    c.fill((q < 1) & move(q >= 1, 0, 1, True), 'soil', 3)


def prints(c, points):
    """Somebody's boots, one each side of their way: the earth shows where they pressed the ash away."""
    line = curve(points)
    along = np.concatenate([[0], np.cumsum(np.hypot(*np.diff(line, axis=0).T))])
    for i, far in enumerate(np.arange(4, along[-1], 6.5)):
        (x, y), (u, v) = line[np.searchsorted(along, far)], line[-1] - line[0]
        side = (i % 2 * 2 - 1) * 2 / np.hypot(u, v)
        px, py = int(x - v * side + WIDE / 2), int(y + u * side + TALL / 2)
        wide, tall = (3, 2) if abs(u) > abs(v) else (2, 3)
        c.rect(px, py, px + wide - 1, py + tall - 1, C('earth', 4))


def camp(c, x, y):
    """Where the tent stood till the houses did: the ground it pressed flat, the holes of its pegs, the ring of its fire."""
    bed = (np.abs((DX - x) / 25) ** 5 + np.abs((DY - y) / 11) ** 5) + (noise(TALL, WIDE, 7, 41) - .5) * .7 < 1
    c.fill(bed, 'earth', 5)
    c.fill(bed & ~move(bed, 1, 1), 'earth', 3)
    for u, v in ((-29, -12), (28, -11), (-30, 10), (29, 12)):
        px, py = int(x + u + WIDE / 2), int(y + v + TALL / 2)
        c.rect(px, py, px + 2, py + 1, C('earth', 1)); c.rect(px, py + 2, px + 2, py + 2, C('earth', 6))
    x, y = x + 8, y + 17
    bed = np.hypot((DX - x) / 9, (DY - y) / 5) + (noise(TALL, WIDE, 5, 42, 3) - .5) * .3
    c.fill(bed < 1, 'char', 1); c.fill(bed < .62, 'cinders', 3); c.fill((bed < .62) & move(bed >= .62, 0, 1, True), 'char', 2)
    g = rng(44)
    for a in (-168, -128, -88, -44, 6, 52, 128):
        stone_at(c, g, WIDE / 2 + x + np.cos(np.radians(a)) * 11, TALL / 2 + y + np.sin(np.radians(a)) * 6.4, g.uniform(2.6, 3.3))


def ashes():
    """Two nights after the fire: the ash it blew out of the houses, thinning eastward; the feet and the cart that crossed it;
    the wet ground by the well, where the buckets went from hand to hand toward the west houses."""
    ash = np.clip(.92 - (DX + 136) / 270, 0, 1) - np.clip((-DX - 136) / 30, 0, 1)
    strays = (noise(TALL, WIDE, 13, 14) - .5) * 44                 # and it dies away in drifts down the ways out
    c = trodden_earth(12, ash - np.clip((strays - 68 - DY) / 16, 0, 1.4) - np.clip((DY + strays * .5 - 104) / 20, 0, 1))
    wheels(c, CART, 13, 21)
    damp(c, ((-60, 57, 27), (-84, 50, 13), (-116, 43, 11), (-139, 47, 7), (-156, 40, 9)), 23)
    prints(c, [(-128, -4), (-96, -30), (-72, -58)])
    prints(c, [(-22, 40), (4, 52), (30, 48)])
    return c


def hamlet():
    """The ash is gone; the ways stay, and the ruts of all that timber."""
    c = trodden_earth(31)
    wheels(c, CART, 13, 22)
    wheels(c, [(172, -80), (144, -85), (118, -78), (96, -50), (52, 8), (24, 44), (10, 78), (4, 112), (6, 152)], 13, 25)
    camp(c, 74, 42)
    return c


def make(folder=WORLD):
    for age, floor in ((0, ashes()), (1, hamlet()), (2, village()), (3, town()), (4, city())):
        floor.image().save(os.path.join(folder, 'square_%d.png' % age))


if __name__ == '__main__':
    make()
