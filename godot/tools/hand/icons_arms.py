"""The arms that came with their own shapes (greatswords, spears, maces, rapiers, scythes, crossbows, a round shield, a
heater, a tome), by our own hand (icons.py packs them). Laid as the other blades are: the point or the head at the upper left."""
from icons_blades import FRAME, across, bar, blade, disc, dots, flip, form, grip, pole, shape, slant, small, tube
from icons_food import curve
from icons_shields import by_hand, lit, xx, yy
from things_shapes import *
from icons_blades import T  # its letters, not the pieces' timber

GREATSWORD = [
    'ww............',
    'mww...........',
    'dmww..........',
    '.dmww.........',
    '..dmww........',
    '...dmww.......',
    '....dmww......',
    '.....dmww..gG.',
    '......dmwwgG..',
    '.......dmgG...',
    '........gGr...',
    '.......gG.rs..',
    '......gG...rN.',
    '............nN']
SPEAR = [
    'w.............',
    '.wl...........',
    '.mwwl.........',
    '.dmwwl........',
    '..dmwwl.......',
    '..ddmwl.......',
    '....dmgG......',
    '......gGrR....',
    '.....rR.hRr...',
    '.....R.rthR...',
    '........rth...',
    '..........th..',
    '...........th.',
    '............th']
RAPIER = [
    'w.............',
    '.w............',
    '..w...........',
    '..mw..........',
    '...mw.........',
    '....mw....gG..',
    '.....mw..gG.G.',
    '......mwgGo..G',
    '.......gGo...G',
    '......gGorR..G',
    '.....gGo.rsR.G',
    '.....go...rsGo',
    '...........oGG',
    '............oo']
SCYTHE = [
    '...wwwwww.....',
    '.gwwmmmmwww...',
    'gGmmd..ddmww..',
    '.Gh......dmww.',
    '..th......dmw.',
    '...th......dmw',
    '....th......dw',
    '.....th......m',
    '......thh.....',
    '.....ttth.....',
    '........th....',
    '.........th...',
    '..........th..',
    '...........th.']
CROSSBOW = [
    '......wwwww...',
    '....wwmmmmws..',
    '..wwmmd...s...',
    '..wmGg...s....',
    '.wmGGTh.s.....',
    '.wmdgtTs......',
    'wmd...tTh.....',
    'wm...s.tTh....',
    'wm..s...tTh...',
    'wm.s....ttTh..',
    'wms....g.ttTh.',
    '.s.....gg.ttTh',
    '...........ttT',
    '............tt']


def flanges(c, long, wide, ramp, tones):
    """A mace's head from the corner down, `long` steps of the diagonal and `wide` to each side: three of its flanges, and the
    dark between them. `tones`: the lit one, the front one, the one in the shade, the dark."""
    for y in range(1, c.h - 1):
        for x in range(1, c.w - 1):
            s, d = (x + y - 2) / long, (x - y) / wide
            if s <= 1 and abs(d) <= np.interp(s, [0, .1, .5, .7, .94, 1], [.1, .36, 1, 1, .5, .4]):
                tone = 3 if .26 < abs(d) < .5 and .08 < s else 1 if abs(d) <= .26 else 0 if d > 0 else 2
                c.dot(x, y, C(ramp, tones[tone] - (s > .8 and tone < 3)))


def small_mace(ramp, tones, haft, collar):
    def paint(c):
        flanges(c, 14, 6.4, ramp, tones)
        c.map(1, 1, ['.' * 14] * 7 + ['.......gG.....', '......gGh.....', '........th....', '.........th...', '..........th..', '...........th.', '............gG'],
              {'t': C(haft, 1), 'h': C(haft, 3), 'g': C(collar, 1), 'G': C(collar, 3)})
    return paint


def small_round(c):
    hoop, planks, boss = (ellipse(16, 16, 7.5, 7.5, r, r) for r in (6.9, 5.5, 2.3))
    c.fill(hoop, 'iron', 4 - lit(xx, yy, 7.5, 7.5, -5, 0, 6))
    c.fill(planks, 'timber', np.array([4, 3, 1])[(xx + 2) % 3] - ((xx + yy > 18) & ((xx + 2) % 3 < 2)))
    c.fill(boss & ~move(boss, 1, 1) | move(boss, 1, 1) & planks, 'timber', 1)
    c.fill(boss, 'iron', 5 - lit(xx, yy, 7.5, 7.5, -1, 2))


SMALL = {
    'last_word': small(GREATSWORD, dmw=('iron', 2), gG=('gilt', 1), rs=('wine', 1), nN=('gilt', 1)),
    'hildas_long_evening': small([
        'pp............',
        'vpp...........',
        '.uqp..........',
        '.uvqq.........',
        '..uvqo........',
        '...uroo.......',
        '....eroo......',
        '.....erow..gG.',
        '......erowgG..',
        '.......ergG...',
        '........gGt...',
        '.......gG.th..',
        '......gG...tN.',
        '............nN'], uvqp=('gloom', 1), erow=('ember', 2), gG=('keep', 1), th=('hide', 2), nN=('keep', 2)),
    'long_lancet': small(SPEAR, dmwl=('frost', 2), gG=('gilt', 2), rR=('red', 1), th=('timber', 2)),
    'long_watch': small([
        'w.............',
        '.wl...........',
        '.mwwl.........',
        '.dmwwl...w....',
        '..dmwwl.wl....',
        '..ddmwlwl.....',
        '....dmgG......',
        '....mdgGrR....',
        '...md..thRr...',
        '.......rthR...',
        '.......R.th...',
        '..........oh..',
        '...........oh.',
        '............th'], dmwl=('slate', 2), gG=('gilt', 1), rR=('red', 1), th=('boot', 1), o=('tan', 2)),
    'bell_clapper': small_mace('tarnish', (4, 5, 3, 1), 'boot', 'iron'),
    'morning_star': small([
        '.....g........',
        '.g...Y...g....',
        '..gYYYYYg.....',
        '..YYwwYYG.....',
        '..YwwwYYG.....',
        'gYYwwYYYGGg...',
        '..YYYYYGG.....',
        '..YYYYGGG.....',
        '..gGGGGGgi....',
        '.g...G..iIi...',
        '.....g...ibB..',
        '..........abB.',
        '...........abB',
        '............gG'], gGY=('gilt', 1), w=('ivory', 4), iI=('ivory', 1), abB=('woad', 0)),
    'letter_opener': small(RAPIER, mw=('silver', 2), oGg=('gilt', 1), rsR=('red', 0)),
    'thesis_defence': small(RAPIER, mw=('glacier', 3), oGg=('woad', 1), rsR=('ivory', 1)),
    'thousand_pardons': small([
        'w.............',
        '.w............',
        '..w...........',
        '...w..........',
        '...mw....gG...',
        '....mw..g..G..',
        '.....mw.g..GG.',
        '......mwgGG..G',
        '....gg.gGo...G',
        '...g..gGorR..G',
        '...G..Go.rsR.G',
        '....GG.G..rsGo',
        '...........oGG',
        '............oo'], mw=('silver', 3), oGg=('silver', 1), rsR=('lilac', 0)),
    'borrowed_scythe': small([r.replace('ttth', 'yyth') for r in SCYTHE], dmw=('blackiron', 2), gG=('ivory', 1), th=('jet', 1), y=('jet', 2)),
    'last_quarter': small([
        '...wwwwwww....',
        '.wwwmmmmwwww..',
        'gGdd....ddmww.',
        '.Gh.......dmww',
        '..th.......dmw',
        '...th......dmw',
        '....th....dmww',
        '.....th...mww.',
        '......thh.....',
        '.....ttth.....',
        '........th....',
        '.........th...',
        '..........th..',
        '...........th.'], dmw=('ivory', 2), gG=('silver', 1), th=('woad', 0)),
    'late_harvest': small([
        '...wwwwww.....',
        '.gwwmmmmwww...',
        'gGmmd..ddmww..',
        'vGh......dmww.',
        'vV.h......dmw.',
        '.vVth......dmw',
        '..v.th......dw',
        '.....tk......m',
        '......thh.....',
        '.....ttth.....',
        '........tk....',
        '.........th...',
        '..........tk..',
        '...........th.'], dmw=('wine', 1), gG=('moss', 1), vV=('regal', 2), th=('thatch', 2), k=('thatch', 1)),
    'poachers_crossbow': small(CROSSBOW, dmw=('iron', 1), gG=('moss', 2), tTh=('umber', 1), s=('canvas', 3)),
    'second_opinion': small([
        '......wwwww...',
        '....wwmmmmws..',
        '..wwmd.WWWs...',
        '..wmGgWMMs....',
        '.wmGGTh.s.....',
        '.wdgtThs......',
        'wm.Wt.tTh.....',
        'wm.WM.stTh....',
        'wmWM.s..tTh...',
        'wmW.s...ttTh..',
        'wms....g.ttTh.',
        '.s.....gg.ttTh',
        '...........ttT',
        '............tt'], dmw=('slate', 1), MW=('slate', 2), gG=('gilt', 1), tTh=('oxblood', 0), s=('canvas', 3)),
    'selas_round': small_round,
    'overdue_book': by_hand('''
..ppp....ppp..
.pPPPp..pPPPp.
bPPPPPppPPPPPb
bPhhPPddPPhhPb
bPPPPPddPPPPPb
bPhhhPddPhhhPb
bPPPPPddPPPPPb
bPhhPPddPPhhPb
bPPPPPddPPPPPb
BppPPPddPPPppb
BBBpppddpppbbB
.BBBBBrRBBBBB.
......rR......
......r.......''', plaster='.dhpP', wine='.Bb', red='.rR'),
    'distant_cousin': by_hand('''
555555555554
5RRRRRrrrrr3
5RRRRRrrrrr3
5RRRRRrrrrr3
5GGGGGGggggN
544444333332
544444333332
544444333332
.5444433332.
.5444433332.
..54443332..
...544332...
....5432....
.....52.....''', woad='.2345', wine='..rR', gilt='.NgG'),
}


def point_first(c, foot, ramp, mid, r=1.2):
    pole(c, tube([(foot, foot), (25, 25)], r), ramp, mid)


def last_word(c):
    blade(c, 0, 33, 4, .6, [C('iron', t) for t in (2, 3, 4, 5)], (6, 28, 1, [C('iron', t) for t in (3, 1, 1)]))
    for lug in ([(13, 11), (17, 9)], [(11, 13), (9, 17)]):  # the two small horns a greatsword has before its guard
        form(c, tube(lug, 1.1, .4), 'iron', 3)
    arm = [(17, 17), (21, 13), (25, 10)]
    for a in (arm, flip(arm)):
        form(c, tube(a, 1.1, .9), 'gilt', 2)
    form(c, disc(25, 10, 1.1) | disc(10, 25, 1.1), 'gilt', 2)
    grip(c, 34, 47, 1, 'wine', 1)
    form(c, disc(24.6, 24.6, 1.7), 'gilt', 2)


def hildas_long_evening(c):
    def f(s, d):
        d -= round(1.3 * np.sin(s / 2.9))  # as a flame goes
        w = min(3, s * .6)
        if not 0 <= s <= 33 or abs(d) > w:
            return None
        ramp, up = ('gloom', 1) if s < 13 + d else ('ember', 1)  # the last of the light, low in it
        return C(ramp, up + (3 if d > w - 1 else 2 if d >= 0 else 0 if d < 1 - w else 1))
    slant(c, f)
    arm = [(17, 17), (20, 13), (24, 12), (25, 9)]
    for a in (arm, flip(arm)):
        form(c, tube(a, 1.2, .7), 'keep', 2)
    grip(c, 34, 47, 1, 'hide', 3)
    form(c, disc(24.6, 24.6, 1.7), 'keep', 3)
    c.dot(24, 24, C('flame', 2))


def leaf(c, ramp, wings=False):
    point_first(c, 9, 'timber' if not wings else 'boot', 3)
    if wings:
        for a in ([(9, 9), (12, 7), (13, 3)], flip([(9, 9), (12, 7), (13, 3)])):
            form(c, tube(a, 1.1, .4), ramp, 3)
    m = across((0, 0), (6, 4), (13, 5), (18, 2.4), (21, 1), (21, -1), (18, -2.4), (13, -5), (6, -4))
    c.fill(m, ramp, 3)
    slant(c, lambda s, d: C(ramp, 2 if d < 0 else 4 if d > 1 else 1) if m[(s - d) // 2 + 1, (s + d) // 2 + 1] else None)
    c.fill(m & ~move(m, -1, 1), ramp, 5)


def tassel(c, ramp, first):
    for a, b, t in (((13, 13), (10, 20), 1), ((14, 14), (14, 21), 2), ((14, 13), (18, 19), 1), ((14, 12), (21, 15), 2)):
        c.fill(tube([a, b], 1, .5), ramp, first + t - 1)
        c.fill(tube([a, ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2)], .4), ramp, first + t)


def long_lancet(c):
    leaf(c, 'frost')
    tassel(c, 'red', 1)
    bar(c, 21, 25, 3, [C('gilt', t) for t in (3, 2, 3, 2, 1)])
    for s in (36, 40, 44):  # linen, wound for a clean hold
        slant(c, lambda q, d: C('plaster', 4 - (d < 0) - (q > s)) if s <= q <= s + 1 and abs(d) <= 2 else None)


def long_watch(c):
    leaf(c, 'slate', True)
    tassel(c, 'red', 1)
    bar(c, 21, 25, 3, [C('gilt', t) for t in (3, 2, 1, 2, 1)])
    c.fill(tube([(20, 20), (23, 23)], .9), 'tan', 3)  # worn pale where they leaned
    c.fill(tube([(20.5, 19.5), (23, 22)], .3), 'tan', 4)


def bell_clapper(c):
    point_first(c, 13, 'boot', 2, 1.5)
    flanges(c, 25, 11.4, 'tarnish', (4, 5, 3, 1))
    bar(c, 25, 28, 4, [C('iron', t) for t in (4, 3, 2, 1)])
    for x, y in ((8, 5), (13, 6), (6, 12)):  # the green of old bronze
        dots(c, C('deepish', 3), (x, y), (x + 1, y), (x, y + 1))
    form(c, disc(23.6, 23.6, 2.6) & ~disc(23.6, 23.6, .7), 'iron', 2)  # the eye it hung by


def morning_star(c):
    point_first(c, 13, 'woad', 1, 1.5)
    yy_, xx_ = np.mgrid[0:28, 0:28]
    x, y = xx_ - 10, yy_ - 10
    turn, far = np.arctan2(y, x), np.hypot(x, y)
    ray = np.abs((turn / (np.pi / 4)) % 1 * 2 - 1)  # 1 along a ray, 0 between two
    m = (far <= 4.4 + 5.2 * ray ** 1.6) & FRAME
    half = ((turn / (np.pi / 4)) % 1) < .5
    c.fill(m, 'gilt', np.where(half, 3, 2) - (x + y > 7) + (x + y < -6))
    core = disc(10, 10, 3.6)
    form(c, core, 'gilt', 3)
    c.fill(disc(9.4, 9.4, 1.8), 'ivory', 4)
    bar(c, 28, 31, 3, [C('ivory', t) for t in (4, 3, 2, 1)])
    form(c, disc(24.4, 24.4, 1.8), 'gilt', 2)


def hilt(c, ramp, mid, bow, shell=3.2):
    """A rapier's: a shell before the hand, a bar, and the bow round the knuckles."""
    form(c, tube(curve(*bow)[::6], .9, .7), ramp, mid)
    form(c, tube([(20, 12), (12, 20)], .8), ramp, mid)
    form(c, disc(20.4, 11.6, 1.2) | disc(11.6, 20.4, 1.2), ramp, mid)
    form(c, across((29, -shell * 2), (29, shell * 2), (33, shell * 1.2), (33, -shell * 1.2)), ramp, mid)


BOW = [(20, 12), (24, 13), (26, 18), (25, 24)]


def letter_opener(c):
    blade(c, 0, 30, 1, 1, [C('silver', t) for t in (1, 2, 4, 4)])
    grip(c, 34, 46, 1, 'red', 0)
    hilt(c, 'gilt', 2, BOW)
    form(c, disc(24.4, 24.4, 2), 'gilt', 2)
    c.map(8, 21, ['.rr.', 'rRRr', 'rRrr', '.rr.'], T(rR=('red', 1)))  # a seal, still on its ribbon
    c.line(12, 20, 11, 21, C('red', 1))


def thesis_defence(c):
    blade(c, 0, 30, 1, 1, [C('glacier', t) for t in (2, 3, 5, 5)])
    plume = shape(*curve((25, 25), (27, 20), (25, 14), (20, 9), (22, 15), (23, 20), (25, 25)))
    form(c, plume, 'ivory', 3)  # the pen it was written with, bent round the knuckles
    c.line(21, 11, 24, 17, C('ivory', 1))
    grip(c, 34, 46, 1, 'umber', 2)
    form(c, across((28, -8), (28, 8), (33, 5), (33, -5)), 'woad', 2)
    c.fill(across((29, -6), (29, 6), (30, 6), (30, -6)), 'woad', 4)
    form(c, disc(11, 19, 1.1), 'gilt', 2)
    form(c, disc(24.4, 24.4, 1.7), 'gilt', 2)


def thousand_pardons(c):
    blade(c, 0, 30, 1, 1, [C('silver', t) for t in (2, 3, 4, 4)])
    grip(c, 34, 46, 1, 'lilac', 0)
    form(c, disc(20, 11.6, 3.4) & ~disc(20, 11.6, 2), 'silver', 2)
    form(c, tube(curve((15, 17), (11, 20), (8, 19), (8.4, 16), (10.4, 17))[::6], .8, .5), 'silver', 2)
    form(c, tube(curve(*BOW)[::6], .8, .6), 'silver', 2)
    form(c, tube(curve((21, 15), (23, 18), (24, 22))[::6], .6), 'silver', 1, 1, 0)
    form(c, across((29, -4), (29, 4), (33, 3), (33, -3)), 'silver', 2)
    c.fill(disc(16.4, 16.4, .9), 'petal', 3)
    form(c, disc(24.6, 24.6, 1.7), 'silver', 2)


def reaper(c, ramp, haft, mid, collar, sickle):
    pole(c, tube([(4, 5), (24, 25)], 1.3), haft, mid)
    form(c, tube([(15, 18), (12, 19)], 1.1), haft, mid)
    m = shape(*curve(*sickle))
    c.fill(m, ramp, 3)
    c.fill(m & ~move(m, 0, 2), ramp, 4)
    c.fill(m & ~move(m, 0, 1), ramp, 5 if ramp not in ('blackiron', 'wine', 'ivory') else 4)
    c.fill(m & ~move(m, 0, -1) & ~move(m, -1, 0), ramp, 2)
    form(c, tube([(3, 4), (6, 7)], 1.7), collar, 2)


SICKLE = [(2, 4), (6, 1.4), (13, 1), (19, 3.4), (23.6, 9), (26, 17), (21, 10.6), (16, 7.4), (10, 6.6), (5, 7.4), (2, 4)]


def borrowed_scythe(c):
    reaper(c, 'blackiron', 'jet', 2, 'ivory', SICKLE)
    c.map(7, 19, ['..oo', '.ow.', 'wwww', 'wnnw', 'wwww', 'wnww', 'wwwo'], T(ow=('ivory', 3), n=('ivory', 1)))  # a cloakroom's ticket: it is to be given back


def last_quarter(c):
    reaper(c, 'ivory', 'woad', 1, 'silver', [(2, 4), (7, 1), (15, 1), (22, 4.6), (26, 12), (25, 19), (19, 22), (22, 17), (21, 12), (16, 8), (9, 7), (4, 8), (2, 4)])
    for x, y in ((11, 13), (18, 20)):
        dots(c, C('ivory', 4), (x, y))


def late_harvest(c):
    reaper(c, 'wine', 'thatch', 3, 'moss', SICKLE)
    for n in (13, 16, 19, 22):  # it keeps count
        dots(c, C('thatch', 0), (n, n), (n, n + 1))
    for x, y in ((4, 11), (7, 11), (5.5, 13.6)):
        form(c, disc(x, y, 1.6), 'regal', 3)
    form(c, tube([(3, 8.6), (7, 8.6)], .8), 'moss', 3)


def bowed(c, ramp, half, mid):
    m = tube(curve(*half, *flip(half)[::-1][1:])[::6], 1.3)
    form(c, m, ramp, mid)


def tiller(c, ramp, wrap):
    """The stock, its butt the thick end, and the catch under it."""
    pole(c, tube([(4, 4), (18, 18)], 1.4) | tube([(18, 18), (24, 24)], 1.6, 2.4), ramp, 2)
    form(c, tube([(16, 19), (15, 22), (18, 23)], .6), 'iron', 2)
    slant(c, lambda s, d: C(wrap, 1 + (d >= 0) + (s % 2)) if 5 <= s <= 9 and abs(d) <= 3 else None)


def poachers_crossbow(c):
    c.line(23, 4, 4, 23, C('canvas', 3))
    bowed(c, 'iron', [(24, 4), (17, 2), (10, 3), (5, 5)], 3)
    tiller(c, 'umber', 'moss')
    form(c, disc(13.4, 13.4, 1.3), 'iron', 3)
    dots(c, C('moss', 3), (22, 21), (21, 22), (23, 21))


def second_opinion(c):
    bowed(c, 'slate', [(25, 10), (20, 8), (15, 8.6), (11, 11)], 2)
    c.line(23, 3, 3, 23, C('canvas', 4))
    bowed(c, 'slate', [(24, 3), (17, 1.8), (9, 2.6), (4, 4)], 3)
    tiller(c, 'oxblood', 'gilt')
    form(c, disc(13.4, 13.4, 1.3), 'gilt', 2)


def selas_round(c):
    yy_, xx_ = np.mgrid[0:28, 0:28]
    hoop, planks = disc(13.5, 13.5, 12.6), disc(13.5, 13.5, 10.4)
    form(c, hoop, 'iron', 3)
    c.fill(planks, 'timber', np.array([4, 3, 3, 3, 1])[(xx_ + 1) % 5] - ((xx_ + yy_ > 33) & ((xx_ + 1) % 5 < 4)))
    c.fill(planks & ~move(planks, 1, 1), 'timber', 1)
    dots(c, C('timber', 2), (7, 9), (7, 10), (11, 20), (11, 21), (17, 6), (22, 15), (22, 16))
    c.fill(disc(19, 19.4, 3.4) & ~disc(19, 19.4, 2.5) & planks, 'timber', 2)  # a mug stood there
    form(c, disc(13.5, 13, 4.2), 'iron', 3)
    form(c, disc(13, 12.4, 2), 'iron', 4)
    for k in range(8):
        a = np.pi * (k + .5) / 4
        dots(c, C('iron', 5), (round(13.5 + 11.4 * np.cos(a)), round(13.5 + 11.4 * np.sin(a))))


def overdue_book(c):
    boards = shape((1, 6), (12, 7), (14, 9), (16, 7), (27, 6), (27, 23), (16, 24), (14, 26), (12, 24), (1, 23))
    form(c, boards, 'wine', 2)
    for page in (shape(*curve((3, 5), (8, 3), (14, 7)), (14, 24), *curve((14, 23.6), (8, 20), (3, 21))), shape(*curve((14, 7), (20, 3), (25, 5)), (25, 21), *curve((25, 21), (20, 20), (14, 23.6)))):
        c.fill(page, 'plaster', 4)
        c.fill(page & ~move(page, 0, 1), 'plaster', 5)
        c.fill(page & ~move(page, 0, -2), 'plaster', 2)
    c.line(13, 7, 13, 23, C('plaster', 1))
    c.line(14, 7, 14, 23, C('plaster', 2))
    for y in (8, 11, 14, 17):
        c.line(5, y, 10, y + 1, C('plaster', 2))
    for y in (14, 17):
        c.line(17, y + 1, 22, y, C('plaster', 2))
    c.map(17, 6, ['oooooo.', 'orr.rro', 'o.rr..o', '.oooooo'], T(o=('red', 1), r=('red', 2)))  # the library's stamp
    form(c, tube([(12, 22), (12.6, 26)], .8), 'red', 2)


def distant_cousin(c):
    m = shape(*curve((2, 2), (13, 1), (25, 2)), *curve((25, 12), (22, 19), (13.5, 27)), *curve((13.5, 27), (5, 19), (2, 12)))
    form(c, m, 'silver', 3)
    inner = m & move(m, 2, 0) & move(m, -2, 0) & move(m, 0, 2) & move(m, 0, -2)
    yy_, xx_ = np.mgrid[0:28, 0:28]
    c.fill(inner, 'woad', np.where(xx_ < 14, 3, 2))
    c.fill(inner & ~move(inner, 1, 0) & (yy_ > 11), 'woad', 4)
    c.fill(inner & (yy_ < 10), 'red', np.where(xx_ < 14, 2, 1))
    c.fill(inner & (yy_ < 5), 'red', np.where(xx_ < 14, 3, 2))
    c.fill(inner & (yy_ >= 10) & (yy_ < 13), 'gilt', np.where(yy_ == 10, 4, np.where(yy_ == 11, 3, 2)))
    c.fill(inner & (yy_ == 13), 'woad', 1)
    for x, y in ((6, 6), (13, 6), (20, 6)):  # three knots: whose, nobody knows
        c.map(x, y - 1, ['yY', 'xy'], T(xyY=('gilt', 2)))


LARGE = {n: globals()[n] for n in SMALL}
