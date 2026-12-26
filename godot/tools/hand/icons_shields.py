"""Shields, wards, lanterns, strongboxes and gold, small and large (icons.py packs them)."""
from things_shapes import *

YY, XX = np.mgrid[0:28, 0:28]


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
    """Each row half a scale along from the one it covers."""
    row = (YY[:16, :16] - 1) // 3
    x, y = (XX[:16, :16] - 1 + 2 * (row % 2)) % 4, (YY[:16, :16] - 1) % 3
    half = np.array([0] + [6.5] * 8 + [5.5, 4.5, 4.5, 3.5, 2.5, .5, 0])[:16]
    m = np.abs(XX[:16, :16] - 7) < half[:, None]
    t = np.array([[1, 4, 4, 3], [1, 5, 4, 3], [3, 1, 4, 1]])[y, x]
    c.fill(m, 'ember', np.where((XX[:16, :16] > 9) & (t > 2), t - 1, t))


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
5441gHHg41433
WhggHhHgGgHhG
gGHgHHggGHhgg
544ggGgGg1332
5441GggG41332
.341441441332
.341441341332
..3.341331.3.
....33.32....''', drift='012345', water='..gGHh', mist='....W'),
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
...sSSSss...
...sSSSss...
....SSss....
..45554433..
.4533333332.
453r3r3r3322
433YYYYyr321
433rYYyrr321
432rYYyrr321
432rYYyrr321
432YYYYyr321
.432rrrr321.
..33222211..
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
    c.map(16, 7, ['1....1', '1yfyf1', '1OoOo1', '.1noO1', '..1o1.'], key(ember='.1', oak='n.oO', flame='fy'))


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
    side = XX + YY * .4 < 18
    c.fill(face, 'slate', np.where(side, 3, 2))
    c.fill(face & ~move(face, 1, 1), 'slate', 1)
    t = Cel(28, 28)
    t.map(8, 5, KEEP, {'w': 1, 'W': 0, 'k': -1})
    chips = Cel(28, 28)
    chips.map(8, 5, """
........xx
.........x
xx........
xx........
..........
......xx..
.......x..
..x.......
.xx.......
..........
...x....xx
.......xx.
xx.....x..""".split(), {'x': 1})
    c.fill(t.a & ~chips.a, 'slate', np.where(side, 5, 4) - (t.c == 0))
    for x, y in ((5, 3), (3, 9), (21, 9), (5, 17), (19, 17)):
        c.dot(x, y, C('slate', 5)); c.dot(x, y + 1, C('slate', 1))
    c.line(10, 20, 12, 22, C('slate', 1)); c.line(11, 20, 13, 22, C('slate', 4)); c.line(15, 20, 16, 21, C('slate', 1))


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
    band = disc & (YY > 10) & (YY < 17)
    c.fill(band, 'drift', 1)
    x = 1
    for i, w in enumerate((3, 2, 4, 3, 3, 2, 4, 3)):
        ramp, t = (('water', 4), ('mist', 3), ('gel', 4), ('water', 3), ('ice', 2))[i % 5]
        for y in (11, 14) if i % 2 else (11,):
            high = 2 if i % 2 else 5
            piece = band & (XX >= x) & (XX < x + w - (w > 2)) & (YY >= y) & (YY < y + high) & (YY > 10) & (YY < 16)
            c.fill(piece, ramp, t); c.fill(piece & ~move(piece, 1, 1), ramp, 5); c.fill(piece & ~move(piece, -1, -1), ramp, t - 1)
        x += w
    c.fill(ellipse(28, 28, 13, 13.5, 6.4, 6.4), 'drift', 1)
    glass = ellipse(28, 28, 13, 13.5, 5.4, 5.4)
    c.fill(glass, 'water', 4 - lit(XX, YY, 13, 13.5, -2, 4))
    c.fill(glass & ~ellipse(28, 28, 12, 12.5, 5, 5), 'water', 4)
    c.map(10, 10, ['.555', '555.', '55..'], key(water='.....5'))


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
    c.map(5, 4, """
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
    c.map(14, 13, """
kk.....
kKk....
.kdt...
...tT..
....tv.
.....Vv
.....vV""".split(), key(tar='.kK', timber='..d.tT', snow='...v.V'))
    c.map(6, 3, ['..55', '.55.', '55..'], key(ice='.....5'))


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
    c.fill(m & (np.abs(XX - 13.5) < 1 + (YY - 9) * .18) & (YY > 9), 'gloom', 0)
    yoke = m & (YY > 4) & (YY < 16 - np.abs(np.abs(XX - 13.5) - 7) * .5) & (np.abs(XX - 13.5) > 1)
    letters = key(gloom='01234')
    for j, top in reversed(list(enumerate((4, 7, 10, 13)))):
        for x in range(-1 - 2 * (j % 2), 28, 4):
            one = Cel(28, 28)
            one.map(x, top, ['12221', '14331', '14321', '.131.', '..0..'], letters)
            one.c[~yoke] = -1
            c.put(one, 0, 0)
    c.map(8, 1, """
..44444433..
.4430000332.
44300000032.
443000000322
.4430000332.
..44yYy332..
....YyY.....""".split(), key(gloom='0.234', gilt='..y.Y'))
    c.map(2, 5, MOSS, key(moss='.nmMG'))
    c.map(16, 5, [r[::-1] for r in MOSS[1:]], key(moss='.mmMG', leaf='..n'))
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
.....5k44k4k2.....
....5544444322....
...554444433322...
..55444344333222..
.5544444443333222.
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
.3....voyyyyyov....2.
.3..voyyYYYYYyyov..2.
.3.voy4yYYFYYYyyov.2.
.3.vy444YFFFYY4yov.2.
.3.vyy4YFFFFY444yv.2.
.3.vyyYYFFFFFY4Yyv.2.
.3.voyY4FFFFFYYyov.2.
.3.voy444FFFYYyyov.2.
.3..voy4YYFYYyyov..2.
.3....voyyyyyov....2.
.44..55444333222..22.
..44554444333332222..
....5444433333222211.
...554443333332222111
...444433333222221111
....33222222222111...""".split(), key(oldgold='012345', flame='.oyYF', mist='..v'))


def coin(c, cx, cy, r=7):
    """Struck, not cast: a raised rim, a field, and the square every mint in the valley puts there."""
    disc = ellipse(28, 28, cx, cy, r, r)
    c.fill(disc, 'crown', 3)
    c.fill(disc & ~move(disc, 1, 1), 'crown', 5)
    c.fill(disc & ~move(disc, -1, -1), 'crown', 1)
    rim = disc & ~inside(disc, 2)
    c.fill(rim & (c.c == C('crown', 3)), 'crown', np.where(lit(XX, YY, cx, cy, 2), 2, 4))
    field = inside(disc, 2)
    c.fill(field & ~move(field, 1, 1), 'crown', 2)
    c.fill(field & ~move(field, -1, -1), 'crown', 4)
    x, y = int(cx - 1.5), int(cy - 1.5)
    c.rect(x, y, x + 3, y + 3, C('crown', 2)); c.rect(x, y, x + 3, y, C('crown', 1)); c.rect(x, y, x, y + 3, C('crown', 1)); c.rect(x + 1, y + 3, x + 3, y + 3, C('crown', 4)); c.rect(x + 3, y + 1, x + 3, y + 3, C('crown', 4))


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
    lay(c, pile_of, 14, 20, 5, line=own)
    lay(c, coin, 8.5, 16.5, 7.4, line=own)
    for x, y in ((14, 10), (15, 11), (15, 12), (14, 11)):
        c.dot(x, y, C('crown', 0))
    lay(c, lambda n: (n.fill(ellipse(28, 28, 20, 23.5, 5.6, 2.6), 'crown', 4), n.fill(ellipse(28, 28, 20, 23, 4, 1.2), 'crown', 3), n.rect(16, 25, 24, 25, C('crown', 1)), n.rect(16, 22, 19, 22, C('crown', 5))), line=own)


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
    gem = ['.111.', '1Rr1.', '1rq1.', '.11..']
    for x in (5, 12, 19):
        c.map(x, 18, ['0RR0', '0Rr0', '0rq0', '.00.'], key(red='.qrR', tarnish='0'))
    c.map(12, 8, ['.RR.', 'RRrr', 'Rrrq', 'rrqq', '.qq.'], key(red='.qrR'))
    for x, y in ((1, 4), (6, 6), (13, 1), (20, 6), (25, 4)):
        c.rect(x, y, x + 1, y + 1, C('tarnish', 4)); c.dot(x, y, C('tarnish', 5)); c.dot(x + 1, y + 1, C('tarnish', 2))


def purse(c, cx, foot, rx, high, ramp, tones, cord):
    """Soft leather, full, and its neck choked twice."""
    dark, mid, light = tones
    body = (((XX - cx) / rx) ** 2 + ((YY - foot + high * .42) / (high * .46)) ** 2 <= 1) & (YY <= foot)
    neck = np.abs(XX - cx) < np.where(YY < foot - high * .86, rx * .5, rx * .34)
    neck &= (YY <= foot - high * .7) & (YY > foot - high * 1.12)
    tie = foot - int(high * .84)
    c.fill(body | neck, ramp, mid)
    c.fill((body | neck) & (lit(XX, YY, cx, foot - high * .4, 4) == 1), ramp, dark)
    c.fill(body & (lit(XX, YY, cx, foot - high * .45, -4) == 0) & inside(body, 1), ramp, light)
    c.fill(neck & (XX < cx - 1), ramp, light)
    for dx, n in ((-3, 3), (0, 5), (3, 3)):
        c.rect(int(cx + dx * .7), tie + 2, int(cx + dx * .7), tie + n, C(ramp, dark))
    c.rect(int(cx - rx * .4), tie, int(cx + rx * .4), tie + 1, C(cord, 2)); c.rect(int(cx - rx * .4), tie, int(cx), tie, C(cord, 3))
    for dx in (-2, 1, 3):
        c.dot(int(cx + dx), foot - int(high * 1.12), -1)


def smugs_bribes(c):
    """Two purses, one key."""
    own = ('ink', 0)
    lay(c, purse, 19, 23, 7, 19, 'hide', (2, 3, 4), 'gilt', line=own)
    lay(c, purse, 9, 24, 8, 18, 'moss', (1, 2, 3), 'red', line=own)
    lay(c, lambda n: n.map(13, 20, """
.443.......
4...3......
4...3444443
4...2322323
.332....2.2""".split(), key(iron='.12345')), line=own)


def guard_badge(c):
    """What a thumb does to a tower in thirty years of nights on the wall."""
    ribbon = (np.abs(XX - 13.5) < 6 - np.clip(YY - 6, 0, 3)) & (YY > 0) & (YY < 10)
    c.fill(ribbon, 'slate', 3 - lit(XX, YY, 13.5, 5, 3)); c.fill(ribbon & (np.abs(XX - 12.5) < 1), 'slate', 4); c.fill(ribbon & (YY == 1), 'slate', 4)
    disc = ellipse(28, 28, 13.5, 17, 9.8, 9.6)
    c.fill(disc, 'oldgold', np.where(lit(XX, YY, 13.5, 17, 2), 2, 4))
    c.fill(disc & ~move(disc, 1, 1), 'oldgold', 5); c.fill(disc & ~move(disc, -1, -1), 'oldgold', 1)
    field = ellipse(28, 28, 13.5, 17, 7.6, 7.4)
    c.fill(field, 'oldgold', 1); c.fill(field & ~move(field, -1, -1), 'oldgold', 3)
    c.map(9, 12, """
44.44.43
44444443
.444443.
.455443.
.555443.
.555443.
.454433.
44411433
44411433""".split(), key(oldgold='012345'))


def caravan_strongbox(c):
    """Whatever it was, it had time, and it did not like iron."""
    box, lid = np.zeros((28, 28), bool), np.zeros((28, 28), bool)
    lid[3:11, 2:26] = 1; lid[3, 2:4] = lid[3, 24:26] = lid[4, 2] = lid[4, 25] = 0
    box[11:25, 2:26] = 1
    c.fill(lid, 'oak', 4); c.fill(lid & (YY > 6), 'oak', 3); c.fill(lid & (YY == 6), 'oak', 2); c.fill(lid & (YY == 3), 'oak', 5)
    c.fill(box, 'oak', 3); c.fill(box & (XX > 20), 'oak', 2); c.fill(box & ((YY == 15) | (YY == 19)), 'oak', 1); c.fill(box & ((YY == 16) | (YY == 20)) & (XX < 18), 'oak', 4)
    for x in (5, 20):
        c.rect(x, 3, x + 2, 24, C('iron', 2)); c.rect(x, 3, x, 24, C('iron', 4)); c.rect(x + 2, 3, x + 2, 24, C('iron', 0))
        for y in (5, 13, 18):
            c.dot(x + 1, y, C('iron', 4)); c.dot(x + 1, y + 1, C('iron', 1))
    c.rect(2, 10, 25, 11, C('iron', 3)); c.rect(2, 11, 25, 11, C('iron', 1)); c.rect(2, 10, 14, 10, C('iron', 4)); c.rect(2, 23, 25, 24, C('iron', 2)); c.rect(2, 24, 25, 24, C('iron', 0))
    c.map(10, 9, """
.44443.
4433332
43kkk32
43kkk32
433k332
433k332
433k332
4333322
.32221.""".split(), key(iron='.12345'))
    c.map(10, 2, ['.......', '..www..', '.w.w.w.', '.wwwww.', '.w.w.w.', '..www..'], key(ivory='...w'))
    gone = ellipse(28, 28, 26, 2, 3.4, 2.8) | ellipse(28, 28, 26, 6, 2.6, 2) | ellipse(28, 28, 22.4, 2, 2, 2)
    c.fill(grow(gone) & c.a, 'oak', 5)
    c.c[gone] = -1


def biscuit_tin(c):
    """It was somebody's best tin; the note is folded once."""
    lay(c, lambda n: n.map(15, 1, """
...wwww...
..wwwwwww.
.wwmmwwwwW
.wwwwmmwW.
wwmmwwwwW.
wwwwmmwW..
.wwwwwWW..""".split(), key(ivory='..Ww', umber='..m')), line=('ink', 0))
    tin = np.zeros((28, 28), bool); tin[10:26, 3:24] = 1; tin[25, 3] = tin[25, 23] = 0
    c.fill(tin, 'woad', 2); c.fill(tin & (XX < 6), 'woad', 3); c.fill(tin & (XX > 20), 'woad', 1); c.rect(3, 10, 23, 10, C('woad', 0))
    c.rect(2, 6, 24, 9, C('woad', 3)); c.rect(3, 5, 23, 6, C('woad', 4)); c.rect(2, 9, 24, 9, C('woad', 1)); c.rect(20, 7, 24, 8, C('woad', 2)); c.rect(3, 7, 6, 7, C('woad', 4))
    c.rect(7, 12, 19, 23, C('ivory', 3)); c.rect(7, 23, 19, 23, C('ivory', 2)); c.rect(19, 12, 19, 23, C('ivory', 2))
    c.map(8, 13, """
...tttt...
.tTTTTTtt.
.TTuTTuTt.
tTTTTTTTtt
tTuTuTuTts
tTTTTTTtts
.TTuTTutt.
.ttTTttts.
...ssss...""".split(), key(umber='.us.', hide='...tT'))
    for x, y, n in ((3, 23, 2), (3, 22, 1), (21, 24, 2), (22, 12, 1), (13, 5, 3), (2, 8, 1)):
        c.rect(x, y, x + n, y, C('rust', 3)); c.rect(x, min(25, y + 1), x + n - 1, min(25, y + 1), C('rust', 2))


LARGE = {n: globals()[n] for n in SMALL if n in globals()}
