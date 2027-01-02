"""The marked trees (scripts/features/trade_wood/): each kind is built once in the round, its wood and its leaves points
in space, so the same tree stands, comes down any of four ways and lies there. `felled` holds the stills with the four
seasons, `fall_<kind>_<look>` the coming down, one sheet a look, read only when that one is felled."""
from seasons import *

WAYS = {'n': (0, -1), 'e': (1, 0), 's': (0, 1), 'w': (-1, 0)}
HINGE = 6  # the stump's height: what is over it comes down
# How far over it is, one a frame: slow to leave, then all at once, and a bounce on its own branches.
TILTS = (0, 2, 5, 10, 17, 26, 37, 50, 64, 78, 90, 83, 87)
LYING = 87
SUN = (-.60, -.80)


class Tree:
    """`lumps`: (x, y, z, r, lift), x to the right, y to the viewer, z up. `stem`: the trunk's (x, y, z), `r` its girth at the foot."""
    def __init__(self, tall, r, stem, lumps=(), tiers=(), ramp='leaf', bark='timber', tones=(1, 5), calm=.2, seed=1, twigs=13, dead=(), branches=()):
        self.tall, self.r, self.ramp, self.bark, self.tones, self.calm, self.seed = tall, r, ramp, bark, tones, calm, seed
        g = rng(seed)
        self.leaves = []  # one array a lump: points, and how far into the light it sits
        self.hubs = []
        for x, y, z, big, lift in lumps:
            n = int(big * big * .62) + 10
            k = np.arange(n) + .5
            up = np.arccos(1 - 2 * k / n)
            way = np.pi * (1 + 5 ** .5) * k
            ball = np.stack([np.cos(way) * np.sin(up), np.sin(way) * np.sin(up), np.cos(up)], 1)
            pts = np.array([x, y, z]) + ball * big * g.uniform(.82, 1.0, (n, 1)) + g.normal(0, .5, (n, 3))
            self.leaves.append((np.array([x, y, z], float), big, lift, pts, ball))
            self.hubs.append(((x, y, z), big, pts))
        for z, wide, deep in tiers:  # a fir's: boughs that droop from the stem, all round
            pts, balls = [], []
            n = max(5, int(wide * 1.5))
            off = g.uniform(0, 6)
            for a in np.linspace(0, 2 * np.pi, n, endpoint=False) + off:
                for f in np.linspace(.15, 1, max(3, int(wide / 2.6))):
                    reach = wide * f * g.uniform(.86, 1.08)
                    pts.append((np.cos(a) * reach, np.sin(a) * reach, z + deep * (1 - f) ** 1.2 + g.normal(0, .4)))
                    balls.append((np.cos(a) * f, np.sin(a) * f, 1.05 - f * .9))
            self.leaves.append((np.array([0, 0, z + deep * .3], float), wide, .02, np.array(pts), np.array(balls)))
        at, come, self.stems = [], [], 0
        def chain(points, parent, step):
            for a, b in zip(points, points[1:]):
                n = max(1, int(np.ceil(np.linalg.norm(np.subtract(b, a)) / step)))
                for i in range(1, n + 1):
                    at.append(np.array(a, float) + (np.array(b, float) - a) * i / n)
                    come.append(parent)
                    parent = len(at) - 1
            return parent
        at.append(np.array(stem[0], float)); come.append(-1)
        chain(stem, 0, 1.1)
        self.stems = len(at)
        trunk = np.array(at)
        for (x, y, z), big, pts in self.hubs:
            low = int(np.argmin(np.abs(trunk[:, 2] - max(HINGE + 12, z * .78 - np.hypot(x, y) * .5))))
            a, b = trunk[low], np.array([x, y, z], float)
            mid = (a + b) / 2 + np.array([(x - a[0]) * .12, (y - a[1]) * .12, -abs(x - a[0]) * .10])
            hub = chain([a, mid, b], low, 1.1)
            for p in pts[g.permutation(len(pts))[:twigs]]:
                bend = (b * .45 + p * .55) + g.normal(0, 1.2, 3) + np.array([0, 0, 1.2])
                half = chain([at[hub], bend], hub, 2.2)
                chain([at[half], p], half, 3)
                side = p + g.normal(0, big * .28, 3)
                chain([at[half], side], half, 3)
        for pts in dead + branches:
            low = int(np.argmin(np.abs(trunk[:, 2] - pts[0])))
            chain([trunk[low], *pts[1:]], low, 1.1)
        self.at, self.come = np.array(at), np.array(come)
        self.whole = self.at  # what its canvas is cut for, the same all year
        self.girth = thick(self.at, self.come, r, [at[:self.stems]])
        # The stem stays as thick as a trunk is: what grows out of it only tapers it.
        up = np.clip(self.at[:self.stems, 2] / max(trunk[:, 2].max(), 1), 0, 1)
        self.girth[:self.stems] = np.maximum(self.girth[:self.stems] * .6, r * (1 - .62 * up))


def over(p, way, tilt):
    """`p`, points of a tree that stands, as it lies `tilt` degrees over on its hinge."""
    (dx, dy), a = WAYS[way], np.radians(tilt)
    q = np.array(p, float).reshape(-1, 3).copy()
    z = q[:, 2] - HINGE
    along = q[:, 0] * dx + q[:, 1] * dy
    side = q - np.stack([along * dx, along * dy, q[:, 2]], 1)
    far, high = along * np.cos(a) + z * np.sin(a), -along * np.sin(a) + z * np.cos(a)
    drop = HINGE - 3.2 * (tilt / 90) ** 2  # the butt slides off its stump onto the ground beside it
    return np.stack([side[:, 0] + far * dx, side[:, 1] + far * dy, high + drop], 1)


def turned_over(n, way, tilt):
    """A direction of the standing tree, as it lies."""
    return over(np.asarray(n) + [0, 0, HINGE], way, tilt) - over([[0, 0, HINGE]], way, tilt)


def seen(p, foot):
    return np.stack([p[:, 0] + foot[0], p[:, 1] - p[:, 2] + foot[1]], 1)


def grounded(p):
    """Nothing goes into the earth: what would is folded on it."""
    q = p.copy()
    low = q[:, 2] < 1
    q[low, 2] = 1 + (1 - q[low, 2]) * .10
    return q


def leaves(tree, w, h, foot, way, tilt, snow=False):
    """The crown, laid as trees.crown lays one, each handful of leaves on its own point so that it keeps its place as the tree turns."""
    t = np.full((h, w), -1)
    g = rng(tree.seed + 5)
    all_at = [seen(grounded(over(pts, way, tilt)), foot) for _, _, _, pts, _ in tree.leaves]
    flat = np.concatenate(all_at)
    (x0, y0), (x1, y1) = flat.min(0), flat.max(0)
    dark, bright = tree.tones
    order = sorted(range(len(tree.leaves)), key=lambda k: float((over([tree.leaves[k][0]], way, tilt) @ [0, 1, 1])[0]))
    yy, xx = np.mgrid[0:h, 0:w]
    for k in order:
        centre, big, lift, pts, ball = tree.leaves[k]
        p = all_at[k]
        x, y = seen(grounded(over([centre], way, tilt)), foot)[0]
        shake = rng(tree.seed * 31 + k)
        small = big < 9
        def tone(px, py):
            whole = ((px - x0) / (x1 - x0) * 2 - 1) * SUN[0] + ((py - y0) / (y1 - y0) * 2 - 1) * SUN[1]
            light = (px - x) / big * SUN[0] + (py - y) / big * SUN[1] + .5 * whole + lift - tree.calm
            return np.minimum(np.digitize(light, [-.6, -.2, .2, .62, 1.08]) + dark, bright)
        m = np.zeros((h, w), bool)
        for px, py in p:
            i, j = int(px), int(py)
            m[max(0, j - 2):j + 2, max(0, i - 2):i + 3] = True
        under = ~m & (t > 0) & move(grow(m), 2, 4, False)
        t = np.where(m, np.maximum(tone(xx, yy) - 2, dark), np.where(under, np.maximum(t - 1, 0), t))
        facing = turned_over(ball, way, tilt) @ [0, 1, 1]
        jit = shake.normal(0, .12, len(p))
        pick = shake.integers(0, 99, len(p))
        back = shake.random(len(p)) < .6
        shapes = SMALL if small else CLUSTERS
        for n in np.argsort(-p[:, 1]):
            if facing[n] < -.15:
                continue
            px, py = p[n]
            v = int(tone(px + jit[n] * 8, py + jit[n] * 8))
            s = shapes[pick[n] % len(shapes)]
            if back[n]:
                stamp(t, int(px) - 3, int(py) - 1, s, max(v - 1, 0))
            stamp(t, int(px) - 3, int(py) - 2, s, v)
    for _ in range(2):
        up, down, left, right = (move(t, *d, -1) for d in ((0, 1), (0, -1), (1, 0), (-1, 0)))
        t = np.where((t < 0) & (((up >= 0) & (down >= 0)) | ((left >= 0) & (right >= 0))), np.maximum.reduce((up, down, left, right)), t)
    c = Cel(w, h)
    c.fill(t >= 0, tree.ramp, quiet(t))
    return white(c, tree.seed, (tree.ramp,)) if snow else c


def wood(tree, w, h, foot, way, tilt, part=None, snow=False, twigs=True):
    """Its wood as it lies: `part` 'stem' the trunk alone with the stubs of its boughs, as one that has been limbed."""
    c = Cel(w, h)
    keep = tree.at[:, 2] >= HINGE - 1
    p = seen(over(tree.at, way, tilt), foot)
    r = tree.girth.copy()
    come = tree.come.copy()
    first = int(np.nonzero(keep)[0][0])
    come[first] = -1
    if part == 'stem':
        # The stubs: what grows out of the stem, for a few pixels.
        near = np.zeros(len(r), int)
        for i in range(tree.stems, len(r)):
            near[i] = near[tree.come[i]] + 1
        keep &= (np.arange(len(r)) < tree.stems) | ((near <= 3) & (r > .8))
    elif not twigs:
        keep &= r > .9
    idx = np.nonzero(keep)[0]
    back = {int(o): n for n, o in enumerate(idx)}
    at = p[idx]
    parents = np.array([back.get(int(come[o]), -1) for o in idx])
    boughs(c, at, parents, r[idx], tree.bark, snow, tree.seed, tree.bark if tree.bark == 'cinder' else 'timber')
    butt(c, tree, foot, way, tilt)
    return c


def butt(c, tree, foot, way, tilt):
    """The end of the trunk where it was cut, when one sees it: pale, a ring in it."""
    if tilt < 20 or way != 'n':
        return
    (x, y), r = seen(over([[0, 0, HINGE]], way, tilt), foot)[0], tree.r
    high = r * max(.35, np.sin(np.radians(tilt)))
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    d = np.hypot((xx - x) / (r + .2), (yy - y) / (high + .2))
    pale = ('straw', (4, 3)) if tree.bark != 'cinder' else ('cinder', (3, 2))
    c.fill(d < 1.25, tree.bark, 1)
    c.fill(d < 1, pale[0], np.where((d > .45) & (d < .75), pale[1][1], pale[1][0]))


def stump(tree, w, h, foot, snow=False):
    """What stays: a span of trunk on its roots, its top pale, a hinge of splinters where it tore."""
    c = Cel(w, h)
    x, y = foot
    for pts in roots(x, y, tree.r, int(tree.r * 1.9), int(tree.r * 1.8)):
        limb(c, pts, tree.bark)
    r = tree.r + .5
    limb(c, [(x, y - 1.5, r + .3), (x, y - HINGE + 1, r)], tree.bark, bark=tree.seed)
    yy, xx = np.mgrid[0:h, 0:w]
    d = np.hypot((xx - x) / (r + .1), (yy - y + HINGE) / (r * .72))
    pale = ('straw', 4, 3) if tree.bark != 'cinder' else ('cinder', 3, 2)
    c.fill(d < 1, pale[0], np.where((d > .42) & (d < .7), pale[2], pale[1]))
    if snow:
        c.fill(d < .95, 'snow', np.where(yy < y - HINGE, 5, 4))
    return c


def closed(c):
    """The line round it, and no notch of a pixel or two left in it."""
    c.outline()
    for isle, _ in isles(np.where(c.a, -1, 0)):
        if len(isle) < 3:
            for y, x in isle:
                c.dot(x, y, INK)
    return c


def dressed(tree, w, h, foot, way, tilt, look, part=None):
    """The whole of it at one moment: `look` summer, autumn, winter or spring; `part` 'stem' or 'crown' for what lies there."""
    leafless = look == 'winter' and tree.ramp == 'leaf' or not tree.leaves
    snow = look == 'winter' and tree.bark != 'cinder'
    c = Cel(w, h)
    if part == 'crown':
        body = wood(tree, w, h, foot, way, tilt, None, snow) if leafless else leaves(tree, w, h, foot, way, tilt, snow)
        stem = grow(wood(tree, w, h, foot, way, tilt, 'stem').a)
        if leafless:
            body.c = np.where(stem, -1, body.c)
        c.put(body, 0, 0)
    else:
        c.put(wood(tree, w, h, foot, way, tilt, part, snow), 0, 0)
        if part is None and not leafless:
            l = leaves(tree, w, h, foot, way, tilt, snow)
            for k in (2, 5):
                c.shade(np.any([move(l.a, 0, j) for j in range(1, k + 1)], axis=0), -1)
            c.put(l, 0, 0)
    if look in ('autumn', 'spring') and tree.ramp == 'leaf' and tree.leaves and part != 'stem':
        c = turned(c, {'autumn': tree.fall, 'spring': 'fresh'}[look], tree.seed, ('leaf',))
    return c


def ring(c, tree, foot, way='n', tilt=0):
    """Bertil's chalk: a band round the trunk at a hand's height, a little worn; it goes over with the tree."""
    low, high = (seen(over([[0, 0, z]], way, tilt), foot)[0] for z in (14, 18))
    along = (high - low) / max(np.hypot(*(high - low)), .01)
    across = np.array([-along[1], along[0]])
    for i in np.arange(-tree.r - 1, tree.r + 1.5, .5):
        for j in np.arange(0, 3, .5):
            px, py = np.round(low + along * j + across * i).astype(int)
            if (int(i) * 7 + int(j) * 3) % 11 and 0 <= px < c.w and 0 <= py < c.h and c.a[py, px] and c.c[py, px] // 8 in (RAMP[tree.bark], RAMP['timber']):
                c.dot(px, py, C('plaster', 5 if c.c[py, px] % 8 >= 3 else 4))
    return c


def trees_(bare=False):
    """`bare`, as winter has them: a few boughs one sees through, and the ash's bark brown like its neighbours'."""
    out = {}
    out['oak'] = Tree(84, 4.2, [(0, 0, 0), (1, 0, 14), (-1, 0, 30), (1, 0, 58)], [
        (1, -3, 52, 19, -.2), (22, 2, 41, 10, 0), (-20, 3, 43, 10, .02), (15, -3, 57, 13, .02), (3, 0, 71, 13, .12), (-14, 2, 62, 13, .14), (2, 9, 53, 13, .05), (-8, 9, 41, 10, .02), (11, 9, 42, 9, .05)], seed=311, twigs=6 if bare else 13)
    out['oak'].fall = ('rust', 'gold')
    out['ash'] = Tree(82, 3.2, [(0, 0, 0), (0, 0, 18), (1, 0, 40), (0, 0, 66)], [
        (0, -2, 50, 13, -.18), (11, 1, 44, 8, .02), (-11, 2, 41, 8, .04), (-8, 0, 58, 10, .14), (8, -1, 59, 9, .05), (0, 6, 50, 10, .06), (3, 6, 36, 7, .04)], bark='timber' if bare else 'khaki', seed=427, twigs=4 if bare else 13,
        dead=([64, (4, 0, 74), (9, 0, 82)], [62, (-3, 0, 72), (-5, 0, 80)], [70, (2, 0, 78), (1, 0, 86)], [72, (7, 0, 76), (14, 0, 78)]))
    out['ash'].fall = ('gold', 'late')
    out['fir'] = Tree(106, 3.6, [(0, 0, 0), (0, 0, 50), (0, 0, 102)], tiers=[(31, 11, 7)] + [(35 + i * 7.4, 17.5 - i * 1.66, 8.5 - i * .35) for i in range(10)], ramp='pine', tones=(0, 4), calm=.14, seed=515)
    out['yew'] = Tree(64, 5, [(0, 0, 0), (-1, 0, 14), (1, 0, 26), (0, 0, 48)], [
        (0, -3, 41, 17, -.25), (-18, 1, 35, 11, 0), (18, 1, 36, 11, -.02), (1, 0, 52, 13, .08), (-10, 3, 46, 11, .1), (10, 3, 45, 11, .02), (0, 7, 40, 12, .02)], ramp='pine', bark='russet', tones=(0, 4), calm=.12, seed=633)
    out['burnt'] = Tree(104, 5.6, [(0, 0, 0), (1, 0, 30), (-2, 0, 60), (1, 0, 96)], bark='cinder', seed=741, branches=(
        [52, (-10, 2, 62), (-18, 2, 74), (-19, 2, 82)], [44, (10, 2, 52), (20, 3, 58), (27, 3, 68)], [66, (9, -2, 76), (13, -2, 88)], [72, (-8, -3, 82), (-11, -3, 92)], [34, (-7, 4, 38), (-14, 5, 40)], [84, (5, 0, 92), (8, 0, 102)], [90, (-3, 0, 98), (-3, 0, 104)]))
    if bare:
        for name, full in trees_().items():
            out[name].whole = full.at
    return out


LOOKS = {'oak': ('summer', 'autumn', 'winter', 'spring'), 'ash': ('summer', 'autumn', 'winter', 'spring'), 'fir': ('summer', 'winter'), 'yew': ('summer', 'winter'), 'burnt': ('summer',)}


def room(tree, way, tilts=TILTS):
    """The canvas a tree needs as it goes that way, and its foot on it."""
    pts = np.concatenate([tree.whole] + [l[3] for l in tree.leaves])
    low, high = np.array([1e9, 1e9]), -np.array([1e9, 1e9])
    for tilt in tilts:
        p = seen(grounded(over(pts, way, tilt)), (0, 0))
        low, high = np.minimum(low, p.min(0)), np.maximum(high, p.max(0))
    low, high = np.minimum(low, (-12, -14)), np.maximum(high, (12, 2))
    low, high = np.floor(low) - 7, np.ceil(high) + 7
    return int(high[0] - low[0]), int(high[1] - low[1]), (int(-low[0]), int(-low[1]))


def standing(tree, look, marked=True):
    w, h, foot = room(tree, 'n', (0,))
    c = Cel(w, h)
    c.put(stump(tree, w, h, foot, look == 'winter' and tree.bark != 'cinder'), 0, 0)
    c.put(dressed(tree, w, h, foot, 'n', 0, look), 0, 0)
    closed(c)
    c.foot = foot
    return ring(c, tree, foot) if marked else c


def lying(tree, way, look, part):
    w, h, foot = room(tree, way, (LYING,))
    c = closed(dressed(tree, w, h, foot, way, LYING, look, part))
    c.foot = foot
    return ring(c, tree, foot, way, LYING) if part == 'stem' else c


def left(tree, look):
    foot = (15, 18)
    c = closed(stump(tree, 30, 22, foot, look == 'winter' and tree.bark != 'cinder'))
    c.foot = foot
    return c


def young(tree, share, look):
    """The same tree some years before: all of it `share` of its size, its leaves as big as ever."""
    small = Tree.__new__(Tree)
    small.__dict__.update(tree.__dict__)
    small.at, small.whole, small.girth = tree.at * share, tree.whole * share, np.maximum(tree.girth * share ** .8, .4)
    small.leaves = [(c * share, max(b * share, 2.5), l + .1, p * share, n) for c, b, l, p, n in tree.leaves]
    if share < .5:
        small.leaves = [(c, b, l, p[::max(1, int(.35 / share ** 1.5))], n[::max(1, int(.35 / share ** 1.5))]) for c, b, l, p, n in small.leaves]
    keep = np.ones(len(small.at), bool)
    w, h, foot = room(small, 'n', (0,))
    c = Cel(w, h)
    global HINGE
    kept, HINGE = HINGE, 0
    try:
        c.put(dressed(small, w, h, foot, 'n', 0, look), 0, 0)
    finally:
        HINGE = kept
    c.foot = foot
    return closed(c)


AGES = {1: .17, 2: .32, 3: .52, 4: .76}


def falls(job):
    """One way of coming down, its frames: the stump under the trunk till it is past it, then over its butt."""
    name, way, look = job
    tree = trees_(look == 'winter')[name]
    w, h, foot = room(tree, way)
    out = []
    base = stump(tree, w, h, foot, look == 'winter' and tree.bark != 'cinder')
    for tilt in TILTS:
        c = Cel(w, h)
        body = dressed(tree, w, h, foot, way, tilt, look)
        for one in (base, body) if tilt < 60 else (body, base):
            c.put(one, 0, 0)
        out.append(ring(closed(c), tree, foot, way, tilt).c)
    return name, way, look, foot, out


def stills(job):
    name, look = job
    tree = trees_(look == 'winter')[name]
    out = {name: standing(tree, look), name + '_tall': standing(tree, look, False), name + '_stump': left(tree, look)}
    for way in WAYS:
        out[name + '_stem_' + way] = lying(tree, way, look, 'stem')
        out[name + '_crown_' + way] = lying(tree, way, look, 'crown')
    if name != 'burnt':
        for n, share in AGES.items():
            out[name + '_young_%d' % n] = young(tree, share, look)
    return look, {k: (c.c, c.foot) for k, c in out.items()}


def cel(codes, foot):
    c = Cel(codes.shape[1], codes.shape[0])
    c.c = codes
    c.foot = foot
    c.c[[0, -1]] = -1
    c.c[:, [0, -1]] = -1
    return c


def packed():
    from multiprocessing import Pool
    with Pool(8) as pool:
        looks = {}
        jobs = [(n, look) for n in LOOKS for look in ('summer', 'autumn', 'winter', 'spring')]
        for look, got in pool.imap(stills, jobs):
            looks.setdefault(look, {}).update({k: cel(*v) for k, v in got.items()})
        facts = {k: (c, {'foot': list(map(int, c.foot))}) for k, c in looks['summer'].items()}
        pack('felled', facts, year=tuple(looks[look] for look in ('autumn', 'winter', 'spring')))
        sheets = {}
        for name, way, look, foot, out in pool.imap(falls, [(n, way, look) for n in LOOKS for look in LOOKS[n] for way in WAYS]):
            for k, c in enumerate(out):
                sheets.setdefault('fall_%s_%s' % (name, look), {})['%s_%d' % (way, k)] = (cel(c, foot), {'foot': list(map(int, foot))})
        for family, pieces in sheets.items():
            pack(family, pieces)


if __name__ == '__main__':
    import sys
    if len(sys.argv) == 1:
        packed()
        raise SystemExit
    all_ = trees_()
    names = sys.argv[2].split(',') if len(sys.argv) > 2 else list(all_)
    rows = []
    for n in names:
        tree = all_[n]
        ims = [standing(tree, look).image() for look in LOOKS[n]]
        for way in WAYS:
            w, h, foot = room(tree, way)
            for tilt in (26, 64, LYING):
                c = Cel(w, h)
                c.put(stump(tree, w, h, foot), 0, 0)
                c.put(dressed(tree, w, h, foot, way, tilt, 'summer'), 0, 0)
                ims.append(closed(c).image())
        rows.append(ims)
    width = max(sum(i.width + 2 for i in r) for r in rows)
    height = sum(max(i.height for i in r) + 2 for r in rows)
    sheet = Image.new('RGB', (width, height), (104, 164, 82))
    y = 0
    for r in rows:
        x = 0
        for i in r:
            sheet.paste(i, (x, y), i)
            x += i.width + 2
        y += max(i.height for i in r) + 2
    sheet.save(sys.argv[1])
    print(sheet.size)
