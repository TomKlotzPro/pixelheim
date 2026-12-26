"""The dark's effects: the necromancer's bolts and what they raise, poison, the rogue's smoke, two bites, a roar's fear, a
strength that leaves, the wild rose's last bloom. See spells.py for how a family is shown and packed.

A shape is cut fine (`cut`), then kept where it fills enough of a pixel: clean edges at any angle. Every motion is a function
of `t`, from 0 to 1.
"""
from math import cos, pi, sin
import numpy as np
from PIL import Image, ImageDraw
from kit import C, Cel, INK, grow, move, noise, rng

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


def arc(cx, cy, rx, ry, a0, a1, n=20):
    return [(cx + rx * cos(a), cy + ry * sin(a)) for a in np.linspace(a0, a1, n)]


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


def curl(x, y, a, long, turn, n=36):
    """The way of a rag of smoke: it leaves (x, y) toward `a` and rolls up on itself by `turn`."""
    u = np.linspace(0, 1, n)
    head = a + turn * u ** 1.6
    step = long / n * (1.4 - .9 * u)
    return np.stack([x + np.cumsum(step * np.cos(head)), y + np.cumsum(step * np.sin(head))], 1)


def rag(cel, way, wide, ramp, tones):
    """A rag along `way`: its dark, its body, its light to the upper left; thick where it starts to roll."""
    m = ribbon(cel, way, lambda v: wide * min(1, .25 + 2.2 * v) * (1 - v ** 2.4) ** .8)
    cel.fill(m, ramp, tones[1])
    cel.fill(rim(m, 1, 1), ramp, tones[0])
    cel.fill(rim(m, -1, -1), ramp, tones[2])


def dark_ring(cel, i, t):
    """Two arms of darkness that chase each other round a slit of light, their rags behind."""
    x, y = 12, 8.5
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
    x, y, w = 12, 9.5, 2 * pi * t
    for k, (dx, late, r) in enumerate(((-3.6, 0, 2.3), (3.4, .27, 1.7), (.4, .5, 1.9), (4.8, .74, 1.2))):
        v = (t + late) % 1
        cel.fill(disc(cel, x + dx * (1 - .35 * v), y + 5.5 + 8 * v, r * (1 - .45 * v) * .8, r * (1 - .45 * v) * 1.25), 'red', 1)
    u = np.linspace(0, 1, 26)
    for late, sweep, r, wide in ((1.02 * pi, .62 * pi, 5.2, 4.4), (0, 1.02 * pi, 5.6, 6.2)):
        turn = w + late - sweep * u
        near = r + .7 * np.sin(2 * w + 3 * u + late) + 1.7 * u ** 2
        way = np.stack([x + near * np.cos(turn), y + near * np.sin(turn) + 1.6 * u ** 2], 1)
        lash = ribbon(cel, way, lambda v: wide * (1 - v) ** .7 * (1 + .16 * sin(w + 6 * v)) * min(1, .62 + 3 * v))
        cel.fill(lash, 'red', 1)
        cel.fill(thin(lash) & move(lash, -1, -1), 'red', 2)
        if wide > 5:
            cel.fill(disc(cel, way[3][0] - .9, way[3][1] - 1.1, 1.2, .9) & lash, 'red', 4)


def thorn(cel, x, y, tip_x, tip_y, base, hot):
    """A thorn of darkness, from the ground at (x, y): a face lit violet, a ridge, a black one."""
    u = np.linspace(0, 1, 20)
    way = np.stack([x + (tip_x - x) * u ** 1.6, y + (tip_y - y) * u], 1)

    def wide(v):
        return base * (1 - v) ** .85
    cel.fill(ribbon(cel, way, wide), 'gloom', 0)
    cel.fill(ribbon(cel, way, wide, across=(-1, -.15)), 'umbra', 1 if hot > 1 else 0)
    cel.fill(ribbon(cel, way, wide, .5, (-1, -.6)), 'umbra', min(3, hot))


THORNS = ((9, 41, 3, 23, 6), (23, 41, 29.5, 20, 6.5), (16, 42, 18.5, 3, 11), (11.5, 42.5, 8, 33, 4.5), (21, 42.5, 23.5, 31, 4.5))  # foot, tip, base


def dark_spike(cel, i, t):
    """The ground lets a thorn of darkness through, and four more at its foot; they sink, and it hangs on in black wisps."""
    high = (.8, 1.03, 1, .86, .5, .2, 0, 0, 0)[i]
    hot = (4, 3, 2, 1, 1, 1)[min(i, 5)]
    if i < 6:
        cel.fill(disc(cel, 16, 42, (13, 14.6, 12, 10, 8, 5)[i], (3, 3.2, 2.6, 2.2, 1.8, 1.2)[i]), 'umbra', (3, 2, 1, 1, 0, 0)[i])
    if i > 2:
        s = (i - 2) / 6
        for x, y, a, long, wide, late in ((16.5, 24, 1.2, 19, 5.4, 0), (8, 31, 2.6, 13, 4.4, .06), (25, 29, .4, 14, 4.6, .03), (18, 13, 3.4, 12, 3.6, .1), (12, 38, 5, 11, 3.8, .14), (22, 39, 1.8, 10, 3.6, .1)):
            u = max(0, s - late)
            v = np.linspace(0, 1, 20)
            way = np.stack([x + (x - 16) * .35 * u + 2.4 * np.sin(a + 5 * v + 4 * u) * (.4 + v), y + long / 2 - 13 * u - long * v], 1)
            wisp = ribbon(cel, way, lambda b: wide * (1 - u) ** .7 * sin(pi * (.08 + .92 * b) ** .7) ** .8)
            cel.fill(wisp, 'gloom', 0)
            cel.fill(rim(wisp, -1, 0), 'umbra', 1)
    if high:
        for x, y, tx, ty, base in THORNS:
            k = high if base > 10 else high ** 2 * (.8 if i == 0 else 1)
            thorn(cel, x, y, x + (tx - x) * k, y + (ty - y) * k, base * min(1, .4 + high), hot)
    if i in (0, 1):
        for a, b in ((-12, -6), (-9, -13), (10, -10), (13, -4)):
            k = (.6, 1.1)[i]
            cel.fill(cut(cel, [(16 + a * k - 1.4, 41 + b * k), (16 + a * k, 41 + b * k - 2.4), (16 + a * k + 1.2, 41 + b * k + 1)]), 'gloom', 0)


SKULL = [
    '.......oooooo.......',
    '.....oohhhll#oo.....',
    '...oohhhhlll#lmoo...',
    '..ohhhhhlll#llllmo..',
    '..ohhhhllll##lllmdo.',
    '.ohhhlllllll#llllmdo',
    '.ohhllllllll##llmmdo',
    '.ohmmmmlllmmm#mmlmdo',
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


def poison_skull(cel, i, t):
    """A skull of green vapour: it goes up through them, hangs clear above their head, and the air takes it apart there."""
    key = {'o': C('gel', 0), 'h': C('gel', 5), 'l': C('gel', 4), 'm': C('gel', 3), 'd': C('gel', 2), '#': C('bog', 0)}
    y = (25, 10, 4, 3, 3, 3, 3, 3, 3, 3)[i]
    s = max(0, i - 3) / 6.5
    for k, (side, foot, wide) in enumerate(((-5, 47, 4.6), (4.5, 45, 4))):
        top, foot = y + 20, foot - 24 * max(0, t - .1)
        if foot > top + 5:
            u = np.linspace(0, 1, 20)
            sway = np.sin(2 * pi * (u * .8 - t * 1.6) + k * 2.6) * 3.2 * u
            tail = ribbon(cel, np.stack([18 + side * (1 - .3 * u) + sway, top + (foot - top) * u], 1), lambda a: wide * (1 - t) * (1 - a) ** .7)
            cel.fill(tail, 'gel', 1)
            cel.fill(rim(tail, -1, 0), 'gel', 4)
    cel.map(8, y + 16 + (0, 1, 3, 3, 4, 5, 6, 6, 6, 6)[i], JAW, key)
    cel.map(8, y, SKULL, key)
    if s:
        seeds = [(13, 6), (20, 5), (26, 9), (12, 13), (22, 13), (17, 17), (26, 16), (16, 21), (22, 21), (14, 27), (23, 26)]
        go = [(-3, -1), (3, -2), (9, -1), (-7, 1), (5, 1), (-2, 3), (11, 2), (-5, 2), (5, 4), (-8, 3), (8, 3)]
        broken(cel, seeds, lambda k: (go[k][0] * out(s), go[k][1] * s, 1 + .7 * s, max(.13, 1 - 1.25 * s) if s < .8 or k % 2 else 0, 0))
        cel.c = np.stack([np.roll(cel.c[j], round(2 * s * sin(j / 2.6 + 7 * s))) for j in range(cel.h)])


GAS = ((-1, 2, 27, 39, 8.6, 5), (1, 5, 26, 30, 7.4, -5.8), (-1, -2, 28, 22, 6.4, 6), (1, 0, 28.5, 28, 7.2, -4.9), (1, -5, 29.5, 13, 5.4, -5.4), (-1, -3, 29.5, 17, 5.4, 5.2))  # side, from, ground, how far, how thick, its roll


def poison_gas(cel, i, t):
    """Low scrolls of gas that roll out along the ground from under their feet, and thin."""
    for k, (side, start, ground, long, wide, turn) in enumerate(GAS):
        way = curl(24 + side * (start + 4 * t), ground - wide * .3, 0 if side > 0 else pi, long * (.62 + .4 * out(t)), turn * (.8 + .25 * t))
        rag(cel, way, wide * (.8 + .3 * min(1, 4 * t)) * (1 - t ** 1.8) ** .9, 'gel', (1, 2, 4) if k < 2 else (2, 4, 5))


LOBES = ((2.35, 9, 5), (.7, 9.5, 5), (1.5, 8, 6), (-.1, 11.5, 6.4), (3.2, 11.5, 6.8), (-.85, 10.5, 5.2), (3.95, 10, 5), (-1.7, 8.5, 7.6), (.3, 1.5, 8))  # toward, how far, r: the back ones first
CURLS = ((-2.4, 22, 5), (-1.3, 21, -4.8), (-.45, 22, 5), (.55, 19, -4.8), (2.7, 19, 4.8), (3.6, 22, -5))  # toward, how long, its roll


def smoke_vanish(cel, i, t):
    """Where they stood: a burst of smoke that opens from its heart, and rags of it that curl away."""
    x, y, k = 24, 26 - 3 * t * t, out(t)
    if i < 6:
        puffs, holes = [], np.zeros((cel.h, cel.w), bool)
        for a, off, r in LOBES:
            r = r * (.8, 1.1, 1.12, 1.02, .92, .8)[i]
            off = off * (.8, 1.05, 1.18, 1.28, 1.36, 1.42)[i]
            px, py = x + off * cos(a), y + off * sin(a) * .9
            puffs.append((px, py, r))
            holes |= disc(cel, px - .5 * r * cos(a) + .8, py - .5 * r * sin(a) + 1.2, (0, 0, .5, .8, .95, 1.08)[i] * r)
        for px, py, r in puffs:
            cel.fill(disc(cel, px, py, r), 'shroud', 2)
        for px, py, r in puffs:
            whole = disc(cel, px, py, r)
            cel.fill(whole, 'shroud', 2)
            cel.fill(whole & disc(cel, px - .22 * r, py - .26 * r, r), 'soot', 3)
            lit = whole & ~disc(cel, px + .34 * r, py + .42 * r, r * 1.02)
            cel.fill(lit & disc(cel, px - .2 * r, py - .2 * r, r * .9), 'soot', 4)
            if i < 3 and r > 5:
                cel.fill(whole & ~disc(cel, px + .2 * r, py + .3 * r, r * 1.12) & ~rim(whole, -1, -1), 'soot', 5)
        cel.c = np.where(holes, -1, cel.c)
    if i > 2:
        for a, long, turn in CURLS:
            near = 4 + 9 * k
            rag(cel, curl(x + near * cos(a), y + near * sin(a) * .9, a, long * (.5 + .35 * k), turn * (.8 + .3 * t)), 6 * (1 - t) ** .6, 'soot', (2, 3, 4))


def fang(cel, x, y, tip_x, tip_y, base, bow=0):
    """A tooth, its root at (x, y): lit on its left, shaded on its right; `bow`, how far its middle swells aside."""
    u = np.linspace(0, 1, 14)
    way = np.stack([x + (tip_x - x) * u + bow * np.sin(pi * u), y + (tip_y - y) * u], 1)

    def wide(v):
        return base * (1 - v ** 1.7) ** .8
    down = 1 if tip_y > y else -1
    whole = ribbon(cel, way, wide)
    cel.fill(grow(whole), 'ink', 0)
    cel.fill(whole, 'ivory', 3)
    cel.fill(ribbon(cel, way, wide, .5, (-1, -.35) if down > 0 else (.35, 1)), 'ivory', 1)
    cel.fill(ribbon(cel, way, wide, .5, (.25, 1) if down > 0 else (-1, -.25)), 'ivory', 4)


def drop(cel, x, y, a, r):
    """A drop of blood going toward `a`, its tail behind it."""
    whole = disc(cel, x, y, r) | ribbon(cel, np.linspace((x, y), (x - 3.2 * r * cos(a), y - 3.2 * r * sin(a)), 8), lambda v: 1.9 * r * (1 - v))
    cel.fill(grow(whole), 'wine', 0)
    cel.fill(whole, 'red', 1)
    cel.fill(disc(cel, x - .2, y - .3, r * .72), 'red', 2)
    if r > 1.7:
        cel.dot(x - .7 * r, y - .7 * r, C('red', 4))


def fangs(cel, deep, close, wide):
    """The two, `deep` px down and `close` px nearer each other at their points."""
    for side in (-1, 1):
        fang(cel, 22 + side * 8.2, 5 + deep, 22 + side * (6.4 - close), 22 + deep, wide, side * 2.6)


def vampiric_bite(cel, i, t):
    """Two long fangs go in and close; they turn to blood, and it flies back to the one who bit."""
    deep = (0, 5, 5)[min(i, 2)]
    if i < 3:
        lip = ribbon(cel, arc(22, 1 + deep, 12.5, 5, pi, 0), lambda v: 5 * sin(pi * v) ** .5)
        cel.fill(lip, 'wine', 1)
        cel.fill(rim(lip, 0, -1), 'wine', 3)
        for x, long in ((-4.4, 3.6), (-1.5, 3), (1.5, 3), (4.4, 3.6)):
            fang(cel, 22 + x, 6.5 + deep, 22 + x, 6.5 + long + deep, 3)
        fangs(cel, deep, (0, 3, 3.4)[i], (5.6, 6, 5.6)[i])
    elif i < 5:
        fangs(cel, 6 + (i - 3) * 2, 3.4, (4.4, 2.6)[i - 3])
        cel.fill(cel.a, 'red', 1)
        cel.fill(thin(cel.a), 'red', 2)
    if 0 < i < 4:
        for side in (-1, 1):
            for a, long in ((2.7, 9), (3.7, 7), (1.9, 8), (1.2, 5)):
                a, k = (a if side < 0 else pi - a), (0, 1, .85, .5)[i]
                cel.fill(ribbon(cel, [(22 + side * 3.6 + d * cos(a), 27 + d * sin(a)) for d in np.linspace(0, long * k, 8)], lambda v: 4 * k * (1 - v)), 'red', 2)
    if i > 2:
        for (x, y), (bx, by), (tx, ty), late, wide in (((26, 28), (24, 1), (1, 9), .1, 4), ((18, 28), (12, 8), (1, 17), 0, 5)):
            head = (i - 2 - late * 4) / 5.2
            u = np.linspace(max(0, head - .5), min(1, head), 22)[::-1]
            if head > .05 and u[0] > u[-1] + .02:
                way = np.stack([(1 - u) ** 2 * x + 2 * u * (1 - u) * bx + u * u * tx, (1 - u) ** 2 * y + 2 * u * (1 - u) * by + u * u * ty], 1)
                lash = ribbon(cel, way, lambda v: wide * (1 - v) ** .7 * min(1, .6 + 4 * v) * (1 + .2 * sin(9 * v + i)))
                cel.fill(grow(lash), 'wine', 0)
                cel.fill(lash, 'red', 1)
                cel.fill(thin(lash) | (lash & move(lash, 1, 1) & move(lash, 0, 1)), 'red', 2)


def jaws(cel, shut, gum=True, wear=1.):
    """A wolf's two rows of teeth, `shut` from 0 (wide open) to 1."""
    x0, y0 = 20, 19
    hollow = 11 - 7.5 * shut

    def edge(x, up):
        return y0 - up * hollow * (1 - (x / 19) ** 2) - up * 1.2
    for up in (1, -1):
        if gum:
            lip = ribbon(cel, [(x0 + x, edge(x, up) - up * 1.5) for x in np.linspace(-18, 18, 24)], lambda v: 5.5 * sin(pi * v) ** .6 + .6)
            cel.fill(lip, 'wine', 1)
            cel.fill(rim(lip, 0, -up), 'wine', 2)
    for up, row in (
            (-1, ((-14, 4.5, 4), (14, 4.5, 4), (-10.6, 5, 4), (10.6, 5, 4), (0, 3.6, 3), (-2.9, 3.6, 3), (2.9, 3.6, 3), (-6.2, 9.5, 5), (6.2, 9.5, 5))),
            (1, ((-15.5, 4.5, 4), (15.5, 4.5, 4), (-12.5, 6, 4.4), (12.5, 6, 4.4), (-1.6, 4, 3.2), (1.6, 4, 3.2), (-4.6, 4.5, 3.2), (4.6, 4.5, 3.2), (-8.4, 11, 5.4), (8.4, 11, 5.4)))):
        for x, long, base in row:
            y = edge(x, up)
            fang(cel, x0 + x, y, x0 + x * .93, y + up * long * wear, base * wear, .5 * np.sign(x))


HOLES = ((9.5, 12, 6), (30.5, 12.5, 6), (13, 23, 5), (27.5, 23.5, 5), (17, 10.5, 3.6), (23.5, 10.5, 3.6), (20.5, 25.5, 4))  # x, y, how long


def bite(cel, i, t):
    """A wolf's jaws, no wolf: open on them, shut, let go, and the holes they leave run red."""
    if i > 2:
        k = (i - 2) / 6
        for x, y, long in HOLES:
            hole = ribbon(cel, [(x + (x - 20) * .1 * v, y + long * k * v + (0 if v < .5 else 5 * k * k)) for v in np.linspace(-.5, 1, 10)], lambda v: 3.8 * (1 - k ** 2) * sin(pi * v ** .7) ** .7)
            cel.fill(grow(hole), 'wine', 0)
            cel.fill(hole, 'red', 2 if i < 6 else 1)
            cel.fill(rim(hole, 1, 0), 'red', 1)
    if i < 5:
        teeth = Cel(cel.w, cel.h)
        jaws(teeth, (0, 1, .94, .86, .8)[i], i < 4)
        if i > 2:
            broken(teeth, ((20, 4), (20, 32)), lambda k: (0, (-1, 1)[k] * (2, 0)[i - 3], 1, (.9, .55)[i - 3], 0))
        cel.put(teeth, 0, 1 if i == 2 else 0)


def fear(cel, i, t):
    """What a roar does: a hollow dark shape howls over them, the air shudders, it breaks."""
    big = (.92, 1.08, 1.05, 1.05)[min(i, 3)]
    x, y = 24, 24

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
        if r < 23.5 and i > k - 1:
            for side in (0, pi):
                a = np.linspace(side - .75, side + .75, 40)
                near = r + 1.1 * np.sin(a * 13 + 2.4 * i)
                cel.fill(ribbon(cel, np.stack([24 + near * np.cos(a), 22 + near * np.sin(a) * 1.05], 1), lambda v: (3 - k * .5) * (1 - t) ** .5 * sin(pi * v) ** .5), 'umbra', 3 if k < 1 else 2)


MARKS = ((-1, 15, 21, 13, 5.6, 0), (1, 15, 20, 12, 5.2, .05), (-1, 9.5, 24, 8.5, 4.4, .1), (1, 10, 25, 9, 4.6, .02))  # side, how far out, its middle, half its height, how thick, how late


def debuff(cel, i, t):
    """Their strength stands round them in red crescents; each snaps in its belly, and the halves sink into the ground."""
    for side, off, mid, half, wide, late in MARKS:
        u = max(0, (t - .1 - late) / .9)
        for top in (0, 1):
            a = np.linspace(.06 if i else 0, 1, 14)
            x = 20 + side * (off + (0 if not i else 1.2) + 2.5 * u) - side * 7.5 * a ** 2.2 * half / 12
            y = mid + (-1 if top else 1) * half * a
            lean = side * (1.1 if top else -.5) * u ** 1.3
            sunk = (24 if top else 17) * u ** 1.9 + (0 if not i else (-1 if top else 1))
            cx, cy = x[0], y.mean()
            way = np.stack([cx + (x - cx) * cos(lean) - (y - cy) * sin(lean), cy + (x - cx) * sin(lean) + (y - cy) * cos(lean) + sunk], 1)
            horn = ribbon(cel, way, lambda v: wide * (1 - .5 * u) * (1 - v ** 1.5) ** .8) & (np.arange(cel.h)[:, None] < 38)
            cel.fill(horn, 'red', 2 if u < .5 else 1)
            cel.fill(rim(horn, 1, 0) | rim(horn, 0, 1), 'red', 1 if u < .5 else 0)
            cel.fill(rim(horn, -1, 0), 'red', 4 if i < 2 else 3)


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


THROWN = ((-1.5, 21, 9, 2.2), (-.8, 24, 7, 3), (-.15, 22, 9, -2.4), (.5, 20, 7, 2.6), (1.15, 17, 8, -3), (1.95, 17, 7, 2.2), (2.6, 21, 9, -2.6), (3.3, 23, 7, 3), (3.95, 22, 9, -2.2), (4.4, 15, 6, 3))  # toward, how far, how long, its spin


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
    'dark_ring': strip(24, 24, 6, dark_ring, fps=18, loop=True, at=[12, 9]),
    'blood_ring': strip(24, 24, 8, blood_ring, 8, C('wine', 0), fps=18, loop=True, at=[12, 9]),
    'dark_spike': strip(32, 46, 9, dark_spike, 5, fps=18, at=[16, 30]),
    'poison_skull': strip(36, 48, 10, poison_skull, fps=15, at=[18, 37]),
    'poison_gas': strip(48, 34, 10, poison_gas, 8, C('bog', 1), fps=15, at=[24, 18]),
    'smoke_vanish': strip(48, 48, 9, smoke_vanish, 5, C('shroud', 1), fps=18, at=[24, 28]),
    'vampiric_bite': strip(40, 38, 10, vampiric_bite, 3, fps=16, at=[22, 24]),
    'bite': strip(40, 38, 8, bite, 3, fps=16, at=[20, 19]),
    'fear': strip(48, 48, 9, fear, 3, fps=16, at=[24, 28]),
    'debuff': strip(40, 40, 9, debuff, 9, C('wine', 0), fps=16, at=[20, 25]),
    'rose_burst': strip(48, 48, 11, rose_burst, 4, fps=18, at=[24, 26]),
}
