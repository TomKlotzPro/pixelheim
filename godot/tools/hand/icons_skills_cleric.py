"""The cleric's skills, by our own hand (icons.py packs them): what every cleric knows, the templar's dawn and the oracle's
night. Gold to cream is the light; what heals is a sprig, a book, a hand, a bowl of water; the oracle's are blue, with a few
gold stars. No cross stands anywhere: a star has five points."""
import numpy as np
from icons_skills_mage import art
from kit import C, poly

LIGHT = dict(crown='.12345', hoar='.....W')  # 1 2 the edge, 5 the heart; W the very middle
LEAF = dict(leaf='..abcde')
STONE = dict(stone='ABCDEF')
NIGHT = dict(glacier='mno', blue='..uvw')  # m to o the sky, u to w what shines in it
STEEL = dict(iron='.GHIJK')

SKILLS = {
    'Mend': art('''
.cd...........
.ddcc..cdd....
.cddcb.ddcc...
..cccb.dccb...
...bbaaccb....
......abb..cd.
.cdd..aab.cddc
.ddccb.abcddcb
..cccbbaabccb.
....bbb.ab....
.........ab...
......4..5a.4.
.......44554..
........33....''', **LIGHT, **LEAF),
    'Mend II': art('''
.cd...dd......
cddc.cddc.....
cddcb.ddcb.cd.
.ccbb.dcb.cdd.
...bba.b.cddc.
cd...ab.bdcc..
cddc..aab.....
.ddccb.ab..cdd
..ccbbaab.cddc
.cd.bb.aabcdcb
cddcb.4.ab.bb.
.bccb..454a.4.
...4.44555544.
......33333...''', **LIGHT, **LEAF),
    'Martyr': art('''
..............
..ooon..nnmm..
.opponn4nnnmm.
oppnnnn4nnnmml
oponnn4nnnnmml
onnnnn45nnnmml
nnnnn4nn44nmml
.nnn4nnnnn3ml.
..nn4nnnnmml..
...nn4nnmml...
....nn3mml....
.....mmml.....
......ml......
..............''', red='lmnop', **LIGHT),
    'Divine Word': art('''
.......4......
......54......
.....455......
.....4554.....
....34WW4.....
....35WW53....
....35WW53....
.fff.4WW4.fff.
ffffff55ffffff
fcccff54fccccf
ffffffdcfffffe
ncccffdcfccccm
nneeeedceeeemm
.nnnmmllmmmmm.''', plaster='abcdef', blue='lmnop', **LIGHT),
    'Blessed Hands': art('''
......rr......
...rr.rq.rr...
...rq.rq.rq...
...rq.rq.rq.rr
...rq.rq.rq.rq
rr.rq.rq.rq.rq
rrqrrqrrqrrqrq
.rrqr444rrrrqq
..rrr45554rrq.
...rr45554rqq.
....r34443qq..
.....rrrqqq...
.....zzzyyx...
.....zzyyyx...''', skin='opqrs', ivory='..xyz', **LIGHT),
    'Mercy': art('''
..............
..............
....VVVVUU....
..VVeeeeeeUU..
.VVeffffffeeU.
VVeffgghgffeTT
VUeffg55ggfeTT
VVUeffffffeTTS
VUUUUUUUTTTTSS
.UUUUUUUTTTSS.
..UUUUTTTTSS..
....TTTTSS....
...UUUTTTSS...
..............''', canvas='..STUV', water='..efgh', **LIGHT),
    'Smite': art('''
........34554.
........34554.
.......34554..
.......34554..
......34554...
......34554...
.....34554....
.2...34554..2.
.3..34554...3.
.43.34554..34.
..43455554.4..
.2344555544332
23445555554432
...333333322..''', **LIGHT),
    'Smite II': art('''
...34...34554.
...34...34554.
..34...34554..
..34...34554.4
.34...34554..4
.34...34554.34
34...34554..3.
3....34554.34.
32..34554..3..
.4..34554.34..
.4334555543...
2344555555432.
34455555554432
..3333333322..''', **LIGHT),
    'Zealotry': art('''
...2..........
...32.........
..2432........
..24542.......
..235532......
...2332z......
.....zzzy.....
....zzzyyy..2.
.....zyyyyx.32
......yyyyx243
.......yyx2453
........x.2552
...........232
..............''', ivory='..xyz', **LIGHT),
    'Bell of Judgement': art('''
......33......
.....3..2.....
.....4432.....
....455332....
.4..4543322.4.
4...4543322..4
4...4543322..4
4..44543322..4
4..45433322..4
.4.45433322.4.
..4454333322..
.332222222221.
..1111111111..
......43......''', **LIGHT),
    'Holy Nova': art('''
...2..........
.......3443...
..3...44..43..
.2...45.....3.
.4..4555.....2
.4.4555554....
.445WW5554....
..45WW5544.2..
...5555443.4..
....554443.4..
2.....3433.3..
.3...33..33...
..3333........
.......2......''', **LIGHT),
    'Fervour': art('''
......2.......
......32......
...2.243......
...32244.2....
..2432454232..
..2444455442..
..2445555442..
.TTTTTTTTTTSS.
UUUUUTTTTTTTSS
.TUUTTTTTTSSS.
..TTTTTTTSSS..
....TTTSSS....
.....TSS......
...TTTTSSSS...''', umber='.STUV', **LIGHT),
    'Sanctuary': art('''
......44......
.....4554.....
....455443....
...45544443...
..4554cd4443..
..454cddb443..
.4544cdcb4443.
.45cd4b4cd443.
.45cddbcddb43.
..34bccbbb33..
..3444ba4433..
...34444433...
....333333....
......22......''', **LIGHT, **LEAF),
    'Aegis': art('''
..............
.445444433332.
.4onnnnnnnm32.
.4nnn3443nmm2.
.4nn345543mm2.
.3nn345543mm2.
.3nnn3443mmm2.
.3nnnnnnmmmm2.
.33nnnnmmmm22.
..3nnnnmmmm2..
..33nnnmmm22..
...33nnmm22...
....332222....
......22......''', woad='.mno', **LIGHT),
    'Serenity': art('''
..............
.....zzyy.....
....zzyyyx....
.....yyxx.....
..............
...FFEEEEDD...
..FEEEEEDDDC..
...EEDDDDCC...
..............
...VVUUUUTT...
.VVUUUUUTTTTS.
VUUUUUUTTTTTSS
.UUUTTTTTTSSS.
...TTTSSSSS...''', ivory='..xyz', boulder='.STUV', **STONE),
    'Sainthood': art('''
......3.......
......44......
.....4554.....
.....3553.....
......33...3..
.3...5yy5..44.
.44..zyyx.4554
4554.zyyx.3553
3553.zyyx..33.
.33..zyyx.5yy5
5yy5.zyyx.zyyx
zyyx.zyyx.zyyx
.334444443332.
...22222222...''', ivory='..xyz', **LIGHT),
    'Sunfire': art('''
......2.......
......32......
.....243......
..2..2442.2...
..32.24542.3..
..24223454242.
.2442245542442
.2454245542453
..245445544542
.2.2455545542.
..324555555423
34455555555443
.234444444432.
...22222222...''', **LIGHT),
    'Radiant Hammer': art('''
............43
...........432
..........432.
...55....432..
..555...432...
.55525.432....
445245532.....
44234455......
...334455.....
....3344523...
.....3342333..
......32333...
.......233....
......222.....''', **LIGHT),
    'Foresight': art('''
......55......
.4....44....4.
.34...33...43.
..3........3..
....334433....
..33zzzzzz33..
.3zzznnnozzz2.
3zzznkkknozzz2
2zzznnkmnozzz2
.2zzmkkkmozz2.
..22zmmmmz22..
....222222....
..............
..............''', ivory='..xyz', woad='.mno', **LIGHT),
    'Dawnbreaker': art('''
........3.....
....3...4...3.
.....3344433..
.....3455443..
.....45WW544..
...34455554432
.....4555443..
.....3444433..
....vt33332...
...vut..3..2..
..vut...2.....
.vut..........
45t...........
34............''', canvas='.stuvw', **LIGHT),
    'Providence': art('''
.....54.......
...vv43uu.....
..v......u....
54...ddc..54..
43..ddcc..43..
v...dccb....u.
v.dd.cb.cc..u.
v.ddcb.dccb.u.
.v.ccbaccb.u..
.54..ab...54..
.43...a...43..
...v.....u....
....uu54u.....
......43......''', **NIGHT, **LEAF, **LIGHT),
    'Judgement Sun': art('''
.......32.....
...3...33..3..
...33344433...
.v..34555433..
vw.34555554333
vw.345WW5543..
vw.345WW55432.
vvw34555554332
uvw.34555543..
uvvw.3444433..
.uvvw..333.32.
..uvvwwwwwwv..
...uuvvvvvu...
.....uuuu.....''', glacier='.uvw', **LIGHT),
    'Rewrite Fate': art('''
..........zzz.
........zzzzy.
.......zzzyzy.
......zzzyzyy.
......zzyzyy..
.....zzyzyyx..
.....zyzyyx...
....zzzyx.....
....zyyx......
....3x........
...34.........
.44.2....nn...
5555544.nnnnn.
...4444nn..nn.''', ivory='..xyz', red='..no', **LIGHT),
    'Halo': art('''
..............
..............
.......22222..
.....222...22.
...333......22
..33........33
.33........333
33........343.
34......3444..
35443344554...
.355555554....
...44444......
..............
..............''', **LIGHT),
    'Holy Nova II': art('''
......32......
....333.......
....43.44433..
.2.445544.333.
.3.44555554.22
.3.55WW55544..
.4455WW555.44.
.44.555554544.
..445555455.3.
22.45554544.3.
.333.445544.2.
..33444.34....
.......333....
......23......''', **LIGHT),
    'Choir of Dawn': art('''
......43......
.3....43....3.
.43...43...43.
..43..43..43..
..43..43..43..
3..43.43.43..3
43..4....4..43
.43...44...43.
..3.455544.3..
...45WW5544...
..45WWW55544..
..4WWW555544..
44444444433333
.222222222222.''', **LIGHT),
    'Shield of Faith': art('''
..........KK.K
..........KKKJ
....4444.kwKJJ
..444444kwsk..
.44222kwsk33..
.4255kwsk523..
4425kwk45523..
42555k345523..
425554334522..
442555544232..
.4425544232...
.3442222332...
..33333322....
....2222......''', ink='k', timber='...s.w', **STEEL, **LIGHT),
    'Blessed Arms': art('''
.....4........
..4.454..4....
..5445544544..
.455KJ5JI5554.
.45KJIJIHJI54.
..5KJIJIHJIH4.
.4JKJIJIHJIH5.
.5KJHIHHGHHG4.
.4KKJJJIIHHG..
..JKJJIIIHG...
..4JJJIIHHG...
..454444433...
..IJJIIHHHG...
..HIIIHHHGG...''', **STEEL, **LIGHT),
    'Renewal': art('''
....dddcc.....
..eddddccccb..
.edd.....cccb.
.ed..ddd..ccb.
ed..eddccb.cb.
ed.ed...cb.cb.
.d.ed.45.b.cb.
.d.dc.554.ccb.
.dd.dcb4..cb..
..dd.....cbb..
...ddc..cbb.d.
.....c.cbb.ddc
......cbba.cc.
.....cbba.....''', **LEAF, **LIGHT),
    'Guardian Angel': art('''
.5..........4.
.W5........54.
.WW5......554.
.WWW5....5554.
5.WWW5..5554.4
W5WWW5..5554W4
WWWWW5..5555W4
.WWWW54.55554.
5WWWW54.555554
WWWWW54.55554.
..WWW54.5554..
.WWWW5..55554.
...WW5..555...
.....4..4.....''', **LIGHT),
    'Falling Star': art('''
tu...tu.......
.uu...uu......
..uv...uv.....
...vv...vw....
t...vw...w....
uu...ww..4....
.uv...w.454...
..vv....454...
...vw444555443
....w.4555543.
.......45543..
.......45543..
......4443443.
......44...33.''', blue='.tuvw', **LIGHT),
    'Omens': art('''
...44444433...
..4nnnnnnm3m..
..4nnnn4nm3mm.
..4n55nnnm32m.
..455nnnnm32m.
..455nnn4m32m.
..455nnnnm32m.
..4555nn5m32m.
..4n55555m32m.
..4nn555mm32m.
..4nnnnnmm32m.
..4n4nnmmm32m.
...33333322m..
....mmmmmmm...''', **NIGHT, **LIGHT),
    'Foretold': art('''
.....uvuu.....
...ovwwvuuo...
..ovwWwvuuon..
..uwWwvvuuon..
..vwwvv5uuon..
..uvv55555on..
..uuvv555oom..
..ouuo5o5onm..
...ooooonnm...
....nonnnm....
...44333332...
....443332....
.....4332.....
...44433322...''', **NIGHT, **LIGHT),
    'Constellation': lambda c: starry(c),
    'Hourglass': art('''
..4444444333..
...33333332...
...wv...vuu...
...wv...vuu...
...w45554vu...
....w4543u....
.....w43u.....
......5.......
.....w4vu.....
....wv5vvu....
...wv.4.vuu...
...w.4553vu...
...w4554433...
..4444444333..''', **NIGHT, **LIGHT),
    'The Stopped Hour': lambda c: tumbled(c),
}


def starry(c):
    """A round of the night, seven stars in it and the line drawn from one to the next."""
    yy, xx = np.mgrid[0:16, 0:16]
    round_ = np.hypot(xx - 7.5, yy - 7.5) < 7.2
    c.fill(round_, 'glacier', 0)
    c.fill(round_ & (np.hypot(xx - 6.4, yy - 6.2) < 6.6), 'glacier', 1)
    stars = [(2, 6), (5, 3), (8, 5), (6, 10), (10, 12), (12, 7)]
    for (x0, y0), (x1, y1) in zip(stars, [*stars[1:], stars[2]]):
        c.line(x0 + 1, y0, x1, y1, C('blue', 3))
    for x, y in stars:
        c.rect(x, y, x + 1, y + 1, C('crown', 4))
        c.dot(x, y, C('hoar', 5))


def tumbled(c):
    """An hourglass on its way over: its sand has stopped where it was."""
    a = np.radians(38)
    way, side = np.array([-np.sin(a), np.cos(a)]), np.array([np.cos(a), np.sin(a)])  # down the glass, across it
    at = lambda *spots: poly(16, 16, [np.array([7.5, 7.5]) + side * x + way * y for x, y in spots])
    glass = at((-3, -4.6), (3, -4.6), (2.8, -2.8), (.5, 0), (2.8, 2.8), (3, 4.6), (-3, 4.6), (-2.8, 2.8), (-.5, 0), (-2.8, -2.8))
    c.fill(glass, 'blue', 3)
    c.fill(glass & at((0, -7), (5, -7), (5, 7), (0, 7)), 'blue', 2)
    c.fill(at((-2.4, -3.4), (2.4, -3.4), (0, -.6)) & glass, 'crown', 4)
    c.fill(at((-2.6, 5), (2.6, 5), (0, 2.8)) & glass, 'crown', 4)
    for y in (-5.1, 5.1):
        c.fill(at((-4, y - .6), (4, y - .6), (4, y + .6), (-4, y + .6)), 'crown', 3)
        c.fill(at((-4, y - .6), (1, y - .6)), 'crown', 4)
    yy, xx = np.mgrid[0:16, 0:16]
    turn = np.degrees(np.arctan2(yy - 7.5, xx - 7.5))
    for tone, where in ((3, (turn < -108) & (turn > -166)), (1, (turn > 14) & (turn < 72))):  # what it has stopped: an hour's dial
        c.fill((np.abs(np.hypot(xx - 7.5, yy - 7.5) - 6.4) < .62) & where, 'blue', tone)
