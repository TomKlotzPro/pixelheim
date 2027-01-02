"""What the crown sets down where its people stand (Yards, the camps it freed): its standard, a rack of spears, what they eat,
and the yard where forty recruits take turns with nine helmets. things.py packs them."""
import royal_five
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
# Pixelheim's own, before there is a crown: a letter, as its guards wear it; its flap's fold one unbroken line, or it is a face
LETTER = ['vWWWWWWWv', 'WvWWWWWvw', 'WWvWWWvWw', 'WWWvrvWWw', 'WWWWrWWWw', 'WWWWWWWWw', 'wwwwwwwww']
GOLD = {'y': C('amber', 4), 'Y': C('amber', 5), 'g': C('amber', 3), 'W': C('plaster', 5), 'w': C('plaster', 3), 'v': C('plaster', 2), 'r': C('red', 3)}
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
    ramp, borne = CLOTHS[cloth], LETTER if device == 'letter' else BORNE[device]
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


def round_shield(n, x, y, cloth='red', r=5.6):
    """The recruits': boards painted as their cloth is, a gold rim, an iron boss somebody has polished."""
    yy, xx = np.mgrid[0:n.h, 0:n.w]
    ball(n, x, y, r, r, 'amber', (4, 3, 2, 1)); m = ellipse(n.h, n.w, x, y, r - 1.3, r - 1.3)
    n.fill(m, 'red', np.where(xx + yy < x + y - 2, 3, np.where(xx + yy < x + y + 4, 2, 1)))
    dyed(n, 'red', cloth)
    ball(n, x, y, 1.7, 1.7, 'slate', (5, 4, 3, 2))


def spear_rack(cloth='red'):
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
                n.map(x + 2, top + 4, ['RRr..', 'RRRrr', 'RRr..', 'r....'], {'R': C(*CLOTHS[cloth][1]), 'r': C(*CLOTHS[cloth][2])})
        lay(c, spear)
    lay(c, level, x0 - 1, 31, x1 + 3, 33, 3, 3)
    lay(c, round_shield, 22, 38, cloth)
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


def supply_crates(cloth='red', mark=('R.R.R', 'RRRRR', 'rrrrr')):
    """A week of the company's dinners: a crate with its mark on it, two sacks, and a kettle that has seen more war than any of them."""
    c, yy, xx = canvas(44, 46)
    g = 38
    lay(c, bag, 27, g - 1, 5.8, 7.4, -1, False, False)
    lay(c, crate_box, 7, g - 11, 15, 12, 7)
    c.map(11, g - 8, mark, GOLD | {'r': C('red', 2)} if mark[0][0] == 'W' else {'R': C(*CLOTHS[cloth][2]), 'r': C('red', 0) if cloth == 'red' else C(*CLOTHS[cloth][2])})
    lay(c, bag, 24, g, 5.2, 5.4, 1, True, False)
    lay(c, lambda n: n.map(9, g - 23, KETTLE, key(oldcopper='.abcd') | {'k': C('blackiron', 3)}))
    ink(c)
    tuft(c, 5, g, 2)
    return done(c, 19)


def straw_dummy():
    """A sack of straw on a stake, in the yard for one job: to be hit. The stitches are where it has been hit already."""
    c, yy, xx = canvas(42, 46)
    x, g = 20, 38
    post(c, x - 1, 24, g, (4, 3, 1), O)
    c.rect(x - 5, g - 1, x + 6, g, C(O, 1)); c.rect(x - 5, g - 1, x + 1, g - 1, C(O, 3))
    for at, flip in ((x - 16, False), (x + 12, True)):        # what's left of its arms
        lay(c, lambda n: n.map(at, 12, ['5..4.', '.5443', '45433', '.4432', '5.33.', '..3.2'], key(thatch='012345'), flip=flip))
    lay(c, level, x - 12, 14, x + 12, 16, 3, 2)
    lay(c, lambda n: n.map(x - 5, 1, ['...5.4....', '..5445.4..', '.55454543.', '.45444543.', '4.5444433.', '...44433.4', '...4343..3'], key(thatch='012345')))
    body = poly(c.h, c.w, [(x - 3, 7), (x + 3, 7), (x + 4, 10), (x + 8, 15), (x + 8, 24), (x + 9, 30), (x + 4, 30), (x, 32), (x - 5, 30), (x - 9, 31), (x - 8, 23), (x - 7, 15), (x - 4, 10)])

    def sack(n):
        solid(n, body, LINEN, 4)
        n.rect(x - 3, 9, x + 3, 9, C('umber', 2)); n.dot(x - 2, 9, C('umber', 4)); n.dot(x + 4, 10, C('umber', 3)); n.dot(x + 5, 11, C('umber', 3))
        for dx, long in ((-2, 6), (1, 4), (3, 7)):            # it creases under the string
            n.line(x + dx, 11, x + dx + (dx > 0) - (dx < 0), 10 + long, C(LINEN, 3 if dx < 2 else 2))
        n.line(x + 2, 23, x + 6, 28, C('umber', 1)); n.line(x + 3, 23, x + 7, 28, C('thatch', 4))
        n.line(x - 5, 17, x - 2, 22, C('umber', 3))
        for sx, sy in ((x - 5, 19), (x - 2, 18), (x - 4, 21), (x - 1, 20)):
            n.dot(sx, sy, C('umber', 3))
        n.rect(x - 6, 26, x - 2, 29, C(LINEN, 3)); n.map(x - 7, 25, ['s.s.s.s', '.......', 's.....s', '.......', 's.s.s.s'], {'s': C('umber', 3)})
    lay(c, sack)
    for sx, sy in ((x + 8, 28), (x + 7, 30), (x + 9, 31), (x + 6, 33), (x + 10, 34)):
        c.dot(sx, sy, C('thatch', 5 if sy < 32 else 4))
    ink(c)
    tuft(c, x - 6, g, 2)
    return done(c, x)


def archery_butt():
    """Straw rope wound into a wheel and stood on its edge. Of the week's arrows the wheel has one."""
    c, yy, xx = canvas(44, 48)
    g, x, y = 40, 17, 19
    for a, b, t in (((26, 24), (33, g - 2), 2), ((13, 26), (9, g), 4), ((21, 26), (24, g), 3)):
        lay(c, rod_, a, b, t)
    rx, ry, deep = 7.4, 13, 5
    back = ellipse(c.h, c.w, x + deep, y, rx, ry) | (ellipse(c.h, c.w, x, y, 40, ry) & (xx >= x) & (xx <= x + deep))

    def wheel(n):
        n.fill(back, 'thatch', np.where(yy < y - 5, 3, np.where(yy < y + 6, 2, 1)))
        n.fill(back & ((yy + xx // 2) % 4 == 0), 'thatch', 1)
        face = ellipse(c.h, c.w, x, y, rx, ry)
        far = np.hypot((xx - x) / rx, (yy - y) / ry)
        n.fill(face, 'thatch', np.where((far * 6).astype(int) % 2 == 0, 4, 3))
        n.fill(face & (far < .74), 'red', np.where(xx + yy < x + y, 3, 2)); n.fill(face & (far < .4), 'amber', np.where(xx + yy < x + y, 5, 4))
        n.fill(face & (far > .86) & (xx + yy < x + y - 6), 'thatch', 5)
    lay(c, wheel)
    for ax, ay in ((5, 9), (4, 34)):
        lay(c, lambda n: n.map(ax, ay, ['R.......', 'rRtTTTTT', 'R.......'], {'R': C('red', 3), 'r': C('red', 1), 't': C(O, 2), 'T': C(O, 4)}))
    ink(c)
    tuft(c, 6, g, 2); tuft(c, 34, g - 2, 2)
    return done(c, 18)


def rod_(n, a, b, t):
    n.line(a[0], a[1], b[0], b[1], C(O, t)); n.line(a[0] + 1, a[1], b[0] + 1, b[1], C(O, t - 1))


# the Five as they went up, each where they climb: whose, the feet from the middle and from the plinth, the last in front
CLIMB = (('oskar', -12, -19), ('liane', 9, -22), ('morvax', 19, -9), ('tam', -19, -4), ('maren', 2, -3))


def five_in_bronze():
    """The Five on the square, one piece of bronze: still climbing, on the last of the crag, Liane's lantern over them all."""
    c, yy, xx = canvas(96, 120)
    g, cx, b = 110, 48, 'oldcopper'
    c.rect(cx - 26, g - 3, cx + 26, g, C(S, 3)); c.rect(cx - 26, g - 4, cx + 26, g - 4, C(S, 5)); c.rect(cx - 26, g, cx + 26, g, C(S, 1))
    y = g - 15
    c.rect(cx - 23, y + 3, cx + 23, g - 5, C(S, 3)); c.rect(cx - 23, y + 3, cx - 22, g - 5, C(S, 4)); c.rect(cx + 20, y + 3, cx + 23, g - 5, C(S, 2)); c.rect(cx - 23, y + 3, cx + 23, y + 3, C(S, 1)); c.rect(cx - 23, g - 5, cx + 23, g - 5, C(S, 1))
    for x in (cx - 12, cx + 12):
        c.rect(x, y + 4, x, g - 5, C(S, 2))
    c.rect(cx - 25, y - 5, cx + 25, y - 1, C(S, 4)); c.rect(cx - 25, y - 5, cx + 25, y - 5, C(S, 5)); c.rect(cx - 25, y, cx + 25, y + 2, C(S, 3)); c.rect(cx - 25, y, cx + 25, y, C(S, 5)); c.rect(cx - 25, y + 2, cx + 25, y + 2, C(S, 1))
    c.rect(cx - 8, y + 5, cx + 8, y + 9, C('gilt', 2)); c.rect(cx - 8, y + 5, cx + 7, y + 5, C('gilt', 4)); c.rect(cx - 7, y + 9, cx + 8, y + 9, C('gilt', 1))
    for x0, x1, k in ((-6, -3, 6), (-1, 3, 6), (5, 6, 6), (-5, 0, 8), (2, 5, 8)):
        c.rect(cx + x0, y + k, cx + x1, y + k, C('gilt', 0))
    ink(c)
    foot = y - 2

    def crag(n):
        for pts, t in (((-22, 0, -19, -9, -14, -18, -3, -20, 4, -13, 6, 0), 3), ((0, 0, 3, -18, 8, -23, 15, -20, 18, -10, 23, -8, 24, 0), 2), ((-24, 1, -23, -4, -14, -6, -8, 1), 4), ((-5, 1, -3, -4, 7, -5, 12, 1), 4)):
            m = poly(n.h, n.w, [(cx + a, foot + k) for a, k in zip(pts[::2], pts[1::2])])
            n.fill(m, b, t); n.fill(m & ~move(m, 1, 1), b, t + 1); n.fill(m & ~move(m, -1, -1), b, t - 1)
    lay(c, crag)
    for who, dx, dy in CLIMB:
        body = royal_five.FIVE[who]()
        was = body.c // 8 == RAMP[S]
        # Cast in one: the stone's tones, a step down where they stand behind.
        body.c = np.where(was, RAMP[b] * 8 + np.clip(body.c % 8 - (dy < -15), 0, 5), body.c)
        c.shade(ellipse(c.h, c.w, cx + dx + 1, foot + dy, 9, 2) & (c.c // 8 == RAMP[b]), -1)
        c.put(body, cx + dx - 32, foot + dy - 72)
    # lit at dusk with the square's lamps
    x, y = cx - 10, foot - 70
    lamp = dict(key(**{b: '012345'}), g=(C(b, 3), C('flame', 2)), Y=(C('flame', 3), C('flame', 4)))
    lay(c, lambda n: n.map(x, y, ['...4...', '..543..', '.54332.', '.gYYg1.', '.gYYg1.', '.gYYg1.', '.54332.', '..432..'], lamp))
    return done(c, cx, flame=[x + 3, y + 4])


def pieces():
    flags = {'standard_%s_%s' % (cloth, device): standard(cloth, device) for cloth in CLOTHS for device in BORNE}
    arms = {'%s_%s' % (draw.__name__, cloth): draw(cloth) for draw in (spear_rack, supply_crates) for cloth in CLOTHS}
    flags['standard_red_letter'] = standard('red', 'letter')
    arms['supply_crates_letter'] = supply_crates(mark=('WWWWWW', 'WvWWvw', 'WWrrWw', 'wwwwwv'))
    return dict(flags, **arms, standard_crown=standard(), spear_rack=spear_rack(), supply_crates=supply_crates(), straw_dummy=straw_dummy(), archery_butt=archery_butt(), five_in_bronze=five_in_bronze())
