"""The bows, the staves, the wands and a few odd things, by our own hand (icons.py packs them). A bow lies strung on the
diagonal, its belly to the upper left, and is told by its limbs; a staff or a wand by its head, at the upper left."""
from icons_blades import across, bar, chip, disc, dots, flip, form, grip, pole, shape, slant, small, tube
from icons_food import curve
from kit import *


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
        'bBww...hH.....',
        '.bBww..mhH....',
        '.dbBww..mh....',
        '..dbBw.mhh....',
        '...dbB.mhh....',
        '.hh.ddssmhH...',
        '.mhh.smmhH....',
        '..mmhhsmhH....',
        '...mmmm.mhH...',
        '.........mhH..',
        '..........mhH.',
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
        '.ww..w........',
        '.Vww.wV.......',
        '..VwwwV.......',
        '..uVwwVV.K....',
        '.V.uVwwV.KK...',
        '.uVuvVwV.kK...',
        '..uuuvVwkkK...',
        '....uuvkkkK...',
        '.....KkkkgG...',
        '....KKKKgkkK..',
        '.........kkkK.',
        '..........kkkK',
        '...........kkk'], uv=('umbra', 1), V=('umbra', 3), w=('umbra', 4), kK=('blackiron', 2), gG=('gilt', 2)),
    'rime_staff': small([
        '.......ww.....',
        '.ww...wwi.....',
        '.www..wic.....',
        '..wwi.wic.....',
        '..wwwibic.....',
        '...wwwibc.....',
        '.wwbiwwic.....',
        'wwiibiiccb....',
        'wicccccbbgG...',
        '........gGpP..',
        '.........opP..',
        '..........opP.',
        '...........opP',
        '............op'], bci=('ice', 1), w=('ice', 5), gG=('slate', 2), opP=('snow', 2)),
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
        '.........wl...',
        '...PP....wl...',
        '..PPpp...wl...',
        '..Ppoppl.wlm..',
        '...ppollwllm..',
        'w...pllwllm...',
        'ww...lwllmm...',
        '.wwwwwlllmgG..',
        '..lllllmmddbB.',
        '....mmmm..abB.',
        '...........abB',
        '............ab'], dml=('silver', 1), w=('silver', 4), opP=('hoar', 2), gG=('silver', 1), abB=('woad', 0)),
    'emberwood_staff': small([
        '......y.......',
        '.y....yo......',
        '.yyo..yor.....',
        '..yoo.yor.....',
        '..yooryor.fe..',
        '...yoryorre...',
        'yyy.yorohhe...',
        '.oooorohhH....',
        '..rrrrohhhH...',
        '....fehhhmH...',
        '....e..mhhhH..',
        '........mhhhH.',
        '.........mhhhH',
        '..........mhhh'], mhH=('timber', 2), ro=('ember', 3), y=('flame', 2), ef=('leaf', 4)),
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
        '..lhhhh.......',
        '.lhmmmmh......',
        'lhmaaaamm.....',
        'hmaaaaabmk....',
        'hmaaaabbmk....',
        'hmaaabbcmk....',
        'hmaabbccmk....',
        '.hmmccmmkh....',
        '..kkmmkkmhh...',
        '....kk...wWW..',
        '.........vwWW.',
        '..........vwWW',
        '...........vwW',
        '............vw'], akmhl=('blackiron', 0), bc=('blackiron', 2), vwW=('canvas', 2)),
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
        '..Ssssksssst..',
        '..Sssskssstt..',
        '...Ssssksst...',
        '....Ssskst....',
        '.....Ssst.....',
        '...SSssssttt..',
        '...ssssttttt..'], ts=('stone', 1), S=('stone', 4), k=('ink', 0), ef=('moss', 3), mhH=('oak', 2)),
    'keepsake_pail': small([
        '....kkkkkk....',
        '..kk......kk..',
        '.k..........k.',
        '.iwwwwwwwwwwi.',
        '.hWWWWWWWWWvm.',
        '.hhvvvvvvvvmm.',
        '.IIIIIiiiiiii.',
        '..Hhhmhhhmmm..',
        '..Hhhmhhhmmm..',
        '..Hhhmhhhmmm..',
        '..IIIIiiiiii..',
        '...Hhmhhhmm...',
        '...Hhmhhhmm...',
        '..............'], kiI=('iron', 1), mhH=('oak', 3), v=('plaster', 3), wW=('plaster', 4)),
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


LARGE = {n: globals()[n] for n in SMALL if n in globals()}
