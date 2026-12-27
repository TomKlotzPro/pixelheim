"""The square's own: its garlands, its tubs, the oak's bench, a festival's table and fire, and the stone wyrm of its fountain. things.py packs them."""
from functools import cache

from clay import Clay, Joint, Skin
from great import folded, skull, wing
from things_shapes import *

LEAF = key(leaf='...dcba')


# ------------------------------------------------------------------ on a line

CLOTHS = [('rust', 3), (P, 3), ('slate', 3), ('straw', 2), ('moss', 4), ('wine', 3), ('tar', 4), ('tan', 3)]   # what the sun leaves of red, blue and yellow


def garland(dx, dy, sag, seed, lanterns):
    """A string of flags from one knot to the next, `dx` further on and `dy` lower. Cut from whatever was left over, and it
    has hung out a whole summer: no two alike, some torn, some gone. `lanterns`: how far along (0 to 1) a paper one hangs."""
    c, g = Cel(dx + 24, abs(dy) + sag + 44), rng(seed)
    x0, y0 = 12, 8 + max(0, -dy)
    at = lambda t: (x0 + dx * t, y0 + dy * t + sag * 4 * t * (1 - t))
    way = np.array([at(k / 400) for k in range(401)])
    far = np.concatenate([[0], np.cumsum(np.hypot(*np.diff(way, axis=0).T))])
    top = {}
    for x, y in way:
        top.setdefault(int(round(x)), int(round(y)))
    held = [far[int(t * 400)] for t in lanterns]
    along, last = 7.0, -1
    while along < far[-1] - 6:
        x = int(round(np.interp(along, far, way[:, 0])))
        fate, k = g.random(), int(g.integers(len(CLOTHS)))
        k = (k + 1) % len(CLOTHS) if k == last else k
        if fate > .1 and min(abs(along - h) for h in held) > 8:
            (ramp, t), last = CLOTHS[k], k
            long = (3, 5, 8, 9, 7, 4, 2) if fate > .4 else (5, 8, 8, 4) if fate > .25 else (4, 6, 7, 4, 5, 2)   # whole, turned by the wind, torn
            def flag(n):
                for i, deep in enumerate(long):
                    for j in range(deep):
                        n.dot(x - len(long) // 2 + i, top.get(x - len(long) // 2 + i, 0) + 1 + j, C(ramp, t + (i == 0 and j > 0) - (i == len(long) - 1 or j == 0)))
            lay(c, flag, line=(ramp, 0))
        along += float(g.uniform(9.5, 13.5))
    for (x, y), (nx, ny) in zip(way, way[1:]):                # the string over their hems
        c.line(round(x), round(y), round(nx), round(ny), C('thatch', 1))
    for x in list(top)[::7]:
        c.dot(x, top[x], C('thatch', 3))
    glow = []
    for k, h in enumerate(held):
        x = int(round(np.interp(h, far, way[:, 0])))
        ramp = ('pale', 'rust', 'pale')[k % 3]
        lay(c, lambda n: n.map(x - 3, top[x] + 1, PAPER_LANTERN, {'k': C(T, 1), 'a': (C(ramp, 4), C('flame', 4)), 'b': (C(ramp, 3), C('flame', 3)), 'c': (C(ramp, 2), C('flame', 2))}), line=(T, 0))
        glow.append([x, top[x] + 5])
    return done(c, x0 if dy > 0 else x0 + dx, flames=glow, sway=[[2, 2, dx + 20, abs(dy) + sag + 40]], tied=[[x0, y0], [x0 + dx, y0 + dy]])


PAPER_LANTERN = ['...k...', '..kkk..', '.abbbc.', 'aabbbcc', 'abbbbbc', 'aabbbcc', '.abbbc.', '..kkk..', '...k...']


# ------------------------------------------------------------------ the oak, the tubs and the feast

def mound(c, cx, foot, rx, ry):
    ball(c, cx, foot - ry * .4, rx, ry, 'leaf', (5, 4, 3, 2))
    c.c[foot + 1:], c.c = -1, c.c
    for k, x in enumerate(range(int(cx - rx) + 1, int(cx + rx) - 1, 3)):
        c.map(x, foot - 3 - (k * 2) % 4, ['d..', 'dd.', '.d.'] if k % 2 else ['..c', '.cc', '.c.'], LEAF)


def clay(c, cx, g, r):
    """A clay pot: its lip, and the salt on it where it dries."""
    def one(n):
        for y in range(g - r * 2 + 1, g + 1):
            half = r - (y - g + r * 2 - 1) * .2
            for x in range(int(round(cx - half)), int(round(cx + half)) + 1):
                n.dot(x, y, C('copper', 4 if x < cx - half * .4 else 3 if x < cx + half * .4 else 2))
        n.rect(cx - r - 1, g - r * 2 - 1, cx + r + 1, g - r * 2, C('copper', 3)); n.rect(cx - r - 1, g - r * 2 - 1, cx, g - r * 2 - 1, C('copper', 4)); n.rect(cx - r, g - r * 2 + 1, cx + r, g - r * 2 + 1, C('copper', 1))
    lay(c, one)


def tubs():
    """By the hall's wall, where whoever goes by has left one: a bay in a jar, clipped by eye, and a pot of daisies."""
    c, yy, xx = canvas(34, 46)
    g = 38
    c.rect(13, 14, 14, 25, C(T, 3)); c.rect(14, 14, 14, 25, C(T, 1))
    lay(c, ball, 13, 11, 6.6, 6.2, 'leaf', (5, 4, 3, 2))
    for x, y in ((9, 8), (13, 6), (15, 11), (11, 13)):
        c.map(x, y, ['ab', '.c'], LEAF)
    def jar(n):
        for y in range(25, g - 1):
            half = 3 + 2.6 * np.sin(np.pi * min(1, (y - 24) / 11) ** .8)
            for x in range(int(round(13.5 - half)), int(round(13.5 + half)) + 1):
                f = (x - 13.5) / half
                n.dot(x, y, C('tar', 4 if f < -.45 else 3 if f < .25 else 2))
        n.rect(9, 24, 18, 25, C('tar', 4)); n.rect(9, 25, 18, 25, C('tar', 2)); n.map(11, 28, ['5', '5', '4'], {'5': C('tar', 5), '4': C('tar', 4)})
    lay(c, jar)
    clay(c, 22, g + 2, 3)
    lay(c, mound, 22, g - 4, 4, 3); c.map(20, g - 8, ['w.w..', '.y.w.', 'w.w.w', '...w.'], {'w': C(P, 5), 'y': C('straw', 2)})
    ink(c)
    return done(c, 12)


def oak_bench():
    """Planks let into the oak's own roots, the year they gave up moving it. It stops short on the swing's side."""
    c, yy, xx = canvas(52, 34)
    cx, cy, up = 24, 9, 8                                     # the trunk's middle at the seat's height, and that height
    ring = lambda r: [(cx + r * np.cos(a), cy + r * .74 * np.sin(a)) for a in np.radians((-4, 60, 120, 143))]
    out, mid, inn = ring(22), ring(18.4), ring(14.6)
    seat = poly(34, 52, out + inn[::-1])
    for (x, y), t in zip((out[0], out[1], out[2], out[3]), (2, 3, 3, 3)):
        x, y = int(round(x)) - (x > cx) * 2, int(round(y))
        post(c, x, y, y + up, (t, t - 1, t - 2))
    c.fill(np.any([move(seat, 0, k) for k in (1, 2)], axis=0) & ~seat, T, 1)
    side = np.arctan2((yy - cy) / .74, xx - cx)
    c.fill(seat, T, np.where(side < np.radians(60), 3, 4))
    c.fill(seat & ~move(seat, 0, -1), T, np.where(side < np.radians(60), 2, 3)); c.fill(seat & ~move(seat, 0, 1), T, np.where(side < np.radians(60), 4, 5))
    for (x0, y0), (x1, y1) in zip(mid, mid[1:]):              # two planks wide, mitred at the turns
        c.line(round(x0), round(y0), round(x1), round(y1), C(T, 2))
    for p, q in ((out[1], inn[1]), (out[2], inn[2])):
        c.line(round(p[0]), round(p[1]), round(q[0]), round(q[1]), C(T, 1))
    ink(c)
    return done(c, cx)


def long_table():
    """What everybody brought: a pie, bread, a jug, pears, and the candle for later. A plank to sit on before it."""
    c, yy, xx = canvas(62, 44)
    g = 36
    for x in (9, 29, 48):
        post(c, x, 22, g - 3, (3, 2, 1))
    top = poly(44, 62, [(8, 14), (52, 14), (55, 21), (5, 21)])
    c.fill(top, P, 4); c.fill(top & (yy == 14), P, 5); c.fill(top & (xx > 42), P, 3)
    for x0, x1 in ((21, 19), (38, 39)):                       # it was folded in a chest all year
        c.line(x0, 14, x1, 21, C(P, 3))
    foot = 25 + np.round(1.4 * np.sin(xx / 5.2 + .8) + .8 * np.sin(xx / 2.3)).astype(int)
    hang = (yy > 21) & (yy <= foot) & (xx >= 5) & (xx <= 55)
    c.fill(hang, P, np.where(np.sin(xx / 2.6 + .4) > .1, 3, 2)); c.fill(hang & (xx > 42), P, 2); c.fill(hang & (yy == foot - 1), 'madder', 3); c.fill(hang & (yy == foot), P, 2)
    lay(c, ball, 16, 14, 5.4, 3.2, 'tan', (4, 3, 2, 1)); c.map(12, 12, ['.1..1..1.', '1..1..1..'], {'1': C('tan', 1)}); c.rect(11, 17, 21, 17, C(S, 4)); c.rect(12, 18, 20, 18, C(S, 2))   # the pie in its dish
    lay(c, lambda n: n.map(23, 6, ['.ss..', 'sSSr.', '.SSrr', 'sSSr.r', 'sSSRr.', 'sSSR..', 'sSSR..', '.SR...'], {'s': C('tar', 5), 'S': C('tar', 4), 'r': C('tar', 3), 'R': C('tar', 2)}))
    lay(c, ball, 33, 14.6, 4.4, 2.6, 'tan', (4, 3, 2, 1)); lay(c, ball, 38, 16, 3.8, 2.4, 'tan', (4, 3, 2, 1))                                          # bread
    for x in (31, 34, 37, 39):
        c.line(x, 13 + (x > 36), x + 1, 15 + (x > 36), C('tan', 1))
    c.rect(43, 10, 44, 15, C(P, 5)); c.rect(44, 11, 44, 15, C(P, 3)); c.map(43, 7, ['f.', 'Ff', 'f.'], {'f': (C('flame', 3), C('flame', 3)), 'F': (C('flame', 4), C('flame', 4))}); c.rect(41, 16, 46, 16, C(S, 3))
    for x, y in ((48, 14), (50, 16), (47, 17)):               # pears
        lay(c, ball, x, y, 1.8, 2, 'khaki', (5, 4, 3, 2)); c.dot(x, y - 3, C(T, 1))
    c.rect(26, 18, 30, 18, C(S, 4)); c.rect(27, 19, 31, 19, C(S, 2)); c.rect(40, 19, 43, 19, C(S, 4))
    plank(c, 9, 30, 51, 33, 3); c.rect(9, 31, 51, 31, C(T, 3)); c.rect(24, 30, 24, 33, C(T, 2))      # the plank
    for x in (13, 44):
        post(c, x, 34, g, (3, 2, 1))
    ink(c)
    return done(c, 30, flame=[43, 8])


def fire_bowl():
    """The forge's own work, three feet and a rim, with half an apple tree in it."""
    c, yy, xx = canvas(32, 34)
    g, cx = 28, 15
    for x, x1 in ((cx - 6, cx - 9), (cx + 6, cx + 9)):
        c.line(x, 20, x1, g, C(S, 1)); c.line(x + 1, 20, x1 + 1, g, C(S, 0))
    ball(c, cx, 17, 9.6, 7, S, (3, 2, 1, 0), yy > 15)
    solid(c, ellipse(34, 32, cx, 15.6, 10, 3), S, 3, 1)
    c.fill(ellipse(34, 32, cx, 15.6, 8.4, 2), 'cocoa', 0)
    for x0, y0, x1, y1 in ((8, 16, 17, 12), (22, 16, 13, 12), (11, 17, 20, 15)):
        c.line(x0, y0, x1, y1, C('cocoa', 2)); c.line(x0, y0 - 1, x1, y1 - 1, C('cocoa', 3))
    c.rect(cx - 6, 20, cx - 4, 20, C(S, 4))
    ink(c)
    return done(c, cx)


# ------------------------------------------------------------------ water

@cache
def stone_wyrm(z=.76):
    """Fafnyr as the village's mason remembers him, in clay (clay.py), then in stone: his neck arched over the water, his tail round the rock."""
    stone = lambda base=1, steps=(-.4, 0, .42, .85), **k: Skin(S, base, steps, **k)
    hide, horn, spike = stone(group='hide'), stone(2, (-.15, .3, .75), group='horn'), stone(2, (0, .6))
    c = Clay(80, 78, (42, 66), np.pi - .5)
    c.deep = .15
    at = lambda *p: tuple(np.array(p, float) * z)
    ball = lambda p, size, skin: c.ball(Joint(at(*p)), at(*size), skin)
    limb = lambda pts, thick, skin: c.limb([at(*p) for p in pts], at(*thick), skin)
    ball((-7, 8, 0), (9, 8, 7.6), hide)
    neck, thick = np.array(((-6, 9, 0), (1, 13, 0), (4, 22, 0), (0, 31, 0), (2, 39, 0), (9, 42, 0)), float), (8, 7.6, 6, 4.6, 4, 3.6)
    limb(neck, thick, hide)
    for i in range(1, 5):                                     # the crest down the back of his neck
        for k in (0, .5):
            p, q = neck[i] * (1 - k) + neck[i + 1] * k, neck[i + 1] - neck[i]
            q, r = q / np.linalg.norm(q), thick[i] * (1 - k) + thick[i + 1] * k
            out = np.array((-q[1], q[0], 0))
            limb((p + out * (r - 1), p + out * (r + 3.4) - q * 1.6), (2, .5), spike)
    skull(c, Joint(at(11, 40.5, 0)).to(0, 0, 0, pitch=-.75), .84, stone(group='head'), stone(2, (-.1, .5), group='jaw'), horn, jaw=.42, eye=['.kk', 'kk.'], key={'k': C(S, 0)},
          horns=((-1, 3, 2), (-6.5, 4.4, 3.4), (-12, 4.2, 4.4), (-16, 6.4, 4.6)))
    for k in (1, -1):
        limb(((3, 14, 5.4 * k), (9, 8.5, 6.6 * k), (7.5, 1.5, 6.4 * k)), (3.8, 2.8, 2.5), hide.like(group='arm%d' % k))
        ball((-6, 7, 6.4 * k), (6.8, 6.8, 3.6), hide.like(group='leg%d' % k))
        limb(((-4, 3, 8 * k), (3, 1.4, 8.2 * k)), (2.8, 2.4), hide.like(group='leg%d' % k))
        for f, s in ((9.5, 6.4), (5, 8.2)):
            for t in (-1.9, .6):
                limb(((f, 1, s * k + t), (f + 2.6, .2, s * k + t * 1.2)), (1.6, .7), horn.like(group=None))
    limb(((-14, 7, 0), (-20, 3.4, -4), (-18, 1, -12), (-8, -1.5, -16), (2, -3, -15)), (5, 3.8, 3, 2.4, 1.5), hide.like(group='tail'))
    c.sheet([at(*p) for p in ((1, -3, -15), (4, .2, -14.6), (10, -4, -13.6), (3, -6.4, -14.6))], spike)
    skin, bone = stone(1, (-.35, .1, .6), grain=folded, group='sail'), stone(2, (-.3, .1, .6), group='sail')
    for k, p, sail in ((1, (-1, 21, 4), ((0, 0, 0), (-1, 11, 3), (1, 22, 6), (-11, 30, 9), (-15, 20, 8), (-13, 9, 6), (-7, -4, 1))),
                       (-1, (-3, 20, -5), ((0, 0, 0), (-5, 11, 3), (-8, 22, 5), (-26, 27, 7), (-26, 13, 6), (-18, 2, 5), (-8, -8, 1)))):
        wing(c, Joint(at(*p)), k, [at(*q) for q in sail], skin, bone, horn)
    o = c.paint()
    o.c = np.where((o.c < 0) | (o.c == INK), o.c, C(S, 0) + np.clip(o.c % 8, 0, 5))   # his teeth too
    o.glow[:] = -1
    return o


def fountain(frame):
    """What the village asked its mason for was a dragon. He gave it water to pour, and two steps to sit on while it does."""
    w, h = 72, 88
    c, yy, xx = canvas(w, h)
    cx, g = 35, 62                                            # the middle of its foot, on the ground
    def tier(up, tall, rx, ry, joints):
        """A round of slabs: its top, `up` + `tall` off the ground, and the side it shows us."""
        top = ellipse(h, w, cx, g - up - tall, rx, ry)
        side = np.any([move(top, 0, k) for k in range(1, tall + 1)], axis=0) & ~top
        turn = (xx - cx) / rx
        c.fill(top, S, np.where(turn < .62, 4, 3))
        c.fill(top & ~move(top, 0, -1), S, np.where(turn < .5, 5, 4))   # the lip of the step, worn
        c.fill(side, S, np.where(turn < -.6, 2, np.where(turn < .4, 1, 0)))
        c.fill(side & ~move(top, 0, 1) & ~move(top, 0, 2), S, np.where(turn < -.6, 3, np.where(turn < .4, 2, 1)))
        for x in joints:                                      # its slabs, cut toward the middle
            low = int(round(g - up - tall + ry * np.sqrt(1 - (x / rx) ** 2)))
            for k in range(-4, tall + 1):
                px, py = int(round(cx + x * (1 + min(0, k) * .02))), low + k
                if (top | side)[py, px]:
                    c.dot(px, py, C(S, 0 if side[py, px] else 2))
        return top, side
    tier(0, 3, 28.5, 20.6, (-23, -9, 7, 20))
    tier(3, 3, 24.5, 17, (-16, 0, 14))
    wall, rx, ry = 7, 20.5, 13.2
    top, side = tier(6, wall, rx, ry, ())
    c.fill(side & ~move(top, 0, 1), S, np.where(xx < cx - 9, 3, np.where(xx < cx + 8, 2, 1)))
    y0 = g - 6 - wall                                         # the middle of the rim, where the water stands
    for x in range(-17, 19, 5):                               # its panels
        sag = y0 + ry * np.sqrt(1 - (x / rx) ** 2)
        for k in range(2, wall):
            c.dot(cx + x, int(sag) + k, C(S, 1 if x < 8 else 0)); c.dot(cx + x + 1, int(sag) + k, C(S, 4 if x < -6 else 3 if x < 8 else 2))
    c.fill(ellipse(h, w, cx, y0, 17.8, 10.8), S, 2)
    pool = ellipse(h, w, cx, y0 + 1, 17, 10)
    c.fill(pool, 'water', 3); c.fill(pool & (yy < y0 - 4), 'water', 2); c.fill(pool & ~move(pool, 0, 2), 'water', 1)
    def shine(x, y, n, tone=4):                               # light on the water, which shines at night too
        for i in range(int(x), int(x) + n):
            if pool[y, i]:
                c.dot(i, y, C('water', tone)); c.glow[y, i] = C('water', tone - 1)
    for k, (x, y, n) in enumerate(((cx - 3, y0 + 9, 8), (cx - 14, y0 + 6, 5), (cx + 7, y0 + 7, 6), (cx - 13, y0 - 1, 4), (cx - 5, y0 + 6, 5))):
        x += (0, 1, 2, 2, 1, 0)[(frame + k * 2) % 6]
        shine(x, y, n); shine(x + n // 2, y, 2, 5)
    for k, (x, y) in enumerate(((cx - 8, y0 + 8), (cx + 3, y0 + 7), (cx + 11, y0 + 5))):  # wishes
        if (frame + k * 2) % 6:
            c.dot(x, y, C('gold', 3)); c.dot(x + 1, y, C('gold', 4))
    lay(c, ball, cx + 6, y0 - 1, 11, 5, S, (3, 2, 2, 1))      # the rock he sits on
    c.map(cx + 11, y0 + 2, ['.ab.', 'bccb'], LEAF); c.map(cx - 3, y0 + 1, ['ab.', 'bcb'], LEAF)
    wyrm = stone_wyrm()
    left, top = cx + 7 - 42, y0 - 2 - 66
    c.put(wyrm, left, top)
    snout = np.argwhere(wyrm.a[:40])                          # the tip of his snout: the leftmost of his head
    snout = snout[snout[:, 1] <= snout[:, 1].min() + 3].max(0)
    x0, y1 = left + snout[1] - 1, top + snout[0]
    x2, y2 = x0 - 3, y0 + 4
    for i, y in enumerate(range(y1, y2 + 1)):                 # the water he pours, and where it falls
        x = int(round(x0 + (x2 - x0) * (i / (y2 - y1 + 1)) ** .45))
        for k in range(3):
            t = (5 if (i - frame * 2) % 6 < 3 else 4) - (k == 2)
            c.dot(x + k, y, C('water', t)); c.glow[y, x + k] = C('water', t - 1)
    r = 1 + frame % 3
    shine(x2 - r - 1, y2 + 1, 2, 5); shine(x2 + 2 + r, y2 + 1, 2, 5); shine(x2, y2 + 2, 3, 5)
    for x, y, n in ((cx - 21, g + 8, 4), (cx + 12, g + 13, 5), (cx - 6, g + 16, 3)):  # moss on the steps
        c.map(x, y, ['b' * n, 'c' * (n - 1)], LEAF)
    ink(c)
    return c


# ------------------------------------------------------------------ before a door

# Each stone of a doorstep: its middle, how far it reaches, how pale feet have worn it. The first row lies against the wall.
STEPS = [
    [(20, 4, 9, 4, 4), (36, 4, 8, 4, 4), (9, 4, 4, 3, 3), (13, 11, 6, 3, 3), (28, 12, 9, 4, 4), (42, 11, 5, 3, 3), (20, 18, 5, 2, 3), (36, 19, 4, 2, 3)],
    [(16, 4, 6, 4, 3), (30, 4, 9, 4, 4), (43, 4, 5, 3, 3), (22, 12, 8, 3, 4), (37, 12, 7, 4, 4), (10, 11, 4, 2, 3), (30, 19, 6, 2, 3)],
    [(24, 5, 12, 5, 4), (41, 4, 6, 4, 3), (10, 5, 4, 3, 3), (16, 13, 6, 3, 3), (32, 14, 8, 4, 4), (44, 12, 3, 2, 3), (24, 20, 4, 2, 3)],
]


def doorstep(k):
    """Flat stones let into the earth before a door, no ink round them: they lie as level as the ground."""
    c, yy, xx = canvas(54, 26)
    g = rng(910 + k)
    laid = np.zeros((26, 54), bool)
    for cx, cy, rx, ry, t in STEPS[k]:
        cx, cy, t = cx + 1, cy + 1, t - 1
        m = (np.abs((xx - cx) / (rx + .4)) ** 3 + np.abs((yy - cy) / (ry + .4)) ** 3 < 1) & (yy >= 1) & ~grow(grow(laid))
        laid |= m
        c.fill(move(m, 0, 1) & ~m, 'earth', 2)
        c.fill(m, S, t)
        c.fill(m & ~move(m, 0, 1), S, t + 1)
        c.fill(m & ~move(m, -1, 0) & (yy > cy - ry + 1), S, t - 1)
        c.fill(m & ~move(m, 0, -1), S, t - 1)
        for _ in range(rx // 3):  # where a chip has gone
            x, y = int(cx + g.integers(-rx + 2, rx - 1)), int(cy + g.integers(-1, max(ry - 1, 0) + 1))
            if m[y, x] and m[y, x + 1]:
                c.dot(x, y, C(S, t - 1)); c.dot(x + 1, y, C(S, t + 1))
        if rx > 7:  # one of them cracked
            x = cx - 2
            for y in range(cy - ry + 1, cy + 1):
                c.dot(x, y, C(S, t - 1)); x += int(g.integers(0, 2))
    return done(c, 27)


# ------------------------------------------------------------------ all of them

def pieces():
    return dict(**{'doorstep_%d' % k: doorstep(k) for k in range(len(STEPS))}, tubs=tubs(), oak_bench=oak_bench(), long_table=long_table(), fire_bowl=fire_bowl(), fountain=done([fountain(f) for f in range(6)], 35),
                garland_oak=garland(112, -49, 10, 8, (.3, .76)), garland_lamp=garland(150, 36, 13, 3641, (.385, .62, .84)), garland_dragon=garland(152, 16, 10, 23, (.27, .7)))
