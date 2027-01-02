"""Jory's ring toss on a festival's day (scripts/ring_toss_screen.gd): his stall as one stands before it, by day or its two lanterns lit,
himself behind the counter with what is left to throw on his arm, the peg, the rings, and the square beyond.

python -B hands_rings.py [folder]: draws it all again from nothing, in assets/world/: hands_rings_room.png and
hands_rings_day.png (the stall and the square), hands_rings.png and .json (Jory, the prize, the peg, the rings in two halves, what one hangs from)."""
import math
import os
import sys

import hands_forge                                                       # (first: it finds the painters' folders)
from brushes import *
from hands_forge import H, LINE, OAK, W, WORLD, dusk, pack
from hands_post import CLOTH, plank
import sitter as S
import lanes

# Where the prize lies on the counter. And RingTossScreen's own numbers: the counter's far edge, the stall's posts, the cord between them and its sag. And its lanterns' flames.
TABLE, POSTS, CORD, SAG, LAMPS = 118, (99, 388), 33, 5, ((84, 50), (411, 50))
PRIZE = (134, 98, 344, 130)
NIGHT = '5a4a78 453f6e 363562 2a2c54 212346 191a38'.split()
RED = 'f08a62 cf4a40 9c3144 6c2440 47193a 2c1230'.split()
RINGS = (RED, CLOTH, 'a6dcc8 4f9f9c 2f6f7c 234c62 1b3048'.split())          # as on his arm in his portrait
GLASS = 'fffbe0 ffe9a0 ffc65c f29a3c'.split()
DAY, OUT = 'f6ecd0 dfe8d8 bfdde0 9acbdc 7db6d4 689fc6'.split(), 'fff8e6 e6ead8 c3cfcc 9aa9b4'.split()


LIT = True                                                                # the lanterns are: it is evening


def far(x, y):
    """How far a place lies from the nearer lantern: 0 in its light, past 2 out of it. By day all of it is under the one awning."""
    return .2 + y / 500 if not LIT else min(math.hypot((x - a) / 118, (y - b - 20) / 104) for a, b in LAMPS)


# ---- the square, and the stall ------------------------------------------------------

def room(won=False, lit=True):
    global LIT
    LIT = lit; l = Layer(W, H); square(l); counter(l); posts(l)
    if not won: prizes(l)
    cord = {(x, round(CORD + SAG * 4 * t * (1 - t))) for x in range(POSTS[0] + 9, POSTS[1]) for t in [(x - POSTS[0] - 9) / (POSTS[1] - POSTS[0] - 9)]}
    l.put(shift(cord, 0, 1), '8a6a58'); l.put(cord, 'f0dcb0'); valance(l)
    for at in LAMPS: lantern(l, *at)
    return l


def square(l):
    """The night beyond: roofs, a few windows still up, and the lights on their strings, out of focus."""
    sky = box(0, 0, W, TABLE); l.put(sky, NIGHT[3]); l.tone(sky, NIGHT if LIT else DAY, lambda x, y: 4.6 - y / (42 if LIT else 26), .8, (34, 3), 3); l.runs(sky, 9)
    for seed, eaves, wall, roof, lit in ((1, 84, '2e2c58', '3a3468', '9a6a5c'), (2, 96, '20204a', '2b2856', 'eda04e')) if LIT else ((1, 84, 'c9d2cc', 'b3a5a4', 'a9b6ba'), (2, 96, 'e3d6bd', 'c08a70', '8d8ea0')):
        x = -18 + seed * 9
        while x < W:
            w, y = 36 + round(rnd(x, seed) * 24), eaves - round(rnd(x, seed, 2) * 14); rise = 11 + round(rnd(x, seed, 3) * 6); in_ = w / 2 if rnd(x, seed, 4) > .55 else 7
            for m, c in ((box(x + w * .68, y - rise - 3, 5, rise), wall), (box(x, y, w, TABLE - y), wall), (poly((x - 3, y + 1), (x + in_, y - rise), (x + w - in_, y - rise), (x + w + 3, y + 1)), roof)): l.put(m & sky, c); l.put(edge(m, 0, -1) & sky, mix(c, '8a7ab0' if LIT else 'fff4dc', .35))
            l.put(box(x - 3, y + 1, w + 6, 1) & sky, mix(wall, LINE, .5 if LIT else .2))
            for k in range(2, w // 12 + 1):
                if rnd(x + k, seed, 5) > .4: q = box(x - 9 + k * 12, y + 6, 4, 5) & sky; l.put(q, lit); l.put(edge(q, 0, -1), mix(lit, 'fff0b0', .4)); l.put(box(x - 8 + k * 12, y + 6, 1, 5) & sky, mix(lit, wall, .5))
            x += w + 3
    for a, b, sag, n in (((-4, 38), (222, 46), 26, 9), ((206, 44), (431, 34), 30, 9)):        # the strings, and a soft round of light each
        for i in range(n):
            t = (i + .5) / n; x, y = a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t + 4 * sag * t * (1 - t); hue = ('ffcf70', 'f28a5a', '9fd8c0')[i % 3]
            for r, k in ((9, .10), (6, .22), (3.4, .5)) if LIT else ((2.6, .9),): l.tint(oval(x, y, r, r) & sky, hue, k)
            l.put(oval(x, y, 1.7, 1.9) & sky, mix(hue, 'fff6d8', .55))
    l.tint(box(0, TABLE - 12, W, 12), '4a2c48' if LIT else 'd9c59a', .4)


def counter(l):
    """Five boards, worn pale where three generations of rings came down."""
    top = box(0, TABLE, W, H - TABLE); l.put(top, OAK[3]); y = TABLE
    for i, h in enumerate((9, 13, 18, 25, 57)):
        plank(l, top, 0, y, W, h, lambda a, b: 1.0 + far(a, b) * 1.15 + (i == 4) * 1.5 + (b - TABLE) / 190, 80 + i); l.put(box(0, y, W, 1), OAK[5]); l.put(box(0, y + 1, W, 1), OAK[1] if i else OAK[0]); y += h
    l.put(box(0, TABLE - 1, W, 1), LINE); l.put(box(0, 183, W, 2), LINE)              # its front board, out of the light
    for i in range(34):                                                                 # the dents
        x, y = 112 + rnd(i, 1, 40) * 262, 150 + rnd(i, 2, 40) * 28; d = oval(x, y, 2.2, .9); l.put(d & top, OAK[4]); l.put(shift(edge(d, 0, 1), 0, 1) & top, OAK[1])
    for x, _ in LAMPS:                                                                  # each lantern's own round of it
        for r, k in ((104, .07), (74, .08), (44, .09)) if LIT else (): l.tint({q for q in oval(x, TABLE + 12, r, r * .4) if TABLE <= q[1] < 183 and 0 <= q[0] < W}, 'ffb84e', k)
    for x in (8, 210, 418): l.put(box(x, 190, 2, 2), 'b9a9b0'); l.put({(x + 1, 191)}, '4a3a4a')


def pie(l, x, y, s=1.0):
    l.tint(oval(x + 2, y + 1, 15 * s, 3), LINE, .45)
    d = poly((x - 13 * s, y - 6), (x + 13 * s, y - 6), (x + 9 * s, y + 1), (x - 9 * s, y + 1)); l.ink(d, 'a8a4b8', LINE); l.tone(d, ['e8e2ee', 'b6b0c4', '84809c', '5a5674'], lambda a, b: 1.3 + (a - x) / 11, .4, (3, 2), 3)
    c = fill([(x - 14 * s, y - 6), (x - 9 * s, y - 11 * s), (x, y - 13 * s), (x + 9 * s, y - 11 * s), (x + 14 * s, y - 6), (x, y - 4.4)]); l.ink(c, 'dd9a4e', LINE); light = ball(x, y - 7, 15 * s, 8 * s, (-.5, -.72, .48))
    l.tone(c, 'ffd98c eeb062 cf8442 9c5a3a'.split(), lambda a, b: 2.3 - light(a, b) * 2.2, .5, (3, 2), 5); l.tidy(c); l.put(stroke([(x - 4, y - 10 * s), (x - 1, y - 8 * s)]) | stroke([(x + 3, y - 10 * s), (x + 5, y - 8 * s)]), '7a3a34')


def prizes(l):
    """What one plays for along the far side: three pies, and the purse."""
    for x in (150, 187, 224): pie(l, x, TABLE + 4)
    x, y = 318, TABLE + 5; l.tint(oval(x + 2, y, 12, 3), LINE, .45)
    m = fill([(x - 4, y - 13), (x - 10, y - 7), (x - 11, y - 1), (x - 6, y + 1), (x + 6, y + 1), (x + 11, y - 1), (x + 10, y - 7), (x + 4, y - 13)]); l.ink(m, '8a5a3c', LINE); light = ball(x, y - 6, 12, 9, (-.5, -.66, .56)); l.tone(m, 'd9a468 b47c4c 8a5638 5f3a34'.split(), lambda a, b: 2.5 - light(a, b) * 2.3, .5, (3, 3), 6); l.tidy(m)
    n = poly((x - 6, y - 18), (x + 6, y - 18), (x + 3, y - 12), (x - 3, y - 12)); l.ink(n, 'b47c4c', LINE); l.put(box(x - 4, y - 13, 9, 2), 'cf4a40'); l.put(edge(n, 0, -1), 'e8bb80')
    for a, b in ((-15, 1), (14, 2), (19, 1)): c = oval(x + a, y + b - 1, 2.6, 1.3); l.ink(c, 'f4c65e', LINE); l.put(edge(c, 0, -1), 'fff0b4')


def prize():
    """Them and their shadows by themselves: all the stall loses the day somebody wins."""
    out, bare = room().image().crop(PRIZE), room(True).image().crop(PRIZE); a, b = out.load(), bare.load()
    for y in range(out.height):
        for x in range(out.width):
            if a[x, y] == b[x, y]: a[x, y] = (0, 0, 0, 0)
    return out


def posts(l):
    for x in POSTS: m = box(x, 18, 9, TABLE + 5 - 18); l.ink(m, OAK[2], LINE); plank(l, m, x, 18, 9, TABLE + 5 - 18, lambda a, b: .7 + far(a, b) * 1.1 + (a - x) / 7, x, True)
    for x in POSTS:                                                                     # where the cord is tied
        for i in range(3): l.put(box(x - 1, CORD - 3 + i * 3, 11, 2), ('e8c893', 'c79c68')[i % 2]); l.put(box(x - 1, CORD - 1 + i * 3, 11, 1), '6a4438')


def valance(l):
    """Red and cream, sewn by somebody with an opinion on scallops, lit from under."""
    wide = 23
    for i in range(W // wide + 1):
        x = i * wide - 4; m = {q for q in box(x, 0, wide, 20) | oval(x + wide / 2 - .5, 19, wide / 2 - .5, 9) if 0 <= q[0] < W and q[1] >= 0}; ramp = RED if i % 2 else CLOTH
        l.tone(m, ramp, lambda a, b: 2.5 + far(a, b + 10) * .8 - b / 15 + abs(math.sin((a - x) / wide * math.pi * 2)) * .35, .5, (4, 7), i); l.runs(m, 5, True); l.put({q for q in m if (q[0], q[1] + 1) not in m}, LINE); l.put({q for q in m if (q[0], q[1] + 2) not in m and (q[0], q[1] + 1) in m}, ramp[0])
        l.put(box(x, 0, 1, 20) & m, ramp[3])
    l.tint(box(0, 0, W, 5), LINE, .35); l.put({(x, 15) for x in range(W) if x % 4 < 2}, 'f4d09a')


def lantern(l, x, y):
    """Glass on four sides, and of an evening a flame that has it to itself."""
    l.put(box(x, 20, 1, y - 31), '3a2b3a')
    for r, k in ((26, .07), (18, .1), (12, .16)) if LIT else (): l.tint(oval(x, y, r, r * 1.05), 'ffb84e', k)
    cap = poly((x - 3, y - 13), (x + 3, y - 13), (x + 8, y - 8), (x - 8, y - 8)); l.ink(cap, '5f5a78', LINE); l.put(edge(cap, -1, -1), 'a9a4c0'); l.ink(oval(x, y - 15, 2.4, 2.2) - oval(x, y - 15, 1, .9), '5f5a78', LINE)
    g = poly((x - 6, y - 7), (x + 6, y - 7), (x + 5, y + 7), (x - 5, y + 7)); l.ink(g, GLASS[2], LINE); l.tone(g, GLASS if LIT else OUT, lambda a, b: math.hypot(a - x, (b - y) * .8) / 2.6, .3, (2, 2), 2)
    for a in (-6, 6): l.put(stroke([(x + a, y - 7), (x + a * .84, y + 7)]), '3a2b3a')
    f = box(x - 7, y + 8, 15, 2); l.ink(f, '5f5a78', LINE); l.put(box(x - 7, y + 8, 15, 1), 'a9a4c0')


# ---- Jory, the peg, the rings ----------------------------------------------------------

def jory(left, look='side', says='wry'):
    """Himself as in his portrait, with another look on him, and `left` of his rings."""
    class Now(S.Sitter):
        def eyes(s, kind='calm', *a, **k): super().eyes(look, *a, **k)
        def mouth(s, kind='calm', *a, **k): super().mouth(says, *a, **k)
    was, lanes.Sitter = lanes.Sitter, Now
    try: return lanes.jory(left).image()
    finally: lanes.Sitter = was


def peg():
    """Turned on a pole lathe, its foot as wide as a ring may be off, and a ribbon that has come first at something."""
    l = Layer(32, 48); x, y = 16, 41
    b = oval(x, y + 1.6, 12, 4.6); l.ink(b | oval(x, y, 12, 4.6), OAK[3], LINE); t = oval(x, y, 12, 4.6); l.tone(t, OAK, lambda a, c: .7 + (a - x) / 16 + (c - y) / 8, .4, (6, 1), 4); l.put(edge(t, 0, -1), OAK[0]); l.put(oval(x, y, 7, 2.5) - oval(x, y, 6, 2), OAK[3])
    s = box(x - 2, y - 30, 5, 30); l.ink(s, OAK[1], LINE); l.tone(s, OAK, lambda a, c: .3 + (a - x + 2) / 2, .2, (1, 9), 5); l.put(oval(x, y, 4, 1.4) - s, OAK[4])
    for k, r in ((-6, 3.4), (-25, 3.4)): c = box(x - 3, y + k, 7, 2); l.ink(c, OAK[1], LINE); l.put(box(x - 3, y + k, 7, 1), OAK[0]); l.put(box(x + 2, y + k, 2, 2), OAK[3])
    h = oval(x, y - 33, 4.4, 4.2); l.ink(h, OAK[1], LINE); light = ball(x, y - 33, 4.6, 4.4, (-.5, -.62, .6)); l.tone(h, OAK, lambda a, c: 2.4 - light(a, c) * 2.4, .1); l.put({(x - 2, y - 35)}, 'ffe6b0')
    r = box(x - 3, y - 22, 7, 3); l.ink(r, RED[1], LINE); l.put(box(x - 3, y - 22, 7, 1), RED[0])
    for a, c in ((4, 7), (1, 9)): q = brush([(x + 2, y - 20), (x + 3 + a, y - 20 + c * .5), (x + 2 + a, y - 20 + c)], 3, 2.6, 2); l.ink(q, RED[1], LINE); l.put(edge(q, 1, 0), RED[2])
    return l.image()


def ring(colour, tilt, half):
    """Rope, whipped with cloth. `half` of it: -1 the far side, 1 the near one, so that a peg stands in it."""
    l = Layer(32, 20); cx, cy = 16, 10; a = math.radians(tilt)
    def at(x, y, rx, ry): u, v = (x + .5 - cx) * math.cos(a) + (y + .5 - cy) * math.sin(a), (y + .5 - cy) * math.cos(a) - (x + .5 - cx) * math.sin(a); return (u / rx) ** 2 + (v / ry) ** 2 < 1, v
    whole = {(x, y) for x in range(32) for y in range(20) if at(x, y, 12.4, 5.4)[0] and not at(x, y - .6, 8.8, 2.7)[0]}
    m = {q for q in whole if (at(*q, 1, 1)[1] >= 0) == (half > 0)}
    l.ink(whole, colour[1], LINE); l.tone(whole, colour, lambda x, y: 1.0 + (x - cx) / 15 + (.5 if at(x, y, 1, 1)[1] < 0 else -.3 + (y - cy) / 9) + (1.1 if int((math.atan2(y - cy, (x - cx) * .5) + 4) * 4) % 3 == 0 else 0), .1)
    l.put({q for q in edge(whole, 0, -1) & whole if q[0] < cx + 4}, colour[0])
    keep = m | {q for q in near(whole) if (at(*q, 1, 1)[1] >= 0) == (half > 0)}
    l.px = {q: c for q, c in l.px.items() if q in keep}; return l.image()


def runner(held):
    """The brass wheel on the cord, and its three threads: on the ring, or let go."""
    l = Layer(32, 32); x = 16
    for a, b in ((-11, 24), (11, 24), (0, 28)) if held else ((-2, 17), (2, 16)): l.put(stroke([(x, 5), (x + a, b)]), 'c08a58')
    w = oval(x, 4, 3.6, 3.6); l.ink(w, 'd9a23c', LINE); l.put(edge(w, -1, 0) | edge(w, 0, -1), 'ffe9a0'); l.put(oval(x, 4, 1, 1), '6a3a34'); return l.image()


def pieces():
    out = {'jory': ([dusk(jory(n, *q), .12) for q in (('side', 'wry'), ('up', 'set'), ('glad', 'smile')) for n in (0, 1, 2)], (0, 63)),
           'peg': ([peg()], (16, 41)), 'prize': ([prize()], (0, 0)), 'runner': ([runner(True), runner(False)], (16, 7))}
    for i, c in enumerate(RINGS):
        for name, half in (('far', -1), ('near', 1)): out['ring_%s_%d' % (name, i)] = ([ring(c, t, half) for t in (0, 14, -14)], (16, 10))
    return out


if __name__ == '__main__':
    folder = sys.argv[1] if len(sys.argv) > 1 else WORLD
    for name, lit in (('room', True), ('day', False)): room(True, lit).image().convert('RGB').save(os.path.join(folder, 'hands_rings_%s.png' % name), optimize=True)
    pack('hands_rings', pieces(), folder)
