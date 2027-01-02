"""Mirelle's bank, 3 x 3 (Town.BANK): `python houses_bank.py` packs it as `houses_bank`. Built with masonry.py."""
from houses_hubs import *

STONE = 'moult'
BARS = '''
SSSSSSSSSSS
SkkkkkkkkkD
SkiGkiGkikD
SkiGkiGkikD
SkihkiGkikD
SkiikiikikD
SkiGkihkikD
SkiGkiGkikD
SkiGkiGkikD
SkiikiikikD
SkiGkiGkikD
SkidkidkikD
SkidkidkikD
SkkkkkkkkkD
SSSSSSSSSSS
DDDDDDDDDDD'''.split()
ROUND = '''
...SSSSS...
..SkkkkkD..
.SkgGkgdkD.
SkgGGkGgdkD
SkGhGkGGgkD
SkkkkkkkkkD
SkgGGkGggkD
SkdgGkGgdkD
.SkdgkgdkD.
..SkkkkkD..
...DDDDD...'''.split()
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
    """Tall for its width, and every stone of it cut: a stepped gable to the street, one window that nobody gets an arm through, an oak door that
    is mostly iron. What hangs by it says it all: a coin, and the seal on the paper that says whose."""
    c, p = plot(3, 3, 27)
    yy, xx = grid_of(c)
    y, cx = p.y, p.door(1)
    dx = np.abs(xx - cx + .5)
    # ---- the slates run back behind the gable
    front, far, sun, lee = gable_front(c, cx, 18, 24, 12, .98)
    for m, lit in ((sun, 4.4), (lee, 2.6)):
        tiled(c, m, far, front - yy + 40, lit - far / 24 * .8, 801, 'slate', .6, SLATE)
    c.rect(cx - 1, 6, cx, 7, C('slate', 5))
    # ---- the front, by steps up to its last stone
    steps = [(14, 4), (20, 10), (26, 16), (32, 22), (38, 25)]
    face = np.zeros((c.h, c.w), bool)
    for top, half in steps:
        face |= (dx <= half) & (yy >= top)
    face &= yy <= y
    dressed(c, face, 802)
    c.shade(face & (xx > cx + 17), -1)
    cap = face & ~move(face, 0, 1)
    c.fill(cap, STONE, 5); c.fill(move(cap, 0, 1) & face, STONE, np.where(xx < cx + 8, 5, 4)); c.fill(move(cap, 0, 2) & face, STONE, 2)
    # a string course, and a foot to stand on
    c.rect(cx - 25, 43, cx + 24, 44, C(STONE, 5)); c.rect(cx - 25, 45, cx + 24, 45, C(STONE, 2)); c.rect(cx + 14, 43, cx + 24, 44, C(STONE, 4))
    c.rect(cx - 26, y - 7, cx + 25, y, C(STONE, 3)); c.rect(cx - 26, y - 7, cx + 25, y - 7, C(STONE, 5)); c.rect(cx - 26, y - 2, cx + 25, y, C(STONE, 2))
    c.shade((yy > y - 8) & (yy <= y) & (xx > cx + 17) & (xx <= cx + 25), -1)
    window(c, cx - 6, 24, ROUND, key=dict(DRESSED, S=C(STONE, 5), D=C(STONE, 2), k=C('iron', 0)))
    window(c, cx - 24, y - 24, BARS, key=dict(DRESSED, S=C(STONE, 5), D=C(STONE, 2), i=C('iron', 3), k=C('iron', 0)))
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
    """As far as the masons have got: cut stone to the height of the door, poles and boards to go on from, the next blocks waiting."""
    from ruins import close, ladder, pale, standing
    c, p = plot(3, 3, 27)
    yy, xx = grid_of(c)
    c.gaps, c.dim, c.flat = (), np.zeros((c.h, c.w), bool), np.zeros((c.h, c.w), bool)
    y, cx = p.y, p.door(1)
    for x in (cx - 20, cx + 17):                                              # the poles behind, and what they carry
        pale(c, x, y - 62, x, y - 10, 3, True)
    pale(c, cx - 26, y - 46, cx + 24, y - 46, 3, True)
    up = np.where(xx < cx - 17, 34, np.where(xx < cx - 9, 26, np.where(xx < cx + 9, 0, np.where(xx < cx + 16, 26, 18))))
    wall = (xx >= cx - 25) & (xx <= cx + 24) & (yy <= y) & (yy > y - up)
    c.fill((np.abs(xx - cx + .5) < 10) & (yy > y - 26) & (yy <= y), 'earth', np.where(yy > y - 6, 2, 0))
    dressed(c, wall, 802)
    c.shade(wall & (xx > cx + 17), -1); c.fill(wall & ~move(wall, 0, 1), STONE, 5)
    c.rect(cx - 26, y - 7, cx - 10, y, C(STONE, 3)); c.rect(cx - 26, y - 7, cx - 10, y - 7, C(STONE, 5)); c.rect(cx + 9, y - 7, cx + 25, y, C(STONE, 3)); c.rect(cx + 9, y - 7, cx + 25, y - 7, C(STONE, 5))
    c.outline()
    def boards(one):
        pale(one, cx - 27, y - 30, cx + 26, y - 30, 4)
        for x in (cx - 27, cx + 24):
            pale(one, x, y - 58, x, y, 3)
    def blocks(one):
        for a, b in ((cx - 24, y), (cx - 13, y), (cx - 19, y - 7)):
            one.rect(a, b - 6, a + 10, b, C(STONE, 4)); one.rect(a, b - 6, a + 10, b - 5, C(STONE, 5)); one.rect(a, b, a + 10, b, C(STONE, 1)); one.rect(a + 10, b - 5, a + 10, b, C(STONE, 2))
    standing(c, boards); standing(c, blocks)
    ladder(c, cx + 10, y, y - 40)
    close(c, p)
    return c, p.facts()


if __name__ == '__main__':
    pack('houses_bank', {f.__name__: f() for f in (town_bank, raised_town_bank)})
