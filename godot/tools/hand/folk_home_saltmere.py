"""Who one meets only in Saltmere's own rooms: the keeper of the light, and Hob's mother."""
from folk_looks import APRON, HEM, R

HOMES = {
    # nine years of evenings alone: a jersey against the cold, and a beard there has been time to plait
    'home_saltmere_keeper': dict(
        build='man', skin='fair', H=('silver', 4), A=('tide', 3), C=('soot', 1), X=('amber', 3), sit='mug', nightcap=(3, 'blue'),
        props={'mug': (R('wwv.. wvvV. wvv.V wvvV.'), (2, 2))},
        drop=3, 
        head=(R('''....XXxx.....
                   ...XXXxxxz...
                   ..XXXxxxxxz..
                   ..zxzxzxzxzz.
                   .Hhfffffffhj.
                   .hsf^fff^fsj.
                   .hsfefffefsj.
                   .HhpffFffphj.
                   .HHHhsffhhhj.
                   .H*HhhhhhhjJ.
                   ..HHhhjhhhj..
                   ...HhjHhhj...
                   ....hj.hj....'''),
              R('''....XXxx.....
                   ...XXXxxxz...
                   ..XXXxxxxxz..
                   ..zxzxzxzxz..
                   .HHhhhhhhfff.
                   .Hhhhhhjff^f.
                   .hhhfFjssfeff
                   .jhhhjssfffp.
                   ..HHHhhhhsff.
                   ...H*Hhhhhhh.
                   ....HHhhjhhj.
                   .....HhjHhj..
                   ......hj.....'''),
              R('''....XXxx.....
                   ...XXXxxxz...
                   ..XXXxxxxxz..
                   ..zxzxzxzxzz.
                   .HHhhhhhhhhj.
                   .HhhjhhhjhhjJ
                   .Fhhjhhjhhjf.
                   .shhjhhjhjjs.
                   ..hjhhjhjjj..
                   ....sssss....
                   .............
                   .............
                   .............''')),
        over={0: (-4, 0, R('.HHhhhj. .aHhhj.b ...Hj... ..Hhhj.. ...Hj... ..Hhhj.. ...zz... ...Hj...')), 1: (-3, 0, R('...HHhhj ....Hhhj .....Hj. ....Hhj. .....Hj. ....Hhj. .....zz. .....Hj.'))},
        rest={0: {'r': [(29, 29), (31, 32), (29, 33)]}, 1: {'r': [(21, 29), (24, 32), (28, 32)]}}, held={0: [('mug', 'r', 1)], 1: [('mug', 'r', 1)]},
        task=[{}, {'r': [(29, 29), (32, 31), (29, 28)]}, {'r': [(29, 29), (32, 30), (28, 26)]}, {'r': [(29, 29), (32, 31), (29, 28)]}]),
    # Hob's: she fed eleven out of one pot, and the ladle has had other uses
    'home_saltmere_mother': dict(
        build='stout_robe', skin='tan', H=('silver', 3), A=('woad', 1), C=('woad', 1), X=('madder', 3), bare=.6, low=HEM, sit='talk',
        props={'ladle': (R('.443. 44332 .332. ..3.. ..3.. ..4.. ..3.. ..3.. ..3..'), (2, 7))},
        head=(R('''....XXXxx....
                   ..XXXXxxxxz..
                   .XXXxxxxxxxz.
                   .XXxhhhhhxxZ.
                   .Xxhfffffhxz.
                   .xhfffffffhz.
                   .xsf^fff^fsz.
                   .xsfefffefsz.
                   .zspffFffpsz.
                   .zssfffffssz.
                   ..zzsffsszz..
                   ...zXxzz.....'''),
              R('''....XXXxx....
                   ..XXXXxxxxz..
                   .XXXxxxxxxxz.
                   .XXxxxxxhhhh.
                   .Xxxxxxhhfff.
                   .Xxxxxxhjfff.
                   .xxxxxxjff^f.
                   .xxxxzfssfeff
                   .zxxxzssfffp.
                   .Zzxxzssffff.
                   xz..zzzssff..
                   .z...........'''),
              R('''....XXXxx....
                   ..XXXXxxxxz..
                   .XXXxxxxxxxz.
                   .XXxxxxxxxxz.
                   .Xxxxxxxxxzz.
                   .XxxxxxxxxzzZ
                   .xxxxxxxxxzz.
                   .xxxxxxxxzzz.
                   ..xxzzxzzzz..
                   ....xXXzz....
                   .....xx......
                   ....x..z.....''')),
        over=APRON, rest={0: {'r': [(30, 30), (34, 32), (35, 28)]}, 1: {'r': [(22, 30), (27, 33), (31, 30)]}}, held={0: [('ladle', 'r', 0)], 1: [('ladle', 'r', 0)]},
        task=[{}, {'r': [(30, 30), (35, 31), (35, 26)]}, {'r': [(30, 30), (35, 30), (34, 24)]}, {'r': [(30, 30), (35, 31), (35, 26)]}]),
}
