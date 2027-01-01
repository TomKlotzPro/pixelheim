"""What the tale of the cheese that got away stands in the village: `python tale_cheese.py` draws the wheel as it rolls, every way it
heads, what it goes through, the corner stone it dents, its table and its slate: assets/world/tale_cheese.png, _lit.png and .json."""
from kit import pack
from things_court import FEATHERS, GOOSE, HONK
from things_village import *

R, MID = 9.6, (13, 12)
RIND, HEART = 'amber', 'pale'


def rolling(yaw, turn, lean=0.0):
    """The wheel on its edge. `yaw`: 0 seen from its side, 3 rolling to us; `turn`: eighths of a turn done. On its side, the scorch a
    claw left, as if it had been held by one finger: it goes round, and that is how one sees it roll."""
    c, yy, xx = canvas(27, 25)
    psi = yaw * np.pi / 6
    flat, deep = R * np.cos(psi), 8.0 * np.sin(psi)
    x, y = xx - MID[0] - lean * (MID[1] - yy), yy - MID[1]
    front, back = x + deep / 2, x - deep / 2
    half = flat * np.sqrt(np.clip(1 - (y / R) ** 2, 0, 1))
    body = (np.abs(y) < R) & (x > -deep / 2 - half) & (x < deep / 2 + half)
    tone = 3 - (y > 3) - (y > 7) + (y < -5)
    c.fill(body, RIND, tone)
    for k in range(4):                                        # the cloth it was bound in has left its weave across the rind
        a = (turn + k * 2) * np.pi / 4
        if np.cos(a) > 0 and yaw:
            row = np.round(R * np.sin(a))
            c.shade(body & (yy - MID[1] == row), -1)
    if yaw < 3:
        face = (front / flat) ** 2 + (y / R) ** 2
        c.fill(face < 1, RIND, 2); c.fill(face < .96, RIND, 3); c.fill(face < .68, HEART, 3 - (front + y > 6) + (front + y < -5))
        a = turn * np.pi / 4
        for i in range(8):                                    # the claw's scorch: one hook, thin at its point
            r, da = .2 + i * .075, 1.1 - i * .2
            for w in range(1 + (i > 2)):
                c.dot(round(MID[0] - deep / 2 + flat * (r + w * .1) * np.cos(a + da) + .01), round(MID[1] + R * (r + w * .1) * np.sin(a + da)), C('timber', 1 if i > 2 else 2))
    c.outline()
    return c


def lying(c, cx, g, r=10, deep=6, cut=0):
    """The wheel flat on its side, its foot at `g`; `cut` of 5: how far the saw is through."""
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    ry, top = r * .48, g - deep - r * .48
    side = (np.abs(xx - cx) <= r) & (yy > top) & (yy <= top + deep + ry * np.sqrt(np.clip(1 - ((xx - cx) / r) ** 2, 0, 1)))
    c.fill(side, RIND, 3 - (xx > cx + r * .35) - (xx > cx + r * .8))
    face = ((xx - cx) / r) ** 2 + ((yy - top) / ry) ** 2
    c.fill(face <= 1, RIND, 4); c.fill(face < .62, HEART, 3 + ((xx - cx) * .5 + (yy - top) < -2))
    c.map(round(cx), round(top) - 2, ['.sss.', '...ss', '...ss', '..s..'], {'s': C('timber', 1)})
    for i in range(cut and round(ry * 2 * min(cut, 4) / 4)):  # the cut runs to us over the top, then down the side
        c.dot(cx, top + ry - i, C('timber', 1))
    if cut >= 2:
        c.line(cx, top + ry, cx, min(g, top + ry + deep * (cut - 1) / 3), C('timber', 1))
    return c


def flat():
    c, _, _ = canvas(27, 25)
    lying(c, 13, 21); c.outline()
    return c


def spins(k):
    """Falling over, round and round on its edge, as a coin does."""
    c, yy, xx = canvas(33, 34)
    squash, tilt = (.8, .55, .8, .55)[k], (.35, .25, -.35, -.25)[k]
    x, y = xx - 16, yy - 15
    y = y - tilt * x
    for d, t in ((3, 1), (2, 2), (1, 3)):
        c.fill((x / R) ** 2 + ((y - d) / (R * squash)) ** 2 < 1, RIND, t + (x < 0))
    e = (x / R) ** 2 + (y / (R * squash)) ** 2
    c.fill(e < 1, RIND, 3); c.fill(e < .68, HEART, 3 + (x + y < -3))
    c.dot(16 + (4, 1, -4, -1)[k], 15 + (1, 4, -1, -4)[k], C('timber', 2)); c.dot(16 + (5, 2, -5, -2)[k], 16 + (1, 4, -1, -4)[k], C('timber', 2))
    c.outline()
    return c


def sheeted(k):
    """Somebody's best sheet, and a cheese in it."""
    c, yy, xx = canvas(33, 27)
    x = xx - 16
    hem = 22 + np.round(1.3 * np.sin(xx * .9 + k * 1.6))
    wide = np.where(yy < 13, 10.5 * np.sqrt(np.clip(1 - ((yy - 13) / 10.5) ** 2, 0, 1)), 10.5 + (yy - 13) * .28)
    cloth = (np.abs(x) < wide) & (yy >= 2) & (yy <= hem)
    c.fill(cloth, 'plaster', 4 - (x > 5) - (x > 9) + (x + yy < 4))
    for i, at in enumerate((-7, -2, 4, 8)):                   # its folds
        c.line(16 + at, 14 + i % 2 * 2, 16 + at + (at > 0) * 2 - 1, 21, C('plaster', 2)); c.line(17 + at, 15 + i % 2 * 2, 17 + at, 20, C('plaster', 5))
    for i in range(3):
        c.dot(6 + i * 10 + k % 2, 24, C('plaster', 3))
    c.outline()
    return c


def fallen_sheet():
    c, yy, xx = canvas(34, 14)
    e = ((xx - 16) / (14 + 1.5 * np.sin(yy * 1.7))) ** 2 + ((yy - 7) / 4.4) ** 2
    c.fill(e < 1, 'plaster', 4 - (yy > 8) + (yy < 5)); c.line(8, 7, 14, 5, C('plaster', 2)); c.line(15, 9, 23, 6, C('plaster', 2)); c.line(19, 10, 26, 8, C('plaster', 2))
    c.outline()
    return c


def laundry(sheet):
    """A line across the lane at the foot of Hearth Lane, its prop forgotten against the post."""
    c, yy, xx = canvas(66, 46)
    g = 42
    for x in (3, 60):
        c.rect(x, 8, x + 1, g, C('timber', 3)); c.rect(x + 1, 8, x + 1, g, C('timber', 1)); c.rect(x - 1, 9, x + 2, 9, C('timber', 4))
    ink(c)
    rope = [(x, round(10 + 4.2 * np.sin((x - 4) / 56 * np.pi))) for x in range(5, 60)]
    for x, y in rope:
        c.dot(x, y, C('timber', 1))
    hangs = ((8, 9, 12, 'woad'), (47, 9, 11, 'madder')) + (((20, 23, 22, 'plaster'),) if sheet else ())
    for x0, w, h, cloth in hangs:
        n = Cel(c.w, c.h)
        for i in range(w):
            y = dict(rope)[x0 + i]
            deep = h - (i in (0, w - 1)) + round(.8 * np.sin(i * .8))
            light = (4 if cloth == 'plaster' else 2)
            for j in range(deep):
                n.dot(x0 + i, y + 1 + j, C(cloth, light + (j < 2) - (i % 7 in (4, 5) and j > 4) - (j > deep - 3)))
        if cloth != 'plaster':                                    # a shirt: its neck, its two sleeves
            n.c[:, x0 + 3:x0 + 6] = np.where(np.arange(c.h)[:, None] < dict(rope)[x0 + 4] + 3, -1, n.c[:, x0 + 3:x0 + 6])
        ink(n); c.put(n, 0, 0)
        for x in (x0 + 1, x0 + w - 2):
            c.dot(x, dict(rope)[x], C('timber', 5))
    tuft(c, 2, g, 2); tuft(c, 61, g, 3)
    return c


def apple(k):
    c, yy, xx = canvas(8, 8)
    c.fill((xx - 3.5) ** 2 + (yy - 3.6) ** 2 < 6.6, 'madder', 2); c.fill((xx - 3) ** 2 + (yy - 3) ** 2 < 3, 'madder', 3)
    x, y = ((3, 1), (5, 3), (4, 5), (2, 4))[k]
    c.dot(x, y, C('leaf', 3)); c.dot(3, 2, C('red', 3))
    c.outline()
    return c


def slice_(k):
    """A slice, its rind behind it; then what somebody very large and very careful left of it."""
    c, yy, xx = canvas(8, 6)
    c.fill(poly(6, 8, [(1, 3), (6, 1), (7, 4), (1, 5)]), HEART, 4); c.fill(poly(6, 8, [(1, 3), (6, 0), (7, 2), (1, 4)]), HEART, 5)
    c.rect(6, 1, 6, 4, C(RIND, 3))
    c.outline()
    if k:
        c.c[(xx - 1) ** 2 + (yy - 3) ** 2 < 5] = -1
    return c


def heap(c, x0, x1, y, rows=2):
    for r in range(rows):
        for x in range(x0 + r * 2, x1 - r * 2, 4):
            n = Cel(c.w, c.h)
            n.rect(x, y - r * 3 - 3, x + 3, y - r * 3 - 1, C('madder', 2)); n.rect(x + 1, y - r * 3 - 4, x + 2, y - r * 3, C('madder', 2))
            n.dot(x + 1, y - r * 3 - 3, C('red', 3)); n.dot(x + 2, y - r * 3 - 4, C('leaf', 3))
            ink(n); c.put(n, 0, 0)


def stall(broken):
    c, yy, xx = canvas(50, 36)
    g = 31
    if not broken:
        for x in (7, 39):
            c.line(x + 3, 20, x, g, C('timber', 3)); c.line(x + 1, 20, x + 5, g, C('timber', 2))
        ink(c)
        lay(c, lambda n: (n.rect(4, 17, 44, 19, C('timber', 4)), n.rect(4, 19, 44, 20, C('timber', 2)), n.line(4, 17, 44, 17, C('timber', 5))))
        for x0, x1 in ((6, 23), (26, 43)):
            heap(c, x0 + 1, x1 - 1, 15)
            lay(c, lambda n, a=x0, b=x1: (n.rect(a, 12, b, 17, C('thatch', 2)), n.rect(a, 12, b, 12, C('thatch', 4)), n.rect(a, 15, b, 15, C('thatch', 1))))
    else:
        lay(c, lambda n: (n.fill(poly(36, 50, [(3, 25), (22, 29), (22, 32), (3, 28)]), 'timber', 3), n.line(3, 25, 21, 29, C('timber', 5))))
        lay(c, lambda n: (n.fill(poly(36, 50, [(27, 31), (45, 23), (46, 26), (28, 33)]), 'timber', 3), n.line(27, 30, 45, 23, C('timber', 5))))
        lay(c, lambda n: (n.rect(11, 20, 25, 25, C('thatch', 2)), n.rect(11, 20, 25, 20, C('thatch', 1)), n.rect(11, 20, 11, 25, C('thatch', 4)), n.rect(13, 22, 23, 24, C('thatch', 0))))
        heap(c, 32, 40, 32, 1); heap(c, 4, 8, 32, 1)
    return c


def corner_stone(dent, plate=False):
    """A stone at a street's corner, to keep carts off the wall. Nobody had told it about cheese."""
    c, yy, xx = canvas(22, 26)
    g = 22
    body = (np.abs(xx - 11) < 6.2 - (yy < 8) * (8 - yy) * .9 + (yy > 17) * .8) & (yy >= 4) & (yy <= g)
    c.fill(body, 'stone', 3 - (xx > 12) - (xx > 15) + ((xx + yy < 15) & (yy < 12)))
    c.line(7, 18, 9, 17, C('stone', 1)); c.line(13, 7, 14, 9, C('stone', 1)); c.fill(body & (yy > 20) & (xx < 9), 'grass', 1)
    if dent:                                                  # a bite as round as what took it
        bite = (xx - .5) ** 2 + (yy - 11.5) ** 2 < 56
        edge = ((xx - .5) ** 2 + (yy - 11.5) ** 2 < 74) & body
        c.fill(edge, 'stone', 4 + (yy < 10)); c.fill(edge & (yy > 15), 'stone', 2)
        c.c[bite] = -1; c.line(9, 11, 12, 13, C('stone', 1)); c.line(12, 13, 12, 15, C('stone', 1))
    c.outline()
    if plate:
        lay(c, lambda n: (n.rect(10, 15, 16, 18, C('amber', 3)), n.rect(10, 15, 16, 15, C('amber', 4)), n.line(11, 17, 15, 17, C('amber', 1))))
    tuft(c, 4, g, 2); tuft(c, 17, g, 2)
    return c


def cradle(wheel):
    """Two billets and a sack by the shrine, where it is cool."""
    c, yy, xx = canvas(38, 32)
    g = 27
    for x in (6, 24):
        lay(c, lambda n, a=x: (n.rect(a, g - 5, a + 6, g, C('timber', 3)), n.rect(a, g - 5, a + 6, g - 4, C('timber', 4)), n.rect(a + 5, g - 3, a + 6, g, C('timber', 2))))
    lay(c, lambda n: n.fill(((xx - 18) / 15) ** 2 + ((yy - g + 6) / 3.2) ** 2 < 1, 'thatch', 2 + (yy < g - 6)))
    if wheel:
        lay(c, lambda n: lying(n, 18, g - 6))
    tuft(c, 3, g, 2)
    return c


def table(cut):
    """The tasting: a trestle with a cloth, two candles, and Gudrun's second-best saw in it up to the handle. 5: open, and shared out."""
    c, yy, xx = canvas(62, 44)
    g = 39
    for x in (9, 47):
        c.line(x + 2, 28, x, g, C('timber', 3)); c.line(x + 2, 28, x + 5, g, C('timber', 2))
    ink(c)
    lay(c, lambda n: (n.rect(4, 23, 56, 26, C(LINEN, 4)), n.rect(4, 27, 56, 31 , C(LINEN, 3)), n.fill((yy > 26) & (yy < 32) & (xx >= 4) & (xx <= 56) & (xx % 9 > 6), LINEN, 2)))
    if cut < 5:
        lay(c, lambda n: lying(n, 30, 25, cut=cut))
        if cut:
            y = (0, 9, 11, 14, 17)[cut]
            lay(c, lambda n: (n.rect(16, y, 33, y + 2, C('stone', 4)), n.rect(16, y + 2, 33, y + 2, C('stone', 2)), n.rect(34, y - 1, 38, y + 4, C('timber', 3)), n.rect(35, y + 1, 36, y + 2, C('timber', 0))))
    else:
        # one half still up, its heart to us, an eye or two in it; the other flat, and already smaller
        lay(c, lambda n: (n.fill((((xx - 27) / 9.5) ** 2 + ((yy - 24) / 13.) ** 2 < 1) & (yy < 25), RIND, 2), n.fill((((xx - 27) / 7.6) ** 2 + ((yy - 24) / 11.) ** 2 < 1) & (yy < 24), HEART, 3 + (xx + yy < 42)),
                          [n.dot(x, y, C(HEART, 1)) for x, y in ((24, 20), (29, 17), (30, 22))]))
        lay(c, lambda n: (n.rect(37, 20, 43, 21, C(RIND, 4)), n.rect(37, 21, 43, 24, C(HEART, 3)), n.rect(43, 20, 43, 24, C(RIND, 2)), n.dot(40, 23, C(HEART, 1))))
        for x in (12, 46):
            lay(c, lambda n, a=x: (n.fill(poly(44, 62, [(a, 25), (a + 5, 21), (a + 5, 25)]), HEART, 3), n.line(a + 5, 21, a + 5, 25, C(RIND, 2))))
    for x in (8, 52):
        lay(c, lambda n, a=x: (n.rect(a, 15, a + 1, 23, C(LINEN, 5)), n.rect(a - 1, 23, a + 2, 24, C('amber', 2))))
        for y, t in ((13, 1), (12, 2), (11, 3)):
            c.dot(x + (y == 12), y, C('flame', t)); c.glow[y, x + (y == 12)] = C('flame', min(4, t + 1))
    return c


def slate():
    """The day's hands on the cheese, in chalk: a goose, a boy's cap, and somebody's bag. The tallies are the game's (CheeseSlate)."""
    c, yy, xx = canvas(44, 44)
    g = 39
    c.line(9, 8, 5, g, C('timber', 3)); c.line(10, 8, 6, g, C('timber', 2)); c.line(33, 8, 37, g, C('timber', 3)); c.line(34, 8, 38, g, C('timber', 1))
    ink(c)
    lay(c, lambda n: (n.rect(5, 6, 38, 32, C('timber', 4)), n.rect(5, 32, 38, 33, C('timber', 2)), n.rect(38, 6, 38, 33, C('timber', 2)), n.rect(7, 8, 36, 30, C('soot', 2)), n.rect(7, 8, 36, 8, C('soot', 1)), n.rect(7, 29, 30, 30, C('soot', 3))))
    chalk = {'c': C('snow', 4), 'd': C('snow', 2)}
    c.map(8, 10, ['.cc..', '.c...', '.cccc', '.cccc', '..dd.'], chalk)
    c.map(8, 17, ['.cc..', 'cccc.', 'ccccc', 'd..d.'], chalk)
    c.map(8, 23, ['.dd..', 'd..d.', 'cccc.', 'cddc.', 'cccc.'], chalk)
    lay(c, lambda n: (n.rect(28, 31, 31, 32, C('snow', 5))))
    tuft(c, 4, g, 2); tuft(c, 38, g, 2)
    return c


def ribbon():
    c, yy, xx = canvas(13, 17)
    c.fill(poly(17, 13, [(4, 7), (7, 7), (6, 14), (3, 13)]), 'red', 1); c.fill(poly(17, 13, [(6, 7), (9, 7), (10, 13), (7, 14)]), 'red', 2)
    c.fill((xx - 6) ** 2 + (yy - 5) ** 2 < 15, 'red', 2 + (xx + yy < 9)); c.fill((xx - 6) ** 2 + (yy - 5) ** 2 < 4, 'amber', 4)
    c.outline()
    return c


def goose(k):
    """At a run, neck out, wings half open: she doesn't know what it is, and she's against it."""
    c, yy, xx = canvas(30, 28)
    g, up = 24, (0, 1, 0, 1)[k]
    F = {'W': C('snow', 5), 'w': C('snow', 3), 'v': C('snow', 2)}
    legs = (((11, 7), (15, 18)), ((12, 11), (14, 14)), ((11, 16), (15, 9)), ((12, 13), (14, 12)))[k]
    for (a, b) in legs:
        c.line(a, 18, b, g - 1, C('amber', 2)); c.line(b, g - 1, b + 2, g - 1, C('amber', 3))
    y = 9 - up
    c.fill((((xx - 12) / 7.5) ** 2 + ((yy - y - 5) / 4.2) ** 2) < 1, 'snow', 5 - (yy > y + 5) - (yy > y + 7))
    c.map(1, y + 1, ['WW...', 'WWWW.', '.wWWW', '..wWW'], F)
    for i in range(7):                                        # the neck, low and straight at it
        c.rect(17 + i // 2, y + 4 - i, 19 + i // 2, y + 5 - i, C('snow', 5 if i > 1 else 4))
    c.rect(19, y - 4, 23, y - 1, C('snow', 5)); c.rect(19, y - 1, 22, y - 1, C('snow', 3)); c.dot(22, y - 3, C('ink', 0))
    c.map(24, y - 4 + (k % 2 == 0), ['OO.', 'OOO'], {'O': C('amber', 3)}); c.map(24, y - 1, ['oo.'], {'o': C('amber', 2)})
    wing = [(8, y + 4), (14, y + 3), (6, y - 5 if k % 2 else y + 9), (3, y - 3 if k % 2 else y + 7)]
    lay(c, lambda n: n.fill(poly(28, 30, wing), 'snow', 4), line=('snow', 2))
    c.outline()
    return c


def afloat(k):
    """In the river, half of it under, in no distress at all."""
    c, yy, xx = canvas(31, 22)
    x, y = xx - 15, yy - 13 - k
    e = (x / R) ** 2 + ((y) / (R * .9)) ** 2
    c.fill((e < 1) & (yy < 16), RIND, 3 - (x > 3) + (x + y < -9)); c.fill((e < .66) & (yy < 16), HEART, 3 - (x > 4)); c.map(17, 8 + k, ['ss', '.s'], {'s': C('timber', 2)})
    c.outline()
    c.c[17:] = -1
    for x0, x1, yw, t in ((2, 27, 16, 5), (5, 24, 17, 4), (8 + k * 3, 14 + k * 3, 19, 4)):
        c.rect(x0 + k, yw, x1 - k, yw, C('water', t))
    return c


def splash(k):
    c, yy, xx = canvas(60, 44)
    wide, high = (9, 15, 20, 22)[k], (12, 24, 20, 8)[k]
    for i in range(-3, 4):
        x = 30 + i * wide / 3.4
        h = high * (1 - abs(i) / 4.5)
        y = 33 - h if k < 2 else 33 - h * (1.1 if i % 2 else .7)
        r = (2.6, 2.2, 1.6, 1.1)[k]
        if k < 2:
            c.fill((np.abs(xx - x) < r) & (yy > y) & (yy < 34), 'water', 4)
        c.fill((xx - x) ** 2 + (yy - y) ** 2 < r * r + 1, 'water', 5)
    ring = ((xx - 30) / (wide + 1)) ** 2 + ((yy - 34) / (wide * .22 + 1)) ** 2
    c.fill((ring < 1) & (ring > .62), 'water', 5)
    return c


def still(cels, foot, **facts):
    """Frames that keep their middle (`done` would trim it), an empty pixel put round them."""
    out = []
    for cel in cels if isinstance(cels, list) else [cels]:
        n = Cel(cel.w + 2, cel.h + 2)
        n.put(cel, 1, 1)
        out.append(n)
    return out, dict({'foot': [foot[0] + 1, foot[1] + 1]}, **facts)


if __name__ == '__main__':
    pieces = {'wheel_%d' % yaw: still([rolling(yaw, t) for t in range(8)], (13, 22)) for yaw in range(4)}
    pieces['flat'] = still(flat(), (13, 21)); pieces['spin'] = still([spins(k) for k in range(4)], (16, 26))
    pieces['sheeted'] = still([sheeted(k) for k in range(4)], (16, 23)); pieces['sheet'] = still(fallen_sheet(), (16, 11))
    pieces['line'] = done(laundry(True), 32); pieces['line_bare'] = done(laundry(False), 32)
    pieces['apple'] = still([apple(k) for k in range(4)], (3, 6))
    pieces['slice'] = still([slice_(k) for k in range(2)], (4, 5))
    pieces['stall'] = done(stall(False), 24); pieces['stall_broken'] = done(stall(True), 24)
    pieces['stone'] = done([corner_stone(False), corner_stone(True), corner_stone(True, True)], 11)
    pieces['cradle'] = done(cradle(True), 18); pieces['cradle_bare'] = done(cradle(False), 18)
    pieces['table'] = done([table(k) for k in range(6)], 30)
    pieces['slate'] = done(slate(), 21); pieces['ribbon'] = still(ribbon(), (6, 2))
    pieces['goose'] = done([goose(k) for k in range(4)], 13); pieces['afloat'] = still([afloat(k) for k in range(2)], (15, 16)); pieces['splash'] = still([splash(k) for k in range(4)], (30, 34))
    pack('tale_cheese', pieces, year=())
