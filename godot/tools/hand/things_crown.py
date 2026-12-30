"""What the crown sets down where its people stand (Yards, the camps it freed): its standard, a rack of spears, what they eat,
and the yard where forty recruits take turns with nine helmets. things.py packs them."""
from places_walls import CLOTHS
from things_village import *

HAT = ['...54443...', '..5544332..', '..5443322..', '.544433221.', '55443332211']   # a guard's (folk_guard.py)
SPEAR = ['..5..', '.454.', '.343.', '..3..']
# what the standard bears (Realm.flag): the crown until the country has chosen, or one of these; no face, no letter
BORNE = {'crown': ['y...y...y', 'Y..yYy..y', 'yY.yYy.yy', 'yyyyyyyyy', 'yyyyyyyyg', 'ggggggggg'], 'flame': '''
....y....
...yy....
...yyy...
..yyyy.y.
.yyyyyyyy
.yyyYyyyy
yyyYYyyyy
yyYYYYyyg
yyYYYYyyg
.yyYYyyg.
..ggggg..'''.split(), 'tower': '''
yy.yyy.yg
yy.yyy.yg
yyyyyyygg
.ggggggg.
.yyyyyyg.
.yyydyyg.
.yyydyyg.
.yyyyyyg.
.yyyyyyg.
.yyyyyyg.
yyyyyyygg'''.split(), 'feather': '''
........yy
......yyyg
....yyyygy
...yyyygyy
..yyyygyy.
..yyygyyy.
..yygyy...
..ygyyyy..
...gyyy...
..g.......
.g........
g.........'''.split()}
GOLD = {'y': C('amber', 4), 'Y': C('amber', 5), 'g': C('amber', 3)}
STEEL = key(slate='012345')


def standard(cloth='red', device='crown'):
    """The crown's cloth on a pole of its own, hung from a rod: it says from far off whose this is."""
    c, yy, xx = canvas(34, 64)
    x, g, y0 = 16, 57, 11
    for i, t in enumerate((4, 3, 1)):
        c.rect(x - 1 + i, 7, x - 1 + i, g - 1, C(O, t))
    ball(c, x, 5, 2.2, 2.2, 'amber', (5, 4, 3, 2))
    plank(c, x - 8, y0 - 2, x + 8, y0 - 1, 3, O)
    for ex in (x - 9, x + 9):
        c.rect(ex, y0 - 2, ex, y0 - 1, C('amber', 4 if ex < x else 2))
    ramp, borne = CLOTHS[cloth], BORNE[device]
    def hung(n):
        for i in range(15):
            t = (2, 3, 3, 2, 2, 1, 2, 3, 3, 2, 2, 2, 1, 2, 1)[i]
            long = 26 - max(0, 5 - abs(i - 7))                # a swallow's tail
            cx = x - 7 + i
            n.rect(cx, y0, cx, y0 + long, C(*ramp[3 - t])); n.dot(cx, y0, C(*ramp[min(2, 4 - t)]))
            n.rect(cx, y0 + long - 1, cx, y0 + long, C('amber', 3 - (i > 8))); n.dot(cx, y0 + long - 3, C('amber', 3 - (i > 8)))
        n.map(x - 4, y0 + 10 - len(borne) // 2, borne, dict(GOLD, d=C(*ramp[2])))
    lay(c, hung)
    footing(c, x, g)
    ink(c)
    return done(c, x, sway=[x - 8, y0, 17, 28])


def round_shield(n, x, y, r=5.6):
    """The recruits': red boards, a gold rim, an iron boss somebody has polished."""
    yy, xx = np.mgrid[0:n.h, 0:n.w]
    ball(n, x, y, r, r, 'amber', (4, 3, 2, 1)); m = ellipse(n.h, n.w, x, y, r - 1.3, r - 1.3)
    n.fill(m, 'red', np.where(xx + yy < x + y - 2, 3, np.where(xx + yy < x + y + 4, 2, 1)))
    ball(n, x, y, 1.7, 1.7, 'slate', (5, 4, 3, 2))


def spear_rack():
    """The crown's arms as they came in from the drill, a pennon on whichever had one left; and one of the nine helmets, resting."""
    c, yy, xx = canvas(42, 58)
    g, x0, x1 = 50, 8, 27
    for x in (x0, x1):
        post(c, x, 25, g, (4, 3, 1), O)
        c.rect(x - 2, g - 1, x + 4, g, C(O, 1)); c.rect(x - 2, g - 1, x + 1, g - 1, C(O, 3))
    lay(c, level, x0 - 1, g - 7, x1 + 3, g - 4, 2, 5)
    for x, top, flag in ((13, 8, True), (18, 6, False), (24, 9, True)):
        def spear(n):
            n.rect(x, top + 3, x, g - 6, C(T, 4)); n.rect(x + 1, top + 3, x + 1, g - 6, C(T, 2))
            n.map(x - 2, top - 2, ['..5..', '.454.', '.443.', '.343.', '..3..'], STEEL)
            if flag:
                n.map(x + 2, top + 4, ['RRr..', 'RRRrr', 'RRr..', 'r....'], {'R': C('red', 2), 'r': C('red', 1)})
        lay(c, spear)
    lay(c, level, x0 - 1, 31, x1 + 3, 33, 3, 3)
    lay(c, round_shield, 22, 38)
    lay(c, lambda n: n.map(x0 - 4, 21, HAT, STEEL))
    ink(c)
    tuft(c, x0 - 3, g, 2); tuft(c, x1 + 2, g, 2)
    return done(c, 18)


KETTLE = """
...kkk.....
..k...k....
..k...k....
...cdc.....
..ddccb..dc
.dcccbba.c.
dcdccbbacb.
dcdccbbaa..
dccccbbaa..
.ccbbbaa...
..baaaa....""".split()


def supply_crates():
    """A week of the crown's dinners: a crate with its mark on it, two sacks, and a kettle that has seen more war than any of them."""
    c, yy, xx = canvas(44, 46)
    g = 38
    lay(c, bag, 27, g - 1, 5.8, 7.4, -1, False, False)
    lay(c, crate_box, 7, g - 11, 15, 12, 7)
    c.map(11, g - 8, ['R.R.R', 'RRRRR', 'rrrrr'], {'R': C('red', 1), 'r': C('red', 0)})
    lay(c, bag, 24, g, 5.2, 5.4, 1, True, False)
    lay(c, lambda n: n.map(9, g - 23, KETTLE, key(oldcopper='.abcd') | {'k': C('blackiron', 3)}))
    ink(c)
    tuft(c, 5, g, 2)
    return done(c, 19)


def pieces():
    flags = {'standard_%s_%s' % (cloth, device): standard(cloth, device) for cloth in CLOTHS for device in BORNE}
    return dict(flags, standard_crown=standard(), spear_rack=spear_rack(), supply_crates=supply_crates())
