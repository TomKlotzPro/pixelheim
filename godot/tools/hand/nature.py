"""All that grows and all that lies: the trees (trees.py), bushes, ferns, stumps, flowers, tufts, reeds, rocks, and
what is sown (fields.py).
python nature.py [folder]    draws every piece from nothing and packs the family `nature`, in assets/world or there"""
import sys
from fields import LIES, STILL as SOWN_STILL, WADED, fields
from trees import *

GREEN = {'h': C('grass', 5), 'a': C('grass', 4), 'g': C('grass', 2), 's': C('grass', 1), 'd': C('grass', 0),
         'L': C('leaf', 5), 'l': C('leaf', 4), 'm': C('leaf', 3), 'n': C('leaf', 2), 'e': C('leaf', 1)}
PETALS = {'red': {'R': C('red', 3), 'r': C('red', 2), 'x': C('red', 1), 'k': INK},
          'white': {'R': C('plaster', 5), 'r': C('plaster', 4), 'x': C('plaster', 2), 'k': C('amber', 3), 'K': C('amber', 4)},
          'blue': {'R': C('blue', 3), 'r': C('blue', 2), 'x': C('blue', 1), 'k': C('blue', 0)},
          'yellow': {'R': C('amber', 5), 'r': C('amber', 4), 'x': C('amber', 3), 'k': C('amber', 2), 'w': C('plaster', 5), 'v': C('plaster', 3)},
          'lilac': {'R': C('lilac', 3), 'r': C('lilac', 2), 'x': C('lilac', 1), 'k': C('lilac', 0)}}


def drawn(rows, key, line=False):
    """A little thing placed by hand, its canvas cut to it. What grows on the ground has no outline; what one can take has."""
    rows = rows.split() if isinstance(rows, str) else rows
    c = Cel(max(map(len, rows)), len(rows))
    c.map(0, 0, rows, key)
    return trim(c, line=line)


TUFTS = ('''
...h....
h..a..h.
.a.ag.a.
.gaagag.
..gsag..
..sgs...''', '''
h......h.
.a..h.a..
.a.ga.a..
..gagag.h
..gsaggs.
...sgss..''', '''
....h...h...
.h..a..a..h.
..a.ga.ag.a.
..gagsagags.
...gsgsgss..
....sgsss...''', '''
......h.....
..h...ah..h.
...ah..ga.h.
...ga.ga.ha.
h..ga.gagag.
.gaggggagsg.
..gagsgsggs.
...sgsgssss.
....ssdssd..''', '''
........hh..
.....hhaa...
..h.agga..h.
.ha.gaa.haa.
.agaggs.agg.
h.gagggagg..
agaggdsgga..
..gssgssg...''', '''
...h.....
.h.a..h..
.a.ga.a.h
.ga.ga.ag
.gagagsga
agagssags
.gassgsg.
..ssgssd.''')

FLOWERS = {
    'flower_red_1': '''
...RRr......
..RRrrr.....
..Rrkkrr.RR.
..rrkkrxRRrr
...rrrx.Rrkr
....sx..rrrx
.a..s....sx.
.ga.s..a.s..
..ga.sga.s..
...gsgg.sag.
...gassgsg..
....ssgss...''', 'flower_red_2': '''
.....r...
.RRr.gr..
RRrrr.s..
Rrkkr.s..
.rrrx.s.a
..sx.s.ag
a.s..sag.
gags.sg..
.ggssgs..
..ssgs...''',
    'flower_white_1': '''
.R.R........
RRRRR...R...
.RKkr..RKr..
RRRrr...r...
.r.r....s...
..s..R..s...
..s.RKr.s.a.
a.s..r.s.ag.
gagsas.sag..
.ggssgssg...
..sggsss....''', 'flower_white_2': '''
...R......
..RKr.....
...r..R...
...s.RKr..
.R.s..r...
RKr.s.s.a.
.r..s.sag.
.s.agssg..
..sagsgs..
...ssss...''',
    'flower_blue_1': '''
...R.R......
..RrRrr.....
...rkrx.R.R.
...xrx.RrRrr
....s...rkx.
.R.r.s..xs..
RrRrrs..s...
.rkx.s.s..a.
..s.gs.s.ag.
..sg.sgsag..
...sgssgs...''', 'flower_blue_2': '''
.RR...Rr..
RrKr.RrKx.
.rx...rx..
..s.RR.s..
..sRrKx.s.
.a.srx.s..
.ga.s.s.a.
..gasgsag.
...gsssg..''',
    'flower_yellow_1': '''
..RR........
.RRrr...RR..
.Rrxr..Rrrr.
..rrx..rrxr.
...s....rx..
...s.RR.s...
a..sRrrrs.a.
ga..srxs.ag.
.ga.s.sgag..
..ggssssg...
...sgsss....''', 'flower_yellow_2': '''
....www..w..
...wwwwv..w.
...wwkwv....
...wwwvv.w..
.RR.wvv.....
RRrr.s......
rRxrx.s.....
.rxx..s..a..
..s..s.aag..
.gsgasgag...
g.gsssgg....''',
    'flower_lilac_1': '''
...R........
..Rr........
..rrx...R...
.Rrx...Rr...
..rrx..rrx..
.rrx..Rrx...
..rx...rrx..
...s..Rrx...
.a.s...rx.a.
.ga.s..s.ag.
..gags.sag..
...gssssg...''', 'flower_lilac_2': '''
.....Rr...
.....rrx..
.Rr.Rrrx..
.rrxr.xs..
Rrrx..s...
r.xs..s...
.s.s.s..a.
.a..ss.ag.
.gag.sag..
..gssssg..'''}
HEATHER = ('''
......R..........
...R.VRr..R......
..VRr.Rrx.Rr..R..
.Rrrx.RrxvRrxRr..
RrrxrRvrxRrrxrrx.
vrxrRrrxrRrxrvxr.
rxsrrxgrrxsrxrxrx
.sxgrxsgxrgxsgxs.
..sgxsgsgxsgsgs..''', '''
........R......
...V...RRr.....
..RRr.VRrx.R...
.RrrxRRrxvRrr..
.rrxrRrrxRrrxr.
rrxsrrxgrrxsrxx
.xsgrxsgrxsgxs.
..sgsgxsgsgss..''')
FERNS = {  # (how far out, how high, tone) of each frond, the back ones first
    'fern_1': (40, 25, ((2, 18, 3), (9, 16, 2), (-10, 16, 4), (15, 10, 3), (-15, 10, 4), (17, 4, 3), (-17, 4, 4))),
    'fern_2': (34, 22, ((1, 16, 3), (7, 14, 2), (-8, 14, 4), (12, 9, 3), (-12, 9, 4), (14, 4, 3), (-14, 4, 4)))}
CLOVER = '''
...ww.........
..wwW...aa....
..aWs..aag.aa.
.aag...ggsaag.
.ggs.aa.s.ggs.
..s.aag.aa..s.
aa..ggsaag....
gg.aa.sggs.aa.
.s.gg...s..gg.
....s.......s.'''
MUSHROOMS = {'mushroom_1': ('''
...RRRr...
..RRwRrr..
.RwRRrrwx.
.RRrrwrrx.
rRrwrrrrxx
.xxvvvvxx.
...wwv....
...wwv....
..wwwvv...
...wvv....''', {'R': C('red', 3), 'r': C('red', 2), 'x': C('red', 1), 'w': C('plaster', 5), 'v': C('plaster', 2)}),
             'mushroom_2': ('''
...hhtt.....
..hhttti....
.htttttii...
.ttttiiij.ht
..jjwwjj.htt
...wwwv..jwj
...wwwv...wv
..wwwwvv..wv
...wwvv..wwv''', {'h': C('timber', 5), 't': C('timber', 4), 'i': C('timber', 3), 'j': C('timber', 1), 'w': C('plaster', 4), 'v': C('plaster', 2)}),
             'mushroom_3': ('''
.....hh.....
....hhtt....
...hhttti...
...jjwjjj...
.hh..wv.....
htti.wv.ht..
jwvj.wv.jwj.
.wv..wv..w..
.wv.wwv..v..''', {'h': C('amber', 5), 't': C('amber', 4), 'i': C('amber', 3), 'j': C('amber', 1), 'w': C('plaster', 5), 'v': C('plaster', 3)})}
HERB = '''
......w......
.....wWw.....
...wwWyWww...
....WyyyW....
.....wyw.....
.....W.W.....
......s......
.ll...s...ll.
lLLm..s..lLLm
.lLLm.s.lLLm.
.mlLLmslLLmn.
...mlLsLlmn..
.lLm.msmn.lm.
lLLLmmsnlLLLm
.mlLLmsmLLmn.
..nmmnsnmmn..'''


def tufts():
    return {'tuft_%d' % (i + 1): drawn(rows, GREEN) for i, rows in enumerate(TUFTS)}


# A butterfly from a little above: its wings open, half shut on the beat, and shut as it rests.
WINGS = ('.......|.aa.aa.|.abkba.|..a.a..|.......', '.......|..a.a..|..bkb..|...a...|.......', '.......|...ab..|..aab..|...k...|.......')
BUTTERFLIES = {'white': (C('petal', 4), C('petal', 3)), 'yellow': (C('straw', 4), C('straw', 2)), 'blue': (C('blue', 4), C('blue', 2))}


def butterflies():
    out = {}
    for name, (wing, shade) in BUTTERFLIES.items():
        frames = []
        for rows in WINGS:
            c = Cel(7, 5)
            c.map(0, 0, rows.split('|'), {'a': wing, 'b': shade, 'k': C('ink', 0)})
            frames.append(c)
        out['butterfly_' + name] = (frames, {'foot': [3, 3]})
    return out


def flowers():
    out = {n: drawn(rows, {**GREEN, 'K': C('amber', 4), **PETALS[n.split('_')[1]]}) for n, rows in FLOWERS.items()}
    out['clover'] = drawn(CLOVER, {'a': C('leaf', 4), 'g': C('leaf', 3), 's': C('leaf', 2), 'w': C('plaster', 5), 'W': C('petal', 3)})
    out.update({n: drawn(rows, key, True) for n, (rows, key) in MUSHROOMS.items()})
    star = {'L': C('water', 5), 'l': C('water', 4), 'm': C('water', 3), 'n': C('water', 2), 's': C('water', 2), 'w': (C('petal', 4), C('water', 5)), 'W': (C('plaster', 5), C('plaster', 5)), 'y': (C('flame', 3), C('flame', 4))}
    out['herb'] = drawn(HERB, {**GREEN, **star}, True)
    return out


def blade(c, x, y, tall, lean, tones, wide=1, ramp='leaf'):
    """One blade: up from (x, y), leaning more and more; its tones from foot to tip."""
    for i in range(tall):
        f = i / max(1, tall - 1)
        for k in range(wide if f < .6 else 1):
            c.dot(round(x + lean * f * f) + k, y - i, C(ramp, tones[min(len(tones) - 1, int(f * len(tones)))] - k))


def reeds():
    """Bulrushes: `_wet` in the water, with a ring of light where they leave it, the others on the land by it, among short grass."""
    out = {}
    for n, (blades, cobs) in enumerate((
            (((3, 13, -2), (5, 17, 1), (6, 11, 3), (8, 18, -1), (10, 14, 3), (12, 10, 2)), ((5, 21, 0), (9, 18, 1))),
            (((3, 15, 2), (4, 10, -2), (7, 18, -2), (8, 13, 3), (11, 17, 1)), ((6, 22, 1),)),
            (((2, 9, -1), (4, 16, -2), (6, 12, 2), (7, 19, 2), (10, 15, -1), (11, 11, 3)), ((3, 17, -1), (8, 23, 0), (12, 16, 1))),
            (((3, 11, -2), (5, 14, 2), (7, 9, -1), (8, 16, 3), (11, 12, 2)), ()))):
        for wet in (False, True):
            c = Cel(19, 29)
            for k, (x, tall, lean) in enumerate(blades):
                blade(c, x + 1, 24 + k % 2, tall, lean, ((2, 3, 4), (2, 3, 4, 5), (3, 4, 5))[k % 3])
            for x, tall, lean in cobs:
                blade(c, x + 1, 25, tall, lean, (2, 3, 3))
                for j in range(5):
                    c.dot(x + 1 + lean, 25 - tall + j, C('timber', 4 if j < 2 else 3)); c.dot(x + 2 + lean, 25 - tall + j, C('timber', 1))
                c.dot(x + 1 + lean, 24 - tall, C('thatch', 4))
            for k, (x, *_) in enumerate(blades):
                if wet:
                    c.dot(x, 26, C('water', 5)); c.dot(x + 1, 26, C('water', 4))
                else:
                    blade(c, x + k % 2, 26 - k % 3 // 2, 3 + k % 2, (-1, 1, 0)[k % 3], ((1, 2, 3), (2, 3))[k % 2])
            if not wet:                                       # and at either side of it
                blade(c, blades[0][0] - 1, 26, 4, -1, (2, 3)); blade(c, blades[-1][0] + 2, 26, 5, 1, (1, 2, 3))
            out['reed_%d%s' % (n + 1, '_wet' * wet)] = trim(c, line=False)
    return out


def fireweed():
    """What flowers first where the fire went: red stalks in narrow leaves, each a spire of pink, open below and still in bud at its tip."""
    out = {}
    for n, stalks in enumerate((
            ((12, 23, 1), (8, 20, -1), (16, 17, 2), (4, 15, -2), (20, 12, 3)),
            ((14, 21, 1), (7, 18, -1), (11, 14, 1), (3, 11, -2)),
            ((5, 15, -1), (9, 11, 1), (2, 8, -1)))):
        c = Cel(28, 31)
        for k, (x, tall, lean) in enumerate(stalks):
            foot, blooms = 27 + k % 2, round(tall * .42)
            for i in range(tall):
                at, y = round(x + 2 + lean * (i / tall) ** 2), foot - i
                if i < blooms:
                    c.dot(at, y, C('tile', 1))
                    if i % 2:
                        side = 1 if (i // 2 + k) % 2 else -1
                        c.dot(at + side, y - 1, C('leaf', 3)); c.dot(at + 2 * side, y - 2, C('leaf', 4 if side < 0 else 2)); c.dot(at - side, y, C('leaf', 2))
                    continue
                f = (i - blooms) / (tall - blooms)
                wide = 2 if f < .4 else 1 if f < .78 else 0
                for d in range(-wide, wide + 1):
                    if wide and abs(d) == wide and (i + d + k) % 2:
                        continue                                # ragged at its edges
                    tone = 0 if f > .86 else 1 if f > .7 or d > 0 or (i + d) % 3 == 0 else 3 if d < 0 and f < .5 and i % 2 else 2
                    c.dot(at + d, y, C('petal', tone))
            blade(c, x + 1, foot, 3 + k % 2, -2, (2, 3)); blade(c, x + 3, foot, 3, 2, (1, 2))
        out['fireweed_%d' % (n + 1)] = trim(c, line=False)
    return out


def meadow():
    """Tall grass in seed, and heather."""
    out = {}
    for n, blades in enumerate((
            ((2, 8, -2), (4, 14, -2), (5, 10, 1), (7, 16, 1), (9, 12, -1), (10, 15, 3), (12, 9, 3)), ((3, 12, -3), (4, 9, -1), (6, 15, -1), (8, 11, 2), (9, 17, 2), (12, 13, 2), (12, 7, 3)),
            ((2, 7, -1), (4, 11, -3), (6, 13, 0), (7, 9, 2), (9, 14, 1), (11, 11, 3)))):
        c = Cel(20, 21)
        for k, (x, tall, lean) in enumerate(blades):
            blade(c, x + 2, 18, tall, lean, ((1, 2, 4), (1, 2, 4, 5), (0, 1, 2))[k % 3], ramp='grass')
            if k % 3 == 1:  # in seed
                for j in range(3):
                    c.dot(x + 2 + lean + (j % 2), 18 - tall + j, C('thatch', 5 - j % 2))
        for x in range(4, 16):
            c.dot(x, 18, C('grass', 1 - x % 3 // 2))
        out['grass_tall_%d' % (n + 1)] = trim(c, line=False)
    ling = {**GREEN, 'R': C('petal', 2), 'r': C('petal', 1), 'x': C('petal', 0), 'v': C('lilac', 2), 'V': C('lilac', 3)}
    out['heather_1'], out['heather_2'] = (drawn(rows, ling) for rows in HEATHER)
    return out


TWIGS = {'twig_snow_1': '''
.......T...
.T.....t...
..t...T..T.
..Tt.wt.t..
....ttT....
.....tT.tT.
......tt...
......tT...
....wwtTv..
..wwwvtvuu.
...vvuuuu..''', 'twig_snow_2': '''
..T........
...t...ww..
.T..t.tT...
..tt.tT..T.
....tT..t..
.....tTt...
.....tT....
...wwtTvv..
.wwwvvuuuu.
...vvuuu...'''}


def wintered():
    """What the snow has not covered: last summer's grass, gone to straw, and the odd twig, a little drift at the foot of each."""
    out = {}
    for n, blades in enumerate((
            ((3, 8, -3), (5, 12, -2), (6, 7, 2), (8, 13, 2), (9, 9, 4)), ((3, 7, -2), (5, 10, -2), (7, 13, 1), (9, 8, 3)),
            ((4, 9, -3), (5, 6, 2), (7, 11, 2)))):
        c = Cel(19, 19)
        for k, (x, tall, lean) in enumerate(blades):
            blade(c, x + 3, 15, tall, lean, ((1, 2, 3), (1, 2, 3, 4), (0, 1, 2))[k % 3], ramp='straw')
            if k % 2:  # an empty ear
                c.dot(x + 3 + lean, 15 - tall, C('straw', 3)); c.dot(x + 4 + lean, 16 - tall, C('straw', 2)); c.dot(x + 4 + lean, 17 - tall, C('straw', 1))
        left, right = blades[0][0], blades[-1][0] + 6
        for x in range(left, right + 1):
            c.dot(x, 15, C('snowfield', 5 if x < (left + right) / 2 else 3))
        for x in range(left - 1, right + 2):
            c.dot(x, 16, C('snowfield', 4 if x < left + 3 else 2))
        out['straw_%d' % (n + 1)] = trim(c, line=False)
    key = {'T': C('timber', 1), 't': C('timber', 3), 'w': C('snowfield', 5), 'v': C('snowfield', 3), 'u': C('snowfield', 2)}
    out.update({n: drawn(rows, key) for n, rows in TWIGS.items()})
    return out


def bush(w, h, seed, lumps, ramp='leaf', dots=(), snow=False, **look):
    """A crown that sits on the ground. `dots` (x, y, rows, key): its flowers or berries."""
    c = crown(w, h, lumps, seed, ramp, **look)
    if snow:  # it lies where the sky sees the leaves
        sky = crown(w, h, lumps, seed, ramp, **{**look, 'sun': (-.2, -1), 'calm': -.15})
        c.fill((quiet(np.where(sky.a & c.a, sky.c % 8 >= 4, -1), 40) == 1), 'snow', c.c % 8 + 1)
    c.c[ROOM + h - 2:] = -1
    row = np.nonzero(c.a[ROOM + h - 3])[0]
    c.c[ROOM + h - 3, [*row[:2], *row[-2:]]] = -1
    for x, y, rows, key in dots:
        c.map(x + ROOM, y + ROOM, rows, key)
    return trim(c)


def fern(w, h, fronds):
    """Fronds thrown from one heart, the back ones first: a rib in the sun, its teeth hanging under it in the shade."""
    c = Cel(w, h)
    x0, y0 = w // 2, h - 3
    c.fill(np.hypot((np.mgrid[0:h, 0:w][1] - x0) / 4, (np.mgrid[0:h, 0:w][0] - y0) / 2.2) < 1, 'leaf', 1)
    for dx, dy, tone in fronds:
        way = []
        for s in np.linspace(0, 1, 90):
            at = (round(x0 + dx * s ** 1.2), round(y0 - dy * np.sin(s * 2.2)))
            if at not in way:
                way.append(at)
        n = len(way)
        steep = abs(dx) < dy * .45
        for i, (x, y) in enumerate(way):
            f = i / n
            long = int(round(3.4 * min(1, f * 3) * (1 - f) ** .6)) - (i % 2)
            for j in range(1, max(long, 1 if f < .9 else 0) + 1):  # teeth
                c.dot(x + (j if dx > 0 else -j) * (1 if steep else 0), y + (0 if steep else j), C('leaf', max(tone - 1 - (j > 1), 1)))
        for i, (x, y) in enumerate(way):
            c.dot(x, y, C('leaf', tone + (.25 < i / n < .8)))
    return trim(c, line=False)


def low():
    """What grows to the knee: bushes, ferns, saplings; and what is left of trees: stumps and logs."""
    out = {}
    out['bush_1'] = bush(34, 24, 15, [(9, 17, 8, 7, 0), (25, 17, 8, 7, -.1), (16, 11, 9, 8, .2), (18, 19, 10, 6, 0)])
    out['bush_2'] = bush(36, 23, 24, [(12, 14, 9, 8, -.05), (27, 17, 7, 6, .05), (19, 12, 6.5, 6.5, .02), (6, 17, 5, 5, .1), (11, 9, 6.5, 5.5, .2), (24, 15, 5, 4, .16), (17, 17, 6, 4.5, .1)], 'pine', bright=4, calm=.16, shape=SMALL, gap=(3, 2), fray=4)
    white = {'w': C('plaster', 5), 'W': C('plaster', 4), 'r': C('red', 4)}
    out['bush_3'] = bush(38, 27, 21, [(11, 18, 9, 8, .1), (27, 18, 9, 8, -.05), (19, 11, 10, 8, .2), (19, 21, 11, 6, .05)], dots=[(x, y, ['ww', 'Wr'], white) for x, y in ((7, 14), (15, 8), (22, 11), (13, 19), (28, 15), (23, 19), (31, 21))], bright=6, calm=.2)
    red = {'R': C('red', 4), 'r': C('red', 2), 'x': C('red', 1)}
    out['bush_berry'] = bush(32, 24, 28, [(9, 16, 8, 7, .1), (23, 16, 8, 7, -.05), (16, 11, 9, 7, .15), (16, 19, 10, 6, .05)], dots=[(x, y, ['Rr', 'rx'], red) for x, y in ((6, 14), (11, 9), (13, 15), (19, 10), (22, 16), (26, 13), (9, 19), (18, 19))], calm=.15)
    out['bush_snow'] = bush(32, 23, 33, [(9, 15, 8, 7, .1), (23, 15, 8, 7, -.05), (16, 10, 9, 7, .15), (16, 18, 10, 6, .05)], 'pine', snow=True, bright=4, calm=.25)
    out['bush_snow_2'] = bush(27, 19, 44, [(8, 12, 7, 6.5, .1), (18, 13, 7, 6, 0), (12, 9, 7, 6, .15)], 'pine', dots=[(x, y, ['Rr', 'rx'], red) for x, y in ((6, 11), (15, 9), (11, 14), (20, 13))], snow=True, bright=4, calm=.25)
    c = Cel(32, 23)
    for pts in ([(14, 19, 1.5), (9, 12, 1), (4, 8, .6)], [(14, 19, 1.5), (13, 11, 1), (10, 3, .6)], [(15, 19, 1.5), (20, 12, 1), (26, 8, .6)], [(9, 12, .8), (3, 14, .6)], [(9, 12, .8), (7, 6, .6)], [(13, 11, .8), (17, 4, .6)], [(20, 12, .8), (22, 4, .6)], [(21, 14, .8), (28, 15, .6)], [(12, 17, 1), (6, 18, .7)]):
        limb(c, pts, 'cinder', (4, 2, 1, 0))
    out['bush_burnt'] = trim(c)
    out.update({name: fern(*how) for name, how in FERNS.items()})
    c = Cel(20, 27)
    for pts in ([(9, 17, .8), (5, 12, .7)], [(9, 14, .8), (14, 10, .7)], [(9, 24, 1.3), (10, 16, 1), (9, 7, .7)]):
        limb(c, pts)
    out['sapling_1'] = trim(wear(c, crown(20, 27, [(5, 11, 4.5, 3.6, .1), (14, 9, 5, 4, 0), (9, 5, 5.5, 4, .2)], 7, shape=SMALL, gap=(3, 2), dark=2)), 9 + ROOM)
    c = Cel(20, 32)  # somebody drove a stake in for it and tied it with a ribbon
    limb(c, [(9, 29, 1.2), (10, 20, 1), (12, 10, .7)]); limb(c, [(10, 19, .8), (14, 15, .7)])
    c = wear(c, crown(20, 32, [(8, 11, 4.6, 4, .15), (15, 13, 4, 3.6, -.05), (12, 6, 5, 4.4, .2)], 12, shape=SMALL, gap=(3, 2), dark=2, calm=.1))
    for y in range(14, 30):
        c.dot(5 + ROOM, y + ROOM, C('timber', 5)); c.dot(6 + ROOM, y + ROOM, C('timber', 2))
    c.map(5 + ROOM, 20 + ROOM, ['RrrRr', 'xrrxr', 'r....', '.r...'], {'R': C('red', 3), 'r': C('red', 2), 'x': C('red', 1)})
    out['sapling_2'] = trim(c, 8 + ROOM)
    out.update(fallen())
    return out


def fallen():
    """A stump that will not have it and puts out a shoot; one the moss and the brackets have; a log, and a log with
    lodgers. Each once more under snow, its name ending in _snow."""
    out = {}
    for name, w, h, cx, r in (('stump_1', 30, 26, 14, 7), ('stump_2', 28, 24, 13, 6.4)):
        c = Cel(w, h)
        y = h - 3
        for pts in ([(cx - 4, y - 6, 2.6), (cx - 7, y - 2, 1.6), (cx - 11, y, .9)], [(cx + 4, y - 6, 2.6), (cx + 7, y - 2, 1.6), (cx + 11, y, .9)], [(cx - 2, y - 4, 2.6), (cx - 2, y, 1.6)], [(cx + 3, y - 4, 2), (cx + 4, y, 1.2)]):
            limb(c, pts)
        for x in range(int(cx - r), int(cx + r) + 1):  # the bark, plank by plank
            u = (x - cx) / r
            for yy in range(y - 10, y - 1 + int(1.6 * (1 - u * u))):
                c.dot(x, yy, C('timber', (4 if u < -.5 else 3 if u < .15 else 2 if u < .65 else 1) - (x % 3 == 0 and yy > y - 8 - x % 2)))
        c.fill(ellipse(h, w, cx, y - 10, r + .3, 3.3), 'timber', 5)
        for rx, ry, t in ((r - 1.6, 2.2, 4), (r - 3, 1.5, 5), (r - 4.6, .8, 4)):
            c.fill(ellipse(h, w, cx - .4, y - 10, rx, ry), 'timber', t)
        c.line(cx + 1, y - 10, cx + 4, y - 9, C('timber', 3))
        for snow in (False, True):
            k = Cel(w, h)
            k.put(c, 0, 0)
            if snow:
                drape(k, 'snow', cx - 12, cx + 12, 5, 9, (5, 5, 4, 3))
            if name == 'stump_1':
                k.map(cx + 6, y - 14, ['.L.LL', 'LLlL.', '.lls.', '..s..', '.s...', '.s...'], GREEN)
            else:
                if not snow:
                    drape(k, 'leaf', cx - 7, cx - 1, 3, 4)
                for x, yy in ((cx + 2, y - 6), (cx - 1, y - 3)):
                    k.map(x, yy, ['hhtt', 'wwwj'], {'h': C('amber', 4), 't': C('amber', 3), 'w': C('plaster', 4), 'j': C('amber', 1)})
            out[name + '_snow' * snow] = trim(k, cx)
    for name, lodgers in (('log_1', False), ('log_2', True)):
        c = Cel(40, 24)
        limb(c, [(12, 13, 1.4), (10, 8, 1)])  # where a bough was
        for x in range(4, 33):
            for yy in range(12, 22):
                u = (yy - 16.6) / 5
                if x == 4 and abs(u) > .55 or x == 5 and abs(u) > .85:
                    continue
                groove = (yy * 5 + x // 7 * 3) % 4 == 0 and (x * 3 + yy * 7) % 23 < 15
                c.dot(x, yy, C('timber', (4 if u < -.55 else 3 if u < .1 else 2 if u < .6 else 1) - groove))
        c.fill(ellipse(24, 40, 33, 16.6, 3.2, 5), 'timber', 5)
        for rx, ry, t in ((2.2, 3.7, 4), (1.4, 2.5, 5), (.7, 1.2, 3)):
            c.fill(ellipse(24, 40, 33, 16.6, rx, ry), 'timber', t)
        for snow in (False, True):
            k = Cel(40, 24)
            k.put(c, 0, 0)
            if snow:
                drape(k, 'snow', 4, 36, 4, 11, (5, 5, 4, 3))
            if lodgers:
                if not snow:
                    drape(k, 'leaf', 5, 16, 3, 7); drape(k, 'leaf', 21, 28, 2, 5)
                cap = {'R': C('red', 3), 'r': C('red', 2), 'x': C('red', 1), 'w': C('plaster', 5), 'v': C('plaster', 2)}
                k.map(16, 5, ['.Rrr.', 'RwrRr', 'rrrwx', '.vvv.', '.wwv.', '.wwv.', '.wwv.'], cap); k.map(22, 8, ['.Rr.', 'Rrwx', '.wv.', '.wv.'], cap)
            out[name + '_snow' * snow] = trim(k)
    return out


def rock(w, h, facets, ridges=(), tuck=(3, 1, 1), lifts=(), ramp='stone', moss=(), snow=(), extra=()):
    """Planes cut by hand: `facets` (tone, its corners), each over the last; `ridges` (x0, y0, x1, y1, tone): edges that
    catch the light, and cracks; `tuck`: how much its lowest rows draw in; `lifts` (x, wide): where grass has got under
    it; `moss`, `snow` (x0, x1, how deep, seed): what lies on it."""
    c = Cel(w, h)
    for tone, pts in facets:
        c.fill(poly(h, w, pts), ramp, tone)
    for x0, y0, x1, y1, tone in ridges:
        c.line(x0, y0, x1, y1, C(ramp, tone))
    c.fill(c.a, ramp, tidy(c.c % 8, c.a, 1))
    ys = np.nonzero(c.a)[0]
    for up, cut in enumerate(tuck):  # it narrows to its foot, or it is a hill
        row = ys.max() - up
        on = np.nonzero(c.a[row])[0]
        c.c[row, on[:cut]] = c.c[row, on[len(on) - cut:]] = -1
    for x0, n in lifts:
        c.c[ys.max(), x0:x0 + n] = -1
    c.shade(c.a & ~move(c.a, 0, -1) & (np.mgrid[0:h, 0:w][0] > h * .6), -1)
    for x0, x1, deep, seed in moss:
        drape(c, 'leaf', x0, x1, deep, seed, (5, 4, 3, 2))
    for x0, x1, deep, seed in snow:
        drape(c, 'snow', x0, x1, deep, seed, (5, 5, 4, 3, 2))
    for x, y, rows, key in extra:
        c.map(x, y, rows, key)
    return trim(c)


ROCKS = {  # w, h, planes, ridges and cracks, foot
    '1': (24, 17, ((2, ((1, 15), (1, 9), (4, 4), (10, 1), (16, 3), (21, 8), (22, 15))), (3, ((1, 15), (1, 9), (4, 5), (9, 7), (9, 15))), (1, ((14, 9), (21, 8), (22, 15), (12, 15))),
                   (3, ((12, 6), (16, 3), (20, 7), (14, 10))), (4, ((4, 4), (10, 1), (16, 3), (12, 6), (9, 8), (3, 8))), (4, ((1, 9), (4, 6), (5, 9), (3, 12)))),
          ((4, 4, 9, 1, 5), (2, 8, 4, 5, 5), (10, 8, 9, 13, 1), (12, 7, 15, 4, 5), (16, 11, 19, 10, 2)), (3, 1, 0), ((8, 3), (15, 2))),
    '2': (32, 20, ((2, ((18, 18), (18, 11), (22, 7), (28, 9), (30, 14), (30, 18))), (3, ((18, 11), (22, 7), (28, 9), (25, 12), (20, 13))), (1, ((25, 12), (28, 9), (30, 14), (30, 18), (23, 18))), (4, ((18, 11), (22, 7), (25, 8), (21, 11))),
                   (2, ((1, 18), (1, 11), (5, 5), (12, 2), (18, 5), (21, 12), (21, 18))), (3, ((1, 18), (1, 11), (6, 6), (12, 8), (11, 18))), (1, ((15, 11), (20, 10), (21, 18), (13, 18))),
                   (4, ((2, 9), (5, 5), (12, 2), (17, 4), (12, 8), (5, 10))), (3, ((13, 8), (17, 4), (20, 10), (15, 12)))),
          ((2, 9, 5, 5, 5), (5, 5, 11, 2, 5), (12, 9, 11, 16, 1), (4, 13, 8, 14, 2), (19, 10, 22, 8, 5), (13, 8, 16, 5, 5)), (4, 2, 1), ((10, 3), (20, 4))),
    '3': (22, 24, ((2, ((2, 22), (2, 11), (5, 4), (10, 1), (16, 4), (19, 12), (19, 22))), (3, ((2, 22), (2, 11), (5, 5), (10, 7), (10, 22))), (1, ((13, 12), (19, 11), (19, 22), (11, 22))),
                   (4, ((5, 4), (10, 1), (15, 3), (10, 7))), (4, ((2, 11), (5, 5), (8, 7), (6, 14), (3, 16)))),
          ((5, 4, 9, 1, 5), (3, 10, 4, 7, 5), (10, 8, 11, 14, 1), (11, 14, 9, 18, 1), (12, 8, 16, 8, 3), (14, 16, 17, 15, 2)), (4, 2, 1), ((7, 3), (13, 2))),
    '4': (36, 18, ((2, ((23, 16), (24, 10), (28, 7), (32, 9), (34, 13), (34, 16))), (3, ((24, 10), (28, 7), (32, 9), (28, 12))), (4, ((24, 10), (28, 7), (30, 8), (26, 11))), (1, ((29, 12), (32, 9), (34, 13), (34, 16), (28, 16))),
                   (2, ((8, 16), (9, 7), (14, 2), (21, 1), (26, 6), (27, 16))), (4, ((9, 8), (14, 2), (21, 1), (24, 4), (18, 7), (12, 10))), (3, ((9, 8), (12, 10), (18, 7), (17, 16), (8, 16))), (1, ((21, 10), (26, 7), (27, 16), (19, 16))),
                   (3, ((1, 16), (1, 11), (5, 8), (10, 10), (11, 16))), (4, ((1, 11), (5, 8), (9, 10), (5, 12))), (2, ((7, 12), (10, 10), (11, 16), (6, 16)))),
          ((9, 7, 14, 2, 5), (14, 2, 20, 1, 5), (2, 10, 5, 8, 5), (18, 8, 18, 13, 1), (24, 9, 27, 7, 5), (13, 11, 15, 14, 2)), (3, 1, 0), ((10, 3), (17, 4), (27, 3)))}
BOULDER = (46, 38, ((2, ((22, 36), (24, 18), (30, 10), (37, 11), (43, 20), (44, 30), (42, 36))), (3, ((24, 18), (30, 10), (37, 11), (39, 16), (31, 20))), (4, ((25, 17), (30, 10), (35, 11), (30, 16))), (1, ((34, 22), (43, 19), (44, 30), (42, 36), (31, 36))),
                    (2, ((3, 36), (1, 28), (2, 17), (8, 7), (17, 2), (25, 4), (31, 14), (32, 36))), (3, ((3, 36), (1, 28), (2, 17), (8, 8), (15, 14), (14, 28), (16, 36))), (4, ((3, 16), (8, 7), (17, 2), (25, 4), (23, 10), (15, 14), (8, 17))),
                    (3, ((15, 14), (23, 10), (25, 4), (29, 12), (25, 19), (17, 20))), (4, ((2, 19), (7, 17), (11, 19), (9, 27), (2, 29))), (1, ((23, 22), (30, 16), (32, 36), (20, 36))), (2, ((17, 20), (25, 19), (22, 27), (15, 27))),
                    (3, ((12, 36), (14, 30), (20, 27), (27, 30), (29, 36))), (4, ((14, 30), (20, 27), (25, 29), (19, 32))), (2, ((20, 32), (27, 30), (29, 36), (19, 36)))),
           ((8, 7, 17, 2, 5), (17, 2, 22, 3, 5), (3, 16, 7, 9, 5), (15, 14, 23, 10, 5), (14, 15, 13, 22, 1), (13, 22, 15, 26, 1), (4, 30, 9, 31, 2), (15, 29, 20, 27, 5), (30, 20, 33, 26, 0), (26, 16, 30, 10, 5), (36, 24, 41, 23, 2)),
           (5, 3, 2, 1, 1), ((9, 3), (28, 5)))


STANDING = {
    '1': (20, 36, ((2, ((2, 34), (2, 17), (4, 6), (8, 1), (13, 3), (16, 11), (17, 34))), (3, ((2, 34), (2, 17), (4, 7), (10, 8), (12, 34))), (1, ((13, 10), (16, 11), (17, 34), (13, 34))),
                   (4, ((4, 6), (8, 1), (13, 3), (10, 8))), (4, ((2, 17), (4, 7), (6, 8), (5, 16), (3, 24)))),
          ((4, 6, 7, 1, 5), (2, 16, 3, 8, 5), (10, 8, 13, 4, 5), (12, 10, 13, 18, 1), (13, 25, 12, 31, 1), (15, 17, 16, 20, 2)), (3, 1, 0), ((7, 3),)),
    '2': (24, 31, ((2, ((6, 29), (3, 14), (2, 5), (8, 2), (17, 3), (19, 9), (21, 29))), (3, ((6, 29), (3, 14), (2, 6), (13, 8), (14, 29))), (1, ((14, 8), (19, 8), (21, 29), (15, 29))),
                   (4, ((2, 5), (8, 2), (17, 3), (13, 8), (6, 8))), (4, ((2, 6), (6, 8), (6, 16), (4, 17)))),
          ((2, 5, 7, 2, 5), (8, 2, 16, 3, 5), (2, 7, 3, 13, 5), (14, 9, 15, 17, 1), (9, 13, 12, 17, 2), (17, 15, 18, 19, 2)), (3, 1, 0), ((11, 3),)),
    '3': (34, 21, ((2, ((22, 19), (21, 14), (25, 11), (31, 13), (32, 19))), (3, ((22, 19), (21, 14), (25, 11), (26, 16), (26, 19))), (4, ((21, 14), (25, 11), (31, 13), (26, 15))),
                   (2, ((2, 19), (2, 9), (4, 4), (9, 7), (12, 2), (17, 8), (18, 19))), (3, ((2, 19), (2, 9), (4, 5), (9, 8), (10, 19))), (1, ((13, 10), (17, 8), (18, 19), (12, 19))),
                   (4, ((4, 4), (9, 7), (12, 2), (16, 7), (11, 10), (5, 8)))),
          ((2, 9, 4, 4, 5), (9, 7, 11, 3, 5), (11, 10, 12, 15, 1), (22, 13, 25, 11, 5), (4, 13, 7, 15, 2)), (3, 1, 0), ((7, 2), (19, 2)))}


def rocks():
    """Grey stones with their moss, three somebody once stood on end, a few under snow, and two the dragon's breath went over."""
    out = {'rock_1': rock(*ROCKS['1'], moss=((7, 16, 2, 3),)), 'rock_2': rock(*ROCKS['2'], moss=((6, 17, 3, 5), (22, 27, 1, 6))),
           'rock_3': rock(*ROCKS['3'], moss=((7, 15, 3, 8),)), 'rock_4': rock(*ROCKS['4'], moss=((13, 25, 3, 9), (4, 8, 1, 2), (26, 31, 2, 4)))}
    daisy = (31, 4, ['.w.', 'wyw', '.w.', '.s.', '.sg', 'gs.', '.s.'], {'w': C('plaster', 5), 'y': C('amber', 3), 's': C('leaf', 3), 'g': C('leaf', 5)})
    out['boulder'] = rock(*BOULDER, moss=((9, 25, 4, 12), (31, 38, 2, 15), (16, 22, 1, 3)), extra=(daisy,))
    spiral = (4, 14, ['.111.', '1...1', '1.1.1', '1..1.', '.1...'], {'1': C('stone', 1)})
    posy = (7, 23, ['..rR..', '.wrr.R', 'rRrwrr', '.rgrg.', '..gsg.', '...s..'], {'r': C('red', 2), 'R': C('red', 4), 'w': C('plaster', 5), 'g': C('leaf', 4), 's': C('leaf', 2)})
    out['stone_1'] = rock(*STANDING['1'], moss=((6, 14, 2, 3),), extra=(spiral,))
    out['stone_2'] = rock(*STANDING['2'], moss=((9, 18, 3, 8),), extra=(posy,))
    out['stone_3'] = rock(*STANDING['3'], moss=((5, 14, 2, 5), (24, 30, 1, 2)))
    out['boulder_snow'] = rock(*BOULDER, snow=((3, 32, 7, 21), (29, 43, 5, 22)))
    out['rock_snow_1'] = rock(*ROCKS['2'], snow=((2, 20, 5, 21), (19, 28, 3, 22)))
    out['rock_snow_2'] = rock(*ROCKS['3'], snow=((3, 17, 6, 24),))
    out['rock_burnt_1'] = rock(*ROCKS['4'], ramp='cinder')
    out['rock_burnt_2'] = rock(*ROCKS['1'], ramp='cinder', extra=((8, 7, ['..r', '.o.', '.y.', 'yo.', 'o..', 'r..'], HOT),))
    return out


LEAVES = [RAMP[n] for n in ('leaf', 'pine', 'petal', 'tile', 'amber', 'mire', 'snow')]


def crown_box(c):
    """What of a tree the wind moves: x, y, w, h of its leaves, or the upper half of a bare one."""
    ys, xs = np.nonzero(np.isin(c.c // 8, LEAVES) & c.a)
    if len(ys) < 60:
        return [1, 1, c.w - 2, c.h // 2]
    return [int(xs.min()) - 1, int(ys.min()) - 1, int(np.ptp(xs)) + 3, int(np.ptp(ys)) + 3]


STILL = ('stump', 'log', 'rock', 'stone', 'boulder', 'mushroom') + SOWN_STILL


def pieces():
    """{name: (cel, facts)}: its foot (the middle of its base, on the row the outline ends) and what of it sways."""
    out = {}
    wood = trees()
    for name, c in {**wood, **tufts(), **flowers(), **reeds(), **fireweed(), **meadow(), **wintered(), **low(), **rocks(), **fields()}.items():
        facts = {'foot': c.foot}
        if name in wood:
            facts['sway'] = crown_box(c)
        elif not name.startswith(STILL):
            facts['sway'] = 'whole'
        for fact, names in (('lies', LIES), ('wade', WADED)):
            if name.startswith(names):
                facts[fact] = True
        out[name] = (c, facts)
    return {**out, **butterflies()}


if __name__ == '__main__':
    from seasons import year
    everything = pieces()
    looks = {name: [year(name, one, everything) for one in (cels if isinstance(cels, list) else [cels])] for name, (cels, _) in everything.items()}
    pack('nature', everything, sys.argv[1] if len(sys.argv) > 1 else WORLD, year=[{name: [one[k] for one in frames] for name, frames in looks.items()} for k in range(3)])
    print(len(everything), 'pieces')
