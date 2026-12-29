"""The courier's hill, as the title's painting has it (tools/title/fore.py): the post with its five boards and the robin on
top, and the knoll it stands on. Run it to pack assets/world/hill.png."""
import sys
from things_village import *

AIR = -1

# what each board says, as in the painting: a light, a keep, a pick, a flake, a mountain
MARKS = (['..x..', '.xxx.', '..x..', '.xxx.'], ['x.x.x', 'xxxxx', 'x...x', 'xx.xx'], ['.xxx.', 'x.x.x', '..x..', '..x..'], ['x.x.x', '.xxx.', '.xxx.', 'x.x.x'], ['..x..', '.x.x.', 'x.x.x', 'xxxxx'])


def post():
    """Five ways to go. Each board was cut by whoever came back from there first, so no two hang alike."""
    c, _, _ = canvas(56, 66)
    x, g = 27, 58
    upright(c, x - 1, 13, x + 1, g, 3, 3); c.rect(x - 1, 12, x, 12, C(O, 5))
    for i, (long, lean, t) in enumerate(((17, 1, 3), (16, -1, 4), (15, 0, 3), (17, 1, 3), (13, 0, 4))):
        d, y = (-1, 1)[i % 2], 15 + i * 7
        if i % 2:
            y -= 1
        m = np.zeros((c.h, c.w), bool)
        for k in range(-3, long + 4):
            tip = max(0, k - long)
            drop = round(lean * k / long) if k > 0 else 0
            m[y + drop + tip:y + drop + 6 - tip + (tip == 3), x + d * k] = True
        n = Cel(c.w, c.h)
        solid(n, m, O, t, 2); grain(n, m & move(m, -1, -1) & move(m, 1, 1), 11 + i, 2)
        mx = x + d * round(long * .55) - 2
        n.map(mx, y + 1 + round(lean * .6), MARKS[i], {'x': C(O, 0)})
        nail(n, x, y + 1)
        ink(n); c.put(n, 0, 0)
    # a robin, going nowhere
    n = Cel(c.w, c.h)
    n.map(x - 3, 6, ['.uu...', 'yuuu..', '.rruUU', '.rrrU.', '..ww..'], {'u': C('umber', 3), 'U': C('umber', 1), 'r': C('red', 3), 'w': C(P, 4), 'y': C('flame', 3)})
    ink(n); c.put(n, 0, 0)
    for dx, rx, ry, t in ((5, 3.4, 2.5, 3), (9.6, 2.2, 1.6, 3), (-4.6, 2, 1.5, 4)):
        lay(c, ball, x + dx, g - ry + 1.6, rx, ry, S, (t + 1, t, t - 1, t - 2))
    ink(c)
    tuft(c, x + 11, g + 1, 3); tuft(c, x - 9, g + 1, 3); tuft(c, x + 1, g + 1, 2)
    return done(c, x)


def knoll():
    """The rise: its brow in the sun, its foot in its own shade, and the bare patch where people stop."""
    w, h = 118, 66
    c, yy, xx = canvas(w, h)
    cx, cy, rx, ry = 57, 27, 50, 21
    a = np.arctan2((yy - cy) / ry, (xx - cx) / rx)
    q = np.hypot((xx - cx) / rx, (yy - cy) / ry) / (1 + .05 * np.sin(a * 3 + .7) + .035 * np.sin(a * 5 + 2))
    top = q < 1
    # its near side, deepest in the middle, run out to nothing at both ends
    brow = np.where(top.any(axis=0), h - 1 - np.argmax(top[::-1], axis=0), -1)
    deep = np.clip(1.06 - ((xx[0] - cx) / rx) ** 2, 0, 1) ** .6 * 12.5
    far = yy - brow
    bank = (brow >= 0) & (far > 0) & (far <= deep)
    n1, n2 = noise(h, w, 9, 5, 5), noise(h, w, 5, 9, 4)
    G = 'dryish'
    # the top: the sun on all of it but the side that turns away, and brightest along the edge that meets it
    sun = top & (q + (xx - cx) / rx * .3 + (yy - cy) / ry * .1 + (n1 - .5) * .34 < .92)
    c.fill(sun, G, 4)
    rim = sun & ~move(sun, 1, 1) & (yy < cy) & (n2 > .42)
    c.fill(rim, G, 5)
    # the bank, lighter to the left
    low = far / np.maximum(deep, 1) * 9 + (n2 - .5) * 5 + (xx - cx) / rx * 2.4
    c.fill(bank, G, np.select([low < 3, low < 7], [2, 1], 0))
    # its foot runs out into the grass in blades, and blades hang over the brow, the light on their tips
    g = rng(7)
    for x in np.nonzero(deep >= 3)[0]:
        low = brow[x] + int(deep[x])
        c.c[low - int(g.integers(0, 3)) + 1:low + 1, x] = AIR
        c.c[brow[x]:brow[x] + int(g.integers(1, 5)), x] = C(G, 4 if x < cx + 14 else 3)
        if g.random() < .45:
            c.dot(x, brow[x] - 1, C(G, 5))
    # the trail climbs it at the right
    b = int(np.nonzero(c.a.any(axis=1))[0].max())
    way = poly(h, w, [(70, b - 13), (81, b - 9), (91, b - 3), (97, b + 2), (87, b + 2), (79, b - 4), (70, b - 8)]) & (n2 > .1)
    c.fill(way, 'earth', 3); c.fill(way & ~move(way, 0, 1), 'earth', 2); c.fill(way & ~move(way, 0, -1), 'earth', 4)
    # worn bare below the post, where one stops to look
    bare = ellipse(h, w, cx + 1, cy + 11, 13, 4.4) & (n2 > .16) & top
    c.fill(bare, 'earth', 3); c.fill(bare & ~move(bare, 1, 1), 'earth', 2); c.fill(bare & ~move(bare, -1, -1) & move(bare, 1, 1), 'earth', 4)
    return done(c, cx)


if __name__ == '__main__':
    folder = sys.argv[1] if len(sys.argv) > 1 else WORLD
    pack('hill', {'post': post(), 'knoll': knoll()}, folder)
