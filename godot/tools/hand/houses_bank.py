"""Mirelle's bank, 9 x 4 (Town.BANK), on the town's square: `python houses_bank.py` packs it as `houses_bank`. Built with masonry.py."""
from houses_hubs import *
from houses_quarter import glazed, lights, pots

STONE, WHITE = 'moult', 'plaster'  # the cut stone of it, and where the day falls on an edge
AWAKE = '''
........b..b..
........ab.ab.
.......aaaaab.
.......aaaakab
.......aaaaabb
........aaabb.
.......aaabb..
......haaabb..
.....haaaabb..
....haaaaabb..
...haaaaaabb..
...haabbaabb..
..haaaabaabb..
..haaaabbabb..
b.aaaaabbabb..
bbaaaaabbabbb.
.ccbbbbbbgGgg.'''.split()
ASLEEP = '''
..b..b........
..ab.ab..hha..
.haaaab.haaab.
.akaakbhaaaabb
.aaaaabaaaaabb
..aabbbaaaabbb
.aaabbbbbbbbbb
.gGgbbccccccc.'''.split()
BRONZE = {'h': C('oldcopper', 5), 'a': C('oldcopper', 3), 'b': C('oldcopper', 2), 'c': C('oldcopper', 1), 'k': C('oldcopper', 0), 'g': C('gilt', 2), 'G': C('gilt', 4)}
COIN = '''
...aaaaa...
..aYYYYYb..
.aYYYYYYYb.
aYYWWzzYYYb
aYYWzzzyYYb
aYYWzzzyYYb
aYYWzzzyYyb
.aYYYYYyyb.
..aYyyyyb..
...bbbbb...'''.split()


def dressed(c, m, seed, base=4, course=8, wide=15):
    """Dressed stone wherever `m` is: level courses, tight joints, hardly two tones."""
    yy, xx = grid_of(c)
    k = (c.h - yy) // course
    u = xx + (k % 2) * (wide // 2) + 3
    block = (u // wide) * 7 + k * 13
    t = base + np.where((block * 31 + seed) % 7 == 0, -1, 0)
    t = np.where(((c.h - yy) % course == 0) | (u % wide == 0), base - 1, t)
    c.fill(m, STONE, t)
    c.shade(m & ((c.h - yy) % course == course - 1) & (u % wide != 0) & ((block * 17 + seed) % 5 < 2), 1)


def slab(c, x0, x1, y, deep=2, lit=None):
    """A ledge: the day on its edge (as far as `lit`), its own shade under it."""
    c.rect(x0, y, x1, y + deep - 1, C(STONE, 4)); c.rect(x0, y, x1, y, C(STONE, 5)); c.rect(x0, y, x1 if lit is None else lit, y, C(WHITE, 5))
    c.rect(x0, y + deep, x1, y + deep, C(STONE, 2)); c.up(x0, x1, y)


def column(c, x, top, foot):
    """One of the four, seven wide: its foot, a shaft of three drums, a scroll of gilt either side under its slab."""
    for i, t in enumerate((4, 5, 5, 4, 4, 3, 2)):
        c.rect(x + i, top + 4, x + i, foot - 4, C(STONE, t))
    c.rect(x + 1, top + 5, x + 1, foot - 5, C(WHITE, 5)); c.rect(x + 2, top + 5, x + 2, foot - 5, C(WHITE, 4))
    for r in range(foot - 15, top + 8, -12):
        c.rect(x + 2, r, x + 5, r, C(STONE, 3))
    for r, out in ((foot - 3, 1), (foot - 1, 2)):
        c.rect(x - out, r, x + 6 + out, r + 1, C(STONE, 4)); c.rect(x - out, r, x + 5 + out, r, C(STONE, 5)); c.rect(x + 5 + out, r, x + 6 + out, r + 1, C(STONE, 2))
    c.rect(x - 2, top, x + 8, top + 1, C(STONE, 5)); c.rect(x + 7, top, x + 8, top + 1, C(STONE, 3)); c.rect(x - 1, top + 2, x + 7, top + 3, C(STONE, 4)); c.rect(x + 5, top + 2, x + 7, top + 3, C(STONE, 2))
    c.rect(x - 1, top + 4, x + 7, top + 4, C(STONE, 2))
    c.map(x - 2, top + 2, ['gg.', 'hg.'], {'g': C('gilt', 3), 'h': C('gilt', 1)}); c.map(x + 6, top + 2, ['.gg', '.hg'], {'g': C('gilt', 2), 'h': C('gilt', 1)})


def barred(c, cx, foot, half=5, tall=18):
    """A round-headed window down at the height of an arm: iron across it, a gilt point on every bar."""
    yy, xx = grid_of(c)
    dx, spring = np.abs(xx - cx + .5), foot - tall + half
    m = (dx < half) & (yy <= foot) & (yy > spring) | (np.hypot(dx, yy - spring - .5) < half) & (yy <= spring)
    rim = grow(grow(grow(m))) & (yy <= foot)
    c.fill(rim, STONE, np.where(xx < cx + half - 1, 5 - (xx >= cx), 3))
    c.rect(cx - 2, foot - tall - 3, cx + 1, foot - tall + 1, C(STONE, 5)); c.rect(cx + 1, foot - tall - 3, cx + 1, foot - tall + 1, C(STONE, 3)); c.rect(cx - 2, foot - tall - 3, cx + 1, foot - tall - 3, C(WHITE, 5))
    c.fill(grow(m) & ~m & (yy <= foot), 'ink', 0)
    k = (xx - cx + yy) % 9
    c.fill(m, 'blue', np.select([k == 3, (k == 2) | (k == 4), k == 5], [3, 2, 1], 0))
    c.glow = np.where(m, np.where(k == 3, C('flame', 4), C('flame', 3)), c.glow)
    for x in range(cx - half + 1, cx + half, 3):
        a, b = np.flatnonzero(m[:, x])[[0, -1]]
        c.rect(x, a + 3, x, b, C('iron', 2)); c.dot(x, a + 2, C('gilt', 3)); c.dot(x, a + 1, C('gilt', 4)); c.glow[a + 1:b + 1, x] = -1
    r = foot - tall // 2 + 2
    c.rect(cx - half, r, cx + half - 1, r, C('iron', 3)); c.glow[r, cx - half:cx + half] = -1
    slab(c, cx - half - 3, cx + half + 2, foot + 1, 1)


def sash(c, x, y, w, h, seed, rail=False):
    """A tall window in white bars, a slab over it; `rail`: a balcony of iron, a gilt flower in the middle of it."""
    c.rect(x - 3, y - 2, x + w + 2, y + h, C(STONE, 5)); c.rect(x + w + 1, y - 2, x + w + 2, y + h, C(STONE, 3)); c.rect(x - 3, y - 2, x - 3, y + h, C(WHITE, 5))
    lights(c, x, y, w, h, STONE, 4, pane=(w - 1) // 2, seed=seed, sill=False, lead=(WHITE, 4))
    c.rect(x - 1, y - 1, x + w, y - 1, INK); c.rect(x - 1, y - 1, x - 1, y + h, C(STONE, 1))
    slab(c, x - 5, x + w + 4, y - 5)
    if rail:
        b = y + h
        slab(c, x - 5, x + w + 4, b + 1, 1)
        for i in range(x - 4, x + w + 4, 2):
            c.rect(i, b - 4, i, b, C('iron', 0))
        c.rect(x - 5, b - 5, x + w + 4, b - 5, C('iron', 1)); c.rect(x - 5, b - 5, x + w // 2, b - 5, C('iron', 3))
        c.map(x + w // 2 - 1, b - 4, ['.g.', 'gGg', '.g.'], {'g': C('gilt', 2), 'G': C('gilt', 4)})


def great_roof(c, x0, x1, top, foot, hip):
    """Small slates of two blues, a hip at either end, under a crest of gilt iron; a round window in each half, a stack at each end."""
    yy, xx = grid_of(c)
    cx, f = (x0 + x1 + 1) // 2, np.clip((yy - top) / (foot - top), 0, 1)
    draw = hip * (1 - f) ** .8
    m = (yy >= top) & (yy <= foot) & (xx >= x0 + draw) & (xx <= x1 - draw)
    sky = .7 * np.exp(-((xx + yy * .8 - 92) / 15.) ** 2) + .5 * np.exp(-((xx + yy * .8 - 196) / 12.) ** 2)
    light = 1.7 - (xx - cx) / 76 * .5 - f * .5 + sky + (noise(c.h, c.w, 24, 91, 12) - .5) * .5 - (xx > x1 - draw - 9) * .8
    glazed(c, m, 92, light, lambda a, b: (np.where(((a - 2) % 8 == 0) | ((b - 2) % 8 == 0), 'slate', 'woad'), np.where(((a - 2) % 8 == 0) | ((b - 2) % 8 == 0), .5, 0)))
    c.shade(m & (yy > foot - 2), -1); c.shade(m & (xx < x0 + draw + 2), 1)
    a, b = x0 + hip, x1 - hip
    c.rect(a - 1, top - 1, b + 1, top - 1, C('gilt', 3)); c.rect(cx, top - 1, b + 1, top - 1, C('gilt', 2)); c.rect(a - 1, top, b + 1, top, C('gilt', 1))
    for x in range(a + 1, b, 6):
        c.map(x - 1, top - 4, ['.a.', 'aab', '.b.'], {'a': C('gilt', 3 - (x > cx + 30)), 'b': C('gilt', 1)})
    for x in (x0 + 18, x1 - 27):
        m = (xx >= x) & (xx <= x + 9) & (yy >= top - 10) & (yy <= top + 9)
        dressed(c, m, 97, 4, 5, 9); c.shade(m & (xx > x + 7), -1)
        slab(c, x - 1, x + 10, top - 12); pots(c, x, top - 13, 2)
    for x in (cx - 56, cx + 56):
        r, high = np.hypot(xx - x + .5, yy - top - 11), xx + yy < x + top + 11
        c.fill(r < 6.3, STONE, np.where(high, 5, 3)); c.fill(r < 4.6, 'gilt', np.where(high, 3, 1)); c.fill(r < 3.4, 'blue', np.where((xx - x + yy) % 5 == 1, 3, 1))
        c.glow = np.where(r < 3.4, C('flame', 3), c.glow)
        c.rect(x - 1, top + 8, x - 1, top + 14, C('gilt', 2)); c.rect(x - 4, top + 11, x + 3, top + 11, C('gilt', 2)); c.glow[top + 11, x - 4:x + 4] = -1; c.glow[top + 8:top + 15, x - 1] = -1
        slab(c, x - 6, x + 5, top + 17, 1); c.up(x - 4, x + 3, top + 5)


def great_dome(c, cx, foot):
    """A drum with a ring of small windows, copper gone green between ribs of gilt, and a lantern on it that is lit all night."""
    yy, xx = grid_of(c)
    u = (xx - cx + .5) / 19
    c.fill((np.abs(u) <= 1) & (yy >= foot + 2) & (yy <= foot + 16), STONE, np.where(u < -.3, 5, np.where(u < .3, 4, np.where(u < .72, 3, 2))))
    for x in (-15, -8, -1, 6, 12):
        w = 3 if abs(x + 1) < 12 else 2
        c.rect(cx + x, foot + 5, cx + x + w - 1, foot + 11, INK); c.rect(cx + x, foot + 6, cx + x + w - 1, foot + 11, C('blue', 1)); c.glow[foot + 6:foot + 12, cx + x:cx + x + w] = C('flame', 3)
    slab(c, cx - 21, cx + 20, foot + 1, 2, cx + 12)
    half, tall = 18, 14
    m = ellipse(c.h, c.w, cx - .5, foot, half, tall) & (yy <= foot)
    up = np.clip((foot - yy) / tall, 0, 1)
    turn = np.degrees(np.arcsin(np.clip((xx - cx + .5) / np.maximum(half * np.sqrt(np.clip(1 - up ** 2, .0004, 1)), 1), -1, 1))) + 90
    gore = (turn // 30).astype(int)
    c.fill(m, 'water', np.array([3, 4, 4, 3, 2, 1, 1])[np.clip(gore, 0, 6)]); c.shade(m & (noise(c.h, c.w, 4, 77, 6) > .66), -1)
    rib = m & (turn % 30 < 30 / np.maximum(half * np.cos(np.radians(turn - 90)) * .5, 1.4)) & (gore > 0)
    c.fill(rib, 'gilt', np.where(xx < cx + 6, 3, 1)); c.roofed(m & ~rib)
    y = foot - tall
    c.rect(cx - 5, y - 1, cx + 4, y + 1, C('gilt', 3)); c.rect(cx + 2, y - 1, cx + 4, y, C('gilt', 2)); c.rect(cx - 5, y + 1, cx + 4, y + 1, C('gilt', 1))
    c.rect(cx - 3, y - 7, cx + 2, y - 2, C('ice', 3)); c.glow[y - 7:y - 1, cx - 3:cx + 3] = C('flame', 4)
    for x in (cx - 4, cx - 1, cx + 3):
        c.rect(x, y - 7, x, y - 2, C('gilt', 2)); c.glow[y - 7:y - 1, x] = -1
    c.rect(cx - 5, y - 8, cx + 4, y - 8, C('gilt', 3)); c.rect(cx - 3, y - 9, cx + 2, y - 9, C('water', 4)); c.rect(cx - 2, y - 10, cx + 1, y - 10, C('water', 3)); c.map(cx - 2, y - 14, ['.a..', '.ab.', 'aab.', '.b..'], {'a': C('gilt', 4), 'b': C('gilt', 2)})


def great_door(c, cx, y):
    """Two leaves as blue as the slates, iron across them, and a fan of glass over them in rays of gilt. Returns its opening."""
    yy, xx = grid_of(c)
    dx, spring = np.abs(xx - cx + .5), y - 27
    r = np.hypot(dx, yy - spring)
    jamb = (dx < 13) & (yy <= y) & (yy > spring) | (r < 13) & (yy <= spring)
    c.fill(jamb, STONE, np.where(xx < cx, 5, 4)); c.shade(jamb & (xx > cx + 10), -1)
    fan = (r < 9.6) & (yy < spring)
    c.fill(grow(fan), 'ink', 0); c.fill(fan, 'blue', np.where((xx + yy) % 7 < 2, 3, 1)); c.glow = np.where(fan, C('flame', 3), c.glow)
    for turn in range(30, 180, 30):
        for k in np.arange(3, 9.5, .5):
            i, j = round(cx - .5 + k * np.cos(np.radians(turn))), round(spring - .5 - k * np.sin(np.radians(turn)))
            c.dot(i, j, C('gilt', 3 if turn >= 90 else 2)); c.glow[j, i] = -1
    sun = (r < 3.4) & (yy < spring)
    c.fill(sun, 'gilt', 3); c.glow[sun] = C('flame', 4)
    slab(c, cx - 10, cx + 9, spring, 1)
    x0, top, x1, foot = d = [cx - 9, y - 25, cx + 8, y - 1]
    c.rect(x0 - 1, top, x1 + 1, foot + 1, INK)
    for late, (a, b) in enumerate(((x0, cx - 1), (cx, x1))):
        for x in range(a, b + 1):
            c.rect(x, top, x, foot, C('woad', max(0, (2, 1, 1, 0)[(x - a) % 4] - (late and (x - a) % 4 == 0))))
        for r in (top + 3, top + 12, top + 20):
            c.rect(a, r, b, r, C('iron', 3 - late)); c.rect(a, r + 1, b, r + 1, C('iron', 1))
            for x in range(a + 1, b + 1, 3):
                c.dot(x, r, C('iron', 5))
    c.rect(cx - 1, top, cx - 1, foot, C('woad', 0))
    c.map(cx - 5, top + 14, ['gg', 'gh', 'g.'], {'g': C('gilt', 4), 'h': C('gilt', 2)}); c.map(cx + 2, top + 14, ['gg', 'gh', '.g'], {'g': C('gilt', 3), 'h': C('gilt', 1)})
    return d


def steps_and_plinths(c, cx, y, cloth=True):
    """The steps, as wide as the porch, a blue `cloth` down the middle of them, between two blocks of stone."""
    yy, xx = grid_of(c)
    for k in range(4):
        r, w = y - 8 + k * 2 + (k > 2), 38 + k
        c.rect(cx - w, r, cx + w - 1, r + 2, C(STONE, 4 - (k == 3))); c.rect(cx - w, r, cx + w - 1, r, C(STONE, 5)); c.rect(cx - w, r + 2, cx + w - 1, r + 2, C(STONE, 2))
        if not cloth:
            continue
        c.rect(cx - 8, r, cx + 7, r + 2, C('woad', 1)); c.rect(cx - 8, r, cx + 7, r, C('woad', 2)); c.rect(cx - 8, r + 2, cx + 7, r + 2, C('woad', 0))
        for x, t in ((cx - 7, 3), (cx + 6, 2)):
            c.rect(x, r, x, r + 1, C('gilt', t)); c.dot(x, r + 2, C('gilt', 1))
    c.shade((yy > y - 9) & (yy <= y) & (xx > cx + 20) & (xx < cx + 42), -1)
    for x, late in ((cx - 51, 0), (cx + 37, 1)):
        c.rect(x, y - 11, x + 13, y, C(STONE, 4)); c.rect(x + 11, y - 11, x + 13, y, C(STONE, 3 - late)); c.rect(x, y - 2, x + 13, y, C(STONE, 3))
        c.rect(x + 2, y - 7, x + 9, y - 4, C(STONE, 3)); c.rect(x + 2, y - 7, x + 9, y - 7, C(STONE, 2)); slab(c, x - 1, x + 14, y - 11, 2, x + 11)


def town_bank():
    """What the whole valley has put by, and it shows: four columns and a gable with a coin in it, blue slates, a green dome one can see from
    the bridge. Two cats of bronze mind the steps. One has sat up all night. People touch a paw as they go in, and the paws have stayed gold."""
    c, p = plot(9, 4, 64)
    yy, xx = grid_of(c)
    y, cx, x0, x1 = p.y, p.door(4), p.x0, p.x1
    floor, eave, step, cap = y - 33, y - 58, y - 9, y - 57  # the slab between the two floors, the cornice, the porch's own ground, what its columns carry
    great_roof(c, x0 - 1, x1 + 1, y - 84, eave - 6, 13)
    great_dome(c, cx, y - 96)
    # ---- the walls: the floor below cut deep, the one above hardly jointed
    low, high = (xx >= x0) & (xx <= x1) & (yy > floor) & (yy <= y), (xx > x0) & (xx < x1) & (yy > eave) & (yy <= floor)
    dressed(c, low, 97, 4, 6, 17); dressed(c, high, 98, 4, 8, 21)
    c.fill(low & ((y - yy) % 6 == 0) & (yy < y - 6), STONE, 2); c.fill(low & ((y - yy) % 6 == 5) & (yy < y - 6), STONE, 5)
    for k, r in enumerate(range(floor - 5, eave, -6)):
        n = 6 - k % 2 * 2
        for a, b, t in ((x0 + 1, x0 + n, 5), (x1 - n, x1 - 1, 4)):
            c.rect(a, r, b, r + 5, C(STONE, t)); c.rect(a, r + 5, b, r + 5, C(STONE, 2)); c.rect(b, r, b, r + 5, C(STONE, t - 2))
    c.rect(x0 - 1, y - 6, x1 + 1, y, C(STONE, 3)); c.rect(x0 - 1, y - 6, x1 + 1, y - 6, C(STONE, 5)); c.rect(x0 - 1, y - 1, x1 + 1, y, C(STONE, 2))
    slab(c, x0 - 1, x1 + 1, floor - 1); c.shade((yy > floor + 1) & (yy < floor + 4) & (xx >= x0) & (xx <= x1), -1)
    for k, x in enumerate((cx - 64, cx - 48, cx + 48, cx + 64)):
        sash(c, x - 4, eave + 7, 7, 13, 7 + k, rail=True)
    barred(c, cx - 63, y - 10); barred(c, cx + 63, y - 10)
    # ---- the cornice: a slab that throws the rain off, teeth under it, a blue band with a gilt thread
    c.rect(x0 - 1, eave - 6, x1 + 1, eave - 6, INK); slab(c, x0 - 2, x1 + 2, eave - 5)
    for x in range(x0, x1, 4):
        c.rect(x, eave - 2, x + 1, eave - 1, C(STONE, 5 - (x > cx + 40))); c.rect(x + 2, eave - 2, x + 3, eave - 1, C(STONE, 1))
    c.rect(x0, eave, x1, eave, C('woad', 0)); c.rect(x0, eave + 1, x1, eave + 1, C('woad', 1))
    for x in range(x0 + 3, x1 - 1, 6):
        c.dot(x, eave + 1, C('gilt', 3)); c.dot(x + 1, eave + 1, C('gilt', 2))
    c.shade((yy > eave + 1) & (yy < eave + 4) & (xx >= x0) & (xx <= x1), -1)
    # ---- the porch: the wall in its shade, a lantern either side of the door
    a, b = cx - 37, cx + 36
    c.shade((xx > b) & (xx < b + 7) & (yy > cap) & (yy <= y - 6), -1)
    back = (xx >= a) & (xx <= b) & (yy > cap) & (yy <= step)
    dressed(c, back, 99, 3, 8, 19); c.shade(back & (yy < cap + 13), -1); c.shade(back & (yy < cap + 6), -1)
    for x in (cx - 23, cx + 22):
        sash(c, x - 4, step - 27, 9, 19, 11)
        c.rect(x, cap, x, cap + 2, C('iron', 1)); stuck(c, x - 3, cap + 3, LANTERN, LANTERN_KEY)
    d = great_door(c, cx, step)
    for x in (cx - 36, cx - 17, cx + 10, cx + 29):
        c.shade(back & (xx >= x + 7) & (xx < x + 10) & (yy < step - 2), -1)
        column(c, x, cap, step)
    # ---- what they carry: a slab, a blue band, and the gable with the coin in it
    a, b = a - 3, b + 3
    c.rect(a, cap - 7, b, cap - 1, C(STONE, 4)); c.rect(a, cap - 7, b, cap - 6, C(STONE, 5)); c.rect(a, cap - 2, b, cap - 2, C(STONE, 5)); c.rect(a, cap - 1, b, cap - 1, C(STONE, 2))
    c.rect(a + 1, cap - 5, b - 1, cap - 3, C('woad', 1)); c.rect(a + 1, cap - 5, b - 1, cap - 5, C('woad', 0))
    for x in range(a + 4, b - 3, 7):
        c.map(x - 1, cap - 4, ['gGg', '.h.'], {'g': C('gilt', 3), 'G': C('gilt', 4), 'h': C('gilt', 2)})
    foot, rise, span, dx = cap - 8, 19, b - cx + 3, np.abs(xx - cx + .5)
    line = foot - (1 - dx / span) * rise
    gable_ = (yy <= foot) & (yy >= line) & (dx <= span)
    c.fill(gable_, STONE, np.where(xx < cx, 5, 4))
    field = (yy <= foot - 2) & (yy >= foot - 2 - (1 - dx / (span - 11)) * (rise - 5)) & (dx <= span - 11)
    c.fill(grow(field) & gable_ & (yy < foot - 1), 'gilt', np.where(xx < cx, 2, 1)); c.fill(field, 'woad', 1); c.shade(field & (yy < line + 6.5), -1)
    c.fill(gable_ & ~move(gable_, 0, 1), WHITE, np.where(xx < cx, 5, 4)); slab(c, cx - span, cx + span - 1, foot - 1, 1)
    for x in range(cx - span, cx + span):
        c.up(x, x, int(np.flatnonzero(gable_[:, x])[0]))
    c.map(cx - 6, foot - 12, COIN, {'a': C('gilt', 3), 'b': C('gilt', 1), 'Y': C('gilt', 3), 'W': C('gilt', 4), 'y': C('gilt', 2), 'z': C('gilt', 1)})
    # ---- the steps, and who minds them
    steps_and_plinths(c, cx, y)
    for x, rows in ((cx - 51, AWAKE), (cx + 37, ASLEEP)):
        stuck(c, x, y - 11 - len(rows), rows, BRONZE)
    c.c[y + 1:] = c.c[:2] = c.c[:, :2] = c.c[:, -2:] = -1
    c.outline()
    # No smoke: it would rise before the forge's own door, across the lane.
    return c, p.facts(d, (), [cx, step - 31], lamps=[[cx - 23, cap + 7], [cx + 22, cap + 7]])


def raised_town_bank():
    """As far as the masons have got: one column up to its scrolls and the last of the four not begun, wooden ribs where a dome is to sit,
    and a drum of stone that hangs from the crane while everybody has lunch."""
    from ruins import close, ladder, pale, standing
    c, p = plot(9, 4, 64)
    yy, xx = grid_of(c)
    c.gaps, c.dim, c.flat = (), np.zeros((c.h, c.w), bool), np.zeros((c.h, c.w), bool)
    y, cx, x0, x1 = p.y, p.door(4), p.x0, p.x1
    for x in (x0 + 6, x0 + 30, x1 - 32, x1 - 8):                             # the poles behind, and what they carry
        pale(c, x, y - 74, x, y - 10, 3, True)
    for a, b in ((x0 - 1, x0 + 36), (x1 - 36, x1 + 1)):
        pale(c, a, y - 68, b, y - 68, 3, True)
    for lean in (-1, -.5, 0, .5, 1):                                         # the ribs a dome is built on
        for k in np.linspace(0, np.pi / 2, 40):
            c.rect(round(cx - .5 + lean * 20 * np.cos(k)), round(y - 70 - 20 * np.sin(k)), round(cx + .5 + lean * 20 * np.cos(k)), round(y - 69 - 20 * np.sin(k)), C('pale', 3 - (lean > .2)))
    pale(c, cx - 24, y - 70, cx + 23, y - 70, 4, True)
    for x in (cx - 23, cx + 20):
        pale(c, x, y - 67, x, y - 10, 3, True)
    wide = [(x0, x0 + 9, 52), (x0 + 10, x0 + 21, 44), (x0 + 22, cx - 38, 33), (cx + 37, x1 - 20, 33), (x1 - 19, x1 - 8, 27), (x1 - 7, x1, 39)]
    for a, b, up in wide:
        m = (xx >= a) & (xx <= b) & (yy <= y) & (yy > y - up)
        dressed(c, m, 97, 4, 6, 17); c.fill(m & ((y - yy) % 6 == 0) & (yy < y - 6), STONE, 2); c.fill(m & ~move(m, 0, 1), WHITE, 5)
    c.fill((xx >= cx - 37) & (xx <= cx + 36) & (yy > y - 24) & (yy <= y - 9), STONE, np.where(yy > y - 22, 2, 4))
    for a, b in ((x0 + 14, x0 + 23), (x1 - 23, x1 - 14)):                    # where two windows will be
        c.rect(a, y - 27, b, y - 10, C('earth', 0)); c.rect(a - 2, y - 9, b + 2, y - 8, C(STONE, 5))
    c.rect(cx - 9, y - 30, cx + 8, y - 9, C('earth', 0)); c.rect(cx - 12, y - 24, cx - 10, y - 9, C(STONE, 5)); c.rect(cx + 9, y - 24, cx + 11, y - 9, C(STONE, 3))
    steps_and_plinths(c, cx, y, False)
    column(c, cx - 36, y - 57, y - 9)
    for x, up in ((cx - 17, 27), (cx + 10, 15)):
        m = (xx >= x) & (xx <= x + 6) & (yy <= y - 12) & (yy > y - 9 - up)
        c.fill(m, STONE, np.array([4, 5, 5, 4, 4, 3, 2])[np.clip(xx - x, 0, 6)]); c.fill(m & ~move(m, 0, 1), WHITE, 5); c.rect(x + 2, y - 24, x + 5, y - 24, C(STONE, 3)) if up > 20 else None
        c.rect(x - 2, y - 11, x + 8, y - 9, C(STONE, 4)); c.rect(x - 2, y - 11, x + 7, y - 11, C(STONE, 5)); c.rect(x + 7, y - 11, x + 8, y - 9, C(STONE, 2))
    c.rect(cx + 27, y - 11, cx + 37, y - 9, C(STONE, 4)); c.rect(cx + 27, y - 11, cx + 37, y - 11, C(STONE, 5))
    c.outline()
    def boards(one):
        for a, b in ((x0 - 1, x0 + 36), (x1 - 36, x1 + 1)):
            for r in (y - 55, y - 31):
                pale(one, a, r, b, r, 4)
            for x in (a, b - 2):
                pale(one, x, y - 80, x, y, 3)
    def crane(one):
        pale(one, cx + 31, y - 92, cx + 31, y - 9, 4); pale(one, cx - 2, y - 96, cx + 44, y - 88, 4); pale(one, cx + 32, y - 66, cx + 12, y - 88, 3)
        one.rect(cx + 1, y - 90, cx + 1, y - 44, C('oldgold', 4))
        for i, t in enumerate((4, 5, 5, 4, 4, 3, 2)):
            one.rect(cx - 2 + i, y - 43, cx - 2 + i, y - 33, C(STONE, t))
        one.rect(cx - 3, y - 45, cx + 5, y - 45, C('oldgold', 3))
    def blocks(one):
        for a, b in ((x0 + 3, y), (x0 + 15, y), (x0 + 9, y - 7), (x1 - 15, y)):
            one.rect(a, b - 6, a + 10, b, C(STONE, 4)); one.rect(a, b - 6, a + 10, b - 5, C(WHITE, 5)); one.rect(a, b, a + 10, b, C(STONE, 1)); one.rect(a + 10, b - 5, a + 10, b, C(STONE, 2))
    standing(c, boards); standing(c, crane); standing(c, blocks)
    ladder(c, x0 + 22, y - 32, y - 78, -.16); ladder(c, x1 - 28, y, y - 44)
    close(c, p)
    return c, p.facts()


if __name__ == '__main__':
    pack('houses_bank', {f.__name__: f() for f in (town_bank, raised_town_bank)})
