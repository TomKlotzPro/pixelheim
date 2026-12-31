"""How the things are made: round forms in flat steps of light, posts and planks, a lantern, a roof of round tiles."""
from kit import *

T, S, P = 'timber', 'stone', 'plaster'


def key(**ramps):
    """A letter a tone, from dark to light: key(timber='012345'). '.' skips a tone, k is ink."""
    out = {'k': INK}
    for ramp, letters in ramps.items():
        out.update({ch: C(ramp, t) for t, ch in enumerate(letters) if ch != '.'})
    return out


WOOD = key(timber='012345', stone='abcdef')


def canvas(w, h):
    yy, xx = np.mgrid[0:h, 0:w]
    return Cel(w, h), yy, xx


def moved(fact, dx, dy):
    if isinstance(fact, (list, tuple)) and fact:
        if isinstance(fact[0], (list, tuple)):
            return [moved(f, dx, dy) for f in fact]
        return [int(fact[0] + dx), int(fact[1] + dy)] + [int(v) for v in fact[2:]]
    return fact


def done(cels, foot, cut=None, **facts):
    """Trims a piece to its picture with one empty pixel all round, and moves its facts with it: points [x, y], boxes [x, y, w, h].
    `foot`: the column in the middle of its base. `cut` (x0, x1): cut square there, for what joins its neighbour."""
    many = cels if isinstance(cels, list) else [cels]
    ys, xs = np.nonzero(np.any([c.a for c in many], axis=0))
    x0, x1 = cut or (int(xs.min()), int(xs.max()))
    y0, y1 = int(ys.min()), int(ys.max())
    out = []
    for c in many:
        n = Cel(x1 - x0 + 3, y1 - y0 + 3)
        for a, b in ((n.c, c.c), (n.glow, c.glow), (n.roof, c.roof), (n.slope, c.slope), (n.leafy, c.leafy)):
            a[1:-1, 1:-1] = b[y0:y1 + 1, x0:x1 + 1]
        n.ups = {(x + 1 - x0, y + 1 - y0): what for (x, y), what in c.ups.items()}
        out.append(n)
    about = {k: moved(v, 1 - x0, 1 - y0) for k, v in facts.items()}
    return (out if isinstance(cels, list) else out[0]), dict(foot=[int(foot + 1 - x0), int(y1 - y0 + 2)], **about)


def solid(c, m, ramp, t=3, dark=2):
    """A mask as a form: lit on its upper left edge, dark on its lower right one."""
    c.fill(m, ramp, t)
    c.fill(m & ~move(m, -1, -1), ramp, t - dark)
    c.fill(m & ~move(m, 1, 1), ramp, t + 1)


def ball(c, cx, cy, rx, ry, ramp, tones=(5, 4, 3, 2), within=True):
    """A round thing: flat steps of light, from its upper left."""
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    m = ellipse(c.h, c.w, cx, cy, rx, ry) & within
    q = np.hypot((xx - cx) / rx + .42, (yy - cy) / ry + .5)
    c.fill(m, ramp, np.select([q < .5, q < .98, q < 1.3], tones[:3], tones[3]))
    return m


def post(c, x, y0, y1, tones=(5, 3, 1), ramp=T):
    """An upright: lit on its left edge, dark on its right."""
    for i, t in enumerate(tones):
        c.rect(x + i, y0, x + i, y1, C(ramp, t))


def plank(c, x0, y0, x1, y1, t=3, ramp=T):
    """A level board: lit along its top, dark along its foot."""
    c.rect(x0, y0, x1, y1, C(ramp, t))
    c.rect(x0, y1, x1, y1, C(ramp, t - 2))
    c.rect(x0, y0, x1, y0, C(ramp, t + 1))


def rod(c, pts, r, ramp=T, t=3):
    """A bent stick through `pts`."""
    m = np.zeros((c.h, c.w), bool)
    for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
        n = int(max(abs(x1 - x0), abs(y1 - y0), 1) * 2)
        for i in range(n + 1):
            m |= ellipse(c.h, c.w, x0 + (x1 - x0) * i / n, y0 + (y1 - y0) * i / n, r, r)
    solid(c, m, ramp, t)
    return m


def arc(cx, cy, r, a0, a1, n=14, squash=1):
    """Points on a circle, in degrees, 0 to the right and 90 up."""
    return [(cx + r * np.cos(np.radians(a0 + (a1 - a0) * i / n)), cy - r * squash * np.sin(np.radians(a0 + (a1 - a0) * i / n))) for i in range(n + 1)]


def drum(c, cx, y0, y1, r, bulge, hoops=(), ramp=T, lift=0, seams=(-.74, -.34, .1, .52, .84)):
    """Staves round a middle, fat at the waist; seams close up towards the sides as they do on a round thing."""
    for y in range(y0, y1 + 1):
        half = r + bulge * np.sin(np.pi * (y - y0) / (y1 - y0))
        for x in range(int(round(cx - half)), int(round(cx + half)) + 1):
            f = (x - cx) / half
            t = 4 if f < -.5 else 3 if f < .2 else 2 if f < .72 else 1
            if y in hoops:
                c.dot(x, y, C(S, (4 if f < -.35 else 3 if f < .1 else 2 if f < .7 else 1)))
            elif y - 1 in hoops:
                c.dot(x, y, C(ramp, max(0, t - 2)))
            else:
                c.dot(x, y, C(ramp, t + lift - any(abs(x - cx - s * half) < .5 for s in seams)))


def tiles(c, m, x0, eave, wide, ramp, seed, odd=(), light=None):
    """Round-footed tiles on `m`, laid from the eave up: each course covers the head of the one below. `odd`: {(course, tile): (ramp, tone)}, what a neighbour gave."""
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    g, odd = rng(seed), dict(odd)
    ys = np.nonzero(m)[0]
    course, y = 0, eave
    while y + 5 > ys.min():
        for k in range(int(c.w / wide) + 2):
            x = x0 + k * wide - (course % 2) * wide // 2
            t = (light(x + wide / 2, y) if light else 3) + int(g.choice([0, 0, 0, 0, 1, -1]))
            tile = m & (xx >= x) & (xx < x + wide) & (yy > y - 7) & ((yy < y - 1) | ((yy == y - 1) & (xx > x) & (xx < x + wide - 1)) | ((yy == y) & (xx > x + 1) & (xx < x + wide - 2)))
            r = ramp
            if (course, k) in odd:
                r, t = odd[course, k]
            c.fill(tile, r, t)
            c.fill(tile & ~move(tile, 0, -1), r, t - 2)
            c.fill(tile & (xx == x + wide - 1), r, t - 1)
            c.fill(tile & (xx > x) & (xx < x + 3) & (yy == y - 2), r, t + 1)
        course, y = course + 1, y - 5


LANTERN = '''
...i...
..iIi..
.iIIij.
iIIiijj
.....J.
.....J.
.....J.
.....J.
iiijjjJ
.ijjjJ.'''.split()
PANE = ['GYYy', 'GyyY', 'GyyY', 'YyYY']
PANE_DAY = {'G': C(P, 5), 'y': C('flame', 3), 'Y': C(P, 3)}
FLAMES = (['3443', '3443', '4443', '3433'], ['3433', '4443', '3444', '2443'], ['2343', '3444', '3443', '3343'], ['3433', '3443', '4444', '2433'])


def lantern(c, x, y, frame=0, lit=True):
    """A tin lantern hung from x + 3, y: seven wide, ten high. The heart of its flame is x + 3, y + 6. By day (not `lit`) a
    pane with a small flame in it, as the lanterns by the doors (masonry.lantern)."""
    c.map(x, y, LANTERN, key(stone='Jji.I'))
    for j in range(4):
        for i in range(4):
            day = PANE_DAY[PANE[j][i]]
            c.map(x + 1 + i, y + 4 + j, ['q'], {'q': (day, C('flame', int(FLAMES[frame][j][i]))) if lit else day})


def ink(c):
    """The plum line round what stands, never twice: what was laid with its own line keeps that one."""
    c.c = np.where(grow(c.a & (c.c != INK)) & ~c.a, INK, c.c)


def lay(c, draw, *a, line=None, **k):
    """Draws a thing with its own line, in front of what is there. `line`: (ramp, tone) instead of plum, for parts of one same thing."""
    n = Cel(c.w, c.h)
    draw(n, *a, **k)
    if line:
        n.c = np.where(grow(n.a) & ~n.a & c.a & (c.c != INK), C(*line), n.c)
    else:
        ink(n)
    c.put(n, 0, 0)


def snow(c, sink=1, deep=4):
    """A night's snow on whatever looks up: a round cap on every ledge, thicker where the ledge is wide.
    `sink`: how far it comes down over the top's own face. Before the last outline."""
    body = c.a & (c.c != INK)
    tops = [int(np.argmax(body[:, x])) if body[:, x].any() else None for x in range(c.w)]
    g, ledges = rng(3), []
    for x, y in enumerate(tops):
        if y is None:
            continue
        if ledges and ledges[-1][-1] == x - 1 and abs(tops[x - 1] - y) < 2:
            ledges[-1].append(x)
        else:
            ledges.append([x])
    for ledge in ledges:
        n, drip = len(ledge), 0
        high = min(deep, 1 + n / 9)
        for i in range(-(n > 3), n + (n > 3)):                # it hangs over by one on either side
            x, u = ledge[0] + i, (2 * i + 1 - n) / (n + 1)
            y = tops[ledge[min(max(i, 0), n - 1)]]
            drip = max(0, min(2, drip + int(g.integers(-1, 2)))) if n > 5 else 0
            rise = int(round(high * max(0, 1 - abs(u) ** 4)))
            foot = y + (sink + drip // 2 if 0 <= i < n else 0)
            for j in range(y - rise, foot + 1):
                t = 5 if j < y - rise + 2 else 4
                c.dot(x, j, C('snow', max(1, (3 if j == foot else t) - (u > .55) - (u > .8))))


def snowed(piece, sink=1):
    """A finished piece after a night of snow, on the same foot."""
    cels, facts = piece
    many = cels if isinstance(cels, list) else [cels]
    out = []
    for c in many:
        n = Cel(c.w + 4, c.h + 6)
        n.put(c, 2, 6)
        snow(n, sink)
        ink(n)
        out.append(n)
    facts = {k: moved(v, 2, 6) for k, v in facts.items()}
    foot = facts.pop('foot')
    return done(out if isinstance(cels, list) else out[0], foot[0], **facts)
