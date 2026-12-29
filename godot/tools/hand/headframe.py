"""Blackiron's great wheel over the mine's mouth: its headframe, behind and before the wheel, the wheel at every step of a turn, its rope,
and the crow that has it while it stands. python -B headframe.py [folder] packs assets/world/headframe.png, _lit.png and .json.

`hub`: where the axle is in each picture, by which the game lays them on one another (scripts/features/great_wheel/great_wheel.gd)."""
import sys
from places_matter import *

W_, H_ = 104, 98
AX, AY, R = 45, 33, 19        # the axle, and how far the rim's edge is from it
FOOT_X, FOOT_Y = 36, 85       # its near foot, on the rock behind the gate's
STEPS, ROW = 64, 8            # the pictures of a turn, so many to a piece
WOOD_, IRON_ = 'oak', 'blackiron'


def timber(c, x0, y0, x1, y1, wide, t, seed, ramp=WOOD_):
    """A squared beam from one point to another: the side that looks up in the light, the one under it dark, split along its grain."""
    yy, xx = M.grid_of(c)
    long = np.hypot(x1 - x0, y1 - y0)
    ux, uy = (x1 - x0) / long, (y1 - y0) / long
    along, off = (xx - x0) * ux + (yy - y0) * uy, (xx - x0) * -uy + (yy - y0) * ux
    if ux < .3 and uy > 0:                                    # steep: its left side is the lit one
        off = -off
    m = (along >= -.4) & (along <= long + .4) & (np.abs(off) <= wide / 2)
    c.fill(m, ramp, np.select([off < -wide / 2 + 1.1, off > wide / 2 - 1.1, off > wide / 2 - 2.1], [t + 1, t - 2, t - 1], t))
    g = rng(seed)
    for _ in range(int(long / 9)):                            # splits
        a, o = g.uniform(2, long - 8), g.uniform(-wide / 2 + 1.4, wide / 2 - 1.6)
        c.shade(m & (along > a) & (along < a + g.uniform(4, 9)) & (np.abs(off - o) < .5), -1)


def strap(c, x, y, w, h):
    """An iron plate over a joint, two bolts in it."""
    c.rect(x, y, x + w - 1, y + h - 1, C(IRON_, 2)); c.rect(x, y, x + w - 1, y, C(IRON_, 4)); c.rect(x, y + h - 1, x + w - 1, y + h - 1, C(IRON_, 1))
    c.dot(x + 1, y + 1, C(IRON_, 4)); c.dot(x + w - 2, y + h - 2, C('rust', 3))


def side(c, dx, dy, dim):
    """One side of the frame: the post over the shaft, the long leg that holds it against the pull, and what ties the two."""
    beam = lambda *a: lay(c, timber, *a)
    foot, heel = (FOOT_X + dx, FOOT_Y + dy), (AX + 36 + dx, 72 + dy)
    x, y = AX + dx, AY + dy
    beam(foot[0] + 2, 73 + dy, x + 19, 60 + dy, 3, 2 - dim // 2, 5 + dx)                   # the brace
    beam(foot[0], 58 + dy, x + (31 if dim else 36), 58 + dy, 4, 3 - dim, 3 + dx)           # the tie, proud of both; it holds the lamp
    beam(x + 1, y - 3, *heel, 5, 3 - dim, 1 + dx)
    lay(c, lump, [(heel[0] - 6, heel[1] + 3), (heel[0] - 5, heel[1] - 2), (heel[0] + 1, heel[1] - 4), (heel[0] + 6, heel[1] - 1), (heel[0] + 7, heel[1] + 3)], (heel[0] - 1, heel[1]), 'basalt', 2.4 - dim / 2)   # the rock it is wedged on
    beam(x - 1, y - 3, *foot, 5, 3 - dim, 2 + dx)


def back():
    c = Cel(W_, H_)
    side(c, 6, -4, 2)
    return c


def front():
    c = Cel(W_, H_)
    side(c, 0, 0, 0)
    yy, xx = M.grid_of(c)
    lay(c, lambda n: iron(n, ellipse(H_, W_, AX + .5, AY - .5, 5, 4.6), 4, 2, .95))        # the axle's block
    c.rect(AX - 1, AY - 2, AX + 1, AY, C(IRON_, 1)); c.rect(AX - 1, AY - 2, AX, AY - 1, C(IRON_, 4))
    for x, y, w, h in ((FOOT_X + 1, 55, 6, 7), (AX + 20, 55, 6, 7)):
        lay(c, strap, x, y, w, h)
    # the winch the rope is wound on, in under the leg
    for x in (AX + 9, AX + 23):
        lay(c, timber, x, 63, x + (1 if x < AX + 12 else -1), 73, 3, 2, x)
    lay(c, lambda n: [n.rect(AX + 12, 64 + i, AX + 21, 64 + i, C(GREY, t)) for i, t in enumerate((3, 4, 4, 3, 2, 2, 1))])
    for x in range(AX + 13, AX + 21, 3):
        c.rect(x, 65, x, 69, C(GREY, 1))
    c.map(LAMP[0] - 4, LAMP[1] - 7, PIT_LAMP, LAMP_KEY)
    return c


# A miner's lamp, not the tin one of the doors: a hook, a hood, one glass, a brass foot.
PIT_LAMP = ['...kk....', '..k43k...', '..k..k...', '.k4432k..', 'k443221k.', '.kYYyok..', '.kYyyok..', '.kYyyok..', 'k432221k.', '.kkkkkk..']
LAMP_KEY = {'k': INK, '1': C(IRON_, 1), '2': C(IRON_, 2), '3': C(IRON_, 3), '4': C(IRON_, 4),
            'Y': (C('slate', 4), C('flame', 4)), 'y': (C('slate', 3), C('flame', 3)), 'o': (C('slate', 1), C('flame', 2))}   # cold by day
LAMP = (AX + 33, 68)


def wheel(step):
    """Black iron, eight spokes, one of them mended in wood; drawn anew at each step of its turn."""
    n = 2 * R + 7
    c, m = Cel(n, n), n // 2
    yy, xx = np.mgrid[0:n, 0:n]
    dx, dy = xx - m, yy - m
    r, a = np.hypot(dx, dy), np.degrees(np.arctan2(dy, dx))
    turned = (a - step * 360 / STEPS) % 360
    light = np.cos(np.radians(a + 135))                       # its upper left
    for k in range(8):
        at = np.radians(k * 45 + step * 360 / STEPS)
        ca, sa = np.cos(at), np.sin(at)
        along, off = dx * ca + dy * sa, dy * ca - dx * sa
        lit = off * (sa - ca) > 0                             # the half of it that looks up and left
        spoke = (along > 2) & (along < R - 2) & (np.abs(off) <= (1.25 if k == 3 else .95))
        c.fill(spoke, WOOD_ if k == 3 else IRON_, np.where(lit, 4, 2) + (k == 3))
    rim = (r <= R + .4) & (r > R - 3.4)
    worn = ((turned > 20) & (turned < 74)) | ((turned > 160) & (turned < 196)) | ((turned > 262) & (turned < 318))
    t = np.clip(np.round(2.6 + 1.5 * light), 1, 4)
    c.fill(rim, IRON_, t); c.fill(rim & worn, 'rust', np.clip(t - 1, 1, 3))
    c.shade(rim & (np.abs(r - R + 1.4) < .55), -1)            # the groove the rope runs in
    c.fill((r <= R - 3.4) & (r > R - 4.4) & ~c.a, IRON_, 0)
    for k in range(8):                                        # a bolt where each spoke is held
        at = np.radians(k * 45 + step * 360 / STEPS)
        c.dot(round(m + (R - 2.6) * np.cos(at)), round(m + (R - 2.6) * np.sin(at)), C(IRON_, 4) if k != 3 else C(WOOD_, 5))
    hub = r <= 5.2
    c.fill(hub, IRON_, np.clip(np.round(2.4 + 1.6 * light), 1, 4)); c.fill(hub & (r > 4.2), IRON_, 0)
    c.outline()
    return c, dict(foot=[m, n - 2], hub=[m, m])


def ropes(phase):
    """Down behind the gate's rock and down to the winch: taut, its strands a step on at each `phase`; None: slack, as it was left."""
    c = Cel(W_, H_)
    left, right = AX - R + 1, AX + R - 2
    if phase is None:
        for pts in (((left, AY - 2), (left - 4, 43), (left - 2, 54), (left + 3, 63), (left, 74), (left + 1, FOOT_Y)),
                    ((right, AY - 2), (right + 5, 42), (right + 6, 52), (right, 62), (right - 5, 66))):
            run = []
            for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
                k = y1 - y0
                run += [(round(x0 + (x1 - x0) * (3 * (i / k) ** 2 - 2 * (i / k) ** 3)), y0 + i) for i in range(k)]
            for i, (x, y) in enumerate(run):
                c.dot(x, y, C(GREY, 4 if i % 5 < 3 else 3)); c.dot(x + 1, y, C(GREY, 2))
    else:
        for x, y1, way in ((left, FOOT_Y, 1), (right, 65, -1)):
            for y in range(AY - 2, y1):
                k = (y - way * phase * 2) % 6
                c.dot(x, y, C(GREY, 4 if k < 3 else 3)); c.dot(x + 1, y, C(GREY, 3 if k < 2 else 1))
    c.outline()
    return c


CROW = {'k': C('ink', 2), 'b': C('jet', 1), 's': C('jet', 3), 'g': C('slate', 3), 'y': C('soot', 3), 'e': C('soot', 5)}
CROWS = (['...bbb.....', '..bgebb....', 'yybbbbb....', '..bbbsbb...', '...bbssbbb.', '...bbbsssbb', '....bbbbbkk', '.....k.k...'],   # it looks at the road
         ['....bbb....', '...bgebbb..', '...bbbbyy..', '...bbssb...', '...bbssbbb.', '...bbbsssbb', '....bbbbbkk', '.....k.k...'],   # behind it
         ['...........', '....bb.....', '...bgbb....', '.yybbbsbb..', '...bbssbbb.', '...bbbsssbb', '....bbbbbkk', '.....k.k...'])   # head in


def crow(rows):
    c = Cel(15, 12)
    c.map(2, 2, rows, CROW)
    c.outline()
    return c, dict(foot=[8, 10])


def pieces():
    out = {'back': done(back(), AX, hub=[AX, AY]), 'front': done(front(), FOOT_X, hub=[AX, AY], flame=[*LAMP]), 'crow': ([crow(r)[0] for r in CROWS], crow(CROWS[0])[1])}
    out['rope'] = done([ropes(k) for k in range(3)], AX, hub=[AX, AY])
    out['rope_slack'] = done(ropes(None), AX, hub=[AX, AY])
    for row in range(STEPS // ROW):
        turn = [wheel(row * ROW + i) for i in range(ROW)]
        out['wheel_%d' % row] = [w[0] for w in turn], turn[0][1]
    return out


if __name__ == '__main__':
    pack('headframe', pieces(), sys.argv[1] if len(sys.argv) > 1 else WORLD)
