"""What the crown's column takes up the Ashen Mountain (features/march), and what it finds on the way: a banner for each who came, in
their own cloth, a torch, the old kings' gate and its bars, and the stones that come down up there when he is frightened."""
import math

from summit import *

FRAMES = 4
# Whose cloth: its light, its middle and its dark, and what is sewn on it.
CLOTH = {
    'guard': (('red', 4), ('red', 3), ('red', 1), 'y..y..y|yy.y.yy|yyyyyyy|ddddddd|.......|yyyyyyy'),
    'recruits': (('plaster', 5), ('plaster', 4), ('plaster', 2), 'b.....b|bbbbbbb|.bbbbb.|.bbbbb.|..bbb..|.......'),
    'saltmere': (('blue', 4), ('blue', 3), ('blue', 1), '.ww....|w..w..w|....ww.|.ww....|w..w..w|....ww.'),
    'blackiron': (('blackiron', 3), ('blackiron', 2), ('blackiron', 1), '.ooooo.|oo.h.oo|o..h..o|...h...|...h...|...h...'),
    'mirefen': (('moss', 4), ('moss', 3), ('moss', 1), '.y...y.|.y.y.y.|.l.y.l.|.l.l.l.|ll.l.ll|.lllll.'),
    'greyhold': (('lilac', 4), ('lilac', 3), ('lilac', 1), 'w.w.w.w|wwwwwww|.wwwww.|.ww.ww.|.ww.ww.|wwwwwww'),
    'frostgate': (('ice', 3), ('ice', 2), ('ice', 1), '...w...|..www..|..wwk..|.wwwkk.|.kwkkkk|kkkkkkk'),
}
INKS = {'y': ('amber', 4), 'd': ('amber', 3), 'b': ('blue', 2), 'w': ('snow', 5), 'o': ('flame', 3), 'h': ('timber', 4), 'l': ('leaf', 1), 'k': ('blue', 1)}


def banner(whose, frame):
    """A tall pole, and a cloth that runs out behind in a wave."""
    light, mid, dark, sewn = CLOTH[whose]
    c, yy, xx = canvas(31, 48)
    for x in range(20):
        up = round(1.9 * (x / 19) ** .8 * math.sin(math.tau * (frame / FRAMES - x / 17)))
        fold = math.cos(math.tau * (frame / FRAMES - x / 17))
        for y in range(15):
            if x > 13 and abs(y - 7) < (x - 13) * .9:
                continue
            tone = light if fold > .55 and y < 13 else dark if fold < -.6 or y == 14 else mid
            c.dot(7 + x, 7 + up + y, C(*tone))
        if x == 0:
            c.rect(7, 7 + up, 7, 21 + up, C('amber', 3))
        if 4 <= x < 11:
            for y, row in enumerate(sewn.split('|')):
                if row[x - 4] != '.':
                    c.dot(7 + x, 11 + up + y, C(*INKS[row[x - 4]]))
    c.rect(5, 5, 6, 45, C('timber', 3)); c.rect(5, 5, 5, 45, C('timber', 5))
    c.rect(4, 3, 7, 5, C('amber', 4)); c.dot(7, 5, C('amber', 2)); c.dot(5, 2, C('amber', 5))
    ink(c)
    return c


def torch(frame):
    c, yy, xx = canvas(13, 24)
    c.rect(6, 12, 7, 22, C('timber', 3)); c.rect(6, 12, 6, 22, C('timber', 5)); c.rect(5, 11, 8, 13, C('soot', 1))
    sway = (0, 1, 0, -1)[frame]
    for r, tone, lift in ((3.6, 1, 0), (2.5, 3, 1), (1.3, 5, 2)):
        tall = r * (1.75 + .25 * (frame % 2))
        for y in range(24):
            t = (11 + 1 - y) / (tall * 1.5)
            if 0 <= t <= 1:
                wide = r * math.sin(math.pi * min(1, t ** .75 + .18)) * (1.05 - t * .4)
                mid = 6.5 + sway * t * 1.6
                c.fill((yy == y) & (np.abs(xx - mid) <= wide), 'flame', tone)
    return c


def fire(frame):
    """In one of the kings' bowls: it stands on the coals, its foot where they lie."""
    c, yy, xx = canvas(30, 36)
    for r, tone in ((9, 1), (6.6, 2), (4.4, 4), (2.4, 5)):
        for k, (at, high) in enumerate(((-5, .72), (1, 1.), (6, .6))):
            sway = math.sin(math.tau * (frame / FRAMES + k / 3))
            tall = r * 2.9 * high * (1 + .12 * math.cos(math.tau * (frame / FRAMES + k / 2)))
            for y in range(36):
                t = (33 - y) / tall
                if 0 <= t <= 1:
                    wide = r * .62 * math.sin(math.pi * min(1, t ** .7 + .2)) * (1.1 - t * .5)
                    c.fill((yy == y) & (np.abs(xx - 14.5 - at * (1 - t * .4) * r / 9 - sway * 2.2 * t * t) <= wide), 'flame', tone)
    return c


GATE = (132, 104)
OPENING = (26, 105, 34)  # from, to, and the row its lintel ends at


def gate():
    """They shut the mountain when they left it. Two piers of one stone each and a lintel nobody has known how to lift since."""
    c, yy, xx = canvas(GATE[0], GATE[1] + 10)
    a, b, top = OPENING
    for x0, x1 in ((6, a - 1), (b + 1, 126)):
        pier = face(c, [(x0, 98), (x0 + 1, 24), (x1 - 1, 24), (x1, 98)], K, 3)
        c.fill(pier & (xx < x0 + 4), K, 4); c.fill(pier & (xx < x0 + 2), K, 5); c.fill(pier & (xx > x1 - 6), K, 1)
        for y in (46, 66, 84):
            c.rect(x0 + 1, y, x1 - 1, y, C(K, 1)); c.rect(x0 + 1, y + 1, x1 - 6, y + 1, C(K, 4))
        c.rect(x0 - 3, 92, x1 + 3, 100, C(K, 2)); c.rect(x0 - 3, 92, x1 + 3, 93, C(K, 4)); c.rect(x1 - 3, 94, x1 + 3, 100, C(K, 1))
    lintel = face(c, [(2, 33), (4, 15), (18, 11), (44, 9), (66, 7), (88, 9), (114, 11), (128, 15), (130, 33)], K, 3)
    c.fill(lintel & ~move(lintel, 1, 2), K, 5); c.fill(lintel & ~move(lintel, 0, -3), K, 1); c.fill(lintel & ~move(lintel, -3, 0), K, 1)
    c.rect(8, 27, 124, 27, C(K, 1)); c.rect(8, 28, 124, 28, C(K, 4))
    # the floor's ring, whole here: nobody has been up to spoil it
    d = np.hypot(xx - 66, yy - 19)
    c.fill(d < 9.5, K, 2); c.fill((d > 5.2) & (d < 8.2), G, np.where(xx + yy < 81, 4, np.where(xx + yy < 89, 3, 2)))
    for pts in ([(33, 12), (35, 18), (32, 24)], [(104, 13), (101, 19), (104, 26), (102, 31)], [(14, 52), (18, 58), (16, 64)], [(116, 70), (112, 77), (114, 83)]):
        for p, q in zip(pts, pts[1:]):
            c.line(*p, *q, C(K, 0))
    snowy(c, [(4, 20, 14, 2), (40, 70, 9, 2), (4, 12, 92, 2)])
    c.c = np.roll(c.c, 10, axis=0)  # room over it
    ink(c)
    nest(c, yy, xx, 104, 19)
    return done(c, 66)


def nest(c, yy, xx, x, y):
    """A wyvern's, up on the lintel: branches, a tuft of somebody's wool, and two eggs. Somebody has painted a smile on one."""
    n = Cel(c.w, c.h)
    for ex, ey, tone in ((x + 6, y - 5, 4), (x - 5, y - 6, 5)):
        egg = ((xx - ex) / 4.7) ** 2 + ((yy - ey) / (6.2 if tone > 4 else 5.6)) ** 2 < 1
        n.fill(egg, 'plaster', np.where(xx - ex + (yy - ey) * .5 < .6, tone, tone - 1)); n.fill(egg & (xx - ex > 2.4), 'plaster', tone - 2)
    for dx, dy in ((-8, -9), (-3, -10), (-2, -7), (5, -9), (8, -6), (4, -6)):
        n.dot(x + dx, y + dy, C('sand', 1))
    for dx, dy in ((-7, -5), (-6, -4), (-5, -4), (-4, -4), (-3, -5)):
        n.dot(x + dx, y + dy, C('red', 2))
    n.fill((((xx - x) / 15.) ** 2 + ((yy - y) / 5.) ** 2 < 1) & (yy >= y - 2), 'timber', 1)
    g = rng(37)
    for i in range(34):
        px, py, run = x - 15 + g.random() * 21, y - 2 + g.random() * 6, 5 + g.random() * 6
        if ((px + run / 2 - x) / 15.) ** 2 + ((py - y) / 5.) ** 2 < 1:
            n.line(round(px), round(py), round(px + run), round(py + (g.random() - .5) * 3), C('timber', (4, 3, 2, 3)[i % 4]))
    for px, py, qx, qy in ((x - 13, y, x - 18, y - 4), (x + 12, y, x + 18, y - 2), (x + 10, y - 2, x + 15, y - 7), (x - 10, y - 2, x - 14, y - 7)):
        n.line(px, py, qx, qy, C('timber', 3)); n.dot(qx, qy, C('timber', 4))
    n.rect(x + 7, y, x + 10, y + 1, C('plaster', 4)); n.rect(x + 8, y + 2, x + 9, y + 3, C('plaster', 3))
    ink(n)
    c.c = np.where(n.a, n.c, c.c)


def bars():
    """Across its opening: iron uprights, two bands, and a boss at each crossing."""
    a, b, top = OPENING
    w, h = b - a + 1, 100 - top
    c, yy, xx = canvas(w + 2, h + 2)
    for x in range(2, w, 9):
        c.rect(x, 1, x + 3, h - 5, C('iron', 2)); c.rect(x, 1, x, h - 5, C('iron', 4)); c.rect(x + 3, 1, x + 3, h - 5, C('iron', 0))
        for i, (p, q) in enumerate(((0, 3), (1, 2))):
            c.rect(x + p, h - 4 + i * 2, x + q, h - 3 + i * 2, C('iron', 2 - i))
    for y in (12, 38):
        c.rect(0, y, w, y + 4, C('iron', 2)); c.rect(0, y, w, y, C('iron', 4)); c.rect(0, y + 4, w, y + 4, C('iron', 0))
        for x in range(2, w, 9):
            c.rect(x + 1, y + 1, x + 2, y + 2, C('rust', 4)); c.dot(x + 2, y + 3, C('rust', 1))
    ink(c)
    return done(c, w // 2)


def stone(r, seed):
    c, yy, xx = canvas(r * 2 + 6, r * 2 + 5)
    g, mid = rng(seed), r + 3
    pts = [(mid + r * (.82 + .3 * g.random()) * math.cos(t), r + 2 + r * .86 * (.84 + .28 * g.random()) * math.sin(t)) for t in np.linspace(0, math.tau, 9)[:-1]]
    m = poly(c.h, c.w, pts)
    lit = (xx - mid) + (yy - r - 2) * 1.2 + (noise(c.h, c.w, 4, seed) - .5) * 8
    c.fill(m, 'basalt', np.select([lit < -r * .7, lit < r * .15, lit < r * .9], [5, 3, 2], 1))
    ink(c)
    return done(c, mid)


def family():
    return {**{'banner_' + who: ([banner(who, i) for i in range(FRAMES)], dict(foot=[5, 46])) for who in CLOTH}, 'torch': ([torch(i) for i in range(FRAMES)], dict(foot=[6, 22])),
            'fire': ([fire(i) for i in range(FRAMES)], dict(foot=[14, 33])), 'gate': gate(), 'bars': bars(), 'stone_1': stone(11, 4), 'stone_2': stone(8, 7), 'stone_3': stone(5, 2)}


if __name__ == '__main__':
    pack('march', family())
