"""The icons of what is worn on the back, by our own hand: armours, cloaks, robes, and the pelts the tanner buys. See icons.py.

A garment stands empty and faces us, the light from its upper left, in the colours the hero wears it in (hero.py's
wardrobe). Plate is told by hard facets, mail by its rows, leather by soft folds and stitches, silk by long bright folds.
"""
from kit import C

SMALL, LARGE = {}, {}


def worn(name, rows, *stuffs, **more):
    """One picture, placed by hand, a letter a pixel: 0..5 the tones of its first stuff, a..f of its second, u..z of its
    third; `more`: a capital a colour. 14 across it is the small one, 26 the large."""
    rows = rows.split()
    wide = len(rows[0])
    assert wide in (14, 26) and len(rows) <= wide, '%s: %d across, %d high' % (name, wide, len(rows))
    for j, r in enumerate(rows):
        assert len(r) == wide, '%s: row %d is %d across: %s' % (name, j, len(r), r)
    key = {letter: C(stuff, tone) for letters, stuff in zip(('012345', 'abcdef', 'uvwxyz'), stuffs) for tone, letter in enumerate(letters)}
    key.update((n, C(*to)) for n, to in more.items())
    y = 1 + (wide - len(rows)) // 2
    (SMALL if wide == 14 else LARGE)[name] = lambda c: c.map(1, y, rows, key)


worn('leather_armor', '''
....222221....
.444200002332.
45443000033322
44434LL3323321
34434003323221
22214LL3322111
...44433332...
...4443WWK2...
...3443WKK1...
...111GG111...
..4443333322..
..3222222211..
''', 'timber', K=('jet', 2), W=('plaster', 4), L=('timber', 5), G=('gilt', 3))

worn('iron_armor', '''
....322221....
.445300002332.
45540300203332
45430443303321
34320443303221
11104443320111
34304543320321
121.444332.111
...34433221...
...111G1110...
..4430330321..
..4320320211..
''', 'stone', G=('gilt', 3))

worn('runic_armor', '''
3443.222.3332.
4432200013321.
4332200013221.
abbb22011abba.
2331W2W1V1221.
2231W2W1V1211.
...32WWV11....
...322W111....
...322V111....
...abbbbaa....
..330332021...
..220221011...
''', 'stone', 'lilac', W=('votive', 4), V=('votive', 3))

worn('scaled_mail', '''
....H0000h....
.444H0000h332.
45444H00h33322
22422Hhh211211
44444433333332
21122412231122
...44443332...
...22412211...
...hhHGhhhh...
..4444333332..
..2412241122..
..4444333321..
''', 'pine', H=('hair', 2), h=('hair', 1), G=('hair', 4))

worn('city_plate', '''
....deddcb....
.454d0000b332.
45430d00c03322
443304dc303221
dedc0BBBQ0ddcb
34204BwBQ20321
cdc.4wwwQ2.ccb
...443BQ221...
...43332221...
...cddedccb...
..4430330321..
..ddc0dc0ccb..
''', 'iron', 'gilt', B=('blue', 2), Q=('blue', 1), w=('plaster', 5))

worn('blackiron_plate', '''
4............3
433..2222..322
34332000013221
23323200122211
eEe13322211eeq
121.33Ee21.110
...332Ee211...
...232eq111...
...22211110...
...eEeeeeqq...
..3320320211..
..2210210110..
''', 'blackiron', E=('flame', 2), e=('flame', 1), q=('flame', 0))

worn('warden_hauberk', '''
....d0000c....
.333dd00cc221.
33233ddcc22121
2323T2TT2T1221
3323TTTTTT1211
323033TT320121
ddc.3T11T1.ccb
...33T11T21...
...32321221...
...23312212...
...edddcccb...
...dcdccbbb...
''', 'silver', 'thatch', T=('water', 1))

worn('knights_mail', '''
....200001....
.333200001221.
3323RR00rr2121
3233RRGgrr1221
2332RGGggr2211
3320RRGgrr0121
3230RRGgrx0211
212.RRRrrx.110
...1nnGgnn0...
...3RRrrrx1...
...2Rrrrxx1...
...1rrrxxx0...
''', 'silver', R=('red', 2), r=('madder', 2), x=('red', 1), G=('gilt', 4), g=('gilt', 3), n=('gilt', 2))

worn('resignation_mail', '''
....200001....
22322000011211
23212100112110
32221211121110
2211ffffff1110
1210cffffc0110
110.fcffcf.000
...2ffrrfe0...
...2eerree1...
...21221210...
...12211110...
...22122111...
''', 'blue', 'plaster', r=('red', 2))

worn('traveler_cloak', '''
....443322....
...43000022...
..4433002232..
.44433GG23322.
.45433aa23322.
.44343aa23232.
444343aa232322
4PP343ab232322
4pP443ab223222
444343ab232221
434433bb222321
33333.aa.22211
''', 'thatch', 'timber', G=('gilt', 4), P=('water', 2), p=('water', 1))

worn('shadow_cloak', '''
.....332......
....433221....
....430011....
...43000021...
...42000011...
..4433002211..
..443W002211..
.4434W0012211.
.443320012121.
.4343W0012211.
.4343W0022121.
443.32.0212.11
4.3..2...1...1
''', 'gloom', W=('plaster', 3))

worn('nobodys_cloak', '''
....344332....
...34000022...
...44000022...
...34433221...
...332SS221...
...44313211...
..4432132121..
..44321321200.
.34331332110s0
.44321332100s0
.4432133120bS.
343313321200..
3.32.322.11...
''', 'water', 'blue', S=('silver', 2), s=('silver', 4))

worn('oilskin_coat', '''
....332111....
...32000011...
..3322001111..
.233222111110.
.3202G20G1011.
32203220110110
32102G20G10110
22103220110110
22102G20G10100
110.322011.000
...32210110...
..3222101110..
..2211100100..
''', 'water', G=('gilt', 3))

worn('ranger_jerkin', '''
....310012....
..3433002221..
.344343022321.
34434323232211
43413423123121
3.4d3b2c13b2.1
...dcbbcb2....
...dccccbb....
...aaaGaaa....
..3443232221..
..3432322121..
..3.4.32.12.1.
''', 'moss', 'timber', G=('gilt', 3))

worn('mage_robe', '''
....c0000b....
...22c00b11...
..2322dc1111..
.23222dc11110.
.23202dc10110.
232202dc101110
2221cddccb0110
ddc122dc110ccb
...322dc111...
...322dc111...
..3222dc1110..
..3212dc1010..
.dddcdedcbcbb.
''', 'blue', 'gilt')

worn('frostweave_robe', '''
...fff00eed...
..ffff00eeed..
.ffefffeeeede.
.efedeefdeddd.
.343044330321.
34430443303221
3430SSSssr0321
ffe04443320eed
...44433322...
...44333222...
..4443333222..
.ffeffeeedeed.
.eeddeeddddcd.
''', 'ice', 'plaster', S=('silver', 4), s=('silver', 2), r=('silver', 1))

worn('silkweave_robe', '''
....b0000a....
...34b00a22...
..3443ba2222..
.343333ba2221.
.3430433b0221.
3433bcbbba0221
343043bc320221
343043bb220221
bcb043ab230bba
...4332a322...
..4433233232..
..4332332321..
.bcbbbcbbbbaa.
''', 'silver', 'lilac')

worn('wolf_pelt', '''
....4....3....
....443332....
33...4322...22
34444322333221
.334432123322.
...44321332...
...44321332...
...34321322...
.334432123221.
3344.4322.2211
33...4332...11
.....3322.....
......21......
''', 'pelt')

worn('yeti_fur', '''
...445..Tt4...
.4455545Tt444.
45555455Tt5443
55535545Tt4433
54335553Tt5443
45555533Tt4432
55355455Tt4332
43355533Tt3432
44555355Tt4321
.4433343Tt322.
.33.423.Tt21..
..2..2...1....
''', 'frostfur', T=('timber', 3), t=('timber', 2))

worn('snowball_tuft', '''
.......55.....
......5543....
.....554.33...
...55554......
..5555443.4...
.455444355443.
.554435554433.
45544355443332
.4433554433322
.3443554433221
..33344433221.
....33.332....
''', 'plaster')
