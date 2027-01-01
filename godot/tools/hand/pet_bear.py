"""The bear beside the hero at its five ages: a cub that trips over its own feet, a young one all legs, one with moss on its shoulders and a robin that
has decided to stay, one with a thicket on its back and budding boughs for antlers, and a hill that walks: pines, a birch, a spring that runs down its
leg. In the great ones' clay (clay.py); what grows on it is pictures rooted in the clay, always up whatever its back does. The two little ones' heads
are placed by hand. `python pet_bear.py OUT.png [age ...] [coat] [season]`: every frame, large."""
from functools import lru_cache

import numpy as np
from beasts import bound
from clay import FAR, Clay, Joint, Skin, grit
from clay import fur as hair
from kit import *
from pet_dog import faced
from seasons import TURN, turned, white
from trees import ROOM, SMALL, crown, trim

CELLS = (32, 48, 72, 96, 128)
STRIDES = (4.75, 5, 5.5, 6.25, 7)  # none under 4.75: at the hero's own pace its feet would slide (Gait.MAX_FPS). The heavier, the longer: fewer steps
COATS = ('brown', 'black', 'honey')
YEAR = {4: ('spring', 'autumn', 'winter')}  # the ages that have the year's seasons on their back, each a sheet more; the plain one is summer's
FACE = {3: (57, 51), 4: (79, 77)}  # where its face is on the first frame, under its boughs (pets.py)
MORE = (('trip', 6, 8, False), ('carry', 6, 10, True))  # over its own feet; and back with a honeycomb in its mouth
FLOOR = {32: 26, 48: 38, 72: 60, 96: 82, 128: 110}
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
    feet; `claw`: how long; `tuft`: how rough its coat; `spring`: how high it leaps for joy; `hand`: a head by hand; `antler`: how big; `turf`: what
    grows on its back: how far up from the line of its back it starts, and between where along it."""
    torn = False
    hand = turf = None
    antler = 0

    def __init__(self, **k):
        self.__dict__.update(k)


AGES = (
    Age(k=.42, hip=(-9, 15), sho=(6, 16), rump=(10, 10, 10.5), belly=(11, 10, 11), chest=(9.6, 10, 10), hump=(0, 0), neck=(11, 11), head=1.4, snout=.5, ear=1.3,
        leg=(6.6, 5.8, 5.4), wide=6.4, claw=0, tuft=0, spring=2, hand=CUB),
    Age(k=.56, hip=(-12, 21), sho=(8, 22), rump=(9.6, 9.8, 9), belly=(12, 8.6, 9), chest=(10, 10, 9.2), hump=(6, .5), neck=(14, 9), head=1.16, snout=.86, ear=1.2,
        leg=(6, 4.8, 4.8), wide=6.4, claw=.5, tuft=.4, spring=1, hand=YOUNG),
    Age(k=.72, hip=(-13.6, 20.6), sho=(9.6, 22.4), rump=(11, 11, 11), belly=(14, 10.4, 11), chest=(11, 11.4, 11), hump=(6.6, .92), neck=(17.6, 4.6), head=1.12, snout=.92, ear=1.12,
        leg=(7, 5.6, 5), wide=7.2, claw=.8, tuft=.7, spring=6, turf=(7, 8, 34)),
    Age(k=.9, hip=(-14, 21), sho=(10, 23.4), rump=(11.5, 11.5, 11.5), belly=(14.4, 11, 11.6), chest=(11.4, 12, 11.8), hump=(8, 1.1), neck=(19.4, 3), head=1.1, snout=.98, ear=1.,
        leg=(7.4, 6, 5.2), wide=7.6, claw=1, tuft=1, spring=4, torn=True, antler=1.05, turf=(5, -16, 38)),
    Age(k=1.06, hip=(-14.6, 21), sho=(10.4, 23.6), rump=(12, 12.4, 12), belly=(15, 12.4, 12.2), chest=(12, 12.4, 12.4), hump=(9, 1.24), neck=(21, 2), head=1.08, snout=1., ear=.96,
        leg=(7.8, 6.4, 5.4), wide=8, claw=1, tuft=1.1, spring=3, torn=True, antler=1.1, turf=(3, -18, 40)),
)


class Small(Clay):
    """The great ones' clay at this one's size: `k` of theirs."""

    def __init__(self, n, away, k):
        super().__init__(n, n, (n // 2 - 2, FLOOR[n]), -YAW if away else YAW)
        self.view, self.k, self.deep = self.view * k, k, .22
        self.grown = np.zeros((n, n), int)  # which of what grows on it each pixel is
        self.feet = []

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

    def of(self, *groups):
        """Where it is made of these."""
        return np.isin(self.part, [n for n, own in enumerate(self.skins) if own.group in groups])

    def plant(self, at, cel, blown=0., near=1.5):
        """A picture (its `foot`) rooted at the point `at`, always up, whatever the back under it does; `blown`: how far the wind has its top."""
        x, y, z = self.see(at)
        ys, xs = np.nonzero(cel.a)
        up = cel.foot[1] - ys
        sx, sy = np.round(x + xs - cel.foot[0] + blown * (up / 20) ** 1.5 * (up > 0)).astype(int), np.round(y - up).astype(int)
        z = z + near + .3 * up
        on = (sx > 0) & (sy > 0) & (sx < self.w - 1) & (sy < self.h - 1)
        ys, xs, sx, sy, z = ys[on], xs[on], sx[on], sy[on], z[on]
        on = z >= self.z[sy, sx]
        seen = np.zeros(cel.c.shape, bool)
        seen[ys[on], xs[on]] = True
        whole = seen & (np.arange(cel.h)[:, None] == ys[on].min() if on.any() else False)
        for _ in range(cel.w + cel.h):  # what shows of its foot behind a rise, and of nothing else of it, is a stain
            whole = grow(grow(whole)) & seen
        on &= whole[ys, xs]
        ys, xs, sx, sy, z = ys[on], xs[on], sx[on], sy[on], z[on]
        self.hand[sy, sx], self.shine[sy, sx], self.z[sy, sx], self.grown[sy, sx] = cel.c[ys, xs], cel.glow[ys, xs], z, self.grown.max() + 1

    def paint(self):
        """What grows throws its shade on what it stands before."""
        c = super().paint()
        for dx, dy, by in ((1, 0, -2), (0, 1, -2), (-1, 0, -1), (0, -1, -1)):
            it = move(self.grown, dx, dy, 0)
            c.shade((it > 0) & (it != self.grown) & (move(self.z, dx, dy, FAR) > self.z + .5), by)
        for upper, lower in (('turf', 'coat'), ('snow', 'turf')):
            c.shade(self.of(lower) & move(self.of(upper), 0, 1) & (self.hand < 0), -2)
        return c


def mix(a, b, k):
    return np.asarray(a, float) * (1 - k) + np.asarray(b, float) * k


EYES = {  # one near, one far, where the head is clay: k ink, y its eye, g the light in it, d what is dark of its coat
    'calm': ('dd.', 'kyk', '.k.'), 'old': ('ddd.', 'kgyk', '.kk.'), 'fierce': ('kd..', 'dkkd', '.yyk', '..k.'), 'shut': ('...', 'kkk', '.d.'), 'half': ('ddd', 'kyk', '...'), 'glad': ('.kk', 'k..', '...')}
HONEY = ((('.AbA.', 'AbAbA', '.aba.', '..a..', '..a..'), (2, 1)), (('..AAbA..', '.AbAAbA.', 'AAAbAAbA', 'abAAbAa.', '.aabaa..', '..a.a...', '..a.....', '....a...'), (3, 2)))
RAG = Skin('red', 1, (.05,), group='rag', line=0)
STRAP = Skin('oxblood', 1, (-.2, .3, .72), group='strap', line=0)


def collar(clay, a, breast, head):
    """The red rag it was bought in, tied round its neck and never taken off; it has got short. Under it, once it is grown, a strap."""
    way = head - breast
    way = way / np.linalg.norm(way)
    at = mix(breast, head, .5 if a.hand else .66)
    p = clay.whereabouts() - at
    along = p @ way
    near = np.linalg.norm(p - along[..., None] * way, axis=-1) < a.chest[1] + 4
    if a.torn:
        clay.wear(near & (np.abs(along + 3) < 1.7), STRAP)
    wide = 1.8 / min(1, a.k * 1.5)
    clay.wear(near & (np.abs(along) < wide), RAG)
    knot = at + np.array((-.4, .2, 1.)) * (a.chest[1] * .38 + 2.8 * a.head)
    for f, u in ((-6, -4), (-3.6, -7)):  # its two ends, over its shoulder
        clay.limb([knot, knot + (f * .5, u * .4, 2), knot + (f, u, 2)], (wide, wide * .94, wide * .7), RAG)


# ---------------------------------------------------------------- what grows on it

def rooted(rows, key):
    """A small thing placed by hand, its foot the middle of its last row."""
    rows = rows.strip('\n').split('\n') if isinstance(rows, str) else rows
    c = Cel(max(map(len, rows)), len(rows))
    c.map(0, 0, rows, key)
    xs = np.nonzero(c.a[-1])[0]
    c.foot = [int(xs[0] + xs[-1]) // 2, c.h - 1]
    return c


def pine(tall, wide, tiers):
    """One no higher than a hand: tiers of boughs, each dark under the one above, its hem in teeth."""
    c, cx, foot = Cel(2 * wide + 5, tall + 1), wide + 2, tall - 2
    c.rect(cx, foot - 1, cx + (wide > 4), tall, C('timber', 0))
    c.rect(cx, foot - 1, cx, tall, C('timber', 2))
    step = (foot - 1) / (tiers + .35)
    for k in range(tiers, 0, -1):
        apex, base = 1 + max(0, (k - 1) * step - 1.5), round(1 + (k + .35) * step)
        w = 1.2 + (wide - 1.2) * (k / tiers) ** .85
        for y in range(round(apex), base + 1):
            f = max(0, y - apex) / (base - apex)
            half = .4 + (w - .4) * f ** 1.15
            for x in range(int(np.ceil(cx - half)), int(cx + half) + 1):
                u = (x - cx) / max(half, .8)
                if y < base or abs(x - cx) >= w - .6 or (x - cx + k) % 3:
                    c.dot(x, y, C('pine', round(4.4 - 1.9 * (u + 1) + .7 * (f > .55) - 1.3 * (k > 1 and f < .5) + .4 * (u < -.6))))
    c.dot(cx, 0, C('pine', 4))
    c.foot = [cx, tall]
    return c


def leafy(w, h, seed, lumps, ramp='leaf', trunk=(), **look):
    """A crown of the world's own trees (trees.crown), cut small; on a white `trunk` it is a birch."""
    leaves = crown(w, h, lumps, seed, ramp, shape=SMALL, gap=(3, 2), fray=4, **dict(dict(dark=2, calm=.1), **look))
    c = Cel(leaves.w, leaves.h)
    for x, y0, y1, tone in trunk:
        c.rect(ROOM + x, ROOM + y0, ROOM + x, ROOM + y1, C('plaster', tone))
    for x, y, *_ in trunk[:1]:
        for d in range(y + 1, trunk[0][2], 3):
            c.dot(ROOM + x + d // 3 % 2, ROOM + d, C('stone', 0))
    c.put(leaves, 0, 0)
    if not trunk:
        c.c[ROOM + h - 2:] = -1
    return trim(c, trunk[0][0] + ROOM if trunk else None, False)


def berried(c):
    for x, y in ((3, 7), (7, 4), (9, 8), (12, 5), (15, 8), (6, 10)):
        x, y = c.foot[0] - 9 + x, c.foot[1] - 12 + y
        if c.a[y:y + 2, x:x + 2].all():
            c.dot(x, y, C('red', 4))
            c.dot(x + 1, y, C('red', 2))
            c.dot(x, y + 1, C('red', 2))
    return c


BARE = rooted('''
......t..t.....
..t...T..t..t..
...t..T.t..t...
...T..WT..T....
t..TT.W..TT..t.
.t..TTWw.T..t..
..tt.TWwTT.tt..
....TTWwT.TT...
......WwTTT....
......WwT......
......kw.......
......Ww.......
......Ww.......
......Wk.......
......Ww.......
......Ww.......
......kw.......
......Ww.......
......Ww.......
......Wk.......
......Ww.......
......Ww.......''', {'t': C('timber', 3), 'T': C('timber', 3), 'W': C('plaster', 4), 'w': C('plaster', 2), 'k': C('stone', 0)})


def snowed(c):
    """Snow on whatever of it can hold some: two pixels side by side that look up."""
    top = c.a & ~move(c.a, 0, 1)
    top &= move(top, 1, 0) | move(top, -1, 0)
    c.fill(top, 'snow', 5)
    return c


@lru_cache(None)
def green(season):
    """All it may carry, by name."""
    birch = leafy(18, 24, 1, [(9, 8, 5, 6, 0), (5, 11, 4, 3.4, .1), (12, 11, 4, 3.4, -.05), (9, 5, 4, 3.6, .2)], dark=3, trunk=((8, 9, 22, 5), (9, 9, 22, 3)))
    had = {
        'pine_1': pine(24, 6, 4), 'pine_2': pine(17, 5, 3), 'pine_3': pine(11, 4, 2), 'birch': birch, 'fern': FERN,
        'bush_1': leafy(22, 16, 3, [(6, 11, 5.5, 4.6, .05), (15, 11, 5.5, 4.6, -.05), (10, 7, 6, 5.4, .2)], 'pine', bright=5, dark=1),
        'bush_2': berried(leafy(19, 13, 2, [(5, 9, 4.4, 3.8, .05), (13, 9, 4.4, 3.6, -.05), (9, 6, 5, 4.4, .2)])),
        'bush_3': leafy(12, 9, 1, [(4, 6, 3.2, 3, .1), (8, 6, 3, 2.6, 0)], 'grass' if season == 'summer' else 'leaf', bright=5, dark=1),
    }
    if season == 'winter':
        return {name: snowed(BARE) if name == 'birch' else white(c, 3, lift=1) for name, c in had.items()}
    for name, (spring, autumn) in {'birch': ('fresh', ('gold', 'honey')), 'bush_3': ('white', ('red', 'rust')), 'fern': ('fresh', 'rust')}.items():
        if season != 'summer':
            had[name] = turned(had[name], spring if season == 'spring' else autumn, 3)
    return had


def twinkles(c, i):
    """Fireflies in it by night, each of them coming and going."""
    out = Cel(c.w, c.h)
    out.c, out.glow, out.foot = c.c, c.glow.copy(), c.foot
    g = rng(c.h * 31 + c.w)
    ys, xs = np.nonzero(c.a & (np.arange(c.h)[:, None] < c.h * .8))
    for n, at in enumerate(g.choice(len(xs), 2 + 2 * (c.h > 15) + 2 * (c.h > 20), replace=False)):
        x, y, now = xs[at], ys[at], (i + n * 3 + c.h) % 4
        if now == 1:
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                if 0 <= x + dx < c.w and 0 <= y + dy < c.h and c.a[y + dy, x + dx]:
                    out.glow[y + dy, x + dx] = C('leaf', 4)
        if now < 3:
            out.glow[y, x] = C('leaf', 6 if now == 1 else 5)
    return out


FERN = rooted('''
.....55......
.55..54..55..
5445.54.5443.
54.5454454.3.
3..544443...3
.55.5443.443.
5444444344433
4..5444333..3
....4433.....
.....33......''', {str(t): C('leaf', t) for t in range(7)})
SPRIG = {season: [rooted(r, {str(t): code for t, code in enumerate(tones)}) for r in (  # a bud, two leaves, a bunch of them, and another
    ('.5.', '554', '.4.'), ('55..', '.55.55', '..454.', '..43..', '..3...'), ('..55...', '5.554.5', '5545555', '.554443', '55443.4', '.4.433.', '...3...'),
    ('...5..', '.5.55.', '.55545', '554443', '5.4434', '..433.', '..3...'))] for season, tones in {
    'summer': [C('leaf', t) for t in range(6)], 'spring': TURN['white'][:6], 'autumn': TURN['gold'][:6]}.items()}
SPRIG['winter'] = [rooted(r, {'s': C('snow', 5), 'S': C('snow', 3)}) for r in (('.s.',), ('ss', 'SS'), ('.ss.', 'sssS', '.SS.'), ('.ss', 'ssS', '.S.'))]
CAPS = {'O': (C('ivory', 4), C('leaf', 6)), 'o': (C('ivory', 3), C('grass', 5)), 's': (C('ivory', 2), C('grass', 4)), 'g': C('ivory', 1), 'w': C('ivory', 3), 'W': C('ivory', 1)}  # by night it is they that shine
TOADSTOOLS = tuple(rooted(r, CAPS) for r in (('...OOo...', '.OOOooos.', 'OOooooss.', 'Oooosssss', '..ggggg..', '...wwW...', '...wWW...', '...wwW...'), ('.OOo..', 'OOooss', 'Ooosss', '.gggg.', '..wW..', '..wW..'), ('.Oo.', 'Ooss', '.wW.', '.wW.')))
ROBIN = {  # b B its back, r R its breast, w its belly, k its eye, n its beak, t its tail
    'sits': ('...BBb..', '..BBkrnn', '..BbrrR.', '.BBbrrr.', 'bbBBbrr.', 'bbbBbww.', 't..bww..', '...l.l..'),
    'looks': ('...bBB..', '.nnrkBB.', '..RrrbB.', '..rrrbBB', '..rrbBBb', '..wwbBbb', '...wwb.t', '...l.l..'),
    'pecks': ('........', '...bb...', '.bbBBbb.', 'bbBBBbBb', 'bbbBbrkr', 't..wwrrn', '...l.l..'),
    'sleeps': ('...bb...', '..bBBb..', '.bBBkkr.', '.bBbrrrr', 'bbBbbrrr', 'bbbbwww.'),
    'up': ('.bb..b..', '.bBb.bb.', '..BBbBb.', '...BBkrn', '..bbrrr.', 'tbbBrrR.', 't...ww..'),
    'down': ('...BBb..', '..BBkrnn', '.bbbrrR.', 'bbBBrrr.', 'bBBbww..', 'bBb.....', '.b......')}
PLUMES = {'b': C('hide', 1), 'B': C('hide', 3), 'r': C('hair', 2), 'R': C('hair', 1), 'w': C('plaster', 4), 'k': INK, 'n': C('amber', 2), 't': C('hide', 1), 'l': C('hide', 1)}


TUFTS = {  # what there is here and there in the grass
    'summer': (('5.5.', '.454', '.44.'), ('.w.', 'wyw', '.g.'), ('.p', 'pg')), 'spring': (('5.5.', '.454', '.44.'), ('.y.', 'ywy', '.g.'), ('.w', 'wg')),
    'autumn': (('5.5.', '.454', '.44.'), ('a.', 'ra'), ('.r', 'a.')), 'winter': ()}
BLOOMS = {'5': C('moss', 4), '4': C('moss', 3), 'w': C('plaster', 5), 'y': C('amber', 4), 'g': C('leaf', 3), 'p': C('petal', 3), 'a': C('amber', 3), 'r': C('tile', 3)}


def upon(joint, size, f, s, sink=1.):
    """A point on top of the ball `size` held by `joint`, `f` ahead of its middle and `s` to its right."""
    return joint(f, size[1] * np.sqrt(max(0, 1 - (f / size[0]) ** 2 - (s / size[2]) ** 2)) - sink, s)


def upon_joint(joint, size, f, s, lean):
    return joint.to(f, size[1] * np.sqrt(max(0, 1 - (f / size[0]) ** 2 - (s / size[2]) ** 2)) - .6, s, pitch=lean)


def turf(clay, a, back, long, skin, more=0.):
    """Moss or grass over its back, whichever way that lies: in hummocks, and down both its flanks in locks."""
    level, first, last = a.turf
    level += more
    if a.antler and not more:
        for f, u, s, r in ((-6, 9, 3, 5.4), (1, 9.6, 5, 5), (8, 8.6, 5, 5), (long - 9, 13, 5, 5.6), (long - 3, 15.6, 2, 7.4), (long + 6, 12, 4, 4.6)):
            clay.ball(back.to(f, u, s), (r, r * .8, r), skin)
    q = (clay.whereabouts() - back.at) @ back.r
    along, high = q[..., 0], q[..., 1]
    at = along / 4.2 + .35 * np.sin(along * .5)
    hangs = level - (3 + 2.6 * np.sin(np.floor(at) * 2.4)) * (1 - np.abs(2 * np.mod(at, 1) - 1)) + .06 * np.maximum(0, first + 4 - along) ** 2 + .06 * np.maximum(0, along - last + 4) ** 2
    clay.wear(clay.of('coat', 'turf') & (high > hangs) & (along > first) & (along < last), skin)


MOSS = Skin('moss', 1, (-.3, .2, .74), grain=hair(1.9, 5, .36), group='turf', line=0)
SOD = {'summer': MOSS, 'winter': MOSS, 'spring': MOSS.like(ramp='grass'), 'autumn': MOSS.like(ramp='dry', base=0)}
SNOW = Skin('snow', 2, (-.45, .1, .62), group='snow', line=2)
WOOD = Skin('timber', 1, (-.25, .3, .8), line=0)


def antlers(clay, head, size, old, season):
    """Two boughs out of its brow, a tine before, a fork behind, and whatever is out on them by then."""
    for k in (1, -1):
        at = lambda f, u, s: head(f * size - 1, 5 + u * size, (2.6 + s * size) * k)
        own = WOOD.like(group='antler%d' % k)
        clay.limb([at(0, 0, 0), at(-.6, 6, 2.6), at(.4, 13, 5.6), at(4, 19.6, 6)], (1.9, 1.6, 1.3, .7), own)
        clay.limb([at(-.6, 5, 2.4), at(5.4, 8, 4), at(9.4, 13, 4)], (1.4, 1.1, .6), own)
        clay.limb([at(0, 11, 4.6), at(-3.4, 15, 9), at(-3, 20, 10.6)], (1.3, 1, .6), own)
        for f, u, s, grown in ((4, 19.6, 6, 2), (9.4, 13, 4, 1), (-3, 20, 10.6, 3), (-1, 8.6, 3.6, 0), (6.4, 9, 4.2, 0)):
            clay.plant(at(f, u, s) - (0, 1, 0), SPRIG[season][grown if old else 0], near=2)


def spring(clay, pts, i, skins, ice):
    """A thread of water over whatever of it is in `skins`, through the points for as long as they go down: its sparkles run with it, a step a frame."""
    way, allowed = [clay.see(p) for p in pts], clay.of(*skins)
    down = next((n for n in range(1, len(way)) if way[n][1] - way[n - 1][1] < .5 * abs(way[n][0] - way[n - 1][0])), len(way))
    if down > 1:
        xs, ys, zs = zip(*way[:down])
        for run, y in enumerate(range(round(ys[0]), round(ys[-1]) + 1)):
            x, z = round(np.interp(y, ys, xs) + .9 * np.sin(run * .5)), np.interp(y, ys, zs)
            bright = grit(run - (0 if ice else 2 * i), 3) > .68
            for dx, tone in ((0, 5 if bright else 4), (1, 4 if bright else 3), (2, 1)):
                q = y, x + dx
                if allowed[q] and clay.z[q] < z + 9 and clay.grown[q] == 0:
                    clay.hand[q] = C('ice' if ice else 'water', tone)
                    clay.shine[q] = C('ice', 3) if bright and dx < 2 else -1


def grows(clay, age, act, i, back, fore, long, head, season):
    a, had = AGES[age], green(season)
    if a.turf is None:
        return
    high, big = a.hump
    hump = fore.to(-2.6, high, 0), (11 * big, 8 * big, 9.4 * big)
    rump = back, a.rump
    blown = {'walk': (-1, .4, 1, -1, .4, 1), 'carry': (-1, .4, 1, -1, .4, 1), 'windup': (-3, -5), 'attack': (6, 4, 1), 'joy': (1, -3, 3, 0), 'trip': (3, 7, 3, -2, 0, 0), 'fallen': (4,)}.get(act, (0, .5, 1, .5))[i]
    turf(clay, a, back, long, SOD[season])
    if season == 'winter':
        turf(clay, a, back, long, SNOW, 4.6)
    if age == 2:
        clay.plant(upon(*hump, -4, 3), FERN, blown)
        robin(clay, act, i, upon(*rump, -2, 0, 0), head(1, 8, 0))
        return
    antlers(clay, head, a.antler, age > 3, season)
    for n, (joint, f, t) in enumerate(((hump, -7, 8.4), (rump, -3, 9), (hump, 4, 8.6), (rump, 8, 8)) if age > 3 else ((hump, -2, 9), (hump, 5, 8.6))):
        if TUFTS[season]:
            clay.plant(upon(*joint, f, t, 2), rooted(TUFTS[season][n % 3], BLOOMS), near=2.4)
    if age == 3:
        for joint, f, t, name in ((hump, -4, -3, 'bush_1'), (rump, -7, -2, 'bush_1'), (hump, -11, 3, 'bush_2'), (rump, -9, 4, 'bush_3')):
            clay.plant(upon(*joint, f, t, 2), had[name], blown)
        clay.plant(upon(*hump, 3, 4, 2), FERN, blown)
        for f, t, n in ((6, 9, 0), (11, 9.6, 1), (1.4, 9.6, 2)):
            clay.plant(upon(*rump, f, t, 1), TOADSTOOLS[n], near=4)
        robin(clay, act, i, upon(*hump, -5, -3) + (0, 14 / a.k, 0), None)
        return
    stone = Skin('stone', 1, (-.3, .1, .5), line=0)
    clay.rock(upon_joint(*hump, 3, 6, .3), (4.4, 3.4, 3.6), stone, 12, .84)
    clay.rock(upon_joint(*hump, -3, 7.4, -.2), (3.4, 2.6, 3), stone, 15, .8)
    if season == 'winter':
        for f, t, r in ((3, 6, 3.6), (-3, 7.4, 2.8)):
            clay.ball(upon_joint(*hump, f, t, 0).to(0, 2.6, 0), (r, 1.6, r), SNOW)
    for joint, f, t, name in ((rump, -9, 2, 'pine_3'), (rump, 1, 2, 'birch'), (hump, -8, -2, 'pine_2'), (hump, -1, 0, 'pine_1'), (rump, -4, 7, 'bush_3'), (hump, -10, 7, 'bush_3'))[:4 if season == 'winter' else 6]:
        clay.plant(upon(*joint, f, t, 0), had[name] if season == 'winter' else twinkles(had[name], i), blown)
    paw = clay.feet[0]
    spring(clay, [hump[0](1, 6, 8), fore(3, 6, a.chest[2]), fore(2, 0, a.chest[2] + 2), *paw], i, ('coat', 'leg0', 'turf', 'paw0', 'snow'), season == 'winter')
    robin(clay, act, i, head(4 * a.antler - 1, 8.6 + 19.6 * a.antler, -2.6 - 6 * a.antler), None)


def robin(clay, act, i, perch, brow):
    """It was there one morning. It rides on the back, goes to the head when the bear sits or sleeps, and takes to the air from a fight."""
    how = {'idle': ('sits', 'sits', 'looks', 'pecks'), 'walk': ('sits', 'up', 'sits', 'looks', 'down', 'sits'), 'carry': ('sits', 'up', 'sits', 'looks', 'down', 'sits'), 'sit': ('sits', 'sits', 'looks', 'looks'),
           'sleep': ('sleeps', 'sleeps'), 'fallen': ('looks',), 'windup': ('up', 'down'), 'attack': ('up', 'down', 'up'), 'joy': ('sits', 'up', 'down', 'sits'), 'trip': ('up', 'down', 'up', 'sits', 'looks', 'sits')}[act][i]
    at = np.array(brow if brow is not None and act in ('sit', 'sleep', 'fallen') else perch, float)
    if how in ('up', 'down'):
        at += (-3, (3 if act in ('walk', 'carry') else 11) + 2 * (how == 'up'), 0)
    at[1] += min(0, clay.see(at)[1] - 16) / clay.k  # never out of its picture
    clay.plant(at, rooted(ROBIN[how], PLUMES), near=12)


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
    head = Joint(root(s[0] + a.neck[0] + neck[0], s[1] + a.neck[1] + neck[1], aside)).to(0, 0, 0, yaw=look + .3 * (a.antler > 0) if not away else -look * .4, pitch=-nod, roll=tip)
    breast = fore(-1, a.chest[1] * .24, 0)
    clay.limb([breast, fore(a.chest[0] * .4, a.chest[1] * .2, 0) * .5 + head(-3, .6, 0) * .5, head(-3.4 * a.head, -.4, 0)], (a.chest[1] * .86, a.chest[1] * .7, 5.6 * a.head), fur)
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
        clay.feet.append((mix(top, knee, .5) + (0, 0, a.leg[0] * .8), knee + (0, 0, a.leg[1] * .9), foot + (0, 0, a.leg[2])))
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
    return back, fore, long, head


def face(clay, away, age, coat, head, fur, fair, jaw, eye, comb):
    a, z, about = AGES[age], AGES[age].head, HAIR[coat]
    tone = lambda t: C(fur.ramp, fur.base + t)
    key = {'k': INK, 'y': about.eye, 'g': C('ivory', 4), 'n': INK, 'N': C('jet', 3), 'r': C('wine', 3), 'R': C('wine', 1), 'w': C('ivory', 4), 'z': tone(0), 'e': tone(0), 'd': tone(0),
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
                rows = EYES['old' if eye == 'calm' and a.antler else eye]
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


def modelled(row, act, i, age, coat, season='summer'):
    clay = Small(CELLS[age], row == 1, AGES[age].k)
    grows(clay, age, act, i, *body(clay, row == 1, age, coat, **pose(age, act, i)), season)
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


def draw(row, act, i, age, coat, season='summer'):
    c, up = modelled(row, act, i, age, coat, season), -sunk(age)
    c.c, c.glow = move(c.c, 0, up, -1), move(c.glow, 0, up, -1)
    assert not (c.a[0].any() or c.a[-1].any() or c.a[:, 0].any() or c.a[:, -1].any()), ('touches its border', act, i, row, age)
    return c


if __name__ == '__main__':
    import sys
    from pets import ACTS
    coat = next((q for q in sys.argv[2:] if q in COATS), 'brown')
    season = next((q for q in sys.argv[2:] if q in SOD), 'summer')
    ages = [int(q) for q in sys.argv[2:] if q.isdigit()] or range(5)
    frames = [(act, i) for act, n, _, _ in ACTS + MORE for i in range(n)]
    sheets = []
    for age in ages:
        n = CELLS[age]
        wide = 1440 // n
        sheet = Image.new('RGBA', (min(wide, len(frames)) * n, -(-len(frames) // wide) * 2 * n), (98, 163, 74, 255))
        for j, (act, i) in enumerate(frames):
            for row in (0, 1):
                sheet.alpha_composite(draw(row, act, i, age, coat, season).image(), (j % wide * n, (j // wide * 2 + row) * n))
        sheets.append(sheet)
    out, y = Image.new('RGB', (max(s.width for s in sheets), sum(s.height for s in sheets))), 0
    for s in sheets:
        out.paste(s.convert('RGB'), (0, y))
        y += s.height
    out.save(sys.argv[1])
