"""The ground of the world, for shaders/land.gdshaderinc: no picture of a field, but what its shader lays it from.

python -B ground.py   writes godot/assets/world/land_*.png:
  land_inks    a row a country of the land (LANDS), a column a tone: kit.py's own colours, so no shader names one;
  land_shapes  the broad shapes, 4 art pixels a texel, seamless: red the grass's drifts, green how trodden a road's
               stretch is, blue how its edge swings;
  land_grain   an art pixel a texel, seamless: red the drifts' ragged borders (a tuft tall and a blade wide), green a
               road's clods, blue an edge's fray (its top five bits) and how tall the blade there stands (its low three);
  land_marks   what lies on it, a tone or a colour of the marks' row a pixel (CODE apart): red tufts, 32 px blocks from
               bare (top row) to thick, green the ash's cracks and embers, 128 px blocks, blue the snow's combing, 64 px;
               its right half what lies on a road, red, 32 px blocks.
Nothing in a block touches its border, so the shader deals them by a hash, mirrored or not, and no field repeats.
"""
from kit import *

LANDS = ['dry', 'dryish', 'grass', 'deepish', 'deep', 'mire', 'snow', 'ash', 'earth', 'rime', 'cinder', 'soil']
MARKS = [C('plaster', 5), C('thatch', 5), C('thatch', 3), C('red', 2), C('lilac', 2), C('lilac', 1), C('flame', 0), C('flame', 2)]
WHITE, GOLD, OCHRE, RED, LILAC, VIOLET, EMBER, FLARE = range(8, 16)
STONES = [C('stone', t) for t in (1, 2, 3, 4, 5)] + [C('grass', 2), C('grass', 3), C('grass', 4)]
CODE = 16  # between two codes in a channel: 0 nothing, 1..7 a tone of the land's (tone + 1), 8..15 a mark
N = 256


def wrapped(scale, seed, sy=None, warp=0.0):
    """noise() that comes round every N: 0..1, stretched to its full reach."""
    sy = sy or scale
    nx, ny = max(2, round(N / scale)), max(2, round(N / sy))
    g = rng(seed).random((ny, nx))
    y, x = np.mgrid[0:N, 0:N].astype(float)
    if warp:
        a = 2 * np.pi / N
        x, y = x + warp * np.sin(y * a * 3 + seed) + warp * .5 * np.sin(y * a * 7), y + warp * .5 * np.sin(x * a * 4 + seed * 2)
    x, y = x / N * nx, y / N * ny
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
    worn = wrapped(52 / 4, 8, 17 / 4, 2)
    swing = .7 * wrapped(74 / 4, 3) + .3 * wrapped(38 / 4, 13)
    return np.dstack([byte((v - v.min()) / (v.max() - v.min())) for v in (drift, worn, swing)])


def grain():
    streak = wrapped(1.7, 14, 6)
    mid = .72 * wrapped(21, 9, 12, 2) + .28 * streak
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
FLOWERS = ['.w./wyw/.w./.s.', 'ww/wy/.s', '.y./yoy/.y./.s.', 'w', 'w.w/...', 'l../ll./vls/.vs/..s', '.r./rrr/.r./.s.']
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


def combed():
    """The snow: level strokes where the wind combed it, a hare's track, much of it bare."""
    whole = np.zeros((N, N), int)
    for k in range(16):
        g = rng(500 + k)
        block = np.zeros((64, 64), int)
        if k % 8 == 7:
            x, y = 6, int(g.integers(20, 40))
            while x < 54:
                block[y, x:x + 2] = 3
                block[y + 2, x + 1:x + 3] = 3
                block[y + 1, x + 5] = block[y + 1, x + 6] = 3
                x += 11
                y += int(g.integers(-2, 3))
        elif k % 2:
            for _ in range(int(g.integers(2, 5))):
                x, y = int(g.integers(3, 40)), int(g.integers(4, 58))
                for line in range(int(g.integers(1, 4))):
                    n = int(g.integers(5, 17))
                    at = min(x + line * 3, 60 - n)
                    if y + line * 2 < 62:
                        block[y + line * 2, at:at + n] = 6 if k % 4 == 1 else 4
        whole[k // 4 * 64:k // 4 * 64 + 64, k % 4 * 64:k % 4 * 64 + 64] = block
    return whole


PEBBLES = ['ba/c.', '.bba/bccb/.dd.', 'bb/cd', '.ba./bccb/dccd/.ee.', 'b', 'ba']
ROADTUFTS = ['f.h/.g.', 'g.h.g/.fgf.', 'h/g']


def pebbles():
    """What lies on a road: most blocks bare, a stone or two pressed in it, a clod, a blade that took."""
    key = {'a': 12, 'b': 11, 'c': 10, 'd': 9, 'e': 4, 'f': 13, 'g': 14, 'h': 15}
    whole = np.zeros((N, N), int)
    for k in range(64):
        g = rng(700 + k)
        block = np.zeros((32, 32), int)
        kind = k % 8
        cx, cy = g.integers(8, 24), g.integers(8, 24)
        if kind in (1, 4):
            for _ in range(int(g.integers(1, 4))):
                stamp(block, int(cx + g.normal(0, 5)), int(cy + g.normal(0, 4)), PEBBLES[g.integers(len(PEBBLES))], key, bool(g.integers(2)))
        elif kind == 6:
            stamp(block, cx, cy, ROADTUFTS[g.integers(3)], key, bool(g.integers(2)))
            stamp(block, cx + 6, cy + 2, PEBBLES[4 + g.integers(2)], key, False)
        elif kind == 3:  # a clod turned by a wheel
            block[cy, cx:cx + 4] = 6
            block[cy + 1, cx - 1:cx + 3] = 4
        whole[k // 8 * 32:k // 8 * 32 + 32, k % 8 * 32:k % 8 * 32 + 32] = block
    return whole


def inks():
    out = np.zeros((len(LANDS) + 2, 8, 3), np.uint8)
    for j, name in enumerate(LANDS):
        for tone in range(8):
            out[j, tone] = DAY[C(name, tone)]
    out[-2:] = [[DAY[c] for c in row] for row in (MARKS, STONES)]
    return out


def make(folder=WORLD):
    os.makedirs(folder, exist_ok=True)
    marks = np.hstack([np.dstack([tufts(), cracks(), combed()]), np.dstack([pebbles(), np.zeros((N, N, 2), int)])]) * CODE
    for name, a in (('inks', inks()), ('shapes', shapes()), ('grain', grain()), ('marks', marks.astype(np.uint8))):
        Image.fromarray(a).save(os.path.join(folder, 'land_%s.png' % name))


if __name__ == '__main__':
    make()
