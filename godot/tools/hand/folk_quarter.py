"""Who lives across the river, in the new quarter (EAST of the bridge), as folk_looks.py has everybody else."""
from folk_looks import R
from kit import C

QUARTER = {}


def plumb(n):
    """A string and the bob at its end: the one thing in the village that has never leaned."""
    return ['.v.'] * n + R('.O. OyO oyO .O.')


# Up since three. She is asleep, standing, on the peel; what she says then is sums.
PEEL = R('TTTTTTTTu TTTTTTTTu TWWtTTTtu TWWtTTTtu TTWtTTTtu TTTtTWTtu TTTtTWTtu TTTtTTTtu .TTtTTtu. ..tttuu..') + ['...tu....'] * 24
QUARTER['perrine'] = dict(
    nightcap=(4, 'blue'),
    build='woman', skin='fair', H=('timber', 3), A=('slate', 3), C=('slate', 3), sleeve='Wwv', line='V', bare=.55, props={'peel': (PEEL, (3, 18))},
    head=((0, R('''....WWWWww....
                   ..WWWWWWWwwv..
                   .WWWwWWWWwwwv.
                   .WWwWWWwWwwvv.
                   ..vWWwwwwwvv..
                   ..HhfffffhhJ..
                   ..hfffffffhj..
                   ..sf^fff^fsj..
                   ..sfefffefs...
                   ..pWWffffpj...
                   ...Wsfffs.....''')),
          (0, R('''..WWWWww.....
                   .WWWWWWwwv...
                   WWwWWWwwwvv..
                   WWWWwwWwwwv..
                   .vwwwwwwwv...
                   .HhhhhhhffF..
                   .Hhhjhhjjfff.
                   .hhjhhjjff^f.
                   .hhjFfjssfeff
                   ..jj..sWWffp.
                   .......ssff..''')),
          (0, R('''....WWWWww...
                   ..WWWWWWwwv..
                   .WWWwWWWwwwv.
                   .WWwWWwWwwvv.
                   ..vwwwwwwvv..
                   ..HhhhhhhhJ..
                   ..HhhjhhjhJ..
                   ..hhjhhjhhJ..
                   ...hjhhjjJ...
                   ....jsssJ....
                   ....sssss....'''))),
    over={0: (-4, 0, R('.WWffWw. ..WWWw.. .WWWWwv. .WWWWwv.')), 1: (-3, 0, R('...Wf.. ...WWw. ...WWww ...WWww')), 2: (-4, 0, R('..W..w.. ...Ww... ..W..w.. .wwWWwv.'))},
    low={0: (-4, 4, R('.WWWWwv. .WWWWwv. .WWWWWwv WWWWWWwv wwwwwwvv')), 1: (0, 4, R('WWww WWwv WWwv WWWwv wwwvv'))},
    rest={0: {'l': [(18, 29), (20, 32), (28, 31)], 'r': [(28, 29), (32, 32), (32, 28)]}, 1: {'l': [(23, 29), (27, 32), (31, 32)], 'r': [(21, 29), (26, 31), (31, 28)]}, 2: {'l': [(18, 29), (15, 31), (15, 28)]}},
    held={0: [('peel', 'r', 0)], 1: [('peel', 'r', 0)], 2: [('peel', 'l', 0)]}, give='l',
    task=[{}, {'head': (0, 1)}, {'head': (0, 1)}, {'head': (0, 1), 'down': 1}])

# He has been the hero since Tuesday. The hair is wrong, the sword is wrong, and the bag is right to the buckle.
QUARTER['auberon'] = dict(
    build='man', rows=(8, 9), skin='fair', H=('gilt', 3), A=('wine', 3), C=('soot', 2), X=('timber', 4), sleeve='AaB', key={'^': C('soot', 1)},
    drop=1,
    head=((0, R('''....HHhhh....
                   ..HH**hhhhj..
                   .HH*HHhhhhhj.
                   HHHhhhjhhhhj.
                   HHhhjhfffffhj
                   Hhhfffffff3hj
                   Hhsf^fff^f32j
                   hhsfefffef3jj
                   Hhj.pfFfp.jhj
                   hhj.44444.jhj
                   .hj..s4s...j.
                   .....444.....''')),
          (0, R('''...HHHhh.....
                   ..HH**hhhhj..
                   .HH*HHhhhhhj.
                   .HHHhjhhhhhF.
                   HHhhhjhhffff.
                   HhhhjhhjFfff.
                   hhjhhjj3ff^f.
                   hhhjhJ3ssfeff
                   hhjhhj.sfffp.
                   .hhjhj..4444.
                   ..hhj...444..
                   ..jj.....4...''')),
          (0, R('''....HHhhh....
                   ..HH**hhhhj..
                   .HH*HHhhhhhj.
                   .HHHhhhjhhhj.
                   HHhhjhhhjhhhj
                   HhhhjhhhjhhjJ
                   HhhjhhjhhhjhJ
                   hhhjhhjhhjhhj
                   Hhjhhjhhhjhjj
                   hhjhhjhhjhhjJ
                   .hjhhjhhjhhj.
                   ..hj.hjj.hj..'''))),
    over={0: (-5, 0, R('.WwWWwWWv. ..wWwWwv.. .Tt....... ..uTt..... ....uTt... ......uTt.')), 1: (-3, 0, R('.WwWw.. ..wWv.. ....tT. ...tTu. ..tTu.. ')), 2: (-5, 0, R('.WwWWwWWv. .......tT. .....tTu. ...tTu... .tTu......'))},
    low={0: (3, 5, R('.xXxz XXxxz XxYxz xxOzZ xzzzZ')), 1: (-2, 5, R('XXxxz XxYxz xxOzZ xzzzZ')), 2: (-8, 5, R('XXxxz Xxxxz xxxzZ xzzzZ'))},
    faces={'grand': [(5, 9, R('mmm'))]},
    task=[{'r': [(29, 29), (33, 30), (37, 26)], 'front': 'r', 'face': 'grand'}, {'r': [(29, 29), (33, 29), (37, 24)], 'front': 'r', 'face': 'grand', 'head': (0, -1)}, {'r': [(29, 29), (33, 29), (37, 24)], 'front': 'r', 'face': 'shut'},
          {'l': [(17, 29), (15, 32), (21, 31)], 'front': 'l'}])

# Half the village is hers. She holds the string up and looks at you as if it were you.
QUARTER['gudrun'] = dict(
    build='stout', skin='tan', H=('ash', 4), A=('madder', 3), C=('slate', 1), X=('straw', 2), sleeve='Aab', bare=.6, drop=3,
    props={'plumb': (plumb(12), (1, 0)), 'plumb_l': (['..v'] * 3 + ['.v.'] * 5 + ['v..'] * 4 + R('O.. yO. yO. O..'), (2, 0)), 'plumb_s': (plumb(9), (1, 0))},
    head=((0, R('''....HHHhh....
                   ..HH**hhhhj..
                   .HH*HHhhhhhj.
                   .HHHhhhhhhhjJ
                   .HhhffffffhjJ
                   .Fhfffffffhj.
                   .Fsf^fff^fsF.
                   .ssfefffefss.
                   ..ppffFffpp..
                   ...sfffffshj.
                   ....sffsshHj.
                   .........hHj.
                   .........Hhj.
                   .........xxz.''')),
          (0, R('''....HHHhh....
                   ...HH**hhhh..
                   ..HH*HHhhhhj.
                   .HHHhhhhhhhj.
                   .HHhhhhhhfff.
                   .Hhhjhhhjfff.
                   .hhjhhjsff^f.
                   .jhjFfjssfeff
                   ..jj.ssfffpp.
                   .....sssfff..
                   ......sssff..
                   .............
                   .............
                   .............''')),
          (0, R('''....HHHhh....
                   ..HH**hhhhj..
                   .HH*HHhhhhhj.
                   .HHHhhhhhhhjJ
                   .HhhhjhhhjhjJ
                   .HhhjhhjhhhjJ
                   .Fhhjhhjhhjf.
                   .shhjhhjhjjs.
                   ..jhhhjhhjj..
                   ...shHhjsss..
                   ....sHhjss...
                   .....Hhj.....
                   .....hHj.....
                   .....xxz.....'''))),
    over={0: (-5, 0, R('..tu..tu.. ..Tu..tU.. ..TTTTtu.. ..TtYYtU.. ..TTtttU..')), 1: (-3, 0, R('...tu.. ...tu.. ..TTtu. ..TttU. ..TttU.')), 2: (-5, 0, R('..tu..tu.. ...tutu... ....tu.... ...tutu... ..tu..tu..'))},
    low={0: (-5, 5, R('.TTttttuU. .TtttttuU. .TttuttuU.'))},
    rest={0: {'l': [(16, 30), (13, 33), (17, 35)], 'r': [(30, 30), (35, 29), (36, 24)]}, 1: {'r': [(21, 29), (27, 29), (33, 25)]}, 2: {'l': [(16, 30), (11, 29), (10, 24)], 'r': [(30, 30), (33, 33), (29, 35)]}},
    held={0: [('plumb', 'r', 0)], 1: [('plumb_s', 'r', 0)], 2: [('plumb', 'l', 0)]}, give='l',
    faces={'squint': [(7, 6, R('fff fee'))]},
    task=[{}, {'face': 'squint', 'head': (1, 0)}, {'face': 'squint', 'head': (1, 0), 'things': [('plumb_l', 'r', 0)]}, {'face': 'squint'}])

# He has heard everything everybody has ever sung, and folds towels so as not to say so.
TOWELS = R('.WWWWWWWw. WwwwwwwwwV .LLLLLLLl. WWWWWWWWwV wwwwwwwwwV .LLLLLLLl. WwwwwwwwvV')
QUARTER['osmund'] = dict(
    build='stout_robe', skin='brown', H=('plaster', 5), A=('water', 3), C=('water', 2), X=('plaster', 5), sleeve='Aab', bare=.5, props={'towels': (TOWELS, (5, -3)), 'towels_s': (R('.WWWWw. Wwwwwv .LLLl. WWWWwv wwwwwv .LLLl. Wwwwvv'), (2, 5))},
    drop=1,
    head=((0, R('''....FFFff....
                   ..FFFFfffff..
                   .FFFffffffff.
                   .FffffffffsS.
                   .FfHHHfHHHfs.
                   .Fsf^fff^fsF.
                   .ssfefffefss.
                   .HhpffFffphj.
                   .HHHHHHHHHhj.
                   .HHHhsffhHhj.
                   ..HHHHhHHhj..
                   ...HHhHhhj...
                   ....hhhj.....''')),
          (0, R('''....FFFff....
                   ..FFFFFfff...
                   .FFFffffffff.
                   .Ffffffffffff
                   .ffffffffHHH.
                   .fffsfffff^f.
                   .sffFfsssfeff
                   .hhss.HHsfffp
                   ..hHHHHHHHHh.
                   ..HHHHHHHHsff
                   ...HHHHHhHHh.
                   ....HHHhHhh..
                   .....hhhhj...''')),
          (0, R('''....FFFff....
                   ..FFFFfffff..
                   .FFFfffffffs.
                   .FfffffffffsS
                   .ffffffffffss
                   .Fffffffffssf
                   .ssssssssssS.
                   .HHhhhhhhhhj.
                   .hHhhhhhhhjj.
                   ..hssssssssj.
                   ...sssssss...
                   ....sssss....
                   .............'''))),
    over={0: (-5, 0, R('.XXxffxxX. .XXx..xXX. .XX....XX. .Xx....Xx. .LL....LL.')), 1: (-3, 0, R('.XXxf.. .XXxx.. ..Xx... ..Xx... ..LL...')), 2: (-5, 0, R('.XXXxxxxX. .xXXXXXXx. ...xxxx...'))},
    rest={0: {'l': [(16, 30), (15, 33), (19, 34)], 'r': [(30, 30), (31, 33), (27, 34)]}, 1: {'r': [(21, 29), (24, 32), (29, 33)]}},
    held={0: [('towels', 'c', 0)], 1: [('towels_s', 'r', 0)]}, give='l',
    task=[{}, {'head': (1, 0), 'face': 'shut'}, {'head': (0, 0), 'face': 'shut'}, {'head': (-1, 0), 'face': 'shut'}])

# One coin short since the first day: there is a gap on her frame, and she knows which.
FRAME = R('TttttttttttU tRrRrRr.RrRU tvvvvvvvvvvU tLlLlLlLlLlU tvvvvvvvvvvU tYyYyYyYyYyU TttttttttttU')
QUARTER['prudence'] = dict(
    build='woman', skin='pale', H=('jet', 3), A=('chestnut', 2), C=('chestnut', 2), X=('soot', 1), sleeve='XxZ', line='Z',
    props={'frame': (FRAME, (6, -3)), 'frame_s': (R('tttttU tRr.rU tvvvvU tLlLlU tvvvvU tYyYyU tttttU'), (2, 3))},
    head=((0, R('''.....HHhj....
                   .....H*hjJ...
                   ....HHhhjj...
                   ..HH**Hhhhj..
                   .HH*HHjhhhhj.
                   .HHhhffjhhhj.
                   .Hhfffffffhj.
                   .hsf^fff^fsj.
                   .hsfefffefsj.
                   ..hpfffffpj..
                   ....sfffs....''')),
          (0, R('''.HHh.........
                   HH*hj........
                   Hhhj.HHhh....
                   .hjHH**hhhh..
                   ..HH*HHhhhff.
                   .HHhhhhhjfff.
                   .Hhhjhhjff^f.
                   .hhjFfjssfeff
                   ..jj.ssffffp.
                   .......ssff..''')),
          (0, R('''.....HHhj....
                   .....H*hjJ...
                   ....HHhhjj...
                   ..HH*jjjhhj..
                   .HHHhhhhhhhj.
                   .HHhhjhhhhhjJ
                   .HhhjhhhjhjJ.
                   .hhjhhjhhhjj.
                   ..jhjhhjhjj..
                   ...jjsssjj...
                   ....sssss....'''))),
    over={0: (-4, 0, R('.WWffWw. ..WWWw.. ...ww...')), 1: (-3, 0, R('...Wf.. ...WWw.')), 2: (-4, 0, R('.WWWWWw.'))},
    rest={0: {'l': [(18, 29), (15, 32), (18, 34)], 'r': [(28, 29), (32, 32), (29, 34)]}, 1: {'r': [(21, 29), (25, 33), (29, 33)]}},
    held={0: [('frame', 'c', 0)], 1: [('frame_s', 'r', 0)]}, give='l',
    task=[{}, {'r': [(28, 29), (32, 32), (28, 31)], 'front': 'r', 'head': (0, 1)}, {'r': [(28, 29), (32, 32), (26, 31)], 'front': 'r', 'head': (0, 1), 'face': 'shut'}, {'head': (0, 1)}])

# Out for the hero's takings (Takings): the ledger left at home, a satchel at her hip, flat as she sets out and round as she
# comes back (its first five rows are her collar and the strap), and a purse in the hand she holds out.
STRAP = {0: R('..WWffWw....... .ttWWWw........ ..ttww......... ...ttu......... ....ttu........'),
         1: R('....tuWf..... ....tuWWw.... ....tu....... ...tu........ ...tu........'),
         2: R('.......WWWWWw.. ...........ut.. ..........ut... .........ut.... ........ut.....')}
FLAT = {0: R('.....ttukkkk... ......tkTtttk.. ......kTtttuk.. ......kttyuUk.. ......kuttuUk.. .......kkkkk...'),
        1: R('..kkkkk...... .kTtttuk..... .kttyuUk..... .kuttuUk..... ..kkkkk......'),
        2: R('...kkkkut...... ..kTttku....... ..kTttuk....... ..ktttuk....... ..kuttUk....... ...kkkk........')}
ROUND = {0: R('.....ttukkkkk.. ......tkTTTTtk. ......kTtttttuk ......ktttyttuk ......ktttyyuUk ......kuttttuUk .......kuuuUUk. ........kkkkk..'),
         1: R('.kkkkkkk..... kTTttttuk.... kTtttttuk.... kttyytuUk.... kutttuuUk.... .kuuuUUk..... ..kkkkk......'),
         2: R('..kkkkkut...... .kTTtttku...... kTtttttuk...... kttttttuk...... kutttuuUk...... kuuttuuUk...... .kuuuUUk....... ..kkkkk........')}


def satchelled(bag):
    """Her own drawing with the satchel on it, and nothing in her hands."""
    own = {k: v for k, v in QUARTER['prudence'].items() if k not in ('rest', 'held', 'task')}
    return {**own, 'over': {f: (x, 0, STRAP[f] + bag[f]) for f, x in ((0, -5), (1, -6), (2, -10))}, 'gives': 'purse',
            'props': {'purse': (R('..y.y.. ...t... ..tTt.. .tTttu. tTtttuu tttyuuU .uuuUU.'), (3, 1))}}


QUARTER['prudence_out'], QUARTER['prudence_laden'] = satchelled(FLAT), satchelled(ROUND)

# A coat's skirts, and a scarf over its collar: somebody has knitted it in the colour of a lamp.
COAT = {0: (-4, 4, R('.AAabbb. .AaYabb. AAaaabbb AaaYabbB')), 1: (0, 4, R('AAab AaaB AaabB AaabB')), 2: (-4, 4, R('.AAaabb. .AaaabB. AAaaabbB AaaaabbB'))}
SCARF = {0: (-4, 0, R('.yYYYYy. ..yoYo.. ....yY.. ....oy..')), 1: (-4, 0, R('.yYYyo.. ..yY....')), 2: (-4, 0, R('.yYYYYy. '))}
# A child's size, and Old Tomas's pole, which he says used to be shorter.
POLE = R('.y. yY. yYy .o. 454 .3.') + ['.t.'] * 26
QUARTER['tilly'] = dict(
    nightcap=(3, 'leaf'), sit='talk',
    build='child', skin='fair', H=('hair', 2), A=('moss', 3), C=('umber', 2), X=('wine', 3), drop=1, props={'pole': (POLE, (1, 21))},
    head=((0, R('''....XXXxxz....
                   ..XXXxxxxxzz..
                   .XXxxxxxxxxzz.
                   .zzzzzzzzzzzz.
                   ..HhfffffhhJ..
                   ..hfffffffhj..
                   ..sf^fff^fsj..
                   .Hsfefffefshj.
                   .Hhppfffpphhj.
                   .hj.sfffs.jhj.
                   .Yo........Yo.
                   .hj........hj.''')),
          (0, R('''....XXXxx.....
                   ..XXXxxxxz....
                   .XXxxxxxxxzz..
                   .zzzzzzzzzzz..
                   ..HHhhhhhff...
                   ..Hhhhhhjfff..
                   ..hhhjhjff^f..
                   ..hHhjjssfeff.
                   ...Hhj.sffpp..
                   ...hhj..sff...
                   ...Yo.........
                   ...hj.........''')),
          (0, R('''....XXXxxz....
                   ..XXXxxxxxzz..
                   .XXxxxxxxxxzz.
                   .zzzzzzzzzzzz.
                   ..HHhhhhhhjJ..
                   ..HhhhjhhhhJ..
                   ..HhhjhhhjhJ..
                   .hhhjhhjhhhjj.
                   .Hj.jhhjjj.Hj.
                   .hj..ssss..hj.
                   .Yo........Yo.
                   .hj........hj.'''))),
    over={0: (-4, 0, R('.oYYYYo. ...oYo.. ....oY..')), 1: (-4, 0, R('.oYYYo.. ')), 2: (-4, 0, R('.oYYYYo. '))},
    rest={0: {'r': [(27, 32), (31, 33), (31, 30)]}, 1: {'r': [(21, 32), (26, 34), (30, 31)]}, 2: {'l': [(18, 32), (15, 33), (15, 30)]}},
    held={0: [('pole', 'r', 0)], 1: [('pole', 'r', 0)], 2: [('pole', 'l', 0)]}, give='l',
    task=[{}, {'head': (0, -1)}, {'head': (0, -1), 'l': [(18, 32), (16, 30), (19, 26)], 'front': 'l'}, {}])
# Once « Ten Past Nine » is told: a foot off the pole (somebody did it while she slept), and for the cold a coat that fits.
SHORT = (POLE[:-9], (1, 15))
QUARTER['tilly_short'] = {**QUARTER['tilly'], 'props': {'pole': SHORT}}
QUARTER['tilly_coat'] = {**QUARTER['tilly_short'], 'A': ('woad', 3), 'C': ('woad', 2), 'low': COAT, 'over': {f: (x, y, rows) for f, (x, y, rows) in SCARF.items()}}
