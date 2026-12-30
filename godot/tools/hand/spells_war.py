"""The warrior's great effects (spells.py says how a family is written). The juggernaut's are weight: the ground splits, slabs
stand up out of it, dust hangs after them. The warlord's are cloth and wind: a banner that snaps, steel that goes round, a
cavalry that isn't there. What stands round the hero is cut where they stand (`round_them`): it never hides them.
"""
import math
import numpy as np
from kit import C, INK, Cel, grow, move, noise
from spells_blows import arc, line, shard, stroke, tones
from spells_dark import ribbon, rim
from spells_earth import TURN, before, bit, chunk, facet, field, key, over, puff
from spells_fire import ball, bands, clean, curve, deep, disc, ease

DUST = ('cinders', (3, 5, 6))
MOLTEN = [('ember', 2), ('ember', 4), ('flame', 1), ('flame', 2), ('flame', 3), ('flame', 4)]


def round_them(far, near, x, ground):
    """`far` cut where the hero stands, `near` before them."""
    X, Y = field(far)
    far.c = np.where(np.hypot((X - x) / 7.6, (Y - ground + 13) / 14) < 1, -1, far.c)
    return over(far, near)


def around(x, y, rx, ry, turn):
    """A point of the ring round (x, y): `turn` 0 nearest the eye, a quarter to the right, a half behind."""
    return x + rx * math.sin(turn * TURN), y + ry * math.cos(turn * TURN)


def eaten(cel, u, seed, size=3):
    """`u` of what is drawn gone, in patches."""
    if u > 0:
        cel.c = np.where(noise(cel.h, cel.w, size, seed) < u * 1.1, -1, cel.c)


# ---- the juggernaut: the ground ----

TOPS = [  # a slab's broken head, from its left side to its right: (across, up)
    [(-.9, .74), (-.35, 1), (.36, .8), (.92, .56)],
    [(-.95, .56), (-.2, .74), (.3, 1), (.98, .78)],
    [(-.88, .86), (-.3, .8), (-.05, 1), (.4, .9), (1, .6)],
]


def slab(cel, x, y, tall, half, lean):
    """A slab of the rock under the grass stood on end at (x, y): its broad face to the light, its broken side away from it, a
    bed or two of the stone across it, earth at its foot."""
    if tall < 2:
        return
    ux, uy = math.sin(lean), -math.cos(lean)

    def at(across, up):
        return x + across * half + ux * up * tall, y + uy * up * tall + across * half * lean * .3
    head = TOPS[int(half * 10) % 3]
    front, back = [p for p in head if p[0] <= .42], [p for p in head if p[0] > .42]
    ridge = front[-1]
    piece = Cel(cel.w, cel.h)
    facet(piece, [at(ridge[0], 0), at(*ridge)] + [at(*p) for p in back] + [at(1.08, 0)], 'boulder', 1)
    facet(piece, [at(-1.04, 0)] + [at(*p) for p in front] + [at(ridge[0], 0)], 'boulder', 3)
    for low in (.34, .58):
        facet(piece, [at(-1, low), at(ridge[0], low - .08), at(ridge[0], low - .08 - 1.2 / tall), at(-1, low - 1.2 / tall)], 'boulder', 2)
    edge = piece.a & ~move(piece.a, 0, 1)
    piece.fill(edge | (piece.a & ~move(piece.a, 1, 0) & (piece.c == C('boulder', 3))), 'boulder', 5)
    piece.fill(move(edge, 0, 1) & (piece.c == C('boulder', 3)), 'boulder', 4)
    facet(piece, [at(-1.04, 0), at(-1, 2.6 / tall), at(-.2, 1.4 / tall), at(.5, 3 / tall), at(1.06, 1.6 / tall), at(1.08, 0)], 'soil', 2)
    before(cel, piece, INK)


def crack(cel, x, y, angle, long, wide, seed, tone=INK):
    """A crack that runs from (x, y), elbow after elbow, to a point; flat on the ground."""
    dice = np.random.default_rng(seed)
    a, px, py = angle, float(x), float(y)
    for k in range(4):
        step, thick = long / 4, wide * (1 - k / 4)
        b = a + (dice.random() - .5) * 1.1
        qx, qy = px + math.cos(b) * step, py + math.sin(b) * step * .48
        nx, ny = -math.sin(b) * thick / 2, math.cos(b) * thick * .36
        thin = .72
        piece = Cel(cel.w, cel.h)
        facet(piece, [(px - nx, py - ny), (qx - nx * thin, qy - ny * thin), (qx + nx * thin, qy + ny * thin), (px + nx, py + ny)], 'ink', 0)
        piece.line(px, py, qx, qy, INK)
        cel.c = np.where(piece.a, tone, cel.c)
        px, py = qx, qy


def star(cel, x, y, reach, rays, wide, tone=INK, start=0.):
    """Cracks all round (x, y): `rays` are (degrees, how far, a seed). Between `start` and `reach` of their way."""
    whole = Cel(cel.w, cel.h)
    for a, long, seed in rays:
        crack(whole, x, y, math.radians(a), long * reach, wide, seed, tone)
    if start > 0:
        X, Y = field(cel)
        whole.c = np.where(np.hypot(X - x, (Y - y) / .48) < start, -1, whole.c)
    cel.c = np.where(whole.a, whole.c, cel.c)


def flung(cel, x, y, p, bits, ramp='soil', shades=(1, 3, 5)):
    """Stones thrown from (x, y): (how far across, how far down, how high, their size, when they leave). `p`: the time gone, 0 to 1."""
    for k, (far, deeper, high, size, late) in enumerate(bits):
        u = (p - late) / (1 - late) * 1.12
        if 0 <= u < 1:
            piece = Cel(cel.w, cel.h)
            chunk(piece, x + far * ease(u) * .5 + far * u * .5, y + deeper * u - 4 * high * u * (1 - u), size * key(u, (0, 1), (.75, 1), (1, .55)), k + 5 * u, ramp, shades, k)
            before(cel, piece, INK)


def smoke_ring(cel, x, y, r, size, gone, many=10, seed=0, squash=.46, back=True, front=True):
    """Dust that runs out over the ground in a ring `r` px wide, in balls of unlike sizes; as it goes they part and dwindle."""
    for k in range(many):
        a = TURN * (k + .35 * ((k * 7 + seed) % 3)) / many
        if (math.sin(a) < 0 and not back) or (math.sin(a) >= 0 and not front):
            continue
        big = size * (.72 + .5 * ((k * 5 + seed) % 4) / 3)
        puff(cel, x + r * math.cos(a), y + r * squash * math.sin(a) - big * .45, big, *DUST, gone, a + 2.2)


def slam(i):
    """The hero's weight brought down: the ground stars, and its dust runs out in one low ring."""
    n, x, y, t = 8, 40, 38, i / 7
    ground, dust, cel = Cel(80, 56), Cel(80, 56), Cel(80, 56)
    if i < 7:
        star(ground, x, y, (.55, 1, 1, 1, 1, 1, 1)[i], [(8, 30, 1), (52, 25, 2), (100, 18, 3), (146, 27, 4), (188, 31, 5), (232, 22, 6), (308, 24, 7)], (4.4, 4, 3.4, 2.8, 2, 1.4, 1)[i], start=(0, 0, 0, 4, 10, 17, 24)[i])
    r = 9 + 25 * ease((i + .5) / 6.5)
    smoke_ring(dust, x, y, r, (4.4, 4.8, 4.6, 4.2, 3.8, 3.3, 2.8, 2.2)[i], max(0, t - .3) * 1.15, back=False)
    behind = Cel(80, 56)
    smoke_ring(behind, x, y, r, (4, 4.4, 4.2, 3.8, 3.4, 3, 2.5, 2)[i], max(0, t - .3) * 1.15, front=False)
    flung(cel, x, y, t, [(-29, 3, 11, 2.6, 0), (30, 2, 13, 2.8, 0), (-18, 8, 7, 2, .04), (20, 9, 8, 2.2, .06), (-14, -6, 15, 1.9, 0), (15, -7, 16, 2, .03)])
    cel.outline()
    return over(round_them(over(ground, behind), Cel(80, 56), x, y), dust, cel)


FURROWS = ((-4.5, 0), (3.5, 2))


def skid(i):
    """What a charge leaves behind it, struck to the right: two furrows torn in the ground, and all their dust thrown forward."""
    n, x, y, t = 9, 60, 36, i / 8
    ground, dust, cel = Cel(88, 48), Cel(88, 48), Cel(88, 48)
    gone = max(0, i - 3) / 5
    for dy, late in FURROWS:
        left, right = 4 + late * 3 + 50 * gone, x - 4
        if right - left > 4:
            band = deep(ground, curve((left, y + dy), ((left + right) / 2, y + dy + .8), (right, y + dy)), [.5, 1.7, 2.1, 1.9, 1.2])
            ground.fill(band > 0, 'soil', 3)
            if i < 6:
                ground.fill(np.roll(band, -1, 0) > .6, 'ink', 0)
    for k in range(7):
        u = np.clip((i - .35 * k) / 7, 0, 1)
        at = x - 6 - 8 * k
        puff(dust, at + 5 * u, y - 2 - (7 + k % 3 * 2) * u ** .7, (5.2 - .42 * k) * (1.05 - .45 * u), *DUST, max(0, u - .34) * 1.5, k)
    for s in (-1, 1):  # the ground it shouldered aside, before it
        for k in range(3):
            u = np.clip((i + .4 - .4 * k) / 7, 0, 1)
            puff(cel if s > 0 else dust, x + 4 + (10 + 7 * k) * ease(u), y + s * (3 + 3 * k * u) - 3 * u, (4.4 - .7 * k) * (1 - .3 * u), *DUST, max(0, u - .34) * 1.5, k + s)
    front = Cel(88, 48)
    flung(front, x + 4, y - 1, t, [(21, 3, 13, 2.8, 0), (15, -5, 17, 2.4, 0), (23, 6, 7, 2, .05), (-26, -4, 11, 2, .02), (-36, 3, 9, 2.2, .08)])
    front.outline()
    return over(ground, dust, cel, front)


QUAKE = [  # the crust that stands up round the hero: where on the ring, which ring, how tall, half its width, its late
    (.36, 0, 19, 5.4, 0), (.64, 0, 18, 5, .1), (.24, 0, 17, 5.6, .2), (.76, 0, 19, 5.8, 0), (.1, 0, 10, 5.2, .2), (.9, 0, 11, 5, .1),
    (.41, 1, 25, 6, .2), (.585, 1, 27, 6.4, 0), (.3, 1, 30, 7, .1), (.695, 1, 28, 6.6, .3), (.19, 1, 21, 6.4, 0), (.81, 1, 22, 6.6, .2), (.08, 1, 14, 6.4, .3), (.92, 1, 13, 6.2, 0),
]


def quake(i):
    """The ground opens all round: cracks run out, a first ring of crust stands up, a taller one behind it, stones over both;
    then it all drops back at once and only the dust is left standing."""
    x, y = 48, 72
    ground, cel, dust = Cel(96, 104), Cel(96, 104), Cel(96, 104)
    rays = [(4, 44, 11), (38, 40, 12), (72, 27, 13), (112, 26, 14), (150, 42, 15), (184, 45, 16), (214, 40, 17), (250, 24, 18), (292, 25, 19), (330, 42, 20)]
    star(ground, x, y, (.5, .9, 1, 1, 1, 1, 1, 1, 1, 1)[i], rays, (6, 6.4, 6, 5.6, 5, 4.4, 3.4, 2.6, 1.8, 1)[i], start=(0, 0, 0, 0, 0, 0, 8, 18, 27, 35)[i])
    rises = ((.3, .92, 1.1, 1, 1, .98, .7, .22, 0, 0), (0, .24, .9, 1.12, 1, 1, .92, .5, .1, 0))
    pieces = []
    for turn, ring, tall, half, late in QUAKE:
        up = rises[ring][i] - late * (i < 4) * .6
        px, py = around(x, y, (22, 34)[ring], (9.5, 16.5)[ring], turn)
        pieces.append((py, px, tall * max(up, 0), half, .5 * math.sin(turn * TURN) * (.86 if ring else .9)))
    far, near = Cel(96, 104), Cel(96, 104)
    for py, px, tall, half, lean in sorted(pieces):
        slab(far if py < y else near, px, py, tall, half, lean)
        if tall > 3 and i < 8:
            puff(far if py < y else near, px - half, py, 2.4, *DUST)
            puff(far if py < y else near, px + half * .8, py + .6, 2, *DUST)
    for layer in (far, near):
        layer.outline()
    if i > 5:  # what hangs after it has dropped
        for k, (turn, r) in enumerate(((.3, 5.4), (.7, 5.8), (.17, 5), (.83, 5.2), (.42, 4.6), (.58, 4.8), (.06, 4.6), (.94, 4.4))):
            px, py = around(x, y, 36, 16, turn)
            u = (i - 6) / 4
            puff(far if py < y else near, px + 5 * u * math.sin(turn * TURN), py - 3 - 9 * u, r * (1 - .1 * u), *DUST, .1 + .75 * u, k)
    flung(dust, x, y - 4, (i - 1) / 8, [(-34, -8, 31, 3.2, 0), (33, -9, 34, 3.4, 0), (-42, 5, 22, 2.8, .04), (42, 6, 20, 2.6, .06), (-15, -15, 38, 2.4, 0), (17, -14, 36, 2.6, .04), (-28, 14, 15, 2.6, .08), (29, 15, 16, 2.8, .1)] if i else [])
    dust.outline()
    return over(round_them(over(ground, far), near, x, y), dust)


def maw(i):
    """Where a foe stands the ground goes from under them: a slab thrown up on either side like the leaves of a trap, the dark
    between. Low and open in its middle: they stand close, and each has its own."""
    x, y = 26, 48
    ground, cel, dust = Cel(52, 60), Cel(52, 60), Cel(52, 60)
    wide = (6, 12, 14, 14, 13, 11, 9, 6, 3, 0)[i]
    if wide:
        ground.fill(disc(ground, x - .5, y, wide + 2, wide * .34 + 1), 'soil', 1)
        ground.fill(disc(ground, x - .5, y + .4, wide, wide * .34), 'ink', 0)
    up = (.35, 1.02, 1.12, 1, .92, .74, .48, .2, 0, 0)[i]
    fall = (0, 0, 0, .05, .16, .36, .64, .9, 1, 1)[i]
    for s, tall, half in ((-1, 19, 5.4), (1, 17, 5.2)):
        slab(cel, x + s * (14 + 4 * fall), y + 1 + 2 * fall, tall * up, half, s * (.36 + .6 * fall))
    for s, tall, half in ((-1, 6, 4.4), (1, 7, 4)):
        slab(cel, x + s * 8, y + 5, tall * up, half, s * .3)
    cel.outline()
    for k, (dx, r) in enumerate(((-18, 3.6), (18, 3.8), (-8, 2.8), (10, 3))):
        u = max(0, i - .3 * k) / 9
        puff(dust, x + dx * (.75 + .4 * u), y + 3 - 8 * u, r * (1.05 - .2 * u), *DUST, max(0, u - .3) * 1.45, k)
    stones = Cel(52, 60)
    flung(stones, x, y - 3, (i - .6) / 8, [(-17, 2, 31, 2.6, 0), (16, 1, 34, 2.8, 0), (-8, -3, 38, 2.2, .05), (20, 5, 18, 2.2, .05), (8, 5, 24, 1.9, .1)] if i else [])
    stones.outline()
    return over(ground, cel, dust, stones)


# ---- the juggernaut: the wall ----

def kite(cel, x, y, turn, size=1., foot=None, hot=False):
    """A shield on the ring round the hero, its face outward: `turn` as `around` has it. `foot`: it stands in the ground there."""
    c = math.cos(turn * TURN)
    wide, high = max(5.4 * size * abs(c), 1.2), 7.2 * size
    piece = Cel(cel.w, cel.h)
    shape = [(-1, -.92), (0, -1.06), (1, -.92), (1, .12), (.6, .6), (0, 1.08), (-.6, .6), (-1, .12)]
    facet(piece, [(x + px * wide, y + py * high) for px, py in shape], 'iron', 3)
    body = piece.a
    X, Y = field(piece)
    piece.fill(body & (~move(body, 1, 0) | ~move(body, 0, 1)), 'iron', 5 if hot else 4)
    piece.fill(body & ~move(body, -1, 0), 'iron', 2)
    inner = body & move(body, 1, 0) & move(body, -1, 0) & move(body, 0, 1) & move(body, 0, -1)
    if wide > 2.4:
        ramp, tone = ('ember', 4 if hot else 3) if c > 0 else ('timber', 2)
        piece.fill(inner, ramp, np.where(X < x, tone, tone - 1))
        if c > .5:
            piece.fill(inner & (np.abs(X - x) < 1.1) & (np.abs(Y - y + size) < 1.6), 'gilt', 3)
    if foot is not None:
        piece.c = np.where(Y > foot, -1, piece.c)
    if piece.a.any():
        before(cel, piece, INK)


def shields(i, n=12, many=4):
    """A ward that holds: shields that go slowly round the hero, whose they are."""
    far, near = Cel(56, 44), Cel(56, 44)
    x, ground = 28, 36
    ring = sorted(((k + i / n) / many for k in range(many)), key=lambda turn: math.cos(turn * TURN))
    for turn in ring:
        px, py = around(x, ground - 12, 19, 5.5, turn)
        kite(near if math.cos(turn * TURN) > .05 else far, px, py + 1.2 * math.sin(TURN * (i / n + turn)), turn, .92)
    far.outline()
    near.outline()
    return round_them(far, near, x, ground)


def bulwark(i):
    """Shields come up out of the ground all round the hero and shut with one clang; the ground gives under them."""
    x, ground = 32, 46
    under, far, near = Cel(64, 60), Cel(64, 60), Cel(64, 60)
    up = (.3, .8, 1.12, 1, 1, 1, 1, 1, 1)[i]
    r = (25, 23, 20, 19, 19, 19, 19, 19, 19)[i]
    for k in range(6):
        turn = (k + .5) / 6
        px, py = around(x, ground, r, r * .36, turn)
        lift = max(0, i - 4) * 1.4
        kite(near if math.cos(turn * TURN) > .05 else far, px, py + 9 - 16 * up - lift, turn, 1.2, foot=py + .5 - lift * 2 if i < 5 else None, hot=i == 2)
    for layer, seed in ((far, 4), (near, 9)):
        eaten(layer, max(0, i - 4) / 4.4, seed)
        layer.outline()
    if i < 6:
        smoke_ring(far, x, ground, r + 4 + 5 * i / 6, 3.4 - .3 * i, max(0, i - 2) / 4.6, 8, 1, .4, front=False)
        smoke_ring(near, x, ground, r + 4 + 5 * i / 6, 3.6 - .3 * i, max(0, i - 2) / 4.6, 8, 1, .4, back=False)
    if i in (2, 3):  # the clang
        for a in (-158, -128, -52, -22):
            b = math.radians(a)
            go = 25 + 5 * (i - 2)
            shard(near, x + go * math.cos(b), ground - 16 + go * .8 * math.sin(b), a, 8 - 3 * (i - 2), 2.4 - .8 * (i - 2), tones('iron5 flame3'))
    return round_them(over(under, far), near, x, ground)


def block(cel, x, y, wide, high, back=False):
    """A dressed stone of the wall, square on: its top in the light."""
    x0, y0 = round(x - wide / 2), round(y - high / 2)
    if x0 < 1 or x0 + wide > cel.w - 1:
        return
    cel.rect(x0, y0, x0 + wide - 1, y0 + high - 1, C('stone', 2 if back else 3))
    cel.rect(x0, y0, x0 + wide - 1, y0, C('stone', 3 if back else 5))
    cel.rect(x0, y0 + 1, x0, y0 + high - 1, C('stone', 3 if back else 4))
    cel.rect(x0 + wide - 1, y0 + 1, x0 + wide - 1, y0 + high - 1, C('stone', 1 if back else 2))
    cel.rect(x0, y0 + high - 1, x0 + wide - 1, y0 + high - 1, C('stone', 1 if back else 2))


SIDES = 9  # of the keep that stands up round the hero


def wall_falls(i):
    """A keep stands up round the hero, course by course, and falls: outward, on all of them at once."""
    x, y = 48, 66
    under, far, near, front = Cel(96, 96), Cel(96, 96), Cel(96, 96), Cel(96, 96)
    up = (.35, .85, 1, 1, 1, 1, 1, 1, 1, 1)[i]
    tilt = math.radians((0, 0, 0, 13, 44, 84, 90, 90, 90, 90)[i])
    gone = max(0, i - 5) / 4.4
    stones = []
    for k in range(SIDES):
        turn = (k + .5) / SIDES
        s, c = math.sin(turn * TURN), math.cos(turn * TURN)
        for row in range(5):
            for col in (-1, 0, 1):
                if row == 4 and col == 0:  # its battlements
                    continue
                high = (row * 4.6 + 2.6) * up
                lag = tilt * min(1, .8 + .1 * row)  # its head goes first
                out = 18 + high * math.sin(lag) * 1.2 + gone * (5 + 2.2 * ((row * 3 + col + k) % 4))
                up_ = high * math.cos(lag) + (3.4 * math.sin(math.pi * min(1, gone * 2.2)) * ((row + col + k) % 3) if gone else 0)
                along = col * 5.6 * (1 + .1 * row * math.sin(lag)) + gone * 3 * ((row + 2 * col) % 3 - 1)
                px, gy = x + s * out + c * along, y + (c * out - s * along) * .46
                stones.append((gy, px, gy - up_, c, (row * 5 + col * 2 + k) % 7 / 7))
    for gy, px, py, c, luck in sorted(stones):
        if luck * .9 + .1 < gone:
            continue
        size = 6 if gone < .35 else 5 if gone < .6 else 3
        block(far if gy < y else near, px, py, size, max(size - 1, 2), c < -.2 and i < 4)
    for layer in (far, near):
        layer.outline()
    if i < 3 or 4 < i:
        r, size, off = (22 + 2 * i, 3.4, 0) if i < 3 else (40 + 3 * (i - 5), (5.4, 5.6, 4.8, 4, 3)[i - 5], (i - 5) / 5)
        smoke_ring(far, x, y, r, size, max(0, off - .1), 12, 2, .46, front=False)
        smoke_ring(near, x, y, r, size, max(0, off - .1), 12, 2, .46, back=False)
    return over(round_them(over(under, far), near, x, y), front)


# ---- the juggernaut: the world ----

def rays(cel, x, y, spread, tall, k, seed=0):
    """Light let out of the ground: tapering blades of it, hottest at the foot. `k`: how far it has cooled, 0 to 1."""
    hot = MOLTEN[2:] if k < .3 else MOLTEN[1:5] if k < .6 else MOLTEN[:3]
    for q, (at, share) in enumerate(spread):
        high = tall * share * (1 + .12 * math.sin(7 * q + seed))
        if high > 2:
            way = curve((x + at, y), (x + at * 1.08, y - high * .5), (x + at * 1.2, y - high))
            bands(cel, deep(cel, way, [2.5 * (1 - .4 * k), 1.9 * (1 - .4 * k), .6]), hot, (0, .7, 1.3, 1.9))


CREST = ((-10, -2, 20, 5.4, 0), (9.5, -2, 22, 5.6, .5), (0, 0, 29, 6.6, .22), (-7, 3, 11, 5, .7), (8, 3, 10, 5, .35))


def rift(i, n=8):
    """A piece of the world's edge on its way: slabs that rear and drop one after the other, the fire under everything showing
    between them, side by side with its like."""
    t, x, y = i / n, 20, 44
    light, cel, dust = Cel(40, 52), Cel(40, 52), Cel(40, 52)
    bands(light, deep(light, curve((3, y), (x, y + 2.4), (37, y)), [.8, 2.6, 3.2, 2.6, .8]), MOLTEN[1:5], (0, .8, 1.6, 2.4))
    rays(light, x, y, ((-15, .5 + .3 * math.sin(TURN * t)), (-5, .7 + .3 * math.sin(TURN * (t + .4))), (5, .75 + .25 * math.sin(TURN * (t + .7))), (15, .55 + .3 * math.sin(TURN * (t + .2)))), 25, 0, i)
    for dx, dy, tall, half, late in CREST:
        up = .74 + .3 * math.sin(TURN * (t - late))
        slab(cel, x + dx, y + dy, tall * up, half, dx * .02 + .05 * math.sin(TURN * (t - late)))
    cel.outline()
    for k, dx in enumerate((-13, 1, 13)):
        p = (t + k * .37) % 1
        puff(dust, x + dx, y + 3.4 - 5 * p, 2.6 + p, *DUST, max(0, p - .5) * 1.6, k)
    stones = Cel(40, 52)
    for k, (dx, high) in enumerate(((-9, 13), (4, 17), (11, 11))):
        p = (t + k * .33) % 1
        chunk(stones, x + dx * (1 + .3 * p), y - 18 - high * 4 * p * (1 - p) + 9 * p, 1.9, k + 4 * p, 'soil', (1, 3, 5), k)
    stones.outline()
    return over(light, cel, stones, dust)


def rift_out(i, n=10):
    """Where it stops: the slabs lean, break and go down into the crack, whose fire closes to a line."""
    x, y, k = 20, 44, i / (n - 1)
    light, cel, dust = Cel(40, 52), Cel(40, 52), Cel(40, 52)
    shut = 1 - max(0, k - .15) / .85
    if shut > .08:
        bands(light, deep(light, curve((x - 17 * shut, y), (x, y + 2), (x + 17 * shut, y)), np.array([.7, 2.3, 2.8, 2.3, .7]) * (.35 + .65 * shut)), MOLTEN[1:5] if k < .4 else MOLTEN[:4] if k < .7 else MOLTEN[:2], (0, .8, 1.6, 2.3))
    if k < .3:
        rays(light, x, y, ((-13, .5), (-4, .8), (6, .7), (15, .5)), 22 * (1 - k * 3), k)
    for dx, dy, tall, half, late in CREST:
        up = 1 - np.clip((k - .12 * late) / .62, 0, 1) ** 1.7
        slab(cel, x + dx * (1 + .1 * k), y + dy, tall * up, half * (1 - .2 * k), dx * (.02 + .05 * k))
    flung(cel, x, y - 8, k, [(-14, 9, 15, 2.8, 0), (13, 10, 17, 2.6, .05), (-6, 11, 20, 2.2, .1), (16, 8, 9, 2.2, .1)])
    cel.outline()
    for q, dx in enumerate((-13, -2, 11)):
        puff(dust, x + dx * (1 + .2 * k), y + 2 - 12 * k, 4.2 - 1.2 * k, *DUST, max(0, k - .3) * 1.3, q)
    return over(light, cel, dust)


def split(i):
    """The world parts under a foe: a white line, then its light stands up on either side of them between two leaning slabs; it
    burns down red in a crack that is slow to close."""
    x, y = 28, 68
    light, cel, dust = Cel(56, 88), Cel(56, 88), Cel(56, 88)
    k = i / 11
    wide = (10, 20, 23, 24, 24, 23, 22, 20, 17, 13, 9, 5)[i]
    hot = MOLTEN[2:] if i < 4 else MOLTEN[1:5] if i < 7 else MOLTEN[:4] if i < 9 else MOLTEN[:2]
    if i:
        light.fill(disc(light, x - .5, y, wide * .9, (0, 4, 5, 5, 4.6, 4.2, 3.8, 3, 2.4, 1.8, 1.2, 1)[i]), 'ink', 0)
    bands(light, deep(light, curve((x - wide, y - .4), (x, y + 1), (x + wide, y - .4)), np.array([.6, 2.2, 2.8, 2.2, .6]) * (1.1, 1.3, 1.35, 1.25, 1.1, 1, .9, .8, .65, .55, .45, .4)[i]), hot, (0, .8, 1.6, 2.4))
    if 0 < i < 7:
        tall = (0, 38, 60, 54, 42, 27, 12)[i]
        rays(light, x, y, ((-19, .42), (-14, .74), (-9, 1), (9, .96), (14, .78), (19, .44)), tall, max(0, i - 2) / 5, i)
    up = (.1, .75, 1.1, 1, .98, .9, .74, .5, .24, 0, 0, 0)[i]
    for s, tall, half in ((-1, 21, 5.4), (1, 19, 5.2)):
        slab(cel, x + s * (17 + 3 * k), y + 3, tall * up, half, s * (.3 + .4 * max(0, k - .3)))
    for s, tall, half in ((-1, 7, 4.4), (1, 8, 4.2)):
        slab(cel, x + s * 9, y + 6, tall * up, half, s * .34)
    flung(cel, x, y - 4, (i - .8) / 9, [(-20, 3, 42, 3, 0), (19, 4, 46, 2.8, 0), (-10, -2, 52, 2.4, .04), (22, 8, 24, 2.4, .08), (-22, 8, 22, 2.4, .08)] if i else [])
    cel.outline()
    for q, (dx, r) in enumerate(((-20, 3.6), (20, 3.8), (-11, 3), (12, 3.2))):
        u = max(0, i - 1 - .3 * q) / 10
        if i:
            puff(dust, x + dx * (.8 + .25 * u), y + 5 - 13 * u, r * (1.05 - .15 * u), *DUST, max(0, u - .3) * 1.45, q)
    return over(light, cel, dust)


# ---- the warlord: cloth and wind ----

BREATH = tones('mist5 mist4 mist2 frost2')
KEEN = tones('iron5 iron4 iron3 slate2')


def cloth(cel, x, y, wide, high, t, ramp='ember', shades=(4, 3, 2, 1), wind=0., sway=1., swallow=.2, gold=True, torn=0., seed=0):
    """A banner hung from (x, y), its middle: the wind goes down it in folds, and it streams `wind` px to the right. `swallow`:
    how deep its tail is cut. `gold`: its hems, its fringe and its chevron. `torn`: how much the years have had of it."""
    u, v = np.meshgrid(np.linspace(0, 1, int(wide * 6)), np.linspace(0, 1, int(high * 6)))
    turn = TURN * (t - .85 * v - .28 * u)
    px = x + (u - .5) * wide * (1 - .06 * v) + wind * v ** 1.6 + sway * 2.1 * v * np.sin(turn)
    py = y + v * high - abs(wind) * .22 * v ** 2 + sway * v * np.sin(turn + 1.3)
    fold = np.cos(turn)
    code = C(ramp, 0) + np.select([fold > .6, fold > -.2, fold > -.75], shades[:3], shades[3])
    end = 1 - swallow * (1 - np.abs(2 * u - 1))
    if gold:
        glint = np.where(fold > -.2, 3, 2)
        chevron = .34 + .26 * np.abs(2 * u - 1)
        code = np.where((u < .09) | (u > .91) | (np.abs(v - chevron) < .055), C('gilt', 0) + glint, code)
        code = np.where(v > end - .09, C('gilt', 0) + np.where((u * wide).astype(int) % 2, glint, 1), code)
    keep = v <= end
    if torn:
        holes = noise(64, 64, 6, seed)
        keep &= holes[(v * 63).astype(int), (u * 63).astype(int)] > torn * v ** .7
    iy, ix = np.round(py - .5).astype(int), np.round(px - .5).astype(int)
    keep &= (iy >= 0) & (iy < cel.h) & (ix >= 0) & (ix < cel.w)
    cel.c[iy[keep], ix[keep]] = code[keep]


def pole(cel, x, foot, top, tip=True):
    """A banner's pole, from the ground at `foot` to `top`, its iron leaf at the head."""
    cel.rect(x, top, x, foot, C('timber', 4))
    cel.rect(x + 1, top, x + 1, foot, C('timber', 2))
    if tip:
        cel.map(x - 1, top - 6, ('.a..', '.aB.', 'aabB', 'aabB', '.aB.', '.gG.'), {'a': C('iron', 5), 'b': C('iron', 3), 'B': C('iron', 2), 'g': C('gilt', 3), 'G': C('gilt', 1)})


def standard(cel, x, foot, high, wide, long, t, **worn):
    """A banner on its pole and its crossbar, standing in the ground."""
    top = foot - high
    piece = Cel(cel.w, cel.h)
    pole(piece, x, foot, top, not worn.get('torn'))
    cloth(piece, x + .5, top + 3, wide, long, t, **worn)
    half = wide // 2 + 1
    piece.rect(x - half, top + 1, x + half + 1, top + 1, C('timber', 4))
    piece.rect(x - half, top + 2, x + half + 1, top + 2, C('timber', 2))
    if not worn.get('torn'):
        for bx in (x - half - 1, x + half + 1):
            piece.rect(bx, top + 1, bx + 1, top + 2, C('gilt', 3))
            piece.dot(bx + 1, top + 2, C('gilt', 1))
    piece.outline()
    before(cel, piece, INK)


def mound(cel, x, y):
    for dx, dy, r in ((-3, 1, 2.6), (3.4, 1.2, 2.8), (0, 2, 2.8)):
        chunk(cel, x + dx, y + dy, r, dx, 'soil', (1, 3, 4), 1)


def planted_banner(i, n=12):
    """The crown's own, where the hero drove it in: it snaps in a wind nobody else feels."""
    cel = Cel(48, 72)
    standard(cel, 22, 66, 55, 21, 31, i / n, wind=4 + 1.4 * math.sin(TURN * i / n))
    mound(cel, 22.5, 65)
    cel.outline()
    return cel


def old_banner(i, n=12):
    """The one that is left standing of a hundred wars, and what the hundred left of it."""
    cel = Cel(48, 68)
    standard(cel, 22, 62, 48, 18, 29, i / n, ramp='ash', shades=(4, 3, 2, 1), wind=5 + 1.4 * math.sin(TURN * i / n), sway=1.2, swallow=0, gold=False, torn=.62, seed=3)
    mound(cel, 22.5, 61)
    cel.outline()
    return cel


def gust(i):
    """The wind the banner brings with it: it runs round the hero twice and off, and lifts the dust from where the pole went in."""
    x, y, t = 40, 40, i / 8
    far, near, dust = Cel(80, 60), Cel(80, 60), Cel(80, 60)
    for lift, rx, ry, a, long, wide in ((6, 30, 11, 200, 150, 3.4), (18, 25, 9, 20, 130, 2.8), (29, 19, 7, 250, 110, 2.2)):
        head = a + 300 * ease(min(1, (i + 1) / 8))
        k = 1 - max(0, i - 4) / 4
        if k > 0:
            blow = Cel(80, 60)
            stroke(blow, arc(x, y - lift, rx + 5 * t, ry + 2 * t, head - long * k, head), 0, 1, wide * (.5 + .5 * k), BREATH, peak=.7, cool=.6)
            back = np.arange(60)[:, None] < y - lift
            far.c = np.where(blow.a & back, blow.c, far.c)
            near.c = np.where(blow.a & ~back, blow.c, near.c)
    smoke_ring(dust, x - 13, y + 1, 5 + 15 * ease((i + .6) / 8), 3.8 - .24 * i, max(0, t - .3) * 1.3, 8, 1, .42)
    return over(dust, round_them(far, near, x, y))


def whirl(i, n=8):
    """Steel all round the hero: two blades' ways, one over the other, and the dust that follows them round."""
    x, y = 40, 46
    far, near = Cel(80, 60), Cel(80, 60)
    for k in range(6):
        a = TURN * (k / 6 + i / n / 6 * 2)
        layer = near if math.sin(a) > 0 else far
        puff(layer, x + 25 * math.cos(a), y + 9 * math.sin(a), 2.8 + .8 * (k % 3), *DUST, .25 + .12 * (k % 3), a)
    for lift, rx, ry, start, wide in ((9, 34, 11.5, 0, 6.6), (20, 27, 8.5, 90, 5)):
        for half in (0, 180):
            head = start + half + 180 * i / n
            blow = Cel(80, 60)
            stroke(blow, arc(x, y - lift, rx, ry, head - 128, head), 0, 1, wide, KEEN, peak=.82, cool=.55, blunt=.9)
            back = np.arange(60)[:, None] < y - lift
            far.c = np.where(blow.a & back, blow.c, far.c)
            near.c = np.where(blow.a & ~back, blow.c, near.c)
            b = math.radians(head)
            layer = far if math.sin(b) < 0 else near
            shard(layer, x + rx * math.cos(b), y - lift + ry * math.sin(b), math.degrees(math.atan2(ry * math.cos(b), -rx * math.sin(b))), 9, 3, tones('iron5 iron4'))
    return round_them(far, near, x, y)


def cold_cry(i):
    """A breath drawn in, then the cry: one torn front of cold goes out over the ground, and leaves their breath standing in
    the air behind it."""
    x, y = 48, 50
    behind, front = Cel(96, 76), Cel(96, 76)
    X, Y = field(front)
    turn, far = np.arctan2((Y - y + 4) * 2, X - x), np.hypot(X - x, (Y - y + 4) * 2)
    back = Y < y - 4
    if i < 2:  # drawn in
        for q in range(7):
            a = TURN * (q + .3) / 7
            r = (32, 18)[i] + 4 * (q % 3)
            stroke(behind if math.sin(a) < 0 else front, line(x + r * math.cos(a), y - 10 + r * .5 * math.sin(a), x + (r - 11) * math.cos(a), y - 10 + (r - 11) * .5 * math.sin(a)), 0, 1, 2.2, BREATH, .3, both=True, cool=.4)
        return round_them(behind, front, x, y)
    k = (i - 2) / 6
    torn = lambda many, off: 1 - np.abs(((turn * many / TURN + off) % 1) * 2 - 1)  # teeth, none like the next
    for r, thick, tooth, codes, late in ((13 + 31 * ease(min(1, (i - 1) / 5)), (9, 10, 9, 7, 5, 3.4, 2)[i - 2], 9, BREATH, 0),
                                         (5 + 27 * ease(max(0, min(1, (i - 2) / 5))), (0, 6, 6, 5, 4, 2.6, 1.6)[i - 2], 5, BREATH[1:] + BREATH[3:], 3)):
        edge = r + tooth * (.6 * torn(11, .2 + late) * torn(3, .5) + .7 * torn(17, late) * torn(5, .1 + late)) * (1 - .5 * k)
        into = (edge - far) / max(thick, .1)
        mask = (into >= 0) & (into < 1) & (noise(96, 76, 4, 5 + late).T > max(0, k - .3) * 1.15)
        code = np.select([into < .22, into < .5, into < .78], codes[:3], codes[3])
        for layer, half in ((behind, back), (front, ~back)):
            layer.c = np.where(mask & half, code, layer.c)
    for q in range(9):  # what hangs behind it
        a = TURN * (q + .5) / 9
        r = 11 + 16 * ease(min(1, k * 1.2)) + 3 * (q % 3)
        if i > 3:
            puff(behind if math.sin(a) < 0 else front, x + r * math.cos(a), y - 4 + r * .5 * math.sin(a) - 7 * k, 2.4 + .7 * ((q * 5) % 3), 'mist', (1, 2, 4), max(0, k - .3) * 1.35, a)
    return round_them(behind, front, x, y)


GAITS = (  # a gallop: what each leg does, fore then hind, (knee, hoof) from the shoulder or the hip, and how high the back is
    (((7, -2), (14, -5)), ((5, -4), (11, -9)), ((-6, -4), (-14, -8)), ((-4, -5), (-11, -12)), 2),
    (((3, -6), (5, -14)), ((1, -6), (-2, -13)), ((-1, -6), (-7, -10)), ((1, -6), (-3, -12)), 0),
    (((4, -4), (-1, -9)), ((2, -6), (-4, -10)), ((4, -6), (7, -13)), ((3, -7), (3, -14)), 1),
    (((7, 0), (6, -6)), ((5, -2), (2, -7)), ((0, -7), (-2, -15)), ((-2, -7), (-6, -15)), 2),
)


def rider(cel, x, foot, i, lance=True, flag=False, k=1.):
    """One of those who rode out and didn't ride back, at the gallop: `i` the step they're at. Only what they carried has kept
    its colour."""
    fa, fb, ha, hb, up = GAITS[i % 4]
    y = foot - 15 - up
    ghost, light, red, man = (Cel(cel.w, cel.h) for _ in range(4))

    def limb(where, tone, spine, wide):
        where.fill(ribbon(where, np.array(spine, float), lambda u: float(np.interp(u, np.linspace(0, 1, len(wide)), wide)), .5), 'wraith', tone)

    def leg(root, joint, tone):
        (kx, ky), (hx, hy) = joint
        at = (x + root, y + 1)
        limb(ghost, tone, [at, (at[0] + kx, at[1] - ky), (at[0] + hx, at[1] - hy), (at[0] + hx + 2, at[1] - hy + .6)], (4.6, 2.6, 1.6, 1.8))
    lag = math.sin(TURN * i / 4)
    leg(8, fb, 1), leg(-8, hb, 1)
    limb(ghost, 2, [(x - 11, y - 1), (x - 4, y + .4), (x + 4, y + .4), (x + 10, y - 2)], (8, 9.4, 9.6, 7))
    leg(8, fa, 2), leg(-8, ha, 2)
    limb(ghost, 2, [(x + 7, y - 2), (x + 12, y - 8), (x + 15, y - 12)], (8, 5.6, 4.4))
    limb(ghost, 2, [(x + 13.4, y - 12.6), (x + 18, y - 10), (x + 21.4, y - 7.4)], (5, 3.8, 2.8))
    limb(ghost, 2, [(x + 13, y - 13), (x + 12.4, y - 17)], (2.4, .8))
    for q, (dx, dy) in enumerate(((13, -14), (10, -10), (7, -6))):  # its mane, its tail
        limb(ghost, 3, [(x + dx, y + dy), (x + dx - 5, y + dy - 1 + lag), (x + dx - 9 - q, y + dy + 1.4 * lag)], (3, 2.4, .8))
    limb(ghost, 3, [(x - 12, y - 3), (x - 17, y - 4 - lag), (x - 23, y - 1 + 2 * lag)], (2.6, 3.6, .8))
    limb(man, 3, [(x - 1, y - 2), (x + .4, y - 9), (x + 1, y - 15)], (5.4, 6.2, 5.6))  # who rides it
    limb(man, 2, [(x - .6, y - 2), (x + 3.4, y + 2), (x + 2, y + 6.4)], (3.6, 2.8, 2))
    limb(man, 4, [(x + 1, y - 13), (x + 5, y - 9.6), (x + 9, y - 11.4)], (2.8, 2.4, 2))
    man.fill(disc(man, x + 3, y - 18.6, 3, 3.2), 'wraith', 3)
    man.fill(disc(man, x + 2.2, y - 19.4, 2.6, 2.4), 'wraith', 4)
    man.rect(round(x + 4), round(y - 19), round(x + 5), round(y - 19), C('wraith', 0))
    limb(man, 4, [(x + 1, y - 22), (x - 3, y - 23 + lag), (x - 7, y - 21 + lag)], (2, 2.6, .8))
    for layer, dark in ((ghost, 1), (man, 1)):
        body = layer.a
        layer.fill(body & ~move(body, 0, 1) & (layer.c != C('wraith', 1)), 'wraith', 4)
        layer.fill(body & ~move(body, 0, -1) & (layer.c == C('wraith', 2)), 'wraith', dark)
        layer.c = np.where(grow(body) & ~body, C('wraith', 0), layer.c)
    ghost = over(ghost, man)
    cloak = [(x - 1, y - 15), (x - 7, y - 14 + lag), (x - 14, y - 10 + 2 * lag), (x - 19, y - 11 - 1.5 * lag)]
    for wide, tone, off in (((5, 8, 8, 2), 2, 0), ((2, 3.4, 3, .8), 3, -1.6)):
        red.fill(ribbon(red, np.array(cloak, float) + (0, off), lambda u: float(np.interp(u, (0, .33, .7, 1), wide)), .5), 'ember', tone)
    if lance:
        tip = (x + 27, y - 26)
        way = np.linspace((x - 6, y - 8), tip, 40)
        light.fill(ribbon(light, way, lambda u: 1.9), 'wraith', 4)
        light.fill(ribbon(light, np.linspace((tip[0] - 3, tip[1] + 1.8), (tip[0] + 2.6, tip[1] - 1.6), 20), lambda u: 3.8 * math.sin(math.pi * (.15 + .85 * u))), 'iron', 5)
        pennon = [(tip[0] - 4, tip[1] + 1), (tip[0] - 10, tip[1] + 1.4 + lag), (tip[0] - 17, tip[1] + 1 - lag)]
        red.fill(ribbon(red, np.array(pennon), lambda u: 5 * (1 - u) ** .7, .5), 'ember', 3)
    if flag:
        light.rect(round(x) + 8, round(y) - 34, round(x) + 8, round(y) - 6, C('wraith', 4))
        for q in range(20):
            u = q / 19
            top = y - 34 + 1.6 * u * math.sin(TURN * (i / 4 - u))
            low = top + 14 - 7 * u * (u > .55)
            col = round(x + 6 - 21 * u)
            for row in range(round(top), round(low)):
                red.dot(col, row, C('gilt', 3) if row in (round(top), round(low) - 1) else C('ember', 3 if math.sin(TURN * (i / 4 - u) + 1.5) > -.2 else 2))
    for layer in (red, light):
        layer.c = np.where(grow(layer.a) & ~layer.a, C('wraith', 0), layer.c)
    whole = over(red, ghost, light) if not flag else over(ghost, light, red)
    eaten(whole, 1 - k, round(x) % 7 + 3, 3)
    before(cel, whole, C('wraith', 0))


RIDE = ((3, -17, 1, True), (-10, -2, 3, False), (5, 13, 0, False))


def last_ride(i):
    """All of them, once more, through the hero and over whoever stands before them; then the wind has them back."""
    x, y = 48, 72
    cel = Cel(96, 100)
    k = (.35, .72, 1, 1, 1, 1, 1, .74, .42, .16)[i]
    for dx, dy, step, flag in sorted(RIDE, key=lambda one: one[1]):
        px = x - 13 + dx + 3 * i
        rider(cel, px, y + dy, i + step, lance=not flag, flag=flag, k=k)
        for q in range(3):
            puff(cel, px - 12 + 11 * q, y + dy + 1, 2.4 + .5 * ((q + step) % 3), 'mist', (2, 3, 4), .15 + (1 - k) * .8, q + i)
    return round_them(cel, Cel(96, 100), x, y)  # they ride through the hero, who is seen through them


def lances(i):
    """Five lances, one after the other, out of nowhere; they hold, they burst, and a scrap of their red comes down last."""
    x, y = 40, 34
    cel, red = Cel(80, 64), Cel(80, 64)
    for q, (dy, lean, late) in enumerate(((-13, 5, 0), (-6, 2, .6), (0, 0, .2), (7, -2, .9), (13, -5, .5))):
        u = i - late
        if u < 0:
            continue
        tip = min(3 + 26 * (u + .6), 47 + 3 * (q % 2))
        if u < 4:
            back = max(2, tip - 40 + 5 * max(0, u - 1.4))
            stroke(cel, line(back, y + dy - lean * .8, tip, y + dy + lean * .3), 0, 1, 3.4 if u < 2 else 2.4, tones('mist5 wraith4 wraith3 wraith1'), peak=.82, both=True, cool=.6)
            if u < 3:
                shard(cel, tip + 1, y + dy + lean * .3, -math.degrees(math.atan2(-lean, 40)), 9, 4.4, tones('iron5 iron4 iron2'))
        else:  # splinters
            for w in range(3):
                far = 9 + (u - 3) * (6 + 2 * w)
                if u < 7:
                    shard(cel, 38 + far * .8 + 4 * w, y + dy * (1 + .1 * u) + (w - 1) * 4 - 3 * math.sin(math.pi * min(1, (u - 4) / 4)), (q * 47 + w * 70 + 40 * u) % 180, 7 - .9 * (u - 4), 2.2, tones('wraith4 wraith3 wraith1'))
    if 1 <= i < 5:  # where they strike
        go = i - 1
        for a in (-70, -38, -10, 22, 54, 80):
            b = math.radians(a)
            shard(cel, 47 + (6 + 7 * go) * math.cos(b), y + (6 + 7 * go) * math.sin(b), a, 12 - 2.6 * go, 4.4 - .9 * go, tones('mist5 iron4 wraith3'))
    if i > 3:
        for q, (sx, sy) in enumerate(((50, -16), (62, -4), (44, 8))):
            u = (i - 4) / 6
            px, py = sx + 9 * u + 3 * math.sin(3 * u + q), y + sy + 18 * u * u + 2
            if u < 1 - .12 * q:
                red.fill(ribbon(red, curve((px, py), (px - 3, py + 2 * math.sin(5 * u + q)), (px - 7 + 2 * u, py + 1)), lambda v: 4.2 * (1 - v) ** .6 * (1 - .5 * u), .5), 'ember', 3 - q % 2)
    red.outline()
    return over(cel, red)


SPEAR = ('.a.', '.aB', 'aaB', 'abB', 'abB', '.bB', '.g.')
BILL = ('..a...', '..a...', 'a.aB..', 'aaabb.', 'aabbbB', 'a.abBB', '..aB..', '..g...')
AXE = ('.aa.gg', 'aabbgg', 'abbbgg', 'abbBgg', '.abBgg', '..B.gg')
FIELD = (  # what stood on it: what, where on the ring, which ring, how high, its cloth, its late
    ('flag', .5, 1, 40, ('slate', (4, 3, 2, 1)), .2), ('flag', .36, 1, 37, ('ember', (3, 2, 2, 1)), 0), ('flag', .66, 1, 38, ('amber', (3, 2, 2, 1)), .4), ('flag', .235, 1, 34, ('moss', (4, 3, 2, 1)), .5), ('flag', .78, 1, 35, ('ash', (4, 3, 2, 1)), .1),
    ('spear', .43, 0, 29, None, .3), ('bill', .58, 0, 30, None, 0), ('spear', .3, 0, 27, None, .5), ('bill', .72, 0, 27, None, .2),
    ('axe', .15, 1, 17, None, .2), ('spear', .86, 1, 20, None, 0), ('axe', .92, 0, 13, None, .4), ('spear', .07, 1, 15, None, .6), ('axe', .81, 0, 16, None, .3), ('bill', .19, 0, 17, None, 0),
)


def hundred_wars(i):
    """A field after the battle comes up round the hero: the colours of everyone who was there, and what they carried. The wind
    goes through it once; then it is ash, from the near side to the far one."""
    x, y = 48, 76
    far, near, ash = Cel(96, 104), Cel(96, 104), Cel(96, 104)
    heads = {'spear': (SPEAR, 1), 'bill': (BILL, 2), 'axe': (AXE, 4)}
    steel = {'a': C('iron', 5), 'b': C('iron', 3), 'B': C('iron', 1), 'g': C('timber', 3)}
    order = sorted(((around(x, y, (24, 36)[ring], (10, 17)[ring], turn), what, high, worn, late, turn) for what, turn, ring, high, worn, late in FIELD), key=lambda one: one[0][1])
    for (px, py), what, high, worn, late, turn in order:
        up = float(np.interp(i - late, (0, 1, 2, 2.6, 3.2), (.12, .55, 1.1, .97, 1)))
        layer = far if py < y else near
        piece = Cel(96, 104)
        foot, bx = round(py), round(px)
        top = foot - round(high * up)
        if what == 'flag':
            pole(piece, bx, foot, top, False)
            cloth(piece, bx + .5, top + 2, 13, high * .56, i / 5 + late, ramp=worn[0], shades=worn[1], wind=3 + 2 * math.sin(i * .8 + late * 6), sway=1.1, swallow=.12, gold=False, torn=.4, seed=round(late * 10) + 2)
            piece.rect(bx - 7, top, bx + 8, top, C('timber', 4))
            piece.rect(bx - 7, top + 1, bx + 8, top + 1, C('timber', 2))
        else:
            pole(piece, bx, foot, top, False)
            rows, off = heads[what]
            piece.map(bx - off, top - (4 if what != 'axe' else 1), rows, steel)
        piece.c[foot + 1:] = -1
        piece.outline()
        gone = max(0, i - 6 - 1.4 * (1 - (py - y + 17) / 34)) / 2.1
        eaten(piece, gone, round(turn * 30) + 1)
        before(layer, piece, INK)
        if i < 4:
            for s_ in (-1, 1):
                puff(layer, px + 4 * s_, py + 1, 2.6 - .4 * i, *DUST, max(0, i - 1.4) / 2.6, s_)
        if 0 < gone < 1.1:  # what the wind takes of it
            for q in range(4):
                bit(ash, px + 5 * gone * (q + 1) + q, py - high * (.25 + .2 * q) - 6 * gone, 2 - (gone > .6), C('ash', 3 - q % 2))
    return over(round_them(far, near, x, y), ash)


def many(draw, n, **facts):
    frames = [draw(i) for i in range(n)]
    return {'frames': [clean(f) for f in frames if f.a.any()], 'glow': False, **facts}


SPELLS = {
    'slam': many(slam, 8, fps=18, at=[40, 24], ground=14),
    'skid': many(skid, 8, fps=18, at=[60, 22], ground=14, way='side'),
    'quake': many(quake, 10, fps=14, at=[48, 58], ground=14, strikes=2),
    'maw': many(maw, 10, fps=16, at=[26, 34], ground=14, strikes=1),
    'shields': many(shields, 12, fps=12, loop=True, at=[28, 22], ground=14),
    'bulwark': many(bulwark, 9, fps=16, at=[32, 32], ground=14),
    'wall_falls': many(wall_falls, 10, fps=15, at=[48, 52], ground=14, strikes=5),
    'rift': many(rift, 8, fps=16, loop=True, at=[20, 30], ground=14),
    'rift_out': many(rift_out, 10, fps=16, at=[20, 30], ground=14),
    'split': many(split, 12, fps=16, at=[28, 54], ground=14, strikes=2),
    'war_banner': many(planted_banner, 12, fps=12, loop=True, at=[35, 62]),
    'old_banner': many(old_banner, 12, fps=12, loop=True, at=[35, 58]),
    'gust': many(gust, 8, fps=16, at=[40, 26], ground=14),
    'whirl': many(whirl, 8, fps=18, loop=True, at=[40, 32], ground=14),
    'cold_cry': many(cold_cry, 9, fps=16, at=[48, 36], ground=14, strikes=3),
    'last_ride': many(last_ride, 10, fps=17, at=[48, 58], ground=14, way='side', strikes=3),
    'lances': many(lances, 10, fps=18, at=[46, 34], way='side', strikes=1),
    'hundred_wars': many(hundred_wars, 10, fps=12, at=[48, 62], ground=14, strikes=2),
}
