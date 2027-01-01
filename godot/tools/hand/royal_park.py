"""What the crown's gardener and the crown's smith keep along the avenue, on the esplanade and in the park: lamps, braziers, banners,
balustrades, clipped yews, orange trees in their boxes, urns, long beds, benches, the sentry's box, and a barrow left out. royal.py packs them."""
import masonry as M
from places_fort import coals, fire
from places_walls import CLOTHS
from things_crown import BORNE, GOLD, LETTER
from things_village import *

G, B, H = 'gilt', 'blackiron', 'pine'


def foot_stone(c, cx, g, half=7, high=4):
    """A dressed block a post is let into: its top, its face, a chamfer in the light."""
    c.rect(cx - half + 1, g - high - 2, cx + half - 1, g - high, C(S, 4)); c.rect(cx - half + 1, g - high - 2, cx + half - 2, g - high - 2, C(S, 5))
    c.rect(cx - half, g - high + 1, cx + half, g, C(S, 3)); c.rect(cx - half, g - high + 1, cx + half, g - high + 1, C(S, 5)); c.rect(cx - half, g - high + 2, cx - half, g, C(S, 4))
    c.rect(cx + half - 2, g - high + 2, cx + half, g, C(S, 2)); c.rect(cx - half, g, cx + half, g, C(S, 1))


GLASS = '''
.....y.....
....yYg....
.....g.....
....YYg....
..YYYgggg..
.iIiiiijjj.
..iGPYPpj..
..iPYFYpj..
..iPYFYpj..
..iPYFYpj..
...iPYpj...
...iijjj...
....jjj....'''.split()


def lamp():
    """Finer than the village's, and Aske says it draws badly: iron on a dressed foot, a gilt collar, a glass with a small crown over it."""
    c, yy, xx = canvas(36, 66)
    cx, g = 17, 58
    foot_stone(c, cx, g, 6, 3)
    post(c, cx - 1, 22, g - 5, (3, 2, 0), B)
    for y, half in ((g - 6, 3), (g - 8, 2), (38, 2), (22, 2)):
        c.rect(cx - half, y, cx + half, y, C(B, 2)); c.rect(cx - half, y, cx - 1, y, C(B, 4))
    c.rect(cx - 1, 39, cx + 1, 40, C(G, 2)); c.rect(cx - 1, 39, cx, 39, C(G, 4))
    k = {'y': C(G, 4), 'Y': C(G, 3), 'g': C(G, 2), 'G': (C(P, 5), C('flame', 3)), 'i': C(B, 3), 'I': C(B, 4), 'j': C(B, 1),
         'P': (C('pale', 5), C('flame', 3)), 'p': (C('pale', 4), C('flame', 2)), 'F': (C('flame', 3), C('flame', 4))}
    c.map(cx - 5, 9, GLASS, k)
    for y in range(16, 20):                                   # the flame's own heart
        c.glow[y, cx - 1:cx + 2] = C('flame', 4)
    ink(c)
    return done(c, cx, flame=[cx, 17])


def brazier(burning):
    """A bronze dish on a fluted foot. By day the ash is raked and the cat knows it is warm."""
    cels = []
    for f in range(6 if burning else 1):
        c, yy, xx = canvas(44, 66)
        cx, g = 21, 58
        foot_stone(c, cx, g, 8, 3)
        for x in range(cx - 4, cx + 5):                       # flutes, seen by the light on their edges
            t = (4, 2, 4, 3, 1, 3, 2, 0, 1)[x - cx + 4]
            c.rect(x, 38, x, g - 6, C(S, t))
        c.rect(cx - 5, g - 7, cx + 5, g - 6, C(S, 4)); c.rect(cx - 5, g - 6, cx + 5, g - 6, C(S, 2)); c.rect(cx - 5, 37, cx + 5, 38, C(S, 4)); c.rect(cx - 5, 38, cx + 5, 38, C(S, 1))
        if burning:
            fire(c, cx, 28, 10, 21, f)
        rim = ellipse(c.h, c.w, cx, 28, 11.4, 3.6)
        bowl = ((yy >= 28) & (yy <= 36) & (np.abs(xx - cx) <= 11 * np.sqrt(np.clip(1 - ((yy - 28) / 9.4) ** 2, 0, 1)))) & ~rim
        u = (xx - cx) / 11.
        c.fill(bowl, 'oldcopper', np.select([u < -.62, u < -.2, u < .3, u < .7], [4, 3, 2, 1], 0)); c.fill(bowl & (yy == 33), 'oldcopper', np.where(u < 0, 5, 3))
        keep = c.c.copy(), c.glow.copy()
        c.fill(rim, 'oldcopper', np.where(u < .1, 5, 3))
        well = ellipse(c.h, c.w, cx, 28, 9.4, 2.4)
        if burning:
            coals(c, well, f)
            tongue = (keep[0] >= 0) & (keep[0] // 8 == RAMP['flame']) & (yy < 28)
            c.c, c.glow = np.where(tongue, keep[0], c.c), np.where(tongue, keep[1], c.glow)
        else:
            c.fill(well, 'char', 1); c.fill(well & (yy < 28), 'char', 0)
            c.rect(cx - 5, 28, cx + 4, 29, C('ash', 2)); c.rect(cx - 4, 28, cx + 1, 28, C('ash', 4)); c.rect(cx + 2, 28, cx + 3, 28, C('ash', 3))
        for x in (cx - 11, cx + 11):                          # a ring each side
            c.map(x - 1, 30, ['.a.', 'a.b', 'abb'], {'a': C('oldcopper', 5 if x < cx else 3), 'b': C('oldcopper', 1)})
        ink(c)
        cels.append(c)
    return done(cels, cx, flame=[cx, 20]) if burning else done(cels[0], cx)


def pole(cloth, device):
    """The country's cloth as the crown hangs it: long, on a gilt rod, off a mast that was a ship's."""
    c, yy, xx = canvas(40, 86)
    x, g, y0 = 19, 78, 16
    foot_stone(c, x, g, 6, 4)
    for i, t in enumerate((4, 3, 1)):
        c.rect(x - 1 + i, 9, x - 1 + i, g - 6, C('oak', t))
    for y in (g - 9, g - 22):
        c.rect(x - 1, y, x + 1, y, C(G, 3)); c.dot(x - 1, y, C(G, 4)); c.dot(x + 1, y, C(G, 1))
    # a crown on the mast, a plain knob while there is none
    c.map(x - 3, 3, ['..yyg..', '.YYyyg.', '.Yyygg.', '.yygGG.', '..gGG..'] if device == 'letter' else ['y..y..g', 'yy.y.gg', 'yyyyggg', 'YYyyygg', '.ggggG.'], {'y': C(G, 3), 'Y': C(G, 4), 'g': C(G, 2), 'G': C(G, 1)})
    c.rect(x - 10, y0 - 3, x + 10, y0 - 2, C(G, 3)); c.rect(x - 10, y0 - 3, x + 3, y0 - 3, C(G, 4)); c.rect(x - 10, y0 - 1, x + 10, y0 - 1, C(G, 1))
    for ex in (x - 11, x + 11):
        c.rect(ex, y0 - 4, ex, y0 - 1, C(G, 4 if ex < x else 2))
    ramp, borne = CLOTHS[cloth], LETTER if device == 'letter' else BORNE[device]

    def hung(n):
        for i in range(19):                                   # three folds, wide and narrow
            t = (2, 3, 3, 3, 2, 2, 1, 2, 3, 3, 3, 2, 2, 2, 1, 1, 2, 2, 1)[i]
            long = 38 - max(0, 6 - abs(i - 9)) + (i > 12)
            cx = x - 9 + i
            n.rect(cx, y0, cx, y0 + long, C(*ramp[3 - t])); n.rect(cx, y0, cx, y0 + 1, C(*ramp[min(2, 4 - t)]))
            n.rect(cx, y0 + long - 2, cx, y0 + long, C(A_, 3 - (t < 2))); n.dot(cx, y0 + long, C(A_, 2 if i % 2 else 4)); n.dot(cx, y0 + long - 4, C(A_, 3 - (t < 2)))
        for ex in (x - 9, x + 9):
            n.rect(ex, y0, ex, y0 + 34, C(A_, 3 if ex < x else 2))
        n.map(x - 4, y0 + 15 - len(borne) // 2, borne, dict(GOLD, d=C(*ramp[2])))
    lay(c, hung)
    ink(c)
    return done(c, x, sway=[x - 10, y0, 21, 41])


A_ = 'amber'


def balustrade(gap=False):
    """Three cells of it: a pier at each end, five turned balusters, a rail the pages slide along. `gap`: one of them went for a skittle."""
    c, yy, xx = canvas(60, 40)
    x0, g = 6, 33
    x1 = x0 + 47
    c.rect(x0, g - 4, x1, g, C(S, 3)); c.rect(x0, g - 5, x1, g - 4, C(S, 5)); c.rect(x0, g, x1, g, C(S, 1))
    for k, x in enumerate(range(x0 + 11, x1 - 9, 6)):
        c.rect(x - 2, g - 14, x + 3, g - 6, C(S, 0))
        if gap and k == 3:
            c.map(x - 1, g - 7, ['.45.', '4432'], key(stone='012345'))
            continue
        c.map(x - 1, g - 14, ['.43.', '.32.', '4432', '5432', '5432', '4421', '.31.', '.42.', '4432'], key(stone='012345'))
    c.rect(x0, g - 19, x1, g - 17, C(S, 5)); c.rect(x0, g - 17, x1, g - 16, C(S, 4)); c.rect(x0, g - 15, x1, g - 15, C(S, 1))
    for x in (x0 + 17, x0 + 31):
        c.rect(x, g - 19, x, g - 16, C(S, 3))
    for x in (x0, x1 - 7):
        c.rect(x, g - 22, x + 7, g - 1, C(S, 3)); c.rect(x, g - 22, x + 1, g - 1, C(S, 4)); c.rect(x + 6, g - 21, x + 7, g - 1, C(S, 2)); c.rect(x + 3, g - 17, x + 4, g - 6, C(S, 2)); c.rect(x + 5, g - 17, x + 5, g - 6, C(S, 4))
        c.rect(x, g - 24, x + 7, g - 22, C(S, 5)); c.rect(x, g - 21, x + 7, g - 21, C(S, 1)); c.rect(x, g, x + 7, g, C(S, 1))
    moss(c, x0 + 14, g - 17, 4); moss(c, x1 - 14, g - 5, 5)
    ink(c)
    tuft(c, x0 + 9, g, 3); tuft(c, x1 - 16, g, 2)
    return done(c, x0 + 23.5)


# ------------------------------------------------------------------ the gardener's

def clipped(c, m, cx, y0, y1, half, seed):
    """A clipped shape: big flat tones round it, leaves only where one meets the next."""
    yy, xx = M.grid_of(c)
    n = noise(c.h, c.w, 3.2, seed) - .5
    v = (xx - cx) / np.maximum(1, half) + n * .5
    c.fill(m, H, tidy(np.select([v < -.52, v < .06, v < .56], [5, 4, 3], 2), m, 2))
    r = rng(seed)
    for _ in range(int(m.sum() / 42)):
        ys, xs = np.nonzero(m & (np.abs(v - .06) < .3))
        i = int(r.integers(len(xs)))
        c.map(int(xs[i]) - 1, int(ys[i]) - 1, ['ab', '.c'] if r.random() < .5 else ['.a', 'cb'], {'a': C(H, 5), 'b': C(H, 4), 'c': C(H, 2)})
    c.fill(m & ~move(m, -1, 0), H, 1); c.fill(m & ~move(m, 0, -1), H, 1)


def yew(kind):
    """Four winters of shears: a cone, or three rounds one on the other, the top one a little to the west since the storm."""
    c, yy, xx = canvas(40, 74)
    cx, g = 19, 66
    c.rect(cx - 1, g - 7, cx + 2, g - 1, C('oak', 1)); c.rect(cx - 1, g - 7, cx - 1, g - 1, C('oak', 3))
    if kind == 'cone':
        high = 50
        f = np.clip((yy - (g - 5 - high)) / high, 0, 1)
        half = 1 + 9.6 * f ** .8 - 2.4 * np.clip((f - .92) / .08, 0, 1)
        m = (yy >= g - 5 - high) & (yy <= g - 5) & (np.abs(xx - cx - .5) <= half + (noise(c.h, c.w, 2.4, 5) - .5) * 1.1)
        clipped(c, m, cx + .5, g - 5 - high, g - 5, half, 7)
    else:
        for y, r, dx, seed in ((g - 14, 10.6, 0, 2), (g - 31, 8, .4, 3), (g - 44, 5.4, -1, 4)):
            c.rect(cx, int(y + r * .8), cx + 1, int(y + r * .8) + 3, C('oak', 1))
            n = Cel(c.w, c.h)
            m = ellipse(c.h, c.w, cx + .5 + dx, y, r, r * .84)
            clipped(n, m, cx + .5 + dx, y - r, y + r, np.full(m.shape, r), seed)
            n.c = np.where(grow(n.a) & ~n.a & c.a, C(H, 0), n.c)
            c.put(n, 0, 0)
    c.map(cx - 6, g - 1, ['.aabbba.bba..', 'abbbccbbbcbb.'], {'a': C('soil', 3), 'b': C('soil', 2), 'c': C('soil', 1)})
    ink(c)
    tuft(c, cx - 8, g, 2); tuft(c, cx + 5, g, 2)
    return done(c, cx + .5)


ORANGE = ['.oO.', 'oOOx', 'OOxx', '.xx.']


def orange_tree(seed=1):
    """It goes in before the frost and out after the last one, in a box with four knobs, carried by six people and an opinion."""
    c, yy, xx = canvas(44, 66)
    cx, g = 21, 58
    c.rect(cx, g - 30, cx + 1, g - 12, C('oak', 2)); c.rect(cx, g - 30, cx, g - 12, C('oak', 4))
    M.leafy(c, [(cx - 5, g - 33, 5.4, 34), (cx + 6, g - 33, 5.4, 34), (cx - 6, g - 40, 5, 30), (cx + 6, g - 41, 5, 30), (cx, g - 45, 5.6, 34), (cx, g - 36, 6, 40)], 20 + seed, (2, 3, 4, 5))
    for x, y in (((cx - 9, g - 36), (cx + 2, g - 33), (cx - 3, g - 44), (cx + 7, g - 41), (cx + 9, g - 32)) if seed == 1 else ((cx - 6, g - 32), (cx + 4, g - 37), (cx - 8, g - 42), (cx + 3, g - 47), (cx + 10, g - 38))):
        lay(c, lambda n: n.map(x, y, ORANGE, {'o': C('flame', 3), 'O': C('hair', 2), 'x': C('hair', 1)}), line=('leaf', 1))
    x0, x1, y0 = cx - 8, cx + 9, g - 13
    c.rect(x0, y0, x1, g - 1, C(P, 4)); c.rect(x0, y0, x0 + 1, g - 1, C(P, 5)); c.rect(x1 - 1, y0, x1, g - 1, C(P, 2))
    c.rect(x0 + 3, y0 + 3, x1 - 3, g - 4, C('woad', 2)); c.rect(x0 + 3, y0 + 3, x1 - 3, y0 + 3, C('woad', 0)); c.rect(x0 + 3, y0 + 3, x0 + 3, g - 4, C('woad', 1)); c.rect(x0 + 4, g - 4, x1 - 3, g - 4, C('woad', 3))
    c.line(x0 + 5, g - 5, x1 - 5, y0 + 5, C('woad', 3)); c.line(x0 + 5, y0 + 5, x1 - 5, g - 5, C('woad', 3))
    c.rect(x0 + 1, y0 - 2, x1 - 1, y0 - 1, C('soil', 1)); c.rect(x0 + 2, y0 - 2, x0 + 6, y0 - 2, C('soil', 3))
    c.rect(x0, y0, x1, y0, C(P, 5)); c.rect(x0, g - 1, x1, g - 1, C(P, 2))
    for x in (x0, x1 - 1):
        c.rect(x, g, x + 1, g + 1, C(P, 2)); c.rect(x, y0 - 3, x + 1, y0 - 1, C(P, 4)); c.dot(x, y0 - 3, C(P, 5)); c.dot(x + 1, y0 - 1, C(P, 2))
    ink(c)
    return done(c, cx + .5)


BLOOM = {'tulip': ['a.a', 'aab', 'abb', '.b.'], 'gold': ['.aa.', 'abba', '.bb.'], 'white': ['.a.', 'aba', '.a.']}
HUES = {'tulip': (C('red', 3), C('red', 2)), 'gold': (C('amber', 4), C('amber', 3)), 'white': (C(P, 5), C('amber', 4))}


def bloom(c, x, y, kind):
    a, b = HUES[kind]
    lay(c, lambda n: n.map(x, y, BLOOM[kind], {'a': a, 'b': b}), line=('leaf', 1))


def urn(seed=1):
    """Stone, on a foot of its own, and more flowers than it was cut for."""
    c, yy, xx = canvas(40, 56)
    cx, g = 19, 48
    foot_stone(c, cx, g, 6, 7)
    c.rect(cx - 2, g - 12, cx + 2, g - 9, C(S, 3)); c.rect(cx - 2, g - 12, cx - 1, g - 9, C(S, 5)); c.rect(cx + 2, g - 12, cx + 2, g - 9, C(S, 1))
    M.leafy(c, [(cx - 5, g - 26, 4, 22), (cx + 5, g - 26, 4, 22), (cx, g - 30, 5, 30), (cx - 7, g - 22, 2.6, 10), (cx + 8, g - 22, 2.6, 10)], 40 + seed, (2, 3, 4, 5))
    for k, (x, y) in enumerate(((-9, -28), (-4, -35), (2, -31), (6, -29), (-2, -27), (4, -36), (-7, -23), (8, -23))):
        bloom(c, cx + x, g + y, ('tulip', 'gold', 'tulip', 'white')[(k + seed) % 4])
    f = np.clip((yy - (g - 22)) / 11, 0, 1)
    half = 8 - 6 * f ** 1.6
    m = (yy >= g - 22) & (yy <= g - 12) & (np.abs(xx - cx) <= half)
    u = (xx - cx) / 8.
    c.fill(m, S, np.select([u < -.6, u < -.15, u < .35, u < .7], [4, 5, 3, 2], 1)); c.fill(m & (yy == g - 17), S, np.where(u < .2, 2, 1)); c.fill(m & (yy == g - 16), S, np.where(u < .2, 5, 3))
    c.rect(cx - 9, g - 24, cx + 9, g - 22, C(S, 4)); c.rect(cx - 9, g - 24, cx + 5, g - 24, C(S, 5)); c.rect(cx - 9, g - 22, cx + 9, g - 22, C(S, 2))
    c.map(cx - 8, g - 23, ['ab', 'a.', 'b.'], {'a': C('leaf', 4), 'b': C('leaf', 2)}); c.map(cx + 5, g - 24, ['ab', 'ab', '.a', '.b'], {'a': C('leaf', 3), 'b': C('leaf', 2)})
    moss(c, cx - 5, g - 3, 3)
    ink(c)
    return done(c, cx)


def bed(wide=5, seed=1):
    """A long bed in the crown's colours, red behind, gold before, a white one that was in the wrong packet; low box round it."""
    c, yy, xx = canvas(wide * 16 + 12, 42)
    x0, g = 6, 34
    x1 = x0 + wide * 16 - 1
    c.rect(x0, g - 17, x1, g, C(H, 3))
    c.rect(x0 + 3, g - 15, x1 - 3, g - 4, C('soil', 1))
    r = rng(60 + seed)
    M.leafy(c, [(x, g - 13 + (i % 2), 3.4, 14) for i, x in enumerate(range(x0 + 6, x1 - 4, 5))] + [(x, g - 7 + (i % 2), 3, 12) for i, x in enumerate(range(x0 + 5, x1 - 3, 5))], 70 + seed, (1, 2, 3, 4))
    odd = int(r.integers(3, wide * 3))
    for k, x in enumerate(range(x0 + 4, x1 - 5, 5)):
        bloom(c, x + int(r.integers(0, 2)), g - 21 + int(r.integers(0, 3)), 'tulip')
    for k, x in enumerate(range(x0 + 6, x1 - 6, 6)):
        bloom(c, x + int(r.integers(0, 2)), g - 13 + int(r.integers(0, 3)), 'white' if k == odd else 'gold')
    c.c[g + 1:] = -1
    c.rect(x0, g - 4, x1, g - 1, C(H, 4)); c.rect(x0, g - 4, x1, g - 4, C(H, 5)); c.rect(x0, g - 1, x1, g, C(H, 2)); c.rect(x0, g, x1, g, C(H, 1))
    for x in range(x0 + 2, x1 - 3, 7):
        c.map(x + int(r.integers(0, 3)), g - 3, ['ab', '.c'], {'a': C(H, 5), 'b': C(H, 3), 'c': C(H, 2)})
    for x, t in ((x0, 5), (x0 + 1, 4), (x0 + 2, 3), (x1 - 2, 4), (x1 - 1, 3), (x1, 2)):
        c.rect(x, g - 16, x, g - 2, C(H, t))
    ink(c)
    return done(c, x0 + wide * 8 - .5)


# ------------------------------------------------------------------ to sit, to stand, and what was left out

def bench():
    """Oak on two stone feet, each cut as a paw. The polish is from the pages."""
    c, yy, xx = canvas(48, 40)
    x0, x1, g = 7, 38, 32
    for x in (x0 + 1, x1 - 5):
        c.rect(x, g - 9, x + 5, g, C(S, 3)); c.rect(x, g - 9, x + 1, g, C(S, 5)); c.rect(x + 4, g - 9, x + 5, g, C(S, 1)); c.rect(x - 1, g - 2, x + 6, g, C(S, 3)); c.rect(x - 1, g - 2, x + 6, g - 2, C(S, 5)); c.rect(x - 1, g, x + 6, g, C(S, 1))
        c.rect(x + 1, g - 24, x + 3, g - 10, C(B, 2)); c.rect(x + 1, g - 24, x + 1, g - 10, C(B, 4)); c.map(x, g - 26, ['.y.', 'yYg', '.g.'], {'y': C(G, 3), 'Y': C(G, 4), 'g': C(G, 2)})
    for y in (g - 22, g - 17):
        c.rect(x0, y, x1, y + 2, C('madder', 2)); c.rect(x0, y, x1, y, C('madder', 3)); c.rect(x0, y + 2, x1, y + 2, C('madder', 1)); c.rect(x0 + 9, y, x0 + 17, y, C('madder', 4))
    c.rect(x0 - 1, g - 12, x1 + 1, g - 9, C('madder', 2)); c.rect(x0 - 1, g - 12, x1 + 1, g - 12, C('madder', 4)); c.rect(x0 - 1, g - 10, x1 + 1, g - 10, C('madder', 1)); c.rect(x0 - 1, g - 9, x1 + 1, g - 9, C('madder', 0))
    ink(c)
    return done(c, (x0 + x1) / 2 + .5)


def sentry_box():
    """Room for one guard and one draught. A stool, a mug and a pike: whoever they belong to is doing his round."""
    c, yy, xx = canvas(48, 74)
    cx, g = 23, 66
    x0, x1, y0 = cx - 10, cx + 10, g - 40
    c.rect(x0, y0, x1, g, C('madder', 2))
    for k, x in enumerate(range(x0, x1 + 1, 4)):              # boards
        c.rect(x, y0, x, g, C('madder', 3 if x < cx + 2 else 2)); c.rect(min(x1, x + 3), y0, min(x1, x + 3), g, C('madder', 1))
    way = ((np.abs(xx - cx) <= 6) & (yy >= g - 27) & (yy <= g - 1)) | (ellipse(c.h, c.w, cx, g - 27, 6.4, 6) & (yy <= g - 27))
    c.fill(grow(grow(way)) & (yy < g), G, np.where(xx < cx, 3, 2)); c.fill(way, 'ink', 0); c.fill(way & (xx < cx - 2) & (yy > g - 26), 'madder', 0)
    c.rect(cx - 5, g - 8, cx + 1, g - 7, C('oak', 4)); c.rect(cx - 5, g - 7, cx + 1, g - 7, C('oak', 2)); c.rect(cx - 5, g - 6, cx - 5, g - 1, C('oak', 3)); c.rect(cx + 1, g - 6, cx + 1, g - 1, C('oak', 2))
    c.map(cx - 3, g - 11, ['sss.', 'sSSs', 'sSS.'], {'s': C('slate', 4), 'S': C('slate', 3)})
    c.rect(x0 - 1, y0, x1 + 1, y0 + 2, C('oak', 3)); c.rect(x0 - 1, y0 + 2, x1 + 1, y0 + 2, C('oak', 1))
    for j in range(15):                                       # its hat, of lead
        half = 1.4 + 11.4 * (j / 14) ** 1.25
        for x in range(int(round(cx - half)), int(round(cx + half)) + 1):
            u = (x - cx) / half
            c.dot(x, y0 - 14 + j, C('slate', 4 if u < -.5 else 3 if u < .1 else 2 if u < .6 else 1))
    c.roofed((c.c // 8 == RAMP['slate']) & (yy >= y0 - 14) & (yy < y0))
    c.rect(cx - 12, y0, cx + 12, y0, C('slate', 1)); ball(c, cx, y0 - 16, 2, 2, G, (4, 4, 3, 1))
    c.map(cx - 4, y0 - 3 - 0, ['y..y..g', 'yyyyygg', '.ggggg.'], {'y': C(G, 4), 'g': C(G, 2)})
    lay(c, lambda n: (n.rect(x1 + 3, g - 44, x1 + 3, g, C('oak', 4)), n.rect(x1 + 4, g - 44, x1 + 4, g, C('oak', 2)), n.map(x1 + 1, g - 52, ['..5..', '.45..', '.453.', '.443.', '4.3.2', '.443.', '..3..'], key(slate='012345'))))
    c.rect(x0, g, x1, g, C('madder', 0))
    ink(c)
    tuft(c, x0 - 1, g, 2)
    return done(c, cx)


HAT = ['....yyyy....', '...yYyyyz...', '...rrrRRR...', '.yyyyyyyyyz.', 'yYYyyyyyzzzx', '.xxzzzzzxxx.']


def barrow():
    """Left where the bell for dinner caught it: clippings, the shears, and on a handle the hat nobody else may wear."""
    c, yy, xx = canvas(56, 42)
    g = 34
    lay(c, ball, 12, g - 5, 5.4, 5.4, 'oak', (4, 3, 2, 1)); c.fill(ellipse(c.h, c.w, 12, g - 5, 3.2, 3.2), 'soil', 1)
    for x0, y0, x1, y1 in ((9, g - 5, 15, g - 5), (12, g - 8, 12, g - 2)):
        c.line(x0, y0, x1, y1, C('oak', 3))
    ball(c, 12, g - 5, 1.2, 1.2, S, (4, 3, 2, 1))
    M.leafy(c, [(18, g - 17, 4, 18), (24, g - 19, 5, 26), (31, g - 18, 4, 18)], 8, (2, 3, 4, 5))
    tray = poly(c.h, c.w, [(12, g - 16), (38, g - 16), (34, g - 6), (17, g - 6)])
    def body(n):
        solid(n, tray, 'oak', 3); n.rect(12, g - 16, 38, g - 15, C('oak', 5)); n.rect(14, g - 11, 36, g - 11, C('oak', 1)); n.rect(14, g - 10, 36, g - 10, C('oak', 4))
        for x in (20, 30):
            n.rect(x, g - 15, x + 1, g - 7, C('oak', 1))
    lay(c, body)
    lay(c, rod, [(32, g - 8), (40, g - 11), (48, g - 13)], 1, 'oak', 4)
    lay(c, rod, [(33, g - 7), (35, g)], 1, 'oak', 2)
    lay(c, lambda n: (n.line(20, g - 22, 27, g - 15, C('slate', 5)), n.line(21, g - 23, 28, g - 16, C('slate', 3)), n.map(26, g - 16, ['m..', 'mm.', '.mm'], {'m': C('madder', 2)})))
    lay(c, lambda n: n.map(39, g - 18, HAT, {'y': C('thatch', 4), 'Y': C('thatch', 5), 'z': C('thatch', 3), 'x': C('thatch', 2), 'r': C('madder', 3), 'R': C('madder', 2)}))
    ink(c)
    tuft(c, 8, g, 2); tuft(c, 28, g, 2)
    return done(c, 24)


def pieces():
    p = dict(lamp=(lamp(), 1), brazier=(brazier(False), 1), brazier_lit=(brazier(True), 1), balustrade=(balustrade(), 3), balustrade_gap=(balustrade(True), 3), yew_cone=(yew('cone'), 1), yew_rounds=(yew('rounds'), 1),
             orange_1=(orange_tree(1), 1), orange_2=(orange_tree(2), 1), urn_1=(urn(1), 1), urn_2=(urn(2), 1), bed_1=(bed(5, 1), 5), bed_2=(bed(5, 2), 5), bench=(bench(), 2), sentry_box=(sentry_box(), 1), barrow=(barrow(), 2))
    p.update({'pole_%s_%s' % (cloth, device): (pole(cloth, device), 1) for cloth in CLOTHS for device in BORNE} | {'pole_red_letter': (pole('red', 'letter'), 1)})
    return {name: (cel, dict(cells=[wide, 1], **facts)) for name, ((cel, facts), wide) in p.items()}
