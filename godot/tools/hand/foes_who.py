"""Who the foes are: heads, coats, arms and habits, sixteen of them. The body they move is foes.py."""
from foes import *
from clay import Clay, Joint, Skin, fur, grit


# ---- the goblins, in clay: one wiry back, bent, and three ways to live off others ----------------------------------------
SCRAWN = Skin('greenskin', 1, (-.35, .02, .42, .88), group='skin')
RAGS = Skin('cocoa', 0, (-.2, .45), rag=(.9, 2), group='rags')
BURLAP = Skin('blackstraw', 1, (-.3, .22, .72), grain=fur(2.4, 7, .35), group='sack')
SOOT = Skin('soot', 0, (-.3, .2, .7), rag=(.8, 2.4), group='soot')
PICK = Skin('stone', 1, (-.1, .5), group='pick')
POLE = Skin('blackstraw', 1, (0, .55), group='pole')
GOBLIN_KEY = {'k': INK, **{str(t + 1): C('greenskin', t) for t in range(6)}, 'w': C('ivory', 3), 'x': C('wine', 1), 'e': (C('flame', 3), C('flame', 3)),
              **{c: C('soot', t) for t, c in enumerate('abcd')}, **{c: C('stone', t) for t, c in enumerate('ABCDE')}, 'r': C('cocoa', 2), 'R': C('cocoa', 3)}
EARS = {'up': rows('''44......
                      .5544...
                      .3155443
                      ..311254
                      ..2.2113
                      .....223'''),
        'flat': rows('''........
                        ........
                        4554443.
                        .3511254
                        ..3.2113
                        .....223'''),
        'down': rows('''........
                        .....443
                        ...45113
                        .4551.23
                        4512223.
                        332.....''')}
SPINE = list('232223')


def edged_ear(ear):
    """The same ear with a line round it, but for its root: in profile it lies over the shoulder and what is on it."""
    ear = ['.' * 10] + ['.' + r + '.' for r in ear] + ['.' * 10]
    near = lambda y, x: any(0 <= y + b < len(ear) and 0 <= x + a < 9 and ear[y + b][x + a] != '.' for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)))
    return [''.join('k' if c == '.' and x < 9 and near(y, x) else c for x, c in enumerate(r)) for y, r in enumerate(ear)]


BARE = {FRONT: rows('''...44443...
                       ..4555543..
                       .345555432.
                       .3kk454kk1.
                       .2eek5kee1.
                       ..2335322..
                       ..3k464k2..
                       ..2kk5kk1..
                       ..2w333w1..
                       ...24432...'''),
        SIDE: rows('''...3444......
                      ..3455543....
                      .345555554...
                      .34455544kkk.
                      .23345433ee4.
                      .223344433455
                      ..2233444.345
                      ..1233kkkk.4.
                      ..12334w43...
                      ...123344....'''),
        BACK: rows('''...34443...
                      ..3455443..
                      .345544432.
                      .344444332.
                      .234443321.
                      .223333221.
                      ..2222211..''')}
BARE_FACES = {FRONT: {'shut': {4: '.2kk353kk1.'}, 'ouch': {4: '.2kk353kk1.', 7: '..2kkkkk1..', 8: '..2wkkkw1..'},
                      'roar': {6: '..2k454k1..', 7: '.2kwkkkwk1.', 8: '..kxxxxxk..', 9: '...kwxwk...'}},
              SIDE: {'shut': {4: '.23345433kk4.'}, 'ouch': {4: '.23345433kk4.', 8: '..1233kwkk...'},
                     'roar': {7: '..123kwkkw.4.', 8: '..123kxxxx...', 9: '...12kwxw....'}}}
HOOD = {FRONT: rows('''.....dc....
                       ....ddcb...
                       ...dDEDcb..
                       ..rrDkCrra.
                       .ddckBBkcba
                       .dck1221kba
                       .dkee2eekba
                       .dck343kcba
                       ..dck4kcba.
                       ..dc3kw3ba.
                       ...dccbba..'''),
        SIDE: rows('''..dc.........
                      .dddc........
                      ..dddccbDD...
                      ..rrrrrrkE...
                      ..dccccbkkk..
                      .ddccbbk22k..
                      .ddcbbk3ee4..
                      .dccbak333455
                      ..dcbak34.345
                      ..dcbbakkk.4.
                      ...dcbb3w3...'''),
        BACK: rows('''....dc.....
                      ...ddcb....
                      ..dddccb...
                      .Rrrrrrrr..
                      .dddcccbba.
                      .ddccccbba.
                      .dccccbbba.
                      .ccccbbbaa.
                      ..cbbbbaa..''')}
HOOD_FACES = {FRONT: {'shut': {6: '.dkkk2kkkba'}, 'ouch': {6: '.dkkk2kkkba', 9: '..dcwkkwba.'},
                      'roar': {8: '..dkwkkwka.', 9: '..dckxxkba.', 10: '...dckkba..'}},
              SIDE: {'shut': {6: '.ddcbbk3kk4..'}, 'ouch': {6: '.ddcbbk3kk4..', 9: '..dcbbakwk.4.'},
                     'roar': {8: '..dcbakkwk345', 9: '..dcbbkxxk.4.', 10: '...dcbbkwk...'}}}
POT = {FRONT: rows('''...DEDDC...
                      ..DEDDDCCB.
                      .DEDDBCCCB.
                      .DDDCBECCBA
                      .rDDCCCCrBA
                      EDDRDDCCCBB
                      AkkkkkkkkkA
                      .1ee121ee1.
                      ..2k353k1..
                      ..2k464k1..
                      ..2kk5kk1..
                      ...w332....'''),
       SIDE: rows('''....DEDDC....
                     ...DEDDDCCB..
                     ..DEDDBCCCBB.
                     ..DDDCBECCrB.
                     .EDDRDDCCCCBB
                     ..kkkkkkkkkkA
                     .2233322kee1.
                     .223344433455
                     ..2233444.345
                     ..1233kkkk.4.
                     ..12334w43...
                     ...123344....'''),
       BACK: rows('''...DEDDC...
                     ..DEDDDCCB.
                     .DEDDBCCCB.
                     .DDDCBECCBA
                     .rDDCCCCCBA
                     EDDDDCRCCBB
                     AkkkkkkkkkA
                     .234443321.
                     .223333221.
                     ..2222211..''')}
ROLLED = rows('''.DEDDk.
                 DEDDCkk
                 DDDCrkk
                 DDCCBkk
                 .CCBBk.''')
POT_FACES = {FRONT: {'shut': {7: '.1kk121kk1.'}, 'ouch': {7: '.1kk121kk1.', 10: '..2wkkkw1..'}, 'roar': {9: '..kwkkkwk..', 10: '..kxxxxxk..', 11: '...kwkwk...'}},
             SIDE: {'shut': {6: '.2233322kkk1.'}, 'ouch': {6: '.2233322kkk1.', 10: '..1233kwkk...'}, 'roar': {9: '..123kwkkw.4.', 10: '..123kxxxx...', 11: '...12kwxw....'}}}


def creased(clay, cel, m, v):
    """Cloth pulled to a neck: its folds run from there, and a square of something else is sewn over a hole."""
    top = np.argwhere(m).min(0)
    x, y = clay.x - clay.x[m].mean(), clay.y - top[0]
    fold = (np.abs(np.mod(np.arctan2(x, y + 3) * 5, 1) - .5) < .14) & (y < 5)
    cel.fill(m & fold, 'blackstraw', 1)
    cel.fill(m & (np.abs(x + 1) < 1.6) & (np.abs(y - 7) < 1.6), 'cocoa', 2 + (v > .3))


BAG = BURLAP.like(over=creased)


def sack(clay, at, way):
    """Held by the neck; what is in it was somebody's. No `way`: slung over his right shoulder."""
    if way is None:
        neck, body = [at, at + np.array((-1.6, 3.8, .8)), at + np.array((-5, 3, 1.6))], at + np.array((-6.8, -.4, 2.4))
        lump = np.array((-.8, -3, 1.2)), np.array((-1, -2.8, -1.6))
    else:
        way = np.array(way, float) / np.linalg.norm(way)
        neck, body = [at - way * 1.6, at, at + way * 2.8], at + way * 6.6
        lump = way * .8 + np.array((.6, -1.4, 1.8)), way * .6 + np.array((-.8, -1.2, -2))
    clay.limb(neck, (1.2, .9, 1.9), BURLAP)
    clay.ball(Joint(body), (4, 4.6, 4.4), BAG)
    for at_ in lump:
        clay.ball(Joint(body + at_), (4.2, 3.6, 4.3), BAG)


def pick(clay, at, way):
    """Two feet of ash and a bar of iron, one point worn shorter than the other."""
    way = np.array(way, float) / np.linalg.norm(way)
    down = across(clay, way)
    to = lambda u, b=0: at + way * u + down * b
    clay.limb([to(-4), to(9.6)], (.8, .8), POLE)
    clay.limb([to(5.4, 7), to(8, 3.6), to(8.8, 0), to(8, -3.4), to(6.2, -5.4)], (.4, 1, 1.3, 1, .5), PICK)


def spear(clay, at, way, back=6, long=11):
    way = np.array(way, float) / np.linalg.norm(way)
    down = across(clay, way)
    to = lambda u, b=0: at + way * u + down * b
    clay.limb([to(-back), to(long)], (.7, .7), POLE)
    clay.sheet([to(long + 5.6), to(long + 2, 2.4), to(long - .6, 1.6), to(long - .6, -1.6), to(long + 1.4, -2.2)], Skin('stone', 2, (.2, .55), group='blade'))
    clay.limb([to(long - 1.4), to(long - 2.8, 1), to(long - 5, 2.4)], (1.2, 1, .4), Skin('wine', 0, (.2,), group='rag'))


def goblin(clay, f, foe, hip=(0, 0, 0), lean=.5, roll=0, twist=0, feet=((1.3, 0), (-1.3, 0)), hands=((3, 9, 4), (3, 6, -5)), way=(0, 1, 0), nod=0, look=0, face='', ears='up', fall=0, lost=None):
    """The words are the troll's: `hands` (the right one first), `way` what it holds points, `lost`: where that lies once dropped."""
    off = np.array((hip[0], 0, hip[2]), float)
    hips = Joint((hip[0] - 1, 7 + hip[1], hip[2]), Joint().to(0, 0, 0, roll=roll * .5, pitch=-fall).r)
    spine = hips.to(0, .8, 0, pitch=-lean, yaw=twist, roll=roll)
    clay.ball(hips.to(0, 0, 0), (2, 2, 2.6), RAGS)
    clay.limb([hips(1.4, .4, 0), hips(2, -1.6, .3), hips(1.7, -3.4, .4)], (1.4, 1.2, .6), RAGS)
    clay.ball(spine.to(0, 2, 0), (1.8, 2.4, 2.2), foe.coat)
    chest = spine.to(0, 4.8, 0)
    clay.ball(chest, (2.3, 2.5, 3), foe.coat)
    clay.ball(chest.to(-1.3, .7, 0), (2, 2.6, 2.8), foe.coat)
    clay.limb([chest(1.4, 2.2, -2.2), chest(2.4, -.8, 0), hips(1.6, 1, 2.2)], (.6, .6, .6), RAGS.like(group='strap', rag=None))
    if f == BACK and foe.coat is SCRAWN:
        clay.face(chest(-3.2, -.6, 0), SPINE, GOBLIN_KEY, near=1.5)
    skull = chest.to(2.4, 3.4 + .6 * (f == BACK), 0, pitch=lean * .8 - nod, yaw=look)
    clay.ball(skull.to(-.6, .4, 0), (3.2, 3.4, 3.4), foe.coat.like(group='head', rag=None))
    art = [foe.faces.get(f, {}).get(face, {}).get(j, r) for j, r in enumerate(foe.heads[f])]
    at = skull(2.6, 0, 0) if f == FRONT else skull(1, 0, 2) if f == SIDE else skull(-2.6, 0, 0)
    clay.face(at, art, GOBLIN_KEY, near=3, mid=(5 if f != SIDE else 5, len(art) - 5 - (f == BACK)))
    for k in ((1,) if f == SIDE else (1, -1)):
        left = f == SIDE or (k > 0) == (f == FRONT)
        clay.face(skull(-.6, foe.lobe, 3.6 * k), edged_ear(EARS[ears]) if f == SIDE else EARS[ears], GOBLIN_KEY, near=(-1, 9, 5)[(FRONT, SIDE, BACK).index(f)], flip=not left, mid=(7, 4 - (f != SIDE)) if left else (0, 3))
    for n, k in ((0, 1), (1, -1)):
        fwd, up = feet[n]
        thigh, ankle = hips(0, -.8, 1.6 * k), np.array((fwd - 1.2, 1.8 + up, 2.4 * k), float) + off * .3
        knee = mix3(thigh, ankle, .5) + np.array((1.6, 0, .7 * k))
        clay.limb([thigh, knee, ankle], (1.4, 1.2, 1), SCRAWN.like(group='leg%d' % n))
        clay.ball(Joint(ankle + np.array((1.1, -.7, .3 * k))), (2.2, 1.1, 1.5), SCRAWN.like(group='leg%d' % n))
        shoulder, hand = chest(.3, 1.2, 3.1 * k), np.array(hands[n], float) + off
        elbow = mix3(shoulder, hand, .5) + np.array((-1.3, -.3, 1.2 * k))
        clay.limb([shoulder, elbow, hand], (1.3, 1.1, 1), SCRAWN.like(group='arm%d' % n))
        clay.ball(Joint(hand), (1.4, 1.4, 1.4), SCRAWN.like(group='fist%d' % n, base=2))
    foe.gear(clay, *((np.array(lost[0], float), lost[1]) if lost else (np.array(hands[0], float) + off, way)))


def stepping(i):
    """What every goblin's legs do: quick, low, on its toes. `c`: how far ahead the right foot is, -1..1."""
    go = i / 6 * 2 * np.pi
    c, up = np.cos(go), lambda a: max(0, np.sin(a)) * 2.2
    return c, dict(hip=(0, (0, -.7, .9)[i % 3], .4 * (1 if i < 3 else -1)), roll=.06 * (1 if i < 3 else -1), twist=-.2 * c, lean=(.55, .62, .55)[i % 3],
                   feet=((3.4 * c, up(go + np.pi)), (-3.4 * c, up(go))), ears=('flat', 'up', 'down')[i % 3])


class Goblin(Foe):
    """Bent under a sack as big as himself. It is full, it is heavy, and he hits with it."""
    wide = 3                              # what a sword hits: they are modelled in clay, not put together from these
    fps = {'walk': 14, 'idle': 5}
    heads, faces, coat, lobe = BARE, BARE_FACES, SCRAWN, 1
    gear = staticmethod(sack)
    arc = {SIDE: (3, 11, 17, (136, 0), (60, -24)), FRONT: (0, 10, 13, (140, 255), (200, 262)), BACK: (0, 12, 15, (18, 80), (40, 85))}

    def pose(self, f, anim, i):
        if anim == 'idle':
            b = (0, .6, 1, .4)[i]
            return dict(hip=(0, -.6 * b, 0), lean=.5 + .03 * b, hands=((3.4, 10.6 - .7 * b, 3.4), (2.4, 5.6 - .3 * b, -5.6)), way=None, face='shut' if i == 3 else '', look=(0, 0, .3, 0)[i], ears=('up', 'up', 'flat', 'up')[i])
        if anim == 'walk':
            c, go = stepping(i)
            return dict(go, hands=((3.4, 10.6 + go['hip'][1] * 1.3, 3.4), (2.4 + 2.4 * c, 6, -5.6)), way=None)
        if anim == 'windup':
            return [dict(hip=(-.6, -.6, 0), lean=.3, twist=.3, hands=((-1.4, 15, 3), (1, 14, 0)), way=(-.75, .55, .1)),
                    dict(hip=(-1, .8, 0), lean=-.1, hands=((-1.6, 18.4, 1.6), (-.8, 17.8, -.8)), way=(-.62, .78, .06), face='roar')][i]
        if anim == 'attack':
            if f == BACK:
                return [dict(hip=(1, 0, 0), lean=.7, hands=((5, 16, 1), (4.6, 15.4, -1.2)), way=(.6, .72, 0), feet=((-2.4, 0), (2.4, 0)), ears='down'),
                        dict(hip=(1.6, -.6, 0), lean=.8, hands=((6, 14, 1), (5.6, 13.4, -1.2)), way=(.8, .5, 0), feet=((-2.6, 0), (2.6, 0)), ears='down'),
                        dict(hip=(1, -.6, 0), lean=.7, hands=((5, 13, 1), (4.6, 12.4, -1.2)), way=(.8, .4, 0), feet=((-2.4, 0), (2.4, 0)), ears='flat')][i]
            if f == FRONT:
                return [dict(hip=(0, .4, 0), lean=.6, hands=((5, 9.4, 3), (4.6, 8.8, .4)), way=(.6, -.6, .4), feet=((-2, 0), (2, 0)), face='roar', ears='down'),
                        dict(hip=(0, -.4, 0), lean=.7, hands=((5, 8.2, 2.6), (4.6, 7.8, 0)), way=(.6, -.6, .24), feet=((-2, 0), (2, 0)), face='roar', ears='down'),
                        dict(hip=(0, -.4, 0), lean=.6, hands=((4.4, 8, 2.6), (4, 7.6, 0)), way=(.6, -.56, .3), feet=((-2, 0), (2, 0)), ears='flat')][i]
            return [dict(hip=(1, -.2, 0), lean=.62, nod=.1, hands=((6.6, 9.4, 1.6), (6.2, 8.8, -.8)), way=(.88, -.46, 0), feet=((-2.8, 0), (2.8, 0)), face='roar', ears='down'),
                    dict(hip=(1.2, -.8, 0), lean=.78, hands=((6.8, 7, 1.6), (6.4, 6.4, -.8)), way=(.88, -.46, 0), feet=((-3, 0), (3, 0)), face='roar', ears='down'),
                    dict(hip=(.6, -.6, 0), lean=.66, hands=((5.6, 7, 1.6), (5.2, 6.4, -.8)), way=(.86, -.46, 0), feet=((-2.6, 0), (2.6, 0)), ears='flat')][i]
        if anim == 'hurt':
            return dict(hip=(-1, .4, 0), lean=-.05, twist=.3, nod=-.2, hands=((-1, 13, 6), (4, 13, -5.6)), way=(-.7, .5, .4), face='ouch', ears='down', feet=((-1.6, 0), (2, 1.4)))
        return [dict(hip=(-1.4, 2, 0), lean=-.1, twist=.3, nod=-.2, hands=((-1, 15, 6), (4, 15, -5.6)), way=(-.7, .5, .4), face='ouch', ears='down', feet=((-1.6, 2), (2, 3))),
                dict(hip=(0, -2.6, 0), lean=.8, hands=((4, 5, 5), (5, 3, -4)), way=(-.8, .3, .3), face='ouch', ears='down', feet=((-3, 0), (-1, 0))),
                dict(hip=(-5, -3, 0), lean=.5, fall=.7, hands=((3, 3, 5), (4, 2, -4)), face='ouch', ears='down', feet=((-6, 0), (-5, 0)), lost=((4, 5, -2), (.9, .1, 0))),
                dict(hip=(-5, -4.4, 0), lean=.4, fall=1.1, hands=((4, 1.6, 5), (5, 1.4, -4)), face='ouch', ears='down', feet=((-6, 0), (-5, 0)), lost=((4.4, 4, -2), (.95, 0, 0)))][i]

    def frame(self, f, anim, i):
        f = SIDE if anim == 'death' and i > 1 else f
        clay = Clay(self.cell, self.cell, (self.cell // 2, self.ground - 3), {FRONT: np.pi / 2 - .25, SIDE: 0, BACK: -np.pi / 2 - .25}[f])
        goblin(clay, f, self, **self.pose(f, anim, i))
        cel = clay.paint()
        if anim == 'attack' and i < 2:
            self.wind(cel, f, i)
        return cel

    def wind(self, cel, f, i):
        swoosh(self, cel, f, i, self.arc[f])


class Digger(Goblin):
    """Up from the wrong tunnel, hooded against the day. The lamp on his brow went out long ago; he never needed it."""
    fps = {'walk': 11}
    heads, faces, coat, lobe = HOOD, HOOD_FACES, SOOT, -.6
    gear = staticmethod(pick)

    def pose(self, f, anim, i):
        way = (-.95, .3, .1) if f == SIDE else (-.4, .8, .46)
        if anim in ('idle', 'walk'):
            p = super().pose(f, anim, i)
            c, bob = np.cos(i / 6 * 2 * np.pi) if anim == 'walk' else 0, p['hip'][1]
            return dict(p, hands=((.8, 11 + bob, 4.6) if f == SIDE else (3, 10.4 + bob, 4.6), (2.4 + 2 * c, 5.8 + .5 * bob, -5.4)), way=way)
        if anim == 'windup':
            return [dict(hip=(-.6, -.6, 0), lean=.3, twist=.3, hands=((-1, 15, 2.6), (2, 13, 0)), way=(-.5, .7, .5)),
                    dict(hip=(-1, .8, 0), lean=-.1, hands=((-2, 17, 1.6), (-.4, 16, -.8)), way=(-.78, .52, .4), face='roar')][i]
        if anim == 'attack':
            if f == BACK:
                return dict(super().pose(f, anim, i), way=((.4, .76, .42), (.6, .66, .5), (.6, .56, .56))[i])
            return dict(super().pose(f, anim, i), way=((.94, -.3, 0), (.84, -.54, 0), (.8, -.56, 0))[i] if f == SIDE else ((.5, -.3, .8), (.5, -.62, .6), (.5, -.62, .6))[i])
        if anim == 'hurt':
            return dict(super().pose(f, anim, i), way=(-.5, .8, .4))
        return dict(super().pose(f, anim, i), **({'way': (-.5, .8, .4)} if i < 2 else {'lost': (((13, 9, -3), (-.24, -.97, 0)), ((14.6, 7.6, -3), (.2, -.98, 0)))[i - 2]}))


class Spear(Goblin):
    """The pot came off somebody's fire, the rag off somebody. Two eyes under a rim, and a yard of old iron before them."""
    cell, ground = 64, 54
    fps = {'walk': 13}
    lobe = -1.4

    def gear(self, clay, at, way):
        spear(clay, at, way, *self.shaft)
        if self.heads is BARE:
            clay.face(at + np.array((-7.4, 2 - at[1], 9)), ROLLED, GOBLIN_KEY, near=20)

    shaft = (7, 11)                       # behind the hand, before it

    def pose(self, f, anim, i):
        if anim in ('idle', 'walk'):
            p = super().pose(f, anim, i)
            bob = p['hip'][1]
            if f == SIDE:
                return dict(p, hands=((.4, 6.6 + bob, 4), (5.6, 7 + bob, 1.4)), way=(.99, .1, -.06))
            return dict(p, hands=((2.6, 9 + bob, 5.6), (3.4, 6 + .5 * bob, -4.4)), way=(0, 1, .06))
        if anim == 'windup':
            way = {FRONT: (.6, -.75, -.1), SIDE: (1, .02, -.02), BACK: (.55, .8, -.1)}[f]
            return [dict(hip=(-1, -.4, 0), lean=.5, twist=.3, hands=((-1, 6.4, 4), (4, 6.4, 1)), way=way),
                    dict(hip=(-2, -1, 0), lean=.4, twist=.4, hands=((-2.6, 5.8, 4), (3, 5.8, 1)), way=way, face='roar', feet=((-2, 0), (2, 0)))][i]
        if anim == 'attack':
            way = {FRONT: (.6, -.75, 0), SIDE: (1, -.02, 0), BACK: (.55, .8, 0)}[f]
            k = (1, 1.3, .3)[i]
            return dict(hip=(2 * k if f == SIDE else .4 * k, -1.4, 0), lean=.9, hands=((4 + 1.6 * k, 6.8, 2.4), (8.4 + 1.6 * k, 6.8, .4)) if f == SIDE else ((4, 9 + 4 * (f == BACK), 2), (6, 8 + 7 * (f == BACK), .6)), way=way,
                        feet=((-3.6, 0), (3, 0)), face='roar' if i < 2 else '', ears='down')
        if anim == 'hurt':
            return dict(super().pose(f, anim, i), way=(-.4, .85, .4))
        return dict(super().pose(f, anim, i), **({'way': (-.4, .85, .4)} if i < 2 else {'lost': (((17, 14, -3), (.2, -.98, 0)), ((18, 12.6, -3), (.1, -.99, 0)))[i - 2]}))

    def frame(self, f, anim, i):
        self.heads, self.faces = (BARE, BARE_FACES) if anim == 'death' and i > 1 else (POT, POT_FACES)
        return super().frame(f, anim, i)

    def wind(self, cel, f, i):
        """Two streaks beside the thrust."""
        for k in (-1, 1):
            for n in range(7 - 2 * i):
                x, y = {SIDE: (16 + n + 2 * i, 8 + 4.5 * k), FRONT: (4.5 * k, -1 - n), BACK: (4.5 * k, 24 + n)}[f]
                x, y = int(self.cell / 2 + x), int(self.ground - y)
                if not cel.a[y, x]:
                    cel.dot(x, y, self.trail[n < 3])


class Skeleton(Foe):
    """Loose at the joints. The jaw follows when it can."""
    skin = 'plaster'
    leg, chest, neck = 6, 7, 0
    stance, wide, arm = 2, 3.5, 3.4
    legw = armw = 1
    trousers = sleeve = fore = fist = ('plaster', 4)
    gait = dict(stride=4, lift=3, bob=1, hop=1, sway=1, lean=0, swing=3)
    fps = {'walk': 9}
    blow, reach = 'overhead', 13
    ring = -3
    rest_off = {FRONT: (1., .75), SIDE: (1.1, .45), BACK: (-1., .75)}
    heads = {FRONT: rows('''..555554..
                            .55555544.
                            5555555443
                            5kkk55kkk3
                            5kzk54kzk3
                            4kkk44kkk3
                            .444kk433.
                            ..w3w3w3..'''),
             SIDE: rows('''..555554...
                           .55555554..
                           5555555554.
                           55555kkk54.
                           55555kzk54.
                           45555kkk4k.
                           .444445kk4.
                           ..4443w3w3w'''),
             BACK: rows('''..555554..
                           .55555544.
                           5555555544
                           5555535443
                           5555553443
                           4555544433
                           .44444433.
                           ..344433..''')}
    faces = {FRONT: {'shut': [(2, 4, 'k'), (7, 4, 'k')], 'roar': [(2, 4, 'Z'), (7, 4, 'Z')]},
             SIDE: {'shut': [(6, 4, 'k')], 'roar': [(6, 4, 'Z')]}}
    torso = {FRONT: '''55555544
                       .5K54K4.
                       .555443.
                       .4K54K3.
                       ..5443..
                       ...43...
                       .ddgdcc.
                       .cdccbb.''',
             SIDE: '''.5554.
                      .5K55.
                      .55K54
                      .4K543
                      ..K43.
                      ..43..
                      .ddgc.
                      .cdcb.''',
             BACK: '''55555544
                      .5K54K4.
                      .5K54K3.
                      .4K54K3.
                      ..4K43..
                      ...43...
                      .dddcc..
                      .cdccbb.'''}
    planted = (12, -11, -118)
    lies = '''..........55554.........
              .........5555544........
              ........555555544.......
              ........5kkk5kkk4.......
              ........5kkk5kkk4..4....
              .......4.44kk443..5.4...
              ..55..44w3w3w33.445554..
              .5..5544445445554.445...
              ..445K54K544554443.4455.
              555544554435544ddcc4..45'''

    def foot(self, f, x, y, near):
        self.paste('554' if near else '443', x + (1 if f == SIDE else 0), y)

    def arms(self, a, j, b, right):
        super().arms(a, j, b, right)
        self.paste('54\n43', *j)

    def held(self, x, y, turn, p):
        sword(self, x, y, turn, 11)

    def second(self, x, y, turn, p):
        """A shield; from the side one sees its edge."""
        if not p.free:
            x, wide = (x + 1.5, 2) if self.f == SIDE else (x + .5, 4.3)
            self.ball(x, y - 1, wide, 4.3, 'stone', (4, 3, 2))
            self.ball(x, y - 1, wide * .37, 1.6, 'stone', (5, 5, 3))

    def head(self, f, p, x, y):
        """The skull arrives a beat after the rest."""
        gap = 1
        if p.anim == 'walk':
            x += [0, 1, 1, 0, -1, -1][p.i] if f != SIDE else [0, -1, 0][p.i % 3]
            gap = 1 + (p.i % 3 == 1)
        if p.face == 'roar' or p.anim in ('hurt', 'death'):
            gap = 3
        if p.anim == 'idle' and p.i == 2:
            gap = 2
        jaw = '..k44443..\n..444433..' if f == FRONT else '...kk44443.\n...444433..' if f == SIDE else None
        if jaw:
            j = rows(jaw)
            self.paste(['..kkkkkk..' if f == FRONT else '...kkkkkk..'] * (gap - 1) + j, x, y)
            y -= 1 + gap
        super().head(f, p, x, y)


def sword(foe, x, y, turn, long):
    """A straight blade, its edge to the light."""
    foe.tool(x, y, turn, [('line', -2, 0, 0, 1, 'timber', 2), ('poly', [(2, -1), (long - 2, -1), (long, 0), (long - 2, 1), (2, 1)], 'stone', 4),
                          ('poly', [(.5, -2.4), (1.5, -2.4), (1.5, 2.4), (.5, 2.4)], 'flame', 2)])


# ---- the orc, in clay ----------------------------------------------------------------------------------------------
def rusted(clay, cel, m, v):
    """Old iron: rust eats it from below, in patches."""
    cel.fill(m & (noise(clay.h, clay.w, 2.6, 12) > .7) & (v < .3), 'cocoa', 2)


GREEN = Skin('greenskin', 1, (-.3, .08, .5, .88), group='skin')
PELT = Skin('hide', 0, (-.35, .22, .78), rag=(2.8, 3.4), grain=fur(1.6, 5, .45), group='pelt')
IRON = Skin('blackiron', 1, (-.1, .42, .86), over=rusted, group='iron')
HARNESS = Skin('cocoa', 0, (-.3, .5), group='harness')
HAFT = Skin('blackstraw', 1, (0, .6), group='haft')
CREST = Skin('jet', 0, (.1, .7), rag=(.8, 2.4), group='crest')


def edged(clay, cel, m, v):
    """A blade: dark where it is forged, bright where it is ground."""
    cel.fill(m, 'stone', 1 + (clay.ly > 3.4) + 2 * (clay.ly > 6.9))


BLADE = Skin('stone', 1, (), over=edged, group='blade')
ORC_KEY = {'k': INK, **{str(t + 1): C('greenskin', t) for t in range(6)}, 'w': C('ivory', 3), 'v': C('ivory', 1), 'e': (C('flame', 2), C('flame', 2)), 'b': C('ivory', 1), 's': C('greenskin', 5)}
ORC_FACE = {
    FRONT: rows('''....23332....
                   ..234444332..
                   .24555554443.
                   .45555555s33.
                   .44555545s43.
                   .21345531s12.
                   .31ke151bk13.
                   .232115112s2.
                   2343245423s32
                   344w14541w332
                   344w22122w332
                   245wkkkkkw321
                   .24444443321.
                   ..345544332..
                   ...2333322...'''),
    SIDE: rows('''...23333.....
                  ..2444443....
                  .234555554...
                  .2344555555..
                  .234444455...
                  .23344431k3..
                  .2334443ke4..
                  .223344421445
                  .123344433455
                  ..2234443w34.
                  ..2234443wkk.
                  ..12345554w..
                  ...12344443..
                  ....223332...''')}
ORC_FACES = {
    FRONT: {'shut': {6: '.32kk151kk23.'}, 'roar': {10: '243wkkkkkw321', 11: '132vkxxxkv221', 12: '.123kxxxk321.', 13: '..23kkkkk21..', 14: '..123333221..'}},
    SIDE: {'shut': {6: '.2334443kk4..'}, 'roar': {9: '..2234443kkk.', 10: '..223443wkxk.', 11: '..122345wkkk.', 12: '...1234555w..', 13: '....1234443..'}}}
ORC_KEY['x'] = C('wine', 1)


def across(clay, way):
    """Square to `way` on the picture, and down: where a blade's edge hangs whichever way its haft goes."""
    x, y = (clay.view @ way)[:2]
    x, y = (-y, x) if x <= 0 else (y, -x)
    return clay.view.T @ np.array((x, y, 0.)) / max(.3, np.hypot(x, y))


def cleaver(clay, at, way, long=13):
    """A butcher's blade on a cart's axle."""
    way = np.array(way, float) / np.linalg.norm(way)
    down = across(clay, way)
    to = lambda u, b=0: at + way * u + down * b
    clay.limb([to(-5), to(long + 1.5)], (1, 1), HAFT)
    clay.sheet([to(long - 1.5, 0), to(long - 6, .4), to(long - 7.5, 5.6), to(long - 5, 7.6), to(long + .5, 7.4), to(long + 3, 5), to(long + 1, .4)], BLADE)


def orc(clay, f, hip=(0, 0, 0), lean=.34, roll=0, twist=0, feet=((0, 0), (0, 0)), hands=((1.5, 9, 10.5), (3.5, 8, -10)), way=(0, .8, .5), nod=0, look=0, face='', fall=0, puff=0, lost=None):
    """The words are the troll's: `feet`, `hands` (the right one first), `way` the blade's haft points, `fall` on his face, `lost` the blade out of his hand."""
    hips = Joint((hip[0] - 2.8, 8.2 + hip[1], hip[2]), Joint().to(0, 0, 0, roll=roll * .5, pitch=-fall).r)
    spine = hips.to(0, 1, 0, pitch=-lean, yaw=twist, roll=roll)
    clay.ball(hips.to(0, -.4, 0), (4.4, 3.4, 5.6), HARNESS)
    clay.ball(spine.to(0, 4.4, 0), (4.6, 5, 6.2), GREEN)
    clay.ball(spine.to(.2, 1, 0), (5, 1.5, 6.4), IRON.like(group='belt'))
    clay.limb([hips(3.2, 1, 0), hips(3.8, -2, 0), hips(3.6, -4.6, .4)], (2, 1.7, .8), PELT.like(group='flap'))
    clay.face(hips(5.4, 1.4, 0), ['oOo', 'ooq'], {'o': C('blackiron', 3), 'O': C('blackiron', 4), 'q': C('blackiron', 2)}, near=2)
    chest = spine.to(.2, 9.6, 0)
    clay.ball(chest, (5 + puff * .5, 5, 8 + puff), GREEN)
    clay.ball(chest.to(-1.2, 1.8, 0), (4.6, 3.4, 8), PELT.like(rag=(1.4, 3.4)))
    clay.ball(chest.to(-3.4, -2.4, 0), (3.2, 7.4, 6.8), PELT)
    clay.limb([chest(3.6, 3, 5.5), chest(5.6 + puff * .5, -1, 0), chest(4.6, -5, -4.5)], (.9, .9, .9), HARNESS.like(group='strap'))
    for k in (1, -1)[:1 if f == SIDE else 2]:
        pad = chest.to(-.2, 3, 8.4 * k, roll=.3 * k)
        clay.ball(pad, (4.2, 3.3, 3.8), IRON.like(group='pad%d' % k))
        for a, s in ((2.8, -1.6), (3.2, 1.2), (-2.8, -1.6), (-3.2, 1.2)):
            clay.face(pad(a, 1, s), ['o'], {'o': C('blackiron', 4)}, near=1.2, mid=(0, 0))
    head = chest.to(4.2, 4.4, 0, pitch=lean * .9 - nod, yaw=look)
    skull = GREEN.like(group='face', base=1)
    clay.ball(head.to(0, 1, 0), (4, 3.9, 4.1), skull)
    clay.ball(head.to(1, -2.4, 0), (3.6, 2.6, 4.6), skull)
    if f != BACK:
        art = [ORC_FACES[f].get(face, {}).get(j, r) for j, r in enumerate(ORC_FACE[f])]
        clay.face(head(4, 0, 0) if f == FRONT else head(1, 0, 3), art, ORC_KEY, near=3, mid=(6, 7) if f == FRONT else (6, 7))
    clay.limb([head(1.6, 5, 0), head(-1.6, 6, 0), head(-4.6, 4, 0), head(-6, .4, 0)], (.8, 1.7, 1.5, .8), CREST)
    for k in (1, -1):
        clay.limb([head(-.8, 1, 3.8 * k), head(-2.4, 2.8, 6.8 * k)], (1.4, .4), GREEN.like(group='ear%d' % k))
    for n, k in ((0, 1), (1, -1)):
        fwd, up = feet[n]
        ankle = np.array((fwd - 1.8, 3 + up, 4.6 * k), float)
        thigh = hips(0, -1, 3.6 * k)
        knee = mix3(thigh, ankle, .5) + np.array((1.8, 0, .7 * k))
        clay.limb([thigh, knee, ankle], (3.2, 2.7, 2.2), HARNESS.like(group='leg%d' % n))
        clay.limb([mix3(knee, ankle, .4), ankle], (2.7, 2.5), PELT.like(group='shin%d' % n, rag=(1, 2.4)))
        foot = Joint((fwd - .4, 1.8 + up, 4.8 * k), Joint().to(0, 0, 0, pitch=.08 * up).r)
        clay.ball(foot, (3.6, 1.9, 2.7), HARNESS.like(group='foot%d' % n))
        clay.ball(foot.to(2.6, -.1, 0), (1.8, 1.5, 2.1), IRON.like(group='toe%d' % n, over=None))
        shoulder, hand = chest(.4, 1.6, 8 * k), np.array(hands[n], float) + (hip[0], 0, hip[2])
        elbow = mix3(shoulder, hand, .48) + np.array((-2, 0, 1.6 * k))
        clay.limb([shoulder, elbow], (3, 2.6), GREEN.like(group='arm%d' % n))
        clay.limb([elbow, hand], (2.7, 2.4), GREEN.like(group='fore%d' % n))
        clay.limb([mix3(elbow, hand, .3), mix3(elbow, hand, .72)], (3, 2.9), IRON.like(group='brace%d' % n))
        clay.ball(Joint(hand), (2.6, 2.5, 2.6), GREEN.like(group='fist%d' % n))
    if lost:
        cleaver(clay, np.array(lost[0], float), lost[1])
    else:
        cleaver(clay, np.array(hands[0], float) + (hip[0], 0, hip[2]), way)


class Orc(Foe):
    """A slab of shoulders under a bear's hide, with an old scar through one eye. He speaks once, and then all of them hit harder."""
    cell, ground = 64, 54
    wide, armw = 7, 4                     # what a sword hits: he is modelled in clay, not put together from these
    fps = {'walk': 7, 'idle': 3}

    def pose(self, f, anim, i):
        rest = ((1.5, 9, 10.5), (3.5, 8, -10))
        carry = (-.62, .74, .2) if f == SIDE else (-.1, .8, .52)
        if anim == 'idle':
            b = (0, .7, 1, .4)[i]
            return dict(hip=(0, -.5 * b, 0), puff=.6 * b, lean=.34 + .02 * b, nod=(0, .02, .05, 0)[i], face='shut' if i == 3 else '', hands=rest, way=carry)
        if anim == 'walk':
            go = i / 6 * 2 * np.pi
            c = np.cos(go)
            up = lambda a: max(0, np.sin(a)) * 3
            return dict(hip=(0, (0, -1.2, .8)[i % 3], (.9 if i < 3 else -.9) * (.4, 1.2, 1)[i % 3]), roll=(.06 if i < 3 else -.06), twist=-c * .2, lean=(.36, .44, .38)[i % 3],
                        nod=(0, -.06, 0)[i % 3], feet=((4.4 * c, up(go + np.pi)), (-4.4 * c, up(go))), hands=((1.5 - 3 * c, 9, 10.5), (3.5 + 4 * c, 8 + abs(c), -10)), way=carry)
        if anim == 'windup':
            return [dict(hip=(-1, -1, 0), lean=.3, twist=.3, hands=((-3, 19, 9), (4, 17, 1)), way=(-.6, .75, .25), nod=.05),
                    dict(hip=(-1, 1, 0), lean=-.06, hands=((-4, 28, 4), (-1, 27, -3)), way=(-.8, .58, .12), nod=.1, face='roar')][i]
        if anim == 'attack':
            if f == BACK:
                return [dict(hip=(1, 0, 0), lean=.4, hands=((6, 24, 4), (5, 22, -3)), way=(.5, .85, 0), feet=((-2, 0), (2, 0))),
                        dict(hip=(2, -1, 0), lean=.5, hands=((8, 20, 4), (7, 18, -3)), way=(.72, .7, 0), feet=((-2, 0), (2, 0))),
                        dict(hip=(1, -1, 0), lean=.46, hands=((7, 19, 4), (6, 16, -3)), way=(.72, .7, 0), feet=((-2, 0), (2, 0)))][i]
            near = f == FRONT
            return [dict(hip=(1, -1, 0), lean=.6, hands=((9 - 4 * near, 14, 3 + 5 * near), (7 - 2 * near, 12, -4 + 4 * near)), way=(.96, -.22, 0), feet=((-3, 0), (3, 0)), face='roar'),
                    dict(hip=(1, -2, 0), lean=.7, hands=((9 - 4 * near, 10, 3 + 5 * near), (7 - 2 * near, 9, -4 + 4 * near)), way=(.94, -.36, 0), feet=((-3, 0), (3, 0)), face='roar'),
                    dict(hip=(0, -1.6, 0), lean=.62, hands=((7 - 2 * near, 10, 4 + 4 * near), (6 - near, 9, -4 + 4 * near)), way=(.9, -.4, 0), feet=((-3, 0), (3, 0)))][i]
        if anim == 'hurt':
            return dict(hip=(-1, 0, 0), lean=-.1, twist=.25, nod=-.2, look=.25, hands=((1, 17, 13), (4, 19, -12)), way=(-.4, .8, .4), face='shut', feet=((-2, 0), (2, 1)))
        return [dict(hip=(-1, 1.5, 0), lean=-.16, twist=.25, nod=-.25, hands=((1, 18, 13), (4, 20, -12)), way=(-.4, .8, .4), face='shut', feet=((-2, 1), (2, 2))),
                dict(hip=(0, -4, 0), lean=.6, nod=.1, hands=((5, 5, 11), (7, 4, -9)), way=(-.5, .7, .4), face='shut', feet=((-4, 0), (-1, 0))),
                dict(hip=(-5, -4, 0), lean=.4, fall=.8, nod=-.3, hands=((9, 5, 10), (11, 4, -9)), lost=((13, 20, -9), (-.3, -.9, 0)), face='shut', feet=((-8, 0), (-6, 0))),
                dict(hip=(-5, -5.4, 0), lean=.3, fall=1.12, nod=-.4, hands=((10, 2.6, 11), (12, 2.6, -9)), lost=((17, 14, -7), (.22, -.96, 0)), face='shut', feet=((-8, 0), (-6, 0)))][i]

    def frame(self, f, anim, i):
        f = SIDE if anim == 'death' and i > 1 else f
        clay = Clay(self.cell, self.cell, (self.cell // 2, self.ground - 2 - (f == SIDE)), {FRONT: np.pi / 2 - .2, SIDE: 0, BACK: -np.pi / 2 - .2}[f])
        orc(clay, f, **self.pose(f, anim, i))
        cel = clay.paint()
        if anim == 'attack' and i < 2:
            swoosh(self, cel, f, i, {SIDE: (2, 18, 26.6, (140, -16), (60, -26)), FRONT: (0, 17, 17.4, (120, 262), (200, 266)), BACK: (0, 17, 24.6, (15, 80), (40, 85))}[f])
        return cel


def swoosh(foe, cel, f, i, told):
    """What a blow leaves in the air. `told`: the middle of its round (ahead of the foot, over the ground), how wide, and from where to where, each frame."""
    x, y, r = told[:3]
    m, t = crescent(foe.cell, foe.cell / 2 + x, foe.ground - y, r, *told[3 + i], foe.sweep)
    free = m & ~cel.a
    free[0] = free[-1] = free[:, 0] = free[:, -1] = False
    free &= move(free, 1, 0) | move(free, -1, 0) | move(free, 0, 1) | move(free, 0, -1)  # no lone pixel of it
    cel.c = np.where(free, np.where(t > .55, foe.trail[0], foe.trail[1]), cel.c)


class Pirate(Foe):
    """Whistles while he works. What he works at is your satchel."""
    skin = 'skin'
    leg, chest, neck = 6, 8, 1
    trousers, sleeve, fore, fist = ('red', 0), ('plaster', 4), ('plaster', 4), ('skin', 2)
    gait = dict(stride=4, lift=3, bob=1, hop=1, sway=2, lean=0, swing=3)
    fps = {'walk': 9}
    blow, reach = 'slash', 13
    heads = {FRONT: rows('''...RRrr...
                            .RRRrrrrx.
                            RRrrrrrrxx
                            Rrrrrrrxxx
                            Xxxxxxxxxx
                            2kk2222kk1
                            22k2221k21
                            g2k2112k1g
                            .22222211.
                            ..12kk11..
                            ...1111...'''),
             SIDE: rows('''...RRrr....
                           .RRRrrrrx..
                           RRrrrrrrrx.
                           Rrrrrrrrxx.
                           xxXxxxxxxx.
                           .112222kk1.
                           .12222222k2.
                           .1g222222k22
                           .g122222221.
                           ..1122222k..
                           ...111111...'''),
             BACK: rows('''...RRrr...
                           .RRRrrrrx.
                           RRrrrrrrxx
                           Rrrrrrrxxx
                           xxxxxxxxxx
                           .xxxxxxxx.
                           .12222111.
                           g12222111g
                           .11221111.
                           ..111111..
                           ...1111...''')}
    faces = {FRONT: {'shut': [(2, 6, '2'), (7, 6, '2')],
                     'ouch': [(1, 5, 'k2/2k/k2'), (7, 5, '2k/k2/2k'), (3, 9, 'kkkk/.kk.')],
                     'roar': [(1, 5, 'k22222k/2k222k2'), (1, 8, '.kkkkkk./.kwwwwk./..krrk..')], 'whistle': [(4, 8, '2k/2k')]},
             SIDE: {'shut': [(9, 6, '2/k')], 'ouch': [(8, 5, '2k/k2/2k'), (7, 9, 'kkk')],
                    'roar': [(6, 8, '2kkkk./2kwwk./1kkk..')], 'whistle': [(8, 9, '122k')]}}
    torso = {FRONT: '''.ddW22Wcc.
                       eddW22Wdcc
                       eddWW2Wdcc
                       edcWWWVccb
                       edcWWWVccb
                       rRRRrrrrxx
                       .xrrrrrxX.
                       .XxxXXxXX.
                       .XXx..XXX.''',
             SIDE: '''.eddcW..
                      .eddcWW.
                      eeddcWWV
                      eeddccWV
                      edddccWV
                      RRrrrrrx
                      .xrrxxxX
                      .XxxXXXX
                      .XXX.XX.''',
             BACK: '''.edddddcc.
                      eedddddccc
                      eedddddccc
                      eddddddccb
                      eddddccccb
                      rRRRrrrrxx
                      .xrrrrrxX.
                      .XxxXXxXX.
                      .XXx..XXX.'''}
    drop = 2
    planted = (16, -11, -66)
    lies = '''...........................
              .........................d.
              ........................ddc
              .....rr.....WWWW.......ddcb
              ...RRrrr...dWWWWVdd.XX.ddc.
              ..RRrrrrk22eddWWcccrxXXXcb.
              .RRrrrrr2222eddWWccrxXXXc..
              rr.xrrrr2k2k2ddcWVcrxXX.ddc
              .r..xxxg2222W2cccccrxXXXXdc
              ........1kk1WWWs2......bccb'''

    def idle(self, f, p, i):
        """He whistles, and beats time with a boot."""
        super().idle(f, p, i)
        p.face = 'whistle' if i else ''
        p.head = ((-1, 0, 1, 0)[i], 0)
        p.feet = ((0, -(i % 2)), (0, 0))

    def foot(self, f, x, y, near):
        if f == SIDE:
            self.paste('dd..\nddc.\ncccb', x + .5, y, by=-(not near))
        else:
            self.paste('ddc\ndcc\nccb', x, y)

    def held(self, x, y, turn, p):
        cutlass(self, x, y, turn, 12)

    def head(self, f, p, x, y):
        """The knot of his kerchief; its ends fly when he moves."""
        s = p.i % 2 if p.anim != 'idle' else p.i // 2
        if f == SIDE:
            self.paste(('RR...\n.rrRR\n..xrr\n.rx..', '.....\nRRrRR\n.xxrr\nrrx..')[s], x - 7, y - 4)
        ends = ('RR...\nrrRRr\n.x.rr', 'RRrr.\nrr.rr\n.xr..')[s]
        if f == FRONT:
            self.paste(ends, x + 6, y - 4)
        super().head(f, p, x, y)
        if f == BACK:
            self.paste(ends, x - 6, y - 4, flip=True)

    def mid(self, f, p):
        if f == SIDE and p.anim != 'death':
            self.paste(['rr\nrx\n.x', '.rr\nrx.\nx..'][p.i % 2], self.top[0] - 3.5, self.top[1] + 7)


def inside(n):
    y, x = np.mgrid[0:n, 0:n]
    return (x > 0) & (y > 0) & (x < n - 1) & (y < n - 1)


def cutlass(foe, x, y, turn, long, ramp='stone'):
    """A curved blade: wide at the end, a gold hand-guard."""
    a = 1 if math.sin(math.radians(turn)) + math.cos(math.radians(turn)) > 0 else -1
    foe.tool(x, y, turn, [('line', -1, 0, 0, 2, 'timber', 2),
                          ('poly', [(2, -1), (long * .6, -1.4), (long, 1.2), (long * .75, 1.6), (long * .4, .8), (2, .6)], ramp, 4),
                          ('line', 1, 1, 0, 3, 'flame', 2), ('line', -1, 1, -1.6 * a, 1, 'flame', 1)])


class Gunner(Pirate):
    """A spyglass tied to a blunderbuss. He would rather look than shoot."""
    sleeve, fore, fist, trousers = ('stone', 1), ('stone', 1), ('skin', 2), ('plaster', 3)
    gait = dict(stride=4, lift=2, bob=1, sway=1, lean=0, swing=1)
    fps = {'walk': 9}
    blow, both, reach = 'aim', 6, 14
    tweak = {(FRONT, 0): dict(hand=(-.6, .75), turn=-38), (FRONT, 1): dict(hand=(-.12, .55)), (FRONT, 2): dict(hand=(-.12, .4)),
             (FRONT, 3): dict(hand=(-.5, .55), turn=-30), (FRONT, 4): dict(hand=(-.6, .75), turn=-25)}
    carry = {FRONT: (-.7, .8, 14, 2), SIDE: (.05, .75, 22, 2), BACK: (.95, .35, 62, 0)}
    heads = {FRONT: rows('''.....JJJJ.....
                            ...JjjJJJll...
                            g..JjJJJJll.gy
                            gJgJjJJJJllgly
                            .gJgggggggylg.
                            ..ggJJJJJlyy..
                            ...kkkkkkkk...
                            ..2kk2222kk1..
                            ..22k2221k21..
                            ..22k2112k11..
                            ...12222211...
                            ...yg1kk1yy...
                            ...yyggyyqq...'''),
             SIDE: rows('''....JJJl......
                           ..JjjJJJll....
                           g.JjJJJJJll...
                           gJgJJJJJlll.gg
                           .gJggggggggggy
                           ..gggJJJJJlly.
                           ...kkkkkkkkk..
                           ...cb1222kk1..
                           ..ccb122222k..
                           ..cbb122222k22
                           ...bb122222...
                           ..yggyy2kk....
                           ..yyggyyyq....'''),
             BACK: rows('''.....JJJJ.....
                           ...JjjJJJll...
                           gg.JjJJJJll..g
                           gJgJjJJJJllgJg
                           .gJgggggggyJy.
                           ..gyJJJJJlyy..
                           ...kkkkkkkk...
                           ..1bcccbbb1...
                           ..1ccdccbbb...
                           ..1bcccbbb1...
                           ...1ccbbb1....
                           ...yggggyyq...
                           ...yyggyyqq...''')}
    faces = {FRONT: {'shut': [(4, 8, '2/2'), (9, 8, '2/2')],
                     'aim': [(3, 7, '2222'), (3, 8, '2kk2/2222'), (8, 7, 'www/wkw/www')],
                     'ouch': [(3, 7, 'k2/2k/k2'), (9, 7, '2k/k2/2k')],
                     'roar': [(4, 10, '2kkkk2/ykrrky')]},
             SIDE: {'shut': [(10, 8, '2/k')], 'aim': [(8, 7, '2kkk')], 'ouch': [(9, 7, '2k/k2/2k')], 'roar': [(7, 10, '2kkkk/ykrrk')]}}
    torso = {FRONT: '''.JJgWWgJl.
                       jJJgWWgJll
                       jJJgWVgJll
                       jJJgWVgJll
                       jJJgWVgJll
                       ccdgGgdccb
                       jJJg..gJll
                       jJJg..gJll
                       .JJ....ll.''',
             SIDE: '''.jJJJg..
                      .jJJJgW.
                      jjJJJgWV
                      jJJJllgV
                      jJJJllgV
                      cddcccgb
                      jJJJllgl
                      jJJJllg.
                      .JJ.ll..''',
             BACK: '''.jJJJJJll.
                      jjJJJJJlll
                      jjJJJJJlll
                      jJJJJJJlll
                      jJJJJJllll
                      ccddddcccb
                      jJJJlJJlll
                      jJJJlJJlll
                      .JJ...ll..'''}
    planted = (17, -13, -84)
    lies = '''...........................
              ........................d..
              .....JJ...............WWdd.
              ....JJJJ.............WWWddc
              ...JJJJJJ.jJJJJ.ccJJJJJWWdc
              ..gJJJJJJJgjJJJJcdcJJJlVcc.
              .ggGgggggggggJJJcgcJJJl....
              ..JJJlllllllgWWJcdcJJllWWdd
              ....k2222kygyyJJcccllllWVdc
              ....2222yyyyJJJJJ2.lll..ccb'''

    def held(self, x, y, turn, p):
        """Seen end on, it is a round dark hole with a bright lip."""
        if self.f == FRONT and p.pull or (self.f == FRONT and p.loose == 1):
            self.ball(x + 1, y, 5, 5, 'stone', (5, 4, 3))
            self.ball(x + 1, y, 3.3, 3.3, 'ink', (0, 0, 1))
            self.muzzle = (x + 1, y)
            return
        s = -1 if 90 < turn % 360 < 270 else 1
        self.tool(x, y, turn, [('poly', [(-6, 1 * s), (-5, 3 * s), (-1, 0), (0, -1 * s), (-3, -1 * s)], 'timber', 2), ('line', -2, 5, 0, 2, 'timber', 3),
                               ('line', 3, 10, -.5 * s, 2, 'stone', 3), ('poly', [(10, -2), (13, -3.4), (13, 3), (10, 1.4)], 'stone', 4),
                               ('line', 1, 6, 2 * s, 1, 'flame', 2), ('line', 6, 7, 2.5 * s, 2, 'flame', 3)])
        a = math.radians(turn)
        self.muzzle = (x + 13 * math.cos(a), y - 13 * math.sin(a))

    def flourish(self, f, p):
        if not p.pull and p.loose != 1:
            return
        x, y = self.px(*self.muzzle)
        n = self.cell
        yy, xx = np.mgrid[0:n, 0:n]
        a = math.radians(p.turn if f != FRONT else -90)
        dx, dy = math.cos(a), -math.sin(a)
        if p.pull:  # the gleam that says now
            x, y = (x + 4, y - 4) if f == FRONT else (x, y)
            for d in range(-3, 4):
                c = C('flame', 4) if abs(d) < 2 else C('flame', 3)
                for q in ((int(x + d), int(y)), (int(x), int(y + d))):
                    self.cel.dot(*q, c)
                    self.cel.glow[q[1], q[0]] = c
        else:
            u, v = (xx - x) * dx + (yy - y) * dy, abs(-(xx - x) * dy + (yy - y) * dx)
            ang = np.arctan2(yy - y, xx - x)
            d = np.hypot(xx - x, yy - y)
            star = inside(n) & ((d < 5.5 + 3 * np.cos(ang * 6)) if f == FRONT else (u > -1) & (v < 5.5 - abs(u - 4) * .9 + 1.6 * np.cos(u * 2.2)))
            for m, tone in ((star, 1), (star & (d < 6.5), 2), (star & (d < 4.5), 4)):
                self.cel.fill(m, 'flame', tone)
                self.cel.glow = np.where(m, C('flame', min(4, tone + 1)), self.cel.glow)

    def head(self, f, p, x, y):
        bounce = int(p.anim == 'walk' and p.i % 3 == 2) + 2 * (p.loose == 2)
        feathers = 'ww.......\n.www..ww.\n..wWw.wWM\n...WWwWWM\n....WMWM.' if f != SIDE else 'www........\n.wwWww.ww..\n...WWWwwWw.\n.....MWWWWM\n.......MMM.'
        self.paste(feathers, x - (4 if f == SIDE else 3), y - 10 - bounce)
        Foe.head(self, f, p, x + (f == SIDE), y)
        s = p.i % 2 if p.anim != 'idle' else p.i // 2
        if f == BACK:  # a sailor's plait
            self.paste(('dcb\nRRr\ndcb\n.dc\n.c.', 'dcb\nRRr\ndcb\ndc.\n.c.')[s], x, y + 3)
        elif f == SIDE:
            self.paste(('.cb\nRr.\ncb.\nc..', 'RRr\ndcb\nc..')[s], x - 6, y + 1 - s)

    mid = Foe.mid

    def idle(self, f, p, i):
        """He looks through his glass again, to be sure."""
        Foe.idle(self, f, p, i)
        if i in (1, 2):
            p.face = 'aim'

    def fistat(self, x, y, right):
        if self.f != FRONT or not self.p.pull and self.p.loose != 1:  # his hands are behind the muzzle
            super().fistat(x, y, right)


class Captain(Pirate):
    """Beard first. The gull has the better eyesight and the worse temper."""
    cell, ground = 64, 54
    leg, chest, neck = 5, 9, 2
    wide, arm = 4.5, 3.8
    trousers, sleeve, fore, fist = ('stone', 0), ('red', 2), ('red', 2), ('skin', 2)
    gait = dict(stride=3.5, lift=2, bob=1, sway=2, lean=0, swing=2.5)
    fps = {'walk': 8}
    blow, reach = 'slash', 14
    heads = {FRONT: rows('''......JJJl......
                            ....JjJJJJll....
                            .gg.JjJwwJll.gy.
                            gJJgJJkwwkllgJly
                            GgJJggwwwwgyllgy
                            .gggJJJkkJJlgyy.
                            ...gggggyyyyy...
                            ....2wW22Ww1....
                            ....22k33k21....
                            ...g2wk33kW1g...
                            ....wwW33WwV....
                            ....wwwWWwwV....
                            ....wwwkkWWV....
                            .....wwWWWV.....
                            ......wWWV......
                            .......WV.......'''),
             SIDE: rows('''....JJJl......
                           ..JjJJJJll....
                           .JjJJJJJJll...
                           gJJJJJJwwllgg.
                           GgJJJJJwwllllg
                           .ggggggggggyy.
                           ...ggggggyyy..
                           ...112222wW...
                           ...12222222k..
                           ...g12222wk33.
                           ....1wwwwWW33.
                           ....wwwwwwww..
                           .....wwwwkkW..
                           .....WwwwwwV..
                           ......WwwWV...
                           .......WWV....'''),
             BACK: rows('''......JJJl......
                           ....JjJJJJll....
                           .gg.JjJJJJll.gy.
                           gJJgJJJJJJllgJly
                           GgJJggggggyyllgy
                           .gggJJJJJJllgyy.
                           ...gggggyyyyy...
                           ....rrrrrrxx....
                           ....1WWWWWV1....
                           ...g1WWWWWV1g...
                           ....1WWWWVV1....
                           .....WWWWVV.....
                           .....WWWVVV.....
                           ......WWVV......''')}
    faces = {FRONT: {'shut': [(6, 9, '2'), (9, 9, '2'), (6, 8, '2'), (9, 8, '2')],
                     'ouch': [(5, 8, 'k33k33k'[:2] + '/3k'), (9, 8, '2k/k2')],
                     'roar': [(5, 8, 'k3333k'), (6, 11, 'kkkk/krrk/kkkk')]},
             SIDE: {'shut': [(10, 9, '2')], 'ouch': [(9, 8, '2k/k2')], 'roar': [(8, 11, 'kkk/krk/kkk')]}}
    torso = {FRONT: '''.RrrgWWgrrx.
                       RrrrgWWgrrxx
                       RrrrgWWgrrxx
                       RrrrgWVgrrxx
                       rrrrgWVgrrxx
                       ccddgGGgdccb
                       ccdcgkkgcccb
                       RrrrgJlgrrxx
                       Rrrg.JJ.gxxx
                       .rrg....gxx.''',
             SIDE: '''.Rrrrg...
                      RRrrrrgW.
                      RrrrrrgWV
                      RrrrrxgWV
                      RrrrrxgWV
                      cdddccgGb
                      ccdcccgkb
                      Rrrrrxxgl
                      Rrrrrxxg.
                      .rrr.xx..''',
             BACK: '''.RrrrrrrrrX.
                      RRrrrrrrrrxx
                      RrrrrrrrrrxX
                      RrrrrrrrrxxX
                      rrrrrrrrrxxX
                      ccddddddcccb
                      ccddcccccccb
                      RrrrrxrrrrxX
                      RrrrrxrrrrxX
                      .rrr...xxx..'''}
    gulls = {'sit': '''..www..
                       .wwkw..
                       gwwwww.
                       yywwwMj
                       ..wwMMj
                       ...MM..''',
             'look': '''..www..
                        .wkwwg.
                        .wwwwyy
                        .wwwMj.
                        ..wMMj.
                        ...M...''',
             'fly': '''jM.....Mj
                       jww...wwj
                       .wwwwwww.
                       ..wwkwgg.
                       ...wwwy..
                       ....M....'''}
    lies = '''.......wwk................
              ......wwwwgg..............
              ....jwwwww.y..........l...
              ...jMwwww.............ll..
              ....MMyMy.....RrrR....llJ.
              ....JJyJyll.RrrrrrrcRR.lJJ
              ..gJJJJJJJlgrrrggrrcgrrrlJ
              .gggggggggggyrrgWWgcdgrrr.
              ..kk22w2w22kwwwgWVgcGgrr..
              ....g22322wwwwwwVrrckgrxll
              .....1332wwwwwVrrrxccgxxllJ'''

    def foot(self, f, x, y, near):
        """One boot, one leg of good elm."""
        if near == (f != BACK):
            self.paste('JJl\nJgl\nJJll' if f == SIDE else 'JJl\nJgl\nJll', x, y)
        else:
            self.paste('ed\nec\ndc', x, y)

    def held(self, x, y, turn, p):
        cutlass(self, x, y, turn, 13)

    mid = Foe.mid
    idle = Foe.idle

    def head(self, f, p, x, y):
        Foe.head(self, f, p, x + (f == SIDE), y)

    def over(self, f, p):
        side = {FRONT: 1, SIDE: -1, BACK: -1}[f]
        x, y = self.top[0] + side * (self.wide + (1 if f != SIDE else 0)), self.top[1]
        if f != SIDE:
            self.paste('GgGgy\ny.y.q', x, y + 2, ring=-1)
        air = p.anim in ('windup', 'attack', 'hurt', 'death')
        if air:
            lift = {'windup': 3 + 2 * p.i, 'attack': 7, 'hurt': 6, 'death': 7}[p.anim]
            self.paste(self.gulls['fly'], x + side * 3, y - lift, flip=side > 0)
        else:
            self.paste(self.gulls['look' if p.anim == 'idle' and p.i in (1, 2) else 'sit'], x + side, y + (p.anim == 'walk' and p.i % 3 == 1), flip=side < 0 and f != SIDE)


class Boneknight(Foe):
    """He lost the arm long ago, and kept it. It has a good reach."""
    cell, ground = 64, 54
    skin = 'plaster'
    leg, chest, neck = 6, 9, 2
    stance, wide, arm = 3, 5, 4
    legw, armw = 3, 3
    trousers = sleeve = fore = fist = ('stone', 2)
    key = {'n': C('lilac', 1), 'N': C('lilac', 0), 'H': C('lilac', 2)}
    gait = dict(stride=4, lift=2, bob=1, stamp=1, sway=1, lean=0, swing=1)
    fps = {'walk': 7, 'idle': 3}
    blow, reach = 'overhead', 14
    chin = True
    carry = {FRONT: (-1.1, .7, 100, 2), SIDE: (1.3, .55, 82, 2), BACK: (1.1, .7, 80, 2)}
    heads = {FRONT: rows('''....iijJ....
                            ..iIIiijjJ..
                            .iIIiiijjjJ.
                            .iIiiiijjjJ.
                            .iikkijkkjJ.
                            IIiiiiijjjJJ
                            .ygggggyyyq.
                            .ikkkkkkkkJ.
                            .ikzzkkzzkJ.
                            .ikzZ45Zzkl.
                            .jk455444kl.
                            .jkw4w4w4kl.
                            ..Jk4433kl..'''),
             SIDE: rows('''....iijJ....
                           ..iIIiijjJ..
                           .iIIiiijjjJ.
                           .iIiiiijjjJ.
                           .iiiiijjkkkJ
                           IIiiiiijjjJJ
                           .yggggggggyy
                           .iijjjkkkkk.
                           .iijjjkkzzk.
                           .iijjjk4zZ4.
                           .jijjJk4444.
                           .jjjJJkw4w4.
                           ..jjJJlk44..'''),
             BACK: rows('''....iijJ....
                           ..iIIiijjJ..
                           .iIIiiijjjJ.
                           .iIiiiijjjJ.
                           .iiiiijjjjJ.
                           IIiiiiijjjJJ
                           .ygggggyyyq.
                           .iiijjjjJJJ.
                           .iiijjjjJJl.
                           .iijjjjJJJl.
                           .jijjjjJJll.
                           .jjjjjJJJll.
                           ..JJJJJJll..''')}
    faces = {FRONT: {'shut': [(3, 8, 'kk'), (7, 8, 'kk')], 'roar': [(3, 11, 'kkkkkk/kw4w4k')], 'ouch': [(3, 8, 'kk'), (7, 8, 'kk'), (3, 11, 'kkkkkk/kw4w4k')]},
             SIDE: {'shut': [(8, 8, 'kk')], 'roar': [(7, 11, 'kkkk/kw4w')], 'ouch': [(8, 8, 'kk'), (7, 11, 'kkkk/kw4w')]}}
    torso = {FRONT: '''..iiHnnnJJ..
                       .iIiHnnNjJJ.
                       .iIiHnnNjJJ.
                       .iiinwwNjJJ.
                       .iiinwwNjJl.
                       .jjiHnnNJll.
                       .cdddgGdccb.
                       .iijHnnNJJl.
                       .JJJHnnNlll.
                       .iijnnnNJJl.''',
             SIDE: '''..iiijjn.
                      .iIiiijnn
                      .iIiiijnN
                      .iiiijjnN
                      .iiijjjnN
                      .jjijJJnN
                      .cdddccgb
                      .iijjjJnN
                      .JJJJJlnN
                      .iijj.nN.''',
             BACK: '''..iiiijjJJ..
                      .iIiiijjjJJ.
                      .iiiijjjjJJ.
                      .iiiijjjjJJ.
                      .iiijjjjJJl.
                      .jjijjjJJll.
                      .cddddddccb.
                      .iijjjjJJJl.
                      .JJJJJJJlll.
                      .iijj..jJJl.'''}
    planted = (15, -12, -78)
    lies = '''........................
              ............nn..........
              ........iiiijnn.........
              .......iIiijjJ.nn.......
              ...iij.iikjjkJJ.n.......
              ..iIijjgggggyyq..ijJ....
              ..iijjJik45k5kJ.iIijJ...
              .nniijJJk4444kliijjJJwwW
              nnnndggdcw4w4kJJJJlliiij
              NNnnniijjJJll.iijjJJJJll'''

    def foot(self, f, x, y, near):
        if f == SIDE:
            self.paste('iijJ.\njjJJl', x + 1, y, by=-(not near))
        else:
            self.paste('ijJ\njJl', x, y)

    def held(self, x, y, turn, p):
        """His own arm, the hand still on it. It opens when he lifts it."""
        shapes = [('line', -2, 1, 0, 2, 'plaster', 4), ('line', 2, 6, 0, 3, 'stone', 3), ('ball', 6.5, 0, 2.2, 'stone', (5, 4, 2)), ('line', 7, 10, 0, 3, 'stone', 3)]
        if p.anim == 'windup' and p.i or p.anim == 'idle' and p.i == 2:
            shapes += [('line', 11, 15, v * 1.0, 1, 'stone', 4) for v in (-2.4, 0, 2.4)] + [('line', 11, 12, 0, 4, 'stone', 3)]
        else:
            shapes += [('ball', 12.4, 0, 2.8, 'stone', (5, 3, 2))]
        self.tool(x, y, turn, shapes)

    def under(self, f, p):
        if f != BACK:
            self.cloak(f, p)

    def cloak(self, f, p):
        blow = [0, 1, 1, 0, -1, -1][p.i] if p.anim == 'walk' else 0
        x, y = self.top
        if f == SIDE:
            art = ['nnn...', 'nnnn..', '.nnnn.', '.Nnnnn', '..Nnnn', '..NNnnn', '...NNnnn', '...NNNnn', '....NNNn', '....NNNN', '....N.NN']
            self.paste([r.ljust(8, '.')[::-1] for r in art], x - 5 - (p.i % 2), y + 12)
        else:
            art = ['nnnnnnnnnn', 'nnnnnnnnNN', 'nnnnnnnnNNN', 'nnnnnnnnnNNN', 'nnnHnnnnNNNN', 'nnnHnnnnNNNN', 'nnnHnnnNNNNN', 'nnnnnNnnNNNN',
                   'nnnnnNnnNNNN', 'nnnnNNnNNNNN', 'nnn.NNN.NNNN', 'nn...N...NN.']
            self.paste(art, x + blow * .5, y + 12)

    def mid(self, f, p):
        if f == BACK:
            self.cloak(f, p)

    def arms(self, a, j, b, right):
        if right:
            super().arms(a, j, b, right)
        self.ball(a[0], a[1], 3, 2.8, 'stone', (5, 3, 2) if right or self.f != SIDE else (3, 2, 1))
        if not right:
            self.paste('kk\nkk' if self.f == SIDE else 'kkk\nkkk\n.c.', a[0] + (1 if self.f == FRONT else -1 if self.f == BACK else 1), a[1] + 3)

    def fistat(self, x, y, right):
        if right:
            super().fistat(x, y, right)

    def head(self, f, p, x, y):
        s = p.i % 2
        super().head(f, p, x, y)
        plume = [['.HHHnn...', 'HHnnnnnN.', 'n...nnnnN', '.....nnnN', '......nN.'], ['..HHnnn..', '.HnnnnnnN', 'Hn...nnnN', '......nnN', '.....nnN.']][s]
        if f == SIDE:
            self.paste([r[::-1] for r in plume], x - 4.5, y - 9)
        else:
            self.paste(plume, x + 4.5, y - 9)


class Turncoat(Foe):
    """Wears his coat inside out, so that both sides may thank him."""
    skin = 'skin'
    leg, chest, neck = 6, 8, 1
    stance, wide = 2, 4
    trousers, sleeve, fore, fist = ('timber', 2), ('lilac', 3), ('plaster', 3), ('timber', 3)
    gait = dict(stride=4, lift=3, bob=1, hop=1, sway=0, lean=1, swing=3)
    fps = {'walk': 10}
    blow, reach = 'slash', 12
    heads = {FRONT: rows('''...LLIi...
                            .LLIIiiij.
                            LLIIIiiijj
                            LIIIIiiijj
                            Ikkkkkkkkj
                            IkwkkkkwkJ
                            IiiiiijjJJ
                            gikkkkkkJg
                            .ikxRRxkJ.
                            .iikkkkJJ.
                            ..jjjJJJ..'''),
             SIDE: rows('''...LLIi....
                           .LLIIiiij..
                           LLIIIiiijj.
                           LIIIIiiijjJ
                           IIIIkkkkkkk
                           IIIikkkkwkk
                           Iiigiijjjj.
                           .iigikkkkk.
                           .iiiikxRRk.
                           ..jjiiikkk.
                           ...jjjJJJ..'''),
             BACK: rows('''...LLIi...
                           .LLIIiiij.
                           LLIIIiiijj
                           LIIIIiiijj
                           LIIIIiiijj
                           IIIiiiijjJ
                           Iiiiiijjjj
                           giiiiijjJg
                           .iiiijjjJ.
                           .iijjjjJJ.
                           ..jjjJJJ..''')}
    faces = {FRONT: {'shut': [(2, 5, 'k'), (7, 5, 'k')], 'ouch': [(2, 5, 'k'), (7, 5, 'k'), (2, 7, 'kkkkkk/kkkkkk')],
                     'roar': [(2, 6, 'kkkkkk/kxxxxk/kxRRxk/kkkkkk/.iijj.')]},
             SIDE: {'shut': [(8, 5, 'k')], 'ouch': [(8, 5, 'k')], 'roar': [(5, 6, 'kkkkk./kxxxxk/kxRRRk/kkkkkk/.jjjj.')]}}
    torso = {FRONT: '''.MMrNMrMm.
                       NMMrNMrMMm
                       NMMrNMrMMm
                       NMMrMMrMMm
                       NMMrMMrMMm
                       NvvrMMrvVm
                       NWvrMmrvVm
                       NvVrMmrVVm
                       MMMr..rmmm
                       rrr....xxx''',
             SIDE: '''.NMMMr..
                      NMMMMrN.
                      NMMMMMrN
                      NMMMMMrM
                      NMMMMMrM
                      NMvvvMrm
                      NMWvVMrm
                      MMvVVmrm
                      MMMMmmr.
                      rrrrxx..''',
             BACK: '''.NMMwwWMm.
                      NMMMwrWMMm
                      NMMMwWWMMm
                      NMMMMMMMMm
                      NMMMrMMMmm
                      NMMMrMMMmm
                      NMMMrMMmmm
                      MMMMrMmmmm
                      MMMrrrmmmm
                      rrrr..xxxx'''}
    drop = 3
    rest_off = {FRONT: (1., .75), SIDE: (1., .45), BACK: (-1., .75)}
    planted = (20, -10, -122)
    lies = '''...........W..................
              ...........WwwwwW...........
              ...........Wwwwww...........
              ...........W..www...........
              ....LLIi...W................
              ..LLIIiijj.d.MMMMMMrrr..dd..
              .LLIIIkkkkjdMMvvrMMMMrddcdc.
              .LIIIikwkkjdMMWvrMMMmrddccb.
              .IIiiikkkkJ3MMMMrMMmmxcc....
              .Iiigiiijj.MMMMMrMmmmxccddc.
              ..jjjjjJJ.N33.mmmmmmxx..cccb'''

    def held(self, x, y, turn, p):
        sword(self, x, y, turn, 11)

    def second(self, x, y, turn, p):
        """A shield; from the side one sees its edge."""
        if not p.free:
            x, y, wide = x + {FRONT: 1, SIDE: 1.5, BACK: -1}[self.f], y - 1.5, 2.4 if self.f == SIDE else 4.6
            self.ball(x, y, wide, 4.6, 'stone', (4, 3, 2))
            self.ball(x, y, wide - 1.2, 3.4, 'timber', (4, 3, 2), ring=0)
            self.ball(x, y, 1.3, 1.3, 'stone', (5, 4, 3), ring=-1)

    def mid(self, f, p):
        if f != BACK:
            self.paste(['www\n.wr', 'wwW\nwr.'][p.i % 2], self.top[0] - (4 if f == SIDE else -5), self.top[1])


class Bowman(Foe):
    """Shouts the orders from behind a barrel."""
    skin = 'skin'
    leg, chest, neck = 6, 8, 1
    stance, wide = 2, 4
    trousers, sleeve, fore, fist = ('timber', 2), ('stone', 3), ('stone', 2), ('timber', 4)
    gait = dict(stride=4, lift=3, bob=1, sway=0, lean=1, swing=1.5)
    fps = {'walk': 10}
    blow, reach = 'aim', 12
    carry = {FRONT: (-1., .6, 0, 2), SIDE: (.2, .85, 0, 2), BACK: (1., .6, 0, 2)}
    heads = {FRONT: rows('''...IIii...
                            .IIIiiijj.
                            IIIiiiijjj
                            IIIiiiijjj
                            Ikkkkkkkkj
                            IkwkkkkwkJ
                            IkkkkkkkkJ
                            giiiijjjJg
                            .iiijijJJ.
                            .iiijijJJ.
                            ..jjjJJJ..'''),
             SIDE: rows('''...IIii....
                           .IIIiiijj..
                           IIIiiiijjj.
                           IIIiiiijjj.
                           IIIikkkkkkk
                           IIIikkkkwkk
                           IIigkkkkkk.
                           Iiigiiijjj.
                           .iiiiijijj.
                           ..iiiijijJ.
                           ...jjjJJJ..'''),
             BACK: rows('''...IIii...
                           .IIIiiijj.
                           IIIiiiijjj
                           IIIiiiijjj
                           IIIiiiijjj
                           IIiiiijjjJ
                           Iiiiiijjjj
                           giiiijjjJg
                           .iiijjjJJ.
                           .iijjjjJJ.
                           ..jjjJJJ..''')}
    faces = {FRONT: {'shut': [(2, 5, 'k'), (7, 5, 'k')], 'ouch': [(2, 5, 'k'), (7, 5, 'k')], 'aim': [(2, 5, 'k')]},
             SIDE: {'shut': [(8, 5, 'k')], 'ouch': [(8, 5, 'k')]}}
    torso = {FRONT: '''.iIicijjJ.
                       iIiidcjjJJ
                       iIiijdcjJJ
                       iiiijjdcJJ
                       iiijjjjdcJ
                       cddcgGccdb
                       .iijjjjJJ.
                       .ijjJJjJJ.
                       .jj....JJ.''',
             SIDE: '''.iIiijj.
                      iIiiijjJ
                      iIiiijjJ
                      iiiijjjJ
                      iiijjjJJ
                      cddccgcb
                      .iijjjJJ
                      .ijjjJJJ
                      .jj..JJ.''',
             BACK: '''.iIiijjjJ.
                      iIiiijjjJJ
                      iIiiijjjJJ
                      iiiijjjjJJ
                      iiijjjjjJJ
                      cddddccccb
                      .iijjjjJJ.
                      .ijjJJjJJ.
                      .jj....JJ.'''}
    drop = 2
    lies = '''..............................
              ....rRRRr.....................
              ...rR..rrr....................
              ....IIIiiix...................
              ..IIIiiiijjj..iiiijjj.........
              ..IIIikkkkkj.iIiiijjjjj...dd..
              ..IIiikwkkkjiIIiidjjjjccJJddc.
              ..IIiiikkkkjiIiidijjjjcgJJJdcc
              ..Iiiiiiijjjiiiidjjjjjccll.dcb
              ...iiiiijjj.ijjdjjjjJJbcJldd..
              ..edddddrrddddde.JJJJ...lldccb
              .ew...................w.......'''

    def quiver(self, x, y, lean):
        self.paste('w.r.M.w\nwrRrMww\nWrrxMWM\n.ddddc.\n.edccb.\n.eddcb.\n..ddcb.\n..ddcb.\n..dcb..', x + lean, y, ring=-1)

    def under(self, f, p):
        if f == FRONT:
            self.quiver(self.top[0] + 4.5, self.top[1] + 4, 0)
        elif f == SIDE:
            self.quiver(self.top[0] - 4, self.top[1] + 5, 0)

    def mid(self, f, p):
        if f == BACK:
            self.quiver(self.top[0] - 1, self.top[1] + 6, 0)

    def head(self, f, p, x, y):
        super().head(f, p, x, y)
        crest = [['.RRRR...', 'RrrrrRR.', 'rx...rrR', '......xr'], ['..RRRR..', '.RrrrrRR', 'Rrx...rr', '......xx']][p.i % 2]
        self.paste([r[::-1] for r in crest] if f == SIDE else crest, x + (2 if f != SIDE else -3), y - 8)

    def bow(self, x, y, turn, pull, arrow):
        """Told along the arrow: u ahead of the grip."""
        a = math.radians(turn)
        s, c = math.sin(a), math.cos(a)
        to = lambda u, v: self.px(x + u * c - v * s, y - u * s - v * c)
        n, part = self.cell, self.new()
        bend = 2 + pull * 1.5
        limbs = [(0, 0), (-.6, 3), (-bend * .7, 6), (-bend - .6, 8)]
        string = [to(-bend - .6, 8), to(-bend - .6 - pull * 5, 0), to(-bend - .6, -8)]
        part.fill(stroke(n, string, 1), 'plaster', 5)
        for side in (1, -1):
            m = stroke(n, [to(u, v * side) for u, v in limbs], 2)
            part.fill(m, 'timber', lit(m, 4, 1, 2))
        part.fill(stroke(n, [to(0, 1.4), to(0, -1.4)], 2), 'red', 2)
        if arrow:
            tail = -bend - .6 - pull * 5
            part.fill(stroke(n, [to(tail, 0), to(tail + 11, 0)], 1), 'timber', 5)
            part.fill(stroke(n, [to(tail + 10, 0), to(tail + 12, 0)], 2), 'stone', 5)
            part.fill(stroke(n, [to(tail, 0), to(tail + 1.5, 0)], 2), 'red', 3)
        self.lay(part, -2)

    def held(self, x, y, turn, p):
        """The bow is in the other hand when he shoots; here it is only carried."""
        if p.anim in ('windup', 'attack'):
            return
        self.bow(x, y, {FRONT: 200, SIDE: -72, BACK: -20}[self.f] if not p.free else 60, 0, False)

    def strike(self, f, p, k):
        """The left arm holds the bow out, the right draws the string to the cheek."""
        super().strike(f, p, k)
        aim, at = {FRONT: (-90, (0, .95)), SIDE: (0, (1.4, 0)), BACK: (90, (0, -1.75))}[f]
        p.offturn = aim + (0 if f == FRONT else [-25, 0, 4, 8, -10][k])
        p.off = (at[0], at[1] + ([.25, 0, 0, 0, .1][k]))
        pull = [0, 1, 0, 0, 0][k]
        a = math.radians(p.offturn)
        A = 2 * self.arm
        back = 2.6 + pull * 6.5
        p.bow = (pull, k < 2)
        p.hand = (p.off[0] - back * math.cos(a) / A, p.off[1] + back * math.sin(a) / A) if k < 2 else {FRONT: (-1., -.3), SIDE: (-.6, -.1), BACK: (.9, -.3)}[f]
        p.level = p.offlevel = 0 if f == BACK else 2

    def second(self, x, y, turn, p):
        if p.anim in ('windup', 'attack'):
            self.bow(x, y, p.offturn, *p.bow)

    def flourish(self, f, p):
        if p.anim == 'attack' and p.i < 2:
            a = math.radians(p.offturn)
            for v in (-2, 0, 2):
                u0, u1 = (4, 9 - abs(v)) if p.i == 0 else (8, 12 - abs(v))
                q = [self.px(self.off[0] + u * math.cos(a) - v * math.sin(a), self.off[1] - u * math.sin(a) - v * math.cos(a)) for u in (u0, u1)]
                m = stroke(self.cell, q, 1)
                self.cel.c = np.where(m & ~self.cel.a, C('plaster', 5 if p.i == 0 else 3), self.cel.c)


class Cutthroat(Foe):
    """Two eyes in a hood. Everything else he has was yours."""
    leg, chest, neck = 5, 8, 2
    stance, wide = 2, 3.5
    trousers, sleeve, fore, fist = ('stone', 0), ('stone', 1), ('stone', 1), ('timber', 3)
    gait = dict(stride=4, lift=1, bob=0, sway=0, lean=3, swing=3)
    fps = {'walk': 13, 'idle': 4}
    blow, reach = 'twin', 10
    carry = {FRONT: (-1., .6, 250), SIDE: (-.3, .7, 200), BACK: (1., .6, -70)}
    heads = {FRONT: rows('''....RR....
                            ..PRRrrr..
                            .RRRrrrrx.
                            RRrkkkkrxx
                            RrkkkkkkxX
                            RkwwkkwwkX
                            RkwkkkkwkX
                            RrkkkkkkxX
                            .rrkRkrxX.
                            .xrrrrxXX.
                            ..xxxXXX..'''),
             SIDE: rows('''..RR.......
                           ..PRRrrr...
                           .RRRrrrrr..
                           RRRrrrkkkk.
                           RRrrrkkkkkk
                           Rrrrrkkwwkk
                           rrrrrkkwkkk
                           rrrrrxkkkkk
                           .xrrrxkkkk.
                           .xxxxxXkk..
                           ..xxXXXX...'''),
             BACK: rows('''....RR....
                           ..PRRrrr..
                           .RRRrrrrx.
                           RRRrrrrrxx
                           RRrrrrrrxX
                           RRrrxrrrxX
                           Rrrrxrrxxx
                           Rrrrxrrxxx
                           .rrrxrxxX.
                           .xrrrxxXX.
                           ..xxxXXX..''')}
    faces = {FRONT: {'shut': [(2, 5, 'kk/ww'), (6, 5, 'kk/ww')], 'ouch': [(2, 5, 'kk/ww'), (6, 5, 'kk/ww')],
                     'roar': [(2, 5, 'wkkkkw/wwkkww'), (3, 8, 'kRRk')]},
             SIDE: {'shut': [(7, 5, 'kk/ww')], 'ouch': [(7, 5, 'kk/ww')], 'roar': [(7, 5, 'wkk/ww')]}}
    torso = {FRONT: '''.JJJJJJl.
                       jJJJJJJll
                       jJJdJJlll
                       jJJJdJlll
                       jJJJJdlll
                       cddgGgdcb
                       jJJddJlll
                       .JJJ.lll.
                       .JJ...ll.''',
             SIDE: '''.jJJJl..
                      jJJJJll.
                      jJJJJlll
                      jJJJJlll
                      jJJJJlll
                      cddccggb
                      jJJJJlll
                      .JJJ.ll.
                      .JJ..ll.''',
             BACK: '''.rrrrrrx.
                      RrrrrrrxX
                      RrrrxrrxX
                      RrrrxrrxX
                      RrrrxrxxX
                      rrrrxrxxX
                      rrrrxxxXX
                      rrrxxxXXX
                      .rx.xX.X.'''}
    drop = 2
    key = {'w': (C('plaster', 5), C('plaster', 4))}  # at night there is nothing of him but the eyes
    planted = (20, -6, -122)
    lies = '''.............................
              ......PRRr..................
              ....RRRrrrrr......edd........
              ...RRrkkkkrrxxJJJlkddJJ.ll...
              ..RRrkwkkwkrrxJJJJcJJJJlllll.
              .RRrrkkwwkkrxxJJJJgJJJJllllll
              .RrrrkkkkkkrxXJJJlcllll..ll.g
              rrrrxxkkkkxxXXjjJ.b.......g..
              rrxxxxxxxxXXXXdd.IIIL...g..gG'''

    def held(self, x, y, turn, p):
        sword(self, x, y, turn, 8)

    def second(self, x, y, turn, p):
        sword(self, x, y, turn, 8)

    def ease(self, f, anim, i):
        p = super().ease(f, anim, i)
        p.hip = (0, 1)
        p.offturn = {FRONT: -70, SIDE: 215, BACK: 250}[f]
        return p

    def under(self, f, p):
        s = p.i % 2
        if f == SIDE:
            art = [['.....rrr', '...rrrrx', '.rrrrrxx', 'rrrrrxx.', 'rrxxxxX.', '.xxxXXX.', '..xX....'],
                   ['.....rrr', '....rrrx', '..rrrrxx', '.rrrrxx.', 'rrrxxxX.', 'rxxxXXX.', 'xx.XX...']][s]
            self.paste(art, self.top[0] - 4 - (p.anim == 'walk'), self.top[1] + 8)
        elif f == FRONT:
            self.paste(['xxxxxxxxxx', 'xxxxxxxxxX', 'xxxxxxxxXX', 'xxxxxxxxXX', 'xxxxxxxXXX', 'xx.xxxX.XX'], self.top[0] + (.5 if s else 0), self.top[1] + 9)

    def walk(self, f, p, i):
        super().walk(f, p, i)
        p.hip = (p.hip[0], 1 + p.hip[1])


class Hollow(Foe):
    """Still on duty. Nobody told him it was over."""
    cell, ground = 64, 54
    skin = 'wraith'
    leg, chest, neck = 7, 8, 1
    stance, wide = 2, 4
    trousers, sleeve, fore, fist = ('wraith', 1), ('water', 4), ('wraith', 3), ('wraith', 4)
    key = {'A': C('water', 4), 'B': C('water', 3), 'E': C('water', 2), '4': (C('wraith', 4), C('wraith', 3)), '@': (C('wraith', 4), C('wraith', 4))}
    gait = dict(stride=0, lift=0, bob=0, sway=1, lean=2, swing=0)
    fps = {'walk': 7, 'idle': 3}
    blow, both, reach = 'overhead', -6, 14
    hover = 2
    trail = (C('wraith', 4), C('wraith', 2))
    carry = {FRONT: (-1.15, .35, 90, 2), SIDE: (1.15, .4, 88, 2), BACK: (1.15, .35, 90, 2)}
    heads = {FRONT: rows('''....4433....
                            ..44433322..
                            .4443333222.
                            .4433332222.
                            444333332222
                            211111111110
                            ..32222221..
                            ..3k3333k2..
                            ..3k3443k2..
                            ..33344322..
                            ...31111....
                            ...233322...'''),
             SIDE: rows('''....4433....
                           ..44433322..
                           .4443333222.
                           .4433332222.
                           444333332222
                           211111111110
                           ..222223322.
                           ..223333k3..
                           ..233333k34.
                           ..22333333..
                           ...2333111..
                           ....22332...'''),
             BACK: rows('''....4433....
                           ..44433322..
                           .4443333222.
                           .4433332222.
                           444333332222
                           211111111110
                           ..22222221..
                           ..22222211..
                           ..32222211..
                           ..32222211..
                           ...222211...
                           ...222211...''')}
    faces = {FRONT: {'shut': [(3, 7, '3/1'), (8, 7, '3/1')], 'roar': [(3, 7, '@/@'), (8, 7, '@/@'), (4, 10, 'kkkk/kkkk')], 'ouch': [(3, 7, '3/1'), (8, 7, '3/1'), (4, 10, 'kkkk')]},
             SIDE: {'shut': [(8, 7, '3/1')], 'roar': [(8, 7, '@/@'), (7, 10, 'kkk/kk.')], 'ouch': [(8, 7, '3/1')]}}
    torso = {FRONT: '''.AABBBBEE.
                       3AABBBBE21
                       33AABBE221
                       3333322221
                       3333322211
                       ccddLIccbb
                       .33322211.
                       .33322211.''',
             SIDE: '''.AABBBE.
                      33ABBBE1
                      333ABE21
                      33333221
                      33332221
                      ccddccLb
                      .3332211
                      .3332211''',
             BACK: '''.AABBBBEE.
                      3AABBBBE21
                      3333332221
                      3333322221
                      3333322211
                      ccddddccbb
                      .33322211.
                      .33322211.'''}
    wisps = '''.33322211.
               .33322211.
               .33222211.
               ..322211..
               ..32.211..
               ..3...21..
               ......1...'''
    lies = '''.....d......................
              .....d.....4433.............
              ....IL...4443332............
              ....d...444333322...........
              ....d..44433333222..........
              ....d.21111111111110........
              ...d...e.cc...AABB..........
              ...d..eddccb.AABBBE..2......
              ..d..edIIccb333BBE2..3.22...
              ..d...dddcb..3322..222..1.1.'''

    def held(self, x, y, turn, p):
        tail = -13 if p.anim in ('idle', 'walk') else -3 if self.f == FRONT else -7  # it does not cross his face
        self.tool(x, y, turn, [('line', tail, 11, 0, 1, 'timber', 3), ('poly', [(11, -1.6), (13, -1.6), (17, 0), (13, 1.6), (11, 1.6)], 'wraith', 4)])

    def legs(self, f, p, hip):
        """No feet: he ends in shreds of mist, and they trail."""
        turn = p.i / COLUMNS[p.anim] * 2 * math.pi
        for j, row in enumerate(rows(self.wisps)):
            wave = math.sin(turn - j * .9) * j * .28
            drag = j * j * .13 * (f == SIDE and p.anim == 'walk')
            self.paste([row if f != SIDE else row[1:9]], hip[0] + wave - drag, hip[1] + j, ring=0)

    def pose(self, f, anim, i):
        """He floats: nothing in him touches the ground, or hurries."""
        p = super().pose(f, anim, i)
        if anim in ('idle', 'walk'):
            p.hip = (p.hip[0], [0, -1, -1, 0][i] if anim == 'idle' else [0, 0, -1, -2, -2, -1][i])
        return p

    def under(self, f, p):
        if f == FRONT:
            self.guard(self.top[0] + 5, self.top[1] + 5)

    def mid(self, f, p):
        if f == BACK:
            self.guard(self.top[0], self.top[1] + 4)
        elif f == SIDE:
            self.guard(self.top[0] - 3, self.top[1] + 4, 2.6)

    def guard(self, x, y, rx=4.6):
        self.ball(x, y, rx, 4.6, 'timber', (4, 3, 2))
        self.ball(x, y, rx * .3, 1.4, 'wraith', (4, 3, 2), ring=-1)


class Imp(Foe):
    """Cocks a snook, then throws the fire. It finds both very funny."""
    skin = 'red'
    leg, chest, neck = 4, 5, 1
    stance, wide, arm = 1.5, 3, 2.7
    trousers = sleeve = fore = fist = ('red', 3)
    gait = dict(stride=1, lift=0, bob=0, sway=0, lean=2, swing=1)
    fps = {'walk': 11, 'idle': 7}
    blow, reach = 'overhead', 7
    key = {'n': C('red', 1), 'N': C('red', 0)}
    carry = {FRONT: (-.9, .3, 0, 2), SIDE: (.3, .4, 0, 2), BACK: (.9, .3, 0, 2)}
    hover = 5
    trail, burns = (C('flame', 3), C('flame', 1)), True
    tweak = {(FRONT, 1): dict(hand=(-1.5, -1.05), turn=115), (BACK, 1): dict(hand=(1.5, -1.05), turn=65)}
    hair = [rows('''....-.....
                    .-..--..-.
                    .--.-*-.--
                    .-*--*--*-
                    -*+*-+*+*-
                    .-*+*+*+-.'''), rows('''.....-....
                    -...--.-..
                    --.-*-.--.
                    -*--*--*-.
                    -*+*+-*+*-
                    .-+*+*+*-.''')]
    heads = {FRONT: rows('''w............w
                            wW..444333..Wv
                            .WW44433332Wv.
                            ..W443333322..
                            5..4kk33kk3..3
                            .4443wk3kw3332
                            ..4433443322..
                            ...33P44P32...
                            ...kwwwwwwk...
                            ....kwwwwk....
                            ....332222....'''),
             SIDE: rows('''...w..........
                           ...wW.........
                           ..44WW33......
                           .4443Ww332....
                           4..4333kk3....
                           .444333wwk4...
                           ..44333333k433
                           ...433333343P4
                           ...43kwwwwk34.
                           ....33kwwk....
                           ....33222.....'''),
             BACK: rows('''w............w
                           wW..444333..Wv
                           .WW44433332Wv.
                           ..W443333322..
                           5..433333322.3
                           .4443333332232
                           ..4433333222..
                           ...333333222..
                           ...333332222..
                           ....3332222...
                           ....332222....''')}
    faces = {FRONT: {'shut': [(4, 4, '33/kk'), (8, 4, '33/kk')], 'ouch': [(3, 4, '3k3/33k/3k3'), (8, 4, '3k3/k33/3k3')],
                     'roar': [(3, 8, 'kwwwwwwk/kkrrrrkk/.kkkkkk.')]},
             SIDE: {'shut': [(7, 4, '333/kkk')], 'ouch': [(7, 4, '33k/3k3/33k')], 'roar': [(5, 8, 'kwwwwk/.krrk./.kkkk.')]}}
    torso = {FRONT: '''.433332.
                       43333322
                       43333322
                       jjJJJJll
                       .jJJlll.''',
             SIDE: '''.4333.
                      433332
                      433332
                      jJJJll
                      .JJll.''',
             BACK: '''.433332.
                      43333322
                      43333322
                      jjJJJJll
                      .jJJlll.'''}
    wings = {'up': '''n.......
                      nn......
                      nnn..n..
                      NnnnnNn.
                      .NnnnNnn
                      ..NnnnNn
                      ...N.nnn''',
             'down': '''.....nnn
                        ...nnnNn
                        .nnnnNnn
                        nnnnnNn.
                        nNnnNnn.
                        nN.Nn...
                        N..N....'''}
    lies = '''.................M..
              ..w......+......MN..
              .wW..g..+*g..MNNM...
              ..Wvg*+**ggy.vWMM...
              .jyJyygggyyqJjwW....
              jJjJlJqyqyJlJJlw....
              lllllllllllllllll...'''

    def held(self, x, y, turn, p):
        size = {('windup', 0): 2.4, ('windup', 1): 4.8, ('attack', 0): 3.4}.get((p.anim, p.i), 0)
        if not size:
            return
        a = math.radians(turn)
        cx, cy = self.px(x + (size + 1.2) * math.cos(a), y - (size + 1.2) * math.sin(a))
        n = self.cell
        yy, xx = np.mgrid[0:n, 0:n]
        part = self.new()
        ang = np.arctan2(yy - cy, xx - cx)
        d = np.hypot(xx - cx, yy - cy)
        licks = size + 1.2 * np.maximum(0, -np.sin(ang)) * (1 + np.cos(ang * 5 + p.i * 2))
        for m, tone in ((d < licks, 1), (d < size * .8, 2), (d < size * .5, 4)):
            part.fill(m, 'flame', tone)
            part.glow = np.where(m, C('flame', min(4, tone + 1)), part.glow)
        self.lay(part)

    def pose(self, f, anim, i):
        p = super().pose(f, anim, i)
        lift = self.hover
        if anim in ('idle', 'walk'):
            lift += [0, 1, 1, 0, -1, -1][i] if anim == 'walk' else [0, 1, 0, -1][i]
        if anim == 'windup':
            lift += 2 + i
        elif anim == 'attack':
            lift -= i + 1
        elif anim == 'death':
            lift = 3 - 3 * i
        p.hip = (p.hip[0], -lift)
        p.feet = ((-.5, -lift + 1), (.5, -lift + 2)) if f != SIDE else ((-2.5, -lift + 1), (-1.5, -lift + 2))
        if anim == 'idle' and f != BACK:  # thumb to the nose
            p.off = (.75, -.35) if f == FRONT else (1.25, -.35)
            p.offlevel = 2
        p.up = {'idle': i % 2 == 0, 'walk': i % 3 == 0 or i % 3 == 2, 'windup': True, 'attack': i == 2}.get(anim, True)
        return p

    def head(self, f, p, x, y):
        super().head(f, p, x + (f == SIDE), y)
        self.paste(self.hair[p.i % 2], x - (1 if f == SIDE else 0), y - 9, ring=0)

    def under(self, f, p):
        x, y = self.top
        art = rows(self.wings['up' if p.up else 'down'])
        dy = 2 if p.up else 7
        if f == SIDE:
            self.paste(art, x - 5, y + dy)
        else:
            self.paste(art, x - 7, y + dy)
            self.paste(art, x + 7, y + dy, flip=True)
        if f != BACK:
            self.sting(f, p)

    def sting(self, f, p):
        x, y = self.top
        s = p.i % 2
        art = '''.r...
                 rrr..
                 .r...
                 .r..r
                 ..rrr''' if s else '''r....
                 rr...
                 rr..r
                 .rrrr
                 .....'''
        self.paste(art, x - (6 if f == SIDE else 6), y + 9)

    def mid(self, f, p):
        if f == BACK:
            self.sting(f, p)

    def foot(self, f, x, y, near):
        self.paste('32\n21' if near else '22\n11', x, y)

    def fallen(self, i):
        """A last flare, then ashes, and his horns."""
        self.cel = self.new()
        if i == 2:
            self.paste('''.....-.....
                          ....--.....
                          ....-*-..-.
                          .-..-*-....
                          ...-**--...
                          .---*+*--..
                          .-**++*-.-.
                          --*+++**-..
                          -**++++*--.
                          -*+++++**-.
                          .-*++++*-..''', -1, -4)
        self.paste(self.lies, 0, 0)
        self.cel.outline()
        return self.cel


class Demon(Foe):
    """A hearth on legs, snow on his back. He only came in to warm his hands."""
    cell, ground = 64, 54
    skin = 'red'
    leg, chest, neck = 4, 14, 9
    stance, wide, arm, low = 4, 8, 5, 6
    legw, armw = 4, 4
    trousers, sleeve, fore, fist = ('red', 2), ('red', 2), ('red', 3), ('red', 3)
    gait = dict(stride=3, lift=2, bob=1, sway=1, lean=2, swing=2)
    fps = {'walk': 6, 'idle': 4}
    blow, reach = 'overhead', 5
    carry = {FRONT: (-.95, 1.2, 0, 2), SIDE: (.5, 1.1, 0, 2), BACK: (.95, 1.2, 0, 0)}
    rest_off = {FRONT: (.95, 1.2), SIDE: (.8, 1.), BACK: (-.95, 1.2)}
    neckx, near = 6, 0
    key = {letter: (C('flame', t), C('flame', min(4, t + 1))) for t, letter in enumerate('qygGY')}  # his fire shines, wherever one sees it
    trail, burns = (C('flame', 3), C('flame', 1)), True
    heads = {FRONT: rows('''.w..........v.
                            wW..........Wv
                            wWv.443333.vWv
                            .WWv4433332WW.
                            ..4444333322..
                            4.4kk3333kk.2.
                            .4k33k33k33k2.
                            ..3PP3443PP2..
                            ..3kkkkkkkk2..
                            ..3kwYYYYwk2..
                            ...3kGYYGk2...
                            ....22GG22....'''),
             SIDE: rows('''..w.........
                           ..wW........
                           ..vWW33.....
                           ..4vWW332...
                           .444333332..
                           4.4333kk33..
                           .4433k33k3..
                           ..433333344.
                           ..33PP33344.
                           ..23kkkkkk..
                           ...2kwYYYk..
                           ...22kGYk...
                           ....2222....'''),
             BACK: rows('''.w..........v.
                           wW..........Wv
                           wWv........vWv
                           .WWv.NNNN.vWW.
                           ..WWNNNNNNWW..''')}
    faces = {FRONT: {'shut': [(3, 5, '3333333'), (3, 6, 'kk3333kk')], 'roar': [(3, 5, 'kk3333kk/3wk33kw3'), (2, 8, 'kkkkkkkkkk/kwYYYYYYwk/kYYYYYYYYk/.kGYYYYGk.')],
                     'ouch': [(2, 5, '4k3333k3/43k33k33/4k3333k3')]},
             SIDE: {'shut': [(5, 5, '3333/kkk3')], 'roar': [(5, 5, 'kkk3/3wk3'), (3, 9, '3kkkkkkk/kwYYYYYk/3kYYYYk./.kkGGkk.')], 'ouch': [(5, 5, '3k33/k333/3k33')]}}
    torso = {FRONT: '''......NNNNNNNN......
                       ....NNNNNNNNNNMM....
                       ...NNNMNNNNMNNNMMJ..
                       ..NNMjjMNNMjjMNMJJl.
                       ..NMjjjjMMjjJJMJJJl.
                       .jjjjjjjjjJJJJJJJlll
                       .jj-jjjjjjJJJJJ-Jlll
                       jjj--jjjjjJJJJ--Jlll
                       jjJJ-jjJJJJJJJ-JJlll
                       jjJJJJJ*++++*JJJJlll
                       .jJJJ-*+YYYY+*-JJll.
                       .jJJ--g+YYYY+g--Jll.
                       ..JJJ-y*++++*y-JJl..
                       ..JJJJJyg**gyJJJll..
                       ...JJJJJJJJJJllll...
                       ....lJJJJJlllll.....''',
             SIDE: '''...NNNNNNNN.......
                      ..NNNNNNNNNMJ.....
                      .NNMNNNMNNMJJJ....
                      .NMjjMNjjMJJJJJ...
                      jjjjjjjjjJJJJJJ...
                      jjj-jjjjJJJJJJl...
                      jj--jjjJJJJ-JJl...
                      jjJ-jJJJJJ--JJl+..
                      jJJJJJJJJJ-JJl*Y+.
                      jJJJ-JJJJJJJl*YY+.
                      JJJ--JJJJJJJl*YY+.
                      JJJJ-JJJJJJJl-*+*.
                      .JJJJJJJJJJlll-*-.
                      .JJJJJJJJJllllll..
                      ..JJJJJJlllllll...
                      ...lllllllll......''',
             BACK: '''......NNNNNNNN......
                      ....NNNNNNNNNNMM....
                      ...NNNNNNNMNNNNMMJ..
                      ..NNNMNNNNNNNMNNMJl.
                      ..NNjjMNNNMjjMNMJJl.
                      .jNMjjjMNMjjJJMJJlll
                      .jjjjjjjMjjJJJJJJlll
                      jjjj-jjjjjJJJJJ-Jlll
                      jjj--jjjJJJJJJ--Jlll
                      jjJJ-jJJJJ-JJJJ-Jlll
                      .jJJJJJJJ--JJJJJJll.
                      .jJJJ-JJJJ-JJJJJlll.
                      ..JJ--JJJJJJJJ-Jll..
                      ..JJJJJJJJJJJ--ll...
                      ...JJJJJJJJJJllll...
                      ....lJJJJJlllll.....'''}
    lies = '''..............................
              ...........NNNNNNN............
              .........NNNNNNNNNNM..........
              ........NNNMNNNNMNNMMJ........
              .......NNMjjMNNMjjMJJJJ.......
              ..w...jjMjjjjMMjjjJJJJJJ......
              ..wW.jjjjj-jjjjjJJJJ-JJJl.....
              ...WWjjjj--jjjJJJJJ--JJJll.22.
              ..3444jjJJ-JJJJJJJJJ-JJlll322.
              .33k33kJJJJJJ-*JJJJJJJllll3322
              .3PP44PP3JJ-**g-JJJJJlllll4343
              ..33kkk3343J--JJJJJlllll......'''

    def foot(self, f, x, y, near):
        if f == SIDE:
            self.paste('.jJJl..\n3332322', x + 1, y, by=-(not near))
        else:
            self.paste('jJJJl\n34343', x, y)

    def fistat(self, x, y, right):
        far = self.f == SIDE and not right
        if self.p.anim == 'windup' or self.p.anim == 'attack' and self.p.i < 2:  # white hot
            cx, cy = self.px(x, y)
            self.ball(x, y, 3.8, 3.5, 'flame', (4, 2, 1))
            for r, tone in ((3.8, 2), (3, 3), (1.8, 4)):
                self.cel.glow = np.where(ellipse(self.cell, self.cell, cx - (3.8 - r) * .5, cy - (3.8 - r) * .5, r, r), C('flame', tone), self.cel.glow)
        else:
            self.ball(x, y, 3.2, 3, 'red', (3, 2, 1) if far else (4, 3, 2))

    def arms(self, a, j, b, right):
        super().arms(a, j, b, right)
        far = self.f == SIDE and not right
        self.limb([(j[0] + (b[0] - j[0]) * .55, j[1] + (b[1] - j[1]) * .55)] * 2, 5, ('stone', 1 + (not far)), 0)
        self.ball(a[0], a[1] - 1, 3.4, 3, 'stone', (3, 2, 1) if not far else (2, 1, 0))
        if not far:
            self.paste('.NN.\nNNNM', a[0] - .5, a[1] - 2, ring=0)

    def head(self, f, p, x, y):
        super().head(f, p, x, y - 10 * (f == BACK))

    def idle(self, f, p, i):
        """He holds his hands to his own fire and rubs them."""
        super().idle(f, p, i)
        rub = [0, .1, 0, -.1][i]
        if f == FRONT:
            p.hand, p.off = (-.78 + rub, 1.1 + rub), (.78 + rub, 1.1 - rub)
        elif f == SIDE:
            p.hand, p.off = (1.25, 1. + rub), (1.4, .9 - rub)

    def strike(self, f, p, k):
        """Both fists together."""
        super().strike(f, p, k)
        s = 1 if f != BACK else -1
        p.hand = (p.hand[0], p.hand[1] + (.25 if k > 1 else .1))
        p.off = (p.hand[0] + (.7 * s if f != SIDE else .2), p.hand[1])
        p.offlevel = p.level if f != SIDE else 0


# ---- the troll, in clay --------------------------------------------------------------------------------------------
OLD = 'oldhide'
def mix3(a, b, k):
    return np.asarray(a, float) * (1 - k) + np.asarray(b, float) * k


def cracked(clay, cel, m, v):
    """Bark: long cracks down the hide, broken where a scale of it holds."""
    crack = np.mod(clay.lx + np.sin(clay.ly * .55 + clay.lx * .2) * 1.3 + 60, 4.2)
    cel.shade(m & (crack < 1) & (v < .85) & (grit(clay.lx / 4.2 + 30, clay.ly / 5 + 30) > .3), -1)


def mossed(low, seed):
    """Moss where the rain rests: on all that looks up more than `low`, hanging over its edge in tufts."""
    def over(clay, cel, m, v):
        cracked(clay, cel, m, v)
        patch = noise(clay.h, clay.w, 5, seed)
        wet = m & (clay.n[..., 1] > low + .5 * np.maximum(0, .45 - patch))
        hang = noise(clay.h, clay.w, 1.7, seed + 1, sy=60)
        for k in range(4):
            wet |= m & np.roll(wet, 1, 0) & (hang > .34 + .12 * k)
        lip = wet & ~np.roll(wet, -1, 0)
        cel.fill(wet, 'moss', 1 + (v > .1) + (v > .5) + (v > .84) - lip)
    return over


HIDE = Skin(OLD, 1, (-.3, .08, .5, .9), rag=(.7, 5), over=cracked, group='hide')
FACE = HIDE.like(rag=None, over=None, group='face')
KNUCKLE = HIDE.like(rag=None, over=None, group=None, base=2)
ROOTS = Skin('blackstraw', 0, (-.05, .4, .85))
LOG = Skin('blackstraw', 1, (-.45, .12, .62, .95), rag=(.6, 5), over=cracked, group='log')
SPLIT = Skin('blackstraw', 3, (.1, .6), group='split')
FROND = Skin('leaf', 2, (-.1, .35, .8), group=None, line=1)
TUFT = HIDE.like(rag=(2.6, 3.6), over=mossed(.55, 40))

TROLL_KEY = {'k': INK, '1': C(OLD, 0), '2': C(OLD, 1), '3': C(OLD, 2), '4': C(OLD, 3), '5': C(OLD, 4), '6': C(OLD, 5),
             'w': C('ivory', 2), 'v': C('ivory', 1), 'e': (C('flame', 2), C('flame', 2))}
TROLL_FACE = {
    FRONT: rows('''....2333322....
                   ..23444444332..
                   .2345555554432.
                   245555535555443
                   344555535554433
                   211345535543112
                   321kek151kek123
                   233211252112332
                   .3443245423332.
                   .2442455532332.
                   .2332456642322.
                   .w22156654122v.
                   .w11156654111v.
                   .v231455431221.
                   ..23413431321..
                   ..12331113321..
                   ....2332221....'''),
    SIDE: rows('''....2333.......
                  ..23444443.....
                  .234445555.....
                  .2344455555....
                  .2334445555....
                  .2334431kk1....
                  .22333421ek5...
                  .223333421455..
                  .2223333324555.
                  .12223333214556
                  .12223333w14556
                  ..11223kkv23455
                  ..122223kkk1244
                  ...1233333k.12.
                  ....1222221....''')}
TROLL_FACES = {
    FRONT: {'shut': {6: '321kkk151kkk123'}, 'wide': {11: '.wkk156554kkkv.', 12: '.wkkk14554kkkv.', 13: '.vkkk14543kkk1.', 14: '..2kkk343kkk1..', 15: '..1kkkkkkkkk1..'}},
    SIDE: {'shut': {6: '.22333421kk5...'}, 'wide': {12: '..1222kkkkk1244', 13: '...12kkkkkk.12.', 14: '....1233321....'}}}


def club(clay, at, way, long=22):
    """A young tree torn up whole: he holds it by its broken top, and strikes with its roots, the earth still in them."""
    way = np.array(way, float) / np.linalg.norm(way)
    side = np.cross(way, (0, 1, 0)) if abs(way[1]) < .9 else np.array((0, 0, 1.))
    side = side / np.linalg.norm(side)
    over = np.cross(side, way)
    to = lambda u, a=0, b=0: at + way * u + side * a + over * b
    clay.limb([to(-5.4), to(-3.5)], (1.3, 1.9), SPLIT)
    clay.limb([to(-4), to(4, .4, .3), to(long * .6, -.5), to(long - 5)], (2, 2.2, 2.6, 3.6), LOG)
    clay.limb([to(long * .42, 0, 1.5), to(long * .5, 1, 5.5)], (1.3, .7), LOG.like(group='twig'))
    for n, (a, b, u, r) in enumerate(((6.4, 1.5, -1, 1.3), (-5.6, 3.4, 0, 1.3), (1.5, -6.4, -2, 1.2), (-1.5, 6.6, .5, 1.2), (3, 3.5, 3, 1.3), (-2.4, -2.6, 3.4, 1.4))):
        clay.limb([to(long - 6, a * .2, b * .2), to(long - 2.5, a * .62, b * .62), to(long - 1 + u, a, b)], (2, r, .5), LOG.like(group='root%d' % n))


def grip(clay, at, down, k, closed):
    """A hand of three thick fingers, on the ground by its knuckles or round the trunk."""
    clay.ball(Joint(at), (3.5, 3.2, 3.7), HIDE.like(group='hand%d' % k, over=None, rag=None))
    for t in (-1, 0, 1):
        root = at + down * 1.4 + np.array((1.6, 0, t * 2.4))
        clay.limb([root, root + down * 1.8 + np.array((.8 - closed, 0, 0))], (1.6, 1.3), KNUCKLE)


def troll(clay, f, hip=(0, 0, 0), lean=.72, roll=0, twist=0, feet=((0, 0), (0, 0)), hands=((-7, 9, 15.5), (10, 4, -15)), way=(-.8, -.2, .42), nod=0, look=0, face='',
          fall=0, puff=0, lost=None, chips=()):
    """`feet`: how far ahead and how high each is, the right one first; `hands`: where they are; `way`: where the trunk points;
    `fall`: down he goes, on his face; `lost`: the trunk has left him: (at, way)."""
    hips = Joint((hip[0] - 9, 11.5 + hip[1], hip[2]), Joint().to(0, 0, 0, roll=roll * .5, pitch=-fall).r)
    spine = hips.to(-1, 1, 0, pitch=-lean, yaw=twist, roll=roll)
    clay.ball(hips.to(-.5, .5, 0), (6.6, 6, 8), HIDE)
    clay.ball(hips.to(-3, -.5, 0), (4.6, 6.4, 8), TUFT)
    clay.ball(hips.to(2.6, -1, 0), (4.4, 5.4, 6.4), TUFT)
    clay.ball(spine.to(.5, 8, 0), (7.4 + puff * .5, 8.5, 9.6 + puff), HIDE)
    chest = spine.to(.5, 14.5, 0)
    clay.ball(chest, (8 + puff, 8, 11.6 + puff), HIDE)
    clay.ball(chest.to(-5, 4.4 + puff * .5, 0), (7.4, 6.4, 9.4), HIDE.like(over=mossed(.32, 5)))
    for k in (1, -1):
        clay.ball(chest.to(-1, 3, 10.4 * k), (6, 5.8, 5.6), HIDE.like(over=mossed(.42, 15 + k)))
    for a, u, s, big in ((-7, 8, 4.5, .8), (-7.5, 7, -5, .55), (-11, 2.4, -2, .6), (-9.6, -3.4, 3.4, .5)):  # ferns down the spine
        base = chest(a, u, s)
        for w in (-1, -.45, .3, 1):  # spread across the picture, whichever way it faces
            tip = base + (np.array((-2 * (1 - abs(w)), 7.5 - 5 * abs(w), 0)) + clay.view[0] * w * 8) * big
            clay.limb([base, mix3(base, tip, .5) + np.array((0, 2.6 * big, 0)), tip], (.7, 1.2, .5), FROND)
    head = chest.to(6, 5, 0, pitch=lean * .85 - nod, yaw=look)  # low, before the chest
    clay.ball(head, (5.6, 6.2, 5.8), FACE)
    if f != BACK:
        art = TROLL_FACE[f]
        art = [TROLL_FACES[f].get(face, {}).get(j, r) for j, r in enumerate(art)]
        clay.face(head(5, 0, 0) if f == FRONT else head(1.5, 0, 3), art, TROLL_KEY, near=4, mid=(7, 8) if f == FRONT else (7, 7))
    for k in (1, -1):
        clay.limb([head(-1, 1.5, 5 * k), head(-2.4, 2.6, 9.4 * k)], (1.9, .6), FACE.like(group='ear%d' % k, base=2))
    for n, (a, s, l) in enumerate(((3, 2, 4), (3, -2.4, 4), (2.5, 4.8, 8), (2.5, -5, 9), (.5, 6.2, 12), (.5, -6.4, 11), (-2, 5.6, 14), (-2, -6, 13), (-4, 2, 7), (-4, -2, 7))):
        sway = np.sin(n * 2.1) * .8
        if f == SIDE and a > 1:
            continue
        clay.limb([head(a - 2, 5.6, s * .4), head(a + .6, 6 - l * .25, s * 1.08), head(a + .2 + sway, 5 - l, s * 1.2 + sway)], (1.7, 1.45, .5), ROOTS.like(group='mane%d' % n))
    for n, k in ((0, 1), (1, -1)):  # legs like stumps
        fwd, up = feet[n]
        ankle = np.array((fwd - 6.5, 4 + up, 6.6 * k), float)
        knee = mix3(hips(0, -1, 5.6 * k), ankle, .5) + np.array((2.6, 0, .8 * k))
        clay.limb([hips(0, -1, 5.4 * k), knee, ankle], (5, 4.7, 3.9), HIDE.like(group='leg%d' % n))
        foot = Joint((fwd - 5, 2.3 + up, 6.8 * k), Joint().to(0, 0, 0, pitch=.07 * up).r)
        clay.ball(foot, (5.4, 2.5, 4.2), HIDE.like(group='foot%d' % n, over=None, rag=None))
        for t in (-1, 0, 1):
            clay.ball(foot.to(4.8 - abs(t) * .5, -.5, t * 2.7), (1.7, 1.6, 1.4), KNUCKLE)
    for n, k in ((0, 1), (1, -1)):  # arms to the ground
        shoulder, hand = chest(.5, 2, 11.2 * k), np.array(hands[n], float) + (hip[0], 0, hip[2])
        elbow = mix3(shoulder, hand, .48) + np.array((-2.4, 0, 2 * k))
        clay.limb([shoulder, elbow], (4.8, 3.8), HIDE.like(group='arm%d' % n))
        clay.limb([elbow, mix3(elbow, hand, .55), hand], (4, 4.8, 3.6), HIDE.like(group='fore%d' % n, over=mossed(.62, 30 + n)))
        down = hand - elbow
        grip(clay, hand, down / max(1, np.linalg.norm(down)), k, bool(n == 0 and lost is None))
    if lost:
        club(clay, np.array(lost[0], float), lost[1])
    else:
        club(clay, np.array(hands[0], float) + (hip[0], 0, hip[2]), way)
    for a, u, s, r in chips:
        clay.ball(Joint((a, u, s)), (r, r, r), Skin('soil', 1, (0, .5)))


class Troll(Foe):
    """So old that moss grows on its back. It was asleep; someone woke it."""
    cell, ground = 80, 66
    wide, armw = 10, 6                    # what a sword hits: he is modelled in clay, not put together from these
    fps = {'walk': 6, 'idle': 3}
    sweep = 6

    def pose(self, f, anim, i):
        rest = ((-6, 9, 15.5), (9, 4, -13))
        drag = (-.93, -.2, .22) if f == SIDE else (-.88, -.14, .34)
        if anim == 'idle':  # a breath, slow as a tide
            b = (0, .7, 1, .4)[i]
            return dict(hip=(0, -.4 * b, (0, .5, .5, 0)[i]), puff=b * .8, lean=.72 - .03 * b, nod=(0, .03, .06, .02)[i], face='shut' if i == 3 else '', hands=rest, way=drag)
        if anim == 'walk':  # a foot falls, and all of it comes down on that foot; the knuckles take their share
            go = i / 6 * 2 * np.pi
            c = np.cos(go)
            up = lambda a: max(0, np.sin(a)) * 4
            return dict(hip=(0, (0, -1.6, .8)[i % 3], (1.4 if i < 3 else -1.4) * (.4, 1.2, 1)[i % 3]), roll=(.07 if i < 3 else -.07), twist=-c * .16, lean=(.7, .8, .74)[i % 3],
                        nod=(0, -.08, 0)[i % 3], feet=((5.5 * c, up(go + np.pi)), (-5.5 * c, up(go))), hands=((-6 - 3 * c, 9, 15.5), (8 + 3 * c, 4 + 3 * max(0, np.sin(go)), -13)), way=drag)
        away = f == BACK
        if anim == 'windup':
            return [dict(hip=(0, -2, 0), lean=.8, hands=((2, 17, 14), (10, 14, -9)), way=(-.6, .75, .3), nod=.05),
                    dict(hip=(2, 2, 0), lean=.1, hands=((-4, 43, 6), (0, 42, -5)), way=(-.75, .62, .1), nod=-.1, face='wide')][i]
        if anim == 'attack':
            if away:
                return [dict(hip=(2, 0, 0), lean=.5, hands=((9, 36, 5), (8, 33, -5)), way=(.55, .8, 0), feet=((-3, 0), (3, 0))),
                        dict(hip=(3, -1, 0), lean=.62, hands=((11, 32, 5), (10, 29, -5)), way=(.8, .6, 0), feet=((-3, 0), (3, 0))),
                        dict(hip=(2, -1, 0), lean=.6, hands=((10, 30, 6), (9, 26, -6)), way=(.8, .6, 0), feet=((-3, 0), (3, 0)))][i]
            near = f == FRONT
            return [dict(hip=(2, -1, 0), lean=.9, hands=((11 - 6 * near, 14, 4 + 7 * near), (9 - 3 * near, 12, -5 + 7 * near)), way=(.95, -.3 + .08 * near, .1 * near), feet=((-4, 0), (3, 0)), face='wide'),
                    dict(hip=(2, -2.5, 0), lean=.98, hands=((11 - 6 * near, 12, 4 + 7 * near), (9 - 3 * near, 10, -5 + 7 * near)), way=(.95, -.28 + .06 * near, .1 * near), feet=((-4, 0), (3, 0)), face='wide',
                         chips=((26, 6, 8, 1.6), (31, 10, -3, 1.4), (22, 9, -9, 1.5))),
                    dict(hip=(1, -2, 0), lean=.9, hands=((11 - 6 * near, 11, 4 + 7 * near), (9 - 3 * near, 10, -5 + 7 * near)), way=(.95, -.24, .1 * near), feet=((-4, 0), (3, 0)))][i]
        if anim == 'hurt':
            return dict(hip=(0, 0, 0), lean=.2, twist=.2, nod=-.25, look=.2, hands=((0, 17, 18), (8, 21, -17)), way=(-.6, .75, .42), face='shut', feet=((-2, 0), (3, 0)))
        return [dict(hip=(0, 1, 0), lean=.16, nod=-.3, hands=((0, 17, 18), (8, 21, -17)), way=(-.6, .75, .42), face='shut', feet=((-2, 0), (3, 1))),
                dict(hip=(2, -5, 0), lean=.8, nod=.1, hands=((7, 4, 15), (10, 4, -14)), way=(-.7, .5, .5), face='shut', feet=((-4, 0), (-2, 0))),
                dict(hip=(-5, -5, 0), lean=.6, fall=.75, nod=-.3, hands=((14, 6, 15), (16, 4, -13)), lost=((-14, 13, 14), (-.8, .5, .2)), face='shut', feet=((-6, 0), (-4, 0))),
                dict(hip=(-5, -7, 0), lean=.55, fall=.95, nod=-.45, hands=((15, 3, 15), (17, 3, -13)), lost=((-14, 4, 17), (-.96, -.05, .25)), face='shut', feet=((-6, 0), (-4, 0)))][i]

    def frame(self, f, anim, i):
        f = SIDE if anim == 'death' and i > 1 else f
        clay = Clay(self.cell, self.cell, (self.cell // 2, self.ground - 1), {FRONT: np.pi / 2 - .2, SIDE: 0, BACK: -np.pi / 2 - .2}[f])
        troll(clay, f, **self.pose(f, anim, i))
        cel = clay.paint()
        if anim == 'attack' and i < 2:
            swoosh(self, cel, f, i, {SIDE: (3, 24, 33.6, (140, -20), (60, -28)), FRONT: (0, 24, 25.4, (120, 262), (200, 266)), BACK: (0, 24, 35.6, (15, 80), (40, 85))}[f])
        return cel


WHO = {'goblin': Goblin, 'skeleton': Skeleton, 'orc': Orc, 'goblin_digger': Digger, 'goblin_spear': Spear, 'pirate': Pirate,
       'pirate_gunner': Gunner, 'pirate_captain': Captain, 'boneknight': Boneknight, 'turncoat': Turncoat, 'turncoat_bowman': Bowman,
       'cutthroat': Cutthroat, 'hollow_guard': Hollow, 'imp': Imp, 'iron_demon': Demon, 'troll': Troll}
