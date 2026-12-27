"""The ground of the world, for shaders/meadow.gdshaderinc: no picture of a field, but what its shader lays it from.

python -B ground.py   writes godot/assets/world/land_*.png:
  land_shapes  the broad shapes, 4 art pixels a texel, seamless: red the grass's drifts, green how trodden a road's
               stretch is, blue how its edge swings, alpha the snow's crests (over a half the slope the wind and the
               light come up, under it the shade behind);
  land_grain   an art pixel a texel, seamless: red the drifts' ragged borders (a tuft tall and a blade wide), green a
               road's clods, blue an edge's fray (its top five bits) and how tall the blade there stands (its low three);
  land_sheet   the marks, what lies on it, a tone or a colour of the marks' row a pixel (CODE apart): red tufts, 32 px blocks from
               bare (top row) to thick, green the ash's cracks and embers, 128 px blocks, blue who crossed the snow, 64 px;
               its right half what lies on a road, red, 32 px blocks (EARTHLY: its earth's tones by how far off they are,
               stones, blades), where feet pass over where they don't; under them, on the same sheet (a browser's shader
               reads eight pictures at most),
  the stones   the pavings (LOOKS, streets.gd's order) and the hoed soil, 128 px each, seamless: red what a pixel is of
               its stone (0 what lies under, 1 the joint, 2 its shaded side, 3..5 its face, 6 its lit side, 7 a gleam),
               green and blue how far its stone's middle is (16 more, by 8): a stone is laid whole where its middle is;
  the inks     and last a row a country of the land (LANDS), a column a tone, then the marks', the stones', the moss's and the stubble's:
               kit.py's own colours, so no shader names one.
Nothing in a block touches its border, so the shader deals them by a hash, mirrored or not, and no field repeats.
"""
from kit import *

LANDS = ['dry', 'dryish', 'grass', 'deepish', 'deep', 'peat', 'snowfield', 'ashfield', 'earth', 'rime', 'cinders', 'soil', 'pool']
MARKS = [C('plaster', 5), C('thatch', 5), C('thatch', 3), C('red', 2), C('lilac', 2), C('lilac', 1), C('flame', 0), C('flame', 2)]
WHITE, GOLD, OCHRE, RED, LILAC, VIOLET, EMBER, FLARE = range(8, 16)
STONES = [C('stone', t) for t in (1, 2, 3, 4, 5)] + [C('grass', 2), C('grass', 3), C('grass', 4)]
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


def cracks():
    """The ash: long cracks that fork, their far lip lit, an ember left deep in some."""
    whole = np.zeros((N, N), int)
    for k in range(4):
        g = rng(300 + k)
        block = np.zeros((128, 128), int)
        for _ in range(3):
            x, y, turn = g.integers(24, 104), g.integers(18, 110), g.uniform(-.5, .5) + (np.pi if g.integers(2) else 0)
            walkers = [(x, y, turn, int(g.integers(26, 52)))]
            while walkers:
                x, y, turn, left = walkers.pop()
                for step in range(left):
                    turn += g.normal(0, .28)
                    x, y = x + np.cos(turn), y + np.sin(turn) * .6
                    i, j = int(round(x)), int(round(y))
                    if not (3 <= i < 124 and 3 <= j < 124):
                        break
                    if block[j + 1, i] in (0, 5):
                        block[j + 1, i] = 5
                    block[j, i] = 1
                    if step > 4 and left - step > 8 and g.random() < .05:
                        walkers.append((x, y, turn + g.choice([-.9, .9]), (left - step) // 2))
                    if g.random() < .035:
                        block[j, i] = EMBER
                        if i < 122:
                            block[j, i + 1] = FLARE if g.random() < .4 else EMBER
        for _ in range(7):  # a cinder on its own, a pale flake
            x, y = g.integers(4, 122), g.integers(4, 122)
            if not block[y - 1:y + 3, x - 1:x + 4].any():
                block[y, x:x + 2] = 2
                block[y + 1, x:x + 3] = 1
                block[y, x + 2] = 5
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
    out = np.zeros((len(LANDS) + 2 + len(LOOKS) + 2, 8, 3), np.uint8)
    for j, name in enumerate(LANDS):
        for tone in range(8):
            out[j, tone] = DAY[C(name, tone)]
    out[len(LANDS):len(LANDS) + 2] = [[DAY[c] for c in row] for row in (MARKS, STONES)]
    out[len(LANDS) + 2:-2, 1:] = [[DAY[C(*c)] for c in row] for row in LOOKS.values()]
    out[-3, 0] = DAY[C('soil', 0)]  # a field's far lip
    out[-2] = [DAY[C('moss', t)] for t in range(8)]  # what grows in a court's joints
    out[-1] = [DAY[C('blackstraw', t)] for t in range(8)]  # a burnt lawn's stubble
    return out


def make(folder=WORLD):
    os.makedirs(folder, exist_ok=True)
    marks = np.hstack([np.dstack([tufts(), cracks(), crossed()]), np.dstack([strewn(), np.zeros((N, N, 2), int)])]) * CODE
    sheet = np.vstack([marks.astype(np.uint8), stones(), np.pad(inks(), ((0, 0), (0, 2 * N - 8), (0, 0)))])
    for name, a in (('shapes', shapes()), ('grain', grain()), ('sheet', sheet)):
        Image.fromarray(a).save(os.path.join(folder, 'land_%s.png' % name))


if __name__ == '__main__':
    make()
