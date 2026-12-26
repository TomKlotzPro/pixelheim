"""Who the foes are: heads, coats, arms and habits, sixteen of them. The body they move is foes.py."""
from foes import *


class Goblin(Foe):
    """All ears and nerve. He has your purse already, and hits you with it."""
    leg, chest, neck = 4, 5, 2
    stance, wide, arm = 2, 3, 2.7
    trousers = sleeve = fore = fist = ('leaf', 4)
    gait = dict(stride=3.5, lift=2, bob=1, hop=1, lean=2, swing=2)
    fps = {'walk': 14, 'idle': 5}
    blow, reach = 'overhead', 10
    carry = {FRONT: (-.75, .1, 205, 0), SIDE: (-.35, .1, 188, 2), BACK: (.75, .1, -20, 2)}
    neckx = 2
    lobe = 4                              # how high over the chin the ears are fixed
    ears = {'up': '''55.....
                     .555...
                     .4t555.
                     ..4tt55
                     ...4stt
                     ....444''',
            'flat': '''.......
                     5555...
                     .455555
                     ..4tttt
                     ...44st
                     .....44''',
            'down': '''.......
                     ...5555
                     .555tt5
                     55tsst4
                     4444444
                     44.....'''}
    ear = {'up': '''4.......
                   554.....
                   .5t54...
                   .4sst55.
                   ..4stt44
                   ....4443''',
           'flat': '''........
                   55......
                   .55555..
                   .4sttt55
                   ..44stt4
                   ....4443''',
           'down': '''....4555
                   .555ttt4
                   55sstt43
                   4ts4443.
                   344.....
                   3.......'''}
    heads = {FRONT: rows('''...5555...
                            .55544443.
                            5554444433
                            5224444223
                            4wk2442wk3
                            4wk4554wk3
                            4444554433
                            kwwwwwwwwk
                            .kwwgwwwk.
                            ..kkkkkk..'''),
             SIDE: rows('''...5555......
                           .555444443...
                           5554444444...
                           5444444224...
                           544444wwk44..
                           444444wwk4554
                           4444444445543
                           .44kwwwwwwk3.
                           .433kwwgwk...
                           ..333kkkk....'''),
             BACK: rows('''...5555...
                           .55544443.
                           5554444433
                           5544444433
                           5444444433
                           4444444333
                           4444443333
                           4444433332
                           .33333322.
                           ..322222..''')}
    faces = {FRONT: {'shut': [(1, 4, '44/kk'), (7, 4, '44/kk')], 'left': [(1, 4, 'kw/kw'), (7, 4, 'kw/kw')],
                     'ouch': [(1, 3, 'k4/4k/k4'), (7, 3, '4k/k4/4k'), (0, 7, '4kkkkkkkk3/.krrrrrrk./..kkkkkk..')],
                     'roar': [(1, 3, '42/wk/wk'), (7, 3, '24/kw/kw'), (0, 6, '4kkkkkkkk3/kwwwgwwwwk/kxrrrrrrxk/.kwwwwwwk./..kkkkkk..')]},
             SIDE: {'shut': [(6, 4, '444/kkk')],
                    'ouch': [(6, 3, '44k/4k4/44k'), (3, 7, '4kkkkkkk3/3krrrrk../.3kkkk..')],
                    'roar': [(3, 6, '4kkkkkk4'), (3, 7, 'kwwwwgwk3/kxrrrrrk./3kwwwwk../.3kkkk..')]}}
    torso = {FRONT: '''.rRRrrx.
                       xxxxxxXX
                       xxxxxxXX
                       ddgdddcc
                       xxxxxXXX
                       x.xX.X.X''',
             SIDE: '''.rRrr.
                      xxxxX.
                      xxxxXX
                      dddgdc
                      xxxxXX
                      x.xX.X''',
             BACK: '''rRRrrrrx
                      xxxxxxXX
                      xxxxxxXX
                      ddddddcc
                      xxxxxXXX
                      x.Xx.X.X'''}
    tail = ['''RR....
               .rrrRR
               ..xxrr''', '''......
               RrrrRR
               .xxxrr''']
    lies = '''.5.........................
              .55.................dcc....
              .455.5554..........dddc....
              ..4t5444443.xxxx4444cc..e..
              ...4t44k4k4rrxxxXX433..eedd
              ...55444k44RrxdxXX4444.egdc
              .5555444k4krrxgxX..444dddcc
              55tt44kwwk44.44xXX..dcccccb
              4444..4kk34.4443....cc.gcb.'''

    def held(self, x, y, turn, p):
        """The purse, by the neck. There is a hole in it, and a coin on its way out."""
        self.tool(x, y, turn, [('ball', 10.8, .8, 1.5, 'flame', (4, 3, 2)), ('poly', [(-2.6, -2), (-2, 0), (-2.6, 2), (0, .8), (0, -.8)], 'timber', 4),
                               ('poly', [(1, -1), (4, -3.4), (6, -4), (6, 4), (4, 3.4), (1, 1)], 'timber', 3), ('ball', 6.4, 0, 4, 'timber', (5, 3, 2)),
                               ('line', 2.5, 5, 1.4, 1, 'timber', 2), ('line', 2.5, 4.4, -1.2, 1, 'timber', 2), ('line', 1, 1, 0, 3, 'red', 3)])

    def flap(self, p):
        """The ears come after the rest of him."""
        if p.anim == 'walk':
            return ('flat', 'up', 'down')[p.i % 3]
        if p.anim == 'idle':
            return ('up', 'up', 'flat', 'up')[p.i]
        return 'down' if p.anim in ('hurt', 'death', 'attack') else 'up'

    def idle(self, f, p, i):
        """His eyes do not stay where they are."""
        super().idle(f, p, i)
        if i == 2:
            p.face = 'left'

    def head(self, f, p, x, y):
        w = self.flap(p)
        if f == SIDE:
            super().head(f, p, x + 1.5, y)
            self.paste(self.ear[w], x - 5.5, y - self.lobe)
            return
        self.paste(self.ears[w], x - 7, y - self.lobe)
        self.paste(self.ears[w], x + 7, y - self.lobe, flip=True, by=-1)
        super().head(f, p, x, y)

    def mid(self, f, p):
        if f == SIDE:
            self.paste(self.tail[p.i % 2], self.top[0] - 5, self.top[1] + 1 - (p.i % 2))

    def flourish(self, f, p):
        super().flourish(f, p)
        if p.hit:
            a = math.radians(p.turn)
            for dx, dy in ((-3, -5), (2, -7), (5, -3)):
                x, y = self.px(self.hand[0] + 6 * math.cos(a) + dx, self.hand[1] - 6 * math.sin(a) + dy)
                self.cel.rect(int(x), int(y), int(x) + 1, int(y) + 1, C('flame', 2))
                self.cel.dot(int(x), int(y), C('flame', 3))


class Digger(Goblin):
    """Came up in the wrong garden. The candle is his whole lighting, and he keeps an eye on it."""
    skin = 'pine'
    trousers, sleeve, fore, fist = ('timber', 1), ('pine', 4), ('pine', 4), ('pine', 4)
    neck = 1
    fps = {'walk': 11}
    both, reach = 5, 13
    gait = dict(stride=3, lift=1, bob=1, lean=2, swing=1)
    carry = {FRONT: (-1.35, .3, 108, 1), SIDE: (.2, .5, 145, 2), BACK: (1.35, .3, 72, 2)}
    heads = {FRONT: rows('''..LLIIij..
                            .LLIIIiij.
                            LLIIIIiijj
                            LIIIIIiijJ
                            JjjjjjjjJJ
                            4wk4554kw3
                            4wk4554kw3
                            4444554433
                            .43kkwk33.
                            ..433332..'''),
             SIDE: rows('''..LLIIij.....
                           .LLIIIiij....
                           LLIIIIiijj...
                           LIIIIIiijJ...
                           JjjjjjjjJJJ..
                           444444wwk44..
                           444444wwk4554
                           4444444445543
                           .444433kkwk3.
                           ..4333332....'''),
             BACK: rows('''..LLIIij..
                           .LLIIIiij.
                           LLIIIIiijj
                           LIIIIIiijJ
                           JjjjjjjjJJ
                           4444444433
                           4444444333
                           4444443333
                           .44433332.
                           ..322222..''')}
    faces = {FRONT: {'shut': [(1, 5, '44/kk'), (7, 5, '44/kk')], 'left': [(1, 5, 'wk/ww'), (7, 5, 'kw/ww')],
                     'ouch': [(1, 5, '4k/k4'), (7, 5, 'k4/4k'), (2, 8, 'kkkkkk/.krrk.')],
                     'roar': [(1, 8, 'kwkkkkwk/kxrrrrxk/.kkkkkk.')]},
             SIDE: {'shut': [(6, 5, '444/kkk')], 'ouch': [(6, 5, '44k/kk4'), (5, 8, 'kkkkk')],
                    'roar': [(5, 8, 'kwkkkwk/kxrrrk./3kkkk..')]}}
    torso = {FRONT: '''.44kk43.
                       ed4443dc
                       ed4433dc
                       ed4433cc
                       ddcggccb
                       b.cb.b.b''',
             SIDE: '''.4443.
                      eddd4.
                      edddc4
                      eddccc
                      ddcgcb
                      bb.b.b''',
             BACK: '''.dddddc.
                      eedddddc
                      eedddccc
                      edddcccc
                      ddcccccb
                      b.bb.b.b'''}
    candle = {0: '''.+.
                    .*.
                    .w.
                    WwV
                    W.V''', 1: '''+..
                    .*.
                    .w.
                    WwV
                    W.V'''}
    planted = (15, -10, -86)
    lies = '''..........ff..........
              .........kddc.........
              .....LLIIiik..........
              ....LLIIIIiijj........
              ....LIIIIIIiijJ.......
              ...IIIIIIiiiijjJ......
              ..dcJjjjjjjjjJJdcc....
              .ddccckkkkkkkkccccc...
              dddcccccccccccccccbb..
              .bbbbbbbbbbbbbbbbbb...'''

    def held(self, x, y, turn, p):
        self.tool(x, y, turn, [('line', -5, 7, 0, 1, 'timber', 4), ('poly', [(6, -2), (10, -2), (12, 0), (10, 2), (6, 2)], 'stone', 3),
                               ('poly', [(-6.5, -1.7), (-5.5, -1.7), (-5.5, 1.7), (-6.5, 1.7)], 'timber', 4)])

    def head(self, f, p, x, y):
        w = self.flap(p)
        if f == SIDE:
            Foe.head(self, f, p, x + 1.5, y)
            self.paste(self.ear[w], x - 5.5, y - 1)
        else:
            self.paste(self.ears[w], x - 7, y - 1)
            self.paste(self.ears[w], x + 7, y - 1, flip=True, by=-1)
            self.paste('.RrR\nrrrx\nxxxX', x + 2.5, y - 9)
            Foe.head(self, f, p, x, y)
        if f == SIDE:
            self.paste('RR..\nrrrr\n.xxx', x - 2.5, y - 9)
        self.paste(self.candle[p.i % 2], x - 1.5 if f != SIDE else x + .5, y - 8)

    mid = Foe.mid

    flourish = Foe.flourish


class Spear(Goblin):
    """The helmet is a size too large. He charges where it points."""
    cell, ground = 64, 54
    skin = 'pine'
    trousers = sleeve = fore = fist = ('pine', 4)
    fps = {'walk': 13}
    blow, both, reach = 'thrust', 5, 15
    key = {'A': C('water', 5), 'B': C('water', 4), 'C': C('water', 3), 'E': C('water', 2)}
    neck = 1
    tweak = {(FRONT, 0): dict(hand=(-.4, -.3), turn=-70, off=(.3, .2), short=.9, level=1, offlevel=1),
             (FRONT, 1): dict(hip=(0, 0), head=(1, -1), hand=(-.7, -.7), turn=-60, off=(.3, .1), short=1.1, level=1, offlevel=1),
             (FRONT, 2): dict(hand=(-.1, .5), turn=-89, short=.75, level=1, offlevel=1),
             (FRONT, 3): dict(hand=(0, .55), turn=-90, short=.66, level=1, offlevel=1),
             (FRONT, 4): dict(hand=(-.2, .3), turn=-88, level=1, offlevel=1),
             (BACK, 0): dict(hand=(.6, .3), turn=56, off=(-.3, .3), level=0, offlevel=0),
             (BACK, 1): dict(chest=(-1, 0), hand=(.35, .5), turn=42, off=(-.6, .6), level=0, offlevel=0)}
    gait = dict(stride=3.5, lift=2, bob=1, hop=1, lean=2, swing=1)
    carry = {FRONT: (-1.45, .75, 90, 2), SIDE: (.1, .45, 24, 2), BACK: (1.45, .75, 90, 2)}
    idle = Foe.idle
    heads = {FRONT: rows('''...AABB...
                            .AAABBBCC.
                            AAABBBBCCC
                            AABBBBBCCE
                            gGGGggggyy
                            qgggyyyyyq
                            4444554433
                            4445555433
                            .kwwwwwwk.
                            ..krRRrk..'''),
             SIDE: rows('''...AABB......
                           .AAABBBCC....
                           AAABBBBCCC...
                           AABBBBBBCCE..
                           gGGGggggggyy.
                           qgggyyyyyyyyq
                           44444444444554
                           44444444455543
                           .4433kwwwwwk3.
                           ..433.krRRk...'''),
             BACK: rows('''...AABB...
                           .AAABBBCC.
                           AAABBBBCCC
                           AABBBBBCCE
                           gGGGggggyy
                           qgggyyyyyq
                           4444444433
                           4444443333
                           .44433332.
                           ..322222..''')}
    faces = {FRONT: {'roar': [(1, 8, 'kwwwwwwk/kxrRRrxk/.kwwwwk.')], 'ouch': [(1, 8, '3kkkkkk3/.krrrrk.')]},
             SIDE: {'roar': [(5, 8, 'kwwwwwk3/kxrRRrk./3kwwwk..')], 'ouch': [(5, 8, '3kkkkkk3/.krrrk..')]}}
    torso = {FRONT: '''.544443.
                       54544433
                       44444433
                       ddgdddcc
                       rrrrrxxx
                       r.rx.x.x''',
             SIDE: '''.5444.
                      54444.
                      544433
                      dddgdc
                      rrrrxx
                      r.rx.x''',
             BACK: '''.544443.
                      54444433
                      44444333
                      ddddddcc
                      rrrrrxxx
                      r.xr.x.x'''}
    planted = (17, -15, -80)
    lies = '''....RRRr....................
              ...Rr.rrr...................
              ......AABB..................
              ....AAABBBCC................
              ...AAABBBBCCC...............
              ...AABBBBBCCE............44.
              ..gGGGGggggyyy.5444rrr..4443
              .55.4444444433544443rrxx4433
              54444k44k443344444433rxx.44.
              4444.4rrrk333444443333x44433
              ......4433....443..33....33.'''

    def ease(self, f, anim, i):
        """In one hand while nothing happens; both when he means it."""
        p = super().ease(f, anim, i)
        p.free = f != SIDE and anim in ('idle', 'walk')
        return p

    def held(self, x, y, turn, p):
        """Coming at us, the point is the near end: larger. The shaft goes over his shoulder, then behind him."""
        near = self.f == FRONT and p.anim in ('windup', 'attack')
        w = 2.8 if near else 1.6
        tail = -9 if not near else -13 if p.anim == 'windup' else -2
        self.tool(x, y, turn, [('line', tail, 11, 0, 1 + near, 'timber', 4), ('line', 8.5 - near, 11, 0, 2 + near, 'red', 2),
                               ('poly', [(11, -w), (13, -w), (17 + near, 0), (13, w), (11, w)], 'stone', 4)])

    def head(self, f, p, x, y):
        plume = '''RRR.....
                   .rrRRRR.
                   ..rrrrRR
                   ...xx.rr''' if p.i % 2 == 0 else '''..RRRRR.
                   RRrrrrRR
                   .xx..xrr'''
        w = self.flap(p)
        if f == SIDE:
            self.paste(plume, x - 4, y - 8)
            Foe.head(self, f, p, x + 1.5, y)
            self.paste(self.ear[w], x - 5.5, y)
        else:
            self.paste(self.ears[w], x - 7, y - 1)
            self.paste(self.ears[w], x + 7, y - 1, flip=True, by=-1)
            Foe.head(self, f, p, x, y)
            self.paste('.RR.\nRRrr\nRrrx\n.rx.' if f == FRONT else '.RR.\nRRrr\nRrrx\nrrxx\nrrx.\n.x..', x, y - 8 + 2 * (f == BACK))

    mid = Foe.mid

    flourish = Foe.flourish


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


class Orc(Foe):
    """Broad. He roars so hard that his helmet leaves him."""
    cell, ground = 64, 54
    skin = 'pine'
    leg, chest, neck = 5, 10, 4
    stance, wide, arm = 4, 7, 5
    legw, armw = 4, 4
    trousers, sleeve, fore, fist = ('timber', 2), ('pine', 3), ('pine', 3), ('pine', 4)
    gait = dict(stride=4, lift=4, bob=1, stamp=1, sway=1, lean=2, swing=1)
    fps = {'walk': 7, 'idle': 3}
    blow, reach = 'overhead', 15
    carry = {FRONT: (-.95, .8, 130, 2), SIDE: (.1, .4, 142, 1), BACK: (.95, .8, 50, 2)}
    neckx, near = 4, -3
    chin = True
    helm = '''....jIiJ....
              ..jjjIiJJl..
              .jjjjIiJJJl.
              .jjjjIiJJJl.
              IIIIIiiiiijj
              KkkkkkkkkkkK'''
    heads = {FRONT: rows('''..54444443..
                            .5444444433.
                            544444444433
                            522444444223
                            54wk4554kw43
                            44kk5445kk33
                            445433334543
                            5w4kkkkkk4w4
                            5wwkwkkwkww4
                            4wwkrrrrkww3
                            .44kkkkkk43.
                            ..34444433..'''),
             SIDE: rows('''..54444443...
                           .5444444443..
                           54444444443..
                           54444444224..
                           544444444wk4.
                           4444444444k554
                           44444444433554
                           4433443kkkkk3.
                           .433ww3kwkkwk.
                           .3333wkrrrwk..
                           ..333333kkk...
                           ....33332.....'''),
             BACK: rows('''..54444443..
                           .5444444433.
                           544444444433
                           544444444433
                           544444444433
                           444444444433
                           444444444333
                           444444443333
                           344444433332
                           333333333322
                           .3333333222.
                           ...333222...''')}
    faces = {FRONT: {'shut': [(2, 4, '44'), (8, 4, '44')],
                     'ouch': [(2, 3, 'k4/4k/k4'), (8, 3, '4k/k4/4k')],
                     'roar': [(1, 3, '4k44444k44/44k4554k43/4kk5445kk3'), (0, 6, '4kkkkkkkkkk3/wkwwkkkkwwkw/wwkxxxxxxkww/3wkxrRRrxkw2/.kkrRRRRrkk./.3kwkrrkwk2./..3kkkkkk2..')]},
             SIDE: {'shut': [(9, 4, '44')], 'ouch': [(8, 3, '4k4/k44/4k4')],
                    'roar': [(8, 3, 'k44/4kk/44k'), (6, 6, '4kkkkkk4/kwkkkkwk/kxxxxxxk/wkrRRRk./wwkrRRk./3kwkkwk./.3kkkk..')]}}
    torso = {FRONT: '''....333333....
                       ..5444444433..
                       .544444444433.
                       54444444444333
                       44444444444333
                       .444444444333.
                       .444444443333.
                       .cddccccccbba.
                       .ccddLIicccba.
                       ..bccLjibbba..
                       ..bbbbbaaaa...''',
             SIDE: '''....3333......
                      ..54444443....
                      .5444444444...
                      544444444443..
                      5444444444443.
                      54444444444433
                      54444444444433
                      .4444444444433
                      .cdddccccLibbb
                      .ccddddcccibba
                      ..bccccbbbbba.
                      ...bbbbbaaaa..''',
             BACK: '''....333333....
                      ..5444444433..
                      .544444444433.
                      54444443444333
                      54444443444333
                      .444444344333.
                      .444444443333.
                      .cddccccccbba.
                      .cccddcccccba.
                      ..bccccbbbba..
                      ..bbbbbaaaa...'''}
    planted = (18, -13, -76)
    lies = '''...............................
              .....jIi.......................
              ...jjjIiJ...44444..............
              ..jjjjIiJJ5444444443...........
              .IIIIiiij544444444443....dd....
              .........54444444444433.dddc.dd
              ....5444354444444444433.dddcddd
              ...5444444cdddcccccccbbbccccddc
              ..34k4k443ccddcLIicccbbbbb.ddcc
              ..544k44443ccccLJibbbb3bbbbbccb
              ..5k4k444434444443333333.bbb.bb
              ..wkrrkw33.44433..333..........
              ...3rr3........................'''

    def foot(self, f, x, y, near):
        if f == SIDE:
            self.paste('dddcc.\nccccbb', x + 1, y, by=-(not near))
        else:
            self.paste('ddcb\nccbb', x, y)

    def held(self, x, y, turn, p):
        s = 1 if self.f != BACK else -1
        s = -s if 90 < turn % 360 < 270 else s
        self.tool(x, y, turn, [('line', -5, 13, 0, 2, 'timber', 3),
                               ('poly', [(6, -1 * s), (4, -5 * s), (8, -7 * s), (13, -5 * s), (11, -1 * s)], 'stone', 3),
                               ('poly', [(4, -5 * s), (8, -7 * s), (13, -5 * s), (8, -6 * s)], 'stone', 5),
                               ('poly', [(8, 1 * s), (9, 4 * s), (10, 1 * s)], 'stone', 2)])

    def arms(self, a, j, b, right):
        super().arms(a, j, b, right)
        self.limb([(b[0] + (j[0] - b[0]) * .35, b[1] + (j[1] - b[1]) * .35)] * 2, 4, ('timber', 2), 0)
        self.ball(a[0], a[1] - .5, 3.6, 3, 'stone', (4, 3, 2) if right or self.f != SIDE else (3, 2, 1))

    def head(self, f, p, x, y):
        if f != SIDE:
            self.paste('5...\n454.\n4tt4\n.444', x - 7, y - 5)
            self.paste('...4\n.343\n4tt3\n333.', x + 7, y - 5)
        super().head(f, p, x + (1 if f == SIDE else 0), y)
        if f == SIDE:
            self.paste('4...\n454.\n.4tt\n..44', x - 2.5, y - 5)
        up, side = 0, 0
        if p.anim == 'windup':
            up, side = 3 + 2 * p.i, 1
        elif p.anim == 'attack':
            up, side = [6, 3, 1][p.i], [-1, -1, 0][p.i]
        elif p.anim in ('hurt', 'death'):
            up, side = 4, -2
        elif p.anim == 'walk':
            up = int(p.i % 3 == 2)
        elif p.i == 2:  # it slips over his eyes
            up = -2
        self.paste('.kk.kk.\nkkkkkkk', x - (f == SIDE), y - len(self.heads[f]) + 1)
        self.paste(self.helm, x + side, y - 8 - up)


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


def edged(clay, cel, m, v):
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
        edged(clay, cel, m, v)
        along = np.where(np.abs(n[..., 0]) > np.abs(n[..., 2]), p[..., 2], p[..., 0] + 40) + 60
        cel.c = np.where(seam, C('blackiron', 0), cel.c)
        lit = seam & (np.mod(np.sin(np.floor(along / 4.6) * 12.9 + band * 4.7 + seed) * 43.7, 1) < leak) & (heat >= 0)
        cel.fill(lit, 'flame', max(0, heat))
        cel.glow = np.where(lit, C('flame', min(4, heat + 1)), cel.glow)
    return over


def knuckled(clay, cel, m, v):
    """A fist forged as a hammer's head is: one block, a groove round it."""
    edged(clay, cel, m, v)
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


IRON = Skin('blackiron', 0, (-.36, .02, .44, .84), over=edged)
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
        clay.ball(fell('waist', hips.to(0, -.6, 0)), (6.4, 3.2, 7), IRON)
        clay.ball(chest, (7.6, 7.6, 8.6), IRON.like(over=plated(heat, 4.6, 1.2, .45)))
        hoop(chest, (7.6, 7.6, 8.6), 4.5, .5)
        hoop(chest, (7.6, 7.6, 8.6), -4.6, .5)
        clay.ball(chest.to(1, 7.4, 0), (4.4, 2.6, 4.4), fire)
        clay.rock(head, (4.6, 5.2, 4.7), IRON, 3, .84)
        for k in (1, -1):
            n = 0 if k > 0 else 1
            fwd, up = feet[n]
            clay.limb([head(-.5, 2.4, 3.6 * k), head(0, 3.2, 7 * k), head(.4, 6.4, 9 * k), head(1.4, 10, 8 * k)], (1.9, 1.7, 1.2, .5), OLDBONE)
            foot = fell('foot%d' % n, root.to(fwd - hip[0], 1.8 + up, 4.4 * k - hip[2], yaw=.15 * k))
            clay.rock(foot, (4.6, 2.2, 3.4), IRON, 31 + n, .84)
            shoulder = stood.to(-.4, 4.2, 8.4 * k, roll=.2 * k)
            fist = np.array(fists[n], float) + (hip[0], 0, hip[2])
            elbow = np.array(shoulder.at) * .5 + fist * .5 + (-2.4, 0, 1.4 * k)
            aim = fist - elbow
            hand = fell('fist%d' % n, Joint(fist, Joint().to(0, 0, 0, yaw=.2 * k, pitch=np.arctan2(aim[0], -aim[1]) * .8).r))
            if not heap:
                knee = np.array(foot.at) * .5 + hips(2, -1, 4.2 * k) * .5
                clay.limb([knee, foot(-.8, 1.4, 0)], (3, 3.4), IRON)
                clay.limb([shoulder.at, elbow, fist], (2.6, 2.3, 2.2), fire)
                clay.limb([elbow, elbow * .5 + fist * .5], (2.6, 3.3), IRON)
            clay.ball(fell('pauldron%d' % n, shoulder), (4.9, 4.4, 4.4), IRON.like(over=plated(heat, 3.2, .5, .25, n)))
            hoop(fell('pauldron%d' % n, shoulder), (4.9, 4.4, 4.4), -1.6, .7)
            clay.rock(hand, (3.9, 3.9, 3.7), IRON.like(over=struck(hot) if hot else knuckled), 71 + n, .9)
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


class Troll(Foe):
    """He mends himself, badly, with red thread."""
    cell, ground = 80, 66
    skin = 'thatch'
    leg, chest, neck = 7, 17, 5
    stance, wide, arm = 6, 10, 8
    legw, armw = 6, 6
    trousers, sleeve, fore, fist = ('thatch', 3), ('thatch', 3), ('thatch', 3), ('thatch', 3)
    gait = dict(stride=5, lift=3, bob=1, sway=2, lean=3, swing=3)
    fps = {'walk': 6, 'idle': 3}
    blow, reach = 'overhead', 24
    sweep = 6
    tweak = {(FRONT, 1): dict(hand=(-.4, -1.), turn=135), (BACK, 1): dict(hand=(.4, -1.), turn=45), (SIDE, 3): dict(hand=(.85, .4))}
    carry = {FRONT: (-.95, .8, -62, 2), SIDE: (-.3, .85, 212, 0), BACK: (.95, .8, -62, 2)}
    rest_off = {FRONT: (.95, .8), SIDE: (.6, .8), BACK: (-.95, .8)}
    neckx, near = 5, -2
    heads = {FRONT: rows('''..rR............Rr..
                            .rRR.bbcccccbb..xRr.
                            .rRrbccdccccccbbxrr.
                            .xrrccdcccccbcccrrx.
                            ..xrcdcccbccccbcrx..
                            ....cccbcccbccbbb...
                            4..bccb4bcb4bccbbb.3
                            454bcb4444444bcb4343
                            4tt44bwk4554kw4b4tt3
                            .4tt44ww4554ww43tt3.
                            ..4445445544543333..
                            ....45454555433.....
                            ....44455555533.....
                            ....43345554333.....
                            ....4wkkkkkkkw3.....
                            ....3wwkkkkkww2.....
                            .....333rrr322......'''),
             SIDE: rows('''....rR..........
                           ...rRR.bbccbb...
                           ...rRrbccdcccb..
                           ...xrrccdccccbb.
                           ....xrcdcccbccb.
                           ...bcccccbcccbb.
                           ..bcccccbccb44..
                           .4.bccbcccb4444.
                           .454ccbccb4wwk4..
                           .4tt4cb444444k4554
                           ..4tt4444444445555
                           ...443444444455554
                           .....434444444554.
                           .....3444444443...
                           .....334wkkkkkk...
                           ......33wwkkkr....
                           .......333333.....'''),
             BACK: rows('''..rR............Rr..
                           .rRR.bbcccccbb..xRr.
                           .rRrbccdccccccbbxrr.
                           .xrrccdcccccbcccrrx.
                           ..xrcdcccbccccbcrx..
                           ....cccbcccbccbbb...
                           4..bcccccbccccbbbb.3
                           454bccdccbccbccbb343
                           4334bcdcccbcccbbb333
                           .443bccdccbccbcbb33.
                           ..44bbccccbccbbb33..
                           ....bcbccbccbcb.....
                           ....b.bccbccb.b.....
                           .....4b33b33b3......
                           .....44443333.......
                           .....44433332.......
                           ......333322........''')}
    faces = {FRONT: {'shut': [(6, 8, '44/kk'), (12, 8, '44/kk')], 'ouch': [(6, 7, 'k4/4k/k4'), (12, 7, '4k/k4/4k')],
                     'roar': [(5, 7, 'kk44444kk'), (4, 13, 'kkkkkkkkkkk/kwkkkkkkkwk/kwxrrRrrxwk/3kxrRRRrxk2/.kwkrrrkwk./..kkkkkkk..')]},
             SIDE: {'shut': [(11, 8, '44/kk')], 'ouch': [(11, 7, '4k/k4/4k')],
                    'roar': [(10, 7, 'kkk'), (7, 13, 'kkkkkkkk/kwkkkkwk/kwxrrrk./3kxrRk../.kwkkwk./..kkkk..')]}}
    torso = {FRONT: '''......333333333.......
                       ...544444444444333....
                       ..54444444444444333...
                       .5444444444444444333..
                       .5444444444444444333..
                       544444444444444444333
                       544444444444444444333.
                       544444r44r44r444444333
                       54444rrrrrrrrr44444333
                       544444r44r44r444444333
                       544444444444444444333.
                       .44444444433444444333.
                       .4444444444444444333..
                       ..44444444444444333...
                       ..rrRrrrrrrrrrrrrxx...
                       ..rrrrrrRrrrrrxxxxX...
                       ...rrxrrrrxrrxxxXX....
                       ...rr..rrrx..xxxX.....
                       .......rxx............''',
             SIDE: '''.....33333......
                      ...544444443....
                      ..54444444443...
                      ..544444444443..
                      .54444444444443.
                      .544444444444443
                      .5444444444r4r43
                      .54444444rrrrrr3
                      .5444444444r4r43
                      .544444444444443
                      .444444444444443
                      .44444444444443.
                      ..4444444444433.
                      ..rrRrrrrrrrxx..
                      ..rrrrrRrrrxxX..
                      ..rrxrrrrxrxXX..
                      ...rr.rrrx.xX...
                      ......rxx.......''',
             BACK: '''......333333333.......
                      ...544444444444333....
                      ..54444444444444333...
                      .5444444444444444333..
                      .5444444444344444333..
                      5444444444434444444333
                      5444444444434444444333
                      5444444444434444444333
                      5444444444444444444333
                      5444444444444444444333
                      544444444444444444333.
                      .44444444444444444333.
                      .4444444444444444333..
                      ..44444444444444333...
                      ..rrRrrrrrrrrrrrrxx...
                      ..rrrrrrRrrrrrxxxxX...
                      ...rrxrrrrxrrxxxXX....
                      ...rrrrrrrxrxxxxX.....
                      ....rr.rxx..xxX.......'''}
    drop = 5
    planted = (28, -16, -80)
    lies = '''..................4444444...................
              ................44444444443.................
              ..............5444444444444rr...............
              .............54444444444444rrr....444.......
              ......bbb...544444444444444Rrrr.444443......
              .R..bbccccb5444444444444444rrrr44444433.....
              RRrbccdcccc4444444444444444rrrx44444433.444.
              .rrccdcccbcc444444444444444rrxx4444443344444
              ..xcccbccccb44r4r4r44444443rrxx3444433.45444
              .4bccb4bccb44rrrrrrr4444433rxxX.33333..45443
              44bcb444b4b4444r4r444444433xxX.......3344433
              4tt4kk44kk4tt444444444443333X..........3333.
              .4444455444443.4444443.33333................
              ...445555544....44444443....................
              ...33w3333w33.....33333.....................'''

    def foot(self, f, x, y, near):
        if f == SIDE:
            self.paste('544444...\n444444433\n344w34w3w', x + 2, y, by=-(not near))
        else:
            self.paste('5444443\n4444433\n3w3w3w3', x, y)

    def held(self, x, y, turn, p):
        """A young oak. Two of its leaves have not noticed."""
        s = 1 if math.sin(math.radians(turn)) + math.cos(math.radians(turn)) > 0 else -1
        self.tool(x, y, turn, [('line', -4, 6, 0, 3, 'timber', 2), ('line', 5, 12, 0, 4, 'timber', 3), ('line', 11, 20, 0, 6, 'timber', 3),
                               ('line', 13, 17, -1 * s, 1, 'timber', 1), ('line', 9, 11, 1 * s, 1, 'timber', 1),
                               ('line', 13, 15, 4 * s, 1, 'timber', 2), ('ball', 16, 5.5 * s, 1.9, 'leaf', (5, 4, 3)), ('ball', 13.5, 6 * s, 1.4, 'leaf', (5, 4, 3)),
                               ('line', 20.5, 20.5, 0, 4, 'timber', 5)])

    def idle(self, f, p, i):
        """He scratches where it itches: at the seam."""
        super().idle(f, p, i)
        if f == FRONT:
            p.off = (.42 + [0, .06, 0, -.06][i], .62 + [0, .05, .1, .05][i])

    def head(self, f, p, x, y):
        super().head(f, p, x + (1 if f == SIDE else 0), y)


WHO = {'goblin': Goblin, 'skeleton': Skeleton, 'orc': Orc, 'goblin_digger': Digger, 'goblin_spear': Spear, 'pirate': Pirate,
       'pirate_gunner': Gunner, 'pirate_captain': Captain, 'boneknight': Boneknight, 'turncoat': Turncoat, 'turncoat_bowman': Bowman,
       'cutthroat': Cutthroat, 'hollow_guard': Hollow, 'imp': Imp, 'iron_demon': Demon, 'troll': Troll}
