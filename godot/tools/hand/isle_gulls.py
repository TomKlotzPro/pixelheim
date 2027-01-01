"""The Puffin Stacks (features/isle_gulls): the black cliffs under their green tops, painted from maps-src/isle_gulls.txt so that the
rock falls where the grass ends; the puffins and their young; Signe's school, and where a young one hides at night.
`python isle_gulls.py` draws assets/world/isle_gulls. The morning on the cliff is isle_gulls_dawn.py's."""
import os
from things_village import *
import masonry

FAMILY = 'isle_gulls'
SKETCH = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../maps-src/isle_gulls.txt')
TILE, HIGH = 16, 5            # five rows of rock (GullRock.HIGH is the same)
ROCK = 'tar'


def lowest():
    """The lowest grass of each column from 9 on, as features/isle_gulls reads it off the map."""
    rows = open(SKETCH).read().split('\nmap\n')[1].split('\n')
    out = {}
    for y, row in enumerate(rows):
        for x, ch in enumerate(row):
            if ch == '.' and x >= 9:
                out[x] = y
    return out


PUFFIN = {'k': C('jet', 0), 'K': C('jet', 2), 'j': C('jet', 1), 'w': C('plaster', 5), 'v': C('plaster', 3), 'u': C('plaster', 2), 'e': INK, 'o': C('hair', 2), 'O': C('hair', 3), 'r': C('red', 2), 'y': C('flame', 3), 'f': C('hair', 2), 'F': C('hair', 1)}
STANDS = '''
...KKkk....
..KKkkkk...
..kwwwwko..
..kwewwyOo.
..kwwwwyOr.
..kkwwvyr..
..Kkkkkk...
.KKkwwwv...
.Kkkwwwwv..
.Kkkwwwwv..
.Kkkwwwwv..
.jkkkwwv...
.j.kkwvv...
....F.f....
....FFff...'''.split()
BLINKS = [r.replace('e', 'w') if i == 3 else r for i, r in enumerate(STANDS)]
NODS = '''
...........
...........
.....KKkk..
....Kkkkkk.
....kwwwwko
....kwewwyO
.KKkkwwwwyr
KKkkkkwvkyr
Kkkkwwwk...
Kkkwwwwv...
Kkkwwwwv...
.jkkwwwv...
.j.kkwvv...
....F.f....
....FFff...'''.split()
BOWS = '''
...........
...........
...........
...........
...KKKkk...
..KKkkkkkk.
.KKkkkkkwwk
.Kkkkwwkwww
.Kkkwwwkwew
.Kkkwwwvyyw
.jkkwwwvOOk
.j.kwwvv.ro
....kwv..o.
....F.f....
....FFff...'''.split()
STEP = STANDS[:-2] + ['...F...f...', '...FF..ff..']
STEP2 = STANDS[:-2] + ['.....fF....', '.....ffF...']
# one who has never queued: a little stouter, grey at the temples
ELDER = [r.replace('v', 'u') for r in '''
....KKkk.....
...KKkkkk....
...kvwwwko...
..kkvewwyOo..
..kkvwwwyOr..
..kkkvvuyr...
..KKkkkkk....
.KKkkwwwwv...
.KkkwwwwwwV..
.KkkwwwwwwV..
.KkkwwwwwwV..
.KkkwwwwwwV..
.jkkkwwwwV...
..j.kkwvV....
.....F.f.....
.....FFff....'''.replace('V', 'u').split()]
CHICK_KEY = {'S': C('soot', 3), 's': C('soot', 2), 'n': C('soot', 1), 'g': C('ash', 4), 'G': C('ash', 3), 'e': INK, 'b': C('slate', 2), 'B': C('slate', 3), 'w': C('plaster', 4), 'v': C('plaster', 3), 'f': C('copper', 2), 'F': C('copper', 1)}
CHICK = {
    'stand': '...SSS... ..SSSSs.. .SSggGg.. .SgeggBb. .Ssgggb.. SSsswww.. Sssswwwv. nsswwwwv. .nsswwv.. ...F.f...',
    'blink': '...SSS... ..SSSSs.. .SSggGg.. .SgGggBb. .Ssgggb.. SSsswww.. Sssswwwv. nsswwwwv. .nsswwv.. ...F.f...',
    'run_1': '....SSS.. ...SSSSs. S.SSggGg. .SSgeggBb SSssgggb. nssswwww. .nsswwwv. ..nswwv.. ..F...f.. .FF....ff',
    'run_2': '....SSS.. ...SSSSs. ..SSggGg. SSSgeggBb nSssgggb. .ssswwww. .nsswwwv. ..nswwv.. ....Ff... ....FFf..',
    'sulk': '......... ......... ...SSS... ..SSSSs.. .SSggGg.. .SgGggBb. SSsgggbw. Sssswwwwv nsswwwwwv .nFFwffv.',
}


def puffin(rows, flat=False):
    c = Cel(len(rows[0]) + 4, 20)
    c.map(2, 18 - len(rows), rows, PUFFIN)
    c.outline()
    return c


def chick(name):
    c = Cel(13, 14)
    c.map(2, 2, CHICK[name].split(), CHICK_KEY)
    c.outline()
    return c


def perched(c, x, y, k, right):
    """One on its ledge, from far enough: a black back, a white front, a spark of orange."""
    rows = [['.kk.', 'kwwo', 'kwv.', 'kww.', 'kwv.'], ['.kk.', 'kwwo', 'kkww', '.kwv'], ['.kk.', 'kwwo', 'kwv.', '.kv.']][k % 3]
    c.map(x, y - len(rows), rows, PUFFIN, not right)


def cliff(x0, x1, seed):
    """Columns of black rock, broken off at all heights, as the sea leaves such a thing: each with its lit side, its joints, the
    step it stands on; what ten thousand puffins do to a ledge; the turf hanging over the top."""
    low = {x: y for x, y in lowest().items() if x0 <= x <= x1}
    top0 = min(low.values())
    w, h = (x1 - x0 + 1) * TILE + 16, (max(low.values()) - top0 + 1 + HIGH) * TILE + 14
    c, yy, xx = canvas(w, h)
    g = rng(seed)
    at = lambda px: low[min(x1, max(x0, x0 + int(px - 8) // TILE))]
    edge = np.array([(at(x) - top0 + 1) * TILE for x in range(w)], float)
    smooth = np.convolve(np.pad(edge, 6, 'edge'), np.ones(13) / 13, 'valid')          # the grass's steps, rounded
    edge = np.maximum(smooth, edge - 3) + 2 * np.sin(np.arange(w) / 9. + seed)
    foot = edge + HIGH * TILE + 2
    x, k = 4, 0
    ledges = []
    while x < w - 5:
        n = int(g.integers(5, 10))
        if x + n > w - 5:
            n = w - 4 - x
        mid = min(w - 1, x + n // 2)
        t0 = int(edge[mid] - 2)
        b0 = int(foot[mid] + g.integers(-5, 5) - (9 if x < 10 or x > w - 16 else 0))
        shade = int(g.random() < .33) - int(g.random() < .25)
        # a column stands in two or three lengths, each further out than the last
        cuts = sorted(g.integers(t0 + 16, b0 - 8, 2)) if b0 - t0 > 40 else []
        y = t0
        for j, y1 in enumerate(list(cuts) + [b0]):
            if y1 - y < 9 and j < len(cuts):
                continue
            base = 2 + (j == len(cuts)) * 0 + (shade if j else shade - 1)
            base = max(1, min(3, base))
            c.rect(x, y, x + n - 1, y1, C(ROCK, base))
            c.rect(x, y, x + 1, y1, C(ROCK, base + 1))
            c.rect(x + n - 2, y, x + n - 1, y1, C(ROCK, base - 1))
            c.rect(x + n - 1, y, x + n - 1, y1, C(ROCK, 0))
            if j:                                                     # its broken head, on which the light falls and somebody sits
                c.rect(x - 1, y, x + n - 1, y + 2, C(ROCK, 4)); c.rect(x + n - 2, y + 1, x + n - 1, y + 2, C(ROCK, 3))
                c.rect(x, y + 3, x + n - 1, y + 3, C(ROCK, 0))
                ledges.append((x, y, n))
            for q in range(y + int(g.integers(9, 15)), y1 - 4, int(g.integers(11, 19))):   # joints
                c.rect(x + 1, q, x + n - 2, q, C(ROCK, base - 1))
            y = y1
        x += n
    for lx, ly, n in ledges:                                          # whitewash, then whoever did it
        if g.random() < .72:
            for q in range(lx, lx + n - 1):
                long = int(g.integers(2, 13) * (1 if (q - lx) % 3 else 1.6))
                if g.random() < .7:
                    for s in range(long):
                        if c.a[min(h - 1, ly + 1 + s), q]:
                            c.dot(q, ly + 1 + s, C('plaster', 5 if s < long * .4 else 3 if s < long * .8 else 2))
    for i, (lx, ly, n) in enumerate(ledges):
        if g.random() < .66 and ly > edge[min(w - 1, lx)] + 10:
            perched(c, lx + 1, ly + 1, i, g.random() < .6)
    wet = c.a & (yy > foot[None, :] - 9 + 3 * noise(h, w, 6, seed + 2))
    c.shade(wet, -1)
    lip = (yy > edge[None, :] - 9) & (yy <= edge[None, :] + 1 + 4 * noise(h, w, 5, seed + 4)) & (xx > 4) & (xx < w - 5)
    c.fill(lip, 'grass', np.where(yy > edge[None, :] - 1, 1, np.where(yy > edge[None, :] - 4, 3, 2)))
    for q in range(5, w - 6):                                         # turf hanging over
        for s in range(int(g.integers(0, 6) * (g.random() < .5))):
            c.dot(q, edge[q] + 2 + s, C('grass', 1 if s else 2))
        if g.random() < .22:
            c.dot(q, edge[q] - 2, C('grass', 5)); c.dot(q, edge[q] - 3, C('grass', 4))
        if g.random() < .05:                                          # thrift
            for dx, dy in ((0, 0), (1, 0), (0, -1), (1, -1)):
                c.dot(q + dx, edge[q] - 3 + dy, C('petal', 2 if dy else 1 + dx))
    below = grow(c.a) & ~c.a & (yy > edge[None, :] + 4)
    c.c = np.where(below, INK, c.c)
    out = Cel(w + 2, h + 2)
    out.put(c, 1, 1)
    return out, {'foot': [9, TILE - 1], 'row': top0, 'column': x0}


def surf(frame, seed):
    """White water against the foot of it, 64 wide, its ends meeting."""
    c, yy, xx = canvas(66, 30)
    g = rng(seed)
    a = frame / 4 * 2 * np.pi
    for x in range(64):
        s = x / 64 * 2 * np.pi
        up = 5 + 2.4 * np.sin(s * 2 + a) + 1.8 * np.sin(s * 5 - a) + 1.3 * np.sin(s * 9 + a * 2)
        base = 16 + 1.6 * np.sin(s * 3 + seed)
        for y in range(int(base - up), int(base + 1)):
            c.dot(x + 1, y, C('ice', 5 if y < base - up * .35 else 4))
        c.dot(x + 1, base + 1, C('ice', 3))
        if np.sin(s * 4 - a + 1) > .2:
            c.dot(x + 1, base + 4 + np.sin(s * 3 + a), C('ice', 4)); c.dot(x + 1, base + 3 + np.sin(s * 3 + a), C('ice', 5))
        if np.sin(s * 3 + a + 2) > .55:
            c.dot(x + 1, base + 7 + np.sin(s * 2), C('ice', 3))
        if np.sin(s * 7 + a * 1 + seed) > .9:
            c.dot(x + 1, base - up - 2, C('ice', 5))
    return c


def school():
    """Signe's: whitewashed stone under a turf roof on which puffins stand about, a bell for two pupils, every lamp in the house lit."""
    c, p = masonry.plot(5, 3, 52)
    y = p.y
    masonry.rubble(c, p.x0 + 3, y - 33, p.x1 - 3, y, 21, 4, 6, (6, 12))
    yy, xx = masonry.grid_of(c)
    wall = (xx >= p.x0 + 3) & (xx <= p.x1 - 3) & (yy >= y - 33) & (yy <= y - 3)
    lime = noise(c.h, c.w, 8, 5, 5)
    stone = c.c % 8
    c.fill(wall, 'plaster', np.where(stone <= 1, 3, np.where((xx > p.x1 - 14) | (lime > .68), 4, 5)))
    for wx in (18, 73):
        masonry.window(c, wx, y - 27)
        for x, lit in ((wx - 5, True), (wx + 16, False)):
            masonry.shutter(c, x, y - 27, 13, 4, lit, 'madder')
    m, ridge, foot = masonry.straw(c, 6, 97, 29, y - 29, 77, hip=13, sun=.3, ramp='grass', cap=False)
    g = rng(6)
    for _ in range(26):
        x = int(g.integers(14, 90)); yq = int(ridge[x] + g.integers(3, 24))
        if m[yq, x]:
            c.dot(x, yq, C('petal', 3)); c.dot(x + 1, yq, C('petal', 2))
    for x in (22, 46):                                                # ropes with a stone at each end: it blows here
        for q in range(int(ridge[x]), int(foot[x]) + 1):
            c.dot(x, q, C('canvas', 3 if q % 3 else 1))
        ball(c, x, foot[x] + 3, 3, 2.6, 'stone', (5, 4, 3, 2))
    smoke = [masonry.chimney(c, 76, 16, 39, 9, 12)]
    d = masonry.door(c, p.door(2), y, 'madder', stone=True)
    lamp = masonry.lantern(c, 64, y - 27)
    bx = 33                                                           # the bell in its little gallows on the ridge
    lay(c, lambda n: (n.rect(bx - 5, 15, bx - 4, 29, C('timber', 4)), n.rect(bx + 4, 15, bx + 5, 29, C('timber', 2)), n.rect(bx - 6, 14, bx + 6, 15, C('timber', 4)),
                      n.map(bx - 2, 17, '.gG. gGGh gGGh GGhh'.split(), key(gilt='.hgG')), n.dot(bx, 21, INK)))
    for x, right in ((56, True), (63, True), (16, False)):
        n = Cel(15, 20); n.map(2, 3, STANDS, PUFFIN, not right); n.outline()
        c.put(n, x, int(ridge[x + 6]) - 15)
    c.c[y + 1:] = -1
    c.c = np.where(grow(c.a & (c.c != INK)) & ~c.a, INK, c.c)
    c.c[y + 1] = np.where(c.a[y], INK, c.c[y + 1])
    masonry.rooted(c, y, 8, d)
    return c, p.facts(d, smoke, lamp)


def burrow():
    """A door, as they see it: a hole in the turf with a worn step."""
    c, yy, xx = canvas(24, 16)
    ball(c, 11.5, 8, 9, 5.5, 'grass', (5, 4, 3, 2))
    c.fill(ellipse(16, 24, 12, 9.5, 5.5, 3.6), 'soil', 2)
    c.fill(ellipse(16, 24, 12, 9, 4.6, 3), 'ink', 0)
    c.fill(ellipse(16, 24, 12, 13, 5, 1.4), 'soil', 4)
    for x in (4, 6, 18, 20):
        c.line(x, 5, x + (1 if x > 10 else -1), 2, C('grass', 4))
    return c, {'foot': [12, 13]}


def boot():
    """Left out in the rain by somebody with one dry foot."""
    c, yy, xx = canvas(22, 22)
    solid(c, poly(22, 22, [(6, 5), (11, 5), (12, 12), (16, 14), (17, 17), (6, 17)]), 'boot', 3)
    c.rect(5, 4, 11, 5, C('boot', 4)); c.rect(7, 4, 10, 4, INK)
    c.rect(6, 17, 17, 17, C('boot', 0)); c.line(9, 10, 11, 9, C('straw', 3)); c.line(9, 12, 11, 11, C('straw', 3))
    ink(c)
    return done(c, 11)


def pail():
    """On its side: an invitation."""
    c, yy, xx = canvas(30, 24)
    solid(c, poly(24, 30, [(9, 8), (23, 6), (23, 20), (9, 18)]), 'oak', 3)
    for x in (12, 20):
        c.line(x, 8, x, 18, C('blackiron', 2)); c.dot(x, 9, C('blackiron', 4))
    c.fill(ellipse(24, 30, 23, 13, 3, 7), 'oak', 4); c.fill(ellipse(24, 30, 23.4, 13, 2, 5.6), 'ink', 0)
    ink(c)
    return done(c, 16)


def basin():
    """The wash, half in and half out."""
    c, yy, xx = canvas(38, 26)
    solid(c, poly(26, 38, [(6, 12), (31, 12), (28, 22), (9, 22)]), 'straw', 2, 1)
    for x in range(8, 30, 4):
        c.line(x, 13, x + 1, 21, C('straw', 1)); c.line(x + 1, 13, x + 2, 21, C('straw', 3))
    for y in (16, 19):
        c.rect(8, y, 29, y, C('straw', 1))
    for x, r, ramp in ((12, 5, 'plaster'), (19, 6, 'woad'), (26, 4, 'plaster')):
        ball(c, x, 10, r, 4, ramp, (5, 4, 3, 2))
    c.fill(poly(26, 38, [(27, 9), (32, 11), (33, 19), (29, 18)]), 'plaster', 4); c.line(33, 12, 33, 19, C('plaster', 2))
    ink(c)
    return done(c, 18)


def lamp(lit):
    """A storm lantern on a driftwood post: what one lights for them."""
    c, yy, xx = canvas(22, 42)
    g = 36
    rod(c, [(9, g), (10, 20), (9, 7)], 1.3, 'drift', 3)
    rod(c, [(9, 9), (15, 8)], .8, 'drift', 4)
    for x, r in ((5, 3), (12, 3.4)):
        ball(c, x, g - 1, r, 2.2, S, (5, 4, 3, 2))
    glass = (lambda a, b: (C('plaster', a), C('flame', b))) if lit else (lambda a, b: C('slate', a - 1))
    c.map(12, 9, ['..i..', '.iIj.', 'iIIij', '.GYJ.', '.GyJ.', '.GyJ.', 'iIijj', '.ijj.'], {'i': C('blackiron', 3), 'I': C('blackiron', 4), 'j': C('blackiron', 2), 'J': C('blackiron', 1), 'G': glass(5, 4), 'Y': glass(4, 3), 'y': glass(4, 4)})
    ink(c)
    return done(c, 9, flame=[14, 13])


def jump():
    """The flat stone at the edge, worn by thirty years of the same two feet."""
    c, yy, xx = canvas(42, 20)
    solid(c, poly(20, 42, [(5, 7), (14, 4), (33, 5), (38, 9), (34, 14), (10, 15)]), 'stone', 4, 1)
    c.fill(ellipse(20, 42, 17, 9, 3.4, 2), 'stone', 3); c.fill(ellipse(20, 42, 25, 9, 3.4, 2), 'stone', 3)
    c.rect(11, 14, 33, 15, C('stone', 2))
    for x, y in ((6, 13), (36, 12), (30, 15)):
        c.line(x, y, x - 1, y - 3, C('grass', 3)); c.line(x + 1, y, x + 2, y - 3, C('grass', 4))
    ink(c)
    return done(c, 20)


def box(n, lid=False):
    """A fish box with `n` in it, who were all going somewhere else."""
    c, yy, xx = canvas(34, 32)
    spots = [(6, 9), (13, 8), (20, 9), (9, 12), (17, 12), (23, 12), (5, 14), (12, 14), (19, 15), (24, 15)]
    c.rect(4, 15, 29, 19, C('oak', 1))
    for i in sorted(range(n), key=lambda i: spots[i][1]):
        x, y = spots[i]
        m = Cel(34, 32)
        m.map(x - 2, y - 2, '..SSS. .SSSSs .SgeBb .SsggB Ssswww nssww.'.split() if i % 3 else '.SSS.. sSSSS. bBegS. Bggss. wwwssS .wwssn'.split(), CHICK_KEY)
        m.outline(); c.put(m, 0, 0)
    plank(c, 3, 17, 30, 21, 4, 'oak'); plank(c, 3, 22, 30, 26, 3, 'oak')
    for x in (4, 28):
        c.rect(x, 17, x + 1, 26, C('oak', 2)); c.dot(x, 19, C('blackiron', 3)); c.dot(x, 24, C('blackiron', 3))
    c.rect(13, 19, 19, 20, C('oak', 0))
    ink(c)
    return c


def carried(n):
    """The same box as it is on the hero's arms, at their own size: the heads in two rows."""
    c, yy, xx = canvas(26, 24)
    for i in range(n):
        if i >= 5:
            c.map(2 + (i - 5) * 4, 7, ['.SS.', 'SggB', 'SegB', 'Swww'], CHICK_KEY)
    c.c = np.where(grow(c.a) & ~c.a, INK, c.c)
    front = Cel(26, 24)
    for i in range(min(n, 5)):
        front.map(3 + i * 4, 10 + i % 2, ['.SS.', 'SggB', 'SegB', 'Swww'] if i % 3 else ['.SS.', 'BggS', 'BgeS', 'wwwS'], CHICK_KEY)
    front.outline()
    c.put(front, 0, 0)
    plank(c, 2, 14, 23, 17, 4, 'oak'); plank(c, 2, 18, 23, 20, 3, 'oak')
    c.rect(2, 14, 2, 20, C('oak', 5)); c.rect(10, 16, 15, 16, C('oak', 0))
    ink(c)
    return c


def slate():
    """The count: thirty years of it, rubbed out every evening. The game chalks the last of it."""
    c, yy, xx = canvas(48, 46)
    g = 40
    post(c, 6, 6, g, (4, 3, 1)); post(c, 39, 6, g, (4, 3, 1))
    plank(c, 4, 6, 43, 9, 3)
    c.rect(8, 10, 39, 30, C('slate', 0)); c.rect(9, 11, 38, 29, C('slate', 1))
    c.fill((noise(c.h, c.w, 8, 4, 3) > .7) & (xx > 9) & (xx < 38) & (yy > 11) & (yy < 29), 'slate', 2)
    plank(c, 4, 31, 43, 34, 4); c.rect(30, 29, 33, 30, C('plaster', 5))
    ink(c)
    return done(c, 23, board=[9, 11, 30, 19])


def pieces():
    low = lowest()
    main = [x for x in low if x < 24]
    far = [x for x in low if x > 24]
    out = {'cliff': cliff(min(main), max(main), 12), 'cliff_far': cliff(min(far), max(far), 31), 'school': school(), 'burrow': burrow(), 'boot': boot(), 'pail': pail(), 'basin': basin(),
           'lamp': lamp(True), 'lamp_off': lamp(False), 'jump': jump(), 'slate': slate()}
    out['surf'] = [surf(f, 2) for f in range(4)], {'foot': [1, 17]}
    foot = lambda c: {'foot': [c.w // 2, c.h - 2]}
    for name, rows in (('puffin', [STANDS, STANDS, BLINKS, STANDS]), ('puffin_bow', [STANDS, NODS, BOWS, BOWS, NODS]), ('puffin_walk', [STEP, STANDS, STEP2, STANDS]), ('elder', [ELDER, [r.replace('e', 'w') for r in ELDER]])):
        cels = [puffin(r) for r in rows]
        out[name] = cels, foot(cels[0])
    for name, frames in (('chick', ['stand', 'stand', 'blink', 'stand']), ('chick_run', ['run_1', 'run_2']), ('chick_sulk', ['sulk', 'sulk'])):
        cels = [chick(f) for f in frames]
        out[name] = cels, foot(cels[0])
    cels = [box(n) for n in range(11)]
    out['box'] = cels, {'foot': [17, 27]}
    out['carried'] = [carried(n) for n in range(11)], {'foot': [13, 21]}
    return out


if __name__ == '__main__':
    pack(FAMILY, pieces())
