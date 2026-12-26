"""The blades, by our own hand: swords, daggers, axes and hammers (icons.py packs them). All lie on the diagonal, the point
or the head at the upper left. The light falls on the side that looks up and right; the other is the dark one. A sword is
told by its guard, its width and its metal, a dagger by its blade, an axe or a hammer by its head."""
import numpy as np
from kit import C, move, poly


def T(**ramps):
    """The letters of a map: T(dml=('iron', 2)) gives d iron 2, m iron 3, l iron 4."""
    return {ch: C(ramp, first + i) for letters, (ramp, first) in ramps.items() for i, ch in enumerate(letters)}


def small(rows, **ramps):
    """14 x 14, a letter a pixel."""
    return lambda c: c.map(1, 1, rows, T(**ramps))


# The large ones: canvas pixels, 1 to 26. `s` counts the steps along the diagonal from the upper left corner (0 to 50), `d`
# those across it, above 0 on the lit side: a straight edge there is a clean stair.
def slant(c, f):
    for y in range(1, 27):
        for x in range(1, 27):
            v = f(x + y - 2, x - y)
            if v is not None:
                c.dot(x, y, v)


def blade(c, tip, root, wide, point, tones, fuller=None):
    """Steel from `tip` to `root`, `wide` steps on each side (a number, or what gives it for an `s`); `tones`: the dark edge, the
    dark side, the lit side, the lit edge. `fuller`: from, to, half its width, and its three tones from the dark side up."""
    def f(s, d):
        w = min(wide(s) if callable(wide) else wide, (s - tip) * point)
        if s == tip + 1 and d == 1:
            return tones[3]
        if not tip <= s <= root or abs(d) > w:
            return None
        if fuller and fuller[0] + abs(d) <= s <= fuller[1] - abs(d) and abs(d) <= fuller[2]:
            return fuller[3][(d > 0) - (d < 0) + 1]
        return tones[3] if d > w - 1 else tones[2] if d >= 0 else tones[0] if d < 1 - w else tones[1]
    slant(c, f)


def bar(c, s0, s1, reach, tones):
    """What crosses the diagonal: a guard, a collar. `tones` from the side of the point to the side of the hand."""
    slant(c, lambda s, d: tones[s - s0] if s0 <= s <= s1 and abs(d) <= reach else None)


def grip(c, s0, s1, wide, ramp, first, turn=3):
    """What the hand holds, its strap wound every `turn` rows."""
    slant(c, lambda s, d: None if not s0 <= s <= s1 or abs(d) > wide else C(ramp, first + (d > -wide + 1) + (d > wide - 2) - (((s - d) // 2) % turn == 0)))


def form(c, m, ramp, mid, up=1, down=1):
    """A thing in the round: its upper left edge a tone lighter, its lower right one a tone darker."""
    c.fill(m, ramp, mid + up * (m & ~move(m, 1, 1)).astype(int) - down * (m & ~move(m, -1, -1) & move(m, 1, 1)).astype(int))


def disc(x, y, r):
    yy, xx = np.mgrid[0:28, 0:28]
    return ((xx - x) ** 2 + (yy - y) ** 2 <= r * r + .3) & (np.minimum(xx, yy) > 0) & (np.maximum(xx, yy) < 27)


def tube(points, r0, r1=None):
    """The mask of a bent thing: through `points`, as thick as r0 at its start and r1 at its end."""
    r1 = r0 if r1 is None else r1
    m, n = np.zeros((28, 28), bool), len(points) - 1
    for i in range(n * 12 + 1):
        t = min(i / 12, n - 1e-6)
        (ax, ay), (bx, by) = points[int(t)], points[int(t) + 1]
        m |= disc(ax + (bx - ax) * (t % 1), ay + (by - ay) * (t % 1), r0 + (r1 - r0) * t / n)
    return m


def shape(*pts):
    return poly(28, 28, pts)


def across(*pts):
    """A shape by its (s, d) corners."""
    return poly(28, 28, [(1 + (s + d) / 2, 1 + (s - d) / 2) for s, d in pts])


def flip(points):
    """The same on the other side of the diagonal."""
    return [(y, x) for x, y in points]


def chip(c, *cells):
    for x, y in cells:
        c.c[y, x] = -1


def dots(c, code, *cells):
    for x, y in cells:
        c.dot(x, y, code)


SMALL = {
    'rusty_sword': small([
        '..............',
        '...f..........',
        '..cef.........',
        '..bcef........',
        '...bce........',
        '....bcef......',
        '.....bcef..tT.',
        '......bcetT...',
        '.......bctT...',
        '........tTK...',
        '.......t.jkK..',
        '.........wjkK.',
        '........ww.jpP',
        '.......w....pp'], bcef=('rust', 2), tT=('tarnish', 1), jkK=('cocoa', 1), w=('tan', 3), pP=('tarnish', 2)),
    'iron_sword': small([
        'lw............',
        '.lw...........',
        '.dlw..........',
        '..dflw........',
        '...dflw.......',
        '....dflw......',
        '.....dflw..hL.',
        '......dflwhL..',
        '.......dfhL...',
        '........ghS...',
        '.......gGrsS..',
        '......gG..rsS.',
        '......g....hLH',
        '............Gh'], dlw=('iron', 3), f=('iron', 1), gGhLH=('iron', 0), rsS=('boot', 1)),
    'obsidian_blade': small([
        'V.............',
        '.VV...........',
        '.jVV..........',
        '..jvwV........',
        '..kjvwV.......',
        '...kjvw.......',
        '...kkjjv......',
        '....kkjVVV....',
        '.....kkjVVV...',
        '.....k.kjVv...',
        '.......kkjj...',
        '.........kbB..',
        '..........abB.',
        '...........ab.'], kj=('gloom', 1), vV=('lilac', 1), w=('hoar', 5), abB=('umber', 1)),
    'dragonbane': small([
        'ef............',
        '.ef...........',
        '.cef..........',
        '..caef.....o..',
        '...caef....oI.',
        '....caef....I.',
        '.....caef..oI.',
        '......caeoI...',
        '.......cagI...',
        '.......ogGK...',
        '.......II.kK..',
        '...oo.oI..jkK.',
        '....III.....pP',
        '............pp'], ce=('ember', 2), f=('red', 4), a=('ember', 0), iIo=('ivory', 1), gG=('gilt', 2), jkK=('blackiron', 1), pP=('gilt', 2)),
    'lamplit_blade': small([
        'Yw............',
        '.Yw...........',
        '.yYw..........',
        '..dyYw........',
        '...dyYw.......',
        '....dyYw......',
        '.....dyYw..GG.',
        '......dyYwG..G',
        '.......dyG...G',
        '........GgS...',
        '...G...GrsS...',
        '...G..G..rsS..',
        '....GG....rnYn',
        '............nn'], dw=('iron', 2), yY=('flame', 2), gG=('gilt', 1), rsS=('madder', 1), n=('gilt', 2)),
    'warden_longsword': small([
        'lw............',
        '.lw...........',
        '.dlw..........',
        '..dlw.........',
        '...dlw.....gG.',
        '....dlw...gG..',
        '.....dlw.gG...',
        '......dlgG....',
        '.......gGS....',
        '......gGsS....',
        '.....gG.rsS...',
        '....gG...rsS..',
        '....g.....rsS.',
        '...........rPp'], dlw=('frost', 3), gG=('slate', 1), rsS=('woad', 0), pP=('slate', 2)),
    'knights_broadsword': small([
        'lw............',
        '.lww..........',
        '.mfllw........',
        '.dmfllw.......',
        '..dmfllw...G..',
        '...dmfllw..GG.',
        '....dmfllwgG..',
        '.....dmflGG...',
        '......dmGG....',
        '.......gGrs...',
        '......gG.rNN..',
        '....GgG..NnnN.',
        '.....G...NnnN.',
        '..........NN..'], dmlw=('silver', 1), f=('silver', 1), gG=('keep', 2), rs=('wine', 1), nN=('gilt', 1)),
    'supper_sword': small([
        '.ww...........',
        'mllw..........',
        'dmllw.........',
        '.dmllw........',
        '..dmllw.......',
        '...dmllw......',
        '....dmllw.....',
        '.....dmll.....',
        '......dmggG...',
        '.......dgGrp..',
        '.....rprghHr..',
        '....rp...hhHo.',
        '..........hhHo',
        '...........hh.'], dmlw=('moult', 2), gG=('gilt', 1), r=('red', 2), p=('plaster', 4), hHo=('ivory', 1)),
    'worn_dagger': small([
        '..............',
        '.ew...........',
        '.dew..........',
        '.cdew.........',
        '..cde.........',
        '..bcdew.......',
        '...bcdee..G...',
        '....bcdewgG...',
        '.....bcdgG....',
        '......bgGtT...',
        '.....gG.stT...',
        '.....g...rstT.',
        '..........stT.',
        '...........r..'], bcdew=('cinders', 2), gG=('rust', 1), rstT=('tan', 0)),
    'shadow_dagger': small([
        'h.............',
        '.vh...........',
        '.jvh..........',
        '..jkvh........',
        '..jjkvh.......',
        '...jjkvh......',
        '...jjjkvvh....',
        '.....jjkvh....',
        '.......jjvh...',
        '.........bB...',
        '..........grR.',
        '..........r..R',
        '..........r..R',
        '...........rr.'], kjvh=('gloom', 1), bB=('jet', 2), g=('jet', 2), rR=('regal', 3)),
    'moonsteel_dagger': small([
        'lw............',
        '.lw...........',
        '.dlw..........',
        '..dlw.........',
        '...dlw....o...',
        '....dlw...oo..',
        '.....dlw..oo..',
        '......dlwnoo..',
        '.......dnoo...',
        '.......nnobB..',
        '....nnnno.abB.',
        '.....nnn...abB',
        '............ap',
        '..............'], dlw=('hoar', 3), no=('ivory', 2), abB=('woad', 0), p=('silver', 3)),
    'wyrmfang_dagger': small([
        '..............',
        '..eeff........',
        'fedddeef......',
        '.ccdddeef.....',
        '...ccddeef....',
        '....bcdddef...',
        '.....bcddeef..',
        '.....bbcddef..',
        '......bbcdde..',
        '.......bbgGG..',
        '........gGsS..',
        '..........rsS.',
        '...........rsS',
        '............r.'], bcdef=('tile', 1), gG=('ivory', 1), rsS=('umber', 0)),
    'tidecutter': small([
        'w.............',
        '.ew...........',
        '.dew..........',
        '.cdew.........',
        '..cdew........',
        '..bcdeww......',
        '...bcddew.....',
        '....bcdde.sS..',
        '.....bcdrsS...',
        '.......rsSO...',
        '......rs.oOO..',
        '......s..ooOO.',
        '...........ooO',
        '...........noo'], bcde=('water', 2), w=('mist', 4), rsS=('coral', 2), noO=('plaster', 2)),
    'stalker_knife': small([
        '..w...........',
        '..lw..........',
        '...lw.........',
        '....lw........',
        'bB..mlw.......',
        'abB..mlw......',
        '.abB..mlw.....',
        '..abB..mlw....',
        '...abB..mg....',
        '....abB.gkK...',
        '.....atT.jkK..',
        '......tT..jkK.',
        '...........jkK',
        '............jj'], mlw=('frost', 3), abB=('cocoa', 1), tT=('chestnut', 3), g=('gilt', 2), jkK=('jet', 1)),
    'thursday_billhook': small([
        '....ll........',
        '...lmml.......',
        '..lmmmml......',
        '.lmmmmmml.....',
        'lmww.dmmml....',
        'lw....wmmml...',
        'w.....wmmml...',
        '.......wmmml..',
        '.......wdmml..',
        '........wdmgG.',
        '..........gkK.',
        '..........jkK.',
        '...........jkK',
        '............GG'], dmlw=('linen', 1), gG=('moss', 2), jkK=('timber', 2)),
    'war_hammer': small([
        '......ll......',
        '.hH..lmml.....',
        '.jhHlmmmml....',
        '..jbBmmmmmd...',
        '..lbbBmmmdd...',
        '.lmmbnBmdd....',
        'lmmmmbbBd.....',
        'lmmmmmdbk.....',
        '.lmmmdd.hH....',
        '..lmdd..jhH...',
        '...dd....jhH..',
        '..........jhH.',
        '...........jhH',
        '............jh'], dml=('iron', 2), bB=('iron', 1), n=('gilt', 3), k=('iron', 0), jhH=('timber', 1)),
    'mossback_maul': small([
        '...gG.........',
        '..gGGgmm......',
        '.gGGgmmmd.....',
        'gGgmmlmmdd....',
        'gmmmllmmdd....',
        '.mmlldmddr....',
        'dmmmddddrRh...',
        '.dmmdddrRhH...',
        '..dddd.rjhhH..',
        '.........jhhH.',
        '..........jhhH',
        '...........jhh',
        '............jj',
        '..............'], dml=('boulder', 1), gG=('moss', 3), rR=('canvas', 3), jhH=('timber', 1)),
    'steel_axe': small([
        '...hH.........',
        '..mhHH........',
        '.lmmhhH.......',
        'lmmmmmhhH.....',
        'wlmmmmdhhH....',
        'wlmmmmd.hhH...',
        'wwlmmd...hhH..',
        '.wlmd.....hhH.',
        '.wwl......hhH.',
        '..ww.......hhH',
        '...........hhH',
        '............hh',
        '..............',
        '..............'], dmlw=('slate', 2), hH=('timber', 3)),
    'beast_cleaver': small([
        '.....i........',
        '...iIIh.......',
        '.oIIIIIh......',
        'ooIIIIIIh.....',
        '.oIIIIIIhf....',
        '.oIIIIIhfF....',
        'ooIIIIhfFFf...',
        '..oIIhfFFhH...',
        '.ooIh.fF.jhH..',
        '..oo......jhH.',
        '...........jhH',
        '............jh',
        '..............',
        '..............'], hiIo=('ivory', 0), fF=('hide', 1), jhH=('timber', 1)),
    'blackiron_axe': small([
        '........cc....',
        '.hH...mmmmc...',
        '.jhHmmbb..mc..',
        '..jhmb.....c..',
        '.bmmmmH.......',
        'cmmmmbhH......',
        'cCmmb.jhH.....',
        'cCmmb..jhH....',
        '.cCmb...jhH...',
        '..cc.....jhH..',
        '..........jhH.',
        '...........jhH',
        '............jh',
        '..............'], bm=('blackiron', 1), cC=('frost', 3), jhH=('oak', 1)),
    'ashsteel_greataxe': small([
        '.......cc.....',
        '.hH...cmmc....',
        '.jhH..mmmmc...',
        '..jhHdmmmmc...',
        '...jhHdmmmc...',
        '....jhHdmc....',
        '.cmmdjhH......',
        'cmmmmdjhH.....',
        'cmmmmd.jhH....',
        '.cmmmd..jhH...',
        '..cccd...jhH..',
        '..........jhH.',
        '...........jhH',
        '............jh'], dm=('ash', 1), c=('oldgold', 4), jhH=('timber', 1)),
    'keepsake_hammer': small([
        '..............',
        '..............',
        '......lm......',
        '....lmmd......',
        '...lmmd.......',
        '..lmmmd.......',
        '.lmmmdhH......',
        '.mmmd.jhH.....',
        '..dd...jhH....',
        '........jhH...',
        '.........jk...',
        '..........kk..',
        '..............',
        '..............'], dml=('iron', 1), jhH=('timber', 2), k=('soot', 1)),
}


def rusty_sword(c):
    blade(c, 6, 34, 3, 9, [C('rust', t) for t in (2, 3, 4, 5)], (13, 28, 1, [C('rust', t) for t in (3, 2, 2)]))
    chip(c, (4, 4), (5, 4), (4, 5), (5, 5), (6, 5), (5, 6), (3, 5), (12, 9), (13, 10), (16, 13), (10, 13))
    dots(c, C('rust', 2), (9, 7), (10, 8), (10, 7), (14, 12), (15, 12), (15, 13), (14, 16), (13, 15), (6, 8), (7, 9))
    dots(c, C('iron', 3), (11, 9), (11, 10), (12, 10), (12, 11), (17, 15), (17, 16))
    dots(c, C('iron', 2), (9, 11), (10, 12), (10, 11))
    form(c, tube([(18, 18), (22, 14), (24, 13)], 1.2, 1), 'tarnish', 2)
    form(c, tube([(18, 18), (15, 21)], 1.2), 'tarnish', 2)
    grip(c, 37, 45, 2, 'cocoa', 1)
    form(c, tube([(20, 22), (18, 23), (17, 25), (15, 26)], .8, .5), 'tan', 3, 0)
    form(c, disc(24, 24, 1.6), 'tarnish', 3)


def iron_sword(c):
    blade(c, 0, 34, 3, .5, [C('iron', t) for t in (2, 3, 4, 5)], (8, 28, 1, [C('iron', t) for t in (3, 1, 2)]))
    bar(c, 33, 36, 11, [C('iron', t) for t in (3, 2, 1, 1)])
    form(c, disc(24, 13, 1.3) | disc(13, 24, 1.3), 'iron', 2)
    grip(c, 37, 45, 2, 'boot', 2)
    form(c, disc(24, 24, 2), 'iron', 2)
    c.dot(23, 23, C('iron', 5))


def obsidian_blade(c):
    glass = shape((1, 1), (5, 3), (8, 4), (10, 7), (13, 8), (15, 11), (18, 13), (19, 16), (20, 19), (18, 20), (15, 18), (12, 17), (10, 14), (7, 12), (6, 9), (3, 6))
    c.fill(glass, 'gloom', 1)
    c.fill(shape((1, 1), (8, 4), (10, 7), (7, 7)) & glass, 'lilac', 2)
    c.fill(shape((7, 7), (10, 7), (15, 11), (12, 12)) & glass, 'lilac', 1)
    c.fill(shape((12, 12), (15, 11), (19, 16), (19, 19)) & glass, 'lilac', 2)
    c.fill(shape((1, 1), (7, 7), (12, 12), (7, 12), (5, 8)) & glass, 'gloom', 2)
    c.fill(shape((9, 13), (12, 12), (16, 16), (12, 17)) & glass, 'gloom', 0)
    c.line(4, 3, 9, 8, C('hoar', 5))
    grip(c, 35, 48, 2, 'umber', 2)
    form(c, across((34, -5), (34, 5), (37, 4), (37, -4)), 'hide', 4)


def dragonbane(c):
    blade(c, 0, 34, 3, .5, [C('ember', 1), C('ember', 2), C('ember', 3), C('red', 4)], (7, 31, 1, [C('ember', 1), C('ember', 0), C('ember', 0)]))
    horn = [(19, 17), (22, 15), (24, 11), (23, 7), (20, 5)]
    for arm in (horn, flip(horn)):
        form(c, tube(arm, 1.6, .6), 'ivory', 2)
    dots(c, C('ivory', 0), (22, 14), (23, 15), (23, 11), (24, 11), (14, 22), (15, 23), (11, 23), (11, 24))
    grip(c, 36, 45, 2, 'blackiron', 2)
    form(c, disc(18, 18, 2), 'gilt', 2)
    dots(c, C('red', 2), (18, 18), (19, 18), (18, 19))
    c.dot(18, 18, C('red', 4))
    form(c, disc(24, 24, 2), 'gilt', 2)


def lamplit_blade(c):
    blade(c, 0, 34, 3, .5, [C('iron', t) for t in (2, 2, 4, 5)], (5, 32, 1, [C('flame', t) for t in (2, 3, 4)]))
    form(c, tube([(18, 18), (22, 14), (25, 13), (26, 16), (24, 18), (23, 16)], 1, .6), 'gilt', 2)
    form(c, tube([(18, 18), (14, 22), (11, 23), (10, 20), (12, 18), (13, 20)], 1, .6), 'gilt', 2)
    grip(c, 36, 44, 2, 'madder', 2)
    form(c, disc(24, 24, 2.2), 'gilt', 2)
    dots(c, C('flame', 4), (24, 24), (23, 24), (24, 23))


def warden_longsword(c):
    blade(c, 0, 31, 2, .4, [C('frost', 2), C('frost', 3), C('frost', 4), C('frost', 5)])
    for x, y in ((6, 6), (12, 12)):  # where the broken blades were made one
        for i, (dx, dy) in enumerate(((1, -1), (0, 0), (1, 0), (0, 1), (-1, 1))):
            c.dot(x + dx, y + dy, C('slate', 2 + (i < 2)))
    bar(c, 31, 33, 13, [C('slate', t) for t in (3, 2, 1)])
    grip(c, 34, 47, 2, 'woad', 1)
    form(c, disc(25, 25, 1.4), 'slate', 3)


def knights_broadsword(c):
    blade(c, 0, 33, 5, .7, [C('silver', t) for t in (1, 2, 3, 4)], (9, 29, 1, [C('silver', t) for t in (2, 1, 1)]))
    horn = [(18, 18), (22, 15), (24, 11), (24, 8)]
    for arm in (horn, flip(horn)):
        form(c, tube(arm, 1.2, .8), 'keep', 3)
    form(c, disc(24, 8, 1.3) | disc(8, 24, 1.3), 'keep', 3)
    grip(c, 36, 42, 2, 'wine', 1)
    form(c, disc(23, 23, 3), 'gilt', 2)
    form(c, disc(23, 23, 1), 'gilt', 1, -1, -1)


def supper_sword(c):
    blade(c, 2, 33, 4, 9, [C('moult', t) for t in (2, 3, 4, 5)])
    chip(c, (3, 1), (1, 3), (2, 2), (4, 1), (1, 4), (3, 2), (2, 3))
    dots(c, C('moult', 5), (5, 2), (4, 3), (5, 1))
    dots(c, C('moult', 2), (15, 14), (16, 14), (15, 16), (17, 16))
    form(c, tube([(19, 19), (22, 23), (24, 25)], 1.8, 2.2), 'ivory', 2)
    dots(c, C('gilt', 1), (20, 20), (22, 22), (23, 24))
    bar(c, 33, 36, 4, [C('gilt', t) for t in (3, 2, 2, 1)])
    cloth = tube([(20, 17), (17, 20)], 1.4) | shape((15, 20), (18, 21), (15, 25), (11, 26), (12, 23)) | shape((20, 15), (22, 17), (25, 17), (24, 14))
    yy, xx = np.mgrid[0:28, 0:28]
    check = (xx // 2 + yy // 2) % 2
    c.fill(cloth, 'plaster', 4)
    c.fill(cloth & (check == 1), 'madder', 2)
    c.shade(cloth & ~move(cloth, -1, -1) & (yy > 19), -1)


def worn_dagger(c):
    blade(c, 8, 32, lambda s: 1 + (s - 8) * .19, 9, [C('cinders', t) for t in (2, 3, 4, 5)])
    chip(c, (12, 9), (13, 10), (10, 13), (17, 13))
    dots(c, C('cinders', 2), (12, 10), (13, 11), (16, 13), (11, 11), (12, 12), (13, 13), (14, 14))
    bar(c, 32, 35, 9, [C('rust', t) for t in (3, 2, 2, 1)])
    form(c, tube([(19, 19), (24, 24)], 2.1, 2.3), 'tan', 2)
    slant(c, lambda s, d: C('tan', 1) if 36 <= s <= 47 and abs(d) <= 4 and (s - d) % 6 == 0 and c.a[(s - d) // 2 + 1, (s + d) // 2 + 1] else None)
    form(c, tube([(21, 23), (19, 25), (17, 25)], .7, .5), 'tan', 3, 0)


def shadow_dagger(c):
    blade(c, 0, 33, lambda s: 5 if s < 20 else max(1, 5 - (s - 20) * .34), .3, [C('gloom', 2), C('gloom', 1), C('gloom', 3), C('lilac', 2)], (12, 28, 0, [C('ink', 0)] * 3))
    grip(c, 33, 41, 1.5, 'jet', 2)
    form(c, disc(23.5, 23.5, 3.2) & ~disc(23.5, 23.5, 1.5), 'regal', 3)


def moonsteel_dagger(c):
    blade(c, 0, 31, 2, .3, [C('hoar', 1), C('hoar', 2), C('hoar', 4), C('hoar', 5)])
    moon = disc(16, 16, 7.2) & ~disc(12.7, 12.7, 7.6)
    form(c, moon, 'ivory', 3)
    dots(c, C('ivory', 1), (18, 20), (19, 20), (21, 16))
    grip(c, 36, 45, 1.5, 'woad', 1)
    form(c, disc(24.5, 24.5, 1.6), 'silver', 3)


def wyrmfang_dagger(c):
    fang = shape((1, 5), (4, 3), (9, 2), (14, 4), (18, 7), (20, 11), (21, 16), (19, 19), (16, 19), (13, 17), (11, 13), (8, 9), (5, 7), (2, 6))
    form(c, fang, 'tile', 4)
    inner = fang & ~move(fang, 3, -2)
    c.fill(inner, 'tile', 5)
    for a, b in (((9, 2), (7, 9)), ((14, 4), (10, 12)), ((18, 7), (12, 16)), ((20, 12), (15, 19))):
        mask = np.zeros((28, 28), bool)
        for i in range(25):
            t = i / 24
            mask |= disc(a[0] + (b[0] - a[0]) * t + 2 * t * (1 - t) * 3, a[1] + (b[1] - a[1]) * t + 2 * t * (1 - t) * 3, .3)
        c.fill(mask & fang, 'tile', 3)
    form(c, tube([(19, 19), (25, 25)], 2, 1.6), 'umber', 1)
    form(c, across((34, -6), (34, 6), (38, 5), (38, -5)), 'ivory', 2)


def tidecutter(c):
    blade(c, 0, 32, lambda s: 5 - abs(s - 21) * .07, .32, [C('water', t) for t in (2, 3, 4, 5)])
    slant(c, lambda s, d: C('water', 5) if d == 0 and 8 < s < 26 else C('mist', 4) if d == 3 and 14 < s < 22 else None)
    shell = disc(19, 19, 6.2) & across((20, -20), (20, 20), (38, 6), (38, -6))
    form(c, shell, 'coral', 3)
    for x, y in ((21, 13), (18, 14), (14, 18), (13, 21)):
        c.line(20, 20, x, y, C('coral', 2))
    form(c, shell & ~move(shell, 1, 1), 'coral', 4, 0, 0)
    for x, y, r in ((21, 21, 2.3), (23.6, 23.6, 1.9), (25.6, 25.6, 1)):
        form(c, disc(x, y, r), 'plaster', 3)


def stalker_knife(c):
    slant(c, lambda s, d: None if not 5 <= s <= 32 or not 4 - min(3, (s - 5) * .5) <= d <= 7 - max(0, 16 - s) * .2 else C('frost', 5 if d > 5 else 4 if d > 3 else 3))
    form(c, across((31, 0), (31, 6), (33, 6), (33, 0)), 'gilt', 2)
    slant(c, lambda s, d: C('jet', 1 + (d > 2) + (d > 4)) if 34 <= s <= 46 and 1 <= d <= 6 else None)
    sheath = across((10, -10), (12, -12), (33, -12), (33, -5), (12, -7))
    form(c, sheath, 'cocoa', 2)
    slant(c, lambda s, d: C('chestnut', 4) if d == -10 and 13 < s < 30 and s % 4 == 0 else None)
    form(c, across((30, -13), (30, -4), (34, -4), (34, -13)), 'chestnut', 3)


def thursday_billhook(c):
    steel = shape((6, 2), (9, 1), (12, 2), (15, 5), (17, 9), (19, 14), (20, 18), (18, 20), (15, 18), (12, 14), (10, 10), (7, 8), (4, 9), (2, 13), (1, 12), (1, 8), (3, 4))
    form(c, steel, 'linen', 3)
    edge = steel & ~move(steel, 2, -1) & move(steel, -1, 1)
    form(c, tube([(20, 20), (24, 24), (25, 25)], 2, 2.2), 'timber', 3)
    form(c, across((35, -5), (35, 5), (38, 5), (38, -5)), 'moss', 3)


def war_hammer(c):
    form(c, tube([(3, 3), (25, 25)], 1.5), 'timber', 3)
    head = across((9, -9), (9, 9), (15, 15), (22, 15), (24, 13), (24, -13), (22, -15), (15, -15))
    form(c, head, 'iron', 3)
    slant(c, lambda s, d: C('iron', 1 + (s < 11) - (s > 22)) if 9 <= s <= 24 and abs(d) <= 3 else None)
    form(c, disc(9, 9, 1.4), 'gilt', 2)


def mossback_maul(c):
    form(c, tube([(13, 13), (19, 18), (25, 25)], 1.8, 1.8), 'timber', 2)
    rock = shape((5, 2), (10, 1), (14, 3), (17, 6), (17, 11), (15, 14), (11, 17), (6, 16), (2, 13), (1, 8), (2, 4))
    form(c, rock, 'boulder', 3)
    c.fill(shape((17, 6), (17, 11), (15, 14), (11, 17), (6, 16), (10, 12), (13, 9)) & rock, 'boulder', 2)
    moss = shape((5, 2), (10, 1), (14, 3), (12, 5), (9, 5), (7, 8), (4, 8), (3, 11), (1, 8), (2, 4))
    form(c, moss, 'moss', 3)


def steel_axe(c):
    form(c, tube([(7, 2), (14, 9), (20, 16), (23, 21), (24, 25)], 1.4, 1.8), 'timber', 3)
    bit = shape((10, 4), (5, 4), (1, 7), (1, 11), (2, 14), (4, 17), (7, 19), (8, 15), (9, 12), (13, 9))
    form(c, bit, 'slate', 3)
    c.fill(bit & ~move(bit, 2, -1), 'slate', 4)
    c.fill(bit & ~move(bit, 1, 0), 'slate', 5)


def beast_cleaver(c):
    form(c, tube([(10, 10), (25, 25)], 1.6), 'timber', 2)
    horn = shape((9, 1), (12, 4), (16, 9), (12, 14), (10, 18), (7, 21), (7, 17), (3, 17), (5, 13), (1, 11), (4, 8), (2, 5), (7, 4))
    form(c, horn, 'ivory', 2)
    form(c, tube([(16, 9), (10, 16)], 2.4), 'hide', 2)


def blackiron_axe(c):
    form(c, tube([(4, 4), (25, 25)], 1.5), 'oak', 2)
    form(c, tube([(10, 9), (14, 5), (19, 4), (23, 6), (25, 10)], 2, .5), 'blackiron', 2)
    bit = shape((11, 7), (7, 7), (1, 10), (1, 14), (3, 18), (7, 20), (8, 16), (12, 12))
    form(c, bit, 'blackiron', 2)
    c.fill(bit & ~move(bit, 1, -1) & shape((1, 9), (1, 20), (8, 20), (3, 11)), 'frost', 4)


def ashsteel_greataxe(c):
    form(c, tube([(4, 4), (25, 25)], 1.4), 'timber', 2)
    right = shape((14, 1), (17, 1), (21, 4), (24, 8), (25, 12), (20, 12), (15, 13), (12, 10), (14, 6))
    for bit in (right, right.T):
        form(c, bit, 'ash', 2)
        c.fill(bit & shape(*((14, 1), (17, 1), (21, 4), (24, 8), (25, 12)) if bit is right else ((1, 14), (1, 17), (4, 21), (8, 24), (12, 25))), 'oldgold', 4)
    form(c, across((20, -4), (20, 4), (27, 4), (27, -4)), 'blackiron', 2)


def keepsake_hammer(c):
    form(c, tube([(10, 10), (23, 22)], 1.4), 'timber', 3)
    form(c, tube([(20, 19), (23, 22)], 1.4), 'soot', 1)
    form(c, across((14, -12), (14, 2), (18, 11), (20, 11), (22, 2), (22, -12)), 'iron', 2)


LARGE = {n: globals()[n] for n in SMALL}
