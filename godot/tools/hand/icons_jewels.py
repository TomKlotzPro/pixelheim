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
.....sSSs.....
....S....s....
....s....S....
....S....s....
.....sSSs.....
....444443....
..44444..33...
..44443....3..
.44443........
.44443........
.444433.......
..444333...2..
..3444333322..
....33333222..''', silver='.1234', iron='..sS', hoar='..e'),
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
.....gGGg.....
....G....g....
....g....G....
....G....g....
.....GGgf.....
.....GGgf.....
....WWw43.....
....WWw443....
...WWWw433....
...WWWw443....
..WWWWw4333...
..WWWWw443....
..WvWWvw43....
...0.0.0......''', gilt='..fgG', hide='01n34', ivory='..vwW'),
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
....fGGgff....
..fGGfGgfggF..
.fGffGggfFfgF.
.GfG444444fFgF
fGf4444444gfFf
GfFF4444gFFgfF
gf4kkF4Fkkgffg
gff4444444gfFF
fGf44kkkk4gffF
.gfG44kk44gfF.
.fGfWkkkkWgfF.
..fGkkrrkkfF..
...fgkrrkgF...
....fGGgfF....''', gilt='.FfgG', crown='....4', ivory='...W', madder='..r'),
    'owl_brooch': by_hand('''
.4..........1.
.444......322.
.444443333322.
.444344343322.
.44WR4333Wr32.
.44Rr3dd3rq32.
.443433d33332.
..4433dd3322..
.444333333221.
.443243232211.
.443232323211.
..44323232211.
...443333221..
....DD..DD....''', silver='01234', red='.qrR', slate='..dD', plaster='.....W'),
    'hawk_brooch': by_hand('''
.........44333
.......444332.
.....4444333..
....44443332..
...444433322..
...44443332...
..444433322...
..44443332....
.544443333322.
5554443333332.
5k5444333.3322
Yy544433...33.
y..5443.......
....33........''', oldcopper='012345', gilt='...yY'),
    'lodestone_charm': by_hand('''
.........uUUu.
........U....u
........u....U
........U....u
.......u....U.
....33.Uu.uU..
...4433uUuu...
..44433.uU....
.444333Uu2....
.44333332221..
i443333222211.
.iI33322222...
..Ii3222221...
...i.2221.....''', umber='..uU', stone='.123.4', blackiron='...iI'),
    'band_of_grit': by_hand('''
...55444433...
...54333322...
...43333221...
....433221....
..44.4332.22..
.4443322222211
.43311....1221
4331........21
4331........21
4331........21
.4331......221
.4433111112221
..444333222211
....33322211..''', blackiron='.1234', iron='....5'),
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
.....444......
....43.33.....
....4.wb.2....
....4.bd.2....
....43...2....
.....433322...
....4433322...
...43.....22..
..43.......21.
..43.......21.
..430......21.
...430....21..
...443300221..
.....443221...''', silver='01234', ice='.cdbaw', slate='..sS'),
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
............33
.....4444..33.
...55444443...
..5442222433..
.542442244232.
.542432243222.
.42222YY22222.
.42222Yy22221.
.422442244221.
.342432243221.
..3422222231..
...33222221...
.33..2222.....
33............''', tarnish='012345', gilt='..xyY'),
    'mermaid_comb': by_hand('''
......44......
...44p44p43...
...44p44p43...
44p44p44p43p33
44p44p44p43p33
.44p4p44p4p33.
.334p4444p332.
.333333333322.
44.44.44.43.32
44.44.44.4g.32
44.44.44.gG.32
43.43.43gG3.32
43.43.4gG33.32
.3..3.gG.3..2.''', ivory='.1234', petal='..pP', moss='...gG'),
}


# ------------------------------------------------------------------ large: what hangs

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
    half = 2.7 + 1.1 * np.abs((XX - 13.5) / 8) ** 2
    m = (np.abs(YY - 18) <= half) & (np.abs(XX - 13.5) < 9)
    for x, y, r in ((5, 14.8, 3.9), (4.8, 21.4, 3.8), (22, 14.8, 3.8), (22.2, 21.4, 3.9)):
        m |= ellipse(28, 28, x, y, r, r)
    c.fill(m, 'ivory', 3)
    c.fill(m & ~move(m, 2, 2) & (XX + YY < 36), 'ivory', 4); c.fill(m & move(m, 0, 1) & (YY < 17) & (XX < 9), 'ivory', 4)
    c.fill(m & ~move(m, -1, -2), 'ivory', 2); c.fill(m & (XX > 21) & (XX + YY > 41), 'ivory', 2); c.fill(m & ~move(m, -1, -1) & (XX + YY > 38), 'ivory', 1)
    c.map(1, 17, ['.2.', '122', '.2.'], key(ivory='.123')); c.map(24, 17, ['.2.', '211', '.1.'], key(ivory='.123'))
    c.map(17, 16, ['1....', '.1...', '.11..', '...1.', '...11'], key(ivory='.1')); c.map(18, 16, ['4....', '.4...', '..44.'], key(ivory='....4'))
    c.map(10, 11, """
..uU..Uv
...Uuuv.
...UUvv.
..UUuvv.
.uUkUuvk
uUuuUvvk
UukUuvvk
ukUUuvkU
kUUuvvUv
.Uukuuv.
...uUv..
....vUu.
.....vUv
.....v.v""".split(), key(umber='.vuU'))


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
    top, strap = ellipse(28, 28, 13.5, 6.8, 12.6, 5.7), np.zeros((28, 28), bool)
    for d in np.arange(0, 5, .5):
        strap |= ellipse(28, 28, 13.5, 6.8 + d, 12.6, 5.7)
    far = top & ~ellipse(28, 28, 13.5, 11.4, 12.6, 5.7) & ~ellipse(28, 28, 13.5, 8.2, 11, 4.4)
    c.fill(strap & ~top, 'oxblood', 3 - lit(XX, YY, 13.5, 10, 4))
    c.fill((strap & ~top) & ~move(strap & ~top, 0, 1) & (XX < 18), 'oxblood', 4)
    c.fill((strap & ~top) & ~move(strap & ~top, 0, -1), 'oxblood', 1)
    c.fill(far, 'oxblood', 1); c.fill(far & (YY < 3), 'oxblood', 2)
    for x, y in ((3, 10), (8, 13), (18, 13), (23, 10)):
        c.map(x, y, ['Ii', 'io'], key(iron='..oiI'))
    c.map(11, 12, ['.IIIi.', 'I....o', 'I....o', '.iioo.'], key(iron='..oiI'))
    c.map(8, 15, """
....IIio..
...wIiooq.
...WwwwQq.
...Wwwwqq.
...4Ww3wq.
...4Ww32q.
..44W332..
..443W32..
.444332...
.444321...
.443321...
.44321....""".split(), key(iron='..oiI', ivory='.1234', wine='.qwW', robe='...Q'))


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
    c.map(11, 9, ['.G22G.', '..Gg..', '..gf..'], key(gilt='.2fgG'))


def inkwell_charm(c):
    """A drop got out, as one always does; the cord has the blue of every thumb that tied it."""
    cord(c, 'umber')
    glass(11, [(8, 19), (6, 21), (5, 22)] + [(4, 23)] * 10 + [(5, 22), (6, 21)], 15, 'glacier')(c)
    c.map(9, 8, """
BTTTTTttQQ
TBTTTTttQQ
.QQQQQQQQ.""".split(), key(oldgold='.QtTB'))
    c.map(17, 11, ['.ii', 'iiI', '.iI', '.iI', '..I'], key(glacier='.Ii'))
    for x, y, t in ((10, 8, 3), (10, 9, 2), (17, 8, 1), (9, 6, 2), (18, 7, 1)):
        c.dot(x, y, C('glacier', t))


def rabbit_foot(c):
    """The rabbit's own opinion is not recorded."""
    cord(c, 'gilt', x=9, tones=(4, 2, 2))
    c.map(3, 9, """
.........GGggff....
........GGGgggff...
........eGeGefee...
.......WWWwu433....
.......WWWwu4433...
......WWWWwu44332..
......WWWWwu4433...
.....WWWWWwu4432...
....WWWWWwuu44332..
...WWWWWWwu44433.2.
..WWWWWWwwu4443322.
.WWWWWWwwu444433...
.WWWwWWwuu44433....
WWWwWWWuu4433......
WWwWWwWu433........
.WuWWuWu33.........
.n.nWn.n...........
...n..n............""".split(), key(gilt='.efgG', ivory='..uwW', hide='.n234'))


def fang_necklace(c):
    """Six from the pack, and in the middle the one that led it. The knots are the cutthroat's own count."""
    ring = ellipse(28, 28, 13.5, 9.4, 12.6, 8.6) & ~ellipse(28, 28, 13.5, 9.2, 11.4, 7.4)
    c.fill(ring, 'umber', np.where((XX + YY) % 4 < 2, 3, 2)); c.fill(ring & (XX > 20), 'umber', 2)
    for a, long, r in ((196, 6, 1.6), (344, 6, 1.6), (216, 7, 1.8), (324, 7, 1.8), (241, 7.6, 2), (299, 7.6, 2), (270, 8.4, 2.3)):
        x, y = 13.5 + 12 * np.cos(np.radians(a)), 9.4 - 8 * np.sin(np.radians(a))
        dx = np.cos(np.radians(a)) * long * .1
        lay(c, tusk, (x, y + 1), (x + dx * 2, y + long * .6), (x - dx, y + long), r, .45, 'ivory', (4, 3, 2))
        c.rect(int(round(x - r * .8)), int(round(y)), int(round(x + r * .8)), int(round(y)) + 1, C('madder', 2)); c.dot(round(x - r * .8), round(y), C('madder', 3))
    bare(c)


def lodestone_charm(c):
    """North is that way. The nail it met on the road agrees."""
    cord(c, 'umber', x=14)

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
    c.map(19, 9, """
.MM...
..mM..
..mmM.
MM.mm.
.MmmM.
..gmM.
..gmMM
...mm.
..gmM.
.gmm..
.gmMM.
..gmm.
...gm.
....g.""".split(), key(moss='..gmM'))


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
    """It will not stand up straight. Two edges cut in its ice, one long turn; the small words are where only the finger reads them."""
    _, _, out = band(c, 'silver', 11, 12.8, 8.6, 11.2, 1.8, 6, (4, 3, 2, 1, 0), lean=14, foot=.6, face=('ice', (4, 3, 2)))
    c.fill(out & ~move(out, -1, 0) & (YY > 3), 'silver', 2)
    c.fill(out & ~move(out, -1, -1) & (YY > 19), 'silver', 1)
    for y, x in enumerate((19, 19, 20, 21, 21, 22, 22, 22, 22, 22, 22, 21, 21, 20, 20, 19, 18, 17), 4):
        c.dot(x, y, C('ice', 1)); c.dot(x + 1, y, C('ice', 5))
    for y, n in ((8, 2), (11, 1), (13, 2), (16, 1)):
        c.rect(7, y, 7, y + n - 1, C('silver', 1))


LARGE = {n: globals()[n] for n in SMALL if n in globals()}  # each its own function, by its name
