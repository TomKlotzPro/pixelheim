"""A pan over a fire, seen close by (features/trade_cooking/pan_screen.gd): the two fires one cooks at, Sela's hearth and a camp's; the pan and the
hand that has it; what is cut into it, on its four sides, as it colours; the board, the four little pots, the spoon and the plate.

python -B pan.py [folder]: draws pan_hearth.png, pan_camp.png, pan_camp_day.png, pan_table.png, pan.png and pan.json again from nothing, in assets/world/.
python -B pan.py look OUT.png lays them together."""
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[0:0] = [HERE + '/../portraits', HERE + '/../opening']  # before this folder: its kit.py is another
from brushes import *
from PIL import Image
from great_waters import FIR, GRASS, fir, cloud, sky
from hands_forge import EMBER, LINE, OAK, STEEL, WALL, WORLD, coals, courses, pack, puff
from mine_things import GLOVE, glove, sleeve

W, H = 427, 240
FIRE = (214, 196)                                                          # the middle of it, on the ground
IRON = 'd8cfd4 a39bb0 6f6a88 4b4766 343050 241f3c 191430'.split()
COPPER = 'ffdca0 f0a868 c87a48 94503e 643744 3e2434'.split()
NIGHT = '2a3560 33406c 42507a 5b6488 7d7c94 a6929a'.split()
NOON = '6ea8dc 86bae4 a2cdea c0def0 dceaee f2f0e2'.split()
CLAY = 'f2d6a8 d8a878 b07f5c 805a50 563f48 382a3c'.split()
LINEN = 'fffaea f0e2c4 d8c3a4 b09a8c 7e6c78'.split()


def fire_lit(x, y, k=1.0): return math.hypot((x - FIRE[0]) / (190 * k), (y - FIRE[1]) / (150 * k))


def hearth():
    """Inside Sela's chimney: what hangs over it has fed forty."""
    l = Layer(W, H); m = box(0, 0, W, H); l.put(m, WALL[7])
    inner = {(x, y) for x in range(52, 375) for y in range(20, H) if y > 20 + 13 * (1 - math.sqrt(max(0, 1 - ((x - 213) / 166) ** 2)))}
    courses(l, m - inner, 0, H, lambda x, y: .5 + fire_lit(x, y, 1.25) * 2.1, 5, high=(19, 26), wide=(30, 52)); l.tidy(m - inner)
    courses(l, inner, 20, 200, lambda x, y: 3.5 + fire_lit(x, y, .8) * 2.2, 9, high=(12, 16), wide=(24, 44)); l.tidy(inner)
    for cx, r in ((150, 44), (214, 64), (272, 40)):                          # the soot, up the middle
        l.tint({(x, y) for x, y in inner if abs(x - cx - math.sin(y / 17) * 6) < r * (.5 + .5 * (200 - y) / 200) and noise(x / 11, y / 26, 4) > .36}, '120c20', .34)
    l.put({q for q in near(inner) if q[1] < H}, LINE); l.put({(x + (1 if x < 213 else -1), y) for x, y in near(inner) if y > 30}, WALL[1])
    floor = box(52, 200, 323, 40); l.put(floor, WALL[6]); l.tone(floor, WALL, lambda x, y: 1.9 + fire_lit(x, y, .62) * 3.2, 1.0, (26, 3), 21); l.runs(floor, 8)
    ash = oval(214, 214, 104, 17); l.tone(ash, ['b9a7a6', '93838f', '6e6178', '4f4660', '3a3350'], lambda x, y: 1 + math.hypot((x - 214) / 104, (y - 214) / 17) * 3, 1.1, (15, 2), 5); l.runs(ash, 5)
    bar = box(40, 38, 347, 3); l.ink(bar, IRON[3], LINE); l.put(edge(bar, 0, 1), IRON[1])   # the bar it all hangs from
    for x in (88, 118, 318, 346): hook = stroke([(x, 41), (x, 45), (x + 2, 47), (x + 1, 49)]); l.put(hook, IRON[1])
    # A pan, onions on their string, a bunch of thyme; and the ladle, when nobody has it in hand.
    p = oval(119, 66, 13, 14); l.ink(p, COPPER[3], LINE); l.tone(p, COPPER, lambda x, y: 3.6 - (x - 106) / 26 * 1.4 - (y - 52) / 28 * 1.5, .5, (9, 3), 3); l.put(box(118, 48, 3, 6), IRON[3]); l.put({q for q in edge(p, 1, 0) | edge(p, 0, 1) if q[0] > 119}, COPPER[0])
    l.put({(318 + int(1.4 * math.sin(y / 6)), y) for y in range(48, 104)}, CLAY[2])
    for i, (x, y) in enumerate(((313, 60), (323, 64), (316, 72), (322, 79), (313, 84), (320, 92), (316, 101))):
        o = oval(x, y, 5.6, 5); l.ink(o, 'd79a58', LINE); l.tone(o, 'ffdc98 eeb46a cf8750 9c5844 6a3c44'.split(), lambda a, b: 2.6 + (a - x) / 5 * 1.1 - (b - y) / 5 * 1.4, .3, (3, 2), i); l.put({(x, y - 5), (x, y - 6)}, CLAY[1])
    for i in range(13): a = 346 + (i - 6) * 1.5; k = brush([(346 + (i - 6) * .4, 50), (a, 64), (a + (i - 6) * .5, 78 + rnd(i, 2, 3) * 10)], 1.4, 1.6, 2.6); l.put(k, ('5d7a4c', '7f9a58', '46603f')[i % 3]); l.put({q for q in edge(k, 1, 0) if q[1] > 62 and i % 2}, 'b9b46c')
    l.ink(box(343, 50, 7, 4), 'c8553e', LINE)
    pot = oval(338, 190, 23, 19) & box(300, 178, 80, 40); l.ink(pot | box(317, 176, 43, 4), IRON[4], LINE); l.tone(pot, IRON, lambda a, b: 3.2 + (a - 315) / 46 * 2.2 + (b - 178) / 30 * .7, .7, (9, 4), 2); l.put(box(316, 176, 45, 2), IRON[1]); l.put({q for q in edge(pot, -1, 0)}, 'd08c58')
    jar = poly((74, 176), (98, 176), (102, 186), (100, 206), (72, 206), (70, 186)); l.ink(jar, CLAY[2], LINE); l.tone(jar, CLAY, lambda a, b: 3.8 - (a - 70) / 32 * 2.6 + (b > 200) * .6, .6, (6, 4), 7); l.ink(box(75, 171, 22, 5), CLAY[3], LINE); l.put({q for q in edge(jar, 1, 0)}, CLAY[0])
    return l


def ladle_hung():
    """Tam's: too long for any pot."""
    l = Layer(24, 104, (78, 42))
    b = brush([(89, 48), (88, 96), (89, 127)], 2.6, 2.6, 3); l.ink(b, IRON[3], LINE); l.put(edge(b, 1, 0), IRON[1]); w = {q for q in b if 52 < q[1] < 72}; l.put(w, LINEN[2]); l.put({q for q in w if (q[1] + q[0]) % 4 == 0}, LINEN[4])
    c = oval(90, 134, 9, 8); l.ink(c, IRON[3], LINE); l.put(oval(90, 131, 7, 3), IRON[5]); l.put({q for q in edge(c, 1, 0) if q[1] > 130}, 'c98a5c'); l.put({q for q in edge(c, 0, 1)}, 'e2a468')
    return l.image(), (11, 2)


def ladle():
    """The same, in hand: there is still a foot of it past the glove."""
    l = Layer(190, 104, (-60, -34)); sleeve(l, (74, 18), (98, 38), (118, 62), (136, 104))
    b = oval(0, 3, 20, 14); l.ink(b, IRON[3], LINE); l.tone(b, IRON, lambda x, y: 2.2 + (x + 20) / 40 * 1.6 + (y + 10) / 26 * 1.4, .6, (9, 2), 7); i_ = oval(0, -2, 16.6, 8); l.tone(i_, IRON, lambda x, y: 4.6 - (y + 10) / 16 * 1.2, .5, (9, 2), 1); l.put(edge(i_, 0, 1), IRON[5]); l.put(edge(b, 0, 1), 'e2a468'); l.put({q for q in edge(b, 0, -1)}, IRON[0])
    h = brush([(17, 0), (50, 8), (84, 15), (122, 18)], 4, 4, 4.6); l.ink(h, IRON[3], LINE); l.put(edge(h, 0, -1), IRON[0]); l.put(edge(h, 0, 1), IRON[5])
    w = {q for q in h if 94 < q[0] < 117}; l.put(w, LINEN[2]); l.put({q for q in w if (q[0] + q[1]) % 5 == 0}, LINEN[4]); l.put({q for q in edge(h, 0, -1) if 94 < q[0] < 117}, LINEN[0])
    glove(l, 74, 16, 14); return l.image(), (60, 34)


def camp(night=True):
    """Out of doors: the dark comes as far as the fire lets it; by day the sun lights it all, and the fire only its stones."""
    l = Layer(W, H); m = box(0, 0, W, H)
    if night:
        l.tone(m, NIGHT, lambda x, y: .2 + y / 30 - abs(x - 250) / 420, .8, (46, 3), 7); l.runs(m, 12)
        for i in range(34): x, y = int(rnd(i, 1, 41) * W), int(rnd(i, 2, 41) ** 1.5 * 74); l.put({(x, y)}, ('c9cfe6', '8f9cc4', 'f4eed8')[i % 3])
        moon = oval(338, 33, 10, 10) - oval(333, 30, 9, 9.4); l.put(moon, 'f6ecc8')
    else:
        sky(l, NOON, 166, 7)
        clearing = box(0, 140, W, 40); l.tone(clearing, 'd6e2b0 bdd394 a3c47c 8cb56c'.split(), lambda x, y: (y - 140) / 40 * 3.4, .9, (24, 2.2), 13); l.runs(clearing, 6)
        for k, (x, y, r) in enumerate(((96, 44, 24), (300, 62, 18), (392, 30, 20))): cloud(l, x, y, r, ['fffdf2', 'eef4f0', 'cfe2ea', 'b4d2e4'], 5 + k)
    far = ('a79aa0 6f7592 515c80 3f4a72 323c64 262f54' if night else 'd2ddb4 9cc0a4 7cab9c 639490 527f86 466c7a').split(); mid = ('6f7b86 4c5c76 36486a 2a3a5c 20304e 182440' if night else 'bccf82 85ae74 5f916a 467560 365e5c 2c4a54').split(); nigh = ('d89a5c 6f6a58 3c5054 28404c 1c3042 141f36'.split() if night else FIR)
    for i in range(24): fir(l, i * 19 + rnd(i, 1, 3) * 9 - 6, 138, 56 + rnd(i, 2, 3) * 30, far, 1.6, i)
    for i in range(13): fir(l, i * 36 + rnd(i, 1, 5) * 14 - 10, 156, 84 + rnd(i, 2, 5) * 36, mid, 1.3, 40 + i)
    for x, h, k in ((16, 168, .9), (58, 128, 1.1), (372, 138, 1.5), (412, 176, 1.9)): fir(l, x, 186, h, nigh, k, x)
    g = {(x, y) for x, y in m if y > 166 + 4 * math.sin(x / 47) + 2 * math.sin(x / 13)}; l.tone(g, 'd8a860 a0864e 6e7048 4a5c48 334850 24364a 1a2640'.split() if night else GRASS, lambda x, y: fire_lit(x, y, .58) * 3.1 + .3 if night else 1.1 + (y - 166) / 74 * 1.5, 1.5, (18, 2.2), 11); l.runs(g, 5)
    for i in range(150):
        x = int(rnd(i, 1, 9) * W); y = 172 + int(rnd(i, 2, 9) * 66); k = fire_lit(x, y, .58) * 3.1
        if abs(x - 214) > 76: l.put(stroke([(x, y), (x + (rnd(i, 3, 9) - .5) * 4, y - 3 - rnd(i, 4, 9) * 4)]), ('f0cc78', 'b8a458', '7e8450', '567052', '3c5854', '2c4450')[min(5, int(k + rnd(i, 5, 9)))] if night else GRASS[int(rnd(i, 5, 9) * 4)])
    earth = oval(214, 212, 92, 20); l.tone(earth, 'e0a468 b47a52 825848 5c4448 403448'.split(), lambda x, y: math.hypot((x - 214) / 92, (y - 212) / 20) * 4, 1, (13, 2), 3); l.runs(earth, 4)
    for i in range(15):                                                     # the ring of stones
        a = math.pi * (1.02 + i / 14 * .96 * 1.0) if i < 15 else 0; x, y = 214 + math.cos(a) * 84, 212 + math.sin(a) * 17; r = 7 + rnd(i, 1, 6) * 4; s = oval(x, y, r * 1.2, r * .8); l.ink(s, WALL[3], LINE)
        l.tone(s, 'f0b878 c48a68 8c6670 62506a 463c5a 322c48'.split(), lambda p, q: 2.5 + (p - x) / r * (1.1 if x > 214 else -1.1) * 1 - (q - y) / r * .9, .5, (4, 2), i)
    log = brush([(20, 205), (62, 199), (104, 202)], 20, 21, 19); l.ink(log, OAK[3], LINE); l.tone(log, OAK, lambda x, y: 4.6 - (x - 20) / 84 * 1.9 + (y - 192) / 20 * 1.1, 1, (15, 2.4), 8); l.runs(log, 4)
    end = oval(105, 202, 7, 9.6); l.ink(end, 'e8b878', LINE); [l.put(near(oval(105, 202, r, r * 1.37)) & end, 'b07a50') for r in (1.6, 4.0)]
    bag = poly((34, 192), (38, 170), (52, 164), (66, 170), (70, 192), (52, 196)); l.ink(bag, 'a0623e', LINE); l.tone(bag, 'e8a868 c07c4c 94583e 683e3a 44293a'.split(), lambda x, y: 2.7 - (x - 34) / 36 * 1.7 + (y - 164) / 32 * .7, .6, (7, 3), 5); flap = poly((37, 172), (52, 164), (67, 172), (62, 183), (42, 183)); l.ink(flap, 'b87048', LINE); l.put(edge(flap, 0, -1) | edge(flap, 1, 0), 'e8a868'); l.put(box(50, 180, 5, 6), 'ffe6a0')
    return l


def flames():
    """Under the pan, well fed: its tongues lick round the iron."""
    out = []
    for f in range(8):
        l = Layer(190, 74, (0, 0)); t = f / 8 * math.tau
        for k, c in ((1.0, 'c24a2a'), (.82, 'ee7a2c'), (.6, 'ffa93c'), (.38, 'ffd868'), (.18, 'fff6c8')):
            for i in range(13):
                x = 15 + i * 13.3 + math.sin(i * 2.3) * 3.4; big = 30 + 34 * rnd(i, 1, 9) - abs(x - 95) / 4.4; h = big * (.74 + .26 * math.sin(t * (1 + i % 2) + i * 1.9)) * k; lean = (math.sin(t + i * 1.3) * 4 + (95 - x) / 15) * k; w = (6 + 3.4 * rnd(i, 2, 9))
                l.put(fill([(x - w, 74, 1), (x - w * 1.05, 74 - h * .22), (x - w * .42 + lean * .2, 74 - h * .58), (x + lean, 74 - h, 1), (x + w * .36 + lean * .7, 74 - h * .62), (x + w * 1.08, 74 - h * .26), (x + w, 74, 1)]), c)
        out.append(l.image())
    return out


def bed():
    """What burns: three split logs on their coals."""
    out = []
    for f in range(4):
        l = Layer(176, 34, (126, 196)); m = oval(214, 218, 82, 10); coals(l, m, f, 7)
        for a, b, w in (((140, 219), (204, 207), 11), ((286, 220), (222, 207), 11), ((176, 222), (252, 218), 12)):
            g = brush([a, b], w, w * .9); l.ink(g, '5a3438', LINE); l.tone(g, 'ffb050 c4603a 8a4038 5a3040 3c2038 2a1830'.split(), lambda x, y: 2.3 + (y - min(a[1], b[1])) / 14 * 2 + math.sin((x + f * 3) / 7) * .7, 1.3, (7, 2), 3); l.put({q for q in g if noise(q[0] / 3.4, q[1] / 2.2, 11 + f) > .71}, 'ffb050')
        out.append(l.image())
    return out


# ---- the pan ---------------------------------------------------------------------

RIM = (72, 15)                                                            # half its mouth's width and height


def pan_back():
    """The inside of it, its handle, and the hand that has hold of it."""
    l = Layer(290, 130, (-90, -24)); o = oval(0, 0, *RIM); l.ink(o, IRON[3], LINE); l.tone(o, IRON, lambda x, y: 3.7 + (y + 15) / 30 * .9 - (x + 72) / 144 * 1.2 + (abs(x) / 72) ** 3, .9, (17, 2), 3); l.runs(o, 6)
    i_ = oval(0, 1.5, RIM[0] - 7, RIM[1] - 4); l.tone(i_, IRON, lambda x, y: 4.3 - (x + 65) / 130 * 1.3 - (y + 10) / 20 * .5, 1.1, (19, 1.6), 5); l.runs(i_, 7)
    l.put({q for q in o if (q[0], q[1] - 1) not in o}, IRON[1]); l.put({q for q in near(i_) if q[1] > 2}, IRON[2])
    h = brush([(66, 6), (96, 15), (132, 31)], 9, 7.4, 10); l.ink(h, IRON[3], LINE); l.tone(h, IRON, lambda x, y: 2.2 + (y - 6 - (x - 66) * .36) / 8 * 2, .5, (14, 2), 2); l.put({q for q in h if (q[0], q[1] - 1) not in h}, IRON[0])
    sleeve(l, (136, 30), (158, 50), (182, 84), (202, 130)); glove(l, 128, 29, 20); return l.image(), (90, 24)


def pan_front():
    """Its near side, over what lies in it; the fire is on its belly."""
    l = Layer(160, 52, (-80, -4)); o = oval(0, 0, *RIM); body = {(x, y) for x in range(-72, 72) for y in range(0, 40) if y < 30 * (1 - (abs(x + .5) / 72) ** 2.6) ** .6 + 4 and (x, y) not in o and y > 0}
    lip = {(x, y) for x, y in shift(o, 0, 3) | o if y >= 0} - oval(0, 0, RIM[0] - 2, RIM[1] - 2)
    l.ink(body | {q for q in lip if q[1] > 0}, IRON[4], LINE); l.tone(body, IRON, lambda x, y: 2.9 + (y / 34) * 2.4 + abs(x - 14) / 72 * 1.3, .8, (15, 2.4), 9); l.runs(body, 6)
    l.put({q for q in body if (q[0], q[1] + 1) not in body}, 'ee8a3c'); l.put({q for q in body if (q[0], q[1] + 1) in body and (q[0], q[1] + 2) not in body}, 'a04e3a')
    l.put({q for q in lip if q[1] > 0 and (q[0], q[1] - 1) not in lip}, IRON[0]); l.put({q for q in lip if q[1] > 0 and (q[0], q[1] - 1) in lip}, IRON[2]); return l.image(), (80, 4)


# ---- what goes in it ---------------------------------------------------------------

# Each: its outline round the middle, its colours from the light, what is on it. Colouring turns them to gold, then to brown, then to coal.
CUTS = {
    'fish': ([(-9, -2), (-4, -5), (4, -5), (9, -1), (7, 4), (-2, 5), (-8, 3)], 'fff4e4 f4d4c0 dfa99c b07a80'.split(), 'skin'),
    'meat': ([(-8, -4), (-1, -6), (7, -4), (8, 2), (3, 6), (-5, 5), (-9, 1)], 'f0a088 c8645a 98444e 66303f'.split(), 'fat'),
    'cheese': ([(-7, -5), (6, -6), (8, 3), (-2, 6), (-8, 3)], 'fff2b0 fbd468 dfa244 a8703c'.split(), 'holes'),
    'bread': ([(-7, -6), (5, -7), (8, -1), (6, 6), (-5, 6), (-8, 1)], 'fff0cc f2d49a d4a468 9a6c48'.split(), 'crust'),
    'apple': ([(-8, -3), (0, -6), (8, -3), (5, 3), (0, 5), (-5, 3)], 'fffbe0 f4e8a8 d8c478 9a8a58'.split(), 'peel'),
    'leaf': ([(-9, 0), (-3, -4), (4, -4), (10, 0), (4, 3), (-3, 3)], 'c8dc7c 86ae54 568448 36583e'.split(), 'vein'),
    'lemon': ([(-7, -4), (0, -7), (7, -4), (7, 3), (0, 6), (-7, 3)], 'fffbc4 fbe468 e0b83c a08438'.split(), 'wheel'),
    'honey': ([(-6, -4), (1, -6), (7, -2), (5, 4), (-2, 6), (-7, 2)], 'fff0a8 fcc24c e08c2c a05a30'.split(), 'comb'),
}
DONE = ((None, 0), ('e49a3c', .42), ('a4602e', .66), ('3a2228', .82))


def cut(kind, turned, done):
    pts, cols, on = CUTS[kind]; l = Layer(26, 22, (-13, -11)); a = turned * 45
    def T(x, y): c, s = math.cos(math.radians(a)), math.sin(math.radians(a)); return x * c - y * s, (x * s + y * c) * .82
    m = poly(*[T(*q) for q in pts]); to, k = DONE[done]; cols = [mix(c, to, k * (1 if i else .86)) if to else c for i, c in enumerate(cols)]; line = mix(cols[3], LINE, .62)
    l.put(shift(m, 0, 2) | near(shift(m, 0, 2)), line); l.put(shift(m, 0, 2), cols[3]); l.put(near(m), line); l.tone(m, cols[:3], lambda x, y: 1.25 + (y + x * .4) / 9, .6, (4, 2), turned + 3)
    def inv(x, y): c, s = math.cos(math.radians(a)), math.sin(math.radians(a)); y /= .82; return x * c + y * s, -x * s + y * c
    at = {q: inv(q[0] + .5, q[1] + .5) for q in m}
    if on == 'skin': l.put({q for q, (u, v) in at.items() if v > 2.6}, mix('7a8ca8', to or cols[2], k)); l.put({q for q, (u, v) in at.items() if v < 2 and abs((u + 20) % 4.4 - 1) < .6}, cols[2])
    elif on == 'fat': l.put({q for q, (u, v) in at.items() if v < -2.8 or abs(v - 1 - u * .2) < .7}, mix('fbe4d4', to or cols[0], k))
    elif on == 'holes': l.put({q for q, (u, v) in at.items() if math.hypot(u - 2, v + 1) < 2 or math.hypot(u + 4, v - 2) < 1.5}, cols[2])
    elif on == 'crust': l.put({q for q, (u, v) in at.items() if v < -3.6 or u > 5.4}, mix('b0743e', to or cols[2], k)); l.put({q for q, (u, v) in at.items() if math.hypot(u + 2, v - 2) < 1.2}, cols[2])
    elif on == 'peel': l.put({q for q, (u, v) in at.items() if v < -2.9}, mix('c8443c', to or cols[2], k)); l.put({q for q, (u, v) in at.items() if abs(u) < 1.2 and 1 < v < 3.4}, mix('6a4038', to or cols[2], k))
    elif on == 'vein': l.put({q for q, (u, v) in at.items() if abs(v) < .7}, cols[0])
    elif on == 'wheel': l.put({q for q, (u, v) in at.items() if math.hypot(u, v) > 5.2}, cols[2]); l.put({q for q, (u, v) in at.items() if math.hypot(u, v) < 4.6 and (abs(u) < .7 or abs(v) < .7 or abs(abs(u) - abs(v)) < .6)}, cols[0])
    elif on == 'comb': l.put({q for q, (u, v) in at.items() if (int((u + 20) / 3.2) + int((v + 20) / 3)) % 2 and math.hypot(u, v) < 5}, cols[2])
    l.put({q for q in m if (q[0], q[1] - 1) not in m}, cols[0]); return l.image()


# ---- the board, the pots, the spoon, the plate ---------------------------------------

def board(places=8):
    """What one has, laid out: eight places; or none, to stand things on."""
    l = Layer(272, 38, (0, 0)); m = box(3, 3, 266, 32) - {(3, 3), (268, 3), (3, 34), (268, 34)}; l.put(shift(m, 0, 2), LINE); l.ink(m, OAK[1], LINE); l.tone(m, 'e8b074 c98e58 a87048 84563e 5e3e38'.split(), lambda x, y: 1.2 + (x - 3) / 400 + (y > 30) * 1.2, 1.5, (40, 2), 6); l.runs(m, 9); l.put(edge(m, 0, -1), 'fbd498')
    for i in range(places): p = box(7 + i * 33, 7, 29, 24) - {(7 + i * 33, 7), (35 + i * 33, 7), (7 + i * 33, 30), (35 + i * 33, 30)}; l.tint(p, '5a3434', .3); l.tint(edge(p, 0, -1), LINE, .35)
    return l.image(), (136, 19)


def pot(what):
    """Sela's four, and the lid for whoever leaves it as it is."""
    l = Layer(34, 36, (-17, -32)); C = {'salt': 'f4efe8 d8d2d8 aaa4b8 7a7590 524e6c'.split(), 'pepper': COPPER, 'honey': 'fff0a8 fcc24c e08c2c a05a30 643a34'.split(), 'lemon': 'f2f0b0 c8cc6c 90a050 607444 40503e'.split(), 'none': IRON}[what]
    if what == 'none':
        d = oval(0, -6, 14, 7); l.put(shift(d, 0, 2), LINE); l.ink(d, IRON[2], LINE); l.tone(d, IRON, lambda x, y: 1.4 + (x + y + 6) / 14, .5, (7, 2), 2); k = oval(0, -11, 3.4, 2.6); l.ink(k, OAK[1], LINE); l.put(edge(k, 0, -1), OAK[0]); return l.image(), (17, 32)
    b = poly((-11, -19), (11, -19), (13, -10), (10, 0), (-10, 0), (-13, -10)); l.ink(b, C[2], LINE); l.tone(b, C, lambda x, y: 1.3 + (x + 12) / 24 * 2 + (y > -4) * .6, .5, (5, 4), 4); l.put({q for q in edge(b, -1, 0)}, C[0])
    o = oval(0, -20, 11, 4); l.ink(o, LINE, LINE)
    if what == 'salt': s = fill([(-9, -20), (-5, -25), (1, -28), (6, -24), (9, -20), (0, -17)]); l.ink(s, 'fffdf4', LINE); l.put({q for q in s if q[0] + q[1] * .4 > -6}, 'd4d6ea'); l.put({(-2, -25), (-4, -22), (1, -26)}, 'ffffff')
    elif what == 'pepper': s = fill([(-9, -20), (-4, -24), (3, -25), (9, -20), (0, -17)]); l.ink(s, '5a4048', LINE); l.put({q for q in s if rnd(*q, 3) > .6}, '8e6a60'); l.put({q for q in s if rnd(*q, 5) > .84}, '2c1c2a')
    elif what == 'honey': s = oval(0, -20, 8.6, 2.6); l.put(s, 'ffc85a'); k = brush([(2, -20), (7, -31)], 2.4); l.ink(k, OAK[1], LINE); l.put({(x, y) for x in range(-11, -7) for y in range(-18, -8 + (x % 2) * 3)}, 'ffc85a'); l.put({(-3, -20), (-2, -20)}, 'fff6c8')
    else: s = oval(-2, -23, 7.4, 6); l.ink(s, 'fbe468', LINE); l.put({q for q in s if q[0] - q[1] * .5 > 13}, 'd8a83a'); l.put(oval(-4, -25, 2, 1.4), 'fffbd0'); k = oval(5, -21, 4, 4); l.ink(k, 'fffbd8', LINE); l.put({q for q in k if q[0] == 5 or q[1] == -21}, 'f0d860')
    return l.image(), (17, 32)


def spoon():
    """Held up to taste: what's in it is drawn by the screen."""
    l = Layer(180, 92, (-60, -30)); sleeve(l, (74, 18), (100, 34), (124, 54), (150, 92)); h = brush([(18, 2), (50, 9), (80, 20)], 5, 5, 6); l.ink(h, OAK[1], LINE); l.tone(h, OAK, lambda x, y: .7 + (y - 2 - (x - 18) * .26) / 5 * 2, .6, (17, 2), 3); glove(l, 74, 18, 14)
    b = oval(0, 0, 21, 12); l.ink(b, OAK[1], LINE); l.tone(b, OAK, lambda x, y: .6 + (y + 12) / 24 * 1.6 + (x + 21) / 42 * .6, .6, (9, 2), 7); i_ = oval(0, -1.5, 17.4, 8.6); l.tone(i_, OAK, lambda x, y: 2.8 - (y + 10) / 17 * 1.2, .5, (9, 2), 1); l.put(edge(b, 0, 1), OAK[3]); return l.image(), (60, 30)


def plate(wide=46):
    """Sela's good ones have a blue line, and each a chip."""
    k = wide / 46; l = Layer(int(104 * k), int(44 * k), (-int(52 * k), -int(20 * k))); o = oval(0, 0, 46 * k, 15 * k); l.put(shift(o, 0, 3), LINE); l.ink(shift(o, 0, 2), 'a89cae', LINE); l.ink(o, 'f4ecdc', LINE); l.tone(o, ['fffaf0', 'f2e8da', 'd8ccd0', 'b2a8bc'], lambda x, y: .8 + (x + y * 2) / (60 * k), .4, (16, 2), 2); l.runs(o, 5)
    for r, c in ((.86, '6f8fc0'), (.64, 'cfc4ca')): l.put(near(oval(0, .4, 46 * k * r, 15 * k * r)) & o, c)
    l.put(oval(0, .6, 46 * k * .62, 15 * k * .6), 'e8dcd4'); chip = oval(-44 * k, -3 * k, 2.4, 1.8); l.put(chip & o, 'b0764e'); return l.image(), (int(52 * k), int(20 * k))


HELD = '''
....bb.c....
...aabbcd...
.wwaabccdww.
WWwwwwwwwwWW
.sWWWWWWWWs.
...ssssss...'''
EATEN = '''
.............
...wwwwwww...
.wwbWWWWdwww.
WWWWWcWWWWWWW
.sWWWWWWWWWs.
...sssssss...'''
BOWL = '''
.........h...
........h....
..oooooohoo..
.oddddddddoo.
.oOOOOOOOOOo.
..OOOOOOOOO..
...sOOOOOs...
....sssss....'''


PAN_HELD = '''
.....bd.a......
..iaabccddai...
.iIbbaccdabIi..
.IIIIIIIIIIIiii
..JIIIIIIIJ..jj
...JJJJJJJ.....'''


def tiny(rows, foot):
    """As one sees it from across the street."""
    l = Layer(18, 11, (-1, -1)); l.stamp(0, 0, rows, {'a': '86ae54', 'b': 'e0a24a', 'c': 'c8644a', 'd': '9a5c40', 'w': 'f4ecdc', 'W': 'dcd2d4', 's': '8f86a0', 'o': 'd8a670', 'O': '9c6c46', 'h': 'b4783f', 'i': '8a84a8', 'I': '5a5578', 'J': '3c3656', 'j': '4a4468'}); m = set(l.px); l.put(near(m), '2a1a2c'); return l.image(), foot


def table():
    """Where somebody eats it, seen from across the plate, twice as near as the pan: a wall, the evening on its left, and the table."""
    w, h = 214, 120; l = Layer(w, h); m = box(0, 0, w, h)
    P = 'e2a070 c07c58 985c50 744650 563848 402c42 30223a'.split()
    l.tone(m, P, lambda x, y: 1.1 + math.hypot((x - 30) / 120, (y - 26) / 84) * 2.3, .7, (34, 5), 3); l.runs(m, 9)
    for x in range(-8, w, 27): l.tint(box(x, 0, 1, 92), P[6], .35); l.tint(box(x + 1, 0, 1, 92), P[0], .2)
    l.ink(box(0, 0, w, 7), P[4], P[6]); l.put(box(0, 6, w, 1), P[6]); l.put(box(0, 1, 120, 1), P[2])
    f = box(12, 14, 38, 46); l.ink(f, OAK[2], LINE); p = box(15, 17, 32, 40); l.tone(p, 'fff2c0 ffdc90 f8b868 d88a60 9a6874'.split(), lambda x, y: .2 + (y - 17) / 13 + (x - 15) / 60, .6, (14, 2), 6); l.runs(p, 5)
    hill = {(x, y) for x, y in p if y > 46 - 4 * math.sin(x / 7)}; l.put(hill, '8a5c6c'); l.put(edge(hill, 0, -1), 'c88468'); l.put(box(30, 17, 2, 40) | box(15, 35, 32, 2), OAK[3]); l.put(box(30, 17, 1, 40), OAK[1]); l.put(edge(f, -1, 0) | edge(f, 0, -1), OAK[0]); l.ink(box(9, 60, 44, 4), OAK[1], LINE); l.put(box(9, 60, 44, 1), 'fbd498')
    for x0, k in ((60, .24), (84, .16)): l.tint({(x, y) for x in range(x0, x0 + 20) for y in range(16, 90) if (x - x0) + (y - 16) * .5 < 50 and (x - x0) > (y - 50) * .2}, 'ffd890', k)
    s = box(160, 34, 54, 4); l.ink(s, OAK[2], LINE); l.put(edge(s, 0, -1), OAK[0])
    for x, c, tall in ((166, CLAY, 13), (181, 'dfe8d0 a8bc98 6e8a78 48606a 344458'.split(), 17), (197, COPPER, 11)):
        b = box(x, 34 - tall, 11, tall) - {(x, 34 - tall), (x + 10, 34 - tall)}; l.ink(b, c[2], LINE); l.tone(b, c, lambda p_, q: 1 + (p_ - x) / 11 * 2.6, .4, (3, 5), x); l.ink(box(x + 2, 32 - tall, 7, 2), c[3], LINE)
    for i, x in enumerate((172, 180, 188)): l.put(stroke([(x, 38), (x, 43)]), P[6]); k = oval(x, 47 + i % 2, 3.4, 3); l.ink(k, 'd79a58', LINE); l.put({(x - 1, 45), (x - 2, 46)}, 'ffdc98')
    t = {(x, y) for x, y in m if y >= 90}; l.put(t, LINE); t = {q for q in t if q[1] > 90}; l.tone(t, 'f0bc80 d09862 ac744c 8a5844 64403e'.split(), lambda x, y: .6 + (y - 91) / 17 + abs(x - 70) / 150, 1.0, (40, 1.8), 12); l.runs(t, 9); l.put(box(0, 91, w, 1), 'ffdca0')
    for y in (101, 113): l.tint(box(0, y, w, 1), LINE, .3)
    return l


def flare():
    """Something has fallen in the fire, and the fire is pleased."""
    out = []
    for f in range(5):
        l = Layer(40, 52, (-20, -50)); u = f / 4; h = 46 * math.sin(math.pi * (.25 + u * .7))
        for k, c in ((1, 'ee7a2c'), (.72, 'ffa93c'), (.42, 'fff0a8')):
            if u < .9 or k == 1: l.put(fill([(-9 * k * (1 - u * .6), 0, 1), (-8 * k, -h * .4 * k), (-1 + 4 * math.sin(f), -h * k, 1), (7 * k, -h * .45 * k), (9 * k * (1 - u * .6), 0, 1)]), c)
        out.append(l.image())
    return out


def pieces():
    out = {'flames': (flames(), (95, 74)), 'bed': (bed(), (88, 22)), 'pan_back': ([pan_back()[0]], pan_back()[1]), 'pan_front': ([pan_front()[0]], pan_front()[1]), 'board': ([board()[0]], board()[1]), 'board_plain': ([board(0)[0]], board(0)[1]), 'spoon': ([spoon()[0]], spoon()[1]), 'plate': ([plate()[0]], plate()[1]), 'flare': (flare(), (20, 50))}
    for name, rows, foot in (('plate_held', HELD, (7, 7)), ('plate_done', EATEN, (7, 7)), ('bowl_done', BOWL, (7, 9)), ('pan_held', PAN_HELD, (7, 6))): im, foot = tiny(rows, foot); out[name] = ([im], foot)
    out['ladle_hung'] = ([ladle_hung()[0]], ladle_hung()[1]); out['ladle'] = ([ladle()[0]], ladle()[1])
    im, foot = plate(13); out['plate_small'] = ([im], foot); im, foot = plate(27); out['plate_near'] = ([im], foot)
    for what in ('salt', 'pepper', 'honey', 'lemon', 'none'): im, foot = pot(what); out['pot_' + what] = ([im], foot)
    for kind in CUTS:
        for done in range(4): out['cut_%s_%d' % (kind, done)] = ([cut(kind, t, done) for t in range(8)], (13, 11))
    for i, r in enumerate((6, 9, 13)): im = puff(r, i + 2); out['puff_%d' % i] = ([im], (im.width // 2, im.height // 2))
    return out


def look(out):
    a, b = hearth().image(), camp().image(); P = pieces(); s = Image.new('RGB', (W * 2 + 4, H * 2 + 4), (20, 16, 30)); s.paste(a, (0, 0)); s.paste(b, (W + 4, 0))
    for ox in (0, W + 4):
        def on(name, x, y, f=0): im, foot = P[name]; s.paste(im[f], (ox + int(x - foot[0]), int(y - foot[1])), im[f])
        on('bed', 214, 218); on('flames', 214, 216); on('pan_back', 214, 158)
        for i, (k, d, t) in enumerate((('fish', 0, 0), ('fish', 1, 2), ('leaf', 1, 1), ('bread', 2, 0), ('lemon', 0, 3), ('cheese', 1, 1), ('meat', 1, 5), ('apple', 0, 0))): on('cut_%s_%d' % (k, d), 164 + i * 14, 156 + (i % 3 - 1) * 5, t)
        on('pan_front', 214, 158); on('cut_fish_1', 190, 90, 3); on('cut_leaf_0', 226, 70, 2)
    x = y = 0
    for k, (ims, foot) in sorted(P.items()):
        if k in ('flames', 'bed', 'pan_back', 'pan_front'): continue
        for im in ims[:8]:
            if x + im.width > W * 2: x, y = 0, y + 40
            if y < 200: s.paste(im, (x, H + 4 + y), im)
            x += im.width + 1
    s.resize((s.width * 2, s.height * 2), 0).save(out)


if __name__ == '__main__':
    if sys.argv[1:2] == ['look']: look(sys.argv[2]); sys.exit()
    folder = sys.argv[1] if len(sys.argv) > 1 else WORLD
    hearth().image().convert('RGB').save(os.path.join(folder, 'pan_hearth.png')); table().image().convert('RGB').save(os.path.join(folder, 'pan_table.png')); camp().image().convert('RGB').save(os.path.join(folder, 'pan_camp.png')); camp(False).image().convert('RGB').save(os.path.join(folder, 'pan_camp_day.png')); pack('pan', pieces(), folder, 1540)
