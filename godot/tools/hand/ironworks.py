"""Blackiron's ironworks: the blast furnace at the bend of its road, the floor its iron is run out on, the heap its slag is tipped on
and the iron itself. python -B ironworks.py [folder] packs assets/world/ironworks.png, _lit.png and .json.

`flame`: the heart of the fire in the furnace's arch; `throat`: where it burns out of the top; `ways` of the floor (the piece `casting`):
how the iron goes, for shaders/casting.gdshader: red how far it has run to get there, in pixels, green how soon it is cold."""
import sys
from places_fort import *
from furniture_garden import watering_can
from headframe import LAMP_KEY, PIT_LAMP
from indoors_blackiron import boot_pair
from things_village import BREECHES, SHIRT, box, grain, hung, tuft

W_, H_ = 116, 128
G, CX = 120, 48                # the ground, and the middle of the stack and of its arch
TOP, FOOT = 36, G - 15         # where the stack ends under its gallery, and where it stands on its stones
SHEETS = (('rust', 4), ('rust', 3), ('water', 3), ('rust', 4), ('water', 2), ('rust', 3))


def half(y):
    """How far the stack's side is from its middle at row `y`."""
    return 15 + (np.clip(y, TOP, FOOT) - TOP) / (FOOT - TOP) * 11


def stack(c):
    yy, xx = M.grid_of(c)
    wide = half(yy)
    m = (yy >= TOP) & (yy <= FOOT) & (np.abs(xx - CX) <= wide)
    bricks(c, m, 3, base=3)
    f = (xx - CX) / wide
    c.shade(m & (f < -.8), 1); c.shade(m & (f > .25), -1); c.shade(m & (f > .68), -1)
    soot = noise(c.h, c.w, 6, 8, 11)
    c.shade(m & (yy < TOP + 7 + soot * 22), -1); c.shade(m & (yy < TOP + soot * 12), -1)
    c.shade(m & (np.abs(xx - CX) < 6 + soot * 5) & (yy > FOOT - 32) & (yy < FOOT - 12), -1)      # what comes out over its arch, every day
    for x in (-.52, .52):                                                                       # its straps
        for y in range(TOP + 6, FOOT - 24):
            at = round(CX + x * float(half(y)))
            c.dot(at, y, C('blackiron', 3)); c.dot(at + 1, y, C('blackiron', 1))
    for y in (TOP + 5, TOP + 19, TOP + 33):                                                     # and its hoops, a hand wide
        iron(c, (yy >= y) & (yy < y + 4) & (np.abs(xx - CX) <= wide + 1), y, 2, .62, round_(xx, CX, wide))
        for k in range(-4, 5):
            at = round(CX + k * float(half(y)) / 4.4)
            c.dot(at, y + 1, C('blackiron', 4)); c.dot(at + 1, y + 2, C('blackiron', 0))


def stones_under(c):
    yy, xx = M.grid_of(c)
    wide = 29 + (yy > G - 5)
    m = (yy >= FOOT - 1) & (yy <= G) & (np.abs(xx - CX) <= wide)
    stones(c, CX - 31, FOOT - 1, CX + 31, G, 21, (5, 5, 6), 3, within=m)
    recode(c, 'stone', 'basalt'); recode(c, 'moss', 'soot')
    c.shade(m & (yy == FOOT - 1), 1); c.shade(m & (xx > CX + 16), -1); c.shade(m & (xx < CX - 24), 1)


def arch(c):
    """Where it is tapped: fire behind a dam of clay, a notch in it."""
    yy, xx = M.grid_of(c)
    ring = Cel(c.w, c.h)
    hole = voussoirs(ring, CX, 11, G - 36, G - 24, G - 1, 5, 31, 4)
    recode(ring, 'stone', 'basalt')
    ink(ring); c.put(ring, 0, 0)
    q = np.hypot((xx - CX) / 11.5, (yy - G + 7) / 27) + (noise(c.h, c.w, 5, 17, 8) - .5) * .42
    c.fill(hole, 'flame', tidy(np.select([q < .32, q < .58, q < .84], [3, 2, 1], 0), hole))
    c.glow = np.where(hole, C('flame', 0) + tidy(np.select([q < .26, q < .56, q < .86], [4, 3, 2], 1), hole), c.glow)
    deep = hole & (q > 1.04)
    c.fill(deep, 'ember', 2); c.glow = np.where(deep, C('ember', 4), c.glow)
    dam = hole & (yy > G - 7 + np.round(np.abs(np.abs(xx - CX) - 6) * .12)) & (np.abs(xx - CX) > 2)
    c.fill(dam, 'char', 1); c.fill(dam & ~move(dam, 0, 1), 'rust', 4)
    c.glow = np.where(dam, C('ember', 1), c.glow); c.glow = np.where(dam & ~move(dam, 0, 1), C('flame', 2), c.glow)
    return hole


def gallery(c):
    """Where they feed it: boards on brackets round its throat, and a rail nobody leans on."""
    yy, xx = M.grid_of(c)
    def throat(n):
        m = (np.abs(xx - CX) <= 11 - (yy < 20)) & (yy >= 16) & (yy <= TOP)
        iron(n, m, 5, 2, .5, round_(xx, CX, 11))
        for y in (20, 28):
            n.rect(CX - 11, y, CX + 11, y, C('blackiron', 0)); n.rect(CX - 11, y + 1, CX - 2, y + 1, C('blackiron', 4))
        lip = ellipse(c.h, c.w, CX, 16, 11, 3.4)
        n.fill(lip, 'blackiron', np.where(xx < CX - 3, 4, 2))
        inside = ellipse(c.h, c.w, CX, 16, 8.6, 2.2)
        n.fill(inside, 'flame', np.where(np.abs(xx - CX) < 5, 2, 1)); n.glow = np.where(inside, C('flame', 2) + (np.abs(xx - CX) < 5), n.glow)
    lay(c, throat)
    for way in (-1, 1):
        lay(c, lambda n: [n.line(CX + way * (17 + i), TOP + 11 - i * 0, CX + way * (24 + i), TOP + 2, C('oak', 3 - i - (way > 0))) for i in (0, 1)])
    lay(c, lambda n: (plank(n, CX - 27, TOP - 2, CX + 27, TOP + 2, 4, 'oak'), [n.rect(x, TOP - 1, x, TOP + 1, C('oak', 2)) for x in range(CX - 20, CX + 27, 9)], n.rect(CX + 12, TOP - 1, CX + 27, TOP + 1, C('oak', 3))))
    def rail(n):
        for k, x in enumerate(range(CX - 26, CX + 27, 13)):
            n.rect(x, TOP - 12, x, TOP - 3, C('blackiron', 4 if x < CX else 3))
        n.rect(CX - 26, TOP - 12, CX + 26, TOP - 12, C('blackiron', 4)); n.rect(CX - 26, TOP - 8, CX + 26, TOP - 8, C('blackiron', 2))
        n.rect(CX + 5, TOP - 12, CX + 13, TOP - 12, C('rust', 3))
    lay(c, rail)


def blowing_house(c):
    """Its lungs, in a lean-to: two boards and an ox, and nobody lets them rest."""
    yy, xx = M.grid_of(c)
    x0, x1, eave = CX + 27, CX + 58, G - 21
    def room(n):
        n.rect(x0, eave - 8, x1 - 2, G, C('oak', 0))
        for x in range(x0, x1 - 2, 5):
            n.rect(x, eave - 8, x, G - 3, INK)
        n.rect(x0, G - 3, x1 - 2, G, C('soil', 1))
    lay(c, room)
    lay(c, bellows, x0 + 7, G - 9)
    lay(c, lambda n: (n.rect(x0 - 3, G - 11, x0 + 4, G - 8, C('blackiron', 2)), n.rect(x0 - 3, G - 11, x0 + 4, G - 11, C('blackiron', 4)), n.rect(x0 - 3, G - 8, x0 + 4, G - 8, C('rust', 2))))    # the pipe it blows through
    lay(c, post, x1 - 4, eave - 2, G, (5, 3, 1), 'oak')
    def roof(n):
        m = poly(c.h, c.w, [(x0 - 2, eave - 15), (x1 + 3, eave - 5), (x1 + 3, eave + 1), (x0 - 2, eave - 5)])
        k = ((xx - x0 + 2) // 6).clip(0, 5)
        for i, (ramp, t) in enumerate(SHEETS):
            n.fill(m & (k == i), ramp, t)
        n.shade(m & ((xx - x0 + 2) % 6 == 0), -2); n.shade(m & ((xx - x0 + 2) % 6 == 1), 1)
        n.shade(m & ~move(m, 0, -2), -1); n.shade(m & ~move(m, 0, 1), 1)
    lay(c, roof)
    c.map(x1 - 7, eave + 2, PIT_LAMP, LAMP_KEY)


def firelit(c, at, reach, steps=(0, -1, -2, -3)):
    """What a fire at `at` lights of it by night, in flat steps out to `reach`: everything turns to brick."""
    yy, xx = M.grid_of(c)
    far = np.hypot(xx - at[0], (yy - at[1]) * .8) / reach + (noise(c.h, c.w, 7, 5, 9) - .5) * .16
    lit = c.a & (c.c != INK) & (c.glow < 0) & (far < 1)
    tone = np.clip(c.c % 8 + np.select([far < .42, far < .62, far < .82], steps[:3], steps[3]), 0, 5)
    c.glow = np.where(lit & (c.c % 8 + np.select([far < .42, far < .62, far < .82], steps[:3], steps[3]) >= 0), C('rust', 0) + tone, c.glow)


def furnace():
    """It was lit before anybody now living was born, and it has never once been let go out."""
    c, yy, xx = canvas(W_, H_)
    lay(c, blowing_house)
    lay(c, stack)
    lay(c, stones_under)
    gallery(c)
    hole = arch(c)
    firelit(c, (CX, G - 14), 46)
    firelit(c, (CX, 14), 26, (1, 0, -1, -2))
    ink(c)
    return stand(c, CX - 1, [5, 2], soil='slag', flame=[CX, G - 12], throat=[CX, 16], lamp=[CX + 55, G - 12])


def blaze(f):
    """What burns out of its throat."""
    c, yy, xx = canvas(44, 44)
    fire(c, 21, 38, 10, 25, f)
    return c


# ------------------------------------------------------------------ the floor it is run out on

FLOOR = (132, 40)
RUN = 118                      # the column the iron comes down, from the arch
SOW = 19                       # the row it goes along, from there to the left
PIGS = range(10, 109, 9)       # the columns of the moulds, either side of it


def iron_ways():
    """(how far it has run, how near the edge it is) for every pixel the iron fills."""
    w, h = FLOOR
    far, edge = np.full((h, w), -1), np.zeros((h, w))
    def fill(x0, y0, x1, y1, at, rim):
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                if far[y, x] < 0:
                    far[y, x] = at(x, y)
                edge[y, x] = rim(x, y)
    down = SOW + 2
    fill(RUN - 2, 1, RUN + 2, SOW + 3, lambda x, y: y, lambda x, y: abs(x - RUN) / 2)
    fill(8, SOW - 1, RUN + 2, SOW + 3, lambda x, y: down + max(0, RUN - x), lambda x, y: abs(y - SOW - 1) / 2)
    for x in PIGS:
        k = down + RUN - x
        fill(x - 1, SOW - 12, x + 2, SOW - 2, lambda _, y: k + (SOW - 1 - y) * 2, lambda i, y: (abs(i - x - .5) > 1) * .9 + .3)
        fill(x - 1, SOW + 4, x + 2, SOW + 14, lambda _, y: k + (y - SOW - 3) * 2, lambda i, y: (abs(i - x - .5) > 1) * .9 + .3)
    return far, edge


def casting():
    """Sand, raked every evening, the sow and her pigs in it. They were called that before anybody thought it was funny."""
    w, h = FLOOR
    c, yy, xx = canvas(w, h)
    far, edge = iron_ways()
    n, m = noise(h, w, 7, 12, 5), noise(h, w, 16, 13, 4)
    # (Its corners are trodden round: a yard, not a carpet.)
    off = np.hypot(np.clip(np.abs(xx - w * .46) - w * .46 + 13, 0, None), np.clip(np.abs(yy - h / 2) - h / 2 + 13, 0, None)) + n * 5 + m * 4
    bed = (off < 14.5) | (np.abs(xx - RUN) <= 5 + n * 2) & (yy <= SOW + 9) & (yy >= 1)
    c.fill(bed, 'umber', np.select([n < .34, n > .72], [1, 3], 2))
    c.fill(bed & ((yy + np.round(m * 3)) % 4 == 0) & (n > .4), 'umber', 3)
    way = far >= 0
    c.fill(grow(way) & ~way, 'umber', 0); c.fill(move(way, 1, 1) & ~way & bed, 'umber', 4)
    lit = way & ~move(way, 1, 1)
    c.fill(way, 'blackiron', 2); c.fill(lit, 'blackiron', 4); c.fill(way & ~move(way, -1, -1), 'blackiron', 1)
    c.fill(lit & (n > .66), 'rust', 3)                             # cold, and rusting as soon as it is
    return done(c, RUN, way=[RUN, 1])


def way_picture(folder, at):
    """`iron_ways` as the shader reads it, trimmed as `casting` is: `at`, where RUN's first pixel is in that piece."""
    far, edge = iron_ways()
    w, h = FLOOR
    out = np.zeros((h, w, 4), np.uint8)
    out[far >= 0] = np.stack([far, edge * 200, far * 0, far * 0 + 255], -1)[far >= 0].astype(np.uint8)
    Image.fromarray(np.roll(out, (at[1] - 1, at[0] - RUN), (0, 1)), 'RGBA').save(folder + '/ironworks_way.png')


# ------------------------------------------------------------------ what it leaves

def slag_heap():
    """Two hundred years of what the iron did not want. The top is this evening's."""
    c, yy, xx = canvas(92, 60)
    g = 54
    rows = ((g - 25, 30, 58, 13), (g - 18, 20, 69, 14), (g - 11, 12, 77, 13), (g - 4, 6, 83, 12), (g, 3, 87, 8))
    k = 0
    for y, x0, x1, tall in rows:
        x = x0
        while x < x1 - 4:
            r = rng(k * 7 + 3)
            w = int(r.integers(9, 17))
            ramp = ('blackiron', 'soot', 'blackiron', 'basalt', 'soot')[int(r.integers(0, 5))] if k % 8 else 'slag'
            lay(c, rock, x, y + int(r.integers(-1, 3)), min(w, x1 - x), int(tall * r.uniform(.75, 1.15)), k * 3 + 2, ramp, 2.2)
            x, k = x + w - 3, k + 1
    hot = np.hypot((xx - 44) / 36, (yy - g + 30) / 30) + (noise(c.h, c.w, 8, 6, 4) - .5) * .7
    crack = c.a & (c.c == INK) & move(c.a, 1, 0) & move(c.a, -1, 0) & move(c.a, 0, 1)
    c.fill(crack & (hot < .7), 'rust', np.where(hot < .3, 2, 1))
    c.glow = np.where(crack & (hot < .95), np.select([hot < .25, hot < .48, hot < .7], [C('flame', 3), C('flame', 2), C('flame', 1)], C('ember', 4)), c.glow)
    warm = c.a & (c.c != INK) & (c.glow < 0) & grow(c.glow >= 0) & (hot < .7)
    c.glow = np.where(warm, np.where(hot < .4, C('flame', 0), C('ember', 2)), c.glow)
    return stand(c, 45, [5, 2], soil='slag')


def slag_poured():
    """What has just been tipped down the front of it, over `slag_heap`'s picture."""
    c, yy, xx = canvas(92, 60)
    g, n = 54, noise(60, 92, 4, 31, 6)
    for x0, y0, x1, y1, wide in ((44, g - 37, 41, g - 24, 4.4), (41, g - 25, 47, g - 13, 3.8), (47, g - 14, 44, g - 4, 3), (41, g - 25, 30, g - 15, 2.6), (47, g - 18, 58, g - 9, 2.2)):
        along = ((xx - x0) * (x1 - x0) + (yy - y0) * (y1 - y0)) / ((x1 - x0) ** 2 + (y1 - y0) ** 2)
        at = np.clip(along, 0, 1)
        off = np.hypot(xx - x0 - (x1 - x0) * at - (n - .5) * 5, (yy - y0 - (y1 - y0) * at) * 1.2)
        for r, t in ((wide, 1), (wide * .66, 2), (wide * .34, 3)):
            m = off < r
            c.fill(m & ((c.c < 0) | (c.c % 8 < t)), 'flame', t)
    c.glow = np.where(c.a, c.c, -1)
    return c


def pigs():
    """What it is all for: a day's iron in a stack, and a glove somebody will want back."""
    c, yy, xx = canvas(52, 34)
    g = 29
    def bar(n, x, y, w, t):
        n.rect(x, y, x + w, y + 3, C('blackiron', t)); n.rect(x, y, x + w, y, C('blackiron', t + 2)); n.rect(x, y + 3, x + w, y + 3, C('blackiron', t - 1))
        n.rect(x + w, y + 1, x + w, y + 3, C('blackiron', t - 1)); n.rect(x + 2, y + 2, x + 5, y + 2, C('rust', 1 + t))
    for k, row in enumerate((((4, 13), (19, 12), (33, 13)), ((7, 13), (22, 15)), ((11, 12), (25, 10)), ((15, 14),))):
        for i, (x, w) in enumerate(row):
            lay(c, bar, x, g - 3 - k * 4, w, 2 if (k + i) % 3 else 1)
    c.map(20, g - 19, ['.hhh.', 'hHHHh', 'HhHh.'], key(hide='..hH'))
    ink(c)
    return stand(c, 25, [3, 1], soil='slag')


def ladle(full):
    """The pot its slag is wheeled off in, end on to its rails: two fingers thick, and what is in it still has the day to spare."""
    c, yy, xx = canvas(27, 27)
    for x in (6, 18):
        c.rect(x, 22, x + 2, 24, C('blackiron', 1)); c.rect(x, 22, x + 1, 22, C('blackiron', 3))
    c.rect(4, 20, 22, 21, C('blackiron', 2)); c.rect(4, 20, 17, 20, C('blackiron', 4))
    pot = (yy >= 8) & (yy <= 20) & (np.abs(xx - 13) <= 9.6 - np.clip(yy - 9, 0, 20) ** 2 * .045)
    def body(n):
        iron(n, pot, 4, 2, .62, round_(xx, 13, 9.6))
        n.rect(3, 12, 23, 13, C('blackiron', 1)); n.rect(3, 12, 15, 12, C('blackiron', 4))                       # the ring it hangs by
        lip = ellipse(c.h, c.w, 13, 8, 10, 3.2); n.fill(lip, 'blackiron', np.where(xx < 10, 4, 3))
        inside = ellipse(c.h, c.w, 13, 8, 8, 2.1)
        n.fill(inside, 'blackiron', 0)
        if full:
            hot = ellipse(c.h, c.w, 13, 7, 8, 2.8) | inside
            n.fill(hot, 'flame', np.where(np.hypot((xx - 11) / 6, (yy - 7) / 2) < .8, 3, 1))
            n.glow = np.where(hot, C('flame', 2) + (np.hypot((xx - 11) / 6, (yy - 7) / 2) < .9) * 1, n.glow)
            for x, y, t in ((9, 6, 0), (16, 8, 0), (17, 7, 0)):                                                 # a crust on it
                n.dot(x, y, C('ember', 2)); n.glow[y, x] = C('flame', 1)
            drip = (np.abs(xx - 19) < 1) & (yy >= 9) & (yy < 15)
            n.fill(drip, 'flame', 1); n.glow = np.where(drip, C('flame', 2), n.glow)
    lay(c, body)
    if full:
        rim = (c.glow < 0) & c.a & (c.c != INK) & (yy < 16) & (np.abs(xx - 13) > 5)
        c.glow = np.where(rim, C('rust', 2) + (yy < 12), c.glow)
    ink(c)
    return done(c, 13, flame=[13, 7])


def bar():
    """What he stirs it with: nine feet of iron, and the last one always red."""
    c, yy, xx = canvas(34, 12)
    for i in range(28):
        x, y = 3 + i, 9 - round(i * .2)
        hot = i < 6
        c.dot(x, y, C('flame', 2 - i // 3) if hot else C('blackiron', 4)); c.dot(x, y + 1, C('ember', 3) if hot else C('blackiron', 1))
        if hot:
            c.glow[y, x] = C('flame', 3 - i // 3); c.glow[y + 1, x] = C('flame', 1)
    ink(c)
    return done(c, 30, hand=[27, 4])


def pit_ring():
    """Three yards of somebody's own earth, carried up by the bucket, and whitewashed stones so that no cart forgets it."""
    c, yy, xx = canvas(58, 34)
    cx, cy, n = 28, 16, noise(34, 58, 5, 23, 4)
    far = ((np.abs(xx - cx) / 23) ** 2.7 + (np.abs(yy - cy) / 11) ** 2.7) ** (1 / 2.7)
    c.fill(far < .94, 'soil', np.where(n > .55, 2, 1))
    c.fill(far + (n - .5) * .5 < .78, 'grass', np.where(n > .6, 3, 2))
    c.fill(far + (n - .5) * .7 + (xx - yy) * .004 < .42, 'grass', np.where(n > .5, 4, 3))
    for k in range(18):
        a = k / 18 * 2 * np.pi + .1
        co, si = np.cos(a), np.sin(a)
        x, y, r = cx + 23 * np.sign(co) * abs(co) ** .76, cy + 11 * np.sign(si) * abs(si) ** .76, 2.1 + (k * 7 % 4) * .24
        if k == 4:
            x, y = x + 2, y + 3                                 # a cart did, once
        lay(c, ball, x, y, r, r * .78, 'plaster', (5, 4, 3, 1))
    ink(c)
    for k, (x, y) in enumerate(((14, 15), (20, 9), (37, 11), (42, 17), (31, 23), (18, 21), (24, 17))):
        tuft(c, x, y, 3, 2 + k % 2)
    for x, y in ((17, 18), (35, 8), (39, 21), (25, 24)):
        c.dot(x, y, C('plaster', 5)); c.dot(x + 1, y, C('gilt', 3))
    return done(c, cx, flat=True)


def pit_lamp():
    """It is given a lamp of its own at night, and the can lives under it."""
    c, yy, xx = canvas(30, 42)
    g = 37
    lay(c, rod, [(19, g), (18, 24), (19, 9)], 1.2, 'oak', 3)
    lay(c, rod, [(20, 11), (13, 9), (7, 10)], .9, 'oak', 3)
    lay(c, rod, [(18, 17), (13, 10)], .6, 'oak', 2)
    c.map(4, 11, PIT_LAMP, LAMP_KEY)
    can, _ = watering_can()
    c.put(can, 1, g - can.h + 2)
    firelit(c, (9, 18), 20, (1, 0, -1, -2))
    ink(c)
    return done(c, 15, flame=[9, 18])


def pit_washing():
    """Monday's, at Blackiron: it goes in black and comes out grey. Nobody knows whose the yellow one is, or how."""
    w, h = 62, 42
    c, yy, xx = canvas(w, h)
    x0, x1, g = 8, 51, 36
    rope = lambda x: int(round(9 + 5 * 4 * (x - x0) / (x1 - x0) * (1 - (x - x0) / (x1 - x0))))
    lay(c, lambda n: n.map(10, rope(14) + 1, BREECHES, key(cinders='012345')))
    lay(c, lambda n: n.map(20, rope(26) + 1, SHIRT, key(thatch='012345')))
    lay(c, hung, rope, 34, 9, 13, 'soot', 4, 2)
    lay(c, hung, rope, 44, 4, 6, 'cinders', 3, 1)
    for x, lean in ((x0 - 2, 1), (x1 - 1, 0)):                  # two props the mine had finished with
        for y in range(4, g + 1):
            o = lean * (y < 20) + (y > 28)
            for i, t in enumerate((4, 3, 1)):
                c.dot(x + i + o, y, C('oak', t))
        grain(c, box(c, x + 1, 12, x + 1, g), x, 3, True); c.rect(x + lean, 4, x + 1 + lean, 4, C('oak', 5))
        c.rect(x + lean, 10, x + 2 + lean, 10, C('blackiron', 2))
    ink(c)
    for x in range(x0 + 1, x1):
        c.dot(x, rope(x), C('drift', 5 if x % 4 else 3))
    for x in (12, 18, 23, 28, 35, 41, 46):
        c.rect(x, rope(x) - 1, x, rope(x) + 1, C('oak', 5)); c.dot(x + 1, rope(x) + 1, C('oak', 2))
    return done(c, 29.5, sway=[[9, rope(x0 + 2), 41, g - rope(x0 + 2) - 4]])


def pit_boots():
    """Nobody has ever gone into that house in his boots. One of them has not been anybody's for some time, and is doing very well."""
    c, yy, xx = canvas(50, 24)
    g = 19
    for x, tall, ramp in ((3, 9, 'boot'), (14, 8, 'soot'), (25, 7, 'cocoa')):
        lay(c, lambda n: boot_pair(n, x, g, tall, ramp))
    lay(c, lambda n: n.map(37, g - 7, ['.4332', '.4321', '.3221', '.3221', '43221', '32221', 'kkkkk'], {**{q: C('tan', int(q)) for q in '1234'}, 'k': C('soot', 1)}))
    c.map(35, g - 11, ['..rR...', '.RrrgR.', 'gGrgRrg', '.gGGgg.', '..gGg..'], {'r': C('wine', 4), 'R': C('red', 3), 'g': C('leaf', 3), 'G': C('leaf', 4)})
    ink(c)
    return done(c, 23)


def pieces():
    out = {'furnace': furnace(), 'casting': casting(), 'slag_heap': slag_heap(), 'pigs': pigs(), 'ladle_full': ladle(True), 'ladle_empty': ladle(False), 'bar': bar()}
    out['slag_poured'] = done(slag_poured(), 45)
    out |= {'pit_ring': pit_ring(), 'pit_lamp': pit_lamp(), 'pit_washing': pit_washing(), 'pit_boots': pit_boots()}
    flames = [blaze(f) for f in range(6)]
    out['blaze'] = done(flames, 21)
    return out


if __name__ == '__main__':
    folder = sys.argv[1] if len(sys.argv) > 1 else WORLD
    made = pieces()
    pack('ironworks', made, folder)
    way_picture(folder, made['casting'][1]['way'])
