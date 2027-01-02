"""Vesna of the glass island (features/isle_smoke): no eyebrows left, and goggles for what remains."""
from folk_looks import APRON, R
from kit import C

HOMES = {
    'vesna': dict(
        build='woman', skin='tan', H=('ash', 4), A=('wine', 2), C=('boot', 2), X=('copper', 3), sleeve='Aab', bare=.5, over=APRON,
        props={'pipe': (R('.i .I .I .I .i .i .i .i .i .i gG GG g.'), (1, 7))},
        key={'i': C('silver', 2), 'I': C('silver', 3), 'g': C('soul', 2), 'G': C('soul', 3), 'L': C('soul', 2), 'l': C('soul', 1)},
        head=(R('''.....HHhj....
                   ....HH*hj....
                   ....Hhhjj....
                   ...HHhhhhj...
                   ..HH*Hhhhhj..
                   .XXXXXxXXXxz.
                   .xLLlxXxLLlz.
                   .Hhfffffffhj.
                   .Hsf^fff^fsj.
                   .hsfefffefsj.
                   ..ppfffffpp..
                   ...sfffffs...
                   ....sffss....'''),
               R('''.HHhj........
                   HH*hj........
                   Hhhjj........
                   .jhHHhhhh....
                   ..HH*Hhhhhh..
                   .xxxxxxxXXXX.
                   .HHHhhhhxLLl.
                   .Hhhhhhhffff.
                   .Hhhhhhjff^f.
                   .hhjFfjssfeff
                   ..jjssssffpp.
                   .....ssffff..
                   ......sssff..'''),
               R('''.....HHh.....
                   ....HH*hj....
                   ....Hhhjj....
                   ....jHhhj....
                   ..HH*Hhhhhj..
                   .xxxxxxxxxxz.
                   .HHhhhhhhhhj.
                   .HhhhjhhhhhjJ
                   .HhhjhhhjhhjJ
                   .hhhjhhjhhjj.
                   ..jhjhhjjjj..
                   ...jsssssj...
                   ....sssss....''')),
        rest={0: {'r': [(28, 29), (31, 32), (31, 29)]}, 1: {'r': [(21, 29), (25, 32), (29, 30)]}}, held={0: [('pipe', 'r', 1)], 1: [('pipe', 'r', 1)]},
        task=[{}, {'head': (0, 1)}, {'head': (0, 1), 'down': 1}, {}]),
}
