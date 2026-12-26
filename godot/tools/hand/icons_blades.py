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
FRAME = np.pad(np.ones((26, 26), bool), 1)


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
    """A thing in the round: its upper left edge a tone lighter, its lower right one a tone darker; no pixel by a corner alone."""
    m = m & (move(m, 1, 0) | move(m, -1, 0) | move(m, 0, 1) | move(m, 0, -1))
    c.fill(m, ramp, mid + up * (m & ~move(m, 1, 1)).astype(int) - down * (m & ~move(m, -1, -1) & move(m, 1, 1)).astype(int))


def pole(c, m, ramp, mid):
    """A long thing that lies on the diagonal: its upper right side lit, its lower left one dark."""
    c.fill(m, ramp, mid + (m & ~move(m, -1, 1)).astype(int) - (m & ~move(m, 1, -1)).astype(int))


def disc(x, y, r):
    yy, xx = np.mgrid[0:28, 0:28]
    return ((xx - x) ** 2 + (yy - y) ** 2 <= r * r + .3) & FRAME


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
    return poly(28, 28, pts) & FRAME


def across(*pts):
    """A shape by its (s, d) corners."""
    return shape(*((1 + (s + d) / 2, 1 + (s - d) / 2) for s, d in pts))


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
        'ww............',
        '.ww...........',
        '.mww..........',
        '..mmww........',
        '...mmww.......',
        '....mmww......',
        '.....mmwl..hL.',
        '......mmllhL..',
        '.......mmhL...',
        '........ghS...',
        '.......gGrsS..',
        '......gG..rsS.',
        '......g....hLH',
        '............Gh'], mlw=('iron', 3), gGhLH=('iron', 0), rsS=('boot', 1)),
    'obsidian_blade': small([
        'V.............',
        '.wV...........',
        '.jwV..........',
        '..jwVV........',
        '..jjwvv.......',
        '..kjjvv.......',
        '...kjjvVV.....',
        '....kkjVVV....',
        '....kkkjVVVV..',
        '.....kkkjjj...',
        '.....kk.kbB...',
        '.........abB..',
        '..........bBab',
        '...........ab.'], kj=('gloom', 1), vV=('lilac', 1), w=('hoar', 5), abB=('umber', 1)),
    'dragonbane': small([
        'ef............',
        '.ef...........',
        '.cef..........',
        '..caaf.....o..',
        '...caaf....oI.',
        '....caaf....I.',
        '.....caaf..oI.',
        '......caaoI...',
        '.......cagI...',
        '.......ogGK...',
        '.......II.kK..',
        '...oo.oI..jkK.',
        '....III.....pP',
        '............pp'], ce=('ember', 3), f=('red', 4), a=('ember', 1), iIo=('ivory', 1), gG=('gilt', 2), jkK=('blackiron', 1), pP=('gilt', 2)),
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
        'ww............',
        '.www..........',
        '.mmwww........',
        '.mmffww.......',
        '..mmffww...G..',
        '...mmffww..GG.',
        '....mmffwwgG..',
        '.....mmffGG...',
        '......mmGG....',
        '.......gGrs...',
        '......gG.rNN..',
        '....GgG..NnnN.',
        '.....G...NnnN.',
        '..........NN..'], fmlw=('silver', 1), gG=('keep', 2), rs=('wine', 1), nN=('gilt', 1)),
    'supper_sword': small([
        '.ww...........',
        'mllw..........',
        'dmllw.........',
        '.dmllw........',
        '..dmllw.......',
        '...dmllw..pp..',
        '....dmllwprp..',
        '.....dmlppr...',
        '......dppp....',
        '.....pppgGo...',
        '....pppq.hHo..',
        '....rrrr..hHo.',
        '....pppq...hHo',
        '............hh'], dmlw=('moult', 2), gG=('gilt', 1), r=('red', 2), qp=('plaster', 3), hHo=('hide', 2)),
    'worn_dagger': small([
        '..............',
        '.ew...........',
        '.dew..........',
        '.cdew.........',
        '..cdew........',
        '...cde........',
        '....cdew..G...',
        '...bccdewgG...',
        '...bbccdgG....',
        '....bbbgGtT...',
        '.....gG.stT...',
        '.....g...rstT.',
        '..........stT.',
        '...........r..'], bcdew=('cinders', 2), gG=('rust', 1), rstT=('tan', 0)),
    'shadow_dagger': small([
        'h.............',
        '.vh...........',
        '.jvh..........',
        '.jjkvh........',
        '..jjkvvh......',
        '..jjjkvvh.....',
        '...jjjkvh.....',
        '.....jjkvh....',
        '.......jjv....',
        '.........bB...',
        '..........rRR.',
        '..........r..R',
        '..........r..R',
        '...........rr.'], kjvh=('gloom', 1), bB=('jet', 2), rR=('regal', 3)),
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
        '.dddcc........',
        'fedddccb......',
        'ffedddccb.....',
        '...ffedccb....',
        '.....fedccb...',
        '......fedccb..',
        '.......fedcb..',
        '.......ffdcb..',
        '........fdcb..',
        '........iIoo..',
        '.........IiosS',
        '...........rsS',
        '............rr'], bcde=('tile', 2), f=('tile', 6), iIo=('ivory', 1), rsS=('umber', 0)),
    'tidecutter': small([
        'w.............',
        '.ew...........',
        '.dew..........',
        '.cdew.........',
        '..cdew........',
        '..bcdew.......',
        '...bcdew..SS..',
        '....bcdTSrSS..',
        '.....bcSSrS...',
        '......brrRR...',
        '......SSSRPP..',
        '......SS..Pon.',
        '...........nPo',
        '............on'], bcde=('water', 2), w=('mist', 4), rRST=('copper', 2), no=('plaster', 2), P=('plaster', 5)),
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
        '...lll........',
        '.llmmmm.......',
        '.lmmmmmm......',
        'llmmmmmmm.....',
        'lmmmwwmmmd....',
        'lmmw..wmmmd...',
        'www....wmmd...',
        'w......wmmmd..',
        '........wmmd..',
        '........wwgGg.',
        '.........GgkK.',
        '..........jkK.',
        '...........jkK',
        '............jj'], dmlw=('linen', 1), gG=('moss', 2), jkK=('timber', 2)),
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
        '..GGGGGg......',
        '.gGGGGggmmmm..',
        '.GGGgGgmmmmm..',
        'gGGgGgllmmmd..',
        'GGgggllmmmd...',
        'GggllllmmmD...',
        'gllllllmmD....',
        'lllllmmmdrR...',
        'llllmmmdrRhH..',
        '.llmmmdD.jhhH.',
        '..mmdD....jhhH',
        '...........jhh',
        '............jj',
        '..............'], Ddml=('boulder', 0), gG=('moss', 2), rR=('canvas', 3), jhH=('timber', 1)),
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
        '..............',
        '..hh..........',
        '..IhH.........',
        '.oIIhH........',
        '.oIIIhH.......',
        'ooIIIIhH......',
        'o.oIIIIhH.....',
        '..ooIIIIfF....',
        '.ooIIIIffFF...',
        '.o.ooIIfFFf...',
        '...ooIIf.jH...',
        '...o.oo...jH..',
        '.....o.....jH.',
        '............jj'], Io=('ivory', 2), hH=('hide', 3), fF=('cocoa', 2), jH=('timber', 2)),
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
        '......ccc.....',
        '.hH....mcc....',
        '.jhH...mmcc...',
        '..jhH..mmmcc..',
        '...jhH.dmmmcc.',
        '....jhbbdmmmcc',
        'c....bbb.ddmmc',
        'cmmdbbjhH....c',
        'ccmmdd.jhH....',
        '.ccmmdd.jhH...',
        '..ccmmd..jhH..',
        '...ccmm...jhH.',
        '....ccm....jhH',
        '.....ccc....jj'], dm=('ash', 1), c=('oldgold', 4), b=('blackiron', 2), jhH=('timber', 1)),
    'keepsake_hammer': small([
        '..............',
        '......ll......',
        '..hH.lmmd.....',
        '..jhlmmmd.....',
        '...lmmmd......',
        '..lmmmd.......',
        '.lmmmdhH......',
        'lmmmdjhH......',
        '.mmd..jhH.....',
        '..d....jhH....',
        '........jkK...',
        '.........kkK..',
        '..........kk..',
        '..............'], dml=('iron', 1), jhH=('timber', 2), kK=('soot', 1)),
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
    blade(c, 0, 34, 3, .5, [C('iron', t) for t in (2, 3, 4, 5)], (8, 28, 1, [C('iron', t) for t in (3, 1, 1)]))
    bar(c, 33, 36, 11, [C('iron', t) for t in (3, 2, 1, 1)])
    form(c, disc(24, 13, 1.3) | disc(13, 24, 1.3), 'iron', 2)
    grip(c, 37, 45, 2, 'boot', 2)
    form(c, disc(24, 24, 2.2), 'iron', 2)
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
    horn = [(19, 17), (22, 15), (24, 11), (23, 8), (20, 5)]
    for arm in (horn, flip(horn)):
        m = tube(arm, 1.4, .6)
        form(c, m, 'ivory', 2)
        for ring in ([(22, 13), (24, 15)], [(22, 10), (26, 11)], [(22, 7), (25, 6)]):
            c.fill(m & tube(ring if arm is horn else flip(ring), .1), 'ivory', 0)
    grip(c, 36, 45, 2, 'blackiron', 2)
    form(c, disc(18, 18, 2), 'gilt', 2)
    dots(c, C('red', 2), (18, 18), (19, 18), (18, 19))
    c.dot(18, 18, C('red', 4))
    form(c, disc(24, 24, 2.2), 'gilt', 2)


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
    form(c, disc(23.5, 23.5, 2.7), 'gilt', 2)
    form(c, disc(23.5, 23.5, .6), 'gilt', 0, 0, 0)


def supper_sword(c):
    blade(c, 3, 33, lambda s: 4 if s > 6 else s - 2, 9, [C('moult', t) for t in (2, 3, 4, 5)])
    pole(c, tube([(19, 19), (22, 23), (24, 25)], 1.8, 2.2), 'hide', 3)
    dots(c, C('hide', 1), (21, 21), (22, 21), (21, 23), (22, 23))
    dots(c, C('gilt', 3), (23, 24), (24, 24))
    bar(c, 33, 36, 4, [C('gilt', t) for t in (3, 2, 2, 1)])
    c.map(12, 13, [  # its napkin, knotted there
        '.........ww..',
        '........wrww.',
        '.......wwrwv.',
        '......wwwrv..',
        '.....wwwvv...',
        '....vwwwv....',
        '...wwvvv.....',
        '..wwwvwv.....',
        '..wwvwwv.....',
        '.wwwvwwv.....',
        '.rrrsrrs.....',
        '.wwwvwwv.....',
        '.rrrsrrs.....',
        '..wwvwv......'], T(vw=('plaster', 3), sr=('red', 1)))


def worn_dagger(c):
    # the stone has eaten its edge hollow; only the heel is as wide as it was
    steel = across((6, 0), (10, 3), (14, 4), (31, 4), (31, -7), (28, -7), (24, -3), (18, -2), (12, -2))
    c.fill(steel, 'cinders', 3)
    slant(c, lambda s, d: None if not steel[1 + (s - d) // 2, 1 + (s + d) // 2] else C('cinders', 5) if d > 2 else C('cinders', 4) if d > 0 else None)
    c.fill(steel & ~move(steel, 1, -1), 'cinders', 2)
    chip(c, (13, 9), (14, 10))
    dots(c, C('cinders', 2), (13, 10), (13, 11), (14, 11), (9, 7), (10, 8))
    bar(c, 31, 34, 9, [C('rust', t) for t in (3, 2, 2, 1)])
    grip(c, 35, 44, 2, 'tan', 2, 3)
    form(c, disc(23.5, 23.5, 2.7), 'rust', 2)


def shadow_dagger(c):
    blade(c, 0, 33, lambda s: 5 if s < 20 else max(1, 5 - (s - 20) * .34), .3, [C('gloom', 2), C('gloom', 1), C('gloom', 3), C('lilac', 2)], (12, 28, 0, [C('ink', 0)] * 3))
    grip(c, 33, 41, 1.5, 'jet', 2)
    form(c, disc(23.5, 23.5, 3.2) & ~disc(23.5, 23.5, 1.5), 'regal', 3)


def moonsteel_dagger(c):
    blade(c, 0, 34, 2, .3, [C('hoar', 1), C('hoar', 2), C('hoar', 4), C('hoar', 5)])
    moon = disc(15.5, 15.5, 7.4) & ~disc(12.6, 12.6, 6.9) & across((14, -30), (14, 30), (50, 30), (50, -30))
    form(c, moon, 'ivory', 3)
    dots(c, C('ivory', 1), (18, 21), (19, 21), (22, 16), (22, 17))
    dots(c, C('ivory', 2), (20, 19), (15, 22), (20, 20))
    grip(c, 40, 46, 1.5, 'woad', 1)
    form(c, disc(25, 25, 1.6), 'silver', 3)


def wyrmfang_dagger(c):
    fang = shape((1, 5), (5, 2), (10, 2), (15, 4), (19, 8), (21, 12), (21, 17), (19, 20), (16, 19), (14, 16), (12, 12), (9, 9), (5, 7), (2, 7))
    form(c, fang, 'tile', 3)
    c.fill(fang & ~move(fang, 2, -1), 'tile', 5)  # the edge, honed
    c.fill(fang & move(fang, 2, -1) & ~move(fang, 4, -3), 'tile', 4)
    c.fill(fang & ~move(fang, -2, 1) & move(fang, 1, 1), 'tile', 2)
    for rib in ([(15, 7), (18, 11), (19, 15)], [(11, 5), (15, 9), (17, 14)]):
        c.fill(fang & tube(rib, .1), 'tile', 2)
    pole(c, tube([(19, 19), (25, 25)], 2, 1.6), 'umber', 1)
    grip(c, 37, 47, 2, 'umber', 1)
    form(c, across((34, -5), (34, 6), (37, 6), (37, -5)), 'ivory', 2)


def tidecutter(c):
    blade(c, 0, 32, lambda s: 5 - abs(s - 21) * .07, .32, [C('water', t) for t in (2, 3, 4, 5)])
    slant(c, lambda s, d: C('water', 5) if d == 0 and 8 < s < 26 else C('mist', 4) if d == 3 and 14 < s < 22 else None)
    for x in range(9, 24):  # a scallop, open to the point: five ribs from its hinge
        for y in range(9, 24):
            far, turn = np.hypot(x - 20.5, y - 20.5), np.degrees(np.arctan2(y - x, 41 - x - y)) / 27 + 2.5
            if abs(turn - 2.5) < 2.5 and 1 < far < 9.3 - 5 * abs(turn % 1 - .5) ** 2:
                c.dot(x, y, C('copper', 3 if abs(turn % 1 - .5) > .3 else 5 if turn > 3 and far > 5 else 4))
    for x, y, r in ((20.5, 20.5, 2.2), (23.3, 23.3, 1.8), (25.5, 25.5, 1)):
        form(c, disc(x, y, r), 'plaster', 4, 1, 2)


def stalker_knife(c):
    slant(c, lambda s, d: None if not 5 <= s <= 32 or not 5 - min(3, (s - 5) * .4) <= d <= 7 - max(0, 16 - s) * .2 else C('frost', 5 if d > 5 else 4 if d > 3 else 3))
    form(c, across((31, 0), (31, 7), (33, 7), (33, 0)), 'gilt', 2)
    slant(c, lambda s, d: C('jet', 1 + (d > 2) + (d > 4)) if 34 <= s <= 47 and 1 <= d <= 6 else None)
    form(c, across((8, -7), (12, -12), (30, -12), (30, -6), (11, -6)), 'cocoa', 2)
    slant(c, lambda s, d: C('chestnut', 4) if d in (-10, -9) and 13 < s < 27 and (s + d) % 4 < 2 and s % 4 > 1 else None)
    form(c, across((28, -13), (28, -6), (32, -6), (32, -13)), 'chestnut', 3)


def thursday_billhook(c):
    steel = across((35, 2), (27, 6), (17, 7), (9, 7), (3, 2), (5, -4), (9, -9), (14, -14), (17, -11), (16, -7), (19, -5), (23, -4), (28, -4), (35, -3))
    form(c, steel, 'linen', 2)
    c.fill(steel & ~move(steel, 2, -2), 'linen', 4)
    c.fill(steel & ~move(steel, 1, -1), 'linen', 5)
    c.fill(steel & across((1, 0), (9, -9), (13, -14), (12, -9), (6, 1)), 'linen', 3)
    pole(c, tube([(19, 19), (23, 23), (25, 25)], 1.8, 2.3), 'timber', 3)
    form(c, across((34, -4), (34, 4), (37, 4), (37, -4)), 'moss', 3)
    dots(c, C('timber', 1), (21, 20), (22, 21), (23, 22), (24, 23), (22, 23), (23, 24))


def war_hammer(c):
    pole(c, tube([(3, 3), (25, 25)], 1.5), 'timber', 3)
    head = across((9, -9), (9, 9), (15, 15), (22, 15), (24, 13), (24, -13), (22, -15), (15, -15))
    form(c, head, 'iron', 3)
    slant(c, lambda s, d: None if not 9 < s < 24 or not c.a[1 + (s - d) // 2, 1 + (s + d) // 2] else C('iron', 4) if abs(d) in (12, 13) and s < 22 else C('iron', 2) if abs(d) == 11 else None)
    slant(c, lambda s, d: C('iron', 1 + (s < 11) - (s > 22)) if 9 <= s <= 24 and abs(d) <= 3 else None)
    form(c, disc(9, 9, 1.4), 'gilt', 2)
    dots(c, C('iron', 2), (13, 5), (14, 5), (14, 6), (4, 12), (5, 12), (5, 13))
    grip(c, 40, 50, 2, 'boot', 1)


def mossback_maul(c):
    pole(c, tube([(13, 13), (19, 18), (25, 25)], 1.8, 1.8), 'timber', 2)
    rock = shape((4, 1), (11, 1), (17, 3), (18, 8), (15, 12), (12, 16), (7, 18), (2, 16), (1, 11), (2, 5))
    c.fill(rock, 'boulder', 3)
    c.fill(shape((4, 1), (12, 1), (9, 7), (1, 11), (2, 5)) & rock, 'boulder', 4)
    c.fill(shape((17, 3), (18, 8), (15, 12), (12, 16), (7, 18), (10, 13), (13, 8)) & rock, 'boulder', 2)
    c.fill(shape((18, 8), (15, 12), (12, 16), (7, 18), (13, 13)) & rock, 'boulder', 1)
    for crack in ([(9, 8), (7, 11), (8, 14)], [(13, 7), (15, 8)]):
        c.fill(tube(crack, .1) & rock, 'boulder', 1)
    moss = shape((4, 1), (11, 1), (14, 2), (12, 5), (10, 4), (8, 6), (7, 9), (5, 7), (4, 10), (3, 13), (1, 11), (2, 5))
    form(c, moss, 'moss', 3)
    for rope in ([(10, 16), (16, 10)], [(12, 17), (17, 12)]):
        form(c, tube(rope, .7) & (rock | c.a), 'canvas', 3, 1, 1)
    form(c, tube([(18, 17), (20, 18)], .8) & c.a, 'moss', 3)


def steel_axe(c):
    pole(c, tube([(7, 2), (14, 9), (20, 16), (23, 21), (24, 25)], 1.4, 1.8), 'timber', 3)
    dots(c, C('timber', 1), (7, 2), (8, 2), (8, 3))
    bit = shape((10, 4), (5, 4), (1, 7), (1, 11), (2, 14), (4, 17), (7, 19), (8, 15), (9, 12), (13, 9))
    form(c, bit, 'slate', 3)
    c.fill(bit & ~move(bit, 2, -1), 'slate', 4)
    c.fill(bit & ~move(bit, 1, 0), 'slate', 5)


def beast_cleaver(c):
    pole(c, tube([(16, 16), (25, 25)], 1.5, 1.7), 'timber', 2)
    slab = across((5, 5), (31, 5), (32, -6), (30, -9), (28, -15), (23, -9), (21, -15), (16, -9), (14, -14), (9, -9))
    form(c, slab, 'ivory', 2)
    slant(c, lambda s, d: None if not slab[1 + (s - d) // 2, 1 + (s + d) // 2] else C('hide', 4) if d > 3 else C('hide', 3) if d > 0 else C('ivory', 4) if d < -10 else C('ivory', 1) if d < -8 else C('ivory', 3) if d < -4 else None)
    dots(c, C('ink', 0), (7, 6), (8, 6), (7, 7), (8, 7))
    form(c, shape((17, 13), (20, 15), (20, 18), (19, 21), (16, 21), (13, 18), (15, 18), (13, 16), (17, 16)), 'cocoa', 3)


def blackiron_axe(c):
    pole(c, tube([(4, 4), (25, 25)], 1.5), 'oak', 2)
    form(c, tube([(10, 9), (14, 5), (19, 4), (23, 6), (25, 10)], 2, .5), 'blackiron', 2)
    bit = shape((11, 7), (7, 7), (1, 10), (1, 14), (3, 18), (7, 20), (8, 16), (12, 12))
    form(c, bit, 'blackiron', 2)
    edge = shape((1, 9), (1, 20), (8, 20), (3, 11))
    c.fill(bit & ~move(bit, 2, -1) & edge, 'frost', 3)
    c.fill(bit & ~move(bit, 1, 0) & edge, 'frost', 5)
    grip(c, 40, 50, 2, 'jet', 1)


def ashsteel_greataxe(c):
    pole(c, tube([(4, 4), (25, 25)], 1.4), 'timber', 2)
    for side in (1, -1):
        bit = across(*((s, d * side) for s, d in ((20, 2), (18, 8), (12, 11), (14, 15), (19, 17), (24, 18), (29, 17), (34, 15), (36, 11), (30, 8), (28, 2))))
        edge = across(*((s, d * side) for s, d in ((12, 11), (13, 16), (19, 19), (29, 19), (35, 16), (36, 11), (31, 14), (24, 15), (17, 14))))
        form(c, bit, 'ash', 2)
        c.fill(bit & edge, 'oldgold', 4)
        c.fill(bit & edge & ~move(bit, -side, side), 'oldgold', 5)
    form(c, across((20, -4), (20, 4), (28, 4), (28, -4)), 'blackiron', 2)
    grip(c, 40, 50, 2, 'cocoa', 1)


def keepsake_hammer(c):
    pole(c, tube([(5, 5), (22, 22)], 1.4), 'timber', 3)
    pole(c, tube([(18, 18), (22, 22)], 1.4), 'soot', 1)
    form(c, across((13, -13), (12, 12), (22, 13), (23, -13)), 'iron', 2)
    form(c, across((12, -14), (12, -12), (24, -12), (24, -14)), 'iron', 3)
    slant(c, lambda s, d: C('iron', 1) if 15 <= s <= 20 and -9 <= d <= -4 and (d in (-9, -8, -5, -4) or s in (17, 18)) else None)


LARGE = {n: globals()[n] for n in SMALL}
