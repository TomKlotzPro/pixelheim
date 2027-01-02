"""Who lives on the isle that won't hold still: Anselm, who has drawn one sea eleven hundred times. What hair the wind left him, ink where he
rubs his nose, a pencil behind one ear that he is forever looking for."""
from folk_looks import HEM, R

HOMES = {
    'anselm': dict(
        build='robe', drop=1, skin='fair', H=('silver', 4), A=('woad', 1), C=('woad', 1), X=('amber', 3), low=HEM,
        props={'map': (R('wwwwwwW wjwwjwW wwjjwwW wjwwwwW wwwwwwW'), (3, 2))},
        head=(R('''....FFFff....
                   ..FFFFfffff..
                   .FFFffffffff.
                   .Fffffffffff.
                   HHsfffffffsXx
                   Hhsf^fff^fsxj
                   .hsfefffefsj.
                   .HhpffFffphj.
                   ..HhhsffhhJ..
                   ..hH*hhhhjj..
                   ...HhhhhhJ...
                   ....hhhjj....'''),
               R('''....FFFff....
                   ..FFFFFfff...
                   .FFFffffffff.
                   .FFfffffffff.
                   HHHhhhffffff.
                   HhhXXXXxff^f.
                   hhhhFfjssfeff
                   .hhhjssfffFfp
                   ..jhhhhhhhhh.
                   ...hH*hhhsff.
                   ....HhhhhhhJ.
                   .....hhhhjj..'''),
               R('''....FFFff....
                   ..FFFFfffff..
                   .FFFffffffff.
                   .Fffffffffff.
                   HHhfffffffhhj
                   HHhhhfffhhhhj
                   XhHhhhHhhhhj.
                   .hhHhhjhhhhj.
                   ..hhjhhjhjj..
                   ...sssssssS..
                   ....sssss....
                   .............''')),
        rest={0: {'r': [(29, 29), (31, 32), (29, 33)]}, 1: {'r': [(21, 29), (24, 32), (28, 32)]}}, held={0: [('map', 'r', 1)], 1: [('map', 'r', 1)]},
        task=[{}, {'r': [(29, 29), (32, 31), (29, 30)]}, {'r': [(29, 29), (32, 31), (29, 31)]}, {'r': [(29, 29), (32, 31), (29, 30)]}]),
}
