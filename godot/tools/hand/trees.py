"""Trees. A trunk is a few limbs lit on their upper left; a crown a few big domes, dark at the foot, each one's border
made of leaves and its middle calm; a pine tiers of drooping boughs. Every tree is laid out by hand, none is rolled."""
from kit import *

CLUSTERS = [r.split('/') for r in (  # a handful of leaves, laid from below upwards like tiles
    '..xxx./.xxxxx/xxxxxx/.xx.xx/..x...', '.xxx../xxxxx./xxxxxx/xx.xxx/x...x.', '..xx./.xxxx/xxxxx/.xx.x',
    '.xx.../xxxxx./.xxxxx/..xx.x', '.xxxx/xxxxx/xx.xx/.x...')]
SMALL = [r.split('/') for r in ('.xx./xxxx/.x.x', '.xx/xxx/x.x', 'xx../xxxx/.xx.', '.xx./xxx./..xx')]


def stamp(t, x, y, rows, tone, where=None):
    """A handful of leaves on a map of tones."""
    for j, row in enumerate(rows):
        for i, ch in enumerate(row):
            if ch == 'x' and 0 <= x + i < t.shape[1] and 0 <= y + j < t.shape[0] and (where is None or where(t[y + j, x + i])):
                t[y + j, x + i] = tone


HOT = {'r': (C('flame', 0), C('flame', 0)), 'o': (C('flame', 1), C('flame', 1)), 'y': (C('flame', 2), C('flame', 2)), 'Y': (C('flame', 3), C('flame', 3))}  # embers
ROOM = 8  # a crown comes back this much larger on every side, so that nothing cuts its leaves; trim() takes it in again


def isles(t):
    """Each patch of one tone on a map, as its pixels and the tones on its shore. Below 0 there is no land."""
    h, w = t.shape
    seen = t < 0
    for y, x in np.argwhere(~seen):
        if seen[y, x]:
            continue
        isle, shore, todo = [], [], [(y, x)]
        seen[y, x] = True
        while todo:
            j, i = todo.pop()
            isle.append((j, i))
            for b, a in ((j + 1, i), (j - 1, i), (j, i + 1), (j, i - 1)):
                if 0 <= b < h and 0 <= a < w and t[b, a] >= 0:
                    if t[b, a] != t[y, x]:
                        shore.append(int(t[b, a]))
                    elif not seen[b, a]:
                        seen[b, a] = True
                        todo.append((b, a))
        yield isle, shore


def quiet(t, least=5):
    """No island of fewer than `least` pixels: it takes the tone most round it, so the middles stay calm."""
    out = t.copy()
    for isle, shore in isles(t):
        if len(isle) < least and shore:
            for j, i in isle:
                out[j, i] = max(set(shore), key=shore.count)
    return out


def crown(w, h, lumps, seed, ramp='leaf', dark=1, bright=5, gap=(4, 3), shape=CLUSTERS, sun=(-.60, -.80), fray=5, calm=0.):
    """`lumps`: (x, y, rx, ry, lift), back first; `lift`: how far into the light the whole lump sits. Each is its own
    dome: dark at its foot, then leaves in rows, the sun's side in the lights. One edge leaf in `fray` leaves the mass.
    `calm`: how much less of it the sun finds, for what stands in woods."""
    g = rng(seed)
    lumps = [(x + ROOM, y + ROOM, *l) for x, y, *l in lumps]
    w, h = w + 2 * ROOM, h + 2 * ROOM
    yy, xx = np.mgrid[0:h, 0:w]
    t = np.full((h, w), -1)
    x0, x1 = min(l[0] - l[2] for l in lumps), max(l[0] + l[2] for l in lumps)
    y0, y1 = min(l[1] - l[3] for l in lumps), max(l[1] + l[3] for l in lumps)
    for k, (x, y, rx, ry, lift) in enumerate(lumps):
        def tone(px, py):
            whole = ((px - x0) / (x1 - x0) * 2 - 1) * sun[0] + ((py - y0) / (y1 - y0) * 2 - 1) * sun[1]
            light = (px - x) / rx * sun[0] + (py - y) / ry * sun[1] + .5 * whole + lift - calm
            return np.minimum(np.digitize(light + g.normal(0, .04), [-.6, -.2, .2, .62, 1.08]) + dark, bright)
        m = np.hypot((xx - x) / rx, (yy - y) / ry) + (noise(h, w, 5, seed + k, 4) - .5) * .3 < .95
        under = ~m & (t > 0) & (np.hypot((xx - x - 2) / (rx + 3), (yy - y - 4) / (ry + 2)) < 1)
        t = np.where(m, np.maximum(tone(xx, yy) - 2, dark), np.where(under, np.maximum(t - 1, 0), t))
        for py in np.arange(y + ry, y - ry - 1, -gap[1]):
            for px in np.arange(x - rx, x + rx + 1, gap[0]):
                qx, qy = px + g.normal(0, 1.2), py + g.normal(0, .8)
                if np.hypot((qx - x) / rx, (qy - y) / ry) > .97:
                    continue
                v = int(tone(qx, qy))
                s = shape[g.integers(len(shape))]
                if g.random() < .6:
                    stamp(t, int(qx) - 3, int(qy) - 1, s, max(v - 1, 0))
                stamp(t, int(qx) - 3, int(qy) - 2, s, v)
    rim = np.argwhere((t >= 0) & grow(t < 0))
    g.shuffle(rim)
    for y, x in rim[:len(rim) // fray]:
        stamp(t, x - 3, y - 2, shape[g.integers(len(shape))], t[y, x], lambda was: was < 0)
    for _ in range(2):  # no notch one pixel wide for the outline to run into
        up, down, left, right = (move(t, *d, -1) for d in ((0, 1), (0, -1), (1, 0), (-1, 0)))
        t = np.where((t < 0) & (((up >= 0) & (down >= 0)) | ((left >= 0) & (right >= 0))), np.maximum.reduce((up, down, left, right)), t)
    c = Cel(w, h)
    c.fill(t >= 0, ramp, quiet(t))
    return c


def limb(c, pts, ramp='timber', tones=(4, 3, 2, 1), bark=None):
    """A trunk, a bough, a root: a curve through (x, y, radius), lit on its upper left. `bark`: the seed of its grain."""
    p = np.array([pts[0]] + list(pts) + [pts[-1]], float)
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    best, u = np.full((c.h, c.w), 1.), np.zeros((c.h, c.w))
    for i in range(1, len(p) - 2):
        for t in np.linspace(0, 1, int(np.hypot(*(p[i + 1] - p[i])[:2]) * 2) + 2):
            k = (-.5 * t + t * t - .5 * t ** 3, 1 - 2.5 * t * t + 1.5 * t ** 3, .5 * t + 2 * t * t - 1.5 * t ** 3, -.5 * t * t + .5 * t ** 3)
            x, y, r = sum(k[j] * p[i - 1 + j] for j in range(4))
            r = max(r, .62)
            d = np.hypot(xx - x, yy - y) / r
            u = np.where(d < best, ((xx - x) * .9 + (yy - y) * .45) / r, u)
            best = np.minimum(best, d)
    m = best < 1
    t = np.array(tones)[np.digitize(u, [-.42, .18, .62])]
    if bark is not None:
        grain = noise(c.h, c.w, 1.7, bark, 8)
        t = np.where(grain > .64, t - 1, t)
    c.fill(m, ramp, tidy(np.maximum(t, 0), m, 1))


def wear(c, leaves):
    """The leaves on their tree, their shade on the wood under them. A scrap of bark all among leaves is covered by
    them, and so is a scrap of ground between limb and leaf. On a crown's roomy canvas."""
    out = Cel(leaves.w, leaves.h)
    out.put(c, ROOM, ROOM)
    for k in (2, 5):
        out.shade(np.any([move(leaves.a, 0, j) for j in range(1, k + 1)], axis=0), -1)
    out.put(leaves, 0, 0)
    LEAF, BARK, OPEN = 0, 1, 2
    what = np.where(leaves.a, LEAF, np.where(out.a, BARK, OPEN))
    for isle, shore in isles(what):
        kind = what[isle[0]]
        if kind == BARK and OPEN not in shore and len(isle) < 16 or kind == OPEN and len(isle) < 40:
            for y, x in sorted(isle):
                out.c[y, x] = out.c[y - 1, x]
    return out


def trim(c, x=None, line=True):
    """Cut to what is drawn, with room for the outline and one empty pixel all round. `foot`: `x`, on the ground line."""
    ys, xs = np.nonzero(c.a)
    out = Cel(int(np.ptp(xs)) + 5, int(np.ptp(ys)) + 5)
    out.put(c, 2 - int(xs.min()), 2 - int(ys.min()))
    foot = xs[ys > ys.max() - 3]
    out.foot = [int(round((foot.min() + foot.max()) / 2 if x is None else x)) - int(xs.min()) + 2, out.h - 2]
    if line:
        out.outline()
        for isle, _ in isles(np.where(out.a, -1, 0)):
            if len(isle) < 3:  # a notch the outline has closed
                for y, x in isle:
                    out.dot(x, y, INK)
    return out


def drape(c, ramp, x0, x1, deep, seed, tones=(5, 4, 3, 2)):
    """What lies along a top and hangs a little over it, moss or snow, from `x0` to `x1`; `deep`: how far down it comes."""
    g = rng(seed)
    solid = c.a.copy()
    drop = 0
    for x in range(x0, x1 + 1):
        ys = np.nonzero(solid[:, x])[0] if 0 <= x < c.w else []
        if not len(ys):
            continue
        end = min(x - x0, x1 - x)  # thin at both ends
        if (x - x0) % 2 == 0:
            drop = int(g.integers(-1, 3))
        n = max(1, min(deep + drop, 1 + end))
        for j in range(n):
            f = j / max(1, n - 1) if n > 1 else 0
            t = tones[0] if j == 0 else tones[min(len(tones) - 1, 1 + int(f * (len(tones) - 2) + (x - x0) / (x1 - x0) * .8))]
            if ys[0] + j < c.h and solid[ys[0] + j, x]:
                c.dot(x, ys[0] + j, C(ramp, t))


def broad(w, h, seed, limbs, lumps, ramp='leaf', **look):
    """A broad-leaved tree: its limbs, the trunk last, then its crown."""
    c = Cel(w, h)
    for k, pts in enumerate(limbs):
        limb(c, pts, bark=seed + k if max(p[2] for p in pts) > 2.4 else None)
    return trim(wear(c, crown(w, h, lumps, seed, ramp, **look)), limbs[-1][0][0] + ROOM)


def roots(x, y, r=3, left=6, right=6):
    """A trunk's grip: one root each side and one to the front. A tree of the woods stands within its cell."""
    return [[(x - r * .3, y - 6, r * .6), (x - r - .4, y - 2, 1.4), (x - left, y, .8)], [(x + r * .3, y - 6, r * .6), (x + r + .4, y - 2, 1.4), (x + right, y, .8)],
            [(x, y - 5, r * .7), (x + 1, y - .5, 1.1)]]


def oaks():
    """The great broad-leaved trees, each its own: one spreading and one tall, each with a low bough that stands apart, one that
    leans to its light, one of two stems."""
    out = {}
    y = 66
    out['oak_1'] = broad(62, 69, 311, roots(29, y, 3, 6, 5) + [[(28, 50, 2), (18, 44, 1.6), (10, 41, 1)], [(29, 46, 2.2), (41, 44, 1.8), (51, 45, 1.1)], [(29, y - 1, 3.4), (30, 56, 2.9), (28, 46, 2.7), (29, 34, 2)]], [
        (28, 25, 19, 15, -.2), (52, 42, 8, 6, .02), (10, 38, 8, 6.5, 0), (44, 25, 11, 10, .02), (32, 11, 14, 8.5, .12), (15, 21, 11, 11, .15), (30, 24, 13, 9, .08), (21, 36, 11, 6, .05), (38, 33, 8, 5, .05), (51, 40, 6, 4, .14)], calm=.2)
    y = 69
    out['oak_2'] = broad(54, 72, 424, roots(29, y, 2.8, 5, 6) + [[(28, 54, 2), (18, 52, 1.6), (9, 50, 1)], [(28, 46, 1.8), (38, 42, 1.4), (45, 38, 1)], [(29, y - 1, 3.1), (29, 58, 2.7), (27, 46, 2.6), (29, 30, 1.8)]], [
        (29, 27, 15, 18, -.2), (43, 37, 8, 7, -.05), (9, 47, 7.5, 5.5, .04), (39, 23, 10, 10, 0), (28, 11, 12, 8.5, .15), (18, 25, 9, 10, .12), (29, 27, 10, 8, .1), (28, 38, 11, 6, .05), (9, 45, 5.5, 4, .16)], calm=.24)
    y = 57
    out['oak_3'] = broad(62, 60, 337, roots(24, y, 2.8, 6, 5) + [[(26, 42, 2.2), (37, 38, 1.8), (48, 33, 1.2)], [(24, 40, 1.8), (15, 34, 1.4), (10, 30, 1)], [(24, y - 1, 3.2), (25, 48, 2.8), (27, 38, 2.6), (26, 26, 1.8)]], [
        (26, 22, 18, 14, -.25), (46, 28, 10, 8, 0), (50, 33, 7, 6, .1), (12, 27, 8, 8, .05), (35, 16, 13, 10, .05), (20, 13, 13, 9, .18), (28, 25, 13, 8, .1), (16, 31, 9, 6, .08), (43, 26, 9, 6, .15)], 'pine', dark=1, bright=4)
    y = 63
    out['oak_4'] = broad(56, 66, 141, roots(27, y, 3.2, 6, 6) + [[(27, 52, 2.4), (19, 40, 2.2), (15, 26, 1.4)], [(28, 52, 2.4), (37, 41, 2), (41, 28, 1.4)], [(27, y - 1, 3.5), (27, 54, 3.2), (27, 49, 2.8)]], [
        (28, 27, 19, 15, -.25), (45, 34, 8, 8, -.05), (10, 35, 8, 7, .02), (40, 20, 13, 12, .05), (17, 17, 13, 11, .18), (28, 27, 10, 7, 0), (18, 34, 11, 7, .1), (39, 37, 10, 6, .05)], calm=.24)
    return out


def small_oaks():
    """The young ones between the great: three stems from one root, one in two storeys, one bowed to its light. Their
    leaves come low, so a row of them is a thicket and not balls on sticks."""
    out = {}
    out['oak_small_1'] = broad(34, 40, 254, roots(16, 37, 2, 4, 4) + [[(16, 36, 1.6), (11, 28, 1.3), (7, 21, .9)], [(17, 36, 1.6), (23, 28, 1.3), (27, 20, .9)], [(16, 36, 2.2), (17, 27, 1.7), (16, 16, 1.1)]], [
        (16, 17, 11, 9, -.12), (25, 22, 6, 6, .05), (7, 24, 5.5, 5, .02), (22, 13, 7, 6, .06), (14, 9, 8, 5.5, .12), (7, 16, 6, 5.5, .14), (16, 19, 7, 5, .08), (12, 25, 5, 3.6, .05)], calm=.3)
    out['oak_small_2'] = broad(30, 43, 757, roots(14, 40, 2, 4, 4) + [[(14, 32, 1.4), (19, 28, 1.1), (23, 25, .8)], [(14, 39, 2.2), (14, 31, 1.8), (16, 20, 1.2), (16, 12, .8)]], [
        (16, 14, 7, 9, -.1), (22, 26, 5, 5, .08), (8, 28, 6, 5, .02), (20, 15, 5.5, 5.5, .08), (16, 7, 6, 4.6, .14), (11, 14, 5, 5.5, .12), (14, 23, 7, 4.6, .08), (7, 24, 5, 4, .12)], calm=.3)
    out['oak_small_3'] = broad(36, 38, 263, roots(13, 35, 2, 4, 4) + [[(15, 27, 1.4), (22, 24, 1.1), (28, 23, .8)], [(13, 34, 2.3), (14, 26, 1.8), (18, 18, 1.3), (22, 11, .9)]], [
        (19, 14, 10, 7.5, -.12), (28, 21, 5.5, 5, .05), (8, 20, 5.5, 5, .02), (25, 13, 7, 6, .06), (18, 7, 7, 5, .14), (11, 13, 6, 5.5, .12), (19, 18, 7, 4.6, .1)], 'pine', bright=4, calm=.12)
    return out


OLD = [  # the mass, its outline's lumps, then the great domes: few and large, so each one reads
    (44, 37, 38, 29, -.25), (74, 49, 14, 13, -.02), (15, 53, 12, 11, 0), (31, 64, 17, 9, -.1), (56, 65, 18, 9, -.1),
    (76, 33, 11, 11, .1), (65, 20, 14, 11, .1), (49, 12, 16, 9, .12), (22, 20, 14, 11, .12), (13, 35, 10, 10, .08),
    (36, 24, 17, 12, .12), (62, 33, 15, 11, .08), (23, 43, 16, 11, .08), (47, 45, 16, 11, .08), (70, 49, 12, 9, .12), (35, 59, 15, 9, .05), (58, 59, 15, 9, .1)]


def old_oak(wild=False):
    """The old one of the inn's yard. The dragon took one of its arms; the arm is putting out leaves again. `wild`: its like out in the country, whole, nobody's swing on it and nobody home in its hollow (Odile's letters lie in one)."""
    w, h, y = 94, 104, 101
    c = Cel(w, h)
    if not wild:
        for pts in ([(56, 66, 2.2), (70, 71, 1.6), (80, 68, 1.2), (87, 61, .8)], [(74, 70, 1.2), (80, 75, .8)]):
            limb(c, pts, tones=(2, 1, 1, 0))
    for pts in ([(40, 88, 4), (34, 95, 2.6), (25, y, 1)], [(50, 88, 4), (56, 95, 2.6), (66, y, 1)], [(44, 90, 4), (42, 97, 2.6), (39, y, 1.2)], [(48, 92, 3), (51, 98, 2), (54, y, 1.1)]):
        limb(c, pts, bark=3)
    limb(c, [(45, 94, 8), (45, 80, 7), (44, 60, 7.4)], bark=8)
    for x, yy, n in ((39, 82, 3), (38, 83, 2), (45, 88, 2), (42, 92, 3)):  # sun that came through the leaves
        c.rect(x, yy, x + n - 1, yy, C('timber', 5))
    for x, yy, n in ((29, 97, 6), (34, 93, 4), (57, 95, 5), (60, 98, 5), (41, 95, 3)):  # moss where the rain runs down
        for i in range(n):
            if c.c[yy, x + i] >= 0:
                c.dot(x + i, yy, C('leaf', 3 if i % 3 else 2))
                if 0 < i < n - 1 and c.c[yy - 1, x + i] >= 0:
                    c.dot(x + i, yy - 1, C('leaf', 4))
    c = wear(c, crown(w, h, [(w - 4 - x, *lump) for x, *lump in OLD] if wild else OLD, 58 if wild else 31, bright=6))
    c.map(41 + ROOM, 77 + ROOM, ['.kkkk.', 'kkkkkk', 'kkkkKk' if wild else 'kykyKk', 'kkkkkk', '.kKKk.'], {'k': INK, 'K': C('timber', 1), 'y': (C('flame', 3), C('flame', 3))})  # somebody lives here
    c.map(40 + ROOM, 76 + ROOM, ['.aaaa', 'a....'], {'a': C('timber', 4)})
    if wild:
        return trim(c, 45 + ROOM)
    for x, yy, r, n in ((86, 60, 2.4, 5), (80, 67, 1.5, 3), (81, 74, 1.8, 4)):
        sprout(c, x + ROOM, yy + ROOM, r, n, int(x + yy))
    x0, y0 = (int(v.min()) - 2 for v in np.nonzero(c.a)[::-1])
    c.rect(9 + ROOM, 90 + ROOM, 24 + ROOM, 91 + ROOM, C('timber', 4)); c.rect(9 + ROOM, 92 + ROOM, 24 + ROOM, 92 + ROOM, C('timber', 2))
    c = trim(c, 45 + ROOM)
    for x in (12 + ROOM - x0, 21 + ROOM - x0):  # a swing's ropes: one pixel, no outline
        for y in range(60, 90 + ROOM - y0):
            if not c.a[y, x] or c.c[y, x] == INK and y > 63:
                c.dot(x, y, C('timber', 4 if y % 4 else 2))
    return c


def sprout(c, x, y, r, n, seed, ramp='leaf', tones=(4, 5, 6)):
    """New leaves on old wood, the dark ones first."""
    g = rng(seed)
    for k, t in enumerate(tones):
        for _ in range(int(n * (1.3 - .3 * k))):
            a, d = g.random() * 6.28, r * np.sqrt(g.random())
            for dx, dy in (((0, 0), (1, 0), (0, 1)), ((0, 0), (1, 0), (1, 1)), ((0, 0), (0, 1), (1, 1)))[g.integers(3)]:
                c.dot(x + d * np.cos(a) - k * .5 + dx, y + d * np.sin(a) - k * .6 + dy, C(ramp, t))


def birches():
    """White stems with their dark lips, under light crowns one sees through."""
    out = {}
    for name, w, h, seed, stems, lumps in (
        ('birch_1', 40, 68, 671, [[(19, 65, 2.4), (20, 50, 2), (18, 34, 1.7), (20, 14, 1)]],
         [(20, 22, 10, 14, -.1), (28, 32, 8, 7, 0), (11, 34, 7, 7, .1), (21, 10, 8, 7, .2), (12, 21, 7, 7, .2), (27, 20, 8, 7, .1), (17, 36, 8, 6, .15), (25, 41, 7, 5, .1)]),
        ('birch_2', 46, 64, 877, [[(26, 61, 1.8), (30, 46, 1.6), (33, 30, 1.2), (32, 16, .8)], [(20, 61, 2.3), (17, 46, 1.9), (17, 30, 1.6), (18, 12, .9)]],
         [(19, 20, 11, 12, -.1), (34, 26, 8, 10, -.05), (36, 35, 7, 6, .05), (10, 31, 7, 7, .1), (19, 9, 8, 6, .2), (11, 18, 7, 7, .2), (31, 17, 8, 7, .12), (19, 32, 8, 6, .15), (28, 36, 7, 5, .1)])):
        c = Cel(w, h)
        for pts in stems:
            x, y = pts[0][:2]
            limb(c, [(x - 1, y - 4, 1.5), (x - 5, y, .8)], 'plaster', (4, 3, 2, 1)); limb(c, [(x + 1, y - 4, 1.5), (x + 5, y, .8)], 'plaster', (3, 2, 1, 1))
            limb(c, pts, 'plaster', (5, 4, 3, 2))
            g = rng(seed)
            for y in range(int(pts[0][1]) - 2, 12, -4):
                row = np.nonzero(c.c[y] // 8 == RAMP['plaster'])[0]
                near = row[np.abs(row - np.interp(y, [p[1] for p in pts[::-1]], [p[0] for p in pts[::-1]])) < 3]
                if len(near) > 1:
                    a = near[0] if g.random() < .5 else near[1]
                    c.rect(a, y, a + 1, y, C('stone', 0)); c.dot(near[0], y - 1, C('stone', 1))
        c = wear(c, crown(w, h, lumps, seed, 'leaf', dark=2, bright=6, shape=SMALL, gap=(3, 2), fray=4, calm=.48))
        out[name] = trim(c, stems[-1][0][0] + ROOM + (3 if len(stems) > 1 else 0))
    return out


def pine(w, h, seed, x, top, foot, wide, n, lean=0, snow=False, trunk=2.2, ragged=.1, gone=()):
    """Tiers of heavy boughs, each a drooping hand of needles: dark where the tier above hides it, lit on its back.
    `top`, `foot`: where its needles begin and end; `wide`: half its skirt; `n`: its tiers; `lean`: how far its tip
    stands from over its foot; `gone`: (tier, bough) a storm took; `snow`: it lies on every bough and leaves the tips."""
    g = rng(seed)
    c = Cel(w, h)
    y = h - 3
    for pts in ([(x - 1, y - 4, trunk * .7), (x - trunk - 2, y, .9)], [(x + 1, y - 4, trunk * .7), (x + trunk + 2, y, .9)]):
        limb(c, pts, tones=(3, 2, 1, 1))
    limb(c, [(x, y - .5, trunk), (x, foot - 14, trunk * .8)], tones=(3, 2, 1, 0))
    c.shade((np.mgrid[0:h, 0:w][0] < foot + 2) & c.a, -1)
    step = (foot - top - 10) / (n - 1)
    for k in range(n - 1, -1, -1):
        s = k / (n - 1)
        cx = x + lean * (1 - s) ** 1.3
        tall = min(step * 1.32 + 2 + s, 9 + step * k)
        ty = top + 10 + step * k - tall
        hw = 2.6 + (wide - 2.6) * s ** .82 * (1 + g.normal(0, .04))
        tier = Cel(w, h)
        for j in range(int(tall * .86)):  # the dark heart of the tier
            half = hw * .80 * (j + 1) / (tall * .86)
            for i in range(int(-half), int(half) + 1):
                tier.dot(cx + i, ty + j, C('pine', 1 if i < 0 else 0))
        many = max(2, int(round(hw / 2.6)))
        for b, q in sorted(enumerate(np.linspace(-1, 1, many + 1)), key=lambda p: -abs(p[1])):
            if (k, b) in gone:
                continue
            long, r = tall * (1 - .10 * abs(q) + g.normal(0, ragged)), 1.5 + 2.5 * s ** .6
            y0, x0, x1 = ty + abs(q) * tall * .30, cx + q * hw * .46, cx + q * hw * 1.02
            sun = 3.1 - q * 1.4
            laid = snow and (k * 3 + b) % 7 != 2  # a bough here and there has shaken it off
            for j in range(int(long) + 1):
                f = j / long
                half = r * min(1, (f + .06) / .42) ** .8 * max(0, 1 - max(0, f - .46) / .58) ** .85
                mid = x0 + (x1 - x0) * f ** 1.15
                for i in range(int(np.ceil(mid - half - .3)), int(np.floor(mid + half + .3)) + 1):
                    u = (i - mid) / max(half, .7)
                    t = sun - 1.5 * (f < .34) - .9 * (u > .30) + .6 * (u < -.1) * (f > .48) - .5 * (f > .92)
                    if laid and .12 < f < .85 - .16 * abs(u) + .05 * ((i + b) % 3 - 1):
                        tier.dot(i, y0 + j, C('snow', int(np.clip(round(t + .8 - 1.1 * max(q + .2, 0)), 1, 5))))  # blue where the sun is not
                    else:
                        tier.dot(i, y0 + j, C('pine', int(np.clip(round(t - (.9 if snow else 0)), 0, 5))))
        under = np.any([move(tier.a, i, j) for i, j in ((0, 1), (0, 2), (1, 3))], axis=0)
        c.shade(under & (c.c // 8 != RAMP['timber']), -1)  # each tier's shade on the one below
        c.put(tier, 0, 0)
    tip = round(x + lean)
    for j in range(5):
        c.dot(tip, top - 1 + j, C('snow', 5) if snow and j < 3 else C('pine', 4 if j else 3))
    c.dot(tip - 1, top + 3, C('snow', 5) if snow else C('pine', 4)); c.dot(tip + 1, top + 4, C('snow', 3) if snow else C('pine', 2))
    return trim(c, x)


def pines(snow=False):
    """One broad, one a spire, one old and heavy that a storm has been at, one that leans from the wind."""
    return {
        '1': pine(44, 76, 5, 21, 4, 66, 18, 6, snow=snow),
        '2': pine(38, 80, 9, 18, 4, 70, 15, 7, snow=snow, ragged=.13),
        '3': pine(46, 72, 14, 22, 5, 61, 19.5, 5, snow=snow, trunk=2.8, gone=((4, 6), (2, 0))),
        '4': pine(42, 66, 21, 18, 4, 56, 16, 5, lean=5, snow=snow, ragged=.16)}


def small_pines(snow=False):
    return {'1': pine(30, 44, 33, 14, 4, 37, 11, 4, snow=snow, trunk=1.6), '2': pine(26, 36, 39, 12, 4, 30, 9, 3, snow=snow, trunk=1.4, lean=1)}


def autumns():
    """The year's last colours: a red, a gold, an orange, and one that has let half of it go."""
    out = {}
    y = 64
    out['autumn_1'] = broad(60, 67, 386, roots(31, y, 2.8, 5, 6) + [[(30, 48, 2.1), (19, 46, 1.7), (9, 45, 1)], [(31, 46, 1.9), (42, 41, 1.6), (48, 37, 1)], [(31, y - 1, 3.2), (30, 54, 2.8), (31, 45, 2.6), (30, 32, 1.8)]], [
        (31, 25, 18, 15, -.2), (9, 42, 8, 6, .03), (47, 34, 8, 7, -.02), (43, 21, 11, 10, .02), (32, 11, 14, 8.5, .12), (19, 21, 11, 10.5, .15), (32, 25, 13, 9, .08), (30, 36, 11, 5.5, .05), (9, 40, 6, 4, .15)], 'tile', bright=4, calm=.26)
    y = 66
    out['autumn_2'] = broad(56, 69, 490, roots(23, y, 2.7, 6, 5) + [[(23, 50, 1.8), (14, 45, 1.4), (9, 40, 1)], [(24, 52, 2), (35, 49, 1.6), (45, 48, 1)], [(23, y - 1, 3.2), (23, 56, 2.6), (24, 44, 2.4), (23, 28, 1.6)]], [
        (24, 25, 15, 17, -.2), (46, 45, 7.5, 5.5, .02), (10, 37, 7, 7, 0), (34, 22, 10, 10, 0), (23, 11, 12, 8, .15), (12, 24, 9, 10, .12), (24, 27, 11, 8, .1), (24, 38, 11, 6, .05), (45, 43, 5.5, 4, .16)], 'amber', bright=5, calm=.06)
    y = 56
    out['autumn_3'] = broad(58, 59, 692, roots(33, y, 2.8, 5, 6) + [[(31, 42, 2.2), (20, 38, 1.8), (11, 33, 1.2)], [(33, 40, 1.8), (42, 34, 1.4), (47, 30, 1)], [(33, y - 1, 3.1), (32, 47, 2.8), (30, 37, 2.6), (31, 26, 1.8)]], [
        (32, 21, 18, 14, -.25), (10, 28, 8, 7, .1), (47, 28, 8, 7, -.05), (16, 22, 11, 8, .15), (40, 15, 12, 10, .02), (27, 12, 14, 9, .15), (31, 24, 12, 8, .1), (40, 30, 9, 6, .05), (22, 30, 9, 6, .12)], 'tile', dark=1, bright=5)
    c = Cel(60, 70)  # the last to turn: the wind has had its right side, and what fell lies at its foot
    y = 67
    for k, pts in enumerate(roots(28, y, 2.7, 6, 5) + [
            [(30, 42, 1.8), (41, 36, 1.3), (49, 28, .9), (51, 18, .6)], [(44, 34, 1), (54, 34, .6)], [(50, 25, .8), (56, 20, .6)], [(42, 36, .9), (43, 27, .8), (40, 19, .6)], [(43, 25, .7), (47, 19, .6)],
            [(29, 34, 1.5), (33, 23, 1.1), (31, 9, .6)], [(32, 21, .9), (39, 11, .6)], [(32, 15, .8), (27, 7, .6)],
            [(28, 48, 1.9), (18, 42, 1.4), (11, 34, .9), (8, 24, .6)], [(15, 40, 1), (6, 40, .6)], [(14, 38, .9), (19, 28, .8), (17, 17, .6)], [(28, y - 1, 3), (28, 56, 2.5), (29, 46, 2.3), (29, 34, 1.4), (30, 27, .8)]]):
        limb(c, pts, bark=97 + k if max(p[2] for p in pts) > 2.4 else None)
    held = [(20, 31, 8, 5, -.1), (9, 26, 6, 5, .1), (8, 39, 6, 4, .05), (18, 18, 7, 5, .2), (14, 34, 7, 4, .1), (24, 26, 5, 4, 0), (22, 41, 6, 3.4, 0)]
    c = wear(c, crown(60, 70, held, 297, 'amber', shape=SMALL, gap=(3, 2), fray=3))
    for x, yy, rows in ((27, 9, ['ab', '.c']), (40, 13, ['b.', 'bc']), (44, 22, ['ab', 'c.']), (55, 21, ['.b', 'bc']), (52, 35, ['ab', '.c']), (37, 40, ['bc', 'c.'])):  # the last ones
        c.map(x + ROOM, yy + ROOM, rows, {'a': C('amber', 5), 'b': C('amber', 4), 'c': C('amber', 2)})
    c = trim(c, 28 + ROOM)
    for x, up, t in ((-15, 1, 4), (-11, 0, 3), (-8, 2, 5), (8, 0, 4), (11, 2, 3), (16, 1, 5), (21, 0, 3), (-19, 0, 3)):
        c.dot(c.foot[0] + x, c.foot[1] - up, C('amber', t)); c.dot(c.foot[0] + x + 1, c.foot[1] - up, C('amber', t - 1))
    out['autumn_4'] = c
    return out


def burnt(w, h, seed, limbs, twigs=(), snapped=()):
    """A charred tree: black, ash along its lit side. `twigs`: (x, y, x, y) lines; `snapped`: (x, y, half its width),
    where it broke, in splinters."""
    c = Cel(w, h)
    for x0, y0, x1, y1 in twigs:
        c.line(x0, y0, x1, y1, C('cinder', 2 if x1 < x0 or y1 < y0 - 4 else 1))
    for k, pts in enumerate(limbs):
        limb(c, pts, 'cinder', (4, 2, 1, 0) if max(p[2] for p in pts) > 1.6 else (3, 2, 1, 0), bark=seed + k if max(p[2] for p in pts) > 2 else None)
    for x, y, r in snapped:
        c.c[:y, x - r - 1:x + r + 2] = -1
        for i in range(-r, r + 1):
            for j in range(((i * 5 + x) % 4) + 1 + (i < 0)):
                c.dot(x + i, y - 1 - j, C('cinder', 5 if i < 0 else 3))
    return c


def dead():
    """What the dragon left, still standing: a spar with the stubs of its boughs, a stout one whose top broke off, an old
    fork bent to the ground, a hollow one that still glows. Green comes back from the root, as it does after a fire."""
    out = {}
    out['dead_1'] = burnt(40, 66, 5, roots(19, 63, 2.8, 6, 5) + [
        [(19, 45, 1.8), (12, 42, 1.3), (6, 43, .8)], [(20, 37, 1.7), (28, 33, 1.3), (33, 34, .7)], [(19, 27, 1.5), (13, 22, 1), (12, 17, .6)], [(21, 21, 1.2), (27, 17, .8)],
        [(19, 62, 3.2), (18, 50, 2.7), (20, 36, 2.3), (20, 22, 1.7), (23, 11, 1.1), (22, 4, .6)]], ((9, 42, 7, 38), (30, 33, 33, 29), (22, 13, 18, 9), (26, 17, 29, 13), (13, 20, 9, 18)))
    out['dead_2'] = burnt(42, 50, 6, roots(20, 47, 3.4, 7, 6) + [  # one bough hangs by its bark
        [(34, 23, 1.5), (35, 31, 1.3), (33, 39, .8)], [(21, 28, 2.1), (28, 25, 1.8), (34, 21, 1.5)], [(20, 34, 1.8), (11, 31, 1.3), (6, 26, .7)], [(20, 46, 4.3), (19, 37, 4), (20, 25, 3.5), (21, 10, 3.2)]],
        ((35, 31, 39, 35), (34, 33, 30, 36), (8, 29, 3, 31), (34, 21, 38, 19)), ((21, 13, 3),))
    out['dead_3'] = burnt(56, 54, 7, roots(27, 51, 3, 6, 6) + [
        [(26, 34, 2.4), (17, 25, 2), (9, 22, 1.5), (4, 28, .8)], [(15, 24, 1.3), (13, 15, 1), (16, 9, .6)], [(28, 34, 2.3), (36, 24, 1.9), (44, 19, 1.4), (51, 23, .8)], [(38, 22, 1.3), (39, 12, .9), (36, 6, .6)],
        [(27, 50, 3.6), (28, 42, 3.2), (27, 34, 3)]], ((8, 22, 5, 17), (13, 15, 9, 12), (45, 19, 48, 13), (39, 13, 44, 9), (49, 21, 53, 18), (27, 34, 27, 28)))
    c = out['dead_4'] = burnt(42, 52, 8, roots(20, 49, 4, 7, 7) + [  # split from the top, its heart still alight
        [(12, 24, 1.5), (6, 21, 1), (3, 15, .6)], [(27, 22, 1.6), (34, 19, 1.1), (37, 12, .6)], [(23, 31, 3), (27, 20, 2.3), (28, 8, 1.4)], [(17, 31, 3.2), (13, 22, 2.5), (14, 11, 1.7), (11, 4, .8)], [(20, 48, 5.2), (20, 40, 4.8), (20, 32, 4.4)]],
        ((5, 20, 2, 22), (34, 18, 39, 18), (28, 12, 32, 7), (13, 13, 17, 7)))
    c.map(18, 27, ['.r...', '.oo..', '.yor.', '.oy..', 'royr.', '.oYo.', '.ryo.', '..oy.', '..ro.', '..oy.', '...o.', '..ro.', '..r..'], HOT)
    c.map(24, 41, ['r.', 'o.', '.r'], HOT)
    out['dead_small_1'] = burnt(28, 38, 9, roots(13, 35, 2, 4, 4) + [[(13, 25, 1.4), (7, 21, 1), (4, 23, .6)], [(14, 19, 1.3), (20, 15, .9), (23, 9, .6)], [(13, 34, 2.4), (14, 24, 1.8), (12, 13, 1.2), (14, 4, .6)]], ((7, 21, 5, 16), (21, 14, 25, 14), (13, 12, 9, 8)))
    out['dead_small_2'] = burnt(28, 28, 10, roots(12, 25, 2.4, 5, 5) + [[(13, 17, 1.5), (20, 14, 1), (22, 7, .7)], [(12, 24, 3), (13, 16, 2.4), (12, 8, 2.2)]], ((21, 12, 25, 10), (10, 18, 5, 15)), ((12, 10, 2),))
    for name, x in (('dead_1', 25), ('dead_3', 16)):
        c = out[name]
        c.map(x, c.h - 8, ['.a....', 'ab..a.', '.d.aba', '.d..d.', '..d.d.', '..dd..'], {'a': C('leaf', 5), 'b': C('leaf', 4), 'd': C('leaf', 3)})
    return {n: trim(c, x) for (n, c), x in zip(out.items(), (19, 20, 27, 20, 13, 12))}


def mires():
    """Trees of the marsh: bent, on roots like knees, their moss hanging."""
    out = {}
    for name, w, h, seed, limbs, lumps, veils in (
        ('mire_1', 54, 58, 121, [[(20, 45, 2.2), (14, 49, 1.6), (11, 55, .9)], [(21, 43, 2.2), (27, 48, 1.6), (30, 55, .9)], [(20, 44, 2), (21, 50, 1.6), (19, 55, .9)], [(33, 24, 1.8), (43, 24, 1.3), (48, 28, .8)],
         [(21, 47, 3.4), (18, 36, 2.8), (24, 26, 2.4), (34, 20, 1.8), (38, 13, 1.2)]],
         [(30, 17, 15, 8, -.2), (15, 21, 9, 6, 0), (44, 22, 7, 5, 0), (38, 11, 11, 6, .1), (22, 12, 11, 7, .15), (31, 20, 10, 5, .05)], ((8, 25, 11), (12, 26, 17), (17, 26, 8), (27, 24, 7), (33, 24, 13), (37, 24, 18), (42, 26, 9), (46, 27, 15), (49, 25, 7))),
        ('mire_2', 50, 66, 127, [[(27, 52, 2.2), (22, 56, 1.6), (18, 63, .9)], [(28, 51, 2.2), (34, 56, 1.6), (37, 63, .9)], [(28, 52, 2), (29, 58, 1.6), (27, 63, .9)], [(27, 38, 1.9), (35, 36, 1.4), (41, 32, .9)], [(25, 32, 1.8), (15, 30, 1.4), (9, 26, .9)],
         [(28, 55, 3.2), (31, 45, 2.7), (26, 35, 2.4), (23, 23, 1.7), (27, 13, 1.1)]],
         [(40, 31, 8, 4.6, .1), (9, 25, 8, 5, .12), (27, 13, 13, 7, -.1), (33, 12, 8, 5.5, .05), (20, 9, 9, 6, .2), (26, 16, 8, 4, .1)], ((3, 27, 9), (7, 28, 17), (12, 28, 11), (15, 18, 6), (22, 19, 9), (34, 18, 7), (38, 16, 5), (36, 34, 8), (40, 34, 15), (45, 33, 10)))):
        c = Cel(w, h)
        for k, pts in enumerate(limbs):
            limb(c, pts, tones=(3, 2, 1, 0), bark=seed + k if max(p[2] for p in pts) > 2.4 else None)
        c = wear(c, crown(w, h, lumps, seed, 'mire', bright=4, calm=.14))
        dx, dy = (int(v.min()) - 2 for v in np.nonzero(c.a)[::-1])
        c = trim(c, limbs[-1][0][0] + ROOM)
        for x, y, n in veils:
            x, y = x + ROOM - dx, y + ROOM - dy
            while c.a[y, x]:
                y += 1
            for j in range(-1, n):
                lean = round(np.sin(j / 5 + x) * .6)
                c.dot(x + lean, y + j, C('mire', (3, 4)[j > n * .5] if j < n - 1 else 5))
                if j < n * .55:
                    c.dot(x + 1 + lean, y + j, C('mire', 2))
        for pts in limbs[:3]:  # moss where its roots go down
            x, y = pts[-1][0] + ROOM - dx, c.h - 2
            for u, tall, t in ((-2, 2, 3), (0, 1, 2), (2, 3, 2), (3, 1, 4)):
                c.rect(x + u, y - tall + 1, x + u, y, C('mire', t))
        out[name] = c
    return out


def apple(fruit=False):
    """A young apple tree, planted the year after the fire: in its first real blossom, then with what came of it."""
    w, h = 42, 50
    c = Cel(w, h)
    limb(c, [(16, 43, 1.8), (11, 47, .8)]); limb(c, [(17, 43, 1.8), (23, 47, .8)])
    limb(c, [(17, 35, 1.4), (11, 27, 1)]); limb(c, [(19, 32, 1.4), (28, 24, 1)])
    limb(c, [(16, 46, 2.4), (17, 38, 1.9), (20, 30, 1.7), (22, 22, 1.4)])
    lumps = [(21, 17, 15, 12, -.05), (11, 21, 8, 7, .1), (31, 21, 8, 7, .1), (26, 12, 10, 8, .25), (21, 22, 10, 6, .25), (15, 12, 10, 8, .4)]
    k = crown(w, h, lumps, 64, *(('leaf', 1, 5) if fruit else ('petal', 1, 4)))
    if fruit:
        for x, y in ((13, 14), (24, 11), (8, 22), (18, 21), (28, 19), (33, 24), (24, 26), (14, 27)):
            k.map(x + ROOM, y + ROOM, ['.g.', 'Rr.', 'rrx', '.x.'], {'g': C('timber', 1), 'R': C('red', 4), 'r': C('red', 2), 'x': C('red', 1)})
    else:
        young = k.a & (noise(k.h, k.w, 4, 63, 3) > .72)
        k.c = np.where(young, RAMP['leaf'] * 8 + np.clip(k.c % 8 + 1, 2, 5), k.c)
    return trim(wear(c, k), 16 + ROOM)


def trees():
    """Every tree, {name: cel}, outlined, each with its `foot`."""
    out = dict(oaks(), **small_oaks(), oak_old=old_oak(), oak_great=old_oak(wild=True), **birches(), **autumns(), **dead(), **mires(), apple=apple(), apple_fruit=apple(fruit=True))
    for start, few, snow in (('pine_', pines, False), ('pine_small_', small_pines, False), ('snow_', pines, True), ('snow_small_', small_pines, True)):
        out.update({start + n: c for n, c in few(snow).items()})
    return out
