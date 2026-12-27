"""Who they are: every head typed pixel by pixel in three facings, their clothes, what they carry and a gesture of their own.
The letters are KEY's in folk.py; H h j J the hair, A a b B what they wear, C c d D skirt, trousers or apron, X x z Z one thing more.
`rest`: where their hands are when they hold something; `held`: (the thing, whose hand, over it or not); `task`: four frames."""
from kit import C


def R(text):
    rows = text.split()
    w = max(map(len, rows))
    return [r.ljust(w, '.') for r in rows]


def tipped(rows, n, by):
    """A pile that leans: its first `n` rows a pixel to one side."""
    return [(r[1:] + '.' if by < 0 else '.' + r[:-1]) if i < n else r for i, r in enumerate(rows)]


WHO = {}

# ---------------------------------------------------------------- Pixelheim's own
STICK = (R('.tu .Tu ..u ..u ..u ..u ..u ..u ..u ..U ..U ..U ..U'), (2, 6))
LETTER = R('WWWWWWWW WvWWWWvw WWvRRvWw WWWrrWWw wwwwwwwv')
WHO['maren'] = dict(
    build='bent_robe', skin='pale', H=('lilac', 4), A=('lilac', 3), X=('lilac', 4), drop=3, props={'stick': STICK, 'letter': (LETTER, (0, 3))},
    head=(
        (-1, R('''Tt.............
                  TTu............
                  .Ttu.WWHHhh....
                  .TtuWHHHHHhhj..
                  ..tWWHHhHHHhhj.
                  ..WWHHfffHHhhjj
                  ..WHHfffffsHhjj
                  ..WHfefffefshjj
                  ..WHyeyfyeyshjj
                  ..WHfyfffyfsjjj
                  ..WhpfffffpsjJ.
                  ..WhhffmmfsshJ.
                  ..WHhsffffsjhj.
                  ..WHj......hhj.
                  ..hHj.......hj.
                  ...j...........''')),
        (0, R('''..Tt...........
                 ..TTu..........
                 ...TtuWHHHhh...
                 ..WWTtuHHHHhh..
                 .WHHHtHHHHhhhh.
                 WWHHHHHHHHhfff.
                 WHHHHHHHhhffff.
                 WHHhHHHHhfffeff
                 WHHhHHhHjyffeyf
                 WHhhHHhhjffyyff
                 WHhHHHhhjfpfff.
                 WHhHHhhhjjffmm.
                 .HhHhhhj.sfffs.
                 .HhHhhjj.......
                 .Hhhhj.........
                 ..hhj..........''')),
        (0, R('''............tT.
                 ...........uTT.
                 ....WWHHhhutT..
                 ..WWHHHHhhhut..
                 .WWHHHHHHhhhj..
                 WWHHHhHHHhhhjj.
                 WHHHHhHHHHhhjj.
                 WHHhHHHhHHhhhj.
                 WHHhHHHhHHjhhj.
                 WHhhHHHhHHjhhj.
                 WHhHHhHHhhjhhj.
                 WHhHHhHHhjhhjj.
                 .HhHHhHHhjhhj..
                 .HhhHhHhhjhjj..
                 ..hhHhHhjjhj...
                 ...jj.hj.j.....'''))),
    over={0: (-3, 0, R('XXxxzz .Xxxz. ..Xz.. ..zz..')), 1: (-3, 0, R('XXxxxz .XXxxz ...Xxz'))},
    rest={0: {'l': [(18, 30), (15, 32)], 'r': [(28, 30), (30, 32), (31, 31)]}, 1: {'l': [(25, 30), (33, 31)], 'r': [(22, 30), (23, 34)]}, 2: {'r': [(28, 30), (31, 32)]}},
    held={0: [('stick', 'l', 0), ('letter', 'r', 0)], 1: [('stick', 'l', 0)], 2: [('stick', 'r', 0)]}, gives='letter', lean=0,
    task=[{}, {'down': 1}, {'down': 1, 'head': (0, 1), 'face': 'shut'}, {'down': 1}])

WHO['sela'] = dict(
    build='woman', skin='fair', H=('hair', 3), A=('water', 3), C=('water', 3), sleeve='Wwv',
    props={'ladle': (R('.4554. 5yOO43 .43332 ..4... ..3... ..3... ..3...'), (2, 6)), 'ladle_s': (R('...4554 ..5yOO4 ...4332 ..3.... .3..... 3......'), (0, 5)),
           'mug': (R('wWWv ttuU TtuU ttuU'), (-1, 3)), 'cloth': (R('WWw Wwv wv.'), (1, 0)), 'bowl': (R('.WwW. tOyOu .tuU.'), (1, 2))},
    head=(R('''....HHhj.....
               ...HHhhjj....
               ...Hhhjjj....
               ....hjjjhh...
               ..HHHhhhhhj..
               .HHHhhhhhhhj.
               HHHhffhhhhhjj
               HHhffffffhhjj
               Hhfefffefshjj
               Hhfefffefshjj
               Hhpfffffpsjjj
               .hjffmmffsjj.
               ...sfffffs...'''),
          R('''....HHhj.....
               ...HHhhjj....
               ...Hhhjjj....
               ....hjjhhh...
               ..HHHhhhhhh..
               .HHHhhhhhhhh.
               HHhhhhhhhhff.
               HHhhhhhhffff.
               Hhhjhhjfffef.
               Hhhjhjsfffeff
               hhjjhjffpfff.
               .jj.jjfffmm..
               ......sffff..'''),
          R('''....HHhj.....
               ...HHhhjj....
               ...Hhhjjj....
               ...hhjjj.....
               ..HHHhhhhhj..
               .HHHhhhhhhhj.
               HHHhhhhhhhhjj
               HHhhhhhhhhhjj
               Hhhhjhhhjhhjj
               Hhhjhhhhhjhjj
               hhjhhhhhhhjjj
               .hjjhhhhjjjj.
               ...jssssjj...''')),
    faces={'glad': [(2, 8, R('fefffef efefefe .fmffm.'))]},
    over={0: (-4, 0, R('.WWffWw. WWxxxxwv .XxxxxZ. .XxxxxZ. .WWWWWw.')), 1: (-4, 0, R('.WWWwf. WWwwxxx .Wwxxx. .xxxxz. .WWWWw.')), 2: (-4, 0, R('.WWffWw. WWWWWwwv .XxxxxZ. .XxxxxZ. .WWWwWw.'))},
    low={0: (-4, 5, R('.WWWWWw. .WWWWww. .WWOWww. WWWWWwwv vwwwwwvv')), 1: (-1, 5, R('.WWWW. .WWWww .WWWww .WWWww .vwwvv'))},
    rest={0: {'r': [(28, 29), (31, 30), (32, 27)], 'l': [(18, 29), (17, 31), (19, 32)]}, 1: {'r': [(21, 29), (26, 32), (30, 31)]}, 2: {'l': [(18, 29), (15, 30), (14, 27)]}},
    held={0: [('ladle', 'r', 0)], 1: [('ladle_s', 'r', 0)], 2: [('ladle', 'l', 0)]}, gives='bowl',
    task=[dict(l=[(18, 29), (18, 31), (21, 32)], r=[(28, 29), (29, 31), at], front='r', things=[('mug', 'l', 1), ('cloth', 'r', 1)], face=face)
          for at, face in (((26, 30), 'glad'), ((27, 31), 'glad'), ((26, 32), None), ((25, 31), None))])

WHO['mayor'] = dict(
    build='man', skin='fair', H=('timber', 3), A=('stone', 5), C=('soot', 3), X=('water', 4), sleeve='543', line='1',
    props={'ledger': (R('WwwwwwwwWv Vrrrrrrrrq yrrrYyrrqo yqqqyoqqQo'), (5, -3)), 'ledger_s': (R('WWWv rrrq Yrrq qqqQ'), (0, 3))},
    head=((0, R('''.......XXxx......
                   .....XXxxxxzz.WW.
                   ....XxxxzzzxWWw..
                   .....5544z4WWwz..
                   ...5544433322xz..
                   ..554444333221.z.
                   .5544443333222...
                   55554444433332222
                   .211111111111110.
                   ...ffhhffhhffs...
                   ..FffefffefssfS..
                   ..sffefffefsssS..
                   ....pffFffpss....
                   ....hhhhhhhhj....
                   ...h.sfmmfs.j....
                   ......shhjs......
                   .......hj........''')),
          (-1, R('''....XXxx.........
                    ..XXxxxxxz.......
                    .WWXxxzzzxz......
                    ..WWwz5444433....
                    ..zwW54444333....
                    .xz.5544433322...
                    ...55444433322...
                    .55554444433332222
                    ..0111111111112..
                    ....hhhhffffhh...
                    ....hhfFfsffef...
                    .....hsffsffefff.
                    ......sffffpfFf..
                    .......sfhhhhhhh.
                    ........sffmm..h.
                    .........sshhj...
                    ..........hj.....''')),
          (0, R('''......xxXX.......
                   .WW.zzxxxxXX.....
                   ..WWxzzzxxxxX....
                   ..zwWW45544......
                   ..zx5544433322...
                   .z.554444333221..
                   ...5444433332221.
                   55554444433332222
                   .011111111111110.
                   ....shhhhhhjsf...
                   ...FshhhhhhjsfS..
                   ....sjhhhhhjsS...
                   .....jhhhhjj.....
                   ......sffss......
                   ......ssss.......
                   .................
                   .................'''))),
    drop=1, over={0: (-4, 0, R('.WWWWWv. .4Yyoo3.')), 1: (-4, 0, R('.WWWWv. ')), 2: (-4, 0, R('.WWWWWv.'))},
    rest={0: {'l': [(17, 29), (17, 32), (19, 33)], 'r': [(29, 29), (29, 32), (27, 33)]}, 1: {'r': [(21, 29), (22, 32), (25, 32)]}},
    held={0: [('ledger', 'c', 0)], 1: [('ledger_s', 'r', 0)]}, give='l',
    faces={'read': [(4, 9, R('fffffff. fhhffhhf fefffef. pffFffp.'))]},
    task=[{'face': 'read'}, {'face': 'read', 'head': (0, 1)}, {'r': [(29, 29), (32, 30), (33, 26)]}, {'r': [(29, 29), (32, 30), (33, 25)]}])

WHO['smith'] = dict(
    build='stout', skin='fair', H=('tile', 2), A=('soot', 3), C=('soot', 2), X=('timber', 3), bare=.55, drop=4,
    props={'hammer': (R('...wW... ..WYyww. 4443333w 43333321 33222221 32222211 ...tu... ...tu... ...tu... ...tu... ...tu... ...tU...'), (3, 9)),
           'back': (R('...wW.......... ..WYyww........ 4443333w....... 43333321....... 33222221....... 32222211u...... .........tu.... ..........tu... ...........tu..'), (12, 8)),
           'bare': (R('44433332 43333321 33222221 32222211 ...tu... ...tu... ...tu... ...tu... ...tu... ...tU...'), (3, 7))},
    head=((1, R('''......RRRr.....
                   ....RRRrrrrr...
                   ...RRrrrrqqrr..
                   ....45Rrq33.q..
                   ...5544443322..
                   ..554444333221.
                   ..555444433322.
                   ..111111111111.
                   ..54hffffhh32..
                   ..54fefffefs2..
                   ..54fefffefs2..
                   ..43pfffffps1..
                   ..33ffmmmffs1..
                   ...3sffffss2hj.
                   ............hhj
                   ...........Hhj.
                   ............hhj
                   ............rr.''')),
          (0, R('''..RRrr.........
                   .RRrrrrrr......
                   RRrrqqrrrr.....
                   Rrq.45RRrr.....
                   rq.5544333.....
                   ..554444333....
                   ..5554444333...
                   ..1111111111...
                   ..55443hhfff...
                   ..5544332feff..
                   ..5444332fefff.
                   ..4443322fpff..
                   ..hj33221ffmm..
                   ..hhj322sffff..
                   .Hhj...........
                   .Hhhj..........
                   ..hj...........
                   ..rq...........''')),
          (0, R('''.....rRRR......
                   ...rrrrrRRR....
                   ..rrqqrrrrRR...
                   ..q.55Rrr3.....
                   ...5544443322..
                   ..554444333221.
                   ..555444433322.
                   ..111111111111.
                   ..554444333221.
                   ..554444333221.
                   ..544443333221.
                   ..444433333221.
                   ...4433332211..
                   ...hj33332221..
                   ..Hhj..........
                   ..Hhhj.........
                   ..Hhj..........
                   ..rqq..........'''))),
    over={0: (-6, 0, R('...XxffXx... ...XxXxxz... ...Xxxxzz... ...Xxxxzz... ...XxxxzZ... .uuuuyuuuuU.')), 1: (-5, 0, R('....Xxz... ....Xxxxz. .....xxxxz .....xxxxz .....xxxxz .uuuuuuuU.')),
          2: (-6, 0, R('....x..x.... ...x....x... ..x......x.. ............ ............ .xxxxxxxxxX.'))},
    low={0: (-5, 6, R('.XxxxxxxzZ. .Xxxxxxzz.. .xxxxxxzz..')), 1: (0, 6, R('xxxzZ .xxzZ .xzz.'))},
    rest={0: {'l': [(16, 30), (12, 32), (12, 30)]}, 1: {'l': [(23, 29), (22, 31)]}, 2: {'r': [(30, 30), (33, 32), (34, 30)]}},
    held={0: [('hammer', 'l', 0)], 1: [('back', 'l', 0)], 2: [('hammer', 'r', 0)]},
    task=[{}, {'down': 1, 'l': [(16, 31), (12, 34), (12, 32)]},
          {'l': [(16, 29), (12, 29), (12, 26)], 'things': [('bare', 'l', 0)], 'more': [(9, 13, R('.wWw. WWyYW .ww..'))]},
          {'l': [(16, 29), (12, 30), (12, 28)], 'things': [('bare', 'l', 0)], 'more': [(9, 11, R('..WWw .WYyW ..ww.'))]}])

WHO['odo'] = dict(
    build='stout', skin='fair', H=('stone', 4), A=('khaki', 3), C=('soot', 3), X=('soot', 3),
    props={'shoe': (R('.YYy. Yy.yo Y...o y...o oo.oo'), (2, 4)), 'hung': (R('.YYy. Yy.yo Y...o y...o oo.oo'), (2, 0))},
    head=(R('''....4444433....
               ..44444444333..
               .4444fffff4333.
               .444fffffffs33.
               444ffffffffs332
               .43ff22f22fs32.
               .fffefffefssfs.
               .Fffefffefssfs.
               ..fpfffffpsss..
               ..SWWWWWWyWWS..
               ..fWWWWWWWWvs..
               ...sffffffss...'''),
          R('''....44444......
               ..44444444ff...
               .444444444fff..
               4444444444ffff.
               444444444fffff.
               .4334443sf22ff.
               .333433ssfffeff
               .3333fFsffffeff
               ..33sfssfffpff.
               ...sssffffWWWWS
               ....ssffffWyWW.
               .....ssfffffs..'''),
          R('''....4444433....
               ..44444444333..
               .444444444433..
               .4444444444333.
               444444444443332
               .44444434443332
               .f4443444434f..
               .f4344444343fs.
               ..33434343333..
               ...333333333...
               ...ssssssssss..
               ....ssssssss...''')),
    over={0: (-6, 0, R('....WXXXw... ..R.xXXx.Y.. ..y..Xx..R.. ...L.xx.G... ....YRLy.... ............')), 1: (-5, 0, R('......XXx. .....R.xx. ....y..Xx. .....LRYx. .......... ..........'))},
    rest={0: {'l': [(16, 30), (13, 32), (12, 30)]}, 1: {'r': [(21, 29), (24, 32), (28, 32)]}}, held={0: [('shoe', 'l', 1)], 1: [('hung', 'r', 0)]},
    task=[dict(l=[(16, 30), (14, 32), (17, 33)], r=[(30, 30), (31, 32), (28, 33)], things=[], more=[at] if at else [])
          for at in (None, (21, 29, R('Yy yo')), (23, 26, R('Yy yo')), (27, 30, R('Yy yo')))])

WHO['alchemist'] = dict(
    build='robe', skin='fair', H=('lilac', 1), A=('water', 3), X=('water', 3),
    props={'flask': (R('..W.. ..L.. ..L.. .WEEL WEEEE EPEER .EER.'), (1, 7))},
    head=((0, R('''....xxx..........
                   ...xXXxxx........
                   ..xX.Xxxxz.......
                   ..x.XXxxxzz......
                   .....Xxxxzzz.....
                   ....XXxxxxzz.....
                   ....UU4445UUU....
                   ..XXXx4U4xxzzz...
                   XXXxxxxxxxxxzzzOq
                   .ZZzzzzzzzzzZZZq.
                   ..HhfffffffshhJ..
                   .HhhjjffffPEhhjj.
                   .HjhfefffefshjhJ.
                   HhhhfefffefshhjJ.
                   .hjhpfffffpshjj..
                   ..jhfffmmmfsjJ...
                   ....sffffffs.....''')),
          (0, R('''..xxx............
                   .xXXxx...........
                   xX.XXxxz.........
                   x..XXxxxz........
                   ....Xxxxzz.......
                   ....XXxxxz.......
                   ....UUUU45UU.....
                   ..XXXxxx4Uxzz....
                   XXXxxxxxxxxxzzzOq
                   .ZZzzzzzzzzzZZZq.
                   ..Hhhhhjhjfff....
                   .HhhhjhhhjPEff...
                   HhhjhhjhjsffefF..
                   .hhhhjhhjsffefff.
                   HhjhhjhjjffpfWW..
                   ..jj.jjj.ffffff..
                   ..........ffff...''')),
          (0, R('''..........xxx....
                   ........XXxxxz...
                   .......Xxxxz.xz..
                   ......XXxxxzz.z..
                   .....XXxxxzz.....
                   .....Xxxxxxzz....
                   ....UUUUUUUUU....
                   ...XXxxxxxxzzz...
                   qOXXxxxxxxxxxzzzz
                   .qZzzzzzzzzzZZZ..
                   ..HhhhjhhhjhhJ...
                   .HhhjhhhjhhhjjJ..
                   HhhhhjhhhhjhhjJ..
                   .HhjhhhjhhhjhjjJ.
                   HhjhhjhhhjhhjjJ..
                   ..jh.jhhj.jjJ....
                   .......jj........'''))),
    over={0: (-3, 0, R('Ffffs. .fffs. ..fs..')), 1: (0, 0, R('fff .ff'))},
    rest={0: {'r': [(28, 29), (31, 32), (32, 30)]}, 1: {'r': [(21, 29), (27, 33), (32, 33)]}}, held={0: [('flask', 'r', 0)], 1: [('flask', 'r', 0)]}, gives='flask',
    faces={'sniff': [(4, 12, R('fffffffs feefeefs'))], 'cough': [(4, 11, R('jjffffPE ejfffjes')), (6, 15, R('mmmm'))]},
    task=[{}, {'r': [(28, 29), (30, 31), (29, 29)], 'head': (1, 0), 'face': 'sniff', 'front': 'r', 'air': [(31, 17, R('.E EP .E'))]},
          {'r': [(28, 29), (30, 31), (29, 29)], 'head': (1, 0), 'face': 'sniff', 'front': 'r', 'air': [(31, 15, R('.P. PEP .EP ..E .E.'))]},
          {'r': [(28, 29), (32, 31), (33, 30)], 'head': (-1, 0), 'face': 'cough', 'air': [(33, 13, R('.PP. PEPP .EPE ..E.'))]}])

WHO['bram'] = dict(
    build='stout', skin='brown', H=('jet', 3), A=('blue', 3), C=('timber', 3),
    props={'cheese': (R('..YYYYYYYy. .YYoYYYYyyo YYYYYYoYyyo YyoyyyyyyoO ooooooooooO'), (5, -2)), 'cheese_s': (R('.YYYYy YYoYyo YyyyoO oooooO'), (1, 3)), 'bit': (R('YYo yoO'), (0, 1))},
    head=(R('''....HHHhh....
               ..HHHHhhhhj..
               .HHHhhhhhhhj.
               .HHhhhhhhhhjJ
               HHhhhhhhhhhjJ
               Hhhfhhffhhfjj
               hhfffffffffsj
               hjfSSfffSSsjJ
               hjfefffefsshj
               .jfefffefssj.
               .hppfffffphj.
               .hhffmmmfhhj.
               ..hhhhhhhhj..
               ...jhhhhjj...'''),
          R('''....HHHhh....
               ..HHHHhhhhh..
               .HHHhhhhhhhh.
               HHhhhhhhhhhh.
               HHhhhhhhhhhhj
               Hhhhhhhhhfff.
               Hhhhhhhjffff.
               hhhhhjhjffSS.
               hhhhjFfjffef.
               .hhhjsfhffeff
               ..jhhjhhfppff
               ...jjhhhhfmm.
               .....hhhhhhh.
               ......jhhhj..'''),
          R('''....HHHhh....
               ..HHHHhhhhj..
               .HHHhhhhhhhj.
               .HHhhhhhhhhjJ
               HHhhhhhhhhhjJ
               Hhhhhhhhhhhjj
               Hhhhhhhhhhhjj
               Hhhhjhhhjhhjj
               hhhhjhhhjhjjj
               .hhjhhhjhhjj.
               .fjjhhhjjjjs.
               ..ssjjjjjss..
               ...fssssss...
               ...ssssss....''')),
    over={0: (-6, 0, R('....fffss... ....Affsb... .....As..... ............ ............ .uuuuuuuuuU.'))},
    rest={0: {'l': [(16, 30), (15, 33), (18, 35)], 'r': [(30, 30), (31, 33), (28, 35)]}, 1: {'r': [(21, 29), (23, 33), (27, 34)]}},
    held={0: [('cheese', 'c', 0)], 1: [('cheese_s', 'r', 0)]}, give='r', gives='bit',
    faces={'munch': [(3, 7, R('fffffff fffffff eefffee fffffff .hmmmh.'))], 'munch2': [(3, 7, R('fffffff fffffff eefffee fffffff hhhhhhh'))]},
    task=[{}, {'r': [(30, 30), (32, 32), (28, 28)], 'things': [('cheese', 'c', 0), ('bit', 'r', 1)], 'face': 'munch'}, {'face': 'munch2'}, {'face': 'munch2', 'down': 1}])

WHO['ana'] = dict(
    build='woman', skin='fair', H=('thatch', 5), A=('leaf', 4), C=('leaf', 4), props={'toast': (R('.TTt. TYYYt TYYYt TYYYt tttuu'), (1, 5)), 'collar': (R('rr.rr q...q .qqq. ..Y..'), (2, 0))},
    head=((-1, R('''......HHHhh....
                    .HH.HHHhhhhj...
                    HHhnHHhhhhhhj..
                    hhjGgHhhhhhhjj.
                    hj.nHhhffffhjj.
                    .j.GhhffffffhjJ
                    ..gnhfefffefsj.
                    ...nhfefffefsj.
                    ....hpfffffps..
                    .....fffmmffs..
                    ......sffffs...''')),
          (-1, R('''.....HHHhhh....
                    .HHHHHHhhhhh...
                    HHHhnHhhhhhhh..
                    HHhjGghhhhhff..
                    Hhj.nhhhhffff..
                    hhj.GjhjffffeF.
                    hj..gnhjsfffeff
                    .j...njssffpff.
                    .......ssfffmm.
                    ........sfffff.''')),
          (1, R('''....HHHhh......
                   ...HHhhhhj.HH..
                   ..HHhhhhhhnHHhj
                   .HHhhhhhhgGhhhj
                   .HhhhhhhjnjjhhJ
                   HHhhhhhjjG..hj.
                   .Hhhhhhjj.g.j..
                   .Hhhhhjjj.n....
                   ..hhhhjj.......
                   ..ssssssS......
                   ...sssss.......'''))),
    over={0: (-4, 0, R('.nGffGn. ..GffG.. ...nn...')), 1: (0, 0, R('Gff .GG'))},
    rest={0: {'r': [(28, 29), (31, 31), (30, 28)], 'l': [(18, 29), (18, 33)]}, 1: {'r': [(21, 29), (26, 32), (30, 30)]}}, held={0: [('toast', 'r', 0), ('collar', 'l', 0)], 1: [('toast', 'r', 0)], 2: [('collar', 'r', 0)]}, give='l',
    faces={'bite': [(9, 9, R('WW'))], 'chew': [(5, 8, R('ffffppP')), (5, 9, R('ffffmf'))], 'chew2': [(5, 8, R('ppffffp')), (5, 9, R('fmffff'))]},
    task=[{'r': [(28, 29), (31, 31), (29, 27)], 'face': 'bite'}, {'face': 'chew'}, {'face': 'chew2'}, {'face': 'chew'}])

WHO['child'] = dict(
    grin=[(5, 9, R('pffmmffps .sfWWfss'))],
    build='child', skin='fair', H=('hair', 2), A=('blue', 3), C=('timber', 3), props={'sword': (R('.t .T .T .t .t tuu .u'), (1, 6)), 'sword_s': (R('.u....... tuTTTTTtt .u.......'), (0, 1))},
    head=((0, R('''.....55444333....
                   .....55443333....
                   .....54443233....
                   44333454443332...
                   .2222554443332...
                   ....55444433332..
                   .....HhhHhhjj....
                   ....fhfefffefsf..
                   ....ffFefffefss..
                   .....pffffffps...
                   ......sfmmfss....''')),
          (0, R('''.....55444333....
                   .....55443333....
                   .....54443233....
                   44333454443332...
                   .2222554443332...
                   ....55444433332..
                   .....HhhHhhfff...
                   .....hhjhfsffef..
                   .....hjjFfsffefff
                   ......jjssffpWW..
                   ........sffffff..''')),
          (0, R('''....55444333.....
                   ....55443333.....
                   ....54443333.....
                   ...55444433344333
                   ...5544443332222.
                   ..55444433332....
                   ...HhhHhhhjj.....
                   ..fhhhhhjhjjf....
                   ..shhjhhhhjjs....
                   ...jhhjhjjjj.....
                   ....ssssss.......'''))),
    rest={0: {'l': [(18, 32), (16, 34), (15, 32)]}, 1: {'r': [(21, 32), (25, 35), (28, 34)]}, 2: {'r': [(27, 32), (30, 34), (31, 32)]}},
    held={0: [('sword', 'l', 0)], 1: [('sword_s', 'r', 0)], 2: [('sword', 'r', 0)]},
    task=[{}, {'l': [(18, 32), (15, 30), (15, 27)], 'down': 0}, {'l': [(18, 33), (16, 35), (20, 34)], 'down': 1, 'front': 'l', 'things': [], 'more': [(22, 34, R('...... ttTTTT ......'))]}, {'l': [(18, 32), (15, 30), (15, 28)]}])

WHO['child_alt'] = dict(
    build='girl', skin='fair', H=('thatch', 5), A=('petal', 3), C=('petal', 3), X=('petal', 1),
    head=(R('''.....HHHhh.....
               ...HHHhhhhhj...
               .x.HHhhhhhhj.x.
               xXxHhhhhhhhjxXx
               HHhHhfhffhhjHhj
               HhjhfefffefjHhj
               Hhjhfefffefshhj
               hhj.pfffffps.hj
               .j...ffmmfs..j.
               .....sffffs....'''),
          R('''.....HHHhh....
               ...HHHhhhhh...
               ..HHHxhhhhhh..
               .xHhxXxhhhhh..
               .HHhHhjhhhff..
               HHhHhhjhffffF.
               Hhj.Hhjjfffeff
               hj..Hhj.sffeff
               j...hj..sffpf.
               ....j...sfffm.
               .........sfff.'''),
          R('''.....HHHhh.....
               ...HHHhhhhhj...
               .x.HHhjhhhhj.x.
               xXxHhhjhhhhjxXx
               HHhHhhjhhhhjHhj
               HhjhhhjhhhjjHhj
               Hhjhhhjhhhjjhhj
               hhj.hhjhhjj.hj.
               .j...ssssss..j.
               .....sssss.....''')),
    over={0: (-4, 0, R('.WWwWWw.')), 1: (-3, 0, R('.WWWw.'))},
    rest={0: {'l': [(18, 32), (17, 34), (20, 35)], 'r': [(27, 32), (30, 33), (31, 30)]}}, give='l',
    faces={'one': [(4, 5, R('fffffff eefffef'))], 'glad': [(4, 5, R('fefffef efefefe'))]},
    task=[{'l': [(18, 32), (18, 34), (21, 34)], 'r': [(27, 32), (28, 34), (24, 34)], 'front': 'l'}, {'l': [(18, 32), (17, 34), (17, 32)], 'r': [(27, 32), (28, 34), (28, 32)], 'face': 'glad'},
          {'l': [(18, 32), (18, 34), (21, 34)], 'r': [(27, 32), (28, 34), (24, 34)], 'front': 'l'}, {'l': [(18, 32), (16, 32), (15, 29)], 'r': [(27, 32), (29, 32), (30, 29)], 'face': 'glad'}])

WHO['tomas'] = dict(
    build='bent', skin='fair', H=('lilac', 4), A=('timber', 3), C=('timber', 2), drop=1, props={'cane': (R('ttu .u. .u. .u. .u. .U.'), (1, -5))},
    head=(R('''.....WWHHhh......
               ....WWHHHhhj.....
               ....WHHHHhhj.....
               ....HffffffsH....
               W..fffffffffsf..W
               WWWWWWHffWWWWWHhh
               .HWWWHhffHWWWHhh.
               ..ffFefffefssfs..
               ...sfefffefsss...
               ....pfsppfps.....
               ....sffpfffss....
               .....sfmmmss.....
               ......sffss......'''),
          R('''.....WWHHhh.....
               ...WWHHHHhhh....
               ..WWHHHHHhhff...
               ..WHHHHHHhfff...
               ..WHHHHHhfffff.W
               ..HHhHHhjfWWWWWh
               ..hHhHhFfsfWWHh.
               ...hhhhfSffFef..
               ....hhjsfffffeRp
               .....sssffffpfp.
               ......sssfffff..
               ........ssfmm...
               .........sfff...'''),
          R('''.....WWHHhh......
               ....WWHHHhhj.....
               ....WHHHHhhj.....
               ...WHHHHHHhhj....
               W..HHHhHHHhhj...W
               .WfHHhHHHhHhjfHh.
               ..fHHHHhHHhhjf...
               ...hHhHHHhhjj....
               ....hhHhhhjj.....
               ....ssssssss.....
               .....ssssss......''')),
    over={0: (-4, 0, R('..xTTx.. ...uu... .....gn. .....nN. .uuuuuuU'))},
    rest={0: {'l': [(18, 30), (17, 33), (22, 33)], 'r': [(28, 30), (28, 33), (24, 33)]}, 1: {'r': [(22, 30), (26, 33), (30, 32)]}},
    held={0: [('cane', 'c', 0)], 1: [('cane', 'r', 0)]},
    faces={'doze': [(4, 7, R('fffffff eefffee'))], 'snore': [(4, 7, R('fffffff eefffee')), (7, 11, R('mmm')), (7, 12, R('mm'))]},
    task=[{'face': 'doze', 'down': 1, 'head': (0, 1)}, {'face': 'doze', 'down': 1}, {'face': 'snore', 'air': [(34, 14, R('WWW ..W .W. WWW'))]}, {'face': 'snore', 'air': [(34, 11, R('WWWW ...W ..W. .W.. WWWW'))]}])

WHO['mira'] = dict(
    build='woman', skin='fair', H=('soot', 3), A=('lilac', 1), C=('lilac', 1), X=('thatch', 4), props={'glove': (R('.W. lL. IlL iIl .i.'), (1, 3))},
    head=(R('''......HHhj..Rr.
               .....HhhhjjTu..
               .....HhhjjTt...
               ......hjjt.....
               ....HHhhhhj....
               ..HHhhhhhhhj...
               .HHhhhhffhhhj..
               .HhhhfffffhhjJ.
               .Hhjfffffffhjj.
               .Hhfefffefshjj.
               .RRfefffefsjjj.
               .rRlffffffpsjj.
               ..yjffmmffsjjJ.
               ..hj.ffffssjhj.
               ..hj.......hj..
               ...j.......j...'''),
          R('''..R...HHhj.....
               ..rTuHhhhjj....
               ...tTuhhhjj....
               ....tuhjjj.....
               ....HHhhhhh....
               ..HHhhhhhhhh...
               .HHhhhhhhhhhh..
               .HhhhhhhhhhfF..
               HHhhhhhhhhfff..
               Hhhhhhjhhjffef.
               HhhhhhjRRsffeff
               HhhjhhjrRsllff.
               hhhjhhj.y.ffmm.
               hhjjhj...sfff..
               .hjhhj.........
               ..j.jj.........'''),
          R('''.rR..HHhj......
               ..uTHhhhjj.....
               ...tTuhhjj.....
               .....hjjtu.....
               ....HHhhhhj....
               ..HHhhhhhhhj...
               .HHhhhhhhhhhj..
               .HhhhhjhhhhhjJ.
               HHhhhjhhhhhhjj.
               HhhjhhhhjhhhjJ.
               HhhjhhhjhhhjjJ.
               hhjhhhjhhhjhjJ.
               hhjhhjhhhjhhjJ.
               .hjhhjhhjhhjj..
               ..jhj.hj.hjj...
               ...j..j...j....''')),
    over={0: (-4, 0, R('XXXxxxzz .XxXxxz. ..yXzz..')), 1: (-4, 0, R('.XXxxxz. ..xXxxz.')), 2: (-4, 0, R('XXXxxxzz .XxXxxz.'))},
    rest={0: {'r': [(28, 29), (31, 31), (31, 28)]}, 1: {'r': [(21, 29), (26, 32), (31, 30)]}}, held={0: [('glove', 'r', 1)], 1: [('glove', 'r', 1)]}, give='l',
    task=[{'r': [(28, 29), (30, 31), (28, 29)], 'more': [(26, 27, R('YY'))]}, {'r': [(28, 29), (31, 30), (32, 27)], 'more': [(25, 27, R('YYYY... ....YYY'))]},
          {'r': [(28, 29), (32, 28), (33, 23)], 'more': [(25, 23, R('.......Y ......Y. .....Y.. ...YY... YYY.....'))]},
          {'r': [(28, 29), (31, 30), (32, 27)], 'more': [(25, 27, R('YYYY... ....YYY'))]}])

PARCEL = R('..WW.WW.. .W..W..W. ..WWWWW.. TTTTWtttt TTttWtttu WWWWWWWWv ttttWttuu uuuuvuuuU')
WHO['serra'] = dict(
    build='woman', skin='brown', H=('tile', 2), A=('water', 3), C=('water', 3), drop=4, props={'parcel': (PARCEL, (4, 0)), 'ahead': (PARCEL, (3, 7))},
    head=(R('''....HHHhhh....
               ..HHHhhhhhhj..
               .HHhhhhhhhhhj.
               HHhhhhhffhhhj.
               HHhhhffffffhjj
               HhhhfffffffsjJ
               HhhhfefffefsjJ
               HhhjfefffefsjJ
               Hhhjpfffffpsj.
               Hhhjfffmmfssj.
               Hhhj.sffffsjj.
               Hhhj......hj..
               Hhhj......jj..
               Hhhj.......j..
               .hhj..........
               ..jj..........'''),
          R('''.....HHHhh....
               ...HHHhhhhhh..
               ..HHhhhhhhhhh.
               .HHhhhhhhhhff.
               .HhhhhhhhhfffF
               HHhhhhhhhjffef
               Hhhhjhhhjsffeff
               Hhhhjhhhjsfffff
               Hhhjhhhjjfpfff
               Hhhjhhhjj.ffmm
               Hhjhhhjj.sfff.
               Hhjhhhj.......
               Hhjhhhj.......
               hhjhhj........
               .hjhhj........
               ..jjj.........'''),
          R('''....HHHhhh....
               ..HHHhhhhhhj..
               .HHhhhhhhhhhj.
               .HhhhhjhhhhhjJ
               HHhhhhjhhhhhjJ
               HhhjhhhjhhhhjJ
               HhhjhhhjhhjhjJ
               HhhjhhhhjhjhjJ
               HhjhhjhhjhjhjJ
               HhjhhjhhhjhhjJ
               HhjhhjhhhjhjjJ
               .hjhhhjhhjhjj.
               .hjhhhjhhhjjj.
               ..jhhhjhhjjj..
               ..jjhhjhjjj...
               ....jjjjj.....''')),
    over={0: (-4, 0, R('.TfffTt. ..TTt...')), 1: (0, 0, R('fTt'))},
    rest={0: {'l': [(18, 29), (16, 32), (18, 34)], 'r': [(28, 29), (30, 32), (28, 34)]}, 1: {'r': [(21, 29), (23, 33), (28, 33)]}},
    held={0: [('parcel', 'c', 0)], 1: [('ahead', 'r', 0)]}, faces={'sigh': [(4, 5, R('.jjfjj.')), (4, 9, R('ffmmff'))]},
    task=[{}, {'head': (0, 1)}, {'head': (0, 1), 'face': 'shut'}, {'face': 'sigh'}])

WHO['fenn'] = dict(
    build='man', skin='fair', H=('thatch', 5), A=('hair', 3), C=('timber', 3),
    head=((1, R('''....HHHhhh......
                   ..HHHhhhhhhj....
                   .HHHhhhhhhhhj...
                   .HHhhhHhhhhhj...
                   HHhhhhhhhhhhjj..
                   HHhhhhfhhfhhjj..
                   HhfffffffffhjJ..
                   HhfefffefsshjJ..
                   Hhfefffefsshj...
                   .hpfffffpssj..Yy
                   .j.fffmYYYYYYyYo
                   ....sffffs....yo''')),
          (1, R('''....HHHhhh......
                   ..HHHhhhhhhh....
                   .HHHhhhhhhhhh...
                   HHhhhhhhhhhhh...
                   HHhhhhhhhhhff...
                   HhhhhhhhhhfffF..
                   Hhhhjhhhjffeff..
                   Hhhjhhhjsffefff.
                   hhhjhhjFsfpfff..
                   .hhjhj.ssfffmYYy
                   ..jj....sffff.oy''')),
          (0, R('''....HHHhhh....
                   ..HHHhhhhhhj..
                   .HHHhhhhhhhhj.
                   .HHhhhhhhhhhj.
                   HHhhhhhhhhhhjj
                   HHhhhhhhjhhhjj
                   HhhhjhhhjhhhjJ
                   HhhjhhhhjhhjjJ
                   Hhhjhhhjhhhjj.
                   .hjhhjhhjhjjj.
                   ...j.jhj.jj...
                   ....ssssss....'''))),
    over={0: (-4, 0, R('.uffFfu. .u.ff.U. .u....U. .u....U. .u....U. MMMYyMMK')), 1: (-3, 0, R('...u... ..u.... ..u.... ..u.... ..u....')), 2: (-4, 0, R('.u....U. ..u..U.. ...uU... ..u..U.. .u....U.'))},
    rest={0: {'l': [(17, 29), (16, 31), (19, 31)], 'r': [(29, 29), (30, 31), (27, 31)]}},
    faces={'nod': [(3, 7, R('fffffff eefffee'))], 'up': [(8, 9, R('...... mfffff ffffff')), (13, 8, R('.Yy'))]},
    task=[{'face': 'nod'}, {'face': 'nod', 'head': (0, 1)}, {'face': 'nod', 'head': (0, 1), 'down': 1}, {'head': (1, 0)}])

WHO['keeper'] = dict(
    build='stout_robe', skin='fair', H=('lilac', 4), A=('lilac', 3), X=('lilac', 3),
    props={'broom': (R('...tu... ...tu... ...tu... ...tu... ...tu... ...tu... ..rrrq.. .YyyyOo. .YyyOyo. YyYyoyoo YyoYyoOo YoyYo.oo'), (3, 4)),
           'broom_up': (R('Y.oY.y.o YyoYyoyo .YyOyyoo .Yyyyoo. ..rrrq.. ...tu... ...tu... ...tu... ...tu... ...tu... ...tu... ...tu... ...tu...'), (3, 9))},
    head=((0, R('''.........XXxx....
                   .......XXxxxxz...
                   ......XXxxxzz.z..
                   .uUu..Xxxxxzz..z.
                   uWkWu.Xxxxxxzz...
                   uVyVUXXxxxxxzz...
                   .uvuUMMM54MMKz...
                   ..XXXXxx4xxxxzzz.
                   XXXXxxxxxxxxxxzzz
                   .ZzzzzzzzzzzzzzZ.
                   ..WHfffffffffsh..
                   .WHhffffffffsshj.
                   .WHfeeffffeefsj..
                   ..hpffffffffps...
                   ...sfffmmffss....
                   ....ssffffss.....''')),
          (0, R('''......XXxx.......
                   ....zXxxxxz......
                   ..zz.XXxxxzz.....
                   ....uUuXxxxz.....
                   ...uuWkWxxxzz....
                   ...uUVVyyxxxz....
                   ...uUMMMMM54z....
                   ..XXXXxxxx4xxz...
                   XXXXxxxxxxxxxxzzz
                   .ZzzzzzzzzzzzzzZ.
                   ..WHHhhhhjffff...
                   ..WHhhHhhjfffff..
                   ..HHhHhhjsffeeff.
                   ..HhhHhhjfpffff..
                   ...hhhhj.ffffmm..
                   .....jj..sffff...''')),
          (0, R('''......XXxx.......
                   ....XXxxxxz......
                   ..zX.XXxxxzz.....
                   .z..XXxxxxxz..uu.
                   ....XXxxxxzzzuuuU
                   ...XXxxxxxxzzuuUU
                   ...MMMMMMMMMKuUU.
                   ..XXXXxxxxxxxzzz.
                   XXXXxxxxxxxxxxzzz
                   .ZzzzzzzzzzzzzzZ.
                   ..WHHhhHhhhHhhj..
                   ..WHhhHhhhHhhjj..
                   ..HHhHhhhHhhhjj..
                   ...HhhHhhHhhjj...
                   ....hhhhhhjjj....
                   .....sssssss.....'''))),
    rest={0: {'r': [(30, 30), (33, 31), (33, 29)]}, 1: {'r': [(21, 29), (27, 32), (32, 31)]}, 2: {'l': [(16, 30), (13, 31), (13, 29)]}},
    held={0: [('broom', 'r', 0)], 1: [('broom', 'r', 0)], 2: [('broom', 'l', 0)]}, give='l',
    task=[{'l': [(16, 30), (18, 32), (25, 32)], 'r': [(30, 30), (31, 32), (29, 30)], 'things': [('broom', 'r', 0)], 'front': 'l'}, {'l': [(16, 30), (18, 32), (23, 32)], 'r': [(30, 30), (31, 32), (27, 30)], 'front': 'l', 'air': [(17, 37, R('.v. v.v'))]},
          {'l': [(16, 30), (17, 32), (21, 32)], 'r': [(30, 30), (31, 32), (25, 30)], 'front': 'l', 'down': 0, 'air': [(14, 36, R('v.v. .v..'))]}, {'l': [(16, 30), (18, 32), (23, 32)], 'r': [(30, 30), (31, 32), (27, 30)], 'front': 'l'}])

# ---------------------------------------------------------------- Saltmere
WHO['brin'] = dict(
    build='man', skin='brown', H=('soot', 3), A=('blue', 1), C=('blue', 1), X=('blue', 3), props={'glass': (R('yY..... oyyYY.. .oooyLL ....oLL'), (1, 1)), 'glass_up': (R('..LL .yLL .Yy. .yo. Yy.. yo..'), (0, 4))},
    head=(R('''....HHhhh....
               ..HHhhhhhhj..
               .HHhhhhhhhhj.
               .HhhffffhhjjJ
               .hhfffffffjj.
               .hjjjfffjjsj.
               fjfefjffefssf
               .jfefjffefss.
               .hjjjffffpsj.
               .hhhhmmhhhjj.
               ..hhhhhhhjj..
               ...hhhhhjj...'''),
          R('''....HHhhhh...
               ..HHhhhhhhh..
               .HHhhhhhhhhh.
               .Hhhhhhhhfff.
               .hhhhhhjffff.
               .hhhjhjffjjj.
               .hhhfFjffoef.
               .jhhsfhffoefF
               ..jhjjhhfoff.
               ...jj.hhhhmm.
               ......jhhhhhh
               .......jjhhh.'''),
          R('''....HHhhh....
               ..HHhhhhhhj..
               .HHhhhhhhhhj.
               .HhhhhhhhhhjJ
               .hhhhjhhhhhj.
               .hhhhhhhjhjj.
               fhhjhhhhhhjjs
               shhhhhjhhhjjS
               .hjhhhhhhjjj.
               ..jhhhjhjjj..
               ...ssssSS....
               ...sssSS.....''')),
    over={0: (-4, 0, R('AXWVWXab AaXWXaYb Aa.XX.ab Aa.Xx.Yb Aa....aB uuuYyuuU')), 1: (-3, 0, R('.AaaXX. .AaaaXX .....Yx ......a .....Y. uuuuuYU'))},
    rest={0: {'r': [(29, 29), (31, 32), (30, 31)]}, 1: {'r': [(21, 29), (25, 32), (28, 31)]}}, held={0: [('glass', 'r', 1)], 1: [('glass', 'r', 1)]},
    faces={'spy': [(2, 6, R('fffff')), (2, 7, R('.eeff'))]},
    task=[{}, {'r': [(29, 29), (32, 29), (29, 24)], 'things': [], 'more': [(25, 22, R('kkkk....... oYyykYyykkk oyyokyyoLLk kkkkkkkkkkk'))], 'face': 'spy'}, {'r': [(29, 29), (32, 29), (29, 24)], 'things': [], 'head': (1, 0), 'more': [(26, 22, R('kkkk....... oYyykYyykkk oyyokyyoLWk kkkkkkkkkkk'))], 'face': 'spy'}, {'r': [(29, 29), (31, 31), (30, 29)]}])

BOOT = R('''..ttt......
            .tt..t.....
            .t...W.....
            .t..KUUU...
            .t..KUUu...
            .t..KUTu...
            .t..KUUu...
            ..t.KUUuuu.
            ..t.KUUUuuu
            ..t.KkWkWkW
            ..t.KKUUUUU
            ...t.......
            ...t.......''')
WHO['ola'] = dict(
    grin=[(4, 11, R('kWWWk'))],
    build='lass', skin='fair', H=('hair', 2), A=('pine', 3), C=('timber', 2), X=('thatch', 4), bare=.5,
    props={'boot': (BOOT, (3, 12)), 'ahead': (R('''.....ttt.....
                     ....t...t....
                     ....t...W....
                     ....t..KUUU..
                     ....t..KUTu..
                     ...t...KUUu..
                     ...t...KUUuu.
                     ...t...KUUUuu
                     ..t....KkWkWk
                     ..t....KKUUUU
                     .t...........
                     t............'''), (0, 11)), 'left': ([r[::-1] for r in BOOT], (7, 12)),
           'bite': (R('''..ttt......
                     .tt..t.....
                     .t...W.....
                     .t..KUUU...
                     .t..KUUu...
                     .t..KUTu...
                     .t..KUUuuu.
                     ..t.KUUUuuu
                     ..t.KUWkWkW
                     ..t.Kkkkkkk
                     ..t.KKWkWkW
                     ...tKKUUUUU
                     ...t.......'''), (3, 12))},
    head=(R('''..HHhH.hhhj...
               .HhhHhHhhjhj..
               .Hh.hHhhj.hj..
               .h...TTt...j..
               ..HHHhhhhhjj..
               .HHhhhhhhhhjj.
               .HhffffffffjJ.
               .hjjjffjjjsjj.
               FffejffejfssFf
               sfffefffefsssS
               ..pffffffpss..
               ..sffmmmffss..
               ...ssffffss...'''),
          R('''..HH.HHh.h....
               .H.hHhhhhjhh..
               h..hhHhhjj..j.
               .....TTt......
               ..HHHhhhhhh...
               .HHhhhhhhhhh..
               .Hhhhhhhffff..
               .Hhhhhhffjjj..
               .hhjhFfsfffeF.
               ..jjhsfsfffeff
               ....jsssfpfff.
               .....ssfffmm..
               ......ssffff..'''),
          R('''..HHhH.hhhj...
               .HhhHhHhhjhj..
               .Hh.hHhhj.hj..
               .h...TTt...j..
               ..HHHhhhhhjj..
               .HHhhhhhhhhjj.
               .Hhhhjhhjhhjj.
               .Hhhjhhhhjhjj.
               FhhhjhhhhjhjjF
               sjhjhhjhhjjjjS
               ..jhhjhhjjjj..
               ...ssssssss...
               ....ssssss....''')),
    over={0: (-4, 0, R('..fffs.. ..Afsb..'))},
    rest={0: {'r': [(28, 29), (31, 32), (33, 32)]}, 1: {'r': [(21, 29), (25, 32), (30, 32)]}, 2: {'l': [(18, 29), (15, 32), (13, 32)]}}, held={0: [('boot', 'r', 0)], 1: [('ahead', 'r', 0)], 2: [('left', 'l', 0)]},
    task=[{}, {'things': [('bite', 'r', 0)], 'head': (-1, 0)}, {}, {'things': [('bite', 'r', 0)], 'head': (-1, 0), 'face': 'shut'}])

WHO['marta'] = dict(
    build='woman', skin='fair', H=('tile', 3), A=('plaster', 4), C=('timber', 3), sleeve='wvV', line='V', bare=.45,
    props={'can': (R('.....4y ....43. ...43.. .4443.. 4544332 4544332 3433322'), (2, 6)), 'mallet': (R('uTTTu uttUU ..t.. ..t.. ..u..'), (2, 4))},
    head=(R('''.....HHHhh.....
               ...HHHjhhhhj...
               ..HHhhjhhhhhj..
               ..HhhjffhhhhjJ.
               .HHhjffffhhhjj.
               HHHhffffffhhjjj
               HhhhfefffefhjjJ
               HhhjfefffefsjjJ
               hhjjpfffffpsjJJ
               .jj.fffmm2fs.J.
               .....sffffs....'''),
          R('''.....HHHhh....
               ...HHHhhhhhh..
               ..HHhhhhhhhhh.
               ..Hhhhhhhhhff.
               .HHhhhhhjfffF.
               .HhHHhhjjffef.
               .hHHhhhjjffeff
               .hHhhhjJsfffff
               ..hhhjjJsfpff.
               ...jjjJ.sffmm.
               .........sfff.'''),
          R('''.....HHHhh.....
               ...HHHjhhhhj...
               ..HHhhjhhhhhj..
               ..HhhhjhhhhhjJ.
               .HHhhhjhhhhhjj.
               HHHhhhhjhhhhjjj
               HhhhhhhjhhhhjjJ
               HhhjhhhhhhhjjjJ
               hhjjjhhhhhjjjJJ
               .jj.ssssssss.J.
               .....ssssss....''')),
    over={0: (-4, 0, R('oWfffsV. .oXXXxv. .XoxxxxV .XxoxxxV .uuuoUU.')), 1: (-3, 0, R('...wff. ...XXx. ..oXxxx ..oxxxx uuuuuUU')), 2: (-4, 0, R('.....To. ....To.. ...To... ..To.... .uTuuuU.'))},
    X=('timber', 4), low={0: (-4, 5, R('.XxxxxxZ .Xxllixz XxLklixz XxxxxxzZ xxzxxxzZ')), 1: (0, 5, R('Xxxz Xxxz Xxxxz Xxxxz xxxzz'))},
    rest={0: {'r': [(28, 29), (31, 31), (31, 28)]}, 1: {'r': [(21, 29), (26, 33), (31, 33)]}}, held={0: [('can', 'r', 0)], 1: [('can', 'r', 0)]},
    faces={'close': [(4, 6, R('fffffff eefffef'))]},
    task=[{}, {'r': [(28, 29), (32, 30), (32, 27)], 'head': (1, 0), 'face': 'close'}, {'r': [(28, 29), (32, 30), (32, 27)], 'head': (1, 0), 'face': 'close', 'air': [(39, 21, R('y'))]}, {'r': [(28, 29), (32, 30), (32, 28)], 'air': [(39, 26, R('y'))]}])

WHO['wenna'] = dict(
    grin=[(5, 9, R('mmmm mWmm'))],
    build='bent_robe', skin='fair', H=('plaster', 5), A=('blue', 1), C=('blue', 1), props={'post': (R('..uu.. .uTtU. .uttU. ..uU.. .uTtU. uTttUU .YYyo. .uttU. .uttU. .uttU. .uttU. .uttU. .uttU. .uttU. .uttU. .uttU.'), (2, 9))},
    head=(R('''....WWw.Ww....
               ..WWwvWWwvWw..
               .WwvWwvvWwvwv.
               WWwWwwfwwWwvwv
               WwvwffffffvWwv
               wvfwwfffwwsvwv
               WwffefffefsvWv
               wvfefefefesswv
               .lfpfssfffpsl.
               ..lffffffffl..
               ....ffmmff....
               .....ssss.....'''),
          R('''...WWwWWw.....
               ..WwvWwvWWw...
               .WWwWwvWwvwv..
               WwvWwvWwvwff..
               wvWwvWwvffff..
               WwvWwvwfwwwf..
               wvWwvFfsffeff.
               .wvwvsfsfefeRr
               ..wvvssfpfffrr
               ....sssffffff.
               ......ssfffmm.
               .......ssff...'''),
          R('''....WWw.Ww....
               ..WWwvWWwvWw..
               .WwvWwvvWwvwv.
               WWwWwwWwvWwvwv
               WwvwvWwvWwvWwv
               wvWwvwWwvwWvwv
               WwvWwvwvWwvWwv
               wvwvWwvWwvwvwv
               .wvWwvwvwvWvv.
               ..wvwvwvwvvv..
               ....ssssss....
               .....ssss.....''')),
    over={0: (-4, 0, R('..WffW.. ..WWWw.. ...Ww...')), 1: (-3, 0, R('...Wff. ...WWW.'))},
    rest={0: {'r': [(28, 30), (31, 33), (32, 31)]}, 1: {'r': [(22, 30), (28, 33), (35, 32)]}, 2: {'l': [(18, 30), (15, 33), (14, 31)]}}, held={0: [('post', 'r', 0)], 1: [('post', 'r', 0)], 2: [('post', 'l', 0)]}, give='l',
    task=[{}, {'down': 1, 'head': (0, 1)}, {'head': (0, -1), 'air': [(14, 24, R('l'))]}, {'down': 1, 'head': (0, 1), 'air': [(13, 27, R('l'))]}])

WHO['hob'] = dict(
    build='man', skin='tan', H=('thatch', 5), A=('red', 3), C=('timber', 3), bare=.5, props={'net': (R('..tTTTt.. .TTqqqTu. TTqTqTqTu TqqqTqqqu TTqTqTqTu .tTqqqTu. ..uuuuu..'), (4, 2))},
    head=(R('''...H.HhH.h...
               ..HHHhHhhhh..
               .HHhhhhhhhhj.
               .HhhhfhRRhhj.
               .hhfffssprjj.
               .hffffpssfsj.
               FffefffefssFf
               sffefffefsssS
               .srrfffsssss.
               ..fffmmffss..
               ...sffffss...'''),
          R('''..H.HhHhh....
               ..HHHhhhhhh..
               .HHhhhhhhhhh.
               .HhhhhhhhfRR.
               .hhhhhhhffRr.
               .hhhjhjfffff.
               .hjhFfsfffeff
               .jjhsfsfffefff
               ...jssffssff.
               ....sssfffmm.
               .....ssffff..'''),
          R('''...h.HhH.H...
               ..HHhHhhhhh..
               .HHhhhhhhhhj.
               .HhhhhjhhhhjJ
               .hhhhhhhhhjj.
               .hhjhhhjhhjj.
               FhhhhhhhhjjjF
               sjhhjhhjhjjjS
               .rjjhjjhjjrs.
               ..rrrrrrrss..
               ...rrrrrss...''')),
    over={0: (-4, 0, R('..fsss.. ...rr... ........ ........ ........ TuTuTuTu'))},
    held={0: [('net', 'l', 0)], 1: [('net', 'r', 0)], 2: [('net', 'r', 0)]}, give='r',
    faces={'ow': [(3, 6, R('fffffff eefffee')), (5, 9, R('fmmf'))]},
    task=[{}, {'r': [(29, 29), (32, 28), (31, 21)]}, {'r': [(29, 29), (32, 27), (29, 20)], 'face': 'ow'}, {'r': [(29, 29), (32, 27), (30, 19)], 'face': 'ow'}])

WHO['smuggler'] = dict(
    grin=[(6, 10, R('WWy'))],
    build='man', skin='fair', H=('soot', 3), A=('soot', 2), C=('soot', 1), X=('wine', 2), key={'y': C('flame', 2)},
    head=((0, R('''.WW...Aaa.....
                   .WWw.AAaaa....
                   ..WwwAaaaab...
                   ...vAAaaaaab..
                   ..AAaaBBBaaab.
                   .AAaBBBBBBBaab
                   .AaBBssffffBab
                   .AaBseffffjBab
                   .AaBsefffeeBab
                   .AaBsffffpsBab
                   .AaaBsmmfsBaab
                   ..aabBssssBab.
                   ...aabbYybab..''')),
          (0, R('''.....Aaa......
                   ...AAaaaaWW...
                   ..AAaaaaWWw...
                   .AAaaaaWWaab..
                   .AaaaaavwaaBb.
                   AAaaaaaabBBBb.
                   AaaaaaabBBsffb
                   AaaaaabBBsseff
                   AaaaaabBsssefff
                   .AaaaaabBsffpf.
                   .aaaaaabBBsmm..
                   ..aaaaaabBsff..
                   ...baaabbbYb...''')),
          (0, R('''.....Aaa...ww.
                   ....AAaaa.wW..
                   ...AAaaaabWw..
                   ..AAaaaaaab...
                   ..AAaaaaaaab..
                   .AAaaabaaaabb.
                   .AaaabaaaaabbB
                   .AaaabaaaabaBB
                   .AaaaaaaaabaBB
                   .AaaaabaaaabBB
                   .aaaaabaaabbBB
                   ..aaaaaaabbBB.
                   ...bbbbbbbbB..'''))),
    over={0: (-4, 1, R('...BB... ...BB... ...BB... ...BB... uuuYyuUU'))},
    props={'flap': (R('xxxxxxxx xWxWxWxz xWxWxWxz x4x4x4xz x3x3x3xz xxxxxxzz zzzzzzzz'), (7, -1))}, rest={0: {'r': [(29, 29), (33, 29), (35, 29)]}}, held={0: [('flap', 'r', 0)]}, give='l',
    faces={'look': [(4, 7, R('.jfffe seffff'))]},
    task=[{}, {'things': [], 'face': 'look', 'l': [(17, 29), (16, 31), (17, 31)], 'r': [(29, 29), (30, 31), (29, 31)]},
          *[{'things': [], 'l': [(17, 29), (14, 30), (14, 33)], 'r': [(29, 29), (32, 30), (32, 33)], 'more': [(16, 28, R('.kkkkkkkkkkkkkk. kzx4x4xkkx4x4xzk kzx4x4xkkx4x4xzk kzx3x3xkkx3x3xzk kzxxxxxkkxxxxxzk kzzzzzzkkzzzzzzk'))]}] * 2])

# ---------------------------------------------------------------- the Blackiron hills
WHO['garrick'] = dict(
    build='stout', skin='tan', H=('soot', 3), A=('wine', 3), C=('soot', 2),
    props={'pick': (R('...44444... .554433332. 54..tu..322 4...tu....2 ....tu..... ....tu..... ....tu..... ....tu..... ....tu..... ....tu..... ....tU..... ....uU.....'), (4, 8)),
           'back': (R('...554............ ..544u............ ..54TTuu.......... .54.uTTTuu........ .54...uTTTuu...... .44......TTTuu.... ..43.......TTTuu.. ...3.........TTTuu'), (15, 7))},
    head=(R('''..H.HhH.h.h..
               .HHHHhhhhhhh.
               .HHhhhhhhhhj.
               .Hhhhhhhhhhj.
               .Hhffffffhjj.
               .h443ff443sj.
               FffefffefssFf
               sffefffefsssS
               .sfffFFfssss.
               .HHhhFfhhhhj.
               HHhhhjjhhhhjJ
               Hhhjjssjhhhjj
               .jj.ssss..jJ.'''),
          R('''.h.HhH.hh....
               ..HHHhhhhhh..
               .HHhhhhhhhhh.
               .Hhhhhhhhhhh.
               .Hhhhhhhffff.
               .hhhjhhff443.
               .hhjhFfsffeff
               .jhjssfsffefF
               ..jjsssffffff
               ....sshHhhhhh
               .....hhhhhhhj
               .....jhhjjsj.
               ......ssss...'''),
          R('''..H.HhH.h.h..
               .HHHHhhhhhhh.
               .HHhhhhhhhhj.
               .Hhhhhhhhhhj.
               .Hhhhjhhhhjj.
               .hhhhhhhjhjj.
               FhhjhhhhhjhjF
               shhjhhjhhjjjS
               .jhhjhjhhjjj.
               .hjjjjjjjjjj.
               h.ssssssssS.j
               ..ssssssssS..
               ...ssssssS...''')),
    over={0: (-6, 0, R('....ffss.... ....bffb.... .WbWbW...... .WbWbW...... ............ .uuuuyuuuuU.'))},
    rest={0: {'r': [(30, 30), (33, 32), (33, 30)]}, 1: {'l': [(23, 29), (22, 31)]}, 2: {'l': [(16, 30), (13, 32), (13, 30)]}},
    held={0: [('pick', 'r', 0)], 1: [('back', 'l', 0)], 2: [('pick', 'l', 0)]},
    task=[{}, {'r': [(30, 30), (33, 29), (34, 26)]}, {'r': [(30, 31), (33, 34), (34, 32)], 'down': 1, 'face': 'shut', 'air': [(29, 23, R('Y')), (40, 24, R('.y Y.'))]}, {'r': [(30, 30), (33, 32), (33, 31)]}])

WHO['dagny'] = dict(
    build='lass', skin='fair', H=('hair', 2), A=('tile', 3), C=('timber', 2), props={'ore': (R('.zXz. zXWxz xxzXz zzxzz .zzz.'), (1, 4))}, X=('lilac', 2),
    head=(R('''...H.HHh.h...
               ..HHHhhhhhj..
               .HHhhhhhhhhj.
               .kYyYkkYyYkj.
               HkyLiykyLiykj
               HhkyykkkyykjJ
               HhhffffffhhjJ
               HhfefffefshjJ
               HhfefffefsjjJ
               hh2f22ffpsjj.
               .hjffmmmfsjj.
               .j..sffffs.j.'''),
          R('''...H.HHh.....
               ..HHHhhhhhh..
               .HHhhhhhhhhh.
               .Hhhhhhkyyyk.
               HHkkkkkyyLLyk
               HhhhhhhkyLiyk
               HhhhhhhjfkkkF
               HhhjhhjjffeffF
               Hhhjhhjsffefff
               hhjjhjjsfp22f.
               .jhj.j.sffmm..
               ..j.....sfff..'''),
          R('''...H.HHh.h...
               ..HHHhhhhhj..
               .HHhhhhhhhhj.
               .Hhhhhhhhhhjj
               HkkkkkkkkkkkJ
               HhhhjhhhjhhjJ
               HhhhjhhhjhhjJ
               HhhjhhhjhhjjJ
               HhhjhhhjhhjjJ
               hhjhhhjhhjjj.
               .hjhj.jhj.jj.
               .j..ssss...j.''')),
    over={0: (-4, 0, R('WWwwwwvV .WWwwwV. .uWwwV.. ..uwV... ...u....')), 1: (-3, 0, R('WWwwwwV .u.Wwwv ..u.wV. ...u... ....u..')), 2: (-4, 0, R('.WwwwvV. ....u... ...u.... ..u..... .u......'))},
    rest={0: {'r': [(28, 29), (31, 31), (32, 28)]}, 1: {'r': [(21, 29), (26, 32), (30, 30)]}}, held={0: [('ore', 'r', 0)], 1: [('ore', 'r', 0)]},
    faces={'down': [(1, 3, R('hhhhhhhhhhj hhhhhhhhhhj hhffffffhhj kYYYkkYYYkj yLWiykyLWiy kyyykkkyyyk'))]},
    task=[{}, {'r': [(28, 29), (31, 29), (31, 24)]}, {'r': [(28, 29), (31, 29), (31, 23)], 'face': 'down'}, {'r': [(28, 29), (31, 29), (31, 24)], 'face': 'down', 'air': [(33, 17, R('.W. WWW .W.'))]}])

WHO['brann'] = dict(
    build='stout', skin='fair', H=('tile', 3), A=('khaki', 4), C=('timber', 3), drop=1, props={'biscuit': (R('.TT. TuTt TTtu .tt.'), (1, 3)), 'biscuit2': (R('.T.. Tut. TTtu .tt.'), (1, 3)), 'tin': (R('.LLLLLl. llllllli iiiYyiiI iiiyoiiI IIIIIIII'), (1, 2))},
    head=(R('''.....HHHhh.....
               ...HHHhhhhhj...
               ..HHhhhhhhhhj..
               ..HhhfffffhhjJ.
               .HHhffffffshjJ.
               .HhjjjffjjjsjJ.
               .hfffefffefssj.
               .hsffefffefssj.
               .hhhpfssffphjj.
               .HhhhhRrhhhhjj.
               .HhThhmmmhhTjj.
               .hhhhhhhhThhjj.
               ..hhThhhhhhjj..
               ...hhhhThjjj...
               ....jhhhjjj....'''),
          R('''....HHHhhh....
               ..HHHhhhhhh...
               .HHhhhhhhhhh..
               .HhhhhhhhfffF.
               HHhhhhhhfffff.
               Hhhhhhhffjjjj.
               hhhhfFhfffeff.
               hhhhsfhfffefF.
               .hhjhsfffffRRr
               .jhHhhhhhhhRr.
               ..jhhThhhhmmm.
               ...hhhhhThhhh.
               ...hhThhhhhj..
               ....jhhhhhj...
               .....jjjjj....'''),
          R('''.....HHHhh.....
               ...HHHhhhhhj...
               ..HHhhhhhhhhj..
               ..HhhhhhhhhhjJ.
               .HHhhhhhhhhhjJ.
               .HhhhjhhhhhhjJ.
               .hhhhjhhhjhhjj.
               .fhhjhhhhjhhjf.
               .shhjhhjhhjjjs.
               .Hjhhjhjhhjjhj.
               .hhjjhhjhjjjjj.
               .hhj.ssssss.jj.
               ..h..ssssss.j..
               ...............
               ...............''')),
    rest={0: {'r': [(30, 30), (32, 32), (33, 30)], 'l': [(16, 30), (14, 32), (16, 34)]}, 1: {'r': [(21, 29), (25, 32), (30, 31)]}}, held={0: [('biscuit', 'r', 0), ('tin', 'l', 0)], 1: [('biscuit', 'r', 0)]}, gives='biscuit',
    faces={'chew': [(5, 6, R('fffffff eefffee')), (6, 10, R('hhhhh'))], 'open': [(6, 10, R('mmmm')), (7, 11, R('mm'))]},
    task=[{}, {'r': [(30, 30), (33, 30), (29, 27)], 'face': 'open'}, {'r': [(30, 30), (32, 32), (32, 31)], 'things': [('tin', 'l', 0), ('biscuit2', 'r', 0)], 'face': 'chew'}, {'r': [(30, 30), (32, 32), (32, 31)], 'things': [('tin', 'l', 0), ('biscuit2', 'r', 0)], 'face': 'chew', 'head': (0, 1), 'air': [(30, 33, R('T..T .T.'))]}])

WHO['pell'] = dict(
    build='man', skin='fair', H=('stone', 4), A=('soot', 3), C=('soot', 2), X=('flame', 3),
    head=((2, R('''....HhHHhhHhh.......
                   ..HHhHhhhhHhhj......
                   .hHhhHhhHhhhhjj.....
                   ..HhHhhhhhHhhj......
                   .HhhffffffshjjJ.....
                   ..hWWWfffWWWsj......
                   ..FfefffeefssF..XX..
                   ..sfefffeffssS.XXkO.
                   ...spfffffpss..XXXx.
                   ...2fffmmmf22.xXXx..
                   ....2sffff22.xx.z...''')),
          (-1, R('''......HhHHhhHh.....
                   ....HHhHhhhhHhh....
                   ...hHhhHhhHhhhhh...
                   ....HhHhhhhhHhff...
                   ...HhhhhhhhhfffF...
                   ....hhhhhjffWWWf...
                   .XX.hhjhFfsffeff...
                   OkXX.hjjsfsffefff..
                   .XXXx.jjssffpfff...
                   ..xXXx..2sfffWmW...
                   ...z.xx..22ffff....''')),
          (-2, R('''........HhHHhhHhh...
                   ......HHhHhhhhHhhj..
                   .....hHhhHhhHhhhhjj.
                   ......HhHhhhhhHhhj..
                   .....HhhhhjhhhhhjjJ.
                   ......hhjhhhjhhhjj..
                   .XX...FhhhhhhhhjjF..
                   OkXX..shhjhhjhhjjS..
                   .XXXx...jhjhhjjj....
                   ..xXXx..ssssssss....
                   ...z.xx..ssssss.....'''))),
    over={0: (-4, 0, R('.uAffaU. ..uaaU.. ...uU... ..T..... ........')), 1: (-3, 0, R('..u.ff. ..u.... ..u....')), 2: (-4, 0, R('..u..U.. ...uU... ...uU...'))},
    props={'seed': (R('.y. yYy'), (1, 2))}, rest={0: {'l': [(17, 29), (14, 32), (17, 34)], 'r': [(29, 29), (32, 32), (33, 29)]}, 1: {'r': [(21, 29), (25, 32), (29, 31)]}}, held={0: [('seed', 'r', 0)], 1: [('seed', 'r', 0)]}, give='l',
    task=[{}, {'air': [(37, 12, R('WWW W.W W.W'))]}, {'down': 1, 'face': 'shut'}, {'air': [(38, 9, R('.WW .W. WW.'))]}])

# While his canary is lost down the shafts: the same man, nobody on his shoulder.
WHO['pell-alone'] = {**WHO['pell'], 'head': tuple((dx, [''.join('.' if ch in 'XxOkz' else ch for ch in row) for row in rows]) for dx, rows in WHO['pell']['head'])}

WHO['snikt'] = dict(
    build='child', skin='goblin', H=('leaf', 3), A=('red', 2), C=('timber', 2), key={'Y': (C('flame', 3), C('flame', 4)), 'y': (C('flame', 2), C('flame', 3))},
    head=((0, R('''.......Y.........
                   .....TtYtuu......
                   ....TTtWtttu.....
                   ....TttWtttuU....
                   ....KKKwKKKKK....
                   ..TTTttttttttuUU.
                   GG..ffffffffs.nn.
                   .GGgfWefffWesnn..
                   ..ngfWeFFfWesn...
                   ....pffFFfffps...
                   ....fmmmmmmmfs...
                   .....fWfffWs.....''')),
          (1, R('''........Y......
                   ....TTttYu.....
                   ...TTtttWtu....
                   ...TttttWtuU...
                   ...KKKKKwKKK...
                   .TTTttttttttuU.
                   GG..ffhffffff..
                   .GGGfffffWef...
                   ..nggffffWefFF.
                   ...nnfsffpffF..
                   ......ssfmmm...
                   .......sfffW...''')),
          (0, R('''.................
                   .....Ttttuu......
                   ....TTtttttu.....
                   ....TttttttuU....
                   ....KKKKKKKKK....
                   ..TTTttttttttuUU.
                   GG..ffffffffs.nn.
                   .GGgffffffffsnn..
                   ..ngffffffffsn...
                   ....sffffffss....
                   ....ssffffsss....
                   .....ssssss......'''))),
    props={'bun': (R('.Tt. TtuT tTtu .uu.'), (1, 3))}, rest={0: {'l': [(18, 32), (15, 34), (14, 32)]}}, held={0: [('bun', 'l', 0)]}, give='r',
    task=[{}, {'r': [(27, 32), (31, 31), (32, 26)]}, {'r': [(27, 32), (32, 29), (31, 22)]}, {'r': [(27, 32), (32, 29), (31, 21)], 'face': 'shut'}])

# ---------------------------------------------------------------- Greyhold
YOKE = R('''uuuuuuuuuuuuuuuuuuuuuuuuuuuuuuuU
            UUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUU
            ..1.........................1...
            ..1.........................1...
            .1.1.......................1.1..
            1...1.....................1...1.
            llllli....................llllli
            TttuuU....................TttuuU
            332211....................332211
            .tuuU......................tuuU.''')
WHO['fenwick'] = dict(
    build='man', skin='pale', H=('timber', 3), A=('wine', 2), C=('soot', 3), props={'locket': (R('.o.o. YYoYY YiYrY yFYFy .y.y.'), (2, 4)), 'pail': (R('.tuU.. ..1... ..1... .1.1.. 1...1. llllli TttuuU 332211 .tuuU.'), (7, 4))},
    head=(R('''....HHHhh....
               ..HHHjhhhhj..
               .HHhhjhhhhhj.
               .HhhjffhhhhjJ
               HhhjfffffhhjJ
               HhjffffffshjJ
               HhffjfffjfsjJ
               HhjjfffffjjjJ
               HhfefffefshjJ
               Hhfefffefslj.
               .jpfffffplsj.
               .j.fsmmsfs.j.
               ...ssffss....'''),
          R('''....HHHhh....
               ..HHHhhhhhh..
               .HHhhhhhhhhh.
               .Hhhhhhhhhhf.
               HHhhhhhhhfff.
               HhhhhhhhjfjfF
               HhhhjhhjfjfeF
               HhhjhhhjsffeFF
               Hhhjhhjjsffpl
               .hjhhj..sffsl
               .j.jj...ssmm.
               .........sff.'''),
          R('''....HHHhh....
               ..HHHhhhhhj..
               .HHhhhhhhhhj.
               .HhhhhjhhhhjJ
               HHhhhhjhhhhjJ
               HhhhhhjhhhhjJ
               HhhjhhhhjhhjJ
               HhhjhhhhjhhjJ
               HhjhhhjhhjhjJ
               HhjhhhjhhjhjJ
               .hjhhjhhjhjj.
               .j.jhjjhj.jj.
               ....ssssss...''')),
    over={0: (-4, 0, R('..bsfB.. ...sB...'))},
    behind={0: (-16, 0, YOKE), 2: (-16, 0, YOKE)}, rest={0: {'r': [(29, 29), (30, 32), (28, 32)], 'l': [(17, 29), (15, 32), (13, 29)]}, 1: {'r': [(21, 29), (24, 32), (27, 32)]}, 2: {'r': [(29, 29), (31, 32), (33, 29)]}},
    held={0: [('locket', 'r', 0)], 1: [('pail', 'r', 0), ('locket', 'r', 0)]}, give='r',
    faces={'sob': [(2, 8, R('fffffff eefffeel'))]},
    task=[{}, {'r': [(29, 29), (30, 31), (27, 31)], 'head': (0, 1)}, {'r': [(29, 29), (30, 31), (27, 31)], 'head': (0, 1), 'face': 'sob', 'air': [(29, 31, R('l l'))]}, {'r': [(29, 29), (30, 31), (27, 31)], 'head': (0, 1), 'face': 'sob', 'air': [(30, 35, R('l.l'))]}])

WHO['mabel'] = dict(
    build='woman', skin='tan', H=('soot', 3), A=('water', 3), C=('water', 3), X=('hair', 3), props={'pie': (R('..YyyYo.. .YykykyO. YyyyyyyOq rqrrrqrqQ .TtttttU. ..TtttU..'), (4, 5))},
    head=(R('''Tt..............
               uTt.............
               .utHHh....HHh...
               ..tHhhj..HhhjJ..
               ...hhhHHhhhjjJ..
               ...HHHhhhhhhj...
               ..HHhhhhhhhhhj..
               ..HhhhffffhhjjJ.
               ..HhffffffffsjJ.
               ..HhfefffefsjjJ.
               ..hhfefffefsjj..
               ...hpfffffpsj...
               ...sffmmmffss...
               .....sffffs.....'''),
          R('''.uTt...........
               ..uTtHHh.......
               ...uHhhhj......
               ....hhhhHHh....
               ..HHHhhhhhhh...
               .HHhhhhhhhhhh..
               .Hhhhhhhhhfff..
               .Hhhhhhhhfffff.
               .HhhhjhhjfffeF.
               .hhhjhFfsfffeff
               .jhhjhsfsffffff
               ..jjj.ssffpfff.
               ......sssfffmm.
               ........sffff..'''),
          R('''..............tT
               .............uTt
               ...HHh....HHhu..
               ..Hhhj...HhhjJ..
               ..HhhhHHhhhhjJ..
               ...HHHhhhhhhj...
               ..HHhhhhhhhhhj..
               ..HhhhjhhhhhjjJ.
               ..HhhhhhhhhhjjJ.
               ..HhhjhhhhjhjjJ.
               ..fhhhhhhhhjjf..
               ..shhjhhjhjjjs..
               ....jjjjjjjj....
               ....ssssssss....''')),
    over={0: (-4, 0, R('AWffffWb .WwwwwW. .WWwwwv. .WWwwwv. .wwwwwV.')), 1: (-3, 0, R('..aWff. ...WWww ...Wwww ...Wwww .uuwwwv')), 2: (-4, 0, R('.Wa..aw. ..WaaW.. ...WW... .WWwwWv. ...Ww...'))},
    low={0: (-4, 5, R('.WWwwwv. .WWwwwv. .WWwwwv. WWWwwwvv vwwwwvvV')), 1: (0, 5, R('Wwwv WWwv WWwwv WWwwv vwvvV')), 2: (-2, 5, R('W.Wv W..w'))},
    rest={0: {'r': [(28, 29), (32, 30), (32, 27)]}, 1: {'r': [(21, 29), (27, 33), (33, 32)]}, 2: {'l': [(18, 29), (14, 30), (14, 27)]}}, held={0: [('pie', 'r', 0)], 1: [('pie', 'r', 0)], 2: [('pie', 'l', 0)]}, give='l',
    faces={'smell': [(4, 9, R('fffffff eefffee'))]},
    task=[{'air': [(33, 15, R('.v. v.. .v.'))]}, {'air': [(33, 14, R('v.. .v. v.. .v.'))], 'r': [(28, 29), (31, 30), (30, 27)]}, {'air': [(32, 14, R('.v. v.. .v. v..'))], 'r': [(28, 29), (31, 30), (30, 27)], 'face': 'smell', 'head': (1, 0)}, {'air': [(33, 15, R('v.. .v. v..'))], 'r': [(28, 29), (31, 30), (30, 27)], 'face': 'smell', 'head': (1, 0)}])

SHOULDERED = (R('.uu............... uTTuu............. .5TTTuu........... 5554TTTuu......... 554443.TTTuu...... .54433...TTTuu.... ..433......TTTuu.. .............TTTuu'), (15, 7))
WHO['guard'] = dict(
    build='man', skin='fair', H=('lilac', 4), A=('water', 4), C=('soot', 3), X=('stone', 5),
    props={'axe': (R('.uu..5 .tu.55 .tu455 .tu434 .tu433 .tu.33 .tu..3 .tu... .tu... .tu... .tu... .tu... .tu... .tu... .tU... .uU...'), (1, 10)), 'back': SHOULDERED},
    head=(R('''......54443......
               ....554443333....
               ...55444433332...
               ...54444333322...
               ...54444333322...
               ...33333222221...
               ...hffffffffsh...
               ...WWWffffWWWs...
               .W.ffefffffsss.H.
               WW.ffefssfSSss.HH
               WWH.pfsssffps.WHh
               .WWWWWRrWWWWWWHh.
               ..HHHhhmhhHHHhh..
               ......ssffs......'''),
          R('''....54443......
               ..554443333....
               .55444433332...
               .54444433322...
               .54444333322...
               .333332222211..
               .hhhhffffff....
               .hhhffffWWWW...
               .hhfFfsfffeff.W
               ..hhsfsfffeffWW
               ....hsssffpRRWH
               .....ssWWWWRRW.
               ......HWWHHHh..
               .......sssf....'''),
          R('''......54443......
               ....554443333....
               ...55444433332...
               ...54444433322...
               ...54444333322...
               ...33333222221...
               ...hhhhhhhhhjj...
               ...HhhhhhhhhhjH..
               .W.fhhhjhhhjjf.H.
               WW.shhjhhhhjjs.HH
               WWH.jjjhhjjj..WHh
               .WW...jjjj....Hh.
               ......ssssss.....
               ......ssssss.....''')),
    over={0: (-4, 0, R('..5443.. .X..x.. ........ ........ ........ 1111Yy11')), 1: (-3, 0, R('.5443.. ....... ....... ....... ....... 1111111'))},
    rest={0: {'r': [(29, 29), (32, 32), (33, 31)]}, 1: {'l': [(23, 29), (22, 31)]}, 2: {'l': [(17, 29), (14, 32), (13, 31)]}},
    held={0: [('axe', 'r', 0)], 1: [('back', 'l', 0)], 2: [('axe', 'l', 0)]}, give='l',
    faces={'yawn': [(4, 8, R('fffffff SSffffS')), (6, 12, R('hmmmh')), (6, 13, R('.mmm'))], 'yawn2': [(4, 8, R('fffffff SSffffS'))]},
    task=[{'face': 'yawn2'}, {'face': 'yawn', 'head': (0, -1)}, {'face': 'yawn', 'head': (0, -1), 'l': [(17, 29), (15, 31), (20, 29)], 'front': 'l'}, {'face': 'yawn2', 'l': [(17, 29), (15, 31), (20, 28)], 'front': 'l'}])

WHO['ulla'] = dict(
    build='lass', skin='fair', H=('stone', 5), A=('stone', 2), C=('stone', 1), X=('stone', 4), sleeve='543', line='1',
    head=(R('''....HHHhhh...
               ..HHHhhhhhj..
               .HHHhhjhhhhj.
               .HHhhhfhhhhjj
               .HhhhffffhhjJ
               .HhffffffshjJ
               .HhjjfffjjhjJ
               .HhfefffefhjJ
               .HhfefffefhjJ
               .Hhffffffshjj
               .hjsfmmmfsjjj
               .jj.sffffs.jj'''),
          R('''....HHHhhh...
               ..HHHhhhhhh..
               .HHHhhhhhhhh.
               .HHhhhhhhhhh.
               HHhhhhhhhhff.
               HhhhhhhhhfffF
               HhhhjhhjfjjfF
               HhhhjhhjsffeF
               Hhhjhhhjsffeff
               HhhjhhhjjfffF
               hhjjhhjj.ffmm
               jjj.jjj..sff.'''),
          R('''...HHHhhh....
               ..HHHhhhhhj..
               .HHHhhhjhhhj.
               .HHhhhhjhhhjj
               .HhhhhhjhhhjJ
               .HhhhhhjhhhjJ
               .HhhjhhhhjhjJ
               .HhhjhhhhjhjJ
               .HhhjhhhjhhjJ
               .HhjhhhhjhhjJ
               .hhjhhhhjhjjj
               .jjjjjjjjjjj.''')),
    over={0: (-4, 0, R('BaffffaB .A.Yy.bB ........ ...yo... ........ 1111Yy11')), 1: (-3, 0, R('..aaff. ....... ....... ....... ....... 1111111'))},
    behind={0: (-13, 5, R('.....Yo ....KK. ...Ku.. ..KK... .KK.... KK.....')), 1: (-11, 5, R('.....Yo ....KK. ...Ku.. ..KK... .KK.... KK.....')), 2: (6, 5, R('oY..... .KK.... ..uK... ...KK.. ....KK. .....KK'))},
    rest={0: {'l': [(18, 29), (15, 31), (17, 33)]}}, give='r',
    task=[{}, {'r': [(28, 29), (32, 28), (30, 22)]}, {'r': [(28, 29), (32, 28), (29, 21)]}, {'r': [(28, 29), (32, 28), (29, 21)], 'face': 'shut'}])

WHO['monk'] = dict(
    build='robe', skin='fair', H=('lilac', 4), A=('soot', 4), props={'bell': (R('.uu.. .YY.. YYyo. YYyo. YYyoo ooooo ..o..'), (1, 0)), 'bell2': (R('..uu. ..YY. .YYyo .YYyo YYyoo ooooo .o...'), (2, 0)), 'bell3': (R('uu... YYo.. YYyo. YYyo. YYyoo ooooo ...o.'), (0, 0))},
    head=(R('''....FFFff....
               ..FFFffffff..
               .FFffffffffs.
               .Ffffffffffs.
               .FfffffffffS.
               .fWWWffWWWss.
               FffefffefssFf
               sfefefefesssS
               .fpffsfffpss.
               .ffmmmmmfsss.
               ..ssffffsss..'''),
          R('''....FFFff....
               ..FFFffffff..
               .FFffffffffF.
               .Fffffffffff.
               .Fffffffffff.
               .ffffffffWWW.
               .sfffFfsffef.
               .ssffsfsfefeR
               .Sssfsfsfffff
               ..Sssfffmmmm.
               ...Sssfffff..'''),
          R('''....FFFff....
               ..FFFffffff..
               .FFffffffffs.
               .Ffffffffffs.
               .FfffffffffS.
               .ffffffffffS.
               FfffffffffsSf
               sffffffffssSS
               .sffffffsssS.
               ..sfSSSSsss..
               ...ssssssS...''')),
    over={0: (-4, 0, R('.AAAAab. ..aBBa..'))},
    rest={0: {'l': [(18, 29), (14, 31), (11, 28)]}, 1: {'r': [(21, 29), (26, 32), (32, 29)]}, 2: {'r': [(28, 29), (32, 31), (34, 28)]}}, held={0: [('bell', 'l', 0)], 1: [('bell', 'r', 0)], 2: [('bell', 'r', 0)]},
    task=[{}, {'things': [('bell2', 'l', 0)], 'l': [(18, 29), (14, 29), (11, 25)]}, {}, {'things': [('bell3', 'l', 0)], 'l': [(18, 29), (14, 29), (11, 25)], 'air': [(5, 23, R('Y.. .Y. Y..'))]}])

# ---------------------------------------------------------------- the Frostgate, and those who live alone
WHO['gunnar'] = dict(
    build='stout', skin='pale', H=('thatch', 4), A=('blue', 3), C=('timber', 3), X=('timber', 3), drop=2,
    head=(R('''.....WWWWww....
               ...WWWWWWWwv...
               ..WWWWWWWwwwv..
               ..WvWWvWWvwwv..
               .HWvhhWhhvhwj..
               .HhvffWfffhhjJ.
               .HhHHffffHHsjJ.
               .hhfefffefssjJ.
               .hhfefffefssjJ.
               .jhpffRrffpsjJ.
               ..jhHHrrHHhhj..
               ...HHhmmmhhhj..
               ...HhhhhhhhhJ..
               ...hhWhhhWhjJ..
               ....hWhhhWjj...
               ....hh...hj....
               ....vj...vj....'''),
          R('''....WWWWww.....
               ..WWWWWWWwwv...
               .WWWWWWWWwwwv..
               .WvWWvWWvWwww..
               HWvhWvhhWhfWf..
               Hhhhhhhhhfff...
               HhhhhhhhfHHHh..
               HhhhfFfsfffef..
               HhhhsfsffffefF.
               .hhhjssfffpfRR.
               ..hhHhhhhhhhRr.
               ...HhhhhhhhmmW.
               ...hhhhhWhhhhv.
               ....hhhhWhhWj..
               .....hhhvhhv...
               ......hhhjj....
               ........jj.....'''),
          R('''.....WWWWww....
               ...WWWWWWWwv...
               ..WWWWWWWwwwv..
               ..WvWWvWWvwwv..
               .HWvhWWhhvhwjJ.
               .HhvhhWhhhhvjJ.
               .HhhhhvhhhhhjJ.
               .HhhjhhhhjhhjJ.
               .HhhjhhhhjhhjJ.
               .HhjhhjhhhjjjJ.
               .hhjhhjhhjhjjJ.
               .hjhhjhhhjhjj..
               ..jhhjhhjhjj...
               ...jjjhjjjj....
               ...............
               ...............
               ...............''')),
    over={0: (-6, 0, R('.xXxzxXxxzz. xXzxXxxzxxzZ .xz.xx.xz.z. ............ ............ .uuuuYyuuuU.')), 1: (-5, 0, R('.xXxzxXxz. xXzxXxzxzZ .xz.xx.xz. .......... .......... .uuuuuuuU.')), 2: (-6, 0, R('.xXxzxXxxzz. xXzxXxxzxxzZ xXxxzxXxxzxZ .xz.xx.xz.z. ............ .uuuuuuuuuU.'))},
    rest={0: {'l': [(16, 30), (16, 33), (21, 34)], 'r': [(30, 30), (30, 33), (25, 33)]}},
    faces={'cold': [(4, 7, R('fffffff eefffee'))], 'puff': [(6, 11, R('mm'))]},
    task=[dict(l=[(16, 30), (16, 33), (21, 33 + d)], r=[(30, 30), (30, 33), (25, 33 - d)], head=(x, 0), face=face, air=[at] if at else [])
          for d, x, face, at in ((0, 0, 'cold', None), (1, 1, 'cold', None), (0, 0, 'puff', (31, 26, R('.WW. WWWW .WW.'))), (1, 1, 'puff', (34, 24, R('.vv. vWWv .vv.'))))])

WHO['linnea'] = dict(
    build='woman', skin='fair', H=('thatch', 5), A=('blue', 1), C=('blue', 1), sleeve='iIQ', key={'Q': C('ink', 0)}, line='A', props={'ball': (R('.WW. WWWw WWwv .wv.'), (1, 3))},
    head=(R('''.....HHhHhh....
               ...HHhHhhhhj...
               .L.hHhhhHhhhhj.
               LWl.hhHhhhhHhjj
               .lYLhhhfhhfhhhj
               LWlWfffffffhhjJ
               .L.lhfefffefhhj
               ..hhhfefffefjhj
               ..hhjpfffffpsjj
               ...jhffmmmffjj.
               .....jsffffsj..'''),
          R('''....HHhHhh.....
               ..HHhHhhhhhh...
               .HHhhHhhLhhhh..
               HHhHhhhLWlhhh..
               HhhhHhhhlYLhf..
               HHhHhhhLWlffF..
               hHhhhHhhLffef..
               HhhHhhjhjffefF.
               hhjhhhjjsffpff.
               .hhjhjj.sffmm..
               ..jj.j...sfff..'''),
          R('''....hhHhHH.....
               ...HHhhhHhhj...
               .HHhHhhhhhHhj.L
               HHhhhHhhHhhhjLW
               HhHhhhhhhhHhhjl
               HhhhHhhHhhhhjLW
               hHhhhhhhhHhjhjL
               HhhHhhHhhhhhjj.
               hhhhhjhhjhhjjj.
               .jhjhhjhhjjjj..
               ...jssssssjj...''')),
    over={0: (-4, 0, R('.lLffLl. ..ILLI.. ...Yy... ...IB... ...Yy...')), 1: (-3, 0, R('.lLLff. ....LL.'))},
    rest={0: {'r': [(28, 29), (31, 32), (32, 30)]}, 1: {'r': [(21, 29), (26, 32), (30, 31)]}}, held={0: [('ball', 'r', 0)], 1: [('ball', 'r', 0)]},
    faces={'up': [(5, 5, R('fefffef fefffef fffffff'))], 'glad': [(5, 6, R('fefffef efefefe'))]},
    task=[{}, {'r': [(28, 29), (31, 32), (32, 29)], 'things': [], 'more': [(31, 19, R('.WW. WWWw WWwv .wv.'))]}, {'r': [(28, 29), (31, 32), (32, 29)], 'things': [], 'more': [(31, 14, R('.WW. WWWw WWwv .wv.'))], 'face': 'glad'},
          {'r': [(28, 29), (31, 32), (32, 30)], 'things': [], 'more': [(31, 21, R('.WW. WWWw WWwv .wv.'))], 'face': 'glad'}])

WHO['hermit'] = dict(
    build='robe', skin='fair', H=('lilac', 4), A=('blue', 3), X=('blue', 3), key={'9': (C('flame', 4), C('flame', 4)), '8': (C('flame', 3), C('flame', 4)), '7': (C('flame', 2), C('flame', 3))}, drop=2,
    props={'lamp': (R('..4.. .443. .L9l. .L8l. .L7l. yyyyo .yoo.'), (2, 6))},
    head=((0, R('''.......LXxx......
                   .....LXXxxxxz....
                   ....LXXxxxzz.zz..
                   ....XXxxxxxz..z..
                   ...LXxxxxxxzz....
                   ...UUUYYUUUUU....
                   .LXXXxYoxxxxxzz..
                   LXXXxxxxxxxxxzzzz
                   .zzzzzzzzzzzzzzz.
                   ..HhfffffffsshJ..
                   ..HWWWffWWWsshj..
                   ..HfefffefsshhJ..
                   ..HfefffefsshjJ..
                   ..HhpffFfpsshjJ..
                   ..HWWWWWWWWWhjj..
                   ...HHhmmhHHhjj...
                   ...HHHHHHhhhj....
                   ....hHHHhhhj.....
                   .....hHhhj.......''')),
          (0, R('''.....LXxx........
                   ...LXXxxxxz......
                   ..zz.LXXxxzz.....
                   .z..LXXxxxxz.....
                   ....LXxxxxxzz....
                   ....UUUUUUYYU....
                   ..LXXXxxxxYoxzz..
                   LXXXxxxxxxxxxxzzz
                   .zzzzzzzzzzzzzzz.
                   ..HHhHhhjhffff...
                   ..HhHhhjjsfWWWW..
                   ..HhHhjFfsffef...
                   ..HhHhjsfsffefff.
                   ..HhHhjhssfpffff.
                   ..hHhhj.WWWWWWW..
                   ...hhj..HHHhhmm..
                   ........HHHHHhh..
                   .........hHHhhj..
                   ..........hhj....''')),
          (0, R('''.......LXxx......
                   .....LXXxxxxz....
                   ..zz.LXXxxxzz....
                   ..z.LXXxxxxxz....
                   ....LXxxxxxxzz...
                   ....UUUUUUUUUU...
                   ..LXXXxxxxxxxxzz.
                   LXXXxxxxxxxxxxzzz
                   .zzzzzzzzzzzzzzz.
                   ..HHhHHhHHhhhjJ..
                   ..HhHHhHHhHhhjJ..
                   ..HhHhhHHhHhjjJ..
                   ..HhHhHHhhHhjjJ..
                   ..hHhhHHhHhhjj...
                   ...hhHHhhHhjj....
                   ....hhHhhjjj.....
                   ......hhjj.......
                   .................
                   .................'''))),
    rest={0: {'r': [(28, 29), (31, 32), (32, 30)]}, 1: {'r': [(21, 29), (26, 32), (31, 31)]}}, held={0: [('lamp', 'r', 0)], 1: [('lamp', 'r', 0)]}, give='l',
    task=[{}, {'r': [(28, 29), (31, 31), (32, 28)]}, {'r': [(28, 29), (31, 31), (32, 28)], 'l': [(18, 29), (18, 32), (27, 30)], 'face': 'shut'}, {'r': [(28, 29), (31, 31), (32, 29)]}])

GOOSE = (R('......WWw... .....WWkWOO. .....WWWwqqq ......Www... ......Www... .......Ww... ..WWW.WWw... WWWWWWWWw... .WwwWWWwwv.. .wwwwwwwv... ..vwwwvv....'), (4, 9))
HONK = (R('........WWw... .......WWkWOOO .......WWWw... .......WWwqqqq .......Wwv.... ......WWw..... ..WWW.WWw..... WWWWWWWWw..... .WwwWWWwwv.... .wwwwwwwv..... ..vwwwvv......'), (4, 9))
WHO['odile'] = dict(
    build='woman', skin='tan', H=('tile', 3), A=('timber', 3), C=('blue', 3), X=('blue', 4), sleeve='Lli', line='I', props={'goose': GOOSE, 'honk': HONK},
    head=(R('''.....HHHhh....
               ...HHHhjhhhj..
               ..HHWhhjhhhhj.
               ..HhhhffhhhhjJ
               ..Hhffffffhhjj
               .HhffffffffsjJ
               .hhfefffefssj.
               .hjfefffefsjj.
               Hhjppfffppssj.
               hhj.ffmmmfss..
               hWh..sffffs...
               hhj...........
               .hj...........
               .rr...........
               .hj...........'''),
          R('''....HHHhhh...
               ..HHHhhhhhh..
               .HHhhhhWhhhh.
               .Hhhhhhhhhff.
               HHhhhhhhhfff.
               HhhhjhhjfffeF
               Hhhjhhjjffeff
               hhhjhjjsfpfff
               .hhjhj.sffmm.
               .hWhj...sfff.
               .hhj.........
               .hhj.........
               ..rr.........
               ..hj.........
               .............'''),
          R('''....HHHhh.....
               ..HHHhjhhhj...
               .HHhhhjhWhhj..
               .HhhhhjhhhhjJ.
               .HhhhhjhhhhjJ.
               .HhhhjhhjhhjJ.
               .hhhjhhhhjhjj.
               .fhhjhhhhjjjf.
               ..hjhhjhhjjhh.
               ...jjjjjjjhWj.
               ...sssssss.hj.
               ..........hhj.
               ..........hj..
               ..........rr..
               ..........hj..''')),
    drop=4, over={0: (-4, 0, R('.LffffL. XLaaaaLx .AWaaWb. .AaWWab. .AWaaWb.')), 1: (-3, 0, R('.XLLff. .XxaaL. ...AaW. ...AWb. ..uuuU.')), 2: (-4, 0, R('.XLLLLx. XXAaabxx .Aaaabb. .Aaaabb. .Aaaabb.'))},
    rest={0: {'l': [(18, 29), (17, 32), (22, 33)], 'r': [(28, 29), (31, 32), (30, 33)]}, 1: {'r': [(21, 29), (25, 33), (30, 33)]}, 2: {'l': [(18, 29), (16, 31), (16, 32)]}},
    held={0: [('goose', 'r', 0)], 1: [('goose', 'r', 0)], 2: [('goose', 'r', 0)]}, give='l',
    task=[{}, {'things': [('honk', 'r', 0)]}, {'things': [('honk', 'r', 0)], 'air': [(42, 16, R('Y..Y .... Y..Y'))], 'head': (-1, 0)}, {}])

WHO['bertil'] = dict(
    build='stout', skin='fair', H=('hair', 2), A=('pine', 3), C=('timber', 3), drop=5,
    props={'axe': (R('.tu.... .tu554. .tu5544 .tu4443 .tu4433 .tu333. .tu.... .tu.... .tu.... .tu.... .tu.... .tu.... .tu.... .tU.... .uU....'), (1, 9)),
           'axe_down': (R('...443. ..54433 ..54333 .554433 ..tu332 .tu.... tu..... u......'), (0, 6)), 'stone': (R('5444 4332'), (1, 1)),
           'back': SHOULDERED},
    head=(R('''.....HHHhhh....
               ...HHHhHhhhhj..
               ..HHhhhhhHhhhj.
               ..HhhHhhhhhhhjJ
               .HHhhhffffhhhjJ
               .HhhhffffffshjJ
               .HhhjjjffjjjshJ
               .HhhfefffefshhJ
               .HhhfefffefshhJ
               .HhhpfssffpshhJ
               .HHhhhRrhhhhhjJ
               .HhHhhmmmhhhhjJ
               .HhhhhhhhhhhjjJ
               ..HoYoTyoYohjj.
               ..hhooLooLohjj.
               ..HhoooooooojJ.
               ...hhooooohjj..
               ....hhhhhhjj...
               ......hhjj.....'''),
          R('''....HHHhhh.....
               ..HHHhhhhhhh...
               .HHhhhhhhhhhh..
               .HhhhhhhhhhhhF.
               HHhhhhhhhhfff..
               HhhhhhhhffffF..
               HhhhhhhhfjjjF..
               HhhhfFhffffeff.
               HhhhsfhffffeffF
               .hhhjshffffpfRR
               .hjhhhhhhhhhhRr
               ..jhHhhhhhhhmm.
               ...HhhhhhhhhhhY
               ...HhhhoYoTyoYo
               ...hhhhhoLlLlo.
               ...hhhhhhooooo.
               ....hhhhhhhhj..
               .....hhhhhhj...
               .......hhjj....'''),
          R('''.....HHHhhh....
               ...HHHhhhhhhj..
               ..HHhhhhhhhhhj.
               ..HhhhhjhhhhhjJ
               .HHhhhhjhhhhhjJ
               .HhhhjhhhhhhhjJ
               .HhhhjhhhjhhhjJ
               .HhhjhhhhjhhjjJ
               .HhhjhhhhjhhjjJ
               .HhjhhhjhhhjhjJ
               .HhjhhhjhhhjhjJ
               .hhjhhjhhhjhjjJ
               ..hjhhjhhhjhjj.
               ..jjjhjjhjjjj..
               .....jj.jj.....
               ...............
               ...............
               ...............
               ...............''')),
    rest={0: {'l': [(16, 30), (12, 32), (12, 30)]}, 1: {'l': [(23, 29), (22, 31)]}, 2: {'r': [(30, 30), (33, 32), (34, 30)]}}, held={0: [('axe', 'l', 0)], 1: [('back', 'l', 0)], 2: [('axe', 'r', 0)]},
    task=[dict(l=[(16, 30), (14, 33), (18, 34)], r=[(30, 30), (32, 32), (28 - d, 30 + d)], front='r', things=[('stone', 'r', 1)], more=[(16, 29, R('.....444. ....54433 ....54433 tttu54433 uuuU.333.'))], air=[(27, 27, R('Y.y .Y.'))] if d == 2 else [])
          for d in (0, 1, 2, 1)])

WHO['pike'] = dict(
    build='bent', skin='pale', H=('stone', 5), A=('khaki', 4), C=('blue', 1), drop=4, props={'pole': (R('tu Tu tu tu tU tu tu tu tu tu tU tu tu tu tu tu tU tu'), (0, 9)), 'cane': (R('tu Tu tu tu tU tu tu tu tU tu tu tU'), (0, 4))},
    head=(R('''......WWHHhh......
               ....WWHHHHhhj.....
               ...WHHHHHHHhhj....
               ...HHHfHfHHhhj....
               ...HhffffffHhjj...
               .LLHhWWffWWshjj...
               LLllhfefffefshJ...
               LlilLfefffefshJ...
               LliLLpfFFfpsjj....
               .illWWWWWWWWhj....
               .iiLLWfmmfWLlj....
               ..iillLLLLLlii....
               ....iillllii......'''),
          R('''....WWHHhh....
               ..WWHHHHhhh...
               .WWHHHHHHhhh..
               .WHHHHHHHhff..
               WWHHHHHHhffff.
               WHHhHHHhfWWWf.
               WHHhHHhhjffef.
               WHhhHHhjsffeff
               WHhHHhhjsfpfFF
               .HhHHhjsWWWWW.
               .HhHhj.WWWhmm.
               .LLLLLLLWWsff.
               LLlLLLLLLLl...
               LLl.lllLLl....
               .Ll...........'''),
          R('''....WWHHhh....
               ..WWHHHHhhj...
               .WWHHHHHHhhj..
               .WHHHHhHHhhj..
               .WHHhHHHHhhjj.
               .WHHhHHhHhhjj.
               .HHhHHHhHHhjJ.
               .HHhHHhHHhjjJ.
               .HhHHhHHHhjjj.
               .HhHHhHHhjhj..
               ..hHhHHhHjhj..
               ..hhhHhhjLLL..
               ...jjhjjjlLL..
               .........lLL..
               .........lLl..''')),
    over={0: (-4, 0, R('..xffx.. ........ ........ ........ .uuuuuuU'))},
    rest={0: {'r': [(28, 30), (31, 32), (32, 30)]}, 1: {'r': [(22, 30), (27, 33), (32, 33)]}, 2: {'l': [(18, 30), (15, 32), (14, 30)]}}, held={0: [('pole', 'r', 0)], 1: [('cane', 'r', 0)], 2: [('pole', 'l', 0)]},
    faces={'whistle': [(5, 10, R('fmmf')), (3, 5, R('WWffWWf'))]},
    task=[{}, {'down': 1, 'r': [(28, 31), (31, 33), (32, 32)]}, {'down': 1, 'r': [(28, 31), (31, 33), (32, 32)], 'face': 'whistle', 'air': [(35, 16, R('.WW .W. WW.'))]}, {'r': [(28, 30), (31, 32), (32, 31)], 'face': 'whistle', 'air': [(36, 13, R('.WW .W. WW.'))]}])

WHO['morvax'] = dict(
    build='huge', skin='brown', H=('lilac', 4), A=('soot', 3), C=('tile', 1), X=('tile', 3), key={'u': C('tile', 3), 'U': C('tile', 2)}, drop=2,
    head=(R('''.....WWWHHh.....
               ...WWWHHHHhhj...
               ..WWHHHHHHHhhj..
               ..WHHHhHHHHhhj..
               ..WHffffffffhj..
               ..hffffffffssj..
               ..fWWWfffWWWss..
               .ffffeffffefsss.
               .sfffeffffefEsS.
               ..sffffFFffREs..
               ..HWWWWWWWWWHh..
               ..WHHHmmmHHHhh..
               ...HHHHHHHHhh...
               ....hHHHHhhj....
               ......hhhj......'''),
          R('''.....WWWHHhh....
               ...WWHHHHHHhhh..
               ..WWHHHHHHHHhh..
               .WWHHhHHHHHhff..
               .WHHhHHHHHhffff.
               .WHhHHhHHhffffF.
               WWHhHhjhhffWWWW.
               WHWHhjfFfsffffef
               WHhjj.sfsEfffeff
               HWHh...sfREffffFF
               WHhj...WHHWWWWWF.
               .hhj...WHHHHHmm..
               ..hj....HHHHHHH..
               .........hHHHh...
               ...........hj....'''),
          R('''.....WWWHHh.....
               ...WWWHHHHhhj...
               ..WWHHHHHHHhhj..
               ..WHHHHhHHHhhj..
               ..WHHhHHHhHhhj..
               ..WHhHHHHhHhhj..
               ..fHhHHhHHhhjf..
               .ffhHHhhHHhhjsS.
               .sWhHHhHHHhhjhS.
               ..WHhHHhHHhhhj..
               ..WHhHHhHHhHhj..
               ..WHHhHHhHHhhj..
               ..HHhHHhHhHhjj..
               ...HhHHhHhhhj...
               ...hjhHjhhjhj...''')),
    over={0: (-7, 0, R('...Xx.....xX.. ....Xx...xz... .....XxxXz.... ......xz...... .....Xz.zx.... ....Xz...zx... ..............')), 1: (-6, 0, R('........xX.. .......Xz... ......Xz.... .....Xz..... ....Xz...... ...Xz.......')), 2: (-7, 0, R('....Xx..xz.... .....XxXz..... ......xz...... .....Xzzx..... ....Xz..zx.... ...Xz....zx...'))},
    rest={0: {'l': [(15, 28), (14, 31), (20, 34)], 'r': [(31, 28), (32, 31), (26, 34)]}},
    faces={'down': [(4, 7, R('fffffff eeffffe'))]},
    task=[dict(l=[(15, 28), (14, 31), (20, 33 + a)], r=[(31, 28), (32, 31), (26, 33 + b)], face=face, head=(0, h)) for a, b, face, h in ((0, 0, None, 0), (0, 0, 'down', 1), (1, 0, 'down', 1), (0, 1, 'down', 1))])

# ---------------------------------------------------------------- who comes to live here, and who builds
ROWS = '.RRRRr. .RRRRr. ..WWWWw ..WWWWw .RRRRr. RRRRr.. W.W.W..'
WHO['iva'] = dict(
    build='woman', skin='tan', H=('timber', 3), A=('khaki', 3), C=('khaki', 3), drop=2,
    props={'knit': (R('YY...YY Yo...Yo .t...t. .tt.tt. ..t.t.. ..ttt.. '+ROWS), (3, 6)), 'purl': (R('.YY.YY. .Yo.Yo. ..t.t.. ..ttt.. ...t... ..ttt.. '+ROWS), (3, 6))},
    head=(R('''....H..Hh.....
               ...HHhhhh.....
               ..HHhhhhhhhj..
               .HHhhhhhhhhhj.
               .HhhHhhHhhhhj.
               .HhhhhhhhhhhjJ
               .HhHhhHhhHhhjJ
               .HhjfjfjfjjhjJ
               .HhfefffefshjJ
               .HhfefffefshjJ
               .HhpfffffpsjjJ
               .HhffmmmffsjjJ
               .hRRWWRRWWRRjJ
               RRWWRRWWRRWWrr
               .RWWRRWWRRWvr.'''),
          R('''......Hh.H....
               ....HHhhh.....
               ..HHHhhhhhh...
               .HHhhhhhhhhh..
               .Hhhhhhhhhhh..
               HHhhhhhhhhhhh.
               HhhhhhhhhHhhh.
               Hhhjhhhhjffjf.
               Hhhjhhhjjffef.
               Hhhjhhhjsffeff
               Hhhjhhhjsfpff.
               Hhhjhhjjsffmm.
               hhjRRWWRRWWRR.
               .jRRWWRRWWRRW.
               ..RWWRRWWRRW..'''),
          R('''.....Hh.H.....
               ...HHhhhh.....
               ..HHhhhhhhhj..
               .HHhhhhhhhhhj.
               .HhhhhhjhhhhjJ
               .HhhhhhjhhhhjJ
               .HhhhjhhhjhhjJ
               .HhhjhhhhjhhjJ
               .HhhjhhhhjhhjJ
               .HhhjhhhjhhhjJ
               .HhjhhhhjhhjjJ
               .HhjhhjhhjhjjJ
               .hRRWWRRWWRRjJ
               RRWWRRWWRRWWrr
               .RWWRRWWRRWvr.''')),
    rest={0: {'l': [(18, 29), (15, 32), (12, 31)], 'r': [(28, 29), (31, 31), (28, 33)]}, 1: {'r': [(21, 29), (27, 33), (33, 32)]}, 2: {'r': [(28, 29), (31, 32), (34, 31)]}},
    held={0: [('knit', 'l', 0)], 1: [('knit', 'r', 0)], 2: [('knit', 'r', 0)]}, give='r',
    task=[{}, {'things': [('purl', 'l', 0)]}, {'face': 'shut'}, {'things': [('purl', 'l', 0)], 'face': 'shut', 'down': 1}])

WHO['mirelle'] = dict(
    build='woman', skin='brown', H=('soot', 2), A=('thatch', 4), C=('thatch', 4), X=('soot', 3), drop=4, props={'coin': (R('.YY. YyyY YykO .oo.'), (1, 3)), 'eyed': (R('.YYy. YyeyO YyeyO .yoO.'), (3, 4))},
    head=(R('''....XXXxxx....
               ...XxxXxxxz...
               ...XXxxXxxz...
               ...YYYYyyyo...
               ..HHhhhhhhhj..
               .HHhhffffhhjj.
               .HhhffffffhjJ.
               .HhfjjfffjjhJ.
               HhjfefffefsjJ.
               Yojfefffefsjhj
               Hhjpfffffpsjyo
               hhj.ffmmffs.hj
               Yo...ffffs..hj
               Hhj........yo.
               hhj.........hj
               .Yo...........
               .hj...........'''),
          R('''...XXXxxx.....
               ..XxxXxxxz....
               ..XXxxXxxz....
               ..YYYYYyyo....
               .HHhhhhhhhh...
               .HhhhhhhhhfF..
               HHhhhjhhhfff..
               Hhhjhhjhjfjj..
               HhhjhhjjsffefF
               hhjhhjjysffeff
               YojYojj.sfpff.
               HhjHhj...ffmm.
               hhjhhj...sff..
               Yo.Yo.........
               hj.hj.........
               ..............
               ..............'''),
          R('''....XXXxxx....
               ...XxxXxxxz...
               ...XXxxXxxz...
               ...YYYYyyyo...
               ..HHhhhhhhhj..
               .HHhjhhjhhjhj.
               .HhjhhjhhjhhJ.
               .HhjhhjhhjhhJ.
               .YojHhjHhjYoj.
               .HhjYojYojHhj.
               .hhjhhjhhjhhj.
               .YojhhjhhjYoj.
               .HhjYojYojHhj.
               .hj.hhjhhj.hj.
               ....Yo.Yo.....
               ....hj.hj.....
               ..............''')),
    over={0: (-4, 0, R('..YffYy. ...YY...'))},
    rest={0: {'r': [(28, 29), (31, 31), (26, 27)]}, 1: {'r': [(21, 29), (26, 32), (30, 30)]}}, held={0: [('eyed', 'r', 0)], 1: [('coin', 'r', 0)]}, give='l', gives='coin',
    task=[{}, *({'r': [(28, 29), (31, 31), (31, 28)], 'things': [('coin', 'r', 0)], 'face': face, 'air': air} for face, air in ((None, [(34, 21, R('.W. WWW .W.'))]), ('shut', []))), {}])

PLATES = (R('.LLLLLl. ..WWWWW. rrRRRRrr .WWWWWv. yyYYYYoo ...yy...'), (3, 6))
WHO['jory'] = dict(
    build='man', skin='tan', H=('hair', 2), A=('flame', 3), C=('red', 1), X=('red', 2), props={'plates': PLATES},
    head=(R('''....HHHhhh....
               ..HHHhhhhhhj..
               .HHhhhhhhhhhjj
               .HhhhhhhhhhhhJ
               .HhhhffffffhJ.
               .hhffffffffsj.
               .hhjjfffjjsjj.
               FffefffefssFf.
               sffefffefsssS.
               .hhpfffffphj..
               .hhSffffSshj..
               ..hhhmmhhhj...
               ...hhhhhjj....'''),
          R('''...HHHhhh.....
               ..HHHhhhhhh...
               .HHhhhhhhhhhh.
               .Hhhhhhhhhhhh.
               .Hhhhhhhffff..
               .hhhhhhffffff.
               .hhhjhjfffjj..
               .hhjFfsfffef..
               ..hjsfsfffefF.
               ...hhhsffpfff.
               ....hhhhffff..
               .....hhhmmm...
               ......hhhj....'''),
          R('''....HHHhhh....
               ..HHHhhhhhhj..
               .HHhhhhhhhhj..
               .HhhhhhhhhhjJ.
               .HhhhjhhhhhjJ.
               .hhhhhhhjhhjj.
               .hhjhhhhhhjjj.
               FhhhhjhhhhjjF.
               sjhhhhhhjjjjS.
               ..jhhjhhjjj...
               ...jjjjjjj....
               ...ssssss.....
               ....sssss.....''')),
    over={0: (-4, 0, R('AAXffxab AaXxxxab Aa.xx.ab'))},
    rest={0: {'r': [(29, 29), (32, 30), (32, 26)]}, 1: {'r': [(21, 29), (26, 33), (33, 32)]}, 2: {'l': [(17, 29), (14, 30), (14, 26)]}}, held={0: [('plates', 'r', 0)], 1: [('plates', 'r', 0)], 2: [('plates', 'l', 0)]}, give='l',
    faces={'call': [(4, 10, R('mmmm')), (4, 11, R('mmmm'))]},
    task=[{}, {'l': [(17, 29), (15, 28), (17, 25)], 'face': 'call'}, {'l': [(17, 29), (15, 28), (17, 25)], 'face': 'call', 'r': [(29, 29), (32, 30), (33, 26)], 'air': [(11, 23, R('.W W. .W'))]}, {'r': [(29, 29), (32, 30), (31, 26)], 'l': [(17, 29), (15, 28), (17, 25)]}])

WHO['joss'] = dict(
    build='man', skin='fair', H=('timber', 3), A=('leaf', 5), C=('timber', 3), props={'mallet': (R('TTTTt ttttu uuuuU ..t.. ..t.. ..u.. ..u..'), (2, 6))},
    head=(R('''.......hh....
               ....HHHh.....
               ..HHHhhhhhj..
               .HHhhhhhhhhj.
               .HhhhjhhjhhjJ
               .hhffffffhhj.
               .hfffffffsjj.
               FffefffefssFf
               sffefffefsssS
               .spfffffpsss.
               ..fffmmsfss..
               ...sffffss...'''),
          R('''......hh.....
               ....HHHhh....
               ..HHHhhhhhh..
               .HHhhhhhhhhh.
               .Hhhhhhhhhff.
               .hhhhhhhffff.
               .hhhjhjfffff.
               .hjhFfsfffeff
               ..jjsfsfffefF
               ....sssffpff.
               .....ssffmm..
               ......ssff...'''),
          R('''.....hh......
               ....HHHhh....
               ..HHHhhhhhj..
               .HHhhhhhhhhj.
               .HhhhhhhhhhjJ
               .hhhhjhhhhhj.
               .hhhhhhhjhjj.
               FhhjhhhhhjjjF
               sjhhhhjhhjjjS
               ..jhhhhhjjj..
               ...ssssssS...
               ....sssss....''')),
    over={0: (-4, 0, R('..gffg.. ........ ....Yy.. .... ')), },
    held={0: [('mallet', 'r', 0)], 1: [('mallet', 'r', 0)]}, rest={0: {'r': [(29, 29), (31, 30), (31, 27)]}, 1: {'r': [(21, 29), (26, 33), (32, 33)]}},
    task=[{}, {'r': [(29, 29), (32, 28), (32, 23)]}, {'r': [(29, 30), (31, 32), (30, 32)], 'down': 1, 'face': 'shut', 'air': [(35, 27, R('Y.Y .Y.'))]}, {'r': [(29, 29), (31, 30), (31, 28)]}])

WHO['dorran'] = dict(
    build='man', skin='brown', H=('tile', 2), A=('stone', 2), C=('stone', 1), X=('leaf', 5), props={'level': (R('YYYYYXXXyyyyoo YYYYYWxXyyyyoo ooooooooooooOO'), (7, -4)), 'up': (R('YYYYYXXXyyyyoo YYYYYWxXyyyyoo ooooooooooooOO'), (7, -1)), 'level_s': (R('YYYXXyyoo YYYWxyyoo oooooooOO'), (2, 1))},
    head=(R('''....HhHHhj....
               ..HHhHhhHhhj..
               .HhHhjHhjHhhj.
               HhjHhhjHhhjHhj
               HjHhffffffjHhj
               hjhfffffffsjhJ
               .jfjjfffjjsj.J
               .FfefffffffssF
               .sfeffffeefssS
               ..spfffffpsy..
               ...fffmmsfsy..
               ....sffffss...'''),
          R('''...HhHHhh.....
               ..HHhHhhHhh...
               .HhHhjHhhHhh..
               HhjHhhjHhhfff.
               HjHhhjHhjffff.
               hjhjHhjHjfjjf.
               .j.jhFfsffefff
               ...j.sfsffefff
               ....jyssffpff.
               .....yssfffmm.
               ......ssffff..
               ..............'''),
          R('''...HhHHhh.....
               ..HHhHhhHhhj..
               .HhHhjHhjHhhj.
               HhjHhhjHhhjHhj
               HjHhhjHhhjHhhj
               hjhhjHhhjHhhjJ
               .jHhjHhjHhjHj.
               FhjHhhjHhhjhjF
               shjhjHhjhjhjjS
               .j.jhjhhj.j...
               ....ssssss....
               ....ssssss....''')),
    held={0: [('level', 'c', 0)], 1: [('level_s', 'r', 0)]}, rest={0: {'l': [(17, 29), (16, 32), (17, 33)], 'r': [(29, 29), (30, 32), (30, 33)]}, 1: {'r': [(21, 29), (25, 33), (29, 33)]}}, give='l',
    task=[{}, *({'things': [('up', 'c', 0)], 'l': [(17, 29), (15, 32), (17, 30)], 'r': [(29, 29), (31, 32), (30, 30)], 'head': (dx, 0)} for dx in (0, -1)), {}])

WHO['mason_pell'] = dict(
    build='man', skin='fair', H=('soot', 3), A=('stone', 3), C=('stone', 1), X=('plaster', 5), props={'trowel': (R('...5.. ..554. .5544. 555443 .5443. ...t.. ...u..'), (3, 5)), 'mortar': (R('.WWw.. .5WWv. .5544. 555443 .5443. ...t.. ...u..'), (3, 5))},
    head=(R('''.......Xx.......
               .....XXXxxz.....
               ....XXXuxxxz....
               ...XX3uuu3xxz...
               ..XX33uxu33xxz..
               ..zzzzzzzzzzzz..
               ...HhffffffhhJ..
               ...hhjjffjjshj..
               ..FffefffefssfF.
               ..sffefffefsssS.
               ....pfffffpsj...
               ....fffmmuuuu...
               .....sffffsUUu..'''),
          R('''.......Xx.......
               .....XXXxxz.....
               ....XXXxxuxz....
               ...XXX33uuuxz...
               ..XXX333uxu3xz..
               ..zzzzzzzzzzzz..
               ...HhhhhhfffF...
               ...hhhhhffjjf...
               ...hhjFfsffeff..
               ...hjjsfsffefff.
               ....jjssfffpff..
               .....jssfffmuuuu
               .......ssffff.Uu'''),
          R('''.......Xx.......
               .....XXXxxz.....
               ....XXXxxxxz....
               ...XXXxxxxxxz...
               ..XXXXxxxxxxxz..
               ..zzzzzzzzzzzz..
               ...HhhhhhhhhJ...
               ...hhhjhhjhhj...
               ..FhhhhhhhhjjF..
               ..shhjhhjhhjjS..
               ....jhhjhjjj....
               ....ssssssss....
               .....ssssss.....''')),
    over={0: (-4, 0, R('..XffX.. .....W.. .W...... ......W. ........')), 2: (-4, 0, R('........ .W...W.. ........ ...W....'))},
    rest={0: {'l': [(17, 29), (15, 31), (15, 29)]}, 1: {'r': [(21, 29), (26, 33), (32, 33)]}, 2: {'r': [(29, 29), (31, 31), (31, 29)]}}, held={0: [('mortar', 'l', 0)], 1: [('trowel', 'r', 0)], 2: [('trowel', 'r', 0)]},
    task=[{'air': [(35, 26, R('W'))]}, {'things': [('trowel', 'l', 0)], 'l': [(17, 29), (15, 30), (15, 27)], 'more': [(14, 17, R('.Ww wWv'))], 'air': [(35, 23, R('WW WW'))]},
          {'things': [('trowel', 'l', 0)], 'l': [(17, 29), (15, 30), (15, 28)], 'more': [(14, 14, R('wW. Wwv'))], 'air': [(36, 19, R('.WW WWW'))]}, {'things': [('mortar', 'l', 0)], 'down': 1, 'l': [(17, 30), (15, 32), (15, 30)]}])

WHO['ilka'] = dict(
    build='woman', skin='fair', H=('thatch', 5), A=('petal', 3), C=('timber', 3), X=('red', 3), props={'thumb': (R('.WW. WwWw WWww .wv. .ff.'), (1, 4))},
    head=(R('''.....Xx.Xx....
               ....XxxzxxZ...
               ...XXxxZxxxz..
               ..XXxxxxxxxxz.
               .XXxxxxxxxxxz.
               .XHHhhHhhHhxz.
               .xHhhffhffhhz.
               .Hhfefffefshj.
               .Hhfefffefshj.
               .hhpfffffpsjj.
               .hj.f44445s.j.
               ....s5.4.4....'''),
          R('''..Xx..........
               .XxxXXxxx.....
               ..xzXxxxxxx...
               ..XXxxxxxxxx..
               .XXxxxxxxxxx..
               .XxxxHHhhhhhh.
               .xxHHhhhhhfff.
               .HhhhhhjffffF.
               .Hhhjhhjsffeff
               .hhjhhjjsfpfff
               ..hjj.j.sff44.
               ........sfff.4'''),
          R('''....Xx..Xx....
               ....xXxzxz....
               ...XXxxxxxxz..
               ..XXxxxxxxxxz.
               .XXxxxxxxxxxz.
               .XxxxxxxxxxxzZ
               .HHhhhhhhhhhj.
               .HhhjhhhhjhhjJ
               .HhhjhhhjhhjjJ
               .hhjhhhjhhhjj.
               .hj.jssssj.jj.
               ....ssssss....''')),
    over={0: (-4, 0, R('.uffffu. .uWffWu. .cccccc. .cccccc. .cccccd.')), 1: (-3, 0, R('..uff.. ..ucc.. .ccccc. .ccccc. .ccccc.')), 2: (-4, 0, R('.u....u. ..u..u.. .cccccc. .cccccc. .cccccd.'))},
    rest={0: {'l': [(18, 29), (15, 31), (15, 29)]}, 1: {'r': [(21, 29), (26, 32), (30, 31)]}, 2: {'r': [(28, 29), (31, 31), (31, 29)]}}, held={0: [('thumb', 'l', 1)], 1: [('thumb', 'r', 1)], 2: [('thumb', 'r', 1)]},
    task=[{}, {'l': [(18, 29), (15, 30), (15, 27)]}, {'l': [(18, 29), (15, 30), (15, 26)], 'head': (1, 0)}, {'l': [(18, 29), (15, 30), (15, 27)], 'head': (1, 0)}])

# ---------------------------------------------------------------- the road and the market
LUTE = R('.............WWw ............uUw. ...........uU... ..YYYY....uU.... .YYYYYYy.uU..... YYYyyyyyuU...... YYyKKyyuU....... YYyKKyooo....... .YyyyFfoo....... .oyyyffo........ ..ooooo.........')
LUTE_UP = R('.............WWw ............uUw. ...........uU... ..YYYY....uU.... .YYYYYYy.uU..... YYYyyFfyuU...... YYyKKffuU....... YYyKKyooo....... .Yyyyyyoo....... .oyyyyyo........ ..ooooo.........')
WHO['loras'] = dict(
    build='man', skin='fair', H=('timber', 3), A=('wine', 2), C=('lilac', 0), X=('wine', 2), props={'lute': (LUTE, (11, 4)), 'side': (LUTE, (6, 7)), 'up': (LUTE_UP, (11, 4))},
    head=((0, R('''WW...............
                   .WWw..XXxx.......
                   ..WWwXxxxxxzz....
                   ...wvXxxxxxxzz...
                   ....XXxxxxxxxz...
                   ...Xxxxxxxxxxzz..
                   ...zzzzzzzzzzzz..
                   ..HhhffffffshjJ..
                   ..HhjjfffjjshjJ..
                   ..HhfffffffshjJ..
                   ..HheefffeeshjJ..
                   ..hhpfffffpsjj...
                   ..hjlffffffsjj...
                   ...jjlfmmffsj....
                   .....ssffss......''')),
          (0, R('''..WWw............
                   ...WWwXXxxx......
                   ....wXxxxxxxz....
                   ...XXxxxxxxxxz...
                   ..Xxxxxxxxxxxzz..
                   ..zzzzzzzzzzzzz..
                   ..HHhhhhhjffff...
                   ..HhhhhhjfffjjF..
                   ..HhhjhhjsfffffF.
                   ..HhjhhhjsffeefF.
                   ..hhjhhjjsfpfff..
                   ..hjhhjj.sffff...
                   ...jjj...sffmm...
                   ..........sff....''')),
          (0, R('''.............WW..
                   ......XXxx..WWw..
                   ....XXxxxxzwWw...
                   ...XXxxxxxxvw....
                   ...Xxxxxxxxxz....
                   ..XXxxxxxxxxzz...
                   ..zzzzzzzzzzzz...
                   ..HHhhhhhhhhjJ...
                   ..HhhjhhhjhhjJ...
                   ..HhhjhhhjhhjJ...
                   ..HhjhhhhjhhjJ...
                   ..HhjhhjhhjhjJ...
                   ..hhjhhjhhjjjJ...
                   ...jjhjjhjjjj....
                   .....ssssss......'''))),
    over={0: (-4, 0, R('..WffW.. ...WW...'))},
    rest={0: {'l': [(17, 29), (15, 32), (18, 35)], 'r': [(29, 29), (31, 32), (27, 31)]}, 1: {'r': [(21, 29), (21, 32), (24, 34)]}}, held={0: [('lute', 'r', 1)], 1: [('side', 'r', 1)]}, give='l',
    faces={'sing': [(5, 12, R('fmmmf')), (5, 13, R('.mmm.'))]},
    task=[{'things': [('up', 'r', 1)], 'air': [(10, 17, R('.WW .W. WW.'))]}, {'face': 'sing', 'air': [(9, 14, R('.WW .W. WW.'))]},
          {'things': [('up', 'r', 1)], 'face': 'sing', 'head': (-1, 0), 'air': [(8, 11, R('.WW .W. WW.')), (11, 20, R('WWW W.W W.W'))]}, {'head': (-1, 0), 'air': [(10, 17, R('WWW W.W W.W'))]}])

HOOD = R('''.........WWw...
                   .....XXx..WWw..
                   ...XXXxxxx.Ww..
                   ..XXxxxxxxxwv..
                   ..XxxxxxxxxxzZ.
                   .XXxxzzzzzxxzZ.
                   .XxxzhhhhhjzxzZ
                   .XxzhhffffhjzzZ
                   .XxzhfjfjffjzzZ
                   .XxzfefffefsjzZ
                   .XxzfefffefsjzZ
                   .Xxzpfffffpszz.
                   ..xxzffmmffszZ.
                   ...xzzssssszZ..''')
WHO['wren'] = dict(
    build='man', skin='fair', H=('timber', 3), A=('leaf', 4), C=('timber', 2), X=('leaf', 4), props={'carrot': (R('gG.g .gg. .yO. .yO. ..O.'), (1, 3))},
    head=((0, HOOD),
          (0, R('''....WWw........
                   ...WWwXXxx.....
                   ...wXXXxxxxx...
                   ..vXXxxxxxxxx..
                   ..XXxxxxxxxzz..
                   .XXxxxxxxxzhhh.
                   .Xxxxxxxxzhhff.
                   .XxxxxxxxzhffjF
                   .Xxxxxxxzzjffef
                   .Xxxxxxxzzsffeff
                   .xxxxxxxzzsfpff
                   ..xxxxxxzzsfmm.
                   ...xxxxxxzsff..''')),
          (0, R('''....wWW........
                   ...wWW.XXx.....
                   ...wWXXxxxx....
                   ...vXXxxxxxxz..
                   ..XXxxxxxxxxzZ.
                   ..XxxxxxxxxxzZ.
                   .XXxxxxzxxxxzZZ
                   .XxxxxxzxxxxxzZ
                   .XxxxxxxxxxxxzZ
                   .XxxxxzxxxxxxzZ
                   .XxxxxzxxxxxzzZ
                   .xxxxxxxxxxxzzZ
                   ..xxxxxxxxxzzZ.
                   ...zzzzzzzzzZ..'''))),
    over={0: (-4, 0, R('...55... ..A43b..'))},
    rest={0: {'r': [(29, 29), (31, 32), (32, 30)]}, 1: {'r': [(21, 29), (25, 32), (30, 31)]}}, held={0: [('carrot', 'r', 0)], 1: [('carrot', 'r', 0)]}, give='l', gives='carrot',
    task=[{}, {'r': [(29, 29), (32, 30), (33, 26)]}, {'r': [(29, 29), (32, 29), (34, 25)], 'head': (1, 0)}, {'r': [(29, 29), (32, 30), (33, 26)], 'face': 'shut'}])

WHO['brenna'] = dict(
    build='woman', skin='brown', H=('stone', 4), A=('blue', 3), C=('blue', 3), X=('plaster', 5), props={'fish': (R('.....rrrr........ ..RRRRRRRrr....rr .RRRRRRRRRRrr.rr. RkWRPRPRPRPRrrrr. RRRPRPRPRPrrrrrr. .WWWWWWWwwrrr.rr. ...FFf...FFf...rr'), (13, 5)),
           'fish2': (R('.....rrrr.....rr. ..RRRRRRRrr..rr.. .RRRRRRRRRRrrrr.. RkWRPRPRPRPRrrr.. RRRPRPRPRPrrrrrr. .WWWWWWWwwrrr..rr ...FFf...FFf.....'), (13, 5)), 'hung': (R('rr.rr .rrr. ..r.. .Rrr. RRPrr RPRrr RRPrW RkRWW .RRW.'), (2, 1))},
    head=(R('''.....HHh......
               ....HhhhjLL...
               ....lLlllLl...
               ...HHHhhhhj...
               ..HHhhhhhhhj..
               .HHhhffffhhjj.
               .HhffffffffjJ.
               .Hhjjjffjjjsj.
               FffefffefssfF.
               yffefffefsssy.
               ..sfpfffppsj..
               ...ffmmmmfs...
               ...sffffffss..
               ....ssffss....'''),
          R('''.HHh..........
               HhhhjLL.......
               HhhjjlLl......
               .jjHHHhhhhh...
               ..HHhhhhhhhh..
               .HHhhhhhhhff..
               .Hhhhhhhffff..
               .Hhhhjhffjjj..
               .hhjhFfsfffeff
               ..hjjsysfffefff
               ...jjssffppff.
               .....ssffffmm.
               ......sffffff.
               .......ssfff..'''),
          R('''.....HHh......
               ....HhhhjLL...
               ....lLlllLl...
               ...HHHhhhhj...
               ..HHhhhhhhhj..
               .HHhhhhhhhhjj.
               .HhhhjhhjhhjJ.
               .HhhjhhhhjhjJ.
               FhhhjhhhhjhjF.
               yhhjhhjhhhjjy.
               ..hjhhjhhjjj..
               ...jssssssj...
               ....ssssss....
               .....ssss.....''')),
    over={0: (-4, 0, R('.WWffWw. ..WWWw..'))},
    low={0: (-4, 5, R('.WWWWww. .WWWWww. .WWWWww. WWWWWwwv'))},
    rest={0: {'l': [(18, 29), (15, 32), (18, 34)], 'r': [(28, 29), (31, 32), (28, 34)]}, 1: {'r': [(21, 29), (25, 32), (30, 30)]}}, held={0: [('fish', 'r', 1)], 1: [('hung', 'r', 0)]}, give='l',
    faces={'hush': [(5, 11, R('fmmf')), (4, 12, R('ffffff'))]},
    task=[{}, {'things': [('fish2', 'r', 1)]}, {'face': 'hush'}, {'things': [('fish2', 'r', 1)], 'face': 'hush'}])

WHO['tove'] = dict(
    build='woman', skin='pale', H=('thatch', 5), A=('tile', 3), C=('tile', 3), X=('timber', 3), drop=5,
    head=(R('''....HHHhh......
               ..HHHhhhhhj....
               .HHhhjhhhhhj...
               .HhhjffjhhhjJ..
               HHhjffffjhhjj..
               HhjffffffjhjJ..
               Hhfefffefshjj..
               Hhfefffefshjj..
               HHpffPffpsjhj..
               hHjffmmffsjhj..
               HhRRLLYYrrIIhj.
               hHRRLLYYrrIIhj.
               Hh.........hj..
               RR.........rr..
               Hh.........hj..'''),
          R('''....HHHhh....
               ..HHHhhhhhh..
               .HHhhhhhhhhh.
               .HhhhhhhhhfF.
               HHhhhhhhhfff.
               Hhhhjhhjffff.
               HhhjhhjjffeffF
               HhhhHhjjsfefff
               hhjhHhjsffpPf.
               .hj.hHj.sffmm.
               .RRLLYYrrIIRR.
               .RRLLYYrrIIR..
               ...Hhj........
               ...RRr........
               ...Hhj........'''),
          R('''....HHHhh....
               ..HHHhjhhhj..
               .HHhhhjhhhhj.
               .HhhhhjhhhhjJ
               HHhhhjhhhhhjJ
               HhhhhjhhhhhjJ
               HhhjhhjhhjhjJ
               HhhjhhjhhjhjJ
               hHhjhhjhhjhhj
               Hhj.jhjhj.hhj
               hHRRLLYYrrIhj
               HhRRLLYYrrIhj
               Hh.........hj
               RR.........rr
               Hh.........hj''')),
    props={'monkey': (R('..uuuu... .uuuuuU.. FuffffUF. fufkfkUf. .uffffU.. ..UffU... .uuuuU.U. uuUuuUU.U .FuuuU..U ..uuUUUU.'), (3, 10)),
           'nibble': (R('..uuuu... .uuuuuU.. FuffffUF. fufkfkUf. .uYyffU.. .uFfFU... .uuuuU.U. .uUuuUU.U ..uuuU..U ..uuUUUU.'), (3, 10)), 'reach': (R('..uuuu... .uuuuuU.. FuffffUF. fufkfkUf. .uffffU.. ..UffU... uuuuuU.U. F.UuuUU.U ..uuuU..U ..uuUUUU.'), (3, 10)),
           'away': (R('...uuuu.. ..uuuuuU. .FuuuuuUF .uuuuuuUU ..uuuuuU. ...UuuU.. .U.uuuuU. U.UUuuuUU U..uuuuU. .UUUUuu..'), (5, 10)), 'nut': (R('Yy yo'), (0, 1))},
    rest={0: {'l': [(18, 29), (15, 31), (12, 30)]}, 1: {'r': [(21, 29), (27, 33), (34, 33)]}, 2: {'r': [(28, 29), (31, 31), (34, 30)]}}, held={0: [('monkey', 'l', 0)], 1: [('monkey', 'r', 0)], 2: [('away', 'r', 0)]}, give='r', gives='nut',
    task=[{}, {'things': [('reach', 'l', 0), ('nut', 'r', 1)], 'r': [(28, 29), (27, 32), (20, 31)]}, {'things': [('nibble', 'l', 0)]}, {'things': [('nibble', 'l', 0)], 'face': 'shut'}])

WHO['odette'] = dict(
    build='stout_robe', skin='fair', H=('tile', 3), A=('petal', 2), C=('blue', 3), X=('thatch', 5), props={'loaf': (R('.oTTTTo.. oTuTTuTTo tTTuTTuTu uttttttuU .uuuuuU..'), (4, 2)), 'loaf_c': (R('.oTTTTTo.. oTuTTuTTuo tTTuTTuTTu uttttttttU .uuuuuuU..'), (5, -3))},
    head=(R('''....Thh.hhT....
               ...Hhhj.Hhhj...
               ..THhhTTHhhjT..
               .HhhTHhhjThhhj.
               .HhhjHhhjHhhjJ.
               .ThjffffffjhjT.
               .HhfffffffffhjJ
               .hhfjjffffjjsjj
               ..hfefffefsssj.
               ..ffefffefsss..
               ..fffffffppss..
               ..sfffmmfpss...
               ...sfffffss....'''),
          R('''....ThhThh.....
               ...HhhjHhhj....
               ..THhhTHhhjTh..
               .HhhTHhhjThhhj.
               .HhhjHhhjHhhf..
               .ThhTHhhjTffff.
               .Hhhjhhjjfffff.
               .hhhjFfsffjjff.
               ..jhjsfsfffeff.
               ....sssffffefff
               .....ssffpWWff.
               ......ssfffmm..
               .......ssfff...'''),
          R('''....Thh.hhT....
               ...Hhhj.Hhhj...
               ..THhhTTHhhjT..
               .HhhTHhhjThhhj.
               .HhhjHhhjHhhjJ.
               .ThhTHhhjThhjT.
               .HhhjHhhjHhhjJ.
               .HhhjHhhjHhhjJ.
               .ThhTHhhjThhjT.
               ..fhjjhhjjhjs..
               ...jjssssssj...
               ....sssssss....
               ....ssssss.....''')),
    over={0: (-6, 0, R('...WWffWw... ..WLLWWLLw.. ..WLLWWLLw.. ..WLLWWLLw..'))}, low={0: (-4, 6, R('.WLLWWL. .WLLWWL. WWLLWWLl'))},
    rest={0: {'l': [(16, 30), (15, 33), (19, 34)], 'r': [(30, 30), (31, 33), (27, 34)]}, 1: {'r': [(21, 29), (24, 32), (29, 32)]}}, held={0: [('loaf_c', 'c', 0)], 1: [('loaf', 'r', 0)]}, give='l',
    faces={'yawn': [(3, 8, R('fffffff eefffee')), (6, 11, R('mmm')), (6, 12, R('mmm'))], 'smell': [(3, 8, R('fffffff eefffee'))]},
    task=[{}, {'face': 'smell', 'head': (0, 1), 'air': [(30, 26, R('v. .v v.'))]}, {'face': 'smell', 'head': (0, 1), 'air': [(30, 25, R('.v v. .v'))]}, {'face': 'yawn'}])

WHO['ferrol'] = dict(
    build='man', skin='fair', H=('lilac', 4), A=('petal', 1), C=('soot', 3), X=('lilac', 4), line='A',
    props={'glass': (R('.oYYYo. YLLLLly YLLLLly YLLLlly YlLllly .oyyyo. ...t... ...t... ...u...'), (3, 7))},
    head=(R('''.....FFFff.....
               ...FFFffffff...
               H.FFffffffffsh.
               HHFfffffffffhhj
               HhHffffffffshhj
               .HHhfffffffhhj.
               HhhWWWffWWWshhj
               .Hhfefffefssjj.
               ..ffefffefsss..
               ...pffFffpss...
               ...sfsmmsfss...
               ....sffffss....'''),
          R('''.....FFFff....
               ...FFFffffff..
               ..FFfffffffff.
               ..HHhffffffff.
               .HHhhhfffffff.
               HHhhhhhffWWWf.
               HhhhhFfsffeff.
               .hhhhsfsffefff
               ..hhjssffpfffF
               ....jsssfffff.
               ......ssffmm..
               .......ssff...'''),
          R('''.....FFFff.....
               ...FFFffffff...
               H.FFffffffffsh.
               HHFfffffffffhhj
               HhHffffffffshhj
               .HHhhffffhhhhj.
               HhHhhhhhhhhhhhj
               .HhhHhhhHhhjjj.
               ..fhhjhhhjhjs..
               ...jhhjhhjjj...
               ...ssssssssS...
               ....sssssss....''')),
    over={0: (-4, 0, R('.AWffWa. .AaWWab. ..Y.....'))},
    rest={0: {'r': [(29, 29), (32, 32), (33, 30)]}, 1: {'r': [(21, 29), (27, 32), (32, 30)]}}, held={0: [('glass', 'r', 0)], 1: [('glass', 'r', 0)]}, give='l',
    task=[{}, {'r': [(29, 29), (33, 31), (31, 28)], 'front': 'r'}, *({'r': [(29, 29), (32, 31), (29, 28)], 'front': 'r', 'things': [('glass', 'r', 0)], 'head': (dx, 0)} for dx in (0, 1))])

WHO['sabra'] = dict(
    build='woman', skin='brown', H=('soot', 3), A=('hair', 2), C=('hair', 2), props={'chili': (R('..n .nR .Rr Rr. r..'), (1, 4))},
    head=(R('''....HHhHhh.....
               ..HHhHhhWWhj...
               .HhHhhhhhWWhhj.
               HHhhHhhhhjWhhhj
               HhHhhffffjWWhjj
               HhhhffffffjWhhj
               hHhjjfffjjsWhjJ
               HhhfefffefsjhhJ
               RhhfefffefshjhJ
               rRhjpfffffpsjjj
               .rjhffmmffsjhj.
               ..jj.ffffs.jj..'''),
          R('''....HHhHhh.....
               ..HHhHhhhWWh...
               .HhHhhhhhhWWh..
               HHhhHhhhhhhWWh.
               HhHhhhhhhhjfW..
               HhhhHhhhhjfffF.
               hHhhhhhhhjfjjf.
               HhhHhhhjFsffeff
               HhhhhhhRsfffefF
               hhjhhhjrRssfpff
               .hhjhjj.rssffm.
               ..jj.j....sff..'''),
          R('''....HHhHhh.....
               ..HHhHhhhhhj...
               .HhHhhhHhhhhhj.
               HHhhHhhhhhHhhhj
               HhHhhhhHhhhhhjj
               HhhhHhhhhhhhhhj
               hHhhhhhHhhHhhjJ
               HhhHhhhhhhhhhhJ
               HhhhhhHhhhhhjhJ
               hhjhhhhhhjhhjjj
               .hhjhhjhhhjjhj.
               ..jj.jjjj..jj..''')),
    over={0: (-4, 0, R('..YffY.. ..fYYf.. ........'))},
    rest={0: {'r': [(28, 29), (31, 31), (32, 29)]}, 1: {'r': [(21, 29), (26, 32), (30, 31)]}}, held={0: [('chili', 'r', 0)], 1: [('chili', 'r', 0)]}, give='l', gives='chili',
    task=[{}, {'r': [(28, 29), (31, 30), (32, 27)], 'air': [(34, 19, R('.E. EP.'))]}, {'r': [(28, 29), (31, 30), (32, 27)], 'air': [(34, 15, R('.R. RE. .ER EP. .E.'))], 'face': 'shut'}, {'r': [(28, 29), (31, 31), (32, 29)], 'air': [(35, 13, R('.E. EPE .E.'))]}])

HATS = R('''.....XWXx..WW..
            ....XWWXWxWWw..
            ...KMMMMMMK....
            ...LWWLWWLl....
            ..RRRRRRrrrq...
            Y.gggggggnnN...
            oY44444433322..
            ..TTTTTTTttu...
            ..rrrrrrrrqq...
            TTTTTTTtttttuu.
            ..54hhhhhhj33..
            ..5hhffffhhj3..
            .Fffefffefsssf.
            .sffefffefsssS.
            ...pfFFffps....
            ...fWWWWWWs....
            ....sffffs.....''')
WHO['gil'] = dict(
    build='man', skin='tan', H=('stone', 3), A=('water', 3), C=('timber', 3), X=('lilac', 3),
    props={'jelly': (R('..Xx.. .XXxx. .WkxkZ XXxxxZ XxxxzZ tTTTtu'), (2, 6)), 'jelly2': (R('...Xx. ..XXxx .WkxkZ XXxxxZ XxxxzZ tTTTtu'), (2, 6))},
    head=(HATS,
          R('''.....XWXx......
               .WW.XWWXWx.....
               .Ww.MMMMMMK....
               ...LWWLWWLl....
               ..RRRRRRrrrq...
               Y.gggggggnnN...
               oY44444433322..
               ..TTTTTTTttu...
               ..rrrrrrrrqq...
               TTTTTTTtttttuu.
               ..5544hhhfff...
               ..544hFfsffef..
               ..344hsfsffefF.
               ...33hssffpfff.
               ....2jsffWWWW..
               ......ssffff...
               ...............'''),
          R('''.WW...XWXx.....
               .WWwXWWXWXx....
               ...KMMMMMMK....
               ...LWWLWWLl....
               ..RRRRRRrrrq...
               ..gggggggnnN.Y.
               ..44444433322Yo
               ..TTTTTTTttu...
               ..rrrrrrrrqq...
               TTTTTTTtttttuu.
               ..5544443333...
               ..5444343333...
               .Ff44344333sf..
               .sf43343332sS..
               ...333333322...
               ....sssssss....
               ....ssssss.....''')),
    heads={'left': tipped(HATS, 5, -1), 'right': tipped(HATS, 5, 1)},
    over={0: (-4, 0, R('.YYyyYo. ..YyYo..')), 1: (-3, 0, R('.YYyyo.')), 2: (-4, 0, R('.YYyyYo.'))},
    rest={0: {'r': [(29, 29), (32, 32), (33, 30)]}, 1: {'r': [(21, 29), (27, 33), (33, 32)]}, 2: {'l': [(17, 29), (14, 32), (13, 30)]}},
    held={0: [('jelly', 'r', 0)], 1: [('jelly', 'r', 0)], 2: [('jelly', 'l', 0)]}, give='l',
    task=[{'face': 'left', 'things': [('jelly2', 'r', 0)]}, {}, {'face': 'right', 'l': [(17, 29), (14, 27), (14, 22)]}, {'l': [(17, 29), (14, 27), (14, 22)], 'things': [('jelly2', 'r', 0)]}])

WHEEL = R('''....uuuuu....
             ..uuTTTTtuu..
             .uTt..t.uttu.
             .uT...t...tu.
             uTu...t...utU
             uT....t....tU
             uTtttt5ttttuU
             uT....t....tU
             uTu...t...utU
             .ut...t...uU.
             .uut..t.uuuU.
             ..UuutttuUU..
             ....UUUUU....''')
WHEEL2 = R('''....uuuuu....
              ..uuTTTTtuu..
              .uTt....uttu.
              .uTtt..tt.tu.
              uT..tt.t...tU
              uT...ttt...tU
              uT....5....tU
              uT...ttt...tU
              uT..tt.tt..tU
              .ut.t...ttuU.
              .uut....uuuU.
              ..UuutttuUU..
              ....UUUUU....''')
WHO['dunstan'] = dict(
    build='stout', skin='fair', H=('tile', 3), A=('khaki', 3), C=('timber', 3), props={'wheel': (WHEEL, (11, 6)), 'wheel_r': (WHEEL, (1, 6)), 'wheel2': (WHEEL2, (11, 6)), 'wheel2_r': (WHEEL2, (1, 6))}, rolls={'wheel': 'wheel2', 'wheel_r': 'wheel2_r'},
    head=(R('''....HHHhgn....
               ..HHHhhhhng...
               .HHhhhhhhhhj..
               .HhhffffMhhj..
               HHhffffMMMhjJ.
               Hhhjjjffjjjhj.
               FffefffMWeMMK.
               sffefffMWeMKK.
               .hfpffFFMMMj..
               .hhffffmmMhj..
               ..hhhfffMhj...
               ...hhhhhhj....'''),
          R('''....HHHhhg....
               ..HHHhhhhgn...
               .HHhhhhhhhhh..
               .Hhhhhhhhhff..
               HHhhhhhhffff..
               Hhhhhhhffjjj..
               hhhjhFfsffWe..
               .hhjhsfMMfWeM.
               ..hhjjsMMMffff
               ...hhhhhMffmm.
               ....hhhhhhff..
               .....hhhhhj...'''),
          R('''.....ghHHh....
               ...nghhhhhj...
               ..HHhhhhhhhj..
               ..Hhhhhhhhhj..
               .HHhhhhhhhhjJ.
               .Hhhhjhhhhhjj.
               .fhhjhhhjhhjf.
               .shhjhhhjhhjS.
               ..hhhjhhhjjj..
               ..jhhhjhjjjj..
               ...jjjjjjjj...
               ....ssssss....''')),
    rest={0: {'l': [(16, 30), (14, 32), (15, 32)]}, 1: {'l': [(23, 29), (17, 32)]}, 2: {'r': [(30, 30), (32, 32), (31, 32)]}},
    held={0: [('wheel', 'l', 0)], 1: [('wheel', 'l', 0)], 2: [('wheel_r', 'r', 0)]}, give='r',
    faces={'blink': [(2, 6, R('fff..MMM')), (2, 7, R('ee...MMM'))]},
    task=[{}, {'things': [('wheel2', 'l', 0)]}, {}, {'things': [('wheel2', 'l', 0)], 'face': 'blink'}])

WHO['ivo'] = dict(
    build='man', skin='pale', H=('jet', 3), A=('blue', 3), C=('blue', 1),
    props={'map': (R('TTTTTTTTTTt TRRTTtiTggT TrRTYTiTnnT TTTrrrTiTTT TTtTTTrtiTT tttttttttuu'), (5, -1)), 'flip': (R('tttttttttuu TTitrTTTtTT TTTiTrrrTTT TnnTiTYTRrT TggTitTTRRT TTTTTTTTTTt'), (5, -1)),
           'one': (R('TTTTTt TRRtiT TYriTT TggrrT tttttu'), (1, 3))},
    head=(R('''...H.HHh.Yg..
               ..HHHhhhhgn..
               .HHHhhhhhhhj.
               HHhhhhjhhhhjJ
               .HhhjfhjfhhjJ
               HhhfffffffhjJ
               Hhfefffefshj.
               Fffefffefssf.
               .spffffffps..
               ..fffmmsfs...
               ...sffffss...'''),
          R('''..H.HHh.Yg...
               .HHHhhhhgnh..
               HHHhhhhhhhhh.
               .Hhhhhhhhhhj.
               HHhhhhhhjhff.
               Hhhhhjhhjfff.
               hhjhFfjsffeff
               .hjjsfssffefF
               ..j.jsssfpff.
               .....sssfmm..
               ......ssff...'''),
          R('''..gY.hHH.H...
               ..nghhhhHHH..
               .Hhhhhhhhhhj.
               HHhhhhhhhhhjJ
               .Hhhhjhhhhhjj
               HHhhhhhhjhhjJ
               .Hhjhhhhjhhj.
               .fhjhhjhhjjf.
               ..hhjhhjhjj..
               ...jssssjj...
               ....ssssss...''')),
    over={0: (-5, 0, R('..T.fsF... ...T......')), 1: (-3, 0, R('.T.ff.'))},
    rest={0: {'l': [(17, 29), (16, 32), (18, 32)], 'r': [(29, 29), (30, 32), (28, 32)]}, 1: {'r': [(21, 29), (25, 32), (29, 31)]}},
    held={0: [('map', 'c', 0)], 1: [('one', 'r', 0)]}, give='l',
    faces={'look': [(3, 6, R('fffffff efffeff')), (4, 9, R('mmmff'))]},
    task=[{'head': (0, 1)}, {'things': [('flip', 'c', 0)]}, {'things': [('flip', 'c', 0)], 'l': [(17, 29), (14, 30), (10, 29)], 'face': 'look', 'head': (-1, 0)}, {'things': [('flip', 'c', 0)], 'l': [(17, 29), (14, 30), (10, 29)], 'face': 'look', 'head': (-1, 0)}])

WHO['fenna'] = dict(
    build='woman', skin='pale', H=('hair', 3), A=('flame', 3), C=('timber', 3), X=('water', 4), props={'sheet': (R('.WWWWW WvvvWW WWWWWw WvvWWw WWWWw.'), (1, 4)), 'ball': (R('WWw WwW wWv'), (1, 2))},
    head=((1, R('''.....HHWWj.......
                   ...WWhhWwhj......
                   ...WwHHhhhjj.....
                   ....hhjHHhhWW....
                   ...HhhhhjhhWw....
                   ..WWHHhhhhjjj....
                   ..WwhhhhhhhhhWW..
                   ..HHhhhhhhhhhWw..
                   ..HhhffffffhhjJ..
                   ..hhjjfffjjshj.X.
                   ..hffefffefsjjXx.
                   ...ffefffefssXxz.
                   ...fpfffffpsXxz..
                   ..KTtTWWTTtTtz...
                   ....sffffss......''')),
          (1, R('''....HHWWj........
                   ..WWhhWwhj.......
                   ..WwHHhhhjj......
                   ...hhjHHhhWW.....
                   ..HhhhhjhhWw.....
                   .WWHHhhhhhhj.....
                   .WwhhhhhhhhhW....
                   .HHhhhhhhhhff....
                   .HhhhhhhjffffF...
                   .hhjhjhjjffjj....
                   ..hj.jjjsffeff.Xx
                   ..j...jsssfeffXxz
                   .......ssssfpXxz.
                   ........ssffWWx..
                   .........ssff....''')),
          (0, R('''......jWWHH......
                   .....jhwWhhWW....
                   ....jjhhhHHwW....
                   ...WWhhHHjhh.....
                   ...wWhhjhhhhH....
                   ...jjjhhhhHHWW...
                   .WWhhhhhhhhhwW...
                   .wWhhhhhhhhhHH...
                   ..HhhhjhhhhhjJ...
                   ..HhhjhhhhjhjJ...
                   ..hhhjhhhjhhjj...
                   ...hjhhjhhhjj....
                   ...jj.jssjjj.....
                   .....ssssss......
                   .....sssss.......'''))),
    over={0: (-4, 0, R('..ufFf.. ..Au.... .AaAub.. .....u..')), 1: (-3, 0, R('.uff.. ..u... ...u.. ....u.')), 2: (-4, 0, R('.....u.. ....u... ...u.... ..u.....'))},
    rest={0: {'l': [(18, 29), (16, 32), (15, 31)]}}, held={0: [('sheet', 'l', 0)]}, give='r', gives='sheet',
    task=[{'l': [(18, 29), (16, 32), (18, 31)], 'head': (0, 1)}, {'l': [(18, 29), (17, 31), (21, 31)], 'r': [(28, 29), (29, 31), (25, 31)], 'things': [('ball', 'l', 0)], 'front': 'r'},
          {'r': [(28, 29), (32, 28), (32, 23)], 'things': [('ball', 'r', 0)]}, {'r': [(28, 29), (32, 30), (33, 27)], 'things': [], 'air': [(37, 16, R('WWw WwW wWv'))]}])

WHO['hennie'] = dict(
    build='bent_robe', skin='tan', H=('lilac', 4), A=('petal', 1), X=('soot', 4), drop=3,
    props={'knit': (R('i.....R .t...t. ..t.t.. YyYYyYy yYyyYyo .YyYyo.'), (3, -3)), 'knit2': (R('.i...R. .t...t. ..t.t.. YyYYyYy yYyyYyo .YyYyo.'), (3, -3))},
    head=(R('''.Xx........xz..
               .XEx.XXxx.xEz..
               .XXXXXxxxxxxz..
               ..XXXXxxxxxzz..
               ..XLlXxxxRrzz..
               ..XliXxxxrqzz..
               ..XXXXkkkxxzz..
               .XXxxxkkkxxzzz.
               .XxWhWhWhWhWzz.
               .XxhhffffffhzZ.
               .XxhfefffefszZ.
               .XxhfefffefszZ.
               .XxHpfFFffpszZ.
               .XxxffmmmfsszZ.
               .XXxxsffffszzZ.
               .XXxx......zzZ.
               ..xx........z..'''),
          R('''...xz..Xx......
               ...XEx.XEx.....
               ...XXXXXxxx....
               ..XXXXXXxxxx...
               ..XXXXxxLlxxxx.
               .XXXXxxxlixxxkk
               .XXXxxxxxxxxxkk
               .XXXxxxWhWhWhW.
               .XXxxxxhhfff...
               .XXxxxhhjfff...
               .XXxxxhjffeff..
               .XXxxzhjsfefff.
               .XXxxz.jsfpff..
               .XXxxz..sffmm..
               .XXxxz...sff...
               .XXxxz.........
               ..xxz..........'''),
          R('''..Xx........xz.
               ..Xxx.Xxxx.xxz.
               ..XXXXXxxxxxxz.
               ..XXXXxxxxxxz..
               ..XXXxxxxxxzz..
               ..XXxxxxxxxzz..
               .XXxxxxxxxxzzz.
               .XXxxzzxxxxzzz.
               .XxxxxzxxzzxzZ.
               .XxxxxxxxxzxzZ.
               .XxzzxxxxxxxzZ.
               .XxxzxxzzxxzzZ.
               .XxxxxxxzxxxzZ.
               .XxxxzzxxxxxzZ.
               .XXxxxzxxzzzzZ.
               ..XxxxzxxxzzZ..
               ....xxxxzz.....''')),
    over={2: (-4, 2, R('..XxxZ.. ...xz... ...xz... ....xz.. .....z..'))},
    rest={0: {'l': [(18, 30), (17, 32), (20, 33)], 'r': [(28, 30), (29, 32), (26, 33)]}, 1: {'r': [(24, 30), (26, 32), (28, 32)]}}, held={0: [('knit', 'c', 0)]}, give='l',
    task=[{'l': [(18, 30), (17, 32), (20, 32)]}, {'things': [('knit2', 'c', 0)], 'r': [(28, 30), (29, 32), (26, 32)]}, {'l': [(18, 30), (17, 32), (20, 32)], 'face': 'shut'}, {'things': [('knit2', 'c', 0)], 'r': [(28, 30), (29, 32), (26, 32)]}])

WHO['wat'] = dict(
    build='man', skin='brown', H=('thatch', 5), A=('leaf', 3), C=('timber', 3), X=('jet', 3),
    head=(R('''....HhHHh....
               ..HHhHhhHhj..
               .HhHhhHhhhhj.
               HhhhHhhhHhhhj
               HhHhhhHhhhhjj
               .hhffffffhhj.
               .hjfffffjjsj.
               FfjefffejssF.
               sffefffefsssS
               .sfpfFffpss..
               ..sfmmmmss...
               ...ffffff....
               ....ssss.....'''),
          R('''....HhHHh....
               ..HHhHhhHhh..
               .HhHhhHhhhhh.
               HhhhHhhhHhhh.
               HhHhhhHhhhff.
               .hhhhhhjffff.
               .hhhjhjfffjF.
               ..hjFfsffjff.
               ...jsfsffefff
               ....ssssfpff.
               .....sssfmm..
               ......ssffm..
               .......sss...'''),
          R('''....HhHHh....
               ..HHhHhhHhj..
               .HhHhhHhhhhj.
               HhhhHhhhHhhhj
               HhHhhhHhhhhjj
               .hhhHhhhhHhj.
               .hhhhhhHhhjj.
               FhHhhhhhhhjF.
               shhjhhjhhjjS.
               ..jjhhjhjj...
               ...ssssss....
               ....ssss.....
               ....ssss.....''')),
    over={0: (-5, 0, R('..n.fsn... ...n.n.... ...o...... ....o.....')), 1: (-3, 0, R('.n.ff.'))},
    rest={0: {'r': [(29, 29), (30, 32), (30, 33)]}},
    faces={'sigh': [(4, 7, R('fffff')), (3, 8, R('eefffee')), (3, 10, R('ffmmff'))]},
    task=[{}, {'head': (0, 1)}, {'face': 'sigh', 'down': 1}, {'l': [(17, 29), (15, 30), (18, 27)]}])

WHO['goblin_pedlar'] = dict(
    grin=[(5, 8, R('WkkkWkW skrrrks'))],
    build='child', skin='goblin', H=('leaf', 3), A=('red', 2), C=('timber', 2),
    props={'map': (R('TTTTTTTTt TTGgGTrTt TGkgkTTrt TTGgTTrTt TTTTTTTtt tttttttuu'), (4, -1)), 'roll': (R('WWTTTTt VwTttTu wwttttu'), (1, 1))},
    head=((0, R('''.....FFffff......
                   ....FFffffffs....
                   GG.FFfffffffss.nn
                   .GGFfffffffjssnn.
                   ..gGfffffjjjfsn..
                   ...fWeffffffss...
                   ...fWeFFfeeefs...
                   ...pffFFfffpps...
                   ....fmmmmmWfs....
                   .....sfffffs.....
                   ......sffss......''')),
          (1, R('''.....GGfff.....
                   ....GGffffff...
                   ...GGffffffff..
                   G..GfffffjjjF..
                   GGGGGffffWeff..
                   .GGGfFfffWefFF.
                   ..nG.sfffffpFFF
                   ......ssskWkW..
                   .......ssffff..''')),
          (0, R('''..TTTTTt.WWw......
                   ..TTrTrtVWVvw.....
                   ..TrTrTtVwwwwwWw..
                   ..TTrTttVWWwVWVvw.
                   ..TTTTttVWVvwWvVw.
                   ..ttttuuVWvVwwww..
                   ...GGGffffffsss...
                   ...GGffffffffss...
                   nn.fffffffffss.GG.
                   .nnffffffffffsGG..
                   ..ngffffffffssG...
                   ...nfffffffsss....
                   ....sffffffss.....
                   ....ssffffsss.....
                   .....ssssss.......'''))),
    behind={0: (-9, -18, R('....WWw.WWw...... ...WWVwWWVwTTTTt. ...wwwwwwwwTTrTrt .WWw.WWw.WWTrTrTt WWVwWWVwWWVTTrTTt wwwwwwwwwwwTrTrTt ..WWw.WWw.wTTTTtt .WWVwWWVwWwttttuu .wwwwwwwwww......')),
            1: (-13, -15, R('.WWw..... .WVwWWw.. .WWwWVwTTt .WwwWWwTrt .WwwWwwTTt .WwwWwwTrt .WwwWwwTTt .wwwWwwTtt .wwwwwwTtt uuuuuuuuuu .wwvwwvttu .wwvwwvttu .wwvwwvttu ..wv.wv.tu'))},
    drop=1, rest={0: {'l': [(18, 32), (17, 34), (20, 34)], 'r': [(27, 32), (28, 34), (25, 34)]}, 1: {'r': [(21, 32), (25, 34), (28, 33)]}}, held={0: [('map', 'c', 0)], 1: [('roll', 'r', 0)]}, give='l', gives='roll',
    faces={'both': [(9, 5, R('Wef')), (8, 6, R('fWef'))]},
    task=[{}, {'face': 'both'}, {'face': 'both', 'l': [(18, 32), (15, 32), (13, 29)]}, {'l': [(18, 32), (15, 32), (13, 29)]}])

WHO['rowan'] = dict(
    build='man', skin='fair', H=('hair', 2), A=('stone', 5), C=('stone', 3), X=('wine', 3), line='1',
    props={'mirror': (R('.oYYo. YLLLLy YLWLLy YLLfLy .oyyo. ..tu.. ..tu..'), (2, 6)), 'mirror2': (R('.oYYo. YLFLWy YFfFLy YLfLLy .oyyo. ..tu.. ..tu..'), (2, 6))},
    head=((0, R('''......XXxx.....
                   ....XXxxxxxz...
                   ...XXzXXxxzxz..
                   ...x.45444z.z..
                   ...5554444332..
                   ..55544443332..
                   .55115115113322
                   .54444444433321
                   ..1111111111 1..'''.replace(' 1..', '1..') + '''
                   ..54hffffhs32..
                   ..54fefffef32..
                   ..44fefffefs2..
                   ..43pffFffps1..
                   ..33ffffffss1..
                   ...3sffmmss1...''')),
          (0, R('''..XXx..........
                   XXxxxxx........
                   XxzXXxxxz......
                   xz.45444z......
                   z.55544433.....
                   ..555444333.55.
                   ..5554443335544
                   ..555444441144.
                   ..11111111111..
                   ..5544433fff...
                   ..5544332ffef..
                   ..5444332ffeff.
                   ..4443332ffpf..
                   ..3333221ffmm..
                   ...33322ssff...''')),
          (0, R('''.....XXxx......
                   ....XXxxxxz....
                   ...XXzxXxxzz...
                   ...x.454xx.z...
                   ...5554444332..
                   ..555444433321.
                   ..555444433321.
                   ..554444433321.
                   ..111111111111.
                   ..554444333221.
                   ..544443333221.
                   ..544433332221.
                   ..444333322211.
                   ..433333222111.
                   ...3332222111..'''))),
    over={0: (-5, 0, R('..WWffWW.. .5.4334.3. ..4.33.3.. .4.4334.3. .......... 1111Yy1111')), 1: (-3, 0, R('..5ff.. .5.43.. ..4.3.. .4.43.. ....... 1111111')), 2: (-5, 0, R('.......... .5.4334.3. ..4.33.3.. .4.4334.3. .......... 1111111111'))},
    rest={0: {'r': [(29, 29), (32, 32), (33, 30)]}, 1: {'r': [(21, 29), (27, 33), (32, 32)]}}, held={0: [('mirror', 'r', 0)], 1: [('mirror', 'r', 0)]}, give='l',
    faces={'smile': [(7, 13, R('fmmm')), (7, 14, R('fff'))]},
    task=[{'things': [('mirror2', 'r', 0)], 'r': [(29, 29), (32, 31), (32, 28)]}, {'things': [('mirror2', 'r', 0)], 'r': [(29, 29), (32, 31), (32, 28)], 'l': [(17, 29), (14, 26), (16, 20)], 'face': 'smile'},
          {'things': [('mirror2', 'r', 0)], 'r': [(29, 29), (32, 31), (32, 28)], 'l': [(17, 29), (14, 25), (17, 19)], 'face': 'smile'}, {'things': [('mirror2', 'r', 0)], 'r': [(29, 29), (32, 31), (32, 28)], 'face': 'smile', 'air': [(38, 21, R('.W. WWW .W.'))]}])


# ------------------------------------------------------------------ the crowd: nameless folk of the town (assets/data/crowd.json)

def alike(of, without='', **own):
    """Somebody whose hair is cut as `of`'s, and nothing else is theirs; `without`: the letters of what that one wears in it, or what is there instead."""
    swap = str.maketrans(without if isinstance(without, dict) else {ch: '.' for ch in without})
    bare = lambda rows: [r.translate(swap) for r in rows]
    head = tuple((h[0], bare(h[1])) if isinstance(h, tuple) else bare(h) for h in WHO[of]['head'])
    return {**{k: v for k, v in WHO[of].items() if k in ('build', 'skin', 'drop')}, 'head': head, 'sit': 'talk', **own}


APRON = {0: (-4, 0, R('..WffW.. ...WW... ..WWwv.. .WWWwwv. .WWwwwv.')), 1: (-3, 0, R('...Wf.. ...WWw. ...WWww ...WWww .uuWwwv')), 2: (-4, 0, R('..W..w.. ...Ww... ..W..w.. ........ .wwWWwv.'))}
HEM = {0: (-4, 5, R('.WWwwwv. .WWwwwv. .WWwwwv. .wwwvvV.')), 1: (0, 5, R('Wwwv Wwwv WWwv wwvV'))}
SHAWL = {0: (-5, 0, R('.XXxffxxz. XXXxxxxxzz .XXx..xzz. ..x....z..')), 1: (-4, 0, R('.XXxxf.. XXXxxx.. .XXxxz..')), 2: (-5, 0, R('.XXxxxxxz. XXXxxxxxzz .XXxxxxzz. ...XxxZ...'))}
PAIL = (R('.1111. 1....1 TttttU 332211 TttuuU .tuuU.'), (3, 0))

WHO['crowd_grocer'] = alike('marta', {'2': 'f'}, build='stout_robe', skin='brown', H=('jet', 3), A=('moss', 3), C=('moss', 3), over=APRON, low=HEM)
WHO['crowd_fisher'] = alike('wat', build='stout', skin='tan', H=('stone', 4), A=('slate', 4), C=('slate', 1), X=('straw', 2), sit='mug',
                            over={0: (-4, 0, R('...ff... ..XffX.. ..XxxX.. .XXxxxz. .XXxxxz.')), 1: (-3, 0, R('....f.. ...Xxx. ...Xxxz ...Xxxz .uuXxxz'))})
WHO['crowd_baker'] = alike('garrick', skin='fair', H=('hair', 2), A=('tan', 4), C=('umber', 3), sit='mug', over=APRON)
WHO['crowd_draper'] = alike('serra', skin='fair', H=('timber', 3), A=('rust', 3), C=('slate', 2), X=('straw', 3), over=SHAWL)
WHO['crowd_carrier'] = alike('tove', build='lass', skin='tan', H=('soot', 3), A=('plaster', 4), C=('blue', 3), X=('red', 2), bare=.5,
                             props={'pail': PAIL}, held={0: [('pail', 'r', 0)], 1: [('pail', 'r', 0)], 2: [('pail', 'r', 0)]}, turns=[(29, 27), (31, 30), (29, 33), (27, 30)])
WHO['crowd_grey'] = alike('brann', {'T': 'h', 'R': 'f', 'r': 's'}, skin='brown', H=('stone', 4), A=('tile', 2), C=('khaki', 2), sit='mug', over={0: (-4, 0, R('...ff...')), 1: (-3, 0, R('....f..'))})
WHO['crowd_shawl'] = alike('mabel', 'Ttu', build='robe', skin='pale', H=('tile', 3), A=('lilac', 1), C=('lilac', 1), X=('petal', 2), over=SHAWL)
WHO['crowd_reader'] = alike('ivo', 'gY', build='man', skin='tan', H=('straw', 3), A=('blue', 2), C=('ash', 2), X=('timber', 3), sit='mug',
                            over={0: (-5, 0, R('X...ff.... Xx..ff.... .Xx....... ..Xx...... ...Xx.....')), 2: (-5, 0, R('.......xX. ......xX.. .....xX... ....xX.... ...xX.....'))})
WHO['crowd_elder'] = alike('ferrol', build='bent', skin='tan', H=('plaster', 5), A=('pine', 3), C=('umber', 2), X=('tile', 2), over={0: (-4, 0, R('.XxffxZ. ..XxxZ.. ...XZ...')), 1: (-3, 0, R('..XxxZ. ...XxZ.'))})
WHO['crowd_kid'] = alike('child_alt', build='girl', skin='brown', H=('jet', 3), A=('straw', 3), C=('straw', 3), X=('red', 2))
WHO['crowd_player'] = alike('joss', skin='brown', H=('soot', 2), A=('rust', 3), C=('soot', 2), props={'lute': (LUTE, (11, 4)), 'side': (LUTE, (6, 7)), 'up': (LUTE_UP, (11, 4))},
                            over={0: (-4, 0, R('..WffW..'))}, rest=WHO['loras']['rest'], held=WHO['loras']['held'], give='l',
                            task=[{'things': [('up', 'r', 1)], 'air': [(10, 17, R('.WW .W. WW.'))]}, {'glad': True, 'air': [(9, 14, R('.WW .W. WW.'))]}, {'things': [('up', 'r', 1)], 'glad': True}, {}])
