"""What lies on the ground to be picked up, what a band leaves round its fire, and what is left where one burnt. things.py packs them.
A find is as big as it is: a handful, half a cell at most, never its icon out of the pack."""
from things_shapes import *
from things_village import grain, wheel, basket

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
...B.....
.h.B..B..
.hhb..B.h
.ghbh.bhg
hgGgghbgG
.gGghgggG
.GggGghG.
..GghGG..
...GgG...'''.split()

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
        marsh_reed=little(REED, umber='..bB', khaki='..Gg.h'),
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


def sought():
    return dict(mermaid_comb=little(COMB, plaster='...345', moss='...Gg'), biscuit_tin=tin(), lighthouse_lens=lens(), tomas_basket=basket('mushrooms'), black_ice_lily=little(BLACK_LILY, slate='.cd.e', ice='.....Y'), wisp_jar=jar())


# ------------------------------------------------------------------ a band's night: its fire, a bed, a log

def camp_fire():
    """A ring of whatever stones were near, black inside; the ash of more than one night. The flame stands on x 8, y 12 of its cell."""
    c, yy, xx = canvas(28, 24)
    cx, cy = 13.5, 14
    c.fill(ellipse(24, 28, cx, cy, 6.6, 3.2), 'cinder', 2); c.fill(ellipse(24, 28, cx - .5, cy, 4.8, 2.1), 'cinder', 3); c.fill(ellipse(24, 28, cx - 1, cy - .3, 3, 1.1), 'cinder', 4)
    round_it = [(100, 1.9, 1.5, 3), (62, 2.2, 1.7, 2), (138, 2.4, 1.8, 3), (20, 2.3, 1.9, 2), (176, 2.4, 2, 4), (-22, 2.5, 2, 2), (212, 2.6, 2.1, 4), (-62, 2.7, 2.1, 2), (246, 2.4, 1.8, 3), (-90, 2, 1.6, 3)]
    for a, rx, ry, t in round_it[:5]:
        x, y = cx + 7 * np.cos(np.radians(a)), cy - 3.7 * np.sin(np.radians(a))
        lay(c, ball, x, y, rx, ry, S, (t + 1, t, t - 1, max(0, t - 2)))
        c.dot(int(round(x)), int(round(y + ry - .5)), C('cinder', 1))      # soot, on the side it looks at the fire
    lay(c, rod, [(8, 15.2), (16.5, 12.4)], .9, 'cocoa', 1); lay(c, rod, [(11, 11.8), (18.6, 15)], .9, 'cocoa', 1)
    c.rect(15, 12, 16, 12, C('ember', 4)); c.rect(17, 14, 18, 14, C('ember', 3))   # their ends still hold it
    for a, rx, ry, t in round_it[5:]:
        x, y = cx + 7 * np.cos(np.radians(a)), cy - 3.7 * np.sin(np.radians(a))
        lay(c, ball, x, y, rx, ry, S, (t + 1, t, t - 1, max(0, t - 2)))
    ink(c)
    return done(c, 13.5)


def bedroll():
    """A blanket somebody got up from, and a sack of straw for a pillow."""
    c, yy, xx = canvas(28, 20)
    bed = (xx >= 10) & (xx <= 21) & (yy >= 6 + (xx > 17)) & (yy <= 14 - (xx < 12))
    c.fill(bed, 'woad', 1); c.fill(bed & (yy < 8 + (xx > 17)), 'woad', 2); c.fill(bed & (yy > 12), 'woad', 0)
    c.fill(bed & (xx < 13), 'drift', 4); c.fill(bed & (xx == 12), 'drift', 3); c.fill(bed & (xx < 13) & (yy > 11), 'drift', 2)   # turned down: its worn side
    for x in (17, 19):                                        # two stripes, once white
        c.fill(bed & (xx == x), 'drift', 4); c.fill(bed & (xx == x) & (yy > 12), 'drift', 2)
    c.line(13, 11, 16, 9, C('woad', 0)); c.line(14, 13, 16, 12, C('woad', 0)); c.line(14, 9, 15, 8, C('woad', 3))
    for y in (8, 10, 12):
        c.rect(22, y, 22, y, C('drift', 4))                   # its fringe
    lay(c, ball, 7.6, 10, 2.9, 4, 'drift', (5, 4, 3, 2))
    c.line(7, 8, 8, 10, C('drift', 3)); c.line(6, 12, 8, 12, C('drift', 2))
    ink(c)
    return done(c, 13.5)


def camp_log():
    """Dragged here to be sat on; the top worn flat by those who did."""
    c, yy, xx = canvas(28, 20)
    lay(c, rod, [(11, 8), (9, 5)], .9, 'cocoa', 2)            # the stub of a branch
    body = (xx >= 6) & (xx <= 20) & (yy >= 7) & (yy <= 14)
    c.fill(body, 'cocoa', 2); c.fill(body & (yy < 9), O_SEAT[0], O_SEAT[1]); c.fill(body & (yy == 9), 'cocoa', 3); c.fill(body & (yy > 12), 'cocoa', 1)
    c.fill(body & (yy == 7), O_SEAT[0], O_SEAT[1] + 1); grain(c, body & (yy == 8), 3, 3)
    for x, y, n in ((7, 11, 4), (12, 10, 3), (13, 13, 4), (17, 11, 2)):
        c.rect(x, y, x + n, y, C('cocoa', 0))
    c.rect(8, 10, 10, 10, C('cocoa', 4)); c.rect(15, 11, 16, 11, C('cocoa', 4))
    c.map(9, 12, ['.gg.', 'gGGg'], {'g': C('moss', 3), 'G': C('moss', 2)})
    lay(c, lambda n: (n.fill(ellipse(20, 28, 21, 10.6, 2.5, 4), 'hide', 4), n.fill(ellipse(20, 28, 21, 10.6, 1.5, 2.7), 'hide', 3), n.fill(ellipse(20, 28, 21, 10.6, .7, 1.4), 'hide', 2)))
    ink(c)
    return done(c, 13.5)


O_SEAT = ('oak', 4)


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


def far_burnt(n):
    """A burnt house from a long way off: two beams across each other; a post still up; the hearth."""
    c, yy, xx = canvas(26, 22)
    if n == 0:
        lay(c, rod, [(5, 14), (17, 10)], 1, 'char', 1); lay(c, rod, [(7, 9), (14, 15)], 1, 'char', 1); c.line(8, 9, 11, 12, C('char', 3)); c.line(6, 13, 9, 12, C('char', 3))
    if n == 1:
        lay(c, rod, [(4, 15), (12, 14)], 1, 'char', 1); lay(c, lambda q: (q.rect(12, 6, 13, 15, C('char', 1)), q.rect(12, 7, 12, 14, C('char', 3)), q.dot(13, 5, C('char', 2)))); c.line(5, 14, 9, 14, C('char', 3))
    if n == 2:
        for pts, t in (([(4, 14), (4, 10), (8, 8), (10, 14)], 3), ([(9, 14), (10, 8), (13, 7), (15, 14)], 3), ([(14, 15), (15, 11), (18, 11), (19, 15)], 3)):
            lay(c, chip, pts, 'ash', t)
    return done(c, 11.5)


def far_well():
    """The square's, from the fields: a ring of stone under a bit of roof."""
    c, yy, xx = canvas(22, 24)
    c.rect(7, 14, 15, 17, C(S, 2)); c.rect(7, 14, 9, 17, C(S, 3)); c.rect(14, 14, 15, 17, C(S, 1)); c.rect(7, 13, 15, 13, C(S, 4)); c.rect(9, 14, 13, 14, INK); c.rect(8, 16, 10, 16, C(S, 1)); c.rect(12, 16, 13, 16, C(S, 1))
    c.rect(8, 9, 14, 12, INK); c.rect(7, 8, 7, 12, C('oak', 3)); c.rect(15, 8, 15, 12, C('oak', 2)); c.rect(9, 12, 13, 12, C(S, 1))
    lay(c, lambda q: solid(q, poly(24, 22, [(8, 4), (14, 4), (18, 9), (4, 9)]), 'slate', 3, 1))
    ink(c)
    return done(c, 11)


def pieces():
    p = {'find_' + name: piece for name, piece in {**wild(), **left(), **sought()}.items()}
    p.update(camp_fire=camp_fire(), bedroll=bedroll(), camp_log=camp_log(), far_well=far_well())
    for n in range(3):
        p['ash_stone_%d' % (n + 1)], p['far_burnt_%d' % (n + 1)] = ash_stones(n), far_burnt(n)
    return p
