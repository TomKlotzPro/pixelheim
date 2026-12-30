"""The dragonet's egg (Brood): brought to the crowning in straw and ash, kept warm in an iron basket by the castle's hearth, then the shell
it leaves there. Twenty pixels of cooled iron, and what is alight behind its scales. things.py packs them."""
from things_village import *

HIGH, SHELL = 21, 'blackiron'
# how far the fire in it has come up, a beat of its slow heart: at its lowest, on the way, at its highest, on the way back
BEATS = (0, .5, 1.1, .5)


def shape(c, cx, foot):
    """The egg's own outline: broad below, its point up; and how wide it is at each height."""
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    ny = (yy - (foot - HIGH / 2 + .5)) / (HIGH / 2)
    wide = 7.7 * np.sqrt(np.clip(1 - ny * ny, 0, 1)) * (1 + .15 * ny)
    return (np.abs(xx - cx) <= wide + .2) & (np.abs(ny) < 1), wide


def shell(c, cx, foot, beat, within=True, heart=7.5):
    """Its scales, each row laid over the one below it and turned a little further round, and the fire under their tips, never the
    whole way round one (a net of it, painted on): amber at its heart, out before the edge. By day as by night: the light is its own."""
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    m, wide = shape(c, cx, foot)
    c.fill(m & within, SHELL, 1)
    around = np.arcsin(np.clip((xx - cx) / np.maximum(wide, 1), -1, 1)) * 6.2      # a scale narrows as it turns away from us
    side = (xx - cx) * .8 + (yy - (foot - 11)) * .7
    gap = np.zeros(m.shape, bool)
    for row in range(7):
        tip = foot + 4 - row * 3.9
        for n in range(-3, 4):
            up = (tip - yy) / 7.4
            half = 3.1 * np.sin(np.pi / 2 * np.clip(up * 1.9, 0, 1))
            p = m & (up >= 0) & (up <= 1) & (np.abs(around - n * 6.9 - row * 3.7 % 6.9) <= half)
            t = np.select([side < -6, side < 3.5], [3, 2], 1)
            c.fill(p & within, SHELL, t)
            c.fill(p & within & ~move(p, 1, 0) & (up < .8), SHELL, t + 1)
            c.fill(p & within & ~move(p, -1, 0) & (up < .8), SHELL, t - 1)
            gap = (gap & ~p) | (grow(p) & ~p & m & (up < .3))
    heat = 1.5 + beat - np.hypot((xx - cx + 1.6) / 3.4, (yy - (foot - heart)) / 4.2)
    alight(c, gap & within, np.select([heat > 2.1, heat > 1.3, heat > .5, heat > -.2], [3, 2, 1, 0], -1))
    return m


def alight(c, m, t):
    """The fire's tones where `m` is, shining by themselves; where it has gone out, the dark between two scales."""
    t = np.broadcast_to(np.asarray(t), m.shape)
    c.fill(m & (t < 0), SHELL, 0)
    for i in range(5):
        c.fill(m & (t == i), 'flame', i)
        c.glow = np.where(m & (t == i), C('flame', i), c.glow)


# what it came in: old straw, the ash it was wrapped in, and a few that would not lie down
NEST = '''
.....................s......
...s................s....s..
....s.s............s...ss...
s....ssS..........sS.ssS....
.ss..sSsSs.....ssSsSssS..ss.
..sSsssSSsssssssSssssSsssS..
.sssSssasssSSsssssssSsssSss.
ssSssaaAsssssSssssssSssSssss
.SsssSaAaaSssssSssSssSssaSS.
..SSSssSaASssSSsssSSsaaSS...
....SS.SSSSSSSSSSSSSS.SS....'''.split()
STRAW = {'s': C('straw', 2), 'S': C('straw', 1), 'a': C('ash', 3), 'A': C('ash', 2)}


def stalks(c, cx, foot):
    """What stands up behind it."""
    for x0, y0, x1, y1 in ((-13, -1, -9, -6), (12, -1, 9, -7), (-7, -4, -10, -9), (7, -4, 11, -10)):
        c.line(cx + x0, foot + y0, cx + x1, foot + y1, C('straw', 1))


def egg(beat=0, nest=False, shelled=True):
    """Alone, in somebody's arms; or on the ground, as it came, and its straw once it has been taken up (not `shelled`)."""
    c, yy, xx = canvas(40, 36)
    cx, foot = 18, 28
    if nest:
        stalks(c, cx, foot)
        c.fill(ellipse(36, 40, cx, foot - 1, 12, 3.4), 'straw', 1)
    if shelled:
        lay(c, shell, cx, foot, BEATS[beat], heart=9.5 if nest else 7.5)
    if nest:
        lay(c, lambda n: n.map(cx - 14, foot - 8, NEST, STRAW), line=('straw', 0))
        c.fill(shape(c, cx, foot)[0] & (yy > foot - 5) & (c.c == C('straw', 2)) & (np.abs(xx - cx) < 2 + beat % 3), 'straw', 3)
    ink(c)
    return done(c, cx)


# ------------------------------------------------------------------ by the great hearth

def basket_iron(beat=0, state='whole', front=False):
    """Hilda's: made to hold a fire, and asked no questions. The straw is the same straw. `state`: whole, tapped (one crack), split
    (the light through it), open (what is left once its tenant is out); `front`: only what stands before that tenant."""
    c, yy, xx = canvas(48, 46)
    cx, g, rim, egg_foot = 21, 39, 27, 33
    m, _ = shape(c, cx, egg_foot)
    lip = egg_foot - 9 + np.array([-1, -2, -4, -3, -1, 0, 1, 0, 1, 2, 2, 1, 0, 0, -1, 0, 1])[(xx - cx + 8) % 17]     # where the shell gave
    back = egg_foot - 13 + np.array([3, 2, 2, 1, 1, 2, 2, 1, 0, -1, -2, -1, 1, 1, 2, 2, 3])[(xx - cx + 8) % 17]
    if not front:
        c.fill(ellipse(c.h, c.w, cx, rim, 12, 3.6), 'straw', 0)
        c.fill(ellipse(c.h, c.w, cx, rim, 12.4, 3.9) & ~ellipse(c.h, c.w, cx, rim + .8, 11.4, 3.5), IRON, 2)
        stalks(c, cx, egg_foot)
        if state == 'open':                                   # the far side of it, from inside: still hot
            far = m & (yy >= back)
            lay(c, lambda n: n.fill(far, 'ember', np.where(yy > back + 2, 1, 0)))
            c.fill(far & (yy == back), SHELL, np.where(xx < cx, 3, 2))
            alight(c, far & (yy > egg_foot - 11) & (np.abs(xx - cx) < 6), np.select([(yy > egg_foot - 10) & (np.abs(xx - cx) < 4)], [1], 0))
        else:
            lay(c, shell, cx, egg_foot, BEATS[beat], heart=11)
    if state == 'open':
        lay(c, shell, cx, egg_foot, BEATS[1], yy >= lip)
        c.fill(m & (yy == lip) & (xx < cx + 4), SHELL, 4)
    if state in ('tapped', 'split'):
        crack(c, cx, egg_foot, state == 'split')
    deep = np.clip((yy - rim) / (g - 3 - rim), 0, 1)          # the belly of it, straw between the bars
    half = 12 * np.sqrt(1 - .72 * deep ** 2.2)
    def basket(n):
        belly = (yy >= rim + 1) & (yy <= g - 3) & (np.abs(xx - cx) <= half)
        n.fill(belly, 'straw', np.select([deep > .75, (xx * 2 + yy * 3) % 7 < 3], [0, 2], 1))
        for at, t in ((-.92, 3), (-.5, 3), (0, 2), (.5, 2), (.92, 1)):
            n.fill(belly & (np.abs(xx - cx - np.round(at * half)) < .6), IRON, t)
            n.fill(belly & (np.abs(xx - cx - np.round(at * half) - 1) < .6), IRON, 0)
        n.fill(belly & (yy == rim + 7), IRON, np.where(xx < cx - 3, 3, 2)); n.fill(belly & (yy == rim + 8), IRON, 0)
        for x, way in ((-6, -1), (0, 0), (6, 1)):             # three feet, curled
            n.map(cx + x - 1, g - 3, ['.32', '.32', '32.'] if way < 0 else ['32.', '32.', '.32'] if way else ['.32', '.32', '.32'], key(soot='0123'))
        ring = ellipse(c.h, c.w, cx, rim, 12.6, 4.2) & ~ellipse(c.h, c.w, cx, rim - 1.7, 12.6, 3.9) & (yy >= rim - 1)
        n.fill(ring, IRON, np.where(xx < cx - 5, 4, np.where(xx < cx + 5, 3, 2)))
        for x, y in ((-10, 2), (0, 4), (10, 2)):
            n.dot(cx + x, rim + y, C('rust', 3))
    lay(c, basket)
    c.map(cx - 9, rim, ['s.....', '.ss.s.', '..sSs.', '...S..'], STRAW); c.map(cx + 3, rim + 1, ['...s..', 'sSs..s', '.sSss.', '..S...'], STRAW)
    if state == 'open':                                       # what it kicked off, one edge of each still warm
        hot = {'b': (C('flame', 1), C('flame', 1)), 'a': (C('flame', 0), C('flame', 0))}
        lay(c, lambda n: n.map(cx + 13, g - 5, ['..3...', '.3221.', '332211', 'ab011.'], {**key(blackiron='01234'), **hot}))
        lay(c, lambda n: n.map(cx - 18, g - 3, ['.33..', '3221.', '.1ba.'], {**key(blackiron='01234'), **hot}))
    ink(c)
    return done(c, cx, egg=[cx, egg_foot])


CRACK = ((3, 3, 1, 6), (1, 6, 4, 9), (4, 9, 2, 12), (2, 12, 4, 14))


def crack(c, cx, foot, split):
    """Where it has knocked back: a bent line of light down from its point; then a scale gone, and more of them going."""
    top = foot - HIGH + 1
    n = np.zeros((c.h, c.w), bool)
    lines = CRACK + (((1, 6, -3, 8), (-3, 8, -5, 7), (2, 12, -2, 13), (4, 9, 6, 9)) if split else ())
    for x0, y0, x1, y1 in lines:
        for i in range(9):
            n[top + int(round(y0 + (y1 - y0) * i / 8)), cx + int(round(x0 + (x1 - x0) * i / 8))] = True
    if split:
        n[top + 5:top + 8, cx + 1:cx + 4] = True
    alight(c, n & c.a, np.where(n & move(n, 0, 1) & move(n, 0, -1), 3, 2))


def straw_cart():
    """The miners' own, scrubbed for the day: they have never pushed anything so slowly."""
    c, yy, xx = canvas(54, 46)
    g, bed = 40, 28
    c.map(8, bed - 6, NEST[4:9], STRAW)
    level(c, 7, bed, 37, bed + 2, 4, 3); level(c, 7, bed + 3, 37, bed + 4, 3, 5)
    for x in (7, 35):
        upright(c, x, bed - 3, x + 2, bed + 5, 4 - x // 20); nail(c, x + 1, bed)
    for i, t in enumerate((4, 2)):
        c.line(37, bed + 2 + i, 47, bed - 1 + i, C(O, t))
    c.rect(46, bed - 2, 48, bed - 2, C(O, 5)); c.rect(39, bed + 4, 40, g, C(O, 2)); c.rect(39, bed + 4, 39, g, C(O, 4))
    wheel(c, 21, g - 6, 6.2, 4)
    ink(c)
    return done(c, 24)


# ------------------------------------------------------------------ all of them

def pieces():
    beats = lambda draw, **k: ([draw(b, **k)[0] for b in range(4)], draw(0, **k)[1])
    p = dict(egg=beats(egg), egg_nest=beats(egg, nest=True), egg_straw=egg(nest=True, shelled=False), egg_basket=beats(basket_iron), egg_tapped=beats(basket_iron, state='tapped'), egg_split=beats(basket_iron, state='split'),
             egg_open=basket_iron(state='open'), egg_open_front=basket_iron(state='open', front=True), cart_straw=straw_cart())
    return p
