"""What stands in the land, in autumn and in winter: kit.pack asks `year` for every family of OUTDOORS, so whatever is painted
there has its seasons without a line of its own. Winter lies on what each cel remembers looks up: the roofs (Cel.roof, laid by
masonry's tiled and straw), the ledges (Cel.up), and the tops of whatever stands free; it never covers what shines at night.
Autumn turns what climbs the walls. python -B snow.py <family> [piece...]: how they look, enlarged, in the temporary folder."""
import re
from bare import bare
from kit import *
from masonry import SUNNY

OUTDOORS = ('houses_town', 'houses_grown', 'houses_homes', 'houses_quarter', 'houses_hero', 'houses_hubs', 'houses_castle', 'houses_sites', 'houses_pets', 'houses_bank', 'things', 'places', 'royal', 'steads', 'tents',
            'headframe', 'hill', 'neighbours', 'quarter_yard', 'pets_yard', 'signs', 'story')
SNOW = RAMP['snow']
# Left as they are: what hangs in the wind or lies flat, what burns, what is picked up.
CLEAR = ('garland', 'find_', 'egg', 'leg', 'letter', 'hopscotch', 'garden_gravel', 'mother_carpet', 'washing', 'bridge_rope', 'nets', 'wall_net', 'coins', 'doorstep', 'cheese', 'camp', 'cook_', 'fire_bowl',
         'brazier', 'wheel_', 'rope', 'pouch', 'bottle_line', 'window_box')
# Where whatever is green grows: under snow in winter, over in autumn but for the EVERGREEN ones.
GROWN = ('castle_ruin', 'raised_castle', 'ruin_', 'burnt_mill', 'gate_town', 'quarter_cherry', 'tower', 'wreck_cart')
EVERGREEN = ('flowerbed', 'garden_', 'kitchen_garden', 'planter', 'pot_', 'bed_', 'quarter_flowers', 'cave_', 'lantern_tree', 'kite_tree', 'yew', 'orange', 'urn', 'spring', 'standing', 'shrine_road', 'statue_fallen')
GREEN = [r for r in range(len(NAMES)) for red, green, blue in [DAY[r * 8 + 3].astype(int)[:3]] if green > red * 1.02 and green > blue * 1.2]
BLOOM = [RAMP[n] for n in ('red', 'petal', 'blue', 'lilac', 'flame', 'amber', 'madder', 'plaster')]


def reach(mask, side):
    """How far each pixel of a mask is from its edge on that side ('down', 'up', 'left', 'right'): 1 on the edge, 0 outside."""
    m = {'down': mask[::-1], 'up': mask, 'left': mask.T, 'right': mask.T[::-1]}[side]
    out, run = np.zeros(m.shape, int), np.zeros(m.shape[1], int)
    for y, row in enumerate(m):
        run = np.where(row, run + 1, 0)
        out[y] = run
    return {'down': out[::-1], 'up': out, 'left': out.T, 'right': out[::-1].T}[side]


def closed(m, by):
    """Its holes and its nicks filled, up to `by` px from either side."""
    big_ = np.pad(m, by + 1)
    for _ in range(by):
        big_ = grow(big_)
    for _ in range(by):
        big_ = ~grow(~big_)
    return m | big_[by + 1:-by - 1, by + 1:-by - 1]


def lips(n, seed, deep, wide=(4, 9)):
    """Where snow ends: round lips of all sizes, side by side, 0 to `deep` px down. One for each of `n` columns."""
    g, out, x, xs = rng(seed), np.zeros(n), -4., np.arange(n)
    while x < n:
        r, d = g.uniform(*wide), g.uniform(.3, 1) * deep
        out = np.maximum(out, d * np.sqrt(np.clip(1 - ((xs - x - r) / r) ** 2, 0, 1)))
        x += r * 1.75
    return np.round(out).astype(int)


def again(c):
    out = Cel(c.w, c.h)
    out.c, out.glow, out.roof, out.slope, out.leafy, out.ups = c.c.copy(), c.glow.copy(), c.roof, c.slope, c.leafy, c.ups
    out.foot = getattr(c, 'foot', None)
    return out


def coat(c, seed, warm=()):
    """The roofs' snow: thick and soft, its lip a row of lobes over the last tiles, its form the roof's own light and shade,
    bright on the crest, blue in the hollows; blown off here and there, gone round a chimney that draws (`warm`: x, y)."""
    seen = (c.roof >= 0) & (c.c // 8 == c.roof // 8) & c.a
    if seen.sum() < 40:
        return np.zeros_like(seen)
    h, w = c.h, c.w
    yy, xx = np.mgrid[0:h, 0:w]
    same = np.isin(c.c // 8, np.unique(c.roof[c.roof >= 0] // 8)) & c.a & (c.roof != -2)
    m = closed(seen, 2)
    for _ in range(5):  # the ridge's own tiles, laid over the last course
        m |= move(m, 0, -1) & same
    m = closed(m, 1) & (c.glow < 0) & c.a & (c.c != INK)
    # each slope as it lies to the light, and where one meets the next
    side = np.where(m & seen, c.slope, -1)
    for _ in range(12):
        for dx, dy in ((0, 1), (1, 0), (-1, 0), (0, -1)):
            side = np.where(m & (side < 0), move(side, dx, dy, -1), side)
    lit = np.zeros((h, w))
    for one in np.unique(side[side >= 0]):
        of = seen & (c.slope == one)
        lit[side == one] = (c.roof[of] % 8).mean() / SUNNY.get(NAMES[int(np.median(c.roof[of] // 8))], 3.6) if of.any() else .8
    fold = lambda dx, dy: (side >= 0) & (move(side, dx, dy, -1) >= 0) & (move(side, dx, dy, -1) != side)
    down, up, right = reach(m, 'down'), reach(m, 'up'), reach(m, 'right')
    tall = down + up - 1
    lip = 5 - lips(w, seed, 4)[None, :]
    keep = np.where(tall < 9, np.minimum(lip, 2), np.minimum(lip, tall // 4 + 1))
    s = m & (down > keep)
    # blown off here and there, never on the crest; and warm by the chimney
    worn = noise(h, w, 19, seed + 5, 7)
    s &= ~((worn > .84) & (up > 7) & (down > keep + 3))
    for x, y in warm:
        near = np.hypot((xx - x) / 1.25, yy - y) + 2.4 * noise(h, w, 4, seed + 6)
        s &= ~((near < 9) & (up > 3))
    s = closed(s, 1) & m
    for part, least, lies in ((s, 12, False), (m & ~s & (down > keep), 34, True)):  # no crumb of snow, no pinhole in it
        for isle in isles_of(part):
            if len(isle) < least:
                s[tuple(np.array(isle).T)] = lies
    # and it stands above the crest
    high = np.round(1.6 + .9 * np.sin(np.arange(w) / 6.3 + seed) + noise(1, w, 7, seed + 7)[0]).astype(int)
    crest = s & ~move(s, 0, 1)
    for j in range(1, 4):
        over = move(crest, 0, -j) & (high[None, :] >= j) & (~c.a | (c.c == INK)) & (np.minimum(reach(s, 'left'), reach(s, 'right')).max(0)[None, :] > j)
        over[:2] = over[:, :2] = over[:, -2:] = False
        s |= over & (move(s, 0, -1))
    down, up, right = reach(s, 'down'), reach(s, 'up'), reach(s, 'right')
    soft, fine = noise(h, w, 17, seed + 1, 8), noise(h, w, 5, seed + 2, 3)
    dim = lit < .6
    t = np.where(soft > .6, 5, np.where(soft < .34, 3, 4)) - dim
    t = np.where(dim & (soft < .5), np.minimum(t, 2 + (fine > .4)), t)
    t = np.where((down <= 5 + 3 * fine) & (down + up > 8), np.minimum(t, 3), t)
    t = np.where(up <= 2, np.where(dim, 4, 5), t)
    t = np.where(fold(1, 0) | fold(0, 1), np.where(dim, 2, 3), t)  # the valley's blue thread, and the ridge that comes towards us
    t = np.where(fold(-1, 0) & ~dim & move(dim, -1, 0), 5, t)
    t = np.where((down <= 3) & (down + up > 6), 2, t)
    t = np.where((down <= 1) & (up > 2), 1 + (down + up < 8), t)
    c.shade((move(s, 0, 1) | move(s, 0, 2)) & ~s & m, -1)
    c.fill(s, 'snow', tidy(np.maximum(t, 1).astype(int), s, 2))
    c.c = np.where(grow(s) & ~c.a, INK, c.c)
    return s | m


def isles_of(m):
    """The parts of a mask, each a list of its pixels."""
    left, out = m.copy(), []
    for y, x in np.argwhere(m):
        if not left[y, x]:
            continue
        left[y, x], todo, isle = False, [(y, x)], []
        while todo:
            a, b = todo.pop()
            isle.append((a, b))
            for p, q in ((a + 1, b), (a - 1, b), (a, b + 1), (a, b - 1)):
                if 0 <= p < m.shape[0] and 0 <= q < m.shape[1] and left[p, q]:
                    left[p, q] = False
                    todo.append((p, q))
        out.append(isle)
    return out


def icicles(c, roof, seed):
    """A few, in twos and threes, under the eaves, where a wall is behind them."""
    g = rng(seed)
    foot = roof & ~move(roof, 0, -1)
    x = int(g.integers(3, 16))
    while x < c.w - 3:
        for i in range(int(g.integers(1, 4))):
            at = x + i * 3
            if at < c.w - 1 and foot[:, at].any():
                y = int(np.nonzero(foot[:, at])[0].max()) + 1
                while y < c.h - 8 and c.c[y, at] == INK:
                    y += 1
                n = int(g.integers(2, 7))
                if y > 2 and c.c[y - 1, at] == INK and (c.c[y:y + n + 2, at] > INK).all() and (c.glow[y:y + n, at] < 0).all():
                    for j in range(n):
                        c.dot(at, y + j, C('snow', 5 if j in (0, n - 1) else 4))
                        if n > 4 and j < n - 3:
                            c.dot(at + 1, y + j, C('snow', 2))
        x += int(g.integers(14, 34))


def ledges(c, was, seed):
    """On what the painter said looks up, where it is still seen: a pixel or two, thicker towards one end."""
    n = noise(c.h, c.w, 4, seed, 30)
    for (x, y), (code, deep) in was.ups.items():
        if not (1 < x < c.w - 2 and 2 < y < c.h - 1) or was.c[y, x] != code or was.glow[y, x] >= 0 or n[y, x] < .2:
            continue
        for j in range(deep + (n[y, x] > .62)):
            if y - j > 1 and was.glow[y - j, x] < 0:
                c.dot(x, y - j, C('snow', 5 if j == deep - 1 + (n[y, x] > .62) else 4))
                if not was.a[y - j - 1, x]:
                    c.dot(x, y - j - 1, INK)


def caps(c, seed, off, sink=1, most=4):
    """On the tops of what stands free: a round cap on every ledge of its outline, thicker where it is wide. `off`: none here."""
    a, before = c.a.copy(), c.c.copy()
    body = a & (c.c != INK)
    g = rng(seed)
    top = a & ~move(a, 0, 1) & ~off
    done = np.zeros_like(top)
    for x, y in np.argwhere(top.T):  # from the left, so that a slope is walked from its foot
        if done[y, x]:
            continue
        ledge = [(x, y)]
        done[y, x] = True
        while True:  # along it, a step up or down at a time
            px, py = ledge[-1]
            on = next(((px + 1, py + d) for d in (0, -1, 1) if px + 1 < c.w and 0 <= py + d < c.h and top[py + d, px + 1] and not done[py + d, px + 1]), None)
            if on is None:
                break
            done[on[1], on[0]] = True
            ledge.append(on)
        n = len(ledge)
        if n < 3:
            continue
        high, drip = min(most, 1 + n / 9), 0
        deep = sink + min(3, n // 12)  # what is wide is a roof, or as good as one
        for i, (px, py) in enumerate(ledge):
            u = (2 * i + 1 - n) / (n + 1)
            ink = 1 if c.c[py, px] == INK or (c.c[py, px] < 0) else 0
            run = 0
            while py + ink + run < c.h and body[py + ink + run, px]:
                run += 1
            if run < 2 or (c.glow[py:py + ink + 3, px] >= 0).any():
                continue
            drip = max(0, min(2, drip + int(g.integers(-1, 2)))) if n > 5 else 0
            rise = int(round(high * max(0, 1 - abs(u) ** 4)))
            y0 = max(2, py + ink - rise)
            foot = py + ink + min(deep + drip // 2, max(0, run // 3))
            if not 1 < px < c.w - 2:
                continue
            for y_ in range(y0, foot):
                t = 5 if y_ < y0 + 2 else 4
                c.dot(px, y_, C('snow', max(1, (3 if y_ == foot - 1 and foot - y0 > 1 else t) - (u > .55) - (u > .8))))
            if not c.a[y0 - 1, px]:
                c.dot(px, y0 - 1, INK)
    white = (c.c // 8 == SNOW) & (c.c != before)
    c.c = np.where(grow(white) & ~c.a, INK, c.c)
    c.c[0], c.c[-1], c.c[:, 0], c.c[:, -1] = -1, -1, -1, -1


def foliage(c, all_):
    """What climbs or hangs, as the painter said; with `all_`, whatever is green (a door and a cloth can be, on a house)."""
    return c.a & ((c.leafy >= 0) & (c.c // 8 == c.leafy // 8) | all_ & np.isin(c.c // 8, GREEN))


def frosted(c, was, roof, all_):
    """Leaves that stay: the lit ones are under snow, the rest go dark; no flower is out."""
    leaf = foliage(was, all_) & ~roof
    c.c = np.where(leaf & (c.c == was.c), np.where(was.c % 8 >= 5, C('snow', 5), np.where(was.c % 8 == 4, C('snow', 3), C('pine', 1) + np.minimum(was.c % 8, 3) - 1)), c.c)
    petal = np.isin(was.c // 8, BLOOM if all_ else BLOOM[:2]) & (grow(grow(grow(leaf))) if all_ else grow(leaf))
    c.c = np.where(petal & (c.c == was.c), C('snow', 3) + np.minimum(was.c % 8, 2), c.c)
    grass = was.a & (was.c // 8 == RAMP['grass']) & ~roof  # what leans on a wall's foot is a little drift
    c.c = np.where(grass, C('snow', 0) + np.clip(was.c % 8 + 2, 3, 5), c.c)


def winter(name, was, facts):
    if (was.c // 8 == SNOW).sum() > 40 or name.startswith(CLEAR):  # it has had its snow from the painter, or wants none
        return was
    seed = sum(map(ord, name))
    if name == 'quarter_cherry':  # in flower most of the year, but not in this
        full = again(was)
        full.c = np.where(was.c // 8 == RAMP['petal'], np.where(np.arange(was.h)[:, None] < was.foot[1] - 12, C('leaf', 3), -1), was.c)
        return bare(full, seed)
    c = again(was)
    flues = [(int(q[0]), int(q[1])) for q in facts.get('chimneys', []) if q]
    warm = []
    for x, y in flues:  # where each goes through the roof
        on = np.nonzero((was.roof >= 0)[y:, min(x, c.w - 1)])[0]
        warm.append((x, y + int(on[-1]) if len(on) else y + 20))
    frosted(c, was, was.roof >= 0, name.startswith(GROWN + EVERGREEN))
    if name == 'knoll':  # the land's own grass, under the land's own snow
        c.c = np.where(was.c // 8 == RAMP['dryish'], C('snow', 0) + np.clip(was.c % 8 + 1, 2, 5), c.c)
        return c
    if re.match(r'(rampart|fort)_\d', name):  # a wall's cells join: snow on their ledges alone
        ledges(c, was, seed)
        return c
    roof = coat(c, seed, warm)
    off = roof.copy()
    for x, y in flues:
        off[:y + 8, max(0, x - 11):x + 12] = True
    sway = facts.get('sway') or []
    for x, y, w, h in sway if sway and isinstance(sway[0], (list, tuple)) else [sway] if sway else []:  # a flag shakes it off
        off[max(0, y - 1):y + h + 1, max(0, x - 1):x + w + 1] = True
    if roof.any():
        icicles(c, roof, seed + 1)
    caps(c, seed + 2, grow(grow(off)))
    ledges(c, was, seed + 3)
    return c


def autumn(name, was, facts):
    """What climbs a wall turns, each house its own red or gold; what is sown in its boxes has gone over."""
    c = again(was)
    seed = sum(map(ord, name))
    grass = was.a & (was.c // 8 == RAMP['grass'])
    c.c = np.where(grass, C('dryish', 0) + np.minimum(was.c % 8, 5), c.c)
    leaf = foliage(was, name.startswith(GROWN)) & ~(was.roof >= 0)
    if leaf.sum() < 12 or name.startswith(EVERGREEN):
        return c
    ways = ((('madder', (0, 1, 1, 2, 3, 3, 4)), ('tile', (1, 1, 2, 3, 4, 5, 5))), (('russet', (0, 1, 2, 3, 4, 5, 5)), ('amber', (0, 1, 2, 3, 4, 4, 5))), (('dry', (0, 0, 1, 2, 3, 4, 5)), ('amber', (0, 1, 2, 3, 4, 4, 5))))[seed % 3]
    spots = noise(c.h, c.w, 7, seed) > .55
    looks = [np.array([C(ramp, t) for t in tones]) for ramp, tones in ways]
    c.c = np.where(leaf, np.where(spots, looks[1][was.c % 8 % 7], looks[0][was.c % 8 % 7]), c.c)
    return c


def year(family, pieces):
    """Every piece of `family` in autumn, then in winter; nothing for a family that has no seasons."""
    if family not in OUTDOORS:
        return ()
    out = []
    for look in (autumn, winter):
        out.append({name: [look(name, c, facts) for c in cels] if isinstance(cels, list) else look(name, cels, facts) for name, (cels, facts) in pieces.items()})
    return out


if __name__ == '__main__':
    import sys
    import tempfile
    d = json.load(open(os.path.join(WORLD, sys.argv[1] + '.json')))
    sheet = Image.open(os.path.join(WORLD, sys.argv[1] + '.png')).convert('RGBA')
    names, k = sys.argv[2:] or list(d), 3
    x = y = row = 0
    out = Image.new('RGB', (620, 6000), (60, 50, 70))
    for n in names:
        px, py, w, h = d[n]['at']
        for band, back in ((0, (104, 164, 82)), (1, (160, 150, 82)), (2, (208, 222, 236))):
            if x + w + 2 > 620:
                x, y, row = 0, y + row, 0
            one = Image.new('RGBA', (w, h), back + (255,))
            one.alpha_composite(sheet.crop((px + band * BAND, py, px + band * BAND + w, py + h)))
            out.paste(one, (x, y))
            x, row = x + w + 2, max(row, h + 2)
    big(out.crop((0, 0, 620, y + row)), k).save(os.path.join(tempfile.gettempdir(), 'snow_%s.png' % sys.argv[1]))
