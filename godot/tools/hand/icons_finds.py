"""Finds and materials, small and large (icons.py packs them): stones, a pearl, bones, ore, and the medals of the deeds.

What each is made of is said by its light: sharp on a cut stone, soft on a pearl, none on bone, a warm heart in what came off the mountain.
"""
from things_shapes import *
from icons_shields import by_hand, inside
from icons_flasks import tusk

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
33222222222222''', madder='.rR', copper='..lL', gilt='..234', oak='.stu', canvas='...qp', rust='.n'),
    'medal_slayer': by_hand('''
.RRLRR..rrlrr.
..RRLRRrrlrr..
...RRLRrlrr...
....RRLlrr....
....444433....
...4kbkkbk3...
..4bkbkkbkb2..
..4bkkbbkkb2..
..4kkbbbbkk2..
..3kbbbbbbk2..
...3kbkkbk2...
...TT3TT2TT...
...Tt.Tt.Tt...
....t..t..t...''', robe='.rR', oxblood='...lL', iron='..234', jet='..k', straw='...b', ivory='..tT'),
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
RRr.444333.RRr
Rr.44RrRr33.Rr
...44333332...
...43RrRr32...
...33333322...
....332222....''', wine='.rRL', gilt='..234'),
    'medal_postmaster': by_hand('''
.RRLRR..rrlrr.
..RRLRRrrlrr..
...RRLRrlrr...
....RRLlrr....
ww.ww.ww.ww.ww
wBBBBBBBBBBBBw
.BBgggBBBBBgB.
wBgBBBgBBgggBw
wBgBBBggggggBw
.BgBBBgBhhhhB.
wBBghhBBBBhhkw
wBhBBBBBBBBBkk
.BBBBBBBBBBkek
ww.ww.ww.ww.k.''', gilt='..hg', straw='.lr.L', gold='....R', woad='.B', ivory='....w', cinder='.k', ember='....e'),
    'medal_reach_lit': by_hand('''
.RRLRR..rrlrr.
..RRLRRrrlrr..
...RRLRrlrr...
....RRLlrr....
...44444443...
..4nnnnnnnn3..
.4nnnnnmnnnn3.
.4nnnnmMpnnn3.
.4nnnmMppnnn2.
.4onnmMpppno2.
.3ynmMMpppny2.
.3nnonnnnonn2.
..3nynnnnyn2..
...33222222...''', regal='.nrR', lilac='..l', votive='..L', gilt='..234', flame='.oy', slate='..pm', snow='...M'),
    'medal_keepsakes': by_hand('''
.RRLRR..rrlrr.
..RRLRRrrlrr..
...RRLRrlrr...
....RRLlrr....
....kkkkkk....
...kc4554ck...
..kc4cccc4ck..
.kec555543ckk.
.kcc454432cck.
.kccc54432cek.
.kkcc54332ckk.
..kccc432cck..
...kkcccckk...
....kkekkk....''', ash='..rR', cinder='....lL', char='.kc', silver='.2345', ember='....e'),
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
    t = np.linspace(0, 1, 90)[:, None, None]
    x, y, r = ((1 - t) ** 2 * p + 2 * t * (1 - t) * q + t * t * e for p, q, e in ((20.5, 4, 5), (20.5, 23, 2), (4.6, 3.4, .5)))
    near = np.hypot(XX - x, YY - y) / r
    at = near.argmin(0)
    light = np.take_along_axis((x - XX + y - YY) / r, at[None], 0)[0] * .7
    m = near.min(0) <= 1
    c.fill(m, 'ash', np.select([light > .4, light > -.3], [5, 4], 3))
    c.shade(m & np.isin(at, (14, 15, 16, 26, 27, 28, 38, 39, 40, 49, 50, 58, 59)), -1)


def old_steel(c):
    """Rust on all of it, but for one place where somebody with a file has been to see."""
    rag = poly(28, 28, [(3, 13), (8, 11), (17, 20), (18, 24), (14, 26), (11, 25), (8, 26), (5, 24), (2, 24), (1, 18)])
    step = XX + (YY // 2 % 2) * 2
    c.fill(rag, 'rust', np.where(step % 4 < 3, np.where(YY % 2 == 0, 3, 2), 1))
    c.fill(rag & (step % 4 == 1) & (YY % 2 == 1), 'rust', 1)
    c.fill(rag & (step % 4 == 0) & (YY % 2 == 0) & (XX + YY < 28), 'rust', 4)
    c.shade(rag & (XX + YY > 34), -1)
    for x0, y0, far, wide, whole in ((13, 3, 11, 4, False), (1, 1, 17, 4.5, True)):
        u, v = (XX - x0 + YY - y0) / 2, (XX - x0) - (YY - y0)
        jag = np.array([0, 1.5, 0, 1, 2.5, 1, 0, 2, .5])
        m = (np.abs(v) <= (np.minimum(wide, u * 1.7 + .5) if whole else wide)) & (u >= (0 if whole else 1) * jag[np.clip(v + 4, 0, 8).astype(int)]) & (u <= far - jag[np.clip(4 - v, 0, 8).astype(int)])
        c.fill(grow(m) & ~m & c.a, 'ink', 0)
        c.fill(m, 'iron', np.where(v < 0, 4, 2))
        c.fill(m & ((v == 0) | (v == 1)), 'iron', 3)
        c.fill(m & (v <= -wide + 1), 'iron', 5)
        c.fill(m & (v >= wide - 1), 'iron', 1)
        for a, b, r in ((6, 1.5, 2.3), (13.5, -1.5, 2)) if whole else ((3.5, -1, 2), (8.5, 2, 2.2)):
            near = np.hypot(u - a, (v - b) / 1.4)
            c.fill(m & (near < r), 'rust', np.where(v < 0, 3, 2))
            c.fill(m & (near < r - 1.3), 'rust', 4)


def blackiron_ore(c):
    ore(c, 28, 1, [(8, 1), (17, 0), (23, 6), (25, 15), (21, 23), (7, 24), (0, 17), (2, 7)], (13, 8), (11, 17))


def pebbles_pebble(c):
    """The troll sleeps on stone. The pebble doesn't."""
    x = np.abs(XX - 13.5)
    pad = (YY >= 15.5 + .02 * x * x - (x > 11)) & (YY <= 25 - .012 * x * x) & (x < 12.6)
    c.fill(pad, 'madder', 2)
    c.fill(pad & (YY < 20) & (XX < 19), 'madder', 3)
    c.fill(pad & ~move(pad, 0, 1), 'madder', 4)
    c.fill(pad & (YY > 22), 'madder', 1)
    stone = ellipse(28, 28, 13.5, 9.2, 8.6, 8)
    c.fill(grow(stone) & ~stone & c.a, 'madder', 0)
    c.fill(stone, 'oldhide', 5 - np.digitize((XX - 13.5) + (YY - 9), (-8, -2, 6, 10)))


def dragon_scale(c):
    """A ridge down it, a lip for every century; and where it was torn off, still warm."""
    x, y = XX - 13.5, YY - 1
    wide = np.where(y < 3, 2.5 + y * .6, np.where(y < 13, 4.3 + (y - 3) * .85, 12.8 - (y - 13) * 1.06))
    m = (np.abs(x) < wide) & (y >= 0) & (y < 26)
    up = 25 - 1.0 * np.abs(x) - y
    c.fill(m, 'oxblood', np.where(x < 0, 4, 2))
    for at in (4, 9):
        c.fill(m & (up >= at) & (up < at + 1) & (np.abs(x) < wide - 1), 'oxblood', np.where(x < 0, 2, 1))
        c.fill(m & (up >= at - 1) & (up < at) & (np.abs(x) < wide - 1), 'oxblood', np.where(x < 0, 5, 3))
    c.fill(m & (up < 1) & (y > 12), 'oxblood', np.where(x < 0, 5, 3))


def ember_shard(c):
    """The mountain has been angry in there for a long time."""
    for (ax, ay), sh, base in (((21, 8), [(18, 11), (20, 13), (23, 13), (24, 11)], 24), ((5, 13), [(3, 16), (4, 18), (7, 18), (8, 16)], 24), ((12, 1), [(8, 6), (11, 9), (15, 9), (18, 6)], 25)):
        faces = poly(28, 28, [(ax, ay), *sh, (sh[3][0], base), (sh[0][0], base)])
        c.fill(grow(faces) & ~faces & c.a, 'ember', 0)
        for a, b, down, tip in ((0, 1, 5, 5), (2, 3, 2, 3), (1, 2, 4, 4)):
            c.fill(poly(28, 28, [sh[a], sh[b], (sh[b][0], base), (sh[a][0], base)]), 'ember', down)
            c.fill(poly(28, 28, [(ax, ay), sh[a], sh[b]]), 'ember', tip)


LARGE = {n: globals()[n] for n in ('gem', 'sea_glass', 'pearl', 'rattles_jawbone', 'black_ingot', 'old_steel', 'blackiron_ore', 'pebbles_pebble', 'dragon_scale', 'ember_shard', 'imp_horn')}
