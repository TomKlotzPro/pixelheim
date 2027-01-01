"""Hortense's meadow, where an animal learns without a fight: her cart on two wheels again, the basket of sticks, the stick as it turns in the
air and as a dragonet brings it back, a ball of wool for the cats, and the hurdle nobody throws past. python -B drill.py [folder] packs
assets/world/drill.png, _lit.png and .json. The game lays them: scripts/features/drill/."""
import sys
import tracks
from tracks import *
from things_village import LINEN, bag

WOOL = 'wine'


def cart():
    """The one that lost a wheel (tracks.py), level."""
    was, tracks.LEAN = tracks.LEAN, 0.
    frames, about = done([dealer_cart(k, mended=True) for k in range(3)], 50, flame=[13, 34], ground=[50, G])
    tracks.LEAN = was
    about['foot'] = about.pop('ground')
    return frames, about


def ball_of_wool(c, cx, cy, r, turn=0.):
    """Wound three ways, and it shows which way it rolls."""
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    m = ellipse(c.h, c.w, cx, cy, r, r)
    q = np.hypot((xx - cx) / r + .42, (yy - cy) / r + .5)
    c.fill(m, WOOL, np.select([q < .55, q < 1.05], [5, 4], 3))
    a = np.cos(turn) * (xx - cx) + np.sin(turn) * (yy - cy)
    c.fill(m & (np.round(a).astype(int) % 3 == 0), WOOL, np.select([q < .55, q < 1.05], [4, 3], 2))


def basket():
    """Sticks, sorted by how far they go; the wool is for whoever thinks a stick beneath them."""
    c, yy, xx = canvas(40, 44)
    g = 36
    for x0, x1, y1, t in ((15, 10, 9, 2), (19, 17, 5, 3), (22, 24, 8, 2), (17, 21, 11, 4), (24, 29, 12, 3)):
        lay(c, rod, [(x0, g - 9), ((x0 + x1) // 2 + 1, (g - 9 + y1) // 2), (x1, y1)], 1.2, O, t)
        c.dot(x1, y1, C('straw', 4))
    m = poly(44, 40, [(10, g - 13), (29, g - 13), (27, g), (12, g)])
    def wicker(n):
        n.fill(m, 'hide', np.where((xx // 2 + yy // 2) % 2 == 0, 3, 2) + (xx < 14) - (xx > 25))
        n.rect(9, g - 14, 30, g - 12, C('hide', 3)); n.rect(9, g - 14, 29, g - 14, C('hide', 5)); n.rect(10, g - 11, 29, g - 11, C('hide', 1)); n.rect(12, g, 27, g, C('hide', 1))
    lay(c, wicker)
    lay(c, ball_of_wool, 31, g - 3, 4.2, .6)
    for x, y in ((34, g), (35, g), (36, g - 1)):
        c.dot(x, y, C(WOOL, 4))
    ink(c)
    tuft(c, 9, g, 3)
    return done(c, 19)


def stick(k):
    """An eighth of a half turn a frame; the stub of a twig says which way up it is."""
    c, yy, xx = canvas(21, 21)
    a = k * np.pi / 8
    u, v = np.array([np.cos(a), np.sin(a)]), np.array([np.sin(a), -np.cos(a)])
    at = lambda p, q=0.: tuple(int(round(z)) for z in np.array([10, 10]) + u * p + v * q)
    c.line(*at(-6, .5), *at(6, .5), C(O, 4)); c.line(*at(-6, -.5), *at(6, -.5), C(O, 3))
    c.line(*at(2, 0), *at(4, 3), C(O, 3))
    c.dot(*at(-6), C('straw', 5)); c.dot(*at(6), C('straw', 4))
    ink(c)
    return c


def brand(k):
    """The same, as a dragonet has it: alight at the end it didn't hold."""
    c, yy, xx = canvas(21, 21)
    c.line(4, 15, 16, 15, C(O, 3)); c.line(4, 14, 16, 14, C(O, 4)); c.rect(13, 14, 16, 15, C('ink', 1)); c.dot(4, 14, C('straw', 5))
    lean, tall = ((0, 9), (1, 7), (-1, 8), (0, 6))[k]
    for r, ramp, t, up in ((3.2, 'ember', 3, tall), (2.2, 'ember', 5, tall - 2), (1.2, 'gilt', 5, tall - 4)):
        m = ((np.abs(xx - 14 - lean * (14 - yy) / 6) < r * (1 - np.clip((14 - yy) / (up + 1), 0, 1) ** 1.6)) & (yy <= 14) & (yy > 14 - up))
        c.fill(m, ramp, t)
        c.glow = np.where(m, c.c, c.glow)
    ink(c)
    return c


def wool(k):
    c, yy, xx = canvas(21, 21)
    ball_of_wool(c, 10, 10, 4.2, k * np.pi / 4)
    ink(c)
    return c


def middled(frames):
    """Frames kept whole, all of one size: the game turns them about their middle."""
    return frames, dict(foot=[frames[0].w // 2, frames[0].h // 2])


def hurdle():
    """Three posts going away from us, a little aslant, and two rails: where the meadow ends, for whoever throws."""
    c, yy, xx = canvas(36, 74)
    feet = ((26, 24), (19, 44), (12, 64))
    for (ax, ay), (bx, by) in zip(feet, feet[1:]):
        for up, t in ((13, 4), (7, 3)):
            lay(c, lambda n: [n.line(ax + i, ay - up, bx + i, by - up, C(O, t + 1 - i)) for i in range(3)])
    for x, y in feet:
        lay(c, lambda n: (post(n, x - 1, y - 17, y, (5, 4, 2), O), n.rect(x - 1, y - 18, x + 1, y - 17, C('straw', 4))))
    for k, (x, y) in enumerate(feet):
        tuft(c, x - 2 + k, y, k + 1)
    ink(c)
    return done(c, 18)


# ------------------------------------------------------------------ the straw man

ARM, DEEP = 25, .42                                           # half its beam, and how far the circle it goes round lies over
TURNS = 16


def shield(c, x, y, a):
    """Round, hung by its rim: its painted side to whoever comes at it, the planks and the strap behind."""
    w = max(1.6, 8 * abs(np.cos(a)))
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    m = ellipse(c.h, c.w, x, y, w, 8)
    d = np.hypot((xx - x) / w, (yy - y) / 8)
    lit = (xx - x) / w + (yy - y) / 8 < -.5
    if np.cos(a) > 0:
        c.fill(m, 'slate', np.where(lit, 4, np.where(d > .74, 2, 3)))
        c.fill(m & (d < .78) & (d > .46), 'straw', np.where(lit, 5, 4))
        c.fill(m & (d < .24), 'blackiron', np.where(lit, 5, 4))
    else:
        c.fill(m, O, np.where(np.round(xx - x).astype(int) % 3 == 0, 2, np.where(lit, 4, 3)))
        c.fill(m & (d > .8), O, 2)
        if w > 4:
            c.rect(int(x - w * .6), int(y), int(x + w * .6), int(y) + 1, C('boot', 3))


def sack_end(c, hx, hy, x, y):
    """The miller's, and it has been caught at it before. Its neck at x, y, on a string from the hand."""
    c.line(hx, hy, x, y, C('umber', 3))
    bag(c, x, y + 12, 5.2, 5.6, 0, patch=False)
    c.dot(x - 2, y + 9, C('plaster', 5)); c.dot(x + 2, y + 11, C('plaster', 5))


def straw_man(k, body=True):
    """Turned `k` sixteenths round its post: at rest the shield is on its left hand, our right, painted side to us; struck, it goes
    off behind and the flour comes round in front."""
    c, yy, xx = canvas(84, 76)
    cx, g = 42, 66
    a = -k * 2 * np.pi / TURNS
    hand = lambda b: (int(round(cx + ARM * np.cos(b))), int(round(g - 25 + ARM * DEEP * np.sin(b))))
    lay(c, lambda n: (n.rect(cx - 9, g - 1, cx + 9, g, C(O, 2)), n.rect(cx - 9, g - 1, cx + 8, g - 1, C(O, 4))))
    for s in (-1, 1):
        lay(c, rod, [(cx + 8 * s, g - 1), (cx + 1 * s, g - 9)], 1, O, 3)
    lay(c, lambda n: post(n, cx - 1, g - 24, g - 1, (5, 3, 2), O))

    def half(b, end):
        hx, hy = hand(b)
        lay(c, lambda n: (rod(n, [(cx, g - 25), (hx, hy)], 1.3, O, 3)))
        end(hx, hy)
    def struck(x, y): lay(c, shield, x, y + 4, a)
    fling = 0 if k in (0, 15) else .5 if k in (1, 13, 14) else 1.    # as it goes round it flies out, level with the arm
    b = a + np.pi
    def flour(x, y): lay(c, sack_end, x, y, int(round(x + 7 * np.cos(b) * fling)), int(round(y + 7 - 13 * fling + 3 * np.sin(b) * fling)))
    far, near = ((a, struck), (a + np.pi, flour)) if np.sin(a) < -1e-6 else ((a + np.pi, flour), (a, struck))
    half(*far)

    def trunk(n):
        m = poly(n.h, n.w, [(cx - 7, g - 30), (cx + 7, g - 30), (cx + 6, g - 13), (cx - 5, g - 13)])
        solid(n, m, LINEN, 3, 1)
        n.fill(m & (noise(n.h, n.w, 3, 5, 3) > .7), LINEN, 2)
        for x in range(cx - 6, cx + 7, 2):                    # it comes out at the bottom
            n.line(x, g - 13, x + (x - cx) // 4, g - 10 + x % 3, C('thatch', 3 + x % 2))
        n.rect(cx - 6, g - 19, cx + 6, g - 18, C('umber', 3)); n.rect(cx - 6, g - 18, cx + 6, g - 18, C('umber', 1))
        if np.cos(a) > .2:                                    # the patch on its chest goes round with it
            px = int(round(cx - 6 * np.sin(a)))
            n.rect(px - 2, g - 27, px + 2, g - 23, C('wine', 3)); n.rect(px - 2, g - 27, px + 2, g - 27, C('wine', 4)); n.dot(px - 2, g - 23, C('wine', 1)); n.dot(px + 2, g - 25, C('wine', 1))
    if body:
        lay(c, trunk)

        def head(n):
            for x in range(-5, 6):                            # a sheaf, tied at the neck
                n.line(cx + x // 2, g - 30, cx + x, g - 37 + abs(x) // 3, C('thatch', 4 - (x > 1) - (x > 3)))
            n.rect(cx - 2, g - 31, cx + 2, g - 30, C('umber', 2))
        lay(c, head)

        def pot(n):                                           # the kettle she could not sell
            m = (ellipse(n.h, n.w, cx, g - 38, 7, 6.5)) & (yy <= g - 37)
            n.fill(m, 'blackiron', np.where(xx < cx - 2, 4, np.where(xx > cx + 3, 2, 3)))
            n.rect(cx - 8, g - 37, cx + 8, g - 36, C('blackiron', 3)); n.rect(cx - 8, g - 37, cx + 2, g - 37, C('blackiron', 5)); n.rect(cx - 7, g - 36, cx + 8, g - 36, C('blackiron', 1))
            n.dot(cx - 4, g - 42, C('blackiron', 5)); n.dot(cx - 3, g - 43, C('blackiron', 5))
            hx = int(round(cx - 9 * np.sin(a)))
            if abs(np.sin(a)) > .3:
                n.rect(min(hx, hx + int(np.sign(hx - cx)) * 2), g - 39, max(hx, hx + int(np.sign(hx - cx)) * 2), g - 38, C('blackiron', 3))
        lay(c, pot)
    half(*near)
    ink(c)
    for i, x in enumerate((cx - 10, cx + 7)):
        tuft(c, x, g, i + 2)
    return c


def straw_men():
    """Its turns, then the four of it alight, and what that leaves."""
    frames, about = done([straw_man(k) for k in range(TURNS)] + [straw_fire(k) for k in range(4)] + [straw_ash()], 42, post=[42, 66])
    about['foot'] = about.pop('post')
    return frames, about


def tongue(c, x, foot, wide, tall, lean=0.):
    """One of a fire: dark at its edge, pale at its heart, and its own light."""
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    up = np.clip((foot - yy) / max(tall, 1), 0, 1)
    for part, ramp, t in ((1., 'ember', 3), (.68, 'ember', 5), (.4, 'gilt', 5)):
        m = (np.abs(xx - x - lean * up ** 1.5) < wide * part * (1 - up / part) ** .7 * (1 + .5 * up)) & (yy <= foot) & (yy > foot - tall * part)
        c.fill(m, ramp, t)
        c.glow = np.where(m, c.c, c.glow)


def straw_fire(k):
    """Straw doesn't argue. The kettle sits through it."""
    c = straw_man(0)
    hot = np.isin(c.c // 8, (RAMP['thatch'], RAMP[LINEN]))
    c.fill(hot, 'umber', np.clip(c.c % 8 - 1, 0, 3))
    for i, (x, foot, wide, tall) in enumerate(((36, 56, 4, 17), (47, 57, 4, 15), (41, 52, 5, 26), (38, 38, 3, 12), (45, 36, 3, 13), (42, 62, 5, 12))):
        beat = (k + i * 3) % 4
        tongue(c, x, foot, wide, tall * (.78, 1., .88, 1.1)[beat], (-2, 1, 3, 0)[beat])
    return c


def straw_ash():
    """What is left: the post, the arm, a kettle on the ground, a little of everything else."""
    c = straw_man(0, body=False)
    wood = np.isin(c.c // 8, (RAMP[O],))
    c.fill(wood, 'soot', np.clip(c.c % 8 - 2, 0, 2))
    ball(c, 42, 66, 11, 2.6, 'soot', (3, 2, 1, 0))
    def kettle(n):
        yy, xx = np.mgrid[0:n.h, 0:n.w]
        m = ellipse(n.h, n.w, 51, 66, 6, 5.5) & (yy <= 66)
        n.fill(m, 'blackiron', np.where(xx < 49, 3, 2)); n.rect(44, 66, 58, 67, C('blackiron', 2)); n.rect(44, 66, 52, 66, C('blackiron', 4))
    lay(c, kettle)
    ink(c)
    return c


def flour(k):
    """A sack's worth of it, all at once, and then for a good while."""
    c, yy, xx = canvas(64, 52)
    big, thin = (.45, .8, 1., 1.12, 1.2)[k], (0., 0., .3, .52, .74)[k]
    grainy = noise(c.h, c.w, 3.2, 40 + k, 7)
    m = np.zeros((c.h, c.w), bool)
    for x, y, r in ((-12, 2, 10), (11, 3, 11), (0, -7, 12), (-5, 7, 9), (7, -3, 9), (-16, -5, 6), (17, -6, 6)):
        m |= np.hypot(xx - 32 - x * big, (yy - 26 - y * big) * 1.15) < r * big
    for x, y, r in sorted(((-12, 2, 10), (11, 3, 11), (0, -7, 12), (-5, 7, 9), (7, -3, 9), (-16, -5, 6), (17, -6, 6)), key=lambda p: p[1]):
        d = np.hypot((xx - 32 - x * big) / (r * big) + .35, (yy - 26 - y * big) * 1.15 / (r * big) + .45)
        one = np.hypot(xx - 32 - x * big, (yy - 26 - y * big) * 1.15) < r * big
        c.fill(one & (grainy > thin), 'plaster', np.select([d < .5, d < .9, d < 1.2], [6, 5, 4], 3))
    return c


def pieces():
    return dict(cart=cart(), basket=basket(), stick=middled([stick(k) for k in range(8)]), brand=middled([brand(k) for k in range(4)]),
                wool=middled([wool(k) for k in range(4)]), hurdle=hurdle(),
                straw_man=straw_men(), flour=middled([flour(k) for k in range(5)]))


if __name__ == '__main__':
    out = pieces()
    print(len(out), 'pieces')
    pack('drill', out, sys.argv[1] if len(sys.argv) > 1 else WORLD, 1024)
