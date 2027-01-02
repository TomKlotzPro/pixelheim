"""The icons of the four outfits of the wild places (hero_wilds.py): the deep wood's, the fen's, the night bird's, the embers'.
See icons.py; gloves are cut as icons_caps.py cuts them, a boot's pair is laid as icons_boots.py lays it."""
from icons_caps import HAND, HAND_CUT, before, gloves, pair
from things_shapes import *

SMALL, LARGE = {}, {}


def hand(text, over=None, **ramps):
    """Placed by hand, in the middle of its cel; `over` (column, row, map) is laid on last. A row stops where its ink does."""
    rows = text.split()
    wide = max(map(len, rows))

    def draw(c):
        c.map((c.w - wide) // 2, (c.h - len(rows)) // 2, rows, key(**ramps))
        if over:
            c.map(over[0], over[1], over[2].split(), key(**ramps))
    return draw


def boots(text, step, **ramps):
    """The boot in front by hand, the other the same, `step` behind it and a tone down."""
    rows, (dx, dy) = text.split(), step
    wide, high = max(map(len, rows)) + dx, len(rows) + dy

    def draw(c):
        x, y = (c.w - wide) // 2, (c.h - high) // 2
        front = Cel(c.w, c.h)
        front.map(x + dx, y + dy, rows, key(**ramps))
        c.map(x, y, rows, key(**ramps))
        c.shade(c.a, -1)
        before(c, front)
    return draw


def grip(ramp, by=0, **more):
    """A glove's key: its ramp by digits."""
    return dict({str(i): C(ramp, i + by) for i in range(6)}, k=C('jet', 0), **more)


# --- the deep wood ---------------------------------------------------------------------------------------------------
SMALL['greenwood_hood'] = hand('''
a............b
a.a........b.b
aaa..443...bbb
..aa54433.bb..
...e544332e...
..554433332...
..544555332...
.5445kkk1332..
.5445kkk1332..
.544kkkkk132..
5544kkkkk1322.
5444kkkkk1332.
4.43kkkkk1.32.
..4..3.3.2..2.''', underwood='012345', ivory='.eba', jet='k')
LARGE['greenwood_hood'] = hand('''
a.......................b
aa.....................bb
.a...a.............b...b.
.aa..a.............b..bb.
..aa.aa...........bb.bb..
...aaaa...4443...bbbb....
.....aaa.554433.bbb......
......ee55444333ee.......
.......5554443333........
......555444433333.......
.....55544444333332......
.....55444433332332......
....555443355544332......
....5544335544443332.....
...55544354kkkk413332....
...5544354kkkkkk113322...
...5544354kkkkkk113322...
...5444354kkkkkk113322...
..55443354kkkkkk113332...
..54443354kkkkkk1133322..
..54433544kkkkkk1133322..
.554433544kkkkkk11333322.
.5443.3543kkkkkk11.33322.
.543..344.kkkkkk1..2.332.
..4....4...k..k..2....3..''', underwood='012345', ivory='.eba', jet='k')

LEAF = ['.443.', '54432', '54432', '54332', '.432.', '..3..']


def leaf_cloak(c):
    """Leaves in rows, each over the next, a brown tunic under them and a slab of bark on each shoulder."""
    green, brown = key(underwood='012345'), key(russet='.12345')
    c.fill(poly(28, 28, ((9, 3), (18, 3), (22, 8), (24, 23), (3, 23), (5, 8))), 'underwood', 1)
    slit = poly(28, 28, ((11, 3), (16, 3), (17, 25), (10, 25)))
    c.fill(slit, 'oak', np.where(np.arange(28) < 13, 3, 2) - (np.arange(28) > 15))
    for y, xs in ((20, (1, 5, 17, 21)), (15, (2, 6, 16, 20)), (10, (3, 7, 15, 19))):
        for x in xs:
            dry = (x, y) in ((1, 20), (20, 15))
            c.map(x, y, LEAF, brown if dry else green)
            if x > 13:
                m = np.zeros((28, 28), bool)
                m[y:y + 6, x:x + 5] = True
                c.shade(m & (c.c // 8 != RAMP['oak']), -1)
    k = key(oak='.srqpo', gilt='..ngG')
    c.map(1, 2, ['..o.......', '.oo..o....', '.opo.oo.p.', 'ooproopqrp', 'oopropqrpq', 'oporpqprqq', 'opqrpqrqqr', '.pqsqqsqr.', '..ss.ss.s.'], k)
    c.map(16, 2, ['.......p..', '....p..pq.', '.p.pq.pqq.', 'pqrqqrpqrr', 'pqrpqrqqrr', 'pqrqqrqrrs', 'qqrqrrqrrs', '.qrsqrsrr.', '..s.ss.ss.'], k)
    c.map(12, 6, ['gGGg', 'GgnG', '.gn.'], k)
    for y in (13, 18):
        c.map(12, y, ['p.q', '.p.'], k)


SMALL['greenwood_cloak'] = hand('''
..o........q..
.oo.o4332q.qq.
oporp4tu3qrpqr
opqrp4tu2prqqr
oprqr4gG2rqrrs
.sr543tu332ss.
..5433tu3321..
..3531tu1321..
.55443tu33221.
.54433tu33211.
.35131tu13121.
r54433tu332211
qr4333tu332211
r..3.3..3.2..1''', underwood='012345', oak='.srqpo', hide='.ut', gilt='...gG')
LARGE['greenwood_cloak'] = leaf_cloak

SMALL['greenwood_wraps'] = gloves(grip('oak', l=C('underwood', 4), L=C('underwood', 5), m=C('underwood', 3), d=C('underwood', 2), h=C('sand', 4), H=C('sand', 3)), '''
    .....hh.H..
    ....443.3.H
    ....444.333
    h...4443332
    44..4443332
    444.4443332
    .4444343332
    ..444433332
    ...44333322
    ...5454332.
    ..LlLlmlmd.
    ..lmlmdmdd.
    ..m.m.d.d..''')
LARGE['greenwood_wraps'] = pair(grip('oak', h=C('sand', 4), H=C('sand', 2), l=C('underwood', 4), L=C('underwood', 5), m=C('underwood', 3), d=C('underwood', 2), D=C('underwood', 1), r=C('russet', 4), t=C('oak', 5)), HAND_CUT, '''
    ..554443333322..
    ..222222222211..
    ..554443333322..
    .LlDLlmDlmmDmdd.
    LllmDllmDmmdDmdd
    llmmDlmmDmddDddd
    .lmD.lmmD.mdD.d.
    ..l...m....d....''', (7, 6, '''
    ....t....
    ..t.t.t..
    ...ttt...
    t...t...t
    .t..t..t.
    ..ttttt..
    ....t....'''))

SMALL['greenwood_boots'] = boots('''
..L.l.m.
..LlLmld
..lkkkkd
..4mldm2
..L4lm22
..554432
..gG2222
..544332
.5544332
554443322
4443333222
SSSS..SSS''', (4, 1), oak='S12345', underwood='..dmlL', jet='k', gilt='...gG')
LARGE['greenwood_boots'] = boots('''
.....L..l...m.
....LlL.lmL.md
....LllLlmmldd
....lkkkkkkkkd
....lmkkkkkkmd
....4lm4lm4md2
....55l43m3d22
....5554333322
....5o54433p22
....5oo5433pq2
....ooop4ppqqr
....oopppqpqqr
....opo4pqqrqr
....5opp4qqr22
....55op3qr222
....gGgGggggnn
....555443332.
...5554443332.
..555444333322
.5554444333322
555444433333222
554443333332222
444333333222222
SSSSSSSS..SSSSS''', (8, 1), oak='S12345', underwood='..dmlL', jet='k', gilt='..ngG', hide='..rqpo')


def slice_of_oak(c):
    """A round cut from a fallen oak, its bark on, its years to be counted; and a twig that hasn't heard."""
    r = c.w / 2 - 1.7
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    cx = cy = c.w / 2 - .5
    cy += .6 if c.w > 16 else 0
    d = np.hypot(xx - cx, yy - cy) + (.35 if c.w > 16 else 0) * np.sin(np.arctan2(yy - cy, xx - cx) * 5 + 1)
    away = np.digitize((xx - cx) + (yy - cy), (-r * .7, r * .5))
    m = d <= r
    c.fill(m, 'oak', 3 - away - ((xx * 3 + yy * 5) % 7 < 2))
    face = d <= r - (2.4 if c.w > 16 else 1.6)
    c.fill(face, 'hide', 5 - away)
    q = np.hypot(xx - cx + r * .12, yy - cy + r * .1) + .4 * np.sin(np.arctan2(yy - cy, xx - cx) * 3)
    ring = face & (np.mod(q, 3 if c.w > 16 else 2.6) < 1)
    c.fill(ring, 'hide', 4 - away)
    if c.w > 16:
        for a, b in (((cx + 1, cy + 1), (cx + 8, cy + 5)), ((cx - 2, cy - 1), (cx - 6, cy - 6))):  # where it split as it dried
            c.line(*a, *b, C('hide', 2))
        c.map(17, 1, ['....lL..', '...lLLm.', '...lLmm.', '..o.mm..', '..o.....', '.oo.....', '.op.....'], key(underwood='..dmlL', oak='...po'))
    else:
        c.map(9, 1, ['..lL', '.lLm', '.om.', 'op..'], key(underwood='..dmlL', oak='...po'))


SMALL['greenwood_buckler'] = LARGE['greenwood_buckler'] = slice_of_oak


# --- the fen -----------------------------------------------------------------------------------------------------------
FEN = dict(peat='udcba+', khaki='..r.R', cocoa='...T', grass='..G.g')
SMALL['fenlight_hat'] = hand('''
......aab..T..
....aa+abbT...
...a++aaabR...
...abaaabRb...
.gg.RRrRrrr...
gggaa++aabbb..
.aaa+aaabbbbc.
aa+aaaabbbbbcc
a+aauuuuuubbcc
aaauuuuuuuubbc
aad.uuuuuu.dbc
.d..........d.''', **FEN)
LARGE['fenlight_hat'] = hand('''
...........aab......T.....
........aaa++aabb...TT....
......aa+++aaaabbb..T.....
.....a+++aaaaaabbbb.R.....
.....a++aaaaaaaabbbR......
....aabbcaaaaaaabbbRb.....
....abbc.a+aaaaabbRbbc....
.....cc..a+aaaaabbRbbc....
.gg.....aa+aaaaabRbbbcc...
gkgg....RRrRRrRrrRrrrrr...
gggGg...RRrRRrRrrRrrrrr...
.GgGaaaaaabbbbbbbbbbbccc..
..aaa++aaaabbbbbbbbbbbbccc
.aa++aaaaaabbbbbbbbbbbbbcc
aa++aaaaaabbbbbbbbbbbbbbcc
a++aaaaddddddddddddddbbbbc
a+aaadduuuuuuuuuuuuuuddbbc
aaaaduuuuuuuuuuuuuuuuuudbc
aaad.uuuuuuuuuuuuuuuuuu.dc
.ad....uuuuuuuuuuuuuu....d
..d......uuuuuuuuuu.......''', **FEN)


def reed_robe(c):
    """Moss-dark and to the ground, a cape of reeds tied over it, and lights in the hem that nobody sewed there."""
    big_ = c.w > 16
    n = 1 if big_ else .5
    yy, xx = np.mgrid[0:c.h, 0:c.w]

    def cloth(*pts, by=0):
        m = poly(c.h, c.w, [(x * n - (0 if big_ else .4), y * n) for x, y in pts])
        c.shade(grow(m) & ~m, -2)
        c.fill(m, 'mire', np.maximum(2 + by + (m & ~move(m, 2, 0)) - (xx > c.w * .6) - (m & ~move(m, -2, 0)), 1))
        return m
    cloth((11, 10), (7, 11), (1, 19), (6, 22), (11, 16))
    cloth((16, 10), (20, 11), (26, 19), (21, 22), (16, 16), by=-1)
    gown = cloth((10, 9), (17, 9), (18, 15), (23, 26), (4, 26), (9, 15))
    if big_:
        for a, b in (((11, 17), (8, 24)), ((15, 17), (16, 24)), ((18, 18), (20, 24))):
            c.line(*a, *b, C('mire', 1))
        for x, y in ((2, 19), (3, 20), (4, 21), (22, 21), (23, 20), (24, 19)):
            c.dot(x, y, C('khaki', 3 - (x > 13)))
    c.fill(gown & ~move(gown, 0, -2 if big_ else -1), 'mire', 1)
    belt = gown & (np.abs(yy - 15.5 * n) < (1 if big_ else .5))
    c.fill(belt, 'khaki', 3 - (xx > c.w * .55))
    mid, cape = c.w / 2 - .5, Cel(c.w, c.h)
    for row, (drop, half) in enumerate(((12 if big_ else 9, 11), (7 if big_ else 5, 9))):  # its cape: the lower row first, the upper over it, no two reeds the same length
        for x in range(round(mid - half * n + .5), round(mid + half * n) + 1):
            off, k = abs(x - mid) / (half * n), (x * 7 + row * 3) % 4
            y0 = (4 + 5 * off * off) * n
            low = y0 + (drop + (1, 0, 2, 1)[k] - 3 * off) * n
            tone = (3, 3, 4, 2)[k] - (x > mid + 1.5 * n) - (x > mid + 7 * n) + row - 1
            cape.line(x, round(y0), x, round(low) - 1, C('khaki', tone + (row and off < .6)))
            cape.dot(x, round(low), C('khaki', tone - 1))
    before(c, cape)
    c.fill(ellipse(c.h, c.w, mid, 4.6 * n, 3.6 * n, 1.9 * n), 'mire', 0)
    if big_:  # the cord it is tied with, and a bulrush left on
        c.map(12, 7, ['bccb', '.bc.', '.b.c'], key(oak='.bc'))
        c.map(18, 1, ['....o', '...oO', '...oO', '..oO.', '..g..', '.g...', '.g...'], dict(o=C('cocoa', 4), O=C('cocoa', 2), g=C('khaki', 2)))
    for x, y, t in ((8, 22, 5), (18, 21, 4), (14, 19, 3), (12, 24, 4), (20, 24, 5)) if big_ else ((4, 11, 5), (9, 10, 4), (7, 11, 3)):
        c.dot(x, y, C('gel', t))
    c.c[[0, -1]] = c.c[:, [0, -1]] = -1


SMALL['fenlight_robe'] = LARGE['fenlight_robe'] = reed_robe

SMALL['fenlight_mitts'] = gloves(grip('peat', 0, R=C('khaki', 4), r=C('khaki', 2), s=C('skin', 3), z=C('skin', 2)), '''
    .....ss.z..
    ....sss.z.z
    ....443.332
    s...4443332
    s4..4443332
    444.4443332
    .4444333332
    ..444433332
    ...44333322
    ...RrRrRrr.
    ...RrRrRrr.
    ..44433332.
    ..4.43.3.2.''')
LARGE['fenlight_mitts'] = pair(grip('peat', 0, h=C('skin', 3), H=C('skin', 2), R=C('khaki', 4), r=C('khaki', 2), g=C('gel', 4), G=C('gel', 2)), HAND_CUT, '''
    ..RrRrRrRrRrrr..
    ..RrRrRrRrRrrr..
    ..222222222221..
    ..RrRrRrRrRrrr..
    .55444333332222.
    5544433333322221
    5.44.4333.22.221
    ..4...3....2...1''', (8, 6, '''
    ..g..g.
    .gGggG.
    ggggGg.
    .GgGgGg
    ..G.G..'''))

SMALL['fenlight_waders'] = boots('''
..44433..
.4433332.
.4433322.
..222221.
..43322..
..RRrrr..
..43322..
..43322..
.g4g32G..
gggGgGGg.
4433332G.
443333222
SSSS..SSS''', (4, 1), peat='S12345', khaki='..r.R', gel='..G.g')
LARGE['fenlight_waders'] = boots('''
...544444333..
..54444433332.
..54444333322.
..44433333222.
...2222222211.
...5443333222.
...5443333222.
...RRRRrrrrrr.
...22222222221
...5443333222.
...5443333222.
...5443332222.
...5443333222.
...544g333222.
..g54gg33g2G2.
..ggggGggGgGg.
.gG5gG4GG3GG2G
.5554443333322
555444433333222
554444333332222
444433333322222
SSSSSSSS..SSSSS''', (8, 1), peat='S12345', khaki='..r.R', gel='..G.g')

GLASS = dict(khaki='....j', linen='..vWw', water='..Hhg', bog='._', gel='..GoYF')
SMALL['fenlight_jar'] = hand('''
.....jj.....
...jj..jj...
..wwwWWWvv..
.wwWWWWvvvv.
.jjjjjjjjjj.
.gg______hh.
gg__oo____hh
g__oYYo____h
g_oYFFYo___h
g_oYFFYo_o_h
g__oYYo____h
gG__oo____Gh
hGGG_GGG_GHh
.hhHHHHHHHH.''', **GLASS)
LARGE['fenlight_jar'] = hand('''
........jjjj........
......jj....jj......
.....j........j.....
....wwwwwWWWWWvv....
...wwwwWWWWWWvvvv...
...wWWWWWWWWvvvvv...
..jjjjjjjjjjjjjjjj..
...wvWWvWWvvWvvvv...
...g__v___v__v_hh...
..gg____________hh..
.gg_____ooo______hh.
.g_____oYYYo______h.
.g____oYYFFYo___o_h.
.g___oYYFFFFYo____h.
.g___oYFFFFFYo____h.
.g___oYYFFFYYo____h.
.g_o__oYYYYYo_____h.
.g_____ooYoo_____Hh.
.g_______o___o___Hh.
.gG_____________GHh.
.hGGG___G___GG_GGHh.
.hhGGGGGGGGGGGGGHHh.
..hhhHHHHHHHHHHHHh..
....hhhHHHHHHHHh....''', **GLASS)


# --- the night bird ----------------------------------------------------------------------------------------------------
NIGHT = dict(slate='cba+', jet='ud', wine='.onmM', basalt='..ghfF')
SMALL['nightjar_hood'] = hand('''
......++......
....aa+bbb....
F..aaa+bbbb...
fF.a+a+bbbbc..
Ffaa+a+bbbbc..
.fFaaa+abbbcc.
Fffaac+cccbcc.
.fFac.+c..ccc.
..aac......cc.
..aacMmmnnncc.
..aabMmmnnccc.
.aaabcmmnccccc
.a+abbcnccbbcc
.dcd.bccc.dcd.''', **NIGHT)
LARGE['nightjar_hood'] = hand('''
............++............
..........aa++bb..........
........aaaa++bbbb........
.F.....aaaaa++bbbbb.......
.fF...aa+aaa++bbbbbb......
F.fF.aa+aaaa++bbbbbbc.....
fFFf.a++aaaa++bbbbbbbc....
.ffFaa+aaaaa++bbbbbbbc....
F.ffaa+aaaaa++bbbbbbbcc...
fF.faaaaaaaa++abbbbbbcc...
.fFFaaaaaacc++ccabbbbccc..
..fFaaaaccuu++uucccbbccc..
...aaaacuuuuu+uuuuucbccc..
...aaaacuuuuuuuuuuuucbcc..
...aaaacuuuuuuuuuuuucbcc..
...aaaacMMMmmmmnnnnncbcc..
...aaaabMMmmmmmmnnnncbccc.
...aaaabcMmmmmmnnnncbbccc.
..aaaaabbcmmmmmnnncbbbccc.
..aa+aaabbcmmmnnncbbbbcccc
.aa++aaabbbcmmnncbbbbbcccc
.a++aaabbbbbcnncbbbbbbbccc
.dcdaabbbbbbbccbbbbbbccdcd
...d.dcdbbdcbbbbcdbbcd.d..''', **NIGHT)


def night_leathers(c):
    """Midnight leather, strapped across; over the shoulders, a mantle of feathers laid as a folded wing's."""
    yy, xx = np.mgrid[0:28, 0:28]

    def cloth(*pts, by=0):
        m = poly(28, 28, pts)
        c.shade(grow(m) & ~m, -2)
        c.fill(m, 'slate', 1 + by + (m & ~move(m, 2, 0)) - (m & ~move(m, -2, 0)))
        return m
    cloth((18, 4), (22, 6), (25, 11), (26, 20), (22, 21), (19, 12), by=0)
    c.fill(poly(28, 28, ((22, 17), (26, 16), (26, 20), (22, 21))), 'wine', 1)
    trunk = cloth((9, 3), (18, 3), (20, 8), (20, 25), (8, 25), (8, 8))
    c.fill(poly(28, 28, ((11, 2), (17, 2), (14, 7))), 'jet', 0)
    for y in range(8, 25, 4):
        c.line(15, y, 15, y + 1, C('slate', 3))
    for a, b in (((9, 7), (20, 15)), ((19, 6), (9, 15))):  # its straps
        c.line(*a, *b, C('jet', 0))
        c.line(a[0], a[1] + 1, b[0], b[1] + 1, C('jet', 1))
    c.map(13, 10, ['GG', 'gn'], key(silver='..ngG'))
    c.fill(trunk & (yy > 16) & (yy < 19), 'wine', 1 + (xx < 14))
    c.map(14, 17, ['Gg', 'gn'], key(silver='..ngG'))
    mantle = Cel(28, 28)
    for row, (y, at) in enumerate(((12, ((6, 0), (2, 2))), (7, ((5, 0), (1, 3))), (2, ((6, 0), (2, 2))))):  # the lowest row first
        for x, down in at:
            for side in (0, 1):
                mantle.map(23 - x if side else x, y + down, ('.sab.', 'asabd', 'asabd', 'asabd', 'asabd', 'asbbd', 'dsbd.', '.Fd..'),
                           dict({a: C('basalt', 2 + row // 2 + by - side) for a, by in (('s', 2), ('a', 1), ('b', 0))}, d=C('basalt', 0), F=C('plaster', 3 - side)))
    before(c, mantle)


SMALL['nightjar_leathers'] = hand('''
.....jjjj.....
..a+bj32jbbc..
.a+bcj33jabbc.
a+bcabj3bcabbc
a+bcabGjbcabbc
abbcabj3bcabcc
a+b+bbjjbba+bc
abcabcnnbcabcd
abcFbcnkFbcbcd
Fbc.Fj32.Fc.Fd
.F.433221.F...
...4332211....
..443322211...
..111111111...''', basalt='.dcba+', plaster='...F', silver='...G', wine='.kno', jet='j', slate='1234')

SMALL['nightjar_gloves'] = gloves(grip('slate', -1, h=C('jet', 2), H=C('jet', 1), F=C('basalt', 5), f=C('basalt', 3), g=C('basalt', 1)), '''
    .....hh.H..
    ....443.3.H
    ....444.333
    h...4443332
    44..4443332
    444.4443332
    .4444333332
    ..444433332
    ...44333322
    ...11111111
    ..ffFffgfg.
    ..fFffgffg.
    ..F.f.F.g..''')
LARGE['nightjar_gloves'] = pair(grip('slate', -1, h=C('jet', 2), H=C('jet', 1), F=C('basalt', 5), f=C('basalt', 3), e=C('basalt', 4), g=C('basalt', 1), w=C('wine', 2), W=C('wine', 3)), HAND_CUT, '''
    ..WWwwwwwwwwww..
    ..111111111111..
    ..egfegfegfegg..
    .efgefgefgefgfg.
    eefgefgefgffgffg
    efggefgFfgfFggfg
    Ffg.Ffg.fg.Fg.f.
    .F...F......g...''', (8, 5, '''
    ...F...
    ..Ff...
    .FfgF..
    ..fgFf.
    ..gFfg.
    ...fg..
    ..g....'''))

SMALL['nightjar_boots'] = boots('''
...Ff....
..eFfgf..
..efgfg..
.4443322.
.4443322.
..44322..
..WWwww..
..44322..
.443322..
.4443322.
444433222
4443332222
SSSS..SSSS''', (4, 1), jet='S', slate='12345', basalt='.g.feF', wine='..wW')
LARGE['nightjar_boots'] = boots('''
.....F..F......
...F.eFfeFg.F..
...eFefgefgfg..
...efgefgefgg..
..544433333322.
..544433333322.
..5444333332221
..2222222222211
...54433333222.
...WWWwwwwwwww.
...54433333222.
...5443333322..
...5443333322..
...WWWwwwwwww..
...5444333322..
..54443333322..
..544433333222.
.55444333332222
555444333333222
5544443333332222
5444433333332222
4444333333322222
SSSSSSS...SSSSSS''', (8, 1), jet='S', slate='12345', basalt='.g.feF', wine='..wW')


def moonless(c):
    """Blackened leather on wood, a rim of dull studs, and a moon that was asked not to show."""
    r = c.w / 2 - 1.8
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    cx = cy = c.w / 2 - .5
    d = np.hypot(xx - cx, yy - cy)
    away = np.digitize((xx - cx) + (yy - cy), (-r * .7, r * .5))
    c.fill(d <= r, 'jet', 3 - away)
    face = d <= r - (2.6 if c.w > 16 else 1.8)
    c.fill(face, 'slate', 2 - away)
    c.fill(face & ~move(face, 0, 1), 'slate', 0)
    moon = (d <= r * .5) & (np.hypot(xx - cx - r * .28, yy - cy + r * .18) > r * .45)
    c.fill(moon, 'slate', 3 - (away > 1))
    for turn in range(15, 375, 30 if c.w > 16 else 60):  # its studs
        x, y = round(cx + (r - 1.2) * np.cos(np.radians(turn))), round(cy + (r - 1.2) * np.sin(np.radians(turn)))
        c.dot(x, y, C('silver', 3 if x + y < 2 * cx else 1))


SMALL['nightjar_buckler'] = LARGE['nightjar_buckler'] = moonless
LARGE['nightjar_leathers'] = night_leathers


# --- the embers --------------------------------------------------------------------------------------------------------
HOT = dict(tile='dcba+', flame='QqEAW', jet='k')
SMALL['emberforged_helm'] = hand('''
...AAAAA......
..AqEqEqA.....
.AqQqQqQqA....
.AEQaaaabQA...
AqQa++aabbQ...
AEQa+aabbbbb..
.AQaaaabbbbc..
..aaaabbb+++++
..aabkkkkkkkk.
..aabbkkkkkkc.
..aabbb+abbcc.
..aabbb+abbc..
...abbbb+cc...
....ccc.cc....''', **HOT)
LARGE['emberforged_helm'] = hand('''
.......AAAA.AAA...........
.....AAEEqAAEEqAAA........
....AEEqQEEqQEEqQEAA......
...AEEqQEEqQEEqQEEqEA.....
..AEEqQEEqQEEqQEEqQEEA....
..AEqQEEqQQQQQQQqQEEqEA...
.AEEqQEQQaaaaaabQQEEqQA...
.AEqQEQaaa+++aaabbQEqQA...
.AEqQQaa+++aaaabbbbQQQ....
.AEqQaa++aaaaaabbbbbQ.....
..AEQaa+aaaaaabbbbbbbb....
..AEQaaaaaaaaabbbbbbbbc...
...AQaaaaaaaabbbbbbbbbc...
....aaaaaabbbbbb++++++++..
....aaaabbbbb++aaaaaaaaabb
....aaabbckkkkkkkkkkkkkkc.
....aaabbckkkkkkkkkkkkkkc.
....aaabbbckkkkkkkkkkkkcc.
....aaabbbbbaa+abbbbbbcc..
....aaabbbbbaa+abbbbbccc..
.....aabbbbbba+abbbbbcc...
.....aabbbbbba+abbbbccc...
.....cabbbbbbb+abbbccc....
......ccbbbccccabbccc.....
.........ccc...cccc.......''', **HOT)


def forged_plate(c):
    """Shoulders first, each drawn out to a point. The forge is still in the seams."""
    k = key(**HOT)
    xx = np.mgrid[0:28, 0:28][1]
    for pts, tone in ((((4, 9), (7, 9), (8, 19), (4, 19)), 3), (((20, 9), (23, 9), (23, 19), (19, 19)), 1)):  # the arms
        m = poly(28, 28, pts)
        c.fill(m, 'tile', tone - (m & ~move(m, -2, 0)))
    c.rect(4, 15, 8, 15, C('tile', 1))
    c.rect(19, 15, 23, 15, C('tile', 0))
    m = poly(28, 28, ((9, 4), (18, 4), (20, 11), (18, 16), (20, 25), (7, 25), (9, 16), (7, 11)))
    chest = Cel(28, 28)
    chest.fill(m, 'tile', np.where(xx < 13, 3, 2) + (m & (xx > 9) & (xx < 12)) - (xx > 16))
    chest.fill(m & ((xx == 13) | (xx == 14)), 'tile', np.where(xx == 13, 4, 1))
    for y, a, b in ((16, 'E', 'q'), (20, 'c', 'd'), (21, 'a', 'b')):
        chest.c[y] = np.where(m[y], np.where(xx[y] < 14, k[a], k[b]), chest.c[y])
    chest.fill(poly(28, 28, ((10, 3), (17, 3), (15, 7), (12, 7))), 'jet', 0)
    chest.map(9, 4, ['Eq......qQ', '.Eq....qQ.', '..Eq..qQ..', '...EEqq...', '....Eq....'], k)
    before(c, chest)
    for x, lames in ((1, '''
a+.......
aa+......
.aa++aa..
.aa+++aaa
.aaa++aab
.EWEEWEEq
..aa+aabb
..aaaabbb
..EWEEEqq
...aabbc.
....bbc..'''), (18, '''
.......bb
......bbc
..aabbbc.
bb+abbbc.
bb+bbbcc.
qEqqEqqQ.
bbbbbcc..
bbbbccc..
qqEqqqQ..
.bbccc...
..ccc....''')):
        front = Cel(28, 28)
        front.map(x, 2, lames.split(), k)
        before(c, front)


SMALL['emberforged_plate'] = hand('''
a+..........bb
aa+..kkkk..bbc
.aa++EkkQabbc.
.aaa+aEQbbbbc.
.EWEqcaacqqqQ.
..aabcaacbbc..
..aa.a+bbc.cc.
..ab.a+bbc.cc.
..ab.EEqqQ.cc.
.....a+bbc....
....aa+bbcc...
....ccccddd...
....aa+bbcc...''', tile='dcba+', flame='QqEAW', jet='k')

SMALL['emberforged_gauntlets'] = gloves(grip('tile', 0, h=C('tile', 5), H=C('tile', 3), E=C('flame', 2), q=C('flame', 1), Q=C('flame', 0)), '''
    .....hh.H..
    ....443.3.H
    ....EEq.qqQ
    h...4443332
    44..4443332
    4qE.EEEqqqQ
    .4444333332
    ..444433332
    ...44333322
    ...EEEqqqQ.
    ..54443332.
    ..54443332.
    ..22222111.''')
LARGE['emberforged_gauntlets'] = pair(grip('tile', 0, h=C('tile', 5), H=C('tile', 3), E=C('flame', 2), q=C('flame', 1), Q=C('flame', 0), W=C('flame', 3)), HAND_CUT, '''
    ..EWEEEqqqqqqQ..
    ..444433333222..
    .55444333332222.
    .55444333332222.
    5544443333332222
    5554443333322222
    5544443333332222
    2222222111111111''', (6, 6, '''
    554443333
    WEEEqqqqQ
    554443333
    .22221111
    554443333
    EEEqqqqQQ'''))

SMALL['emberforged_sabatons'] = boots('''
..544322.
..544332.
..EEqqqQ.
...44322.
...44322.
...44322.
..EEqqqQ.
..544322.
.5443322.
5544433222
EEEqqqqqQQ
4443333222
SSSS..SSSS''', (4, 1), jet='S', tile='.12345', flame='QqEAW')
LARGE['emberforged_sabatons'] = boots('''
....5444333322..
...54444333322..
...55444433322..
...5544443333222
....222222211111
....54443333222.
....54443333222.
....EWEEqqqqqQQ.
....54443333222.
....54443333222.
....54443333222.
....54443333222.
....EWEEqqqqqQQ.
....54443333222.
...544443333222.
..5544443333222.
.55444433332222.
5554444333332222
EWEEEEqqqqqqqqQQ
5544443333322222
4444333332222222
2222221111111111
SSSSSSS..SSSSSSS''', (7, 1), jet='S', tile='.12345', flame='QqEAW')

SMALL['emberforged_bulwark'] = hand('''
.aaaabbbbc.
a+aaabbbbcc
a+bbbbbbccc
abkkkkkkkcc
abWEEqEqQcc
abkkkkkkkcc
a+bbbbbbccd
abkkkkkkkcd
abEWEqqEQcd
abkkkkkkkcd
aabbbbbcccd
aabbbbbcccd
.bbbccccdd.''', **HOT)
LARGE['emberforged_bulwark'] = hand('''
...aaaaaaabbbbbbbc...
.aaa+++aaabbbbbbbccc.
aa++++aaaabbbbbbbbccc
a++aaaaabbbbbbbbbccco
a+acccccccccccccccbcc
aabckkkkkkkkkkkkkcbcc
aabckEWWEEEqEEqqkcbco
aabckqEEqqqqqqQQkcbcc
aabckkkkkkkkkkkkkcbcc
aabbbbbbbbbbbbbbbbccc
aa+aabbbbbbbbbbbbbccc
aabckkkkkkkkkkkkkcbcd
aabckWEEWWEEqEqqkcbcd
aabckEqqEEqqqqQQkcbcd
aabckkkkkkkkkkkkkcbcd
aabbbbbbbbbbbbbbbbccd
a+aabbbbbbssssbbbbccd
aabbbbbbbs+..sSbbbccd
aabbbbbbbsS.SSSbbbccd
aabbbbbbbbSSSSbbbcccd
aabbbbbbbbbbbbbbbcccd
.abbbbbbbbbbbbbbcccd.
.ccbbbbbbbbbbcccccdd.
...ccccccccccccddd...''', **dict(HOT, stone='.S.s', timber='o'))
LARGE['emberforged_plate'] = forged_plate
