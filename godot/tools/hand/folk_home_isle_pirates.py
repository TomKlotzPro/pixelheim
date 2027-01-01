"""The six of Port Slippers (features/isle_pirates), retired, all in slippers."""
from folk_looks import APRON, HEM, R
from kit import C


def slippers(ramp):
    return {'M': C(ramp, 3), 'K': C(ramp, 2)}


HOMES = {
    # the terror of the southern seas: a captain's hat, one eye, and that one's guessing
    'pirate_agatha': dict(
        build='stout_robe', skin='fair', H=('silver', 4), A=('soot', 2), C=('soot', 2), X=('soot', 2), sleeve='Aab', low=HEM, key={**slippers('madder'), 'g': C('gilt', 3), 'G': C('gilt', 4)}, drop=1,
        head=(R('''.....XXxx.....
                   ...XXXXxxxz...
                   XX.XXXXxxxz.zz
                   .XXXxxGgxxxzz.
                   ..gggggggggg..
                   ..hhffffffhj..
                   .Hhf^fkkkkhj..
                   .HhfeffkkfshJ.
                   .HhffFffkfsjJ.
                   .Hhpffffffsjj.
                   ..hhfmmmfshj..
                   ..jhsffffshj..'''),
              R('''.....XXxx....
                   ...XXXXxxxz..
                   .X.XXXxxxxz.z
                   .XXXxxxxxGgz.
                   ..ggggggggg..
                   .HHhhhhffff..
                   .HhhhhhfF^ff.
                   HHhhhhhsffeff
                   HhhjhhhsfffFf
                   .hhjjhhjffff.
                   ..hhjjhjfmm..
                   ...jj.jsfff..'''),
              R('''.....XXxx.....
                   ...XXXXxxxz...
                   XX.XXXXxxxz.zz
                   .XXXxxxxxxxzz.
                   ..gggggggggg..
                   ..HhhhhhhhjJ..
                   .HHhhjhhhhjjJ.
                   .HhhjhhhjhhjJ.
                   .HhhjhhhjhhjJ.
                   .hhhjhhjjhjjJ.
                   ..hjjhhjjhjJ..
                   ...jjhhjjjj...''')),
        over={0: (-4, 0, R('.wWWWwv. ..vWWv.. ...gg... ...ab... ...gb... ...ab... ...gb...'))},
        rest={0: {'l': [(16, 30), (15, 33), (18, 35)], 'r': [(30, 30), (32, 33), (28, 35)]}}),
    # silent, they call him: the mouth is open in every picture there is
    'pirate_bastien': dict(
        build='man', skin='tan', H=('hair', 1), A=('plaster', 4), C=('woad', 1), X=('madder', 3), sleeve='Lwv', bare=.35, key={**slippers('woad'), 'L': C('woad', 2), 'q': C('wine', 0)},
        head=(R('''...XXXxx....
                   ..XXXXxxxz..
                   .XXwxxxwxxz.
                   .XxxxxxxxxzX
                   .zzzzzzzzzXz
                   .hfffffffhz.
                   .ff^fff^fs..
                   .hfeFffefs..
                   .hffFffffs..
                   .HHhhHhhhjj.
                   Hh.fqqqfs.jj
                   ...sfffs....'''),
              R('''...XXXxx....
                   ..XXXXxxxz..
                   .XXwxxxwxxz.
                   XXxxxxxxxxz.
                   zXzzzzzzzzz.
                   .Xhhhffffff.
                   ..hhfFsff^f.
                   ..hhsfsffeff
                   ..hhsffffFf.
                   ...hsfHHhhhj
                   ....sffqqf.j
                   .....ssff...'''),
              R('''...XXXxx....
                   ..XXXXxxxz..
                   .XXwxxxwxxz.
                   .XxxxxxxxxzX
                   .zzzxXxzzzXz
                   .hhxXzxhhhz.
                   .hhXz.xxhh..
                   .hhxhhhzhj..
                   .hhhhhhhhj..
                   ..hhhhhjj...
                   ...ssssS....
                   ...sssS.....''')),
        over={0: (-5, 0, R('.LLLLLLLL. .......... LLLLLLLLLL .......... LLLLLLLLLL')), 1: (-4, 0, R('.LLLLLL. ........ LLLLLLL. ........ LLLLLLL.')), 2: (-5, 0, R('.LLLLLLLL. .......... LLLLLLLLLL .......... LLLLLLLLLL'))},
        task=[{'r': [(29, 29), (33, 30), (35, 25)]}, {'r': [(29, 29), (34, 30), (38, 27)]}, {'r': [(29, 29), (33, 30), (35, 25)], 'l': [(17, 29), (13, 30), (11, 26)]}, {'l': [(17, 29), (12, 30), (9, 28)]}]),
    # ten of them, and all ten useful
    'pirate_fingers': dict(
        build='man', skin='fair', H=('ash', 3), A=('weed', 2), C=('soot', 2), X=('gilt', 3), sleeve='Wwv', bare=.5, key=slippers('straw'),
        head=(R('''...FFfff....
                   ..FFfffffs..
                   .FFfffffffs.
                   .Fffffffffs.
                   .fff^ff^ffs.
                   FffefFfefssS
                   sffffFfffssS
                   XhpffffffshX
                   .HhhhmmhhhJ.
                   .HHhhhhhhjJ.
                   ..HHhhhhjJ..
                   ...Hhhhjj...'''),
              R('''...FFfff....
                   ..FFfffffs..
                   .FFfffffffs.
                   .Ffffffffff.
                   .ffffsfff^f.
                   .ffsfFsffeff
                   .sfssfsfffFf
                   ..sshXhffff.
                   ...HHhhhhmm.
                   ...HHhhhhhh.
                   ....Hhhhhhj.
                   .....Hhhjj..'''),
              R('''...FFfff....
                   ..FFfffffs..
                   .FFfffffffs.
                   .Ffffffffss.
                   .fffffffffs.
                   Ffffffffssss
                   sfffffsssssS
                   Xhhffffsshhx
                   .hhhhssshhj.
                   ..hhssssSj..
                   ...ssssS....
                   ...sssS.....''')),
        over={0: (-2, 0, R('WWwv WWwv WWwv .Ww. .Ww.'))},
        task=[{'l': [(17, 29), (13, 30), (12, 26)], 'r': [(29, 29), (33, 30), (34, 26)]}, {'l': [(17, 29), (13, 30), (11, 25)], 'r': [(29, 29), (33, 30), (35, 25)]}, {'l': [(17, 29), (13, 30), (12, 26)], 'r': [(29, 29), (33, 30), (34, 26)]}, {}]),
    # he never liked the boarding. He liked the cooking
    'pirate_hugh': dict(
        build='huge', skin='brown', H=('jet', 1), A=('petal', 1), C=('canvas', 4), X=('straw', 2), bare=.55, over=APRON, key=slippers('leaf'),
        head=(R('''....XXxx....
                   ..XXXXxxxz..
                   .XXXxxxxxxz.
                   .XxzxzxzxzZ.
                   .hfffffffhj.
                   .ff^fff^fsj.
                   FffefFfefssS
                   sfffFFfffssS
                   .ffffffffss.
                   .Hhhfmmfhhj.
                   .HHhhhhhhjj.
                   ..Hhhhhhjj..'''),
              R('''....XXxx....
                   ..XXXXxxxz..
                   .XXXxxxxxxz.
                   .XxzxzxzxzZ.
                   .hhhhfffff..
                   .hhfFsff^ff.
                   .hhssfffefff
                   .hhhsfffffFf
                   ..hhhffffff.
                   ..HHhhhffmm.
                   ...HHhhhhhj.
                   ....Hhhhjj..'''),
              R('''....XXxx....
                   ..XXXXxxxz..
                   .XXXxxxxxxz.
                   .XxzxzxzxzZ.
                   .hhhhhhhhhj.
                   .hhhhhhhhjj.
                   Fhhhhhhhhjj.
                   shhhhhhhhjjS
                   .hhhhhhhjjj.
                   ..ffssssss..
                   ...sssssS...
                   ...ssssS....'''))),
    # the navigator, which is why they live here
    'pirate_odile': dict(
        build='woman', skin='brown', H=('silver', 3), A=('woad', 3), C=('woad', 2), X=('copper', 3), key=slippers('wine'),
        props={'rule': (R('TT Tt Tk Tt Tk Tt Tk tu'), (1, 6))},
        head=(R('''.....HHhj...
                   ....HHhhjj..
                   ...HHHhhhj..
                   ..HHHHhhhhj.
                   .HHhhffffhjj
                   .Hhfff^fffsj
                   .hfXXXfXXXs.
                   .hfXeXXXeXs.
                   .jfXXXfXXXS.
                   ..ffffFfsS..
                   ..sffmmfsS..
                   ...sffssS...'''),
              R('''...HHj......
                   ..HHhjj.....
                   ..HHhHHhhj..
                   ..hHHHhhhhj.
                   .HHHhhhhfff.
                   .HhhhhfFff^.
                   .HhhhsfXXXXf
                   ..hhhssfXeXf
                   ..hhjssfXXXf
                   ...jj.sffff.
                   ......sffmm.
                   .......sff..'''),
              R('''.....HHhj...
                   ....HHhhjj..
                   ...HHhhhjjj.
                   ..HHHhjhhhj.
                   .HHHhhhhhhjj
                   .HHhhjhhhjjj
                   .Hhhhjhhhjjj
                   .hhhjhhjhhjj
                   ..hhjhhjhjj.
                   ...hhjjjjj..
                   ....ssssS...
                   ....sssS....''')),
        rest={0: {'r': [(28, 29), (31, 32), (31, 29)]}, 1: {'r': [(21, 29), (25, 32), (29, 30)]}}, held={0: [('rule', 'r', 1)], 1: [('rule', 'r', 1)]},
        task=[{'face': None, 'head': (1, 1), 'r': [(28, 29), (31, 32), (31, 29)]}, {'head': (1, 1), 'r': [(28, 29), (31, 31), (30, 27)]}, {'head': (1, 1), 'r': [(28, 29), (31, 31), (30, 27)]}, {'r': [(28, 29), (31, 32), (31, 29)]}]),
    # he keeps the score, and has been asleep since the ninth of the month; nobody knows of which
    'pirate_noll': dict(
        build='bent', skin='pale', H=('plaster', 4), A=('madder', 2), C=('canvas', 3), X=('woad', 3), nightcap=(4, 'blue'), key=slippers('moss'),
        props={'broom': (R('.t. .t. .t. .t. .t. .t. .t. .t. .t. .t. .u. .u. .u. TtT Ttu tTu'), (1, 5))},
        head=(R('''......XXx...
                   ....XXXxxzWw
                   ...XXXxxxzwv
                   ..WwWwWwWwv.
                   ..hfffffffh.
                   .Hhf^ff^fsh.
                   .HheefFeesh.
                   .HhffFFffsh.
                   .HHhhhhhhhjj
                   .HHhhmmhhhjj
                   ..HHhhhhhjj.
                   ..HHhhhhhj..
                   ...Hhhhhjj..
                   ....Hhhjj...'''),
              R('''..XXXx......
                   .XXXXxxz....
                   wWXXXxxxz...
                   vwWwWwWwWwv.
                   ..Hhhhfffff.
                   ..HhhfFsf^f.
                   ..Hhhsfsfeef
                   ...hhsffffFf
                   ....hhhhhhhh
                   .....Hhhhhmm
                   .....HHhhhhh
                   ......Hhhhhj
                   .......Hhhj.
                   ........hj..'''),
              R('''......XXx...
                   ....XXXxxz..
                   ...XXXxxxzz.
                   ..WwWwWwWwv.
                   ..HHhhhhhjj.
                   .HHhhhhhhjj.
                   .Hhhjhhjhhj.
                   .Hhhjhhjhjj.
                   ..hhjhhjjj..
                   ...hhjjjj...
                   ....ssss....''')),
        rest={0: {'r': [(28, 30), (31, 33), (31, 31)]}, 1: {'r': [(22, 30), (27, 33), (30, 31)]}}, held={0: [('broom', 'r', 1)], 1: [('broom', 'r', 1)]},
        task=[{}, {'head': (0, 1), 'down': 1}, {'head': (0, 1), 'down': 1}, {'head': (0, 1)}]),
}
