"""The great pieces before the castle: the fountain of three basins, running or dry, the stair and the two griffins that keep it, and the
gate in the old east wall. royal.py packs them."""
import masonry as M
import places_walls as walls
from clay import Clay, Joint, Skin
from royal_five import HARD, folds, stone
from things_village import *

G = 'gilt'
WET = 'water'


# ------------------------------------------------------------------ the fountain

def round_of(c, cx, y, rx, ry):
    return ellipse(c.h, c.w, cx, y, rx, ry)


def drum_(c, cx, y, rx, ry, tall, joints=(), t=3):
    """A round of stone seen from the front and a little above: its top, `y` its middle, and the side it shows, `tall`."""
    yy, xx = M.grid_of(c)
    top = round_of(c, cx, y, rx, ry)
    side = np.any([move(top, 0, k) for k in range(1, tall + 1)], axis=0) & ~top
    u = (xx - cx) / rx
    c.fill(side, S, np.select([u < -.82, u < -.42, u < .22, u < .66], [t, t + 1, t, t - 1], t - 2))
    c.fill(side & ~move(top, 0, tall), S, np.where(u < .2, t - 1, t - 2) if tall > 3 else np.where(u < .2, t, t - 1))
    c.fill(top, S, np.where(u < .55, t + 1, t)); c.fill(top & ~move(top, 0, -1), S, np.where(u < .5, 5, t + 1)); c.fill(top & ~move(top, 0, 1) & (u < .3), S, 5)
    for q in joints:
        x = int(round(cx + q * rx)); low = y + ry * np.sqrt(1 - q ** 2)
        for k in range(1, tall + 1):
            if side[int(low) + k, x]:
                c.dot(x, int(low) + k, C(S, max(0, t - 2 - (q > .5))))
    return top, side


def bowl(c, cx, y, rx, ry, deep, foot):
    """A dish on its stem: its lip, and its belly closing on the stem."""
    yy, xx = M.grid_of(c)
    lip = round_of(c, cx, y, rx, ry)
    f = np.clip((yy - y) / deep, 0, 1)
    front = y + ry * np.sqrt(np.clip(1 - ((xx - cx) / rx) ** 2, 0, 1))
    half = foot + (rx - foot) * np.sqrt(np.clip(1 - f ** 1.7, 0, 1))
    belly = (yy > y) & (yy <= y + deep + 2) & (np.abs(xx - cx) <= half) & ~lip
    u = (xx - cx) / np.maximum(half, 1)
    c.fill(belly, S, np.select([u < -.7, u < -.3, u < .2, u < .62], [3, 4, 3, 2], 1)); c.fill(belly & (yy > y + deep - 1), S, np.where(u < .1, 2, 1))
    c.fill(belly & (yy <= front + 2), S, np.where(u < .3, 1, 0))
    for q in (-.66, -.24, .22, .64):                          # gadroons: its belly is cut in lobes
        for yv in range(int(y + ry), int(y + deep)):
            h_ = foot + (rx - foot) * np.sqrt(max(0, 1 - ((yv - y) / deep) ** 1.7))
            c.dot(cx + q * h_, yv, C(S, 1)); c.dot(cx + q * h_ + 1, yv, C(S, 5 if q < 0 else 3))
    c.fill(lip, S, np.where((xx - cx) < rx * .4, 4, 3)); c.fill(lip & ~move(lip, 0, -1), S, np.where((xx - cx) < rx * .4, 5, 4))
    return lip


NEST = ['.b.aab.b..', 'baabcabaab', 'abeeEeEbba', '.babbabab.', '..bcab.b..']


def fountain(frame, dry=False):
    """Three basins, the water going down them like news. `dry`: before anybody paid for the pipe."""
    c, yy, xx = canvas(132, 100)
    cx, g = 65, 91
    b = g - 17
    drum_(c, cx, b - 3, 55, 17, 3, (-.86, -.6, -.3, .02, .34, .62, .88), 3)
    top, _ = drum_(c, cx, b - 12, 50.5, 14.6, 9, (), 3)
    for q in np.linspace(-.92, .92, 12):                      # its panels, narrower as it turns away
        x, low = int(round(cx + np.sin(q * 1.35) / np.sin(1.35 * .92) * .92 * 50.5)), 0
        low = b - 12 + 14.6 * np.sqrt(max(0, 1 - ((x - cx) / 50.5) ** 2))
        for k in range(2, 9):
            c.dot(x, low + k, C(S, 1 if x < cx + 14 else 0)); c.dot(x + 1, low + k, C(S, 5 if x < cx - 10 else 4 if x < cx + 14 else 2))
    y0 = b - 12
    c.fill(round_of(c, cx, y0, 46.5, 12), S, 2)
    pool = round_of(c, cx, y0 + 1, 45.6, 11.2)
    if dry:
        n = noise(c.h, c.w, 9, 4, 4)
        c.fill(pool, S, np.where(n > .55, 3, 2)); c.fill(pool & (yy < y0 - 5), S, 1)
        c.fill(pool & (n < .34), 'moss', np.where(n < .24, 3, 2))
        puddle = ellipse(c.h, c.w, cx - 21, y0 + 5, 12, 3)
        c.fill(puddle & pool, 'pool', 3); c.fill(puddle & pool & (yy < y0 + 5), 'pool', 2); c.rect(cx - 26, y0 + 6, cx - 20, y0 + 6, C('pool', 5))
    else:
        c.fill(pool, WET, 3); c.fill(pool & (yy < y0 - 4), WET, 2); c.fill(pool & ~move(pool, 0, 2), WET, 1)

    def shine(x, y, n, t=4):
        for i in range(int(x), int(x) + n):
            if 0 <= i < c.w and c.c[int(y), i] // 8 == RAMP[WET]:
                c.dot(i, int(y), C(WET, t)); c.glow[int(y), i] = C(WET, t - 1)
    if not dry:
        for k, (x, y, n) in enumerate(((-38, 2, 6), (-31, 6, 7), (-15, 9, 8), (4, 10, 9), (20, 8, 7), (33, 4, 6), (-41, -2, 4), (36, -2, 5), (-22, 4, 5), (25, 2, 5))):
            d = (0, 1, 2, 1)[(frame + k) % 4]
            shine(cx + x + d, y0 + y, n); shine(cx + x + d + n // 2, y0 + y, 2, 5)
        for x, y in ((-27, 8), (-9, 10), (14, 9), (29, 5)):   # wishes
            if (frame + x) % 4:
                c.dot(cx + x, y0 + y, C('gold', 3)); c.dot(cx + x + 1, y0 + y, C('gold', 4))
    # the stem of the middle basin, then the basin, then the same again, smaller
    y1, y2 = b - 34, b - 51
    for x in range(-7, 8):
        u = x / 7.
        for y in range(y1 + 6, y0 + 4):
            f = (y - y1 - 6) / (y0 - y1 - 2)
            if abs(x) <= 4.4 + 3 * abs(2 * f - 1) ** 3:
                c.dot(cx + x, y, C(S, 4 if u < -.5 else 5 if u < -.2 else 3 if u < .3 else 2 if u < .65 else 1))
    lay(c, lambda n: ball(n, cx, y0 + 3, 9, 3.2, S, (5, 4, 3, 1)), line=(S, 0) if dry else (WET, 1))
    mid = bowl(c, cx, y1, 24, 6.6, 11, 5)
    c.c = np.where(grow(mid) & ~mid & (c.c == INK), INK, c.c)
    inner = round_of(c, cx, y1, 21, 4.8)
    c.fill(inner, *((S, 2) if dry else (WET, 3))); c.fill(inner & ~move(inner, 0, 1), *((S, 0) if dry else (WET, 1)))
    for y in range(y2 + 3, y1 + 2):
        half = 2.6 + 1.6 * abs(2 * (y - y2 - 3) / (y1 - y2 - 2) - 1) ** 3
        for x in range(-4, 5):
            if abs(x) <= half:
                c.dot(cx + x, y, C(S, 4 if x < -1 else 5 if x < 0 else 3 if x < 2 else 1))
    bowl(c, cx, y2, 12, 3.6, 7, 3)
    cup = round_of(c, cx, y2, 9.8, 2.3)
    c.fill(cup, *((S, 1) if dry else (WET, 4)))
    ball(c, cx, y2 - 4, 3.4, 4, S, (5, 4, 3, 1))
    if dry:
        c.map(cx - 4, y2 - 5, NEST, {'a': C('thatch', 3), 'b': C('thatch', 2), 'c': C('thatch', 4), 'e': C('blue', 3), 'E': C('blue', 4)})
        M.leafy(c, [(cx - 9, y1 + 9, 3, 12), (cx - 13, y1 + 4, 3, 12), (cx - 17, y1 + 1, 2.6, 9), (cx - 5, y1 + 15, 2.6, 10), (cx + 38, y0 + 10, 3, 12), (cx + 43, y0 + 13, 3.4, 14), (cx + 46, y0 + 19, 3, 12)], 15, (2, 3, 4, 5))
        for x, y, n in ((-47, 2, 6), (-20, 13, 8), (12, 13, 7), (30, 9, 5), (-52, 17, 6), (4, 26, 9), (-30, 23, 7), (-6, -22, 6), (10, -20, 5)):
            moss(c, cx + x, y0 + y, n)
        for x, y in ((-34, 3), (-3, 8), (18, 6), (30, 1)):    # last year's leaves
            c.map(cx + x, y0 + y, ['.a', 'ab'], {'a': C('hair', 2), 'b': C('hair', 1)})
        c.map(cx + 20, y0 + 5, ['.g.g.', 'gg.gg', '.gGg.', '..G..'], {'g': C('grass', 4), 'G': C('grass', 2)})
        for x, y in ((25, 15), (25, 16), (26, 17), (26, 18), (25, 19), (24, 20), (24, 21)):  # a frost got in
            c.dot(cx + x, y0 + y, C(S, 0)); c.dot(cx + x + 1, y0 + y, C(S, 4))
    else:
        c.map(cx - 3, y2 - 12, ['y..y..g', 'yy.y.gg', 'yyyyygg', '.ggggG.'], {'y': C(G, 4), 'g': C(G, 2), 'G': C(G, 1)})

        def fall(x, a, z, wide, phase):
            """A run of water from row `a` to row `z`: light going down it, white where it lands."""
            for y in range(int(a), int(z) + 1):
                for k in range(wide):
                    t = 5 if (y - frame * 2 + phase + k) % 8 < 3 else 4 if (y - frame * 2 + phase) % 8 < 6 else 3
                    c.dot(x + k, y, C(WET, t - (k == wide - 1 and wide > 1))); c.glow[y, x + k] = C(WET, max(1, t - 1))
        for q, wide, ph in ((-.9, 1, 0), (-.5, 2, 3), (-.02, 2, 6), (.46, 2, 1), (.9, 1, 4)):
            x = int(round(cx + q * 12)); a = y2 + 3.6 * np.sqrt(max(0, 1 - q ** 2))
            fall(x, a, y1 + 4.4 * np.sqrt(max(0, 1 - (q * 12 / 21) ** 2)), wide, ph)
        for q, wide, ph in ((-.97, 2, 2), (-.74, 2, 5), (-.42, 3, 0), (-.06, 3, 3), (.32, 3, 6), (.66, 2, 1), (.93, 2, 4)):
            x = int(round(cx + q * 24)); a = y1 + 6.6 * np.sqrt(max(0, 1 - q ** 2))
            z = y0 + 1 + 6.4 * np.sqrt(max(0, 1 - q ** 2)) + (abs(q) > .9)
            fall(x, a, z, wide, ph)
            r = 1 + (frame + ph) % 4                          # where it lands
            c.rect(x - 1, int(z) + 1, x + wide, int(z) + 1, C(WET, 5)); c.glow[int(z) + 1, x - 1:x + wide + 1] = C(WET, 4)
            shine(x - r - 1, z + 2, 2, 5); shine(x + wide + r - 1, z + 2, 2, 5)
        for x, y, n in ((-52, 17, 5), (10, 27, 7), (-24, 25, 5)):
            moss(c, cx + x, y0 + y, n)
    ink(c)
    for x, n in (((-50, 3), (-12, 3), (28, 4), (47, 2)) if dry else ((-49, 2), (45, 2))):
        tuft(c, cx + x, int(g - 17 + 17 * np.sqrt(max(0, 1 - (x / 55) ** 2))), n)
    return c


# ------------------------------------------------------------------ the stair, and who keeps it

def stair():
    """Nine cells wide, two rows, six steps: worn in the middle by everybody and on the left by the cook. Cut square: it lies between its griffins."""
    c = Cel(146, 34)
    r = rng(12)
    x0, x1, y = 1, 144, 1
    for k, deep in enumerate((6, 6, 5, 5, 5, 5)):
        tread = deep - 2
        for x in range(x0, x1 + 1):
            u = abs(x - 72.5) / 72
            worn = u < .34 + .05 * np.sin(x / 7. + k)
            for j in range(tread):
                c.dot(x, y + j, C(S, 5 if j == 0 and k else 4 + worn * (j < tread - 1)))
            c.dot(x, y + tread, C(S, 2)); c.dot(x, y + tread + 1, C(S, 1))
        x = x0 + int(r.integers(8, 22))
        while x < x1 - 6:                                     # its slabs
            c.rect(x, y + 1, x, y + tread - 1, C(S, 3)); c.rect(x, y + tread, x, y + tread + 1, C(S, 0)); c.dot(x + 1, y + tread, C(S, 3))
            x += int(r.integers(17, 30))
        for _ in range(3):                                    # a chip where a cart was in a hurry
            x = int(r.integers(x0 + 6, x1 - 8)); c.rect(x, y + tread, x + 2, y + tread, C(S, 3)); c.dot(x + 1, y + tread - 1, C(S, 3))
        y += deep
    for a, b in ((x0, x0 + 4), (x1 - 4, x1)):                 # the strings on both sides
        c.rect(a, 1, b, 32, C(S, 4)); c.rect(a, 1, a, 32, C(S, 5)); c.rect(b, 1, b, 32, C(S, 2)); c.rect(a, 31, b, 32, C(S, 1))
        for yy_ in (11, 22):
            c.rect(a, yy_, b, yy_, C(S, 2))
    for x, yy_, n in ((7, 30, 6), (128, 24, 5), (22, 14, 4), (133, 30, 5)):
        moss(c, x, yy_, n)
    return c, dict(foot=[73, 33], cells=[9, 2], lies='floor')


def griffin(left, asleep=False):
    """It sat for its portrait once, for a sausage. In stone, on a block; one of the two has its eyes shut, and denies it."""
    c, yy, xx = canvas(72, 92)
    g, cx = 83, 35
    step(c, cx - 15, g - 13, cx + 15, g); top(c, cx - 15, g - 20, cx + 15, g - 14)
    c.rect(cx - 13, g - 10, cx + 12, g - 4, C(S, 2)); c.rect(cx - 12, g - 9, cx + 12, g - 4, C(S, 3)); c.rect(cx - 12, g - 4, cx + 12, g - 4, C(S, 5))
    ink(c)
    k = Clay(72, 92, (35 + (-2 if left else 2), 72), .62 if left else np.pi - .62, .3)
    k.deep = .1
    fur, plume, horn = stone(1, group='fur'), stone(1, (-.3, .1, .45, .82), grain=folds(3, .22), group='plume'), HARD
    for s in (1, -1):                                         # its wings, half up
        pts = ((1, 19, 5 * s), (-1, 32, 8 * s), (-8, 43, 10 * s), (-13, 39, 10 * s), (-17, 33, 10 * s), (-18, 26, 9 * s), (-16, 19, 8 * s), (-8, 13, 6 * s))
        def quills(clay, lx, ly):
            f = np.mod(lx * 6.2, 1)
            return np.where(f < .3, .26, np.where(f > .74, -.5, 0)) - .16 * (ly < 11)
        k.sheet(pts, stone(1, (-.3, .06, .4, .8), grain=quills, group='wing%d' % s), fan=True)
    k.ball(Joint((-7, 8, 0)), (8.4, 8, 7), fur)
    k.limb([(-7, 9, 0), (0, 14, 0), (4, 21, 0)], (8, 7.2, 5.6), fur)
    k.limb([(2, 15, 0), (4.4, 21, 0), (6, 27, 0)], (6.6, 5.6, 4.4), plume)
    for s in (1, -1):
        k.limb([(3.6, 14, 4 * s), (5.4, 8, 4.6 * s), (5, 2, 4.6 * s)], (3.4, 2.5, 2.2), fur.like(group='fore%d' % s))
        for t in (-1.6, .2, 2):
            k.limb([(5, 1.4, 4.6 * s + t), (9.6, .8, 4.6 * s + t * 1.4)], (1.5, .8), horn.like(group='claw%d' % s))
        k.ball(Joint((-5, 6.4, 6 * s)), (6.4, 6.6, 3.6), fur.like(group='hip%d' % s))
        k.limb([(-3.6, 2, 7.4 * s), (3, 1.4, 7.6 * s)], (2.5, 2), fur.like(group='hip%d' % s))
    k.limb([(-14, 5, 0), (-20, 4, 0), (-23, 9, 0), (-21, 15, 0)], (2.4, 1.6, 1.4, 1.4), fur.like(group='tail'))
    k.ball(Joint((-20.6, 17.4, 0)), (2.6, 3.6, 2.4), horn.like(group='tuft'))
    k.ball(Joint((6.6, 31, 0)), (5.8, 5.2, 5), plume.like(group='head', grain=None))
    k.limb([(10, 31.4, 0), (15, 30.6, 0), (17, 27.4, 0)], (2.8, 2, .9), horn.like(group='beak'))
    for s in (1, -1):
        k.limb([(4.6, 34.4, 2.8 * s), (2, 40.4, 4 * s)], (1.7, .5), horn.like(group='ear%d' % s))
    n = k.paint()
    n.glow[:] = -1
    ex, ey, _ = k.see((10.4, 33, 4.4 if left else -4.4))
    d = 1 if left else -1
    ex, ey = round(ex), round(ey)
    n.dot(ex - d, ey - 1, C(S, 2)); n.dot(ex, ey - 1, C(S, 1)); n.dot(ex + d, ey - 1, C(S, 1))
    if asleep:
        n.dot(ex, ey, C(S, 5)); n.dot(ex + d, ey, C(S, 4)); n.dot(ex - d, ey + 1, C(S, 1)); n.dot(ex, ey + 1, C(S, 1)); n.dot(ex + d, ey + 1, C(S, 1))
    else:
        n.dot(ex, ey, C(S, 0)); n.dot(ex + d, ey, C(S, 5)); n.dot(ex - d, ey, C(S, 3))
    c.shade(ellipse(c.h, c.w, cx, g - 16, 14, 3) & (c.c != INK), -1)
    c.put(n, 0, 0)
    for x, y, m in ((cx - 15, g - 13, 4), (cx + 6, g - 19, 5), (cx - 3, g - 1, 4)):
        moss(c, x, y, m)
    tuft(c, cx - 14, g, 2); tuft(c, cx + 9, g, 3)
    return done(c, cx)


def step(c, x0, y0, x1, y1, t=4):
    """A slab seen from the front: its top edge in the light, its foot in the dark."""
    c.rect(x0, y0, x1, y1, C(S, t - 1)); c.rect(x0, y0, x1, y0, C(S, t + 1)); c.rect(x0, y1, x1, y1, C(S, t - 3)); c.rect(x0, y0 + 1, x0, y1 - 1, C(S, t)); c.rect(x1 - 1, y0 + 1, x1, y1 - 1, C(S, t - 2))


def top(c, x0, y0, x1, y1, t=4):
    """What looks up of it: pale, its far edge paler."""
    c.rect(x0, y0, x1, y1, C(S, t)); c.rect(x0, y0, x1, y0, C(S, t + 1)); c.rect(x1, y0, x1, y1, C(S, t - 1))


# ------------------------------------------------------------------ the gate in the old east wall

SPAN, TALL = 48, 32                                           # the way under it, along the wall, and how high the guard walks over it


def mouth(c, x0, wide, y0, left, boarded):
    """One side of the arch, leaning out as it goes down as the wall's own sides do: seen from above, so aslant, and the road through it.
    `x0`: its column against the walk; `y0`: the canvas's row of its far end on the ground."""
    mid, half, spring, crown, dim = SPAN / 2, 19, 12, 24, 0 if left else 1
    for i in range(wide):
        h, x = TALL * (1 - (i + .6) / wide), x0 - i if left else x0 + i
        for d in range(SPAN):
            y, u = int(round(y0 + d - h)), (d + .5 - mid) / half
            within = lambda more: abs(u) * half <= half + more and (h <= spring or (u * half / (half + more)) ** 2 + ((h - spring) / (crown + more - spring)) ** 2 <= 1)
            if within(0):
                if not boarded:
                    continue
                n, k = d // 5, d % 5                          # upright boards, no two of an age, and two battens across
                code = C('oak', (3, 2, 4, 2, 3, 3, 2, 4, 3, 2)[n % 10] - (k == 4) * 2 - dim + (k == 0))
                if 5 <= h < 8 or 16 <= h < 19:
                    code = C('oak', (5 if h % 8 > 2 else 4) - dim)
            elif within(4.6):                                 # dressed stones round it
                a = np.arctan2(h - spring, u * half) if h > spring else h / 6. + 9
                code = C(S, 5 - dim - (int(a * 3.2) % 2)) if (a * 3.2) % 1 > .14 else C(S, 2 - dim)
            else:                                             # the wall's own courses
                row = int(h // 5)
                code = C(S, (1 if h % 5 < 1 or (d + row * 5) % 11 == 0 else 3 + ((d + row * 5) // 11 + row) % 2) - dim)
            if h > crown + 2 and not (left or boarded):        # the arch's own thickness, away from the light
                code = C(S, 1 if d % 7 else 0)
            c.dot(x, y, code)


def gate_east(boarded=False):
    """The way through the old east wall, that nobody had a use for until there was something to walk to: a slender arch over the road, for the
    guard to cross by, between a tower that kept its hat and one that gave its own for tiles. `boarded`: before anybody had time for it."""
    c, yy, xx = canvas(84, 172)
    g, left = 164, 40                                         # g: the bottom of the second row of wall past the way; left: the wall's own column
    cx, far = left + 6, g - 32 - SPAN

    def turret(foot, seed, high, half=12):
        body = walls.shaft(c, cx, half, foot - high, foot, seed)
        walls.band(c, cx, half, foot - 27, body)
        return body
    turret(far + 1, 11, 47)
    walls.cone(c, cx, far - 72, far - 45, 16, 11, lean=1.5)
    c.rect(cx + 1, far - 76, cx + 1, far - 71, C(T, 3)); ball(c, cx + 1, far - 77, 1.4, 1.4, S, (4, 3, 1, 0))
    walls.slit(c, cx - 1, far - 40, lit=not boarded)
    if not boarded:                                           # inside, where the carts have rubbed
        c.rect(cx - 9, far - 9, cx - 5, far - 9, C(S, 5)); c.rect(cx + 5, far - 8, cx + 9, far - 8, C(S, 3))
    past = Cel(c.w, c.h)
    for n in range(2):                                        # the wall past it, which the map leaves to this picture
        past.put(walls.rampart_down(5, n), left - 9, far + SPAN + 16 * (n + 1) - 1 - 55)
    past.c[:g - 44] = -1                                      # nothing of it over the road
    c.put(past, 0, 0)
    arch = Cel(c.w, c.h)
    mouth(arch, cx - 5, 8, far, True, boarded); mouth(arch, cx + 5, 12, far, False, boarded)
    for d in range(SPAN + 6):                                 # the walk over it, one guard wide, a low kerb either side
        y = far + d - TALL + 1
        for x in range(cx - 4, cx + 5):
            k = x - cx
            t = (4, 5, 2, 4, 4, 4, 3, 5, 2)[k + 4] - (d % 6 == 5 and abs(k) < 3) - (d % 12 == 3 and abs(k) in (3, 4)) * 2
            arch.dot(x, y, C(S, max(0, t)))
    ink(arch)
    for d in (4, 19, 34):                                     # its merlons, as the wall's, a size down
        for x0, tones in ((cx - 7, (4, 3, 2)), (cx + 5, (4, 3, 1))):
            y = far + d - TALL + 1
            for i, t in enumerate(tones):
                arch.rect(x0 + i, y - 6, x0 + i, y + 2, C('tile', t)); arch.rect(x0 + i, y + 3, x0 + i, y + 5, C(S, max(1, t - 1)))
            arch.rect(x0, y - 7, x0 + 2, y - 7, INK); arch.rect(x0, y + 6, x0 + 2, y + 6, C(S, 0))
            arch.rect(x0 - 1, y - 6, x0 - 1, y + 5, INK) if x0 < cx else arch.rect(x0 + 3, y - 6, x0 + 3, y + 5, INK)
    c.put(arch, 0, 0)
    foot = g - 4
    top_ = foot - 40
    for part in (0, 1):                                       # the one that went bareheaded: its far teeth, its shaft and its floor, its near teeth
        if part:
            turret(foot, 14, 38)
            walls.slit(c, cx - 2, foot - 22, lit=not boarded)
            floor = round_of(c, cx, top_, 12.6, 4.6)
            c.fill(floor, S, np.where(xx < cx + 5, 4, 3)); c.fill(floor & ~move(floor, 0, 1), S, 1); c.fill(floor & ~move(floor, 0, 2) & move(floor, 0, 1), S, 2)
        for q in ((-.86, -.3, .3, .86) if not part else (-1, -.55, 0, .55, 1)):
            x = cx + q * 12.6
            y = top_ + (1 if part else -1) * 4.6 * np.sqrt(max(0, 1 - q * q))
            x0, x1 = int(round(x - 2)), int(round(x + 2))
            c.rect(x0, int(y) - 7, x1, int(y) + 1, C(S, 3 if part else 2)); c.rect(x0, int(y) - 8, x1, int(y) - 7, C('tile', 3 if q < .4 else 2)); c.rect(x0, int(y) - 8, x1 - 1, int(y) - 8, C('tile', 4 if q < .4 else 3))
            c.rect(x0, int(y) - 6, x0, int(y) + 1, C(S, 4 if part else 3)); c.rect(x1, int(y) - 6, x1, int(y) + 1, C(S, 1))
    if boarded:
        M.leafy(c, [(left - 9, far + 42, 3, 12), (left - 8, far + 34, 2.6, 12), (left - 7, far + 26, 2.4, 10), (left + 25, far + 45, 3, 12), (left + 24, far + 38, 2.6, 10)], 21, (1, 2, 3, 4))
    else:
        lay(c, lantern, left - 14, far - 32)
        c.rect(left - 11, far - 34, left - 6, far - 34, C('blackiron', 3)); c.dot(left - 11, far - 33, C('blackiron', 2))
    ink(c)
    return stand_(c, left + 7.5, g, *(() if boarded else [(left - 11, far - 26)]))


def leaf():
    """What is left of its door, swung out, its face to us: the other one burnt very well, that winter."""
    c, yy, xx = canvas(36, 44)
    planks_, x1, g = walls.planks, 27, 36
    planks_(c, poly(c.h, c.w, [(x1 - 18, g - 21), (x1 - 9, g - 26), (x1, g - 27), (x1, g), (x1 - 18, g)]), x1 - 9, 5)
    for y in (g - 17, g - 5):
        walls.strap(c, x1 - 15, x1 - 2, y, False)
    ink(c)
    tuft(c, x1 - 19, g, 3); tuft(c, x1 - 8, g, 2)
    return done(c, x1 + 1)


def stand_(c, x, g, flame=None):
    y0, y1, x0, x1 = *np.nonzero(c.a.any(1))[0][[0, -1]], *np.nonzero(c.a.any(0))[0][[0, -1]]
    n = Cel(int(x1 - x0) + 3, int(y1 - y0) + 3)
    n.c[1:-1, 1:-1], n.glow[1:-1, 1:-1] = c.c[y0:y1 + 1, x0:x1 + 1], c.glow[y0:y1 + 1, x0:x1 + 1]
    return n, dict(foot=[int(x - x0 + 1), int(g - 1 - y0 + 1)], **(dict(flame=[int(flame[0] - x0 + 1), int(flame[1] - y0 + 1)]) if flame else {}))


def pieces():
    p = dict(fountain_great=(done([fountain(f) for f in range(4)], 65), [7, 2]), fountain_dry=(done(fountain(0, True), 65), [7, 2]),
             griffin_left=(griffin(True), [2, 1]), griffin_right=(griffin(False, True), [2, 1]),
             gate_east=(gate_east(), [1, 5]), gate_east_boarded=(gate_east(True), [1, 5]), gate_leaf=(leaf(), [1, 1]))
    out = {name: (cel, dict(facts, cells=cells)) for name, ((cel, facts), cells) in p.items()}
    out['stair_great'] = stair()
    return out
