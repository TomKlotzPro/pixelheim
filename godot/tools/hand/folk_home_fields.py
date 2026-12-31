"""Who keeps house by the fields (assets/data/homes_fields.json), as folk_looks.py has everybody else."""
from folk_looks import R
from kit import C

HOMES = {}

# Straight as the hour. Whiskers brushed forward, a front one could write on; the tray is held level even when there is nothing on it.
HOMES['valet'] = dict(
    build='man', rows=(8, 9), skin='pale', H=('stone', 4), A=('jet', 2), C=('jet', 1), X=('jet', 0), sit='talk',
    props={'tray': (R('WWWWWWWWw vwwwwwwvV'), (4, 0)), 'cover': (R('...Y..... ..WWww... .WWwwwv.. .Wwwwvv.. .wwwvvv.. WWWWWWWWw vwwwwwwvV'), (4, 5))},
    head=((0, R('''...HHHhhh....
                   ..HHhhhhhhj..
                   .HHhhHhhhhhj.
                   .Hhffffffhhj.
                   .hffffffffsj.
                   .hf^fff^ffsj.
                   .hfefffefssj.
                   .HffffffpsHj.
                   ..HhfmmfsHj..
                   ...hffffsj...
                   ....sffs.....''')),
          (0, R('''...HHhhh.....
                   ..HHhhhhhh...
                   .HHhhhhhhfF..
                   .HhhhjhhffF..
                   .hhhjjhff^f..
                   .hhjjHsffeff.
                   .hjjHHhffffF.
                   ..jjhHhsfmf..
                   ...jshhsff...
                   .....sfff....''')),
          (0, R('''....HHhhh....
                   ..HHHhhhhj...
                   .HHHhhhhhhj..
                   .HhhhjhhjhjJ.
                   .HhhjhhhjhjJ.
                   .hhjhhjhhjjJ.
                   .hhhjhhjhjj..
                   ..hjhhjhjjj..
                   ...hjsssjj...
                   ....sssss....'''))),
    over={0: (-4, 0, R('..WffW.. ..XWwX.. ...WWv.. ...WWv.. ...Wwv.. ...YY...')), 1: (-3, 0, R('...sf.. ....WX. ....WW. ....Wv. ....Wv.'))},
    rest={0: {'l': [(17, 29), (16, 31), (17, 34)], 'r': [(29, 29), (31, 32), (30, 30)]}, 1: {'r': [(21, 29), (24, 33), (29, 31)]}, 2: {'r': [(29, 29), (31, 32), (30, 30)]}},
    held={0: [('cover', 'r', 1)], 1: [('cover', 'r', 1)], 2: [('tray', 'r', 0)]}, give='l',
    task=[{}, {'head': (0, 1)}, {'head': (0, 1), 'face': 'shut'}, {'head': (0, 1)}])
