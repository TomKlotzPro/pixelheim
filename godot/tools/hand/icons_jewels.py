"""Amulets, brooches and rings, small and large (icons.py packs them).

An amulet hangs in its cord's or its chain's own narrow loop; a ring stands on its edge, a little turned, what it carries up.
One metal, one ramp: gold is gilt, silver silver, iron blackiron, bronze oldcopper, brass oldgold; bone and tooth are ivory.
"""
from things_shapes import *
from icons_flasks import bare, glass, tusk
from icons_shields import XX, YY, by_hand, lit


def band(c, ramp, cx, cy, rx, ry, rim, deep, tones=(4, 3, 2, 1, 0), lean=0, foot=0, face=None):
    """A ring on its edge, turned a little to the right: its near rim, `rim` thick (and `foot` more at its foot), the inside of the band
    in shade on the left, the outside of it on the right, `deep` wide. `lean`: degrees off upright. `face`: (ramp, tones) of the outside.
    Gives the masks of the rim, the inside and the outside."""
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    a = np.radians(lean)
    u, v = (xx - cx) * np.cos(a) + (yy - cy) * np.sin(a), (yy - cy) * np.cos(a) - (xx - cx) * np.sin(a)
    ring = lambda d, less=0, up=0: ((u - d) / (rx - less)) ** 2 + ((v + up) / (ry - less - up)) ** 2 <= 1
    near, hole = ring(0), ring(0, rim, foot / 2)
    whole = np.any([ring(d) for d in np.arange(0, deep + .1, .5)], axis=0)
    out, inside = whole & ~near, hole & ~ring(deep, rim, foot / 2)
    light = u / rx + v / ry
    c.fill(near & ~hole, ramp, np.select([light < -.62, light < .5, light < 1.05], tones[:3], tones[3]))
    c.fill(inside, ramp, np.where(v > ry * .45, tones[3], tones[4]))
    r, t = face or (ramp, tones[1:4])
    c.fill(out, r, np.select([v < -ry * .35, v < ry * .45], t[:2], t[2]))
    return near & ~hole, inside, out

SMALL = {
    'bone_charm': by_hand('''
.....uUUu.....
....U....u....
....u....U....
....U....u....
.....u..U.....
......uU......
.44...Uu...33.
4443..uU..3332
444333Uu333332
.43333uU33332.
433333Uu333222
4332..uU..3222
.32........22.''', ivory='.1234', umber='..uU'),
    'moon_pendant': by_hand('''
.....2332.....
....3....2....
....2....3....
....3....2....
.....2332.....
.....44433....
...4444..33...
..4443........
..4443........
..4443.......2
..44433.....22
...44333...32.
....33333322..
......33222...''', silver='.1234'),
    'wolfstooth_collar': by_hand('''
...dddddddd...
.ddd......ddd.
dl..........dd
LL..........ll
LLl........lll
LLLl......llll
.LLLLllllllll.
..LoLLIillol..
....l.wW.l....
......443.....
.....443......
.....443......
....443.......
....43........''', oxblood='.dlL', ivory='.1234', wine='..wW', iron='..oiI'),
    'gulp_tooth': by_hand('''
.....gGGg.....
....G....g....
....g....G....
....G....g....
.....g..G.....
..GGG.Gg.ggf..
.GWGGGGGggggf.
.GWGGGGgggggf.
.GGGGGggggggf.
.gGGggggggff..
..IIiffffiij..
..IIi....iij..
...Ii....ij...
...I......j...''', gilt='..fgG', ivory='..jiI', plaster='.....W'),
    'inkwell_charm': by_hand('''
.....uUUu.....
....U....u....
....u....U....
....U....u....
.....tTTt.....
.....TTtt.....
...waabbbbc...
..wabbbbbbbc..
..a33333332c..
..aw2211111c..
..aw2111110c..
..a21111100c..
..c11111000c..
...ccccccdd...''', umber='..uU', oldgold='..t.T', ice='.dcbaw', glacier='0123'),
    'rabbit_foot': by_hand('''
........GGgg..
.......G....g.
.......g....G.
.......G....g.
........GGgf..
.......554432.
......5554432.
.....55544322.
....55544432..
..w55544432...
.wwww554432...
wwvwww4432....
wvwwvww3......
.n.wn.n.......''', gilt='..fgG', hide='..2345', ivory='...vw', cocoa='.n'),
    'fang_necklace': by_hand('''
....uUUUUu....
..uU......Uu..
.U..........u.
.u..........U.
.U..........u.
.44........33.
.443......332.
.343U....u.32.
..4.44..33.2..
....443333....
.....4.43.....
.......43.....
.......4......''', umber='..uU', ivory='.1234'),
    'lion_brooch': by_hand('''
....Gf.Gf.f...
..GGfGfGffFf..
.GfGf444ffFfF.
.ffG444443fFF.
GfG44444433fFf
fGf4F4443F3FfF
Gff4kk43kk3fFF
.fG444443333fF
Gff444FF333fF.
.fGf44kk33FfFF
..ff4kkkk3FfF.
..Gf4WrrW3fF..
...ff4kk3fFF..
....fF43F.F...''', gilt='.FfG', crown='....4', ivory='...W', madder='..r', amber='....3'),
    'owl_brooch': by_hand('''
.4.........2.
.44.......22.
.44433333322.
.44444344332.
.42RR232RR21.
.42Rr2b2Rr21.
.44322b22332.
..4444b3333..
.32444443312.
.32422422312.
.32444443312.
..324224312..
....bb.bb....
4444444333332''', silver='01234', red='.qrR', slate='..b'),
    'hawk_brooch': by_hand('''
............55
..........5543
........555431
.......5544313
......55443132
.....554431321
.....54431321.
.....5443213..
.555.5443321..
55y55111113.33
55445554443333
5.444444333222
5..3333332.333
..........222.''', oldcopper='012345', gilt='...y'),
    'lodestone_charm': by_hand('''
.........uUUu.
........U....u
........u....U
........U....u
....555.uU..U.
..55444UuUu3..
.544443uUu22..
.4444333u2221.
44433333222211
44333332222211
.3333222222110
.332222221110.
..2221111100..
...11110......''', umber='..uU', stone='012345'),
    'band_of_grit': by_hand('''
...55554443...
...54444332...
...53443222...
...53321222...
...43211112...
..43211111022.
.443000000221.
.430......021.
443........022
443........021
443........021
.443......0221
.444300002211.
...4333222....''', blackiron='01234', iron='....5'),
    'ring_of_clarity': by_hand('''
......w.......
.....wab......
.....abbc.....
....wabbbc....
....abTbbd....
....abtTbd....
....3cbbd2....
...43.dd.22...
..43......21..
..4........1..
..41......01..
..43......21..
...4311222....
....43322.....''', silver='01234', ice='.cdbaw', flame='..tT'),
    'quickstep_ring': by_hand('''
.w..........b.
.wa........bb.
.waa......abc.
.waab.Gg.aabc.
..waabGgaabc..
...abbggbbc...
....GGGggf....
...Gg....gf...
..Gg......gf..
..Ge......ef..
..Gg......gf..
...Gge..egf...
....Gggggf....
......gf......''', gilt='.efgG', mist='..cbaw'),
    'duelists_ring': by_hand('''
......GG......
.....G43g.....
....G4322g....
...G432211g...
..G43221110f..
...g321110f...
..G.g2110f.f..
.Gge.g10f.eff.
.Gg...ff...ff.
.Gg........ff.
.Gge.......ff.
..Gge.....ef..
...GGgeeeff...
.....ggff.....''', gilt='.efgG', jet='012345'),
    'drowned_signet': by_hand('''
...SSSSSsst...
...S442222t...
...S344222t...
...s224422t...
..5.s22442.2..
.54..s2242..MM
.43...tt...2Mm
43..........2M
43..........2m
43..........2.
543........22.
.543......22..
..5443333222..
....433322....''', silver='..tsS', bog='012345', moss='...mM'),
    'kings_signet': by_hand('''
....GGGGgg....
...GWGggggf...
..GGqggqggqf..
..Ggrgqrqgrfe.
..Ggrrrrrrrfe.
..ggrRRRRRrfe.
...ggggggffe..
..GGgffffffe..
.GGge....eff..
.Gge......ff..
.Gge......ff..
.GGge....eff..
..GGgeeeeff...
...GGgggff....''', gilt='.efgG', madder='.qrR', plaster='.....W'),
    'garnet_ring': by_hand('''
....SRRRss....
...SWWRRssr...
...RWRRsssr...
...RRRssrrr...
..4.Rssrrq.2..
..44.srrq.22..
..4433332211..
.430......021.
.430.......21.
43.........021
430........021
.430......021.
.44330000221..
...43333221...''', silver='01234', red='qrsRST', plaster='.....W'),
    'sapphire_ring': by_hand('''
...RRRRRRss...
..RSWSRRRssr..
..RSSRRRsssr..
..RRRRRssssr..
..sssssssrrq..
..4.rrrrrq.2..
..4433332211..
.430......021.
.430.......21.
43.........021
430........021
.430......021.
.44330000221..
...43333221...''', silver='01234', blue='qrsRST', plaster='.....W'),
    'skaters_ring': by_hand('''
.......wwwa...
.....wwaaabbc.
.....waacaabbc
.....3aabcabbc
....4333bbccc.
...4430022211.
..4430....021.
.4430.....021.
.430......021.
.430......021.
.430.....0221.
.4330000221...
..433322211...
....33222.....''', silver='01234', ice='..cbaw'),
    'fenwicks_locket': by_hand('''
......gGGg....
.....G....g...
.....g....G...
......G..g....
.......Gg.....
......GGGgg...
.GGG.GwwwwwgE.
GGGgEGwhhhwgE.
GRRgEGhhSShgE.
GRrgEGhSXShgE.
GrqgEGhSSShgE.
GgggEGhhShhgE.
.ggE.GgpppgE..
......ggEEE...''', oldgold='.eEgGH', cocoa='..h', skin='..sSX', red='.qrR', ivory='...w', woad='..p'),
    'marens_promise': by_hand('''
............44
....444433.43.
..4433333333..
.435411115432.
.434411114332.
.4311xYYx1132.
4311xYYyyx1132
4311yYyyyx1122
.3111yyxx1122.
.325411114322.
.334311113222.
..3322222222..
.33.222222....
33............''', tarnish='012345', gilt='..xyY'),
    'mermaid_comb': by_hand('''
....44444....
..444P4P433..
.4P44P4P44P3.
.4P44P4P43P3.
44P44P4P43P33
444P4P4P4P333
4444444433333
3333333322222
4.4.4.4.g.3.3
4.4.4.4gG.3.3
4.4.4.4.gG3.3
4.4.4.4.3gG.3
4.4.4.4.gG3.3
3.3.3.3gG.2.2''', ivory='.1234', petal='..pP', moss='...gG'),
}


# ------------------------------------------------------------------ large: what hangs

def both(rows):
    """The left half of a thing that is the same on both sides, and its right half a tone further from the light."""
    dim = str.maketrans('12345', '01234')
    return [r + r[::-1].translate(dim) for r in rows.split()]


def cord(c, ramp, x=8, y=1, tones=(3, 2, 1)):
    """The loop a thing hangs by, 12 wide and 10 high, a link light and a link dark."""
    c.map(x, y, """
....aaba....
..ba....bb..
.a........c.
.b........b.
.a........b.
.a........c.
.b........b.
..a......b..
..a......c..
...b....b...""".split(), {n: C(ramp, t) for n, t in zip('abc', tones)})


def bone_charm(c):
    """The crack across it has knitted: whatever it was, it walked on."""
    cord(c, 'umber')
    m = (np.abs(YY - 18) <= 2.6 + ((XX - 13.5) / 11) ** 2) & (np.abs(XX - 13.5) < 10)
    for x, y in ((4.5, 14.9), (4.3, 21.2), (22.5, 14.9), (22.7, 21.2)):
        m |= ellipse(28, 28, x, y, 3.4, 3.4)
    c.fill(m, 'ivory', 3)
    c.fill(m & ~move(m, 1, 2) & (XX < 19), 'ivory', 4); c.fill(m & ~move(m, 2, 2) & (XX < 8), 'ivory', 4)
    c.fill(m & ~move(m, 0, -2), 'ivory', 2); c.fill(m & (XX > 21) & (XX + YY > 42), 'ivory', 2); c.fill(m & ~move(m, -1, -1) & (XX + YY > 34), 'ivory', 1)
    c.map(3, 17, ['12.', '.12', '12.'], key(ivory='.123')); c.map(22, 17, ['.21', '21.', '.21'], key(ivory='.123'))
    c.map(17, 15, ['1.', '14', '.1', '.1', '1.', '1.'], key(ivory='.1..4'))
    c.map(11, 10, """
.uU.uv
..Uuv.
..uU..
.kUvk.
.UUukv
UuukvU
ukkUUv
kUUuvk
UuukvU
ukkUUv
kUUuvk
.ukkv.""".split(), key(umber='.vuU'))


def moon_pendant(c):
    """Beaten thin at the horns. The drop in its lap keeps the hour."""
    cord(c, 'silver', 6)
    m = ellipse(28, 28, 12.4, 17.3, 9.6, 9.3) & ~ellipse(28, 28, 16.8, 15.2, 7.6, 7.4)
    c.fill(m, 'silver', 3)
    c.fill(m & (lit(XX, YY, 12.4, 17.3, -6) == 0), 'silver', 4)
    c.fill(m & (lit(XX, YY, 12.4, 17.3, 5) == 1), 'silver', 2); c.fill(m & ~move(m, -1, -1) & (YY > 20), 'silver', 1)
    inner = m & grow(ellipse(28, 28, 16.8, 15.2, 7.6, 7.4)) & (YY > 12)
    c.fill(inner, 'hoar', 3)
    for x, y in ((5, 17), (8, 22)):
        c.map(x, y, ['.22', '2..', '2.4'], key(silver='01234'))
    c.map(15, 10, ['.3..', '.2..', '.3..', '.w..', 'waa.', 'wab.', 'aabb', 'abbc', '.bc.'], key(silver='01234', ice='.dcbaw'))


def wolfstooth_collar(c):
    """The hunger went in at the root and is still on its way down."""
    turn = lambda d, less=0: ellipse(28, 28, 13.5, 6.4 + d, 12.6 - less, 5.4 - less)
    near = np.any([turn(d) for d in np.arange(0, 4.6, .5)], axis=0) & ~turn(0)
    c.fill(turn(0) & ~turn(4) & ~turn(1.2, 1.4), 'oxblood', 1); c.fill(turn(0) & ~turn(1), 'oxblood', 2)
    c.fill(near, 'oxblood', 3 - lit(XX, YY, 13.5, 10, 4))
    c.fill(near & ~move(near, 0, 1) & (XX < 18), 'oxblood', 4); c.fill(near & ~move(near, 0, -1), 'oxblood', 1)
    for x, y in ((3, 9), (8, 12), (18, 12), (23, 9)):
        c.map(x, y, ['Ii', 'io'], key(iron='..oiI'))
    lay(c, tusk, (14.4, 17.5), (15.6, 22), (9.6, 26.4), 3, .5, 'ivory', (4, 3, 2))
    c.map(11, 14, """
.kkkkkk..
kWwwwqqk.
kWwwwwqq.
.Wwwwwq..
.4Ww3wq..
.4Ww3w...
..4w3....
..4w.....""".split(), key(wine='.qwW', ivory='...34'))
    c.map(11, 10, ['.IIIi.', 'Ik..ko', 'Ik..ko', 'IIiioo', '.iioo.'], key(iron='..oiI'))
    bare(c)


def gulp_tooth(c):
    """It bites: the last link of its own chain has teeth marks, and is not coming out."""
    cord(c, 'gilt', tones=(4, 2, 2))
    c.map(5, 9, """
...GGGG..ggggg....
..GGGGGG.gggggff..
.GGWWGGGggggggfff.
.GWWGGGGggggggfff.
GGWGGGGGgggggggfff
GGGGGGGggggggggfff
GGGGGGGgggggggffff
.GGGGggggggggfffe.
.gGGgggggggffffee.
.ggfggggffffeffee.
..IIfffeeeefiije..
..IIIiiiekeiiijj..
..IIIiij..Iiiijj..
...IIiij..Iiijj...
...IIiij...iijj...
....Iij....iij....
....Ii......ij....""".split(), key(gilt='.efgG', ivory='.jiI', plaster='.....W'))
    c.rect(12, 9, 15, 10, -1); c.map(11, 10, ['G....g', 'gG..ge', '.Gffe.', '..ee..', '..e...'], key(gilt='.efgG'))


def inkwell_charm(c):
    """A drop got out, as one always does; the cord has the blue of every thumb that tied it."""
    cord(c, 'umber')
    glass(12, [(9, 18), (7, 20), (6, 21)] + [(5, 22)] * 10 + [(6, 21), (7, 20)], 16, 'glacier', up=-1)(c)
    c.map(10, 9, """
.TTTtt.
TTTTttQ
TTTttQQ
.QQQQQ.""".split(), key(oldgold='.QtTB'))
    c.map(17, 11, ['.i.', '.ii', '.Ii', '..i', '..i'], key(glacier='.i.I'))
    for x, y, t in ((11, 10, 2), (12, 10, 2), (9, 6, 2), (9, 7, 1), (18, 7, 1), (18, 8, 1)):
        c.dot(x, y, C('glacier', t))


def rabbit_foot(c):
    """The rabbit's own opinion is not recorded."""
    cord(c, 'gilt', x=14, tones=(4, 2, 2))
    c.map(1, 9, """
...............GGGgff
...............GGgggff
..............eGGeggef
.............55e44e33e
............5554443332
...........5554444332
.........555554444332
.........55554444333222
.......555555444433322
......555555444433322
.....w555554444333222
...wwww5ww4444333322
..wwwwwwwww443333222
.wwwwwwwwwww4433222
wwwwwwwwwwwwv43322
wwwwvwwwwwvwww322
wwvv.wwwwv.wwvv
.N...vNvv...Nv""".split(), key(gilt='.efgG', hide='..2345', ivory='..vw', jet='...N'))


def fang_necklace(c):
    """Four from the pack, and in the middle the one that led it."""
    t = np.radians(np.arange(0, 360, 1.5))
    down = np.sin(t) > 0
    path = np.stack([13.5 + 11.6 * np.cos(t) * np.where(down, 1 - .25 * np.sin(t), 1), 8 + np.where(down, 9.5, 6.4) * np.sin(t)], 1)
    for i, (x, y) in enumerate(path):
        c.dot(round(x), round(y), C('umber', 3 if (i // 7) % 2 and x < 20 else 2))
    for (x, y), (bx, by), (dx, dy), r in (((3.6, 11), (1.6, 15), (3, 19), 1.7), ((23.6, 11), (25.4, 15), (24, 19), 1.7),
                                         ((7.8, 14.6), (6.4, 19), (8.6, 23), 2), ((19.4, 14.6), (20.8, 19), (18.6, 23), 2), ((13.5, 17), (12.4, 22), (14.6, 26.6), 2.5)):
        lay(c, tusk, (x, y), (bx, by), (dx, dy), r, .4, 'ivory', (4, 3, 2) if x < 15 else (3, 3, 2))
        c.rect(int(round(x - r * .7)), int(y) - 1, int(round(x + r * .7)), int(y), C('cocoa', 2)); c.rect(int(round(x - r * .7)), int(y) - 1, int(x), int(y) - 1, C('cocoa', 4))
    for x, y in ((5, 13), (10, 16), (16, 16), (21, 13)):
        c.map(x, y, ['43', '32'], key(blackiron='01234'))
    bare(c)


def lodestone_charm(c):
    """It never hangs straight down: north is over there, and it leans that way like a dog on a lead."""
    cord(c, 'umber', x=14)
    face = lambda pts, t: c.fill(poly(28, 28, pts), 'stone', t)
    face([(6, 11), (13, 8), (19, 9), (22, 14), (20, 20), (13, 25), (5, 26), (1, 21), (2, 15)], 2)
    face([(2, 15), (6, 11), (13, 8), (11, 14), (6, 17)], 4); face([(13, 8), (19, 9), (18, 14), (11, 14)], 3)
    face([(2, 15), (6, 17), (5, 26), (1, 21)], 3); face([(19, 9), (22, 14), (20, 20), (15, 20), (18, 14)], 1); face([(20, 20), (13, 25), (5, 26), (10, 22), (15, 20)], 1)
    c.line(3, 14, 6, 11, C('stone', 5)); c.line(7, 11, 12, 8, C('stone', 5)); c.line(2, 16, 2, 19, C('stone', 4)); c.line(13, 25, 20, 20, C('stone', 0)); c.line(6, 26, 12, 25, C('stone', 0))
    c.map(8, 18, ['.33', '33.'], key(stone='...3')); c.map(3, 21, ['2.', '22', '.2'], key(stone='..2')); c.map(17, 17, ['.0', '00'], key(stone='0'))
    c.map(13, 9, """
.....uUu.
....UuUu.
...UuvUu.
..UuvUuv.
.kUuUuv..
.kkkuv...
..kkk....""".split(), key(umber='.vuU'))

# ------------------------------------------------------------------ large: rings

def band_of_grit(c):
    """One iron, one heat: a stud with four hammered faces, and a band that has never been polished."""
    band(c, 'blackiron', 12, 17, 10.4, 9.4, 2.8, 3.6, (4, 3, 2, 1, 0), foot=1.2)
    c.map(22, 13, ['33.', '332', '111'], key(blackiron='01234'))
    stud = poly(28, 28, [(7, 1), (20, 1), (21, 2), (21, 11), (20, 12), (7, 12), (6, 11), (6, 2)])
    d, e = (XX - 13.5) / 7.5, (YY - 6.5) / 5.5
    c.fill(stud, 'blackiron', np.select([-e > abs(d), -d >= abs(e), d >= abs(e)], [4, 3, 2], 1))
    c.fill(stud & ~move(stud, 1, 1) & (XX + YY < 18), 'iron', 3); c.rect(7, 1, 12, 1, C('iron', 4)); c.rect(6, 2, 6, 5, C('iron', 4))
    c.fill(stud & ~move(stud, -1, -1) & (XX + YY > 18), 'blackiron', 0)
    c.map(12, 5, ['44.', '433', '.31'], key(blackiron='01234'))
    c.map(3, 14, ['4', '5', '5', '4'], key(blackiron='01234', iron='....5'))


def ring_of_clarity(c):
    """A thought, caught at the moment it lit; and one small bubble, its breath."""
    band(c, 'silver', 12, 18.4, 9, 8, 1.6, 2, foot=1)
    c.map(8, 1, """
.....w......
....waa.....
....wab.....
...waabb....
...wabbbc...
..waabbbbc..
..wabbbbbc..
.waabbbbbcc.
.wabbbbbbcc.
.wabbbbbbccd
.aabbbbbbccd
.abbbbbbcccd
.cbbbbbbccd.
..ccbbbcccd.
...cccccdd..""".split(), key(ice='.dcbaw'))
    c.map(12, 7, ['.T..', '.TT.', 'tT..', 'tTt.', '.tt.', '..o.'], key(flame='.otT'))
    c.dot(15, 6, C('ice', 5))
    c.map(8, 12, ['44........21', '.43......22.', '.433....221.', '..33333222..'], key(silver='01234'))


def quickstep_ring(c):
    """The wings are only as big as a promise needs."""
    band(c, 'gilt', 12.6, 18.4, 7.8, 7.8, 1.6, 2, (4, 3, 2, 1, 0), foot=.8)
    wing = """
w...........
ww..........
waw.........
.waw........
bwaaw.......
bbwaaw......
.bbaaaw.....
.cbbaaaww...
..cbbaaaaww.
...cbbbaaaaa
...ccbbbbbba
.....cccccbb""".split()
    c.map(1, 1, wing, key(mist='..cbaw'))
    c.map(15, 1, wing, key(mist='.cbaw'), flip=True)
    c.map(11, 8, ['.44.', '4433', '4332', '3322', '.22.'], key(gilt='01234'))


def duelists_ring(c):
    """Three nicks in the gold: won, lost, won again."""
    band(c, 'gilt', 12, 17.4, 10, 9, 2.1, 3, (4, 3, 2, 1, 0), foot=1)
    rows = """
.......GG.......
......GGGg......
.....GG34gg.....
....GG3342gg....
...GG333422gg...
..GG33554222gg..
.GG3335542222gf.
GG333344422222ff
.gg2222311111ff.
..gg22231111ff..
...gg222111ff...
....gg2211ff....
.....gg21ff.....
......gfff......
.......ff.......""".split()
    c.map(6, 1, rows, key(gilt='..fgG', jet='012345'))
    for y in (15, 18, 21):
        c.rect(23, y, 24, y, -1); c.dot(22, y, C('gilt', 1)); c.rect(22, y + 1, 23, y + 1, C('gilt', 3))


def drowned_signet(c):
    """What the bog took: the shine. What it could not: his arms. A strand of it came along."""
    band(c, 'bog', 12, 17.4, 10, 9, 2.4, 3, (4, 3, 2, 1, 0), foot=1.2)
    c.map(6, 1, """
SSSSSSSSSSsssst.
S44444443333332t
S4ii333333333222
S4iiii3333332222
S433iiii33322222
S43333iiii33222t
S3333333iiii222t
.S33333333iiiit.
.s3333322222iit.
..s333222222it..
...s3222222tt...
....sg222tt.....
.....sssst......
.......tt.......""".split(), dict(key(silver='.tsS', bog='0g2345'), i=C('silver', 2)))
    lay(c, lambda n: n.map(17, 8, """
...mM....
...gmM...
....gmM..
.....mM.M
.....mMMm
....mMmm.
...mMg...
M..mM....
mMmMg....
.mmMg....
...gmM...
....gmM..
.....mM..
....gmM..
....mMg..
...mMg...
...gm....""".split(), key(moss='..gmM')), line=('bog', 0))
    bare(c)


def kings_signet(c):
    """A crown cut deep; the wax of the last thing it ever sealed is still in it."""
    band(c, 'gilt', 12, 17, 10.4, 9.4, 3, 3.6, (4, 3, 2, 1, 0), foot=1.4)
    c.map(4, 1, """
.....GGGGGGGGgg.....
...GGGGGGGGggggff...
..GGGgggggggggffff..
.GGggggggggggggffff.
.GggrggggrrggggrffF.
GGggrRggrRRrggrrfffF
GgggrRRrRRRRrrRrfffF
GgggrRRRRRRRRRRrfffF
.GggrqRRRRRRRRqrffF.
.gggfrrrrrrrrrrfffF.
..ggfRqqRqqRqqRffF..
...ffrrrrrrrrrrfF...
.....ffffffffFF.....""".split(), key(gilt='.FfgG', madder='.qrR'))


def garnet_ring(c):
    """Plain silver, and dented: it has been slammed on many tables."""
    band(c, 'silver', 12, 17.4, 10, 9, 2.3, 3, foot=1.2)
    c.rect(8, 10, 19, 12, C('silver', 2)); c.rect(8, 10, 13, 11, C('silver', 3)); c.rect(9, 12, 18, 12, C('silver', 1))
    c.map(7, 1, """
....TTSSSs....
..TTSSSSSsss..
.TSWWSSSSssss.
.TSWSSSSSssssr
TSSSSSSSSsssrr
TSSSSSSSssssrr
SSSSSSssssSsrr
.SSSsssssSsrrq
.sssssssssrrq.
..ssrrrrrrqq..""".split(), key(red='qrsST', plaster='.....W'))
    for x, y, flip in ((7, 7, 0), (18, 7, 1)):
        c.map(x, y, ['4..', '43.', '433', '.33'], key(silver='01234'), flip=flip)
    c.map(21, 17, ['.1.', '113', '.33'], key(silver='01234'))


def sapphire_ring(c):
    """The rime of the pass still sits on it, summer and winter."""
    band(c, 'silver', 12, 17.4, 10, 9, 2.2, 3, foot=1.2)
    c.rect(8, 10, 19, 12, C('silver', 2)); c.rect(8, 10, 12, 11, C('silver', 3)); c.rect(9, 12, 18, 12, C('silver', 1))
    c.map(6, 1, """
..SSSSSSSSsss..
.SsTTTTTTsssss.
SsTTTTTTTTsssrr
SsTWWTTTTSsssrr
SsTWTTTTSSsssrr
SsTTTTTSSSsssrr
SsTTSSSSSSssrrq
.sssssssssrrrq.
.rrrrrrrrrrrqq.
..rqqqqqqqqqq..""".split(), dict(key(blue='qrsRS', plaster='.....W'), T=C('blue', 3), S=C('blue', 3), s=C('blue', 2), r=C('blue', 1), q=C('blue', 0)))
    for x, y, flip in ((5, 7, 0), (19, 7, 1)):
        c.map(x, y, ['44.', '433', '.33', '.32'], key(silver='01234'), flip=flip)
    c.map(2, 13, ['.ww.', 'wwa.', 'waa.', 'ww..', 'a...', 'w...'], key(ice='....aw'))
    c.map(20, 12, ['.ww.', 'waa.', '..aw', '...a'], key(ice='....aw'))


def skaters_ring(c):
    """It will not stand up straight. Its stone is a pond with one long turn cut in it."""
    band(c, 'silver', 10.6, 16.6, 8.9, 9.3, 2.1, 3, (4, 3, 2, 1, 0), lean=20, foot=1)
    a = np.radians(20)
    turned = lambda x, y, rx, ry: (((XX - x) * np.cos(a) + (YY - y) * np.sin(a)) / rx) ** 2 + (((YY - y) * np.cos(a) - (XX - x) * np.sin(a)) / ry) ** 2 <= 1
    cup, ice = turned(16.4, 8.6, 8.8, 5.6), turned(16.2, 7.4, 8.6, 5.4)
    c.fill(cup, 'silver', 1); c.fill(cup & (XX < 13), 'silver', 3); c.fill(cup & (XX > 12) & (XX < 18), 'silver', 2)
    c.fill(ice, 'ice', 4 - lit(XX, YY, 16.2, 7.4, 5)); c.fill(ice & ~move(ice, 1, 1), 'ice', 5); c.fill(ice & ~move(ice, -1, -1), 'ice', 2)
    turn = turned(16.6, 7.6, 6.2, 3.7) & ~turned(16.6, 7.6, 5.4, 2.9) & (XX - YY < 13)
    c.fill(move(turn, 1, 1), 'ice', 5); c.fill(turn, 'ice', 1)


def lion_brooch(c):
    """The mouth is open. In the whole valley nobody has heard what it says, but backs straighten."""
    for ring, (n, r0, r1, wide, off) in enumerate(((15, 6, 12.4, 2.6, 4), (13, 4, 10.4, 2.6, 14))):
        for i in range(n):
            a = np.radians(off + i * 360 / n)
            u, v = np.cos(a), np.sin(a)
            hi = 4 if u + v < -.5 else 3 if u + v < .7 else 2
            lay(c, tusk, (13.5 + u * r0, 13.2 + v * r0), (13.5 + u * (r0 + r1) / 2 - v * 2.2, 13.2 + v * (r0 + r1) / 2 + u * 2.2), (13.5 + u * r1, 13.2 + v * r1), wide, .8, 'gilt',
                (hi - ring * 0, hi - 1, max(1, hi - 2)), line=('gilt', 1))
    c.map(5, 4, ['.44.', '4114', '410.'], key(gilt='01234')); c.map(19, 4, ['.33.', '3112', '.012'], key(gilt='01234'))
    c.map(7, 5, """
....444433....
..4444443333..
.444444433332.
.444444333332.
41114443331112
44kk144331kk22
.444344333322.
..4443433322..
..4444433322..
.444111111332.
44444kkkk33332
444444kk333322
4444kkkkkk3322
.44WkkkkkkW32.
..4WkrrrrkW2..
..44krRRrk22..
...44krrk22...
....443322....
.....4332.....""".split(), key(gilt='01234', ivory='....W', madder='.rR'))
    bare(c)


def owl_brooch(c):
    """It sits on its own pin, and has known the answer for some time."""
    c.map(4, 1, both("""
.4........
.44.......
.443......
.4443..344
..44433444
.444444433
.443222344
.432rrr234
.42rRSrr24
.42rSrrr2b
.42rrrqq2b
.432qqq23b
..4322234b
.433444444
4322444444
4322422442
4322344444
4322442244
4322344444
4332422442
.432344444
.433234422
..43323444
...4332233
....bb.bb.
4444444444"""), key(silver='01234', red='.qrRS', slate='..b'))
    for x in (8, 16):
        c.dot(x, 9, C('plaster', 5))


def hawk_brooch(c):
    """Cast in the instant before."""
    own = ('oldcopper', 1)
    for a, b, d, r in (((13, 20), (20, 19), (25.4, 19), 1.8), ((13, 21), (20, 23), (25.6, 23), 1.9), ((12, 21), (18, 25), (22.4, 26), 1.7)):
        lay(c, tusk, a, b, d, r, 1, 'oldcopper', (3, 3, 2), line=own)
    for a, b, d in (((11, 18), (15, 17), (18.4, 17.4)), ((11, 16), (17, 15), (21, 13.6)), ((11, 14), (18, 12), (23.4, 9.6)), ((11, 12), (18, 9), (25, 5.6))):
        lay(c, tusk, a, b, d, 2.5, .9, 'oldcopper', (4, 3, 2), line=own)
    lay(c, tusk, (8, 17), (8, 7), (25.4, 1.8), 3.2, .8, 'oldcopper', (5, 4, 3), line=own)
    lay(c, tusk, (5.6, 19.4), (11, 20.6), (18, 21), 3.7, 1.6, 'oldcopper', (4, 4, 3), line=own)
    ball(c, 5.4, 18.8, 3.6, 3.4, 'oldcopper', (5, 4, 4, 3))
    c.map(1, 18, """
...55...
.5554...
55444...
54.3....
5.......
4.......""".split(), key(oldcopper='012345'))
    c.map(4, 17, ['11..', '.kg.'], key(oldcopper='01', gilt='...g'))
    bare(c)


def fenwicks_locket(c):
    """The paint is gone where the thumb goes: they are the only ones who still see her eyes."""
    cord(c, 'oldgold', x=12, tones=(4, 2, 2))
    lid, body = ellipse(28, 28, 6.4, 18, 5.5, 8), ellipse(28, 28, 18, 18, 8.4, 8.5)
    c.rect(11, 15, 12, 21, C('oldgold', 1)); c.rect(11, 17, 12, 17, C('oldgold', 4)); c.rect(11, 20, 12, 20, C('oldgold', 3))
    for m, x in ((lid, 6.4), (body, 18)):
        c.fill(m, 'oldgold', 4 - lit(XX, YY, x, 18, -5, 5)); c.fill(m & ~move(m, 1, 1), 'oldgold', 5); c.fill(m & ~move(m, -1, -1), 'oldgold', 1)
    ring = ellipse(28, 28, 6.4, 18, 4, 6.4) & ~ellipse(28, 28, 6.4, 18, 3.2, 5.5)
    c.fill(ring, 'oldgold', 2)
    c.map(4, 16, ['.RS.', 'RWSr', 'RSrq', '.rq.'], key(red='.qrRS', plaster='.....W'))
    field = ellipse(28, 28, 18, 18, 6.4, 6.6)
    c.fill(field, 'ivory', 3); c.fill(field & ~move(field, 1, 1), 'ivory', 2)
    c.map(13, 12, """
...hhhH...
..hhhhHHh.
.hhhSsssh.
.hhSsssth.
.hhsssSth.
.hhsssSth.
.hhtssthh.
.hhhtthhh.
..hhtthh..
.pPPttpp..
pPPPPPppq.
.PPPPPpq..""".split(), key(cocoa='..hH', skin='..tsS', woad='.qpP'))


def marens_promise(c):
    """Four of its marks have gone dull. The fifth was rubbed every evening for fifty years."""
    c.map(1, 1, """
.......................44.
......................433.
.....................431..
....................31....""".split(), key(tarnish='012345'))
    c.map(1, 23, ['...33', '..332', '.331.', '22...'], key(tarnish='012345'))
    disc, field = ellipse(28, 28, 13.5, 13.5, 12, 12), ellipse(28, 28, 13.5, 13.5, 9.8, 9.8)
    c.fill(disc, 'tarnish', 4 - lit(XX, YY, 13.5, 13.5, -4, 8)); c.fill(disc & ~move(disc, 1, 1), 'tarnish', 5); c.fill(disc & ~move(disc, -1, -1), 'tarnish', 1)
    c.fill(field, 'tarnish', 1); c.fill(field & ~move(field, 1, 1), 'tarnish', 0)
    for x, y in ((6, 6), (17, 6), (6, 17), (17, 17)):
        c.map(x, y, ['.44.', '4543', '4332', '.32.'], key(tarnish='012345')); c.map(x + 1, y + 4, ['000'], key(tarnish='0')); c.dot(x + 4, y + 2, C('tarnish', 0)); c.dot(x + 4, y + 3, C('tarnish', 0))
    c.map(9, 9, """
...yYyy...
.yYYYYyyx.
.YYYYYyyx.
yYYWWYyyxx
YYYWYYyyxx
yYYYYyyyxx
yYYyyyyxxv
.yyyyyxxv.
.xyyyxxvv0
...xxvv00.""".split(), key(gilt='.vxyY', plaster='.....W', tarnish='0'))


def mermaid_comb(c):
    """The shell's own ribs run down into its teeth. Seaweed. Probably."""
    a, r = np.degrees(np.arctan2(XX - 13.5, 20 - YY)), np.hypot((XX - 13.5) / 13, (20 - YY) / 19)
    lobe = (a + 90) / 20
    edge = np.abs(lobe % 1 - .5) * 2
    fan = (r <= 1 - .07 * (edge > .6)) & (YY < 15)
    c.fill(fan, 'ivory', np.where(lobe < 5, 4, 3)); c.fill(fan & (edge > .72), 'petal', np.where(lobe < 5.5, 3, 2))
    c.fill(fan & ~move(fan, -1, 0) & (XX > 16), 'ivory', 2)
    c.rect(2, 14, 25, 16, C('ivory', 3)); c.rect(2, 14, 17, 14, C('ivory', 4)); c.rect(2, 16, 25, 16, C('ivory', 2))
    for i in range(9):
        x = 1 + 3 * i
        c.rect(x, 17, x + 1, 24, C('ivory', 3 if i < 6 else 2)); c.rect(x, 17, x, 25, C('ivory', 4 if i < 5 else 3))
    c.map(12, 13, """
.....gG.......
......gG......
.......mG.....
.......mG.....
......mGg.....
.....mGg......
.....mG.......
......mG......
.......mGg....
........mGg...
.........mG...
........mGg.G.
.......mG..gG.
........mmgm..""".split(), key(moss='..mgG'))


LARGE = {n: globals()[n] for n in SMALL}  # each its own function, by its name
