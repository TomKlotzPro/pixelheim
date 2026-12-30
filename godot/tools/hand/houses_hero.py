"""The courier's own house as it grows, on the plot of `home_wide` (homes.py), where it began: `python houses_hero.py`
draws and packs them all as `houses_hero`. The first house is never pulled down: its stone chimney, its red door and the
boots by it are in each of them."""
from homes import *
from houses_hubs import corbels, crenels, done, LANCET, DRESSED, SLOT, stuck

# The courier's arms: a letter, sealed.
LETTER = '''
eeeeeeeeee
elwwwwwwle
ewlwwwwlwe
ewwlwwlwwe
ewwwrrwwwe
ewwwrrwwwe
eeeeeeeeee'''.split()
LETTER_KEY = {'e': C('hair', 2), 'w': C('plaster', 5), 'l': C('plaster', 1), 'r': C('red', 1)}
SHIELD = '''
aaaaaaaaaaaaaaaa
abbbbbbbbccccccd
abbbbbbbbccccccd
abbbbbbbbccccccd
abbbbbbbbccccccd
abbbbbbbbccccccd
abbbbbbbbccccccd
abbbbbbbbccccccd
abbbbbbbbccccccd
.abbbbbbbcccccd.
..abbbbbbccccd..
...aabbbbcccd...
.....aabbdd.....
.......ad.......'''.split()
SHIELD_KEY = {'a': C('flame', 3), 'd': C('hair', 2), 'b': C('red', 2), 'c': C('red', 1)}


def hat(c, cx, top, foot, half, seed, ramp='tile'):
    """A round tower's roof, a witch's hat of the village's own tiles, a gilt ball on its point."""
    yy, xx = grid_of(c)
    f = np.clip((yy - top) / (foot - top), 0, 1)
    hw = 1 + (half - 1) * f ** 1.18
    sag = np.round(2.5 * np.sqrt(np.clip(1 - ((xx - cx) / half) ** 2, 0, 1)))
    m = (yy >= top) & (yy <= foot + sag - 1) & (np.abs(xx - cx) <= hw)
    u = (xx - cx) / np.maximum(hw, 1)
    base = SUNNY[ramp] + .3 - (u + 1) * 1.15 + (noise(c.h, c.w, 9, seed) - .5) * .7
    tiled(c, m, yy - top - sag * f + 6, u * half * 1.15 + 60, base, seed + 1, ramp, .6)
    c.shade(m & ~move(m, 0, -1), -2)
    return m


def flag(c, x, y, foot):
    """On its pole, the courier's colours: `y` the pole's top. Returns its box, for the wind."""
    c.rect(x, y, x, foot, C('timber', 4)); c.rect(x + 1, y, x + 1, foot, C('timber', 2)); c.dot(x, y - 1, C('flame', 4)); c.dot(x + 1, y - 1, C('flame', 2))
    c.map(x + 2, y, ('aaabbbb.......', 'aaaabbbbaa....', 'gaaabbbbaaabb.', 'ggaabbbbaaabbb', 'gaaabbbbaaabb.', 'aaaabbbbaa....', 'aaabbbb.......'), {'a': C('red', 3), 'b': C('red', 2), 'g': C('flame', 2)})
    return [x, y, 17, 8]


def tower(c, cx, half, y0, y1, seed):
    """A round tower in the village's lime, on a stone foot, a few stones showing where the lime let go."""
    yy, xx = grid_of(c)
    m = wall(c, cx - half, y0, cx + half, y1, seed, 7)
    g = rng(seed + 5)
    for _ in range(4):
        x, y = int(g.integers(cx - half + 2, cx + half - 9)), int(g.integers(y0 + 14, y1 - 30))
        ashlar(c, x, y, x + int(g.integers(5, 9)), y + 7, seed + x, 3, 4, 6)
    ashlar(c, cx - half - 1, y1 - 15, cx + half + 1, y1, seed + 1, 3, 5, 10)
    c.rect(cx - half - 1, y1 - 16, cx + half + 1, y1 - 16, C('stone', 5))
    u = (xx - cx) / half + (noise(c.h, c.w, 6, seed, 4) - .5) * .2
    body = (np.abs(xx - cx) <= half + 1) & (yy >= y0) & (yy <= y1)
    c.shade(body & (u < -.45) & (yy > y1 - 16), 1); c.shade(body & (u > .3), -1); c.shade(body & (u > .74), -1)
    return m


def cloth(c, x, y, w, h):
    """The courier's colours, hung from a rod: folds, a gold hem, the letter. Returns its box, for the wind."""
    for i in range(w):
        t = (3, 3, 2, 2, 3, 2, 2, 1, 2, 1, 1, 1)[i * 12 // w]
        tail = round(4 * (1 - abs(i - (w - 1) / 2) / (w / 2)))
        c.rect(x + i, y, x + i, y + h - 1 - tail, C('red', t))
        c.rect(x + i, y + h - 3 - tail, x + i, y + h - 2 - tail, C('flame', 2 - (i > w * .6)))
    c.rect(x - 1, y - 1, x + w, y - 1, C('timber', 4)); c.rect(x, y, x + w - 1, y, C('red', 1))
    c.map(x + w // 2 - 5, y + h // 3 - 1, LETTER, LETTER_KEY)
    return [x - 1, y, w + 2, h]


def old_door(c, cx, y, w=22, h=30, leaf='madder'):
    """The first house's red door, two leaves of it now, under a round stone arch. Returns its opening."""
    yy, xx = grid_of(c)
    r = w // 2
    top = y - 3 - h + r
    way = (np.abs(xx - cx + .5) < r) & (yy >= top) & (yy <= y - 3) | (np.hypot(xx - cx + .5, yy - top) < r) & (yy < top)
    far = np.hypot(xx - cx + .5, yy - top)
    arch = (far < r + 5) & (yy < top) | (np.abs(xx - cx + .5) < r + 5) & (yy >= top) & (yy <= y)
    turn = np.degrees(np.arctan2(top - yy, cx - .5 - xx))
    stone = np.where(yy < top, 40 + (turn + 10) // 20, (yy - y) // 6)
    c.fill(arch, 'stone', np.where(xx < cx + 3, 5, 4) - (stone % 2 == 0))
    c.fill(arch & ((stone != move(stone, 1, 0)) & (yy < top) | (stone != move(stone, 0, 1)) & (yy >= top)), 'stone', 2)
    c.fill(grow(way) & (yy <= y), 'stone', 1)
    plank = (xx - cx + 40) % 4
    c.fill(way, leaf, np.where(plank == 0, 1, np.where(xx < cx, 3, 2)))
    c.shade(way & ~move(way, 0, 3), -1)
    c.rect(cx - 1, top - r + 1, cx - 1, y - 3, C(leaf, 0))
    for k in (top + 1, y - 9):
        for a, b in ((cx - r + 1, cx - 4), (cx + 2, cx + r - 2)):
            c.rect(a, k, b, k + 1, C('stone', 1)); c.rect(a, k, a + 3, k, C('stone', 3))
    for x in (cx - 4, cx + 2):
        c.dot(x, y - 16, C('flame', 3)); c.dot(x, y - 15, C('flame', 1))
    c.rect(cx - r - 6, y - 2, cx + r + 5, y, C('stone', 2)); c.rect(cx - r - 5, y - 2, cx + r + 4, y - 1, C('stone', 4)); c.rect(cx - r, y - 2, cx + r - 2, y - 2, C('stone', 5))
    return [cx - r, top - r + 1, cx + r - 1, y - 3]


def climber(c, x, y, tall, seed):
    """A rose as high as `tall` px up a wall from (`x`, `y`): one stem that winds, leaves all along it, its flowers."""
    at = [(round(x + 2.2 * np.sin(k / 5 + seed) + k * .04), y - k) for k in range(tall)]
    for px, py in at:
        c.dot(px, py, C('timber', 1))
    leafy(c, [(px, py, 3.4 - 1.6 * k / tall, 7) for k, (px, py) in enumerate(at) if k % 4 == 0], seed,
          flowers=[(at[k][0] + (-2, 1, 2, -1)[k // 9 % 4], at[k][1]) for k in range(6, tall, 9)])


def heads(c, y, *at):
    """The first house's two heads under the roof; `y`: the point of their gable."""
    yy, xx = grid_of(c)
    for x in at:
        front = gable(c, x, y, 10, 9, 407 + x)
        face = (yy > front + 2) & (np.abs(xx - x) <= 7) & (yy < y + 19)
        c.fill(face, 'plaster', np.where(yy - front < 5, 2, 4))
        window(c, x - 5, y + 7, ATTIC, key=frame('timber', 0, 'petal'))
        c.rect(x - 8, y + 16, x + 8, y + 17, C('timber', 3)); c.rect(x - 8, y + 18, x + 8, y + 18, C('timber', 1))
        barge(c, x, y, 10)


def loft(c, x, y, half, seed):
    """The pigeons' loft, open to the wind under its hat: `y` the row its floor hangs from. They moved in first."""
    corbels(c, x - half - 3, x + half + 3, y, 4)
    c.rect(x - half - 3, y - 4, x + half + 3, y - 1, C('timber', 3)); c.rect(x - half - 3, y - 4, x + half + 3, y - 4, C('timber', 5)); c.rect(x - half - 3, y - 1, x + half + 3, y - 1, C('timber', 1))
    c.rect(x - half - 1, y - 13, x + half + 1, y - 5, C('ink', 0))
    for k in range(x - half - 2, x + half + 3, (2 * half + 3) // 5):
        c.rect(k, y - 13, k + 1, y - 5, C('timber', 4)); c.rect(k + 1, y - 13, k + 1, y - 5, C('timber', 2))
    c.map(x - half, y - 9, ['.ww....', 'kwww...', '.wwwgg.', '..wwggg', '...o...'], {'w': C('plaster', 5), 'g': C('plaster', 3), 'k': C('hair', 2), 'o': C('hair', 2)})
    c.map(x + half - 7, y - 9, ['....ww.', '...wwwk', '.ggwww.', 'gggww..', '...o...'], {'w': C('plaster', 4), 'g': C('plaster', 2), 'k': C('hair', 2), 'o': C('hair', 2)})
    return hat(c, x, y - 32, y - 13, half + 6, seed)


def home_cottage():
    """The first house, lived in: its boarded room in lime now with a head of its own, flowers at every window, a rose."""
    c, facts = home_wide()
    y = facts['foot'][1] - 2
    old = c.a.copy()
    wall(c, 116, y - 29, 154, y - 5, 441, 6); rubble(c, 115, y - 5, 155, y, 442, 3, 4)
    for x in (118, 130, 150):
        beam(c, x, y - 29, x, y - 6)
    window(c, 134, y - 26, CASEMENT, key=frame('timber', 0, 'red')); flower_box(c, 133, y - 13, 18, 443)
    heads(c, 62, 134)
    boot_bench(c, y)
    flower_box(c, 24, y - 12, 18, 444)
    climber(c, 15, y - 1, 44, 445)
    c.c[y + 1:][~old[y + 1:]] = -1
    c.c = np.where(grow(c.a & (c.c != INK)) & ~c.a, INK, c.c)
    c.c[y + 2:] = -1
    return c, facts


def home_manor(school=False):
    """The courier's manor: the first house given a storey, a wing, and one tower, for the pigeons."""
    c, p = plot(9, 5, 76)
    yy, xx = grid_of(c)
    y, cx = p.y, p.door(4)
    # its tower, behind
    wall(c, 122, y - 106, 146, y - 40, 421, 6)
    quoins(c, 122, y - 106, y - 40); quoins(c, 146, y - 106, y - 40, True)
    c.shade((xx > 138) & (xx <= 146) & (yy >= y - 106) & (yy <= y - 40), -1)
    loft(c, 134, y - 113, 12, 422)
    # the hall: stone below, lime and beams above
    wall(c, 16, y - 62, 151, y - 30, 423, 8)
    rubble(c, 15, y - 30, 152, y, 251, 3, 6, (6, 12))
    c.rect(15, y - 31, 152, y - 31, C('stone', 5)); c.rect(15, y - 30, 152, y - 30, C('stone', 1))
    for x in (62, 76, 90, 104, 128, 148):
        beam(c, x, y - 61, x, y - 32)
    for x in (110, 132):
        window(c, x, y - 54, TALL, key=frame('timber', 0, 'red'))
        flower_box(c, x - 1, y - 37, 15, 425 + x)
    window(c, 128, y - 26, CASEMENT, key=frame('timber', 0, 'red')); shutters(c, 128, y - 26, 12, 'madder')
    slope(c, 10, 157, y - 104, y - 61, 426, sun=.1)
    heads(c, y - 92, 86, 116)
    smoke = chimney(c, 62, y - 122, y - 86, 256, 14)  # the old one, stone for stone
    # the wing, its gable to the street
    half = 26
    rubble(c, 14, y - 30, 60, y, 428, 3, 6, (6, 12)); wall(c, 15, y - 64, 59, y - 31, 429, 5)
    front = gable(c, 37, y - 90, half, 18, 430)
    face = (yy > front + 2) & (np.abs(xx - 37) <= 22) & (yy <= y - 60)
    c.fill(face, 'plaster', np.where(yy - front < 5, 2, 4))
    for x in (15, 57):
        beam(c, x, y - 64, x, y - 32)
    beam(c, 15, y - 60, 59, y - 60)
    beam(c, 37, y - 84, 37, y - 74)
    window(c, 32, y - 74, ATTIC, key=frame('timber', 0, 'petal'))
    window(c, 22, y - 54, TALL, key=frame('timber', 0, 'red')); window(c, 40, y - 54, TALL, key=frame('timber', 0, 'red'))
    flower_box(c, 21, y - 37, 33, 431)
    window(c, 29, y - 26, CASEMENT, key=frame('timber', 0, 'red')); shutters(c, 29, y - 26, 12, 'madder')
    c.rect(14, y - 31, 60, y - 31, C('stone', 5)); c.rect(14, y - 30, 60, y - 30, C('stone', 1))
    barge(c, 37, y - 90, half)
    # the door, under its own bit of roof
    slope(c, cx - 20, cx + 19, y - 46, y - 36, 432, sag=0)
    for x in (cx - 18, cx + 15):
        beam(c, x, y - 34, x, y)
    c.shade((np.abs(xx - cx) < 16) & (yy > y - 35) & (yy < y - 29), -1)
    d = old_door(c, cx, y, 20, 27, 'woad' if school else 'madder')
    lamp = lantern(c, cx - 19, y - 30, left=True)
    climber(c, 17, y - 1, 54, 433)
    standing(c, boots, 101, y - 3, (4, 3, 4, 3, 3, 4, 3) if school else (7, 6, 5, 4, 3))
    return done(c, p, d, [smoke], lamp)


def home_school():
    """The manor once its courier lives up the hill, their red door gone with them: another, and the whole class's boots."""
    return home_manor(True)


def home_castle():
    """The courier's castle: the old house stands where it was, and the towers grew round it."""
    c, p = plot(9, 5, 104)
    yy, xx = grid_of(c)
    y, cx = p.y, p.door(4)
    # the high tower behind the roof: the loft of the manor, a storey up
    kx = 108
    wall(c, kx - 15, 50, kx + 15, 112, 401, 6)
    quoins(c, kx - 15, 50, 112); quoins(c, kx + 15, 50, 112, True)
    c.shade((xx > kx + 6) & (xx <= kx + 15) & (yy >= 50) & (yy <= 112), -1)
    window(c, kx - 4, 57, LANCET, key=DRESSED)
    loft(c, kx, 45, 15, 402)
    sway = [flag(c, kx, 4, 14)]
    # the hall: the old house's walls, a storey more
    wall(c, 42, y - 66, 127, y - 30, 403, 8)
    ashlar(c, 41, y - 30, 128, y, 404, 3, 6, 12)
    c.rect(41, y - 31, 128, y - 31, C('stone', 5)); c.rect(41, y - 30, 128, y - 30, C('stone', 1))
    for x in (43, 61, 105, 123):
        beam(c, x, y - 65, x, y - 32)
    for x in (47, 109):
        window(c, x, y - 57, TALL, key=frame('timber', 0, 'red'))
        flower_box(c, x - 1, y - 40, 15, 405 + x)
        window(c, x - 4 if x < cx else x + 1, y - 26, CASEMENT, key=frame('timber', 0, 'red'))
    slope(c, 36, 133, 74, y - 65, 406, sun=.1)
    heads(c, 88, 52, 117)
    smoke = chimney(c, 58, 54, 88, 256, 14)  # the old one, stone for stone
    # the gatehouse, and the balcony to wave from
    ashlar(c, cx - 20, y - 84, cx + 19, y, 409, 4, 7, 13)
    c.shade((xx > cx + 11) & (xx <= cx + 19) & (yy >= y - 84), -1); c.shade((xx > cx + 19) & (xx < cx + 24) & (yy > y - 62), -1)
    corbels(c, cx - 22, cx + 21, y - 90, 4); crenels(c, cx - 22, cx + 21, y - 91, 4, 7, 5, 7)
    c.rect(cx - 7, y - 66, cx + 6, y - 46, C('timber', 0)); c.map(cx - 7, y - 65, TALL[:13], frame('timber', 0, 'red'))
    c.rect(cx - 17, y - 48, cx + 16, y - 45, C('stone', 4)); c.rect(cx - 17, y - 48, cx + 10, y - 48, C('stone', 5)); c.rect(cx - 17, y - 44, cx + 16, y - 44, C('stone', 1))
    c.rect(cx - 17, y - 57, cx + 16, y - 56, C('stone', 5)); c.rect(cx - 17, y - 55, cx + 16, y - 55, C('stone', 2))
    for x in range(cx - 16, cx + 16, 5):
        c.map(x, y - 54, ['ab.', 'aab', 'aab', '.a.', 'aab', 'aab'], {'a': C('stone', 5), 'b': C('stone', 2)})
    stuck(c, cx - 9, y - 83, SHIELD, SHIELD_KEY); c.map(cx - 5, y - 80, LETTER, LETTER_KEY)
    d = old_door(c, cx, y)
    lamp = lantern(c, cx - 16, y - 32, left=True); lantern(c, cx + 15, y - 32)
    # its two round towers, one a little proud of it
    for k, (x, top) in enumerate(((26, 66), (142, 78))):
        tower(c, x, 14, top + 14, y, 410 + 7 * k)
        corbels(c, x - 16, x + 16, top + 8, 4)
        wall(c, x - 16, top - 4, x + 16, top + 7, 412 + k, 4)
        c.shade((np.abs(xx - x) <= 16) & (xx > x + 5) & (yy >= top - 4) & (yy <= top + 13), -1)
        hat(c, x, top - 40, top - 4, 20, 413 + k)
        finial(c, x, top - 39)
        window(c, x - 1, top + 21, SLOT, key=DRESSED)
        sway.append(cloth(c, x - 7, y - 66, 14, 36))
    climber(c, 14, y - 1, 74, 416)
    standing(c, boots, 106, y - 3)
    return done(c, p, d, [smoke], lamp, sway=sway, arms=True)


HOUSES = [home_cottage, home_manor, home_school, home_castle]


if __name__ == '__main__':
    pack('houses_hero', {f.__name__: f() for f in HOUSES})
