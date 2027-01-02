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
    abed=[(4, 8, R('f.f.f.f')), (5, 9, R('f...f'))],
    build='bent_robe', skin='pale', H=('lilac', 4), A=('lilac', 3), X=('lilac', 4), drop=1, props={'stick': STICK, 'letter': (LETTER, (0, 3))},
    head=((-1, R('''Tu............
                    Ttu.WHHhh.....
                    TtuWH*HHhhj...
                    .tWH**HHHhhj..
                    .WHH*HHHhhhhj.
                    .WHHhfffffhhj.
                    .WHhfffffffhj.
                    .WHsf^fff^fsj.
                    ..hsyeyfyeysj.
                    ..hjpyfffypjj.
                    ...j.sfffs.j..''')),
          (0, R('''..Tt.........
                   ..TTu........
                   ...TtuHHhh...
                   ..WHTt**Hhh..
                   .WHHHtHHhhhj.
                   WHHhHHHhhfff.
                   WHHhHHhjff^f.
                   WHhHHhhsfyeyf
                   .hhHhhjssfyyp
                   .hhhhj..ssff.
                   ..hhj........''')),
          (0, R('''...........tT.
                   ..........uTT.
                   ....WHHhhutT..
                   ..WHH**Hhuth..
                   .WHHH*HHhhhhj.
                   .WHHHHHHhhhhj.
                   WHHhHHHhHHhhjj
                   WHHhHHHhHHhjjj
                   .HhhHhHhhHhjj.
                   .hHhHhHhjhjj..
                   ..hhHhHhjjj...
                   ....jj.jj.....'''))),
    over={0: (-3, 0, R('XXxxzz .Xxxz. ..Xz.. ..zz..')), 1: (-3, 0, R('XXxxxz .XXxxz ...Xxz'))},
    rest={0: {'l': [(18, 30), (15, 32)], 'r': [(28, 30), (30, 32), (31, 31)]}, 1: {'l': [(25, 30), (33, 31)], 'r': [(22, 30), (23, 34)]}, 2: {'r': [(28, 30), (31, 32)]}},
    held={0: [('stick', 'l', 0), ('letter', 'r', 0)], 1: [('stick', 'l', 0)], 2: [('stick', 'r', 0)]}, gives='letter', lean=0,
    task=[{}, {'down': 1}, {'down': 1, 'head': (0, 1), 'face': 'shut'}, {'down': 1}])

WHO['sela'] = dict(
    build='woman', skin='fair', H=('hair', 3), A=('water', 3), C=('water', 3), sleeve='Wwv',
    props={'ladle': (R('.4554. 5yOO43 .43332 ..4... ..3... ..3... ..3...'), (2, 6)), 'ladle_s': (R('...4554 ..5yOO4 ...4332 ..3.... .3..... 3......'), (0, 5)),
           'mug': (R('wWWv ttuU TtuU ttuU'), (-1, 3)), 'cloth': (R('WWw Wwv wv.'), (1, 0)), 'bowl': (R('.WwW. tOyOu .tuU.'), (1, 2))},
    head=(R('''....Hhj....
               ...H*hjj...
               ...HhhjJ...
               ..HH*Hhhj..
               .HH*HHhhhj.
               HHHHhhhhhhJ
               HHhhjfjhhhJ
               Hhjfffffjhj
               .sf^fff^fs.
               .sfefffefs.
               ..pfffffp..
               ...sfffs...'''),
          R('''..Hhj.......
               .H*hjj......
               .HhhjJ......
               ..hjHHHhh...
               ...H**Hhhh..
               ..H**HHhhhh.
               .HHHHhhhhhj.
               .HHhhhhhjff.
               .Hhhhjsff^f.
               .jhhjSsffeff
               ..jjJssfffp.
               .....sssff..'''),
          R('''....Hhj....
               ...H*Hjj...
               ...HhhjJ...
               ..HH*Hhhj..
               .HH*HHhhhj.
               HHHHhhhhhhJ
               HHhhhhhjhhJ
               Hhhjhhhjhjj
               hhhjhhhjhjJ
               .hhhjhhjjj.
               ..jhjhjjJ..
               ...ssSSs...''')),
    faces={'glad': [(2, 8, R('f^fff^f efefefe')), (4, 10, R('mfm')), (5, 11, R('m'))]},
    over={0: (-4, 0, R('.WWffWw. WWxxxxwv .XxxxxZ. .XxxxxZ. .WWWWWw.')), 1: (-4, 0, R('.WWWwf. WWwwxxx .Wwxxx. .xxxxz. .WWWWw.')), 2: (-4, 0, R('.WWffWw. WWWWWwwv .XxxxxZ. .XxxxxZ. .WWWwWw.'))},
    low={0: (-4, 5, R('.WWWWWw. .WWWWww. .WWOWww. WWWWWwwv vwwwwwvv')), 1: (-1, 5, R('.WWWW. .WWWww .WWWww .WWWww .vwwvv'))},
    rest={0: {'r': [(28, 29), (31, 30), (32, 27)], 'l': [(18, 29), (17, 31), (19, 32)]}, 1: {'r': [(21, 29), (26, 32), (30, 31)]}, 2: {'l': [(18, 29), (15, 30), (14, 27)]}},
    held={0: [('ladle', 'r', 0)], 1: [('ladle_s', 'r', 0)], 2: [('ladle', 'l', 0)]}, gives='bowl',
    task=[dict(l=[(18, 29), (18, 31), (21, 32)], r=[(28, 29), (29, 31), at], front='r', things=[('mug', 'l', 1), ('cloth', 'r', 1)], face=face)
          for at, face in (((26, 30), 'glad'), ((27, 31), 'glad'), ((26, 32), None), ((25, 31), None))])

WHO['mayor'] = dict(
    build='man', skin='fair', H=('timber', 3), A=('stone', 5), C=('soot', 3), X=('water', 4), sleeve='543', line='1',
    props={'ledger': (R('WwwwwwwwWv Vrrrrrrrrq yrrrYyrrqo yqqqyoqqQo'), (5, -3)), 'ledger_s': (R('WWWv rrrq Yrrq qqqQ'), (0, 3))},
    head=((0, R('''.....XXxx.....
                   ...XXxxxxz.WW.
                   ..XxxxzzzWWw..
                   ...5544z4Wwz..
                   .5444433321.z.
                   55444443332222
                   2111111111110.
                   ...hfffffhj...
                   ..sf^fff^fs...
                   ..sfefffefs...
                   ...pfhhhfp....
                   ...hhhfhhj....
                   ....shhjs.....
                   .....jhj......''')),
          (-1, R('''..XXx..........
                    .Xxxxxz........
                    WWxxzzxz.......
                    .Wwz544433.....
                    xz554433322....
                    555444433332222
                    .01111111112...
                    ..hhhhjffff....
                    ..hhjjsff^f....
                    ...jjSsffeff...
                    ....jssffffp...
                    .....ssffhhhh..
                    .....sssfjhh...
                    ......sshhj....''')),
          (0, R('''.....xX.......
                   WW.zzxxXX.....
                   .WWxzzxxxX....
                   .zwWW454......
                   .zx55443322...
                   z.5544433221..
                   ..54443332221.
                   55544443332222
                   0111111111110.
                   ...shhhhjs....
                   ...shhhjjs....
                   ...shhhjjS....
                   ....jhhjj.....
                   .....sSs......'''))),
    drop=1, over={0: (-4, 0, R('.WWWWWv. .4Yyoo3.')), 1: (-4, 0, R('.WWWWv. ')), 2: (-4, 0, R('.WWWWWv.'))},
    rest={0: {'l': [(17, 29), (17, 32), (19, 33)], 'r': [(29, 29), (29, 32), (27, 33)]}, 1: {'r': [(21, 29), (22, 32), (25, 32)]}},
    held={0: [('ledger', 'c', 0)], 1: [('ledger_s', 'r', 0)]}, give='l',
    faces={'read': [(3, 8, R('fffffff'))]},
    task=[{'face': 'read'}, {'face': 'read', 'head': (0, 1)}, {'r': [(29, 29), (32, 30), (33, 26)]}, {'r': [(29, 29), (32, 30), (33, 25)]}])

WHO['smith'] = dict(
    build='stout', skin='fair', H=('tile', 2), A=('soot', 3), C=('soot', 2), X=('timber', 3), bare=.55, drop=2,
    props={'hammer': (R('...wW... ..WYyww. 4443333w 43333321 33222221 32222211 ...tu... ...tu... ...tu... ...tu... ...tu... ...tU...'), (3, 9)),
           'back': (R('...wW.......... ..WYyww........ 4443333w....... 43333321....... 33222221....... 32222211u...... .........tu.... ..........tu... ...........tu..'), (12, 8)),
           'bare': (R('44433332 43333321 33222221 32222211 ...tu... ...tu... ...tu... ...tu... ...tu... ...tU...'), (3, 7))},
    head=((1, R('''.....RRRr....
                   ...RRRrrrr...
                   ..RRrrrrqqrr.
                   ...45Rrq33.q.
                   ..5544443322.
                   .554444333221
                   .555444433322
                   .111111111111
                   .54hjjjjjhh21
                   .54hfffffhj2.
                   .54f^fff^f32.
                   .43sefffes31.
                   ..3pfffffp1..
                   ...3sfffs1hj.
                   ..........rr.''')),
          (0, R('''..RRr........
                   RRrrqrrr.....
                   Rrq.4Rrr.....
                   rq.55433.....
                   ..5544333....
                   ..55544333...
                   ..11111111...
                   ..5543hhff...
                   ..5543hjfff..
                   ..5443jff^f..
                   ..444321sfeff
                   ..hj321.sfffp
                   .Hhj.....sff.
                   ..rq.........''')),
          (0, R('''......rR.....
                   ...rrrRRR....
                   ..rrqqrrRR...
                   ..q.55r3.....
                   ...55443322..
                   ..5544333221.
                   ..5554433322.
                   ..1111111111.
                   ..5544333221.
                   ..5444333221.
                   ...44332211..
                   ...hj332221..
                   ..Hhj........
                   ..rqq........'''))),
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
    head=(R('''....4443.....
               ..4*444433...
               .4*44444433..
               .44ffffff433.
               .4ffffffffs3.
               .3f33fff33s3.
               ..sf^fff^fs..
               ..sfefffefs..
               ..pffFffffp..
               ..WWWWWWWWw..
               ..wWWwswWWv..
               ....sffs.....'''),
          R('''....4444.....
               ..44*444ff...
               .44*44444fff.
               .44443333fff.
               .4433433f33f.
               .3333432ff^f.
               .333fF3ssfeff
               ..3ss.ssfffp.
               ......sfWWWW.
               .......wWWwW.
               ........sff..'''),
          R('''....44433....
               ..44*444433..
               .44*44444333.
               .444444443332
               .444434443332
               .444344434332
               .f434434433F.
               ..343343433..
               ...3343333...
               ..ssssssssS..
               ...ssssssS...''')),
    over={0: (-6, 0, R('....WXXXw... ..R.xXXx.Y.. ..y..Xx..R.. ...L.xx.G... ....YRLy.... ............')), 1: (-5, 0, R('......XXx. .....R.xx. ....y..Xx. .....LRYx. .......... ..........'))},
    rest={0: {'l': [(16, 30), (13, 32), (12, 30)]}, 1: {'r': [(21, 29), (24, 32), (28, 32)]}}, held={0: [('shoe', 'l', 1)], 1: [('hung', 'r', 0)]},
    task=[dict(l=[(16, 30), (14, 32), (17, 33)], r=[(30, 30), (31, 32), (28, 33)], things=[], more=[at] if at else [])
          for at in (None, (21, 29, R('Yy yo')), (23, 26, R('Yy yo')), (27, 30, R('Yy yo')))])

WHO['alchemist'] = dict(
    build='robe', skin='fair', H=('lilac', 1), A=('water', 3), X=('water', 3),
    props={'flask': (R('..W.. ..L.. ..L.. .WEEL WEEEE EPEER .EER.'), (1, 7))},
    head=((0, R('''..xXXx........
                   .xX.Xxxz......
                   ...XXxxxzz....
                   ...UU45UUU....
                   ..XXX44xxzz...
                   XXxxxxxxxxzzO.
                   ZZzzzzzzzzZZq.
                   .HHhfffffhhj..
                   .HhffffffPhj..
                   .Hsf^fff^fsj..
                   .hsfefffefsj..
                   .hhpfffffphj..
                   ..hjsfffsjj...
                   ...j.....j....''')),
          (0, R('''.xXx..........
                   xX.Xxz........
                   ...XXxxz......
                   ...UU45UUU....
                   ..XXXx44xzzz..
                   XXXxxxxxxxzzzO
                   .ZZzzzzzzzZZZq
                   ..HHhhhhhfff..
                   .HHhhhhhjPff..
                   .HHhhhhjff^f..
                   .Hhhhhjssfeff.
                   .hhhjhj.ssffp.
                   ..jhhj...sff..
                   ...jj.........''')),
          (0, R('''......Xxxz....
                   .....XXxz.xz..
                   ....XXxxzz....
                   ....UUUUUU....
                   ...XXxxxxzz...
                   qOXXxxxxxxxzzz
                   .qZZzzzzzzzZZ.
                   ..HHhhhhhhhj..
                   .HHhhhjhhhhjj.
                   .HHhhjhhhjhhj.
                   HHhhjhhhhjhjj.
                   .HhhjhhjhhjjJ.
                   .hhjhhjhhjhj..
                   ..jj.jhhj.jj..'''))),
    over={0: (-3, 0, R('Ffffs. .fffs. ..fs..')), 1: (0, 0, R('fff .ff'))},
    rest={0: {'r': [(28, 29), (31, 32), (32, 30)]}, 1: {'r': [(21, 29), (27, 33), (32, 33)]}}, held={0: [('flask', 'r', 0)], 1: [('flask', 'r', 0)]}, gives='flask',
    faces={'sniff': [(3, 9, R('fffffff eefffee'))], 'cough': [(3, 9, R('jfffffj eefffee')), (5, 12, R('mmm'))]},
    task=[{}, {'r': [(28, 29), (30, 31), (29, 29)], 'head': (1, 0), 'face': 'sniff', 'front': 'r', 'air': [(31, 17, R('.E EP .E'))]},
          {'r': [(28, 29), (30, 31), (29, 29)], 'head': (1, 0), 'face': 'sniff', 'front': 'r', 'air': [(31, 15, R('.P. PEP .EP ..E .E.'))]},
          {'r': [(28, 29), (32, 31), (33, 30)], 'head': (-1, 0), 'face': 'cough', 'air': [(33, 13, R('.PP. PEPP .EPE ..E.'))]}])

WHO['bram'] = dict(
    build='stout', skin='brown', H=('jet', 3), A=('blue', 3), C=('timber', 3),
    props={'cheese': (R('..YYYYYYYy. .YYoYYYYyyo YYYYYYoYyyo YyoyyyyyyoO ooooooooooO'), (5, -2)), 'cheese_s': (R('.YYYYy YYoYyo YyyyoO oooooO'), (1, 3)), 'bit': (R('YYo yoO'), (0, 1))},
    drop=1, head=(R('''...HHHhhj...
               ..H**Hhhhj..
               .HH*Hhhhhhj.
               .HHhhhhhhhjJ
               .HhffffffhjJ
               .Hffffffffhj
               .Ff^ffff^fsF
               .sfeffffefss
               ..pfffFffps.
               ..hHhffhhhj.
               ..hH*hhhhhj.
               ..hhhhhhhjj.
               ...jhhhhjj..'''),
          R('''...HHHhhj...
              ..H**Hhhhj..
              .HH*Hhhhhhj.
              .HHHhhhhhhh.
              .HHhhhhhhff.
              .Hhhhhjjfff.
              .hhhhFsff^f.
              .jhhhjssfeff
              ..jjhjsssfp.
              ...hHhhhhff.
              ...hH*hhhhh.
              ...hhhhhhhj.
              ....jhhhhj..'''),
          R('''...HHHhhj...
              ..H**Hhhhj..
              .HH*Hhhhhhj.
              .HHHhhhhhhjJ
              .HHhhhhhhhjJ
              .Hhhhjhhhjhj
              .Fhhhjhhjhjf
              .shhjhhjhjjs
              ..hjhhjhjjj.
              ..ssjjjjjss.
              ...ssssssS..
              ....sssss...
              ............''')),
    over={0: (-6, 0, R('....fffss... ....Affsb... .....As..... ............ ............ .uuuuuuuuuU.'))},
    rest={0: {'l': [(16, 30), (15, 33), (18, 35)], 'r': [(30, 30), (31, 33), (28, 35)]}, 1: {'r': [(21, 29), (23, 33), (27, 34)]}},
    held={0: [('cheese', 'c', 0)], 1: [('cheese_s', 'r', 0)]}, give='r', gives='bit',
    faces={'munch': [(2, 6, R('ffffffff eeffffee')), (4, 9, R('mmmm'))], 'munch2': [(2, 6, R('ffffffff eeffffee'))]},
    task=[{}, {'r': [(30, 30), (32, 32), (28, 28)], 'things': [('cheese', 'c', 0), ('bit', 'r', 1)], 'face': 'munch'}, {'face': 'munch2'}, {'face': 'munch2', 'down': 1}])

# The Night of Ash: on his front under the beam, one arm out for whoever comes.
WHO['bram']['lies'] = {
    'reach': (3, 30, R('''..FFsAAAaab
                         FFfffaaaabb
                         .fss.bbbbB.''')),
    'body': (15, 26, R('''....AAAAAaaa..................
                        ..AAAaaaaaaaab................
                        .AAaaaaaaaaaabuCCcccc.........
                        AAaaaaaaaaaaabuccccccccccc.MM.
                        Aaaaaaaaaaaaabuccccccccccd.uMK
                        aaaaaaaaaaaabbUdddddddddddDMMK
                        aaaaaaaaaaabbbUDDDDDDDDDDDDKKK
                        aaaaaaaaabbbbbuCCccccccccc.MM.
                        aaaaaabbbbbbbBuccccccccccccuMK
                        abbbbbbbbbbbbBUccccccccddddMMK
                        .bbbbbbbbbbbBBUdddddddddddDMKK
                        ..BBBBBBBBBBB..DDDDDDDDDDD.KK.''')),
    'head': (8, 23, WHO['bram']['head'][0]),
    'lean': (7, 35, R('''........Aab
                         .....AAaabb
                         FFfAAaaabB.
                         fffaaabbB..
                         .ss........''')),
}

WHO['ana'] = dict(
    build='woman', skin='fair', H=('thatch', 5), A=('leaf', 4), C=('leaf', 4), props={'toast': (R('.TTt. TYYYt TYYYt TYYYt tttuu'), (1, 5)), 'collar': (R('rr.rr q...q .qqq. ..Y..'), (2, 0))},
    head=((-1, R('''.....HHhh....
                    HHn.H**Hhhj..
                    hhGgH*HHhhhj.
                    .jGHHHhhhhhj.
                    ..nHhfffffhjj
                    ..nhfffffffhj
                    ...sf^fff^fs.
                    ...sfefffefs.
                    ....pfffffp..
                    .....sfffs...''')),
          (0, R('''....HHHhhh....
                   .HHHH**Hhhh...
                   HHHnH*HHhhhj..
                   HHhGghhhhhff..
                   hhj.Gjhhjfff..
                   hj..gnhjff^f..
                   hj...njssfeff.
                   .j......sfffp.
                   .........sff..''')),
          (1, R('''....HHHhh.HH..
                   ..HH**HhnHHhj.
                   .HH*HHhhGHhhhj
                   .HHhhhhhGjjhhj
                   .HHhhjhhnjG.hj
                   .Hhhjhhhjhg.hj
                   .hhhjhhjhjn.j.
                   ..hjhhjhjj....
                   ....sssssS....
                   .....sSs......'''))),
    over={0: (-4, 0, R('.nGffGn. ..GffG.. ...nn...')), 1: (0, 0, R('Gff .GG'))},
    rest={0: {'r': [(28, 29), (31, 31), (30, 28)], 'l': [(18, 29), (18, 33)]}, 1: {'r': [(21, 29), (26, 32), (30, 30)]}}, held={0: [('toast', 'r', 0), ('collar', 'l', 0)], 1: [('toast', 'r', 0)], 2: [('collar', 'r', 0)]}, give='l',
    faces={'bite': [(7, 9, R('WW'))], 'chew': [(5, 8, R('ffffpP'))], 'chew2': [(4, 8, R('Ppffff'))]},
    task=[{'r': [(28, 29), (31, 31), (29, 27)], 'face': 'bite'}, {'face': 'chew'}, {'face': 'chew2'}, {'face': 'chew'}])

WHO['child'] = dict(
    grin=[(5, 8, R('mffm fWWf'))],
    build='child', skin='fair', H=('hair', 2), A=('blue', 3), C=('timber', 3), props={'sword': (R('.t .T .T .t .t tuu .u'), (1, 6)), 'sword_s': (R('.u....... tuTTTTTtt .u.......'), (0, 1))},
    head=((0, R('''...55444333...
                   ...54443233...
                   443454443332..
                   ..55444433332.
                   ...HhhHhhjj...
                   ..HhhfhhfhhJ..
                   ..hf^ffff^fj..
                   ..sfeffffefs..
                   ..spffffffps..
                   ....sffffs....''')),
          (0, R('''...5544333....
                   ...5443233....
                   44345443332...
                   ..5544433332..
                   ...HhhHhhhh...
                   ..HhhhhhjhfJ..
                   ..hhhhjsff^f..
                   ..jhhjSsffeff.
                   ...jjssffffp..
                   .....ssffff...''')),
          (0, R('''....54433.....
                   ...55443344333
                   ...5544332222.
                   ..55443332....
                   ...HhhHhhj....
                   ..HhhhhhhhJ...
                   ..hhhhhhjhJ...
                   ..shhhhjhjs...
                   ...jhhjhjj....
                   ....ssssS.....'''))),
    rest={0: {'l': [(18, 32), (16, 34), (15, 32)]}, 1: {'r': [(21, 32), (25, 35), (28, 34)]}, 2: {'r': [(27, 32), (30, 34), (31, 32)]}},
    held={0: [('sword', 'l', 0)], 1: [('sword_s', 'r', 0)], 2: [('sword', 'r', 0)]},
    task=[{}, {'l': [(18, 32), (15, 30), (15, 27)], 'down': 0}, {'l': [(18, 33), (16, 35), (20, 34)], 'down': 1, 'front': 'l', 'things': [], 'more': [(22, 34, R('...... ttTTTT ......'))]}, {'l': [(18, 32), (15, 30), (15, 28)]}])

WHO['child_alt'] = dict(
    build='girl', skin='fair', H=('thatch', 5), A=('petal', 3), C=('petal', 3), X=('petal', 1),
    head=(R('''.....HHhh.....
               ...HH**Hhhj...
               ..HH*HhhhhhJ..
               .xHHhhffhhhjx.
               xXHhffffffhjXx
               Hxhf^ffff^fjxH
               HHsfeffffefsHj
               Hjspffffffpshj
               .j..sffffs..j.'''),
          R('''....HHHhh.....
               ...HH**Hhhh...
               ..HH*HHhhhhj..
               ..HHxXhhhhff..
               .xHHHxxhhfff..
               .HHHhhhjff^f..
               HHhjhhjssfeff.
               HhjjhjsssfffP.
               hj..j...sfff..'''),
          R('''.....HHhh.....
               ...HH**Hhhj...
               ..HH*HhhhhhJ..
               .xHHhhhhhhhjx.
               xXHhhhjhhhhjXx
               HxHhhjhhhjhjxH
               HHhhhjhhhjhjHj
               Hjshhjjhjjjshj
               .j...ssss...j.''')),
    over={0: (-4, 0, R('.WWwWWw.')), 1: (-3, 0, R('.WWWw.'))},
    rest={0: {'l': [(18, 32), (17, 34), (20, 35)], 'r': [(27, 32), (30, 33), (31, 30)]}}, give='l',
    faces={'one': [(3, 5, R('fff eef'))], 'glad': [(3, 5, R('f^ffff^f efeffefe'))]},
    task=[{'l': [(18, 32), (18, 34), (21, 34)], 'r': [(27, 32), (28, 34), (24, 34)], 'front': 'l'}, {'l': [(18, 32), (17, 34), (17, 32)], 'r': [(27, 32), (28, 34), (28, 32)], 'face': 'glad'},
          {'l': [(18, 32), (18, 34), (21, 34)], 'r': [(27, 32), (28, 34), (24, 34)], 'front': 'l'}, {'l': [(18, 32), (16, 32), (15, 29)], 'r': [(27, 32), (29, 32), (30, 29)], 'face': 'glad'}])

WHO['tomas'] = dict(
    build='bent', skin='fair', H=('lilac', 4), A=('timber', 3), C=('timber', 2), drop=1, props={'cane': (R('ttu .u. .u. .u. .u. .U.'), (1, -5))},
    head=(R('''....WHHhj....
               ..WHH*HHhhj..
               W.Hffffffff.H
               WHfffffffffhH
               WHfWWWfWWWfhj
               .hsf^fff^fsj.
               ..sfefffefs..
               ..ppfffffpp..
               ...sfffffs...
               ....sffss....'''),
          R('''...WHHhh....
               ..WH*HHhhh..
               .WHHHhhhfff.
               .WHHhhhjffff
               .HhHhhhjWWWf
               .hhhhjsff^f.
               ..hhjSsffeff
               ...jj.sffffp
               .......ssff.'''),
          R('''....WHHhj....
               ..WHH*HHhhj..
               W.WHHHHhhhj.H
               WHHHHHhhhhhjH
               .hsHHhhhhjsj.
               .ssHhhhhjjSs.
               ...hhhhhjj...
               ....sssss....
               .....sSs.....''')),
    over={0: (-4, 0, R('..xTTx.. ...uu... .....gn. .....nN. .uuuuuuU'))},
    rest={0: {'l': [(18, 30), (17, 33), (22, 33)], 'r': [(28, 30), (28, 33), (24, 33)]}, 1: {'r': [(22, 30), (26, 33), (30, 32)]}},
    held={0: [('cane', 'c', 0)], 1: [('cane', 'r', 0)]},
    faces={'doze': [(3, 5, R('fffffff eefffee'))], 'snore': [(3, 5, R('fffffff eefffee')), (5, 8, R('mmm')), (5, 9, R('mm'))]},
    task=[{'face': 'doze', 'down': 1, 'head': (0, 1)}, {'face': 'doze', 'down': 1}, {'face': 'snore', 'air': [(34, 14, R('WWW ..W .W. WWW'))]}, {'face': 'snore', 'air': [(34, 11, R('WWWW ...W ..W. .W.. WWWW'))]}])

WHO['mira'] = dict(
    build='woman', skin='fair', H=('soot', 3), A=('lilac', 1), C=('lilac', 1), X=('thatch', 4), props={'glove': (R('.W. lL. IlL iIl .i.'), (1, 3))},
    head=(R('''....Hhj..r...
               ...H*hj.tR...
               ...HhhjTt....
               ....hjuT.....
               ..HH*Hhhhj...
               .HH*HHhhhhj..
               HHHhhfhhhhhj.
               HHhfffffhhhj.
               Hhsf^fff^fsj.
               hhsfefffefsj.
               hj.pRffffp.j.
               j...sfffs....'''),
          R('''.R..Hhj......
               ..rTH*hj.....
               ...tuhhj.....
               ....hjj......
               ...HH*Hhhh...
               ..HH*HHhhhh..
               .HHHHhhhhhhj.
               .HHhhhhhjfff.
               .Hhhhhhjff^f.
               .hhhhhjssfeff
               .hhhhj.sRfffp
               ..hhj...ssff.
               ..jj.........'''),
          R('''...r..Hhj....
               ...Rt.H*hj...
               ....tTHhhj...
               .....Tuhj....
               ...HH*Hhhhj..
               ..HH*HHhhhhj.
               .HHHhhhhhhhj.
               .HHhhhjhhhhjj
               .Hhhhjhhhjhjj
               .hhjhhjhhjhjJ
               .hhjhhjhjjhj.
               ..jj.hjj.jj..
               ....j...j....''')),
    over={0: (-4, 0, R('XXXxxxzz .XxXxxz. ..yXzz..')), 1: (-4, 0, R('.XXxxxz. ..xXxxz.')), 2: (-4, 0, R('XXXxxxzz .XxXxxz.'))},
    rest={0: {'r': [(28, 29), (31, 31), (31, 28)]}, 1: {'r': [(21, 29), (26, 32), (31, 30)]}}, held={0: [('glove', 'r', 1)], 1: [('glove', 'r', 1)]}, give='l',
    task=[{'r': [(28, 29), (30, 31), (28, 29)], 'more': [(26, 27, R('YY'))]}, {'r': [(28, 29), (31, 30), (32, 27)], 'more': [(25, 27, R('YYYY... ....YYY'))]},
          {'r': [(28, 29), (32, 28), (33, 23)], 'more': [(25, 23, R('.......Y ......Y. .....Y.. ...YY... YYY.....'))]},
          {'r': [(28, 29), (31, 30), (32, 27)], 'more': [(25, 27, R('YYYY... ....YYY'))]}])

PARCEL = R('..WW.WW.. .W..W..W. ..WWWWW.. TTTTWtttt TTttWtttu WWWWWWWWv ttttWttuu uuuuvuuuU')
WHO['serra'] = dict(
    build='woman', skin='brown', H=('tile', 2), A=('water', 3), C=('water', 3), drop=2, props={'parcel': (PARCEL, (4, 0)), 'ahead': (PARCEL, (3, 7))},
    head=(R('''....HHHhh....
               ..HH**Hhhhj..
               .HH*HHhhhhhj.
               .HHHhhfhhhhj.
               HHhhfffffhhhj
               HHhfffffffhhj
               Hhsf^fff^fsjj
               Hhsfefffefsjj
               hhjpfffffpjhj
               hhj.sfffs.jhj
               .hj.......jj.
               .jj.......j..'''),
          R('''....HHHhhh...
               ...H**Hhhhh..
               ..HH*HHhhhhj.
               .HHHhhhhhhff.
               .HHhhhhhjfff.
               .HHhhhhjff^f.
               .Hhhhhjssfeff
               .Hhhhhj.sfffp
               .hhhhhj..sff.
               .hhhhj.......
               ..hjj........'''),
          R('''....HHHhh....
               ..HH**Hhhhj..
               .HH*HHhhhhhj.
               .HHHhhhhhhhj.
               HHHhhhhhhhhhj
               HHhhhjhhhhhhj
               Hhhhhjhhhjhhj
               Hhhjhhhhhjhjj
               hhhjhhjhhhhjj
               hhjhhhjhhjhj.
               .hjhhjjhhjjj.
               ..jjhj.jhj...''')),
    over={0: (-4, 0, R('.TfffTt. ..TTt...')), 1: (0, 0, R('fTt'))},
    rest={0: {'l': [(18, 29), (16, 32), (18, 34)], 'r': [(28, 29), (30, 32), (28, 34)]}, 1: {'r': [(21, 29), (23, 33), (28, 33)]}},
    held={0: [('parcel', 'c', 0)], 1: [('ahead', 'r', 0)]}, faces={'sigh': [(3, 5, R('.jjfjj.')), (5, 9, R('mmm'))]},
    task=[{}, {'head': (0, 1)}, {'head': (0, 1), 'face': 'shut'}, {'face': 'sigh'}])

WHO['fenn'] = dict(
    build='man', skin='fair', H=('thatch', 5), A=('hair', 3), C=('timber', 3),
    head=((0, R('''....HHhhh....
                   ..HH**hhhhj..
                   .HH*HHhhhhhj.
                   .HHHhhhhhhhj.
                   .HhhhffhhhhjJ
                   .Hhfffffffhj.
                   .hsf^fff^fsj.
                   ..sfefffefs..
                   ...pfffffp..y
                   ....sffYYYYyo''')),
          (0, R('''...HHHhh.....
                   ..HH**hhhh...
                   .HHH*Hhhhhj..
                   .HHHhhhhhff..
                   .HHhhhhhjfff.
                   .Hhhjhhjff^f.
                   .hhjhhjssfeff
                   ..hjhj.sfffp.
                   ...j....sfYYy''')),
          (0, R('''....HHhhh....
                   ..HH**hhhhj..
                   .HH*HHhhhhhj.
                   .HHHhhhhhhhj.
                   HHHhhhhhhhhjJ
                   .HhhhjhhhjhjJ
                   .HhhhjhhhjhjJ
                   .hhjhhjhhjjj.
                   ..hjhhjhjjj..
                   ...sjjsjjs...
                   ....sssSs....'''))),
    over={0: (-4, 0, R('.uffFfu. .u.ff.U. .u....U. .u....U. .u....U. MMMYyMMK')), 1: (-3, 0, R('...u... ..u.... ..u.... ..u.... ..u....')), 2: (-4, 0, R('.u....U. ..u..U.. ...uU... ..u..U.. .u....U.'))},
    rest={0: {'l': [(17, 29), (16, 31), (19, 31)], 'r': [(29, 29), (30, 31), (27, 31)]}},
    faces={'nod': [(3, 6, R('fffffff eefffee'))], 'up': [(7, 8, R('..... sffff fffff')), (11, 7, R('.y'))]},
    task=[{'face': 'nod'}, {'face': 'nod', 'head': (0, 1)}, {'face': 'nod', 'head': (0, 1), 'down': 1}, {'head': (1, 0)}])

WHO['keeper'] = dict(
    build='stout_robe', skin='fair', H=('lilac', 4), A=('lilac', 3), X=('lilac', 3),
    props={'broom': (R('...tu... ...tu... ...tu... ...tu... ...tu... ...tu... ..rrrq.. .YyyyOo. .YyyOyo. YyYyoyoo YyoYyoOo YoyYo.oo'), (3, 4)),
           'broom_up': (R('Y.oY.y.o YyoYyoyo .YyOyyoo .Yyyyoo. ..rrrq.. ...tu... ...tu... ...tu... ...tu... ...tu... ...tu... ...tu... ...tu...'), (3, 9))},
    head=((0, R('''......XXxxz....
                   .uUu..xxxxzz.z.
                   uWkWu.xxxxxzz..
                   uVyVUXxxxxxzz..
                   .uvuUMM5MMKz...
                   ..XXXXx4xxxzzz.
                   XXXXxxxxxxxxzzz
                   .ZZzzzzzzzzzzZ.
                   ..WHfffffffhj..
                   ..Wsf^fff^fsj..
                   ..hsfefffefsj..
                   ...ppfffffpp...
                   ....sfffffs....
                   .....sffss.....''')),
          (0, R('''.....XXxz......
                   .zz.XXxxzz.....
                   ...uUuXxxz.....
                   ..uuWkWxxzz....
                   ..uUVVyxxxz....
                   ..uUMMMM54z....
                   .XXXXxxx4xxz...
                   XXXxxxxxxxxxzz.
                   ZZzzzzzzzzzzzZ.
                   .WHHhhhhhfff...
                   .WHHhhhhjff^f..
                   ..HHhhhjssfeff.
                   ..hhhhj.sfffp..
                   ...jj....sffs..''')),
          (0, R('''....XXxxz......
                   .z..XXxxxz.....
                   .zX.XXxxxz.uu..
                   ..XXXxxxxzuuUU.
                   ..MMMMMMMMuUU..
                   ..XXXXxxxxzzz..
                   XXXXxxxxxxxxzzz
                   .ZZzzzzzzzzzzZ.
                   ..WHHhhhhhHhj..
                   ..HHhhHhhhhhj..
                   ..HhhHhhhhhjj..
                   ...hhhHhhhjj...
                   ....hhhhhjj....
                   .....sssss.....'''))),
    rest={0: {'r': [(30, 30), (33, 31), (33, 29)]}, 1: {'r': [(21, 29), (27, 32), (32, 31)]}, 2: {'l': [(16, 30), (13, 31), (13, 29)]}},
    held={0: [('broom', 'r', 0)], 1: [('broom', 'r', 0)], 2: [('broom', 'l', 0)]}, give='l',
    task=[{'l': [(16, 30), (18, 32), (25, 32)], 'r': [(30, 30), (31, 32), (29, 30)], 'things': [('broom', 'r', 0)], 'front': 'l'}, {'l': [(16, 30), (18, 32), (23, 32)], 'r': [(30, 30), (31, 32), (27, 30)], 'front': 'l', 'air': [(17, 37, R('.v. v.v'))]},
          {'l': [(16, 30), (17, 32), (21, 32)], 'r': [(30, 30), (31, 32), (25, 30)], 'front': 'l', 'down': 0, 'air': [(14, 36, R('v.v. .v..'))]}, {'l': [(16, 30), (18, 32), (23, 32)], 'r': [(30, 30), (31, 32), (27, 30)], 'front': 'l'}])

# ---------------------------------------------------------------- Saltmere
WHO['brin'] = dict(
    build='man', skin='brown', H=('soot', 3), A=('blue', 1), C=('blue', 1), X=('blue', 3), props={'glass': (R('yY..... oyyYY.. .oooyLL ....oLL'), (1, 1)), 'glass_up': (R('..LL .yLL .Yy. .yo. Yy.. yo..'), (0, 4))},
    head=(R('''....HHHhh....
               ..HH**Hhhhj..
               .HH*HHhhhhhj.
               .HHHhhhhhhhj.
               .HhhffffffhjJ
               .hjfffffffjj.
               .jsf^fff^fsj.
               .hsfefffefsj.
               .hhpfffffphj.
               .hhhhfffhhhj.
               ..hH*hhhhhj..
               ..jhhhhhhjj..
               ....jhhhj....'''),
          R('''...HHHhhh....
               ..HH**Hhhhh..
               .HH*HHhhhhhj.
               .HHHhhhhhfff.
               .Hhhhhhhjfff.
               .Hhhhhhjff^f.
               .hhhhhjssfeff
               .jhhhjhsfffp.
               ..jhhhhhhffh.
               ...jhhhH*hhh.
               ....jhhhhhhj.
               ......jhhjj..'''),
          R('''....HHHhh....
               ..HH**Hhhhj..
               .HH*HHhhhhhj.
               .HHHhhhhhhhj.
               .HHhhhhhhhhjJ
               .HhhhhhhhhhjJ
               .hhhjhhhjhhj.
               .shhjhhhjhjs.
               .sshhhhhhjss.
               ..ssjhhhjss..
               ...sssssSs...''')),
    over={0: (-4, 0, R('AXWVWXab AaXWXaYb Aa.XX.ab Aa.Xx.Yb Aa....aB uuuYyuuU')), 1: (-3, 0, R('.AaaXX. .AaaaXX .....Yx ......a .....Y. uuuuuYU'))},
    rest={0: {'r': [(29, 29), (31, 32), (30, 31)]}, 1: {'r': [(21, 29), (25, 32), (28, 31)]}}, held={0: [('glass', 'r', 1)], 1: [('glass', 'r', 1)]},
    faces={'spy': [(3, 6, R('fff eef'))]},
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
    grin=[(4, 11, R('mWWWm'))],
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
    head=(R('''...HH.Hhh....
               ..H*Hh*hhj...
               ..HhjHhjhj...
               ...HHhhjj....
               ..HH*Hhhhj...
               .HH*HHhhhhj..
               .HHhhffhhhj..
               .Hhffffffhhj.
               .hsf^fff^fsj.
               .FsfefffefsF.
               ..spfffffps..
               ....sfffs....'''),
          R('''....HH.Hh....
               ...H*HhHhj...
               ...HhjHhjj...
               ....HHhhj....
               ...HH*Hhhh...
               ..HH*HHhhhh..
               .HHHhhhhhff..
               .HHhhhhhjfff.
               .Hhhhhhjff^f.
               .jhhhfFssfeff
               ..jjj.ssfffp.
               .......ssff..'''),
          R('''....HH.Hhh...
               ...H*Hh*hhj..
               ...HhjHhjhj..
               ....HTtTtj...
               ...HH*Hhhhj..
               ..HH*HHhhhhj.
               .HHHhhhhhhhj.
               .HHhhhjhhhhjJ
               .Hhhhjhhhjhj.
               .fhhjhhjhhjF.
               ..jhjhhjhjj..
               ....sssss....''')),
    over={0: (-4, 0, R('..fffs.. ..Afsb..'))},
    rest={0: {'r': [(28, 29), (31, 32), (33, 32)]}, 1: {'r': [(21, 29), (25, 32), (30, 32)]}, 2: {'l': [(18, 29), (15, 32), (13, 32)]}}, held={0: [('boot', 'r', 0)], 1: [('ahead', 'r', 0)], 2: [('left', 'l', 0)]},
    task=[{}, {'things': [('bite', 'r', 0)], 'head': (-1, 0)}, {}, {'things': [('bite', 'r', 0)], 'head': (-1, 0), 'face': 'shut'}])

WHO['marta'] = dict(
    build='woman', skin='fair', H=('tile', 3), A=('plaster', 4), C=('timber', 3), sleeve='wvV', line='V', bare=.45,
    props={'can': (R('.....4y ....43. ...43.. .4443.. 4544332 4544332 3433322'), (2, 6)), 'mallet': (R('uTTTu uttUU ..t.. ..t.. ..u..'), (2, 4))},
    head=(R('''....HHHhh....
               ..HH**hhhhj..
               .HHH*HjhhhhjJ
               HHHHhhfjhhhhj
               HHHhfffffhhhj
               HHhfffffffhhj
               Hhsf^fff^fsjj
               hhsfefffefsjJ
               hhjpfffff2jjJ
               .j..sfffs.j..'''),
          R('''....HHHhh....
               ...HH**hhhh..
               ..HHH*Hhhhhj.
               .HHHHhhhhhff.
               .HHHhhhhjfff.
               .HHhhhhjff^f.
               .Hhhhhjssfeff
               .hhhhhj.sfffp
               .jhhhj...sff.
               ..jjj........'''),
          R('''....HHHhh....
               ..HH**hhhhj..
               .HHH*HhhhhhjJ
               HHHHhhhhhhhhj
               HHHhhhjhhhhhj
               HHhhhjhhhjhhj
               Hhhhjhhhhjhjj
               hhhhjhhjhhjjJ
               hhjhhhjhhjhjJ
               .jj.sssss.jJ.''')),
    over={0: (-4, 0, R('oWfffsV. .oXXXxv. .XoxxxxV .XxoxxxV .uuuoUU.')), 1: (-3, 0, R('...wff. ...XXx. ..oXxxx ..oxxxx uuuuuUU')), 2: (-4, 0, R('.....To. ....To.. ...To... ..To.... .uTuuuU.'))},
    X=('timber', 4), low={0: (-4, 5, R('.XxxxxxZ .Xxllixz XxLklixz XxxxxxzZ xxzxxxzZ')), 1: (0, 5, R('Xxxz Xxxz Xxxxz Xxxxz xxxzz'))},
    rest={0: {'r': [(28, 29), (31, 31), (31, 28)]}, 1: {'r': [(21, 29), (26, 33), (31, 33)]}}, held={0: [('can', 'r', 0)], 1: [('can', 'r', 0)]},
    faces={'close': [(3, 6, R('fffffff eefffef'))]},
    task=[{}, {'r': [(28, 29), (32, 30), (32, 27)], 'head': (1, 0), 'face': 'close'}, {'r': [(28, 29), (32, 30), (32, 27)], 'head': (1, 0), 'face': 'close', 'air': [(39, 21, R('y'))]}, {'r': [(28, 29), (32, 30), (32, 28)], 'air': [(39, 26, R('y'))]}])

WHO['wenna'] = dict(
    grin=[(5, 9, R('mWm'))],
    build='bent_robe', skin='fair', H=('plaster', 5), A=('blue', 1), C=('blue', 1), props={'post': (R('..uu.. .uTtU. .uttU. ..uU.. .uTtU. uTttUU .YYyo. .uttU. .uttU. .uttU. .uttU. .uttU. .uttU. .uttU. .uttU. .uttU.'), (2, 9))},
    head=(R('''....WWwWw....
               ..WWwvWWwvw..
               .WwWWwWwwWwv.
               .WvwWwwfwWvwv
               WwWwfffffwWwv
               WvwfffffffwWv
               wWsf^fff^fsvw
               .vsfefffefsv.
               ..ppfffffpp..
               ...sfffffs...
               ....sffss....'''),
          R('''....WWwWw....
               ..WWwWwvWwv..
               .WwvWWwvwWwv.
               WwWwvwWWwvff.
               WvwWWwvwvfff.
               WwWvwWwvff^f.
               wvwWwvwssfeff
               .wvwvw.sfffp.
               ...vv...sffs.'''),
          R('''....WWwWw....
               ..WWwvWWwvw..
               .WwWWwWwwWwv.
               .WvwWwvWwwvwv
               WwWwvWWwvWwvw
               WvwWWwvwWwvwv
               wWwvwWWwvwWvw
               .vwWwvwWwvwv.
               .wvwvWwvwvv..
               ...vwvvwv....
               ....sssss....''')),
    over={0: (-4, 0, R('..WffW.. ..WWWw.. ...Ww...')), 1: (-3, 0, R('...Wff. ...WWW.'))},
    rest={0: {'r': [(28, 30), (31, 33), (32, 31)]}, 1: {'r': [(22, 30), (28, 33), (35, 32)]}, 2: {'l': [(18, 30), (15, 33), (14, 31)]}}, held={0: [('post', 'r', 0)], 1: [('post', 'r', 0)], 2: [('post', 'l', 0)]}, give='l',
    task=[{}, {'down': 1, 'head': (0, 1)}, {'head': (0, -1), 'air': [(14, 24, R('l'))]}, {'down': 1, 'head': (0, 1), 'air': [(13, 27, R('l'))]}])

WHO['hob'] = dict(
    build='man', skin='tan', H=('thatch', 5), A=('red', 3), C=('timber', 3), bare=.5, props={'net': (R('..tTTTt.. .TTqqqTu. TTqTqTqTu TqqqTqqqu TTqTqTqTu .tTqqqTu. ..uuuuu..'), (4, 2))},
    head=(R('''...HH.Hh.....
               ..H*HhHhhj...
               .HH*HhhhhhjJ.
               .HHhhfhRRhhj.
               .HhffffpPffj.
               .hsf^fff^fsj.
               .FsfefffefsF.
               ..pPfffffPp..
               ...sfffffs...
               ....sffss....'''),
          R('''....H.Hh.....
               ...H*HhHhh...
               ..HH*Hhhhhh..
               .HHHhhhhhhRR.
               .HHhhhhhjfPf.
               .Hhhhhhjff^f.
               .hhhfFjssfeff
               ..hjrsssfffP.
               .....rs.sfff.'''),
          R('''....HH.Hh....
               ...H*HhHhhj..
               ..HH*Hhhhhj..
               .HHHhhhhhhhj.
               .HHhhhhhhhhjJ
               .HhhjhhhjhhjJ
               FfhhjhhhjhjfF
               ..hjhhjhhjj..
               ..prhjjhjrP..
               ...rrrrrrs...
               ....rrrrs....''')),
    over={0: (-4, 0, R('..fsss.. ...rr... ........ ........ ........ TuTuTuTu'))},
    held={0: [('net', 'l', 0)], 1: [('net', 'r', 0)], 2: [('net', 'r', 0)]}, give='r',
    faces={'ow': [(3, 5, R('fffffff eefffee')), (5, 8, R('mmm'))]},
    task=[{}, {'r': [(29, 29), (32, 28), (31, 21)]}, {'r': [(29, 29), (32, 27), (29, 20)], 'face': 'ow'}, {'r': [(29, 29), (32, 27), (30, 19)], 'face': 'ow'}])

WHO['smuggler'] = dict(
    grin=[(5, 10, R('mWm'))],
    build='man', skin='fair', H=('soot', 3), A=('soot', 2), C=('soot', 1), X=('wine', 2), key={'y': C('flame', 2)},
    head=((0, R('''WWw..AAaa....
                   .Wwwaaaaab...
                   ..vAAaaaaab..
                   .AAAaaaaaaab.
                   .AAaaBBBaaab.
                   AAaaBBBBBaabB
                   AaaBfffffBaab
                   AaBf^fffjfBab
                   AaBsefffeeBab
                   AaaBpfffpBaab
                   .aaaBsfsBaab.
                   ..aabbYbbaB..''')),
          (0, R('''...AAaaWW....
                   .AAAaaWWaab..
                   .AaaavwaaaBb.
                   AAaaaaaabBBb.
                   AaaaaaabBBBb.
                   Aaaaaabbsfff.
                   AaaaabBsff^f.
                   AaaaabBssfeff
                   .aaaabBBsfffp
                   .aaaaabBBsff.
                   ..aaaabbBBb..
                   ...babbbbYb..''')),
          (0, R('''.....Aa...ww.
                   ....AAaa.wW..
                   ...AAaaabWw..
                   ..AAAaaaaab..
                   .AAAaaaaaaab.
                   .AAaaabaaaabB
                   AAaaaabaaaabB
                   AaaaaabaaabaB
                   AaaaabaaaabbB
                   .aaaabaabaab.
                   ..aaaabaabB..
                   ...bbbbbbB...'''))),
    over={0: (-4, 1, R('...BB... ...BB... ...BB... ...BB... uuuYyuUU'))},
    props={'flap': (R('xxxxxxxx xWxWxWxz xWxWxWxz x4x4x4xz x3x3x3xz xxxxxxzz zzzzzzzz'), (7, -1))}, rest={0: {'r': [(29, 29), (33, 29), (35, 29)]}}, held={0: [('flap', 'r', 0)]}, give='l',
    faces={'look': [(3, 7, R('fjfff^f eefffes'))]},
    task=[{}, {'things': [], 'face': 'look', 'l': [(17, 29), (16, 31), (17, 31)], 'r': [(29, 29), (30, 31), (29, 31)]},
          *[{'things': [], 'l': [(17, 29), (14, 30), (14, 33)], 'r': [(29, 29), (32, 30), (32, 33)], 'more': [(16, 28, R('.kkkkkkkkkkkkkk. kzx4x4xkkx4x4xzk kzx4x4xkkx4x4xzk kzx3x3xkkx3x3xzk kzxxxxxkkxxxxxzk kzzzzzzkkzzzzzzk'))]}] * 2])

# ---------------------------------------------------------------- the Blackiron hills
WHO['garrick'] = dict(
    build='stout', skin='tan', H=('soot', 3), A=('wine', 3), C=('soot', 2),
    props={'pick': (R('...44444... .554433332. 54..tu..322 4...tu....2 ....tu..... ....tu..... ....tu..... ....tu..... ....tu..... ....tu..... ....tU..... ....uU.....'), (4, 8)),
           'back': (R('...554............ ..544u............ ..54TTuu.......... .54.uTTTuu........ .54...uTTTuu...... .44......TTTuu.... ..43.......TTTuu.. ...3.........TTTuu'), (15, 7))},
    head=(R('''..H.HH.h.h...
               .HHHHhhhhhj..
               .HHH*HhhhhhjJ
               .HhhffffffhjJ
               .Hh333f333hj.
               .hsf^fff^fsj.
               .FsfefffefsF.
               ..spffFffps..
               ..HHhhFhhhj..
               .HH*hhjhhhhj.
               .Hhhjsssjhhj.
               ..hj.sff..jj.'''),
          R('''.H.HH.hh.....
               .HHHHhhhhh...
               .HHH*Hhhhhh..
               .HHhhhhhffff.
               .Hhhjhhjf333.
               .hhjhhjsff^f.
               .jhjfFjssfeff
               ..jj.ssffffp.
               ....sshHH*hh.
               .....hhhhhhhj
               ......jhhjjj.
               .......sff...'''),
          R('''..H.HH.h.h...
               .HHHHhhhhhj..
               .HHH*HhhhhhjJ
               .HHhhhhhhhhjJ
               .Hhhjhhhjhhj.
               .hhhjhhhjhjj.
               FfhhhjhhjhjsF
               .shhjhhjhjjs.
               .hjjjjjjjjjh.
               .hj.sssss.jh.
               ....ssssS....''')),
    over={0: (-6, 0, R('....ffss.... ....bffb.... .WbWbW...... .WbWbW...... ............ .uuuuyuuuuU.'))},
    rest={0: {'r': [(30, 30), (33, 32), (33, 30)]}, 1: {'l': [(23, 29), (22, 31)]}, 2: {'l': [(16, 30), (13, 32), (13, 30)]}},
    held={0: [('pick', 'r', 0)], 1: [('back', 'l', 0)], 2: [('pick', 'l', 0)]},
    task=[{}, {'r': [(30, 30), (33, 29), (34, 26)]}, {'r': [(30, 31), (33, 34), (34, 32)], 'down': 1, 'face': 'shut', 'air': [(29, 23, R('Y')), (40, 24, R('.y Y.'))]}, {'r': [(30, 30), (33, 32), (33, 31)]}])

WHO['dagny'] = dict(
    build='lass', skin='fair', H=('hair', 2), A=('tile', 3), C=('timber', 2), props={'ore': (R('.zXz. zXWxz xxzXz zzxzz .zzz.'), (1, 4))}, X=('lilac', 2),
    head=(R('''....HHHhh....
               ..HH**Hhhhj..
               .HH*HHhhhhhj.
               .UyYYyUyYYyU.
               .UyLlyUyLlyU.
               .Hhfffffffhj.
               .hsf^fff^fsj.
               .hsfefffefsj.
               .hhp2ffffphj.
               .j..sfffs.jj.'''),
          R('''....HHHhh....
               ...HH**Hhhh..
               ..HH*HHhhhhh.
               .UUUUUUUyYYy.
               .HhhhhhUyLly.
               .Hhhhhhhjfff.
               .Hhhhhhjff^f.
               .hhhhjjssfeff
               .jhhj..s2fffp
               ..jj.....sff.'''),
          R('''....HHHhh....
               ..HH**Hhhhj..
               .HH*HHhhhhhj.
               .UUUUUUUUUUU.
               .HhhhhhhhhhjJ
               .HhhjhhhhjhjJ
               .Hhhjhhhjhhj.
               .hhhhjhhjhjj.
               .hjhhjhhjjj..
               .j...sss..j..''')),
    over={0: (-4, 0, R('WWwwwwvV .WWwwwV. .uWwwV.. ..uwV... ...u....')), 1: (-3, 0, R('WWwwwwV .u.Wwwv ..u.wV. ...u... ....u..')), 2: (-4, 0, R('.WwwwvV. ....u... ...u.... ..u..... .u......'))},
    rest={0: {'r': [(28, 29), (31, 31), (32, 28)]}, 1: {'r': [(21, 29), (26, 32), (30, 30)]}}, held={0: [('ore', 'r', 0)], 1: [('ore', 'r', 0)]},
    faces={'down': [(1, 3, R('HHhhhhhhhhj Hhhhhfhhhhj')), (1, 6, R('UyYYyUyYYyU UyLlyUyLlyU'))]},
    task=[{}, {'r': [(28, 29), (31, 29), (31, 24)]}, {'r': [(28, 29), (31, 29), (31, 23)], 'face': 'down'}, {'r': [(28, 29), (31, 29), (31, 24)], 'face': 'down', 'air': [(33, 17, R('.W. WWW .W.'))]}])

WHO['brann'] = dict(
    build='stout', skin='fair', H=('tile', 3), A=('khaki', 4), C=('timber', 3), drop=2, props={'biscuit': (R('.TT. TuTt TTtu .tt.'), (1, 3)), 'biscuit2': (R('.T.. Tut. TTtu .tt.'), (1, 3)), 'tin': (R('.LLLLLl. llllllli iiiYyiiI iiiyoiiI IIIIIIII'), (1, 2))},
    head=(R('''....HHHhh....
               ..HH**hhhhj..
               .HH*Hhhhhhhj.
               .HHhffffffhj.
               .Hhjjfffjjhj.
               .hsf^fff^fsj.
               .hsfefffefsj.
               .hhpfsFsfphj.
               .HHhhhhhhhhj.
               .H*hThhhThhj.
               .hhhhhhhhhjj.
               ..hhhThhhhj..
               ...jhhhhjj...'''),
          R('''...HHHhhh....
               ..HH**hhhhh..
               .HH*Hhhhhhff.
               .HHhhhhhjfff.
               .Hhhhhhjfjjj.
               .hhhhhhsff^f.
               .hhhfFjssfeff
               .jhhhjjsfffp.
               ..jHHhhhhhhh.
               ...H*hThhhhhj
               ...hhhhhhThj.
               ....hhThhhj..
               .....jhhhj...'''),
          R('''....HHHhh....
               ..HH**hhhhj..
               .HH*Hhhhhhhj.
               .HHhhhhhhhhj.
               .Hhhhhhhhhhj.
               .Hhhjhhhjhhj.
               .hhhjhhhjhhj.
               .Fhhhjhhjhjf.
               .shhjhhjhjjs.
               .Hjhjhhjjhhj.
               .hhj.sss.jhj.
               ..hj.sss..j..
               .............''')),
    rest={0: {'r': [(30, 30), (32, 32), (33, 30)], 'l': [(16, 30), (14, 32), (16, 34)]}, 1: {'r': [(21, 29), (25, 32), (30, 31)]}}, held={0: [('biscuit', 'r', 0), ('tin', 'l', 0)], 1: [('biscuit', 'r', 0)]}, gives='biscuit',
    faces={'chew': [(3, 5, R('fffffff eefffee')), (5, 8, R('hjjjh'))], 'open': [(5, 8, R('hmmmh')), (5, 9, R('hmmmh'))]},
    task=[{}, {'r': [(30, 30), (33, 30), (29, 27)], 'face': 'open'}, {'r': [(30, 30), (32, 32), (32, 31)], 'things': [('tin', 'l', 0), ('biscuit2', 'r', 0)], 'face': 'chew'}, {'r': [(30, 30), (32, 32), (32, 31)], 'things': [('tin', 'l', 0), ('biscuit2', 'r', 0)], 'face': 'chew', 'head': (0, 1), 'air': [(30, 33, R('T..T .T.'))]}])

WHO['pell'] = dict(
    build='man', skin='fair', H=('stone', 4), A=('soot', 3), C=('soot', 2), X=('flame', 3),
    head=((2, R('''...Hh.HH.h.......
                   .HHhHHhhHhj......
                   .HH*HHhhhhhj.....
                   .HhhffffffhjJ....
                   .hsWWWfWWWsj.....
                   .Fsf^fff^fsF.XX..
                   .ssfefffefssXXkO.
                   ..spfffffps.XXXx.
                   ..2sfffffs2xXXx..
                   ...22fff22x..z...''')),
          (-2, R('''.......Hh.HHhh...
                    ......HHhHHhhhh..
                    .....HH*HHhhhhff.
                    .....HHhhhhhjfff.
                    .XX..HhhhhhjfWWW.
                    OkXX.hhhhjjsff^f.
                    XXXx.hhhfFjssfeff
                    .xXXxjjj.22sfffp.
                    ..z.xx...222sff..''')),
          (-2, R('''.......Hh.HH.h...
                    ......HHhHHhhHhj.
                    .....HH*HHhhhhhj.
                    .....HHhhhhhhhhjJ
                    .....HhhjhhhjhhjJ
                    .XX..Fhhjhhhjhjf.
                    OkXX.shhhjhhjjjs.
                    XXXx..hjhhjhjjj..
                    .xXXx..jjsssjj...
                    ..z.xx..sssss....'''))),
    over={0: (-4, 0, R('.uAffaU. ..uaaU.. ...uU... ..T..... ........')), 1: (-3, 0, R('..u.ff. ..u.... ..u....')), 2: (-4, 0, R('..u..U.. ...uU... ...uU...'))},
    props={'seed': (R('.y. yYy'), (1, 2))}, rest={0: {'l': [(17, 29), (14, 32), (17, 34)], 'r': [(29, 29), (32, 32), (33, 29)]}, 1: {'r': [(21, 29), (25, 32), (29, 31)]}}, held={0: [('seed', 'r', 0)], 1: [('seed', 'r', 0)]}, give='l',
    task=[{}, {'air': [(37, 12, R('WWW W.W W.W'))]}, {'down': 1, 'face': 'shut'}, {'air': [(38, 9, R('.WW .W. WW.'))]}])

# While his canary is lost down the shafts: the same man, nobody on his shoulder.
WHO['pell-alone'] = {**WHO['pell'], 'head': tuple((dx, [''.join('.' if ch in 'XxOkz' else ch for ch in row) for row in rows]) for dx, rows in WHO['pell']['head'])}

WHO['snikt'] = dict(
    nightcap=(3, 'red'),
    build='child', skin='goblin', H=('leaf', 3), A=('red', 2), C=('timber', 2), key={'Y': (C('flame', 3), C('flame', 4)), 'y': (C('flame', 2), C('flame', 3))},
    head=((0, R('''....TtYtuu....
                   ...TttWtttuU..
                   ...KKKwKKKKK..
                   .TTTttttttttuU
                   GG.ffffffffs.n
                   .GGfffffffsnn.
                   ..gff^fff^fsn.
                   ..ngfefffefsn.
                   ....pfffffps..
                   .....sWfWs....''')),
          (1, R('''....TtYu......
                   ...TttWtuU....
                   ...KKKwKKK....
                   .TTTttttttuU..
                   GG..fffffff...
                   .GGGfffff^f...
                   ..nggfFffeff..
                   ...nnssffffp..
                   ......sfWff...''')),
          (0, R('''.....Ttu......
                   ....TTttu.....
                   ....TtttuU....
                   ....KKKKKK....
                   ..TTTtttttuUU.
                   GG..ffffffs.nn
                   .GGgffffffsnn.
                   ..ngfffffssn..
                   ....sffffss...
                   .....ssss.....'''))),
    props={'bun': (R('.Tt. TtuT tTtu .uu.'), (1, 3))}, rest={0: {'l': [(18, 32), (15, 34), (14, 32)]}}, held={0: [('bun', 'l', 0)]}, give='r',
    task=[{}, {'r': [(27, 32), (31, 31), (32, 26)]}, {'r': [(27, 32), (32, 29), (31, 22)]}, {'r': [(27, 32), (32, 29), (31, 21)], 'face': 'shut'}])

# Asked to take his hat off: there was another under it.
UNDER_HAT = {0: R('''......YW......
                   ....TttuuU....
                   ...KKKKKKKK...
                   ...ffffffffs..'''), 1: R('''.....TYu.....
                   ....TttuuU....
                   ...KKKKKKKK...
                   ...hffffffs...'''), 2: R('''.....TttU.....
                   ....TttuuU....
                   ...KKKKKKKK...
                   ...fffffffs...''')}
WHO['snikt-small'] = {**WHO['snikt'], 'head': tuple((dx, UNDER_HAT[i] + rows[4:]) for i, (dx, rows) in enumerate(WHO['snikt']['head']))}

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
               ..HH**hhhhj..
               .HH*HHhhhhhj.
               .HHhhfhhhhhjJ
               .HhhfffffhhjJ
               .Hhfjfffjfhj.
               .hsf^fff^fsj.
               .hsfefffefsj.
               ..hpffffLpj..
               ....sfffs....'''),
          R('''...HHHhhh....
               ..HH**hhhhh..
               .HHH*Hhhhhhj.
               .HHHhhhhhhff.
               .HHhhhhhjffj.
               .Hhhjhhjff^f.
               .hhhjhjssfeff
               .hhjhj.sfLfp.
               ..jj....sff..'''),
          R('''....HHHhh....
               ..HH**hhhhj..
               .HH*HHhhhhhj.
               .HHHhhhhhhhjJ
               .HHhhjhhhhhjJ
               .HhhhjhhhjhjJ
               .Hhhjhhhjhhj.
               .hhhjhhjhhjj.
               ..hjhhjhhjj..
               ...j.sssj....
               ....sssss....''')),
    over={0: (-4, 0, R('..bsfB.. ...sB...'))},
    behind={0: (-16, 0, YOKE), 2: (-16, 0, YOKE)}, rest={0: {'r': [(29, 29), (30, 32), (28, 32)], 'l': [(17, 29), (15, 32), (13, 29)]}, 1: {'r': [(21, 29), (24, 32), (27, 32)]}, 2: {'r': [(29, 29), (31, 32), (33, 29)]}},
    held={0: [('locket', 'r', 0)], 1: [('pail', 'r', 0), ('locket', 'r', 0)]}, give='r',
    faces={'sob': [(3, 6, R('fffffff eefffee'))]},
    task=[{}, {'r': [(29, 29), (30, 31), (27, 31)], 'head': (0, 1)}, {'r': [(29, 29), (30, 31), (27, 31)], 'head': (0, 1), 'face': 'sob', 'air': [(29, 31, R('l l'))]}, {'r': [(29, 29), (30, 31), (27, 31)], 'head': (0, 1), 'face': 'sob', 'air': [(30, 35, R('l.l'))]}])

WHO['mabel'] = dict(
    build='woman', skin='tan', H=('soot', 3), A=('water', 3), C=('water', 3), X=('hair', 3), props={'pie': (R('..YyyYo.. .YykykyO. YyyyyyyOq rqrrrqrqQ .TtttttU. ..TtttU..'), (4, 5))},
    head=((-1, R('''Tt............
                    uTt.......Hh..
                    .uTtHh...HHhj.
                    ..uTtj...Hhhj.
                    ...hjHHHhhjj..
                    ...HH**Hhhhj..
                    ..HH*HHhhhhhj.
                    ..HHhhffhhhhj.
                    ..Hhffffffhhj.
                    ..hsf^fff^fsj.
                    ..hsfefffefsj.
                    ...hpfffffpj..
                    .....sfffs....''')),
          (-1, R('''uTt...........
                    .uTt.HHh......
                    ..uTHHhhj.....
                    ...uhhhjHh....
                    ....HH**Hhhh..
                    ...HH*HHhhhhh.
                    ..HHHhhhhhhff.
                    ..HHhhhhhjfff.
                    ..Hhhhhhjff^f.
                    ..jhhfFjssfeff
                    ...jjj.ssfffp.
                    ........ssff..''')),
          (-1, R('''...........tT.
                    ..........uTt.
                    ..Hh.....HuT..
                    .HHhj...HHhu..
                    .Hhhj...Hhhj..
                    ..hjHHHhhhj...
                    ...HH**Hhhhj..
                    ..HH*HHhhhhhj.
                    ..HHhhhhhhhhj.
                    ..Hhhhjhhhjhj.
                    ..fhhhjhhjhjf.
                    ..shhjhhjhjjs.
                    ...jjjhhjjjj..
                    .....sssss....'''))),
    over={0: (-4, 0, R('AWffffWb .WwwwwW. .WWwwwv. .WWwwwv. .wwwwwV.')), 1: (-3, 0, R('..aWff. ...WWww ...Wwww ...Wwww .uuwwwv')), 2: (-4, 0, R('.Wa..aw. ..WaaW.. ...WW... .WWwwWv. ...Ww...'))},
    low={0: (-4, 5, R('.WWwwwv. .WWwwwv. .WWwwwv. WWWwwwvv vwwwwvvV')), 1: (0, 5, R('Wwwv WWwv WWwwv WWwwv vwvvV')), 2: (-2, 5, R('W.Wv W..w'))},
    rest={0: {'r': [(28, 29), (32, 30), (32, 27)]}, 1: {'r': [(21, 29), (27, 33), (33, 32)]}, 2: {'l': [(18, 29), (14, 30), (14, 27)]}}, held={0: [('pie', 'r', 0)], 1: [('pie', 'r', 0)], 2: [('pie', 'l', 0)]}, give='l',
    faces={'smell': [(4, 9, R('fffffff eefffee'))]},
    task=[{'air': [(33, 15, R('.v. v.. .v.'))]}, {'air': [(33, 14, R('v.. .v. v.. .v.'))], 'r': [(28, 29), (31, 30), (30, 27)]}, {'air': [(32, 14, R('.v. v.. .v. v..'))], 'r': [(28, 29), (31, 30), (30, 27)], 'face': 'smell', 'head': (1, 0)}, {'air': [(33, 15, R('v.. .v. v..'))], 'r': [(28, 29), (31, 30), (30, 27)], 'face': 'smell', 'head': (1, 0)}])

SHOULDERED = (R('.uu............... uTTuu............. .5TTTuu........... 5554TTTuu......... 554443.TTTuu...... .54433...TTTuu.... ..433......TTTuu.. .............TTTuu'), (15, 7))
WHO['guard'] = dict(
    build='man', skin='fair', H=('lilac', 4), A=('water', 4), C=('soot', 3), X=('stone', 5),
    props={'axe': (R('.uu..5 .tu.55 .tu455 .tu434 .tu433 .tu.33 .tu..3 .tu... .tu... .tu... .tu... .tu... .tu... .tu... .tU... .uU...'), (1, 10)), 'back': SHOULDERED},
    head=(R('''......5443.....
               ....55444332...
               ...5544443322..
               ...3333322211..
               ...hhfffffhhj..
               ....WWWfWWWj...
               .W..f^fff^fs.W.
               WW.sfefffefs.WH
               WWW.pffFffp.WWh
               .WWWWWWWWWWWHh.
               ..WHHHHWHHHhh..
               ......sffs.....'''),
          R('''....5443......
               ..55444333....
               .5544433332...
               .3333222211...
               .Hhhhhhhfff...
               .hhhhhhfWWWW..
               .hhhhfjsff^f.W
               ..jhhfFssfeffW
               ...jj.sffpfWWW
               ......sWWWWWW.
               .......HHWHh..
               ........sff...'''),
          R('''......5443.....
               ....55444332...
               ...5544443322..
               ...3333222111..
               ...Hhhhhhhhhj..
               ....hhhjhhhj...
               .W.fhhhjhhjf.H.
               WW.shhjhhjjs.HH
               WWH.jjhhjjj.WHh
               .WW...sss...Hh.
               ......sss......
               ...............''')),
    over={0: (-4, 0, R('..5443.. .X..x.. ........ ........ ........ 1111Yy11')), 1: (-3, 0, R('.5443.. ....... ....... ....... ....... 1111111'))},
    rest={0: {'r': [(29, 29), (32, 32), (33, 31)]}, 1: {'l': [(23, 29), (22, 31)]}, 2: {'l': [(17, 29), (14, 32), (13, 31)]}},
    held={0: [('axe', 'r', 0)], 1: [('back', 'l', 0)], 2: [('axe', 'l', 0)]}, give='l',
    faces={'yawn': [(4, 6, R('fffffff eefffee')), (6, 10, R('mmm')), (7, 11, R('m'))], 'yawn2': [(4, 6, R('fffffff eefffee'))]},
    task=[{'face': 'yawn2'}, {'face': 'yawn', 'head': (0, -1)}, {'face': 'yawn', 'head': (0, -1), 'l': [(17, 29), (15, 31), (20, 29)], 'front': 'l'}, {'face': 'yawn2', 'l': [(17, 29), (15, 31), (20, 28)], 'front': 'l'}])

WHO['ulla'] = dict(
    build='lass', skin='fair', H=('stone', 5), A=('stone', 2), C=('stone', 1), X=('stone', 4), sleeve='543', line='1',
    head=(R('''....HHHhh....
               ..HH*HHhhhj..
               .HHH*hjhhhhj.
               .HHhhfjfhhhj.
               HHhhfffffhhjJ
               HHhfffffffhjJ
               Hhsf^fff^fsjJ
               Hhsfefffefsjj
               Hhjpfffffpjhj
               hhj.sfffs.jhj'''),
          R('''...HHHhhh....
               ..HH**Hhhhh..
               .HH*HHhhhhhj.
               .HHHhhhhhhff.
               HHHhhhhhjfff.
               HHhhhhhjff^f.
               HHhhjhjssfeff
               Hhhhjhj.sfffp
               hhhjhj...sff.'''),
          R('''....HHHhh....
               ..HH*HHhhhj..
               .HHH*Hhhhhhj.
               .HHhhhhhhhhj.
               HHHhhjhhhhhjJ
               HHhhhjhhhjhjJ
               HHhhjhhhhjhjJ
               Hhhhjhhjhhjjj
               Hhhjhhhjhhjhj
               .hjjhhjjhjjj.''')),
    over={0: (-4, 0, R('BaffffaB .A.Yy.bB ........ ...yo... ........ 1111Yy11')), 1: (-3, 0, R('..aaff. ....... ....... ....... ....... 1111111'))},
    behind={0: (-13, 5, R('.....Yo ....KK. ...Ku.. ..KK... .KK.... KK.....')), 1: (-11, 5, R('.....Yo ....KK. ...Ku.. ..KK... .KK.... KK.....')), 2: (6, 5, R('oY..... .KK.... ..uK... ...KK.. ....KK. .....KK'))},
    rest={0: {'l': [(18, 29), (15, 31), (17, 33)]}}, give='r',
    task=[{}, {'r': [(28, 29), (32, 28), (30, 22)]}, {'r': [(28, 29), (32, 28), (29, 21)]}, {'r': [(28, 29), (32, 28), (29, 21)], 'face': 'shut'}])

WHO['monk'] = dict(
    build='robe', skin='fair', H=('lilac', 4), A=('soot', 4), props={'bell': (R('.uu.. .YY.. YYyo. YYyo. YYyoo ooooo ..o..'), (1, 0)), 'bell2': (R('..uu. ..YY. .YYyo .YYyo YYyoo ooooo .o...'), (2, 0)), 'bell3': (R('uu... YYo.. YYyo. YYyo. YYyoo ooooo ...o.'), (0, 0))},
    head=(R('''....FFFff....
               ..FFFFfffff..
               .FFFffffffss.
               .FFffffffffs.
               .fsWWWfWWWss.
               .Fsf^fff^fsF.
               .ssefefefess.
               ...pfffffp...
               ...sfffffs...
               ....sfffs....'''),
          R('''....FFFff....
               ..FFFFFffff..
               .FFFffffffff.
               .FFfffffffff.
               .ffffffffWWW.
               .ffffsffff^f.
               .sffFfssfefef
               ..sss.ssffffp
               ......sssfff.
               ........sff..'''),
          R('''....FFFff....
               ..FFFFfffff..
               .FFFffffffss.
               .FFffffffffs.
               .Fffffffffss.
               .fffffffffss.
               FfffffffffssF
               .sffffffffss.
               ..sffSSSsss..
               ...ssssssS...
               ....sssss....''')),
    over={0: (-4, 0, R('.AAAAab. ..aBBa..'))},
    rest={0: {'l': [(18, 29), (14, 31), (11, 28)]}, 1: {'r': [(21, 29), (26, 32), (32, 29)]}, 2: {'r': [(28, 29), (32, 31), (34, 28)]}}, held={0: [('bell', 'l', 0)], 1: [('bell', 'r', 0)], 2: [('bell', 'r', 0)]},
    task=[{}, {'things': [('bell2', 'l', 0)], 'l': [(18, 29), (14, 29), (11, 25)]}, {}, {'things': [('bell3', 'l', 0)], 'l': [(18, 29), (14, 29), (11, 25)], 'air': [(5, 23, R('Y.. .Y. Y..'))]}])

# ---------------------------------------------------------------- the Frostgate, and those who live alone
WHO['gunnar'] = dict(
    build='stout', skin='pale', H=('thatch', 4), A=('blue', 3), C=('timber', 3), X=('timber', 3), drop=2,
    head=(R('''....WWWww....
               ..WWWWWwwwv..
               .WWWWWwwwwwv.
               .WvWWvWwwvwv.
               .Hhvfffffvhj.
               .HHHhfffhhhj.
               .hsf^fff^fsj.
               .hsfefffefsj.
               .hhpffRffphj.
               .HHhhhhhhhhj.
               .H*hhhWhhhhj.
               .hhhWhhhWhjj.
               ..hhhhhhhhj..
               ..vj.hhj.vj..'''),
          R('''....WWWww....
               ..WWWWWwwww..
               .WWWWWwwwwwv.
               .WvWWvWwwvww.
               .HhvhWhhfff..
               .HhhhhhhjHHh.
               .hhhhhhjff^f.
               .hhhfFjssfeff
               .jhhhjssffpRR
               ..jHHhhhhhhR.
               ...H*hhWhhhh.
               ...hhhhhhhWh.
               ....hhWhhhj..
               .....vhjhv...'''),
          R('''....WWWww....
               ..WWWWWwwwv..
               .WWWWWwwwwwv.
               .WvWWvWwwvwv.
               .HhvhhWhhvhj.
               .HHhhjhhhhhj.
               .HhhhjhhhjhjJ
               .hhhjhhhjhhjJ
               .hhhjhhjhhhj.
               .hjhhjhhjhjj.
               .hhjhhjhhjhj.
               ..hjhjhhjjj..
               ...jjj.jjj...
               .............''')),
    over={0: (-6, 0, R('.xXxzxXxxzz. xXzxXxxzxxzZ .xz.xx.xz.z. ............ ............ .uuuuYyuuuU.')), 1: (-5, 0, R('.xXxzxXxz. xXzxXxzxzZ .xz.xx.xz. .......... .......... .uuuuuuuU.')), 2: (-6, 0, R('.xXxzxXxxzz. xXzxXxxzxxzZ xXxxzxXxxzxZ .xz.xx.xz.z. ............ .uuuuuuuuuU.'))},
    rest={0: {'l': [(16, 30), (16, 33), (21, 34)], 'r': [(30, 30), (30, 33), (25, 33)]}},
    faces={'cold': [(3, 6, R('fffffff eefffee'))], 'puff': [(5, 9, R('mmm'))]},
    task=[dict(l=[(16, 30), (16, 33), (21, 33 + d)], r=[(30, 30), (30, 33), (25, 33 - d)], head=(x, 0), face=face, air=[at] if at else [])
          for d, x, face, at in ((0, 0, 'cold', None), (1, 1, 'cold', None), (0, 0, 'puff', (31, 26, R('.WW. WWWW .WW.'))), (1, 1, 'puff', (34, 24, R('.vv. vWWv .vv.'))))])

WHO['linnea'] = dict(
    build='woman', skin='fair', H=('thatch', 5), A=('blue', 1), C=('blue', 1), sleeve='iIQ', key={'Q': C('ink', 0)}, line='A', props={'ball': (R('.WW. WWWw WWwv .wv.'), (1, 3))},
    head=(R('''.L..HHhhh....
               LWl**Hhhhhj..
               .lYLHHhhhhhj.
               LWlWhhfhhhhjJ
               .L.lfffffhhhj
               .hhfffffffhhj
               .hsf^fff^fshj
               .hsfefffefshj
               .hhpfffffpjj.
               ..j.sfffs.jj.'''),
          R('''....HHHhh....
               ...HH*LWlhh..
               ..HHH*lYLhhj.
               .HHHhhLWlhff.
               .HHhhhhLjfff.
               .Hhhhhhjff^f.
               .hhhjhjssfeff
               .hhjhhj.sfffp
               ..jjhj...sff.'''),
          R('''....HHHhh....
               ..HH**Hhhhj.L
               .HH*HHhhhhhLW
               .HHHhhhhhhhjl
               HHHhhhjhhhhLW
               HHhhjhhhhjhjL
               HhhhjhhhjhhjJ
               hhhjhhjhhhjhj
               .hjjhhjhhjjj.
               ..j.jsssj.j..''')),
    over={0: (-4, 0, R('.lLffLl. ..ILLI.. ...Yy... ...IB... ...Yy...')), 1: (-3, 0, R('.lLLff. ....LL.'))},
    rest={0: {'r': [(28, 29), (31, 32), (32, 30)]}, 1: {'r': [(21, 29), (26, 32), (30, 31)]}}, held={0: [('ball', 'r', 0)], 1: [('ball', 'r', 0)]},
    faces={'up': [(3, 5, R('f^fff^f fefffef fffffff'))], 'glad': [(3, 6, R('f^fff^f efefefe'))]},
    task=[{}, {'r': [(28, 29), (31, 32), (32, 29)], 'things': [], 'more': [(31, 19, R('.WW. WWWw WWwv .wv.'))]}, {'r': [(28, 29), (31, 32), (32, 29)], 'things': [], 'more': [(31, 14, R('.WW. WWWw WWwv .wv.'))], 'face': 'glad'},
          {'r': [(28, 29), (31, 32), (32, 30)], 'things': [], 'more': [(31, 21, R('.WW. WWWw WWwv .wv.'))], 'face': 'glad'}])

WHO['hermit'] = dict(
    build='robe', skin='fair', H=('lilac', 4), A=('blue', 3), X=('blue', 3), key={'9': (C('flame', 4), C('flame', 4)), '8': (C('flame', 3), C('flame', 4)), '7': (C('flame', 2), C('flame', 3))}, drop=3,
    props={'lamp': (R('..4.. .443. .L9l. .L8l. .L7l. yyyyo .yoo.'), (2, 6))},
    head=((0, R('''......LXxx....
                   ....LXXxxxz...
                   ...LXXxxxz.zz.
                   ..LXxxxxxxz...
                   ..UUUYYUUUU...
                   LXXXxxxxxxxzzz
                   .zzzzzzzzzzzz.
                   .Hhhfffffhhj..
                   .HsWWWfWWWsj..
                   .hsf^fff^fsj..
                   .hsfefffefsj..
                   .hhpffFffphj..
                   .HHWWWWWWhhj..
                   .HHhHHHHhhhj..
                   ..HHhHHhhjj...
                   ...hHHhhj.....
                   .....hj.......''')),
          (0, R('''..LXXxxz......
                   .zz.LXxzz.....
                   ...LXxxxzz....
                   ...UUUUYYU....
                   .LXXXxxYoxzz..
                   XXXxxxxxxxxzzz
                   zzzzzzzzzzzzz.
                   .HHhhhhhfff...
                   .HHhhhhjWWWW..
                   .Hhhhhhjff^f..
                   .hhhhhjssfeff.
                   .hhhhj.sffffp.
                   ..hhjWWWWWWW..
                   ...jHHHHhHhh..
                   ....HHhHHHhj..
                   .....hHHhhj...
                   .......hj.....''')),
          (0, R('''......Lxx.....
                   .....LXxxz....
                   ..zz.LXxxz....
                   ..z.LXxxxz....
                   ....LXxxxzz...
                   ....UUUUUUU...
                   ..LXXXxxxxxzz.
                   LXXXxxxxxxxzzz
                   .zzzzzzzzzzzz.
                   .HHhhhhhhhhj..
                   .HHhhjhhhjhj..
                   .Hhhhjhhhjhj..
                   .hhhjhhhjhhj..
                   .hhhjhhjhhjj..
                   ..hhhjhhjhj...
                   ..jhhjhjjj....
                   ....hjhj......'''))),
    rest={0: {'r': [(28, 29), (31, 32), (32, 30)]}, 1: {'r': [(21, 29), (26, 32), (31, 31)]}}, held={0: [('lamp', 'r', 0)], 1: [('lamp', 'r', 0)]}, give='l',
    task=[{}, {'r': [(28, 29), (31, 31), (32, 28)]}, {'r': [(28, 29), (31, 31), (32, 28)], 'l': [(18, 29), (18, 32), (27, 30)], 'face': 'shut'}, {'r': [(28, 29), (31, 31), (32, 29)]}])

GOOSE = (R('......WWw... .....WWkWOO. .....WWWwqqq ......Www... ......Www... .......Ww... ..WWW.WWw... WWWWWWWWw... .WwwWWWwwv.. .wwwwwwwv... ..vwwwvv....'), (4, 9))
HONK = (R('........WWw... .......WWkWOOO .......WWWw... .......WWwqqqq .......Wwv.... ......WWw..... ..WWW.WWw..... WWWWWWWWw..... .WwwWWWwwv.... .wwwwwwwv..... ..vwwwvv......'), (4, 9))
WHO['odile'] = dict(
    build='woman', skin='tan', H=('tile', 3), A=('timber', 3), C=('blue', 3), X=('blue', 4), sleeve='Lli', line='I', props={'goose': GOOSE, 'honk': HONK},
    head=(R('''....HHHhh....
               ..HH**hhhhj..
               .HHW*hjhhhhj.
               .HHhhffhhhhj.
               .HhhfffffhhjJ
               .Hhfffffffhj.
               .hsf^fff^fsj.
               .hsfefffefsj.
               Hhspfffffps..
               hhj.sfffs....
               Hhj..........
               .rr..........
               .hj..........'''),
          R('''....HHHhh....
               ...HH**hhhh..
               ..HHh*hWhhhj.
               .HHHhhhhhhff.
               .HHhhhhhjfff.
               .Hhhhhhjff^f.
               .hhhjhjssfeff
               .hhjhj.sffpfp
               .hWhj...sff..
               .hhj.........
               ..rr.........
               ..hj.........'''),
          R('''....HHHhh....
               ..HH**hhhhj..
               .HH*hjhWhhhj.
               .HHhhjhhhhhj.
               .HhhjhhhjhhjJ
               .Hhhjhhhjhhj.
               .fhhhjhhjhjf.
               .shhjhhjhjjs.
               ..jjjjjjhWj..
               ....sssshhj..
               ........hhj..
               .........rr..
               .........hj..''')),
    drop=3, over={0: (-4, 0, R('.LffffL. XLaaaaLx .AWaaWb. .AaWWab. .AWaaWb.')), 1: (-3, 0, R('.XLLff. .XxaaL. ...AaW. ...AWb. ..uuuU.')), 2: (-4, 0, R('.XLLLLx. XXAaabxx .Aaaabb. .Aaaabb. .Aaaabb.'))},
    rest={0: {'l': [(18, 29), (17, 32), (22, 33)], 'r': [(28, 29), (31, 32), (30, 33)]}, 1: {'r': [(21, 29), (25, 33), (30, 33)]}, 2: {'l': [(18, 29), (16, 31), (16, 32)]}},
    held={0: [('goose', 'r', 0)], 1: [('goose', 'r', 0)], 2: [('goose', 'r', 0)]}, give='l',
    task=[{}, {'things': [('honk', 'r', 0)]}, {'things': [('honk', 'r', 0)], 'air': [(42, 16, R('Y..Y .... Y..Y'))], 'head': (-1, 0)}, {}])

WHO['bertil'] = dict(
    build='stout', skin='fair', H=('hair', 2), A=('pine', 3), C=('timber', 3), drop=6,
    props={'axe': (R('.tu.... .tu554. .tu5544 .tu4443 .tu4433 .tu333. .tu.... .tu.... .tu.... .tu.... .tu.... .tu.... .tu.... .tU.... .uU....'), (1, 9)),
           'axe_down': (R('...443. ..54433 ..54333 .554433 ..tu332 .tu.... tu..... u......'), (0, 6)), 'stone': (R('5444 4332'), (1, 1)),
           'back': SHOULDERED},
    head=(R('''....HHHhh....
               ..HH**Hhhhj..
               .HH*HHhhhhhj.
               .HHHhhhhhhhjJ
               .HhhffffffhjJ
               .Hhfffffffhj.
               .hsf^fff^fsj.
               .hsfefffefsj.
               .hhpfsFsfphj.
               .HHhhhhhhhhj.
               .H*hhhhhhhhjJ
               .HhYoTyoYohj.
               .hhoLooLoohj.
               ..hooooooohj.
               ...hhhhhhjj..
               .....hhjj....'''),
          R('''....HHHhh....
               ..HHH**hhhh..
               .HHH*Hhhhhhj.
               .HHHhhhhhhff.
               .HHhhhhhjfff.
               .Hhhhhhjff^f.
               .hhhhfFssfeff
               .jhhhjjsfffp.
               ..jHHhhhhhhhh
               ...H*hhhhhhhj
               ...HhhYoTyoYo
               ...hhhoLoLooj
               ....hhhooooj.
               ....hhhhhhhj.
               ......hhjj...'''),
          R('''....HHHhh....
               ..HH**Hhhhj..
               .HH*HHhhhhhj.
               .HHHhhhhhhhjJ
               .HHhhjhhhhhjJ
               .HhhhjhhhjhjJ
               .Hhhjhhhjhhj.
               .hhhjhhjhhhj.
               .hhjhhhjhhjj.
               .hjhhjhhjhjj.
               ..jjhhjjhjj..
               ....j.ss.j...
               .............
               .............
               .............
               .............''')),
    rest={0: {'l': [(16, 30), (12, 32), (12, 30)]}, 1: {'l': [(23, 29), (22, 31)]}, 2: {'r': [(30, 30), (33, 32), (34, 30)]}}, held={0: [('axe', 'l', 0)], 1: [('back', 'l', 0)], 2: [('axe', 'r', 0)]},
    task=[dict(l=[(16, 30), (14, 33), (18, 34)], r=[(30, 30), (32, 32), (28 - d, 30 + d)], front='r', things=[('stone', 'r', 1)], more=[(16, 29, R('.....444. ....54433 ....54433 tttu54433 uuuU.333.'))], air=[(27, 27, R('Y.y .Y.'))] if d == 2 else [])
          for d in (0, 1, 2, 1)])

WHO['pike'] = dict(
    build='bent', skin='pale', H=('stone', 5), A=('khaki', 4), C=('blue', 1), drop=4, props={'pole': (R('tu Tu tu tu tU tu tu tu tu tu tU tu tu tu tu tu tU tu'), (0, 9)), 'cane': (R('tu Tu tu tu tU tu tu tu tU tu tu tU'), (0, 4))},
    head=(R('''....WHHhh....
               ..WHH*HHhhj..
               .WHHffffffhj.
               .WhWWWfWWWhj.
               .hsf^fff^fsj.
               .hsfefffefsj.
               ..hpfFffpjj..
               ..WWWWWWWWW..
               .LLWWsffWWLl.
               LLllLWWWLLllI
               .lllllLLlliI.
               ..iilllliiI..'''),
          R('''....WHhh....
               ..WHH*HHhh..
               .WHHHhhhfff.
               WHHHhhhfWWWf
               WHHhhhjff^f.
               WHhhhjssfeff
               .hhhhj.sfFfp
               .hHhhjWWWWW.
               ..hhjWWWsf..
               .LLLLLWWLL..
               LLlLLLLLLl..
               LLl.lLLll...'''),
          R('''....WWHhh...
               ..WHH*HHhhj.
               .WHHHhhhhhj.
               .WHHhhjhhhjj
               WHHhhhjhhhjJ
               HHhhjhhhjhjJ
               HhhhjhhjhhjJ
               .hhjhhjhhjj.
               .hjhhjhLLLj.
               ..jj.LLLlLL.
               ......lLL...
               ......lLl...''')),
    over={0: (-4, 0, R('..xffx.. ........ ........ ........ .uuuuuuU'))},
    rest={0: {'r': [(28, 30), (31, 32), (32, 30)]}, 1: {'r': [(22, 30), (27, 33), (32, 33)]}, 2: {'l': [(18, 30), (15, 32), (14, 30)]}}, held={0: [('pole', 'r', 0)], 1: [('cane', 'r', 0)], 2: [('pole', 'l', 0)]},
    faces={'whistle': [(5, 7, R('mmm')), (3, 2, R('WWWfWWW')), (3, 3, R('fffffff'))]},
    task=[{}, {'down': 1, 'r': [(28, 31), (31, 33), (32, 32)]}, {'down': 1, 'r': [(28, 31), (31, 33), (32, 32)], 'face': 'whistle', 'air': [(35, 16, R('.WW .W. WW.'))]}, {'r': [(28, 30), (31, 32), (32, 31)], 'face': 'whistle', 'air': [(36, 13, R('.WW .W. WW.'))]}])

WHO['morvax'] = dict(
    build='huge', skin='brown', H=('lilac', 4), A=('soot', 3), C=('tile', 1), X=('tile', 3), key={'u': C('tile', 3), 'U': C('tile', 2)}, drop=3,
    head=(R('''....WWHHh....
               ..WWH*HHHhj..
               .WHhffffffhj.
               .hfffffffffs.
               .fsWWWfWWWss.
               Fsff^fff^ffsF
               sssfefffefEsS
               .HpffFFffpRE.
               .HHWWWWWWWHh.
               .HHHHsffHHhh.
               ..HHHHHHHhh..
               ..hHHHHhhj...
               ....hhhj.....'''),
          R('''.....WWHHh...
               ...WWH*HHhh..
               ..WWHHHHhfff.
               .WHhHHhhhffff
               .WHhHhhjfWWW.
               .WHhhhjsff^f.
               .HWhhFfssfeff
               .WHhjj.sfsEfp
               .HWHh...WWWW.
               .WHhj..WWHsff
               ..hhj.WHHHHh.
               ...hj..HHHHH.
               .........hhh.'''),
          R('''....WWHHh....
               ..WWHH*HHhj..
               .WHHHhHHHhhj.
               .WHHhHHhHhhj.
               .WHHhHHhHhhj.
               FfHhHhHHhhjsF
               ssHhHHhHhhjsS
               .WHHhHHhHhhj.
               .WHhHHhHhHhj.
               .HHhHhHHhhhj.
               .HhHhHhhHhjj.
               ..HhHhHhhhj..
               ..hjhjhhjhj..''')),
    over={0: (-7, 0, R('...Xx.....xX.. ....Xx...xz... .....XxxXz.... ......xz...... .....Xz.zx.... ....Xz...zx... ..............')), 1: (-6, 0, R('........xX.. .......Xz... ......Xz.... .....Xz..... ....Xz...... ...Xz.......')), 2: (-7, 0, R('....Xx..xz.... .....XxXz..... ......xz...... .....Xzzx..... ....Xz..zx.... ...Xz....zx...'))},
    rest={0: {'l': [(15, 28), (14, 31), (20, 34)], 'r': [(31, 28), (32, 31), (26, 34)]}},
    faces={'down': [(3, 5, R('fffffff eefffee'))]},
    task=[dict(l=[(15, 28), (14, 31), (20, 33 + a)], r=[(31, 28), (32, 31), (26, 33 + b)], face=face, head=(0, h)) for a, b, face, h in ((0, 0, None, 0), (0, 0, 'down', 1), (1, 0, 'down', 1), (0, 1, 'down', 1))])

# ---------------------------------------------------------------- who comes to live here, and who builds
ROWS = '.RRRRr. .RRRRr. ..WWWWw ..WWWWw .RRRRr. RRRRr.. W.W.W..'
WHO['iva'] = dict(
    build='woman', skin='tan', H=('timber', 3), A=('khaki', 3), C=('khaki', 3), drop=3,
    props={'knit': (R('YY...YY Yo...Yo .t...t. .tt.tt. ..t.t.. ..ttt.. '+ROWS), (3, 6)), 'purl': (R('.YY.YY. .Yo.Yo. ..t.t.. ..ttt.. ...t... ..ttt.. '+ROWS), (3, 6))},
    head=(R('''...HH.Hhh....
               ..H**HhHhhj..
               .HH*HHhhhhhj.
               .HHHhhfhhhhj.
               .HhhfffffhhjJ
               .Hhfffffffhj.
               .hsf^fff^fsj.
               .hsfefffefsj.
               .hjpfffffpjj.
               ..RWsfffsWRj.
               .RRWRRWWRRWr.
               RWWRWRRWRWWrr
               .RRWRWWRWRvr.'''),
          R('''.....h.Hh....
               ...HH*HhHhh..
               ..HH*HHhhhhj.
               .HHHhhhhhhff.
               .HHhhhhhjfff.
               .Hhhjhhjff^f.
               .hhhjhjssfeff
               .hhjhhj.sfffp
               ..hj.RRWsff..
               ..hRRWWRRW...
               .jRRWRWWRRW..
               ..RWWRWRRW...'''),
          R('''.....Hh.Hh...
               ...HH*HhHhj..
               ..HH*HHhhhhj.
               .HHHhhhhhhhj.
               .HHhhjhhhhhjJ
               .HhhhjhhhjhjJ
               .Hhhjhhhjhhj.
               .hhhjhhjhhhj.
               .hhjhhhjhhjj.
               ..RRWRRWWRj..
               .RRWWRRWRRWr.
               RWRRWRWWRWWrr
               .RWRWRRWRRvr.''')),
    rest={0: {'l': [(18, 29), (15, 32), (12, 31)], 'r': [(28, 29), (31, 31), (28, 33)]}, 1: {'r': [(21, 29), (27, 33), (33, 32)]}, 2: {'r': [(28, 29), (31, 32), (34, 31)]}},
    held={0: [('knit', 'l', 0)], 1: [('knit', 'r', 0)], 2: [('knit', 'r', 0)]}, give='r',
    task=[{}, {'things': [('purl', 'l', 0)]}, {'face': 'shut'}, {'things': [('purl', 'l', 0)], 'face': 'shut', 'down': 1}])

WHO['mirelle'] = dict(
    build='woman', skin='brown', H=('soot', 2), A=('thatch', 4), C=('thatch', 4), X=('soot', 3), drop=3, props={'coin': (R('.YY. YyyY YykO .oo.'), (1, 3)), 'eyed': (R('.YYy. YyeyO YyeyO .yoO.'), (3, 4))},
    head=(R('''...XXXxxxz...
               ..XXXxXxxxz..
               ..XXxxXxxxz..
               ..YYYYYyyyo..
               .HHHhhhhhhhj.
               .HHhfffffhhj.
               .Hhfffffffhj.
               .Hsf^fff^fsj.
               .Yjfefffefjy.
               .Hhpfffffphj.
               .hj.sfffs.hj.
               .Yo.......Yo.
               .Hj.......hj.
               .hj.......hj.'''),
          R('''...XXXxxz....
               ..XXxXxxxz...
               ..XxxXxxxz...
               ..YYYYYyyo...
               .HHHhhhhhhh..
               .HHhjhhhhfff.
               .Hhhjhhhjfff.
               .Hhhjhhjff^f.
               .hhjhhjssfeff
               .YojYoj.sfffp
               .HhjHhj..sff.
               .hhjhhj......
               .Yo.Yo.......
               .hj.hj.......'''),
          R('''...XXXxxxz...
               ..XXXxXxxxz..
               ..XXxxXxxxz..
               ..YYYYYyyyo..
               .HHHhhhhhhhj.
               HHhjhhhjhhjhj
               HhhjhhjhhhjhJ
               YojHhjHhjHhYo
               HhjYojYojYohj
               hhjhhjhhjhhjj
               YojhhjhhjhhYo
               HhjYojYojYohj
               hj.hhj.hhj.hj
               ...Yo...Yo...''')),
    over={0: (-4, 0, R('..YffYy. ...YY...'))},
    rest={0: {'r': [(28, 29), (31, 31), (26, 27)]}, 1: {'r': [(21, 29), (26, 32), (30, 30)]}}, held={0: [('eyed', 'r', 0)], 1: [('coin', 'r', 0)]}, give='l', gives='coin',
    task=[{}, *({'r': [(28, 29), (31, 31), (31, 28)], 'things': [('coin', 'r', 0)], 'face': face, 'air': air} for face, air in ((None, [(34, 21, R('.W. WWW .W.'))]), ('shut', []))), {}])

PLATES = (R('.LLLLLl. ..WWWWW. rrRRRRrr .WWWWWv. yyYYYYoo ...yy...'), (3, 6))
WHO['jory'] = dict(
    build='man', skin='tan', H=('hair', 2), A=('flame', 3), C=('red', 1), X=('red', 2), props={'plates': PLATES},
    drop=1, 
    head=(R('''....HHHhh....
               ..HH**hhhhj..
               .HH*HHhhhhhj.
               .HHHhhhhhhhjJ
               .HhhffffffhjJ
               .hjfffffffjj.
               .Fsf^fff^fsF.
               .ssfefffefss.
               ..hpfffffpj..
               ..hhsfffshj..
               ...hhhhhhj...
               ....hhhj.....'''),
          R('''...HHHhh.....
               ..HH**hhhh...
               .HH*HHhhhhh..
               .HHHhhhhhfff.
               .Hhhhhhhjfff.
               .hhhjhjsff^f.
               .hhjFfjssfeff
               ..jjssssfffp.
               ....hjssfff..
               .....hhhhhhj.
               ......jhhj...'''),
          R('''....HHHhh....
               ..HH**hhhhj..
               .HH*HHhhhhhj.
               .HHHhhhhhhhjJ
               .HhhhjhhhhhjJ
               .hhhjhhhjhhj.
               .Fhhjhhjhhjf.
               .shhhjhhjhjs.
               ..jhhjhhjjj..
               ...jjjjjjj...
               ....sssss....
               .....sSs.....''')),
    over={0: (-4, 0, R('AAXffxab AaXxxxab Aa.xx.ab'))},
    rest={0: {'r': [(29, 29), (32, 30), (32, 26)]}, 1: {'r': [(21, 29), (26, 33), (33, 32)]}, 2: {'l': [(17, 29), (14, 30), (14, 26)]}}, held={0: [('plates', 'r', 0)], 1: [('plates', 'r', 0)], 2: [('plates', 'l', 0)]}, give='l',
    faces={'call': [(5, 9, R('mmm')), (5, 10, R('mmm'))]},
    task=[{}, {'l': [(17, 29), (15, 28), (17, 25)], 'face': 'call'}, {'l': [(17, 29), (15, 28), (17, 25)], 'face': 'call', 'r': [(29, 29), (32, 30), (33, 26)], 'air': [(11, 23, R('.W W. .W'))]}, {'r': [(29, 29), (32, 30), (31, 26)], 'l': [(17, 29), (15, 28), (17, 25)]}])

WHO['joss'] = dict(
    build='man', skin='fair', H=('timber', 3), A=('leaf', 5), C=('timber', 3), props={'mallet': (R('TTTTt ttttu uuuuU ..t.. ..t.. ..u.. ..u..'), (2, 6))},
    head=(R('''.....Hh......
               ....H*hj.....
               ..HHH*hhhj...
               .HH*HHhhhhhj.
               .HHhhjhhfhhjJ
               .Hhfffffffhj.
               .Fsf^fff^fsF.
               .ssfefffefss.
               ...pfffffp...
               ....sfffs....'''),
          R('''.....Hh......
               ....H*hh.....
               ...HH*hhhh...
               ..HH*HHhhhhj.
               .HHHhhhhhfff.
               .Hhhjhhjjfff.
               .hhjhjjsff^f.
               .jhjFfjssfeff
               ..jj.ssffffp.
               ......sssff..'''),
          R('''.....Hh......
               ....H*hj.....
               ..HHH*hhhj...
               .HH*HHhhhhhj.
               .HHhhhhhhhhjJ
               .HhhjhhhjhhjJ
               .Fhhjhhjhhjf.
               .shhjhhjhjjs.
               ..jjhhjjjjj..
               ...ssssssS...
               ....sssss....''')),
    over={0: (-4, 0, R('..gffg.. ........ ....Yy.. .... ')), },
    held={0: [('mallet', 'r', 0)], 1: [('mallet', 'r', 0)]}, rest={0: {'r': [(29, 29), (31, 30), (31, 27)]}, 1: {'r': [(21, 29), (26, 33), (32, 33)]}},
    task=[{}, {'r': [(29, 29), (32, 28), (32, 23)]}, {'r': [(29, 30), (31, 32), (30, 32)], 'down': 1, 'face': 'shut', 'air': [(35, 27, R('Y.Y .Y.'))]}, {'r': [(29, 29), (31, 30), (31, 28)]}])

WHO['dorran'] = dict(
    build='man', skin='brown', H=('tile', 2), A=('stone', 2), C=('stone', 1), X=('leaf', 5), props={'level': (R('YYYYYXXXyyyyoo YYYYYWxXyyyyoo ooooooooooooOO'), (7, -4)), 'up': (R('YYYYYXXXyyyyoo YYYYYWxXyyyyoo ooooooooooooOO'), (7, -1)), 'level_s': (R('YYYXXyyoo YYYWxyyoo oooooooOO'), (2, 1))},
    head=(R('''....HhHHh....
               ..HH*HhHhhj..
               .Hh*HHhjHhhj.
               .HHjHhHhjhHj.
               HhHhfffffhjhJ
               .jhfffffffjj.
               .Fsf^fffffsF.
               .ssfefffeess.
               ...pfffffp.y.
               ....sfffs....'''),
          R('''....HhHh.....
               ..HH*HhHhh...
               .Hh*HHhjHhhj.
               .HHjHhHhjhhf.
               HhHhjHhhjfff.
               hjHhjhhjff^f.
               .hjjFfjssfeff
               ..jjs.ssfffp.
               ....y..ssff..'''),
          R('''....HhHHh....
               ..HH*HhHhhj..
               .Hh*HHhjHhhj.
               .HHjHhHhjhHj.
               HhHhjHhhjHhjJ
               HjHhhjHhjhhjJ
               .FjHhjhhjHjF.
               .shjhjHhjhjs.
               .y.jhjjhjjj..
               ....sssss....
               .....sSs.....''')),
    held={0: [('level', 'c', 0)], 1: [('level_s', 'r', 0)]}, rest={0: {'l': [(17, 29), (16, 32), (17, 33)], 'r': [(29, 29), (30, 32), (30, 33)]}, 1: {'r': [(21, 29), (25, 33), (29, 33)]}}, give='l',
    task=[{}, *({'things': [('up', 'c', 0)], 'l': [(17, 29), (15, 32), (17, 30)], 'r': [(29, 29), (31, 32), (30, 30)], 'head': (dx, 0)} for dx in (0, -1)), {}])

WHO['mason_pell'] = dict(
    build='man', skin='fair', H=('soot', 3), A=('stone', 3), C=('stone', 1), X=('plaster', 5), props={'trowel': (R('...5.. ..554. .5544. 555443 .5443. ...t.. ...u..'), (3, 5)), 'mortar': (R('.WWw.. .5WWv. .5544. 555443 .5443. ...t.. ...u..'), (3, 5))},
    head=(R('''....XXXxz....
               ..XX3uuu3xz..
               .XX33uxu33xz.
               zzzzzzzzzzzzz
               .Hhhfffffhhj.
               .Hhfffffffhj.
               .Fsf^fff^fsF.
               .ssfefffefss.
               ...pfffffp...
               ....sfmuuuUu.'''),
          R('''...XXXxxz....
               ..XXxxXuxz...
               .XXX33uuuxz..
               .XX33uxxu3xz.
               zzzzzzzzzzzz.
               .Hhhhhhhjfff.
               .hhhjhjsff^f.
               .jhjFfjssfeff
               ..jj.ssffffp.
               ......ssfmuUu'''),
          R('''....XXxxz....
               ..XXXxxxxz...
               .XXXXxxxxxz..
               .XXXxxxxxxxz.
               zzzzzzzzzzzzz
               .Hhhhhhhhhhj.
               .Fhhjhhjhhjf.
               .shhjhhjhjjs.
               ..jjhhjjjjj..
               ...ssssssS...
               ....sssss....''')),
    over={0: (-4, 0, R('..XffX.. .....W.. .W...... ......W. ........')), 2: (-4, 0, R('........ .W...W.. ........ ...W....'))},
    rest={0: {'l': [(17, 29), (15, 31), (15, 29)]}, 1: {'r': [(21, 29), (26, 33), (32, 33)]}, 2: {'r': [(29, 29), (31, 31), (31, 29)]}}, held={0: [('mortar', 'l', 0)], 1: [('trowel', 'r', 0)], 2: [('trowel', 'r', 0)]},
    task=[{'air': [(35, 26, R('W'))]}, {'things': [('trowel', 'l', 0)], 'l': [(17, 29), (15, 30), (15, 27)], 'more': [(14, 17, R('.Ww wWv'))], 'air': [(35, 23, R('WW WW'))]},
          {'things': [('trowel', 'l', 0)], 'l': [(17, 29), (15, 30), (15, 28)], 'more': [(14, 14, R('wW. Wwv'))], 'air': [(36, 19, R('.WW WWW'))]}, {'things': [('mortar', 'l', 0)], 'down': 1, 'l': [(17, 30), (15, 32), (15, 30)]}])

WHO['ilka'] = dict(
    build='woman', skin='fair', H=('thatch', 5), A=('petal', 3), C=('timber', 3), X=('red', 3), props={'thumb': (R('.WW. WwWw WWww .wv. .ff.'), (1, 4))},
    head=(R('''....Xx.Xx....
               ...XXxxZxxz..
               ..XXxxxxxxxz.
               .XXxHhhhHxxz.
               .Xhhfffffhhz.
               .Hhfffffffhj.
               .Hsf^fff^fsj.
               .hsfefffefsj.
               .hhpfffffpjj.
               .j..s444s5j..'''),
          R('''...Xx........
               ..XxxXXxx....
               ..XXXxxxxxx..
               .XXxxxHHhhh..
               .XxHHhhhhfff.
               .HHhhhhhjfff.
               .Hhhjhhjff^f.
               .hhhjhjssfeff
               .hhjhj.sfffp.
               ..jjj...sff45'''),
          R('''....Xx.Xx....
               ....XXzXz....
               ...XXxxxxz...
               ..XXxxxxxxz..
               .XXxxxxxxxzZ.
               .HHhhhhhhhhj.
               .HhhjhhhjhhjJ
               .Hhhjhhjhhhj.
               .hhjhhhjhhjj.
               .hj.jsssj.jj.
               ....sssss....''')),
    over={0: (-4, 0, R('.uffffu. .uWffWu. .cccccc. .cccccc. .cccccd.')), 1: (-3, 0, R('..uff.. ..ucc.. .ccccc. .ccccc. .ccccc.')), 2: (-4, 0, R('.u....u. ..u..u.. .cccccc. .cccccc. .cccccd.'))},
    rest={0: {'l': [(18, 29), (15, 31), (15, 29)]}, 1: {'r': [(21, 29), (26, 32), (30, 31)]}, 2: {'r': [(28, 29), (31, 31), (31, 29)]}}, held={0: [('thumb', 'l', 1)], 1: [('thumb', 'r', 1)], 2: [('thumb', 'r', 1)]},
    task=[{}, {'l': [(18, 29), (15, 30), (15, 27)]}, {'l': [(18, 29), (15, 30), (15, 26)], 'head': (1, 0)}, {'l': [(18, 29), (15, 30), (15, 27)], 'head': (1, 0)}])

# ---------------------------------------------------------------- the road and the market
LUTE = R('.............WWw ............uUw. ...........uU... ..YYYY....uU.... .YYYYYYy.uU..... YYYyyyyyuU...... YYyKKyyuU....... YYyKKyooo....... .YyyyFfoo....... .oyyyffo........ ..ooooo.........')
LUTE_UP = R('.............WWw ............uUw. ...........uU... ..YYYY....uU.... .YYYYYYy.uU..... YYYyyFfyuU...... YYyKKffuU....... YYyKKyooo....... .Yyyyyyoo....... .oyyyyyo........ ..ooooo.........')
WHO['loras'] = dict(
    nightcap=(4, 'wine'),
    build='man', skin='fair', H=('timber', 3), A=('wine', 2), C=('lilac', 0), X=('wine', 2), props={'lute': (LUTE, (11, 4)), 'side': (LUTE, (6, 7)), 'up': (LUTE_UP, (11, 4))},
    head=((-1, R('''.WWw..Xxx.....
                    ..WWwXxxxxzz..
                    ...wvXxxxxxzz.
                    ...Xxxxxxxxxzz
                    ..zzzzzzzzzzzz
                    ..HHhfffffhhj.
                    ..Hhfffffffhj.
                    ..hsfffffffsj.
                    ..hseefffeesj.
                    ..jhplfffpjj..
                    .....sfffs....''')),
          (0, R('''.WWw.........
                   ..WWwXxxx....
                   ...wXxxxxz...
                   .Xxxxxxxxxzz.
                   .zzzzzzzzzzz.
                   .HHhhhhhjff..
                   .HHhhhhhjfff.
                   .Hhhjhhjffff.
                   .hhhjhjsseeff
                   .hhjhj.slfffp
                   ..jjj...sff..''')),
          (0, R('''.........WW..
                   .....Xx..WWw.
                   ...XXxxxzwWw.
                   ..XXxxxxxvw..
                   .XXxxxxxxxzz.
                   .zzzzzzzzzzz.
                   .HHhhhhhhhhj.
                   .HhhjhhhjhhjJ
                   .Hhhjhhjhhhj.
                   .hhjhhhjhhjj.
                   ..jjhhjjhjj..
                   ....sssss....'''))),
    over={0: (-4, 0, R('..WffW.. ...WW...'))},
    rest={0: {'l': [(17, 29), (15, 32), (18, 35)], 'r': [(29, 29), (31, 32), (27, 31)]}, 1: {'r': [(21, 29), (21, 32), (24, 34)]}}, held={0: [('lute', 'r', 1)], 1: [('side', 'r', 1)]}, give='l',
    faces={'sing': [(6, 9, R('fmf')), (6, 10, R('mmm'))]},
    task=[{'things': [('up', 'r', 1)], 'air': [(10, 17, R('.WW .W. WW.'))]}, {'face': 'sing', 'air': [(9, 14, R('.WW .W. WW.'))]},
          {'things': [('up', 'r', 1)], 'face': 'sing', 'head': (-1, 0), 'air': [(8, 11, R('.WW .W. WW.')), (11, 20, R('WWW W.W W.W'))]}, {'head': (-1, 0), 'air': [(10, 17, R('WWW W.W W.W'))]}])

HOOD = R('''........WWw..
                   ....XXx..WWw.
                   ..XXXxxxx.Ww.
                   .XXxxxxxxxwv.
                   XXxxzzzzzxxzZ
                   Xxxzhhhhhjzxz
                   Xxzhfjfjffjzz
                   Xxzf^fff^fsjz
                   Xxzfefffefsjz
                   Xxzpfffffpszz
                   .xxzffmmffszZ
                   ..xzzssssszZ.''')
WHO['wren'] = dict(
    build='man', skin='fair', H=('timber', 3), A=('leaf', 4), C=('timber', 2), X=('leaf', 4), props={'carrot': (R('gG.g .gg. .yO. .yO. ..O.'), (1, 3))},
    head=((0, R('''........WWw..
                   ....XXx..WWw.
                   ..XXXxxxx.Ww.
                   .XXxxxxxxxwv.
                   .XxxzzzzzxxzZ
                   XXxzhhhhhzxxz
                   Xxzhhffffhzxz
                   Xxzfffffffzxz
                   Xxzf^fff^fzxz
                   Xxzfefffefzxz
                   Xxzzpfffpzzxz
                   .xxzzsfszzxZ.
                   ..xzzzzzzzZ..''')),
          (0, R('''....Ww.......
                   ...WwXx......
                   ...wXXxxx....
                   ..vXxxxxxx...
                   .XXxxxxxzhh..
                   .Xxxxxxzhfff.
                   .Xxxxxxzjfff.
                   .Xxxxxzsff^f.
                   .Xxxxxzssfeff
                   .xxxxxzzsfffp
                   ..xxxxxz.sff.
                   ...xxxxzzz...''')),
          (0, R('''....wWW......
                   ...wWW.Xx....
                   ...wWXXxxx...
                   ...vXXxxxxz..
                   ..XXxxxxxxzZ.
                   .XXxxxxxxxxzZ
                   .XxxxxxxxxxzZ
                   .XxxxxzxxxxzZ
                   .XxxxxzxxxzzZ
                   .XxxxxzxxxzzZ
                   .xxxxxxxxxzzZ
                   ..xxxxxxxxzZ.
                   ...zzzzzzzZ..'''))),
    over={0: (-4, 0, R('...55... ..A43b..'))},
    rest={0: {'r': [(29, 29), (31, 32), (32, 30)]}, 1: {'r': [(21, 29), (25, 32), (30, 31)]}}, held={0: [('carrot', 'r', 0)], 1: [('carrot', 'r', 0)]}, give='l', gives='carrot',
    task=[{}, {'r': [(29, 29), (32, 30), (33, 26)]}, {'r': [(29, 29), (32, 29), (34, 25)], 'head': (1, 0)}, {'r': [(29, 29), (32, 30), (33, 26)], 'face': 'shut'}])

WHO['brenna'] = dict(
    build='woman', skin='brown', H=('stone', 4), A=('blue', 3), C=('blue', 3), X=('plaster', 5), props={'fish': (R('.....rrrr........ ..RRRRRRRrr....rr .RRRRRRRRRRrr.rr. RkWRPRPRPRPRrrrr. RRRPRPRPRPrrrrrr. .WWWWWWWwwrrr.rr. ...FFf...FFf...rr'), (13, 5)),
           'fish2': (R('.....rrrr.....rr. ..RRRRRRRrr..rr.. .RRRRRRRRRRrrrr.. RkWRPRPRPRPRrrr.. RRRPRPRPRPrrrrrr. .WWWWWWWwwrrr..rr ...FFf...FFf.....'), (13, 5)), 'hung': (R('rr.rr .rrr. ..r.. .Rrr. RRPrr RPRrr RRPrW RkRWW .RRW.'), (2, 1))},
    head=(R('''....HHhj.....
               ....H*hjL....
               ....lLlll....
               ...HHhhhj....
               ..HH**Hhhhj..
               .HHhhfffhhhj.
               .Hhfffffffhj.
               .Fsf^fff^fsF.
               .ysfefffefsy.
               ..ppfffffpp..
               ...sfffffs...
               ....sffss....'''),
          R('''.HHh.........
               HH*hjL.......
               HhhjLll......
               .jjhHHhhh....
               ..HH**Hhhhh..
               .HHHhhhhhhff.
               .HHhhhhhjfff.
               .Hhhhhhjff^f.
               .hhjFfjssfeff
               ..jjysssffpp.
               .....ssffff..
               ......sssff..'''),
          R('''.....HHh.....
               ....HH*hjL...
               ....lLllll...
               ....jHhhj....
               ..HH**Hhhhj..
               .HHhhhhhhhhj.
               .HhhjhhhjhhjJ
               .Fhhjhhjhhjf.
               .yhhjhhjhjjy.
               ..jhjhhjjjj..
               ...jsssssj...
               ....sssss....''')),
    over={0: (-4, 0, R('.WWffWw. ..WWWw..'))},
    low={0: (-4, 5, R('.WWWWww. .WWWWww. .WWWWww. WWWWWwwv'))},
    rest={0: {'l': [(18, 29), (15, 32), (18, 34)], 'r': [(28, 29), (31, 32), (28, 34)]}, 1: {'r': [(21, 29), (25, 32), (30, 30)]}}, held={0: [('fish', 'r', 1)], 1: [('hung', 'r', 0)]}, give='l',
    faces={'hush': [(5, 10, R('mm'))]},
    task=[{}, {'things': [('fish2', 'r', 1)]}, {'face': 'hush'}, {'things': [('fish2', 'r', 1)], 'face': 'hush'}])

WHO['tove'] = dict(
    build='woman', skin='pale', H=('thatch', 5), A=('tile', 3), C=('tile', 3), X=('timber', 3), drop=4,
    head=(R('''....HHHhh....
               ..HH**Hhhhj..
               .HH*Hhjhhhhj.
               .HHhfffffhhjJ
               .Hhfffffffhj.
               .hsf^fff^fshj
               .hsfefffefshj
               .hhpfffffpjhj
               .hRRLLYYrIIhj
               .HRRLLYYrIIhj
               .hj........hj
               .RR........rr
               .hj........hj'''),
          R('''....HHHhh....
               ...HH**hhhh..
               ..HHH*Hhhhhj.
               .HHHhhhhhfff.
               .HHhhhhhjfff.
               .Hhhjhhjff^f.
               .hhhjhjssfeff
               .hhjhhj.sfffp
               ..RRLLYYrIIR.
               ..RRLLYYrIIR.
               ..Hhj........
               ..RRr........
               ..Hhj........'''),
          R('''....HHHhh....
               ..HH**Hhhhj..
               .HH*HHhhhhhj.
               .HHHhjhhhhhjJ
               .HHhhjhhhjhjJ
               .HhhjhhhhjhjJ
               .Hhhjhhjhhjhj
               .hhjhhjhhjjhj
               .hHRRLYrrIIhj
               .HhRRLYrrIIhj
               .hj........hj
               .RR........rr
               .hj........hj''')),
    props={'monkey': (R('..uuuu... .uuuuuU.. FuffffUF. fufkfkUf. .uffffU.. ..UffU... .uuuuU.U. uuUuuUU.U .FuuuU..U ..uuUUUU.'), (3, 10)),
           'nibble': (R('..uuuu... .uuuuuU.. FuffffUF. fufkfkUf. .uYyffU.. .uFfFU... .uuuuU.U. .uUuuUU.U ..uuuU..U ..uuUUUU.'), (3, 10)), 'reach': (R('..uuuu... .uuuuuU.. FuffffUF. fufkfkUf. .uffffU.. ..UffU... uuuuuU.U. F.UuuUU.U ..uuuU..U ..uuUUUU.'), (3, 10)),
           'away': (R('...uuuu.. ..uuuuuU. .FuuuuuUF .uuuuuuUU ..uuuuuU. ...UuuU.. .U.uuuuU. U.UUuuuUU U..uuuuU. .UUUUuu..'), (5, 10)), 'nut': (R('Yy yo'), (0, 1))},
    rest={0: {'l': [(18, 29), (15, 31), (12, 30)]}, 1: {'r': [(21, 29), (27, 33), (34, 33)]}, 2: {'r': [(28, 29), (31, 31), (34, 30)]}}, held={0: [('monkey', 'l', 0)], 1: [('monkey', 'r', 0)], 2: [('away', 'r', 0)]}, give='r', gives='nut',
    task=[{}, {'things': [('reach', 'l', 0), ('nut', 'r', 1)], 'r': [(28, 29), (27, 32), (20, 31)]}, {'things': [('nibble', 'l', 0)]}, {'things': [('nibble', 'l', 0)], 'face': 'shut'}])

WHO['odette'] = dict(
    build='stout_robe', skin='fair', H=('tile', 3), A=('petal', 2), C=('blue', 3), X=('thatch', 5), props={'loaf': (R('.oTTTTo.. oTuTTuTTo tTTuTTuTu uttttttuU .uuuuuU..'), (4, 2)), 'loaf_c': (R('.oTTTTTo.. oTuTTuTTuo tTTuTTuTTu uttttttttU .uuuuuuU..'), (5, -3))},
    head=(R('''....HHHhh....
               ..HH**Hhhhj..
               .HH*HHhhhhhj.
               .HThHhThhThj.
               .hHhThhThhTjJ
               .hhfffffffhj.
               .hsf^fff^fsj.
               .Fsfefffefss.
               ..ppfffffpp..
               ...sfffffs...
               ....sffss....'''),
          R('''....HHHhh....
               ...HH**hhhh..
               ..HH*HHhhhhj.
               .HThHhThhThh.
               .hHhThhThhff.
               .Hhhhhhhjfff.
               .hhhhhhjff^f.
               .jhhfFjssfeff
               ..jj.sssffPp.
               ......ssfff..
               .......sff...'''),
          R('''....HHHhh....
               ..HH**Hhhhj..
               .HH*HHhhhhhj.
               .HThHhThhThj.
               .hHhThhThhTjJ
               .HHhhjhhhjhj.
               .hhhjhhjhhhj.
               .fhhjhhjhjjf.
               ..jhhjjhjjj..
               ...sssssss...
               ....sssss....''')),
    over={0: (-6, 0, R('...WWffWw... ..WLLWWLLw.. ..WLLWWLLw.. ..WLLWWLLw..'))}, low={0: (-4, 6, R('.WLLWWL. .WLLWWL. WWLLWWLl'))},
    rest={0: {'l': [(16, 30), (15, 33), (19, 34)], 'r': [(30, 30), (31, 33), (27, 34)]}, 1: {'r': [(21, 29), (24, 32), (29, 32)]}}, held={0: [('loaf_c', 'c', 0)], 1: [('loaf', 'r', 0)]}, give='l',
    faces={'yawn': [(3, 6, R('fffffff eefffee')), (5, 9, R('mmm')), (5, 10, R('mm'))], 'smell': [(3, 6, R('fffffff eefffee'))]},
    task=[{}, {'face': 'smell', 'head': (0, 1), 'air': [(30, 26, R('v. .v v.'))]}, {'face': 'smell', 'head': (0, 1), 'air': [(30, 25, R('.v v. .v'))]}, {'face': 'yawn'}])

WHO['ferrol'] = dict(
    build='man', skin='fair', H=('lilac', 4), A=('petal', 1), C=('soot', 3), X=('lilac', 4), line='A',
    props={'glass': (R('.oYYYo. YLLLLly YLLLLly YLLLlly YlLllly .oyyyo. ...t... ...t... ...u...'), (3, 7))},
    head=(R('''....FFFff....
               ..FFFFfffff..
               .FFFffffffff.
               HHFffffffffhj
               HhsWWWfWWWshj
               .hsf^fff^fsj.
               .Hsfefffefsj.
               ..ppfffffpp..
               ...sfffffs...
               ....sffss....'''),
          R('''....FFFff....
               ..FFFFFfff...
               .FFFffffffff.
               .HHhfffffff..
               HHhhhhhffWWW.
               .Hhhhhhjff^f.
               .hhhfFjssfeff
               ..hjssssfffpp
               ....sssffff..
               ......ssff...'''),
          R('''....FFFff....
               ..FFFFfffff..
               .FFFffffffff.
               HHhffffffffhj
               HHhhhffffhhhj
               .HhhHhhHhhhj.
               .fHhhhjhhjhf.
               ..shhjhhjjs..
               ...jjhhjjj...
               ...sssssssS..
               ....sssss....''')),
    over={0: (-4, 0, R('.AWffWa. .AaWWab. ..Y.....'))},
    rest={0: {'r': [(29, 29), (32, 32), (33, 30)]}, 1: {'r': [(21, 29), (27, 32), (32, 30)]}}, held={0: [('glass', 'r', 0)], 1: [('glass', 'r', 0)]}, give='l',
    task=[{}, {'r': [(29, 29), (33, 31), (31, 28)], 'front': 'r'}, *({'r': [(29, 29), (32, 31), (29, 28)], 'front': 'r', 'things': [('glass', 'r', 0)], 'head': (dx, 0)} for dx in (0, 1))])

WHO['sabra'] = dict(
    build='woman', skin='brown', H=('soot', 3), A=('hair', 2), C=('hair', 2), props={'chili': (R('..n .nR .Rr Rr. r..'), (1, 4))},
    head=(R('''....HHHhWW...
               ..HH**hhhWWj.
               .HH*HHhhhjWhj
               .HHHhhfhhhWhj
               HHhhfffffhWhj
               HHhfffffffhhj
               Hhsf^fff^fsjj
               RhsfefffefsjJ
               rRjpfffffpjhj
               .r..sfffs..j.'''),
          R('''....HHHhh....
               ..HH**hhhWW..
               .HH*HHhhhhWW.
               .HHHhhhhhhff.
               HHHhhhhhjfff.
               HHhhhhhjff^f.
               Hhhhjhjssfeff
               hhhjhR.sfffp.
               hhjj.rR.sff..'''),
          R('''....HHHhh....
               ..HH**Hhhhj..
               .HH*HHhhhhhj.
               .HHHhhhhhhhj.
               HHHhhjhhhhhjJ
               HHhhhjhhhjhhj
               HhhhjhhhjhhjJ
               hhhhjhhjhhjhj
               hhjhhhjhhjjj.
               .jjhjj.jjhj..''')),
    over={0: (-4, 0, R('..YffY.. ..fYYf.. ........'))},
    rest={0: {'r': [(28, 29), (31, 31), (32, 29)]}, 1: {'r': [(21, 29), (26, 32), (30, 31)]}}, held={0: [('chili', 'r', 0)], 1: [('chili', 'r', 0)]}, give='l', gives='chili',
    task=[{}, {'r': [(28, 29), (31, 30), (32, 27)], 'air': [(34, 19, R('.E. EP.'))]}, {'r': [(28, 29), (31, 30), (32, 27)], 'air': [(34, 15, R('.R. RE. .ER EP. .E.'))], 'face': 'shut'}, {'r': [(28, 29), (31, 31), (32, 29)], 'air': [(35, 13, R('.E. EPE .E.'))]}])

HATS = R('''...XWWXWxWW..
            ..KMMMMMMK...
            .RRRRRRrrrq..
            .gggggggnnN..
            Y4444443332..
            .TTTTTTTttu..
            .rrrrrrrrqq..
            TTTTTTtttttu.
            .4hfffffhj3..
            Fsf^fff^fsF..
            ssfefffefss..
            ..pffFffp....
            ..WWWWWWW....
            ...sffss.....''')
WHO['gil'] = dict(
    build='man', skin='tan', H=('stone', 3), A=('water', 3), C=('timber', 3), X=('lilac', 3),
    props={'jelly': (R('..Xx.. .XXxx. .WkxkZ XXxxxZ XxxxzZ tTTTtu'), (2, 6)), 'jelly2': (R('...Xx. ..XXxx .WkxkZ XXxxxZ XxxxzZ tTTTtu'), (2, 6))},
    head=(HATS,
          R('''.WWXWWWx.....
               .WwMMMMMK....
               ...WWLWLl....
               ..RRRRrrrq...
               Y.gggggnnN...
               oY444433322..
               ..TTTTTttu...
               ..rrrrrrqq...
               TTTTTTttttuu.
               ..543jhjfff..
               ..43Ffsff^f..
               ...3hsssfeff.
               ...j.sfWWWW..
               ......ssff...'''),
          R('''.WW..XWx.....
               .WWwXWXXx....
               ...KMMMMK....
               ...LWLWLl....
               ..RRRRRrrq...
               ..gggggnnN.Y.
               ..444443322Yo
               ..TTTTTttu...
               ..rrrrrrqq...
               TTTTTTttttuu.
               .Ff444433sf..
               .sf434332sS..
               ...3333322...
               ....ssss.....''')),
    heads={'left': tipped(HATS, 3, -1), 'right': tipped(HATS, 3, 1)},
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
    drop=1, 
    head=(R('''....HHHhgg...
               ..HH**hhhhg..
               .HH*HHhhhhhj.
               .HHhffffffhjJ
               .Hhffffyyyhj.
               .hsf^fyL^fyj.
               .hsfefyfefyj.
               .hhpfffyyyhj.
               .HHhhffhhhhj.
               ..H*hhhhhhj..
               ...hhhhhj....'''),
          R('''....HHhhg....
               ...HH**hhgg..
               ..HH*HHhhhhj.
               .HHHhhhhhfff.
               .HHhhhhhjyyy.
               .Hhhhhhjfy^fy
               .hhhfFjssyefy
               .jhhhjjsfyyyp
               ..jHHhhffff..
               ...H*hhhhhh..
               ....hhhhhj...'''),
          R('''....gghHh....
               ...ggH*Hhhj..
               ..HH*HHhhhhj.
               .HHHhhhhhhhjJ
               .Hhhhjhhhhhj.
               .Hhhjhhhjhhj.
               .fhhjhhjhhjf.
               .shhjhhjhjjs.
               ..jhhjjhjjj..
               ...jjjjjjj...
               ....sssss....''')),
    rest={0: {'l': [(16, 30), (14, 32), (15, 32)]}, 1: {'l': [(23, 29), (17, 32)]}, 2: {'r': [(30, 30), (32, 32), (31, 32)]}},
    held={0: [('wheel', 'l', 0)], 1: [('wheel', 'l', 0)], 2: [('wheel_r', 'r', 0)]}, give='r',
    faces={'blink': [(3, 5, R('fff eef')), (7, 5, R('fff fee'))]},
    task=[{}, {'things': [('wheel2', 'l', 0)]}, {}, {'things': [('wheel2', 'l', 0)], 'face': 'blink'}])

WHO['ivo'] = dict(
    build='man', skin='pale', H=('jet', 3), A=('blue', 3), C=('blue', 1),
    props={'map': (R('TTTTTTTTTTt TRRTTtiTggT TrRTYTiTnnT TTTrrrTiTTT TTtTTTrtiTT tttttttttuu'), (5, -1)), 'flip': (R('tttttttttuu TTitrTTTtTT TTTiTrrrTTT TnnTiTYTRrT TggTitTTRRT TTTTTTTTTTt'), (5, -1)),
           'one': (R('TTTTTt TRRtiT TYriTT TggrrT tttttu'), (1, 3))},
    head=(R('''....H.HHh.g..
               ...HH*Hhhgg..
               ..HH*HHhhhhj.
               .HHHhhhfhhhjJ
               .HhhfffffhhjJ
               .Hhfffffffhj.
               .hsf^fff^fsj.
               .Fsfefffefsf.
               ...pfffffp...
               ....sfffs....'''),
          R('''...HHHhYg....
               ..HH**hhgg...
               .HH*HHhhhhh..
               .HHHhhhhhhff.
               .HhhhjhhjFff.
               .Hhhjhhjff^f.
               .hhjFfjssfeff
               ..jj.ssffffp.
               .......ssff..'''),
          R('''....gYhHH....
               ...ggHH*hhj..
               ..HH*HHhhhhj.
               .HHHhhhhhhhjJ
               .HhhjhhhjhhjJ
               .Hhhjhhjhhhj.
               .Fhhjhhjhhjf.
               .shhjhhjhjjs.
               ..jjhhjjjj...
               ....sssss....''')),
    over={0: (-5, 0, R('..T.fsF... ...T......')), 1: (-3, 0, R('.T.ff.'))},
    rest={0: {'l': [(17, 29), (16, 32), (18, 32)], 'r': [(29, 29), (30, 32), (28, 32)]}, 1: {'r': [(21, 29), (25, 32), (29, 31)]}},
    held={0: [('map', 'c', 0)], 1: [('one', 'r', 0)]}, give='l',
    faces={'look': [(3, 6, R('ff^fff^ ffefffe'))]},
    task=[{'head': (0, 1)}, {'things': [('flip', 'c', 0)]}, {'things': [('flip', 'c', 0)], 'l': [(17, 29), (14, 30), (10, 29)], 'face': 'look', 'head': (-1, 0)}, {'things': [('flip', 'c', 0)], 'l': [(17, 29), (14, 30), (10, 29)], 'face': 'look', 'head': (-1, 0)}])

WHO['fenna'] = dict(
    build='woman', skin='pale', H=('hair', 3), A=('flame', 3), C=('timber', 3), X=('water', 4), props={'sheet': (R('.WWWWW WvvvWW WWWWWw WvvWWw WWWWw.'), (1, 4)), 'ball': (R('WWw WwW wWv'), (1, 2))},
    head=((0, R('''...HHWWj......
                   .WWH**wHhj....
                   .WwHHHhhhj....
                   ..HH*HhhhWW...
                   .WHHhhhhhjjj..
                   .HhhfffffhhJ..
                   .Hhjfffffjhj.X
                   .hsf^fff^fsjXx
                   .ssfefffefsxxz
                   ..spfffffpsXz.
                   .KTtTWWTTtTt..
                   ...sffffss....''')),
          (0, R('''..WWhWhj......
                   ..WwH**hj.....
                   ...hjHhhWW....
                   ..WWHHhhhj....
                   ..HHHhhhhhW...
                   .HHhhhhjffff..
                   .Hhhjhhjjfff..
                   .hhhjhhjff^f.X
                   ..jhhjjssfeffX
                   ......ssfffpXz
                   ......sssfWWx.
                   .......ssff...''')),
          (0, R('''.....jWHH.....
                   ....jhwhhWW...
                   ...jjhhHHwW...
                   ..WWhhHjhh....
                   ..wWhhjhhhH...
                   ..jjjhhhHHWW..
                   wWhhhhhhhhHH..
                   .HhhjhhhjhjJ..
                   .hhhjhhjhhjj..
                   ..hjhhjhhjj...
                   ..jj.jsjjj....
                   ....ssss......'''))),
    over={0: (-4, 0, R('..ufFf.. ..Au.... .AaAub.. .....u..')), 1: (-3, 0, R('.uff.. ..u... ...u.. ....u.')), 2: (-4, 0, R('.....u.. ....u... ...u.... ..u.....'))},
    rest={0: {'l': [(18, 29), (16, 32), (15, 31)]}}, held={0: [('sheet', 'l', 0)]}, give='r', gives='sheet',
    task=[{'l': [(18, 29), (16, 32), (18, 31)], 'head': (0, 1)}, {'l': [(18, 29), (17, 31), (21, 31)], 'r': [(28, 29), (29, 31), (25, 31)], 'things': [('ball', 'l', 0)], 'front': 'r'},
          {'r': [(28, 29), (32, 28), (32, 23)], 'things': [('ball', 'r', 0)]}, {'r': [(28, 29), (32, 30), (33, 27)], 'things': [], 'air': [(37, 16, R('WWw WwW wWv'))]}])

WHO['hennie'] = dict(
    build='bent_robe', skin='tan', H=('lilac', 4), A=('petal', 1), X=('soot', 4), drop=2,
    props={'knit': (R('i.....R .t...t. ..t.t.. YyYYyYy yYyyYyo .YyYyo.'), (3, -3)), 'knit2': (R('.i...R. .t...t. ..t.t.. YyYYyYy yYyyYyo .YyYyo.'), (3, -3))},
    head=(R('''Xx........xz.
               XEx.XXxx.xEz.
               XXXXXxxxxxxz.
               .XLlXxxxRrzz.
               .XliXxxxrqzz.
               XXxxxkkkxxzzz
               XxWhWhWhWhWzz
               XxhfffffffhzZ
               Xxhf^fff^fszZ
               XxhfefffefszZ
               XxHppfffppszZ
               XxxsfffffszzZ
               XXxxsffsszzZ.
               .xx........z.'''),
          R('''..xz.Xx......
               ..XExXEx.....
               .XXXXXxxxx...
               .XXXXxLlxxxx.
               XXXXxxlixxxkk
               XXXxxxxxxxxkk
               XXXxxWhWhWhW.
               XXxxxhjjfff..
               XXxxxjsff^f..
               XXxxzjssfeff.
               XXxxzjssfffp.
               XXxxz..ssff..
               XXxxz...sff..
               .xxz.........'''),
          R('''..Xx......xz.
               ..XxxXxx.xxz.
               ..XXXXxxxxxz.
               .XXxxxxxxzzz.
               .XXxxzxxxzzz.
               .XxxxzxzzxzZ.
               .XxxxxxxzxzZ.
               .XxzzxxxxxzZ.
               .XxxzxzxxzzZ.
               .XxxxxzxxxzZ.
               .XxxxzxxxxzZ.
               .XXxxzxzzzzZ.
               ..XxxzxxzzZ..
               ....xxzz.....''')),
    over={2: (-4, 2, R('..XxxZ.. ...xz... ...xz... ....xz.. .....z..'))},
    rest={0: {'l': [(18, 30), (17, 32), (20, 33)], 'r': [(28, 30), (29, 32), (26, 33)]}, 1: {'r': [(24, 30), (26, 32), (28, 32)]}}, held={0: [('knit', 'c', 0)]}, give='l',
    task=[{'l': [(18, 30), (17, 32), (20, 32)]}, {'things': [('knit2', 'c', 0)], 'r': [(28, 30), (29, 32), (26, 32)]}, {'l': [(18, 30), (17, 32), (20, 32)], 'face': 'shut'}, {'things': [('knit2', 'c', 0)], 'r': [(28, 30), (29, 32), (26, 32)]}])

WHO['wat'] = dict(
    build='man', skin='brown', H=('thatch', 5), A=('leaf', 3), C=('timber', 3), X=('jet', 3),
    head=(R('''....HhHHh....
               ..HH*HhHhhj..
               .Hh*hHhhhHhj.
               .HHhhHhhhhjj.
               .Hhhfffffhhj.
               .hhfffffffhj.
               .Fsf^fff^fsF.
               .ssfefffefss.
               ..spffFffps..
               ...sfffffs...
               ....sffss....'''),
          R('''....HhHh.....
               ...H*hHhHh...
               ..Hh*hHhhhh..
               .HHhhHhhhhhh.
               .HhHhhhHhhff.
               .hhhjhhhjfff.
               .hhjhhjsff^f.
               .jhjFfjssfeff
               ..jjsssffffp.
               .....sssfff..
               .......sff...'''),
          R('''....HHHh.....
               ..HHh*hHhj...
               .Hh*hHhhhhj..
               .HHhhHhhHhhj.
               .HhHhHhhhhjjJ
               .hhhHhhhHhhj.
               .FhHhhhjhjjF.
               .shhjhhjhhjs.
               ..jhjhjjjj...
               ...sssssss...
               ....sssss....''')),
    over={0: (-5, 0, R('..n.fsn... ...n.n.... ...o...... ....o.....')), 1: (-3, 0, R('.n.ff.'))},
    rest={0: {'r': [(29, 29), (30, 32), (30, 33)]}},
    faces={'sigh': [(3, 6, R('fffffff eefffee')), (5, 9, R('mmm'))]},
    task=[{}, {'head': (0, 1)}, {'face': 'sigh', 'down': 1}, {'l': [(17, 29), (15, 30), (18, 27)]}])

WHO['goblin_pedlar'] = dict(
    grin=[(4, 6, R('mWqqWqm')), (5, 7, R('mqrqm'))],
    build='child', skin='goblin', H=('leaf', 3), A=('red', 2), C=('timber', 2),
    props={'map': (R('TTTTTTTTt TTGgGTrTt TGkgkTTrt TTGgTTrTt TTTTTTTtt tttttttuu'), (4, -1)), 'roll': (R('WWTTTTt VwTttTu wwttttu'), (1, 1))},
    head=((-1, R('''....FFFfff....
                    G..FFfffffff.n
                    GGFFfffffffsnn
                    .Ggfffffjjjsn.
                    ..gff^fffffsn.
                    ..ngfeffeeesn.
                    ...npffFffpn..
                    ....sffffWs...
                    .....sfffs....''')),
          (1, R('''....FFFff.....
                   G..FFfffffF...
                   GGGFffffjjj...
                   .GGGfffff^f...
                   ..nGgFfffeff..
                   ....nssffffp..
                   ......sfWff...
                   .......sff....''')),
          (0, R('''.TTTTt.WWw.....
                   .TTrTtVWVvw....
                   .TrTrtVwwwwwWw.
                   .TTrTtVWWwVWVvw
                   .TTTTtVWVvwWvVw
                   .ttttuVWvVwwww.
                   ..GGGfffffsss..
                   n.ffffffffss.GG
                   nnfffffffffsGG.
                   ..nffffffsss...
                   ...ssfffsss....
                   ....sssss......'''))),
    behind={0: (-9, -18, R('....WWw.WWw...... ...WWVwWWVwTTTTt. ...wwwwwwwwTTrTrt .WWw.WWw.WWTrTrTt WWVwWWVwWWVTTrTTt wwwwwwwwwwwTrTrTt ..WWw.WWw.wTTTTtt .WWVwWWVwWwttttuu .wwwwwwwwww......')),
            1: (-13, -15, R('.WWw..... .WVwWWw.. .WWwWVwTTt .WwwWWwTrt .WwwWwwTTt .WwwWwwTrt .WwwWwwTTt .wwwWwwTtt .wwwwwwTtt uuuuuuuuuu .wwvwwvttu .wwvwwvttu .wwvwwvttu ..wv.wv.tu'))},
    drop=1, rest={0: {'l': [(18, 32), (17, 34), (20, 34)], 'r': [(27, 32), (28, 34), (25, 34)]}, 1: {'r': [(21, 32), (25, 34), (28, 33)]}}, held={0: [('map', 'c', 0)], 1: [('roll', 'r', 0)]}, give='l', gives='roll',
    faces={'both': [(8, 3, R('fff f^f fef'))]},
    task=[{}, {'face': 'both'}, {'face': 'both', 'l': [(18, 32), (15, 32), (13, 29)]}, {'l': [(18, 32), (15, 32), (13, 29)]}])

WHO['rowan'] = dict(
    build='man', skin='fair', H=('hair', 2), A=('stone', 5), C=('stone', 3), X=('wine', 3), line='1',
    props={'mirror': (R('.oYYo. YLLLLy YLWLLy YLLfLy .oyyo. ..tu.. ..tu..'), (2, 6)), 'mirror2': (R('.oYYo. YLFLWy YFfFLy YLfLLy .oyyo. ..tu.. ..tu..'), (2, 6))},
    head=((0, R('''...XXxxxxxz..
                   ..XXzXXxxzxz.
                   .55544443332.
                   5511511511332
                   5444444443332
                   .11111111111.
                   .54hfffffh32.
                   .54f^fff^f32.
                   .44fefffef32.
                   .43pfffffp21.
                   ..3ssfffss1..
                   ....sffss....''')),
          (0, R('''..XXx........
                   XXxxxx.......
                   XxzXXxz......
                   xz.454z......
                   ..5554333.55.
                   ..5554441144.
                   ..111111111..
                   ..55433hhfff.
                   ..55433jff^f.
                   ..54432ssfeff
                   ..4443.ssfffp
                   ..3332..sff..''')),
          (0, R('''....XXx......
                   ....Xxxxz....
                   ...XzxXxzz...
                   ...x454x.z...
                   ...55444332..
                   ..5544433321.
                   ..1111111111.
                   ..5544433221.
                   ..5443332221.
                   ..4433322211.
                   ..4333322111.
                   ...33222111..'''))),
    over={0: (-5, 0, R('..WWffWW.. .5.4334.3. ..4.33.3.. .4.4334.3. .......... 1111Yy1111')), 1: (-3, 0, R('..5ff.. .5.43.. ..4.3.. .4.43.. ....... 1111111')), 2: (-5, 0, R('.......... .5.4334.3. ..4.33.3.. .4.4334.3. .......... 1111111111'))},
    rest={0: {'r': [(29, 29), (32, 32), (33, 30)]}, 1: {'r': [(21, 29), (27, 33), (32, 32)]}}, held={0: [('mirror', 'r', 0)], 1: [('mirror', 'r', 0)]}, give='l',
    faces={'smile': [(5, 9, R('m.m')), (6, 10, R('m'))]},
    task=[{'things': [('mirror2', 'r', 0)], 'r': [(29, 29), (32, 31), (32, 28)]}, {'things': [('mirror2', 'r', 0)], 'r': [(29, 29), (32, 31), (32, 28)], 'l': [(17, 29), (14, 26), (16, 20)], 'face': 'smile'},
          {'things': [('mirror2', 'r', 0)], 'r': [(29, 29), (32, 31), (32, 28)], 'l': [(17, 29), (14, 25), (17, 19)], 'face': 'smile'}, {'things': [('mirror2', 'r', 0)], 'r': [(29, 29), (32, 31), (32, 28)], 'face': 'smile', 'air': [(38, 21, R('.W. WWW .W.'))]}])


# ---------------------------------------------------------------- the road's own: she sells animals, and says what is wrong with them first
WHO['hortense'] = dict(
    build='stout_robe', skin='tan', H=('ash', 4), A=('slate', 3), C=('chestnut', 3), X=('straw', 3), sleeve='wvV', line='V', bare=.6, sit='mug',
    head=((1, R('''............uu.
                   ...HHHhh..WWWuu
                   ..HH**hhWWwwu..
                   .HH*HHhhWwwv...
                   .HHHhjhhhwvhj..
                   .HhhfffffhhjJ..
                   .Hhfffffffhj...
                   .hsf^fff^fsj...
                   .hsfefffefsj...
                   ..hpffFffpjj...
                   ...sfffffsj....
                   ....sffss......''')),
          (-1, R('''.uu...........
                    uuWWWHHHhh....
                    .uwwWW**hhhh..
                    ..vwwWHhhhhhj.
                    ...vwHHhhhhff.
                    ..HHhhhhhjfff.
                    ..HHhhhhjff^f.
                    ..hhjjFfssfeff
                    ..jjJj.ssfffp.
                    .......ssfff..
                    ........sff...''')),
          (-1, R('''.uu............
                    uuWWW..HHHhh...
                    .uwwWWH**hhhj..
                    ..vwwWHHhhhhhj.
                    ...vwhHhhhhhhj.
                    ...HHhhjhhhjhjJ
                    ...HhhhjhhhjhjJ
                    ...hhhjhhjhhhj.
                    ....hjhHHhjhj..
                    .....jHhhjjJ...
                    .....hhjjJ.....'''))),
    over={0: (-5, 0, R('.CWffffwD. .CcXffxcD. .CcccWTcD. .CccDDDdD. .CccCcddD.')), 1: (-3, 0, R('..CWff. ..CcXx. ..CccT ..CcDD ..Cccd')), 2: (-5, 0, R('.C......D. ..C....D.. ...Cc.D... ....cd.... CcccccccdD'))},
    low={0: (-5, 6, R('CccccccddD CcTcgccDDD CDDDDccCCD CCCcDcccdD CcccDcccdD cccddccddD')), 1: (0, 6, R('Cccd CcTd CDDD CCcD Cccd ccdd'))},
    rest={0: {'l': [(16, 30), (13, 33), (17, 35)], 'r': [(30, 30), (33, 33), (29, 35)]}, 1: {'r': [(21, 29), (17, 33), (22, 35)]}, 2: {'l': [(16, 30), (13, 33), (17, 35)], 'r': [(30, 30), (33, 33), (29, 35)]}},
    task=[{}, {'r': [(30, 30), (33, 31), (30, 27)], 'front': 'r'}, {'r': [(30, 30), (33, 31), (30, 27)], 'front': 'r', 'head': (1, 0), 'face': 'shut'}, {'r': [(30, 30), (33, 31), (31, 28)], 'front': 'r', 'head': (1, 0)}])


def alike(of, without='', **own):
    """Somebody whose hair is cut as `of`'s, and nothing else is theirs; `without`: the letters of what that one wears in it, or what is there instead."""
    swap = str.maketrans(without if isinstance(without, dict) else {ch: '.' for ch in without})
    bare = lambda rows: [r.translate(swap) for r in rows]
    head = tuple((h[0], bare(h[1])) if isinstance(h, tuple) else bare(h) for h in own.get('head', WHO[of]['head']))
    return {**{k: v for k, v in WHO[of].items() if k in ('build', 'skin', 'drop')}, 'sit': 'talk', **own, 'head': head}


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
WHO['crowd_grey'] = alike('bram', build='stout', skin='brown', H=('stone', 4), A=('tile', 2), C=('khaki', 2), sit='mug', over={0: (-4, 0, R('...ff...')), 1: (-3, 0, R('....f..'))})
WHO['crowd_shawl'] = alike('mabel', 'Ttu', build='robe', skin='pale', H=('tile', 3), A=('lilac', 1), C=('lilac', 1), X=('petal', 2), over=SHAWL)
WHO['crowd_reader'] = alike('ivo', 'gY', build='man', skin='tan', H=('straw', 3), A=('blue', 2), C=('ash', 2), X=('timber', 3), sit='mug',
                            over={0: (-5, 0, R('X...ff.... Xx..ff.... .Xx....... ..Xx...... ...Xx.....')), 2: (-5, 0, R('.......xX. ......xX.. .....xX... ....xX.... ...xX.....'))})
WHO['crowd_elder'] = alike('ferrol', build='bent', skin='tan', H=('plaster', 5), A=('pine', 3), C=('umber', 2), X=('tile', 2), over={0: (-4, 0, R('.XxffxZ. ..XxxZ.. ...XZ...')), 1: (-3, 0, R('..XxxZ. ...XxZ.'))})
WHO['crowd_kid'] = alike('child_alt', build='girl', skin='brown', H=('jet', 3), A=('straw', 3), C=('straw', 3), X=('red', 2))
WHO['crowd_player'] = alike('joss', skin='brown', H=('soot', 2), A=('rust', 3), C=('soot', 2), props={'lute': (LUTE, (11, 4)), 'side': (LUTE, (6, 7)), 'up': (LUTE_UP, (11, 4))},
                            over={0: (-4, 0, R('..WffW..'))}, rest=WHO['loras']['rest'], held=WHO['loras']['held'], give='l',
                            task=[{'things': [('up', 'r', 1)], 'air': [(10, 17, R('.WW .W. WW.'))]}, {'glad': True, 'air': [(9, 14, R('.WW .W. WW.'))]}, {'things': [('up', 'r', 1)], 'glad': True}, {}])

# ---------------------------------------------------------------- the shift at Blackiron (PitShift), going home: a lamp each, in the hand or on the cap
def capped(of, cap, cut):
    """`of`'s three heads in a cap of three: its rows, then the head's own from row `cut` on."""
    out = []
    for h, c, n in zip(WHO[of]['head'], cap, cut):
        rows = c + (h[1] if isinstance(h, tuple) else h)[n:]
        w = max(map(len, rows))
        out.append([r.center(w, '.') for r in rows])
    return tuple(out)


FLAME = {'9': (C('flame', 4), C('flame', 4)), '8': (C('flame', 3), C('flame', 3)), '7': (C('flame', 2), C('flame', 2))}
PIT_LAMP = (R('..4.. .4.3. 44433 39983 38873 .322.'), (2, -1))
PIT_CAP = (R('..XXXxxx... .XXx44xxzz. .Xx4994xxz. zzzz88zzzzz'), R('..XXXxxx... .XXxxxxxz4. .Xxxxxxz498 zzzzzzzz487'), R('..XXXxxx... .XXxxxxxzz. .Xxxxxxxxz. zzzzzzzzzzz'))
FLAT_CAP = (R('...XXXxx... .XXXxxxxxz. XXxxxxxxxzz .zzzzzzzzz.'), R('..XXXxx.... .XXxxxxxx.. XXxxxxxxxxz ..zzzzzzzzz'), R('...XXXxx... .XXXxxxxxz. XXxxxxxxxzz .zzzzzzzzz.'))
FELT_HAT = (R('...XXxxz... ..XXxxxzz.. ..uuuuuuU.. XXXxxxxxxzz .zzzzzzzzz.'),) * 3
BRACES = {0: (-4, 0, R('.u....u. .u....u. .u....u. .u....u.')), 2: (-4, 0, R('.u....u. ..u..u.. ...uu... ...uu...'))}
HANGS = {0: {'l': [(17, 29), (14, 30), (13, 29)]}, 1: {'r': [(21, 29), (24, 31), (29, 29)]}, 2: {'r': [(29, 29), (32, 30), (33, 29)]}}   # the arm a lamp hangs from
HELD_LAMP = {0: [('lamp', 'l', 0)], 1: [('lamp', 'r', 0)], 2: [('lamp', 'r', 0)]}
SHIFT = dict(key=FLAME, bowed=1)

WHO['pit_fore'] = alike('garrick', head=capped('garrick', PIT_CAP, (3, 3, 3)), skin='fair', H=('stone', 3), A=('slate', 3), C=('soot', 2), X=('timber', 3), over=BRACES,
                        props=WHO['garrick']['props'], rest=WHO['garrick']['rest'], held=WHO['garrick']['held'], **SHIFT)
WHO['pit_tall'] = alike('wat', head=capped('wat', FLAT_CAP, (4, 4, 4)), rows=(9, 9), skin='brown', H=('jet', 3), A=('rust', 2), C=('ash', 2), X=('ash', 4), bare=.5,
                        props={'lamp': PIT_LAMP}, rest=HANGS, held=HELD_LAMP, **SHIFT)
WHO['pit_tall']['head'][2][6:8] = R('.HhHhhhjhjjj. .hhhjhhjhhjj.')   # his hair over his ears: before a dark cart they were two eyes
WHO['pit_big'] = alike('brann', {'T': 'h'}, build='huge', head=capped('brann', PIT_CAP, (3, 3, 3)), skin='tan', H=('hair', 2), A=('khaki', 3), C=('umber', 2), X=('soot', 3), over=BRACES,
                       props={'pail': PAIL}, held={0: [('pail', 'r', 0)], 1: [('pail', 'r', 0)], 2: [('pail', 'l', 0)]}, **SHIFT)
WHO['pit_lass'] = alike('ilka', {'4': 'f', '5': '.'}, build='lass', skin='tan', H=('soot', 3), A=('plaster', 3), C=('timber', 2), X=('red', 2), over=BRACES,
                        props={'lamp': PIT_LAMP}, rest=HANGS, held=HELD_LAMP, **SHIFT)
WHO['pit_old'] = alike('ferrol', build='bent', head=capped('ferrol', FELT_HAT, (3, 3, 3)), skin='fair', H=('plaster', 5), A=('moss', 3), C=('umber', 2), X=('khaki', 3),
                       props={'lamp': PIT_LAMP}, rest=HANGS, held=HELD_LAMP, **SHIFT)
WHO['pit_lad'] = alike('child', head=capped('child', PIT_CAP, (5, 5, 5)), skin='tan', H=('thatch', 4), A=('blue', 2), C=('timber', 2), X=('tile', 3), **SHIFT)
