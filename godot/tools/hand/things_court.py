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


def pieces():
    return dict(goose_guard=done([goose_guard(f) for f in (0, 1, 2, 3, 0, 1, 2, 3, 4, 5, 6, 3)], 14), goose_sign=goose_sign(), bard_stool=bard_stool(), lute_bed=lute_bed(),
                eggs=eggs(), gifts=gifts(), cheese_tax=cheese_tax())
