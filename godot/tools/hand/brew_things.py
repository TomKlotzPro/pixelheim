"""What Vex's cauldron leaves about the world (features/trade_alchemy/): the cloud that rains on whoever drank it, a bubble that
doesn't burst, the mayor's hedge before its tonic and after, the black tree by Maren's door and the one bough of it that flowers
again. And the six odd bottles, as the notebook keeps them."""
import sys
import icons
import icons_brews
import trees
from bare import bare
from things_village import *


def cloud():
    """For one. Flat underneath, where the rain comes out."""
    c = Cel(34, 20)
    for x, y, rx, ry, t in ((17, 13, 14, 4.6, 2), (9, 12, 6.4, 4.6, 3), (24, 12, 7, 5, 3), (16, 9, 7.4, 6.4, 3), (15.4, 8.2, 6.4, 5.4, 4), (8.6, 11, 5, 3.6, 4), (23.4, 10.8, 5.4, 3.6, 4), (14, 6.8, 4, 3, 5), (22.6, 9.6, 2.8, 1.6, 5)):
        c.fill(ellipse(20, 34, x, y, rx, ry) & (np.mgrid[:20, :34][0] < 17), 'stone', t)
    ink(c)
    return c, dict(foot=[17, 17])


def bubble():
    """The bossy one. The window it once looked in at is still on it."""
    out = []
    for squash in (0, 1):
        c = Cel(19, 19)
        rx, ry = 7.6 - squash * .6, 7.2 + squash * .6
        edge = ellipse(19, 19, 9, 9, rx, ry) & ~ellipse(19, 19, 9, 9, rx - 1, ry - 1)
        yy, xx = np.mgrid[:19, :19]
        c.fill(edge, 'ice', np.where(xx + yy < 15, 5, np.where(xx + yy < 22, 4, 3)))
        c.fill(ellipse(19, 19, 9, 9, rx - 1, ry - 1) & ~ellipse(19, 19, 8, 8, rx - 1.6, ry - 1.6), 'lilac', 3)
        c.rect(5, 4, 7, 6, C('ice', 5)); c.dot(6, 5, C('ice', 3)); c.dot(13, 13, C('ice', 5)); c.dot(12, 14, C('ice', 4))
        out.append(c)
    return out, dict(foot=[9, 9])


def leafage(c, m, seed, up=0):
    """Clipped box: small leaves, the light on its upper left."""
    yy, xx = np.mgrid[:c.h, :c.w]
    edge_lit = m & (~move(m, 1, 0) | ~move(m, 0, 1) | ~move(m, 2, 0) | ~move(m, 0, 2))
    edge_dark = m & (~move(m, -1, 0) | ~move(m, 0, -1) | ~move(m, -2, 0) | ~move(m, 0, -2))
    c.fill(m, 'leaf', 3 + up); c.fill(edge_dark, 'leaf', 2 + up); c.fill(edge_lit & ~edge_dark, 'leaf', 4 + up)
    g = rng(seed)
    ys, xs = np.nonzero(m)
    for k in range(len(xs) // 9):
        i = int(g.integers(len(xs)))
        if c.c[ys[i], xs[i]] % 8 and m[ys[i], min(c.w - 1, xs[i] + 1)]:
            c.shade((yy == ys[i]) & (np.abs(xx - xs[i] - .5) < 1) & m, 1 if k % 2 else -1)


def hedge_low():
    """Knee-high, for somebody with low knees. He has stuck his name on it, so that one should know what one is stepping over."""
    c = Cel(46, 22)
    for k, x in enumerate((7, 14, 22, 30, 38)):
        m = ellipse(22, 46, x, 15 - (k % 2), 4.2, 3.4 + (k % 3) * .4)
        lay(c, lambda n, m=m, k=k: leafage(n, m, 40 + k, 0 if k != 2 else -1), line=('leaf', 0))
        c.rect(x, 17, x, 19, C('timber', 2))
    c.rect(24, 11, 24, 19, C('timber', 3)); lay(c, lambda n: (n.rect(20, 7, 29, 12, C('cinders', 4)), n.rect(20, 7, 29, 7, C('cinders', 5)))); c.line(22, 9, 27, 9, C('umber', 2)); c.line(22, 11, 25, 11, C('umber', 3))
    ink(c)
    return c, dict(foot=[22, 19])


def hedge_mayor():
    """It is the chin one sees first. The chain of office came into flower by itself."""
    c = Cel(62, 84)
    h, w = c.h, c.w
    yy, xx = np.mgrid[:h, :w]
    base = poly(h, w, [(8, 64), (53, 64), (55, 80), (6, 80)])
    lay(c, lambda n: leafage(n, base, 1, -1), line=('leaf', 0))
    body = poly(h, w, [(13, 64), (11, 54), (15, 46), (24, 42), (38, 42), (47, 46), (51, 54), (49, 64)])
    lay(c, lambda n: leafage(n, body, 2), line=('leaf', 0))
    lay(c, lambda n: leafage(n, ellipse(h, w, 31, 31, 11, 12.5) | poly(h, w, [(25, 38), (38, 38), (37, 46), (27, 46)]), 3), line=('leaf', 0))
    # the nose, the moustache it has always wanted, and the beard that came with it
    lay(c, lambda n: leafage(n, poly(h, w, [(22, 36), (40, 36), (38, 44), (31, 51), (24, 44)]), 8, 0), line=('leaf', 1))
    lay(c, lambda n: leafage(n, ellipse(h, w, 31, 31, 3, 3.6), 4, 1), line=('leaf', 1))
    lay(c, lambda n: leafage(n, ellipse(h, w, 25.4, 36, 6, 2.5) | ellipse(h, w, 36.6, 36, 6, 2.5) | poly(h, w, [(18, 33), (21, 36), (20, 38)]) | poly(h, w, [(44, 33), (41, 36), (42, 38)]), 5, 1), line=('leaf', 1))
    # the hat, in two clips of the shears, and its feather
    lay(c, lambda n: leafage(n, ellipse(h, w, 31, 22, 17, 3.6), 6, 0), line=('leaf', 0))
    lay(c, lambda n: leafage(n, poly(h, w, [(20, 21), (20, 12), (25, 8), (36, 7), (41, 11), (42, 21)]), 7, 0), line=('leaf', 0))
    lay(c, lambda n: leafage(n, poly(h, w, [(38, 19), (43, 8), (50, 3), (54, 5), (50, 12), (42, 20)]), 9, 1), line=('leaf', 1))
    c.fill((yy > 16) & (yy < 20) & (np.abs(xx - 30) < 10), 'leaf', 2)
    for k in range(13):
        a = np.pi * (k / 12)
        x, y = 31 - np.cos(a) * 15, 47 + np.sin(a) * 11
        c.rect(int(x), int(y), int(x) + 1, int(y) + 1, C('amber', 4 if k % 2 else 3)); c.dot(int(x), int(y), C('amber', 5))
    for x, y in ((30, 59), (32, 59), (30, 61), (32, 61), (31, 60)):
        c.rect(x, y, x + 1, y + 1, C('amber', 4))
    c.dot(31, 60, C('amber', 5))
    for x, y in ((3, 79), (12, 81), (48, 81), (57, 79)):  # what was clipped off this Tuesday
        c.line(x, y, x + 2, y, C('leaf', 4))
    ink(c)
    return c, dict(foot=[31, 80])


def maren_tree(flowers):
    """An apple tree that burned with the village; and its one bough, the one towards her door, white from end to end."""
    tree = bare(trees.apple(), 21, snow=False, ramp='cinder', apart=3.1)
    for a, b in (('timber', 'cinder'),):
        was = tree.a & (tree.c // 8 == RAMP[a])
        tree.c = np.where(was, RAMP[b] * 8 + np.clip(tree.c % 8 - 1, 0, 2), tree.c)
    was = tree.a & (tree.c // 8 == RAMP['cinder'])
    tree.c = np.where(was, RAMP['cinder'] * 8 + np.clip(tree.c % 8, 0, 3), tree.c)
    c = Cel(tree.w + 4, tree.h + 2); c.put(tree, 2, 1)
    if flowers:
        k = trees.crown(c.w, c.h, [(12, 24, 6.2, 5.2, .4), (19, 24, 6.2, 4.6, .5), (22, 11.5, 6.8, 5.2, .45), (13, 18, 7, 5.2, .55), (20, 16, 5.6, 4.8, .6)], 64, 'petal', 1, 4, shape=trees.SMALL)
        k.c = np.where(k.a, np.maximum(k.c, C('petal', 1)), k.c)
        for _ in range(3):    # no notch for the outline to fill: a black spot there looks back
            k.fill(~k.a & (sum(move(k.a, *d).astype(int) for d in ((1, 0), (-1, 0), (0, 1), (0, -1))) > 2), 'petal', 2)
        young = k.a & (noise(k.h, k.w, 4, 63, 3) > .74)
        k.c = np.where(young, RAMP['leaf'] * 8 + np.clip(k.c % 8 + 1, 2, 5), k.c)
        ink(k); c.put(k, -trees.ROOM, -trees.ROOM)
    return c, dict(foot=[tree.foot[0] + 2, tree.foot[1] + 1])


def petals_down():
    """What has come down of it, and lies about her step."""
    c = Cel(44, 20)
    g = rng(9)
    for k in range(20):
        x, y = int(g.integers(3, 39)), int(g.integers(3, 16))
        c.dot(x, y, C('petal', 4)); c.dot(x + 1, y, C('petal', 3))
    return c, dict(foot=[22, 12])


def earth():
    """The round of ground left open at its foot when the street was paved again, and the stones set about it."""
    c = Cel(38, 20); yy, xx = np.mgrid[0:20, 0:38]; g = rng(4)
    for k in range(15):
        a = 2 * np.pi * (k + .5) / 15; x, y = 18.5 + np.cos(a) * 14.5, 9.5 + np.sin(a) * 6.2; m = ellipse(20, 38, x, y, 3.1, 2.1)
        c.fill(m, 'stone', np.where((xx - x) * .4 + (yy - y) < -.3, 3, 2) - (k % 4 == 1))
    hole = ellipse(20, 38, 18.5, 9.5, 12.6, 5); c.fill(grow(hole) & ~hole, 'stone', 0); c.fill(hole, 'soil', np.select([yy < 7, yy < 12], (1, 2), 3))
    for _ in range(9): c.dot(int(g.integers(9, 29)), int(g.integers(8, 14)), C('soil', int(g.integers(1, 5))))
    return c, dict(foot=[18, 9])


if __name__ == '__main__':
    kept = {'small_' + short: (icons.drawn(icons_brews.LARGE[name], 28, name), name) for short, name in (('hen', 'hens_voice'), ('hiccups', 'hiccup_syrup'), ('beard', 'borrowed_beard'), ('shadow', 'late_shadow'), ('float', 'hands_breadth'), ('weather', 'own_weather'))}
    framed = {}
    for short, (cel, _) in kept.items():
        c = Cel(30, 30); c.put(cel, 1, 1); framed[short] = (c, dict(foot=[15, 28]))
    pack('brew_things', {'cloud': cloud(), 'bubble': bubble(), 'hedge_low': hedge_low(), 'hedge_mayor': hedge_mayor(), 'tree_black': maren_tree(False), 'tree_flower': maren_tree(True), 'petals': petals_down(), 'earth': earth(), **framed}, sys.argv[1] if len(sys.argv) > 1 else WORLD)
