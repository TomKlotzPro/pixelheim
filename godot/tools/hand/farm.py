"""Those who wish one no harm: the cat, the dog, the farm's animals, a frog, a sparrow. Drawn by beasts.py, with its forms."""
import numpy as np
from beasts import BIRD, FARM, GRAZE, PET, Pose, Stage, on_four, stride
from kit import *


def coat(ramp, **more):
    k = {str(t): C(ramp, t) for t in range(len(PAINTBOX[ramp]))}
    k.update({'k': INK, 'w': C('plaster', 5), 'W': C('plaster', 4), 'v': C('plaster', 3), 'V': C('plaster', 2), 'r': C('red', 3), 'R': C('red', 2), 'q': C('red', 1), 'p': C('petal', 2), 'P': C('petal', 1),
              'g': C('flame', 2), 'G': C('flame', 3), 'o': C('flame', 1), 'y': C('leaf', 5), 't': C('timber', 1), 'T': C('timber', 2), 'u': C('timber', 3), 'U': C('timber', 4), 's': C('stone', 2), 'S': C('stone', 3), 'l': C('stone', 4)})
    k.update(more)
    return k


# ---------------------------------------------------------------- the cat, who disapproves

CAT = {
    'calm': ('''
.3.....2..
.33...22..
.3p333p22.
.333133122
3332131222
33kk33kk22
33yk33yk2.
.3wwPPww2.
..wwwwwW..
...WWWW...''', (4, 6)),
    'back': ('''
.3.....2..
.33...22..
.333.3222.
.332333222
3331321222
3333322222
333133222w
.33322222w
..332222..''', (4, 6)),
}
SITTING = ('''
...3.....2....
...33...22....
...3p333p22...
...333133122..
..3332131222..
..33kk33kk22..
..33yk33yk2...
...3wwPPww2...
....wwwwwW....
...322ww221...
..3332www221..
.333332ww2221.
.333232w22221.
.3323322222221
.3332332223221
.33323322322211
.wwW2222wwW211''', '''
...3.....2....
...33...22....
...333332222..
...333133222..
..33332132222.
..33331313222.
..3333323222w.
...33323222ww.
....3332222w..
...3322222211.
..33331132221.
.3333323222211
.3331111222211
.3333332322221
.3332111322211
.33333333222211
..33222222221.''')
CURLED = ('''
.....3...2......
.....33.222.....
..33333p2p2222..
.3331333323322..
333133333312222.
33313332331322221
33kk3kk3331322221
.3wwPw33322322221
..wwwwW2222222211
.11222222233333..
..1111122222......''', '''
................
.....33.222.....
..333331213222..
.33313333313222.
333133333313222.
3331333233132222.
33313323313222221
.3331333333222221
..33333322222211.
.11222222233333..
..1111122222......''')


def stripes(ramp, tone, at):
    def on(s, m, hx, hy, sx, sy, row):
        for a in at:
            x = hx + (sx - hx) * a
            s.c.fill(m & (np.abs(s.x - x - (s.y - hy) * .3) < .75) & (s.y < (hy + sy) / 2 + 1), ramp, tone)
        if row == 0:
            s.c.fill(m & (s.x > sx + .5) & (s.y > sy), 'plaster', 4)
    return on


def cat(row, act, i):
    s = Stage()
    key = coat('hair')
    if act == 'idle':
        t = [(6, 2, 1.5), (9.5, 2.5, 1.5), (12, 5 + (i == 1), 1.4), (11 + (0, 1, 2, 1)[i] * .8, 9 + (0, .6, 1, .6)[i], 1.2)]
        if row:
            t = [(5, 1.6, 1.5), (9, 1.4, 1.5), (12, 3 + (i == 1), 1.4), (13 + (0, .7, 1, .7)[i], 6 + (0, 1, 2, 1)[i], 1.2)]
        tail = s.limb(*[(s.mid + x, s.floor - y, r) for x, y, r in t])
        s.form(tail, 'hair', (3, 2, 2, 1), (.3, .6, .85))
        x, y, _ = t[-1]
        s.c.fill(tail & s.blob(s.mid + x, s.floor - y - 1, 1.6, 1.4), 'plaster', 4)
        rows = [r for r in SITTING[row].split('\n') if r]
        if row == 0 and i == 2:
            rows[5], rows[6] = '..3333332222..', '..33kk33kk2...'
        if i == 3 and not row:  # an ear hears something
            rows[0], rows[1] = '...3..........', '...33...222...'
        s.map(s.mid - 7, s.floor - len(rows) + 1, rows, key)
        return s.done()
    if act == 'sleep':
        rows = [r for r in CURLED[row].split('\n') if r]
        if i:  # it breathes
            rows = rows[:4] + [rows[4]] + rows[4:]
        s.map(s.mid - 8, s.floor - len(rows) + 1, rows, key)
        return s.done()
    a, b, c, d = stride(i, 6, 1)
    bob = (0, .8, .3, 0, .8, .3)[i]
    sway = (0, .8, 1.2, .8, 0, -.4)[i]
    p = Pose((-5.5, 8.2 + bob * .5), (3.5, 7.8 + bob), (6.4, 11.4 + bob), ((3.6 + a[0], a[1]), (3.6 + b[0], b[1]), (-6 + c[0], c[1]), (-5.4 + d[0], d[1])),
             [(-7.6, 9.6, 1.1), (-9.6, 12, 1.2), (-10 - sway * .6, 15.5, 1.2), (-8.6 - sway, 18.5, 1.2)])
    on_four(s, row, p, {'ramp': 'hair', 'tones': (3, 2, 2, 1), 'round': (3.1, 2.7, 3.2), 'leg': (1.5, 1.1, 1.), 'paw': .9, 'paws': (4, 3, 3, 2), 'heads': CAT, 'key': key, 'neck': (2.6, 2.4),
                        'coat': stripes('hair', 1, (0, .3, .6)), 'tip': ('plaster', 4), 'knee': .3, 'hock': 1.1})
    return s.done()


# ---------------------------------------------------------------- the dog, who approves

DOG = {  # one ear up, one ear down
    'calm': ('''
..4............
.454...tttt....
.4p54444TTTt...
.4pp5444uTTTt..
.444544wuuTTTt.
444k44wwkuTTTt.
444k44wwkuuTtt.
.4444wwwwuuTTt.
..44wwwwwwkkkt.
..4wwwwwwwkkkk.
..Rvwwwwwwwkk..
.Rrrvvkkkkkw...
..RrgGvrrvv....
....og.........''', (5, 7)),
    'pant': ('''
..4............
.454...tttt....
.4p54444TTTt...
.4pp5444uTTTt..
.444544wuuTTTt.
444k44wwkuTTTt.
444k44wwkuuTtt.
.4444wwwwuuTTt.
..44wwwwwwkkkt.
..4wwwwwwwkkkk.
..Rvwwkwwwwkk..
.Rrrvvkkkkkk...
..RrgGkrrrkv...
....ogvrrrv....
.......rr......''', (5, 7)),
    'shut': ('''
..4............
.454...tttt....
.4p54444TTTt...
.4pp5444uTTTt..
.444544wuuTTTt.
444444wwuuTTTt.
4kkk44wkkkuTtt.
.4444wwwwuuTTt.
..44wwwwwwkkkt.
..4wwwwwwwkkkk.
..Rvwwwwwwwkk..
.Rrrvvkkkkkw...
..RrgGvvvvv....''', (5, 7)),
    'back': ('''
..4............
.454...ttt.....
.4554444TTt....
.45544444TTt...
.4444443TTTTt..
44444433TTTTt..
44444333TTTtt..
.444443333Ttw..
..444433333www.
..44433333wwkk.
.RR44333333wk..
..RRR333322....''', (5, 7)),
}


def patch(s, m, hx, hy, sx, sy, row):
    """A brown saddle, a white shirt, a red collar and its bell."""
    s.c.fill(m & s.blob(hx + 3.4, hy - 2.4, 3.4, 3), 'timber', 3)
    s.c.fill(m & s.blob(hx + 2.8, hy - 3, 2.4, 1.6), 'timber', 4)
    if row == 0:
        s.c.fill(m & (s.x > sx + .5) & (s.y > sy - .5), 'plaster', 4)


def dog(row, act, i):
    s = Stage()
    if act == 'sleep':
        p = Pose((-6, 4 + i * .6), (2.5, 3.6 + i * .4), (6.5, 5.6), ((9, 0), (6, 0), (-4, 0), (-7, 0)), [(-9, 3, 1.3), (-11.5, 1.4, 1.4), (-12.5, 1, 1.2)], 'shut', flat=True)
    elif act == 'idle':
        wag = (0, 1, 0, -1)[i]
        p = Pose((-6, 9.6), (3, 9.6 + (i % 2) * .4), (6, 14 + (i % 2) * .5), ((2.6, 0), (5, 0), (-7.4, 0), (-4.4, 0)),
                 [(-8.4, 11.4, 1.2), (-10.4, 14 + abs(wag), 1.5), (-10.2 + wag * 2.4, 17.6 - abs(wag) * .6, 1.2)], 'pant' if i % 2 else 'calm')
    else:
        a, b, c, d = stride(i, 6, 1.1)
        bob, wag = (0, 1, .3, 0, 1, .3)[i], (0, 1, 1, 0, -1, -1)[i]
        p = Pose((-6, 9.6 + bob * .5), (3.4, 9.5 + bob), (6.4, 13.6 + bob), ((3.6 + a[0], a[1]), (3.6 + b[0], b[1]), (-7 + c[0], c[1]), (-6.4 + d[0], d[1])),
                 [(-8.4, 11.4, 1.2), (-10.6, 13.6, 1.5), (-11.4 + wag * 1.2, 17, 1.2)], 'pant' if i in (1, 2, 4, 5) else 'calm')
    on_four(s, row, p, {'ramp': 'thatch', 'tones': (5, 4, 3, 2), 'round': (3.5, 3.1, 3.8), 'leg': (1.7, 1.3, 1.1), 'paw': 1.1, 'heads': DOG, 'key': coat('thatch'), 'neck': (3, 2.6), 'coat': patch,
                        'tip': ('plaster', 5), 'knee': .4, 'hock': 1.3, 'cuts': (.16, .6, .86)})
    return s.done()


# ---------------------------------------------------------------- the hens and their own

HEN = {
    'body': ('w.........', 'ww........', 'wwwv...ww.', 'wwwwwwwwww', 'wwwvvwwwwv', '.wwwvvvwvv', '.vwwwwwvv.', '..vvvvvv..'),
    'back': ('.w.w......', 'wwwww.....', 'vwwwww.ww.', 'wwvwwwwwww', 'wwwvwwwwwv', '.vwwwwwwvv', '.vvwwwwvv.', '..vvvvvv..'),
    'head': ('.RR..', 'RRr..', 'www..', 'wkwgg', 'wwwR.', 'wwvR.', 'www..'),
    'nape': ('.RR..', 'RRr..', 'www..', 'wwwg.', 'wwv..', 'wwv..', 'www..'),
    'peck': ('www...', '.wwww.', '..wwwR', '..wkwR', '...wwR', '...gg.', '...g..'),
    'peckb': ('www...', '.wwww.', '..wwwR', '..wwwR', '...ww.', '...g..'),
    'nod': ('.RR..', 'RRr..', 'www..', 'wwwgg', 'kkwR.', 'wwvR.', 'www..'),
    'stand': ('.g..o.', '.g..o.', '.gg.oo'),
    'step': (('.o..g.', '.o..g.', 'oo..gg'), ('..g.o.', '..g.oo', '..gg..'), ('.g..o.', '.g..o.', 'gg..oo'), ('..o.g.', '..o.gg', '..oo..')),  # the far leg is the darker
}
FEATHERS = {
    'hen_white': dict(w=C('plaster', 5), v=C('plaster', 3)),
    'hen_brown': dict(w=C('timber', 3), v=C('timber', 2)),
}


def hen(kind):
    key = coat('plaster', **FEATHERS[kind])
    lit_ = {'hen_white': None, 'hen_brown': C('timber', 4)}[kind]

    def draw_(row, act, i):
        s = Stage(32, 27)
        body, head = HEN['back' if row else 'body'], HEN['nape' if row else 'head']
        x, y = round(s.mid - 6), s.floor - 9
        if act == 'sleep':
            y += 2
            if i:
                body = body[:4] + (body[3],) + body[4:]
            s.map(x, y + 1 - (i and 1), body, key)
            s.map(x + 6, y - 2 + i, HEN['nape' if row else 'nod'], key)
        else:
            peck = act == 'idle' and i == 1
            step = i % 2 if act == 'walk' else 0  # one foot up: the body rises, the head stays level and goes ahead
            s.map(x + 2, s.floor - 2, HEN['step'][i] if act == 'walk' else HEN['stand'], key)
            if peck:
                s.map(x + 7, y + 3, HEN['peckb' if row else 'peck'], key)
                s.map(x, y - 1, body, key)
            else:
                s.map(x + 6 + step * 2, y - 4, head, key)
                s.map(x, y - step, body, key)
        if lit_ is not None:  # the light on brown feathers
            m = s.c.c == key['w']
            s.c.c = np.where(m & ~move(m, 1, 1), lit_, s.c.c)
        return s.done()
    return draw_


CHICK = {
    'stand': ('.GGG..', 'GGGkG.', 'GGGGGo', 'gGGGG.', '.ggG..'),
    'peck': ('......', '.GGG..', 'GGGGG.', 'gGGGkG', '.ggGGo'),
    'doze': ('......', '.GGG..', 'GGGGG.', 'gGGkkG', '.gggg.'),
    'back': ('.GGG..', 'GGGGG.', 'GGGGGo', 'gGGGG.', '.ggG..'),
}


def chick(row, act, i):
    s = Stage(32, 27)
    key = coat('thatch')
    x = round(s.mid - 3)
    if act == 'sleep':
        s.map(x, s.floor - 4, CHICK['doze'] if not row else ('......', '.GGG..', 'GGGGG.', 'gGGGGG', '.gggg.'), key)
        if i:
            s.map(x + 1, s.floor - 4, ('GGG',), key)
    else:
        peck, up = act == 'idle' and i == 1, (0, 1, 0, 1)[i] if act == 'walk' else 0
        s.map(x + 1, s.floor, (('o.o.', 'oo..', '.o.o', '..oo')[i if act == 'walk' else 0],), key)
        s.map(x, s.floor - 5 - up, CHICK['back' if row else ('peck' if peck else 'stand')], key)
        if act == 'walk' and i % 2:
            s.c.dot(x + 2, s.floor - 1, C('flame', 1))
    return s.done()


# ---------------------------------------------------------------- those of the field

SHEEP = {
    'calm': ('''
..wwww..
.wwwwwv.
twwwwwwt
tttTTttt
.wkTwkT.
.tTTTTt.
..tTTt..
..tPPt..
...tt...''', (3, 5)),
    'chew': ('''
..wwww..
.wwwwwv.
twwwwwwt
tttTTttt
.wkTwkT.
.tTTTTt.
..tTTt..
...TPPt.
...ttt..''', (3, 5)),
    'shut': ('''
..wwww..
.wwwwwv.
twwwwwwt
tttTTttt
.tTTTTt.
.kkTTkk.
..tTTt..
..tPPt..
...tt...''', (3, 5)),
    'back': ('''
..wwww..
.wwwwwv.
twwwwwvt
twwwwwvt
.wwwwvv.
.vwwwvv.
..vvvv..''', (3, 5)),
}


WOOL = coat('plaster')


def wool(s, hx, hy, sx, sy, rh, rc, bristle):
    m = np.zeros((s.n, s.n), bool)
    for k in range(5):
        a = k / 4
        x, y = hx - 2.4 + (sx - hx + 4.2) * a, hy + (sy - hy) * a
        m |= s.blob(x, y - 4.2 - (k % 2) * .8, 2.7, 2.4) | s.blob(x + (k % 2 - .5), y + 3.6, 2.6, 2.2)
    return m | s.blob(hx - 4.6, hy - 1, 2.4, 2.6)


def curls(s, m, hx, hy, sx, sy, row):
    for x, y in ((-6, -3), (-1, -4), (4, -3), (-3, 0), (2, 0), (-6, 3), (0, 3)):
        s.map(hx + 1 + x, hy + y, ('v..v', '.vv.'), WOOL)


def sheep(row, act, i, shorn=False):
    """`shorn`: what was under it all. Half of her, and the legs look longer."""
    s = Stage(32, 27)
    if act == 'sleep':
        p = Pose((-3.6, 5.4 + i * .5), (3, 5.2 + i * .4), (8, 8), ((4, 0), (2, 0), (-4, 0), (-3, 0)), [(-8, 6, 1.4), (-9, 5, 1.4)], 'shut', flat=True)
    else:
        a, b, c, d = stride(i, 4, .8) if act == 'walk' else ((0, 0),) * 4
        bob = (0, 1, 0, 1)[i] * .7 if act == 'walk' else 0
        p = Pose((-3.6, 8.6 + bob), (3, 8.4 + bob), (8, 11 + bob - (act == 'idle' and i) * .2), ((3 + a[0], a[1]), (5 + b[0], b[1]), (-6 + c[0], c[1]), (-3 + d[0], d[1])),
                 [(-8, 9, 1.5), (-9, 7, 1.5)], 'chew' if act == 'idle' and i else 'calm')
    wears = {'round': (3.1, 3., 3.1), 'tufts': None, 'coat': None} if shorn else {}
    if shorn:
        p = p._replace(tail=p.tail[:1]) if hasattr(p, '_replace') else p
    on_four(s, row, p, {'ramp': 'plaster', 'tones': (5, 5, 4, 3), 'cuts': (.1, .55, .8), 'round': (4.6, 4.6, 4.8), 'leg': (1.3, 1.1, 1.), 'paw': .4, 'heads': SHEEP, 'key': coat('plaster'), 'tufts': wool, 'coat': curls,
                        'stocking': 'timber', 'hoof': 'timber', 'legtones': (2, 1, 1, 0), 'paws': (1, 1, 0, 0), 'thigh': 1, 'knee': .2, 'hock': .5, 'belly': 3, **wears})
    return s.done()


def shorn(row, act, i):
    return sheep(row, act, i, True)


PIG = {
    'calm': ('''
.22....22.
2332333321
.33333332.
.3k333k32.
.3k333k322
..33344442
..3334P4P4
..33344442
...333222.''', (3, 5)),
    'chew': ('''
.22....22.
2332333321
.33333332.
.33333332.
.3k333k322
.3k3344442
..3334P4P4
..33344442
...3qq222.''', (3, 5)),
    'shut': ('''
.22....22.
2332333321
.33333332.
.33333332.
.kk333kk22
..33344442
..3334P4P4
..33344442
...333222.''', (3, 5)),
    'back': ('''
.22....22.
2332333321
.333333322
.333333322
.333333222
..3333322.
..3333222.
...33222..''', (3, 5)),
}


def pig(row, act, i):
    s = Stage(32, 27)
    curl = [(-9.4, 8.6, .8), (-10.6, 10, .7), (-11.6, 8.8, .7), (-10.6, 7.6, .6)]
    if act == 'sleep':
        p = Pose((-4, 4.6 + i * .5), (3, 4.4 + i * .4), (7.4, 5.4), ((8, 0), (5, 0), (-3, 0), (-1, 0)), [(x, y - 4, r) for x, y, r in curl], 'shut', flat=True)
    else:
        a, b, c, d = stride(i, 4, .8) if act == 'walk' else ((0, 0),) * 4
        bob = (0, 1, 0, 1)[i] * .7 if act == 'walk' else 0
        p = Pose((-4, 7 + bob), (3, 6.8 + bob), (7.2, 7.8 + bob - (act == 'idle' and i) * 1.2), ((2.4 + a[0], a[1]), (4.4 + b[0], b[1]), (-6.4 + c[0], c[1]), (-3.4 + d[0], d[1])), curl, 'chew' if act == 'idle' and i else 'calm')
    on_four(s, row, p, {'ramp': 'petal', 'tones': (4, 3, 2, 1), 'cuts': (.1, .55, .84), 'round': (5.1, 5.1, 5.), 'leg': (1.6, 1.3, 1.1), 'paw': .3, 'heads': PIG, 'key': coat('petal'), 'hoof': 'petal', 'paws': (1, 1, 0, 0), 'thigh': 1.1, 'knee': .2, 'hock': .5})
    return s.done()


COW = {
    'calm': ('''
.w.......w..
.wV.....Vw..
..VuuwwuV...
UuuuwwwuuuU.
.uuuwwwuut..
..ukwwwku...
..ukwwwku...
...wwwwwW...
...ppppppp..
..pPpppPppP.
..ppppppppP.
...PPPPPPP..''', (4, 6)),
    'chew': ('''
.w.......w..
.wV.....Vw..
..VuuwwuV...
UuuuwwwuuuU.
.uuuwwwuut..
..ukwwwku...
..ukwwwku...
...wwwwwW...
...ppppppp..
..pPpppPppP.
...ppppppppP
....PPPPPyyy
............''', (4, 6)),
    'shut': ('''
.w.......w..
.wV.....Vw..
..VuuwwuV...
UuuuwwwuuuU.
.uuuwwwuut..
..uuwwwuu...
.kkuwwwukk..
...wwwwwW...
...ppppppp..
..pPpppPppP.
..ppppppppP.
...PPPPPPP..''', (4, 6)),
    'back': ('''
.w.......w..
.wV.....Vw..
..VuuuuuV...
UuuuuuuuuuU.
.uuuuuuutt..
..uuuuutt...
..uuuuttt...
...uuuttW...
...uuutpp...
....tttpp...''', (4, 6)),
}


def spots(s, m, hx, hy, sx, sy, row):
    for x, y, rx, ry in ((hx - 2, hy - 4, 4.6, 4.2), (hx + 9, hy - 3.4, 4, 3.4), (hx + 4, hy + 4, 3, 2), (sx + 4, sy + 1.6, 2.4, 3)):
        p = m & s.blob(x, y, rx, ry)
        s.c.fill(p, 'timber', 3)
        s.c.fill(p & ~move(p, 1, 1), 'timber', 4)
        s.c.fill(p & ~move(p, -1, -1), 'timber', 2)


def cow(row, act, i):
    s = Stage()
    swing = (0, 1.6, 0, -1.6)[i] if act == 'walk' else i * 1.5
    tail = [(-14.4, 18, 1.), (-16, 13, .9), (-16.4 + swing * .5, 8, .9), (-16 + swing, 5.4, 1.7)]
    if act == 'sleep':
        p = Pose((-7, 7.2 + i * .6), (5, 7 + i * .5), (12, 10.4), ((12, 0), (8, 0), (-6, 0), (-3, 0)), [(-14, 7, 1), (-16, 3, .9), (-14, 1, 1.6)], 'shut', flat=True)
    else:
        a, b, c, d = stride(i, 4, .9) if act == 'walk' else ((0, 0),) * 4
        bob = (0, 1, 0, 1)[i] * .7 if act == 'walk' else 0
        p = Pose((-7, 13 + bob), (5, 12.8 + bob), (12.4, 15.4 + bob * 1.4), ((4.4 + a[0], a[1]), (7.4 + b[0], b[1]), (-10.4 + c[0], c[1]), (-6.6 + d[0], d[1])), tail, 'chew' if act == 'idle' and i else 'calm')
    if act != 'sleep' and not row:
        s.form(s.blob(s.mid - 2.6, s.floor - 7.6, 2.8, 2), 'petal', (3, 3, 2, 1))
    on_four(s, row, p, {'ramp': 'plaster', 'tones': (5, 4, 3, 2), 'cuts': (.14, .58, .86), 'round': (6.6, 6.4, 6.8), 'leg': (2.5, 1.7, 1.5), 'paw': .5, 'heads': COW, 'key': coat('plaster'), 'coat': spots, 'hoof': 'timber', 'paws': (2, 1, 1, 0), 'neck': (4.4, 3.4),
                        'thigh': 1.4, 'tip': ('timber', 2), 'knee': .4, 'hock': 1.2})
    return s.done()


BULL = {
    'calm': ('''
w...........w.
ww.........wV.
.wVV23333VVw..
..V2333333V...
2223333332221.
.12kk333kk21..
..2wk333wk2...
..233333332...
...3334443....
...344444442..
...4k4444k42..
...444gg4422..
....33gg222...''', (5, 6)),
    'glare': ('''
w...........w.
ww.........wV.
.wVV23333VVw..
..V2333333V...
2223333332221.
.1kk33333kk1..
..2wkk3kkw2...
..233333332...
...3334443....
...344444442..
...4k4444k42..
...444gg4422..
....33gg222...''', (5, 6)),
    'shut': ('''
w...........w.
ww.........wV.
.wVV23333VVw..
..V2333333V...
2223333332221.
.122233322221.
..kkk333kkk...
..233333332...
...3334443....
...344444442..
...4k4444k42..
...444gg4422..
....33gg222...''', (5, 6)),
    'back': ('''
w...........w.
ww.........wV.
.wVV22333VVw..
..V2333322V...
2223333222221.
.12333322221..
..233322222...
..233322222...
...33222222...
...33222223...
....22222.....''', (5, 6)),
}


def hump(s, hx, hy, sx, sy, rh, rc, bristle):
    return s.blob(sx - 2, sy - rc + 1.4, 5.4, 3.4)


def bull(row, act, i):
    s = Stage()
    swing = (0, 1.6, 0, -1.6)[i] if act == 'walk' else i * 1.5
    tail = [(-14.6, 18, 1.), (-16.2, 13, .9), (-16.4 + swing * .5, 8, .9), (-16 + swing, 5.4, 1.8)]
    if act == 'sleep':
        p = Pose((-7, 7 + i * .6), (4, 7.6 + i * .5), (12, 10.4), ((12, 0), (8, 0), (-6, 0), (-3, 0)), [(-14, 7, 1), (-16, 3, .9), (-14, 1, 1.6)], 'shut', flat=True)
    else:
        a, b, c, d = stride(i, 4, .9) if act == 'walk' else ((0, 0),) * 4
        bob = (0, 1, 0, 1)[i] * .7 if act == 'walk' else 0
        paw = act == 'idle' and i  # it scrapes the ground
        p = Pose((-7.6, 12.6 + bob), (4, 13.6 + bob - paw * .6), (11.8, 14.4 + bob * 1.4 - paw * 2.6), ((4 + a[0] - paw * 4, a[1] + paw * 2), (7 + b[0], b[1]), (-10.4 + c[0], c[1]), (-6.6 + d[0], d[1])), tail, 'glare' if paw else 'calm')
    on_four(s, row, p, {'ramp': 'timber', 'tones': (4, 3, 2, 1), 'cuts': (.12, .5, .82), 'round': (6., 6.2, 7.8), 'leg': (2.6, 1.8, 1.6), 'paw': .5, 'heads': BULL, 'key': coat('timber'), 'tufts': hump, 'hoof': 'timber', 'paws': (1, 0, 0, 0), 'neck': (5.4, 4),
                        'thigh': 1.4, 'tip': ('timber', 1), 'knee': .4, 'hock': 1.2})
    return s.done()


# ---------------------------------------------------------------- Wren's horse: a bay, one white sock, the post's blanket on its back

def blanket(s, m, hx, hy, sx, sy, row):
    """The post's green blanket under a saddle, and the letters' bag behind it."""
    x0, x1, top = hx + 1.6, sx - (.6 if row else 2.2), min(hy, sy) - 8
    cloth = m & (s.x >= x0) & (s.x <= x1) & (s.y <= top + 10)
    s.c.fill(cloth, 'leaf', np.where(s.x < x0 + 1.2, 3, 2))
    hem = cloth & ~move(cloth, 0, -1)
    s.c.fill(hem, 'thatch', 4)
    s.c.fill(cloth & (s.x > x1 - 1), 'leaf', 1)


def bay_head(s, row, nx, ny, sx, sy, shut, flick):
    crest = s.limb((sx - 1, sy - 2, 4.6), ((sx + nx) / 2 + .6, (sy + ny) / 2 - .4, 3.7), (nx - .4, ny + .6, 2.9))
    s.form(crest, 'umber', (3, 2, 2, 1), (.22, .55, .85), 0 if row else 1)
    head = s.limb((nx, ny, 2.9), (nx + 3.6, ny + 3.2, 2.3), (nx + 6.4, ny + 6.4, 1.7))
    s.form(head, 'umber', (4, 3, 2, 1), (.2, .6, .88))
    muzzle = head & (s.x + s.y > nx + ny + 10.6)
    s.c.fill(muzzle, 'soot', 2)
    s.c.fill(muzzle & ~move(muzzle, 1, 1), 'soot', 3)
    long = np.hypot(nx - sx, ny - sy)
    ux, uy = (ny - sy) / long, (sx - nx) / long  # square off the neck, up
    mane = s.limb((nx + ux * 2.6, ny + uy * 2.6, 1.2), ((sx + nx) / 2 + ux * 3.6, (sy + ny) / 2 + uy * 3.2, 1.7), (sx - 3.4 + ux, sy - 5.2, 1.3))
    s.form(mane, 'soot', (3, 2, 1, 1), (.25, .6, .9), 0)
    x, y = round(nx), round(ny)
    ear = {'3': C('umber', 3), '2': C('umber', 2), '1': C('umber', 1), 'h': C('soot', 2), 'H': C('soot', 3)}
    s.map(x - 2, y - 5, ('..2..', '.32.2', '.3232') if not flick else ('.....', '.22.2', '33232'), ear)
    s.map(x + 1, y - 3, ('H.', 'hH', '.h'), ear)  # the forelock
    if row:
        return
    k = {'k': INK, 'l': C('umber', 1), 'L': C('umber', 4), 't': C('leaf', 1), 'T': C('leaf', 2), 'g': C('gilt', 3)}
    s.map(x + 1, y, ('.l', 'l.') if shut else ('kL', 'k.'), k)
    # its halter: the noseband, the cheek strap, the ring they meet in
    s.map(x - 1, y - 1, ('t.....', 'T.....', 't....T', '.T..T.', '.tgt..'), k)
    s.c.dot(x + 7, y + 6, INK)  # its nostril


def horse(row, act, i):
    s = Stage()
    walk, asleep = act == 'walk', act == 'sleep'
    a, b, c, d = stride(i, 4, 1.15) if walk else ((0, 0),) * 4
    bob = (0, 1, 0, 1)[i] * .7 if walk else 0
    swing = (0, 1.4, 0, -1.4)[i] if walk else i * 1.7
    low = 7 + i * .5 if asleep else (1 if act == 'idle' and i else 0)
    hip, sho = (-7.6, 19 + bob), (4.6, 19 + bob - asleep * .4)
    feet = ((5 + a[0], a[1]), (8 + b[0], b[1]), (-10.6 + c[0], c[1] + asleep * 1.4), (-7 + d[0], d[1]))
    tail = [(-13, 21.4 + bob, 1.2), (-15.2, 18, 1.7), (-15.8 - swing * .4, 12.6, 2.), (-15.4 - swing, 7.6, 1.2)]
    p = Pose(hip, sho, (12, 27 - low), feet, tail)
    fore = 3 if row else 0
    X, Y = lambda x: s.mid + x, lambda y: s.floor - y
    at = (row, X(12.4 - (asleep or 0) * .8), Y(27.4 + bob * 1.3 - low + fore * .8), X(4.6), Y(19 + bob + fore * .6), asleep, act == 'idle' and i)
    if row:
        bay_head(s, *at)
    on_four(s, row, p, {'ramp': 'umber', 'tones': (4, 3, 2, 1), 'cuts': (.12, .56, .86), 'round': (5.8, 5.2, 5.8), 'leg': (2.5, 1.45, 1.1), 'paw': .5, 'heads': {'calm': ((), (0, 0)), 'back': ((), (0, 0))}, 'key': {}, 'coat': blanket,
                        'hoof': 'soot', 'paws': (3, 2, 1, 1), 'thigh': 1.5, 'tail': 'soot', 'knee': .5, 'hock': 1.8, 'sag': .5})
    # black to the knee, but for one white sock
    shin = s.c.a & (s.y > s.floor - 7)
    dark = shin & (s.c.c // 8 == RAMP['umber'])
    s.c.fill(dark, 'soot', np.clip(s.c.c % 8 - 1, 0, 2))
    fx, fy = X(feet[2][0] if not row else feet[3][0]), Y(feet[2][1] if not row else feet[3][1]) - (0 if row else 2)
    leg = np.isin(s.c.c // 8, (RAMP['umber'], RAMP['soot']))
    s.c.fill(leg & (np.abs(s.x - fx) < 2.4) & (s.y <= fy - 1.4) & (s.y > fy - 5), 'plaster', np.where(s.x < fx, 4, 2))
    if not row:
        bay_head(s, *at)
    s.c.shade(s.c.a & (s.c.c // 8 == RAMP['soot']) & (s.c.c % 8 > 2), -1)
    return s.done()


# ---------------------------------------------------------------- the frog and the sparrow

GREEN = coat('leaf', a=C('leaf', 4), A=C('leaf', 5), b=C('leaf', 3), B=C('leaf', 2), c=C('leaf', 6))
FROG = {
    'sit': ('.....AA.AA.', '....AwkAwk.', '....AwkAwk.', '..AAaaaaaab', '.Aaaaaakkkb', 'Aabaaacccc.', 'abbbaaacca.', '.bbBaa.aab.'),
    'puff': ('.....AA.AA.', '....AwkAwk.', '....AwkAwk.', '..AAaaaaaab', '.Aaaaaakkkb', 'Aabaacccccc', 'abbbaaccccc', '.bbBaa.aab.'),
    'doze': ('...........', '.....AA.AA.', '..AAakkakkb', '.Aaaaaaaaab', 'Aabaaacccc.', 'abbbaaacca.', '.bbBaa.aab.'),
    'leap': ('........AA.AA', '.......AwkAwk', '.......AwkAwk', '.....AAaaaaab', '...AAaaaaccc.', '..abbaaacc.a.', '.bb.bba..aa..', 'bb..bb.......'),
    'back': ('.....AA.AA.', '....AAaAAa.', '....AAaAAa.', '..AAaaaaaab', '.Aaaabaaabb', 'Aabaaabaab.', 'abbbaaaabb.', '.bbBaa.aab.'),
    'leapb': ('........AA.AA', '.......AAaAAa', '.......AAaAAa', '.....AAaabaab', '...AAaabaabb.', '..abbaaabb.a.', '.bb.bba..aa..', 'bb..bb.......'),
}


def frog(row, act, i):
    s = Stage(32, 27)
    b = 'b' if row else ''
    if act == 'walk':
        rows, up = ((FROG['back' if row else 'sit'], 0), (FROG['leap' + b], 3), (FROG['leap' + b], 5), (FROG['back' if row else 'sit'], 0))[i]
        if i == 3:
            rows = rows[:4] + rows[5:]
    else:
        rows, up = FROG['back' if row else (('doze', 'doze') if act == 'sleep' else ('sit', 'puff'))[i]], 0
        if row and act == 'idle' and i:
            rows = rows[:5] + ('Aabaaabaabb', 'abbbaaaabbb') + rows[7:]
        if act == 'sleep' and i:
            rows = rows[:4] + ('Aabaacccccc',) + rows[5:] if not row else rows
    s.map(s.mid - len(rows[0]) / 2 + .5, s.floor - len(rows) + 1 - up, rows, GREEN)
    return s.done()


WING = coat('timber', a=C('timber', 3), A=C('timber', 4), b=C('timber', 2), B=C('timber', 1), c=C('plaster', 4), C=C('plaster', 3), e=C('stone', 2))
SPARROW = {
    'stand': ('....bbb..', '...bbbkb.', '...bccBoo', 'b.aaacBc.', 'bbAbaacc.', '.bbabacC.', '...bcCC..'),
    'peck': ('.........', 'b........', 'bb.aaa...', '.bAbaabb.', '..babacbb', '...cCccko', '....CC.B.'),
    'doze': ('.........', '....bbb..', '...bbbbb.', 'b.aabbkBo', 'bbAbaacc.', '.bbabacC.', '..bbcCCC.'),
    'back': ('....bbb..', '...bbbbb.', '...bbbbo.', 'b.aabbbc.', 'bbAbaabc.', '.bbabab..', '...babb..'),
    'up': ('...AA.........', '...AAA..AA....', '...aAAa.AAa...', '....aaa.aaa...', '....baabbbbb..', 'bb..bbabbbbkb.', '.bbbbbbbccccBo', '..bbbccccccc..', '....ccccc.....'),
    'flat': ('..............', '..............', '..............', '.........bbb..', 'bb......bbbkb.', '.bbBBBBBabccBo', 'AAAAAAAAacccc.', '..aaaaaabccc..', '....cccccc....'),
    'down': ('..............', '..............', '..............', '.........bbb..', 'bb......bbbkb.', '.bbbbbbbbbccBo', '..bbaaabbcccc.', '...aAAAbccc...', '...AAAa.......', '..AAA.........', '..AA..........'),
    'upb': ('...AA.........', '...AAA..AA....', '...aAAa.AAa...', '....aaa.aaa...', '....baabbbbb..', 'bb..bbabbbbbb.', '.bbbbbbbbbbbbo', '..bbbbbbbbbb..', '....bbbbb.....'),
    'flatb': ('..............', '..............', '..............', '.........bbb..', 'bb......bbbbb.', '.bbBBBBBabbbbo', 'AAAAAAAAabbbb.', '..aaaaaabbbb..', '....bbbbbb....'),
    'downb': ('..............', '..............', '..............', '.........bbb..', 'bb......bbbbb.', '.bbbbbbbbbbbbo', '..bbaaabbbbbb.', '...aAAAbbbb...', '...AAAa.......', '..AAA.........', '..AA..........'),
}


def sparrow(row, act, i):
    s = Stage(32, 27)
    b = 'b' if row else ''
    legs = True
    if act == 'fly':
        rows, up, legs = SPARROW[('up', 'flat', 'down', 'flat')[i] + b], 9 + (0, 1, 2, 1)[i], False
        s.map(s.mid - 6, s.floor - up - 8, rows, WING)
        return s.done()
    if act == 'walk':
        rows, up = SPARROW['back' if row else 'stand'], (0, 2, 3, 1)[i]
    elif act == 'sleep':
        rows, up, legs = SPARROW['back' if row else 'doze'], 0, False
        if i:
            rows = rows[:5] + ('.bbabaccC',) + rows[6:]
    else:
        rows, up = SPARROW['back' if row else ('stand', 'peck')[i]], 0
        if row and i:
            rows = ('.........',) + rows[:-1]
    s.map(s.mid - 4, s.floor - len(rows) + (0 if legs else 1) - up, rows, WING)
    if legs:
        s.map(s.mid, s.floor - up, ('t.t',), WING)
    return s.done()


CAST = {
    'cat': (cat, PET, [12, 23, 22, 17], ()),
    'dog': (dog, PET, [11, 20, 25, 20], ()),
    'hen_white': (hen('hen_white'), FARM, [9, 13, 14, 15], ()),
    'hen_brown': (hen('hen_brown'), FARM, [9, 13, 14, 15], ()),
    'chick': (chick, FARM, [12, 20, 8, 8], ()),
    'sheep': (sheep, GRAZE, [4, 9, 24, 19], ()),
    'sheep_shorn': (shorn, GRAZE, [4, 9, 24, 19], ()),
    'pig': (pig, GRAZE, [4, 12, 24, 16], ()),
    'cow': (cow, GRAZE, [5, 15, 37, 25], ()),
    'bull': (bull, GRAZE, [5, 13, 38, 27], ()),
    'horse': (horse, GRAZE, [5, 5, 40, 35], ()),
    'frog': (frog, FARM, [10, 20, 12, 8], ('walk',)),
    'sparrow': (sparrow, BIRD, [11, 20, 10, 8], ('walk', 'fly')),
}
