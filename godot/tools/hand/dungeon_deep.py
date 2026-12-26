"""The rock the rooms under the ground were cut in, as one half sees it past their walls: a section through it, as a spade leaves one.
One picture a look, 128 px square, closed on itself both ways (`deep`), hardly lighter than its dark; the game lays it behind every coping and lets it go under with the distance."""
from kit import *
from dungeon_rock import *

BED = np.arange(W)


def bent(seed, *swings):
    """How far each column's beds lie above or below their place: `swings`: (how many round the block, how high)."""
    g = rng(seed)
    x = np.arange(W) * 2 * np.pi / W
    return sum(high * np.sin(x * n + g.uniform(0, 6.28)) for n, high in swings)


def beds(u, thick):
    """Which bed each pixel is in, and how deep under its top; `u`: its height once the rock is laid flat again."""
    ends = np.cumsum((0,) + tuple(thick))
    assert ends[-1] == W
    u = np.mod(u, W)
    k = np.searchsorted(ends, u, 'right') - 1
    return k, u - ends[k]


def lip(b, k, wide=1):
    """The top line of whatever `k` numbers, where it changes from the pixel above it."""
    out = np.zeros(k.shape, bool)
    for n in range(wide):
        out |= k != np.roll(k, 1 + n, 0)
    return b.whole(out)


def mine_deep():
    """Beds the mountain folded, and broke: they jump where it slipped. One of them is what they came for."""
    b, y = Band(W), np.mgrid[0:W, 0:W][0]
    x = np.mgrid[0:W, 0:W][1]
    slip = np.where((x > 37 + 9 * np.sin(y * np.pi / 64)) & (x < 91 + 7 * np.sin(y * np.pi / 64 + 2)), 11, 0)
    u = y + np.round(bent(201, (1, 7), (2, 3), (5, .8)))[None, :] + slip
    thick = (15, 8, 21, 6, 13, 10, 19, 7, 16, 13)
    k, down = beds(u, thick)
    tone = np.array((1, 2, 1, 0, 2, 1, 0, 2, 1, 0))[k]
    # each bed breaks its own way: long slabs in the thick ones, short in the thin
    long = np.array((23, 11, 31, 9, 17, 14, 27, 8, 21, 16))[k]
    joint = (np.mod(x + k * 13 + 3 * np.sin(k * 2.1 + down * .35), W) % long) < 1
    b.fill(b.yy >= 0, 'lode', b.whole(tone))
    b.fill(b.whole(joint & (ring(W, 9, 13, 202) > .42)), 'lode', b.whole(np.maximum(tone - 1, 0)))
    top = lip(b, k)
    b.fill(top & b.whole(ring(W, 13, 9, 203) > .45), 'lode', b.whole(np.minimum(tone + 1, 3)))
    b.fill(top & b.whole(ring(W, 13, 9, 203) < .3), 'lode', 0)
    seam = b.whole((k == 3) | ((k == 2) & (down > 17 + 3 * ring(W, 3, 7, 204))))
    b.fill(seam, 'blackiron', b.whole(np.where(ring(W, 17, 21, 205) > .55, 2, 1)))
    b.fill(seam & ~move(seam, 0, 1), 'blackiron', 0)
    g, inside = rng(206), np.argwhere(seam[M:M + W, M:M + W] & ~lip(b, k)[M:M + W, M:M + W])
    for i in g.choice(len(inside), 9, replace=False):  # what one follows it for
        for ((px, py),) in b.each(tuple(inside[i][::-1])):
            b.dot(px, py, C('blue', 2)); b.dot(px + 1, py, C('blue', 1)); b.dot(px, py + 1, C('blue', 0))
    return b


def crypt_deep():
    """Packed earth over four hundred years of a garrison: a bed of river stones, and the roots of what grows in the yard."""
    b, (y, x) = Band(W), np.mgrid[0:W, 0:W]
    u = y + np.round(bent(211, (1, 4), (3, 2)))[None, :] + np.round(3 * ring(W, 6, 9, 212))
    k, down = beds(u, (34, 17, 41, 36))
    tone = np.array((0, 1, 0, 1))[k]
    b.fill(b.yy >= 0, 'mould', b.whole(tone))
    # it was thrown down by the barrow: lens after lens
    lens = .55 * ring(W, 21, 5, 213) + .45 * ring(W, 32, 9, 214)
    b.fill(b.whole(lens > .62), 'mould', b.whole(tone + 1))
    b.fill(b.whole(lens < .33), 'mould', b.whole(np.maximum(tone - 1, 0)))
    tidy_band(b, 3)
    g = rng(215)
    for i in range(26):
        px = i * W / 26 + g.uniform(-1.5, 1.5)
        for row in range(2):
            w, h = g.uniform(4, 8.5), g.uniform(3.4, 6)
            cx, cy = px + row * 2.4, 40 + row * 6 - bent(211, (1, 4), (3, 2))[int(px) % W] + g.uniform(-1.6, 1.6)
            pebbled(b, cx, cy, w, h, 'mould', 2 if g.random() < .7 else 3, g)
    for cx, cy, w, h in ((14, 84, 9, 7), (71, 98, 12, 8), (103, 78, 8, 6), (47, 14, 7, 5), (92, 14, 10, 7), (33, 112, 6, 5), (118, 116, 7, 5)):
        pebbled(b, cx, cy, w, h, 'mould', 2, g)
    for x0, y0, long, seed in ((58, 52, 40, 1), (112, 50, 34, 2), (24, 96, 30, 3), (84, 104, 38, 4)):
        rootlet(b, x0, y0, long, seed)
    return b


def rootlet(b, x, y, long, seed, wide=2, way=1.5):
    """It feels its way down round what it meets, and thins, and parts."""
    g = rng(300 + seed)
    for i in range(long):
        a = way + .8 * np.sin(i * .16 + seed) + g.normal(0, .15)
        x, y = x + np.cos(a), y + np.sin(a) * .9
        w = wide if i < long * .45 else 1
        for ((px, py),) in b.each((x % W, y % W)):
            b.dot(px, py, C('mould', 4 if w == 2 else 3))
            if w == 2:
                b.dot(px + 1, py, C('mould', 2))
        if wide == 2 and i in (long // 3, long * 3 // 5):
            rootlet(b, x, y, long // 3, seed * 7 + i, 1, way + (.9 if i == long // 3 else -.9))


def pebbled(b, cx, cy, w, h, ramp, tone, g):
    """One stone in the ground: its top in what light there is, its seat dark."""
    a = np.linspace(0, 2 * np.pi, 7, endpoint=False) + g.uniform(0, 1)
    r = g.uniform(.8, 1.08, 7)
    for q in b.each(*[(cx + np.cos(t) * w / 2 * s, cy + np.sin(t) * h / 2 * s) for t, s in zip(a, r)]):
        m = poly(b.h, b.w, q)
        b.fill(grow(m) & ~m & ~move(m, 0, -1), ramp, 0)
        b.fill(m, ramp, tone); b.fill(m & ~move(m, 0, -1), ramp, tone - 1); b.fill(m & ~move(m, 0, 1) & ~(m & ~move(m, -1, 0)), ramp, tone + 1)


def sea_deep():
    """What the reef was: heads of coral that grew one on the other, each with its years in it, and the dark where the sea found a way between them."""
    b, g = Band(W), rng(226)
    b.fill(b.yy >= 0, 'abyss', 0)
    heads = []
    for row in range(7):  # the later ones stand on the earlier
        for i in range(4):
            heads.append(((i + .5 * (row % 2)) * W / 4 + g.uniform(-8, 8), row * W / 7 + g.uniform(-5, 5), g.uniform(15, 27), g.uniform(11, 20), int(g.integers(0, 9999))))
    laid = sorted(((x + ox + M, y + oy + M, w, h, s) for x, y, w, h, s in heads for ox in (-W, 0, W) for oy in (-W, 0, W)), key=lambda q: -q[1])
    for cx, cy, w, h, seed in laid:
        if not (-30 < cx < b.w + 30 and -30 < cy < b.h + 30):
            continue
        r, dx, dy = rng(seed), b.xx - cx, b.yy - cy
        lobes = 1 + .1 * np.sin(np.arctan2(dy, dx) * r.integers(3, 6) + r.uniform(0, 6))
        far = np.hypot(dx / w, dy / h) / lobes  # 1 at its skin
        years = np.floor(far * min(w, h) / 3.6 + r.uniform(0, 1))
        m = far < 1
        t = np.where((years % 2 == 0) | (r.random() < .35), 1, 2)
        t = np.where((dy > h * .35) | (dx > w * .6), 1, t)
        skin = m & (far > 1 - 1.5 / min(w, h))
        t = np.where(skin, np.where(dy < -h * .2, 3, np.where(dy > h * .3, 0, 2)), t)
        b.fill(grow(m) & ~m, 'abyss', 0)
        b.fill(m, 'abyss', t)
    tidy_band(b, 2)
    return b


def ice_deep():
    """How deep the ice goes: great clear planes, one behind the other, and where they crossed it whitened."""
    b, (y, x) = Band(W), np.mgrid[0:W, 0:W].astype(float)
    g = rng(231)
    p = g.uniform(0, W, (17, 2)); way = g.uniform(0, np.pi, 17)
    d = []
    for (cx, cy), a in zip(p, way):
        dx, dy = (x - cx + 64) % W - 64, (y - cy + 64) % W - 64
        d.append(np.maximum(np.abs(dx * np.cos(a) + dy * np.sin(a)) * 1.7, np.abs(-dx * np.sin(a) + dy * np.cos(a))) + .35 * np.hypot(dx, dy))
    k = np.argmin(np.array(d), 0)
    tone = g.choice([0, 0, 1, 1, 1, 2, 2], 17)[k]
    b.fill(b.yy >= 0, 'floe', b.whole(tone))
    edge = (k != np.roll(k, 1, 0)) | (k != np.roll(k, 1, 1))
    keep = ring(W, 7, 7, 232)
    b.fill(b.whole(edge & (keep > .5)), 'floe', b.whole(np.minimum(tone + 1, 3)))
    b.fill(b.whole(edge & (keep > .7)), 'floe', 4)
    tidy_band(b, 2)
    # a plane that turned as it froze shows the one behind it
    g = rng(233)
    for _ in range(9):
        cx, cy, a, long = g.uniform(0, W), g.uniform(0, W), g.choice([.5, .9, 2.2, 2.7]) + g.uniform(-.2, .2), g.uniform(9, 26)
        for (p0, p1) in b.each((cx, cy), (cx + np.cos(a) * long, cy + np.sin(a) * long)):
            n = int(long)
            for i in range(n):
                px, py = int(p0[0] + (p1[0] - p0[0]) * i / n), int(p0[1] + (p1[1] - p0[1]) * i / n)
                if 0 <= px < b.w - 1 and 0 <= py < b.h:
                    b.c[py, px] = shift(b.c[py, px], 1)
    return b


def vault_deep():
    """The mountain itself, black and close-grained, with gold running in it: that is why the kings dug here."""
    b, (y, x) = Band(W), np.mgrid[0:W, 0:W].astype(float)
    cloud = .6 * ring(W, 5, 4, 241) + .4 * ring(W, 11, 9, 242)
    b.fill(b.yy >= 0, 'marble', b.whole(np.select([cloud > .62, cloud > .45], [2, 1], 0)))
    tidy_band(b, 2)
    g = rng(243)

    def vein(px, py, way, long, wide, ramp, tones, seed):
        """It wanders off, thick here and a hair there, and throws a branch."""
        h, d = rng(seed), way
        pts = []
        for i in range(long):
            pts.append((px, py, wide * (.45 + .75 * abs(np.sin(i * .11 + seed)))))
            d = way + .75 * np.sin(i * .07 + seed * 1.7) + h.normal(0, .12)
            px, py = px + np.cos(d), py + np.sin(d)
        for i, (qx, qy, w) in enumerate(pts):
            thin = min(1, i / 9, (long - i) / 14)
            for ((cx, cy),) in b.each((qx % W, qy % W)):
                r = int(round(w * thin))
                t = tones[1] if w * thin > .8 * wide and h.random() < .9 else tones[0]
                if cx > 1 and cy > 1:
                    b.rect(int(cx), int(cy), int(cx) + max(0, r - 1), int(cy) + max(0, r - 1), C(ramp, t))
        return pts
    for i, (px, py, way, long, wide) in enumerate(((4, 18, .75, 118, 2.2), (70, 66, .55, 96, 1.7), (96, 4, 1.05, 74, 1.4))):
        run = vein(px, py, way, long, wide, 'oldgold', (2, 3), 11 + i * 7)
        for at, off in ((.3, -.7), (.62, .8)):
            qx, qy, _ = run[int(long * at)]
            vein(qx, qy, way + off, int(long * .3), 1, 'oldgold', (1, 2), 40 + i * 9 + int(at * 10))
    for i, (px, py, way, long) in enumerate(((40, 6, .9, 46), (8, 92, .5, 52), (84, 104, .8, 40), (52, 44, 1.1, 34))):
        vein(px, py, way, long, 1, 'marble', (3, 4), 80 + i)
    return b


def forge_deep():
    """The peak Morvax cut his forge in: basalt that cooled in columns, seen on their ends, and in some of the joints it never did cool."""
    b, (y, x) = Band(W), np.mgrid[0:W, 0:W].astype(float)
    g = rng(251)
    # nearly regular, as columns are: a lattice, shaken
    at = np.array([((i + .5 * (j % 2)) * W / 8 + g.uniform(-4, 4), j * W / 9 + g.uniform(-3.4, 3.4)) for j in range(9) for i in range(8)])
    round_ = lambda d: (d + W / 2) % W - W / 2
    d = np.sort(np.stack([np.hypot(round_(x - cx), round_(y - cy) * 1.12) for cx, cy in at]), 0)
    k = np.argmin(np.stack([np.hypot(round_(x - cx), round_(y - cy) * 1.12) for cx, cy in at]), 0)
    joint = d[1] - d[0] < 1.5
    tone = g.choice([1, 1, 2, 2, 2, 3], len(at))[k]
    b.fill(b.yy >= 0, 'cinder', b.whole(tone))
    # each end broke off at its own height: lit from the upper left, dark under the lower right
    b.fill(b.whole(ring(W, 17, 19, 252) + .02 * (round_(x - at[k][..., 0]) + round_(y - at[k][..., 1])) < .3), 'cinder', b.whole(np.minimum(tone + 1, 3)))
    b.fill(b.whole(ring(W, 13, 15, 253) - .02 * (round_(x - at[k][..., 0]) + round_(y - at[k][..., 1])) < .26), 'cinder', b.whole(np.maximum(tone - 1, 0)))
    tidy_band(b, 2)
    gap = b.whole(joint)
    b.fill(~gap & move(gap, 1, 0) & b.whole(ring(W, 11, 9, 254) > .35), 'cinder', b.whole(np.minimum(tone + 1, 4)))
    b.fill(~gap & move(gap, 0, 1) & b.whole(ring(W, 11, 9, 254) > .35), 'cinder', b.whole(np.minimum(tone + 1, 4)))
    b.fill(gap, 'cinder', 0)
    # where it is still hot: along two ways down through the rock
    heat = np.zeros((W, W))
    for px, py, way, long, seed in ((6, 20, .72, 92, 1), (84, 70, .35, 70, 2), (30, 96, -.5, 34, 3)):
        h, a = rng(260 + seed), way
        for i in range(long):
            a = way + .8 * np.sin(i * .09 + seed) + h.normal(0, .1)
            px, py = px + np.cos(a), py + np.sin(a)
            heat = np.maximum(heat, np.clip(1 - np.hypot(round_(x - px), round_(y - py)) / 9, 0, 1) * min(1, i / 12 + .3, (long - i) / 16 + .3))
    hot = joint & (heat > .22)
    b.fill(grow(b.whole(hot & (heat > .5))) & ~gap, 'ember', 1)
    b.fill(b.whole(hot), 'ember', b.whole(np.select([heat > .62, heat > .4], [4, 3], 2)))
    b.fill(b.whole(hot & (heat > .74)), 'flame', b.whole(np.where(heat > .88, 2, 1)))
    return b


DEEP = {'sea': sea_deep, 'crypt': crypt_deep, 'mine': mine_deep, 'ice': ice_deep, 'vault': vault_deep}


def forge(folder=WORLD):
    """Round Morvax's forge (scripts/room_yard.gd), which is a room, not a dungeon: a picture of its own."""
    one = forge_deep().piece(0, 0, W, W).image().crop((1, 1, W + 1, W + 1)).convert('RGB')
    one.save(os.path.join(folder, 'forge_rock.png'))
    return one


def deep(look):
    return {'deep': (framed(DEEP[look]().piece(0, 0, W, W)), TILE)}


if __name__ == '__main__':  # the five of them, each laid twice across: python dungeon_deep.py OUT.png [SCALE]
    import sys
    k = int(sys.argv[2]) if len(sys.argv) > 2 else 3
    out = Image.new('RGB', (W * 2 * k, len(DEEP) * (W + 4) * k))
    for i, (look, paint) in enumerate(DEEP.items()):
        one = paint().piece(0, 0, W, W).image().crop((1, 1, W + 1, W + 1)).convert('RGB')
        for x in (0, 1):
            out.paste(big(one, k), (x * W * k, i * (W + 4) * k))
    out.save(sys.argv[1])
