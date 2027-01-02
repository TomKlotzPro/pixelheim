"""What woodcutting leaves about (features/trade_wood/): a log seen from its end, of each wood, for the stack in Gudrun's yard;
the peg Bertil marks a young tree's place with; the board on his fence, where he counts what fell on it; and what the
trade's page keeps of two bridges: a sheep's bell with her wool in its strap, and the fare box of a ferry. And what joinery
does (features/trade_joinery/, Yards): Gudrun's trestle, the props under the wall by the bakery and its new beam, the hall's door.
And the forge: Bram's plough before its new share and after, the guard's ten spears, whose marks are on the lintel."""
import sys
from things_village import *
from field_things import ribboned, skeins

ENDS = {'ash': ('khaki', 'straw', 3), 'oak': ('timber', 'timber', 4), 'fir': ('russet', 'straw', 3), 'yew': ('russet', 'ember', 3), 'burnt': ('cinder', 'cinder', 3)}


def end(kind):
    bark, heart, tone = ENDS[kind]
    c = Cel(13, 13)
    yy, xx = np.mgrid[-1:12, -1:12]
    d = np.hypot(xx - 5, yy - 5)
    c.fill(d < 4.6, bark, 2)
    c.fill((d < 4.6) & (xx + yy < 8), bark, 4)
    pale = ('straw', 4) if kind != 'burnt' else ('cinder', 2)
    c.fill(d < 3.4, *pale)
    c.fill((d < 3.4) & (xx + yy < 9), pale[0], pale[1] + 1)
    c.fill((d > 1.6) & (d < 2.4) & (xx + yy > 9), pale[0], pale[1] - 1)
    c.rect(5, 6, 6, 7, C(heart, tone)); c.line(7, 5, 9, 3, C(pale[0], pale[1] - 1))
    ink(c)
    return c, dict(foot=[6, 11])


def peg():
    """A hazel peg, its top chalked, a red thread round it."""
    c = Cel(9, 15)
    c.rect(3, 4, 5, 11, C('timber', 3)); c.rect(3, 4, 3, 11, C('timber', 4)); c.rect(5, 5, 5, 11, C('timber', 2))
    c.rect(3, 2, 5, 4, C('ivory', 4)); c.dot(5, 4, C('ivory', 3)); c.dot(4, 12, C('timber', 2))
    c.rect(3, 6, 5, 6, C('ember', 3)); c.dot(6, 7, C('ember', 2)); c.dot(6, 8, C('ember', 2))
    ink(c)
    return c, dict(foot=[4, 12])


def tally():
    """Three boards on two stakes. What is chalked on them is the game's (FelledLayer)."""
    c = Cel(38, 30)
    for x in (5, 30):
        c.rect(x, 4, x + 2, 27, C('timber', 2)); c.rect(x, 4, x, 27, C('timber', 4))
    for y, t in ((5, 3), (11, 2), (17, 3)):
        c.rect(2, y, 35, y + 5, C('cocoa', t)); c.rect(2, y, 35, y, C('cocoa', t + 1)); c.rect(2, y + 5, 35, y + 5, C('cocoa', max(t - 1, 0)))
        for x in (6, 31):
            c.dot(x, y + 2, C('ivory', 3))
    c.line(13, 8, 18, 8, C('cocoa', 2)); c.line(23, 14, 27, 14, C('cocoa', 1)); c.line(10, 20, 14, 20, C('cocoa', 2))
    ink(c)
    return c, dict(foot=[18, 27])


def bell():
    """A sheep's bell on its strap, a tuft of wool caught in the buckle."""
    c = Cel(25, 24)
    yy, xx = np.mgrid[:24, :25]
    d = np.hypot((xx - 11) / 1.25, yy - 8)
    c.fill((d < 6.4) & (d > 4.2) & (yy < 12), 'russet', 2)
    c.fill((d < 6.4) & (d > 5.4) & (yy < 9), 'russet', 4)
    for y, half in enumerate((2, 3, 4, 4, 4, 5, 5, 6)):
        c.rect(11 - half, 12 + y, 11 + half, 12 + y, C('oldgold', 3))
        c.rect(11 - half, 12 + y, 11 - half + 2, 12 + y, C('oldgold', 5)); c.rect(11 + half - 1, 12 + y, 11 + half, 12 + y, C('oldgold', 1))
    c.rect(5, 19, 17, 19, C('oldgold', 2)); c.rect(9, 10, 13, 11, C('oldgold', 4)); c.rect(10, 20, 12, 21, C('iron', 3))
    for x, y, r, t in ((17, 8, 3.2, 3), (19, 6, 2.4, 4), (16, 5, 2.4, 4), (18, 9, 1.6, 2)):
        c.fill(np.hypot(xx - x, yy - y) < r, 'ivory', t)
    c.dot(16, 4, C('ivory', 5)); c.dot(19, 5, C('ivory', 5)); c.dot(15, 9, C('ivory', 2))
    ink(c)
    return c, dict(foot=[11, 21])


def farebox():
    """A ferry's fare box, its slot worn; before it the coin, and the paper it was twisted in."""
    c = Cel(28, 24)
    c.rect(4, 6, 20, 18, C('oak', 2)); c.rect(4, 6, 6, 18, C('oak', 3)); c.rect(19, 7, 20, 18, C('oak', 1))
    c.rect(3, 3, 21, 7, C('oak', 4)); c.rect(3, 3, 21, 3, C('oak', 5)); c.rect(3, 7, 21, 7, C('oak', 1))
    c.rect(9, 5, 15, 5, C('jet', 1)); c.rect(8, 5, 8, 5, C('oak', 3))
    for x in (4, 20):
        c.rect(x, 9, x, 17, C('iron', 3))
    c.rect(10, 10, 14, 14, C('iron', 3)); c.rect(10, 10, 14, 10, C('iron', 5)); c.rect(12, 12, 12, 13, C('jet', 1))
    c.line(4, 15, 9, 15, C('oak', 1)); c.line(15, 17, 19, 17, C('oak', 1))
    for y, (a, b) in enumerate(((20, 23), (18, 25), (18, 25), (19, 24))):
        c.rect(a, 17 + y, b, 17 + y, C('ivory', 4 if y < 2 else 3))
    c.dot(25, 16, C('ivory', 5)); c.dot(18, 16, C('ivory', 5)); c.dot(21, 17, C('ivory', 3))
    c.rect(20, 18, 23, 20, C('gilt', 3)); c.rect(20, 18, 21, 18, C('gilt', 5)); c.dot(23, 20, C('gilt', 2))
    ink(c)
    return c, dict(foot=[13, 20])


def quilt():
    """Maren's, airing over a rail by her door (tale_sewing_3.json): a square from every house, and the red one where she can see it from her window."""
    c = Cel(45, 32)
    for x in (4, 36): c.rect(x, 6, x + 2, 29, C('timber', 3)); c.rect(x, 6, x, 29, C('timber', 4)); c.rect(x + 2, 6, x + 2, 29, C('timber', 1))
    c.rect(1, 6, 41, 8, C('timber', 3)); c.rect(1, 6, 41, 6, C('timber', 5)); c.rect(1, 8, 41, 8, C('timber', 1))
    def cloth(n):
        every = [('woad', 3), ('ivory', 4), ('straw', 3), ('moss', 3), ('lilac', 1), ('rust', 3), ('fen', 3), ('ivory', 3), ('petal', 2), ('water', 3)]
        for j in range(5):
            for i in range(7):
                x, y = 7 + i * 4, 4 + j * 4 + (i in (2, 3)) + (i == 5); ramp, t = ('red', 2) if (i, j) == (2, 2) else every[(i * 7 + j * 3) % len(every)]; t -= (i == 6)
                n.rect(x, y, x + 3, y + 3, C(ramp, t)); n.rect(x, y, x + 3, y, C(ramp, min(t + 1, 5))); n.rect(x + 3, y + 1, x + 3, y + 3, C(ramp, max(t - 1, 0)))
                if j == 1: n.rect(x, y, x + 3, y, C(ramp, max(t - 1, 0)))
    lay(c, cloth); whole = Cel(47, 35); whole.put(c, 1, 2); ink(whole)
    return whole, dict(foot=[22, 31])


def trestle():
    """Two pairs of legs, a plank as thick as a hand, a pale board on it with her plane where she left it, and what came off it."""
    c = Cel(45, 37)
    def legs(n):
        for a, b, t in ((9, 5, 3), (11, 15, 2), (29, 25, 3), (31, 35, 2)):
            for k in range(3):
                n.line(a + k, 18, b + k, 32, C('timber', t + (k == 0) - (k == 2)))
        for a, b in ((8, 14), (28, 34)):
            n.rect(a, 25, b, 26, C('timber', 2)); n.rect(a, 25, b, 25, C('timber', 3))
    lay(c, legs, line=('cocoa', 0))
    def plank(n):
        n.rect(3, 14, 38, 18, C('oak', 3)); n.rect(3, 14, 38, 14, C('oak', 5)); n.rect(3, 15, 38, 15, C('oak', 4)); n.rect(3, 18, 38, 18, C('oak', 1))
        for x in (11, 30):
            n.rect(x, 15, x + 1, 16, C('oak', 2))
        n.rect(3, 15, 4, 18, C('oak', 2))
    lay(c, plank, line=('cocoa', 0))
    def board(n):
        n.rect(5, 10, 41, 13, C('pale', 4)); n.rect(5, 10, 41, 10, C('pale', 5)); n.rect(5, 13, 41, 13, C('pale', 2)); n.rect(24, 11, 40, 11, C('pale', 3)); n.rect(28, 12, 37, 12, C('pale', 3))
    lay(c, board, line=('cocoa', 0))
    def plane(n):
        n.rect(15, 6, 26, 9, C('chestnut', 3)); n.rect(15, 6, 26, 6, C('chestnut', 5)); n.rect(15, 9, 26, 9, C('chestnut', 1)); n.rect(16, 4, 17, 5, C('chestnut', 4)); n.line(23, 5, 25, 2, C('chestnut', 4)); n.line(24, 5, 26, 2, C('chestnut', 2)); n.line(20, 5, 21, 3, C('iron', 5))
    lay(c, plane, line=('cocoa', 0))
    for x, y in ((18, 31), (22, 32), (20, 29), (37, 32), (4, 32)):
        c.map(x, y, ['.55', '54.', '.3.'], {'5': C('pale', 5), '4': C('pale', 4), '3': C('pale', 2)})
    c.map(13, 7, ['.5', '54', '5.'], {'5': C('pale', 5), '4': C('pale', 3)})
    ink(c)
    return c, dict(foot=[20, 33])


def props():
    """Nine years: two fir poles against a wall, wedged, and her string down beside it, to see whether it has moved. It has."""
    c = Cel(47, 69)
    def plate(n):
        n.rect(38, 8, 42, 40, C('timber', 3)); n.rect(38, 8, 38, 40, C('timber', 4)); n.rect(42, 8, 42, 40, C('timber', 1))
        for y in (12, 24, 36):
            n.dot(40, y, C('iron', 4))
    lay(c, plate, line=('cocoa', 0))
    def pole(x0, y0, x1, y1, tone):
        def draw(n):
            for k, t in enumerate((tone + 1, tone, tone, tone - 1)):
                n.line(x0 + k, y0, x1 + k, y1, C('russet', t))
            for s in range(3):
                q = .25 + s * .26
                n.dot(round(x0 + (x1 - x0) * q) + 1, round(y0 + (y1 - y0) * q), C('russet', 1))
        return draw
    lay(c, pole(17, 62, 35, 30, 3), line=('cocoa', 0))
    lay(c, pole(5, 63, 35, 13, 3), line=('cocoa', 0))
    for x, y in ((3, 63), (15, 63)):                                          # the wedges
        lay(c, lambda n: (n.rect(x, y, x + 8, y + 1, C('pale', 3)), n.rect(x + 2, y - 1, x + 8, y - 1, C('pale', 4))), line=('cocoa', 0))
    c.rect(11, 46, 15, 48, C('madder', 3)); c.rect(11, 46, 15, 46, C('madder', 4)); c.line(11, 49, 9, 53, C('madder', 3)); c.line(12, 49, 11, 52, C('madder', 2))    # a rag, so that nobody walks into it twice
    c.line(32, 6, 32, 37, C('ivory', 4)); c.rect(32, 5, 38, 6, C('timber', 4)); c.map(30, 38, ['.ggg.', 'GggGd', '.Gdd.', '..d..'], {'g': C('oldgold', 5), 'G': C('oldgold', 3), 'd': C('oldgold', 1)})
    ink(c)
    return c, dict(foot=[30, 64])


def beam():
    """Oak, and straight: across the bakery's front, and down to the ground at the corner that wanted it."""
    c = Cel(77, 43)
    yy, xx = np.mgrid[:43, :77]
    def post(n):
        n.rect(5, 6, 9, 39, C('pale', 3)); n.rect(5, 6, 5, 39, C('pale', 5)); n.rect(6, 6, 7, 39, C('pale', 4)); n.rect(9, 6, 9, 39, C('pale', 1))
        for a, b in ((10, 17), (24, 33)):
            n.line(7, a, 7, b, C('pale', 3))
    lay(c, post, line=('cocoa', 0))
    def across(n):
        n.rect(1, 2, 74, 6, C('pale', 3)); n.rect(1, 2, 74, 2, C('pale', 5)); n.rect(1, 3, 74, 4, C('pale', 4)); n.rect(1, 6, 74, 6, C('pale', 1))
        for a, b, y in ((12, 24, 4), (30, 47, 3), (52, 66, 4), (18, 30, 5), (58, 70, 5)):
            n.line(a, y, b, y, C('pale', 3))
        for x in (7, 27, 49, 70):
            n.rect(x, 3, x + 1, 4, C('cocoa', 1)); n.dot(x, 3, C('cocoa', 3))
    lay(c, across, line=('cocoa', 0))
    return c, dict(foot=[38, 40])


def hall_door():
    """Pale oak, round at the top, a sheaf carved where a hand goes. Its hinges are oiled by nobody: they needn't be."""
    c = Cel(21, 31)
    yy, xx = np.mgrid[:31, :21]
    out = (np.abs(xx - 10) <= 8.5) & (yy <= 28) & (yy >= 2 + np.round((np.abs(xx - 10) / 8.5) ** 2.4 * 6))
    c.fill(out, 'pale', 3)
    for x in range(3, 18, 3):
        c.fill(out & (xx == x), 'pale', 2); c.fill(out & (xx == x + 1), 'pale', 4)
    c.fill(out & ~move(out, 1, 0), 'pale', 5); c.fill(out & ~move(out, 0, 1), 'pale', 5); c.fill(out & ~move(out, -1, 0), 'pale', 1); c.fill(out & (yy == 28), 'pale', 1)
    for y in (9, 22):
        c.rect(3, y, 16, y + 1, C('pale', 3)); c.rect(3, y, 16, y, C('pale', 5)); c.rect(3, y + 1, 16, y + 1, C('pale', 1)); c.rect(2, y, 5, y, C('iron', 4)); c.rect(2, y + 1, 5, y + 1, C('iron', 2))
    c.map(7, 12, ['.5.5.5.', '5.535.5', '.5.3.5.', '..535..', '...2...', '..222..', '...2...', '..2.2..'], {'5': C('pale', 5), '3': C('pale', 2), '2': C('pale', 1)})
    c.rect(15, 16, 16, 17, C('gilt', 3)); c.dot(15, 16, C('gilt', 5))
    ink(c)
    return c, dict(foot=[10, 28])


def plough(new):
    """Bram's. The stone it met is where he can keep an eye on it. `new`, with a share that will go through clay like a spoon."""
    c = Cel(47, 31)
    yy, xx = np.mgrid[:31, :47]
    def stone(n):
        m = np.hypot((xx - 39) / 1.25, yy - 24) < 3.6
        n.fill(m, 'silver', 2); n.fill(m & (xx + yy < 62), 'silver', 4); n.fill(m & (yy > 25), 'silver', 1)
    lay(c, stone, line=('ink', 0))
    def handles(n):
        for dx, t in ((3, 2), (0, 4)):
            for k in range(2):
                n.line(20 + dx, 17 + k, 31 + dx, 4 + k, C('timber', t - k)); n.line(31 + dx, 4 + k, 35 + dx, 3 + k, C('timber', t - k))
    lay(c, handles, line=('cocoa', 0))
    def wheel(n):
        d = np.hypot(xx - 7, yy - 20)
        n.fill((d < 5.4) & (d > 3.2), 'timber', 3); n.fill((d < 5.4) & (d > 3.2) & (xx + yy < 26), 'timber', 4); n.rect(7, 16, 7, 24, C('timber', 2)); n.rect(3, 20, 11, 20, C('timber', 2)); n.rect(6, 19, 8, 21, C('iron', 3))
    lay(c, wheel, line=('cocoa', 0))
    def beam(n):
        for k, t in enumerate((5, 4, 2)):
            n.line(6, 14 + k, 25, 15 + k, C('timber', t))
        n.rect(14, 12, 15, 22, C('iron', 3)); n.rect(14, 12, 14, 22, C('iron', 4))                                                    # the knife before the share
    lay(c, beam, line=('cocoa', 0))
    def share(n):
        if new:
            n.fill(((xx >= 17) & (xx <= 30) & (yy >= 18) & (yy <= 26) & (yy >= 18 + (30 - xx) * .0) & (yy - 26 <= 0) & (yy >= 26 - (xx - 15) * .9)), 'iron', 4)
            n.line(17, 25, 26, 18, C('iron', 5)); n.line(18, 25, 27, 18, C('iron', 5)); n.rect(17, 26, 30, 26, C('iron', 2)); n.rect(28, 19, 30, 25, C('iron', 3)); n.dot(26, 21, C('iron', 2)); n.dot(27, 23, C('iron', 2))
        else:
            n.fill(((xx >= 17) & (xx <= 30) & (yy >= 18) & (yy <= 26) & (yy >= 26 - (xx - 15) * .9)) & ~(np.hypot(xx - 18, yy - 25) < 4) & ~(np.hypot(xx - 23.5, yy - 27) < 2.2), 'rust', 2)
            n.line(21, 22, 26, 18, C('rust', 3)); n.rect(28, 19, 30, 25, C('rust', 1)); n.dot(26, 21, C('rust', 0)); n.dot(27, 23, C('rust', 0))
    lay(c, share, line=('ink', 0))
    if new:
        c.map(20, 20, ['.5.', '555', '.5.'], {'5': C('ivory', 5)})
    ink(c)
    return c, dict(foot=[21, 26])


def spears():
    """Ten, all alike, on a rail. Hilda still looks for the first."""
    c = Cel(54, 46)
    def rack(n):
        for x in (4, 47):
            n.rect(x, 16, x + 2, 42, C('timber', 3)); n.rect(x, 16, x, 42, C('timber', 4)); n.rect(x + 2, 16, x + 2, 42, C('timber', 1))
        n.rect(2, 41, 8, 42, C('timber', 2)); n.rect(45, 41, 51, 42, C('timber', 2)); n.rect(6, 37, 47, 39, C('timber', 3)); n.rect(6, 37, 47, 37, C('timber', 4))
    lay(c, rack, line=('cocoa', 0))
    def spear(x):
        def draw(n):
            n.rect(x, 11, x, 37, C('pale', 3)); n.map(x - 1, 2, ['.5.', '.5.', '.5.', '554', '554', '554', '554', '.4.', '.3.'], {'5': C('iron', 5), '4': C('iron', 4), '3': C('iron', 2)})
            n.rect(x, 11, x, 12, C('madder', 3))
        return draw
    for i in range(10):
        lay(c, spear(9 + i * 4), line=('ink', 0))
    def rail(n):
        n.rect(3, 21, 50, 23, C('timber', 4)); n.rect(3, 21, 50, 21, C('timber', 5)); n.rect(3, 23, 50, 23, C('timber', 2))
    lay(c, rail, line=('cocoa', 0))
    ink(c)
    return c, dict(foot=[27, 42])


def marks(both):
    """Burnt in the lintel of the forge: a hammer, and with time a letter beside it. Beside: she measured."""
    c = Cel(25, 11)
    c.rect(2, 2, 22, 8, C('timber', 4)); c.rect(2, 2, 22, 2, C('timber', 5)); c.rect(2, 8, 22, 8, C('timber', 2)); c.rect(2, 3, 2, 8, C('timber', 3))
    c.map(5, 3, ['kkkk', 'kkkk', '.kk.', '.kk.', '.kk.'], {'k': C('cocoa', 0)})
    if both:
        c.map(13, 3, ['kkkkkkk', 'k.k.k.k', 'k..k..k', 'k.....k', 'kkkkkkk'], {'k': C('cocoa', 0)})
    ink(c)
    return c, dict(foot=[12, 32], over=True)  # the door's own


if __name__ == '__main__':
    pack('wood_things', {**{'end_' + kind: end(kind) for kind in ENDS}, 'peg': peg(), 'tally': tally(), 'bell': bell(), 'farebox': farebox(),
                         'trade_trestle': trestle(), 'trade_props': props(), 'trade_beam': beam(), 'trade_door': hall_door(), 'trade_quilt': quilt(), 'trade_sheaf': ribboned(), 'trade_skeins': skeins(),
                         'trade_plough': plough(False), 'trade_plough_new': plough(True), 'trade_spears': spears(), 'trade_mark': marks(False), 'trade_marks': marks(True)}, sys.argv[1] if len(sys.argv) > 1 else WORLD)
