"""Sewing at Mira's table (features/trade_sewing/): the wall of her house with every colour the valley gives, the table seen from
above, Mira behind it with her hand blue to the wrist, the cloths, the tailor's scissors in sixteen ways, the needle, the arm that
holds either, and what one chooses from at a fitting: a folded cloth of each colour, a reel of it, the emblems in thread.

python -B sewing.py [folder]: draws sewing_wall.png, sewing_table.png, sewing_room.png, sewing.png and .json again from nothing, in assets/world/."""
import math
import os
import sys
from unittest import mock

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[0:0] = [HERE + '/../portraits', HERE + '/../opening']  # before this folder: its kit.py is another
import kit as P
import sitter as S
import square
from brushes import *
from hands_forge import LINE, OAK, STEEL, WORLD, pack
from mine_things import glove, sleeve

W, H, TABLE = 427, 240, 84
WIDE, HIGH = 320, 114                                                      # a cloth as it lies, as Tailoring has it
CLOTHS = {k: v.split() for k, v in {
    'wool': 'f8efd8 eadcbc d3bd99 ae9478 7c6460', 'jacket': 'a4bdd0 7794b2 587498 41567a 2b3858', 'oil': 'b4ced0 86a8b6 5f8298 446482 2e4460',
    'fur': 'faf6ee e4ded8 c2bab8 968e98 665f74', 'night': '7f8698 5d637c 454862 31334c 1e1e34', 'leaf': '9dbb66 6c974f 48753f 325538 203a33',
    'stars': '8496dc 5668b2 394a8c 283468 191d46', 'leather': 'dca870 bd8450 966242 6e4638 4a3034'}.items()}
# the country's four, as the cloak takes them (hero.json's swap)
DYES = {'red': 'e17c6b c35357 a34450 8b384c 571e3f', 'blue': '8fc5e6 5d8dc3 4f77ab 405994 1d2559', 'green': '86b74e 4b8f4a 377a4c 2b6550 1f4a4b', 'plum': '9a6f9a 7a5385 66437a 573f68 2a1d38'}
DYES = {k: v.split() for k, v in DYES.items()}
WARM = 'a87f66 8d6758 73524e 584044 42303a'.split()


def lamp(x, y): return math.hypot((x - 60) / 230, (y + 10) / 150)


# ---- her house --------------------------------------------------------------------

def limewash(l, h):
    """Limewash by a lamp, at the end of the day."""
    m = box(0, 0, W, h); l.tone(m, WARM, lambda x, y: .6 + lamp(x, y) * 1.25, 1.2, (16, 9), 3); l.runs(m, 6); l.tidy(m)
    for x, y, n in ((150, 20, 16), (236, 64, 22), (110, 70, 12), (200, 120, 18), (30, 150, 14)):
        if y < h - 6: l.put(stroke([(x, y), (x + n * .4, y + 3), (x + n, y + 2)]), WARM[3])
    b = box(0, 0, W, 9); l.tone(b, OAK, lambda x, y: 2 + lamp(x, y) + (y > 6) * .9, 1.4, (26, 2), 5); l.runs(b, 5); l.put(box(0, 9, W, 1), LINE); l.tint(box(0, 10, W, 4), LINE, .35)


def rail(l, x0, names):
    """A rail of pegs and a hank of every colour; one peg has an onion on it instead."""
    wide = len(names) * 27 + 10; r = box(x0, 20, wide, 5); l.ink(r, OAK[2], LINE); l.tone(r, OAK, lambda x, y: 1.3 + lamp(x, y) + (y > 22) * 1.2, .8, (20, 2), 8); l.tint(box(x0, 26, wide, 3), LINE, .35)
    for i, name in enumerate(names): hank(l, x0 + 18 + i * 27, 23, name, i)


def wall():
    """What one sees over the table."""
    l = Layer(W, TABLE + 2); limewash(l, TABLE + 2); rail(l, 246, ('red', 'ochre', 'green', 'blue', 'plum', 'onion')); return l.image()


def room():
    """Where one stands still: her cupboard, a thing of each colour on its boards, and the floor."""
    l = Layer(W, H); foot = 198; limewash(l, foot)
    f = box(0, foot, W, H - foot); l.tone(f, OAK, lambda x, y: 1.7 + lamp(x, y - 120) * .9 + (rnd((y - foot) // 9, 1, 17) - .5) * .8, 1.4, (30, 2), 31); l.runs(f, 7)
    for y in range(foot + 8, H, 9): l.put(box(0, y, W, 1), OAK[4])
    k = box(0, foot - 5, W, 5); l.tone(k, OAK, lambda x, y: 2.4 + lamp(x, y) * .6, .8, (22, 2), 33); l.put(box(0, foot - 6, W, 1), LINE); l.put(box(0, foot, W, 1), LINE)
    x0, x1 = CUPBOARD; whole = box(x0, 62, x1 - x0, foot + 6 - 62); l.ink(whole, OAK[4], LINE); l.tone(whole, OAK, lambda x, y: 4.2 + (x - x0) / 190 + (y % 42 < 8) * .6, .9, (5, 16), 35)
    for y in SHELVES: b = box(x0 - 2, y, x1 - x0 + 4, 5); l.ink(b, OAK[1], LINE); l.tone(b, OAK, lambda x, a: .8 + (a - y) * .45 + (x - x0) / 160, .8, (22, 2), y); l.tint(box(x0 + 3, y + 6, x1 - x0 - 6, 4), LINE, .4)
    for x in (x0 - 2, x1 - 3): q = box(x, 62, 5, foot + 8 - 62); l.ink(q, OAK[1], LINE); l.tone(q, OAK, lambda a, y: .9 + (a - x) * .5 + y / 260, .8, (2, 20), 36)
    top = box(x0 - 5, 58, x1 - x0 + 10, 6); l.ink(top, OAK[1], LINE); l.tone(top, OAK, lambda x, a: .6 + (a - 58) * .4 + (x - x0) / 150, .8, (22, 2), 37)
    return l.image()


CUPBOARD, SHELVES = (270, 414), (104, 146, 188)


HANKS = {'ochre': 'f0cf7a d2a04a a87438 7a4e34 4e3232', 'moss': 'b9b46a 8f8e4c 6a6c42 4a4c3c 33343a', 'rose': 'f0b4a0 d68a80 ac626c 7e4658 52304a'}
HANKS = {k: v.split() for k, v in HANKS.items()}


def hank(l, x, y, name, i):
    """Spun, dyed, twisted once and hung over a peg."""
    peg = box(x - 1, y - 2, 4, 6); l.ink(peg, OAK[1], LINE)
    if name == 'onion':                                                     # it has been tried
        l.put(stroke([(x + 1, y + 2), (x, y + 10), (x + 2, y + 16)]), OAK[3]); o = oval(x + 2, y + 22, 6, 5.6); c = HANKS['ochre']; l.ink(o, c[1], LINE); l.tone(o, c, lambda a, b: 1.2 + (a - x) / 9 + (b - y - 20) / 9); l.put(stroke([(x + 2, y + 17), (x - 1, y + 22), (x + 1, y + 27)]), c[2], o); l.put(stroke([(x + 2, y + 17), (x + 5, y + 22), (x + 3, y + 27)]), c[2], o); return
    c = HANKS.get(name) or CLOTHS.get(name) or DYES[name]; n = 38 + (i * 7) % 9; lean = (i * 5) % 3 - 1
    left, right = brush([(x - 2, y), (x - 6, y + n * .4), (x - 3 + lean, y + n * .8), (x + 1 + lean, y + n)], 5, 7, 7, 5), brush([(x + 4, y), (x + 7, y + n * .4), (x + 5 + lean, y + n * .8), (x + 1 + lean, y + n)], 5, 7, 7, 5)
    for m, off in ((right, .8), (left, 0)):
        l.ink(m, c[1], LINE); l.tone(m, c, lambda a, b: 1.0 + off + lamp(a, b) * .5 + ((a * 2 + b) % 7 == 0) * 1.1 - (a < x - 5) * .8)
        l.put({q for q in m if (q[0] - 1, q[1]) not in m and q[1] < y + n * .6}, c[0])
    knot = oval(x + 1 + lean, y + n - 5, 5, 2.4); l.ink(knot, c[2], LINE); l.put(edge(knot, 0, -1), c[0])


def table():
    """Beeswaxed for thirty years, and pricked all over."""
    l = Layer(W, H - TABLE, (0, TABLE)); y = TABLE
    for i, h in enumerate((20, 27, 33, 38, 38)):
        m = box(0, y, W, h); off = rnd(i, 4, 7) * 300; l.tone(m, OAK, lambda a, b: .9 + lamp(a, b - 70) * 1.0 + (rnd(i, 1, 17) - .5) * .5, 1.4, (34, 2.4), 260 + i); l.runs(m, 7); l.tidy(m)
        for k in range(3):
            a, b = (off + k * 151) % W, y + h * (.3 + .4 * rnd(i, k, 9))
            if rnd(i, k, 10) > .5: l.put(oval(a, b, 5, 2) & m, OAK[3]); l.put(oval(a, b, 2.4, 1) & m, OAK[4])
        l.tone({q for q in m if q[1] == y}, OAK, lambda a, b: .5 + lamp(a, b - 70) * .8); l.put({q for q in m if q[1] == y + h - 1}, OAK[4]); y += h
    l.put(box(0, TABLE, W, 1), LINE); l.put(box(0, TABLE + 1, W, 1), OAK[0])
    for k in range(70):
        a, b = int(rnd(k, 1, 51) * W), TABLE + 6 + int(rnd(k, 2, 51) * 146); l.put({(a, b)}, OAK[4])
    # what lies about: a tape, a pincushion, a thimble, two reels, the chalk
    t = brush([(4, 196), (26, 206), (52, 198), (78, 212), (64, 226), (30, 222)], 5, 5, 5, 5, 5, 5); c = HANKS['ochre']; l.ink(t, c[0], OAK[4]); l.put({q for q in t if (q[0] + q[1]) % 6 == 0 and (q[0], q[1] - 1) in t}, c[3]); l.put(edge(t, 0, 1), c[2])
    o = oval(26, 176, 15, 11); c = DYES['red']; l.ink(o, c[1], LINE); l.tone(o, c, lambda a, b: .6 + (a - 18) / 14 + (b - 170) / 9, .6, (4, 3), 4); [l.put(stroke([(26, 176), (26 + math.cos(k) * 13, 176 + math.sin(k) * 9)]), c[3], o) for k in (0.3, 1.5, 2.8, 4.1, 5.3)]
    for a, b, h in ((18, 172, 'fdf0ca'), (28, 168, 'f8f4ee'), (35, 175, 'f8f4ee'), (24, 180, '8fc5e6'), (31, 181, 'fdf0ca')): l.put(stroke([(a, b), (a - 2, b - 7)]), STEEL[1]); l.ink(box(a - 3, b - 9, 3, 3), h, LINE)
    th = poly((58, 168), (66, 168), (68, 180), (56, 180)); l.ink(th, STEEL[1], LINE); l.put(edge(th, -1, 0), STEEL[0]); l.put({q for q in th if sum(q) % 3 == 0 and q[1] > 170}, STEEL[3]); l.ink(box(56, 180, 13, 3), STEEL[2], LINE)
    for a, b, c in ((14, 130, DYES['green']), (30, 143, DYES['plum'])): reel(l, a, b, c)
    return l.image()


def reel(l, x, y, c):
    body = box(x - 6, y - 5, 13, 11); l.ink(body, c[1], LINE); l.tone(body, c, lambda a, b: .8 + (a - x + 6) / 6 + (b % 2) * .7); l.put({(a, b) for a, b in body if b % 2}, c[2]); l.put({(a, b) for a, b in body if a < x - 3}, c[0])
    for b in (y - 8, y + 6): e = box(x - 8, b, 17, 3); l.ink(e, OAK[1], LINE); l.put(edge(e, 0, -1), OAK[0])


def mira(look='calm', says='smile'):
    """As in her portrait, her blue hand with the thread in it, looking where she is asked to."""
    eyes, mouth = S.Sitter.eyes, S.Sitter.mouth
    with mock.patch.object(S.Sitter, 'eyes', lambda s, kind='calm', iris='', *a: eyes(s, look, iris)), mock.patch.object(S.Sitter, 'mouth', lambda s, kind='calm', lips=.35: mouth(s, says, lips)):
        return square.mira().image()


# ---- the cloths --------------------------------------------------------------------

def cloth(name):
    """Spread flat, a fold or two left in it, its selvedge at both ends. A quilt is a square from every door."""
    l = Layer(WIDE, HIGH); m = box(0, 0, WIDE, HIGH); seed = 400 + sum(map(ord, name))
    if name == 'quilt':
        every = [DYES['blue'], CLOTHS['wool'], HANKS['ochre'], DYES['green'], CLOTHS['leather'], DYES['plum'], HANKS['rose'], CLOTHS['oil'], HANKS['moss'], CLOTHS['jacket'], CLOTHS['stars'], CLOTHS['wool']]
        for j in range(5):
            for i in range(13):
                q = box(i * 26 - 8, j * 26 - 6, 26, 26) & m; c = DYES['red'] if (i, j) == (7, 2) else every[(i * 5 + j * 7 + i * j) % len(every)]; kind = (i * 3 + j * 5) % 4
                l.tone(q, c, lambda a, b: 1.2 + (a + b) / 420 + (kind == 1 and a % 5 == 0) * .9 + (kind == 2 and (a // 3 + b // 3) % 2 == 0) * .8 + (kind == 3 and (a + b) % 7 == 0) * .9, .6, (5, 3), seed + i)
                l.put({p for p in q if p[0] == i * 26 - 8 or p[1] == j * 26 - 6}, c[3]); l.put({p for p in q if (p[0] == i * 26 - 6 or p[1] == j * 26 - 4) and sum(p) % 4 < 2}, CLOTHS['wool'][0])
        return l.image()
    c = CLOTHS[name]; waves = lambda x, y: .35 * math.sin((x + y * .6) / 34 + 1) + .25 * math.sin((x - y * 1.4) / 57)
    l.tone(m, c, lambda x, y: 1.15 + x / WIDE * .5 + y / HIGH * .3 + waves(x, y), 1.0 if name != 'fur' else 2.0, (9, 3) if name != 'fur' else (3, 4), seed); l.runs(m, 3 if name != 'fur' else 2); l.tidy(m)
    for pts in ([(40, 0), (52, 40), (44, 90), (50, HIGH)], [(236, 0), (228, 50), (240, HIGH)], [(0, 74), (90, 66), (180, 78), (WIDE, 70)]):   # how it was folded
        f = brush(pts, 2.4, 3, 2.4); l.tint(f & m, c[3], .28); l.tint(shift(f, -3, -2) & m, c[0], .35)
    if name == 'fur':
        for k in range(330): a, b = int(rnd(k, 1, 9) * WIDE), int(rnd(k, 2, 9) * HIGH); l.put({(a, b), (a + 1, b + 1), (a + 1, b + 2)} & m, c[3 if k % 3 else 0])
    elif name == 'stars':
        for k in range(26): a, b = int(rnd(k, 1, 9) * WIDE), int(rnd(k, 2, 9) * HIGH); l.put(({(a, b)} | ({(a + 1, b), (a - 1, b), (a, b + 1), (a, b - 1)} if k % 4 == 0 else set())) & m, 'fff0b4')
    elif name == 'leaf':
        for k in range(90): a, b = int(rnd(k, 1, 9) * WIDE), int(rnd(k, 2, 9) * HIGH); q = oval(a, b, 5, 2.6) & m; l.put(q, c[2 + k % 2]); l.put(stroke([(a - 4, b), (a + 4, b)]) & m, c[0])
    elif name == 'jacket':                                                  # Bram's, its elbow gone: one sees the table through it
        for x in range(0, WIDE, 9): l.put({(x + b // 12, b) for b in range(HIGH) if b % 3} & m, c[2])
    elif name in ('wool', 'oil', 'night'):
        l.put({(x, y) for x, y in m if (x + y * 2) % 11 == 0 and noise(x / 20, y / 20, 5) > .45}, c[1 if name == 'wool' else 2])
    l.put({(x, y) for x, y in m if x in (2, WIDE - 3) and y % 4 < 2}, c[3]); l.put(box(0, 0, WIDE, 1), c[0]); return l.image()


# ---- what the hand holds -------------------------------------------------------------

def scissors(way, apart):
    """Long, for cloth and nothing else, pointing `way` sixteenths round from the right; its foot is where the blades meet."""
    l = Layer(96, 96); at = (48, 48); deg = way * 22.5; T = lambda *q: turn(list(q), deg, at); gape = 14 if apart else 3
    l.put(poly(*[(x + 3, y + 5) for x, y in T((36, 0), (-4, -5), (-28, -12), (-30, 12), (-4, 5))]), '4a3038')
    for side in (1, -1):
        a = math.radians(gape * side); R = lambda x, y: (x * math.cos(a) - y * math.sin(a), x * math.sin(a) + y * math.cos(a))
        blade = poly(*T(R(36, 0), R(10, -3.4 * side), R(-7, -3 * side), R(-7, 3 * side), R(10, 1.8 * side))); l.ink(blade, STEEL[1 if side > 0 else 2], LINE); l.put({q for q in blade if (q[0], q[1] - 1) not in blade}, STEEL[0]); l.put({q for q in blade if (q[0], q[1] + 1) not in blade}, STEEL[3])
        shank = brush(T(R(-5, 0), R(-13, 4 * side)), 4, 4); l.ink(shank, STEEL[2], LINE); l.put(edge(shank, 0, -1), STEEL[1])
        cx, cy = T(R(-22, 7 * side))[0]; ring = oval(cx, cy, 8.4, 8.4) - oval(cx, cy, 4.6, 4.6); l.ink(ring, 'a0433c', LINE); l.put({q for q in ring if (q[0] - 1, q[1] - 1) not in ring}, 'cf6a50'); l.put({q for q in ring if (q[0] + 1, q[1] + 1) not in ring}, '74303a')
    pin = oval(*T((0, 0))[0], 2.2, 2.2); l.ink(pin, STEEL[0], LINE); return l.image()


def turn(pts, deg, at):
    a = math.radians(deg); return [(at[0] + x * math.cos(a) - y * math.sin(a), at[1] + x * math.sin(a) + y * math.cos(a)) for x, y in pts]


def arm(lean):
    """Ours, its foot the middle of the fist; it comes from before the table, and from the side already done."""
    l = Layer(130, 190); x = 110 if lean < 0 else 20; sleeve(l, (x, 16), (x + 5 * lean, 50), (x + 22 * lean, 104), (x + 48 * lean, 186)); glove(l, x, 12, 10 * lean); return l.image()


def needle(n):
    """Above the cloth, going in, and all but gone; its foot is where its point is, or where it went in."""
    l = Layer(40, 30); x, y = 30, 22; far_ = ((-15, -12), (-10, -12), (-4, -6))[n]
    l.put(stroke([(x + far_[0] + 1, y + far_[1] + 3), (x + 1, y + 2)]), '4a3038')
    m = stroke([(x + far_[0], y + far_[1]), (x, y)]); l.put({(a, b + 1) for a, b in m}, STEEL[4]); l.put(m, STEEL[0]); l.put({(x + far_[0], y + far_[1]), (x + far_[0] + 1, y + far_[1])}, STEEL[2]); return l.image()


# ---- the fitting -----------------------------------------------------------------------

def folded(c):
    """A cloth folded in four."""
    l = Layer(30, 24)
    for k, y in enumerate((15, 9, 3)):
        m = box(3, y, 24, 6) | {(2, y + 2), (2, y + 3), (27, y + 1), (27, y + 2), (27, y + 3)}; l.ink(m, c[1], LINE); l.tone(m, c, lambda a, b: .5 + (a - 3) / 16 + (b - y) / 5); l.put({q for q in m if q[1] == y}, c[0]); l.put({(a, y + 5) for a in range(3, 27)}, c[3])
    l.put(box(4, 3, 21, 1), c[0]); return l.image()


def spool(c): l = Layer(24, 24); reel(l, 11, 12, c); return l.image()


def patch(name):
    """An emblem in gold, on the hero's own patch of cloth (doll_art.py's and hero.py's are sewn from the same)."""
    sys.path.insert(0, HERE + '/..'); import doll_art
    l = Layer(24, 24); rows = doll_art.THREAD[name]; c = ['ffe6a0', 'd9a441', '8a5a30']; w, h = max(map(len, rows)), len(rows); x0, y0 = (24 - w) // 2, (24 - h) // 2
    at = {(x0 + i, y0 + j): c['Yyd'.index(ch)] for j, row in enumerate(rows) for i, ch in enumerate(row) if ch != '.'}
    l.put(near(set(at)), '3a2230'); [l.put({q}, k) for q, k in at.items()]; return l.image()


def frame(wide, high, c='ffe07a'):
    """What is chosen has a thread of light round it."""
    l = Layer(wide, high); m = box(1, 1, wide - 2, high - 2); ring = m - box(2, 2, wide - 4, high - 4) - {(1, 1), (wide - 2, 1), (1, high - 2), (wide - 2, high - 2)}; l.put(near(ring) & box(0, 0, wide, high), '3a2230'); l.put(ring, c); return l.image()


def plinth():
    """What one stands on to be looked at."""
    l = Layer(84, 22); top = oval(42, 8, 38, 7); side = {(x, y + k) for x, y in top for k in range(7)}; l.ink(side, OAK[3], LINE); l.tone(side, OAK, lambda a, b: 2.4 + a / 40, 1, (14, 3), 8); l.tone(top, OAK, lambda a, b: .7 + a / 60, 1.2, (20, 2), 9); l.runs(top, 5); l.put(edge(top, 0, -1), OAK[0]); return l.image()


def finds():
    """A paper folded in four with a word on it one can't read from here, a wolf's tooth, a hook."""
    l = Layer(28, 28); p = poly((5, 9), (20, 5), (24, 18), (9, 23)); l.ink(p, 'eadcbc', LINE); l.put(edge(p, -1, 0) | edge(p, 0, -1), 'fff6dc'); l.put(edge(p, 1, 0) | edge(p, 0, 1), 'b89a78')
    l.put(stroke([(14, 7), (17, 20)]), 'c9ad88', p); l.put(stroke([(7, 16), (22, 11.5)]), 'c9ad88', p); l.put(stroke([(10, 15), (12, 12), (13, 15)]) | stroke([(15, 14), (16, 12), (17, 14)]) | stroke([(19, 13), (20, 11)]), '5a3440', p); paper = l.image()
    l = Layer(28, 28); t = poly((8, 5), (16, 5), (18, 11), (13, 24), (9, 15)); l.ink(t, 'eadcbc', LINE); l.tone(t, ['fffaf0', 'eadcbc', 'c9ad88', '8a6a60'], lambda x, y: (x - 8) / 3.4); root = t & box(0, 0, 28, 9); l.tone(root, ['b0785c', '8a5648', '5f3a3c'], lambda x, y: (x - 8) / 3); tooth = l.image()
    l = Layer(28, 28); h = stroke([(18, 5), (18, 14)]) | stroke([(18, 14), (17, 20), (12, 22), (8, 18), (8, 14)]) | stroke([(8, 14), (11, 16)]); h |= shift(h, 1, 0); l.ink(h, STEEL[1], LINE); l.put({q for q in h if (q[0] - 1, q[1]) not in h}, STEEL[0]); eye = oval(18.5, 4.5, 2.6, 2.6) - oval(18.5, 4.5, 1, 1); l.ink(eye, STEEL[2], LINE); hook = l.image()
    return {'lining': paper, 'tooth': tooth, 'hook': hook}


LOOKS = [('low', 'set'), ('calm', 'set'), ('side', 'calm'), ('shut', 'set'), ('smile', 'smile')]   # at the cloth, at you, listening, a wince, pleased


def pieces():
    out = {'mira': ([mira(*q) for q in LOOKS], (0, 0)), 'arm': ([arm(-1)], (110, 12)), 'needle': ([needle(i) for i in range(3)], (30, 22)), 'plinth': ([plinth()], (42, 8)),
           'scissors': ([scissors(i, False) for i in range(16)], (48, 48)), 'scissors_open': ([scissors(i, True) for i in range(16)], (48, 48)), 'ring': ([frame(32, 30)], (16, 15)), 'ring_dim': ([frame(32, 30, 'b98a5a')], (16, 15))}
    for name, im in finds().items(): out['find_' + name] = ([im], (14, 14))
    for name in [*CLOTHS, 'quilt']: out['cloth_' + name] = ([cloth(name)], (0, 0))
    for name, c in DYES.items(): out['folded_' + name] = ([folded(c)], (15, 12)); out['spool_' + name] = ([spool(c)], (11, 12))
    sys.path.insert(0, HERE + '/..'); import doll_art
    for name in doll_art.THREAD: out['emblem_' + name] = ([patch(name)], (12, 12))
    return out


if __name__ == '__main__':
    folder = sys.argv[1] if len(sys.argv) > 1 else WORLD
    wall().convert('RGB').save(os.path.join(folder, 'sewing_wall.png'), optimize=True); table().convert('RGB').save(os.path.join(folder, 'sewing_table.png'), optimize=True); room().convert('RGB').save(os.path.join(folder, 'sewing_room.png'), optimize=True); pack('sewing', pieces(), folder, 1600)
