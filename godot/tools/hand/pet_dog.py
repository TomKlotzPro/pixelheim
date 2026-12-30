"""The dog beside the hero, at its five ages: a puppy too small for its paws, a young dog all legs, a big farm dog, a guard dog with its scar and
its studded collar, the crown's own mastiff under its mantle. Drawn with the beasts' forms (beasts.py), its heads by hand."""
import numpy as np
from beasts import Stage, bound, marked, trot
from kit import *

CELLS, COATS = (32, 48, 48, 72, 72), ('fawn', 'black', 'russet')
HAIR = {'fawn': ('sand', (4, 3, 2, 1)), 'black': ('jet', (3, 2, 1, 0)), 'russet': ('russet', (5, 4, 3, 2))}
CHEST = {'russet': (.62, .1, .62, .8), 'black': (.72, -.06, .3, .46)}  # its white patch: across, down, wide, high, in depths of the chest
# The letters of a head, and the matter and the tone the first of them has: its hair from dark to light, its muzzle, its ears, the blaze between its eyes.
LETTERS = {'fawn': {'12345': ('sand', 0), 'cbaA': ('cocoa', 0), 'fEe': ('cocoa', 1), 'q': ('sand', 4)},
           'black': {'12': ('jet', 0), '345': ('jet', 1), 'cbaA': ('jet', 0), 'fEe': ('jet', 0), 'q': ('jet', 3)},
           'russet': {'12345': ('russet', 1), 'cbaA': ('plaster', 2), 'fEe': ('russet', 1), 'q': ('plaster', 5)}}


def dress(coat):
    k = {letter: C(ramp, first + n) for letters, (ramp, first) in LETTERS[coat].items() for n, letter in enumerate(letters)}
    black = coat == 'black'  # its eyes shine, or none would find them
    return dict(k, k=INK, n=INK, N=C('jet', 3), m=C('russet', 1) if coat == 'russet' else INK, o=C('amber', 2 if black else 1), O=C('amber', 3) if black else INK,
                w=C('ivory', 4), r=C('wine', 3), R=C('wine', 1), s={'fawn': C('madder', 2), 'black': C('silver', 2), 'russet': C('sand', 5)}[coat])


# ---------------------------------------------------------------- the heads: rows, and where the neck enters

def faced(calm, back, at, **marks):
    """A head, and its other faces: the pixels each changes of it (beasts.marked)."""
    heads = {'calm': (calm, at)}
    for face, own in marks.items():
        heads[face] = marked(heads, calm=own)['calm']
    return dict(heads, back=(back, at))


PUPPY = faced('''
...44444.....
.ee4444q3ee..
eeE444q333eE.
eEE444q333EEf
eEE4O3q3O3EEf
eEf443q333.Ef
.ff.4qaaNn.f.
...44aaaab...
....4bmmb....''', '''
...45554.....
.ee5554444e..
eeE45444443E.
eEE4444443EEf
eEE4444433.Ef
eEf4444333.f.
.ff.44333aN..
....33333....
.....222.....''', (4, 6),
              shut=[(4, 4, '4'), (8, 4, '3'), (4, 5, 'kk'), (7, 5, 'kk')],
              meek=[(4, 4, '4'), (8, 4, '3'), (4, 5, 'O'), (8, 5, 'O')],
              snarl=[(3, 4, 'k4'), (4, 5, 'O'), (8, 4, '3k'), (8, 5, 'O'), (4, 8, '4wkwb')],
              bite=[(3, 4, 'k4'), (4, 5, 'O'), (8, 4, '3k'), (8, 5, 'O'), (4, 8, '4wRwk'), (5, 9, 'bRrb'), (6, 10, 'bb')],
              glad=[(4, 8, '4bRrk'), (5, 9, 'bbb')])
YOUNG = faced('''
.44.............
.444............
.4ee4...eee.....
.4eee444EEEe....
..44444q3ffEe...
..4444qq33.fE...
..44kk4q3kk.f...
..444o4q3o3.....
..44444qAAAa....
...4444AAAaaaNN.
...44444Aaaaaann
....4444aaaaaaan
.....444bmmmmmm.
......44bbbbb...''', '''
.44.............
.454............
.4554...eee.....
.45554443EEe....
..45544443fEe...
..44444433.fE...
..44444333..f...
..3444433333....
..33443333aaNN..
...2333332aaann.
...32233332aaa..
....333333.a....
.....33333......
......222.......''', (5, 8),
              shut=[(4, 6, '44'), (9, 6, '33'), (4, 7, 'kk'), (9, 7, 'kk')],
              meek=[(4, 6, '44'), (9, 6, '33')],
              snarl=[(4, 6, 'k4'), (4, 7, 'ok'), (9, 6, '3k'), (9, 7, 'ko'), (11, 11, 'kkk'), (8, 12, 'bkkwwkk'), (7, 13, '4bkkwkb'), (8, 14, 'bbbbb')],
              bite=[(4, 6, 'k4'), (4, 7, 'ok'), (9, 6, '3k'), (9, 7, 'ko'), (7, 12, '4wRRRRw '), (7, 13, '4bRrrr '), (8, 14, 'bwrrw'), (9, 15, 'bbbb')],
              glad=[(8, 13, 'bRrrbb'), (8, 14, 'bbbb')])
BIG = faced('''
...44444.......
.ee4444433ee...
eeE4444q33eEE..
eEE444qq333Ef..
eEE4kk4q3kkEf..
eEf44o4q3o3f...
.ff4444qAA3f...
...44444AAAaNn.
...4444Aaaaannn
....444aaaaaan.
.....44bbmmmmm.
......4bbbbbb..''', '''
...455443......
.ee4555443ee...
eeE45444343eE..
eEE44444343eEf.
eEE44444333EEf.
eEf34444333Eff.
.ff3344333.ff..
...2334333aaaN.
...3223322.aan.
....332233.....
.....33333.....
......222......''', (5, 7),
            shut=[(4, 4, '44'), (9, 4, '33'), (4, 5, 'kk'), (9, 5, 'kk')],
            meek=[(4, 4, '44'), (9, 4, '33')],
            snarl=[(4, 4, 'k4'), (4, 5, 'ok'), (9, 4, '3k'), (9, 5, 'ko'), (10, 9, 'kkk'), (6, 10, '4bkkwwwk'), (6, 11, '4bkkkwkb'), (7, 12, 'bbbbbb')],
            bite=[(4, 4, 'k4'), (4, 5, 'ok'), (9, 4, '3k'), (9, 5, 'ko'), (6, 10, '4bwRRRRw'), (6, 11, '4bRRrrr '), (6, 12, '4bbwrrw'), (8, 13, 'bbbb')],
            glad=[(6, 11, '4bbRrrkb'), (7, 12, 'bbbbbb')])
GUARD = faced('''
....444444.......
.ee44444433.ee...
.eE444444333eEf..
.fE4s444q333EEf..
..444s44q3333f...
..4kksk4q3kkk3...
..444ok4q33ko3...
..4444s44AAA33...
..44444sAAAaaNNn.
..44444Aaaaaannn.
..4444baaaaaaaan.
..4444bbaaabbmmm.
...444bbbmmmmbbb.
...3444bbmbbbbb..
....333.bbbbbb...''', '''
....4555443......
.ee455544433.ee..
.eE4554443433EeE.
.fE4444443433EEf.
..4444444343.ff..
..344444433333...
..334444333333Na.
..23344433332aNn.
..32233333322aan.
..3322222233.aa..
...333333332.....
....3333332......
.....22222.......''', (6, 8),
              shut=[(3, 5, '444'), (10, 5, '333'), (3, 6, 'kkk'), (10, 6, 'kkk')],
              meek=[(3, 5, '444'), (10, 5, '333')],
              snarl=[(3, 5, 'kk4'), (4, 6, 'ok'), (10, 5, '3kk'), (11, 6, 'ko'), (11, 10, 'kkk'), (7, 11, 'bbkkwwwkb'), (6, 12, 'bbkkkkwkbb'), (7, 13, 'bbbbbbbb')],
              bite=[(3, 5, 'kk4'), (4, 6, 'ok'), (10, 5, '3kk'), (11, 6, 'ko'), (7, 11, 'bbwRRRRRw'), (6, 12, 'bbbRRrrrr'), (7, 13, 'bbwrrrw'), (8, 14, 'bbbbbb')],
              glad=[(7, 12, 'bbRrrrkb'), (7, 13, 'bbbbbbbb')])
ROYAL = faced('''
.....444444.......
..ee44444433ee....
.eeE444444333eEE..
eeEE44444q333EEff.
eEEf4444qq3333Ef..
eEEf4kkk4q3kkkEf..
.Ef444ok4q33ko3f..
.ff444444AAA33....
..4444444AAAaaNNn.
..444444Aaaaaannn.
..444444baaaaaaan.
..44444bbaaaabbmm.
..44444bbbbmmmmbb.
...3444bbbmbbbbb..
....344cbbbbbbbb..
.....33.cccc.cc...''', '''
.....4555443......
..ee455554443ee...
.eeE4555444433Ee..
eeEE4454443433EEf.
eEEf4444443433EEf.
eEEf4444443333Eff.
.Ef34444443333fff.
.ff3344443333aNN..
...233444333aaNnn.
...223343333aaan..
...322333322.aa...
....33222233......
....33333333......
.....333333.......
......2222........''', (6, 8),
              shut=[(5, 5, '444'), (11, 5, '333'), (5, 6, 'kkk'), (11, 6, 'kkk')],
              meek=[(5, 5, '444'), (11, 5, '333')],
              snarl=[(5, 5, 'kk4'), (6, 6, 'ok'), (11, 5, '3kk'), (12, 6, 'ko'), (12, 10, 'kkk'), (8, 11, 'bbkkwwwkb'), (7, 12, 'bbkkkkwkkb'), (7, 13, 'bbbbbbbbb')],
              bite=[(5, 5, 'kk4'), (6, 6, 'ok'), (11, 5, '3kk'), (12, 6, 'ko'), (8, 11, 'bbwRRRRRw'), (7, 12, 'bbbRRrrrrb'), (7, 13, 'bbbwrrrrw '), (7, 14, 'cbbbrrrb '), (9, 15, 'bbbbb')],
              glad=[(8, 12, 'bbRrrrkb'), (7, 13, 'bbbbbbbbbb')])
HEADS = (PUPPY, YOUNG, BIG, GUARD, ROYAL)


# ---------------------------------------------------------------- what it wears

def band(d, on, head, wide):
    """What goes round its neck: the pixels of it that follow the head's edge, `wide` of them."""
    m = np.zeros_like(on)
    for far in range(1, wide + 1):
        for dx, dy in ((-far, far), (0, far), (-far, 0), (-far, far - 1), (1 - far, far)):
            m |= move(head, dx, dy)
    return m & on & ~head & (d.s.y > np.where(head.any(1))[0][0] + (.55 if not d.away else .5) * head.any(1).sum())


def ring(d, on, head, wide, ramp, tones_):
    m = band(d, on, head, wide)
    s = d.s
    s.c.shade(grow(m) & ~m & on, -(wide > 1))
    s.c.fill(m, ramp, tones_[1])
    s.c.fill(m & ~move(m, 1, 1) & (s.x < s.mid + d.p.head[0] + d.p.dx), ramp, tones_[0])
    s.c.fill(m & ~move(m, -1, -1), ramp, tones_[2])
    s.hand |= m
    return m


def string(d, on, head):
    """A bit of red wool, till its neck is worth a collar."""
    ring(d, on, head, 1, 'red', (2, 2, 2))


def scarf(d, on, head):
    """A scrap of a courier's scarf, its two ends behind."""
    m = ring(d, on, head, 2, 'red', (3, 2, 1))
    if not m.any():
        return
    y, x = min(map(tuple, np.argwhere(m)), key=lambda p: (p[1], p[0]))
    fly = (0, 1, 2, 0, 1, 2)[d.i % 6] * (d.act in ('walk', 'attack', 'joy'))
    for dx, dy, tone in ((-3, 2 - fly, 3), (-1.6, 3.4 - fly, 2)):
        end = d.s.limb((x + .5, y + .5, .5), (x + dx, y + dy, .8))
        d.s.c.shade(grow(end) & ~end, -1)
        d.s.c.fill(end, 'red', tone)
        d.s.hand |= end


def bell(d, on, head):
    """A broad red collar and a brass bell."""
    m = ring(d, on, head, 2, 'madder', (3, 2, 1))
    if m.any() and not d.away:
        y, x = max(map(tuple, np.argwhere(m)), key=lambda p: (p[0], p[1]))
        d.s.map(x - 1, y, ('gG', 'og'), {'g': C('amber', 3), 'G': C('amber', 4), 'o': C('amber', 2)}, 1)


def studs(d, on, head):
    """Thick leather, iron studs in it: the wolves' teeth are what it is for."""
    m = ring(d, on, head, 3, 'oxblood', (3, 2, 1))
    for y, x in around(d, on, head)[1::4]:
        for dx, dy, tone in ((0, 0, 4), (1, 0, 3), (0, 1, 2), (1, 1, 1)):
            if m[min(y + dy, d.s.n - 1), min(x + dx, d.s.n - 1)]:
                d.s.c.dot(x + dx, y + dy, C('silver', tone))


def gold(d, on, head):
    """The crown's gold round its neck."""
    ring(d, on, head, 3, 'amber', (3, 3, 2))
    s = d.s
    for n, (y, x) in enumerate(around(d, on, head)):
        s.c.dot(x, y, C('amber', 4 if n % 3 else 1))


def around(d, on, head):
    """The middle of a broad collar, from its back to its throat, a pixel a step."""
    ys, xs = np.nonzero(head)
    cy, cx = ys.mean(), xs.mean()
    mid = np.argwhere(band(d, on, head, 2) & ~band(d, on, head, 1))
    return sorted(map(tuple, mid), key=lambda p: -np.arctan2(p[0] - cy, p[1] - cx) % (2 * np.pi), reverse=True)


BOSS = ('..Y..', '.YYy.', 'YYyyo', '.yyo.', '..o..')


def cloth(s, pts, boss):
    """The mantle, on its back whichever way the back lies: red, hemmed with gold, a gold lozenge on its flank while the flank is in full view."""
    (hx, hy, rh), (mx, my, rw), (sx, sy, rc) = pts
    wide = s.limb(*[(x, y, r + .7) for x, y, r in pts])
    long = np.hypot(sx - hx, sy - hy)
    ux, uy = (sx - hx) / long, (sy - hy) / long
    along, off = ((s.x - hx) * ux + (s.y - hy) * uy) / long, (s.x - hx) * uy - (s.y - hy) * ux  # how far from the hip to the chest; how far off that line, towards the back
    hem = -rw * .85 + .5 * np.sin(along * 9)
    m = wide & (along > -.1) & (along < .86) & (off > hem)
    m |= move(m, 1, 0) & move(m, -1, 0)  # no nick in its fold, no thread standing up at its corner
    m &= move(m, 1, 0) | move(m, -1, 0)
    s.form(m, 'red', (3, 2, 2, 1), (.12, .6, .88))
    down = round(uy), -round(ux)  # one pixel towards the back
    edge = m & ~move(m, *down)
    s.c.fill((m & ~move(m, round(ux), round(uy))) | (m & move(edge, *down)), 'amber', 4)
    s.c.fill(edge, 'amber', 2)
    s.c.shade(grow(m) & ~m, -1)
    cx, cy = hx + (sx - hx) * .4 + uy * rw * .3, hy + (sy - hy) * .4 - ux * rw * .3
    if boss:
        s.map(cx - 2, cy - 2, BOSS, {'Y': C('amber', 4), 'y': C('amber', 3), 'o': C('amber', 2)})
    s.hand |= m


# ---------------------------------------------------------------- the bodies: across from the middle, up from the ground

class Age:
    """A dog's measures. hip, sho, head: where they are; `round`: how thick at the hip, the waist, the chest; `neck`: at its root, at the head;
    `leg`: at its top, its joint, its foot; `paw`: its length; `reach`: how far it steps; `deep`: how much higher on the picture its far end stands;
    `side`: its far legs, across and up; `z`: its size, the big dog's being 1; `spring`: how high it leaps for joy; `tail`: root to tip; `collar`,
    `mantle`: what it wears."""
    mantle = False

    def __init__(self, **k):
        self.__dict__.update(k)


AGES = (
    Age(hip=(-4.8, 5.2), sho=(.2, 5.4), head=(2.2, 8.2), round=(2.7, 2.6, 2.9), neck=(2.2, 2),
        leg=(1.4, 1.2, 1.35), paw=1.1, reach=.62, deep=1, side=(1.6, 1), z=.45, spring=4, collar=string,
        tail=((-6.4, 6.4, .9), (-7.9, 8.2, .9), (-8.2, 10.6, .6))),
    Age(hip=(-6.4, 10.7), sho=(1.6, 11), head=(4.6, 14.6), round=(2.7, 1.9, 2.9), neck=(2.3, 2),
        leg=(1.5, 1, .95), paw=1, reach=1.05, deep=2, side=(2, 1.6), z=.85, spring=5, collar=scarf,
        tail=((-8.6, 12.4, 1), (-11.4, 13, 1.1), (-13.8, 15, 1), (-15, 17.6, .6))),
    Age(hip=(-7.6, 10.6), sho=(3, 10.6), head=(6.4, 14.6), round=(3.6, 3.2, 4.4), neck=(3.6, 3.1),
        leg=(1.9, 1.35, 1.2), paw=1.4, reach=1.15, deep=2, side=(2.2, 2), z=1., spring=3.4, collar=bell,
        tail=((-10.2, 12.6, 1.3), (-12.8, 11.2, 1.5), (-15.2, 11, 1.3), (-17, 12.8, .8))),
    Age(hip=(-9.6, 12.4), sho=(3.8, 13), head=(9, 15.6), round=(3.9, 3.8, 5.8), neck=(5, 4.5),
        leg=(2.4, 1.7, 1.45), paw=1.6, reach=1.25, deep=2, side=(2.6, 2), z=1.1, spring=2.4, collar=studs,
        tail=((-12.8, 14.2, 1.4), (-15.8, 13.4, 1.6), (-18.6, 12, 1.3))),
    Age(hip=(-11.6, 12.7), sho=(3.8, 12.4), head=(8.8, 17.6), round=(4.7, 4.2, 5.8), neck=(5.2, 4.6),
        leg=(2.8, 1.95, 1.7), paw=1.9, reach=1.5, deep=2.4, side=(3, 2.2), z=1.25, spring=2, collar=gold, mantle=True,
        tail=((-15.6, 14.6, 1.7), (-19, 13.6, 1.9), (-22, 11, 1.6), (-24, 9.8, .9))),
)
STRIDES = (4.75, 5, 5, 5.25, 6)  # none under 4.75: at the hero's own pace its feet would slide (Gait.MAX_FPS)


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
        self.feet = [(sx + .4, 0), (sx + .8 * k.z, 0), (hx - 2.6 * k.z, 0), (hx + .4 * k.z, 0)]
        self.face, self.dx, self.up = 'calm', 0, 0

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
        d = STRIDES[age] / z
        if age == 0:  # it bounds after them, its rump going up as its head comes down
            hind, fore = bound(i, d), bound(i + 3, d)
            up, tip = (0, .8, 1.8, .6, 0, 1.2)[i] / z, (.4, 1.2, .6, -.6, -1, -.2)[i] / z
            return p.move(k, (0, (up - tip) * .7), (0, (up + tip) * .7), (.4, up * .6 + tip * .8), (-1, 1.4 - up * .5), [fore, (fore[0] + 1, fore[1]), hind, (hind[0] + 1, hind[1])])
        high = (0, 3, 2.8, 3.2, 3.6)[age] / z
        feet = trot(i, d, high), trot(i + 3, d, high), trot(i + 3, d, high * .8), trot(i, d, high * .8)
        steps = [(x + under, y) for (x, y), under in zip(feet, (.5, .1, 1.7, -1.1))]  # each foot swings about its own hip or shoulder
        bob, lag = (0, 1, .4, 0, 1, .4)[i], (0, .6, 1, 0, .6, 1)[i]
        return p.move(k, (0, bob * .5), (0, bob), (.6, bob * .7 - .8), (-lag * .6, 1.2 - lag), steps)
    if act == 'windup':
        return p.move(k, (-1 - i * .6, 1 - i * .4), (-1.4 - i, -2.6 - i * .4), (-1.6 - i, -5 - i * .6), (1.4, 5 + i), ((4, 0), (3, 0), (-1.4, 0), (1, 0)), 'snarl')
    if act == 'attack':
        return p.move(k, *(((0, -1), (1, 2.6), (2, 2.4), (-1, 5), ((8.6, 7), (6, 5), (-6.4, 1), (-5, 0)), 'bite', 2, 3 * z),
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
        self.body = np.zeros((s.n, s.n), bool)

    def x(self, x):
        return self.s.mid + x + self.p.dx

    def y(self, y):
        return self.s.floor - y - self.p.up

    def form(self, m, cuts=(.16, .58, .86), low=0, before=1):
        self.s.form(m, self.ramp, [q - low for q in self.tone], cuts, before)

    def white(self, m):
        """A patch of its coat: the same tones, in white."""
        m = m & (self.s.c.c // 8 == RAMP[self.ramp])
        self.s.c.c = np.where(m, RAMP['plaster'] * 8 + self.s.c.c % 8, self.s.c.c)

    def foot(self, leg, px, py, far):
        """A leg, then the paw at its end; the russet's are white to the ankle."""
        s, e = self.s, self.k.leg[2]
        paw = s.limb((px, py - .6, e * .9), (px + self.k.paw, py - .6, e * .9))
        s.c.shade(grow(leg | paw) & ~(leg | paw), -1 - (self.coat == 'russet'))
        self.form(leg, (.12, .5, .8), far, 0)
        self.form(paw, (0, .62, 1), far, 0)
        if self.coat == 'russet':
            self.white((leg | paw) & (s.y > py - 2.8 * self.k.z - .6))
        if self.k.z >= 1:  # its toes
            s.c.shade(paw & (abs(s.y - round(py)) < .5) & (abs(s.x - round(px + self.k.paw * .7)) < .5), -1)

    def tail(self, pts=None):
        pts = pts or [(x, y + self.hind * .6, r) for x, y, r in self.p.tail]
        t = self.s.limb(*[(self.x(x), self.y(y), r) for x, y, r in pts])
        self.form(t, (.2, .55, .85))
        if self.coat == 'russet':
            x, y, r = pts[-1]
            self.white(t & self.s.blob(self.x(x), self.y(y), r + 1.4, r + 1.4))

    def trunk(self, *pts):
        """Its back and its flank, through the points (hip first, chest last), and what it wears there."""
        s = self.s
        pts = [(self.x(x), self.y(y), r) for x, y, r in pts]
        self.body, self.back = s.limb(*pts), pts
        self.form(self.body)

    def dressed(self):
        if self.k.mantle:
            cloth(self.s, self.back, self.act not in ('sit', 'sleep', 'fallen'))

    def head(self):
        s, k, z = self.s, self.k, self.k.z
        nx, ny = self.x(self.p.head[0]), self.y(self.p.head[1] + self.fore * .8)
        sx, sy = self.x(self.p.sho[0]), self.y(self.p.sho[1] + self.fore * .6)
        n = s.limb((sx + .8 * z, sy - .6 * z, k.neck[0]), (nx, ny, k.neck[1]))
        a, b, c = self.tone[1:]
        s.form(n, self.ramp, (a, a, b, c), (.25, .55, .85), 0)
        if not self.away and self.coat in CHEST:
            across, down, wide, high = (q * k.round[2] for q in CHEST[self.coat])
            self.white((self.body | n) & s.blob(sx + across, sy + down, wide, high))
        rows, (ax, ay) = HEADS[AGES.index(k)]['back' if self.away else self.p.face]
        own = Cel(s.n, s.n)
        own.map(round(nx - ax), round(ny - ay), [r for r in rows.split('\n') if r.strip()], dress(self.coat))
        self.neck, self.skull = n, own.a
        if not self.away:
            self.collar()
        s.map(nx - ax, ny - ay, rows, dress(self.coat), 1)

    def collar(self):
        self.k.collar(self, self.neck | self.body, self.skull)


# ---------------------------------------------------------------- what it does

def standing(d):
    """On its feet. Towards us its fore end is the nearer; going away, its hind end, and we see the back of its head."""
    s, k, p, z, away = d.s, d.k, d.p, d.k.z, d.away
    rh, rw, rc = k.round
    if away:
        rh, rc = rh + .3, rc - .3
    hx, hy, sx, sy = p.hip[0], p.hip[1] + d.hind * .6, p.sho[0], p.sho[1] + d.fore * .6
    a, b, e = k.leg

    def lay(front, far):
        n = (0 if front else 2) + (far != away)  # from behind, the two sides change places
        gx, gy = ((-k.side[0] if away else k.side[0]), k.side[1]) if far else (0, 0)
        fx, fy = p.feet[n][0] + gx, p.feet[n][1] + (d.fore if front else d.hind) + gy
        if front:  # the shoulder, the elbow under the chest, the wrist, the foot
            jx, jy = sx + .4 * z + gx * .6, sy - rc * .1 + gy * .5
            ex, ey = (sx + gx * .6) * .6 + fx * .4 - .5 * z, sy - rc * .8 + gy * .6
            wx, wy = fx + .1 * z + p.feet[n][1] * .3, fy + (ey - fy) * .42
            pts = (jx, jy, a * 1.25), (ex, ey, a), (wx, wy, b), (fx, fy + e, e)
        else:  # the thigh, the stifle before it, the hock behind, the foot
            jx, jy = hx + .2 * z + gx * .7, hy - .2 * rh + gy * .5
            tall = max(3 * z, jy - fy)
            kx, ky = jx * .62 + fx * .38 + 2. * z, fy + tall * .56
            lean = np.clip((jx - fx) / tall, -.5, 1)
            ox, oy = fx - (1.5 - 1.7 * lean) * z, fy + tall * .34
            pts = (jx, jy, a * 1.6), (kx, ky, a), (ox, oy, b), (fx, fy + e, e)
        d.foot(s.limb(*[(d.x(x), d.y(y), r) for x, y, r in pts]), d.x(fx), d.y(fy), far)

    def trunk():
        d.trunk((hx, hy, rh), ((hx + sx) / 2 - .6 * z, (hy + sy) / 2 + .5 * z, rw), (sx, sy, rc))

    if away:
        d.head(), lay(True, True), lay(True, False), lay(False, True), trunk(), d.collar(), lay(False, False), d.dressed(), d.tail()
    else:
        d.tail(), lay(False, True), lay(True, True), trunk(), lay(False, False), d.dressed(), lay(True, False), d.head()


def seated(d, i):
    """Down on its haunches, its chest up and its forelegs straight."""
    s, k, p, z, away = d.s, d.k, d.p, d.k.z, d.away
    rh, rw, rc = k.round
    a, w, e = k.leg
    b = (0, .4, .8, .4)[i] * min(1, z)
    sx, sy = k.sho[0] - .6 * z, k.sho[1] + .6 * z + b * .7
    hx, hy = sx - (k.sho[0] - k.hip[0]) * .62, rh * 1.02
    p.sho, p.head = (sx, sy), by(k.head, -1.6 * z, .9 * z + b)

    def foreleg(far):
        gx, gy = ((-k.side[0] if away else k.side[0]) * .8, k.side[1] * .6) if far else (0, 0)
        px, py = d.x(sx + 1.2 * z + gx), d.y(gy + d.fore * .5)
        d.foot(s.limb((d.x(sx + .4 + gx * .6), d.y(sy - rc * .3 + d.fore * .5), a), (px, py - (sy - rc) * .5, w), (px, py - e, e)), px, py, far)

    def haunch(far):
        gx, gy = ((-1 if away else 1) * k.side[0] * 1.3, k.side[1] * .7) if far else (0, 0)
        x, y = d.x(hx + .8 * z + gx), d.y(d.hind * .3 + gy)
        d.foot(s.limb((x + rh * .3, y - .6, e * .95), (x + rh * 1.2, y - .6, e * .95)), x + rh * 1.2, y, far)
        d.form(s.blob(x, y - rh * .92, rh * 1.02, rh * .96), (.14, .6, .88), far)

    def trunk():
        d.trunk((hx, hy + d.hind * .3, rh * 1.06), ((hx + sx) / 2 - .6 * z, (hy + sy) / 2 + .8 * z, (rw + rc) * .5), (sx, sy + d.fore * .5, rc * .96))

    def tail():
        up = (0, .5, 1, .5)[i] * z
        t = k.tail[1][2]
        d.tail([(x, y + d.hind * .3, r * t) for x, y, r in ((hx - rh * .8, 1.6 * z, .8), (hx - rh * 1.5, 1.1, 1), (hx - rh * 1.5 - 2.4 * z - up, 1 + up, .9))])

    if away:
        d.head(), foreleg(True), foreleg(False), trunk(), d.collar(), d.dressed(), haunch(False), tail()
    else:
        tail(), haunch(True), foreleg(True), trunk(), d.dressed(), haunch(False), foreleg(False), d.head()


def curled(d, i):
    """Asleep in a ring, its nose by its tail; its side goes up, and down."""
    s, k, z = d.s, d.k, d.k.z
    rh, rw, rc = k.round
    w, up = (k.sho[0] - k.hip[0]) * .56 + rh * .5, i * min(1, z)
    X, Y = d.x, d.y
    d.p.dx = 0

    def ring_():
        d.form(s.limb((X(-w), Y(rh * .5), rh * .5), (X(w), Y(rc * .7), rc * .7), (X(w), Y(rh * .5), rh * .5)))
        d.trunk((-w, rh * .98, rh * .96), (-w * .25, rc * 1.15 + up, rc), (w * .7, rc * 1. + up, rc * .9))
        d.dressed()
        d.form(s.blob(X(-w * .9), Y(rh * .95), rh * 1.1, rh * .95), (.14, .6, .88))

    rows, (ax, ay) = HEADS[AGES.index(k)]['back' if d.away else 'shut']
    below = len([r for r in rows.split('\n') if r.strip()]) - 1 - ay
    if d.away:
        s.map(X(w * .7) - ax, Y(rc * .3 + below) - ay, rows, dress(d.coat))
        ring_(), d.tail([(-w - rh * .9, 1.6 * z, .9 * k.tail[0][2]), (-w * .7, .7, k.tail[1][2]), (-w * .1, .6, k.tail[1][2] * .8)])
        return
    ring_()
    own = Cel(s.n, s.n)
    own.map(round(X(w * .75) - ax), round(Y(below) - ay), [r for r in rows.split('\n') if r.strip()], dress(d.coat))
    d.p.head = (w * .75, below)
    k.collar(d, d.body, own.a)
    s.map(X(w * .75) - ax, Y(below) - ay, rows, dress(d.coat), 2)
    d.tail([(-w - rh * .8, 1.4 * z, .9 * k.tail[0][2]), (-w * .5, .6, k.tail[1][2]), (w * .1, .6, k.tail[1][2] * .8)])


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
        d.foot(s.limb((X(sx + 1), Y(1.4 * z + gy), k.leg[1]), (X(sx + 8.4 * z - far * 1.4), Y(.6 + gy), e)), X(sx + 8.4 * z - far * 1.4), Y(gy), far)

    def trunk():
        d.trunk((hx, rh * .86 + d.hind * .5, rh), ((hx + sx) / 2, rw * .9, rw), (sx, rc * .78 + d.fore * .5, rc * .92))

    def haunch():
        d.foot(s.limb((X(hx + rh * .2), Y(.6 + d.hind * .4), e), (X(hx + rh * 1.7), Y(.6 + d.hind * .4), e)), X(hx + rh * 1.7), Y(d.hind * .4), False)
        d.form(s.blob(X(hx), Y(rh * .8 + d.hind * .4), rh * 1.05, rh * .85), (.14, .6, .88))

    def tail():
        t = k.tail[1][2]
        d.tail([(hx - rh * .8, 1.6 * z + d.hind * .4, t * .8), (hx - rh * 1.6, .8 + d.hind * .4, t), (hx - rh * 1.6 - 2.6 * z, .6 + d.hind * .4, t * .8)])

    if d.away:
        d.head(), paws(True), paws(False), trunk(), d.collar(), d.dressed(), haunch(), tail()
    else:
        tail(), paws(True), trunk(), d.dressed(), haunch(), paws(False), d.head()


def beside(m):
    """How many of a pixel's four neighbours are in it."""
    return sum(move(m, dx, dy).astype(int) for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)))


def draw(row, act, i, age, coat):
    n, k = CELLS[age], AGES[age]
    s = Stage(n, {32: 27, 48: 39, 72: 61}[n])
    d = Dog(s, row, k, pose(k, age, act, i) if act not in ('sit', 'sleep', 'fallen') else Pose(k), coat)
    d.act, d.i = act, i
    if act == 'sit':
        seated(d, i)
    elif act == 'sleep':
        curled(d, i)
    elif act == 'fallen':
        fallen(d)
    else:
        standing(d)
    c = s.c
    c.c = np.where(~c.a & (beside(c.a) > 3), move(c.c, 0, 1), c.c)  # no pinhole where two limbs meet
    if coat == 'black':  # a line of light on whatever of it looks up: it must be seen by night too
        c.c = np.where(c.a & ~move(c.a, 0, 1) & (c.c // 8 == RAMP['jet']) & (c.c % 8 > 0), C('jet', 4), c.c)
    c = s.done()
    for _ in range(2):  # nor a bright one between a leg and the tail, nor a nick in the line of its back
        c.c = np.where(~c.a & (beside(c.a) > 2), INK, c.c)
    return c
