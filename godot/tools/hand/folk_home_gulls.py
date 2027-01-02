"""Who keeps the school on the Puffin Stacks (isle_gulls.py): Signe, in a yellow oilskin, her pencil where she'll find it."""
from folk_looks import HEM, R

HOMES = {
    # thirty years of wind: grey hair in a knot with a pencil through it, red cheeks, a teacher's small mouth
    'signe': dict(
        build='robe', skin='fair', H=('silver', 3), A=('straw', 3), C=('woad', 1), X=('woad', 2), low=HEM,
        head=(R('''....HHhj.ttY.
                   ....H*hjt....
                   .utthhhj.....
                   ...HHhhhj....
                   ..HH**Hhhhj..
                   .HHhhfffhhhj.
                   .Hhfffffffhj.
                   .Hsf^fff^fsj.
                   .hsfefffefsj.
                   ..ppfffffpp..
                   ...sfffffs...
                   ....sffss....'''),
               R('''.HHh.ttY.....
                   HH*hjt.......
                   Hhhjj........
                   utthHHhhh....
                   ..HH**Hhhhh..
                   .HHHhhhhhhff.
                   .HHhhhhhjfff.
                   .Hhhhhhjff^f.
                   .hhjFfjssfeff
                   ..jjssssffpp.
                   .....ssffff..
                   ......sssff..'''),
               R('''.Ytt.HHhj....
                   ....tH*hj....
                   .....Hhhjttu.
                   ....jHhhj....
                   ..HH**Hhhhj..
                   .HHhhhhhhhhj.
                   .HhhjhhhjhhjJ
                   .hhhjhhjhhjj.
                   ..hhjhhjhjj..
                   ...jhjhhjj...
                   ...jsssssj...
                   ....sssss....''')),
        over={0: (-5, 0, R('.XXxx.xxz. .Xxxx.xxzz ..xxx.xzz. ...xx.xz..')), 1: (-4, 0, R('.XXxxz. .Xxxxz. ..xxz..')), 2: (-5, 0, R('.XXxxxxxz. .XXxxxxzz. ..xxxxzz.. ...xxzz...'))},
        task=[{}, {'r': [(28, 30), (32, 29), (35, 26)]}, {'r': [(28, 30), (33, 28), (36, 24)]}, {'r': [(28, 30), (32, 29), (35, 26)]}]),
}
