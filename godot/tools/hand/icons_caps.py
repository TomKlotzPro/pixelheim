"""What one wears on the head and on the hands: eleven helms, hoods and caps, seven pairs of gloves (icons.py packs them).

A cap is what the hero's portrait wears (tools/doll_art.py), taken off and turned to face us: empty, one dark opening, never two
eyes. Gloves stand on their cuffs, backs to us, the fingers up, the thumb out to the left; the other of the pair behind.
In the maps a digit is a tone of the thing's own ramp, 0 its darkest; letters are what else it is made of, `k` the dark inside.
"""
import numpy as np
from kit import C, INK, Cel, ellipse, grow, move, poly

DARK, DIM = C('jet', 0), C('jet', 1)


def K(ramp, by=0, **more):
    """A map's key: the ramp's tones by their digits (`by`: all of them lighter or darker), the dark inside, and `more`."""
    return dict({str(i): C(ramp, i + by) for i in range(6)}, k=DARK, K=DIM, **more)


def rows(text):
    out = text.split()
    assert len({len(r) for r in out}) == 1, [(r, len(r)) for r in out]
    return out


def small(key, text, y=1):
    """A thing of 14 x 14 at most, typed whole."""
    r = rows(text)
    return lambda c: c.map(1 + (14 - len(r[0])) // 2, y, r, key)


def spans(c, y, *ends):
    """A silhouette typed a row at a time: from which column to which, from row `y` down (several pieces a row: more ends)."""
    m = np.zeros((c.h, c.w), bool)
    for j, row in enumerate(ends):
        for a, b in zip(row[::2], row[1::2]):
            m[y + j, a:b + 1] = True
    return m


def ball(c, m, ramp, at, r, cuts, top):
    """Flat bands round the light at `at`: a tone less past each of `cuts`."""
    y, x = np.mgrid[0:c.h, 0:c.w]
    d = np.hypot((x - at[0]) / r[0], (y - at[1]) / r[1])
    c.fill(m, ramp, top - sum((d > k).astype(int) for k in cuts))


def edges(c, m, up=1, down=1):
    """The upper left edge of a form a tone lighter, its lower right one darker."""
    lit, low = m & ~(move(m, 1, 0) & move(m, 0, 1)), m & ~(move(m, -1, 0) & move(m, 0, -1))
    c.shade(lit & ~low, up)
    c.shade(low & ~lit, -down)


QUILL = dict(q=C('plaster', 2), w=C('plaster', 4), W=C('plaster', 5), v=C('plaster', 1))
BRASS = dict(g=C('gilt', 2), G=C('gilt', 3), y=C('gilt', 4), n=C('gilt', 1))

# ------------------------------------------------------------------ small: 14 x 14
SMALL = {
    # the huntsman's hat, a gull's quill laid back in its band
    'leather_cap': small(K('umber', b=C('cocoa', 0), B=C('cocoa', 1), **QUILL, **BRASS), '''
        .wW...........
        wWWw..43.32...
        qwWWw3433232..
        .qwWw43322221.
        ..qww43222221.
        ...qw43222221.
        ....qgggggggg.
        43..bbbbyGbb21
        4433bbbbGgb221
        34433333322221
        .233222222211.
        ...111111100..''', 2),
    # Hilda's pattern: a dome, a brow, two cheek pieces, horsehair
    'iron_helm': small(K('iron', h=C('rust', 4), H=C('rust', 5), j=C('rust', 3), J=C('rust', 2)), '''
        ...hHHHhj.....
        .hHhhhjjjj....
        hHhjj5443.....
        hhj.5544433...
        hj.554443332..
        jj.544443322..
        j..544433322..
        ..55544443332.
        ..12221222111.
        ...54kkkkk32..
        ...54kkkkk32..
        ...543kkkk32..
        ....54kkk32...
        .....4...2....'''),
    # a dragon's brow: its scales, its horns, a guard for the nose
    'wyrm_visor': small(K('pine', a=C('ivory', 4), b=C('ivory', 3), d=C('ivory', 2), e=C('ivory', 1)), '''
        ab..........dd
        ab..........bd
        abb..4443..bbd
        abb.434332.bbe
        .bbd44343322e.
        ..d434343222..
        ...443433322..
        ..55555443333.
        ..22224432111.
        ..43kkk43kk32.
        ..43kkk43kk32.
        ..43kkkkkkk32.
        ...43kkkkk32..
        ....4.....2...'''),
    # old Greymaw's grey head laid over the brow, the forest gone quiet under it
    'greymaw_hood': small(K('pelt', p=C('chest', 2), t=C('ivory', 4), n=C('jet', 1)), '''
        .54........32.
        .5p4......3p2.
        .5pp454433pp2.
        ..55455443322.
        .5544455433322
        .5443345433222
        55443345433222
        544325nn423322
        5432k4nn3k2322
        543kk4333kk322
        543kktkktkk322
        543kkkkkkkk322
        4.43kkkkkk32.2
        ..4.kkkkkk.2..'''),
    # waxed sailcloth, its peak fallen back, bound with rope
    'oilskin_hood': small(K('woad', s=C('plaster', 4), S=C('plaster', 3), **BRASS), '''
        2.............
        32...3332.....
        .333233221....
        .33323322211..
        ..333322yG21..
        ..33332sGg221.
        .33332skks221.
        .3332skkkks21.
        .3332skkkks21.
        .3332skkkks21.
        .3332skkkks11.
        .33222skks211.
        33322222222110
        .3222221111100'''),
    # the seam's own iron, dark as a cellar, and its fire not out
    'blackiron_helm': small(K('blackiron', y=C('flame', 3), o=C('flame', 1), e=C('rust', 2), d=C('rust', 1), c=C('rust', 3), f=C('rust', 4)), '''
        y............y
        oy..........yo
        oo...3443...oe
        eoo.344332.oee
        .eoo3433322eed
        ..ee3433322ed.
        ...344333222..
        ..fccfccfccfe.
        ..33334332222.
        ..4kkkkkkkk22.
        ..33334332222.
        ...333433222..
        ....3343222...
        .....3322.....'''),
    # Greyhold's old pattern: a steel cap, a slit to see by
    'warden_helm': small(K('slate', T=C('tide', 4), t=C('tide', 3), u=C('tide', 2), c=C('mist', 4), C=C('tide', 5)), '''
        ....TTTtt.....
        ..TTttttttu...
        .TTtu5443.....
        TTtu554433....
        Ttu.5444333...
        tu.554443332..
        tu.554443332..
        u.55555c44433.
        ..2222ccC2211.
        ..4kkkkkkkk2..
        ..54kkkkkk32..
        ..5544kk3322..
        ...544kk332...
        ....54kk32....'''),
    # Blackiron's one brakeman: his wheel in brass
    'brakemans_cap': small(K('ember', b=C('blackiron', 1), B=C('blackiron', 2), v=C('blackiron', 3), V=C('blackiron', 4), **BRASS), '''
        .....4443.....
        ..4444433332..
        .444433333322.
        44433333333222
        4433333gG33222
        .43333Gy1g322.
        ..3333g1yn22..
        ..bbbbbgnbbb..
        ..gGGggggggn..
        ..bbbbbbbbbb..
        .VvBBBBBBBBbb.
        VvBBBBBBBBBBbb
        ..bbbbbbbbbb..'''),
    # yeti fur, its tip bent by the cold, lined with lily-woven cloth
    'frost_hood': small(K('frostfur', i=C('ice', 3), I=C('ice', 5), l=C('blue', 2), L=C('blue', 3)), '''
        ....55543.....
        ..555444433...
        .55555444433..
        .4..555444332.
        .I..555444432.
        .i.55455444432
        ...55444444432
        ..5554lkkl4332
        ..554lkkkLl432
        ..544lkkkkL332
        ..555lkkkkL432
        ..554lkkkkL332
        ..454lkkkLl32.
        ..4.4llkll3.3.'''),
    # Rolf's: knitted, long, and it falls where it likes
    'rolfs_nightcap': small(K('shroud', w=C('lilac', 4), W=C('lilac', 3), v=C('lilac', 2)), '''
        ....44443.....
        .444443343....
        44334433333...
        433344333332..
        432.4323232322
        332.4333333322
        322.4323232322
        32.WwWWwWWvWWv
        32.wWwWWwWWvWv
        .w..vWvvWvvWv.
        wWWv..........
        wWvv..........
        .vv...........'''),
    # somebody's straw hat, the wind still in its ribbon
    'lost_hat': small(K('straw', w=C('plaster', 5), r=C('woad', 2), R=C('woad', 3), x=C('woad', 1)), '''
        .....4433.....
        ...44443332...
        ...44433332...
        ..4443333322..
        ..4433333322..
        ..RRrrrrrrxx..
        .3RRrrrrrrxx2.
        444Rrrrrrrxw33
        4444333333ww22
        .333333333ww2.
        ...22222222...''', 2),
}


# The pair in small: one hand and its cuff, 11 x 13, typed whole; the other is the same behind it, three pixels over, one up,
# a tone darker, the plum line between the two.
def before(c, front):
    c.c[grow(front.a) & ~front.a & c.a] = INK
    c.put(front, 0, 0)


def gloves(key, text, dx=3, dy=-1):
    r = rows(text)

    def draw(c):
        back, front = Cel(c.w, c.h), Cel(c.w, c.h)
        front.map(1, 15 - len(r), r, key)
        back.map(1 + dx, 15 - len(r) + dy, r, key)
        back.shade(back.a, -1)
        c.put(back, 0, 0)
        before(c, front)
    return draw


for name, make in {
    # a mitten, knitted: a block, a thumb, a cuff rolled twice
    'wool_gloves': gloves(K('gloom', w=C('lilac', 4), W=C('lilac', 3), v=C('lilac', 2)), '''
        .....4433..
        ....444333.
        ....4433332
        4...4333332
        44..4333332
        443.4333322
        .4444333322
        ..444333322
        ...44333222
        ...4333322.
        ...wWwWvWv.
        ...wWwWvWv.
        ...4333322.'''),
    # hide, an iron back, a wide cuff the sparks have scorched
    'smith_gauntlets': gloves(K('pelt', i=C('iron', 5), I=C('iron', 4), j=C('iron', 3), J=C('iron', 1), x=C('soot', 0), o=C('flame', 1)), '''
        .......43..
        ....44.43.3
        ....44.43.3
        4...4414313
        44..4443333
        443.iiIIIjj
        .444iIIIjjj
        ..44IIIjjjJ
        ...44JJJJJ.
        ....433322.
        ...44333322
        ..4433xx322
        ..433333222'''),
    # the fingers bare; the stitching spells something
    'runed_grips': gloves(K('lilac', -2, y=C('gilt', 4), Y=C('gilt', 3), b=C('boot', 1), B=C('boot', 3), h=C('lilac', 3), H=C('lilac', 2)), '''
        .......hh..
        ....hh.44.H
        h...44.43.3
        44..4414313
        443.4443333
        .44443yy332
        ..4443y3y32
        ...443yy322
        ....443322.
        ...BBBBbbb.
        ...4433322.
        ...BBBBbbb.'''),
    # waxed, fingerless, for the knots: the one laid on the other
    'oilskin_gloves': gloves(K('woad', -1, s=C('plaster', 4), S=C('plaster', 3)), '''
        ...ss.ss.
        s..44.33.
        44.4413.2
        444443332
        .44433322
        ..4333222
        ..433322.
        ..sSsSsS.
        ..433322.
        ..433322.''', 5, -3),
    # knuckles like anvils, a cuff like a bell
    'blackiron_gauntlets': gloves(K('blackiron', c=C('rust', 3), C=C('rust', 4), d=C('rust', 2)), '''
        .......43..
        ....43.43.3
        ....43.32.2
        4...3211212
        44..4444433
        443.4433322
        .4431111111
        ..444443332
        ...4111111.
        ....433322.
        ...43333222
        ..433333222
        ..Ccccccddd'''),
    # steel on the back, soft in the palm
    'warden_gloves': gloves(K('slate', t=C('tide', 4), T=C('tide', 3), u=C('tide', 2)), '''
        .......54..
        ....55.54.4
        ....54.43.3
        4...5414313
        44..5554443
        443.1111111
        .4445544433
        ..441111111
        ...4544433.
        ....tTTTuu.
        ...55444332
        ..554443332
        ..tTTTTTuuu'''),
    # yeti fur at the wrist, the hand open to shape a spell
    'frost_mitts': gloves(K('frostfur', 1, i=C('ice', 3), I=C('ice', 2), j=C('ice', 1)), '''
        .....IIII..
        ....Ikkkkj.
        i...iIIIIIj
        44..4433333
        443.4433332
        .4444333332
        ..444333322
        ...iiIIIjj.
        ..444443333
        .4443444332
        44444444332
        .4.44.33.2.'''),
}.items():
    SMALL[name] = make


LARGE = {}
