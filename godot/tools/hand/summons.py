"""Those a skill calls, the ranger's and the necromancer's (scripts/summoned.gd): `python summons.py [wolf bear skeleton bone_giant]` draws them (all,
or only those named) into assets/world/summons, and writes every one's measures in summons.json.

None may be taken for a foe, by day or by night. What comes to the ranger carries the wood on its back: moss, and young leaves that give a
little light in the dark. What rises for the necromancer has a violet ember where its heart was, and brown sackcloth on it, not the crypt's
silver and violet."""
import os
import sys
import numpy as np
import foes
from beasts import WOLF, Pose, Stage, fur, on_four, stride, table
from clay import FAR, Clay, Joint, Skin
from clay import fur as hair
from foes import BACK, COLUMNS, FRONT, SIDE, rows, tilted
from foes_who import Skeleton
from great import mix
from kit import *

HERE = os.path.join(WORLD, 'summons')
ACTS = (('idle', 4, 4, True), ('walk', 6, 11, True), ('windup', 2, 6, True), ('attack', 3, 12, False), ('hurt', 1, 8, False), ('rise', 5, 9, False))
GLIMMER = {3: 2, 4: 3, 5: 4, 6: 5}  # a leaf's tone, and the light it gives at night


# ---------------------------------------------------------------- the wood's own

def leaves(c, floor, spots):
    """Leaves in the air, over a frame that is done: (across from the middle, up from the ground, tone, which way it lies)."""
    for x, y, tone, way in spots:
        x, y = c.w // 2 + x, floor - y
        for k, (dx, dy) in enumerate(((0, 0), (1, way))):
            if not c.a[y + dy, x + dx]:
                c.dot(x + dx, y + dy, C('leaf', tone - 2 * k))
                c.glow[y + dy, x + dx] = C('leaf', GLIMMER[tone] - k)


SHOOTS = ((.16, ((0, 0, 3), (0, 1, 4), (1, 2, 5), (-1, 2, 4))), (.66, ((0, 0, 3), (0, 1, 4), (-1, 2, 5), (-2, 2, 4), (1, 2, 4), (1, 3, 5))))  # how far along its back; across, up, a leaf's tone


def mantle(s, m, hx, hy, sx, sy, row):
    """Moss over its back, in tongues that hang down its side, and what grew out of it."""
    k = np.clip((s.x - hx) / (sx - hx), -.5, 1.5)
    top = np.where(m.any(0), m.argmax(0), 99)
    tongue = 2.2 + 1.1 * np.cos(s.x * 1.25) + .9 * np.cos(s.x * .7 + 1)
    over = m & (s.y - top < tongue + .8 * k) & (s.x > hx - 3)
    s.c.shade(move(over, 0, 1) & m & ~over, -1)
    s.c.fill(over, 'moss', np.where(s.y - top < 1, 4, np.where(s.y - top < 2 + (s.x < (hx + sx) / 2), 3, 2)))
    s.c.glow = np.where(over & (s.y - top < 2), C('leaf', 2), s.c.glow)
    for at, shoot in SHOOTS:
        x = round(hx + (sx - hx) * at)
        for dx, up, tone in shoot:
            y = int(top[x]) - 1 - up
            s.c.dot(x + dx, y, C('leaf', tone))
            s.c.glow[y, x + dx] = C('leaf', GLIMMER[tone])
            s.hand[y, x + dx] = True


# ---------------------------------------------------------------- the wolf: longer in the leg than the wood's own, and pale as birch

def art(rows):
    return rows.strip('\n').split('\n')


def howls(face):
    rows, (x, y) = HEADS[face]
    rows, at = tilted(art(rows), 52, (x, y))
    return '\n'.join(rows), at


HEADS = dict(WOLF)
_rows, (_x, _y) = WOLF['calm']
HEADS['calm'] = '\n'.join(['...4....4........', '...43...43.......'] + art(_rows)[1:]).replace('5555kkkkkkkkkk', '55552222kkkkkk'), (_x, _y + 1)  # its ears stand higher
HEADS['shut'] = WOLF['shut'][0].replace('rr', '44').replace('.........44......', ''), WOLF['shut'][1]
HEADS.update(howl=howls('shut'), back_howl=howls('back'))
BIRCH = dict(fur('linen'), o=C('moss', 2), O=C('moss', 1), y=(C('leaf', 5), C('leaf', 6)))


def roams(act, i):
    if act == 'idle':
        b, wag = (0, .5, 1, .5)[i], (0, .5, 1, .4)[i]
        return Pose((-7, 14.4), (4, 14 + b * .8), (7.6, 19 + b), ((4.2, 0), (7, 0), (-8.6, 0), (-5, 0)),
                    [(-10, 15.4, 1.5), (-13.2, 13 - wag * .4, 2.7), (-16, 8.8 + wag, 2.3), (-17.4 - wag * .6, 5.4 + wag * 1.4, 1.1)])
    if act == 'walk':
        a, b, c, d = stride(i, 6, 1.35)
        bob, lag = (0, 1.2, .5, 0, 1.2, .5)[i], (0, .7, 1.1, 0, .7, 1.1)[i]
        return Pose((-7.2, 13.6 + bob * .7), (4, 13.4 + bob), (9, 16.6 + bob * .8), ((4.6 + a[0], a[1] * 1.2), (5 + b[0], b[1] * 1.2), (-8 + c[0], c[1] * 1.2), (-7 + d[0], d[1] * 1.2)),
                    [(-10.4, 15.4 + bob * .5, 1.5), (-14, 15.4 - lag, 2.7), (-17.4, 13 + lag * 1.2, 2.2), (-20, 11 + lag * 1.8, 1)])
    if act == 'windup':
        return Pose((-8.6 - i * .5, 14.2), (1.6 - i, 9 - i * .6), (6 - i, 11 - i * .6), ((8, 0), (9.4, 0), (-10, 0), (-6, 0)),
                    [(-11.6, 16.6, 1.5), (-15, 18.6, 2.5), (-18, 18.4 + i, 1.9), (-20, 17.4 + i, 1)], 'snarl', 2)
    if act == 'attack':
        if i == 0:
            return Pose((-9.6, 11), (4, 15.4), (7.6, 19), ((13, 8), (10.4, 6), (-16, 2), (-12, 1)), [(-12.6, 12, 1.5), (-15.6, 11.4, 2.4), (-18, 10, 1.7), (-19.6, 9, 1)], 'bite', 1.5, up=3)
        if i == 1:
            return Pose((-7, 13.6), (5.4, 11), (8, 11.6), ((11.4, 0), (8, 1), (-10, 0), (-6, 2)), [(-10, 16, 1.5), (-13, 19, 2.4), (-15.4, 21, 1.8), (-17.4, 21.6, 1)], 'snarl', 1, dx=1)
        return Pose((-7, 13.6), (4, 11.6), (7.6, 14), ((6, 0), (7.4, 0), (-9, 0), (-5, 0)), [(-10.2, 15.4, 1.5), (-13.4, 15.6, 2.5), (-16.4, 13.6, 2), (-18.4, 11.6, 1)], 'calm', dx=1)
    if act == 'hurt':
        return Pose((-8.4, 11), (2, 14.4), (4, 19.4), ((7, 3), (6, 1), (-8, 0), (-4, 0)), [(-11.4, 11, 1.5), (-14, 7, 2.3), (-14.4, 3, 1.4)], 'ow', 1, dx=-1)
    if i < 2:  # rise: a mossy hump in the grass, and then not
        return Pose((-6.6, 4.4 + i * 2), (3, 4.6 + i * 2), (7.4, 5.4 + i * 3), ((8, 0), (6, 0), (-4, 0), (-8, 0)), [(-9.6, 4, 1.5), (-13, 2.6, 2.2), (-15.6, 1.8, 1)], 'shut', flat=True)
    up = (0, .8, 1)[i - 2]
    return Pose((-7, 11 + up * 2.6), (3, 11.6 + up * 3), (5.4, 16 + up * 4), ((4.4, 0), (7, 0), (-8.6, 0), (-5, 0)), [(-10, 12.6 + up, 1.5), (-13, 9.4 + up, 2.5), (-15.4, 5.6, 2), (-16.6, 3, 1)], 'howl' if i > 2 else 'shut')


FALLING = {  # act, frame: the leaves it leaves behind
    ('walk', 1): ((-17, 18, 5, 1),), ('walk', 2): ((-20, 15, 4, 1), (-12, 20, 5, -1)), ('walk', 3): ((-15, 17, 4, 1),), ('walk', 4): ((-19, 13, 5, 1),), ('walk', 5): ((-20, 17, 5, -1), (-21, 8, 4, 1)),
    ('attack', 0): ((-18, 17, 5, 1), (-12, 20, 4, -1), (-19, 6, 5, 1)), ('attack', 1): ((-9, 23, 5, 1), (15, 4, 4, 1)), ('hurt', 0): ((-6, 22, 5, 1), (-12, 18, 4, -1)),
    ('rise', 0): ((-14, 6, 5, 1), (-9, 13, 4, -1), (-1, 15, 5, 1), (8, 13, 5, -1), (14, 8, 4, 1), (-17, 2, 4, 1), (16, 3, 5, -1)),
    ('rise', 1): ((-15, 12, 5, -1), (-8, 19, 5, 1), (2, 21, 4, 1), (12, 17, 5, 1), (17, 10, 5, -1), (-18, 6, 4, 1)),
    ('rise', 2): ((-14, 19, 4, 1), (-4, 25, 5, -1), (14, 24, 5, 1), (18, 15, 4, 1), (-19, 11, 5, 1)),
    ('rise', 3): ((-13, 25, 5, 1), (17, 22, 4, -1), (-18, 17, 5, 1)), ('rise', 4): ((-17, 21, 5, 1), (18, 17, 5, 1)),
}


def wolf(row, act, i):
    s = Stage()
    p = roams(act, i)
    s.ramp = 'linen'
    on_four(s, row, p, {
        'ramp': 'linen', 'round': (4., 3.1, 5.), 'leg': (2., 1.3, 1.1), 'paw': 1.7, 'paws': (5, 4, 3, 2), 'neck': (4.4, 3.4), 'heads': HEADS, 'key': BIRCH,
        'tones': (4, 3, 2, 1), 'coat': mantle, 'tip': ('linen', 5)})
    x, y, r = p.tail[-1]  # the end of its tail goes before it through the dark, and whoever is lost may follow
    end = s.blob(s.mid + x + p.dx, s.floor - y - p.up, r + 1.6, r + 1.6) & s.c.a
    s.c.glow = np.where(end & (s.c.glow < 0), C('leaf', 4), s.c.glow)
    c = s.done()
    leaves(c, s.floor, FALLING.get((act, i), ()))
    return c


# ---------------------------------------------------------------- the risen: an old soldier under a sackcloth hood, who kept the spade

foes.FPS['rise'] = 8


class Risen(Skeleton):
    """It stands as one stands who was told to wait here, a long time ago: on its spade, one foot over the other."""
    key = {'z': (C('umbra', 3), C('umbra', 4)), 'Z': (C('umbra', 4), C('umbra', 4)), 'e': (C('umbra', 2), C('umbra', 3)), 'E': (C('umbra', 3), C('umbra', 4)),
           'P': C('thatch', 2), 'p': C('thatch', 1), 'q': C('thatch', 0), 'A': C('ash', 2), 'a': C('ash', 1)}
    drop = 3
    camps, blow, reach, sweep = (), 'overhead', 12, 3
    trail, burns = (C('votive', 4), C('votive', 3)), True
    carry = {FRONT: (-1.2, .42, -90), SIDE: (1.15, .42, -90), BACK: (1.2, .42, -90)}
    rest_off = {FRONT: (.66, .8), SIDE: (-.1, .8), BACK: (-.66, .8)}
    heads = {FRONT: rows('''..PP......
                            ...PPpp...
                            ..PPPppq..
                            .PPpppppq.
                            .Pp3443pq.
                            Pp344433pq
                            P4kk43kk3q
                            P3kz33zk2q
                            Pq33kk32qq
                            .Pq2k2k2q.
                            ..q.22.q..'''),
             SIDE: rows('''PP........
                           pPPPp.....
                           .qPPPPpp..
                           .PPPPPPpq.
                           PPPPpq443.
                           PPPpq44443
                           PPPpq43kk2
                           PPppq33kz.
                           .PPpq22222
                           .PPpq2k222
                           ..Ppq.2321'''),
             BACK: rows('''......pq..
                           ...PPpp...
                           ..PPPppq..
                           .PPPPPppq.
                           .PPPPpppq.
                           PPPPPpPppq
                           PPPPPpPppq
                           PPPPpPPppq
                           PPPPpPPppq
                           .PPPPPppq.
                           ..pPPppq..''')}
    faces = {FRONT: {'shut': [(3, 7, 'k'), (6, 7, 'k')], 'roar': [(3, 7, 'Z'), (6, 7, 'Z')]}, SIDE: {'shut': [(8, 7, 'k')], 'roar': [(8, 7, 'Z')]}}
    torso = {FRONT: '''44444433
                       .4KeKK3.
                       .4KEeK2.
                       .3eEEe2.
                       ..4332..
                       ...32...
                       .AAaAaa.
                       .AaAAaa.
                       .aAa.a..
                       ..a.....''',
             SIDE: '''.4443.
                      .4Ke4.
                      .4KE43
                      .3eE32
                      ..K32.
                      ..32..
                      .AAa..
                      .AaAa.
                      .aAa..
                      ..a...''',
             BACK: '''44444433
                      .4Ke3K3.
                      .4Ke3K2.
                      .3K43K2.
                      ..3K32..
                      ...32...
                      .AAaAaa.
                      .AaAAaa.
                      ..a.Aa..
                      .....a..'''}
    cape = {FRONT: '''.PPPp.ppq.
                      PPp....ppq
                      Pp......pq
                      p.......q.''',
            SIDE: '''.PPPPpq
                     PPPPpq.
                     PPpp...
                     .Pp....
                     .p.....''',
            BACK: '''.PPPPpppq.
                     PPPPPppppq
                     PPPpPPppqq
                     .PPpPPppq.
                     .pP..Pp.q.
                     ..p...q...'''}
    lies = Skeleton.lies.replace('ddcc', 'PPpp')
    planted = (13, -11, -94)

    def columns(self):
        return dict(COLUMNS, death=5, rise=5)

    def held(self, x, y, turn, p):
        """The spade."""
        self.tool(x, y, turn, [('line', -1, 7, 0, 1, 'timber', 3), ('poly', [(-2, -1.4), (-1.4, -1.4), (-1.4, 1.4), (-2, 1.4)], 'timber', 4), ('line', 5, 7, 0, 2, 'stone', 2),
                               ('poly', [(7, -2), (11, -2), (12.4, 0), (11, 2), (7, 2)], 'stone', 4)])

    def second(self, x, y, turn, p):
        """A hand on its hip, nothing in it."""

    def mid(self, f, p):
        self.paste(self.cape[f], self.top[0] + (-1.5 if f == SIDE else 0), self.top[1] + len(rows(self.cape[f])) - 1)

    def idle(self, f, p, i):
        super().idle(f, p, i)
        s = {FRONT: 1, SIDE: 0, BACK: -1}[f]
        p.hand = self.carry[f][:2]  # the spade stands still, whoever leans on it breathes
        p.feet = ((5.6 * s, 0), (-1 * s, 0)) if s else ((3.4, 0), (-.6, 0))
        p.hip, p.head = (-s or 1, 0), (-s * (i == 2), i == 2)

    def walk(self, f, p, i):
        """Off to work, the spade on its shoulder."""
        super().walk(f, p, i)
        bob = (0, .06, .1)[i % 3]
        p.hand, p.turn, p.level = {FRONT: ((-.8, .5 + bob), 112, 2), SIDE: ((.5, .42 + bob), 148, 2), BACK: ((.8, .5 + bob), 68, 0)}[f]

    def death(self, f, p, i):
        """Told that will be all, it salutes; then lets go of itself."""
        if i:
            return super().death(f, p, i)
        self.idle(f, p, 0)
        p.off, p.feet = {FRONT: (.62, -.62), SIDE: (.62, -.5), BACK: (-.62, -.62)}[f], ((0, 0), (0, 0))
        p.offlevel = 0 if f == BACK else 2

    def frame(self, f, anim, i):
        if anim == 'rise':
            self.figure(f, self.pose(f, 'idle' if i > 2 else 'hurt', 0))
            return self.grave((25, 16, 8, 2, 0)[i], (1, 1, .9, .6, .3)[i])
        if anim == 'death' and i > 1:
            self.fallen(min(i, 3))
            return self.grave(6 * (i == 4), (0, .5, .9)[i - 2])
        return super().frame(f, anim, i)

    def grave(self, deep, heap):
        """What was drawn, `deep` pixels under the ground, and the earth it moved."""
        c = self.cel
        c.c, c.glow = move(c.c, 0, deep, -1), move(c.glow, 0, deep, -1)
        c.c[self.ground - 1:] = c.glow[self.ground - 1:] = -1
        if heap:
            w = 9 * heap + 1.5
            for x, y, r, h in ((0, -1, w, 2.8 * heap), (-w * .62, -.4, w * .42, 1.8), (w * .6, -.2, w * .45, 1.9)):
                self.ball(x, y, r, h, 'soil', (4, 3, 2), ring=0)
            for x, y in ((-w - 2, 0), (w + 2, 0), (-w * .5, -4 * heap)):
                self.ball(x, y, 1, 1, 'soil', (4, 3, 2), ring=0)
            c.c[self.ground:] = -1
        c.outline()
        return c


# ---------------------------------------------------------------- the great bear: a hill that got up

LARGE = (('idle', 4, 4), ('walk', 6, 8), ('windup', 3, 6), ('attack', 3, 12), ('hurt', 1, 8), ('rise', 5, 7))


def grown(much=.78, seed=4):
    """Moss on whatever looks up, thick on the hump, and its light at night."""
    patch = noise(128, 128, 5, seed)

    def over(clay, cel, m, v):
        soft = patch[(clay.ly + 64).astype(int) % 128, (clay.lx + 64).astype(int) % 128]
        green = m & (clay.n[..., 1] > .42) & (soft > 1 - much)
        green |= (m & np.roll(green, 1, 0) & (soft > .42)) | (m & np.roll(green, 2, 0) & (soft > .55))
        cel.fill(green, 'moss', 1 + (v > .2).astype(int) + (v > .55) + (v > .85))
        cel.glow = np.where(green & (v > .6), C('leaf', 2), cel.glow)
    return over


COAT = Skin('cocoa', 1, (-.35, .1, .5, .9), rag=(1.8, 4), grain=hair(1.7, 7, .3), group='coat')
MOSSY = COAT.like(over=grown())
HEAD = COAT.like(group='head', rag=(1, 3))
SNOUT = Skin('umber', 1, (-.3, .15, .7), group='snout')
NOSE = Skin('jet', 0, (.1, .7), group='nose')
PAD = Skin('cocoa', 0, (-.2, .3, .8), group=None)
CLAW = Skin('ivory', 1, (-.1, .4), group='claw')
GAPE = Skin('wine', 0, (.2,), group='gape')
BEAR_KEY = {'k': INK, 'y': (C('leaf', 5), C('leaf', 6)), 'd': C('cocoa', 1), 'l': C('cocoa', 3), 'L': C('leaf', 5), 'm': C('leaf', 4), 'g': C('leaf', 3)}
BEAR_EYE = {'open': ['dd.', 'kyk', '.k.'], 'fierce': ['dd..', '.dd.', 'kyyk', '.kk.'], 'shut': ['...', 'kkk', '.d.']}
FROND = [['.L..m.', 'm.Lm..', '.mgL.L', '..gmg.', '..gg..'], ['.L.', 'mLm', '.g.']]


def bear(clay, away, low=0, rear=0, roll=0, side=0, nod=0, look=0, jaw=0, eye='open', puff=0, fwd=0, feet=((0, 0), (0, 0), (0, 0), (0, 0)), paw=None, chips=()):
    """`rear`: up on its hind legs; `feet`: how far forward and how high, fore right, fore left, hind right, hind left; `paw`: where the right fore one
    is, held up; `chips`: earth it threw."""
    root = Joint((fwd, 0, side))
    back = root.to(-15, 0, 0, pitch=rear).to(15, low, 0, roll=roll)
    for f, u, size, skin in ((-14, 21, (11.5, 11.5, 11.5), COAT), (-2, 21, (14, 10.5 + puff, 11 + puff), COAT), (10, 23.5, (11, 12 + puff, 11.5 + puff), COAT), (7, 30.4, (11, 8.5 + puff, 9.6), MOSSY), (-8, 28.4, (11, 6 + puff, 9), MOSSY)):
        clay.ball(back.to(f, u, 0), size, skin)
    clay.ball(back.to(-25, 22, 0), (3, 3.4, 3.2), COAT)
    head = back.to(23, 24, 0, pitch=-nod - rear * .75, yaw=look)
    clay.limb([back(12, 25, 0), head(-1, 0, 0)], (10, 7.6), COAT)
    clay.ball(head, (7.4, 7.2, 7.8), HEAD)
    for k in (1, -1):
        clay.ball(head.to(-2.4, 6.6, 5.6 * k), (1.7, 2.9, 2.7), HEAD.like(group='ear%d' % k, rag=None))
    clay.limb([head(4, -1.4, 0), head(9, -2.2, 0), head(12.6, -2.4, 0)], (4.6, 3.7, 3), SNOUT)
    clay.ball(head.to(14.6, -1, 0), (1.9, 1.7, 2.1), NOSE)
    if jaw:
        under = head.to(3, -4, 0, pitch=-jaw)
        clay.limb([under(1, .8, 0), under(8, .6, 0)], (3, 2.2), GAPE)
        clay.limb([under(0, -1.4, 0), under(5, -1.6, 0), under(9, -1.2, 0)], (3, 2.5, 1.9), SNOUT.like(group='jaw'))
        for s in (1.7, -1.7):
            clay.limb([head(11.4, -4, s), head(11.4, -6.4, s)], (.9, .4), CLAW)
    if not away:
        for k in (1, -1):
            clay.face(head(6.2, 2.2, 3.7 * k), BEAR_EYE[eye], BEAR_KEY, near=3)
    for (f, u, s), n in (((7, 38, 3), 0), ((-9, 33.4, -2), 1)):
        clay.face(back(f, u + puff, s), FROND[n], {c: (v, C('leaf', 3 + (c in 'Lm'))) if isinstance(v, int) else v for c, v in BEAR_KEY.items()}, near=6, mid=(len(FROND[n][0]) // 2, len(FROND[n]) - 1))
    for n, (f, s) in enumerate(((11, 7), (11, -7), (-14, 7), (-14, -7))):
        ahead, up = feet[n]
        hip = back(f, 19 if n < 2 else 17, s)
        foot = root(f + ahead, 2.8 + up, s * 1.05)
        if n == 0 and paw:
            foot = root(*paw)
        elif n < 2 and rear > .3:  # the other one hangs before its chest
            foot = back(f + 9, 12, s)
        knee = np.array(hip) * .45 + np.array(foot) * .55 + ((-1.6, 0, 0) if n < 2 else (2.2, 0, 0))
        clay.limb([hip, knee, foot], (7, 5.8, 5) if n < 2 else (8, 6, 4.8), COAT.like(group='leg%d' % n, rag=(1, 4)))
        way = np.array((1, 0, 0) if not (n == 0 and paw) else (.75, .5, 0), float) if rear < .3 or n > 1 else np.array((.6, -.6, 0))
        base = Joint(foot + way * 1.6)
        clay.ball(base, (5.6, 3.2, 5), PAD)
        for t in (-3, -1, 1, 3):
            tip = foot + way * 6.4 + (0, -1.2, t * 1.15)
            clay.limb([tip, tip + way * 2.4 + (0, -.9, 0)], (1.05, .5), CLAW)
    for f, u, s, r in chips:
        clay.rock(Joint((f, u, s)), (r, r, r), Skin('soil', 1, (-.2, .3, .7)), int(f * 7 + u + 50), .8)
    buried(clay)


def bear_pose(act, i):
    if act == 'idle':
        s = (0, .7, 0, -.7)[i]
        return dict(puff=(0, .6, .9, .3)[i], low=(0, -.4, -.6, -.2)[i], side=s, nod=(.12, .14, .2, .16)[i], look=(0, 0, .14, .1)[i], eye=('open', 'open', 'open', 'shut')[i])
    if act == 'walk':  # both legs of one side, then both of the other, and all its weight goes with them
        go = i / 6 * 2 * np.pi
        step = lambda off: (6.6 * np.cos(go + off), max(0, np.sin(go + off + np.pi)) * 4.4)
        return dict(low=(0, -1.6, .4)[i % 3], roll=.07 * np.sin(go), nod=(.16, .3, .2)[i % 3], look=.08 * np.cos(go), feet=(step(0), step(np.pi), step(np.pi * 1.7), step(np.pi * .7)))
    if act == 'windup':  # up, on two legs, one paw higher than any door
        return [dict(low=-4, nod=.3, eye='fierce', jaw=.2, feet=((2, 0), (3, 0), (2, 0), (1, 0))),
                dict(fwd=4, rear=.62, eye='fierce', jaw=.45, paw=(-1, 50, 22), feet=((0, 0), (0, 0), (2, 0), (0, 0))),
                dict(fwd=3, rear=.72, eye='fierce', jaw=.6, paw=(-7, 56, 21), feet=((0, 0), (0, 0), (2, 0), (0, 0)))][i]
    if act == 'attack':
        return [dict(fwd=2, low=-1, rear=.1, nod=.05, eye='fierce', jaw=.2, paw=(24, 14, 13), feet=((0, 0), (1, 0), (1, 0), (0, 0))),
                dict(fwd=3, low=-5, rear=-.08, nod=-.12, eye='fierce', jaw=.6, paw=(27, 3, 13), feet=((0, 0), (4, 0), (2, 0), (0, 0)), chips=((45, 9, 3, 1.9), (49, 4, -5, 1.6), (42, 16, -3, 1.5), (40, 1, 12, 1.5))),
                dict(fwd=3, low=-4, rear=-.05, nod=-.08, eye='fierce', jaw=.4, paw=(26, 3, 12), feet=((0, 0), (4, 0), (2, 0), (0, 0)), chips=((48, 2, 2, 1.6), (50, 1, -8, 1.4)))][i]
    if act == 'hurt':
        return dict(fwd=-3, low=-1, rear=.12, nod=-.3, roll=-.08, eye='shut', jaw=.35, feet=((-3, 0), (0, 3), (0, 0), (0, 0)))
    return [dict(low=-15, nod=.45, eye='shut'), dict(low=-14, nod=.35, eye='shut', puff=1.2), dict(low=-9, nod=.1, eye='open', feet=((3, 0), (0, 0), (0, 0), (0, 0))),
            dict(low=-3, nod=-.2, jaw=.5, look=.1), dict(low=0, nod=-.12, jaw=.35, puff=.8)][i]


# ---------------------------------------------------------------- the bone giant: a whole ossuary, that got up with its candles still lit

BONE = Skin('pallor', 1, (-.3, .0, .34, .74), group=None, line=0)
OLDER = BONE.like(ramp='moult', base=1)
PILE = Skin('pallor', 0, (-.3, .05, .5), group='pile', line=0)
WRAP = Skin('gloom', 0, (-.2, .2, .7), rag=(.8, 2.6), group=None)
EARTH = Skin('soil', 1, (-.3, .1, .6), rag=(1.2, 3.4), group='earth')
WAX = Skin('ivory', 2, (.1,), group=None)


def burning(much):
    """The dark within its ribs, and what burns there."""
    def over(clay, cel, m, v):
        p, _ = clay.own(m)
        near = np.hypot(p[..., 2], (p[..., 1] + 1.5) * .8 + np.abs(p[..., 2]) * .25) + .8 * np.sin(p[..., 1] * 1.3 + much * 9)
        for tone, reach in ((0, 11), (1, 9.2), (2, 7), (3, 4.4), (4, 2)):
            lit = m & (near < reach * much)
            cel.fill(lit, 'umbra', tone)
            cel.glow = np.where(lit, C('umbra', tone), cel.glow)
    return over


GIANT_KEY = {'L': C('pallor', 5), 'l': C('pallor', 4), 'h': C('pallor', 3), 'd': C('pallor', 2), 'D': C('pallor', 1), 'K': INK, 'c': (C('umbra', 2), C('umbra', 3)), 'C': (C('umbra', 3), C('umbra', 4)),
             'f': (C('flame', 3), C('flame', 4)), 'F': (C('flame', 2), C('flame', 3))}
SKULL = ['....LLLLlh.....', '..LLLLLLlKhl...', '.LLLLLLllhKlh..', '.LLLLLlllKhhh..', 'LLLlllllhhhhhd.', 'LlllhhlhhhhhhD.', 'lKKKKhhhKKKKhD.', 'KKKKKKhKKKKKKD.', 'KKCCKKhKKCCKKD.', 'hKKCKKhKKCKKdD.',
         'hhKKKhKKhKKhdD.', '.lhhhKKKKhhdD..', '..lLlhKKhlhdD..', '..hlLlhhlhhD...', '...hKlKKKhKD...', '...lKLKKKhKD...']
JAW = ['...DKDKDKDKD...', '...hKlKlKhKD...', '...dhlllhhdD...', '....dhhhddD....']
DIM = {'c': (C('umbra', 0), C('umbra', 1)), 'C': (C('umbra', 1), C('umbra', 2))}
LESSER = [['.Lll.', 'Llllh', 'KKlKK', 'KKhKK', 'hlKhd', '.KhK.'], ['.llh.', 'lllhd', 'lKKhK', 'hKKhK', '.hhKd', '.KhK.'], ['.Llh.', 'LlllL', 'llllh', 'hlhhd', '.hhd.']]  # one of its many: to us, turned away a little, its back
FLAME_ = [['.f.', '.f.', 'Ff.', 'FfF', '.F.'], ['.f.', 'ff.', 'fF.', 'FfF', '.F.']]


def buried(clay):
    """Whatever is under the ground isn't seen."""
    p = np.stack([clay.x - clay.foot[0], clay.foot[1] - clay.y, clay.z], -1) @ clay.view
    under = (clay.z > FAR) & (p[..., 1] < 0)
    clay.part[under], clay.z[under], clay.hand[under], clay.shine[under] = -1, FAR, -1, -1


def shaft(clay, a, b, r, skin=BONE):
    """A long bone, its two ends thicker."""
    a, b = np.array(a, float), np.array(b, float)
    clay.limb([a, a * .75 + b * .25, a * .25 + b * .75, b], (r * 1.35, r * .85, r * .85, r * 1.35), skin)


def bone_giant(clay, away, hip=(0, 0, 0), lean=.18, roll=0, twist=0, feet=((0, 0), (0, 0)), hands=((8, 12, 21), (8, 12, -21)), open_=.3, nod=0, look=0, jaw=0, fire=1., down=0, heap=0, flick=0, chips=()):
    """`down`: how far under the ground it still is; `heap`: how much earth it moved; `fire`: how it burns."""
    root = Joint((hip[0], -down, hip[2]))
    hips = root.to(0, 16 + hip[1], 0, roll=roll * .5)
    clay.ball(hips.to(0, .6, 0), (6, 4, 9), OLDER)
    chest = hips.to(1, 14.5, 0, pitch=-lean, yaw=twist, roll=roll)
    clay.limb([hips.at, hips(-2, 5, 0), chest(-4, -6, 0)], (3, 2.6, 3), BONE)
    for f, long in ((3, 8), (5.4, 11), (-3, 9)):  # what is left of the pall that lay over them all
        clay.limb([hips(f, 0, f - 1), hips(f + 1, -long * .6, f - 1.4), hips(f, -long, f - .6)], (3.2, 2.6, 1), WRAP)
    clay.ball(chest, (8, 10.6, 10.6), Skin('ink', 0, (), over=burning(fire), group='hollow'))
    for n, u in enumerate((7.6, 2.6, -2.6, -7.6)):
        w = (10.6, 12.6, 12.4, 9.8)[n]
        for k in (1, -1):
            clay.limb([chest(-8.6, u + 2.4, 1 * k), chest(-5, u + 2.6, w * .82 * k), chest(2, u + 1, w * k), chest(7.6, u - .8, w * .66 * k), chest(9.6, u - 1.6, (2 if n < 2 else 4.6) * k)], (1.4, 1.45, 1.4, 1.25, 1.1), BONE if (n + k) % 3 else OLDER)
    clay.limb([chest(9.8, 7, 0), chest(10.6, 1, 0), chest(10.4, -2, 0)], (1.8, 1.4, 1), BONE)
    clay.limb([chest(-8.8, 10, 0), chest(-9.6, 0, 0), chest(-7, -9, 0)], (2.4, 2.2, 2.2), OLDER)
    head = chest.to(7, 15.6, 0, pitch=lean * .8 - nod, yaw=look)
    clay.limb([chest(-1, 9, 0), head(-2, -5, 0)], (3, 2.8), OLDER)
    for k in (1, -1):  # its shoulders: those who lay nearest the door
        top = chest.to(-1.4, 10.4, 15 * k, roll=.1 * k)
        clay.limb([chest(4, 9.4, 3 * k), top(1, 2, -5 * k)], (1.9, 2.2), BONE)
        clay.ball(top, (8, 6.8, 7.6), PILE)
        for f, u, s, n in (((-3.4, 4.8, -1.4, 0), (3.6, 4.6, .6, 0), (5.6, -.6, 2.6, 1), (0, 1.8, 6, 0)) if not away else ((-3, 5, 0, 2), (3, 5.4, 1, 2), (-6.4, .6, 1.4, 2), (-2, 1.4, 6, 2))):
            clay.ball(top.to(f, u, s * k), (3.1, 3.2, 3.1), BONE)
            clay.face(top(f, u, s * k), LESSER[n], GIANT_KEY, near=4)
        n = 0 if k > 0 else 1
        hand = root(*hands[n])
        joint = top(0, -3, 2 * k)
        elbow = np.array(mix(joint, hand, .5)) + root.r @ np.array((-4, 0, 3.4 * k))
        side = np.cross(hand - joint, clay.view[2])
        side = side / max(1, np.linalg.norm(side))
        shaft(clay, joint, elbow, 2.9, BONE)
        shaft(clay, elbow + side * 2, hand + side * 2.2, 2, BONE)
        shaft(clay, elbow - side * 2, hand - side * 2.2, 2, OLDER)
        clay.ball(Joint(elbow), (3.4, 3.4, 3.4), OLDER)
        clay.ball(Joint(mix(elbow, hand, .55)), (4.3, 2.4, 4.3), WRAP)
        aim = hand - elbow
        aim = aim / np.linalg.norm(aim)
        out = np.cross(aim, clay.view[2])
        out = out / max(.3, np.linalg.norm(out))
        clay.ball(Joint(hand + aim * 1.6), (4.6, 4.2, 4.6), OLDER)
        for t in (-1.5, -.5, .5, 1.5):
            base = hand + aim * 3.4 + out * t * 2.2
            way = aim + out * t * .3 * open_ + np.array((.35, 0, 0)) * (1 - open_)
            clay.limb([base, base + way * 3.4, base + way * (4.4 + 2.6 * open_) + np.array((1.4 * (1 - open_), 0, 0))], (1.7, 1.5, 1), BONE)
        ahead, up = feet[n]
        ankle = root(ahead, 4.4 + up, 7.4 * k)
        knee = np.array(mix(hips(0, -1, 6 * k), ankle, .5)) + (2.6, .6, .8 * k)
        shaft(clay, hips(0, -1, 6 * k), knee, 3, BONE)
        shaft(clay, knee, ankle, 2.6, OLDER)
        clay.ball(Joint(knee), (3.7, 3.7, 3.7), BONE)
        clay.ball(Joint(root(ahead + 2, 2.4 + up, 7.6 * k)), (6, 2.6, 4.2), OLDER)
        for t in (-1, 0, 1):
            clay.limb([root(ahead + 6, 2.2 + up, (7.6 + t * 2.3) * k), root(ahead + 9.4, 1.4 + up, (7.8 + t * 2.6) * k)], (1.5, 1.2), BONE)
    for f, s, tall, n in ((-3.6, -14.6, 4.6, 0), (.8, -17, 3, 1), (-6.4, -18, 2.6, 0)):  # somebody lit these for them; it holds that shoulder still
        foot = chest(f, 17.6 if tall > 4 else 16.4, s)
        clay.limb([foot, foot + (0, tall, 0)], (1.3, 1.2), WAX)
        clay.face(foot + (0, tall + 3.4, 0), FLAME_[(n + flick) % 2], GIANT_KEY, near=8)
    clay.ball(head, (7.6, 7.6, 7.4), BONE.like(group='head'))
    if away:
        clay.limb([head(-4, -4, 0), head(3, -6.6, 0)], (4.6, 3.4), BONE.like(group='head'))
    else:
        key = dict(GIANT_KEY, **(DIM if fire < .7 else {}))
        clay.face(head(5, -4.6 - 1.2 - jaw * 3, 0), JAW, key, near=5, mid=(7, 0 - round(jaw * 3)))
        clay.face(head(6, .4, 0), SKULL, key, near=7, mid=(7, 9))
    for f, u, s, r in chips:
        clay.rock(Joint((f, u, s)), (r, r, r), EARTH.like(rag=None, group=None), int(f * 7 + u + 50), .8)
    buried(clay)
    if heap:
        clay.ball(Joint((1, -1, 0)), (15 * heap, 5.4 * heap, 21 * heap), EARTH)
        for f, s, r in ((12, 17, 3), (15, -12, 2.6), (-9, 20, 2.4), (17, 5, 2.2), (-12, -17, 2.6)):
            clay.rock(Joint((f * heap, .4, s * heap * 1.15)), (r, r * .8, r), EARTH.like(rag=None, group=None), int(f + s + 40), .8)


def giant_pose(act, i):
    if act == 'idle':
        s, u = (0, 1.4, 0, -1.4)[i], (0, -.8, 0, -.8)[i]
        return dict(hip=(0, u, s), roll=(0, .04, 0, -.04)[i], hands=((8, 12 + u * .5, 21 + s * .5), (8, 12 + u * .5, -21 + s * .5)), look=(0, .06, .14, .06)[i], fire=(1, .92, 1.04, .96)[i], flick=i, nod=(.05, .05, .1, .05)[i])
    if act == 'walk':
        go = i / 6 * 2 * np.pi
        c = np.cos(go)
        up = lambda a: max(0, np.sin(a)) * 5
        return dict(hip=(0, (0, -2, 1)[i % 3], (1.5 if i < 3 else -1.5) * (.4, 1.3, 1)[i % 3]), roll=.06 if i < 3 else -.06, twist=-c * .18, lean=(.2, .3, .22)[i % 3], feet=((7 * c, up(go + np.pi)), (-7 * c, up(go))),
                    hands=((8 - 8 * c, 12 + 1.4 * abs(c), 21), (8 + 8 * c, 12 + 1.4 * abs(c), -21)), flick=i, fire=(1, 1.06, .94)[i % 3], nod=(.05, -.05, .05)[i % 3])
    if act == 'windup':  # one arm goes up, and all its candles lean
        return [dict(hip=(-1, -2, 1), lean=.3, twist=.3, hands=((-6, 20, 24), (12, 14, -19)), jaw=.3, fire=1.1),
                dict(hip=(-1, 1, 2), lean=-.05, twist=.45, hands=((-6, 54, 22), (15, 20, -17)), jaw=.7, fire=1.3, open_=.8, flick=1, nod=.1),
                dict(hip=(-2, 2, 2), lean=-.14, twist=.55, hands=((-9, 58, 20), (16, 21, -17)), jaw=1, fire=1.4, open_=.9, nod=.12)][i]
    if act == 'attack':
        return [dict(hip=(3, 0, 0), lean=.3, twist=-.1, hands=((20, 24, 15), (2, 14, -21)), jaw=.4, fire=1.2),
                dict(hip=(3, -5, 0), lean=.55, twist=-.4, hands=((26, 5, 13), (-6, 20, -21)), jaw=.9, fire=1.35, feet=((-5, 0), (4, 0)), flick=1, chips=((43, 9, 4, 2), (46, 4, -6, 1.7), (39, 17, -4, 1.6), (41, 3, 6, 1.7))),
                dict(hip=(3, -4, 0), lean=.5, twist=-.35, hands=((26, 5, 12), (-4, 17, -21)), jaw=.5, fire=1.1, feet=((-5, 0), (4, 0)), chips=((45, 5, 2, 1.6), (47, 3, -9, 1.5)))][i]
    if act == 'hurt':
        return dict(hip=(-3, -1, 0), lean=-.16, twist=.2, hands=((4, 26, 25), (6, 23, -24)), jaw=.8, fire=.6, nod=.2, open_=1, flick=1)
    if act == 'rise':
        return [dict(down=57, heap=.7, lean=0, flick=0), dict(down=42, heap=1, lean=.1, fire=.6, hands=((16, 44, 17), (14, 42, -18)), flick=1), dict(down=25, heap=1.05, lean=.4, hands=((20, 27, 18), (18, 27, -19)), jaw=.4),
                dict(down=9, heap=.9, lean=.34, hands=((14, 13, 21), (12, 13, -21)), jaw=.6, fire=1.2, flick=1), dict(heap=.5, lean=-.04, nod=.1, hands=((6, 22, 26), (6, 22, -26)), open_=1, jaw=1, fire=1.35)][i]
    return [dict(lean=.26, nod=-.2, fire=.7), dict(hip=(0, -5, 0), lean=.42, nod=-.3, fire=.45, hands=((12, 6, 19), (12, 6, -19)), feet=((2, 0), (-2, 0)), heap=.5, flick=1), dict(down=24, heap=.95, lean=.5, nod=-.3, fire=.3, hands=((18, 26, 17), (18, 26, -17))),
            dict(down=44, heap=1, lean=.3, nod=-.2, fire=.2, hands=((14, 40, 16), (14, 40, -16)), flick=1), dict(down=57, heap=.8, lean=0, fire=.1)][i]


# ---------------------------------------------------------------- who there is

GREAT = {  # painter, poses, columns, cell, where its own origin stands on it, yaw towards us and away, what a blow hits, the ground a frame of its walk covers
    'bear': (bear, bear_pose, LARGE, (96, 80), (44, 65), (.62, -.6), [22, 28, 52, 40], 5.5),
    'bone_giant': (bone_giant, giant_pose, LARGE + (('death', 5, 7),), (96, 96), (46, 81), (.9, -.85), [24, 28, 46, 56], 6),
}


def great(kind):
    paint, pose, columns, (w, h), foot, yaws, _, _ = GREAT[kind]
    out = []
    for away, yaw in enumerate(yaws):
        out.append([])
        for act, n, _ in columns:
            for i in range(n):
                clay = Clay(w, h, foot, yaw)
                paint(clay, away, **pose(act, i))
                cel = clay.paint()
                assert not (cel.a[0].any() or cel.a[-1].any() or cel.a[:, 0].any() or cel.a[:, -1].any()), (kind, act, i, away, 'touches its border')
                out[-1].append(cel)
    return out


CAST = {  # draw, columns, what a blow hits, the ground a frame of its walk covers
    'wolf': (wolf, ACTS, [9, 14, 31, 26], 3.6),
}


def draw(names=()):
    os.makedirs(HERE, exist_ok=True)
    risen = Risen()
    sheet = risen.sheet()
    if not names or 'skeleton' in names:
        grid(os.path.join(HERE, 'skeleton'), sheet)
    facts = {'skeleton': risen.facts(sheet)}
    for kind, (make, columns, body, step) in CAST.items():
        file = os.path.join(HERE, kind)
        if not names or kind in names:
            grid(file, [[make(row, act, i) for act, frames, _, _ in columns for i in range(frames)] for row in (0, 1)])
        facts[kind] = {'cell': [48, 48], 'foot': [24, 40], 'rows': ['towards', 'away'], 'columns': table(columns), 'body': body, 'lit': True, 'stride': step}
    for kind, (_, _, columns, cell, _, _, body, step) in GREAT.items():
        if not names or kind in names:
            grid(os.path.join(HERE, kind), great(kind))
        facts[kind] = {'cell': cell, 'foot': [cell[0] // 2, cell[1] - 12], 'rows': ['towards', 'away'], 'columns': table([(*c, c[0] in ('idle', 'walk')) for c in columns]),
                       'body': body, 'lit': True, 'stride': step}
    write(os.path.join(HERE, 'summons.json'), facts)


if __name__ == '__main__':
    draw(sys.argv[1:])
