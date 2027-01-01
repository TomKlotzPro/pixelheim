"""The ground one practises on, at the end of the south street (features/practice): what stands there by the village's age, the
candles on their stones with their flame and their smoke, the straw men that turn on a pivot, and what runs along the rope.

python -B practice.py [folder]: draws it all again from nothing: assets/world/practice.png and .json."""
import math
import os
import sys

import hands_forge                                                       # (first: it finds the painters' folders)
from brushes import *
from hands_forge import LINE, WORLD, pack

WOOD = 'ddc294 ba966e 967054 735046 52363e'.split()                       # the village's fences'
ROPE = 'e6cf9c b9935e 86603f'.split()
STRAW = 'f6dd94 e0b866 b98a4a 8a6242 5f4238'.split()
SACK = 'd8c6a4 b8a082 94795f 6e564a 4f3c3e'.split()
STONE = 'c9c6cf a5a2b2 827e96 625d79 47425f'.split()
MOSS = '8fae58 5f8446'.split()
EARTH = 'd9b98a c8a374 b58e63 a07c56'.split()
AMBER = 'fffbe0 ffe08a f6b04c d9742e'.split()
RED, WHITE = 'd2604a b0413c 7c2b38'.split(), 'f4ead2 d9c8a8 b09a80'.split()
WAX = ('f6ecd2 dccba4 b39a78'.split(), 'f0d79a d2ae68 a37c48'.split(), 'd8dcc2 b0b594 80866c'.split())
STEEL = 'e8e6ee a9a8bc 6d6a86 454160'.split()


def timber(l, m):
    """A piece of wood: lit along its top and its left, dark under and on its right."""
    l.ink(m, WOOD[2], LINE); l.put(edge(m, -1, 0), WOOD[1]); l.put(edge(m, 0, -1), WOOD[0]); l.put(edge(m, 1, 0), WOOD[3]); l.put(edge(m, 0, 1), WOOD[4])


def tuft(l, x, y):
    for a, h in ((0, 3), (2, 5), (4, 3)): l.put(stroke([(x + a, y), (x + a + (a - 2) * .4, y - h)]), '5f9a48' if a != 2 else '7fb454')


# ---- the ground ------------------------------------------------------------------

def ground():
    """Grass worn down to the earth by whoever has gone round and round on it."""
    w, h = 82, 78; l = Layer(w, h); cx, cy = w / 2, h / 2
    far = lambda x, y: math.hypot((x + .5 - cx) / (w / 2 - 4), (y + .5 - cy) / (h / 2 - 4)) + (noise(x / 7, y / 4, 3) - .5) * .34
    m = {(x, y) for x in range(w) for y in range(h) if far(x, y) < .9}
    l.put(m, EARTH[2]); l.put({q for q in m if far(*q) < .76}, EARTH[1]); l.put({q for q in m if far(*q) < .6 and noise(q[0] / 13, q[1] / 5, 9) > .46}, EARTH[0])
    l.put(edge(m, 0, -1), EARTH[3]); l.put(shift(edge(m, 0, 1), 0, 1), '86a24e')
    for i in range(26):                                                    # where heels have turned, and grass that won't be told
        a, d = rnd(i, 1, 4) * 6.283, .25 + .5 * rnd(i, 2, 4); x, y = cx + math.cos(a) * d * w / 2, cy + math.sin(a) * d * h / 2
        q = stroke([(x, y), (x + 3 + 3 * rnd(i, 3, 4), y + 1)]); l.put(q & m, EARTH[3])
    for i in range(13):
        a = rnd(i, 5, 4) * 6.283; x, y = int(cx + math.cos(a) * w * .41), int(cy + math.sin(a) * h * .41); tuft(l, x, y)
    for x, y in ((15, 50), (62, 20), (50, 62)): l.put(box(x, y, 3, 2), STONE[2]); l.put(box(x, y, 2, 1), STONE[0])
    l.tidy(m); return l.image()


def sag(a, b, deep):
    return stroke([a, ((a[0] + b[0]) / 2, max(a[1], b[1]) + deep), b])


def ropes(age):
    """Three posts and a rope: what was lying about, at first; then posts cut for it; then painted ones, with brass on their heads."""
    w, h = 74, 32; l = Layer(w, h); g = h - 3; at = (7, 36, 65)
    heads = [(x + (2 * (i - 1) if age == 1 else 0), g - (15, 18, 14)[i] if age == 1 else g - 18) for i, x in enumerate(at)]
    for turn in range(1 if age == 1 else 2):                               # the rope goes behind its posts
        for (ax, ay), (bx, by) in zip(heads, heads[1:]):
            r = sag((ax, ay + 4 + turn * 7), (bx, by + 4 + turn * 7), 5 if age == 1 else 3); l.put(near(r), LINE); l.put(r, ROPE[1]); l.put({q for i, q in enumerate(sorted(r)) if i % 4 < 2}, ROPE[0]); l.put(shift(r, 0, 1) - r, ROPE[2])
    for i, (x, (hx, hy)) in enumerate(zip(at, heads)):
        m = poly((hx - 2, hy), (hx + 3, hy), (x + 3, g), (x - 2, g)); timber(l, m)
        if age == 1 and i == 1: l.put(box(hx - 2, hy + 9, 5, 1) | box(hx - 2, hy + 11, 5, 1), ROPE[1])   # mended
        if age >= 3: c = oval(hx + .5, hy - 1, 3, 2.6); l.ink(c, AMBER[2], LINE); l.put({q for q in c if q[1] < hy - 1 and q[0] < hx + 1}, AMBER[1]); l.put(box(hx - 2, hy + 3, 5, 3), RED[1]); l.put(box(hx - 2, hy + 3, 2, 3), RED[0])
        tuft(l, x - 5, g + 1); 
        if i != 1: tuft(l, x + 3, g)
    if age == 1:                                                           # somebody's red scarf, so that nobody walks into it
        m = poly((20, 21), (24, 21), (25, 29), (21, 27)); l.ink(m, RED[1], LINE); l.put(edge(m, -1, 0), RED[0])
    else:
        for i, x in enumerate((17, 26, 46, 55)):
            y = 18 + (i in (1, 2)); m = poly((x - 2, y), (x + 3, y), (x + .5, y + 7)); l.ink(m, (RED[1], WHITE[1])[i % 2], LINE); l.put(edge(m, -1, 0), (RED[0], WHITE[0])[i % 2])
    return l.image()


# ---- the candles -----------------------------------------------------------------

def stone(i):
    """A flat stone out of the river and what is left of a candle on it, no two the same height."""
    w, h = 24, 30; l = Layer(w, h); g = h - 3; wide = 8 + i % 3; tall = (9, 6, 11, 8, 5, 10, 7)[i]; wax = WAX[i % 3]; x = w // 2
    s = poly((x - wide, g - 2), (x - wide + 2, g - 6), (x - 2, g - 8 + i % 2), (x + wide - 3, g - 7), (x + wide, g - 3), (x + wide - 2, g), (x - wide + 2, g))
    l.ink(s, STONE[2], LINE); top = {q for q in s if q[1] < g - 3}; l.put(top, STONE[1]); l.put(edge(s, 0, -1), STONE[0]); l.put(edge(s, 0, 1) | edge(s, 1, 0), STONE[3]); l.put(stroke([(x + 2, g - 2), (x + 5, g - 1)]), STONE[4])
    l.put({q for q in s if q[0] < x - wide + 4 and q[1] > g - 4}, MOSS[0]); l.put({q for q in s if q[0] < x - wide + 3 and q[1] > g - 2}, MOSS[1])
    pool = oval(x, g - 6, 5, 1.7); l.put(pool, wax[2]); l.put(shift(pool, 0, -1) & pool, wax[1])
    c = box(x - 2, g - 6 - tall, 5, tall) | {(x - 3, g - 7), (x + 3, g - 7), (x - 3, g - 8)}; l.ink(c, wax[1], LINE); l.put(box(x - 2, g - 6 - tall, 2, tall), wax[0]); l.put(box(x + 2, g - 6 - tall, 1, tall), wax[2])
    l.put(box(x - 2, g - 6 - tall, 5, 1), wax[0]); l.put({(x - 3, g - 6), (x + 3, g - 6)}, wax[1]); drip = 2 + i % 3; l.put(box(x + 1, g - 6 - tall, 1, drip), wax[0])
    l.put({(x, g - 7 - tall), (x, g - 8 - tall)}, LINE); tuft(l, x + wide - 2, g + 1); return l.image()


def wick(i):
    """How far over its foot a candle's wick ends, where the flame sits."""
    return -8 - (9, 6, 11, 8, 5, 10, 7)[i]


def aimed():
    """What lies round the foot of the one the hero looks at: a ring of light, broken where a stone would throw its shadow."""
    l = Layer(34, 17); m = edge(oval(17, 8.5, 15, 6.6), 1, 0) | edge(oval(17, 8.5, 15, 6.6), -1, 0) | edge(oval(17, 8.5, 15, 6.6), 0, 1) | edge(oval(17, 8.5, 15, 6.6), 0, -1)
    turn = lambda q: abs(math.atan2((q[1] - 8) * 2.2, q[0] - 16.5)) % (math.pi / 2); m = {q for q in m if .2 < turn(q) < math.pi / 2 - .2}; l.put(m, AMBER[1]); l.put({q for q in m if q[1] < 6 and q[0] < 14}, AMBER[0]); return l.image()


def flame(f):
    """Taller than a candle's ought to be: it was lit with a staff."""
    l = Layer(13, 18); x, g = 6, 15; lean = (0, .8, 0, -.8)[f]; tall = (12, 11, 13, 11)[f]
    o = fill([(x + .5, g + 1), (x - 3, g - 3), (x - 1.8 + lean * .4, g - 7), (x + .5 + lean * 1.6, g - tall, 1), (x + 2.6 + lean * .4, g - 7), (x + 4, g - 3)])
    l.put(o, AMBER[2]); l.put({q for q in o if q[1] > g - 2}, AMBER[3])
    m = fill([(x + .5, g), (x - 1.6, g - 3), (x + .5 + lean, g - tall * .68, 1), (x + 2.6, g - 3)]); l.put(m & o, AMBER[1]); l.put(oval(x + .5, g - 2.4, 1.3, 2) & o, AMBER[0]); return l.image()


def smoke(f):
    """A thread of it: it goes up, it curls, it is gone."""
    l = Layer(15, 30); t = f / 7; pts = [(7 + math.sin(k * 1.1 + f * .8) * (.4 + k * .34), 28 - k * 3.2 - f * .6) for k in range(9)]; s = stroke(pts)
    s = {q for q in s if 28 - q[1] > t * 22 and 28 - q[1] < 6 + f * 5 and rnd(q[0], q[1], f) > t * .3}
    l.put(s, 'c9bfd0' if f < 4 else '9f95ae'); l.put({q for q in shift(s, 1, 0) if rnd(q[0], q[1], 7) > .3 + t * .3}, '8d83a0'); return l.image()


# ---- the straw men ---------------------------------------------------------------

def man(f):
    """A sack of straw on a pivot, turning: 0 its back, 1 and 2 on the way round, 3 the side with the ring painted on it."""
    w, h = 40, 46; l = Layer(w, h); x, g = 20, h - 4; half = (9, 7, 4, 9)[f]; arm = (15, 11, 4, 15)[f]
    for a, b in (((x - 8, g), (x + 9, g - 1)), ((x - 5, g - 3), (x + 6, g + 1))): m = brush([a, b], 3, 3); timber(l, m)
    timber(l, box(x - 1, g - 14, 4, 13)); l.put(box(x - 2, g - 13, 6, 2), STEEL[1]); l.put(box(x - 2, g - 11, 6, 1), STEEL[3])
    if arm > 4:                                                            # a broomstick through the shoulders, straw at its ends
        timber(l, box(x - arm + 2, 15, arm * 2 - 3, 3))
        for side in (-1, 1):
            for k in range(5): q = stroke([(x + side * (arm - 3), 16), (x + side * (arm + 1 + k % 2), 12 + k * 2)]); l.put(shift(q, 0, 1), STRAW[3]); l.put(q, STRAW[k % 2])
    body = poly((x - half + 2, 10), (x + half - 1, 10), (x + half, 17), (x + half - 1, 25), (x + half, 31), (x, 33), (x - half, 31), (x - half + 1, 24), (x - half, 17))
    l.ink(body, SACK[1], LINE); l.put({q for q in body if q[0] < x - half * .35}, SACK[0]); l.put({q for q in body if q[0] > x + half * .55}, SACK[2]); l.put(edge(body, 0, 1), SACK[3])
    l.put({q for q in body if q[1] in (26, 27)}, ROPE[1]); l.put({q for q in body if q[1] == 28}, SACK[3]); l.put({q for q in body if q[1] == 26 and q[0] % 3}, ROPE[0])
    head = oval(x + .5, 6.5, min(6, half * .5 + 2.6), 5.6); l.ink(head, SACK[1], LINE); l.put({q for q in head if q[0] < x - 1}, SACK[0]); l.put({q for q in head if q[0] > x + 3}, SACK[2]); neck = box(x - 3 if half > 5 else x - 1, 10, 7 if half > 5 else 4, 1); l.put(neck, ROPE[2])
    for k in range(5 if half > 5 else 3): l.put(stroke([(x - 3 + k * 2, 2), (x - 4 + k * 2.4, -1 + (k % 2))]), STRAW[k % 2])
    if f == 0: l.put(box(x - 5, 19, 5, 5), SACK[2]); l.put({(x - 5 + k, y) for k in (0, 2, 4) for y in (18, 24)} | {(x - 6, 20), (x - 6, 22), (x, 20), (x, 22)}, SACK[4])
    if f == 1: l.put(stroke([(x + 1, 13), (x + 2, 24)]), SACK[3])
    if f == 3:                                                             # lime and brick dust: the side to hit
        for r, c in ((7, RED[1]), (5, WHITE[0]), (2.6, RED[1])): o = oval(x + .5, 18.5, r, r) & body; l.put(o, c)
        l.put({q for q in oval(x + .5, 18.5, 7, 7) & body if q[0] + q[1] < x + 11 and q not in oval(x + .5, 18.5, 5, 5)}, RED[0]); l.put({q for q in oval(x + .5, 18.5, 5, 5) & body if q[0] + q[1] > x + 22 and q not in oval(x + .5, 18.5, 2.6, 2.6)}, WHITE[1]); l.put(box(x, 17, 1, 1), RED[0])
    for k in range(4): l.put(stroke([(x - 5 + k * 3, 32), (x - 6 + k * 3.6, 36 - k % 2)]), STRAW[k % 3])
    tuft(l, x - 12, g + 1); tuft(l, x + 8, g + 1); return l.image()


def mitt():
    """What comes round at the end of the long arm: a bag of bran, and it has been used."""
    l = Layer(15, 15); m = oval(7.5, 7.5, 5.6, 5.2); l.ink(m, RED[1], LINE); l.put({q for q in m if q[0] + q[1] < 12}, RED[0]); l.put({q for q in m if q[0] + q[1] > 18}, RED[2]); l.put(stroke([(5, 7), (9, 10)]), RED[2]); return l.image()


def sack_of_straw():
    """The first one: a post with a bolster tied round it, before anybody had time to make it a hat."""
    l = Layer(32, 42); x, g = 16, 38; timber(l, box(x - 1, 4, 4, 34)); m = fill([(x - 7, 11), (x + 1, 8), (x + 9, 12), (x + 9, 24), (x + 1, 28), (x - 7, 24)]); l.ink(m, STRAW[1], LINE)
    l.put({q for q in m if q[0] < x - 2}, STRAW[0]); l.put({q for q in m if q[0] > x + 5}, STRAW[2]); l.put(edge(m, 0, 1), STRAW[3])
    for i in range(16): a, b = x - 6 + int(rnd(i, 1, 2) * 14), 11 + int(rnd(i, 2, 2) * 14); l.put(stroke([(a, b), (a + 1, b + 3)]) & m, STRAW[2 + i % 2])
    for y in (13, 21): r = {q for q in m if q[1] in (y, y + 1)}; l.put(r, ROPE[2]); l.put({q for q in r if q[1] == y and q[0] % 3}, ROPE[0])
    for k in range(6): l.put(stroke([(x - 6 + k * 3, 26 + (k in (2, 3))), (x - 7 + k * 3.4, 31 - k % 2)]), STRAW[k % 3])
    tuft(l, x - 7, g + 1); tuft(l, x + 3, g + 1); return l.image()


# ---- the targets -----------------------------------------------------------------

def lid(f):
    """A barrel's lid with two rings on it: 0 whole, 1 and 2 on edge as it spins, 3 with an arrow in it."""
    l = Layer(24, 24); x = 12; rx = (8, 5, 1.6, 8)[f]; m = oval(x, 12, rx, 8); l.ink(m, WOOD[2], LINE); l.put(edge(m, -1, 0) | edge(m, 0, -1), WOOD[1]); l.put(edge(m, 1, 0) | edge(m, 0, 1), WOOD[3])
    for r, c in ((.78, WHITE[0]), (.52, RED[1]), (.22, WHITE[0])): l.put(oval(x, 12, rx * r, 8 * r), c)
    if f == 3: l.put(stroke([(13, 12), (20, 18)]), WOOD[4]); l.put(stroke([(13, 11), (20, 17)]), WOOD[0]); l.stamp(19, 16, 'a.a\n.aa\naaa', {'a': WHITE[0]})
    return l.image()


def lid_post():
    """The first one: the lid of a barrel nailed to a stake. The barrel has gone on without it."""
    l = Layer(30, 42); x, g = 15, 38; timber(l, box(x - 1, 20, 4, 18)); m = oval(x + .5, 13, 10, 10); l.ink(m, WOOD[2], LINE); l.put(edge(m, -1, 0) | edge(m, 0, -1), WOOD[0]); l.put(edge(m, 1, 0) | edge(m, 0, 1), WOOD[4])
    for k in (-5, 0, 5): l.put({q for q in m if q[0] == x + k}, WOOD[3])
    for r, c in ((7.6, WHITE[1]), (5.4, RED[1]), (2.4, WHITE[0])): l.put(oval(x + .5, 13, r, r), c)
    l.put({q for q in oval(x + .5, 13, 5.4, 5.4) if q[0] + q[1] < x + 8} - oval(x + .5, 13, 2.4, 2.4), RED[0]); l.put({(x - 4, 9), (x + 6, 16)}, LINE); tuft(l, x - 6, g + 1); tuft(l, x + 3, g + 1); return l.image()


def pole():
    """One end of the line the lids run along: a mast, a pulley at its head, a peg for the slack."""
    l = Layer(18, 48); x, g = 9, 45; timber(l, box(x - 1, 8, 4, 37)); m = oval(x + .5, 6, 4, 4); l.ink(m, STEEL[1], LINE); l.put(edge(m, -1, 0) | edge(m, 0, -1), STEEL[0]); l.put(box(x, 5, 2, 2), STEEL[3])
    l.put(box(x + 3, 26, 3, 1), WOOD[3]); l.put(stroke([(x + 4, 27), (x + 3, 33), (x + 5, 27)]), ROPE[1]); tuft(l, x - 6, g + 1); tuft(l, x + 2, g + 1); return l.image()


def hay():
    """A bale, tied twice: what the others tip up from behind."""
    l = Layer(34, 24); m = poly((3, 7), (30, 6), (31, 20), (3, 21)); l.ink(m, STRAW[1], LINE); l.put({q for q in m if q[1] < 10}, STRAW[0]); l.put({q for q in m if q[1] > 17}, STRAW[2]); l.put(edge(m, 1, 0) | edge(m, 0, 1), STRAW[3])
    for i in range(20): a, b = 4 + int(rnd(i, 1, 6) * 24), 8 + int(rnd(i, 2, 6) * 11); l.put(stroke([(a, b), (a + 3, b + (i % 3) - 1)]) & m, STRAW[2 if i % 2 else 0])
    for x in (11, 22): r = box(x, 6, 2, 15) & m; l.put(r, ROPE[2]); l.put({q for q in r if q[0] == x and q[1] % 3}, ROPE[0])
    for x in (2, 8, 17, 27): l.put(stroke([(x, 21), (x - 1 + x % 3, 23)]), STRAW[1])
    return l.image()


def pieces():
    out = {'ground': ([ground()], (41, 39)), 'aimed': ([aimed()], (17, 8)), 'flame': ([flame(f) for f in range(4)], (6, 16)), 'smoke': ([smoke(f) for f in range(8)], (7, 28)),
        'man': ([man(f) for f in range(4)], (20, 43)), 'mitt': ([mitt()], (7, 7)), 'rest_straw': ([sack_of_straw()], (16, 39)), 'lid': ([lid(f) for f in range(4)], (12, 12)), 'rest_lid': ([lid_post()], (15, 39)), 'pole': ([pole()], (10, 45)), 'hay': ([hay()], (17, 21))}
    for i in range(7): out['stone_%d' % i] = ([stone(i)], (12, 28))
    for age in (1, 2, 3): out['ropes_%d' % age] = ([ropes(age)], (37, 30))
    return out


if __name__ == '__main__':
    pack('practice', pieces(), sys.argv[1] if len(sys.argv) > 1 else WORLD, more={'stone_%d' % i: {'wick': wick(i)} for i in range(7)})
