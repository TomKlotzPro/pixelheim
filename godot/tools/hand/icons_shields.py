"""Shields, wards, lanterns, strongboxes and gold, small and large (icons.py packs them)."""
from things_shapes import *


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


def scales(c, mask, stamp, rows, step):
    """Rows of one scale, the upper over the lower: (the first one's left, how many, the row's top) each."""
    letters = key(ember='012345')
    for x0, n, top in rows[::-1]:
        for i in range(n):
            one = Cel(c.w, c.h)
            one.map(x0 + i * step, top, stamp, letters)
            one.c[~mask] = -1
            c.put(one, 0, 0)


def small_cinderscale(c):
    m = np.zeros((16, 16), bool)
    m[1:15, 1:14] = 1
    scales(c, m, ['12221', '14431', '15431', '.153.', '..1..'], [(1, 3, 0), (-1, 4, 3), (1, 3, 6), (3, 2, 9), (5, 1, 11)], 4)


def small_reed(c):
    yy, xx = np.mgrid[0:16, 0:16]
    m, inner = ellipse(16, 16, 7, 7, 6.7, 6.7), ellipse(16, 16, 7, 7, 5.3, 5.3)
    c.fill(m, 'umber', 3 - lit(xx, yy, 7, 7, -3, 4))
    a, b = (xx + 1) // 3, (yy + 1) // 3
    over = (a + b) % 2 == 0
    along = np.where(over, (yy + 1) % 3, (xx + 1) % 3)
    c.fill(inner, 'khaki', np.array([4, 3, 1])[along] + (lit(xx, yy, 7, 7, -4) == 0))


def small_fountain(c):
    yy, xx = np.mgrid[0:16, 0:16]
    m, inner = ellipse(16, 16, 7, 7.5, 6.7, 6.9), ellipse(16, 16, 7, 7.5, 5.4, 5.6)
    c.fill(move(m, 1, 0), 'stone', 0)
    c.fill(m, 'stone', 4 - lit(xx, yy, 7, 7.5, -4, 1, 6))
    c.fill(inner, 'water', 3 - lit(xx, yy, 7, 7.5, 3))
    wave = np.array([1, 1, 0, 0, 0, 1])[xx % 6]
    for y in (4, 8):
        c.fill(inner & (yy == y + wave), 'ice', 4)
        c.fill(inner & (yy == y + 1 + wave), 'water', 4)


def flat_coins(c, x, y, n, w=7, ramp='crown'):
    """A pile of `n` coins lying flat, its lowest rim at y."""
    for i in range(n):
        dx = (0, 1, 0, -1)[i % 4] if w > 7 else (0, 1, 0)[i % 3]
        top = y - 2 * i - 1
        c.rect(x + dx, top, x + dx + w - 1, top, C(ramp, 3)); c.rect(x + dx, top + 1, x + dx + w - 1, top + 1, C(ramp, 1))
        c.rect(x + dx, top, x + dx + 1, top, C(ramp, 4)); c.dot(x + dx + w - 1, top, C(ramp, 2))
    c.rect(x + dx, top - 1, x + dx + w - 1, top - 1, C(ramp, 4)); c.rect(x + dx + 1, top - 2, x + dx + w - 2, top - 2, C(ramp, 4)); c.rect(x + dx + 2, top - 1, x + dx + w - 3, top - 1, C(ramp, 3))


COIN = '''
..4444..
.455443.
45443332
44422331
44322331
43333321
.332222.
..2211..'''.split()


def small_gold(c):
    lay(c, lambda n: flat_coins(n, 7, 9, 3), line=('crown', 0))
    lay(c, lambda n: n.map(1, 5, COIN, key(crown='012345')), line=('crown', 0))
    lay(c, lambda n: n.map(8, 11, ['.4443.', '445333', '.2221.'], key(crown='012345')), line=('crown', 0))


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
    'fountain_guard': small_fountain,
    'saltwood_buckler': by_hand('''
.....55.33...
..5.144144.4.
.441441441443
.441441441443
5441gHhg41433
544gHhGgG1432
544gHGGgG1432
544ggGgGg1332
5441gggg41332
.341441441332
.341441341332
..3.341331.3.
....33.32....''', drift='012345', water='..gGHh'),
    'blackiron_bulwark': by_hand('''
...444443..
..43333332.
.4322222321
42222222221
44343434321
42222522221
42225252221
42252225221
42225552221
42222222221
44343434321
42ww2222221
42w22222221
33333333221''', blackiron='.1234', iron='....5.', ivory='...w'),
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
.4KykkkkkkyK2.
.4KykkfkkkyK2.
.4KykffkkkfK2.
.4KfkfFfkkfK2.
.4KfkfFFfkfK2.
.4KfkfFFfkyK2.
..4ykkfFkkyK..
..4yKkkkkKy2..
...4kyKkyk2...
....4kKk22....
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
.4YYyyYo2.
.4YyFFyo2.
.4YFFFyo2.
.4YyFFyo2.
.4oywwoo2.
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
jjjjjjjjjjjjjj''', oak='.12345w', iron='.j.iIb'),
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
    'gold_pile': small_gold,
    'lich_crown': by_hand('''
......54......
4.....43.....3
3.....43.....2
44.4.5443.3.32
.434.4rr3.332.
.43445rR34332.
.544444333322.
.544443333322.
.111111111111.
.4r44Rr33r322.
.4r44rr33r322.
.332222222211.
..1111111111..''', tarnish='012345', red='.r.R'),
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
    'guard_badge': by_hand('''
...5.54.4...
...555444...
..45554433..
.4kk5443kk2.
4kkk5443kkk2
4kkk5443kkk2
4kkk5kk3kkk2
4kkk5kk3kkk2
4kkk5443kkk2
.4k555443k2.
.33kkkkkk22.
..33222222..
....2221....''', oldgold='012345', slate='.k'),
}

# --- large -------------------------------------------------------------------------------------------------------------
YY, XX = np.mgrid[0:28, 0:28]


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


def rivet(c, x, y, ramp, light=5, dark=1):
    c.dot(x, y, C(ramp, light)); c.dot(x + 1, y, C(ramp, light - 1)); c.dot(x, y + 1, C(ramp, light - 1)); c.dot(x + 1, y + 1, C(ramp, dark))


HEATER = [11] * 12 + [10] * 3 + [9] * 2 + [8] * 2 + [7, 6, 5, 4, 3, 2, 1]


def tower_shield(c):
    """Plates laid like stones, and something green has already moved in."""
    m = plate(12.5, 1, [6, 8, 9] + [10] * 20 + [9, 8, 6])
    face = rimmed(c, m, 'stone')
    c.fill(face, 'stone', 3)
    for j, y in enumerate((3, 8, 13, 18, 23)):
        row = face & (YY >= y) & (YY < y + 5)
        c.fill(row & (YY == y), 'stone', 4)
        for x in (((9, 17), (5, 13, 21))[j % 2]):
            c.fill(row & (XX == x), 'stone', 1); c.fill(row & (XX == x + 1) & (YY < y + 4), 'stone', 4)
            c.fill(row & (XX == x - 1) & (YY > y), 'stone', 2)
        c.fill(row & (YY == y + 4), 'stone', 1)
    c.fill(face & (XX > 18) & (c.c == C('stone', 3)), 'stone', 2)
    c.fill(face & ~move(face, 0, 1), 'stone', 1)
    c.fill(ellipse(28, 28, 12.5, 12.5, 5.4, 5.4), 'stone', 1)
    c.fill(ellipse(28, 28, 12.5, 12.5, 4.6, 4.6), 'stone', 4 - lit(XX, YY, 12.5, 12.5, 0, 3))
    c.map(10, 10, ['.55.', '555.', '55..'], key(stone='.....5'))
    c.map(16, 20, ['...g.g', '.g.Gg.', '..GgG.', '.GmGmg'], key(moss='..mGg'))


def steel_shield(c):
    """The sword it shares a wall with is in its spine."""
    m = plate(12.5, 1, HEATER)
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


def weave(c, m, cell, ramp, cx, cy, x0=0, y0=0):
    """Reeds over and under one another, `cell` px to a reed."""
    a, b = (XX + x0) // cell, (YY + y0) // cell
    across = (a + b) % 2 == 0
    along = np.where(across, (YY + y0) % cell, (XX + x0) % cell)
    ends = np.where(across, (XX + x0) % cell, (YY + y0) % cell)
    t = np.array([4, 4, 3, 1] if cell == 4 else [4, 3, 1])[along] - ((ends == cell - 1) & (along < cell - 1))
    c.fill(m, ramp, t + (lit(XX, YY, cx, cy, -7) == 0) - (lit(XX, YY, cx, cy, 9) == 1))


def reed_buckler(c):
    """Marsh reeds on a bound hoop, the last of them not cut yet."""
    cx = cy = 13
    m = ellipse(28, 28, cx, cy, 12.4, 12.4)
    for x0, y0, x1, y1, t in ((20, 20, 26, 24, 4), (19, 22, 24, 26, 3), (18, 23, 20, 26, 2)):
        c.line(x0, y0, x1, y1, C('khaki', t))
    c.fill(m, 'umber', 3 - lit(XX, YY, cx, cy, -5, 6))
    inner = ellipse(28, 28, cx, cy, 9.6, 9.6)
    c.fill(m & ~inside(m, 1) & (lit(XX, YY, cx, cy, -8) == 0), 'umber', 4)
    c.fill(ellipse(28, 28, cx, cy, 10.4, 10.4), 'umber', 0)
    weave(c, inner, 4, 'khaki', cx, cy, 1, 1)
    for i in range(16):
        a = np.radians(i * 22.5 + 8)
        x, y = cx + 11.4 * np.cos(a), cy + 11.4 * np.sin(a)
        c.line(x - np.cos(a), y - np.sin(a), x + .6 * np.cos(a), y + .6 * np.sin(a), C('khaki', 4 if np.cos(a) + np.sin(a) < .3 else 2))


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


KEEP = """
ww..ww..wW
wwwwwwwwwW
wwwwwwwwwW
.wwwwwwwW.
.wwwkkwwW.
.wwwkkwwW.
.wwwkkwwW.
.wwwwwwwW.
.wwwwwwwW.
.wwkkkkwW.
.wwkkkkwW.
wwwkkkkwwW
wwwkkkkwwW""".split()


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
    for x, y in ((6, 2), (18, 2), (3, 15), (21, 15), (12, 24)):
        c.dot(x, y, C('copper', 5)); c.dot(x + 1, y, C('copper', 1))
    for x, y in ((18, 16), (17, 17), (6, 19)):
        c.dot(x, y, C('wine', 1))


def warden_kite(c):
    """The tower has been rained on for longer than anyone has served under it."""
    m = plate(12.5, 1, [5, 7, 8] + [9] * 9 + [8] * 3 + [7] * 2 + [6] * 2 + [5] * 2 + [4, 3, 3, 2, 1])
    face = rimmed(c, m, 'slate', 4, 2)
    c.fill(face, 'slate', np.where(XX + YY * .4 < 17, 3, 2))
    c.fill(face & ~move(face, 1, 1), 'slate', 2)
    t = Cel(28, 28)
    t.map(8, 6, [r.replace('k', '.') for r in KEEP], key(slate='....w', mist='.W'))
    worn = (XX * 5 + YY * 3) % 17 < 2
    c.fill(t.a & face & ~worn, 'slate', np.where(XX + YY * .4 < 17, 4, 3))
    for x, y in ((6, 2), (3, 8), (21, 8), (5, 17), (19, 17)):
        rivet(c, x, y, 'slate', 5, 1)
    c.line(10, 21, 13, 23, C('slate', 1)); c.line(15, 19, 16, 20, C('slate', 1))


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
    """What the tide brought: five planks of five boats, and a season's glass."""
    disc = ellipse(28, 28, 13, 13.5, 12.4, 12.6)
    top, foot = (5, 2, 1, 3, 4), (22, 26, 25, 26, 21)
    for i in range(5):
        x0 = 1 + i * 5
        plank = disc & (XX >= x0) & (XX < x0 + 5) & (YY >= top[i]) & (YY <= foot[i])
        c.fill(plank, 'drift', 4 - (i > 2)); c.fill(plank & (XX == x0), 'drift', 5 - (i > 2)); c.fill(plank & (XX == x0 + 4), 'drift', 1)
        c.fill(plank & (XX == x0 + 2) & ((YY + i * 5) % 11 < 6), 'drift', 3 - (i > 2))
        c.fill(plank & (YY == foot[i]), 'drift', 2)
    ring = ellipse(28, 28, 13, 13.5, 8.6, 8.6)
    c.fill(ring, 'drift', 1)
    for i in range(10):
        a = np.radians(i * 36)
        x, y = int(round(12 + 6.6 * np.cos(a))), int(round(12.5 + 6.6 * np.sin(a)))
        ramp, t = (('water', 4), ('mist', 3), ('gel', 4), ('water', 3), ('ice', 2))[i % 5]
        c.rect(x, y, x + 2, y + 2, C(ramp, t - 1)); c.rect(x, y, x + 1, y + 1, C(ramp, t)); c.dot(x, y, C(ramp, 5))
    c.fill(ellipse(28, 28, 13, 13.5, 4.4, 4.4), 'water', 4 - lit(XX, YY, 13, 13.5, -2, 3))
    c.map(11, 11, ['55', '5.'], key(water='.....5'))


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
    c.map(4, 23, ['wW..w', '.w.ww'], key(ivory='..Ww'))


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
        c.fill(face & (XX == x), 'soot', 2)
    seam = np.array([0, 0, 1, 1, 0, 0, 0, 1, 1, 1, 0, 0, -1, -1])[YY % 14]
    for x, hot in ((7, 1), (12, 2), (17, 1)):
        c.fill(face & (XX == x + seam), 'flame', np.where(np.abs(YY - 13) < 7, hot, 0))
    c.map(8, 7, """
.....y....
....yy....
....yfy...
..y.yfy...
..yyffy.y.
.yyfFfyyy.
.yfFFffyy.
.yfFFFfyy.
.yfFFFfy..
..yfFFfy..
...yffy...""".split(), key(flame='.yfF'))


LARGE = {n: globals()[n] for n in SMALL if n in globals()}
