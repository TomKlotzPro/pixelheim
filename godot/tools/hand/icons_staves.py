"""The bows, the staves, the wands and a few odd things, by our own hand (icons.py packs them). A bow lies strung on the
diagonal, its belly to the upper left, and is told by its limbs; a staff or a wand by its head, at the upper left."""
from icons_blades import across, bar, disc, dots, flip, form, grip, pole, shape, slant, small, tube
from icons_flasks import bare, petals
from icons_food import curve
from things_shapes import *


def limb(half, r0, r1):
    """One arm of a bow through the points of `half`, from the grip out."""
    return tube(curve(*half)[::6], r0, r1)


def string(c, x, y, ramp='canvas', tone=3):
    """From the upper nock to the lower one, one pixel wide and whole."""
    c.line(x, y, y, x, C(ramp, tone))


def wound(c, m, d0, d1, *tones):
    """A strap round the wood `m`, from `d0` to `d1` across the diagonal: 0 is the middle of the bow, below it the lower limb."""
    slant(c, lambda s, d: tones[(d - d0) // 2 % len(tones)] if d0 <= d <= d1 and m[1 + (s - d) // 2, 1 + (s + d) // 2] else None)


SMALL = {
    'hunting_bow': small([
        '..............',
        '......lllmmb..',
        '....llmmmb..s.',
        '...lrRmb...s..',
        '..lrRR....s...',
        '..lRRR...s....',
        '.lmm....s.....',
        '.lmm...s......',
        '.lmb..s.......',
        '.mb..s........',
        '.mb.s.........',
        '.b.s..........',
        '..s...........',
        '..............'], bml=('timber', 2), Rr=('oxblood', 2), s=('canvas', 3)),
    'longbow': small([
        '..........pppn',
        '.......pppuu.s',
        '.....ppuuu..s.',
        '....pguu...s..',
        '...pgg....s...',
        '..pgg....s....',
        '..pu....s.....',
        '.puu...s......',
        '.pu...s.......',
        '.pu..s........',
        'pu..s.........',
        'pu.s..........',
        'p.s...........',
        'ns............'], p=('thatch', 4), u=('timber', 3), g=('oxblood', 2), n=('cocoa', 1), s=('canvas', 3)),
    'gale_longbow': small([
        '.......wwwwwt.',
        '......wbbbb..s',
        '.....wbbd...s.',
        '.....wbd...s..',
        '....Gg....s...',
        '..wwgg...s....',
        '.wbbd...s.....',
        'wbbd...s......',
        'wbd...s.......',
        'wb...s........',
        'wb..s.........',
        'w..s..........',
        't.s...........',
        '.s............'], dbw=('hoar', 2), t=('hoar', 5), gG=('woad', 0), s=('soul', 2)),
    'deeproot_bow': small([
        '.......ff.....',
        '.ff...fe......',
        '.fee..dccccb..',
        '..edMmccbb..s.',
        '...MMmba...s..',
        '..cMma....s...',
        '..cba....s....',
        '.dcb....s.....',
        'fecb...s......',
        'f.cb..s.......',
        '..cb.s........',
        '..bbs.........',
        '...s..........',
        '..............'], abc=('chestnut', 1), de=('leaf', 3), f=('leaf', 5), mM=('moss', 2), s=('canvas', 3)),
    'thornwood_bow': small([
        '....h...h.....',
        '.h..hm..hmhhh.',
        '.hm..hhhhmmmd.',
        '..mhhhmmmd.s..',
        'hh.hwWd...s...',
        '.mhwrw...s....',
        '..hWw...s.....',
        '..hmd..s......',
        'hhhm..s.......',
        '.mmd.s........',
        '.hm.s.........',
        '.hms..........',
        '.hd...........',
        '..............'], dmh=('hide', 2), wW=('canvas', 4), r=('red', 2), s=('canvas', 3)),
    'windrunner_bow': small([
        '............n.',
        '.....ggggg..n.',
        '...ggGGooggnn.',
        '..gGoo...ogn..',
        '..grRb....s...',
        '.gGrb....s....',
        '.gGb....s.....',
        '.go....s......',
        '.go...s.......',
        '.ggo.s........',
        '..ggs.........',
        '..nn..........',
        'nnn...........',
        '..............'], oGg=('gilt', 1), n=('ivory', 2), rR=('blue', 1), b=('blue', 0), s=('canvas', 3)),
    'apprentice_staff': small([
        '.3444..hh.....',
        '.23433..hH....',
        '.222233.mhH...',
        '.212223..mh...',
        '..11222..mhH..',
        '...1121.smh...',
        '.......smhH...',
        'h.....smshH...',
        'hh...sssmhH...',
        '.mhmmmhssmhH..',
        '..mmhhhhm.mhH.',
        '....mmm....mhH',
        '............mh',
        '..............'], mhH=('timber', 2), s=('canvas', 4), **{'01234': ('blue', 0)}),
    'arch_staff': small([
        '.......gG.....',
        '.....VVvG.....',
        '...VVwvvG.....',
        '..VVwvvuG.....',
        '..Vwvvugg.....',
        '.VwvvuggS.....',
        '.VvvuggmhS....',
        'gvvuggjmhS....',
        'GGGGg..jmhS...',
        '........jmhS..',
        '.........jmhS.',
        '..........jmhS',
        '...........jmh',
        '............jm'], uv=('votive', 1), V=('votive', 3), w=('votive', 4), gG=('gilt', 2), jmhS=('regal', 1)),
    'starfall_staff': small([
        'w.............',
        'Vw....w.......',
        '.Vw...Vw......',
        '.uVww.Vw......',
        '..uVwwuV......',
        '..uuVwwu.K....',
        'wV.uuVwwukK...',
        '.VVuuuVwukK...',
        '..uuuuuukkK...',
        '......kkkgG...',
        '.....KKKgkkK..',
        '.........kkkK.',
        '..........kkkK',
        '...........kkk'], uV=('umbra', 2), w=('umbra', 4), kK=('blackiron', 2), gG=('gilt', 2)),
    'rime_staff': small([
        '....ii........',
        '....ib..ww....',
        '....ib.wwi....',
        'ww..cbwwi.....',
        '.wwwwoowi.....',
        '..iiioocbii...',
        '....cwwcbbbi..',
        '..ibcwic......',
        '.iib.wi.qpP...',
        '.ib..wi..qpP..',
        '......w...qpP.',
        '...........qpP',
        '............qp',
        '..............'], cb=('ice', 1), i=('ice', 4), w=('ice', 5), o=('gilt', 3), qpP=('snow', 2)),
    'briarwood_staff': small([
        '....t.........',
        '....bBBb..t...',
        '..tBb..bBb....',
        '..Bb.PP.bB....',
        '.tb.PPpp.bb...',
        '.Bb.Ppppobt...',
        '.bB..ppobBb...',
        '..bBb.obBb....',
        '...tbBbbhH....',
        '.....tb.mhH...',
        '.........mhH..',
        '..........mhH.',
        '...........mhH',
        '............mh'], bB=('oak', 2), t=('oak', 4), opP=('petal', 1), mhH=('oak', 2)),
    'emberheart_staff': small([
        '.K............',
        'KKkk..........',
        '.kkyykk.......',
        '.kyKYyokk.....',
        '.kyYKYyook....',
        '..kyYKYyok....',
        '..koyYKYok....',
        '...kooyoKkk...',
        '....kkkkkKk...',
        '.......kkvWW..',
        '.........rrr..',
        '..........vWW.',
        '...........qrR',
        '............qr'], kK=('blackiron', 3), oyY=('flame', 1), qrR=('oxblood', 2), vW=('plaster', 3)),
    'quitters_staff': small([
        '..............',
        '...hHHHh......',
        '..hHmmmhH.....',
        '.hHm...mhH....',
        '.hm.ef..mH....',
        '.hm.nee.mH....',
        '..hm.n..mh....',
        '...h...mhH....',
        '.......mhH....',
        '........mhH...',
        '.........mhH..',
        '..........mhH.',
        '...........mhH',
        '............mh'], mhH=('moss', 2), nef=('leaf', 3)),
    'moon_wand': small([
        '.......ww.....',
        '........ww....',
        '.....P...ww...',
        '....PPo...wl..',
        '...PPqoo..wl..',
        '..PPqqqoo.wlm.',
        '...ooqee.wwlM.',
        'w...oee.kwllm.',
        'ww...e.kwllwM.',
        '.ww...kwwllm..',
        '..wwwwwwllmgG.',
        '...lllllllMgbB',
        '.....mmMmM.abB',
        '............ab'], Mdml=('silver', 0), w=('silver', 4), eoqP=('hoar', 2), gG=('silver', 1), abB=('woad', 0), k=('ink', 0)),
    'emberwood_staff': small([
        'y.......y.....',
        '.yY....yY.....',
        '.Yoo...oYd....',
        '..roo..ord....',
        '..droo.ord.ff.',
        '...drooord.fe.',
        '....drokrhee..',
        'yY...drkhhe...',
        '.YoooodkhhH...',
        '..rrrrkhhhH...',
        '...dddk.mhhH..',
        '.....ee..mhhH.',
        '....fe....mhhH',
        '...........mhh'], mhH=('timber', 2), k=('timber', 0), dro=('ember', 2), Yy=('flame', 2), ef=('leaf', 4)),
    'stormglass_wand': small([
        '.gG...........',
        'gGiw..........',
        'Gcciw.........',
        '.bccciw.......',
        '..bbciyw......',
        '...bbyyiw.....',
        '....byyyiw....',
        '.....bciyiw...',
        '......bccyigG.',
        '.......bccgG..',
        '........bgGkK.',
        '.........gjkkK',
        '..........jjkK',
        '...........jj.'], bc=('slate', 1), iw=('ice', 3), y=('flame', 3), gG=('gilt', 2), jkK=('woad', 0)),
    'tams_ladle': small([
        '...lLLl.......',
        '..Laaaal......',
        '.Laaabbml.....',
        '.Laabbbml.....',
        '.labbbcmh.....',
        '.lmbbcmmh.....',
        'Ll.mmmhhhh....',
        '.....hh.mhh...',
        '.........wWW..',
        '.........vwWW.',
        '..........vwWW',
        '...........vwh',
        '............mh',
        '...........hh.'], abcmh=('blackiron', 0), lL=('iron', 2), vwW=('canvas', 2)),
    'lighthouse_lens': small([
        '...GGGGccbg...',
        '..GiwwiGGccbg.',
        '.GiwwcciiGcbg.',
        '.GwwcjjciGccbg',
        'GiwcjjjjciGcbg',
        'GiwcjjjjciGcbg',
        'GiicjjjjciGcbg',
        'GiicjjjjciGcbg',
        'GiicjjjwciGcbg',
        'GiicjjwwciGcbg',
        '.GiicjjciGccbg',
        '.GgiicciiGcbg.',
        '..GgiiigGccbg.',
        '...gggggccbg..'], gG=('gilt', 2), bcij=('ice', 1), w=('ice', 5)),
    'keepsake_mortar': small([
        '...........hH.',
        '..........hhH.',
        '.........mhh..',
        '..SSSSSSmhhS..',
        '.SeeffffmheeS.',
        '.SSeeeeeeeSst.',
        '.SsSSSkSSSstt.',
        '.Sssssksssstt.',
        '..Sssskkssst..',
        '..Ssssskssst..',
        '...Ssssksst...',
        '...Ssssssst...',
        '..SSsssssttt..',
        '..sssssttttt..'], ts=('stone', 1), S=('stone', 4), k=('ink', 0), ef=('moss', 3), mhH=('oak', 2)),
    'keepsake_pail': small([
        '....iIIIIi....',
        '..iI......Ii..',
        '.i..........i.',
        '.i..........i.',
        '.i.hhhhhhhh.i.',
        '.IhwwwwwwwwhI.',
        '.HhWWWWWWWWmm.',
        '.HHhhWWWWmmmM.',
        '.IIIIIIiiiiii.',
        '..HhmhhhmhmM..',
        '..HhmhhhmhmM..',
        '..IIIIiiiiii..',
        '...HmhhhmhM...',
        '..............'], iI=('iron', 2), MmhH=('oak', 2), wW=('plaster', 4)),
    'canary': small([
        '.....y.Y......',
        '....yYYYy.....',
        '...yYYYYyy....',
        '..kkYYYYyyo...',
        '.oekkYYyyyo...',
        'ooYYYYYyyyo...',
        '..YYYYyyyyoo..',
        '..YYYyywwyyo..',
        '..YYYyyywwyoo.',
        '..yYYyyyywwoo.',
        '...yyyyyyooooo',
        '....ooooo..ooo',
        '.....r..r.....',
        '....rr.rr.....'], oyY=('gold', 2), w=('gold', 5), k=('ink', 0), e=('ink', 0), r=('tile', 3)),
}


# ------------------------------------------------------------------ the bows, large

def hunting_bow(c):
    """Broad and short, for the woods. Three cuts for the family, a green one for the goblins."""
    string(c, 24, 5)
    out = [(6.4, 6.4), (9.4, 4.6), (13, 3.7)], [(13, 3.7), (18, 3.2), (23.4, 4.2)]
    m = np.any([limb(way(half), *r) for half, r in zip(out, ((1.5, 2.2), (2.2, .9))) for way in (list, flip)], axis=0)
    form(c, m, 'timber', 3)
    wound(c, m, -5, 5, C('oxblood', 3), C('oxblood', 2))
    for d in (-6, 6):
        wound(c, m, d, d, C('canvas', 4))
    for d in (-18, 18):
        wound(c, m, d, d + 1, C('canvas', 4))
    for x in (11, 13, 15):
        c.line(x, 2, x, 3, C('timber', 0))
    c.line(17, 2, 17, 3, C('leaf', 4))


def longbow(c):
    """Yew: the pale sapwood to the front, the red heart to the archer; three cuts, where its owners came up to."""
    half = [(8, 8), (11, 5.5), (15.5, 3.2), (20, 1.9), (25, 1.4)]
    string(c, 26, 2)
    m = limb(half, 1.8, .8) | limb(flip(half), 1.8, .8)
    form(c, m, 'timber', 3)
    front = m & ~move(m, 1, 1)
    c.fill(front, 'thatch', 4)
    wound(c, m, -5, 5, C('oxblood', 3), C('oxblood', 2))
    for d in (-6, 6):
        wound(c, m, d, d, C('gilt', 3))
    for d in (10, 13, 15):
        wound(c, front, d, d, C('timber', 1))
    for x, y in ((25, 1), (24, 1), (1, 25), (1, 24)):
        c.dot(x, y, C('cocoa', 2))


def gale_longbow(c):
    """Two wings and a hold between them; the string is a line of the wind itself."""
    string(c, 26, 2, 'soul', 2)
    wing = Cel(28, 28)
    wing.map(9, 1, """
        .....wwwwwwwwwwww
        ....wwbbbbbbbbd..
        ..wwbbccbbbbd....
        .wwbbbbbcd.......
        .wbbccbbd........
        wwbbbbcd.........
        wbbccbd..........
        wbbbbd...........
        wbbbd............
        .bbd.............""".split(), key(hoar='.dcb.w'))
    c.put(wing, 0, 0)
    wing.c = wing.c.T
    c.put(wing, 0, 0)
    slant(c, lambda s, d: C('woad', 0) if abs(d) in (4, 5) and 14 <= s <= 21 else None)
    slant(c, lambda s, d: C('woad', 3 if s < 17 else 2 if s < 20 else 1) if abs(d) <= 3 and 15 <= s <= 21 else None)


def deeproot_bow(c):
    """It was asked, not cut: it still puts out leaves."""
    string(c, 25, 4)
    upper, lower = [(7, 7), (9.5, 5.5), (13, 5), (18, 5), (24, 3)], [(7, 7), (5.5, 9.5), (5, 13), (5, 18), (3, 24)]
    m = limb(upper, 2, .8) | limb(lower, 2, .8)
    for root in ([(4, 21), (2.4, 22.4), (1, 25)], [(4, 23), (4.6, 25), (6, 26)]):
        form(c, tube(root, .9, .5), 'chestnut', 2)
    form(c, m, 'chestnut', 2)
    c.fill(m & (tube([(10, 6), (15, 5.4)], .1) | tube([(5, 13), (5.4, 18)], .1) | tube([(19, 5), (22, 4)], .1)), 'chestnut', 1)
    wound(c, m, -4, 4, C('moss', 3), C('moss', 2))
    for x, y, rows in ((1, 1, ['ff...', 'fffe.', 'ffeed', '.edde', '..de.']), (11, 1, ['..fff', '.ffe.', 'ffed.', 'ed...']), (18, 1, ['.ff', 'ffe', 'ed.']), (1, 13, ['ff.', 'ffe', 'fed', '.ed', '..e'])):
        lay(c, Cel.map, x, y, rows, key(leaf='...def'))


def thornwood_bow(c):
    """The rag is from the last one who held it wrong."""
    string(c, 25, 3)
    upper = [(7.5, 7.5), (11, 5.4), (17, 5), (20, 3.4), (25, 2.4)]
    m = limb(upper, 2, .8) | limb(flip(upper), 2, .8)
    thorns = [((14, 5), (11, 5), (10, 1)), ((20, 4), (17, 4), (17, 1))]
    for t in (*thorns, *(flip(t) for t in thorns), ((7, 4), (4, 7), (2, 2))):
        c.fill(shape(*t), 'hide', 4)
    c.fill(shape((10, 1), (14, 5), (13, 5)) | shape((17, 1), (20, 4), (19, 4)) | shape((1, 10), (5, 14), (4, 14)) | shape((1, 17), (4, 20), (4, 19)), 'hide', 2)
    form(c, m, 'hide', 3)
    c.fill(m & (tube([(13, 5), (16, 5)], .1) | tube([(5, 13), (5, 16)], .1) | tube([(21, 3), (23, 3)], .1)), 'hide', 1)
    wound(c, m, -4, 4, C('canvas', 4), C('canvas', 2), C('canvas', 5), C('canvas', 2), C('canvas', 4))
    lay(c, bent, [(10, 9), (12, 11), (11, 13)], .9, .6, 'canvas', 4)
    dots(c, C('red', 2), (8, 8), (9, 8), (8, 9))
    dots(c, C('red', 1), (9, 9))


def windrunner_bow(c):
    """Horn, wood and sinew; the ribbon is already on its way."""
    string(c, 23, 6)
    half = [(7, 7), (9.6, 4.8), (14, 3.6), (18.6, 4.2), (22, 5.6), (24.6, 4.4), (25.4, 1.4)]
    for way in (half, flip(half)):
        m = limb(way, 2, .8)
        c.fill(m, 'gilt', 3)
        c.fill(m & ~move(m, 1, 1), 'gilt', 4)
        c.fill(m & ~move(m, -1, -1), 'umber', 1)
        horn = m & disc(*((25.4, 2.4) if way is half else (2.4, 25.4)), 3.4)
        c.fill(horn, 'ivory', 2)
        c.fill(horn & ~move(m, 1, 1), 'ivory', 3)
    m = limb(half, 2, .8) | limb(flip(half), 2, .8)
    wound(c, m, -5, 5, C('umber', 1), C('umber', 2))
    for d in (-16, 16):
        wound(c, m, d, d, C('umber', 2))
    lay(c, Cel.map, 1, 1, """
        .ll.....
        ..lbl...
        l..dbb..
        lbl.dbb.
        .dbbldb.
        ...dbbbl
        .....dbb""".split(), key(blue='..dbl'))


# ------------------------------------------------------------------ the staves and the wands, large

def haft(c, start, ramp, mid, r=1.4, end=25):
    pole(c, tube([(start, start), (end, end)], r), ramp, mid)


def bent(c, points, r0, r1, ramp, mid):
    """A twig, a prong, a claw through these points."""
    form(c, tube(curve(*points)[::6], r0, r1), ramp, mid)


def crystal(c, foot, point, wide, ramp, tones, tip=.35):
    """A stone with a ridge from its foot to its point, `wide` px on each side of it; `tones`: the face to the light, the front, the
    far one. `tip`: how much of it is the point."""
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    way = np.array(point, float) - foot
    long = np.hypot(*way)
    ux, uy = way / long
    t, d = ((xx - foot[0]) * ux + (yy - foot[1]) * uy) / long, (xx - foot[0]) * -uy + (yy - foot[1]) * ux
    if .8 * uy - 1.2 * ux < 0:
        d = -d
    half = wide * np.clip((1.04 - t) / tip, 0, 1)
    c.fill((t >= 0) & (t < 1.04) & (np.abs(d) <= half + .1), ramp, np.select([d > half * .3, d > -half * .4], tones[:2], tones[2]))


def apprentice_staff(c):
    """A split ash pole, a splinter of blue stone, and a good deal of string."""
    haft(c, 14, 'timber', 3)
    arm = [(14.5, 14.5), (17.6, 12), (17.6, 8), (15, 4), (13, 2.5)]
    for way in (arm, flip(arm)):
        bent(c, way, 1.9, .8, 'timber', 3)
    stone = across((2, 0), (9, 6), (16, 6), (25, 1), (25, -1), (16, -6), (9, -6))
    lay(c, lambda n: slant(n, lambda s, d: None if not stone[1 + (s - d) // 2, 1 + (s + d) // 2] else
                           C('blue', (4 if d > 1 else 3 if d > -2 else 2) if s < 9 else 3 if d > 2 else 2 if d > -3 else 1)))
    c.line(9, 5, 11, 7, C('blue', 4))
    slant(c, lambda s, d: C('canvas', 4 - (s + (d > 0)) % 3) if 27 <= s <= 33 and abs(d) <= 4 else None)
    lay(c, bent, [(18, 16), (21, 13.5), (23, 15), (22, 17)], .6, .5, 'canvas', 3)


def arch_staff(c):
    """An eye-cut stone. It is only the cut: the dark in its middle is the table, with the light along one edge."""
    haft(c, 13, 'regal', 3)
    w = lambda d, half, long: half * (1 - (d / long) ** 2)
    slant(c, lambda s, d: None if abs(d) > 17 or not 14 + w(d, 6, 16) < s <= 15 + w(d, 9.5, 18) else C('gilt', 3 if s < 16 + w(d, 6, 16) else 2 if d > -8 else 1))
    slant(c, lambda s, d: None if abs(d) > 15 or abs(s - 13) > w(d, 7.4, 15.5) else
          C('votive', 3) if s - 13 < -w(d, 4.6, 12) else C('votive', 1) if s - 13 > w(d, 4.6, 12) or abs(s - 13) + abs(d) * .8 < 4 else C('votive', 2))
    c.line(5, 8, 8, 5, C('votive', 4))
    for x, y in ((16, 1.5), (1.5, 16)):
        form(c, disc(x, y, 1.2), 'gilt', 3)
    bar(c, 27, 29, 4, [C('gilt', t) for t in (4, 3, 1)])
    bar(c, 47, 50, 3, [C('gilt', t) for t in (3, 3, 2, 1)])


def starfall_staff(c):
    """One long splinter and the two that came with it; the kings' gold holds the wood together."""
    haft(c, 14, 'blackiron', 2)
    crystal(c, (13, 13), (3, 10), 2.4, 'umbra', (3, 2, 1), .8)
    crystal(c, (13, 13), (10.5, 2), 2.4, 'umbra', (4, 3, 1), .8)
    lay(c, crystal, (15, 15), (1, 1), 3.4, 'umbra', (4, 3, 2), .9, line=('umbra', 0))
    arm = [(15.5, 15.5), (18.5, 13), (18.5, 9), (16, 5.5)]
    for way in (arm, flip(arm)):
        lay(c, bent, way, 1.9, .6, 'blackiron', 2)
    bar(c, 30, 34, 4, [C('gilt', t) for t in (4, 3, 3, 2, 1)])


def rime_staff(c):
    """A lily that froze open; the cold has gone down the wood."""
    haft(c, 15, 'snow', 4)
    slant(c, lambda s, d: C('snow', 1) if abs(d) < 3 and s > 31 and (s in (35, 41, 47) and d < 2 or s in (36, 42, 48) and d < 0) else None)
    for far, angles, tones in ((10.4, (15, 135, 255), (3, 2, 1)), (11, (75, 195, 315), (5, 4, 2))):
        for a in angles:
            lay(c, petals, 11, 11, [(a, far, 3.3, .45)], 'ice', tones, line=('ice', 0))
    form(c, disc(11, 11, 1.4), 'gilt', 3)


def briarwood_staff(c):
    """It went round the crystal twice and has not let go."""
    haft(c, 16, 'oak', 3, 1.5)
    slant(c, lambda s, d: C('oak', 1) if s > 36 and abs(d) < 3 and (s + d) % 8 == 0 else None)
    for t in (((19, 7), (17, 10), (22, 7)), ((12, 4), (15, 5), (15, 1)), ((3, 13), (5, 16), (1, 16)), ((9, 18), (12, 19), (8, 22)), ((5, 4), (4, 5), (1, 2)), ((20, 18), (21, 21), (24, 17))):
        c.fill(shape(*t), 'oak', 4)
    lay(c, crystal, (15, 15), (4.6, 4.6), 4.4, 'petal', (3, 2, 1), .5)
    loop = [(17, 17), (18.8, 12), (16.8, 6.5), (11.5, 3.4), (6.5, 3.4), (3.4, 6)]
    for way in (loop, flip(loop)):
        lay(c, bent, way, 1.6, .8, 'oak', 3)
    lay(c, bent, [(17, 9), (12.4, 12), (6.4, 16)], .9, .7, 'oak', 3)


def emberheart_staff(c):
    """An iron cage for it, and wool for the hands."""
    haft(c, 16, 'oxblood', 2)
    w = lambda s: 10 * np.sqrt(max(0, 1 - ((s - 15.5) / 12.6) ** 2))
    slant(c, lambda s, d: None if not 3 <= s <= 28 or abs(d) > w(s) else
          C('flame', 3) if abs(d) + abs(s - 14) < 5 else C('flame', 2) if abs(d) * 1.2 + abs(s - 14) < 9 else C('flame', 1) if s < 21 else C('ember', 3))
    slant(c, lambda s, d: C('blackiron', 4 if d > 0 else 3) if 3 <= s <= 28 and abs(d) <= w(s) and (abs(d) > w(s) - 2 or abs(abs(d) - w(s) * .34) < .8) else None)
    form(c, disc(2.6, 2.6, 1.3), 'blackiron', 3)
    bar(c, 26, 29, 5, [C('blackiron', t) for t in (4, 3, 2, 1)])
    slant(c, lambda s, d: C('madder' if s in (39, 40, 43) else 'plaster', (3 if d > 0 else 2) if s in (39, 40, 43) else 4 if d > -2 else 3) if 36 <= s <= 46 and abs(d) <= 4 else None)


def quitters_staff(c):
    """She left it in the reeds. Somebody has moved in."""
    bent(c, [(25, 25), (20.5, 20.5), (18, 16), (18, 9), (13.4, 3.4), (7.5, 2.4), (2.8, 7), (3, 14), (7.5, 17.4)], 1.7, 1.2, 'moss', 3)
    lay(c, Cel.map, 5, 7, """
        .eee......
        ewkeef....
        ffffffff..
        fffffffffe
        dddffffeee
        .yyyfdeeed
        .yyedeeedd
        ee.dd.eee.""".split(), key(leaf='...defy', plaster='.....w'))


def moon_wand(c):
    """The stone sits in the moon's lap, cut square to the wand."""
    haft(c, 19, 'woad', 2, 2)
    lay(c, form, disc(11, 11, 9.8) & ~disc(8.7, 8.7, 8.4), 'silver', 3)
    slant(c, lambda s, d: C('silver', 1 if s < 26 else 2) if 24 <= s <= 27 and abs(d) <= 4 else None)
    lay(c, Cel.map, 6, 6, """
        ....w....
        ...wwc...
        ..wwbcc..
        .wwbbbcc.
        wwbbbbbcc
        .ccbbbdd.
        ..ccbdd..
        ...cdd...
        ....d....""".split(), key(hoar='..dcbw'))
    bar(c, 37, 39, 4, [C('silver', t) for t in (4, 2, 1)])
    form(c, disc(24.6, 24.6, 1.8), 'silver', 3)


def emberwood_staff(c):
    """The shards are still hot at the tip; the wood that holds them is still growing."""
    haft(c, 15, 'timber', 3, 1.9)
    for foot, point, wide in (((17, 14), (16.4, 1), 2.7), ((14, 17), (1, 16.4), 2.7), ((17, 17), (3, 3), 3.7)):
        n = Cel(28, 28)
        crystal(n, foot, point, wide, 'ember', (4, 3, 2), .24)
        yy, xx = np.mgrid[0:28, 0:28]
        near = np.hypot(xx - point[0], yy - point[1]) < wide * 1.25
        n.fill(n.a & near, 'flame', np.where(n.c == C('ember', 4), 3, np.where(n.c == C('ember', 3), 2, 1)))
        n.c = np.where(grow(n.a) & ~n.a & c.a, C('ember', 0), n.c)
        c.put(n, 0, 0)
    for way in ([(18, 18), (20, 14.6), (18.6, 11)], [(18, 18), (14.6, 20), (11, 18.6)], [(18, 18), (15, 14.6), (12.6, 13)]):
        lay(c, bent, way, 1.7, .7, 'timber', 3, line=('timber', 0))
    for x, y, rows in ((20, 9, ['..ff', '.ffe', 'ffed', 'ed..']), (10, 20, ['..ed', '.eff', 'eff.', 'ff..'])):
        lay(c, Cel.map, x, y, rows, key(leaf='...def'))


def stormglass_wand(c):
    """It has rained in there all morning: look at the bottom."""
    slant(c, lambda s, d: None if not 8 <= s <= 34 or abs(d) > 6 else C('ice', 5 if d > 4 else 4 if d > 3 else 2 if d < -4 else 3))
    yy, xx = np.mgrid[0:28, 0:28]
    c.fill((c.c == C('ice', 3)) & (yy > 17), 'woad', 2)
    c.fill((c.c == C('ice', 2)) & (yy > 17), 'woad', 1)
    c.map(5, 6, """
        ...ccb.......
        .ccbbba......
        cbbbbbaa.....
        .bbaaaaa.....
        .aaaYYa......
        ....YY.r.r...
        ...YYYY.r.r..
        .....YY..r...
        ....YY.r..r..
        ....Y...r....""".split(), key(slate='.abc', flame='...Y', woad='..r'))
    bar(c, 5, 9, 5, [C('gilt', t) for t in (4, 3, 3, 2, 1)])
    bar(c, 33, 36, 6, [C('gilt', t) for t in (4, 3, 2, 1)])
    grip(c, 37, 46, 4, 'woad', 0)
    bar(c, 46, 50, 4, [C('gilt', t) for t in (3, 3, 2, 1, 1)])


def tams_ladle(c):
    """Fifty years in the sea: rust on the rim, and a lodger."""
    pole(c, tube([(13, 13), (24, 24)], 1.2), 'blackiron', 2)
    form(c, disc(24.4, 24.4, 2) & ~disc(24.4, 24.4, .6), 'blackiron', 2)
    slant(c, lambda s, d: C('canvas', 2 if (s // 2) % 3 == 0 else 5 if d > 2 else 4 if d > -2 else 3) if 32 <= s <= 44 and abs(d) <= 4 else None)
    form(c, disc(9.8, 9.8, 7.4) | shape((2, 12), (1, 16), (6, 16)), 'blackiron', 1)
    form(c, disc(8.6, 8.6, 7.4) | shape((3, 11), (1, 15), (6, 15)), 'blackiron', 3)
    yy, xx = np.mgrid[0:28, 0:28]
    q = np.hypot((xx - 8.6) / 5.9 - .42, (yy - 8.6) / 5.9 - .5)
    c.fill(disc(8.6, 8.6, 5.7), 'blackiron', np.select([q < .45, q < .95, q < 1.35], [3, 2, 1], 0))
    dots(c, C('rust', 3), (3, 5), (3, 6), (4, 4), (14, 12), (13, 13))
    dots(c, C('rust', 2), (2, 7), (2, 8), (14, 13), (5, 3))
    lay(c, Cel.map, 13, 3, ['.ww.', 'wkvw', 'wvvu', '.uu.'], key(plaster='.kuvw'))


def lighthouse_lens(c):
    """A crab went by."""
    face = lambda dx, k=1: ellipse(28, 28, 11 + dx, 13.5, 9.6 * k, 12.4 * k)
    for dx, ramp, t in ((6, 'gilt', 1), (5, 'gilt', 2), (4, 'ice', 1), (3, 'ice', 2), (2, 'ice', 2), (1, 'gilt', 1), (0, 'gilt', 3)):
        c.fill(face(dx), ramp, t)
    yy, xx = np.mgrid[0:28, 0:28]
    c.fill(face(0) & (xx + yy > 27), 'gilt', 2)
    glass = face(0, .84)
    for k, t in ((.84, 2), (.76, 4), (.66, 2), (.6, 4)):
        c.fill(face(0, k), 'ice', t)
    c.map(4, 9, """
        .cd.......cd.
        cd.c.....cd.c
        cc.c.k.k.cc.c
        .ccc.c.c.ccc.
        ..cc.ddd..cc.
        ...cdddddcc..
        ..cdddddddc..
        .c.ccccccc.c.
        c.c.c...c.c.c""".split(), key(copper='..cd'))
    c.fill(glass & (np.abs(xx + yy - 14) < 1.6), 'ice', 5)


def keepsake_mortar(c):
    """The green has not dried. The scratches under it say whose."""
    body = shape((1, 9), (23, 9), (21.5, 17), (19, 21), (21, 25), (4, 25), (6, 21), (2.5, 17))
    yy, xx = np.mgrid[0:28, 0:28]
    u = (xx - 12.3) / 10
    c.fill(body, 'stone', np.select([u < -.62, u < .2, u < .66], [4, 3, 2], 1))
    c.fill(body & (yy == 21), 'stone', np.where(u < .3, 2, 1))
    c.fill(body & (yy == 22) & (u < .4), 'stone', 4)
    rim, well = ellipse(28, 28, 12, 9, 11.2, 3.7), ellipse(28, 28, 12, 9, 8.8, 2.4)
    c.fill(rim, 'stone', np.where(u < -.2, 5, 4))
    c.fill(well, 'moss', np.where(yy < 8, 1, np.where(u > .3, 2, 3)))
    dots(c, C('moss', 4), (6, 10), (7, 10), (8, 10), (9, 11), (10, 11), (11, 11))
    lay(c, lambda n: form(n, tube([(15, 9), (21, 3.4)], 1.4, 2.1), 'oak', 3))
    for x, y in ((13, 12), (14, 12), (14, 13), (15, 14), (15, 15), (14, 16), (13, 17), (13, 18), (14, 19), (14, 20)):
        c.dot(x, y, INK)
        c.dot(x + 1, y, C('stone', 4))
    dots(c, C('soot', 1), (19, 19), (20, 18), (20, 17), (19, 18), (18, 20), (17, 20), (18, 19), (19, 24), (20, 24), (18, 24), (19, 23))
    for x, u in ((6, 9), (11, 13)):
        c.line(x, 23, u, 24, C('stone', 1))


def keepsake_pail(c):
    """Scrubbed, and never a scorch."""
    yy, xx = np.mgrid[0:28, 0:28]
    form(c, tube(arc(13.5, 11, 10.6, 0, 180, squash=.86), .7), 'iron', 2)
    half = 10.4 - (yy - 10) * .17
    u = (xx - 13.5) / half
    dip = np.round(2.4 * np.sqrt(np.clip(1 - u ** 2, 0, 1))).astype(int)
    body = (np.abs(u) <= 1) & (yy >= 10) & (yy <= 23 + dip)
    seam = np.any([np.abs(xx - 13.5 - s * half) < .5 for s in (-.72, -.3, .16, .56, .84)], axis=0)
    c.fill(body, 'oak', np.select([u < -.5, u < .24, u < .7], [5, 4, 3], 2) - seam)
    for y in (13, 20):
        for k in (0, 1):
            c.fill(body & (yy == y + dip + k), 'iron', np.select([u < -.4, u < .2, u < .7], [4, 3, 2], 1) - k)
    c.fill(ellipse(28, 28, 13.5, 10, 10.6, 3.1), 'oak', np.where(u < .1, 5, 4))
    c.fill(ellipse(28, 28, 13.5, 10, 8.7, 2.1), 'plaster', np.where(yy < 9, 2, np.where(u > .35, 4, 5)))
    c.map(7, 12, ['ww', 'ww', 'wv', 'wv', '.w'], key(plaster='...v.w'))
    for x in (2, 23):
        lay(c, lambda n: n.rect(x, 9, x + 1, 13, C('iron', 3 if x < 9 else 2)))
    lay(c, lambda n: plank(n, 10, 1, 17, 3, 3, 'timber'))


def canary(c):
    """Fluffed to twice her size, which is still very small."""
    yy, xx = np.mgrid[0:28, 0:28]
    for x in (11, 15):
        c.map(x - 2, 22, ['..r', '..r', '..r', 'rrr'], key(tile='..r'))
    tail = shape((18, 15), (25, 19), (26, 21), (25, 22), (26, 24), (23, 23), (20, 22), (15, 21))
    form(c, tail, 'gold', 2)
    c.line(21, 20, 25, 22, C('gold', 1))
    head, belly = ellipse(28, 28, 10.8, 8.4, 5.7, 5.3), ellipse(28, 28, 12.6, 15.8, 8.6, 7.2)
    tuft = shape((9, 4), (10, 1), (12, 4)) | shape((11, 4), (14, 1), (14, 5)) | shape((13, 4), (17, 3), (15, 7))
    c.fill(belly, 'gold', np.select([(xx - 11) / 9 + (yy - 14) / 8 < t for t in (-1.1, .55, 1.1)], [5, 4, 3], 2))
    c.fill(head | tuft, 'gold', np.select([(xx - 10.5) / 5.5 + (yy - 8) / 5.5 < t for t in (-.75, .75)], [5, 4], 3))
    c.map(12, 12, """
        ..2222......
        .23333222...
        2354443332..
        23554444333.
        .2355444433.
        ..2334544332
        ...223344332
        .....2223322
        ........222.""".split(), key(gold='..2345'))
    c.map(2, 5, """
        .......bb.
        .....bbb..
        ....bbkk..
        .oo..kwk..
        oooo.kkk..
        orrr......
        .rr.......""".split(), {**key(tile='..r.o', gold='.b', ivory='....w'), 'k': INK})
    c.map(7, 15, ['33..', '.33.', '....', '33..', '.33.'], key(gold='...3'))


LARGE = {n: lambda c, draw=globals()[n]: (draw(c), bare(c)) for n in SMALL}  # each its own function, by its name
