"""Mirelle's bank, 3 x 3 (Town.BANK): `python houses_bank.py` packs it as `houses_bank`. Built with masonry.py."""
from houses_hubs import *

STONE = 'moult'
BARS = '''
SSSSSSSSS
SkkkkkkkD
SiGkiGkiD
SiGkiGkiD
SihkiGkiD
SiikiikiD
SiGkihkiD
SiGkiGkiD
SiGkiGkiD
SiikiikiD
SiGkiGkiD
SidkidkiD
SidkidkiD
SkkkkkkkD
SSSSSSSSS
DDDDDDDDD'''.split()
TALL = '''
SSSSSSS
SkkkkkD
SkhGgkD
SkGGgkD
SkGggkD
SkGgdkD
SkkkkkD
SkhGgkD
SkGGgkD
SkGggkD
SkGgdkD
SkkkkkD
SkhGgkD
SkGGgkD
SkGggkD
SkGgdkD
SkgddkD
SkkkkkD'''.split()
SET = '''
....SSSSSS....
..SSkkkkkkSS..
.SkkaaaaaakkS.
.SkaaYYYYyakD.
SkaaYYYYYyyakD
SkaYYWzzYyyakD
SkaYYWzzYyyakD
SkaYYWzzYyyakD
SkaYYWzzYyybkD
SkaYYYYYyyybkD
.SkayyyyyybkD.
.SkkabbbbbkkD.
..SDkkkkkkDD..
....DDDDDD....'''.split()
COIN = '''
....aaaaa....
..aanmmmmbb..
.annmYYYmmmb.
.anmYWWYymmb.
annYWWYYyymmb
anmYWYYYyymmb
anmYYYYyyzmmb
ammmYyyyzmmmb
.ammmyyrRrmb.
.bmmmmrPRRrb.
..bbmmrRRRrr.
....bbbrrr.R.
......R..r.r.
......r......'''.split()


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


def town_bank():
    """Tall for its width, and every stone of it cut: corner stones from the foot to the shoulder, a floor of rooms over the counter, and a stepped
    gable to the street with a coin set in it. Nobody gets an arm through the window below; the door is oak and mostly iron. What hangs by it says
    the rest: a coin, and the seal on the paper that says whose."""
    c, p = plot(3, 3, 53)
    yy, xx = grid_of(c)
    y, cx = p.y, p.door(1)
    dx = np.abs(xx - cx + .5)
    floor, steps = y - 43, [(y - 96, 5), (y - 88, 12), (y - 80, 19), (y - 72, 25)]
    # ---- the slates run back behind the gable: what shows of them between its steps
    front, far, sun, lee = gable_front(c, cx, y - 87, 23, 12, 1.14)
    for m, lit in ((sun, 4.0), (lee, 2.4)):
        tiled(c, m, far, front - yy + 40, lit - far / 24 * .8, 801, 'slate', .6, SLATE)
    # ---- the front, by steps up to its last stone
    face = np.zeros((c.h, c.w), bool)
    for top, half in steps:
        face |= (dx <= half) & (yy >= top)
    face &= yy <= y
    dressed(c, face, 806)
    # ---- the corner stones, a long one on a short one
    for k, r in enumerate(range(y - 13, y - 71, -6)):
        n = 7 - k % 2 * 3
        for a, b, rim in ((cx - 25, cx - 26 + n, cx - 25 + n), (cx + 25 - n, cx + 24, cx + 24 - n)):
            c.rect(a, r, b, r + 5, C(STONE, 5)); c.rect(a, r + 5, b, r + 5, C(STONE, 2)); c.rect(rim, r, rim, r + 5, C(STONE, 3))
    c.shade(face & (xx > cx + 17), -1)
    # ---- a slab on each step, a hair wider than what carries it
    within = 0
    for top, half in steps:
        for a, b in ((cx - half - 2, cx - within - 1), (cx + within, cx + half + 1)):
            c.rect(a, top, b, top + 1, C(STONE, 5)); c.up(a, b, top); c.rect(a + (a < cx), top + 2, b - (b > cx), top + 2, C(STONE, 2))
        c.rect(cx + max(within, 9), top + 1, cx + half + 1, top + 1, C(STONE, 4))
        within = half
    # a string course for the floor above to stand on, and a foot
    c.rect(cx - 26, floor, cx + 25, floor + 1, C(STONE, 5)); c.up(cx - 26, cx + 25, floor); c.rect(cx - 25, floor + 2, cx + 24, floor + 2, C(STONE, 2)); c.rect(cx + 14, floor, cx + 25, floor + 1, C(STONE, 4))
    c.rect(cx - 26, y - 7, cx + 25, y, C(STONE, 3)); c.rect(cx - 26, y - 7, cx + 25, y - 7, C(STONE, 5)); c.rect(cx - 26, y - 2, cx + 25, y, C(STONE, 2))
    c.shade((yy > y - 8) & (yy <= y) & (xx > cx + 17) & (xx <= cx + 25), -1)
    cut = dict(DRESSED, S=C(STONE, 5), D=C(STONE, 2), k=C('iron', 0), i=C('iron', 3))
    window(c, cx - 7, y - 86, SET, key=dict(cut, a=C('gold', 2), b=C('gold', 1), Y=C('gold', 4), W=C('gold', 5), y=C('gold', 3), z=C('gold', 2)))
    for x in (cx - 15, cx + 8):
        window(c, x, floor - len(TALL), TALL, key=cut)
        for side in (x - 4, x + 7):
            shutter(c, side, floor - len(TALL) + 1, len(TALL) - 1, 4, side < x, 'woad'); c.shade((xx >= side) & (xx < side + 4) & (yy > floor - len(TALL)) & (yy < floor), -1)
    window(c, cx - 21, y - 24, BARS, key=cut)
    # ---- the door, two steps up
    d = guard_door(c, cx, y - 4, 'oak')
    x0, top, x1, foot = d
    for r in (top + 9, top + 19):
        c.rect(x0, r, x1, r + 2, C('iron', 2)); c.rect(x0, r, x1, r, C('iron', 4)); c.rect(x0, r + 2, x1, r + 2, C('iron', 0))
        for x in range(x0 + 2, x1, 4):
            c.dot(x, r + 1, C('iron', 5))
    c.rect(cx + 3, top + 13, cx + 5, top + 17, C('flame', 2)); c.rect(cx + 3, top + 13, cx + 4, top + 13, C('flame', 3)); c.rect(cx + 4, top + 15, cx + 4, top + 16, INK)
    for k, (r, half) in enumerate(((y - 5, 13), (y - 2, 16))):
        c.rect(cx - half, r, cx + half - 1, r + 2, C(STONE, 4)); c.rect(cx - half, r, cx + half - 1, r, C(STONE, 5)); c.rect(cx - half, r + 2, cx + half - 1, r + 2, C(STONE, 1))
        c.rect(cx + half - 1, r, cx + half - 1, r + 2, C(STONE, 2))
    # ---- what hangs by it
    c.rect(cx + 11, y - 33, cx + 26, y - 32, C('iron', 1)); c.rect(cx + 11, y - 33, cx + 25, y - 33, C('iron', 3)); c.line(cx + 11, y - 27, cx + 16, y - 32, C('iron', 1))
    for x in (cx + 16, cx + 22):
        c.dot(x, y - 31, C('iron', 3)); c.dot(x, y - 30, C('iron', 1))
    stuck(c, cx + 12, y - 30, COIN, {'a': C('gold', 4), 'b': C('gold', 2), 'm': C('woad', 1), 'n': C('woad', 2), 'Y': C('gold', 4), 'W': C('gold', 5), 'y': C('gold', 3), 'z': C('gold', 2),
                                       'r': C('red', 1), 'R': C('red', 2), 'P': C('red', 4)})
    lamp = hang(c, cx - 11, y - 38, TURRET, TURRET_KEY, left=True)
    return done(c, p, d, [], lamp)


def raised_town_bank():
    """As far as the masons have got: cut stone to the height of the door, two floors of poles and boards to go on from, the next blocks waiting."""
    from ruins import close, ladder, pale, standing
    c, p = plot(3, 3, 53)
    yy, xx = grid_of(c)
    c.gaps, c.dim, c.flat = (), np.zeros((c.h, c.w), bool), np.zeros((c.h, c.w), bool)
    y, cx = p.y, p.door(1)
    for x in (cx - 20, cx + 17):                                              # the poles behind, and what they carry
        pale(c, x, y - 94, x, y - 10, 3, True)
    for r in (y - 79, y - 46):
        pale(c, cx - 26, r, cx + 24, r, 3, True)
    up = np.where(xx < cx - 17, 34, np.where(xx < cx - 9, 26, np.where(xx < cx + 9, 0, np.where(xx < cx + 16, 26, 18))))
    wall = (xx >= cx - 25) & (xx <= cx + 24) & (yy <= y) & (yy > y - up)
    c.fill((np.abs(xx - cx + .5) < 10) & (yy > y - 26) & (yy <= y), 'earth', np.where(yy > y - 6, 2, 0))
    dressed(c, wall, 806)
    c.shade(wall & (xx > cx + 17), -1); c.fill(wall & ~move(wall, 0, 1), STONE, 5)
    c.rect(cx - 26, y - 7, cx - 10, y, C(STONE, 3)); c.rect(cx - 26, y - 7, cx - 10, y - 7, C(STONE, 5)); c.rect(cx + 9, y - 7, cx + 25, y, C(STONE, 3)); c.rect(cx + 9, y - 7, cx + 25, y - 7, C(STONE, 5))
    c.outline()
    def boards(one):
        for r in (y - 63, y - 30):
            pale(one, cx - 27, r, cx + 26, r, 4)
        for x in (cx - 27, cx + 24):
            pale(one, x, y - 90, x, y, 3)
    def blocks(one):
        for a, b in ((cx - 24, y), (cx - 13, y), (cx - 19, y - 7), (cx + 4, y - 64)):
            one.rect(a, b - 6, a + 10, b, C(STONE, 4)); one.rect(a, b - 6, a + 10, b - 5, C(STONE, 5)); one.rect(a, b, a + 10, b, C(STONE, 1)); one.rect(a + 10, b - 5, a + 10, b, C(STONE, 2))
    standing(c, boards); standing(c, blocks)
    ladder(c, cx - 11, y - 31, y - 73, -.16); ladder(c, cx + 10, y, y - 40)
    close(c, p)
    return c, p.facts()


if __name__ == '__main__':
    pack('houses_bank', {f.__name__: f() for f in (town_bank, raised_town_bank)})
