"""The dark's effects: the necromancer's bolts and what they raise, poison, the rogue's smoke, two bites, a roar's fear, a
strength that leaves, the wild rose's last bloom. See spells.py for how a family is shown and packed.

A shape is cut fine (`cut`), then kept where it fills enough of a pixel: clean edges at any angle. Every motion is a function
of `t`, from 0 to 1.
"""
from math import cos, pi, sin
import numpy as np
from PIL import Image, ImageDraw
from kit import C, Cel, INK, grow, move

FINE = 6  # points a side of a pixel


def cut(cel, pts, keep=.5):
    """A polygon's pixels."""
    im = Image.new('L', (cel.w * FINE, cel.h * FINE))
    ImageDraw.Draw(im).polygon([(x * FINE, y * FINE) for x, y in pts], fill=1)
    return np.asarray(im).reshape(cel.h, FINE, cel.w, FINE).mean((1, 3)) >= keep


def ribbon(cel, spine, wide, keep=.45, across=(-1, 1)):
    """A stroke along `spine`, `wide(u)` px across at u (0 to 1) of its way; `across`: from which side of it to which (going
    up, -1 is its left edge and 1 its right one)."""
    p = np.array(spine, float)
    d = np.gradient(p, axis=0)
    n = np.stack([-d[:, 1], d[:, 0]], 1) / (np.hypot(d[:, 0], d[:, 1])[:, None] + 1e-9)
    r = np.array([max(0, wide(u)) for u in np.linspace(0, 1, len(p))])[:, None] / 2
    return cut(cel, [*(p + n * r * across[1]), *(p + n * r * across[0])[::-1]], keep)


def disc(cel, x, y, rx, ry=None):
    return ((np.arange(cel.w)[None, :] + .5 - x) / max(rx, .01)) ** 2 + ((np.arange(cel.h)[:, None] + .5 - y) / max(ry or rx, .01)) ** 2 <= 1


def far(cel, x, y):
    return np.hypot(np.arange(cel.w)[None, :] + .5 - x, np.arange(cel.h)[:, None] + .5 - y)


def out(t, k=2):
    """Fast, then slow: what is thrown."""
    return 1 - (1 - t) ** k


def rim(mask, dx, dy):
    """The pixels of `mask` on its edge toward (dx, dy)."""
    return mask & ~move(mask, -dx, -dy)


def thin(mask):
    """`mask` less its outer pixels."""
    return mask & move(mask, 1, 0) & move(mask, -1, 0) & move(mask, 0, 1) & move(mask, 0, -1)


def swept(cel):
    """No lone pixel left."""
    a = cel.a
    near = np.zeros_like(a)
    for dx in (-1, 0, 1):
        for dy in (-1, 0, 1):
            if dx or dy:
                near |= move(a, dx, dy)
    cel.c = np.where(near, cel.c, -1)


def strip(w, h, n, draw, lined=0, line=INK, **facts):
    """`draw(cel, i, t)` lays frame i of n; the first `lined` get the line round them. Nothing is cut by its frame."""
    frames = []
    for i in range(n):
        cel = Cel(w, h)
        draw(cel, i, i / (n if facts.get('loop') else n - 1))
        swept(cel)
        if i < lined:
            cel.outline(line)
        cuts = [side for side, on in zip(('up', 'down', 'left', 'right'), (cel.a[0], cel.a[-1], cel.a[:, 0], cel.a[:, -1])) if on.sum() > 3]
        if cuts:
            print(draw.__name__, i, 'is cut by its frame:', *cuts)
        if cel.a.any():
            frames.append(cel)
    return {'frames': frames, **facts}


def broken(cel, seeds, how, tall=1):
    """What is drawn breaks into the parts nearest each of `seeds` (`tall`: longer than wide), and each goes its own way:
    `how(k)` gives (dx, dy, how wide and how high it still is, how far it has turned)."""
    was, cel.c = cel.c, np.full_like(cel.c, -1)
    px, py = np.arange(cel.w)[None, :] + .5, np.arange(cel.h)[:, None] + .5
    part = np.argmin([np.hypot((px - x) * tall, py - y) for x, y in seeds], axis=0)
    for k, (x, y) in enumerate(seeds):
        dx, dy, wide, high, turn = how(k)
        if min(wide, high) > .06:
            ex, ey = px - x - dx, py - y - dy
            fx = np.floor((ex * cos(turn) + ey * sin(turn)) / wide + x).astype(int)
            fy = np.floor((ey * cos(turn) - ex * sin(turn)) / high + y).astype(int)
            inside = (fx >= 0) & (fx < cel.w) & (fy >= 0) & (fy < cel.h)
            fx, fy = np.clip(fx, 0, cel.w - 1), np.clip(fy, 0, cel.h - 1)
            cel.c = np.where(inside & (part[fy, fx] == k) & (was[fy, fx] >= 0), was[fy, fx], cel.c)


def curl(x, y, a, long, turn, late=1.6, n=36):
    """The way of a rag of smoke: it leaves (x, y) toward `a` and rolls up on itself by `turn`, the later the more `late`."""
    u = np.linspace(0, 1, n)
    head = a + turn * u ** late
    step = long / n * (1.4 - .9 * u)
    return np.stack([x + np.cumsum(step * np.cos(head)), y + np.cumsum(step * np.sin(head))], 1)


def rag(cel, way, wide, dark, body, light):
    """A rag along `way`: its light to the upper left, its dark to the lower right; thick where it starts to roll."""
    m = ribbon(cel, way, lambda v: wide * min(1, .25 + 2.2 * v) * (1 - v ** 2.4) ** .8)
    cel.fill(m, *body)
    cel.fill(rim(m, 1, 1), *dark)
    cel.fill(rim(m, -1, -1), *light)


def wisps(cel, many, s, up, *tones):
    """What hangs on in the air and goes up in it by `up`, waving, at `s` of its life: each of `many` its middle (x, y), its
    wave, how long, how thick, how late. `tones`: its body, its light, its dark (this one may be left out)."""
    for x, y, a, long, wide, late in many:
        u = max(0, s - late)
        v = np.linspace(0, 1, 20)
        way = np.stack([x + (x - cel.w / 2) * .3 * u + 2.4 * np.sin(a + 5 * v + 4 * u) * (.4 + v), y + long / 2 - up * u - long * v], 1)
        m = ribbon(cel, way, lambda b: wide * (1 - u) ** .7 * sin(pi * (.08 + .92 * b) ** .7) ** .8)
        for tone, side in zip(tones, (0, -1, 1)):
            cel.fill(rim(m, side, 0) if side else m, *tone)


def dark_ring(cel, i, t):
    """Two arms of darkness that chase each other round a slit of light, their rags behind."""
    x, y = 12, 9.5
    u = np.linspace(0, 1, 16)
    for k, (side, long, wide) in enumerate(((-4, 10, 5.4), (4, 9, 5.4), (0, 13, 5))):
        sway = np.sin(2 * pi * (u * .8 - t) + k * 2.2) * 2.2 * u
        rag = ribbon(cel, np.stack([x + side * (1 - .5 * u) + sway, y + 2 + long * u], 1), lambda a: wide * (1 - a) ** .8)
        cel.fill(rag, 'gloom', 0)
        cel.fill(rim(rag, -1, 0), 'umbra', 1)
    for k in (0, 1):
        a = pi * t + k * pi
        way = np.linspace(0, 1.2 * pi, 24)
        arm = ribbon(cel, np.stack([x + (3.6 + 1.2 * way) * np.cos(a + way), y + (3.6 + 1.2 * way) * np.sin(a + way)], 1), lambda v: 5 * sin(pi * min(1, .2 + .8 * v)) ** .8)
        cel.fill(arm, 'gloom', 0)
        cel.fill(rim(arm, 0, -1) | rim(arm, -1, 0), 'umbra', 1)
    d = far(cel, x, y)
    cel.fill(cel.a & (d < 4.2), 'umbra', 1)
    cel.fill(np.abs(np.arange(24)[None, :] + .5 - x) * 1.25 + np.abs(np.arange(24)[:, None] + .5 - y) < 3.6, 'umbra', 2)
    cel.fill(np.abs(np.arange(24)[None, :] + .5 - x) * 1.4 + np.abs(np.arange(24)[:, None] + .5 - y) < 2.7, 'umbra', 4)


def blood_ring(cel, i, t):
    """Blood in flight: two strands, one twice the other, whip round an empty heart, and drops tear off behind them."""
    x, y, w = 12, 10, 2 * pi * t
    for dx, late, r in ((-4, 0, 1.9), (3.6, .3, 1.5), (0, .62, 1.7)):
        v = (t + late) % 1
        cel.fill(disc(cel, x + dx * (1 - .4 * v), y + 7 + 5.4 * v, r * (1 - .4 * v) * .8, r * (1 - .4 * v) * 1.2), 'red', 1)
    u = np.linspace(0, 1, 30)
    for late, sweep, r, wide in ((1.05 * pi, .7 * pi, 5, 4), (0, 1.12 * pi, 5.4, 6)):
        turn = w + late - sweep * u
        near = r + .5 * np.sin(2 * w + 3 * u + late) + 2.2 * u ** 1.6
        way = np.stack([x + near * np.cos(turn), y + near * np.sin(turn) + 1.2 * u ** 2], 1)
        lash = ribbon(cel, way, lambda v: wide * (1 - v) ** .9 * (1 + .14 * sin(w + 6 * v)) * min(1, .4 + 4.5 * v))
        cel.fill(lash, 'red', 1)
        cel.fill(thin(lash) & move(lash, -1, -1), 'red', 2)
        if wide > 5:
            cel.fill(disc(cel, way[5][0] - .9, way[5][1] - 1, 1.1, .8) & lash, 'red', 4)


def thorn(cel, x, y, tip_x, tip_y, base, hot):
    """A thorn of darkness, from the ground at (x, y): a face lit violet, a ridge, a black one."""
    u = np.linspace(0, 1, 20)
    way = np.stack([x + (tip_x - x) * u ** 1.6, y + (tip_y - y) * u], 1)

    def wide(v):
        return base * (1 - v) ** .85
    cel.fill(ribbon(cel, way, wide), 'gloom', 0)
    cel.fill(ribbon(cel, way, wide, across=(-1, -.15)), 'umbra', 1 if hot > 1 else 0)
    cel.fill(ribbon(cel, way, wide, .5, (-1, -.6)), 'umbra', min(3, hot))


THORNS = ((10, 42, 4, 24, 6), (24, 42, 30.5, 21, 6.5), (17, 43, 19.5, 4, 11), (12.5, 43.5, 9, 34, 4.5), (22, 43.5, 24.5, 32, 4.5))  # foot, tip, base
SHREDS = ((17.5, 26, 1.2, 19, 5.4, 0), (9, 32, 2.6, 13, 4.4, .06), (26, 30, .4, 14, 4.6, .03), (19, 16, 3.4, 12, 3.6, .1), (13, 39, 5, 11, 3.8, .14), (23, 40, 1.8, 10, 3.6, .1))  # see wisps


def dark_spike(cel, i, t):
    """The ground lets a thorn of darkness through, and four more at its foot; they sink, and it hangs on in black wisps."""
    high = (.8, 1.03, 1, .86, .5, .2, 0, 0, 0)[i]
    hot = (4, 3, 2, 1, 1, 1)[min(i, 5)]
    if i < 6:
        cel.fill(disc(cel, 17, 43, (13, 14.6, 12, 10, 8, 5)[i], (3, 3.2, 2.6, 2.2, 1.8, 1.2)[i]), 'umbra', (3, 2, 1, 1, 0, 0)[i])
    if i > 2:
        wisps(cel, SHREDS, (i - 2) / 6, 13, ('gloom', 0), ('umbra', 1))
    if high:
        for x, y, tx, ty, base in THORNS:
            k = high if base > 10 else high ** 2 * (.8 if i == 0 else 1)
            thorn(cel, x, y, x + (tx - x) * k, y + (ty - y) * k, base * min(1, .4 + high), hot)
    if i in (0, 1):
        for a, b in ((-12, -6), (-9, -13), (10, -10), (13, -4)):
            k = (.6, 1.1)[i]
            cel.fill(cut(cel, [(17 + a * k - 1.4, 42 + b * k), (17 + a * k, 42 + b * k - 2.4), (17 + a * k + 1.2, 42 + b * k + 1)]), 'gloom', 0)


SKULL = [
    '.......oooooo.......',
    '.....oohhhllcoo.....',
    '...oohhhhlllclmoo...',
    '..ohhhhhlllcllllmo..',
    '..ohhhhllllcclllmdo.',
    '.ohhhlllllllcllllmdo',
    '.ohhllllllllccllmmdo',
    '.ohmmmmlllmmmcmmlmdo',
    '.ohm####ll#####mlmdo',
    '.oh#####ll######lmdo',
    '.oh#####ll######lmdo',
    '.o#####llll######mdo',
    '.ohl##ll#lll####hldo',
    '..ohhhl###llhhhhlmo.',
    '...ooml##llllmdoo...',
    '.....omllllllmo.....',
    '.....oh#h#l#lmo.....',
    '.....oh#h#l#.#o.....',
    '......o.o.o.........']
JAW = [
    '..............ooo...',
    '.............olmdo..',
    '....oo.......olmdo..',
    '...olo#h#l#.olmdo...',
    '...olllh#hlllmdo....',
    '....ooll#lllmdo.....',
    '......oooooooo......']


TONGUES = ((9, 0), (12.4, .16), (15.6, .02), (18.8, .2), (21.8, .05), (24.8, .13), (27.6, 0))  # across, how late it goes
VEILS = ((10, 22, .5, 13, 4.6, .04), (15, 18, .9, 21, 5.4, 0), (20.4, 23, .2, 16, 5, .02), (25.4, 17, .8, 15, 4.8, .06))  # see wisps


def poison_skull(cel, i, t):
    """A skull of green vapour: it goes up through them, hangs before their face, tears in strips and is smoke."""
    if i > 5:
        return wisps(cel, VEILS, (i - 5) / 5, 8, ('gel', 4), ('gel', 5), ('gel', 2))
    key = {'o': C('gel', 0), 'h': C('gel', 5), 'l': C('gel', 4), 'm': C('gel', 3), 'd': C('gel', 2), '#': C('bog', 0), 'c': C('bog', 0) if i < 4 else C('gel', 4)}  # c: its crack
    y = (22, 12, 9, 8, 8, 8)[i]
    for k, (side, foot, wide) in enumerate(((-5, 47, 4.6), (4.5, 46, 4))):
        top, u = y + 20, np.linspace(0, 1, 20)
        sway = np.sin(2 * pi * (u * .8 - t * 1.6) + k * 2.6) * 2.4 * u
        tail = ribbon(cel, np.stack([18 + side * (1 - .3 * u) + sway, top + (foot - top) * u], 1), lambda a: wide * (1 - 1.5 * t) * (1 - a) ** .7)
        cel.fill(tail, 'gel', 1)
        cel.fill(rim(tail, -1, 0), 'gel', 4)
    cel.map(8, y + 16 + min(i, 3), JAW, key)
    cel.map(8, y, SKULL, key)
    if i < 4:
        return
    was, cel.c = cel.c, np.full_like(cel.c, -1)
    low = y + 25
    for x, late in TONGUES:
        u = max(0, (i - 3) / 6.4 - late * .6) * 1.12
        half = 2.1 * (1 - u) ** 1.05
        for j in range(cel.h):
            src = int(low - (low - j - 9 * u) / (1 + .25 * u))  # drawn out upward
            if 0 <= src < cel.h and j < low - 9 * u - 4 * (x % 3) * u:
                end = min(1, (j - (y - 9 * u)) / 5 + .4) if j < y + 4 else 1
                sway = 2.6 * u ** .6 * sin(j / 3.8 + .55 * x + 4 * u)
                for px in range(cel.w):
                    from_ = int(px - sway)
                    if abs(px + .5 - x - sway) < half * max(0, end) and 0 <= from_ < cel.w and was[src, from_] >= 0:
                        cel.c[j, px] = was[src, from_]


def cloud(cel, puffs, tones, eaten=0, heart=None):
    """A cloud of `puffs` (x, y, r), laid from its top down, lit from the upper left: `tones` its dark, its body, its light, its
    crown (codes). `eaten`, 0 to 1 and more: each is hollowed from the side of the `heart` (x, y) till a torn rim is left."""
    puffs = sorted(puffs, key=lambda p: p[1])
    whole = [disc(cel, x, y, r) for x, y, r in puffs]
    hollow = np.zeros((cel.h, cel.w), bool)
    for m in whole:
        cel.c = np.where(m, tones[0], cel.c)
    for (x, y, r), m in zip(puffs, whole):
        cel.c = np.where(m, tones[0], cel.c)
        cel.c = np.where(m & disc(cel, x - .22 * r, y - .26 * r, r), tones[1], cel.c)
        cel.c = np.where(m & disc(cel, x - .2 * r, y - .2 * r, r * .9) & ~disc(cel, x + .34 * r, y + .42 * r, r * 1.02), tones[2], cel.c)
        if tones[3]:
            cel.c = np.where(m & ~disc(cel, x + .16 * r, y + .24 * r, r * 1.08) & ~rim(m, -1, -1), tones[3], cel.c)
        if eaten:
            away = max(1, np.hypot(x - heart[0], y - heart[1]))
            hollow |= disc(cel, x - .62 * r * (x - heart[0]) / away + .5, y - .62 * r * (y - heart[1]) / away + .5, eaten * r)
    cel.c = np.where(hollow, -1, cel.c)


GAS = ((-7, -11, 4.8), (4.4, -12.4, 5.4), (12.6, -8.4, 4.6), (-14, -7.4, 4.2), (-17, -2.6, 3), (16.6, -3.4, 3.4), (9.6, -4, 4.8), (-10, -3.6, 4.8), (-2.6, -4, 5.4), (3.6, -7, 4.8))  # from the middle, over the ground, r
SCROLLS = ((5, -7, -.55, 19, -4.9, 4.8), (-4.6, -6.4, 3.6, 16, 4.9, 4), (-8.4, -3, pi, 24, 5, 5.8), (9, -2.2, 0, 22, -5.1, 5.4), (-1.6, -.6, -.1, 13, -4.8, 3.4))  # where each starts, toward, how long, its roll, how thick

def poison_gas(cel, i, t):
    """A low cloud of gas: it rolls outward from round their feet, hollows from its heart, and thins to a few scrolls."""
    if i < 4:
        wide, high, grown = (.8, 1, 1.06, 1.1)[i], (.8, 1.02, 1, .96)[i], (.86, 1.12, 1.08, 1)[i]
        puffs = [(24 + x * wide, 32.4 + y * high, r * grown) for x, y, r in (GAS if i < 2 else GAS[:-1])]
        cloud(cel, puffs, (C('gel', 2), C('gel', 4), C('gel', 5), 0), (0, 0, .56, .74)[i], (24, 26))
    else:
        s = (i - 4) / 5
        for x, y, a, long, turn, wide in SCROLLS:
            rag(cel, curl(24 + x * (1 + .5 * s), 32 + y - 3 * s, a, long * (.86 + .18 * s), turn * (.86 + .26 * s)), wide * (1 - s) ** .8, ('gel', 2), ('gel', 4), ('gel', 5))


LOBES = ((2.35, 9, 5), (.7, 9.5, 5), (1.5, 8, 6), (-.1, 11.5, 6.4), (3.2, 11.5, 6.8), (-.85, 10.5, 5.2), (3.95, 10, 5), (-1.7, 8.5, 7.6), (.9, 3, 5.6))  # toward, how far, r: the back ones first
BURST = ((-13, -2, 3.6), (12.6, -4, 3.2), (-4, 10, 3.8), (1, -12, 4.4), (-9, 4.5, 5.2), (9.5, 3.5, 5.8), (3, 8.5, 5), (-6.5, -7, 6), (7.5, -7.5, 4.8), (.4, -4.4, 5.4), (-1, 3, 6.6))  # its first frame: x, y, r
RAGS = ((-9, -5, -2.5, 23, 4.9, 5), (0, -8.5, -1.9, 18, 4.7, 4.4), (9.5, -3, -.4, 21, -4.9, 4.8), (8, 7, .5, 21, -4.8, 4.8), (-8, 8, 2.7, 22, -4.9, 4.6))  # what is left of it: where each starts, toward, how long, its roll, how thick

def smoke_vanish(cel, i, t):
    """Where they stood: a burst of smoke that opens from its heart, and rags of it that curl away."""
    x, y = 24, 26 - 3 * t * t
    if i < 2:
        apart = (1, 1.2)[i]
        cloud(cel, [(x + px * apart, y + py * apart, r * apart) for px, py, r in BURST], (C('shroud', 3), C('soot', 4), C('soot', 5), C('lilac', 4)))
    elif i < 5:
        apart, grown = (1.32, 1.4, 1.45)[i - 2], (1.14, 1.04, .94)[i - 2]
        puffs = [(x + px * apart, y + py * apart, r * grown) for px, py, r in BURST[:-2]]
        cloud(cel, puffs, (C('shroud', 2), C('soot', 3), C('soot', 4), 0), (.6, .76, .88)[i - 2], (x, y))
    else:
        s = (i - 5) / 4
        for px, py, a, long, turn, wide in RAGS:
            rag(cel, curl(x + px * (1 + .16 * s), y + py * (1 + .16 * s), a, long * (.86 + .2 * s), turn * (.86 + .26 * s)), wide * .92 * (1 - s) ** .8, ('shroud', 2), ('soot', 3), ('soot', 4))


def fang(cel, x, y, tip_x, tip_y, base, bow=0):
    """A tooth, its root at (x, y): lit on its left, shaded on its right; `bow`, how far its middle swells aside."""
    u = np.linspace(0, 1, 18)
    way = np.stack([x + (tip_x - x) * u + bow * np.sin(pi * u), y + (tip_y - y) * u], 1)

    def wide(v):
        return base * (1 - v ** 1.35) ** .95
    down = tip_y > y
    whole = ribbon(cel, way, wide, .4)
    cel.fill(grow(whole), 'ink', 0)
    cel.fill(whole, 'ivory', 3)
    cel.fill(ribbon(cel, way, wide, .5, (-1, -.3) if down else (.3, 1)) & whole, 'ivory', 1)
    cel.fill(ribbon(cel, way, wide, .5, (.25, 1) if down else (-1, -.25)) & whole, 'ivory', 4)


FANG = [
    '..####...',
    '.#ddkk#..',
    '#lmmdkk#.',
    '#hllmdk#.',
    '#hhllmd#.',
    '#hhllmd#.',
    '#hhllmd#.',
    '.#hhlmd#.',
    '.#hhlmd#.',
    '.#hhlmmd#',
    '..#hhlmd#',
    '..#hhlmd#',
    '...#hlmd#',
    '...#hhmd#',
    '....#hmd#',
    '....#hlm#',
    '.....#hm#',
    '.....#hm#',
    '......#h#',
    '......#h#',
    '.......#.']  # the left one: its back swells outward, its point leans in
OTHER = [
    '...####..',
    '..#ddkk#.',
    '.#lmmdkk#',
    '.#hllmdk#',
    '.#hhllmd#',
    '.#hhllmd#',
    '.#hhllmd#',
    '.#hhlmd#.',
    '.#hhlmd#.',
    '#hhllmd#.',
    '#hhlmd#..',
    '#hhlmd#..',
    '#hlmd#...',
    '#hlmd#...',
    '#hmd#....',
    '#hmd#....',
    '#hd#.....',
    '#hd#.....',
    '#h#......',
    '#h#......',
    '.#.......']


def vampiric_bite(cel, i, t):
    """Two fangs sink in from above, two red points open, and what they drew flies back to the one who bit."""
    flesh = 27
    if i < 4:
        key = {'#': INK, 'h': C('ivory', 4), 'l': C('ivory', 3), 'm': C('ivory', 2), 'd': C('ivory', 1), 'k': C('ivory', 0)}
        if i == 3:  # drawn out, the light on their backs is all that is left
            key = {'#': -1, 'h': C('ivory', 3), 'l': C('ivory', 2), 'm': -1, 'd': -1, 'k': -1}
        y = flesh - 20 + (0, 5, 5, 0)[i]
        for x, rows in ((11, FANG), (24, OTHER)):
            cel.map(x, y, rows[:flesh + (1, 0, 0, 0)[i] - y], key)
    if 0 < i < 7:
        r = (0, 1.5, 1.9, 1.8, 1.5, 1.3, 1)[i]
        for x in (18.5, 25.5):
            hole = disc(cel, x, flesh, r, r * .8) | ribbon(cel, np.linspace((x, flesh), (x, flesh + (0, 1, 3, 4, 3, 2, 1)[i]), 8), lambda v: 1.5 * (1 - v ** 3))
            cel.fill(grow(hole), 'wine', 0)
            cel.fill(hole, 'red', 1)
            cel.fill(disc(cel, x - .2, flesh - .3, r * .7, r * .5), 'red', 3 if i < 4 else 2)
    if i > 2:
        for (x, y), (bx, by), (tx, ty), late, wide in (((25, 27), (24, 0), (4, 11), .13, 3.8), ((19, 27), (11, 7), (4, 19), 0, 4.4)):
            head = (i - 2 - late * 4) / 6

            def on(u):
                return np.stack([(1 - u) ** 2 * x + 2 * u * (1 - u) * bx + u * u * tx, (1 - u) ** 2 * y + 2 * u * (1 - u) * by + u * u * ty], -1)
            whole = np.zeros((cel.h, cel.w), bool)
            if .05 < head < 1.05:
                u = np.linspace(max(0, head - .36), min(1, head), 22)[::-1]
                whole |= ribbon(cel, on(u), lambda v: wide * (1 - .5 * head) * (1 - v) ** .8 * min(1, .55 + 4 * v))
            for back, r in ((.46, 1.7), (.6, 1.3)):
                if 0 < head - back < 1:
                    whole |= disc(cel, *on(np.array(head - back)), r * (1 - .3 * head))
            cel.fill(grow(whole), 'wine', 0)
            cel.fill(whole, 'red', 1)
            cel.fill(whole & move(whole, 0, 1) & move(whole, 1, 0) | thin(whole), 'red', 2)


UPPER = ((-16.4, 6, 4.4), (15.6, 5, 4.2), (-3.8, 4.6, 2.8), (-.2, 5.6, 3), (-9.4, 15, 5.8), (8.6, 14, 5.6))  # x, how long, how wide at its root: two long ones, small ones, gaps
LOWER = ((-12.6, 6, 4.4), (12.8, 7, 4.6), (-1.6, 4.4, 2.8), (2, 5.2, 3), (-6, 11.5, 5), (6.4, 12.5, 5.2))


def row(cel, up, y0, gone, shut=False):
    """A row of a wolf's teeth, the upper one (1) or the lower one (-1), on a thin torn line of gum, open at its ends.
    `gone`: only the light on its two long ones is left; `shut`: the small ones in the middle are hidden behind the others."""
    def gum(x):
        return y0 + up * (x / 18) ** 2 * 1.6
    if gone:
        for x, long, base in (UPPER if up > 0 else LOWER):
            if long > 8:
                cel.fill(ribbon(cel, np.linspace((20 + x, gum(x) + up * 2), (20 + x * .95, gum(x) + up * long), 12), lambda v: .34 * base * sin(pi * v ** .6)), 'ivory', 3)
        return
    for a, b in ((-19, -11), (-10, 1.6), (4.6, 13), (13.8, 18)) if up > 0 else ((-15.6, -8), (-7.4, 3.4), (4.4, 15.6)):
        cel.fill(ribbon(cel, [(20 + x, gum(x) - up * .6) for x in np.linspace(a, b, 12)], lambda v: 3.4 * sin(pi * v) ** .3), 'wine', 0)
        cel.fill(ribbon(cel, [(20 + x, gum(x) - up * .9) for x in np.linspace(a + 1, b - 1, 12)], lambda v: 1.2), 'wine', 2)
    for x, long, base in (UPPER if up > 0 else LOWER):
        if shut and abs(x) < 5:
            continue
        fang(cel, 20 + x, gum(x) + up * .4, 20 + x * .95, gum(x) + up * long, base, .05 * x if long > 8 else 0)


GASHES = ((8, 8.5, 11), (18, 10, 9), (27.5, 8, 10.5), (12.5, 21, 8.5), (23, 20, 11))  # where each starts, how long


def bite(cel, i, t):
    """A wolf's jaws, no wolf: two rows of teeth snap shut, come apart, and leave five short gashes."""
    if i > 2:
        k = 1 - ((i - 3) / 5) ** 1.6
        for x, y, long in GASHES:
            v = np.linspace((1 - k) * .5, 1, 14) * long
            gash = ribbon(cel, np.stack([x + .42 * v + .012 * v * v, y + v], 1), lambda b: 2.5 * k ** .6 * sin(pi * b ** .8) ** .8)
            cel.fill(gash | move(gash, 1, 0) | move(gash, 0, 1), 'wine', 0)
            cel.fill(gash, 'red', 2 if i < 6 else 1)
            cel.fill(rim(gash, 1, 0), 'red', 3 if i < 6 else 2)
    if i < 5:
        open_ = (14, 6.4, 7, 10, 13.5)[i]
        row(cel, -1, 19 + open_, i > 3, 0 < i < 4)
        if 0 < i < 4:
            cel.shade(cel.a, -1)
        row(cel, 1, 19 - open_, i > 3, 0 < i < 4)
    cel.c = move(cel.c, 1, 1, -1)


def fear(cel, i, t):
    """What a roar does: a hollow dark shape howls over them, the air shudders, it breaks."""
    big = (.84, .95, .94)[min(i, 2)]
    x, y = 24, 24.5

    def at(px, py):
        return x + px * big, y + py * big
    cel.fill(cut(cel, [at(*p) for p in ((-2, -20), (3, -18), (7, -15), (10, -9), (10, -2), (8, 5), (6, 11), (3, 16), (-1, 17), (-5, 14), (-8, 7), (-10, 0), (-10, -8), (-7, -15))]), 'gloom', 0)
    for a, long in ((-2.6, 21), (-2.2, 23), (-1.75, 25), (-1.3, 24), (-.9, 23), (-.5, 20), (.9, 21), (1.35, 24), (1.8, 25), (2.3, 21)):
        way = [at(long * v * cos(a) * .8 + 2 * sin(6 * v + a), long * v * sin(a)) for v in np.linspace(.3, 1, 12)]
        cel.fill(ribbon(cel, way, lambda v: 7 * (1 - v)), 'gloom', 0)
    body = cel.a
    cel.fill(rim(body, -1, 0) | rim(body, 0, -1), 'umbra', 1)
    eyes = cut(cel, [at(*p) for p in ((-7, -7), (-2, -4), (-2, -1), (-5, 0), (-8, -3))]) | cut(cel, [at(*p) for p in ((7, -7), (2, -4), (2, -1), (5, 0), (8, -3))])
    hollow = eyes | disc(cel, x, y + 8 * big, 3.4 * big, 5.6 * big)
    cel.c = np.where(hollow, -1, cel.c)
    cel.fill(grow(hollow) & cel.a, 'umbra', 2 if i < 3 else 1)
    if i > 1:
        s = (i - 2) / 6
        seeds = ((17, 9), (30, 8), (14, 23), (33, 24), (20, 37), (29, 38))
        go = ((-9, -1), (8, -2), (-9, 3), (9, 1), (-5, 4), (6, 3))
        broken(cel, seeds, lambda k: (go[k][0] * (.35 + .8 * out(s)), go[k][1] * (.5 + 1.2 * s) + 4 * s * s, 1 - s ** 1.3, 1 - .9 * s ** 1.5, (-.5, .6, .4, -.5, .7, -.8)[k] * s))
    for k in range(3):
        r = 12 + 5 * k + 8 * t
        if r < 22.4 and i > k - 1:
            for side in (0, pi):
                a = np.linspace(side - .75, side + .75, 40)
                near = r + 1.1 * np.sin(a * 13 + 2.4 * i)
                cel.fill(ribbon(cel, np.stack([24 + near * np.cos(a), 22 + near * np.sin(a) * 1.05], 1), lambda v: (3 - k * .5) * (1 - t) ** .5 * sin(pi * v) ** .5), 'umbra', 3 if k < 1 else 2)


RING = ((3.85, 3.02, .1, .9), (2.94, 2.42, 0, -.7), (2.34, 1.98, .16, .8), (1.9, 1.24, .04, -.5), (1.16, .62, .13, .7), (.54, -.62, .06, -.8))  # from and to round the ring, how late, how it tips


def debuff(cel, i, t):
    """The ring of their strength, thin, round their chest: it cracks in six, and the pieces sink and go out at their feet."""
    for a0, a1, late, tip in RING:
        u = max(0, (t - .12 - late) / .8)
        a = np.linspace(a0, a1, 10)
        ring = np.stack([20 + 15.5 * np.cos(a), 22 + 6 * np.sin(a)], 1)
        mid = ring.mean(0)
        away = np.array([mid[0] - 20, 0]) / 15.5
        lean = tip * out(u) * 1.1
        turned = (ring - mid) * (1 - .15 * u) @ np.array([[cos(lean), sin(lean)], [-sin(lean), cos(lean)]]) + mid
        turned += away * (1.2 * (i > 0) + .3 * u) + (0, -1.5 * (i == 1) + (38 - mid[1]) * min(1, u ** 1.7))
        thick = 2 + max(0, sin(a.mean()))
        piece = ribbon(cel, turned, lambda v: thick * (1.7 if i > 2 else 1) * (1 - .3 * u - .35 * u ** 5) * (1.15 - min(1, 5 * u) * (.9 * (1 - v) if tip > 0 else .9 * v) ** 1.3))
        if u < 1:
            old = 0 if i < 2 else 1 if u < .4 else 2 if u < .7 else 3
            cel.fill(piece, *(('red', 2), ('madder', 2), ('madder', 2), ('wine', 2))[old])
            cel.fill(rim(piece, 0, -1), *(('red', 4), ('madder', 4), ('madder', 3), ('madder', 3))[old])
            if i > 2:
                cel.fill(rim(piece, 0, 1), 'wine', 0)


def petal(cel, x, y, a, long, wide):
    """One petal of a wild rose, its root at (x, y), toward `a`: dark at its root, notched at its edge."""
    c, s = cos(a), sin(a)
    shape = ((0, -.1), (.3, -.36), (.66, -.5), (.92, -.38), (1, -.17), (.9, 0), (1, .17), (.92, .38), (.66, .5), (.3, .36), (0, .1))

    def laid(grown, shift=0):
        return cut(cel, [(x + (shift + u * grown) * long * c - v * grown * wide * s, y + (shift + u * grown) * long * s + v * grown * wide * c) for u, v in shape])
    m = laid(1)
    cel.fill(grow(m), 'wine', 0)
    cel.fill(m, 'wine', 3)
    if long > 5:
        cel.fill(m & move(m, 1, 1), 'wine', 4)
        cel.fill(rim(m, 1, 1), 'wine', 2)
        cel.fill(m & (far(cel, x, y) < long * .42), 'wine', 2)
    cel.fill(rim(m, -1, -1), 'petal', 3)


THROWN = ((-1.5, 18, 9, 2.2), (-.8, 21, 7, 3), (-.15, 17, 9, -2.4), (.5, 17, 7, 2.6), (1.15, 14, 8, -3), (1.95, 14, 7, 2.2), (2.6, 17, 9, -2.6), (3.3, 17, 7, 3), (3.95, 19, 9, -2.2), (4.4, 12, 6, 3))  # toward, how far, how long, its spin


def rose_burst(cel, i, t):
    """A wild rose opens at a stroke, thorns and all, and its petals are thrown."""
    x, y = 24, 24
    if i < 3:
        u = np.linspace(0, 1, 24)
        for a, bend, long in ((2.75, 1.5, 24), (-.55, 1.3, 25), (.75, -1.3, 23), (-2.25, -1.2, 23), (1.7, 1.2, 20)):
            k = (.72, .95, .95, .95)[i]
            turn = a + bend * u ** 1.4
            way = np.stack([x + long * k * u * np.cos(turn), y + long * k * u * np.sin(turn)], 1)
            thick = (1, 1, .8, .5)[i]
            cane = ribbon(cel, way, lambda v: 3.6 * (1 - v) ** .45 * thick)
            for j in (11, 15, 19):
                d = way[j] - way[j - 1]
                n = np.array([-d[1], d[0]]) / np.hypot(*d) * (1 if j % 2 == j // 12 else -1)
                cane |= cut(cel, [way[j] - d * 1.7, way[j] + n * 4.4 * thick, way[j] + d * 1.7])
            cel.fill(cane, 'leaf', 1)
            cel.fill(rim(cane, -1, -1), 'leaf', 3)
    if i < 3:
        size = (9.5, 13, 13.5)[i]
        for n, (dt, ds) in enumerate(((.1, 1), (-.08, .94), (.05, 1.06), (.12, .96), (-.1, 1.04))):
            a = -pi / 2 + (n * 2 % 5) * 2 * pi / 5 + dt
            petal(cel, x + (0, 0, 2.5)[i] * cos(a), y + (0, 0, 2.5)[i] * sin(a), a, size * ds, size * ds * (1.05, 1.1, .95)[i])
        cel.fill(disc(cel, x, y, (2.8, 3.6, 3)[i]), 'wine', 1)
        for n in range(7):
            a = n * 2 * pi / 7 + .3 + i * .2
            r = (2, 3.2, 5)[i]
            cel.dot(x + r * cos(a), y + r * sin(a), C('gold', 4))
            cel.dot(x + (r - 1) * cos(a), y + (r - 1) * sin(a), C('gold', 3))
        cel.rect(x - 1, y - 1, x, y, C('gold', 2))
    if i > 1:
        s = (i - 1) / 9
        for a, off, long, spin in THROWN:
            k = out(s, 2.4)
            size = long * (1 - s ** 1.6) + .5
            px, py = x + (4 + off * k) * cos(a), y + (4 + off * k) * sin(a) * .92 + 5 * s * s
            if size > 1.6:
                petal(cel, px, py, a + spin * k * 1.6, size, size * (.35 + .65 * abs(cos(spin * k * 2.2 + a))))


SPELLS = {
    'dark_ring': strip(24, 24, 6, dark_ring, fps=18, loop=True, at=[12, 10]),
    'blood_ring': strip(24, 24, 8, blood_ring, 8, C('wine', 0), fps=18, loop=True, at=[12, 10]),
    'dark_spike': strip(34, 48, 9, dark_spike, 5, fps=18, at=[17, 31], ground=12),
    'poison_skull': strip(36, 48, 10, poison_skull, fps=15, at=[18, 32]),  # under the foe's level, which would hide its face
    'poison_gas': strip(48, 36, 10, poison_gas, 8, C('gel', 0), fps=15, at=[24, 21], ground=12),
    'smoke_vanish': strip(48, 48, 9, smoke_vanish, 8, C('shroud', 1), fps=18, at=[24, 28]),
    'vampiric_bite': strip(40, 38, 10, vampiric_bite, fps=16, at=[22, 25], way='side'),
    'bite': strip(42, 40, 8, bite, fps=16, at=[21, 20]),
    'fear': strip(48, 48, 9, fear, 3, fps=16, at=[24, 28]),
    'debuff': strip(40, 40, 9, debuff, 3, C('wine', 0), fps=16, at=[20, 25]),
    'rose_burst': strip(48, 48, 11, rose_burst, 4, fps=18, at=[24, 26]),
}
