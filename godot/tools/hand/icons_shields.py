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


def scales(c, mask, rows, w, h, step, ramp='ember'):
    """Rows of scales, the upper over the lower: (the first one's middle, how many, the row's top) each."""
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    for x0, n, top in rows[::-1]:
        for i in range(n):
            cx = x0 + i * step
            shape = lambda a, b: (np.abs(xx - cx) / a) ** 2.4 + (np.clip(yy - top, 0, None) / b) ** 1.8 <= 1
            under = shape(w / 2 + .9, h + 1) & (yy >= top) & mask
            one = shape(w / 2, h) & (yy >= top) & mask
            c.fill(under, ramp, 1)
            c.fill(one, ramp, 4)
            c.fill(one & (xx - cx + (yy - top) * .4 > w * .3), ramp, 3)
            c.fill(one & (xx - cx - (yy - top - h) * .5 < 0) & (yy > top + h * .3), ramp, 5)
            c.fill(one & (yy < top + h * .25), ramp, 2)


def small_cinderscale(c):
    m = np.ones((c.h, c.w), bool)
    m[:1], m[-1:], m[:, :1], m[:, -1:] = 0, 0, 0, 0
    scales(c, m, [(3, 3, 1), (1, 4, 4), (3, 3, 7), (5, 2, 9), (7, 1, 11)], 3, 3, 4)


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
LARGE = {}
