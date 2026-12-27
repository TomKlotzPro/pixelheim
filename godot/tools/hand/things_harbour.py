"""A working harbour and a fort's drill yard: boats, nets, fish racks, piles, and the arms of Greyhold. things.py packs them.

python -B things_harbour.py: draws the decks of the piers and the bridges (assets/world/decks.png), a cell each."""
from things_shapes import *
from houses_hubs import banner as hang_cloth

D = 'drift'  # wood the sea and the rain have washed grey
HEMP = 'thatch'


# ------------------------------------------------------------------ decks: a pier's and a bridge's planks, a cell each

# One picture a cell, 16 x 16 to the edge. A row a layout of boards (LAYOUTS), the ways down first, then the ways across; a
# column a side of the deck and a part of its length: SIDES * 4 + PARTS (PunyTerrain.deck).
SIDES = ('alone', 'first', 'middle', 'last')   # which of its long edges are open: both, west or north, none, east or south
PARTS = ('alone', 'first', 'middle', 'last')   # which of its ends
# The boards of a cell in order: how wide, and how worn (a tone). No two the same width side by side.
LAYOUTS = (((5, 3), (3, 2), (4, 4), (4, 3)), ((4, 3), (4, 4), (3, 3), (5, 2)), ((3, 4), (5, 3), (5, 3), (3, 2)), ((4, 2), (5, 4), (3, 3), (4, 3)))


def boards(c, layout, out, seed):
    """Boards laid across the way, seen from above: `out(i)`, how far each reaches at its two ends. Drawn as horizontal boards."""
    g, y = rng(seed), 0
    for i, (wide, t) in enumerate(LAYOUTS[layout]):
        x0, x1 = out(i)
        fresh = layout == 2 and i == 1                        # one board has been changed since the storm
        ramp, t = ('hide', 3) if fresh else (D, t)
        c.rect(x0, y, x1, y + wide - 2, C(ramp, t))
        c.rect(x0, y, x1, y, C(ramp, t + 1))
        c.rect(x0, y + wide - 1, x1, y + wide - 1, C(D, 0))   # the gap under it: the dark water
        # the light has worn it in runs along the grain
        a = int(g.integers(0, 9))
        if wide > 3:
            c.rect(max(x0, a), y + 2, min(x1, a + 5), y + 2, C(ramp, t - 1))
        else:
            c.rect(max(x0, a), y, min(x1, a + 3), y, C(ramp, t))
        y += wide


def deck(side, part, layout):
    c = Cel(16, 16)
    near, far = side in ('alone', 'first'), side in ('alone', 'last')
    ragged = [(0, 1, 0, 1), (1, 0, 0, 1), (0, 0, 1, 0), (1, 0, 1, 0)][layout]

    def out(i):
        return (ragged[i] + 1 if near else 0, 14 - ragged[(i + 1) % 4] if far else 15)
    boards(c, layout, out, 7 * layout + 3)
    if layout == 0 and far:                                   # a butt joint, and the nails either side of it
        c.dot(9, 9, C(D, 1)); c.dot(9, 10, C(D, 1)); c.dot(7, 9, C(D, 1)); c.dot(11, 9, C(D, 1))
    elif layout == 1 and side != 'last':                      # a knot
        c.dot(5, 5, C(D, 2)); c.dot(6, 5, C(D, 1)); c.dot(7, 5, C(D, 2)); c.dot(6, 6, C(D, 2))
    elif layout == 3 and side != 'first':                     # a split
        c.line(8, 6, 13, 6, C(D, 2)); c.dot(13, 7, C(D, 1)); c.dot(14, 7, C(D, 1))
    y = 0
    for wide, t in LAYOUTS[layout]:                           # nails over the beams, at the open edges
        for x, there in ((3, near), (12, far)):
            if there and wide > 3:
                c.dot(x, y + 1, C(D, 1))
        y += wide
    if part in ('alone', 'last'):                             # the last board, its face and the beam under it
        c.c[12:] = -1
        x0, x1 = (1 if near else 0), (14 if far else 15)
        c.rect(x0, 11, x1, 11, C(D, 4)); c.rect(x0, 12, x1, 13, C(D, 2)); c.rect(x0, 13, x1, 13, C(D, 1)); c.rect(x0, 14, x1, 14, C(D, 0))
    if part in ('alone', 'first'):
        g = rng(layout + 40)
        for x in range(16):                                   # the sand, or the road, has come up over its first board
            if g.random() < .5 and c.c[0, x] >= 0:
                c.c[0, x] = -1
    # the line round it, inside its cell, where the edge is open
    air = ~c.a
    edge = c.a & (move(air, 1, 0) | move(air, -1, 0) | move(air, 0, -1))
    c.c = np.where(edge & (np.isin(np.arange(16), (0, 1, 2, 13, 14, 15))[None, :]) & (c.c != C(D, 0)), C(D, 1), c.c)
    return c


# The same boards of a way across the screen, in order: how wide each is here, where nothing shortens it, and how worn; how far its far end
# reaches, and its near one.
TURNED = (((8, 4, 0, 1), (8, 3, 1, 0)), ((6, 4, 1, 0), (5, 4, 0, 0), (5, 3, 1, 1)), ((5, 3, 0, 0), (6, 3, 1, 1), (5, 4, 0, 0)), ((9, 4, 1, 0), (7, 4, 0, 1)))


def deck_across(side, part, layout):
    """The same way going across: it lies flat, shortened, over the water. We look along its gaps, so they are thin, and the light is even on it;
    its near edge is the boards' own ends, with the dark under them."""
    c, g = Cel(16, 16), rng(11 * layout + 5)
    far, near, x = side in ('alone', 'first'), side in ('alone', 'last'), 0
    begins = 1 if side == 'alone' else 3
    for i, (wide, t, up, down) in enumerate(TURNED[layout]):
        x1, ramp = x + wide - 2, 'hide' if layout == 2 and i == 1 else D       # one board has been changed since the storm
        y0, y1 = (begins + up if far else 0), (8 + down if near else 15)
        c.rect(x, y0, x1, y1, C(ramp, t)); c.rect(x1 + 1, y0, x1 + 1, y1, C(D, 2))
        if g.random() < .6:                                                    # its gap, open a little way
            a = int(g.integers(y0, max(y0 + 1, y1 - 4)))
            c.rect(x1 + 1, a, x1 + 1, min(y1, a + 4), C(D, 0))
        for _ in range(1 + (wide > 5 and side != 'alone')):                    # its grain
            q, y = int(g.integers(x, x1)), int(g.integers(y0 + 1, max(y0 + 2, y1 - 3)))
            c.rect(q, y, q, min(y1, y + int(g.integers(1, 4))), C(ramp, t - 1))
        for y in [y0 + 2] * (side == 'first') + [y1 - 2] * near:               # nails, in line over the beams
            for q in (x + 1, x1 - 1)[:1 + (wide > 5)]:
                c.dot(q, y, C(D, 1))
        if near:                                                               # its end: the edge in the light, its rings, and the dark under it
            c.rect(x, y1, x1, y1, C(ramp, 5)); c.rect(x, y1 + 1, x1, y1 + 2, C(ramp, 2)); c.rect(x + 1 + i, y1 + 1, x + 2 + i, y1 + 1, C(ramp, 1))
            c.rect(x1 + 1, y1, x1 + 1, y1 + 2, C(D, 0)); c.rect(x, y1 + 3, x + wide - 1, 12 + (i + layout) % 2, C(D, 0))
        x += wide
    if part in ('alone', 'first'):
        c.c[:, 0] = -1
    if part in ('alone', 'last'):
        c.c[:, 15] = -1; c.c[:, 14] = np.where(c.c[:, 14] >= 0, C(D, 1), -1)
    return c


def decks(folder):
    rows = [[draw(side, part, k) for side in SIDES for part in PARTS] for draw in (deck, deck_across) for k in range(len(LAYOUTS))]
    grid(os.path.join(folder, 'decks'), rows)


# ------------------------------------------------------------------ what a pier stands on, and what a boat is tied to

def turns(c, x0, x1, y, n):
    """`n` turns of a mooring line round a post."""
    for i in range(n):
        for x in range(x0, x1 + 1):
            u = (x - x0) / max(1, x1 - x0)
            c.dot(x, y + 2 * i, C(HEMP, 4 if u < .5 else 3)); c.dot(x, y + 2 * i + 1, C(HEMP, 2 if u < .5 else 1))
        c.dot(x0 - 1, y + 2 * i + (i % 2), C(HEMP, 3)); c.dot(x1 + 1, y + 2 * i + 1 - (i % 2), C(HEMP, 1))


def pile(which):
    """A trunk driven in the sea bed: grey where it dries, green and black where the tide takes it. Its foot is the water's line."""
    c, yy, xx = canvas(16, 26)
    x, g, top = 5, 22, (6, 9, 7)[which - 1]
    for i, t in enumerate((4, 3, 3, 2)):
        c.rect(x + i, top, x + i, g, C(D, t))
    c.rect(x, top - 1, x + 3, top - 1, C(D, 5)); c.dot(x + 3, top - 1, C(D, 4))
    for i, t in enumerate((3, 2, 2, 1)):                      # weed, up to the last tide
        c.rect(x + i, g - 5 + (i * which) % 3, x + i, g, C('moss', t))
    c.rect(x, g - 1, x + 3, g, C('moss', 0)); c.dot(x, g - 1, C('moss', 1))
    c.dot(x + 2, top + 3, C(D, 1)); c.dot(x + 1, top + 6, C(D, 2))
    if which == 1:
        turns(c, x, x + 3, top + 3, 2)
    if which == 3:                                            # an iron ring
        c.map(x - 1, top + 3, ['.jJ.', 'J..i', 'j..i', '.ii.'], key(blackiron='.ijJ'))
    ink(c)
    c.c[g + 1:] = -1                                          # it goes on down: no line under it
    return done(c, x + 1)


def leg():
    """Under the end of a deck: the pile going down into the water."""
    c = Cel(7, 8)
    for i, t in enumerate((2, 2, 1)):
        c.rect(2 + i, 1, 2 + i, 5, C(D, t))
    c.rect(2, 3, 4, 5, C('moss', 1)); c.dot(2, 3, C('moss', 2)); c.rect(2, 5, 4, 5, C('moss', 0))
    c.rect(1, 1, 1, 4, INK); c.rect(5, 1, 5, 4, INK)
    return c, dict(foot=[3, 6])


def leg_long(which, g=11):
    """Under the near edge of a way across: from the dark beneath the boards down to the water, a strut off one of them."""
    c = Cel(12, g + 3)
    for i, t in enumerate((2, 2, 1)):
        c.rect(5 + i, 1, 5 + i, g, C(D, t))
    c.rect(5, 1, 7, 2, C(D, 0)); c.dot(5, 5 + which, C(D, 3)); c.dot(6, 6 + which, C(D, 1))
    c.rect(5, g - 4 - which, 7, g, C('moss', 1)); c.rect(5, g - 3 - which, 5, g - 1, C('moss', 2)); c.dot(6, g - 5 - which, C('moss', 1)); c.rect(5, g, 7, g, C('moss', 0))
    c.rect(4, 1, 4, g - 1, INK); c.rect(8, 1, 8, g - 1, INK)
    if which:
        for i in range(3):
            c.dot(9 + i - 1, 5 - i, C(D, 1)); c.dot(9 + i - 1, 6 - i, INK)
    return c, dict(foot=[6, g + 1])


def bollard():
    """Where the big boats would tie up: an oak post, a cap worn round by a hundred years of line."""
    c, yy, xx = canvas(24, 28)
    x, g = 8, 22
    for i, t in enumerate((4, 4, 3, 3, 2, 1)):
        c.rect(x + i, 8, x + i, g, C(T, t))
    ball(c, x + 2.5, 7, 4.6, 2.8, D, (5, 4, 3, 2))
    turns(c, x, x + 5, 13, 3)
    c.map(x + 6, 17, ['4..', '34.', '.34', '..3', '.34', '343', '.3.'], key(thatch='012345'))
    c.rect(x - 1, g - 1, x + 6, g, C(D, 1)); c.rect(x - 1, g - 1, x + 1, g - 1, C(D, 3))
    ink(c)
    return done(c, x + 2)


GULL = '''
...www.....
..wkwww....
oowwwww....
..wwwwww...
...wwwwsss.
...wwwsssgg
....wwwwgg.
.....y.y...'''.split()


def bollard_gull():
    """The other one is taken."""
    c = bollard()[0]
    n = Cel(c.w + 4, c.h + 7)
    n.put(c, 1, 7)
    lay(n, lambda m: m.map(2, 1, GULL, {'w': C(P, 5), 's': C(P, 2), 'g': C(S, 1), 'k': INK, 'o': C('flame', 2), 'y': C('flame', 1)}))
    return done(n, 1 + bollard()[1]['foot'][0])


def stake():
    """Driven in the sand, a little aslant, a line round it."""
    c = Cel(12, 16)
    for y in range(3, 13):
        x = 4 + (y > 8)
        c.dot(x, y, C(D, 4)); c.dot(x + 1, y, C(D, 3)); c.dot(x + 2, y, C(D, 1))
    c.rect(4, 2, 6, 2, C(D, 5))
    c.rect(4, 6, 6, 6, C(HEMP, 4)); c.rect(4, 7, 6, 7, C(HEMP, 2))
    ink(c)
    c.dot(3, 13, C('sand', 1)); c.dot(8, 13, C('sand', 1))
    return done(c, 6)


# ------------------------------------------------------------------ boats: seen from the side and a little above, down in the water

def hull(c, x0, x1, y, ramp, band=None, deep=6, sheer=3):
    """A clinker hull `x0`..`x1`, its gunwale at `y` amidships rising `sheer` to stem and stern. Three strakes, each lapped over the
    next; no line under it: the water has the rest. The bow is to the east. Hands back the mask of its inside."""
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    mid, half = (x0 + x1) / 2, (x1 - x0) / 2
    u = (xx - mid) / half
    lift = sheer * np.abs(u) ** 2.6 * np.where(u > 0, 1.35, 1)
    top = y - np.round(lift)                                  # the near gunwale
    far = y - 4 - np.round(lift * .72)                        # the far one
    foot = y + deep - np.round(np.where(np.abs(u) > .55, (np.abs(u) - .55) * 5.2, 0))
    body = (np.abs(u) <= 1) & (yy >= top) & (yy <= foot) & (xx >= x0 + np.maximum(0, (yy - y) * .55)) & (xx <= x1 - np.maximum(0, (yy - y + sheer) * .75))
    inside = (np.abs(u) < .93) & (yy > far) & (yy < top)
    rim = (np.abs(u) < .97) & (yy == far)
    c.fill(inside, D, np.where(yy < far + 2, 1, 2))
    c.fill(inside & (u < -.5), D, 1)
    c.fill(rim, ramp, 3)
    c.fill(body, ramp, np.where(u < -.35, 3, np.where(u < .45, 3, 2)))
    k = yy - top
    c.fill(body & (k == 0), ramp, np.where(u < .6, 5, 4))     # the gunwale, worn pale by the oars
    c.fill(body & (k == 1), *(band or (ramp, 1)))
    c.fill(body & (k == 3), ramp, 1)                          # where one strake laps the next
    c.fill(body & (k == 5), ramp, 1)
    c.fill(body & (k == 4) & (u < .3), ramp, 3)
    c.fill(body & (yy >= foot - 0), 'tar', 1)                 # tarred below
    c.fill(body & (yy >= foot - 1) & (k > 4), 'tar', 1)
    for x in (int(mid - half * .52), int(mid + half * .5)):   # nails that weep
        c.dot(x, y + 2, C(ramp, 1)); c.dot(x, y + 4, C('rust', 3))
    return inside


def in_water(c, foot):
    """The line round a boat, but none under it."""
    ink(c)
    low = c.a & ~move(c.a, 0, -1)
    c.c = np.where(low & (c.c == INK) & (np.mgrid[0:c.h, 0:c.w][0] > foot - 5), -1, c.c)


def thwart(c, x, y0, y1):
    """A seat across the boat."""
    c.rect(x, y0, x + 2, y1, C(D, 4)); c.rect(x + 2, y0, x + 2, y1, C(D, 2)); c.rect(x, y0, x, y1, C(D, 5))


def oar(c, x0, y0, x1, y1):
    c.line(x0, y0, x1, y1, C(T, 5)); c.line(x0, y0 + 1, x1, y1 + 1, C(T, 2))


def net_heap(c, x, y, wide=9):
    """A net thrown down wet, its corks on it."""
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    m = ellipse(c.h, c.w, x + wide / 2, y, wide / 2, 3.4) & (yy <= y + 1)
    c.fill(m, 'mire', np.where((xx + yy) % 4 == 0, 1, np.where((xx - yy) % 4 == 0, 3, 2)))
    for i, (dx, dy) in enumerate(((1, -1), (4, -3), (7, -1))):
        c.dot(x + dx, y + dy, C('rust', 4)); c.dot(x + dx + 1, y + dy, C('rust', 2))


def boat():
    """The rowing boat: two oars shipped, the net still wet."""
    c = Cel(54, 34)
    x0, x1, y, g = 4, 45, 20, 26
    hull(c, x0, x1, y, 'chestnut')
    for x in (15, 34):
        thwart(c, x, 17, 19)
    oar(c, 10, 15, 32, 18)
    lay(c, net_heap, 20, 18, 10)
    lay(c, lambda n: n.map(39, 13, ['.JJ.', 'J..J', 'JbbJ', 'jbbi', '.ii.'], {**key(stone='.ijJ'), 'b': C('water', 2)}))
    in_water(c, g)
    piece, facts = done(c, 25)
    return cleated(piece, facts)


def boat_sail():
    """The smack: her sail furled on the yard, a lantern at the mast, a patch where the rock was."""
    c = Cel(60, 64)
    x0, x1, y, g = 6, 49, 50, 56
    hull(c, x0, x1, y, 'blue', band=(P, 4), deep=6, sheer=4)
    c.rect(18, 53, 22, 55, C(T, 4)); c.rect(18, 55, 22, 55, C(T, 2)); c.dot(19, 54, C(D, 1)); c.dot(21, 54, C(D, 1))
    thwart(c, 14, 47, 49)
    lay(c, lambda n: crate_small(n, 38, 41))
    c.line(30, 9, 47, 44, C(HEMP, 2)); c.line(29, 9, 9, 45, C(HEMP, 2))   # stays
    post(c, 28, 8, 49, (4, 3, 1), 'chestnut')
    c.map(27, 5, ['.55..', '55554', '.443.'], key(thatch='012345'))
    # the yard, let down aslant, and the sail bundled on it in its folds, tanned with oak bark
    def furled(n):
        yy, xx = np.mgrid[0:n.h, 0:n.w]
        for x in range(10, 49):
            yc = 29 - (x - 10) * .26
            bulge = 2.4 + 1.5 * np.sin((x - 10) * .5) ** 2 - (abs(x - 29) > 16) * 1.2
            for yv in range(int(yc), int(round(yc + bulge * 1.7)) + 1):
                f = (yv - yc) / (bulge * 1.7)
                n.dot(x, yv, C('rust', 4 if f < .3 else 3 if f < .7 else 2))
            n.dot(x, int(yc) - 1, C('chestnut', 4 if x < 40 else 3)); n.dot(x, int(yc), C('chestnut', 1))
        for x in range(14, 47, 6):                            # reef knots
            yc = int(29 - (x - 10) * .26)
            n.line(x, yc, x, yc + 5, C(P, 4)); n.dot(x + 1, yc + 5, C(P, 2))
    lay(c, furled)
    lay(c, net_heap, 17, 48, 9)
    c.map(24, 4, ['rrr.', 'rrRr', '.rr.'], {'r': C('red', 2), 'R': C('red', 1)})  # her pennant
    in_water(c, g)
    piece, facts = done(c, 29)
    return cleated(piece, facts)


def crate_small(c, x, y):
    """A box of the morning's catch."""
    c.rect(x, y + 4, x + 8, y + 8, C(D, 3)); c.rect(x, y + 6, x + 8, y + 6, C(D, 1)); c.rect(x + 8, y + 4, x + 8, y + 8, C(D, 2)); c.rect(x, y + 4, x + 8, y + 4, C(D, 5))
    for i in range(3):
        c.map(x + i * 3, y + 1, ['.ww', 'wbb', 'bbs'], {'w': C(P, 5), 'b': C('blue', 3), 's': C('blue', 1)})


def boat_pots():
    """Drawn up on the point: the lobsterman's, two pots aboard and one that is not coming home empty."""
    c = Cel(56, 40)
    x0, x1, y, g = 5, 46, 26, 32
    hull(c, x0, x1, y, 'pale', band=('red', 2))
    thwart(c, 14, 23, 25)
    lay(c, lambda n: creel(n, 19, 13))
    lay(c, lambda n: creel(n, 29, 15))
    c.map(31, 17, ['r.r', 'rrr', '.r.'], {'r': C('red', 3)})
    oar(c, 9, 21, 24, 23)
    in_water(c, g)
    piece, facts = done(c, 26)
    return cleated(piece, facts)


def cleated(c, facts):
    """Where a mooring line is made fast: on the gunwale by the stern, and by the bow."""
    solid_ = c.a & (c.c != INK)
    xs = np.nonzero(solid_.any(0))[0]
    out = []
    for x in (int(xs[0]) + 5, int(xs[-1]) - 5):
        out.append([x, int(np.nonzero(c.a[:, x])[0].min()) + 1])
    hull_top = c.h - 14
    facts['cleats'] = [[x, max(y, hull_top)] for x, y in out]
    return c, facts


# ------------------------------------------------------------------ on the beach

def creel(c, x, y, ramp='pale'):
    """A lobster pot, 12 x 10: withies bent over a flat floor, a hole for the way in."""
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    m = (ellipse(c.h, c.w, x + 5.5, y + 6, 6, 6) & (yy <= y + 6)) | ((yy > y + 6) & (yy <= y + 9) & (xx >= x) & (xx <= x + 11))
    c.fill(m, D, 0)
    for k, t in ((0, 4), (3, 4), (6, 3), (9, 2), (11, 1)):    # ribs
        c.fill(m & (xx == x + k), ramp, t)
    for k in (3, 6):
        c.fill(m & (yy == y + k), ramp, np.where(xx < x + 6, 3, 2))
    c.fill(m & ~move(m, 0, 1), ramp, np.where(xx < x + 7, 5, 3))
    c.rect(x, y + 9, x + 11, y + 9, C(ramp, 1)); c.rect(x, y + 8, x + 11, y + 8, C(ramp, 3))
    c.rect(x + 4, y + 4, x + 6, y + 6, C('ink', 0)); c.dot(x + 4, y + 4, C(ramp, 1)); c.dot(x + 6, y + 4, C(ramp, 1))


def creels():
    """Pots stacked for tomorrow, a line and its float thrown over them."""
    c = Cel(34, 36)
    lay(c, creel, 3, 20)
    lay(c, creel, 16, 20)
    lay(c, creel, 9, 10)
    rope = [(13, 10), (10, 13), (8, 18), (5, 21), (6, 25), (4, 28)]
    for a, b in zip(rope, rope[1:]):
        c.line(*a, *b, C(HEMP, 4))
    lay(c, lambda n: ball(n, 5, 29, 2.4, 2.4, 'tile', (5, 4, 3, 2)))
    ink(c)
    return done(c, 15)


def split_fish(c, x, y, k):
    """Split, salted and hung by the tail: cod gone the colour of parchment, a mackerel still blue on its back."""
    ramp, long = (('pale', 13), ('slate', 11), ('pale', 11))[k]
    for j, row in enumerate(('4..3', '.43.', '.43.', '4432', '5432', '5132', '5432', '5132', '5432', '4132', '4432', '.42.', '.32.')[:long]):
        c.map(x, y + j, [row], key(**{ramp: '012345'}))
    if long < 13:
        c.map(x, y + long, ['.42.', '..2.'], key(**{ramp: '012345'}))


def fish_rack():
    """Fish drying in the wind: two forked poles, a bar, and one bare string where the cat has been."""
    c = Cel(42, 46)
    x0, x1, top, g = 6, 32, 9, 39
    for x in (x0, x1):
        post(c, x, top - 1, g, (4, 3, 1), D)
        c.dot(x - 1, top - 3, C(D, 4)); c.dot(x - 1, top - 2, C(D, 3)); c.dot(x + 3, top - 3, C(D, 3)); c.dot(x + 3, top - 2, C(D, 1))
    plank(c, x0 - 2, top, x1 + 4, top + 2, 3, 'chestnut')
    c.line(x0 + 1, 32, x1 + 1, 29, C(D, 3)); c.line(x0 + 1, 33, x1 + 1, 30, C(D, 1))   # a brace
    for k, x in enumerate((11, 17, 27)):
        lay(c, lambda n, x=x, k=k: split_fish(n, x, top + 3, k))
    c.dot(24, top + 3, C(HEMP, 4)); c.dot(24, top + 4, C(HEMP, 3)); c.dot(23, top + 5, C(HEMP, 3)); c.dot(24, top + 6, C(HEMP, 2))
    for x in (x0, x1):                                        # lashings
        c.rect(x, top, x + 2, top, C(HEMP, 4)); c.rect(x, top + 2, x + 2, top + 2, C(HEMP, 2))
    ink(c)
    return done(c, 20, sway=[10, top + 3, 21, 16])


def mesh(c, m, top, t=2):
    """A net seen by its knots: tarred twine in lozenges, the light through it."""
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    a, b = (xx + yy) % 5 == 0, (xx - yy) % 5 == 0
    c.fill(m & a, 'mire', t); c.fill(m & b, 'mire', t + 1); c.fill(m & a & b, 'mire', t + 2)
    edge = m & (~move(m, 0, -1) | ~move(m, 1, 0) | ~move(m, -1, 0))
    c.fill(edge, 'mire', 1)


def nets():
    """The big net hung to dry and to be mended: it sags, one sees the beach through it; the needle is still in the hole."""
    c = Cel(60, 48)
    top, g = 9, 41
    xs = (6, 28, 50)
    for x in xs:
        post(c, x, top - 2 + (x == 28), g, (4, 3, 1), D)
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    m = np.zeros((c.h, c.w), bool)
    for a, b, deep in ((9, 27, 19), (31, 49, 22)):
        u = (xx - (a + b) / 2) / ((b - a) / 2)
        m |= (np.abs(u) <= 1) & (yy >= top + 2 + np.round(2 * (1 - u * u))) & (yy <= top + deep - np.round(9 * np.abs(u) ** 2.4))
    hole = ellipse(c.h, c.w, 41, 21, 3.1, 2.6)
    mesh(c, m & ~hole, top)
    for a, b in ((8, 28), (30, 50)):                          # the head rope sags between the posts, corks along it
        for x in range(a, b + 1):
            u = (x - (a + b) / 2) / ((b - a) / 2)
            c.dot(x, top + 1 + int(round(2 * (1 - u * u))), C(HEMP, 4 if x % 3 else 2))
        for x in range(a + 2, b - 1, 5):
            u = (x - (a + b) / 2) / ((b - a) / 2)
            yc = top + int(round(2 * (1 - u * u)))
            lay(c, lambda n, x=x, yc=yc: n.map(x, yc, ['54', '43', '32'], key(rust='012345')), line=('rust', 1))
    c.line(41, 19, 44, 25, C(P, 5)); c.dot(44, 26, C(P, 3))
    for x in xs:
        c.rect(x, top + 1, x + 2, top + 1, C(HEMP, 5)); c.rect(x, top + 2, x + 2, top + 2, C(HEMP, 2))
    solid_ = c.a & ~(m & np.isin(c.c // 8, [RAMP['mire']]))
    c.c = np.where(grow(solid_) & ~c.a, INK, c.c)             # the line round wood and corks; a net has none
    return done(c, 29, sway=[[10, top + 3, 17, 24], [32, top + 3, 17, 24]])


def wall_net():
    """Hung on a fisher's wall by three pegs, its corks and a starfish it brought home."""
    c = Cel(28, 28)
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    u = (xx - 13) / 10.
    m = (np.abs(u) <= 1) & (yy >= 5 + np.round(2 * np.abs(np.sin(u * np.pi)))) & (yy <= 21 - np.round(9 * np.abs(u + .15) ** 1.6))
    mesh(c, m, 5)
    for x in range(3, 24):
        v = (x - 13) / 10.
        c.dot(x, 5 + int(round(2 * abs(np.sin(v * np.pi)))), C(HEMP, 4 if x % 3 else 2))
    for x in (3, 13, 23):
        c.rect(x - 1, 3, x, 5, C(T, 4)); c.dot(x, 5, C(T, 1))
    for x in (7, 18):
        lay(c, lambda n, x=x: n.map(x, 6, ['54', '43', '32'], key(rust='012345')), line=('rust', 1))
    c.map(11, 11, ['..5..', '..4..', '54443', '.444.', '43.32'], key(hair='.12345'))
    solid_ = c.a & ~(m & np.isin(c.c // 8, [RAMP['mire']]))
    c.c = np.where(grow(solid_) & ~c.a & (yy < 9), INK, c.c)
    return done(c, 13, sway=[3, 7, 21, 16])


# ------------------------------------------------------------------ the fort's yard

STEEL = key(slate='012345', red='.RrQ', gilt='.G.g')
HEADS = {
    'halberd': ('.....5', '.....54', '.....43', '.55..43', '.5544443', '555444332', '5554443.3', '.5544.3', '.55..43', '.....32'),
    'glaive': ('....5', '...54', '...543', '..5543', '..5543', '..5542', '..5542', '...542', '...432', '..2112'),
    'bill': ('..5', '..54', '..54.45', '..54443', '.55443', '5544.32', '.5..43', '....32'),
    'spear': ('..5', '..54', '.554', '.5543', '.5543', '.5442', '..43', '..rR', '..R'),
    'hilt': ('..gG', '..rR', '..rR', '..rR', 'gggGGG', '..32')}


def rack(kind):
    """Greyhold's arms, oiled, each in its notch; one notch is empty: somebody is on watch."""
    c = Cel(34, 56)
    g, x0, x1 = 49, 6, 23
    for x in (x0, x1):
        post(c, x, 27, g, (4, 3, 1), 'chestnut')
        c.rect(x - 2, g - 1, x + 4, g, C('chestnut', 1)); c.rect(x - 2, g - 1, x + 1, g - 1, C('chestnut', 3))
    plank(c, x0 - 1, g - 7, x1 + 3, g - 4, 2, 'chestnut')

    def arm(n, x, top, head):
        """A shaft and what is on the end of it, over `x`."""
        rows = HEADS[head]
        n.rect(x, top + len(rows) - 1, x, g - 6, C(T, 4)); n.rect(x + 1, top + len(rows) - 1, x + 1, g - 6, C(T, 2))
        n.map(x - {'halberd': 5, 'glaive': 3, 'bill': 4, 'spear': 2}[head], top, rows, STEEL)
    if kind == 'polearms':
        for x, top, head in ((20, 9, 'bill'), (16, 5, 'glaive'), (11, 7, 'halberd')):
            lay(c, arm, x, top, head)
    elif kind == 'spears':
        for x, top in ((20, 9), (16, 7), (10, 8)):
            lay(c, arm, x, top, 'spear')
    else:
        for x, top, hide in ((20, 22, 'wine'), (15, 21, 'blue')):
            def sword(n, x=x, top=top, hide=hide):
                n.rect(x, top + 6, x, g - 7, C('slate', 5)); n.rect(x + 1, top + 6, x + 1, g - 7, C('slate', 3))
                n.map(x - 2, top, HEADS['hilt'], {**STEEL, 'r': C(hide, 2), 'R': C(hide, 1)})
            lay(c, sword)

        def buckler(n):
            ball(n, 12.5, 39, 5.4, 5.4, 'chestnut', (4, 3, 3, 1)); n.line(9, 39, 16, 39, C('chestnut', 1)); ball(n, 12.5, 39, 2, 2, 'slate', (5, 4, 3, 2))
        lay(c, buckler)
    plank(c, x0 - 1, 33 if kind != 'swords' else 29, x1 + 3, 35 if kind != 'swords' else 31, 3, 'chestnut')
    for x, t in ((x0 + 1, 4), (x1 + 1, 3)):
        c.dot(x, g - 6, C('slate', t))
    ink(c)
    return done(c, 15)


HARNESS = '''
......rQ
.....rrrR
....3544R
....45543
...4554322
...4554321
...1kkkkk1
...45k4k21
....4k4k1
.....432
.333.4431.332
35443554323432
455435554324321
443335544323221
.32.5554432.21
.21.4554322.1
....4444321
....bbbgbbB
....3443221
...34.432.21
..343.33.3221
..32..32..21'''.split()


def armour(which=1):
    """A captain's harness on its cross of wood, empty; and a scout's, boiled leather, its plume let go to the moths."""
    c = Cel(26, 42)
    g = 36
    post(c, 11, 26, g, (4, 3, 1), 'chestnut')
    c.rect(6, g - 1, 18, g, C('chestnut', 1)); c.rect(6, g - 1, 14, g - 1, C('chestnut', 3))
    k = STEEL if which == 1 else {**key(hide='012345'), 'r': C(D, 3), 'R': C(D, 1), 'Q': C(D, 4), 'g': C('slate', 4)}
    lay(c, lambda n: n.map(5, 6, HARNESS, {**k, 'k': INK, 'b': C('boot', 3), 'B': C('boot', 1)}))
    if which == 2:
        for x, y in ((10, 19), (13, 19), (10, 22), (13, 22), (6, 18), (17, 18)):
            c.dot(x, y, C('slate', 4))                        # studs
    ink(c)
    return done(c, 12)


TUFT = ('5..4.', '.5443', '45433', '.4432', '5.33.', '..3.2')


def dummy():
    """Straw in a sack on a post, hit every day at seven: the stuffing comes out on the side of the right-handed."""
    c = Cel(38, 48)
    g = 41
    post(c, 17, 27, g, (4, 3, 1), 'chestnut')
    c.rect(12, g - 1, 24, g, C('chestnut', 1)); c.rect(12, g - 1, 19, g - 1, C('chestnut', 3))
    for x, flip in ((3, False), (29, True)):
        lay(c, lambda n, x=x, flip=flip: n.map(x, 16, TUFT, key(thatch='012345'), flip=flip))
    plank(c, 7, 17, 29, 19, 3, 'chestnut')                    # its arms
    c.rect(7, 17, 8, 19, C(HEMP, 2)); c.rect(28, 17, 29, 19, C(HEMP, 1))
    body = poly(c.h, c.w, [(12, 16), (24, 16), (25, 23), (23, 32), (13, 32), (11, 23)])

    def trunk(n):
        solid(n, body, 'tan', 3)
        for y in (20, 28):                                    # roped
            n.fill(body & (yy_(n) == y), HEMP, 3); n.fill(body & (yy_(n) == y + 1), 'tan', 1)
        n.line(20, 22, 22, 26, C('tan', 0)); n.line(21, 22, 23, 26, C(HEMP, 5)); n.dot(25, 24, C(HEMP, 4)); n.dot(25, 26, C(HEMP, 3)); n.dot(26, 25, C(HEMP, 5))
        n.map(13, 23, ('RR', '.RR'), {'R': C('tan', 1)}); n.line(14, 25, 16, 23, C('tan', 1))  # old cuts, sewn
    lay(c, trunk)

    def head(n):
        ball(n, 18, 11, 5, 5.4, 'tan', (4, 3, 3, 2))
        n.rect(14, 15, 22, 15, C(HEMP, 4)); n.rect(14, 16, 22, 16, C(HEMP, 2))
        n.line(20, 8, 19, 14, C('tan', 1))                    # its seam
    lay(c, head)
    lay(c, lambda n: n.map(12, 3, ('....544', '..555443', '..5444332', '.544443322', '55444433322', '.112111111'), key(slate='012345')))
    c.dot(17, 5, C('slate', 2)); c.dot(18, 6, C('slate', 2)); c.dot(18, 5, C('slate', 3))   # a dent
    for x, y in ((15, 33), (21, 33), (20, 34), (16, 34), (18, 33)):
        c.dot(x, y, C(HEMP, 4))
    ink(c)
    return done(c, 18)


def yy_(c):
    return np.mgrid[0:c.h, 0:c.w][0]


def banner(ramp):
    """The cloth of whoever holds the fort, on the keep and the barracks (Hamlet.HELD): the turncoats' red, the garrison's teal."""
    c = Cel(17, 41)
    x, y, w, h = hang_cloth(c, 3, 4, 11, 34, ramp=ramp)
    ink(c)
    return done(c, 8, sway=[x, y, w, h])


# ------------------------------------------------------------------ out in the fields

def well_old():
    """A well nobody owns any more: its roof went one winter, the rest is moss, and somebody still left a cup."""
    c = Cel(50, 52)
    cx, g = 24, 45
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    post(c, 11, 15, 32, (4, 3, 1), D); post(c, 34, 11, 32, (4, 3, 1), D)
    c.dot(11, 14, C(D, 4)); c.dot(35, 10, C(D, 4)); c.dot(34, 10, C(D, 5))
    rod(c, [(11, 20), (38, 19)], 1.5, 'chestnut')
    turns(c, 21, 25, 18, 1); c.rect(22, 21, 22, 31, C(HEMP, 3))
    c.line(38, 19, 41, 23, C('blackiron', 3)); c.line(41, 23, 41, 25, C('blackiron', 2))
    ring = ellipse(c.h, c.w, cx, 33, 17, 5)
    wall = ring | ((yy >= 33) & (yy <= 40) & (np.abs(xx - cx) <= 17)) | ellipse(c.h, c.w, cx, 40, 17, 5)
    c.fill(wall, S, 1)
    hole = ellipse(c.h, c.w, cx, 33, 12, 3)
    g_ = rng(11)
    for row, y in enumerate((36, 40, 44)):                    # field stones, no two alike
        x = cx - 18 + (row % 2) * 3
        while x < cx + 18:
            w = int(g_.integers(5, 9))
            dy = 2.2 * np.sqrt(max(0, 1 - ((x + w / 2 - cx) / 18.) ** 2)) - 2
            u = (x + w / 2 - cx) / 17.
            t = 4 if u < -.45 else 3 if u < .35 else 2
            ball(c, x + w / 2 - .5, y + dy, w / 2, 2.1, S, (min(5, t + 1), t, t - 1, max(0, t - 2)), wall & ~hole)
            x += w
    for k, x in enumerate(range(cx - 17, cx + 16, 6)):        # its lip
        u = (x + 3 - cx) / 17.
        up = 4.6 * np.sqrt(max(0, 1 - u * u))
        ball(c, x + 3, 33 - up, 3.3, 1.9, S, (4, 3, 2, 1)); ball(c, x + 3, 33 + up, 3.3, 2, S, (5, 4, 3, 1))
    c.fill(hole, 'ink', 0); c.fill(hole & (yy > 33), 'water', 0); c.fill(hole & (yy == 34) & (np.abs(xx - 20) < 4), 'water', 2)
    c.rect(22, 31, 22, 32, C(HEMP, 3))
    for x, y, rx, ry in ((10, 37, 3.4, 1.7), (15, 43, 4, 1.6), (36, 39, 3, 1.5), (33, 35, 3.4, 1.4)):
        ball(c, x, y, rx, ry, 'moss', (4, 3, 2, 1), c.a)
    lay(c, lambda n: n.map(37, 27, ['5443', '5441', '4331', '.42.'], key(copper='012345')))
    c.map(4, 38, ['..g..', 'g.g.g', '.ggG.', '.gGG.'], {'g': C('leaf', 4), 'G': C('leaf', 2)})
    c.map(40, 41, ['.g..', '.g.g', 'ggG.', '.GG.'], {'g': C('leaf', 4), 'G': C('leaf', 2)})
    ink(c)
    return done(c, cx)


def pieces():
    p = dict(leg=leg(), leg_long=leg_long(0), leg_long_2=leg_long(1), leg_head=leg_long(0, 9), bollard=bollard(), bollard_gull=bollard_gull(), stake=stake(), boat=boat(), boat_sail=boat_sail(), boat_pots=boat_pots(),
             creels=creels(), fish_rack=fish_rack(), nets=nets(), wall_net=wall_net(), armour_1=armour(1), armour_2=armour(2), dummy=dummy(),
             banner_red=banner('red'), banner_teal=banner('water'), well_old=well_old())
    for n in (1, 2, 3):
        p['pile_%d' % n] = pile(n)
    for kind in ('polearms', 'spears', 'swords'):
        p['rack_' + kind] = rack(kind)
    return p


if __name__ == '__main__':
    decks(WORLD)
