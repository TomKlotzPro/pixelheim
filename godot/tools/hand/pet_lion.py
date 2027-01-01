"""The lion beside the hero, at its five ages: a cub in paws two sizes too big, a young one with a tuft for a mane, a lion whose mane keeps the evening's
light at its tips, one with a hearth for half a mane, and the other sun. Its bones are a pose, its faces are placed by hand, and its mane is one mass of
long locks under one light, whose ends come a beat after its head; the fire in it is drawn the same way. `python pet_lion.py OUT.png [age ...]`: every
frame, large."""
from beasts import Stage, bound, lit, shrink, trot
from pet_cat import curve
from kit import *

CELLS = (32, 48, 72, 72, 96)
STRIDES = (4.75, 5, 5, 5.5, 6.25)  # none under 4.75: at the hero's own pace its feet would slide (Gait.MAX_FPS)
COATS = ('sand', 'white', 'dark')
MORE = (('roar', 4, 5, False),)  # what it does beside what they all do (pets.ACTS)
FLOOR = {32: 27, 48: 39, 72: 61, 96: 83}
FACE = {4: (39, 13)}  # in the middle of its sun (pets.py)

# What each coat is made of, light to dark: its hide, the pale of its muzzle, its mane; then its eyes (by day, by night), its nose.
FUR = {
    'sand': dict(hide=[('pale', t) for t in (4, 3, 2, 1, 0)], pale=[('ivory', t) for t in (4, 3, 2, 1, 0)], mane=[('russet', t) for t in (5, 4, 3, 2, 1, 0)],
                 eye=(C('gilt', 3), C('flame', 3)), nose=C('madder', 1)),
    'white': dict(hide=[('plaster', t) for t in (5, 4, 3, 2, 1)], pale=[('plaster', t) for t in (5, 5, 4, 3, 2)], mane=[('thaw', t) for t in (5, 4, 4, 3, 2, 1)],
                  eye=(C('blue', 2), C('soul', 3)), nose=C('madder', 2)),
    'dark': dict(hide=[('hide', t) for t in (5, 4, 3, 2, 1)], pale=[('ivory', t) for t in (3, 3, 2, 1, 0)], mane=[('cocoa', t) for t in (4, 3, 2, 1, 0, 0)],
                 eye=(C('gilt', 3), C('flame', 3)), nose=C('jet', 0)),
}
# Its fire, from its rim to its heart: a noon's, a winter sun's, and what is left of one in an eclipse.
FIRE = {
    'sand': [('flame', 0), ('flame', 1), ('flame', 2), ('flame', 3), ('flame', 4)],
    'white': [('amber', 2), ('crown', 3), ('crown', 4), ('crown', 5), ('crown', 5)],
    'dark': [('ember', 1), ('flame', 0), ('flame', 1), ('flame', 2), ('flame', 3)],
}

# Its faces, going right, and where the skull's middle is in them. A letter: 0-4 its hide and u-y its pale fur, light to dark; a-f its mane, light to
# dark; e its brow, i its eye, q round it, k ink, n its
# nose, r R in its mouth, g its tongue, t a tooth, s a spot.
FACES = (
    {'calm': ('''
.12......23.
1332....2343
1331111123 43
.21s11s12s3.
.1111s112223
.1111111222.
.1qq111qq223
.1qu111qu223
..uu1uu1vv2.
..uunnnuvv..
...uuknvvw..
....vvvw....''', (5, 6)),
     'roar': ('''
............
12........23
1332....2343
133s11s123 43
.111s1112223
.1111111222.
.1qq111qq223
.1111u111223
..uunnnuvv2.
..ukkkkkvv..
..uktrtkvw..
...kggkkw...
...vkkkvw...''', (5, 6)),
     'back': ('''
.34......44.
3ee4....4ee4
3ee31112ee44
.3s11s12s24.
.1111s112223
.11111112223
.11111112223
.11111112223
..111111223.
...1111223..''', (5, 6))},
    {'calm': ('''
..12......23..
.1332....2343.
.1331111123 43.
..2111111223..
..11111112222.
.1111101112222
.1eee1011ee222
.1qiq1101qq22.
.11u110011v22.
..11110012 22.
..uuunnnuvv...
..uuuunnvvw...
..vuukkkvww...
...vvuuvww....
....wwww......''', (5, 7)),
     'roar': ('''
..............
.12........23.
.1332....2343.
.1331111123 43.
..11111112222.
.1111101112222
.1eee1011ee222
.1qqq1101qq22.
.11u110011v22.
..111nnn12 22.
..uuuknnkvv...
..ukkkkkkkv...
..uktrrrtkw...
..ukrRRRrkw...
..vkrgggkkw...
...vkkkkkw....
....vvvw......''', (5, 7)),
     'back': ('''
......bc......
.01...abc..22.
0132.aabcd2343
1343.abbcd3443
.33.aabbcdd33.
..11abbbccd22.
.111abbbccdd22
.111abbbccdd22
.11aabbbccdc23
.1abddbbccecd3
.1abbcdbcdccd.
.aabbcedcedcd.
.abb.ccdcdecd.
.ab..ccdcd.ce.
.b....cdd...e.
......cd......''', (6, 8))},
    {'calm': ('''
...1110112...
..111001122..
.11110011222.
.1eee101ee22.
.1qiq101qi22.
.1uqq100qv2..
.111110012 2..
.uuu1nnn1vv..
.uuuunnnvvw..
.vuuukkvvw...
..uukkkkww...
..vvuuvvw....
...wwwww.....''', (6, 4)),
     'roar': ('''
...1110112...
..111001122..
.11110011222.
.1eee101ee22.
.1qqq101qq22.
.1u11nnn1v2..
.uuu1nnn1vv..
.uukkkkkkkv..
.uuktrrrtkw..
.vukrRRRrkw..
.vukrgggrkw..
..vvkkkkkw...
..wvvuuvvw...
....wwww.....''', (6, 4))},
    {'calm': ('''
....111011....
...11100112...
..1111001122..
.111110011222.
.1eeee101eee2.
.12qii101qiq2.
.1uuqq100qqv2.
.11uu11001uv2.
.111111000122.
.uuuu1nnnn1vv.
.uuuuunnnvvvw.
.vuvuuuknvvww.
..uuuvkkkkvw..
..vvkkuuvkkw..
...vvvuuvvw...
....wwvvww....''', (6, 5)),
     'roar': ('''
....111011....
...11100112...
..1111001122..
.111110011222.
.1eeee101eee2.
.12qqq101qqq2.
.1uu11001uvv2.
.11u1nnnn1uv2.
.uuuu1nnn1uvv.
.uuukkkkkkkvv.
.uukktrrrtkkw.
.uukktrrrtkkw.
.vukrRRRRRrkw.
.vukrRgggRrkw.
..vkktgggtkkw.
..vvkkkkkkkw..
...wvvuuvvw...
....wwwwww....''', (6, 5))},
    {'calm': ('''
....11100112...
...1111001122..
..111110011222.
.1111110011222.
.1eeeee101eeee2
.112qiiq01qiiq2
.11uuqq100qquv2
.1111u11001uv2.
.11111110001222
.uuuu110001 1vv.
.uuuuu1nnnn1vv.
.uuuuuunnnnvvvw
.vuvuvuuknvvwvw
..uuuuukkkkvww.
..vvukkuuvkkkw.
...vvvvuuvvww..
....wvvvvvww...
.....wwwwww....''', (7, 6)),
     'roar': ('''
....11100112...
...1111001122..
..111110011222.
.1111110011222.
.1eeeee101eeee2
.112qqqq01qqqq2
.11uu111001uvv2
.111u1nnnnn1uv2
.uuuuu1nnnn1vvv
.uuuuuknnnkvvvw
.uukkkkkkkkkkkw
.uukktrrrrrtkkw
.uukktRRRRRtkkw
.vukkrRRRRRrkkw
.vukkRRgggRRkkw
..vukktgggtkkw.
...vvkkkkkkkw..
....wvvuuuvww..
.....wwwwwww...''', (7, 6))},
)
# A little one's eyes shut: one line each, and none of the light that was in them or under them.
SHUT = {0: (('qq111qq', '1111111'), ('qu111qu', 'qq111qq')), 1: (('u110011v', '11100112'),)}
CLASP = ('.kkk.', 'kGggk', 'kgogk', 'kggok', '.kkk.')
EAR = {'near': ('.11.', '1332', '1343', '.23.'), 'far': ('.12.', '2343', '2443', '.33.'), 'near_back': ('.22.', '2334', '233.'), 'far_back': ('.23.', '2344', '.34.')}

# The great mane's locks, outermost first: root, middle and tip, across and up from the middle of the skull, each with how thick it is there. All of them
# fall back and down, as hair does. The last figure: how many tones darker it is than those about the face.
LOCKS = (
    ((5, -5, 3), (8, -10, 2.8), (7, -16, .6), 2),
    ((1, -7, 4), (2, -13, 3.6), (0, -18, .6), 2),
    ((-4, -6, 4.4), (-7, -12, 4), (-9, -18, .6), 2),
    ((-6, -1, 4.6), (-12, -7, 4.4), (-15, -15, .6), 1),
    ((-5, 3, 4.6), (-13, 1, 4.4), (-20, -8, .6), 1),
    ((7, 1, 3), (11, -4, 2.6), (11, -11, .6), 1),
    ((3, -7, 3), (4, -11, 2.6), (3, -15, .6), 1),
    ((-3, -7, 3.4), (-4, -11, 3), (-6, -15, .6), 1),
    ((-6, -2, 3.6), (-9, -6, 3.2), (-12, -11, .6), 0),
    ((-3, 7, 4), (-10, 8, 3.6), (-18, 1, .6), 0),
    ((-6, 3, 3.2), (-9, 0, 2.8), (-13, -5, .6), 0),
    ((6, 6, 2.8), (10, 4, 2.4), (13, -2, .6), 0),
    ((4, 7, 3.4), (9, 8, 2.8), (13, 3, .6), 0),
    ((-1, 8, 3.2), (-7, 9, 3), (-15, 8, .6), 0),
    ((5, 8, 3), (0, 11.6, 2.6), (-8, 12, .6), 0),
)
BEHIND = (  # and going away
    ((5, 0, 3.6), (8, -7, 3.2), (7, -15, .6), 2),
    ((1, -2, 4.4), (2, -11, 4), (1, -18, .6), 2),
    ((-4, 0, 4.8), (-8, -9, 4.4), (-9, -18, .6), 2),
    ((-5, 4, 4.8), (-13, -1, 4.6), (-19, -10, .6), 1),
    ((5, 4, 3.4), (9, -1, 3), (11, -8, .6), 1),
    ((4, 2, 4.2), (4, -5, 3.8), (1, -13, .6), 1),
    ((-3, 4, 4.4), (-6, -4, 4), (-8, -13, .6), 1),
    ((-3, 7, 4), (-10, 7, 3.6), (-18, 0, .6), 0),
    ((3, 7, 3.4), (8, 7, 2.8), (11, 0, .6), 0),
    ((2, 6, 4), (-1, 0, 3.6), (-5, -8, .6), 0),
    ((-1, 8, 3.4), (-7, 9, 3), (-15, 7, .6), 0),
    ((4, 7, 3.4), (0, 11, 3), (-8, 13, .6), 0),
)
UP = (  # those that stand up, against all sense, and keep the evening's light at their tips
    ((-6, -1, 3.6), (-13, 1, 3), (-19, 6, .6)),
    ((-5, 3, 3.8), (-12, 7, 3.2), (-16, 14, .6)),
    ((-3, 6, 3.8), (-8, 12, 3), (-9, 20, .6)),
    ((0, 7, 3.6), (-1, 13, 2.8), (1, 21, .6)),
    ((3, 7, 3.4), (5, 12, 2.6), (8, 18, .6)),
    ((6, 4, 3), (10, 8, 2.4), (14, 13, .6)),
)
BACK = (  # the fire's, once it is one: from its brow over its nape
    ((-4, -5, 3.4), (-11, -7, 3), (-18, -6, .6)),
    ((-6, -2, 3.8), (-13, -1, 3.4), (-21, 2, .6)),
    ((-5, 2, 3.8), (-12, 5, 3.4), (-18, 10, .6)),
    ((-3, 5, 3.8), (-9, 10, 3.2), (-14, 16, .6)),
    ((0, 7, 3.6), (-4, 12, 2.8), (-7, 18, .6)),
    ((3, 7, 3.2), (1, 12, 2.4), (0, 17, .6)),
    ((6, 5, 2.8), (6, 9, 2.2), (6, 14, .6)),
)
RING = tuple(((np.cos(a) * 6, np.sin(a) * 6, 4), (np.cos(a + .12) * 9, np.sin(a + .12) * 9, 2.9), (np.cos(a + .3) * 13, np.sin(a + .3) * 13, .6), j % 2)
             for j, a in enumerate(np.linspace(0, 2 * np.pi, 15)[:-1] + .2))  # the other sun's: short, all round, the least it can do for its rays
TUFT = (  # the young one's: a crest that won't lie down, and three hairs under its chin
    ((-1, -4, 2), (-2, -7, 1.6), (-3, -10, .5), 1),
    ((2, -5, 1.6), (2, -8, 1.3), (1, -10, .5), 1),
    ((-4, 0, 2), (-6, -2, 1.7), (-8, -6, .5), 1),
    ((-3, 3, 2), (-6, 2, 1.7), (-9, -2, .5), 0),
    ((-1, 5, 1.8), (-4, 6, 1.5), (-7, 4, .5), 0),
    ((1, 5, 1.6), (0, 8, 1.3), (-3, 8, .5), 0),
)

# How each is built, in pixels: across from the middle, up from the ground. `head`: the skull's middle; `round`: how thick at the hip, the waist, the
# chest; `leg`: at its top, its joint, its foot; `side`: how far across its other legs stand; `mane`: how big, the great one's being 1.
AGES = (
    dict(z=.6, hip=(-3.8, 5.2), sho=(1., 5.2), head=(3, 10), round=(2.6, 2.4, 2.4), neck=(2.2, 2.2), leg=(1.35, 1.2, 1.35), thigh=1.9, paw=1.5, deep=.8, side=1.5, mane=0,
         tail=((-6, 5.4, .75), (-8, 6.4, .65), (-9.2, 9.2, .65)), tuft=1.1),
    dict(z=.85, hip=(-6.8, 11), sho=(2.4, 11), head=(6.4, 15.6), round=(2.7, 2.1, 2.9), neck=(2.4, 2.4), leg=(1.7, 1.3, 1.3), thigh=2.4, paw=1.7, deep=1.4, side=1.9, mane=1,
         tail=((-9, 12, .9), (-11.8, 10, .8), (-13.8, 8, .8), (-16, 9.4, .8)), tuft=1.6),
    dict(z=1., hip=(-9.6, 12.8), sho=(3.6, 13), head=(9.2, 17.8), round=(3.7, 3.2, 4.5), neck=(4, 3.6), leg=(2.2, 1.7, 1.55), thigh=3.3, paw=1.9, deep=1.8, side=2.4, mane=.6,
         tail=((-12.8, 14.2, 1.2), (-16.2, 11, 1), (-18.8, 7.4, 1), (-21.6, 7.4, 1)), tuft=2),
    dict(z=1.2, hip=(-11.8, 15.2), sho=(3.8, 15.6), head=(11, 21.8), round=(4.6, 4., 5.8), neck=(5, 4.6), leg=(2.7, 2.1, 1.85), thigh=4.1, paw=2.3, deep=2.2, side=2.8, mane=.8,
         tail=((-15.8, 16.8, 1.4), (-19.6, 13, 1.2), (-21.8, 8.4, 1.2), (-24.6, 7.8, 1.2)), tuft=2.4),
    dict(z=1.4, hip=(-14, 17.8), sho=(4.2, 18.4), head=(12.8, 26), round=(5.5, 4.8, 7), neck=(6, 5.6), leg=(3.3, 2.5, 2.2), thigh=5, paw=2.7, deep=2.6, side=3.3, mane=1,
         tail=((-18.8, 19.6, 1.6), (-23.6, 15.4, 1.4), (-27, 10, 1.4), (-31, 9.6, 1.4)), tuft=3),
)


def lines(rows):
    return [r.replace(' ', '') for r in rows.split('\n') if r.strip()]


class Lion:
    """One frame of it. `burns`: how its fire is in this one: where in its wavering, 0 to 1, and how high, 1 being at rest."""
    burns = 0, 1

    def __init__(self, age, row, coat, up=0.):
        self.age, self.k, self.row, self.f, self.up = age, AGES[age], row, dict(FUR[coat], fire=FIRE[coat]), up
        self.s = Stage(CELLS[age], FLOOR[CELLS[age]])
        self.fire = np.zeros((self.s.n, self.s.n), bool)  # what of it is fire

    def X(self, x):
        return self.s.mid + x

    def Y(self, y):
        return self.s.floor - y - self.up

    def path(self, *pts):
        return self.s.limb(*[(self.X(x), self.Y(y), r) for x, y, r in pts])

    def tint(self, m, of, t):
        """`of` its coat, `t` steps from its lightest."""
        self.over(m)
        codes = np.array([C(*c) for c in self.f[of]])
        self.s.c.c = np.where(m, codes[np.clip(t, 0, len(codes) - 1)], self.s.c.c)

    def over(self, m):
        """Something before its fire: nothing shines through it."""
        self.fire &= ~m
        self.s.c.glow = np.where(m, -1, self.s.c.glow)

    def form(self, m, of='hide', low=0, cuts=(.14, .56, .84), before=1):
        self.s.c.shade(grow(m) & ~m, -before)
        r = lit(m)
        self.tint(m, of, tidy(np.where(m, np.select([r < c for c in cuts], (0, 1, 2), 3) + low, -1), m, 2))
        self.s.hand &= ~m
        return m

    def key(self, shut):
        f, k = self.f, {'k': INK, 'n': self.f['nose'], 'r': C('wine', 2), 'R': C('wine', 0), 'g': C('madder', 3), 't': C('ivory', 4), 's': C(*self.f['hide'][2]), 'e': C(*self.f['hide'][3])}
        for letters, of in (('01234', 'hide'), ('uvwxy', 'pale'), ('abcdef', 'mane')):
            k.update({m: C(*f[of][n]) for n, m in enumerate(letters)})
        return dict(k, q=C(*f['hide'][4]), i=C(*f['hide'][4]), e=C(*f['hide'][1])) if shut else dict(k, q=INK, i=f['eye'])

    def leg(self, front, joint, foot, far):
        (jx, jy), (fx, fy), (a, b, e), z = joint, foot, self.k['leg'], self.k['z']
        if front:  # a pillar: the shoulder, the elbow close to the chest, the wrist, the paw
            elbow = (jx + (fx - jx) * .4 - .7 * z, jy + (fy - jy) * .46)
            wrist = (fx + (.1 + .3 * fy) * z, fy + (elbow[1] - fy) * .4) if not self.up else ((elbow[0] + fx) / 2, (elbow[1] + fy) / 2)
            m = self.path((jx, jy, a * 1.3), (*elbow, a), (*wrist, b), (fx, fy + e, e))
        else:
            knee = (jx + (fx - jx) * .4 + 1.5 * z, jy + (fy - jy) * .48)
            hock = (fx - (1.8 - .1 * fy) * z, fy + (jy - fy) * .34)
            m = self.path((jx, jy, self.k['thigh']), (*knee, a * 1.2), (*hock, b * .86), (fx, fy + e, e * .9))
        flat = (self.s.y <= self.Y(fy) + .3) | (self.up > 0)
        self.form(m & flat, low=2 * far, cuts=(.12, .56, .86))
        r = e * 1.12
        paw = self.path((fx, fy + r * .55, r), (fx + self.k['paw'], fy + r * .5, r)) & flat
        self.form(paw, low=2 * far, cuts=(.3, .74, 1), before=0)
        if z >= 1:  # its toes
            self.s.c.shade(paw & (np.abs(self.s.y - round(self.Y(fy))) < 1.1) & (np.abs(self.s.x - round(self.X(fx + self.k['paw'] * .9))) < .5), -1)

    def tail(self, pts):
        """Thin as a rope, and the tuft at its end is its mane's."""
        self.form(self.path(*curve(pts)), cuts=(.2, .56, .84))
        (x0, y0, _), (x, y, _), r = pts[-2], pts[-1], self.k['tuft']
        on = max(.1, np.hypot(x - x0, y - y0))
        ux, uy = (x - x0) / on, (y - y0) / on
        if self.age < 3:
            self.form(self.path((x, y, r * .8), (x + ux * r * .8, y + uy * r * .8, r), (x + ux * r * 2.2, y + uy * r * 2.2, .5)), 'mane', 1, (.2, .6, 1))
        else:  # it has caught too, and goes up as fire does
            self.burn(self.path((x, y, r * .7), (x + ux * r * .9, y + uy * r * .5 + r * .4, r), (x + ux * r * 1.6, y + uy * r * .8 + r * 1.9, r * .6), (x + ux * r * 1.3, y + uy * r * .8 + r * 3.2, .5)))

    def trunk(self, hip, sho, arch=0., blade=0.):
        (hx, hy), (sx, sy), (rh, rw, rc), z = hip, sho, self.k['round'], self.k['z']
        m = self.path(*curve([(hx, hy, rh), ((hx + sx) / 2, (hy + sy) / 2 + arch - .3 * z, rw), (sx, sy, rc)]))
        return self.form(m | self.path((sx - 1.2 * z, sy + rc * .5 + blade, rc * .55), (sx + .6 * z, sy, rc * .8)))

    def neck(self, sho, head):
        a, b = self.k['neck']
        self.form(self.path((sho[0] + .4 * self.k['z'], sho[1] + .4 * self.k['z'], a), (head[0], head[1] - .4, b)), cuts=(.2, .6, .88), before=0)

    def spots(self, m, at):
        """A cub is born with them, and one still finds a few on a young one's thighs."""
        inner, (x, y) = m & move(m, 1, 0) & move(m, -1, 0) & move(m, 0, 1) & move(m, 0, -1), at
        for dx, dy in ((-1, 1), (1, 2), (2, 0), (4, 2), (5, 0), (0, -1)) if not self.age else ((-2, -1), (0, 0), (-1, 2)) if self.age == 1 else ():
            self.s.c.shade(inner & (np.abs(self.s.x - round(self.X(x + dx)) + .5) < 1) & (self.s.y == round(self.Y(y + dy))), -1)

    def mane(self, at, drift):
        """All its locks as one mass, lit as one; then each lifted off the one below it by a line of light, and a line of shade. `drift`: how far their
        ends are behind."""
        size, n = self.k['mane'] * (.8 if self.age == 4 and self.row else 1), self.s.n
        locks = TUFT[:-2 if self.row else None] if self.age == 1 else RING if self.age == 4 and not self.row else [k for k in (BEHIND if self.row else LOCKS) if self.age > 2 or k[3] < 2]
        if self.age == 2:
            locks = [*locks, *((*way, 0) for way in UP)]
        top, deep = np.full((n, n), -1), np.zeros((n, n), int)
        for j, (*way, low) in enumerate(locks):
            m = self.path(*curve([(at[0] + x * size + drift[0] * w, max(r * size * .7, at[1] + y * size + drift[1] * w), max(.5, r * size)) for (x, y, r), w in zip(way, (0, .5, 1))], 4))
            top[m], deep[m] = j, low
        m = top >= 0
        r = lit(m)
        over = np.maximum(move(top, 1, 1, -1), move(top, 0, 1, -1)) > top
        edge = (move(top, 1, 1, -1) < top) & ~over
        t = np.select([r < .16, r < .52, r < .82], (1, 2, 2), 3) + deep + over - edge
        self.s.c.shade(grow(m) & ~m, -1)
        self.tint(m, 'mane', tidy(np.where(m, t, -9), m, 2))
        self.s.hand |= m
        return m

    def glows(self, m, t):
        """Fire, where `m` is, `t` steps from its rim: it is drawn once, and shines as it is drawn."""
        c = self.s.c
        c.c = np.where(m, np.array([C(*q) for q in self.f['fire']])[np.clip(t, 0, 4)], c.c)
        c.glow = np.where(m, c.c, c.glow)
        self.s.hand |= m
        self.fire |= m

    def burn(self, m, cool=0):
        """A flame: its edge, what is inside it, its heart."""
        inner = shrink(m)
        self.glows(m, 1 + inner + shrink(inner).astype(int) - cool)

    def rays(self, at, lean):
        """The other sun's: a straight one, a waving one, all the way round, as on the old signs, and longest behind, as a mane is. `lean`: how far the wind
        of its running lays them back."""
        size, n, (turn, long) = self.k['mane'], 16, self.burns
        for waves in (1, 0):
            m = np.zeros_like(self.fire)
            for j in range(waves, n, 2):
                a = 2 * np.pi * j / n + .2
                ux, uy = np.cos(a), np.sin(a)
                far = long * size * ((9 if waves else 11) * (1 + .3 * np.cos(a - 2.3)) + 1.2 * np.sin(2 * np.pi * (turn + j * .31)))
                side = 1.6 * waves * np.cos(2 * np.pi * turn + j) * size
                way = []
                for t, r in ((0, 3.2), (.35, 2.3 if waves else 2.5), (.7, 1.4), (1, .5)):
                    off = side * np.sin(t * 5.2)
                    way.append((at[0] + ux * (11 * size + far * t) - uy * off + lean[0] * t ** 1.3, at[1] + uy * (11 * size + far * t) + ux * off + lean[1] * t ** 1.3, max(.5, r * size)))
                m |= self.path(*curve(way, 4))
            self.burn(m, waves)
        self.glows(self.path((*at, 12.8 * size)) & (self.s.y <= self.s.floor), 3)

    def caught(self, at, drift):
        """What has caught of its mane: the tips of the locks that stand up, at first; then those that lie back from its brow, all but their roots."""
        size, (turn, long), low = self.k['mane'], self.burns, self.age == 2
        locks = []
        for j, way in enumerate(UP if low else BACK):
            w = 1.5 * np.sin(2 * np.pi * (turn + j * .37)) * (not low)
            pts = curve([(at[0] + x * size * (1 if low else long ** t) + (drift[0] + w) * t, at[1] + (y * size + w * (j % 2)) * (1 if low else long ** t) + drift[1] * t, max(.5, r * size)) for (x, y, r), t in zip(way, (0, .5, 1))], 4)
            locks.append(pts[int(len(pts) * (.66 if low else (.12, .32, .2)[j % 3])):])
        m = np.any([self.path(*pts) for pts in locks], axis=0)
        self.burn(m, -low)
        if not low:  # one fire, and the heart of each flame of it
            hearts = np.any([self.path(*[(x, y, r * .42) for x, y, r in pts[:int(len(pts) * .8)]]) for pts in locks], axis=0) & self.fire
            self.glows(shrink(m) & self.fire, 2), self.glows(hearts & shrink(m), 3)

    def ears(self, at):
        high = 2 * self.row
        for side, (x, y) in zip(('far', 'near'), {2: ((3, 6), (-7, 6)), 3: ((4, 8), (-8, 8)), 4: ((4, 9), (-10, 9))}[self.age]):
            self.place(self.X(at[0]) + x, self.Y(at[1]) - y - high, EAR[side + '_back' * self.row], self.key(False))

    def head(self, at, face='calm', shut=False, drift=(0, 0)):
        x, y = round(self.X(at[0])), round(self.Y(at[1]))
        own = (x - self.s.mid, self.s.floor - self.up - y)
        self.sun = own
        if self.age == 4:
            self.rays(own, (np.clip(drift[0] * 3, -16, 3), drift[1]))
        if self.age:
            self.mane(own, drift)
        if self.age in (2, 3):
            self.caught(own, drift)
        if self.age > 1:
            self.ears(at)
        faces = FACES[self.age]
        if self.row and self.age > 1:
            return
        rows, (ax, ay) = faces['back' if self.row else face]
        for was, now in SHUT.get(self.age, ()) if shut else ():
            rows = rows.replace(was, now)
        if self.age == 4:
            self.scarf(x - ax, y - ay, lines(rows))
        self.place(x - ax, y - ay, lines(rows), self.key(shut))

    def scarf(self, x, y, rows):
        """What is left of a red one that went round it twice, and the throne's own gold to hold it."""
        face = Cel(self.s.n, self.s.n)
        face.map(x, y, rows, dict.fromkeys(''.join(rows), INK))
        m = np.any([move(face.a, dx, dy) for dx, dy in ((0, 1), (0, 2), (0, 3), (-1, 1), (1, 1), (-1, 2), (1, 2), (-2, 1), (2, 1))], axis=0) & ~face.a & (self.s.y > y + len(rows) * .68) & (self.s.y <= self.s.floor)
        self.over(m)
        self.s.c.shade(grow(m) & ~m & ~self.fire, -1)
        self.s.c.fill(m, 'red', 2 + (m & ~move(m, 1, 1)).astype(int) - (m & ~move(m, -1, -1)).astype(int))
        self.s.hand |= m
        self.place(x + 5, y + len(rows) - 1, CLASP, {'g': C('gilt', 3), 'G': C('gilt', 4), 'o': C('gilt', 1), 'k': INK})

    def place(self, x, y, rows, key):
        own = Cel(self.s.n, self.s.n)
        own.map(round(x), round(y), rows, key)
        self.over(own.a)
        self.s.map(x, y, rows, key, 1)

    def done(self):
        """The line round a fire is no ink: it is where the fire ends."""
        c, solid = self.s.c, self.s.c.a & ~self.fire
        c.c = np.where(self.fire, c.glow, c.c)
        self.s.done()
        rim, code = (c.c == INK) & ~solid & grow(self.fire), C(*self.f['fire'][0])
        c.c, c.glow = np.where(rim, code, c.c), np.where(rim, code, c.glow)
        if self.age == 4 and self.burns[1] >= 1:
            self.sparks()
        return c

    def sparks(self):
        """What flies off it behind, and is out before the ground."""
        c, (x, y), (turn, long) = self.s.c, self.sun, self.burns
        for n, high in enumerate((15, 3, 9)):
            t = (turn + n / 3) % 1
            px, py = round(self.X(x - 17 - (5 + 9 * long) * t - 2 * n)), round(self.Y(y + high - 17 * t * t - self.up))
            if t < .9 and not c.a[py, px]:
                c.c[py, px] = c.glow[py, px] = C(*self.f['fire'][3 - int(t * 3.4)])


def stand(age, row, coat, hip=None, sho=None, head=None, feet=None, tail=None, face='calm', shut=False, drift=(0, 0), arch=0., blade=0., up=0.):
    """On its four legs. `feet`: near fore, far fore, near hind, far hind, each (across, up)."""
    c = Lion(age, row, coat, up)
    k = c.k
    hip, sho, head, tail = hip or k['hip'], sho or k['sho'], head or k['head'], tail or k['tail']
    z, deep, (rh, rw, rc) = k['z'], k['deep'], k['round']
    feet = feet or near(k)
    fore, hind = (deep, 0) if row else (0, deep)  # what is farther from us stands higher
    hip, sho, head = (hip[0], hip[1] + hind * .6), (sho[0], sho[1] + fore * .6), (head[0], head[1] + fore * .8)
    side = k['side'] * (-1 if row else 1)

    def lay(front, far):
        x, y = feet[(0 if front else 2) + (far != bool(row))]
        joint = (sho[0] + .4 * z, sho[1] - rc * .3) if front else (hip[0] - .2 * z, hip[1] - rh * .15)
        lift = (fore if front else hind) + far * (.9 if deep > 1 else .6)
        c.leg(front, (joint[0] + far * side * .8, joint[1] + far * .4), (x + far * side * .6, y + lift), far)

    c.tail([(x, y + hind * .6, r) for x, y, r in tail])
    lay(False, True), lay(True, True)
    m = c.trunk(hip, sho, arch, blade)
    lay(False, False), c.spots(m, hip), lay(True, False), c.neck(sho, head)
    c.head(head, face, shut, drift)
    return c.done()


def near(k):
    (hx, _), (sx, _), z = k['hip'], k['sho'], k['z']
    return (sx + .4 * z, 0), (sx + 3.4 * z, 0), (hx - 2 * z, 0), (hx + 1.6 * z, 0)


def couched(age, row, coat, head, breath=0., face='calm', shut=False, tail=(0, 0), drift=(0, 0), reach=1.):
    """Down on its belly, its fore paws before it, as they do on a rock at noon. `head`: how far from where it is when it stands."""
    c = Lion(age, row, coat)
    k = c.k
    z, (rh, rw, rc), (a, b, e) = k['z'], k['round'], k['leg']
    hip, sho = (k['hip'][0] - .6 * z, rh * .94), (k['sho'][0] - .8 * z, rc * .98 + breath)
    at = (k['head'][0] + head[0], k['head'][1] + head[1] + breath)

    def arm(far):
        x, y = sho[0] + (.4 + 2 * far) * z, far * 1.2 * z
        flat = c.s.y <= c.Y(y) + .3
        c.form(c.path((x, rc * .75 + y, a * 1.25), (x + 1.4 * z, e + y, e * 1.1), (x + (4.6 + 2 * reach) * z, e * .8 + y, e)) & flat, low=2 * far, cuts=(.14, .6, .86))
        c.form(c.path((x + (4.4 + 2 * reach) * z, e * .8 + y, e * 1.1), (x + (5.4 + 2 * reach) * z, e * .8 + y, e * 1.1)) & flat, low=2 * far, cuts=(.3, .74, 1), before=0)

    def haunch():
        x = hip[0] + rh * .7
        c.form(c.path((x, e * .7, e), (x + rh * 1.5 + k['paw'], e * .7, e)) & (c.s.y <= c.s.floor), cuts=(.3, .74, 1))
        c.form(c.s.blob(c.X(x), c.Y(rh * .9), rh * 1.2, rh * 1.02) & (c.s.y <= c.s.floor), cuts=(.18, .58, .86))

    x = hip[0] - rh * .8
    r = k['tail'][-1][2]
    q = z * (1 if age else .7)
    c.tail([(x, 2.4 * z, k['tail'][0][2]), (x - 3 * q, r, r), (x - 7 * q, r * .8, r), (x - 10 * q + tail[0], r * .8 + tail[1], r)])
    arm(1), c.trunk(hip, sho, .3 * z), haunch(), arm(0)
    c.head(at, face, shut, drift)
    return c.done()


def seated(age, row, coat, i):
    """A little one, upright on its haunches: very straight, and its tail can't keep still."""
    c = Lion(age, row, coat)
    k = c.k
    z, (rh, rw, rc), (a, b, e) = k['z'], k['round'], k['leg']
    (hx, hy), (sx, sy) = k['hip'], k['sho']
    breath, long = (0, .3, .6, .3)[i], np.hypot(sx - hx, sy - hy)
    hip = (-long * .46 - .6, rh * .96)
    sho = (hip[0] + long * .52, hip[1] + long * .84 + breath)
    head = (sho[0] + (k['head'][0] - sx) * .7, sho[1] + (k['head'][1] - sy) + z)
    x, wave, r = hip[0] - rh * .7, (0, 1, 1.8, .8)[i], k['tail'][-1][2]

    def arm(far):
        x = sho[0] + (.9 + 1.7 * far) * z
        flat = c.s.y <= c.Y(.8 * far * (age > 0)) + .3
        c.form(c.path((x - .6 * z, sho[1] - rc * .4, a * 1.2), (x - .2 * z, sho[1] * .45, b), (x, e, e)) & flat, low=2 * far, cuts=(.12, .56, .86))
        c.form(c.path((x, e * .7, e * 1.1), (x + k['paw'], e * .7, e * 1.1)) & flat, low=2 * far, cuts=(.3, .74, 1), before=0)

    c.tail([(x, 1.6 * z, k['tail'][0][2]), (x - 2.6 * z, r, r), (x - 5.6 * z, r + wave * .5, r), (x - 7 * z, 2.4 * z + wave, r)])
    arm(1)
    m = c.form(c.path(*curve([(*hip, rh), ((hip[0] + sho[0]) / 2 - .8 * z, (hip[1] + sho[1]) / 2, (rw + rh) / 2), (sho[0], sho[1] - rc * .2, rc * .94)])))
    c.spots(m, hip)
    arm(0)
    x = hip[0] + rh * .6
    c.form(c.path((x, e * .7, e), (x + rh * 1.2 + k['paw'], e * .7, e)) & (c.s.y <= c.s.floor), cuts=(.3, .74, 1))
    c.form(c.s.blob(c.X(x), c.Y(rh * .92), rh * 1.12, rh * 1.04) & (c.s.y <= c.s.floor), cuts=(.2, .6, .88))
    c.neck(sho, head)
    c.head(head, drift=(0, -breath))
    return c.done()


def curled(age, row, coat, i):
    """A little one asleep in a ring, its chin on its paws; its side goes up, and down."""
    c = Lion(age, row, coat)
    k = c.k
    z, (rh, rw, rc) = k['z'], k['round']
    w = (k['sho'][0] - k['hip'][0]) * .44 + rh * .6
    h = rh * 1.75 + 1 + i * .8
    side = c.path(*curve([(-w, rh * .9, rh * .95), (-w * .4, h - rh, rh), (w * .5, h - rh * 1.1, rc * .95), (w, rc * .8, rc * .85)])) | c.path((-w, 1, 1.4 * z), (w, 1, 1.4 * z)) | c.path((-w * .6, rh, rh * .9), (w * .7, rh, rh * .9))
    side &= c.s.y <= c.s.floor
    r, high = max(.8, k['tail'][-1][2]), len(lines(FACES[age]['back' if row else 'calm'][0]))

    def body():
        c.spots(c.form(side), (-w * .3, rh + i * .8))
        c.form(c.s.blob(c.X(-w * .8), c.Y(rh * .84), rh * 1.12, rh * .94) & (c.s.y <= c.s.floor), cuts=(.2, .6, .88))

    ay = FACES[age]['calm'][1][1]
    if row:
        c.head((w * .6, h - .6), shut=True), body()
    else:
        body(), c.head((w * .62, high - 1 - ay - .4), shut=True)
    c.tail([(-w - rh * .8, 2.4 * z, r), (-w * .9, .9 * z, r), (-w * .4, .5, r), (-w * .1, .6, r)])
    return c.done()


FRAMES = {'idle': 4, 'walk': 6, 'sit': 4, 'sleep': 2, 'windup': 2, 'attack': 3, 'fallen': 1, 'joy': 4, 'roar': 4}
HANG = (0, 1, 1, 0)  # how high its head is as it breathes; the ends of its mane are where it was a beat ago


def draw(row, act, i, age, coat):
    Lion.burns = i / FRAMES[act], {'walk': (1,), 'sit': (.9,), 'sleep': (.5,), 'fallen': (.3,), 'windup': (.8, .7), 'attack': (1.3, 1.1, 1), 'roar': (.7, 1.35, 1.5, 1.1), 'joy': (1.15,)}.get(act, (1,) * 9)[i if act in ('windup', 'attack', 'roar') else 0]
    k = AGES[age]
    z, (hx, hy), (sx, sy), (nx, ny), at = k['z'], k['hip'], k['sho'], k['head'], near(k)
    big, tail = age > 1, k['tail']

    def swung(dx, dy=0.):
        return [(x + dx * (j / 3) ** 1.4, y + dy * (j / 3) ** 1.4, r) for j, (x, y, r) in enumerate(tail)]

    if act == 'walk':
        d = STRIDES[age]
        if not age:  # it bounds after them, all paws
            hind, fore = bound(i, d), bound(i + 3, d)
            up, tip = (0, .8, 1.8, .6, 0, 1.2)[i], (.4, 1.2, .6, -.6, -1, -.2)[i]
            feet = (at[0][0] + fore[0], fore[1]), (at[1][0] + fore[0], fore[1]), (at[2][0] + hind[0], hind[1]), (at[3][0] + hind[0], hind[1])
            return stand(age, row, coat, hip=(hx, hy + (up - tip) * .7), sho=(sx, sy + (up + tip) * .7), head=(nx + .4, ny + up * .6 + tip * .8), feet=feet, tail=swung(-.6, 1 - up))
        high = (0, 2.8, 2.4, 2.8, 3.2)[age]
        a, b, e, f = trot(i, d, high), trot(i + 3, d, high), trot(i + 3, d, high * .8), trot(i, d, high * .8)
        feet = [(x + dx, y) for (x, _), (dx, y) in zip(((sx + .8 * z, 0), (sx + 1.8 * z, 0), (hx - .8 * z, 0), (hx + .4 * z, 0)), (a, b, e, f))]
        bob, was = (0, 1, 0, 0, 1, 0)[i], (0, 0, 1, 0, 0, 1)[i]
        return stand(age, row, coat, hip=(hx, hy + (.6, 0, .3, .6, 0, .3)[i] * z ** .5), sho=(sx, sy + bob * .7), head=(nx + .6 * z, ny + bob - (1 if big else .4)), feet=feet,
                     tail=swung((1, 2.2, 1, -1, -2.2, -1)[i] * z ** .5, (0, 1, 2, 2, 1, 0)[i]), drift=(-1.6 * big, was - bob), blade=(.8, 1.4, .6, 0, 0, .2)[i] * z ** .5)
    if act == 'sit':
        if not big:
            return seated(age, row, coat, i)
        return couched(age, row, coat, (-1.4 * z, -4.4 * z + HANG[i]), HANG[i] * .5, tail=((0, 1, 1.6, .6)[i] * z, (0, 1.6, 2.8, 1)[i] * z), drift=(0, HANG[i - 1] - HANG[i]), reach=3.4)
    if act == 'sleep':
        if not big:
            return curled(age, row, coat, i)
        low = len(lines(FACES[age]['calm'][0])) - FACES[age]['calm'][1][1] - 1
        return couched(age, row, coat, (1.4 * z, low - ny), i * .8, shut=True, drift=(-1.4 * z, i * .8))
    if act == 'fallen':
        low = len(lines(FACES[age]['calm'][0])) - FACES[age]['calm'][1][1] - 1
        return couched(age, row, coat, (2.6 * z, low - ny), 0., shut=True, drift=(-2 * z, 0), reach=2.)
    if act == 'windup':  # down before, up behind, and the whole of it about to go
        w = (-.6, .6)[i] * z
        feet = (sx + 2.6 * z, 0), (sx + 5.4 * z, 0), (hx - 1.6 * z + w * .3, 0), (hx + 2 * z + w * .3, 0)
        return stand(age, row, coat, hip=(hx - .6 * z + w, hy * .9 + .6 * z), sho=(sx - .6 * z, sy * .72), head=(nx - .6 * z, ny - (3.4 - .5 * i) * z), feet=feet, tail=swung(-w * 2, (3 + 2 * i) * z), face='roar' if i and big else 'calm', drift=(.8 * z, 1.4 * z), blade=1.4 * z)
    if act == 'attack':
        if i == 0:  # all its weight behind two paws
            feet = (sx + 7.4 * z, sy - 5.4 * z), (sx + 9 * z, sy - 2.4 * z), (hx - 5 * z, 1.4 * z), (hx - 2.6 * z, 2.4 * z)
            return stand(age, row, coat, hip=(hx, hy - 1.2 * z), sho=(sx + 1.4 * z, sy + 1.8 * z), head=(nx + 1.4 * z, ny + 1.6 * z), feet=feet, tail=swung(-2 * z, 4 * z), face='roar', drift=(-3.4 * z, 1.6 * z), up=(3, 3, 3.4, 3.8, 4)[age], arch=.6 * z)
        if i == 1:
            feet = (sx + 5.4 * z, 0), (sx + 7.6 * z, .4), (hx + .4 * z, 1.8 * z), (hx + 2.8 * z, 2.6 * z)
            return stand(age, row, coat, hip=(hx + 1.4 * z, hy + 1.6 * z), sho=(sx + 1.4 * z, sy * .76), head=(nx + 1.4 * z, ny - 4.4 * z), feet=feet, tail=swung(0, 5 * z), face='roar', drift=(1.4 * z, 3 * z), arch=.8 * z, blade=1. * z)
        feet = (sx + 1.8 * z, 0), (sx + 4.4 * z, 0), (hx + .6 * z, 0), (hx + 3.6 * z, 0)
        return stand(age, row, coat, hip=(hx + .6 * z, hy * .97), sho=(sx + .4 * z, sy * .93), head=(nx + .4 * z, ny - 1.8 * z), feet=feet, tail=swung(0, 2 * z), drift=(1. * z, -1.6 * z), arch=.8 * z)
    if act == 'roar':  # a breath in, and all of it out
        back, up, face, drift, puff = ((-1.6, -.6, 'calm', (.6, 1), .8), (1.2, 1.6, 'roar', (-2.4, .6), 0), (1.4, 1.8, 'roar', (-3.4, 1.8), 0), (.4, .6, 'calm', (-1, 1), 0))[i]
        feet = (sx + 1.2 * z, 0), (sx + 4.4 * z, 0), (hx - 2.4 * z, 0), (hx + 1.2 * z, 0)
        return stand(age, row, coat, hip=(hx, hy - .4 * z), sho=(sx + back * .3 * z, sy + puff * z), head=(nx + back * z, ny + up * z), feet=feet, tail=swung(-1.4 * z, (0, 3, 4, 1)[i] * z), face=face, shut=not age or i == 0, drift=(drift[0] * z, drift[1] * z))
    if act == 'joy':
        if not big:  # down before, up behind; then off the ground altogether
            up = (0, 3 + age, 2, 0)[i]
            feet = (((sx + 3 * z, 0), (sx + 5.4 * z, 0), at[2], at[3]), ((sx + 3.4 * z, 3.4 * z), (sx + 5.4 * z, 4.6 * z), (hx - 3 * z, 0), (hx - .6 * z, .6)),
                    ((sx + 4 * z, 1), (sx + 6 * z, 1.6), (hx - 2 * z, 1.2), (hx + .6 * z, 1.8)), at)[i]
            return stand(age, row, coat, hip=(hx, hy + (.8, -.6, .6, 0)[i] * z), sho=(sx + (.6, -.4, .4, 0)[i] * z, sy + (-2.4, 1.8, .4, 0)[i] * z), head=(nx + (.8, -.4, .6, 0)[i] * z, ny + (-3, 2.4, .8, 0)[i] * z), feet=feet,
                         tail=swung((1.6, -1.6, 1.6, 0)[i], 3 * z), face='roar' if i == 1 else 'calm', up=up)
        push, side = (.4, 1., .4, .6)[i], (0, 3, -3.4, 0)[i]  # its head up under a hand, its eyes shut; then it shakes itself, and the mane takes its time
        return stand(age, row, coat, sho=(sx, sy + push * .6 * z), head=(nx + (side > 0) - (side < 0), ny + (1.6, 1, 1, .4)[i] * z), tail=swung((1, -1, 1, 0)[i] * z, 2 * z), shut=i < 3, drift=(side * z * .8, abs(side) * .8 * z), arch=.4 * z)
    return stand(age, row, coat, sho=(sx, sy + HANG[i] * .5), head=(nx, ny + HANG[i] * (1 if age else .6)), tail=swung((0, 1, 0, -1)[i] * z, (0, .6, 0, .6)[i]), drift=(0, HANG[i - 1] - HANG[i]))


if __name__ == '__main__':
    import sys
    from pets import ACTS
    ages = [int(a) for a in sys.argv[2:]] or range(5)
    frames = [(act, i) for act, n, _, _ in ACTS + MORE for i in range(n)]
    sheets = []
    for age in ages:
        n = CELLS[age]
        wide = 1500 // (3 * n)
        for coat in COATS if len(ages) > 1 else COATS[:1]:
            sheet = Image.new('RGBA', (wide * n, -(-len(frames) // wide) * 2 * n), (98, 163, 74, 255))
            for j, (act, i) in enumerate(frames):
                for row in (0, 1):
                    sheet.alpha_composite(draw(row, act, i, age, coat).image(), (j % wide * n, (j // wide * 2 + row) * n))
            sheets.append(sheet)
    out = Image.new('RGB', (max(s.width for s in sheets), sum(s.height for s in sheets)))
    y = 0
    for s in sheets:
        out.paste(s.convert('RGB'), (0, y))
        y += s.height
    big(out, 3).save(sys.argv[1])
