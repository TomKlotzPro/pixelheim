"""The Isle of Lost Letters (features/isle_letters): the office, twelve storeys of pigeonholes under a lamp, and what the sea brings to its beach.
`python -B isle_letters.py [folder]` packs assets/world/isle_letters.png, _lit.png and .json."""
import sys
from things_shapes import *

P, WAX, W_ = 'plaster', 'madder', 'drift'
CREAM = {'a': C(P, 5), 'b': C(P, 4), 'c': C(P, 3), 'd': C(P, 2), 'e': C(P, 1), 'r': C('red', 2), 'q': C('red', 1), 'R': C('red', 3),
         'g': C('water', 4), 'G': C('water', 3), 'h': C('water', 5), 'n': C('water', 2), 'k': C('timber', 3), 't': C('boot', 3), 'T': C('boot', 4), 'u': C('boot', 2),
         'U': C('boot', 1), 's': C('thatch', 4), 'S': C('thatch', 2), 'o': C('flame', 2), 'y': C('flame', 1), 'w': C(P, 5), 'v': C('stone', 3), 'V': C('stone', 2), 'i': INK,
         '1': C('sand', 1), '2': C('sand', 2)}

STOREYS, HIGH, FOOT = 12, 12, 24          # of pigeonholes, a storey's height, the plinth's


def office():
    """A tower of shelves, round, seen from a little below its lamp: every storey bows towards us, every hole is narrower as it goes round the side."""
    wide, tall = 84, 236
    c, yy, xx = canvas(wide, tall)
    mid, ground = 42, 230
    g = rng(11)
    top = ground - FOOT - STOREYS * HIGH

    def half(y):
        """Its half width at height `y`: it draws in as it rises."""
        return 17.5 + 7.5 * np.clip((y - top) / (ground - top), 0, 1) ** 1.25

    def bow(x, y):
        u = np.clip((x - mid) / half(y), -1, 1)
        return 3.2 * np.sqrt(1 - u * u)

    # the drum itself, in the light of the upper left
    u = (xx - mid) / half(yy)
    drum = (np.abs(u) <= 1) & (yy >= top + bow(xx, yy) - 3) & (yy <= ground - 3 + bow(xx, yy))
    c.fill(drum, P, np.select([u < -.78, u < -.1, u < .42, u < .8], [3, 4, 3, 2], 1))
    # the shelves
    ways = np.radians([-76, -50, -25, 0, 25, 50, 76])
    for s in range(STOREYS):
        y0 = top + s * HIGH + 2
        for k in range(6):
            a, b = np.sin(ways[k]), np.sin(ways[k + 1])
            h = half(y0 + 5)
            x0, x1 = int(round(mid + a * h)) + 1, int(round(mid + b * h)) - 1
            full = g.random()
            shade = 1 if k > 3 else 0
            for x in range(x0, x1 + 1):
                dy = int(round(float(bow(x, y0))))
                c.rect(x, y0 + dy, x, y0 + dy + 7, C('timber', 0))
                c.dot(x, y0 + dy, C('ink', 0))
                if x == x0:
                    c.rect(x, y0 + dy, x, y0 + dy + 7, C('timber', 1))
            if x1 - x0 < 1 or full < .1:
                continue
            # what lies in it: letters on edge, each a tone of its own, leaning on the next
            x = x0
            while x <= x1:
                dy = int(round(float(bow(x, y0))))
                long = int(g.integers(3, 7)) if full > .25 else int(g.integers(1, 4))
                t = int(g.choice([5, 4, 4, 3])) - shade
                c.rect(x, y0 + dy + 8 - long, x, y0 + dy + 7, C(P, t))
                c.dot(x, y0 + dy + 8 - long, C(P, min(5, t + 1)))
                if g.random() < .13:
                    c.dot(x, y0 + dy + 10 - long, C('red', 2))
                x += 1 if g.random() < .8 else 2
        # the board under them, and its shade
        for x in range(int(mid - half(y0 + 9)) + 1, int(mid + half(y0 + 9)) + 1):
            dy = int(round(float(bow(x, y0))))
            v = (x - mid) / half(y0 + 9)
            c.dot(x, y0 + dy + 8, C(W_, 5 if v < -.1 else 4 if v < .5 else 3))
            c.dot(x, y0 + dy + 9, C(W_, 2 if v < .5 else 1))
            if s in (3, 7):                       # two hoops of iron hold the whole of it together
                c.dot(x, y0 + dy + 9, C('iron', 2 if v < .3 else 1))
    # letters that do not fit
    for s, k, side in ((2, 2, 0), (5, 4, 1), (6, 1, 0), (9, 3, 1)):
        y0 = top + s * HIGH + 2
        x = int(round(mid + np.sin(ways[k]) * half(y0))) + 2
        dy = int(round(float(bow(x, y0))))
        c.map(x, y0 + dy + 4, ['ab.', 'bbb', '.rc', '..c'] if side else ['.ba', 'bbb', 'br.', 'c..'], CREAM)
    # the plinth: stones, rooted in the sand
    stone = drum & (yy > ground - FOOT + bow(xx, yy) + 1)
    c.fill(stone, 'stone', np.select([u < -.72, u < -.05, u < .5], [4, 4, 3], 2))
    for j in range(4):
        for x in range(int(mid - 25), int(mid + 26)):
            y = ground - FOOT + 2 + j * 6 + int(round(float(bow(x, ground - 10))))
            if 0 <= y < ground + 1 and stone[min(y, tall - 1), x]:
                c.dot(x, y, C('stone', 2 if x < mid + 8 else 1))
                if (x + j * 5) % 10 == 0:
                    for q in range(1, 6):
                        if y + q < tall and stone[y + q, x]:
                            c.dot(x, y + q, C('stone', 2 if x < mid + 8 else 1))
    # a door that has been red, and the slot in it, worn bright
    c.fill(ellipse(tall, wide, mid, ground - 17, 9, 9) & (yy <= ground - 16), 'stone', 5)
    c.rect(mid - 9, ground - 17, mid + 9, ground, C('stone', 5))
    c.rect(mid + 8, ground - 17, mid + 9, ground, C('stone', 3))
    leaf = (ellipse(tall, wide, mid, ground - 17, 7, 7) & (yy <= ground - 16)) | ((np.abs(xx - mid) <= 7) & (yy >= ground - 17) & (yy <= ground))
    c.fill(leaf, WAX, np.where(xx < mid - 3, 3, 2))
    for x in (mid - 4, mid, mid + 4):
        c.rect(x, ground - 21, x, ground, C(WAX, 1))
    c.rect(mid - 7, ground, mid + 7, ground, C('stone', 2))
    c.rect(mid - 4, ground - 12, mid + 4, ground - 10, C('gilt', 3)); c.rect(mid - 3, ground - 11, mid + 3, ground - 11, INK); c.dot(mid - 4, ground - 12, C('gilt', 4))
    c.dot(mid + 5, ground - 7, C('gilt', 4))
    # the gallery: boards on brackets, its rail
    gy = top - 2
    for x in range(mid - 24, mid + 25):
        v = (x - mid) / 24.5
        dy = int(round(3.6 * np.sqrt(max(0, 1 - v * v))))
        c.rect(x, gy + dy - 2, x, gy + dy, C(W_, 5 if v < -.2 else 4 if v < .5 else 3)); c.dot(x, gy + dy + 1, C(W_, 1)); c.dot(x, gy + dy + 2, C(W_, 0))
    # the lamp's room
    ly = gy - 1
    room = (np.abs(xx - mid) <= 11) & (yy <= ly) & (yy >= ly - 21)
    c.fill(room, 'amber', np.select([xx < mid - 6, xx < mid + 4], [4, 5], 3))
    flame = ellipse(tall, wide, mid - 1, ly - 10, 4.5, 6.5)
    c.fill(flame, 'flame', 4)
    for x in (mid - 11, mid - 4, mid + 4, mid + 11):
        c.rect(x, ly - 21, x, ly, C('iron', 1))
    c.rect(mid - 11, ly - 11, mid + 11, ly - 11, C('iron', 1)); c.rect(mid - 11, ly - 1, mid + 11, ly, C('iron', 2))
    for x in range(mid - 24, mid + 25, 6):        # its rail before it
        dy = int(round(3.6 * np.sqrt(max(0, 1 - ((x - mid) / 24.5) ** 2))))
        c.rect(x, gy + dy - 9, x, gy + dy - 2, C('iron', 2))
    for x in range(mid - 24, mid + 25):
        dy = int(round(3.6 * np.sqrt(max(0, 1 - ((x - mid) / 24.5) ** 2))))
        c.dot(x, gy + dy - 9, C('iron', 4 if x < mid else 3))
    # its roof: painted tin, a ball, and a vane that is an envelope
    ry = ly - 22
    roof = poly(tall, wide, [(mid - 15, ry), (mid - 9, ry - 9), (mid, ry - 15), (mid + 9, ry - 9), (mid + 15, ry)])
    c.fill(roof, WAX, np.select([xx < mid - 6, xx < mid + 2, xx < mid + 8], [4, 3, 2], 1))
    c.rect(mid - 15, ry, mid + 15, ry + 1, C(WAX, 1)); c.rect(mid - 15, ry, mid - 2, ry, C(WAX, 3))
    c.rect(mid, ry - 22, mid, ry - 15, C('iron', 2)); c.rect(mid - 1, ry - 17, mid + 1, ry - 16, C('gilt', 3))
    c.map(mid - 3, ry - 27, ['abbbbbbbc', 'bcbbbbbcc', 'bbcbrbcbd', 'bbbcrcbbd', 'cccccdddd'], CREAM)
    # the ladder that reaches four of its storeys and is asked for the fifth
    for y in range(ground - 82, ground + 1):
        x = mid + 15 + int(round((y - ground + 82) * .11))
        c.dot(x, y, C(W_, 5)); c.dot(x + 1, y, C(W_, 2)); c.dot(x + 7, y, C(W_, 4)); c.dot(x + 8, y, C(W_, 1))
        if (y - ground) % 6 == 0:
            c.rect(x + 2, y, x + 6, y, C(W_, 4)); c.rect(x + 2, y + 1, x + 6, y + 1, C(W_, 1))
    ink(c)
    lit = (room & (c.c // 8 == RAMP['amber'])) | (flame & (c.c // 8 == RAMP['flame']))
    c.glow = np.where(lit, np.where(flame, C('flame', 4), C('flame', 3)), -1)
    slot = (yy == ground - 11) & (np.abs(xx - mid) <= 3)
    c.glow = np.where(slot, C('flame', 2), c.glow)
    return done(c, mid, lamp=[mid, ly - 10], tall=ground - ly)


THINGS = {
    'plain': ['abbbbbbb', 'bcbbbbcc', 'bbcbbcbc', 'bbbcrbbd', 'cccccddd'],
    'sealed': ['.abbbbb.', 'abcbbcbc', 'bbbcrrbd', 'bcccrqcd', '.cddddd.'],
    'bottle': ['.hgGGgn..k', 'hgbbbagGGk', 'ggbcbbGnnk', '.nGGGGn...'],
    'paper_boat': ['....a.....', '...abc....', '..abbcd...', 'b.abbcd.cc', 'bbbbbcccc.', '.cbbbccd..', '..dddde...'],
    'shoe': ['.ab.......', 'abbbTt....', 'tTcbTt....', 'tttTttsTT.', 'uttttttttT', 'UUUUUUUUUU'],
    'parcel': ['TTtsttuu', 'TttsTtuu', 'ssSrrSsS', 'tttsrtuu', 'ttusuuuU'],
}


def thing(rows):
    c = Cel(len(rows[0]) + 4, len(rows) + 4)
    c.map(2, 2, rows, CREAM)
    ink(c)
    return done(c, c.w // 2)


def wet(rows):
    """The same, afloat: what is under the line is the sea's."""
    c = Cel(len(rows[0]) + 4, len(rows) + 4)
    c.map(2, 2, rows[:-1], CREAM)
    ink(c)
    low = c.a & ~move(c.a, 0, -1)
    c.c = np.where(low & (c.c == INK), C('water', 1), c.c)
    return done(c, c.w // 2)


def drift(which):
    """What earlier tides left: a slope of letters the sand is climbing, bottles and a boat in it."""
    g = rng(30 + which)
    w, h = (46, 34)[which], (20, 15)[which]
    c, yy, xx = canvas(w + 6, h + 12)
    base = h + 8
    names = ['plain', 'sealed', 'plain', 'sealed', 'parcel', 'bottle', 'paper_boat']
    for row in range(3 if which == 0 else 2):
        y = base - 11 + row * 4 - (1 - which)
        x = 4 + (2 - row) * 5
        while x < w - 9 - (2 - row) * 4:
            rows = THINGS[names[int(g.integers(0, len(names) if row < 2 else 4))]]
            lay(c, lambda n: n.map(x, y + int(g.integers(-1, 2)) - len(rows) + 5, rows, CREAM), line=(P, 0))
            x += int(g.integers(6, 9))
    ink(c)
    for x in range(3, w + 2):                     # the sand comes up over the last of them, uneven
        up = 1 + int(2 * np.sin(x * .55) + 1.5 * np.sin(x * .23 + which))
        for y in range(base - 1 - max(0, up), base + 2):
            if c.c[y, x] >= 0:
                c.dot(x, y, C('sand', 4 if y < base - max(0, up) + 1 else 3))
    c.c[base + 1:, :] = -1
    return done(c, w // 2)


def table():
    """Her counter: a plank on two barrels, and the balance she has put every one of them on."""
    c, yy, xx = canvas(56, 46)
    gr = 40
    for x0 in (6, 36):
        for i in range(13):
            t = (2, 4, 4, 4, 3, 3, 3, 3, 2, 2, 2, 1, 1)[i]
            bulge = 1 if 2 < i < 10 else 0
            c.rect(x0 + i, gr - 14, x0 + i, gr - 1 + bulge, C(W_, t))
        c.rect(x0, gr - 11, x0 + 12, gr - 11, C('iron', 2)); c.rect(x0, gr - 4, x0 + 12, gr - 4, C('iron', 1))
    ink(c)

    def top(n):
        n.rect(3, gr - 19, 51, gr - 17, C(W_, 5)); n.rect(3, gr - 16, 51, gr - 15, C(W_, 2)); n.rect(20, gr - 18, 31, gr - 18, C(W_, 4))
    lay(c, top)

    def balance(n):
        n.rect(25, gr - 36, 26, gr - 21, C('gilt', 3)); n.rect(26, gr - 36, 26, gr - 21, C('gilt', 2)); n.rect(21, gr - 20, 30, gr - 20, C('gilt', 2)); n.rect(22, gr - 21, 29, gr - 21, C('gilt', 4))
        n.line(14, gr - 32, 37, gr - 35, C('gilt', 4)); n.line(14, gr - 31, 37, gr - 34, C('gilt', 2)); n.rect(25, gr - 38, 26, gr - 37, C('gilt', 4))
    lay(c, balance)
    for x, y in ((14, gr - 31), (37, gr - 34)):   # the left pan has the letter, and is the heavier
        for k in range(5):
            c.dot(x - k, y + 1 + k, C('gilt', 1)); c.dot(x + k, y + 1 + k, C('gilt', 1))
        lay(c, lambda n: (n.rect(x - 6, y + 6, x + 6, y + 6, C('gilt', 4)), n.rect(x - 4, y + 7, x + 4, y + 7, C('gilt', 2))))
    c.map(10, gr - 29, THINGS['sealed'], CREAM)
    c.map(44, gr - 24, ['abbbbb', 'cccccc', 'bbbbba', 'cccrcc', 'abbbbb'], CREAM)
    return done(c, 27)


def line_of(frame):
    """Letters hung out to dry between two stakes, a peg to each."""
    c, yy, xx = canvas(76, 42)
    gr = 36
    for x in (5, 68):
        c.rect(x, gr - 29, x, gr, C(W_, 4)); c.rect(x + 1, gr - 29, x + 1, gr, C(W_, 3)); c.rect(x + 2, gr - 29, x + 2, gr, C(W_, 1)); c.rect(x, gr - 30, x + 2, gr - 30, C(W_, 5))
    sag = lambda x: gr - 27 + int(round(5 * (1 - ((x - 37.5) / 31) ** 2)))
    for x in range(8, 68):
        c.dot(x, sag(x), C('thatch', 4 if x % 4 else 2))
    sheets = (('abbbbb', 'bbbbbc', 'bcccbc', 'bbbbbc', 'bcccbc', 'bbbbcc', 'cccccd'), ('abbbbbbb', 'bcbbbbcc', 'bbcbbcbc', 'bbbcrbbd', 'cccccddd'), ('abbbb', 'bccbc', 'bbbbc', 'bccbc', 'bbbbc', 'bbcbc', 'bbbbc', 'ccccd'))
    for k, x in enumerate((11, 21, 31, 40, 50, 59)):
        rows = sheets[(k * 2 + k // 3) % 3]
        y = sag(x + 3) + 1
        slant = (0, 1, 0, -1)[(frame + k) % 4]
        n = Cel(c.w, c.h)
        for j, row in enumerate(rows):
            n.map(x + (slant if j > len(rows) // 2 else 0), y + j, [row], CREAM)
        c.put(n, 0, 0)
        c.rect(x + 2, y - 2, x + 2, y + 1, C('timber', 4)); c.rect(x + 3, y - 2, x + 3, y + 1, C('timber', 2))
    ink(c)
    return c


def tray(which):
    """One of her three sorting baskets, the sign of what goes in it on a tag: a heart, a coin, two hands that meet."""
    c, yy, xx = canvas(22, 24)
    gr = 19
    for k, (x, y) in enumerate(((4, 4), (9, 3), (12, 5))):
        lay(c, lambda n: n.map(x, y + (which + k) % 2, THINGS['plain' if (k + which) % 2 else 'sealed'][:5], CREAM), line=(P, 1))
    c.c[:, 20:] = -1
    for y in range(gr - 9, gr + 1):
        for x in range(3 + (y > gr - 3), 19 - (y > gr - 3)):
            c.dot(x, y, C('thatch', (4 if x < 9 else 3) - ((x // 2 + y // 2) % 2)))
    c.rect(2, gr - 10, 19, gr - 9, C('thatch', 4)); c.rect(2, gr - 9, 19, gr - 9, C('thatch', 1))
    ink(c)
    sign = (['.r.r.', 'rRrrq', 'rrrqq', '.rqq.', '..q..'], ['.sss.', 'sosSs', 'sosSS', 'ssSSs', '.sSs.'], ['..n..', '.nGn.', 'nGGGn', 'nhGGn', '.nnn.'])[which]
    lay(c, lambda n: (n.rect(7, gr - 7, 14, gr, C(P, 4)), n.map(8, gr - 6, sign, CREAM)), line=(P, 0))
    return done(c, 11)


GULLS = (['..www.......', '.wwiw.......', 'yowwww......', '..wwwwvvv...', '..wwwvvvVVii', '..wwwwvvVi..', '...wwwww....', '....y.y.....', '....y.y.....'],
         ['............', '..www.......', '.wwiw.......', 'yowwwwvvv...', '..wwwvvvVVii', '..wwwwvvVi..', '...wwwww....', '....y.y.....', '....y.y.....'])


def gull(frame):
    """One of her postmen, off duty: a loop of string round its neck, and the letter it has been meaning to deliver."""
    c = Cel(18, 15)
    c.map(3, 2, GULLS[frame], CREAM)
    y = 2 + frame
    c.map(5, y + 3, ['sSsS'], CREAM)
    c.map(4, y + 4, ['bbc', 'brc'], CREAM)
    ink(c)
    return c


def stack(many):
    """What the hero has in their arms."""
    c = Cel(18, 24)
    for k in range(many):
        rows = (['abbbbbbbb', 'ccccccccc'], ['bbbbbbbbc', 'cccrccccd'], ['TTtsttuuu', 'tttsttuuU'], ['abbbbbbbb', 'ccccrcccd'])[k % 4]
        lay(c, lambda n: n.map(4 + (0, 1, -1, 0, 1, 0)[k], 18 - k * 2, rows, CREAM), line=(P, 0))
    ink(c)
    return done(c, 8)


def pieces():
    out = {'office': office(), 'table': table(), 'drift_1': drift(0), 'drift_2': drift(1)}
    for name, rows in THINGS.items():
        out[name], out[name + '_wet'] = thing(rows), wet(rows)
    for i, name in enumerate(('tray_love', 'tray_bill', 'tray_sorry')):
        out[name] = tray(i)
    out['line'] = done([line_of(f) for f in range(4)], 37)
    out['gull'] = done([gull(f) for f in range(2)], 8)
    for n in range(1, 7):
        out['stack_%d' % n] = stack(n)
    return out


if __name__ == '__main__':
    pack('isle_letters', pieces(), sys.argv[1] if len(sys.argv) > 1 else WORLD)
