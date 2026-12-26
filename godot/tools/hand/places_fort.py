"""The mine and the fort: what burns, what is dug out, and what a garrison lives with."""
from places_matter import *
import dungeon_things as below
from places_walls import stones, voussoirs


# ------------------------------------------------------------------ fires

def fire(c, cx, foot, wide, tall, frame, of=6):
    """Three tongues that never stand still together, their heart white. Everything in it shines."""
    yy, xx = M.grid_of(c)
    beat = frame / of * 2 * np.pi
    out = np.full((c.h, c.w), -1)
    for layer, (k, tone) in enumerate(((1, 0), (.86, 1), (.66, 2), (.44, 3), (.24, 4))):
        for dx, share, phase in ((0, 1, 0), (-.5, .62, 2.1), (.52, .55, 4.2)):
            h_ = tall * share * k * (1 + .13 * np.sin(beat + phase))
            v = np.clip((foot - yy) / max(1, h_), 0, 1)
            lean = np.sin(beat + phase + v * 3.2) * v * wide * .28
            half = wide * (.62 if dx == 0 else .40) * k * np.sqrt(np.clip(1 - v, 0, 1)) * (.75 + .5 * np.sin(np.clip(v * 2.6 + .35, 0, np.pi)))
            out = np.where((yy <= foot) & (yy > foot - h_) & (np.abs(xx - cx - dx * wide - lean) <= half), tone, out)
    m = out >= 0
    c.fill(m, 'flame', np.clip(out, 0, 4))
    c.glow = np.where(m, RAMP['flame'] * 8 + np.clip(out + 1, 1, 4), c.glow)
    if frame % 3 != 2:                                        # a spark gets away
        x, y = int(cx + (3, -4, 2, 4, -3, 1)[frame]), int(foot - tall - 2 + frame % 3)
        c.dot(x, y, C('flame', 2)); c.dot(x, y + 1, C('flame', 1)); c.glow[y:y + 2, x] = C('flame', 3)
    return m


def coals(c, m, frame, seed=4):
    """Coal alight: lumps of it, some gone grey, breathing."""
    n = noise(c.h, c.w, 2.6, seed) + .08 * np.sin(frame * 2.1 + np.mgrid[0:c.h, 0:c.w][1] * .7)
    t = np.select([n < .34, n < .5, n < .66], [1, 3, 4], 5)
    c.fill(m, 'ember', tidy(t, m)); c.glow = np.where(m, C('ember', 0) + np.clip(t + 1, 2, 5), c.glow)
    c.glow = np.where(m & (n > .66), C('flame', 2), c.glow)


def brazier():
    """Greyhold's fires: an iron basket on three legs, never out."""
    cels = []
    for f in range(6):
        c, yy, xx = canvas(34, 48)
        g, cx = 41, 16
        for x0, x1, t in ((16, 16, 1), (11, 7, 3), (21, 25, 2)):
            for i in (0, 1):
                c.line(x0 + i, 28, x1 + i, g, C('blackiron', max(0, t - 2 * i)))
        c.rect(9, 35, 24, 35, C('blackiron', 2)); c.rect(9, 35, 14, 35, C('rust', 3)); c.dot(8, 39, C('rust', 3)); c.dot(24, 38, C('rust', 2))
        fire(c, cx, 21, 9, 17, f)
        bowl = (yy >= 19) & (yy <= 28) & (np.abs(xx - cx) <= 8.6 - (yy - 19) * .42)
        coals(c, bowl, f)
        for x in (8, 12, 16, 20, 24):
            c.line(x, 19, cx + round((x - cx) * .56), 28, C('blackiron', 3 if x < 14 else 1))
        for y, half in ((19, 9), (24, 6), (28, 5)):
            c.rect(cx - half, y, cx + half, y, C('blackiron', 4 if y < 28 else 2)); c.rect(cx + 1, y, cx + half, y, C('blackiron', 2))
        c.rect(cx + 3, 24, cx + 4, 24, C('rust', 3)); c.rect(cx - 6, 19, cx - 5, 19, C('rust', 4))
        ink(c)
        cels.append(c)
    return stand(cels, 16.5, [1, 1], soil='yard', flame=[16, 14])


CAN = ['.jjjj..', 'j....j.', 'JIJJji.', 'IJJjii.', 'IJJjii.', 'JJJjii.', '.Jjji..']


def campfire(out=False):
    """Somebody has just gone, or is just coming back: the can is still on its stone."""
    cels = []
    for f in range(1 if out else 6):
        c, yy, xx = canvas(44, 42)
        g = 36
        c.fill(ellipse(42, 44, 18, g - 3.5, 12, 4.6), 'soot', 1)
        for k, (x, w, h) in enumerate(((7, 6, 4), (13, 5, 3), (19, 7, 4), (25, 5, 4))):
            lay(c, rock, x, g - 5, w, h, k + 5)
        def logs(n):
            for x0, y0, x1, y1 in ((8, g - 3, 23, g - 8), (28, g - 3, 13, g - 8), (17, g - 1, 19, g - 9)):
                m = rod(n, [(x0, y0), (x1, y1)], 1.3, 'cocoa', 2 if out else 3)
                n.fill(m & (np.hypot(xx - 18, (yy - g + 6) * 1.5) < 6), 'char', np.where(move(m, 0, 1), 0, 2 if out else 1))
        lay(c, logs)
        if out:
            c.map(13, g - 6, ['..aa..a....', '.aAAaaaAa..', 'aAaaAAaaaaa'], {'a': C('ash', 3), 'A': C('ash', 4)})
        else:
            fire(c, 18, g - 4, 9, 20, f)
        for k, (x, y, w, h) in enumerate(((3, g - 2, 7, 5), (9, g, 8, 5), (18, g + 1, 6, 4), (24, g, 7, 5))):
            lay(c, rock, x, y, w, h, k + 21)
        lay(c, rock, 29, g - 1, 10, 4, 33)
        lay(c, lambda n: n.map(31, g - 11, CAN, key(blackiron='.ijJI')))
        c.c[g + 1:] = -1
        ink(c)
        cels.append(c)
    return stand(cels if not out else cels[0], 18.5, [1, 1], soil='yard', **({} if out else {'flame': [18, g - 11]}))


# ------------------------------------------------------------------ the mine

def bricks(c, m, seed, ramp='rust', base=3):
    """Courses of 3, most of the joints asleep; soot has had some."""
    yy, xx = M.grid_of(c)
    g, n = rng(seed), noise(c.h, c.w, 9, seed + 1, 7)
    age = g.choice([0, 0, 0, 1, -1], (c.h, 40))
    row = yy // 3
    col = (xx + (row % 2) * 4) // 8
    c.fill(m, ramp, base + age[row, col])
    joint = (yy % 3 == 2) | ((xx + (row % 2) * 4) % 8 == 7)
    c.shade(m & joint & (n > .38), -1); c.shade(m & (yy % 3 == 0) & ~joint & (n > .62), 1)


def bellows(c, x, y):
    """Two boards hinged at an iron nose, ox leather between them."""
    yy, xx = M.grid_of(c)
    skin = poly(c.h, c.w, [(x + 2, y), (x + 17, y - 8), (x + 18, y + 4), (x + 2, y + 2)])
    a = np.degrees(np.arctan2(yy - y - .5, xx - x + 2))
    k = (a + 27) / 13 % 1                                     # three folds, open towards the handle
    c.fill(skin, 'hide', tidy(np.select([k < .34, k < .7], [4, 2], 0), skin))
    for x0, y0, x1, y1, t in ((x + 1, y - 1, x + 19, y - 10, 5), (x + 1, y + 2, x + 18, y + 5, 3)):
        c.line(x0, y0, x1, y1, C(GREY, t)); c.line(x0, y0 + 1, x1, y1 + 1, C(GREY, t - 2)); c.line(x0, y0 + 2, x1, y1 + 2, C(GREY, 0))
    c.rect(x - 5, y, x + 2, y + 1, C('blackiron', 3)); c.rect(x - 5, y + 1, x + 2, y + 1, C('blackiron', 1)); c.rect(x + 1, y - 2, x + 3, y + 3, C('blackiron', 2)); c.rect(x + 1, y - 2, x + 1, y + 3, C('blackiron', 4))


def forge_stack():
    """Blackiron's furnace, a hill of stone with a fire in it. It has not been cold since his grandfather lit it."""
    cels = []
    for f in range(4):
        c, yy, xx = canvas(60, 100)
        g, cx, sx, ax = 93, 20, 19, 18                        # the ground; the middles of the hill, of its stack, of its hearth
        half = 6.6 + np.clip(yy - 14, 0, 60) * .04
        up = (yy >= 14) & (yy < 60) & (np.abs(xx - sx) <= half)
        bricks(c, up, 3, base=3)
        c.shade(up & (xx < sx - half + 2), 1); c.shade(up & (xx > sx + half - 4), -1); c.shade(up & (xx > sx + half - 1.6), -1)
        soot = noise(100, 60, 5, 8, 11)
        c.shade(up & (yy < 32 + soot * 18), -1); c.shade(up & (yy < 18 + soot * 10), -1)
        for y, h_, t in ((9, 9, 3), (12, 8, 2)):              # its crown, two courses proud, a corner gone
            c.rect(sx - h_, y, sx + h_, y + 2, C('basalt', t)); c.rect(sx - h_, y, sx + h_ - 3, y, C('basalt', t + 1)); c.rect(sx - h_, y + 2, sx + h_, y + 2, C('basalt', 0)); c.rect(sx + h_ - 2, y, sx + h_, y + 1, C('basalt', t - 1))
        for x in (sx - 4, sx + 3):
            c.rect(x, 9, x, 10, C('basalt', 1))
        c.c[9:11, sx + 7:sx + 10] = -1; c.c[9, sx + 5:sx + 7] = -1
        c.rect(sx - 6, 8, sx + 4, 8, C('soot', 0))
        for y in (29, 45):
            iron(c, (np.abs(xx - sx) <= half + 1) & (yy >= y) & (yy < y + 2), y, 2, .55)
        for x0, y0, x1, y1 in ((22, 33, 20, 36), (20, 36, 22, 39), (22, 39, 21, 43)):  # cracked by a hard winter, and cramped
            c.line(x0, y0, x1, y1, C('rust', 0))
        for x, y in ((18, 35), (19, 40)):
            c.rect(x, y, x + 5, y, C('blackiron', 4)); c.dot(x, y + 1, C('blackiron', 2)); c.dot(x + 5, y + 1, C('blackiron', 2))
        body = (yy >= 58) & (yy <= g) & (np.abs(xx - cx) <= 12.6 + (yy - 58) * .06)
        q = Cel(c.w, c.h)
        stones(q, cx - 16, 58, cx + 16, g, 21, (6, 7, 6, 7, 6, 6), 3, within=body)
        recode(q, 'stone', 'basalt'); recode(q, 'moss', 'soot')
        q.shade(body & (xx < cx - 10), 1); q.shade(body & (xx > cx + 7), -1); q.shade(body & (np.hypot((xx - ax) / 10, (yy - 71) / 9) < 1) & (yy < 74), -1)
        roof = poly(c.h, c.w, [(sx - 9, 53), (sx + 9, 53), (cx + 13, 59), (cx - 13, 59)])  # slabs shed the rain where the stack goes in
        q.fill(roof, 'basalt', np.where(xx < cx - 4, 4, np.where(xx < cx + 7, 3, 2))); q.shade(roof & ((xx - (yy - 53) * np.sign(xx - sx)) % 8 == 0), -1); q.shade(roof & ~move(roof, 0, -1), -2)
        ink(q); c.put(q, 0, 0)
        iron(c, body & (yy >= 65) & (yy < 67), 8, 2, .5)
        for x in (cx - 11, cx - 3, cx + 5, cx + 11):
            c.dot(x, 65, C('blackiron', 4))
        ring = Cel(c.w, c.h)
        hole = voussoirs(ring, ax, 7, g - 19, g - 12, g - 3, 4, 31, 3)
        recode(ring, 'stone', 'rust'); c.put(ring, 0, 0)
        c.fill(hole, 'ember', np.where(xx > ax + 4, 1, 0)); c.glow = np.where(hole, C('ember', 0) + np.where(xx > ax + 4, 3, 1), c.glow)
        bed = hole & (yy > g - 9 + np.round(np.abs(xx - ax) * .25))
        q = Cel(c.w, c.h); fire(q, ax, g - 6, 7, 11, f, 4)
        lit = hole & (q.glow >= 0)
        c.c, c.glow = np.where(lit, q.c, c.c), np.where(lit, q.glow, c.glow)
        coals(c, bed, f)
        plank(c, ax - 11, g - 3, ax + 11, g - 1, 3, 'basalt'); c.rect(ax + 5, g - 3, ax + 11, g - 2, C('basalt', 2))
        c.map(ax - 4, g - 4, ['...aa.....', '.aAAAaab..', 'aAAAaaaabb'], {'a': C('ash', 3), 'A': C('ash', 4), 'b': C('ash', 2)})
        def beside(n):
            for x in (42, 53):
                post(n, x, g - 8, g, (3, 1), GREY)
            bellows(n, 38, g - 12)
        lay(c, beside)
        ink(c)
        cels.append(c)
    return stand(cels, 27, [3, 2], soil='slag', flame=[18, g - 10], smoke=[18, 8])


def slag():
    """What the furnace did not want: glass, black as beetles, warm for a week."""
    c, yy, xx = canvas(44, 32)
    g = 26
    for k, (x, y, w, h) in enumerate(((12, 20, 9, 6), (19, 21, 11, 9), (6, g - 1, 11, 7), (26, g - 1, 11, 7), (15, g, 13, 7), (3, g, 5, 3), (35, g, 5, 3))):
        lay(c, rock, x, y, w, h, k * 3 + 2, 'blackiron' if k % 3 else 'soot', 2.4)
    for pts in (((18, 22), (20, 23), (21, 25)), ((29, 21), (30, 23)), ((24, 15), (25, 17), (24, 18))):
        for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
            c.line(x0, y0, x1, y1, C('ember', 4)); c.glow = np.where(c.c == C('ember', 4), C('flame', 1), c.glow)
    for x, y, n in ((8, 21, 3), (31, 20, 2), (22, 14, 2)):
        c.rect(x, y, x + n - 1, y, C('rust', 3))
    return stand(c, 21, [1, 1], soil='slag')


def tub(full):
    """A cart of the mine: riveted, dented, rusted where the wet ore lies. Empty, somebody has left his pick in it."""
    c, yy, xx = canvas(46, 50)
    g, cx = 42, 21
    for x in (13, 28):                                        # flanged wheels, half under it
        wheel, hub = ellipse(c.h, c.w, x + .5, g - 5, 5.7, 5.7), ellipse(c.h, c.w, x + .5, g - 5, 3.4, 3.4)
        iron(c, wheel, x, 3, .66); c.fill(hub, 'blackiron', 0)
        for a in (20, 80, 140):
            dx, dy = 3 * np.cos(np.radians(a)), 3 * np.sin(np.radians(a))
            c.line(round(x + .5 - dx), round(g - 5 - dy), round(x + .5 + dx), round(g - 5 + dy), C('blackiron', 2))
        c.rect(x, g - 6, x + 1, g - 5, C('blackiron', 4)); c.dot(x + 1, g - 5, C('blackiron', 1))
    ink(c)
    if full:
        for k, (x, y, w, h) in enumerate(((9, 16, 10, 7), (22, 16, 11, 7), (14, 14, 12, 9), (7, 18, 8, 5), (27, 18, 8, 5), (17, 19, 10, 7))):
            lay(c, rock, x, y, w, h, k * 5 + 1, 'basalt' if k % 2 else 'keep')
        for x, y, n in ((18, 9, 3), (20, 10, 2), (29, 12, 3), (12, 13, 2), (22, 16, 3)):  # a vein of it
            c.rect(x, y, x + n - 1, y, C('gilt', 3)); c.rect(x, y + 1, x + n, y + 1, C('gilt', 1))
    else:
        c.rect(7, 13, 35, 17, C('blackiron', 0)); c.rect(7, 12, 35, 12, C('blackiron', 3)); c.rect(9, 13, 34, 13, C('rust', 1))
        lay(c, lambda n: rod(n, [(20, 18), (30, 4)], 1, T, 3))
        lay(c, lambda n: iron(n, rod(n, [(23, 3), (29, 3), (34, 7), (35, 9)], 1.1), 3, 3, .7))
    q = Cel(c.w, c.h)
    side = np.clip((yy - 17) / 13, 0, 1)
    m = (yy >= 17) & (yy <= 30) & (np.abs(xx - cx) <= 14.5 - side * 3.6)
    iron(q, m, 17, 2, .6, (xx < cx - 8) * 1 - (xx > cx + 7) * 1)
    dent = poly(c.h, c.w, [(17, 21), (23, 20), (25, 24), (19, 26)])
    q.shade(dent & m, -1); q.shade(dent & ~move(dent, -1, -1), 2)
    for x in (11, 30):                                        # its straps
        q.rect(x, 18, x + 1, 30, C('blackiron', 3)); q.rect(x + 1, 18, x + 1, 30, C('blackiron', 0)); q.dot(x, 21, C('rust', 4)); q.dot(x, 27, C('rust', 4))
    for x in (15, 20, 25):
        q.dot(x, 19, C('blackiron', 4)); q.rect(x, 20, x, 21 + x % 3, C('rust', 2))
    q.rect(cx - 16, 16, cx + 16, 17, C('blackiron', 3)); q.rect(cx - 16, 16, cx + 5, 16, C('blackiron', 4)); q.rect(cx - 16, 17, cx + 16, 17, C('blackiron', 1)); q.rect(cx - 9, 16, cx - 6, 16, C('rust', 4)); q.rect(cx + 8, 16, cx + 10, 16, C('rust', 3))
    q.rect(cx - 12, 31, cx + 12, 33, C('cocoa', 2)); q.rect(cx - 12, 31, cx + 12, 31, C('cocoa', 3)); q.rect(cx - 12, 33, cx + 12, 33, C('cocoa', 0))
    ink(q); c.put(q, 0, 0)
    return stand(c, cx + .5, [1, 1], soil='slag')


# ------------------------------------------------------------------ the fort

TOWER = ['ww.ww.ww', 'wwwwwwww', '.wwwwww.', '.wwwwww.', '.ww..ww.', '.ww..ww.', '.wwwwww.', 'wwwwwwww']


def banner(ramp, t, worn=False):
    """The garrison's tower, on a pole in a heap of stones. The grey one has been up for longer than anyone here."""
    c, yy, xx = canvas(36, 64)
    g, cx = 58, 16
    post(c, cx - 1, 9, g, (4, 3, 1), 'cocoa')
    iron(c, poly(c.h, c.w, [(cx, 2), (cx + 2, 6), (cx, 10), (cx - 2, 6)]), 3, 3, .8)
    foot = np.where(np.abs(xx - cx) < 9, 50 - np.clip(6 - np.abs(np.abs(xx - cx) - 8.5) * .9, 0, 6), 50) + 0
    foot = 50 - np.round(5 * (1 - np.abs(xx - cx) / 9))       # two tails
    if worn:
        foot = foot - np.array([0, 3, 1, 5, 9, 4, 0, 2, 1, 0, 0, 4, 7, 3, 1, 0, 2, 6, 3])[np.clip(xx - cx + 9, 0, 18)]
    cloth = (np.abs(xx - cx) <= 9) & (yy >= 14) & (yy <= foot)
    if worn:
        cloth &= ~poly(c.h, c.w, [(25, 27), (21, 29), (25, 33)]) & ~ellipse(c.h, c.w, 11, 38, 1.4, 2)
    u, v = (xx - cx + 9) / 18, np.clip((yy - 14) / 36, 0, 1)
    edges = ((0, 0), (.2, .13), (.34, .36), (.5, .6), (.72, .78), (.86, 1), (1, 1.2))
    hang(c, cloth, u, v, edges, ramp, t)
    fall = c.c.copy()
    hem = cloth & ((np.abs(xx - cx) == 8) | (yy == 16))
    c.fill(hem, 'hide', np.clip(3 + fall % 8 - t, 1, 5))
    tower = Cel(c.w, c.h); tower.map(cx - 4, 24, TOWER, {'w': C('ivory', 3)})
    c.fill(tower.a & cloth & ~((xx + yy * 3) % 23 == 0) if worn else tower.a, 'ivory', np.clip((2 if worn else 3) + fall % 8 - t, 1, 4))
    c.shade(cloth & (yy < 16), -1)
    if worn:
        patch(c, cx + 1, 38, 6, 5, 'ash', 3, .2)
    for x in (cx - 8, cx - 4, cx + 3, cx + 7):                # tied to its yard
        c.rect(x, 11, x, 14, C(HEMP, 4))
    lay(c, lambda n: (plank(n, cx - 11, 11, cx + 11, 12, 3, 'cocoa'), n.rect(cx - 1, 10, cx + 1, 13, C(HEMP, 4)), n.rect(cx - 1, 12, cx + 1, 12, C(HEMP, 2))))
    for x, y in slack(cx - 10, 10, cx - 1, 6) + slack(cx + 1, 6, cx + 10, 10):
        if c.c[y, x] < 0:
            c.dot(x, y, C(HEMP, 3))
    for k, (x, y, w, h) in enumerate(((cx - 8, g, 8, 5), (cx + 1, g, 8, 6), (cx - 3, g + 1, 7, 5))):
        lay(c, rock, x, y, w, h, k + 40, 'keep')
    c.c[g + 1:] = -1
    ink(c)
    return stand(c, cx + .5, [1, 1], soil='yard', sway=[[cx - 9, 15, 19, 34]])


def ballista():
    """Aimed at the pass, and quiet for so long that its rope is newer than its crew."""
    c, yy, xx = canvas(66, 60)
    g, cx = 53, 32
    def legs(n):
        for s in (-1, 1):
            rod(n, [(cx + s * 3, 30), (cx + s * 15, g - 3)], 1.6, 'cocoa', 3 if s < 0 else 2)
        plank(n, cx - 9, 42, cx + 9, 44, 2, 'cocoa')
    lay(c, legs)
    lay(c, lambda n: (plank(n, cx - 18, g - 3, cx + 18, g, 3, 'cocoa'), n.shade(n.a & (xx > cx + 8), -1), n.rect(cx - 12, g - 2, cx - 5, g - 2, C('cocoa', 2)), n.rect(cx + 2, g - 1, cx + 7, g - 1, C('cocoa', 1))))
    lay(c, lambda n: post(n, cx - 2, 26, g, (4, 3, 3, 2, 1), 'cocoa'))
    for s in (-1, 1):                                         # its arms, drawn back, and the string between their tips
        lay(c, lambda n: (rod(n, [(cx + s * 9, 18), (cx + s * 18, 21), (cx + s * 26, 28)], 1.7, 'cocoa', 3), iron(n, n.a & (np.abs(xx - cx) > 24), 5, 3, .7)))
        lay(c, lambda n: rope(n, slack(cx + s * 26, 29, cx + (s > 0), 39), 1, 5))
    def frame(n):
        for x0 in (cx - 12, cx + 7):                          # two skeins of twisted rope in an oak box: all its strength
            n.rect(x0, 13, x0 + 5, 24, C(HEMP, 3))
            for i, t in enumerate((5, 3, 4, 2, 3, 1)):
                n.rect(x0 + i, 13, x0 + i, 24, C(HEMP, t))
            n.rect(x0, 18, x0 + 5, 19, C('cocoa', 2)); n.rect(x0, 18, x0 + 5, 18, C('cocoa', 4))
        for y in (10, 24):
            plank(n, cx - 15, y, cx + 15, y + 3, 3, 'cocoa'); n.rect(cx + 6, y, cx + 15, y + 2, C('cocoa', 2)); n.rect(cx - 13, y + 1, cx - 6, y + 1, C('cocoa', 2))
        for x in (cx - 15, cx - 5, cx + 4, cx + 14):
            post(n, x, 10, 27, (3, 1), 'cocoa')
        for x in (cx - 15, cx - 5, cx + 4, cx + 14):          # iron at every joint
            for y in (10, 25):
                n.rect(x - 1, y, x + 2, y + 2, C('blackiron', 2)); n.rect(x - 1, y, x + 1, y, C('blackiron', 4)); n.dot(x + 1, y + 1, C('rust', 3))
    lay(c, frame)
    def trough(n):
        for i, t in enumerate((4, 3, 0, 2, 1)):
            n.rect(cx - 2 + i, 8, cx - 2 + i, 45, C(GREY, t))
        n.rect(cx, 9, cx, 38, C('hide', 5)); n.rect(cx, 24, cx, 38, C('hide', 4))
        n.map(cx - 2, 1, ['..b..', '.ab..', '.abb.', '.abb.', 'aabbc', 'aabbc', '.abc.', '.abc.'], key(silver='.cba'))
        n.map(cx - 1, 33, ['f.F', 'f.F', 'f.F', 'f.F'], {'f': C('ash', 4), 'F': C('ash', 2)})
    lay(c, trough)
    lay(c, lambda n: (plank(n, cx - 7, 44, cx + 7, 47, 3, 'cocoa'), [n.rect(x, 44, x, 47, C(HEMP, 4 if x % 2 else 2)) for x in range(cx - 4, cx + 5)], n.line(cx - 8, 45, cx - 11, 49, C('blackiron', 3)), n.line(cx + 8, 45, cx + 11, 41, C('blackiron', 3))))
    for k, (x, w, h) in enumerate(((cx - 24, 9, 6), (cx + 15, 10, 7))):
        lay(c, rock, x, g + 1, w, h, k + 60, 'keep')
    c.c[g + 1:] = -1
    ink(c)
    return stand(c, cx + .5, [2, 1], soil='yard')


def tent_mess():
    """Open all night: soup. The canvas was white when the oldest of them enlisted."""
    c, yy, xx = canvas(92, 80)
    g, cx = 72, 45.5
    q = 'silt'
    # inside: the fire, the pot on its chain, and the bowls waiting on a plank
    room = (xx >= 26) & (xx <= 65) & (yy >= 38) & (yy <= g)
    c.fill(room, 'ink', 0)
    far = np.hypot((xx - 46) / 21, (yy - 62) / 19) + (noise(80, 92, 7, 41) - .5) * .36
    for r, day, night in ((9, None, C('cocoa', 0)), (1, 0, C('cocoa', 1)), (.72, 1, C('cocoa', 2)), (.4, 2, C('cocoa', 3))):
        warm = room & (far < r)
        if day is not None:
            c.fill(warm, 'cocoa', day)
        c.glow = np.where(warm, night, c.glow)
    c.rect(46, 38, 46, 50, C('blackiron', 2))
    pot = ellipse(80, 92, 46, 57, 8, 6.4) & (yy > 51)
    iron(c, pot, 5, 2, .7, round_(xx, 46, 8)); c.rect(37, 51, 55, 52, C('blackiron', 3)); c.rect(37, 51, 46, 51, C('blackiron', 4)); c.rect(39, 51, 53, 51, C('hide', 3))
    c.line(53, 51, 58, 44, C(GREY, 5)); c.line(54, 51, 59, 44, C(GREY, 2))
    c.map(38, 65, ['...a.....a....', '..ab..a..ba...', '.abc.aba.cba..', '.bccabcbabccb.', 'bcdccbcdcccdcb', 'DDDDDDDDDDDDDD'], {'a': (C('flame', 0), C('flame', 1)), 'b': (C('flame', 1), C('flame', 2)), 'c': (C('flame', 2), C('flame', 3)), 'd': (C('flame', 3), C('flame', 4)), 'D': (C('ember', 2), C('ember', 5))})
    plank(c, 57, 61, 65, 63, 3, GREY); c.rect(63, 64, 64, g, C(GREY, 1))
    for y in (59, 57):
        c.map(58, y, ['aaab', '.ab.'], {'a': C('hide', 4), 'b': C('hide', 2)})
    # its two curtains, tied back
    for s in (-1, 1):
        v = np.clip((yy - 36) / (g - 36), 0, 1)
        pull = np.where(v < .45, 10 * np.sin(np.clip(v / .45, 0, 1) * np.pi / 2) ** 1.6, 10 - 7 * np.clip((v - .45) / .55, 0, 1) ** .8)
        out_, in_ = 9 - v * 2, 29 - pull
        x = xx if s < 0 else 91 - xx
        m = (x >= out_) & (x <= in_) & (yy >= 36) & (yy <= g)
        u = np.clip((x - out_) / np.maximum(1, in_ - out_), 0, 1)
        u = u if s < 0 else 1 - u
        hang(c, m, u, v, ((0, 0), (.22, .2), (.4, .46), (.62, .64), (.82, .84), (1, 1.02)), q, 4 if s < 0 else 3)
        c.shade(m & (v < .12), -1); c.fill(m & (yy > g - 4 + (noise(80, 92, 5, 3, 90)[0] * 3).astype(int)[None, :]), 'soil', np.where(u < .5, 3, 2))
        y = 36 + int(.45 * (g - 36))
        tie = m & (yy >= y - 1) & (yy <= y + 1)
        c.fill(tie, HEMP, np.where(yy == y - 1, 5, np.where(yy == y, 3, 1)))
    # the cloth over it all: it hangs from its ridge, sags between its poles, and has been sooted and sewn
    top, eave = 11 + 1.6 * np.sin(np.clip((xx - 24) / 43, 0, 1) * np.pi), 37 + 1.7 * np.abs(np.sin((xx - 4) / 28 * np.pi))
    v = np.clip((yy - top) / (eave - top), 0, 1)
    left, right = 24 - 20 * v ** 1.15, 67 + 20 * v ** 1.15
    roof = (yy >= top) & (yy <= eave) & (xx >= left) & (xx <= right)
    u = np.clip((xx - left) / (right - left), 0, 1)
    t = 4 + ((u > .06) & (u < .3) & (v > .1) & (v < .62)) - (u > .66) - (u > .93) - (v > .86)
    for x, pulls in ((24, ((112, 24), (76, 20))), (45.5, ((112, 15), (68, 17))), (67, ((104, 18), (70, 25)))):
        t = creased(t, c, x, 11, pulls)
    c.fill(roof, q, tidy(np.clip(t, 2, 5), roof, 2))
    for k in (.17, .34, .5, .66, .83):
        c.shade(roof & (np.abs(u - k) * (right - left) < .5), -1)
    c.shade(roof & (np.hypot((xx - 48) / 13, (yy - 11) / 8) < .6 + noise(80, 92, 5, 12) * .7), -1)
    patch(c, 27, 24, 8, 6, 'ash', 4, -.25)
    hem = (yy > eave) & (yy <= eave + 5 - (noise(80, 92, 4, 6, 90)[0] * 2).astype(int)[None, :]) & (xx >= 4) & (xx <= 87)
    fold = np.sin(xx / 2.6 + np.sin(xx / 7.))
    c.fill(hem, q, 3 + (fold > .5) - (fold < -.5) - (xx > 58)); c.fill(hem & (yy > eave + 1) & (yy <= eave + 3), 'slate', np.where((xx > 58) | (fold < -.7), 1, 2))
    c.shade(roof & (yy > eave - 1), -1)
    lay(c, lambda n: (plank(n, 18, 9, 73, 11, 3, 'cocoa'), n.rect(21, 7, 23, 12, C(HEMP, 4)), n.rect(23, 7, 23, 12, C(HEMP, 2)), n.rect(68, 7, 70, 12, C(HEMP, 3)), n.rect(70, 7, 70, 12, C(HEMP, 1))))
    ink(c)
    for x0, x1 in ((5, 2), (86, 89)):                         # its guys, and the pegs that hold them
        for i, (x, y) in enumerate(slack(x0, 41, x1, g - 3)):
            c.dot(x, y, C(HEMP, 4 if i % 3 else 2))
        c.rect(x1 - 1, g - 4, x1, g - 1, C(GREY, 3)); c.rect(x1, g - 4, x1, g - 1, C(GREY, 1))
    return stand(c, 46, [3, 2], ('door', 28, 44, 63, g), soil='yard', flame=[46, 66], sway=[[10, 40, 15, 30], [66, 40, 15, 30]])


def mined():
    """The mine's own things, above ground as below: its winch and its heap, their rope older and their stones no longer jewels."""
    out = dict(ore_cart=tub(False), ore_cart_full=tub(True))
    for n, (c, about) in dict(ore_heap=below.ore_heap(), winch=below.winch()).items():
        for old, new in (('thatch', HEMP if n == 'winch' else 'gilt'), ('blue', 'slate'), ('pit', 'timber'), ('crown', 'gilt')):
            recode(c, old, new)
        big_ = Cel(c.w + 8, c.h + 2); big_.put(c, 4, 1)
        out[n] = stand(big_, about['foot'][0] + 4, about['cells'], soil='slag')
    out.update({'rail_%d' % m: (below.rails(m)[0], dict(foot=[9, 17], cells=[1, 1], flat=True)) for m in range(16)})
    return out
