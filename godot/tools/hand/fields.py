"""What people sow and what the marsh keeps, packed with `nature` (nature.py): wheat green, gold and cut, the vegetable
rows by their age, the orchard's young trees, the hay; moss, half-sunk roots, puddles and bubbles for the mire's ground."""
from trees import *

STRAW = {'a': C('pale', 4), 'Y': C('straw', 4), 'y': C('straw', 3), 'o': C('straw', 2), 'x': C('straw', 1), 'T': C('straw', 2), 't': C('thatch', 3), 'k': C('thatch', 2), 'd': C('thatch', 1), 'e': C('soil', 1)}
BLADE = {'a': C('deepish', 5), 'Y': C('dryish', 5), 'y': C('dryish', 4), 'o': C('deepish', 4), 'x': C('deepish', 2), 'T': C('deepish', 4), 't': C('deepish', 3), 'k': C('deepish', 2), 'd': C('deepish', 1), 'e': C('deepish', 0)}
EARS = {  # grain over grain, left and right; most nod with the wind, a few hang, one in ten keeps its beard up. Then its stalk's column
    'gold': (('..Y./.Yyo/.yox/.Yyo/.yox/..x.', 2), ('...Y./..Yyo/..yox/.Yyo./.yox./..x..', 2), ('.YYy../YyoYyo/yx..yx/x...../x.....', 0), ('.a.a./..Y../.Yyo./.yox./.Yyo./..x..', 2), ('..yYY./YyYoyY/yo..xy/.....x', 5)),
    'green': (('.a./.Y./Yyo/.yx/Yyo/.x.', 1), ('..a/.Yy/.yx/Yyo/.x.', 1), ('...a/..Yy/.Yyx/.yo./.x..', 1))}
POPPY = {'R': C('red', 3), 'r': C('red', 2), 'x': C('red', 1), 'k': INK, 's': C('leaf', 3), 'b': C('blue', 3), 'B': C('blue', 2), 'v': C('blue', 1)}


def plain(c, x=None):
    """Cut to what is drawn; no outline, as all that grows on the ground."""
    return trim(c, x, line=False)


def wheat(seed, look='gold', wide=20, low=0, wild=()):
    """A cell's width of standing wheat: the shade between the stalks, then a back and a front row of stalks, each with
    its ear, no two of a height, to the waist of whoever wades in. `low`: how much its ends come down (a field's edge). `wild`: what has sown itself in it."""
    g = rng(seed)
    key = STRAW if look == 'gold' else BLADE
    c = Cel(wide + 20, 40)
    x0, foot = 9, 35
    end = lambda x: max(0, 3 - min(x - x0, x0 + wide - x)) * low
    for x in range(x0, x0 + wide + 1):
        for y in range(foot - 6 + end(x) + int(g.integers(0, 2)), foot + 1 - int(g.integers(0, 3))):
            c.dot(x, y, key['e' if foot - y < 1 else 'd' if foot - y < 4 else 'k'])
    for row, high in enumerate((9, 6)):
        for i in range(wide // 4 + row):
            x = x0 + 2 * (1 - row) + i * 4 + int(g.integers(0, 2))
            top, sway = foot - high - int(g.integers(0, 4)) + end(x), int(g.integers(0, 3))
            one = Cel(c.w, c.h)
            for y in range(top, foot + 1 - int(g.integers(0, 3))):
                f = (foot - y) / (foot - top)
                one.dot(x + round(sway * f * f), y, key['T' if f > .45 else 't' if f > .15 else 'k'])
            ear, base = EARS[look][g.choice(len(EARS[look]), p=(.24, .34, .26, .1, .06) if look == 'gold' else None)]
            ear = ear.split('/')
            one.map(x + sway - base, top - len(ear) + 1, ear, key)
            if not row:
                one.shade(one.a, -1)
            c.put(one, 0, 0)
    for x, y, rows in wild:
        rows = rows.split('/')
        for j in range(y - len(rows) + 1):
            c.dot(x0 + x + 1, foot - j, POPPY['s'])
        c.map(x0 + x, foot - y, rows, POPPY)
    return plain(c, x0 + wide / 2)


def trodden(seed):
    """Where somebody went in: the stalks laid over, all one way, and the soil between them."""
    g = rng(seed)
    c = Cel(30, 24)
    for k in range(26):
        x, y, n = 6 + int(g.integers(0, 12)), 5 + k * 14 // 26, int(g.integers(5, 9))
        for i in range(n):
            c.dot(x + i, y - i // 3, STRAW['yotk'[(k + (i > n - 3)) % 4]])
        c.dot(x + n, y - n // 3, STRAW['Y' if k % 3 == 0 else 'o'])
    return plain(c, 15)


def stubble(seed):
    """What the scythe left: short stalks in line, cut slantwise, and an ear nobody gleaned."""
    g = rng(seed)
    c = Cel(30, 26)
    for row in range(3):
        for x in range(5 + row % 2, 23, 2):
            if g.random() < .2:
                continue
            tall, y = int(g.integers(2, 5)), (9, 14, 19)[row] - int(g.integers(0, 2))
            for j in range(tall):
                c.dot(x, y - j, STRAW['Y' if j == tall - 1 and g.random() < .6 else 'y' if j == tall - 1 else 't' if j else 'd'])
            if x % 3 == 0:
                c.dot(x + 1, y, STRAW['d'])
    c.map(int(g.integers(7, 14)), int(g.integers(9, 15)), ['..YyY', 'ttyox'], STRAW)
    return plain(c, 14)


def sheaf(c, x, foot, lean=0, tall=17):
    """Straw tied at the waist, its ears let go over the tie."""
    for j in range(tall):
        f = j / (tall - 1)
        half = 3.4 - 1.6 * np.sin(min(f / .62, 1) * np.pi / 2) if f < .62 else 1.8 + (f - .62) * 5
        mid = x + lean * f
        for px in range(int(np.floor(mid - half)), int(np.ceil(mid + half)) + 1):
            u = (px - mid) / half
            if abs(u) <= 1.05:
                stripe = (px * 2 + j // 5) % 3 == 0
                c.dot(px, foot - j, STRAW[('Y' if stripe and f > .66 else 'y') if u < -.35 else ('o' if not stripe else 't') if u < .4 else 'x' if not stripe else 'k'])
    band = foot - int(tall * .56)
    mid = x + lean * .56
    c.line(mid - 2, band, mid + 2, band, C('timber', 3)); c.dot(mid - 2, band, C('timber', 4)); c.dot(mid + 2, band + 1, C('timber', 2))
    for i in range(-2, 3):
        c.map(int(round(x + lean)) + i * 2 - 1, foot - tall - 2 + abs(i), ['.Y.', 'Yyo', 'yox'], STRAW)


def stook(fork=False):
    """Five sheaves that hold each other up to dry; at one of them the fork waits for tomorrow."""
    c = Cel(38, 36)
    for x, lean, tall in ((12, 3, 18), (24, -3, 18), (18, 0, 20), (14, 2, 15), (22, -2, 15)):
        k = Cel(38, 36)
        sheaf(k, x, 31 - (tall > 17), lean, tall)
        c.shade(grow(k.a) & c.a, -1)
        c.put(k, 0, 0)
    if fork:
        c.line(31, 31, 25, 13, C('timber', 4)); c.line(32, 31, 26, 13, C('timber', 2))
        c.map(22, 7, ['s..s.s', 's..s.s', 'ss.sSs', '.sSSS.', '..SS..', '...S..'], {'s': C('stone', 4), 'S': C('stone', 2)})
    return trim(c, 18)


GREENS = {'h': C('deep', 5), 'a': C('deep', 4), 'b': C('deep', 3), 'c': C('deep', 2), 'd': C('deep', 1), 'H': C('leaf', 6), 'L': C('leaf', 5), 'l': C('leaf', 4), 'm': C('leaf', 3), 'n': C('leaf', 2),
          'w': C('plaster', 5), 'v': C('plaster', 3), 'r': C('wine', 2), 'R': C('wine', 3), 'p': C('wine', 2), 'q': C('wine', 1), 'Y': C('gold', 5), 'O': C('gold', 3), 'o': C('gold', 2), 'x': C('gold', 1), 's': C('dry', 2), 't': C('timber', 4), 'T': C('timber', 2)}
VEGETABLES = {
    'cabbage_2_1': '..a...a../.ab.a.ba./ahbabbha./.bbhbbbc./acbbbbcba/.bc.cbcb./...c.d...', 'cabbage_2_2': '.a....a../abh.a.hb./.bhbabbba/abbhbhbc./.cbbbbbbc/.dcbccbd./..d..d...',
    'cabbage_3_1': '...aa..aa.../.aabbaabba../abbbdhhdbbb./abbdhHHhdbbc/bbbdHLHhbdbc/.bbbdhhbdbbc/.abbbdddbbc./..bbcbbccd../...cd.dcd...',
    'cabbage_3_2': '..aa...aaa../.abbaaabbba./.bbbdhhdbbbc/abbdhHHhbdbc/abbdhHLHbdbb/.bbbdhhbdbbc/..bbbdddbcc./.a.bcbbccd../....dd.dc...',
    'cabbage_4_1': '....aaa..aaa..../..aabbbaabbbaa../.abbbbdhhhdbbba./.abbdhHHLHhdbbb./abbdhHLLLHhbdbbc/abbdHLLHLLHbcbbc/bbbdhHLLHHbbdbbc/.bbbdhhHhbbdbbc./.abbbdddddbbbcc./..bbbbcbbbbccd../...cccdd.dccd...',
    'cabbage_4_2': '...aaa.aaaa...../.aabbbabbbbaa.../abbbbdhhhdbbbaa./abbdhHLHhhdbbbba/.bbdHLLLHhbdbbbc/abbdHHLLLHbdbbc./abbbdhHHhbbdbbcc/.bbbbdhhbbdbbbc./a.bbbbdddbbbccd./..bcbbbcbbcccd../....ccd.ddcd....',
    'cabbage_cut': '....aa...aa.../..abbb..abbba./.abbbdwwwdbbbb/.abbdwvwvvdbbc/abbbdvvvvvdbbc/.bbbbdvvvdbbc./.abbbbdddbbcc./..bbcbbbbccd../...cd.ddcd....',
    'carrot_2': '.L.L.../..l.L.L./L.lLl../.lml.l./..lmm../...m...', 'carrot_3_1': '.L..L..L/L.lL.lL./.lL.lLl./L.lLll.l/.l.lmll./..lmml../...mm...', 'carrot_4_1': '.L...L..L./L.L.L.lL.L/.Ll.lLl.l./L.lLllLl.L/.lmllmll.l/..lmllml../...lmml.../...oOOo.../...xOoo.../....oo....',
    'carrot_3_2': 'L..L..L./.lL.lL.l/L.lLl.L./.l.lLll.l/..llmll./..lmml../...mm...',
    'carrot_4_2': '..L...L.../L.L.l.L.L./.lL.lLl.l./L.lLllLlL./.l.lmll.l./..lmllml../...mlm..../...OoO..../...xoOo.../....xo....',
    'beet_3_2': '..aa.aa../.ahbaabha/.abRbbRba/..bbRRbb./...bRRb../...bRR.../...rrp.../....q....',
    'beet_4_2': '..aa..aa.../.abha.hba.a/.bRba.bRbab/a.bRbbRb.Rb/bb.bRbRbRb./.bbRbbRRb../...bRRb..../....rRr.../...rrppq../....rppq../.....pq...',
    'carrot_out': 'L.L......./.lLl....../LlmoOO..../.lmOOOoo../L.lxoooxx.',
    'beet_2': '.a..a../aRb.Rab/.bRaRb./..bRb../...r...', 'beet_3_1': '.aa..aa../ahba.abha/abRb.bRba/.bbRbRbb./...bRRb../....RR.../...rrp.../....q....', 'beet_4_1': '.aa...aa.../ahba.abha.a/abRb.abRbab/.bbRabRb.Rb/..bbRbRbRb./...bRRRRb../....rRr..../...rrppq.../...rpppq.../....pqq..../.....q.....',
    'pumpkin_2': '..la...../.lLll.la./lLlhlmLll/.llhm.lhm/..lm..mm./...s.s.../....s....', 'pumpkin_3': '...Lll....Ll..../..LllhlLlhlll../.LlhllmLllhllm./.llhlmYYllhlm.../..lhlYOYO.lmm.../...mm.OO.bba..../.Lll..s..bhabc.../LlhlmsssshabbcL../.lhm......bccd.lm./..m...........m..',
    'pumpkin_4': '......s........./..Ll.ss.Lll...../.Llhl.sLlhll..../LlhooOooOoolm..../.loOYOoOOoOox..../.oOYOOoOOOoOxx.L./.oOYOOoOOOoOox.ll/loOOOooOOooOoxLhl/.xoOOooOoooOxx.lm/..xooxoooxoxx.lm./L..xxxxxxxxx.s.../.ll..........lm...',
    'sprout_1': '.L.L...L.L....L.L/..l.....l......l./..m.....m......m.', 'sprout_2': '.....L.L....L.L../L.L...l......l.../.l....m......m.../.m...............'}


def vegetables():
    """One plant or a cell's row of them, sprout (1), leaf (2), grown (3), ripe (4); at the last age one is already cut."""
    out = {n: plain(_hand(rows)) for n, rows in VEGETABLES.items()}
    for age, bed in ((a, b) for a in (2, 3, 4) for b in (1, 2)):  # leeks, earthed up: white, then a fan
        tall, wide = ((5, 1), (8, 2), (11, 2))[age - 2]
        c = Cel(26, 25)
        for k, (x, down) in enumerate((((6, 0), (11, 1), (18, 0)), ((5, 1), (12, 0), (17, 1)))[bed - 1]):
            c, under = Cel(26, 25), c
            h = tall - (k == bed)
            for i, lean in enumerate((-4, 4, -2, 3, 1)[:2 + age - 1]):
                _blade(c, x + (lean > 0), 18 - i // 2, h - i % 2, lean * tall // 11 or lean // abs(lean), ((1, 2, 4), (2, 3, 5), (1, 3, 4))[(i + k) % 3])
            c.rect(x, 18, x + wide - 1, 19 + (age > 2 and k != bed), C('plaster', 4)); c.dot(x + wide - 1, 19, C('plaster', 2))
            under.put(c, 0, down)
            c = under
        out['leek_%d_%d' % (age, bed)] = plain(c, 13)
    for age in (2, 3, 4):  # beans up their poles, in flower, then hung with pods
        c = Cel(30, 40)
        for x, t in ((7, 2), (22, 2), (14, 4)):
            c.line(x, 35 - (t < 3), 14 + (14 - x) * .16, 6, C('timber', t)); c.line(x + 1, 35 - (t < 3), 15 + (14 - x) * .16, 6, C('timber', max(t - 1, 1)))
        c.map(12, 9, ['yoyo', '.xoy'], STRAW)
        g = rng(age + 3)
        for j in range((6, 10, 11)[age - 2]):
            y = 33 - j * 2
            f = (35 - y) / 29
            for x in (7 + 6 * f, 14, 22 - 7 * f):
                c.map(int(x) - 2 + int(g.integers(0, 2)), y - 2 + int(g.integers(-1, 1)), (('.Ll.', 'Llml', '.mn.'), ('Ll..', 'llml', '.nm.'), ('..Ll', '.llm', 'm.n.'))[g.integers(3)], GREENS)
        if age > 2:
            for x, y in ((10, 14), (17, 18), (9, 23), (19, 26), (14, 29), (13, 19)):
                c.map(x, y, ['rR', '.r'] if age == 3 else ['L', 'l', 'L', 'l', 'm'], {**GREENS, 'r': C('red', 2), 'R': C('red', 4)})
        out['bean_%d' % age] = plain(c, 14)
    return out


def _blade(c, x, y, tall, lean, tones, ramp='deepish'):
    for i in range(tall):
        f = i / max(1, tall - 1)
        c.dot(round(x + lean * f * f), y - i, C(ramp, tones[min(len(tones) - 1, int(f * len(tones)))]))
        if f < .7:
            c.dot(round(x + lean * f * f) + 1, y - i, C(ramp, tones[min(len(tones) - 1, int(f * len(tones)))] - 1))


def _hand(rows, key=GREENS):
    rows = rows.split('/')
    c = Cel(max(map(len, rows)), len(rows))
    c.map(0, 0, rows, key)
    return c


FRUIT = {'red': (['Rr', 'rx'], {'R': C('red', 4), 'r': C('red', 2), 'x': C('red', 1)}), 'pear': (['.y', 'Yy', 'yo'], {'Y': C('khaki', 5), 'y': C('khaki', 4), 'o': C('khaki', 2)}),
         'plum': (['Vv', 'vx'], {'V': C('lilac', 2), 'v': C('lilac', 1), 'x': C('lilac', 0)}), 'cherry': (['.m.', 'm.m', 'r.r'], {'m': C('leaf', 6), 'r': C('red', 2)})}


def orchard():
    """Young trees somebody prunes, each its own kind and its own way of standing: one still on its stake, one with the
    ladder left in it, one with a forked stick under its low bough. Set apart, with grass between."""
    out = {}
    for name, w, h, x, seed, limbs, lumps, kind, at, look in (
        ('orchard_apple', 32, 38, 15, 41, [[(15, 27, 1.2), (9, 19, .9)], [(16, 25, 1.2), (23, 18, .9)], [(15, 35, 1.9), (15, 28, 1.6), (17, 14, 1.1)]],
         [(16, 13, 10, 8, -.1), (8, 17, 6, 5, .06), (24, 17, 6, 5, 0), (20, 9, 7, 5.5, .1), (12, 8, 6.5, 5, .18)], 'red', ((6, 15), (12, 11), (18, 17), (23, 10), (26, 18), (12, 19), (18, 6)), {}),
        ('orchard_pear', 26, 44, 13, 52, [[(13, 30, 1.2), (8, 22, .9)], [(13, 28, 1.1), (18, 20, .9)], [(13, 41, 1.8), (13, 32, 1.5), (12, 12, 1)]],
         [(13, 17, 8, 11, -.1), (8, 24, 5.5, 5, .06), (18, 24, 5.5, 5, 0), (14, 10, 6, 6, .1), (11, 6, 4.5, 4.5, .2)], 'pear', ((7, 21), (14, 12), (17, 21), (11, 16), (12, 26), (9, 9)), {'calm': .22}),
        ('orchard_pear_2', 28, 42, 14, 57, [[(14, 29, 1.2), (8, 24, .9)], [(14, 27, 1.1), (20, 19, .9)], [(14, 39, 1.8), (14, 31, 1.5), (15, 12, 1)]],
         [(14, 16, 8.5, 10, -.1), (8, 22, 6, 5, .06), (20, 21, 6, 5, 0), (17, 9, 5.5, 5.5, .06), (12, 9, 6, 6, .18)], 'pear', ((6, 20), (12, 9), (19, 12), (10, 15), (16, 19), (22, 21)), {'calm': .22}),
        ('orchard_apple_2', 38, 36, 21, 92, [[(20, 26, 1.4), (11, 21, 1.1), (5, 19, .8)], [(20, 24, 1.2), (27, 17, .9)], [(21, 33, 2), (21, 26, 1.7), (22, 14, 1.1)]],
         [(22, 13, 10, 8, -.1), (8, 18, 7.5, 5.5, .08), (30, 16, 6, 5, -.02), (25, 9, 7.5, 5.5, .1), (16, 10, 8, 6, .18)], 'red', ((4, 17), (9, 20), (13, 14), (19, 8), (22, 16), (28, 11), (31, 17), (17, 18), (10, 15)), {}),
        ('orchard_plum', 38, 34, 17, 63, [[(17, 24, 1.3), (8, 17, .9)], [(18, 24, 1.3), (28, 16, .9)], [(17, 31, 2), (18, 25, 1.6), (18, 14, 1.1)]],
         [(18, 13, 12, 7, -.12), (8, 15, 7, 5.5, .06), (29, 15, 7, 5.5, -.02), (23, 9, 8, 5, .08), (13, 9, 8, 5, .16)], 'plum', ((5, 14), (11, 9), (17, 14), (24, 8), (28, 15), (22, 17), (12, 17), (32, 12)), {'calm': .16}),
        ('orchard_cherry', 34, 40, 15, 74, [[(15, 28, 1.2), (8, 21, .9)], [(16, 27, 1.2), (24, 21, .9)], [(15, 37, 1.9), (15, 30, 1.6), (16, 14, 1.1)]],
         [(16, 14, 10, 9, -.1), (7, 19, 5.5, 5, .06), (25, 19, 6, 5, -.02), (21, 11, 7, 6, .08), (12, 8, 7, 5.5, .18)], 'cherry', ((6, 17), (11, 10), (17, 16), (22, 9), (24, 18), (13, 20)), {})):
        c = Cel(w, h)
        for pts in limbs:
            limb(c, pts)
        k = crown(w, h, lumps, seed, shape=SMALL, gap=(3, 2), dark=2, **look)
        for fx, fy in at:
            k.map(fx + ROOM, fy + ROOM, *FRUIT[kind])
        c = wear(c, k)
        if name == 'orchard_pear':  # its stake, and the rag it is tied with
            for y in range(24, 42):
                c.dot(9 + ROOM, y + ROOM, C('timber', 5)); c.dot(10 + ROOM, y + ROOM, C('timber', 2))
            c.map(9 + ROOM, 33 + ROOM, ['vwwwv', '.vv..'], GREENS)
        if name == 'orchard_apple_2':  # its low bough bears more than it can carry: somebody gave it a crutch
            c.line(6 + ROOM, 22 + ROOM, 4 + ROOM, 34 + ROOM, C('timber', 4)); c.line(7 + ROOM, 22 + ROOM, 5 + ROOM, 34 + ROOM, C('timber', 2))
            c.map(4 + ROOM, 19 + ROOM, ['4..3', '4.32', '.43.'], {'4': C('timber', 5), '3': C('timber', 3), '2': C('timber', 2)})
        if name == 'orchard_cherry':
            for side, t in ((0, 4), (5, 3)):
                c.line(22 + side + ROOM, 38 + ROOM, 18 + side + ROOM, 9 + ROOM, C('timber', t)); c.line(23 + side + ROOM, 38 + ROOM, 19 + side + ROOM, 9 + ROOM, C('timber', 1))
            for y in range(12, 37, 4):
                x0 = round(18 + 4 * (y - 9) / 29) + ROOM
                c.rect(x0 + 2, y + ROOM, x0 + 5, y + ROOM, C('timber', 5)); c.rect(x0 + 2, y + 1 + ROOM, x0 + 5, y + 1 + ROOM, C('timber', 2))
        out[name] = trim(c, x + ROOM)
    return out


def hay():
    """A rick on its pole, thatched and roped, two stones holding the ropes down; a bale that has had its winter and has
    gone soft."""
    out = {}
    yy, xx = np.mgrid[0:44, 0:40]
    c = Cel(40, 44)
    c.rect(19, 3, 20, 12, C('timber', 4)); c.rect(20, 3, 20, 12, C('timber', 2))
    half = np.interp(yy, (6, 9, 14, 20, 25, 27, 34, 38), (.8, 3.4, 6.6, 9.4, 11, 9.4, 9.6, 11.4))
    u = (xx - 19.5) / half
    fall = np.abs(u) ** 1.6 * 3 + noise(44, 40, 3, 5, 6) * 1.6
    m = (np.abs(u) <= 1) & (yy >= 6) & (yy <= 38 - (np.abs(u) > .8))
    t = np.where(u < -.45, 4, np.where(u < .15, 3, np.where(u < .62, 2, 1)))
    layer = ((yy + fall) % 7 < 1.3) & (yy < 26)  # the thatch's courses
    c.fill(m, 'straw', np.maximum(t - layer, 0))
    lies = noise(44, 40, 4, 9, 1.6)
    c.fill(m & (yy > 26), 'straw', np.clip(t - 1 + (lies > .66) - (lies < .34), 0, 3))
    c.shade(m & (yy >= 26) & (yy <= 28), -1)  # under its eaves
    g = rng(8)
    for x in range(8, 32):  # its eaves hang ragged, and so does its foot
        for y0, n in ((25, int(g.integers(0, 3))), (38, int(g.integers(-1, 2)))):
            for j in range(n):
                if c.a[y0, x]:
                    c.dot(x, y0 + j + 1, C('straw', 1 + (x < 19) + (g.random() < .3)))
    for x0, x1 in ((13, 10), (25, 28)):
        c.line(x0, 11, x1, 29, C('timber', 2)); c.dot(x0, 12, C('timber', 4))
        c.map(x1 - 1, 29, ['.S.', 'sSd', '.d.'], {'s': C('stone', 4), 'S': C('stone', 3), 'd': C('stone', 1)})
    out['hay_rick'] = trim(c, 19)
    c = Cel(38, 26)
    g = rng(3)
    for y in range(6, 21):  # a box of it: its top in the light, its face in the shade; the far end has burst and slid
        for x in range(6 + (y in (6, 20)), 26 + (y > 11) * ((y - 10) // 2) + (y == 7)):
            up = y < 11
            c.dot(x, y, C('straw', 4 if up and y > 6 else 3 if y < 12 else 2 if x < 22 else 1))
    for k in range(46):  # the straws lie along it
        x, y, n = int(g.integers(6, 25)), int(g.integers(7, 21)), int(g.integers(2, 5))
        for i in range(n):
            if c.a[y, x + i]:
                c.dot(x + i, y, C('straw', (3 if y < 11 else 1 + (k % 3 == 0) * 2)))
    for x in (11, 19):
        c.line(x, 7, x - 1, 11, C('timber', 2)); c.line(x - 1, 11, x - 1, 20, C('timber', 1))
    for x, y, rows in ((3, 17, ['..y.', 'y.oy', '.yox']), (4, 9, ['y..', '.oy']), (27, 13, ['.y..', 'yo.y', 'oyo.', 'xoyo', 'oxox', 'xoxd', 'oxkd']), (13, 3, ['y...y', '.y.o.', '..yo.']), (22, 4, ['..y', 'yo.', 'oy.'])):
        c.map(x, y, rows, STRAW)
    out['hay_bale'] = trim(c, 17)
    return out


MIRE = {'h': C('moss', 4), 'a': C('mire', 4), 'b': C('moss', 3), 'c': C('moss', 2), 'd': C('moss', 1), 'e': C('fen', 0), 'f': C('fen', 1), 'g': C('fen', 2), 'S': C('pool', 5), 's': C('pool', 4), 'm': C('pool', 3), 'n': C('pool', 2), 'N': C('pool', 1),
        'l': C('leaf', 5), 'k': C('leaf', 4), 'K': C('leaf', 3), 'r': C('rust', 3), 't': C('cocoa', 4), 'T': C('cocoa', 3), 'u': C('cocoa', 2), 'U': C('cocoa', 1), 'w': C('water', 5), 'W': C('water', 4)}
MARSH = {  # each lies within a cell, 16 wide at most
    'moss_1': '...r..r....../..arhar...../.ahhabbah..../ahabbbbabba../abbbbcbbbcbb./dbbccbbccbcd./.dccdccddcd../..d.dd..d....', 'moss_2': '....ahha...../..ahhabbba.../.ahabbbbcbb../.abbcbbccbcd./..dccbcccd.a./...dd.dd.aha./.........abbd/..........dd.',
    'moss_3': '..aa......../.ahba..aha../ahbbbcahbba./dbbccdabbbcd/.dcd..dccd../........d...',
    'puddle_1': '....eeeeee....../..eeNNNNNNee..../.eNNnnnnnnnNee../eNnnnnnnnmmnnNe./.NnnnmmmmmnnnnNe/.NnmmmnnnnmmmnN./..Nssmmmmnnsss../....sSSss..ss...', 'puddle_2': '.....eeeeeee..../...eeNNNNNNNee../..eNnnnnnnnlnNe./.eNnnnmmmnnkKlNe/.NnmmmmnnnnnnkK./..NnnnnnmmmmnN../.lkssmmmnnsss..../..K..ssSSs......',
    'bubbles_1': '....eeeee....../..eeNNNNNee..../.eNNNsssNNNee../.NNNsnnmsNNNNe./.NNNsnnnsNNsNN./..NNNsssNNNNN../....NNNNNNN....', 'bubbles_2': '...eeeeee..../.eeNNNNNNee../.NNsNNNNNNNe./.NNNNmmmmNNN./..NNmNNNNmNN./...NNmmmmNN../.....NNNN....'}


def marsh():
    out = {n: plain(_hand(rows, MIRE)) for n, rows in MARSH.items()}
    for name, arches in (('root_1', (((3, 11, 1.1), (4, 6, 1.4), (8, 4, 1.7), (12, 6, 1.4), (13, 11, 1)), ((8, 5, 1.2), (6, 8, 1), (7, 12, .8)))),
                         ('root_2', (((8, 11, 1.2), (9, 5, 1.5), (12, 5, 1.2), (13, 11, .9)), ((3, 11, .9), (4, 7, 1.2), (6, 7, 1.3), (8, 11, 1.1))))):
        c = Cel(18, 16)  # it comes up for air and goes down again, a ring of light where it leaves the water
        for pts in arches:
            limb(c, pts, 'cocoa', (4, 3, 2, 1))
            for x in (pts[0][0], pts[-1][0]):
                c.rect(int(x) - 1, 12, int(x) + 2, 12, C('water', 4)); c.dot(int(x), 12, C('water', 5))
        drape(c, 'moss', 7, 12, 2, 4, (4, 3, 2))
        out[name] = plain(c)
    return out


LIES = ('wheat_cut', 'wheat_trodden', 'moss', 'root', 'puddle', 'bubbles')  # flat: walked over, never before a figure
WADED = ('wheat_gold', 'wheat_green', 'carrot', 'beet', 'leek')  # to the waist of whoever goes in, never opened round him
STILL = LIES + ('hay', 'stook', 'cabbage', 'pumpkin', 'sprout')


def fields():
    poppies = ((2, 14, '.RR./RRrr/Rkrx/.rx.'), (12, 12, 'RR./Rkr/.rx'))
    blues = ((3, 12, 'b.b/BbB/.v.'), (14, 14, 'b.b/BbB/.v.'), (9, 10, 'bBb/.v.'))
    out = {'wheat_gold_%d' % (i + 1): wheat(seed) for i, seed in enumerate((11, 12, 13, 14, 15))}
    out.update({'wheat_green_%d' % (i + 1): wheat(seed, 'green') for i, seed in enumerate((21, 22, 23, 24, 25))})
    out['wheat_gold_end_1'], out['wheat_gold_end_2'] = wheat(16, wide=14, low=1, wild=poppies[:1]), wheat(17, wide=15, low=1, wild=blues[:1])
    out['wheat_gold_end_3'] = wheat(18, wide=16, low=1, wild=poppies[1:])
    out['wheat_green_end_1'], out['wheat_green_end_2'] = wheat(26, 'green', 14, 1, blues[2:]), wheat(27, 'green', 15, 1, poppies[:1])
    out['wheat_green_end_3'] = wheat(28, 'green', 16, 1)
    out.update({'wheat_trodden_%d' % i: trodden(30 + i) for i in (1, 2)}, **{'wheat_cut_%d' % i: stubble(40 + i) for i in (1, 2, 3)})
    out['stook_1'], out['stook_2'] = stook(), stook(True)
    return {**out, **vegetables(), **orchard(), **hay(), **marsh()}
