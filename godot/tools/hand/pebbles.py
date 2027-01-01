"""The jar on Sela's counter, and its pebbles: old glass, a cloth under it so it leaves no ring on her wood, a red thread round its neck
and a tag with the one thing everybody can read, a pebble. `jar` is its back and its dark, `jar_front` what shines before the pebbles,
`pebbles` the small stones, white, black and grey, LOOKS of each. What PebbleHeap needs of it is its `inside`: [left, right] of each
row of it, from its floor up. `python pebbles.py` packs them as their own family, assets/world/pebbles.png."""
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


def pieces():
    back = jar()
    foot = [back.w // 2, 25]
    floor = 2 + 20
    ink(back)
    return {'jar': (back, {'foot': foot, 'floor': floor, 'inside': inside(), 'stands': [16, -14]}), 'jar_front': (jar_front(), {'foot': foot}),
            'pebbles': (stones(), {'foot': [0, 0], 'looks': len(LOOKS), 'sizes': [[len(k[0]), len(k)] for k in LOOKS]})}


if __name__ == '__main__':
    pack('pebbles', pieces(), sys.argv[1] if len(sys.argv) > 1 else WORLD)
