"""The small life round the houses: washing, flowers, kitchen gardens, toys, hens, tools, water, graves. things.py packs them."""
from functools import cache

from clay import Clay, Joint, Skin
from great import folded, skull, wing
from things_shapes import *

LEAF = key(leaf='...dcba')


# ------------------------------------------------------------------ on a line

def bunting():
    """Thirty-two wide, and the next one ties on where this one ends."""
    c, yy, xx = canvas(48, 20)
    rope = lambda x: int(round(3 + 3.2 * np.sin(np.pi * ((x - 8) % 32) / 32)))
    cloth = [('red', 2), (P, 4), ('blue', 2), ('flame', 3), ('leaf', 4)]
    def flags(n):
        for k in range(5):
            x, (ramp, t) = 9 + k * 6 + (k > 2), cloth[k]
            for i in range(5):
                for j in range((3, 5, 7, 5, 3)[i]):
                    n.dot(x + i, rope(x + i) + 1 + j, C(ramp, t + (i < 2 and j > 0) - (i == 4 or j == 0)))
    lay(c, flags)
    for x in range(4, 46):
        c.dot(x, rope(x), C('thatch', 5 if x % 4 else 3))
        c.dot(x, rope(x) - 1, INK)
        if c.c[rope(x) + 1, x] < 0:
            c.dot(x, rope(x) + 1, INK)
    return done(c, 24, cut=(8, 39), sway=[[8, 4, 32, 12]])


# ------------------------------------------------------------------ flowers and vegetables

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


# ------------------------------------------------------------------ the quest's own

# ------------------------------------------------------------------ all of them

def pieces():
    p = dict(bunting=bunting(), fountain=done([fountain(f) for f in range(6)], 35))
    return p
