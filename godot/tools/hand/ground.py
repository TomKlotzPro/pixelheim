"""The ground of the world, for shaders/meadow.gdshaderinc: no picture of a field, but what its shader lays it from.

python -B ground.py   writes godot/assets/world/land_*.png:
  land_shapes  the broad shapes, 4 art pixels a texel, seamless: red the grass's drifts, green how trodden a road's
               stretch is, blue how its edge swings, alpha the snow's crests (over a half the slope the wind and the
               light come up, under it the shade behind);
  land_grain   an art pixel a texel, seamless: red the drifts' ragged borders (a tuft tall and a blade wide), green a
               road's clods, blue an edge's fray (its top five bits) and how tall the blade there stands (its low three);
  land_sheet   the marks, what lies on it, a tone or a colour of the marks' row a pixel (CODE apart): red tufts, 32 px blocks from
               bare (top row) to thick, green the ash's cracks, 128 px blocks, blue who crossed the snow, 64 px;
               its right half what lies on a road, red, 32 px blocks (EARTHLY: its earth's tones by how far off they are,
               stones, blades), where feet pass over where they don't, green what miners left on Blackiron's ground, 128 px,
               blue what the fire left on the ash, 64 px; right of that, 32 px blocks from one or two (top row)
               to a drift, red autumn's leaves, green spring's new flowers; under them, on the same sheet (a browser's shader reads eight pictures at most),
  the stones   the pavings (LOOKS, streets.gd's order) and the hoed soil, 128 px each, seamless: red what a pixel is of
               its stone (0 what lies under, 1 the joint, 2 its shaded side, 3..5 its face, 6 its lit side, 7 a gleam),
               green and blue how far its stone's middle is (16 more, by 8): a stone is laid whole where its middle is;
               right of them the rock that walls the maps and the rivers' banks, 256 px (crags.py);
  the inks     and last a row a country of the land (LANDS), a column a tone, then the marks' (the meadow's, the road's, the
               fire's, the miners'), the stones', the moss's, the stubble's, the char's, the year's
               and the burnt rock's:
               kit.py's own colours, so no shader names one.
Nothing in a block touches its border, so the shader deals them by a hash, mirrored or not, and no field repeats.

And the plan the land lies by: ground.png, a tile for each way four cells' grounds meet at a corner, and ground.json, which
tile that is (PunySheet): "the ground's at the top left, the top right, the bottom right, the bottom left" -> its tiles.
"""
import crags
from kit import *

# A ground's code on the plan: what the shaders know it by (paintbox.gdshaderinc's PLAN_*, written by water.py) and draw
# the ground itself over, so that none of them is seen bare but the water, past a map's last cell. Earth's is yellower than
# any earth of ours: is_dirt (open_ground.gdshaderinc) tells it so. Of the trees only where they stand is read.
PLAN = {'grass': C('grass', 3), 'dirt': C('thatch', 3), 'sand': C('sand', 3), 'water': C('water', 2)}
# (Rock stands on the grass, drawn by cliffs.gdshaderinc; how deep a sea lies is sea.gdshaderinc's.)
CODES = {**PLAN, 'cliff': PLAN['grass'], 'trees': PLAN['grass'], **{w: PLAN['water'] for w in ('river', 'seawater-light', 'seawater-medium', 'seawater-deep')}}
# A row of the plan: a ground, the one that meets it, and how far past its cells that one reaches, in pixels (a road's
# shoulders, a beach's rim, water under the rock it washes).
PAIRS = [('grass', 'dirt', 5.5), ('grass', 'sand', 4.5), ('grass', 'cliff', 0), ('grass', 'river', 4), ('sand', 'seawater-light', 4),
         ('seawater-light', 'seawater-medium', 0), ('seawater-medium', 'seawater-deep', 0), ('air', 'trees', 0)]

LANDS = ['dry', 'dryish', 'grass', 'deepish', 'deep', 'peat', 'snowfield', 'ashfield', 'earth', 'rime', 'cinders', 'soil', 'pool', 'minefield', 'underwood', 'orefield', 'coalfield', 'ochrefield']
MARKS = [C('plaster', 5), C('thatch', 5), C('thatch', 3), C('red', 2), C('lilac', 2), C('lilac', 1), C('flame', 0), C('flame', 2)]
WHITE, GOLD, OCHRE, RED, LILAC, VIOLET, EMBER, FLARE = range(8, 16)
STONES = [C('stone', t) for t in (1, 2, 3, 4, 5)] + [C('grass', 2), C('grass', 3), C('grass', 4)]
BURNT = [C('ember', 1), C('flame', 0), C('flame', 1), C('flame', 2), C('blackstraw', 2), C('blackstraw', 3), C('blackstraw', 4), C('char', 5)]
MINED = [C('rust', 1), C('rust', 2), C('rust', 3), C('tar', 1), C('tar', 2), C('tar', 3), C('blackiron', 0), C('blackiron', 4)]
LOOKS = {  # joint, shaded side, three of its face, lit side, gleam
    'gravel':    [('earth', 3), ('earth', 3), ('rime', 3), ('plaster', 2), ('stone', 4), ('plaster', 3), ('stone', 5)],
    'cobbles':   [('stone', 2), ('rime', 2), ('rime', 3), ('stone', 3), ('stone', 3), ('stone', 4), ('stone', 5)],
    'flags':     [('stone', 2), ('rime', 2), ('rime', 3), ('stone', 3), ('stone', 3), ('stone', 4), ('stone', 5)],
    'sandstone': [('earth', 3), ('earth', 4), ('earth', 5), ('plaster', 3), ('plaster', 3), ('plaster', 4), ('plaster', 5)],
    'mossy':     [('rime', 2), ('stone', 3), ('rime', 3), ('rime', 4), ('stone', 4), ('stone', 4), ('rime', 5)],
    'setts':     [('boulder', 1), ('ashfield', 2), ('ash', 2), ('ashfield', 3), ('ashfield', 3), ('ashfield', 4), ('ashfield', 5)],
    'basket':    [('earth', 3), ('earth', 3), ('earth', 4), ('earth', 4), ('timber', 4), ('earth', 5), ('plaster', 4)],
    'soil':      [('soil', 1), ('soil', 1), ('soil', 2), ('soil', 2), ('soil', 3), ('soil', 4), ('soil', 5)],
}
CODE = 16  # between two codes in a channel: 0 nothing, 1..7 a tone of the land's (tone + 1), 8..15 a mark
N = 256


def wrapped(scale, seed, sy=None, warp=0.0, n=N):
    """noise() that comes round every `n`: 0..1, stretched to its full reach."""
    sy = sy or scale
    nx, ny = max(2, round(n / scale)), max(2, round(n / sy))
    g = rng(seed).random((ny, nx))
    y, x = np.mgrid[0:n, 0:n].astype(float)
    if warp:
        a = 2 * np.pi / n
        x, y = x + warp * np.sin(y * a * 3 + seed) + warp * .5 * np.sin(y * a * 7), y + warp * .5 * np.sin(x * a * 4 + seed * 2)
    x, y = x / n * nx, y / n * ny
    xi, yi = np.floor(x).astype(int), np.floor(y).astype(int)
    fx, fy = x - xi, y - yi
    fx, fy = fx * fx * (3 - 2 * fx), fy * fy * (3 - 2 * fy)
    at = lambda j, i: g[j % ny, i % nx]
    v = (at(yi, xi) * (1 - fx) + at(yi, xi + 1) * fx) * (1 - fy) + (at(yi + 1, xi) * (1 - fx) + at(yi + 1, xi + 1) * fx) * fy
    return (v - v.min()) / (v.max() - v.min())


def byte(v):
    return np.clip(np.round(v * 255), 0, 255).astype(np.uint8)


def shapes():
    """At 4 art pixels a texel: scales in art pixels over 4."""
    drift = .72 * wrapped(62 / 4, 5, 32 / 4, 3) + .28 * wrapped(150 / 4, 6, 90 / 4, 5)
    worn = .74 * wrapped(44 / 4, 8, 22 / 4, 2) + .26 * wrapped(96 / 4, 21, 60 / 4, 3)
    swing = .7 * wrapped(74 / 4, 3) + .3 * wrapped(38 / 4, 13)
    crests = snowdrifts().reshape(N, 4, N, 4).mean(axis=(1, 3))
    # An import takes a clear texel's colours from its neighbours: none is.
    return np.dstack([byte((v - v.min()) / (v.max() - v.min())) for v in (drift, worn, swing)] + [byte(LEAST + (1 - LEAST) * crests)])


LEAST = 1 / 8  # the alpha the deepest shade behind a crest is told by


def smooth(v):
    v = np.clip(v, 0, 1)
    return v * v * (3 - 2 * v)


def crested(size, rows, slant, bend, shade, light, stands, seed, knot):
    """Crests across a seamless square of `size`: `rows` of them down it, each climbing `slant` rows as it crosses,
    so that they are one line wound round it, whose height rises and dies along its length (`stands`: from which to
    which of its noise, knots `knot` px apart). Returns the shade behind it and the light on it, 1 at the crest to 0
    that share of a row (`shade`, `light`) off."""
    y, x = np.mgrid[0:size, 0:size]
    across = y / size * rows + x / size * slant + bend
    line = np.floor(across).astype(int)
    past = across - line
    knots = rng(seed).random(round(size * rows / knot))
    at = np.arange(size * rows) / (size * rows) * len(knots)
    i = np.floor(at).astype(int)
    tall = knots[i] + (knots[(i + 1) % len(knots)] - knots[i]) * smooth(at - i)
    tall = smooth((tall - stands[0]) / (stands[1] - stands[0]))
    turn = pow(slant, -1, rows)
    height = lambda line: np.maximum(tall[(-line * turn % rows) * size + x], 1e-3)
    return np.clip(1 - past / (shade * height(line)), 0, 1), np.clip(1 - (1 - past) / (light * height(line + 1)), 0, 1)


def snowdrifts():
    """The snow as the wind left it, an art pixel a texel, 4 N a side: 1 on a crest's lit side falling to a half where
    it lies flat, 0 in the shade right behind a crest rising to a half as that runs out."""
    size = 4 * N
    bend = 1.7 * wrapped(300, 31, 210, n=size) + .55 * wrapped(118, 32, 80, n=size) + .17 * wrapped(37, 33, 26, n=size)
    shade, light = crested(size, 13, 2, bend, .46, .62, (.36, .80), 34, 118)
    # Small ripples along the same wind, where no drift lies.
    far, near = crested(size, 41, 7, 3 * bend + .5 * wrapped(60, 36, 40, n=size), .5, .5, (.56, 1.0), 37, 44)
    calm = np.clip(1 - 2.2 * np.maximum(shade, light), 0, 1)
    return .5 + .5 * np.maximum(light, .62 * near * calm) - .5 * np.maximum(shade, .46 * far * calm)


def grain():
    streak = wrapped(1.7, 9, 6)
    mid = .79 * wrapped(21, 9, 12, 2) + .21 * streak
    clod = .55 * wrapped(14, 18, 5) + .45 * wrapped(4.2, 15, 2)
    fray = .6 * wrapped(13, 3) + .4 * wrapped(5, 4)
    g = rng(6)
    blade = np.zeros((N, N), int)
    for band in range(0, N, 8):
        x = 0
        while x < N:
            n = g.choice([1, 1, 2])
            blade[band:band + 8, x:x + n] = g.choice([0, 0, 1, 1, 2, 3, 4])
            x += n
    packed = np.clip(np.round(fray * 31), 0, 31).astype(int) * 8 + blade
    return np.dstack([byte(mid), byte((clod - clod.min()) / (clod.max() - clod.min())), packed.astype(np.uint8)])


# Tufts by hand, a letter a tone: a the lit tips, b, c, d the foot.
SPRIGS = ['a.a/.c.', 'a..a/.cc.', '.a./a.c/.c.', 'b.b.b/.c.c.']
TUFTS = [
    '...a..../a..a..a./.a.ac.a./.caacac./..cdac../..dcd...',
    'a...a/.a.a./.cac./..d..',
    '....a...a/.a..a..a./..a.ca.c./..cacac../..dccd...',
    '.....aa./..aaa.../.ac..aa./..caca../..dcd...',
    '..a../a.a../.ac.a/.cdc.',
    '.a...../..a..a./..ca.a./.accac./..dcd..',
    '..a.a/a.ca./.cac./..dc.',
    '..a...a./a..a.a../.a.ca.ca/.cacac../..dcdc..',
]
CLUMPS = [
    '......a....../..a...ab..a../..ab..cb.ab../...cb.cb.cb.a/a..cb.cbacb.b/.b.ccbcbcc.cb/.cb.ccbccbcb./..ccdccdccc../...ddcddcd...',
    '........aa../.....aabb.../..a.bbcc..a./.ab.bcc.aab./.cbbcc.bbc../a.cbccbbc.../bcbccdccb.../.ccddcddc...',
    '...a...../.a.b..a../.b.cb.b.a/.cbcb.bcb/a.cbccbc./bcccbcbcb/.cdccdcc./..ddcdd..',
    '.....a.a...../..a..b.b..a../a.b.cb.cb.b.a/.bcb.ccbc.cb./..ccbccbccbc./.cbcccdcccc../...ccddcdc.../....d.dd.....',
]
FLOWERS = ['.w./wyw/.w./.s.', 'ww/wy/.s', '.y../yoy./.ys./..s.', 'w', 'w.w/...', 'l../ll./vls/.vs/..s', 'rr./rrr/.rs/..s']
TONE = {'a': 6, 'b': 5, 'c': 3, 'd': 2, 's': 2, 'w': WHITE, 'y': GOLD, 'o': OCHRE, 'r': RED, 'l': LILAC, 'v': VIOLET}
TUFT = {'a': 5, 'c': 3, 'd': 2, 'b': 4}


def stamp(block, x, y, art, key, flip):
    """`x`, `y`: the middle of its foot. Kept a pixel off the block's border."""
    rows = art.split('/')
    w, h = len(rows[0]), len(rows)
    left, top = int(np.clip(x - w // 2, 1, block.shape[1] - w - 1)), int(np.clip(y - h + 1, 1, block.shape[0] - h - 1))
    for j, row in enumerate(rows):
        for i, ch in enumerate(row[::-1] if flip else row):
            if ch != '.':
                block[top + j, left + i] = key[ch]


def tufts():
    """Eight rows of eight blocks, each row thicker than the one above."""
    whole = np.zeros((N, N), int)
    kinds = [[(SPRIGS, 0)], [(SPRIGS, 1)], [(TUFTS, 1)], [(TUFTS, 1), (SPRIGS, 1)], [(TUFTS, 2), (SPRIGS, 1), (FLOWERS, 1)],
             [(CLUMPS, 1), (TUFTS, 1), (FLOWERS, 2)], [(CLUMPS, 1), (TUFTS, 3), (FLOWERS, 1)], [(CLUMPS, 2), (TUFTS, 2), (SPRIGS, 2)]]
    for row, families in enumerate(kinds):
        for col in range(8):
            g = rng(row * 8 + col + 41)
            block = np.zeros((32, 32), int)
            cx, cy = g.integers(9, 23), g.integers(12, 25)
            placed = [(art, families_n) for art, families_n in families]
            if row == 0:
                placed = [(FLOWERS[3:5], 1)] if col < 2 else []
            if row == 1 and col > 5:
                placed = [(FLOWERS[:4], 2)]
            spots = []
            for art, n in placed:
                for _ in range(n):
                    spots.append((int(cx + g.normal(0, 6.5)), int(cy + g.normal(0, 4.5)), art[g.integers(len(art))], art is CLUMPS or art is FLOWERS or art[0] in FLOWERS, bool(g.integers(2))))
            for x, y, art, full, flip in sorted(spots, key=lambda s: s[1]):  # the ones behind first
                stamp(block, x, y, art, TONE if full else TUFT, flip)
            whole[row * 32:row * 32 + 32, col * 32:col * 32 + 32] = block
    return whole


# The ash's cracks, a 128 px block each: a stem, then what splits off it (the point of an earlier line it leaves, then its
# own). Laid by hand, so that each is one crust's giving way, not a handful of strokes.
CRACKS = [
    [[(7, 72), (30, 63), (47, 69), (69, 54), (93, 58), (120, 43)], [(47, 69), (56, 86), (75, 93), (82, 112)], [(69, 54), (65, 37), (79, 22)],
     [(93, 58), (104, 75), (121, 80)], [(75, 93), (96, 99)]],
    [[(20, 9), (31, 28), (25, 47), (41, 63), (45, 86), (63, 102), (67, 121)], [(41, 63), (64, 59), (83, 67), (112, 60)], [(83, 67), (92, 85)],
     [(25, 47), (8, 57)], [(63, 102), (84, 108)]],
    [[(9, 41), (31, 47), (50, 38), (76, 47), (97, 39), (117, 46)], [(50, 38), (57, 19)], [(76, 47), (86, 66), (112, 73)], [(86, 66), (79, 85), (88, 101)]],
    [[(8, 60), (35, 52), (61, 64), (89, 55), (105, 35), (121, 31)], [(61, 64), (71, 84), (62, 104), (67, 119)], [(35, 52), (29, 31)],
     [(89, 55), (115, 64)], [(71, 84), (92, 92)]],
]


def broken(g, line, step=6.0, off=1.7):
    """A line's way as a crust breaks along it: short straight pieces, each end of one thrown to a side. Its points, some
    four to a pixel."""
    way = [np.array(line[0], float)]
    for a, b in zip(line, line[1:]):
        a, b = np.array(a, float), np.array(b, float)
        n = max(int(np.hypot(*(b - a)) / step), 1)
        across = np.array([-(b - a)[1], (b - a)[0]]) / max(np.hypot(*(b - a)), 1)
        way += [a + (b - a) * i / n + across * g.uniform(-off, off) * (i < n) for i in range(1, n + 1)]
    out = []
    for a, b in zip(way, way[1:]):
        n = max(int(np.hypot(*(b - a)) * 4), 1)
        out += [a + (b - a) * i / n for i in range(n)]
    return np.array(out)


def cracks():
    """The ash's cracks: widest along the stem, closing to a hair at every end, a spur here and there where the crust gave
    a little. The far wall (north, west) stands in the dark, the bottom glows where the fire hasn't left it, the near lip
    holds the light."""
    whole = np.zeros((N, N), int)
    for k, lines in enumerate(CRACKS):
        g = rng(300 + k)
        gone = np.zeros((130, 130), bool)
        spurs = []
        for i, line in enumerate(lines + [None] * 40):
            if line is None:
                if not spurs:
                    break
                line = spurs.pop()
            way = broken(g, line)
            at = np.linspace(0, 1, len(way))
            ragged = np.interp(at * 9, np.arange(10), g.random(10))
            stem = i == 0
            wide = np.sin(np.pi * at) ** .7 * (.9 + 1.7 * ragged) if stem else (1 - at) ** .9 * (.4 + 1.2 * ragged) if i < len(lines) else at * 0
            if i < len(lines):
                for n in range(int(g.integers(30, 60)), len(way) - 30, int(g.integers(50, 90))):
                    d = way[n + 8] - way[n - 8]
                    turn = np.arctan2(d[1], d[0]) + g.choice([-1, 1]) * g.uniform(.45, .85)  # square to the stem, a spur made a T of it
                    long = g.uniform(4, 11)
                    spurs.append([tuple(way[n]), tuple(way[n] + long * np.array([np.cos(turn), .75 * np.sin(turn)]))])
            hair = []
            for (x, y), w in zip(way, wide):
                px = (int(round(x)), int(round(y)))
                if w >= .8:
                    r = int(np.ceil(w))
                    for dy in range(-r, r + 1):
                        for dx in range(-r, r + 1):
                            if (dx / w) ** 2 + (dy / (w * .85)) ** 2 <= 1:
                                gone[px[1] + dy, px[0] + dx] = True
                elif not hair or hair[-1] != px:
                    hair.append(px)
                    if len(hair) > 2 and abs(hair[-1][0] - hair[-3][0]) == 1 and abs(hair[-1][1] - hair[-3][1]) == 1:
                        hair.pop(-2)  # no stair in a line a pixel wide
            for x, y in hair:
                gone[y, x] = True
        hot, lit = noise(130, 130, 26, 320 + k) > .46, noise(130, 130, 11, 330 + k) > .55
        block = np.zeros((130, 130), int)
        for y in range(2, 126):
            for x in range(2, 126):
                run = lambda dx, dy: next((n for n in range(1, 6) if not gone[y + dy * n, x + dx * n]), 6)
                if gone[y, x]:
                    in_by = min(run(0, -1), run(-1, 0))
                    block[y, x] = (1, 8, 9, 10, 10, 10)[in_by - 1] if hot[y, x] else (1, 2, 2, 1, 1, 1)[in_by - 1]
                elif gone[y - 1, x] and gone[y - 2, x] or gone[y, x - 1] and gone[y, x - 2] and gone[y - 1, x - 1]:
                    block[y, x] = 6
                elif gone[y - 1, x] and lit[y, x]:
                    block[y, x] = 5
                elif gone[y + 1, x] and gone[y + 2, x]:
                    block[y, x] = 3
        whole[k // 2 * 128:k // 2 * 128 + 128, k % 2 * 128:k % 2 * 128 + 128] = block[:128, :128]
    return whole


# What the fire left lying: a stone, a lump of coal, a coal still hot, a limb burnt through. A letter a tone: 0 to 5 the
# ash's own, r, f, F, y an ember's, dark to bright, s and p a stalk's straw.
LEFT = {'0': 1, '1': 2, '2': 3, '3': 4, '4': 5, '5': 6, 'r': 8, 'f': 9, 'F': 10, 'y': 11, 's': 13, 'p': 14}
ROCKS = ['.555../55443./544311/.31112/..222.', '.55./5443/4311/.222', '.554./54431/.3112/..22.', '55./431/.22', '.5./542/.22']
CRUMBS = ['54/22', '5/2', '4', '5']
COALS = ['.110./14010/01100/.222.', '.10./1410/.022', '10/02', '.1./010/.22']
HOTS = ['.110../1fF11./0rf112/.00002', '..11./.1rf0/11F02/000.2', '.11./1f10/.0r2']
STICKS = [
    '........11./.......14../11....14.../.4111114111/....222.222',
    '.......111./...11144.../1114....11./.....4111../..222222...',
    '..1...1..../...4...1.../41144111111/.2222222222',
]


STALKS = [
    '.p...s./.1.p.1./s1.1.1s/.10110./..010../.22222.',
    '..s..../p.1..p./1.1.s1./.1101../.0100../.2222..',
    '...p..s/..1..1./p.1.1../.1101../..001../.22222.',
    '.s...../.1..s../.1s1.1./..010../.2222..',
    '..p./s.1./1.1./.01./.222',
    '.s../.1.s/.010/.222',
]


def stubble(g, block, rows, long, lean):
    """What a field burnt to: its rows, still, a black stand of stalks where each sheaf was cut, some gone, more of them
    towards the ends, and a little of the furrow's shade between."""
    for row in range(rows):
        y0 = 36 + (row - (rows - 1) / 2) * 9
        half_long = long / 2 * g.uniform(.8, 1)
        x = 32 - half_long + g.uniform(-3, 3)
        while x < 32 + half_long:
            along = abs(x - 32) / half_long
            y = int(round(y0 + (x - 32) * lean + g.uniform(-.8, .8)))
            if g.random() < .5:
                block[y, int(x):int(x) + int(g.integers(3, 7))] = 3
            if g.random() > .1 + .45 * along ** 3:
                stamp(block, int(x), y, STALKS[int(g.integers(0 if along < .7 else 4, len(STALKS)))], LEFT, bool(g.integers(2)))
            x += g.uniform(5.6, 7.4)


def left():
    """What lies on the ash, 64 px blocks, each one thing with its own round it: two rows of a burnt field's stubble, a row
    of stones in a family, a row of charcoal, a limb, a few coals not out yet."""
    whole = np.zeros((N, N), int)
    for k in range(16):
        g = rng(900 + k)
        block = np.zeros((64, 64), int)
        cx, cy = g.integers(24, 40), g.integers(24, 42)
        put = lambda arts, near, far: stamp(block, int(cx + g.normal(0, far)), int(cy + g.normal(0, far * .6)), arts[int(g.integers(near, len(arts)))], LEFT, False)
        if k < 6:
            stubble(g, block, (5, 4, 5, 3, 4, 3)[k], (50, 46, 42, 48, 38, 32)[k], (-.12, .08, .03, -.06, .14, -.03)[k])
        elif k < 11:
            stamp(block, int(cx), int(cy), ROCKS[k % 3], LEFT, False)
            for _ in range(int(g.integers(2, 4))):
                put(ROCKS, 2, 7)
            for _ in range(int(g.integers(3, 6))):
                put(CRUMBS, 0, 9)
        elif k < 14:
            stamp(block, int(cx), int(cy), STICKS[k - 11], LEFT, False)
            for _ in range(3):
                put(COALS, 1, 8)
            put(CRUMBS, 0, 8)
        else:
            for _ in range(2):
                put(HOTS, 0, 5)
            for _ in range(4):
                put(COALS, 0, 7)
        whole[k // 4 * 64:k // 4 * 64 + 64, k % 4 * 64:k % 4 * 64 + 64] = block
    return whole


def ruts(g, block, line):
    """A cart's two wheels, sunk while it was wet: the far side of each in the shade, its near lip in the light, broken off
    where the ground was hard."""
    way = broken(g, line, 14, 1.2)
    for wheel in (-4, 5):
        hard = np.interp(np.linspace(0, 14, len(way)), np.arange(15), g.random(15))
        for (x, y), h in zip(way, hard):
            i, j = int(round(x)), int(round(y + wheel))
            if h > .3 and 2 < i < 125 and 3 < j < 122:
                block[j, i] = 2 if h > .7 else 3
                block[j + 1, i] = 3
                if block[j + 2, i] == 0:
                    block[j + 2, i] = 5


def heaped(seed, cx, cy, rx, ry, lobes=.7):
    """How far out of a spill's middle each pixel of a block lies, its rim (1) gone out in lobes."""
    y, x = np.mgrid[0:128, 0:128]
    return np.sqrt(((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2) + (noise(128, 128, 8, seed, 5) - .5) * lobes


def pooled(block, seed, cx, cy, rx, ry):
    """Rain standing in a hollow, dark as the sky is not: the bank's shade along its far side, the sky in two strokes, and
    what the ore gave it dried in a rusty line round it."""
    far = heaped(seed, cx, cy, rx, ry, 1.1)
    lies = far < 1
    lies &= move(lies, 1, 0) | move(lies, -1, 0)
    block[far < 1.55] = 3
    rim = (move(lies, 1, 1) | move(lies, 0, 1) | move(lies, 1, 0) | move(lies, 0, 2)) & ~lies
    block[rim] = 9
    block[rim & (noise(128, 128, 5, seed + 1) > .68)] = 10
    block[lies] = 12
    block[lies & ~move(lies, 0, 2)] = 11
    y, x = np.mgrid[0:128, 0:128]
    for down, from_x, to_x in ((0, -.62, .1), (1, -.5, .34), (3, .05, .5)):
        block[lies & move(lies, 0, 2) & (y == cy + down) & (x > cx + from_x * rx) & (x < cx + to_x * rx)] = 13


def coal(g, block, seed, cx, cy, rx, ry, lumps):
    """Coal that fell from a cart: its dust, and lumps in it."""
    far = heaped(seed, cx, cy, rx, ry)
    block[far < 1] = 3
    block[far < .68] = 2
    for _ in range(lumps):
        a, r = g.uniform(0, 2 * np.pi), g.uniform(0, 1.05)
        stamp(block, int(cx + np.cos(a) * r * rx), int(cy + np.sin(a) * r * ry), ['.kc../kccaa/.aaa.', 'kc/aa', 'kca/.aa', '.k/ca', 'ca'][int(g.integers(5))],
              {'k': 15, 'c': 2, 'a': 14}, False)


def tailings(g, block, seed, cx, cy, rx, ry):
    """Waste rock tipped and trodden flat: chips, thick where the barrow emptied, thinning as they rolled."""
    for _ in range(150):
        a, r = g.uniform(0, 2 * np.pi), abs(g.normal(0, .5))
        stamp(block, int(cx + np.cos(a) * r * rx + r * 8), int(cy + np.sin(a) * r * ry + r * 5), ['65/42', '654/322', '6/2', '54/22', '5', '9a/82', 'a/8', '665/5432/.222'][int(g.integers(8))],
              {'2': 3, '3': 4, '4': 4, '5': 5, '6': 6, '8': 8, '9': 9, 'a': 10}, False)


def worked():
    """What miners left on Blackiron's ground, 128 px blocks."""
    whole = np.zeros((N, N), int)
    for k in range(4):
        g = rng(950 + k)
        block = np.zeros((128, 128), int)
        if k == 0:
            ruts(g, block, [(4, 78), (34, 70), (64, 58), (96, 56), (123, 62)])
            pooled(block, 960, 73, 63, 14, 5)
        elif k == 1:
            coal(g, block, 961, 52, 58, 25, 12, 26)
            tailings(g, block, 962, 90, 84, 16, 8)
        elif k == 2:
            tailings(g, block, 963, 46, 52, 24, 11)
            pooled(block, 964, 88, 78, 16, 6.5)
            pooled(block, 967, 66, 90, 7, 3)
        else:
            ruts(g, block, [(4, 40), (30, 44), (58, 56), (82, 78), (92, 104), (94, 121)])
            coal(g, block, 966, 38, 82, 14, 7, 13)
        whole[k // 2 * 128:k // 2 * 128 + 128, k % 2 * 128:k % 2 * 128 + 128] = block
    return whole


def crossed():
    """The snow, most of it bare: a hare's leaps, a fox's one straight line of prints, a crow's steps where it looked for
    crumbs. Sunk prints: shade, and a lit rim on the far side."""
    whole = np.zeros((N, N), int)
    for k in range(16):
        g = rng(500 + k)
        block = np.zeros((64, 64), int)
        y = int(g.integers(22, 42))
        if k % 8 == 7:  # the hare: two long feet ahead of two small ones
            for x in range(6, 54, 11):
                block[y, x:x + 2] = block[y + 2, x + 1:x + 3] = 3
                block[y + 1, x + 5:x + 7] = 3
                y += int(g.integers(-2, 3))
        elif k == 4:  # the fox, each foot in the print of the last
            for i, x in enumerate(range(5, 58, 6)):
                at = y + round(3 * np.sin(i * .5)) + i % 2
                block[at, x:x + 2] = 3
                block[at + 1, x] = 4
        elif k == 9:  # the crow: three toes ahead, one behind, about nothing
            for i in range(7):
                x, at = 10 + i * 6, y + (0, 3)[i % 2] + (0, 0, 1, 2, 4, 5, 7)[i]
                block[at, x:x + 3] = block[at - 1, x + 2] = block[at + 1, x + 2] = 3
        whole[k // 4 * 64:k // 4 * 64 + 64, k % 4 * 64:k % 4 * 64 + 64] = block
    return whole


# What lies on a road, a letter a pixel: m, n, o one, two, three tones under the earth it lies on, p one over it; a to d a
# stone from its lit side to its shaded one; f, g, h a blade, h its tip.
EARTHLY = {'m': 3, 'n': 2, 'o': 1, 'p': 5, 'a': 12, 'b': 11, 'c': 10, 'd': 9, 'f': 13, 'g': 14, 'h': 15}
SCUFFS = ['mmm./.ppp', '.mmm/pp..', 'mmmm./...pp', 'mm./.pp', 'nmm./.ppp', 'mm']
FLAT = [  # stones pressed in level with the earth, that hold its shade under them
    '..aabb../.aabbbbc./abbbbbcc/.bbcccd./..nnnn..',
    '.aabb./abbbbc/bbbccd/.ccdd./..nn..',
    '...aabbb../.aabbbbbc./abbbbbbccd/bbbbccccdd/.bcccddd../...nnnn...',
    '.aab/abbc/bccd/.nn.',
    '..aab../aabbbbc/bbbbccd/.nccdn.',
    'aab/bcc/.nn',
]
PEBBLES = ['ab/bd/.n', '.ab./abbc/bccd/.nn.', 'ab/cd', 'b/n', 'ab/.n', 'a']
WEEDS = ['h...h/.g.g./h.fg.h/.gffg./..nn..', '.h.h./h.g.g/.gfgh/..nn.', 'h.h/gfg/.n.', '..h..h/h.gh.g/.gffg./..nnn.', 'h../.gh/.f.']
CLODS = ['.pp./pmmn/.nn.', 'pp/mn', '.ppp./pmmmn/mmnnn', 'p./mn']
HOLLOWS = [
    '...nnnn......./..nmmmmnn..../.nmmmmmmmmn../..mmmmmmmmmm./....mmmmm.pp./...pppp......',
    '..nnn...../.nmmmnn.../nmmmmmmmn./.mmmmmmmmm/...mmmm.p./..ppp.....',
    '......nnnn...../..nnnnmmmmn..../.nmmmmmmmmmmn../nmmmmmmmmmmmmm./.mmmm.mmmmmmmm./..pp...mmmmm.p./......pppp.....',
]
TWIGS = ['n......./.nn..n./...nnnn./.....m.n', '......n./.n..nn../..nnn..../.n......']


def footsteps(g, block, down, hoof):
    """Somebody's way over it: a boot's sole and heel, left and right in turn, or a horse's shoe."""
    side = int(g.integers(9, 22))
    for i, at in enumerate(range(4, 27, 6 if hoof else 7)):
        off = side + (2 if i % 2 else -2) + int(g.integers(-1, 1))
        art = ('mmm/m.m/m.m' if down else 'mmm/m../mmm') if hoof else ('mm/mm/../nn' if down else 'mmm.n/mmm.n')
        rows = art.split('/')
        x, y = (off, at) if down else (at, off)
        for j, row in enumerate(rows):
            for k, ch in enumerate(row):
                if ch != '.':
                    block[y + j, x + k] = EARTHLY[ch]


def strewn():
    """What lies on a road, 32 px blocks: the upper four rows where feet pass (their steps, scuffs, a flat stone worn
    level), the lower four beside their ways (pebbles that rolled there, clods, hollows, weeds that took)."""
    whole = np.zeros((N, N), int)
    for k in range(64):
        g = rng(700 + k)
        block = np.zeros((32, 32), int)
        pick = lambda arts: arts[int(g.integers(len(arts)))]
        put = lambda art, x, y: stamp(block, int(x), int(y), art, EARTHLY, bool(g.integers(2)) and 'a' not in art)
        cx, cy = g.integers(9, 23), g.integers(10, 24)
        kind = k % 16
        if k < 32:
            if kind in (0, 3, 6, 9, 12):
                for _ in range(int(g.integers(2, 5))):
                    put(pick(SCUFFS), cx + g.normal(0, 7), cy + g.normal(0, 6))
            elif kind in (1, 7):
                footsteps(g, block, k < 16, False)
            elif kind == 10:
                footsteps(g, block, k < 16, True)
            elif kind in (4, 13):
                put(pick(FLAT), cx, cy)
                put(pick(FLAT[3:]), cx + g.choice([-9, 9]), cy + g.integers(-3, 4))
            elif kind == 15:
                put(pick(PEBBLES), cx, cy)
        else:
            if kind in (0, 4, 8, 12, 14):
                for _ in range(int(g.integers(4, 8))):
                    put(pick(PEBBLES), cx + g.normal(0, 5.5), cy + g.normal(0, 4))
            elif kind in (1, 6, 11):
                put(pick(WEEDS), cx, cy)
                for _ in range(int(g.integers(0, 3))):
                    put(pick(WEEDS[2:] + PEBBLES), cx + g.normal(0, 7), cy + g.normal(0, 5))
            elif kind in (2, 9):
                put(pick(HOLLOWS), cx, cy)
                put(pick(PEBBLES), cx + 5, cy + 2)
            elif kind in (5, 13):
                for _ in range(int(g.integers(3, 6))):
                    put(pick(CLODS), cx + g.normal(0, 6), cy + g.normal(0, 5))
            elif kind == 7:
                put(pick(TWIGS), cx, cy)
        whole[k // 8 * 32:k // 8 * 32 + 32, k % 8 * 32:k % 8 * 32 + 32] = block
    return whole


# A leaf, a letter a pixel: a the side the light is on, b its body, c its shaded edge, d the shade it throws.
LEAVES = ['aa./abb/.bc', '.aa/abb/bc.', 'ab/bc', '.a./abb/.c.', 'aab/.bc', 'ab./.bb/..c', '.ab/bbc', 'aa.b/.bb./.c..', 'ab/.c']
FALLEN = [C('gold', 1), C('amber', 2), C('gold', 2), C('amber', 3), C('gold', 3), C('amber', 4), C('amber', 1), C('dry', 4)]
TURNED = [(10, 8, 14), (11, 10, 8), (13, 11, 9), (13, 12, 9), (12, 11, 9), (15, 15, 9), (11, 9, 14)]  # russet to a last green one


def fallen():
    """Leaves, eight rows of eight blocks from two strays to a drift, a row holding all the row over it has: a drift
    may end anywhere, and no block shows. The thickest are dark between their leaves."""
    whole = np.zeros((N, N), int)
    for col in range(8):
        g = rng(1100 + col)
        lie = [(int(g.integers(2, 30)), int(g.integers(2, 29)), LEAVES[int(g.integers(len(LEAVES)))], TURNED[int(g.integers(len(TURNED)))], bool(g.integers(2)))
               for _ in range(96)]
        for row, most in enumerate((2, 4, 7, 12, 21, 36, 60, 96)):
            block = np.zeros((32, 32), int)
            for x, y, leaf, (a, b, c), flip in reversed(lie[:most]):
                stamp(block, x, y + 1, leaf, {'a': a, 'b': b, 'c': c}, flip)
            # What lies on them throws a shade a pixel under it.
            under = (move(block > 7, 0, 1) | move(block > 7, 1, 1)) & (block == 0)
            block[under] = 14 if row > 5 else 2
            whole[row * 32:row * 32 + 32, col * 32:col * 32 + 32] = block
    return whole


def blown():
    """Spring's new flowers, eight rows of eight blocks, from one or two to a drift, a kind a column."""
    whole = np.zeros((N, N), int)
    kinds = [['.w./wyw/.w./.s.', 'ww/wy/.s', 'w', 'w./.s'], ['.y./yoy/.y./.s.', 'yy/yo/.s', 'y/s'], ['l.l/lvl/.v./.s.', 'l/v/s', 'll/vv/.s'], ['w/w/s', '.w/ww/.s', 'w/s'],
             ['v/v/s', 'vl/vv/.s', 'v'], ['yy/oy/.s', 'y', '.y./yoy/.s.'], ['.r./rrr/.r./.s.', 'r/s', 'rr/rr/.s'], ['.w./wyw/.w./.s.', 'yy/yo/.s', 'l/v/s', 'w']]
    for row, most in enumerate((1, 2, 4, 6, 8, 11, 14, 18)):
        for col, kind in enumerate(kinds):
            g = rng(1300 + row * 8 + col)
            block = np.zeros((32, 32), int)
            cx, cy, wide = g.integers(11, 21), g.integers(12, 20), 4 + row
            spots = sorted((int(np.clip(cy + g.normal(0, wide * .6), 5, 30)), int(np.clip(cx + g.normal(0, wide), 3, 28))) for _ in range(most))
            for y, x in spots:
                stamp(block, x, y, kind[int(g.integers(len(kind)))], TONE, False)
            whole[row * 32:row * 32 + 32, col * 32:col * 32 + 32] = block
    return whole


P = 128


class Paving:
    """One look's square, that comes round both ways."""

    def __init__(self, seed):
        self.g = rng(seed)
        self.code = np.zeros((P, P), int)
        self.off = np.zeros((P, P, 2), int)

    def dot(self, x, y, code, mx, my):
        self.code[y % P, x % P] = code
        self.off[y % P, x % P] = (mx - x, my - y)

    def stone(self, x, y, w, h, round_by=1, rough=0.0):
        """A stone w by h with its joint right of it and under it."""
        g, mx, my = self.g, x + w // 2, y + h // 2
        round_by = min(round_by, w // 4)
        face = int(g.choice([3, 4, 4, 4, 5]))
        # How far along each side its light and its shade run, unbroken.
        lit = [int(n * (1 - rough * g.random())) for n in (w, h * .8)]
        dark = [int(n * rough * 1.6 * g.random()) for n in (w, h)]
        for j in range(h + 1):
            for i in range(w + 1):
                corner = min(i, w - 1 - i) + min(j, h - 1 - j) < round_by
                if i >= w or j >= h or corner:
                    code = 1
                elif (j == 0 and i < lit[0]) or (i == 0 and j < lit[1]):
                    code = 6
                elif (j == h - 1 and i > dark[0]) or (i == w - 1 and j > dark[1]):
                    code = 2
                else:
                    code = face
                self.dot(x + i, y + j, code, mx, my)
        return mx, my

    def cut(self, low, high):
        """Lengths from `low` to `high` that add up to P."""
        out = []
        while sum(out) < P:
            out.append(int(self.g.integers(low, high + 1)))
        over = sum(out) - P
        while over:
            i = int(self.g.integers(len(out)))
            if out[i] > low - 1:
                out[i] -= 1
                over -= 1
        return out

    def courses(self, tall, wide, round_by, rough, split=0.0):
        y = 0
        for h in self.cut(*tall):
            x = int(self.g.integers(P))
            for w in self.cut(*wide):
                if self.g.random() < split and h > 8:
                    k = h // 2
                    self.stone(x, y, w - 1, k - 1, round_by, rough)
                    self.stone(x, y + k, w - 1, h - k - 1, round_by, rough)
                else:
                    mx, my = self.stone(x, y, w - 1, h - 1, round_by, rough)
                    if split and self.g.random() < .22:  # a crack, or a corner gone
                        cx = x + int(self.g.integers(4, max(5, w - 4)))
                        for j in range(int(self.g.integers(3, h))):
                            self.dot(cx + j // 2, y + j, 2, mx, my)
                x += w
            y += h

    def ashlar(self, tall, wide, round_by, rough, cracked=.2):
        """Slabs of every size fitted together, no joint running on past three of them: an old court's floor."""
        ys, xs = self.cut(*tall), self.cut(*wide)
        down, across = (np.concatenate([[0], np.cumsum(k)]) for k in (ys, xs))
        taken = np.zeros((len(ys), len(xs)), bool)
        for j in range(len(ys)):
            for i in range(len(xs)):
                if taken[j, i]:
                    continue
                # As wide as it finds room, seldom a square: a slab, not a tile.
                n = int(self.g.choice([1, 2, 2, 3]))
                m = int(self.g.choice([1, 1, 2] if n > 1 else [1, 2]))
                while i + n > len(xs) or taken[j, i:i + n].any() or across[i + n] - across[i] > 30:
                    n -= 1  # (a pixel tells its stone's middle within 16)
                while j + m > len(ys) or taken[j:j + m, i:i + n].any():
                    m -= 1
                taken[j:j + m, i:i + n] = True
                x, y = int(across[i]), int(down[j])
                w, h = int(across[i + n]) - x, int(down[j + m]) - y
                mx, my = self.stone(x, y, w - 1, h - 1, round_by, rough)
                if min(w, h) > 8 and self.g.random() < cracked:
                    cx = x + int(self.g.integers(4, max(5, w - 4)))
                    for k in range(int(self.g.integers(3, h))):
                        self.dot(cx + k // 2, y + k, 2, mx, my)

    def sheet(self):
        return np.dstack([self.code * CODE, (self.off[..., 0] + 16) * 8, (self.off[..., 1] + 16) * 8]).astype(np.uint8)


def gravel():
    p, g = Paving(810), rng(811)
    lie = wrapped(26, 812, 13)[:P, :P]
    lie = np.minimum(lie, 1) * .6 + .4 * np.roll(lie, (64, 64), (0, 1))
    sway = [(wrapped(16, k)[:P, :P] - .5) * 18 for k in (813, 814)]
    for _ in range(1100):
        x, y = int(g.integers(P)), int(g.integers(P))
        if g.random() > (lie[y, x] - .42) * 2.4:
            continue
        w, h = [(1, 1), (2, 1), (2, 2), (3, 2)][g.integers(4)]
        mx, my = x + int(sway[0][y, x]), y + int(sway[1][y, x])
        face = int(g.choice([3, 4, 5, 6]))
        for j in range(h):
            for i in range(w):
                p.dot(x + i, y + j, min(face + 1, 6) if j == 0 and i < 2 and h > 1 else face, mx, my)
        if h > 1:
            for i in range(w):
                p.dot(x + i, y + h, 2, mx, my)
    return p


def soil():
    """Ridges eight pixels apart, thrown up by the hoe in clods, the furrow between them dark."""
    p, g = Paving(820), rng(821)
    p.code[:] = 1
    profile = [6, 5, 5, 4, 4, 3, 1, 1]
    for ridge in range(P // 8):
        x = 0
        for w in p.cut(5, 11):
            up, face = int(g.integers(-1, 1)), int(g.integers(0, 3))
            for i in range(w):
                for j in range(8):
                    code = profile[j]
                    if j == 0 and (i == 0 or i == w - 1):
                        code = 1
                    if j in (1, 2) and i == w - 1:
                        code = 3
                    if face == 0 and code in (4, 5):
                        code -= 1
                    if j == 1 and face == 2 and 1 < i < 4:
                        code = 7
                    p.dot(x + i, ridge * 8 + (j + up) % 8, code, x + w // 2, ridge * 8 + 3)
            x += w
    return p


def basket():
    p = Paving(830)
    for by in range(0, P, 8):
        for bx in range(0, P, 8):
            for k in (0, 4):
                if (bx + by) // 8 % 2:
                    p.stone(bx, by + k, 7, 3, 0, .3)
                else:
                    p.stone(bx + k, by, 3, 7, 0, .3)
    return p


def stones():
    cobbles, flags, sand, mossy, setts = (Paving(k) for k in (801, 802, 803, 804, 805))
    cobbles.courses((6, 8), (7, 12), 2, .7)
    flags.ashlar((6, 9), (8, 12), 1, .5)
    sand.courses((11, 15), (15, 25), 1, .7, .16)
    mossy.ashlar((7, 10), (9, 13), 1, .6)
    setts.courses((6, 8), (7, 11), 2, .9)
    looks = [gravel(), cobbles, flags, sand, mossy, setts, basket(), soil()]
    return np.vstack([np.hstack([p.sheet() for p in looks[k:k + 4]]) for k in (0, 4)])


def inks():
    marks = (MARKS, STONES, BURNT, MINED)
    year = [[C(ramp, t) for t in range(8)] for ramp in ('springing', 'turning', 'wintered')] + [FALLEN, [C('cinder', t) for t in range(8)]]  # and the burnt boulders'
    out = np.zeros((len(LANDS) + len(marks) + len(LOOKS) + 3, 8, 3), np.uint8)
    for j, name in enumerate(LANDS):
        for tone in range(8):
            out[j, tone] = DAY[C(name, tone)]
    out[len(LANDS):len(LANDS) + len(marks)] = [[DAY[c] for c in row] for row in marks]
    out[len(LANDS) + len(marks):-3, 1:] = [[DAY[C(*c)] for c in row] for row in LOOKS.values()]
    out[-4, 0] = DAY[C('soil', 0)]  # a field's far lip
    out[-3] = [DAY[C('moss', t)] for t in range(8)]  # what grows in a court's joints
    out[-2] = [DAY[C('blackstraw', t)] for t in range(8)]  # a burnt lawn's stubble
    out[-1] = [DAY[C('ashfield', max(t - 2, 0))] for t in range(8)]  # and the black by the walls
    return np.vstack([out, [[DAY[c] for c in row] for row in year]]).astype(np.uint8)


def plan():
    """The plan's picture, a row a pair, a column the corner's cells that are the second ground's (1 the top left, 2 the top
    right, 4 the bottom right, 8 the bottom left), and its table."""
    code = lambda ground: (*DAY[CODES[ground]], 255) if ground in CODES else (0, 0, 0, 0)
    fx, fy = np.meshgrid(*[(np.arange(16) + .5) / 16] * 2)
    sheet, table = np.zeros((16 * len(PAIRS), 16 * 16, 4), np.uint8), {}
    for row, (one, other, reach) in enumerate(PAIRS):
        for held in range(16):
            # Water that touches itself at two corners across floods there (PunyTerrain.settle).
            if held in (5, 10) and CODES[other] == PLAN['water']:
                continue
            tl, tr, br, bl = (held >> k & 1 for k in range(4))
            table[','.join(other if k else one for k in (tl, tr, br, bl))] = [row * 16 + held]
            # The line the shaders read between the cells of a mask, so the two never part.
            lies = (tl * (1 - fx) + tr * fx) * (1 - fy) + (bl * (1 - fx) + br * fx) * fy > .5 - reach / 16
            sheet[row * 16:row * 16 + 16, held * 16:held * 16 + 16] = np.where(lies[..., None], code(other), code(one))
    # A cliff standing in another ground (PunyTerrain.rimmed) leaves that ground bare to the eye.
    for held in range(1, 16):
        table[','.join('cliff-transparent' if held >> k & 1 else 'air' for k in range(4))] = table['air,air,air,air']
    return sheet, table


def make(folder=WORLD):
    os.makedirs(folder, exist_ok=True)
    marks = np.hstack([np.dstack([tufts(), cracks(), crossed()]), np.dstack([strewn(), worked(), left()]), np.dstack([fallen(), blown(), np.zeros((N, N), int)])]) * CODE
    sheet = np.vstack([marks.astype(np.uint8), np.hstack([stones(), (crags.sheet() * CODE).astype(np.uint8)]), np.pad(inks(), ((0, 0), (0, 3 * N - 8), (0, 0)))])
    for name, a in (('shapes', shapes()), ('grain', grain()), ('sheet', sheet)):
        Image.fromarray(a).save(os.path.join(folder, 'land_%s.png' % name))
    sheet, table = plan()
    Image.fromarray(sheet).save(os.path.join(folder, 'ground.png'))
    write(os.path.join(folder, 'ground.json'), table)


if __name__ == '__main__':
    make()
