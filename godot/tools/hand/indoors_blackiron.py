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
        out['covers_' + name] = bedclothes(kind, 4, out['bed_' + name][0].w - 5, up + 8, out['bed_' + name][0].h - 12, ('plaster', 3))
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


# ---- the shift's


SHEETS = [('rust', 1), ('slate', 1), ('ash', 2), ('rust', 2), ('tar', 2), ('ash', 1), ('slate', 1), ('rust', 1), ('soot', 2)]


def shift_wall(c):
    """Whatever was too bent for the roof, beaten flat and nailed over the draughts, between props that held a gallery up for thirty years."""
    g = rng(4)
    rooms.stones(c, 24, 31, 29, 1, 8, (12, 22))
    x, k = -6, 0
    while x < c.w:
        n = int(g.integers(17, 30)); ramp, t = SHEETS[k % len(SHEETS)]; k += 1
        y0, y1 = 5, 23 - int(g.integers(0, 2))
        c.rect(x, y0, x + n, y1, C(ramp, t))
        for i in range(x + 3, x + n - 1, 4):                                  # its waves are still there, if one knows
            c.rect(i, y0 + 1, i, y1 - 1, C(ramp, max(0, t - 1)))
        c.rect(x, y0, x, y1, C(ramp, t + 1)); c.rect(x + n, y0, x + n, y1, C('ink', 0)); c.rect(x, y1, x + n, y1, C('ink', 0))
        for a in (x + 2, x + n - 3):
            c.dot(a, y1 - 2, C(ramp, t + 2)); c.dot(a, 9, C(ramp, t + 2)); c.rect(a, 10, a, 10 + int(g.integers(1, 5)), C('rust', 1 if ramp != 'rust' else 0))
        x += n + 1
    rooms.plate(c, 7, 'cocoa', 2)
    for i, px in enumerate((38, 119, 229)):                                   # the props: spruce, in its bark, a lid on its head and a wedge to argue with the roof
        if px + 6 > c.w:
            continue
        for j, t in enumerate((4, 3, 3, 2, 1, 0)):
            c.rect(px + j, 7, px + j, 31, C('hide', t))
        for y in (11 + i * 2, 18 + i, 26 - i):
            c.rect(px + 1, y, px + 3, y, C('hide', 1)); c.dot(px + 4, y + 1, C('hide', 0))
        c.rect(px - 4, 4, px + 9, 7, C('hide', 3)); c.rect(px - 4, 4, px + 9, 4, C('hide', 4)); c.rect(px - 4, 7, px + 9, 7, C('hide', 1)); c.rect(px - 4, 8, px + 9, 8, C('ink', 0)); c.rect(px, 8, px + 5, 8, C('hide', 1)); c.rect(px + 1, 3, px + 5, 3, C('hide', 2))


def shift_floor(c, worn):
    """Railway sleepers side by side: each has the pale places where a rail sat, and the bolt holes, which are known to the broom."""
    g = rng(12)
    woods = [('basalt', 2), ('char', 2), ('basalt', 2), ('ashfield', 2), ('char', 2)]
    y = 0
    while y < c.h:
        h = int(g.integers(11, 14)); h = c.h - y if c.h - y - h < 11 else h
        x = -int(g.integers(4, 62))
        while x < c.w:
            n = int(g.integers(66, 82)); ramp, t = woods[int(g.integers(len(woods)))]
            c.rect(x, y, x + n - 1, y + h - 1, C(ramp, t)); c.rect(x, y + h - 2, x + n - 1, y + h - 2, C(ramp, t - 1)); c.rect(x, y + h - 1, x + n - 1, y + h - 1, C('ink', 0)); c.rect(x + n - 1, y, x + n - 1, y + h - 1, C('ink', 0))
            strokes(c, x + 1, y + 1, x + n - 3, y + h - 3, int(g.integers(9999)), 150, (9, 26), .22)
            for a in (x + 13, x + n - 22):
                if g.random() < .45:                                          # paler, from edge to edge: the iron kept the weather off
                    c.rect(a, y, a + 8, y + h - 3, C(ramp, t + 1)); c.rect(a, y + h - 3, a + 8, y + h - 3, C(ramp, t))
                for b, d in ((a + 1, y + 2), (a + 7, y + h - 5)):
                    c.dot(b, d, C('ink', 0)); c.dot(b, d + 1, C('rust', 1))
            x += n
        y += h
    c.shade(worn + (noise(c.h, c.w, 23, 3, 1.6) - .5) * .9 > .9, 1)


def grate_window(biscuit):
    """The two windows of the front, from the warm side: bars, soot, and what is kept on a sill."""
    c = Cel(34, 34)
    c.rect(2, 4, 31, 20, C('hide', 2)); c.rect(2, 4, 31, 4, C('hide', 4)); c.rect(2, 4, 2, 20, C('hide', 3)); c.rect(31, 5, 31, 20, C('hide', 0)); c.rect(4, 6, 29, 18, C('ink', 0))
    a = {'a': (C('mist', 3), C('blue', 1)), 'b': (C('ash', 4), C('blue', 1)), 'c': (C('ash', 3), C('blue', 0)), 'd': (C('ash', 2), C('ink', 2))}
    for i, x in enumerate((5, 11, 17, 23)):
        c.map(x, 7, [r[i:] + r[:i] for r in ('aaabbb', 'aabbbc', 'abbbcc', 'abbccc', 'bbbccd', 'bbcccd', 'bcccdd', 'ccccdd', 'cccddd', 'ccdddd', 'cddddd')], a)
    for x in (10, 16, 22):
        c.rect(x, 6, x, 18, C(IRON, 2)); c.dot(x, 7, C(IRON, 4))
    c.rect(4, 12, 29, 12, C(IRON, 2)); c.rect(5, 12, 9, 12, C(IRON, 4))
    c.rect(1, 20, 32, 22, C('hide', 2)); c.rect(1, 20, 32, 20, C('hide', 4)); c.rect(2, 22, 31, 22, C('hide', 0))
    if biscuit:                                                               # the tin; it has been counted
        lay(c, lambda n: n.map(19, 14, ['rrrrrrrr', 'qRyyyRrq', 'qryYYyrq', 'qryyyyrq', 'qqqqqqqq', '.pppppp.'], {'r': C('madder', 3), 'R': C('madder', 4), 'q': C('madder', 2), 'p': C('madder', 1), 'y': C('straw', 2), 'Y': C('straw', 3)}))
    else:                                                                     # a razor, a mug, a bit of mirror
        lay(c, lambda n: n.map(6, 14, ['..Ww..', '.WWwv.', '.Wwvv.', '.wvvv.', '.uuuu.'], {'W': C('mist', 5), 'w': C('mist', 4), 'v': C('mist', 2), 'u': C('hide', 2)})); lay(c, lambda n: n.map(24, 15, ['zyyx.', 'zyxxx', 'zyx.x', 'zyxxx', '.xw..'], K))
    return c


SMALLS = {'r': C('madder', 3), 'R': C('madder', 4), 'q': C('madder', 2), 'p': C('madder', 1), 'g': C('ash', 4), 'G': C('ash', 5), 'f': C('ash', 3), 'h': C('ash', 2), 'b': C('slate', 3), 'B': C('slate', 4), 'd': C('slate', 2), 'e': C('slate', 1), 'w': C('ivory', 3), 'v': C('ivory', 2), 'm': C('moss', 3), 'n': C('moss', 2),
          'y': C('straw', 2), 'x': C('hide', 2), 'k': C('ink', 0)}


def line_smalls():
    """Monday's washing: long johns, a shirt, four socks of three pairs, and at the end something nobody has asked about, very small."""
    c = Cel(66, 34)
    for x in range(2, 64):
        y = 6 + round(1.6 * np.sin((x - 2) / 62 * np.pi))
        c.dot(x, y, C('hide', 4 if x % 5 else 2))
    c.rect(1, 4, 2, 7, C(IRON, 3)); c.rect(63, 4, 64, 7, C(IRON, 3))
    lay(c, lambda n: n.map(4, 7, ['.GggggggGf.', 'GgggfgggfgG', 'ggGggkggfgg', 'gfGggggffhg', 'g.Gggkgff.h', '..Ggggggf..', '..Gggkgff..', '..GggffFf..'.replace('F', 'f'), '..Ggg.gff..', '..Ggf.gff..', '..Ggf.gfh..', '..Ggf.gfh..', '..ggf.gfh..', '..hhh.hhh..'], SMALLS))
    lay(c, lambda n: n.map(19, 8, ['.RrrrrqrR.', 'RrrrqrrqrR', 'RrRrrrrqrq', 'rqRrqrrqqp', '..Rrrrrq..', '..Rrqrrq..', '..Rrrrqq..', '..rrrrqq..', '..pppppp..'], SMALLS))
    for x, rows in ((32, ['Bbbd', 'wwwv', 'Bbbd', 'wwwv', 'Bbbde', '.bbbd']), (38, ['Bbbd', 'wwwv', 'Bbbd', 'wwwv', 'Bbbde', '.bbbd']), (44, ['.mmn', '.mmn', '.mmn', '.mmnn', '.nmmn']), (50, ['yyx.', 'yyx.', 'yyx.', 'yyyx', '.xxx'])):
        lay(c, lambda n: n.map(x, 8, rows, SMALLS))
    lay(c, lambda n: n.map(57, 7, ['mmmn', 'm.mn', '.mn.', 'm..n', 'm..n'], SMALLS))
    for x in (5, 13, 20, 27, 33, 39, 46, 51, 58):
        c.rect(x, 6, x, 7, C('straw', 3))
    return c


def hooks_shift():
    """Four hooks, three lamps. Where the fourth hung, the board is still clean, in the shape of it."""
    c = Cel(66, 34)
    c.rect(2, 7, 63, 26, C('cocoa', 1)); c.rect(2, 7, 63, 7, C('cocoa', 3)); c.rect(2, 7, 2, 26, C('cocoa', 2)); c.rect(2, 26, 63, 26, C('ink', 0)); c.rect(63, 8, 63, 26, C('cocoa', 0)); c.rect(3, 16, 62, 16, C('cocoa', 0))
    big = ['...h...', '..h.h..', '...h...', '..ddc..', '.dcccb.', '..dcb..', '.dcccba', '.mmnmm.', '.mGgnm.', '.mGgnm.', '.mggnm.', '.dcccba', 'dcccbba', '.bbbaa.']
    metal = {'a': C('gilt', 0), 'b': C('gilt', 1), 'c': C('gilt', 2), 'd': C('gilt', 3), 'h': C(IRON, 4), 'm': C('tar', 0), 'n': C('tar', 1), 'g': C('tar', 2), 'G': (C('tar', 4), C('amber', 2))}
    dull = {**metal, 'a': C(IRON, 0), 'b': C(IRON, 1), 'c': C(IRON, 2), 'd': C(IRON, 4)}
    for i, x in enumerate((6, 21, 36, 51)):
        if i == 2:                                                            # this one
            for j, row in enumerate(big[3:]):
                for k, ch in enumerate(row):
                    if ch != '.':
                        c.dot(x + k, 12 + j, C('hide', 2 + (j < 1 or k == 1)))
        c.map(x + 2, 7, ['.d.', '.d.', 'dc.', 'c.c', '.c.'], K)
        if i != 2:
            lay(c, lambda n: n.map(x, 9, big, dull if i == 1 else metal))
        c.rect(x + 1, 24, x + 5, 25, C('gilt', 2)); c.rect(x + 1, 24, x + 4, 24, C('gilt', 3))
    return c


def stove_shift(frame):
    """It was the boiler of the first winding engine. It has been retired to the warmest job in Blackiron, and does it all night."""
    c, yy, xx, cx, y1 = piece(2, 1, 32)
    iron = lambda t: C(IRON, t)
    c.rect(11, 1, 17, 20, iron(2)); c.rect(11, 1, 11, 20, iron(4)); c.rect(12, 1, 12, 20, iron(3)); c.rect(16, 1, 17, 20, iron(0))                # the pipe up
    for y in (5, 14):
        c.rect(10, y, 18, y + 1, C('rust', 2)); c.rect(10, y, 14, y, C('rust', 3)); c.rect(10, y + 1, 18, y + 1, C('rust', 0))
    c.rect(28, y1 - 14, 33, y1 - 9, iron(2)); c.rect(28, y1 - 14, 33, y1 - 14, iron(4)); c.rect(28, y1 - 9, 33, y1 - 9, iron(0)); c.rect(28, y1 - 15, 29, y1 - 8, C('rust', 2)); c.rect(28, y1 - 15, 28, y1 - 8, C('rust', 3))   # and the one that warms the boots
    for x in (5, 23):
        c.rect(x, y1 - 4, x + 3, y1, iron(1)); c.rect(x, y1 - 4, x, y1, iron(3))
    body = (np.hypot((xx - 15.5) / 13.2, (yy - (y1 - 14)) / 14.6) < 1) & (yy <= y1 - 3) | (np.abs(xx - 15.5) <= 13) & (yy >= y1 - 14) & (yy <= y1 - 3)
    u = (xx - 15.5) / 13.2
    c.fill(body, IRON, np.select([u < -.72, u < -.42, u < .5, u < .82], [3, 3, 2, 1], 0)); c.fill(body & ~move(body, 0, 1) & (u < .3), IRON, 4)
    for x in range(4, 29, 4):                                                 # rivets
        c.dot(x, y1 - 14, iron(4)); c.dot(x, y1 - 13, iron(0))
    c.rect(3, y1 - 4, 28, y1 - 3, C('rust', 1)); c.rect(3, y1 - 4, 14, y1 - 4, C('rust', 2))
    door = np.hypot((xx - 15.5) / 7.4, (yy - (y1 - 8)) / 6.4) < 1
    c.fill(grow(door), IRON, 3); c.fill(door, IRON, 0)
    beat = (0, 2, 1, 3)[frame % 4]
    for y in range(y1 - 13, y1 - 3):                                          # its door stands open: the fire is company
        for x in range(9, 23):
            if not door[y, x]:
                continue
            up = (y1 - 4 - y) + ((x * 5 + beat * 3) % 7) * .35 + abs(x - 15.5) * .55
            code = C('flame', 4) if up < 3.2 else C('flame', 3) if up < 4.8 else C('flame', 2) if up < 6.4 else C('flame', 1) if up < 7.8 else C('ember', 1)
            c.dot(x, y, code); c.glow[y, x] = code
    c.map(9, y1 - 5, ['.cb..dcb..cb..', 'cbbaccbbacbbab'], K)
    c.rect(21, y1 - 11, 23, y1 - 9, C('gilt', 2)); c.dot(21, y1 - 11, C('gilt', 4))
    lay(c, lambda n: n.map(19, y1 - 36, ['...ttt...', '...sr....', '.ssssrrq.', 'tsssrrrqq', '.tssrrrq.q', '.tssrrrq.q', '.tssrrrqq.', '.ssssrrq..', '.ssrrrqq..', '.qqqqqpp..'], {**K, 't': C('water', 4), 's': C('water', 3), 'r': C('water', 2), 'q': C('water', 1), 'p': C('water', 0)}), line=(IRON, 0))   # the coffee pot: enamel, chipped
    c.map(21, y1 - 31, ['a', '.', 'a'], K)
    c.rect(18, y1 - 27, 29, y1 - 26, iron(3)); c.rect(18, y1 - 26, 29, y1 - 26, iron(1))
    return c


BOOT = ['..4332', '..4321', '..3221', '..3221', '..3221', '.33221', '432221', '322221', 'kkk.kk']


def boot_pair(c, x, y, tall, ramp, small=False):
    """Two of them, a toe behind a heel. `y`: the row their soles are on; `tall`: how much of the leg is left."""
    rows = ['.43', '.32', '432', 'kkk'] if small else BOOT[:tall - 5] + BOOT[5:]
    letters = {**{q: C(ramp, int(q)) for q in '1234'}, 'k': C(IRON, 1)}
    back = {**{q: C(ramp, max(0, int(q) - 1)) for q in '1234'}, 'k': C(IRON, 0)}
    c.map(x + (2 if small else 5), y - len(rows) + 1, rows, back); c.map(x, y - len(rows) + 1, rows, letters)


def pipe_boots():
    """Six pairs on the hottest yard of pipe in the valley; and a seventh, very small."""
    c, yy, xx, cx, y1 = piece(5, 1, 13)
    iron = lambda t: C(IRON, t)
    for x in (10, 40, 68):                                                    # it lies on three trestles that were chairs
        c.rect(x, y1 - 7, x + 2, y1, C('hide', 2)); c.rect(x, y1 - 7, x, y1, C('hide', 3)); c.rect(x - 3, y1 - 1, x + 5, y1, C('hide', 1)); c.rect(x - 3, y1 - 1, x + 5, y1 - 1, C('hide', 2))
    c.rect(1, y1 - 12, 76, y1 - 7, iron(2)); c.rect(1, y1 - 12, 76, y1 - 12, iron(4)); c.rect(1, y1 - 11, 76, y1 - 11, iron(3)); c.rect(1, y1 - 8, 76, y1 - 7, iron(0))
    c.rect(75, y1 - 28, 80, y1 - 7, iron(2)); c.rect(75, y1 - 28, 75, y1 - 13, iron(4)); c.rect(80, y1 - 28, 80, y1 - 7, iron(0)); c.rect(75, y1 - 7, 80, y1 - 7, iron(0)); c.dot(80, y1 - 7, -1)   # and goes up, and out
    for x in (24, 54):
        c.rect(x, y1 - 13, x + 2, y1 - 6, C('rust', 2)); c.rect(x, y1 - 13, x, y1 - 6, C('rust', 3)); c.rect(x + 2, y1 - 12, x + 2, y1 - 6, C('rust', 0))
    c.rect(74, y1 - 21, 80, y1 - 20, C('rust', 2)); c.rect(74, y1 - 20, 80, y1 - 20, C('rust', 0))
    for x, tall, ramp in ((1, 9, 'boot'), (12, 8, 'soot'), (27, 9, 'tan'), (38, 8, 'cocoa'), (49, 9, 'soot'), (57, 7, 'boot')):
        lay(c, lambda n: boot_pair(n, x, y1 - 13, tall, ramp))
    lay(c, lambda n: boot_pair(n, 68, y1 - 13, 4, 'moss', True))
    return stand(c, 5, 1, steam=[61, y1 - 22])


def table_draughts(frame):
    """The board is chalked on the table. Coal against chalk: the coal is winning, on points and on warmth."""
    c, yy, xx, cx, y1 = piece(2, 1, 9, 2)
    for x in (4, 30):
        leg(c, x, 17, y1, 3, T, 2)
    c.rect(6, y1 - 4, 31, y1 - 3, C(T, 1)); c.rect(6, y1 - 4, 31, y1 - 4, C(T, 2))
    top(c, 2, 5, 35, 17, 23, 3, T, 3, (11,))
    for j in range(5):
        for i in range(8):
            if (i + j) % 2:
                c.rect(8 + i * 2, 6 + j * 2, 9 + i * 2, 7 + j * 2, C('ash', 4))
    c.rect(7, 5, 24, 5, C('ash', 3)); c.rect(7, 16, 24, 16, C('ash', 3)); c.rect(7, 5, 7, 16, C('ash', 3)); c.rect(24, 5, 24, 16, C('ash', 3))
    for x, y in ((8, 14), (12, 14), (16, 12), (20, 14), (14, 10)):
        c.rect(x, y, x + 1, y + 1, C('mist', 5)); c.rect(x, y + 1, x + 1, y + 1, C('mist', 3))
    for x, y in ((8, 6), (12, 6), (18, 8), (22, 6), (10, 10), (20, 10), (16, 6)):
        c.rect(x, y, x + 1, y + 1, C('ink', 0)); c.dot(x, y, C(IRON, 4))
    lay(c, lambda n: n.map(27, 1, ['..h..', '.dcb.', 'dcbba', '.mnm.', '.GGm.', '.ggm.', 'dcbba', '.bba.'], {'h': C(IRON, 4), 'a': C('gilt', 1), 'b': C('gilt', 2), 'c': C('gilt', 3), 'd': C('gilt', 4), 'm': (C('flame', 2), C('flame', 2)), 'n': (C('flame', 1), C('flame', 1)), 'G': (C('flame', 4), C('flame', 4)), 'g': (C('flame', 3), C('flame', 3 + frame % 2))}), line=(T, 0))
    lay(c, lambda n: n.map(28, 12, ['zyyx.', 'zyxxx', 'zyx.x', 'zyxxx'], K), line=(T, 0))
    c.rect(3, 9, 5, 9, C('straw', 3)); c.rect(3, 10, 5, 10, C('straw', 1))    # half a biscuit: the stake
    return c


def keg_seat():
    """Nails, two hundredweight; and a cushion, for the length of the game."""
    c, yy, xx, cx, y1 = piece(1, 1, 0)
    drum(c, 8.5, 5, y1, 5.6, .8, (9, 13), 'hide', 0)
    lay(c, lambda n: (n.rect(3, 2, 14, 6, C('madder', 2)), n.rect(3, 2, 14, 2, C('madder', 4)), n.rect(3, 6, 14, 6, C('madder', 1)), n.rect(7, 3, 8, 5, C('canvas', 3)), n.rect(11, 3, 11, 5, C('canvas', 3))), line=('hide', 0))
    return stand(c, 1, 1)


def basin_tin():
    """Clear at one end and black at the other. One starts at the wrong end once."""
    c, yy, xx, cx, y1 = piece(4, 1, 6)
    for x in (8, 53):
        c.line(x - 3, y1, x + 2, 14, C('hide', 2)); c.line(x - 2, y1, x + 3, 14, C('hide', 3)); c.line(x + 5, y1, x, 14, C('hide', 1)); c.line(x + 6, y1, x + 1, 14, C('hide', 2)); c.rect(x - 1, y1 - 4, x + 4, y1 - 4, C('hide', 2))
    c.rect(2, 9, 63, 16, C('ash', 3)); c.rect(2, 9, 63, 9, C('ash', 5)); c.rect(2, 14, 63, 16, C('ash', 2)); c.rect(2, 16, 63, 16, C('ash', 1)); c.rect(63, 10, 63, 16, C('ash', 1)); c.rect(2, 9, 2, 16, C('ash', 5))
    for x in range(12, 60, 11):
        c.rect(x, 11, x, 15, C('ash', 1)); c.rect(x + 1, 11, x + 1, 15, C('ash', 4))
    c.rect(4, 5, 61, 8, C('ink', 0)); c.rect(2, 3, 63, 4, C('ash', 4)); c.rect(2, 3, 63, 3, C('ash', 5)); c.rect(2, 3, 3, 9, C('ash', 5)); c.rect(62, 4, 63, 9, C('ash', 2))
    for x in range(4, 62):                                                    # the water, from clean to finished
        q = (x - 4) / 58 + ((x * 7) % 5 - 2) * .012
        ramp, t = ('ice', 2) if q < .16 else ('mist', 2) if q < .32 else ('tar', 4) if q < .5 else ('tar', 3) if q < .68 else ('tar', 1) if q < .85 else ('ink', 0)
        c.rect(x, 5, x, 8, C(ramp, t))
    for x, n, t in ((6, 6, 'ice'), (22, 4, 'mist'), (37, 5, 'ash')):
        c.rect(x, 6, x + n, 6, C(t, 4))
    lay(c, lambda n: n.map(16, 2, ['.pP..', 'pPPo.'], {'P': C('straw', 3), 'p': C('straw', 4), 'o': C('straw', 1)}), line=('ash', 1))         # soap, yellow, the size of a tooth
    lay(c, lambda n: n.map(47, 3, ['GGggggf', 'GgggggF', 'GrrrrrF', 'GggggfF', 'GggggfF', 'GrrrrrF', 'GgggffF', 'Ggggf.F', '.g.f.f.'], {'G': C('plaster', 4), 'g': C('plaster', 3), 'f': C('ivory', 1), 'F': C('ivory', 2), 'r': C('madder', 2)}), line=('ash', 0))   # the towel, by now
    lay(c, lambda n: n.map(27, y1 - 7, ['.c......c.', 'c.cccccc.c', 'dcccccccba', 'dccccccbba', '.dccccbba.', '.dccccbba.', '.ccccbbaa.'], K))
    return stand(c, 4, 1)


def crate_feet():
    """The bed is six foot; he isn't. A crate, a cushion on it, and the matter was closed."""
    c, yy, xx, cx, y1 = piece(1, 1, 0)
    slats(c, 2, 7, 15, y1, 31, 'hide', 2, (4, 6)); c.rect(2, 6, 15, 8, C('hide', 3)); c.rect(2, 6, 15, 6, C('hide', 4)); c.rect(2, 9, 15, 9, C('hide', 0)); c.rect(2, y1 - 1, 15, y1, C('hide', 1))
    lay(c, lambda n: (n.rect(3, 2, 14, 6, C('slate', 3)), n.rect(3, 2, 14, 2, C('slate', 4)), n.rect(3, 6, 14, 6, C('slate', 1)), n.rect(9, 3, 11, 5, C('madder', 2)), n.dot(9, 3, C('madder', 3))), line=('hide', 0))
    return stand(c, 1, 1)


def bed_snikt():
    """Four crates, one cart wheel, no plan."""
    c, yy, xx, cx, y1 = piece(1, 2, 14, 5)
    r = np.hypot(xx - 13.5, yy - 12.5)
    c.fill(r < 10.9, 'hide', 2); c.fill(r < 8.5, 'ink', 0)
    for k in range(8):
        a = k * np.pi / 4 + .2
        c.line(13, 12, int(round(13.5 + np.cos(a) * 8.8)), int(round(12.5 + np.sin(a) * 8.8)), C('hide', 3 if k in (3, 4, 5) else 2))
    c.fill((r < 10.9) & (r > 9.6) & (xx + yy < 24), 'hide', 4); c.fill((r < 10.9) & (r > 9.8) & (xx + yy > 30), 'hide', 0); c.fill(r < 3, IRON, 3); c.fill(r < 1.4, IRON, 1)
    for i, (x0, y0) in enumerate(((3, 18), (14, 18), (3, 32), (14, 32))):     # the crates, each from somebody else's delivery
        t = (2, 3, 3, 2)[i]
        c.rect(x0, y0, x0 + 10, y0 + 13, C('hide', t)); c.rect(x0, y0, x0 + 10, y0, C('hide', t + 1)); c.rect(x0 + 10, y0, x0 + 10, y0 + 13, C('hide', 0))
    c.rect(4, 19, 23, y1 - 8, C('soot', 0))
    lay(c, lambda n: (n.rect(5, 20, 22, 25, C('canvas', 3)), n.rect(5, 20, 22, 20, C('canvas', 4)), n.rect(5, 25, 22, 25, C('canvas', 1)), n.map(4, 20, ['c', 'c'], {'c': C('canvas', 2)}), n.rect(12, 22, 15, 22, C('canvas', 2))), line=('soot', 0))
    c.rect(4, 26, 23, 28, C('canvas', 2)); c.rect(4, 28, 23, 28, C('canvas', 1))
    blanket(c, 4, 29, 23, y1 - 7, 'moss', 2, 2, 3)
    c.rect(8, 31, 13, 35, C('canvas', 3)); c.rect(8, 35, 13, 35, C('canvas', 1)); c.rect(16, 34, 20, 37, C('madder', 2)); c.rect(16, 37, 20, 37, C('madder', 1)); c.map(9, 32, ['.yy.', 'yYyY', '.yy.'], {'y': C('straw', 2), 'Y': C('hide', 2)})   # patches: a flour sack, somebody's waistcoat
    slats(c, 3, y1 - 7, 24, y1 - 1, 8, 'hide', 2, (5, 8)); c.rect(3, y1 - 7, 24, y1 - 7, C('hide', 4)); c.rect(3, y1 - 6, 24, y1 - 6, C('hide', 3)); c.rect(13, y1 - 6, 14, y1 - 1, C('hide', 0)); c.rect(3, y1, 24, y1, C('hide', 0))
    c.map(6, y1 - 4, ['k.kk', 'k.k.'], {'k': C('ink', 1)}); c.map(17, y1 - 4, ['rrr', 'r.r'], {'r': C('madder', 2)})
    return stand(c, 1, 2)


def marked(kind, more):
    """`kind`, with what makes that bed somebody's: `more` draws it."""
    def drawn():
        cel, facts = kind()
        more(cel)
        return cel, facts
    return drawn


def shift_beds():
    """Six pit-pipe beds, and never the same blanket twice."""
    cap = lambda c: lay(c, lambda n: n.map(12, 1, ['..xxx..', '.xxxww.', 'xxxxwwv', '..vvvvv'], K), line=(IRON, 0))
    scarf = lambda c: lay(c, lambda n: n.map(15, 3, ['.rr', 'Rrr', 'Rrq', '.rq', '.Rq', '.rq', '.Rq', '.rq', '..q'], SMALLS), line=(IRON, 0))
    def patches(c):
        c.rect(5, 24, 9, 28, C('madder', 2)); c.rect(5, 28, 9, 28, C('madder', 1)); c.rect(11, 27, 15, 31, C('slate', 3)); c.rect(11, 31, 15, 31, C('slate', 2)); c.rect(13, 21, 16, 24, C('moss', 3))
    def book(c):
        lay(c, lambda n: n.map(12, 13, ['RrrqW', 'RrrqW', 'rrqqv'], {**SMALLS, 'W': C('plaster', 4)}), line=('ivory', 1))
    def watch(c):
        c.rect(3, 6, 3, 8, C('gilt', 2)); c.map(2, 9, ['.g.', 'gWg', '.G.'], {'g': C('gilt', 3), 'W': C('plaster', 5), 'G': C('gilt', 1)})
    return beds(tall=(marked(lambda: cot('madder', 1, 3, ('madder', 2), knob='ash'), cap), 7), lass=(marked(lambda: cot('moss', 2, 7, ('moss', 3), knob='ash'), scarf), 7), big=(marked(lambda: cot('oldgold', 2, 11, None, knob='ash'), patches), 7),
                lad=(marked(lambda: cot('blue', 0, 5, ('blue', 1), knob='ash'), book), 7), fore=(marked(lambda: cot('ash', 2, 9, ('madder', 2), knob='ash'), watch), 7), spare=(lambda: cot('linen', 2, 13, ('linen', 3), knob='ash'), 7), snikt=(bed_snikt, 17))


def shift():
    made = shift_beds()
    cel, facts = made['bed_lad']
    made['bed_lad'] = (cel, {**facts, 'flame': [9, 28], 'reach': 46})         # the fourth lamp
    return {**made, 'window_grate': glazed(grate_window(False), 2, [5, 7, 24, 11]), 'window_grate_2': glazed(grate_window(True), 2, [5, 7, 24, 11]), 'line_smalls': hang(line_smalls(), 4), 'hooks_shift': hang(hooks_shift(), 4),
            'stove_shift': stand([stove_shift(f) for f in range(4)], 2, 1, flame=[16, 40], burns='hearth', fps=7), 'pipe_boots': pipe_boots(), 'table_draughts': stand([table_draughts(f) for f in range(2)], 2, 1, flame=[29, 6], burns='fire', fps=3),
            'keg_seat': keg_seat(), 'basin_tin': basin_tin(), 'crate_feet': crate_feet()}


# ---- Dagny's


def white_wall(c):
    """The same stones as outside, limewashed every spring, and black for a hand's height along the floor, where nobody can win."""
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    c.rect(0, 5, c.w - 1, 31, C('plaster', 4))
    g = rng(8)
    y = 6
    while y < 28:
        h, x = int(g.integers(5, 8)), -int(g.integers(0, 9))
        while x < c.w:                                                        # each stone shows by its lower edge alone
            n = int(g.integers(9, 21))
            c.rect(x + 2, y + h - 1, x + n - 3, y + h - 1, C('plaster', 3)); c.rect(x + n - 1, y + 2, x + n - 1, y + h - 3, C('plaster', 3)); c.dot(x + n - 2, y + h - 2, C('plaster', 3))
            if g.random() < .22:
                c.rect(x + 2, y + h - 1, x + n // 2, y + h - 1, C('ivory', 2))
            x += n
        y += h
    c.fill((yy > 4) & (yy < 6.6 + (noise(c.h, c.w, 21, 5) - .4) * 3), 'ivory', 2)
    rooms.plate(c, 13, 'drift', 3)
    c.rect(0, 28, c.w - 1, 31, C('soot', 1)); c.rect(0, 28, c.w - 1, 28, C('soot', 3)); c.rect(0, 31, c.w - 1, 31, C('ink', 0))


def white_floor(c, worn):
    """Deal, scrubbed with sand every evening until it gives in. The grain stands up; the knots have been apologised to."""
    rooms.boards(c, 41, [('silt', 4), ('moult', 4), ('silt', 4)], (9, 12), (60, 130), worn * .6, .2)


LEAF = {'d': C('leaf', 1), 'l': C('leaf', 2), 'm': C('leaf', 3), 'n': C('dry', 3), 'o': C('leaf', 4)}


def pea(c, x, y, k):
    """A sweet pea open: its two raised petals, its keel."""
    ramp = ('petal', 'lilac', 'petal', 'wine', 'lilac', 'plaster')[k % 6]
    a, b = {'petal': (4, 2), 'lilac': (4, 2), 'wine': (4, 3), 'plaster': (5, 3)}[ramp]
    c.dot(x, y, C(ramp, a)); c.dot(x + 1, y, C(ramp, a)); c.dot(x, y + 1, C(ramp, b)); c.dot(x + 1, y + 1, C(ramp, a - 1)); c.dot(x + (k % 2), y + 2, C(ramp, b))


def vine(c, pts, seed, thick=2.0, bloom=.3, till=None):
    """Sweet peas along `pts`: leaves in pairs, dark ones first, then the flowers, which look out of it on the light's side."""
    g = rng(seed)
    walk = []
    for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
        n = max(1, int(np.hypot(x1 - x0, y1 - y0)))
        walk += [(x0 + (x1 - x0) * i / n, y0 + (y1 - y0) * i / n) for i in range(n)]
    for tones, off, share in ((('leaf', 1), 0, 1.0), (('leaf', 2), -.4, .8), (('leaf', 3), -.8, .5), (('leaf', 4), -1.2, .22)):
        for x, y in walk:
            if g.random() < share:
                a, b = x + g.normal() * thick * .55 + off * .5, y + g.normal() * thick * .55 + off
                c.dot(int(round(a)), int(round(b)), C(*tones)); c.dot(int(round(a)) + 1, int(round(b)), C(*tones))
    last = -9
    for i, (x, y) in enumerate(walk):
        if i - last > 5 and g.random() < bloom:
            pea(c, int(round(x + g.normal() * thick * .5)), int(round(y - 1 + g.normal() * thick * .4)), int(g.integers(6))); last = i


def wheel_peas(frame):
    """Six foot of pit wheel in a horse trough, and sweet peas up it to the ceiling. He gives it a quarter turn every hour, so that they all have the window."""
    c, yy, xx, cx, y1 = piece(3, 1, 30)
    X, Y, R = 24.5, 21., 16.6
    for x, top_ in ((5, 1), (12, 1), (38, 1), (45, 1)):                       # strings, to the beam
        c.line(x, y1 - 10, x + (2 if x < 24 else -1), top_, C('drift', 4))
    r = np.hypot(xx - X, yy - Y)
    for k in range(4):
        a = k * np.pi / 4 + .39
        p, q = (int(round(X + np.cos(a) * 14)), int(round(Y + np.sin(a) * 14))), (int(round(X - np.cos(a) * 14)), int(round(Y - np.sin(a) * 14)))
        c.line(*q, *p, C('slate', 2)); c.line(q[0] + 1, q[1], p[0] + 1, p[1], C('slate', 1))
    rim = (r < R) & (r > R - 3.4)
    c.fill(rim, 'slate', 2); c.fill(rim & (r > R - 1.3) & (xx + yy < X + Y), 'slate', 4); c.fill(rim & (r < R - 2.4) & (xx + yy > X + Y), 'slate', 3); c.fill(rim & (r > R - 1.4) & (xx + yy > X + Y + 4), 'slate', 1)
    c.fill(r < 3.8, 'rust', 3); c.fill((r < 3.8) & (xx + yy > X + Y + 1), 'rust', 2); c.fill(r < 1.3, 'rust', 0); c.dot(23, 19, C('rust', 4))
    lay(c, lambda n: (n.rect(2, y1 - 12, 47, y1, C('stone', 2)), n.rect(2, y1 - 12, 47, y1 - 11, C('stone', 4)), n.rect(2, y1 - 10, 47, y1 - 10, C('stone', 1)), n.rect(4, y1 - 12, 45, y1 - 12, C('soil', 1)), n.rect(2, y1 - 9, 2, y1, C('stone', 3)), n.rect(47, y1 - 9, 47, y1, C('stone', 1)), n.rect(2, y1, 47, y1, C('stone', 0)),
                      n.rect(9, y1 - 6, 14, y1 - 6, C('stone', 1)), n.rect(30, y1 - 4, 37, y1 - 4, C('stone', 1)), n.rect(19, y1 - 8, 25, y1 - 8, C('stone', 3))), line=('ink', 0))
    arc = lambda a0, a1, k: [(X + np.cos(a) * (R - 1.5), Y + np.sin(a) * (R - 1.5)) for a in np.linspace(a0, a1, k)]
    vine(c, [(40, y1 - 11)] + arc(.55, -1.9, 12), 5, 2.2, .34)
    vine(c, [(8, y1 - 11)] + arc(2.7, 3.7, 6), 9, 1.7, .3)
    vine(c, [(6, y1 - 12), (6, 22), (8, 12)], 13, 1.2, .24); vine(c, [(45, y1 - 12), (45, 20), (44, 4)], 21, 1.5, .3); vine(c, [(14, y1 - 12), (13, y1 - 17)], 4, 1.4, .3)
    vine(c, [(18, y1 - 12), (30, y1 - 13), (36, y1 - 12)], 33, 1.5, .3)
    if frame:                                                                 # a bee
        bx, by = ((33, 9), (35, 8), (36, 10))[frame - 1]
        c.map(bx, by, ['.w', 'yk'], {'w': C('mist', 5), 'y': C('straw', 3), 'k': C('ink', 0)})
    return c


def window_peas():
    """The only clean window in Blackiron. It is done inside and out, on a chair, before the shift."""
    c = Cel(50, 34)
    white = lambda t: C('plaster', t)
    c.rect(3, 4, 46, 23, white(4)); c.rect(3, 4, 46, 4, white(5)); c.rect(46, 5, 46, 23, C('ivory', 1)); c.rect(3, 23, 46, 23, C('ivory', 1)); c.rect(5, 6, 44, 21, C('ivory', 1))
    sky = {'W': (C('snow', 5), C('blue', 2)), 'w': (C('ice', 4), C('blue', 1)), 'v': (C('ice', 3), C('blue', 1)), 'u': (C('ice', 2), C('blue', 0)), 'h': (C('drift', 4), C('ink', 1)), 'H': (C('drift', 3), C('ink', 1))}
    for i, x in enumerate((6, 19, 32)):
        rows = ['uvvvwwWWwwv', 'vvvwwWWwwvv', 'vvwwWWwwvvv', 'vwwWWwwvvvw', 'wwWWwwvvvww', 'wWWwwvvvwww', 'WWwwvvvwwwW', 'WwwvvvwwwWW', 'wwvvvwwwWWW', 'wvvvwwwWWWW', 'vvvhhwwWWWW', 'vvhhhhwwhhW', 'hhhhhhhhhhh', 'HHhhHHHhhHH']
        c.map(x, 7, rows if i != 1 else [r[::-1] for r in rows], sky)
        c.rect(x, 13, x + 10, 13, white(4))
    for x in (17, 18, 30, 31):
        c.rect(x, 6, x, 21, white(4 if x % 2 else 3))
    c.rect(1, 23, 48, 25, white(4)); c.rect(1, 23, 48, 23, white(5)); c.rect(2, 25, 47, 25, C('ivory', 1))
    for x in (4, 45):                                                         # muslin, tied back
        c.rect(x - 2, 5, x + 2, 12, white(5)); c.rect(x - 1 + (x < 9), 13, x + (x < 9), 21, white(4)); c.rect(x + 2 if x < 9 else x - 2, 6, x + 2 if x < 9 else x - 2, 11, C('ivory', 2)); c.rect(x - 2, 13, x + 1, 13, C('lilac', 2))
    vine(c, [(1, 9), (10, 4), (24, 5), (38, 3), (48, 6)], 7, 1.3, .36)
    vine(c, [(2, 22), (1, 12), (3, 6)], 17, 1.2, .25)
    lay(c, lambda n: n.map(35, 16, ['.p.L.p.', 'pPLlPpL', '.gPgLg.', '..zyx..', '.zyyxx.', '.zyxxw.', '..yxw..'], {**K, 'p': C('petal', 4), 'P': C('petal', 3), 'L': C('lilac', 4), 'l': C('lilac', 3), 'g': C('leaf', 3)}), line=('ivory', 0))   # a jug of them
    return c


def range_dagny(frame):
    """Blackleaded on Saturdays. Over the mantel, where others would have a sword."""
    c, yy, xx, cx, y1 = piece(3, 1, 30)
    iron = lambda t: C(IRON, t)
    c.rect(4, 1, 45, 20, C('plaster', 4)); c.rect(4, 1, 4, 20, C('plaster', 5)); c.rect(44, 1, 45, 20, C('plaster', 3)); c.rect(5, 1, 45, 2, C('plaster', 3))
    for x, y, n in ((8, 16, 6), (24, 17, 9), (6, 4, 5), (22, 12, 7)):
        c.rect(x, y, x + n, y, C('plaster', 3))
    # the good pick, level on its two pegs
    lay(c, lambda n: (n.rect(8, 8, 37, 9, C('hide', 3)), n.rect(8, 8, 37, 8, C('hide', 4)), n.rect(8, 9, 14, 9, C('hide', 2)), n.rect(20, 9, 33, 9, C('hide', 2)), n.map(33, 2, ['.E......', '.EDD....', '..EDCB..', '...EDCB.', '....DCB.', '..CCDCCB', '..BCDCCB', '..BBCBBA', '....DCB.', '...DCB..', '..DCB...', '.DCB....', '.C......'], {'E': C('silver', 4), 'D': C('silver', 2), 'C': C('slate', 3), 'B': C('slate', 2), 'A': C('slate', 1)})), line=('ivory', 0))
    for x in (13, 28):
        c.rect(x, 7, x, 11, C('hide', 1)); c.rect(x + 1, 11, x + 1, 11, C('hide', 1)); c.dot(x, 7, C('gilt', 3))
    c.rect(2, 19, 47, 21, C('hide', 2)); c.rect(2, 19, 47, 19, C('hide', 4)); c.rect(3, 21, 46, 21, C('hide', 0)); c.rect(4, 22, 45, 23, C('ink', 0))
    for x in (6, 41):                                                         # a brass stick at each end; between them the tea, and what goes with it
        lay(c, lambda n: n.map(x, 12, ['.ss.', '.sr.', '.sr.', '.99.', '.87.', '9887', '.77.'], K), line=('ivory', 1))
    lay(c, lambda n: n.map(29, 14, ['LLLLL', 'lllll', 'lWWWl', 'lllll', 'kkkkk'], {'L': C('madder', 3), 'l': C('madder', 2), 'W': C('ivory', 3), 'k': C('madder', 1)}), line=('ivory', 1))
    # the range
    c.rect(4, 24, 45, y1, iron(1)); c.rect(4, 24, 45, 26, iron(2)); c.rect(4, 24, 45, 24, iron(4)); c.rect(4, 26, 45, 26, iron(0)); c.rect(4, 27, 4, y1, iron(3)); c.rect(45, 27, 45, y1, iron(0))
    c.rect(7, 29, 19, y1 - 4, iron(2)); c.rect(7, 29, 19, 29, iron(4)); c.rect(7, 29, 7, y1 - 4, iron(3)); c.rect(19, 30, 19, y1 - 4, iron(0)); c.rect(7, y1 - 4, 19, y1 - 4, iron(0)); c.rect(9, 33, 15, 33, C('gilt', 3)); c.rect(9, 34, 15, 34, C('gilt', 1)); c.rect(12, 37, 14, 37, iron(3))
    c.rect(33, 29, 43, y1 - 4, iron(2)); c.rect(33, 29, 43, 29, iron(4)); c.rect(33, 29, 33, y1 - 4, iron(3)); c.rect(43, 30, 43, y1 - 4, iron(0)); c.rect(35, 37, 40, 37, C('gilt', 3)); c.rect(35, 38, 40, 38, C('gilt', 1))
    c.rect(22, 28, 30, y1 - 3, C('ink', 0))
    beat = (0, 3, 1, 4)[frame % 4]
    for x in range(22, 31):
        for y in range(28, y1 - 4):
            up = (y1 - 5 - y) + ((x * 5 + beat * 2) % 6) * .5 + abs(x - 26) * .7
            if up < 9.5:
                code = C('flame', 4) if up < 3.4 else C('flame', 3) if up < 5.2 else C('flame', 2) if up < 7 else C('flame', 1)
                c.dot(x, y, code); c.glow[y, x] = code
    for y in (y1 - 8, y1 - 6, y1 - 4):                                        # its bars
        c.rect(22, y, 30, y, iron(0 if y > y1 - 8 else 2))
    c.rect(4, y1 - 2, 45, y1, C('stone', 2)); c.rect(4, y1 - 2, 45, y1 - 2, C('stone', 4)); c.rect(4, y1, 45, y1, C('stone', 0))
    c.rect(6, 27, 43, 27, C('gilt', 2)); c.rect(6, 27, 24, 27, C('gilt', 3))    # its brass rail, and what dries on it
    lay(c, lambda n: n.map(34, 26, ['WwwwwV', 'WwwwwV', 'pppppq', 'WwwwwV', 'WwwwvV', 'pppppq', 'WwwwvV'], {'W': C('plaster', 5), 'w': C('plaster', 4), 'v': C('ivory', 2), 'V': C('ivory', 1), 'p': C('lilac', 3), 'q': C('lilac', 2)}), line=(IRON, 0))
    # the kettle on its ring: a broad copper one, its spout to the left, its handle over it
    copper = {q: C('copper', int(q)) for q in '12345'}
    lay(c, lambda n: n.map(15, 12, ['.....3332.....', '....3...2.....', '....3...2.....', '....2.4.2.....', '...4443332....', '4.445433322...', '3445443332221.', '.334443332221.', '..34433322221.', '..23333222211.', '...222222111..'], copper), line=(IRON, 0))
    return c


def bell_winder():
    """The signal bell of the winding house, its card beside it."""
    c = Cel(18, 34)
    c.rect(3, 4, 14, 25, C('hide', 2)); c.rect(3, 4, 14, 4, C('hide', 4)); c.rect(3, 4, 3, 25, C('hide', 3)); c.rect(14, 5, 14, 25, C('hide', 0)); c.rect(3, 25, 14, 25, C('hide', 0))
    c.rect(5, 6, 12, 7, C(IRON, 2)); c.rect(5, 6, 9, 6, C(IRON, 4))
    lay(c, lambda n: n.map(5, 8, ['...33...', '..4332..', '.443322.', '.443321.', '.433221.', '44333221', '22221111', '...11...'], {q: C('gilt', int(q)) for q in '1234'}), line=('hide', 0))
    c.rect(5, 18, 12, 23, C('ivory', 3)); c.rect(5, 23, 12, 23, C('ivory', 1))
    for y, n in ((19, 1), (20, 2), (21, 3), (22, 4)):
        for k in range(n):
            c.dot(6 + k, y, C('soot', 1)) if y % 2 else c.dot(6 + k, y, C('madder', 2))
    return c


def slate_smiles():
    """A stroke a year. She draws it on New Year's Eve, if there is one to draw."""
    c = Cel(18, 34)
    c.rect(2, 6, 15, 24, C('hide', 3)); c.rect(2, 6, 15, 6, C('hide', 4)); c.rect(15, 7, 15, 24, C('hide', 1)); c.rect(2, 24, 15, 24, C('hide', 1)); c.rect(4, 8, 13, 22, C('slate', 0)); c.rect(4, 8, 13, 8, C('ink', 0)); c.rect(5, 20, 9, 21, C('slate', 1))
    for x, y, t in ((5, 10, 5), (7, 11, 5), (9, 10, 5), (11, 11, 2), (6, 15, 5), (8, 16, 5), (10, 15, 5)):
        c.rect(x, y, x, y + 3, C('ash', t) if t > 2 else C('slate', 2))
    c.rect(8, 2, 8, 5, C('drift', 3)); c.dot(8, 2, C(IRON, 3)); c.line(5, 6, 8, 3, C('drift', 3)); c.line(11, 6, 8, 3, C('drift', 3))
    c.line(13, 23, 14, 27, C('drift', 4)); c.rect(14, 28, 14, 29, C('ash', 5))
    return c


ORE = {'x': C('lilac', 1), 'X': C('lilac', 2), 'z': C('lilac', 3), 'Z': C('lilac', 4), 'W': C('plaster', 5), 'a': C('slate', 1), 'b': C('slate', 2), 'c': C('slate', 3), 'd': C('slate', 4), 'r': C('copper', 1), 'R': C('copper', 2), 't': C('copper', 4), 'g': C('water', 1), 'G': C('water', 3), 'H': C('water', 4), 'y': C('gilt', 3), 'Y': C('gilt', 4)}


def shelf_ores():
    """Best to worst, left to right, each on its bit of white paper; the last has only been kept out of kindness."""
    c = Cel(34, 34)
    for y in (13, 24):
        c.rect(2, y, 31, y + 1, C('drift', 3)); c.rect(2, y, 31, y, C('drift', 5)); c.rect(2, y + 2, 31, y + 2, C('drift', 1))
    for x in (4, 28):
        c.rect(x, 15, x + 1, 17, C('drift', 2)); c.rect(x, 26, x + 1, 28, C('drift', 2))
    for x, y, rows in ((3, 13, ['..zZW..', '.xzZWz.', 'xXzZzzx', 'xxXzzxx', '.xxXxx.']), (12, 13, ['..HW..', '.GHWG.', 'gGHGGg', '.gGGg.']), (20, 13, ['.Yy..', 'cYyb.', 'dcbya', '.cba.']), (27, 13, ['.zW.', 'xzzx', '.xx.']),
                       (4, 24, ['.tt..', 'RttR.', 'rRRRr', '.rrr.']), (12, 24, ['.dW.', 'cddb', 'bcba']), (19, 24, ['.dc.', 'cbba']), (26, 24, ['cb', 'ba'])):
        lay(c, lambda n: n.map(x, y - len(rows), rows, ORE), line=('ivory', 0))
        c.rect(x + 1, y, x + len(rows[0]) - 2, y, C('plaster', 5))
    return c


def crate_hilda():
    """Packed in straw, tied with the only ribbon in the house."""
    c, yy, xx, cx, y1 = piece(1, 1, 5)
    slats(c, 2, 9, 15, y1, 17, 'hide', 2, (4, 6))
    for y in (9, 17):
        c.rect(2, y, 15, y + 1, C('hide', 3)); c.rect(2, y, 15, y, C('hide', 4)); c.rect(2, y + 2, 15, y + 2, C('hide', 0))
    c.rect(2, 5, 15, 8, C('hide', 4)); c.rect(2, 5, 15, 5, C('hide', 5)); c.rect(2, 8, 15, 8, C('hide', 1))
    c.rect(7, 5, 9, y1, C('petal', 2)); c.rect(7, 5, 7, y1, C('petal', 3)); c.rect(9, 9, 9, y1, C('petal', 1))
    lay(c, lambda n: n.map(3, 1, ['.PP...PP.', 'PppP.PppP', '.PppPppP.', '..PqPqP..', '.Pq...qP.', 'Pq.....qP'], {'P': C('petal', 4), 'p': C('petal', 2), 'q': C('petal', 3)}), line=('hide', 0))
    c.rect(11, 12, 14, 15, C('ivory', 3)); c.rect(11, 15, 14, 15, C('ivory', 1)); c.dot(12, 13, C('soot', 1)); c.dot(13, 13, C('soot', 1))
    return stand(c, 1, 1)


def deal_bed(wool, t, seed, bands, more, up=8):
    """Scrubbed too: it can't be helped."""
    c, y1, x1 = bed_frame(up, 0, 'drift')
    pillow(c, 4, up + 2, x1 - 2, up + 7, 5)
    c.rect(3, up + 8, x1 - 1, up + 10, C('plaster', 5)); c.rect(3, up + 10, x1 - 1, up + 10, C('ivory', 1))
    blanket(c, 3, up + 11, x1 - 1, y1 - 6, wool, t, seed, 3, bands)
    more(c, up, y1, x1)
    footboard(c, y1, x1, 'drift')
    return stand(c, 1, 2)


def quilt(c, up, y1, x1):
    """Hers: what was left of everybody's Sunday best."""
    g = rng(6)
    for j, y in enumerate(range(up + 11, y1 - 6, 4)):
        for i, x in enumerate(range(3, x1, 4)):
            ramp, t = [('petal', 2), ('lilac', 3), ('plaster', 4), ('madder', 3), ('slate', 3), ('petal', 3), ('leaf', 2)][int(g.integers(7))]
            c.rect(x, y, min(x + 3, x1 - 1), y + 3, C(ramp, t)); c.rect(min(x + 3, x1 - 1), y, min(x + 3, x1 - 1), y + 3, C(ramp, t - 1)); c.rect(x, y + 3, min(x + 3, x1 - 1), y + 3, C(ramp, t - 1))


def chair_winder():
    """The engine man's chair, let go with him: its left arm is worn where the lever was."""
    c, yy, xx, cx, y1 = piece(1, 1, 14, 2)
    for x in (4, 15):
        leg(c, x, 17, y1, 2, OAK, 2)
    c.rect(5, y1 - 3, 15, y1 - 3, C(OAK, 1))
    c.rect(13, 1, 17, 19, C(OAK, 2)); c.rect(13, 1, 17, 1, C(OAK, 5)); c.rect(13, 1, 13, 19, C(OAK, 3)); c.rect(17, 2, 17, 19, C(OAK, 0)); c.rect(15, 4, 15, 16, C(OAK, 1))
    c.rect(3, 17, 16, 20, C(OAK, 3)); c.rect(3, 17, 16, 17, C(OAK, 4)); c.rect(3, 20, 16, 20, C(OAK, 1))
    lay(c, lambda n: (n.rect(4, 15, 13, 17, C('slate', 3)), n.rect(4, 15, 13, 15, C('slate', 4)), n.rect(4, 17, 13, 17, C('slate', 1))), line=(OAK, 0))
    c.rect(4, 11, 14, 12, C(OAK, 4)); c.rect(4, 11, 8, 11, C('hide', 5)); c.rect(4, 13, 14, 13, C(OAK, 0)); c.rect(4, 13, 5, 16, C(OAK, 2))
    return stand(c, 1, 1)


def table_deal(frame):
    """Scrubbed until the knots stand up. A loaf, two bowls, the jug; one candle, since both of them are home."""
    c, yy, xx, cx, y1 = piece(2, 1, 9, 1)
    for x in (4, 28):
        leg(c, x, 17, y1, 3, 'drift', 3)
    c.rect(6, y1 - 4, 29, y1 - 3, C('drift', 2)); c.rect(6, y1 - 4, 29, y1 - 4, C('drift', 3))
    top(c, 2, 5, 33, 17, 27, 3, 'drift', 4, (11,))
    c.rect(14, 5, 21, 19, C('plaster', 5)); c.rect(14, 18, 21, 19, C('ivory', 2)); c.rect(14, 16, 21, 16, C('lilac', 3)); c.rect(21, 5, 21, 17, C('ivory', 2))
    lay(c, lambda n: n.map(5, 12, BOWL, K), line=('drift', 1)); lay(c, lambda n: n.map(25, 12, BOWL, K), line=('drift', 1))
    lay(c, lambda n: n.map(22, 3, LOAF, CRUST), line=('drift', 1))
    lay(c, lambda n: n.map(14, 4, ['.p.L..p.', 'pPLlPpLl', '.gPgLgP.', '..gzyg..', '..zyyx..', '..zyxw..', '..zyxw..', '...xw...'], {**K, 'p': C('petal', 4), 'P': C('petal', 3), 'L': C('lilac', 4), 'l': C('lilac', 3), 'g': C('leaf', 3)}), line=('drift', 1))
    c.rect(6, 9, 10, 10, C('gilt', 2)); c.rect(6, 9, 9, 9, C('gilt', 3)); c.rect(6, 10, 10, 10, C('gilt', 1))
    return c, candle(c, 7, 8, 4, frame)


def footprint():
    """One. A left."""
    c = Cel(18, 18)
    c.map(4, 1, ['.....kk..', '...kkkkk.', '..kkkkkkk', '..kkkkkkk', '.kkkkkkkk', '.kkkkkkk.', '.kkkkkk..', '..kkkkk..', '..kkkk...', '.........', '..kkkkk..', '..kkkkkk.', '..kkkkkk.', '...kkkk..'], {'k': C('soot', 2)})
    return c, {'foot': [9, 17], 'cells': [1, 1], 'flat': True}


def black_line():
    """What comes in from Blackiron comes in as far as this: inside the white line nobody scrubs, on principle."""
    c = Cel(84, 28)
    yy, xx = np.mgrid[0:28, 0:84]
    n = Cel(84, 28); rooms.boards(n, 5, [('cinder', 2)], (11, 12), (40, 70), None, 0)
    m = (yy > 2) & (yy < 27) & (xx > 2) & (xx < 81)
    c.c = np.where(m, n.c, -1)
    deep = np.hypot((xx - 41.5) / 40, (yy - 30) / 30) + (noise(28, 84, 7, 3, 4) - .5) * .45
    c.fill(m & (deep < .86) & (yy % 11 != 10), 'soot', 1); c.fill(m & (deep < .5), 'soot', 0)
    sole = ['.pp.', 'pppp', 'pppp', 'pppp', '.pp.', '....', '.pp.', '.pp.']
    for x, y in ((31, 16), (38, 8), (47, 15), (54, 6), (24, 6)):
        c.map(x, y, sole, {'p': C('cinder', 3 if y > 9 else 2)})
    for a, b, x1, y1 in ((1, 1, 82, 2), (1, 1, 2, 26), (81, 1, 82, 26)):
        c.rect(a, b, x1, y1, C('plaster', 5))
    c.rect(3, 2, 80, 2, C('ivory', 2)); c.rect(82, 2, 82, 26, C('ivory', 2))
    for x, w in ((13, 3), (36, 5), (62, 2), (70, 4)):                         # where they step over it
        c.rect(x, 1, x + w, 1, C('ivory', 2)); c.rect(x + 1, 2, x + w - 1, 2, C('moult', 3))
    return c, {'foot': [42, 27], 'cells': [5, 1], 'flat': True}


def bucket_suds():
    """Sand, soda, elbow."""
    c, yy, xx, cx, y1 = piece(1, 1, 3, 1)
    pail = poly(c.h, c.w, [(3, 7), (15, 7), (13, y1), (5, y1)])
    c.fill(pail, 'ash', 3); c.fill(pail & (xx < 6), 'ash', 4); c.fill(pail & (xx > 12), 'ash', 1); c.rect(3, 7, 15, 7, C('ash', 5)); c.rect(4, 12, 14, 12, C('ash', 1))
    lay(c, lambda n: n.map(4, 3, ['...WW.....', '.WWWWWw.W.', 'WWwWWWWwWw', 'WWWWwwWWWw', '.wwWWwwww.'], {'W': C('mist', 5), 'w': C('mist', 4)}), line=('ash', 0))
    lay(c, lambda n: n.map(9, y1 - 4, ['dddddddd', 'cccccccb', 'wvwvwvwv', '.v.w.v.w'], {'d': C('hide', 4), 'c': C('hide', 3), 'b': C('hide', 1), 'w': C('straw', 3), 'v': C('straw', 1)}), line=('ink', 0))
    return stand(c, 1, 1)


def helmets_peas():
    """Next year's, in three old helmets: they were already used to keeping things safe."""
    c, yy, xx, cx, y1 = piece(2, 1, 6)
    top(c, 2, 13, 31, 16, 47, 3, 'drift', 3)
    for x in (4, 27):
        leg(c, x, 18, y1, 2, 'drift', 2)
    c.rect(6, y1 - 3, 27, y1 - 3, C('drift', 2))
    for i, (x, ramp) in enumerate(((3, 'tile'), (13, 'slate'), (23, 'gilt'))):
        lay(c, lambda n: n.map(x, 8, ['cccbbbaa', 'dccccbba', '.dccbba.', '.dcbbba.', '..cbba..'], {'a': C(ramp, 0), 'b': C(ramp, 1), 'c': C(ramp, 2), 'd': C(ramp, 3)}), line=('ink', 0))
        c.rect(x + 1, 8, x + 6, 8, C('soil', 1)); c.map(x + 2, 10, ['.gG.', 'gWwG', '.GG.'], {'g': C('gilt', 3), 'G': C('gilt', 1), 'W': C('mist', 5), 'w': C('mist', 2)})
        for k, (dx, h) in enumerate(((1, 4 + i), (3, 6 - i % 2), (6, 3 + (i * 2) % 3))):
            c.rect(x + dx, 8 - h, x + dx, 7, C('leaf', 3)); c.dot(x + dx - 1, 8 - h, C('leaf', 4)); c.dot(x + dx + 1, 9 - h, C('leaf', 2)); c.dot(x + dx + 1, 10 - h + k % 2, C('leaf', 3))
    return stand(c, 2, 1)


def slippers_row():
    """Felt, in a line, for whoever calls: what they came in stays on the black."""
    c = Cel(36, 14)
    felt = ['.43.', '4332', '4332', '3332', '3222', '0110', '0110', '.00.']
    for x, ramp in ((3, 'lilac'), (14, 'moss'), (25, 'madder')):
        for k in (0, 4):
            lay(c, lambda n: n.map(x + k, 3, felt, {q: C(ramp, int(q)) for q in '01234'}), line=('soot', 1))
    return c, {'foot': [18, 13], 'cells': [2, 1], 'flat': True}


def scrubbed(piece):
    """One of the country's own pieces of furniture, after a year of Dagny."""
    one, facts = piece
    for a in ('timber', 'cocoa', 'hide'):
        one.c = np.where(one.c // 8 == RAMP[a], RAMP['drift'] * 8 + np.minimum(one.c % 8 + 1, 5), one.c)
    return one, facts


def dagny():
    blue = lambda c, up, y1, x1: (c.rect(5, up + 14, 8, up + 14, C('slate', 4)), c.map(11, up + 15, ['..', 'rr', 'rq'], SMALLS))
    tables = [table_deal(f) for f in range(4)]
    return {'wheel_peas': stand([wheel_peas(f) for f in range(4)], 3, 1, fps=2), 'window_peas': glazed(window_peas(), 3, [6, 7, 37, 14]), 'range_dagny': stand([range_dagny(f) for f in range(4)], 3, 1, flame=[26, 40], burns='hearth', steam=[15, 16], fps=6),
            'bell_winder': hang(bell_winder(), 1), 'slate_smiles': hang(slate_smiles(), 1), 'shelf_ores': hang(shelf_ores(), 2), 'crate_hilda': crate_hilda(), 'chair_winder': chair_winder(), 'table_deal': stand([c for c, _ in tables], 2, 1, flame=tables[0][1]),
            'stool_deal': scrubbed(stool()), 'footprint': footprint(), 'black_line': black_line(), 'slippers_row': slippers_row(), 'bucket_suds': bucket_suds(), 'helmets_peas': helmets_peas(),
            **beds(dagny=(lambda: deal_bed('petal', 2, 5, None, quilt), 7), winder=(lambda: deal_bed('slate', 2, 9, ('slate', 3), blue), 7))}


# ---- the shells

LOOKS = {'lampman': (lamp_wall, lamp_floor, 'soot'), 'shift': (shift_wall, shift_floor, 'basalt'), 'wheel': (white_wall, white_floor, 'drift')}
SHELLS = {  # look, the room's cells, its fires (px from the inner wall's left end), the cells feet go to
    'lampman': ('lampman', 16, 11, [174], [(8, 5), (4, 3), (12, 3)]),
    'shift': ('shift', 22, 12, [144], [(11, 4), (14, 7), (4, 5), (17, 7)], 11),
    'wheel': ('wheel', 18, 12, [26], [(8, 6), (5, 4), (10, 4), (13, 6)]),
}


def everything():
    rooms.LOOKS.update(LOOKS)
    rooms.SHELLS.update(SHELLS)
    return {**{name: rooms.shell(name) for name in SHELLS}, **lampman(), **shift(), **dagny()}


if __name__ == '__main__':
    pack('indoors_blackiron', everything())
