"""The village's own things, as people leave them: casks, crates, the post's cart, washing, fences, beds, tools, stones.
Old wood split along the grain, iron with rust at the rivets, one thing mended and one leaning. things.py packs them."""
from things_shapes import *

O, LINEN, IRON, PAPER = 'oak', 'drift', 'soot', 'cinders'
WORN = key(oak='012345', soot='abcdef')


# ------------------------------------------------------------------ how old wood and iron are made

def grain(c, m, seed, n=3, up=False):
    """Long fibres: short dark runs along the wood, never a lone pixel."""
    g = rng(seed)
    ys, xs = np.nonzero(m)
    for _ in range(n if len(ys) else 0):
        i, long = int(g.integers(len(ys))), int(g.integers(3, 7))
        run = np.zeros_like(m)
        if up:
            run[ys[i]:ys[i] + long, xs[i]] = True
        else:
            run[ys[i], xs[i]:xs[i] + long] = True
        run &= m
        if run.sum() > 1:
            c.shade(run, -1)


def nail(c, x, y):
    """Its head, and what it has wept."""
    c.dot(x, y, C(IRON, 3)); c.dot(x, y + 1, C('umber', 1))


def box(c, x0, y0, x1, y1):
    m = np.zeros((c.h, c.w), bool)
    m[max(0, y0):y1 + 1, max(0, x0):x1 + 1] = True
    return m


def level(c, x0, y0, x1, y1, t=3, seed=1, nails=(), ramp=O):
    """A board lying along: its top edge in the light, its foot dark."""
    plank(c, x0, y0, x1, y1, t, ramp)
    grain(c, box(c, x0 + 1, y0 + 1, x1 - 1, max(y0 + 1, y1 - 1)), seed, 1 + (x1 - x0) // 7)
    for x in nails:
        nail(c, x, y0 + (y1 - y0) // 2)


def upright(c, x0, y0, x1, y1, t=3, seed=1, ramp=O):
    """A board on its end."""
    c.rect(x0, y0, x1, y1, C(ramp, t))
    c.rect(x1, y0, x1, y1, C(ramp, t - 2)); c.rect(x0, y0, x0, y1, C(ramp, t + 1))
    if x1 - x0 > 1:
        grain(c, box(c, x0 + 1, y0 + 1, x1 - 1, y1 - 1), seed, 1 + (y1 - y0) // 7, True)


def tuft(c, x, foot, n=3, t=1):
    """Grass that nobody has scythed round it: after the outline, it has none."""
    for i in range(n):
        c.line(x + i * 2, foot + 1, x + i * 2 + (-1, 0, 1)[i % 3], foot + 1 - (2, 4, 3)[i % 3], C('grass', t + i % 2 * 2))


def footing(c, cx, foot, wide=6):
    """The stones that wedge a post, and no two alike."""
    for dx, rx, ry, t in ((-.62, .42, 1.7, 3), (.55, .5, 2.1, 3), (-.05, .5, 1.5, 4)):
        lay(c, ball, cx + dx * wide, foot - ry + .9, rx * wide, ry, S, (t + 1, t, t - 1, t - 2))
    c.map(int(cx - wide) + 1, foot - 1, ['gg.', 'GGg'], {'g': C('moss', 3), 'G': C('moss', 2)})


# ------------------------------------------------------------------ what things are kept in

def cask(c, cx, y0, y1, r, bulge, hoops=(), odd=None, seams=(-.72, -.32, .1, .48, .8), t=0, sawn=0):
    """Staves bent round a middle, each of its own tree; the hoops dip in front, as a round thing's do. `sawn` .5: its lower half alone."""
    odd = odd or {}
    wide = lambda v: r + bulge * np.sin(np.pi * (sawn + (1 - sawn) * (v - y0) / (y1 - y0)))
    for y in range(y0 - 1, y1 + 3):
        for x in range(int(cx - r - bulge) - 1, int(cx + r + bulge) + 2):
            v = y - int(round(1.7 * np.sqrt(max(0, 1 - ((x - cx) / (r + bulge)) ** 2))))
            if not y0 <= v <= y1 or abs(x - cx) > wide(v):
                continue
            half = wide(v)
            f = (x - cx) / half
            light = 4 if f < -.55 else 3 if f < .08 else 2 if f < .7 else 1
            if v in hoops:
                c.dot(x, y, C(IRON, light + (light > 3)))
            elif v - 1 in hoops:
                c.dot(x, y, C(IRON, max(0, light - 2)))
            else:
                c.dot(x, y, C(O, light + t + odd.get(sum(f > s for s in seams), 0) - any(abs(x - cx - s * half) < .5 for s in seams)))


def head(c, cx, y, rx, ry, inside):
    """The rim of a cask, and what is inside it."""
    rim, well = ellipse(c.h, c.w, cx, y, rx, ry), ellipse(c.h, c.w, cx, y + .3, rx - 1.4, ry - 1)
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    c.fill(rim, O, np.where(xx + yy * 2 < cx + y * 2 + 1, 5, 4))
    c.fill(rim & (yy > y) & ~well, O, 3)
    inside(c, well)


def barrel(top='lid'):
    """Shut; or under the gutter, full, a dipper in it; or the last of the russets."""
    c, yy, xx = canvas(30, 34)
    cx, y0, g = 12, 14, 28
    cask(c, cx, y0, g, 5.8, 1.7, (18, 24), {1: -1, 4: 1})
    c.map(15, 21, ['1', '1', '1', '0'], WORN)                  # one stave has split
    for x, y in ((8, 21), (14, 27)):                           # rust, run down from the rivets
        c.rect(x, y, x + 1, y, C('umber', 1))
    def shut(n, well):
        n.fill(well, O, 3); n.fill(well & (yy == y0 - 1), O, 1); n.fill(well & (yy == y0 + 1), O, 2)
        n.rect(cx + 1, y0, cx + 2, y0, C('cocoa', 1))          # the bung
    def rain(n, well):
        n.fill(well, 'water', 1); n.fill(well & (yy < y0), 'water', 0); n.rect(cx - 4, y0, cx - 1, y0, C('water', 3)); n.rect(cx - 3, y0 + 1, cx, y0 + 1, C('water', 2))
    def store(n, well):
        n.fill(well, O, 0)
    head(c, cx, y0, 6.4, 2.7, {'lid': shut, 'open': rain, 'apples': store}[top])
    if top == 'open':
        lay(c, rod, [(cx + 3, y0 - 1), (cx + 7, y0 - 7)], .7, O, 4)
        c.rect(cx + 2, y0 + 1, cx + 4, y0 + 1, C(O, 2))
    if top == 'apples':
        for x, y, ramp, t in ((9, 10, 'ember', 3), (14.4, 9.8, 'ember', 2), (7, 12.4, 'khaki', 3), (17, 12.4, 'ember', 3), (12, 12, 'ember', 3)):
            lay(c, ball, x, y, 2.5, 2.3, ramp, (t + 1, t, t - 1, t - 2))
        c.map(13, 6, ['.g', 'gG'], {'g': C('moss', 4), 'G': C('moss', 3)})
        lay(c, lambda n: (n.fill(ellipse(n.h, n.w, cx, y0, 6.4, 2.7) & (yy > y0) & (yy < y0 + 3), O, 4), n.fill(ellipse(n.h, n.w, cx, y0, 6.4, 2.7) & (yy == y0 + 1) & (xx < 9), O, 5)), line=(O, 0))
    ink(c)
    return done(c, cx)


def crate_box(c, x, y, w=14, h=10, seed=1, pale=1, lid=True):
    """Three planks to a side between two battens; `pale`: the one that is new. Its front's top left at x, y."""
    x1, y1 = x + w - 1, y + h - 1
    if lid:                                                   # the lid from above: two boards that no longer meet
        c.rect(x, y - 4, x1, y - 1, C(O, 4)); c.rect(x, y - 4, x1, y - 4, C(O, 5)); c.rect(x, y - 2, x1 - 3, y - 2, C(O, 2)); c.rect(x + 1, y - 3, x + 4, y - 3, C(O, 3))
    c.rect(x, y, x1, y1, C(O, 1))
    top = y
    for i in range(3):
        high = (h - 2) // 3 + (i < (h - 2) % 3)
        t = 4 if i == pale else 3
        c.rect(x, top, x1, top + high - 1, C(O, t)); c.rect(x, top + high - 1, x1, top + high - 1, C(O, t - 1))
        grain(c, box(c, x + 3, top, x1 - 3, top + high - 2), seed + i, 1)
        top += high + 1
    if lid:
        c.rect(x, y, x1, y, C(O, 1))
    for bx, t in ((x + 1, 4), (x1 - 2, 3)):
        c.rect(bx, y, bx + 1, y1, C(O, t)); c.rect(bx + 1, y, bx + 1, y1, C(O, t - 2))
        nail(c, bx, y + 1); nail(c, bx, y1 - 2)
    if not lid:                                               # its back edge, and the dark inside
        c.rect(x, y - 3, x1, y - 1, C(O, 0)); c.rect(x, y - 3, x1, y - 3, C(O, 3))


def crate():
    c, yy, xx = canvas(24, 26)
    crate_box(c, 4, 9)
    ink(c)
    return done(c, 11)


def straw(c, x0, x1, y, seed=2):
    """A bed of it, some hanging over the edge."""
    g = rng(seed)
    c.rect(x0, y - 1, x1, y, C('thatch', 2)); c.rect(x0, y - 2, x1, y - 2, C('thatch', 3))
    for x in range(x0, x1, 3):
        c.line(x, y, x + int(g.integers(-1, 3)), y - 3 - int(g.integers(0, 2)), C('thatch', 3 + x % 2))
        if g.random() < .5:
            c.line(x, y, x + 1, y + 2, C('thatch', 2))


def bottle(c, x, foot, glass, t, label=False):
    """Cork, neck, shoulder; the light goes down one side of it."""
    c.map(x, foot - 11, ['.cc.', '.ln.', '.ln.', '.nn.', 'lnnd', 'hnnd', 'hnnd', 'lnnd', 'lnnd', 'lnnd', 'lnnd'],
          {'c': C('hide', 4), 'n': C(glass, t), 'h': C(glass, t + 3), 'l': C(glass, t + 2), 'd': C(glass, t - 1)})
    if label:
        c.rect(x, foot - 5, x + 3, foot - 3, C(P, 4)); c.rect(x + 1, foot - 4, x + 2, foot - 4, C(P, 1)); c.rect(x + 3, foot - 5, x + 3, foot - 3, C(P, 2))


def turnip(c, x, y):
    x, y = int(x), int(y)
    c.map(x - 3, y - 8, ['.gG..g.', 'ggG.gG.', '.gG.gGg', '.ggGgG.', '..gGg..', '...G...'], {'g': C('leaf', 4), 'G': C('leaf', 3)})
    c.map(x - 2, y - 2, ['.pp..', 'PppqW', 'wwwvv', 'wwvvV', '.vV..'], {'p': C('wine', 3), 'P': C('wine', 4), 'q': C('wine', 2), 'w': C(LINEN, 5), 'W': C(LINEN, 4), 'v': C(LINEN, 4), 'V': C(LINEN, 3)})


def crate_open(goods='bottles'):
    """Bottles bedded in straw; or the turnips, pulled this morning."""
    c, yy, xx = canvas(30, 36)
    crate_box(c, 6, 19, seed=4, pale=2, lid=False)
    if goods == 'bottles':
        for x, up, glass, t, label in ((6, 1, 'moss', 1, False), (11, 0, 'cocoa', 2, True), (15, 2, 'moss', 1, False)):
            lay(c, bottle, x, 18 - up, glass, t, label)
        straw(c, 6, 19, 18)
    else:
        for x, y in ((9, 14), (16, 14), (12, 16)):
            lay(c, turnip, x, y)
        c.rect(6, 19, 19, 19, C(O, 4))
    ink(c)
    return done(c, 13)


def parcel(c, x0, y0, x1, y1, t=5, label=False):
    """Brown paper and string, the knot on top."""
    c.rect(x0, y0, x1, y1, C(PAPER, t)); c.rect(x0, y0, x1, y0 + 1, C(PAPER, t + 1)); c.rect(x1 - 1, y0 + 2, x1, y1, C(PAPER, t - 1)); c.rect(x0, y1, x1, y1, C(PAPER, t - 2))
    mid = x0 + (x1 - x0) // 3
    c.rect(mid, y0, mid, y1, C('umber', 2)); c.rect(x0, y0 + 3, x1, y0 + 3, C('umber', 2))
    c.map(mid - 1, y0 - 1, ['s.s', '.s.'], {'s': C('umber', 1)})
    if label:
        c.rect(mid + 2, y0 + 5, x1 - 2, y0 + 7, C(P, 4)); c.rect(mid + 3, y0 + 6, x1 - 3, y0 + 6, C(P, 1))


def crates_stack():
    """Two crates and what still has to go out today."""
    c, yy, xx = canvas(32, 46)
    low, high, top = Cel(32, 46), Cel(32, 46), Cel(32, 46)
    crate_box(low, 5, 30, 16, 11, 7); ink(low)
    crate_box(high, 8, 18, 13, 9, 9, 0); ink(high)
    parcel(top, 9, 7, 17, 14); ink(top)
    high.map(12, 21, ['.sss.', 's...s'], {'s': C(LINEN, 4)})    # a rope to lift it by
    for q in (low, high, top):
        c.put(q, 0, 0)
    return done(c, 13)


def bag(c, x, foot, rx, ry, lean=0, patch=False, mark=False):
    """A tied sack slumped on its belly, `lean` px to one side at the neck."""
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    y = foot - ry + 1
    slide = lean * np.clip((foot - yy) / (2 * ry), 0, 1.3)
    u, v = (xx - x - slide) / rx, (yy - y) / ry
    m = ((np.hypot(u, v * np.where(v < 0, 1, .86)) < 1) | ((np.abs(u) < .98) & (v > .1))) & (yy <= foot) & ~((yy == foot) & (np.abs(u) > .84))
    q = np.hypot(u + .45, v + .45)
    c.fill(m, LINEN, np.select([q < .55, q < 1.05, q < 1.42], [5, 4, 3], 2))
    top, nx = int(round(y - ry)), int(round(x + lean))
    c.map(nx - 3, top - 4, ['4.55.4.', '4455443', '.44443.', '.sssss.'], {'5': C(LINEN, 5), '4': C(LINEN, 4), '3': C(LINEN, 3), 's': C('umber', 2)})
    for dx, long in ((-2, 5), (0, 3), (2, 6)):                # it creases under the string
        c.line(nx + dx, top + 1, nx + dx + (dx > 0) - (dx < 0), top + long, C(LINEN, 3 if dx < 2 else 2))
    if patch:
        px, py = int(x - rx * .1), int(y)
        c.rect(px, py, px + 4, py + 4, C(LINEN, 3)); c.rect(px, py, px + 4, py, C(LINEN, 5)); c.map(px - 1, py - 1, ['s.s.s.s', '.......', 's.....s', '.......', 's.....s', '.......', 's.s.s.s'], {'s': C(LINEN, 1)})
    if mark:                                                  # the mill's ear of wheat, half washed off
        c.map(int(x) - 2, int(y - 1), ['..m..', 'm.m.m', '.mmm.', '..m..', '..m..'], {'m': C('umber', 3)})


def sack():
    c, yy, xx = canvas(26, 28)
    bag(c, 11, 23, 6, 6.4, 1, mark=True)
    ink(c)
    return done(c, 11)


def sacks():
    """The mill's, for the winter: one open for whoever is measuring."""
    c, yy, xx = canvas(42, 38)
    for x, foot, rx, ry, lean, patch, mark in ((13, 28, 6.2, 7.6, 2, False, True), (24, 27, 6.4, 6.8, -2, True, False)):
        lay(c, bag, x, foot, rx, ry, lean, patch, mark)
    def spilling(n):                                          # its mouth rolled down, barley to the brim
        half = np.select([yy < 25, yy < 28, yy < 32], [5.4, 6.2, 7], 6)
        m = (np.abs(xx - 19) <= half) & (yy >= 23) & (yy <= 32)
        n.fill(m, LINEN, np.where(xx < 16, 5, np.where(xx < 22, 4, 3)) - (yy > 31))
        for x, y, long in ((15, 27, 4), (20, 28, 3), (23, 26, 5)):
            n.line(x, y, x + (x > 18), y + long, C(LINEN, 3 if x < 22 else 2))
        n.map(12, 21, ['..5555554444...', '.555555444443..', '55..........33.', '.5..........33.', '..4433333333...'], key(drift='012345'))
        n.rect(14, 23, 23, 24, C('thatch', 2)); n.rect(15, 23, 20, 23, C('thatch', 3))
        n.map(21, 17, ['...54', '..54.', '.54..', '444..', '4442.', '.42..'], WORN)
    lay(c, spilling)
    return done(c, 19)


def basket(what='bread'):
    """For a visit: bread under a cloth, and three apples; or what the Deepwood gave."""
    c, yy, xx = canvas(26, 28)
    lay(c, rod, arc(11, 15, 6.2, 180, 0), .7, 'hide', 3)
    if what == 'bread':
        lay(c, ball, 8, 14.6, 3.6, 2.4, 'hide', (5, 4, 3, 2))
        for x, t in ((13, 2), (16, 3)):
            lay(c, ball, x, 14.6, 2, 2, 'ember', (t + 1, t, t - 1, t - 2))
    else:
        for x, y, rx, t in ((13.6, 13.4, 2.6, 2), (7.6, 14, 2.9, 3), (11, 12.4, 2.6, 3), (15.8, 14.8, 2.2, 3), (11, 15, 2.6, 2)):     # caps, each on a pale stalk
            lay(c, lambda n: (n.rect(int(x), int(y), int(x) + 1, int(y) + 3, C(LINEN, 4)), ball(n, x, y, rx, 1.8, 'umber', (t + 1, t, t - 1, t - 2))))
    m = (yy >= 16) & (yy <= 23) & (np.abs(xx - 11) <= 6.8 - (yy - 16) * .26)
    c.fill(m, 'hide', np.where((xx // 2 + yy // 2) % 2 == 0, 3, 2) + (xx < 8) - (xx > 15))
    c.fill(m & (yy == 16), 'hide', 4); c.fill(m & (yy == 17), 'hide', 1); c.fill(m & (yy == 23), 'hide', 1)
    if what == 'bread':
        c.map(4, 15, ['.55555', '554544', '.44343', '..343.', '...3..'], key(drift='012345'))
    ink(c)
    return done(c, 11)


# ------------------------------------------------------------------ on wheels

def wheel(c, x, y, r, spokes=6, new=None):
    """An iron tyre, a rim, spokes let into the hub; `new`: the one that was changed."""
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    d, a = np.hypot(xx - x, yy - y), np.arctan2(yy - y, xx - x)
    side, rim, hub = (xx - x) + (yy - y), r - (2.8 if r > 7 else 2.1), min(2.1, r / 4)
    c.fill(d < r + 1, 'ink', 0)
    c.fill((d < r) & (d >= r - 1.1), IRON, np.where(side < -r * .5, 4, np.where(side > r * .6, 1, 2)))
    c.fill((d < r - 1.1) & (d >= rim), O, np.where(side < -r * .4, 4, np.where(side > r * .4, 2, 3)))
    for k in range(spokes):
        turn = (a - np.pi / 2 - k * 2 * np.pi / spokes + np.pi) % (2 * np.pi) - np.pi
        c.fill((d < rim) & (np.abs(np.sin(turn)) * d < (.75 if r > 7 else .5)) & (np.cos(turn) > 0), O, 5 if k == new else 3)
    c.fill(d < hub, O, 4); c.fill(d < hub - .9, IRON, 1)


def mailbag(c, x, y):
    """The post's own sack, strapped, and never quite shut. Its top left at x, y."""
    paper = {'w': C(P, 5), 'v': C(P, 2), 'W': C(P, 3)}
    lay(c, lambda n: n.map(x + 2, y, ['wwwwww.', 'vwwwwvW', 'wvwwvwW', 'wwvvwwW'], paper))
    lay(c, lambda n: n.map(x + 6, y + 2, ['wwwwww', 'vwwwvW', 'wvwvwW', 'wwvwwW'], paper))
    def body(n):
        yy, xx = np.mgrid[0:n.h, 0:n.w]
        m = ellipse(n.h, n.w, x + 6.5, y + 11.5, 7, 7) & (yy > y + 5) & (yy < y + 18)
        q = np.hypot((xx - x - 6.5) / 7 + .4, (yy - y - 11) / 7 + .45)
        n.fill(m, 'slate', np.select([q < .5, q < 1.05, q < 1.4], [4, 3, 2], 1))
        n.rect(x + 1, y + 5, x + 12, y + 7, C('slate', 3)); n.rect(x + 1, y + 5, x + 8, y + 5, C('slate', 5)); n.rect(x + 1, y + 7, x + 12, y + 7, C('slate', 1))
        n.rect(x + 6, y + 4, x + 7, y + 13, C('boot', 2)); n.rect(x + 6, y + 4, x + 6, y + 12, C('boot', 3))      # the strap and its buckle
        n.map(x + 5, y + 9, ['yyyy', 'y..o', 'oooo'], {'y': C('gilt', 3), 'o': C('gilt', 2)})
    lay(c, body)


def hamper(c, x0, y0, x1, y1):
    """Wicker, with somebody's dinner in it."""
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    m = box(c, x0, y0, x1, y1)
    c.fill(m, 'hide', np.where((xx // 2 + yy // 2) % 2 == 0, 3, 2) + (xx < x0 + 2) - (xx > x1 - 2))
    c.rect(x0, y0, x1, y0 + 1, C('hide', 4)); c.rect(x0, y0 + 2, x1, y0 + 2, C('hide', 1)); c.rect(x0, y1, x1, y1, C('hide', 1))
    c.rect((x0 + x1) // 2, y0, (x0 + x1) // 2 + 1, y0 + 4, C('boot', 1)); c.rect((x0 + x1) // 2, y0 + 4, (x0 + x1) // 2 + 1, y0 + 4, C('gilt', 3))


def cart():
    """The post's own: its sack, what it carries in brown paper, and somebody's hamper."""
    c, yy, xx = canvas(68, 52)
    g = 44
    mailbag(c, 12, 9)
    lay(c, parcel, 27, 17, 39, 27, 5, True); lay(c, parcel, 29, 10, 37, 16, 4)
    lay(c, hamper, 41, 18, 51, 27)
    lay(c, rod, [(50, 30), (64, g - 1)], 1.1, O, 3)              # the shaft, resting on the grass
    for y, t, s in ((27, 4, 3), (30, 3, 5)):
        level(c, 11, y, 53, y + 2, t, s)
    c.rect(35, 28, 40, 28, C(O, 1)); c.rect(36, 29, 40, 29, C(O, 5))   # split, along the grain
    for x, t in ((11, 4), (25, 3), (40, 3), (52, 3)):
        upright(c, x, 24, x + 2, 33, t); nail(c, x + 1, 27); nail(c, x + 1, 30)
    upright(c, 14, 34, 16, g, 3)
    wheel(c, 32, 35, 8.6, new=5)
    ink(c)
    tuft(c, 11, g, 3)
    return done(c, 33)


# ------------------------------------------------------------------ what stands by the road

def post_box():
    """Painted when the post began again. It wants doing."""
    c, yy, xx = canvas(30, 44)
    g, cx = 38, 13
    upright(c, cx - 1, 24, cx + 1, g, 3); c.line(cx - 5, 26, cx - 1, 30, C(O, 3)); c.line(cx + 5, 26, cx + 1, 30, C(O, 1))
    body = box(c, cx - 6, 10, cx + 6, 25)
    c.fill(body, 'ember', np.where(xx < cx - 3, 3, np.where(xx < cx + 3, 2, 1)))
    c.rect(cx - 6, 10, cx + 6, 11, C('ember', 0)); c.rect(cx - 6, 25, cx + 6, 25, C('ember', 0))
    c.rect(cx - 6, 22, cx + 6, 22, C(IRON, 3)); c.rect(cx - 6, 22, cx - 2, 22, C(IRON, 4)); c.rect(cx - 6, 23, cx + 6, 23, C('ember', 0))   # an iron band
    lay(c, lambda n: n.map(cx - 3, 9, ['.wwwww', 'wvwwvW', 'wwvvwW', 'wwwwwW', 'wwwwWW'], {'w': C(P, 5), 'v': C(P, 2), 'W': C(P, 3)}))        # one that will not go down
    c.rect(cx - 5, 14, cx + 4, 16, C('gilt', 2)); c.rect(cx - 5, 14, cx + 1, 14, C('gilt', 3)); c.rect(cx - 4, 15, cx + 3, 15, INK)
    c.rect(cx + 3, 18, cx + 4, 19, C('gilt', 2)); c.dot(cx + 3, 19, INK)                                                                     # the keyhole
    c.map(cx - 5, 18, ['44..', '34..', '.2..'], WORN); c.map(cx + 2, 24, ['443', '.2.'], WORN)                                               # where the paint has gone
    roof = poly(44, 30, [(cx - 7, 5), (cx + 7, 5), (cx + 9, 9), (cx - 9, 9)])
    def cover(n):
        n.fill(roof, 'slate', np.where(xx < cx - 2, 3, 2)); n.fill(roof & (yy == 5), 'slate', 4); n.fill(roof & (yy == 9), 'slate', 1)
        n.rect(cx + 1, 6, cx + 1, 8, C('slate', 1)); n.rect(cx - 4, 6, cx - 4, 8, C('slate', 1)); n.map(cx + 3, 5, ['mmm.', '.mMM'], {'m': C('moss', 4), 'M': C('moss', 3)})
    lay(c, cover)
    ink(c)
    tuft(c, cx - 4, g, 2); tuft(c, cx + 3, g, 3)
    return done(c, cx)


def signpost():
    """Two ways to go. The lower arm was broken once, and plated."""
    c, yy, xx = canvas(46, 44)
    x, g = 21, 39
    upright(c, x - 1, 6, x + 1, g - 1, 3, 3); c.rect(x - 1, 5, x, 5, C(O, 5))
    for pts, seed in (([(12, 10), (33, 9), (37, 13), (33, 17), (12, 17)], 2), ([(32, 21), (13, 20), (9, 24), (13, 28), (32, 28)], 6)):
        m = poly(44, 46, pts)
        solid(c, m, O, 4, 2); grain(c, m & move(m, -1, -1) & move(m, 1, 1), seed, 4)
    carved = {'x': C(O, 1)}
    c.map(15, 12, ['..x..xx.xxx.x...', '.xxx............', 'xxxxx.xxx.xx....'], carved); c.map(14, 23, ['xxx.x.xx...x..', '..........xxx.', 'xx.xxxx..xxxxx'], carved)
    c.map(28, 21, ['4433', '3332', '3332', '3332', '3221', '3221', '2211'], key(soot='012345')); c.rect(29, 25, 30, 25, C('umber', 2))
    for y in (11, 15):
        nail(c, x, y)
    footing(c, x, g)
    ink(c)
    tuft(c, x + 5, g, 3); tuft(c, x - 8, g, 2)
    return done(c, x)


# ------------------------------------------------------------------ on a line


def chest(opened=False):
    """Dark oak and iron. Whatever it holds keeps to the shadow."""
    w, h = 34, 42
    c, yy, xx = canvas(w, h)
    x0, x1, y, y1 = 6, 25, 24, 33
    wood, straps = 'cocoa', (x0 + 2, x1 - 4)
    c.rect(x0, y, x1, y1, C(wood, 2))
    for yb, t in ((y + 2, 3), (y + 6, 3)):
        c.rect(x0, yb, x1, yb, C(wood, t)); c.rect(x0, yb + 3, x1, yb + 3, C(wood, 1))
    grain(c, box(c, x0 + 1, y + 2, x1 - 1, y1 - 1), 5, 6)
    c.rect(x0, y1, x1, y1, C(wood, 0)); c.rect(x1 - 1, y, x1, y1, C(wood, 1))
    def lid_at(up):
        return (yy >= up) & (yy <= y - 1) & (np.abs(xx - 15.5) <= 9.5 - np.array([2.6, 1.2, .5])[np.clip(yy - up, 0, 2)] * (yy < up + 3))
    iron = lambda m, x: (c.fill(m & (xx >= x) & (xx <= x + 2), IRON, 3 - (xx == x + 2) + (xx == x)))
    if opened:
        back = lid_at(8) & (yy < 21)
        c.fill(back, wood, 1); c.fill(back & ~move(back, 0, 1), wood, 4); c.fill(back & move(back, 0, 1) & ~move(back, 0, 2), wood, 2); c.fill(back & (yy > 15), wood, 0)
        c.fill(back & (yy == 12), wood, 0)
        for x in straps:
            c.fill(back & (xx >= x) & (xx <= x + 2) & (yy > 9), IRON, np.where(yy < 15, 2, 1))
        # emptied: its red lining, and the one coin nobody could reach
        lining = ellipse(h, w, 15, 23.4, 9.2, 3.6) & (yy < y)
        c.fill(lining, 'red', np.where(xx < 11, 1, 0)); c.fill(lining & (yy < 21), wood, 0)
        c.dot(21, 23, C('gilt', 3)); c.dot(22, 23, C('gilt', 1))
    else:
        dome = lid_at(14)
        c.fill(dome, wood, np.select([yy < 16, yy < 19, yy < 22], [4, 3, 2], 1) - (xx > 23))
        c.fill(dome & ((yy == 17) | (yy == 20)), wood, 1); grain(c, dome & (yy > 15), 8, 7)
        for x in straps:
            iron(dome, x)
        c.rect(x0, 22, x1, 23, C(IRON, 3)); c.rect(x0, 22, 16, 22, C(IRON, 4)); c.rect(x0, 23, x1, 23, C(IRON, 1))
    for x in straps:
        iron(box(c, x, y, x + 2, y1), x)
        nail(c, x + 1, y1 - 3)
    c.rect(x0, y, x1, y, C(IRON, 3)); c.rect(x0, y, 14, y, C(IRON, 4))
    c.map(13, y - 2 if not opened else y, ['eeedc', 'eyyoc', 'eykoc', 'dykob', '.cbb.'], {**WORN, 'y': C('gilt', 3), 'o': C('gilt', 2), 'k': INK})
    ink(c)
    return done(c, 15)


CROW = '''
..kk....
okkkk...
..kKkkk.
..kkKKkk
...kkk.k
...o.o..'''.split()


def scarecrow():
    """A sack, a coat past mending, a hat that went out with somebody's grandfather. The crow keeps its distance."""
    c, yy, xx = canvas(44, 42)
    x, g = 15, 37
    rod(c, [(x, 14), (x + 1, 26), (x, g)], 1.1, O, 3)
    rod(c, [(3, 19), (14, 17), (27, 19)], .8, O, 3)              # a branch across, as it grew
    for hx, way in ((2, -1), (26, 1)):                           # straw at the cuffs
        for i in range(3):
            c.line(hx + (way > 0) * 1, 19, hx + way * (1 + i % 2) + (way > 0) * 1, 21 + i, C('straw', 3 - i % 2))
    def coat(n):
        m = poly(42, 44, [(11, 17), (19, 17), (21, 31), (9, 30)]) | poly(42, 44, [(4, 17), (13, 16), (12, 21), (5, 22)]) | poly(42, 44, [(18, 16), (26, 18), (25, 23), (18, 21)])
        for hx, deep in ((9, 2), (12, 4), (15, 1), (18, 3), (21, 2)):   # its hem is all tears
            m &= ~((xx >= hx) & (xx <= hx + 1) & (yy > 31 - deep))
        n.fill(m, 'tar', np.where(xx < 12, 4, np.where(xx < 18, 3, 2))); n.fill(m & ~move(m, 1, 1), 'tar', 5); n.fill(m & ~move(m, -1, -1), 'tar', 1)
        n.line(15, 18, 15, 28, C('tar', 1)); n.line(12, 19, 11, 27, C('tar', 2)); n.line(18, 20, 19, 27, C('tar', 1))
        n.rect(17, 24, 19, 26, C('umber', 3)); n.rect(17, 24, 19, 24, C('umber', 4)); n.rect(8, 19, 9, 20, C('tar', 1))    # a patch; a hole
    lay(c, coat)
    def sacking(n):
        ball(n, x, 12, 4, 4.4, LINEN, (5, 4, 3, 2)); n.rect(x - 2, 16, x + 2, 16, C('umber', 2)); n.map(x - 3, 17, ['4.44.4'], key(drift='012345'))
        n.line(x - 2, 10, x - 1, 14, C(LINEN, 3)); n.line(x + 1, 9, x + 2, 14, C(LINEN, 2))
    lay(c, sacking)
    lay(c, lambda n: n.map(x - 7, 4, ['.....3332.....', '....433322....', '....433222....', '....111111....', '.4333333322...', '433333332222..', '..22......2221'], key(hide='012345')))
    lay(c, lambda n: n.map(34, g - 5, CROW, {'k': C('jet', 1), 'K': C('jet', 3), 'o': C('gilt', 1)}, flip=True))
    ink(c)
    tuft(c, x - 4, g, 2); tuft(c, x + 3, g, 2)
    return done(c, x)


def hung(n, rope, x0, w, h, ramp, t=4, seed=0, lean=80):
    """A cloth on the line: its folds fall straight, the wind has it by the foot, the water by the hem."""
    for i in range(w):
        long = h + int(round(1.3 * np.sin(i / 2.9 + seed)))
        for j in range(long):
            f = np.sin((i - j * .2) / 1.9 + seed)
            n.dot(x0 + i + j * j // lean, rope(x0 + i) + 1 + j, C(ramp, t + (f > .45) - (f < -.55) - (j >= long - 3) - (i >= w - 2)))


SHIRT = '''
...45..54....
..455555443..
.45555554443.
4555555544433
454555554.343
44.555544..33
3..555544..3.
...545544....
...545544....
...555543....
...554543....
...455443....
....34433....'''.split()


def washing(which):
    """Monday's: the sheet; the shirt and what goes over it; or a length of cloth home from the dyer's; or twelve yards that were white (Desk). Its box of cloth swings, the posts don't."""
    w, h = 62, 42
    c, yy, xx = canvas(w, h)
    x0, x1, g = 8, 51, 36
    rope = lambda x: int(round(9 + 5 * 4 * (x - x0) / (x1 - x0) * (1 - (x - x0) / (x1 - x0))))
    if which == 1:
        lay(c, hung, rope, 12, 19, 17, P, 4, .6)
        def towel(n):
            hung(n, rope, 36, 8, 10, P, 4, 2)
            yy, xx = np.mgrid[0:n.h, 0:n.w]
            n.fill(n.a & ((yy == 21) | (yy == 23)), 'slate', 3)
        lay(c, towel)
        pegs = (13, 21, 29, 37, 42)
    if which == 2:
        lay(c, lambda n: n.map(12, rope(18) + 1, SHIRT, key(plaster='012345')))
        lay(c, hung, rope, 28, 8, 11, 'wine', 3, 1)
        lay(c, lambda n: n.map(39, rope(43) + 1, BREECHES, key(moss='..345')))
        pegs = (15, 20, 29, 34, 40, 45)
    if which == 3:
        lay(c, hung, rope, 12, 21, 18, 'slate', 3, 0, 70)
        lay(c, hung, rope, 37, 9, 12, 'thatch', 3, 4)
        pegs = (13, 20, 27, 32, 38, 44)
    if which == 4:
        lay(c, hung, rope, 12, 9, 13, P, 4, .6)
        lay(c, hung, rope, 24, 21, 17, 'moss', 3, 2, 70)
        pegs = (13, 19, 25, 34, 43)
    for x, lean in ((x0 - 2, 0), (x1 - 1, 1)):                  # the second post has given a little
        for y in range(5, g + 1):
            o = lean * (y < 16)
            for i, t in enumerate((4, 3, 1)):
                c.dot(x + i + o, y, C(O, t))
        grain(c, box(c, x + 1, 12, x + 1, g), x, 3, True); c.rect(x + lean, 5, x + 1 + lean, 5, C(O, 5))
        c.rect(x + lean, 10, x + 2 + lean, 10, C('umber', 2))
    ink(c)
    for x in range(x0 + 1, x1):
        c.dot(x, rope(x), C(LINEN, 5 if x % 4 else 3))
    for x in pegs:
        c.rect(x, rope(x) - 1, x, rope(x) + 1, C(O, 5)); c.dot(x + 1, rope(x) + 1, C(O, 2))
    y = rope(x0 + 2)
    return done(c, 29.5, sway=[[10, y, 40, g - y - 4]])


# ------------------------------------------------------------------ fences


def paling(c, x, top, foot, tones=(4, 3, 3, 1), seed=1):
    """Four wide, cut on the slant so the rain runs off."""
    for i, t in enumerate(tones):
        c.rect(x + i, top + (2, 1, 0, 0)[i], x + i, foot, C(O, t))
    c.dot(x + 2, top, C(O, 5)); c.dot(x + 1, top + 1, C(O, 5))
    grain(c, box(c, x + 1, top + 3, x + 2, foot), seed, 2, True)


def away(c, y0, y1, ramp=O, lit=5, dark=2):
    """The top rail of a run that goes away from us, seen from above over the ground's rows `y0` to `y1`: it hides the one under it."""
    c.rect(26, y0 - 10, 26, y1 - 10, C(ramp, lit)); c.rect(27, y0 - 10, 27, y1 - 10, C(ramp, dark))


def fence(n, winter=False, kind=None):
    """One cell of paling. Which neighbours are fence too: N=1, E=2, S=4, W=8. Half a pale on the border: the neighbour has the other half.
    What runs north goes away from us (draw the back row first): its posts stand two cells apart, and from one to the next the rail runs over the
    grass. `kind`, of such a run (n = 5): the 'rail' between two posts, a post that has 'given' way to the bindweed."""
    c, yy, xx = canvas(48, 48)
    X, Y = 16, 16
    post = kind in (None, 'given')
    if n & 1:
        lay(c, away, Y - 2, Y + 14)
        grain(c, box(c, X + 10, Y - 11, X + 10, Y + 3), n + len(kind or ''), 2, True)
        if winter:
            away(c, Y - 2, Y + 14, 'snow', 5, 3)
    for bit, x0, x1, rails in ((2, 8, 20, (6, 10)), (8, -5, 8, (5, 11))):       # no two rails at one height: they meet behind a pale
        for y in rails if n & bit else ():
            c.rect(X + x0, Y + y, X + x1, Y + y, C(O, 4)); c.rect(X + x0, Y + y + 1, X + x1, Y + y + 1, C(O, 2))
    if n & 2:
        paling(c, X + 14, Y + 4, Y + 14, seed=3)
    if n & 8:
        paling(c, X - 2, Y + 4, Y + 14, seed=3)
    top = Y + 1
    if kind == 'given':
        one = canvas(48, 48)[0]
        paling(one, X + 6, top, Y + 14, (5, 4, 3, 1), 2)
        for y in range(top, Y + 11):
            one.c[y] = np.roll(one.c[y], -round((Y + 11 - y) / 5))
        c.put(one, 0, 0)
    elif post:
        lay(c, paling, X + 6, top, Y + 14, (5, 4, 3, 1), 2)
        nail(c, X + 8, Y + 6)
    if winter and post:
        if n & 10 or not n:
            snow(c, 0, 2)
        x = X + 6 - 2 * (kind == 'given')
        c.rect(x + 1, top - 1, x + 3, top, C('snow', 5)); c.rect(x, top + 1, x + 1, top + 1, C('snow', 4))
    ink(c)
    if n & 5 and not n & 10 and not winter:                   # nobody scythes round them
        for x, y in (((X + 4, Y + 14), (X + 10, Y + 14)) if post else ((X + 8, Y + 9),)):
            tuft(c, x, y - 1, 3 if post else 4, 1)
    if kind == 'given' and not winter:                        # it has got as far as the top, and flowers there
        for i in range(12):
            x = X + 7 - i // 5 + round(2 * np.sin(i * .8))
            c.dot(x, Y + 13 - i, C('leaf', 3 + i % 2))
            if i % 3 == 0:
                side = 1 if np.cos(i * .8) > 0 else -1
                c.dot(x + side, Y + 13 - i, C('leaf', 5)); c.dot(x + side, Y + 14 - i, C('leaf', 3))
        for x, y in ((X + 4, Y + 3), (X + 9, Y + 7)):
            c.dot(x, y, C('petal', 5)); c.dot(x + 1, y, C('petal', 4)); c.dot(x, y + 1, C('petal', 4))
    if n & 1:                                                 # it goes on: no line drawn across it where the next cell's begins
        c.c[Y - 13, X + 8:X + 13] = -1
    if n & 10:
        c.c[:, :X] = c.c[:, X + 16:] = -1
    made, about = done(c, X + 8, cut=(X, X + 15) if n & 10 else None)
    air = Y + 15 - int(np.nonzero(c.a.any(axis=1))[0].max())
    if air:                                                   # a rail alone hangs over its ground, which is the posts': stood on its own lowest pixel it left a gap at each
        whole = Cel(made.w, made.h + air); whole.put(made, 0, 0)
        made, about['foot'][1] = whole, about['foot'][1] + air
    return made, about


def gate(shut, winter=False):
    """It hangs between two halves of pale, so it stands in a run of fence as any cell does; two strap hinges, and a ring to lift."""
    c, yy, xx = canvas(48, 48)
    X, Y = 16, 16
    paling(c, X + 14, Y + 4, Y + 14, seed=3); paling(c, X - 2, Y + 4, Y + 14, seed=3)
    def leaf(n):
        for i, (x0, x1, up, t) in enumerate(((3, 4, 2, 4), (5, 7, 1, 3), (8, 9, 2, 4), (10, 12, 0, 3))):
            n.rect(X + x0, Y + 1 + up, X + x1, Y + 13, C(O, t)); n.rect(X + x1, Y + 1 + up, X + x1, Y + 13, C(O, t - 2)); grain(n, box(n, X + x0, Y + 4, X + x1, Y + 12), i, 1, True)
        n.line(X + 3, Y + 11, X + 12, Y + 6, C(O, 4)); n.line(X + 3, Y + 12, X + 12, Y + 7, C(O, 1))                     # the brace
        for y in (5, 11):
            n.rect(X + 3, Y + y, X + 7, Y + y, C(IRON, 2)); n.dot(X + 3, Y + y, C(IRON, 4))
        n.rect(X + 11, Y + 8, X + 11, Y + 9, C(IRON, 4))
    if shut:
        lay(c, leaf)
    else:                                                     # swung away from us: seen on its edge
        lay(c, lambda n: (n.rect(X + 3, Y - 5, X + 4, Y + 12, C(O, 3)), n.rect(X + 3, Y - 5, X + 3, Y + 12, C(O, 4)), n.rect(X + 5, Y - 6, X + 5, Y + 9, C(O, 1)), n.rect(X + 4, Y - 6, X + 4, Y - 6, C(O, 5)), n.rect(X + 3, Y + 4, X + 4, Y + 4, C(IRON, 2))))
    if winter:
        snow(c, 0, 2)
    ink(c)
    c.c[:, :X], c.c[:, X + 16:] = -1, -1
    return done(c, X + 8, cut=(X, X + 15))


# ------------------------------------------------------------------ beds


def tub(c, cx, y0, g, slipped=0):
    """Half a cask: earth to the brim, two hoops of which one has slipped, and what the watering has done to it."""
    cask(c, cx, y0, g, 5.2, 1.7, (y0 + 2, y0 + 6 + slipped), {1: -1, 3: 1}, (-.6, -.1, .42, .8), sawn=.5)
    c.rect(cx - 3, y0 + 5, cx - 2, y0 + 5, C('umber', 1)); c.rect(cx + 1, g, cx + 3, g, C(O, 1))
    head(c, cx, y0, 6.9, 2.4, lambda n, well: (n.fill(well, 'soil', 2), n.rect(cx - 4, y0, cx - 1, y0, C('soil', 3))))


FOXGLOVE = ['.g..', '.gg.', '.oO.', 'ooO.', 'oOxO', '.oO.', 'oOxO', 'ooOx', 'oOxO', '.Ox.']


def planter(kind=1):
    """Before the doors of the upper street: cranesbill that has got out; a bay somebody clips on Sundays, tied to its stake; foxgloves nobody planted."""
    c, yy, xx = canvas(28, 36)
    cx, g = 13, 30
    tub(c, cx, 21, g - 1, kind % 2)
    if kind == 1:
        greenery(c, cx - 6, cx + 5, 21, 6, 'leaf', 6)
        for x, y, n in ((cx - 7, 19, 5), (cx - 5, 21, 6), (cx - 4, 21, 3), (cx + 4, 20, 3)):   # over the rim, and down
            c.rect(x, y, x + 1, y + n - 1, C('leaf', 3)); c.rect(x, y, x, y + n - 2, C('leaf', 4)); c.dot(x, y + n, C('leaf', 2))
        for x, y in ((7, 16), (12, 14), (16, 16), (9, 19), (14, 18), (6, 23)):
            c.map(x, y, ['oO', 'Ox'], {'o': C('lilac', 3), 'O': C('lilac', 2), 'x': C('lilac', 1)})
    if kind == 2:
        lay(c, rod, [(cx + 3, 21), (cx + 3, 9)], .6, O, 3)
        c.rect(cx, 13, cx, 20, C('cocoa', 2)); c.rect(cx - 1, 17, cx - 1, 20, C('cocoa', 3))
        for x, y, r, t in ((cx - .5, 10, 5.2, 0), (cx - 3.2, 12, 3.2, 0), (cx + 3, 11.4, 3.6, -1), (cx - 1, 6.6, 3.4, 0), (cx + 2, 7, 3, -1)):
            ball(c, x, y, r, r - .5, 'pine', (4 + t, 3 + t, 2 + t, 1))
        spots = rng(5)
        for _ in range(11):                                   # leaves stand out where the light finds them
            x, y = int(spots.integers(cx - 6, cx + 5)), int(spots.integers(4, 14))
            if c.a[y, x] and c.a[y + 1, x + 1] and c.a[y + 2, x]:
                c.map(x, y, ['aa', '.b'], {'a': C('pine', 5 if x + y < cx + 9 else 3), 'b': C('pine', 2)})
        c.map(cx, 16, ['sss.', '..ss'], {'s': C(LINEN, 4)})
    if kind == 3:
        greenery(c, cx - 6, cx + 5, 21, 5, 'leaf', 9)
        for x, y, foot in ((cx - 6, 8, 19), (cx, 4, 18), (cx + 3, 10, 19)):
            c.line(x + 1, y, x + 1, foot, C('leaf', 3)); c.map(x, y, FOXGLOVE[:foot - y - 3], {'g': C('leaf', 5), 'o': C('wine', 4), 'O': C('wine', 3), 'x': C('wine', 1)})
    ink(c)
    return done(c, cx)


def fieldstones(c, x0, y):
    """Whatever came up under the spade, set in a row."""
    x = x0
    for wide, high, t in ((5, 3, 3), (3, 2, 4), (4, 4, 3), (4, 3, 4)):
        lay(c, ball, x + wide / 2 - .5, y - high / 2 + .5, wide / 2 + .2, high / 2 + .2, S, (min(5, t + 1), t, t - 1, t - 2))
        x += wide
    c.map(x0 + 6, y - 1, ['gg', 'gG'], {'g': C('moss', 3), 'G': C('moss', 2)})


def greenery(c, x0, x1, foot, high, ramp='leaf', seed=1):
    """A bank of leaves, ragged along its top."""
    g = rng(seed)
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    tops = {x: foot - high + int(g.integers(0, 3)) + abs(2 * x - x0 - x1) // 7 for x in range(x0, x1 + 1)}
    for x, top in tops.items():
        for y in range(top, foot + 1):
            c.dot(x, y, C(ramp, 4 if y < top + 2 else 3 if y < top + 4 else 2))
    for x in range(x0 + 1, x1 - 1, 3):
        y = tops[x] + 2 + int(g.integers(0, 2))
        c.line(x, y, x + 1, y + 2, C(ramp, 5 if x % 2 else 2))


POPPY = ['.oO.', 'oOOx', 'OkkX', '.Xx.'], {'o': ('ember', 4), 'O': ('ember', 3), 'x': ('ember', 2), 'X': ('ember', 2), 'k': ('ink', 0)}


CORNFLOWER = ['o.o.', 'OoOo', '.OO.'], {'o': ('blue', 2), 'O': ('blue', 1)}


MARIGOLD = ['.oo.', 'oOOo', '.OO.'], {'o': ('amber', 4), 'O': ('amber', 3)}


DAISY = ['ww', 'wy'], {'w': (P, 5), 'y': ('amber', 3)}


SPIKE = ['.o', 'oo', 'oO', 'oO', '.O'], {'o': ('lilac', 2), 'O': ('lilac', 1)}


def flowerbed(kind, twin=False):
    """What seeded itself, and was let stay: one flower, and a little of another. `twin`: the bed beside it, no copy of the first."""
    c, yy, xx = canvas(28, 34)
    g = 28
    blooms = {('red', False): [(POPPY, 6, 12), (POPPY, 14, 9), (POPPY, 10, 15), (DAISY, 18, 16)],
              ('red', True): [(POPPY, 9, 8), (POPPY, 16, 13), (DAISY, 6, 15), (DAISY, 14, 17), (SPIKE, 13, 12)],
              ('blue', False): [(CORNFLOWER, 6, 13), (CORNFLOWER, 12, 10), (CORNFLOWER, 16, 14), (SPIKE, 10, 14), (DAISY, 14, 18)],
              ('blue', True): [(SPIKE, 7, 11), (SPIKE, 11, 9), (SPIKE, 17, 12), (CORNFLOWER, 13, 14), (CORNFLOWER, 6, 17), (DAISY, 18, 17)],
              ('yellow', False): [(MARIGOLD, 7, 12), (MARIGOLD, 14, 10), (MARIGOLD, 17, 15), (MARIGOLD, 11, 16)],
              ('yellow', True): [(MARIGOLD, 10, 9), (MARIGOLD, 6, 15), (MARIGOLD, 15, 13), (DAISY, 18, 17), (DAISY, 12, 17)]}[kind, twin]
    for (rows, _), x, y in blooms:
        c.line(x + 1 + (x < 12), y + 2, x + 1 + (x < 12), 22, C('leaf', 3))
    greenery(c, 6, 21, 25, 7, 'leaf', {'red': 1, 'blue': 4, 'yellow': 7}[kind] + 11 * twin)
    if twin:                                                  # a grass gone to seed
        c.line(18, 21, 19, 13, C('dry', 2)); c.map(18, 9, ['.4', '43', '43', '.3'], key(dry='01234'))
    for (rows, look), x, y in blooms:
        lay(c, lambda n: n.map(x, y, rows, {k: C(*v) for k, v in look.items()}), line=('leaf', 2))
    fieldstones(c, 6, g - 1)
    if twin:
        c.c[g - 4:g, 6:22] = c.c[g - 4:g, 21:5:-1]            # its stones the other way about
    ink(c)
    for x in (5, 22):                                         # leaf runs into leaf: no line between two beds
        c.c[:g - 4, x] = np.where(c.c[:g - 4, x] == INK, C('leaf', 1), c.c[:g - 4, x])
    return done(c, 13.5)


def kitchen_garden(age, tools=False, west=False, east=False):
    """One cell of a bed, sown in rows: just raked, up, half grown, ready. `west`, `east`: the bed goes on that way, and has no end board there."""
    c, yy, xx = canvas(28, 36)
    x0, x1, y0, g = 6, 21, 16, 30
    c.rect(x0, y0, x1, g, C('soil', 2))
    for i, y in enumerate((y0 + 2, y0 + 6, y0 + 10)):           # raked into ridges
        c.rect(x0, y, x1, y, C('soil', 0)); c.rect(x0, y + 1, x1, y + 1, C('soil', 3)); grain(c, box(c, x0, y + 1, x1, y + 3), i + 1, 3)
        c.rect(x0 + 2 + i * 5, y + 1, x0 + 5 + i * 5, y + 1, C('soil', 4))
    c.rect(x0, y0 - 1, x1, y0, C(O, 2)); c.rect(x0, y0 - 1, x1, y0 - 1, C(O, 3)); c.rect(x0, y0 + 1, x1, y0 + 1, C('soil', 0))
    leaf = key(leaf='...dcba')
    if age == 1:                                                # a tag, so that nobody digs there
        lay(c, lambda n: n.map(8, y0 + 1, ['555', '454', '.3.', '.2.'], WORN), line=('soil', 0))
    if tools:                                                   # the trowel, left where the work stopped
        lay(c, lambda n: n.map(12, y0 + 4, ['.....55', '....543', '..cd2..', '.ddd...', 'eddc...', 'edc....'], WORN), line=('soil', 0))
    if age == 2:
        for row, y in enumerate((y0 + 3, y0 + 9)):
            for k in range(4):
                x = x0 + 1 + k * 4
                c.map(x, y, (['a.b', '.b.'], ['.ab', 'ab.'])[(k + row) % 2], leaf)
    if age >= 3:                                                # leeks at the back; what grows low in front
        for k in range(4):
            x, up = x0 + k * 4, (0, 1, 0, 2)[k] + (age == 3)
            lay(c, lambda n: n.map(x, y0 - 4 + up, ['a..b', 'ab.b', '.abc', '.bc.', '.bc.', '.ww.'], {**key(leaf='..dcba'), 'w': C(P, 4)}), line=('leaf', 0))
    if age == 3:
        for k in range(3):
            lay(c, lambda n: n.map(x0 + 1 + k * 5, y0 + 6 + k % 2, ['.ab.', 'abbc', 'bccd', '.dd.'], leaf), line=('leaf', 0))
    if age == 4:
        for k in range(3):
            x, y = x0 + 2.5 + k * 5, y0 + 9 - k % 2
            lay(c, lambda n: (ball(n, x, y, 2.7, 2.5, 'leaf', (5, 4, 3, 2)), n.line(x, y - 1, x - 1, y + 1, C('leaf', 5)), n.line(x + 1, y, x + 2, y - 1, C('leaf', 2))), line=('leaf', 0))
    level(c, x0, g - 2, x1, g, 3, 5 + age)
    for x, t, goes_on in ((x0, 4, west), (x1 - 1, 3, east)):
        if not goes_on:
            upright(c, x, g - 3, x + 1, g, t)
            c.rect(x if t > 3 else x + 1, y0 - 1, x if t > 3 else x + 1, g - 3, C(O, t))                    # the board that closes the bed
    ink(c)
    if west:
        c.c[:, :x0] = -1
    if east:
        c.c[:, x1 + 1:] = -1
    return done(c, 13.5)


BREECHES = '''
44444443
45454443
45444433
4544.443
445..443
445..443
445..433
454..433
44...43.
33...33.'''.split()


# ------------------------------------------------------------------ water, wood, stone

def moss(c, x, y, n):
    """Where the damp stays: a run of it, thinner below."""
    c.rect(x, y, x + n, y, C('moss', 4)); c.rect(x, y + 1, x + n - 1, y + 1, C('moss', 3))


def well():
    """The street's. Its shingles have gone the colour of rain; one has been changed."""
    w, h = 48, 58
    c, yy, xx = canvas(w, h)
    cx, top, g = 23, 36, 52
    curve = np.sqrt(np.clip(1 - ((xx - cx) / 17) ** 2, 0, 1)) * 4.4
    body = (np.abs(xx - cx) <= 16) & (yy >= top) & (yy <= g - 4.6 + curve)
    c.fill(body, S, 0)
    for y, row in ((41, ((-16, 6, 4), (-10, 9, 3), (-1, 9, 3), (8, 6, 2), (14, 4, 2))), (46, ((-17, 5, 3), (-13, 8, 4), (-5, 10, 3), (5, 7, 3), (12, 6, 1))), (51, ((-14, 8, 3), (-6, 8, 3), (2, 9, 3), (11, 6, 2)))):
        for dx, n, t in row:
            mid = dx + n / 2
            sag = 4.4 * np.sqrt(max(0, 1 - (mid / 17) ** 2)) - 4.4
            u, v = np.abs(xx - cx - mid + .5), np.abs(yy - y - sag)
            solid(c, body & (u < n / 2) & (v < 2.4) & ~((u > n / 2 - 1) & (v > 1.4)), S, t, 1)
    rim, mouth = ellipse(h, w, cx, top, 16.7, 6.4), ellipse(h, w, cx, top + .4, 12, 3.8)
    c.shade(body & move(rim, 0, 2) & ~rim, -1)
    c.fill(rim, S, 4); c.fill(rim & (xx + yy * 2 < cx + top * 2 - 8), S, 5); c.fill(rim & ((xx - cx) * .7 + (yy - top) * 1.6 > 8), S, 3)
    for px, py in ((9, 39), (15, 41), (24, 42), (33, 40), (38, 37)):
        c.dot(px, py, C(S, 2)); c.dot(px + (px > cx) * 2 - 1, py - 1, C(S, 2))
    c.fill(mouth, 'ink', 0); c.fill(mouth & (yy > top + .5), 'water', 0); c.rect(cx - 7, top + 3, cx - 3, top + 3, C('water', 2))
    upright(c, 7, 14, 10, top + 2, 4, 1); upright(c, 36, 14, 39, top + 2, 3, 2)
    level(c, 11, 20, 35, 22, 3, 4)
    for x in range(18, 28):                                   # the rope, wound; and what is let down
        c.rect(x, 19, x, 23, C('hide', (4, 2, 3)[x % 3]))
    c.rect(23, 24, 23, 26, C('hide', 4))
    drum(c, 23, 29, 37, 4.6, .6, (31, 35), O, 0, (-.4, .15, .6))
    c.fill(ellipse(h, w, 23, 29, 4.8, 1.5), O, 1); c.rect(20, 29, 24, 29, C('water', 2)); c.line(18, 28, 22, 25, C(IRON, 4)); c.line(28, 28, 24, 25, C(IRON, 3))
    m = poly(h, w, [(13, 4), (33, 4), (43, 18), (3, 18)])
    odd = {(0, 3): (O, 4), (1, 4): ('slate', 3), (1, 1): ('slate', 1), (0, 1): ('slate', 3)}
    tiles(c, m | ((yy > 16) & (yy < 20) & (xx > 2) & (xx < 44)), 2, 19, 7, 'slate', 5, odd, lambda x, y: 3 if x < 18 else 2)
    solid(c, (yy > 1) & (yy < 6) & (xx > 11) & (xx < 35) & ~((yy == 2) & ((xx == 12) | (xx == 34))), 'slate', 2, 1)
    moss(c, 28, 4, 5); moss(c, 34, 13, 4); moss(c, 9, 48, 5); moss(c, 33, 38, 3)
    ink(c)
    tuft(c, 8, g - 2, 3); tuft(c, 35, g - 2, 2)
    return done(c, cx)


def well_small():
    """Older than the village, and never dry."""
    w, h = 30, 40
    c, yy, xx = canvas(w, h)
    cx, top, g = 14, 22, 33
    body = (np.abs(xx - cx) <= 8) & (yy >= top) & (yy <= g - 3.3 + np.sqrt(np.clip(1 - ((xx - cx) / 8.6) ** 2, 0, 1)) * 3.2)
    c.fill(body, S, 1)
    for y, row in ((26, ((-8, 0, 4), (1, 5, 3), (6, 8, 1))), (30, ((-8, -5, 3), (-4, 3, 3), (4, 8, 2)))):
        for x0, x1, t in row:                                 # its stones, a dark joint between them
            sag = np.round(3 * np.sqrt(np.clip(1 - ((xx - cx) / 9) ** 2, 0, 1)) - 3)
            solid(c, body & (xx - cx >= x0) & (xx - cx <= x1) & (yy - sag >= y) & (yy - sag <= y + 2 + (y > 26)), S, t, 1)
    rim, mouth = ellipse(h, w, cx, top, 8.8, 3.9), ellipse(h, w, cx, top + .3, 5.9, 2.2)
    c.fill(rim, S, np.where(xx + yy * 2 < cx + top * 2 - 5, 5, np.where((xx - cx) + (yy - top) * 2 > 6, 3, 4)))
    c.fill(mouth, 'ink', 0); c.fill(mouth & (yy > top + 1), 'water', 1)
    post(c, cx - 8, 9, top + 1, (4, 2), O); post(c, cx + 7, 9, top + 1, (3, 1), O)
    level(c, cx - 9, 7, cx + 9, 9, 3, 6)
    for x in range(cx - 3, cx + 3):
        c.rect(x, 6, x, 10, C('hide', (4, 2, 3)[x % 3]))
    lay(c, lambda n: n.map(cx - 3, 11, ['..sss..', '.s...s.', '4333321', 'ccccccc', '4433221', '.ccccc.'], {**key(oak='012345'), 's': C(IRON, 4), 'c': C(IRON, 2)}))
    moss(c, cx - 7, 29, 2); moss(c, cx + 3, 31, 2); moss(c, cx + 4, 20, 2)
    ink(c)
    tuft(c, cx - 8, g - 2, 2)
    return done(c, cx)


def log(c, x, y, r=3.2, t=4, split=False):
    """A sawn end: bark, wood, a crack to the heart; or a quarter, its split side to us."""
    if split:
        m = poly(c.h, c.w, [(x - r + .6, y + r - .6), (x, y - r + .6), (x + r - .6, y + r - .6)])
        c.fill(m, O, t); c.fill(m & ~move(m, 1, 0), O, t + 1); c.fill(m & ~move(m, 0, -1), O, t - 2)
        return
    ball(c, x, y, r, r, O, (2, 2, 1, 1))
    m = ellipse(c.h, c.w, x, y, r - .9, r - .9)
    c.fill(m, O, t); c.fill(m & ~move(m, 1, 1), O, t + 1); c.fill(m & ~move(m, -1, -1), O, t - 1)
    c.dot(x, y, C(O, t - 2)); c.dot(x + 1, y, C(O, t - 2))


def woodpile(snowed=False):
    """Split, stacked, two stakes to hold it. One has begun to give."""
    c, yy, xx = canvas(44, 32)
    g = 26
    c.fill(box(c, 7, g - 13, 33, g), O, 0)
    for y, row in ((g - 2.6, ((8.6, 4, 0), (14.8, 3, 0), (21, 4, 1), (26.4, 4, 0), (32.4, 3, 0))), (g - 7.8, ((6.4, 3, 0), (11.8, 4, 0), (17.8, 3, 0), (23.8, 4, 0), (29.6, 3, 1), (34, 4, 0))),
                   (g - 13, ((9, 4, 0), (14.8, 4, 1), (20.6, 3, 0), (26.8, 4, 0), (32.4, 3, 0))), (g - 18, ((18, 4, 0), (24, 3, 1)))):
        for x, t, split in row:
            log(c, x, y, 3.2, t, split)
    for (x0, x1), t in (((3, 3), 4), ((37, 39), 3)):
        for i, d in enumerate((0, 2)):
            c.line(x0 + i, g, x1 + i, g - 19, C(O, t - d))
    if snowed:
        snow(c)
    ink(c)
    if not snowed:
        tuft(c, 5, g, 2); tuft(c, 31, g, 3)
    return done(c, 21)


def chopping_block():
    c, yy, xx = canvas(28, 32)
    g = 27
    drum(c, 12, 20, g, 6.4, -.6, (), O, -1, (-.7, -.2, .3, .7))
    top = ellipse(32, 28, 12, 19.4, 6.8, 2.8)
    solid(c, top, O, 4, 1); c.fill(ellipse(32, 28, 12, 19.4, 4, 1.4) & ~ellipse(32, 28, 12, 19.4, 2.6, .8), O, 3); c.line(8, 20, 11, 19, C(O, 1))
    rod(c, [(12, 13), (21, 7)], .9, O, 4)
    lay(c, lambda n: n.map(7, 11, ['.fedd..', '.fdcc..', '.fddcc.', '.fedcc.', 'ffeddcb', 'ffeddcb', 'ffddccb', '.fdccb.'], WORN))
    ink(c)
    c.map(18, 24, ['45..', '.342', '44..'], WORN); c.map(1, 26, ['.5.', '354'], WORN)      # chips
    return done(c, 12)


def ladder():
    """Two rungs have been lashed; one gives."""
    c, yy, xx = canvas(22, 44)
    g = 38
    for i, y in enumerate(range(9, g - 1, 5)):
        for x in range(6, 14):
            sag = int(i == 4 and 7 < x < 12)
            c.dot(x, y + sag, C(O, 5 if i == 2 else 4)); c.dot(x, y + 1 + sag, C(O, 3 if i == 2 else 2))
    for y in range(5, g + 1):
        for x, t in ((4, (4, 2)), (13, (3, 1))):
            c.dot(x, y, C(O, t[0])); c.dot(x + 1, y, C(O, t[1]))
    for x, y in ((4, 14), (13, 14), (13, 29), (4, 29)):
        c.rect(x, y, x + 1, y + 1, C('umber', 2)); c.rect(x, y, x + 1, y, C('umber', 3))
    c.rect(4, 5, 5, 5, C(O, 5)); c.rect(13, 6, 14, 6, C(O, 4)); c.c[5, 13:15] = -1               # one upright was sawn short
    ink(c)
    return done(c, 9)


def bench(wide=False):
    """Room for one, or for two who get on; somebody means to come back for the book."""
    c, yy, xx = canvas(44, 28)
    x1, g = (33 if wide else 18), 22
    for x in (6, x1 - 3):
        post(c, x, 6, g - 6, (4, 2, 1), O); post(c, x, g - 4, g, (4, 2, 1), O)
    level(c, 5, 7, x1, 8, 3, 1, (7, x1 - 2)); level(c, 4, 11, x1 - 1, 12, 4, 2, (7, x1 - 2))
    level(c, 4, 16, x1, 19, 4, 3)
    c.rect(4, 17, x1, 17, C(O, 4)); c.rect(4, 19, x1, 19, C(O, 2)); c.rect((4 + x1) // 2 - 3, 18, (4 + x1) // 2 + 2, 18, C(O, 2))   # split
    if wide:
        lay(c, lambda n: n.map(23, 13, ['.bbbbb', 'bBBBbn', 'wwwwwn', 'nnnnnn'], {'b': C('boot', 2), 'B': C('boot', 3), 'n': C('boot', 1), 'w': C(P, 4)}))
    ink(c)
    tuft(c, 9, g, 2); tuft(c, x1 - 5, g, 2)
    return done(c, (4 + x1) // 2 + .5)


def table():
    """Out of doors as soon as the weather lets it: a jug, a loaf, a cheese, and two cups."""
    c, yy, xx = canvas(44, 36)
    g = 30
    post(c, 7, 22, g, (4, 2, 1), O); post(c, 32, 22, g, (3, 2, 1), O)
    top = poly(36, 44, [(7, 14), (34, 14), (37, 20), (4, 20)])
    c.fill(top, LINEN, 5); c.fill(top & (xx > 29), LINEN, 4)
    for x in range(4, 38):                                    # it hangs in folds, and lower at one end
        t = 4 + (np.sin(x / 1.9) > .5) - (np.sin(x / 1.9) < -.6) - (x > 28)
        long = 25 + (x > 26) - (x > 34)
        c.rect(x, 21, x, long, C(LINEN, t)); c.dot(x, long - 1, C('slate', 3 if x < 28 else 2))
    c.rect(4, 21, 37, 21, C(LINEN, 3))
    jug = ['.uuu.', '.uUu.', '.oUu.', 'oUUuv', 'oUUuv', 'oUUuv', 'oUUuv', '.uuv.']
    lay(c, lambda n: n.map(9, 7, jug, {'o': C('umber', 4), 'U': C('umber', 3), 'u': C('umber', 2), 'v': C('umber', 1)}))
    c.rect(14, 9, 15, 9, C('umber', 3)); c.rect(16, 10, 16, 12, C('umber', 2)); c.dot(15, 13, C('umber', 2))
    lay(c, ball, 21, 15.4, 4.4, 2.9, 'hide', (5, 4, 3, 2)); c.map(19, 14, ['1.1.', '.1.1'], key(hide='012345'))
    lay(c, lambda n: n.map(27, 13, ['...yy.', '.yyyy.', 'yyyyyo', 'YYYYYo', 'YYYYoo'], {'y': C('thatch', 5), 'Y': C('thatch', 4), 'o': C('thatch', 2)}))
    for x, y in ((33, 14), (16, 16)):
        lay(c, lambda n: n.map(x, y, ['edd', 'ecc', 'ecb'], WORN))
    ink(c)
    return done(c, 20.5)


def flagpole(frame):
    """The village's flag: a letter, because that is what came first after the fire."""
    c, yy, xx = canvas(40, 66)
    x, g = 8, 59
    for i, t in enumerate((4, 3, 1)):
        c.rect(x + i, 7, x + i, g - 1, C(O, t))
    grain(c, box(c, x + 1, 24, x + 1, g - 3), 3, 5, True)
    ball(c, x + 1, 5, 2.2, 2.2, 'gilt', (4, 3, 2, 1))
    for i in range(20):
        a = i / 20 * 2 * np.pi * 1.1 - frame * np.pi / 2
        dy = round(1.5 * np.sin(a) * min(1, i / 6))
        t = 2 + (np.cos(a) > .35) - (np.cos(a) < -.5)
        for j in range(13):
            if i < 17 or abs(j - 6) >= (i - 16) * 1.2:       # a swallow's tail
                c.dot(x + 4 + i, 9 + j + dy, C('slate', t - (j == 12)))
        if 4 <= i <= 14:                                      # its folds, and a plain seal
            for j in range(3, 10):
                u = abs(i - 9)
                fold = j == 3 + max(0, 5 - u) or j == 3 + max(5, u + 1)
                c.dot(x + 4 + i, 9 + j + dy, C(LINEN, 3 if fold else 4 + (t > 2)))
        if 8 <= i <= 10:
            c.rect(x + 4 + i, 9 + 6 + dy, x + 4 + i, 9 + 7 + dy, C('wine', 3 - (i == 10)))
    c.rect(x, 9, x + 2, 9, C(LINEN, 4)); c.rect(x, 20, x + 2, 20, C(LINEN, 4)); c.rect(x + 2, 24, x + 2, 46, C(LINEN, 3)); c.rect(x, 46, x + 2, 47, C(LINEN, 4))
    footing(c, x + 1, g)
    ink(c)
    return c


def beehive():
    """A straw skep, a stone on its head against the wind."""
    c, yy, xx = canvas(30, 34)
    g, cx = 28, 14
    for x in (8, 18):
        post(c, x, 23, g, (4, 2, 1), O)
    level(c, 6, 21, 22, 23, 3, 4)
    for y in range(7, 22):
        half = 7.2 * np.sqrt(max(0, 1 - ((17 - y) / 11.5) ** 2)) if y < 17 else 7.2
        for x in range(int(round(cx - half)), int(round(cx + half)) + 1):
            f = (x - cx) / max(half, 1)
            t = 4 if f < -.35 else 3 if f < .45 else 2
            c.dot(x, y, C('thatch', t - (y % 3 == 0) + (y % 3 == 1 and f < .2 and x % 3 != 1)))
    c.map(12, 18, ['.kkk.', 'kkkkk', 'kkkkk'], {'k': C('ink', 0)}); c.rect(12, 21, 16, 21, C('thatch', 2))
    lay(c, lambda n: n.map(cx - 4, 4, ['.55444.', '4433332', '.22211.'], key(stone='012345')))
    ink(c)
    for x, y in ((21, 9), (4, 13), (19, 18)):
        c.map(x, y, ['w.', 'yk'], {'w': C('snow', 5), 'y': C('gilt', 3), 'k': INK})
    return done(c, cx)


# ------------------------------------------------------------------ tools, where the work stopped

def bucket(own=False):
    """`own`, the forge's: an anvil painted on it, so that nobody asks (Desk)."""
    c, yy, xx = canvas(20, 24)
    cx, g = 9, 18
    rod(c, arc(cx, 10, 4.6, 180, 0, squash=.9), .7, IRON, 3)
    for y in range(10, g + 1):
        half = 5 - (y - 10) * .2
        for x in range(int(round(cx - half)), int(round(cx + half)) + 1):
            f = (x - cx) / half
            c.dot(x, y, C(IRON, 3 if f < 0 else 2) if y in (12, 16) else C(O, (4 if f < -.4 else 3 if f < .3 else 2 if f < .75 else 1) - (x % 3 == 0)))
    solid(c, ellipse(24, 20, cx, 10, 5.2, 1.7), O, 4, 1); c.fill(ellipse(24, 20, cx, 10, 4, .9), 'water', 1); c.rect(cx - 3, 10, cx - 1, 10, C('water', 3))
    c.rect(cx - 3, 17, cx - 2, 17, C('umber', 1))
    if own:
        c.map(cx - 3, 13, ['55555.', '.5554.', '..44..', '.4444.'], key(plaster='012345'))
    ink(c)
    return done(c, cx)


def broom():
    """Birch twigs on a hazel stick, leaning on whatever wall is there."""
    c, yy, xx = canvas(22, 32)
    rod(c, [(13, 4), (8, 18)], .9, O, 4)
    c.map(2, 17, ['...uuuu..', '..4332211', '.43332221', '.42333222', '4333.2321', '32.33.22.', '3.32.2..1'], {**key(hide='012345'), 'u': C('umber', 2)})
    ink(c)
    return done(c, 7)


def anvil():
    """On its stump, the hammer still lying there."""
    c, yy, xx = canvas(28, 30)
    g = 24
    drum(c, 13, 16, g, 5.6, -.3, (), O, 0, (-.5, .1, .6))
    solid(c, ellipse(30, 28, 13, 16, 6, 1.8), O, 4, 1)
    c.map(4, 7, ['....ffffeeeeed', '.eddeddddddcc.', 'eedddddccccccb', '.dccccccbbbbba', '...dcccbbba..', '.....dcba.....', '....ddcbba....', '...ddccbbba...', '...ccbbbaaa...'], WORN)
    lay(c, lambda n: n.map(10, 4, ['......cb.', '334445edc', '......dcb'], WORN))
    c.map(18, 19, ['.dc.', 'd..c', 'c..b', 'c..b'], WORN)
    ink(c)
    return done(c, 13)


def grindstone():
    c, yy, xx = canvas(30, 30)
    g = 24
    c.line(8, 14, 6, g, C(O, 4)); c.line(9, 14, 7, g, C(O, 2)); c.line(19, 14, 21, g, C(O, 3)); c.line(20, 14, 22, g, C(O, 1))
    disc, face = ellipse(30, 30, 14, 12, 7.3, 7.3), ellipse(30, 30, 14, 12, 5.2, 5.2)
    side = (xx - 14) + (yy - 12)
    c.fill(disc, S, np.where(side < -4, 4, np.where(side < 5, 3, 1))); c.fill(face, S, 3); c.fill(face & ~move(face, 1, 1), S, 2); c.fill(face & ~move(face, -1, -1), S, 4)
    c.line(11, 9, 13, 7, C(S, 4)); c.line(16, 16, 18, 14, C(S, 2))                                      # worn by the edges it has seen
    level(c, 6, 13, 22, 15, 3, 3); c.rect(13, 13, 15, 14, C(IRON, 4)); c.dot(14, 14, C(IRON, 1))
    c.rect(23, 13, 25, 13, C(IRON, 3)); c.rect(25, 13, 25, 17, C(IRON, 2)); c.rect(24, 17, 27, 18, C(O, 4))
    ink(c)
    return done(c, 14)


def cauldron():
    """Broth for a whole street, on three stones."""
    c, yy, xx = canvas(30, 32)
    g, cx = 26, 14
    for x, t in ((8, 3), (15, 4), (21, 3)):
        lay(c, ball, x, g - 1, 2.6, 1.9, S, (t + 1, t, t - 1, t - 2), yy <= g)
    lay(c, ball, cx, 17, 7.6, 6.4, IRON, (3, 2, 2, 1), yy > 11)
    solid(c, ellipse(32, 30, cx, 12, 7.8, 2.6), IRON, 3, 1)
    c.fill(ellipse(32, 30, cx, 12, 6.4, 1.6), 'cocoa', 2); c.rect(10, 11, 13, 11, C('cocoa', 4)); c.rect(15, 13, 17, 13, C('cocoa', 3))
    rod(c, [(17, 11), (21, 3)], .8, O, 4)
    for x in (5, 22):                                         # its ears, and the rust under them
        c.map(x, 14, ['ee', 'c.', 'cc'], WORN); c.rect(x, 17, x + 1, 17, C('umber', 1))
    c.map(9, 15, ['e', 'e', 'd'], WORN)
    ink(c)
    return done(c, cx)


def milk_churn():
    """Tin, dented where it fell off the cart."""
    c, yy, xx = canvas(20, 28)
    g, cx = 22, 9
    for y in range(6, g + 1):
        half = 3 if y < 8 else 2.4 if y < 11 else min(4.6, 2.4 + (y - 10) * .8)
        for x in range(int(round(cx - half)), int(round(cx + half)) + 1):
            f = (x - cx) / half
            c.dot(x, y, C(S, (4 if f < -.45 else 3 if f < .45 else 2) - (y in (8, 14, g)) - (y == g - 1 and f > .4)))
    c.rect(cx - 3, 12, cx - 3, 19, C(S, 5)); c.map(10, 17, ['12', '4.'], key(stone='012345'))
    c.map(4, 10, ['.s', 's.', 's.', '.s'], {'s': C(IRON, 3)}); c.map(13, 10, ['s.', '.s', '.s', 's.'], {'s': C(IRON, 2)})
    c.rect(8, 4, 10, 5, C(S, 3)); c.rect(8, 4, 9, 4, C(S, 5))
    ink(c)
    return done(c, cx)


def handcart():
    """Two sacks for the mill, and the spade that will be asked for tomorrow."""
    c, yy, xx = canvas(48, 40)
    g = 34
    lay(c, rod, [(31, 24), (36, 9)], .8, O, 4); lay(c, lambda n: n.map(34, 7, ['45443', '.222.'], WORN))
    for x, rx, ry, lean, patch, mark in ((13, 5.4, 5.6, 1, False, True), (25, 5.4, 4.8, -1, True, False)):
        lay(c, bag, x, 22, rx, ry, lean, patch, mark)
    level(c, 7, 22, 33, 24, 4, 3); level(c, 7, 25, 33, 26, 3, 5)
    for x in (7, 31):
        upright(c, x, 19, x + 2, 27, 4 - x // 20); nail(c, x + 1, 22)
    for i, t in enumerate((4, 2)):
        c.line(33, 24 + i, 42, 21 + i, C(O, t))
    c.rect(41, 20, 43, 20, C(O, 5)); c.rect(35, 26, 36, g, C(O, 2)); c.rect(35, 26, 35, g, C(O, 4))
    wheel(c, 18, 28, 6.2, 4)
    ink(c)
    return done(c, 21)


def wheelbarrow():
    """Leaf mould for the beds, the fork stuck in it."""
    c, yy, xx = canvas(40, 34)
    g = 28
    lay(c, rod, [(21, 14), (25, 3)], .8, O, 4); lay(c, lambda n: n.map(23, 1, ['45443', '.222.'], WORN))
    for i, t in enumerate((4, 2)):
        c.line(10, 22 + i, 33, 17 + i, C(O, t))
    c.rect(24, 21, 25, g, C(O, 2)); c.rect(24, 21, 24, g, C(O, 4))
    ball(c, 18, 14, 8, 4, 'soil', (4, 3, 2, 1))
    for x, y, r, t in ((12, 12, 'umber', 3), (15, 10, 'cocoa', 3), (24, 13, 'gilt', 2), (18, 12, 'soil', 1)):
        c.map(x, y, ['.o', 'oo'], {'o': C(r, t)})
    m = poly(34, 40, [(8, 16), (28, 14), (25, 22), (12, 22)])
    solid(c, m, O, 3, 1); c.fill(m & ~move(m, 0, 1), O, 5); grain(c, m & (yy > 17), 4, 3); c.line(9, 19, 26, 18, C(O, 1))
    wheel(c, 9, 24, 3.6)
    ink(c)
    return done(c, 18)


# ------------------------------------------------------------------ for the animals

def thatch(c, m, seed):
    """Straw: tones meet along it, a rod holds the ridge, its foot is cut thick."""
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    ys, xs = np.nonzero(m)
    top, foot, mid = ys.min(), ys.max(), (xs.min() + xs.max()) / 2
    fall = noise(c.h, c.w, 1.4, seed, 7)
    t = 3 - (xx > mid + (foot - top) * .7) + np.where(fall > .7, 1, np.where(fall < .28, -1, 0))
    c.fill(m, 'thatch', tidy(np.where(m, t, 0), m))
    c.fill(m & (yy > foot - 3), 'thatch', np.where(xx % 3 == 0, 1, 2)); c.fill(m & (yy == foot - 3), 'thatch', 4); c.fill(m & (yy == foot), 'thatch', 1)
    c.fill(m & (yy < top + 3), 'thatch', 4); c.fill(m & (yy == top + 3), 'thatch', 1)
    c.fill(m & (yy == top + 1) & (xx % 4 < 2), O, 2)


DOG = '''
..uUu.........
.uuuUU..ooo...
.uxxUUoooooo..
kwwuUooooooooo
.wwwwoooooooOO
..wwwwoooooOO.
.wwww..wwwwO..'''.split()


def kennel():
    """A good dog, off duty."""
    c, yy, xx = canvas(32, 32)
    g, cx = 26, 14
    wall = (yy >= 13) & (yy <= g) & (np.abs(xx - cx) <= 8)
    c.fill(wall, O, np.where(xx < cx + 2, 3, 2))
    for y in (16, 20, 24):
        c.fill(wall & (yy == y), O, 1); c.fill(wall & (yy == y + 1), O, np.where(xx < cx, 4, 3))
    door = ((yy >= 16) & (yy <= g) & (np.abs(xx - cx) <= 5)) | ellipse(32, 32, cx, 16.5, 5.4, 3.8)
    c.fill(door, 'ink', 0); c.fill(door & (yy > g - 2), 'thatch', 2)
    c.fill((yy < 14) & (yy > 7) & (np.abs(xx - cx) < yy - 7) & ~door, O, 3)
    for i in range(3):                                        # two boards for a roof, one of them longer
        c.line(cx - 11, 15 + i, cx, 4 + i, C(O, (5, 3, 1)[i])); c.line(cx + 12, 16 + i, cx, 4 + i, C(O, (4, 2, 1)[i]))
    moss(c, cx + 5, 10, 2)
    lay(c, lambda n: n.map(cx - 7, g - 6, DOG, {'o': C(LINEN, 4), 'O': C(LINEN, 3), 'u': C('umber', 2), 'U': C('umber', 1), 'x': C('umber', 0), 'w': C(P, 5), 'k': INK}))
    ink(c)
    tuft(c, cx + 9, g, 2)
    return done(c, cx)


BROWN_HEN = '''
.rr......
.oo....b.
yko..bbb.
.ooobbBB.
.oobbbBB.
..obbbB..
...bbb...'''.split()
RUSSET = {'r': C('ember', 2), 'o': C('umber', 3), 'b': C('umber', 2), 'B': C('umber', 1), 'k': INK, 'y': C('gilt', 3)}


def hen_house():
    """On legs, because of the fox."""
    w, h = 46, 42
    c, yy, xx = canvas(w, h)
    g = 35
    for x in (9, 33):
        post(c, x, 26, g, (4, 2, 1), O)
    c.rect(7, 15, 36, 27, C(O, 3))
    for i, y in enumerate((18, 21, 24, 27)):
        c.rect(7, y, 36, y, C(O, 1)); c.rect(7, y - 2, 36, y - 2, C(O, 4)); grain(c, box(c, 8, y - 1, 35, y - 1), i, 3)
    c.rect(33, 15, 36, 27, C(O, 2)); c.rect(7, 15, 36, 16, C(O, 1)); c.rect(26, 22, 32, 23, C(O, 4)); nail(c, 27, 22); nail(c, 31, 22)      # a board let in
    c.rect(11, 18, 17, 27, C('ink', 0)); c.rect(12, 17, 16, 17, C('ink', 0)); c.rect(11, 26, 17, 27, C('thatch', 2)); c.rect(12, 26, 15, 26, C('thatch', 3))
    ramp = poly(h, w, [(11, 28), (17, 28), (15, g), (7, g)])
    c.fill(ramp, O, 4); c.fill(ramp & (yy % 3 == 0), O, 2)
    lay(c, lambda n: n.map(10, 20, BROWN_HEN, RUSSET))
    thatch(c, poly(h, w, [(10, 4), (33, 4), (40, 16), (3, 16)]), 4)
    ink(c)
    tuft(c, 30, g, 2)
    return done(c, 21.5)


DOVE = {'w': C(P, 5), 'v': C(P, 3), 'V': C('slate', 3), 'k': INK, 'o': C('umber', 3)}


def dovecote():
    """For the post's oldest hands. Its limewash wants doing."""
    w, h = 32, 58
    c, yy, xx = canvas(w, h)
    cx, g = 15, 51
    upright(c, cx - 1, 30, cx + 1, g - 1, 3, 2)
    for i in range(4):
        c.line(cx - 5 + i, 31, cx - 1, 35 - i, C(O, 2)); c.line(cx + 5 - i, 31, cx + 1, 35 - i, C(O, 1))
    body = (yy >= 13) & (yy <= 29) & (np.abs(xx - cx) <= 7)
    c.fill(body, P, np.where(xx < cx - 3, 4, np.where(xx < cx + 4, 3, 2))); c.shade(body & (yy < 16), -1)
    for x, y, n in ((cx - 7, 27, 4), (cx + 3, 22, 3), (cx - 6, 14, 3)):    # boards showing through
        c.rect(x, y, x + n, y, C(O, 4)); c.rect(x + 1, y + 1, x + n, y + 1, C(O, 3))
    for x, y in ((cx - 6, 16), (cx + 2, 16), (cx - 2, 24)):    # its doors
        c.rect(x, y + 1, x + 4, y + 4, C(O, 4)); c.rect(x + 1, y, x + 3, y, C(O, 5))
        c.rect(x + 1, y + 1, x + 3, y + 4, C('ink', 0))
    for y in (21, 29):
        level(c, cx - 9, y, cx + 9, y + 1, 4, y)
    roof = poly(h, w, [(cx - 1, 3), (cx + 1, 3), (cx + 10, 14), (cx - 10, 14)])
    tiles(c, roof, cx - 11, 15, 5, 'slate', 3, {(0, 1): (O, 4)}, lambda x, y: 3 if x < cx else 2)
    ball(c, cx, 3, 1.6, 1.8, IRON, (4, 3, 2, 1)); moss(c, cx + 3, 12, 3)
    lay(c, lambda n: n.map(cx + 1, 24, ['.ww....', 'okww...', '.wwwww.', '.wwvvVV', '..wvv..'], DOVE))
    c.map(cx - 5, 18, ['ww.', 'kwo', 'www'], DOVE)
    footing(c, cx, g)
    ink(c)
    return done(c, cx)


def trough():
    """Hollowed out of one oak, and banded where it began to open."""
    c, yy, xx = canvas(42, 28)
    g = 22
    m = (yy >= 12) & (yy <= g) & (np.abs(xx - 19) <= 15 - (yy > g - 2)) & ~((yy == 12) & (np.abs(xx - 19) > 14))
    c.fill(m, O, np.where(yy < 15, 4, np.where(yy < g - 2, 3, 2))); c.fill(m & (xx > 31), O, 2)
    for x, y, n in ((6, 17, 9), (17, 16, 7), (12, 20, 11), (25, 19, 5)):
        c.rect(x, y, x + n, y, C(O, 1)); c.rect(x, y + 1, x + n - 2, y + 1, C(O, 4 if x < 20 else 3))
    c.fill(ellipse(28, 42, 19, 13, 14.6, 2.7), O, 5); c.fill(ellipse(28, 42, 19, 13, 14.6, 2.7) & (yy > 13), O, 4)
    c.fill(ellipse(28, 42, 19, 13, 12.8, 1.9), 'water', 1); c.rect(9, 13, 15, 13, C('water', 3)); c.rect(24, 14, 29, 14, C('water', 2)); c.rect(17, 12, 21, 12, C('water', 0))
    for x in (9, 27):
        c.rect(x, 15, x + 1, g, C(IRON, 3)); c.rect(x + 1, 15, x + 1, g, C(IRON, 1)); c.rect(x, 21, x + 1, 21, C('umber', 1))
    moss(c, 13, 21, 5); moss(c, 30, 16, 3)
    ink(c)
    tuft(c, 5, g, 2); tuft(c, 20, g, 3)
    return done(c, 19, mouths=[[13, 11], [26, 12]])


# ------------------------------------------------------------------ for the children

def swing():
    """The grass has given up under it."""
    c, yy, xx = canvas(46, 42)
    g = 36
    upright(c, 7, 6, 9, g, 4, 1); upright(c, 35, 6, 37, g, 3, 2)
    level(c, 4, 6, 40, 8, 4, 3)
    for x in (16, 28):
        c.rect(x, 9, x, 28, C('hide', 4)); c.rect(x - 1, 6, x + 1, 8, C('hide', 3)); c.rect(x - 1, 8, x + 1, 8, C('hide', 2))
        for y in (13, 18, 23):
            c.dot(x, y, C('hide', 2))
    level(c, 14, 28, 30, 30, 4, 5)
    ink(c)
    bare = ellipse(42, 46, 22, g - 1, 8, 2.2) & ~c.a
    c.fill(bare, 'earth', 4); c.fill(bare & ~move(bare, 0, 1), 'earth', 3)
    return done(c, 22)


def kite(frame):
    """Two old aprons and a good wind."""
    c, yy, xx = canvas(34, 48)
    cx, cy = 16, 12
    m = poly(48, 34, [(cx, 2), (cx + 7, cy - 1), (cx, 23), (cx - 7, cy - 1)])
    left, high = xx < cx, yy < cy - 1
    c.fill(m, 'wine', np.where(left, 3, 2)); c.fill(m & (left != high), LINEN, np.where(left, 5, 4))
    c.fill(m & (xx == cx), O, 2); c.fill(m & (yy == cy - 1), O, 2)
    pts = [(cx + round((1 + i * .22) * np.sin(i / 3.2 + frame * np.pi / 2)), 24 + i) for i in range(18)]
    for i, (x, y) in enumerate(pts):
        c.dot(x, y, C(LINEN, 4))
        if i in (5, 10, 15):
            r, t = ((LINEN, 5), ('wine', 3), (LINEN, 4))[i // 5 - 1]
            c.map(x - 1, y, ['oOo', 'o.o'], {'o': C(r, t), 'O': C(r, t - 1)})
    ink(c)
    return c


def toy_boat():
    """Whittled in one evening, a handkerchief for a sail."""
    c, yy, xx = canvas(24, 26)
    c.rect(9, 3, 9, 16, C(O, 4)); c.rect(10, 12, 10, 16, C(O, 2))
    c.map(10, 3, ['5.....', '55....', '554...', '4554..', '45544.', '455443', '455443', '.44433', '...333'], key(drift='012345'))
    c.map(3, 15, ['5.........55', '455555555554', '.3444444332.', '.2333333221.', '..23333221..', '...111111...'], WORN)
    c.line(7, 17, 11, 17, C(O, 2)); c.rect(3, 14, 3, 14, C('wine', 3)); c.map(6, 3, ['oo.', 'ooo'], {'o': C('wine', 3)})
    ink(c)
    return done(c, 9)


# ------------------------------------------------------------------ found on the ground

def pouch():
    """Leather, and not quite shut."""
    c, yy, xx = canvas(24, 22)
    g = 16
    lay(c, ball, 9, g - 4, 5.2, 4.6, 'cocoa', (4, 3, 2, 1))
    lay(c, lambda n: n.map(6, 4, ['4.4.3', '44433', '.sss.'], {'4': C('cocoa', 4), '3': C('cocoa', 2), 's': C('hide', 4)}))
    c.line(7, 9, 6, 13, C('cocoa', 2)); c.line(11, 9, 12, 13, C('cocoa', 1))
    for x, y in ((13, g - 6), (15, g - 3), (11, g - 3)):
        lay(c, lambda n: n.map(x, y, ['.yy.', 'yooO', 'yoOO', '.OO.'], {'y': C('gilt', 4), 'o': C('gilt', 3), 'O': C('gilt', 2)}))
    return done(c, 11)


def letter():
    """Sealed. It has come a long way to lie here."""
    c, yy, xx = canvas(22, 18)
    face = ['vwwwwwwwwwwwv', 'wvwwwwwwwwwvw', 'wwvvwwwwwvvww', 'wwwwvrrrvwwww', 'wwwwwrRxwwwwW', 'wwwwwrxxwwwWW', 'WWWWWWWWWWWWW', 'VVVVVVVVVVVVV']
    for j, row in enumerate(face):                            # it lies a little askew
        for i, ch in enumerate(row):
            c.dot(4 + i, 5 + j - (i + 1) // 5, {'w': C(P, 5), 'v': C(P, 2), 'W': C(P, 4), 'V': C(P, 3), 'r': C('ember', 2), 'R': C('ember', 3), 'x': C('ember', 1)}[ch])
    ink(c)
    return done(c, 10.5)


def pot(which):
    """Geraniums; lavender; or ivy, which asks for nothing, in the one that was glued."""
    c, yy, xx = canvas(24, 30)
    g, cx = 24, 11
    body = (yy >= g - 6) & (yy <= g) & (np.abs(xx - cx) <= 4 - (yy - g + 6) * .28)
    c.fill(body, 'umber', np.where(xx < cx - 1, 4, np.where(xx < cx + 2, 3, 2)))
    c.rect(cx - 4, g - 8, cx + 4, g - 7, C('umber', 4)); c.rect(cx - 4, g - 8, cx, g - 8, C('hide', 4)); c.rect(cx - 4, g - 6, cx + 4, g - 6, C('umber', 1)); c.rect(cx + 2, g - 8, cx + 4, g - 7, C('umber', 3))
    c.rect(cx - 3, g - 1, cx - 2, g, C(LINEN, 4))             # lime, where the water comes through
    if which == 1:
        greenery(c, cx - 5, cx + 5, g - 9, 6, 'leaf', 3)
        for x, y in ((6, 9), (12, 8), (9, 6)):
            c.line(x + 1, y + 3, cx, g - 10, C('leaf', 2)); lay(c, lambda n: n.map(x, y, ['.r.', 'rRr', '.x.'], {'r': C('ember', 3), 'R': C('ember', 4), 'x': C('ember', 1)}), line=('leaf', 1))
    elif which == 2:
        for k, (x, y) in enumerate(((7, 9), (10, 6), (14, 8), (8, 12), (13, 11))):
            c.line(x, y + 5, cx, g - 9, C('leaf', 3 + k % 2)); c.map(x, y, SPIKE[0], {k: C(*v) for k, v in SPIKE[1].items()})
    else:
        greenery(c, cx - 5, cx + 4, g - 9, 4, 'moss', 5)
        for x, y, n in ((cx - 4, g - 9, 8), (cx + 3, g - 9, 5), (cx, g - 9, 3)):
            for k in range(0, n, 2):
                c.map(x - (k // 2) % 2, y + k, ['ab', 'bc'], {'a': C('moss', 5), 'b': C('moss', 4), 'c': C('moss', 2)})
    c.map(cx + 1, g - 5, ['.k', 'k.', '.k', '.k'], {'k': C('umber', 1)}) if which == 3 else None
    ink(c)
    return done(c, cx)


# ------------------------------------------------------------------ stones

def grave(which):
    """Old, mossy and leaning; new and visited; or a soldier's, his helmet hung on the board."""
    c, yy, xx = canvas(28, 34)
    g, cx = 28, 13
    if which < 3:
        lean, top, wide = ((-1, 17, 6), (0, 19, 5.4))[which - 1]
        for y in range(top - 6, g):
            half = wide * np.sqrt(max(0, 1 - ((top - y) / 6.4) ** 2)) if y < top else wide
            o = lean * (g - y) // 8
            for x in range(int(round(cx - half)), int(round(cx + half)) + 1):
                f = (x - cx) / wide
                c.dot(x + o, y, C(S, 4 if f < -.5 else 3 if f < .5 else 2 if f < .85 else 1))
        c.fill(c.a & ~move(c.a, 1, 1), S, 5); c.fill(c.a & ~move(c.a, -1, -1), S, 1)
        for y, n in ((top + 1, 5), (top + 3, 7), (top + 5, 4)):
            o = lean * (g - y) // 8
            c.rect(cx - n // 2 + o, y, cx + n // 2 + o - (which == 1), y, C(S, 1))
        if which == 1:
            c.map(cx + 3, top - 5, ['..', '1.', '.1', '.1'], key(stone='012345')); moss(c, 6, top - 3, 4); moss(c, 6, top - 1, 1); moss(c, 13, 24, 4); moss(c, 8, 26, 3)
        else:                                                 # picked this morning
            lay(c, lambda n: n.map(5, 21, ['w.y.w', '.w.y.', '.gwg.', '..gg.', '..g..'], {'w': C(P, 5), 'y': C('gilt', 3), 'g': C('leaf', 3)}))
    else:
        upright(c, cx - 1, 11, cx + 1, g - 1, 3, 4); level(c, cx - 6, 17, cx + 5, 19, 3, 6)
        c.map(cx - 4, 18, ['x.xx.x.xx'], {'x': C(O, 1)})
        lay(c, lambda n: n.map(cx - 5, 6, ['...fed....', '..feddcc..', '..edddcc..', '..edddcb..', 'ffeeddcccb', '.ddccccbb.'], WORN))
        c.map(cx + 1, 10, ['uu'], {'u': C('umber', 1)})
    ball(c, cx, g, 8, 2.4, 'earth', (4, 3, 2, 1), yy <= g)
    ink(c)
    for x in (4, 18, 12):
        tuft(c, x, g, 2 + (x == 4))
    return done(c, cx)


def shrine():
    """A stone, two candles, bread."""
    c, yy, xx = canvas(28, 36)
    g, cx = 30, 13
    m = (yy >= 11) & (yy <= g) & (np.abs(xx - cx) <= 6) | ellipse(36, 28, cx, 12, 6.4, 5.4) & (yy < 13)
    c.fill(m, S, np.where(xx < cx - 3, 4, np.where(xx < cx + 4, 3, 2))); c.fill(m & ~move(m, 1, 1), S, 5); c.fill(m & ~move(m, -1, -1), S, 1)
    niche = (yy >= 13) & (yy <= 23) & (np.abs(xx - cx) <= 3) | ellipse(36, 28, cx, 13.5, 3.4, 3)
    c.fill(niche, 'ink', 1)
    c.glow = np.where(niche, C('flame', 0), c.glow); c.glow = np.where(niche & (np.hypot(xx - cx, yy - 15) < 3.2), C('flame', 1), c.glow)
    c.rect(cx - 2, 18, cx, 23, C(P, 4)); c.rect(cx - 2, 18, cx - 2, 21, C(P, 5)); c.rect(cx, 19, cx, 23, C(P, 2))
    c.rect(cx + 2, 21, cx + 3, 23, C(P, 3)); c.rect(cx + 2, 21, cx + 2, 23, C(P, 4))
    flame = {'f': (C('flame', 2), C('flame', 3)), 'F': (C('flame', 4), C('flame', 4)), 'G': (C('flame', 3), C('flame', 4))}
    c.map(cx - 2, 11, ['..f', '.F.', '.FF', 'FFf', 'FF.', '.G.'], flame)       # two flames leaning one way: one alone, upright, made a cross of light
    c.map(cx + 2, 18, ['.f', 'F.', 'G.'], flame)
    plank(c, cx - 8, 24, cx + 8, 26, 4, S)
    ball(c, cx + 5, 23, 2.6, 1.9, 'hide', (5, 4, 3, 2), yy < 24)
    lay(c, lambda n: n.map(4, 21, ['w.y', '.wg', '.g.'], {'w': C(P, 5), 'y': C('gilt', 3), 'g': C('leaf', 3)}))
    c.rect(cx - 6, 27, cx + 6, g, C(S, 2)); c.rect(cx - 6, 27, cx - 2, g, C(S, 3)); c.rect(cx - 6, 27, cx + 6, 27, C(S, 1))
    c.map(cx + 3, 9, ['1.', '.1', '.1'], key(stone='012345'))
    moss(c, 7, 9, 3); moss(c, 8, 28, 3); moss(c, 15, 29, 4)
    ink(c)
    tuft(c, 5, g, 2); tuft(c, 18, g, 2)
    return done(c, cx, flame=[cx, 15])


def statue():
    """To the first courier. The weather has had the hand that held the letter."""
    w, h = 40, 60
    c, yy, xx = canvas(w, h)
    g, cx = 53, 19
    line = (S, 1)
    st = key(stone='012345')
    lay(c, rod, [(cx - 4, 21), (cx - 8, 26), (cx - 11, 24)], 1.5, S, 4, line=line)          # the arm held out, and where it breaks off
    c.map(cx - 13, 22, ['.5', '55', '.4'], st)
    cloak = poly(h, w, [(cx - 3, 18), (cx + 3, 18), (cx + 6, 22), (cx + 7, 32), (cx + 9, 41), (cx - 7, 41), (cx - 5, 31), (cx - 5, 22)])
    def cloth(n):
        n.fill(cloak, S, np.where(xx < cx - 2, 4, np.where(xx < cx + 4, 3, 2))); n.fill(cloak & ~move(cloak, 1, 1), S, 5); n.fill(cloak & ~move(cloak, -1, -1), S, 1)
        for x0, y0, x1, t in ((cx - 3, 24, cx - 5, 2), (cx + 4, 23, cx + 6, 1), (cx + 2, 33, cx + 3, 1), (cx - 2, 33, cx - 3, 2)):
            n.line(x0, y0, x1, 40, C(S, t)); n.line(x0 - 1, y0 + 1, x1 - 1, 40, C(S, t + 2))
        n.fill(poly(h, w, [(cx - 1, 20), (cx + 1, 20), (cx + 2, 32), (cx - 2, 32)]), S, 2); n.rect(cx - 3, 27, cx + 3, 28, C(S, 1)); n.rect(cx - 1, 27, cx, 28, C(S, 4))    # what he wears under it, his belt
        n.rect(cx - 4, 39, cx - 1, 41, C(S, 3)); n.rect(cx + 1, 39, cx + 5, 41, C(S, 2)); n.rect(cx - 4, 39, cx - 1, 39, C(S, 5)); n.rect(cx + 1, 39, cx + 4, 39, C(S, 4)); n.rect(cx, 37, cx, 41, C(S, 0))
    lay(c, cloth, line=line)
    c.line(cx - 4, 20, cx + 5, 30, C(S, 1)); c.line(cx - 3, 20, cx + 6, 30, C(S, 5))          # the strap, the satchel
    lay(c, lambda n: n.map(cx + 3, 29, ['5554443', '4433332', '4333322', '1155111', '3322221', '2222211'], st), line=line)
    lay(c, rod, [(cx + 5, 21), (cx + 8, 26), (cx + 7, 30)], 1.4, S, 3, line=line)             # a hand on it
    lay(c, lambda n: n.map(cx - 5, 17, ['.55444332.', '5544333221', '.34433221.'], st), line=line)       # his hood, thrown back
    lay(c, lambda n: n.map(cx - 4, 8, ['..44432..', '.4433321.', '443333211', '455433211', '.55443221', '.15144221', '.55443221', '.5544321.', '..5432...'], st), line=line)
    for y, t in ((42, 5), (43, 4), (44, 2)):
        c.rect(cx - 8, y, cx + 9, y, C(S, t))
    c.rect(cx - 7, 45, cx + 8, g - 3, C(S, 3)); c.rect(cx - 7, 45, cx - 5, g - 3, C(S, 4)); c.rect(cx + 5, 45, cx + 8, g - 3, C(S, 2)); c.rect(cx - 7, 45, cx + 8, 45, C(S, 1))
    c.rect(cx - 9, g - 2, cx + 10, g, C(S, 3)); c.rect(cx - 9, g - 2, cx + 10, g - 2, C(S, 5)); c.rect(cx - 9, g, cx + 10, g, C(S, 1))
    c.map(cx - 3, 47, ['x.xx.x.x', '........', '.xx.xxx.'], {'x': C(S, 1)}); c.map(cx + 6, 44, ['1.', '.1', '1.', '.1'], st)
    for x, y, k in ((cx - 9, g - 1, 4), (cx + 4, 43, 4), (cx - 5, 18, 2), (cx - 6, 36, 1), (cx + 2, g - 4, 3), (cx + 5, 28, 2)):
        moss(c, x, y, k)
    ink(c)
    tuft(c, cx - 10, g, 3); tuft(c, cx + 7, g, 2)
    return done(c, cx)


# ------------------------------------------------------------------ all of them

# ------------------------------------------------------------------ what the village's folk asked for

BELL = '''
...kk....
..bGgv...
..bGgv...
.bGGgV...
.bGggV...
.bGggVv..
bGGggVVv.
bGGgggVVv
kkkkkkkkk
...bg....'''.split()


def tag_bell():
    """Nell's: a cow bell's big sister, green where the rain sits. `hangs`: the bell alone, `hook`: what it swings on (WatchBells)."""
    c, yy, xx = canvas(34, 50)
    x, g = 8, 40
    upright(c, x, 10, x + 3, g, 3, 4)
    c.rect(x + 1, 9, x + 3, 9, C(O, 5)); c.map(x + 1, 27, ['0', '0', '1', '0', '0'], WORN)
    lay(c, rod, [(x + 3, 18), (x + 5, 14)], .8, O, 2)         # its brace, clear of the bell
    level(c, x - 1, 11, x + 14, 13, 4, 6); nail(c, x + 1, 12)
    c.rect(x + 10, 14, x + 12, 14, C(IRON, 3)); c.dot(x + 11, 15, C(IRON, 2))
    footing(c, x + 1.5, g, 6)
    bell = Cel(34, 50)
    bell.map(x + 7, 16, BELL, {'k': C('gilt', 0), 'b': C('gilt', 2), 'G': C('gilt', 2), 'g': C('gilt', 1), 'v': C('weed', 1), 'V': C('gilt', 0)})
    bell.map(x + 8, 17, ['.h', 'h.', 'h.'], {'h': C('gilt', 3)})
    bell.map(x + 7, 22, ['vv', '.v'], {'v': C('weed', 2)})
    bell.line(x + 11, 26, x + 11, 30, C(LINEN, 4)); bell.map(x + 10, 30, ['ss', 'sS'], {'s': C(LINEN, 4), 'S': C(LINEN, 2)})
    ink(bell)
    c.put(bell, 0, 0)
    ink(c)
    return done(c, x + 5, hangs=[x + 6, 15, 11, 18], hook=[x + 11, 15])


def hopscotch():
    """Chalked along the lane and played on since; the pebble is on its last square but one."""
    c, yy, xx = canvas(52, 24)
    chalk = C('plaster', 4)
    for x, y in ((3, 7), (12, 3), (12, 11), (21, 7), (30, 3), (30, 11), (39, 7)):
        for a in (0, 8):
            c.rect(x, y + a, x + 9, y + a, chalk)
        for a in (0, 9):
            c.rect(x + a, y, x + a, y + 8, chalk)
    for x, y in ((6, 7), (3, 12), (16, 3), (17, 19), (24, 15), (30, 9), (35, 3), (39, 17), (45, 7), (48, 11), (26, 7), (12, 6)):   # rubbed out by a heel
        c.c[y, x] = -1; c.a[y, x] = False
    lay(c, lambda n: n.map(16, 14, ['ab', 'bc'], {'a': C(S, 5), 'b': C(S, 3), 'c': C(S, 2)}))
    return done(c, 25.5)


LESSON = '''
................
..www...........
..www....www....
...w....wWWWw...
.wwwww.wWWWWWw..
...w..wwWWWWWWw.
...w....wWWWWWw.
..w.w....wwwww..
.w...w..........'''.split()


def school_slate():
    """The school's slate out in the lane: this morning's subject has a very big bag."""
    c, yy, xx = canvas(34, 40)
    g = 34
    post(c, 5, 6, g, (4, 2, 1), T); post(c, 25, 6, g, (3, 2, 1), T)
    level(c, 4, 25, 28, 27, 4, 5)
    lay(c, lambda n: (n.rect(6, 8, 26, 24, C(T, 3)), n.rect(6, 8, 26, 8, C(T, 5)), n.rect(8, 10, 24, 22, C('slate', 0)), n.rect(8, 10, 24, 10, C('ink', 0)),
                      n.map(8, 12, LESSON, {'w': C('plaster', 5), 'W': C('plaster', 3)})))
    c.rect(9, 24, 11, 24, C('plaster', 5)); c.rect(20, 24, 21, 24, C('petal', 2))   # two ends of chalk
    ink(c)
    return done(c, 16.5)


def dye_tubs():
    """Woad and madder, and a skein of each let drip; the grass by them will be two colours for years."""
    c, yy, xx = canvas(46, 40)
    g = 33
    for cx, dye, n in ((12, 'woad', 0), (31, 'madder', 1)):
        y0 = 22 + n
        for dx, y, long in ((-8, g + 1, 4), (3, g + 2, 5)):   # what was spilled
            c.rect(int(cx + dx), y, int(cx + dx) + long, y, C(dye, 1))
        cask(c, cx, y0, g - 1, 6.4, 1.6, (y0 + 2, y0 + 7 - n), {1: -1, 3: 1}, (-.6, -.1, .42, .8), sawn=.5)
        head(c, cx, y0, 8.1, 3, lambda q, well: (q.fill(well, dye, 1), q.fill(well & (yy < y0), dye, 0), q.rect(int(cx) - 4, y0 + 1, int(cx) - 1, y0 + 1, C(dye, 3)), q.rect(int(cx) + 1, y0, int(cx) + 3, y0, C(dye, 2))))
        for y, t in ((y0 + 4, 1), (y0 + 5, 1), (y0 + 6, 2)):   # it has run down the staves
            c.dot(int(cx) + 3, y, C(dye, t)); c.dot(int(cx) - 4, y - 1, C(dye, t))
    lay(c, rod, [(14, 21), (20, 7)], .9, O, 3); c.dot(13, 22, C('woad', 0)); c.rect(12, 22, 14, 22, C('woad', 0))    # the pole one stirs with
    lay(c, lambda q: (q.rect(23, 21, 27, 23, C('madder', 2)), q.rect(23, 21, 26, 21, C('madder', 3)), q.rect(23, 24, 26, 28, C('madder', 1)), q.rect(23, 24, 23, 29, C('madder', 2)), q.rect(26, 24, 26, 30, C('madder', 0)), q.rect(24, 29, 25, 29, C('madder', 1))))    # a skein over the rim
    c.line(24, 23, 24, 27, C('madder', 0))
    ink(c)
    tuft(c, 4, g + 1, 2); tuft(c, 37, g + 1, 2)
    return done(c, 21.5)


def sundial():
    """A baluster from some older house, and a plate of bronze let into it. Lazy at night."""
    c, yy, xx = canvas(30, 38)
    cx, g = 13, 30
    for y0, y1, half, t in ((g - 3, g, 6, 3), (g - 5, g - 4, 4, 3), (15, g - 6, 2, 3)):
        c.rect(cx - half, y0, cx + half, y1, C(S, t)); c.rect(cx - half, y0, cx + half, y0, C(S, t + 1)); c.rect(cx - half, y0, cx - half, y1, C(S, t + 1))
        c.rect(cx + half - 1, y0 + (y1 - y0 > 1), cx + half, y1, C(S, t - 1)); c.rect(cx + half, y0, cx + half, y1, C(S, t - 2))
    solid(c, ellipse(38, 30, cx, 21, 3.4, 3.2), S, 3)         # its swell
    c.rect(cx - 1, 19, cx - 1, 21, C(S, 5)); c.map(cx + 1, 15, ['k.', '.k', '.k'], {'k': C(S, 1)})
    rim, top = ellipse(38, 30, cx, 13.6, 7.6, 3), ellipse(38, 30, cx, 12, 7.6, 3)
    c.fill(rim | (np.abs(xx - cx) < 7.7) & (yy > 11) & (yy < 14), S, np.where(xx < cx - 2, 3, np.where(xx < cx + 4, 2, 1)))
    c.fill(top, S, np.where(xx + 2 * yy < cx + 21, 5, 4))
    plate = ellipse(38, 30, cx, 12, 5, 1.9)
    c.fill(plate, 'weed', 2); c.fill(plate & (xx < cx - 1), 'weed', 3); c.fill(plate & (yy > 12), 'weed', 1)
    c.line(cx, 12, cx + 4, 13, C('weed', 0))                  # the hour
    lay(c, lambda n: n.fill(poly(38, 30, [(cx - 3, 12), (cx + 1.4, 12), (cx + 1.4, 6)]), 'gilt', 1))
    c.line(cx - 2, 11, cx + 1, 7, C('gilt', 3))
    moss(c, cx - 6, g - 3, 3); moss(c, cx + 2, 16, 1)
    ink(c)
    tuft(c, 5, g, 2); tuft(c, 18, g, 2)
    return done(c, cx)


SPARROW = '''
.uuU...
uuwUU..
yuwwUUU
.wwWUuU
..wW.UU
..l....'''.split()


def bird_table():
    """A tray, two boards against the weather, and whoever got there first."""
    c, yy, xx = canvas(32, 46)
    cx, g = 14, 38
    upright(c, cx - 1, 24, cx + 1, g, 3, 3)
    lay(c, rod, [(cx - 1, 30), (cx - 5, 25)], .7, O, 2); lay(c, rod, [(cx + 2, 30), (cx + 5, 25)], .7, O, 1)
    upright(c, cx - 7, 12, cx - 6, 20, 3); upright(c, cx + 6, 12, cx + 7, 20, 2)
    level(c, cx - 8, 21, cx + 8, 23, 4, 2, (cx - 5, cx + 5))
    c.rect(cx - 5, 20, cx - 2, 20, C('thatch', 3)); c.rect(cx - 4, 20, cx - 3, 20, C('thatch', 5))      # crumbs
    c.map(cx - 1, 15, SPARROW, {'u': C('umber', 2), 'U': C('umber', 1), 'w': C(LINEN, 5), 'W': C(LINEN, 4), 'y': C('gilt', 1), 'l': C('umber', 0)})
    roof = poly(46, 32, [(cx - 10, 12.5), (cx - 6, 7), (cx + 6, 7), (cx + 10, 12.5)])
    def boards(n):
        solid(n, roof, O, 3)
        n.fill(roof & (yy == 9), O, 1); n.fill(roof & (yy < 9) & (xx < cx + 3), O, 4); grain(n, roof & (yy > 9), 4, 4)
        n.map(cx + 2, 9, ['11', '.1'], WORN)
    lay(c, boards)
    moss(c, cx - 4, 11, 4)
    footing(c, cx, g, 5)
    ink(c)
    return done(c, cx)


def window_box_cat():
    """Not one plant: a cushion with a dent in it, some of the cat, and a ball of wool nobody is to have back."""
    c, yy, xx = canvas(28, 26)
    lay(c, ball, 14.5, 9.4, 7, 2.9, 'madder', (3, 2, 1, 1))
    c.rect(11, 8, 17, 8, C('madder', 1)); c.rect(12, 9, 16, 9, C('madder', 0)); c.map(10, 9, ['h.', '.h'], {'h': C('tan', 4)}); c.rect(17, 10, 19, 10, C('tan', 4))
    lay(c, ball, 7.4, 8.4, 2.6, 2.5, 'drift', (5, 4, 3, 2)); c.line(6, 7, 8, 10, C('drift', 2)); c.line(8, 7, 9, 9, C('drift', 3))
    lay(c, level, 4, 11, 22, 16, 3, 7)
    c.rect(4, 13, 22, 13, C(O, 1)); c.map(15, 14, ['11.', '.1.'], WORN)
    c.map(11, 12, ['3.3.3'], WORN)                            # claws have been sharpened here
    c.map(8, 11, ['s.', 's.', '.s', '.s', 's.'], {'s': C('drift', 5)})       # its thread, over the edge
    for x in (6, 20):                                         # the straps it hangs by
        c.rect(x, 11, x, 16, C(IRON, 2)); c.dot(x, 11, C(IRON, 4))
    ink(c)
    return done(c, 13)


def kites_two(turns=False):
    """One kite made into two (Desk): the same aprons, half each, on a stick apiece till there's a wind. `turns`: the one they kept, and whose day it is, on a slate by it."""
    c, yy, xx = canvas(44, 44)
    if turns:
        post(c, 31, 24, 37, (4, 2, 1), T)
        lay(c, lambda n: (n.rect(25, 14, 39, 27, C(T, 3)), n.rect(25, 14, 39, 14, C(T, 5)), n.rect(25, 27, 39, 27, C(T, 1)), n.rect(27, 16, 37, 25, C('slate', 0)),
                          n.map(28, 17, ['ww.w', '....', 'w.www', '....', 'www.w', '....', 'WW.W'], {'w': C('plaster', 5), 'W': C('plaster', 3)})))
    for cx, cy, g, left, right, way in ((12, 12, 37, 'wine', LINEN, -1), (29, 16, 38, LINEN, 'wine', 1))[:1 if turns else 2]:
        rod(c, [(cx, cy + 4), (cx + way, g)], .8, O, 3)
        pts = [(cx + way * (4 + round(1.6 * np.sin(i / 1.7))), cy + 7 + i) for i in range(11)]
        lay(c, lambda n: [n.dot(x, y, C(LINEN, 4)) for x, y in pts] and [n.map(pts[i][0] - 1, pts[i][1], ['oOo', 'o.o'], {'o': C(r, t), 'O': C(r, t - 1)}) for i, r, t in ((4, 'wine', 3), (9, LINEN, 5))])
        def sail(n):
            m = poly(44, 44, [(cx, cy - 9), (cx + 6, cy - 1), (cx, cy + 9), (cx - 6, cy - 1)])
            for side, ramp in ((xx < cx, left), (xx >= cx, right)):
                n.fill(m & side, ramp, np.where(yy < cy - 1, 4, 3) + (ramp == LINEN))
            n.fill(m & (xx == cx), O, 2); n.fill(m & (yy == cy - 1), O, 2)
        lay(c, sail)
    ink(c)
    tuft(c, 15, 38, 2); tuft(c, 32, 39, 2)
    return done(c, 21)


def pieces():
    p = dict(barrel=barrel(), barrel_open=barrel('open'), barrel_apples=barrel('apples'), crate=crate(), crate_open=crate_open(), crate_open_2=crate_open('turnips'), crates_stack=crates_stack(),
             sack=sack(), sacks=sacks(), basket=basket(), cart=cart(), post_box=post_box(), signpost=signpost(), chest=chest(), chest_open=chest(True), scarecrow=scarecrow(),
             gate_shut=gate(True), gate_open=gate(False), gate_shut_snow=gate(True, True), gate_open_snow=gate(False, True))
    p.update(well=well(), well_small=well_small(), woodpile=woodpile(), woodpile_snow=woodpile(True), chopping_block=chopping_block(), ladder=ladder(), bench=bench(), bench_wide=bench(True), table=table(),
             flagpole=done([flagpole(f) for f in range(4)], 9), beehive=beehive(), bucket=bucket(), broom=broom(), anvil=anvil(), grindstone=grindstone(), cauldron=cauldron(), milk_churn=milk_churn(),
             handcart=handcart(), wheelbarrow=wheelbarrow(), kennel=kennel(), hen_house=hen_house(), dovecote=dovecote(), trough=trough(), swing=swing(), kite=done([kite(f) for f in range(4)], 16),
             toy_boat=toy_boat(), pouch=pouch(), letter=letter(), shrine=shrine(), statue=statue())
    for n in range(16):
        p['fence_%d' % n], p['fence_%d_snow' % n] = fence(n), fence(n, True)
    for kind in ('rail', 'given'):
        p['fence_5_' + kind], p['fence_5_%s_snow' % kind] = fence(5, False, kind), fence(5, True, kind)
    p.update(tag_bell=tag_bell(), hopscotch=hopscotch(), school_slate=school_slate(), dye_tubs=dye_tubs(), sundial=sundial(), bird_table=bird_table(), window_box_cat=window_box_cat())
    p.update(planter=planter(), planter_2=planter(2), planter_3=planter(3))
    p.update(washing_green=washing(4), bucket_forge=bucket(True), kites_two=kites_two(), kite_turns=kites_two(True))
    for n in (1, 2, 3):
        p['washing_%d' % n], p['pot_%d' % n], p['grave_%d' % n] = washing(n), pot(n), grave(n)
    for name, n, tools in (('1', 1, False), ('1_2', 1, True), ('2', 2, False), ('3', 3, False), ('4', 4, False)):
        for goes_on, west, east in (('', 0, 0), ('_w', 1, 0), ('_e', 0, 1), ('_w_e', 1, 1)):
            p['kitchen_garden_' + name + goes_on] = kitchen_garden(n, tools, west, east)
    for kind in ('red', 'blue', 'yellow'):
        p['flowerbed_' + kind], p['flowerbed_' + kind + '_2'] = flowerbed(kind), flowerbed(kind, True)
    return p
