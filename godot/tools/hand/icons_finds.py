"""Finds and materials, small and large (icons.py packs them): stones, a pearl, bones, ore, and the medals of the deeds.

What each is made of is said by its light: sharp on a cut stone, soft on a pearl, none on bone, a warm heart in what came off the mountain.
"""
from things_shapes import *
from icons_shields import by_hand, inside

YY, XX = np.mgrid[0:28, 0:28]


def spans(size, y0, rows):
    """A mask from the left and right end of each of its rows."""
    m = np.zeros((size, size), bool)
    for j, (l, r) in enumerate(rows):
        m[y0 + j, l:r + 1] = True
    return m


def edges(m):
    """Its upper left edge, its lower right one."""
    return m & ~move(m, 1, 1), m & ~move(m, -1, -1)


# ------------------------------------------------------------------ stones, bones, iron

def panes(c, a, b, wide=1):
    """Two bits of glass the sea has had for years, one half over the other: frost on their edges, and one sees through."""
    for m, over in ((a, np.zeros_like(a)), (b, a)):
        near, far = edges(m)
        if over.any():
            c.fill((move(m, -1, 0) | move(m, 0, -1)) & over & ~m, 'water', 2)
        c.fill(m, 'water', np.where(over, 3, 4))
        for _ in range(wide - 1):
            near = near | grow(near) & m
        c.fill(near, 'water', np.where(over & ~grow(~over), 4, 5))
        c.fill(far, 'water', np.where(over, 2, 3))


def cut(c, size, pts, ramp, t):
    """One flat of a stone."""
    c.fill(poly(size, size, pts), ramp, t)


def ore(c, size, at, rim, near, low):
    """A lump as the pick left it: four flats, and in the crack between two of them what it was poured for."""
    rim = [(x + at, y + at) for x, y in rim]
    a, b, d, e, f, g, h, i = rim
    near, low = (near[0] + at, near[1] + at), (low[0] + at, low[1] + at)
    cut(c, size, rim, 'blackiron', 1)
    cut(c, size, [i, near, low, g, h], 'blackiron', 2)
    cut(c, size, [i, (i[0] * .4 + near[0] * .6, i[1] * .4 + near[1] * .6), h], 'blackiron', 3)
    cut(c, size, [a, b, d, near, i], 'blackiron', 3)
    cut(c, size, [a, b, near, i], 'blackiron', 4)
    c.line(*near, *low, C('ember', 4))


SMALL = {
    'gem': by_hand('''
...dddddd...
..vddddddc..
.wvddddddcc.
cccwwbbbbaaa
cccwbbbbbaaa
cccbbbbbcaaa
cccbbbbccaaa
cccbbbccdaaa
cccbbccddaaa
bccbccdddaaa
.bbbbbbbbaz.
..baaaaaaz..
...aaaaaa...''', jelly='abcd', water='....vw', leaf='.z'),
    'sea_glass': lambda c: panes(c, spans(16, 1, [(8, 10), (5, 12), (3, 13), (1, 13), (1, 13), (1, 12), (1, 11), (2, 10), (2, 9), (3, 8), (3, 6)]), spans(16, 7, [(7, 10), (6, 13), (6, 14), (6, 14), (7, 14), (8, 13), (10, 12)])),
    'pearl': by_hand('''
.....4443.....
..44.4443.43..
.444244432433.
44442444324333
44444244324333
34444kkkk43332
4324kwwwwk3432
443kwwwwwvk332
.43kwwwwvvk32.
.kkkwwwvvukkk.
4444kwvvul4332
.44433kkk3332.
...33333322...''', pallor='...uvw', copper='..234', lilac='...l'),
    'rattles_jawbone': by_hand('''
............33
.........2.332
.........32321
.........32221
.........32221
T.T.TT.TT32221
T.T.Tt.Tt32221
33333333332221
32222222222221
2222222222221.
222222222111..
.2221111......
..11..........''', ivory='.123T', pallor='....t'),
    'black_ingot': by_hand('''
....333333333.
...33333333332
..333333333321
.4444444444211
.2222222222211
24222422242211
22242224222e11
2222222222211.
11111111111...''', blackiron='01234', ember='....e'),
    'old_steel': by_hand('''
45............
5443..........
.5443.5.......
..54R3.543....
...5RR3.5443..
....5443.54R3.
.oo..5443.5RR3
oRqRo.5443.543
RqRRqR.54R3.4.
qRRqRRo.5R.3..
RRqRRqRR.4....
.RqRRqRRq.....
.rRRqRRqr.....
..rr.rr.r.....''', iron='.12345', rust='.qrRo'),
    'blackiron_ore': lambda c: ore(c, 16, 1, [(5, 0), (9, 0), (12, 3), (13, 8), (11, 12), (3, 12), (0, 9), (1, 4)], (7, 4), (6, 9)),
    'pebbles_pebble': by_hand('''
....44433.....
...4554433....
..445544333...
..4444433332..
..4443333322..
..3333333222..
g..332222221.g
gR.k222221k.rg
.RRkkkkkkkkRr.
.oRRRRRRRRRrr.
RoRRRRRRRRrrrr
gRRRrrrrrrrrrg
g.rrrrrrrrrr.g''', oldhide='.12345', madder='..rRo', gilt='...g'),
    'dragon_scale': by_hand('''
.....ff.....
....4fe3....
...54ee32...
..54443322..
.5444433222.
544444332222
534444332212
553444332122
.5534433122.
..55343122..
...553122...
....5522....
.....52.....''', oxblood='012345', ember='....e', flame='.f'),
    'ember_shard': by_hand('''
.....5........
....554.......
...55443......
..5554432.....
..5y54432..4..
..5y54432.443.
..5y5443244432
4.5y5443254432
435y5443254432
435y5443254432
435y5443254432
c3554433253332
bccb3322bb32cb
.bcccbbbcccbb.''', ember='..2345', flame='..y', cinder='.bc'),
    'imp_horn': by_hand('''
...5..........
..54..........
..543.........
.544..........
.543..........
.5443.........
.3443.........
.54332........
..544322......
..53443332....
...5434432ee..
....4434432ffe
......3322eee.
..........22..''', ash='..2345', ember='....e', flame='.f'),
    'medal_every_bounty': by_hand('''
.RRLRR..rrlrr.
..RRLRRrrlrr..
...RRLRrlrr...
....RRLlrr....
44444444444443
4tttttttttttt3
4tpnptpnptpnp3
4tppptppptppp3
4sppqsppqsppq2
4tttttttttttt2
4uuuuuuuuuuuu2
33222222222222''', madder='.rR', copper='..lL', gilt='..234', oak='.stuqp', rust='.n'),
    'medal_slayer': by_hand('''
.RRLRR..rrlrr.
..RRLRRrrlrr..
...RRLRrlrr...
....RRLlrr....
....444433....
...4kbkkbk3...
..4bkbkkbkb2..
..4bkkkkkkb2..
..4kkbbbbkk2..
..3kbbbbbbk2..
..3kkbbbbkk2..
...33222222...
...TT.TT.TT...
...t..t...t...''', robe='.rR', oxblood='...lL', iron='..234', jet='..k', straw='...b', ivory='..tT'),
    'medal_dressed': by_hand('''
.RRLRR..rrlrr.
..RRLRRrrlrr..
...RRLRrlrr...
....RRLlrr....
..5555555554..
..5BBBBssss3..
..5BBBBssss3..
..5BBBBssst3..
..4ssssBBBb2..
..4ssssBBbb2..
...4sssBBb2...
....4ssBb2....
.....4sb2.....
......42......''', woad='.bB', blue='.rR', slate='...lL', iron='..2345', silver='..ts'),
    'medal_seen_all': by_hand('''
.RRLRR..rrlrr.
..RRLRRrrlrr..
...RRLRrlrr...
....RRLlrr....
..www....vvv..
GwwwwwkvwwwvvG
GwwjjwkvhhhwvG
GwjjjJkvwwwwvG
GwjJJJkvhhwwvG
GwwwwwkvwwwvvG
GwbbwwkvhhwvvG
GvvwwwkvwwvvvG
GGGGvvkvvGGGGg
..gGGGkGGGgg..''', pine='.rR', deep='.gG.l', leaf='....L', ivory='...vw', oak='.k.bh', moss='..Jj'),
    'medal_letters': by_hand('''
.RRLRR..rrlrr.
..RRLRRrrlrr..
...RRLRrlrr...
....RRLlrr....
55555555555554
54333333333342
54543333334342
54454333345332
54445444454332
54444rRR444332
54445rrR544332
54454444454332
54544444444442
44333333333332''', iron='..2345', red='.rR', linen='...lL'),
    'medal_full_house': by_hand('''
.RRLRR..rrlrr.
..RRLRRrrlrr..
...RRLRrlrr...
....RRLlrr....
......43......
....444332....
...44433322...
.444444333322.
44444443333322
..wyywyywyyv..
..wyywyywyyv..
..wwwwwwwwvv..
..wyywyywyyv..
..vvvvvvvvvv..''', water='.rR.L', tide='...l', madder='..234', flame='...y', oldcopper='..vw'),
    'medal_threads': by_hand('''
.RRR......RRr.
RLLRR....RLLRr
RLrrRR..RRrrRr
RRrrRRLRRRrrRr
.RRRRRLrRRRRr.
..RRr.Rr.RRr..
.RRr.4443.RRr.
RRr.422223.RRr
Rr.42443323.Rr
...42433322...
...42433322...
...32333222...
....322222....
.....2222.....''', wine='.rRL', gilt='..234'),
    'medal_postmaster': by_hand('''
.RRLRR..rrlrr.
..RRLRRrrlrr..
...RRLRrlrr...
....RRLlrr....
ww.ww.ww.ww.ww
wBBBBBBBBBBGBw
.BBggGBBBBgGB.
wBgBBBgBBggGBw
wBgBBBgggggGBw
.BgBBBhBBghGB.
wBBghhBBBBhGkw
wggBBBBBBBBhkk
.BBBBBBBBBBkek
ww.ww.ww.ww.k.''', gilt='..hgG', straw='.lr.L', gold='....R', woad='.B', ivory='....w', cinder='.k', ember='....e'),
    'medal_reach_lit': by_hand('''
.RRLRR..rrlrr.
..RRLRRrrlrr..
...RRLRrlrr...
....RRLlrr....
...44444443...
..4nnnnnnnn3..
.4nnnnnwnnnn3.
.4nnnnwwpnnn3.
.4nnnmMwppnn2.
.4nnmMMpppnn2.
.3ryrrrrrrrr2.
.3roryorYyrr2.
..3rrrrryor2..
...33222222...''', regal='.nrR', lilac='..l', votive='..L', gilt='..234', flame='.oyY', slate='.pmM', snow='....w'),
    'medal_keepsakes': by_hand('''
.RRLRR..rrlrr.
..RRLRRrrlrr..
...RRLRrlrr...
....RRLlrr....
...iiiiiiii...
..i.sSSs...i..
.i..Sssswv..i.
.i...oowwv..i.
.BBBBBbbbbbmm.
.IIIIIiiiiijj.
..BbmbbbmbmM..
..BbmbbbmbmM..
..IIIIiiiijj..
...BmbbbmbM...''', ash='..rR', cinder='....lL', iron='.jiI', silver='..s.S', oak='.Mmbo', timber='....B', ivory='...vw'),
}



# ------------------------------------------------------------------ large

def gem(c):
    """Cut in steps, and without a flaw: in its depth lies the gold of whoever looked last."""
    x, y, s = XX - 13.5, YY - 13.5, 17.
    away = np.stack([x + 11.5, y + 13, 11.5 - x, 13 - y, (x + y + s) / 1.41, (y - x + s) / 1.41, (x - y + s) / 1.41, (s - x - y) / 1.41])
    side, deep = away.argmin(0), away.min(0)
    stone, first, table = deep > -.1, deep > 3.2, deep > 5.6
    # left, top, right, bottom, then the corners: upper left, upper right, lower left, lower right
    c.fill(stone, 'jelly', np.array([2, 3, 0, 0, 3, 2, 1, 0])[side])
    c.fill(stone & (side == 4), 'water', 5)
    c.fill(first, 'jelly', np.array([1, 1, 2, 2, 1, 1, 2, 3])[side])
    c.fill(table, 'jelly', np.select([x + y < -1, x + y < 5], [1, 2], 3))
    gleam = table & (np.abs(x + y + 5) < 1.5) | table & (np.abs(x + y + 1.5) < .6)
    c.fill(gleam & (y < 2) & (x < 4), 'water', 4)


def sea_glass(c):
    """The bottom of a bottle once: the ring it stood on is still there, for a thumb."""
    a = spans(28, 1, [(16, 19), (13, 22), (10, 24), (7, 25), (4, 25), (2, 25), (1, 24), (1, 23), (1, 22), (1, 21), (1, 20), (2, 19), (2, 18), (2, 17), (3, 16), (3, 15), (3, 14), (4, 13), (5, 11), (6, 9)])
    b = spans(28, 12, [(14, 19), (12, 23), (11, 25), (11, 26), (11, 26), (11, 26), (11, 26), (12, 26), (12, 26), (13, 25), (14, 25), (15, 24), (17, 23), (19, 21)])
    panes(c, a, b, 2)


def pearl(c):
    """Fat, and white as only the sea does it. It has a rose of its own where the shell looks in."""
    x, y = XX - 13.5, YY - 18.5
    k = np.mod(np.clip(np.arctan2(.01 - y, -x) / np.pi, 0, .999) * 7, 1)
    far = np.hypot(x / 13, y / 17.5)
    m = (y <= 0) & (far < np.where((k < .13) | (k > .87), .95, 1.02))
    c.fill(m, 'copper', np.where(k < .45, 4, 3))
    c.fill(m & (k > .84), 'copper', 2)
    c.shade(m & (np.abs(far - .74) < .03) & (k < .84), -1)
    c.fill(m & (far < .5), 'copper', 1)
    p = ellipse(28, 28, 13.5, 15.2, 6.1, 6.1)
    c.fill(grow(p) & ~p, 'ink', 0)
    ball(c, 13.5, 15.2, 6.1, 6.1, 'pallor', (5, 5, 4, 3))
    c.fill(p & (np.hypot(x + .6, YY - 14.6) > 4.4) & (np.hypot(x, YY - 15.2) < 5.6) & (x > 0) & (YY > 15), 'petal', 3)
    lip = 18.6 + 2.6 * (1 - (x / 12) ** 2)
    low = (np.hypot(x / 13, (YY - 17.5) / 8.4) < 1) & (YY >= lip)
    q = np.mod(np.clip(np.arctan2(YY - 11., -x) / np.pi, 0, .999) * 9, 1)
    c.fill(grow(low) & ~low & (YY < lip + 1), 'ink', 0)
    c.fill(low, 'copper', np.where(q < .5, 4, 3))
    c.fill(low & (q > .8), 'copper', 2)
    c.shade(low & (YY > 23), -1)
    c.fill(low & (YY < lip + 1), 'copper', 5)


def rattles_jawbone(c):
    """Between two of its teeth, a slip of paper folded small. Perhaps that's it."""
    c.map(1, 4, '''
.....................3322.
........ppp.....3...333221
........pppq....33..333221
.........pqpq...333..33221
.........ppqq...3333.32221
..........ppq...3333332221
...........pq...2333332221
T..T..T..T.TqT.T2333322221
TT.TT.TT.TTTqTTT2333222221
Tt.Tt.Tt.TTtqTTt2332222221
Tt.Tt.Tt.Tttqttt2322222211
33233233233333333222222211
33333333333333222222222211
33333333322222222222222110
3333322222222222222222110.
333222222222222222221110..
23222222222222221111100...
.22222222111111100........
..1111100.................'''.split(), key(ivory='0123T', pallor='....t', linen='....qp'))


def black_ingot(c):
    """From the seam of the Seal; the hammer struck in it has kept some of its heat."""
    c.map(1, 5, '''
.......44444444444444444..
......3333333333333333333.
.....33333333333333333333.
....333333333333333333332.
...3333333333333333333332.
..33333333333333333333321.
.444444444444444444443211.
.22222222000222222222211 1
.22222220oee32222222221111
222222220oeee3222222221111
222222200eee32222222221111
22222220eeeeo322222222111 1
222222220ee32oo32222221110
2222222223322 2oo322222110.
222222222222222oo32222110..
11111111111111111111100...'''.replace(' ', '').split(), key(blackiron='01234', ember='...oe'))


def imp_horn(c):
    """Somebody has bought one before: it came with the label still on."""
    t = np.linspace(0, 1, 120)[:, None, None]
    x, y = ((1 - t) ** 2 * p + 2 * t * (1 - t) * q + t * t * e for p, q, e in ((22, 3, 6.5), (20.5, 23, 2)))
    near = np.hypot(XX - x, YY - y) / (4.6 * (1 - t) ** .8 + .6)
    at = near.argmin(0) / 119
    light = np.take_along_axis((x - XX + y - YY) / (4.6 * (1 - t) ** .8 + .6), near.argmin(0)[None], 0)[0] * .7
    m = (near.min(0) <= 1) & (XX < 23 + (YY % 3 == 0))
    c.fill(m, 'ash', np.select([light > .4, light > -.3], [5, 4], 3))
    c.shade(m & (np.mod(at * 10 + .3, 1) < .28) & (at < .72) & (at > .1), -1)
    c.fill(m & (at < .06), 'ember', np.select([light > .4, light > -.3], [4, 4], 3))
    c.fill(m & (at < .03) & (np.abs(light) < .5), 'flame', 1)
    c.line(9, 13, 15, 8, C('umber', 2))
    c.line(6, 12, 9, 14, C('umber', 2))
    c.map(14, 2, '''
..wwwwwwwwww
.wwwwwwwwwww
wwkwwsssssww
.wwwwwwwwwwv
..wwwssswwvv
...vvvvvvvvv'''.split(), key(plaster='...vw', oak='.k.s'))


def old_steel(c):
    """Rust on all of it, but for one place where somebody with a file has been to see."""
    rag = spans(28, 11, [(3, 6), (2, 8), (1, 10), (1, 11), (1, 12), (1, 13), (1, 14), (1, 15), (1, 16), (2, 17), (2, 17), (2, 17), (3, 17), (3, 16)])
    rag |= (YY == 25) & (XX > 3) & (XX < 15) & (XX % 4 < 3)
    light, fold = XX * .8 + YY, XX + (YY - 14) * .45
    tone = np.select([light < 23, light < 32], [3, 2], 1) - ((fold > 8) & (fold < 9.6)) + ((fold >= 9.6) & (fold < 11.4))
    dash = (YY % 2 == 0) & ((XX + YY // 2 % 2 * 2) % 4 < 2) & (light > 17)  # mail, told by its rows as the coats' is
    c.fill(rag, 'rust', np.maximum(tone - dash, 0))
    c.fill(rag & ~move(rag, 1, 1) & (light < 26), 'rust', 4)
    for blade, mid, spots in (([(12, 5), (13, 3), (14, 4), (15, 1), (18, 2), (26, 10), (24, 12), (25, 14), (22, 14)], 11, ([(12, 5), (16, 3), (19, 8), (16, 9)], [(22, 9), (26, 10), (24, 12), (25, 14), (22, 14)])), ([(1, 1), (5, 2), (19, 16), (17, 17), (18, 19), (16, 18), (15, 20), (2, 6)], 0, ([(5, 3), (8, 5), (8, 8), (4, 8)], [(11, 14), (15, 13), (19, 16), (17, 17), (18, 19), (15, 20)]))):
        m, v = poly(28, 28, blade), XX - YY - mid
        c.fill(grow(m) & ~m & c.a, 'ink', 0)
        c.fill(m, 'iron', np.select([v < -2, v < 1], [4, 3], 2))
        for spot in spots:
            spot = poly(28, 28, spot) & m
            c.fill(spot, 'rust', np.select([v < -2, v < 1], [4, 3], 2))
        c.fill(m & ~move(m, 1, 0) & ~(c.c // 8 == RAMP['rust']), 'iron', 5)
        c.fill(m & ~move(m, -1, 0), 'iron', 1)
    c.map(9, 9, ['.55.', '5555', '.555', '..55'], key(iron='.....5'))


def blackiron_ore(c):
    ore(c, 28, 1, [(8, 0), (17, 0), (23, 6), (25, 15), (21, 24), (8, 24), (0, 17), (2, 7)], (13, 8), (11, 17))
    cut(c, 28, [(14, 9), (24, 7), (25, 11), (17, 14)], 'blackiron', 2)
    cut(c, 28, [(10, 24), (13, 18), (20, 21), (20, 24)], 'blackiron', 0)
    cut(c, 28, [(2, 17), (8, 15), (11, 19), (8, 23)], 'blackiron', 1)
    cut(c, 28, [(10, 1), (17, 1), (14, 4)], 'slate', 4)
    for dx, code in ((2, C('blackiron', 0)), (1, C('ember', 3)), (0, C('ember', 4))):
        for (x0, y0), (x1, y1) in (((15, 8), (12, 12)), ((12, 12), (14, 15)), ((14, 15), (10, 21))):
            c.line(x0 + dx, y0, x1 + dx, y1, code)
    c.line(13, 12, 14, 14, C('flame', 2))
    for x, y in ((5, 11), (20, 10), (17, 21)):
        c.rect(x, y, x + 1, y, C('slate', 4)); c.dot(x + 1, y + 1, C('slate', 2))


def pebbles_pebble(c):
    """The troll sleeps on stone. The pebble doesn't: its cushion has been darned by very large hands."""
    c.map(1, 15, '''
gg......................gG
gGoR..................RrGG
..oRRo..............oRRr..
..oRqRRoo........ooRRqrr..
...RRqRRRooooooooRRRqRrr..
...RRRRRRRRRRRRRRRRRRrrr..
..oRRbbbbRRRRRRRRRRRrrrr..
..oRsbbbbsRRRRRRRRrrrrrr..
..RRRbbbbRRRRrrrrrrrrrrq..
.gRRRsrrsrrrrrrrrrrrrrqqg.
gGrrr.qqqqqqqqqqqqqq.qqqGg
gg......................gG'''.split(), key(madder='.qrRo', gilt='..Gg', woad='..b', straw='...s'))
    stone = ellipse(28, 28, 13.5, 8.9, 8.6, 7.6)
    c.fill(grow(stone) & ~stone & c.a, 'ink', 0)
    ball(c, 13.5, 8.9, 8.6, 7.6, 'oldhide', (4, 3, 2, 1))
    vein = np.abs(YY - 11 - (XX - 13.5) * .35 + ((XX - 13.5) / 5.) ** 2) < .8
    c.shade(stone & vein, 1)
    c.map(8, 4, ['55.', '555', '.55'], key(oldhide='.....5'))


def dragon_scale(c):
    """A ridge down it, a lip for every century; and where it was torn off, still warm."""
    x, y = np.abs(XX - 13.5), YY - 1.
    foot = 25 - .583 * x - .042 * x * x
    top = np.clip(x - 3, 0, None) ** 1.25 * .62
    m = (y >= top) & (y <= foot) & (x < 12.6)
    left, up = XX < 14, foot - y
    c.fill(m, 'oxblood', np.where(left, 4, 2))
    c.fill(m & (x < 1), 'oxblood', np.where(left, 5, 3))
    for at in (5, 10, 15):
        c.fill(m & (up >= at) & (up < at + 1.1), 'oxblood', np.where(left, 2, 1))
        c.fill(m & (up >= at - 1) & (up < at), 'oxblood', np.where(left, 5, 3))
    c.fill(m & (up < 1.1) & (y > 11), 'oxblood', np.where(left, 5, 3))
    c.fill(m & ~move(m, 0, 1) & (x > 3), 'oxblood', np.where(left, 5, 3))
    c.map(9, 1, '''
..eyyfe...
.efyyyffe.
efffyyffee
.eeffyfee.
..eefyfe..
....eff...
....ef....
.....e....'''.split(), key(ember='....e', flame='.fy'))


def ember_shard(c):
    """The mountain has been angry in there for a long time."""
    for (ax, ay), sh, base in (((21, 8), [(18, 11), (20, 13), (23, 13), (25, 11)], 24), ((4, 13), [(2, 16), (4, 18), (7, 18), (8, 16)], 24), ((12, 1), [(8, 6), (11, 9), (15, 9), (18, 6)], 24)):
        faces = poly(28, 28, [(ax, ay), *sh, (sh[3][0], base), (sh[0][0], base)])
        c.fill(grow(faces) & ~faces & c.a, 'ember', 0)
        for a, b, down, tip in ((0, 1, 4, 5), (2, 3, 2, 3), (1, 2, 3, 4)):
            c.fill(poly(28, 28, [sh[a], sh[b], (sh[b][0], base), (sh[a][0], base)]), 'ember', down)
            c.fill(poly(28, 28, [(ax, ay), sh[a], sh[b]]), 'ember', tip)
        c.line(sh[0][0], sh[0][1], sh[0][0], base, C('ember', 5))
        c.line(*sh[1], sh[1][0], base, C('ember', 5))
    c.map(9, 11, '''
.yy.
.yy.
yYy.
yYYy
yYYy
yYYy
yYYy
yYY.
.yy.
.yy.'''.split(), key(flame='..yY'))
    c.map(1, 21, '''
......c.........c.........
.bc.cbbc..cb..bcbc..bc.c..
cbbbbbbbccbbbcbbbbbcbbbbc.
bbabbeabbbbabbbbebbbabbbbb
.aaaaaabbaaaabbaaaaaaaaab.
....aaaaaaaaaaaaaaaaaa....'''.split(), key(cinder='.abc', ember='....e'))


def ribbon(c, near, far, stripe, dim):
    """Two bands crossed, from the shoulders to the ring; the near one over the far one, in its shade."""
    t = YY - 1
    for x, band, seam in ((27 - XX, far, dim), (XX, near, stripe)):
        at = x - 3 - .8 * t
        m = (t >= 0) & (t < 9) & (at >= 0) & (at < 9)
        c.fill(move(m, 1, 0) & ~m & c.a, far[0], 0)
        c.fill(m, *band)
        c.fill(m & (at >= 3) & (at < 6), *seam)
        c.shade(m & (at < 1), 1)
        c.shade(m & (at >= 8), -1)


def coin(c, x, y, r, metal, field, wide=2):
    """A struck round: its rim, lit on the upper left, and its field a step down."""
    m, f = ellipse(28, 28, x, y, r, r), ellipse(28, 28, x, y, r - wide, r - wide)
    c.fill(m, metal, np.digitize((XX - x) + (YY - y), (-r * .6, r * .7)) * -1 + 4)
    c.fill(f, *field)
    c.shade(f & ~move(f, 1, 1), -1)
    return f


def medal_every_bounty(c):
    """The board, with nothing on it: paler where the notices hung, their nails, and the corner of the last one."""
    ribbon(c, ('madder', 2), ('madder', 1), ('copper', 3), ('copper', 2))
    c.rect(1, 9, 26, 26, C('gilt', 3)); c.rect(1, 9, 26, 9, C('gilt', 4)); c.rect(1, 9, 1, 25, C('gilt', 4)); c.rect(2, 26, 26, 26, C('gilt', 1)); c.rect(26, 10, 26, 26, C('gilt', 2))
    c.rect(3, 11, 24, 24, C('oak', 2)); c.rect(3, 11, 24, 11, C('oak', 0)); c.rect(3, 11, 3, 24, C('oak', 1))
    for y in (15, 20):
        c.rect(3, y, 24, y, C('oak', 1)); c.rect(4, y + 1, 24, y + 1, C('oak', 3))
    for x, y, w, h in ((5, 13, 4, 6), (12, 12, 4, 7), (19, 14, 3, 5)):
        c.rect(x, y, x + w, y + h, C('oak', 4)); c.rect(x, y, x + w, y, C('oak', 5)); c.rect(x, y, x, y + h, C('oak', 5))
        for at in (15, 20):
            if y < at <= y + h:
                c.rect(x, at, x + w, at, C('oak', 3))
        c.rect(x + w // 2, y + 1, x + w // 2 + 1, y + 1, C('rust', 1)); c.dot(x + w // 2, y + 1, C('rust', 4))
    c.map(18, 13, ['www...', 'wwnww.', '.wwww.', '..ww..', '...v..'], key(plaster='...vw', rust='.n'))
    c.rect(5, 23, 9, 23, C('oak', 1)); c.rect(17, 22, 22, 22, C('oak', 1))


def medal_slayer(c):
    """Under it hang a claw, a tooth and a talon, no two from the same family."""
    ribbon(c, ('robe', 2), ('robe', 1), ('oxblood', 4), ('oxblood', 3))
    c.map(6, 19, ['.443', '4443', '4432', '443.', '442.', '43..', '4...'], key(pelt='..234'))
    c.map(17, 19, ['443.', '4433', '4432', '.443', '.432', '..43', '...3'], key(copper='..234'))
    c.map(12, 20, ['4433', '4433', '4433', '.43.', '.43.', '.4..'], key(ivory='..234'))
    f = coin(c, 13.5, 14.5, 7.6, 'iron', ('jet', 2))
    c.map(8, 9, '''
...bb..bb...
...bb..bb...
.b.bB..bB.b.
bb.B....B.bb
bB...bb...bB
.B.bbbbbb.B.
..bbbbbbbB..
..bbbbbbBB..
...bBBBBB...'''.split(), key(straw='..Bb'))


def medal_dressed(c):
    """Quarterly, and polished until one sees oneself in it. One rivet is from another set; nobody has said so."""
    ribbon(c, ('blue', 2), ('blue', 1), ('slate', 4), ('slate', 3))
    half = np.zeros(28); half[8:27] = [11, 11, 11, 11, 11, 11, 11, 11, 11, 11, 10, 10, 9, 8, 7, 5, 4, 2, 1]
    m = (np.abs(XX - 13.5) < half[:, None]) & (YY > 7)
    face = inside(m, 3)
    c.fill(m, 'iron', 3)
    c.fill(m & ~move(m, 1, 1), 'iron', 5); c.fill(m & ~move(m, -1, -1), 'iron', 1)
    c.fill(grow(face) & ~face, 'iron', 1)
    blue = (XX < 14) == (YY < 16)
    c.fill(face & blue, 'woad', np.where(XX + YY < 34, 2, 1)); c.fill(face & ~blue, 'silver', np.where(XX + YY < 34, 3, 2))
    shine = np.abs(XX + YY - 26) < 2.1
    c.fill(face & shine & blue, 'woad', 3); c.fill(face & shine & ~blue, 'silver', 4)
    thin = np.abs(XX + YY - 31) < .6
    c.fill(face & thin & blue, 'woad', 3); c.fill(face & thin & ~blue, 'silver', 4)
    for x, y in ((4, 9), (13, 9), (22, 9), (4, 15), (22, 15), (7, 21), (19, 21)):
        c.map(x, y, ['4.', '.1'], key(gilt='.1..4') if (x, y) != (22, 15) else key(copper='.1..4'))
        c.dot(x + 1, y, C('gilt' if (x, y) != (22, 15) else 'copper', 3)); c.dot(x, y + 1, C('gilt' if (x, y) != (22, 15) else 'copper', 3))


def medal_seen_all(c):
    """A slime, a claw, and what it eats: the last page is full to its foot."""
    ribbon(c, ('pine', 2), ('pine', 1), ('leaf', 4), ('deep', 3))
    c.map(1, 9, '''
....wwwwww......wwwwww....
oowwwwwwwwww..wwwwwwwwwvoo
oOwwwwwwwwwwkkwwwwwwwwwvOo
GwwwwwwwwwwvkkvwwwwwwwwwvG
GwwwjjjwwwwvkkvwhhhhhhwwvG
GwwjjjjjwwwvkkvwwwwwwwwwvG
GwwjjjjJwwwvkkvwhhhhhwwwvG
GwjjjjJJJwwvkkvwwwwwwwwwvG
GwwwwwwwwwwvkkvwwwwwaawwvG
GwhhhhhhwwwvkkvwwwwaaawwvG
GwwwwwwwwwwvkkvwwaaaAwwwvG
GwhhhhwwwwwvkkvwaaaAwhhwvG
GwwwwwwwwwvvkkvvwwwwwwwwvG
GvvvvwwwwwwvkkvwwwwwvvvvvG
GVVVVvvvvvvvkkvvvvvvvVVVVG
oOGGGVVVVVvvkkvvVVVVVGGGOo
oogGGGGGGGGGkkGGGGGGGGGgoo
...gggggggggkkggggggggg...'''.split(), key(ivory='..Vvw', oak='k', deep='gG', moss='..Jj', hide='....h', rust='..Aa', gilt='..oO'))


def medal_letters(c):
    """Fifty years have dulled it, all but the five seals: a thumb has been over each of them."""
    ribbon(c, ('red', 2), ('red', 1), ('linen', 5), ('linen', 3))
    m = (XX > 0) & (XX < 27) & (YY > 9) & (YY < 27)
    c.fill(m, 'iron', 3)
    x, y = np.abs(XX - 13.5), YY - 10
    c.fill(m & (y < 9.4 - x * .7), 'iron', 4)
    c.fill(m & (y > 16 - (12.5 - x) * .72) & (x < 13) & (y > 8), 'iron', 2)
    for dy, t in ((0, 1), (-1, 5)):
        c.fill(m & (np.abs(y - dy - (9.4 - x * .7)) < .55), 'iron', t)
    c.fill(m & (YY == 10), 'iron', 5); c.fill(m & (XX == 1), 'iron', 5); c.fill(m & (YY == 26), 'iron', 1); c.fill(m & (XX == 26), 'iron', 1)
    seal = ellipse(28, 28, 13.5, 18.2, 3.4, 3.2)
    c.fill(grow(seal) & ~seal, 'iron', 0)
    c.fill(seal, 'red', 2); c.fill(seal & ~move(seal, -1, -1), 'red', 1); c.fill(seal & ~move(seal, 1, 1), 'red', 3)
    c.map(12, 17, ['.33.', '3..1', '3..1', '.11.'], key(red='.1.3'))
    for i in range(5):
        c.map(3 + i * 5, 23, ['32', '21'], key(red='.123'))


def medal_full_house(c):
    """Not a dark pane in it. Somebody's blanket airs under the roof, where there was never a room."""
    ribbon(c, ('water', 2), ('water', 1), ('water', 4), ('tide', 3))
    c.rect(4, 17, 23, 26, C('oldcopper', 3)); c.rect(21, 17, 23, 26, C('oldcopper', 2)); c.rect(4, 26, 23, 26, C('oldcopper', 1)); c.rect(4, 17, 23, 17, C('oldcopper', 1)); c.rect(4, 18, 4, 25, C('oldcopper', 4))
    roof = poly(28, 28, [(12, 7), (15, 7), (26, 16), (26, 17), (1, 17), (1, 16)])
    row = (YY - 7) // 2
    c.fill(roof, 'madder', np.where(XX < 14, 3, 2))
    c.fill(roof & ((YY - 7) % 2 == 1), 'madder', np.where(XX < 14, 2, 1))
    c.fill(roof & ((XX + row % 2 * 2) % 4 == 0) & ((YY - 7) % 2 == 0), 'madder', np.where(XX < 14, 4, 3))
    c.rect(1, 17, 26, 17, C('madder', 0))
    for x in (6, 12, 18):
        for y in (18, 22):
            c.map(x - 1, y, ['cYYyyc', 'cYyyyc', 'cyyyoc', 'cccccc'], key(flame='..oyY', oldcopper='.c'))
    c.map(10, 10, ['..cccc..', '.cYYyyc.', '.cYyyyc.', '.wwwwwv.', '.wwwwwv.', '.rrrrrs.', '.wwwwwv.', '..www...'], key(flame='..oyY', oldcopper='.c', linen='....vw', red='.sr'))


def medal_threads(c):
    """A plain round of gold, so as not to fight with the bow."""
    f = coin(c, 13.5, 19, 7.6, 'gilt', ('gilt', 3), 2)
    c.fill(f, 'gilt', np.where(XX + YY < 30, 4, 3)); c.fill(f & ~move(f, 1, 1), 'gilt', 1)
    groove = np.abs(np.hypot(XX - 13.5, YY - 19) - 4.4) < .5
    c.fill(groove, 'gilt', 2); c.fill(move(groove, 1, 1) & ~groove & f & (XX + YY < 31), 'gilt', 4)
    c.map(1, 1, '''
..3333..............3333..
.344433............344432.
3443333333......3333333321
3433223333333333333222332 1
34321112333344333321113321
3332111123334433221112321.
.33211112233443322111123 21
.33322222333443322222233 1.
..33333333324433323333321.
....33332213322212333321..
...33321..222221..13332...
..33321............133321.
.33321..............133321
33321................13321
.321..................1321
..2....................12.'''.replace(' ', '').split(), key(wine='01234'))


def medal_postmaster(c):
    """Hardly any of them on fire."""
    ribbon(c, ('gold', 4), ('straw', 2), ('straw', 4), ('straw', 1))
    m = (XX > 0) & (XX < 27) & (YY > 8) & (YY < 27)
    edge = m & ~inside(m)
    c.fill(m, 'ivory', 4)
    c.c[edge & np.where((YY == 9) | (YY == 26), XX % 3 == 0, YY % 3 == 2)] = -1
    c.rect(3, 11, 24, 24, C('woad', 1)); c.rect(3, 11, 24, 11, C('woad', 0)); c.rect(3, 11, 3, 24, C('woad', 0)); c.rect(4, 24, 24, 24, C('woad', 2))
    c.map(4, 11, '''
....................
..................4.
.................443
....4443........4443
..443333.......34443
..43...33....334443.
.43.....33333344442.
.43.....r3333333442.
.43.....r2222223332.
..33...22....r222322
..223222.....rr.2222
33.2222......s.r.222
332..........ss...2.
....................'''.split(), key(gilt='.1234', red='.sr'))
    ash = (XX + YY > 46) & m
    c.c[(XX + YY > 50) & (XX + YY + (XX * 5 + YY * 3) % 4 > 51)] = -1
    c.fill(ash & c.a, 'cinder', np.where(XX + YY > 48, 1, 2))
    c.fill((XX + YY == 46) & m, 'hide', 3); c.fill((XX + YY == 45) & m & (XX % 2 == 0), 'hide', 4)
    c.map(21, 24, ['.e.', 'e..'], key(ember='....e')); c.map(24, 21, ['.e', 'ee'], key(ember='....e'))


def medal_reach_lit(c):
    """Five roads, five lamps, and the mountain they are all seen from."""
    ribbon(c, ('regal', 3), ('regal', 2), ('votive', 2), ('lilac', 2))
    f = coin(c, 13.5, 17, 9.6, 'gilt', ('regal', 1))
    peak = poly(28, 28, [(12, 11), (13, 11), (20, 20), (6, 20)]) & f
    c.fill(peak, 'slate', np.where(XX < 13 + (YY - 11) // 4, 3, 1))
    c.map(10, 11, ['..ww..', '.wwwv.', '.wwwvv', 'ww.wv.', 'w...v.'], key(snow='..v.w'))
    c.fill(f & (YY > 18), 'regal', 2)
    c.fill(poly(28, 28, [(6, 19), (8, 19), (20, 23), (17, 25), (13, 26)]) & f, 'regal', 3)  # the road: it goes a long way
    for x, foot in ((11, 20), (14, 21), (18, 22)):
        c.rect(x, 19, x, foot, C('blackiron', 0))
    c.map(7, 17, ['o', 'x'], key(flame='xo')); c.map(9, 17, ['y', 'o'], key(flame='.oy')); c.map(11, 17, ['Yy', 'yo'], key(flame='.oyY'))
    c.map(13, 16, ['.y.', 'yYy', '.o.'], key(flame='.oyY')); c.map(17, 15, ['.y.', 'yWy', 'yYo', '.o.'], key(flame='.oyYW'))


def medal_keepsakes(c):
    """All five of them: the little hammer, the half-burnt card, the mortar, the good boots; and his pail is the fifth."""
    half = 10.4 - (YY - 15) * .17
    u = (XX - 13.5) / half
    dip = np.round(2.2 * np.sqrt(np.clip(1 - u ** 2, 0, 1))).astype(int)
    r = np.hypot((XX - 13.5) / 10.4, (YY - 15.5) / 8)
    c.fill((np.abs(r - .95) < .06) & (YY < 16), 'iron', np.where(XX < 12, 3, 2))
    ribbon(c, ('ash', 3), ('ash', 2), ('cinder', 5), ('cinder', 4))
    body = (np.abs(u) <= 1) & (YY >= 15) & (YY <= 23 + dip)
    seam = np.any([np.abs(XX - 13.5 - s * half) < .5 for s in (-.72, -.3, .16, .56, .84)], axis=0)
    c.fill(body, 'oak', np.select([u < -.5, u < .24, u < .7], [5, 4, 3], 2) - seam)
    for y in (17, 22):
        for k in (0, 1):
            c.fill(body & (YY == y + dip + k), 'iron', np.select([u < -.4, u < .2, u < .7], [4, 3, 2], 1) - k)
    c.fill(ellipse(28, 28, 13.5, 15, 10.6, 2.7), 'oak', np.where(u < .1, 5, 4))
    c.fill(ellipse(28, 28, 13.5, 15, 8.9, 1.8), 'ink', 0)
    c.map(6, 10, '''
.SSs...........O
SSSsst.kwww...Oo
Ssssttewwwv..Oo.
.oot..wwwwvgmmmg
..o...wwwwvGGggh
..o...wwwv..Ggh.'''.split(), key(iron='..tsS', oak='...oO', ivory='...vw', cinder='.k', ember='..e', stone='.hgG', moss='...m'))
    for x, y, deep in ((20, 16, 1), (16, 17, 0)):  # tied by their laces, over the rim
        lay(c, lambda n: n.map(x, y, ['.44...', '3333..', '3322..', '3322..', '33222.', '333332', '222222'], {str(t): C('rust', t - deep) for t in (2, 3, 4)}))


LARGE = {n: globals()[n] for n in ('gem', 'sea_glass', 'pearl', 'rattles_jawbone', 'black_ingot', 'old_steel', 'blackiron_ore', 'pebbles_pebble', 'dragon_scale', 'ember_shard', 'imp_horn', 'medal_every_bounty', 'medal_slayer', 'medal_dressed', 'medal_seen_all', 'medal_letters', 'medal_full_house', 'medal_threads', 'medal_postmaster', 'medal_reach_lit', 'medal_keepsakes')}
