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
