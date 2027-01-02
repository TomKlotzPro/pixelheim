"""The Frostgate under its lights (scripts/features/frostvale): the drivers' great tent, its dog, and the rope whose rags say which
way the wind blows. python -B frostvale.py [folder] packs assets/world/frostvale.png, _lit.png and .json."""
import sys
import tents
from PIL import Image
from kit import DAY
from places_snow_road import *
from places_ways import lump
from places_sights import stones, tapered
from tents import Fold, Tent, area, round_, slices, stroke, thread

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


# ------------------------------------------------------------------ the head of the pass

def icicles(c, day, xs, top, low, high, thick, seed):
    """A tier of the fall: columns from a break of the rock, none as long as the next."""
    g = rng(seed)
    for k in g.permutation(len(xs)):
        y0 = top(xs[k]) + float(g.uniform(-2, 3))
        x, half, tip, lean, vein = float(xs[k]), thick * float(g.uniform(.6, 1.2)), y0 + float(g.uniform(low, high)), float(g.uniform(-1.4, 1.4)), float(g.uniform(-.3, .3))
        end = float(g.uniform(9, 18))
        for y in range(int(y0), int(tip) + 1):
            left, gone = tip - y, y - y0
            wide = half * min(1., (left / end) ** .7 if left < end else 1.) * min(1., np.sqrt((max(gone, 0) + .3) / 4.)) * (1 + .1 * np.sin(y * .2 + k))
            mid = x + lean * gone / max(tip - y0, 1)
            for i in range(int(np.ceil(mid - wide)), int(np.floor(mid + wide)) + 1):
                if 0 <= i < c.w and 0 <= y < c.h:
                    u = (i - mid) / max(wide, 1.)
                    c.dot(i, y, C('ice', int(np.clip(day[y, i] + (1 if gone < 2 + 1.5 * abs(u) or -.95 < u < -.5 else -2 if u > .68 else 0 if abs(u - vein) < .25 else -1), 0, 5))))


# What hangs from each break of it: [west, east, row, the shortest and the longest, how many, how thick], the farthest first.
TIERS = ((74, 126, 16, 46, 72, 12, 4.6), (60, 80, 34, 30, 46, 6, 4.2), (116, 138, 28, 34, 50, 7, 4.2), (80, 112, 50, 32, 44, 8, 4.8), (54, 72, 68, 22, 30, 5, 3.8), (108, 128, 62, 26, 36, 5, 4.4),
         (68, 90, 80, 16, 22, 6, 4.0), (124, 146, 74, 18, 27, 6, 3.8), (92, 112, 84, 14, 18, 5, 4.0))
# The crag it comes down, a stone at a time: [its corners, where its planes meet, how light it is].
CRAG = (([(54, 104), (56, 36), (68, 17), (92, 21), (112, 18), (134, 15), (146, 34), (146, 104)], (96, 30), 1.7),
        ([(26, 104), (24, 54), (34, 34), (50, 20), (66, 15), (74, 30), (68, 62), (64, 104)], (50, 32), 2.9), ([(130, 104), (134, 54), (128, 30), (136, 11), (152, 15), (164, 30), (170, 60), (168, 104)], (142, 24), 2.7),
        ([(4, 104), (4, 86), (12, 68), (24, 58), (38, 64), (46, 84), (44, 104)], (20, 70), 3.), ([(152, 104), (152, 60), (164, 46), (176, 50), (186, 70), (197, 90), (197, 104)], (166, 58), 2.7),
        ([(30, 104), (32, 88), (42, 76), (54, 82), (62, 104)], (41, 84), 3.1), ([(138, 104), (140, 90), (152, 80), (166, 86), (174, 104)], (150, 87), 3.))


def falls():
    """It was on its way down, and something called it. It has not finished turning round."""
    c, yy, xx = canvas(200, 112)
    g = 104
    for k, (pts, heart, base) in enumerate(CRAG):
        one = Cel(c.w, c.h)
        m = lump(one, pts, heart, 'slate', base)
        if k:
            capped(one, m, 9, k, .1)
            r = rng(k)
            x, y = heart[0] + 4, heart[1] + 8
            for j in range(int(r.integers(9, 20))):                                 # what the cold has split
                one.dot(x, y, C('slate', 0)); one.dot(x - 1, y, C('slate', 4))
                y += 1; x += r.random() < .4
        ink(one); c.put(one, 0, 0)
    day = np.clip(np.round(4.3 - (xx - 74) / 34. + (noise(c.h, c.w, 14, 5, 34) - .5) * 1.8), 2, 5).astype(int)
    water = Cel(c.w, c.h)
    for k, (x0, x1, row, low, high, many, thick) in enumerate(TIERS):
        top = lambda x, x0=x0, x1=x1, row=row: row + 2.6 * ((x - (x0 + x1) / 2.) / (x1 - x0) * 2) ** 2 + 2.2 * np.sin(x * .34 + row)
        one = Cel(c.w, c.h)
        xs = np.linspace(x0, x1, many)
        over = np.array([top(x) for x in range(c.w)])[None, :]
        one.fill((xx > x0) & (xx < x1) & (yy > over + 1) & (yy < over + low * .8), 'ice', np.clip(day - 2, 0, 2))
        icicles(one, day, xs, top, low, high, thick, k + 3)
        lies = noise(1, c.w, 7, k + 2)[0][None, :]
        one.fill((xx > x0 - 2) & (xx < x1 + 2) & (yy >= over - 1) & (yy < over + 7 * (lies - .36)) & (yy > 12), 'snow', np.where(yy < over + 1, 5, 4))
        water.fill(grow(one.a) & water.a & ~one.a, 'ice', 1)
        water.put(one, 0, 0)
    for x, y, rx, ry in ((62, g - 1, 11, 6), (138, g, 13, 6), (80, g, 13, 8), (121, g, 14, 7), (101, g + 1, 16, 6)):        # where it struck, and stayed up
        m = ellipse(c.h, c.w, x, y, rx, ry) & (yy <= g + 2)
        d = np.hypot((xx - x + rx * .3) / rx, (yy - y + ry * .5) / ry)
        water.fill(grow(m) & ~m & water.a & (yy < y), 'ice', 1); water.fill(m, 'ice', np.select([d < .45, d < .85, d < 1.2], [5, 4, 3], 2))
    water.c[g + 2:] = -1
    ink(water); c.put(water, 0, 0)
    drift(c, 0, 54, g + 2, 7); drift(c, 146, 199, g + 2, 8)
    c.c[g + 3:] = -1
    c.c[:, 0] = c.c[:, -1] = -1
    return stand(c, 100, [11, 1], soil='snow')


# ------------------------------------------------------------------ the hot water under it

WIDE_SPRING, RIPPLES = (118, 62), 4


def taken(path, box):
    """A piece cut from another of our sheets, in the same paints."""
    a = np.asarray(Image.open(path).convert('RGBA').crop(box)).astype(int)
    c = Cel(a.shape[1], a.shape[0])
    for y, x in zip(*np.nonzero(a[:, :, 3] > 127)):
        c.dot(int(x), int(y), int(np.abs(DAY.astype(int) - a[y, x, :3]).sum(1).argmin()))
    return c


CLOTH = ['.wwwwWww.', 'wwWwwwwws', 'rrrrrrrrR', 'wwwwwwwss']


def bather(c, x, y, i):
    """Up to the neck, its eyes shut, a folded cloth on its head. It was here first."""
    head = taken(WORLD + '/great/yeti.png', (33, 26, 57, 47))
    k = {'H': head.c[12, 7], 'G': head.c[12, 9], 'I': head.c[11, 8], 'K': head.c[12, 13], 'M': head.c[14, 19]}
    head.map(7, 11, ['HGGGGGHGGGGGH', 'HIIIGHKHGIIIH'], k); head.map(7, 16, ['HHHHHHHHHHHHM', 'HGGHIIIIIHGGH'], k)   # its eyes shut, its teeth put away
    c.put(head, x - 12, y - 19 - (i == 1))
    c.map(x - 6, y - 22 - (i == 1), CLOTH, {'w': C('canvas', 5), 'W': C('snow', 5), 's': C('canvas', 3), 'r': C('wine', 3), 'R': C('wine', 2)})


LAMP = (95, 45)                                                                                                    # its lantern's foot, on the stones


def spring(i):
    """Where the cold stops. Nobody has found out what is under it, and the one who might know keeps his eyes shut."""
    w, h = WIDE_SPRING
    c, yy, xx = canvas(w, h)
    cx, cy = 58, 33
    wander = (noise(h, w, 15, 4, 11) - .5) * .34 + (noise(h, w, 5, 9, 4) - .5) * .12
    bare = np.hypot((xx - cx) / 55., (yy - cy - 1) / 27.) + wander
    c.fill(bare < .97, 'slate', np.select([bare < .8, bare < .9], [1, 2], 3))                                      # the snow lets go of the stone round it
    c.fill((bare < .8) & (noise(h, w, 4, 21, 2) > .68), 'slate', 2); c.fill((bare < .74) & (noise(h, w, 5, 2, 3) > .74), 'slate', 0)
    far = np.hypot((xx - cx) / 42., (yy - cy) / 17.) + wander * .6
    pool = far < 1
    c.fill(far < 1.1, 'hide', np.where(far > 1.04, 1, 2)); c.fill(far < 1.03, 'gold', np.where(far > .985, 2, 3))    # what the water leaves
    c.fill(far < .955, 'water', np.select([far < .42, far < .68, far < .86], [2, 3, 4], 5))
    c.fill((far < .955) & move(far >= .955, 0, 2) & (yy < cy), 'water', 3)
    beat = i / RIPPLES
    bx, by = 67, 35
    ring_ = np.hypot((xx - bx) / 1.9, (yy - by) / .8)
    c.fill((far < .88) & (np.abs(ring_ - 9 - 5 * beat) < .55) & ((xx + yy) % 7 > 1), 'water', 5)
    c.fill((far < .84) & (np.abs(ring_ - 14 - 5 * beat) < .5) & ((xx * 2 + yy) % 9 > 3), 'water', np.where(far < .5, 3, 4))
    for x, y, long in ((29, 30, 7), (36, 40, 9), (46, 25, 6), (86, 39, 6)):                                          # the sky on it
        k = (i + x) % RIPPLES
        c.rect(x + k // 2, y, x + long - k // 2, y, C('water', 5))
    water = (far < .955) & c.a
    c.glow = np.where(water, np.where(c.c % 8 > 0, c.c - 1, c.c), -1)
    sits = Cel(w, h); bather(sits, bx, by, i); ink(sits)
    sits.c[by + 1:] = -1
    c.put(sits, 0, 0)
    c.rect(bx - 9, by + 1, bx + 9, by + 1, C('water', 5)); c.rect(bx - 6, by + 2, bx + 5, by + 2, C('water', 3))
    for k, a in enumerate((188, 206, 226, 250, 292, 316, 338, 356, 14, 34, 58, 80, 102, 126, 148, 168)):              # its stones, the ones behind first
        r = rng(k + 40)
        wide, tall = float(r.uniform(9, 17)), float(r.uniform(6, 11))
        if k in (3, 11):                                                                                              # a way in
            continue
        q = Cel(w, h)
        x, y = cx + 47 * np.cos(np.radians(a)) - wide / 2, cy + 3 + 21 * np.sin(np.radians(a))
        rock(q, x, y, wide, tall, k + 3, 'slate', 3 + k % 2 * .4)
        if k % 3 != 1:
            capped(q, q.a.copy(), 3, k, .3)
        ink(q); c.put(q, 0, 0)
    lay(c, lambda n: lamp(n, *LAMP))                                                                              # and a light to find one's towel by
    c.glow = np.where(panes(xx, yy, *LAMP), c.c, c.glow)
    for k, (x, y, long) in enumerate(((81, 39, 5), (79, 42, 8), (83, 45, 5))):                                      # what the water makes of it
        y += (i + k) % 2
        m = (yy == y) & (xx >= x) & (xx < x + long) & (c.glow >= 0)
        c.glow[m] = C('gold', 4 - k % 2)
    c.c[0] = c.c[-1] = c.c[:, 0] = c.c[:, -1] = -1
    return c


# ------------------------------------------------------------------ out on the lake

# Its fingers, the far ones first: [the knuckle, the middle joint, the tip], how thick, and how light.
FINGERS = (((21, 46), (15, 31), (14, 20), 3.9, 0), ((28, 43), (24, 24), (26, 10), 4.4, 1), ((36, 43), (36, 22), (39, 7), 4.5, 1), ((44, 46), (47, 28), (50, 16), 4.1, 0))


def hand():
    """It came up through the ice before there was anybody to ask. The scarf is the drivers': it has a new one every winter."""
    c, yy, xx = canvas(70, 92)
    g = 82

    def stone_(m, light, seed):
        """A rounded length of carved stone: light down its left, dark down its right, worn."""
        n = Cel(c.w, c.h)
        west = np.where(m.any(1), m.argmax(1), 0)[:, None]
        east = np.where(m.any(1), c.w - 1 - m[:, ::-1].argmax(1), 0)[:, None]
        u = (xx - west + .5) / np.maximum(east - west + 1, 1)
        t = np.select([u < .2, u < .52, u < .78], [4, 3, 2], 1) + light - 1
        t = t + (noise(c.h, c.w, 5, seed, 6) > .74) - (noise(c.h, c.w, 6, seed + 1, 4) > .78)
        n.fill(m, 'slate', np.clip(tidy(t, m, 2), 0, 5))
        return n
    palm = poly(c.h, c.w, [(17, 47), (21, 41), (33, 38), (45, 40), (50, 47), (49, 60), (45, 68), (44, g), (25, g), (24, 69), (18, 60)])
    arm = stone_(palm, 1, 4)
    arm.shade(palm & (yy > 48 + .35 * np.abs(xx - 30)) & (yy < 63) & (xx > 27) & (xx < 44), -1)
    for x0, y0, x1, y1 in ((22, 52, 33, 60), (33, 60, 35, 66), (26, 48, 41, 52)):                                     # the lines of it, cut as deep as letters, and none
        arm.line(x0, y0, x1, y1, C('slate', 1))
    ink(arm)
    for k, (a, b, e, r, light) in enumerate(FINGERS):
        m = np.zeros((c.h, c.w), bool)
        for (x0, y0), (x1, y1), r0, r1 in ((a, b, r + .4, r), (b, e, r, r * .78)):
            for t in np.linspace(0, 1, 26):
                m |= np.hypot(xx - x0 - (x1 - x0) * t, yy - y0 - (y1 - y0) * t) <= r0 + (r1 - r0) * t
        if k == 2:
            m &= yy > 13 + .5 * (xx - 36)                                                                            # one of them it has lost
        n = stone_(m, light, 11 + k)
        for x, y in ((b[0], b[1]), ((b[0] + e[0]) / 2, (b[1] + e[1]) / 2 + 1)):                                       # its joints
            j = m & (np.abs(yy - y - .22 * (xx - x)) < .6)
            n.fill(j, 'slate', 1); n.fill(move(j, 0, 1) & m, 'slate', 4)
        if k != 2:
            capped(n, m, 5, k + 3, .1)
        ink(n); c.put(n, 0, 0)
    c.put(arm, 0, 0)
    thumb = np.zeros((c.h, c.w), bool)
    for (x0, y0), (x1, y1), r0, r1 in (((45, 60), (56, 50), 5.4, 4.6), ((56, 50), (60, 38), 4.6, 3.4)):
        for t in np.linspace(0, 1, 26):
            thumb |= np.hypot(xx - x0 - (x1 - x0) * t, yy - y0 - (y1 - y0) * t) <= r0 + (r1 - r0) * t
    n = stone_(thumb, 1, 21); capped(n, thumb, 5, 9, .1); ink(n); c.put(n, 0, 0)
    wrap = Cel(c.w, c.h)                                                                                             # and a scarf round its wrist
    band = (np.abs(yy - 71 - 2.2 * np.cos((xx - 34) / 7.)) < 3.6) & (xx > 21) & (xx < 48)
    wrap.fill(band, 'wine', np.where((xx // 3) % 3 == 0, 4, 3)); wrap.fill(band & (xx > 41), 'wine', 2); wrap.fill(band & ~move(band, 0, -1), 'wine', 1)
    for j in range(13):
        w = 5
        for i in range(w):
            wrap.dot(38 + i + j // 4, 73 + j, C('canvas' if j % 5 == 3 else 'wine', 4 if j % 5 == 3 else 3 - (i == w - 1)))
    for i in (0, 2, 4):
        wrap.dot(41 + i, 86, C('wine', 2)); wrap.dot(41 + i, 87, C('wine', 2))
    ink(wrap); c.put(wrap, 0, 0)
    ring_ = ellipse(c.h, c.w, 34, g, 20, 5)                                                                          # the ice, heaped where it broke
    c.c[g + 5:] = -1
    for x, y, rx, ry in ((17, g, 8, 4), (52, g, 8, 4), (26, g + 2, 7, 4), (36, g + 3, 8, 4), (46, g + 2, 7, 3)):
        m = poly(c.h, c.w, [(x - rx, y + ry), (x - rx * .7, y - ry * .4), (x - 1, y - ry), (x + rx * .6, y - ry * .5), (x + rx, y + ry)])
        q = Cel(c.w, c.h); q.fill(m, 'ice', np.where(xx < x, 5, 4)); q.fill(m & (yy > y + ry * .2), 'ice', 3); ink(q); c.put(q, 0, 0)
    c.c[0] = c.c[-1] = c.c[:, 0] = c.c[:, -1] = -1
    return stand(c, 35, [1, 1], soil='snow')


def under():
    """The arm it is on the end of, as far down as one can see."""
    c, yy, xx = canvas(112, 72)
    x, y = 98 - xx, yy - 7
    t = np.clip((x * .82 + y * .57) / 104., 0, 1)                                                                    # how far down it
    off = y * .82 - x * .57
    wide = 9 + 11 * t - 3.4 * np.exp(-((t - .5) / .09) ** 2)                                                         # its elbow, drawn in a little
    m = (np.abs(off) < wide + 2 * (noise(c.h, c.w, 7, 5, 3) - .5)) & (x * .82 + y * .57 > 0)
    m &= noise(c.h, c.w, 13, 3, 2) > (t - .3) * 1.25
    m = tidy(np.where(m, 1, 0), np.ones(m.shape, bool), 2) > 0
    m[:2] = m[-2:] = m[:, :2] = m[:, -2:] = False
    side = off / wide
    c.fill(m, 'midnight', np.select([side < -.5, side < .3], [3, 2], 1))
    for at in (.13, .5, .55):                                                                                       # cut round it, as its fingers are
        c.fill(m & (np.abs(t - at - .03 * (1 - side ** 2)) < .009), 'midnight', 0)
    for at in (.26, .345, .43):                                                                                          # and the gate's own signs
        sign(c, round(98 - 104 * at * .82), round(7 + 104 * at * .57))
    return c


def sign(c, x, y):
    """One of the gate's own (places_sights.frost_gate); by night the sky wakes it."""
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    d = np.abs(xx - x) + np.abs(yy - y)
    c.fill((d < 4.4) & c.a, 'slate', 1); c.fill((d < 2.6) & c.a, 'slate', 4)
    c.glow = np.where((d < 2.6) & c.a, C('water', 4), np.where((d < 3.6) & c.a, C('water', 2), c.glow))


def ruin(side):
    """What stood on either hand of the gate, when there was something for it to be a gate in."""
    east = side == 'east'
    c, yy, xx = canvas(112, 88)
    g = 76

    def post(n, cx, top, lean, seed, broken):
        m = tapered(n, cx, 12, 15, top, g, lean) & (yy > top + np.interp(xx[0], *broken)[None, :])
        stones(n, cx - 20, top, cx + 20, g, seed, [17, 15, 19, 16], 2, .35, (15, 26), m)
        recode(n, S, 'slate')
        n.shade(m & ~move(m, 2, 0), 1); n.shade(m & ~move(m, -4, 0), -1); n.shade(m & ~move(m, -2, 0), -1); n.shade(m & (yy > g - 6), -1)
        n.shade(m & ~move(m, 0, 2), 1)
        k = noise(n.h, n.w, 6, seed + 2)
        n.fill(m & (k > .74) & (yy > top + 16), 'ice', np.where(k > .8, 4, 3))
        return m

    def length(n, pts, seed, signs_):
        """A length of the lintel, where it came down."""
        m = poly(n.h, n.w, pts)
        stones(n, 0, pts[0][1] - 8, n.w, g, seed, [60], 2, .3, (60, 90), m)
        recode(n, S, 'slate')
        n.shade(m & ~move(m, 0, 2), 1); n.shade(m & ~move(m, 0, -5), -1); n.shade(m & ~move(m, 0, -2), -1); n.shade(m & ~move(m, 2, 0), 1)
        for x, y in signs_:
            sign(n, x, y)
        capped(n, m, 5, seed, .2)

    def put(n):
        glow = n.glow.copy()
        ink(n); c.put(n, 0, 0); c.glow = np.where(glow >= 0, glow, np.where(n.a, -1, c.glow))

    a, b = Cel(c.w, c.h), Cel(c.w, c.h)
    if east:
        m = post(a, 30, 16, 3, 6, ([14, 22, 27, 33, 38, 46], [0, 3, 1, 12, 15, 26]))
        sign(a, 30, 46); sign(a, 29, 58); capped(a, m, 5, 5, .2); put(a)
        length(b, [(38, 50), (47, 46), (90, 60), (93, 66), (99, 68), (97, 79), (36, 66)], 12, [(50, 57), (63, 61), (76, 65), (89, 69)]); put(b)
        for x0, x1, tall in ((8, 40, 9), (30, 58, 7), (52, 104, 9), (84, 108, 6)):
            drift(c, x0, x1, g, tall)
    else:
        m = post(a, 78, 34, -4, 9, ([62, 70, 76, 84, 94], [16, 9, 2, 5, 0]))
        sign(a, 78, 58); capped(a, m, 5, 8, .2); put(a)
        length(b, [(28, 53), (35, 47), (58, 57), (61, 71), (54, 78), (26, 72)], 7, [(35, 57), (46, 61), (57, 66)]); put(b)
        for x0, x1, tall in ((18, 46, 8), (38, 68, 7), (60, 102, 9)):
            drift(c, x0, x1, g, tall)
    c.glow = np.where(c.c // 8 == RAMP['snow'], -1, c.glow)
    edge = g + 1 - np.round(5 * noise(1, c.w, 7, 3)[0]).astype(int)                                                  # where the drift ends, never ruled
    c.c[yy >= edge[None, :]] = c.glow[yy >= edge[None, :]] = -1
    return c


BEATS = 12


def marks(f):
    """The signs on the gate's lintel, when the sky is lit: one after another, as if it were being read."""
    c, yy, xx = canvas(150, 122)                                                                                     # places_sights.frost_gate's own canvas, its band and its lozenges
    lintel = poly(c.h, c.w, [(8, 16), (74, 18), (80, 27), (72, 38), (10, 36)]) | poly(c.h, c.w, [(78, 19), (132, 14), (135, 33), (76, 39), (83, 28)])
    sag = np.round((xx > 76) * (xx - 76) * .06)
    d = np.abs(xx % 12 - 5.5) + np.abs(yy - 27 + sag)
    late = (f - xx // 12) % BEATS
    c.fill(lintel & (d < 2.6), 'water', np.select([late == 0, late == 1, late < 4], [5, 4, 3], 2))
    c.fill(lintel & (d < 3.6) & (d >= 2.6) & (late == 0), 'water', 2)
    return c


def lamp(n, x, g):
    """A storm lantern set down, its foot on the row `g`."""
    n.rect(x - 3, g - 8, x + 3, g - 1, C('blackiron', 3)); n.rect(x - 2, g - 7, x + 2, g - 2, C('gold', 3)); n.rect(x - 1, g - 6, x + 1, g - 3, C('gold', 5)); n.dot(x, g - 4, C('canvas', 5))
    n.rect(x - 4, g, x + 4, g, C('blackiron', 2)); n.rect(x - 3, g - 9, x + 3, g - 9, C('blackiron', 4)); n.rect(x - 1, g - 11, x + 1, g - 10, C('blackiron', 3))
    n.dot(x - 2, g - 12, C('blackiron', 3)); n.dot(x + 2, g - 12, C('blackiron', 3)); n.rect(x - 1, g - 13, x + 1, g - 13, C('blackiron', 3))


def panes(xx, yy, x, g):
    return (np.abs(xx - x) < 3) & (yy >= g - 7) & (yy <= g - 2)


def fisher():
    """Somebody's seat, somebody's line, and a light so that the fish know where to come."""
    c, yy, xx = canvas(54, 46)
    g = 40
    def box_(n):
        n.rect(10, g - 10, 23, g - 1, C('umber', 3)); n.rect(10, g - 10, 23, g - 10, C('umber', 5)); n.rect(21, g - 9, 23, g - 1, C('umber', 2))
        for y in (g - 7, g - 4):
            n.rect(10, y, 23, y, C('umber', 1))
        n.rect(11, g - 13, 22, g - 11, C('moult', 4)); n.rect(11, g - 13, 21, g - 13, C('moult', 5)); n.rect(13, g - 11, 23, g - 11, C('moult', 2))   # a fleece on it
    lay(c, box_)
    lay(c, lambda n: lamp(n, 32, g))
    c.glow = np.where(panes(xx, yy, 32, g), c.c, -1)
    lay(c, lambda n: rod(n, [(17, g - 12), (10, 20), (3, 11)], 1.0, 'oak', 4))
    for y in range(12, 22, 2):                                                                                      # down into the hole, which is behind it
        c.dot(3, y, C('canvas', 4))
    c.map(40, g - 4, ['.aab...c', 'abbbbacc', '.bbaa..c'], {'a': C('silver', 4), 'b': C('silver', 2), 'c': C('silver', 3)})    # the one that came
    c.c[0] = c.c[-1] = c.c[:, 0] = c.c[:, -1] = -1
    return c


def pieces():
    flown = done([flags(i) for i in range(BLOWS)], 3, tie=[3, 51])
    return {'kota': kota(), 'husky': done([husky(i) for i in range(3)], 21), 'flags': flown, 'pole': pole(), 'falls': falls(), 'spring': done([spring(i) for i in range(RIPPLES)], 58, flame=[LAMP[0], LAMP[1] - 5]), 'hand': hand(), 'under': done([under()], 98),
            'ruin_east': done([ruin('east')], 31), 'ruin_west': done([ruin('west')], 78), 'marks': done([marks(f) for f in range(BEATS)], 30, gate=[30, 94]), 'fisher': done([fisher()], 20, flame=[32, 35])}


if __name__ == '__main__':
    out = pieces()
    print(len(out), 'pieces')
    pack('frostvale', out, sys.argv[1] if len(sys.argv) > 1 else WORLD, 1024, year=())
