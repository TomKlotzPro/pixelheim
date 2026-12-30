"""What the crown's answers leave in the village (Court): a goose with orders, a stool by the fountain, a lute put to bed,
eggs with an owner, and what people bring to a door that asked them for nothing. things.py packs them."""
from things_village import *

GOOSE = '''
.......hHHh......
......hHHgHHh....
......hhhhhhhh...
.......WWWWWw....
.......WWWkWOOo..
.......WWWWwoqq..
........WWWw.....
.........WWw.....
.........WWw.....
.........WWw.....
..W.....WWWw.....
.WWWW..WWWWw.....
WWWWWWWWWWWw.....
.vWwwwWWWWWw.....
..WWwwwwWWwv.....
...vwwwwwwv......
....vvwwvv.......
......q.q........
......q.q........
......qqqq.......'''.split()
# the same head, saying something
HONK = '''
.......WWWWWwOO..
.......WWWkWOO...
.......WWWWw.....
........WWWwqqo..'''.split()
FEATHERS = {'W': C('snow', 5), 'w': C('snow', 3), 'v': C('snow', 2), 'k': C('ink', 0), 'O': C('amber', 3), 'o': C('amber', 2), 'q': C('amber', 2),
            'H': C('soot', 4), 'h': C('soot', 2), 'g': C('soot', 5)}


def goose_guard(frame):
    """On duty. The helmet was an egg cup; nobody has told it. A pennon planted beside it, for the look of the thing."""
    c, yy, xx = canvas(36, 38)
    g = 30
    c.rect(26, 8, 27, g, C(O, 4)); c.rect(27, 8, 27, g, C(O, 2)); c.dot(26, 7, C(IRON, 4)); c.dot(27, 7, C(IRON, 2))
    for i in range(7):                                        # its pennon, hardly moving
        dy = (0, 0, 1, 1)[(i // 2 + frame) % 4]
        for j in range(5 - i * 2 // 3):
            c.dot(28 + i, 9 + j + dy + i // 3, C('wine', 3 if j == 0 else 2 if i % 4 < 2 else 1))
    top = 10 - (frame in (4, 5))                              # it stretches before it speaks
    rows = list(GOOSE)
    if frame in (5, 6):
        rows[3:7] = HONK
    head_, body = rows[:10], rows[10:]
    lay(c, lambda n: (n.map(4, top, head_, FEATHERS), n.map(4, 20, body, FEATHERS)))
    ink(c)
    tuft(c, 23, g, 2)
    return c


def goose_sign():
    """Painted by a boy with his whole heart. The tracks go round it."""
    c, yy, xx = canvas(34, 38)
    x, g = 12, 30
    upright(c, x, 18, x + 2, g, 3, 5)
    lay(c, level, 3, 6, 24, 19, 4, 8)
    c.rect(4, 7, 23, 18, C(LINEN, 5)); c.rect(4, 18, 23, 18, C(LINEN, 3)); c.rect(23, 7, 23, 18, C(LINEN, 4))
    c.map(7, 8, ['........bb..', '.......bbbbb', '........bb..', '........bb..', 'bb.....bbb..', 'bbbbbbbbbb..', '.bbbbbbbb...', '..bbbbbb....', '....b.b.....'], {'b': C('woad', 0)})
    for i in range(15):                                       # crossed out, and it ran
        c.rect(6 + i, 8 + i * 9 // 14, 7 + i, 8 + i * 9 // 14, C('ember', 3))
    c.rect(14, 14, 14, 16, C('ember', 2)); c.dot(20, 18, C('ember', 2)); c.dot(20, 19, C('ember', 2))
    nail(c, 5, 8); nail(c, 22, 8)
    footing(c, x + 1, g, 5)
    ink(c)
    tuft(c, 4, g, 2)
    for tx, ty in ((20, 27), (24, 29), (27, 26), (30, 29)):
        c.map(tx, ty, ['t.t', '.t.'], {'t': C('grass', 0)})
    return done(c, x + 1)


LUTE = '''
......tt
.....tT.
....tT..
...tT...
.LLl....
LLkLl...
LLLll...
.Llll...
..ll....'''.split()


def bard_stool():
    """His pitch: three legs, a lute, a hat that has done well, and one turnip from somebody who prefers the flute."""
    c, yy, xx = canvas(42, 32)
    g = 25
    for x0, x1 in ((9, 7), (13, 13), (17, 19)):
        rod(c, [(x0, 16), (x1, g)], .8, O, 3)
    solid(c, ellipse(32, 42, 13, 15, 7, 2.6), O, 4, 2); c.rect(9, 14, 14, 14, C(O, 5))
    lay(c, lambda n: n.map(19, 9, LUTE, {'t': C(O, 1), 'T': C(O, 2), 'L': C('amber', 2), 'l': C('hide', 2), 'k': C('ink', 0)}))
    lay(c, ball, 31, 22.4, 4.4, 3.6, 'boot', (4, 3, 2, 1))    # the hat, crown down
    lay(c, lambda n: (n.fill(ellipse(32, 42, 31, 19.4, 7.4, 2.4), 'boot', 3), n.fill(ellipse(32, 42, 31, 19.4, 7.4, 2.4) & (yy < 19), 'boot', 4), n.fill(ellipse(32, 42, 31, 19.6, 4.6, 1.5), 'boot', 0)))
    for x, y in ((28, 19), (31, 20), (33, 19), (30, 18)):
        c.dot(x, y, C('gilt', 3)); c.dot(x + 1, y, C('gilt', 2))
    lay(c, rod, [(37, 19), (40, 13)], .5, 'ember', 3)         # its feather
    ink(c)
    lay(c, lambda n: turnip(n, 4, g - 2))
    return done(c, 18)


def lute_bed():
    """A chair under a window: a pillow, a blanket up to its neck, and the lute asleep in it. The nightcap is his."""
    c, yy, xx = canvas(34, 44)
    g = 36
    for x in (6, 22):
        post(c, x, 8, g - 1, (4, 3, 1), O)
        ball(c, x + 1, 7, 1.8, 1.8, O, (5, 4, 3, 2))
    level(c, 6, 11, 24, 13, 3, 3); level(c, 6, 16, 24, 17, 3, 4)
    level(c, 5, 27, 25, 30, 3, 6)
    lay(c, ball, 15, 18, 6.6, 4.4, LINEN, (5, 5, 4, 3)); c.line(10, 20, 13, 21, C(LINEN, 3))
    lay(c, lambda n: (n.rect(14, 9, 15, 19, C(O, 2)), n.rect(14, 9, 14, 19, C(O, 3)), n.rect(13, 9, 16, 10, C(O, 1)), ball(n, 14.6, 21.4, 4.8, 4.4, 'amber', (3, 2, 2, 1)), n.rect(14, 19, 15, 20, C('ink', 0))))
    c.dot(13, 9, C('gilt', 3)); c.dot(16, 10, C('gilt', 3))
    blanket = poly(44, 34, [(6, 23), (24, 23), (26, 33), (4, 33)])
    def spread(n):
        n.fill(blanket, 'madder', 2); n.fill(blanket & (xx < 10), 'madder', 3); n.fill(blanket & (xx > 21), 'madder', 1)
        n.fill(blanket & ((yy == 27) | (yy == 31)), 'woad', 2); n.fill(blanket & (yy == 33), 'madder', 1)
        n.rect(6, 23, 24, 24, C(LINEN, 5)); n.rect(6, 25, 24, 25, C(LINEN, 3))        # the sheet, turned down
    lay(c, spread)
    cap = ['..ww....', '.wWWw...', 'cCCCcc..', 'cCCcccc.', '.ccc..cc', '......cP', '......PP']
    lay(c, lambda n: n.map(21, 4, cap, {'w': C(LINEN, 4), 'W': C(LINEN, 5), 'C': C('woad', 3), 'c': C('woad', 2), 'P': C(LINEN, 5)}))
    ink(c)
    tuft(c, 3, g, 2); tuft(c, 25, g, 2)
    return done(c, 15)


def eggs():
    """Hers, and she can prove it: a mark on the slate for each."""
    c, yy, xx = canvas(40, 34)
    g = 27
    upright(c, 25, 12, 26, g, 3, 2); upright(c, 34, 12, 35, g, 2, 4)
    lay(c, level, 23, 7, 37, 17, 3, 5)
    c.rect(24, 8, 36, 16, C('slate', 1)); c.rect(24, 8, 36, 8, C('slate', 2))
    for x, y in ((26, 9), (29, 9), (32, 9), (26, 13), (29, 13)):
        c.rect(x, y, x, y + 2, C(LINEN, 5))
    for x, y in ((8, 18.5), (12, 17.6), (15.5, 18.6)):
        lay(c, ball, x, y, 2.5, 3, 'pale' if 'pale' in RAMP else LINEN, (5, 5, 4, 3))
    m = (yy >= 19) & (yy <= 26) & (np.abs(xx - 12) <= 7.6 - (yy - 19) * .28)
    c.fill(m, 'hide', np.where((xx // 2 + yy // 2) % 2 == 0, 3, 2) + (xx < 8) - (xx > 16))
    c.fill(m & (yy == 19), 'hide', 4); c.fill(m & (yy == 20), 'hide', 1); c.fill(m & (yy == 26), 'hide', 1)
    ink(c)
    tuft(c, 3, g - 1, 2); tuft(c, 20, g, 2); tuft(c, 29, g, 2)
    return done(c, 19)


def gifts():
    """A crown that asks for nothing finds this on its step: eggs, honey, a cheese in a ribbon, somebody's knitting."""
    c, yy, xx = canvas(44, 36)
    g = 29
    lay(c, crate_box, 5, 17, 16, 12)
    wheel_(c, 31, 22, 7, 5)
    c.rect(30, 17, 32, 27, C('ember', 3)); c.rect(32, 19, 32, 27, C('ember', 2)); c.map(28, 14, ['r...r', 'rr.rr', '.rRr.'], {'r': C('ember', 3), 'R': C('ember', 4)})
    lay(c, lambda n: (n.rect(8, 9, 13, 16, C('amber', 2)), n.rect(8, 10, 9, 15, C('amber', 3)), n.rect(13, 10, 13, 16, C('amber', 1)), n.rect(7, 7, 14, 9, C(LINEN, 4)), n.rect(8, 6, 13, 6, C(LINEN, 5)), n.rect(8, 9, 13, 9, C('wine', 2))))
    lay(c, lambda n: n.map(14, 12, ['.sSsSs.', 'sSsSsSs', 'sSsSsSs', '.sSsSs.', '...sS..', '...Ss..', '...sS..', '...f.f.'], {'s': C('madder', 2), 'S': C('madder', 4), 'f': C('madder', 3)}))
    for x, y in ((19, 26.6), (23, 27)):
        lay(c, ball, x, y, 2.1, 2.5, LINEN, (5, 5, 4, 3))
    ink(c)
    c.map(16, 6, ['.y.', 'yoy', '.y.', '.g.', '.g.', '.g.'], {'y': C(LINEN, 5), 'o': C('gilt', 3), 'g': C('grass', 2)})
    return done(c, 20)


def wheel_(c, cx, cy, rx, thick, line=('straw', 0)):
    """A whole cheese lying flat."""
    def one(n):
        yy, xx = np.mgrid[0:n.h, 0:n.w]
        ry = rx * .42
        top, side = ellipse(n.h, n.w, cx, cy, rx, ry), (np.abs(xx - cx) <= rx - .4) & (yy >= cy) & (yy <= cy + thick + ry * np.sqrt(np.clip(1 - ((xx - cx) / rx) ** 2, 0, 1)))
        n.fill(side, 'straw', np.where(xx < cx - rx * .35, 2, np.where(xx < cx + rx * .45, 1, 0)))
        n.fill(top, 'straw', 2); n.fill(ellipse(n.h, n.w, cx - .3, cy - .4, rx - 1, ry - .7), 'straw', 3); n.fill(ellipse(n.h, n.w, cx - rx * .3, cy - ry * .35, rx * .42, ry * .3), 'straw', 4)
    lay(c, one, line=line)


def cheese_tax():
    """The kingdom's whole treasure. One of them has been inspected."""
    c, yy, xx = canvas(46, 42)
    g = 35
    level(c, 4, g - 4, 37, g - 2, 3, 2); post(c, 7, g - 1, g, (3, 2, 1), O); post(c, 32, g - 1, g, (3, 2, 1), O)
    wheel_(c, 12.5, 25, 8.6, 3); wheel_(c, 29.5, 25.4, 8, 3)
    wheel_(c, 20, 18, 8.6, 3)
    wheel_(c, 20.5, 10.6, 6.6, 3)
    gone = poly(42, 46, [(20, 10.6), (28, 9), (28, 18), (22, 18)])      # a wedge: one sees the heart of it
    c.fill(gone & c.a & (yy < 17) & (xx < 25), 'straw', 3); c.fill(gone & c.a & (yy < 17) & (xx < 22), 'straw', 4); c.map(22, 12, ['1..', '..1'], key(straw='012345'))
    c.c[gone & (yy < 13) & (xx > 24)] = -1
    lay(c, lambda n: (n.rect(31, 20, 39, 23, C(LINEN, 5)), n.rect(31, 23, 39, 23, C(LINEN, 3)), n.line(33, 21, 37, 21, C('soot', 2))))    # the mayor's list
    c.line(38, 20, 41, 13, C('snow', 5)); c.line(39, 19, 42, 13, C('snow', 3))
    ink(c)
    tuft(c, 3, g, 2)
    return done(c, 21)


W_ = 'cocoa'


def door_(c, x0, y0, x1, y1, t=3):
    """One leaf of a wardrobe: two panels let into it, their upper edge in shade, their foot in the light."""
    c.rect(x0, y0, x1, y1, C(W_, t)); c.rect(x0, y0, x0, y1, C(W_, t + 1)); c.rect(x1, y0, x1, y1, C(W_, t - 2)); c.rect(x0, y0, x1, y0, C(W_, t + 1))
    mid = y0 + (y1 - y0) * 5 // 8
    for a, b in ((y0 + 3, mid - 1), (mid + 2, y1 - 2)):
        c.rect(x0 + 2, a, x1 - 2, b, C(W_, t - 1)); c.rect(x0 + 2, a, x1 - 2, a, C(W_, t - 2)); c.rect(x0 + 2, a, x0 + 2, b, C(W_, t - 2))
        c.rect(x0 + 3, b, x1 - 2, b, C(W_, t + 1)); c.rect(x1 - 2, a + 1, x1 - 2, b, C(W_, t))
        c.line(x0 + 4, a + 2, x0 + 4, min(b - 2, a + 5), C(W_, t)); c.line(x0 + 6, b - 5, x0 + 6, b - 2, C(W_, t - 2))
    c.dot(x0 + 2, y0 + 3, C(W_, t)); c.dot(x1 - 2, y0 + 3, C(W_, t))          # the upper panel's shoulders


def carcass(c, x0, x1, top, g, open_=False):
    """A country wardrobe, walnut, somebody's grandmother's: its bent cornice, its feet, a drawer that sticks."""
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    mid = (x0 + x1) // 2
    for x in (x0 + 1, x1 - 5):
        lay(c, ball, x + 2, g - 1.4, 2.6, 2.2, W_, (4, 3, 2, 1), yy <= g)
    c.rect(x0, top, x1, g - 4, C(W_, 2)); c.rect(x0, top, x0 + 1, g - 4, C(W_, 4)); c.rect(x1 - 1, top, x1, g - 4, C(W_, 1))
    if open_:
        c.rect(x0 + 2, top + 2, mid, g - 14, C('ink', 0)); c.rect(x0 + 3, top + 3, mid - 1, g - 14, C(W_, 0)); c.rect(x0 + 3, top + 5, mid - 1, top + 5, C(IRON, 3))
    else:
        door_(c, x0 + 2, top + 2, mid, g - 14)
        c.rect(mid - 1, top + 14, mid - 1, top + 16, C('gilt', 2)); c.dot(mid - 1, top + 14, C('gilt', 4))
    door_(c, mid + 1, top + 2, x1 - 2, g - 14)
    c.map(mid + 2, top + 13, ['y', 'o', 'k', 'o'], {'y': C('gilt', 4), 'o': C('gilt', 2), 'k': C('ink', 0)})
    c.rect(x0 + 2, g - 13, x1 - 2, g - 13, C(W_, 0)); c.rect(x0 + 2, g - 12, x1 - 2, g - 6, C(W_, 3)); c.rect(x0 + 2, g - 12, x1 - 2, g - 12, C(W_, 4)); c.rect(x0 + 2, g - 6, x1 - 2, g - 6, C(W_, 1))
    grain(c, box(c, x0 + 3, g - 11, x1 - 3, g - 7), 4, 4)
    for x in (x0 + 6, x1 - 8):
        c.map(x, g - 10, ['yyy', 'y.o', '.o.'], {'y': C('gilt', 3), 'o': C('gilt', 1)})
    plank(c, x0 - 1, g - 5, x1 + 1, g - 3, 3, W_)
    bend = poly(c.h, c.w, [(x0 - 3, top), (x0 - 3, top - 3), (x0 + 4, top - 4), (mid - 5, top - 8), (mid + 6, top - 8), (x1 - 4, top - 4), (x1 + 3, top - 3), (x1 + 3, top)])
    solid(c, bend, W_, 3, 2); c.fill(bend & (yy == top - 1), W_, 1); c.fill(bend & (yy == top), W_, 4)
    c.map(mid - 3, top - 5, ['..44..2', '.4..42.', '42..2..'], key(cocoa='012345'))        # a carved spray, worn smooth


def wardrobe():
    """Put down at the shrine, and it stayed. One hangs things in it."""
    c, yy, xx = canvas(58, 62)
    g, x0, x1, top = 54, 16, 43, 16
    n = Cel(58, 62)
    carcass(n, x0, x1, top, g, True)
    coat = poly(62, 58, [(24, 22), (28, 23), (28, 38), (23, 38)])                                                       # a Sunday coat, and before it Maren's shawl
    n.fill(coat, 'tar', 2); n.fill(coat & (xx > 26), 'tar', 1); n.line(24, 24, 24, 37, C('tar', 3))
    shawl = poly(62, 58, [(20, 22), (22, 21), (24, 24), (25, 33), (22, 36), (19, 34)])
    n.fill(shawl, 'lilac', 2); n.fill(shawl & (xx < 21), 'lilac', 3); n.fill(shawl & (xx > 23), 'lilac', 1); n.line(22, 25, 22, 34, C('lilac', 1))
    n.map(19, 35, ['l.l.l', '..l..'], {'l': C('lilac', 3)})
    c.put(n, 0, 0)
    leaf = poly(62, 58, [(11, 21), (17, 18), (17, 41), (11, 44)])                                                       # its door, swung wide
    c.fill(leaf, W_, 3); c.fill(leaf & ~move(leaf, 1, 0), W_, 4); c.fill(leaf & ~move(leaf, -1, 0), W_, 1); c.fill(leaf & ~move(leaf, 0, 1), W_, 4); c.fill(leaf & ~move(leaf, 0, -1), W_, 1)
    c.line(13, 24, 13, 32, C(W_, 1)); c.line(15, 23, 15, 31, C(W_, 4)); c.line(13, 35, 13, 40, C(W_, 1)); c.line(15, 34, 15, 39, C(W_, 4))
    ink(c)
    lay(c, lambda m: m.map(46, g - 5, ['bb.bb.', 'bB.bB.', 'bB.bB.', 'bBbbBb', 'nnnnnn'], {'b': C('boot', 3), 'B': C('boot', 2), 'n': C('boot', 0)}))
    lay(c, lambda m: m.map(32, 7, ['....bb....', '...bkbbo..', '...pbbb...', '.s.sppbsBs', 'sSsSsSsSsS', '.nSnSnSnS.'], {'s': C('straw', 3), 'S': C('straw', 2), 'n': C('straw', 1), 'b': C('umber', 2), 'B': C('umber', 1), 'p': C(LINEN, 4), 'k': C('ink', 0), 'o': C('gilt', 1)}, flip=True))    # and a sparrow has taken the upstairs
    return done(c, 29.5)


def wardrobe_home():
    """On its way back where it came from. It has got this far."""
    c, yy, xx = canvas(64, 64)
    g, x0, x1, top = 52, 14, 41, 14
    n = Cel(64, 64)
    carcass(n, x0, x1, top, g)
    for y in (24, 41):                                        # roped twice round, and the knot
        for x in range(x0 - 1, x1 + 2):
            sag = int(round(1.4 * np.sin(np.pi * (x - x0) / (x1 - x0))))
            n.dot(x, y + sag, C(LINEN, 5 if x % 3 else 3)); n.dot(x, y + 1 + sag, C(LINEN, 2))
    n.map(24, 23, ['s..s', 'sSSs', '.SS.', 's..s', 's...'], {'s': C(LINEN, 4), 'S': C(LINEN, 5)})
    lean = Cel(64, 64)
    for y in range(64):                                       # one of its feet is on the roller, the other isn't
        s = int(round((g - y) * .07))
        lean.c[y] = move(n.c[y:y + 1], s, 0, -1)[0]
    c.put(lean, 0, 1)
    ink(c)
    for x in (19, 36):
        lay(c, ball, x, g + 2.6, 3.4, 3.2, O, (4, 3, 2, 1)); c.fill(ellipse(64, 64, x, g + 2.6, 1.6, 1.5), O, 5); c.dot(x, g + 3, C(O, 2))
    f = g + 6
    lay(c, lambda m: m.map(38, 7, ['..3332..', '.433322.', '.111111.', '43333332', '.222222.'], key(hide='012345')))         # whose hat
    lay(c, rod, [(50, 24), (47, f - 1)], .7, W_, 3)           # the lever they trusted
    lay(c, bottle, 6, f, 'moss', 1); lay(c, ball, 11, f - 1.4, 3, 1.9, 'hide', (5, 4, 3, 2))                              # they had stopped for lunch
    for x in (9, 26, 52):
        tuft(c, x, f - 1, 2)
    return done(c, 28)


MOUSE = ['..ee......', '.meemMMm..', 'kmmmMMMMm.', 'pmmmmmmmmt', '..q...q..t']


def cat_debt():
    """What a cat pays in. It is never late, and the sum has never once been right."""
    c, yy, xx = canvas(58, 38)
    g = 31
    lay(c, crate_box, 6, 22, 32, 10, 6, 2)
    cloth = poly(38, 58, [(8, 11), (35, 11), (38, 19), (5, 19)])
    c.fill(cloth, 'plaster', 5); c.fill(cloth & (xx > 31), 'plaster', 4); c.fill(cloth & (yy == 11), 'plaster', 3)
    for x in range(5, 39):
        c.rect(x, 20, x, 23 + (x % 8 > 4), C('plaster', 3 if x % 8 < 6 else 2)); c.dot(x, 22 + (x % 8 > 4), C('woad', 2 if x < 30 else 1))
    c.rect(5, 20, 38, 20, C('plaster', 4))
    for x, y, less in ((7, 13, 0), (18, 12, 1), (28, 14, 2)):    # laid out, the largest first
        rows = [r[:5] + r[5 + less:] for r in MOUSE]
        lay(c, lambda n: n.map(x, y, rows, {'m': C('pelt', 2), 'M': C('pelt', 3), 'e': C('petal', 1), 'k': C('ink', 0), 'p': C('petal', 2), 'q': C('petal', 0), 't': C('petal', 1)}), line=(IRON, 1))
        c.map(x + 9 - less, y + 5, ['t.', '.t', '.t', 't.'], {'t': C('petal', 1)})
    c.rect(46, 9, 46, g - 1, C(IRON, 3)); c.rect(47, 10, 47, g - 1, C(IRON, 1)); c.rect(43, g - 1, 50, g, C(O, 3)); c.rect(43, g, 50, g, C(O, 1)); c.rect(43, g - 2, 50, g - 2, C(O, 4))
    for i, (x, y) in enumerate(((42, 26), (43, 23), (42, 20), (43, 17))):      # a receipt for each, on the spike
        lay(c, lambda n: (n.rect(x, y, x + 8, y + 2, C(PAPER, 6)), n.rect(x, y + 2, x + 8, y + 2, C(PAPER, 4)), n.rect(x + 1, y + 1, x + 3 + i % 2, y + 1, C(PAPER, 2)), n.rect(x + 6, y + 1, x + 7, y + 1, C('ember', 3))), line=(PAPER, 1))
    ink(c)
    tuft(c, 3, g, 2)
    return done(c, 26)


def cat_cushion():
    """Odo's best, the cat's by royal decree, on a stand of its own. And beside it the box it came in, where the cat sleeps."""
    c, yy, xx = canvas(58, 40)
    g = 33
    for x, t in ((9, 4), (20, 2)):                            # a stand with turned legs
        c.rect(x, 25, x + 1, g, C(W_, t - 1)); c.rect(x, 25, x, g, C(W_, t)); c.rect(x - 1, 28, x + 2, 28, C(W_, t)); c.rect(x - 1, g, x + 2, g, C(W_, 1))
    c.rect(11, 30, 19, 30, C(W_, 2)); c.rect(7, 22, 23, 24, C(W_, 3)); c.rect(7, 22, 23, 22, C(W_, 4)); c.rect(7, 24, 23, 24, C(W_, 1))
    def pad(n):                                               # seen from above: drawn out at its corners, plump between them
        for y in range(6, 24):
            for x in range(0, 31):
                v = (y - 9) / 10.
                w = 10 + 4 * v - 2 * np.sin(np.pi * min(max(v, 0), 1))        # its sides pinched in
                u = (x - 15) / w
                far, seam = 9 - 2.2 * (1 - u * u), 19 + 1.2 * (1 - u * u)
                if abs(u) > 1 or y < far or y > seam + 2.6 * (1 - u ** 4):
                    continue
                n.dot(x, y, C('red', 1 if y > seam else 2) if x < 24 else C('red', 0 if y > seam else 1))
                if 0 <= y - seam < 1:
                    n.dot(x, y, C('amber', 3 if x < 22 else 2))
        for x, y, dx, dy in ((6, 9, 1, 1), (24, 9, -1, 1), (4, 18, 1, -1), (26, 18, -1, -1)):                 # creased from each corner
            n.rect(min(x, x + dx), y, max(x, x + dx), y, C('red', 1)); n.dot(x + 2 * dx, y + dy, C('red', 1))
        n.rect(10, 8, 18, 8, C('red', 3))
        n.fill(ellipse(40, 58, 15, 13.4, 6.4, 3.4), 'red', 0); n.fill(ellipse(40, 58, 15.6, 14, 6, 2.9), 'red', 1)       # where it lay since October
        n.fill(ellipse(40, 58, 16, 14.4, 4.6, 1.9), 'red', 2); n.rect(13, 17, 19, 17, C('red', 3))
    lay(c, pad)
    for x, y in ((3, 7), (26, 7), (0, 19), (29, 19)):         # its four tassels, still combed
        lay(c, lambda n: n.map(x, y, ['yy', 'yo', 'o.'] if y < 9 else ['yy', 'yo', 'yo', 'o.'], {'y': C('amber', 4), 'o': C('amber', 2)}))
    for x, y in ((17, 14), (8, 11), (22, 17)):                # and what it left there; never two side by side, they'd look at you
        c.rect(x, y, x + 1, y, C('hair', 3))
    lay(c, crate_box, 35, 26, 18, 8, 3, 0, False)
    c.rect(35, 17, 52, 25, C(O, 0)); c.rect(35, 17, 52, 17, C(O, 3)); c.rect(35, 17, 35, 26, C(O, 3)); c.rect(52, 17, 52, 26, C(O, 1))
    c.rect(36, 19, 51, 25, C('straw', 1)); c.rect(36, 19, 51, 20, C('straw', 0))
    nest = ellipse(40, 58, 43.5, 22.2, 7, 3.4)
    c.fill(nest, 'straw', 3); c.fill(ellipse(40, 58, 43.9, 22.4, 5.4, 2.2), 'straw', 1); c.fill(ellipse(40, 58, 44, 22, 4.4, 1.4), 'straw', 0)          # round, and still warm
    ink(c)
    for x, y, t in ((36, 23, 3), (50, 22, 2), (38, 26, 3), (47, 26, 2), (43, 26, 3)):
        c.line(x, y, x + 1, y + 2, C('straw', t))
    for x, y in ((44, 23), (48, 28), (39, 29)):
        c.rect(x, y, x + 1, y, C('hair', 3))
    tuft(c, 31, g, 2)
    return done(c, 27)


def anvil_bed():
    """Hilda's, on one of the inn's mattresses. It has never been so well slept on."""
    c, yy, xx = canvas(52, 46)
    g, cx = 39, 24
    dip = lambda x: 3.2 * np.exp(-((x - cx) / 7.5) ** 2)
    for x in range(8, 41):                                    # ticking: its top, then its side, giving under the weight
        r = max(0, 2 - min(x - 8, 40 - x))
        blue = (x + 1) % 7 < 2
        back, edge = 25 + r + int(round(dip(x) * .5)), 30 + int(round(dip(x)))
        for y in range(back, edge):
            c.dot(x, y, C('slate', 4) if blue else C('plaster', 5 if y < edge - 1 else 4))
        for y in range(edge, g + 1 - r):
            c.dot(x, y, C('slate', 2 if y < g - 1 and x < 36 else 1) if blue else C(LINEN, (4 if x < 36 else 3) - (y > g - 2)))
        c.dot(x, edge, C(LINEN, 5)); c.dot(x, g - 1 - r, C(LINEN, 2) if not blue else C('slate', 1))
    for x in (13, 35):                                        # tufted
        c.dot(x, 27, C('slate', 1)); c.dot(x, 34, C('slate', 1))
    for x0, x1 in ((15, 17), (31, 33)):                       # and it creases towards what lies on it
        c.line(x0 - 2, 27, x1, 30, C(LINEN, 3))
    c.fill(ellipse(46, 52, cx, 30, 8, 1.8), LINEN, 2)
    c.put(anvil()[0], cx - 11, 30 - 24 + 1)
    ink(c)
    c.map(37, g - 2, ['s..', '.s.', 's.s'], {'s': C('straw', 3)})      # the seam has begun to give
    tuft(c, 5, g, 2)
    return done(c, cx)


FLASKS = (                                                    # how far down it hangs, its shape, its glass
    (3, ['.c.', '.n.', 'lnd', 'hnd', 'lnd', 'lnd', 'lnd'], 'moss', 2),
    (7, ['..c..', '..n..', '.lnn.', 'lhnnd', 'lnnnd', '.nnd.'], 'wine', 2),
    (2, ['.c.', '.n.', '.n.', 'lnd', 'hnd', 'lnd'], 'amber', 2),
    (6, ['.cc.', '.ln.', 'lnnd', 'hnnd', 'lnnd', 'lnnd', 'lnnd', 'nndd'], 'woad', 1),
    (3, ['..c..', '..n..', '.lnn.', 'lhnnd', 'lnnnd', '.nnd.'], 'water', 3),
    (8, ['.c.', 'lnd', 'hnd', 'lnd', 'nnd'], 'lilac', 1))


def bottle_line():
    """Vex's shelf, now that shelves are over: they don't fall any more, they ring."""
    c, yy, xx = canvas(66, 46)
    g, x0, x1 = 39, 7, 56
    for x, t in ((x0, 4), (x1, 3)):
        for i in range(3):
            c.rect(x + i, 7, x + i, g, C(O, (t, t - 1, 1)[i]))
        grain(c, box(c, x + 1, 12, x + 1, g), x, 3, True)
        rod(c, [(x + 1 + (4 if x == x0 else -4), g), (x + 1, g - 9)], .8, O, 3)
    rod(c, [(x0 - 3, 8), (30, 9), (x1 + 5, 7)], 1.2, O, 4)
    for x in (x0 + 1, x1 + 1):
        c.rect(x - 2, 6, x + 2, 6, C('umber', 3)); c.rect(x - 2, 9, x + 2, 9, C('umber', 2)); c.map(x - 2, 7, ['u...u', 'u...u'], {'u': C('umber', 2)})
    ink(c)
    x = x0 + 7
    for drop, rows, glass, t in FLASKS:
        wide = len(rows[0])
        c.rect(x + wide // 2, 10, x + wide // 2, 12 + drop, C(LINEN, 4))
        k = {'c': C('hide', 4), 'n': C(glass, t), 'l': C(glass, t + 1), 'h': C(glass, min(SIZE[RAMP[glass]] - 1, t + 3)), 'd': C(glass, t - 1)}
        lay(c, lambda n: n.map(x, 13 + drop, rows, k))
        c.rect(x + wide // 2 - 1, 12 + drop, x + wide // 2 + 1, 12 + drop, C(LINEN, 3))
        x += wide + 4 - (drop % 2)
    tuft(c, x0 + 5, g, 2); tuft(c, x1 - 3, g, 2)
    return done(c, 31, sway=[[x0 + 4, 12, x1 - x0 - 6, 18]])


def mother_carpet():
    """The castle's own, unrolled to a barn door. Her boots wait at the end of it; her steps go up beside it."""
    c, yy, xx = canvas(52, 62)
    x0, x1, y0, y1 = 14, 33, 5, 54
    c.rect(x0, y0, x1, y1, C('wine', 1))
    for a, b in ((x0, 1), (x1, -1)):                          # as it lies in the hall (furniture_royal)
        c.rect(a, y0, a, y1, C('wine', 0)); c.rect(a + 2 * b, y0, a + 2 * b, y1, C('gilt', 1)); c.rect(a + 4 * b, y0, a + 4 * b, y1, C('wine', 2))
    for y in range(y0 + 5, y1 - 6, 12):
        c.map((x0 + x1) // 2 - 2, y, ['..rr..', '.rggr.', 'rg..gr', '.rggr.', '..rr..'], {'r': C('wine', 2), 'g': C('gilt', 1)})
    for y, t in ((37, 1), (38, -1)):                          # one crease, where it was carried over an arm
        c.shade((yy == y + (xx > 22)) & c.a, t)
    c.rect(x0, y1 - 1, x1, y1, C('gilt', 1)); c.rect(x0, y1 - 1, x1, y1 - 1, C('gilt', 2))
    for x in range(x0, x1 + 1, 2):
        c.dot(x, y1 + 1, C('gilt', 2)); c.dot(x, y1 + 2, C('gilt', 1 + x % 4 // 2))
    lay(c, lambda n: n.map(38, 47, ['bB..bB.', 'bB..bB.', 'bBb.bBb', 'bbBbbbB', 'nnnnnnn'], {'b': C('boot', 3), 'B': C('boot', 1), 'n': C('boot', 0)}))
    c.map(38, 46, ['ww..ww.'], {'w': C(LINEN, 5)})            # their stockings folded over
    for i, y in enumerate(range(9, 42, 6)):
        c.map(42 - i % 2 * 4, y, ['ss', 'ss', '..', 'ss'], {'s': C('soil', 3)})
    return done(c, 23.5)


def tea_table():
    """Laid on the castle's lawn: the crown's chair, hers, and the best cups. She has brought her own mug."""
    c, yy, xx = canvas(66, 48)
    g, cx = 40, 32
    def throne_(n):                                           # one of the castle's: red cloth in a gilt frame
        n.rect(6, 12, 15, 28, C('gilt', 2)); n.rect(6, 12, 6, 28, C('gilt', 3)); n.rect(6, 12, 15, 12, C('gilt', 4)); n.rect(15, 13, 15, 28, C('gilt', 1))
        n.rect(8, 14, 13, 25, C('red', 1)); n.rect(8, 14, 9, 22, C('red', 2)); n.rect(8, 25, 13, 25, C('red', 0)); n.dot(6, 11, C('gilt', 4)); n.dot(15, 11, C('gilt', 3))
        n.rect(6, 28, 19, 30, C('red', 2)); n.rect(6, 30, 19, 30, C('red', 1)); n.rect(6, 31, 19, 32, C('gilt', 2)); n.rect(6, 32, 19, 32, C('gilt', 1))
        n.rect(6, 33, 7, g, C('gilt', 2)); n.rect(7, 33, 7, g, C('gilt', 1)); n.rect(17, 33, 18, g, C('gilt', 1))
    lay(c, throne_)
    def chair_(n):                                            # and a kitchen chair, carried across the river
        post(n, 57, 14, g, (4, 2, 1), O); post(n, 48, 14, 28, (3, 2, 1), O)
        for y in (16, 21):
            level(n, 49, y, 58, y + 2, 3, y)
        level(n, 46, 28, 59, 30, 4, 5); n.rect(46, 31, 59, 31, C(O, 1)); post(n, 47, 32, g, (3, 2, 1), O)
    lay(c, chair_)
    top, fall = ellipse(48, 66, cx, 23, 14, 4.4), (np.abs(xx - cx) <= 13.6 + (yy - 23) * .06) & (yy >= 23) & (yy <= 37 + (np.sin(xx / 2.1) > 0))
    def cloth(n):
        n.fill(fall, 'plaster', np.where(xx < 24, 4, np.where(xx < 40, 3, 2)))
        for x in (21, 25, 30, 35, 40, 43):
            n.line(x, 28, x + (x > cx) - (x < cx), 37, C('plaster', 2 if x < 38 else 1))
        n.fill(fall & (yy == 35), 'woad', 2)
        n.fill(top, 'plaster', 5); n.fill(top & ~move(top, 0, -1), 'plaster', 3)
    post(c, cx - 1, 36, g, (2, 1, 0), O)
    lay(c, cloth)
    lay(c, lambda n: n.map(27, 11, ['....y.....', '..aabb....', '.aabbbc.bb', 'aabbbbccb.', 'abbbbbcc..', '.bbbbcc...', '..cccc....'], {'a': C('silver', 4), 'b': C('silver', 3), 'c': C('silver', 1), 'y': C('gilt', 3)}, flip=True))   # the silver pot
    for x, y in ((21, 21), (30, 22)):                         # two cups thin enough to see the tea through
        lay(c, lambda n: n.map(x, y, ['wbwb.', 'wwwvv', '.wv..', 'bbbbb'], {'w': C('plaster', 5), 'v': C('plaster', 3), 'b': C('woad', 2)}), line=('plaster', 0))
    lay(c, lambda n: n.map(38, 18, ['uuuu..', 'UUuvv.', 'UUuv.v', 'UUuvv.', 'UUuv..'], {'u': C('umber', 3), 'U': C('umber', 4), 'v': C('umber', 1)}))
    ink(c)
    tuft(c, 3, g, 2); tuft(c, 52, g, 2)
    return done(c, cx)


COIN = {'a': C('gilt', 4), 'b': C('gilt', 3), 'c': C('gilt', 2), 'd': C('gilt', 1)}


def coins_drying():
    """The wishes out of the fountain, hung up to dry before they go to work; and the net that fetched them."""
    c, yy, xx = canvas(56, 44)
    g, x0, x1 = 37, 6, 37
    rope = lambda x: int(round(13 + 3 * 4 * (x - x0) / (x1 - x0) * (1 - (x - x0) / (x1 - x0))))
    for i in range(2):                                        # a cane, and the net's own pole: it is still dripping
        c.rect(x0 - 1 + i, 10, x0 - 1 + i, g, C(O, 4 - 2 * i)); c.rect(x1 + i, 7, x1 + i, g, C(O, 4 - 2 * i))
    mesh = poly(44, 56, [(39, 9), (50, 9), (49, 16), (45, 21), (41, 17)])
    c.fill(mesh, LINEN, 2); c.fill(mesh & (((xx + yy) % 4 == 0) | ((xx - yy) % 4 == 0)), LINEN, 4)
    c.fill(ellipse(44, 56, 44.5, 8.6, 6, 2.4), 'umber', 3); c.fill(ellipse(44, 56, 44.5, 8.6, 4.8, 1.3), 'umber', 0)
    ink(c)
    for x in range(x0 + 1, x1):
        c.dot(x, rope(x), C('umber', 1 if x % 4 else 2))
    for x in range(x0 + 3, x1 - 6, 7):
        y = rope(x + 2)
        lay(c, lambda n: n.map(x, y + 2, ['.aab.', 'aabbc', 'abccc', 'bbccd', '.ccd.'], COIN))
        c.rect(x + 2, y - 1, x + 2, y + 2, C(O, 5)); c.rect(x + 3, y, x + 3, y + 2, C(O, 2))
    for x, y in ((12, g + 1), (22, g), (29, g + 1), (45, g)):    # what has dripped
        c.rect(x, y, x + 1, y, C('water', 3))
    return done(c, 21.5, sway=[[x0 + 1, 12, x1 - x0 - 2, 13]])


def wish_chair():
    """Mirelle's place by the fountain: her book, her beads, and an umbrella for the spray. Somebody has to sit with that money."""
    c, yy, xx = canvas(38, 48)
    g = 41
    post(c, 8, 10, g, (4, 2, 1), O); post(c, 22, 10, g, (3, 2, 1), O)
    for y, s in ((12, 1), (17, 2), (22, 3)):
        level(c, 10, y, 22, y + 2, 3, s)
    level(c, 6, 28, 26, 30, 4, 4); c.rect(6, 31, 26, 31, C(O, 1)); level(c, 9, 36, 23, 37, 2, 5)
    post(c, 6, 32, g, (4, 2, 1), O); post(c, 24, 32, g, (3, 2, 1), O)
    lay(c, lambda n: (n.rect(9, 24, 20, 27, C('wine', 2)), n.rect(9, 24, 20, 24, C('wine', 3)), n.rect(10, 26, 20, 26, C('plaster', 4)), n.rect(19, 24, 19, 25, C('gilt', 2))))        # the book, shut on its pencil
    def beads(n):
        n.rect(11, 14, 21, 23, C(O, 1)); n.rect(11, 14, 21, 14, C(O, 4)); n.rect(11, 14, 11, 23, C(O, 3)); n.rect(12, 15, 20, 22, C('plaster', 3)); n.rect(11, 23, 21, 23, C(O, 1))
        for y, row in ((16, 'rr...rrr.'), (18, '.w...wwww'), (20, 'bbb....b.')):
            n.rect(12, y, 20, y, C(IRON, 3))
            for i, ch in enumerate(row):
                if ch != '.':
                    n.rect(12 + i, y - (i % 2), 12 + i, y + 1 - (i % 2), C({'r': 'madder', 'w': 'amber', 'b': 'woad'}[ch], 2))
    lay(c, beads)
    def brolly(n):
        n.fill(poly(48, 38, [(28, 14), (31, 14), (33, 32), (30, 36), (27, 32)]), 'gloom', 2); n.line(28, 16, 28, 32, C('gloom', 3)); n.line(31, 16, 32, 31, C('gloom', 1)); n.rect(27, 30, 33, 30, C('gloom', 1))
        n.rect(30, 36, 30, 40, C(IRON, 3)); n.map(27, 7, ['.uu..', 'u..u.', '...u.', '...u.', '...u.', '...u.', '...u.'], {'u': C('hide', 4)})
    lay(c, brolly)
    ink(c)
    return done(c, 16)


def pieces():
    return dict(goose_guard=done([goose_guard(f) for f in (0, 1, 2, 3, 0, 1, 2, 3, 4, 5, 6, 3)], 14), goose_sign=goose_sign(), bard_stool=bard_stool(), lute_bed=lute_bed(),
                eggs=eggs(), gifts=gifts(), cheese_tax=cheese_tax(), wardrobe=wardrobe(), wardrobe_home=wardrobe_home(),
                cat_debt=cat_debt(), cat_cushion=cat_cushion(), anvil_bed=anvil_bed(), bottle_line=bottle_line(),
                mother_carpet=mother_carpet(), tea_table=tea_table(), coins_drying=coins_drying(), wish_chair=wish_chair())
