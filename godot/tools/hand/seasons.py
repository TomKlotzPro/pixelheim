"""What grows, in autumn, in winter and in spring: each piece of `nature` again on its own canvas and its own foot (its own
picture is summer's; scripts/state/seasons.gd says when each is). kit.pack lays them side by side in the one sheet, and
shaders/season.gdshaderinc picks. Needs what trees.py, nature.py and fields.py draw, so a tree redrawn there has its year."""
from bare import *

# a crown's tones, dark to light, in another matter: one code for each of 'leaf' (or 'pine') 0 to 6
TURN = {
    'gold':   [C('amber', t) for t in (0, 1, 2, 3, 4, 4, 5)],
    'honey':  [C('amber', 0), C('amber', 1), C('amber', 2), C('amber', 3), C('amber', 3), C('amber', 4), C('amber', 5)],
    'rust':   [C('tile', t) for t in (0, 1, 2, 3, 4, 4, 5)],
    'brown':  [C('russet', t) for t in (0, 1, 2, 3, 4, 4, 5)],
    'red':    [C('madder', 0), C('madder', 0), C('madder', 1), C('madder', 2), C('tile', 3), C('tile', 4), C('tile', 4)],
    'late':   [C('leaf', 1), C('leaf', 1), C('dry', 0), C('dry', 1), C('dry', 2), C('dry', 4), C('dry', 5)],
    'fresh':  [C('leaf', 0), C('leaf', 1), C('grass', 0), C('grass', 2), C('grass', 3), C('grass', 4), C('grass', 5)],
    'white':  [C('leaf', 1), C('leaf', 2), C('plaster', 1), C('petal', 3), C('petal', 4), C('plaster', 5), C('plaster', 5)],
    'blush':  [C('leaf', 1), C('leaf', 2), C('petal', 1), C('petal', 2), C('petal', 3), C('petal', 4), C('petal', 4)],
    'dead':   [C('soil', 0), C('soil', 0), C('straw', 0), C('thatch', 2), C('straw', 1), C('straw', 2), C('straw', 3)],
}
# how each kind of tree turns: most of it one way, its sunny clumps already another; a wood is all of these, its groves as today
FALL = {'oak_1': ('rust', 'gold'), 'oak_2': ('honey', 'gold'), 'oak_3': ('red', 'rust'), 'oak_4': ('late', 'gold'), 'oak_small_1': ('rust', 'gold'), 'oak_small_2': ('honey', 'late'), 'oak_small_3': ('red', 'rust'),
        'oak_old': ('honey', 'gold'), 'oak_great': ('honey', 'gold'), 'birch_1': ('gold', 'gold'), 'birch_2': ('gold', 'late'), 'apple': ('late', 'gold'), 'apple_fruit': ('late', 'gold'),
        'orchard_apple': ('late', 'gold'), 'orchard_pear': ('gold', 'late'), 'orchard_pear_2': ('honey', 'gold'), 'orchard_apple_2': ('rust', 'gold'), 'orchard_plum': ('red', 'rust'), 'orchard_cherry': ('rust', 'red'),
        'bush_1': ('red', 'rust'), 'bush_3': ('late', 'gold'), 'bush_berry': ('brown', 'rust'), 'sapling_1': ('gold', 'late'), 'sapling_2': ('rust', 'gold')}
BLOSSOM = {'autumn_1': 'white', 'autumn_2': 'blush', 'autumn_3': 'white', 'autumn_4': 'white', 'orchard_apple': 'blush', 'orchard_apple_2': 'blush', 'orchard_pear': 'white', 'orchard_pear_2': 'white', 'orchard_plum': 'white', 'orchard_cherry': 'white', 'apple_fruit': 'blush'}
CROWN = ('leaf', 'pine', 'tile', 'amber', 'petal')
FRUITS = [RAMP[n] for n in ('red', 'khaki', 'lilac')]


def turned(c, ways, seed, of=CROWN, share=.5):
    """Its leaves in other colours: `ways` one or two of TURN, the second in the clumps the noise (and the light) picks."""
    out = again(c)
    first, second = ways if isinstance(ways, tuple) else (ways, ways)
    spots = noise(c.h, c.w, 11, seed, 8) + (c.c % 8 - 3) * .07 > 1 - share
    for n in of:
        here = c.a & (c.c // 8 == RAMP[n])
        tone = c.c % 8
        out.c = np.where(here, np.where(spots, np.array(TURN[second])[np.minimum(tone, 6)], np.array(TURN[first])[np.minimum(tone, 6)]), out.c)
    return out


def again(c):
    out = Cel(c.w, c.h)
    out.c, out.glow = c.c.copy(), c.glow.copy()
    out.foot = getattr(c, 'foot', None)
    return out


def picked(c):
    """Its fruit gone, leaves where they hung."""
    out = again(c)
    leaf = lambda: np.where(np.isin(out.c // 8, [RAMP[n] for n in CROWN]), out.c, -1)
    ripe = c.a & np.isin(c.c // 8, FRUITS)
    for _ in range(4):
        near = leaf()
        for dx, dy in ((1, 0), (0, 1), (-1, 0), (0, -1)):
            from_ = move(near, dx, dy, -1)
            out.c = np.where(ripe & np.isin(out.c // 8, FRUITS) & (from_ >= 0), from_, out.c)
    return out


def laid(c, seed, deep=3, gaps=.3, sink=True, over=None):
    """Snow on whatever of it looks up, thicker here, blown off there: a lit crest, a blue lip. Where it `sink`s it takes the
    thing's own pixels, never one of the border's."""
    out = again(c)
    solid = c.a if over is None else over
    n = noise(1, c.w, 6, seed)[0]
    top = solid & ~move(solid, 0, 1)
    for x in range(1, c.w - 1):
        for y in np.nonzero(top[:, x])[0]:
            run = 0
            while y + run < c.h and solid[y + run, x]:
                run += 1
            wide = sum(1 for d in range(-3, 4) if 0 <= x + d < c.w and solid[max(0, y - 2):y + 3, x + d].any())
            if n[x] < gaps or run < 2 or wide < 4:
                continue
            k = min(1 + round((n[x] - gaps) / (1 - gaps) * (deep - 1)), max(1, run // 2))
            y0 = y + (c.c[y, x] == INK)
            for j in range(k):
                out.dot(x, y0 + j, C('snow', 5 if j == 0 else 4))
            if run > k + 2:
                out.dot(x, y0 + k, C('snow', 2 if k > 1 else 3))
    return out


def white(c, seed, ramps=('leaf', 'pine'), to='pine', lift=0):
    """Leaves that stay, under snow: it lies on each clump's lit top; what shows between goes to the green of `to`."""
    out = again(c)
    leaf = c.a & np.isin(c.c // 8, [RAMP[n] for n in ramps])
    tone = c.c % 8
    out.c = np.where(leaf, C(to, 0) + np.minimum(tone, SIZE[RAMP[to]] - 1), out.c)
    lies = leaf & (tone >= 4 - lift)
    for _ in range(2):  # no holes, no crumbs
        n = sum(move(lies, dx, dy).astype(int) for dx in (-1, 0, 1) for dy in (-1, 0, 1) if dx or dy)
        lies = leaf & ((lies & (n > 2)) | (n > 5))
    crest = leaf & grow(~c.a | (c.c == INK)) & ~move(leaf, 0, 1)
    lies |= crest | (leaf & move(crest, 0, 1))
    lip = lies & ~move(lies, 0, -1)
    out.fill(lies, 'snow', np.where(lip, 3, np.where((tone >= 5) | ~move(lies, 0, 1), 5, 4)))
    out.fill(lies & ~move(lies, -1, 0) & ~move(lies, 0, -1), 'snow', 2)
    return out


def dry(c, table, ramps):
    out = again(c)
    for n in ramps:
        out.c = np.where(c.a & (c.c // 8 == RAMP[n]), np.array(TURN[table])[np.minimum(c.c % 8, 6)], out.c)
    return out


def stood(c, other):
    """`other`, a piece of the same kind, on the canvas and the foot of `c`."""
    out = Cel(c.w, c.h)
    out.foot = c.foot
    out.put(other, round(c.foot[0] - other.foot[0]), round(c.foot[1] - other.foot[1]))
    out.c[[0, -1]] = -1  # nothing on the border: pack leaves none between two pieces
    out.c[:, [0, -1]] = -1
    return out


def reaped(c, seed):
    """A field after the scythe, under the snow: two rows of short stalks, some with a cap of it, on the foot of what stood there."""
    from fields import STRAW
    g, out = rng(seed), Cel(c.w, c.h)
    out.foot = c.foot
    at = np.nonzero(c.a.any(0))[0]
    for row, y in enumerate((round(c.foot[1]) - 7, round(c.foot[1]))):
        for x in range(at.min() + 3 + row, at.max() - 2, 2):
            tall = int(g.integers(2, 5))
            if g.random() < .3:
                continue
            for j in range(tall):
                out.dot(x, y - j, STRAW['yot'[min(tall - 1 - j, 2)] if j else 'd'])
            if g.random() < .3:
                out.dot(x, y - tall, C('snow', 5))
    return out


SNOWED = {'stump_1': 'stump_1_snow', 'stump_2': 'stump_2_snow', 'log_1': 'log_1_snow', 'log_2': 'log_2_snow', 'boulder': 'boulder_snow', 'rock_2': 'rock_snow_1', 'rock_3': 'rock_snow_2',
          **{'pine_' + n: 'snow_' + n for n in ('1', '2', '3', '4', 'small_1', 'small_2')}}
ROUND = ('oak', 'birch', 'autumn', 'apple', 'orchard', 'sapling')


def year(name, c, every):
    """`c`, the piece `name`, in autumn, in winter and in spring. `every`: all the family's pieces, for the ones drawn twice already."""
    seed = sum(map(ord, name))
    fall = cold = new = c
    if name.startswith(ROUND):
        cold = bare(picked(c), seed, ramp='plaster' if name.startswith('birch') else 'timber', shown=name == 'autumn_4')
        if name in FALL:
            fall = turned(c, FALL[name], seed)
        new = turned(picked(c), BLOSSOM[name], seed) if name in BLOSSOM else turned(c, 'fresh', seed, ('leaf', 'pine')) if name != 'apple' else c
    elif name in SNOWED:
        cold = every[SNOWED[name]][0]
    elif name.startswith('bush') and 'snow' not in name and 'burnt' not in name:
        fall = turned(c, FALL[name], seed) if name in FALL else c
        cold = white(c, seed)
        new = turned(c, 'fresh', seed, ('leaf',))
    elif name.startswith(('fern', 'reed', 'grass_tall', 'tuft', 'clover')):
        fall = dry(c, 'late' if not name.startswith('fern') else 'brown', ('leaf', 'grass'))
        cold = laid(dry(c, 'dead', ('leaf', 'grass')), seed, 1, .5)
        new = dry(c, 'fresh', ('leaf',))
    elif name.startswith(('flower', 'fireweed', 'heather')):  # gone to seed: brown heads on dry stalks
        cold = laid(dry(c, 'dead', [n for n in RAMP if n != 'ink']), seed, 1, .5)
    elif name.startswith(('wheat_gold', 'wheat_green')):  # sown in spring, cut before the snow
        cold = reaped(c, seed)
        new = stood(c, every[name.replace('gold', 'green')][0])
    elif name.startswith(('wheat_cut', 'wheat_trodden')):
        cold = laid(c, seed, 1, .4, sink=False)
    elif name.startswith(('carrot', 'beet', 'leek', 'bean', 'sprout')):
        cold = laid(dry(c, 'dead', ('leaf', 'grass')), seed, 1, .4)
    elif name.startswith('mushroom'):
        cold = laid(c, seed, 2, .15)
    elif name.startswith(('dead', 'mire', 'rock', 'stone', 'hay', 'stook', 'cabbage', 'pumpkin', 'bush_burnt')) and 'snow' not in name:
        cold = laid(c, seed, 4 if name.startswith(('hay', 'rock', 'stone')) else 2)
    return fall, cold, new


if __name__ == '__main__':
    import pickle, sys
    p = pickle.load(open(sys.argv[1], 'rb'))
    names = [n for n in p if n.startswith(sys.argv[3].split(',') and tuple(sys.argv[3].split(',')))]
    cells = []
    for n in names:
        c = p[n][0][0] if isinstance(p[n][0], list) else p[n][0]
        looks = [year(n, c, p)[2], c, *year(n, c, p)[:2]]
        im = Image.new('RGBA', (c.w * 4 + 10, c.h + 4), (0, 0, 0, 0))
        for i, (look, back) in enumerate(zip(looks, ((104, 164, 82), (98, 155, 74), (150, 150, 90), (214, 226, 238)))):
            im.paste(back + (255,), (i * (c.w + 2) + 1, 1, i * (c.w + 2) + c.w + 1, c.h + 1))
            im.alpha_composite(look.image(), (i * (c.w + 2) + 1, 1))
        cells.append(im)
    x = y = row = 0
    sheet = Image.new('RGB', (560, 1600), (60, 50, 70))
    for im in cells:
        if x + im.width > 560:
            x, y, row = 0, y + row, 0
        sheet.paste(im, (x, y)); x += im.width; row = max(row, im.height)
    big(sheet.crop((0, 0, 560, y + row)), 3).save(sys.argv[2])
