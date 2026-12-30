"""What lies on the ground to be picked up, and what is left where a fire has been. things.py packs them.
A find is as big as it is: a handful, half a cell at most, never its icon out of the pack."""
from things_shapes import *
from things_village import grain, wheel, basket
from ruins import fallen

LEAF = dict(leaf='0123456')


def little(rows, foot=None, **ramps):
    """A small thing from its rows."""
    c, yy, xx = canvas(len(rows[0]) + 6, len(rows) + 6)
    c.map(3, 3, rows, key(**ramps))
    ink(c)
    return done(c, 3 + (len(rows[0]) - 1) / 2 if foot is None else 3 + foot)


# ------------------------------------------------------------------ what grows wild, a kind to each country

HERB = '''
..ww....
.wwyw.5.
..ww.543
.5.3.43.
.543.3..
5432432.
.33.432.
..3332..
...22...'''.split()

REED = '''
......Bb.
......Bb.
.Bb...Bb.
.Bb...Bb.
.Bb....g.
..g.h..g.
h.g.h.hg.
.hg.ghgh.
..GgGgGg.'''.split()

SHARD = '''
...4....
..54....
..543...
.5yf3.4.
.5yf3.43
.5yf2433
.5ff2432
c5f32322
.c2221cc'''.split()

ROOT = '''
......4.
.443.43.
44332432
43.33332
32..4322
3..4322.
2.43.32.
.dd..dd.'''.split()

MOSS = '''
....m...
..mMm.m.
.mMMMMm.
mMMNMMMN
MMNMMNMN
sMNssMNS
SsSssSSS
.SSSSSS.'''.split()

GLASS = '''
...554..
..55443.
.554443.
.54443..
.4433.54
......43'''.split()

ORE = '''
...43...
..43321.
.4332221
.332r211
4321rR11
321143s1
.1113210'''.split()

STEEL = '''
......5.
.....55.
.h..554.
..h554r.
...h4r..
..oRh...
.oO..h..
oO......'''.split()

LILY = '''
...w....
.w.wW.w.
.wWwWwW.
..wWyW..
...Wy...
.g..g.g.
..gGgG..'''.split()


def wild():
    return dict(
        forest_herb=little(HERB, plaster='.....w', amber='....y', **LEAF),
        marsh_reed=little(REED, umber='..bB', leaf='..Ggh'),
        ember_shard=little(SHARD, ember='..2345', flame='..fy', cinder='.1c'),
        deep_root=little(ROOT, umber='.1234', soil='..d'),
        grave_moss=little(MOSS, moss='..NMm', stone='..Ss'),
        sea_glass=little(GLASS, water='...345'),
        blackiron_ore=little(ORE, blackiron='01234', rust='..Rr', silver='...s'),
        old_steel=little(STEEL, stone='....45', rust='..Rr', cocoa='.Oo', umber='..h'),
        frost_lily=little(LILY, rime='....W.w', amber='....y', pine='..Gg'))


# ------------------------------------------------------------------ what somebody leaves under a mended lamp

APPLE = '''
....s.g.
...sGG..
.334332.
33443322
33333322
32333221
.223221.
..2.11..'''.split()

LOAF = '''
..3443..
.434434.
43w33w32
3w33w332
33333321
.222211.'''.split()

PHIAL = '''
..cC..
..cC..
.wGGg.
..wg..
.wrRg.
wrrRRg
wrRRRg
wRRRdg
.gggg.'''.split()

BOOT = '''
.4433...
.4332...
..332...
.4332...
.433l2..
.4333l32
.43322332
11.111111'''.split()


def cheese():
    """A wedge gone, and nobody saw who."""
    c, yy, xx = canvas(16, 14)
    top = ellipse(14, 16, 7, 6, 4.6, 2.4)
    body = (np.abs(xx - 7) < 4.8) & (yy >= 6) & (yy <= 8 + 2 * np.sqrt(np.clip(1 - ((xx - 7) / 4.8) ** 2, 0, 1)))
    c.fill(body, 'amber', 2); c.fill(body & (xx < 6), 'amber', 3); c.fill(top, 'straw', 3); c.fill(top & (xx + 2 * yy < 17), 'straw', 4)
    gone = poly(14, 16, [(7, 6), (13, 5), (12, 12), (8, 12)])
    c.fill(gone & (body | top), 'straw', 2)
    c.c[gone & (yy < 6)] = -1
    c.dot(9, 8, C('straw', 1)); c.dot(10, 8, C('straw', 1))
    ink(c)
    return done(c, 7)


def left():
    return dict(
        apple=little(APPLE, ember='.1234', umber='.s', leaf='...Gg'),
        bread=little(LOAF, tan='.1234', plaster='...w'),
        cheese_wheel=cheese(),
        potion_hp=little(PHIAL, hide='...Cc', slate='...gGw', wine='.dRr'),
        old_boot=little(BOOT, boot='.1234', drift='...l'))


# ------------------------------------------------------------------ what a letter sends one to look for

COMB = '''
...55554....
.555454443..
55545454433.
5444444443g.
5.4.4.4.4.g.
5.4.4.4.4g3.
4.4.4.4.g.3.
4.3...3.gG..
3...3...3.G.'''.split()


def tin():
    """The paint has gone at its corners; it was somebody's best."""
    c, yy, xx = canvas(20, 16)
    c.rect(4, 6, 14, 12, C('woad', 1)); c.rect(4, 6, 5, 12, C('woad', 2)); c.rect(14, 6, 14, 12, C('woad', 0))
    c.rect(3, 4, 15, 6, C('woad', 2)); c.rect(4, 3, 14, 3, C('woad', 3)); c.rect(3, 6, 15, 6, C('woad', 0))
    c.map(7, 8, ['wwww', 'wuuw', '.ww.'], {'w': C(P, 3), 'u': C('umber', 2)})
    for x, y, n in ((4, 11, 2), (13, 7, 1), (11, 4, 2), (3, 5, 1)):
        c.rect(x, y, x + n, y, C('rust', 3)); c.rect(x, y + 1, x + n - 1, y + 1, C('rust', 2))
    ink(c)
    return done(c, 9)


def lens():
    """As thick as a loaf, in what is left of its brass."""
    c, yy, xx = canvas(20, 20)
    ring, glass = ellipse(20, 20, 9, 9, 6.6, 6.6), ellipse(20, 20, 9, 9, 4.7, 4.7)
    c.fill(ring, 'gilt', np.select([xx + yy < 13, xx + yy < 20], [3, 2], 1))
    c.fill(glass, 'ice', np.select([xx + yy < 14, xx + yy < 20], [2, 3], 4))
    c.fill(glass & (np.abs(xx + yy - 15) < 1.2) & (xx < 10), 'ice', 5)
    c.fill(ellipse(20, 20, 9.4, 9.6, 2, 2), 'ice', 4)
    for a in (30, 150, 270):
        c.dot(int(round(9 + 5.7 * np.cos(np.radians(a)))), int(round(9 - 5.7 * np.sin(np.radians(a)))), C('gilt', 0))
    ink(c)
    return done(c, 9)


BLACK_LILY = '''
......c......
..c..cdc..c..
..dc.ded.cd..
c..dcdedcd..c
ddccdeYedccdd
.cdeedYdeedc.
..ccdedeccc..
.cdc.ded.cdc.
c....cdc....c
......c......'''.split()                                      # wide as a plate, and clear: one sees the dark of the lake through it


def jar():
    """A pickling jar, a cloth tied over it, and what glares out."""
    c, yy, xx = canvas(18, 20)
    glass = ((np.abs(xx - 8) < 4.6) & (yy > 6) & (yy < 15)) | ((np.abs(xx - 8) < 3.6) & (yy > 5) & (yy < 16))
    c.fill(glass, 'water', 1); c.fill(glass & (yy > 12), 'water', 0)
    glow = np.hypot(xx - 8, yy - 10)
    c.fill(glass & (glow < 3.6), 'water', 3); c.fill(glow < 2.4, 'water', 4); c.fill(ellipse(20, 18, 8, 10, 1.6, 1.9), 'water', 5)
    c.fill(glass & (xx < 5), 'ice', 3); c.rect(5, 7, 5, 9, C('ice', 5)); c.fill(glass & (xx > 11), 'slate', 3)
    c.map(4, 2, ['.55544.', '5554443', '.sssss.', '4.43.3.'], {'5': C('drift', 5), '4': C('drift', 4), '3': C('drift', 3), 's': C('umber', 1)})
    ink(c)
    return done(c, 8)


CANARY = '''
.....iii.....
.....i.i.....
...IIIIIij...
..I..I..i.j..
.I..LLYz...j.
.I.ooWYYz..j.
.I..LYYYzz.j.
.I..YYYYzz.j.
.I..zYYzzo.j.
.I...rr..z.j.
.IIIIIIIiijj.
.iijjjjjjjjj.'''.split()


def canary():
    """Three days in a cage under a fall of rock, and she is not frightened: she is cross."""
    c, yy, xx = canvas(19, 18)
    c.fill((xx >= 5) & (xx <= 14) & (yy >= 6) & (yy <= 13), 'ink', 1)
    c.map(3, 3, CANARY, {**key(stone='.jiI'), 'y': C('flame', 3), 'Y': C('flame', 3), 'L': C('flame', 4), 'z': C('flame', 2), 'W': INK, 'o': C('flame', 0), 'r': C('flame', 0)})
    for x in (7, 11):  # the bars before her
        for y in range(7, 13):
            if not (x == 7 and y in (7, 8)):
                c.dot(x, y, C(S, 2))
    ink(c)
    return done(c, 9)


def rolling(turn):
    """Bram's: a whole wheel but for the wedge he couldn't leave alone, which is how one sees it roll."""
    c, yy, xx = canvas(23, 23)
    x, y = xx - 11, yy - 11
    r, a = np.hypot(x, y), np.mod(np.arctan2(y, x) - turn, 2 * np.pi)
    lit = (-x - y) / 13
    wedge = np.minimum(a, 2 * np.pi - a) < .52
    face, rind = r <= 7.3, (r > 7.3) & (r <= 9.4)
    c.fill(face & ~wedge, 'flame', 2 + (lit > -.45) + (lit > .62))
    c.fill(rind & ~wedge, 'thatch', 2 + (lit > -.6) + (lit > .1) + (lit > .6))
    for far, at, big in ((4.6, 1.1, 1.3), (3.2, 2.5, .9), (5.3, 3.3, 1.5), (3.4, 4.6, 1.2), (5.7, 5.3, .9)):
        hole = np.hypot(x - far * np.cos(at + turn), y - far * np.sin(at + turn)) < big
        c.fill(hole & face & ~wedge, 'thatch', 2)
    ink(c)
    return c


def sought():
    return dict(canary=canary(), mermaid_comb=little(COMB, plaster='...345', moss='...Gg'), biscuit_tin=tin(), lighthouse_lens=lens(), tomas_basket=basket('mushrooms'), black_ice_lily=little(BLACK_LILY, slate='.cd.e', ice='.....Y'), wisp_jar=jar())


# ------------------------------------------------------------------ what the fire left

def chip(c, pts, ramp, t):
    """A stone with corners: its top in the light, its right side not."""
    m = poly(c.h, c.w, pts)
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    mid, top = np.mean([x for x, _ in pts]), min(y for _, y in pts)
    c.fill(m, ramp, t); c.fill(m & (xx > mid + 1), ramp, t - 1); c.fill(m & ~move(m, 0, 1), ramp, t + 1); c.fill(m & ~move(m, 0, -1) & (yy > top + 2), ramp, t - 2)


def ash_stones(n):
    """What the dragon pushed off his bed: a stone, a pair, a chip."""
    c, yy, xx = canvas(26, 18)
    for pts, t in ([([(5, 12), (5, 8), (9, 4), (13, 6), (14, 12)], 3)], [([(4, 12), (5, 7), (8, 6), (11, 9), (11, 12)], 3), ([(12, 13), (13, 9), (16, 8), (18, 11), (18, 13)], 2)], [([(5, 12), (6, 9), (9, 8), (11, 12)], 3)])[n]:
        lay(c, chip, pts, 'ash', t)
    return done(c, 9)


def charred_heap():
    """What was raked out of the houses, thrown together to be carted off: beam ends in their ash, the rake left standing in it."""
    c, yy, xx = canvas(54, 46)
    g = 38
    mound = ellipse(46, 54, 25, g, 22, 9) & (yy <= g) | ellipse(46, 54, 25, g, 23, 3.4)
    wander = noise(46, 54, 9, 5, 4)
    c.fill(mound, 'ashfield', np.select([(xx - 25) / 22 + (yy - g) / 9 + (wander - .5) * 1.2 < -.95, xx + wander * 12 > 40], [3, 1], 2))
    lay(c, lambda n: (n.line(45, 34, 38, 8, C(T, 2)), n.line(44, 34, 37, 8, C(T, 4)), n.line(31, 9, 43, 5, C(S, 3)), n.line(31, 10, 43, 6, C(S, 1)), [n.line(x, 9 - (x - 31) // 3 - 3, x, 9 - (x - 31) // 3 - 1, C(S, 2)) for x in (31, 34, 37, 40, 43)]))
    for x0, y0, x1, y1, seed, wide in ((8, 33, 27, 17, 2, 5), (44, 30, 20, 21, 7, 5), (13, 21, 33, 32, 4, 6), (4, 35, 25, 33, 9, 5), (30, 25, 47, 35, 12, 5)):
        lay(c, fallen, x0, y0, x1, y1, seed, wide, 0)
    c.fill(mound & (yy > g - 2 - wander * 4) & ~move(mound, 0, -3), 'ashfield', 3)
    return done(c, 25)


KETTLE = '''
....3332...
...3...2...
...3.4.2...
.5..543....
.45554433..
..45444332.
...5444332.
...4443322.'''.split()


def saved():
    """What there was time to carry out, set in a row on the grass for whoever comes for it: a rug rolled and tied, a clock given
    the chair, and the kettle, which came in the cradle."""
    from furniture import chair
    c, yy, xx = canvas(60, 46)
    g = 38

    def rug(n):
        across = (xx - 4 - (yy - 12) // 7) / 8
        roll = (across >= 0) & (across <= 1) & (yy >= 12) & (yy <= g)
        n.fill(roll, 'wine', np.select([across < .2, across < .6, across < .85], [4, 3, 2], 1))
        for y, ramp, t in ((16, 'gilt', 3), (18, 'gilt', 3), (24, 'plaster', 4), (31, 'plaster', 4), (34, 'gilt', 3), (36, 'gilt', 3)):
            n.fill(roll & (yy == y), ramp, np.where(across < .6, t, t - 1))
        for x, y in ((7, 20), (8, 26)):
            n.map(x, y, ['.a.', 'aba', '.a.'], {'a': C('gilt', 3), 'b': C('wine', 5)})
        n.fill(ellipse(46, 60, 8, 12, 4.4, 2), 'wine', 5); n.fill(ellipse(46, 60, 8.4, 12.2, 2.6, 1), 'wine', 2); n.dot(8, 12, C('wine', 4))

    def clock(n):
        solid(n, (np.abs(xx - 25) <= 3) & (yy >= 16) & (yy <= 24) | ellipse(46, 60, 25, 16.4, 3.6, 3.6), 'cocoa', 3, 1)
        n.rect(20, 25, 30, 26, C('cocoa', 2)); n.rect(20, 25, 29, 25, C('cocoa', 4))
        n.fill(ellipse(46, 60, 25, 17, 2.5, 2.5), 'plaster', 5)
        n.line(25, 17, 25, 15, INK); n.dot(26, 17, INK)
        n.rect(24, 22, 26, 22, C('gilt', 4)); n.dot(25, 23, C('gilt', 3))

    def cradle(n):
        rod(n, arc(44, 12, 26, 238, 302), .8, T, 2)
        solid(n, poly(46, 60, [(33, 24), (55, 24), (52, 35), (36, 35)]), T, 3, 1)
        for x in (39, 44, 49):
            n.line(x, 27, x, 34, C(T, 2))
        solid(n, poly(46, 60, [(45, 13), (53, 11), (57, 16), (56, 25), (45, 25)]), T, 4, 2)
        n.fill(poly(46, 60, [(45, 15), (50, 14), (53, 18), (53, 25), (45, 25)]), T, 0)
        n.fill(poly(46, 60, [(46, 21), (51, 20), (53, 23), (46, 25)]), 'plaster', 4)

    def quilt(n):
        n.fill(poly(46, 60, [(32, 23), (45, 22), (51, 24), (50, 29), (32, 28)]), 'plaster', 4)
        cloth = n.a
        n.fill(cloth & ((xx // 4 + yy // 3) % 2 == 0), 'blue', 3)
        n.fill(cloth & (yy >= 27), 'plaster', 3); n.fill(cloth & ~move(cloth, 0, 1), 'plaster', 5)

    lay(c, rug)
    c.put(chair('front')[0], 14, g - 26)
    lay(c, clock)
    lay(c, cradle)
    lay(c, quilt)
    lay(c, lambda n: n.map(33, 15, KETTLE, key(oldcopper='012345')))
    return done(c, 30)


# ------------------------------------------------------------------ what a road and an oak keep

def spyglass():
    """On the mountain road, over the drop. Whoever set it there left it on Saltmere's light, and a rag round its joint."""
    c, yy, xx = canvas(40, 36)
    g = 31
    for x, y, t in ((20, g - 3, 2), (11, g, 4), (28, g, 3)):
        lay(c, rod, [(19, 14), (x, y)], 1, T, t)
        c.rect(int(x) - 1, y, int(x), y + 1, C(S, 2))
    lay(c, lambda n: (n.rect(15, 21, 23, 21, C(T, 2)), n.dot(15, 21, C(T, 4))))
    lay(c, lambda n: solid(n, poly(36, 40, [(17, 11), (21, 12), (21, 16), (17, 16)]), S, 3, 2))
    for draw in ([(23, 11), (32, 14), (31, 17), (22, 14)], [(14, 7), (24, 10), (23, 15), (13, 13)], [(4, 3), (15, 6), (13, 14), (2, 11)]):
        lay(c, lambda n: solid(n, poly(36, 40, draw), 'gilt', 2, 1))
    for x0, y0, x1, y1 in ((5, 4, 13, 6), (15, 8, 22, 10), (24, 12, 30, 14)):
        c.line(x0, y0, x1, y1, C('gilt', 4))
    c.line(12, 6, 10, 13, C('gilt', 1)); c.line(31, 14, 30, 17, C(T, 1))
    lay(c, lambda n: n.map(22, 9, ['.rR', '.rR', 'rR.', 'rR.', 'rR.', 'x..', 'x..'], {'R': C('red', 3), 'r': C('red', 2), 'x': C('red', 1)}))
    lay(c, lambda n: (solid(n, poly(36, 40, [(3, 2), (5, 3), (3, 12), (1, 11)]), 'gilt', 3, 1), n.line(3, 4, 2, 10, C('water', 4)), n.dot(3, 4, C('water', 5))))
    return done(c, 19)


OAK_DOOR = '''
...eEe...
.eEhhhEe.
.EhmhMlE.
eEhmhMlEe
EehmhMleE
E.hmhYl.E
E.hmhMl.E
E.hmhMl.E
sSSSSSSSs
.ttttttt.'''.split()


def oak_door():
    """In the roots of Bertil's oak, a hand high. Somebody has swept its step."""
    c, yy, xx = canvas(15, 16)
    c.map(3, 3, OAK_DOOR, {**key(timber='.eE'), **key(pine='.lmMh'), 'Y': C('gilt', 3), 's': C(S, 3), 'S': C(S, 4), 't': C(S, 2)})
    ink(c)
    return done(c, 7)


# ------------------------------------------------------------------ one of a kind, found by looking (icons_uniques.py)

STONE_SWORD = '''
.......U.....
......gUg....
.......U.....
....yggGggy..
.......G.....
......Lls....
......Lls....
......Lls....
......Lls....
...554Lls3...
..5554LlsD3..
.55444DDD433.
.544mm443332.
55mMm4433332.
54mm44433m322
.4443m333mM2.
..tTt332tT2..'''.split()

HELD_OUT = '''
.ww.........ww.
wWwv.......wWwv
wWwvw.....wwWwv
wwwvw.....wwwvv
.RrR.......RrR.
.rRr.......rRr.
..t.........t..
...t..sSs..t...
...tsSSSSSst...
..sSSSSoSSSSs..
.ssSSSSSOOSsss.'''.split()


def uniques():
    return {
        'pulled_stone': little(STONE_SWORD, stone='.D2345', moss='...mM', silver='..slL', gilt='..gGy', umber='..U', grass='..tT'),
        'snowmans_mittens': little(HELD_OUT, frostfur='..vwW', red='..rR', snow='...sS', flame='.oO', umber='..t'),
    }


def pieces():
    p = {'find_' + name: piece for name, piece in {**wild(), **left(), **sought(), **uniques()}.items()}
    p['spyglass'], p['oak_door'] = spyglass(), oak_door()
    p['charred_heap'], p['saved'] = charred_heap(), saved()
    p['cheese'] = done([rolling(n * np.pi / 4) for n in range(8)], 11)
    for n in range(3):
        p['ash_stone_%d' % (n + 1)] = ash_stones(n)
    return p
