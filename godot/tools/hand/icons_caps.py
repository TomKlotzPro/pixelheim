"""What one wears on the head and on the hands: eleven helms, hoods and caps, seven pairs of gloves (icons.py packs them).

A cap is what the hero's portrait wears (tools/doll_art.py), taken off and turned to face us: empty, one dark opening, never two
eyes. Gloves stand on their cuffs, backs to us, the fingers up, the thumb out to the left; the other of the pair behind.
In the maps a digit is a tone of the thing's own ramp, 0 its darkest; letters are what else it is made of, `k` the dark inside.
"""
import numpy as np
from kit import C, INK, Cel, grow, move


def K(ramp, by=0, **more):
    """A map's key: the ramp's tones by their digits (`by`: all of them lighter or darker), the dark inside, and `more`."""
    return dict({str(i): C(ramp, i + by) for i in range(6)}, k=C('jet', 0), **more)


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


def scaly(c, m, wide=4, tall=3):
    """Overlapping scales over a form already shaded: a row lies half a scale along from the one it covers."""
    y, x = np.mgrid[0:c.h, 0:c.w]
    at, down = (x + wide // 2 * (y // tall % 2)) % wide, y % tall
    c.shade(m & (at == 1) & (down < tall - 1), 1)
    c.shade(m & ((at == 0) | ((down == tall - 1) & (at != wide // 2))), -1)
    c.shade(m & (at == 0) & (down < tall - 1), -1)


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
    # a dragon's brow: its scales, its horns, a visor let down to the nose, a slit in it
    'wyrm_visor': small(K('pine', a=C('ivory', 4), b=C('ivory', 3), d=C('ivory', 2), e=C('ivory', 1)), '''
        .a..........d.
        ab..........bd
        abb..4443..bbd
        abbd434332abbd
        .abb44343322d.
        ..bb34343222..
        ...443433322..
        ..55555443333.
        ..44444433322.
        ..4kkkkkkkk22.
        ..54444333222.
        ..44344332322.
        ...443433222..
        .....4332.....'''),
    # old Greymaw's grey head laid over the brow, the forest gone quiet under it
    'greymaw_hood': small(K('pelt', p=C('chest', 2), t=C('ivory', 4), n=C('jet', 1), h=C('boot', 1)), '''
        .4..........2.
        .54........32.
        .5p4.4544.3p2.
        ..54445443322.
        .5441454413322
        .5443454433222
        5443t4nn3t3222
        5443k4333k3322
        5443kkkkkh3322
        4433kkkkkh3222
        5443kkkkkh3322
        4443kkkkkh3222
        4.43kkkkkh32.2
        ..4.kkkkkh.2..'''),
    # waxed sailcloth, its peak fallen back, bound with rope
    'oilskin_hood': small(K('woad', s=C('plaster', 3), c=C('tile', 3), C=C('tile', 4), **BRASS), '''
        32............
        .332..433.....
        ..33333332....
        ...43333222...
        ...4333yG221..
        ...4334Ggg21..
        ..43334kk3221.
        ..4334kkkks21.
        ..433skkkk321.
        ..3334kkkks21.
        .3333skkkk221.
        .333224kk2C.c.
        333222222cccc1
        .3222211110c0.'''),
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
    # cut from the night: nothing holds its tip up, and a star has gone with it
    'starweave_hat': small(K('midnight', **BRASS), '''
        ....54433.....
        ..5444333322..
        .544.4433332..
        .43..5443332..
        .y...5444332..
        .....5444332..
        .....54443332.
        ....544y43332.
        ....GyyGGGgnn.
        ..54444333332.
        55444433333322
        44433333333222
        .111111111111.'''),
    # a hoop with the sun on its brow, a wing at each temple
    'dawnwatch_circlet': small(K('plaster', S=C('amber', 5), s=C('amber', 4), t=C('amber', 3), **BRASS), '''
        55..........44
        5554......4443
        .55554..44443.
        553554..443442
        ..55354343443.
        .555434343432.
        ...43nnnn332..
        ..yGnnssnngn..
        ..GGGGSSGGgg..
        ...nggstggn...''', 3),
    # his own scales, laid the way he wore them; the horns lie back out of the wind
    'dragonscale_helm': small(K('pine', A=C('ivory', 4), B=C('ivory', 3), D=C('ivory', 2), E=C('ivory', 1), H=C('hair', 4), h=C('hair', 3), j=C('hair', 1)), '''
        A............D
        AA..554443..BD
        .AB.544314.BD.
        .ABB414431BBD.
        ..ABB4314BBD..
        ...AB1443BD...
        ..HHHHhhhhhj..
        ..1443144314..
        ..544kkkk432..
        ..314kkkk341..
        ...43kkkk43...
        ...14....31...
        ....4....2....'''),
    # the crown's: bright steel, and a plume that arrives a moment after it does
    'crownsguard_helm': small(K('silver', H=C('red', 4), h=C('red', 3), j=C('red', 2), J=C('red', 1), **BRASS), '''
        ..HHHHhh......
        .HHhhhhhjj....
        HHhhhjjjhjj...
        HhhjJ.4hhj3...
        Hhj.54444333..
        Hhj.5544y3332.
        hj.55444y33322
        jJ.55444y33322
        ...yyGGGGGggnn
        ...1111111111.
        ...543....321.
        ...543....321.
        ....543..321..
        .....43..32...'''),
    # Rolf's: knitted, long, and it falls where it likes
    # the village's: a hoop off the inn's old pot; Sela's spoon, Vex's glass, a seal, Bram's button, Wren's bell
    'village_crown': small(K('gilt', s=C('iron', 5), S=C('iron', 3), v=C('leaf', 5), V=C('leaf', 3), R=C('red', 3), r=C('red', 2), x=C('red', 1), b=C('blue', 3), B=C('blue', 1), c=C('copper', 4), C=C('copper', 2)), '''
        ......55......
        .sS...54...cC.
        .Ss..5443..CC.
        .54..5443..32.
        .544v4RR3b332.
        .544V4Rr3B332.
        .5443rx333332.
        .544443333332.
        .111111111111.
        .554444333322.
        .544433333221.
        ..1111111111..''', 1),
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


# The pair in small: one hand and its cuff, 11 wide, typed whole; of the one behind only its far edge shows, a pixel up, a tone
# darker, the plum line between the two. `palm`: the key of the one behind, if it is turned the other way.
EDGE = '''
    ...
    ...
    33.
    333
    332
    332
    332
    322
    22.'''


def before(c, front):
    c.c[grow(front.a) & ~front.a & c.a] = INK
    c.put(front, 0, 0)


def gloves(key, text, palm=None, laid=None, cuff=4):
    r, e = rows(text), rows(EDGE)

    def draw(c):
        back, front = Cel(c.w, c.h), Cel(c.w, c.h)
        front.map(1, 15 - len(r), r, key)
        if laid:  # the whole of it, laid under the first
            back.map(1 + laid[0], 15 - len(r) + laid[1], r, key)
        else:
            hand = e[:len(r) - cuff]
            back.map(12, 14 - len(r), hand, palm or key)
            back.map(12, 14 - len(r) + len(hand), [one[8:] for one in r[-cuff:]], key)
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
        ...4333322.''', laid=(3, -1)),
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
        ..4433xxo22
        ..433333222'''),
    # the fingers bare; the stitching spells something
    'runed_grips': gloves(K('lilac', -2, y=C('gilt', 4), Y=C('gilt', 3), b=C('boot', 1), B=C('boot', 3), h=C('lilac', 3), H=C('lilac', 2)), '''
        .......hh..
        ....hh.44.H
        h...44.43.3
        44..4414313
        443.4443333
        .444433y332
        ..4443y3y32
        ...4433y322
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
        ..433322.''', laid=(5, -3)),
    # knuckles like anvils, a cuff like a bell
    'blackiron_gauntlets': gloves(K('blackiron', c=C('rust', 3), C=C('rust', 4), d=C('rust', 2)), '''
        .......43..
        ....43.43.3
        ....43.43.2
        4...4314312
        44..1111111
        443.4444433
        .4443433432
        ..443333332
        ...1111111.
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
        ..tTTTTTuuu''', palm=K('boulder')),
    # leather in the hand, white enamel on its back, half a sun on that
    'dawnwatch_gauntlets': gloves(K('plaster', U=C('umber', 4), u=C('umber', 3), v=C('umber', 2), H=C('amber', 4), h=C('amber', 3), **BRASS), '''
        .......Uu..
        ....Uu.Uu.v
        ....Uu.Uu.v
        U...Uu1Uv1v
        UU..5544443
        Uuu.54yy433
        .Uuu4yyyG32
        ..uuGGGGggn
        ...4444333.
        ....yGGgn..
        ...5544433.
        ..555444333
        ..HHHhhhhhh''', palm=K('umber')),
    # scaled to the knuckles, and a claw to each finger
    'dragonscale_gauntlets': gloves(K('pine', A=C('ivory', 4), B=C('ivory', 3), H=C('hair', 4), h=C('hair', 3), j=C('hair', 1)), '''
        .......AB..
        ....AB.54.B
        ....54.43.3
        A...4414312
        54..4443443
        443.1441442
        .4414314431
        ..443144321
        ...HHhhhhj.
        ....144314.
        ...44314432
        ..441443143
        ..143144314'''),
    # bright to the fingertips, gold at the wrist
    'crownsguard_gauntlets': gloves(K('silver', H=C('red', 3), h=C('red', 2), **BRASS), '''
        .......54..
        ....55.54.4
        ....54.43.3
        4...5414313
        44..5554443
        443.1111111
        .4445544433
        ..441111111
        ...4544433.
        ....yGGgn..
        ...5544433.
        ..555444333
        ..HHHhhhhhh'''),
    # yeti fur at the wrist, the hand open to shape a spell
    'frost_mitts': gloves(K('ice', F=C('frostfur', 5), G=C('frostfur', 4), H=C('frostfur', 3), J=C('frostfur', 2)), '''
        .....FFG...
        ....FFFGGH.
        F...FFFGGHJ
        FG..4F3G3H2
        44..4433332
        443.4433332
        .4444333322
        ..444333322
        ...2222211.
        ..FFFFGGGHH
        .FFFGFFGGHJ
        FFFFFFGGGHJ
        .F.FF.GG.H.''', laid=(3, -1)),
    # the night to the elbow, and a star to point with
    'starweave_gloves': gloves(K('midnight', **BRASS), '''
        .......54..
        ....55.54.4
        ....54.43.3
        4...5414313
        44..5444333
        443.44y4333
        .4444yGy332
        ..4444y3332
        ...4443332.
        ....yGGgn..
        ...5443332.
        ..544433322
        ..yyGGGggnn'''),
}.items():
    SMALL[name] = make


# ------------------------------------------------------------------ large: 26 x 26
def hollow(c, y, *ends):
    """The empty inside of a helm: dark, and low down the back wall of it, faintly."""
    m = spans(c, y, *ends)
    c.fill(m, 'jet', 0)
    low = m & (np.mgrid[0:c.h, 0:c.w][0] >= y + len(ends) - 2)
    c.fill(low, 'jet', 1)


def horned(c, bone):
    """Two horns from the temples, out and up."""
    c.map(1, 2, rows('''
        ..a.....
        .aa.....
        aab.....
        aab.....
        aabc....
        aabc....
        aabbc...
        .aabbc..
        .aaabbcc
        ..aabcbb
        ...abbcb
        ....cccc'''), bone)
    c.map(19, 2, rows('''
        .....b..
        .....bc.
        .....abd
        .....abd
        ....aabd
        ....abbd
        ...aabcd
        ..aabbd.
        abbbbcd.
        bbcbbd..
        bcbdd...
        dddd....'''), bone)


def horsehair(c, ramp):
    """A crest that falls to the left, as the portrait's falls back."""
    c.map(1, 1, rows('''
        .......hhHHHHhhh...
        .....hHHHHhhhhhhjj.
        ...hHHHhhhhhhjjjjjJ
        ..hHHhhhhhjjjjjjJJJ
        ..hHhhhhjjjjJJJJJ..
        .hHHhhhjjjJJ.......
        .hHhhhjjjJ.........
        hHHhhjjjJ..........
        hHhhhjjJ...........
        hHhhjjjJ...........
        hHhhjjJ............
        hhhjjjJ............
        hhjhjjJ............
        hhj.hjJ............
        hj..hjJ............
        hj...jJ............
        j....J.............'''), dict(h=C(ramp, 4), H=C(ramp, 5), j=C(ramp, 3), J=C(ramp, 2)))


def leather_cap(c):
    """The rain has been at it, and so have the smaller teeth: a bite out of the brim."""
    brim = spans(c, 17, (1, 4, 23, 26), (1, 26), (1, 26), (1, 26), (2, 25), (4, 23), (7, 20))
    ball(c, brim, 'umber', (7, 15), (17, 8), (.55, 1.05), 3)
    edges(c, brim)
    crown = spans(c, 5, (10, 13, 17, 20), (9, 21), (8, 22), (8, 22), (8, 22), (7, 22), (7, 23), (7, 23), (7, 23), (7, 23), (7, 23))
    ball(c, crown, 'umber', (10, 6), (13, 13), (.5, .95), 3)
    edges(c, crown)
    c.map(12, 6, rows('''
        .1111..
        ..2211.
        ...221.
        ....11.
        ....2..'''), K('umber'))
    c.map(7, 15, rows('''
        GGggggggggggggnnn
        BBBbbbbbbbbbbbbbb
        BBBbbbbbbbbbbbbbb
        .BBBbbbbbbbbbbbb.
        ...bbbbbbbbbbb...'''), K('umber', b=C('cocoa', 0), B=C('cocoa', 1), **BRASS))
    c.map(16, 14, rows('''
        .yGG.
        yGnGg
        GnbnG
        GGnGg
        .ggg.'''), dict(BRASS, b=C('cocoa', 0)))
    c.map(1, 2, rows('''
        .WWWw......
        WWWWwww....
        qWWWqWww...
        .qwwWqWww..
        ..qwwWqWww.
        ..vqwwWqWw.
        ....qwwWqww
        ....vqwwWqw
        ......qwwWq
        .......qwWq
        .......vqwq
        ........qwq
        .........qw
        .........vq'''), QUILL)
    c.map(17, 20, rows('''
        .443.
        4...3
        4...2'''), K('umber'))
    c.c[21:24, 18:21] = -1


def iron_helm(c):
    """Hilda's pattern. Plain; dented once."""
    horsehair(c, 'rust')
    dome = spans(c, 4, (13, 18), (11, 20), (10, 21), (9, 22), (8, 23), (8, 23), (7, 24), (7, 24), (7, 24), (7, 24), (7, 24))
    ball(c, dome, 'iron', (11, 6), (13, 13), (.45, .85, 1.2), 4)
    edges(c, dome)
    c.rect(15, 4, 15, 14, C('iron', 5)); c.rect(16, 4, 16, 14, C('iron', 2))
    c.map(18, 8, rows('''
        .11..
        1222.
        12234
        .2344
        ..44.'''), K('iron'))
    c.map(5, 15, rows('''
        5555555555444443333332
        4454444544443433334322
        .11111111111111111111.'''), K('iron'))
    hollow(c, 18, (11, 20), (11, 20), (11, 20), (11, 20), (12, 19), (12, 19), (13, 18))
    c.map(7, 18, rows('''
        5443..........3321
        5443..........3321
        54432........23321
        54432........23321
        .54432......23321.
        .54432......23321.
        ..54432....23321..
        ....4322..2321....'''), K('iron'))
    c.map(9, 20, ['g'], BRASS); c.map(22, 20, ['g'], BRASS)


def wyrm_visor(c):
    """A dragon's own brow: scales, horns, and the soot it came with."""
    horned(c, dict(a=C('ivory', 4), b=C('ivory', 3), c=C('ivory', 2), d=C('ivory', 1)))
    dome = spans(c, 3, (12, 15), (10, 17), (9, 18), (8, 19), (7, 20), (7, 20), (6, 21), (6, 21), (6, 21), (6, 21))
    ball(c, dome, 'pine', (10, 6), (12, 12), (.45, .85, 1.2), 4)
    edges(c, dome)
    for y, row in ((5, (10, 17)), (7, (8, 16)), (9, (10, 17)), (11, (8, 16, 19))):  # its scales, a lower edge here and there
        for x in row:
            c.shade(spans(c, y, (x, x + 1), (x - 1, x - 1, x + 2, x + 2)[:4 if 6 < x - 1 and x + 2 < 21 else 2]), -1)
    hollow(c, 15, (8, 19), (8, 19), (8, 19), (8, 19), (8, 19), (8, 19), (8, 19), (9, 18), (9, 18))
    side = spans(c, 16, (5, 9, 18, 22), (5, 9, 18, 22), (5, 9, 18, 22), (5, 9, 18, 22), (6, 9, 18, 21), (6, 9, 18, 21), (6, 9, 18, 21), (7, 9, 18, 20), (8, 9, 18, 19))
    ball(c, side, 'pine', (5, 14), (16, 16), (.5, .9), 4)
    edges(c, side)
    c.map(4, 13, rows('''
        .555555544443333332.
        54444444444433333322
        .111111111111111111.'''), K('pine'))
    visor = spans(c, 16, (8, 19), (8, 19), (8, 19), (8, 19), (8, 19), (9, 18), (10, 17), (11, 16), (12, 15), (13, 14))
    ball(c, visor, 'pine', (8, 15), (13, 10), (.5, .95), 4)
    edges(c, visor)
    c.fill(spans(c, 17, (8, 19), (8, 19)), 'jet', 0)  # one slit to see by, never two eyes
    c.map(12, 2, rows('''
        .54.
        .54.
        5543
        5543
        5g43
        5543
        5543
        5543
        5543
        5543
        5g43
        5543
        5443
        .43.'''), K('pine', **BRASS))
    for x, y in ((17, 13), (18, 14), (17, 14), (19, 13), (18, 13)):  # it once breathed fire at its wearer
        c.dot(x, y, C('soot', 1 if y > 13 else 2))


def greymaw_hood(c):
    """He could be asleep. Under his muzzle the hood hangs open."""
    ears = spans(c, 1, (3, 3, 24, 24), (3, 4, 23, 24), (2, 5, 22, 25), (2, 6, 21, 25), (2, 7, 20, 25), (3, 8, 19, 24), (4, 9, 18, 23))
    ball(c, ears, 'pelt', (1, 1), (26, 26), (.35, .7), 4)
    edges(c, ears)
    c.fill(spans(c, 4, (4, 4, 23, 23), (4, 5, 22, 23), (5, 6, 21, 22)), 'chest', 1)
    fur = spans(c, 4, (11, 16), (9, 18), (7, 20), (6, 21), (5, 22), (5, 22), (4, 23), (4, 23), (3, 24), (4, 24), (3, 24), (3, 24), (2, 25), (3, 25), (2, 25), (1, 26), (2, 25), (2, 25),
                (1, 26), (1, 5, 7, 9, 18, 20, 22, 26), (2, 4, 7, 8, 19, 20, 23, 25), (3, 3, 24, 24))
    ball(c, fur, 'pelt', (8, 8), (17, 20), (.45, .9), 4)
    edges(c, fur)
    hood = spans(c, 13, (11, 16), (10, 17), (9, 18), *[(9, 18)] * 9)
    c.fill(hood, 'jet', 0)
    c.fill(hood & ~move(hood, -2, 0), 'boot', 1)
    c.fill(hood & ~move(hood, -1, 0), 'boot', 0)
    c.map(6, 5, rows('''
        .....5443.....
        2....5443....1
        .22..5443..11.
        ..11.5443.10..
        ...1.5443.1...
        .....5443.....
        .....5443.....
        ....354432....
        ...w4nnnn3w...
        ...w4nnnn3w...
        .....4nn3.....
        .....4333.....'''), K('pelt', w=C('ivory', 4), n=C('jet', 1)))
    for x, y, way in ((6, 13, -1), (4, 18, -1), (7, 20, -1), (22, 13, 1), (21, 18, 1), (24, 19, 1)):  # its fur, in tufts
        c.map(x - (way < 0), y, ['.1', '11', '1.'] if way < 0 else ['1.', '11', '.1'], {'1': C('pelt', 5 if x < 5 else 4 if way < 0 else 1)})


def oilskin_hood(c):
    """Salt in its folds, rain on its shoulder, and one crab that has not run off."""
    m = spans(c, 1, (2, 3), (1, 5), (2, 7, 12, 17), (3, 19), (5, 20), (7, 21), (8, 22), (7, 22), (7, 23), (6, 23), (6, 23), (6, 23), (5, 23), (5, 23), (5, 23), (5, 23), (5, 23), (4, 23), (4, 24), (3, 24), (3, 25), (2, 25), (1, 26), (1, 26), (3, 24))
    ball(c, m, 'woad', (9, 5), (16, 20), (.4, .85), 3)
    edges(c, m)
    hole = spans(c, 9, (15, 15), (14, 16), (13, 17), (12, 18), (12, 19), (11, 19), (11, 19), (11, 19), (11, 19), (11, 19), (12, 19), (12, 18), (13, 17), (14, 16))
    roll = grow(grow(hole)) & ~hole
    ball(c, roll, 'woad', (9, 9), (14, 14), (.5, 1), 3)
    c.c[grow(grow(grow(hole))) & ~grow(grow(hole)) & c.a] = C('woad', 0)
    c.fill(hole, 'jet', 0)
    c.fill(hole & (np.mgrid[0:28, 0:28][0] > 19), 'jet', 1)
    for x, y in ((11, 11), (10, 12), (10, 15), (10, 16), (10, 19), (11, 20), (14, 23), (15, 23), (18, 21), (19, 20), (20, 17), (20, 16), (20, 13), (19, 12)):
        c.dot(x, y, C('plaster', 3))
    for way in ([(4, 3), (8, 7), (8, 10)], [(8, 12), (7, 17), (5, 22)], [(22, 14), (23, 20)]):
        for one, two in zip(way, way[1:]):
            c.line(*one, *two, C('woad', 1 if one[0] < 20 else 0))
    c.line(10, 5, 16, 4, C('woad', 4))
    c.map(13, 5, rows('''
        .yG.
        yGGg
        GGgn
        .gn.'''), BRASS)
    crab = Cel(c.w, c.h)
    crab.map(19, 21, rows('''
        CC...Cc
        C.....c
        .cCCcc.
        dcccccd
        .d.d.d.'''), dict(c=C('tile', 3), C=C('tile', 4), d=C('tile', 2)))
    before(c, crab)
    for x, y in ((6, 13), (20, 7)):
        c.dot(x, y, C('ice', 5)); c.dot(x, y + 1, C('ice', 4))


def blackiron_helm(c):
    """Hammered, not cast; the fire is still in the tips."""
    horned(c, {'a': C('rust', 3), 'b': C('rust', 2), 'c': C('rust', 1), 'd': C('rust', 1)})
    tip = np.mgrid[0:28, 0:28][0]
    for low, ramp, tone in ((7, 'flame', 0), (5, 'flame', 1), (3, 'flame', 3)):
        c.fill(c.a & (tip <= low), ramp, tone)
    dome = spans(c, 3, (12, 15), (10, 17), (9, 18), (8, 19), (7, 20), (7, 20), (6, 21), (6, 21), (6, 21), (6, 21), (6, 21))
    ball(c, dome, 'blackiron', (10, 6), (12, 12), (.45, .95), 3)
    edges(c, dome)
    face = spans(c, 16, (5, 22), (5, 22), (5, 22), (5, 22), (5, 22), (6, 21), (6, 21), (7, 20), (8, 19), (10, 17), (12, 15))
    ball(c, face, 'blackiron', (8, 14), (14, 14), (.5, 1), 3)
    edges(c, face)
    for x, y in ((9, 7), (17, 8), (8, 22), (18, 22)):  # where the hammer fell
        c.map(x, y, rows('''
            .11
            1..'''), {'1': C('blackiron', 1 if x > 12 else 2)})
    c.map(13, 2, ['43'] * 11, K('blackiron')); c.map(13, 21, ['43'] * 6, K('blackiron'))
    c.map(6, 17, rows('''
        4444444433333333
        kkkkkkkkkkkkkkkk
        kkkkkkkkkkkkkkkk
        1111111111111111'''), K('blackiron'))
    c.map(4, 13, rows('''
        .FfffccccccccccccceE
        FfCfffCfccCCcccCecCe
        .eeeeeeeeeeeeeeEEEE.'''), dict(F=C('rust', 5), f=C('rust', 4), c=C('rust', 3), e=C('rust', 2), E=C('rust', 1), C=C('rust', 1)))


def warden_helm(c):
    """Greyhold's old pattern, the sea's green in its hair."""
    horsehair(c, 'tide')
    dome = spans(c, 4, (13, 18), (11, 20), (10, 21), (9, 22), (8, 23), (8, 23), (7, 24), (7, 24), (7, 24), (7, 24), (7, 24))
    ball(c, dome, 'slate', (11, 6), (13, 13), (.45, .85, 1.2), 4)
    edges(c, dome)
    face = spans(c, 17, (7, 24), (7, 24), (7, 24), (7, 24), (7, 24), (8, 23), (8, 23), (9, 22), (10, 21), (12, 19))
    ball(c, face, 'slate', (10, 16), (14, 14), (.45, .9), 4)
    edges(c, face)
    slot = spans(c, 18, (9, 22), (9, 22), (10, 21), (14, 17), (14, 17), (14, 17), (14, 17), (14, 17), (14, 17))
    c.c[grow(slot) & ~slot & face & (np.mgrid[0:28, 0:28][0] > 19)] = C('slate', 1)
    c.fill(slot, 'jet', 0)
    c.map(5, 15, rows('''
        5555555555444443333332
        4454444444443333334322
        .11111111111111111111.'''), K('slate'))
    c.map(14, 13, rows('''
        .cC.
        cCtT
        cttT
        tTTu
        .Tu.'''), dict(c=C('mist', 5), C=C('mist', 4), t=C('tide', 4), T=C('tide', 3), u=C('tide', 2)))
    for x, y in ((10, 22), (12, 24), (21, 22), (19, 24)):
        c.dot(x, y, C('slate', 5 if x < 15 else 4)); c.dot(x + 1, y, C('slate', 2))


def brakemans_cap(c):
    """A railwayman's cap; the brake is on."""
    crown = spans(c, 3, (10, 17), (7, 20), (4, 23), (2, 25), (1, 26), (1, 26), (1, 26), (2, 25), (3, 24), (4, 23), (5, 22))
    ball(c, crown, 'ember', (8, 3), (19, 13), (.4, .8), 4)
    edges(c, crown)
    for x0, y0, x1, y1, t in ((5, 13, 3, 9, 2), (8, 13, 7, 10, 2), (20, 13, 22, 9, 1), (10, 4, 6, 6, 5)):
        c.line(x0, y0, x1, y1, C('ember', t))
    c.map(5, 14, rows('''
        BBBBBbbbbbbbbbbbbb
        yGGGGGGGGGgggggggn
        gngngngngngngngnnn
        bbbbbbbbbbbbbbbbbb'''), K('ember', b=C('blackiron', 1), B=C('blackiron', 2), **BRASS))
    visor = spans(c, 18, (4, 23), (3, 24), (2, 25), (2, 25), (3, 24), (6, 21))
    ball(c, visor, 'blackiron', (6, 17), (16, 7), (.5, .95), 3)
    edges(c, visor)
    c.line(5, 19, 13, 19, C('blackiron', 4))
    c.map(9, 5, rows('''
        ..yyGGG...
        .yGxGxGg..
        yGxxGxxGg.
        yxxyGgxxg.
        GGGGnGGgg.
        GxxgGgxxgv
        GgxxGxxggV
        .GgxGxggVv
        ..ggggnVv.'''), dict(BRASS, x=C('ember', 1), v=C('blackiron', 3), V=C('blackiron', 1)))


def frost_hood(c):
    """The cold bent its tip, and hung an icicle there."""
    m = spans(c, 1, (10, 15), (8, 18), (6, 20), (4, 21), (3, 22), (2, 6, 9, 22), (2, 5, 9, 23), (2, 4, 8, 23), (8, 23), (7, 24), (7, 24), (7, 24), (6, 24), (6, 25), (6, 25), (6, 25), (6, 25), (6, 25), (5, 25), (5, 25), (5, 25), (4, 26), (4, 26),
              (4, 5, 7, 11, 19, 23, 25, 26), (8, 9, 20, 21))
    ball(c, m, 'frostfur', (9, 5), (17, 20), (.55, 1), 5)
    edges(c, m)
    hole = spans(c, 11, (14, 17), (13, 18), (12, 19), (11, 19), (11, 20), (10, 20), (10, 20), (10, 20), (10, 20), (10, 20), (11, 20), (11, 20), (11, 19), (12, 19))
    trim = grow(hole) & ~hole
    c.fill(trim & c.a, 'frostfur', 5)
    c.fill(grow(trim) & ~trim & ~hole & c.a & (np.mgrid[0:28, 0:28][1] > 15), 'frostfur', 3)
    c.fill(hole, 'jet', 0)
    lining = hole & ~move(hole, -3, -1)
    c.fill(lining, 'blue', 2)
    c.fill(lining & ~move(hole, -1, 0), 'blue', 1)
    c.fill(lining & move(hole, -2, -1) & ~move(hole, -1, 0), 'blue', 1)
    c.map(12, 11, rows('''
        5.5.4.4
        .5...4.'''), K('frostfur'))  # the fur hangs over the edge
    for x, y, t in ((9, 8, 4), (7, 15, 4), (8, 20, 4), (14, 7, 4), (19, 8, 3), (22, 12, 2), (23, 17, 2), (20, 4, 3), (12, 4, 4)):
        c.map(x, y, ['1.', '11', '.1'], {'1': C('frostfur', t)})
    c.map(2, 9, rows('''
        Ii.
        Ii.
        Ii.
        i..
        i..'''), dict(i=C('ice', 3), I=C('ice', 5)))


def dawnwatch_circlet(c):
    """The sun on its brow, a wing at each temple, and nobody has left the ground yet."""
    c.fill(spans(c, 14, (8, 19), (6, 21), (6, 21)), 'gilt', 1)  # the hoop comes round towards us
    c.fill(spans(c, 14, (8, 19)), 'gilt', 2)
    left = spans(c, 3, (1, 2), (1, 4), (1, 6), (3, 7), (2, 8), (2, 9), (4, 9), (3, 10), (3, 10), (5, 10), (5, 9), (6, 9), (6, 8))
    for wing, tone, way in ((left, 5, 1), (left[:, ::-1], 4, -1)):
        c.fill(wing, 'plaster', tone)
        low = wing & ~(move(wing, -way, 0) & move(wing, 0, -1)) if way > 0 else wing & ~(move(wing, -1, 0) & move(wing, 0, -1))
        c.shade(low, -1)
        for (x0, y0), (x1, y1) in (((3, 6), (6, 9)), ((4, 9), (7, 13))):  # its feathers
            c.line(*((x0, y0, x1, y1) if way > 0 else (27 - x0, y0, 27 - x1, y1)), C('plaster', tone - 2))
    c.map(5, 16, rows('''
        yGG............ggn
        GGGGGG......ggggnn
        nGGGGGGGGgggggggnm
        .mnnGGGGGgggggnnm.
        ....mmnnnnnnnmm...'''), dict(BRASS, m=C('gilt', 0)))
    c.map(10, 13, rows('''
        ...nn...
        n.nSSn.n
        .nSSssn.
        nSSssstn
        nSsssttn
        .nssttn.
        n.nttn.n
        ...nn...'''), dict(S=C('amber', 5), s=C('amber', 4), t=C('amber', 3), n=C('gilt', 1)))


def dragonscale_helm(c):
    """His own scales, laid the way he wore them; two horns swept back out of the wind."""
    dome = spans(c, 4, (12, 15), (10, 17), (9, 18), (8, 19), (8, 19), (7, 20), (7, 20), (7, 20), (7, 20), (7, 20))
    ball(c, dome, 'pine', (10, 7), (12, 12), (.45, .85, 1.2), 4)
    scaly(c, dome, 5, 4)
    edges(c, dome)
    hollow(c, 16, (10, 17), (10, 17), (10, 17), (10, 17), (10, 17), (10, 17), (10, 17), (10, 17))
    side = spans(c, 16, *[(6, 10, 17, 21)] * 5, (7, 10, 17, 20), (7, 10, 17, 20), (8, 10, 17, 19), (9, 10, 17, 18))
    ball(c, side, 'pine', (5, 14), (16, 16), (.5, .9), 4)
    scaly(c, side, 5, 4)
    edges(c, side)
    c.map(5, 14, rows('''
        .HHHHHHHHhhhhhhhj.
        HHHHHHHhhhhhhhhhjj'''), dict(H=C('hair', 4), h=C('hair', 3), j=C('hair', 1)))
    for horn, tone in ((spans(c, 1, (1, 1), (1, 2), (1, 3), (2, 4), (2, 5), (3, 6), (3, 7), (4, 8), (5, 9), (6, 9), (7, 9)), 3),
                       (spans(c, 1, (26, 26), (25, 26), (24, 26), (23, 25), (22, 25), (21, 24), (20, 24), (19, 23), (18, 22), (18, 21), (18, 20)), 2)):
        c.fill(horn, 'ivory', tone)
        edges(c, horn)
    for a, b in (((4, 6), (5, 5)), ((5, 8), (7, 7)), ((6, 10), (8, 8)), ((22, 5), (24, 6)), ((20, 7), (22, 8)), ((19, 9), (21, 10))):  # their rings
        c.line(*a, *b, C('ivory', 1))


def crownsguard_helm(c):
    """Polished by somebody who takes it seriously; the plume does not."""
    plume = spans(c, 1, (9, 16), (6, 18), (4, 19), (3, 20), (2, 20), (1, 20), (1, 10, 13, 20), (1, 9, 14, 19), (1, 8, 15, 18), (1, 7), (1, 7), (1, 6), (1, 6), (1, 6), (2, 6), (2, 5), (3, 5))
    ball(c, plume, 'red', (7, 3), (15, 15), (.45, .9), 4)
    edges(c, plume)
    for a, b in (((8, 3), (3, 8)), ((12, 3), (5, 10)), ((16, 4), (9, 7)), ((5, 11), (3, 16))):  # its barbs
        c.line(*a, *b, C('red', 2))
    dome = spans(c, 8, (13, 18), (11, 20), (10, 21), (9, 22), (8, 23), (8, 23), (7, 24))
    ball(c, dome, 'silver', (11, 9), (13, 11), (.4, .8, 1.15), 5)
    c.rect(15, 8, 16, 14, C('gilt', 3)); c.rect(16, 8, 16, 14, C('gilt', 2))
    c.map(5, 15, rows('''
        yyyyyyyGGGGGGGGGgggggn
        GGGGGGGGggggggggggnnnn
        .11111111111111111111.'''), dict(K('silver'), **BRASS))
    hollow(c, 18, (11, 20), (11, 20), (11, 20), (11, 20), (12, 19), (12, 19), (13, 18))
    c.map(7, 18, rows('''
        5554..........4432
        5554..........4432
        55544........44432
        55544........44332
        .55544......44332.
        .55444......44332.
        ..55444....44332..
        ....4432..3321....'''), K('silver'))
    c.map(9, 20, ['y'], BRASS); c.map(22, 20, ['g'], BRASS)


def starweave_hat(c):
    """Soft all the way up: it bent under a star."""
    tip = spans(c, 1, (9, 16), (7, 18), (5, 19), (4, 20), (3, 10, 12, 21), (3, 8, 12, 21), (2, 6, 12, 21), (2, 6, 11, 22), (2, 5, 11, 22), (3, 5, 11, 22), (10, 22), (10, 23), (10, 23), (9, 23), (9, 23), (9, 24), (8, 24), (8, 24))
    ball(c, tip, 'midnight', (9, 4), (17, 22), (.35, .72), 4)
    edges(c, tip)
    for a, b in (((13, 6), (16, 11)), ((12, 12), (12, 16)), ((19, 8), (20, 15))):  # its folds
        c.line(*a, *b, C('midnight', 2 if a[0] < 18 else 1))
    band = spans(c, 16, (8, 24), (8, 24))
    c.fill(band, 'gilt', 3)
    c.map(8, 16, ['yyyyyGGGGGGGGGgnn', 'GGGGGGgggggggnnnn'], BRASS)
    brim = spans(c, 18, (5, 25), (2, 26), (1, 26), (1, 26), (2, 25))
    ball(c, brim, 'midnight', (6, 18), (22, 7), (.35, .8), 4)
    edges(c, brim)
    c.fill(spans(c, 22, (3, 24), (7, 20)), 'midnight', 0)
    c.map(1, 10, ['..y..', '.yGy.', '..y..'], BRASS)
    c.map(14, 11, ['..y..', '..G..', 'yGyGy', '..G..', '..y..'], BRASS)
    for x, y in ((17, 5), (11, 3), (20, 9)):
        c.dot(x, y, C('gilt', 4 if y != 9 else 3))


def rolfs_nightcap(c):
    """Knitted; darned where the first blow fell."""
    tail = spans(c, 3, (7, 14), (5, 13), (4, 12), (3, 11), (2, 10), (2, 9), (1, 8), (1, 8), (1, 7), (1, 7), (1, 7), (1, 6), (2, 6), (2, 6), (3, 6))
    ball(c, tail, 'shroud', (3, 3), (12, 16), (.5, .95), 4)
    edges(c, tail)
    cap = spans(c, 2, (13, 18), (11, 20), (10, 22), (9, 23), (9, 24), (8, 24), (8, 25), (8, 25), (8, 25), (8, 25), (8, 25), (8, 25), (8, 25), (8, 25))
    ball(c, cap, 'shroud', (12, 4), (14, 14), (.5, .95), 4)
    edges(c, cap)
    c.c[cap & move(~cap, 1, 0) & (np.mgrid[0:28, 0:28][0] > 5)] = C('shroud', 1)
    for y in (4, 12):
        for x in range(9, 25):
            yy = y + (1 if x < 12 or x > 21 else 0)
            if cap[yy, x]:
                c.dot(x, yy, C('lilac', 2 if x < 18 else 1)); c.dot(x, yy + 1, C('shroud', 2 if x % 3 else 1))
    c.map(15, 6, rows('''
        .w..w..
        wpppPPw
        .ppPPP.
        wpPPPPw
        ..w..w.'''), dict(p=C('petal', 1), P=C('petal', 0), w=C('lilac', 3)))
    cuff = spans(c, 15, (7, 26), (7, 26), (7, 26), (7, 26), (7, 26), (8, 25))
    ball(c, cuff, 'lilac', (9, 14), (18, 12), (.6, 1.1), 4)
    for x in range(8, 26, 3):
        c.line(x, 16, x, 19, C('lilac', 2 if x < 20 else 1))
    edges(c, cuff, 0, 1)
    ball_ = spans(c, 17, (3, 5), (2, 6), (1, 7), (1, 7), (1, 7), (2, 6), (3, 5))
    ball(c, ball_, 'lilac', (3, 18), (5, 5), (.5, .95), 4)


def village_crown(c):
    """Made in an afternoon, by everybody."""
    y, x = np.mgrid[0:28, 0:28]
    sag = np.round(2.2 * (1 - ((x - 13.5) / 11.5) ** 2)).astype(int)  # the hoop comes round towards us
    far = (x > 3) & (x < 24) & (y >= 13) & (y < 18)
    c.fill(far, 'gilt', 1)
    c.fill(far & (y == 13), 'gilt', 2)
    tips = ((4, 8), (9, 7), (13.5, 5), (18, 7), (23, 8))
    up = np.zeros((28, 28), bool)
    for cx, top in tips:
        up |= (y >= top) & (y < 18) & (np.abs(x - cx) <= (y - top) * .27 + .5)
    front = (up | ((y >= 16) & (x > 1) & (x < 26))) & (y < 22 + sag) & (x > 1) & (x < 26)
    ball(c, front, 'gilt', (8, 12), (15, 12), (.5, 1.1), 4)
    edges(c, front)
    c.fill(up & move(~up, -1, 0) & (y > 9) & (y < 17), 'gilt', 2)  # each point's far side
    for dy, t in ((17, 1), (18, 5), (21, 2)):  # the hoop's own rim, rolled
        line = front & (y == dy + sag)
        c.fill(line, 'gilt', t)
        c.fill(line & (x > 17), 'gilt', max(1, t - 1))
    c.map(2, 3, rows('''
        .SS..
        SsSI.
        SssI.
        SssI.
        .SI..'''), dict(s=C('iron', 5), S=C('iron', 4), I=C('iron', 2)))
    c.map(8, 2, rows('''
        .v.
        vVu
        vVu
        VuU
        .u.'''), dict(v=C('leaf', 5), V=C('leaf', 4), u=C('leaf', 3), U=C('leaf', 2)))
    c.map(12, 2, rows('''
        .55.
        5544
        .43.'''), K('gilt'))
    c.map(17, 3, rows('''
        .bB.
        bBBd
        BkBk
        .dd.'''), dict(b=C('blue', 4), B=C('blue', 3), d=C('blue', 2), k=C('blue', 0)))
    c.map(22, 4, rows('''
        .cC.
        cCCd
        CCkd
        .dd.'''), dict(c=C('copper', 5), C=C('copper', 4), d=C('copper', 3), k=C('copper', 1)))
    c.map(10, 11, rows('''
        ..RRRr..
        .RooRrr.
        RorrrRrx
        RrRRRrrx
        RrRRRxrx
        rRrrxrxx
        .rrrrxx.
        ..xxxx..'''), dict(o=C('red', 4), R=C('red', 3), r=C('red', 2), x=C('red', 1)))


def lost_hat(c):
    """Whose? The tag on its band is blank."""
    brim = spans(c, 14, (3, 24), (1, 26), (1, 26), (1, 26), (2, 25), (4, 23), (8, 19))
    ball(c, brim, 'straw', (7, 13), (19, 7), (.6, 1.05), 4)
    edges(c, brim, 0, 1)
    crown = spans(c, 4, (11, 16), (9, 18), (8, 19), (7, 20), (7, 20), (7, 20), (6, 21), (6, 21), (6, 21), (6, 21), (6, 21), (6, 21), (6, 21))
    ball(c, crown, 'straw', (10, 5), (12, 13), (.45, .9), 4)
    edges(c, crown, 0, 1)
    for x0, x1, y, t in ((9, 12, 7, 3), (14, 16, 8, 3), (11, 14, 10, 3), (18, 19, 10, 2), (16, 18, 6, 2), (3, 6, 16, 3), (8, 12, 19, 3), (14, 18, 18, 2), (21, 23, 16, 2)):
        c.line(x0, y, x1, y, C('straw', t))
    c.map(6, 12, rows('''
        RRRRrrrrrrrrrxxx
        RRRrrrrrrrrrrxxx
        RRRrrrrrrrrrrxxx
        RRrrrrrrrrrrrxxx
        .RrrrrrrrrrrxxX.
        ...rrrrrrrrxx...'''), dict(R=C('woad', 3), r=C('woad', 2), x=C('woad', 1), X=C('woad', 0)))
    c.map(18, 13, rows('''
        .r....
        ..rWw.
        ..WpWd
        .wWWWd
        .WWWwd
        .WWwd.
        .wwdd.'''), dict(r=C('red', 2), W=C('plaster', 5), w=C('plaster', 4), p=C('straw', 1), d=C('straw', 1)))


# The pair in large: the same hand, 20 x 25, the same way behind it.
HAND = '''
    ...........443......
    ......443.4433.43...
    ......443.4433.433..
    ......443.4433.433.3
    ......443.4433.43333
    .44...44314433143312
    4443..44314433143312
    4443..44314433143312
    4443..44444333333322
    .4443.44433333333332
    .4444344333333333332
    ..444443333333333322
    ..444433333333333322
    ...44333333333333222
    ....4333333333333222
    .....33333333333222.
    ......333333333222..'''
MITTEN = '''
    ..........44443.....
    ........444433333...
    .......44443333333..
    ......4444333333333.
    ......4443333333333.
    .44...44433333333332
    4443..44333333333332
    4443..44333333333332
    4443..44333333333322
    .4443.44333333333322
    .4444344333333333322
    ..444443333333333322
    ..444433333333333222
    ...44333333333333222
    ....4333333333332222
    .....33333333332222.
    ......333333333222..'''


HAND_CUT = '''
    ..........2222......
    ......222.kkkk.222..
    ......kkk.hhHh.kkk.2
    .22...hhH.4433.hHH.k
    2kk...4431443314331h
    hhhH..44444333333322
    4443..44433333333332
    .4444344333333333332
    ..444443333333333322
    ..444433333333333322
    ...44333333333333222
    ....4333333333333222
    .....33333333333222.
    ......333333333222..'''
MITTEN_CUT = '''
    .........FFFGG......
    .......FFFFFFGGG....
    ......FFFGFFGGGGHH..
    ......FFFFFFFGGHGHJ.
    .FF...FGFFGFFGHGHHJ.
    FFFG..4FF44FG3GH3HJ2
    4443..44333333333332
    4443..44333333333332
    .4443.44333333333322
    .4444344333333333322
    ..444443333333333322
    ..444433333333333222
    ...44333333333333222
    ....4333333333332222
    .....33333333332222.'''


def pair(key, hand, cuff, *over, dx=6, dy=-1, palm=None):
    """`over`: what is laid on the one before, each its column, its row on the hand, its map; `palm`: the key of the one
    behind, if it is turned the other way."""
    fingers = hand in (HAND, HAND_CUT)
    hand, cuff = rows(hand), rows(cuff)

    def draw(c):
        back, front = Cel(c.w, c.h), Cel(c.w, c.h)
        top = 27 - len(hand) - len(cuff)
        for cel, x, y in ((back, 1 + dx, top + dy), (front, 1, top)):
            cel.map(x, y, hand, palm if palm and cel is back else key)
            cel.map(x + (20 - len(cuff[0])) // 2 + 1, y + len(hand), cuff, key)
        back.shade(back.a, -1)
        if fingers and dy > -4:  # none of its fingers between the first one's
            back.c[:top + dy + 8, :22] = -1
        for x, y, text in over:
            front.map(1 + x, top + y, rows(text), key)
        c.put(back, 0, 0)
        before(c, front)
    return draw


LARGE = {n: globals()[n] for n in ('leather_cap', 'iron_helm', 'wyrm_visor', 'greymaw_hood', 'oilskin_hood', 'blackiron_helm', 'warden_helm', 'brakemans_cap', 'frost_hood', 'crownsguard_helm', 'dawnwatch_circlet', 'dragonscale_helm', 'starweave_hat', 'rolfs_nightcap', 'village_crown', 'lost_hat')}
LARGE.update({
    # a band of diamonds, and a thread somebody meant to tuck in
    'wool_gloves': pair(K('gloom', w=C('lilac', 4), W=C('lilac', 3), v=C('lilac', 2), V=C('lilac', 1)), MITTEN, '''
        .wWWvWWvWWvVv.
        wwWWvWWvWWvVvv
        .433333333322.
        .wWWvWWvWWvVv.
        wwWWvWWvWWvVvv
        wwWWvWWvWWvVvv
        .WWvvWvvWvvVV.''', (6, 9, '''
        .v...v...V..
        vWv.vWv.VvV.
        .v...v...V..''')),
    # sparks have been at the cuff, and a blade at the back
    'smith_gauntlets': pair(K('pelt', i=C('iron', 5), I=C('iron', 4), j=C('iron', 3), J=C('iron', 2), m=C('iron', 1), x=C('soot', 0), X=C('soot', 1), o=C('flame', 1), O=C('flame', 3), g=C('gilt', 2)), HAND, '''
        ....443333322...
        ...44433333222..
        ..4443333332222.
        .44433333332222.
        .444333333322222
        4443333333322222
        4443333333322222
        2222222222222111''', (6, 8, '''
        iiiiiiiiiIIIj
        imIIImIIIImjJ
        iIIIIIIIjiIjJ
        .IIIIIIjiIjJ.
        .IIIIIjiIjjJ.
        .IIIIIiIIjjJ.
        ..IIIIIIjjJ..
        ...IIIIjjJ...
        ....JJJJJ....'''), (6, 19, '''
        ......xx.
        .xx..Xx..
        xxo......
        .O.......''')),
    # the stitching spells something
    'runed_grips': pair(K('lilac', -2, y=C('gilt', 4), Y=C('gilt', 3), n=C('gilt', 2), b=C('boot', 1), B=C('boot', 2), l=C('boot', 3), h=C('lilac', 3), H=C('lilac', 2)), HAND_CUT, '''
        .lBBBBBBBBbbb.
        .bbbbbbbbbbbb.
        ..43333333222.
        .lBBBBBBBBbbb.
        .bbbbbbbbbbbb.
        ..43333333222.
        .4433333332222''', (8, 6, '''
        ...y...
        ..y.Y..
        .y...Y.
        y..Y..n
        .Y...n.
        ..Y.n..
        ...n...''')),
    # waxed, fingerless, a net's twine still knotted at the wrist
    'oilskin_gloves': pair(K('woad', -1, h=C('plaster', 4), H=C('plaster', 3), s=C('sand', 4), S=C('sand', 2)), HAND_CUT, '''
        .443333333222.
        .hHhHhHhHhHhH.
        .443333333222.
        .443333333222.
        .443333333222.''', dx=6, dy=-5),
    # knuckles like anvils
    'blackiron_gauntlets': pair(K('blackiron', c=C('rust', 3), C=C('rust', 4), d=C('rust', 2), D=C('rust', 1)), HAND, '''
        ....443333322...
        ...44433333222..
        ..4443333332222.
        ..4433333332222.
        .44433333332222.
        4444333333322222
        4443333333322222
        CCccccccccdddddD''', (6, 4, '''
        222.2222.222.
        443.4433.433.'''), (5, 7, '''
        444404444033303
        433303333032202
        322202222021101
        .11111111111111
        .44443333333322
        .33333333332222
        .11111111111111
        ..333333333222.'''), (3, 19, '''
        ..c....d....d.
        ..............
        ..............
        .c.....d....D.''')),
    # steel on the back, soft in the palm
    'warden_gloves': pair(K('slate', t=C('tide', 4), T=C('tide', 3), u=C('tide', 2)), HAND, '''
        ....tTTTTTTuu...
        ...54443333222..
        ..5444333332222.
        .54443333332222.
        .544433333322222
        5444333333322222
        tTTTTTTTTTTuuuuu
        uuuuuuuuuuuuuuuu''', (6, 8, '''
        55544444443332
        54444443333322
        11111111111111
        55444444333332
        54444433333322
        11111111111111
        .4444333333222'''), palm=K('boulder')),
    # leather in the hand, white enamel on its back, half a sun on that
    'dawnwatch_gauntlets': pair(K('umber', P=C('plaster', 5), p=C('plaster', 4), q=C('plaster', 3), Q=C('plaster', 2), H=C('amber', 4), h=C('amber', 3), j=C('amber', 2), **BRASS), HAND, '''
        ....yyGGGGggnn..
        ...PPPppppqqqq..
        ..PPppppppqqqqQ.
        .PPpppppppqqqqQ.
        .PppppppppqqqqQQ
        PPppppppppqqqqQQ
        yyGGGGGGGGgggnnn
        HHHHhhhhhhhjjjjj''', (6, 8, '''
        PPPpppppppqqqq
        PpppyyyyppqqqQ
        PppyyyyyGpqqqQ
        PpyyyyyGGGqqqQ
        GGGGGGGGGggggn
        .pppppppqqqqQ.''')),
    # scaled to the knuckles, and a claw to each finger
    'dragonscale_gauntlets': pair(K('pine', A=C('ivory', 4), B=C('ivory', 3), D=C('ivory', 2), H=C('hair', 4), h=C('hair', 3), j=C('hair', 1)), HAND, '''
        ....HHHHhhhhjj..
        ...544415444153.
        ..4443144431443.
        .11431114311143.
        .441544415444153
        4431444314443143
        1111431114311143
        HHHHHhhhhhhhjjjj''', (6, 8, '''
        54441544415433
        44431444314332
        14311143111321
        41544415444153
        31444314443143
        11143111431114'''), (11, -1, '.A. ABD'), (6, 0, '.A. ABD'), (15, 0, '.A AB'), (19, 2, 'A B'), (1, 4, '.A AB')),
    # bright to the fingertips, gold at the wrist, the crown on each back
    'crownsguard_gauntlets': pair(K('silver', H=C('red', 4), h=C('red', 3), j=C('red', 2), **BRASS), HAND, '''
        ....yyGGGGggnn..
        ...55544443333..
        ..5554444433332.
        .55544444433332.
        .554444444433332
        5554444444333332
        yyGGGGGGGGgggnnn
        HHHHhhhhhhhjjjjj''', (6, 8, '''
        55555444444433
        54444444444332
        11111111111111
        55544444443332
        54444444433332
        11111111111111
        .4444444433322''')),
    # soft to the fingertips, a star on the back
    'starweave_gloves': pair(K('midnight', **BRASS), HAND, '''
        .....yyGGGgn....
        ....4433322211..
        ...443333222211.
        ..44333332222111
        ..43333322222111
        .444333332222111
        .yyyyyGGGGGGgggn
        .GGGGGgggggggnnn''', (9, 6, '''
        ...y...
        ...G...
        ..yGy..
        yGGyGGy
        ..yGy..
        ...G...
        ...y...'''), (4, 21, '''
        ....y....
        .........
        ........G''')),
    # the hand open to shape a spell
    'frost_mitts': pair(K('ice', F=C('frostfur', 5), G=C('frostfur', 4), H=C('frostfur', 3), J=C('frostfur', 2)), MITTEN_CUT, '''
        ...222222111....
        ..FFFFFGFGGHHH..
        .FFFFGFFFGGGHHJ.
        FFFGFFFFGFGGHHJJ
        FFFFFFFGGFFGGHJJ
        .FFFGFFFGGGHHHJJ
        FFFF.FFFG.GGHJJ.
        .FF...FF...HH...''', (9, 7, '''
        ...F...
        .F.F.F.
        ..FFF..
        FFFFFFF
        ..FFF..
        .F.F.F.
        ...F...''')),
})
