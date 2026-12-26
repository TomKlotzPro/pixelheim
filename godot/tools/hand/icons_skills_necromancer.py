"""The necromancer's skills (icons.py): bone, plum, a soul's violet, a sickly green and one dark red, dry rather than cruel. One
skull in the whole set, Pestilence's. An icon and its effect (spells_dark.py) are of one family.
"""
from icons_shields import by_hand

SKILLS = {
    # life taken: violet, and the red it carries off
    'Soul Bolt': by_hand('''
..............
..bbbb........
.bcddcbb......
bcdeedccbbb...
bdeeeddccb....
bdeeeddccccbb.
bcdeddcccbb...
.bcddcccccccb.
.bbcccbccbbb..
..b.bccbcccbb.
.....bcb.bbccb
.....b.bb..bb.
........b.....
..............''', umbra='abcde', red='..rR'),
    'Soul Bolt II': by_hand('''
..bbbb........
.bcddccbb.b...
bcdeeddccbbb..
bdeeeeddccb.bb
bdeeeeddcccbb.
bcdeeeddccccbb
bccdeddccrRccb
.bccddcccrRRc.
.bbccccccccrRb
..b.bccrbccccR
..bb.bcrRbbccb
....b.bcrRb.bc
......b.cr....
........b.....''', umbra='abcde', red='..rR'),
    'Grave Touch': by_hand('''
.....kk.......
..kk.jk.kk....
..jk.43.jk....
..43.21.43.kk.
..21.43.21.jk.
..43.43.43.43.
..43.21.43.21.
k.21.43.21.43.
jk43.43.43.43.
.443.43.42.32.
..34.43.42.32.
..2443434232..
...23333322...
....32.32.....''', ivory='01234', gel='...jk'),
    'Soul Rend': by_hand('''
...333332.....
..32222222.4..
.322222224422.
3222222cc42222
322224cde22221
32222cdeec4221
3222cdeeec2221
322cdeeeed2221
3224ceeedc2221
3222ceedc22211
32224dc4222211
.2244c2222211.
..4b22222111..
...22221111...''', umbra='abcde', ivory='....4', gloom='0123'),
    'Soul Siphon': by_hand('''
......r.......
.....rrr......
.....Rrs......
......s.......
..............
.4444444333...
4rRrrrrrrss3..
44333333332...
.443333332....
..44333322....
....4332......
.....vV.......
....4332......
..44333322....''', ivory='01234', red='.srR', umbra='..vV'),
    'Drain Life': by_hand('''
..............
..rr...ss.....
.rRRr.srr444..
rRRrrrr444333.
rRrrrrr333..33
rrrrrrrss44433
.rrrrrr443333.
..rrrrr333....
..srrrrss4433.
...srrs443333.
....sss33.....
.....s........''', ivory='01234', red='.srR'),
    # rot: a sickly green
    'Blight': by_hand('''
..4...........
.454..........
.4454444......
.44455444bb...
..444454443bb.
..3444454443Bb
..33444454BBb.
...3334445BBb.
...bB33344533b
....bBb333453.
.....bbBbb345.
.......bb.b22.
............2.
..............''', gel='012345', umber='.bB'),
    'Marrow Well': by_hand('''
..........44..
.........4443.
.........4433.
........4332..
.......433....
..bcc.433bcb..
.Hcdeed32cdcb.
HGHHGGGGGGFFE.
.HGGGGFFFFFE..
.HGGFFFFFEEE..
.GGFFFFFEEED..
..GFFFFEEED...
...GFFEEED....
..GGFFEEEDD...''', ivory='01234', umbra='abcde', slate='..DEFGH'),
    'Harvest': by_hand('''
...45554......
..45544333....
.4543211233...
.4532...232...
453......232..
453..c...232..
44..cdc..232..
44..cedc.232..
.4..cddc332...
.4...cc.33n...
.........nNNn.
..........nNN.
...........nn.
..............''', iron='012345', umbra='abcde', umber='.nN'),
    'Plaguebringer': by_hand('''
..............
....rR........
..33rr........
..343..wwww...
.rr3443wWWWww.
.Rr.4543.wWWWw
....3433..wwWw
...ww.3343..w.
...wW.34133...
...wWw313313..
...wWWw33133..
....wWw.3331..
....wWW..11...
.....ww.......''', gel='012345', red='..rR', mist='...wW'),
    'Death Cloud': by_hand('''
..............
..............
.....5555.....
....554444.55.
.55.5444443544
55454444443444
54434444434443
44433443344433
33333333333333
33323333323332
.2323332233322
..2.2332..232.
.....22.....2.
..............''', gel='012345'),
    'Pestilent': by_hand('''
.....pPPPp....
.....PPPPp....
.....rrrrr....
.PPPPPPPPPPPp.
....p433332p..
....43ggg32pp.
...443gGg32pp.
..4443ggg22pp.
.4443333322pp.
.4433.33221pp.
444...2222.pp.
43....p2.pppp.
.3...pPPPPPpp.
.....PPPPPpp..''', ivory='01234', gel='.g..G', gloom='..pP', red='.r'),
    # what stays: bone, and the cold
    'Grave Chill': by_hand('''
.....IIIH.....
...IIIHHHG....
..IIHHHHHGG...
..IHHFHHHGG...
..IHFFHHHGG...
..IHFFFHFGG...
e.IHHFFFHGG...
edIHHHHHHGG.d.
edcHHHHHHGGed.
eddcHeHHHGeddc
.eddcedcHeddc.
.eddcedcedcdc.
..ddccddcdcc..
...dccdccc....''', slate='.EFGHI', glacier='..bcde'),
    'Pallor': by_hand('''
..55..........
..545.........
.5444555......
.54444455.....
.544Yy44455...
..543Yy44443..
..5443Yy4432..
...544334432..
....5444432...
.....444gg....
......3gGg....
........gGg...
.........gG...
..........g...''', pallor='012345', gel='..gG', gold='...yY'),
    'Deathward': by_hand('''
....444443....
...44444443...
..4BBBBBBB42..
.4BBBBBBBBB42.
.4BBBBdBBBB42.
.4BBBddBBBB42.
.4BBBdedBBb42.
..4BBcdcBb42..
..4BBBcBBb42..
...4BBBBb42...
...4BBBBb42...
....4BBb42....
....443322....
.....2222.....''', ivory='01234', umbra='abcde', gloom='..bB'),
    'Lichbone': by_hand('''
..44..........
.4443.........
.44433........
4443333.......
4433333g......
.3.3333Gg.....
....32Gde3....
.....Ggdeg3...
......gbd333..
.......g333333
........333322
.........33322
.........3322.
..........22..''', ivory='01234', umbra='.bcde', gilt='..gG'),
    'Ossified': by_hand('''
..............
..444...443...
.44443.44433..
44444r3443333.
44443r33333332
4443rr33333322
4433rRr3333322
.4333rRr33322.
.3333rr333221.
..333r333221..
...33r33221...
....333221....
.....3221.....
......21......''', ivory='01234', red='.rR'),
    'Deathless Step': by_hand('''
.......44.44..
.......44433..
........433...
........43....
......BBBBBb..
......bBBBbb..
.......BBBb...
......BBBBb..d
....CBBBBBb.dc
.CCBBBBBBBbdc.
CBBBBBBBBBb.dc
Bbbbbbbbbbbc..
kkkkkk..kkk...
..............''', ivory='01234', boot='..bBC', umbra='.bcd'),
    # the six paths' signatures
    'Pestilence': by_hand('''
.....5..4.....
..4.55444.3...
...55554443...
..555554444.3.
.55555444443..
.50005540003..
.50000540003..
.50005400003..
.35550.55532..
..35550.552...
...505.505....
...404.403..2.
.3..22222..3..
..33...333....''', gel='012345'),
    'Bone Armour': by_hand('''
.....4433.....
44...4332...33
44444433333333
.3..444332..2.
.4444d43d4333.
44ddd443dddd33
4.4444433333.3
.44ddd43ddd33.
..4444433333..
.44ddd43ddd33.
..44443.33332.
.3...4332...2.
....3.43.2....
......32......''', ivory='01234', umbra='abdce'),
    'Black Harvest': by_hand('''
....555555BB..
..5554444.BB..
.555443333Bb..
.5443..k..Bb..
5543..kkk.BBb.
543...kGk..Bb.
54..k.kGk..BB.
5..kkk.g...Bb.
4..kGk.g...BBb
...kGk.g.k..Bb
....g..gkkk.BB
....g..gkGk.Bb
....g..g.g.BB.
...gg.gg.g....''', iron='012345', umber='..bB', gel='.g..G', gloom='k'),
    'Tomb Legion': by_hand('''
......5.......
......54......
......54......
.5....54....5.
554...54...554
.54...54...54.
.B..gGGGGg..B.
.B...4343...B.
.B..344343..B.
.B...4343...B.
.B....43....B.
.eEEEE43EEEEe.
..eeeeeeeeee..
....eeeeee....''', ivory='01234', iron='012345', umber='..B', gilt='..gG', soil='..eE'),
    'Extinction Bloom': by_hand('''
......aA......
..Aa..Pqa.aA..
.AaPP.qPp.PaA.
.aPPPkqPpkPPa.
..PPPpkPkpPP..
...pppkpkppp..
aAqqPkkGgkPPaA
AaPPPpkGGkPPPa
.a.kkpkkkkpk..
..PPpkpPkpPP..
.aPPpkqPpkPPa.
.AaP.kqPp.PaA.
..A...aPa..a..
......Aa......''', gloom='kpPq', ash='...aA', water='...g.G'),
    'Ossuary Throne': by_hand('''
.4.4..44..4.4.
.4343.43.3433.
..4343434333..
...4443333....
...4rrrrr3....
...4rRrrs3....
.444rrrrs3443.
.434rrrss3433.
.434444433333.
.434RRRRr3343.
.434333332332.
.43.322222.32.
.43........32.
.33........22.''', ivory='01234', wine='.srR'),
}
