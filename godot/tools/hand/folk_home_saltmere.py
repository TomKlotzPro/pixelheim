"""Who one meets only in Saltmere's own rooms: the keeper of the light, and Hob's mother."""
from folk_looks import R

HOMES = {
    # nine years of evenings alone: a jersey against the cold, and a beard there has been time to plait
    'home_saltmere_keeper': dict(
        build='man', skin='fair', H=('silver', 4), A=('tide', 3), C=('soot', 1), X=('amber', 3), sit='mug',
        props={'mug': (R('wwv.. wvvV. wvv.V wvvV.'), (2, 2))},
        head=(R('''...XXxx....
                   ..XXXxxxz..
                   .XXXxxxxxz.
                   .zxzxzxzxzz
                   .hffffffffj
                   .h^ffff^fsF
                   .hefFffefsS
                   HHhffpffhjj
                   HHHhhhhhhjj
                   .HHhjmmjhj.
                   .HHHhhhhjj.'''),
              R('''...XXxx.....
                   ..XXXxxxz...
                   .XXXxxxxxz..
                   .zxzxzxzxz..
                   .hhhhfffff..
                   .hhFfsff^ff.
                   .hhsfsffefff
                   .hhhhsfffff.
                   .jHHhhHhhhh.
                   ..HHHhhjmhh.
                   ...HHhhhhjj.'''),
              R('''...XXxx....
                   ..XXXxxxz..
                   .XXXxxxxxz.
                   .zxzxzxzxzz
                   .hhjhhjhhj.
                   FhhhjhhjhjF
                   .hjhhjhhjj.
                   ..hjhhjjj..
                   ...ssssS...
                   ...sssS....''')),
        over={0: (-4, 0, R('.HHhhhj. .aHhhj.b ...Hj... ..Hhhj.. ...Hj... ..Hhhj.. ...zz... ...Hj...')), 1: (-3, 0, R('...HHhhj ....Hhhj .....Hj. ....Hhj. .....Hj. ....Hhj. .....zz. .....Hj.'))},
        rest={0: {'r': [(29, 29), (31, 32), (29, 33)]}, 1: {'r': [(21, 29), (24, 32), (28, 32)]}}, held={0: [('mug', 'r', 1)], 1: [('mug', 'r', 1)]},
        task=[{}, {'r': [(29, 29), (32, 31), (29, 28)]}, {'r': [(29, 29), (32, 30), (28, 26)]}, {'r': [(29, 29), (32, 31), (29, 28)]}]),
}
