"""The mage's skills, by our own hand (icons.py packs them): fire, the arcane and frost, a bough each. An act is caught at its
best instant, a passive is a thing at rest. A fire is laid as its effect is (spells_fire.py): ember at the edge, white at the
heart; no two of them share a silhouette."""
from things_shapes import key

FIRE = dict(ember='..er', flame='.1234')  # e r the edge, 1 to 4 to the heart
ROCK = dict(char='.nmlkj')  # n the dark side, j the lit edge
ICE = dict(glacier='.ghijk')  # the same
ARCANE = dict(umbra='tuvwx')
WOOD = dict(timber='.SsPp')  # S the dark side, p the lit one
STORM = dict(crown='...3', flame='....4', hoar='.....5')
GILT = dict(gilt='.nmGH')


def art(rows, **ramps):
    """14 x 14, a letter a pixel."""
    rows, letters = rows.split(), key(**ramps)
    assert len(rows) == 14 and all(len(r) == 14 for r in rows), [(i, r) for i, r in enumerate(rows) if len(r) != 14] or len(rows)
    assert set(''.join(rows)) <= {'.', *letters}, set(''.join(rows)) - {'.', *letters}
    return lambda c: c.map(1, 1, rows, letters)


SKILLS = {
    'Fireball': art('''
..............
...rrrr.......
..r1111rr.....
.r122221rr....
.r1233321r....
.r12344321rr..
.r123443221.r.
..r12333221r..
..rr1222221.r.
...r.r112221r.
..r1r..r12221r
...r....r1121r
.........r.11r
............r.''', **FIRE),
    'Fireball II': art('''
...rrrrr......
.rr11111rr....
.r122222111r..
r12233332211r.
r1233444332.1r
r1234444432.r.
r12344444332.r
r1233444433211
.r122334443321
..r1122333.221
.r.rr.112.r321
r1r..1r.r1.221
.r..r1r..r1.1r
.....r....r.r.''', **FIRE),
    'Cinders': art('''
..............
.....2........
.....1...3....
.........2....
.......kk.....
.....kkllm....
....kkllmmn...
....kllmmmn...
.kk21lmmn1kkl.
kkllm211213llm
klllmm1331lmmn
rlmmmr2332rmmn
.r12n12211n21r
...rrrrrrrrr..''', **FIRE, **ROCK),
    'Meteor': art('''
.........rr...
.......r.r1r..
......r1r.r1r.
.....r12r.121r
....r122r1221r
...r122212321r
..r1122223321r
.r1kkl1223221.
.1kkllm12221r.
r1kl2lmm1211r.
r2kllm2nm11r..
r12lm2nnm1r...
.r12nnnm1r....
..rr1111r.....''', **FIRE, **ROCK),
    'Flame Wave': art('''
.......rrr....
..r..rr112rr..
..1rr1122221r.
...11223333221
..r11233r1221r
r.r12334r..r21
1r112334r...r1
.1112334r....r
.112334r......
r1223443r.....
112334432r..r.
1223344432r1r1
.2233344432221
..rrrrrrrrrr..''', **FIRE),
    'Kindled': art('''
...r..........
...1r..r......
..r12r.1r.....
..r121r1r.....
.r1232121r....
.r1233321r....
.r1234432r....
..r1344321r...
..r1234gbr....
...rr1bhgb....
......bbgps...
.......pPPs...
........pPPs..
.........pSs..''', iron='.bg.h', **WOOD, **FIRE),
    'Ignite': art('''
......r.......
......1r......
.....r12r.....
.....r121r....
....r1231r.r..
..r.12332r1r..
..1r12343r121.
.r1123443221r.
.r1234443321r.
.v1234444321v.
.uv23444432vu.
.uwv234432vwu.
..uvww33wwvu..
....uuuuuu....''', umbra='.u.vw', **FIRE),
    'Mana Well': art('''
......pP......
....ppPPss....
..ppPPPPPsss..
.pPPPPPPPPsss.
.SSSSSSSSSSSS.
..PvwwwwwwvS..
..PwwxxxxwwS..
..PvwxxxxwvS..
.eeeeeeeeeeed.
.eddddddddddc.
.ccbdccbdccbb.
.dcbbdccbdcbb.
.dccbdcbbdccb.
..bbbabbbabb..''', stone='abcdef', **WOOD, **ARCANE),
    'Clarity': art('''
......ww......
......wv......
.....wwvv.....
.....wvvv.....
....wwvvvv....
....wxvvvu....
...wxxvvvvu...
...wxvvvvvu...
..wwxvvvvvvu..
..wxvvvvvwvu..
..wwvvvvwwvu..
..vvvvvwxwvu..
...vvwwwwvu...
....uuuuuu....''', **ARCANE),
    'Spellweaver': art('''
..........ee..
..pppppp..e.e.
.pPPPPPPs.eee.
.PPPPPPss.ef..
..SSSSSS.ef...
..wxxwwvef....
.vwwwvvef.....
.wxxwwefvu....
.vwwwefvvu....
..wxefwvvww...
.ppefPPPs.ww..
.pefPPPPs..w..
eePPPPss...ww.
.SSSSSSS......''', iron='.b..ef', **WOOD, **ARCANE),
    'Frost Nova': art('''
......k.......
.....kki......
.....kkih.....
.k...kkih.....
.kj..kkih...j.
.kjh.kkih..ji.
..kjhkkih..jih
..kjhkkih.jih.
...kjkkih.jih.
...kjkkihjih..
k...kkkihih..j
kkh.kjkihih.jh
.kkhkjkihhjih.
..hhhhhhggggg.''', **ICE),
    'Deep Freeze': art('''
......kk......
.kk..kkjh..j..
.kjh.kkjhh.jih
.kkjhkkjihjjih
..kjhkkjihjih.
..kkjkkjihjih.
..kkjkkjijjih.
...kjkkjijih..
k..kkkkjijih.j
kk.kkkkjjjih.j
kkhkjkkjjihhjh
.kkjkkkjjihjih
.hkkjkkjihjihg
..hhhhhhggggg.''', **ICE),
    "Winter's Grace": art('''
..kkkkkj......
.kkjkkjji.....
..jiiiihg.....
..jikkkhg.....
..jiiiihg.....
..jikkkhg.....
..jiiiiiihg...
..jiiiiiiiihg.
..jiiiiiiiiihg
..hhhhhhhhhhhg
...b......b..e
...b......b..e
.eeffffffffff.
..............''', iron='.b..ef', **ICE),
    'Rimeguard': art('''
.k..........k.
.kkkkkkkkkkkk.
.kkjkkkkjkkjk.
.kjikjkjikjik.
.kiijijiijhij.
.jiiiiiihhhih.
.jikiiiihhhhh.
.jikkiiihhhhg.
.jiikkiihhhhg.
..jiikiihhhg..
..jiiiihhhhg..
...jiiihhhg...
....jiihhg....
......hg......''', **ICE),
    'Shatter': art('''
..............
.kkkkkkkk.....
.kjjjjjj...k..
.kjkjjj..kkih.
.kkjjj..kjiih.
.kjjjj..kjiih.
.kjjj..kjiihh.
.kjj....jiihh.
.kj..kk..iihg.
.k..kjjj..ihg.
...kjjjii..hg.
..kjjiiihh....
..iiihhhhgg...
..............''', **ICE),
    'Glacial Heart': art('''
..............
..kkkj..jjii..
.kkjjijjiiihh.
kkjjiiiijiihhg
kjjiikkiiiihhg
kjiikkiiiihhhg
jjiikiiiihhhhg
.jjiiiiihhhhg.
..jiiiihhhhg..
...jiiihhhg...
....iihhhg....
.....ihhg.....
......hg......
..............''', **ICE),
    'Inferno': art('''
....kkkkkl....
..kkklllllmm..
.kkl1rrr1rlmm.
.kl12r1r21r1m.
kkr123121221mm
kl1123322321mn
kl1233433321mn
kl1234443321nn
kl1234444321nn
kl1234444321nn
kl1234444321nn
r1223444443221
.r11233332211r
..rrr1111rrr..''', **FIRE, **ROCK),
    'Thunderlash': art('''
.....3443.....
....34..443...
...34.....43..
...4.....443..
..34....4443..
..4....444443.
.gg......443..
.PP.....443...
.Pp....44443..
.Ps......43...
.Ps.....43....
.PS.....4.....
.gg....4......
..............''', gilt='...g', **WOOD, **STORM),
    'Firestorm': art('''
...rrrrrrrr...
.rr11122111rr.
r1122333322211
r11rrrr1122221
.r11221rrrr11r
..r12332211rr.
...rr11222211.
....r1rrr111r.
....r12221rr..
.....r11221r..
.....rr1121r..
.r.r..r121r.r.
r1r1rr1331r1r1
.r1121233221r.''', **FIRE),
    'Stormlash': art('''
.....kkk......
...kkjjjk.k...
..kjjjjjjkjk..
.kjjjjjiiijji.
kjjjjiiiiiijii
iijjiiihhiiihh
.hh44hhhh44hh.
...443..443...
..443..4433...
..4444.44444..
....443...443.
...443...443..
...43....43...
...4.....4....''', regal='.ghijk', **STORM),
    'Supernova': art('''
.....rr.......
..r..r11r.....
..11..1221.rr.
...1122221111.
r..124442211..
r11244444421..
.112445544211r
r112445544211.
..12444444211r
..112244421..r
.1111222211...
.rr.1221..11..
.....r11r..r..
.......rr.....''', **FIRE, hoar='.....5'),
    'Heavenfall': art('''
...jjjjjiih...
.jjkk4444jiih.
jjhh.4554.hhii
ijhh4554.hhhih
.iih5543.hhhh.
...45543......
...455544443..
....45555543..
..3....4554...
..43..4554..3.
...4.4555443..
...445554.34..
.345555554433.
..3344443333..''', regal='.ghijk', **STORM),
    'Arcane Bolt': art('''
............x.
...........xw.
.......wwxxx..
......wwxxxw..
.....wwxxxxw..
....uvwwxxw...
....uvvwwww...
...uuvvvww....
..uv.uuvv.....
.uv...uu......
.u..uv........
...uv..uv.....
..uu..uv......
.....uu.......''', **ARCANE),
    'Arcane Bolt II': art('''
...........xx.
....w....wxxx.
...wv..wwxxx..
..uv..wwxxxxw.
..u..wwxxxxxw.
....uvwxxxxxw.
...uuvwwxxxw..
..uvuvvwwww...
.uv.uuvvvv..w.
uv.uv.uuu..wv.
u.uv.uv...uv..
.uv.uv....u...
.u.uv.........
...u..........''', **ARCANE),
    'Soothe': art('''
....wx........
...wxw........
...wv...wx....
...vwv.wxv....
....vww.vw....
.....vxw.vw...
......vw.wv...
.....vw.vw....
.mm...v..v.mn.
.GHHGGGGGGGmn.
.GmGvwxwvGmmn.
..GGGGGGmmnn..
...mGGmmnnn...
.....mmnn.....''', **ARCANE, **GILT),
    'Arcane Ward': art('''
.....wwww.....
...wwxxxwww...
..wxxuuuuwwv..
.wxuuuuuuuwvu.
.wxuuuwuuuuvu.
wxuuuwxwuuuuvu
wxuuwxxxwuuuvu
wwuuuwxvuuuuvu
wwuuuuvuuuuuvu
.wwuuuuuuuuvu.
.vwwuuuuuuvvu.
..vvvuuuuvvu..
...uvvvvvuu...
.....uuuu.....''', **ARCANE),
    'Conflagration': art('''
......r.......
......1r......
.....r12r.....
.....r121r....
.r..r1221r..r.
.1r.r12321r.1.
r11rr123321r1r
r121r123321121
r1221123432121
r1231124432132
r1331234432133
r1343234443243
.r23333333332r
..rrrrrrrrrrr.''', **FIRE),
    'Hearthfire': art('''
....bbbbbb....
...b......b...
...b......b...
.GGGGGGFFFFEE.
.bdFFEEdddccb.
..dFEEdddccb..
..dEEdddcccb..
..cddddccccb..
...ccccccbb...
.r..rcccbr..r.
.1r.r1221r.r1.
r12r123321r121
.123234432321.
..rrrrrrrrrr..''', soot='bcdEFG', **FIRE),
    'Flame Cloak': art('''
......qq......
....qqrrp.....
...qrrppop....
...qrpooop....
...qrpooop....
..qqGGHGmno...
.qrrrqrppprpo.
.qrrqqrpprppo.
.qrrqrrpprppo.
qrrrqrrpprpppo
qrr1qr1pp1pp1o
1r12r12r12r121
12.121.121.12.
.1..1...1...1.''', red='op', ember='...rq', gilt='.nmGH', flame='.1234'),
    'Fanned Flames': art('''
.pp...........
pPPp..........
.pPPPp........
..SyxPPp......
..SyyxPPp.....
...SyyyxPP....
...SSyyyxPs...
....SPPPPsff..
.....SSsssfdc.
......r..dcff.
.....r1r...c..
.r..r12r.r1...
.1rr12321r12r.
.r12344332221r''', iron='.bcd.f', wine='..xy', **WOOD, **FIRE),
    'Phoenix': art('''
.r..........r.
r1r........r1r
r12r..rr..r21r
r122r.r33r221r
.r122rr343r1r.
r.r1223331r.r.
.rr12233321rr.
..r1123331r...
....r1331r....
....r1231r....
...r12.121r...
..r1r.12.r1r..
..1r..r1..r1..
...r...r...r..''', **FIRE),
    'Frostbolt': art('''
..............
.kkk..........
.kjjkk........
.kjiijkk......
..kiihjjk.....
..kjihhjjk....
...kihhhijk...
...kjihhiijk..
....kjhhhiih..
.....kjhhhih..
.k....khhhhg..
.jk.....hhgg..
......k....g..
......ik......''', **ICE),
    'Frostbolt II': art('''
.kkk....k.....
kkjjkk..kjk...
kjjiijkk.kjj..
kjiiihjjk.kih.
.kjiihhijkk.h.
.kkiihhhijjk..
k.kjihhhhijjk.
kj.kjihhhhiijk
.kjkkjhhhhhiih
.kih.kjhhhhhih
..jih.kkhhhhhg
...hh..kjhhhgg
..k......hhgg.
......k....g..''', **ICE),
    'Blizzard': art('''
......kk......
..k..kjjk..k..
..kj..kj..jk..
...kjkkjkjk...
.k..kjjjjk..k.
kjkkjjkkjjkkjk
.jjjjjkkjjjjj.
kjkkjjkkjjkkjk
.k..kjjjjk..k.
...kjkkjkjk...
..kj..kj..jk..
..k..kjjk..k..
......kk......
..............''', **ICE),
    'Avalanche': art('''
......k.......
.....kkj......
....kkjji.....
...kkjkhie....
..kkjkhded....
..kkkhdeedd...
.kkhkddkkkdd..
.kdkkdkkjjjd..
kkkkkkkjjjih..
kjjkjjkkkiihh.
kjjijjikkjkkjh
jjiikjjjkjjjih
.jihkjiihjiihh
..hh.iihh.hhg.''', slate='..de', **ICE),
    'Ice Armour': art('''
.kkk......kkh.
kkjjk....kjjhh
kjjjjkkkkjjihh
kjijjjkjjjihhg
.ihkjjkjiihhg.
..hkjjkjiih...
..hkijkiiih...
..hjiikiihh...
..kkjiiiihg...
..kjkkkkhhg...
..jiiihhhgg...
.kkj.kih.hhg..
.kji.jih.ihg..
..h...h...g...''', **ICE),
    'Frozen Spring': art('''
......kk......
..kkk.kk.kkk..
.kjjjkkkkjjjk.
kji.kjkkjk.ijk
ki..ijkkji..ik
k..kijkkjik..k
i..k.jkkj.k..i
...i.jkkj.i...
.....jkkj.....
.hhhhikkihhhh.
hjjiiijjiiiihg
.hjiiiiiihhhg.
..hhhhhhggg...
....gggggg....''', **ICE),
    'Frozen Spear': art('''
.........kkkk.
.......kkkjjk.
......kkjjjik.
......kjjiik..
......jjiihk..
......kihhj...
..k..kjhhj....
...kkjig......
...kkig.k.....
..kjkg..j.....
.kjg.k........
kjg...........
jg............
..............''', **ICE),
    'Crown of Ice': art('''
......kk......
......kj......
..k..kkjh..k..
..k..kjih..j..
.kkh.kjih.kjh.
.kjh.kjih.kih.
kkjhkkjihkkihg
kjihkjjihkjihg
kjiikjiihjiihg
kjiijjiiihiihg
.mGGmmGmmmmnn.
.HGGjjGGiiGmn.
.GmmGGmmmmmmn.
..nnnnnnnnnn..''', gilt='.nmGH', **ICE),
    'Absolute Zero': art('''
...kkkkkkkk...
..kjjjjjjjjh..
.kkkkkkkkkhhg.
.kjii1iiijhhg.
.kjir1riijhgg.
.kir121iijhgg.
.kir1221ijhgg.
.kr12321ijhgg.
.kr12331rjhgg.
.kir2332rjhg..
.kiir11rijhg..
.kjiiiiiijh...
khkkkkkkkkhkh.
.hhh.hhhhh.hh.''', **ICE, **FIRE),
}
