"""A hand lent on Saltmere's quay (features/hands/quay_screen.gd): a boat to unload with a crane, a rope and a swinging crate.

python -B hands_quay.py [folder]: draws it all again from nothing, in assets/world/: hands_quay_room.png (the morning sea, the far
shore, the quay and the crane), hands_quay.png and .json (the boat, the cart, a crate at every five degrees, what was in them, the
gulls, Brin; the crane and the cart small, as they stand in Saltmere)."""
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[0:0] = [HERE + '/../portraits', HERE + '/../opening', HERE]
import harbour
from brushes import *
from hands_forge import pack
from PIL import Image

W, H = 427, 240
WORLD = os.path.normpath(HERE + '/../../assets/world')
LINE = '241a34'
SKY = '8fc4dc a3d0dd b9dbdb cfe3d6 e6e6cc f6e3bc fbd9ac'.split()
CLOUD = 'fffbec f8ecd0 ecd9c4 d8c4c0'.split()
SEA = '9fdccb 62b6ae 3f94a0 2c7691 215c80 1b456b 182f54'.split()
FAR = 'a9c2c4 8fb0b4 7a9ea8 668b9a'.split()
OAK = 'f0c88c d3a069 ae7c50 86573f 623f38 45293a 2e1f35'.split()
PINE = 'fbdfa6 e6bd7e c99760 a3734c 7b513f 573640 3b2538'.split()
TEAK = 'e0a079 bf7a58 995845 73403f 532d3c 3a2036'.split()
STONE = 'ebe6d8 cfcbc2 b0abb0 8f8a9a 6e6a84 524e6c 3b3656'.split()
STEEL = 'd8d8e4 a6a6bc 76768f 52506c 383650'.split()
GOLD = 'fff0a6 f0c655 cf963c 95603a 5c3440'.split()
SAIL = 'fffbec f4e4c8 ddc8b4 bba6a6 8f7f92'.split()
RED = 'f08a6a d6503f a8313f 742743'.split()
BLUE = '8fc6e6 4f8fc4 35639c 27406f'.split()

QUAY, FLOOR, DECK, BED = 182, 200, 176, 176                                # where the quay begins, the height of it, of the boat's deck, of the cart's bed
CRATE = (28, 24)


# ---- what does not move ------------------------------------------------------------

def room():
    l = Layer(W, H)
    l.tone(box(0, 0, W, 112), SKY, lambda x, y: y / 17.5 + (x - 200) / 400, 1.1, (34, 3), 2); l.runs(box(0, 0, W, 112), 9)
    for cx, cy, r, s in ((60, 48, 15, 1), (96, 40, 11, 2), (34, 54, 10, 3), (318, 34, 14, 4), (350, 28, 10, 5), (290, 41, 9, 6), (190, 66, 7, 7), (210, 63, 9, 8)):
        m = {q for q in oval(cx, cy, r * 2.1, r * .7) | oval(cx - r * .5, cy - r * .35, r * .9, r * .7) | oval(cx + r * .8, cy - r * .1, r * .8, r * .55) if q[1] < cy + r * .42}
        l.tone(m, CLOUD, lambda x, y: .2 + (y - cy + r * .8) / (r * .55), .5, (9, 2), s); l.runs(m, 3)
    # the far shore: the point, with its lighthouse, and the town behind the quay
    point = under([(0, 104), (40, 99), (76, 103), (110, 112)], 0, 112, 113); l.tone(point, FAR, lambda x, y: .6 + (y - 98) / 7, .8, (11, 2), 3)
    tower = poly((36, 99), (45, 99), (43.4, 70), (37.6, 70)); l.put(tower, 'd5dcd6'); l.put({q for q in tower if q[0] > 41}, 'a9c2c4'); l.put(box(37, 79, 7, 5) | box(36, 90, 9, 4), 'c98f86'); l.put(box(37, 64, 7, 5), '8fb0b4'); l.put(box(38, 65, 3, 3), 'e6e6cc'); l.put(box(36, 69, 9, 1) | box(37, 62, 7, 2), '668b9a')
    hill = under([(252, 112), (290, 98), (330, 90), (378, 86), (427, 80)], 252, W, 120); l.tone(hill, 'b7c9a2 9cb893 82a387 6b8d80'.split(), lambda x, y: .3 + (y - 84) / 12 + (400 - x) / 160, .9, (13, 2), 5); l.runs(hill, 3)
    for x, y, w, h, roof in ((300, 94, 16, 13, 'b97a6c'), (322, 88, 14, 17, '7f93a8'), (342, 92, 20, 14, 'c48a70'), (368, 82, 15, 20, 'a86c68'), (388, 88, 22, 16, '7f93a8'), (414, 80, 18, 20, 'c48a70')):
        l.put(box(x, y, w, h), 'e9dcc6'); l.put(box(x + w - 4, y, 4, h), 'cbbcb4'); r = poly((x - 2, y + 1), (x + 3, y - 6), (x + w - 3, y - 6), (x + w + 2, y + 1)); l.put(r, roof); l.put(edge(r, 0, -1), mix(roof, 'fff0d0', .45)); l.put(box(x + 3, y + 5, 2, 3) | box(x + w - 8, y + 5, 2, 3), '8b93a6')
    # the sea, and what the light does on it
    sea = box(0, 112, W, 128); l.tone(sea, SEA, lambda x, y: .5 + ((y - 112) / 22) ** .85 - .25 * (x > 250), 1.5, (26, 1.7), 11); l.runs(sea, 6); l.put(box(0, 112, W, 1), 'd6efe0')
    for i in range(54):
        x, y = int(rnd(i, 1, 4) * 250), 116 + int(rnd(i, 2, 4) ** 1.6 * 96); k = 3 + int((y - 112) / 9 * (.5 + rnd(i, 3, 4))); l.put(box(x, y, k, 1), SEA[max(0, int((y - 112) / 26))]); l.put(box(x + k // 2, y + 1, k, 1), SEA[min(6, 2 + int((y - 112) / 24))])
    for x, y, k in ((140, 108, 1), (206, 110, .7)):                          # two sails a long way off
        s = poly((x, y + 3), (x, y - 10 * k), (x + 8 * k, y + 3)); l.put(s, 'f8ecd0'); l.put(edge(s, 1, 0), 'd8c4c0'); l.put(box(x - 3, y + 3, int(13 * k), 2), '5f7f92')
    quay(l); crane(l); return l


def quay(l):
    top = poly((QUAY, FLOOR - 4), (W, FLOOR - 4), (W, FLOOR + 10), (QUAY - 3, FLOOR + 10)); l.put(near(top), LINE)
    for i in range(12):                                                      # its flags
        x = QUAY - 4 + i * 23; s = {q for q in top if x + (q[1] - FLOOR) * -.3 <= q[0] < x + 23 + (q[1] - FLOOR) * -.3}; own = (rnd(i, 2, 7) - .5) * .9
        l.tone(s, STONE, lambda a, b: .9 + own + (b - FLOOR + 4) / 11, .7, (9, 2), 20 + i); l.put(edge(s, 1, 0), STONE[3]); l.put(edge(s, 0, -1), STONE[0])
    face = box(QUAY - 3, FLOOR + 11, W, 40); l.put(face, STONE[6])
    for j, y in enumerate((FLOOR + 11, FLOOR + 22, FLOOR + 33)):
        for i in range(-1, 12):
            x = QUAY - 3 + i * 27 + j % 2 * 13; s = box(max(x, QUAY - 3) + (1 if x > QUAY - 3 else 0), y + 1, 26 if x >= QUAY - 3 else 26 - (QUAY - 3 - x), 10) & face; own = (rnd(i, j, 9) - .5) * 1.1
            if s: l.tone(s, STONE, lambda a, b: 2.9 + own + (b - FLOOR - 11) / 22, .8, (9, 2), 40 + i + j * 13); l.put(edge(s, 0, -1), STONE[3]); l.put(edge(s, 1, 0), STONE[5])
    for x in range(QUAY - 3, W):                                              # weed where the tide stands
        k = int(noise(x / 6, 1, 5) * 7); l.put(box(x, FLOOR + 29 + 4 - k // 2, 1, 12), '3c7f5e' if noise(x / 3, 2, 6) > .5 else '2a6358')
    post = fill([(QUAY + 3, FLOOR + 6, 1), (QUAY + 4, FLOOR - 10), (QUAY + 2, FLOOR - 15), (QUAY + 7, FLOOR - 18), (QUAY + 13, FLOOR - 15), (QUAY + 11, FLOOR - 10), (QUAY + 12, FLOOR + 6, 1)]); l.ink(post, STEEL[3], LINE); l.tone(post, STEEL, lambda x, y: 1.4 + (x - QUAY - 3) / 4.2, .4, (3, 5), 3)
    for y in (FLOOR - 6, FLOOR - 3, FLOOR): l.put(box(QUAY + 2, y, 12, 2), PINE[2]); l.put(box(QUAY + 2, y + 1, 12, 1), PINE[4]); l.put(box(QUAY + 4, y, 3, 1), PINE[0])


def timber(l, pts, cols, seed, k=1.2):
    """A beam: its light along its upper left, its grain along it."""
    m = poly(*pts); (ax, ay), (bx, by) = pts[0], pts[1]; d = math.hypot(bx - ax, by - ay); ux, uy = (bx - ax) / d, (by - ay) / d
    l.ink(m, cols[2], LINE); l.tone(m, cols, lambda x, y: 1.2 + abs((x - ax) * uy - (y - ay) * ux) / 3.4 + (jag(((x - ax) * ux + (y - ay) * uy) / 9, seed) - .5) * k, .5, (5, 3), seed)
    l.put({q for q in m if (q[0] - 1, q[1]) not in m or (q[0], q[1] - 1) not in m}, cols[0]); return m


def crane(l):
    """Two legs, a post and an arm that were a ship's: everything in Saltmere was a ship's."""
    timber(l, [(214, 26), (252, FLOOR + 3), (259, FLOOR + 3), (221, 26)], OAK, 3); timber(l, [(209, 26), (196, FLOOR + 3), (203, FLOOR + 3), (216, 26)], OAK, 4)
    timber(l, [(199, 120), (238, 120), (238, 126), (199, 126)], OAK, 5)
    timber(l, [(160, 30), (292, 8), (293, 15), (161, 37)], OAK, 6)
    for x, y in ((210, 22), (217, 21), (163, 30), (288, 9)): l.ink(box(x, y, 4, 9), STEEL[2], LINE); l.put(box(x, y, 1, 9), STEEL[0])
    # its weight, in a net: whatever was lying about
    sack = oval(166, 50, 11, 12); l.put(box(165, 36, 2, 5), PINE[3]); l.ink(sack, STONE[3], LINE); l.tone(sack, STONE, lambda x, y: 1.5 + math.hypot(x - 162, y - 45) / 5.5, .8, (4, 3), 7)
    for q in sack:
        if (q[0] + q[1]) % 7 == 0 or (q[0] - q[1]) % 7 == 0: l.px[q] = PINE[1] if q[0] + q[1] < 212 else PINE[3]


def pulley():
    """It runs along the arm as the pile goes up."""
    def work(l): m = oval(9, 9, 7, 7); l.ink(m, GOLD[2], LINE); l.tone(m, GOLD, lambda x, y: .6 + math.hypot(x - 6, y - 5) / 4); l.put(oval(9, 9, 3, 3), GOLD[3]); l.put(oval(9, 9, 1, 1), LINE)
    return drawn(18, 18, work)


def boat():
    """Her side, from before the hold's far edge: what is stowed is drawn behind it."""
    l = Layer(W, H)
    hull = fill([(6, 152, 1), (20, 163), (44, 172), (84, 177), (130, 177), (172, 171, 1), (169, 196), (165, 212, 1), (36, 212, 1), (22, 196), (12, 176)]); l.ink(hull, TEAK[2], LINE)
    l.tone(hull, TEAK, lambda x, y: .9 + (y - 158 - abs(x - 100) * -.05) / 15 + (x - 60) / 170, .7, (21, 2), 3); l.runs(hull, 5)
    for k, c in ((0, SAIL[1]), (1, SAIL[2]), (2, BLUE[1]), (3, BLUE[1]), (4, BLUE[2]), (5, LINE), (13, TEAK[4]), (22, TEAK[4]), (31, TEAK[5])):
        top = heights([(6, 152), (20, 163), (44, 172), (84, 177), (130, 177), (172, 171)]); l.put({(x, round(y) + k) for x, y in top.items()} & hull, c)
    for x in (62, 92, 122, 150): l.ink(oval(x, 191, 3.4, 3.4), 'f8d98a', LINE); l.put(oval(x, 191, 3.4, 3.4) - oval(x - .7, 190.4, 2.8, 2.8), GOLD[2])
    for i in range(15):                                                        # where she sits in the water
        x = 32 + i * 9 + int(rnd(i, 4) * 5); l.put(box(x, 212, 5 + int(rnd(i, 5) * 5), 1), 'd6efe0'); l.put(box(x - 4, 214 + i % 3 * 2, 9 + int(rnd(i, 6) * 7), 1), TEAK[4]); l.put(box(x - 2, 213 + i % 2 * 4, 7, 1), SEA[4])
    l.put(stroke([(22, 176), (30, 181), (40, 184)]) | stroke([(22, 180), (30, 185), (40, 188)]), SAIL[1])             # a name nobody can read any more
    return l


def mast():
    l = Layer(W, H)
    timber(l, [(50, -4), (48, 174), (54, 174), (53, -4)], PINE, 8, .6)
    yard = poly((10, 66), (96, 52), (96, 56), (10, 70)); l.ink(yard, PINE[2], LINE); l.put(edge(yard, 0, -1), PINE[0]); l.put(edge(yard, 0, 1), PINE[4])
    for i in range(7):                                                         # the sail, tied up for the morning
        x = 15 + i * 11.6; y = 71 - i * 1.9; m = oval(x + 4, y + 3 + i % 2, 7, 6); l.put(near(m), LINE); l.tone(m, RED if i % 2 else SAIL, lambda a, b: .3 + (b - y + 3) / 4 + (a - x) / 14, .4, (4, 3), i)
    for i in range(1, 7): x, y = 14 + i * 11.6, 70 - i * 1.9; l.put(box(x, y - 3, 1, 12), PINE[4])
    for a, b in (((51, 30), (12, 158)), ((52, 30), (112, 176)), ((51, 8), (160, 172))): l.put(stroke([a, b], 400), '6a5563')
    flag = fill([(54, 4, 1), (66, 2), (76, 7), (86, 4, 1), (82, 11), (86, 17, 1), (74, 15), (64, 18), (54, 14, 1)]); l.ink(flag, BLUE[1], LINE); l.put({q for q in flag if q[1] < 8}, BLUE[0]); l.put({q for q in flag if (q[0] // 9) % 2 and q[1] > 12}, BLUE[2])
    hold = poly((80, 166), (150, 166), (152, 180), (78, 180)); l.put(hold, '2b1a30'); l.put({q for q in hold if q[1] < 168}, '45293a')
    return l


def cart():
    """A flat one: it has carried pianos, once."""
    l = Layer(140, 60, (246, 150))
    for x in (284, 346):                                                       # its wheels
        t = oval(x, 188, 12.5, 12.5); r = oval(x, 188, 9.6, 9.6); l.put(near(t), LINE); l.tone(t, OAK, lambda a, b: 1.4 + (a - x + b - 188 + 16) / 11, .4, (4, 3), x); l.put(r, '3b2538')
        for k in range(6): a = k * math.pi / 3 + .3; l.put(stroke([(x + .5, 188.5), (x + .5 + math.cos(a) * 9.4, 188.5 + math.sin(a) * 9.4)]) & r, OAK[1]); 
        l.ink(oval(x, 188, 3, 3), STEEL[1], LINE); l.put({(x - 1, 187)}, STEEL[0])
    timber(l, [(262, BED), (368, BED), (368, BED + 6), (262, BED + 6)], PINE, 21)
    for x in (262, 364): timber(l, [(x, BED - 9), (x + 4, BED - 9), (x + 4, BED + 6), (x, BED + 6)], PINE, 22 + x)
    timber(l, [(366, BED + 2), (385, BED + 12), (384, BED + 16), (366, BED + 7)], OAK, 25)
    return l


# ---- what does -----------------------------------------------------------------------

def crate(deg, cols, band):
    """A crate turned by `deg`: the light stays where it is."""
    n = 42; l = Layer(n, n); w, h = CRATE[0] / 2, CRATE[1] / 2; a = math.radians(deg); ca, sa = math.cos(a), math.sin(a); c = n / 2; m = {}
    for x in range(n):
        for y in range(n):
            u, v = x + .5 - c, y + .5 - c; p, q = u * ca + v * sa, -u * sa + v * ca
            if abs(p) <= w and abs(q) <= h: m[x, y] = (p, q)
    def toward(nx, ny): return -(nx * ca - ny * sa) * .6 - (nx * sa + ny * ca) * .8                # how much a side of it looks at the light
    for k, (p, q) in m.items():
        frame = abs(p) > w - 4.2 or abs(q) > h - 4.2
        if frame:
            side = (math.copysign(1, p), 0) if abs(p) - w > abs(q) - h else (0, math.copysign(1, q)); rim = max(abs(p) - w, abs(q) - h) > -1.2
            t = (1.1 - toward(*side) * .5) if not rim else (1.4 - toward(*side) * 1.7)
            if min(w - abs(p), h - abs(q)) > 3.3: t = 4.4                                          # the boards' own line
        else:
            brace = abs(p * h / w - q) < 2.5 * (1 + h / w) / 2; board = int((q + h) // 4)
            t = 2.5 + (rnd(board, 3, len(cols)) - .5) * 1.1 + (1.6 if (q + h) % 4 < .9 else 0)
            if brace: t = 1.5 + (.9 if p * h / w - q < -1.6 else 0)
        l.px[k] = cols[max(0, min(len(cols) - 1, round(t)))]
    for p, q in ((-w + 2, -h + 2), (w - 2, -h + 2), (-w + 2, h - 2), (w - 2, h - 2)): x, y = math.floor(c + p * ca - q * sa), math.floor(c + p * sa + q * ca); l.put({(x, y)}, band)
    l.put(near(set(m)), LINE); return l.image()


def drawn(w, h, work):
    l = Layer(w, h); work(l); return l.image()


def orange():
    def work(l): m = oval(5, 5.5, 4, 4); l.ink(m, 'ee8a2c', LINE); l.tone(m, 'ffd27a f9a53a ee8a2c c4602b'.split(), lambda x, y: math.hypot(x - 3, y - 3.4) / 1.7); l.put({(5, 1), (6, 1)}, '4a6641')
    return drawn(11, 11, work)


def cello():
    def work(l):
        body = fill([(4, 34), (3, 28), (5.6, 24), (5, 20), (7, 15), (12, 14), (17, 15), (19, 20), (18.4, 24), (21, 28), (20, 34), (16, 38), (12, 39), (8, 38)]); l.ink(body, 'b0562e', LINE); l.tone(body, 'f2a85c d4783a b0562e 803a30 5a2a34'.split(), lambda x, y: .5 + math.hypot(x - 8, y - 20) / 6.4, .5, (3, 4), 2)
        neck = box(11, 2, 3, 24); l.ink(neck, '3b2538', LINE); l.put(box(11, 2, 1, 24), '73403f'); l.put(box(10, 3, 1, 1) | box(14, 3, 1, 1) | box(10, 6, 1, 1) | box(14, 6, 1, 1), 'f0c655'); l.put(box(11, 1, 3, 2), 'b0562e')
        l.put(stroke([(8, 25), (7.4, 28), (8, 31)]) | stroke([(16.4, 25), (17, 28), (16.4, 31)]), '3b2538'); l.put(box(10, 30, 5, 1), 'f4e4c8'); l.put(box(12, 31, 1, 6), '3b2538')
    return drawn(25, 42, work)


def bowler():
    def work(l):
        brim = oval(9, 10, 8.4, 2.3); l.ink(brim, '3a426c', LINE); l.put(edge(brim, 0, -1), '7c91aa'); top = fill([(3.6, 10), (4, 4), (9, 1.6), (14, 4), (14.4, 10)]); l.ink(top, '3a426c', LINE); l.tone(top, '7c91aa 54678c 3a426c 2a2848'.split(), lambda x, y: .4 + (x - 3) / 4 + (y - 3) / 6); l.put(box(4, 8, 11, 2) & top, 'a8313f'); l.put({(13, 6), (14, 5), (15, 3), (15, 2)}, 'f08a6a')
    return drawn(19, 15, work)


def clock():
    def work(l):
        roof = poly((1, 9), (9, 1), (17, 9), (15, 11), (3, 11)); l.ink(roof, OAK[3], LINE); l.put(edge(roof, 0, -1), OAK[1]); b = box(4, 11, 11, 11); l.ink(b, OAK[2], LINE); l.put(box(4, 11, 2, 11), OAK[1]); l.put(box(13, 11, 2, 11), OAK[3])
        f = oval(9.5, 16, 4, 4); l.ink(f, SAIL[0], OAK[4]); l.put(stroke([(9, 16), (9, 13)]) | stroke([(9, 16), (11, 17)]), LINE); l.put(box(8, 6, 3, 3), '2b1a30'); l.put(box(6, 23, 1, 5) | box(12, 23, 1, 3), GOLD[2]); l.put(box(5, 28, 3, 2) | box(11, 26, 3, 2), GOLD[1])
        l.put(box(9, 4, 4, 3), 'f0c655'); l.put({(13, 5)}, 'd6503f'); l.put({(11, 4)}, LINE)
    return drawn(19, 31, work)


def spoon():
    def work(l): m = oval(3.4, 3, 2.6, 2) | box(5, 2, 8, 1); l.ink(m, STEEL[1], LINE); l.put(edge(m, 0, -1), STEEL[0])
    return drawn(14, 6, work)


def splinter(i):
    def work(l): a = math.radians((20, 75, 140, 165)[i]); k = (11, 9, 8, 6)[i]; m = brush([(8 - math.cos(a) * k / 2, 8 - math.sin(a) * k / 2), (8 + math.cos(a) * k / 2, 8 + math.sin(a) * k / 2)], 2.6, 2.6); l.ink(m, PINE[2], LINE); l.put(edge(m, -1, -1), PINE[0])
    return drawn(17, 17, work)


GULL = {
    'stand': ('''
....kkkk........
...kwwwwk.......
..kwwkwwk.......
ooowwwwwk.......
.okwwwwwkkkkk...
..kwwwwggggggkk.
...kwwwwggggggGk
....kwwwwwgggkkk
.....kkwwwwkk...
.......o.o......
.......o.o......
......oo.oo.....'''),
    'peck': ('''
................
................
................
................
.....kkkkkkkk...
...kkwwggggggkk.
..kwwwwwggggggGk
.kwwwwwwwwgggkkk
kwwkwwwwwwwkk...
kwwwwk.kkkk.....
okwwk..o.o......
oo.....o.o......
o.....oo.oo.....'''),
    'up': ('''
.........kk.....
........kGgk....
.......kGggk....
..kkkk.kgggk....
.kwwwwkgggk.....
kwwkwwwwggk.kkk.
ooowwwwwwwwwwwk.
.okwwwwwwwwwkk..
..kkwwwwwwkk....
....kkkkkk......'''),
    'down': ('''
..kkkk..........
.kwwwwkkkkkkkkk.
kwwkwwwwwwwwwwk.
ooowwwwwgggwwk..
.okwwwwkgggkk...
..kkwwkkgggk....
....kk.kgggk....
.......kGggk....
.......kGgk.....
........kk......'''),
}


def gull(look):
    rows = GULL[look].strip('\n').split('\n'); l = Layer(18, 15)
    l.stamp(1, 1, GULL[look], dict(k=LINE, w='fffbec', g='a6a5b2', G='5a5678', o='e98750')); return l.image()


LOOKS = [('stern', 'calm', 'set'), ('side', 'side', 'set'), ('shut', 'shut', 'down'), ('glad', 'glad', 'smile')]          # at you, at the rope, a wince, pleased


# ---- in Saltmere ------------------------------------------------------------------------

def crane_small():
    l = Layer(44, 62)
    for pts in ([(21, 12), (12, 58), (15, 58), (24, 12)], [(23, 12), (34, 58), (37, 58), (26, 12)], [(16, 38), (31, 38), (31, 41), (16, 41)], [(3, 10), (40, 3), (40, 6.6), (3, 13.6)]):
        m = poly(*pts); l.ink(m, OAK[2], LINE); l.put({q for q in m if (q[0] - 1, q[1]) not in m or (q[0], q[1] - 1) not in m}, OAK[1]); l.put(edge(m, 1, 0), OAK[4])
    l.put(box(6, 14, 1, 16), PINE[4]); b = box(2, 30, 10, 8); l.ink(b, PINE[2], LINE); l.put(edge(b, 0, -1) | edge(b, -1, 0), PINE[0]); l.put(box(2, 33, 10, 1) | box(6, 31, 1, 7), PINE[4])
    s = oval(37, 15, 4, 5); l.put(box(37, 7, 1, 4), PINE[3]); l.ink(s, STONE[3], LINE); l.put(oval(36, 13.6, 2, 2.6), STONE[1]); return l.image()


def cart_small(n):
    """The day's pile: `n` crates as they came down."""
    l = Layer(40, 46)
    for i in range(n):
        x = 7 + i % 3 * 9 + (0, 1, -1, 1)[(i * 7 + n) % 4]; y = 29 - 8 * (i // 3); b = box(x, y, 8, 7); c = PINE if (i * 5) % 3 else TEAK; l.ink(b, c[2], LINE); l.put(edge(b, 0, -1) | edge(b, -1, 0), c[0]); l.put(box(x, y + 3, 8, 1), c[4])
    bed = box(4, 36, 32, 3); l.ink(bed, PINE[2], LINE); l.put(box(4, 36, 32, 1), PINE[0])
    for x in (11, 28): t = oval(x, 40.5, 4, 4); l.ink(t, OAK[3], LINE); l.put(oval(x, 40.5, 2.4, 2.4), OAK[5]); l.put({(x, 40), (x - 1, 40)}, STEEL[0])
    return l.image()


def pieces():
    out = {'boat': ([boat().image()], (0, 0)), 'mast': ([mast().image()], (0, 0)), 'cart': ([cart().image()], (0, 0)),
           'orange': ([orange()], (5, 6)), 'cello': ([cello()], (12, 27)), 'bowler': ([bowler()], (9, 8)), 'clock': ([clock()], (9, 16)), 'spoon': ([spoon()], (7, 3)),
           'splinter': ([splinter(i) for i in range(4)], (8, 8)), 'pulley': ([pulley()], (9, 9)), 'brin': ([harbour.brin(*q).image().transpose(Image.FLIP_LEFT_RIGHT) for q in LOOKS], (0, 0)),
           'ready': ([crane_small()], (24, 59)), 'pile': ([cart_small(i) for i in range(9)], (20, 44))}
    for name in GULL: out['gull_' + name] = ([gull(name)], (9, 13 if name in ('stand', 'peck') else 8))
    return out


if __name__ == '__main__':
    folder = sys.argv[1] if len(sys.argv) > 1 else WORLD
    room().image().convert('RGB').save(os.path.join(folder, 'hands_quay_room.png'), optimize=True)
    pack('hands_quay', pieces(), folder, 1700)
    pack('hands_crates', {'pine': ([crate(i * 5, PINE, STEEL[1]) for i in range(36)], (21, 21)), 'teak': ([crate(i * 5, TEAK, GOLD[1]) for i in range(36)], (21, 21))}, folder, 1700)
