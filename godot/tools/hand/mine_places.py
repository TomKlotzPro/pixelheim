"""The faces of rock as they stand in the world (features/trade_mine/mine_faces.gd): an outcrop three cells wide, bare or with its ore
showing, and the same once opened, its timbers in and a lamp left burning.

python -B mine_places.py [folder]: draws mine_places.png and .json again from nothing, in assets/world/. The rock is the one seen from
close by (mine_faces.py), from further off: the same ledges, half as big, by daylight."""
import functools
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[0:0] = [HERE + '/../portraits', HERE + '/../opening']
import mine_faces as F
import mine_things as M
from brushes import *
from hands_forge import pack, WORLD

WIDE, TALL = 76, 62
SUN = [v / math.sqrt(.5 ** 2 + .7 ** 2 + .75 ** 2) for v in (-.5, -.7, .75)]
BULK = {'blackiron': [(3, 60), (2, 42), (6, 27), (14, 19), (19, 8), (31, 3), (43, 6), (53, 5), (62, 15), (70, 26), (74, 43), (73, 60)],
        'old_steel': [(2, 60), (2, 12), (10, 12), (11, 5), (22, 5), (23, 12), (33, 11), (34, 7), (50, 7), (51, 17), (62, 18), (64, 32), (73, 33), (74, 60)],
        'ember': [(4, 60), (3, 46), (9, 30), (17, 22), (22, 9), (33, 2), (44, 9), (50, 20), (59, 24), (69, 38), (73, 50), (72, 60)],
        'ice': [(4, 60), (2, 44), (9, 30), (14, 31), (20, 10), (27, 2), (35, 14), (41, 22), (50, 11), (56, 8), (62, 26), (71, 40), (73, 60)],
        'sea': [(3, 60), (1, 46), (7, 30), (17, 24), (28, 12), (44, 7), (58, 13), (69, 27), (75, 44), (74, 60)],
        'black_seam': [(2, 60), (4, 38), (10, 31), (13, 15), (27, 10), (36, 2), (47, 9), (60, 11), (66, 28), (73, 36), (74, 60)]}


F.W, F.H = 310, 170                                                     # as much of a face as an outcrop shows
seen = functools.lru_cache(None)(F.rock)


def outcrop(l, name):
    """The rock itself; its silhouette comes back."""
    f = seen(name); ramps = F.RAMPS[name]; rows = [ramps[0], ramps[1], ramps[2], ramps[3], ramps[0], ramps[0]]
    m = poly(*BULK[name]); m = {(x, y) for x, y in m if not (y > 57 and noise(x / 4, 1, 5) < .4)}
    for x, y in m:
        i, matter, own = f.px[x * 2 + 150, y * 2 + 40]; _, _, nx, ny = f.facets[i]; k = math.sqrt(nx * nx + ny * ny + 1); sky = max(0, (nx * SUN[0] + ny * SUN[1] + SUN[2]) / k)
        level = (own - 3) * .8 + 1.1 + sky * 3.6 - (y > 50) * .7; tone = max(0, min(7, int(level))) if matter != F.GAP else 1
        l.put({(x, y)}, rows[matter].split()[tone])
    top = {q for q in m if (q[0], q[1] - 1) not in m}; l.put({q for q in top if noise(q[0] / 5, 2, 7) > .3}, ramps[0].split()[6])
    return m


def rim(l, m):
    """A dark line round what stands, as round every thing of the world."""
    for a, b in ((1, 0), (-1, 0), (0, -1), (0, 1)): l.put({(x + a, y + b) for x, y in m} - m, M.LINE)


def chips(l, name, seed):
    for i in range(7):
        x, y = 4 + rnd(i, 1, seed) * 66, 56 + rnd(i, 2, seed) * 6; M.nugget(l, x, y, 1.6 + rnd(i, 3, seed) * 1.8, [F.RAMPS[name][0].split()[t] for t in (6, 5, 4, 3, 2)], seed + i, 5)


def ore(l, name, spots, seed):
    cols = {'blackiron': M.METAL, 'old_steel': M.METAL, 'black_seam': M.COALS, 'ember': M.HOT, 'ice': 'ffffff dcf2ea b0dce4 7cb4d4 5088bc'.split(), 'sea': M.GLASS}[name]
    for i, (x, y, r) in enumerate(spots): M.nugget(l, x, y, r, cols, seed + i, 6)


def face(name, bare=False):
    l = F_layer(); m = outcrop(l, name); rim(l, m); bare or ore(l, name, ((36, 30, 4), (43, 27, 3.2), (41, 34, 2.6), (30, 27, 2.2), (48, 32, 1.8)), 40); chips(l, name, 9); return l.image()


def niche(name):
    """Opened: a way in, held up, and somebody's lamp."""
    l = F_layer(); m = outcrop(l, name); rim(l, m); hole = poly((21, 60), (21, 27), (26, 21), (50, 21), (55, 27), (55, 60)); l.ink(hole, '0d0a18', M.LINE)
    for x, y in hole:
        k = math.hypot(x - 38, (y - 33) * .9); l.put({(x, y)}, '6b3c38' if k < 7 else '47293a' if k < 12 else '2b1b31' if k < 18 else '17101f')
    ore(l, name, ((28, 47, 2.6), (33, 51, 2), (48, 45, 2.4), (45, 51, 1.8)), 70)
    timbers(l, 19, 52); l.put(box(38, 23, 1, 3), M.LINE); g = box(35, 26, 7, 8); l.ink(g, 'ffc24e', M.LINE); l.put(box(37, 28, 3, 4), 'fff6d0'); l.put(box(35, 26, 7, 1) | box(35, 33, 7, 1), M.BRASS[1]); chips(l, name, 21); return l.image()


def timbers(l, west, east):
    """Two posts and what they hold."""
    for x in (west, east): post = box(x, 22, 6, 39); l.ink(post, M.WOOD[1], M.LINE); l.put(edge(post, -1, 0), M.WOOD[0]); l.put(edge(post, 1, 0), M.WOOD[2]); l.put({q for q in post if noise(q[0] / 1.4, q[1] / 12, x) > .68}, M.WOOD[2])
    beam = box(west - 4, 17, east - west + 14, 6); l.ink(beam, M.WOOD[1], M.LINE); l.put(edge(beam, 0, -1), M.WOOD[0]); l.put(edge(beam, 0, 1), M.WOOD[2]); l.put({q for q in beam if noise(q[0] / 12, q[1] / 1.4, 3) > .7}, M.WOOD[2])


def cart(l, x, y, full=True):
    """Garrick's: staves, an iron rim, and what it was going up with the day it didn't."""
    body = poly((x - 15, y - 17), (x + 15, y - 17), (x + 12, y - 4), (x - 12, y - 4))
    if full:
        for i, (a, b, c) in enumerate(((-9, -19, 4), (-2, -21, 4.6), (6, -20, 4.2), (11, -18, 2.8), (-5, -17, 3.4))): M.nugget(l, x + a, y + b, c, M.COALS, 90 + i, 6)
    l.ink(body, M.WOOD[2], M.LINE); l.put({q for q in body if (q[0] - x) % 6 == 0}, M.WOOD[3]); l.put({q for q in body if (q[0] - x) % 6 == 1 and q[0] < x}, M.WOOD[1]); rim_ = {q for q in body if (q[0], q[1] - 2) not in body}; l.put(rim_, M.IRON[1]); l.put({q for q in rim_ if (q[0], q[1] - 1) not in body}, M.IRON[0])
    for a in (-8, 8): w = oval(x + a, y - 2, 4, 4); l.ink(w, M.IRON[2], M.LINE); l.put(oval(x + a, y - 2, 1.4, 1.4), M.IRON[0])


def fall(name='black_seam'):
    """Where the roof came down: blocks on blocks, two props snapped, and a cart's corner that never got out."""
    l = F_layer(); cols = F.RAMPS[name][0].split(); cart(l, 60, 60)
    for a, b in (((8, 58), (22, 20)), ((52, 24), (70, 52))): p = brush([a, b], 5, 5, 5); l.ink(p, M.WOOD[2], M.LINE); l.put(edge(p, -1, 0), M.WOOD[1])
    for i, (x, y, r) in enumerate(((20, 22, 11), (44, 18, 12), (31, 12, 9), (12, 38, 12), (56, 34, 11), (34, 30, 13), (22, 48, 13), (45, 46, 13), (8, 54, 8), (33, 55, 7), (62, 50, 8))): M.nugget(l, x, y, r, [cols[t] for t in (6, 5, 4, 3, 2)], 200 + i * 3, 7)
    chips(l, name, 33); return l.image()


def saved(name='black_seam'):
    """The same, its one block gone: the way held up again, and the cart under it, full."""
    l = F_layer(); m = outcrop(l, name); rim(l, m); hole = poly((17, 60), (17, 27), (22, 20), (54, 20), (59, 27), (59, 60)); l.ink(hole, '17101f', M.LINE); l.put(oval(38, 30, 12, 10) & hole, '2b1b31')
    cart(l, 38, 59); timbers(l, 15, 56); chips(l, name, 41); return l.image()


def coat(name='black_seam'):
    """Nobody ever looked behind it: bare rock, a peg, and Garrick's coat."""
    l = F_layer(); m = outcrop(l, name); rim(l, m); l.ink(box(33, 21, 7, 2), M.WOOD[1], M.LINE); c = poly((34, 23), (39, 23), (45, 28), (47, 47), (41, 49), (37, 47), (31, 49), (27, 46), (29, 28)); l.ink(c, M.WINE[2], M.LINE)
    l.put({q for q in c if q[0] < 33}, M.WINE[1]); l.put({q for q in c if (q[0] - 1, q[1]) not in c}, M.WINE[0]); l.put(stroke([(37, 25), (37, 46)]), M.WINE[3]); l.put(stroke([(32, 30), (31, 45)]) | stroke([(42, 31), (43, 45)]), M.WINE[3]); chips(l, name, 52); return l.image()


def heart(name='black_seam'):
    """The coat moved a yard over, and where it hung, the light."""
    l = F_layer(); m = outcrop(l, name); rim(l, m); hole = poly((19, 60), (21, 38), (28, 24), (38, 19), (49, 25), (56, 40), (57, 60)); l.ink(hole, '24406c', M.LINE); ramp = '24406c 35609a 5088bc 7cb4d4 b0dce4 f8fbea'.split()
    for x, y in hole: k = math.hypot((x - 38) * 1.1, y - 46) + (noise(x / 5, y / 5, 3) - .5) * 5; l.put({(x, y)}, ramp[max(0, min(5, int(5.6 - k / 5.4)))])
    for i, (x, y, tall, w, c) in enumerate(((26, 60, 15, 6, 1), (51, 60, 17, 6, 1), (31, 61, 9, 5, 2), (46, 61, 10, 5, 2))): p = poly((x - w / 2, y), (x - w / 2, y - tall * .7), (x, y - tall), (x + w / 2, y - tall * .7), (x + w / 2, y)) ; l.ink(p, ramp[c], '14203e'); l.put({q for q in p if q[0] < x}, ramp[c + 2])
    chips(l, name, 61); return l.image()


def loaded():
    """Garrick's cart by the rock one has just opened, before it goes."""
    l = Layer(40, 34); cart(l, 20, 31); return l.image()


def heap():
    """And what it tipped out by Hilda's wall some hours later."""
    l = Layer(44, 30)
    for i, (x, y, r) in enumerate(((22, 11, 5), (14, 15, 5.4), (30, 15, 5.2), (22, 18, 6), (8, 21, 4.6), (36, 21, 4.8), (15, 23, 5), (29, 23, 5), (22, 25, 4), (4, 26, 2.4), (41, 26, 2.2))): M.nugget(l, x, y, r, M.METAL, 300 + i * 7, 6)
    return l.image()


def board():
    """A name over the way in, too far up to read without lifting one's head: the hammer is carved bigger than the words."""
    l = Layer(58, 20)
    for x in (12, 45): l.put(box(x, 0, 1, 5), M.IRON[2])
    b = box(3, 5, 52, 13); l.ink(b, M.WOOD[1], M.LINE); l.put(edge(b, 0, -1), M.WOOD[0]); l.put(edge(b, 0, 1), M.WOOD[2]); l.put({q for q in b if noise(q[0] / 12, q[1] / 1.4, 8) > .7}, M.WOOD[2])
    l.put(box(9, 8, 7, 3) | box(12, 11, 1, 5), M.WOOD[3]); l.put(box(9, 8, 7, 1), 'ffe08a')
    for y, a, c in ((9, 21, 49), (13, 24, 44)): l.put({(x, y) for x in range(a, c) if x % 6 != 5} | {(x, y + 1) for x in range(a, c) if x % 6 != 5 and rnd(x, y) > .5}, 'ffe08a')
    return l.image()


def F_layer(): return Layer(WIDE, TALL)


if __name__ == '__main__':
    folder = sys.argv[1] if len(sys.argv) > 1 else WORLD; out = {}
    for n in F.ROCKS: out['rock_' + n] = ([face(n)], (WIDE // 2, TALL - 2)); out['bare_' + n] = ([face(n, True)], (WIDE // 2, TALL - 2)); out['niche_' + n] = ([niche(n)], (WIDE // 2, TALL - 2))
    for n, im in (('fall', fall), ('fall_open', saved), ('heart', coat), ('heart_open', heart)): out[n] = ([im()], (WIDE // 2, TALL - 2))
    out['board'] = ([board()], (29, 19)); out['cart'] = ([loaded()], (20, 32)); out['heap'] = ([heap()], (22, 27))
    pack('mine_places', out, folder, WIDE * 6 + 8)
