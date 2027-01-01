"""The jar on Sela's counter, and its pebbles: old glass, a cloth under it so it leaves no ring on her wood, a red thread round its neck
and a tag with the one thing everybody can read, a pebble. `jar` is its back and its dark, `jar_front` what shines before the pebbles,
`pebbles` the small stones, white, black and grey, LOOKS of each. What PebbleHeap needs of it is its `inside`: [left, right] of each
row of it, from its floor up. Then what comes to a hero people love or fear: `robin` and `crow` (stands, looks down, wings up, wings
down), and what is left on the step, `gift_pie`, `gift_scarf`, `gift_drawing` and `gift_plums`. `python pebbles.py` packs them as their own family, assets/world/pebbles.png."""
import sys
from furniture import *

GLASS = key(tar='uvwxyz', mist='abcdef', ivory='pqrst', plaster='012345', red='ABCDE', umber='.FGHI')
JAR = ['....bccccccb....',
       '...cvuuuuuuvc...',
       '...deffedddcb...',
       '....wxxxxxww....',
       '....BDCCBCCA....',
       '...cxyyyxxxwb...',
       '..cxyyyyxxxxwb..',
       '.cxyyyyyxxxxxwb.'] + ['cxyyyyyyxxxxxwwb'] * 9 + ['cxxyyyyxxxxxwwwb', 'bxxxyyxxxxxwwwwb', 'bwxxxxxxxxwwwwva', '.bwwwwwwwwwwwva.', '.1bbaaaaaaaaaa1.', '34443B4443B34322', '.2332A3322A2221.']
# before the pebbles: the window in the glass, the thread's ends and the tag
FRONT = {(2, 7): ['.e', 'fe', 'fe', 'fd', 'f.', 'e.', '..', 'e.', 'd.'], (13, 15): ['d', 'd', 'c', 'c'], (9, 4): ['.C..', '..B.', '.sts', '.tGs', '.sFr', '.rrq']}
LOOKS = [['43', '32'], ['443', '322'], ['.43.', '4433', '3322']]
STONES = {'ivory': '1234', 'jet': '0113', 'stone': '1123'}


def jar():
    c = Cel(20, 28)
    c.map(2, 2, JAR, GLASS)
    return c


def jar_front():
    c = Cel(20, 28)
    for (x, y), rows in FRONT.items():
        c.map(2 + x, 2 + y, rows, GLASS)
    return c


def inside():
    """Each row's two ends, from the floor up, in the picture's own pixels."""
    rows = []
    for y in range(20, 4, -1):
        glass = [x for x, ch in enumerate(JAR[y]) if ch in 'vwxyz']
        rows.append([2 + glass[0] + (glass[0] == 0), 2 + glass[-1]])
    return rows


def stones():
    out = []
    for ramp, tones in STONES.items():
        for look in LOOKS:
            c = Cel(6, 5)
            c.map(1, 1, look, {q: C(ramp, int(tones[int(q) - 1])) for q in '1234'})
            out.append(c)
    return out


BIRDS = key(russet='..oO', hide='..fFg', ember='..rRQ', jet='vbBs', slate='...d', ivory='...wW', soot='...yyy', ink='k', straw='..Y')
ROBIN = [['..oOO.....', '.oRROo....', 'YRkRRoo...', '.RRRRooo..', '.RRRroOoo.', '.rRRroOOoo', '..wwwroo.v', '...ww.....', '...f.f....'],
         ['..........', '...oOOo...', '..oOOOoo..', '.oRoOOooo.', '.RRRoOOOoo', '.kRRwroo.v', '.RRwww....', '.Y.f.f....', '..........'],
         ['.....oo.o.', '..oOoOOoo.', '.oRROOOo..', 'YRkRROoo..', '.RRRRoOooo', '..RRwwoo.v', '...www....', '..........', '..........'],
         ['..........', '..oOO.....', '.oRROoo...', 'YRkRRooo..', '.RRRROOooo', '..RROOOo.v', '...oOOo...', '...oo.....', '..........']]
CROW = [['...bbb.....', '..bgebb....', 'yybbbbb....', '..bbbsbb...', '...bbssbbb.', '...bbbsssbb', '....bbbbbvv', '.....k.k...', '.....k.k...'],
        ['...........', '....bbb....', '...bbsbbb..', '..bbbssbbb.', '.bgebbsssbb', 'ybbbbbbbbvv', 'y.bb.k.k...', '.....k.k...', '...........'],
        ['.....bb.bb.', '...bbbsbb..', '..bbbssb...', '.bgebbsbb..', 'yybbbbbbbb.', '..bbbbbbbvv', '....bbb....', '...........', '...........'],
        ['...........', '..bbb......', '.bgebbb....', 'yybbbbbbbb.', '..bbbssbbvv', '....bsssb..', '....bbsb...', '.....bb....', '...........']]
GIFTS = key(leaf='...g', mist='...lLM', ivory='.ijJI', red='.123', straw='.pqQ', russet='.tuU', blue='.xyz', wine='.mno', slate='..e', umber='.G')
PIE = ['....uUUUu.....', '..uUQQQQUUu...', '.uQQqtqQQqQUu.', '.UQqtQQtqQQqU.', '.tuUqqqqqqUut.', 'iJtuuuUUuuutJi', 'jIIjttttttjIIj', '.i3Jjj3jjj3ji.', '...i2..i2i....']
SCARF = ['...3322233....', '..32211.1223..', '.322JJJJ.223..', '.3211111122333', '.32JJJJJJ22123', '..3221122311.2', '....3333.321..', '.........JJJ..', '.........321..', '.........l.l..']
DRAWING = ['IIIIIIIIIIIj', 'IqIIIGGGIIIj', 'qQqIIGUUIIIj', 'IqIII.UUIIIj'.replace('.', 'U'), 'IIIII33IIIIj', 'IIIU3333UIIj', 'IIIII33IIIIj', 'IIIIIGIGIIIj', 'IggggGgGgg.j'.replace('.', 'I'), 'IIIIIIIIIjj.', 'jjjjjjjjj...']
PLUMS = ['..uUUUu..', '.tuuuuut.', '..LMlle..', '.LMnllle.', '.MnonLne.', '.LnmnonE.'.replace('E', 'e'), '.MJIIJje.', '.LJGGIje.', '.LnonmJe.'.replace('J', 'n'), '..eeeee..']


def small(rows, tones):
    c = Cel(len(rows[0]) + 4, len(rows) + 4)
    c.map(2, 2, rows, tones)
    ink(c)
    return c, {'foot': [c.w // 2, c.h - 3]}


def bird(frames, **own):
    cels = [small(rows, {**BIRDS, **own}) for rows in frames]
    return [c for c, _ in cels], cels[0][1]


def pieces():
    back = jar()
    foot = [back.w // 2, 25]
    floor = 2 + 20
    ink(back)
    return {'jar': (back, {'foot': foot, 'floor': floor, 'inside': inside(), 'stands': [16, -14]}), 'jar_front': (jar_front(), {'foot': foot}),
            'pebbles': (stones(), {'foot': [0, 0], 'looks': len(LOOKS), 'sizes': [[len(k[0]), len(k)] for k in LOOKS]}),
            'robin': bird(ROBIN, v=C('russet', 1)), 'crow': bird(CROW, v=C('jet', 0), y=C('soot', 3), e=C('soot', 5), g=C('slate', 3)),
            'gift_pie': small(PIE, GIFTS), 'gift_scarf': small(SCARF, GIFTS), 'gift_drawing': small(DRAWING, GIFTS), 'gift_plums': small(PLUMS, GIFTS)}


if __name__ == '__main__':
    pack('pebbles', pieces(), sys.argv[1] if len(sys.argv) > 1 else WORLD)
