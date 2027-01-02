"""Who lives in Blackiron's houses and is met nowhere else (indoors_blackiron.py draws the rooms)."""
from folk_looks import BRACES, FLAME, HANGS, PIT_LAMP, R
from kit import C

HOMES = {}

# The lamp man. Forty years of counting them down and up again: his glasses are on his forehead, and he is looking for them.
OIL_CAN = (R('.......6 ......6. ..6..6.. .6.66... .6677... 667778.. 677778.. 677788.. .7888...'), (2, 0))
HOMES['home_lampman'] = dict(
    build='bent', skin='fair', H=('mist', 5), A=('canvas', 3), C=('timber', 2), X=('soot', 3), bare=.5, sit='mug', bowed=1,
    key={**FLAME, '6': C('gilt', 4), '7': C('gilt', 2), '8': C('gilt', 1), '5': C('mist', 5), '9': (C('flame', 4), C('flame', 4))},
    props={'can': OIL_CAN, 'lamp': PIT_LAMP, 'rag': (R('.Ww. WWwv wWvv .wv.'), (2, 1))},
    drop=1, 
    head=((0, R('''....FFFff....
                   ..FFFFfffff..
                   .FFfffffffss.
                   .uuuuuuuuuuu.
                   HU565UuU565Uj
                   HhU6UuuuU6Uhj
                   HhsWWWfWWWshj
                   .hsf^fff^fsj.
                   .hsfefffefsj.
                   ..ppfffffpp..
                   ..HHHsffHHj..
                   ..HHhhhhhhj..
                   ...hhhhhj....''')),
          (0, R('''....FFFff....
                   ..FFFFFfff...
                   .FFffffffff..
                   .uuuuuuuuuuu.
                   HHhhhUuuU565.
                   HhhhhhffU6U..
                   .HhhhhhffWWW.
                   .Hhhhhhjff^f.
                   .hhhjFfssfeff
                   ..hj.ssfffpp.
                   .....sHHHsff.
                   .....HHhhhhh.
                   ......hhhhj..''')),
          (0, R('''....FFFff....
                   ..FFFFfffff..
                   .FFfffffffss.
                   .uuuuuuuuuuu.
                   HHhUUUUUUUhhj
                   HhHhhhhhhhhhj
                   .HhhHhHhhhhj.
                   .fhhhjhhjhjf.
                   ..shhjhhjjs..
                   ...jjhhjjj...
                   ...ssssssS...
                   ....sssss....
                   .............'''))),
    over={0: (-4, 0, R('..X..x.. ..XXxx.. .XXxxxz. .Xxxxxz. .Xx77xz.')), 1: (-3, 0, R('...X... ...Xxx. ...Xxxz ...Xxxz .zzxxxz')), 2: (-4, 0, R('..X..z.. ...Xx... ..X..z.. ........ .zzxxzz.'))},
    low={0: (-4, 4, R('.Xxxxxz. .Xxxxxz. .Xxxxxzz XXxxxxxz')), 1: (0, 4, R('Xxxz Xxxz Xxxz Xxxxz'))},
    rest=HANGS, held={0: [('can', 'l', 0)], 1: [('can', 'r', 0)], 2: [('can', 'r', 0)]}, give='r',
    task=[{'l': [(18, 30), (18, 34), (22, 34)], 'r': [(28, 30), (31, 33), (28, 30)], 'front': 'r', 'things': [('lamp', 'r', 0)]},
          {'l': [(18, 30), (18, 34), (24, 33)], 'r': [(28, 30), (31, 33), (28, 30)], 'front': 'l', 'things': [('lamp', 'r', 0), ('rag', 'l', 1)]},
          {'l': [(18, 30), (18, 34), (25, 32)], 'r': [(28, 30), (31, 33), (28, 30)], 'front': 'l', 'things': [('lamp', 'r', 0), ('rag', 'l', 1)]},
          {'l': [(18, 30), (18, 34), (22, 34)], 'r': [(28, 30), (32, 32), (29, 26)], 'front': 'r', 'things': [('lamp', 'r', 0)], 'head': (1, 0)}])

# Dagny's father, who stood at the winding engine for thirty years and has never been down himself: big hands, a clean collar.
HOMES['home_winder'] = dict(
    build='stout', skin='tan', H=('mist', 5), A=('slate', 4), C=('umber', 2), X=('hide', 3), bare=.5, sit='talk', over=BRACES, bowed=1,
    head=((0, R('''....XXXxx....
                   ..XXXXxxxxz..
                   .XXXxxxxxxxz.
                   XXXxxxxxxxxzz
                   .zzzzzzzzzzz.
                   HhhfffffffhhJ
                   HhsWWWfWWWshj
                   .hsf^fff^fsj.
                   .hsfefffefsj.
                   ..ppffFffpp..
                   ..HHHHHHHHj..
                   .HHhhsffhhhj.
                   ..hj.sff.hj..''')),
          (0, R('''...XXXXxx....
                   ..XXXXxxxx...
                   .XXXxxxxxxxx.
                   .XXxxxxxxxxxx
                   ..zzzzzzzzzzz
                   .HHhhhhhffff.
                   .HhhhhhhfWWW.
                   .Hhhhhhjff^f.
                   .hhhjFfssfeff
                   ..hj.ssfffpp.
                   ....HHHHHHHh.
                   ....HHhhhsff.
                   .....hhj.sff.''')),
          (0, R('''....XXXxx....
                   ..XXXXxxxxz..
                   .XXXxxxxxxxz.
                   XXXxxxxxxxxzz
                   .XXxxxxxxxxz.
                   .zzzzzzzzzzz.
                   .HHhHhhhhhhj.
                   .HhhhhhhhhhjJ
                   .fhhhjhhjhjf.
                   ..jhhjhhjjj..
                   ...ssssssS...
                   ....sssss....
                   ....sssss....'''))))
