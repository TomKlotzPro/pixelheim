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


def glass(y0, spans, level, ramp, up=0, dark=(-.6, .42, .98), gleam=True):
    """A blown bottle and what is in it: `spans` its rows from y0 down (left and right, both in), full from `level` down.
    `up`: how far up its ramp the liquor starts. The light comes in at the upper left, stands as a window on the glass, and gathers again inside the lower right."""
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
        wet = inner & (yy >= level)
        if wet.any():
            v = (yy - (level + last) / 2) / ((last - level) / 2)
            d = u * .8 + v * .5
            c.fill(wet, ramp, np.select([d < dark[0], d < dark[1], d < dark[2]], [up + 3, up + 2, up + 1], up))
            c.shade(wet & (u > .46) & (u < .8) & (v > -.05) & (v < .8), 1)                        # the light gathered
            c.fill(wet & (u > .56) & (u < .76) & (v > .2) & (v < .62), ramp, up + 3)
            c.fill(inner & (yy == level - 1) & (np.abs(u) < .62), ramp, up + 3)                       # its face, a little from above
            c.fill(wet & (yy == level), ramp, np.where(np.abs(u) < .62, up + 3, up + 4))
            c.fill(wet & (yy == level + 1) & (np.abs(u) < .84), ramp, up + 4)
        if gleam:
            tall = max(2, round((last - level) * .3))
            near = (xx - left[yy] >= 3) & (xx - left[yy] <= 4)
            c.fill(near & (yy > level + 2) & (yy <= level + 2 + tall), 'ice', 5)
            c.fill(near & (yy == level + 4 + tall), 'ice', 4)
    return fn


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
CHERRIES = '''
    ....000...
    ...0..0...
    ..00..00..
    .0000.0000
    002000200.
    0000.0000.
    .00...00..'''

HP_LARGE = both(
    glass(7, [(10, 17)] * 2 + round_(13.5, 17, 11.4, 9.8, 9, 26), 13, 'red'),
    lambda c: art(CORK)(c, 10, 1),
    lambda c: art('waaabbbbcc\naabbbbbccd')(c, 9, 5),
    lambda c: art(CHERRIES, red='0.2')(c, 9, 18),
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
    ....jIIIIj....
    ...jI....Ij...
    ...j......j...
    ...j.CKKQ.j...
    ..gGGGGGGHHh..
    ..a33222221c..
    ..a22333221c..
    ..a23yy3221c..
    ..a23yW3211c..
    ..a22333211c..
    ..a22222110c..
    ..a22211110c..
    .gGGGGGGGGHHh.
    .GGGGGGGHHHhh.''', soul='01234', oldgold='.hHGg', iron='.j.I', flame='...yW')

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
    ..........Ff
    ........FFgf
    ......FFggFf
    .....FggdgFf
    ....FggdggF.
    ...FggdggFf.
    ...FgdgggF..
    ..FgdgggFf..
    ..FgdggFf...
    ..fdggFf....
    ..dggf......
    .dFf........
    d...........'''

PHOENIX_LARGE = both(
    lambda c: art(PLUME, gold='.dfFg')(c, 14, 1),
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
    .....abbcs....
    ...aa4443csT..
    ..a4432221cTT.
    ..a3w22211cTt.
    ..a3w22211cTt.
    ..a3322211cT..
    ..a3322211c...
    ..a3222110c...
    ...a22110c....
    ...gGGGGHh....''', petal='01234', gilt='.hHGg', plaster='...tT', red='.s')

DRAGON = art('''
    .......e......
    ......eE......
    .....eEE......
    .....eEEz.....
    ....gGGGHh....
    ...a44443bc...
    ..a3wsSSt21c..
    .a3wsSSSSt21c.
    .a32sSSSSt21c.
    ja322SSSt211cj
    ji3222tt2211ij
    .jia2222111ij.
    .jjia2211ijj..
    ..jjjiiijjj...''', amber='.01234', ember='..t.Ss', ivory='..zEe', gilt='.hHGg', blackiron='.j..i')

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
    .....gGG......
    .....GGHH.....
    ....aabbcc....
    ..aa444443cc..
    .a43333332 21c.
    a43w......221c
    a3w2......221c
    a322......211c
    a3222....2211c
    .a322222221 1c.
    ..ca2211111cc..
    ....cccccc....'''


SMALL = dict(potion_hp=HP, greater_potion=GREATER, phoenix_draught=PHOENIX, potion_mp=MP, lantern_draught=LANTERN, elixir=ELIXIR, dragon_tonic=DRAGON, fountain_tonic=FOUNTAIN)
LARGE = dict(potion_hp=HP_LARGE, greater_potion=GREATER_LARGE, phoenix_draught=PHOENIX_LARGE, potion_mp=MP_LARGE, lantern_draught=lantern_large)
