"""Shields, wards, lanterns, strongboxes and gold, small and large (icons.py packs them)."""
from things_shapes import *

YY, XX = np.mgrid[0:28, 0:28]
yy, xx = YY[:16, :16], XX[:16, :16]  # the small ones'


def by_hand(rows, **ramps):
    """An icon from its rows, in the middle of its cel."""
    rows, letters = rows.split(), key(**ramps)
    wide = max(map(len, rows))
    assert all(len(r) == wide for r in rows), [r for r in rows if len(r) != wide]
    assert set(''.join(rows)) <= {'.', *letters}, (set(''.join(rows)) - {'.', *letters}, rows[:3])
    return lambda c: c.map((c.w - wide) // 2, (c.h - len(rows)) // 2, rows, letters)


def lit(xx, yy, cx, cy, *steps):
    """How far a pixel looks away from the light, in steps from the upper left (0) to the lower right."""
    return np.digitize((xx - cx) + (yy - cy), steps)


def scales(c, mask, stamp, rows, step, ramp='ember', tones='012345'):
    """Rows of one scale, the upper over the lower: (the first one's left, how many, the row's top) each."""
    letters = key(**{ramp: tones})
    for x0, n, top in rows[::-1]:
        for i in range(n):
            one = Cel(c.w, c.h)
            one.map(x0 + i * step, top, stamp, letters)
            one.c[~mask] = -1
            c.put(one, 0, 0)


def small_cinderscale(c):
    """Each row half a scale along from the one it covers."""
    row = (yy - 1) // 3
    x, y = (xx - 1 + 2 * (row % 2)) % 4, (yy - 1) % 3
    m = np.abs(xx - 7) < np.array([0] + [6.5] * 8 + [5.5, 4.5, 4.5, 3.5, 2.5, .5, 0])[:, None]
    t = np.array([[1, 4, 4, 3], [1, 5, 4, 3], [3, 1, 4, 1]])[y, x]
    c.fill(m, 'ember', np.where((xx > 9) & (t > 2), t - 1, t))


def small_dragonscale(c):
    """Round, an orange rim like the mail's hem, and a tooth of his for a boss."""
    m, inner = ellipse(16, 16, 7, 7.5, 6.7, 6.9), ellipse(16, 16, 7, 7.5, 5.4, 5.6)
    c.fill(move(m, 1, 0), 'hair', 0)
    c.fill(m, 'hair', 4 - lit(xx, yy, 7, 7.5, -4, 1, 6))
    row = yy // 3
    t = np.array([[1, 4, 4, 3], [1, 5, 4, 3], [3, 1, 4, 1]])[yy % 3, (xx + 2 * (row % 2)) % 4]
    c.fill(inner, 'pine', np.where((xx > 8) & (t > 2), t - 1, t))
    c.map(6, 6, ['ab', 'abd', '.bd'], key(ivory='.dba'))


def small_reed(c):
    m, inner = ellipse(16, 16, 7, 7, 6.7, 6.7), ellipse(16, 16, 7, 7, 5.3, 5.3)
    c.fill(m, 'umber', 3 - lit(xx, yy, 7, 7, -3, 4))
    along = np.where(((xx + 1) // 3 + (yy + 1) // 3) % 2 == 0, (yy + 1) % 3, (xx + 1) % 3)
    c.fill(inner, 'khaki', np.array([4, 3, 1])[along] + (lit(xx, yy, 7, 7, -4) == 0))


def small_fountain(c):
    m, inner = ellipse(16, 16, 7, 7.5, 6.7, 6.9), ellipse(16, 16, 7, 7.5, 5.4, 5.6)
    c.fill(move(m, 1, 0), 'stone', 0)
    c.fill(m, 'stone', 4 - lit(xx, yy, 7, 7.5, -4, 1, 6))
    c.fill(inner, 'water', 3 - lit(xx, yy, 7, 7.5, 3))
    wave = np.array([1, 1, 0, 0, 0, 1])[xx % 6]
    for y in (4, 8):
        c.fill(inner & (yy == y + wave), 'ice', 4)
        c.fill(inner & (yy == y + 1 + wave), 'water', 4)


SMALL = {
    'tower_shield': by_hand('''
..5555554..
.544444432.
54333233321
54333233321
52222222221
53325543321
54325443221
52224432221
53332223321
54333233321
52222222221
53323332321
.4323332221
..32222211.''', stone='012345'),
    'steel_shield': by_hand('''
555555555554.
54444Gg333321
54444nN333321
544GGGggg3321
5444452333321
5444452333321
5444452333321
5444452333321
.54445233321.
.54445233321.
..544523321..
...5452321...
....55221....
.....521.....''', iron='012345', gilt='.NngGh'),
    'reed_buckler': small_reed,
    'cinderscale_shield': small_cinderscale,
    'dragonscale_shield': small_dragonscale,
    'fountain_guard': small_fountain,
    'saltwood_buckler': by_hand('''
.....55.33...
..5.144144.4.
.441441441443
.gHgKgHhGgHG.
5GGgKGGgKGGKG
5441441441433
5441452441432
5441422441432
gHgHKgHhgKHgG
GGKGGgKGGGKGG
.341441341332
..3.341331.3.
....33.32....''', drift='012345', water='.KGgHh'),
    'blackiron_bulwark': by_hand('''
...444443..
..43333332.
.4221221211
42221221211
44444444311
41111111111
42215512211
42251142211
42251142211
42214312211
44444444311
41111111111
4wW21221211
3w333333211''', blackiron='.1234', iron='....5', ivory='..Ww'),
    'warden_kite': by_hand('''
...5555....
.54444333..
5443333332.
54e3e3e3321
54eeeee3321
.43eee33321
.43eee33221
.43eee32221
.4eeeee322.
..4333322..
..4333221..
...43321...
...43221...
....321....''', slate='.12345', mist='...e'),
    'aegis_of_the_ash': by_hand('''
4............3
44...4443...33
.444444433333.
.4KyKkkKkkyK2.
.4KyKkykKkyK2.
.4KykyykykyK2.
.4yKkyfyykKy2.
.4yKyffFykKy2.
.4yKyfFFfyKy2.
..4yyfFFfyyK..
..4yKyffykK2..
...4KkyykK2...
....4KyK22....
.....4422.....''', copper='.1234', soot='.kK', flame='.yfF'),
    'unscratched_shield': by_hand('''
45..44..43....
44454444333...
44554444333...
4454444333rr..
4454444333..r.
4454443333..r.
.454443332.www
.454433332.wmw
.445433332.www
..4443332..www
..4443332..www
...44332......
....432.......''', gilt='12345', red='..r', ivory='...w', madder='...m'),
    'oskars_shield': by_hand('''
.4444444443.
4RRRRRRRRr32
4RRwRwRwRr21
4RRwwwwwRr21
4RRRwwwRrr21
4RRRwkwRrr21
4RRRwkwRrr21
4RRwwwwwrr21
.4RRRRRrr21.
.4RRRRRrr21.
..4RRRrr21..
...4RRr21...
....4r21....
.....21.....''', copper='.1234', wine='.krR', plaster='...w'),
    'frost_ward': by_hand('''
...55554...
..5544443..
.554443333.
55433w33322
543w3w3w322
4333www3322
433w3w3w221
43333w33221
.333332221.
.433222221.
.43.322.21.
.3..43..2..
....42.....
....3......''', ice='.12345', snow='.....w'),
    'crownsguard_shield': lambda c: small_crownsguard(c),
    'dawnwatch_shield': lambda c: small_dawnwatch(c),
    'starweave_orb': lambda c: orrery(c, 7.5, 7.5, 5.4, [(6, 5), (9, 9), (5, 9), (10, 5)], 6.2, 2),
    'grave_ward': by_hand('''
.....4444.....
....4kkkk3....
..mm3kkkk3mm..
.mMMm3gg3mMmm.
mMMmm4333mmMmn
mMm44333324mnn
.m4433kk3324n.
.44333kk33222.
.43333kk33221.
.43332kk32221.
443332kk322211
433332kk232211
433.32kk2322.1
4.3..2..2.2...''', gloom='k1234', moss='..nmM', gilt='...g'),
    'tin_lantern': by_hand('''
....55....
...5..3...
...5443...
..544332..
.54443322.
5444333221
.4oyyyyo2.
.4yyYyyo2.
.4yYFYyo2.
.4yYFFyo2.
.4oyFYyo2.
.4oowWoo2.
5544333221
.43332221.''', stone='.12345', flame='.oyYF', plaster='...W.w'),
    'lianes_lantern': by_hand('''
....33333....
..33.....22..
.3...554...2.
.3..54443..2.
.2...332...2.
.2.5443332.2.
.2.vyYYyov.2.
.2vyYFFYyov2.
.2vYFFFFYov2.
.2vyYFFYoov2.
.2.vyYYyov.2.
...54433322..
..5444333222.
..4333222211.''', oldgold='012345', flame='.oyYF', mist='..v'),
    'caravan_strongbox': by_hand('''
.4I444444I....
44I444444I3...
44I444444I3w..
33I333333I33w.
iiiiiiiiiiiiij
33I33bbb3I3222
33I33bkb3I3222
33I33bkb3I3222
33I33bbb3I3222
33I333333I3222
22I222222I2221
jjjjjjjjjjjjjj''', oak='.12345w', iron='.j.ib', silver='...I'),
    'biscuit_tin': by_hand('''
..........ww..
.........wwWw.
.44444444wWww.
4444444443333.
33333333333322
11111111111111
.333333333322.
.33wwwwwww322.
.33wwtttwW322.
.33wtttTtW322.
.33wtTttTW222.
.33wwtTtwW222.
.r3WWWWWW222r.''', woad='012345', ivory='..Ww', umber='.T.t', rust='...r'),
    'gold_pile': by_hand('''
........44444.
.......4555443
.......3444332
.......1222211
..555440443332
.5544443022211
55433333203332
54311143202211
44322243203332
44322243200000
43334432204443
.3333222045543
..222210122221''', crown='012345'),
    'lich_crown': by_hand('''
......54......
5.....43.....4
4..5..43..4..3
44.4.5443.3.32
.434.4RR3.332.
.43445Rr34332.
.54444rr33322.
.544444333322.
.111111111111.
.4RR4RRr3Rr32.
.4rr4Rrr3rr32.
.443333332222.
..2222221111..''', tarnish='012345', red='.r.R'),
    'smugs_bribes': by_hand('''
........4.33..
........4432..
.d.dc....yy...
..ddcc..4432..
..RRRr.443322.
.ddccbk443322.
dddcccbk433322
dddccccb443322
ddcccccb433222
ddccccbb433222
dcccccbb332222
.ccccbbb22222.
..bbbbb.......''', hide='012345', moss='.bcd', red='.rR', gilt='...y', ink='k'),
    'gunnars_tooth': by_hand('''
..44...43..
.4554.4443.
4555444443.
45544444332
45444443332
.4444443322
.4443333322
.443333322.
.443.22322.
.433..2221.
.43...221..
.33....21..
.3.........''', gilt='012345'),
    'guard_badge': by_hand('''
...sSSSss...
...sSSSss...
....SSss....
..45554433..
.4533333322.
453rrrrrrr21
43rYrYryrr21
43rYYYYyrr21
43rrYYyrrr21
42rrYYyrrr21
42rYYYYyrr21
.42rrrrrr21.
..32222211..
....2111....''', slate='..sS', oldgold='.12345', cocoa='..r', amber='....yY'),
}

# --- large -------------------------------------------------------------------------------------------------------------

def plate(cx, y0, halves):
    """A shield's face: half its width at each row, from y0 down."""
    h = np.zeros(28)
    h[y0:y0 + len(halves)] = halves
    return np.abs(XX - cx) < h[:, None]


def inside(m, n=1):
    for _ in range(n):
        m = m & ~grow(~m)
    return m


def rimmed(c, m, ramp, light=4, dark=2, wide=2, thick=2, edge=1):
    """A plate turned a hair to the light: its thickness on the right, a rim round it. Gives what is left for its face."""
    for i in range(thick, 0, -1):
        c.fill(move(m, i, 0), ramp, edge - (i == thick))
    face = inside(m, wide)
    c.fill(m, ramp, np.where(move(m, wide, wide), dark, light))
    c.fill(m & ~move(m, 1, 1), ramp, light + 1)
    return face


def tower_shield(c):
    """Plates laid like stones, and something green has already moved in."""
    m = plate(12.5, 1, [6, 8, 9] + [10] * 20 + [9, 8, 6])
    face = rimmed(c, m, 'stone')
    c.fill(face, 'stone', 3)
    for j, y in enumerate((3, 8, 13, 18, 23)):
        row = face & (YY >= y) & (YY < y + 5)
        c.fill(row & (YY == y), 'stone', 4)
        for x in ((13,), (7, 18))[j % 2]:
            c.fill(row & (XX == x), 'stone', 1); c.fill(row & (XX == x + 1) & (YY < y + 4), 'stone', 4)
            c.fill(row & (XX == x - 1) & (YY > y), 'stone', 2)
        c.fill(row & (YY == y + 4), 'stone', 1)
    c.fill(face & (XX > 18) & (c.c == C('stone', 3)), 'stone', 2)
    c.fill(face & ~move(face, 0, 1), 'stone', 1)
    for x, y in ((6, 5), (18, 5), (20, 15), (5, 15), (6, 20), (11, 20)):
        c.dot(x, y, C('stone', 5)); c.dot(x, y + 1, C('stone', 1))
    c.map(8, 8, """
...1111...
.11444411.
.14554331.
1455443332
1454433332
1444333321
1443333221
.13332221.
.11222111.
...1111...""".split(), key(stone='.12345'))
    c.map(16, 20, ['...g.g', '.g.Gg.', '..GgG.', '.GmGmg'], key(moss='..mGg'))


def steel_shield(c):
    """The sword it shares a wall with is in its spine."""
    m = plate(12.5, 1, [11] * 12 + [10] * 3 + [9] * 2 + [8] * 2 + [7, 6, 5, 4, 3, 2, 1])
    face = rimmed(c, m, 'iron', 4, 2)
    c.fill(face, 'iron', np.where(XX < 12.5, 4, 3))
    c.fill(face & ~move(face, 0, 1), 'iron', 2)
    c.fill(face & ~move(face, 1, 0) & (XX < 12), 'iron', 3)
    c.fill(face & (XX >= 21 - np.clip(YY - 12, 0, 9)), 'iron', 2)
    c.fill(face & (np.abs(XX - 12.5) < np.where(YY < 21, 2, 1)) & (YY > 8), 'iron', np.array([5, 5, 2, 2])[np.clip(XX - 11, 0, 3)])
    c.fill(face & (XX == 14) & (YY > 8) & (YY < 22), 'iron', 1)
    c.map(6, 3, """
.....GGgg.....
.....Gggn.....
......nN......
......Nb......
GGGGGGGGgggggg
Ggggggggnnnnnn
Gn..........nN""".split(), key(gilt='.NngG', cocoa='b'))
    for x, y in ((3, 5), (3, 11), (5, 17), (21, 5), (21, 11), (19, 17)):
        c.dot(x, y, C('iron', 5 if x < 12 else 4)); c.dot(x, y + 1, C('iron', 1))
    for x, y in ((18, 15), (17, 16), (16, 17)):
        c.dot(x, y, C('iron', 4)); c.dot(x, y + 1, C('iron', 1))
    for x, y in ((6, 13), (7, 12), (8, 11)):
        c.dot(x, y, C('iron', 2))


def reed_buckler(c):
    """Marsh reeds on a bound hoop, and the scar of the blade they turned."""
    cx = cy = 13.5
    m, hoop, inner = (ellipse(28, 28, cx, cy, r, r) for r in (13, 11, 10.1))
    c.fill(m, 'umber', 3 - lit(XX, YY, cx, cy, -5, 8))
    c.fill(m & ~move(m, 1, 1) & (lit(XX, YY, cx, cy, -9) == 0), 'umber', 4)
    c.fill(hoop, 'umber', 0)
    across = ((XX + 1) // 4 + (YY + 1) // 4) % 2 == 0
    along, end = np.where(across, (YY + 1) % 4, (XX + 1) % 4), np.where(across, (XX + 1) % 4, (YY + 1) % 4) == 3
    c.fill(inner, 'khaki', np.array([4, 4, 3, 1])[along] - (end & (along < 3)) + 1 - lit(XX, YY, cx, cy, -7, 9))
    for turn in (XX - YY, XX + YY - 27):                      # lashed to its hoop at four points
        c.fill(m & ~hoop & (np.abs(turn) < 4), 'umber', 0)
        c.fill(m & ~hoop & (np.abs(turn) < 3), 'khaki', 4 - lit(XX, YY, cx, cy, -9, 9))
    c.line(15, 8, 21, 14, C('khaki', 5)); c.line(15, 9, 20, 14, C('khaki', 1))


SCALE = """
1222221
1344431
1544431
1544331
.15431.
..151..
...1...""".split()


def cinderscale_shield(c):
    """One scale has gone; under it the oak, and the warmth."""
    m = plate(13, 1, [12.5] * 13 + [11.5] * 3 + [10] * 3 + [8] * 2 + [6] * 2 + [4, 3, 2])
    scales(c, m, SCALE, [(1, 4, 0), (-2, 5, 5), (1, 4, 10), (4, 3, 15), (7, 2, 19), (10, 1, 21)], 6)
    c.map(16, 8, ['.fyyf.', '0foOf0', '0noon0', '0nnnn0', '.0nn0.'], key(ember='0', oak='.noO', flame='.fy'))


def dragonscale_shield(c):
    """Round when he shed it, near enough. A tooth of his holds the middle; he has others."""
    m = ellipse(28, 28, 13, 13.5, 12.4, 12.9)
    c.fill(move(m, 1, 0), 'hair', 0)
    c.fill(m, 'hair', 3 - lit(XX, YY, 13, 13.5, -4, 9))
    c.fill(m & ~move(m, 1, 1), 'hair', 4)
    c.fill(m & ~move(m, -1, -1), 'hair', 1)
    face = ellipse(28, 28, 13, 13.5, 9.8, 10.3)
    c.fill(ellipse(28, 28, 13, 13.5, 10.6, 11.1), 'pine', 0)
    scales(c, face, SCALE, [(0, 4, 0), (3, 4, 5), (0, 5, 10), (3, 4, 15), (0, 5, 20), (3, 4, 25)], 6, 'pine')
    c.shade(face & (lit(XX, YY, 13, 13.5, 6) > 0), -1)
    c.map(10, 10, ['.jjjj.', 'jaabbj', 'jabbdj', 'jbbddj', 'jbddej', '.jjjj.'], key(ivory='.edba', hair='..j'))


KEEP = """
ww..ww..wW
ww..ww..wW
wwwwwwwwwW
WWWWWWWWWW
.wwwwwwwW.
.wwwkwwwW.
.wwwkwwwW.
.wwwwwwwW.
.wwwwwwwW.
.wwwkkwwW.
.wwwkkwwW.
wwwwkkwwwW
wwwwwwwwwW""".split()


def oskars_shield(c):
    """Kept fifty years, dented and polished every Sunday of them."""
    m = plate(12.5, 1, [9, 10] + [11] * 11 + [10] * 3 + [9] * 2 + [8] * 2 + [7, 6, 5, 4, 3, 1])
    m[9:12, 2] = 0
    face = rimmed(c, m, 'copper', 3, 2)
    c.fill(face, 'wine', np.where(XX + YY < 30, 3, 2))
    c.fill(face & ~move(face, 1, 1), 'wine', 1)
    c.fill(face & (XX + YY < 30) & (XX + YY > 26) & (YY > 3) & (XX > 4), 'wine', 3)
    c.map(8, 6, KEEP, key(plaster='..Ww', wine='.k'))
    c.map(2, 8, ['.4', '.1', '.1', '34'], key(copper='.1234'))
    for x, y in ((6, 2), (18, 2)):
        c.dot(x, y, C('copper', 5)); c.dot(x + 1, y, C('copper', 1))
    for x, y in ((18, 16), (17, 17), (6, 19)):
        c.dot(x, y, C('wine', 1))


def warden_kite(c):
    """The tower has been rained on for longer than anyone has served under it."""
    m = plate(12.5, 1, [5, 7, 8] + [9] * 9 + [8] * 3 + [7] * 2 + [6] * 2 + [5] * 2 + [4, 3, 3, 2, 1])
    face = rimmed(c, m, 'slate', 4, 2)
    side = XX + np.clip(YY - 16, 0, 9) * .8 < 18
    c.fill(face, 'slate', np.where(side, 3, 2))
    c.fill(face & ~move(face, 1, 1), 'slate', 1)
    c.map(8, 5, """
ww..ww..
ww..ww..w
wwwwwwwwww
..........
.wwwwwwww.
.wwwwwwww.
.wwwwwwww.
.wwwwwwww.
.wwwwwwww.
.wwwkkwww.
.wwwkkwww.
wwwwkkwww.
..wwwwww..""".replace('k', '.').split(), key(slate='....w'))
    c.line(9, 20, 11, 22, C('slate', 1)); c.line(14, 20, 16, 22, C('slate', 1))


def fountain_guard(c):
    """Water, the way a herald draws it, held by the two hinges of the gate that burnt."""
    m = ellipse(28, 28, 13, 13.5, 12.4, 12.9)
    c.fill(move(m, 1, 0), 'iron', 0)
    c.fill(m, 'iron', 3 - lit(XX, YY, 13, 13.5, -6, 8))
    c.fill(m & ~move(m, 1, 1), 'iron', 4)
    c.fill(m & ~move(m, -1, -1), 'iron', 1)
    face = ellipse(28, 28, 13, 13.5, 9.4, 9.9)
    c.fill(ellipse(28, 28, 13, 13.5, 10.4, 10.9), 'iron', 0)
    c.fill(face, 'water', 3 - lit(XX, YY, 13, 13.5, 5))
    wave = np.array([0, 0, 1, 2, 2, 2, 1, 0])[(XX + 1) % 8]
    for y in (6, 12, 18):
        c.fill(face & (YY >= y + wave) & (YY < y + wave + 2), 'ice', 4)
        c.fill(face & (YY == y + wave + 2), 'water', 4)
    strap = """
ddddd....
4333333..
433r334d.
2222234d.
11111dd..""".split()
    letters = key(iron='d1234r')
    c.map(2, 11, strap, letters); c.map(17, 11, strap, letters, True)


def saltwood_buckler(c):
    """What the tide brought: five planks of five boats, and two bands of a season's glass."""
    disc = ellipse(28, 28, 13, 13.5, 12.4, 12.8)
    top, foot = (6, 2, 1, 2, 5), (21, 25, 26, 25, 22)
    for i in range(5):
        x0 = 1 + i * 5
        plank = disc & (XX >= x0) & (XX < x0 + 5) & (YY >= top[i]) & (YY <= foot[i])
        c.fill(plank, 'drift', 4 - (i > 2)); c.fill(plank & (XX == x0), 'drift', 5 - (i > 2)); c.fill(plank & (XX == x0 + 4), 'drift', 1)
        c.fill(plank & (XX == x0 + 2) & ((YY + i * 5) % 11 < 6), 'drift', 3 - (i > 2))
        c.fill(plank & (YY == foot[i]), 'drift', 2)
    for y, widths, hues in ((6, (4, 3, 5, 4, 3, 4), 'agmabg'), (17, (3, 5, 4, 3, 5, 4), 'mbagam')):
        c.fill(c.a & (YY >= y) & (YY < y + 5), 'drift', 0)
        x = 2
        for w, hue in zip(widths, hues):
            ramp, t = {'a': ('water', 4), 'g': ('gel', 4), 'm': ('mist', 3), 'b': ('water', 3)}[hue]
            for j in range(3):
                for i in range(w - 1 + (w > 4)):
                    if c.c[y + 1 + j, x + i] >= 0:
                        c.dot(x + i, y + 1 + j, C(ramp, t + (j == 0) - (j == 2) - (i == w - 2 and j == 1)))
            x += w
    c.map(10, 12, ['.443.', '45433', '44332', '.332.'], key(ivory='.12345'))


def blackiron_bulwark(c):
    """A door, then. Two goblins tried it with their teeth; it has kept them."""
    m = plate(12.5, 1, [5, 7, 8, 9] + [10] * 22)
    face = rimmed(c, m, 'blackiron', 3, 1, edge=0)
    c.fill(face, 'blackiron', 2)
    for x in (8, 12, 17):
        c.fill(face & (XX == x), 'blackiron', 0); c.fill(face & (XX == x + 1), 'blackiron', 3)
    c.fill(face & ~move(face, 1, 1), 'blackiron', 0)
    for y in (6, 20):
        c.rect(3, y, 21, y + 2, C('blackiron', 3)); c.rect(3, y, 21, y, C('blackiron', 4)); c.rect(3, y + 2, 21, y + 2, C('blackiron', 0))
        for x in (5, 10, 15, 20):
            c.dot(x, y + 1, C('iron', 4)); c.dot(x + 1, y + 1, C('blackiron', 1))
    c.map(8, 10, """
...4333...
...3221...
..543332..
.54.11.31.
54......31
43......21
43......21
.43....21.
..433221..
...2211...""".split(), key(iron='.12345'))
    fang = ['wwW', '.wW', '..W']
    for x in (4, 9):
        c.map(x, 23, fang, key(ivory='..Ww'))


def unscratched_shield(c):
    """The price is still on it."""
    m = plate(10.5, 2, [10] * 12 + [9] * 3 + [8] * 3 + [7] * 2 + [6, 5, 4, 2])
    m[2, 5:9] = m[2, 13:17] = 0
    m[1, 1:4] = m[1, 18:21] = m[1, 10:12] = 1
    face = rimmed(c, m, 'gilt', 3, 1, thick=1)
    c.fill(face, 'gilt', np.where(XX < 10.5, 3, 2))
    c.fill(face & ~move(face, 1, 1), 'gilt', 1)
    shine = (XX + YY > 12) & (XX + YY < 17) | (XX + YY > 18) & (XX + YY < 21)
    c.fill(face & shine & (XX < 10.5) & (YY > 5), 'gilt', 4)
    c.fill(face & (XX == 10) & (YY > 4), 'gilt', 4); c.fill(face & (XX == 11) & (YY > 4), 'gilt', 1)
    lay(c, lambda n: n.map(18, 13, """
...ww...
..wrrw..
.wwrrww.
wwwwwwwW
wwwwwwwW
wmmmmmwW
wwwwwwwW
wmmmwwwW
wwwwwwwW
wwwwwRRW
wwwwwRRW
WWWWWWWW""".split(), key(ivory='..Ww', rust='..m', red='.rR')), line=('gilt', 0))
    for x, y in ((21, 5), (22, 6), (22, 7), (23, 8), (23, 9), (23, 10), (22, 11), (22, 12), (22, 13)):
        c.dot(x, y, C('red', 2))


def aegis_of_the_ash(c):
    """Beams that did not finish burning."""
    m = poly(28, 28, [(1, 1), (6, 4), (10, 4), (12.5, 2), (15, 4), (19, 4), (24, 1), (23, 9), (23, 15), (20, 20), (12.5, 26), (5, 20), (2, 15), (2, 9)])
    face = rimmed(c, m, 'copper', 3, 2, thick=1)
    c.fill(face, 'soot', 1)
    for x in (4, 8, 13, 18):
        c.fill(face & (XX == x), 'soot', 2); c.fill(face & (XX == x) & (YY < 9), 'soot', 3)
    seam = np.array([0, 0, 1, 1, 0, 0, 0, 1, 1, 1, 0, 0, -1, -1])[YY % 14]
    for x, hot in ((7, 1), (12, 2), (17, 1)):
        c.fill(face & (XX == x + seam), 'flame', np.where(np.abs(YY - 13) < 7, hot, 0))
    c.map(8, 6, """
.....o....
....oo....
....oyo...
...oyyo.o.
.o.oyyooo.
.oooyfyoo.
.oyyffyyo.
ooyfFffyoo
oyffFFfyo.
oyfFFFffyo
.oyfFFfyo.
..oyffyo..
...oooo...""".split(), key(flame='.oyfF'))


def frost_ward(c):
    """An arrow got this far, one winter."""
    m = ellipse(28, 28, 13.5, 11, 10.4, 10.2)
    for x, long, w in ((5, 4, 2), (8, 5, 3), (13, 6, 4), (18, 4, 3), (22, 3, 2)):
        foot = int(YY[m & (XX == x)].max())
        for j in range(long):
            half = max(1, round(w * (1 - j / long)))
            c.rect(x, foot + j, x + half - 1, foot + j, C('ice', 3)); c.dot(x, foot + j, C('ice', 4))
            if half > 1:
                c.dot(x + half - 1, foot + j, C('ice', 1))
    c.fill(m, 'ice', 3 - lit(XX, YY, 13.5, 11, 5, 12))
    c.fill(m & ~ellipse(28, 28, 15, 12.6, 10, 9.8), 'ice', 4)
    c.fill(ellipse(28, 28, 16.5, 14.5, 7.4, 6.6) & (lit(XX, YY, 16.5, 14.5, 4) == 0), 'ice', 2)
    c.map(4, 3, """
.....w.....
...w.w.w...
.w..www..w.
..w..w..w..
.www.w.www.
...wwwww...
.www.w.www.
..w..w..w..
.w..www..w.
...w.w.w...
.....w.....""".split(), key(snow='.....w'))
    shot = Cel(28, 28)
    shot.map(13, 12, """
KKKk.....
KKk......
Kkdt.....
k..dt.r..
....dtRr.
...rRdtR.
....rRdt.
.....r.d.""".split(), key(tar='.kK', timber='..d.t', madder='..rR'))
    shot.c[~inside(m, 1)] = -1
    c.put(shot, 0, 0)
    c.map(9, 1, ['.555', '555.'], key(ice='.....5'))


CROWN = ['y...y...G', 'yG.yGg.Gg', 'yGyGGgGGg', 'yGGGGGGgn', 'GGGGggggn', 'nnnnnnnnn']


def small_crownsguard(c):
    h = np.zeros(16)
    h[1:15] = [4.6, 5.6, 6.4, 6.4, 6.4, 6.4, 6.4, 5.6, 5.6, 4.6, 3.6, 2.6, 1.6, .6]
    m = np.abs(xx - 7.5) < h[:, None]
    face = inside(m)
    c.fill(m, 'gilt', 3 + (~move(m, 1, 1)).astype(int) - (xx + yy > 17))
    c.fill(face, 'red', 3 - (xx > 7) - (xx > 11))
    c.map(4, 4, ['y..G..g', 'yGyGgGg', 'GGGgggn', 'nnnnnnn'], key(gilt='.ngGy'))


def crownsguard_shield(c):
    """No dent in it yet, and it is not for want of being stood behind."""
    m = plate(12.5, 1, [6, 8, 9] + [10] * 9 + [9] * 3 + [8] * 2 + [7] * 2 + [6] * 2 + [5, 4, 3, 2, 1])
    face = rimmed(c, m, 'gilt', 3, 2)
    c.fill(face, 'red', 3 - (XX > 12) - (XX > 19))
    c.fill(face & ~move(face, 1, 1), 'red', 1)
    c.fill(face & (XX == 12), 'red', 4)
    c.map(8, 8, CROWN, key(gilt='.ngGy'))
    for x, y in ((5, 4), (20, 4), (5, 13), (20, 13), (12, 23)):
        c.dot(x, y, C('gilt', 4))


def small_dawnwatch(c):
    h = np.zeros(16)
    h[1:15] = [6.4, 6.4, 6.4, 6.4, 6.4, 6.4, 6.4, 5.6, 5.6, 4.6, 3.6, 2.6, 1.6, .6]
    m = np.abs(xx - 7.5) < h[:, None]
    face = inside(m)
    c.fill(m, 'gilt', 3 + (~move(m, 1, 1)).astype(int) - (xx + yy > 17))
    c.fill(face, 'plaster', 5 - (xx > 7) - (xx > 11))
    c.fill(face & (yy > 8), 'amber', 3 - (xx > 8))
    c.map(4, 3, ['...tt...', 't..tt..t', '.t....t.', '...Ss...', '..SSss..', '.SSssss.'], key(amber='...tsS'))


def dawnwatch_shield(c):
    """The sun has been coming up on it ever since it was painted."""
    m = plate(12.5, 1, [10] * 14 + [9] * 2 + [8] * 2 + [7] * 2 + [6, 5, 4, 3, 2, 1])
    face = rimmed(c, m, 'gilt', 3, 2)
    c.fill(face, 'plaster', 5 - (XX > 12) - (XX > 18))
    d, turn = np.hypot(XX - 12.5, YY - 15.5), np.arctan2(15.5 - YY, XX - 12.5)
    c.fill(face & (d > 6.4) & (d < 10) & (np.abs((turn / np.pi * 6) % 1 - .5) > .36), 'amber', 3)  # its light, in seven
    sun = face & (d < 5.2)
    c.fill(sun, 'amber', 5 - (XX > 12) - (d > 4.2))
    low = face & (YY > 15)
    c.fill(low, 'amber', 3 - (XX > 12) + ((YY - 16) % 4 == 0))
    c.fill(low & (YY == 16), 'gilt', 1)
    c.shade(face & ~move(face, 1, 1), -1)


def orrery(c, cx, cy, r, stars, wide, high):
    """A ball of night in a ring of gold, that leans as such rings do."""
    y, x = np.mgrid[0:c.h, 0:c.w]
    d = np.hypot(x - cx, y - cy)
    m = d <= r
    c.fill(m, 'midnight', 3 - lit(x, y, cx, cy, -r * .55, r * .35, r))
    c.fill(m & (d > r - 1) & (x + y > cx + cy + r * .7), 'midnight', 3)  # what light comes round it
    for a, b in stars:
        c.dot(a, b, C('gilt', 4))
    c.dot(int(cx - r * .55), int(cy - r * .6), C('snow', 5)); c.dot(int(cx - r * .55) + 1, int(cy - r * .6), C('midnight', 5))
    u, v = (x - cx) * .94 - (y - cy) * .34, (x - cx) * .34 + (y - cy) * .94
    q = np.hypot(u / wide, v / high)
    ring = (np.abs(q - 1) < (.2 if c.w < 20 else .17)) & ~(m & (v < 0))
    c.fill(ring, 'gilt', 3 + (x < cx - r * .4).astype(int) - (x > cx + r * .7))


def starweave_orb(c):
    """The ring is only to hold it by."""
    orrery(c, 13.5, 13.5, 9.6, [(10, 12), (17, 16), (18, 8), (13, 19), (7, 15), (20, 13)], 11.6, 3.4)
    c.map(12, 8, ['..y..', '..G..', 'yGyGy', '..G..', '..y..'], {'y': C('gilt', 4), 'G': C('gilt', 3)})


MOSS = """
....GGm....
..GGMMmm...
.GGMMMmmmn.
GGMMGMmmmnn
GMMGMMmmnnn
.MMMmmmnn.n
.Mm.mmn.n..
..m..n.....""".split()


def grave_ward(c):
    """Moss, and scale under the moss; something on its shoulder has gone on flowering."""
    m = np.zeros((28, 28), bool)
    for y, x in enumerate([10, 9, 8, 8, 6, 4, 3, 2, 2, 2, 3, 3, 3, 3, 3, 3, 3, 2, 2, 2, 2, 1, 1, 1, 1, 1], 1):
        m[y, x:28 - x] = 1
    hem = np.array([0, 2, 3, 1, 0, 0, 1, 3, 4, 2, 0, 0, 1, 2, 4, 1, 0, 0, 2, 3, 1, 0, 0, 1, 3, 2, 0, 0])
    m &= YY <= 26 - hem[XX]
    fold = np.array([3, 4, 4, 3, 3, 2, 2, 3, 4, 3, 2, 1, 0, 0, 0, 0, 1, 3, 3, 2, 1, 2, 3, 2, 2, 1, 1, 1])
    c.fill(m, 'gloom', fold[np.clip(np.round(13.5 + (XX - 13.5) * (1.3 - YY * .012)), 0, 27).astype(int)])
    scales(c, m, SCALE, [(1, 2, 7), (14, 2, 7), (-2, 3, 11), (11, 3, 11)], 6, 'gloom', '12345')
    c.fill(m & (np.abs(XX - 13.5) < 1 + (YY - 9) * .18) & (YY > 9), 'gloom', 0)
    c.map(8, 1, """
..44444433..
.4430000332.
44300000032.
443000000322
.4430000332.
..44yYy332..
....YyY.....""".split(), key(gloom='0.234', gilt='..y.Y'))
    c.map(2, 5, MOSS, key(moss='.nmMG'))
    c.map(16, 5, [r[::-1] for r in MOSS[1:]], key(moss='.nmMG'))
    c.map(5, 4, ['.w.', 'wyw', '.w.'], key(petal='...w', amber='....y'))


def tin_lantern(c):
    """A stub of candle, two panes of horn, and a dent from the last cellar."""
    c.map(5, 1, """
.......5544.......
......5....3......
......4....3......
......4....2......
.......4332.......
.......5443.......
......554432......
.....55444322.....
.....54444322.....
....5k4k44k3k2....
...55k4k44k3k22...
..55443344333222..
.5544445543333222.
.4333333332222221.
..54oooyyyyooo21..
..54oyyyYyyyyo21..
..54oyyYFyyyyo21..
..54oyyYFYyyyo21..
..54oyYFFYYyyo21..
..54oyYFFFYyyo21..
..54oyYFFFYyyo21..
..54ooyYkYyyoo21..
..54ooywwwWyoo21..
..54ooywwwWooo21..
.5544444443333221.
.4333333222222211.""".split(), key(stone='012345', flame='.oyYF', plaster='.k.W.w'))


def lianes_lantern(c):
    """Brass, and stars cut in its glass, so that whoever is out there knows which light it is."""
    c.map(3, 1, """
.......4433333.......
.....44.......33.....
...44....554....32...
..4.....55443.....2..
..4....5544332....2..
.4......43332......2.
.4.....5443322.....2.
.4....554433322....2.
.3...55544333222...2.
.3...33333222222...2.
.3....vooooooov....2.
.3..vooyyyyyyyoov..2.
.3.vooyFyyYYyyyyov.2.
.3.vyyFFFyYFYyyyov.2.
.3.vyyyFyYFFYyFyyv.2.
.3.vyyyyyYFFYFFFyv.2.
.3.vyFyyYFFFFYFyyv.2.
.3.vFFFyYFFFFYyyov.2.
.3..vFoyyYFFYyoov..2.
.3....vooooooov....2.
.44..55444333222..22.
..44554444333332222..
....5444433333222211.
...554443333332222111
...444433333222221111
....33222222222111...""".split(), key(oldgold='012345', flame='.oyYF', mist='..v'))


def coin(c, cx, cy, r):
    """Struck, not cast: a raised rim, a field, and the square every mint in the valley puts there."""
    disc = ellipse(28, 28, cx, cy, r, r)
    field = ellipse(28, 28, cx, cy, r - 2.2, r - 2.2)
    c.fill(disc, 'crown', 4 - lit(XX, YY, cx, cy, 1, 7))
    c.fill(disc & ~move(disc, 1, 1) & (lit(XX, YY, cx, cy, -3) == 0), 'crown', 5)
    c.fill(disc & ~move(disc, -1, -1), 'crown', 1)
    c.fill(field, 'crown', 3)
    c.fill(field & ~move(field, 1, 1), 'crown', 2)
    c.fill(field & ~move(field, -1, -1), 'crown', 4)
    c.map(int(cx - 1.5), int(cy - 1.5), ['1112', '1224', '1224', '2444'], key(crown='.12.4'))


def pile_of(c, x, foot, n, w=12):
    """Coins one on another, counted by someone in a hurry."""
    for i in range(n):
        dx, y = (0, 1, 0, -1, 1, 0)[i % 6], foot - 3 * i
        c.rect(x + dx, y - 2, x + dx + w - 1, y, C('crown', 3))
        c.rect(x + dx, y, x + dx + w - 1, y, C('crown', 1)); c.rect(x + dx, y - 2, x + dx + w - 1, y - 2, C('crown', 4))
        c.rect(x + dx + w - 3, y - 2, x + dx + w - 1, y - 1, C('crown', 2)); c.rect(x + dx + 1, y - 1, x + dx + 2, y - 1, C('crown', 5))
        for k in range(4, w - 3, 2):
            c.dot(x + dx + k, y - 1, C('crown', 2))
    top = ellipse(28, 28, x + dx + (w - 1) / 2, y - 3, w / 2, 2.6)
    c.fill(top, 'crown', 4); c.fill(inside(top, 1), 'crown', 3); c.fill(top & (YY == y - 5), 'crown', 5)
    c.rect(x + dx + w // 2 - 2, y - 3, x + dx + w // 2 + 1, y - 3, C('crown', 2))


def gold_pile(c):
    """The nearest has been bitten, to be sure: the universal test."""
    own = ('crown', 0)
    lay(c, pile_of, 13, 21, 5, line=own)
    lay(c, coin, 8.5, 17.5, 8.1, line=own)
    lay(c, lambda n: n.map(15, 20, """
..444444...
.4555443333
45533333332
44333333322
.2222222221
..111111111""".split(), key(crown='.12345')), line=own)
    c.map(12, 20, ['.11', '1.4', '.4.'], key(crown='.1..4'))


def lich_crown(c):
    """Beaten thick, by someone who thought weight was the same as worth."""
    back = poly(28, 28, [(4, 16), (8, 7), (11, 14), (17, 14), (20, 7), (24, 16)])
    c.fill(back, 'tarnish', 1)
    m = poly(28, 28, [(1, 6), (5, 13), (7, 8), (10, 13), (13, 2), (14, 2), (17, 13), (20, 8), (22, 13), (26, 6), (24, 24), (22, 25), (5, 25), (3, 24)])
    c.fill(m, 'tarnish', 3)
    for x, half in ((1, 3), (7, 3), (13, 4), (20, 3), (26, 0)):
        c.fill(m & (YY < 17) & (XX >= x) & (XX < x + half + (YY > 11)), 'tarnish', 2)
        c.fill(m & (YY < 17) & (XX < x + (x == 13)) & (XX > x - 5), 'tarnish', 4)
    c.fill(m & ~move(m, 1, 1) & (YY < 17), 'tarnish', 5)
    band = m & (YY >= 17)
    c.fill(band, 'tarnish', 3 - lit(XX, YY, 13.5, 20, 4)); c.fill(band & (XX < 7), 'tarnish', 4)
    c.fill(m & (YY == 16), 'tarnish', 4); c.fill(m & (YY == 17), 'tarnish', 1)
    c.fill(m & (YY == 22), 'tarnish', 4 - lit(XX, YY, 13.5, 22, 5)); c.fill(m & (YY > 22), 'tarnish', 1); c.fill(m & (YY == 25), 'tarnish', 0)
    for x in (5, 12, 19):
        c.map(x, 18, ['0RR0', '0Rr0', '0rq0', '.00.'], key(red='.qrR', tarnish='0'))
    c.map(12, 8, ['.RR.', 'RRrr', 'Rrrq', 'rrqq', '.qq.'], key(red='.qrR'))
    for x, y in ((1, 4), (6, 6), (13, 1), (20, 6), (25, 4)):
        c.rect(x, y, x + 1, y + 1, C('tarnish', 4)); c.dot(x, y, C('tarnish', 5)); c.dot(x + 1, y + 1, C('tarnish', 2))


def purse(c, cx, y0, halves, ramp, tones, cord):
    """Soft leather, full to the seams, its neck choked twice. `halves`: five rows of frill and cord, then the bag."""
    dark, mid, light = tones
    m = plate(cx, y0, halves)
    low = y0 + 5
    c.fill(m, ramp, mid)
    c.fill(m & (lit(XX, YY, cx, low + 6, 4) == 1), ramp, dark)
    c.fill(m & (YY > low) & (lit(XX, YY, cx, low + 5, -3) == 0) & inside(m, 1), ramp, light)
    c.fill(m & (YY < y0 + 3) & (XX < cx), ramp, light)
    for x, n in ((-2, 2), (1, 4), (3, 2)):
        c.rect(int(cx + x), low, int(cx + x), low + n, C(ramp, dark)); c.dot(cx + x, y0 + 2, C(ramp, dark))
    for x in (-1, 2):
        c.dot(cx + x, y0, -1)
    tie = m & (YY > y0 + 2) & (YY < low)
    c.fill(tie, cord, 2); c.fill(tie & (XX < cx + 1) & (YY == y0 + 3), cord, 3)


def smugs_bribes(c):
    """Two purses, one key."""
    own = ('ink', 0)
    lay(c, purse, 18.5, 2, [3.6, 4, 3, 3.1, 3.1, 4, 5, 6, 6.6, 7, 7.6, 8, 8, 8, 8, 8, 7.6, 7, 6, 5], 'hide', (2, 3, 4), 'gilt', line=own)
    lay(c, purse, 9, 5, [4.1, 4.1, 3.1, 3.1, 3.1, 4.1, 5.1, 6.1, 7.1, 7.6, 8.1, 8.1, 8.1, 8.1, 8.1, 8.1, 8.1, 7.1, 6.1, 5.1], 'moss', (1, 2, 3), 'red', line=own)
    lay(c, lambda n: n.map(14, 20, """
.443........
4...3.......
4...34444443
4...32222322
.332.....3.2""".split(), key(iron='.12345')), line=own)


def gunnars_tooth(c):
    """He wasn't using it."""
    m = ellipse(28, 28, 13.5, 11, 9, 7.4) | (np.abs(XX - 13.5) < 8.2) & (YY > 9) & (YY < 17)
    for side, foot in ((-1, 25), (1, 23)):
        m |= (np.abs(XX - 13.5 - side * 4.6) < 3.6 - (YY - 15) * .28) & (YY > 14) & (YY < foot)
    m &= ~((np.abs(XX - 14) < 3 - (YY - 3) * .8) & (YY < 7))
    c.fill(m, 'gilt', 4 - lit(XX, YY, 13.5, 12, -1, 7))
    c.fill(m & ~move(m, 1, 1), 'gilt', 5); c.fill(m & ~move(m, -1, -1), 'gilt', 1)
    c.rect(8, 8, 9, 8, C('crown', 5)); c.rect(8, 9, 8, 10, C('crown', 5))


def guard_badge(c):
    """What a thumb does to a tower in thirty years of nights on the wall."""
    ribbon = (np.abs(XX - 13.5) < 6 - np.clip(YY - 6, 0, 3)) & (YY > 0) & (YY < 10)
    c.fill(ribbon, 'slate', 3 - lit(XX, YY, 13.5, 5, 3)); c.fill(ribbon & (np.abs(XX - 12.5) < 1), 'slate', 4); c.fill(ribbon & (YY == 1), 'slate', 4)
    c.fill(ribbon & ((XX == 8) | (XX == 19)), 'slate', 1)
    disc = ellipse(28, 28, 13.5, 17, 9.8, 9.6)
    c.fill(disc, 'oldgold', np.where(lit(XX, YY, 13.5, 17, 2), 2, 4))
    c.fill(disc & ~move(disc, 1, 1), 'oldgold', 5); c.fill(disc & ~move(disc, -1, -1), 'oldgold', 1)
    field = ellipse(28, 28, 13.5, 17, 7.8, 7.6)
    c.fill(field, 'cocoa', 2); c.fill(field & ~move(field, 1, 1), 'cocoa', 1)
    c.map(10, 12, """
44.443.32.
44.443.32.
444443332.
.1111111..
.444433...
.455543...
.455543...
.455443...
.444433...
444433332.
444433332.""".split(), key(amber='.1.345', oldgold='..2'))


def caravan_strongbox(c):
    """Whatever it was, it had time, and it did not like iron."""
    box, lid = np.zeros((28, 28), bool), np.zeros((28, 28), bool)
    lid[2:12, 1:27] = 1; lid[2, 1:3] = lid[2, 25:27] = lid[3, 1] = lid[3, 26] = 0
    box[12:26, 1:27] = 1
    c.fill(lid, 'oak', 4); c.fill(lid & (YY > 6), 'oak', 3); c.fill(lid & ((YY == 6) | (YY == 10)), 'oak', 2); c.fill(lid & (YY == 2), 'oak', 5)
    c.fill(box, 'oak', 3); c.fill(box & (XX > 21), 'oak', 2); c.fill(box & ((YY == 16) | (YY == 20)), 'oak', 1); c.fill(box & ((YY == 17) | (YY == 21)) & (XX < 18), 'oak', 4)
    for x in (3, 22):
        c.rect(x, 2, x + 2, 25, C('iron', 2)); c.rect(x, 2, x, 25, C('iron', 4)); c.rect(x + 2, 2, x + 2, 25, C('iron', 0))
        for y in (4, 8, 14, 18, 22):
            c.dot(x + 1, y, C('iron', 4)); c.dot(x + 1, y + 1, C('iron', 1))
    c.rect(1, 11, 26, 12, C('iron', 3)); c.rect(1, 12, 26, 12, C('iron', 1)); c.rect(1, 11, 14, 11, C('iron', 4)); c.rect(1, 24, 26, 25, C('iron', 2)); c.rect(1, 25, 26, 25, C('iron', 0))
    c.map(10, 10, """
.444443.
43333332
433kk332
43kkkk32
433kk332
433kk332
43333332
43333322
.322222.""".split(), key(iron='.12345'))
    c.map(7, 3, ['..www..', '.w.w.w.', 'w..w..w', 'wwwwwww', 'w..w..w', '.w.w.w.', '..www..'], key(ivory='...w'))
    gone = ellipse(28, 28, 27, 1, 3.4, 3.4) | ellipse(28, 28, 27, 6, 2.4, 2) | ellipse(28, 28, 22.6, 1, 2.4, 1.6)
    c.fill(grow(gone) & c.a, 'oak', 5)
    c.c[gone] = -1


def biscuit_tin(c):
    """It was somebody's best tin; the note is folded once."""
    note = poly(28, 28, [(12, 3), (22, 1), (24, 9), (14, 11)])
    c.fill(note, 'ivory', 4); c.fill(note & ~move(note, -1, -1), 'ivory', 2)
    for x, y, n in ((14, 5, 7), (15, 7, 4)):
        c.line(x, y, x + n, y - n / 5, C('umber', 2))
    lid, tin = np.zeros((28, 28), bool), np.zeros((28, 28), bool)
    lid[8, 3:24] = lid[9:13, 2:25] = tin[13:27, 3:24] = 1
    tin[26, 3] = tin[26, 23] = 0
    c.fill(tin, 'woad', 2); c.fill(tin & (XX < 6), 'woad', 3); c.fill(tin & (XX > 20), 'woad', 1)
    lay(c, lambda n: (n.fill(lid, 'woad', np.choose(np.clip(YY - 8, 0, 4), [4, 4, 3, 2, 1])), n.rect(20, 10, 24, 11, C('woad', 1))), line=('ink', 0))
    c.rect(3, 13, 23, 13, C('woad', 0))
    c.rect(7, 15, 19, 25, C('ivory', 3)); c.rect(7, 25, 19, 25, C('ivory', 2)); c.rect(19, 15, 19, 25, C('ivory', 2))
    c.map(8, 16, """
...tttt...
.tTTTTTtt.
tTTuTTuTtt
tTTTTTTTtt
tTuTTuTTts
tTTTTTTtts
.tTuTTutt.
.stttttss.
...ssss...""".split(), key(umber='.us.', hide='...tT'))
    for x, y, n in ((3, 24, 2), (3, 23, 1), (21, 25, 2), (22, 15, 1), (9, 9, 3), (2, 11, 1)):
        c.rect(x, y, x + n, y, C('rust', 3)); c.rect(x, min(26, y + 1), x + n - 1, min(26, y + 1), C('rust', 2))


LARGE = {n: globals()[n] for n in SMALL}  # each its own function, by its name
