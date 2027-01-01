"""The cat beside the hero, in five ages: a kitten, a young cat all legs, a prowler whose tail ends in smoke and whose eyes stay lit when it shuts them, one
that is half smoke behind and hardly treads the ground, and the night itself in its coat's colour, its edges going off in smoke. Drawn with the forms of
beasts.py on bones of its own: where the shoulders, the hips, the feet and the tail are is a pose, its faces are placed by hand.

It is painted once, in three matters (hide, bars, pale fur), and each coat says what these are. `python pet_cat.py OUT.png [age ...]`: every frame, large."""
from beasts import Stage, bound, shrink, trot
from kit import *

CELLS = (32, 48, 48, 72, 96)
STRIDES = (4.75, 5, 4.75, 5.5, 7)  # none under 4.75: at the hero's own pace its feet would slide (Gait.MAX_FPS)
COATS = ('grey', 'ginger', 'black')
FLOOR = {32: 27, 48: 39, 72: 61, 96: 83}
BODY = {3: (27, 30), 4: (38, 49)}  # what of it is no smoke, and a little of that (pets.py)

HIDE, BAR, PALE, SMOKE = 'ash', 'pelt', 'plaster', 'mist'  # what stands for the three, and for what it goes off in, while one draws: six tones each
FUR = {
    'grey': {HIDE: [('ash', t) for t in range(6)], BAR: [('ash', 0), ('ash', 0), ('ash', 0), ('ash', 1), ('ash', 1), ('ash', 2)], PALE: [('ash', 1), ('ash', 2), ('ash', 3), ('ash', 4), ('ash', 5), ('ash', 5)],
             SMOKE: [('midnight', 0), ('slate', 1), ('slate', 2), ('slate', 3), ('slate', 4), ('silver', 4)],
             'eye': (C('leaf', 5), C('leaf', 5)), 'lamp': (C('leaf', 6), C('leaf', 6)), 'line': (C('leaf', 4), C('leaf', 4)), 'nose': C('madder', 2), 'ear': C('copper', 2), 'tip': BAR},
    'ginger': {HIDE: [('rust', 1), ('rust', 2), ('rust', 3), ('tile', 4), ('tile', 5), ('tile', 6)], BAR: [('rust', 0), ('rust', 1), ('rust', 2), ('hair', 1), ('rust', 3), ('tile', 4)], PALE: [('rust', 3), ('ivory', 1), ('ivory', 2), ('ivory', 3), ('ivory', 4), ('ivory', 4)],
               SMOKE: [('wine', 0), ('wine', 1), ('madder', 2), ('copper', 3), ('copper', 4), ('copper', 5)],
               'eye': (C('flame', 3), C('flame', 3)), 'lamp': (C('flame', 4), C('flame', 4)), 'line': (C('flame', 2), C('flame', 2)), 'nose': C('madder', 2), 'ear': C('madder', 3), 'tip': PALE},
    'black': {HIDE: [('jet', 0), ('jet', 0), ('jet', 1), ('jet', 2), ('jet', 3), ('iron', 3)], BAR: [('jet', 0), ('jet', 0), ('jet', 1), ('jet', 1), ('jet', 2), ('jet', 3)], PALE: [('jet', 0), ('jet', 1), ('jet', 2), ('jet', 3), ('jet', 3), ('jet', 4)],
              SMOKE: [('gloom', 0), ('gloom', 1), ('gloom', 2), ('gloom', 3), ('gloom', 4), ('lilac', 3)],
              'eye': (C('gilt', 3), C('flame', 3)), 'lamp': (C('gilt', 4), C('flame', 4)), 'line': (C('gilt', 2), C('gilt', 2)), 'nose': C('jet', 0), 'ear': C('chest', 1), 'tip': HIDE},
}
NIGHT = {  # the last of them is its own coat by night
    'grey': {HIDE: [('jet', 0), ('slate', 0), ('slate', 0), ('slate', 1), ('slate', 2), ('slate', 3)], BAR: [('jet', 0), ('jet', 0), ('slate', 0), ('slate', 0), ('slate', 1), ('slate', 2)], PALE: [('slate', 0), ('slate', 1), ('slate', 2), ('slate', 3), ('slate', 4), ('silver', 4)], 'nose': C('jet', 0), 'ear': C('chest', 2)},
    'ginger': {HIDE: [('oxblood', 0), ('oxblood', 0), ('oxblood', 1), ('oxblood', 2), ('oxblood', 3), ('oxblood', 4)], BAR: [('oxblood', 0), ('oxblood', 0), ('oxblood', 0), ('oxblood', 1), ('oxblood', 2), ('oxblood', 3)], PALE: [('oxblood', 1), ('oxblood', 2), ('oxblood', 3), ('copper', 3), ('copper', 4), ('copper', 5)], 'nose': C('wine', 0), 'ear': C('madder', 2)},
    'black': {HIDE: [('jet', 0), ('jet', 0), ('jet', 0), ('jet', 1), ('gloom', 1), ('gloom', 2)], BAR: [('jet', 0), ('jet', 0), ('jet', 0), ('jet', 0), ('jet', 1), ('gloom', 1)], PALE: [('jet', 0), ('jet', 1), ('gloom', 1), ('gloom', 2), ('gloom', 3), ('gloom', 4)], 'nose': C('jet', 0), 'ear': C('chest', 1)},
}

# Its faces, going right, and where the neck enters. A letter: 0-5 the hide, a-f the bars, u-z the pale fur (dark to light), e the brow over an
# eye, i the eye, q what is dark beside it, k the black of a mouth; and the last one's eyes, I the lamp and l its lowest line.
HEADS = (
    {'calm': ('''
.3....2..
.43..32..
.4p433p2.
44d3d3322
4433e33e2
4433i33i2
.44vynx2.
..3xyyw..''', (3, 5)),
     'hiss': ('''
.........
33....22.
.43333322
44d3d3322
44e333e32
443i33i32
.44ynkx2.
..3yrkw..''', (3, 5)),
     'back': ('''
.3....2..
.33..22..
.33d3d2..
3333d3222
3333d3222
333333222
.3333222.
..33222..''', (3, 5))},
    {'calm': ('''
..3....2..
..43..32..
..4p33p2..
.44d3d322.
.443d3322.
.4ee33ee2.
.4iq33iq2.
.443yny22.
...xyyw...''', (4, 6)),
     'hiss': ('''
..........
..........
33......22
.4433332..
.44d3d322.
44qe33eq2.
.43i33i32.
.44ykkky2.
..4yrrky..
...xyyw...''', (4, 7)),
     'back': ('''
..3....2..
..33..22..
..33d3d2..
.3333d322.
.3333d322.
.33333222.
.33333222.
.3333322..
...3322...''', (4, 6))},
    {'calm': ('''
.4.......2..
.4.4....32..
.443p..3p2..
..44p33dp2..
.44d3dd3d22.
443d3dd3d322
4e33333333e2
43ee3333ee22
.44iq33qi32.
.444yy4y322.
..44ynnyx2..
...4xvvyxw..
....xxxw....''', (4, 7)),
     'hiss': ('''
............
4..........2
44........22
.443....322.
..443dd3322.
.43d3dd3d32.
4e3333333e22
44ee3333ee32
.44iq33qi32.
.443ynny322.
..4ykkkkky2.
..4yktrrtky.
...ytrRrty..
....xyyyx...''', (4, 8)),
     'back': ('''
.3.......2..
.3.3....22..
.343...242..
..33d3d3d22.
.333d3d3d222
3333d3d3d222
333333d33222
333333d33222
.3333333222.
..33333222..
...333222...''', (4, 7))},
    {'calm': ('''
.3...........2.
.34.........32.
.344.......322.
.4p44.....33p2.
.4pp44333322p2.
..4434d3d33222.
.443d3d3d3d322.
4433d33d33d3322
444433333333322
443eee333eee322
444iiq333qii322
.44434444433322
.5443344433332.
..544ynnnyy32..
..5yyyyqyyyx2..
...5yyvyvyyx...
....5xyyyxw....
.....xxxww.....''', (5, 11)),
     'hiss': ('''
...............
44...........22
.443.......322.
..44333333322..
.443d3d3d3d322.
4433d33d33d3322
443e3333333e322
4443ee333ee3322
443iiq333qii322
.44333444333322
.54433nnn33322.
.54ykkkkkkky32.
..5yktkkktky2..
..5yktrrrtky...
...5ytrRrty....
....5xyyyx.....''', (5, 9)),
     'back': ('''
.2...........2.
.24.........42.
.244.......442.
.2442.....2442.
.24233d3d32242.
..33d33d33d222.
.333d33d33d3222
3333d33d33d3222
3333d33d33d3222
3333333d3333222
333333333333222
.3333333333222.
.3333333333222.
..33333333222..
...333333222...''', (5, 11))},
    {'calm': ('''
.5...............2.
.54.............32.
.544...........332.
.54p4.........3p32.
..4pp4.......4pp2..
..4pp44333334pp32..
..444433333333322..
.44433333333333222.
.44433333333333322.
444eee33333333ee22.
44iIIie3333eiIIi22.
444iIIiq33qiIIi2...
.444lllq33qlll32...
.44444q3333q3322...
.5444333444333322..
..5543xynnnyx332...
..w5wyyyyqyyyxw2...
...w5yyvyqyvyw.....
....w5xyyyyxw......''', (8, 13)),
     'lids': ('''
.5...............2.
.54.............32.
.544...........332.
.54p4.........3p32.
..4pp4.......4pp2..
..4pp44333334pp32..
..444433333333322..
.44433333333333222.
.44433333333333322.
444433333333333222.
44eeeee3333eeeee22.
444iIIiq33qiIIi2...
.444lllq33qlll32...
.44444q3333q3322...
.5444333444333322..
..5543xynnnyx332...
..w5wyyyyqyyyxw2...
...w5yyvyqyvyw.....
....w5xyyyyxw......''', (8, 13)),
     'hiss': ('''
...................
...................
5.................2
544.............332
.54444.......33322.
..5444333333333322.
..444333333333332..
.4443333333333322..
.4443333333333322..
444e33333333333e2..
44iIeee33333eeIi2..
444iIIiq333qiIIi2..
.444llll343llll32..
.4444qqq343qqq322..
.5444334nnn433332..
..554ykkkkkkkyy32..
..w5ykttkkkttky2...
...w5ykkrrrkkyw....
....5yktrRrtky.....
.....wykkkkkw......
''', (8, 13)),
     'back': ('''
.3...............2.
.34.............32.
.344...........332.
.3443.........3432.
..3443.......4432..
..34443333333443...
..333333333333322..
.3333333333333322..
.3333333333333322..
33333333333333322..
333333333333333222.
333333333333333222.
333333333333333222.
.3333333333333222..
.3333333333333222..
..33333333333222...
..w333333333222w...
...w3333333222w....
....w33332222w.....''', (8, 13))},
)

# How each is built, in pixels: across from the middle, up from the ground.
AGES = (
    dict(z=.6, hip=(-3, 4.2), sho=(1.2, 4.2), head=(3, 6.6), round=(2.3, 2., 2.1), neck=(1.8, 1.8), leg=(.9, .75, .7), thigh=1.5, paw=.4, deep=.6, bars=2,
         tail=((-4.8, 5, 1.2), (-6, 7.8, 1.1), (-6.4, 11.4, .4))),
    dict(z=.8, hip=(-5.2, 9.8), sho=(2.8, 9.8), head=(6, 13.8), round=(2.2, 1.7, 2.2), neck=(1.8, 1.6), leg=(1.1, .8, .75), thigh=1.8, paw=.8, deep=1, bars=3,
         tail=((-7, 10.8, 1), (-9.6, 12.6, .9), (-10.8, 16, .9), (-9.4, 19.4, .9), (-10.4, 23, .8))),
    dict(z=1., hip=(-8.4, 10), sho=(4, 8.8), head=(10, 10.6), round=(3., 2.4, 3.), neck=(2.6, 2.2), leg=(1.5, 1.1, .95), thigh=2.6, paw=1.2, deep=1.5, bars=5,
         tail=((-11, 10.4, 1.3), (-14.2, 10.4, 1.3), (-16.4, 13.4, 1.3))),
    dict(z=1.4, hip=(-10.6, 13), sho=(5.4, 13.2), head=(12.6, 17), round=(4.4, 4., 5.1), neck=(5.2, 5.), leg=(2.4, 1.9, 1.6), thigh=3.8, paw=2, deep=2, bars=6,
         tail=((-13, 15, 2), (-15.8, 14.8, 2), (-18, 15.6, 2))),
    dict(z=1.9, hip=(-11.6, 21.4), sho=(11.6, 23), head=(21.4, 32.6), round=(6.3, 5.4, 7.8), neck=(7.4, 5.8), leg=(3.2, 2.4, 2), thigh=5.8, paw=2.8, deep=2.6, bars=5,
         tail=((-16.4, 24, 2.6), (-22, 22, 2.4), (-27, 20, 2.4))),
)

# The smoke it goes off in, from where its tail sets out: each tongue's way there (in radians, pi straight behind), its length, its thickness, how it
# bends and how its end curls, where in the wave it is, and its tones from the light to the dark; the farthest first.
PLUME = {
    2: ((3.5, 13, 1.7, -.6, -1.8, .5, (2, 2, 1, 0)), (3.2, 17, 1.9, -1.2, -3.2, 0, (4, 3, 2, 1))),
    3: ((3.3, 26, 2.8, -.9, -2.4, .5, (2, 1, 1, 0)), (3.1, 30, 3.4, -1.1, -1.2, 0, (3, 2, 1, 0)), (3., 21, 2.6, -.8, 1.1, .25, (3, 2, 2, 1)), (3.05, 28, 2.4, -1.5, -3.2, .7, (4, 3, 2, 1))),
    4: ((3.3, 42, 3.4, -1.1, -2.4, .5, (2, 1, 1, 0)), (2.75, 36, 3.2, -1.1, .9, .15, (2, 1, 1, 0)), (3.05, 52, 4.6, -1.5, -1.2, 0, (3, 2, 1, 0)), (2.85, 32, 3.4, -1.1, 1., .25, (3, 2, 2, 1)), (3., 46, 2.8, -1.9, -3.2, .7, (4, 3, 2, 1))),
}
# And the last one's edges, each from a place of it: across and up from its hip (0), its shoulder (1) or its head (2), in that one's own thickness.
MANTLE = ((2, -.9, .9, 2.95, 30, 3.6, -.45, -1.7, .2, (2, 1, 1, 0)), (1, .1, .72, 2.95, 30, 3.8, -.45, -1.9, .6, (2, 1, 1, 0)), (2, -1.1, .3, 2.9, 26, 3.2, -.35, 1.3, .9, (3, 2, 1, 0)),
          (1, -1.3, .66, 2.95, 24, 3, -.5, -2.2, .1, (3, 2, 1, 0)), (0, -.6, -.3, 3.35, 17, 3, -1., -1.6, .3, (2, 1, 1, 0)), (1, -.6, -.75, 3.5, 15, 2.4, -.7, -1.4, .7, (2, 1, 1, 0)))
# How it lies on the air: how much of its bend is left, how long it is, how wide its wave.
AIR = {'idle': (1, 1, .22), 'sit': (1, .9, .22), 'sleep': (.75, .6, .18), 'walk': (.45, .7, .4), 'windup': (.7, .7, .5), 'attack': (.12, .75, .25), 'fallen': (.5, .45, .1), 'joy': (1.1, 1, .4)}


def curve(pts, per=5):
    """A smooth way through (x, y, thickness)."""
    p, out = np.array([pts[0], *pts, pts[-1]], float), []
    for a, b, c, d in zip(p, p[1:], p[2:], p[3:]):
        out += [tuple(b + .5 * k * (c - a + k * (2 * a - 5 * b + 4 * c - d + k * (3 * (b - c) + d - a)))) for k in np.arange(per) / per]
    return out + [tuple(p[-1])]


def coated(coat, age):
    return dict(FUR[coat], **(NIGHT[coat] if age == 4 else {}))


def letters(coat, age, shut):
    f, k = coated(coat, age), {}
    for marks, matter in (('012345', HIDE), ('abcdef', BAR), ('uvwxyz', PALE)):
        k.update({m: C(matter, t) for t, m in enumerate(marks)})
    k.update({'k': INK, 'q': C('jet', 0), 'e': C('jet', 0), 'i': f['eye'], 'n': f['nose'], 'p': f['ear'], 'r': C('wine', 2), 'R': C('wine', 1), 't': C('ivory', 4), 'I': f['lamp'], 'l': f['eye']})
    if shut:
        line = f['line'] if age > 1 else C('jet', 0)  # from the prowler on, a line of them stays lit
        k.update(e=C(HIDE, 3), i=line)
        if age == 4:
            k.update(i=C(HIDE, 3), I=C(HIDE, 3), q=C(HIDE, 2), l=line)
    return k


def reach(m, room):
    """All of `room` that `m` can be walked to from."""
    while True:
        more = (m | grow(m)) & room
        if (more == m).all():
            return m
        m = more


class Cat:
    """One frame of one age: a stage, its build, and the way it goes."""
    act, beat = 'idle', 0.  # what is being drawn, and how far through its strip (`draw`)

    def __init__(self, age, row, coat, up=0.):
        self.k, self.row, self.coat, self.up = AGES[age], row, coat, up
        self.heads, self.age = HEADS[age], age
        self.s = Stage(CELLS[age], FLOOR[CELLS[age]])

    def X(self, x):
        return self.s.mid + x

    def Y(self, y):
        return self.s.floor - y - self.up

    def path(self, *pts):
        return self.s.limb(*[(self.X(x), self.Y(y), r) for x, y, r in pts])

    def form(self, m, tones=(4, 3, 2, 1), cuts=(.18, .58, .86), before=1, matter=HIDE):
        self.s.form(m, matter, tones, cuts, before)
        return m

    def barred(self, m):
        """The hide's bars: the same light, another matter."""
        c = self.s.c
        m = m & (c.c // 8 == RAMP[HIDE])
        c.c = np.where(m, c.c - C(HIDE, 0) + C(BAR, 0), c.c)
        self.s.hand |= m

    def pale(self, m):
        c = self.s.c
        m = m & (c.c // 8 == RAMP[HIDE])
        c.c = np.where(m, c.c - C(HIDE, 0) + C(PALE, 0), c.c)

    def leg(self, front, joint, foot, far):
        (jx, jy), (fx, fy), (a, b, e), z = joint, foot, self.k['leg'], self.k['z']
        low = 1 if far else 0
        if front:
            elbow = (jx + (fx - jx) * .42 - .9 * z, jy + (fy - jy) * .46)
            wrist = (fx + (.1 + .35 * fy) * z, fy + (elbow[1] - fy) * .4) if not self.up else ((elbow[0] + fx) / 2, (elbow[1] + fy) / 2)  # it folds as it goes forward; in a leap it is straight
            m = self.path((jx, jy, a * 1.15), (*elbow, a), (*wrist, b), (fx, fy + e, e))
        else:
            knee = (jx + (fx - jx) * .4 + 1.5 * z, jy + (fy - jy) * .46)
            hock = (fx - (1.9 - .1 * fy) * z, fy + (jy - fy) * .34)
            m = self.path((jx, jy, self.k['thigh']), (*knee, a * 1.1), (*hock, b), (fx, fy + e, e))
        flat = (self.s.y <= self.Y(fy) + .3) | (self.up > 0)
        self.form(m & flat, [t - low for t in (3, 3, 2, 1)], (.12, .56, .86))
        if not front and self.age > 2:  # behind, it hardly touches the ground: from the hock down it is smoke
            c, high = self.s.c, self.Y(fy + (jy - fy) * .34) + (self.s.x.astype(int) % 3 - 1) * z * .5
            c.c = np.where(m & (self.s.y > high) & (c.c // 8 == RAMP[HIDE]), c.c - C(HIDE, 0) + C(SMOKE, 0), c.c)
            for one in ((3.3, 9 * z, 1.1 * z, -.5, -1., .1, (3, 2, 2, 1)), (2.95, 6 * z, .9 * z, -.7, -1.6, .6, (4, 3, 2, 1))):
                self.smoke(fx + .5 * z, fy + e, *one[:-1], [max(0, t - low) for t in one[-1]], 0)
            return m, np.zeros_like(m)
        r = max(e, .9) + .2 * (self.up > 0)
        paw = self.path((fx, fy + r * .5, r), (fx + self.k['paw'], fy + r * .5, r)) & flat
        self.form(paw, [t - low for t in (4, 3, 2, 2)], (.2, .66, 1), 0)
        return m, paw

    def wisp(self, x, y, way, long, r, bend=0., curl=0., lag=0., wave=.4):
        """A tongue of smoke: thin, full, then thinner to nothing, a wave running down it once a strip. It never goes under the ground, and is
        drawn in whole where its cell ends."""
        t = np.linspace(0, 1, max(8, int(long * 1.2)) + 1)
        turn = way + bend * t + curl * t ** 3 + wave * t * np.sin(2 * np.pi * (1.1 * t - self.beat + lag))
        xs, ys = (at + np.concatenate([[0], np.cumsum(run(turn))[:-1]]) * long / (len(t) - 1) for at, run in ((x, np.cos), (y, np.sin)))
        thick = np.maximum(.55, r * np.sin(np.pi * (.35 + .65 * t)) ** .8)
        edge = self.s.mid - 1.6
        x = max(-edge + 6, x)
        far = max(1, (x - (xs - thick).min()) / (x + edge), ((xs + thick).max() - x) / (edge - x))
        return self.path(*zip(x + (xs - x) / far, np.maximum(thick * .6, ys), thick))

    def smoke(self, x, y, way, far, r, bend, curl, lag, tones, before=1, after=np.pi):
        """One of them as the air has it now, going on the way of what it leaves (`after`)."""
        rise, long, wave = AIR[self.act]
        self.form(self.wisp(x, y, after + (way - np.pi) * rise, far * long, r, bend * rise, curl * rise, lag, wave), tones, (.22, .5, .8), before, SMOKE)

    def plume(self, x, y, after=np.pi):
        """What its tail has become."""
        for one in PLUME[self.age]:
            self.smoke(x, y, *one, after=after)

    def mantle(self, hip, sho, head):
        """The last one has no edge behind: it goes off in smoke."""
        rh, _, rc = self.k['round']
        back = np.arctan2(hip[1] - sho[1], hip[0] - sho[0]) % (2 * np.pi)  # it lies along its back
        for on, dx, dy, *one in MANTLE if self.age == 4 else ():
            (x, y), r = ((hip, rh), (sho, rc), (head, self.k['neck'][1]))[on]
            a = (back - np.pi) * .8
            self.smoke(x + (dx * np.cos(a) - dy * np.sin(a)) * r, y + (dx * np.sin(a) + dy * np.cos(a)) * r, *one, after=np.pi + a)

    def tail(self, pts, tones=(4, 3, 2, 1), round_it=False):
        if round_it and self.age > 1:
            return self.form(self.path(*curve(pts)), tones, (.2, .56, .84), 1, SMOKE)
        if self.age == 4:
            return self.plume(*pts[0][:2])
        if self.age > 1:  # its end comes apart
            pts = pts[:3]
            (x0, y0, _), (x1, y1, _) = pts[1:]
            self.plume(x1, y1, np.arctan2(y1 - y0, x1 - x0) % (2 * np.pi))
        way = curve(pts)
        m = self.form(self.path(*way), tones, (.2, .56, .84))
        ringed = self.k['bars'] > 3 and len(pts) > 3 and tones[0] == 4
        for j in range(4, len(way) - 5, 4) if ringed else ():
            (x0, y0, r), (x1, y1, _) = way[j], way[j + 1]
            along = ((self.s.x - self.X(x0)) * (x1 - x0) - (self.s.y - self.Y(y0)) * (y1 - y0)) / max(.1, np.hypot(x1 - x0, y1 - y0))
            self.barred(m & self.s.blob(self.X(x0), self.Y(y0), r + 1, r + 1) & (np.abs(along) < .6))
        x, y, r = way[-1]
        end = m & self.s.blob(self.X(x), self.Y(y), r + 1.2, r + 1.2)
        if self.age > 1:
            self.s.c.c = np.where(end & (self.s.c.c // 8 == RAMP[HIDE]), self.s.c.c - C(HIDE, 0) + C(SMOKE, 0), self.s.c.c)
            return m
        if FUR[self.coat]['tip'] == BAR and tones[0] == 4:
            self.barred(end)
        elif FUR[self.coat]['tip'] == PALE:
            self.pale(end)
        return m

    def ribbon(self, sho, head):
        """All the last one wears: a red ribbon, a little short by now, and the crown's clasp on it."""
        if self.age < 4:
            return
        (sx, sy), (nx, ny), (a, b) = sho, head, self.k['neck']
        lean = np.arctan2(ny - sy, nx - sx)
        x, y, r = sx + (nx - sx) * .52, sy + (ny - sy) * .52, (a + b) / 2 + .4
        across = lambda t, off: (x + np.cos(lean) * off - np.sin(lean) * t * r, y + np.sin(lean) * off + np.cos(lean) * t * r)
        band = self.path((*across(.95, .2), .9), (*across(0, -.9), .9), (*across(-1, .6), .9)) & self.s.c.a
        self.s.form(band, 'red', (3, 2, 2, 1), (.1, .55, .85), 1)
        self.s.hand |= band
        if not self.row:
            at = across(-.62, .9)
            self.s.map(self.X(at[0]) - 1, self.Y(at[1]) - 1, ('gGg', 'GjG', '.g.'), {'g': C('gilt', 2), 'G': C('gilt', 3), 'j': C('red', 3)})

    def head(self, at, face, shut):
        rows, (ax, ay) = self.heads['back' if self.row else face]
        rows = [r for r in rows.split('\n') if r]
        self.s.map(self.X(at[0]) - ax, self.Y(at[1]) - ay, rows, letters(self.coat, self.age, shut), 1)

    def trunk(self, hip, sho, arch, blade):
        (hx, hy), (sx, sy), (rh, rw, rc), z = hip, sho, self.k['round'], self.k['z']
        m = self.path(*curve([(hx, hy, rh), ((hx + sx) / 2, (hy + sy) / 2 + arch, rw), (sx, sy, rc)]))
        m |= self.path((sx - 1.2 * z, sy + rc * .55 + blade, rc * .55), (sx + .6 * z, sy, rc * .8))
        self.form(m)
        return m

    def stripes(self, m, hip, sho, n):
        """Down its side from the spine and a little back, long and short by turns."""
        (hx, hy), (sx, sy), (rh, _, rc) = hip, sho, self.k['round']
        for i in range(n):
            a = (i + .5) / n
            x, y, r = hx + (sx - hx) * a, hy + (sy - hy) * a, rh + (rc - rh) * a
            deep = r * (1.35 if i % 2 else .95)
            wide = .5 + .1 * max(0, r - 2.4)
            self.barred(m & self.path((round(x) + .3, y + r + .6, wide), (round(x) - .1 * deep, y + r - deep * .5, wide), (round(x) - .3 * deep, y + r - deep, .5)))

    def done(self):
        s, c, f = self.s, self.s.c, coated(self.coat, self.age)
        rim = np.zeros_like(c.a)
        rim[[0, -1]] = rim[:, [0, -1]] = True
        gap = ~c.a & ~reach(rim, ~c.a)
        while gap.any():
            one = np.zeros_like(gap)
            one.flat[gap.argmax()] = True
            one = reach(one, gap)
            if shrink(one).sum() < 4:  # too thin to see through, between tail and thigh: a fold and not a hole
                c.fill(one, HIDE, 0)
            gap &= ~one
        s.c.c = np.where(c.a & ~s.hand & (c.glow < 0), tidy(c.c, c.a & ~s.hand & (c.glow < 0)), c.c)
        if self.coat == 'black' and self.age < 4:  # the light it has is a line along the top of it, a dimmer one down its left: over its bars too, and never a lone fleck
            hide = c.a & np.isin(c.c // 8, (RAMP[HIDE], RAMP[BAR]))
            for way, light in (((1, 0), C(PALE, 5)), ((0, 1), C(HIDE, 5))):
                edge = hide & ~move(c.a, *way)
                c.c = np.where(edge & (sum(move(edge, i, j).astype(int) for i in range(-2, 3) for j in range(-2, 3)) > 3), light, c.c)
        was = c.c.copy()
        smoke = was // 8 == RAMP[SMOKE]
        for matter in (HIDE, BAR, PALE, SMOKE):
            for t in range(6):
                c.c[was == C(matter, t)] = C(*f[matter][t])
        s.hand[:] = True
        if self.age > 2:
            c.glow = np.where(smoke & (was % 8 + ~move(was >= 0, 1, 1) > 3), c.c, c.glow)  # and by night, along what of it looks up
        solid = c.a & ~smoke
        s.done()
        c.c[(c.c == INK) & ~(was >= 0) & ~grow(solid)] = -1  # smoke has no line round it
        return c


def stand(age, row, coat, hip=None, sho=None, head=None, feet=None, tail=None, face='calm', shut=False, arch=0., blade=0., up=0.):
    """On its four legs. `feet`: near fore, far fore, near hind, far hind, each (across, up)."""
    c = Cat(age, row, coat, up)
    k = c.k
    hip, sho, head, tail = hip or k['hip'], sho or k['sho'], head or k['head'], tail or k['tail']
    z, deep, (rh, rw, rc) = k['z'], k['deep'], k['round']
    feet = feet or ((sho[0] + .4 * z, 0), (sho[0] + 2.2 * z, 0), (hip[0] - 1.6 * z, 0), (hip[0] + .6 * z, 0))
    fore, hind = (deep, 0) if row else (0, deep)  # what is farther from us stands higher
    hip, sho, head = (hip[0], hip[1] + hind * .6), (sho[0], sho[1] + fore * .6), (head[0], head[1] + fore * .8)
    side = (-1.2 if row else 1.2) * z
    legs = []
    for i in (1, 0, 3, 2):
        front, far = i < 2, i % 2 == 1
        x, y = feet[i ^ 1 if row else i]
        joint = (sho[0] + .5 * z, sho[1] - rc * .35) if front else (hip[0] - .2 * z, hip[1] - rh * .15)
        lift = (fore if front else hind) + far * (.8 if deep > 1 else .6)
        legs.append((front, far, (joint[0] + far * side, joint[1] + far * .4), (x + far * side * .6, y + lift)))
    tail = [(x, y + hind * .6, r) for x, y, r in tail]

    def haunch():
        m = lay(False, False)
        if k['bars'] > 3:  # and round its thigh
            for up in (.45, -.35, -1.1):
                x, y = hip[0] - rh * .9, hip[1] + rh * up
                c.barred(m & c.path((x - 1, y - .4, .6), (x + rh * (.9 if up else .6), y + .5, .5)))

    def lay(front, far):
        for f, a, joint, foot in legs:
            if (f, a) == (front, far):
                m, paw = c.leg(f, joint, foot, a)
                c.pale(paw)
                return m

    def trunk():
        m = c.trunk(hip, sho, arch, blade)
        c.stripes(m, hip, sho, k['bars'])
        if not row:  # its bib
            c.pale(m & c.s.poly((c.X(sho[0] + rc * .3), c.Y(sho[1] + rc)), (c.X(sho[0] + rc + 1), c.Y(sho[1] + rc)), (c.X(sho[0] + rc + 1), c.Y(sho[1] - rc)), (c.X(sho[0] + rc * .5), c.Y(sho[1] - rc))))

    def neck():
        a, b = k['neck']
        m = c.form(c.path((sho[0] + .4 * z, sho[1] + .6 * z, a), (head[0], head[1] - .4, b)), (3, 3, 2, 1), (.2, .6, .88), 0)
        if not row:
            c.pale(m & (c.s.x > c.X((sho[0] + head[0]) / 2 + .6 * z)))
        c.ribbon(sho, head)

    if row:
        neck(); c.head(head, face, shut); lay(True, True); lay(True, False); lay(False, True); c.mantle(hip, sho, head); trunk(); haunch(); c.tail(tail)
    else:
        c.tail(tail); lay(False, True); lay(True, True); c.mantle(hip, sho, head); trunk(); haunch(); lay(True, False); neck(); c.head(head, face, shut)
    return c.done()


def low(age, row, coat, i, head=None, shut=False, stretch=0.):
    """Down on its belly, its fore paws before it: a great one at rest, and any of them that has had enough."""
    c = Cat(age, row, coat)
    k = c.k
    z, (rh, rw, rc) = k['z'], k['round']
    long = k['sho'][0] - k['hip'][0]
    hip, sho = (k['hip'][0] - .2, rh * .92), (k['hip'][0] + long * 1.02, rc * .95 + i * .5)
    head = head or (sho[0] + rc * .9, rc + 1.2 * z)
    if age > 1:
        tail = ((hip[0] - rh * .6, 2.4, 1.3 * z ** .5), (hip[0] - rh - .6 * z, 1.4, 1.3 * z ** .5), (hip[0] - rh - 2.4 * z, 1.4, 1.2 * z ** .5))
    else:
        tail = ((hip[0] - rh * .8, 2, k['tail'][0][2]), (hip[0] - rh - 3 * z, .8, k['tail'][1][2]), (hip[0] - rh - 7 * z, .6, k['tail'][1][2]), (hip[0] - rh - 9.6 * z, 1.6, k['tail'][-1][2]))
    e = k['leg'][2] + .2

    def arm(far):
        x, y = sho[0] + far * (2 - 1.4 * stretch) * z, far * .9 * z
        m = c.path((x, rc * .7 + y, k['leg'][0] * 1.1), (x + 1.5 * z, e * .7 + y, e), (x + (5 + stretch) * z, e * .5 + y, e)) & (c.s.y <= c.Y(y) + .3)
        c.form(m, (3, 2, 1, 1) if far else (4, 3, 2, 1), (.14, .6, .86))
        c.pale(m & (c.s.x > c.X(x + (3.6 + stretch) * z)))

    def trunk():
        m = c.trunk(hip, sho, .2, 0)
        c.stripes(m, hip, sho, k['bars'])
        if not row:
            c.pale(m & (c.s.x > c.X(sho[0] + rc * .55)))

    def haunch():
        x = hip[0] + rh * .6
        c.pale(c.form(c.path((x, .5, e), (x + rh * 1.5 + k['paw'], .5, e)), (4, 3, 2, 2)))
        m = c.form(c.s.blob(c.X(x), c.Y(rh * .85), rh * 1.12, rh), (4, 3, 2, 1), (.2, .6, .88))
        for up in (.7, 1.3) if 2 < k['bars'] else ():
            c.barred(m & c.path((x - rh * 1.1, rh * up, .5), (x + rh * .1, rh * up + .3, .4)))

    def neck():
        c.form(c.path((sho[0], sho[1] + .5, k['neck'][0]), (head[0], head[1], k['neck'][1])), (3, 3, 2, 1), (.2, .6, .88), 0)
        c.ribbon(sho, head)

    if row:
        neck(); c.head(head, 'calm', shut); arm(1); arm(0); c.mantle(hip, sho, head); trunk(); haunch(); c.tail(tail)
    else:
        c.tail(tail); c.mantle(hip, sho, head); arm(1); trunk(); haunch(); arm(0); neck(); c.head(head, 'calm', shut)
    return c.done()


def sit(age, row, coat, i):
    """Upright on its haunches; the great one lies as a sphinx does."""
    if age == 3:
        k = AGES[3]
        return low(3, row, coat, (0, .5, 1, .5)[i], (k['sho'][0] + 5.4, 15 + (0, .3, .6, .3)[i]))
    c = Cat(age, row, coat)
    k = c.k
    z, (rh, rw, rc) = k['z'], k['round']
    (hx, hy), (sx, sy) = k['hip'], k['sho']
    breath = (0, .3, .5, .3)[i]
    long = np.hypot(sx - hx, sy - hy)
    tall = max(sy, rh + long * .74) + breath
    hip = (-long * .42 - (1 if age else .4), rh * .95)
    wide = min(long * .5, max(long * .42, np.sqrt(max(0, long * long - (tall - hip[1]) ** 2))))
    sho = (hip[0] + wide, max(tall, hip[1] + .84 * np.sqrt(long * long - wide * wide) + breath))
    head = (sho[0] + (k['head'][0] - sx) * .62, sho[1] + (k['head'][1] - sy) + (1.4 if age != 2 else 3.4) * z)
    wave = (0, 1, 1.6, .8)[i]
    t0, t1 = k['tail'][0][2], k['tail'][-1][2]
    x = hip[0] - rh * .7
    if age == 0:
        tail = ((x, 1.6, 1.2), (x - 2, 1.2, 1.1), (x - 4 + wave * .2, 2 + wave, .5))
    elif age == 1:  # never quite still
        tail = ((x, 1.6, t0), (x - 2.6, .8, t0), (x - 5.4, 1.2 + wave * .6, t1), (x - 7 + wave * .5, 3.4 + wave * 1.2, t1))
    else:
        tail = ((x, 2, t0), (x - 2.6, 1.6, t0), (x - 4.6, 2.6, t1))
    e = k['leg'][2]

    def arm(far):
        x = sho[0] + (.9 + far * 1.3) * z
        up = far * .8 * (1 if z > .7 else 0)
        m = c.path((x - .6 * z, sho[1] - rc * .5, k['leg'][0] * 1.1), (x - .3 * z, sho[1] * .45, k['leg'][1]), (x, e * .5 + up, e)) & (c.s.y <= c.Y(up) + .3)
        c.form(m, (3, 2, 1, 1) if far else (4, 3, 2, 1), (.12, .56, .86))
        r = max(e, .9)
        c.pale(c.form(c.path((x, r * .5 + up, r), (x + k['paw'], r * .5 + up, r)) & (c.s.y <= c.Y(up) + .3), (4, 3, 2, 2), (.2, .66, 1), 0))

    def trunk():
        m = c.path(*curve([(hip[0], hip[1], rh), ((hip[0] + sho[0]) / 2 - .9 * z, (hip[1] + sho[1]) / 2 + .2, (rw + rh) / 2), (sho[0], sho[1] - rc * .2, rc * .92)]))
        c.form(m)
        if not row:
            c.pale(m & (c.s.x > c.X(sho[0] + rc * .1 + .3 * z)) & (c.s.y < c.Y(sho[1] * .45)))
        for j in range(k['bars'] - 1):  # its bars go down across its back
            a = (j + .7) / k['bars']
            x, y = hip[0] + (sho[0] - hip[0]) * a, hip[1] + (sho[1] - hip[1]) * a
            c.barred(m & c.path((x - rh * 1.2, y + 1.2 * z, .55), (x - .2 * z, y + (.2 if j % 2 else .6) * z, .4)))

    def haunch():
        x = hip[0] + rh * .55
        c.pale(c.form(c.path((x + .5, .5, e), (x + rh * 1.1 + k['paw'] + .4 * z, .5, e)), (4, 3, 2, 2)))
        m = c.form(c.s.blob(c.X(x), c.Y(rh * .92), rh * 1.12, rh * 1.08), (4, 3, 2, 1), (.2, .6, .88))
        if k['bars'] > 2:
            for up in (.7, 1.3):
                c.barred(m & c.path((x - rh * 1.1, rh * up, .5), (x + rh * .1, rh * up + .3, .4)))

    def neck():
        c.form(c.path((sho[0], sho[1] + .4 * z, k['neck'][0]), (head[0], head[1], k['neck'][1])), (4, 3, 2, 1), (.2, .6, .88), 0)
        c.ribbon(sho, head)

    if row:
        arm(1); arm(0); c.mantle(hip, sho, head); trunk(); neck(); c.head(head, 'calm', False); haunch(); c.tail(tail)
    else:
        c.tail(tail); c.mantle(hip, sho, head); arm(1); trunk(); arm(0); haunch(); neck()
        c.head(head, 'lids' if age == 4 else 'calm', age == 2 and i == 3)
    return c.done()


def curled(age, row, coat, i):
    """Asleep in a ring, its nose in its tail; its side goes up, and down."""
    c = Cat(age, row, coat)
    k = c.k
    z, (rh, rw, rc) = k['z'], k['round']
    long = k['sho'][0] - k['hip'][0]
    w, h = long * .42 + rh * (.7 if age < 4 else .3), rh * (1.7 if age < 4 else 2.15) + 1 + i * .7
    side = c.path(*curve([(-w, rh * .9, rh * .95), (-w * .4, h - rh, rh), (w * .5, h - rh * 1.1, rc * .95), (w, rc * .8, rc * .85)])) | c.path((-w, 1, 1.4 * z), (w, 1, 1.4 * z)) | c.path((-w * .6, rh, rh * .9), (w * .7, rh, rh * .9))
    side &= c.s.y <= c.s.floor
    t = max(.9, k['tail'][0][2])
    ring = ((-w - rh * .8, 2.6 * z, t), (-w * .8, .9 * z, t), (-w * .1, .5, t), (w * .4, .9, t * .9), (w * .62, 2.2 * z ** .5, k['tail'][-1][2]))
    rows, (ax, ay) = c.heads['back' if row else 'calm']
    high = len([r for r in rows.split('\n') if r])

    def body():
        c.form(side, (4, 3, 2, 1), (.16, .56, .84))
        for j in range(k['bars']):
            x = -w * .9 + 1.7 * w * (j + .5) / k['bars']
            top = h - .4 - ((x / (w + rh)) ** 2) * h * .5
            c.barred(side & c.path((x - .3, top, .6), (x - 1.4 * z, top - rh * (.9 if j % 2 else .6), .45)))
        m = c.form(c.s.blob(c.X(-w * .82), c.Y(rh * .8), rh * 1.1, rh * .92), (4, 3, 2, 1), (.2, .6, .88))
        if 2 < k['bars']:
            c.barred(m & c.path((-w * .82 - rh, rh * 1.2, .5), (-w * .82, rh * 1.3, .4)))

    if row:  # its tail goes round on the far side
        c.head((w * .62, h - ay * .1 - .6), 'calm', True)
        c.tail(ring, (3, 2, 2, 1), True)
        c.mantle((-w, rh), (w * .5, h - rc), (w * .7, h - 3))
        body()
    else:
        c.mantle((-w, rh), (w * .5, h - rc), (w * .7, h - 3))
        body()
        c.head((w * .62 + ax - 4, high - 1 - ay + (0 if age < 3 else -.4)), 'calm', True)
        c.tail(ring, (3, 2, 2, 1), True)
    return c.done()


def flow(age, at, wide, lift=0.):
    """Its tail with a wave going down it, `at` in turns."""
    pts = AGES[age]['tail']
    n = len(pts) - 1
    return [(x + wide * (j / n) ** 1.3 * np.sin(2 * np.pi * at - j * .8), y + lift * j / n + .3 * wide * (j / n) * np.cos(2 * np.pi * at - j * .8), r) for j, (x, y, r) in enumerate(pts)]


def draw(row, act, i, age, coat):
    Cat.act, Cat.beat = act, i / {'walk': 6, 'sleep': 2, 'windup': 2, 'attack': 3, 'fallen': 1}.get(act, 4)
    k = AGES[age]
    z, (hx, hy), (sx, sy), (nx, ny) = k['z'], k['hip'], k['sho'], k['head']
    near = ((sx + .4 * z, 0), (sx + 2.2 * z, 0), (hx - 1.6 * z, 0), (hx + .8 * z, 0))
    if act == 'sleep':
        return curled(age, row, coat, i)
    if act == 'sit':
        return sit(age, row, coat, i)
    if act == 'fallen':
        return low(age, row, coat, 0, shut=True, stretch=1.)
    if act == 'idle':
        b = (0, .5, .8, .4)[i]
        feet, look = near, (0, 0)
        if age == 0:  # what is that?
            look = ((0, 0), (.6, .6), (1, .2), (.2, 0))[i]
        elif age == 1:  # never quite still
            look = ((0, 0), (0, .5), (.4, .5), (0, 0))[i]
            feet = ((near[0][0] + (0, .8, 1.4, .4)[i], (0, 1.6, 2.4, 1)[i]), *near[1:])
        return stand(age, row, coat, sho=(sx, sy + b * .6), head=(nx + look[0], ny + look[1] + (b * .7 if age > 1 else 0)), feet=feet, tail=flow(age, i / 4, (.7, 1.6, 1.1, 1.4, .5)[age]), blade=(.6 if age == 2 else 0))
    if act == 'walk':
        d = STRIDES[age]
        if age == 0:
            hind, fore = bound(i, d), bound(i + 3, d)
            up, tip = (0, .8, 1.8, .6, 0, 1.2)[i], (.4, 1.2, .6, -.6, -1, -.2)[i]
            feet = ((sx + .4 + fore[0], fore[1]), (sx + 1.4 + fore[0], fore[1]), (hx - .8 + hind[0], hind[1]), (hx + .4 + hind[0], hind[1]))
            return stand(age, row, coat, hip=(hx, hy + up * .7 - tip * .7), sho=(sx + abs(tip) * .3, sy + up * .7 + tip * .7), head=(nx + .4 + abs(tip) * .3, ny + up * .6 + tip * .8), feet=feet, tail=flow(0, i / 6, .8, -.4 * up))
        high = (0, 3, 2.6, 3.6, 4.4)[age]
        a, b, e, f = trot(i, d, high), trot(i + 3, d, high), trot(i + 3, d, high * .8), trot(i, d, high * .8)
        bob = (0, .9, .5, 0, .9, .5)[i] * z ** .5
        blade = (.9, 1.3, .7, 0, 0, .2)[i] * (1.2 if age == 2 else .7)
        feet = ((sx + .8 * z + a[0], a[1]), (sx + 1.6 * z + b[0], b[1]), (hx - .6 * z + e[0], e[1]), (hx + .4 * z + f[0], f[1]))
        hip, sho = (hx, hy + (.5, 0, .4, .5, 0, .4)[i] * z ** .5), (sx, sy + bob * .7)
        return stand(age, row, coat, hip=hip, sho=sho, head=(nx + .4 * z, ny + bob * .5 - (0, .4, .6, .8, .4)[age]), feet=feet, tail=flow(age, i / 6, (0, 1.4, 1.2, 1.6, .6)[age]), arch=(.5, 0, -.3, .5, 0, -.3)[i] * z, blade=blade)
    if act == 'windup':  # down before, up behind, and that wriggle
        w = (-.6, .6)[i] * z
        tail = [(x, y + 1.2 * z, r) for x, y, r in flow(age, i / 2 + .1, 1.4 * z)]
        feet = ((sx + 3.4 * z, 0), (sx + 4.6 * z, 0), (hx - 1.2 * z + w * .3, 0), (hx + 1.6 * z + w * .3, 0))
        return stand(age, row, coat, hip=(hx - .4 * z + w, hy * .8 + .8 * z), sho=(sx - .4 * z, sy * .5 + .4), head=(nx - .2 * z, sy * .5 + 1.4 * z + (0, .4)[i]), feet=feet, tail=tail, face='hiss' if age else 'calm', arch=.6 * z, blade=1.2 * z)
    if act == 'attack':
        t = k['tail']
        if i == 0:  # all of it one line, its paws out before it
            up = (3, 4, 4, 5, 6)[age]
            far = min(7 * z, 10.8)
            feet = ((sx + far - 1.4, sy - 4.4 * z), (sx + far + .6, sy - 1.4 * z), (hx - 6 * z, 1.2 * z), (hx - 4.4 * z, 2.2 * z))
            tail = [(t[0][0] - j * 2.6 * z, t[0][1] - .4 * z * j + .5 * z * j * j * .4, t[min(j, len(t) - 1)][2]) for j in range(len(t))]
            return stand(age, row, coat, hip=(hx - .8 * z, hy - .4 * z), sho=(sx + 1.2 * z, sy + 1.4 * z), head=(nx + 1.2 * z, ny + (1.2 if age != 2 else 2.4) * z), feet=feet, tail=tail, face='hiss', up=up, arch=.6 * z)
        if i == 1:  # and down on it with all its weight
            feet = ((sx + 4.6 * z, 0), (sx + 5.8 * z, .4), (hx + .6 * z, 2.2 * z), (hx + 2.4 * z, 3 * z))
            tail = [(x, y + (2.4 * z if j else 1), r) for j, (x, y, r) in enumerate(t)]
            return stand(age, row, coat, hip=(hx + 1.4 * z, hy + 1.6 * z), sho=(sx + 1.2 * z, sy * .62 + .6), head=(nx + 1. * z, sy * .62 + (ny - sy) * .6 + .6), feet=feet, tail=tail, face='hiss', arch=1.2 * z, blade=.8 * z)
        feet = ((sx + 1.8 * z, 0), (sx + 3 * z, 0), (hx + 2 * z, 0), (hx + 3.4 * z, 0))
        return stand(age, row, coat, hip=(hx + .8 * z, hy * .92), sho=(sx + .2 * z, sy * .84), head=(nx + .2 * z, ny - 1.4 * z), feet=feet, tail=flow(age, .3, 1.), arch=1.6 * z)
    # joy: it rubs, its back up under a hand, and turns about itself
    t = k['tail']
    tall = [(hx - rx, hy + ry, r) for (rx, ry), r in zip(((1.8 * z, 1.4 * z), (2.6 * z, 5 * z), (2. * z, 9 * z), (2.8 * z, 12.4 * z), (.4 * z, 14.8 * z)), [p[2] for p in t] + [t[-1][2]] * 5)][:max(3, len(t))]
    if i in (0, 2):
        c = stand(age, row if i == 0 else 1 - row, coat, hip=(hx + .8 * z, hy + .8 * z), sho=(sx - .2 * z, sy - .4 * z), head=(nx + .4 * z, ny - 1.6 * z), feet=near, tail=tall, shut=True, arch=1.8 * z)
        if i == 2:
            c.c, c.glow = c.c[:, ::-1], c.glow[:, ::-1]
        return c
    long = (sx - hx) * .42
    face = row if i == 1 else 1 - row
    tight = (hx + (sx - hx - long) / 2, sx - (sx - hx - long) / 2)
    feet = ((tight[1] + .2 * z, 0), (tight[1] + 2 * z, 0), (tight[0] - .6 * z, 0), (tight[0] + 1.4 * z, 0))
    return stand(age, face, coat, hip=(tight[0], hy + .4 * z), sho=(tight[1], sy), head=(tight[1] + (nx - sx) * .62, ny - .6 * z), feet=feet, tail=[(x + tight[0] - hx, y, r) for x, y, r in tall], shut=i == 1, arch=1.2 * z)


if __name__ == '__main__':
    import sys
    from pets import ACTS
    ages = [int(a) for a in sys.argv[2:]] or range(5)
    frames = [(act, i) for act, n, _, _ in ACTS for i in range(n)]
    sheets = []
    for age in ages:
        n = CELLS[age]
        for coat in COATS[:1] if len(ages) == 1 else COATS:
            sheet = Image.new('RGBA', (13 * n, 4 * n), (98, 163, 74, 255))
            for j, (act, i) in enumerate(frames):
                for row in (0, 1):
                    im = draw(row, act, i, age, coat).image()
                    sheet.alpha_composite(im, (j % 13 * n, (j // 13 * 2 + row) * n))
            sheets.append(sheet)
    out = Image.new('RGB', (max(s.width for s in sheets), sum(s.height for s in sheets)))
    y = 0
    for s in sheets:
        out.paste(s.convert('RGB'), (0, y))
        y += s.height
    big(out, 3).save(sys.argv[1])
