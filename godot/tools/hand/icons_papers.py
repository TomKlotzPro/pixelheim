"""The letters, small and large, and the small marks: stats, screens, ailments, the kings' hoard (icons.py packs them)."""
from things_shapes import *
from icons_shields import by_hand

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
        .....tttt.....
        .....tTTTt....
        WW...44332....
        WWww.44332....
        .WWwwww332....
        uWWwwwwu32....
        .uwwwwwu332...
        ..uwwwwu4332..
        .....uuu433332
        .....444433333
        .....443333332
        .....433333332
        .....sssssssss
        .....SSSS.....''', moss='01234', plaster='...uwW', chestnut='.Ss', tan='..Tt'),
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
        ....222222....
        ..5420000233..
        ..5440000332..
        ..4444003322..
        .444454333222.
        54444543333222
        54444543333222
        .444454333222.
        .344454333221.
        ..3444433221..
        ..gggggggGGG..
        .344334332222.
        34433443322211''', iron='012345', crown='..dGg'),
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
        44gg444rr34432
        4gggg44rr34432
        44gg4444434432
        444444rr434432
        444rr444434432
        44r444bb434432
        44r44bbbb34432
        444rr4bb434432
        34444444434432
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
        .44433333322..
        4444333322.gg.
        444333322.gGgg
        .4333222.gGGGg
        ..332t2..gGGGd
        ....tt...tGGd.
        ....ttt.tt....
        .....Tttt.....
        .....Ttt......
        .....Ttt......
        ....TTttu.....''', moss='01234', crown='..dGg', umber='.utT'),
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
        ......gGgG....
        ......GgGG....
        .......GGgG...
        .........GgG..
        ..........GgG.
        ...........GgG
        ............GG''', crown='.dGg', blue='.cbBW'),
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
