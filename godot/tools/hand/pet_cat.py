"""The cat beside the hero, in five ages: a kitten, a young cat all legs, a prowler, a great cat, a royal lynx. Drawn with the forms of
beasts.py on bones of its own: where the shoulders, the hips, the feet and the tail are is a pose, its faces are placed by hand.

It is painted once, in three matters (hide, bars, pale fur), and each coat says what these are. `python pet_cat.py OUT.png [age ...]`: every frame, large."""
from beasts import Stage, shrink
from kit import *

CELLS = (32, 48, 48, 72, 72)
STRIDES = (4.75, 5, 4.75, 5, 6)  # none under 4.75: at the hero's own pace its feet would slide (Gait.MAX_FPS)
COATS = ('grey', 'ginger', 'black')
FLOOR = {32: 27, 48: 39, 72: 61}

HIDE, BAR, PALE = 'ash', 'pelt', 'plaster'  # what stands for the three while one draws, six tones each
TUFT = C('ink', 1)  # and for the hair on a lynx's ears: so thin that it takes no line round it
FUR = {
    'grey': {HIDE: [('ash', t) for t in range(6)], BAR: [('ash', 0), ('ash', 0), ('ash', 0), ('ash', 1), ('ash', 1), ('ash', 2)], PALE: [('ash', 1), ('ash', 2), ('ash', 3), ('ash', 4), ('ash', 5), ('ash', 5)],
             'eye': (C('leaf', 5), C('leaf', 5)), 'nose': C('madder', 2), 'ear': C('copper', 2), 'tip': BAR},
    'ginger': {HIDE: [('rust', 1), ('rust', 2), ('rust', 3), ('tile', 4), ('tile', 5), ('tile', 6)], BAR: [('rust', 0), ('rust', 1), ('rust', 2), ('hair', 1), ('rust', 3), ('tile', 4)], PALE: [('rust', 3), ('ivory', 1), ('ivory', 2), ('ivory', 3), ('ivory', 4), ('ivory', 4)],
               'eye': (C('flame', 3), C('flame', 3)), 'nose': C('madder', 2), 'ear': C('madder', 3), 'tip': PALE},
    'black': {HIDE: [('jet', 0), ('jet', 0), ('jet', 1), ('jet', 2), ('jet', 3), ('iron', 3)], BAR: [('jet', 0), ('jet', 0), ('jet', 1), ('jet', 1), ('jet', 2), ('jet', 3)], PALE: [('jet', 0), ('jet', 1), ('jet', 2), ('jet', 3), ('jet', 3), ('jet', 4)],
              'eye': (C('gilt', 3), C('flame', 3)), 'nose': C('jet', 0), 'ear': C('chest', 1), 'tip': HIDE},
}

# Its faces, going right, and where the neck enters. A letter: 0-5 the hide, a-f the bars, u-z the pale fur (dark to light), e the brow over an
# eye, i the eye, q what is dark beside it, k the black of a mouth or a tuft, g G j the crown's gold and its stone.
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
..33.......22..
.3443.....3222.
.4pp43333322p2.
..4434d3d33222.
.443d3d3d3d322.
4433d33d33d3322
444433333333322
443eee333eee322
4444iq333qi3322
.44434444433322
.5443344433332.
..544ynnnyy32..
..5yyyyqyyyx2..
...5yyvyvyyx...
....5xyyyxw....
.....xxxww.....''', (5, 9)),
     'hiss': ('''
...............
44...........22
.443.......322.
..44333333322..
.443d3d3d3d322.
4433d33d33d3322
443e3333333e322
4443ee333ee3322
4443iq333qi3322
.44333444333322
.54433nnn33322.
.54ykkkkkkky32.
..5yktkkktky2..
..5yktrrrtky...
...5ytrRrty....
....5xyyyx.....''', (5, 9)),
     'back': ('''
..22.......22..
.2442.....2442.
.242333d3322422
..33d33d33d222.
.333d33d33d3222
3333d33d33d3222
3333d33d33d3222
3333333d3333222
333333333333222
.3333333333222.
.3333333333222.
..33333333222..
...333333222...''', (5, 9))},
    {'calm': ('''
..K...........K....
..K...........K....
..KK.........KK....
...4.........2.....
...43.......32.....
...4p3.....3p2.....
...4pp33333pp22....
...4434d3d43322....
..44d34d3d43d322...
..44d33333333d3222.
.444y333333333y222.
.44eee333333eee232.
.w5yiiqy333yqiiy2w.
w5w4byy34443yyb3vwv
w5yw4b334443bb3vwv.
w5yyw4yynnnyy3vwwv.
.w5yywxyyqyyyvwwv..
..w5yw3xyqyyx2wv...
...w5w.2wxxw2.v....
....w..122221.v....
.......gGGGGg......
.........jj........
.........j.........''', (7, 14)),
     'hiss': ('''
...................
...................
...................
KK...............KK
.K44...........22K.
..4433.......3222..
...44333333333222..
..4434d3d3433222...
.44d34d3d43d33322..
.44d33333333d3322..
.44ye333333333ey2..
.44yeee33333eeey32.
.w5yyiqy333yqiyy2w.
w5w4byy34443yyb3vwv
w5yw4b44nnn44b3vwv.
w5yy4yykkkkkyy3vwv.
.w5y4ykktkkktky3v..
..w5y4ykkrrkky3v...
...w55ykrRrky3vv...
....w.4ytkkty2v....
.......1yyy1.......
.......gGGGGg......
.........jj........''', (7, 14)),
     'back': ('''
..K...........K....
..K...........K....
..KK.........KK....
...3.........2.....
...33.......22.....
...342333d332422...
...342333d332422...
...333d33d33d2222..
..3333d33d33d2222..
..3333d33d33d3222..
.33333d33d33d3222..
.33333333d3333322..
.w33333333333322v..
w5w3333333333322wv.
w5yw33333333322wwv.
w5yyw333333332wwwv.
.w5yyw33333322wwv..
..w5yw3333322vwv...
...w5w.33322.vv....
....w..122221.v....
.......gGGGGg......''', (7, 14))},
)

# The lynx's spots: across, down, and which end of each hangs lower.
SPOTS = ((-5, -2, 0), (-1, -3, 1), (3, -2, 0), (7, -3, 1), (11, -2, 1), (15, -3, 0), (-3, 1, 1), (1, 1, 0), (5, 1, 1), (9, 2, 0), (13, 1, 0), (-5, 4, 0), (-1, 5, 1), (3, 5, 0), (7, 5, 1), (-3, 8, 0), (1, 9, 1))

# How each is built, in pixels: across from the middle, up from the ground.
AGES = (
    dict(z=.6, hip=(-3, 4.2), sho=(1.2, 4.2), head=(3, 6.6), round=(2.3, 2., 2.1), neck=(1.8, 1.8), leg=(.9, .75, .7), thigh=1.5, paw=.4, deep=.6, bars=2,
         tail=((-4.8, 5, 1.2), (-6, 7.8, 1.1), (-6.4, 11.4, .4))),
    dict(z=.8, hip=(-5.2, 9.8), sho=(2.8, 9.8), head=(6, 13.8), round=(2.2, 1.7, 2.2), neck=(1.8, 1.6), leg=(1.1, .8, .75), thigh=1.8, paw=.8, deep=1, bars=3,
         tail=((-7, 10.8, 1), (-9.6, 12.6, .9), (-10.8, 16, .9), (-9.4, 19.4, .9), (-10.4, 23, .8))),
    dict(z=1., hip=(-8.4, 10), sho=(4, 8.8), head=(10, 10.6), round=(3., 2.4, 3.), neck=(2.6, 2.2), leg=(1.5, 1.1, .95), thigh=2.6, paw=1.2, deep=1.5, bars=5,
         tail=((-11, 10.4, 1.3), (-14.4, 8, 1.2), (-17.2, 6.4, 1.1), (-19.2, 8, 1.1), (-19, 10.8, .9))),
    dict(z=1.4, hip=(-10.6, 13), sho=(5.4, 13.2), head=(12.6, 17), round=(4.4, 4., 5.1), neck=(5.2, 5.), leg=(2.4, 1.9, 1.6), thigh=3.8, paw=2, deep=2, bars=6,
         tail=((-14, 14.4, 1.7), (-18.4, 10.6, 1.6), (-21.4, 6.4, 1.6), (-25, 5.4, 1.5), (-27.4, 8, 1.4))),
    dict(z=1.6, hip=(-9.6, 17.6), sho=(4.8, 16.6), head=(10.4, 23), round=(4.2, 3.7, 4.6), neck=(4.6, 4.), leg=(2.2, 1.7, 1.5), thigh=3.8, paw=2.2, deep=2, bars=6,
         tail=((-13.2, 19, 1.7), (-16, 18.4, 1.8), (-17.8, 15.8, 1.7))),
)


def curve(pts, per=5):
    """A smooth way through (x, y, thickness)."""
    p, out = np.array([pts[0], *pts, pts[-1]], float), []
    for a, b, c, d in zip(p, p[1:], p[2:], p[3:]):
        out += [tuple(b + .5 * k * (c - a + k * (2 * a - 5 * b + 4 * c - d + k * (3 * (b - c) + d - a)))) for k in np.arange(per) / per]
    return out + [tuple(p[-1])]


def letters(coat, shut):
    f, k = FUR[coat], {}
    for marks, matter in (('012345', HIDE), ('abcdef', BAR), ('uvwxyz', PALE)):
        k.update({m: C(matter, t) for t, m in enumerate(marks)})
    k.update({'k': INK, 'q': C('jet', 0), 'e': C('jet', 0), 'i': f['eye'], 'n': f['nose'], 'p': f['ear'], 'r': C('wine', 2), 'R': C('wine', 1), 't': C('ivory', 4), 'g': C('gilt', 2), 'G': C('gilt', 3), 'j': C('red', 2), 'K': TUFT})
    if shut:
        k.update(e=C(HIDE, 3), i=C('jet', 0))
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
        r = max(e, .9) + .2 * (self.up > 0)
        paw = self.path((fx, fy + r * .5, r), (fx + self.k['paw'], fy + r * .5, r)) & flat
        self.form(paw, [t - low for t in (4, 3, 2, 2)], (.2, .66, 1), 0)
        return m, paw

    def tail(self, pts, tones=(4, 3, 2, 1)):
        way = curve(pts)
        m = self.form(self.path(*way), tones, (.2, .56, .84))
        ringed = self.k['bars'] > 3 and len(pts) > 3 and tones[0] == 4
        for j in range(4, len(way) - 5, 4) if ringed else ():
            (x0, y0, r), (x1, y1, _) = way[j], way[j + 1]
            along = ((self.s.x - self.X(x0)) * (x1 - x0) - (self.s.y - self.Y(y0)) * (y1 - y0)) / max(.1, np.hypot(x1 - x0, y1 - y0))
            self.barred(m & self.s.blob(self.X(x0), self.Y(y0), r + 1, r + 1) & (np.abs(along) < .6))
        x, y, r = way[-1]
        end = m & self.s.blob(self.X(x), self.Y(y), r + 1.2, r + 1.2)
        if self.age == 4:  # a lynx's is dipped in ink
            self.s.c.fill(end, BAR, 0)
        elif FUR[self.coat]['tip'] == BAR and tones[0] == 4:
            self.barred(end)
        elif FUR[self.coat]['tip'] == PALE:
            self.pale(end)
        return m

    def head(self, at, face, shut):
        rows, (ax, ay) = self.heads['back' if self.row else face]
        rows = [r for r in rows.split('\n') if r]
        self.s.map(self.X(at[0]) - ax, self.Y(at[1]) - ay, rows, letters(self.coat, shut), 1)

    def trunk(self, hip, sho, arch, blade):
        (hx, hy), (sx, sy), (rh, rw, rc), z = hip, sho, self.k['round'], self.k['z']
        m = self.path(*curve([(hx, hy, rh), ((hx + sx) / 2, (hy + sy) / 2 + arch, rw), (sx, sy, rc)]))
        m |= self.path((sx - 1.2 * z, sy + rc * .55 + blade, rc * .55), (sx + .6 * z, sy, rc * .8))
        self.form(m)
        return m

    def spots(self, m, at):
        """A lynx has them instead: scattered, no two in line, none on its edge. `at`: what they move with."""
        x, y = round(self.X(at[0])), round(self.Y(at[1]))
        m = shrink(m)
        for dx, dy, long in SPOTS:
            self.barred(m & (np.abs(self.s.x - x - dx - .5) < 1) & (self.s.y == y + dy) | m & (self.s.x == x + dx + long) & (self.s.y == y + dy + 1))

    def stripes(self, m, hip, sho, n):
        """Down its side from the spine and a little back, long and short by turns."""
        (hx, hy), (sx, sy), (rh, _, rc) = hip, sho, self.k['round']
        if self.age == 4:
            return self.spots(m, hip)
        for i in range(n):
            a = (i + .5) / n
            x, y, r = hx + (sx - hx) * a, hy + (sy - hy) * a, rh + (rc - rh) * a
            deep = r * (1.35 if i % 2 else .95)
            wide = .5 + .1 * max(0, r - 2.4)
            self.barred(m & self.path((round(x) + .3, y + r + .6, wide), (round(x) - .1 * deep, y + r - deep * .5, wide), (round(x) - .3 * deep, y + r - deep, .5)))

    def done(self):
        s, c, f = self.s, self.s.c, FUR[self.coat]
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
        if self.coat == 'black':  # the light it has is a line along the top of it, a dimmer one down its left: over its bars too, and never a lone fleck
            hide = c.a & np.isin(c.c // 8, (RAMP[HIDE], RAMP[BAR]))
            for way, light in (((1, 0), C(PALE, 5)), ((0, 1), C(HIDE, 5))):
                edge = hide & ~move(c.a, *way)
                c.c = np.where(edge & (sum(move(edge, i, j).astype(int) for i in range(-2, 3) for j in range(-2, 3)) > 3), light, c.c)
        tufts = c.c == TUFT
        c.c[tufts] = -1
        was = c.c.copy()
        for matter in (HIDE, BAR, PALE):
            for t in range(6):
                c.c[was == C(matter, t)] = C(*f[matter][t])
        s.hand[:] = True
        s.done()
        c.c[tufts] = INK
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
        if age == 4:
            c.spots(m, (hip[0] + 1, hip[1] - 1))
        elif k['bars'] > 3:  # and round its thigh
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

    if row:
        neck(); c.head(head, face, shut); lay(True, True); lay(True, False); lay(False, True); trunk(); haunch(); c.tail(tail)
    else:
        c.tail(tail); lay(False, True); lay(True, True); trunk(); haunch(); lay(True, False); neck(); c.head(head, face, shut)
    return c.done()


def low(age, row, coat, i, head=None, shut=False, tail=None, stretch=0.):
    """Down on its belly, its fore paws before it: a great one at rest, and any of them that has had enough."""
    c = Cat(age, row, coat)
    k = c.k
    z, (rh, rw, rc) = k['z'], k['round']
    long = k['sho'][0] - k['hip'][0]
    hip, sho = (k['hip'][0] - .2, rh * .92), (k['hip'][0] + long * 1.02, rc * .95 + i * .5)
    head = head or (sho[0] + rc * .9, rc + 1.2 * z)
    if age == 4:
        tail = ((hip[0] - rh * .8, 3, 1.8), (hip[0] - rh - 2, 1.6, 1.8), (hip[0] - rh - 3.6, 1.2, 1.6))
    tail = tail or ((hip[0] - rh * .8, 2, k['tail'][0][2]), (hip[0] - rh - 3 * z, .8, k['tail'][1][2]), (hip[0] - rh - 7 * z, .6, k['tail'][1][2]), (hip[0] - rh - 9.6 * z, 1.6, k['tail'][-1][2]))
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
        if age == 4:
            c.spots(m, (hip[0] + 1, hip[1] - 1))
        for up in (.7, 1.3) if 2 < k['bars'] and age < 4 else ():
            c.barred(m & c.path((x - rh * 1.1, rh * up, .5), (x + rh * .1, rh * up + .3, .4)))

    def neck():
        c.form(c.path((sho[0], sho[1] + .5, k['neck'][0]), (head[0], head[1], k['neck'][1])), (3, 3, 2, 1), (.2, .6, .88), 0)

    if row:
        neck(); c.head(head, 'calm', shut); arm(1); arm(0); trunk(); haunch(); c.tail(tail)
    else:
        c.tail(tail); arm(1); trunk(); haunch(); arm(0); neck(); c.head(head, 'calm', shut)
    return c.done()


def sit(age, row, coat, i):
    """Upright on its haunches, its tail round its feet."""
    if age == 3:
        k = AGES[3]
        beat = (0, 1.4, 2.4, 1)[i]
        x = k['hip'][0] - 4.4
        return low(3, row, coat, (0, .5, 1, .5)[i], (k['sho'][0] + 5.4, 15 + (0, .3, .6, .3)[i]), shut=False, tail=((x, 3, 1.7), (x - 4, 1.2, 1.6), (x - 9, 1, 1.6), (x - 12.4, 1.6 + beat, 1.4)))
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
    elif age == 4:
        tail = ((x, 3.4, 1.8), (x - 2.4, 2.4, 1.8), (x - 4.4, 1.4 + wave * .4, 1.6))
    else:  # laid round it, its tip alone alive
        tail = ((x, 1.4, t0), (x - 2.4, .8, t0), (x - 1 + 3, .4, t0), (sho[0], .3, t1), (sho[0] + 4.4, .5 + (i == 2) * 1., t1))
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
        if age == 4:
            c.spots(m, hip)
        for j in range(k['bars'] - 1) if age < 4 else ():  # its bars go down across its back
            a = (j + .7) / k['bars']
            x, y = hip[0] + (sho[0] - hip[0]) * a, hip[1] + (sho[1] - hip[1]) * a
            c.barred(m & c.path((x - rh * 1.2, y + 1.2 * z, .55), (x - .2 * z, y + (.2 if j % 2 else .6) * z, .4)))

    def haunch():
        x = hip[0] + rh * .55
        c.pale(c.form(c.path((x + .5, .5, e), (x + rh * 1.1 + k['paw'] + .4 * z, .5, e)), (4, 3, 2, 2)))
        m = c.form(c.s.blob(c.X(x), c.Y(rh * .92), rh * 1.12, rh * 1.08), (4, 3, 2, 1), (.2, .6, .88))
        if age == 4:
            c.spots(m, (hip[0] + 1, hip[1] - 1))
        elif k['bars'] > 2:
            for up in (.7, 1.3):
                c.barred(m & c.path((x - rh * 1.1, rh * up, .5), (x + rh * .1, rh * up + .3, .4)))

    def neck():
        c.form(c.path((sho[0], sho[1] + .4 * z, k['neck'][0]), (head[0], head[1], k['neck'][1])), (4, 3, 2, 1), (.2, .6, .88), 0)

    if row:
        arm(1); arm(0); trunk(); neck(); c.head(head, 'calm', False); haunch(); c.tail(tail)
    else:
        if age in (0, 1, 4):
            c.tail(tail)
        arm(1); trunk(); arm(0); haunch(); neck()
        if age == 2:
            c.tail(tail)
        c.head(head, 'calm', age == 2 and i == 3)
    return c.done()


def curled(age, row, coat, i):
    """Asleep in a ring, its nose in its tail; its side goes up, and down."""
    c = Cat(age, row, coat)
    k = c.k
    z, (rh, rw, rc) = k['z'], k['round']
    long = k['sho'][0] - k['hip'][0]
    w, h = long * .42 + rh * .7, rh * 1.7 + 1 + i * .7
    side = c.path(*curve([(-w, rh * .9, rh * .95), (-w * .4, h - rh, rh), (w * .5, h - rh * 1.1, rc * .95), (w, rc * .8, rc * .85)])) | c.path((-w, 1, 1.4 * z), (w, 1, 1.4 * z)) | c.path((-w * .6, rh, rh * .9), (w * .7, rh, rh * .9))
    side &= c.s.y <= c.s.floor
    t = max(.9, k['tail'][0][2])
    ring = ((-w - rh * .8, 2.6 * z, t), (-w * .8, .9 * z, t), (-w * .1, .5, t), (w * .4, .9, t * .9), (w * .62, 2.2 * z ** .5, k['tail'][-1][2])) if age < 4 else ((-w - rh * .5, 5, t * .9), (-w - rh * .9, 3.4, t * .9), (-w - rh * 1.1, 1.8, t * .8))
    rows, (ax, ay) = c.heads['back' if row else 'calm']
    high = len([r for r in rows.split('\n') if r])

    def body():
        c.form(side, (4, 3, 2, 1), (.16, .56, .84))
        if age == 4:
            c.spots(side, (-w * .3, rh * 1.2 + i * .7))
        for j in range(k['bars']) if age < 4 else ():
            x = -w * .9 + 1.7 * w * (j + .5) / k['bars']
            top = h - .4 - ((x / (w + rh)) ** 2) * h * .5
            c.barred(side & c.path((x - .3, top, .6), (x - 1.4 * z, top - rh * (.9 if j % 2 else .6), .45)))
        m = c.form(c.s.blob(c.X(-w * .82), c.Y(rh * .8), rh * 1.1, rh * .92), (4, 3, 2, 1), (.2, .6, .88))
        if 2 < k['bars'] and age < 4:
            c.barred(m & c.path((-w * .82 - rh, rh * 1.2, .5), (-w * .82, rh * 1.3, .4)))

    if row:  # its tail goes round on the far side
        c.head((w * .62, h - ay * .1 - .6), 'calm', True)
        c.tail(ring, (3, 2, 2, 1))
        body()
    else:
        body()
        c.head((w * .62 + ax - 4, high - 1 - ay + (0 if age < 3 else -.4)), 'calm', True)
        c.tail(ring, (3, 2, 2, 1))
    return c.done()


def trot(i, d, high):
    """A foot `i` frames into a trot that covers `d` a frame: three on the ground, three in the air."""
    return ((d, 0), (0, 0), (-d, 0), (-d * .9, high * .7), (0, high), (d * .95, high * .55))[i % 6]


def bound(i, d):
    """And of a kitten's bounds."""
    return ((d * .5, 0), (-d * .5, 0), (-d * .8, 1), (-.4, 1.8), (d * .5, 1.8), (d * .8, .9))[i % 6]


def flow(age, at, wide, lift=0.):
    """Its tail with a wave going down it, `at` in turns."""
    pts = AGES[age]['tail']
    n = len(pts) - 1
    return [(x + wide * (j / n) ** 1.3 * np.sin(2 * np.pi * at - j * .8), y + lift * j / n + .3 * wide * (j / n) * np.cos(2 * np.pi * at - j * .8), r) for j, (x, y, r) in enumerate(pts)]


def draw(row, act, i, age, coat):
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
    if age == 4:
        tall = [(x, y + 1.4, r) for x, y, r in t]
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
