"""The fox beside the hero, at its five ages: a cub all ears and brush, a young one all legs, a fox, an old hand with a scar and a very calm look, and
the fox of seven tails, a cold flame at the end of each. It is the wild one (fox.py) come nearer: the dog's bones (pet_dog.py) under a lighter build,
black stockings, a brush as long as its back, its heads by hand. It never let anyone put a collar on it: what it wears at the fifth it chose.

Painted once in three matters (hide, stockings, pale fur); each coat says what these are. `python pet_fox.py OUT.png [age ...]`: every frame, large."""
import numpy as np
from beasts import Stage, bound, marked, trot
from pet_dog import Age, Dog, Pose, beside, by, faced, seated, standing, swung
from kit import *

CELLS, COATS = (32, 48, 48, 72, 96), ('red', 'silver', 'snow')
STRIDES = (4.75, 5, 5, 5.5, 6)  # none under 4.75: at the hero's own pace its feet would slide (Gait.MAX_FPS)
MORE = (('dead', 2, 1, True),)  # what it plays (`play_dead`): flat on its side, and one eye that comes open to see who is looking
FLOOR = {32: 27, 48: 39, 72: 61, 96: 83}
BODY = {3: (29, 50), 4: (38, 60)}  # without all of its tails (pets.py)

HIDE, SOCK, PALE = 'rust', 'cocoa', 'plaster'  # what stands for the three while one draws
FUR = {
    'red': {HIDE: (('rust', 0), ('tile', 1), ('flame', 0), ('tile', 3), ('tile', 4), ('tile', 5)), SOCK: (('cocoa', 0), ('cocoa', 0), ('cocoa', 0), ('cocoa', 1), ('cocoa', 2)),
            PALE: (('plaster', 0), ('plaster', 1), ('plaster', 2), ('plaster', 3), ('plaster', 4), ('plaster', 5)), 'eye': C('amber', 4), 'scar': C('ivory', 3)},
    'silver': {HIDE: (('jet', 0), ('blackiron', 0), ('blackiron', 1), ('blackiron', 2), ('blackiron', 3), ('blackiron', 4)), SOCK: (('jet', 0), ('jet', 0), ('blackiron', 0), ('blackiron', 1), ('blackiron', 2)),
               PALE: (('blackiron', 2), ('blackiron', 3), ('blackiron', 4), ('silver', 2), ('silver', 3), ('silver', 4)), 'eye': C('amber', 4), 'scar': C('silver', 2)},
    'snow': {HIDE: (('frost', 2), ('frost', 3), ('snowfield', 2), ('snowfield', 3), ('silver', 4), ('ice', 5)), SOCK: (('frost', 1), ('frost', 2), ('frost', 3), ('frost', 3), ('frost', 4)),
             PALE: (('frost', 2), ('frost', 3), ('snowfield', 2), ('snowfield', 3), ('silver', 4), ('ice', 5)), 'eye': C('soul', 1), 'scar': C('earth', 3)},
}
# The letters of its heads: 0-5 its hide, a-f its pale fur, u v x its ears' black, k a line, o an eye, n N its nose, r R w its mouth, s its scar.
KEY = {**{str(t): C(HIDE, t) for t in range(6)}, **{ch: C(PALE, t) for t, ch in enumerate('abcdef')}, **{ch: C(SOCK, t) for t, ch in enumerate('uvx')},
       'k': INK, 'n': INK, 'N': C('jet', 3), 'r': C('wine', 3), 'R': C('wine', 1), 'w': C('ivory', 4), }

CUB = faced('''
.u.......u...
.uu.....uu...
.4dv...vd3...
.4ddv.4dd3...
.44d4444d3...
.444454433...
.44k4554k3...
f44k4554k33..
fff44555eenn.
.fffeeeeddn..
...eeeeed....''', '''
.u.......u...
.uu.....uu...
.4uv...uu3...
.44uv.4uu3...
.444444433...
.444444333...
.444443333...
.444433333...
.344333332n..
..33333332...
...3333222...''', (4, 7),
            shut=[(3, 6, '4'), (8, 6, '3'), (2, 7, 'kk'), (8, 7, 'kk')],
            meek=[(1, 0, ' '), (9, 0, ' '), (3, 6, '4'), (8, 6, '3'), (3, 7, 'o'), (8, 7, 'o')],
            snarl=[(1, 0, ' '), (9, 0, ' '), (2, 5, 'kk4'), (3, 6, 'ok'), (7, 5, '4kk'), (7, 6, 'ko'), (3, 7, '4'), (8, 7, '3'), (6, 10, 'kwk')],
            bite=[(1, 0, ' '), (9, 0, ' '), (2, 5, 'kk4'), (3, 6, 'ok'), (7, 5, '4kk'), (7, 6, 'ko'), (3, 7, '4'), (8, 7, '3'), (6, 9, 'wrRw'), (5, 10, 'erRrd'), (6, 11, 'ddd')],
            glad=[(2, 6, '4kk'), (7, 6, 'kk3'), (3, 7, '44'), (7, 7, '43'), (5, 10, 'erre')])
YOUNG = faced('''
.u......u.......
.uu.....uu......
.uuv...uuv......
.4dv...u4v......
.4ddv.u4d3......
.44dd444d3......
.444d4544d3.....
.444444543......
.4444445443.....
f44kk4454kk3....
fff4ok4454ok33..
.fff444455443333.
..fffff44eedddddn
...ffffeeeeeddnn
....ffeeeccccc..
.....eeeeed.....''', '''
.u......u.......
.uu.....uu......
.uuv...uuu......
.4uv...uuv......
.4uuv.uuu3......
.44uv444v3......
.44444444433....
.44444444333....
.444444443333...
.3444444333333..
.3344443333333..
..33333333332nn.
...333333332222.
....3333333.....
.....333322.....''', (6, 11),
              shut=[(3, 9, '44'), (9, 9, '44'), (3, 10, 'kkk'), (10, 10, 'kk')],
              meek=[(1, 0, ' '), (8, 0, ' '), (3, 9, '44'), (9, 9, '44')],
              snarl=[(1, 0, ' '), (8, 0, ' '), (2, 8, 'kk'), (3, 9, '4kk'), (4, 10, 'ok'), (9, 9, 'kk'), (11, 8, 'k'), (9, 14, 'kwkwk'), (6, 15, 'eeedd')],
              bite=[(1, 0, ' '), (8, 0, ' '), (2, 8, 'kk'), (3, 9, '4kk'), (4, 10, 'ok'), (9, 9, 'kk'), (11, 8, 'k'), (9, 13, 'wrrwr'), (8, 14, 'kRRrrr'), (6, 15, 'eekRRrw'), (7, 16, 'eeddd')],
              glad=[(3, 9, '4kk'), (3, 10, '444'), (9, 9, 'kk4'), (10, 10, '43'), (8, 14, 'krrrr'), (7, 15, 'edd')])
FOX = faced('''
..u.....u.........
..uu....uu........
..4dv..u4dv.......
.44ddv.44d3.......
.444d4444d3.......
.44444544433......
.444444544433.....
f44kk44544kk3.....
ff44ok4544ok4.....
.fff44445544433...
..fff44445543333nn
...ffffeeeedddddnn
....fffeeeccccc...
.....eeeeedd......''', '''
..u.....u.........
..uu....uu........
..4uv..u4uv.......
.44uvv.44uv.......
.444v4443vv.......
.44444443333......
.444444433333.....
.4444444333333....
.34444443333333...
.334444333333332..
..3333333333222nn.
...333333332222...
....3333332.......
.....33322........''', (6, 9),
            shut=[(3, 7, '44'), (10, 7, '44'), (3, 8, 'kkk'), (10, 8, 'kk')],
            meek=[(2, 0, ' '), (8, 0, ' '), (3, 7, '44'), (10, 7, '44')],
            snarl=[(2, 0, ' '), (8, 0, ' '), (2, 6, 'kk'), (3, 7, '4kk'), (4, 8, 'ok'), (10, 7, 'kk'), (12, 6, 'k'), (10, 12, 'kwkwk'), (8, 13, 'eedd')],
            bite=[(2, 0, ' '), (8, 0, ' '), (2, 6, 'kk'), (3, 7, '4kk'), (4, 8, 'ok'), (10, 7, 'kk'), (12, 6, 'k'), (10, 11, 'wrrwrw'), (9, 12, 'kRRrrr'), (7, 13, 'eekRRrrw'), (8, 14, 'eedddd')],
            glad=[(3, 7, '4kk'), (4, 8, '44'), (10, 7, 'kk'), (10, 8, '44'), (9, 12, 'krrrr'), (8, 13, 'eedd')])
SLY = faced('''
...u.......u.........
...uu.....uuv........
..4.v.....u4v........
..4dvv...u4dv........
..44ddv..44dd3.......
.444ddv.444dd3.......
.4444d44454dd33......
.444s4444544433......
.4444s4444544433.....
f44kkksk44544kk......
ff444oks44544ok3.....
fff44444s44554443....
ffff44444445544433...
.ffffff44444554443nnn
ffffffffeeeeeedddddnn
..ffffffeeeeccccccc..
.fff.ffeeeeeeeddd....
.......fffeeeed......''', '''
...u.......u.........
...uu.....uuv........
..4.v.....uuv........
..4uvv...uuuv........
..44uuv..4uuv3.......
.4444uv.444uv3.......
.4444444444vv33......
.4444444444333333....
.44444444443333333...
.444444444433333333..
.3444444444333333333.
.3344444443333333333..
ff344444433333333322nn
.fff33333333333332222n
..ff333333333333322...
.....333333333322.....
.......33333322.......''', (8, 11),
            shut=[(3, 9, '444s4'), (13, 9, '44'), (4, 10, 'kkks'), (13, 10, 'kk')],
            meek=[(3, 9, '444s4'), (13, 9, '44'), (4, 10, 'kos')],
            snarl=[(2, 8, 'kkk'), (3, 9, '44kkk'), (5, 10, 'oks'), (13, 9, 'kk'), (14, 8, 'kk'), (13, 10, 'ko'), (12, 15, 'kwkwkkw'), (11, 16, 'eedddd')],
            bite=[(2, 8, 'kkk'), (3, 9, '44kkk'), (5, 10, 'oks'), (13, 9, 'kk'), (14, 8, 'kk'), (13, 10, 'ko'), (12, 14, 'wrrrrwrw'), (11, 15, 'kRRRrrrr '), (9, 16, 'eekkRRrrw'), (10, 17, 'eedddddd')],
            glad=[(4, 9, '4kks4'), (4, 10, '4444s'), (13, 9, 'kk'), (13, 10, '44'), (12, 15, 'krrrrr'), (11, 16, 'eeddd')])
MANY = faced('''
..u.........u..........
..uu.......uu..........
..uuv......uuv.........
..4dvv....uu4v.........
..4ddv....u4dv.........
..44ddv..444dd3........
..444dv..444dd3........
.4444ddv4f44dd3........
.44444d44f5444d33......
.44444444ff544433......
.444444444f5444433.....
f444kkk4444f54kkk......
ff44okkkk44454kkok3....
fff44444444445544443...
ffff444444444554444433..
.ffffff44444445544443nnn
fffffffffeeeeeeedddddnnn
..ffffffffeeeeccccccccc.
ffff.fffffeeeeeeeeddd...
.....ffffffeeeeedd......''', '''
..u.........u..........
..uu.......uu..........
..uuv......uuv.........
..4uvv....uuuv.........
..4uuv....uuuv.........
..44uuv..44uuv3........
..444uv..444uv3........
.44444v44444uv3........
.4444444444444333......
.44444444444443333.....
.444444444444433333....
.3444444444444333333...
.34444444444443333333..
.334444444444333333333.
.333444444443333333333..
fff3344444433333333322nn
.ffff333333333333332222n
...fff3333333333333222..
.ffff.33333333333222....
.......33333333222......''', (9, 13),
            shut=[(4, 11, '444'), (14, 11, '444'), (4, 12, 'kkkk4'), (14, 12, 'kkk4')],
            meek=[(4, 11, '444'), (14, 11, '444')],
            snarl=[(2, 10, 'kkk'), (3, 11, '4kkkk'), (5, 12, 'okkk'), (15, 10, 'kk'), (13, 11, 'kkk'), (15, 12, 'ko'), (13, 17, 'kwkkwkkwk'), (11, 18, 'eeeedddd')],
            bite=[(2, 10, 'kkk'), (3, 11, '4kkkk'), (5, 12, 'okkk'), (15, 10, 'kk'), (13, 11, 'kkk'), (15, 12, 'ko'), (13, 16, 'wrrrrrwrw'), (12, 17, 'kRRRRrrrr '), (11, 18, 'ekkRRRrrw'), (11, 19, 'eedddddd')],
            glad=[(4, 11, '4kkk4'), (4, 12, '44444'), (14, 11, 'kkk'), (14, 12, '4444'), (13, 17, 'krrrrrr'), (12, 18, 'eeedddd')])
HEADS = (CUB, YOUNG, FOX, SLY, MANY)
TONGUE = ((7, 9, 'rr'), (8, 10, 'r')), ((10, 13, 'rrr'), (11, 14, 'rr')), ((11, 11, 'rrr'), (12, 12, 'rr')), ((14, 14, 'rrrr'), (15, 15, 'rrr')), ((16, 16, 'rrrrr'), (17, 17, 'rrr'))
EYE = ('ko', (2, 7)), ('ooo', (3, 9)), ('ooo', (3, 7)), ('oooo', (3, 9)), ('oooo', (4, 11))
for heads, tongue, eye in zip(HEADS, TONGUE, EYE):  # what it is when it plays dead: its tongue out, then an eye to see whether one believes it
    heads['gone'] = marked(heads, shut=tongue)['shut']
    look, (x, y) = eye
    heads['peeps'] = marked(heads, gone=[(x, y, look), (x, y + 1, 'k' + 'ok'[len(look) == 2] + 'kk'[:len(look) - 2])])['gone']


# ---------------------------------------------------------------- the bodies: across from the middle, up from the ground (pet_dog.Age)

AGES = (
    Age(hip=(-3.4, 5.2), sho=(1, 5.4), head=(2.4, 8.4), round=(2.4, 2.1, 2.4), neck=(1.9, 1.7), leg=(1.2, .95, .95), paw=.8, deep=1, side=(1.5, 1), z=.42, spring=4,
        tail=((-5, 5.8, 1), (-7.6, 6.4, 2.1), (-10, 8.2, 2.5), (-11.4, 10.8, 1.9), (-11.6, 13, .7))),
    Age(hip=(-5.8, 12.4), sho=(2.4, 12.8), head=(5, 16.8), round=(2.3, 1.7, 2.5), neck=(2.1, 1.8), leg=(1.35, .9, .85), paw=.9, deep=1.6, side=(1.8, 1.4), z=.85, spring=5,
        tail=((-7.8, 13, 1), (-11, 12, 1.9), (-14.4, 10.4, 2.4), (-17.6, 9.8, 1.8), (-19.4, 10.4, .6))),
    Age(hip=(-5.8, 10.8), sho=(3.6, 11), head=(7, 15), round=(2.9, 2.6, 3.5), neck=(2.9, 2.5), leg=(1.6, 1.1, 1), paw=1.1, deep=2, side=(2.1, 1.8), z=.95, spring=5,
        tail=((-8, 11.4, 1.3), (-11.2, 10.8, 2.8), (-14.8, 9, 3.4), (-18, 7.8, 2.6), (-20.2, 8, .8))),
    Age(hip=(-8, 14.2), sho=(5.6, 14.8), head=(10.4, 19.6), round=(4, 3.6, 5.3), neck=(4.8, 4.1), leg=(2.2, 1.5, 1.3), paw=1.5, deep=2, side=(2.6, 2), z=1.2, spring=4,
        tail=((-11, 15.2, 1.7), (-15.4, 14.6, 3.6), (-20.8, 12.2, 4.6), (-26, 10, 3.6), (-29.6, 10, 1.1))),
    Age(hip=(-.6, 18.6), sho=(16, 19.2), head=(22.4, 26.6), round=(4.6, 4, 6), neck=(5.2, 4.4), leg=(2.5, 1.7, 1.45), paw=1.8, deep=2.4, side=(3, 2.2), z=1.4, spring=4,
        tail=((-4, 20.2, 1.7), (-26, 19, 3))),
)
# Its tails, by age: how far each stands from lying straight behind it, in degrees, how long it is and how thick. The second one of a grown fox is a
# little one yet, beside its brush; the last one's are a fan.
FAN = {2: ((64, 11, .6),),
       3: ((6, 25, 1.05), (38, 28, 1.1), (71, 27, 1)),
       4: ((-15, 35, 1), (5, 36, 1), (24, 41, 1), (41, 43, 1), (57, 43.5, 1), (73, 43, 1), (90, 39, .95))}
NEST = 1.02, -6, 0
BEHIND = {2: (), 3: (1,), 4: (1, 3, 5)}  # those of them that show between the others
ALIGHT = {2: (), 3: (2,), 4: range(7)}  # and those that have caught: the first of them, then all


def pose(k, age, act, i):
    """As the dog's, but lighter: it goes low and springs high, and its brush says the rest. All in the grown fox's pixels, scaled by `k.z`."""
    z, p = k.z, Pose(k)
    if act == 'walk':
        d = STRIDES[age] / z
        if age == 0:  # it bounds after them
            hind, fore = bound(i, d), bound(i + 3, d)
            up, tip = (0, .8, 1.8, .6, 0, 1.2)[i] / z, (.4, 1.2, .6, -.6, -1, -.2)[i] / z
            return p.move(k, (0, (up - tip) * .7), (0, (up + tip) * .7), (.4, up * .6 + tip * .8), (-1, 1.4 - up * .5), [fore, (fore[0] + 1, fore[1]), hind, (hind[0] + 1, hind[1])])
        high = (0, 3, 2.8, 3.4, 4)[age] / z
        feet = trot(i, d, high), trot(i + 3, d, high), trot(i + 3, d, high * .8), trot(i, d, high * .8)
        steps = [(x + under, y) for (x, y), under in zip(feet, (.5, .1, 1.7, -1.1))]
        bob, lag = (0, 1, .4, 0, 1, .4)[i], (0, .6, 1, 0, .6, 1)[i]
        return p.move(k, (0, bob * .5), (0, bob), (1, bob * .7 - 1.6), (-lag * .6, 1.6 - lag * 1.6), steps)
    if act == 'windup':  # down on its elbows, its rump up: a mouse has been heard under the snow
        return p.move(k, (-1.4 - i * .6, .2 - i * .6), (-1.6 - i, -3.6 - i * .6), (-1.2 - i, -5.4 - i * .8), (-1, 3 + i * 1.4), ((4.4, 0), (3.4, 0), (-1.4, 0), (1, 0)), 'snarl')
    if act == 'attack':  # up, and down on it nose first
        return p.move(k, *(((-.6, 1.6), (1.4, 2.2), (2.6, 1.4), (-2, 5), ((6.4, 6.4), (4.4, 5), (-6, 3), (-4.4, 1.4)), 'bite', 1.6, 4.6 * z),
                           ((-.4, 2.4), (1.2, -1.4), (1.6, -3.2), (1, 7), ((4.6, 0), (3, 0), (-3, 1.4), (1, 3)), 'bite', 2.4),
                           ((-.6, .2), (-1, .4), (-1.4, 1), (2, 3), ((1.4, 0), (.4, 0), (-1, 0), (1, 0)), 'snarl', .6))[i])
    if act == 'joy':
        up = k.spring
        return p.move(k, *(((0, 1.2), (.6, -4), (1.2, -4.6), (2.6, 6), ((5.4, 0), (4.4, 0), (-.6, 0), (1, 0)), 'glad'),
                           ((0, 1), (.4, 1.6), (1, 2), (-1, 6), ((4, 5), (3, 6), (-3, 3), (-1.4, 4)), 'glad', 0, up),
                           ((-.6, 0), (-1, 2.4), (-1.4, 3.6), (3, 6), ((3, 4), (2, 5.4), (.6, 0), (1.6, 0)), 'glad', 0, up * .3),
                           ((0, 1), (.4, -1.4), (.6, -1.6), (-1, 5), ((1.6, 0), (.8, 0), (-1, 0), (.6, 0)), 'calm'))[i])
    b, sway = (0, .5, 1, .5)[i] * min(1, z), (0, 1, 1.6, .8)[i]
    p.sho, p.head, p.tail = by(k.sho, 0, b * .7), by(k.head, 0, b), swung(k.tail, -sway * .3, sway)
    return p


FANS = {'idle': (1, 0, 2.4), 'walk': (.95, 0, 3), 'windup': (1.1, 4, 1), 'attack': (.6, -4, 2), 'joy': (1, 4, 4), 'sit': (.84, 2, 2.4)}  # how open the seven are, how high the lowest stands, how much they stir


class Fox(Dog):
    """One frame of it, by the dog's own steps (`standing`, `seated`); what is a fox's is here."""

    def __init__(self, s, row, k, p, coat, act, i):
        self.s, self.k, self.p, self.coat, self.away, self.act, self.i, self.age = s, k, p, coat, row == 1, act, i, AGES.index(k)
        self.ramp, self.tone = HIDE, (4, 4, 3, 2)
        self.fore, self.hind = (k.deep + .6, 0) if self.away else (0, k.deep)
        self.body = self.neck = self.skull = np.zeros((s.n, s.n), bool)
        self.front = self.body
        self.fires, self.under = [], []

    def turned(self, m, matter):
        """What of its hide is of another matter: the same light on it."""
        c = self.s.c
        c.c = np.where(m & (c.c // 8 == RAMP[HIDE]), RAMP[matter] * 8 + c.c % 8, c.c)

    def foot(self, leg, px, py, far):
        """A leg black from the joint down, and its small neat paw."""
        s, e, z = self.s, self.k.leg[2], self.k.z
        paw = s.limb((px, py - .5, e * .9), (px + self.k.paw, py - .5, e * .8))
        s.c.shade(grow(leg | paw) & ~(leg | paw), -1)
        self.front = leg  # the last one laid is the near foreleg
        self.form(leg, (.12, .5, .8), far, 0)
        self.form(paw, (.2, .7, 1), far, 0)
        self.turned((leg | paw) & (s.y + (s.x - px) * .5 > py - max(2.2, 4.8 * z)), SOCK)
        self.under.append((paw, far))

    def brush(self, pts, low=0, before=1, ringed=False):
        """A tail: narrow where it starts, full towards its end, the last of it pale and cut slantwise. `ringed`: with a gold ring on it, and a red thread
        under the ring: nobody ever put a collar on it, this it chose."""
        s = self.s
        way = [(max(x, r + 2.4), y, r) for x, y, r in curve([(self.x(x), self.y(y), r) for x, y, r in pts])]  # it bends before the edge of its cell
        m = s.limb(*way)
        self.form(m, (.2, .56, .86), low, before)
        near = np.argmin([(s.x - x) ** 2 + (s.y - y) ** 2 for x, y, _ in way], 0) / (len(way) - 1)
        tip = m & (near + .035 * ((s.x.astype(int) + s.y.astype(int)) % 3 - 1) > .7)
        self.turned(tip, PALE)
        s.c.shade(tip, 1)
        for on, off, ramp in ((.345, .05, 'umber'), (.345, .028, 'gilt')) if ringed else ():
            band = m & (abs(near - on) <= off)
            s.form(band, ramp, (4, 3, 2, 1), (.2, .55, .85), 0)
            s.hand |= band
        return m, tip, way[-1]

    def tail(self, pts=None):
        round_it = self.act == 'sit' and not self.away and self.age < 4  # it lays one round its feet once it is down (`wrapped`)
        if self.age > 1:
            self.tails(pts and (pts[0][0], pts[0][1] + 1), 1 if round_it and self.age == 3 else 0)
        if self.age < 3 and not round_it:
            self.brush(pts or [(x, y + self.hind * .6, r) for x, y, r in self.p.tail])

    def tails(self, root=None, first=0):
        """A fan of them, from the `first`: each goes its own way, curled up at its end, and those that have caught have a cold fire there."""
        p, i, fan = self.p, self.i, FAN[self.age]
        root = root or (p.tail[0][0], p.tail[0][1] + self.hind * .6)
        shut, lift, wave = p.fan
        if self.age == 3 and self.act == 'sit':
            lift -= 16  # clear of its ears
        for j in sorted(range(first, len(fan)), key=lambda j: (j not in BEHIND[self.age], -fan[j][0])):
            lean, long, thick = fan[j]
            a = np.radians(lift + lean * shut + wave * np.sin(i * np.pi / 2 + j * 1.1))
            bend, curl = (.55 + .008 * lean if self.age < 4 else .42) * min(1, shut * 1.4), (.3 if self.age < 4 else .12) * min(1, shut)
            pts = []
            for t, r in ((0, 1.6), (.24, 2.2), (.48, 3.1), (.72, 3.5), (.9, 2.3), (1, .8)):
                turn = a + bend * (t - .5) + curl * t ** 3
                pts.append((root[0] - np.cos(turn) * long * t, max(root[1] + np.sin(turn) * long * t * (.62 if self.act == 'sleep' else 1), r - 1), r * thick))
            end = self.brush(pts, j in BEHIND[self.age], 2, self.age == 4 and j == 4)[2]
            if j in ALIGHT[self.age]:
                self.fires.append((*end[:2], j))

    def flame(self, x, y, j):
        """A tongue of it, four pictures to a wave, over the line round the fox: it is light, not a thing."""
        c, beat = self.s.c, self.i + j * 1.7
        r, high = (2.9, 11) if self.age == 3 else (2.4, 9) if j > 2 else (2.2, 7.6)  # shorter where they stand one over the other
        high += 1.2 * np.sin(beat * np.pi / 2)
        for up in range(-2, int(high) + 1):
            t = (up + 2) / (high + 2)
            half = r * np.sin(np.pi * (.26 + .74 * t)) ** .9
            mid = x + t * t * 1.6 + 1.5 * t * np.sin(beat * np.pi / 2 - t * 3.4)
            for at in range(int(np.ceil(mid - half)), int(np.floor(mid + half)) + 1):
                u = abs(at - mid) / max(half, .1) + .5 * t
                self.spark(at, round(y - up), 4 if u < .5 else 3 if u < .85 else 2 if u < 1.2 else 1)
        if round(beat) % 4 == 1:  # a spark off it
            self.spark(round(x + 1), round(y - high - 2), 2)

    def spark(self, x, y, tone):
        c = self.s.c
        if 0 < x < self.s.n - 1 and 0 < y < self.s.n - 1 and not self.skull[y, x]:
            c.dot(x, y, C('soul', tone))
            c.glow[y, x] = C('soul', tone)

    def lights(self):
        for one in self.fires:
            self.flame(*one)
        if self.age < 4 or not self.fires:
            return
        for paw, far in self.under:  # and under its feet, which leave it on the ground (fox.gd)
            for y, x in zip(*np.nonzero(paw & ~move(paw, 0, -1))):
                if self.s.c.c[y, x] // 8 == RAMP[SOCK]:
                    self.spark(x, y, 1 if far else 2)

    def trunk(self, *pts):
        s = self.s
        pts = [(self.x(x), self.y(y), r) for x, y, r in pts]
        self.body, self.back = s.limb(*pts), pts
        self.form(self.body)

    def dressed(self):
        pass

    def head(self):
        s, k, z = self.s, self.k, self.k.z
        nx, ny = self.x(self.p.head[0]), self.y(self.p.head[1] + self.fore * .8)
        sx, sy = self.x(self.p.sho[0]), self.y(self.p.sho[1] + self.fore * .6)
        n = s.limb((sx + .8 * z, sy - .6 * z, k.neck[0]), (nx, ny, k.neck[1]))
        self.form(n, (.25, .55, .85), 0, 0)
        if not self.away:  # its shirt front, from its throat to its chest
            r = k.round[2]
            m = s.limb((nx + .4 * z, ny, k.neck[1] * .8), (sx + r * .7, sy - r * .2, r * .5), (sx + r * .62, sy + r * .55, max(.5, r * .16))) & (n | self.body)
            self.form(m, (.3, .62, .9), 0, 0)
            self.turned(m, PALE)
            s.c.shade(m, 1)
        self.neck = n
        rows, (ax, ay) = HEADS[self.age]['back' if self.away else self.p.face]
        own = Cel(s.n, s.n)
        own.map(round(nx - ax), round(ny - ay), [r for r in rows.split('\n') if r.strip()], self.letters())
        self.neck, self.skull = n, own.a
        s.map(nx - ax, ny - ay, rows, self.letters(), 1)

    def letters(self):
        eye = FUR[self.coat]['eye']
        return dict(KEY, o=(eye, eye) if self.age > 2 else eye, s=FUR[self.coat]['scar'])

    def collar(self):
        pass

    def wrapped(self):
        """Sitting, its brush laid round its feet, the white of it over its toes."""
        if self.age == 4 or self.away:
            return
        k, z = self.k, self.k.z
        rh, r = k.round[0], max(q for _, _, q in k.tail)
        x0, x1 = self.p.sho[0] - (k.sho[0] - k.hip[0]) * .62 - rh, self.p.sho[0] + 1.2 * z + k.paw + 1
        stir = (0, .3, .6, .3)[self.i] * z
        self.brush([(x0 + .4, 2.6 * z, .9), (x0 + 1.4 * z, r * .8, r * .72), (mix(x0, x1, .5), r * .62, r * .9), (x1 - .8 * z, r * .7, r * .8), (x1 + 1.4 * z, r * .8 + stir, .7)])

    def laid(self, at, face, over=False):
        """Its head where one says, its chin on the ground; `over`: thrown back, its chin to the sky."""
        s = self.s
        rows, (ax, ay) = HEADS[self.age]['back' if self.away and not over else face]
        rows = [r for r in rows.split('\n') if r.strip()][::-1 if over else 1]
        below = ay if over else len(rows) - 1 - ay
        ay = len(rows) - 1 - below
        x, y = self.x(at[0]) - ax, self.y(at[1] + below) - ay
        s.map(x, y, rows, self.letters(), 1)
        self.skull = s.hand.copy()


def mix(a, b, t):
    return a + (b - a) * t


def curled(d, i):
    """Asleep in a ring, its nose under its brush; its side goes up, and down."""
    s, k, z = d.s, d.k, d.k.z
    rh, rw, rc = k.round
    w, up, r = (k.sho[0] - k.hip[0]) * .5 + rh * .5, i * min(1, z), max(q for _, _, q in k.tail)
    d.p.dx = 0

    def body():
        d.form(s.limb((d.x(-w), d.y(rh * .6), rh * .6), (d.x(w), d.y(rc * .6), rc * .6)))
        d.trunk((-w, rh, rh), (-w * .2, rc * 1.2 + up, rc), (w * .8, rc + up, rc * .86))
        d.form(s.blob(d.x(-w * .8), d.y(rh * 1.02), rh * 1.2, rh * 1.02), (.14, .6, .88))

    lie = [(-w - rh * .5, rh * 1.1, 1.1 * min(1, z)), (-w - rh * .3, r * .8, r * .8), (-w * .3, r * .55, r * .95), (w * .5, r * .55, r), (w * 1.1, r * .8, r * .7), (w * 1.1 + r * .9, r * 1.1, .7)]
    if d.age > 1:  # the others lie about it like the leaves of a flower
        d.p.fan = NEST
        d.tails((-w * .9, rh * .8 + up * .4))
    if d.away:
        d.laid((w * .8, 1), 'shut'), body()
    else:
        body(), d.laid((w * .8 + 1, .4), 'shut')
    d.brush(lie, 0, 2)


def fallen(d):
    """Out of the fight: flat on its belly, its ears down, its chin on the ground, looking up at one."""
    s, k, z = d.s, d.k, d.k.z
    rh, rw, rc = k.round
    hx, sx, e, r = k.hip[0] + .6 * z, k.sho[0] - .6 * z, k.leg[2], max(q for _, _, q in k.tail)

    def paws(far):
        x, y = sx + (7.4 - far * 1.4) * z, (k.side[1] * .8 if far else 0) + d.fore
        d.foot(s.limb((d.x(sx + 1), d.y(1.4 * z + y), k.leg[1]), (d.x(x), d.y(.6 + y), e)), d.x(x), d.y(y), far)

    def trunk():
        d.trunk((hx, rh * .86 + d.hind * .5, rh), ((hx + sx) / 2, rw * .9, rw), (sx, rc * .78 + d.fore * .5, rc * .92))

    def haunch():
        d.foot(s.limb((d.x(hx + rh * .2), d.y(.6 + d.hind * .4), e), (d.x(hx + rh * 1.7), d.y(.6 + d.hind * .4), e)), d.x(hx + rh * 1.7), d.y(d.hind * .4), False)
        d.form(s.blob(d.x(hx), d.y(rh * .8 + d.hind * .4), rh * 1.05, rh * .85), (.14, .6, .88))

    def tail():
        if d.age > 2:
            d.p.fan = .2, -3, 0
            d.tails((hx - rh * .7, rh * .7))
            return d.fires.clear()  # they are out, till it is up again
        d.brush([(hx - rh * .7, 1.8 * z, 1), (hx - rh * 1.6, r * .6, r * .7), (hx - rh * 1.6 - 4 * z, r * .5, r * .9), (hx - rh * 1.6 - 8 * z, r * .5, r * .7), (hx - rh * 1.6 - 11 * z, .6, .7)])

    at = k.head[0] + .8 * z, 0
    if d.away:
        d.laid((at[0], 1.4 * z), 'meek'), paws(True), paws(False), trunk(), haunch(), tail()
    else:
        tail(), paws(True), trunk(), haunch(), paws(False), d.laid(at, 'meek')


def played(d, i):
    """Dead, says it: on its back, its legs in the air, its tongue out. The second frame has an eye open."""
    s, k, z = d.s, d.k, d.k.z
    rh, rw, rc = k.round
    hx, sx, r = k.hip[0] + 1.4 * z, k.sho[0] + .4 * z, max(q for _, _, q in k.tail)
    calm, (ax, _) = HEADS[d.age]['calm']
    chin = sx + rc * .9 + ax
    d.p.dx = min(0, s.n - 3 - s.mid - chin - max(map(len, calm.split('\n'))) + ax)  # room for its nose
    if d.age > 2:
        d.p.fan = .24, -3, 0
        d.tails((hx - rh * .7, rh * .7))
    else:
        d.brush([(hx - rh * .7, 1.8 * z, 1), (hx - rh * 1.6, r * .6, r * .7), (hx - rh * 1.6 - 4 * z, r * .5, r * .9), (hx - rh * 1.6 - 8 * z, r * .5, r * .7), (hx - rh * 1.6 - 11 * z, .6, .7)])

    def leg(x, y, front, far):
        a, b, e = k.leg
        tall, lean = (k.hip[1] if not front else k.sho[1]) * .72, (1.2 if front else -1.2) * z + far * 1.6 * z
        knee = x + lean * .3 + (1. if front else -1.) * z, y + tall * .5
        foot = x + lean, y + tall
        m = s.limb((d.x(x), d.y(y), a * 1.2), (d.x(knee[0]), d.y(knee[1]), b), (d.x(foot[0]), d.y(foot[1]), e))
        m |= s.limb((d.x(foot[0]), d.y(foot[1]), e * .9), (d.x(foot[0] + (2 if front else -1.6) * z * .8), d.y(foot[1] - 1.4 * z), e * .8))  # its paws hang
        d.form(m, (.12, .5, .8), far, 1)
        d.turned(m & (s.y < d.y(y + tall * .42)), SOCK)

    leg(hx + .6 * z, rh, False, 1), leg(sx + .6 * z, rc, True, 1)
    d.trunk((hx, rh * .95, rh), ((hx + sx) / 2, rw * 1.05, rw * 1.05), (sx, rc * .92, rc * .95))
    d.turned(d.body & (s.y < d.y(rc * 1.1)), PALE)  # its belly to the sky
    leg(hx - .8 * z, rh, False, 0), leg(sx - 1 * z, rc, True, 0)
    n = s.limb((d.x(sx + rc * .5), d.y(rc * .8), k.neck[0] * .9), (d.x(sx + rc * 1.5), d.y(rc * .9), k.neck[1] * .9))
    d.form(n, (.25, .55, .85), 0, 0)
    d.turned(n & (s.y < d.y(rc * .7)), PALE)
    d.neck = n
    d.laid((chin, 0), ('gone', 'peeps')[i], True)


def curve(pts, per=6):
    """A smooth way through (x, y, thickness)."""
    p, out = np.array([pts[0], *pts, pts[-1]], float), []
    for a, b, c, d in zip(p, p[1:], p[2:], p[3:]):
        out += [tuple(b + .5 * t * (c - a + t * (2 * a - 5 * b + 4 * c - d + t * (3 * (b - c) + d - a)))) for t in np.arange(per) / per]
    return [(x, y, max(.4, r)) for x, y, r in out + [tuple(p[-1])]]


def draw(row, act, i, age, coat):
    n, k = CELLS[age], AGES[age]
    s = Stage(n, FLOOR[n])
    d = Fox(s, row, k, pose(k, age, act, i) if act not in ('sit', 'sleep', 'fallen', 'dead') else Pose(k), coat, act, i)
    d.p.fan = FANS.get(act, (1, 0, 0))
    if act == 'sit':
        seated(d, i)
        d.wrapped()
    elif act == 'sleep':
        curled(d, i)
    elif act == 'fallen':
        fallen(d)
    elif act == 'dead':
        played(d, i)
    else:
        standing(d)
    c = s.c
    c.c = np.where(~c.a & (beside(c.a) > 3), move(c.c, 0, 1), c.c)  # no pinhole where two limbs meet
    if coat == 'silver':  # its hair is white at the tips: a line of light on whatever of it looks up, and it is seen by night too
        c.c = np.where(c.a & ~move(c.a, 0, 1) & (c.c // 8 == RAMP[HIDE]) & ~d.skull, C(PALE, 3), c.c)
    c = s.done()
    d.lights()
    for _ in range(2):  # nor a bright one between a leg and the tail, nor a nick in the line of its back
        c.c = np.where(~c.a & (beside(c.a) > 2), INK, c.c)
    was = c.c.copy()
    for matter in (HIDE, SOCK, PALE):
        for t, own in enumerate(FUR[coat][matter]):
            c.c[was == C(matter, t)] = C(*own)
    return c


if __name__ == '__main__':
    import sys
    from pets import ACTS
    ages = [int(a) for a in sys.argv[2:]] or range(5)
    frames = [(act, i) for act, n, _, _ in ACTS + MORE for i in range(n)]
    sheets = []
    for age in ages:
        n = CELLS[age]
        wide = 1440 // (3 * n)
        for coat in COATS[:1 if len(ages) > 1 else 3]:
            sheet = Image.new('RGBA', (min(wide, len(frames)) * n, -(-len(frames) // wide) * 2 * n), (98, 163, 74, 255))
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
