"""Inside Blackiron's three houses (assets/data/homes_blackiron.json): each room's shell and what only that room has.
The lamp man's: brass, soot and amber, a hundred lamps and three of them lit.

python -B indoors_blackiron.py: draws them all again from nothing: indoors_blackiron.png, _lit.png and .json."""
import rooms
from furniture import *

BRASS = {**K, **key(oldgold='012345')}


def glazed(cel, w, panes):
    """A window hung: `hang` keeps two numbers of a fact, its glass has four."""
    c, facts = hang(cel, w)
    return c, {**facts, 'panes': panes}


# ---- the lamp man's


def lamp_wall(c):
    """Boards forty winters of lamp smoke have turned to coal; the stones they stand on are no whiter."""
    rooms.dado(c, 5, 23, 7, 'soot', 1, (9, 17))
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    rooms.stones(c, 24, 31, 19, 1, 8, (12, 22))
    c.shade(yy > 28, -1)
    c.rect(0, 23, c.w - 1, 23, C('cocoa', 1)); c.rect(0, 22, c.w - 1, 22, C('cocoa', 2))
    rooms.plate(c, 11, 'cocoa', 2)
    c.shade((yy > 4) & (yy < 8 + (noise(c.h, c.w, 17, 12) - .5) * 6), -1)


def lamp_floor(c, worn):
    """Slate, black with oil and swept twice a day; a line of chalk where the queue begins."""
    rooms.flags(c, 23, [('cinder', 2), ('cinder', 2), ('cinder', 1), ('char', 2), ('cinder', 2)], (11, 15), (17, 33), worn)
    c.c = np.where(c.c == C('soot', 2), C('soot', 0), np.where(c.c == C('soot', 1), C('ink', 0), c.c))
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    for x, y, rx, ry in ((150, 62, 10, 4), (112, 88, 7, 3)):                  # where it was spilt, and mopped, and spilt
        oil = np.hypot((xx - x) / rx, (yy - y) / ry) + (noise(c.h, c.w, 7, x, 4) - .5) * .7 < 1
        c.shade(oil, -1); c.fill(oil & ~move(oil, 1, 1) & (c.c // 8 != RAMP['soot']), 'tar', 2)


LAMPS = [  # five wide, nine high, a ring to hang by: a Davy, one with a bonnet, one off an older shift
    ['..h..', '.dcb.', 'dcbba', '.mnm.', '.mnm.', '.Ggm.', '.ggm.', 'dcbba', '.bba.'],
    ['..h..', '.dcb.', '.cbb.', 'dcbba', '.mnm.', '.Ggm.', '.ggm.', 'dccba', 'cbbaa'],
    ['.h.h.', '..h..', '.dcb.', 'dcbba', '.mnm.', '.Ggm.', '.ggm.', '.ccb.', 'dcbba']]
WARMTH = [  # its brass and its glass, by how near a lit one hangs
    ({'a': ('oldgold', 0), 'b': ('oldgold', 1), 'c': ('oldgold', 2), 'd': ('oldgold', 3)}, ('tar', 3), None), ({'a': ('oldgold', 1), 'b': ('oldgold', 2), 'c': ('oldgold', 3), 'd': ('oldgold', 4)}, ('tar', 4), ('amber', 1)),
    ({'a': ('gilt', 0), 'b': ('gilt', 1), 'c': ('gilt', 2), 'd': ('gilt', 3)}, ('amber', 3), ('amber', 2)), ({'a': ('gilt', 1), 'b': ('gilt', 2), 'c': ('gilt', 3), 'd': ('gilt', 4)}, ('amber', 4), ('amber', 3))]


def pit_lamp(c, x, y, shape=0, near=(), frame=0, iron=False):
    """A miner's lamp whose ring is at x + 2, y. `near`: the hearts of the flames that burn round it: its own, and it is lit; else the nearer
    one is, the more of its brass wakes up, on that side, and its glass has a small one in it."""
    far, at = min([(float(np.hypot(x + 2 - a, y + 5.5 - b)), a) for a, b in near] or [(99., 0)])
    warm = 3 if far < 12 else 2 if far < 21 else 1 if far < 36 else 0
    metal, glass, glint = WARMTH[warm]
    letters = {**{q: C(*code) for q, code in metal.items()}, 'h': C(IRON, 3 + (warm > 1)), 'm': C('tar', 0), 'n': C('tar', 1), 'g': C('tar', 1 + (warm > 0)), 'G': (C(*glass), C(*glint)) if glint else C(*glass)}
    if iron:
        letters.update({q: C(IRON, t + (warm > 1)) for q, t in zip('abcd', (0, 1, 2, 3))})
    if far < 2:
        letters.update({'G': (C('flame', 4), C('flame', 4)), 'g': (C('flame', 3), C('flame', 3 + frame % 2)), 'm': (C('flame', 2), C('flame', 2)), 'n': (C('amber', 2), C('amber', 2))})
    lay(c, lambda n: n.map(x, y, LAMPS[shape], letters, flip=warm > 1 and at > x + 2), line=('ink', 0))


def pool(c, x, y, m, steps=((21, 1), (13, 2), (7, 3))):
    """The light of a small flame at x, y on the dark boards `m`: three flat steps of it."""
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    far = np.hypot(xx - x, (yy - y) * 1.12) + (noise(c.h, c.w, 6, 31) - .5) * 1.6
    for r, t in steps:
        c.fill(m & (far < r), 'cocoa', t - 1)


def lamps_wall(frame):
    """One hook a miner, one brass tally a hook. Where a lamp is out, a spare burns in its place: it is for the count, he says."""
    c, yy, xx, cx, y1 = piece(7, 1, 32)
    c.rect(2, 3, 111, 36, C('soot', 0)); m = (xx > 3) & (xx < 110) & (yy > 4) & (yy < 37)
    hearts = [(92, 12), (36, 34)]
    for k, h in enumerate(hearts):
        pool(c, *h, m, ((22 + frame % 2, 1), (14, 2), (7, 3)))
    g = rng(5)
    for row, y in enumerate((3, 14, 25)):
        c.rect(2, y, 111, y + 1, C(OAK, 2)); c.rect(2, y, 111, y, C(OAK, 3)); c.rect(2, y + 2, 111, y + 2, C('ink', 0)); worn(c, 2, 111, y, 5 + y, 9)
        for x in range(4, 110):
            far = min(np.hypot(x - a, (y - b) * 1.2) for a, b in hearts)
            nudge(c, x, y, 2 if far < 9 else 1 if far < 17 else 0)
        for k in range(15):
            x = 5 + k * 7
            c.dot(x + 2, y + 1, C(IRON, 4)); c.dot(x + 4, y + 1, C('gilt', 3))
            pit_lamp(c, x, y + 2, int(g.choice([0, 0, 1, 1, 2])), hearts, frame + row, g.random() < .16)
            if (row, k) in ((1, 3), (0, 9), (2, 11)):                         # a wife's thread, so that he takes no other man's
                c.map(x + 1, y + 3, ['rr', 'q.', 'r.'], {'r': C('red', 2), 'q': C('red', 1)})
    # below, what lamps need: wicks, flints, brass polish, string; and the shift chalked across it, as every day
    c.rect(2, 36, 111, y1, C(OAK, 1)); c.rect(2, 36, 111, 37, C(OAK, 3)); c.rect(2, 36, 111, 36, C(OAK, 4)); worn(c, 2, 111, 36, 3, 8); c.rect(2, 38, 111, 38, C(OAK, 0))
    for k in range(6):
        x = 5 + k * 18
        c.rect(x, 39, x + 15, y1 - 2, C(OAK, 2)); c.rect(x, 39, x + 15, 39, C(OAK, 3)); c.rect(x, 39, x, y1 - 2, C(OAK, 3)); c.rect(x + 15, 40, x + 15, y1 - 2, C(OAK, 0)); c.rect(x, y1 - 2, x + 15, y1 - 2, C(OAK, 0))
        if k not in (2, 3):
            c.map(x + 6, 42, ['9887', '7..6'], K)
    c.rect(41, 39, 74, y1 - 2, C('slate', 0)); c.rect(41, 39, 74, 39, C('slate', 1)); c.rect(41, y1 - 2, 74, y1 - 2, C('ink', 0))
    for k in range(3):                                                        # ninety-seven down, so ninety-seven up: the last of the sum
        x = 43 + k * 11
        for j in range(4 if k < 2 else 2):
            c.rect(x + j * 2, 41, x + j * 2, 44, C('ash', 5 - (j + k) % 2))
        if k < 2:
            c.line(x - 1, 44, x + 7, 41, C('ash', 5))
    c.rect(2, y1, 111, y1, C(OAK, 0))
    for x, t in ((2, 3), (111, 1)):
        c.rect(x, 3, x, y1, C(OAK, t))
    return c


def lamps_low(frame, left):
    """The same trade standing: whoever is on early finds theirs by the door, filled, wiped, and turned the way they like it."""
    c, yy, xx, cx, y1 = piece(3, 1, 14)
    k0 = 4 if left else 2
    heart = (5 + k0 * 6 + 2, 13) if left else (5 + k0 * 6 + 2, 13)
    c.rect(4, 19, 45, y1 - 2, C('cocoa', 0)); m = (xx > 4) & (xx < 45) & (yy > 18) & (yy < y1 - 1)
    pool(c, heart[0], heart[1], m, ((20, 1), (14, 2)))
    for y in (17, y1 - 1):
        c.rect(2, y, 47, y + 1, C('cocoa', 2)); c.rect(2, y, 47, y, C('cocoa', 4 if y == 17 else 3)); worn(c, 2, 47, y, 3 + y + left, 7)
    c.rect(4, 19, 45, 19, C('ink', 0))
    for x in (2, 45):
        leg(c, x, 17, y1, 3, OAK, 2)
    g = rng(17 + left)
    for y, n in ((y1 - 10, 7), (8, 7)):
        for k in range(n):
            if (y == 8 and k == (1 if left else 5)):                          # one is out, being mended
                continue
            pit_lamp(c, 5 + k * 6, y, int(g.choice([0, 0, 1, 1, 2])), [heart], frame, g.random() < .16)
    if left:
        c.map(11, 13, ['.vwv.', 'wwvvu', 'xwwvv', '.vvu.'], K)                # the rag
    return c, heart


def lamp_window():
    """Iron bars, forty years of soot, and one pane washed every morning: the one she looks out of."""
    c = Cel(34, 34)
    c.rect(3, 7, 30, 23, C('cocoa', 2)); c.rect(3, 7, 30, 7, C('cocoa', 3)); c.rect(3, 7, 3, 23, C('cocoa', 3)); c.rect(30, 8, 30, 23, C('cocoa', 1)); c.rect(5, 9, 28, 21, C(IRON, 0))
    sooty = {'a': (C('ash', 2), C('blue', 0)), 'b': (C('ash', 3), C('blue', 0)), 'c': (C('soot', 2), C('ink', 2)), 'd': (C('soot', 3), C('ink', 2)), 'e': (C('ash', 4), C('blue', 0))}
    clean = {'W': (C('mist', 5), C('blue', 3)), 'w': (C('mist', 4), C('blue', 2)), 'v': (C('ice', 3), C('blue', 1)), 'u': (C('mist', 3), C('blue', 1))}
    for j, rows in enumerate((['aabbbb', 'abbbaa', 'cabbaa', 'ccaaac', 'cccacc'], ['ddabba', 'dabbba', 'aabbac', 'cbaacc', 'ccaacc'])):
        for i in range(3):
            x, y = 6 + i * 8, 10 + j * 6
            one = i == 1 and j == 1
            c.map(x, y, ['WWWWWw', 'WWWWwv', 'WWWwwv', 'WWwwvu', 'wwvvuu'] if one else [r[i:] + r[:i] for r in rows], clean if one else sooty)
    c.rect(2, 23, 31, 25, C('cocoa', 2)); c.rect(2, 23, 31, 23, C('cocoa', 4)); c.rect(3, 25, 30, 25, C('cocoa', 0)); c.rect(14, 23, 19, 23, C('hide', 4))
    lay(c, lambda n: n.map(24, 18, ['.zy.', 'zyxw', 'zyxw', 'yxxw', '.ww.'], K))                                                            # a saucer of seed
    c.map(24, 18, ['.ss.'], K)
    return c


CANARY = [  # she looks at you, at the window, down at the seed, and says so
    ['.yyy..', 'yyeyo.', 'yyyyy.', 'Yyyyy.', '.YYyy.', '..YY..', '..o.o.'], ['..yyy.', '.oyeyy', '.yyyyy', '.yyyyY', '.yyYY.', '..YYY.', '..o.o.'],
    ['......', '.yyyy.', '.yyyyy', 'oyeyyY', '.yyyYY', '.YYYY.', '..o.o.'], ['.yyy.o', 'yyeyo.', 'yyyy.o', 'Yyyyy.', '.YYyy.', '..YY..', '..o.o.']]
YELLOW = {'y': C('amber', 5), 'Y': C('amber', 4), 'o': C('hair', 2), 'e': INK}


def canary_chair(frame):
    """Eleven years underground, and this is hers: horsehair, brass nails, a cushion somebody embroidered, the door left open."""
    c, yy, xx, cx, y1 = piece(1, 1, 22, 6)
    green = ('water', 1)
    for x in (5, 23):
        leg(c, x, y1 - 3, y1, 2, OAK, 3)
    back = poly(c.h, c.w, [(5, 10), (7, 5), (12, 2), (17, 2), (22, 5), (24, 10), (24, 26), (5, 26)])
    c.fill(back, *green); c.fill(back & ~move(back, 1, 1), 'water', 2); c.fill(back & (xx > 20), 'water', 0)
    for x, y in ((10, 7), (15, 6), (20, 8), (8, 12), (21, 13)):               # buttoned
        c.dot(x, y, C('water', 0)); c.dot(x + 1, y - 1, C('water', 2))
    c.rect(4, 28, 25, 35, C('water', 1)); c.rect(4, 28, 25, 29, C('water', 2)); c.rect(4, 34, 25, 35, C('water', 0))                           # the seat, and its front
    for x, t in ((2, 2), (23, 1)):                                            # its arms, round as loaves
        c.rect(x, 21, x + 4, 35, C('water', t)); c.rect(x, 20, x + 4, 23, C('water', t + 1)); c.rect(x + 1, 20, x + 3, 20, C('water', t + 1)); c.rect(x + 4, 23, x + 4, 35, C('water', 0)); c.dot(x, 20, -1); c.dot(x + 4, 20, -1); c.rect(x + 1, 21, x + 2, 21, C('water', min(3, t + 2)))
    for x in range(5, 25, 4):
        c.dot(x, 34, C('gilt', 2))
    lay(c, lambda n: (n.rect(7, 26, 22, 29, C('wine', 2)), n.rect(7, 26, 22, 26, C('wine', 3)), n.rect(7, 29, 22, 29, C('wine', 1)), n.map(6, 29, ['g', 'G'], {'g': C('gilt', 3), 'G': C('gilt', 1)}), n.map(23, 29, ['g', 'G'], {'g': C('gilt', 3), 'G': C('gilt', 1)})), line=('water', 0))
    # the cage: a dome of brass wire, seen through
    inside = poly(c.h, c.w, [(9, 25), (9, 13), (11, 9), (14, 7), (15, 7), (18, 9), (20, 13), (20, 25)])
    c.fill(inside, 'water', 0)
    c.map(11, 14 + (frame == 2), CANARY[frame], YELLOW)
    c.rect(10, 21, 19, 21, C('hide', 3)) if frame != 2 else c.rect(10, 22, 19, 22, C('hide', 3))
    wire = {'g': C('gilt', 3), 'G': C('gilt', 2), 'd': C('gilt', 1)}
    c.map(13, 4, ['.gg.', 'g..d', '.gd.'], wire)
    for x, y in ((14, 7), (15, 7), (13, 8), (16, 8), (12, 9), (17, 9), (11, 10), (18, 10), (10, 12), (19, 12), (10, 11), (19, 11)):
        c.dot(x, y, wire['g' if x < 15 else 'G'])
    for x in (9, 20):
        c.rect(x, 13, x, 25, wire['g' if x == 9 else 'd'])
    for x in (12, 17):                                                        # not before her
        c.rect(x, 10, x, 13, wire['d']); c.rect(x, 22, x, 25, wire['d'])
    c.rect(9, 13, 20, 13, wire['G']); c.rect(8, 25, 21, 26, wire['G']); c.rect(8, 25, 19, 25, wire['g']); c.rect(8, 26, 21, 26, wire['d'])
    lay(c, lambda n: n.map(21, 14, ['.g.', 'g.g', 'g.g', 'ggg', 'g.g', 'g.d', 'dd.'], wire), line=('water', 0))                               # its door, open
    return c


def lamp_bench(frame):
    """A lamp in its nine pieces on a clean rag, the four that wait for it, the book of who went down, and the end of a candle: lamps are for the men."""
    c, yy, xx, cx, y1 = piece(4, 1, 20)
    c.rect(4, 26, 61, y1 - 1, C('ink', 0))
    slats(c, 4, 26, 30, y1 - 1, 9, OAK, 1, (6, 9))
    for x in (33, 47):                                                        # drawers: wicks, and what isn't wicks
        for y in (26, 31):
            c.rect(x, y, x + 12, y + 3, C(OAK, 2)); c.rect(x, y, x + 12, y, C(OAK, 3)); c.rect(x + 12, y, x + 12, y + 3, C(OAK, 0)); c.map(x + 5, y + 1, ['987', '7.6'], K)
    for x in (2, 30, 61):
        leg(c, x, 24, y1, 3, OAK, 2)
    c.rect(2, y1 - 1, 63, y1, C(OAK, 1)); c.rect(2, y1, 63, y1, C(OAK, 0))
    top(c, 2, 15, 63, 22, 31, 3, OAK, 3, (18,))
    c.rect(2, 22, 63, 22, C('gilt', 2)); worn(c, 2, 63, 22, 8, 5)             # its edge is brass, for lamps are heavy
    c.shade(ellipse(c.h, c.w, 25, 21, 10, 2) & (yy < 22), 1)
    for k, x in enumerate((4, 10, 16)):
        pit_lamp(c, x, 8 + k % 2, (0, 1, 0)[k], [(26, 11)], frame)
    c.rect(22, 19, 27, 20, C('tar', 3)); c.rect(22, 19, 26, 19, C('tar', 4)); f = candle(c, 24, 18, 3, frame)
    rag = poly(c.h, c.w, [(29, 16), (46, 16), (47, 21), (30, 21)])
    c.fill(rag, 'ivory', 3); c.fill(rag & (yy == 21), 'ivory', 1); c.fill(rag & (xx == 38), 'ivory', 2)
    lay(c, lambda n: n.map(30, 14, ['.32.', '3221', '.11.'], {q: C('gilt', int(q)) for q in '123'}), line=('ivory', 1))
    lay(c, lambda n: n.map(35, 13, ['zyx', 'z.x', 'yxw'], K), line=('ivory', 1))
    lay(c, lambda n: n.map(40, 13, ['vuv', 'uvu', 'vuv', 'uvu'], K), line=('ivory', 1))
    lay(c, lambda n: n.map(33, 18, ['.33.', '3221', '2211'], {q: C('gilt', int(q)) for q in '123'}), line=('ivory', 1)); c.map(39, 19, ['3.2', '.2.'], {q: C('gilt', int(q)) for q in '123'})
    c.map(49, 15, ['.sssss.sssss', 'sqqqqrsqqqqr', 'srrrrssrrrrr', 'sqqqrrsqqrrr', 'rrrrrqrrrrrq', '.qqqqqqqqqq.'], K); c.line(58, 14, 61, 17, C('hair', 2))   # the book, its pencil
    return c, f


def lamp_stove(frame):
    """Cast iron, lit since October; the soup is for three, and none of the three is him."""
    c, yy, xx, cx, y1 = piece(2, 1, 30)
    iron = lambda t: C(IRON, t)
    for x0, y0, a, b in ((13, 9, 17, 26), (13, 6, 33, 10)):                   # its pipe goes out by the wall, as it can
        c.rect(x0, y0, a, b, iron(2))
    c.rect(13, 9, 13, 26, iron(4)); c.rect(14, 10, 14, 26, iron(3)); c.rect(17, 11, 17, 26, iron(0)); c.rect(14, 6, 33, 6, iron(4)); c.rect(15, 7, 33, 7, iron(3)); c.rect(18, 10, 33, 10, iron(0)); c.dot(13, 6, -1); c.dot(13, 7, iron(4)); c.dot(14, 6, iron(4))
    for x, y in ((12, 15), (12, 21)):
        c.rect(x, y, x + 6, y + 1, iron(3)); c.rect(x, y + 1, x + 6, y + 1, iron(1))
    c.rect(24, 5, 25, 11, C('rust', 2)); c.rect(24, 5, 24, 11, C('rust', 3)); c.rect(31, 4, 33, 12, iron(1)); c.rect(31, 4, 31, 12, iron(3))
    c.rect(6, y1 - 3, 7, y1, iron(1)); c.rect(23, y1 - 3, 24, y1, iron(1)); c.rect(4, y1 - 3, 8, y1 - 3, iron(3)); c.rect(22, y1 - 3, 26, y1 - 3, iron(2))
    belly = (yy >= 27) & (yy <= y1 - 4) & (np.abs(xx - 15.2) <= 9.6 + 2.2 * np.sin(np.clip((yy - 27) / (y1 - 31), 0, 1) * np.pi))
    u = (xx - 15.2) / 12
    c.fill(belly, IRON, np.select([u < -.7, u < -.45, u < .55, u < .85], [3, 3, 2, 1], 0)); c.fill(belly & (yy == 30), IRON, np.where(u < 0, 4, 1)); c.fill(belly & (yy == 31), IRON, 0)
    c.rect(3, 25, 27, 27, iron(2)); c.rect(3, 25, 27, 25, iron(4)); c.rect(3, 27, 27, 27, iron(0))                                           # its plate
    c.rect(10, 33, 21, 40, iron(0)); c.rect(10, 33, 21, 33, iron(3))
    beat = (0, 1, 0, 2)[frame % 4]
    for i, y in enumerate((34, 36, 38)):                                      # its door has three slots, and the fire is behind
        for x in range(11, 21):
            hot = 3 - abs(x - 15.5) / 2.6 + ((x * 3 + i * 5 + beat * 7) % 5 == 0) * .8
            code = C('flame', 3) if hot > 2.4 else C('flame', 2) if hot > 1.5 else C('flame', 1) if hot > .6 else C('ember', 4)
            c.dot(x, y, code); c.glow[y, x] = code
            c.dot(x, y + 1, C('ember', 1 + (hot > 1.5))); c.glow[y + 1, x] = C('ember', 2 + (hot > 1.5))
    c.map(22, 35, ['98', '.8', '87'], K)
    lay(c, lambda n: n.map(4, 14, ['...bccb...', '..b....b..', '.dddddddc.', 'dcccccccba', '.dcbbbbba.', '.dcbbbbba.', '.dcbbbbba.', '.ccbbbbaa.', '.cbbbbbaa.', '..bbbbaa..', '..aaaaaa..'], K), line=(IRON, 0))   # the pot
    c.map(6, 16, ['.PQQP.'], {'P': C('thatch', 2), 'Q': C('thatch', 3)})
    for k, x in enumerate((19, 19, 19)):                                      # three bowls, warming
        y = 23 - k * 3
        lay(c, lambda n: n.map(x, y, ['yyxxxxw', '.yxxww.'], K), line=(IRON, 0))
    return c


def oil_drum():
    """Forty gallons, a brass tap, and a tin under it, for a drop is a drop."""
    c, yy, xx, cx, y1 = piece(1, 1, 12, 1)
    drum(c, 9.5, 5, y1, 7, .6, (9, 21), 'tar', -1, (-.5, .3))
    m = ellipse(c.h, c.w, 9.5, 5, 7, 2.4)
    c.fill(m, 'tar', 3); c.fill(ellipse(c.h, c.w, 9.5, 5.4, 5.6, 1.6), 'tar', 1); c.rect(11, 5, 13, 5, C('gilt', 2))
    c.rect(8, 12, 12, 15, C('madder', 2)); c.rect(8, 12, 12, 12, C('madder', 3)); c.map(9, 12, ['.y', 'yY', 'YY'], {'y': C('amber', 3), 'Y': C('amber', 4)})   # a flame painted on it: mind yours
    c.map(8, 19, ['999', '.8.', '.7.'], K)
    c.dot(9, 23, C('amber', 4))
    lay(c, lambda n: n.map(5, y1 - 3, ['yxxxxxxw', 'x.4443.v', '.xwwwwv.', '.wwwvvv.'], {**K, '4': C('amber', 2), '3': C('amber', 1)}), line=('tar', 0))
    return stand(c, 1, 1)


def glass_crate():
    """Chimneys in straw, a dozen: eleven, since Tuesday."""
    c, yy, xx, cx, y1 = piece(1, 1, 4)
    c.rect(3, 6, 14, 10, C('hide', 0))
    for i, x in enumerate((4, 7, 10)):
        c.map(x, 2 + i % 2, ['zzx', 'z.x', 'z.w', 'z.x', 'yxw'], K)
    c.map(3, 7, ['.5.4..5..4.5', '545454554545', '454545445454'], {'5': C('straw', 3), '4': C('straw', 2)})
    slats(c, 2, 10, 15, y1, 4, 'hide', 2, (3, 5))
    for y in (10, 15):
        c.rect(2, y, 15, y + 1, C('hide', 3)); c.rect(2, y, 15, y, C('hide', 4)); c.rect(2, y + 2, 15, y + 2, C('hide', 0))
    c.map(5, 12, ['x.x', 'yxy', '.y.'], {'x': C('madder', 2), 'y': C('madder', 1)})                                                          # a goblet, painted: this way up
    return stand(c, 1, 1)


def powder_box():
    """His: a powder box, empty he believes, and Tuesday's newspaper to soften it."""
    c, yy, xx, cx, y1 = piece(1, 1, 0)
    c.rect(2, 5, 15, y1, C('hide', 2)); slats(c, 2, 8, 15, y1, 21, 'hide', 2, (4, 6))
    c.rect(2, 3, 15, 8, C('hide', 3)); c.rect(2, 8, 15, 8, C('hide', 4)); c.rect(2, 9, 15, 9, C('hide', 0))
    c.rect(4, 3, 13, 6, C('ivory', 2)); c.rect(4, 3, 13, 3, C('ivory', 3)); c.rect(5, 5, 8, 5, C('ivory', 1)); c.rect(10, 5, 12, 5, C('ivory', 1)); c.rect(4, 7, 13, 7, C('ivory', 0))
    c.map(8, 11, ['.y', 'yY', 'YY'], {'y': C('madder', 2), 'Y': C('madder', 3)})
    for x in (3, 14):
        c.rect(x, 9, x, y1, C(IRON, 2)); c.dot(x, 10, C(IRON, 4)); c.dot(x, y1 - 1, C(IRON, 4))
    return stand(c, 1, 1)


def scuttle():
    """Coal, and the shovel that knows how much of it."""
    c, yy, xx, cx, y1 = piece(1, 1, 3, 1)
    pail = poly(c.h, c.w, [(3, 9), (15, 9), (13, y1), (5, y1)])
    c.fill(pail, 'rust', 2); c.fill(pail & (xx < 6), 'rust', 3); c.fill(pail & (xx > 12), 'rust', 1); c.rect(3, 9, 15, 9, C('rust', 4)); c.rect(4, 14, 14, 14, C('rust', 1))
    lay(c, lambda n: n.map(4, 4, ['...cd.....', '.dcbbdc...', 'dcbbccbbd.', 'cbbabbaacb', 'bbaabaaabb'], K), line=(IRON, 0))
    lay(c, lambda n: (n.line(11, 7, 17, 1, C('hide', 3)), n.dot(17, 1, C('hide', 4)), n.dot(18, 2, C('hide', 2))), line=(IRON, 0))
    return stand(c, 1, 1)


def rug_canary():
    """Hers too: a round of plaited rags, the only colour he owns."""
    c = Cel(50, 34)
    yy, xx = np.mgrid[0:34, 0:50]
    r = np.hypot((xx - 24.5) / 22.5, (yy - 16.5) / 14.5)
    for q, ramp, t in ((1, 'madder', 1), (.9, 'canvas', 3), (.78, 'water', 1), (.62, 'madder', 2), (.46, 'canvas', 3), (.32, 'water', 1), (.16, 'madder', 2)):
        c.fill(r < q, ramp, t)
    turn = (np.degrees(np.arctan2((yy - 16.5) / 14.5, (xx - 24.5) / 22.5)) // 9).astype(int)
    c.shade((r < 1) & (turn % 2 == 0) & ((yy + xx) % 3 == 0), -1); c.shade((r > .93) & (r < 1) & (yy > 17), -1)
    return c, {'foot': [25, 33], 'cells': [3, 2], 'flat': True}


def cot(wool, t, seed, bands=None, up=7, knob='gilt', ticking='plaster'):
    """A bedstead of old pit pipe, a straw tick, a blanket. What differs is the blanket, and who is under it."""
    c, yy, xx, cx, y1 = piece(1, 2, up)
    x1 = c.w - 3
    for x in range(5, x1 - 2, 3):
        c.rect(x, 5, x, up + 5, C(IRON, 2))
    for x in (2, x1 - 1):
        c.rect(x, 3, x, y1, C(IRON, 3)); c.rect(x + 1, 3, x + 1, y1, C(IRON, 1))
    c.rect(2, 4, x1, 5, C(IRON, 3)); c.rect(3, 4, x1 - 3, 4, C(IRON, 4)); c.rect(4, 6, x1 - 2, 6, C(IRON, 0))
    c.rect(4, up + 4, x1 - 2, y1 - 3, C('soot', 0))
    pillow(c, 4, up + 3, x1 - 2, up + 8)
    c.rect(3, up + 9, x1 - 1, up + 11, C(ticking, 3)); c.rect(3, up + 11, x1 - 1, up + 11, C('ivory', 1))
    for x in range(5, x1 - 1, 3):
        c.rect(x, up + 9, x, up + 10, C(ticking, 2))
    blanket(c, 3, up + 12, x1 - 1, y1 - 5, wool, t, seed, 3, bands)
    c.rect(2, y1 - 7, x1, y1 - 6, C(IRON, 3)); c.rect(2, y1 - 7, x1 - 4, y1 - 7, C(IRON, 4)); c.rect(4, y1 - 5, x1 - 2, y1 - 5, C(IRON, 0))
    for x in range(5, x1 - 2, 3):
        c.rect(x, y1 - 5, x, y1 - 2, C(IRON, 2))
    c.rect(2, y1 - 2, x1, y1 - 2, C(IRON, 2)); c.rect(2, y1 - 1, x1, y1 - 1, C(IRON, 0))
    for x in (2, x1 - 1):
        for y in (1, y1 - 9):
            c.rect(x, y, x + 1, y + 1, C(knob, 3)); c.dot(x, y, C(knob, 4)); c.dot(x + 1, y + 1, C(knob, 1))
        c.rect(x, y1, x + 1, y1, C(IRON, 0))
    return stand(c, 1, 2)


def beds(**kinds):
    """Each with its covers, which close over whoever sleeps there: bed_x and covers_x."""
    out = {}
    for name, (kind, up) in kinds.items():
        out['bed_' + name] = kind()
        out['covers_' + name] = bedclothes(kind, 4, out['bed_' + name][0].w - 5, up + 8, out['bed_' + name][0].h - 9, ('plaster', 3))
    return out


def lampman():
    low = {side: [lamps_low(f, side == 'left') for f in range(4)] for side in ('left', 'right')}
    bench = [lamp_bench(f) for f in range(4)]
    return {'lamps_wall': stand([lamps_wall(f) for f in range(4)], 7, 1, flame=[92, 12], flame2=[36, 34], burns='fire', fps=5),
            **{'lamps_' + side: stand([c for c, _ in low[side]], 3, 1, flame=[*low[side][0][1]], burns='fire', fps=5) for side in low},
            'window_soot': glazed(lamp_window(), 2, [5, 9, 24, 13]), 'chair_canary': stand([canary_chair(f) for f in range(4)], 1, 1, fps=1.2),
            'bench_lamps': stand([c for c, _ in bench], 4, 1, flame=bench[0][1]), 'stove_lamps': stand([lamp_stove(f) for f in range(4)], 2, 1, flame=[15, 36], burns='fire', steam=[9, 12], fps=5),
            'oil_drum': oil_drum(), 'glass_crate': glass_crate(), 'powder_box': powder_box(), 'scuttle': scuttle(), 'rug_canary': rug_canary(),
            **beds(lampman=(lambda: cot('slate', 1, 4, ('oldgold', 2)), 7))}


# ---- the shells

LOOKS = {'lampman': (lamp_wall, lamp_floor, 'soot')}
SHELLS = {  # look, the room's cells, its fires (px from the inner wall's left end), the cells feet go to
    'lampman': ('lampman', 16, 11, [174], [(8, 5), (4, 3), (12, 3)]),
}


def everything():
    rooms.LOOKS.update(LOOKS)
    rooms.SHELLS.update(SHELLS)
    return {**{name: rooms.shell(name) for name in SHELLS}, **lampman()}


if __name__ == '__main__':
    pack('indoors_blackiron', everything())
