"""The letters, small and large, and the small marks: stats, screens, ailments, the kings' hoard (icons.py packs them)."""
from things_shapes import *
from icons_shields import by_hand

# A letter is told from the next by how it is folded and what holds it shut, never by its writing: its ink is a plain stroke or two.
SMALL = {
    'chancellors_letter': by_hand('''
        ...........22.
        ......2222221.
        .222222222214.
        12222AAB222144
        4412AABBBB1444
        4444ABABBDD444
        4444BBAABDD444
        .444BBBBDDD444
        .4433BBDDD3344
        .433BD333BD333
        .33BD33..BD...
        ..............''', ivory='.1234', red='EDBA'),
    'letter_wenna': by_hand('''
        .55...........
        .44444t4......
        .54444t4444444
        .55VV4t4VV4455
        .5VtTVtVtTV555
        ttVTVTtTVTVttt
        555VTTTTTV5555
        555VTVTVTV555.
        55VTV5T5VTV55.
        rr4V44T444V44.
        .....rT444444.
        ...........33.''', thaw='...345', water='.VUTt', rust='....r'),
    'letter_pell': by_hand('''
        ..........yyy.
        ........yyyyqY
        ...2222yyyyqYY
        .22222yyyyqYY.
        .12222yyyqYYY.
        .41222yyqYY4..
        ..4122yqYY44..
        ..4441q14444..
        ..44443334444.
        ..44q33333344.
        ..1q333333333.
        ...13333333...
        ...111........''', ivory='.1234', crown='..qYy'),
    'letter_hale': by_hand('''
        ...3333.......
        ...2222333333.
        ...222222222..
        ...222222222..
        ...22kkkk222..
        ..22kssssk22..
        ..22kskksk22..
        ..11kskksk22..
        ..44kskksk11..
        ..44kskksk4...
        ..444kskk44...
        ..444444443...
        .4444444433...
        .......3333...''', ivory='.1234', soot='k..s'),
    'letter_aske': by_hand('''
        ...........ww.
        .....wwwwwwwc.
        wwwwwwbwbbbca.
        cwbbbbbbbbcaa.
        aacbbHSSbbcaaa
        aaaccSSssaaaaa
        aaaaaSSssaaaaa
        .aaaabssbbaaaa
        .aaabbbbbbbaaa
        .aabbbbbbbbbww
        .wwbbwwbw.w.w.
        .ww..w..w...w.
        ..w.....w.....''', ice='.dcbaw', blue='.sSH'),
    'letter_morvax': by_hand('''
        .44...........
        .44444444.....
        .444444444s444
        sss44444EEe444
        .44sssssEeeo44
        44444444eeooss
        4nnnn4444oo444
        444444444s444.
        4kkkkkk44s444.
        333344444s443.
        .....3333s333.
        ............3.''', canvas='..n34', ember='..oeE', cocoa='.s', ink='k'),
    'keepsake_recipe': by_hand('''
        .......555b...
        .555555553brk.
        .5nnnnnn54brkk
        .5555555543bk.
        .5nnnnnn3brk..
        .55555555brk..
        ..5nnnn543brk.
        ..555555543brk
        ..5nnnnn3brk..
        ..555554brk...
        ..5nnn53brk...
        ..55543brk....
        ..44..........''', pale='..b345', umber='.n', rust='.r', char='k'),
    'oak_letter': by_hand('''
        .....3333.....
        .33333333.....
        23333wwww3.55.
        5233wwWWww555.
        552wwWWwwwx555
        555wwwwwwxx555
        .55wwwwwxxx555
        .55xwwxwwx4455
        .544wx4wx44444
        .544wx44x44...
        .444x44.......''', canvas='.2345', straw='..zxw', plaster='.....W'),
    'watchword': by_hand('''
        ...55.....55..
        .5555.55555555
        .5n5555nnnn554
        55555555555554
        .5n555nnnnn554
        .555555555554.
        .5kkkkkkkkkk4.
        55kkkkkkkkkk4.
        .555555555554.
        .5rrrrrrrrrr54
        .555555555554.
        .5rrrrrrr5554.
        55555.5554.44.
        .54....44.....''', moult='...n45', tar='.k', red='.r'),
}


# One set: steel, brass, chestnut leather, cream paper, and one accent each; lit from the upper left.
STEEL, BRASS, HIDE, PAPER = ('iron', 'crown', 'chestnut', 'ivory')

MARKS = {
    'stats/maxHp': by_hand('''
        ..4443.2221..
        .4w443222221.
        4443333332211
        4432222222111
        3332222222111
        2332222222110
        .22322222110.
        ..223222110..
        ...2232110...
        ....22110....
        .....210.....
        ......0......''', red='01234', plaster='.....w'),
    'stats/mana': by_hand('''
        ....3.....
        ....32....
        ...332....
        ...3322...
        ..33222...
        ..332222..
        .33222222.
        .332LL2221
        332LWWL221
        332LWWL221
        3322LL2211
        .322222211
        ..2222111.
        ...1111...''', blue='01234', soul='...LW'),
    'stats/energy': by_hand('''
        .....55444.
        ....554443.
        ....54443..
        ...554443..
        ...54443...
        ..554443333
        ..544444332
        .554444332.
        .33355432..
        ....5432...
        ....542....
        ...542.....
        ...52......
        ..52.......''', crown='012345'),
    'stats/endurance': by_hand('''
        ..gggg........
        .gbBBbg.......
        gbbbbbbg...g..
        GggggggG...gG.
        .GGGGGGd...43.
        .444332....43.
        .4443332..432.
        .44433322.432.
        ..4443gG24332.
        ..44433gG332..
        ...4433gG32...
        ....33322G....
        ......222.....''', umber='.1234', crown='..dGg', blue='..bB'),
    'stats/strength': by_hand('''
        ....54.54....
        .54.43143.43.
        .43143143132.
        .43143143132.
        .32132132121.
        .00000000132.
        555444430332.
        544443332032.
        433333222032.
        .32222200322.
        ..333332222..
        .ggggggggGGG.
        .gGGGGGGGDDD.''', ember='012345', crown='..DGg'),
    'stats/intelligence': by_hand('''
        ......o.......
        ......oo......
        .....oyyo.....
        .....oYYo.....
        ......wu......
        44....Wu....33
        4444..Wu..3333
        v4444.Wu.3333v
        v444444333333v
        v4nnnn43nnnn3v
        v444444333333v
        v4nnnn43nnnn3v
        vvv44443333vvv
        ..VVVVvvVVVV..''', ivory='.n234', flame='.oyY', lilac='V.v', straw='..uwW'),
    'stats/dexterity': by_hand('''
        WW............
        WWWw.tttt.....
        .WWWwtTTTt....
        ..WWw44332....
        WWwwu44332....
        .WWwu44332....
        ..Wwu44332....
        ..uwu44332....
        ...uu443332...
        .....444433332
        .....444333333
        .....443333332
        .....sssssssss
        .....SSSS.....''', moss='01234', plaster='..quwW', chestnut='.Ss', tan='..Tt'),
    'stats/defense': by_hand('''
        554444444433
        5bbbbbccccc2
        4bbbbbccccc2
        4bbbbbccccc2
        4bbbgggcccc2
        4bbgggGGccc2
        4bbggGGGccc2
        4bbbGGGcccd2
        .4bbbbcccd2.
        .4bbbbcccd2.
        ..4bbbccd2..
        ...4bbcd2...
        ....4bd2....
        .....42.....''', iron='012345', woad='.dcba', crown='...Gg'),
    'stats/armor': by_hand('''
        ....322223....
        .54.310013.32.
        544.431134.322
        544.445433.322
        444.445433.321
        333.445433.221
        .2..445433..1.
        ....444433....
        ....444332....
        ....ggggGG....
        ...44433322...
        ...444.3332...
        ...333.2221...''', iron='012345', crown='..dGg'),
    'stats/attack': by_hand('''
        55............
        4555..........
        .3245.........
        .33245........
        ..33245.......
        ...33245......
        ....33245.....
        .....33245...g
        ......33245.gG
        .......3324gG.
        ........33gG..
        .........gGhh.
        ........gG.hhH
        .......gG...hH''', iron='012345', crown='..dGg', boot='..Hh'),
    'stats/weight': by_hand('''
        ....44433....
        ....4...2....
        ....4...2....
        ....4...2....
        ...3444332...
        ..344333322..
        ..443333322..
        ..443333322..
        .44333333222.
        .4333ggG3222.
        .4333gGG3222.
        4433333333222
        4333333332221
        2222222221111''', blackiron='01234', crown='..dGg'),
    'screens/inventory': by_hand('''
        ....333322....
        ...3......2...
        ..3........2..
        ..3........2..
        .444444433333.
        44333333333332
        43333333333332
        43333333333332
        43333ggGG33332
        13333gk1G33321
        21111gGGd11111
        22222222222211
        22222222222211
        .222222222111.''', chestnut='01234', crown='..dGg'),
    'screens/map': by_hand('''
        ...........44.
        .444......4113
        44444444434432
        4444444rr34432
        4ggg444rr34432
        ggggg444434432
        44gg444r434432
        444444r4434432
        444rr44bb34432
        44r444bbb34432
        4444444bb34432
        3r444444434432
        .333...333432.
        ...........32.''', pale='012345', red='..r', moss='...g', blue='..b'),
    'screens/stats': by_hand('''
        E............e
        EE..........ed
        Ee...4443...ed
        Eee.444333.eed
        .Ee44w43332ed.
        .eeg444333Ged.
        ..d44443333d..
        ..gggggggggG..
        ..GGGGggGGGd..
        ......gG......
        ......gG......
        ......Gd......''', iron='01234w', crown='..dGg', ivory='..deE'),
    'screens/skills': by_hand('''
        ....4443......
        ..44443333....
        .4444333332...
        .4443333332.g.
        4444333322.ggg
        444333322.gwgG
        .4333222.ggGGG
        ..332t2..gGGGd
        ....tt...tGGd.
        ....ttt.tt....
        .....Tttt.....
        .....Ttt......
        .....Ttt......
        ....TTttu.....''', moss='01234', crown='..dGgw', umber='.utT'),
    'screens/codex': by_hand('''
        .abbbbbbbbbc.
        aagbbbbbbbgc.
        aabbbbbbbbbc.
        ggbbbbbbbbbc.
        aabbbbbgggbc.
        aabbbbbgkgggG
        aabbbbbgkGGGd
        aabbbbbGGGbc.
        ggbbbbbbbbbc.
        aabbbbbbbbbc.
        aagbbbbbbbgc.
        abcccccccccc.
        acppppppppps.
        .ccccccccccc.''', woad='.cba', crown='..dGg', ivory='..s.p', ink='k'),
    'screens/journal': by_hand('''
        ..4444..4444..
        .444443344444.
        c444443244444c
        c4nnn43rRnnn4c
        c444443rR4444c
        c4nnn43rRnn44c
        c444443rR4444c
        c4nn443rRnnn4c
        c444443rR4444c
        c333332rR3333c
        .ccccccrRcccc.
        .......rR.....
        .......r.R....''', ivory='.n234', chestnut='..c', red='.Rr'),
    'screens/menu': by_hand('''
        ....3322....
        ...3....2...
        ..3......2..
        ..3.4432.2..
        ..344332 22..'''.replace(' 22', '22') + '''
        .44333322211
        ..5oyyyyo2..
        ..4oyFFyo2..
        ..4yyFFyy2..
        ..4yFFFFy2..
        ..4oyFFyo2..
        ..3ooyyoo1..
        .44333322211
        .33222211111''', oldgold='012345', flame='.oyF') if False else by_hand('''
        ....3322....
        ...3....2...
        ..3......2..
        ..3.4432.2..
        ..34433222..
        .4443333222.
        ..4oyyyyo2..
        ..4oyFFyo2..
        ..4yyFFyy2..
        ..4yFFFFy2..
        ..4oyFFyo2..
        ..3ooyyoo2..
        .4443333222.
        .3332222111.''', oldgold='012345', flame='.oyF'),
    'ailments/poison': by_hand('''
        ....4.....
        ....43....
        ...443....
        ...4433...
        ..44333...
        ..443333..
        .44331332.
        .4431k1332
        4431kkk132
        441kkkkk12
        431kkkk122
        .331111222
        ..3332222.
        ...2222...''', jelly='012345', gloom='k'),
    'ailments/burn': by_hand('''
        ....r.....
        ....ro....
        ...rroo...
        ...roooo..
        r..rooyo..
        rr.oooyoo.
        rorooyyyoo
        roooyyyyoo
        roooyFFyoo
        rooyyFFyyo
        .royyFFyo.
        ..rooyyo..
        ...oooo...''', flame='royF'),
    'ailments/stun': by_hand('''
        .......y......
        ......yYyddd..
        ....dd.y....d.
        ..dd.........l
        .d..........y.
        .l.........yYy
        .l..........y.
        ..ly.....ll...
        ..yYyllll.....
        ...y..........''', lilac='..dl', crown='...yY'),
    'hoard/goblet': by_hand('''
        .55444433.
        5111111113
        5544443332
        4544433332
        .54443332.
        .44443332.
        ..444332..
        ....43....
        ....43....
        ...4432...
        ..44rr32..
        .444rr332.
        4444333322''', crown='012345', red='..r'),
    'hoard/sceptre': by_hand('''
        .....gG.......
        .BBBbgG.......
        .BWbbg........
        .Bbbcg........
        .bbccgG.......
        gggggGG.......
        GG..GGGg......
        .....dGGg.....
        ......dGg.....
        .......dGg....
        .......ddGgg..
        .........dGg..
        ..........dGgg
        ...........dGg''', crown='.dGg', blue='.cbBW'),
    'hoard/plate': by_hand('''
        ....555444....
        ..5554444433..
        .544222222433.
        54422333333433
        54423333334432
        44433333345332
        .443344455332.
        ..3333333322..
        ....222222....''', crown='012345'),
    'hoard/chain': by_hand('''
        ....425425....
        ..52......45..
        .44........24.
        .2..........5.
        54..........43
        42..........2.
        .54........53.
        ..24......42..
        ...35424453...
        ....255332....
        ....54rr33....
        ....54rr33....
        ....243332....
        .....2222.....''', crown='..2345', red='..r'),
    'hoard/ring': by_hand('''
        ...ggggggg...
        ..gaaaaabbg..
        ..gawwbbbcH..
        ..gabbbbbcH..
        ..gabbbbccH..
        ..gbccccccH..
        ..44HHHHH33..
        .544.....33G.
        .54.......3G.
        .54.......3G.
        .544.....33G.
        ..54433333G..
        ....33GGG....''', crown='..G345', gilt='..H.g', jelly='.cba', plaster='.....w'),
}


# ------------------------------------------------------------------ the letters, large

def paper(c, w, h, turn, cx=13.5, cy=13.5):
    """A sheet lying askew: how far across it and down it every pixel is from its middle, and the sheet itself."""
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    a = np.radians(turn)
    u, v = (xx - cx) * np.cos(a) + (yy - cy) * np.sin(a), (yy - cy) * np.cos(a) - (xx - cx) * np.sin(a)
    return u, v, (np.abs(u) <= w / 2) & (np.abs(v) <= h / 2)


def rims(c, m):
    """A sheet's thickness: its upper edge takes the light, its lower and its right one lose it."""
    c.shade(m & ~move(m, 0, 1), 1)
    c.shade(m & (~move(m, 0, -1) | ~move(m, -1, 0)), -1)


def envelope(c, w, h, turn, ramp='ivory', tones=(4, 3, 2, 1), cx=13.5, cy=13.5, flap=.6):
    """Its back to us: two sides, the lower fold over them, and over all the flap, two tones down, with its line of shade."""
    u, v, m = paper(c, w, h, turn, cx, cy)
    near = 1 - np.abs(u) / (w / 2)
    low, over = v - h / 2 + h * .52 * near, v + h / 2 - h * flap * near
    c.fill(m, ramp, tones[0])
    c.fill(m & (low > 0), ramp, tones[1])
    c.fill(m & (over < 1), ramp, tones[3])
    c.fill(m & (over < 0), ramp, tones[2])
    rims(c, m)
    return u, v, m


def ink(c, code, *lines):
    """Lines of writing, never a letter: each from x, y, so long, falling so many rows on its way."""
    for x, y, n, fall in lines:
        c.line(x, y, x + n, y + fall, code)


def chancellors_letter(c):
    """The Crown's wax and its ribbon; the flap's left corner has been tried by somebody, who thought better of it."""
    envelope(c, 24, 17, -8, cy=11.5)
    wax = key(red='EDBAL')
    c.map(8, 15, '''
        ....BBBD
        ...ABBD.
        ...ABBD.
        ..ABBD..
        ..ABBD..
        .ABBD...
        .ABBD...
        ABBD....
        A..D....'''.split(), wax)
    c.map(14, 15, '''
        ABBD...
        ABBD...
        .ABBD..
        .ABBD..
        .ABBD..
        ..ABBD.
        ..ABBD.
        ..A..D.'''.split(), wax)
    c.map(8, 7, '''
        ....AAA....
        ..AALBBBB..
        .AABBBBBBB.
        .ABABABABD.
        AABAAAAABDD
        ABBAAAAABDD
        ABBDDDDDBDD
        .BBBBBBBDD.
        .DBBBBBDD..
        ..DDBDDD...
        ....DD.....'''.split(), wax)
    c.map(3, 7, ['wwu', '.ww', '..k'], key(ivory='ku..w'))


def letter_wenna(c):
    """Fifty years in a tin: the paper has yellowed, the tin has rusted into a corner; the bow has kept."""
    u, v, m = envelope(c, 25, 17, 7, 'thaw', (5, 4, 4, 3))
    c.fill(m & (np.hypot(u + 12, v - 8) < 4.6), 'rust', 5)
    c.fill(m & (np.hypot(u + 12.5, v - 8.5) < 3), 'rust', 4)
    for across, along in ((u, v), (v, u)):
        c.fill(m & (across >= -1) & (across < 1), 'water', np.where(across < 0, 4, 3))
        c.fill(m & (across >= 1) & (across < 2), 'thaw', 3)
    c.map(6, 9, '''
        .VVVV.....VVVV..
        VttttV...VttttV.
        VtVVTTV.VtTVVTTV
        VtTVVTTVTTVVTTUV
        .VTTTTtTTTUTTUV.
        ..VVVVTTTUVVVV..
        ....VtTVTTV.....
        ...VtTV.VTTV....
        ..VtTV...VTTV...
        ..VTVV....VVUV..
        ...V........V...'''.split(), key(water='.VUTt'))


def letter_pell(c):
    """Folded square, and pinned through with a feather of the canary's; a miner's thumb has been at the corner."""
    u, v, m = envelope(c, 20, 19, -10, cx=12, cy=15, flap=.62)
    c.fill(m & (np.hypot(u + 8.5, v - 8) < 3.4), 'ivory', 2)
    c.fill(m & (np.hypot(u + 9, v - 8.5) < 2.2), 'ivory', 1)
    c.map(8, 1, '''
        ..............yyy.
        ...........yyyyyY.
        .........yyyyyyqY.
        ........yyyyyyqYY.
        .......yyyyyyqYYY.
        ......yyyyyyqYYYY.
        ......yyyyyqYYYY..
        .....y.yyyqYYYYY..
        .....yyyyqYYYYY...
        .....yyyqYYYY.....
        ......yqYYYYYY....
        ......qYYYY.......
        .....q............'''.split(), key(crown='..qYy'))
    for x, y in ((12, 14), (11, 15), (8, 18), (7, 19), (6, 20)):
        c.dot(x, y, C('crown', 2)); c.dot(x, y + 1, C('ivory', 1))


def letter_hale(c):
    """A soldier's fold, square to the edge, and a thumb for a seal."""
    u, v, m = paper(c, 18, 24.5, 8)
    c.fill(m, 'ivory', 4)
    c.fill(m & (v > 8), 'ivory', 3)
    c.fill(m & (v < 4), 'ivory', 1)
    c.fill(m & (v < 3), 'ivory', 2)
    c.fill(m & (v < -7), 'ivory', 3)
    c.fill(m & (np.abs(v + 7) < .5), 'ivory', 1)
    rims(c, m)
    c.map(8, 9, '''
        ...kkkkk...
        ..kssssskk.
        .ksskkkssk.
        .kskssskskk
        kskskkkskSk
        kskksskkskk
        kskskkskskk
        kskskkskskS
        kskskkskskk
        .kskkkskSk.
        .kkskSkskk.
        ..kkskkSk..
        ....kkk....'''.split(), key(soot='k.Ss'))


def letter_aske(c):
    """It has waited by the Frostgate: rime along its top, ice under it. The seal is a keyhole, for one who keeps a door."""
    u, v, m = envelope(c, 25, 17, -7, 'ice', (4, 3, 3, 2), cy=12.5)
    rime = m & (v < -5.6 + np.round(1.2 * np.sin(u * .9 + 1)))
    c.fill(m & move(rime, 0, 1), 'ice', 2)
    c.fill(rime, 'ice', 5)
    for x, y, n in ((3, 21, 4), (4, 22, 3), (7, 21, 2), (10, 20, 5), (11, 20, 6), (12, 20, 3), (16, 19, 3), (19, 19, 5), (20, 19, 4), (23, 18, 4), (24, 18, 2)):
        c.rect(x, y, x, y + n - 1, C('ice', 5)); c.dot(x, y + n - 1, C('ice', 3))
    c.map(9, 8, '''
        ...HHHH...
        .HHSSSSSs.
        .HSSddSSss
        HSSddddSss
        HSSddddSss
        HSSSddSSss
        HSSSddSsss
        .SSSddSss.
        ..sSSsss..
        ....ss....'''.split(), key(blue='dsSH'))


def letter_morvax(c):
    """The one she kept: its corners are soft, its one old line has faded, and under it the address is still black."""
    u, v, m = paper(c, 25, 18.5, 7)
    m &= np.abs(u) + np.abs(v) < 20
    c.fill(m, 'canvas', 4)
    c.fill(m & ((np.hypot(u + 12, v + 9) < 5) | (np.hypot(u - 12, v - 9) < 6)), 'canvas', 3)
    rims(c, m)
    ink(c, C('canvas', 2), (5, 12, 8, 1))
    ink(c, INK, (4, 15, 9, 1), (4, 18, 6, 1))
    for dx, dy, code in ((1, 1, C('canvas', 2)), (0, 0, C('oxblood', 2))):
        c.line(1, 7 + dy, 26, 10 + dy, code)
        c.line(19 + dx, 4, 17 + dx, 24, code)
    c.map(14, 5, '''
        ...LLEe...
        .LLEeeeee.
        LLEeooeeoo
        LEeoEEoeoo
        EeoEeeeooD
        EeoEeeeooD
        eeeoeeooDD
        .eeeoooDD.
        ...ooDD...'''.split(), key(ember='.DoeEL'))


def keepsake_recipe(c):
    """The pot is drawn on it, for whoever cannot read; the stew has signed it too."""
    u, v, m = paper(c, 24, 19, -6)
    bitten = 6.5 + 1.6 * np.sin(v * .9) + 1.2 * np.sin(v * 2.1 + 1) - v * .35
    whole = m & (u < bitten)
    c.fill(whole, 'pale', 5)
    c.fill(whole & (np.abs(np.hypot(u - 1, v - 6) - 4.2) < .7), 'pale', 3)
    c.fill(whole & (u > bitten - 5), 'pale', 4)
    c.fill(whole & (u > bitten - 3.4), 'pale', 2)
    c.fill(whole & (u > bitten - 2.4), 'rust', 1)
    c.fill(whole & (u > bitten - 1.3), 'char', 0)
    c.shade(whole & ~move(m, 0, -1), -1)
    ink(c, C('umber', 1), (4, 8, 12, -1), (14, 11, 4, 0), (4, 21, 9, -1), (5, 23, 5, -1))
    c.map(3, 10, '''
        ....uu...
        ..uu..uu.
        uuuuuuuuu
        .uTTttTu.
        .uTttttu.
        .uttttsu.
        ..utssu..
        ..uuuuu..
        .u.....u.'''.split(), key(umber='.u', hide='...stT'))


def oak_letter(c):
    """Folded small. Something with small teeth has found it first, by the smell; a leaf of the oak has come along."""
    u, v, m = paper(c, 24, 18, -9, 13.5, 13)
    for x, y, r in ((9.6, -9.4, 2.9), (12.6, -6.2, 2.6), (12.8, -1.8, 2.1)):
        m &= np.hypot(u - x, v - y) > r
    near = 1 - np.abs(u) / 12
    c.fill(m, 'canvas', 4)
    c.fill(m & (v > 9 - 9.5 * near), 'canvas', 3)
    c.fill(m & (v < 11 * near - 8), 'canvas', 1)
    c.fill(m & (v < 11 * near - 9), 'canvas', 2)
    rims(c, m)
    c.map(7, 7, '''
        ...wwww....
        .wwwWWwwww.
        wwwWWwwwwwx
        wwwwwwwwwxx
        wwwwwwwwxxx
        xwwwwwwwxxx
        xwwxwwxxwx.
        .wwx.wx.wx.
        .wwx.wx.xx.
        ..wx.xx....
        ..wx.......
        ..xx.......'''.split(), key(straw='..zxw', plaster='.....W'))
    leaf = Cel(14, 12)
    leaf.map(1, 1, '''
        ....GG..GG..
        .GG.GGG.GGg.
        .GGGGGGGGgg.
        ..GGGGgqqqqg
        GGGGqqqgggg.
        GGqqgggggg..
        gqggg.ggg...
        q.gg..gg....
        '''.split(), key(moss='..gGq'))
    leaf.outline(INK)
    c.put(leaf, 13, 16)


def watchword(c):
    """Torn off the roster; the day's word has two lines under it, for Hale says nothing a third time."""
    u, v, m = paper(c, 23, 23, 5)
    up = np.interp(u, (-12, -9, -7, -3, -1, 1, 3, 6, 8, 12), (-8, -10.5, -9.5, -11, -10, -6.5, -9.5, -11, -9.5, -10.5))
    down = np.interp(u, (-12, -10, -8, -5, -3, 1, 3, 6, 9, 12), (10.5, 11.5, 9, 10.5, 8.5, 9.5, 8, 10, 8.5, 9.5))
    left = np.interp(v, (-12, -7, -4, 0, 2, 6, 12), (-10.5, -11.5, -10, -11, -10, -11.5, -11))
    right = np.interp(v, (-12, -8, -6, -2, 1, 4, 7, 12), (10, 11.5, 9.5, 11, 9.5, 11, 9.5, 10.5))
    m &= (v > up) & (v < down) & (u > left) & (u < right)
    c.fill(m, 'moult', 5)
    c.fill(m & (np.abs(u + 5) < .5), 'moult', 3)
    rims(c, m)
    ink(c, C('moult', 3), (4, 6, 2, 0), (10, 7, 3, 0), (18, 7, 4, 0), (4, 9, 2, 0), (10, 10, 9, 1))
    c.map(4, 13, ['kkkkkkkkkk........', 'kkkkkkkkkkkkkkkkkk', '.........kkkkkkkkk'], key(tar='.k'))
    ink(c, C('red', 1), (4, 18, 17, 1), (4, 21, 12, 1))


LARGE = {n: globals()[n] for n in SMALL}  # each its own function, by its name
