"""What a floor under the ground asks for that none of the five sheets has (dungeons.py): the rails' bed once their iron is
gone, bars, a strongbox, a lever, a king in stone, the stair between two floors, and what each boss has in its hall.
python dungeon_more.py   packs dungeon_more.png, _lit.png and .json in assets/world."""
from dungeon_things import *
from garden import garden
from gardener import gardener
from watch_floor import watch_floor
from singers import singers

R, G = 'regal', 'oldgold'


def sleepers(mask, v):
    """The line with its iron taken up: the ties it lay on, one short, one gone, the bolts still in them."""
    c, yy, xx = canvas(18, 18)
    y, x = yy - 1., xx - 1.
    inside = (x >= 0) & (x < 16) & (y >= 0) & (y < 16)
    corner = {3: (15.5, -.5), 6: (15.5, 15.5), 12: (-.5, 15.5), 9: (-.5, -.5)}
    if mask in corner:
        cx, cy = corner[mask]
        across, along, where = np.hypot(x - cx, y - cy) - 8, np.arctan2(np.abs(y - cy), np.abs(x - cx)) * 8 * 16 / 12.57, inside
    elif mask & 5:
        across, along, where = x - 7.5, y, inside & ((y < 11) | bool(mask & 4)) & ((y > 4) | bool(mask & 1))
    else:
        across, along, where = y - 7.5, x, inside & ((x < 11) | bool(mask & 2)) & ((x > 4) | bool(mask & 8))
    for k in (0, 1):
        if (mask * 5 + v * 2 + k) % 7 == 0:
            continue  # gone
        short = (0, 2.4, 0, -2.4, 0)[(mask + v * 2 + k) % 5]
        tie = where & (across > -5.6 + max(0, short)) & (across < 5.6 + min(0, short)) & (along >= 1.5 + k * 8) & (along < 4.6 + k * 8)
        c.fill(tie, T, np.where(~move(tie, 1, 1), 3, np.where(~move(tie, -1, -1), 0, 1)))
        for a in (-2.5, 2.5):  # the bolts
            c.fill(tie & (np.abs(across - a) < .6) & (np.abs(along - 2.5 - k * 8) < .6), 'rust', 2)
    return laid(c, cell=[1, 1])


def bars(iron, tip, rust=True):
    """One cell of railing, as smiths make it for the dead or for gold: spear-heads, and a foot let into the flags."""
    c = Cel(20, 32)
    for x in (3, 7, 11, 15):
        thick = x in (3, 15)
        c.rect(x, 7, x, 28, C(iron, 4)); c.rect(x + 1, 7, x + 1, 28, C(iron, 2 if thick else 1))
        c.map(x - 1, 2 if thick else 3, ['.a..', '.ab.', 'aabb', '.bb.', '.ab.'], {'a': C(tip, 4), 'b': C(tip, 2)})
    for y in (10, 25):
        c.rect(2, y, 17, y, C(iron, 4)); c.rect(2, y + 1, 17, y + 1, C(iron, 1))
    if rust:
        for x, y in ((3, 14), (4, 15), (11, 20), (7, 25), (15, 12), (8, 17), (12, 21)):
            c.dot(x, y, C('rust', 2))
        c.dot(11, 17, -1); c.dot(12, 17, -1)
    for x in (2, 14):
        c.rect(x, 28, x + 3, 29, C(iron, 3)); c.rect(x, 29, x + 3, 29, C(iron, 1))
    return stand(c)


BOX = """
.YyyyyyyyyyyyyyyG.
YbbaabbzyzbaabbbbG
YbabbbbzyzbbbbbbcG
YbbbbbbzyzbbbbbbcG
gzzzzzzzyzzzzzzzzG
kkkkkkkkkkkkkkkkkk
YdccccczyzcccccddG
YczccccYYYYcccczdG
YccccczYkkYzccccdG
YccccczYkkYzccccdG
YccccccYyyGccccddG
YczcccczyzcccccddG
YcccccczyzccccczdG
gzzzzzzzyzzzzzzzzG
GddddddzyzdddddddG
.GGGGGGGGGGGGGGGG.""".split()


def strongbox():
    """Black iron, bound in the old kings' gold: no lid that a hand could lift."""
    c = Cel(22, 20)
    c.map(2, 2, BOX, {'a': C('blackiron', 5), 'b': C('blackiron', 4), 'c': C('blackiron', 3), 'd': C('blackiron', 2), 'k': INK, 'Y': C(G, 4), 'y': C(G, 3), 'g': C(G, 2), 'z': C(G, 1), 'G': C(G, 1)})
    return stand(c)


def lever():
    """It was pulled hard: it has bent, and it never came back."""
    c, yy, xx = canvas(24, 30)
    c.rect(4, 22, 19, 26, C(T, 2)); c.rect(4, 22, 19, 22, C(T, 4)); c.rect(4, 26, 19, 26, C(T, 0)); c.rect(9, 22, 9, 26, C(T, 1)); c.rect(15, 23, 15, 26, C(T, 1))
    half = ellipse(30, 24, 11.5, 22, 6.4, 6.4) & (yy <= 22)
    c.fill(half, S, np.where(xx < 11, 3, 2)); c.fill(half & ~ellipse(30, 24, 11.5, 22, 4.6, 4.6), S, np.where(xx < 11, 4, 1))
    c.fill(ellipse(30, 24, 11.5, 22, 2, 2) & (yy <= 22), 'ink', 0)
    rod(c, [(11.5, 21), (13, 14), (17, 8), (20, 4)], .8, S, 3)
    rod(c, [(18.4, 6), (20.6, 3)], 1.2, 'rust', 3)
    for x in (6, 17):
        c.dot(x, 24, C(S, 4)); c.dot(x, 25, C(S, 0))
    return stand(c, foot=11)


RAIL_KING = """
.......a.a.a.......
.......abbbc.......
.......bbbcc.......
......akkbkkd......
......addbddd......
......abbbbcd......
......bbeebcd......
.......bebcd.......
....aabbebccdd.....
...aabbbbbbbccdd...
..aabbabbbccbccdd..
..abbbbabcbccbcdd..
.aabbcbbabccbdccdd.
.abbbcbbbbccbdccdd.
.abbccbbbbccbddccd.
.abbcdabbbcccdkccd.
.aabcdabbbcccdkcdd.
..abbcddbbccddccd..
..aabbcceebddccdd..
...aabbceebdccdd...
....ddbbeebccdd....
....ddeeeeeeedd....
....abddeebddcd....
....abbceedbccd....
....abbceedbccd....
....abbceedbbcd....
....abbceedbbcd....
...aabbceedbbcdd...
...abbbceedbcccd...
...abbcceedbcccd...
...abbcbeedbbccd...
...abbcbcdcbbccd...
..aabbcbbbcbbbccd..
..ddddddddddddddd..""".split()


def king():
    """One of the old kings, as tall as he had himself carved, both hands on his sword."""
    c = Cel(26, 52)
    planes(c, (([(2, 39), (22, 39), (22, 49), (3, 49)], 2), ([(18, 39), (22, 39), (22, 49), (19, 49)], 1), ([(2, 37), (22, 37), (21, 40), (3, 40)], 3)), R,
           (((2, 37, 17, 37), 5), ((3, 40, 21, 40), 0), ((3, 49, 22, 49), 0)), ([(8, 40), (7, 43), (9, 46)],))
    c.rect(6, 43, 18, 45, C(G, 2)); c.rect(6, 43, 18, 43, C(G, 4)); c.rect(6, 45, 18, 45, C(G, 0))
    c.map(3, 3, RAIL_KING, {'a': C(R, 5), 'b': C(R, 4), 'c': C(R, 3), 'd': C(R, 1), 'e': C(G, 3), 'k': C(R, 0)})
    for x, y, t in ((10, 3, 4), (12, 3, 4), (14, 3, 3), (10, 4, 3), (11, 4, 3), (12, 4, 3), (13, 4, 2), (14, 4, 1)):  # his crown has kept its gold
        c.dot(x, y, C(G, t))
    return stand(c, foot=12)


def buckled():
    """What the roof did to the line: two rails torn up off their ties and curled over."""
    c, yy, xx = canvas(40, 30)
    for x, y, lean in ((6, 25, 0), (13, 24, 1), (22, 26, -1), (31, 24, 1)):
        c.fill(poly(30, 40, [(x - 2, y - 7), (x + 1 + lean, y - 8), (x + 2 + lean, y), (x - 1, y + 1)]), T, 2)
        c.line(x - 2, y - 7, x - 1, y + 1, C(T, 4)); c.line(x + 2 + lean, y - 7, x + 2 + lean, y, C(T, 0))
    for pts, t in (([(3, 19), (12, 18), (19, 15), (24, 9), (24, 4), (20, 3)], 3), ([(4, 24), (14, 24), (24, 22), (31, 17), (35, 9), (32, 5)], 4)):
        for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
            c.line(x0, y0 + 2, x1 + (y1 < y0 - 3), y1 + 2, INK)
            c.line(x0, y0 + 1, x1, y1 + 1, C(S, 1)); c.line(x0, y0, x1, y1, C(S, t))
    for x, y in ((9, 18), (20, 23), (28, 19)):
        c.dot(x, y, C('rust', 3)); c.dot(x + 1, y, C('rust', 2))
    for x, y, w, t in ((17, 27, 4, 2), (35, 26, 5, 3), (26, 27, 3, 2)):
        stone(c, [(x - w / 2, y - 1), (x - w * .2, y - w * .7), (x + w * .3, y - w * .6), (x + w / 2, y), (x + w * .2, y + 1), (x - w * .3, y + 1)], 'pit', t, 660 + x, turn=1, chip=0)
    return stand(c, cells=(2, 1))


def pier():
    """What holds the garrison's cellar up: a square pier, one stone on another, a slab on its head."""
    c, yy, xx = canvas(26, 52)
    for y0, y1, x0, x1, t in ((2, 7, 2, 23, 3), (44, 49, 2, 23, 2), (8, 9, 4, 21, 1), (42, 43, 4, 21, 3)):
        c.rect(x0, y0, x1, y1, C(S, t)); c.rect(x0, y0, x1, y0, C(S, t + 1)); c.rect(x1 - 3, y0, x1, y1, C(S, t - 1)); c.rect(x0, y1, x1, y1, C(S, 0))
    c.rect(2, 2, 17, 2, C(S, 5)); c.rect(5, 10, 20, 41, C(S, 0))
    g = rng(27)
    for k, y in enumerate(range(10, 42, 8)):
        cut = 13 if k % 2 else (10, 16)[k // 2 % 2]
        stone(c, [(5, y), (cut - 1.4, y), (cut - 1.4, y + 6.4), (5, y + 6.4)], S, 3, 270 + k, turn=.3, chip=.5)
        stone(c, [(cut, y), (20, y), (20, y + 6.4), (cut, y + 6.4)], S, 2 - (g.random() < .4), 280 + k, turn=.3, chip=.5)
    c.rect(20, 10, 20, 41, C(S, 1))
    moss(c, 3, 43, 6); moss(c, 15, 7, 4); moss(c, 18, 48, 4)
    return stand(c)


def spires(ramp, seed, snow=False):
    """What the drip built from the floor to the roof, or the frost, until it broke: the old one, and a stump beside it."""
    c, yy, xx = canvas(30, 45)
    n = noise(45, 30, 6, seed, 7) - .5
    behind = c.a.copy()
    for x, top, wide in ((23.5, 25, 3.2), (13, 6, 5.6)):
        t = np.clip((yy - top) / (41. - top), 0, 1)
        half = wide + 1.2 * np.sin(yy / 5.5 + seed) * (t < .8) + 4.2 * t ** 5 + n * 1.8
        f = (xx - x - 1.1 * np.sin(yy / 8. + seed)) / half
        slant = top + (xx - x) * .35  # where it broke
        m = (np.abs(f) < 1) & (yy >= slant) & (yy < 41)
        c.fill(behind & (move(m, -1, 0) | move(m, 1, 0) | move(m, 0, -1)), 'ink', 0); behind |= m
        c.fill(m, ramp, np.select([f < -.62, f < -.15, f < .4], [4, 3, 2], 1))
        c.fill(m & (np.abs(np.sin(xx * .9 + yy / 13. + seed)) < .22) & (f > -.7), ramp, np.where(f < .1, 2, 0))  # its flutes
        for y, k in ((top + 9, 1.), (top + 21, .6), (41 - 5, 1.2)):  # where it stopped, and went on
            ring = np.abs(yy - y - 1.6 * np.sqrt(np.clip(1 - f * f, 0, 1)) * k) < .55
            c.fill(m & ring, ramp, np.where(f < .3, 1, 0)); c.fill(m & move(ring, 0, 1) & (f < .5), ramp, np.where(f < -.2, 5, 3))
        face = m & (yy < slant + 3.4 - 2.2 * np.abs(f))
        c.fill(face, ramp, 5 if snow else 4); c.fill(face & (f > .3), ramp, 4 if snow else 3)
    return c


def pillar_sea():
    c = spires('reef', 3)
    for x, y, n in ((9, 13, 9), (17, 17, 7), (24, 30, 5)):  # weed the tide hung on it
        for j in range(n):
            c.dot(x + int(round(np.sin(j * .8 + x))), y + j, C('fen', 3 if j < 3 else 2 if j < n - 2 else 1))
    c.outline()
    barnacles(c, ((10, 36), (15, 38), (20, 36)))
    return stand(c)


def pillar_ice():
    c = spires(I, 8, snow=True)
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    drift = ellipse(45, 30, 14.5, 41, 13, 2.6) & (yy > 39 + np.sin(xx / 2.3))
    c.fill(drift, I, np.where(yy < 42, 5, 4))
    return stand(c, bed=drift)


def pillar_vault():
    """A round one, fluted, gold at its head and at its foot: they had it brought from the sea, one king each."""
    c, yy, xx = canvas(28, 56)
    for i, t in enumerate((3, 5, 4, 1, 4, 5, 3, 1, 3, 4, 2, 0, 2, 2, 0, 1)):
        c.rect(6 + i, 11, 6 + i, 44, C(R, t))
    for y, a, b, t in ((2, 3, 24, 4), (3, 3, 24, 3), (4, 3, 24, 1), (5, 4, 23, 4), (6, 4, 23, 3), (7, 5, 22, 2), (8, 5, 22, 1), (9, 6, 21, 3), (10, 6, 21, 1), (45, 6, 21, 4), (46, 5, 22, 3), (47, 5, 22, 1)):
        c.rect(a, y, b, y, C(G, t)); c.rect((a + b) // 2 + 3, y, b, y, C(G, max(0, t - 1)))
    for x in (4, 20):  # its scrolls
        c.map(x, 5, ['Yyy', 'YzY', '.yz'], GOLD)
    c.rect(3, 48, 24, 53, C(R, 2)); c.rect(3, 48, 24, 48, C(R, 5)); c.rect(3, 49, 16, 49, C(R, 3)); c.rect(20, 49, 24, 53, C(R, 1)); c.rect(3, 53, 24, 53, C(R, 0))
    for pts in ([(9, 18), (11, 22), (10, 27)], [(17, 33), (15, 37), (17, 41)]):
        for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
            c.line(x0, y0, x1, y1, C(R, 0))
    return stand(c)


def rock(ramp, k, dark=0, over=None):
    """A stone that lies as it fell: the one a slab, chipped (cracked through, it was struck at by whoever came by), the other split, its half beside it."""
    c = Cel(34, 28)
    planes(c, ((([(3, 16), (9, 9), (22, 8), (29, 13), (23, 17), (8, 18)], 4), ([(3, 16), (8, 18), (9, 24), (4, 23)], 3), ([(8, 18), (23, 17), (24, 24), (9, 24)], 2), ([(23, 17), (29, 13), (30, 20), (24, 24)], 1)),
               (([(4, 13), (8, 5), (14, 3), (17, 9), (11, 12)], 4), ([(4, 13), (11, 12), (11, 24), (5, 24), (3, 19)], 3), ([(11, 12), (17, 9), (18, 23), (11, 24)], 2), ([(14, 3), (18, 7), (21, 14), (20, 21), (18, 23), (17, 9)], 1),
                ([(19, 18), (23, 14), (28, 16), (24, 19)], 4), ([(19, 18), (24, 19), (24, 25), (19, 25)], 3), ([(24, 19), (28, 16), (31, 21), (29, 25), (24, 25)], 1)))[k], ramp,
           (((9, 9, 22, 8), 5), ((4, 16, 8, 18), 5), ((9, 18, 22, 17), 3)) if k == 0 else (((8, 5, 14, 3), 5), ((4, 13, 10, 12), 5), ((19, 18, 23, 14), 5)),
           ([(16, 9), (15, 12)],) if k == 0 else ([(9, 13), (7, 17), (9, 21)],))
    if dark:
        c.shade(c.a, -dark)
    if over:
        over(c)
    return c


def spill(w, h, seed):
    """Coin that slid down a heap and was never picked up: thick in the middle, one here and one there at its edge."""
    c, yy, xx = canvas(w, h)
    g = rng(seed)
    q = np.hypot((xx - w / 2.) / (w / 2. - 4), (yy - h / 2.) / (h / 2. - 3)) + (noise(h, w, 9, seed, 5) - .5) * .8
    c.fill(q < .42, G, 1); c.fill((q < .42) & (noise(h, w, 4, seed + 1, 3) > .5), G, 2)
    for _ in range(w * h // 6):
        x, y = int(g.integers(3, w - 6)), int(g.integers(3, h - 5))
        if q[y, x] > .98 or g.random() < q[y, x] * .92:
            continue
        t = 3 if x < w * .62 else 2
        c.map(x, y, ['.ab', 'bbc'], {'a': C(G, t + 1), 'b': C(G, t), 'c': C(G, t - 2)})
    for _ in range(5):
        x, y = int(g.integers(w // 4, w * 3 // 4)), int(g.integers(h // 4, h * 3 // 4))
        shining(c, x, y, G, 5)
    return framed(c), {'foot': [w // 2, h - 1], 'cells': [0, 0], 'lies': 'floor'}


def stair_in(ramp, lip=3, trim=None, step=None):
    """The way up from a floor to the one over it: no day in it, only what a lamp on the landing lets fall down the steps."""
    c, facts = stair_up(ramp, lip, trim, step)
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    out = np.isin(c.c // 8, [RAMP['mist'], RAMP['fen']])
    c.glow[:] = -1
    # the back of the landing, in the stair's own stone, lit from the left
    q = np.hypot((xx - 13) / 8., (yy - 21) / 9.)
    c.fill(out, ramp, np.select([q < .62, q < 1.05], [2, 1], 0))
    c.fill(out & (yy < 9) , 'ink', 0)
    for y in (14, 20, 26):  # its courses
        c.fill(out & (yy == y) & (q < 1.5), ramp, 0)
    for x, y in ((14, 11), (20, 11), (11, 17), (18, 17), (22, 17), (15, 23), (21, 23)):
        c.fill(out & (xx == x) & (yy >= y - 2) & (yy <= y + 2) & (q < 1.4), ramp, 0)
    glow_ = lambda x, y, t: (c.dot(x, y, C('flame', t)), c.glow.__setitem__((y, x), C('flame', t)))
    for x, y, t in ((11, 15, 3), (11, 16, 4), (12, 16, 3), (11, 17, 3), (10, 16, 2), (11, 14, 2)):
        glow_(x, y, t)
    c.rect(10, 18, 12, 18, C(S, 3)); c.rect(11, 19, 11, 20, C(S, 1))
    return c, facts


def stair_under(ramp, lip=3, trim=None, step=None):
    """The way down where the rock comes to the floor's edge: an arch in its face, and the steps going in under it, one below the other, till they can't be told."""
    c, yy, xx = canvas(34, 44)
    hole = doorway(c, 16.5, 15, 10.6, 11, 42, 5, ramp, lip, 61)
    r, y = step or ramp, 43
    for k, tall in enumerate((7, 6, 5, 4)):  # each further off: lower, darker, thinner, and less of it between its walls
        a, b, t = 7 + k * 3 // 2, 26 - k * 3 // 2, lip + 1 - k
        c.rect(6, y - tall + 1, a - 1, y, C(ramp, max(0, 2 - k))); c.rect(b + 1, y - tall + 1, 27, y, C(ramp, max(0, 1 - k)))  # the walls going down with it
        for x in range(a, b + 1):
            hollow = int(round(1.5 * np.sin(np.pi * (x - a) / (b - a)) ** 2)) if tall > 4 else 0
            shade = 1 if x > b - 4 + k // 2 else 0
            c.rect(x, y - tall + 1, x, y, INK)
            c.rect(x, y - tall + 2 + hollow, x, y, C(r, max(0, t - 1 - shade)))  # its tread
            c.dot(x, y - tall + 2 + hollow, C(r, max(0, t + 1 - shade)))  # its edge, worn, and the light on it
        y -= tall
    if trim:
        for x in range(5, 29):
            if (x * 7) % 23 > 5:
                c.dot(x, 1, C(*trim))
    c.outline()
    return framed(c), {'foot': [17, 43], 'cells': [1, 1], 'lies': 'flat'}


def stair_out(ramp, lip=3, trim=None, step=None):
    """The floor given way: a flight that climbs out of it between two broken walls, the day falling down its steps."""
    c, facts = stair_up(ramp, lip, trim, step)
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    g = rng(77)
    for side in (0, 1):  # its walls, broken off lower and lower towards us
        for x in range(1, 8):
            px = x if side == 0 else c.w - 1 - x
            c.c[:26 - (x if x < 4 else 4) // 2 + int(g.integers(0, 2)) + (6 - x) * (x < 6), px] = -1
    c.c[:27, 8:26] = -1
    c.glow[:] = -1
    m = c.a & (c.c != INK) & (yy < 33) & (xx > 7) & (xx < 26)
    c.fill(m, 'mist', np.where(yy < 27, 4, np.where(yy < 30, 3, 2))); c.glow = np.where(m, c.c, c.glow)
    c.outline()
    out = Cel(c.w, 30)  # all that is left of it stands low
    out.c, out.glow = c.c[-30:], c.glow[-30:]
    return framed(out), dict(facts, foot=[17, 29])


def watch_bell():
    """The watch's, in a frame a cell wide: the same casting as the great one, and what a hand can ring. It hangs apart, that it may swing."""
    c, yy, xx = canvas(30, 42)
    for x in (3, 23):
        post(c, x, 8, 40, (4, 3, 2, 1), 'soil')
        c.rect(x - 1, 38, x + 4, 40, C(S, 2)); c.rect(x - 1, 38, x + 4, 38, C(S, 4))
    plank(c, 1, 4, 28, 8, 3, 'soil'); c.rect(1, 8, 28, 8, C('soil', 0))
    for i in range(4):
        c.dot(7 + i, 12 - i, C('soil', 4)); c.dot(8 + i, 12 - i, C('soil', 2)); c.dot(22 - i, 12 - i, C('soil', 3)); c.dot(21 - i, 12 - i, C('soil', 1))
    c.rect(12, 9, 17, 10, C(S, 2)); c.rect(12, 9, 17, 9, C(S, 4))
    return stand(c, hook=(15, 11))


def swinging():
    c = Cel(18, 30)
    c.map(2, 2, BELL, dict(BRASS, G=C('oldgold', 4), g=C('oldgold', 2), d=C('oldgold', 1), D=C('oldgold', 0)))
    c.outline()
    for y in range(16, 27):
        c.dot(9, y, C('thatch', 4 if y % 2 else 2))
    c.rect(8, 26, 10, 27, C('thatch', 4)); c.dot(10, 27, C('thatch', 2))
    return c, {'foot': [9, 2], 'cells': [0, 0], 'lies': 'stand'}


def small_bell():
    """Over the heads of those it calls."""
    c = Cel(11, 12)
    c.map(2, 2, ['..dg...', '.dgGg..', '.gGggd.', '.gGggd.', 'dGgggdD', 'kkkkkkk', '...D...'], dict(BRASS, G=C('oldgold', 5)))
    c.outline()
    return c, {'foot': [5, 11], 'cells': [0, 0], 'lies': 'stand'}


# ---- the bosses' halls

def flagged(w, h, ramp, seed, lip, trim=None):
    """A low step to stand on, seen from the south: worn flags, a lit edge, and the riser under it."""
    c, yy, xx = canvas(w + 2, h + 2)
    g = rng(seed)
    for inset, drop, t in ((0, 4, lip - 1), (7, 4, lip)):
        x0, y0, x1, y1 = 1 + inset, 1 + inset * (0 if inset else 1), w - inset, h - inset
        top = (xx >= x0) & (xx <= x1) & (yy >= y0) & (yy <= y1 - drop)
        c.rect(x0, y1 - drop + 1, x1, y1, C(ramp, max(0, t - 2))); c.rect(x0, y1, x1, y1, INK); c.rect(x0, y1 - drop + 1, x1, y1 - drop + 1, C(ramp, max(0, t - 1)))
        c.fill(top, ramp, 0)
        y, row = y0, 0
        while y < y1 - drop:
            tall = min(int(g.integers(9, 13)), y1 - drop - y + 1)
            tall = tall if y1 - drop - y - tall > 4 else y1 - drop - y + 1
            x = x0 - int(g.integers(0, 8))
            while x <= x1:
                wide = int(g.integers(12, 19))
                a, b = max(x, x0), min(x + wide - 2, x1)
                if b - a > 2:
                    stone(c, [(a, y), (b, y), (b, y + tall - 2), (a, y + tall - 2)], ramp, t - (g.random() < .3), seed + row * 37 + a, turn=.3, chip=.4, calm=True)
                x += wide
            y += tall; row += 1
        c.rect(x0, y1 - drop, x1, y1 - drop, C(ramp, t + 1))
        if trim and inset:
            for x in range(x0 + 2, x1 - 1):
                if (x * 7) % 23 > 4:
                    c.dot(x, y1 - drop - 2, C(*trim))
    c.c[1, 1] = c.c[1, w] = c.c[h, 1] = c.c[h, w] = -1
    return framed(c), {'foot': [(w + 2) // 2, h + 1], 'cells': [w // 16, h // 16], 'lies': 'floor'}


def font_steps():
    """The two steps under the font, cut round out of the reef as its bowl is: worn wedges, one or two gone, the sand up over their edge."""
    w, h = 70, 52
    c, yy, xx = canvas(w, h)
    g, cx = rng(21), 34.5
    for rx, ry, cy, drop, t, n in ((33.2, 20.4, 22.5, 5, 2, 17), (24.2, 13.4, 19, 5, 3, 13)):
        top = ellipse(h, w, cx, cy, rx, ry)
        low = move(top, 0, drop)
        side = low.copy()
        for k in range(1, drop):
            side |= move(top, 0, k)
        f = (xx - cx) / rx
        c.fill(side & ~top, 'reef', np.where(f < -.3, t - 1, max(1, t - 2)))
        c.fill(low & ~move(top, 0, drop - 1) & ~top, 'reef', 0)
        # its wedges round the slab the bowl stands on, no two as wide, each its own tone, the joints between them running down the riser
        wide = np.cumsum(g.uniform(.7, 1.3, n))
        turn = np.mod(np.arctan2((yy - cy) / ry, f) / (2 * np.pi) + .02 * n, 1)
        wedge = np.searchsorted(wide / wide[-1], turn).clip(0, n - 1) + 1
        wedge[np.hypot(f, (yy - cy) / ry) < .56] = 0
        worn = np.array([t] + [t - (g.random() < .4) for _ in range(n)])
        beside, over = wedge != np.roll(wedge, 1, 1), wedge != np.roll(wedge, 1, 0)
        joint = np.where(np.abs(f) * rx < np.abs(yy - cy) * 1.2, beside, over) | (((wedge == 0) != (np.roll(wedge, 1, 0) == 0)))
        c.fill(top, 'reef', worn[wedge])
        c.fill(top & ~joint & np.roll(joint, 1, 1) & (noise(h, w, 4, 5) > .55), 'reef', t + 1)
        c.fill(top & joint, 'reef', max(0, t - 2))
        c.fill(top & ~move(top, 0, -1) & (yy > cy), 'reef', t + 1)
        c.fill(top & ~move(top, 0, 1) & (yy < cy), 'reef', t - 1)
        for x in np.argwhere((joint & top & ~move(top, 0, -1) & (yy > cy)).any(0))[::2, 0]:
            y = int(np.argwhere(top[:, x]).max())
            c.rect(x, y + 1, x, y + drop - 1, C('reef', 0))
    # what the sea does to it: a wedge of the low step gone at the front, one at the back, sand over the rest of its edge
    rim = np.hypot((xx - cx) / 33.2, (yy - 24.5) / 22.4)
    sand = noise(h, w, 5, 9)
    a = np.degrees(np.arctan2((yy - 22.5) / 20.4, (xx - cx) / 33.2))
    gone = (rim > .8 + .24 * sand) & (((a > 118) & (a < 152)) | ((a > -62) & (a < -34)))
    gone |= rim > .93 + .16 * sand
    gone &= np.hypot((xx - cx) / 25.5, (yy - 21.5) / 17) > 1
    c.c[gone & c.a] = -1
    c.fill(c.a & grow(gone), 'reef', 1)
    for x, y in ((9, 41), (13, 43), (54, 5), (60, 9), (62, 34)):
        c.rect(x, y, x + 2, y, C('reef', 3)); c.rect(x, y + 1, x + 2, y + 1, C('reef', 0))
    for x, y, n in ((14, 24, 5), (44, 36, 6), (24, 30, 7), (55, 21, 4)):  # wet
        c.rect(x, y, x + n, y, C('slate', 4)); c.rect(x + 2, y + 1, x + n - 1, y + 1, C('slate', 3))
    return framed(c), {'foot': [35, h - 1], 'cells': [4, 3], 'lies': 'floor'}


def font(frame):
    """The caller's font: a bowl cut out of the reef itself, and the sea in it, turning, that nobody pours in."""
    c, yy, xx = canvas(52, 44)
    cx = 25.5
    # its foot and its bowl
    foot_ = ellipse(44, 52, cx, 38, 13, 4) | ((np.abs(xx - cx) < 9 + (38 - yy) * .12) & (yy > 24) & (yy < 38))
    c.fill(foot_, 'reef', np.where(xx < cx - 4, 3, np.where(xx > cx + 5, 1, 2)))
    bowl = (np.hypot((xx - cx) / 22.4, (yy - 15) / 17.) < 1) & (yy >= 15)
    c.fill(grow(bowl) & foot_, 'reef', 0)
    f = (xx - cx) / 22.4
    c.fill(bowl, 'reef', np.select([f < -.62, f < -.1, f < .45], [3, 3, 2], 1)); c.fill(bowl & (yy > 25 - f * 4), 'reef', np.where(f < -.2, 2, 1))
    for k in np.linspace(-.9, .9, 9):  # fluted, as a shell is
        for y in range(18, 33):
            x = cx + k * 22.4 * np.sqrt(max(0, 1 - ((y - 15) / 17.) ** 2))
            c.dot(x, y, C('reef', 1 if k < .3 else 0)) if bowl[y, int(x)] else None
            c.dot(x + 1, y, C('reef', 4 if k < -.2 else 3 if k < .3 else 2)) if 0 <= x + 1 < 52 and bowl[y, int(x) + 1] and y < 27 else None
    rim = ellipse(44, 52, cx, 14.5, 23.4, 9.4); sea = ellipse(44, 52, cx, 14.5, 20, 7)
    c.fill(rim, 'reef', np.where(yy > 15, 4, 3)); c.fill(rim & ~move(rim, 0, 1), 'reef', 4); c.fill(rim & ~move(rim, 0, -1) & (yy > 14), 'reef', 2)
    c.fill(grow(sea) & rim, 'reef', 0)
    # the sea in it: three arms of foam going round, the deep in the middle
    q, a = np.hypot((xx - cx) / 20., (yy - 14.5) / 7.), np.arctan2((yy - 14.5) / 7., (xx - cx) / 20.)
    arm = np.mod(a * 3 / (2 * np.pi) + 1.5 * q - frame / 6., 1)
    t = np.select([q < .22, arm < .16, arm < .34, arm < .6], [0, 5, 4, 3], 2)
    t = np.where(q > .86, np.minimum(t, 3), t)
    c.fill(sea, 'water', t)
    c.glow = np.where(sea & (t >= 3), c.c, c.glow)
    for x, n in ((5, 9), (8, 5), (41, 11), (45, 7), (33, 4)):  # weed over its lip
        for j in range(n):
            c.dot(x + int(round(np.sin(j * .9 + x))), 18 + j, C('fen', 3 if j < 3 else 2 if j < n - 2 else 1))
    c.outline()
    for x, y in ((16, 31), (18, 33), (30, 32)):  # barnacles
        c.map(x, y, ['ab', 'bc'], {'a': C('reef', 5), 'b': C('reef', 4), 'c': C('reef', 1)})
    return framed(c)


def heart():
    """A boulder of black ore, split by what burns in it, on coals that nobody feeds."""
    c, yy, xx = canvas(68, 66)
    g = rng(17)
    bed = ellipse(66, 68, 33.5, 50, 31, 13)
    c.fill(bed, 'blackiron', 1); c.fill(bed & (yy > 56), 'blackiron', 0)
    coals = ellipse(66, 68, 33.5, 49.5, 27, 10)
    hot = lambda m, ramp, t: (c.fill(m, ramp, t), c.glow.__setitem__(m, c.c[m]))
    hot(coals, 'flame', 0)
    for _ in range(150):
        x, y = 33.5 + g.normal(0, 13), 49.5 + g.normal(0, 4.6)
        if not coals[int(np.clip(y, 0, 65)), int(np.clip(x, 0, 67))]:
            continue
        near = 1 - np.hypot((x - 33.5) / 27, (y - 49.5) / 10)
        lump = ellipse(66, 68, x, y, 1.9, 1.3) & coals
        if g.random() < .45:
            c.fill(lump, 'blackiron', 2 if g.random() < .4 else 1)
            hot(lump & ~move(lump, 0, -1), 'flame', 1)
        else:
            hot(lump, 'flame', 1 + int(near * 2.4 + g.random()))
            c.fill(lump & ~move(lump, 0, -1), 'blackiron', 0)
    # the heart: planes of black iron
    planes(c, (([(12, 26), (18, 13), (30, 5), (41, 7), (50, 17), (55, 32), (52, 45), (42, 54), (26, 55), (14, 46)], 2),
               ([(18, 13), (30, 5), (33, 17), (24, 25), (12, 26)], 4), ([(30, 5), (41, 7), (44, 18), (33, 17)], 3),
               ([(12, 26), (24, 25), (26, 41), (14, 46)], 3), ([(44, 18), (50, 17), (55, 32), (52, 45), (45, 35)], 1), ([(26, 41), (36, 39), (42, 54), (26, 55)], 1),
               ([(45, 35), (52, 45), (42, 54), (36, 39)], 0)), 'blackiron',
           (((18, 13, 30, 5), 5), ((30, 5, 41, 7), 5), ((12, 26, 24, 25), 5), ((33, 17, 24, 25), 5), ((12, 27, 14, 45), 4), ((33, 17, 44, 18), 4)))
    cut = grow(c.a) & ~c.a
    # what burns in it, in one great split and what runs off it
    for pts, wide in (([(36, 10), (34, 18), (37, 25), (32, 32), (35, 40), (31, 48), (33, 54)], 3), ([(37, 25), (44, 27), (50, 33)], 1), ([(32, 32), (24, 34), (18, 40)], 2), ([(34, 18), (27, 19), (21, 17)], 1), ([(35, 40), (42, 43), (45, 49)], 1)):
        for k in range(len(pts) - 1):
            (x0, y0), (x1, y1) = pts[k], pts[k + 1]
            n = int(max(abs(x1 - x0), abs(y1 - y0)))
            for i in range(n + 1):
                x, y = x0 + (x1 - x0) * i / n, y0 + (y1 - y0) * i / n
                half = wide * (.55 + .45 * np.sin((k + i / n) * 1.9 + wide))
                for d in range(-int(round(half)) - 1, int(round(half)) + 2):
                    q = abs(d) / max(half, .6)
                    px, py = int(round(x + d)), int(round(y))
                    if q > 1.01 + 1 / max(half, .6):
                        continue
                    if q > 1:
                        c.dot(px, py, C('flame', 0)); c.glow[py, px] = C('flame', 0)
                    else:
                        t = 4 if q < .35 and wide > 2 else 3 if q < .6 else 2
                        c.dot(px, py, C('flame', t)); c.glow[py, px] = C('flame', t)
    return stand(c, cells=(4, 4), flame=[33, 40])


BOARD_THINGS = {
    'plate': (['.abbbc.', 'abcccbc', '.bbbbc.'], {'a': C(S, 5), 'b': C(S, 4), 'c': C(S, 2)}),
    'mug': (['.aab.', 'abbbc', 'akkkc', 'abbbcc', 'abbbc', '.bcc.'], {'a': C(T, 5), 'b': C(T, 4), 'c': C(T, 1), 'k': C(T, 0)}),
    'fallen': (['.aabbk.', 'abbbbkk', 'abbbbkk', '.bbcck.'], {'a': C(T, 5), 'b': C(T, 4), 'c': C(T, 1), 'k': C(T, 0)}),
    'loaf': (['..aabb..', '.aabbbc.', 'abbbbbcc', '.cccccc.'], {'a': C('earth', 4), 'b': C('earth', 3), 'c': C('earth', 1)}),
    'jug': (['.abb.', '.akb.', '.abb.', 'abbbc', 'abbbcc', 'abbbc.', 'abbcc', '.bcc.'], {'a': C('slate', 4), 'b': C('slate', 3), 'c': C('slate', 1), 'k': C('slate', 0)}),
}


def table():
    """The garrison's own, laid for a supper that a bell cut short: twelve places, and dust on all of them."""
    w = 194
    c, yy, xx = canvas(w, 46)
    # its boards, seen from above, then its edge
    c.rect(2, 9, w - 3, 30, C(T, 3))
    for k, y in enumerate((9, 14, 19, 24)):
        c.rect(2, y, w - 3, y + 4, C(T, 3 + (k % 2 == 0))); c.rect(2, y + 4, w - 3, y + 4, C(T, 1)); c.rect(2, y, w - 3, y, C(T, 4))
        for x in range(9 + k * 17, w - 8, 61):  # where two planks meet
            c.rect(x, y, x, y + 4, C(T, 1))
    c.fill((yy >= 9) & (yy <= 28) & (xx > 1) & (xx < w - 2) & (noise(46, w, 9, 5, 3) > .74), T, 2)
    c.rect(2, 29, w - 3, 32, C(T, 2)); c.rect(2, 29, w - 3, 29, C(T, 5)); c.rect(2, 32, w - 3, 32, C(T, 0))
    for x in (8, 66, 124, 180):  # its trestles
        c.rect(x, 33, x + 5, 41, C(T, 2)); c.rect(x, 33, x, 41, C(T, 3)); c.rect(x + 5, 33, x + 5, 41, C(T, 0)); c.rect(x - 2, 40, x + 7, 42, C(T, 2)); c.rect(x - 2, 40, x + 7, 40, C(T, 4))
    c.fill((yy >= 33) & (yy <= 38) & (xx > 3) & (xx < w - 4) & ~c.a, 'ink', 0)
    # a runner of the garrison's blue down the middle
    m = (yy >= 16) & (yy <= 21) & (xx > 10) & (xx < w - 11)
    c.fill(m, 'slate', 2); c.fill(m & (yy == 16), 'slate', 3); c.fill(m & (yy == 21), 'slate', 1); c.fill(m & (xx % 23 < 2), 'slate', 1)
    put = lambda what, x, y: c.map(x, y, *BOARD_THINGS[what])
    for k in range(6):
        x = 14 + k * 30
        put('plate', x, 11); put('plate', x + 7 + k % 3, 24)
        put('mug' if k != 3 else 'fallen', x + 10, 9 + k % 2); put('mug' if k % 4 != 1 else 'fallen', x + 18, 22)
    put('loaf', 60, 16); put('loaf', 128, 17); put('jug', 88, 12); put('jug', 164, 13)
    for x in (36, 102, 146):  # candles, still burning: who lit them?
        c.rect(x - 2, 20, x + 3, 21, C(S, 2)); c.rect(x - 2, 20, x + 1, 20, C(S, 4))
        for d, t in ((0, 5), (1, 3)):
            c.rect(x + d, 14, x + d, 20, C('plaster', t))
        for y, t in ((13, 3), (12, 4), (11, 3), (10, 2)):
            shining(c, x, y, 'flame', t)
        shining(c, x + 1, 12, 'flame', 3)
    # the bench before it, one end pushed back in a hurry
    for x0, x1, y in ((12, 92, 37), (100, 178, 38)):
        c.rect(x0, y, x1, y + 2, C(T, 3)); c.rect(x0, y, x1, y, C(T, 5)); c.rect(x0, y + 2, x1, y + 2, C(T, 0))
        for x in (x0 + 5, x1 - 8):
            c.rect(x, y + 3, x + 3, y + 5, C(T, 2)); c.rect(x + 3, y + 3, x + 3, y + 5, C(T, 0))
    return stand(c, cells=(12, 2))


SEAT = """
....yY..Yy....
...abbbbbbc...
..abbbbbbbbc..
..abbbkbbbbc..
.aabkbkbkbbcc.
.abbkkkkkbbcc.
.abbbkkkbbbcc.
.abbbkkkbbbcc.
.abbkkkkkbbcc.
.abbbbbbbbbcc.
.abbbbbbbbbcc.
.abrrrrrrrbcc.
.abrRRRRRrbcc.
.abrRRRRRrbcc.
.abrRRRRrrbcc.
.abrRRRRRrbcc.
aabrRRRRRrbccc
abbbrrrrrbbbcc
abkkkkkkkkkbcc
abrRRRRRRRrbcc
abrRRRRRRRrbcc
abrrrrrrrrrbcc
aabbbbbbbbbccc
abbbbbbbbbbbcc
abkkkkkkkkkbcc
abkk.....kkbcc
abk.......kbcc
abk.......kbcc
abk.......kbcc
bbk.......kccc""".split()


def chair():
    """The Captain's, at the head: the garrison's tower cut in its back. He sat in it once more than he should have."""
    c = Cel(20, 38)
    c.map(3, 4, SEAT, {'a': C(T, 5), 'b': C(T, 3), 'c': C(T, 1), 'k': C(T, 0), 'r': C('slate', 1), 'R': C('slate', 3), 'y': C(G, 2), 'Y': C(G, 4)})
    return stand(c)


def stub():
    """The candle Liane left in the window, or one like it: what the wyrm sleeps round."""
    c = Cel(18, 20)
    c.map(4, 10, ['..aab...', '..aabb..', '..aab...', '.aaabb..', 'gGGGGGzg', '.zggggz.'], {'a': C('plaster', 5), 'b': C('plaster', 3), 'G': C(G, 4), 'g': C(G, 3), 'z': C(G, 1)})
    c.outline()
    c.dot(7, 9, INK)
    for x, y, t in ((7, 8, 3), (7, 7, 4), (7, 6, 4), (8, 7, 3), (6, 7, 2), (7, 5, 3), (7, 4, 2), (8, 6, 2), (6, 8, 2), (8, 8, 2)):
        shining(c, x, y, 'flame', t)
    return framed(c), {'foot': [9, 17], 'cells': [0, 0], 'lies': 'stand', 'flame': [7, 7]}


def more():
    out = {'sleepers_%d%s' % (m, '_%d' % (v + 1) if v else ''): sleepers(m, v) for m in (1, 2, 3, 4, 5, 6, 8, 9, 10, 12) for v in range(3)}
    stone_ = {'sea': ('reef',), 'crypt': (S,), 'mine': ('pit', 3, None, T), 'ice': ('glacier',), 'vault': (R, 3, (G, 2))}
    out.update({'%s_%s' % (name, look): made(*how) for look, how in stone_.items() for name, made in (('stair_in', stair_in), ('stair_out', stair_out), ('stair_under', stair_under))})
    barnacled = lambda c: (c.outline(), barnacles(c, ((9, 20), (13, 22))))
    fallen = (((7, 23, 9, 6, 2, 1), (17, 24, 13, 9, 3, -1), (26, 23, 6, 5, 1, 1), (12, 15, 8, 5, 3, 1)), ((9, 23, 13, 11, 2, 2), (21, 24, 11, 6, 3, 0), (14, 13, 7, 4, 3, -1), (27, 24, 4, 3, 2, 0)))
    bare = lambda c: (setattr(c, 'c', np.where((c.c >= 0) & (c.c // 8 == RAMP['fen']), C(R, 1), c.c)), c)[1]
    for k in (0, 1):
        crypt, vault = rubble_heap(S, fallen[k]), rubble_heap(R, fallen[1 - k])
        out.update({'boulder_%d_sea' % (k + 2): stand(rock('reef', k, 1, barnacled)), 'boulder_%d_mine' % (k + 2): stand(rock('pit', k)),
                    'boulder_%d_ice' % (k + 2): stand(rock(I, k, 0, lambda c: snowed(c, c.a.copy()))), 'boulder_%d_crypt' % (k + 2): crypt, 'boulder_%d_vault' % (k + 2): (bare(vault[0]), vault[1])})
    out.update({'pillar_sea': pillar_sea(), 'pillar_crypt': pier(), 'pillar_mine': prop_free(), 'pillar_ice': pillar_ice(), 'pillar_vault': pillar_vault(), 'gold_spill': spill(84, 38, 12)})
    out.update({'candles': candles(), 'bell_frame': watch_bell(), 'bell_hung': swinging(), 'bell_small': small_bell(), 'bars': bars('blackiron', S), 'bars_gilt': bars(G, G, False), 'strongbox': strongbox(), 'lever': lever(), 'king': king(), 'rail_bent': buckled(),
                'font': ([font(k) for k in range(6)], {'foot': [26, 43], 'cells': [3, 2], 'lies': 'stand', 'flame': [26, 15]}), 'font_steps': font_steps(),
                **garden(), **watch_floor(), **singers(), 'gardener': gardener(), 'heart': heart(), 'table': table(), 'chair': chair(), 'candle': stub(), 'dais': flagged(80, 48, R, 33, 3, (G, 2))})
    return out


if __name__ == '__main__':
    got = more()
    pack('dungeon_more', got)
    print(len(got))
