"""The crown's own guard (town.json's `guard`), as folk_looks.py has everybody else: one cloth, red with the village's letter on it, and
under each kettle hat somebody it was not made for."""
from folk_looks import R, WHO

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


GUARD = {}
# The captain is Fenwick, dry-eyed; he carries the hat, and wears it when it rains.
CAPTAIN = dict(WHO['fenwick'])
GUARD['captain'] = dict(
    build='man', skin='pale', H=CAPTAIN['H'], A=('red', 3), C=('soot', 3), X=('red', 2), sleeve='543', line='1',
    head=tuple([r.replace('l', 's') for r in rows] for rows in CAPTAIN['head']),
    props={'hat': (['..5443..', '.544332.', '.443322.', '54433221', '33322211'], (3, 2))},
    over={0: (-4, 0, R('XxYyyYxz .WWWWWW. .WvWWvw. .WWrrWw. .wwwwwv.')), 1: (-3, 0, R('XxxYy.. xx.....')), 2: (-5, 0, R('.XXxxxxxz. XXxxxxxxzZ XXxxzxxxzZ XxxxzxxzzZ XxxxzxxzzZ XxxzzxxzZZ .xxzzxxzZ. .xzz.xzzZ. ..z...zZ..'))},
    rest={0: {'l': [(17, 29), (14, 32), (16, 34)]}, 1: {'r': [(21, 29), (22, 32), (25, 33)]}, 2: {'r': [(29, 29), (32, 32), (31, 34)]}},
    held={0: [('hat', 'l', 1)], 1: [('hat', 'r', 1)], 2: [('hat', 'r', 0)]}, give='r',
    task=[{}, {'r': [(29, 29), (33, 28), (30, 22)]}, {'r': [(29, 29), (33, 28), (30, 22)]}, {}])
# Two who came out of one mould, and stand either side of whatever there is.
TWIN = ('.HsSSSSSsj. .Hf^fff^fj. .hfefffefj. ..fffFfsf.. ..fsmmssf.. ...sfffs...',
        '.HhhjsSSSs.. .HhhjsffeFF. .hhjjsffff.. ..jj.sffmm.. ......sff...',
        '.HhhjhhjjJ. .HhjhhjhjJ. .hhjhhjhjJ. ..hjjhjjJ.. ...ssss....')
for name, hand in (('odd', 'l'), ('even', 'r')):
    GUARD['guard_' + name] = guard(*TWIN, skin='tan', H=('thatch', 3), **held_in(hand),
                                   task=[{}, {'head': (0, 0)}, {'head': (1 if name == 'odd' else -1, 0)}, {'head': (1 if name == 'odd' else -1, 0)}])
# Seventy-one, and the scarf is for whoever complains first.
KNIT, KNIT_2 = R('4....4. .4..4.. ..44... RRRRRR. RrRrRr. .RRRRr. ..RRr.. ..rRr.. ...Rr..'), R('.4..4.. .4..4.. ..44... RRRRRR. RrRrRr. .RRRRr. ..RRr.. ..rRr.. ..rRr..')
GUARD['guard_nan'] = guard('.WsSSSSSsw. WWf^fff^fwW .wffefeffw. .wpfffffpw. ..ssmmmss.. ...sfffs...',
                           '.WWwvsSSSs.. WWWwvsffeFF. WwwvvsfffF.. .wv..sffmm.. ......sff...',
                           '.WWwwvwwvv. WWwwvwwvwvV WwwvwWWwvvV .wvwWWwwvV. ...wwwwv...',
                           build='woman', C=('wine', 2), skin='pale', behind={0: (-12, -11, spear()[0][:26]), 2: (8, -11, spear()[0][:26])},
                           props={'knit': (KNIT, (3, 1)), 'knit_2': (KNIT_2, (3, 1))},
                           rest={0: {'l': [(18, 29), (17, 33), (21, 32)], 'r': [(28, 29), (29, 33), (25, 32)]}, 1: {'r': [(21, 29), (24, 33), (28, 32)]}},
                           held={0: [('knit', 'r', 0)], 1: [('knit', 'r', 0)]}, give='l',
                           task=[{}, {'things': [('knit_2', 'r', 0)]}, {'face': 'shut'}, {'things': [('knit_2', 'r', 0)], 'face': 'shut'}])
# They told him to hold the gate.
GATE = R('.TTTTTTTTTT. TttuTttuTttu TttuTttuTttu 443322113322 TttuTttuTttu TttuTttuTttu TttuTttuTttu TttuTttu3ttu TttuTttu2ttu TttuTttuTttu TttuTttuTttu 443322113322 TttuTttuTttu TtuuTtuuTtuu uuuUuuuUuuuU')
JOHN = R('....54443.... ...5443322... ..554433221.. ..HHhhhhhjj.. .HffffffffsJ. .Hff^fff^fsJ. .Hffefffefsj. .hffffFfffsj. .hhhHHHHhhhj. .hhhhmmmhhhj. ..hhhhhhhhj.. ...hhhhhhj...')
GUARD['guard_john'] = dict(
    build='huge', skin='brown', H=('soot', 3), A=('red', 3), C=('soot', 3), sleeve='543', line='1', over={0: (-3, 3, R('WWWWWW WvWWvw WWrrWw wwwwwv'))},
    head=(JOHN,
          R('....54443.... ...5443322... ..554433221.. .HHhhhhhfff.. .Hhhhhjfff^F. .HhhhhjsffeFF .hhhhjjsffff. .hhhhjhhhHHh. ..hhjhhhhmmh. ...jjhhhhhh.. .....hhhhh...'),
          R('....54443.... ...5443322... ..554433221.. ..HHhhhhhjj.. .HhhhhhhhhjJ. .HhhjhhhjhjJ. .HhhjhhhjhjJ. .hhhjhhhjhjJ. .hhjhhjhhjjJ. ..hjhhjhjjJ.. ...ssssssS...')),
    props={'gate': (GATE, (4, 8))}, rest={0: {'l': [(15, 28), (12, 32), (14, 33)]}, 1: {'r': [(20, 27), (24, 31), (29, 32)]}, 2: {'r': [(31, 28), (34, 32), (33, 33)]}},
    held={0: [('gate', 'l', 1)], 1: [('gate', 'r', 1)], 2: [('gate', 'r', 0)]}, give='r',
    task=[{}, {'r': [(31, 28), (35, 26), (32, 19)]}, {'r': [(31, 28), (35, 26), (31, 19)]}, {}])
# Never once on time of a morning: so they gave him the night, and its lantern.
LANTERN = (R('..3.. .1.1. 1...1 .333. 5YYY2 5YyY2 5yYy2 3yyy1 .222.'), (2, 0))
GUARD['guard_wick'] = guard('.LsSSSSSsj. LLf^fff^fj. Llfefffefj. LlpfffffpJ. WWfssmmsf.. Ww.sfffs...',
                            '.LlhjsSSSs.. LLlhjsffeFF. Ll.hjsffpf.. LljjJsfmmf.. WW....sff...',
                            '.HhhjhhjLL. .HhjhhjhjLL .hhjhhjhjlL ..hjjhjjJWW ...ssss..Ww',
                            H=('flame', 1), skin='pale', props={'lantern': LANTERN},
                            rest={0: {'l': [(17, 29), (13, 31), (11, 29)]}, 1: {'r': [(21, 29), (26, 31), (30, 28)]}, 2: {'r': [(29, 29), (33, 31), (35, 29)]}},
                            held={0: [('lantern', 'l', 0)], 1: [('lantern', 'r', 0)], 2: [('lantern', 'r', 0)]}, give='r',
                            faces={'yawn': [(3, 7, R('SSfffSS')), (5, 9, R('hmh')), (5, 10, R('.m.'))], 'yawn2': [(3, 7, R('SSfffSS'))]},
                            task=[{}, {'face': 'yawn2'}, {'face': 'yawn', 'head': (0, -1), 'r': [(29, 29), (31, 27), (28, 24)]}, {'face': 'yawn2'}])
