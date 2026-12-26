"""Pixelheim seen from the Reach: each of the village's houses again, small, two to four cells wide, known by the same
roof, the same chimney and the same oddity as from its own street (houses_town.py, homes.py).
Run it: it packs them as `houses_far`."""
from masonry import *

SUNNY.update({'thatch': 3.9})
PANE = {'T': C('timber', 1), 't': C('timber', 3), 'g': (C('blue', 1), C('flame', 3)), 'h': (C('blue', 3), C('flame', 4))}
WINDOW = ['ttttt', 'thgTT', 'tggTT', 'TTTTT']
ROUND = ['.tt.', 'thgT', 'tggT', '.TT.']


def roof(c, x0, x1, top, foot, seed, ramp='tile', hip=3, lift=0, lip=True):
    """A slope of small tiles: a course every three rows, the sun on its left, a pale ridge, its shade on the wall."""
    yy, xx = grid_of(c)
    f = np.clip((yy - top) / (foot - top), 0, 1)
    m = (yy >= top) & (yy <= foot) & (xx >= x0 + hip * (1 - f)) & (xx <= x1 - hip * (1 - f))
    r, v = (yy - top) // 3, (yy - top) % 3
    u = (xx + (r % 2) * 2) % 4
    s = SUNNY[ramp] + lift
    age = np.kron(rng(seed).random((40, 60)), np.ones((3, 4)))[:c.h, :c.w]
    t = np.round(s - (xx - x0) / (x1 - x0) * .9 - f * .5 + (age - .5) * 1.5).astype(int)
    if lip:
        t = np.where(v == 0, t - 1, np.where((u == 3) & (v == 1), t - 1, t))
    c.fill(m, ramp, t)
    c.rect(int(x0 + hip), top - 1, int(x1 - hip), top - 1, C(ramp, round(s + 1)))
    eave(c, x0, x1, foot)


def eave(c, x0, x1, foot):
    yy, xx = grid_of(c)
    c.fill((yy == foot + 1) & (xx > x0) & (xx < x1), 'ink', 0)
    c.shade((yy > foot + 1) & (yy <= foot + 3) & (xx >= x0) & (xx <= x1), -1)


def straw_hat(c, x0, x1, top, foot, seed, ramp='thatch', brow=None, lift=0):
    """A thatch, or a roof of turf: round-shouldered, combed down, cut thick at its foot; `brow`: where it lifts."""
    yy, xx = grid_of(c)
    low = np.full(c.w, foot) if brow is None else foot - np.round(4 * np.exp(-((np.arange(c.w) - brow) / 5) ** 2)).astype(int)
    f = np.clip((yy - top) / (foot - top), 0, 1)
    pull = 9 * (1 - np.sqrt(np.clip(1 - (1 - f) ** 2, 0, 1)))
    m = (yy >= top) & (yy <= low[None, :]) & (xx >= x0 + pull) & (xx <= x1 - pull)
    comb = np.repeat(rng(seed).random((1, c.w)), c.h, 0)
    t = np.round(SUNNY[ramp] + lift - (xx - x0) / (x1 - x0) * 1.1 - f * .6 + (comb - .5) * 1.6).astype(int)
    c.fill(m, ramp, np.where(yy > low[None, :] - 2, t - 1, t))
    c.rect(x0 + 9, top, x1 - 9, top, C(ramp, round(SUNNY[ramp] + lift + 1)))
    under = (yy > low[None, :]) & (yy <= low[None, :] + 1) & (xx > x0) & (xx < x1)
    c.fill(under & c.a, 'ink', 0)


def front(c, cx, top, half, y, seed, wall, ramp='tile', edge='timber'):
    """A gable that comes towards us: its face of `wall`, its two slopes seen from the end."""
    yy, xx = grid_of(c)
    dx = np.abs(xx - cx)
    face = (yy >= top + dx) & (yy <= y) & (dx <= half)
    c.fill(face, wall[0], np.where(xx - cx > half * .5, wall[1] - 1, wall[1]))
    for j in range(5):
        for i in range(half + 2):
            tone = SUNNY[ramp] + 1 - (j % 3 == 2)
            c.dot(cx - i, top + i - j, C(ramp, round(tone))); c.dot(cx + i, top + i - j, C(ramp, round(tone * .55)))
    for i in range(half + 2):
        c.dot(cx - i, top + i + 1, C(edge, 4)); c.dot(cx + i, top + i + 1, C(edge, 2))


def walls(c, p, kind, tall=12, seed=1):
    x0, x1, y = p.x0 + 2, p.x1 - 2, p.y
    if kind == 'stone':
        rubble(c, x0, y - tall, x1, y, seed, 3, 3, (3, 6))
    elif kind == 'ashlar':
        ashlar(c, x0, y - tall, x1, y, seed, 4, 4, 8)
    elif kind in ('timber', 'madder'):
        boards(c, x0, y - tall, x1, y, seed, kind, 3, 3, upright=kind == 'madder')
    else:
        c.rect(x0, y - tall, x1, y, C('plaster', 4)); c.rect(x1 - 5, y - tall, x1, y, C('plaster', 3))
        for x in (x0, x1):
            c.rect(x, y - tall, x, y, C('timber', 3))
    if kind != 'ashlar':
        c.rect(x0, y - 1, x1, y - 1, C('stone', 3)); c.rect(x0, y, x1, y, C('stone', 1))


def leaf(c, cx, y, ramp, tone=2, w=6, h=9):
    x = cx - w // 2
    c.rect(x - 1, y - h, x + w, y, C('timber', 1)); c.rect(x - 1, y - h, x + w, y - h, C('timber', 3))
    c.rect(x, y - h + 1, x + w - 1, y, C(ramp, tone)); c.rect(x, y - h + 1, x + 1, y, C(ramp, tone + 1))
    c.dot(x + w - 2, y - 4, C('flame', 3)); c.rect(x - 1, y, x + w, y, C('stone', 4))


def stack(c, x, top, foot, ramp='stone', wide=6):
    c.rect(x, top, x + wide - 1, foot, C(ramp, 3)); c.rect(x, top, x + 1, foot, C(ramp, 4)); c.rect(x + wide - 1, top, x + wide - 1, foot, C(ramp, 1))
    for y in range(top + 3, foot, 3):
        c.rect(x + (y % 2) * 2 + 1, y, x + (y % 2) * 2 + 2, y, C(ramp, 2))
    c.rect(x - 1, top, x + wide, top + 1, C(ramp, 4)); c.rect(x, top, x + wide - 1, top, INK)
    return [x + wide // 2, top]


def begin(w, h, col):
    c, p = plot(w, h, 18)
    return c, p, p.door(col), p.y


def end(c, p, cx, chimneys=(), **more):
    d = [cx - 3, p.y - 8, cx + 2, p.y]
    c.outline(); rooted(c, p.y, int(c.a.sum()), d, wild=.5, tall=2)
    return c, p.facts(d, chimneys, **more)


def far_inn():
    c, p, cx, y = begin(4, 3, 1)
    walls(c, p, 'plaster', 14)
    roof(c, p.x0, p.x1, p.top - 1, y - 14, 1)
    smoke = stack(c, 21, 6, 28)
    front(c, cx, y - 28, 13, y, 2, ('plaster', 4)); c.map(cx - 2, y - 20, ROUND, PANE)
    for x in (12, p.x1 - 3):  # Sela's two dragons, on the ridge's ends
        s = 1 if x > cx else -1
        c.rect(x, p.top - 6, x + 1, p.top - 1, C('timber', 3)); c.rect(min(x, x + 2 * s), p.top - 7, max(x + 1, x + 2 * s), p.top - 6, C('timber', 4))
    leaf(c, cx, y, 'earth', 1, 7, 10); c.map(cx - 2, y - 6, ['ab', 'bb'], {'a': (C('flame', 3), C('flame', 4)), 'b': (C('flame', 1), C('flame', 2))})
    for x in (cx + 16, cx + 25, cx - 13):
        c.map(x - 2, y - 9, WINDOW, PANE)
    rubble(c, p.x0 + 2, y - 1, cx - 6, y, 3, 3, 2, (3, 5)); rubble(c, cx + 6, y - 1, p.x1 - 2, y, 4, 3, 2, (3, 5))
    return end(c, p, cx, [smoke])


def far_hall():
    c, p, cx, y = begin(3, 2, 1)
    walls(c, p, 'ashlar')
    roof(c, p.x0, p.x1, p.top + 2, y - 12, 11, 'stone', 7)
    front(c, cx, y - 21, 9, y, 12, ('plaster', 4), 'stone')
    # its clock, its bell, its little hat
    c.rect(cx - 4, p.top - 6, cx + 3, p.top + 5, C('plaster', 4)); c.rect(cx + 2, p.top - 6, cx + 3, p.top + 5, C('plaster', 2))
    c.rect(cx - 2, p.top - 1, cx + 1, p.top + 2, C('plaster', 5)); c.dot(cx - 1, p.top, INK); c.dot(cx, p.top + 1, INK)
    c.rect(cx - 3, p.top - 9, cx + 2, p.top - 5, C('timber', 0)); c.rect(cx - 1, p.top - 7, cx, p.top - 6, C('flame', 3))
    for i in range(6):
        c.rect(cx - 5 + i, p.top - 10 - i, cx - 1, p.top - 10 - i, C('stone', 3)); c.rect(cx, p.top - 10 - i, cx + 4 - i, p.top - 10 - i, C('stone', 1))
    leaf(c, cx, y, 'madder', 3)
    for x in (cx - 14, cx + 14):
        c.map(x - 2, y - 8, WINDOW, PANE); c.rect(x - 4, y - 8, x - 3, y - 5, C('water', 3)); c.rect(x + 3, y - 8, x + 4, y - 5, C('water', 2))
    return end(c, p, cx)


def far_smith():
    c, p, cx, y = begin(3, 2, 1)
    walls(c, p, 'stone', 12, 21)
    roof(c, p.x0, p.x1, p.top + 1, y - 12, 22, 'stone', 3, -1)
    smoke = stack(c, p.x1 - 12, 5, 30, 'stone', 9)
    c.rect(cx + 7, y - 9, p.x1 - 4, y - 1, C('timber', 0))
    c.rect(cx + 9, y - 3, p.x1 - 6, y - 1, C('stone', 2))
    c.map(cx + 9, y - 7, ['..a..a..', '.aba.ba.', 'abbbabba', 'bccbbccb'], {'a': (C('flame', 1), C('flame', 1)), 'b': (C('flame', 2), C('flame', 3)), 'c': (C('flame', 3), C('flame', 4))})
    leaf(c, cx, y, 'timber', 2); c.map(p.x0 + 5, y - 8, WINDOW, PANE)
    return end(c, p, cx, [smoke])


def far_shop():
    c, p, cx, y = begin(3, 2, 1)
    walls(c, p, 'plaster')
    roof(c, p.x0, p.x1, p.top + 1, y - 12, 31)
    front(c, cx, y - 23, 6, y - 13, 32, ('timber', 3)); eave(c, cx - 7, cx + 7, y - 13)
    smoke = stack(c, p.x0 + 6, 9, 26)
    leaf(c, cx, y, 'water', 2); c.map(p.x0 + 4, y - 8, WINDOW, PANE)
    c.rect(cx + 6, y - 6, p.x1 - 3, y - 4, C('timber', 0))
    for i, x in enumerate(range(cx + 5, p.x1, 2)):  # Odo's awning over his fruit
        c.rect(x, y - 10, x + 1, y - 7, C('madder', 3) if i % 2 else C('plaster', 4))
    for i, x in enumerate(range(cx + 6, p.x1 - 3, 2)):
        c.rect(x, y - 4, x + 1, y - 4, (C('red', 3), C('leaf', 4), C('flame', 2))[i % 3])
    c.rect(cx + 6, y - 3, p.x1 - 3, y, C('timber', 3)); c.rect(cx + 6, y - 1, p.x1 - 3, y - 1, C('timber', 1))
    return end(c, p, cx, [smoke])


def far_alchemist():
    c, p, cx, y = begin(3, 2, 1)
    walls(c, p, 'plaster')
    straw_hat(c, p.x0 - 1, p.x1 + 1, p.top + 1, y - 11, 41)
    smoke = stack(c, p.x0 + 6, 9, 24)
    c.rect(p.x1 - 9, 8, p.x1 - 8, 24, C('copper', 3)); c.rect(p.x1 - 9, 8, p.x1 - 9, 24, C('copper', 4)); c.rect(p.x1 - 11, 6, p.x1 - 6, 7, C('copper', 2))
    leaf(c, cx, y, 'leaf', 2); c.map(p.x0 + 4, y - 8, ['ttttttt', 'tghghgT', 'thghghT', 'TTTTTTT'], dict(PANE, h=(C('red', 3), C('flame', 2))))
    c.map(cx + 9, y - 9, ['..aab...', '.abbbcc.', 'abbbbc.c', 'abbbcc.c', '.bccd..c', 'ssssss.c', 's.fF.s.c', 's.Ff.s.c'],  # the still
          {'a': C('copper', 5), 'b': C('copper', 4), 'c': C('copper', 2), 'd': C('copper', 1), 's': C('stone', 3), 'f': (C('flame', 2), C('flame', 3)), 'F': (C('flame', 1), C('flame', 2))})
    return end(c, p, cx, [smoke, [p.x1 - 8, 6]])


def far_home_wide():
    c, p, cx, y = begin(3, 2, 1)
    walls(c, p, 'plaster'); rubble(c, p.x0 + 2, y - 12, cx - 9, y, 51, 3, 3, (3, 6)); boards(c, cx + 14, y - 12, p.x1 - 2, y, 52, 'timber', 3, 3)
    roof(c, p.x0, p.x1, p.top + 5, y - 12, 53); roof(c, cx - 12, cx + 12, p.top, y - 13, 54, hip=1)
    a, b = stack(c, p.x0 + 5, 13, 28), stack(c, cx - 3, 6, 22, 'madder')
    leaf(c, cx, y, 'madder', 3); c.map(p.x0 + 5, y - 8, WINDOW, PANE); c.map(p.x1 - 8, y - 8, WINDOW, PANE)
    return end(c, p, cx, [a, b])


def far_lawn_house():
    c, p, cx, y = begin(3, 2, 1)
    walls(c, p, 'plaster'); c.rect(p.x0 + 2, y - 1, p.x1 - 2, y, C('plaster', 2))
    roof(c, p.x0, p.x1, p.top + 2, y - 12, 61, 'water', 5)
    a, b = stack(c, p.x0 + 11, 10, 22, 'plaster', 5), stack(c, p.x1 - 15, 10, 22, 'plaster', 5)
    front(c, cx, y - 20, 8, y, 62, ('plaster', 5), 'water', 'plaster')
    leaf(c, cx, y, 'water', 2)
    for x in (cx - 13, cx + 13):
        c.map(x - 2, y - 8, WINDOW, dict(PANE, t=C('plaster', 5), T=C('plaster', 2)))
    for x in (p.x0 + 3, cx - 8, cx + 7, p.x1 - 4):
        c.rect(x, y - 1, x + 1, y, C('red', 2)); c.rect(x - 1, y - 5, x + 2, y - 2, C('leaf', 3)); c.rect(x - 1, y - 5, x, y - 4, C('leaf', 5))
    return end(c, p, cx, [a, b])


def far_crimson_house():
    c, p, cx, y = begin(3, 2, 1)
    walls(c, p, 'ashlar')
    roof(c, p.x0, p.x1, p.top + 1, y - 12, 71, 'wine', 3)
    for x in range(p.x0 + 5, p.x1 - 3, 2):
        c.dot(x, p.top - 1, C('stone', 1))
    a, b = stack(c, cx - 9, 10, 21, 'stone', 5), stack(c, cx + 5, 10, 21, 'stone', 5)
    for gx in (p.x0 + 8, p.x1 - 8):  # its two curved wings
        c.rect(gx - 6, y - 17, gx + 6, y, C('stone', 4)); c.rect(gx - 4, y - 20, gx + 4, y - 17, C('stone', 4)); c.rect(gx - 2, y - 22, gx + 2, y - 20, C('stone', 4))
        c.rect(gx + 4, y - 16, gx + 6, y, C('stone', 3)); c.rect(gx - 6, y - 17, gx - 5, y - 17, C('plaster', 5)); c.rect(gx + 5, y - 17, gx + 6, y - 17, C('plaster', 5)); c.rect(gx - 2, y - 22, gx + 2, y - 22, C('plaster', 5)); c.rect(gx - 4, y - 20, gx - 3, y - 20, C('plaster', 5)); c.rect(gx + 3, y - 20, gx + 4, y - 20, C('plaster', 5))
        c.dot(gx, y - 23, C('flame', 3)); c.map(gx - 2, y - 17, ROUND, PANE); c.map(gx - 2, y - 9, WINDOW, PANE)
    c.rect(cx - 7, y - 13, cx + 6, y - 11, C('plaster', 5)); c.rect(cx - 7, y - 11, cx + 6, y - 11, C('plaster', 2))
    leaf(c, cx, y, 'timber', 2)
    return end(c, p, cx, [a, b])


def far_farmhouse():
    c, p, cx, y = begin(2, 2, 1)
    walls(c, p, 'timber', 12, 81)
    straw_hat(c, p.x0 - 1, p.x1 + 1, p.top, y - 10, 82, brow=cx)
    smoke = stack(c, p.x0 + 6, 9, 22, 'madder')
    leaf(c, cx, y, 'water', 2); c.map(p.x0 + 5, y - 8, WINDOW, PANE)
    c.rect(p.x1 - 5, y - 4, p.x1, y, C('thatch', 4)); c.rect(p.x1 - 5, y - 2, p.x1, y - 2, C('thatch', 2))
    return end(c, p, cx, [smoke])


def far_home_moss():
    c, p, cx, y = begin(2, 2, 0)
    walls(c, p, 'plaster')
    roof(c, p.x0, p.x1, p.top + 1, y - 12, 91)
    yy, xx = grid_of(c)
    green = (noise(c.h, c.w, 7, 92) + (xx - p.x0) / 60 + (yy - p.top) / 60 > .95) & (yy > p.top + 2) & (yy <= y - 12) & c.a
    c.fill(green, 'leaf', np.where((yy - p.top) % 3 == 0, 2, 3))
    smoke = stack(c, p.x0 + 5, 9, 24)
    c.rect(p.x1 - 8, p.top - 4, p.x1 - 8, p.top, C('plaster', 4)); c.rect(p.x1 - 11, p.top - 8, p.x1 - 6, p.top - 4, C('leaf', 4)); c.rect(p.x1 - 9, p.top - 9, p.x1 - 7, p.top - 9, C('leaf', 5))
    leaf(c, cx, y, 'leaf', 1); c.map(cx + 9, y - 8, WINDOW, PANE)
    c.rect(p.x1 - 7, y - 3, p.x1 - 3, y, C('timber', 3)); c.rect(p.x1 - 7, y - 2, p.x1 - 3, y - 2, C('timber', 1))
    return end(c, p, cx, [smoke])


def far_home_tile():
    c, p, cx, y = begin(2, 2, 0)
    walls(c, p, 'plaster')
    roof(c, p.x0, p.x1, p.top + 1, y - 12, 101)
    smoke = stack(c, p.x0 + 5, 8, 23, 'madder')
    front(c, cx + 15, y - 19, 8, y, 102, ('plaster', 5))
    c.map(cx + 13, y - 9, WINDOW, PANE); c.rect(cx + 12, y - 4, cx + 18, y - 4, C('leaf', 4)); c.dot(cx + 14, y - 4, C('red', 4)); c.dot(cx + 17, y - 4, C('red', 4))
    leaf(c, cx, y, 'woad', 2)
    return end(c, p, cx, [smoke])


def far_home_tile_west():
    c, p, cx, y = begin(2, 2, 0)
    walls(c, p, 'stone', 12, 111)
    m = p.x0 + 16
    front(c, m, p.top - 2, 15, y - 12, 112, ('plaster', 4)); eave(c, p.x0 + 2, p.x1 - 2, y - 12)
    smoke = stack(c, p.x1 - 9, 9, 23)
    for x in (m - 3, m + 2):  # the dovecote's holes
        c.rect(x, y - 21, x + 1, y - 20, C('timber', 0))
    c.rect(m, y - 23, m, y - 22, C('plaster', 5))
    leaf(c, cx, y, 'timber', 2)
    c.rect(p.x0 + 2, y - 13, m + 4, y - 11, C('water', 4)); c.rect(p.x0 + 2, y - 11, m + 4, y - 11, C('water', 2))  # the boat over the door
    c.map(cx + 11, y - 8, ROUND, PANE)
    return end(c, p, cx, [smoke])


def far_cottage_moss():
    c, p, cx, y = begin(2, 2, 0)
    walls(c, p, 'stone', 12, 121)
    straw_hat(c, p.x0 - 1, p.x1 + 1, p.top + 2, y - 10, 122, 'leaf', lift=1)
    for x, yy in ((18, 27), (24, 24), (31, 28), (36, 25), (28, 32), (21, 33)):
        c.dot(x, yy, C('red', 4) if x % 2 else C('plaster', 5))
    c.rect(p.x1 - 8, 12, p.x1 - 7, 24, C('stone', 2)); c.rect(p.x1 - 9, 11, p.x1 - 6, 12, C('stone', 3))
    leaf(c, cx, y, 'copper', 2); c.map(cx + 11, y - 8, ROUND, PANE)
    return end(c, p, cx, [[p.x1 - 7, 11]])


def far_cottage_thatch():
    c, p, cx, y = begin(2, 2, 0)
    walls(c, p, 'plaster')
    straw_hat(c, p.x0 - 1, p.x1 + 1, p.top + 1, y - 10, 131, brow=cx + 15)
    smoke = stack(c, p.x0 + 7, 9, 23, 'plaster')
    c.map(p.x1 - 12, p.top - 3, ['....aa', 'aaaab.', '.aab..'], {'a': C('thatch', 5), 'b': C('thatch', 3)})  # its straw bird
    leaf(c, cx, y, 'earth', 2)
    c.map(cx + 13, y - 9, ROUND, PANE)
    for x in (cx + 9, cx + 14, cx + 19):  # the hives
        c.rect(x, y - 3, x + 2, y - 1, C('thatch', 4)); c.dot(x + 1, y - 1, INK)
    return end(c, p, cx, [smoke])


def far_barn():
    c, p, cx, y = begin(2, 2, 0)
    m, yy, xx = p.x0 + 16, *grid_of(c)
    dx = np.abs(xx - m)
    line = p.top - 6 + np.where(dx < 8, dx * .9, 7 + (dx - 8) * 1.9)
    body = (yy >= line) & (yy <= y) & (dx <= 13)
    c.fill(body, 'madder', np.where((xx - m) % 3 == 0, 1, np.where(xx > m + 6, 2, 3)))
    hat = (yy >= line - 4) & (yy < line + 1) & (dx <= 15)
    c.fill(hat, 'stone', np.where(xx < m, 3, 2) + (yy < line - 3))
    c.rect(m - 3, y - 20, m + 3, y - 15, C('timber', 0)); c.rect(m - 3, y - 16, m + 3, y - 13, C('thatch', 4)); c.rect(m - 4, y - 21, m + 4, y - 21, C('plaster', 5))
    c.rect(m - 7, y - 9, m + 6, y, C('plaster', 5)); c.rect(m - 6, y - 8, m - 1, y, C('madder', 3)); c.rect(m, y - 8, m + 5, y, C('madder', 2))
    for i in range(6):
        for x in (m - 6 + i, m + i):
            c.dot(x, y - 7 + i, C('plaster', 5)); c.dot(x, y - 2 - i, C('plaster', 4))
    c.rect(p.x0 + 3, y, p.x1 - 3, y, C('stone', 2))
    return end(c, p, cx)


def far_cottage_east():
    c, p, cx, y = begin(2, 2, 0)
    walls(c, p, 'timber', 12, 141)
    m = p.x0 + 16
    front(c, m, p.top - 1, 15, y - 11, 142, ('timber', 3), 'timber'); eave(c, p.x0 + 2, p.x1 - 2, y - 11)
    yy, xx = grid_of(c)
    c.fill((xx > m + 5) & (yy < p.top - 1 + (xx - m) + 1) & (yy > p.top - 7 + (xx - m)) & c.a, 'leaf', 2)
    smoke = stack(c, p.x0 + 4, 11, 26)
    c.map(m - 2, y - 20, ['a.a', 'aaa', '.a.'], {'a': (C('blue', 3), C('flame', 3))})
    leaf(c, cx, y, 'water', 2); c.map(cx + 9, y - 8, WINDOW, PANE)
    for y0 in (y - 5, y - 3, y - 1):
        c.rect(p.x1 - 6, y0, p.x1 - 3, y0, C('timber', 5))
    return end(c, p, cx, [smoke])


def far_blue_house():
    c, p, cx, y = begin(2, 2, 0)
    walls(c, p, 'plaster')
    roof(c, p.x0, p.x1 - 6, p.top + 2, y - 12, 151, 'woad')
    smoke = stack(c, p.x0 + 4, 10, 24, 'stone', 5)
    t = p.x1 - 7  # the tower, its telescope and its star
    c.rect(t - 6, y - 18, t + 5, y, C('plaster', 5)); c.rect(t + 2, y - 18, t + 5, y, C('plaster', 3))
    for i in range(16):
        k = 8 * (15 - i) // 15
        c.rect(t - k, y - 18 - i, t, y - 18 - i, C('woad', 4 if i % 3 else 3)); c.rect(t, y - 18 - i, t + k - 1, y - 18 - i, C('woad', 2 if i % 3 else 1))
    c.map(t - 3, y - 39, ['..a..', 'aabaa', '.aaa.', '.a.a.'], {'a': (C('flame', 3), C('flame', 3)), 'b': (C('flame', 4), C('flame', 4))})
    c.rect(t - 6, y - 17, t + 5, y - 17, C('woad', 0)); c.map(t - 3, y - 14, ROUND, PANE)
    c.line(t + 1, y - 12, t + 7, y - 15, C('flame', 2)); c.line(t + 1, y - 11, t + 7, y - 14, C('timber', 2))
    c.map(t - 3, y - 7, WINDOW, PANE); leaf(c, cx, y, 'timber', 3)
    return end(c, p, cx, [smoke])


if __name__ == '__main__':
    pack('houses_far', {n: f() for n, f in sorted(globals().items()) if n.startswith('far_')})
