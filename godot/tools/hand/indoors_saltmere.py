"""The insides of Saltmere: the foot of the light, the harbour house, the net-mender's and the house that was a boat.
Each room's walls and floor, and what stands in it, drawn for it alone (HOMES.md)."""
import numpy as np

import rooms
from furniture import *
from kit import ellipse, grow, move, noise, poly, rng, shift

B, G, W_ = 'gilt', 'stone', 'water'
SEA = {**K, 'n': C('water', 2), 'N': C('water', 3), 'M': C('water', 4), 'L': C('water', 5), 'x': C('tar', 2)}


def lit(c, mask, ramp, tone):
    """Where `mask` is, what shines at night, whatever it is by day."""
    t = np.clip(np.broadcast_to(np.asarray(tone), mask.shape).astype(int), 0, 5)
    c.glow = np.where(mask & c.a, np.vectorize(lambda k: C(ramp, k))(t), c.glow)


def grid(c):
    return np.mgrid[0:c.h, 0:c.w]


# ---- the foot of the light: a round room of whitewashed stone, a stair that goes up inside its wall

CX, CY, RX, RY, P = 168, 120, 137, 73, 2.3


def round_(xx, yy, by=0):
    return np.abs((xx + .5 - CX) / (RX + by)) ** P + np.abs((yy + .5 - CY) / (RY + by * .94)) ** P


def foot_of(x, by=0):
    """The row the back wall stands on, `x` along it."""
    u = np.clip(np.abs((np.asarray(x, float) + .5 - CX) / (RX + by)), 0, 1)
    return CY - (RY + by * .94) * (1 - u ** P) ** (1 / P)


def swept(m, up):
    out = m.copy()
    for i in range(1, up + 1):
        out[:-i] |= m[i:]
    return out


def edge_of(ids):
    """The first pixel of each stone on its right and lower sides: the joint."""
    j = np.zeros(ids.shape, bool)
    j[:, :-1] |= ids[:, :-1] != ids[:, 1:]
    j[:-1] |= ids[:-1] != ids[1:]
    return j


def tower():
    c = Cel(21 * 16, 13 * 16 + 16)
    yy, xx = grid(c)
    floor = round_(xx, yy) <= 1
    inner, outer = swept(floor, 32), swept(round_(xx, yy, 14) <= 1, 32)
    # the wall seen from above, as thick as a man is long: one ring of great blocks
    ring = outer & ~inner
    around = np.arctan2((yy - 104) / 104, (xx - CX) / 151)
    block = np.floor((around + np.pi) / (2 * np.pi) * 46 + .3)
    g = rng(3)
    tones = g.choice([3, 3, 4, 4, 4], 60)
    c.fill(ring, 'plaster', tones[np.clip(block, 0, 59).astype(int)])
    c.fill(ring & edge_of(block), 'plaster', 2)
    c.fill(ring & ~move(outer, 0, -2), 'plaster', 2); c.fill(ring & ~move(outer, -2, 0) & (xx > CX), 'plaster', 2)
    c.fill(ring & ~move(outer, 0, 1), 'plaster', 5)
    c.fill(ring & grow(inner), 'plaster', 5); c.fill(ring & grow(inner) & (yy > 150), 'plaster', 2)
    # its face: courses of limewashed stone, closer together where it turns away
    u = np.clip((xx + .5 - CX) / RX, -1, 1)
    along, foot = np.arcsin(u) * RX, foot_of(xx)
    face = inner & ~floor
    v = np.clip(np.round(yy - foot + 32), 0, 31).astype(int)
    course = v // 7
    stone = np.floor((along + course % 2 * 9 + 400) / 19) * 10 + course
    middle = np.sin(np.clip(((stone // 10 + .5) * 19 - 400 - course % 2 * 9) / RX, -1.57, 1.57))
    lightness = np.where(middle > .3, 4, np.where(middle < -.8, 2, 3))
    c.fill(face, 'plaster', lightness)
    faint = face & edge_of(stone) & (noise(c.h, c.w, 9, 5) > .42)
    c.shade(faint, -1)
    c.fill(face & (v < 2), 'plaster', np.where(u < -.5, 1, 2))
    # painted to the shoulder, as the men who come to inspect it like it, and the red the tower wears outside
    c.fill(face & (v >= 20), 'water', np.where(u < -.5, 1, 2)); c.shade(face & (v >= 20) & edge_of(stone) & (noise(c.h, c.w, 7, 8) > .5), -1)
    c.fill(face & (v >= 18) & (v < 20), 'red', np.where(u < -.5, 1, 2)); c.fill(face & (v == 20), 'water', 0)
    for k in range(8):                                                       # the Tuesdays, in pencil, by fives
        x, y = 156 + k % 2 * 10, 18 + k // 2 * 4
        for i in range(4 if k < 7 else 2):
            c.rect(x + i * 2, y, x + i * 2, y + 2, C('plaster', 1))
        if k < 7:
            c.line(x - 1, y + 2, x + 7, y, C('plaster', 1))
    c.fill(face & (v >= 29), 'tar', 1); c.fill(face & (v == 29), 'tar', 3)
    # its floor: slate in rings, worn pale where somebody has walked round the glass for nine years
    rho, th = round_(xx, yy) ** (1 / P), np.arctan2((yy + .5 - CY) / RY, (xx + .5 - CX) / RX)
    ids, g = np.zeros(floor.shape), rng(9)
    pick = np.full(4000, 3)
    for k, (r, n, worn_) in enumerate(((0, 1, [3]), (.46, 18, [3, 4, 4]), (.64, 24, [3, 3, 4, 2]), (.82, 30, [2, 3, 2, 2]))):
        ids = np.where(rho >= r, 1000 * k + np.floor((th + np.pi) / (2 * np.pi) * n + k * .37) % n, ids)
        pick[1000 * k:1000 * k + 1000] = g.choice(worn_, 1000)
    c.fill(floor, 'tar', pick[ids.astype(int)])
    j = floor & edge_of(ids)
    c.shade(j, -1); c.fill(j & edge_of(ids // 1000), 'tar', 1)
    rose(c, floor)
    c.shade(floor & ~move(floor, 0, 3), -1); c.shade(floor & ~move(floor, 5, 1) & (xx < CX), -1)
    stair(c)
    c.put(rooms.threshold('stone'), 10 * 16 - 9, 12 * 16 - 1)
    m = c.a
    c.c = np.where(m & ~move(m, 0, 1) | m & ~move(m, 0, -1) | m & ~move(m, 1, 0) | m & ~move(m, -1, 0), INK, c.c)
    return c, {'foot': [c.w // 2, c.h - 1], 'room': [21, 13], 'look': 'tower'}


def rose(c, floor):
    """The winds, laid in the slate in two stones and a thread of brass."""
    yy, xx = grid(c)
    k = RY / RX
    for r, code in ((60, C('tar', 1)), (58.4, C(B, 2)), (56.8, C('tar', 1))):
        e = ellipse(c.h, c.w, CX, CY, r, r * k)
        c.c = np.where(e & ~ellipse(c.h, c.w, CX, CY, r - 1.7, (r - 1.7) * k), code, c.c)
    for turn, long, wide in ((np.pi / 4, 47, 12), (0, 74, 14)):
        for i in range(4):
            a = turn + i * np.pi / 2
            tip = (CX + np.cos(a) * long, CY + np.sin(a) * long * k)
            for side, tone in ((-1, ('plaster', 3)), (1, ('slate', 1))):
                b = a + side * np.pi / 4
                m = poly(c.h, c.w, [(CX, CY), tip, (CX + np.cos(b) * wide, CY + np.sin(b) * wide * k)])
                c.fill(m & floor, *tone)


def stair(c):
    """Eight stone steps up along the wall and into it, whitewashed underneath. A rope to hold on to."""
    yy, xx = grid(c)
    n, rise = 8, 2.2
    a = np.linspace(.066, .285, n + 1) * np.pi                               # from the right hand wall to the back

    def at(k, inset, h):
        x = CX + (RX - inset) * abs(np.cos(a[k])) ** (2 / P)
        return x, CY - (RY - inset * .76) * abs(np.sin(a[k])) ** (2 / P) - h

    x0, y0 = at(n, 0, n * rise)                                              # the way in, dark, under its arch
    gx, gy = int(x0) - 7, int(y0) + 5
    mouth = (np.abs(xx - gx) <= 9) & (yy <= gy) & (yy >= gy - 18) & ~((yy < gy - 9) & (np.hypot(xx - gx, yy - gy + 9) > 9.6))
    rim = grow(grow(grow(mouth))) & ~mouth & (yy <= gy)
    c.fill(rim, 'stone', 3); c.fill(rim & (np.floor(np.arctan2(yy - gy + 9, xx - gx) * 3.2) % 2 == 0), 'stone', 4); c.fill(rim & grow(mouth), 'stone', 2)
    c.fill(mouth, 'ink', 0)
    for i in range(3):                                                       # and the steps one still sees in it
        c.fill(mouth & (yy > gy - 3 - i * 4) & (yy <= gy - i * 4) & (xx < gx + 7 - i * 4), 'stone', (2, 1, 0)[i])
    for k in range(n - 1, -1, -1):
        h = (k + 1) * rise
        o0, o1, i0, i1 = at(k, 0, h), at(k + 1, 0, h), at(k, 18, h), at(k + 1, 18, h)
        f0, f1 = at(k, 18, 0), at(k + 1, 18, 0)
        side = poly(c.h, c.w, [i0, i1, f1, f0])
        c.fill(side, 'plaster', 3); c.fill(side & (yy > (f0[1] + f1[1]) / 2 - 4), 'plaster', 2)
        c.fill(poly(c.h, c.w, [i0, i1, (i1[0], i1[1] + 2), (i0[0], i0[1] + 2)]), 'plaster', 2)
        l0, l1 = at(k, 0, h - rise - 1), at(k, 18, h - rise - 1)
        tread = poly(c.h, c.w, [o0, o1, i1, i0])
        c.fill(tread, 'stone', 3); c.fill(tread & (np.hypot(xx - (o0[0] + i1[0]) / 2, yy - (o0[1] + i1[1]) / 2) < 4.6), 'stone', 4)   # hollow where one puts one's foot
        c.fill(poly(c.h, c.w, [o0, i0, l1, l0]), 'stone', 1)                  # its riser
        c.line(*o0, *i0, C('stone', 5))
        c.line(*o0, *o1, C('stone', 1)); c.line(*i0, *i1, C('stone', 4))
        c.line(*f0, *f1, C('tar', 1))
    c.line(*at(0, 18, 0), *at(0, 18, rise), C('plaster', 1)); c.line(*at(n, 18, 0), *at(n, 18, n * rise), C('plaster', 1))
    for k in range(n):                                                       # the rope, from ring to ring
        p, q = at(k, 0, (k + 1) * rise + 11), at(k + 1, 0, (k + 2) * rise + 11)
        for by, t in ((0, 4), (1, 2)):
            c.line(p[0], p[1] + by, q[0], q[1] + by, C('hide', t))
        if k % 3 == 0:
            c.rect(int(p[0]) - 1, int(p[1]) - 1, int(p[0]) + 1, int(p[1]) + 1, C(B, 3)); c.dot(p[0] + 1, p[1] + 1, C(B, 1))


def lens(frame):
    """The spare glass of the great lamp, cut in rings, brass at its seams, on the clockwork that would turn it. A candle's in it at night."""
    c, yy, xx, cx, y1 = piece(3, 2, 48)
    cx = 24.5
    # what it stands on: a round step, an iron foot, the works
    step = ellipse(c.h, c.w, cx, 69, 23.6, 9.4)
    c.fill(step, G, 1); c.fill(move(step, 0, -1) & step, G, 2); c.fill(move(step, 0, -4), G, 3); c.fill(move(step, 0, -4) & ~move(step, 1, -3), G, 5)
    c.fill(ellipse(c.h, c.w, cx, 66, 17.5, 6.2), G, 2)
    for x, w in ((6, 3), (41, 3), (23, 4)):
        leg(c, x, 52, 67 + (w == 4) * 3, w, IRON, 2); c.rect(x - 1, 67 + (w == 4) * 3, x + w, 68 + (w == 4) * 3, C(IRON, 1))
    c.rect(13, 53, 36, 64, C(IRON, 1)); c.rect(13, 53, 13, 64, C(IRON, 3)); c.rect(36, 53, 36, 64, C(IRON, 0)); c.rect(14, 64, 35, 64, C(IRON, 0))
    for x, y, r, t in ((19, 58, 5, 2), (29, 57, 3.8, 3), (26, 62, 2.0, 2)):   # wheels
        e = np.hypot(xx - x, yy - y)
        teeth = (e <= r + .8) & (e > r - .4) & ((np.floor(np.arctan2(yy - y, xx - x) / np.pi * 5 + frame * .25) % 2) == 0)
        c.fill(((e <= r) | teeth) & (yy < 64), B, t); c.fill(e <= r - 1.4, B, t - 1); c.dot(x, y, C(B, 4))
    rod(c, [(36, 59), (43, 59), (43, 55)], .8, IRON, 4); c.rect(42, 51, 44, 54, C('madder', 3)); c.rect(42, 51, 42, 54, C('madder', 4))
    # the brass it is set in
    table = ellipse(c.h, c.w, cx, 48, 22, 4.4)
    c.fill(move(table, 0, 3), B, 0); c.fill(move(table, 0, 2), B, 1); c.fill(move(table, 0, 1), B, 2); c.fill(table, B, 3); c.fill(ellipse(c.h, c.w, cx - 9, 47.4, 9, 2), B, 4)
    # the glass: prisms above, prisms below, and between them the eyes of it, one that looks at you, one to each side
    mid = 27
    high = (yy - mid) / 20.5
    half = 12.5 + 8 * np.sqrt(np.clip(1 - high ** 2, 0, 1))
    glass = (np.abs(xx - cx) <= half) & (yy >= 7) & (yy <= 46)
    side = (xx - cx) / half
    up, low = yy < 20, yy > 34
    t = np.where(up, np.array([4, 3, 1])[(yy - 8) % 3], np.where(low, np.array([1, 4, 2])[(yy - 35) % 3], 3))
    belt = glass & ~up & ~low
    for k, w in ((0, .37), (-1, .24), (1, .24)):
        d = np.hypot((xx - cx - k * half * .64) / np.maximum(w * half, 1) * 7, yy - mid)
        t = np.where(belt & (np.abs(xx - cx - k * half * .64) <= w * half), np.where(d < 1.6, 5, np.array([4, 4, 2, 4, 1, 3, 2, 2, 2, 2])[np.clip(d.astype(int), 0, 9)]), t)
    t = t - (side > .62) + ((side > -.62) & (side < -.42)) * 1
    passing = np.abs((xx - cx) + (yy - mid) * .5 - (frame * 8 - 30)) < 2.2     # what light there is goes over it
    t = np.clip(t + passing * 2, 0, 5)
    c.fill(glass & (t <= 1), W_, np.where(side > .5, 1, 2)); c.fill(glass & (t == 2), W_, 3); c.fill(glass & (t == 3), W_, 4); c.fill(glass & (t == 4), W_, 5); c.fill(glass & (t >= 5), 'mist', 5)
    d = np.hypot(side * 1.02, high * 1.05)
    beat = (.0, .03, .05, .02, -.01, .02, .04, .01)[frame % 8]
    for r, ramp, tone in ((9, 'ember', 4), (.96 + beat, 'flame', 1), (.72 + beat, 'flame', 2), (.46 + beat, 'flame', 3), (.2 + beat, 'flame', 4)):
        lit(c, glass & (d < r), ramp, tone)
    c.glow = np.where(glass & (t <= 1) & (c.glow >= 0), shift(c.glow, -1), c.glow)
    for k in (-.37, .37, -.87, .87):                                          # the seams
        c.fill(glass & (np.abs((xx - cx) - k * half) < .55), B, 3 if k < 0 else 2)
    c.fill(glass & ~move(glass, 1, 0), B, 4); c.fill(glass & ~move(glass, -1, 0), B, 1)
    for y in (20, 34):
        c.fill(glass & (yy == y), B, 2); c.fill(glass & (yy == y) & (side < 0), B, 3)
    cap = ellipse(c.h, c.w, cx, 8, 14, 5) & (yy <= 9)
    c.fill(cap, B, 2); c.fill(cap & (side < .1), B, 3); c.fill(cap & (xx < 19) & (yy < 8), B, 4); c.rect(11, 9, 38, 9, C(B, 1))
    c.rect(23, 1, 26, 3, C(B, 3)); c.dot(23, 1, C(B, 4)); c.rect(26, 2, 26, 3, C(B, 1))
    return c


def window_sea(frame, right=False):
    """A deep embrasure, a round-headed light, and the sea in it. At night something pale goes over the water and is gone."""
    c = Cel(34, 34)
    yy, xx = grid(c)
    arch = lambda x0, x1, y0, y1: (xx >= x0) & (xx <= x1) & (yy <= y1) & (np.hypot((xx - (x0 + x1) / 2) / ((x1 - x0) / 2 + .5), np.minimum(0, yy - y0 - (x1 - x0) / 2) / ((x1 - x0) / 2 + .5)) <= 1)
    deep = arch(3, 30, 1, 25)
    c.fill(grow(deep) & ~deep, 'plaster', 2); c.fill(deep, 'plaster', 2); c.fill(deep & (xx > 20), 'plaster', 4); c.fill(deep & (yy < 6) & (xx < 24), 'plaster', 1)
    c.fill(deep & (xx < 7), 'plaster', 1)
    glass = arch(8, 25, 4, 22)
    c.fill(grow(glass) & ~glass, OAK, 2); c.fill(glass, 'blue', 4)
    sky = noise(c.h, c.w, 7, 4 + right, 3)
    c.fill(glass & (yy < 10), 'blue', 3); c.fill(glass & (sky > .55) & (yy < 13), 'snow', 4)
    sea = glass & (yy >= 14)
    c.fill(sea, W_, 3); c.fill(sea & (yy == 14), W_, 4); c.fill(sea & (yy >= 19), W_, 2)
    for y, a in ((16, 0), (18, 5), (20, 2), (21, 9)):
        for x in range(8 + (a + frame // 2) % 7, 26, 7):
            c.rect(x, y, x + 1 + a % 2, y, C(W_, 4)) if x < 24 else None
    if right:
        c.map(12, 9, ['..e..', '.ee..', '.eee.', 'aaaaa', '.aaa.'], {'e': C('ivory', 4), 'a': C('madder', 2)})
    else:
        c.map(19, 7, ['w..w', '.ww.'], {'w': C('plaster', 5)}); c.map(13, 9, ['w.w', '.w.'], {'w': C('plaster', 5)})
    # the same by night: a dark sea, a moon's worth of light on it, and the pale bar that crosses
    for m, ramp, tone in ((glass, 'glacier', 1), (sea, 'water', 0), (sea & (yy == 14), 'water', 2)):
        lit(c, m, ramp, tone)
    for x, y in ((11, 8), (21, 7), (16, 6), (23, 11)):
        c.glow[y, x] = C('mist', 3)
    at = frame * 3 - 12 + (6 if right else 0)
    far = np.abs(xx - at) - (yy - 14) * .45 + (yy % 2) * 1.6                    # it lies on the swell, broader as it comes near
    lit(c, glass & (yy == 13) & (far < 8), 'glacier', 2)
    lit(c, sea & (far < 5), 'water', 2); lit(c, sea & (far < 2.6), 'water', 4); lit(c, sea & (far < .8), 'mist', 4)
    c.fill(glass & (xx == 17), OAK, 2); c.fill(glass & (xx == 16), OAK, 3); c.fill(glass & (yy == 13), OAK, 3)
    c.rect(1, 25, 32, 27, C('stone', 4)); c.rect(1, 25, 32, 25, C('stone', 5)); c.rect(1, 28, 32, 28, C('stone', 2)); c.rect(3, 26, 6, 26, C('stone', 3))
    if right:                                                                 # on its sill
        c.map(24, 20, ['.bb.', 'b99b', '.bb.', '.dd.', 'bccb'], K)
    else:
        c.map(4, 20, ['..N..', '.NLN.', '.MNn.', '..n..'], SEA); c.map(25, 21, ['.rr.', 'rssq', 'rrqq', '.qq.'], K)
    return c


def stove_light(frame):
    """A round iron stove no bigger than a man's trunk, its pipe out through the wall; the kettle is always about to say something."""
    c, yy, xx, cx, y1 = piece(1, 1, 40, 2)
    c.rect(8, 6, 12, 32, C(IRON, 2)); c.rect(8, 6, 8, 32, C(IRON, 4)); c.rect(12, 6, 12, 32, C(IRON, 0))
    c.rect(5, 3, 12, 7, C(IRON, 2)); c.rect(5, 3, 12, 3, C(IRON, 4)); c.rect(5, 7, 8, 7, C(IRON, 0))
    for y in (13, 24):
        c.rect(7, y, 13, y + 1, C(IRON, 3)); c.rect(7, y + 1, 13, y + 1, C(IRON, 1)); c.dot(7, y, C(IRON, 4))
    ball(c, 10.5, 43, 8.2, 9.4, IRON, (4, 3, 2, 1), within=yy < 52)
    c.rect(2, 33, 19, 35, C(IRON, 3)); c.rect(2, 33, 19, 33, C(IRON, 4)); c.rect(2, 35, 19, 35, C(IRON, 0))
    c.rect(4, 51, 17, 52, C(IRON, 1)); c.rect(4, 51, 17, 51, C(IRON, 3))
    for x in (4, 15):
        c.rect(x, 52, x + 2, y1, C(IRON, 1)); c.dot(x, y1, C(IRON, 3))
    door = (xx >= 6) & (xx <= 14) & (yy >= 39) & (yy <= 46)
    c.fill(grow(door), IRON, 1); c.fill(door, 'ink', 0)
    coals(c, 6, 14, 43, 46, frame, 4, 1.2); fire(c, 10, 45, frame, .42)
    for x in (8, 11):
        c.rect(x, 39, x, 46, C(IRON, 1))
    c.rect(6, 48, 14, 48, C(IRON, 0)); c.map(15, 41, ['8', '7'], K)
    lay(c, lambda n: n.map(7, 25, ['....77...', '...7..7..', '..9888...', '.9888887.', '988888877', '988888776', '.8877776.'], K), line=(IRON, 0))
    return c


def bed_bunk():
    """A ship's bunk built into the turn of the wall, a ledge behind it for what one wants within reach."""
    c, yy, xx, cx, y1 = piece(2, 2, 16, 6)
    wall = foot_turn(yy)
    body = (xx >= wall) & (xx <= 41) & (yy >= 2) & (yy <= y1)
    c.fill(body, OAK, 2)
    ledge = body & (xx < 24) & (yy < y1 - 13)
    c.fill(ledge, OAK, 3); c.fill(ledge & (xx < wall + 1.2), OAK, 4); c.shade(ledge & (noise(c.h, c.w, 9, 3, .3) > .62), -1)
    c.fill(body & (xx < 24) & (yy >= y1 - 13), OAK, 1)                         # its front, curved cupboards
    c.fill(body & (xx < 24) & (yy == y1 - 13), OAK, 4); c.fill(body & (xx < 24) & (yy == y1 - 12), OAK, 0); c.fill(body & (xx < 24) & (yy >= y1), OAK, 0)
    for x in (12,):
        c.rect(x, y1 - 11, x, y1 - 1, C(OAK, 0))
    c.rect(9, y1 - 7, 10, y1 - 6, C(B, 3)); c.rect(14, y1 - 7, 15, y1 - 6, C(B, 3))
    slats(c, 24, 4, 40, 14, 12, OAK, 2, (4, 6)); c.rect(23, 2, 41, 4, C(OAK, 3)); c.rect(23, 2, 41, 2, C(OAK, 4)); c.rect(24, 5, 40, 5, C(OAK, 0))
    c.map(28, 7, ['..3...3..', '.3.333.3.', '3..333..3', '.3.333.3.', '..3...3..'], {'3': C(OAK, 4)})
    c.rect(25, 13, 39, y1 - 4, C(OAK, 0))
    pillow(c, 26, 14, 38, 19)
    c.rect(25, 20, 39, 23, C('plaster', 3)); c.rect(25, 20, 33, 20, C('plaster', 4)); c.rect(25, 23, 39, 23, C('ivory', 1))
    blanket(c, 25, 24, 39, y1 - 7, 'red', 1, 5, 3, ('plaster', 3))
    c.rect(23, 6, 24, y1, C(OAK, 3)); c.rect(24, 6, 24, y1, C(OAK, 1)); c.rect(40, 6, 41, y1, C(OAK, 2)); c.rect(40, 6, 40, y1, C(OAK, 3)); c.rect(41, 6, 41, y1, C(OAK, 1))
    c.rect(23, y1 - 8, 41, y1 - 1, C(OAK, 2)); c.rect(23, y1 - 8, 41, y1 - 8, C(OAK, 4)); c.rect(23, y1 - 7, 41, y1 - 7, C(OAK, 3)); c.rect(25, y1 - 5, 39, y1 - 1, C(OAK, 1)); c.rect(25, y1 - 5, 39, y1 - 5, C(OAK, 0)); c.rect(31, y1 - 4, 33, y1 - 3, C(B, 3)); c.rect(23, y1, 41, y1, C(OAK, 0))
    lay(c, lambda n: books_row(n), line=(OAK, 0))
    lay(c, lambda n: n.map(8, 25, TANKARD, K), line=(OAK, 0))
    f = candle(c, 17, 27, 4)
    c.map(15, 27, ['87776', '.666.'], K)
    return stand(c, 3, 2, flame=f)


def foot_turn(yy):
    """The left edge of the bunk, against the wall's turn (its picture's corner is at 35, 64 of the room)."""
    y = (yy + 64 + 16 + .5 - CY) / RY
    return CX - RX * (1 - np.clip(np.abs(y), 0, 1) ** P) ** (1 / P) - 35 + 1


def books_row(n):
    for i, (x, h, ramp, t) in enumerate(((13, 7, 'wine', 2), (16, 9, 'slate', 2), (19, 8, 'moss', 2))):
        n.rect(x, 19 - h, x + 2, 19, C(ramp, t)); n.rect(x, 19 - h, x, 19, C(ramp, t + 1)); n.rect(x + 2, 19 - h, x + 2, 19, C(ramp, t - 1)); n.rect(x, 21 - h, x + 2, 21 - h, C(B, 2))


def can(k):
    """The oil for the lamp, by size. The last of them is the teapot."""
    w, h, ramp, t = ((7, 21, 'tar', 3), (6, 17, 'copper', 2), (5, 14, 'tar', 2), (5, 10, 'blue', 1))[k]
    c, yy, xx, cx, y1 = piece(1, 1, 10)
    y0 = y1 - h
    shoulder = 4
    body = (np.abs(xx - 8.5) <= w - np.clip(shoulder - (yy - y0), 0, 9) * (w - 2) / shoulder) & (yy >= y0) & (yy <= y1)
    if k == 3:
        body = ellipse(c.h, c.w, 8.5, y1 - 4, 5.6, 4.6)
    c.fill(body, ramp, t); c.fill(body & (xx < 8.5 - w * .35), ramp, t + 1); c.fill(body & (xx > 8.5 + w * .4), ramp, t - 1); c.fill(body & (yy >= y1), ramp, max(0, t - 2))
    c.fill(body & (np.abs(xx - (8.5 - w * .5)) < .8) & (yy > y0 + 5) & (yy < y1 - 3), ramp, t + 2)
    if k == 3:
        c.rect(6, y1 - 9, 11, y1 - 9, C('blue', 3)); c.rect(8, y1 - 11, 9, y1 - 10, C('blue', 2)); c.map(12, y1 - 8, ['..2', '.22', '22.', '2..'], {'2': C('blue', 2)}); c.map(0, y1 - 8, ['.33', '3..', '3..', '.33'], {'3': C('blue', 2)})
        c.map(6, y1 - 5, ['.w..w', 'www..'], {'w': C('blue', 4)})
        return stand(c, 1, 1)
    c.fill(body & (yy >= y1 - h // 2) & (yy <= y1 - h // 2 + 2 - (k > 1)), 'red' if k != 1 else B, 2)
    c.rect(7, y0 - 2, 10, y0 - 1, C(B, 3)); c.rect(9, y0 - 2, 10, y0 - 1, C(B, 1))
    if k == 0:
        c.map(3, y0 - 4, ['..bbbbbbb..', '.b.......b.', 'b.........b', 'b.........b'], K)
    elif k == 1:
        rod(c, [(12, y0 + 4), (15, y0 - 1), (16, y0 - 1)], .7, ramp, 3); c.map(1, y0 + 4, ['.3', '3.', '3.', '3.', '.3'], {'3': C(ramp, 2)})
    else:
        c.map(4, y0 - 4, ['.bbbbbb.', 'b......b', 'b......b'], K)
    return stand(c, 1, 1)


def desk_log(frame):
    """A slope to write standing up; the book of the light, a line an evening."""
    c, yy, xx, cx, y1 = piece(2, 1, 12)
    for x in (4, 27):
        leg(c, x, 15, y1, 3, OAK, 2)
    c.rect(6, y1 - 4, 28, y1 - 3, C(OAK, 1)); c.rect(6, y1 - 4, 28, y1 - 4, C(OAK, 3))
    c.rect(3, 15, 30, 19, C(OAK, 2)); c.rect(3, 19, 30, 19, C(OAK, 0)); c.rect(3, 15, 3, 19, C(OAK, 3)); c.rect(14, 17, 19, 17, C(B, 2))
    slope = (yy >= 3) & (yy <= 14) & (xx >= 2 + (14 - yy) * .18) & (xx <= 31 - (14 - yy) * .18)
    c.fill(slope, OAK, 3); c.fill(slope & (yy == 3), OAK, 4); c.fill(slope & (yy == 14), OAK, 4); c.shade(slope & (noise(c.h, c.w, 8, 6, .3) > .62), -1); c.rect(2, 15, 31, 15, C(OAK, 1))
    page = (yy >= 4) & (yy <= 12) & (xx >= 6) & (xx <= 23)
    c.fill(grow(page) & slope, 'wine', 1); c.fill(page, 'ivory', 4); c.fill(page & (np.abs(xx - 14.5) < 1), 'ivory', 2); c.fill(page & (xx > 20), 'ivory', 3)
    for y in (6, 8, 10):                                                       # one line, the same length each time
        c.rect(8, y, 11, y, C('tar', 2)); c.rect(17, y, 20, y, C('tar', 2)) if y < 10 else None
    c.dot(12, 10, C('tar', 2)); c.rect(24, 12, 25, 12, C('ivory', 3))
    c.map(25, 8, ['.bb.', 'bddb', 'bccb'], K); c.line(27, 7, 29, 2, C('ivory', 4)); c.dot(29, 1, C('ivory', 2)); c.dot(28, 4, C('ivory', 2))
    f = candle(c, 3, 9, 4, frame); c.map(2, 9, ['8876', '.66.'], K)
    return c, f


def table_two():
    """Laid for two. It has been, every day."""
    c, yy, xx, cx, y1 = piece(2, 1, 12)
    rod(c, [(16.5, 14), (16.5, y1 - 3)], 1.8, T, 2)
    for x in (7, 26):
        c.line(16, y1 - 4, x, y1 - 1, C(T, 1)); c.rect(min(x, x + 1) - 1, y1 - 1, x + 1, y1, C(T, 1)); c.line(16, y1 - 5, x, y1 - 2, C(T, 3))
    c.rect(15, y1 - 1, 18, y1, C(T, 1))
    t = ellipse(c.h, c.w, 16.5, 9, 15.4, 7)
    c.fill(move(t, 0, 3), T, 0); c.fill(move(t, 0, 2), T, 1); c.fill(move(t, 0, 1), T, 2); c.fill(t, T, 3); c.fill(t & ~move(t, 1, 1), T, 5)
    for y in (6, 9, 12):
        c.fill(t & (yy == y) & (noise(c.h, c.w, 5, y) > .35), T, 2)
    cup = ['.www.', 'wbbbw', 'wwwvx', '.wvx.']
    lay(c, lambda n: n.map(5, 7, cup, {'w': C('plaster', 3), 'v': C('plaster', 2), 'x': C('plaster', 1), 'b': C('umber', 1)}), line=(T, 1)); c.dot(5, 8, C(T, 2))
    lay(c, lambda n: n.map(23, 7, cup, {'w': C('plaster', 5), 'v': C('plaster', 4), 'x': C('plaster', 2), 'b': C('plaster', 3)}), line=(T, 1))
    lay(c, lambda n: n.map(13, 5, ['...4....', '..4444..', '.344433.', '34443332', '.233322.'], {q: C('blue', int(q) - 1) for q in '234'}), line=(T, 1))   # the day's pot, under its cosy
    c.map(14, 6, ['r..r', '.rr.'], {'r': C('red', 3)})
    c.map(17, 12, ['4333.', '32222'], CRUST)
    return stand(c, 2, 1)


def bell_rope(frame):
    """Twice for boats. Once for tea."""
    c = Cel(18, 34)
    c.rect(2, 1, 15, 2, C(IRON, 3)); c.rect(2, 2, 15, 2, C(IRON, 1)); c.rect(8, 2, 9, 4, C(IRON, 2))
    sway = (0, 0, 1, 1, 0, 0, -1, -1)[frame % 8]
    for y in range(13, 29):
        x = 8 + round(sway * (y - 14) / 14)
        c.rect(x, y, x + 1, y, C('hide', 4 if (y // 2) % 2 else 3)); c.dot(x + 1, y, C('hide', 2 if (y // 2) % 2 else 3))
    c.map(3, 4, ['....99....', '...9987...', '..998877..', '..998876..', '..998876..', '.99888766.', '9988887776', '8777777666'], K)
    x = 7 + sway
    c.map(x, 26, ['.33.', '3443', '4332', '.32.', '3.23', '3.2.'], {q: C('hide', int(q)) for q in '234'}); c.rect(x, 25, x + 3, 25, C('red', 2))
    return c


def letter_relief():
    """"Your relief arrives on Tuesday." Somebody has kept count of the Tuesdays since, in pencil, on the wall beside it."""
    c = Cel(18, 34)
    c.rect(2, 3, 13, 23, C('ivory', 3)); c.rect(2, 3, 13, 3, C('ivory', 4)); c.rect(2, 3, 2, 23, C('ivory', 4)); c.rect(13, 4, 13, 23, C('hide', 4)); c.rect(3, 23, 13, 23, C('hide', 3)); c.rect(2, 13, 13, 13, C('hide', 4))
    for y, w in ((6, 6), (8, 7), (10, 6), (15, 7), (17, 4)):
        c.rect(4, y, 4 + w, y, C('tar', 2))
    c.rect(8, 19, 11, 21, C('red', 2)); c.dot(8, 19, C('red', 3)); c.dot(11, 21, C('red', 1)); c.rect(7, 2, 8, 4, C(B, 3)); c.dot(8, 4, C(B, 1)); c.dot(13, 23, -1)
    return c


def chest_sea():
    """Blue once; rope for handles; a boat somebody carved on its front to pass a crossing."""
    c, yy, xx, cx, y1 = piece(2, 1, 2)
    c.rect(3, 2, 30, 7, C('slate', 2)); c.rect(3, 2, 30, 2, C('slate', 4)); c.rect(3, 3, 30, 3, C('slate', 3)); worn(c, 3, 30, 2, 5)
    c.rect(4, 8, 29, y1, C('slate', 1)); c.rect(4, 8, 29, 8, C('slate', 0)); c.rect(4, 9, 4, y1, C('slate', 2)); c.rect(4, y1, 29, y1, C('slate', 0))
    for x in (7, 24):
        c.rect(x, 2, x + 2, y1, C(IRON, 2)); c.rect(x, 2, x, y1, C(IRON, 4))
    c.map(13, 10, ['...4...', '..444..', '...4...', '3333333', '.33333.'], {'4': C('slate', 4), '3': C('slate', 3)})
    c.rect(15, 6, 18, 9, C(B, 2)); c.rect(15, 6, 18, 6, C(B, 4)); c.dot(16, 8, INK)
    for x in (1, 30):
        c.map(x, 10, ['.3', '3.', '3.', '.3'] if x == 1 else ['3.', '.3', '.3', '3.'], {'3': C('hide', 3)})
    return stand(c, 2, 1)


def rope_coil():
    """Forty fathoms, coiled by somebody with time."""
    c, yy, xx, cx, y1 = piece(1, 1, 4, 2)
    for i, y in enumerate((13, 10, 7)):
        e = ellipse(c.h, c.w, 10.5, y, 9 - i * .4, 4.8)
        c.fill(move(e, 0, 2), 'hide', 1); c.fill(e, 'hide', 3); c.fill(e & (((xx + yy * 2 + i) % 4) == 0), 'hide', 2); c.fill(e & ~move(e, 1, 1), 'hide', 4)
    c.fill(ellipse(c.h, c.w, 10.5, 7, 5, 2.4), 'ink', 0); c.fill(ellipse(c.h, c.w, 10.5, 7.8, 4, 1.4), 'hide', 0)
    rod(c, [(15, 7), (18, 11), (17, 17)], 1, 'hide', 3)
    return stand(c, 1, 1)


def lighthouse():
    glass = [lens(i) for i in range(8)]
    logs = [desk_log(i) for i in range(4)]
    out = {'lens': stand(glass, 3, 2, flame=[24, 27], reach=96, fps=3), 'bed_bunk': bed_bunk(), 'stove_light': stand([stove_light(i) for i in range(6)], 1, 1, flame=[10, 43], burns='hearth'),
           'desk_log': stand([c for c, _ in logs], 2, 1, flame=logs[0][1]), 'table_two': table_two(), 'chest_sea': chest_sea(), 'rope_coil': rope_coil(),
           'bell_rope': hang([bell_rope(i) for i in range(8)], 1, fps=2), 'letter_relief': hang(letter_relief(), 1)}
    out.update({'can_%d' % (k + 1): can(k) for k in range(4)})
    for name, right in (('window_sea', False), ('window_sea_2', True)):
        out[name] = hang([window_sea(i, right) for i in range(16)], 2, fps=3)
        out[name][1]['panes'] = [10, 6, 18, 19]
    covers = bedclothes(bed_bunk, 27, 41, 23, 41, ('plaster', 3))
    covers[1]['chin'] = [34, 23]
    out['covers_bunk'] = covers
    return out


def everything():
    return {'light': tower(), **lighthouse()}


if __name__ == '__main__':
    pack('indoors_saltmere', everything())
