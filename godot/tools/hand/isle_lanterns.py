"""The night market on the water (features/isle_lanterns): its sellers' boats, each with its cloth and its lamps, the skiffs tied round them, the
strings of lanterns between, what the black water makes of every flame; the old ring's posts and the cormorant that has it by day; and what one
brings home from there. python -B isle_lanterns.py [folder] packs assets/world/isle_lanterns.png, _lit.png and .json."""
import sys
from things_harbour import *
from things_market import cloth, lantern, bolt, folded

# Paper lanterns: what each is by day and how it shines, from its folds to its flame. Three papers, and amber has most of them.
PAPERS = {'amber': (('pale', 2), ('pale', 3), ('pale', 4), ('amber', 3), ('amber', 4), ('amber', 5)),
          'red': (('red', 0), ('red', 1), ('red', 2), ('red', 2), ('red', 3), ('red', 4)),
          'sea': (('water', 1), ('water', 2), ('water', 3), ('water', 3), ('water', 4), ('water', 5))}
ROUND = ['..o..', '.bcb.', 'bcdcb', 'bcdcb', '.bcb.', '..o..']
LONG = ['.oo.', 'bccb', 'bddb', 'bddb', 'bccb', '.oo.']


def paper(c, x, y, rows=ROUND, ramp='amber'):
    """A paper lantern whose string is at (x, y)."""
    a, b, d, e, f, g = PAPERS[ramp]
    c.map(x - len(rows[0]) // 2, y, rows, {'o': C('oak', 1), 'b': (C(*a), C(*e)), 'c': (C(*b), C(*f)), 'd': (C(*d), C(*g))})


W_, FOOT_, RAIL, MID = 84, 72, 62, 42                          # a seller's boat: its picture, the water's line, its gunwale amidships


def stall(ramp, band, awning, goods, lamps, up=0, prow=None):
    """A seller's boat in two parts: what is behind whoever keeps it, and the near gunwale with the goods on it. `awning`: (ramp, tone, seed,
    stripe); `lamps`: (x, y down from the hem, shape, paper) each; `up`: how much higher its cloth."""
    back = Cel(W_, 84)
    hull(back, 8, 75, RAIL, ramp, band, deep=8, sheer=6)
    under = back.a.copy()
    for x, t in ((17, 3), (66, 2)):                            # two poles, stepped in the far gunwale
        back.rect(x, 20 - up, x, RAIL - 6, C(T, t + 1)); back.rect(x + 1, 20 - up, x + 1, RAIL - 6, C(T, t - 1))
    a_ramp, a_tone, seed, stripe = awning
    n = Cel(W_, 84)
    cloth(n, ((19, 17 - up), (64, 15 - up)), ((11, 29 - up), (73, 28 - up)), a_ramp, a_tone, sag=2, drop=4, seed=seed, stripe=stripe)
    ink(n); back.put(n, 0, 0)
    for x, y, rows, which in lamps:
        hem = int(np.nonzero(n.a[:, x])[0].max())
        back.rect(x, hem, x, hem + y, C('oak', 1))
        lay(back, paper, x, hem + y, rows, which)
    if prow:
        lay(back, prow)
    in_water(back, FOOT_)
    near = Cel(W_, 84)
    hull(near, 8, 75, RAIL, ramp, band, deep=8, sheer=6)
    yy, xx = np.mgrid[0:84, 0:W_]
    lift = 6 * np.abs((xx - 41.5) / 33.5) ** 2.6 * np.where(xx > 41.5, 1.35, 1)
    near.c[yy < RAIL - np.round(lift)] = -1
    plank(near, 20, RAIL - 4, 62, RAIL - 2, 4)                 # the board the goods lie on
    for x in (23, 58):
        near.rect(x, RAIL - 1, x + 1, RAIL + 1, C(T, 1))
    goods(near)
    in_water(near, FOOT_)
    return dict(back=back, near=near)


B = RAIL - 5                                                    # the row things stand on


def g_figureheads(c):
    """The carver's: a heron, a hound, and a block with nobody in it yet."""
    lay(c, heron, 27, B); lay(c, hound, 41, B)
    lay(c, lambda n: (n.rect(52, B - 7, 58, B, C(T, 3)), n.rect(52, B - 7, 58, B - 6, C(T, 5)), n.rect(57, B - 5, 58, B, C(T, 1)), n.line(54, B - 5, 54, B - 2, C(T, 1))))


def heron(c, x, foot, flip=False):
    c.map(x - 4, foot - 14, ['.ccc.....', 'cck44....', '.cc..44..', '.cb......', '..cb.....', '..ccb....', '...cb....', '..ccb....', '.cccbb...', 'cccccba..', 'cbccbba..', '.bbbba...', '..tt.....', '.tttt....', '.ttttt...'],
          {'c': C(P, 4), 'b': C(P, 2), 'a': C(P, 1), 'k': C('ink', 0), '4': C('amber', 3), 't': C('timber', 3)}, flip)


def hound(c, x, foot, flip=False):
    c.map(x - 5, foot - 11, ['..a..a.....', '.abbba.....', '.bbcccc....', 'abbckcccc..', 'abbbccccck.', '.abbbba....', '.abbbb.....', 'abbbbba....', 'abbbbbb....', '.tttttt....', '.ttttt.....', '..ttt......'],
          {'a': C('chestnut', 1), 'b': C('chestnut', 2), 'c': C('chestnut', 3), 'k': C('ink', 0), 't': C('timber', 3)}, flip)


def moon(c, x, foot, flip=False):
    """Silence's own: a plain sickle of pale wood, which shines a little."""
    k = {'a': (C(P, 2), C('silver', 2)), 'b': (C(P, 4), C('silver', 3)), 'c': (C(P, 5), C('silver', 4)), 't': C('timber', 3)}
    c.map(x - 5, foot - 13, ['...ccc.....', '.ccb.......', '.cb........', 'cbb........', 'cb.........', 'cb.........', 'cbb........', '.cb......a.', '.cbbb..ba..', '..cbbbba...', '...aaa.....', '..ttt......', '..tttt.....', '..tttt.....'], k, flip)


def g_sails(c):
    for x, r, t in ((28, 'lilac', 2), (38, 'amber', 3), (48, 'red', 2)):
        lay(c, lambda n: folded(n, x - 5, B - 4, r, t, 9))
    lay(c, lambda n: folded(n, 31, B - 8, 'water', 2, 9))


def moth_lantern(c, x, foot):
    """A cage of thin wire, a light in it with wings."""
    c.map(x - 4, foot - 11, ['...oo....', '..o..o...', '.oooooo..', '.o.ww.o..', '.owffwo..', '.owffwo..', '.o.ww.o..', '.o....o..', '.oooooo..', '..o..o...'],
          {'o': C('copper', 3), 'w': (C(P, 4), C('amber', 4)), 'f': (C('amber', 5), C('flame', 4))})


def g_moths(c):
    for x in (29, 41, 54):
        lay(c, moth_lantern, x, B + 1)


def g_carpets(c):
    for x, r, t in ((27, 'red', 2), (36, 'blue', 1), (45, 'wine', 2)):
        lay(c, lambda n: (ball_end(n, x, B - 3, r, t)))
    lay(c, lambda n: ball_end(n, 32, B - 10, 'amber', 2))
    lay(c, lambda n: ball_end(n, 55, B - 3, 'water', 2))


def ball_end(c, x, y, ramp, t):
    """A rolled carpet by its end: its turns, and the pile outside."""
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    far = np.hypot(xx - x, yy - y)
    c.fill(far < 4.3, ramp, np.where(xx + yy < x + y - 1, t + 1, t))
    c.fill((far < 3.1) & (far > 2), P, 3)
    c.fill(far < 1, ramp, t - 1)


def g_tea(c):
    lay(c, lambda n: n.map(25, B - 10, ['....oo.....', '...cCc.....', '..bbbbb..b.', '.bcCcbbbbb.', '.bcccbbb...', '.bcccbba...', '..bbbba....', '..f.f.f....', '.ooooooo...', '.o.....o...'],
                               {'o': C('blackiron', 2), 'b': C('copper', 2), 'c': C('copper', 3), 'C': C('copper', 5), 'a': C('copper', 1), 'f': (C('flame', 1), C('flame', 3))}))
    for i, x in enumerate((40, 46, 52)):
        lay(c, lambda n: n.map(x, B - 3, ['wWWw', 'bwwb', '.bb.'], {'W': C('copper', 2), 'w': C(P, 5), 'b': C(('blue', 'red', 'water')[i], 2)}))


def g_hats(c):
    for x, which in ((26, 'top'), (37, 'cone'), (48, 'straw'), (57, 'top')):
        lay(c, hat, x, B, which)


HATS = {'top': (['..bbbb..', '..bccb..', '..bccb..', '..rrrr..', '.bbbbbb.'], {'b': C('jet', 2), 'c': C('jet', 3), 'r': C('red', 2)}),
        'cone': (['...w....', '...pp...', '..ppq...', '..pPpq..', '.ppppq..', '.wwwwww.'], {'p': C('lilac', 2), 'P': C('amber', 4), 'q': C('lilac', 1), 'w': C(P, 5)}),
        'straw': (['..sss...', '.ssssd..', '.rrrrr..', 'sssssssd'], {'s': C('straw', 3), 'd': C('straw', 2), 'r': C('blue', 2)})}


def hat(c, x, foot, which):
    rows, k = HATS[which]
    c.map(x - 4, foot - len(rows) + 1, rows, k)


def jar(c, x, foot, what):
    """A jar with a sky in it."""
    k = {'o': C('oak', 3), 'g': C('ice', 3), 'G': C('ice', 5), 'n': (C('slate', 2), C('slate', 3)), 's': (C('snow', 5), C('snow', 5)), 'r': (C('red', 3), C('red', 3)),
         'y': (C('amber', 4), C('amber', 5)), 'b': (C('blue', 2), C('blue', 3))}
    c.map(x - 3, foot - 8, {'snow': ['.oooo.', 'gggggg', 'Gnsnng', 'Gsnnsg', 'Gnnsng', 'Gnsnng', 'Gssssg', '.gggg.'],
                            'bow': ['.oooo.', 'gggggg', 'Gnrrng', 'Gryyrg', 'Gybbyg', 'Gbnnbg', 'Gnnnng', '.gggg.'],
                            'storm': ['.oooo.', 'gggggg', 'Gnnnng', 'Gnnyng', 'Gnyyng', 'Gnynng', 'Gnnnng', '.gggg.']}[what], k)


def g_jars(c):
    for x, what in ((26, 'snow'), (34, 'bow'), (42, 'storm'), (50, 'snow'), (57, 'bow')):
        lay(c, jar, x, B + 1, what)


def g_papers(c):
    """Rumours, rolled and tied, each with its ribbon."""
    for i, x in enumerate((25, 31, 37, 44, 50, 56)):
        y = B - 2 - (i % 2)
        lay(c, lambda n: (n.rect(x, y, x + 5, y + 2, C(P, 4)), n.rect(x, y, x + 5, y, C(P, 5)), n.rect(x + 2, y, x + 3, y + 2, C(('red', 'water', 'lilac')[i % 3], 2))))


def g_shells(c):
    """Echoes are kept in shells, mouth down."""
    for i, x in enumerate((25, 33, 41, 49, 57)):
        lay(c, lambda n: n.map(x - 3, B - 4 - i % 2, ['..aaa..', '.abcba.', 'abcbcba', 'acbcbca', '.aaaaa.'], {'a': C(('petal', 'pale', 'tan')[i % 3], 1), 'b': C(('petal', 'pale', 'tan')[i % 3], 3), 'c': C(('petal', 'pale', 'tan')[i % 3], 4)}))


def g_gloves(c):
    """Left ones."""
    for i, (x, r) in enumerate(((25, 'red'), (33, 'tan'), (41, 'blue'), (49, 'moss'), (57, 'lilac'))):
        lay(c, lambda n: n.map(x - 3, B - 7, ['.a.b.a.', '.b.b.b.', '.bbbbb.', 'abbbbb.', 'bbbbba.', '.bbbba.', '..www..', '..www..'], {'a': C(r, 1), 'b': C(r, 2), 'w': C(P, 4)}))


def no_goods(c):
    pass


S3 = (.18, .5, .82)
STALLS = {
    'carver': ('chestnut', ('red', 2), ('wine', 2, 3, (P, 3, S3)), g_figureheads, ((14, 2, ROUND, 'amber'), (70, 2, ROUND, 'amber')), 0),
    'sails': ('blue', (P, 4), ('lilac', 1, 5, ('amber', 3, (.1, .3, .5, .7, .9))), g_sails, ((15, 1, LONG, 'amber'), (42, 1, ROUND, 'red'), (69, 1, LONG, 'amber')), 3),
    'moths': ('pale', ('water', 2), ('tar', 2, 2, None), g_moths, ((16, 3, ROUND, 'sea'), (68, 3, ROUND, 'amber')), 1),
    'carpets': ('rust', ('amber', 3), ('red', 1, 7, ('amber', 3, S3)), g_carpets, ((14, 1, ROUND, 'red'), (40, 1, LONG, 'amber'), (70, 1, ROUND, 'red')), 2),
    'tea': ('moss', (P, 3), ('thatch', 3, 4, None), g_tea, ((15, 2, LONG, 'amber'), (69, 2, LONG, 'amber')), 0),
    'hats': ('wine', ('straw', 3), (P, 3, 8, ('water', 3, (.1, .3, .5, .7, .9))), g_hats, ((14, 1, ROUND, 'amber'), (44, 1, ROUND, 'sea'), (70, 1, ROUND, 'amber')), 3),
    'jars': ('slate', ('ice', 3), ('silver', 3, 6, ('blue', 2, S3)), g_jars, ((16, 2, ROUND, 'sea'), (68, 2, ROUND, 'sea')), 1),
    'rumours': ('jet', ('red', 1), ('soot', 2, 9, None), g_papers, ((15, 3, LONG, 'red'), (69, 1, ROUND, 'amber')), 0),
    'echoes': ('tan', ('petal', 2), ('petal', 1, 11, (P, 4, S3)), g_shells, ((15, 1, ROUND, 'amber'), (42, 2, ROUND, 'amber'), (69, 1, ROUND, 'red')), 2),
    'gloves': ('copper', ('moss', 2), ('moss', 2, 10, ('straw', 3, S3)), g_gloves, ((14, 2, LONG, 'amber'), (70, 2, ROUND, 'amber')), 1),
}


def skiff(ramp, band, what, which='amber', flip=False):
    """One of the others: somebody's boat, and a pole with a lantern on it."""
    c = Cel(58, 60)
    hull(c, 5, 50, 44, ramp, band, deep=6, sheer=4)
    thwart(c, 16, 41, 43)
    pole = 12 if what != 'net' else 40
    if what == 'sleeper':                                       # a cloak with a hat on it, and somebody under both
        lay(c, lambda n: n.map(24, 33, ['....sss.......', '..sssssss.....', '.aaaaaaaaaa...', 'aabbbbbbbbaaa.', 'abbbbbbbbbbbaa', 'abbbcbbbbbbbba', 'abbbbcbbbbbbba'], {'s': C('straw', 3), 'a': C('wine', 1), 'b': C('wine', 2), 'c': C('wine', 3)}))
    elif what == 'crates':
        lay(c, lambda n: crate_small(n, 24, 35)); lay(c, lambda n: crate_small(n, 34, 36))
    elif what == 'net':
        lay(c, net_heap, 22, 41, 12)
    elif what == 'cover':                                       # a hooped cover amidships
        yy, xx = np.mgrid[0:60, 0:58]
        m = (np.hypot((xx - 31) / 11., (yy - 43) / 13.) < 1) & (yy < 43)
        n = Cel(58, 60); n.fill(m, 'thatch', np.where(xx < 27, 4, np.where(xx < 36, 3, 2)))
        for x in (25, 31, 37):
            n.fill(m & (xx == x), 'thatch', 1)
        ink(n); c.put(n, 0, 0)
    c.rect(pole, 16, pole, 42, C(T, 4)); c.rect(pole + 1, 16, pole + 1, 42, C(T, 2)); c.line(pole, 17, pole + 5, 15, C(T, 3))
    lay(c, paper, pole + 5, 16, ROUND, which)
    in_water(c, 50)
    if flip:
        c.c, c.glow = c.c[:, ::-1].copy(), c.glow[:, ::-1].copy()
    return done(c, 29)


def string(wide, sag, lamps):
    """Lanterns on a cord between two masts."""
    c = Cel(wide + 10, sag + 20)
    at = lambda x: 2 + round(sag * 4 * (x / wide) * (1 - x / wide))
    for x in range(wide + 1):
        c.dot(5 + x, at(x), C('oak', 2))
    for x, rows, which in lamps:
        lay(c, paper, 5 + x, at(x) + 1, rows, which)
    c.c[0] = -1
    piece, facts = done(c, 5 + wide // 2)
    return piece, dict(facts, foot=[1, 1])


def gleam(ramp, frame):
    """A flame in black water: bars of its light, each a little aside from the last, narrower and dimmer as they come nearer."""
    c = Cel(13, 30)
    sway = (0, 1, 0, -1)
    for k, (y, long, tone) in enumerate(((1, 5, 5), (2, 7, 4), (4, 7, 4), (6, 5, 4), (8, 7, 3), (10, 4, 3), (13, 5, 3), (16, 3, 2), (19, 4, 2), (23, 2, 2), (27, 2, 1))):
        aside = 0 if k == 0 else sway[(k + frame) % 4] * (1 + (k > 5))
        long = max(1, long - ((k + frame) % 3 == 0 and k > 2))
        code = C(*PAPERS[ramp][min(5, max(1, tone))])
        c.rect(6 - long // 2 + aside, y + (k > 6 and frame % 2), 6 - long // 2 + aside + long - 1, y + (k > 6 and frame % 2), code)
    return c


def post_old(which):
    """Driven by nobody remembers whom; the taller ones lean."""
    c, yy, xx = canvas(20, 40)
    top, lean = ((8, 1), (14, 0), (4, -1), (18, 1))[which]
    for y in range(top, 35):
        x = 8 + round(lean * (34 - y) / 9)
        for i, t in enumerate((4, 3, 2, 1)):
            c.dot(x + i, y, C('moss', max(0, t - 1)) if y > 29 + (i * 3 + which) % 3 else C(D, t + (y == top)))
    if which == 0:
        turns(c, 11, 14, 13, 2)
    if which == 2:                                              # an iron hook, for a lantern
        c.map(1, 9, ['.ii', 'i..', 'i..', '.i.'], {'i': C('blackiron', 3)})
    ink(c)
    c.c[35:] = -1
    return done(c, 10)


def cormorant(frame):
    """It has the ring by day, and dries its wings as if it had been asked to."""
    k = {'a': C('jet', 0), 'b': C('jet', 1), 'c': C('jet', 2), 'd': C('jet', 3), 'y': C('amber', 3), 'w': C(P, 4)}
    wings = ['.......bb........', '......bcwyy......', '......bb.........', '......bb.........', '.cc...bbb....cc..', 'cbbcccbbbcccbbbc.', 'bbabbbbbbbbbabbb.', 'ba.babbcbbab.ab..', 'b..b.bbbbb.b..b..', '.....bbbbb.......', '......bbb........', '......a.a........']
    shut = ['.......bb........', '......bcwyy......', '......bb.........', '......bb.........', '......bbb........', '.....bccbb.......', '.....cbbbbb......', '.....bbbbab......', '.....bbbab.......', '......bab........', '......bbb........', '......a.a........']
    turned_ = [r if i not in (0, 1) else ('.......bb........', '....yywcb........')[i] for i, r in enumerate(shut)]
    c = Cel(21, 16)
    c.map(2, 2, (wings, shut, turned_)[frame], k)
    ink(c)
    return c


def carpet():
    """For the great hall: the sea at night, and every lantern on it twice."""
    w, h = 98, 50
    c = Cel(w, h); yy, xx = np.mgrid[0:h, 0:w]
    c.rect(3, 3, w - 4, h - 4, C('blue', 0))
    c.rect(3, 3, w - 4, 4, C('wine', 3)); c.rect(3, h - 5, w - 4, h - 4, C('wine', 1)); c.rect(3, 3, 4, h - 4, C('wine', 2)); c.rect(w - 5, 3, w - 4, h - 4, C('wine', 1))
    c.rect(6, 6, w - 7, 6, C('amber', 3)); c.rect(6, h - 7, w - 7, h - 7, C('amber', 2)); c.rect(6, 6, 6, h - 7, C('amber', 3)); c.rect(w - 7, 6, w - 7, h - 7, C('amber', 2))
    c.rect(8, h // 2, w - 9, h // 2, C('water', 1))
    for i, x in enumerate(range(16, w - 12, 11)):
        y = h // 2 - 9 - (i * 5 % 4)
        r = ('amber', 'red', 'amber')[i % 3]
        c.map(x - 2, y, ['.a.', 'aba', 'aba', '.a.'], {'a': C(r, 3 if r == 'amber' else 2), 'b': C(r, 5 if r == 'amber' else 3)})
        for j, n in enumerate((3, 1, 2, 1)):
            c.rect(x - 1 - n // 2, h // 2 + 3 + j * 3, x - 1 - n // 2 + n - 1, h // 2 + 3 + j * 3, C(r, 2 if r == 'amber' else 1))
        c.map(x - 4, h // 2 - 4, ['t....t', 'tttttt', '.tttt.'], {'t': C('timber', 3)})
    for y in range(4, h - 3, 2):                                # fringes
        c.dot(2, y, C(P, 3)); c.dot(w - 3, y, C(P, 2))
    c.outline()
    return done(c, w // 2)


def pieces():
    out = {}
    for name, how in STALLS.items():
        made = stall(*how)
        for part, cel in made.items():
            n, facts = done(cel, MID)
            y0 = int(np.nonzero(cel.a)[0].max())
            out['%s_%s' % (name, part)] = (n, dict(foot=[facts['foot'][0], n.h - 2 + (FOOT_ - y0)]))
        xs = [[x - MID, int(np.nonzero(made['back'].glow[:, x] >= 0)[0].max()) - FOOT_ if (made['back'].glow[:, x] >= 0).any() else -40, which] for x, _, _, which in how[4]]
        out[name + '_back'][1]['lamps'] = xs
    looks = (('blue', (P, 4), 'sleeper', 'amber'), ('chestnut', None, 'crates', 'red'), ('pale', ('red', 2), 'net', 'amber'), ('moss', None, 'cover', 'amber'), ('wine', ('straw', 3), 'cover', 'sea'), ('slate', (P, 3), 'net', 'red'))
    for i, look in enumerate(looks):
        out['skiff_%d' % (i + 1)] = skiff(*look, flip=i % 2 == 1)
        pole = 12 if look[2] != 'net' else 40
        x = pole + 5
        piece, facts = out['skiff_%d' % (i + 1)]
        facts['lamps'] = [[(57 - x if i % 2 else x) - 29, -26, look[3]]]
    bare = Cel(58, 60)                                          # the old man's: no cloth, no lamp, room for one more
    hull(bare, 5, 50, 44, 'soot', None, deep=6, sheer=4); thwart(bare, 14, 41, 43); in_water(bare, 50)
    out['skiff_bare'] = done(bare, 29)
    near = Cel(58, 60); near.c = bare.c.copy()
    yy, xx = np.mgrid[0:60, 0:58]
    near.c[yy < 44 - np.round(4 * np.abs((xx - 27.5) / 22.5) ** 2.6)] = -1
    out['skiff_bare_near'] = done(near, 29)
    R, A, B_ = (ROUND, 'red'), (ROUND, 'amber'), (LONG, 'amber')
    out['string_1'] = string(66, 7, [(9, *A), (22, *B_), (35, *R), (48, *A), (59, *B_)])
    out['string_2'] = string(66, 9, [(7, *B_), (20, *R), (33, *A), (46, *B_), (58, *A)])
    out['string_wide'] = string(112, 11, [(x, *(A, B_, A, R)[i % 4]) for i, x in enumerate(range(9, 110, 13))])
    for ramp in PAPERS:
        out['gleam_' + ramp] = ([gleam(ramp, f) for f in range(4)], dict(foot=[6, 1]))
    for i in range(4):
        out['post_%d' % (i + 1)] = post_old(i)
    out['cormorant'] = ([cormorant(f) for f in range(3)], dict(foot=[9, 14]))
    for name, draw in (('heron', heron), ('hound', hound), ('moon', moon)):
        c = Cel(22, 22); draw(c, 10, 18); ink(c)
        out['head_' + name] = done(c, 9)
    c = Cel(16, 18); moth_lantern(c, 8, 15); ink(c)
    out['moth_lantern'] = done(c, 7)
    for which in HATS:
        c = Cel(14, 12); hat(c, 7, 9, which); ink(c)
        out['hat_' + which] = done(c, 7)
    for what in ('snow', 'bow', 'storm'):
        c = Cel(12, 14); jar(c, 6, 11, what); ink(c)
        out['jar_' + what] = done(c, 6)
    lamps = []                                                  # the two by a seller's name: out, and burning
    for lit in (False, True):
        c = Cel(15, 18); paper(c, 7, 4, ['...oo...', '..bccb..', '.bcddcb.', '.bcddcb.', '.bcddcb.', '..bccb..', '...oo...'], 'amber')
        c.c = np.where(c.glow >= 0, c.glow if lit else shift(c.c, -2), c.c); c.glow[:] = -1
        c.dot(7, 3, C('oak', 1)); c.dot(7, 2, C('oak', 1)); ink(c); lamps.append(c)
    out['lamp'] = (lamps, dict(foot=[7, 16]))
    c = Cel(14, 16); c.map(3, 2, ['..oo...', '..oo...', '.cbba..', 'cbbbba.', 'cbSSba.', 'cbSbba.', 'cbSSba.', 'bbbbba.', '.bbba..'], {'o': C('oak', 3), 'a': C('blue', 0), 'b': C('blue', 1), 'c': C('blue', 3), 'S': C('silver', 4)}); ink(c)
    out['flask'] = done(c, 6)
    c = Cel(18, 14); c.map(2, 3, ['.ppppppppppp.', 'pqqqqrrqqqqqp', 'pwwwwrrwwwwwp', 'pwwwwrRwwwwwp', '.qqqqrRqqqqq.', '......r......', '.....r.r.....'], {'p': C(P, 5), 'q': C(P, 4), 'w': C(P, 3), 'r': C('red', 2), 'R': C('red', 1)}); ink(c)
    out['scroll'] = done(c, 8)
    for name, ramp in (('lilac', 'lilac'), ('amber', 'amber')):  # a folded sail, its rope round it
        c = Cel(26, 18); folded(c, 3, 11, ramp, 3, 19); folded(c, 4, 7, ramp, 2, 17)
        c.rect(12, 5, 13, 15, C('thatch', 4)); ink(c)
        out['sail_' + name] = done(c, 12)
    for name, ramp, t in (('cloud', P, 4), ('cloud_dark', 'slate', 2)):  # what was in the jar
        c = Cel(56, 28); yy, xx = np.mgrid[0:28, 0:56]
        puffs = ((14, 17, 9, 6), (25, 12, 10, 8), (37, 14, 9, 7), (44, 18, 7, 5), (28, 18, 20, 5))
        m = np.any([ellipse(28, 56, *p) for p in puffs], axis=0) & (yy < 23)
        c.fill(m, ramp, t)
        c.fill(m & (yy > 19), ramp, t - 2); c.fill(m & ~move(m, 0, 2) & (xx < 40), ramp, t + 1)
        for x0, y0, x1, y1 in ((17, 15, 23, 16), (31, 16, 39, 17)):
            c.rect(x0, y0, x1, y1, C(ramp, t - 1))
        ink(c); out[name] = done(c, 28)
    out['carpet'] = carpet()
    return out


if __name__ == '__main__':
    pack('isle_lanterns', pieces(), sys.argv[1] if len(sys.argv) > 1 else WORLD)
