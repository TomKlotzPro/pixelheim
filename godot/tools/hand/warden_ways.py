"""The Seam Warden's three ways out of its hall (scripts/features/warden_runs/warden_hall.gd): the cracks its walls already
show, each with the light of what is behind it, the props that lean on them, and the hillside the last lets in, Blackiron's
bare earth with the first grass on it, thickest where the hole breathes. python warden_ways.py   writes assets/world/
warden_ways.png, _lit.png, .json and warden_hill.png."""
from dungeon_things import *
# its cells: from the hall's (38, 0), 22 across and 21 down, 16 px each
W, H = 22 * 16, 21 * 16
# the mines' ground as the land draws it, dark to light, and the grass
EARTH = [(71, 50, 53), (100, 74, 67), (133, 103, 91), (164, 132, 112), (200, 167, 138)]
GRASS = [(58, 88, 66), (82, 118, 68), (112, 146, 72), (148, 172, 80)]
# the rock's broken lip, as the light finds it
LIP = [(43, 28, 54), (113, 71, 74), (194, 143, 100)]


def lie(cell, seed):
    """Smooth, 0 to 1, its hills about `cell` pixels wide."""
    g = np.random.default_rng(seed)
    grid = g.random((H // cell + 3, W // cell + 3))
    y, x = np.mgrid[0:H, 0:W] / cell
    i, j, v, u = y.astype(int), x.astype(int), y % 1, x % 1
    v, u = v * v * (3 - 2 * v), u * u * (3 - 2 * u)
    return (grid[i, j] * (1 - u) + grid[i, j + 1] * u) * (1 - v) + (grid[i + 1, j] * (1 - u) + grid[i + 1, j + 1] * u) * v


def hill():
    yy, xx = np.mgrid[0:H, 0:W].astype(float)
    broad, middling, fine = lie(48, 3), lie(17, 5), lie(5, 9)
    rough = middling * .6 + fine * .4
    # where the rock ends: a broken line, and the hole in it
    line = 66 + (lie(14, 21) - .5) * 16 + (fine - .5) * 5
    hole = np.clip(1 - np.abs(yy - 188) / 40, 0, 1)
    line = np.where(hole > 0, line - 40 * np.minimum(1, hole * 2.6), line)
    out = np.zeros((H, W, 4), np.uint8)
    ground = xx > line
    tone = np.full((H, W), 2)
    # the lie of the land, each rise lit along its brow and dark under it
    for y0, bend, tall, seed in ((46, .16, 22, 31), (300, .12, 26, 32), (120, -.05, 13, 33)):
        brow = y0 - (xx - 60) * bend + 12 * np.sin(xx / 41 + seed) + (lie(23, seed) - .5) * 14
        far = yy - brow
        run = np.clip((xx - 86) / 40, 0, 1) * np.clip((W + 40 - xx) / 60, 0, 1)
        if seed == 33:
            run = run * np.clip((230 - xx) / 60, 0, 1)
        tone = np.where((far > -7 * run) & (far <= 0), 3, tone)
        tone = np.where((far > -2.2 * run) & (far <= 0), 4, tone)
        tone = np.where((far > 0) & (far < tall * run * (.55 + rough * .6)), 1, tone)
    tone = np.where((tone == 2) & (broad * .7 + rough * .3 > .62), 3, tone)
    # the way it takes, up and off to the right, where nothing grows
    way = np.abs(yy - np.interp(xx, [30, 90, 150, 230, 360], [190, 186, 178, 150, 138])) + (rough - .5) * 9
    tone = np.where((way < 9) & (tone < 4), 3, tone)
    rgb = np.array(EARTH)[tone]
    # grass, about the hole first, then in islands
    green = np.clip(1.15 - np.hypot((xx - 104) / 104, (yy - 196) / 78), 0, 1) + (broad - .5) * .7 + (middling - .5) * .5 - np.clip(1 - way / 13, 0, 1) * .55
    grown = green > .34
    shade = np.clip(((green - .34) * 3.2 + (rough - .45) * 3.4 + 1.1), 0, 3).astype(int)
    rgb = np.where(grown[..., None], np.array(GRASS)[shade], rgb)
    # its blades hang over what is bare below it
    edge = grown & ~np.roll(grown, -1, 0)
    rgb = np.where((edge | (np.roll(edge, 1, 0) & (fine > .5)))[..., None], np.array(GRASS[0]), rgb)
    # the rock's shade on it, the light being from the left
    near = xx - line
    dark = ground & (near < 9 + rough * 6) & (hole < .25)
    rgb = np.where(dark[..., None], (rgb * np.array([.62, .58, .72])).astype(int), rgb)
    for at, colour in ((3.4, LIP[1]), (1.8, LIP[0])):
        rgb = np.where((ground & (near < at) & (hole < .5))[..., None], np.array(colour), rgb)
    # stones and a few flowers
    g = np.random.default_rng(12)
    for _ in range(150):
        x, y = int(g.integers(78, W - 4)), int(g.integers(4, H - 4))
        if not ground[y, x]:
            continue
        if grown[y, x]:
            colour = [(240, 232, 214), (226, 186, 88), GRASS[3]][int(g.integers(0, 3))]
            rgb[y, x] = colour
            if colour != GRASS[3]:
                rgb[y + 1, x] = GRASS[0]
        else:
            rgb[y, x:x + 2] = EARTH[4]; rgb[y + 1, x:x + 3] = EARTH[1]
    out[..., :3] = rgb
    out[..., 3] = np.where(ground, 255, 0)
    return Image.fromarray(out)


def crack(long, ramp, seed, gapes):
    """A crack across the rock, seen from above, `long` pixels from the hall (its right) to what is behind: a black gash that
    goes from side to side, thin ones running off it, its lower lip catching the light, and what shines behind it a thread
    in the deep of it, wider where it goes all the way through."""
    g = rng(seed)
    c = Cel(long + 8, 34)
    trunk = [(long + 3 - i * 8, 17 + (g.uniform(1.6, 4.6) * (1 if i % 2 else -1) if 0 < i else 0)) for i in range(long // 8 + 1)]
    ways = [(trunk, gapes)]
    for at, up in ((1, -1), (2, 1), (len(trunk) - 2, -1)):
        x, y = trunk[at]
        ways.append(([(x, y), (x - 3, y + up * 5), (x - 9 - g.uniform(0, 3), y + up * 8), (x - 11, y + up * 13)], 1.2))
    yy, xx = np.mgrid[0:c.h, 0:c.w].astype(float)
    wide, shines = np.full((2, c.h, c.w), -9.)
    for way, most in ways:
        run = 0
        for (x0, y0), (x1, y1) in zip(way, way[1:]):
            span = np.hypot(x1 - x0, y1 - y0)
            t = np.clip(((xx - x0) * (x1 - x0) + (yy - y0) * (y1 - y0)) / span ** 2, 0, 1)
            off = np.hypot(xx - x0 - t * (x1 - x0), yy - y0 - t * (y1 - y0))
            along = (run + t) / (len(way) - 1)
            wide = np.maximum(wide, most * (1 - .6 * along) - off)
            slit = np.clip(1.7 * np.abs(np.sin(np.pi * (3.4 * along + .35))) - .55, 0, 1) if way is trunk else 1 - along
            shines = np.maximum(shines, most * .58 * (1 - .5 * along) * (.4 + .6 * slit) - off)
            run += 1
    wide[[0, 1, -2, -1]] = wide[:, [0, 1, -2, -1]] = -9
    gash = wide > 0
    lip = ~gash & (np.roll(gash, 1, 0) | np.roll(np.roll(gash, 1, 0), 1, 1))
    c.fill(lip, 'pit', 3)
    c.fill(gash, 'jet', 0)
    lit = (shines > 0) & gash
    tone = np.clip(1 + (shines * 1.5).astype(int), 1, len(PAINTBOX[ramp]) - 1)
    c.fill(lit, ramp, tone)
    c.glow = np.where(lit, C(ramp, 0) + tone, c.glow)
    return c


def leaning(w, h, foot, head):
    """A pit prop somebody wedged against the wall, and a wedge under it."""
    c, yy, xx = canvas(w, h)
    axis = np.array(head, float) - foot
    long = np.hypot(*axis); axis /= long
    s, t = (xx - foot[0]) * axis[0] + (yy - foot[1]) * axis[1], (yy - foot[1]) * axis[0] - (xx - foot[0]) * axis[1]
    m = (s >= 0) & (s <= long) & (np.abs(t) < 3.3)
    c.fill(m, 'timber', np.where(t < -1.2, 4, np.where(t < 1.4, 3, 2)))
    c.fill(m & ((np.abs(s - long * .3) < .7) | (np.abs(s - long * .72 + t * .4) < .6)), 'timber', 1)
    c.fill(m & (np.abs(s - long * .5) < 1.6), 'blackiron', np.where(t < -1, 3, 2))
    c.fill((np.abs(xx - foot[0]) < 6) & (np.abs(yy - foot[1] - .5) < 2), 'timber', np.where(yy < foot[1], 3, 2))
    return framed(c)


def crumbs(seed, n):
    """What has come off the wall so far."""
    g = rng(seed)
    c, yy, xx = canvas(38, 22)
    for _ in range(n):
        x, y, r = g.uniform(8, 30), g.uniform(8, 16), g.uniform(1.6, 4)
        m = ((xx - x) / r) ** 2 + ((yy - y) / (r * .72)) ** 2 < 1
        c.fill(m, 'pit', np.where((yy - y) < -r * .2, 4, np.where((xx - x) < r * .4, 3, 2)))
    return framed(c)


def hole():
    """The way it left by, seen from Blackiron: the rock broken outward, black behind, grass at its lip."""
    c, yy, xx = canvas(78, 54)
    g = rng(5)
    rim = np.hypot((xx - 39) / 31, (yy - 46) / 38)
    wave = .07 * np.sin(np.arctan2(46 - yy, xx - 39) * 7 + 1) + .05 * np.sin(np.arctan2(46 - yy, xx - 39) * 13)
    down = yy < 47
    c.fill((rim + wave < 1.02) & down, 'pit', np.where(xx + yy < 62, 3, np.where(xx > 52, 1, 2)))
    c.fill((rim + wave < .93) & (rim + wave > .84) & down, 'pit', np.where(xx < 39, 1, 3))
    inside = (rim + wave < .84) & down
    c.fill(inside, 'jet', np.where(yy > 41, 1, 0))
    c.fill(inside & (np.abs(xx - 39 - (yy - 47) * .3) < 5 + (yy - 30) * .5) & (yy > 38), 'pit', np.where(yy > 43, 1, 0))
    for _ in range(9):  # what it pushed out before it
        x, r = g.uniform(10, 68), g.uniform(2.4, 5)
        y = 47 + g.uniform(-2, 2) - (r > 4)
        m = ((xx - x) / r) ** 2 + ((yy - y) / (r * .76)) ** 2 < 1
        if abs(x - 39) > 15 or r < 3:
            c.fill(m, 'pit', np.where(yy - y < -r * .25, 4, np.where(xx - x < r * .3, 3, 2)))
    for x, h in ((9, 5), (12, 7), (15, 4), (61, 5), (64, 8), (67, 5), (70, 4)):
        for k in (-1, 0, 1):
            c.line(x + k, 50, x + k * 2, 50 - h + abs(k) * 2, C('dryish', 2 + (k < 1)))
    return framed(c)


def picks():
    """The five in its back, by their handles."""
    c, yy, xx = canvas(60, 40)
    for x, y, lean, long in ((14, 30, -.55, 15), (23, 25, -.2, 18), (31, 23, .12, 20), (39, 25, .4, 17), (46, 31, .7, 14)):
        top = (x + lean * long, y - long)
        c.line(x, y, *top, C('timber', 4)); c.line(x + 1, y, top[0] + 1, top[1], C('timber', 2))
        c.line(x - 2, y - 1, x + 3, y - 1, C('stone', 3)); c.line(x - 2, y, x + 3, y, C('blackiron', 2))
    return framed(c)


def bird(ramp, pecks):
    """No bigger than a thumb on it, looking left."""
    c, yy, xx = canvas(12, 11)
    y = 1 if pecks else 0
    c.fill(((xx - 6) / 3) ** 2 + ((yy - 6) / 2.2) ** 2 < 1, ramp, np.where(yy < 6, 4, 3))
    c.fill(((xx - 3.6) / 1.7) ** 2 + ((yy - 4 - y * 2) / 1.6) ** 2 < 1, ramp, 4)
    c.dot(8, 5, C(ramp, 2)); c.dot(9, 5, C(ramp, 2)); c.dot(9, 4, C(ramp, 2)); c.dot(7, 6, C(ramp, 2))
    c.dot(1, 4 + y * 3, C('flame', 1)); c.dot(3, 4 + y * 2, INK)
    c.dot(5, 8, C('flame', 1)); c.dot(7, 8, C('flame', 1))
    return framed(c)


def dent():
    """Where it lies, when it doesn't."""
    c, yy, xx = canvas(84, 30)
    off = np.hypot((xx - 42) / 38, (yy - 15) / 11) + .05 * np.sin(np.arctan2(yy - 15, xx - 42) * 5)
    c.fill(off < 1, 'pit', np.where(off > .86, 3, np.where((off > .6) & (yy < 14), 1, 2)))
    return c


if __name__ == '__main__':
    down = crack(44, 'soul', 8, 4.6)
    turned = Cel(down.h, down.w)
    turned.c, turned.glow = down.c.T[::-1].copy(), down.glow.T[::-1].copy()
    pack('warden_ways', {
        'crack_rest': (crack(44, 'flame', 4, 4.4), {'foot': [26, 17]}),
        'crack_gallery': (turned, {'foot': [17, 26]}),
        'crack_out': (crack(56, 'pale', 11, 5.4), {'foot': [32, 17]}),
        'prop_left': (leaning(34, 46, (27, 40), (8, 6)), {'foot': [27, 42]}),
        'prop_right': (leaning(34, 46, (7, 40), (25, 6)), {'foot': [7, 42]}),
        'hole': (hole(), {'foot': [39, 49]}),
        'picks': (picks(), {'foot': [30, 32]}),
        'bird': ([bird('chestnut', False), bird('chestnut', True)], {'foot': [6, 9]}),
        'canary': ([bird('amber', False), bird('amber', True)], {'foot': [6, 9]}),
        'dent': (dent(), {'foot': [42, 15]}),
        'crumbs_1': (crumbs(3, 9), {'foot': [19, 12]}),
        'crumbs_2': (crumbs(9, 7), {'foot': [19, 12]}),
    })
    hill().save(os.path.join(WORLD, 'warden_hill.png'))
