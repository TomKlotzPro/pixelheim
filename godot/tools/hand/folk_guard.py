"""The crown's own guard (town.json's `guard`), as folk_looks.py has everybody else: one cloth, red with the village's letter on it, and
under each kettle hat somebody it was not made for."""
from folk_looks import R, WHO
from kit import DYES

HAT = ['...54443...', '..5544332..', '..5443322..', '.544433221.', '55443332211']
LETTERED = {0: (-3, 1, R('WWWWWW WvWWvw WWrrWw wwwwwv')), 2: (-3, 2, R('.AaaB. AaaabB'))}


def spear(up=21, down=8):
    """Taller than whoever holds it, a pennon under its point."""
    return (R('..5.. .454. .343. ..3.. ..uRR ..uRr ..uR.') + ['..u..'] * (up + down - 6), (2, up))


def guard(front, side, back, **who):
    """Somebody in the crown's cloth: the rows of face under the hat, in the three facings."""
    return dict(dict(build='man', skin='fair', A=('red', 3), C=('soot', 3), sleeve='543', line='1', over=LETTERED,
                     props={'spear': spear()}, head=(HAT + R(front), HAT + R(side), HAT + R(back))), **who)


def held_in(hand):
    """The spear upright in that hand, seen from the front; from behind it is on the other side."""
    x = {'r': (29, 32, 34), 'l': (17, 14, 12)}
    other = 'l' if hand == 'r' else 'r'
    return dict(rest={0: {hand: [(x[hand][0], 29), (x[hand][1], 32), (x[hand][2], 30)]}, 1: {'r': [(21, 29), (26, 32), (29, 30)]}, 2: {other: [(x[other][0], 29), (x[other][1], 32), (x[other][2], 30)]}},
                held={0: [('spear', hand, 0)], 1: [('spear', 'r', 0)], 2: [('spear', other, 0)]}, give=other)


LEVEL = (R('............................44... uuuuuuuuuuuuuuuuuuuuuuuRRu35554 ........................Rr.33...'), (13, 1))


def levelled(by):
    """The spear brought down to the right and put `by` pixels further, both hands on it."""
    return {'l': [(17, 29), (17 + by // 2, 33), (19 + by, 31)], 'r': [(29, 29), (31 + by // 2, 32), (27 + by, 31)], 'things': [('level', 'l', 0)], 'front': 'l', 'head': (by // 4, 0), 'face': 'shut' if by > 4 else None}


GUARD = {}
# `blow`: at a camp of the realm's, drawn back and landing (Soldier). The captain is Fenwick, dry-eyed; he carries the hat, and wears it when it rains.
CAPTAIN = dict(WHO['fenwick'])
GUARD['captain'] = dict(
    build='man', skin='pale', H=CAPTAIN['H'], A=('red', 3), C=('soot', 3), X=('red', 2), sleeve='543', line='1',
    head=tuple([r.replace('L', 'f') for r in rows] for rows in CAPTAIN['head']),
    props={'hat': (['..5443..', '.544332.', '.443322.', '54433221', '33322211'], (3, 2))},
    over={0: (-4, 0, R('XxYyyYxz .WWWWWW. .WvWWvw. .WWrrWw. .wwwwwv.')), 1: (-3, 0, R('XxxYy.. xx.....')), 2: (-5, 0, R('.XXxxxxxz. XXxxxxxxzZ XXxxzxxxzZ XxxxzxxzzZ XxxxzxxzzZ XxxzzxxzZZ .xxzzxxzZ. .xzz.xzzZ. ..z...zZ..'))},
    rest={0: {'l': [(17, 29), (14, 32), (16, 34)]}, 1: {'r': [(21, 29), (22, 32), (25, 33)]}, 2: {'r': [(29, 29), (32, 32), (31, 34)]}},
    held={0: [('hat', 'l', 1)], 1: [('hat', 'r', 1)], 2: [('hat', 'r', 0)]}, give='r',
    task=[{}, {'r': [(29, 29), (33, 28), (30, 22)]}, {'r': [(29, 29), (33, 28), (30, 22)]}, {}])
# Two who came out of one mould, and stand either side of whatever there is.
TWIN = ('.HsSSSSSsj. .Hfffffffj. .Hf^fff^fj. .hfefffefj. ..pfffffp.. ...sfffs...',
        '.HhhhhjsSSS. .Hhhhhhjfff. .Hhhhjsff^f. .hhhfFssfeff ..jj.ssfffp. .......ssf..',
        '.HHhhhhhhj. .HhhjhhjhJ. .Fhjhhjhjf. .shjhhjhjs. ..jjhhjjj.. ...sssss...')
for name, hand in (('odd', 'l'), ('even', 'r')):
    GUARD['guard_' + name] = guard(*TWIN, skin='tan', H=('thatch', 3), props={'spear': spear(), 'level': LEVEL}, **held_in(hand), blow=[levelled(-2), levelled(6)],
                                   task=[{}, {'head': (0, 0)}, {'head': (1 if name == 'odd' else -1, 0)}, {'head': (1 if name == 'odd' else -1, 0)}])
# Seventy-one, and the scarf is for whoever complains first.
KNIT, KNIT_2 = R('4....4. .4..4.. ..44... RRRRRR. RrRrRr. .RRRRr. ..RRr.. ..rRr.. ...Rr..'), R('.4..4.. .4..4.. ..44... RRRRRR. RrRrRr. .RRRRr. ..RRr.. ..rRr.. ..rRr..')
GUARD['guard_nan'] = guard('.WwsSSSSwv. WWwfffffwWv Wwf^fff^fwv wvfefffefvw .wpfffffpv. ...sfffs...',
                           '.WWwwvsSSSs. WWwWwwvffff. WwWwwvsff^f. wWwvwwssfeff .wvwv.ssfffp .......ssff.',
                           '.WWwwvwwvv. WWwwvwwvwvV WwwvwWWwvvV WvwwvwwvwvV .wvwWWwwvV. ...wwwwv...',
                           build='woman', C=('wine', 2), skin='pale', behind={0: (-12, -11, spear()[0][:26]), 2: (8, -11, spear()[0][:26])},
                           props={'knit': (KNIT, (3, 1)), 'knit_2': (KNIT_2, (3, 1)), 'jab': (R('...444455 RRRR..... RrRrR.... .RrRr.... ..RRr.... ...Rr....'), (2, 1))},
                           # With the needles, without dropping a stitch.
                           blow=[{'r': [(28, 29), (33, 27), (31, 22)], 'l': [(18, 29), (17, 33), (20, 33)]}, {'r': [(28, 29), (33, 31), (37, 30)], 'l': [(18, 29), (17, 33), (20, 33)], 'things': [('jab', 'r', 0)], 'face': 'shut', 'head': (1, 0)}],
                           rest={0: {'l': [(18, 29), (17, 33), (21, 32)], 'r': [(28, 29), (29, 33), (25, 32)]}, 1: {'r': [(21, 29), (24, 33), (28, 32)]}},
                           held={0: [('knit', 'r', 0)], 1: [('knit', 'r', 0)]}, give='l',
                           task=[{}, {'things': [('knit_2', 'r', 0)]}, {'face': 'shut'}, {'things': [('knit_2', 'r', 0)], 'face': 'shut'}])
# They told him to hold the gate.
GATE = R('.TTTTTTTTTT. TttuTttuTttu TttuTttuTttu 443322113322 TttuTttuTttu TttuTttuTttu TttuTttuTttu TttuTttu3ttu TttuTttu2ttu TttuTttuTttu TttuTttuTttu 443322113322 TttuTttuTttu TtuuTtuuTtuu uuuUuuuUuuuU')
JOHN = R('....54443.... ...5443322... ..554433221.. ..HHhhhhhjj.. .HhfffffffhJ. .Hhfffffffhj. .hsf^fff^fsj. .hsfefffefsj. .hhpfsFsfphj. .HHhhsffhhhj. .H*hhhhhhhhj. ..hhhhhhhhj.. ...hhhhhhj...')
GUARD['guard_john'] = dict(
    build='huge', skin='brown', H=('soot', 3), A=('red', 3), C=('soot', 3), sleeve='543', line='1', over={0: (-3, 3, R('WWWWWW WvWWvw WWrrWw wwwwwv'))},
    drop=1, head=(JOHN,
          R('....54443.... ...5443322... ..554433221.. .HHhhhhhhhh.. .HHhhhhhhfff. .HHhhhhhjfff. .Hhhhhhjff^f. .hhhhfFssfeff .hhhhjjsfffp. ..hjHHhhhsff. ...H*hhhhhhh. ...hhhhhhhhj. ....hhhhhhj..'),
          R('....54443.... ...5443322... ..554433221.. ..HHhhhhhjj.. .HhhhhhhhhjJ. .HhhjhhhjhhJ. .HhhjhhhjhjJ. .Fhhhjhhjhjf. .shhjhhjhjjs. ..hjhhjhjjj.. ...ssssssS... ....sssss.... .............')),
    props={'gate': (GATE, (4, 8)), 'felled': ([''.join(row[i] for row in reversed(GATE)) for i in range(12)], (1, 6))},
    # Up by his ear, and down flat.
    blow=[{'l': [(15, 28), (11, 26), (12, 21)], 'r': [(31, 28), (33, 32), (30, 33)], 'things': [('gate', 'l', 1)], 'head': (1, 0)}, {'l': [(15, 28), (18, 33), (26, 33)], 'r': [(31, 28), (34, 31), (31, 33)], 'things': [('felled', 'r', 1)], 'front': 'l', 'head': (1, 1), 'face': 'shut'}],
    rest={0: {'l': [(15, 28), (12, 32), (14, 33)]}, 1: {'r': [(20, 27), (24, 31), (29, 32)]}, 2: {'r': [(31, 28), (34, 32), (33, 33)]}},
    held={0: [('gate', 'l', 1)], 1: [('gate', 'r', 1)], 2: [('gate', 'r', 0)]}, give='r',
    task=[{}, {'r': [(31, 28), (35, 26), (32, 19)]}, {'r': [(31, 28), (35, 26), (31, 19)]}, {}])
# Never once on time of a morning: so they gave him the night, and its lantern.
LANTERN = (R('..3.. .1.1. 1...1 .333. 5YYY2 5YyY2 5yYy2 3yyy1 .222.'), (2, 0))
GUARD['guard_wick'] = guard('LLsSSSSSsj. LLfffffffj. Llf^fff^fj. Llfefffefj. WWpfffffp.. Ww.sfffs...',
                            '.LLhhjsSSSs. LLLhhhjffff. LLlhhjsff^f. Ll.hfFssfeff WWjjj.ssfffp Ww.....ssff.',
                            '.HhhjhhjLL. .HhhjhhjhLL .HhjhhjhjLL .hhjhhjhjlL ..hjhjjjJWW ...ssss..Ww',
                            H=('flame', 1), skin='pale', props={'lantern': LANTERN},
                            rest={0: {'l': [(17, 29), (13, 31), (11, 29)]}, 1: {'r': [(21, 29), (26, 31), (30, 28)]}, 2: {'r': [(29, 29), (33, 31), (35, 29)]}},
                            held={0: [('lantern', 'l', 0)], 1: [('lantern', 'r', 0)], 2: [('lantern', 'r', 0)]}, give='r',
                            # At arm's length, and not looking.
                            blow=[{'l': [(17, 29), (15, 32), (18, 34)], 'r': [(29, 29), (33, 26), (31, 19)], 'things': [('lantern', 'r', 0)], 'face': 'shut'}, {'l': [(17, 29), (13, 27), (13, 21)], 'r': [(29, 29), (34, 29), (38, 25)], 'things': [('lantern', 'r', 0)], 'face': 'shut', 'head': (-1, 0)}],
                            faces={'yawn': [(2, 7, R('fffffff eefffee')), (4, 9, R('mmm mmm'))], 'yawn2': [(2, 7, R('fffffff eefffee'))]},
                            task=[{}, {'face': 'yawn2'}, {'face': 'yawn', 'head': (0, -1), 'r': [(29, 29), (31, 27), (28, 24)]}, {'face': 'yawn2'}])

# ---------------------------------------------------------------- the recruits: forty of them, nine helmets
def recruit(**who):
    """The same cloth, and whatever was left in the chest."""
    return dict(dict(build='man', A=('red', 3), C=('soot', 3), sleeve='543', line='1', over=LETTERED), **who)


# The free hand to the brow, towards us, to the side and from behind; whoever has none free, the blade up before the face.
TO_BROW = {'r': {'r': [(29, 29), (34, 25), (30, 18)], 'front': 'r'}, 'l': {'l': [(17, 29), (12, 25), (16, 18)], 'front': 'l'}, 'side': {'l': [(23, 29), (30, 26), (32, 19)], 'front': 'l'}}

# The hat was made for somebody else, and he goes in it up to the brows.
BIG_HAT = R('....54443.... ...5544332... ..554433221.. ..544332211.. .55443322111. 5544433322211')
GUARD['recruit_spear'] = recruit(skin='pale', H=('thatch', 4),
                               head=(BIG_HAT + R('..HsSSSSSsj.. ..hs^sss^sj.. ..sfefffefs.. ...pfffffp... ....sfffs....'),
                                     BIG_HAT + R('..HhhhjsSSSs. ..Hhhhjsss^s. ..hhhfFssfeff ...jjj.ssfffp ........ssff.'),
                                     BIG_HAT + R('..HhhjhhjjJ.. ..HhjhhjhjJ.. ..hhjhhjhjJ.. ...hjjhjjJ... ....sssss....')),
                               **{**held_in('l'), 'props': {'spear': spear(), 'level': LEVEL}}, salute=(TO_BROW['r'], TO_BROW['side'], TO_BROW['l']),
                               task=[{}, *map(levelled, (-2, 6, 0))])
# Hers fits the parting.
PLAITS = {0: R('...54443... ..5443322.. .554433221. .HHhhhhhjj. HHhhfffhhjj Hhfffffffhj Hsf^fff^fsj hsfefffefsj hjpfffffphj Hh.sfffs.hj hj.ssfss.Hh hh.......hj .r.......r.'),
          1: R('....54443... ...5443322.. ..554433221. .HHHhhhhff.. HHhhhhhjfff. Hhhhhhjff^f. HhhhfFssfeff hhHhjj.sfffp .hHhj...sff. ..Hhj...ss.. ..hhj....... ..rr........'),
          2: R('...54443... ..5443322.. .554433221. .HHhhhhhjj. HHhhhjhhhjj HhhhhjhhhjJ hhhhjjhhhjJ hhHhjJhHhjJ .hhjJJJhhj. .HhjsssHhj. .hhj...hhj. .rr.....rr.')}
SHIELD = R('..YYYyo.. .YRRRrro. YRRRrrrqo YRr554rqo YRr543rqo yrr432rqo orrrrrqqo .orqqqqo. ..ooooo..')
SHORT = (R('.5. .54 .54 .54 .54 .54 .43 ooO .u. .u.'), (1, 8))
SWUNG = (R('..o....... ..o455555. uuO4444445 ..O.......'), (1, 2))
GUARD['recruit_shield'] = recruit(drop=2,
    build='stout', skin='brown', H=('soot', 2), head=(PLAITS[0], PLAITS[1], PLAITS[2]),
    props={'shield': (SHIELD, (4, 4)), 'sword': SHORT, 'swung': SWUNG},
    rest={0: {'l': [(16, 30), (14, 32), (17, 32)], 'r': [(30, 30), (33, 33), (34, 31)]}, 1: {'l': [(24, 29), (29, 33), (34, 33)], 'r': [(21, 29), (22, 33), (26, 33)]}, 2: {'l': [(16, 30), (13, 33), (12, 31)], 'r': [(30, 30), (33, 32), (32, 33)]}},
    held={0: [('shield', 'l', 1), ('sword', 'r', 0)], 1: [('sword', 'l', 0), ('shield', 'r', 1)], 2: [('sword', 'l', 0), ('shield', 'r', 0)]}, give='r',
    salute=({'r': [(30, 30), (34, 28), (31, 23)]}, {'l': [(24, 29), (30, 29), (31, 23)]}, {'l': [(16, 30), (12, 28), (14, 23)]}),
    task=[{}, {'r': [(30, 30), (34, 27), (33, 21)]}, {'r': [(30, 30), (33, 32), (36, 31)], 'things': [('shield', 'l', 1), ('swung', 'r', 0)], 'face': 'shut', 'head': (1, 0)}, {'r': [(30, 30), (33, 33), (35, 32)], 'things': [('shield', 'l', 1), ('swung', 'r', 0)], 'face': 'shut'}])
# It is his turn for the helmet on Thursday. Till then, a hood.
HOOD = {0: R('....XXXx..... ..XXXxxxzz... .XXXxxxxxzz.. .XXxzzzzzxzZ. XXxzhhhhhzxzZ Xxzhhffffhzxz Xxzfffffffzxz Xxzf^fff^fzxz Xxzfefffefzxz Xxzzpfffpzzxz .xxzzsfszzxZ. .XxxxzzzxxzZ.'),
        1: R('....XXx...... ..XXXxxxx.... .XXXxxxxxx... .XXxxxxxzhh.. XXxxxxxzhfff. XXxxxxxzjfff. XXxxxxzsff^f. zXxxxxzssfeff .zxxxxzzsfffp ..zxxxxz.sff. .XXxxxxxxz...'),
        2: R('....XXx.... ..XXXxxxz.. .XXXxxxxzz. .XXxxxxxzz. XXXxxxxxxzz XXxxxzxxxzz XXxxxzxxzzZ .XxxxzxxzZ. .xXxxzxzzZ. ..xXxxzzZ.. .XXxxxxxzzZ')}
STAVE = (0, 1, 2, 3, 4, 4, 5, 5, 5, 5, 5, 4, 4, 3, 2, 1, 0)
BOW = (['V' + '.' * i + 't' + '.' * (5 - i) for i in STAVE], (6, 8))
DRAWN = ([('.' * (abs(j - 8) * 7 // 8) + 'V').ljust(7 + i, '.') + 'Tt'[j != 8] + '.' * (5 - i) if j != 8 else 'WuuuuuuuuuuuuT5' for j, i in enumerate(STAVE)], (13, 8))
QUIVER = R('R.W.R RrWvr uuuUU uuUUK uuUUK uuUUK uuUUK')
GUARD['recruit_bow'] = recruit(skin='fair', H=('hair', 2), X=('ember', 3), drop=1, head=(HOOD[0], HOOD[1], HOOD[2]),
                             behind={0: (-9, -3, QUIVER), 1: (-8, -3, QUIVER)}, props={'bow': BOW, 'drawn': DRAWN},
                             rest={0: {'r': [(29, 29), (33, 32), (37, 31)]}, 1: {'r': [(21, 29), (28, 32), (36, 31)]}, 2: {'l': [(17, 29), (14, 32), (12, 31)]}},
                             held={0: [('bow', 'r', 0)], 1: [('bow', 'r', 0)], 2: [('bow', 'l', 0)]}, give='l', salute=(TO_BROW['l'], TO_BROW['side'], TO_BROW['r']),
                             task=[{'r': [(29, 29), (34, 28), (38, 27)]}, {'r': [(29, 29), (34, 28), (38, 27)], 'l': [(17, 29), (20, 30), (25, 27)], 'front': 'l', 'things': [('drawn', 'r', 0)]},
                                   {'r': [(29, 29), (34, 28), (38, 27)], 'l': [(17, 29), (20, 30), (25, 27)], 'front': 'l', 'things': [('drawn', 'r', 0)], 'face': 'shut'}, {'r': [(29, 29), (34, 28), (38, 27)], 'l': [(17, 29), (18, 30), (22, 27)], 'front': 'l'}])
import folk_squads  # the three squads are of the guard too, and put themselves in it
# And in the country's cloth, whichever it has chosen (Realm.flag).
GUARD.update({'%s_%s' % (name, cloth): dict(GUARD[name], dye=cloth) for name in tuple(GUARD) for cloth in DYES})
