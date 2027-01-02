"""The Frostgate under its lights (scripts/features/frostvale): the drivers' great tent, its dog, and the rope whose rags say which
way the wind blows. python -B frostvale.py [folder] packs assets/world/frostvale.png, _lit.png and .json."""
import sys
import tents
from places_snow_road import *
from tents import BURNS, Fold, Tent, area, round_, slices, stroke, thread

KW, KH, KG = 142, 122, 110     # the great tent's canvas, and its ground
tents.W, tents.H, tents.G = KW, KH, KG
YY, XX = tents.YY, tents.XX = np.mgrid[0:KH, 0:KW]


# ------------------------------------------------------------------ the camp

def crease(pts, wide, high):
    """A Fold along a long hide, its line fine enough to run clean from the crown to the ground."""
    f = Fold(pts, wide, high)
    f.line = tents.smooth(pts, False, 70)
    t = np.linspace(0, 1, len(f.line))
    f.wide, f.much = np.interp(t, np.linspace(0, 1, len(wide)), wide), np.clip((1 - t) / .25, 0, 1)
    return f


CANDLE = ['.y.', '.Y.', '.w.', 'www', 'kkk']


def kota():
    """Nine drivers sleep in it, round one candle. The hides are from nine winters, and no two of them agree."""
    s = Tent()
    c, top = s.c, (76, 30)
    for x, y, t in ((61, 15, 2), (70, 9, 3), (84, 10, 2), (93, 16, 2), (76, 5, 3), (65, 11, 3), (89, 12, 3)):   # the poles, crossed and bound
        s.solid(stroke([(76 - (x - 76) * .35, 42), (x, y)], 1.25, .9), 'umber', t)
    body = area((70, 27, 1), (82, 27, 1), (93, 50), (109, 78), (130, 102, 1), (118, 106.4), (100, 109.4), (76, 110.4), (50, 109.6), (32, 107), (18, 103, 1), (42, 78), (60, 50))
    ridges = [crease([(75, 28), (75 + (x - 75) * .42, 62), (x, 108)], (1.2, 3.4, 6.4), .62) for x in (22, 42, 84, 104, 126)]
    hollows = [crease([(76, 30), (76 + (x - 76) * .4, 64), (x, 108)], (1, 3, 5), -.34) for x in (31, 94, 115)]
    s.sheet(body, 'hide', round_(body, 76, .95, .34), ridges + hollows, lit='gold', seed=7, wear=(.012, 12, 20))
    wide = slices(body, 76, 9, .3)
    course = (YY > 53 + 3.2 * np.cos((XX - 76) / 22.)).astype(int) + (YY > 80 + 4.2 * np.cos((XX - 76) / 36.))
    for odd, ramp, by in (((course == 0), 'cocoa', 0), ((course == 1) & np.isin(wide, (1, 5)), 'chestnut', 0), ((course == 1) & (wide == 3), 'moult', -1),
                          ((course == 2) & np.isin(wide, (0, 4, 7)), 'chestnut', 0), ((course == 2) & np.isin(wide, (2, 6)), 'moult', -1)):
        s.stripes(body, odd, ramp, 'gold', by)
    for k in (1, 2):                                          # each course hangs over the one under it, sewn with gut
        edge = body & (course == k) & ~move(course == k, 0, 1)
        s.shade(edge, -2); s.shade(move(edge, 0, 1) & body, -1)
        c.fill(move(edge, 0, -1) & body & (XX % 5 == k), 'moult', 4)
    for n in range(8):
        seam = body & (wide == n) & move(wide == n + 1, -1, 0) & (course > 0)
        s.shade(seam & (YY % 4 > 0), -1)
    s.patch(area((96, 62, 1), (104, 61, 1), (106, 71, 1), (98, 72, 1)), body, 'woad', -1)
    way = area((60, 56, 1), (65, 78), (68, 110.4, 1), (43, 109, 1), (52, 80))
    s.mouth(way, (57, 96), (90,))
    c.fill(way, 'ink', 0); c.fill(way & (YY > 88 + np.abs(XX - 57) * .6), 'umber', 0)
    # By night the whole of it is lit from low down, in flat steps; the candle stands on a crate.
    low = np.hypot((XX - 58) * 1.5, YY - 100)
    c.glow = np.where(way, RAMP['gold'] * 8 + np.select([low < 8, low < 21, low < 36], [3, 2, 2], 1), c.glow)
    c.rect(53, 102, 62, 108, C('umber', 2)); c.rect(53, 102, 62, 102, C('umber', 3)); c.rect(53, 105, 62, 105, C('umber', 1))
    c.glow[102:109, 53:63] = np.where(np.arange(53, 63) % 9 == 0, C('rust', 2), C('rust', 3)); c.glow[102, 53:63] = C('gold', 3)
    c.map(56, 97, CANDLE, {'y': (C('flame', 2), C('flame', 4)), 'Y': (C('flame', 3), C('flame', 4)), 'w': (C('moult', 4), C('flame', 3)), 'k': (C('umber', 1), C('rust', 2))})
    flap = area((60, 54, 1), (68, 74), (80, 110.6, 1), (67, 111, 1), (63, 82))
    s.sheet(flap, 'moult', (-.35, .1), [Fold([(61, 56), (67, 82), (73, 110)], (1, 2.4, 3.6), .7)], lit='gold', seed=5)
    s.dots(thread((64, 84), (69, 85.4), (72, 84)), C('wine', 3), C('wine', 2))
    hole = area((70, 25, 1), (82, 25, 1), (79, 32), (76, 33.6), (73, 32))
    s.shade(hole, -2)
    for y in (28, 30, 32):                                    # what binds them
        s.dots(thread((70, y), (76, y + 1.6), (82, y)), C(HEMP, 4), C(HEMP, 3), C(HEMP, 2))
    # Snow where the cloth sags on the side it comes from, and banked round its foot.
    for m in (area((66, 36, 1), (71, 34), (69, 46), (62, 56), (52, 70), (47, 73), (52, 62), (59, 48)), area((45, 79, 1), (49, 80), (43, 90), (35, 97), (30, 97), (37, 88)),
              area((86, 44, 1), (90, 46), (93, 55), (90, 54), (87, 49))):
        s.lying(body & m)
    s.lying(area((8, 110, 1), (14, 102), (23, 98.6), (32, 103), (40, 106), (45, 111, 1), (26, 112, 1)))
    s.lying(area((82, 112, 1), (90, 107), (104, 105), (118, 99.4), (128, 98.6), (137, 105), (139, 111, 1), (110, 112.4, 1)))
    c.outline()
    s.glowing((21, 40, 60, 86), 3, .82, (74, 94))
    c.glow = np.where((c.glow // 8 == RAMP['gold']) & (c.glow % 8 > 3) & (s.through >= 0), C('gold', 3), c.glow)
    # Two of them are still up: what the candle makes of them, on the hides.
    for hx, hy, r in ((91, 82, 5), (110, 88, 4.4)):
        who = ellipse(KH, KW, hx, hy, r, r + 1) | ellipse(KH, KW, hx + (hx > 100) * 1, hy + 15, r * 2, 11) & (YY < 106)
        on = who & body & (c.glow >= 0) & (s.through >= 0)
        c.glow = np.where(on, c.glow // 8 * 8 + np.clip(c.glow % 8 - 1, 0, 5), c.glow)
    s.rope((70, 29), (38, 60), (11, 96)); s.peg(11, 96, True)
    s.rope((82, 29), (112, 58), (135, 92)); s.peg(135, 92)
    for x, y, w in ((61, 14, 3), (70, 8, 3), (84, 9, 3), (93, 15, 3)):
        c.rect(x - 1, y - 1, x + w - 2, y - 1, C('snow', 5)); c.dot(x + w - 2, y, C('snow', 3))
    c.c[0] = c.c[-1] = c.c[:, 0] = c.c[:, -1] = -1
    return done(c, 76, door=[56, 108], smoke=[76, 26], crown=[74, 27])


HUSKY = {'a': C('pelt', 1), 'b': C('pelt', 2), 'c': C('pelt', 3), 'd': C('pelt', 4), 'w': C('snow', 4), 'W': C('snow', 5), 's': C('snow', 3), 'S': C('snow', 2), 'e': C('jet', 0), 'n': C('jet', 1),
         'o': C('ice', 3), 'r': C('wine', 3), 'R': C('wine', 1), 'p': C('umber', 2)}
# Her back, which rises as she breathes, then the rest of her, which doesn't.
BACK = ['.....WWWWWWWW......', '...WWWWssWWWsbb....', '..dbbsabbbssbaabb..', '.dbbbbabbbbbbbaabb.', 'dbbbbbbbbbbbbbbaabb']
LIES = ['.dbbbbbbbbbbbbbbbbrRaabbbbaa....', '.cbbbbbbbbbbbbbbbrRabbbwwbba....', 'ccbbbcccbbbbbbbbrRabbbweewwwww..', 'sccbccwwccbbbbbbrRaabwwwwwwwwwn.', 'wsccwwwwwwcbbbbaarRabwwwwwwwwsn.', 'wwsswwwwwwwsaaaaaaRsswwwwwwwws..', '.wwwssswwwwwsssswwwwwwwwwwsss...', '..ssss.ssssssss.sssswwwwss......']
EARS = ['.a....a..', '.ab...ab.', 'abp..abp.', 'abpb.abpb', 'abbbbbbbb']


def husky(i):
    """She pulled all of it up here, and that is the end of the matter. `i`: breathed out, in, and one eye, for whoever it is."""
    c, yy, xx = canvas(44, 32)
    c.map(7, 12, BACK, HUSKY)
    if i == 1:
        c.map(7, 11, BACK, HUSKY); c.map(7, 16, BACK[-1:], HUSKY)
    c.map(6, 17, LIES, HUSKY)
    c.map(25, 12, EARS if i < 2 else [row[1:] + '.' for row in EARS], HUSKY)
    if i == 2:
        c.dot(29, 19, C('ice', 3)); c.dot(30, 19, C('jet', 0)); c.dot(29, 18, C('pelt', 1)); c.dot(30, 18, C('pelt', 1))
    ink(c)
    drift(c, 3, 41, 25, 2)
    c.c[0] = c.c[-1] = c.c[:, 0] = c.c[:, -1] = -1
    return c


ROPE = (134, 76)
BLOWS = 6
# Each rag: how far along the rope, its dye, how wide, how long, its tone.
RAGS = ((9, 'wine', 5, 11, 3), (20, 'canvas', 4, 8, 4), (31, 'woad', 5, 12, 2), (43, 'amber', 4, 9, 3), (54, 'canvas', 5, 12, 4), (66, 'wine', 4, 9, 3), (77, 'moss', 5, 11, 3), (88, 'canvas', 4, 8, 4),
        (99, 'woad', 5, 10, 2), (109, 'wine', 5, 12, 3), (118, 'amber', 4, 9, 3))


def flags(i):
    """Everybody who got over the pass has tied something to it. Nobody has had to ask which way the wind blows since."""
    w, h = ROPE
    c, rags = Cel(w, h), Cel(w, h)
    line = slack(3, 51, 128, 3, 9)
    for k, (at, ramp, wide, long, t) in enumerate(RAGS):
        x, y = min(line, key=lambda p: abs(p[0] - at))
        one, beat = Cel(w, h), 2 * np.pi * i / BLOWS + k * 1.9
        for j in range(long):
            on = (j + 1) / long
            x_ = x + round(5.6 * on ** 1.15 + 1.5 * on * np.sin(beat - j * .55))
            y_ = y + 1 + round(j * (.9 - .12 * on) + .8 * on * np.cos(beat - j * .4))
            for n in range(wide):
                if j < long - 1 - (n * (1 + k % 2) + k) % 3:
                    fold = np.sin(beat - j * .55 + n * .8)
                    one.dot(x_ + n, y_, C(ramp, t + (fold > .55) - (fold < -.5) - (n == wide - 1)))
        ink(one); rags.put(one, 0, 0)
    c.put(rags, 0, 0)
    rope(c, line, 1, 4)
    for x, y in line[::1]:
        if c.c[min(y + 1, h - 1), x] < 0:
            c.dot(x, y + 1, INK)
    c.c[0] = c.c[-1] = c.c[:, 0] = c.c[:, -1] = -1
    return c


def pole():
    """What its other end is made fast to: a fir with everything taken off it but the last arm's length."""
    c, yy, xx = canvas(34, 92)
    g, x = 86, 15
    lay(c, lambda n: rod(n, [(x, g), (x + .6, 54), (x - .4, 24)], 1.5, 'umber', 3))
    for y, way, long in ((48, 1, 3), (60, -1, 3), (71, 1, 2)):
        lay(c, lambda n: n.line(x, y, x + way * (long + 1), y - 2, C('umber', 2)))
    def tuft_(n):                                             # its head, left on for luck
        for k, (y, wide) in enumerate(((15, 1.2), (18, 3.4), (22, 5.2), (26, 6.6))):
            m = poly(c.h, c.w, [(x - wide - .5, y + 5), (x, y - 1), (x + wide, y + 5), (x + wide * .3, y + 3.6), (x - wide * .4, y + 4.4)])
            n.fill(m, 'deep', np.where(xx < x, 2, 1)); n.fill(m & ~move(m, 0, 1) & (xx < x + 2), 'snow', 5); n.fill(m & move(m & ~move(m, 0, 1), 0, 1) & (xx < x + 1), 'snow', 3)
    lay(c, tuft_)
    for y in (34, 36):
        c.rect(x - 2, y, x + 2, y, C(HEMP, 4)); c.dot(x + 2, y, C(HEMP, 2)); c.rect(x - 2, y + 1, x + 2, y + 1, C(HEMP, 1))
    drift(c, x - 9, x + 10, g, 6)
    c.c[g + 1:] = -1
    return stand(c, x, [1, 1], soil='snow', tie=[x + 1, 35])


def pieces():
    flown = done([flags(i) for i in range(BLOWS)], 3, tie=[3, 51])
    return {'kota': kota(), 'husky': done([husky(i) for i in range(3)], 21), 'flags': flown, 'pole': pole()}


if __name__ == '__main__':
    out = pieces()
    print(len(out), 'pieces')
    pack('frostvale', out, sys.argv[1] if len(sys.argv) > 1 else WORLD, 1024, year=())
