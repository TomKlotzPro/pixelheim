"""The dog beside the hero, at its five ages: a puppy too small for its paws, a young dog all legs, a big farm dog, a guard dog with its scar and
its studded collar, the crown's own mastiff under its mantle. Drawn with the beasts' forms (beasts.py), its heads by hand."""
from beasts import Stage, marked, stride
from kit import *

CELLS, COATS = (32, 48, 48, 72, 72), ('fawn', 'black', 'russet')
HAIR = {'fawn': ('hide', (5, 4, 3, 2)), 'black': ('jet', (3, 2, 1, 0)), 'russet': ('russet', (5, 4, 3, 2))}
# The letters of a head, and the matter and the tone the first of them has: its hair from dark to light, its muzzle, its ears, the blaze between its eyes.
LETTERS = {'fawn': {'12345': ('hide', 1), 'cba': ('cocoa', 0), 'fEe': ('cocoa', 1), 'q': ('hide', 5)},
           'black': {'12345': ('jet', 0), 'cba': ('jet', 1), 'fEe': ('jet', 0), 'q': ('jet', 3)},
           'russet': {'12345': ('russet', 1), 'cba': ('plaster', 2), 'fEe': ('russet', 1), 'q': ('plaster', 5)}}


def dress(coat):
    k = {letter: C(ramp, first + n) for letters, (ramp, first) in LETTERS[coat].items() for n, letter in enumerate(letters)}
    return dict(k, k=INK, n=INK, N=C('jet', 3), o=C('amber', 2) if coat == 'black' else INK, w=C('ivory', 4), r=C('petal', 1), R=C('wine', 1), s=C('petal', 2))


# ---------------------------------------------------------------- the heads: rows, and where the neck enters

def faced(calm, back, at, **marks):
    """A head, and its other faces: the pixels each changes of it (beasts.marked)."""
    heads = {'calm': (calm, at)}
    for face, own in marks.items():
        heads[face] = marked(heads, calm=own)['calm']
    return dict(heads, back=(back, at))


PUPPY = faced('''
..e4444eee..
.ee444q33eE.
eeE444q333Ef
eEE4k3q3k3Ef
eEf443q333f.
.ff.4aaann..
...44aaaab..
....4bkkb...''', '''
..e4444eee..
.ee444333eE.
eeE4443332Ef
eEE4433322Ef
eEf443332af.
.ff.33322an.
....33322...''', (4, 5),
              shut=[(4, 3, '4'), (8, 3, '3'), (4, 4, 'kk'), (7, 4, 'kk')],
              meek=[(3, 3, '4k'), (3, 4, '44')],
              snarl=[(3, 3, 'k4'), (4, 4, 'k'), (8, 3, '3k'), (8, 4, 'k'), (4, 7, '4wkwb')],
              bite=[(3, 3, 'k4'), (4, 4, 'k'), (8, 3, '3k'), (8, 4, 'k'), (4, 7, '4wRwk'), (5, 8, 'bRrb'), (6, 9, 'bb')],
              glad=[(4, 7, '4bRrk'), (5, 8, 'bbb')])
YOUNG = faced('''
..4..........
.444.........
.4e44..ee....
.4ee4444EEe..
.44444q33fEE.
.4444qq333fE.
.44kk3q3kk...
.444o3q3o3...
..4443aaaa...
..4444aaaaNn.
...444baaann.
....44bkkkk..
.....bbbb....''', '''
..4..........
.444.........
.4444..ee....
.44444433Ee..
.444443333EE.
.4444433333E.
.444443333f..
.44444333322.
..4443333222.
..444333322an
...3333222an.
....33322....''', (4, 8),
              shut=[(3, 6, '44'), (8, 6, '33'), (3, 7, 'kk'), (8, 7, 'kk')],
              meek=[(3, 6, '44'), (8, 6, '33')],
              snarl=[(3, 6, 'k4'), (3, 7, 'ok'), (8, 6, '3k'), (8, 7, 'ko'), (4, 11, '44wkwkw'), (5, 12, 'bkkkb'), (6, 13, 'bbb')],
              bite=[(3, 6, 'k4'), (3, 7, 'ok'), (8, 6, '3k'), (8, 7, 'ko'), (4, 11, '44wRRRw'), (5, 12, '4bRrr'), (6, 13, 'bwrw'), (7, 14, 'bbb')],
              glad=[(5, 12, 'bRrrk'), (6, 13, 'bbb')])
BIG = faced('''
....44444.....
..e44444333ee.
.ee444qq333eEE
eeE444qq3333Ef
eEE4kk3q3kk3Ef
eEE44o3q3o33Ef
eEf4443aaa33f.
.ff.443aaaaNn.
...4443aaaannn
...444baaaaan.
....44bbkkkkk.
.....4bbbbbb..''', '''
....44444.....
..e44444333ee.
.ee444433333eE
eeE4444333332E
eEE4444333322f
eEE4443333322f
eEf4443333222.
.ff44333322ann
...443333222an
....3333222...
.....33322....''', (5, 7),
            shut=[(4, 4, '44'), (9, 4, '33'), (4, 5, 'kk'), (9, 5, 'kk')],
            meek=[(4, 4, '44'), (9, 4, '33')],
            snarl=[(4, 4, 'k4'), (4, 5, 'ok'), (9, 4, '3k'), (9, 5, 'ko'), (4, 10, '44bwkwkwk'), (5, 11, '4bkkkkb'), (6, 12, 'bbbbb')],
            bite=[(4, 4, 'k4'), (4, 5, 'ok'), (9, 4, '3k'), (9, 5, 'ko'), (4, 10, '44bwRRRRw'), (5, 11, '4bRRrrr'), (5, 12, '4bwRrrw'), (6, 13, 'bbbbb')],
            glad=[(5, 11, '4bRrrrk'), (6, 12, 'bbbbb')])
GUARD = faced('''
....4444444.....
.ee444443333.ee.
eeE4444q33333eEf
eEE4444qq3333EEf
.ff44444q33333f.
.444kkk3q3kkk3..
.4444ok3q3ko33..
.444443aaaa333..
.44443aaaaaaNnn.
.4444baaaaaannn.
.4444baaaaaaann.
..444bbkkkkkkkb.
..3444bbbbbbbb..
...333.bbbbb....''', '''
....4444444.....
.ee444443333.ee.
eeE4444433333eEf
eEE4444433333EEf
.ff44444333332f.
.44444443333322.
.44444433333322.
.4444443333322a.
.444443333322ann
.44444333332aann
..4443333322aan.
..3443333222....
...333332222....''', (6, 8),
              shut=[(4, 5, '444'), (10, 5, '333'), (4, 6, 'kkk'), (10, 6, 'kkk')],
              meek=[(4, 5, '444'), (10, 5, '333')],
              snarl=[(4, 5, 'kk4'), (4, 6, '4ok'), (10, 5, '3kk'), (10, 6, 'ko3'), (5, 11, 'bwkwkwkwb'), (6, 12, 'bkkkkkb'), (7, 13, 'bbbbbb')],
              bite=[(4, 5, 'kk4'), (4, 6, '4ok'), (10, 5, '3kk'), (10, 6, 'ko3'), (5, 11, 'bwRRRRRRw'), (5, 12, 'bbRRrrrr'), (6, 13, 'bbwRrrrw'), (7, 14, 'bbbbbb')],
              glad=[(6, 12, 'bbRrrrkb'), (7, 13, 'bbbbbb')])
ROYAL = faced('''
.....4444444.....
..ee444444333ee..
.eeE4444q3333eEE.
eeEE4444qq3333EEf
eEEf4444qq3333Eff
eEEf4kkk3q3kkk3ff
.Ef444ok3q3ok33f.
.ff44443aaaa333..
..44443aaaaaaNnn.
..4444baaaaaannn.
..4444baaaaaaann.
..4444bbaakkkkkb.
..3444bbbkbbbbbb.
...344cbbb.cbbb..
....33.cc...cc...''', '''
.....4444444.....
..ee444444333ee..
.eeE444443333eEE.
eeEE4444433333EEf
eEEf4444433333Eff
eEEf4444433333Eff
.Ef4444443333332.
.ff4444433333322.
..444443333332ann
..44444333332aann
..4444333333 aan.
..4443333322.....
..344333322......
...3333222.......''', (6, 8),
              shut=[(5, 5, '444'), (11, 5, '333'), (5, 6, 'kkk'), (11, 6, 'kkk')],
              meek=[(5, 5, '444'), (11, 5, '333')],
              snarl=[(5, 5, 'kk4'), (5, 6, '4ok'), (11, 5, '3kk'), (11, 6, 'ko3'), (6, 11, 'bbwkwkwkwb'), (6, 12, 'bbkkkkkkbb')],
              bite=[(5, 5, 'kk4'), (5, 6, '4ok'), (11, 5, '3kk'), (11, 6, 'ko3'), (6, 11, 'bbwRRRRRRw'), (6, 12, 'bbRRrrrrRb'), (6, 13, 'bbRrrrrrb '), (7, 14, 'bwRrrrwb'), (8, 15, 'bbbbbb')],
              glad=[(8, 12, 'bRrrrrkb'), (7, 13, 'cbbRrrkbb'), (8, 14, 'cbbbbbb ')])
HEADS = (PUPPY, YOUNG, BIG, GUARD, ROYAL)


# ---------------------------------------------------------------- the bodies: across from the middle, up from the ground

class Age:
    """A dog's measures. hip, sho, head: where they are; `round`: how thick at the hip, the waist, the chest; `leg`: at its top, its joint, its foot;
    `reach`: how far it steps; `deep`: how much higher on the picture its far end stands; `side`: its far legs, across and up; `z`: its size, the
    big dog's being 1; `spring`: how high it leaps for joy."""

    def __init__(self, **k):
        self.__dict__.update(k)


AGES = (
    Age(hip=(-4, 4.6), sho=(0, 4.8), head=(1.4, 7), round=(2.7, 2.6, 2.9), neck=(2.2, 2), leg=(1.4, 1.2, 1.2), paw=1.1, reach=.62, deep=1, side=(1.6, 1), z=.45, spring=4,
        tail=((-6, 5.6, .9), (-7.4, 7, .9), (-7.8, 8.8, .6))),
    Age(hip=(-6.4, 10.2), sho=(1.6, 10.2), head=(4.4, 14.4), round=(2.8, 2.1, 3.1), neck=(2.3, 2), leg=(1.5, 1, .95), paw=1, reach=1.05, deep=2, side=(2, 1.6), z=.85, spring=5,
        tail=((-8.6, 11.6, .9), (-11, 13.4, 1), (-12.4, 16.6, .9), (-12, 19, .6))),
    Age(hip=(-7.6, 10.6), sho=(3, 10.6), head=(6.4, 14.6), round=(3.6, 3.2, 4.4), neck=(3.6, 3.1), leg=(1.9, 1.35, 1.2), paw=1.4, reach=1.15, deep=2, side=(2.2, 2), z=1., spring=3.4,
        tail=((-10.4, 12, 1.2), (-12.6, 9.4, 1.5), (-14.4, 6.8, 1.3), (-15.8, 6.8, .8))),
    Age(hip=(-9, 11.4), sho=(3.4, 11.3), head=(7.6, 14.8), round=(4.3, 4, 5.3), neck=(4.7, 4.2), leg=(2.4, 1.7, 1.45), paw=1.6, reach=1.25, deep=2, side=(2.6, 2), z=1.1, spring=2.4,
        tail=((-12.4, 13, 1.4), (-15, 11.4, 1.6), (-17.4, 9, 1.3))),
    Age(hip=(-11.4, 12.8), sho=(3.8, 12.8), head=(8.6, 18.6), round=(5, 4.6, 6), neck=(5.2, 4.6), leg=(2.8, 1.95, 1.7), paw=1.9, reach=1.5, deep=3, side=(3, 2.4), z=1.25, spring=2,
        tail=((-15.4, 14.4, 1.6), (-18.4, 10.6, 1.9), (-20, 6.6, 1.6), (-21.4, 5.4, .9))),
)
STRIDES = tuple(round(2.75 * k.reach, 2) for k in AGES)


def by(at, dx=0., dy=0.):
    return at[0] + dx, at[1] + dy


def swung(tail, dx, dy):
    """The tail moved by its tip, its root still."""
    n = len(tail) - 1
    return tuple((x + dx * (j / n) ** 1.4, y + dy * (j / n) ** 1.4, r) for j, (x, y, r) in enumerate(tail))


class Pose:
    """The dog standing; `pose` moves what an act moves. feet: near fore, far fore, near hind, far hind."""

    def __init__(self, k):
        self.hip, self.sho, self.head, self.tail = k.hip, k.sho, k.head, k.tail
        (hx, _), (sx, _) = k.hip, k.sho
        self.feet = [(sx + .4, 0), (sx + .4, 0), (hx - 1.4 * k.z, 0), (hx + .2 * k.z, 0)]
        self.face, self.dx, self.up, self.bristle = 'calm', 0, 0, 0

    def move(self, k, hip=(0, 0), sho=(0, 0), head=(0, 0), tail=(0, 0), feet=None, face='calm', dx=0., up=0.):
        """All of it in the big dog's measures, scaled to this one's size."""
        z = k.z
        self.hip, self.sho, self.head = by(k.hip, hip[0] * z, hip[1] * z), by(k.sho, sho[0] * z, sho[1] * z), by(k.head, head[0] * z, head[1] * z)
        self.tail = swung([(x + hip[0] * z, y + hip[1] * z, r) for x, y, r in k.tail], tail[0] * z, tail[1] * z)
        if feet:
            self.feet = [(x + a * z, b * z) for (x, _), (a, b) in zip(self.feet, feet)]
        self.face, self.dx, self.up = face, dx * z, up
        return self


def pose(k, age, act, i):
    z, p = k.z, Pose(k)
    if act == 'walk':
        a, b, c, d = [(x + .5, y) for x, y in stride(i, 6, k.reach / z)]
        bob, lag = (0, 1, .4, 0, 1, .4)[i], (0, .6, 1, 0, .6, 1)[i]
        return p.move(k, (0, bob * .5), (0, bob), (.6, bob * .7 - .8), (-lag * .6, 1.2 - lag), (a, b, c, d))
    if act == 'windup':
        return p.move(k, (-1 - i * .6, 1 - i * .4), (-1.4 - i, -2.6 - i * .4), (-1.6 - i, -5 - i * .6), (1.4, 5 + i), ((4, 0), (3, 0), (-1.4, 0), (1, 0)), 'snarl')
    if act == 'attack':
        return p.move(k, *(((0, -1), (1, 2.6), (2, 2.4), (-2, 1), ((8.6, 7), (6, 5), (-6.4, 1), (-5, 0)), 'bite', 2, 3 * z),
                           ((0, 1.4), (1.4, -1), (2.2, -2.4), (1, 5), ((5, 0), (3, 0), (-2.4, 0), (1.6, 2)), 'snarl', 3.4),
                           ((0, .2), (0, -.8), (.4, -1.2), (0, 2), ((2, 0), (1, 0), (-1, 0), (1, 0)), 'calm', 1.4))[i])
    if act == 'joy':
        up = k.spring
        return p.move(k, *(((0, 1), (.6, -3.6), (1, -4.4), (2.6, 5), ((5.4, 0), (4.4, 0), (-.6, 0), (1, 0)), 'glad'),
                           ((0, -1.4), (-1.4, 2.4), (-1.6, 3.4), (-1, 5), ((4, 5), (3, 6.4), (.6, 0), (1.6, 0)), 'glad'),
                           ((0, .6), (0, 1), (0, 1.6), (2.6, 6), ((2.4, 2), (3.4, 2.6), (-2.6, .6), (-2, 1.4)), 'glad', 0, up),
                           ((0, 1), (.4, -1.4), (.6, -1.6), (-1, 5), ((1.6, 0), (.8, 0), (-1, 0), (.6, 0)), 'calm'))[i])
    b, wag = (0, .5, 1, .5)[i] * min(1, z), (0, 1, 0, -1)[i] * (1.4, 1.6, 1, .5, .6)[age]
    p.sho, p.head, p.tail = by(k.sho, 0, b * .7), by(k.head, 0, b), swung(k.tail, wag, -abs(wag) * .3)
    return p


class Dog:
    """One frame of it: its stage, its matter, and where a point of the pose falls."""

    def __init__(self, s, row, k, p, coat):
        self.s, self.k, self.p, self.coat, self.away = s, k, p, coat, row == 1
        self.ramp, self.tone = HAIR[coat]
        self.fore, self.hind = (k.deep + .6, 0) if self.away else (0, k.deep)

    def x(self, x):
        return self.s.mid + x + self.p.dx

    def y(self, y):
        return self.s.floor - y - self.p.up

    def form(self, m, cuts=(.16, .58, .86), low=0, before=1):
        self.s.form(m, self.ramp, [q - low for q in self.tone], cuts, before)

    def tail(self):
        self.form(self.s.limb(*[(self.x(x), self.y(y + self.hind * .6), r) for x, y, r in self.p.tail]), (.2, .55, .85))

    def head(self, neck=True):
        s, k, z = self.s, self.k, self.k.z
        nx, ny = self.x(self.p.head[0]), self.y(self.p.head[1] + self.fore * .8)
        if neck:
            sx, sy = self.x(self.p.sho[0]), self.y(self.p.sho[1] + self.fore * .6)
            n = s.limb((sx + .8 * z, sy - .6 * z, k.neck[0]), (nx, ny, k.neck[1]))
            a, b, c = self.tone[1:]
            s.form(n, self.ramp, (a, a, b, c), (.25, .55, .85), 0)
        rows, (ax, ay) = HEADS[AGES.index(k)]['back' if self.away else self.p.face]
        s.map(nx - ax, ny - ay, rows, dress(self.coat), 1)


def standing(d):
    """On its feet. Towards us its fore end is the nearer; going away, its hind end, and we see the back of its head."""
    s, k, p, z, away = d.s, d.k, d.p, d.k.z, d.away
    rh, rw, rc = k.round
    if away:
        rh, rc = rh + .3, rc - .3
    hx, hy, sx, sy = d.x(p.hip[0]), d.y(p.hip[1] + d.hind * .6), d.x(p.sho[0]), d.y(p.sho[1] + d.fore * .6)
    a, b, e = k.leg
    legs = {}
    for n in range(4):
        front, far = n < 2, n % 2 == 1
        fx, fy = p.feet[n ^ 1 if away else n]  # from behind, the two sides change places
        gx, gy = ((-k.side[0] if away else k.side[0]), k.side[1]) if far else (0, 0)
        px, py = d.x(fx + gx), d.y(fy + (d.fore if front else d.hind) + gy)
        if front:
            jx, jy = sx + .6 + gx * .6, sy + rc * .3 - gy * .5
            leg = s.limb((jx, jy, a), ((jx + px) / 2 + .3 * z + fy * .5, (jy + py) / 2, b), (px, py - e, e))
        else:
            jx, jy = hx - .3 + gx * .6, hy + rh * .1 - gy * .5
            leg = s.limb((jx, jy, a * 1.45), (jx * .55 + px * .45 + 1.2 * z, jy * .55 + py * .45, a * 1.05), (px - 1.5 * z, py - 3.4 * z + 1, b), (px, py - e, e))
        legs[front, far] = leg, s.limb((px, py - .6, e * .9), (px + k.paw, py - .6, e * .9))

    def lay(front, far):
        leg, paw = legs[front, far]
        d.form(leg, (.12, .5, .8), far)
        d.form(paw, (0, .62, 1), far)

    def trunk():
        d.form(s.limb((hx, hy, rh), ((hx + sx) / 2 - .6 * z, (hy + sy) / 2 - .5, rw), (sx, sy, rc)))

    if away:
        d.head(), lay(True, True), lay(True, False), lay(False, True), trunk(), lay(False, False), d.tail()
    else:
        d.tail(), lay(False, True), lay(True, True), lay(False, False), trunk(), lay(True, False), d.head()


def seated(d, i):
    """Down on its haunches, its chest up and its forelegs straight."""
    s, k, p, z, away = d.s, d.k, d.p, d.k.z, d.away
    rh, rw, rc = k.round
    b = (0, .4, .8, .4)[i] * min(1, z)
    long = (k.sho[0] - k.hip[0]) * .62
    sx, sy = k.sho[0] - .6 * z, k.sho[1] + .6 * z + b * .7
    hx, hy = sx - long, rh * 1.02
    p.sho, p.head = (sx, sy), by(k.head, -1.6 * z, .9 * z + b)
    e = k.leg[2]

    def foreleg(far):
        gx, gy = ((-k.side[0] if away else k.side[0]) * .8, k.side[1] * .6) if far else (0, 0)
        px, py = d.x(sx + 1.2 * z + gx), d.y(gy + d.fore * .5)
        d.form(s.limb((d.x(sx + .4 + gx * .6), d.y(sy - rc * .3 + d.fore * .5), k.leg[0]), (px, py - (sy - rc) * .5, k.leg[1]), (px, py - e, e)), (.12, .5, .8), far)
        d.form(s.limb((px, py - .6, e * .9), (px + k.paw, py - .6, e * .9)), (0, .62, 1), far)

    def trunk():
        d.form(s.limb((d.x(hx), d.y(hy + d.hind * .3), rh * 1.06), (d.x((hx + sx) / 2 - .6 * z), d.y((hy + sy) / 2 + .8 * z), (rw + rc) * .5), (d.x(sx), d.y(sy + d.fore * .5), rc * .96)))

    def haunch(far):
        gx, gy = ((-1 if away else 1) * k.side[0] * 1.3, k.side[1] * .7) if far else (0, 0)
        x, y = d.x(hx + .8 * z + gx), d.y(d.hind * .3 + gy)
        d.form(s.limb((x + rh * .3, y - .6, e * .95), (x + rh * 1.2 + k.paw * .5, y - .6, e * .95)), (0, .62, 1), far)
        d.form(s.blob(x, y - rh * .92, rh * 1.02, rh * .96), (.14, .6, .88), far)

    def tail():
        t = [(hx - rh * .8, 1.6 * z, .8), (hx - rh * 1.5, 1.1, 1), (hx - rh * 1.5 - (2.4 + (0, .5, 1, .5)[i]) * z, 1 + (0, .5, 1, .5)[i] * z, .9)]
        d.form(s.limb(*[(d.x(x), d.y(y + d.hind * .3), r * k.tail[1][2]) for x, y, r in t]), (.2, .55, .85))

    if away:
        d.head(), foreleg(True), foreleg(False), trunk(), haunch(False), tail()
    else:
        tail(), haunch(True), foreleg(True), trunk(), haunch(False), foreleg(False), d.head()


def curled(d, i):
    """Asleep in a ring, its nose by its tail; its side goes up, and down."""
    s, k, z = d.s, d.k, d.k.z
    rh, rw, rc = k.round
    w, up = (k.sho[0] - k.hip[0]) * .5 + rh * .4, i * min(1, z)
    X, Y = d.x, d.y
    side = s.limb((X(-w), Y(rh * .98), rh * .96), (X(-w * .25), Y(rc * 1.15 + up), rc), (X(w * .55), Y(rc * 1.05 + up), rc * .92), (X(w), Y(rc * .8), rc * .78)) | s.limb((X(-w), Y(rh * .5), rh * .5), (X(w), Y(rh * .5), rh * .5))
    rows, (ax, ay) = HEADS[AGES.index(k)]['back' if d.away else 'shut']
    below = len([r for r in rows.split('\n') if r.strip()]) - 1 - ay
    if d.away:
        s.map(X(w * .7) - ax, Y(rc * .9 + below) - ay, rows, dress(d.coat))
        d.form(side), d.form(s.blob(X(-w * .85), Y(rh * .95), rh * 1.1, rh * .95), (.14, .6, .88))
        return
    d.form(side), d.form(s.blob(X(-w * .9), Y(rh * .95), rh * 1.1, rh * .95), (.14, .6, .88))
    s.map(X(w * .55) - ax, Y(below) - ay, rows, dress(d.coat), 2)
    d.form(s.limb((X(-w - rh * .8), Y(1.4 * z), .9 * k.tail[0][2]), (X(-w * .5), Y(.6), k.tail[1][2]), (X(w * .1), Y(.6), k.tail[1][2] * .8)), (.2, .55, .85))


def fallen(d):
    """Out of the fight: flat on its belly, its chin on the ground, looking up at one."""
    s, k, z = d.s, d.k, d.k.z
    rh, rw, rc = k.round
    X, Y = d.x, d.y
    hx, sx = k.hip[0] + .6 * z, k.sho[0] - .4 * z
    rows, (ax, ay) = HEADS[AGES.index(k)]['back' if d.away else 'meek']
    below = len([r for r in rows.split('\n') if r.strip()]) - 1 - ay
    e = k.leg[2]
    d.p.sho, d.p.head = (sx, rc * .8), (k.head[0] + 1.2 * z, below + (0 if not d.away else 1.4 * z))

    def paws(far):
        gy = (k.side[1] * .8 if far else 0) + d.fore
        d.form(s.limb((X(sx + 1), Y(1.4 * z + gy), k.leg[1]), (X(sx + 8.4 * z - far * 1.4), Y(.6 + gy), e)), (.1, .6, .9), far)

    def trunk():
        d.form(s.limb((X(hx), Y(rh * .86 + d.hind * .5), rh), (X((hx + sx) / 2), Y(rw * .9), rw), (X(sx), Y(rc * .78 + d.fore * .5), rc * .92)))

    def haunch():
        d.form(s.limb((X(hx + rh * .2), Y(.6 + d.hind * .4), e), (X(hx + rh * 1.7), Y(.6 + d.hind * .4), e)), (0, .62, 1))
        d.form(s.blob(X(hx), Y(rh * .8 + d.hind * .4), rh * 1.05, rh * .85), (.14, .6, .88))

    def tail():
        t = k.tail[1][2]
        d.form(s.limb((X(hx - rh * .8), Y(1.6 * z + d.hind * .4), t * .8), (X(hx - rh * 1.6), Y(.8 + d.hind * .4), t), (X(hx - rh * 1.6 - 2.6 * z), Y(.6 + d.hind * .4), t * .8)), (.2, .55, .85))

    if d.away:
        d.head(), paws(True), paws(False), trunk(), haunch(), tail()
    else:
        tail(), paws(True), trunk(), haunch(), paws(False), d.head()


def draw(row, act, i, age, coat):
    n, k = CELLS[age], AGES[age]
    s = Stage(n, {32: 27, 48: 39, 72: 61}[n])
    d = Dog(s, row, k, pose(k, age, act, i) if act not in ('sit', 'sleep', 'fallen') else Pose(k), coat)
    if act == 'sit':
        seated(d, i)
    elif act == 'sleep':
        curled(d, i)
    elif act == 'fallen':
        fallen(d)
    else:
        standing(d)
    return s.done()
