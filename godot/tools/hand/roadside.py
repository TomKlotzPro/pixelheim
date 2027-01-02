"""What stands by a road beside somebody in trouble (wayside.json, `roadside_`): the handcart down in the mud, the same out of it, and
the mud alone; a toll's pole, up, and off its post; one blanket between two, and the one that was given them. The cart and the blanket
are the ones on their own sheets, not drawn twice. Each set is one size, so one is put in another's stead as it stands.
`python roadside.py` packs them as their own family, assets/world/roadside.png."""
import sys
from kit import *

LAND = (30, 27)  # the mud's middle


def taken(family, name):
    """A piece as it lies on its own sheet."""
    x, y, w, h = json.load(open(os.path.join(WORLD, family + '.json')))[name]['at']
    px = np.asarray(Image.open(os.path.join(WORLD, family + '.png')).convert('RGBA'))[y:y + h, x:x + w]
    codes = {tuple(rgb): i for i, rgb in reversed(list(enumerate(DAY.tolist())))}
    c = Cel(w, h)
    for j, i in zip(*np.nonzero(px[..., 3])):
        c.c[j, i] = codes[tuple(px[j, i, :3].tolist())]
    return c


def mud():
    """Churned, and wet: two ruts that go in, and none that come out."""
    c = Cel(56, 44)
    yy, xx = np.mgrid[:c.h, :c.w]
    edge = (noise(c.h, c.w, 5, 731) - .5) * .5
    far = ((xx - 27) / 24) ** 2 + ((yy - 36) / 6.2) ** 2 + edge
    c.fill(far < 1, 'soil', 1)
    c.fill(far < .8, 'soil', 2)
    c.fill((far < .8) & (noise(c.h, c.w, 3, 733, 1.2) > .62), 'soil', 3)
    for x0, x1, y in ((31, 47, 34), (29, 46, 38)):
        c.line(x0, y, x1, y, C('soil', 0))
        c.line(x0 + 1, y + 1, x1, y + 1, C('soil', 3))
    for x, y, w in ((9, 35, 5), (17, 39, 4), (24, 33, 3), (41, 36, 3)):  # the sky, low in it
        c.rect(x, y, x + w, y, C('pool', 4))
        c.rect(x + 1, y + 1, x + w - 1, y + 1, C('pool', 2))
    return c


def cart(sunk):
    c = mud()
    down = 6 if sunk else 1
    wet = c.c.copy()
    c.put(taken('things', 'handcart'), 6, 4 + down)
    if sunk:
        yy, _ = np.mgrid[:c.h, :c.w]
        c.c = np.where((yy >= 37) & (wet >= 0), wet, np.where(yy >= 38, wet, c.c))
        for x0, x1 in ((15, 28), (36, 41)):  # where it closes round the wheel, and the leg
            c.line(x0, 36, x1, 36, C('soil', 4)); c.line(x0 + 1, 37, x1 - 1, 37, C('soil', 1))
    return c


def toll(up):
    """A pole somebody has painted, on a post that was a fence's: a stone for a weight, a dish for the coins."""
    c = Cel(44, 48)
    pole = [(14, 31), (37, 6)] if up else [(5, 43), (39, 43)]
    yy, xx = np.mgrid[:c.h, :c.w]
    (ax, ay), (bx, by) = pole
    long = np.hypot(bx - ax, by - ay)
    along = ((xx - ax) * (bx - ax) + (yy - ay) * (by - ay)) / long
    off = np.abs((xx - ax) * (by - ay) - (yy - ay) * (bx - ax)) / long
    post = lambda: (c.rect(13, 24, 17, 43, C('oak', 2)), c.rect(13, 24, 14, 43, C('oak', 4)), c.rect(17, 25, 17, 43, C('oak', 1)), c.rect(12, 23, 18, 24, C('oak', 5)), c.rect(12, 25, 18, 25, C('oak', 1)))
    if up:
        post()
    on = (off < 1.6) & (along >= -5 * up) & (along <= long)
    white = (along // 5).astype(int) % 2 == 0
    c.fill(on & white, 'plaster', 4); c.fill(on & ~white, 'red', 2)
    under = on & ~move(on, 0, -1)
    c.shade(under, -2)
    c.shade(on & ~move(on, 0, 1), 0)
    if up:  # its weight, and the peg it turns on
        c.fill(ellipse(c.h, c.w, 9.5, 35.5, 4.6, 4.2), 'stone', 2); c.fill(ellipse(c.h, c.w, 8.6, 34.4, 3, 2.6), 'stone', 3); c.rect(7, 33, 8, 33, C('stone', 5))
        c.rect(14, 29, 16, 31, C('iron', 1)); c.dot(14, 29, C('iron', 4))
    else:
        post()
    c.map(20, 37, ['.aYYa.', 'bbbbbb', '.cccc.'], {'a': C('gold', 2), 'Y': C('gold', 4), 'b': C('tarnish', 4), 'c': C('tarnish', 2)}) if up else None
    return c


def blankets(two):
    c = Cel(36, 28)
    roll = taken('tents', 'bedroll')
    if two:
        other = taken('tents', 'bedroll')
        reds = [RAMP[n] for n in ('madder', 'red', 'tile', 'rust', 'copper', 'ember', 'wine')]
        other.c = np.where(np.isin(other.c // 8, reds), RAMP['woad'] * 8 + np.clip(other.c % 8, 0, 4), other.c)
        c.put(other, 4, 5)
    c.put(roll, 2, 12)
    return c


def pieces():
    out = {}
    for name, c, foot in (('roadside_cart_mud', cart(True), [27, 41]), ('roadside_cart_out', cart(False), [27, 41]), ('roadside_mud', mud(), [27, 41]),
                          ('roadside_toll', toll(True), [15, 44]), ('roadside_toll_off', toll(False), [15, 44]),
                          ('roadside_blanket', blankets(False), [17, 25]), ('roadside_blankets', blankets(True), [17, 25])):
        if 'toll' in name:
            c.outline()
        out[name] = (c, {'foot': foot})
    return out


if __name__ == '__main__':
    pack('roadside', pieces(), sys.argv[1] if len(sys.argv) > 1 else WORLD)
