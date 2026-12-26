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
    'Archmage': art('''
........ww....
......wwvvv...
.....wvvvuvv..
.....wvvu..u..
....wwvvu.....
....wvvvu.....
....wvvvuu....
...wwvvvvu....
...hGGGggnn...
...hGGGggnn...
.wwwvvvvvvvuu.
wwwvvvvvvvvvuu
.uvvvvvvvvuuu.
...uuuuuuuu...''', votive='.uvwx', gilt='.ngGh'),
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
    'Arcane Lance': art('''
..............
.xx...........
.xww..........
..wxx.........
...xxxw.......
...wwxxw...w..
....xxwwwwxw..
....wxxxwwwv..
.....wxxxwvv..
......wxwwwu..
......wwwvvv..
.....wxvvuvww.
.....vvvu..wvu
............u.''', **ARCANE),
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
.....34443....
...3444..443..
..344......43.
.444.......43.
.344......43..
444443...43...
..3443..43....
..443..gPg....
.344....pPs...
.444443..pPs..
...443....pPs.
..443......SS.
..44..........
..4...........''', gilt='...g', **WOOD, **STORM),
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
..2.....22....
..33..33332...
..334444443...
...44555544332
2.445555554432
334555555554..
.3455555555432
.3455555555432
..455555555433
23445555554.2.
.33445555443..
...4444444333.
..33344.33.33.
..22........2.''', crown='..23', flame='....4', hoar='.....5'),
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
}
