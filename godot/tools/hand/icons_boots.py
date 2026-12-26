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


def thing(name, text, **ramps):
    """Placed by hand, a letter a tone, in the middle of its cel: 14 across at most it is the small one, 26 the large."""
    r = rows(name, text)
    side = 14 if len(r[0]) <= 14 else 26
    assert len(r[0]) <= 26 and len(r) <= side, (name, len(r[0]), len(r))
    (SMALL if side == 14 else LARGE)[name] = lambda c: c.map(1 + (side - len(r[0])) // 2, 1 + (side - len(r)) // 2, r, key(**ramps))


def pair(name, text, step, back=None, **ramps):
    """The boot in front, by hand; the other is the same one (or `back`), `step` behind it and a tone down, a line between."""
    r, b, (dx, dy) = rows(name, text), rows(name, back or text), step
    wide, high = len(r[0]) + dx, len(r) + dy
    side = 14 if wide <= 14 else 26
    assert wide <= 26 and high <= side, (name, wide, high)

    def draw(c):
        x, y = 1 + (side - wide) // 2, 1 + (side - high) // 2
        front = Cel(c.w, c.h)
        front.map(x + dx, y + dy, r, key(**ramps))
        c.map(x, y + dy + len(r) - len(b) - dy, b, key(**ramps))
        c.shade(c.a, -1)
        c.c[grow(front.a) & c.a] = INK
        c.put(front, 0, 0)
    (SMALL if side == 14 else LARGE)[name] = draw


# ------------------------------------------------------------------ the boots, small

# someone walked far in these: low, slack at the ankle, a sole come loose
pair('worn_boots', '''
....55..443
....54kkk32
...L54kkk32
..5L5444332
.55L4443332
55544433332
54444333322
44433332222
SSSSSs.SSSs
.sss....sss''', (3, 4), hide='.12345', plaster='...L', drift='..sS')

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

pair('blackiron_sabatons', '''
....4......
....44.....
....443kk2.
....4443322
....4433322
....oooooee
.....44332.
.....43322.
.....44332.
...11111111
...44433322
.1111111111
44443333222
oooooo..ooe''', (3, 0), blackiron='.1234', rust='..eo')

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
...FFGGG..
..FGkkkkHH
.FFFGFGGHJ
.FFGFFGGHH
..FFGFGHJ.
..F.4G3H..
...44332..
...bbbBB..
..444332..
.44443332.
4444333322
FFFFGFGGHH
jjjjjjjjjj
j.j.j..j.j''', (4, 0), ice='.12345', frostfur='..JHGF', tan='.Bb', slate='..j', woad='k')

# a woodcutter's, and one sock of his still in each
pair('appointment_boots', '''
.....RRr...
....RRRrr..
....wwvwvr.
....RRrrrr.
...5RRrr2r.
...l433322.
...4l33322.
...l433322.
..44l33322.
.4444333322
54443333322
44333332222
SSSSSS.SSSs
sssss..ssss''', (3, 0), timber='.12345', madder='..rR', plaster='..vwl', soot='.sS')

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
...44kkkk333..
...544443322..
....5443322...
....g443322...
....Gg43322...
...5.Gg3322...
.55444G33322..
5554444g33322.
444443333G3222
.1111133333222
SSSs..1111SSSS
.SSSSs...SSSSs''', peat='.12345', leaf='...gG', drift='..sS')

# from a burnt stead: good red leather, laced tight, the toes scorched
pair('keepsake_boots', '''
....4443..
...4kkkk2.
...L44332.
...4L4332.
...L43322.
...4L332..
...L4332..
...4L332..
..44L4332.
.x444L332.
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
RRRRRRRRRrrrxx
RoRooRooRorrxx
RRRRRRRRRrrrxx
.444444444433.
.3..........2.''', timber='.12345', plaster='..vwW', madder='.xrR', tile='...o')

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
............y.
............Y.
.rb........w..
.rRbg......W..
.rRbgWWWvwWw..
.rRbgWWWvwww..
55444444444443
44433333333332
21111111111111
.4333.....322.
.43G3.....G22.
.433322222322.
.2221......11.
.2........1.1.''', timber='.12345', plaster='..vwW', madder='..r.R', woad='..b', pine='...g', flame='..yY', gilt='...G')

# iron, and it glints when it is opened
thing('home_strongbox', '''
..4444444433..
.444433333322.
44443333333222
4h343333333h22
33333333333222
.gYyyYyyyYygn.
44333gGGg33222
4h332GkkG32h22
43332GGkg32222
43332gGgn32222
33322222222211
.11........11.''', iron='.12345', gilt='.ngGyY', stone='....h', jet='k')

# a counter's deed: the house it speaks of, a ribbon, a seal
thing('deed', '''
..WWWWWWWWWw..
.wwWWWWWWWWwv.
.vvvWWWWWWWwv.
...WWWtWWWWw..
...WWtttWWWw..
...WtttttWWw..
...WWbWbWWWw..
...WWbbbWWWw..
...WWWWWWRRw..
..wWWWWWRQRrw.
..wwwwwwRRrrv.
..vvvvvvvrrv..
........uU.u..
........u..u..''', plaster='..vwW', tile='..t', timber='...b', red='..rRQ', blue='.uU')

# three of the best stand in it, heads up
thing('home_rack', '''
..G....A......
..u...AAa..AA.
..u...AAa.hAAA
GGGgg..h..hAAa
.Aa....h..hAa.
44444444444443
22222222222221
0Aa0000h00h000
0Aa0000h00h000
0Aa0000h00h000
44444444444443
22222222222221
32a....h..h.32
332........321''', timber='012345', iron='...aA', cocoa='..u', gilt='..gG', straw='..h')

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
..4444433.....
.455444433....
.3444443322...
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

#a patch,a lacethathasbeentwolaces,andtwineroundthetoetokeepthesoleon
pair('worn_boots', '''
........554.........
.......5544.....443.
.......5444kkkkk4333
......55444kkkkkk432
.....L5544kkkkkkk332
....5LL544kkkkkk4332
...L544L5kkkkkk43332
..55LL444L4444433322
.5555LL4443333333222
55t55444433333333222
55t4444433Lqqqqp2222
54t444443qLqqqppL222
44t4433333qqqpppL222
33t333332LqqppppL221
33t33332222222222211
SStSSSSSSSSs.sSSSSss
SSTSSSSSSss..sssssss
.sTssssss.....sssss.''', (5, 7), hide='.12345', plaster='..lL', umber='...pq', drift='..sS', straw='.Tt')

#theborderguard's:scuffedleather,twostraps,andnailsenoughforthreewars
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

#dragonscale,a clawofhisownattheknee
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
.......5443543221..
.......4332432211..
.......1221122111..
.......4354435421..
.......3243324321..
.......2112211211..
.......5443544321..
......54332433221..
.....542122112211..
...554435443543322.
..5443324332432211.
iI43221122112211221
JiI3443544344322211
.bbbbbbbbbbbb.bbbbb
.aaaaaaaaaaaa.aaaaa''', (7, 1), pine='.12345', hair='.ho', wine='..H', hide='.ab', ivory='..JiI')

#pitchdowneveryseam,a ropetopullthemonby,andthepuddletheyarefor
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

#plateonplatedowntothepoint,anda bellnobodyaskedfor
pair('blackiron_sabatons', '''
......4............
......44...........
......444..........
......4443kkkk2....
......44433kkkk22..
......444333kk3222.
......4443333332221
......4443333332221
......4433333322221
......oOOooooooeee.
.......eeeeeeeedd..
........443333221..
........443333221..
........433332221..
.......1111111111..
.......44433333222.
.....14414433333221
....144314443333221
..14431443144333221
.144314431443333222
1443144314433332221
4431443144333332222
oooooooooooo..ooeee
eeeeeeeeeee....edd.''', (7, 2), blackiron='.1234', rust='.deoO')

# Greyhold's: a battlement for a cuff, the moon for a buckle, felt soles for the watch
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

# yeti fur and lily-woven cloth; one spike short, hence the "mostly"
pair('frost_boots', '''
.......FFFGGGG.....
.....FFGGGGGHHHH...
....FFGkkkkkkkkHJ..
...FFGkkkkkkkkkkHJ.
...FFFGkkkkkkkkHHJ.
...FFFFFFGGFGGHHHJJ
...FFGFFFFGFFGGHHJJ
...FFFFGFFFGGGHHJJ.
....FGFFFGGFGHHJJJ.
....F.FGFFGGGHHJ.J.
......FG4FG3GH2J...
.......bb333BB2....
.......54bb3B32....
.......543bB332....
.......54BB3bb2....
......5BB433bbb2...
......5444333322...
....555444333322...
..555544433333222..
.55554444333333322.
5544444433333332222
FFFGFFFGGFGGGHGHHJJ
GFGGFGGGHGGHHJHHJJJ
jjjjjjjjjjjjjjjjjjj
.jj..jj.......jj.jj''', (7, 1), ice='.12345', frostfur='..JHGF', tan='.Bb', slate='..j', woad='k')

# the woodcutter's: socks still in them, laces still flying, a tuft of what he heard
pair('appointment_boots', '''
.........RRRrr.....
........RRRRrrx....
........wwwwwvvx...
.......RRRRRrrxRr..
.......RRRRrrrxRrx.
.......wwwwwvvxwvv.
.......RRRRrrrxRrx.
......5RRRRrrx2rx..
.....554RRrrx33221.
.....54443333333221
.....LL4L4333333221
...LL.44L4333333221
..L...4L44333333221
..LL..44L4333332221
....L.4L44333332221
.....LL4L4333332221
....554444333332221
..55554444333332221
.555554443333322221
5555444433333322221
5444443333333222221
4433333333222222211
SSSSSSSSSSSS.SSSSSs
SsSSsSSsSSss.sSSsSs
ssssssssssss.ssssss''', (7, 1), timber='.12345', madder='.xrR', plaster='..vwL', soot='.sS')

# the smugglers': the tide's rise and fall inked in the left one; in the right, an arrow to the left one
pair('bone_dry_boots', '''
......WWwwwwwww....
....WWkkkkkkkkkww..
...WWkkkkkkkkkkkwv.
...WWWkkkkkkkkkwvvV
..WWWWWWWWwwwwwwvvV
..WWWnnWWWwwwnnwvvV
..WWnWWnWWwwnwwnvvV
..WnWWWWnWwnwwwwnvV
..nWWWWWWnnwwwwwvnV
..WWWWWWWWwwwwwwvvV
..WnWnWnWnwnwnwnvV.
..wwwwwwwwwvvvvvVV.
...vvvvvvvVVVVVVV..
.......5443332211..
.......4443332211..
.......4433322111..
.......4433322211..
......54433322211..
.....554433322211..
...55554443332221..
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
..WWWWWnWWwwwwwwvvV
..WWWWWnnWwwwwwwvvV
..WnnnnnnnwwwwwwvvV
..WWWWWnnWwwwwwwvvV
..WWWWWnWWwwwwwwvvV
..WWWWWWWWwwwwwwvV.
..wwwwwwwwwvvvvvVV.
...vvvvvvvVVVVVVV..
.......5443332211..
.......4443332211..
.......4433322111..
.......4433322211..
......54433322211..
.....554433322211..
...55554443332221..
.55554444333322221.
5554444333333222211
4443333333322222111
SSSSSSSSSSSS.SSSSSS
ssssssssssss.ssssss''', oldhide='.12345', plaster='..VvwW', slate='..n', jet='..sS')

# from a burnt stead: good red leather, laced very tight, the fire stopped at the toes
pair('keepsake_boots', '''
.........4444433...
.......44kkkkkk33..
......L44kkkkkkk32.
......4LL4kkkkk332.
......L55L44433322.
......5LL544333321.
......L55L44333321.
......5LL544333321.
......L55L44333321.
.......LL54433321..
.......55L4433321..
.......LL54433321..
.......55L4433321..
......5LL44333321..
......L55L43333221.
.....55LL544333221.
....5L55L4433332221
...445LL54433333221
..x4455544333332221
.xx4444443333332221
XxxX444433333332221
XxxxxX3333333222221
xxxxxxxx3322222221.
nnnnnnnnnn..nnnnnn.
.nnnnnnnn...nnnnnn.
.............nnnnn.''', (7, 0), madder='.12345', plaster='..vwL', char='.xX', jet='..n')

# whose, nobody knows: brought up on a good hook, river still in it
thing('old_boot', '''
.................T......
.................T......
........4443333.iT......
......44kkkkkkk3i.......
.....44kkkkkkkkki32.....
.....54gkkkkkkikI322....
.....544Gkkkk4iI3322....
.....5444G43333332222...
.....554GG44333333222...
......54Gg4433333222....
......544G4433333222....
......554Gg433333221....
.......44gG43333221.....
.......544G43333221.....
.......54Gg43333221.....
......5544G433333221....
....555544gG43333221....
..5555444444G433332221..
.555544444433Gg33332221.
55544444433333G333322221
544444333333333g33332222
114443333333333332222221
.S1111133333333222222221
.SSSSs111111111332222221
..SSSSSSsss...SSSSSSSSSs
....SSSSSSs...ssSSSSsss.''', peat='.12345', leaf='...gG', drift='..sS', iron='...iI', plaster='...T')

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
RRRRRRrRRRRRRrRRRrrxrrxx
.RRRRrrrRRRRrrrRrrxxxrx.
.4rrrr44rrrr4443xxx33x2.
.54444444444444444444332
.43333333333333333333221
.32..................21.''', timber='.12345', plaster='..vwW', madder='.xrR', tile='.qQo', straw='.cyY')

# the kitchen fire: a mantel, a pot on its hook, the logs well caught
thing('home_hearth', '''
......dddddbddddddbccc....
......dccccbdcccccbccb....
...y..bbbbbbbbbbbbbbba....
...Y..dddbdddddbdccccb....
...W..dccbdccccbccccLLj...
...W..bbbbbbbbbbbbbaLlj...
..gWG.dcccbcccccbcccLlj...
55544444444444444444444433
43333333333333333333333332
.111111111111111111111111.
.ddddcbddddcbdddcbdccccbb.
.dcccbbdcccbbccbbbccccbba.
.bbbbaaaaaaaaaaaaaaaabbba.
.dddcakkkkkkkhkkkkkkkaccb.
.dccbakkkkkkPhPkkkkkkacbb.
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
bbbbbbbbbbbbbbbbbbbbaaaaaa''', timber='.12345', stone='.abcd', flame='.oOyY', pelt='.qQP', slate='..h', tide='..jlL', plaster='....W', gilt='..gG')

# where it is all written down before one forgets
thing('home_study', '''
.....................y....
.....................Yy...
.RRr................yYo...
.RRrBBb...............W...
.GGgBBb..............WWv..
.RRrGGgNn............WWv..
.RRrBBbNn...........fWwv..
.RRrBBbNn..........FfWWv..
.RRrBBbNn.........FffWWv..
5RRrBBbNn4WWWWWv.WFfWggGg.
5GGgBBbGgWWWWWWvWWfWWwgg43
5RRrBBbNnWcccWWvWcfccW4443
5RRrBBbNnWWWWWWvWWWWWW3333
544444444WcccWwvWcccWw3432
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
.32...................21..''', timber='012345', plaster='..vwW', ash='....c', madder='..rR', woad='.bB', pine='..nN', gilt='..gG', flame='.oyY', moult='...fF')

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
430iAa000000hH00000hH00321
430iAa000000hH00000hH00321
430iAa000000hH00000hH00321
430iAa000000hH00000hH00321
430iAa000000hH00000hH00321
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
...L...............ww.....
..LlL.............wwww....
..lLl..L..........wyyw.ww.
..LlL.LlL....GG...wyywwwww
..lLm.lLl...GGGg...wwwwyyw
..LlL.LlL...GGggd..g.wwyyw
...m..lLm.GGdGgd...gg.wwww
...m..LlLGGGgdd..GG.g..ww.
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
.21...................21..''', timber='.12345', leaf='..dgG', lilac='.mlL', plaster='....w', gilt='...y', iron='.jiI')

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
444433333gGyyyyGg333332221
444333333GyykkyGg333332221
444333333GykkkkGg333322221
444333333GyykkyGg333322221
444333333gGykkGGg333322221
4hj333333gGykkGgn33hj22221
4jj333333nggGGggn33jj22211
4333333333nnnnnn3222222211
22222222222222222222111111
.322..................211.
.21...................11..''', iron='.12345', gilt='.ngGyY', stone='.j..h', jet='k')

# a counter's deed: the house it speaks of, a ribbon, a seal
thing('deed', '''
....WWWWWWWWWWWWWWWWw...
..wWWWWWWWWWWWWWWWWWwv..
.vwWWWWWWWWWWWWWWWWwwvV.
.VvwwwwwwwwwwwwwwwwwvVV.
..VWWWWWWWWWWWWWWWWwVV..
...WWWWWWWWtWWWWWWWw....
...WWWWWWWttTWWWWWWw....
...WWWWWWttTTTWWWWWw....
...WWWWWttTTTTTWWWWw....
...WWWWttTTTTTTTWWWw....
...WWWWWbWWWWWWbWWWw....
...WWWWWbWooWbbbWWWw....
...WWWWWbWooWbBbWWWw....
...WWWWWbWWWWbBbWWWw....
...WWWWbbbbbbbbbbWWw....
...WWWWWWWWWWWWWWWWw....
...WWWWWWWWWWWWWWWWw....
...WWbWbbWbWWWWRRRww....
...WbWbWWbWbbWRQQRRw....
..wWWWWWWWWWWRQRRRrRv...
.vwWWWWWWWWWWRQRrrrrwv..
.VwwwwwwwwwwwRRrRrrrwvV.
..VvvvvvvvvvvvrrrrxvvV..
.............uUrxxUu....
............uUU...UUu...
............UU.....UU...''', plaster='..VvwW', tile='.Tt', timber='..Bb', flame='...o', red='.xrRQ', blue='.uU')


# what the house keeps, and the small one beside it
def home_barrel(c):
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    drum(c, 10, 5, 26, 7.2, 1.8, hoops=(9, 10, 21, 22))
    lid = ellipse(28, 28, 10, 4.6, 7.4, 3.2)
    c.fill(lid, 'timber', 2)
    c.fill(ellipse(28, 28, 10, 4.4, 6.2, 2.2), 'timber', np.where((xx - 6) % 4 == 0, 2, np.where(xx < 10, 4, 3)))
    cask, face = ellipse(28, 28, 19.5, 19.5, 7, 7), ellipse(28, 28, 19.5, 19.5, 5, 5)
    c.c[grow(cask) & c.a] = INK
    c.fill(cask, 'iron', 3 - np.digitize(xx + yy - 39, (-3, 4)))
    c.fill(face, 'timber', np.where((yy - 15) % 3 == 2, 2, np.where(xx + yy < 38, 4, 3)))


LARGE['home_barrel'] = home_barrel
