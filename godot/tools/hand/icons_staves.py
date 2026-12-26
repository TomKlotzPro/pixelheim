"""The bows, the staves, the wands and a few odd things, by our own hand (icons.py packs them). A bow lies strung on the
diagonal, its belly to the upper left, and is told by its limbs; a staff or a wand by its head, at the upper left."""
from icons_blades import across, bar, chip, disc, dots, flip, form, grip, pole, shape, slant, small, tube
from icons_flasks import bare, petals
from icons_food import curve
from things_shapes import *


def limb(half, r0, r1):
    """One arm of a bow through the points of `half`, from the grip out."""
    return tube(curve(*half)[::6], r0, r1)


def string(c, x, y, ramp='canvas', tone=3):
    """From the upper nock to the lower one, one pixel wide and whole."""
    c.line(x, y, y, x, C(ramp, tone))


def wound(c, m, s0, s1, *tones):
    """A strap round what `m` holds, from `s0` to `s1` steps away from the middle of a bow (on both sides, or on one: below 0)."""
    slant(c, lambda s, d: tones[(d - s0) // 2 % len(tones)] if s0 <= d <= s1 and m[1 + (s - d) // 2, 1 + (s + d) // 2] else None)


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
        '..edccccbb..s.',
        '...ccbba...s..',
        '..ccba....s...',
        '..cba....s....',
        '.dcb....s.....',
        'fecb...s......',
        'f.cb..s.......',
        '..cb.s........',
        '..bbs.........',
        '...s..........',
        '..............'], abc=('chestnut', 1), de=('leaf', 3), f=('leaf', 5), s=('canvas', 3)),
    'thornwood_bow': small([
        '....t...t.....',
        '.t..hh..hhhmm.',
        '..h..hhhmmmd..',
        '...hhhmmd..s..',
        'th.hrrd...s...',
        '.hhrrd...s....',
        '..hmd...s.....',
        '..hm...s......',
        'thmm..s.......',
        '.hm..s........',
        '.hm.s.........',
        '.mds..........',
        '.m............',
        '..............'], dmht=('hide', 2), r=('linen', 4), s=('canvas', 3)),
    'windrunner_bow': small([
        '.........rr.n.',
        '.....ggg...rn.',
        '....gyyygg.nn.',
        '....gy..yggn..',
        '..ggoo....s...',
        '.gyyo....s....',
        '.gy.....s.....',
        '.gy....s......',
        '..gy..s.......',
        '..gg.s........',
        '...gs.........',
        '..nn..........',
        'nnn...........',
        '..............'], oyg=('gilt', 1), n=('ivory', 2), r=('red', 2), s=('canvas', 3)),
    'apprentice_staff': small([
        'ww............',
        'wBww....hH....',
        '.BBww...mhH...',
        '.bBBww...mh...',
        '..bBBw...mh...',
        '..dbBB..mhh...',
        '...dbs.mhhH...',
        '......ssmhH...',
        '.hH..smsmhH...',
        '..mhhhmmsmhH..',
        '...mmmhm.mhH..',
        '.....mm...mhH.',
        '...........mhH',
        '............mh'], mhH=('timber', 2), dbB=('blue', 0), w=('blue', 3), s=('canvas', 4)),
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
        '.Vww.Vw.......',
        '.uVwwVu.......',
        '..uVwwVu......',
        '...uVwwu.K....',
        '.VVuuVwwukK...',
        'wVuuuuVwukK...',
        '...uuuuukkK...',
        '......kkkgG...',
        '.....KKKgkkK..',
        '.........kkkK.',
        '..........kkkK',
        '...........kkk'], uV=('umbra', 2), w=('umbra', 4), kK=('blackiron', 2), gG=('gilt', 2)),
    'rime_staff': small([
        '....w.........',
        '...iww..w.....',
        '.w.iwi.iww....',
        '.iwibiiww.....',
        '..iwboibi.....',
        '.wwiiobiww....',
        'wwibbwibbiw...',
        '...iw.wib.....',
        '...w...wbpP...',
        '........bopP..',
        '.........oopP.',
        '..........oopP',
        '...........oop',
        '............oo'], bi=('ice', 2), w=('ice', 5), opP=('snow', 2)),
    'briarwood_staff': small([
        '....t.........',
        '....bBBb..t...',
        '..tBb..bBb....',
        '..Bb.pP.bB....',
        '.tb.pPPp.bb...',
        '.Bb.oPp.bBt...',
        '.bB..opbBb....',
        '..bBb.bBb.....',
        '...tbBbbhH....',
        '.....tb.mhH...',
        '.........mhH..',
        '..........mhH.',
        '...........mhH',
        '............mh'], bB=('oak', 2), t=('oak', 4), op=('petal', 1), P=('petal', 3), mhH=('oak', 2)),
    'emberheart_staff': small([
        '.i............',
        'iIii..........',
        '.iiyyi........',
        '.iyiYyii......',
        '..yYiYyoi.....',
        '..iyYiYoi.....',
        '..iiyYioiI....',
        '...ioooiiI....',
        '....iiiikkK...',
        '......IIkkrR..',
        '.........krrR.',
        '..........qrrR',
        '...........qrr',
        '............qr'], iI=('iron', 2), kK=('blackiron', 2), oyY=('flame', 1), qrR=('oxblood', 1)),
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
        '.........ww...',
        '..........wl..',
        '....PPo...wl..',
        '...PPooo..wlm.',
        '...PoooqgwwlM.',
        'w...oooqgwllm.',
        'ww...qqglwllM.',
        '.ww...ggwllm..',
        '..wwwwwwllmgG.',
        '...lllllllMgbB',
        '.....mmMmM.abB',
        '............ab'], Mdml=('silver', 0), w=('silver', 4), qoP=('hoar', 1), gG=('silver', 1), abB=('woad', 0)),
    'emberwood_staff': small([
        '........y.....',
        'yy.....yor....',
        '.yoy...yor....',
        '..yooy.yor....',
        '..ryooyyor....',
        '...ryoooork.ff',
        '....ryoorhhef.',
        'yyyyyroorhhe..',
        '.roooohhhhH...',
        '...rrrkhhhhH..',
        '....eehhmhhH..',
        '...ee...mhhhH.',
        '.........mhhhH',
        '..........mhhh'], mhH=('timber', 2), k=('timber', 1), ro=('ember', 3), y=('ember', 5), ef=('leaf', 4)),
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
        '...hllh.......',
        '..laaaah......',
        '.laaabbmh.....',
        '.laabbbmh.....',
        '.habbbcmk.....',
        '.lmbbcmmk.....',
        'lh.mmmkkhh....',
        '.....kk.mhh...',
        '.........wWW..',
        '.........vwWW.',
        '..........vwWW',
        '...........vwh',
        '............mh',
        '...........hh.'], akmhl=('blackiron', 0), bc=('blackiron', 2), vwW=('canvas', 2)),
    'lighthouse_lens': small([
        '...gGGGGgg....',
        '..Gwwiigggg...',
        '.Gwiicccigbg..',
        '.Gwicwwcigbg..',
        'Gwicwwiicigbg.',
        'Gwicwiiicigbg.',
        'Gwiciiiicigbg.',
        'Gwiciiiicigbg.',
        'Gwiciiiicigbg.',
        '.Gwiciicigbg..',
        '.Gwiiccwigbg..',
        '..Gwiiwigbg...',
        '...gggggbb....',
        '..............'], bgG=('gilt', 1), ci=('ice', 2), w=('ice', 5)),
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
    """Four cuts on the upper limb for the family, a green one for the goblins."""
    half = [(6, 6), (8.5, 4), (13, 3), (18, 3), (23, 4)]
    string(c, 24, 5)
    m = limb(half, 1.8, .9) | limb(flip(half), 1.8, .9)
    form(c, m, 'timber', 3)
    wound(c, m, -5, 5, C('oxblood', 3), C('oxblood', 2))
    for d in (13, -14):
        wound(c, m, d, d + 1, C('canvas', 4))
    dots(c, C('timber', 1), (13, 3), (15, 3), (17, 3))
    dots(c, C('leaf', 4), (19, 3))


def longbow(c):
    """Yew: the pale sapwood to the front, the red heart to the archer."""
    half = [(8, 8), (11, 5.5), (15.5, 3.2), (20, 1.9), (25, 1.4)]
    string(c, 26, 2)
    m = limb(half, 1.7, .7) | limb(flip(half), 1.7, .7)
    form(c, m, 'timber', 3)
    c.fill(m & ~move(m, 1, 1), 'thatch', 4)
    wound(c, m, -5, 5, C('oxblood', 3), C('oxblood', 2))


def gale_longbow(c):
    wing = shape((9, 9), (9, 6), (11, 3), (14, 1), (25, 1), (21, 3), (18, 4), (15, 6), (13, 8), (11, 11))
    string(c, 26, 2, 'soul', 2)
    for m in (wing, wing.T):
        form(c, m, 'hoar', 3)
    slant(c, lambda s, d: C('woad', 1 + (d % 4 < 2)) if abs(d) <= 4 and 15 <= s <= 21 else None)


def deeproot_bow(c):
    string(c, 25, 4)
    m = limb([(7, 7), (9.5, 5), (13, 4), (18, 4), (24, 3)], 1.9, .8) | limb([(7, 7), (5, 9.5), (4, 13), (4, 18), (3, 24)], 1.9, .8)
    form(c, m, 'chestnut', 2)


def thornwood_bow(c):
    string(c, 25, 3)
    m = tube([(7, 7), (11, 4), (18, 4), (25, 2)], 1.8, .8) | tube([(7, 7), (4, 11), (4, 18), (2, 25)], 1.8, .8)
    form(c, m, 'hide', 3)


def windrunner_bow(c):
    string(c, 23, 5)
    half = [(9.5, 9.5), (10, 5.5), (13.5, 3.2), (18.5, 4.2), (22, 5), (24.5, 3), (24.5, 1.2)]
    m = limb(half, 1.7, .8) | limb(flip(half), 1.7, .8)
    form(c, m, 'gilt', 2)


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
    c.fill((t >= 0) & (np.abs(d) <= half + .1), ramp, np.select([d > half * .3, d > -half * .4], tones[:2], tones[2]))


def apprentice_staff(c):
    """A split ash pole, a splinter of blue stone, and a good deal of string."""
    haft(c, 14, 'timber', 3)
    arm = [(15, 15), (18, 12.5), (18.4, 9), (16.5, 5)]
    for way in (arm, flip(arm)):
        bent(c, way, 1.8, .8, 'timber', 3)
    lay(c, crystal, (15.5, 15.5), (1.5, 1.5), 4, 'blue', (3, 2, 1))
    c.line(4, 3, 8, 7, C('blue', 4))
    cord = across((26, -5), (26, 5), (33, 4), (33, -4))
    slant(c, lambda s, d: C('canvas', 4 - (s + (d > 0)) % 3) if 27 <= s <= 33 and abs(d) <= 4 else None)
    lay(c, bent, [(18, 16), (21, 13.5), (23, 15), (22, 17)], .6, .5, 'canvas', 3)


def arch_staff(c):
    """An eye-cut stone. It is only the cut."""
    haft(c, 13, 'regal', 3)
    w = lambda d, half, long: half * (1 - (d / long) ** 2)
    slant(c, lambda s, d: None if abs(d) > 17 or not 14 + w(d, 6, 16) < s <= 15 + w(d, 9.5, 18) else C('gilt', 3 if s < 16 + w(d, 6, 16) else 2 if d > -8 else 1))
    slant(c, lambda s, d: None if abs(d) > 15 or abs(s - 13) > w(d, 7.4, 15.5) else
          C('votive', 3) if s - 13 < -w(d, 4.6, 12) else C('votive', 1) if s - 13 > w(d, 4.6, 12) else C('votive', 2))
    form(c, disc(7.5, 7.5, 1.9), 'gloom', 1, 0, 0)
    dots(c, C('votive', 4), (7, 6), (6, 7), (7, 7))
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
    bar(c, 30, 34, 4, [C('gilt', t) for t in (4, 3, 2, 3, 1)])


def rime_staff(c):
    """A lily that froze open; the cold has gone down the wood."""
    haft(c, 15, 'snow', 4)
    for s in (36, 42, 47):
        slant(c, lambda a, d: C('snow', 2) if a == s and d < 2 or a == s + 1 and d < 0 and abs(d) < 3 else None)
    for far, angles, tones in ((10, (0, 60, 120, 180, 240, 300), (3, 2, 1)), (10.6, (30, 90, 150, 210, 270, 330), (5, 4, 2))):
        for a in angles[::1 if far > 10 else 2]:
            pass
    for far, angles, tones in ((10.4, (15, 135, 255), (3, 2, 1)), (11, (75, 195, 315), (5, 4, 2))):
        for a in angles:
            lay(c, petals, 11, 11, [(a, far, 3.3, .45)], 'ice', tones, line=('ice', 0))
    form(c, disc(11, 11, 1.4), 'ice', 3, 2, 1)


def briarwood_staff(c):
    """It went round the crystal twice and has not let go."""
    haft(c, 16, 'oak', 3, 1.6)
    crystal(c, (15, 15), (4.5, 4.5), 4, 'petal', (3, 2, 1))
    loop = [(17, 17), (18.5, 12), (16, 6), (10.5, 3), (5, 3.6), (2.6, 7)]
    for way in (loop, flip(loop)):
        lay(c, bent, way, 1.7, .8, 'oak', 3)
    lay(c, bent, [(17, 8.5), (12, 12), (6, 16.5)], .9, .8, 'oak', 3)


def emberheart_staff(c):
    """An iron cage for it, and wool for the hands."""
    haft(c, 16, 'oxblood', 2)
    w = lambda s: 9.6 * np.sqrt(max(0, 1 - ((s - 15.5) / 13) ** 2))
    slant(c, lambda s, d: None if abs(d) > w(s) else C('flame', 3 if abs(d) + abs(s - 16) < 5 else 2 if abs(d) * 1.2 + abs(s - 16) < 9 else 1))
    slant(c, lambda s, d: C('iron', 3 if d > 0 else 2) if abs(d) <= w(s) and (abs(d) > w(s) - 2.2 or abs(abs(d) - w(s) * .3) < .9) else None)
    form(c, disc(2.6, 2.6, 1.6), 'iron', 3)
    bar(c, 26, 29, 5, [C('iron', t) for t in (4, 3, 2, 1)])


def quitters_staff(c):
    """She left it in the reeds. Somebody has moved in."""
    bent(c, [(25, 25), (20.5, 20.5), (17.5, 16), (17.5, 9), (13, 4), (7.5, 3), (3.3, 7), (3.6, 13), (7.5, 16)], 1.8, 1.1, 'moss', 3)
    lay(c, Cel.map, 6, 8, """
        ..ee....
        .ekeff..
        effffff.
        yyffffee
        .yefeffe
        .dd.dddd""".split(), key(leaf='...defy'))


def moon_wand(c):
    haft(c, 17, 'woad', 2, 2)
    moon = disc(10.2, 10.2, 9.2) & ~disc(6.6, 6.6, 7.6)
    form(c, moon, 'silver', 3)
    lay(c, ball, 10, 10, 2.6, 2.6, 'hoar', (5, 4, 3, 2))
    bar(c, 33, 35, 5, [C('silver', t) for t in (4, 2, 1)])
    form(c, disc(24.6, 24.6, 1.8), 'silver', 3)


def emberwood_staff(c):
    haft(c, 14, 'timber', 3, 2)
    lay(c, crystal, (15, 14), (13, 1), 2.6, 'ember', (5, 4, 3), line=('ember', 1))
    lay(c, crystal, (14, 15), (1, 13), 2.6, 'ember', (5, 4, 3), line=('ember', 1))
    lay(c, crystal, (16, 16), (2.5, 2.5), 3.4, 'ember', (5, 4, 3), line=('ember', 1))
    for way in ([(17, 17), (18, 13), (16.5, 9.5)], [(17, 17), (13, 18), (9.5, 16.5)], [(17, 17), (14, 13.5), (11.5, 12)]):
        lay(c, bent, way, 1.6, .7, 'timber', 3, line=('timber', 1))


def stormglass_wand(c):
    """Rain at the bottom of it, today."""
    slant(c, lambda s, d: None if not 2 <= s <= 33 or abs(d) > 6 or s < 3 + abs(d) * .8 else C('ice', 5 if d > 4 else 4 if d > 3 else 2 if d < -4 else 3))
    slant(c, lambda s, d: C('slate', 1 + (d > 0) + (d > 2)) if 6 <= s <= 15 + (d % 4 > 1) * 2 and abs(d) <= 4 else None)
    c.map(7, 7, ['.yY..', '..yY.', '.yyYY', '...yY', '....y'], key(flame='..Yy'))
    bar(c, 0, 4, 4, [C('gilt', t) for t in (3, 3, 3, 2, 1)])
    bar(c, 32, 35, 6, [C('gilt', t) for t in (4, 3, 2, 1)])
    grip(c, 36, 46, 4, 'woad', 0)
    bar(c, 46, 50, 4, [C('gilt', t) for t in (3, 3, 2, 1, 1)])


LARGE = {n: lambda c, draw=globals()[n]: (draw(c), bare(c)) for n in SMALL if n in globals()}
