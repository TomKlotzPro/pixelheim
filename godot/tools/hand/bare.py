"""A broad-leaved tree without its leaves, grown from its own picture: its trunk stays, and where its crown was, boughs that
part and part again until they fill the same shape, each as thick as all it carries. Snow lies along the ones that can hold it."""
from trees import *

WOOD = [RAMP[n] for n in ('timber', 'plaster', 'cocoa', 'oak')]
LEAFY = [RAMP[n] for n in ('leaf', 'pine', 'tile', 'amber', 'petal', 'red', 'khaki', 'lilac', 'madder', 'mire')]


def reach_for(mask, starts, seed, apart, near, far, step=1.3, rise=.10):
    """Nodes (x, y) and the one each grew from: out of `starts` (stems already there) towards places strewn in `mask`, as wood does towards light."""
    g = rng(seed)
    ys, xs = np.nonzero(mask)
    want = np.empty((0, 2))
    for k in g.permutation(len(xs)):
        p = np.array([xs[k], ys[k]], float)
        if not len(want) or ((want - p) ** 2).sum(1).min() >= apart ** 2:
            want = np.vstack([want, p])
    at, come = [], []
    for way in starts:
        for i, p in enumerate(way):
            come.append(len(at) - 1 if i else -1)
            at.append(np.array(p, float))
    for _ in range(200):
        if not len(want):
            break
        nodes = np.array(at)
        d = np.sqrt(((want[:, None] - nodes[None]) ** 2).sum(2))
        close = d.argmin(1)
        pull = {}
        for w, n in enumerate(close):
            if d[w, n] < far:
                pull.setdefault(int(n), []).append((want[w] - nodes[n]) / max(d[w, n], .01))
        grew = False
        for n, ways in pull.items():
            way = np.sum(ways, 0) + np.array([0, -rise * len(ways)]) + g.normal(0, .10, 2)
            long = np.hypot(*way)
            if long < .2:
                continue
            new = nodes[n] + way / long * step
            if (((np.array(at) - new) ** 2).sum(1) < (step * .6) ** 2).any():
                continue
            at.append(new)
            come.append(n)
            grew = True
        if not grew:
            break
        nodes = np.array(at)
        want = want[np.sqrt(((want[:, None] - nodes[None]) ** 2).sum(2)).min(1) > near]
    return np.array(at), np.array(come)


def thick(at, come, base, stems, tip=.40, power=2.15):
    """How thick each node is: as all that grows from it together, the trunk's own `base` at its foot."""
    r = np.zeros(len(at))
    kids = [[] for _ in at]
    for i, c in enumerate(come):
        if c >= 0:
            kids[c].append(i)
    for i in range(len(at) - 1, -1, -1):
        r[i] = tip if not kids[i] else sum(r[k] ** power for k in kids[i]) ** (1 / power)
    most = r[0]
    return tip + (r - tip) * (base - tip) / max(most - tip, .01)


def twig(c, x0, y0, x1, y1, code):
    """A line that turns by the side, never by a corner: a thin bough holds together."""
    x, y = round(x0), round(y0)
    c.dot(x, y, code)
    while (x, y) != (round(x1), round(y1)):
        if abs(x1 - x) > abs(y1 - y):
            x += 1 if x1 > x else -1
        else:
            y += 1 if y1 > y else -1
        c.dot(x, y, code)


def boughs(c, at, come, r, ramp='timber', snow=True, seed=1, ends='timber'):
    """The wood drawn: twigs a pixel wide and dark, limbs of two, boughs round and lit on their upper left, with their line; and
    the snow that lies on them."""
    fine, mid, great = Cel(c.w, c.h), Cel(c.w, c.h), Cel(c.w, c.h)
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    for i in np.argsort(r):
        if come[i] < 0:
            continue
        (x0, y0), (x1, y1) = at[come[i]], at[i]
        if r[i] < .95:
            (twig if r[i] > .52 else Cel.line)(fine, x0, y0, x1, y1, C(ends, 2 if r[i] > .74 else 1))
        elif r[i] < 1.45:
            mid.line(x0 + .5, y0 + .5, x1 + .5, y1 + .5, C(ramp, 1))
            mid.line(x0 - .5, y0 - .5, x1 - .5, y1 - .5, C(ramp, 3))
        else:
            for f in (0, .5):
                x, y = at[i] * (1 - f) + at[come[i]] * f
                u = ((xx - x) * .9 + (yy - y) * .45) / r[i]
                great.fill(np.hypot(xx - x, yy - y) < r[i], ramp, np.array((4, 3, 2, 1))[np.digitize(u, [-.42, .18, .62])])
    c.put(fine, 0, 0)
    c.put(mid, 0, 0)
    c.c = np.where(grow(great.a) & ~great.a & ~c.a, INK, c.c)
    c.put(great, 0, 0)
    if not snow:
        return c
    wood = fine.a | mid.a | great.a
    lies = noise(c.h, c.w, 5, seed + 3)
    on = np.zeros_like(wood)
    for y, x in np.argwhere(wood & ~move(wood, 0, 1)):
        if not (1 < x < c.w - 2 and y > 2):
            continue
        level = wood[y, x - 1] and not wood[y - 1, x - 1], wood[y, x + 1] and not wood[y - 1, x + 1]
        if (great.a[y, x] or mid.a[y, x]) and lies[y, x] > .22 or fine.a[y, x] and any(level) and lies[y, x] > .5:
            on[y, x] = True
    for y, x in np.argwhere(on):
        if great.a[y, x]:
            c.dot(x, y, C('snow', 4)); c.dot(x, y - 1, C('snow', 5))
        else:
            c.dot(x, y - 1, C('snow', 5 if mid.a[y, x] else 4))
    return c


def bare(tree, seed, snow=True, ramp='timber', apart=None, shown=False):
    """`tree`, a finished cel, with nothing on it. `shown`: half of it was bare already, and that wood stays."""
    leaf = tree.a & np.isin(tree.c // 8, LEAFY)
    wood = tree.a & np.isin(tree.c // 8, WOOD)
    x0, foot = max(0, tree.foot[0] - 9), tree.foot[1]
    y = foot - 5
    while y > 2 and wood[y, x0:x0 + 19].sum() >= 2:
        y -= 1
    y += 1
    on = np.nonzero(wood[y + 1, x0:x0 + 19])[0] + x0
    x = on.mean()
    girth = [wood[j, int(max(0, tree.foot[0] - 6)):tree.foot[0] + 7].sum() / 2 for j in range(y + 3, max(foot - 7, y + 4))]
    half = max(min(len(on) / 2, np.median(girth)), 1.2)
    out = Cel(tree.w, tree.h)
    low = shown | (np.mgrid[0:tree.h, 0:tree.w][0] >= y)
    body = tree.a & ~leaf & low & (tree.c != INK)
    near = grow(grow(body))
    out.c = np.where(body | (tree.a & (tree.c == INK) & low & near), tree.c, -1)
    moss = leaf & low & (move(body, 1, 0) | move(body, -1, 0)) & (np.mgrid[0:tree.h, 0:tree.w][0] > y + 6)
    out.c = np.where(moss, C('timber', 3), out.c)
    crown_at = leaf & ~grow(~tree.a)
    top = int(np.nonzero(leaf.any(1))[0].min())
    centre = np.nonzero(leaf.any(0))[0].mean()
    lean = np.clip((centre - x) * .25, -3, 3)
    size = int(leaf.sum())
    apart = apart or (2.7 if size > 2200 else 2.45 if size > 1000 else 2.25)
    starts = [] if shown else [[(x, y + 2), (x + lean * .3, y), (x + lean * .7, y - 2), (x + lean, y - 4)]]
    for isle, _ in isles(np.where(wood & low & grow(leaf), 0, -1)):  # a bough that shows outside the crown goes on into it
        py, px = np.mean(isle, 0)
        if shown or abs(px - x) > half + 4:
            starts.append([(px, py)])
    half = 1.7 if shown else half
    at, come = reach_for(crown_at, starts, seed, apart, near=apart * .95, far=max(12, (y - top) * .4))
    boughs(out, at, come, thick(at, come, half, starts), ramp, snow, seed)
    out.foot = tree.foot
    return out


if __name__ == '__main__':
    import pickle
    import sys
    p = pickle.load(open(sys.argv[1], 'rb'))
    names = 'oak_1 oak_2 oak_3 oak_4 oak_small_1 oak_small_2 oak_small_3 birch_1 birch_2 autumn_1 autumn_2 autumn_3 apple orchard_apple orchard_pear orchard_cherry orchard_plum orchard_apple_2 oak_great'.split()
    cells = []
    for k, n in enumerate(names):
        cel = p[n][0]
        b = bare(cel, 11 + k, ramp='plaster' if n.startswith('birch') else 'timber')
        im = Image.new('RGBA', (cel.w * 2 + 6, cel.h + 4), (214, 226, 238, 255))
        a, z = cel.image(), b.image()
        im.alpha_composite(a, (1, 2)); im.alpha_composite(z, (cel.w + 4, 2))
        cells.append(im)
    x = y = row = 0
    sheet = Image.new('RGB', (560, 400), (160, 180, 150))
    for im in cells:
        if x + im.width > 560:
            x, y, row = 0, y + row, 0
        sheet.paste(im, (x, y)); x += im.width; row = max(row, im.height)
    big(sheet, 3).save(sys.argv[2])
