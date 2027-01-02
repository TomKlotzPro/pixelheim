"""Who lives in the Frostgate's houses and nowhere else (assets/data/homes_frostgate.json), as folk_looks.py has everybody else."""
from folk_looks import R, alike

HOMES = {}

# A brown cap, a grey beard, a coat the colour of the weather: he came here not to be noticed. The feather was a present.
HOMES['home_frost_hermit'] = dict(
    nightcap=(5, 'glacier'),
    build='bent', skin='tan', H=('ash', 5), A=('slate', 3), C=('umber', 2), X=('hide', 3), drop=5, sit='talk',
    head=(R('''........R....
               ....XXxxR....
               ...XXxxxrz...
               ..XXxxxxrzz..
               ..XxxxxxxzZ..
               ..zXzxzxzxZ..
               ..Hfffffffj..
               ..Hf^fff^fj..
               ..hfefffefj..
               .HHpffFffpjJ.
               .HHHHsffHhjJ.
               .HhHhhhhhhjJ.
               .HHhhhhhhhjJ.
               ..HhhHhhjjJ..
               ...HhhhhjJ...
               ....HhjjJ....'''),
          R('''...R........
               ...RXXxx....
               ..XrXxxxz...
               .XXrxxxxxz..
               .XxxxxxxxzZ.
               .zXzxzxzxzZ.
               ..Hhhhhhfff.
               ..Hhhhjff^f.
               ..hhfFssfeff
               ..Hhhj.sffp.
               ..HhhHHhsff.
               ...hhHHhhhh.
               ...HhhhhhhhH
               ....hHhhhhhj
               .....hhhhhj.
               ......hhjj..'''),
          R('''....R........
               ....RXxx.....
               ...XrXxxxz...
               ..XXrxxxxzz..
               ..XxxxxxxzZ..
               ..zXzxzxzxZ..
               ..HHhhhhhjJ..
               ..HhhHhhjhJ..
               ..HhhjhhjhJ..
               ..hHhhjhhjJ..
               ...hhjhhjJ...
               ....hhjjJ....
               .............
               .............
               .............
               .............''')))

# Linnea's brother: her hair, her nose, the post's blue; the scarf is hers, or was.
HOMES['home_frost_brother'] = alike('ivo', {'g': '.', 'Y': '.', 'n': 'h'}, build='man', skin='fair', H=('thatch', 5), A=('blue', 2), C=('ash', 2), X=('madder', 3),
                                    over={0: (-4, 0, R('.XxffxZ. ..XxxZ.. ...XZ... ...XZ...')), 1: (-3, 0, R('..XxxZ. ...XxZ.'))})
