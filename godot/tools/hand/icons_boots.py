"""The icons of what is worn on the feet, and of what the house is furnished with, by our own hand (icons.py packs them).

A pair stands empty, both toes to the left, the second a step behind and a tone darker: its shaft and its toe are all one
sees of it. A pair is told by its cut first: a low shoe, a cuffed boot, a greave with its knee, a fur boot, a sabaton.
The house's things stand as they do in its rooms (furniture.py): from the front and a little above.
"""
from things_shapes import *

SMALL, LARGE = {}, {}


def rows(name, text):
    out = text.split()
    assert len({len(r) for r in out}) == 1, (name, [(i, len(r)) for i, r in enumerate(out)])
    return out


def thing(name, text, over=None, askew=0, **ramps):
    """Placed by hand, a letter a tone, in the middle of its cel: 14 across at most it is the small one, 26 the large.
    `askew`: how it leans, a paper laid down in a hurry. `over`: (column, row, map) of the cel, what is put on it last."""
    r = rows(name, text)
    side = 14 if len(r[0]) <= 14 else 26
    assert len(r[0]) <= 26 and len(r) <= side, (name, len(r[0]), len(r))

    def draw(c):
        c.map(1 + (side - len(r[0])) // 2, 1 + (side - len(r)) // 2, r, key(**ramps))
        c.c = np.stack([np.roll(row, round((side / 2 - y) * askew)) for y, row in enumerate(c.c)])
        if over:
            c.map(over[0], over[1], rows(name, over[2]), key(**ramps))
    (SMALL if side == 14 else LARGE)[name] = draw


def pair(name, text, step, back=None, over=None, **ramps):
    """The boot in front, by hand; the other is the same one (or `back`), `step` behind it and a tone down, a line between.
    `over`: (column, row, map), what hangs on the first one alone."""
    r, b, (dx, dy) = rows(name, text), rows(name, back or text), step
    wide, high = len(r[0]) + dx, len(r) + dy
    side = 14 if wide <= 14 else 26
    assert wide <= 26 and high <= side, (name, wide, high)

    def draw(c):
        x, y = 1 + (side - wide) // 2, 1 + (side - high) // 2
        front = Cel(c.w, c.h)
        front.map(x + dx, y + dy, r, key(**ramps))
        if over:
            front.map(x + dx + over[0], y + dy + over[1], rows(name, over[2]), key(**ramps))
        c.map(x, y + len(r) - len(b), b, key(**ramps))
        c.shade(c.a, -1)
        c.c[grow(front.a) & c.a] = INK
        c.put(front, 0, 0)
    (SMALL if side == 14 else LARGE)[name] = draw


# ------------------------------------------------------------------ the boots, small

# someone walked far in these: low, slack at the ankle, a sole come loose
pair('worn_boots', '''
....5443..
...5kkkk3.
...54kk32.
...L54432.
....L4332.
...L44322.
.555443322
5554433322
4443333222
SSSSs.SSss''', (4, 1), hide='.12345', plaster='...L', cocoa='.sS')

# the border guard's: a turned cuff, a buckle, a sole to outlast him
pair('marchers_boots', '''
....cccbb.
...ckkkkkb
...dccccbb
...cccbbba
....4332..
....4332..
....gGaaa.
...54332..
..554332..
.554433322
5444333322
SSSSSSSSSS
SSSSS.SSSS''', (4, 1), cocoa='.12345', umber='.abcd', gilt='..gG', drift='..S')

# dragon scale, and a hard round plate at the knee
pair('scaled_greaves', '''
..554.....
.55443....
.554433kk2
.544333322
..44333322
..ooooooo.
...54432..
...24232..
...44332..
...42322..
..544432..
.542423222
5444343221
bbbbb.bbbb''', (4, 0), pine='.12345', hair='..o', hide='..b')

# tall and plain, a pale lining over the top: nothing gets in
pair('oilskin_boots', '''
....WWww..
...WkkkkV.
...WWWwwV.
...443322.
...443322.
...443322.
...443322.
....44322.
...443322.
.44443322.
4444333322
4433333222
pppppppppp
pppp..pppp''', (4, 0), woad='12345', plaster='..VwW', tar='.p')

# a point at the shin, plates down the foot, and the bell one hears him by
pair('blackiron_sabatons', '''
....4......
....44.....
....443kk2.
....4443322
....4433322
....oooooee
....444332.
....443322.
....1111111
...14433322
..414143322
.4414143322
44141433222
oooooo..ooe''', (3, 0), None, (3, 6, '''
.G.
GGg
Gnn'''), blackiron='.1234', rust='..eo', gilt='.ngG')

# the wall's own: its cuff cut like a battlement, a steel toe
pair('warden_boots', '''
...55.44.3
...55.44.3
...5444433
...tTTTTuu
....54332.
....54332.
....43322.
....43322.
...444322.
..4443332.
iiI4433322
iIIj333222
nnnnnnnnnn
nnnn..nnnn''', (4, 0), slate='.12345', tide='..uTt', iron='..jIi', jet='.n')

# yeti fur, and spikes for the ice
pair('frost_boots', '''
..FkkkkkH.
.FFkkkkHHJ
.FFFGGGHHJ
.FFHFFGJHJ
.FFFFGGHJJ
..FFFGGHJ.
...44332..
...bbBBb..
..444332..
.44443332.
4444333322
FFHFFGHHJJ
jjjjjjjjjj
j.j.j..j.j''', (4, 0), ice='.12345', frostfur='..JHGF', tan='.Bb', slate='..j', jet='k')

# white enamel, and a small wing at the heel that has never been any help
pair('dawnwatch_boots', '''
...yGGgn..
..5544433.
..5444433.
...444332.
...yGGgn..
...544332.
55.544332.
.552444332
...444332.
...yGGgn..
..5544332.
.554443322
5544433322
uuuu..uuuu''', (4, 0), plaster='..2345', gilt='.ngGy', umber='..u')

# the parade's: bright as the rest, a cuff of the crown's red
pair('crownsguard_boots', '''
...HHhhj..
..HHhhhjj.
...yGGgn..
..5544332.
..5444332.
..544y332.
..5444332.
...444332.
...yGGgn..
..5544332.
.555443322
5544433322
1111111111
pppp..pppp''', (4, 0), silver='.12345', red='..jhH', gilt='.ngGy', soot='.p')

# soft, for floors and rooftops: the toe looks up too
pair('starweave_boots', '''
....yGGn..
...ykkkkn.
...yyGGnn.
...443322.
...44y322.
...443322.
...443322.
4...44322.
44.444322.
4444433222
.443333222
..pppppppp
..pppp.ppp''', (4, 1), midnight='.12345', gilt='..nGy', tar='.p')

# the woodcutter's: still tied, his socks still standing in them, and he a mile off
pair('appointment_boots', '''
....WWWw...
....RRRr...
....WWWwv..
.....WWwv..
..5kkWwvk3.
..54444332.
..5L4L4332.
..54L44322.
...544322..
...544322..
..5544332..
.5554443322
55444433222
SSSSSs.SSSs''', (3, 0), timber='.12345', madder='.xrR', plaster='.VvwW', ivory='....L', soot='.sS')

# the smugglers': tops turned down, and a tide table where only they look
pair('bone_dry_boots', '''
..wwwwww..
.wkkkkkkv.
WwwwwwwwvV
WnnwwnnwvV
.wwnnwwnn.
.wwwwwwvv.
..vvvvvV..
...44322..
...43322..
..444322..
.4444332..
4443333322
SSSSSSSSSS
SSSS..SSSS''', (4, 0), oldhide='.12345', plaster='..VvwW', slate='..n', jet='..S')

# whose, nobody knows: one of them, its sole gone slack, the river still on it
thing('old_boot', '''
....4443333...
...4kkkkkk33..
...gGkkkk332..
...GGg443322..
....gG43322...
....GGg3322...
...5gGg3322...
...5GGg4322...
.5554GGg3322..
55544gGG33222.
444443gGg33222
.1111133333222
SSSs..1111SSSS
.SSSSs...SSSSs''', peat='.12345', leaf='...gG', drift='..sS')

# from a burnt stead: good red leather, laced tight, the toes scorched
pair('keepsake_boots', '''
....4443..
...4kkkk2.
...LL4332.
...444332.
...LL3322.
...44332..
...LL332..
...44332..
..4LL4332.
.x4444332.
xxX4443322
xxxX333322
.nnnn..nnn
.......nnn''', (4, 0), madder='.12345', plaster='...L', char='.xX', jet='..n')

# the wool blanket turned down, off the floor at last
thing('home_bed', '''
.4..........3.
.454444444333.
.422222222221.
.42wWWWWWw121.
.4wWWWWWWWv21.
.42wwwwwvv121.
.4vvvvvvvvv21.
.4WWWWWWWWw21.
RRRRRRRRRrrrxx
oooooooooQQQqq
RRRRRRRRRrrrxx
YYYYYYYYYyyycc
.444444444433.
.3..........2.''', timber='.12345', plaster='..vwW', madder='.xrR', tile='.qQo', straw='.cyY')

# the kitchen fire: a mantel, a pot on its hook, the logs well caught
thing('home_hearth', '''
...cdcccbcb...
...bcccbbca...
54444444444443
32222222222222
.dcddcccdccbb.
.cdaaaaaaaabb.
.dc.kkkkkk.cb.
.cckkPQQqkkbb.
.dckPQQQqqkcb.
.cckkqqqqkkbb.
.dckoOyyOokcb.
.ccoOyYYyOobb.
.cb13233321bb.
dddddcccccbbbb''', timber='.12345', stone='.abcd', flame='.oOyY', pelt='.qQP', jet='k')

# where it is all written down before one forgets
thing('home_study', '''
...........y..
...........Yy.
.rb........Yy.
.rRbg......Ww.
.rRbgWWvWw.Ww.
.rRbWWWvWw.GGg
55444444444443
44433333333332
21111111111111
.4333.....322.
.43G3.....G22.
.433322222322.
.2221......11.
.2..........1.''', timber='.12345', plaster='..vwW', madder='..r.R', woad='..b', flame='..yY', gilt='..gG')

# iron, and it glints when it is opened
thing('home_strongbox', '''
..4444444433..
.444433333322.
44443333333222
4h343333333h22
33333333333222
.gYyyYyyyYygn.
44333gGGg33222
4h332Gkkg32h22
43332Gkkg32222
43332gGgn32222
33322222222211
.11........11.''', iron='.12345', gilt='.ngGyY', stone='....h', jet='k')

# a counter's deed: the house it speaks of, a ribbon, a seal
thing('deed', '''
...WWWWWWWWw..
..wWWWWWWWWwv.
..vvwWWWWWWwv.
...WWWWtWWWw..
...WWWtttWWw..
...WWtttttWw..
...WWWbWbWWw..
..WWWWbbbWWw..
..WWWWWWWRRw..
.wWWWWWWRQRrw.
.wwwwwwwRRrrv.
.vvvvvvvvrrv..
........uU.u..
........u..u..''', plaster='..vwW', tile='..t', timber='...b', red='..rRQ', blue='.uU')

# three of the best stand in it, heads up
thing('home_rack', '''
..G....A......
..u...AAa..AA.
..u...AAa.hAAA
GGGgg.AAa.hAAa
.Aa....h..hAAa
.Aa....h..hAa.
55444444444443
33333333322222
11aa111H11H111
11aa111H11H111
55444444444443
33333333322222
332........321
221........211''', timber='012345', iron='...aA', cocoa='..u', gilt='..gG', straw='.Hh')

# a trough by the wall: lavender, sage, and something in flower
thing('home_herbs', '''
..L.......ww..
.lLm.....wwyw.
.lLm..G..ywww.
..lmgGGg..wg..
..lmGGGg.GGg.g
.gmGGgdGgGggGd
gGGgGGdGGGgGdd
dGGGdGGddGGddd
54444444444443
33333333333332
i4333243332i4i
i3333233322i3j
i2222122221i2j
j2........1.j.''', timber='.12345', leaf='..dgG', lilac='.mlL', plaster='.....w', gilt='...y', iron='.ji')

# what the house keeps, and the small one beside it
thing('home_barrel', '''
..5444433.....
.532231223....
.5544444332...
IIiiiiiijjj...
44333333221...
44333333221...
44333333221...
IIiiiii.......
4433333..IIii.
443333.I4444ij
443333.I44433j
IIiiii.i4g332j
.44333.i43322j
..3333..jjjjj.''', timber='.12345', iron='.jiI', gilt='...g')

# a patch, a lace that has been two laces, and twine round the toe to keep the sole on
pair('worn_boots', '''
.........554433....
.......55kkkkkk33..
.......5kkkkkkkk32.
.......554kkkkk332.
.......l5544444332.
......ll4544433332.
.......5l444333322.
........l54433322..
.......5544333322..
......55l4433qqp22.
....55554443Lqqpp22
..555554443333qppL2
.55555T444433333222
55554T4444333332221
44444T3333333222211
33333t3333332222111
SSSSSTSSSSSs.sSSSSs
nnnnntnnnnn..nnnnn.''', (7, 1), hide='.12345', plaster='..lL', umber='...pq', cocoa='nsS', straw='.tT')

# the border guard's: scuffed leather, two straps, and nails enough for three wars
pair('marchers_boots', '''
........ccccbbb....
......cckkkkkkkbb..
.....ckkkkkkkkkkkb.
.....dckkkkkkkkkba.
.....ddcccccccccba.
.....ddccccccccbba.
.....dccccccccbbba.
.....cccccccbbbbaa.
......bbbbbbbbaaa..
.......5443333221..
.......5443333221..
......gGGgaaaaaaa..
......G..Gbbbbbaa..
......gGGgaaaaaaa..
.......5443333221..
......55443333221..
....55554433332221.
..555554gGGgaaaaaa.
.5555444G..Gbbbbbaa
55444443gGGgaaaaaaa
4444333333333222221
SSSSSSSSSSSSSSSSSSs
SiSSiSSiSSiS.SiSSis
ssssssssssss.ssssss''', (7, 2), cocoa='.12345', umber='.abcd', gilt='..gG', drift='..sS', iron='....i')

# dragon scale, one hard plate at the knee, and a claw of his own at the toe
pair('scaled_greaves', '''
......44444........
.....5544433.......
....555444333......
...55554443333kkkk.
...555544433332kkk2
...4555444333322222
....444433333322221
.....33333222222111
.....hoooooooohhh..
.....HhhhhhhhhHHH..
.......554444332...
.......544343322...
.......143113211...
.......445544332...
.......435443322...
.......311431132...
.......554444332...
......4544343322...
.....44143113211...
...55444455443321..
..455435443443322..
iI14311431143113211
JiI5544554444333221
.bbbbbbbbbbbb.bbbbb
.aaaaaaaaaaaa.aaaaa''', (7, 1), pine='.12345', hair='.ho', wine='..H', hide='.ab', ivory='..JiI')

# pitch down every seam, and pale wool to dry one's feet in
pair('oilskin_boots', '''
.........WWWWww....
.......WWkkkkkkwv..
......WkkkkkkkkkkV.
......WwkkkkkkkkvV.
......wWWWWwwwwwvV.
......vwwwwwwvvvVV.
.......44333p3221..
......544333p3221..
......544333p3221..
......54433pp3221..
......544333p3221..
......544333p3221..
......544333p3221..
......54433pp3221..
.......44333p3221..
.......44333p3221..
......544333p3221..
.....554433pp33221.
...55554433p333221.
.555544443pp333222.
5554444333p33332221
5444333333p33322221
pppppppppppppppppp.
pppppppppppp..pppp.
pppppppppppp..pppp.''', (7, 1), woad='12345', plaster='..VvwW', tar='.p')

# plate on plate down to the point, and a bell nobody asked for
pair('blackiron_sabatons', '''
......4............
......44...........
......444..........
......4443kkkk2....
......44433kkkkk2..
......444333kkkk22.
......4443333332221
......4443333332221
......4433333322221
......oOOooooooeee.
.......eeeeeeeedd..
........443333221..
........443333221..
........433332221..
.......1111111111..
.......44433332221.
.....14414433333221
....144314443333221
..14431443144333221
.144314431443333222
1443144314433332221
4431443144333332222
oooooooooooo..ooeee
eeeeeeeeeee....edd.''', (7, 2), None, (4, 9, '''
..n..
.yGg.
.yGg.
yGGGg
nn1nn'''), blackiron='.1234', rust='.deoO', gilt='.ngGy')

# Greyhold's: a battlement for a cuff, steel down the shin, felt soles for the watch
pair('warden_boots', '''
.....555..444..333.
.....544..433..332.
.....544kk433kk322.
.....54444444333322
.....54144441333122
.....11111111111111
.....44441444313332
.....tTTTTTTTTuuuuu
.....uuuuuuuuuuuuuU
.......IIi4333221..
.......IIi4333221..
.......IIi4333221..
.......Iij4333221..
.......iij4333221..
.......iij4333221..
.......ijj4333221..
......IIi43333221..
.....IIii43333221..
...IIIij4433332221.
.IIIiij44333333222.
IIiiijj433333322221
Iiiijjj333333322211
nnnnnnnnnnnnnnnnnnn
Nnnnnnnnnnnn.nnnnnn
.NNNNNNNNNNN.NNNNN.''', (7, 1), slate='.12345', tide='.UuTt', iron='..jiI', soot='.Nn')

pair('dawnwatch_boots', '''
......yyGGGGGggnn..
.....yykkkkkkkkgn..
.....yyGGGGGGgggnn.
......55544443332..
......55444433332..
......54444333322..
5.....54444333322..
555...54444333322..
.5555.yyGGGGGggnn..
..555525444433322..
55.55552544433322..
.5555525444333322..
...5552yGGGGGggnn..
......55444433322..
......55444433322..
.....555444333322..
....5555444333322..
..5555544443333322.
.55555444443333322.
5555544444333333222
5544444443333332222
GGGGGGGGGGGGGGggggg
uuuuuuuuuuuu.uuuuuu''', (7, 1), plaster='..2345', gilt='.ngGy', umber='..u', soot='k')

pair('crownsguard_boots', '''
......HHHHhhhhhjj..
.....HHkkkkkkkkhj..
.....HHhhhhhhhhjjj.
......HHhhhhhhjjj..
......yyGGGGGggnn..
......55544443332..
......55444433332..
......5444y433332..
......544yGy33322..
......5444y433322..
......54444333322..
.......5444333322..
......yyGGGGGggnn..
......55444433322..
......55444433322..
.....555444333322..
....5555444333322..
..5555544443333322.
.55555444443333322.
5555544444333333222
5544444443333332222
1111111111111111111
pppppppppppp.pppppp''', (7, 1), silver='.12345', red='..jhH', gilt='.ngGy', soot='.p')

pair('starweave_boots', '''
.........yyyGGG....
.......yykkkkkkGn..
......ykkkkkkkkkkn.
......yGkkkkkkkkgn.
......yyyyGGGGGgnn.
......GGGGGgggggnn.
.......5444333221..
......55444333221..
......54443333221..
......544433y3221..
......54443yGy221..
......544433y3221..
......54443333221..
.......4443333221..
.55....4443333221..
5544..54443333221..
544...54443333221..
544455544433332221.
.54445544433332222.
.44444444333333222.
..4444433333332222.
...222222222222111.
...pppppppppppppp..
...pppppppp..pppp..''', (7, 1), midnight='.12345', gilt='.ngGy', tar='.p')

# yeti fur and lily-woven cloth; one spike short, hence the "mostly"
pair('frost_boots', '''
.....FFFGGGGGHH....
...FFJJJJJJJJJJHJ..
..FFJkkkkkkkkkkJHJ.
..FFFkkkkkkkkkkHHJJ
...FFFFkkkkkkGHHHJ.
..FFFFFFFFGGGGGHHJJ
.FFFHFFFFFFGGHGGHJJ
..FFHHFFFHFFGHHGJJ.
...FFFFFHHFFGGGHHJJ
..FF.FFF3FFF2GG1HJ.
.....544444333222..
.....BB44443333bb..
.....54BB44333bb2..
.....5444BB3bb322..
......4444bbB322...
......44bb33BB22...
......bb443333BB...
.....5544443333222.
...5554444443333222
.555544444433333222
5554444444333332221
FFFHFFFGGHGGGHJHHJJ
FHFFFHGGGGHGHHHJHJJ
jjjjjjjjjjjjjjjjjjj
.jj..jj.......jj.jj''', (7, 1), ice='.12345', frostfur='..JHGF', tan='.Bb', slate='..j', jet='k')

# the woodcutter's: he ran clean out of them, so the bow is still tied and his socks still stand
pair('appointment_boots', '''
......WWWWWww......
.....WwWwWwWwv.....
.....WwWwWwWwvv....
.....RRRRRRRrrx....
.....rRRRRRrrxx....
......WWWWWwwvv....
.......WWWWwwwvv...
.....5kkWWWwwvkk3..
.....55kkwwvvkk33..
.....554444433332..
.....544444433322..
.....554444333322..
......5444433322...
......5444433322...
......5444333222...
......5444333222...
.....554443333222..
....5554444333322..
..555544443333222..
.55555544444333322.
5555544444433333222
4444443333333322221
SSSSSSSSSSSs.sSSSSs
sssssssssss...ssss.''', (7, 1), None, (6, 11, '''
LL..LL.
L2LL2L.
.LLLL2.
.2L2L..
.L2.2L.
.2...2.'''), timber='.12345', madder='.xrR', plaster='.VvwW', ivory='...lL', soot='.sS')

# the smugglers': the tide's rise and fall inked in the left one; in the right, an arrow to the left one
pair('bone_dry_boots', '''
......WWwwwwwww....
....WWkkkkkkkkkww..
...WWkkkkkkkkkkkwv.
...WWWkkkkkkkkkwvvV
..WWWWWWWWwwwwwwvvV
..WWWnnWWWwwnnwwvvV
..WWnWWnWWwnwwnwvvV
..WnWWWWnwnwwwwnvvV
..nWWWWWWnwwwwwwnvV
..WWWWWWWWwwwwwwvvV
..nWnWnWnWnwnwnwnV.
..nwnwnwnwnvnvnvnV.
...vvvvvvvVVVVVVV..
.......5443332211..
.......4443332211..
.......4433322111..
.......4433322211..
......54433322211..
.....554433322211..
...555544433322211.
.55554444333322221.
5554444333333222211
4443333333322222111
SSSSSSSSSSSS.SSSSSS
ssssssssssss.ssssss''', (7, 1), '''
......WWwwwwwww....
....WWkkkkkkkkkww..
...WWkkkkkkkkkkkwv.
...WWWkkkkkkkkkwvvV
..WWWWWWWWwwwwwwvvV
..WWnWWWWWwwwwwwvvV
..WWWnWWWWwwwwwwvvV
.WnnnnnWWWwwwwwwvvV
..WWWnWWWWwwwwwwvvV
..WWnWWWWWwwwwwwvvV
..WWWWWWWWwwwwwwvV.
..wwwwwwwwwvvvvvVV.
...vvvvvvvVVVVVVV..
.......5443332211..
.......4443332211..
.......4433322111..
.......4433322211..
......54433322211..
.....554433322211..
...555544433322211.
.55554444333322221.
5554444333333222211
4443333333322222111
SSSSSSSSSSSS.SSSSSS
ssssssssssss.ssssss''', oldhide='.12345', plaster='..VvwW', slate='..n', jet='..sS')

# from a burnt stead: good red leather, laced very tight, the fire stopped at the toes
pair('keepsake_boots', '''
.........4444433...
.......44kkkkkk33..
......544kkkkkkk32.
......LLLLkkkkk332.
......555544433322.
......LLLv44333321.
......555544333321.
......LLLv44333321.
......555544333321.
.......LLv4433321..
.......5554433321..
.......LLv4433321..
.......5554433321..
......LLLv4333321..
......555543333221.
.....LLLv444333221.
....555554433332221
...4LLLv54433333221
..x4555544333332221
.xx4444443333332221
XxxX444433333332221
XxxxxX3333333222221
xxxxxxxx3322222221.
nnnnnnnnnn..nnnnnn.
.nnnnnnnn...nnnnnn.
.............nnnnn.''', (7, 0), madder='.12345', plaster='..vL', char='.xX', jet='..n')

# whose, nobody knows: brought up on a good hook, river still in it
thing('old_boot', '''
.................T......
.................T......
........4443333.iT......
......44kkkkkkk3i.......
.....44kkkkkkkkki32.....
.....5GGkkkkkikI322.....
.....5GgGkkkk4iI3322....
.....54GGg4333322222....
.....554GGg33333222.....
......5GGg4g3333222.....
......GGg4443333222.....
......GGGg443333222.....
.......4GGg44333222.....
.......5GGGg4333222.....
.......54Gg44333222.....
......554GGg43332221....
....55554gGGg43332221...
..5555444g4GG433332221..
.5555444444GGg33333222..
5554444443g4GGg33333222.
54444433333gGG3333332222
1144433333333G3333322222
.S1111333333333332222221
.SSSSs11111111133222221.
..SSSSSSsss...SSSSSSSSs.
....SSSSSSs...ssSSSSss..''', peat='.12345', leaf='...gG', drift='..sS', iron='...iI', plaster='...T')

# the wool blanket turned down, off the floor at last
thing('home_bed', '''
.54..................43.
5443................4332
.432.54444444444443..32.
.4325444444444444433.32.
.4324333333333333322132.
.4323222222222222221132.
.4321WWWWWWWWWWWWw11132.
.431WWWWWWWWWWWWWww1132.
.431WWWWWWWWWWWWwwwv132.
.431wWWWwwWWWWwwwwwv132.
.4321wwwwwwwwwwwvvv1132.
.4311vvvvvvvvvvvvv11132.
.4WWWWWWWWWWWWWWWWwww32.
.WWWWWWWWWWWWWWWWWwwwwv.
.vwwwwwwwwwwwwwwwvvvvvv.
RRRRRRRRRRRRRRRRRrrrrrxx
RRRRRRRRRRRRRRRRRrrrrrxx
oooooooooooooooooQQQQQqq
RRRRRRRRRRRRRRRRRrrrrrxx
YYYYYYYYYYYYYYYYYyyyyycc
RRRRRrRRRRRRRrRRRrrxrrxx
rRRRRrrRRRRRRrrRrrrxxrxx
.xrrrxxxrrrrxxxrrxxxxxx.
.5444444444444444444332.
.4333333333333333333221.
.32..................21.''', timber='.12345', plaster='..vwW', madder='.xrR', tile='.qQo', straw='.cyY')

# the kitchen fire: a mantel, a pot on its hook, the logs well caught
thing('home_hearth', '''
......dddddbddddddbccc....
......dccccbdcccccbccb....
...y..bbbbbbbbbbbbbbba....
...Y..dddbdddddbdccccb....
...W..dccbdccccbcccc442...
...W..bbbbbbbbbbbbba432...
..wWw.dcccbcccccbccc432...
55544444444444444444444433
43333333333333333333333332
.111111111111111111111111.
.ddddcbddddcbdddcbdccccbb.
.dcccbbdcccbbccbbbccccbba.
.bbbbaaaaaaaaaaaaaaaabbba.
.dddcakkkkkkkPkkkkkkkaccb.
.dccbakkkkkkPPPkkkkkkacbb.
.bbbbakkkkkPkkkPkkkkkabba.
.dccbakkkPPPPQQQQqkkkaccb.
.dccbakkkkPQQQQQqkkkkacbb.
.bbbbakkkPPQQQQQqqkkkabba.
.dddcakkkPPQQQQQqqkkkaccb.
.dccbakkokqqqqqqqkokkacbb.
.bbbbakoOokOoOokoOOokabba.
.dccbaoOyOOyYyOOyYyOoaccb.
.dccbaOyYYyYYYyyYYYyOacbb.
dddddc233234432333221ccbbb
bbbbbbbbbbbbbbbbbbbbaaaaaa''', timber='.12345', stone='.abcd', flame='.oOyY', pelt='.qQP', plaster='...wW')

# where it is all written down before one forgets
thing('home_study', '''
...............Ww.....y...
..............WWw....yY...
.RRr.........WWwv....YYo..
.RRrBBb......WWv.....yYo..
.GGgBBb.....WWw......WWv..
.RRrGGgGg...Wv.......WWv..
.RRrBBbGg...v........Wwv..
.RRrBBbGg..bbB.......WWv..
.RRrBBbGg..00Bb......WWv..
5RRrBBbGg4WWWWw.wWWWWggGg.
5GGgBBbGgWWWWWWvWWWWWwgg43
5RRrBBbGgWvvvWWvWvvvWw4443
5RRrBBbGgWWWWWWvWWWWWw3333
544444444WvvvWwvWvvvWw3432
5444444443wwwwwvvwwwww3332
43333333333333333333333322
22222222222222222222222211
.433333333211111143333332.
.434444433200000043444432.
.434GG4433200000043GG4432.
.433333333200000043333332.
.322222222211111132222221.
.432.................4321.
.43...................321.
.32...................21..''', timber='012345', plaster='..vwW', madder='..rR', woad='.bB', gilt='..gG', flame='.oyY')

# three of the best stand in it, heads up
thing('home_rack', '''
...GG.......A.............
..GyGg......AA.....hh.....
..GGgg.....AAAa....hhAAA..
...uU......AAAa..iiiiiAAA.
...UU.....AAAAaa.iiiiiaAAa
...uU.....AAAAaa.iiiiiaAAa
...UU......AAaa....hHiaAAa
...uU......AAaa....hH.aAa.
GGGGGGGg....ii.....hH.....
gGgggggn....ii.....hH.....
54444444444444444444444443
43333333333333333333333332
22222222222222222222222221
431iAa111111hH11111hH11321
431iAa111111hH11111hH11321
431iAa111111hH11111hH11321
431iAa111111hH11111hH11321
431iAa111111hH11111hH11321
54444444444444444444444443
43333333333333333333333332
22222222222222222222222221
43.iAa......hH.....hH..321
43..Aa......hH.....hH..321
543.A.......hH.....hH.5432
5443..................4432
2221..................2221''', timber='012345', iron='..iaA', cocoa='..uU', gilt='.ngGy', straw='.Hh')

# a trough by the wall: lavender, sage, and something in flower
thing('home_herbs', '''
...L...............Ww.....
..LLm.............WWWw....
..Llm..L..........WyyW.Ww.
...l..LLm....GG...wyywWWWw
..LLm.Llm...GGGg...wvWWyyW
..Llm..l....GGggd..g.wwyyw
...l..LLm.GGdGgd...gg.wwwv
...m..LlmGGGgdd..GG.g..vv.
...mG..m.GGggd.GGGgdgG.g..
.GGmGG.mGdGgdGGGggddgGGgG.
GGGgmGgmGGdgGGGggddGGgGggG
GGggmggmGGGdGGggddGGGggdgg
dGggdmgdGGggdGgddGGGggddgd
dgggddgdgggddggddggggddddd
.ddgdddgddgdddddddgdddddd.
54444444444444444444444443
43333333333333333333333332
22222222222222222222222221
iI443333332443333324433iIj
iI433333332433333324333iIj
iI433333332433333324333iIj
iI433333332433333324332iIj
iI322222221322222213222iIj
jj111111111111111111111jjj
.32...................32..
.21...................21..''', timber='.12345', leaf='..dgG', lilac='.mlL', plaster='..vwW', gilt='...y', iron='.jiI')

# iron, and it glints when it is opened
thing('home_strongbox', '''
.....4444444444444433.....
...4455555555544444333322.
..455555544444444443333222
.4555544444444444433333222
45hj44444444444433333hj222
44jj44444444433333333jj221
44444444433333333333332221
33333333333222222222222111
.kgGyYyyGyYYyGyyYyGGyyggk.
.kngGyyGgGyyGggyGGgyggnkk.
55555444444444443333333222
4hj44433333333333333hj2221
4jj44333ngGGGGGGgn33jj2221
444433333gGykkyGg333332221
444333333GykkkkGg333332221
444333333GykkkkGg333322221
444333333GGykkyGg333322221
444333333gGykkGGg333322221
4hj333333gykkkkGn33hj22221
4jj333333nggGGggn33jj22211
4333333333nnnnnn3222222211
22222222222222222222111111
.322..................211.
.21...................11..''', iron='.12345', gilt='.ngGyY', stone='.j..h', jet='k')

# a counter's deed: the house it speaks of, a ribbon, a seal
thing('deed', '''
...WWWWWWWWWWWWWWWw...
.wWWWWWWWWWWWWWWWWwwv.
vwWWWWWWWWWWWWWWWWwwvV
VvwwwwwwwwwwwwwwwwwvVV
.VWWWWWWWWWWWWWWWWwVV.
..WWWWWWttWWWWWWWWw...
..WWWWWttTTWWWWWWWw...
..WWWWttTTTTWWWWWWw...
..WWWttTTTTTTWWWWWw...
..WWttTTTTTTTTWWWWw...
..WWWbWWWWWWbWWWWWw...
..WWWbWooWbbbWWWWWw...
..WWWbWooWbBbWWWWWw...
..WWbbbbbbbbbbWWWWw...
..WWWWWWWWWWWWWWWWw...
..WWvvvvvvvvWWWWWWw...
..WWWWWWWWWWWWWWWWw...
..WWvvvvvvvWWWWWWWw...
..WWWWWWWWWWWWWWWWw...
.wWWWWWWWWWWWWWWWWwwv.
vwWWWWWWWWWWWWWWWWwwvV
VwwwwwwwwwwwwwwwwwwvvV
.VvvvvvvvvvvvvvvvvvVV.''', (15, 16, '''
..RRRR..
.RQQRRR.
RQQRRRRr
RQRRRRrr
RRRRRrrr
RRRRrrrx
.RrrrrU.
uUrrrUUu
uUU..uUU
UU....UU'''), askew=.09, plaster='..VvwW', tile='.Tt', timber='..Bb', flame='...o', red='.xrRQ', blue='.uU')


# what the house keeps, and the small one beside it
def home_barrel(c):
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    half = 7 + 2.4 * np.sin(np.pi * np.clip((yy - 4) / 23, 0, 1))
    f = (xx - 10) / half
    sag = np.sqrt(np.clip(1 - f * f, 0, 1))
    body = (abs(f) <= 1) & (yy > 4) & (yy <= 23.6 + 3 * sag)
    light = np.select([f < -.55, f < .1, f < .62], [4, 3, 2], 1)
    seam = np.min([abs(xx - 10 - k * half) for k in (-.72, -.3, .14, .55)], axis=0) < .5
    c.fill(body, 'timber', light - seam)
    for y in (7, 19):
        down = yy - y - np.round(1.6 * sag)
        c.fill(body & (down == 2), 'timber', np.maximum(light - 2, 0))
        c.fill(body & (down >= 0) & (down < 2), 'iron', light - (down == 1))
    c.fill(ellipse(28, 28, 10, 4.7, 7.4, 3.2), 'timber', np.where(xx + yy < 14, 5, 4))
    c.fill(ellipse(28, 28, 10, 4.9, 5.8, 2.1), 'timber', np.where((xx - 7) % 4 == 0, 1, np.where(xx < 11, 3, 2)))
    cask, face = ellipse(28, 28, 19.5, 19.5, 7, 7), ellipse(28, 28, 19.5, 19.5, 5, 5)
    c.c[grow(cask) & c.a] = INK
    c.fill(cask, 'iron', 3 - np.digitize(xx + yy - 39, (-3, 4)))
    c.fill(face, 'timber', np.where((yy - 15) % 3 == 2, 2, np.where(xx + yy < 38, 4, 3)))
    c.map(18, 19, ['yGg', '.Gn', '.Gn', '.n.'], key(gilt='.ngGy'))


LARGE['home_barrel'] = home_barrel
