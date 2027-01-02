"""The six of Port Slippers (features/isle_pirates), retired, all in slippers."""
from folk_looks import APRON, HEM, R
from kit import C


def slippers(ramp):
    return {'M': C(ramp, 3), 'K': C(ramp, 2)}


HOMES = {
    # the terror of the southern seas: a captain's hat, one eye, and that one's guessing
    'pirate_agatha': dict(
        build='stout_robe', drop=1, skin='fair', H=('silver', 4), A=('soot', 2), C=('soot', 2), X=('soot', 3), sleeve='Aab', low=HEM, key={**slippers('madder'), 'g': C('gilt', 3), 'G': C('gilt', 4)},
        head=(R('''...XXXXxxx...
                   ..XXXXxxxxz..
                   ..XXXxGgxxz..
                   ..ggggGgggg..
                   XXXXXxxxxxzzz
                   .zxxxxxxxxxz.
                   .HHhfffffkhj.
                   .Hsf^ffkkksj.
                   .hsfeffkkksj.
                   .hhpfffffphj.
                   .hhsfffffshj.
                   ..hj.sffs.hj.'''),
               R('''...XXXXxx....
                   ..XXXXxxxxz..
                   ..XXxxxxxGz..
                   ..gggggggGg..
                   .XXXXxxxxxzzz
                   ..zxxxxxxxxz.
                   .HH*Hhhhkkff.
                   .HHhhhhjff^f.
                   .Hhhhhjssfeff
                   .hhhhhjsfffp.
                   .hhhhj.sffff.
                   ..hj....sff..'''),
               R('''...XXXXxxx...
                   ..XXXXxxxxz..
                   ..XXxxxxxxz..
                   ..ggggggggg..
                   XXXXXxxxxxzzz
                   .zxxxxxxxxxz.
                   .HH**Hhhhhhj.
                   .HHhhhhhhhhjJ
                   .HhhjhhhjhhjJ
                   .hhhjhhjhhjjJ
                   ..hjhhjhhjj..
                   ...jhjjhjj...''')),
        over={0: (-4, 0, R('.wWWWwv. ..vWWv.. ...gg... ...ab... ...gb... ...ab... ...gb...'))},
        rest={0: {'l': [(16, 30), (15, 33), (18, 35)], 'r': [(30, 30), (32, 33), (28, 35)]}}),
    # silent, they call him: the mouth is open in every picture there is
    'pirate_bastien': dict(
        build='man', skin='tan', H=('timber', 3), A=('plaster', 4), C=('woad', 1), X=('red', 3), sleeve='Lwv', bare=.35, key={**slippers('woad'), 'L': C('woad', 2), 'q': C('wine', 0)},
        head=(R('''....XXXxx....
                   ..XXXwxxxxz..
                   .XXwxxxxwxxz.
                   .XxxxxwxxxxzX
                   .zzzzzzzzzzXx
                   .hffffffffhzx
                   .hsf^fff^fs.z
                   .hsfefffefs..
                   ..ppffFffpp..
                   ..HHHhFhhhj..
                   .Hh..sffs.hj.
                   ....sffss....'''),
               R('''....XXXxx....
                   ..XXXwxxxxz..
                   .XXwxxxxwxxz.
                   XXxxxxwxxxxz.
                   xXzzzzzzzzzz.
                   xzHhhhhhffff.
                   .zHhhhhjff^f.
                   ..hhfFjssfeff
                   ..hhjsssfffFp
                   ...jj.sfHHhhh
                   ......sfffs.j
                   ......sssff..'''),
               R('''....XXXxx....
                   ..XXXwxxxxz..
                   .XXwxxxxwxxz.
                   .XxxxwxxxxxzZ
                   .zzzzXXxzzzz.
                   .hhhXxzXxhhj.
                   .hhXxhhjXxhj.
                   .hhxzhhjjzhj.
                   .hhhhjhhjhjj.
                   ..hhjhhjhjj..
                   ...sssssss...
                   ....sssss....''')),
        over={0: (-5, 0, R('.LLLLLLLL. .......... LLLLLLLLLL .......... LLLLLLLLLL')), 1: (-4, 0, R('.LLLLLL. ........ LLLLLLL. ........ LLLLLLL.')), 2: (-5, 0, R('.LLLLLLLL. .......... LLLLLLLLLL .......... LLLLLLLLLL'))},
        task=[{'r': [(29, 29), (33, 30), (35, 25)]}, {'r': [(29, 29), (34, 30), (38, 27)]}, {'r': [(29, 29), (33, 30), (35, 25)], 'l': [(17, 29), (13, 30), (11, 26)]}, {'l': [(17, 29), (12, 30), (9, 28)]}]),
    # ten of them, and all ten useful
    'pirate_fingers': dict(
        build='man', drop=1, skin='fair', H=('ash', 3), A=('weed', 2), C=('soot', 2), X=('gilt', 3), sleeve='Wwv', bare=.5, key=slippers('straw'),
        head=(R('''....FFFff....
                   ..FFFFfffff..
                   .FFFffffffff.
                   .Ffffffffffs.
                   .fffffffffss.
                   .fsf^fff^fss.
                   FfsfefffefssS
                   sfsppfFfppssS
                   ..HhhhhhhhJ..
                   ..Hh*sffhhJ..
                   ...HhhhhhJ...
                   ....hhhjj....'''),
               R('''....FFFff....
                   ..FFFFFfff...
                   .FFFffffffff.
                   .Fffffffffff.
                   .fffffffffff.
                   .fffffssff^f.
                   .ffsfFfssfeff
                   .sssffsssffFf
                   ..ssshHhhhhh.
                   ....HHh*hsff.
                   .....Hhhhhhj.
                   ......hhhjj..'''),
               R('''....FFFff....
                   ..FFFFfffff..
                   .FFFffffffff.
                   .Ffffffffffs.
                   .fffffffffss.
                   .fffffffffss.
                   FffffffffsssS
                   sffffffffsssS
                   ..hhfffsshh..
                   ..shhssshhs..
                   ...sssssss...
                   ....sssss....''')),
        over={0: (-2, 0, R('WWwv WWwv WWwv .Ww. .Ww.'))},
        task=[{'l': [(17, 29), (13, 30), (12, 26)], 'r': [(29, 29), (33, 30), (34, 26)]}, {'l': [(17, 29), (13, 30), (11, 25)], 'r': [(29, 29), (33, 30), (35, 25)]}, {'l': [(17, 29), (13, 30), (12, 26)], 'r': [(29, 29), (33, 30), (34, 26)]}, {}]),
    # he never liked the boarding. He liked the cooking
    'pirate_hugh': dict(
        build='huge', drop=1, skin='brown', H=('soot', 3), A=('petal', 1), C=('canvas', 4), X=('straw', 2), bare=.55, over=APRON, key=slippers('leaf'),
        head=(R('''....XXXxx....
                   ..XXXxXxxxz..
                   .XXxXxxXxxxz.
                   .XxXxxXxxXxz.
                   .zZzzZzzZzzZ.
                   .hsfffffffsj.
                   .hsf^fff^fsj.
                   FfsfefffefssS
                   .HhpffFffphJ.
                   .HHhhsffhhhJ.
                   .H*HhhhhhhjJ.
                   ..HHhhhhhjj..
                   ....hhhjj....'''),
               R('''....XXXxx....
                   ..XXXxXxxxz..
                   .XXxXxxXxxxz.
                   .XxXxxXxxXxz.
                   .zZzzZzzZzzZ.
                   .HHhhhhjffff.
                   .Hhhhhhjff^f.
                   .hhhfFjssfeff
                   .hhhhsjssfffp
                   ..HHhhhhhhhh.
                   ..H*Hhhhhsff.
                   ...HHhhhhhhj.
                   .....hhhhjj..'''),
               R('''....XXXxx....
                   ..XXXxXxxxz..
                   .XXxXxxXxxxz.
                   .XxXxxXxxXxz.
                   .zZzzZzzZzzZ.
                   .HH*Hhhhhhhj.
                   .HhhjhhhjhhjJ
                   FhhhjhhjhhjjS
                   .hhhjhhjhjjj.
                   ..hhjhhjjjj..
                   ...sssssssS..
                   ....sssss....
                   .............'''))),
    # the navigator, which is why they live here
    'pirate_odile': dict(
        build='woman', skin='brown', H=('silver', 3), A=('woad', 3), C=('woad', 2), X=('copper', 3), key=slippers('wine'),
        props={'rule': (R('TT Tt Tk Tt Tk Tt Tk tu'), (1, 6))},
        head=(R('''.....HHhj....
                   ....HH*hj....
                   ....Hhhhj....
                   ...jHhhhj....
                   ..HH**Hhhhj..
                   .HHhhfffhhhj.
                   .Hhfffffffhj.
                   .Hsf^fff^fsj.
                   .hsyeyfyeysj.
                   ..ppfffffpp..
                   ...sfffffs...
                   ....sffss....'''),
               R('''.HHh.........
                   HH*hj........
                   HhhjJ........
                   .jjhHHhhh....
                   ..HH**Hhhhh..
                   .HHHhhhhhhff.
                   .HHhhhhhjfff.
                   .Hhhhhhjff^f.
                   .hhjFfjssyeyf
                   ..jjssssffpp.
                   .....ssffff..
                   ......sssff..'''),
               R('''.....HHh.....
                   ....HH*hj....
                   ....Hhhhj....
                   ....jHhhj....
                   ..HH**Hhhhj..
                   .HHhhhhhhhhj.
                   .HhhjhhhjhhjJ
                   .hhhjhhjhhjj.
                   ..hhjhhjhjj..
                   ...jhjhhjj...
                   ...jsssssj...
                   ....sssss....''')),
        rest={0: {'r': [(28, 29), (31, 32), (31, 29)]}, 1: {'r': [(21, 29), (25, 32), (29, 30)]}}, held={0: [('rule', 'r', 1)], 1: [('rule', 'r', 1)]},
        task=[{'face': None, 'head': (1, 1), 'r': [(28, 29), (31, 32), (31, 29)]}, {'head': (1, 1), 'r': [(28, 29), (31, 31), (30, 27)]}, {'head': (1, 1), 'r': [(28, 29), (31, 31), (30, 27)]}, {'r': [(28, 29), (31, 32), (31, 29)]}]),
    # he keeps the score, and has been asleep since the ninth of the month; nobody knows of which
    'pirate_noll': dict(
        build='bent', drop=3, skin='fair', H=('plaster', 5), A=('madder', 2), C=('canvas', 3), X=('woad', 3), nightcap=(4, 'blue'), key=slippers('moss'),
        props={'broom': (R('.t. .t. .t. .t. .t. .t. .t. .t. .t. .t. .u. .u. .u. TtT Ttu tTu'), (1, 5))},
        head=((1, R('''....XXXXx......
                   ..XXXXxxxxzz...
                   .XXXxxxxxxxzzz.
                   .XXxxxxxxxxz.zz
                   .WWWWWwwwwwv.xz
                   .wWWWwwwwwvv.WW
                   .HsfffffffsJ.ww
                   .hsWWfffWWsj...
                   .hseefffeesj...
                   .HhpffFffphj...
                   .HHHhhfhhhhj...
                   .H*HHhhhhhhj...
                   ..HHhhhhhhj....
                   ...HHhhhhj.....
                   ....Hhhhj......
                   .....hhj.......''')),
               (-1, R('''......XXXXx....
                   ...zXXXXxxxxz..
                   .zzXXXxxxxxxxz.
                   zz.XXxxxxxxxxz.
                   xz.WWWWWwwwwww.
                   WW.wWWWwwwwwwv.
                   ww.HHhhhhjffff.
                   ...HhhhhhjffWW.
                   ...hhhfFjssfeef
                   ...jhhhjssfffFp
                   ....HHhhhhhhhh.
                   ....H*Hhhhhhhhj
                   .....HHhhhhhhj.
                   ......HHhhhhj..
                   ........Hhhj...
                   .........hj....''')),
               (-1, R('''......XXXXx....
                   ...zXXXXxxxxz..
                   .zzXXXxxxxxxxz.
                   zz.XXxxxxxxxxz.
                   xz.WWWWWwwwwwv.
                   WW.wWWWwwwwwwv.
                   ww.HHhhhhhhhhj.
                   ...HhhjhhhjhhjJ
                   ...hhhjhhjhhjj.
                   ...hhjhhjhhjjj.
                   ....hjhhjhjjj..
                   .....sssssss...
                   ......sssss....
                   ...............
                   ...............
                   ...............'''))),
        rest={0: {'r': [(28, 30), (31, 33), (31, 31)]}, 1: {'r': [(22, 30), (27, 33), (30, 31)]}}, held={0: [('broom', 'r', 1)], 1: [('broom', 'r', 1)]},
        task=[{}, {'head': (0, 1), 'down': 1}, {'head': (0, 1), 'down': 1}, {'head': (0, 1)}]),
}
