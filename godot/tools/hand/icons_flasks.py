"""The icons of what is drunk, rubbed in or picked (icons.py): Vex's bottles, the salves, the herbs and the roots.

A bottle says itself by its shape first (globe, cone, gourd, ring, jug...), by its liquor second.
"""
from things_shapes import *

GLASS = dict(ice='.dcbaw', umber='..QKC')  # w the light on the glass, a its lit edge, b through it, c d its far edge; C K Q the cork


def art(text, **ramps):
    """Placed by hand, from the first free pixel on. Digits: the liquor's tones."""
    rows = text.split()
    assert len({len(r) for r in rows}) == 1, 'a ragged row: ' + ' '.join('%s=%d' % (r, len(r)) for r in rows)
    letters = {**key(**GLASS), **key(**ramps)}
    return lambda c, x=1, y=1: c.map(x, y, rows, letters)


def both(*parts):
    def fn(c):
        for part in parts:
            part(c)
    return fn


def round_(cx, cy, rx, ry, top, foot):
    """The rows of a round belly, from `top` to `foot`."""
    out = []
    for y in range(top, foot + 1):
        half = rx * np.sqrt(max(0, 1 - ((y - cy) / ry) ** 2))
        out.append((int(np.ceil(cx - half)), int(np.floor(cx + half))))
    return out


def glass(y0, spans, level, ramp, up=0, dark=(-.6, .42, .98), tilt=0, gleam=True):
    """A blown bottle and what is in it: `spans` its rows from y0 down (left and right, both in), full from `level` down.
    `up`: how far up its ramp the liquor starts; `tilt`: how it leans. The light comes in at the upper left, stands as a window on the glass, and gathers again inside the lower right."""
    def fn(c):
        yy, xx = np.mgrid[0:c.h, 0:c.w]
        body, left, mid, half = np.zeros((c.h, c.w), bool), np.zeros(c.h), np.zeros(c.h), np.ones(c.h)
        for j, (l, r) in enumerate(spans):
            body[y0 + j, l:r + 1] = True
            left[y0 + j], mid[y0 + j], half[y0 + j] = l, (l + r) / 2, (r - l + 1) / 2
        u, last = (xx - mid[yy]) / half[yy], y0 + len(spans) - 1
        inner = body & move(body, 1, 0) & move(body, -1, 0) & move(body, 0, -1) & (move(body, 0, 1) | (yy == y0))
        c.fill(body, 'ice', np.select([u < -.3, u < .5], [4, 3], 2))
        c.fill(body & ~inner & (u < -.3) & (yy < last - 3), 'ice', 5)
        c.fill(body & ~inner & (yy >= last - 1) & (u > -.4), 'ice', 1)
        far = yy - np.round(tilt * (xx - mid[yy])).astype(int) - level  # rows under the liquor's face
        wet = inner & (far >= 0)
        if wet.any():
            v = (yy - (level + last) / 2) / ((last - level) / 2)
            d = u * .8 + v * .5
            c.fill(wet, ramp, np.select([d < dark[0], d < dark[1], d < dark[2]], [up + 3, up + 2, up + 1], up))
            c.shade(wet & (u > .46) & (u < .8) & (v > -.05) & (v < .8), 1)                        # the light gathered
            c.fill(wet & (u > .56) & (u < .76) & (v > .2) & (v < .62), ramp, up + 3)
            c.fill(inner & (far == -1) & (np.abs(u) < .62), ramp, up + 3)                       # its face, a little from above
            c.fill(wet & (far == 0), ramp, np.where(np.abs(u) < .62, up + 3, up + 4))
            c.fill(wet & (far == 1) & (np.abs(u) < .84), ramp, up + 4)
        if gleam:
            tall = max(2, round((last - level) * .3))
            near = (xx - left[yy] >= 3) & (xx - left[yy] <= 4)
            c.fill(near & (yy > level + 2) & (yy <= level + 2 + tall), 'ice', 5)
            c.fill(near & (yy == level + 4 + tall), 'ice', 4)
    return fn


def tusk(c, a, b, d, r0, r1, ramp, tones):
    """A bent, tapering thing (a talon, a stalk, a root, an ear) from a by b to d, r0 thick to r1; `tones` from its lit side."""
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    t = np.linspace(0, 1, 80)[:, None, None]
    x, y, r = ((1 - t) ** 2 * p + 2 * t * (1 - t) * q + t * t * e for p, q, e in ((a[0], b[0], d[0]), (a[1], b[1], d[1]), (r0, (r0 + r1) / 2, r1)))
    near = np.hypot(xx - x, yy - y) / r
    at = near.argmin(0)[None]
    light = np.take_along_axis((x - xx + y - yy) / r, at, 0)[0] * .7
    c.fill(near.min(0) <= 1, ramp, np.select([light > .3, light > -.35], tones[:2], tones[2]))


def wicker(c, m, ramp, tones):
    """Withies in and out, two rows each; the light goes from its left to its right."""
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    up = np.where(m.any(1))[0][0]
    row = (yy - up) // 2
    under = (xx + row % 2 * 2) % 4 == 0
    l, r = np.where(m.any(0))[0][[0, -1]]
    c.fill(m, ramp, np.where((yy - up) % 2 == 0, tones[0], tones[1]))
    c.fill(m & under, ramp, tones[2])
    c.shade(m & (xx > l + (r - l) * .72), -1)


# ------------------------------------------------------------------ red: wounds

HP = art('''
    .....CKKQ.....
    .....CKQQ.....
    ....waabbc....
    .....abbc.....
    ....aabbbc....
    ..wabbbbbbbc..
    ..a44444443c..
    .a3w22222221c.
    .a3w22222221c.
    .a3222222221c.
    .a2222222211c.
    ..a22222231c..
    ...c111131c...
    ....cccccc....''', red='01234')

CORK = '''
    CCKKKKQQ
    CKKKKKQQ
    CKKQKKQQ
    CKKKKQKQ'''
CHERRY = '''
    ......0
    .....0.
    ....0..
    ...0...
    .11011.
    131111.
    1311110
    1111100
    .11000.'''

HP_LARGE = both(
    glass(7, [(10, 17)] * 2 + round_(13.5, 17, 11.4, 9.8, 9, 26), 13, 'red'),
    lambda c: art(CORK)(c, 10, 1),
    lambda c: art('waaabbbbcc\naabbbbbccd')(c, 9, 5),
    lambda c: art(CHERRY, red='01.3')(c, 10, 16),
)

GREATER = art('''
    ....CCKKQQ....
    ....CKKKQQ....
    ...iIIIIIJj...
    ....wabbbc....
    ..aabbbbbbbc..
    .a4444444443c.
    .a3w22222221c.
    .a3w22222221c.
    iIIIIiiIIIIIJj
    JJJJJIJJJJJJjj
    .a3222222221c.
    .a2222222211c.
    .a2222222111c.
    ..cccccccccc..''', red='01234', iron='.jJI.i')

PHOENIX = art('''
    ....CKQ......f
    ....CKQ.....Ff
    ...waabc...Fgf
    ....abc...Fgf.
    ....abc..Fgff.
    ...a444c.Fgf..
    ..a444433c....
    ..a3w3332c....
    .a3w333321c...
    .a3w333221c...
    .a333322211c..
    .a322222111c..
    ..a2211111c...
    ...cccccc.....''', hair='01234', gold='..f.Fg')

MP = art('''
    .....CKKQ.....
    .....CKQQ.....
    ....waabbc....
    .....abbc.....
    .....abbc.....
    ....a4443c....
    ....aw221c....
    ...a3w2221c...
    ...a3w2421c...
    ..a32222221c..
    ..a32224221c..
    .a3224222221c.
    .a2222222211c.
    ..cccccccccc..''', blue='01234')

LANTERN = art('''
    ....IIIIjj....
    ...I......j...
    ..I........j..
    ..I...GH...j..
    ..I.gGGGHh.j..
    ...gGGGGGHh...
    ..a33222221c..
    ..a23333221c..
    ..a23yy3211c..
    ..a23yW3210c..
    ..a22333210c..
    ..a22221110c..
    .gGGGGGGGGHHh.
    .GGGGGGGHHHhh.''', soul='01234', oldgold='.hHGg', iron='..jI', flame='...yW')

# ---- the same, large

GREATER_LARGE = both(
    glass(7, [(9, 18), (8, 19), (5, 22), (3, 24), (2, 25)] + [(2, 25)] * 12 + [(2, 25), (3, 24), (4, 23)], 11, 'red'),
    lambda c: art('''
        .WWWWVVVVX.
        WWWVVVVVVXX
        WVVVVVVVXXX
        WV.VVVX.VXX
        .V..VX...X.''', oxblood='...XVW')(c, 8, 1),
    lambda c: art('iiIIIIIIJJj\nJJJJJJJJjjj', iron='.jJI.i')(c, 8, 6),
    lambda c: art('''
        iiiIIIIIIIIIIIIIIIIIIIJJJJ
        IIIIiJIIIIIIiJIIIIIIiJJJJj
        JJJJJjJJJJJJJjJJJJJJJjjjjj''', iron='.jJI.i')(c, 1, 16),
)

PLUME = '''
    ........oooo
    ......oofffo
    .....offggffo
    ....offgrrgfo
    ...oofgrRrgfo
    ....ofgrrggo.
    ...offgggfo..
    ..oofgdgfoo..
    ...ofdgfo....
    ..offdgfo....
    .oofdgfoo....
    ...fdgfo.....
    ..offdoo.....
    ...odo.......
    ..d..........'''.replace('oooo\n','oooo.\n').replace('fffo\n','fffo.\n')

PHOENIX_LARGE = both(
    lambda c: art(PLUME, gold='...fg', ember='.r.Ro', cocoa='..d')(c, 13, 1),
    glass(5, [(8, 14)] * 6 + [(7, 15), (6, 16), (5, 17), (4, 18), (3, 19), (3, 19), (2, 20), (2, 20), (1, 21), (1, 21), (1, 21), (1, 21), (2, 20), (3, 19), (4, 18), (6, 16)], 13, 'hair'),
    lambda c: art(CORK[:27] + CORK[27:])(c, 7, 1) if 0 else art('CKKQQ\nCKQKQ\nCKKQQ')(c, 9, 1),
    lambda c: art('waabbbccd\naabbbccdd')(c, 7, 4),
)

MP_LARGE = both(
    glass(7, [(10, 17)] * 4 + [(9, 18), (9, 18), (8, 19), (8, 19), (7, 20), (6, 21), (6, 21), (5, 22), (4, 23), (4, 23), (3, 24), (2, 25), (2, 25), (2, 25), (3, 24), (5, 22)], 13, 'blue'),
    lambda c: art(CORK)(c, 10, 1),
    lambda c: art('waaabbbbcc\naabbbbbccd')(c, 9, 5),
)


def lantern_large(c):
    yy, xx = np.mgrid[0:28, 0:28]
    far = np.hypot(xx - 13.5, (yy - 7.8) * 1.05)
    bail = (np.abs(far - 7) < .95) & (yy < 9)
    c.fill(bail, 'iron', np.where(xx + yy < 14, 3, np.where(xx < 17, 2, 1)))
    art(CORK)(c, 10, 4)
    m = (xx >= 5) & (xx <= 22) & (yy >= 11) & (yy <= 22) | (xx >= 4) & (xx <= 23) & (yy >= 13) & (yy <= 20)
    inner = m & move(m, 1, 0) & move(m, -1, 0)
    c.fill(m, 'ice', np.where(xx < 14, 5, 2))
    glow = np.hypot((xx - 13) * .92, yy - 16.6)
    c.fill(inner, 'soul', np.select([glow < 5.2, glow < 8], [2, 1], 0))
    c.fill(inner & (xx < 8) & (yy < 19), 'soul', 2)
    c.fill(inner & (glow < 4), 'soul', 3)
    c.fill(inner & (glow < 2.7), 'flame', 3)
    c.fill(inner & (glow < 1.5), 'flame', 4)
    c.map(6, 13, ['ww', 'ww', 'ww', 'ww', '..', 'ww'], key(**GLASS))
    art('''
        ....gGGGGGHh....
        ...gGGGGGGHHh...
        .ggGGGGGGGGHHHh.
        gGGGGGGGGGHHHHhh''', oldgold='.hHGg')(c, 6, 7)
    art('''
        ..HHHHHHHHHHHHHHhhhh..
        .ggggGGGGGGGGGGGHHHhh.
        gGGGGGGGGGGGGGHHHHHhhh
        HHHHHHHHHHHhhhhhhhhhhh''', oldgold='.hHGg')(c, 3, 23)


# ------------------------------------------------------------------ both at once: the elixirs

ELIXIR = art('''
    ......gG......
    .....gGGH.....
    ......GH......
    .....abbc.....
    .....abbc.....
    ....a4443c....
    ..aa443221cc..
    ..a3w222111c..
    ..a3w222111c..
    ..a33222111c..
    ..a33222110c..
    ...a322110c...
    ....a2210c....
    ...gGGGGHHh...''', petal='01234', gilt='.hHGg')

DRAGON = art('''
    .....CKKQ.....
    .....CKQQ.....
    ....gGGGHh....
    ....wabbbc....
    ..aa444443cc..
    .a3w22222221c.
    .a3wsSSSS221c.
    .a32SSSSSt21c.
    e.a2SSSSSt1c.z
    eE.22SSSt21.zz
    .EE.22tt21.zz.
    .EEE.2ee1.Ezz.
    ..EEz.EE.EEz..
    ...Ez.zz.Ez...''', amber='.01234', ember='..tSs', gilt='.hHGg', ivory='..zEe')

FOUNTAIN = art('''
    ...CKKQ.......
    ...CKQQ.......
    ..waabbc.bb...
    ...abbcbb.bc..
    ...abbc....c..
    ..aabbbc...c..
    .aa44443c..c..
    .a3w22221cbc..
    a3w2222221c...
    a3w2222221c...
    a322222221c...
    a222222211c...
    .a2222111c....
    ..cccccccc....''', water='.01234')

EVER = '''
    ......gG......
    .....gG.......
    .....gGGH.....
    ......GH......
    ....waabbc....
    ..aa444443cc..
    .a4333332221c.
    a43w......221c
    a3w2......221c
    a322......211c
    a3222....2211c
    .a3222222211c.
    ..ca2211111c..
    ....cccccc....'''

EVERFLASK = art(EVER, votive='01234', gilt='.hHGg')
DRY = art(EVER.translate(str.maketrans('43210', 'aabbc')), gilt='.hHGg')

CARAVAN = art('''
    .....CKQ......
    .....CKQ......
    ....waabc.....
    .....abc......
    .....abc..ss..
    ....a33bc...T.
    ...a344431c.T.
    ..a3w22221cTt.
    ..a3w22221ct..
    .sSSSSSSSSSTt.
    .tTStTStTStTt.
    .sSTsSTsSTsTt.
    ..TtTTtTTtTt..
    ...tttttttt...''', wine='.01234', straw='.tTSs')

# ------------------------------------------------------------------ green, and the salves: what mends one thing

ANTIDOTE = art('''
    ....CKKKQQ....
    ....CKKQQQ....
    .....abbc.....
    ..waabbbbbcc..
    .a4444444443c.
    .a3w22222221c.
    .a3wtttttT21c.
    .a3tttLttTT1c.
    .a3ttLLLtTT1c.
    .a3ttLLltTT1c.
    .a3tttltTTT1c.
    .a2222222211c.
    .a2222222111c.
    .cccccccccccc.''', deep='.01234', plaster='...Tt', leaf='...lL')

STAMINA = art('''
    .....CKKQ.....
    .....CKQQ.....
    .....abbc.....
    ....a4443c....
    ...a3w2221c...
    ...a3w2221c...
    ....a2221c....
    ...rrRRRRss...
    ...a222221cs..
    ..a3w222221cs.
    .a3w22222221c.
    .a3222222211c.
    .a2222222111c.
    ..cccccccccc..''', leaf='..01234', madder='..sRr')

EMBER = art('''
    ..........uU..
    .........uUU..
    ........uUv...
    .......uUv....
    ...443uUv.....
    .i4443Uv322jj.
    iI43333222211j
    iIi322222211jj
    IIIiiiiiiIJJJj
    IIIIIIIIIIJJJj
    JIIIIIIIIJJJJj
    .IIIIIIIIJJJj.
    .JJIIIIIJJJjj.
    ..jjjjjjjjjj..''', hair='01234', tar='.jJIi', umber='..vUu')

TROLL = art('''
    ........LLL...
    ...LL..LLll...
    ..LLLl.Lll....
    ...lLl.l......
    .....ll.......
    ..uuuuuuUUUv..
    .uUUUUUUUUVVv.
    .VVVVVVVVVvvv.
    .ggGGgGGGGGhh.
    .UUgGUUGgUVVv.
    .uUUgUUUGUVVv.
    .uUUUUUUUUVVv.
    .UUUUUUUUVVvv.
    ..vvvvvvvvvv..''', leaf='...l.L', oak='..vVUu', greenskin='..h.Gg')

WISP = art('''
    ....DDDDDE....
    ...DDDDDDEE...
    ...ssssssss...
    ..DDEDDEDEEe..
    ...aabbbbcc...
    ..a000y0000c..
    ..aw0yy1000c..
    ..aw1yY2100c..
    ..a1yYYYy10c..
    ..a1YkYkY10c..
    ..a1yYYYy10c..
    ..a011yy110c..
    ..a00000000c..
    ...cccccccc...''', water='012.y', mist='....Y', drift='...eED', madder='..s')

# ------------------------------------------------------------------ what is picked

HERB = art('''
    ....LL........
    ...LLl..LL....
    ...LlM.LLlM...
    ...LlM.LlMM...
    .LL.lMLlMM....
    LLLL.mlMM.....
    LllllmmM..LL..
    .MMMMlmmLLlM..
    ......mmllMM..
    .....MMtTMM...
    .......TtT....
    ........tTm...
    .........mMm..
    ..........m.m.''', leaf='..mMlL', drift='...Tt')

MOSS = art('''
    ....NNNm......
    ..mNNNMMMm....
    .mNNMMMNNMMm..
    .NNMMMNNMMMMm.
    mNMMMMMMMMMMmh
    NMMmMMMMMmMMMm
    MMmhmMMMmhmMMm
    mhsShmMmhshmhh
    sSSSSShhSSSsee
    sSSsSSSsSeeeEE
    .ssSSSsSSEEEE.
    .ssSSSSSsszzEE
    ..sssSSsss..zz
    ....ssss......''', moss='.hmMN', soil='.sS', ivory='..zEe')

LILY = art('''
    ....5.........
    ...455..5.....
    .5.454.455....
    .454y4455.....
    ..45yY54......
    .5544y4455....
    55433543345...
    ...45.454.....
    ...5...5g.....
    .........g.G..
    ........GgGG..
    .........gG...
    ..........g...
    ...........g..''', hoar='..2345', amber='...Yy', pine='..gG')

ROOT = art('''
    ..uuu.........
    .urrRu........
    .urOrRu.......
    .uRrrRUU......
    ..uURUUUU.....
    ...uUUUVU..uu.
    ....uUUUVUUUV.
    .....uUUUVVV..
    ..uu.uUUUV....
    .uUUUUUUVV....
    .UVVVVUUUVV...
    ......VUUUV...
    ........VUUV..
    ..........VVV.''', cocoa='..VUu', rust='...RrO')

BASKET = art('''
    .....hHHh.....
    ...hHrRRnHh...
    ..h.rRRRRn.h..
    ..h.RRRRnn.h..
    ..uuUUWiuUUv..
    .uUUUUvuUUUUv.
    .UUUUvvUUUUvv.
    ..iWWiiiWWii..
    .BBBBBBBBBBBb.
    .bbbbbbbbbbbb.
    ..BBbBBbBBbb..
    ..bbBbbBbbBb..
    ..BBbBBbBBbb..
    ...bbbbbbbb...''', hide='..hHB', umber='..vUu', linen='....iW', cocoa='...b', madder='.nRr')

def petals(c, cx, cy, said, ramp, tones):
    """Flowers from above: `said` a petal each (angle, its length, its half width, how far out it is widest); one side of it lit, by where it looks."""
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    for angle, long, wide, belly in said:
        a = np.radians(angle)
        out, side = (xx - cx) * np.cos(a) + (yy - cy) * np.sin(a), -(xx - cx) * np.sin(a) + (yy - cy) * np.cos(a)
        t = out / long
        half = wide * np.where(t < belly, np.sqrt(np.clip(t / belly, 0, 1)), np.clip((1 - t) / (1 - belly), 0, 1) ** .8)
        m = (t > 0) & (t < 1) & (np.abs(side) <= half)
        lit = (np.sin(a) - np.cos(a)) * np.sign(side) > 0
        c.fill(m, ramp, np.where(lit, tones[0], tones[1]))
        c.fill(m & (np.abs(side) < .5) & (t < .8), ramp, tones[2])


def black_lily(c):
    petals(c, 7.5, 7.5, [(a, 7.2, 2.1, .55) for a in (0, 90, 180, 270)], 'glacier', (1, 0, 2))
    petals(c, 7.5, 7.5, [(a, 8.6, 2.4, .55) for a in (45, 135, 225, 315)], 'glacier', (3, 1, 2))
    c.map(6, 6, ['.w..', 'wYy.', '.yyz', '..z.'], key(gilt='..zyY', ice='.....w'))


REED = art('''
    ....u.........
    ..u.uU....u...
    ..uUuUv..uU...
    .uUUuUv..uUv..
    .uUvuUv..uUv.G
    .uUvuUv..uUvGg
    .uUvuUv.uUUvG.
    .UUv.G..uUvGg.
    ..Gg.Gg.GgGg..
    ..gG.Gg.GGg...
    ...gG.GGGg....
    .....TTTt.....
    .....tTTt.....
    ....Gg.GbGb...''', umber='.vUu', khaki='..gG', drift='...tT', soul='..b')

def elixir_large(c):
    """Cut in facets, and a medal nobody remembers giving it."""
    glass(7, [(11, 16)] * 3 + [(9, 18), (7, 20)] + [(6, 21)] * 9 + [(7, 20), (8, 19), (9, 18)], 12, 'petal', gleam=False)(c)
    yy, xx = np.mgrid[0:28, 0:28]
    wet = (c.c // 8 == RAMP['petal']) & (yy > 13)
    low = yy > 19 - np.abs(xx - 13.5) * .3
    c.fill(wet, 'petal', np.select([xx < 10, xx < 15, xx < 19], [3 - low, 2, 1 + low], 0 + low))
    c.map(8, 15, ['w', 'w', 'w', '.', 'w'], key(**GLASS)); c.map(11, 15, ['3'] * 4, key(petal='0123'))
    art("""
        ..yY..
        .yYYG.
        yYYGGg
        .YGGg.
        ..Gg..
        yYYGGg""", gilt='.gGYy')(c, 11, 1)
    art("""
        ..YYYYYYGGGg..
        yYYYYYYYGGGGgg
        ggggggggggggg.""".replace('ggggg.', 'gggggg'), gilt='.gGYy')(c, 7, 24)
    art("""
        .yYYG.
        yYyYGg
        YyYGGg
        YYGGgg
        .Gggg.
        .rR.Rr
        rR..Rr
        r....r""", gilt='.gGYy', red='.rR')(c, 14, 15)


def dragon_large(c):
    """Stood in three talons, the scale still turning in it."""
    glass(7, round_(13.5, 15, 10.6, 8.6, 7, 23), 10, 'amber', up=1)(c)
    art("""
        ..44444433..
        .4555444433.
        455444444332
        454444443322
        444222223332
        .24333333222
        .23444433321
        ..2433333221
        ..1322223321
        ...12333221.
        ....122221..
        .....1111...""", ember='.12345')(c, 8, 11)
    tusk(c, (10, 26), (1.5, 25), (1.8, 11), 2.3, .5, 'ivory', (4, 3, 2))
    tusk(c, (17, 26), (26, 25), (25.2, 11), 2.3, .5, 'ivory', (3, 2, 1))
    tusk(c, (13.5, 25.5), (12.6, 23), (14, 19), 2.2, .5, 'ivory', (4, 3, 2))
    c.c[27, :] = c.c[0, :] = -1
    art(CORK)(c, 10, 1)
    art("""
        .gGGGGGHHh.
        gGGGGGGHHHh
        hHHHHHHhhhh""".replace('GGHHh.', 'GGHh.').replace('GGGHHHh', 'GGHHHh').replace('Hhhhh', 'hhhh'), gilt='.hHGg')(c, 9, 4)


def fountain_large(c):
    """The town's jet, blown into its side."""
    tusk(c, (12, 7.5), (26.5, 3), (18.5, 17), 1.5, 1.5, 'ice', (4, 3, 1))
    glass(6, [(6, 13)] * 5 + [(5, 14), (4, 15), (3, 17), (2, 18), (2, 18)] + [(1, 19)] * 7 + [(2, 18), (2, 18), (3, 17), (5, 15)], 13, 'water', up=1)(c)
    art(CORK)(c, 6, 1)
    art('waaabbbbcc\naabbbbbccd')(c, 5, 5)
    art("""
        .5.5.
        5.5.5
        5.5.5
        ..5..
        55555
        .555.""", water='.....5')(c, 9, 17)


def ring(ramp=None):
    """No beginning and no end; and a moon for a stopper, since it fills by night."""
    def fn(c):
        yy, xx = np.mgrid[0:c.h, 0:c.w]
        x, y = xx - 13.5, yy - 16.5
        far = np.hypot(x / 12.6, y / 10)
        hole = np.hypot(x / 4.6, y / 3.7) < 1
        m = (far <= 1) & (yy < 27) & ~hole | (yy == 26) & (np.abs(x) < 6)
        inner = m & move(m, 1, 0) & move(m, -1, 0) & move(m, 0, 1) & move(m, 0, -1)
        a = np.arctan2(y / 10, x / 12.6)
        s = np.clip((far - .68) / .32, -1, 1)
        light = -s * (np.cos(a) + np.sin(a)) * .7
        c.fill(m, 'ice', np.select([light > .25, light > -.35], [4, 3], 2))
        c.fill(m & ~inner & (light > .4), 'ice', 5); c.fill(m & ~inner & (light < -.55), 'ice', 1)
        if ramp:
            c.fill(inner, ramp, np.select([light > .42, light > -.3, light > -.62], [3, 2, 1], 0))
            c.fill(inner & (yy < 10), ramp, 3); c.fill(inner & (yy == 9), ramp, 4)
        c.map(4, 13, ['.w', 'ww', 'w.', 'w.', '..', 'w.'], key(**GLASS))
        art("""
            ..yYY.
            .yYG..
            yYG...
            yYG..Y
            yYYGGG
            .GGGg.
            .gYGg.""", gilt='.gGYy')(c, 11, 1)
    return fn


def caravan_large(c):
    """The wagon has stopped; what is in the bottle has not."""
    tusk(c, (20, 13), (28.5, 11), (22, 21), 1.2, 1.2, 'straw', (3, 2, 1))
    glass(5, [(9, 15)] * 5 + [(8, 16), (7, 17), (5, 19), (4, 20), (3, 21)] + [(2, 22)] * 8, 12, 'wine', up=1, tilt=-.3)(c)
    yy, xx = np.mgrid[0:28, 0:28]
    m = (yy >= 17) & (yy <= 26) & (np.abs(xx - 12) <= 11.4 - np.clip(yy - 22, 0, 9) ** 2 * .2)
    wicker(c, m, 'straw', (3, 2, 1))
    c.fill(m & (yy < 19), 'straw', np.where(xx < 17, 4, 3) - (yy == 18) * 2)
    c.map(8, 1, ['.CKKQ.', '.CKQKQ', '.CKKQQ', 'waabbc', 'aabbcc'], key(**GLASS))


ANTIDOTE_LARGE = both(
    glass(6, [(9, 18), (9, 18), (6, 21), (4, 23), (3, 24)] + [(2, 25)] * 15 + [(3, 24)], 11, 'deep', up=1),
    lambda c: art("""
        .CCKKKKKQQ.
        CCKKKKKKQQQ
        CKKQKKKQKQQ
        .KKKKQKQQQ.""")(c, 8, 1),
    lambda c: art('waaabbbbccc')(c, 8, 5),
    lambda c: art("""
        TTTTTTTTTTTtt.
        TTTTTTlTTTtttt
        TTTTTlLlTTtttt
        TTTTlLLllTtttt
        TTTlLLlLllTttt
        TTTlLLlLllTttt
        TTTTllLlldTttt
        TTTTTTlTTttttt
        TTTTTTlTTttttd
        tttttttttttdd.""", plaster='..dtT', leaf='...lL')(c, 7, 14),
    lambda c: art('.LL.LL.\nLLlLLLl', leaf='....lL')(c, 13, 11),
)

def stamina_large(c):
    """A gourd in glass, and the ends of its cord in the wind it gives back."""
    glass(6, [(10, 17)] * 2 + [(9, 18), (7, 20), (6, 21), (6, 21), (6, 21), (7, 20), (8, 19), (9, 18)], 9, 'leaf', up=2)(c)
    glass(16, [(7, 20), (5, 22), (4, 23), (3, 24), (3, 24), (3, 24), (3, 24), (3, 24), (4, 23), (5, 22), (7, 20)], 15, 'leaf', up=2)(c)
    art(CORK)(c, 10, 1)
    art('waaabbbbcc')(c, 9, 5)
    art("""
        .rRRRRRRRRRss.....
        rRRRRRRRRRRRssRRs.
        .sssssssssss.sRRRs
        ............RRs.ss
        ............sRRs..""", madder='..sRr')(c, 8, 14)


SMALL = dict(
    potion_hp=HP, greater_potion=GREATER, phoenix_draught=PHOENIX, potion_mp=MP, lantern_draught=LANTERN, elixir=ELIXIR, dragon_tonic=DRAGON,
    fountain_tonic=FOUNTAIN, everflask=EVERFLASK, everflask_empty=DRY, caravan_cordial=CARAVAN, antidote=ANTIDOTE, stamina_draught=STAMINA,
    ember_salve=EMBER, troll_salve=TROLL, wisp_jar=WISP, forest_herb=HERB, grave_moss=MOSS, frost_lily=LILY, black_ice_lily=black_lily,
    marsh_reed=REED, deep_root=ROOT, tomas_basket=BASKET,
)
LARGE = dict(
    potion_hp=HP_LARGE, greater_potion=GREATER_LARGE, phoenix_draught=PHOENIX_LARGE, potion_mp=MP_LARGE, lantern_draught=lantern_large,
    elixir=elixir_large, dragon_tonic=dragon_large, fountain_tonic=fountain_large, everflask=ring('votive'), everflask_empty=ring(),
    caravan_cordial=caravan_large, antidote=ANTIDOTE_LARGE, stamina_draught=stamina_large,
)
