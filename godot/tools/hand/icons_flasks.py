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


def globe(cx, cy, rx, ry, top, foot):
    """The rows of a round belly, from `top` to `foot`."""
    out = []
    for y in range(top, foot + 1):
        half = rx * np.sqrt(max(0, 1 - ((y - cy) / ry) ** 2))
        out.append((int(np.ceil(cx - half)), int(np.floor(cx + half))))
    return out


def glass(y0, spans, level, ramp, up=0, tilt=0, gleam=True):
    """A blown bottle and what is in it: `spans` its rows from y0 down (left and right, both in), full from `level` down.
    `up`: how far up its ramp the liquor starts; `tilt`: how it leans. The light comes in at the upper left, stands as a
    window on the glass, and gathers again inside the lower right."""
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
            c.fill(wet, ramp, np.select([d < -.6, d < .42, d < .98], [up + 3, up + 2, up + 1], up))
            c.shade(wet & (u > .46) & (u < .8) & (v > -.05) & (v < .8), 1)  # the light gathered
            c.fill(wet & (u > .56) & (u < .76) & (v > .2) & (v < .62), ramp, up + 3)
            c.fill(inner & (far == -1) & (np.abs(u) < .62), ramp, up + 3)  # its face, a little from above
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


def kept(c, m, draw, *a):
    """What `draw` draws, only where `m` is."""
    n = Cel(c.w, c.h)
    draw(n, *a)
    n.c[~m] = -1
    return n


def bare(c):
    """What was laid with its own line gives back the part of it that runs round the whole: the tool draws that one."""
    c.c[[0, -1]] = c.c[:, [0, -1]] = -1
    air = np.pad(~c.a, 1, constant_values=True)
    c.c[(c.c == INK) & grow(air)[1:-1, 1:-1]] = -1


CORK = '''
    CCKKKKQQ
    CKKKKKQQ
    CKKQKKQQ
    CKKKKQKQ'''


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


def hp_large(c):
    """The cherries are on its neck, so nobody can say they weren't told; the regret is not."""
    glass(7, [(10, 17)] * 2 + globe(13.5, 17, 11.4, 9.8, 9, 26), 13, 'red')(c)
    art(CORK)(c, 10, 1)
    art('waaabbbbcc\naabbbbbccd')(c, 9, 5)
    art('TTTTTTtt', drift='...tT')(c, 10, 7)
    for x, y in ((23, 10), (19, 11)):
        c.line(17, 7, x, y - 2, C('leaf', 2))
        lay(c, art('.31.\n3321\n2221\n.21.', red='0123'), x - 1, y - 1)
    lay(c, art('.lL.\nlLLl', leaf='...lL'), 18, 5)
    bare(c)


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


def greater_large(c):
    """Banded with iron and sealed with wax: it is made to be dropped down a shaft."""
    glass(7, [(9, 18), (8, 19), (5, 22), (3, 24), (2, 25)] + [(2, 25)] * 12 + [(2, 25), (3, 24), (4, 23)], 11, 'red')(c)
    art('''
        .WWWWVVVVX.
        WWWVVVVVVXX
        WVVVVVVVXXX
        WV.VVVX.VXX
        .V..VX...X.''', oxblood='...XVW')(c, 8, 1)
    art('iiIIIIIIJJj\nJJJJJJJJjjj', iron='.jJI.i')(c, 8, 6)
    art('''
        iiiIIIIIIIIIIIIIIIIIIIJJJJ
        IIIIiJIIIIIIiJIIIIIIiJJJJj
        JJJJJjJJJJJJJjJJJJJJJjjjjj''', iron='.jJI.i')(c, 1, 16)


PHOENIX = art('''
    ....CKQ.....rr
    ....CKQ....rfr
    ...waabc..offr
    ....abc..offo.
    ....abc..oFfr.
    ...a444c.oFo..
    ..a444433c....
    ..a3w3332c....
    .a3w333321c...
    .a3w333221c...
    .a333322211c..
    .a322222111c..
    ..a2211111c...
    ...cccccc.....''', hair='01234', ember='....r', gold='..o.fF')

PLUME = '''
    .........rrr.
    .......rroor.
    ......roofor.
    .....roffoor.
    ....rofFsfor.
    ....ofFsFfo..
    ...rofsFFfor.
    ...offsFfo...
    ..rofsFfor...
    ..offsFfo....
    ..rofsfor....
    ...ofsfo.....
    ...ofso......
    ....so.......
    ...ss........'''


def phoenix_large(c):
    """It was hard to catch, and it left something behind."""
    art(PLUME, hair='.ro', gold='...fFs')(c, 13, 1)
    lay(c, glass(5, [(8, 14)] * 6 + [(7, 15), (6, 16), (5, 17), (4, 18), (3, 19), (3, 19), (2, 20), (2, 20)] + [(1, 21)] * 4
                 + [(2, 20), (3, 19), (4, 18), (6, 16)], 13, 'hair'))
    art('CKKQQ\nCKQKQ\nCKKQQ')(c, 9, 1)
    art('waabbbccd\naabbbccdd')(c, 7, 4)
    art("""
        ...3334...
        ..334443..
        .33444433.
        ..344433..""", hair='...34')(c, 6, 18)
    bare(c)


# ------------------------------------------------------------------ blue: breath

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


def mp_large(c):
    """Fizzy, so the cork is tied down."""
    glass(7, [(10, 17)] * 4 + [(9, 18), (9, 18), (8, 19), (8, 19), (7, 20), (6, 21), (6, 21), (5, 22), (4, 23), (4, 23), (3, 24)]
          + [(2, 25)] * 3 + [(3, 24), (5, 22)], 13, 'blue')(c)
    art("""
        ....4......
        ...........
        .......44..
        .......43..
        ..4........
        ...........
        ....444....
        ....4.3....
        ....433..4.
        .........3.
        .43........""", blue='01234')(c, 11, 15)
    art("""
        .TCKKKTQ.
        .TCKQKTQ.
        .TKKKKTQ.
        .tKKQKtQ.""", drift='...tT')(c, 9, 1)
    art("""
        waaabbbbcc
        TTTTTTtttt
        .aaabbbcc.""", drift='...tT')(c, 9, 5)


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


def lantern_large(c):
    """Vex insists it is normal; it was put in a lantern's brass all the same."""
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


def elixir_large(c):
    """Cut in facets, stopped with gilt; the price is on a tag, the promises are the merchant's."""
    glass(8, [(11, 16), (11, 16), (8, 19), (6, 21), (5, 22)] + [(4, 23)] * 5
          + [(5, 22), (5, 22), (6, 21), (7, 20), (8, 19), (9, 18)], 12, 'petal', gleam=False)(c)
    yy, xx = np.mgrid[0:28, 0:28]
    wet, u = (c.c // 8 == RAMP['petal']) & (yy > 13), (xx - 13.5) / np.interp(yy, [13, 17, 23], [10, 10, 5])
    facet = np.select([u < -.5, u < .08, u < .56], [3, 2, 1], 0)
    c.fill(wet, 'petal', facet + (yy < 16) - ((yy > 19) & (u < .08)) + ((yy > 19) & (u > .56)))
    c.map(7, 16, ['w', 'w', 'w', '.', 'w'], key(**GLASS))
    art("""
        ..yY..
        .yYYG.
        yYYGGg
        yYYGGg
        .YGGg.
        ..Gg..
        yYYGGg""", gilt='.gGYy')(c, 11, 1)
    art("""
        ...YYYYYGGg...
        .yYYYYYYGGGGg.
        yYYYYYYYYGGGGg""", gilt='.gGYy')(c, 7, 24)
    c.line(15, 10, 16, 14, C('red', 1)); c.line(14, 9, 16, 9, C('red', 2))
    lay(c, art("""
        ..TT.
        .TooT
        TTTTt
        TTrRt
        TTRRt
        TTttt""", plaster='...tT', red='.oRr'), 14, 14)
    bare(c)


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
    ...Ez.zz.Ez...''', amber='.01234', ember='..tSs', gilt='.hHGg', char='...zEe')


def dragon_large(c):
    """Held in three talons, and the scale still turns in it."""
    c.fill(ellipse(28, 28, 13.5, 16, 10.6, 9.4) & (np.mgrid[0:28, 0:28][0] > 13), 'ink', 0)
    glass(7, globe(13.5, 14.2, 8.9, 8, 7, 22), 9, 'amber', up=1, gleam=False)(c)
    art("""
        ..22222..
        .2444432.
        245543332
        255443332
        254443322
        244433322
        234333321
        .2333321.
        .1233221.
        ..12221..
        ...111...""", ember='.12345')(c, 9, 10)
    c.map(6, 12, ['w', 'w', 'w', '.', 'w'], key(**GLASS))
    for a, b, d, r, tones in (((10, 25), (.2, 25), (3.6, 11.4), 2.4, (5, 4, 3)), ((17, 25), (26.8, 25), (23.4, 11.4), 2.4, (4, 3, 2)), ((13.5, 26), (13, 24), (13.6, 19.8), 2, (5, 4, 3))):
        lay(c, tusk, a, b, d, r, .5, 'char', tones)
    art(CORK)(c, 10, 1)
    art("""
        .gGGGGGHh.
        gGGGGGHHhh
        hHHHHHhhhh""", gilt='.hHGg')(c, 9, 4)
    bare(c)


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


def fountain_large(c):
    """Two drops cut in its side: it was brewed twice."""
    tusk(c, (12, 7.5), (26.5, 3), (18.5, 17), 1.5, 1.5, 'ice', (4, 3, 1))
    glass(6, [(6, 13)] * 5 + [(5, 14), (4, 15), (3, 17), (2, 18), (2, 18)] + [(1, 19)] * 7 + [(2, 18), (2, 18), (3, 17), (5, 15)], 13, 'water', up=1)(c)
    art(CORK)(c, 6, 1)
    art('waaabbbbcc\naabbbbbccd')(c, 5, 5)
    for x, y, drop in ((7, 16, '..5.. ..5.. .555. .554. 55444 54444 .444.'), (13, 20, '.5. .5. 554 544 .4.')):
        c.map(x, y, drop.split(), key(water='....45'))


EVER = '''
    .....CKKQ.....
    .....CKQQ.....
    ....waabbc....
    .....abbc.....
    ...wabbbbcc...
    ..a44444443c..
    .a4333332221c.
    a43w......221c
    a3w2......221c
    a322......211c
    a3222....2211c
    .a3222222211c.
    ..ca2211111c..
    ...gGGGGGHh...'''
EVERFLASK = art(EVER, votive='01234', gilt='.hHGg')
DRY = art(EVER.translate(str.maketrans('43210', 'aabbc')), gilt='.hHGg')


def ring(ramp=None):
    """No beginning and no end. Full, it has the moon in it: it fills by night."""
    def fn(c):
        yy, xx = np.mgrid[0:c.h, 0:c.w]
        x, y = xx - 13.5, yy - 16.4
        far, hole = np.hypot(x / 12.6, y / 9.6), np.hypot(x / 4.6, y / 3.6) < 1
        m = (far <= 1) & ~hole
        inner = m & move(m, 1, 0) & move(m, -1, 0) & move(m, 0, 1) & move(m, 0, -1)
        a, s = np.arctan2(y / 9.6, x / 12.6), np.clip((far - .68) / .32, -1, 1)
        light = -s * (np.cos(a) + np.sin(a)) * .7
        c.fill(m, 'ice', np.select([light > .25, light > -.35], [4, 3], 2))
        c.fill(m & ~inner & (light > .4), 'ice', 5); c.fill(m & ~inner & (light < -.55), 'ice', 1)
        if ramp:
            wet = inner & (yy > 9)
            c.fill(wet, ramp, np.select([light > .42, light > -.3, light > -.62], [3, 2, 1], 0))
            c.fill(wet & (yy == 10), ramp, np.where(np.abs(x) < 6, 3, 4)); c.fill(wet & (yy == 11) & (np.abs(x) < 7), ramp, 4)
            art("""
                .yY.
                yY..
                YY..
                YYG.
                .YGG""", gilt='..GYy')(c, 19, 15)
        c.map(4, 14, ['.w', 'ww', 'w.', 'w.', '..', 'w.'], key(**GLASS))
        art(CORK)(c, 10, 1)
        art('waaabbbbcc\naabbbbbccd\n.waabbbcc.')(c, 9, 4)
        art("""
            .yYYYYYYYGGg.
            yYYYYYYYGGGgg""", gilt='.gGYy')(c, 8, 25)
    return fn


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
    .tttttttttttt.
    .SSStSSStSSTt.
    ..tSSStSSStT..
    ...tttttttt...''', wine='.01234', straw='.tTSs')


def caravan_large(c):
    """The wagon has stopped; what is in the bottle has not."""
    tusk(c, (20, 13), (28.5, 11), (22, 21), 1.2, 1.2, 'straw', (3, 2, 1))
    glass(5, [(9, 15)] * 5 + [(8, 16), (7, 17), (5, 19), (4, 20), (3, 21)] + [(2, 22)] * 8, 12, 'wine', up=1, tilt=-.3)(c)
    yy, xx = np.mgrid[0:28, 0:28]
    c.fill((c.c // 8 == RAMP['wine']) & (yy < 12) & (xx > 12), 'ice', 3)
    m = (yy >= 17) & (yy <= 26) & (np.abs(xx - 12) <= 11.4 - np.clip(yy - 22, 0, 9) ** 2 * .2)
    wicker(c, m, 'straw', (3, 2, 1))
    c.fill(m & (yy < 19), 'straw', np.where(xx < 17, 4, 3) - (yy == 18) * 2)
    c.map(8, 1, ['.CKKQ.', '.CKQKQ', '.CKKQQ', 'waabbc', 'aabbcc'], key(**GLASS))


# ------------------------------------------------------------------ what mends one thing: the greens, the salves

ANTIDOTE = art('''
    ....CKKKQQ....
    ....CKKQQQ....
    .....abbc.....
    ..waabbbbbcc..
    .a4444444443c.
    .a3w22222221c.
    .a3wttttLT21c.
    .a3tttLLlTT1c.
    .a3ttLLlLTT1c.
    .a3ttLlLtTT1c.
    .a3tlttTTTT1c.
    .a2222222211c.
    .a2222222111c.
    .cccccccccccc.''', deep='.01234', plaster='...Tt', leaf='...lL')


def antidote_large(c):
    """It tastes of swamp, and there is duckweed on it."""
    glass(6, [(9, 18), (9, 18), (6, 21), (4, 23), (3, 24)] + [(2, 25)] * 15 + [(3, 24)], 11, 'deep', up=1)(c)
    art("""
        .CCKKKKKQQ.
        CCKKKKKKQQQ
        CKKQKKKQKQQ
        .KKKKQKQQQ.""")(c, 8, 1)
    art('waaabbbbccc')(c, 8, 5)
    art("""
        TTTTTTTTTTTtt.
        TTTTTTTTLLlttt
        TTTTTTLLLlLttt
        TTTTTLLLlLlttt
        TTTTLLLlLLlttt
        TTTTLLlLLltttt
        TTTTLlLLlttttt
        TTTllTllTttttt
        TTlTTTTTTttttd
        tttttttttttdd.""", plaster='..dtT', leaf='...lL')(c, 7, 14)
    art('.LL.LL.\nLLlLLLl', leaf='....lL')(c, 13, 11)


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


def stamina_large(c):
    """A gourd in glass, and the ends of its cord in the wind it gives back."""
    glass(6, [(10, 17)] * 2 + [(9, 18), (7, 20), (6, 21), (6, 21), (6, 21), (7, 20), (8, 19), (9, 18)], 9, 'leaf', up=2)(c)
    glass(16, [(7, 20), (5, 22), (4, 23), (3, 24), (3, 24), (3, 24), (3, 24), (3, 24), (4, 23), (5, 22), (7, 20)], 15, 'leaf', up=2)(c)
    art(CORK)(c, 10, 1)
    art('waaabbbbcc')(c, 9, 5)
    lay(c, art("""
        ....rRR.
        ..rRRsRR
        .RRss..s
        RRs.....""", madder='..sRr'), 19, 11)
    lay(c, art("""
        rRR.....
        .sRRRRRR
        ...sssRs
        ......s.""", madder='..sRr'), 19, 16)
    lay(c, art("""
        .rRRRRRRRRRR.
        rRRRRRRRRRRRR
        .sssssssssss.""", madder='..sRr'), 7, 14)
    lay(c, art("""
        .rR.
        rRRs
        RRss
        .ss.""", madder='..sRr'), 17, 13)
    bare(c)


EMBER = art('''
    ......iiII....
    ....iiIIIIIJ..
    ...iIIIfIIIJ..
    ...iIIffIIIIJ.
    ...iIIfFFIIIJ.
    ...IIIFFFIIJJ.
    ..kkkkkkkkIJJ.
    .iiiiIIIIIkJJ.
    iI44333322IkJ.
    iI43332221Jk..
    IiI322221JJk..
    IIIIIIIIIJJJ..
    IIIIIIIIJJJJ..
    .JJJJJJJJjj...''', hair='01234', tar='.jJIi', flame='.Ff')


def ember_large(c):
    """A tin that has been through its own fire; two fingers have been in it."""
    yy, xx = np.mgrid[0:28, 0:28]
    disc = ellipse(28, 28, 17, 9.4, 8.6, 8.2)
    solid(c, disc, 'tar', 3, 1)
    c.fill(ellipse(28, 28, 17, 9.4, 6.6, 6.2) & ~ellipse(28, 28, 17.6, 10, 6.4, 6), 'tar', 2)
    art("""
        ...f....
        ...ff...
        ..ffF.F.
        .fFFFFF.
        .FFeeFFo
        .FeeeeFo
        ..Fee.o.""", flame='.Ffe', hair='.o')(c, 13, 5)

    def tin(n):
        side = (np.abs(xx - 12) <= 10.8) & (yy >= 18) & (yy <= 25) | ellipse(28, 28, 12, 22.4, 10.8, 4)
        u = (xx - 12) / 10.8
        n.fill(side, 'tar', np.select([u < -.72, u < -.2, u < .5], [4, 3, 2], 1))
        n.fill(side & (yy > 24), 'tar', np.where(u < .3, 1, 0)); n.fill(side & (yy == 21), 'tar', np.where(u < .2, 2, 1))
        n.fill(ellipse(28, 28, 12, 17.4, 10.8, 4.6), 'tar', np.where(xx + yy * 2 < 44, 5, 3))
        well = ellipse(28, 28, 12, 17.6, 9.3, 3.5)
        n.fill(well, 'hair', np.select([xx + yy * 1.4 < 32, xx + yy * 1.4 < 42], [3, 2], 1))
        n.fill(well & (yy < 15), 'hair', 0)
    lay(c, tin)
    art("""
        ..444..444...
        444334443344.
        .11222112224.
        ....111...1..""", hair='01234')(c, 6, 15)
    for x, y in ((5, 23), (6, 23), (16, 24), (21, 6), (22, 7)):
        c.dot(x, y, C('rust', 3))
    bare(c)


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
    ..vvvvvvvvvv..''', leaf='...l.L', oak='..vVUu', gel='..hgG')


def troll_large(c):
    """The box was dead wood when Vex filled it."""
    yy, xx = np.mgrid[0:28, 0:28]
    u = (xx - 13.5) / 11.5
    tones = np.select([u < -.72, u < -.05, u < .55], [5, 4, 3], 2)
    pot = (np.abs(xx - 13.5) <= 10.6 - np.clip(yy - 23, 0, 9) ** 2 * .3) & (yy >= 16) & (yy <= 26)
    c.fill(pot, 'oak', tones); c.fill(pot & ((yy == 20) | (yy == 24)), 'oak', tones - 1); c.fill(pot & (yy == 26), 'oak', 1)
    art("""
        ggggGGgggGGGggggGGGGHH
        .gGG.gG.gGGGG..GGH.HH.
        ..G..GG..GGG....GH..H.
        .....G....G.....H.....
        ..........G...........""", gel='..HGg')(c, 3, 16)
    top = (np.abs(xx - 13.5) <= 11.6) & (yy >= 12) & (yy <= 15) | ellipse(28, 28, 13.5, 12, 11.6, 2.4)
    lay(c, lambda n: (n.fill(top, 'oak', tones - (yy > 13)), n.fill(ellipse(28, 28, 13.5, 11.8, 9.4, 1.5), 'oak', np.where(xx < 16, 4, 3)),
                      n.fill(ellipse(28, 28, 13.5, 11.8, 5.4, .8), 'oak', 3)))
    tusk(c, (13, 12), (13, 8), (15, 6), 1, .8, 'leaf', (5, 4, 3))
    lay(c, petals, 14, 9, [(-158, 10, 2.7, .5)], 'leaf', (5, 4, 3))
    lay(c, petals, 14.5, 7, [(-32, 11.5, 3, .5)], 'leaf', (5, 4, 3))
    bare(c)


# ------------------------------------------------------------------ caught, picked and dug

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


def wisp_large(c):
    """It has thrown itself at that side of the glass all morning."""
    yy, xx = np.mgrid[0:28, 0:28]
    jar = (np.abs(xx - 13.5) <= 10) & (yy >= 9) & (yy <= 25) | (np.abs(xx - 13.5) <= 8.6) & (yy >= 8) & (yy <= 26)
    inner = jar & move(jar, 1, 0) & move(jar, -1, 0) & move(jar, 0, -1)
    c.fill(jar, 'ice', np.where(xx < 9, 4, 2)); c.fill(jar & (yy > 24), 'ice', 1)
    glow = np.hypot(xx - 12.4, (yy - 18) * .9)
    c.fill(inner, 'water', np.select([glow < 6.2, glow < 8.6], [2, 1], 0))
    art("""
        .....y......
        .....yy.....
        ....yYy..y..
        ....yYYy.yy.
        ..y.yYYYyYy.
        .yYyYYYYYYy.
        .yYYYWWYYYYy
        yYYkWWWWkYYy
        yYYkkWWkkYYy
        yYYWkWWkWYYy
        yYYWWWWWWYYy
        .yYYWWWWYYy.
        ..yyYYYYyy..
        ....yyyy....""", water='....yY', mist='....W')(c, 7, 11)
    c.map(5, 11, ['w.', 'ww', 'ww', 'ww', 'w.', '..', 'w.'], key(**GLASS)); c.rect(21, 13, 21, 20, C('ice', 3))
    art("""
        .....DDDDDDDEE......
        ...DDDDDDDDDDEEE....
        ..DDDDDDDDDDDEEEe...
        ..DDDDDDDDDDEEEEe...
        ..ssssssssssrrrrr...
        .DDEDDDEDDDEDDEEeee.
        .DeEDDeEDDDeEDEeEEe.
        ..e..De..De..Ee..e..""", drift='...eED', madder='.r.s')(c, 4, 1)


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


def herb_large(c):
    """Sage from under the trees, cut with a knife and tied with what was at hand."""
    for x0, y0, x1, y1 in ((16, 16, 24, 26), (15, 17, 20, 26), (17, 15, 26, 22)):
        lay(c, tusk, (x0, y0), ((x0 + x1) / 2 + 1, (y0 + y1) / 2), (x1 - .4, y1 - .4), 1, .9, 'leaf', (4, 3, 2), line=('leaf', 0))
    for x, y, angle, long, wide in ((16, 13, -62, 12.5, 3), (15, 17, 172, 14, 3.1), (16, 15, -88, 14.5, 3.3), (15, 16, -162, 14.6, 3.3), (16, 16, -125, 18, 3.9)):
        lay(c, petals, x, y, [(angle, long, wide, .52)], 'leaf', (5, 4, 3), line=('leaf', 1))
    lay(c, art("""
        ..TT..
        .TTtT.
        TTtTTt
        tTTtTt
        .tTTt.
        ..tt..""", drift='...tT'), 14, 13)
    bare(c)


MOSS = art('''
    ....NNMM......
    ..mNNMMMMSSs..
    .mNNMMMMMSSSs.
    .NMMMMmMMsSSs.
    .MMmMMsmSSSSs.
    .MmSmSSSSSSSs.
    .MsScccccSSS..
    .mSSScScSSS...
    .mSSSScSSSSSs.
    ..SSScScSSSMm.
    ..SScccccSNMMm
    .NmSSSSSmNMMMm
    MMMmSSSmNMMMMm
    .mmmmmmmmmmmm.''', moss='.hmMN', stone='.csS')


def moss_large(c):
    """On the stone it was scraped from; whoever carved the hourglass had a point."""
    yy, xx = np.mgrid[0:28, 0:28]
    slab = ((np.abs(xx - 14) <= 9.6) & (yy >= 11) | ellipse(28, 28, 14, 11, 10, 8.4)) & (yy < 26) & ~((yy > 13) & (yy < 19) & (xx - np.abs(yy - 16) > 21))
    c.fill(slab, 'stone', np.where(xx < 7, 4, np.where(xx < 19, 3, 2)))
    c.fill(slab & ~move(slab, 0, 1) & (xx > 16), 'stone', 4)
    art("""
        1111111
        .1...1.
        .12.21.
        ..121..
        ...1...
        ..1.1..
        .1.2.1.
        .12221.
        1111111""", stone='012345')(c, 11, 12)
    c.line(21, 19, 19, 22, C('stone', 1)); c.line(19, 22, 20, 24, C('stone', 1))
    fringe = np.array([19, 21, 20, 17, 14, 13, 14, 11, 10, 11, 10, 8, 9, 9, 7, 8, 7, 5, 5, 4, 0, 0, 0, 0])
    top = (ellipse(28, 28, 13, 11, 11.6, 9.8) | (np.abs(xx - 13) < 11.2) & (yy > 11)) & (yy < np.interp(xx, range(2, 26), fringe))
    lay(c, lambda n: n.fill(top, 'moss', 2), line=('stone', 0))
    for x, y, rx, ry, t in ((15.4, 3.8, 5.4, 4, 3), (5.4, 13.4, 4, 6, 3), (9, 7.4, 6, 5, 4)):
        c.put(kept(c, top, ball, x, y, rx, ry, 'moss', (t, t - 1, t - 1, t - 2)), 0, 0)
    for x, y, rx, ry, t in ((23, 22.4, 3.6, 3.4, 3), (18.4, 24.6, 4.6, 2.8, 4), (5, 25, 3.6, 2, 3)):
        lay(c, ball, x, y, rx, ry, 'moss', (t, t - 1, t - 2, t - 3), line=('stone', 0))
    bare(c)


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


def lily_large(c):
    """Open, so it has snowed; there is still ice on its leaf."""
    tusk(c, (11, 11), (20, 15), (24.5, 25.5), 1.1, 1, 'pine', (4, 3, 2))
    lay(c, petals, 20, 18, [(118, 9, 2.2, .45)], 'pine', (4, 3, 2)); lay(c, petals, 21, 17, [(-38, 7, 2, .45)], 'pine', (4, 3, 2))
    for far, angles, tones in ((10.2, (0, 120, 240), (4, 3, 2)), (10.6, (60, 180, 300), (5, 4, 3))):
        for a in angles:
            lay(c, petals, 10.5, 11, [(a - 14, far, 3.2, .5)], 'hoar', tones, line=('hoar', 1))
    art("""
        ..y..
        y.g.y
        .gYg.
        y.g.y
        ..Y..""", amber='...Yy', pine='....g')(c, 8, 9)
    c.map(16, 23, ['ww', 'a.'], key(**GLASS)); c.map(25, 13, ['w'], key(**GLASS))
    bare(c)


def black_lily(c):
    petals(c, 7.5, 7.5, [(a, 7.4, 2.2, .55) for a in range(0, 360, 60)], 'glacier', (1, 0, 0))
    petals(c, 7.5, 7.5, [(a, 7.4, 2.3, .55) for a in range(30, 360, 60)], 'glacier', (3, 1, 2))
    c.map(6, 6, ['.w..', 'wYy.', '.yyz', '..z.'], key(gilt='..zyY', ice='.....w'))


def black_lily_large(c):
    """Wide as a plate; one sees the dark of the lake through it."""
    for far, wide, turn, tones in ((13.4, 3.6, 0, (1, 0, 0)), (13.4, 4, 30, (3, 1, 2))):
        for a in range(turn, 360, 60):
            lay(c, petals, 13.5, 13.5, [(a, far, wide, .55)], 'glacier', tones, line=('glacier', 0))
    c.map(10, 10, ['..ww...', '.w.y.y.', 'w.yYy..', '..YYz.z', '.y.zz..', '...z.z.'], key(gilt='..zYy', ice='....w'))
    bare(c)


REED = art('''
    .u......u.....
    ..u.....uU....
    ..uUU...uUv...
    ..UUUv..UUv.M.
    ...UUUv..Uv.M.
    ....UUUv.vgmM.
    M....vUv..gmM.
    mM....vgg.GMm.
    .mMm...gG.Gm..
    ..mMMm..gGG...
    ....mMMmTTTt..
    ......mmTTtt..
    .........GgGg.
    .........BB.BB''', chestnut='.vUu', khaki='...gG', drift='...tT', soul='..B', leaf='...mM')


def reed_large(c):
    """Cut where they are full: it shows blue at the ends."""
    for a, b, d, r0, r1 in (((19, 18), (24.4, 9), (21, 1.4), 1.7, .5), ((18, 19), (9, 22), (1.4, 15.4), 1.7, .5)):
        lay(c, tusk, a, b, d, r0, r1, 'leaf', (4, 3, 2))
    for tip, foot in (((11.6, 1.6), (25.4, 21)), ((2, 2), (24.4, 24.4)), ((6, 12), (21, 25.4))):
        long = np.hypot(tip[0] - 18.5, tip[1] - 18.5)
        ux, uy = (18.5 - tip[0]) / long, (18.5 - tip[1]) / long
        at = lambda far: (tip[0] + ux * far, tip[1] + uy * far)
        lay(c, tusk, tip, at(long / 2), at(long), .6, 1, 'khaki', (5, 4, 3))
        lay(c, tusk, at(long), ((18.5 + foot[0]) / 2, (18.5 + foot[1]) / 2), foot, 1, 1.3, 'khaki', (5, 4, 3))
        lay(c, tusk, at(3.4), at(3.4 + long * .22), at(3.4 + long * .44), 1.7, 1.9, 'chestnut', (3, 2, 1))
        c.map(int(foot[0]) - 1, int(foot[1]) - 1, ['.B', 'Bb'], key(soul='..bB'))
    lay(c, art("""
        ...TT..
        .TTTtT.
        TTTtTTt
        .tTTTt.
        ..tTt..""", drift='...tT'), 15, 16)
    bare(c)


ROOT = art('''
    ...uuu....u...
    ..uTTTu..uV...
    .uTRRTTu.V....
    uTRTTRTUuV....
    uTRTTRTUV.....
    uTTRRTUVUu....
    .uTTTUUUVUu...
    ..uuUVUUUVUu..
    .uV.VUUVUUVU.u
    .V...VUUVUUVuV
    ......VUUVUUV.
    .....uVVUUVUu.
    .....V..VVUUUu
    ..........vVVV''', cocoa='.vVU', umber='...u', tan='..R.T')


def root_large(c):
    """Dense as stone: it kept a tooth of the axe."""
    for a, b, d in (((11, 14), (8, 17.4), (8.6, 22)), ((19, 13), (22.6, 13), (24.4, 8.6)), ((15.6, 19), (13, 22), (14.4, 25.6)),
                    ((21, 19), (24, 17.4), (26, 18.6)), ((14, 9), (17.6, 8), (18.6, 4.4))):
        lay(c, tusk, a, b, d, 1.2, .55, 'cocoa', (4, 3, 1))
    lay(c, tusk, (16.6, 15), (18.6, 22.4), (25.6, 25), 4.2, .7, 'cocoa', (3, 3, 2), line=('cocoa', 1))
    lay(c, tusk, (7.6, 7.6), (15, 9.4), (17, 15.6), 5.6, 4.2, 'cocoa', (3, 3, 2), line=('cocoa', 3))
    for x0, y0, x1, y1, t in ((13, 5, 18, 10, 4), (18, 10, 20, 15, 4), (12, 9, 16, 13, 1), (16, 13, 18, 19, 1), (11, 13, 14, 16, 1), (18, 19, 21, 22, 1), (15, 8, 18, 12, 1)):
        c.line(x0, y0, x1, y1, C('cocoa', t))
    yy, xx = np.mgrid[0:28, 0:28]
    along, over = (xx + yy - 13) / 2 ** .5, (xx - yy) / 2 ** .5
    ring = np.hypot(along / 3.9, over / 6)
    lay(c, lambda n: n.fill(ring <= 1, 'tan', np.select([ring < .3, ring < .56, ring < .84], [2, 4, 3], 4)), line=('cocoa', 0))
    c.map(9, 8, ['..wi', '.wiI', 'wiI.', 'iI..'], key(iron='...Iiw'))
    bare(c)


BASKET = art('''
    .....hHHh.....
    ...hH....Hh...
    ..h..uuUU..h..
    .h..uuUUUv..h.
    .h..UUUUvv..h.
    .rRR.WWi..uUU.
    rRRRnWWi.uUUUv
    .nWn.WWi..Wi..
    BBBBBBBBBBBBBb
    .bbbbbbbbbbbb.
    .BBbBBbBBbBBb.
    ..bBbbBbbBbb..
    ..BBbBBbBBbb..
    ...bbbbbbbb...''', hide='..hHB', umber='..vUu', linen='....iW', cocoa='...b', madder='.nRr')


def cap(c, x, y, rx, ry, ramp, t, stem=0):
    """A mushroom: `x`, `y` the middle of its cap's rim."""
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    if stem:
        c.fill((np.abs(xx - x) <= rx * .36) & (yy >= y) & (yy <= y + stem), 'plaster', np.where(xx < x - .5, 4, np.where(xx < x + 1, 3, 2)))
    c.fill(ellipse(c.h, c.w, x, y, rx, 1.3), 'plaster', np.where(xx < x, 3, 2))
    ball(c, x, y, rx, ry, ramp, (t + 1, t, t - 1, t - 2), within=yy <= y)


def basket_large(c):
    """The Deepwood's best; somebody's thumb has been at the big one, and it was no small thumb."""
    yy, xx = np.mgrid[0:28, 0:28]
    lay(c, rod, arc(13.5, 14, 11, 180, 0, squash=1.08), 1, 'hide', 3)
    for x in range(3, 25, 3):
        c.shade((xx == x) & (yy < 14) & (c.c // 8 == RAMP['hide']), -1)
    c.fill((np.abs(xx - 13.5) < 10) & (yy > 11) & (yy < 18), 'ink', 0)
    lay(c, cap, 20, 12.6, 5, 4.6, 'madder', 3, 5)
    lay(c, cap, 12, 10.4, 6.2, 6, 'umber', 3, 7)
    c.map(13, 6, ['.11.', '1112', '.33.'], key(umber='.123'))
    lay(c, cap, 6.4, 15, 4.4, 3.6, 'chestnut', 3, 2)
    m = (yy >= 17) & (yy <= 26) & (np.abs(xx - 13.5) <= 11.8 - np.clip(yy - 18, 0, 9) * .32)
    lay(c, wicker, m, 'hide', (4, 3, 1))
    c.fill(m & (yy < 19), 'hide', np.where(xx < 17, 5, 4) - (yy == 18) * 2)
    bare(c)


SMALL = dict(
    potion_hp=HP, greater_potion=GREATER, phoenix_draught=PHOENIX, potion_mp=MP, lantern_draught=LANTERN, elixir=ELIXIR, dragon_tonic=DRAGON,
    fountain_tonic=FOUNTAIN, everflask=EVERFLASK, everflask_empty=DRY, caravan_cordial=CARAVAN, antidote=ANTIDOTE, stamina_draught=STAMINA,
    ember_salve=EMBER, troll_salve=TROLL, wisp_jar=WISP, forest_herb=HERB, grave_moss=MOSS, frost_lily=LILY, black_ice_lily=black_lily,
    marsh_reed=REED, deep_root=ROOT, tomas_basket=BASKET,
)
LARGE = dict(
    potion_hp=hp_large, greater_potion=greater_large, phoenix_draught=phoenix_large, potion_mp=mp_large, lantern_draught=lantern_large,
    elixir=elixir_large, dragon_tonic=dragon_large, fountain_tonic=fountain_large, everflask=ring('votive'), everflask_empty=ring(),
    caravan_cordial=caravan_large, antidote=antidote_large, stamina_draught=stamina_large, ember_salve=ember_large, troll_salve=troll_large,
    wisp_jar=wisp_large, forest_herb=herb_large, grave_moss=moss_large, frost_lily=lily_large, black_ice_lily=black_lily_large,
    marsh_reed=reed_large, deep_root=root_large, tomas_basket=basket_large,
)
