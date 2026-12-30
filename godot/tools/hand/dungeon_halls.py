"""The halls that stop whoever walks in (scripts/features/deep_halls): the ice cave's frozen fall, the day behind it, and the
chasm under the shafts' chain bridge: its near rock, a gallery far down, the bottom, and what crosses it.
python dungeon_halls.py   packs dungeon_halls.png, _lit.png and .json in assets/world."""
from dungeon_things import *
import json
import os

ICE, ROCK = 'ice', 'glacier'
WIDE, TALL = 128, 124
MID = 62
# Where it breaks on its way down, west and east of its middle: [from this row, this far out].
WEST = [(4, 17), (10, 22), (36, 25), (43, 38), (70, 42), (77, 53), (112, 56), (123, 60)]
EAST = [(2, 13), (8, 20), (18, 22), (25, 35), (58, 39), (88, 42), (94, 54), (112, 56), (123, 60)]
# What hangs from each break: [west end, east end, row, the shortest and the longest, how many, how thick], the farthest first.
BUNDLES = [(-20, 19, 5, 46, 88, 9, 5.4), (16, 34, 21, 40, 74, 6, 4.6), (-36, -15, 39, 34, 64, 7, 5.0), (-16, 21, 68, 32, 50, 9, 4.8), (-52, -31, 74, 26, 42, 7, 4.4), (33, 52, 91, 16, 28, 6, 4.2)]


def behind(w, h):
    """How much of the day comes through, in tones: most a little off its middle, where the ice is thinnest, none at its sides."""
    yy, xx = np.mgrid[0:h, 0:w].astype(float)
    far = np.hypot((xx - MID - 6) / 52., (yy - 54) / 76.) + (noise(h, w, 13, 71, 30) - .5) * .42
    return np.select([far < .25, far < .47, far < .7, far < .93], [5, 4, 3, 2], 1)


def column(c, day, x, half, top, tip, seed):
    """One column of it, from a round shoulder to its point: the day runs down its heart, its sides bend it away."""
    g = rng(seed)
    end, lean = float(g.uniform(18, 34)), float(g.uniform(-1.6, 1.6))
    vein = float(g.uniform(-.1, .5))
    for y in range(int(top), int(tip) + 1):
        left, gone = tip - y, y - top
        wide = half * min(1., (left / end) ** .7 if left < end else 1.) * min(1., np.sqrt((max(gone, 0) + .3) / 5.)) * (1 + .09 * np.sin(y * .13 + seed))
        mid = x + lean * gone / max(tip - top, 1)
        for i in range(int(np.ceil(mid - wide)), int(np.floor(mid + wide)) + 1):
            if not (0 <= i < c.w and 0 <= y < c.h):
                continue
            u = (i - mid) / max(wide, 1.)
            by = 1 if gone < 2.2 + 1.5 * abs(u) or -.95 < u < -.62 and gone < 26 else -2 if u > .7 else 0 if abs(u - vein) < .2 else -1
            t = day[y, i] + by
            c.dot(i, y, C(ICE, max(0, min(5, t))) if day[y, i] > 1 else C(ROCK, max(0, min(4, t + 1))))


SALMON = ['.......aa..', '......abba.', '.....abbbc.', '....abbbbc.', '..daabbbc..', '...abbbbcd.', '..abbbbc...', '..abbbcd...', '..abbc.....', '.dabbc.....', '..bbc......', '..bc.......', '.bbbc......', 'bb..bb.....', 'b.....b....']


def fall():
    c = Cel(WIDE, TALL)
    day = behind(WIDE, TALL)
    yy, xx = np.mgrid[0:TALL, 0:WIDE].astype(float)
    wander = (noise(TALL, 2, 7, 5) - .5) * 6
    west = np.interp(np.arange(TALL), *zip(*WEST)) + wander[:, 0]
    east = np.interp(np.arange(TALL), *zip(*EAST)) + wander[:, 1]
    top = 5 + 3.4 * np.abs(np.sin(xx * .19 + 1)) + np.abs(xx - MID) * .12
    body = (xx > MID - west[:, None]) & (xx < MID + east[:, None]) & (yy > top) & (yy < TALL - 2)
    c.fill(body, ICE, np.clip(day, 1, 5))
    c.fill(body & (day < 2), ROCK, 2)
    g = rng(12)
    for n, (x0, x1, row, short, long, many, thick) in enumerate(BUNDLES):
        xs = np.linspace(x0, x1, many) + g.uniform(-1.6, 1.6, many)
        for k in g.permutation(many):
            start = row + float(g.uniform(-5, 7))
            column(c, day, MID + float(xs[k]), thick * float(g.uniform(.55, 1.15)), start, min(start + float(g.uniform(short, long)), TALL - 3), 100 * n + int(k))
    # A pane of it is clear, and what is in it was on its way up.
    pane = ellipse(TALL, WIDE, 71, 60, 7.6, 14)
    c.fill(pane, ICE, 4); c.fill(pane & ~move(pane, 1, 1), ICE, 5); c.fill(pane & ~move(pane, -1, -1), ICE, 3)
    c.map(66, 53, SALMON, {'a': C(ICE, 2), 'b': C(ICE, 1), 'c': C(ROCK, 1), 'd': C(ICE, 2)})
    # Its foot follows the rock's, higher at its sides, and what has come off it since lies there.
    low = TALL - 4 - 10 * np.abs((np.arange(WIDE) - MID) / 60.) ** 2.2 + (noise(1, WIDE, 9, 44) [0] - .5) * 3
    c.c = np.where(yy > low, -1, c.c)
    c.fill(c.a & (yy > low - 2.2), ICE, np.clip(day + 1, 1, 5))
    for x, wide, high, tip in ((9, 7, 9, 2), (17, 9, 6, -3), (30, 6, 5, 2), (95, 7, 5, -2), (108, 10, 8, 3), (117, 7, 6, -2)):
        y = low[x] + 2
        block = poly(TALL, WIDE, [(x - wide / 2., y), (x - wide * .42 + tip, y - high * .7), (x + tip * .6, y - high), (x + wide * .45, y - high * .55), (x + wide / 2., y)])
        lit = block & (xx < x + tip * .3 + (yy - y) * .3)
        c.fill(block, ICE, 1); c.fill(lit, ICE, 3); c.fill(block & ~move(block, 0, 1), ICE, 4)
    ice = c.a.copy()
    # The cleft it comes down in, in the shade of its own rock.
    c.outline(C(ROCK, 0))
    for k in range(2):
        c.fill(grow(c.a) & ~c.a & (yy < TALL - 20 - k * 5), ROCK, 0)
    c.glow = np.where(ice, c.c, -1)
    return framed(c), {'foot': [MID + 1, TALL], 'cells': [0, 0], 'lies': 'stand'}


def spill():
    """What ran on over the floor before it stopped too: one sheet of ice, its edge in lobes, a long crack or two."""
    w, h = 150, 40
    c = Cel(w, h)
    yy, xx = np.mgrid[0:h, 0:w].astype(float)
    far = np.hypot((xx - w / 2.) / 72., (yy + 2) / 37.) + (noise(h, w, 17, 31, 9) - .5) * .5 + (noise(h, w, 6, 33, 4) - .5) * .16
    ice = tidy(np.where(far < .97, 1, 0), np.ones((h, w), bool), 1) > 0
    ice[:, :1] = ice[:, -1:] = False; ice[-1:] = False; ice[:1] = False
    t = np.select([far < .36, far < .66], [3, 2], 1)
    c.fill(ice, ICE, t)
    c.fill(ice & ~move(ice, 0, -1), ICE, 4); c.fill(ice & ~move(ice, 0, -2) & move(ice, 0, -1), ICE, 0)
    for x, y, way, long in ((34, 12, 1, 30), (96, 9, -1, 26), (70, 22, 1, 34), (118, 17, 1, 14)):
        g = rng(x)
        for k in range(long):
            c.dot(x, y, C(ICE, min(5, int(t[min(int(y), h - 1), min(int(x), w - 1)]) + 2)) if ice[min(int(y), h - 1), min(int(x), w - 1)] else -1)
            x += 1; y += way * (g.random() < .3)
    c.c = np.where(ice, c.c, -1)
    # The fall in it: threads of its light, straight down as any reflection's, the long ones under where the day comes through.
    g, x = rng(64), 12
    while x < w - 12:
        off = abs(x - w / 2. - 5) / 62.
        y0 = 3 + int(g.integers(0, 4))
        end = int(33 * (1 - min(off, 1.) ** 1.5) * g.uniform(.35, 1.))
        gap = int(g.integers(y0 + 5, y0 + 19))
        for j in range(y0, min(end, h - 2)):
            if ice[j, x] and j not in (gap, gap + 1):
                c.glow[j, x] = C(ICE, 3 if off < .3 and j < end * .55 else 2 if j < end * .8 else 1)
        x += int(g.integers(2, 6))
    return framed(c), {'foot': [w // 2 + 1, 1], 'cells': [0, 0], 'lies': 'floor'}


# ---- the shafts' chasm. Its cells on the map (maps-src/shafts.txt), row: [from, to], the bridge's with them, from the cell (29, 12).
HOLE = {13: [(32, 34), (40, 40)], 14: [(30, 44)], 15: [(30, 45)], 16: [(30, 45)], 17: [(35, 45)], 18: [(41, 44)]}
FLOORS = {13: (35, 39), 12: (32, 40), 18: (35, 38)}  # the open floor its rim breaks off from
AT, CELLS = (29, 12), (18, 8)
UNDER = 8  # how far under the rock's own line it goes on


def strip_of(piece):
    """A strip of the mine's rock off its packed sheet, back in the paintbox's codes."""
    sheet = os.path.join(WORLD, 'dungeon_mine')
    x, y, w, h = json.load(open(sheet + '.json'))[piece]['at']
    rgb = np.asarray(Image.open(sheet + '.png').convert('RGB'))[y + 1:y + h - 1, x + 1:x + w - 1].astype(int)
    codes = np.arange(len(DAY))
    flat = rgb.reshape(-1, 3)
    return codes[np.abs(flat[:, None] - DAY[None].astype(int)).sum(2).argmin(1)].reshape(rgb.shape[:2])


def cells_of():
    m = np.zeros((CELLS[1], CELLS[0]), bool)
    for row, runs in HOLE.items():
        for a, b in runs:
            m[row - AT[1], a - AT[0]:b - AT[0] + 1] = True
    return m


def rim():
    """The hole and its near rock: it breaks off under the floor's edge, goes down two men deep, and stops at a ledge."""
    w, h = CELLS[0] * 16, CELLS[1] * 16
    hole = np.kron(cells_of(), np.ones((16, 16))) > 0
    floor = np.zeros((h, w), bool)
    for row, (a, b) in FLOORS.items():
        floor[(row - AT[1]) * 16:(row - AT[1] + 1) * 16, (a - AT[0]) * 16:(b - AT[0] + 1) * 16] = True
    wide = hole.copy()
    for _ in range(UNDER):
        wide = grow(wide)
    wide &= ~floor
    wander = np.round((noise(1, w, 6, 81)[0] - .5) * 5).astype(int)
    out = np.zeros_like(wide)
    for x in range(w):  # the floor's edge crumbles, a pixel or two, over the dark alone
        out[:, x] = wide[:, x]
    near, void = Cel(w, h), Cel(w, h)
    rock = strip_of('wall_low')
    yy, xx = np.mgrid[0:h, 0:w]
    top = np.where(out.any(0), out.argmax(0), h)
    deep = 17 + np.round((noise(1, w, 13, 82)[0] - .5) * 9 + (noise(1, w, 4, 83)[0] - .5) * 5).astype(int)
    for x in range(w):
        if top[x] == h:
            continue
        under_floor = top[x] > 0 and floor[top[x] - 1, x]
        y0 = top[x] + (0 if under_floor else UNDER)
        for y in range(top[x], h):
            if not out[y, x]:
                continue
            j = y - y0
            down = deep[x] - (0 if under_floor else 8)
            if j < down:
                code = rock[(j + 22) % rock.shape[0], (x + 40) % rock.shape[1]]
                near.dot(x, y, shift(code, -max(0, (j - 2) // 6)))
                if j >= down - 2:
                    near.dot(x, y, C('pit', 2 if j == down - 2 else 0))
            else:
                void.dot(x, y, C('jet', 0))
        if under_floor:
            near.dot(x, top[x] - 1, C('pit', 3 if noise(1, w, 5, 84)[0][x] > .62 else 4)); near.dot(x, top[x], C('ink', 0))
    # The floor on its far side, seen from over it: an edge, and nothing under.
    for y in range(1, h):
        for x in range(w):
            if floor[y, x] and out[y - 1, x]:
                near.dot(x, y - 1, INK); void.dot(x, y - 1, -1); near.dot(x, y, C('pit', 4)); near.dot(x, y + 1, C('pit', 3 if (x * 3) % 7 > 2 else 2))
    facts = {'foot': [1, 1], 'cells': [0, 0], 'lies': 'floor'}
    return framed(near), framed(void), facts


def gallery(w=334, h=164):
    """A gallery cut in the far side, a long way down: its props, its mouths, a ladder, the plank they walked on. Small, as it is far."""
    c = Cel(w, h)
    rock = strip_of('wall')
    yy, xx = np.mgrid[0:h, 0:w]
    edge = 90 + np.round((noise(1, w, 17, 91)[0] - .5) * 9 + (noise(1, w, 5, 92)[0] - .5) * 5).astype(int)
    c.c = np.where(yy < edge[None], np.take(rock, (yy // 1 % rock.shape[0]) * rock.shape[1] + (xx + 17) % rock.shape[1]), -1)
    c.shade(yy > edge[None] - 9, -1)
    for y0, tall in ((76, 12),):
        g = rng(y0)
        c.fill((yy >= y0 - tall - 1) & (yy <= y0) & c.a, 'pit', 0)  # the way itself, cut back into the rock
        for x in range(6, w - 6, 1):
            c.dot(x, y0 - tall - 2 - (noise(1, w, 8, 93)[0][x] > .55), C('pit', 1))
        x = 8
        while x < w - 14:
            for k, t in enumerate((4, 2)):
                c.rect(x + k, y0 - tall, x + k, y0, C(T, t))
            step = int(g.integers(19, 27))
            c.rect(x - 3, y0 - tall - 1, x + step - 5, y0 - tall - 1, C(T, 4)); c.rect(x - 3, y0 - tall, x + step - 5, y0 - tall, C(T, 2))
            if g.random() < .4:  # a mouth, going on into the rock
                c.fill(ellipse(h, w, x + step / 2, y0 - 2, 5, 8) & (yy <= y0), 'ink', 0)
            x += step
        c.rect(2, y0 + 1, w - 3, y0 + 1, C(T, 5)); c.rect(2, y0 + 2, w - 3, y0 + 2, C(T, 2)); c.rect(2, y0 + 3, w - 3, y0 + 3, INK)
        for x in range(9, w - 6, 13):
            c.dot(x, y0 + 1, C(T, 2)); c.dot(x + 5, y0 + 4, C(T, 2)); c.dot(x + 4, y0 + 5, C(T, 1))
    for x in (96, 243):  # ladders on down
        for y in range(79, 104):
            c.dot(x, y, C(T, 4)); c.dot(x + 4, y, C(T, 2))
            if y % 3 == 0:
                c.rect(x, y, x + 4, y, C(T, 4))
    c.c[0] = c.c[-1] = -1; c.c[:, 0] = c.c[:, -1] = -1
    return framed(c), {'foot': [1, 1], 'cells': [0, 0], 'lies': 'floor', 'way': [12, 76, w - 14]}


def bottom(w=378, h=196):
    """The bottom, if it is one: beds of dark rock, and between them a thread of the seam that has never gone out."""
    c = Cel(w, h)
    yy, xx = np.mgrid[0:h, 0:w].astype(float)
    beds = noise(h, w, 40, 95, 7) * .7 + noise(h, w, 12, 96, 4) * .3 + (yy / h - .5) * .5
    c.fill(np.ones((h, w), bool), 'pit', np.select([beds < .34, beds < .5, beds < .64], [2, 1, 2], 1))
    c.fill(tidy(np.where((beds > .49) & (beds < .52), 1, 0), np.ones((h, w), bool), 1) > 0, 'pit', 0)
    run = 127 + 5 * np.sin(np.arange(w) * .031 + 1.) + (noise(1, w, 11, 97)[0] - .5) * 13
    thick = 1.2 + 2.6 * noise(1, w, 15, 98)[0]
    for x in range(w):
        for y in range(int(run[x] - thick[x] - 2), int(run[x] + thick[x] + 3)):
            far = abs(y - run[x]) / thick[x]
            t = 4 if far < .45 else 3 if far < .8 else 2 if far < 1.15 else 1 if far < 1.7 else None
            if t is not None and 0 <= y < h:
                c.dot(x, y, C('ember', t))
                if t > 1:
                    c.glow[y, x] = C('ember', min(5, t + 1))
    c.c[0] = c.c[-1] = -1; c.c[:, 0] = c.c[:, -1] = -1
    return framed(c), {'foot': [1, 1], 'cells': [0, 0], 'lies': 'floor'}


LINKS = ['ab', 'ab', 'ab', '.b', '.c', '.b']


def chain(c, pts):
    """Iron links along `pts`, one flat, one on its edge."""
    for k, (x, y) in enumerate(pts):
        c.map(int(round(x)) - 1, int(round(y)), [LINKS[k % 6]], {'a': C('blackiron', 5), 'b': C('blackiron', 3), 'c': C('rust', 2)})


def bridge(w=48, long=74):
    """Boards on two chains, over all that: the line ran on it once. Two are newer than the rest, one is short, one has split."""
    c = Cel(w, long + 30)
    y0, g = 26, rng(5)
    left, right = 9, 38
    y = y0
    n = 0
    while y < y0 + long - 5:
        a, b = left + int(g.integers(-1, 2)), right + int(g.integers(-1, 2))
        ramp, t = ('drift', 3) if n in (3, 9) else (T, 4 if n % 3 else 3)
        if n == 6:
            b -= 7
        c.rect(a, y, b, y + 4, C(ramp, t)); c.rect(a, y, b, y, C(ramp, t + 1)); c.rect(a, y + 3, b, y + 4, C(ramp, t - 1)); c.rect(a, y + 4, b, y + 4, C(ramp, t - 2))
        for _ in range(3):  # its grain
            x = int(g.integers(a + 2, b - 8)); c.rect(x, y + 1 + int(g.integers(0, 2)), x + int(g.integers(3, 8)), y + 1, C(ramp, t - 1))
        if n == 8:
            c.line(a + 12, y, a + 19, y + 4, INK)
        for x in (left + 9, right - 9):  # the bolts of the rails it carried
            c.dot(x, y + 1, C('rust', 3)); c.dot(x, y + 2, C('rust', 1))
        c.rect(a, y + 5, b, y + 5, INK)
        y += 6; n += 1
    for side, x in ((-1, left - 2), (1, right + 2)):  # what carries it, and what one holds on to
        c.rect(x - 1, y0, x, y0 + long - 6, C('blackiron', 2)); c.rect(x - 1, y0, x - 1, y0 + long - 6, C('blackiron', 3))
        hand = []
        for k in range(long - 2):
            s = k / (long - 3.)
            high = 10 + 13 * (2 * s - 1) ** 2
            hand.append((x + side * (1.5 + 2.2 * np.sin(np.pi * s)), y0 + k - high))
        for k in range(8, long - 8, 11):
            hx, hy = hand[k]
            c.line(round(hx), round(hy), x, y0 + k, C('blackiron', 3))
        chain(c, hand)
    return framed(c), {'foot': [25, 27], 'cells': [0, 0], 'lies': 'floor'}


def bridge_post(lamp):
    """What it hangs from: half a tree, let into the rock and strapped, the chain round it twice; on two of them a lantern."""
    c = Cel(26, 46)
    x = 9
    for i, t in enumerate((3, 5, 4, 4, 3, 2, 1)):
        c.rect(x + i, 8, x + i, 42, C(T, t))
    c.rect(x + 1, 6, x + 5, 7, C(T, 5)); c.rect(x, 8, x + 6, 8, C(T, 3))
    for y, n in ((12, 7), (24, 9), (35, 5)):
        for j in range(n):
            c.dot(x + 3 + (j > n // 2), y + j, C(T, 1))
    for y in (17, 19, 31):  # the chain's turns, and the strap at its foot
        c.rect(x - 1, y, x + 7, y + 1, C('blackiron', 3)); c.rect(x - 1, y, x + 3, y, C('blackiron', 5)); c.rect(x + 6, y, x + 7, y + 1, C('blackiron', 1))
    for a, b, high, t in ((x - 5, x, 5, 3), (x + 5, x + 11, 4, 2), (x - 1, x + 6, 3, 4)):  # stones packed round it
        stone(c, [(a, 43), (a + 1, 43 - high), (b - 1, 42 - high), (b, 43)], 'pit', t, 900 + a, turn=.4, chip=.4)
    if lamp:
        c.rect(x + 7, 11, x + 13, 11, C('blackiron', 4)); c.rect(x + 7, 12, x + 11, 12, C('blackiron', 2))
        lantern(c, x + 9, 12)
        return stand(c, flame=[x + 12, 18])
    return stand(c)


def walker(frame):
    """Somebody down there, as big as a thumb: a hat, a coat, a lantern held out."""
    c = Cel(12, 13)
    legs = (['.kk.', '.k.k'], ['.kk.', '.kk.'], ['.kk.', 'k.k.'], ['.kk.', '.kk.'])[frame]
    c.map(3, 2, ['.hh.', 'hhhh', '.ss.', '.cc.', 'cccc', 'cccc', '.ccc'] + legs, {'h': C('khaki', 2), 's': C('skin', 2), 'c': C('woad', 1), 'k': C('soot', 1)})
    return framed(c)


def halls():
    near, void, facts = rim()
    return {'fall': fall(), 'spill': spill(), 'chasm_near': (near, facts), 'chasm_void': (void, facts), 'chasm_gallery': gallery(), 'chasm_bottom': bottom(),
            'chain_bridge': bridge(), 'bridge_post': bridge_post(False), 'bridge_post_lamp': bridge_post(True),
            'walker': ([walker(k) for k in range(4)], {'foot': [6, 11], 'cells': [0, 0], 'lies': 'stand'})}


if __name__ == '__main__':
    pack('dungeon_halls', halls())
