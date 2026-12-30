"""The bear beside the hero at its five ages: a cub that trips over its own feet, a young one all legs, a bear, a great bear with a torn ear, the
crown's own under its cloth, its shoulders above its head. In the great ones' clay (clay.py; summons.py's bear is where it comes from), the two
little ones' heads placed by hand. `python pet_bear.py OUT.png [age ...]`: every frame, large."""
from functools import lru_cache

import numpy as np
from beasts import bound
from clay import FAR, Clay, Joint, Skin
from clay import fur as hair
from kit import *
from pet_dog import faced

CELLS = (32, 48, 72, 72, 96)
STRIDES = (4.75, 5, 5.5, 6.25, 7)  # none under 4.75: at the hero's own pace its feet would slide (Gait.MAX_FPS). The heavier, the longer: fewer steps
COATS = ('brown', 'black', 'honey')
MORE = (('trip', 6, 8, False), ('carry', 6, 10, True))  # over its own feet; and back with a honeycomb in its mouth
FLOOR = {32: 26, 48: 38, 72: 60, 96: 82}
YAW = .62  # towards us; away it is turned as much the other way
ALONG, UP = np.cos(YAW), np.cos(.36)  # what is left on the sheet of a pixel ahead, and of one up (Clay's `above`)


class Coat:
    """Its ramp and first tone, where one tone gives way to the next; its snout's; its eye."""

    def __init__(self, hair, steps, fair, eye):
        self.hair, self.steps, self.fair, self.eye = hair, steps, fair, eye


HAIR = {'brown': Coat(('timber', 1), (-.35, .1, .5, .92), ('tan', 1), INK), 'black': Coat(('jet', 0), (-.12, .36, .8), ('umber', 1), C('amber', 2)),
        'honey': Coat(('pale', 1), (-.4, .02, .42, .85), ('ivory', 1), INK)}

# The little ones' heads. A letter: 1-5 the coat, e in its ears, a-d the snout, n N the nose, k ink, y its eye, r R the mouth, w a tooth.
CUB = faced('''
.554....443......
5ee54..4ee43.....
5eee555444e3.....
.5555544443......
.55544444433.....
555444444333.....
5554k44d4k33.....
5554k4ddck33.....
.4544dNnnc3......
.4443dcnbb3......
..333cbkbb.......
...222bbb........''', '''
.554....443......
55544..44433.....
554455544433.....
.5555544443......
.55544444433.....
555444444333.....
555444443333.....
554444443333.....
.5444433332......
.4444333332......
..33333222.......
...222222........''', (5, 6),
            shut=[(4, 6, '4'), (9, 6, '3'), (3, 7, 'kk'), (9, 7, 'kk')], half=[(4, 6, 'z'), (9, 6, 'z')],
            fierce=[(3, 5, 'k4'), (9, 5, '3k'), (5, 9, 'dcnbb'), (4, 10, '3kwRwk'), (4, 11, '2kRrk'), (5, 12, 'bbb')],
            glad=[(3, 6, 'kk'), (9, 6, 'kk'), (3, 7, '54'), (9, 7, '33'), (5, 10, 'bkRkb')])
YOUNG = faced('''
..554.....443....
.5ee54...4ee43...
.5eee5555444e3...
..55555554443....
..555555444433...
.5555544444433...
.5555444444333...
.5554zk44dkz33...
.5554yk4ddcyk3...
.55444444dddc3...
.54444444ddccNnn.
.4444444ddccccnn.
..444443dccccbn..
..333332bcckkb...
...33322abbbb....
.....22..aaa.....''', '''
..554.....443....
.55544...44433...
.5544555544433...
..55555444443....
..555554444433...
.5555544444433...
.5555444444333...
.5554444444333...
.5554444443333...
.55444444433332..
.5444444443332N..
.4444444333332...
..4444433333222..
..333333332222...
...3332222222....
.....22222.......''', (6, 8),
              shut=[(5, 7, '44'), (10, 7, 'd3'), (4, 8, '4kk'), (10, 8, 'kkk')], half=[(4, 7, 'zzz'), (10, 7, 'zzz')],
              fierce=[(4, 6, 'k44'), (11, 6, '3k'), (4, 7, '4kk'), (10, 7, 'kk3'), (7, 12, 'dcckkkwn'), (7, 13, 'bkwRRRk'), (7, 14, 'bkRRrrk'), (8, 15, 'bkwkkb'), (9, 16, 'bbbb')],
              glad=[(4, 7, '4kk'), (4, 8, '444'), (10, 7, 'dkk'), (10, 8, 'cc3'), (8, 13, 'bkRRk'), (8, 14, 'bbkkb')])


class Age:
    """Its measures, 1 being a pixel of the great bear a skill calls. `k`: how many of ours that is; `hip`, `sho`: where the two ends of its back are
    (ahead, up); `rump`, `belly`, `chest`: half-axes; `hump`: how high and how big its shoulders rise; `neck`: how far before its chest its head is
    and how high; `head`: its size, `snout`: how long, `ear`: how big; `leg`: how thick at the top, the joint, the foot; `wide`: how far apart its
    feet; `claw`: how long; `tuft`: how rough its coat; `spring`: how high it leaps for joy; `hand`: a head by hand."""
    crowned = torn = False
    hand = None

    def __init__(self, **k):
        self.__dict__.update(k)


AGES = (
    Age(k=.42, hip=(-9, 15), sho=(6, 16), rump=(10, 10, 10.5), belly=(11, 10, 11), chest=(9.6, 10, 10), hump=(0, 0), neck=(11, 11), head=1.4, snout=.5, ear=1.3,
        leg=(6.6, 5.8, 5.4), wide=6.4, claw=0, tuft=0, spring=2, hand=CUB),
    Age(k=.56, hip=(-12, 21), sho=(8, 22), rump=(9.6, 9.8, 9), belly=(12, 8.6, 9), chest=(10, 10, 9.2), hump=(6, .5), neck=(14, 9), head=1.16, snout=.86, ear=1.2,
        leg=(6, 4.8, 4.8), wide=6.4, claw=.5, tuft=.4, spring=1, hand=YOUNG),
    Age(k=.72, hip=(-13.6, 20.6), sho=(9.6, 22.4), rump=(11, 11, 11), belly=(14, 10.4, 11), chest=(11, 11.4, 11), hump=(6, .8), neck=(17.6, 4.6), head=1.12, snout=.92, ear=1.12,
        leg=(7, 5.6, 5), wide=7.2, claw=.8, tuft=.7, spring=6),
    Age(k=.86, hip=(-14, 21), sho=(10, 23.4), rump=(11.5, 11.5, 11.5), belly=(14.4, 11, 11.6), chest=(11.4, 12, 11.8), hump=(7.6, 1.06), neck=(19, 2.4), head=1.1, snout=.98, ear=1.06,
        leg=(7.4, 6, 5.2), wide=7.6, claw=1, tuft=1, spring=4, torn=True),
    Age(k=1., hip=(-14.6, 21), sho=(10.4, 23.6), rump=(12, 12, 12), belly=(15, 11.8, 12.2), chest=(12, 12.4, 12.4), hump=(8.4, 1.16), neck=(20.6, .6), head=1.08, snout=1., ear=1.,
        leg=(7.8, 6.4, 5.4), wide=8, claw=1, tuft=1.1, spring=3, torn=True, crowned=True),
)


class Small(Clay):
    """The great ones' clay at this one's size: `k` of theirs."""

    def __init__(self, n, away, k):
        super().__init__(n, n, (n // 2 - 2, FLOOR[n]), -YAW if away else YAW)
        self.view, self.k, self.deep = self.view * k, k, .22

    def limb(self, pts, radii, skin, smooth=True):
        super().limb(pts, [max(.55, r * self.k) for r in radii], skin, smooth)

    def whereabouts(self):
        """Where on the beast each pixel is."""
        return np.stack([self.x - self.foot[0], self.foot[1] - self.y, self.z], -1) @ self.view / self.k ** 2

    def wear(self, on, skin):
        """What lies close on it, wherever `on`, however it bends."""
        on = on & (self.part >= 0)
        self.part[on], self.hand[on] = len(self.skins), -1
        self.skins.append(skin)
        self.held.append(None)


def mix(a, b, k):
    return np.asarray(a, float) * (1 - k) + np.asarray(b, float) * k


EYES = {  # one near, one far, where the head is clay: k ink, y its eye, d what is dark of its coat
    'calm': ('dd.', 'kyk', '.k.'), 'fierce': ('kd..', 'dkkd', '.yyk', '..k.'), 'shut': ('...', 'kkk', '.d.'), 'half': ('ddd', 'kyk', '...'), 'glad': ('.kk', 'k..', '...')}
HONEY = ((('.AbA.', 'AbAbA', '.aba.', '..a..', '..a..'), (2, 1)), (('..AAbA..', '.AbAAbA.', 'AAAbAAbA', 'abAAbAa.', '.aabaa..', '..a.a...', '..a.....', '....a...'), (3, 2)))
RAG = Skin('red', 1, (.05,), group='rag', line=0)
STRAP = Skin('oxblood', 1, (-.2, .3, .72), group='strap', line=0)
RED = Skin('red', 1, (-.3, .95), group='cloth', line=0)
GOLD = Skin('amber', 2, (-.1, .4), group='gold', line=1)
CROWN = ('Y..Y..Y', 'Yy.Y.yY', 'YyyYyyY', '.ooooo.')


def collar(clay, a, breast, head):
    """The red rag it was bought in, tied round its neck and never taken off; under it, once it is grown, a strap; the crown's gold in the end."""
    way = head - breast
    way = way / np.linalg.norm(way)
    at = mix(breast, head, .5 if a.hand else .66)
    p = clay.whereabouts() - at
    along = p @ way
    near = np.linalg.norm(p - along[..., None] * way, axis=-1) < a.chest[1] + 4
    if a.crowned:
        clay.wear(near & (np.abs(along) < 2.2), GOLD)
        return
    if a.torn:
        clay.wear(near & (np.abs(along + 3) < 1.7), STRAP)
    wide = 1.8 / min(1, a.k * 1.5)
    clay.wear(near & (np.abs(along) < wide), RAG)
    knot = at + np.array((-.4, .2, 1.)) * (a.chest[1] * .38 + 2.8 * a.head)
    for f, u in ((-6, -4), (-3.6, -7)):  # its two ends, over its shoulder
        clay.limb([knot, knot + (f * .5, u * .4, 2), knot + (f, u, 2)], (wide, wide * .94, wide * .7), RAG)


def caparison(clay, back, long):
    """The crown's cloth over its back, hemmed with gold, down both its sides, whatever way the back lies."""
    q = (clay.whereabouts() - back.at) @ back.r
    along, high = q[..., 0], q[..., 1]
    inside = np.minimum(np.minimum(along + 8.4, long * .74 - along), (high + 4.4 + .9 * np.cos(along * .9)) * 1.1)
    clay.wear(inside > 0, GOLD)
    clay.wear(inside > 1.7, RED)
    clay.face(back(long * .3, 5.4, 12), CROWN, {'Y': C('amber', 4), 'y': C('amber', 3), 'o': C('amber', 2)}, near=8)


def body(clay, away, age, coat, hip=(0, 0), sho=(0, 0), roll=0., side=0., up=0., puff=0., blades=(0, 0), neck=(0, 0), aside=0., nod=.1, look=.12, tip=0., jaw=0., eye='calm',
         feet=((0, 0),) * 4, paws=(None, None), hinds=(None, None), comb=False, chips=()):
    """`hip`, `sho`: how far its two ends are moved (ahead, up); `blades`: how high its right and left shoulder stand; `neck`, `aside`: how far its head is
    moved (ahead, up, to its right); `nod`: its nose down, `look`: its head towards us, `tip`: on one side; `feet`: right fore, left fore, right hind,
    left hind (ahead, up); `paws`, `hinds`: where a foot is instead (ahead, up, out); `comb`: honey in its mouth; `chips`: earth it threw."""
    a = AGES[age]
    (ramp, base), (fair, first) = HAIR[coat].hair, HAIR[coat].fair
    fur = Skin(ramp, base, HAIR[coat].steps, rag=(1.6 * a.tuft, 4) if a.tuft else None, grain=hair(1.7, 4 + 3 * a.k, .28 * a.tuft) if a.tuft else None, group='coat', line=0)
    root = Joint((0, up, side))
    h, s = np.add(a.hip, hip), np.add(a.sho, sho)
    lean, long = np.arctan2(s[1] - h[1], s[0] - h[0]), np.hypot(*(s - h))
    back, fore = root.to(h[0], h[1], 0, pitch=lean, roll=roll), root.to(s[0], s[1], 0, pitch=lean, roll=roll)
    clay.ball(back, a.rump, fur)
    clay.ball(back.to(long * .5, -.6, 0), np.add(a.belly, (0, puff, puff)), fur)
    clay.ball(fore, np.add(a.chest, puff * .8), fur)
    clay.ball(back.to(-a.rump[0] * .98, a.rump[1] * .2, 0), (3, 3.2, 3), fur.like(rag=None))  # its tail, such as it is
    high, big = a.hump
    if big:
        clay.ball(fore.to(-2.6, high, 0), (11 * big, 8 * big + puff * .5, 9.4 * big), fur)
        clay.limb([back(-4, a.rump[1] * .5, 0), back(long * .36, a.belly[1] * .62, 0), fore(-4, high * .9, 0)], (6, 6.6, 7), fur)
        for blade, k in zip(blades, (1, -1)):
            if blade:
                clay.ball(fore.to(-1, high * .7 + blade, a.chest[2] * .5 * k), (6 * big, 7 * big, 5 * big), fur)
    head = Joint(root(s[0] + a.neck[0] + neck[0], s[1] + a.neck[1] + neck[1], aside)).to(0, 0, 0, yaw=look if not away else -look * .4, pitch=-nod, roll=tip)
    breast = fore(-1, a.chest[1] * .24, 0)
    clay.limb([breast, fore(a.chest[0] * .4, a.chest[1] * .2, 0) * .5 + head(-3, .6, 0) * .5, head(-3.4 * a.head, -.4, 0)], (a.chest[1] * .86, a.chest[1] * .7, 5.6 * a.head), fur)
    if a.crowned:
        caparison(clay, back, long)
    collar(clay, a, breast, head(-2 * a.head, 0, 0))
    face(clay, away, age, coat, head, fur, Skin(fair, first, (-.3, .15, .7), group='snout', line=0), jaw, eye, comb)
    for n in range(4):
        k, front = 1 if n % 2 == 0 else -1, n < 2
        ahead, off = feet[n]
        top = fore(-1, -a.chest[1] * .3, a.chest[2] * .56 * k) if front else back(1, -a.rump[1] * .3, a.rump[2] * .52 * k)
        foot = np.array(((a.sho[0] + 1 if front else a.hip[0] - .5) + ahead, 2.8 + off + up, side * .3 + a.wide * k), float)
        held = paws[n] if front else hinds[n - 2]
        if held:
            foot = np.array((held[0], held[1] + up, held[2] * k), float)
        bend = np.array((-1.8, 0, .4 * k)) if front else np.array((2.6, .4, .6 * k))
        knee = top * .45 + foot * .55 + bend
        own = fur.like(group='leg%d' % n, rag=(a.tuft, 4) if a.tuft else None)
        clay.limb([top, knee, foot], a.leg if front else (a.leg[0] * 1.16, a.leg[1] * 1.04, a.leg[2]), own)
        reach = (foot - knee) / max(1, np.linalg.norm(foot - knee))
        way = np.array((1., 0, 0)) if not held or held[1] < 6 else reach * .7 + np.array((.3, 0, 0))
        w = a.leg[2] / 5
        clay.ball(Joint(foot + way * 1.8), (5.8 * w, 3.3 * w, 5 * w), own.like(rag=None, group='paw%d' % n, base=max(0, base - (coat != 'black'))))
        if a.claw:
            for t in (-3, -1, 1, 3) if a.k > .8 else (-2.4, 0, 2.4):
                at = foot + way * 6.2 + (0, -1.2, t * 1.15)
                clay.limb([at, at + way * 2.4 * a.claw + (0, -.9, 0)], (1.05, .5), Skin('ivory', int(coat != 'black'), (-.1, .4)))
    for f, u, o, r in chips:
        clay.rock(Joint((f, u, o)), (r, r, r), Skin('soil', 1, (-.2, .3, .7)), int(f * 7 + u + 50), .8)


def face(clay, away, age, coat, head, fur, fair, jaw, eye, comb):
    a, z, about = AGES[age], AGES[age].head, HAIR[coat]
    tone = lambda t: C(fur.ramp, fur.base + t)
    key = {'k': INK, 'y': about.eye, 'n': INK, 'N': C('jet', 3), 'r': C('wine', 3), 'R': C('wine', 1), 'w': C('ivory', 4), 'z': tone(0), 'e': tone(0), 'd': tone(0),
           'A': C('amber', 4), 'b': C('amber', 2), 'a': C('amber', 3)}
    n = a.snout
    mouth = head((4 + 9.4 * n) * z, -4.4 * z, 0)
    if a.hand:
        rows, (x, y) = a.hand['back' if away else 'fierce' if jaw else eye]
        clay.face(head.at, rows.strip('\n').split('\n'), dict(key, **{str(t): tone(t - 2) for t in range(1, 6)}, **{ch: C(fair.ramp, fair.base + t) for t, ch in enumerate('abcd')}), near=6 if not away else 2, mid=(x, y))
        mouth = head((9 + 5 * away) * z, (-4 + 3 * away) * z, 0)
    else:
        own = fur.like(group='head', rag=(a.tuft * .8, 3) if a.tuft else None)
        clay.ball(head, (7.4 * z, 7.2 * z, 7.9 * z), own)
        for k in (1, -1):
            clay.ball(head.to(.4 * z, -2.4 * z, 4.4 * z * k), (5.4 * z, 4.8 * z, 4.4 * z), own)
            ear = head.to(-2.2 * z, 6.6 * z, 5.8 * z * k)
            clay.ball(ear, (1.8 * z, 3.1 * a.ear * z, 3 * a.ear * z), fur.like(group='ear%d' % k, rag=None))
            if a.torn and k > 0:
                clay.face(ear(0, 2.6 * z, 1.6 * z), ('kk', 'k.'), key, near=4)
            if not away:
                clay.ball(ear.to(1.1 * z, -.2, 0), (1.2 * z, 1.9 * a.ear * z, 1.8 * a.ear * z), Skin(fur.ramp, max(0, fur.base - 1), (.4,), group='in%d' % k))
        clay.limb([head(3 * z, -1.8 * z, 0), head((4 + 4.6 * n) * z, -2.8 * z, 0), head((4 + 8.4 * n) * z, -3 * z, 0)], (4.7 * z, 3.9 * z, 3.2 * z), fair)
        clay.ball(head.to((4 + 10.6 * n) * z, -1.6 * z, 0), (1.9 * z, 1.8 * z, 2.3 * z), Skin('jet', 0, (.1, .72), group='nose'))
        if jaw:
            under = head.to(3 * z, -5 * z, 0, pitch=-jaw)
            clay.limb([under(1, 1, 0), under(8 * n * z, .8, 0)], (3.2 * z, 2.3 * z), Skin('wine', 0, (.2,), group='gape'))
            clay.limb([under(0, -1.4, 0), under(5 * n * z, -1.6, 0), under(9 * n * z, -1.2, 0)], (3.2 * z, 2.6 * z, 1.9 * z), fair.like(group='jaw'))
            for o in (1.8, -1.8):
                clay.limb([head((4 + 7.4 * n) * z, -4.8 * z, o * z), head((4 + 7.4 * n) * z, -7.4 * z, o * z)], (.95, .4), Skin('ivory', 2, (-.1, .4)))
        if not away:
            for k in (1, -1):
                rows = EYES[eye]
                clay.face(head(6.4 * z, 2 * z, 3.9 * z * k), [r[::-1] for r in rows] if k < 0 and eye == 'fierce' else rows, key, near=3)
    if comb:
        rows, mid = HONEY[a.k > .7]
        clay.face(mouth, rows, key, near=-9 if away and a.hand else 9, mid=mid)


def buried(clay):
    """Whatever is under the ground isn't seen."""
    under = (clay.z > FAR) & (clay.whereabouts()[..., 1] < -.8)
    clay.part[under], clay.z[under], clay.hand[under], clay.shine[under] = -1, FAR, -1, -1


def step(age, at):
    """A foot `at` of the way through a step: more than half of it on the ground, all its weight on it, then on to the next."""
    a, ground = AGES[age], (0, .42, .5, .52, .54)[age]
    long, at = 6 * STRIDES[age] / a.k / ALONG, at % 1
    if at < ground:
        return long * (ground / 2 - at), 0
    q = (at - ground) / (1 - ground)
    return long * ground * (q * q * (3 - 2 * q) - .5), (1.8, 2.6, 3, 3.4, 3.8)[age] / a.k * np.sin(np.pi * q)


def walk(age, i):
    """Both legs of one side, then both of the other, and all its weight goes with them; the cub can't yet, it bounds."""
    a, t = AGES[age], i / 6
    if age == 0:
        fore, hind = [tuple(v / a.k for v in bound(i + n, STRIDES[0] / ALONG)) for n in (0, 3)]
        hop, dips = (0, .8, 1.8, .6, 0, 1.2)[i] / a.k, (.05, .16, .08, -.08, -.16, -.03)[i]
        return dict(hip=(0, hop - 14 * dips), sho=(0, hop + 14 * dips), neck=(.6, 10 * dips), nod=.1 - dips, feet=(fore, (fore[0] + 3, fore[1]), hind, (hind[0] + 3, hind[1])))
    c, s = np.cos(2 * np.pi * t), np.sin(2 * np.pi * t)
    feet = step(age, t), step(age, t + .5), *[(x * .8 + 2, y) for x, y in (step(age, t + .28), step(age, t + .78))]
    down = abs(np.sin(2 * np.pi * t + .5))  # twice a step it lands on a fore foot
    return dict(hip=(0, -1 + .8 * down), sho=(0, -1.6 + 1.6 * down), roll=.06 * c, side=.8 * c, blades=(1.6 * max(0, s), 1.6 * max(0, -s)) if a.hump[1] > .7 else (0, 0),
                neck=(.6 + .8 * down, -1.4 + 1.2 * down), nod=.2 - .12 * down, look=.12 + .08 * s, feet=feet)


def pose(age, act, i):
    a = AGES[age]
    big, b = age > 2, (0, .6, 1, .5)[i % 4]
    sit_hip = (-6 - a.hip[0], a.rump[1] * .82 - a.hip[1])
    if act in ('walk', 'carry'):
        how = walk(age, i)
        return dict(how, comb=True, nod=how['nod'] - .16, neck=(how['neck'][0], how['neck'][1] + 1.4)) if act == 'carry' else how
    if act == 'sit':  # on its rump, as a bear does, its paws on its knees
        tall = np.hypot(*np.subtract(a.sho, a.hip)) * .94
        top = (-6 + tall * .42, a.rump[1] * .82 + tall * .9)
        r = a.rump[1]
        return dict(hip=sit_hip, sho=(top[0] - a.sho[0], top[1] - a.sho[1]), puff=b * .8, neck=(9 - a.neck[0], (9, 8, 8, 7.4, 7)[age] - a.neck[1] + b * .5), nod=(.12, .16, .2, .16)[i], look=(.2, .2, .34, .3)[i],
                    eye=('calm', 'calm', 'calm', 'shut')[i], paws=((r * .74, r * 1.02 + b * .4, r * .52), (r * .8, r * .96 + b * .4, r * .5)), hinds=((r * 1.06, 3.4, r * .84), (r * 1.1, 3.4, r * .8)))
    if act == 'sleep':  # curled up, its chin on one paw
        low = a.belly[1] * .84
        return dict(hip=(3, low - a.hip[1] + .6), sho=(-3, low - a.sho[1]), side=-7, puff=i * 1.3, roll=.1, neck=(7 - a.neck[0], 6.6 * a.head - low - a.neck[1]), aside=a.chest[2] * .74, nod=.16, look=.42, eye='shut',
                    paws=((a.sho[0] + 12, 2.8, 5), (a.sho[0] + 4, 2.8, 1)), hinds=((a.hip[0] + 13, 2.8, 6), (a.hip[0] + 6, 2.8, 2)))
    if act == 'fallen':  # flat on its belly, its chin on the ground, looking up at one
        low = a.belly[1] * .8
        return dict(hip=(0, low - a.hip[1]), sho=(0, low - a.sho[1] - .6), roll=.05, neck=(1, 6.6 * a.head - low - a.neck[1]), nod=-.04, look=.3, eye='half',
                    paws=((a.sho[0] + 15, 2.8, 12), (a.sho[0] + 13, 2.8, -12)), hinds=((a.hip[0] + 7, 2.8, 14), (a.hip[0] + 4, 2.8, -13)))
    rears = np.hypot(*np.subtract(a.sho, a.hip))

    def up_on(two, turn, **more):
        """On its hind legs, its back at `turn` from the ground, its hips moved by `two`."""
        h = np.add(a.hip, two)
        t = h + rears * np.array((np.cos(turn), np.sin(turn)))
        return dict(dict(hip=two, sho=tuple(t - a.sho), neck=(9.6 - a.neck[0], 8 - a.neck[1]), hinds=((h[0] + 1, 2.8, a.wide + 1), (h[0] + 4, 2.8, a.wide))), **more)

    if act == 'windup':
        if big:  # up, on two legs, both its paws higher than any door
            return [up_on((7, 0), .82, nod=.1, jaw=.3, eye='fierce', paws=((8, 33, 17), (17, 31, 12))),
                    up_on((8, 0), 1.06, nod=.06, jaw=.62, eye='fierce', paws=((-4, 54, 20), (20, 39, 13)))][i]
        return [dict(hip=(-.6, -1), sho=(-1, 1), neck=(-1, 1), nod=.02, jaw=.3, eye='fierce', paws=((a.sho[0] + 9, 17, 9), None)),
                dict(hip=(-1.4, -1.6), sho=(-2, 3), roll=-.08, neck=(-1.6, 2), nod=-.04, jaw=.5, eye='fierce', paws=((a.sho[0] + 5, 31, 14), None), feet=((0, 0), (1.6, 0), (0, 0), (0, 0)))][i]
    if act == 'attack':
        if big:
            return [up_on((6, 0), .5, nod=.02, jaw=.6, eye='fierce', neck=(12 - a.neck[0], 5 - a.neck[1]), paws=((30, 26, 10), (32, 23, 9))),
                    dict(hip=(0, 1), sho=(1, -5), neck=(-1, -1), nod=.04, jaw=.62, eye='fierce', paws=((26, 3, 10), (27, 3, 9)),
                         chips=((37, 9, 9, 1.9), (40, 4, -7, 1.6), (34, 15, -2, 1.5), (30, 2, 19, 1.6))),
                    dict(hip=(0, 1), sho=(.6, -4), neck=(-1, -.6), nod=.08, jaw=.3, eye='fierce', paws=((26, 3, 10), (27, 3, 9)), chips=((38, 1.4, 11, 1.4), (41, 1, -8, 1.2)))][i]
        return [dict(hip=(2.4, 0), sho=(4, 0), roll=.08, neck=(-1, 0), nod=0, jaw=.6, eye='fierce', paws=((a.sho[0] + 21, 15, 6), None), feet=((0, 0), (3, 0), (-1, 0), (0, 0))),
                dict(hip=(3, 0), sho=(5, -3), roll=.1, neck=(-1, -1), nod=.02, jaw=.5, eye='fierce', paws=((a.sho[0] + 19, 5, -4), None), feet=((0, 0), (4, 0), (-1, 0), (0, 0))),
                dict(hip=(1.4, 0), sho=(2.4, -1.4), neck=(-.4, -.6), nod=.08, eye='calm', feet=((7, 0), (2, 0), (0, 0), (0, 0)))][i]
    if act == 'joy':
        turn, tall = (1.05, .8, 1.08, .74, .66)[age], (19, 26, 34, 29, 28)[age]
        paws = lambda more: ((a.sho[0] - 3, tall + more, 17), (a.sho[0] + 5, tall - 2 + more, 14))
        return [dict(hip=(0, -2), sho=(-1, -3), neck=(0, -1), nod=.02, eye='glad'),
                up_on((5, 0), turn, up=a.spring * .4, nod=-.1, look=.3, eye='glad', paws=paws(0)),
                up_on((5, 0), turn + .05, up=a.spring, nod=-.14, look=.3, eye='glad', tip=.14, paws=paws(4)),
                dict(hip=(0, -1), sho=(0, -1.4), neck=(0, 0), nod=.06, eye='glad')][i]
    if act == 'trip':
        n = a.neck[1]
        return [dict(hip=(1, 1), sho=(4, -6), neck=(1, -5), nod=.4, feet=((-8, 0), (3, 1), (1, 0), (-3, 2)), eye='calm'),  # one foot on the other
                dict(hip=(5, 9), sho=(7, -a.sho[1] + a.chest[1] * .8), neck=(0, 6 - a.chest[1] * .8 - n), nod=.7, eye='shut', paws=((a.sho[0] - 6, 3, 15), (a.sho[0] - 5, 3, 14)), hinds=((a.hip[0] + 1, 17, 9), (a.hip[0] - 3, 22, 8))),  # its nose in the grass
                dict(hip=(4, a.belly[1] * .8 - a.hip[1]), sho=(3, a.belly[1] * .74 - a.sho[1]), neck=(-1, 6.4 * a.head - a.belly[1] * .74 - n), nod=0, eye='shut', paws=((a.sho[0] + 15, 2.8, 13), (a.sho[0] + 13, 2.8, -13)), hinds=((a.hip[0] - 7, 3, 11), (a.hip[0] - 9, 3, 9))),
                dict(pose(age, 'sit', 0), look=.75, eye='half'), dict(pose(age, 'sit', 0), look=-.35, nod=-.02),  # and did anybody see?
                dict(hip=(0, -1), sho=(0, -1), neck=(0, 1), nod=-.02, look=.3)][i]
    return dict(puff=b * .8, sho=(0, -.4 * b), neck=(0, -b * .5), nod=(.1, .14, .2, .14)[i], look=(.12, .12, .2, .24)[i], eye=('calm', 'calm', 'calm', 'shut')[i] if age else 'calm')


def modelled(row, act, i, age, coat):
    clay = Small(CELLS[age], row == 1, AGES[age].k)
    body(clay, row == 1, age, coat, **pose(age, act, i))
    buried(clay)
    c = clay.paint()
    soft = c.a & (clay.hand < 0)
    c.c = np.where(soft, tidy(c.c, soft), c.c)  # no speck where two limbs meet
    if coat == 'black':  # a line of light on whatever of it looks up: it must be seen by night too
        c.c = np.where(c.a & move(c.c == INK, 0, 1) & ~move(c.a, 0, 2) & (c.c // 8 == RAMP['jet']) & (c.c % 8 > 0), C('jet', 4), c.c)
    return c


@lru_cache(None)
def sunk(age):
    """How far under the ground line its nearest foot is drawn as it stands: it is as much everywhere, so that it never jumps."""
    c = modelled(0, 'idle', 0, age, 'brown')
    return int(np.where(c.a.any(1))[0][-1]) - FLOOR[c.h] - 1 - (age > 1)


def draw(row, act, i, age, coat):
    c, up = modelled(row, act, i, age, coat), -sunk(age)
    c.c, c.glow = move(c.c, 0, up, -1), move(c.glow, 0, up, -1)
    assert not (c.a[0].any() or c.a[-1].any() or c.a[:, 0].any() or c.a[:, -1].any()), ('touches its border', act, i, row, age)
    return c


if __name__ == '__main__':
    import sys
    from pets import ACTS
    coat = next((q for q in sys.argv[2:] if q in COATS), 'brown')
    ages = [int(q) for q in sys.argv[2:] if q.isdigit()] or range(5)
    frames = [(act, i) for act, n, _, _ in ACTS + MORE for i in range(n)]
    sheets = []
    for age in ages:
        n = CELLS[age]
        wide = 1440 // n
        sheet = Image.new('RGBA', (min(wide, len(frames)) * n, -(-len(frames) // wide) * 2 * n), (98, 163, 74, 255))
        for j, (act, i) in enumerate(frames):
            for row in (0, 1):
                sheet.alpha_composite(draw(row, act, i, age, coat).image(), (j % wide * n, (j // wide * 2 + row) * n))
        sheets.append(sheet)
    out, y = Image.new('RGB', (max(s.width for s in sheets), sum(s.height for s in sheets))), 0
    for s in sheets:
        out.paste(s.convert('RGB'), (0, y))
        y += s.height
    out.save(sys.argv[1])
