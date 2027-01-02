"""Who keeps the office of the Isle of Lost Letters (isle_letters.py): Constance, past ninety."""
from folk_looks import HEM, R

HOMES = {
    # a postmistress's cap older than most of the post, a red shawl, and a letter held to the ear of a woman who weighs them
    'constance': dict(
        build='bent_robe', drop=1, skin='pale', H=('plaster', 5), A=('tide', 3), C=('tide', 3), X=('madder', 3), sit='letter', low=HEM,
        props={'letter': (R('abbbbba bcbbbcb bbcrcbb bcccccb'.replace('a', 'W').replace('b', 'w').replace('c', 'v').replace('r', 'r')), (0, 3))},
        head=(R('''....lllii....
                   ..lllYYiii...
                   .llllYYiiiiI.
                   .IIIIIIIIIII.
                   IIIIIIIIIIIII
                   .HHhfffffhhj.
                   HHsf^fff^fshh
                   Hhsfefffefshj
                   .hjpfffffpjj.
                   ...sfffffs...
                   ....sffss....'''),
               R('''....lllii....
                   ..lllliYYi...
                   .lllliiYYiI..
                   .IIIIIIIIII..
                   .HHhhIIIIIIII
                   HH*Hhhhhjfff.
                   HHhhHhhjff^f.
                   HhhHhhjssfeff
                   .hhhhj.sfffp.
                   ..hhj.ssfff..
                   ......sssff..'''),
               R('''....lllii....
                   ..llliiiii...
                   .llliiiiiiiI.
                   .IIIIIIIIIII.
                   .IHHHHhhhhhI.
                   HHH*HHHhhhhhj
                   HHhhHhhHhhhjj
                   HhhHhhhhHhhjj
                   .hhhhjhhhjjj.
                   ..hhjhhhjjj..
                   ....sssss....''')),
        over={0: (-6, 0, R('..XXxxxxxz.. .XxxxxxxxxzZ XxxzxxxxzxzZ .xz.xxxx.zZ. .....xz..... .....zZ.....')), 1: (-5, 0, R('..XXxxxz.. .XXxxxxzZ. XXxxxxxzZ. .xxxxxzZ.. ...xzz....')), 2: (-6, 0, R('..XXxxxxxz.. .XXxxxxxxzZ. XXxxxxxxxzzZ .xxxxxxxxzZ. ..xxxxxxzZ.. ...xxxxzZ... ....xxzZ.... .....zZ.....'))},
        held={0: [('letter', 'r', 1)], 1: [('letter', 'r', 1)]}, rest={0: {'r': [(28, 30), (31, 33), (29, 31)]}, 1: {'r': [(22, 30), (25, 33), (29, 31)]}},
        task=[{}, {'r': [(28, 30), (32, 31), (32, 28)]}, {'r': [(28, 30), (32, 29), (32, 25)]}, {'r': [(28, 30), (32, 29), (32, 25)]}]),
}
