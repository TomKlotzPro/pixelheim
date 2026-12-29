"""Blackiron's great wheel over the mine: the title's timber tower (tools/title/far.py), seen from close by: slim, wider at its foot, two ties,
the wheel at its top and the winding house beside it. Here the tower behind and before the wheel, the wheel at every step of a turn, its rope,
and the crow that has it while it stands. python -B headframe.py [folder] packs assets/world/headframe.png, _lit.png and .json.

`hub`: where the axle is in each picture, by which the game lays them on one another (scripts/features/great_wheel/great_wheel.gd)."""
import sys
from places_matter import *

W_, H_ = 80, 76
AX, AY, R = 24, 20, 15        # the axle, and how far the rim's edge is from it
GROUND, SPLAY = 69, 18        # its feet, and how far each stands from under the axle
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


def leg_at(y, way):
    """Where a leg's middle is at row `y`, `way` -1 for the left one."""
    return AX + way * (3 + (SPLAY - 3) * (y - AY) / (GROUND - AY))


def side(c, dx, dy, dim):
    """One side of the tower: two legs from the axle to their feet, and the two ties across them, proud of both."""
    beam = lambda *a: lay(c, timber, *a)
    for y in (53, 38):
        beam(leg_at(y, -1) - 4 + dx, y + dy, leg_at(y, 1) + 4 + dx, y + dy, 4, 3 - dim, y + dx)
    for way in (1, -1):
        beam(leg_at(AY - 3, way) + dx, AY - 2 + dy, leg_at(GROUND, way) + dx, GROUND + dy, 4.4 - dim, 3 - dim, 2 + way + dx)


def shed(c):
    """The winding house: old boards on a stone sill under a hipped roof of iron sheets, a slot in it for the rope."""
    x0, x1, eave = 48, 72, 56
    def wall(n):
        n.rect(x0, eave, x1, GROUND - 1, C(WOOD_, 2))
        for i, x in enumerate(range(x0, x1 + 1, 4)):
            n.rect(x, eave, x, GROUND - 1, C(WOOD_, 1)); n.rect(x + 1, eave, x + 1, GROUND - 1, C(WOOD_, 3 if i % 3 else 2))
        n.rect(x0, eave, x1, eave + 1, C(WOOD_, 0))
        n.rect(x0, GROUND - 4, x1, GROUND - 1, C('basalt', 2)); n.rect(x0, GROUND - 4, x1, GROUND - 4, C('basalt', 4))
        for x in (x0 + 6, x0 + 14, x0 + 21):
            n.rect(x, GROUND - 3, x, GROUND - 1, C('basalt', 1))
    lay(c, wall)
    def roof(n):
        for y in range(44, 58):
            k = (y - 44) / 13
            for x in range(round(52 - 7 * k), round(68 + 7 * k) + 1):
                sheet = int((x - 60) / (1 + .42 * k) + 20) // 5
                ramp, t = ('rust', 3) if sheet % 4 != 2 else (IRON_, 3)
                rib = int((x - 60) / (1 + .42 * k) + 20) % 5 == 0
                n.dot(x, y, C(ramp, t + (y == 44) - rib - (y > 55) - (x > 66 + 6 * k)))
    lay(c, roof)
    lay(c, lambda n: (n.rect(54, 43, 59, 49, C(WOOD_, 3)), n.rect(54, 43, 59, 43, C(WOOD_, 4)), n.rect(55, 45, 58, 49, INK)))    # the rope's slot


def back():
    c = Cel(W_, H_)
    side(c, 4, -5, 1)
    shed(c)
    # the shaft: the far boards of its collar, and the dark
    lay(c, lambda n: (n.rect(10, 60, 38, 68, INK), n.rect(10, 60, 38, 61, C(WOOD_, 2)), n.rect(10, 60, 38, 60, C(WOOD_, 3))))
    return c


def front():
    c = Cel(W_, H_)
    lay(c, timber, 7, 67, 41, 67, 5, 3, 9)                                                 # the near boards of the collar
    side(c, 0, 0, 0)
    lay(c, lambda n: iron(n, ellipse(H_, W_, AX + .5, AY - .5, 3.7, 3.5), 4, 2, .95))        # the axle's block
    c.rect(AX - 1, AY - 2, AX + 1, AY, C(IRON_, 1)); c.rect(AX - 1, AY - 2, AX, AY - 1, C(IRON_, 4))
    for y in (53, 38):
        for way in (-1, 1):
            lay(c, strap, round(leg_at(y, way)) - 3, y - 3, 6, 6)
    c.map(LAMP[0] - 4, LAMP[1] - 7, PIT_LAMP, LAMP_KEY)
    return c


# A miner's lamp, not the tin one of the doors: a hook, a hood, one glass, a brass foot.
PIT_LAMP = ['...kk....', '..k43k...', '..k..k...', '.k4432k..', 'k443221k.', '.kYYyok..', '.kYyyok..', '.kYyyok..', 'k432221k.', '.kkkkkk..']
LAMP_KEY = {'k': INK, '1': C(IRON_, 1), '2': C(IRON_, 2), '3': C(IRON_, 3), '4': C(IRON_, 4),
            'Y': (C('slate', 4), C('flame', 4)), 'y': (C('slate', 3), C('flame', 3)), 'o': (C('slate', 1), C('flame', 2))}   # cold by day
LAMP = (AX, 48)             # under its top, from the upper tie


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
    hub = r <= 4.2
    c.fill(hub, IRON_, np.clip(np.round(2.4 + 1.6 * light), 1, 4)); c.fill(hub & (r > 3.2), IRON_, 0)
    c.outline()
    return c, dict(foot=[m, n - 2], hub=[m, m])


def ropes(phase):
    """Down the shaft and over to the winding house: taut, its strands a step on at each `phase`; None: slack, as it was left."""
    c = Cel(W_, H_)
    left, (x0, y0), (x1, y1) = AX - R + 1, (AX + R - 4, AY - 9), (57, 48)
    run = lambda sag: [(round(x0 + (x1 - x0) * k + sag * .35 * np.sin(np.pi * k)), round(y0 + (y1 - y0) * k + sag * np.sin(np.pi * k))) for k in np.linspace(0, 1, 60)]
    over = list(dict.fromkeys(run(0 if phase is not None else 9)))
    down = [(left + (0 if phase is not None else round(2.2 * np.sin((y - AY) / 7))), y) for y in range(AY, 67)]
    for line, way in ((down, -1), (over, 1)):                                                # up the shaft, down to the winding house
        for i, (x, y) in enumerate(line):
            k = (i - way * (phase or 0) * 2) % 6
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


def doorway():
    """The bunkhouse's door stood open while the shift goes in or comes out: a warm room behind it, its leaf swung in against the wall.
    As large as the leaf in the house's picture (houses_hubs' iron_long), which it is laid over."""
    c = Cel(19, 31)
    warm = lambda x0, y0, x1, y1, t: [(c.dot(x, y, C('flame', t)), c.glow.__setitem__((y, x), C('flame', t))) for y in range(y0, y1 + 1) for x in range(x0, x1 + 1)]
    warm(1, 1, 17, 29, 1)
    warm(1, 1, 17, 5, 0); warm(6, 12, 17, 24, 2); warm(9, 16, 16, 23, 3)                     # the room, brightest by its stove
    warm(1, 25, 17, 29, 2); warm(6, 26, 15, 28, 3)                                          # its light on the boards
    c.rect(1, 1, 4, 27, C('timber', 1)); c.rect(4, 1, 4, 28, C('timber', 3)); c.rect(1, 9, 4, 9, C(IRON_, 2)); c.rect(1, 21, 4, 21, C(IRON_, 2))
    c.glow[1:29, 1:4] = -1
    return done(c, 9)


def tub(load):
    """The small cart of the shaft, end on to its rails: iron, dented, rusted where the wet ore lies; `load` of it, 2, 1 or none."""
    c = Cel(21, 24)
    yy, xx = M.grid_of(c)
    side = (yy >= 11) & (yy <= 20) & (np.abs(xx - 10) <= 8.6 - (yy - 11) * .25)
    c.fill(side, IRON_, np.select([xx < 6, xx > 14], [3, 1], 2))
    c.fill(side & (yy > 16) & (xx > 5) & (xx < 12) & (yy - 16 > np.abs(xx - 8) * .8), 'rust', 2)
    for x in (4, 10, 16):
        c.fill(side & (xx == x), IRON_, 4 if x < 16 else 2)
    if load:
        for i, (x, y, r, ramp) in enumerate(((5, 9, 2.6, 'stone'), (15, 9, 2.8, 'blackiron'), (10, 8, 3, 'slate'), (7.5, 6, 2.6, 'blackiron'), (13, 5.6, 2.6, 'stone'), (10, 3.8, 2.2, 'slate'))[:6 if load > 1 else 3]):
            m = np.hypot(xx - x, yy - y) <= r
            c.fill(m, ramp, np.clip(np.round(2.6 - ((xx - x) + (yy - y)) * .5), 1, 5)); c.fill(m & ((xx - x) + (yy - y) > r * 1.05), ramp, 0)
        c.dot(6, 8, C('oldgold', 4)); c.dot(13, 9, C('oldgold', 3))
    else:
        c.rect(3, 9, 17, 10, INK)
        c.rect(2, 8, 18, 8, C(IRON_, 3))
    c.rect(1, 10, 19, 11, C(IRON_, 3)); c.rect(1, 10, 15, 10, C(IRON_, 5)); c.rect(1, 11, 19, 11, C(IRON_, 1))
    for x in (5, 15):
        c.rect(x - 1, 20, x + 1, 22, C(IRON_, 1)); c.rect(x - 1, 20, x, 20, C(IRON_, 3))
    c.outline()
    return done(c, 10)


def heap():
    """Where the small cart's load is tipped, by the end of its rails: the ore in a heap, a shovel left standing in it."""
    c = Cel(42, 30)
    yy, xx = M.grid_of(c)
    lay(c, rod, [(24, 20), (29, 6)], .7, 'oak', 4)
    c.rect(27, 5, 31, 5, C('oak', 5)); c.rect(27, 6, 31, 6, C('oak', 2))
    c.fill((np.abs(xx - 20) < 4 + (yy - 11) * 1.05) & (yy >= 11) & (yy <= 24), 'blackiron', 1)
    lumps, n = [], 0
    for y, half, r in ((11.5, 2, 2.5), (14.5, 5.5, 2.8), (18, 9.5, 2.9), (21, 13, 2.8), (23.4, 16, 2)):
        k = int(half * 2 / 4.3) + 1
        for i in range(k):
            lumps.append((20 - half + i * half * 2 / max(1, k - 1) + (n * 7 % 5 - 2) * .35, y + (n * 5 % 4 - 1.5) * .4, r - (n % 3) * .35, ('slate', 'blackiron', 'stone', 'blackiron', 'slate')[n * 3 % 5]))
            n += 1
    for x, y, r, ramp in lumps:
        m = np.hypot(xx - x, yy - y) <= r
        t = 2.9 - ((xx - x) + (yy - y)) * .5 - (x - 14) * .05 - (y - 12) * .05
        c.fill(m, ramp, np.clip(np.round(t), 1, 5)); c.fill(m & ((xx - x) + (yy - y) > r * 1.05), ramp, 0)
    for x, y in ((15, 15), (24, 18), (10, 21), (28, 22), (19, 21)):
        c.dot(x, y, C('oldgold', 4))
    c.outline()
    return done(c, 20)


def pieces():
    out = {'back': done(back(), AX, hub=[AX, AY]), 'front': done(front(), AX, hub=[AX, AY], flame=[*LAMP]), 'crow': ([crow(r)[0] for r in CROWS], crow(CROWS[0])[1])}
    out['rope'] = done([ropes(k) for k in range(3)], AX, hub=[AX, AY])
    out['doorway'] = doorway()
    out['heap'] = heap()
    for name, load in (('tub_full', 2), ('tub_half', 1), ('tub_empty', 0)):
        out[name] = tub(load)
    out['rope_slack'] = done(ropes(None), AX, hub=[AX, AY])
    for row in range(STEPS // ROW):
        turn = [wheel(row * ROW + i) for i in range(ROW)]
        out['wheel_%d' % row] = [w[0] for w in turn], turn[0][1]
    return out


if __name__ == '__main__':
    pack('headframe', pieces(), sys.argv[1] if len(sys.argv) > 1 else WORLD)
