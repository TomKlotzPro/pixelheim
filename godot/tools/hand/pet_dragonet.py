"""The crown's own dragon at its five ages: a hatchling, all head and belly; a young one, all legs; a dragonet with its first horns; a young dragon
with real wings; the crown's, under its red cloth. It is Fafnyr's kin (bosses.py): the same clay, hide, plates and wings, warmer and younger, its
heads placed by hand. `python pet_dragonet.py OUT.png [age ...]`: every frame, large."""
from functools import lru_cache

import numpy as np
from beasts import Stage, bound, trot
from clay import Clay, Joint, Skin
from pet_dog import cloth
from kit import *

CELLS = (32, 48, 72, 72, 96)
STRIDES = (4.75, 5, 5.25, 5.75, 6.5)  # none under 4.75: at the hero's own pace its feet would slide (Gait.MAX_FPS)
COATS = ('ember',)
MORE = (('fly', 4, 10, True),)  # what it does beside what they all do (pets.ACTS)
FLOOR = {32: 26, 48: 38, 72: 60, 96: 82}
YAW = .6  # towards us; away it is turned as much the other way
ALONG, UP = np.cos(YAW), np.cos(.36)  # what is left on the sheet of a pixel ahead, and of one up (Clay's `above`)

HIDE = Skin('oxblood', 2, (-.2, .3, .74), group='hide', line=1)


def plated(clay, cel, m, v):
    """Its belly's plates, each lit on its upper lip; and the fire that climbs behind them, from `clay.blaze[0]` to `[1]` along them."""
    k = np.mod(clay.ly, 3)
    cel.shade(m & (k < 1), -1)
    low, high = clay.blaze
    hot = m & (clay.ly >= low) & (clay.ly < high)
    tone = 1 + (np.abs(clay.lx) < 2).astype(int) - (k < 1)
    cel.fill(hot, 'flame', tone)
    cel.glow = np.where(hot, C('flame', 0) + tone + 1, cel.glow)


PLATE = Skin('slag', 2, (-.2, .24, .66), over=plated, group='plate', line=1)
LEG = HIDE.like(group=None)
CLAW = Skin('ivory', 1, (-.1, .4), line=1)
SPIKE = Skin('oxblood', 1, (.0, .5), line=1)
GOLD = Skin('amber', 2, (-.1, .3, .7), group='gold', line=1)
BEHIND, BEFORE = -1e5, 500.  # where its wings are: painted flat, one behind all the rest of it, one before

# Its heads, going right: the skull and the upper jaw, then the lower one, shut, ajar and wide. A letter: 0-5 its hide, h-J a horn, e E its eye, b c the
# plates under its jaw, t a tooth, r R its mouth, f-G the fire in it, q-s a bit of the shell.
HEADS = (
    ('''
....qsS......
...5qsS4.....
..455SS544...
.4555555544..
.35555554444.
.3344kk54454.
2234Ekk4444n4
.223ekk444444
2.23334444443''', {'shut': '''
..222333111..
...22b3333...
.....bbb.....''', 'ajar': '''
..2223krrkk..
...222kRRr...
....22bccb...
.....2bb.....''', 'wide': '''
..2223kxxfgk.
...22kxfgGG..
...222kffgG..
....22bccckc.
......bbbcc..'''}),
    ('''
.J...I........
.iJ..iI.......
..iJ45Ii......
..i4555554....
.2.35555544...
..2335555444..
2.233kk544454.
.22334Ek44444n
2..233ek444444
.2222333444443''', {'shut': '''
...2..33331111.
.......2b3333..
........bbb....''', 'ajar': '''
...2..233krrkk.
......22kRRrk..
.......2bcccb..
........bbb....''', 'wide': '''
...2..23kxxfgk.
......2kxfgGGk.
......22kffgG..
.......2bccckc.
.........bbbcc.'''}),
    ('''
.J....H..........
.JI...iH.........
..JI...iH5.......
..iJI..5555......
...iJI455555.....
.22.iii5555544...
.2222.355555444.54
..2222333kkk4444544
22222333kEEk44444n4
.22223333kkk4444444
...223333344444443''', {'shut': '''
.2222.33333441111..
..22...233333t33t..
........2b33333b...
..........bbbb.....''', 'ajar': '''
.2222.33333kktktk..
..22...223kkrrrrk..
.......22kRRRkc....
........2bbcccb....
..........bbb......''', 'wide': '''
.2222.3333kktfgktk.
..22...223krxfgGGG.
.......23kxxfggG...
.......22kkffgk....
........2bbkktc....
.........bbccccb...
...........bbbb....'''}),
    ('''
JI....Hi..............
.JI...iHi.............
.JIi...iHi............
..JIi...iHi...........
..iJIi...iH45.........
...iJIIi.455555.......
.....iJIi4555555......
.22....iii55555544.544
.2222...33kkk5444445544
..222233333kEEk4444444n4
2222233333333kk444444444
.2222233333344444444444
...22233333344444444443''', {'shut': '''
.22223.3333334444411111
.222....3333331111333..
..2.....2233333t3333t..
.........2bb333333bb...
...........bbbbbbb.....''', 'ajar': '''
.22223.333333kkktkktk..
.222....333kkrrrrrrk...
..2.....2kkRRRRrkc.....
.........2bbkkkcccb....
...........bbbbbbb.....''', 'wide': '''
.22223.333333kktfgkktk.
.222....333kkxxfgGGGG..
..2......3kxxxffgGG....
.........22kkxxffgk....
..........2bbkkkktc....
...........bbbcccccb...
.............bbbbbb....'''}),
    ('''
J......H................
JI.....iH...............
JIi....iHi..............
.JIi....iHi.............
.iJIi....iHi............
..iJIi....iHi...........
...iJIIi...iH455........
....iiJIIi.455555.......
.......iJIi4555555......
.222......iii55555544.444
..2222....33kkkk54444455444
...2222.33333kEEek4444444n4
.22222233333333kkk4444444444
2222222333333344444444444444
.....22233333344444444444443''', {'shut': '''
..22222.3333333344444411111.
.22222....333333311113333t..
..222.....22333333t3333333..
...........2bb333333333bb...
.............bbbbbbbbbb.....
...............bbbb.........''', 'ajar': '''
..22222.33333333kkktkkktkk..
.22222....33333kkrrrrrrrrk..
..222......223kkRRRRRRkc....
..........22bbkkkkkkccb.....
............bbbbbccccb......
..............bbbbb.........''', 'wide': '''
..22222.3333333kkktffgkkktk.
.22222....33333kkxxffgGGGGG.
..222......23kxxxxffggGGG...
..........223kkxxxxffgGk....
...........22bkkkxxfkktc....
............2bbbkkkkcccb....
..............bbbbbcccb.....
................bbbbb.......'''}),
)
AT = ((4, 7), (5, 8), (6, 10), (7, 11), (9, 13))  # where the neck enters

LIDS = (  # its eye, shut and half shut: where, and the letters
    {'shut': ((5, 5, '54'), (4, 6, 'k44k'), (4, 7, '3kk4')), 'half': ((5, 5, '54'), (4, 6, 'kkk'), (4, 7, 'ekk'))},
    {'shut': ((5, 6, '44'), (5, 7, 'k44k'), (6, 8, 'kk')), 'half': ((5, 6, '44'), (5, 7, 'kkk'), (6, 8, 'ek'))},
    {'shut': ((9, 7, '444'), (8, 8, 'k44k'), (9, 9, 'kk4')), 'half': ((9, 7, '444'), (8, 8, 'kkkk'), (9, 9, 'Eek'))},
    {'shut': ((10, 8, '444'), (11, 9, 'k44k'), (12, 10, 'kk4')), 'half': ((10, 8, '444'), (11, 9, 'kkkk'), (12, 10, 'Eek'))},
    {'shut': ((12, 10, '4444'), (13, 11, 'k444k'), (14, 12, 'kkk4')), 'half': ((12, 10, '4444'), (13, 11, 'kkkkk'), (14, 12, 'EEek'))})
KEY = {str(t): C('oxblood', t) for t in range(6)}
KEY.update({'k': INK, 'n': C('oxblood', 0), 'e': (C('amber', 3), C('flame', 1)), 'E': (C('amber', 4), C('flame', 3)), 'a': C('slag', 2), 'b': C('slag', 3), 'c': C('slag', 4), 'd': C('slag', 5),
            'h': C('slag', 1), 'H': C('slag', 2), 'i': C('slag', 2), 'I': C('slag', 4), 'J': C('slag', 5), 't': C('ivory', 4), 'r': C('red', 0), 'R': C('red', 2),
            's': C('blackiron', 3), 'S': C('blackiron', 2), 'q': C('blackiron', 4), 'x': C('red', 0), **{ch: (C('flame', t), C('flame', t)) for ch, t in zip('fFgG', (1, 2, 3, 4))}})

# a wing: its elbow, its wrist, the tips of its three fingers, where its skin comes back to its side; from the shoulder: forward, up, out
FOLDED = ((-9, 13, 7), (-2, 32, 9), (-42, 33, 6), (-48, 18, 9), (-37, 5, 11), (-20, -2, 9))
LOOSE = ((-10, 16, 9), (-5, 38, 14), (-42, 50, 16), (-56, 30, 18), (-43, 8, 16), (-20, -2, 11))
HIGH = ((-6, 19, 12), (-4, 46, 20), (-22, 72, 26), (-48, 58, 27), (-50, 26, 22), (-20, -2, 11))
WIDE = ((-6, 16, 14), (-5, 35, 30), (-28, 56, 50), (-58, 36, 48), (-50, 8, 34), (-20, -3, 11))
LOW = ((-3, 3, 18), (0, -7, 36), (-8, -40, 46), (-36, -36, 43), (-46, -12, 32), (-20, -3, 11))
AHEAD = ((3, 3, 18), (14, -6, 34), (26, -34, 44), (2, -42, 42), (-28, -22, 34), (-18, -3, 11))  # the far one, low: one sees it past its chest
RISING = ((-8, 15, 12), (-6, 31, 22), (-40, 24, 38), (-54, 6, 34), (-43, -6, 24), (-20, -3, 11))
TUCKED = ((-8, 8, 8), (4, 12, 14), (-28, 12, 13), (-38, 2, 14), (-30, -8, 13), (-18, -8, 10))


def mix(a, b, k):
    return np.asarray(a, float) * (1 - k) + np.asarray(b, float) * k


def between(a, b, k):
    return tuple(tuple(mix(p, q, k)) for p, q in zip(a, b))


class Small(Clay):
    """The great ones' clay at a young one's size: `k` of theirs."""

    def __init__(self, n, away, k):
        super().__init__(n, n, (n // 2 - 1, FLOOR[n]), -YAW if away else YAW)
        self.view, self.k, self.deep, self.blaze = self.view * k, k, .2, (0, 0)

    def limb(self, pts, radii, skin, smooth=True):
        super().limb(pts, [max(.55, r * self.k) for r in radii], skin, smooth)


class Age:
    """Its measures, those of a great dragon being Fafnyr's. `k`: a pixel of his, here; `tall`: how high its back is; `long`: from hip to chest;
    `chest`, `belly`, `hip`: half-axes; `neck`: its path from the chest, `thick` along it; `leg`: how thick its legs are; `wing`: how big its wings;
    `tail`: how long; `ridge`: how big what stands along its back; `spring`: how high it leaps for joy; `rest`: how its wings are held;
    `crowned`: it wears the cloth and the gold."""
    crowned = False

    def __init__(self, **k):
        self.__dict__.update(k)


AGES = (
    Age(k=.225, tall=24, long=.62, chest=(15, 14, 13), belly=(15, 15, 14), hip=(13, 12, 12), neck=((6, 8), (10, 13), (14, 18)), thick=(11, 10, 9), leg=.8, wing=.42, tail=.56, ridge=0, spring=14, rest=FOLDED),
    Age(k=.26, tall=38, long=.85, chest=(14, 13, 11), belly=(14, 10, 10), hip=(12, 11, 10), neck=((8, 6), (14, 18), (20, 30)), thick=(10, 9, 7.6), leg=.8, wing=.6, tail=.85, ridge=0, spring=18, rest=FOLDED),
    Age(k=.305, tall=34, long=.95, chest=(15, 14, 12), belly=(15, 11.6, 11), hip=(13, 12, 11), neck=((8, 6), (15, 18), (21, 32)), thick=(11, 9.6, 7.6), leg=.9, wing=.8, tail=.95, ridge=.8, spring=14, rest=FOLDED),
    Age(k=.355, tall=34, long=1, chest=(17, 16, 13.5), belly=(16, 13, 12), hip=(14, 13, 12), neck=((8, 6), (17, 20), (24, 36)), thick=(13, 10.6, 8.2), leg=1., wing=.95, tail=1., ridge=.95, spring=10, rest=FOLDED),
    Age(k=.43, tall=33, long=1, chest=(18, 16.5, 14.5), belly=(17, 14, 13), hip=(15, 13.5, 12.5), neck=((8, 6), (18, 21), (25, 39)), thick=(14, 11.4, 8.8), leg=1.1, wing=1., tail=1., ridge=1.1, spring=8, rest=FOLDED, crowned=True),
)


def wing(clay, j, s, pose, far):
    """`j`: its shoulder; `s`: 1 the right one, -1 the left. Flat skin between three fingers, dark under each and hollow at its edge, before all the
    rest of it; the `far` one behind all, and in the shade."""
    shoulder, elbow, wrist, *tips, root = [np.array(clay.see(j(f, u, o * s))[:2]) for f, u, o in ((0, 0, 0), *pose)]
    own, n = Stage(clay.w), clay.w
    ends, tone, big = tips + [root], 3 - far, clay.k * np.linalg.norm(j.r[:, 0])
    t = np.linspace(0, 1, 9)[:, None]
    for i in (2, 1, 0):
        a, b, o = ends[i], ends[i + 1], wrist if i < 2 else mix(wrist, elbow, .7)
        lip = (1 - t) ** 2 * a + 2 * t * (1 - t) * mix(mix(a, b, .5), o, .4) + t * t * b
        m = poly(n, n, [wrist, *lip, o])
        off = np.abs((own.x - wrist[0]) * (a - wrist)[1] - (own.y - wrist[1]) * (a - wrist)[0]) / max(1, np.linalg.norm(a - wrist))
        own.c.fill(m, 'membrane', tone + (off > 1.6 + 2 * big) * (not far) - (i == 2))
    for i, tip in enumerate(tips):
        if i and far or i == 1 and big < .3:  # what is far or small is told in fewer lines
            continue
        bow = mix(wrist, tip, .5) + (0, -1.6 * big * (2 - i))
        for p, q in ((wrist, bow), (bow, tip)):
            own.c.line(*p, *q, C('oxblood', 4 - far - (i == 1)))
    r = 4.4 * big
    own.form(own.limb((*shoulder, r), (*elbow, r * .8), (*wrist, max(.6, r * .55))), 'oxblood', [q - far for q in (5, 4, 3, 3)], (.3, .62, .86))
    if big > .3 and not far:
        own.c.dot(round(wrist[0]) + 1, round(wrist[1]) - 1, C('ivory', 4))
        own.c.dot(round(wrist[0]) + 1, round(wrist[1]) - 2, C('ivory', 4))
    m = own.c.a & (clay.z < (BEHIND if far else BEFORE))
    clay.hand[m], clay.shine[m], clay.z[m] = own.c.c[m], -1, BEHIND if far else BEFORE


def body(clay, away, a, low=0., pitch=0., roll=0., fwd=0., side=0., up=0., puff=0., neck=(0, 0), wings=None, tail=((0, 0), (0, 0)), feet=((0, 0),) * 4, curl=0., flat=0., blaze=(0, 0), coil=None):
    """All of it but its head, whose place it gives. `neck`: how far its head is moved (ahead, up), or `coil`, its neck's own path; `feet`: right fore, left fore, right hind, left
    hind; `tail`: how far its middle and its end swing (side, up); `up`: how high it is off the ground; `curl`: 1 its tail comes round before it;
    `flat`: 1 it lies, its legs folded beside it."""
    clay.blaze = [q * a.k for q in blaze]
    trunk = Joint((fwd, a.tall + low + up, side)).to(0, 0, 0, pitch=pitch, roll=roll)
    hip, chest = trunk.to(-18 * a.long, -4, 0, pitch=-pitch * .5), trunk.to(9 * a.long, 1, 0)
    clay.ball(chest, np.add(a.chest, puff), HIDE)
    clay.ball(trunk.to(-7 * a.long, -1, 0), np.add(a.belly, puff * .5), HIDE)
    clay.ball(hip, a.hip, HIDE)
    n = len(a.neck)
    pts = [chest.at + np.array((f, u, o), float) for f, u, o in coil or [(f + neck[0] * j / (n - 1), u + neck[1] * j / (n - 1), 0) for j, (f, u) in enumerate(a.neck)]]
    clay.limb([chest(-2, 2, 0)] + pts, (a.thick[0],) + a.thick, HIDE)
    way = [np.subtract(pts[j + 1], pts[j]) for j in range(n - 1)]
    under = [np.array((w[1], -w[0], 0)) / max(1e-6, np.hypot(w[0], w[1])) for w in way]
    deep = a.chest[1]
    clay.limb([trunk(-20 * a.long, -a.belly[1] * .7, 0), trunk(-6 * a.long, -a.belly[1] * .85, 0), chest(7, -deep * .62, 0), chest(a.chest[0] * .78, 0, 0) + under[0] * 1.5]
              + [pts[j + 1] + under[j] * a.thick[j + 1] * .42 for j in range(n - 1)], (6, 8, deep * .58, deep * .54) + tuple(t * .62 for t in a.thick[1:]), PLATE)
    if a.crowned:
        around = np.cross(way[0] / np.linalg.norm(way[0]), (0, 0, 1))
        at = mix(pts[0], pts[1], .62)
        clay.limb([at + (around * np.cos(t) + np.array((0, 0, 1)) * np.sin(t)) * a.thick[0] * .93 for t in np.linspace(0, 2 * np.pi, 15)], [3.4] * 15, GOLD)
        own = Stage(clay.w)
        cloth(own, [(*clay.see(p)[:2], r * a.k) for p, r in ((hip.at, a.hip[1]), (trunk(-6, 0, 0), a.belly[1] + 1), (chest.at, a.chest[1]))], False)
        m = own.c.a & (clay.part >= 0)
        clay.hand[m], clay.shine[m], clay.z[m] = own.c.c[m], -1, clay.z[m] + .5
    # its tail
    (t0, t1), ground, q = tail, 3.2 + up, a.tail
    spine = [hip(-6, 2, 0), hip(-20 * q, -4 + t0[1], t0[0] * .5), hip(-34 * q, -12 + t0[1], t0[0]), hip(-46 * q, -14 + t1[1] * .6, t0[0] * .4 + t1[0] * .7), hip(-57 * q, -10 + t1[1], t1[0])]
    spine = [np.array((p[0], max(p[1], ground + .8 * (4 - j)), p[2])) for j, p in enumerate(spine)]
    if curl:
        ring = [hip.at + np.array((f * q, u, o)) for f, u, o in ((-8, 0, 4), (-19, -8, 14), (-17, -11, 30), (-6, -12, 42), (6, -9, 48))]
        spine = [mix(p, np.array((r[0], max(r[1], ground + .8 * (4 - j)), r[2])), curl) for j, (p, r) in enumerate(zip(spine, ring))]
    clay.limb(spine, (a.hip[1] * .8, 7.2, 5, 3.4, 2.2), HIDE if not curl else HIDE.like(group='tail'))
    end, on = spine[-1], spine[-1] - spine[-2]
    on = on / np.linalg.norm(on)
    across = np.cross(on, clay.view[2])
    across = across / np.linalg.norm(across)
    clay.sheet([end + on * 14, end + on * 3 + across * 5, end - on * 3, end + on * 3 - across * 5], SPIKE)
    if a.ridge:  # what stands along its back
        stand = [mix(pts[1], pts[2], .7) + (-6, 3, 0), mix(pts[1], pts[2], .1) + np.array((-8, 5, 0)), mix(pts[0], pts[1], .3) + np.array((-9, 9, 0)), chest(-3, a.chest[1] - 1, 0), trunk(-8, a.belly[1] - 1, 0),
                 hip(-3, a.hip[1] - 1.4, 0), hip(-13, a.hip[1] - 5.4, 0), spine[1] + (0, 6, 0), spine[2] + (0, 4.4, 0)]
        for p, size in zip(stand, (3, 3.6, 4.2, 4.6, 4.6, 4.2, 3.8, 3.2, 2.6)):
            size *= a.ridge
            clay.limb([p, np.array(p) + (-size * .8, size * 1.7, 0)], (size * .8, .6), SPIKE)
    # its legs
    for j, (f, u) in enumerate(feet):
        s, front, w = 1 if j % 2 == 0 else -1, j < 2, a.leg
        top = chest(3, -4, a.chest[2] * .78 * s) if front else hip(-1, -1, a.hip[2] * .78 * s)
        foot = np.array(((14 if front else -17) * a.long + f + fwd * .3, 3.2 + u + up, side * .5 + (a.chest[2] * .9 + 5 * flat) * s), float)
        knee = mix(top, foot, .52) + (np.array((-4, 1, 2 * s)) if front else np.array((6, 2, 2.4 * s))) + np.array((0, 5 * flat, 5 * s * flat))
        heel = foot + ((-2, 6 * (1 - .6 * flat), 0) if front else (-6, 7 * (1 - .6 * flat), 0))
        clay.limb([top, knee, heel, foot], [r * w for r in ((8.6, 6.2, 4.4, 4.2) if front else (10.6, 7.8, 4.6, 4.2))], LEG)
        clay.limb([foot, foot + (6, -.4, 0)], (4.2 * w, 3.4 * w), LEG)
        for t in (-1, 1):
            clay.limb([foot + (8, -1.2, 2.4 * t), foot + (11, -1.6, 3 * t)], (1.6, 1.2), CLAW)
    over = -1 if away else 1
    for s, held in zip((-over, over), wings):  # the wing that goes behind it on the screen, then the one before it
        if held is None:
            continue
        root = trunk.to(4 * a.long, a.chest[1] * .7, a.chest[2] * .55 * s)
        root.r = root.r * a.wing
        wing(clay, root, s, held, s != over)
    return pts[-1]


def pose(age, act, i):
    """What an act moves, in a great dragon's pixels: the body's, then the head's (its eye, its jaw)."""
    a, less = AGES[age], .5 if age == 0 else 1  # the smallest is all head: it can't go far before it
    rest = a.rest
    folded = (rest if age > 2 else None, rest)  # a small one's far wing is lost behind it
    px = 1 / a.k  # one pixel of the sheet
    if act == 'walk':
        ahead, high = STRIDES[age] * px / ALONG, (2, 3, 3.2, 3.8, 4.4)[age] * px / UP
        if age == 0:
            hind, fore = [tuple(v * px for v in bound(i + n, STRIDES[0] / ALONG)) for n in (0, 3)]
            hop, tip = (0, .8, 1.8, .6, 0, 1.2)[i] * px, (.05, .16, .08, -.08, -.14, -.03)[i]
            flap = (0, .3, .8, 1, .7, .2)[i]
            return dict(low=hop, pitch=tip, feet=(fore, (fore[0] + 3, fore[1]), hind, (hind[0] + 3, hind[1])), neck=(0, tip * 20), wings=(between(rest, HIGH, flap),) * 2, tail=((0, 0), (0, 4 - hop))), 'calm', 'shut'
        step = [trot(i + n, ahead, high * m) for n, m in ((0, 1), (3, 1), (3, .7), (0, .7))]
        b = (0, 1, .4, 0, 1, .4)[i] * 3
        lag = (0, .6, 1, 0, .6, 1)[i]
        held = between(LOOSE, WIDE, .35 + .3 * lag) if age == 1 else between(rest, LOOSE, .1 + .25 * lag)  # the young one runs with its wings open, for nothing
        return dict(low=b, pitch=(.03, 0, -.03, .03, 0, -.03)[i], roll=(.04, .05, .02, -.04, -.05, -.02)[i], feet=step, neck=(3, -4 + b * .5), wings=(held if age in (1, 3, 4) else None, held),
                    tail=(((3, 2, 0, -3, -2, 0)[i], 2), ((-6, -2, 4, 6, 2, -4)[i], 5 - 3 * lag))), 'calm', 'shut'
    if act == 'sit':
        b = (0, .5, 1, .5)[i]
        sway = (0, 5, 0, -5)[i]
        up = (-10, -14, -10, -10, -9)[age]
        return dict(low=up + b, pitch=(.4, .62, .6, .6, .6)[age], puff=b, fwd=-2, feet=((-5, 0), (-3, 0), (11, 0), (12, 0)), neck=(-6, 1 + b), wings=folded, tail=((8, 0), (14 + sway, 3 * b)), flat=.2), 'calm', 'shut'
    if act == 'sleep':
        down = -(a.tall - a.belly[1] * .9)
        return dict(low=down, side=-6, puff=i * 1.6, flat=.8, curl=1., feet=((2, 0), (0, 0), (6, 0), (6, 0)), coil=((12, 1, 4), (20, -4, 18), (12, -7, 30)), wings=(None, TUCKED)), 'shut', 'shut'
    if act == 'fallen':
        down = -(a.tall - a.belly[1] * .85)
        return dict(low=down, flat=1, feet=((10, 0), (7, 0), (3, 0), (3, 0)), coil=((10 * less, 0, 0), (24 * less, -3, 2), (36 * less, -6, 5)), wings=(None, between(TUCKED, LOW, .35)), tail=((4, 0), (10, 0))), 'half', 'shut'
    if age > 2 and act in ('windup', 'attack'):  # it has learnt to stay up there (`wing`): it breathes from the air, on a beat of its wings
        neck, tip, blaze, jaw, puff, held = {
            'windup': (((-8, 3), .16, (20, 44), 'ajar', 1, (RISING, RISING)), ((-13, 6), .24, (30, 74), 'ajar', 2, (HIGH, HIGH))),
            'attack': (((12, -11), -.04, (44, 120), 'wide', 0, (HIGH, WIDE)), ((14, -12), -.07, (44, 120), 'wide', 0, (AHEAD, LOW)), ((8, -7), 0, (60, 90), 'ajar', 0, (RISING, RISING)))}[act][i]
        return dict(up=30 + 2 * i, pitch=tip, neck=neck, puff=puff, blaze=blaze, wings=held, feet=((-7, 8), (-11, 10), (-20, 9), (-17, 11)), tail=((0, 4), (0, 12 - 8 * i))), 'calm', jaw
    if act == 'windup':
        far, near = between(LOOSE, HIGH, .5 + .4 * i), between(LOOSE, HIGH, .4 + .4 * i)
        return dict(low=-3, pitch=.1 + .07 * i, fwd=-4 - 3 * i, neck=(-10 - 4 * i, 1 + 2 * i), puff=1 + i, blaze=((20, 44), (30, 74))[i], wings=(far, near), tail=((0, 0), (6 - 12 * i, 8)), feet=((3, 0), (3, 0), (0, 0), (0, 0))), 'calm', 'ajar'
    if act == 'attack':
        return [(dict(low=-4, pitch=-.06, fwd=5, neck=(12 * less, -12 * less), blaze=(44, 120), wings=(between(HIGH, WIDE, .4),) * 2, tail=((0, 2), (0, 12)), feet=((3, 0), (0, 0), (-3, 0), (-5, 0))), 'calm', 'wide'),
                (dict(low=-5, pitch=-.08, fwd=7, neck=(14 * less, -13 * less), blaze=(44, 120), wings=(between(LOOSE, WIDE, .8),) * 2, tail=((0, 2), (3, 14)), feet=((3, 0), (0, 0), (-4, 0), (-6, 0))), 'calm', 'wide'),
                (dict(low=-2, fwd=3, neck=(5, -6), blaze=(60, 90), wings=(LOOSE, LOOSE), tail=((0, 0), (4, 6))), 'calm', 'ajar')][i]
    if act == 'joy':
        s = a.spring * px * .28
        return [(dict(low=-5, pitch=-.06, neck=(2, -5), wings=(LOOSE, LOOSE), tail=((5, 0), (10, 8))), 'calm', 'ajar'),
                (dict(up=s, pitch=.24, neck=(-3, 3), wings=(HIGH, HIGH), feet=((4, 0), (2, 3), (-8, -2), (-5, 0)), tail=((-5, 0), (-10, 6))), 'calm', 'ajar'),
                (dict(up=s * .7, pitch=.05, neck=(0, 1), wings=(WIDE, WIDE), feet=((5, 0), (3, 2), (-6, 0), (-3, 2)), tail=((5, 0), (10, 10))), 'calm', 'ajar'),
                (dict(low=-3, neck=(2, -3), wings=(LOOSE, LOOSE), tail=((-3, 0), (-6, 6))), 'calm', 'shut')][i]
    if act == 'fly':
        lift = (26, 30, 35, 31)[i] if age > 1 else a.spring * (1, 1.4, 1.6, 1.3)[i]
        return dict(up=lift, pitch=(.08, .03, -.02, .04)[i], neck=(7, -6 - (0, 1, 2, 1)[i]), wings=((HIGH, WIDE, AHEAD, RISING)[i], (HIGH, WIDE, LOW, RISING)[i]), feet=((-7, 8), (-11, 10), (-20, 9), (-17, 11)),
                    tail=((0, 4), (0, (2, 6, 10, 6)[i]))), 'calm', 'shut'
    b = (0, .6, 1, .5)[i]
    return dict(puff=b, low=-.5 * b, neck=(0, b * 1.4), wings=(folded[0], between(rest, LOOSE, .12 * b)), tail=((0, 0), ((0, 3, 5, 3)[i], (0, 2, 4, 1)[i]))), 'calm', 'shut'


def head(age, eye, jaw):
    rows = [r for r in (HEADS[age][0] + HEADS[age][1][jaw]).split('\n') if r.strip()]
    wide = max(map(len, rows))
    art = [list(r.ljust(wide, '.')) for r in rows]
    for x, y, letters in LIDS[age].get(eye, ()):
        art[y][x:x + len(letters)] = letters
    return [''.join(r) for r in art]


def modelled(row, act, i, age):
    a, away = AGES[age], row == 1
    clay = Small(CELLS[age], away, a.k)
    how, eye, jaw = pose(age, act, i)
    at = body(clay, away, a, **how)
    rows, (ax, ay) = head(age, eye, jaw), AT[age]
    back = act == 'sleep'  # it lies curled, its nose by its tail
    clay.face(at, rows, KEY, near=3 if away and not back else 7, flip=back, mid=(len(rows[0]) - 1 - ax if back else ax, ay))
    c = clay.paint()
    far = clay.z == BEHIND
    c.c = np.where(far & grow(c.a & ~far & (c.c != INK)), C('membrane', 0), c.c)  # the line between its far wing and what stands before it
    return c


@lru_cache(None)
def sunk(row, act, age):
    """How far under the ground line its nearest foot is drawn, its shape having some depth: standing, always as in `idle`, so that it never jumps."""
    c = modelled(row, act, 0, age) if act in ('sit', 'sleep', 'fallen') else modelled(0, 'idle', 0, age)
    return int(np.where(c.a.any(1))[0][-1]) - FLOOR[c.h] - 1 - (age > 2)


def draw(row, act, i, age, coat):
    c, up = modelled(row, act, i, age), -sunk(row, act, age)
    c.c, c.glow = move(c.c, 0, up, -1), move(c.glow, 0, up, -1)
    return c


if __name__ == '__main__':
    import sys
    from pets import ACTS
    ages = [int(a) for a in sys.argv[2:]] or range(5)
    frames = [(act, i) for act, n, _, _ in ACTS + MORE for i in range(n)]
    sheets = []
    for age in ages:
        n = CELLS[age]
        wide = 1500 // (3 * n)
        sheet = Image.new('RGBA', (min(wide, len(frames)) * n, -(-len(frames) // wide) * 2 * n), (98, 163, 74, 255))
        for j, (act, i) in enumerate(frames):
            for row in (0, 1):
                sheet.alpha_composite(draw(row, act, i, age, 'ember').image(), (j % wide * n, (j // wide * 2 + row) * n))
        sheets.append(sheet)
    out = Image.new('RGB', (max(s.width for s in sheets), sum(s.height for s in sheets)))
    y = 0
    for s in sheets:
        out.paste(s.convert('RGB'), (0, y))
        y += s.height
    big(out, 3).save(sys.argv[1])
