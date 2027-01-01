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
              **{c: C('soot', t) for t, c in enumerate('abcd')}, **{c: C('stone', t) for t, c in enumerate('ABCDE')}, 'r': C('cocoa', 2), 'R': C('cocoa', 3), **{c: C('blackstraw', t + 1) for t, c in enumerate('ghij')}}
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
BARE_FACES = {FRONT: {'sleep': {3: '.345444432.', 4: '.3kkk4kkk1.', 5: '..3345332..', 6: '..3k464k2..', 7: '..3455442..', 8: '..2kkkkk1..', 9: '...34432...'}, 'shut': {4: '.2kk353kk1.'}, 'ouch': {4: '.2kk353kk1.', 7: '..2kkkkk1..', 8: '..2wkkkw1..'},
                      'roar': {6: '..2k454k1..', 7: '.2kwkkkwk1.', 8: '..kxxxxxk..', 9: '...kwxwk...'}},
              SIDE: {'sleep': {3: '.344555444kk.', 4: '.23345444kk4.', 7: '..1233kkkk.4.', 8: '..12334444...'},
                     'shut': {4: '.23345433kk4.'}, 'ouch': {4: '.23345433kk4.', 8: '..1233kwkk...'},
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


def goblin(clay, f, foe, hip=(0, 0, 0), lean=.5, roll=0, twist=0, feet=((1.3, 0), (-1.3, 0)), hands=((3, 9, 4), (3, 6, -5)), way=(0, 1, 0), nod=0, look=0, face='', ears='up', fall=0, lost=None,
           knee=(1.6, 0, .7), bend=(-1.3, -.3, 1.2)):
    """The words are the troll's: `hands` (the right one first), `way` what it holds points, `lost`: where that lies once dropped.
    `knee`, `bend`: how far a knee and an elbow stand off the middle of their limb (ahead, up, out)."""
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
    clay.face(at, art, GOBLIN_KEY, near=3, mid=(5, len(art) - 5 - (f == BACK)))
    for k in ((1,) if f == SIDE else (1, -1)):
        left = f == SIDE or (k > 0) == (f == FRONT)
        clay.face(skull(-.6, foe.lobe, 3.6 * k), edged_ear(EARS[ears]) if f == SIDE else EARS[ears], GOBLIN_KEY, near=(-1, 9, 5)[(FRONT, SIDE, BACK).index(f)], flip=not left, mid=(7, 4 - (f != SIDE)) if left else (0, 3))
    for n, k in ((0, 1), (1, -1)):
        fwd, up = feet[n]
        thigh, ankle = hips(0, -.8, 1.6 * k), np.array((fwd - 1.2, 1.8 + up, 2.4 * k), float) + off * .3
        clay.limb([thigh, mix3(thigh, ankle, .5) + np.array((*knee[:2], knee[2] * k)), ankle], (1.4, 1.2, 1), SCRAWN.like(group='leg%d' % n))
        clay.ball(Joint(ankle + np.array((1.1, -.7, .3 * k))), (2.2, 1.1, 1.5), SCRAWN.like(group='leg%d' % n))
        shoulder, hand = chest(.3, 1.2, 3.1 * k), np.array(hands[n], float) + off
        elbow = mix3(shoulder, hand, .5) + np.array((*bend[:2], bend[2] * k))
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
    camps = ('sit', 'lie', 'yields')
    dropped = {FRONT: ((9, 3.4, 9), (.3, -.2, .9)), SIDE: ((9, 3.4, 3), (.9, -.2, 0)), BACK: ((-4, 3.4, 7.4), (.3, -.2, .9))}  # what he held, once he yields
    key, cloth, girth, sleeve, fist, armw = GOBLIN_KEY, ('cocoa', 2), (.8, .84), ('greenskin', 2), ('greenskin', 3), 1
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
        if anim == 'yields':
            return dict(hip=(-.6, -1.4 - .5 * i, 0), lean=.3, nod=-.12, knee=(2.2, 0, -.4), bend=(-.4, -.6, 1.6), face='ouch', ears='down', feet=((1, 0), (1, 0)),
                        hands=((2.2, 19 - .6 * i, 7.4), (2.2, 19 - .6 * (1 - i), -7.4)) if f != SIDE else ((-3.4, 18.6 - .6 * i, 5), (7.4, 18 - .6 * (1 - i), -4)), lost=self.dropped[f])
        if anim == 'sit':  # on his heels, his palms to the flame, one side then the other
            b, turn = (0, .5, .8, .4)[i], (1, 0, -1, 0)[i]
            return dict(hip=(-1, -4 - .4 * b, 0), lean=.4, nod=-.15, knee=(3, 3.4, 3), feet=((2.4, 0), (2.4, 0)), ears=('flat', 'flat', 'down', 'flat')[i], bend=(-.6, -1.6, 1.2),
                        hands=((8.4, 7.6 + .8 * turn, 4), (8.4, 7.6 - .8 * turn, -4)), lost=((-5, 9.6, -2), (-.4, -.85, 0)) if f == SIDE else ((-2, 9.6, 9.6), (-.1, -.85, .3)))
        return [dict(hip=(-1.4, 2, 0), lean=-.1, twist=.3, nod=-.2, hands=((-1, 15, 6), (4, 15, -5.6)), way=(-.7, .5, .4), face='ouch', ears='down', feet=((-1.6, 2), (2, 3))),
                dict(hip=(0, -2.6, 0), lean=.8, hands=((4, 5, 5), (5, 3, -4)), way=(-.8, .3, .3), face='ouch', ears='down', feet=((-3, 0), (-1, 0))),
                dict(hip=(-5, -3, 0), lean=.5, fall=.7, hands=((3, 3, 5), (4, 2, -4)), face='ouch', ears='down', feet=((-6, 0), (-5, 0)), lost=((4, 5, -2), (.9, .1, 0))),
                dict(hip=(-5, -4.4, 0), lean=.4, fall=1.1, hands=((4, 1.6, 5), (5, 1.4, -4)), face='ouch', ears='down', feet=((-6, 0), (-5, 0)), lost=((4.4, 4, -2), (.95, 0, 0)))][i]

    def frame(self, f, anim, i):
        f = SIDE if anim == 'death' and i > 1 else f
        if anim == 'lie':
            return self.asleep(f, i)
        clay = Clay(self.cell, self.cell, (self.cell // 2, self.ground - 3), {FRONT: np.pi / 2 - .25, SIDE: 0, BACK: -np.pi / 2 - .25}[f])
        goblin(clay, f, self, **self.pose(f, anim, i))
        cel = clay.paint()
        if anim == 'attack' and i < 2:
            self.wind(cel, f, i)
        return cel

    def beside(self, f, s):
        """What he stole is his pillow."""
        self.ball(12.5 * s, -5, 6, 5, 'blackstraw', (4, 3, 2))
        self.paste('.ij\nhij\n.hi', 19 * s, -7, flip=s < 0)

    def soles(self, f, s):
        """The rag is too short for his feet."""
        self.paste('55..\n4544\n.333', self.toe(-13.4, s), -4, flip=s < 0)
        self.paste('.55.\n45444\n.3333', self.toe(-15, s), -1, flip=s < 0)

    def sewn(self, part, m, s):
        x, y = self.px(-1 * s, -5)
        part.map(round(x), round(y), ['iij', 'hii', 'ghi'], self.keyed())
        part.c[self.ground - 2, ::3] = -1

    def dozing(self, f):
        faces = self.faces.get(f, {})
        return [faces.get('sleep', faces.get('shut', {})).get(j, r) for j, r in enumerate(self.heads[f])]

    def laidhead(self, f, s, i):
        super().laidhead(f, s, i)
        self.paste(EARS['flat'] if s > 0 else [r[::-1] for r in EARS['flat']], 5 * s, -8 - i)

    def wind(self, cel, f, i):
        swoosh(self, cel, f, i, self.arc[f])


class Digger(Goblin):
    """Up from the wrong tunnel, hooded against the day. The lamp on his brow went out long ago; he never needed it."""
    cloth, laid = ('soot', 2), {FRONT: 60, SIDE: -60, BACK: 60}
    dropped = {FRONT: ((1.6, 1.2, 6), (.1, 0, .99)), SIDE: ((7, 1.2, 4), (.98, 0, .1)), BACK: ((-2, 1.2, 6.4), (.1, 0, .98))}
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
        if anim == 'yields':
            return super().pose(f, anim, i)
        if anim == 'sit':  # both hands on his pick, and his head sinks towards them
            nod = (0, .04, .12, .06)[i]
            return dict(super().pose(f, anim, i), lean=.42 + nod, nod=-.1 - nod, face='shut' if i == 2 else '', bend=(-.6, -1.2, 1),
                        hands=((5.4, 9, 5.4), (5.6, 7, 4.2)), lost=((5.6, 5.4, 5.2), (-.06, .99, .16)))
        return dict(super().pose(f, anim, i), **({'way': (-.5, .8, .4)} if i < 2 else {'lost': (((13, 9, -3), (-.24, -.97, 0)), ((14.6, 7.6, -3), (.2, -.98, 0)))[i - 2]}))

    def beside(self, f, s):
        """His hood is pillow enough."""

    def dozing(self, f):
        """Whichever way he lies his face is to us: from the side a hood is all one would see."""
        return super().dozing(FRONT if f == SIDE else f)

    def laidhead(self, f, s, i):
        Foe.laidhead(self, f, s, i)

    def sewn(self, part, m, s):
        """A sack that held coal."""

    def atop(self, f, s, i):
        self.tool(8 * s, 1, 184 if s > 0 else -4, [('line', -4, 11, 0, 1, 'blackstraw', 3), ('poly', [(8, -4), (10, -2), (11, 0), (10, 1.6), (8.4, 3), (9.4, 0)], 'stone', 3)])
        self.fistat(9 * s, 0, True)


class Spear(Goblin):
    """The pot came off somebody's fire, the rag off somebody. Two eyes under a rim, and a yard of old iron before them."""
    cell, ground = 64, 54
    fps = {'walk': 13}
    lobe = -1.4
    cloth = ('soil', 2)

    def gear(self, clay, at, way):
        spear(clay, at, way, *self.shaft)
        if self.heads is BARE:
            clay.face(at + np.array((-7.4, 2 - at[1], 9)), ROLLED, GOBLIN_KEY, near=20)

    shaft = (7, 11)                       # behind the hand, before it
    dropped = {FRONT: ((7, 1, 6), (.24, 0, .97)), SIDE: ((9, 1, 5), (.98, 0, .12)), BACK: ((-3, 1, 6), (.1, 0, .99))}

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
        if anim == 'yields':
            return super().pose(f, anim, i)
        if anim == 'sit':  # the shaft against his shoulder; he hears something, and it was nothing
            return dict(super().pose(f, anim, i), look=(0, 0, .3, .3)[i], hands=((3, 7.4, 5), (7.6, 5.4, -3.6)), lost=((2.6, 8, 5.4), (-.1, .98, .12)))
        return dict(super().pose(f, anim, i), **({'way': (-.4, .85, .4)} if i < 2 else {'lost': (((17, 14, -3), (.2, -.98, 0)), ((18, 12.6, -3), (.1, -.99, 0)))[i - 2]}))

    def frame(self, f, anim, i):
        self.heads, self.faces = (BARE, BARE_FACES) if anim == 'death' and i > 1 or anim == 'lie' else (POT, POT_FACES)
        return super().frame(f, anim, i)

    def beside(self, f, s):
        """His pot is off for the night."""
        self.paste(ROLLED, 16 * s, -4, flip=s > 0)

    def atop(self, f, s, i):
        self.tool(8 * s, 1, 183 if s > 0 else -3, [('line', -8, 11, 0, 1, 'blackstraw', 3), ('poly', [(11, -2), (13, -2), (16.4, 0), (13, 2), (11, 2)], 'stone', 4), ('line', 9.6, 10, 1, 2, 'wine', 2)])
        self.fistat(8 * s, 0, True)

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
    skin = 'ivory'
    key = {'H': C('rust', 3), 'h': C('rust', 2)}
    leg, chest, neck = 8, 7, 0
    stance, wide, arm = 2, 3.5, 3.4
    legw = armw = 1
    trousers = sleeve = fore = fist = ('ivory', 3)
    camps, cloth = ('sit', 'lie'), ('ash', 2)
    gait = dict(stride=4, lift=3, bob=1, hop=1, sway=1, lean=0, swing=3)
    fps = {'walk': 9}
    blow, reach = 'overhead', 13
    ring = -3
    rest_off = {FRONT: (1., .75), SIDE: (1.1, .45), BACK: (-1., .75)}
    heads = {FRONT: rows('''.344433.
                            34444332
                            34443332
                            3kk33kk2
                            2kz33zk1
                            23322221
                            .221021.
                            ..2322..'''),
             SIDE: rows('''..34433..
                           .3444433.
                           344443332
                           344333kk2
                           332332kz.
                           .22222221
                           ..2k2222.
                           .....2321'''),
             BACK: rows('''..3443..
                           .344433.
                           34444332
                           34443332
                           33433322
                           23343221
                           .233221.
                           ..2221..''')}
    faces = {FRONT: {'shut': [(2, 4, 'k'), (5, 4, 'k')], 'roar': [(2, 4, 'Z'), (5, 4, 'Z')]}, SIDE: {'shut': [(7, 4, 'k')], 'roar': [(7, 4, 'Z')]}}
    torso = {FRONT: '''44444433
                       .4K43K3.
                       .444332.
                       .3K43K2.
                       ..4332..
                       ...32...
                       .ddgdcc.
                       .cdccbb.''',
             SIDE: '''.4443.
                      .4K44.
                      .44K43
                      .3K432
                      ..K32.
                      ..32..
                      .ddgc.
                      .cdcb.''',
             BACK: '''44444433
                      .4K43K3.
                      .4K43K2.
                      .3K43K2.
                      ..3K32..
                      ...32...
                      .dddcc..
                      .cdccbb.'''}
    planted = (12, -11, -118)
    lies = '''...........3443.........
              ..........344433........
              .........34443332.......
              .........3kk33kk2.......
              .........2kk32kk1..3....
              .......3.223kk321..4.3..
              ..33..32.223232..334443.
              .4..3321122211133.334...
              ..334k43k433443332.3344.
              443433443324433ddcc3..34'''

    def foot(self, f, x, y, near):
        self.paste('443' if near else '332', x + (1 if f == SIDE else 0), y)

    def arms(self, a, j, b, right):
        super().arms(a, j, b, right)
        self.paste('43\n32', *j)

    def held(self, x, y, turn, p):
        sword(self, x, y, turn, 11)

    def second(self, x, y, turn, p):
        """A shield; from the side one sees its edge."""
        if not p.free:
            x, wide = (x + 1.5, 2) if self.f == SIDE else (x + .5, 4.3)
            shield(self, x, y - 1, wide, 4.3, 'stone', 'H....\nHh...\nh....\n...Hh\n..Hhh')

    def head(self, f, p, x, y):
        """The skull arrives a beat after the rest."""
        gap = 1
        if p.anim == 'walk':
            x += [0, 1, 1, 0, -1, -1][p.i] if f != SIDE else [0, -1, 0][p.i % 3]
            gap = 1 + (p.i % 3 == 1)
        if p.face == 'roar' or p.anim in ('hurt', 'death'):
            gap = 3
        if p.anim in ('idle', 'sit') and p.i == 2:
            gap = 2
        jaw = '..1212..\n..2221..' if f == FRONT else '....1212.\n...22221.' if f == SIDE else None
        if jaw:
            j = rows(jaw)
            self.paste(['..kkkk..' if f == FRONT else '....kkkk.'] * (gap - 1) + j, x, y)
            y -= 1 + gap
        super().head(f, p, x, y)


    def rests(self, f, p, i):
        """Its hands to a fire that can't warm it; it turns them all the same."""
        turn = (.12, 0, -.12, 0)[i]
        if f == SIDE:
            p.hand, p.off = (1.05, .3 + turn), (1.12, .3 - turn)
            p.down, p.put = (-5, 0, 176), (-7, -3, 0)
        else:
            k = 1 if f == FRONT else -1
            p.hand, p.off = (-1.05 * k, .5 + turn), (1.05 * k, .5 - turn)
            p.down, p.put = (-7 * k, 0, 90 + 82 * k), (8 * k, -3, 0)

    def dozing(self, f):
        jaw = {FRONT: ['..1212..', '..2221..'], SIDE: ['....1212.', '...22221.'], BACK: []}[f]
        return super().dozing(f) + jaw

    def beside(self, f, s):
        shield(self, 12 * s, -4, 5, 4.6, 'stone', 'H....\nHh...\nh....\n...Hh\n..Hhh')

    def soles(self, f, s):
        self.paste('33\n.4\n44', -12 * s, -3, flip=s > 0)
        self.paste('34.\n.44\n334', -13 * s, -1, flip=s > 0)

    def sewn(self, part, m, s):
        """A shroud, or a sail once; three ribs look out of it."""
        x, y = self.px(1.5 * s, -5.5)
        n = self.cell
        hole = m & ellipse(n, n, x, y, 3, 2.4)
        part.fill(hole, 'ink', 1)
        part.fill(hole & (np.mgrid[0:n, 0:n][1] % 2 == 0), 'ivory', 3)

    def atop(self, f, s, i):
        self.held(11 * s, 1, 184 if s > 0 else -4, self.p)
        self.fistat(11 * s, 0, True)


def shield(foe, x, y, wide, tall, ramp='timber', worn=''):
    """A round one in a rim of iron. The joints of its boards (or its rust, `worn`) and a boss of four pixels: never an eye."""
    foe.ball(x, y, wide, tall, 'stone', (4, 3, 2))
    foe.ball(x, y, wide - 1.2, tall - 1.2, ramp, (4, 3, 2), ring=0)
    if wide > 3:
        foe.paste(worn or '\n'.join(['c...c'] * 5), x, y + 2, ring=0)
    foe.paste('Ii\nij' if wide > 3 else 'i\nj', x, y + .5, ring=0)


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


def orc(clay, f, hip=(0, 0, 0), lean=.34, roll=0, twist=0, feet=((0, 0), (0, 0)), hands=((1.5, 9, 10.5), (3.5, 8, -10)), way=(0, .8, .5), nod=0, look=0, face='', fall=0, puff=0, lost=None,
        bed=0, knee=(1.8, 0, .7), bend=(-2, 0, 1.6), neck=(4.2, 4.4), sat=False):
    """The words are the troll's: `feet`, `hands` (the right one first), `way` the blade's haft points, `fall` on his face, `lost` the blade out of his hand;
    and the goblin's: `bed`, `knee`, `bend`, `neck`. `sat`: his pelt spreads on the ground."""
    hips = Joint((hip[0] - 2.8, 8.2 + hip[1], hip[2]), Joint().to(0, 0, 0, roll=roll * .5 + bed * np.pi / 2, pitch=-fall).r)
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
    if sat:
        clay.ball(Joint((hip[0] - 4, 3, 0)), (4.6, 3, 8), PELT.like(rag=(1, 2.4)))
    clay.limb([chest(3.6, 3, 5.5), chest(5.6 + puff * .5, -1, 0), chest(4.6, -5, -4.5)], (.9, .9, .9), HARNESS.like(group='strap'))
    for k in (1, -1)[:1 if f == SIDE else 2]:
        pad = chest.to(-.2, 3, 8.4 * k, roll=.3 * k)
        clay.ball(pad, (4.2, 3.3, 3.8), IRON.like(group='pad%d' % k))
        for a, s in ((2.8, -1.6), (3.2, 1.2), (-2.8, -1.6), (-3.2, 1.2)):
            clay.face(pad(a, 1, s), ['o'], {'o': C('blackiron', 4)}, near=1.2, mid=(0, 0))
    head = chest.to(*neck, 0, pitch=lean * .9 - nod, yaw=look)
    skull = GREEN.like(group='face', base=1)
    clay.ball(head.to(0, 1, 0), (4, 3.9, 4.1), skull)
    clay.ball(head.to(1, -2.4, 0), (3.6, 2.6, 4.6), skull)
    if f != BACK:
        art = [ORC_FACES[f].get(face, {}).get(j, r) for j, r in enumerate(ORC_FACE[f])]
        art, mid = tilted(art, 65 * bed, (6, 7)) if bed else (art, (6, 7))
        clay.face(head(4, 0, 0) if f == FRONT else head(1, 0, 3), art, ORC_KEY, near=3, mid=mid)
    clay.limb([head(1.6, 5, 0), head(-1.6, 6, 0), head(-4.6, 4, 0), head(-6, .4, 0)], (.8, 1.7, 1.5, .8), CREST)
    for k in (1, -1):
        clay.limb([head(-.8, 1, 3.8 * k), head(-2.4, 2.8, 6.8 * k)], (1.4, .4), GREEN.like(group='ear%d' % k))
    for n, k in ((0, 1), (1, -1)):
        fwd, up, *side = feet[n]
        side = side[0] if side else 4.6 * k
        ankle = np.array((fwd - 1.8, 3 + up, side), float)
        thigh = hips(0, -1, 3.6 * k)
        fold = mix3(thigh, ankle, .5) + np.array((*knee[:2], knee[2] * k))
        clay.limb([thigh, fold, ankle], (3.2, 2.7, 2.2), HARNESS.like(group='leg%d' % n))
        clay.limb([mix3(fold, ankle, .4), ankle], (2.7, 2.5), PELT.like(group='shin%d' % n, rag=(1, 2.4)))
        foot = Joint((fwd - .4, 1.8 + up, side + .2 * k), Joint().to(0, 0, 0, pitch=.08 * up).r)
        clay.ball(foot, (3.6, 1.9, 2.7), HARNESS.like(group='foot%d' % n))
        clay.ball(foot.to(2.6, -.1, 0), (1.8, 1.5, 2.1), IRON.like(group='toe%d' % n, over=None))
        shoulder, hand = chest(.4, 1.6, 8 * k), np.array(hands[n], float) + (hip[0], 0, hip[2])
        elbow = mix3(shoulder, hand, .48) + np.array((*bend[:2], bend[2] * k))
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
    camps = ('sit', 'lie', 'yields')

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
        if anim == 'yields':  # so far up that his pads are at his ears
            return dict(hip=(-.6, -1.4 - .5 * i, 0), lean=.12, nod=.06, face='shut', feet=((1, 0), (-1, 0)), bend=(0, -1, 3), hands=((3, 28 - .7 * i, 11.4), (3, 28 - .7 * (1 - i), -11.4)) if f != SIDE else ((-5.4, 27 - .7 * i, 8), (9.6, 26.4 - .7 * (1 - i), -6)),
                        lost={FRONT: ((6, 2, 9), (.2, .05, .97)), SIDE: ((10, 2, 4), (.97, .1, .1)), BACK: ((-4, 2, 10), (.1, .05, .97))}[f])
        if anim == 'sit':  # his forearms on his knees, his hands hanging, his blade by him; now and then his head sinks
            b, drop = (0, .6, 1, .5)[i], (0, 0, 1, 1)[i]
            return dict(sat=True, hip=(-2, -4.6, 0), puff=.7 * b, lean=.42, nod=-.05 - .1 * drop, neck=(4.2, 4.4 - drop), knee=(3.4, 4.6, 4.6), feet=((6, 0, 7.4), (6, 0, -7.4)),
                        bend=(.7, -.5, 2.8), hands=((11, 5.5, 2.4), (11, 5 - .8 * (i == 2), -2.4)),
                        lost={FRONT: ((-3, 2, 21), (.1, .05, -.98)), SIDE: ((-8, 2, -3), (-.98, .1, 0)), BACK: ((-1, 2, 12), (-.3, .05, .94))}[f])
        if anim == 'lie':  # one arm under his head, that hand on the haft
            k = 1 if f == FRONT else -1
            return dict(bed=k, hip=(0, -2.6, -12 * k), roll=-.12 * k, puff=1.4 * i, lean=.3, nod=-.1, face='shut', neck=(2.4, 8), knee=(5, 1, 2), bend=(2, 0, 0),
                        hands=((3, 3.4, 22 * k), (8, 6, 10 * k))[::k], feet=((7, 0, -8 * k), (6, 3, -6 * k))[::k], lost=((-3, 2, 14 * k), (0, .1, k)))
        return [dict(hip=(-1, 1.5, 0), lean=-.16, twist=.25, nod=-.25, hands=((1, 18, 13), (4, 20, -12)), way=(-.4, .8, .4), face='shut', feet=((-2, 1), (2, 2))),
                dict(hip=(0, -4, 0), lean=.6, nod=.1, hands=((5, 5, 11), (7, 4, -9)), way=(-.5, .7, .4), face='shut', feet=((-4, 0), (-1, 0))),
                dict(hip=(-5, -4, 0), lean=.4, fall=.8, nod=-.3, hands=((9, 5, 10), (11, 4, -9)), lost=((13, 20, -9), (-.3, -.9, 0)), face='shut', feet=((-8, 0), (-6, 0))),
                dict(hip=(-5, -5.4, 0), lean=.3, fall=1.12, nod=-.4, hands=((10, 2.6, 11), (12, 2.6, -9)), lost=((17, 14, -7), (.22, -.96, 0)), face='shut', feet=((-8, 0), (-6, 0)))][i]

    def frame(self, f, anim, i):
        f = SIDE if anim == 'death' and i > 1 else f
        lies = anim == 'lie'
        yaw = {FRONT: np.pi / 2 - .2, SIDE: np.pi / 2 + .2 if lies else 0, BACK: -np.pi / 2 - .2}[f]
        clay = Clay(self.cell, self.cell, (self.cell // 2 - 3 * (lies and f == SIDE), self.ground - (5 if lies else 2 + (f == SIDE) + 3 * (anim == 'sit' and f == BACK))), yaw)
        orc(clay, FRONT if lies and f == SIDE else f, **self.pose(f, anim, i))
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
    leg, chest, neck = 9, 8, 1
    trousers, sleeve, fore, fist = ('soot', 1), ('plaster', 3), ('plaster', 3), ('skin', 2)
    key = {**{c: C('madder', t) for t, c in enumerate('XxrRP')}, **{c: C('soot', t) for t, c in enumerate('ABC')}}
    gait = dict(stride=4, lift=3, bob=1, hop=1, sway=2, lean=0, swing=3)
    fps = {'walk': 9}
    camps, cloth = ('sit', 'lie', 'yields'), ('cinders', 3)
    blow, reach = 'slash', 13
    heads = {FRONT: rows('''...RRrr...
                            .RRRrrrrx.
                            RRrrrrrrxx
                            XxxxxxxxxX
                            .12222221.
                            .2bb22bb1.
                            g22k22k21g
                            .22233211.
                            .1bbbbbb1.
                            ..b1221b..
                            ...1221...'''),
             SIDE: rows('''...RRrr....
                           .RRRrrrrx..
                           RRrrrrrrrx.
                           xxXxxxxxxX.
                           .11222222..
                           .11222bbb..
                           .1g2222k22.
                           .112222223.
                           ..11222bb..
                           ..1112222..
                           ...11111...'''),
             BACK: rows('''...RRrr...
                           .RRRrrrrx.
                           RRrrrrrrxx
                           xxxxxxxxxX
                           .xxxxxxxX.
                           .bccccbbb.
                           g1cccbbb1g
                           .11bbbb11.
                           ..111111..
                           ...1111...''')}
    faces = {FRONT: {'shut': [(3, 6, '1221')], 'ouch': [(2, 5, '222222/bb22bb')], 'roar': [(3, 9, 'kkkk/.kk.')], 'whistle': [(4, 9, 'k2')]},
             SIDE: {'shut': [(7, 6, '1')], 'ouch': [(6, 5, '222/2bb')], 'roar': [(6, 9, 'kkk/kk.')], 'whistle': [(8, 9, 'k')]}}
    torso = {FRONT: '''.ddW22Wcc.
                       eddW22Wdcc
                       eddWW2Wdcc
                       edcWWWVccb
                       edcWWWVccb
                       rRRRrrrrxx
                       .xrrrrxxX.
                       .BCBAABBA.
                       .BBB..BAA.''',
             SIDE: '''.eddcW..
                      .eddcWW.
                      eeddcWWV
                      eeddccWV
                      edddccWV
                      RRrrrrrx
                      .xrrxxxX
                      .BCBBAAA
                      .BBA.AA.''',
             BACK: '''.edddddcc.
                      eedddddccc
                      eedddddccc
                      eddddddccb
                      eddddccccb
                      rRRRrrrrxx
                      .xrrrrxxX.
                      .BCBAABBA.
                      .BBB..BAA.'''}
    drop = 2
    planted = (16, -11, -66)
    lies = '''...........................
              .........................d.
              ........................ddc
              .....rr.....WWWW.......ddcb
              ...RRrrr...dWWWWVdd.BA.ddc.
              ..RRrrrrx22eddWWcccrxBBAcb.
              .RRrrrrxb222eddWWccrxBBAc..
              rr.xrrxx2k2bbddcWVcrxAA.ddc
              .r..xxxg222b22cccccrxAAAAdc
              ........1111WWWs2......bccb'''

    def idle(self, f, p, i):
        """He whistles, and beats time with a boot."""
        super().idle(f, p, i)
        p.face = 'whistle' if i else ''
        p.head = ((-1, 0, 1, 0)[i], 0)
        p.feet = ((0, -(i % 2)), (0, 0))

    def rests(self, f, p, i):
        """Back on one hand, a leg out; the boot at the end of it keeps the time of a tune."""
        p.face = 'whistle' if i in (1, 2) else ''
        tap = i % 2
        if f == SIDE:
            p.chest, p.head = (-1, 0), (0, 0)
            p.feet, p.knees = ((4, 0), (9.5, -tap)), ((1.6, -6.6), (4.6, -4.4))
            p.off, p.down = (-.7, 1.35), (-6, 1, 176)
        else:
            k = 1 if f == FRONT else -1
            p.feet, p.knees = ((-1.6 * k, k), (3.4 * k, 1.6 * k - tap)), ((-4.4 * k, -5.4), (5 * k, -3.4))
            p.off, p.offlevel, p.down = (1.35 * k, 1.35), 0, (-8 * k, -1, 200 if f == FRONT else -20)

    def foot(self, f, x, y, near):
        if f == SIDE:
            self.paste('dd..\nddc.\ncccb', x + .5, y, by=-(not near))
        else:
            self.paste('ddc\ndcc\nccb', x, y)

    def atop(self, f, s, i):
        self.held(12 * s, 1, 184 if s > 0 else -4, self.p)
        self.fistat(12 * s, 0, True)

    def sewn(self, part, m, s):
        """A piece of a sail, two stripes left on it."""
        for x in (-7, 0):
            a, b = self.px(x * s, 1), self.px((x + 2.5) * s, -12)
            part.shade(m & stroke(self.cell, [a, b], 2), -1)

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
    leg = 8
    sleeve, fore, fist, trousers = ('stone', 1), ('stone', 1), ('skin', 2), ('plaster', 3)
    gait = dict(stride=4, lift=2, bob=1, sway=1, lean=0, swing=1)
    fps = {'walk': 9}
    blow, both, reach = 'aim', 6, 14
    dropped = {FRONT: ((7, 2, -4), None), SIDE: ((7, 1, 2), None), BACK: ((-8, 0, 184), None)}
    cloth = ('stone', 1)
    tweak = {(FRONT, 0): dict(hand=(-.6, .75), turn=-38), (FRONT, 1): dict(hand=(-.12, .55)), (FRONT, 2): dict(hand=(-.12, .4)),
             (FRONT, 3): dict(hand=(-.5, .55), turn=-30), (FRONT, 4): dict(hand=(-.6, .75), turn=-25)}
    carry = {FRONT: (-.7, .8, 14, 2), SIDE: (.05, .75, 22, 2), BACK: (.95, .35, 62, 0)}
    heads = {FRONT: rows('''.....JjJl.....
                            ....JjjJJl....
                            gg..jjJJJl..gg
                            JJggJjJJJlggJl
                            .JJJggggggJJl.
                            ..lJJJJJJJll..
                            ...k111111k...
                            ...2bb22bb1...
                            ...22k22k21...
                            ...c223321b...
                            ...cc1111bb...
                            ....cbbbbb....
                            ...ygcbbgyy...'''),
             SIDE: rows('''....JjJl.....
                           ...JjjJJl....
                           gg.JjJJJJl...
                           JJgJjJJJJl.gg
                           .JJggggggggJl
                           ..lJJJJJJJll.
                           ...cb11111k..
                           ..ccb12222bb.
                           ..cbb1222k2..
                           ..cbbc222223.
                           ...bbcc1bb...
                           ....cccbbb...
                           ..yggyycb....'''),
             BACK: rows('''.....JjJl.....
                           ....JjjJJl....
                           gg..jjJJJl..gg
                           JJggJjJJJlggJl
                           .JJJJJJJJJJJl.
                           ..lJJJJJJJll..
                           ...kbbbbbbk...
                           ...bcccbbbb...
                           ...bccdcbbb...
                           ...bcccbbbb...
                           ....ccbbbb....
                           ...yggggyyq...''')}
    faces = {FRONT: {'shut': [(5, 8, '1221')], 'aim': [(4, 7, 'bb'), (4, 8, '1')], 'ouch': [(4, 7, '222222/bb22bb')], 'roar': [(5, 10, 'kkkk/bkkb')]},
             SIDE: {'shut': [(9, 8, '1')], 'ouch': [(8, 7, '222/2bb')], 'roar': [(8, 10, 'kk/kk')]}}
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
        feathers = '.WWW......\nWWvWWWW...\n...VvvWWW.\n......VvWW\n........VW' if f != SIDE else '.WWWW......\nWWvvWWWW...\n...VVvvWWW.\n......VVvWW\n.........VW'
        self.paste(feathers, x - (4 if f == SIDE else 4), y - 9 - bounce)
        Foe.head(self, f, p, x + (f == SIDE), y)
        s = p.i % 2 if p.anim != 'idle' else p.i // 2
        if f == BACK:  # a sailor's plait
            self.paste(('dcb\nRRr\ndcb\n.dc\n.c.', 'dcb\nRRr\ndcb\ndc.\n.c.')[s], x, y + 3)
        elif f == SIDE:
            self.paste(('.cb\nRr.\ncb.\nc..', 'RRr\ndcb\nc..')[s], x - 6, y + 1 - s)

    mid = Foe.mid

    def rests(self, f, p, i):
        """His piece over his knee, one eye along the barrel; he is never quite happy with it."""
        p.face = 'aim' if i else ''
        p.level = 0 if f == BACK else 2
        p.hand, p.turn = {FRONT: ((-.75, .8), 12), SIDE: ((.3, .22), 14), BACK: ((.7, .3), 30)}[f]
        p.turn += (0, 4, 8, 4)[i]

    def sewn(self, part, m, s):
        """His coat, by its brass."""
        for x in (-5, -1, 3):
            part.map(*[round(v) for v in self.px(x * s, -2)], ['g'], self.keyed())

    def atop(self, f, s, i):
        self.held(8 * s, 1, 180 if s > 0 else 0, self.p)
        self.fistat(8 * s, 0, True)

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
    camps = ('sit',)
    cell, ground = 64, 54
    leg, chest, neck = 7, 9, 2
    wide, arm = 4.5, 3.8
    trousers, sleeve, fore, fist = ('stone', 0), ('madder', 2), ('madder', 2), ('skin', 2)
    gait = dict(stride=3.5, lift=2, bob=1, sway=2, lean=0, swing=2.5)
    fps = {'walk': 8}
    blow, reach = 'slash', 14
    heads = {FRONT: rows('''......JjJl......
                            .....JjjJJl.....
                            .gg.JjJWWJJl.gg.
                            JJJggJJvvJJggJJl
                            .JJJJggggggJJll.
                            ..JJJJJggJJJll..
                            ....k111111k....
                            ....1WW22vv1....
                            ....12k22k11....
                            ....WW233vVV....
                            ....WvWvVvVV....
                            ....WWvWvVVV....
                            .....WvWvVV.....
                            ......WvVV......
                            .......vV.......'''),
             SIDE: rows('''....JjJl......
                           ...JjjJJl.....
                           gg.JjJJJWW.gg.
                           JJgJjJJJvvgJJl
                           .JJgggggggJJl.
                           ..JJJJJJJJll..
                           ...1W111111...
                           ...1Wv222WWv..
                           ...1Wv22k22...
                           ...1Wvv22233..
                           ....WvWWvv....
                           ....WWvWvvV...
                           .....WvWvV....
                           ......WvV.....
                           .......vV.....'''),
             BACK: rows('''......JjJl......
                           .....JjjJJl.....
                           .gg.JjJJJJJl.gg.
                           JJJggJJJJJJggJJl
                           .JJJJJJJJJJJJll.
                           ..JJJJJJJJJJll..
                           ....kvvvvvVk....
                           ....vWWvvVVV....
                           ....vWWvvVVV....
                           ....vWvvvVVV....
                           .....WvvVVV.....
                           ......vvVV......''')}
    faces = {FRONT: {'shut': [(6, 8, '1221')], 'ouch': [(5, 8, 'bb22bb')], 'roar': [(6, 11, 'kkkk/.kk.')]},
             SIDE: {'shut': [(8, 8, '1')], 'ouch': [(7, 8, 'bb')], 'roar': [(7, 11, 'kkk/kk.')]}}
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

    def rests(self, f, p, i):
        """His elm leg out before him, both hands on the guard of his cutlass; the gull keeps the watch."""
        p.offlevel = p.level = 0 if f == BACK else 2
        p.turn = {FRONT: -92, SIDE: -88, BACK: 270}[f]
        if f == SIDE:
            p.feet, p.knees = ((4, 0), (9.5, 0)), ((2, -7), (4.6, -4))
            p.hand, p.off = (.72, -.02), (.8, -.04)
        else:
            k = 1 if f == FRONT else -1
            p.feet, p.knees = (((self.stance + 1.6) * k, 0), (3.6 * k, 1.6 * k)), ((-7.6 * k, -2.6), (6.4 * k, -3))
            p.hand, p.off = (-.02 * k, .1), (.12 * k, .1)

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
            self.paste(self.gulls['look' if p.anim in ('idle', 'sit') and p.i in (1, 2) else 'sit'], x + side, y + (p.anim == 'walk' and p.i % 3 == 1), flip=side < 0 and f != SIDE)


class Boneknight(Foe):
    """He lost the arm long ago, and kept it. It has a good reach."""
    cell, ground = 64, 54
    skin = 'ivory'
    leg, chest, neck = 8, 10, 2
    stance, wide, arm = 3, 5, 4
    legw, armw = 3, 3
    trousers = sleeve = fore = fist = ('stone', 2)
    key = {'n': C('lilac', 1), 'N': C('lilac', 0), 'H': C('lilac', 2)}
    gait = dict(stride=4, lift=2, bob=1, stamp=1, sway=1, lean=0, swing=1)
    fps = {'walk': 7, 'idle': 3}
    blow, reach = 'overhead', 14
    chin = True
    carry = {FRONT: (-1.1, .7, 100, 2), SIDE: (1.3, .55, 82, 2), BACK: (1.1, .7, 80, 2)}
    heads = {FRONT: rows('''...iIij...
                            .iIIiijjJ.
                            .IIiiijjJ.
                            iIiiiijjJJ
                            iyggggggqJ
                            ikkkkkkkJl
                            jkkz11zkkl
                            jkk1111kkl
                            jJk1001kJl
                            .JJ0110Jl.
                            ..JJJJll..'''),
             SIDE: rows('''...iIij...
                           .iIIiijJ..
                           .IIiiijjJ.
                           iIiiiijjJJ
                           iiijyggggg
                           iijjJkkkkk
                           ijjJk11kzk
                           jijJk12211
                           jjJJJk110.
                           .jJJJJ01..
                           ..JJJll...'''),
             BACK: rows('''...iIij...
                           .iIIiijjJ.
                           .IIiiijjJ.
                           iIiiiijjJJ
                           iiiiijjjJJ
                           iiiijjjjJl
                           ijiijjjJJl
                           jiijjjJJJl
                           jjjjjJJJll
                           .jjJJJJll.
                           ..JJJlll..''')}
    faces = {FRONT: {'shut': [(3, 6, 'k11k')], 'roar': [(3, 9, 'kkkk/0110')], 'ouch': [(3, 6, 'k11k'), (3, 9, 'kkkk/0110')]},
             SIDE: {'shut': [(8, 6, 'k')], 'roar': [(6, 9, 'kkk/01.')], 'ouch': [(8, 6, 'k'), (6, 9, 'kkk/01.')]}}
    torso = {FRONT: '''..iiHnnnJJ..
                       .iIiHnnNjJJ.
                       .iIiHnnNjJJ.
                       .iiiHnnNjJJ.
                       .iiiHnnNjJl.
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
              ..iijjJikkkkkkJ.iIijJ...
              .nniijJJk1121kliijjJJ332
              nnnndggdck101kJJJJlliiij
              NNnnniijjJJll.iijjJJJJll'''

    def foot(self, f, x, y, near):
        if f == SIDE:
            self.paste('iijJ.\njjJJl', x + 1, y, by=-(not near))
        else:
            self.paste('ijJ\njJl', x, y)

    def held(self, x, y, turn, p):
        """His own arm, the hand still on it. It opens when he lifts it."""
        shapes = [('line', -2, 1, 0, 2, 'ivory', 3), ('line', 2, 6, 0, 3, 'stone', 3), ('ball', 6.5, 0, 2.2, 'stone', (5, 4, 2)), ('line', 7, 10, 0, 3, 'stone', 3)]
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
    leg, chest, neck = 9, 8, 1
    stance, wide = 2, 4
    trousers, sleeve, fore, fist = ('timber', 1), ('moult', 3), ('stone', 2), ('timber', 3)
    key = {**{c: C('moult', t + 1) for t, c in enumerate('oOmMN')}, 'r': C('madder', 2), 'x': C('madder', 1), 'X': C('madder', 0), 'w': C('plaster', 4)}
    gait = dict(stride=4, lift=3, bob=1, hop=1, sway=0, lean=1, swing=3)
    fps = {'walk': 10}
    blow, reach = 'slash', 12
    heads = {FRONT: rows('''...Iij...
                            .iIIijjJ.
                            .IIiijjJ.
                            iIiiijjJJ
                            JJJJJJJll
                            jkwkkkwkl
                            iIiiijjJl
                            jijijJjJl
                            .jijiJjl.
                            ..jJJJl..'''),
             SIDE: rows('''...IIij..
                           .iIIiijJ.
                           .IIiiijJ.
                           iIiiijjJJ.
                           iIiijJJJJl
                           iiijkkkwkk
                           iiijjiIijj
                           jiijjiJiJ.
                           .jjjJjjJ..
                           ..jJJJl...'''),
             BACK: rows('''...Iij...
                           .iIIijjJ.
                           .IIiijjJ.
                           iIiiijjJJ
                           iIiiijjJJ
                           iiiijjjJl
                           iijijjJJl
                           jijjjJJJl
                           .jjjJJJl.
                           ..JJJll..''')}
    faces = {FRONT: {'shut': [(2, 5, 'kkkkk')], 'ouch': [(2, 5, 'kkkkk')]}, SIDE: {'shut': [(7, 5, 'k')], 'ouch': [(7, 5, 'k')]}}
    torso = {FRONT: '''.MMrNMMMm.
                       NMMrNMMMmm
                       NMMrMMMMmm
                       NMMrMMMmmO
                       MMMrMMmmmO
                       cddcgGccdb
                       MvWrMmvVmO
                       MVvrMmVVmO
                       MMMr.ommmO
                       xxr...xxxX''',
             SIDE: '''.NMMMr..
                      NMMMMrM.
                      NMMMMrMm
                      NMMMMrMm
                      MMMMmrmO
                      cdddccgb
                      MMvWMrmO
                      MMVvmrmO
                      MMMmmrO.
                      xxxxX...''',
             BACK: '''.NMMwwWMm.
                      NMMMwrWMmm
                      NMMMwWWMmm
                      NMMMMMMmmm
                      MMMMrMmmmO
                      cddddddccb
                      MMMMrMmmmO
                      MMMMrMmmmO
                      MMMrrrmmmO
                      xxxx..xxxX'''}
    drop = 3
    camps, cloth = ('sit', 'lie', 'yields'), ('moult', 3)
    dropped = {FRONT: ((9, 2, -6), (-12, 0, 0)), SIDE: ((9, 1, 4), (-9, -2, 0)), BACK: ((-9, 0, 186), (12, -2, 0))}
    rest_off = {FRONT: (1., .75), SIDE: (1., .45), BACK: (-1., .75)}
    planted = (20, -10, -122)
    lies = '''...........W..................
              ...........WwwwwW...........
              ...........Wwwwww...........
              ...........W..www...........
              ....IIij...W................
              ..iIIiijJ..d.MMMMMMrrr..dd..
              .iIIiiijjJJdMMvvrMMMMrddcdc.
              .IIiiijJJJJdMMWvrMMMmrddccb.
              .iiiijkkkkkdMMMMrMMmmxcc....
              .jiijiiiijJMMMMMrMmmmxccddc.
              ..jjjjijJ.N33.mmmmmmxx..cccb'''

    def held(self, x, y, turn, p):
        sword(self, x, y, turn, 11)

    def second(self, x, y, turn, p):
        """A shield; from the side one sees its edge."""
        if not p.free:
            x, y, wide = x + {FRONT: 1, SIDE: 1.5, BACK: -1}[self.f], y - 1.5, 2.4 if self.f == SIDE else 4.6
            shield(self, x, y, wide, 4.6)

    def mid(self, f, p):
        if f != BACK:
            self.paste(['www\n.wr', 'wwW\nwr.'][p.i % 2], self.top[0] - (4 if f == SIDE else -5), self.top[1])

    def rests(self, f, p, i):
        """Straight, as he was taught to; his hand on the sword he stuck in the ground."""
        p.chest, p.head = (0, [0, 0, 1, 1][i]), (0, 0)
        p.hand, p.turn = {FRONT: ((-1.1, .06), -101), SIDE: ((.5, .06), -80), BACK: ((1.1, .06), -79)}[f]
        p.put = {FRONT: (6.5, -3, 0), SIDE: (-9, -3, 0), BACK: (-6.5, -3, 0)}[f]

    def atop(self, f, s, i):
        self.held(12 * s, 1, 184 if s > 0 else -4, self.p)
        self.fistat(12 * s, 0, True)

    def sewn(self, part, m, s):
        """The coat itself, its seams outside."""
        part.fill(m & stroke(self.cell, [self.px(5 * s, -2), self.px(-3 * s, -1), self.px(-9 * s, -1)], 1), 'madder', 2)


class Bowman(Foe):
    """Shouts the orders from behind a barrel."""
    skin = 'skin'
    leg, chest, neck = 9, 8, 1
    stance, wide = 2, 4
    trousers, sleeve, fore, fist = ('timber', 2), ('stone', 3), ('stone', 2), ('timber', 4)
    gait = dict(stride=4, lift=3, bob=1, sway=0, lean=1, swing=1.5)
    fps = {'walk': 10}
    blow, reach = 'aim', 12
    camps, cloth = ('sit', 'lie', 'yields'), ('boot', 2)
    dropped = {FRONT: ((13, 1, 0), None), SIDE: ((13, 1, 0), None), BACK: ((-13, 0, 0), None)}
    carry = {FRONT: (-1., .6, 0, 2), SIDE: (.2, .85, 0, 2), BACK: (1., .6, 0, 2)}
    heads = {FRONT: rows('''...iij...
                            .iIiijjJ.
                            .IiiijjJ.
                            iIiiijjJJ
                            JJJJJJJll
                            jkwkkkwkl
                            iiiIijjJl
                            JjiIijjJl
                            .JjijjJl.
                            ..JjJJl..'''),
             SIDE: rows('''...iiij...
                           .iIiiijj..
                           .IiiiijjJ.
                           iIiiijjjJ.
                           iIiijJJJJl.
                           iiijkkkwkk.
                           iiijiiIIiij
                           jiijjiijjj.
                           .jjjjjjJ...
                           ..JJJJl....'''),
             BACK: rows('''...iij...
                           .iIiijjJ.
                           .IiiijjJ.
                           iIiiijjJJ
                           iIiiijjJJ
                           iiiijjjJl
                           iiijjjJJl
                           jijjjJJJl
                           .jjjJJJl.
                           ..JJJll..''')}
    faces = {FRONT: {'shut': [(2, 5, 'kkkkk')], 'ouch': [(2, 5, 'kkkkk')], 'aim': [(2, 5, 'k')]}, SIDE: {'shut': [(7, 5, 'k')], 'ouch': [(7, 5, 'k')]}}
    key = {**{c: C('madder', t) for t, c in enumerate('XxrRP')}}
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
              ..iIIiiijjJ...iiiijjj.........
              ..IIiiiijjJJ.iIiiijjjjj...dd..
              ..IiiijJJJJliIIiidjjjjccJJddc.
              ..iiiikkkkkliIiidijjjjcgJJJdcc
              ..iijiiiijJliiiidjjjjjccll.dcb
              ...jjjijjJl.ijjdjjjjJJbcJldd..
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
        """The crest runs from the brow to the nape, and stirs."""
        s = p.i % 2
        if f == FRONT:
            self.paste([['.RRr...', 'RRrrrx.', '.RrrrrX', '...rrxX', '....rxX', '....xX.'], ['..RRr..', '.RRrrrx', '.RrrrxX', '...rrxX', '....rxX', '.....X.']][s], x + 2, y - 5)
        super().head(f, p, x, y)
        if f == SIDE:
            self.paste([['...RRRRr..', '.RRrrrrrr.', 'RrrrrxxxxR', 'Rrrx......', 'rrx.......', 'rrx.......', '.rx.......', '..x.......'],
                        ['...RRRRr..', '.RRrrrrrr.', 'RrrrrxxxxR', 'Rrrx......', 'Rrrx......', 'rrx.......', 'rx........', 'x.........']][s], x - 1.5, y - 4)
        elif f == BACK:
            self.paste([['..RRr..', '.RRrrx.', '.RrrrX.', '.RrrrX.', '.RrrxX.', '.RrrxX.', '..rrxX.', '..rxX..', '...x...'],
                        ['..RRr..', '.RRrrx.', '.RrrrX.', '.RrrrX.', '.RrrxX.', '.rrrxX.', '.rrxX..', '.rxX...', '..x....']][s], x, y - 3)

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
        if p.anim in ('sit', 'yields'):
            self.bow(*(p.across if p.anim == 'sit' else (x, y, 90)), 0, False)
            return
        self.bow(x, y, {FRONT: 200, SIDE: -72, BACK: -20}[self.f] if not p.free else 60, 0, False)

    def rests(self, f, p, i):
        """The bow across him, and his thumb down the string, feeling for the place that will give."""
        A, down = 2 * self.arm, (0, 1, 2, 1)[i]
        if f == SIDE:
            p.across, p.hand, p.off = (6.6, -7, 0), (5.9 / A, (-.6 + 2.4 * down) / A), (8.6 / A, 4 / A)
        else:
            k = 1 if f == FRONT else -1
            p.across, p.hand, p.off = (0, -4.4, -90), ((-5 + 2.6 * down) * k / A, 4.2 / A), (6 * k / A, 6.4 / A)

    def laidhead(self, f, s, i):
        """His crest, flattened."""
        self.paste('.RRr.\nRRrrx\nRrrxx\nrrxxX\n.xxX.', 13.6 * s, -4, flip=s > 0)
        super().laidhead(f, s, i)

    def atop(self, f, s, i):
        self.bow(3 * s, 0, -90, 0, False)

    def strike(self, f, p, k):
        """The left arm holds the bow out, the right draws the string to the cheek."""
        super().strike(f, p, k)
        aim, at = {FRONT: (-90, (0, .95)), SIDE: (0, (1.4, 0)), BACK: (90, (0, -1.45))}[f]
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
    leg, chest, neck = 7, 8, 2
    stance, wide = 2, 3.5
    trousers, sleeve, fore, fist = ('stone', 0), ('stone', 1), ('stone', 1), ('timber', 3)
    gait = dict(stride=4, lift=1, bob=0, sway=0, lean=3, swing=3)
    fps = {'walk': 13, 'idle': 4}
    camps, cloth = ('sit', 'lie', 'yields'), ('madder', 2)
    dropped = {FRONT: ((9, 2, -6), (-9, 1, 188)), SIDE: ((9, 2, -2), (-8, 0, 176)), BACK: ((-9, 0, 186), (9, 1, -6))}
    blow, reach = 'twin', 10
    carry = {FRONT: (-1., .6, 250), SIDE: (-.3, .7, 200), BACK: (1., .6, -70)}
    heads = {FRONT: rows('''....RRr...
                            ..RRrrrr..
                            .RRrrrrrx.
                            .RrrkkkrxX
                            RrrkkkkkxX
                            RrkkkkkkkX
                            RrkwkkwkkX
                            rrxRrrxxxX
                            .xxrrxxXX.
                            ..XxxxXX..'''),
             SIDE: rows('''....RRrr...
                           ..RRrrrrr..
                           rRRrrrrrrr.
                           .xRrrrrrkkx
                           ..Rrrrrkkkk
                           ..rrrrxkkwk
                           ..rrrrxxkkk
                           ..xrrxxRrrx
                           ...xxxXxxX.
                           ...XxXXXX..'''),
             BACK: rows('''....RRr...
                           ..RRrrrr..
                           .RRrrrrrx.
                           .RrrrrrrxX
                           RRrrrrrrxX
                           RrrrxrrxxX
                           RrrrxrrxxX
                           rrrxxrxxXX
                           .xrrxxxXX.
                           ..xxxXXX..''')}
    faces = {FRONT: {'shut': [(3, 6, 'kkkk')], 'ouch': [(3, 6, 'kkkk')]}, SIDE: {'shut': [(9, 5, 'k')], 'ouch': [(9, 5, 'k')]}}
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
    key = {'w': (C('plaster', 4), C('plaster', 4)), **{c: C('madder', t) for t, c in enumerate('XxrRP')}}  # at night there is nothing of him but the eyes
    planted = (20, -6, -122)
    lies = '''.............................
              ......PRRr..................
              ....RRRrrrrr......edd........
              ...RRrrkkkrrxxJJJlkddJJ.ll...
              ..RRrkkkkkkrrxJJJJcJJJJlllll.
              .RRrrkkkkkkrxxJJJJgJJJJllllll
              .RrrrRrrrxxrxXJJJlcllll..ll.g
              rrrrxxrrxxxxXXjjJ.b.......g..
              rrxxxxxxxxXXXXdd.IIIL...g..gG'''

    def held(self, x, y, turn, p):
        sword(self, x, y, turn, 8)

    def second(self, x, y, turn, p):
        if p.anim == 'sit':
            self.limb([(x - 1, y - 1), (x + 1, y - 1)], 2, ('ash', 4))
        else:
            sword(self, x, y, turn, 8)

    def rests(self, f, p, i):
        """A blade over a stone, there and back. He is in no hurry."""
        A, on = 2 * self.arm, (0, 1.6, 3.2, 1.6)[i]
        if f == SIDE:
            p.hand, p.off, p.turn, p.level, p.offlevel = ((.5 + on) / A, 3.8 / A), (6.4 / A, 6 / A), 4, 2, 2
        else:
            k = 1 if f == FRONT else -1
            p.hand, p.off, p.turn = ((-6.4 + on) * k / A, 4.4 / A), (2.4 * k / A, 6.4 / A), 90 - 82 * k

    def atop(self, f, s, i):
        self.held(11 * s, 0, 186 if s > 0 else -6, self.p)
        self.fistat(11 * s, 0, True)

    def ease(self, f, anim, i):
        p = super().ease(f, anim, i)
        p.hip = (0, 1)
        p.offturn = {FRONT: -70, SIDE: 215, BACK: 250}[f]
        return p

    def under(self, f, p):
        s = p.i % 2 * (p.anim != 'sit')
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
    leg, chest, neck = 9, 8, 1
    stance, wide = 2, 4
    trousers, sleeve, fore, fist = ('wraith', 1), ('water', 4), ('wraith', 3), ('wraith', 4)
    key = {'A': C('water', 4), 'B': C('water', 3), 'E': C('water', 2), '4': (C('wraith', 4), C('wraith', 3)), '@': (C('wraith', 4), C('wraith', 4))}
    gait = dict(stride=0, lift=0, bob=0, sway=1, lean=2, swing=0)
    fps = {'walk': 7, 'idle': 3}
    blow, both, reach = 'overhead', -6, 14
    hover = 2
    trail = (C('wraith', 4), C('wraith', 2))
    carry = {FRONT: (-1.15, .35, 90, 2), SIDE: (1.15, .4, 88, 2), BACK: (1.15, .35, 90, 2)}
    heads = {FRONT: rows('''....443....
                            ...44332...
                            ..4433322..
                            ..4333222..
                            34433332221
                            .1111111110
                            ..0@000@0..
                            ..1000001..
                            ..1221211..
                            ...12211...
                            ....111....'''),
             SIDE: rows('''....443....
                           ...44332...
                           ..4433322..
                           ..4333222..
                           34433332221
                           .1111111110
                           ..11000@0..
                           ..11100011.
                           ...112221..
                           ...11221...
                           ....111....'''),
             BACK: rows('''....443....
                           ...44332...
                           ..4433322..
                           ..4333222..
                           34433332221
                           .1111111110
                           ..1111110..
                           ..2222111..
                           ..2222111..
                           ...22211...
                           ....211....''')}
    faces = {FRONT: {'shut': [(3, 6, '0'), (7, 6, '0')], 'roar': [(4, 9, 'kkk/kkk')], 'ouch': [(3, 6, '0'), (7, 6, '0'), (4, 9, 'kkk')]},
             SIDE: {'shut': [(7, 6, '0')], 'roar': [(6, 9, 'kkk/kk.')], 'ouch': [(7, 6, '0')]}}
    torso = {FRONT: '''.AABBBEE.
                       3ABBBBE21
                       33ABBE221
                       332EB2211
                       .332EB11.
                       .ccdLcbb.
                       .3322211.
                       .3232110.''',
             SIDE: '''.AABBE.
                      33ABBE1
                      333BE21
                      3332221
                      .33221.
                      .cddcL.
                      .332211
                      .322110''',
             BACK: '''.AABBBEE.
                      3AABBBE21
                      333222211
                      333222211
                      .3322211.
                      .cdddcbb.
                      .3322211.
                      .3232110.'''}
    wisps = '''.3232110.
               .3221210.
               .3221110.
               ..212110.
               ..21.110.
               ..1...10.
               ......0..'''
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
            self.paste([row if f != SIDE else row[1:8]], hip[0] + wave - drag, hip[1] + j, ring=0)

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
        shield(self, x, y, rx, 4.6)


from clay import Clay, Joint, Skin  # the imp and the iron demon are modelled, then painted, as the great beasts are


def smouldering(heat):
    """What is left of a fire: ash, lumps gone out, and one or two that have not yet."""
    def over(clay, cel, m, v):
        lump = noise(clay.h, clay.w, 3, 21)
        cel.fill(m & (lump > .62), 'cinder', (v > .1).astype(int) + (v > .5))
        live = m & (np.abs(lump - .6) < .05 + .06 * heat) & (v > -.2)
        cel.fill(live, 'ember', 2 + heat)
        cel.glow = np.where(live & (heat > 0), C('ember', 2 + heat), cel.glow)
    return over


def scorched(heat, seed):
    """A wing burnt through like a page: a red line still eats at its edge. `heat`: -1 it is out, 2 it flares."""
    def over(clay, cel, m, v):
        bare = clay.part < 0
        edge = m & (np.roll(bare, -1, 0) | np.roll(bare, -1, 1) | np.roll(bare, 1, 1))
        burns = edge & (np.mod(np.sin(np.floor((clay.x * .6 + clay.y) / 2.4) * 12.9 + seed) * 43.7, 1) < .4 + .2 * heat)
        if heat >= 0:
            cel.fill(burns, 'ember', 3 + (heat > 1))
            cel.glow = np.where(burns, C('ember', 3 + heat), cel.glow)
    return over


COAL = Skin('cinder', 0, (-.12, .3, .8), group='coal')
WEB = Skin('wine', 0, (-.1, .55), group='web')
FOLD = Skin('wine', 0, (2,), group='web')
WINGBONE = Skin('cinder', 0, (.0, .6), group='wingbone')
OLDHORN = Skin('ash', 0, (-.3, .1, .6), group='horn')
IMP_FACE = {FRONT: ['.23.32.', '2332332', 'e12221e', '1ee1ee1', '.12221.', '..121..'],
            SIDE: ['..333....', '.23333...', '2223333..', '222e1132.', '1221ee23.', '.12222223', '..112221.', '....11...']}
IMP_ROAR = {FRONT: ['.23.32.', '2332332', 'e12221e', '1ee1ee1', '.12221.', '.1bab1.', '..1b1..'],
            SIDE: ['..333....', '.23333...', '2223333..', '222e1132.', '1221ee23.', '.12222223', '..11bab1.', '...1bb1..', '....11...']}
IMP_HURT = {FRONT: ['.23.32.', '2332332', '2122212', '1ee1ee1', '.12221.', '..121..'],
            SIDE: ['..333....', '.23333...', '2223333..', '22211132.', '122eee23.', '.12222223', '..112221.', '....11...']}
ASHES = Skin('ash', 1, (-.2, .2, .6), group='ashes')
CRACKS = {FRONT: ['...b.', '.b.a.', '..aab', 'b.a..', '.ba..', '...b.'], SIDE: ['.b..', '..ab', 'ba..', '.ab.', '..b.'], BACK: ['.b...', '.ab..', '..a.b', '.bab.', 'b....']}
FIRE = [['..r..', '.rr..', '.roor', 'royor', 'royor', '.rrr.'],
        ['.....r.....', '..r..rr....', '..rr.ro..r.', '.r.roor.rr.', '.rrooorror.', '.rooyoooor.', 'rroyyyooorr', 'rooyywyyoor', 'rooywwwyoor', 'rooywwwyoor', '.rooywyyor.', '.rroooooor.', '...rrrrr...'],
        ['r...rr...', '.rrroor..', '..rooyor.', '.rroywyor', 'r.rooywor', '..rroyyor', '.r.rooor.', '....rrr..']]


class Imp(Foe):
    """A cinder that learnt to fly: charcoal cracked by its own fire, wings burnt through, two slits where it looks out."""
    wide, armw = 3, 2
    fps = {'walk': 11, 'idle': 7}
    hover = 5
    yaws = {FRONT: 1.36, SIDE: .3, BACK: -1.36}

    def frame(self, f, anim, i):
        self.f = f
        if anim == 'death' and i > 1:
            return self.ashes(3 - i)
        p = self.stance_of(f, anim, i)
        fire = p.pop('fire', None)
        clay = Clay(self.cell, self.cell, (self.cell // 2 - (f == SIDE), self.ground), self.yaws[f])
        self.build(clay, f, **p)
        cel = clay.paint()
        if fire:
            size, dx, dy = fire
            x, y, _ = clay.see(self.palm)
            art = FIRE[size]
            part = Cel(self.cell, self.cell)
            part.map(round(x) - len(art[0]) // 2 + dx, round(y) - len(art) // 2 + dy, art, {'r': (C('ember', 3), C('flame', 0)), 'o': (C('flame', 1), C('flame', 2)), 'y': (C('flame', 2), C('flame', 3)), 'w': (C('flame', 3), C('flame', 4))}, flip=f == BACK)
            part.outline()
            cel.put(part, 0, 0)
        return cel

    def build(self, clay, f, lift=0, hip=(0, 0), lean=.4, twist=0, flap=.35, sweep=0, fold=1, hands=((3, 6, 7), (3, 6, -7)), knees=(0, 0), nod=0, heat=0, face=IMP_FACE, tail=0):
        """`flap`: how high its wings are (radians), `fold`: how far open; `heat`: -1 its fire is out, 2 it flares."""
        side = f == SIDE
        limb = COAL.like(group=None)
        hips = Joint((hip[0], 9 + self.hover + lift, hip[1]))
        chest = hips.to(.8, 4.4, 0, pitch=-lean, yaw=twist)
        head = chest.to(3.2, 4.8, 0, pitch=lean * .8 - nod)
        for k in (1, -1):
            away = np.array((-np.sin(sweep) * np.cos(flap), np.sin(flap), k * np.cos(sweep) * np.cos(flap)))
            over = np.array((np.sin(sweep) * np.sin(flap), np.cos(flap), -k * np.cos(sweep) * np.sin(flap)))
            root = chest(-2.4, 1.6, 1.4 * k)
            at = lambda out, up: root + away * out * fold * (.8 if side else .9) + over * up
            wrist, tips = at(5, 5.4), [at(12.6, 4.4), at(10.6, -3.4), at(5, -7.6)]
            notch = [at(8.6, 1), at(6.6, -3)] if k > 0 else [at(9.4, .4), at(4.6, -.6)]
            clay.sheet([root, wrist, tips[0], notch[0], tips[1], notch[1], tips[2], at(2.6, -4), at(0, -5)], WEB.like(over=scorched(heat, 3 * k)))
            clay.limb([root, wrist, tips[0]], (1.3, 1, .5), WINGBONE, smooth=False)
            for t in tips[1:]:
                clay.limb([wrist, t], (.7, .5), FOLD)
        clay.limb([hips(-1.4, 0, 0), hips(-4, -3 + tail * .5, 0), hips(-6.6, -6, -tail), hips(-9.4, -5 + tail, tail)], (1.1, .9, .7, .5), limb)
        for n, k in enumerate((1, -1)):
            knee, foot = (np.maximum(hips(*at), (-99, .8, -99)) for at in ((2.6 + knees[n], -3.4, 3.2 * k), (-.8 + knees[n] * .4, -8.4, 1.9 * k)))
            clay.limb([hips(0, -.4, 1.7 * k), knee, foot], (1.7, 1.2, .6), limb)
            clay.face(knee, ['b.', '.b'], self.key(heat), near=2)
        clay.ball(hips.to(0, .4, 0), (2, 2.4, 2.2), COAL)
        clay.rock(chest, (3.2, 3.8, 3.7), COAL, 5, .8)
        clay.face(chest(-3.2, .5, 0) if f == BACK else chest(3.2, -1, 0), CRACKS[f], self.key(heat), near=3)
        self.skull(clay, head, f, heat, face)
        for n, k in enumerate((1, -1)):
            shoulder, hand = chest(-.2, 2.2, 3.4 * k), np.array(hands[n], float) + (hip[0], self.hover + lift, hip[1])
            elbow = shoulder * .5 + hand * .5 + (-2, -.2, 1.8 * k)
            clay.limb([shoulder, elbow, hand], (1.6, 1.1, 1), limb)
            for a in (-1, 1):
                clay.limb([hand, hand + (1.2, -1.9, a * 1.2)], (.8, .5), limb)
            clay.face(elbow, ['.b', 'b.'], self.key(heat), near=2)
            if n == 0:
                self.palm = hand

    def skull(self, clay, head, f, heat, face):
        side = f == SIDE
        for k in (1, -1):
            bends = ((-.6, 1.8, 1.8), (-2.4, 4, 3.8), (-5, 6, 4.8), (-6.4, 9.4, 4.2))
            if side:  # in profile the far one stands before the near one
                bends = ((-.4, 2, 1), (-3.4, 3.6, 1), (-6, 6, 1), (-6, 9.6, 1)) if k > 0 else ((1.6, 2, 1), (-.4, 4.6, 1), (-1.6, 7.4, 1), (-.4, 10.4, 1))
            clay.limb([head(a, b, c * k) for a, b, c in bends], (1.1, .95, .8, .4), OLDHORN)
        clay.rock(head, (2.6, 2.4, 3.2), COAL.like(group='head'), 9, .82)
        if f != BACK:
            clay.face(head(1.6 if side else 3, -.4, 0), face[f], self.key(heat), near=6, mid=(4, 4) if side else (3, 3))

    def ashes(self, heat):
        """It falls to ash all at once, its skull on top. `heat`: 1 there is fire in it yet, 0 a spark or two."""
        clay = Clay(self.cell, self.cell, (self.cell // 2 - 1, self.ground - 3), self.yaws[self.f])
        side = self.f == SIDE
        for k in (1, -1):  # its wings, burnt leather on the ground
            at = lambda fwd, u, out: (fwd - .75 * out, u, .7 * out * k) if side else (fwd, u, out * k)
            root, wrist, tip = at(-1, 2.4, 3), at(-3, 3 + heat, 7), at(-2, .8, 11.4)
            clay.sheet([root, wrist, tip, at(1, .8, 7.4), at(3.6, .2, 8), at(3, .8, 4)], WEB.like(over=scorched(heat - 1, k)))
            clay.limb([root, wrist, tip], (1, .9, .5), WINGBONE, smooth=False)
        clay.ball(Joint((-.6, .6, 0)), (7 if side else 6.6, 2.4 + heat * .6, 6.4), ASHES.like(over=smouldering(heat)))
        for at, size, seed in (((-3, 2.4 + heat, 2.4), 2.2, 3), ((-1.4, 3 + heat, -2.4), 2, 4)):
            clay.rock(Joint(at), (size, size, size), COAL.like(group=None), seed, .8)
        self.skull(clay, Joint((5 if side else 2.6, 3.6 + heat, .6)).to(0, 0, 0, roll=.3, pitch=-.1), self.f, heat - 1, IMP_HURT)
        return clay.paint()

    @staticmethod
    def key(heat):
        out = heat < 0
        return {'1': C('cinder', 0), '2': C('cinder', 1), '3': C('cinder', 2), 'b': C('cinder', 0) if out else (C('ember', 3 + (heat > 0)), C('ember', 4)), 'a': C('cinder', 0) if out else (C('flame', 1 + (heat > 1)), C('flame', 1 + heat)),
                'e': INK if out else (C('flame', 2 + (heat > 1)), C('flame', 3 + (heat > 1)))}

    def stance_of(self, f, anim, i):
        side = f == SIDE
        sweep = 1.0 if side else .2
        rest = ((1.6, 6, 6), (8, 8.6, -5)) if side else ((4, 8, 8), (4, 8, -8))
        if anim == 'idle':
            return dict(lift=(0, 1, 0, -1)[i], flap=(.45, .1, -.3, .1)[i], fold=(1, 1, .88, 1)[i], sweep=sweep, hands=rest, tail=(0, .6, 0, -.6)[i])
        if anim == 'walk':
            return dict(lift=(0, 1, .4, 0, 1, .4)[i], hip=(1, 0), lean=.8, flap=(.55, -.35, .1)[i % 3], sweep=sweep + .15, hands=((5, 7, 7), (5, 7, -7)), knees=(-3, -4), nod=-.1, tail=(0, .5, .2, 0, -.5, -.2)[i])
        if anim == 'windup':
            return [dict(lift=1, hip=(-1, 0), lean=.2, flap=.5, sweep=sweep, hands=((-1, 15, 7), (5, 8, -6)), heat=1, fire=(0, 0, -3)),
                    dict(lift=1, hip=(-2, 0), lean=0, twist=-.3, flap=.7, sweep=sweep, hands=((-2, 20, 7), (6, 9, -6)), heat=2, face=IMP_ROAR, fire=(1, -1, -6))][i]
        if anim == 'attack':
            return [dict(lift=-1, hip=(2, 0), lean=.55 if side else .8, twist=.4, flap=-.1, sweep=sweep, hands=((11, 8 if side else 7, 2), (0, 7, -6.6)), heat=2, face=IMP_ROAR, knees=(-4, -3), fire=(2, 1, 0)),
                    dict(lift=-2, hip=(3, 0), lean=.65 if side else .9, twist=.4, flap=-.4, sweep=sweep, hands=((12, 8 if side else 7, 2), (0, 7, -6.6)), heat=1, face=IMP_ROAR, knees=(-4, -3)),
                    dict(lift=-1, hip=(2, 0), lean=.6, twist=.2, flap=.1, sweep=sweep, hands=((8, 5, 4), (2, 6, -6.4)), heat=0, knees=(-2, -2))][i]
        thrown = dict(hip=(-2, 0), lean=-.2, twist=-.2, flap=.75, sweep=sweep + .3, fold=.8, hands=((5, 12, 7), (4, 10, -7)), nod=.1, knees=(2, 1), face=IMP_HURT)
        if anim == 'hurt':
            return thrown
        return [dict(thrown, lift=-1, heat=2), dict(lift=-8, hip=(-3, 0), lean=.9, flap=-.35, sweep=sweep + .4, hands=((6, 4, 5), (6, 4, -5)), knees=(1, 1), nod=-.3, face=IMP_HURT, tail=5)][i]


def burning(heat):
    """What is behind the plates: a coal's red at rest, a forge's yellow when it strikes, black once it is out (-1)."""
    def over(clay, cel, m, v):
        tone = (v > .1).astype(int) + (v > .6)
        if heat < 0:
            cel.fill(m, 'ink', 0)
            return
        cel.fill(m, 'flame' if heat else 'ember', tone + (heat - 1 if heat else 2))
        cel.glow = np.where(m, C('flame', 0) + np.clip(tone + heat, 0, 4), cel.glow)
    return over


def hemmed(clay, cel, m, v):
    """The rim of a plate, beaten bright where it looks up."""
    cel.shade(m & ~np.roll(m, 1, 0) & (v > .1), 1)


def plated(heat, tall=4.2, off=0, leak=.5, seed=0):
    """Hoops of iron riveted one over the other, and the fire that shows between two of them here and there."""
    def over(clay, cel, m, v):
        p, n = clay.own(m)
        u = p[..., 1] + 60 + off
        band = np.floor(u / tall)
        seam = m & np.roll(m, -1, 0) & (band != np.roll(band, -1, 0))
        cel.shade(m & np.roll(seam, 1, 0) & (v > -.05), 1)
        hemmed(clay, cel, m, v)
        along = np.where(np.abs(n[..., 0]) > np.abs(n[..., 2]), p[..., 2], p[..., 0] + 40) + 60
        cel.c = np.where(seam, C('blackiron', 0), cel.c)
        lit = seam & (np.mod(np.sin(np.floor(along / 4.6) * 12.9 + band * 4.7 + seed) * 43.7, 1) < leak) & (heat >= 0)
        cel.fill(lit, 'flame', max(0, heat))
        cel.glow = np.where(lit, C('flame', min(4, heat + 1)), cel.glow)
    return over


def knuckled(clay, cel, m, v):
    """A fist forged as a hammer's head is: one block, a groove round it."""
    hemmed(clay, cel, m, v)
    p, _ = clay.own(m)
    groove = m & (np.abs(p[..., 1] - .8) < .55)
    cel.shade(groove, -1)
    cel.shade(m & np.roll(groove, 1, 0) & ~groove & (v > 0), 1)


def struck(hot):
    """The same fist out of the fire: black at the wrist, its striking face yellow, its edges already cooling."""
    def over(clay, cel, m, v):
        p, _ = clay.own(m)
        rim = m & ~(move(m, 1, 0) & move(m, -1, 0) & move(m, 0, 1) & move(m, 0, -1))
        heat = np.floor((1.4 - p[..., 1]) / 2.3 + hot - 1 + (v > .3) * .5).astype(int) - rim
        cel.fill(m & (heat >= 0), 'ember', 3)
        cel.fill(m & (heat >= 1), 'flame', heat)
        cel.glow = np.where(m & (heat >= 0), C('flame', 0) + np.clip(heat, 0, 4), cel.glow)
    return over


ARMOUR = Skin('blackiron', 0, (-.36, .02, .44, .84), over=hemmed)
OLDBONE = Skin('ivory', 0, (-.2, .3, .8), group='horn')
SLIT = {FRONT: ['.34343432', '3kkkkkkk1', 'kbabkbabk', '3kkkkkkk1', '.3k32k21.', '.3k32k21.', '..33221..'],
        SIDE: ['.3432', '3kkkk', 'kkbab', '3kkkk', '.3k31', '.3k2.', '.332.']}
GRATE = {FRONT: ['.34343.', '3kkkkk1', '3kbkbk1', '3kbkbk1', '3kakak1', '3kakak1', '.11111.'],
         SIDE: ['.332', '3kk1', '3kb1', '3kb1', '3ka1', '3ka1', '.111']}


class Demon(Foe):
    """A furnace that was given arms: black plates riveted shut over what burns in it, and nobody inside."""
    cell, ground = 64, 54
    wide, armw = 8, 4  # what a sword hits
    fps = {'walk': 6, 'idle': 4}
    yaws = {FRONT: 1.3, SIDE: .35, BACK: -1.3}
    heaps = {'chest': ((-3, 6, -1), 0, 1.25), 'waist': ((-9, 3, 2), .3, .6), 'helm': ((11, 4.6, 5), .55, .1), 'pauldron0': ((-4, 3.6, 12), 1.2, 0), 'pauldron1': ((1, 3.4, -11), -1.3, 0),
             'fist0': ((7, 3.4, 12), .7, .3), 'fist1': ((11, 3.4, -7), -.6, .2), 'foot0': ((1, 2, 5), 0, 0), 'foot1': ((-1, 2, -5), 0, 0)}

    def frame(self, f, anim, i):
        p = self.stance_of(f, anim, i)
        arc = p.pop('arc', None)
        clay = Clay(self.cell, self.cell, (self.cell // 2 - (f == FRONT), self.ground - (4 if f == SIDE else 3) - round(3 * p.get('heap', 0))), self.yaws[f])
        self.build(clay, f, **p)
        cel = clay.paint()
        for at in self.studs:  # its rivets, on the plates one sees
            x, y, z = clay.see(at)
            x, y = round(x), round(y)
            if clay.part[y, x] >= 0 and clay.hand[y, x] < 0 and z > clay.z[y, x] - 1.2:
                cel.c[y, x] = C('blackiron', 4)
        if arc:  # the way the fists came down, still burning
            m, t = crescent(self.cell, *arc, 4)
            free = m & ~cel.a
            cel.c = np.where(free, np.where(t > .55, C('flame', 3), C('flame', 1)), cel.c)
            cel.glow = np.where(free, cel.c, cel.glow)
        return cel

    def build(self, clay, f, hip=(0, 0, 0), lean=.1, roll=0, twist=0, feet=((0, 0), (0, 0)), fists=((4, 8, 10.6), (4, 8, -10.6)), nod=0, look=0, heat=0, hot=0, draught=0, heap=0):
        """`heat`: how the fire in it burns, 0 to 2, -1 when it is out; `hot`: the same for its fists; `heap`: 1, the plates lie where they fell."""
        fire = Skin('ember', 1, over=burning(heat))
        self.studs = []

        def hoop(j, size, u, every):
            """Rivets round an egg, `u` up from its middle."""
            wide = math.sqrt(1 - (u / size[1]) ** 2)
            self.studs += [j(size[0] * wide * math.cos(t), u, size[2] * wide * math.sin(t)) for t in np.arange(0, 2 * math.pi, every)]

        def fell(name, j):
            if not heap:
                return j
            to, roll, pitch = self.heaps[name]
            return Joint(j.at * (1 - heap ** 2) + np.array(to) * heap ** 2, j.r @ Joint().to(0, 0, 0, roll=roll * heap, pitch=pitch * heap).r)

        root = Joint((hip[0], 0, hip[2]))
        hips = root.to(0, 8 + hip[1], 0, roll=roll * .5)
        stood = hips.to(0, 8.4, 0, pitch=-lean, yaw=twist, roll=roll * .5)
        chest, head = fell('chest', stood), fell('helm', stood.to(3.4, 11, 0, pitch=lean * .7 - nod, yaw=look))
        if not heap:
            clay.ball(hips.to(0, 1.8, 0), (5.6, 3, 6.4), fire)
        clay.ball(fell('waist', hips.to(0, -.6, 0)), (6.4, 3.2, 7), ARMOUR)
        clay.ball(chest, (7.6, 7.6, 8.6), ARMOUR.like(over=plated(heat, 4.6, 1.2, .45)))
        hoop(chest, (7.6, 7.6, 8.6), 4.5, .5)
        hoop(chest, (7.6, 7.6, 8.6), -4.6, .5)
        clay.ball(chest.to(1, 7.4, 0), (4.4, 2.6, 4.4), fire)
        clay.rock(head, (4.6, 5.2, 4.7), ARMOUR, 3, .84)
        for k in (1, -1):
            n = 0 if k > 0 else 1
            fwd, up = feet[n]
            clay.limb([head(-.5, 2.4, 3.6 * k), head(0, 3.2, 7 * k), head(.4, 6.4, 9 * k), head(1.4, 10, 8 * k)], (1.9, 1.7, 1.2, .5), OLDBONE)
            foot = fell('foot%d' % n, root.to(fwd - hip[0], 1.8 + up, 4.4 * k - hip[2], yaw=.15 * k))
            clay.rock(foot, (4.6, 2.2, 3.4), ARMOUR, 31 + n, .84)
            shoulder = stood.to(-.4, 4.2, 8.4 * k, roll=.2 * k)
            fist = np.array(fists[n], float) + (hip[0], 0, hip[2])
            elbow = np.array(shoulder.at) * .5 + fist * .5 + (-2.4, 0, 1.4 * k)
            aim = fist - elbow
            hand = fell('fist%d' % n, Joint(fist, Joint().to(0, 0, 0, yaw=.2 * k, pitch=np.arctan2(aim[0], -aim[1]) * .8).r))
            if not heap:
                knee = np.array(foot.at) * .5 + hips(2, -1, 4.2 * k) * .5
                clay.limb([knee, foot(-.8, 1.4, 0)], (3, 3.4), ARMOUR)
                clay.limb([shoulder.at, elbow, fist], (2.6, 2.3, 2.2), fire)
                clay.limb([elbow, elbow * .5 + fist * .5], (2.6, 3.3), ARMOUR)
            clay.ball(fell('pauldron%d' % n, shoulder), (4.9, 4.4, 4.4), ARMOUR.like(over=plated(heat, 3.2, .5, .25, n)))
            hoop(fell('pauldron%d' % n, shoulder), (4.9, 4.4, 4.4), -1.6, .7)
            clay.rock(hand, (3.9, 3.9, 3.7), ARMOUR.like(over=struck(hot) if hot else knuckled), 71 + n, .9)
        if f != BACK:
            key = lambda low: {'k': INK, '1': C('blackiron', 1), '2': C('blackiron', 2), '3': C('blackiron', 3), '4': C('blackiron', 4), 'b': (C('flame', low), C('flame', low + 1)) if low >= 0 else INK,
                               'a': (C('flame', low + 1), C('flame', low + 2)) if low >= 0 else INK}
            clay.face(head(4.6, .2, 0), SLIT[f], key(1 + heat if heat >= 0 else 0 if heap else -1), near=4)
            if not heap:
                clay.face(chest(7.4, -1, 0), GRATE[f], key(heat + draught if heat >= 0 else -1), near=4)

    def stance_of(self, f, anim, i):
        side = f == SIDE
        rest = lambda u=0, a=0, b=0: ((4 + a, 8 + u, 9 if side else 10.6), ((8 if side else 4) + b, 8.5 + u, -9 if side else -10.6))
        if anim == 'idle':  # a bellows' breath, and the fire takes it
            u = (0, -.5, -1, -.5)[i]
            return dict(hip=(0, u, 0), fists=rest(u), draught=(0, 0, 1, 1)[i])
        if anim == 'walk':
            go = i / 6 * 2 * np.pi
            c = np.cos(go)
            up = lambda a: max(0, np.sin(a)) * 3.2
            return dict(hip=(0, (0, -1.4, .8)[i % 3], (1 if i < 3 else -1) * (.3, .9, .7)[i % 3]), roll=(.07 if i < 3 else -.07), twist=-c * .16, lean=(.14, .22, .16)[i % 3],
                        feet=((4.4 * c, up(go + np.pi)), (-4.4 * c, up(go))), fists=rest(abs(c) * .8, -2.6 * c, 2.6 * c))
        if anim == 'windup':
            return [dict(hip=(0, -1.6, 0), lean=.24, fists=((3, 15, 9), (3, 15, -8)), heat=1, hot=1),
                    dict(hip=(-1, .8, 0), lean=-.16, fists=((-5 if side else -1, 33, 5), (-5 if side else -1, 33, -5)), heat=1, hot=2, nod=.12)][i]
        if anim == 'attack':
            x, y = self.cell / 2 - .5, self.ground - 24
            w = 8 if f == BACK else 4.6  # from behind, his back would hide them
            return [dict(hip=(1.5, -.6, 0), lean=.3, fists=((12, 15, w), (12, 15, -w)), heat=1, hot=2, arc=(x, y, 20, 122, -8) if side else None),
                    dict(hip=(2.5, -2.6, 0), lean=.5, fists=((15.4, 5, w), (15.4, 5, -w)), heat=1, hot=2, feet=((-2, 0), (-1, 0))),
                    dict(hip=(1.5, -1.6, 0), lean=.36, fists=((12, 6, w + 1), (12, 6, -w - 1)), hot=1, feet=((-2, 0), (-1, 0)))][i]
        if anim == 'hurt':
            return dict(hip=(-2, 0, 0), lean=-.26, twist=.2, nod=.25, fists=((2, 17, 11.4), (4, 15, -11.4)), draught=1, feet=((-1, 0), (2, 1)))
        return [dict(hip=(-2, .5, 0), lean=-.3, twist=.2, nod=.3, fists=((2, 19, 11.6), (4, 17, -11.6)), heat=1, feet=((-1, 0), (2, 1.5))),
                dict(hip=(0, -4.4, 0), lean=.4, nod=-.25, fists=((8, 4, 10), (9, 4, -10)), feet=((-3, 0), (-4, 0))),
                dict(hip=(0, -4.4, 0), lean=.3, heap=.7, heat=-1), dict(hip=(0, -4.4, 0), heap=1, heat=-1)][i]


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
    camps = ('sit', 'lie')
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
        if anim == 'sit':  # a boulder that breathes
            b = (0, .6, 1, .5)[i]
            return dict(hip=(0, -7 - .4 * b, 0), puff=b, lean=.9 - .03 * b, nod=.02 * b, face='shut' if i in (0, 3) else '', feet=((12, 0), (12, 0)), hands=((13, 4, 14), (13, 4, -14)),
                        lost={FRONT: ((-12, 3, 14), (-.7, 0, .7)), SIDE: ((-10, 3, -10), (-.98, 0, -.1)), BACK: ((-9, 3, 9), (-.7, 0, .7))}[f])
        if anim == 'lie':  # his chin on the ground between his hands, whatever grows on him uppermost
            return dict(hip=(-3, -7.4, 0), puff=1.2 * i, lean=1.24, nod=-.15, face='shut', feet=((3, 0), (3, 0)), hands=((12, 3, 9), (12, 3, -10)),
                        lost=((-6, 3, 18), (-.9, 0, .42)) if f != SIDE else ((-2, 3, 17), (-.98, 0, .1)))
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
        curls = anim == 'lie' and f == SIDE  # its face to us: from the side it was the heap it leaves
        clay = Clay(self.cell, self.cell, (self.cell // 2, self.ground - 1), {FRONT: np.pi / 2 - .2, SIDE: .75 * curls, BACK: -np.pi / 2 - .2}[f])
        troll(clay, FRONT if curls else f, **self.pose(f, anim, i))
        cel = clay.paint()
        if anim == 'attack' and i < 2:
            swoosh(self, cel, f, i, {SIDE: (3, 24, 33.6, (140, -20), (60, -28)), FRONT: (0, 24, 25.4, (120, 262), (200, 266)), BACK: (0, 24, 35.6, (15, 80), (40, 85))}[f])
        return cel


WHO = {'goblin': Goblin, 'skeleton': Skeleton, 'orc': Orc, 'goblin_digger': Digger, 'goblin_spear': Spear, 'pirate': Pirate,
       'pirate_gunner': Gunner, 'pirate_captain': Captain, 'boneknight': Boneknight, 'turncoat': Turncoat, 'turncoat_bowman': Bowman,
       'cutthroat': Cutthroat, 'hollow_guard': Hollow, 'imp': Imp, 'iron_demon': Demon, 'troll': Troll}
