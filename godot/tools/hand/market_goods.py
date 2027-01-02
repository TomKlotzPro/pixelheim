"""What the night market's sellers hold out (features/isle_lanterns, StoryCards), seen close: a figurehead on its block, a folded sail, a moth in
its cage, a tea, a jar with a storm in it, three hats no bigger than a cat, a rumour tied with a ribbon. Lit from the upper left like all the rest.
`python market_goods.py` draws assets/world/market_goods."""
from things_village import *

FAMILY = 'market_goods'
W, H = 50, 54


def sheet():
    c, yy, xx = canvas(W, H)
    return c


def shape(*pts):
    return poly(H, W, pts)


def round_(cx, cy, rx, ry):
    return ellipse(H, W, cx, cy, rx + .4, ry + .4)             # or a lone pixel sticks out at each end


def limb(pts, wide):
    """A line through `pts`, as thick at each as `wide` says."""
    yy, xx = np.mgrid[0:H, 0:W] + .5
    out = np.zeros((H, W), bool)
    for (ax, ay), (bx, by), r, q in zip(pts, pts[1:], wide, wide[1:]):
        t = np.clip(((xx - ax) * (bx - ax) + (yy - ay) * (by - ay)) / ((bx - ax) ** 2 + (by - ay) ** 2), 0, 1)
        out |= np.hypot(xx - ax - t * (bx - ax), yy - ay - t * (by - ay)) < r + (q - r) * t
    return out


def solid(c, m, ramp, t, deep=2):
    """`m` in the round: its edge towards the lamp a tone up, the one away from it a tone down."""
    c.fill(m, ramp, t)
    c.fill(m & ~move(m, -deep, -deep), ramp, t - 1)
    c.fill(m & ~move(m, 1, 1), ramp, t + 1)


def block(c, x0=13, x1=37):
    """What a figurehead stands on till it has its prow: a pegged end of beam."""
    m = shape((x0, 43), (x1, 43), (x1 - 2, 50), (x0 + 2, 50))
    solid(c, m, 'timber', 3)
    c.line(x0 + 5, 46, x1 - 8, 46, C('timber', 2))
    c.line(x0 + 9, 48, x1 - 5, 48, C('timber', 2))
    for x in (x0 + 3, x1 - 4):
        c.dot(x, 45, C('timber', 1))


def heron():
    c = sheet()
    c.fill(limb([(28, 9), (40, 12)], (1.6, .6)) | limb([(28, 11), (37, 16)], (1.4, .6)), 'slate', 2)
    solid(c, limb([(24, 12), (28, 18), (22, 26), (24, 33), (26, 38)], (3.4, 3, 3.2, 5, 9)) & (np.mgrid[0:H, 0:W][0] < 44), P, 4, 3)
    solid(c, round_(25, 11, 5.4, 4.4), P, 4)
    solid(c, shape((21, 8), (21, 14), (5, 15), (5, 14)), 'amber', 3, 1)
    c.line(6, 14, 20, 12, C('amber', 1))
    c.line(21, 9, 29, 8, C('slate', 2))
    c.rect(22, 10, 23, 11, C('ink', 0))
    for x, y in ((21, 34), (25, 36), (29, 35), (23, 39), (27, 40), (31, 39)):
        c.line(x, y, x + 2, y + 1, C(P, 2))
    block(c)
    c.outline()
    return c


def hound():
    c = sheet()
    solid(c, shape((14, 20), (31, 22), (34, 44), (12, 44)), 'chestnut', 2, 3)
    solid(c, round_(22, 16, 10, 9), 'chestnut', 3, 3)
    solid(c, shape((26, 11), (41, 16), (43, 20), (41, 24), (24, 25)), 'chestnut', 3)
    c.line(30, 22, 41, 21, C('chestnut', 1))
    c.fill(round_(41.5, 17.5, 2.6, 2.2), 'ink', 0)
    solid(c, shape((12, 11), (19, 9), (21, 17), (18, 30), (12, 28)), 'chestnut', 2, 3)
    c.rect(26, 13, 27, 15, C('ink', 0)); c.dot(26, 13, C(P, 5))
    solid(c, shape((12, 33), (33, 32), (34, 36), (12, 37)), 'red', 2, 1)
    c.fill(round_(26, 37.5, 2.4, 2.4), 'amber', 4)
    for x in (16, 20, 29):
        c.line(x, 39, x - 1, 42, C('chestnut', 1))
    block(c, 10, 36)
    c.outline()
    return c


def moon():
    c = sheet()
    m = round_(24, 23, 19, 19) & ~round_(31, 17, 15.5, 15.5)
    solid(c, m, P, 4, 3)
    for a in range(5):                                         # the gouge's own strokes, round with it
        x, y = 24 + 15.5 * np.cos(np.radians(108 + a * 26)), 23 + 15.5 * np.sin(np.radians(108 + a * 26))
        c.line(int(x), int(y), int(x) + 2, int(y) - 1, C(P, 2))
    block(c)
    c.outline()
    return c


def sail(ramp, t):
    """Folded in six, and a cord round it."""
    c = sheet()
    for i in range(5, -1, -1):
        y = 18 + i * 4
        solid(c, shape((6 + i % 2, y), (42 - i % 2, y - 1), (44 - i % 2, y + 4), (5 + i % 2, y + 5)), ramp, t, 1)
        c.line(8, y + 4, 42, y + 3, C(ramp, t - 2))
    solid(c, shape((6, 18), (12, 12), (46, 11), (42, 17)), ramp, t, 1)
    solid(c, limb([(25, 11), (23, 17), (23, 42)], (1.6, 1.6, 1.6)), 'straw', 3, 1)
    solid(c, limb([(23, 17), (16, 13), (15, 18), (23, 18)], (1.2, 1.2, 1.2, 1.2)) | limb([(24, 17), (31, 13), (32, 18), (24, 18)], (1.2, 1.2, 1.2, 1.2)), 'straw', 3, 1)
    c.outline()
    return c


def moth():
    c = sheet()
    yy, xx = np.mgrid[0:H, 0:W]
    glass = round_(25, 29, 14, 15)
    c.fill(glass, 'amber', np.where(np.hypot(xx - 25, yy - 30) < 8, 4, np.where(np.hypot(xx - 25, yy - 30) < 12, 3, 2)))
    for side in (-1, 1):
        wing = shape((25, 30), (25 + side * 9, 21), (25 + side * 11, 28), (25 + side * 6, 32)) | shape((25, 31), (25 + side * 8, 32), (25 + side * 7, 38), (25 + side * 2, 36))
        solid(c, wing, P, 4, 1)
        c.dot(25 + side * 7, 26, C('amber', 2)); c.dot(25 + side * 5, 35, C('amber', 2))
        c.line(25, 27, 25 + side * 3, 23, C('oak', 1))
    c.rect(24, 27, 25, 36, C('oak', 2))
    for k in (-14, -7, 7, 14):                                 # the wire, which bends round the glass
        for y in range(15, 44):
            reach = (1 - ((y - 29) / 15.) ** 2)
            if reach > 0:
                c.dot(int(round(25 + k * reach ** .5)), y, C('copper', 4 if k < 0 else 2))
    c.fill(shape((17, 12), (33, 12), (35, 16), (15, 16)), 'copper', 3); c.line(16, 15, 34, 15, C('copper', 1)); c.line(18, 12, 30, 12, C('copper', 5))
    solid(c, shape((15, 43), (35, 43), (37, 48), (13, 48)), 'copper', 3, 1)
    ring = round_(25, 7.5, 5, 5) & ~round_(25, 7.5, 3, 3)
    c.fill(ring, 'copper', 3)
    c.outline()
    return c


def tea():
    c = sheet()
    yy, xx = np.mgrid[0:H, 0:W]
    belly = round_(25, 33, 15, 15)
    c.fill(belly | shape((21, 10), (29, 10), (29, 22), (21, 22)), 'ice', 4)
    c.fill(belly & (yy > 27), 'lilac', np.where(yy > 42, 1, np.where(xx + yy > 66, 1, 2)))
    c.fill(belly & (yy == 27), 'lilac', 4)
    c.fill((round_(25, 35, 5.5, 5.5) & ~round_(28, 33, 4.8, 4.8)), 'amber', 5)       # the moon that was over it when it was made
    for x, y in ((16, 33), (33, 31), (30, 42), (19, 40)):
        c.dot(x, y, C('lilac', 4))
    c.line(14, 29, 14, 36, C('snow', 5)); c.line(15, 25, 18, 21, C('snow', 5)); c.line(22, 12, 22, 20, C('snow', 5))
    solid(c, shape((21, 5), (29, 5), (28, 12), (22, 12)), 'timber', 4, 1)
    solid(c, limb([(20, 15), (30, 15)], (1.3, 1.3)), 'straw', 3, 1)
    solid(c, shape((31, 15), (41, 19), (38, 27), (29, 22)), P, 4, 1)
    c.line(33, 19, 37, 21, C(P, 1)); c.line(32, 21, 36, 23, C(P, 1))
    c.outline()
    return c


def storm():
    c = sheet()
    yy, xx = np.mgrid[0:H, 0:W]
    jar = shape((13, 17), (16, 14), (34, 14), (37, 17), (37, 45), (34, 48), (16, 48), (13, 45))
    c.fill(jar, 'slate', np.where(yy < 30, 1, 2))
    for x, y, r in ((19, 21, 5.5), (26, 19, 6), (32, 22, 4.8), (23, 25, 5)):
        solid(c, round_(x, y, r, r * .8) & jar, 'slate', 3)
    c.fill(shape((27, 26), (22, 35), (26, 35), (23, 44), (32, 32), (27, 32), (31, 26)), 'amber', 5)
    c.line(27, 27, 24, 34, C('snow', 5))
    for x, y in ((17, 32), (34, 31), (18, 39), (33, 40), (29, 42), (20, 44)):
        c.line(x, y, x - 1, y + 2, C('ice', 4))
    c.fill(jar & ~move(jar, -1, -1), 'ice', 2); c.fill(jar & ~move(jar, 1, 1), 'ice', 5)
    c.line(16, 20, 16, 40, C('snow', 5))
    cap = shape((12, 7), (38, 7), (40, 14), (10, 14)) | round_(25, 7, 12, 3)
    solid(c, cap, 'red', 2)
    for x in range(13, 39, 5):
        c.line(x, 9, x - 1, 13, C('red', 1))
    solid(c, limb([(13, 14), (37, 14)], (1.4, 1.4)), 'straw', 3, 1)
    c.outline()
    return c


def hat_top():
    c = sheet()
    solid(c, shape((15, 9), (36, 9), (34, 38), (17, 38)), 'jet', 2, 4)
    c.fill(round_(25.5, 9.5, 10.5, 2.6), 'jet', 3)
    solid(c, shape((16.6, 30), (34.6, 30), (34, 37), (17, 37)), 'red', 2)
    solid(c, round_(25.5, 40, 19, 5) & ~round_(25.5, 36, 9, 2), 'jet', 2)
    c.line(19, 13, 20, 28, C('jet', 4))
    c.outline()
    return c


def hat_cone():
    c = sheet()
    m = shape((26, 9), (40, 41), (11, 41))
    solid(c, m, 'lilac', 2, 4)
    for x, y in ((25, 18), (29, 25), (22, 27), (19, 35), (27, 34), (34, 36)):
        c.fill(round_(x, y, 1.8, 1.8) & m, 'amber', 4)
    solid(c, round_(25.5, 42, 17, 4), P, 4)
    solid(c, round_(26, 8, 4.6, 4.6), P, 4)
    for x in (13, 19, 25, 31, 37):
        c.line(x, 41, x + 1, 44, C(P, 2))
    c.outline()
    return c


def hat_straw():
    c = sheet()
    yy, xx = np.mgrid[0:H, 0:W]
    brim, crown = round_(25, 37, 21, 7.5), round_(25, 27, 12, 11) & (yy < 36) | shape((13, 27), (37, 27), (38, 36), (12, 36))
    for m in (brim, crown):
        solid(c, m, 'straw', 3, 2)
        c.fill(m & ((xx + yy * 2) % 6 == 0), 'straw', 2)
    c.fill(shape((12, 31), (38, 31), (38, 36), (12, 36)), 'blue', 2); c.line(12, 31, 30, 31, C('blue', 3))
    solid(c, shape((34, 33), (45, 41), (41, 44), (33, 36)), 'blue', 2, 1)
    for x in (7, 14, 41):
        c.line(x, 41, x - 2, 44, C('straw', 2))
    c.outline()
    return c


def rumour():
    c = sheet()
    solid(c, shape((7, 22), (39, 12), (43, 25), (11, 35)), P, 4, 3)
    for x, y, r in ((9, 28.5, 6.6), (41, 18.5, 6.6)):
        solid(c, round_(x, y, r * .62, r), P, 3)
        c.fill(round_(x, y, r * .3, r * .55), P, 1)
    c.line(13, 24, 20, 22, C(P, 2)); c.line(31, 19, 37, 17, C(P, 2))
    solid(c, shape((21, 17), (28, 15), (32, 29), (25, 31)), 'red', 2)
    solid(c, limb([(27, 24), (22, 36), (17, 44)], (1.8, 2.2, 2.6)) | limb([(27, 24), (31, 37), (34, 45)], (1.8, 2.2, 2.6)), 'red', 2, 1)
    solid(c, round_(27, 24, 5, 5), 'red', 3)
    c.fill(round_(27, 24, 2.2, 2.2), 'red', 1)
    c.outline()
    return c


def pieces():
    made = {'head_heron': heron(), 'head_hound': hound(), 'head_moon': moon(), 'sail_lilac': sail('lilac', 3), 'sail_amber': sail('amber', 3), 'moth_lantern': moth(),
            'moon_tea': tea(), 'jar': storm(), 'hat_top': hat_top(), 'hat_cone': hat_cone(), 'hat_straw': hat_straw(), 'rumour': rumour()}
    return {name: ([c], {'foot': [W // 2, H - 1]}) for name, c in made.items()}


if __name__ == '__main__':
    pack(FAMILY, pieces())
