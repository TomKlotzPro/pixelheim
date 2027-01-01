"""The great map's own picture (scripts/realm_screen.gd): the realm as it lies, seen from high up by whoever wears the crown.
Every place stands where the game's maps have it (LAY), so a camp's mark (`facts`) lies on the camp. `python realm.py` paints
realm.png, realm_village.png (the same before there is a castle) and the marks laid over them (realm_foe, realm_free, realm_company, realm_ring) into the ledger's folder."""
import json, os
from ink import *
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.join(HERE, '../..'); OUT = os.path.join(ROOT, 'assets/ui/book/ledger')
WIDE, TALL = 188, 134
# Where a map's first cell lies on the picture, and how large a cell of it is there. The Reach fills the middle; each other
# land hangs from the way out that leads to it.
LAY = {'overworld': (42, 38, 1.083, 1.0), 'blackiron': (6.8, 36.4, .64, .72), 'mirefen': (5.4, 66.7, .62, .66), 'saltmere': (47.3, 104, .68, .8),
       'deepwood': (146, 67.4, .62, .72), 'greyhold': (146, 32.6, .62, .68), 'frostgate': (93.2, 7.9, .8, .64)}
NAMES = {'town': (105, 107), 'saltmere': (57, 124), 'blackiron': (24, 64), 'mirefen': (28, 101), 'deepwood': (162, 100), 'greyhold': (162, 55), 'frostgate': (128, 36)}
K, SOFT = '2e1c28', '5c4a58'
RED, THATCH, SLATE, MOSS, SNOW = ('e8826a', 'c4524a', '8e343c'), ('f6d27c', 'd8a24e', 'a06c38'), ('a9bcd8', '7488b0', '4c5a84'), ('b4c874', '829c50', '5a783e'), ('ffffff', 'dfe9f4', 'a4b8d8')
HOME = ['...K...', '..KaK..', '.KabcK.', 'KabbbcK', 'KKwwWKK', '.KwdWK.', '.KwdWK.']
MEADOW = ['d8e094', 'bdd078', 'a0bd64', '82a456', '64884c']; ASHES = ['cdbfb6', 'b5a6a0', '9c8d8c', '807480', '655b6e']; FEN = ['a4b27a', '879c68', '6a835a', '4f6a50', '3a5248']
WHITE = ['ffffff', 'eef4f7', 'd6e4ee', 'b2c9e0', '8aa6ca']; RUST = ['e6c496', 'cfa474', 'b0845c', '8c6450', '6a4a4a']; WOOD = ['94b060', '769852', '587e4a', '426648', '304e44']
DARK = ['6e9052', '53784a', '3e6244', '2e4c42', '243c3e']; MOOR = ['d6d098', 'bebb7e', 'a1a06a', '82845c', '646a54']; CRAG = ['cfc4c4', 'ada2ac', '8a8094', '6a627c', '4e4864']; SAND = ['fdf0c4', 'f3dca2', 'dcb87e']
SEA = ['c4e8dc', '8accca', '5cacc0', '4088ac', '346c96']
LANDS = [('ash', 94, 53, 52, 17), ('green', 98, 92, 40, 21), ('fen', 60, 90, 17, 17), ('rust', 22, 50, 24, 15), ('mire', 22, 84, 23, 19), ('moor', 166, 46, 23, 15), ('deep', 167, 84, 22, 20), ('snow', 124, 20, 27, 18),
         ('crag', 44, 18, 44, 17), ('crag', 172, 14, 22, 15), ('green', 62, 114, 24, 14), ('green', 150, 112, 40, 12), ('mire', 16, 116, 24, 12)]
TONES = {'ash': ASHES, 'green': MEADOW, 'fen': FEN, 'rust': RUST, 'mire': FEN, 'moor': MOOR, 'deep': WOOD, 'snow': WHITE, 'crag': CRAG}


def at(land, x, y):
    a, b, u, v = LAY[land]; return a + (x + .5) * u, b + (y + .5) * v


def facts():
    """ledger.json's `realm`: where each camp's mark has its foot and each place its name, on the picture."""
    camps = json.load(open(os.path.join(ROOT, 'assets/data/realm.json')))['camps']; spawns = {s['id']: s for s in json.load(open(os.path.join(ROOT, 'assets/data/combat.json')))['spawns']}
    return {'camps': {c['id']: [round(q) for q in at(c['mapId'], spawns[c['spawn']]['x'], spawns[c['spawn']]['y'])] for c in camps}, 'names': {k: list(v) for k, v in NAMES.items()}}


def coast():
    """The land's southern edge, Saltmere's bay cut into it."""
    line_ = curve([(-4, 127), (18, 125), (34, 122), (50, 121), (62, 119), (74, 121), (83, 118), (86, 111), (90, 107), (100, 111), (116, 114), (134, 112), (150, 116), (168, 113), (192, 116)], False, 30)
    foot = {}
    for x, y in line_: foot[math.floor(x)] = max(foot.get(math.floor(x), 0), y)
    return {(x, y) for x in range(WIDE) for y in range(TALL) if y < foot.get(x, 118)}


def lands(p, land):
    """Whose country each pixel is, its border as a walker would find it, and its wash in broad flat patches."""
    a, b, c = noise(13, 3), noise(5, 4), noise(17, 8); whose = {}
    for x, y in land:
        dx, dy = (a(x, y) - .5) * 15 + (b(x, y) - .5) * 5, (a(x + 90, y) - .5) * 11 + (b(x, y + 90) - .5) * 4
        whose[x, y] = min(LANDS, key=lambda k: ((x + dx - k[1]) / k[3]) ** 2 + ((y + dy - k[2]) / k[4]) ** 2)[0]
        p.px[x, y] = TONES[whose[x, y]][max(0, min(4, math.floor(.6 + c(x + dx * 1.6, y * 1.5 + dy * 2.4) * 2.1)))]
    for q in land:                                                              # where one meets another the brush went twice
        n = [whose.get((q[0] + 1, q[1])), whose.get((q[0], q[1] + 1))]
        if any(k and k != whose[q] for k in n) and b(*q) > .42: p.px[q] = TONES[whose[q]][3]
    return whose


def sea(p, land):
    water = p.all - land; k = noise(7, 21); p.put(water, SEA[4]); far_ = {}; edge = set(land)
    for d in range(1, 24):
        ring_ = near(edge) & water; edge |= ring_
        for q in ring_: far_[q] = d
    p.tone(water, SEA, lambda x, y: 1 + ((far_.get((x, y), 24) + (k(x, y) - .5) * 3) / 4.2) ** .8)
    p.put({q for q in near(land) & water if k(q[0] * 2, q[1]) > .35}, 'f4fbf0'); p.put(rim(land, 0, 1), SAND[2])
    beach = {q for q in land & grow(water, 5) if 44 < q[0] < 92 and k(*q) > .2}; p.put(beach, SAND[1]); p.put({q for q in beach if k(q[0] + 40, q[1]) > .55}, SAND[0]); p.put(beach & rim(land, 0, 1), SAND[2])
    for i in range(34):
        x, y = int(rnd(i, 71) * WIDE), int(116 + rnd(i, 72) * 17)
        w = box(x, y, x + 2 + int(rnd(i, 73) * 4), y + 1)
        if w <= water - grow(land, 3): p.put(w, SEA[1 if i % 3 else 0])


def home(p, x, foot, roof, wall=('fff2d6', 'd9bd98')):
    p.rows(x, foot - 7, HOME, {'K': K, 'a': roof[0], 'b': roof[1], 'c': roof[2], 'w': wall[0], 'W': wall[1], 'd': '6e4030'})


def peak(p, x, foot, h, w, tones, seed, snow=0.0, ink_=SOFT):
    """One hill or mountain, lit from the left, its ridge winding down."""
    top = (x + (rnd(seed, 1) - .5) * w * .2, foot - h); s = lambda i: (rnd(seed, i) - .5) * w * .1
    m = poly((x - w * .52, foot + 1), (x - w * .3 + s(2), foot - h * .42), (x - w * .14 + s(3), foot - h * .72), top, (x + w * .16 + s(4), foot - h * .66), (x + w * .3 + s(5), foot - h * .36), (x + w * .52, foot + 1))
    p.put({q for q in near(m) if (q[0], q[1] + 1) in m or q[1] < foot - 1}, ink_); ridge = noise(4, seed + 40)
    for a, b in m:
        t = (b - top[1]) / h; r = top[0] + (ridge(3, b) - .5) * w * .22 * t + t * w * .05
        p.px[a, b] = tones[(0 if a < r - w * .16 * t - 1 else 1) if a < r else (3 if a > r + w * .2 * t + 1 else 2 if t > .75 else 3)]
        if snow and t < snow + (rnd(a // 2, seed) - .5) * .22: p.px[a, b] = WHITE[0 if a < r else 3]
    for i in range(int(w / 7)):                                                 # what the water cut
        a, b = x + (rnd(seed, i, 6) - .62) * w * .62, foot - h * (.12 + rnd(seed, i, 7) * .3); p.put(line((a, b), (a - 1.5, foot)) & m, tones[2])
    return m


def crown(p, x, foot, r, tones, seed):
    m = oval(x, foot - r - 1, r, r * .92); p.put({(math.floor(x), foot)}, '4a3a3c'); p.put(near(m) & {q for q in near(m) if q[1] >= foot - r - 1 or q[0] > x}, tones[4]); p.put(m, tones[2]); p.put(m - shift(m, -1, -1), tones[3]); p.put(m - shift(m, 1, 1), tones[1]); p.put({(math.floor(x - r * .4), math.floor(foot - r * 1.7))}, tones[0])


def pine(p, x, foot, h, tones, snowy=False):
    for i in range(h):
        w = (i % 3 + i // 2) // 2 + (i > h * .5); row = box(x - w, foot - h + i, x + w + 1, foot - h + i + 1); p.put(row, tones[2]); p.put({(x + w, foot - h + i)}, tones[4]); p.put({(x - w, foot - h + i)}, WHITE[0] if snowy and i % 3 == 2 else tones[1])
    p.put({(x, foot)}, '4a3438')


def wood(p, whose, name, step, tones, keep, kind='crown', seed=5, chance=1.0, r=2.3):
    """Trees over all of a country but where `keep` says no, those at the back first."""
    for y in range(0, TALL, step):
        for x in range(0, WIDE, step):
            a, b = round(x + rnd(x, y, seed) * step), round(y + rnd(y, x, seed) * step)
            if whose.get((a, b)) != name or (a, b) in keep or rnd(a, b, seed + 1) > chance: continue
            if kind == 'crown': crown(p, a + .5, b, r + rnd(a, b) * .8, tones, seed)
            elif kind == 'pine': pine(p, a, b, 5 + int(rnd(a, b) * 3), tones, name == 'snow')
            elif (a, b - 5) not in keep: s = 1 if rnd(b, a) > .5 else -1; p.put({(a, b - i) for i in range(6)} | {(a + s, b - 3), (a + 2 * s, b - 4), (a + 2 * s, b - 5), (a - s, b - 2), (a - 2 * s, b - 3)}, tones[4])   # a burnt trunk, its boughs at two heights: neither a letter nor a cross


ROADS = [[(106, 80), (105, 75), (97, 72), (95, 69), (95, 60), (95, 48), (95, 42)], [(40, 72), (62, 71), (95, 71), (128, 72), (148, 71), (151, 76), (152, 85), (164, 87), (176, 86)], [(95, 54), (112, 54), (130, 53), (148, 53), (160, 53), (167, 49)],
         [(95, 49), (106, 48), (115, 47), (116, 40), (117, 30), (121, 24)], [(95, 58), (76, 58), (58, 58), (42, 58), (34, 54), (26, 54)], [(59, 72), (60, 84), (59, 98), (61, 108), (66, 112)], [(42, 72), (34, 72), (30, 80), (20, 84), (12, 84)], [(95, 49), (82, 49), (68, 49)]]


def road(p, land):
    paths = set().union(*(stroke([(x + .5, y + .5) for x, y in r]) for r in ROADS)) & land; p.put(shift(paths, 0, 1) & land, '7c6250', land); p.put(paths, 'f8e6b4'); return grow(paths, 2)


def river(p):
    """Down from the hills by Greyhold, past the village, through the fen and out to sea."""
    m = brush([(158, 63), (140, 67), (118, 66), (95, 68), (70, 66), (48, 68), (30, 70), (20, 78), (18, 92), (15, 106), (17, 118), (14, 130)], 1.5, 3.4, 5)
    p.put(near(m), '4a6a74'); p.put(m, SEA[2]); p.put(rim(m, 0, -1), SEA[3]); p.put({q for q in m - rim(m, 0, -1) if rnd((q[0] - q[1]) // 3, q[1], 4) > .84}, SEA[0])
    for a, b, c, d in ((92, 64, 98, 70), (15, 83, 23, 87)):                     # the two bridges
        b_ = box(a, b, c, d); p.put(near(b_), K); p.put(b_, 'c8a070'); p.put({q for q in b_ if (q[1] if d - b > 5 else q[0]) % 2}, '9c7050')
    return grow(m, 1)


def village(p):
    """Before its walls and its castle: the roofs about the town hall, and the clock that is a little fast."""
    ground = oval(105, 93, 20, 8); p.put(ground, 'e4cc94'); p.put({q for q in ground if noise(4, 31)(*q) > .6}, 'cbb880')
    for x, foot, roof in ((92, 90, SLATE), (112, 89, RED), (86, 95, RED), (118, 94, THATCH)): home(p, x, foot, roof)
    wall = box(99, 88, 111, 96); p.put(near(wall), K); p.put(wall, 'e8e4e6'); p.put(box(109, 88, 111, 96), 'a8a2b4')
    roof = poly((97, 89), (100, 82), (110, 82), (113, 89)); p.put(near(roof), K); p.put(roof, SLATE[1]); p.put(rim(roof, 0, -1), SLATE[0]); p.put({q for q in roof if q[0] > 108}, SLATE[2])
    bell = box(103, 75, 107, 83); p.put(near(bell), K); p.put(bell, 'fff2d6'); p.put(box(106, 75, 107, 83), 'd9bd98'); p.put({(104, 78), (105, 78), (104, 79)}, K)
    cap = poly((102, 75), (105, 70), (108, 75)); p.put(near(cap), K); p.put(cap, SLATE[1]); p.put(box(104, 91, 107, 96), RED[1]); p.put({(101, 91), (101, 92), (109, 91), (109, 92)}, '5cacc0')
    for x, foot, roof in ((93, 101, THATCH), (101, 104, RED), (110, 102, SLATE)): home(p, x, foot, roof)


def town(p):
    """The village that became a city, its castle and its walls."""
    x0, x1, back, front = 86, 124, 84, 100
    ground = box(x0, back, x1, front); p.put(ground, 'e4cc94'); p.put({q for q in ground if noise(4, 31)(*q) > .6}, 'cbb880')
    wall = box(x0, back - 4, x1, back); p.put(near(wall), K); p.put(wall, 'a8a2b4'); p.put(box(x0, back - 4, x1, back - 3), 'dcd6da'); p.put({(x, back - 5) for x in range(x0, x1) if x % 3 == 0}, 'dcd6da')
    for x, foot, roof in ((103, 90, RED), (110, 90, THATCH), (117, 90, SLATE), (106, 94, SLATE), (113, 94, RED), (103, 98, THATCH), (110, 98, RED), (117, 98, THATCH)): home(p, x, foot, roof)
    for x, foot, h, w in ((88, 98, 12, 4), (97, 98, 12, 4), (92, 98, 15, 5)):   # the castle: three towers and the hall between them
        m = box(x, foot - h, x + w, foot); p.put(near(m), K); p.put(m, 'c4bfcc'); p.put(box(x + w - 1, foot - h, x + w, foot), '8e88a2'); p.put(box(x, foot - h, x + 1, foot), 'e8e4e6')
        r = poly((x - 1, foot - h), (x + w / 2, foot - h - 5), (x + w + 1, foot - h)); p.put(near(r), K); p.put(r, 'c4465a'); p.put({q for q in r if q[0] >= x + w / 2}, '8e2c48'); p.put({(x + w // 2, foot - h + 3), (x + w // 2, foot - h + 4)}, K)
    p.put(box(93, 93, 96, 98), '5a3440'); p.put({(94, y) for y in range(73, 79)}, K); p.rows(95, 73, ['rrrr', 'ryyr', 'rrr.'], {'r': 'd63a48', 'y': 'f5cd4e'})
    wall = box(x0 - 1, front - 1, x1 + 1, front + 3); p.put(near(wall), K); p.put(wall, 'a8a2b4'); p.put({(x, front - 1) for x in range(x0 - 1, x1 + 1)}, 'dcd6da'); p.put({(x, front - 2) for x in range(x0 - 1, x1 + 1) if x % 3}, K); p.put({(x + (y % 2) * 2, y) for x in range(x0, x1, 4) for y in (front, front + 1)} & wall, '8a849c')
    for x in (x0 - 3, x1 - 1):
        for foot, h in ((back + 1, 8), (front + 3, 9)): m = box(x, foot - h, x + 4, foot); p.put(near(m), K); p.put(m, 'c4bfcc'); p.put(box(x + 3, foot - h, x + 4, foot), '8e88a2'); p.put({(x + 1, foot - h - 1), (x + 3, foot - h - 1)}, K); p.put({(x + 1, foot - h + 3), (x + 1, foot - h + 4)}, 'c4465a')
    p.put(box(104, back - 5, 109, back), K); p.put(box(105, back - 4, 108, back), 'f8e6b4')


def hubs(p):
    """Each place by the thing one knows it by."""
    for x, f, roof in ((52, 113, SLATE), (60, 112, THATCH), (56, 118, MOSS), (65, 117, RED)): home(p, x, f, roof)
    p.put(box(74, 118, 77, 128), K); p.put(box(75, 118, 76, 128), 'c89a68')      # Saltmere: a jetty, a lighthouse, a sail
    rock = oval(93.5, 121, 4.5, 2); p.put(near(rock), 'f4fbf0'); p.put(rock, CRAG[2]); p.put(rim(rock, 0, -1), CRAG[0])
    p.rows(91, 109, ['..K..', '.KKK.', '.KlK.', 'KKKKK', '.KwK.', '.KrK.', '.KrK.', 'KwwWK', 'KwwWK', 'KrrRK', 'KrrRK', 'KwwWK', 'KKKKK'], {'K': K, 'l': 'ffe07c', 'w': 'fffaf0', 'W': 'd2c4c0', 'r': 'cc5644', 'R': '943440'})
    p.rows(116, 121, ['....K....', '...KwK...', '...KwwK..', '..KKwwwK.', '....K....', 'KKKKKKKKK', '.KnnnnnK.', '..KKKKK..'], {'K': K, 'w': 'fffaf0', 'n': 'a8683c'})
    for x, f in ((9, 53), (14, 58)): home(p, x, f, SLATE)   # Blackiron: the headframe over the shaft, its heap
    p.put(line((18, 53), (22, 38)) | line((27, 53), (23, 38)) | line((19, 48), (26, 48)) | line((20, 43), (25, 43)) | line((19, 48), (25, 43)), K); p.put(oval(22.5, 38, 2.6, 2.6), K); p.put(oval(22.5, 38, 1.5, 1.5), 'd8c4a0'); p.put(poly((25, 54), (31, 48), (38, 54)), '4a3e4c'); p.put(rim(poly((25, 54), (31, 48), (38, 54)), -1, -1), '7c6c78')
    for x, f in ((24, 94), (31, 89)):                                            # the Mirefen: huts on legs, lamps on poles
        home(p, x, f - 2, MOSS, ('d8c49c', 'a88c68')); p.put({(x + 1, f), (x + 5, f), (x + 1, f - 1), (x + 5, f - 1)}, K)
    for x, f in ((36, 92), (9, 97), (38, 81)): p.put(box(x, f - 6, x + 1, f), K); p.put(box(x - 1, f - 8, x + 2, f - 5), K); p.put({(x, f - 7), (x, f - 6)}, 'ffe88c')
    keep = box(155, 35, 169, 48); p.put(near(keep), K); p.put(keep, 'a4a0b0'); p.put(box(155, 35, 169, 36), 'd4d0da'); p.put({q for q in keep if q[1] % 3 == 0 and (q[0] + q[1]) % 4 < 2}, '88849a')   # Greyhold: walls with a bite out of them
    bite = ['mmmmmmmm', 'KmmmmmmK', 'aKmmmmKa', 'aKmmmKKa', 'aaKKKaaa']; p.rows(159, 34, bite, {'m': MOOR[2], 'K': K, 'a': 'a4a0b0'})
    for x, h in ((152, 18), (167, 13)): m = box(x, 49 - h, x + 5, 49); p.put(near(m), K); p.put(m, 'bcb8c4'); p.put(box(x + 3, 49 - h, x + 5, 49), '88849a'); p.put(box(x, 49 - h, x + 1, 49), 'dcd8de'); p.put({(x + 1, 48 - h), (x + 3, 48 - h)}, K); p.put({(x + 2, 49 - h + 4), (x + 2, 49 - h + 5)}, K)
    p.put(box(159, 43, 163, 48), K); p.put({(154, 30 - i) for i in range(5)}, K); p.rows(155, 26, ['ppp', 'pp.'], {'p': '8a7a94'})
    m = box(114, 15, 122, 20); p.put(near(m), K); p.put(m, 'c4c8d8'); p.put(box(120, 15, 122, 20), '94a0c0'); d = oval(118, 14.5, 4, 4) & box(0, 0, WIDE, 15); p.put(near(d) & box(0, 0, WIDE, 15), K); p.put(d, '6c86b8'); p.put(rim(d, -1, -1), 'b4c9ea'); p.put(line((119, 13), (122, 9)), K); p.put({(120, 12)}, 'f2c14e'); p.put(box(117, 17, 119, 20), K)   # the Frostgate: Liane's dome
    home(p, 107, 28, SNOW); home(p, 122, 31, SNOW); ice = oval(136, 27, 6, 2.6); p.put(ice, WHITE[3]); p.put(rim(ice, 0, -1), WHITE[4]); p.put(box(133, 27, 137, 28), WHITE[0])
    pool = oval(155, 72, 4, 2.4); p.put(near(pool), WOOD[4]); p.put(pool, SEA[3]); p.put(box(153, 71, 156, 72), SEA[1])   # the Deepwood: its lake, and the old stones
    for x, h in ((170, 6), (174, 4), (178, 7)): m = box(x, 92 - h, x + 2, 92); p.put(near(m), K); p.put(m, 'b4b8b0'); p.put({(x + 1, 92 - j) for j in range(1, h + 1)}, '7c867e')


def mountain(p):
    """The one it all began under, and what still smokes in it."""
    peak(p, 74, 45, 17, 24, CRAG, 12, .2); peak(p, 113, 42, 13, 20, CRAG, 19, .3); peak(p, 94, 46, 34, 40, CRAG, 7, .26, K)
    p.put({(92, 12), (93, 12), (94, 12), (95, 12), (93, 13), (94, 13)}, 'e8703c'); p.put({(93, 12), (94, 12)}, 'ffc060')
    for i, (x, y, r) in enumerate(((95, 9, 1.6), (97, 6, 2.1), (101, 4, 2.6))): m = oval(x, y, r * 1.3, r); p.put(m, 'e4d6d4'); p.put(rim(m, 1, 1), 'b8a8b4')


def realm(town=town):
    p = Plate(WIDE, TALL); land = coast(); whose = lands(p, land); sea(p, land)
    for i, (x, f, h, w, t, s) in enumerate(((14, 24, 14, 22, CRAG, 0), (32, 20, 13, 20, CRAG, .3), (50, 24, 17, 26, CRAG, .3), (24, 33, 13, 22, CRAG, 0), (43, 34, 11, 20, CRAG, 0), (62, 34, 12, 20, CRAG, 0), (8, 38, 10, 16, RUST, 0), (38, 43, 8, 16, RUST, 0),
                                               (150, 22, 14, 22, CRAG, .4), (168, 19, 12, 20, CRAG, .4), (181, 25, 13, 20, CRAG, .2), (156, 31, 9, 17, CRAG, 0), (139, 38, 9, 17, CRAG, .3), (104, 17, 9, 13, CRAG, .6), (135, 13, 9, 15, CRAG, .7))): peak(p, x, f, h, w, t, i + 60, s)
    wet = river(p); mountain(p); busy = wet | road(p, land) | grow(p.all - land, 3)
    marks = set().union(*(oval(x, y - 4, 8, 7) for x, y in facts()['camps'].values()))
    homes = box(80, 72, 130, 106) | box(48, 104, 92, 128) | box(6, 34, 41, 60) | box(4, 74, 42, 99) | box(148, 26, 176, 52) | box(104, 8, 142, 30) | box(166, 82, 182, 94) | oval(155, 72, 6, 5) | box(66, 8, 118, 47); keep = busy | homes | marks
    wood(p, whose, 'ash', 11, ASHES, keep, 'bare', 6, .8); wood(p, whose, 'snow', 8, ['cfe0ea', '7ea6a4', '4f7c80', '3a6270', '2c4a5e'], keep, 'pine', 8, .7); wood(p, whose, 'deep', 5, DARK, busy | oval(155, 72, 6, 5) | box(168, 82, 181, 93) | marks, 'crown', 9, .97, 2.6)
    wood(p, whose, 'green', 7, WOOD, keep | {q for q in p.all if q[0] < 112 or q[1] > 108}, 'crown', 10, .85); wood(p, whose, 'green', 12, WOOD, keep, 'crown', 11, .4); wood(p, whose, 'moor', 10, WOOD, keep, 'crown', 12, .5, 1.9)
    for i in range(46):                                                         # reeds and standing water, in both marshes
        x, y = int(4 + rnd(i, 81) * 72), int(72 + rnd(i, 82) * 40)
        if whose.get((x, y)) in ('fen', 'mire') and (x, y) not in keep:
            if i % 3 == 0: m = oval(x, y, 3.4, 1.5); p.put(near(m), FEN[4]); p.put(m, '6e9c98'); p.put({(x - 1, y - 1), (x, y - 1)}, 'b8d6c4')
            else: p.put({(x, y), (x, y - 1), (x, y - 2), (x + 2, y), (x + 2, y - 1), (x - 2, y), (x - 2, y - 1)}, FEN[4]); p.put({(x, y - 3), (x + 2, y - 2)}, 'a87a50')
    town(p); hubs(p); p.rows(150, 123, ['K.....K', 'KK...KK', '.KKKKK.', '...K...', '..KKK..'], {'K': '2c5878'}); p.put(box(148, 128, 159, 129), SEA[0])
    t = p.torn(77, 9); p.px = {q: c for q, c in p.px.items() if q in t}; p.fringe(t); return p


FOE = ['..KK.......', '.KnKKKKKK..', '.KnpppPPPK.', '.KnpppPPPPK', '.KnppPPPPK.', '.KnpKPPKPK.', '.KnK.KK.K..', '.KNK.......', '..KnK......', '..KnK......', '..KnK......', '..KNK......', '...K.......']
FREE = ['..KK.......', '.KyyK......', '.KyKKKKKK..', '.KnrrrrrRK.', '.KnryryryRK', '.KnryyyyyRK', '.KnrYYYYYRK', '.KnrrrrrRK.', '.KnKKKKKK..', '.KnK.......', '.KnK.......', '.KNK.......', '..K........']
COMPANY = ['.......KK......', '......KyyK.....', '......KKrrK....', '......KKrrrK...', '.....KwKKKK....', '....KwwWK......', '...KwwrWWK.....', '...KwwrWWK..K..', '..KwwrrrWWK.KhK', '..KwwrKrWWK.KhK', '.KwwrKKKrWWKKnK', '.KwwrKKKrWWKKnK', '.KKKKKKKKKKKKKK']
PAL = {'K': K, 'n': 'b87844', 'N': '7a4a30', 'p': '5c4a6c', 'P': '41344f', 'r': 'd63a48', 'R': '98264a', 'y': 'f8d860', 'Y': 'd08a2c', 'w': 'fffaea', 'W': 'dcc8a4', 'h': 'd4d0dc'}


def mark(rows):
    """A mark laid on the map, a pale line round it so that it stands off whatever lies under."""
    p = Plate(len(rows[0]) + 2, len(rows) + 2); p.rows(1, 1, rows, PAL); p.put(near(set(p.px)), 'fff4d0'); return p


def ring():
    """The red ink round the camp one is looking at, drawn in one go: its two ends don't quite meet."""
    p = Plate(21, 19); turn_ = [(10 + 8.6 * math.cos(a / 24 * 6.283 - 1.9) * (1 + .012 * a), 9.4 + 7.4 * math.sin(a / 24 * 6.283 - 1.9) * (1 + .008 * a)) for a in range(25)]
    m = brush(turn_, 1.2, 2.0, .9); p.put(near(m), 'fff4d0'); p.put(m, 'cc3a2c'); return p


if __name__ == '__main__':
    for name, plate in (('realm', realm()), ('realm_village', realm(village)), ('realm_foe', mark(FOE)), ('realm_free', mark(FREE)), ('realm_company', mark(COMPANY)), ('realm_ring', ring())): plate.image().save(os.path.join(OUT, name + '.png'))
