"""What the fields have about them (features/trade_fields/): the hare that keeps one stroke ahead of the scythe, the quail whose
roof is one tuft of the wheat and the five that follow her, Bram's scythe against the fence, a sheaf with a ribbon over the
bakery's door, skeins of the white ewe's wool to dry at Mira's corner, a peg of the strip sown by the road and its flowers.

python -B field_things.py [folder]: packs assets/world/field_things.png and .json."""
import sys
from things_village import *
from fields import sheaf
from trees import trim

FUR = {'H': C('russet', 5), 'h': C('russet', 4), 'b': C('russet', 3), 'd': C('russet', 2), 'D': C('cocoa', 1), 'w': C('plaster', 4), 'W': C('plaster', 5), 'p': C('russet', 3), 'k': INK}
HARE = {
    'hare_ears': ('''
.D...D.
.H...H.
.Hp.Hp.
.hp.hp.
.hpbhb.
..hHhb.''', '''
.......
.....D.
DH..HH.
.Hh.hp.
..hbhb.
..hHhb.'''),
    'hare_sit': ('''
....D..D...
....Hb.Hb..
....Hp.Hp..
....hp.hp..
....hbhb...
....HHHh...
...HHkHHh..
...hhHHww..
..bhhhww...
.bhhhhhw...
.bhhhhbhw..
.bhhhbbhw..
wbbhhbhhw..
.bddd.hhh..''',),
    'hare_run': ('''
.......DbbH...........
.........DbHHh........
...bbhhhhhhhHkHh......
.wbhhhhhhhhhhHHww.....
.bhhhhhhhhhhww........
bhhhhb....whhhhh......
.hb...........hhb.....''', '''
......Db..............
.......DHbHHh.........
....bhhhhhHHkHh.......
..wbhhhhhhhhHHww......
..bhhhhhhhhww.........
...bhhhbwhhb..........
.....hhb.hb...........
......hb..............''', '''
.......D.D............
.......bHbH...........
.....bhhhHHHh.........
...bhhhhhhHkHw........
..whhhhhhhhww.........
...bhhhbhhw...........
....bhhhhb............
.....hhhb.............''', '''
......DbDb............
........bHHHh.........
....bhhhhhHHkHh.......
..wbhhhhhhhhHww.......
..bhhhhhhhhhw.........
.bhhb..whhhhb.........
bh........hhb.........'''),
}
PLUME = {'H': C('khaki', 5), 'h': C('khaki', 4), 'b': C('timber', 3), 'd': C('timber', 2), 'D': C('timber', 1), 'w': C('plaster', 5), 'o': C('russet', 4), 't': C('gilt', 2), 'k': INK, 'y': C('straw', 4), 'Y': C('straw', 4)}
QUAIL = {
    'quail_up': ('''
..dd...
.dwbd..
.hkhbo.
.hwwh..
.bHhb..
bHbHbb.
dbHbbd.''',),
    'quail': ('''
......dd...
.....dwbd..
.....hkhbo.
..bbbhwwh..
.bHbHbHhb..
bdbHbHbhw..
dbdbdbhhw..
.ddbbhhw...
....t.t....''', '''
...........
......dd...
.....dwbd..
..bbbhkhbo.
.bHbHbwwh..
bdbHbHbhw..
dbdbdbhhw..
.ddbbhhw...
.....tt....'''),
    'quail_chick': ('''
..dy..
.ykyt.
dyYd..
ydyy..
.t.t..''', '''
......
..dy..
dykyt.
ydYy..
..tt..'''),
}


def drawn(rows, key):
    rows = rows.strip('\n').split('\n')
    c = Cel(max(map(len, rows)) + 4, len(rows) + 4)
    c.map(2, 2, rows, key)
    ink(c)
    return c


def beasts(table, key):
    """Each with its frames of one size, its feet on one line."""
    out = {}
    for name, all_of in table.items():
        cels = [drawn(rows, key) for rows in all_of]
        wide, high = max(c.w for c in cels), max(c.h for c in cels)
        frames = []
        for c in cels:
            frames.append(Cel(wide, high)); frames[-1].put(c, 0, high - c.h)
        out[name] = (frames, dict(foot=[wide // 2, high - 2]))
    return out


def roomy(c, x, y):
    """With one empty pixel more all round."""
    out = Cel(c.w + 2, c.h + 2); out.put(c, 1, 1)
    return out, dict(foot=[x + 1, y + 1])


def scythe():
    """Older than the fence it leans on: two grips, each worn to somebody's hand."""
    c = Cel(30, 40)
    for w, t in ((0, 4), (1, 2)):
        c.line(8 + w, 37, 12 + w, 22, C('timber', t)); c.line(12 + w, 22, 21 + w, 5, C('timber', t))
    for x, y in ((13, 21), (17, 13)):
        c.rect(x - 4, y, x - 1, y, C('timber', 5)); c.rect(x - 4, y + 1, x - 1, y + 1, C('timber', 2))
    for i in range(19):                                                     # the blade, a long breath of steel
        f = i / 18
        y = 4 + round(f * f * 9)
        thick = 3 if f < .6 else 2 if f < .9 else 1
        c.dot(21 - i, y, C('iron', 5))
        for k in range(1, thick):
            c.dot(21 - i, y + k, C('iron', 3 if k == 1 else 2))
    c.rect(20, 3, 23, 6, C('iron', 2)); c.dot(20, 3, C('iron', 4))
    ink(c)
    return roomy(c, 9, 37)


def ribboned():
    """The first sheaf of the field one can see from her oven."""
    c = Cel(24, 30)
    sheaf(c, 12, 27, 0, 19)
    for x0, y0, x1, y1 in ((9, 17, 15, 17), (9, 18, 15, 18)):
        c.line(x0, y0, x1, y1, C('red', 3 if y0 == 17 else 2))
    c.line(10, 19, 8, 24, C('red', 3)); c.line(13, 19, 15, 23, C('red', 2)); c.dot(11, 16, C('red', 4)); c.dot(13, 16, C('red', 4))
    ink(c)
    return roomy(c, 12, 28)


def skeins():
    """Three skeins of white on a rail. It was all one sheep."""
    c = Cel(38, 34)
    for x in (4, 31):
        c.rect(x, 4, x + 2, 31, C('timber', 3)); c.rect(x, 4, x, 31, C('timber', 4)); c.rect(x + 2, 4, x + 2, 31, C('timber', 1))
    c.rect(2, 5, 35, 6, C('timber', 4)); c.rect(2, 7, 35, 7, C('timber', 2))
    for k, x in enumerate((9, 17, 25)):
        long = (17, 19, 16)[k]
        for y in range(3, 3 + long):
            half = 3 if 6 < y < 3 + long - 3 else 2
            for i in range(-half, half + 1):
                c.dot(x + i, y, C('plaster', 5 if i < -1 else 4 if i < 1 else 3 if i < 2 else 2) if (y + abs(i)) % 4 else C('plaster', 3))
        c.rect(x - 3, 11, x + 3, 12, C('blue', 3 - (k == 1))); c.dot(x - 3, 11, C('blue', 4))
    ink(c)
    return roomy(c, 18, 31)


BLOOM = {'s': C('leaf', 3), 'S': C('leaf', 4), 'l': C('leaf', 2), 'b': C('blue', 2), 'B': C('blue', 3), 'v': C('blue', 1), 'r': C('red', 3), 'R': C('red', 4), 'x': C('red', 1), 'w': C('plaster', 5), 'W': C('plaster', 4), 'y': C('gold', 4), 'k': INK}
HEADS = {'corn': ('b.b', 'BbB', '.v.'), 'poppy': ('.RR.', 'RRrr', 'RkkR', '.rx.'), 'daisy': ('.w.', 'wyw', '.W.')}


def cut(c):
    c = trim(c, 12, line=False)
    return c, dict(foot=c.foot, lies=True)


def strip(seed, age):
    """A cell of the strip by the road: sown, come up, in flower. Cornflowers first, since it was sown for those."""
    c, g = Cel(24, 26), np.random.default_rng(seed)
    if age == 0:
        for i in range(16):
            c.dot(int(g.integers(3, 21)), int(g.integers(15, 23)), C('straw', 3 + i % 2))
        return cut(c)
    at = [(4 + (i * 5 + int(g.integers(0, 3))) % 17, 16 + (i * 3) % 7) for i in range(9 if age > 1 else 11)]
    for i, (x, y) in enumerate(sorted(at, key=lambda p: p[1])):
        tall = int(g.integers(2, 4)) if age == 1 else int(g.integers(5, 10))
        for j in range(tall):
            c.dot(x + (j > tall * .6) * (i % 3 - 1), y - j, BLOOM['S' if j > tall * .5 else 's' if j else 'l'])
        c.dot(x - 1, y - tall // 2, BLOOM['s']); c.dot(x + 1, y - tall // 3, BLOOM['l'])
        if age > 1:
            kind = HEADS[('corn', 'corn', 'poppy', 'corn', 'corn', 'corn', 'daisy')[(i + seed) % 7]]
            c.map(x - 1 + (i % 3 - 1), y - tall - len(kind) + 1, kind, BLOOM)
    return cut(c)


def fleece():
    """Rolled, and tied with its own twist. It was all one sheep."""
    c = Cel(20, 18); rows = ('....5555....', '..55544555..', '.5544554445.', '555445544454', '544554435543', '454435544533', '.4443443433.', '..33433333..')
    c.map(4, 5, rows, {k: C('plaster', int(k)) for k in '345'}); c.rect(9, 5, 10, 12, C('blue', 3)); c.rect(9, 5, 9, 12, C('blue', 4)); ink(c)
    return roomy(c, 10, 13)


def snail():
    """Asleep in the fleece, beside a button."""
    c = Cel(20, 16); c.map(3, 5, ('..444...', '.455543.', '45545543', '.4443433'), {k: C('plaster', int(k)) for k in '345'})
    c.map(8, 3, ('..hhb..', '.hbbhb.', '.bhhbb.', 'wwbbbww', '.wwwwww'), {'h': C('russet', 5), 'b': C('russet', 3), 'w': C('khaki', 4)}); c.map(4, 9, ('bB', 'Bb'), {'b': C('blue', 2), 'B': C('blue', 4)}); ink(c)
    return roomy(c, 9, 12)


def bag():
    """Bram's seed bag. It says nothing on it, and he'll say nothing either."""
    c = Cel(18, 19)
    for y in range(6, 17):
        half = 6 - (y < 8) * (8 - y) + (y > 13) * 1
        for x in range(8 - half, 9 + half):
            c.dot(x, y, C('khaki', 4 if x < 7 else 3 if x < 11 else 2))
    c.rect(4, 5, 12, 6, C('khaki', 5)); c.rect(5, 4, 11, 4, C('straw', 2)); c.rect(3, 9, 13, 9, C('blue', 2)); c.dot(6, 3, C('straw', 4)); c.dot(9, 3, C('straw', 3))
    ink(c)
    return roomy(c, 8, 17)


if __name__ == '__main__':
    pack('field_things', {**beasts(HARE, FUR), **beasts(QUAIL, PLUME), 'scythe': scythe(), 'seed_bag': bag(), 'end_wool': fleece(), 'find_fleece': snail(),
                          **{'strip_%d_%d' % (age, i + 1): strip(70 + i * 7 + age, age) for age in (0, 1, 2) for i in range(4)}}, sys.argv[1] if len(sys.argv) > 1 else WORLD)
