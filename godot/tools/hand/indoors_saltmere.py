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


# ---- the harbour house: a deck for a floor, everything at right angles, everything entered


def rope_rail(c, y):
    """A rope along the wall, where another house has a moulding."""
    for x in range(c.w):
        k = (x + 2 * 0) % 5
        c.dot(x, y, C('hide', (5, 4, 4, 3, 2)[k])); c.dot(x, y + 1, C('hide', (4, 4, 3, 2, 2)[k])); c.dot(x, y + 2, C('hide', (3, 2, 1, 1, 2)[k]))


def matchboard(c, y0, y1, ramp, t, seed, wide=7):
    """Narrow boards standing side by side, painted, the paint thick in the joints."""
    g = rng(seed)
    for x in range(0, c.w, wide):
        k = t - (g.random() < .3)
        c.rect(x, y0, x + wide - 1, y1, C(ramp, k)); c.rect(x, y0, x, y1, C(ramp, k + 1)); c.rect(x + wide - 1, y0, x + wide - 1, y1, C(ramp, k - 1))


def harbour_wall(c):
    matchboard(c, 0, 18, 'plaster', 3, 5, 8)
    rooms.plate(c, 7, OAK, 2)
    matchboard(c, 20, 31, 'woad', 1, 9, 8)
    rope_rail(c, 17)
    c.rect(0, 20, c.w - 1, 20, C('woad', 0)); c.rect(0, 29, c.w - 1, 29, C(OAK, 3)); c.rect(0, 30, c.w - 1, 31, C(OAK, 1))


def deck(c, worn_, base='canvas', seed=4):
    """Narrow planks from the door to the back, scrubbed pale, their seams payed with tar; a broad dark one goes round the edge."""
    yy, xx = grid(c)
    g = rng(seed)
    for i, x in enumerate(range(0, c.w, 8)):
        k = 3 + (g.random() < .28) - (g.random() < .12)
        c.rect(x, 0, x + 6, c.h - 1, C(base, k)); c.rect(x, 0, x, c.h - 1, C(base, k + 1)); c.rect(x + 7, 0, x + 7, c.h - 1, C(base, 1))
        for y in range(int(g.integers(6, 60)), c.h, int(g.integers(52, 84))):      # where two lengths meet, a peg on each side
            c.rect(x, y, x + 6, y, C(base, 1)); c.dot(x + 3, y - 3, C(base, 2)); c.dot(x + 3, y + 3, C(base, 2))
        a = int(g.integers(0, max(1, c.h - 30))); c.rect(x + 2 + i % 3, a, x + 2 + i % 3, a + int(g.integers(8, 26)), C(base, k - 1))
    c.shade((worn_ > .86) & (xx % 8 < 7) & (xx % 8 > 0), 1)
    rim = (xx < 9) | (xx >= c.w - 9) | (yy < 7) | (yy >= c.h - 8)
    c.fill(rim, OAK, 3); c.fill(rim & ((xx < 1) | (yy < 1)), OAK, 2)
    c.fill(rim & ((xx == 8) | (xx == c.w - 9)) & (yy >= 6) & (yy <= c.h - 8), OAK, 1); c.fill(((yy == 6) | (yy == c.h - 8)) & (xx >= 8) & (xx <= c.w - 9), OAK, 1)
    for x in range(20, c.w - 10, 44):
        c.dot(x, 3, C(B, 2)); c.dot(x, c.h - 4, C(B, 2))


def window_harbour(frame):
    """Three lights on the harbour: masts, the jetty, and over the water a small blue house."""
    c = Cel(50, 34)
    yy, xx = grid(c)
    c.rect(1, 1, 48, 25, C('woad', 3)); c.rect(1, 1, 48, 1, C('woad', 4)); c.rect(48, 2, 48, 25, C('woad', 1)); c.rect(1, 25, 48, 25, C('woad', 1))
    glass = (yy >= 4) & (yy <= 22) & (xx >= 4) & (xx <= 45)
    c.fill(glass, 'blue', 4); c.fill(glass & (yy < 8), 'blue', 3); c.fill(glass & (np.hypot((xx - 30) / 9, (yy - 10) / 2.4) < 1), 'snow', 4)
    sea = glass & (yy >= 15)
    c.fill(sea, W_, 3); c.fill(sea & (yy == 15), W_, 4); c.fill(sea & (yy > 19), W_, 2)
    for x, y in ((21, 17), (28, 18), (38, 17), (10, 20), (24, 21), (41, 20)):
        a = x + (frame // 2 + y) % 3
        c.rect(a, y, a + 2, y, C(W_, 4))
    c.map(5, 9, ['..kkkkk..', '.kkkkkkk.', 'ccccccccc', '.bbbaabb.', '.b9baabb.', '.bbbaabb.', '333333333'], {'k': C('weed', 2), 'c': C('weed', 1), 'b': C('slate', 2), 'a': C('madder', 3), '9': (C('ivory', 4), C('flame', 3)), '3': C('timber', 1)})
    for x, h, tilt in ((22, 11, 1), (33, 13, 0), (41, 9, -1)):                    # masts, nodding
        lean = tilt if frame % 8 < 4 else 0
        c.line(x + lean, 16 - h + 3, x, 16, C('timber', 2)); c.rect(x - 4, 16, x + 4, 16, C('timber', 3)); c.rect(x - 3, 17, x + 3, 17, C('madder' if x == 33 else 'slate', 2))
    c.map(34, 7, ['r...', 'rr..', 'rrr.', 'rrrr', 'rrrr'], {'r': C('madder', 3)})
    lit(c, glass, 'glacier', 1); lit(c, sea, 'water', 0); lit(c, sea & (yy == 15), 'water', 1)
    for x in (22, 33, 41):
        c.glow[16, x - 4:x + 5] = C('water', 1)
    c.glow[13, 7] = C('flame', 3); c.glow[12, 7] = C('flame', 2); c.glow[17 + frame // 4 % 2, 6:9] = C('flame', 1)
    for x, y in ((15, 6), (27, 8), (38, 5), (44, 9), (30, 5)):
        c.glow[y, x] = C('mist', 3)
    c.glow[12, 41] = C('flame', 3); c.glow[17, 41] = C('flame', 1)
    for x in (17, 18, 31, 32):
        c.fill(glass & (xx == x), 'woad', 3 if x in (17, 31) else 2)
    c.rect(0, 24, 49, 26, C('woad', 3)); c.rect(0, 24, 49, 24, C('woad', 4)); c.rect(0, 27, 49, 27, C('woad', 0))
    c.map(20, 19, ['.99..', '9..9.', '9987.', '.87..', '8877.'], K); c.map(36, 21, ['.qr.', 'qrrs', 'qqrr'], K)
    return c


KEY_ = ['.98.', '9..8', '.98.', '.9..', '.98.', '.9..', '.98.']


def keys_boats():
    """A hook for every boat. Somebody has painted a line of water across the board, and hangs each key on its right side."""
    c = Cel(50, 34)
    yy, xx = grid(c)
    c.rect(1, 2, 48, 28, C(OAK, 2)); c.rect(1, 2, 48, 2, C(OAK, 4)); c.rect(1, 2, 1, 28, C(OAK, 3)); c.rect(1, 28, 48, 28, C(OAK, 0)); c.rect(48, 3, 48, 28, C(OAK, 1))
    c.rect(3, 4, 46, 26, C('ivory', 3)); c.rect(3, 4, 46, 4, C('ivory', 1))
    wave = 14.5 + np.where(xx % 6 < 3, 0, 1)
    low = (yy >= wave) & (yy <= 26) & (xx >= 3) & (xx <= 46)
    c.fill(low, W_, 2); c.fill(low & (yy > 21), W_, 1); c.fill(low & (yy <= wave + .6), W_, 4)
    dull = {'9': C('silver', 2), '8': C('silver', 0)}
    tags = ('red', 'blue', 'amber', 'moss', 'plaster', 'madder', 'slate')
    for k in range(7):
        x = 4 + k * 6
        if k not in (2, 5):
            c.map(x, 5, KEY_, K); c.rect(x + 2, 11, x + 3, 12, C(tags[k], 2))
        c.dot(x + 1, 5, C(IRON, 1))
        if k != 4:
            c.map(x, 17, KEY_, dull)
        c.dot(x + 1, 17, C(IRON, 0))
    c.map(33, 24, ['.w.w'], {'w': C(W_, 4)}); c.map(28, 19, ['.ww.w', 'wwwww', '.ww.w'], {'w': C(W_, 3)})
    return c


def tide_dial():
    """Brass, for the water's hours; it is right twice a day, which is as often as the sea comes."""
    c = Cel(34, 34)
    yy, xx = grid(c)
    d = np.hypot(xx - 14.5, yy - 14.5)
    c.fill(d <= 13, B, 2); c.fill((d <= 13) & (xx + yy < 25), B, 3); c.fill((d <= 13) & (xx + yy > 36), B, 1); c.fill(d <= 10.6, 'ivory', 3); c.fill((d <= 10.6) & (d > 9.6) & (xx + yy < 28), 'ivory', 1)
    c.fill((d <= 9) & (yy > 16 + (xx % 5 < 2)), W_, 3); c.fill((d <= 9) & (yy > 20), W_, 2)
    for a in range(12):
        x, y = 14.5 + np.cos(a * np.pi / 6) * 8.4, 14.5 + np.sin(a * np.pi / 6) * 8.4
        c.dot(round(x), round(y), C(IRON, 1))
    c.line(14, 14, 9, 9, C(IRON, 1)); c.line(14, 14, 19, 11, C('red', 2)); c.rect(14, 14, 15, 15, C(B, 4))
    c.map(12, 4, ['.ss.', 'ssr.', '.sr.'], K)
    c.rect(22, 17, 32, 29, C('ivory', 4)); c.rect(22, 29, 32, 29, C('hide', 3)); c.rect(32, 18, 32, 29, C('hide', 4)); c.rect(24, 20, 30, 20, C('tar', 2)); c.rect(24, 22, 29, 22, C('tar', 2)); c.rect(24, 25, 30, 25, C('silver', 1)); c.rect(24, 27, 27, 27, C('silver', 1)); c.rect(26, 16, 27, 18, C('red', 2))
    return c


def desk_harbour(frame):
    """Green leather, a brass balance with a herring on it, and the book of everything that has come over the jetty."""
    c, yy, xx, cx, y1 = piece(4, 2, 14)
    c.rect(4, 32, 61, y1, C(OAK, 0))
    for a, b in ((3, 22), (43, 62)):
        c.rect(a, 32, b, y1, C(OAK, 2)); c.rect(a, 32, a, y1, C(OAK, 3)); c.rect(b, 32, b, y1, C(OAK, 1)); c.rect(a, y1, b, y1, C(OAK, 0))
        for y in (34, 40):
            panel(c, a + 2, y, b - 2, y + 4, OAK, 2); c.rect((a + b) // 2 - 1, y + 2, (a + b) // 2 + 1, y + 2, C(B, 3))
    c.rect(23, 33, 42, 36, C(OAK, 1))
    top(c, 2, 12, 63, 28, 31, 3, OAK, 3)
    c.rect(5, 14, 60, 26, C('tide', 2)); c.rect(5, 14, 60, 14, C('tide', 1)); c.rect(5, 14, 5, 26, C('tide', 1)); c.rect(6, 15, 59, 15, C(B, 2)); c.rect(6, 25, 59, 25, C(B, 2)); c.rect(6, 15, 6, 25, C(B, 2)); c.rect(59, 15, 59, 25, C(B, 2))
    book = (xx >= 22) & (xx <= 44) & (yy >= 14) & (yy <= 25)                     # the ledger
    c.fill(book, 'madder', 1); page = (xx >= 23) & (xx <= 43) & (yy >= 13) & (yy <= 24)
    c.fill(page, 'ivory', 4); c.fill(page & (xx == 33), 'ivory', 1); c.fill(page & (np.abs(xx - 33) == 1), 'ivory', 2); c.fill(page & (xx > 41), 'ivory', 3); c.fill(page & (yy == 24), 'ivory', 3)
    for y in range(15, 23, 2):
        c.rect(25, y, 28 + y % 3, y, C('tar', 2)); c.dot(31, y, C('red', 2)); c.rect(36, y, 39 + (y + 1) % 3, y, C('tar', 2)) if y < 20 else None
    c.line(40, 21, 45, 15, C('ivory', 3)); c.line(41, 20, 45, 14, C('plaster', 5))
    # the balance
    c.rect(53, 4, 54, 21, C(B, 3)); c.rect(54, 4, 54, 21, C(B, 1)); c.rect(50, 21, 57, 22, C(B, 2)); c.rect(50, 21, 56, 21, C(B, 4)); c.line(46, 6, 61, 4, C(B, 3)); c.line(46, 7, 61, 5, C(B, 1)); c.rect(53, 2, 54, 3, C(B, 4))
    for x, y in ((46, 7), (61, 5)):
        c.line(x, y, x - 3, y + 6, C(B, 1)); c.line(x, y, x + 3, y + 6, C(B, 1)); c.rect(x - 4, y + 7, x + 4 - (x > 58) * 2, y + 7, C(B, 4)); c.rect(x - 3, y + 8, x + 3 - (x > 58), y + 8, C(B, 1))
    c.map(42, 10, ['g.hhhii.', 'ghhhiibi', 'g.ghhhg.'], {**K, 'b': INK}); c.rect(59, 8, 61, 11, C(IRON, 2)); c.rect(59, 8, 59, 11, C(IRON, 4)); c.rect(60, 7, 60, 7, C(IRON, 3))
    # the lamp, and what the draught mustn't have
    c.map(9, 18, ['...99...', '..9987..', '..9877..', '.998877.', '99888776'], K); c.rect(12, 16, 13, 18, C(B, 3))
    c.map(10, 6, ['..wv..', '..wv..', '.w..v.', '.w..v.', 'w....v', 'w....v', 'w....v', '.w..v.', '.w..v.', '.8877.'], {'w': C('mist', 4), 'v': C('mist', 2), '8': C(B, 3), '7': C(B, 1)})
    c.map(11, 9, [['.-..', '.+-.', '-**-', '-*~-', '.~~.'], ['..-.', '.-+.', '-**-', '-~*-', '.~~.'], ['.-..', '.++.', '-**-', '-**-', '.~~.'], ['..-.', '.++.', '-*+-', '-*~-', '.~~.']][frame % 4], FIRE)
    c.map(17, 19, ['.ssss', 'srrrq', 'srrrq', 'qqqqq'], K); c.map(18, 17, ['.cb.', 'cccb'], {'c': C('stone', 3), 'b': C('stone', 2)}); c.map(47, 19, ['.bb', 'bcb', 'bbb'], K)
    return c


def telescope_harbour():
    """For the sea. It isn't looking at the sea."""
    c, yy, xx, cx, y1 = piece(2, 2, 12)
    for x0, y0, x, y in ((18, 20, 15, y1 - 7), (17, 20, 6, y1 - 1), (19, 20, 28, y1 - 1)):
        rod(c, [(x0, y0), (x, y)], 1.0, OAK, 3 if x != 15 else 2)
    c.line(9, y1 - 8, 25, y1 - 8, C(B, 2))
    rod(c, [(30, 23), (24, 20)], 1.4, B, 3); rod(c, [(25, 20.5), (16, 15.5)], 2.2, B, 3); rod(c, [(17, 16), (6, 9.5)], 3.2, B, 3)
    for x, y, r in ((25, 20.5, 2.2), (17, 16, 3.2), (6, 9.6, 3.6)):
        c.line(x - r * .45, y + r * .9, x + r * .45, y - r * .9, C(B, 1)); c.line(x - r * .45 - 1, y + r * .9, x + r * .45 - 1, y - r * .9, C(B, 4))
    c.line(4, 12, 7, 6, C('mist', 4)); c.rect(16, 18, 20, 21, C(IRON, 2)); c.rect(16, 18, 20, 18, C(IRON, 4)); c.rect(30, 22, 31, 24, C(IRON, 1))
    return stand(c, 2, 2)


def hearth_tiles(frame):
    """A corner of the house he is proud of: blue tiles, a boat on each, no two boats alike, which took some asking."""
    c, yy, xx, cx, y1 = piece(2, 1, 40)
    c.rect(6, 3, 27, 26, C('plaster', 3)); c.rect(6, 3, 8, 26, C('plaster', 4)); c.rect(24, 3, 27, 26, C('plaster', 2)); c.rect(4, 1, 29, 3, C('plaster', 4)); c.rect(4, 3, 29, 3, C('plaster', 1))
    c.rect(1, 31, 32, y1, C('plaster', 2))
    for j in range(5):
        for i in range(6):
            x, y = 2 + i * 5, 32 + j * 5
            if y > y1 - 2:
                continue
            c.rect(x, y, x + 3, min(y + 3, y1), C('plaster', 5 if i < 2 else 4)); hull = C('blue', 1 if (i * 3 + j) % 4 else 0)
            c.rect(x, y + 2, x + 3 - (i + j) % 2, y + 2, hull); c.dot(x + 1 + (i * 2 + j) % 2, y + 1, hull); c.dot(x + 1 + (i + j * 2) % 2, y, C('blue', 2))
    mouth = (xx >= 8) & (xx <= 25) & (yy >= 38) & (yy <= y1 - 2) & ~((yy < 41) & (np.hypot((xx - 16.5) / 9.5, (yy - 42) / 4.6) > 1))
    c.fill(grow(mouth) & ~mouth & (yy < y1 - 1), B, 2); c.fill(mouth, 'ink', 0)
    q = np.hypot((xx - 16.5) / 10, (yy - 55) / 15)
    for r, t in ((1.0, 0), (.7, 1), (.45, 2)):
        m = mouth & (q < r); c.fill(m, 'ember', t); c.glow = np.where(m, C('ember', t), c.glow)
    coals(c, 9, 24, 50, y1 - 2, frame, 15); fire(c, 16.5, y1 - 5, frame, .72)
    c.rect(1, y1 - 1, 32, y1, C(B, 2)); c.rect(1, y1 - 1, 32, y1 - 1, C(B, 4)); c.rect(1, y1, 32, y1, C(B, 0))
    for x in (3, 16, 30):
        c.rect(x, y1 - 4, x + 1, y1 - 2, C(B, 3)); c.dot(x, y1 - 5, C(B, 4))
    c.rect(0, 26, 33, 30, C(OAK, 2)); c.rect(0, 26, 33, 26, C(OAK, 4)); c.rect(0, 30, 33, 30, C(OAK, 0)); c.rect(0, 27, 33, 27, C(OAK, 3))
    # the last record in ink: stuffed, varnished, and hung where a pike would be
    c.map(9, 5, ['...33333333...', '..3322222221..', '.332222222221.', '33222222222211', '32222222222211', '32222222222211', '32222222222211', '32222222222211', '32222222222211', '32222222222211', '33222222222211', '.332222222211.', '...11111111...'], {q: C('tide', int(q)) for q in '123'})
    lay(c, lambda n: n.map(11, 7, ['..4443...', '..4332...', '..4332...', '..4332...', '.44332...', '44333333.', '433332232', '222222222', '1.1111111'], {q: C('tan', int(q)) for q in '1234'}), line=('tide', 0))
    c.rect(12, 20, 20, 22, C(B, 3)); c.rect(12, 20, 20, 20, C(B, 4)); c.rect(12, 22, 20, 22, C(B, 1))
    return c, candle(c, 28, 25, 5, frame)


def ledgers_fish():
    """"Fish, 1 to 40,000." The next volume is called "Fish, continued"."""
    c, (a, b, d) = carcass(2, 4)
    for row, (y, w, ramp, t) in enumerate(((a, 4, 'woad', 1), (b, 5, 'woad', 1), (d, 6, 'woad', 1))):
        x = 5
        k = 0
        while x + w <= 30 and not (row == 2 and x > 16):
            h = 8 if row < 2 else 9
            red = row == 1 and k == 4
            c.rect(x, y - h + 1, x + w - 1, y, C('madder' if red else ramp, t + red)); c.rect(x, y - h + 1, x, y, C('madder' if red else ramp, t + 1 + red)); c.rect(x + w - 1, y - h + 1, x + w - 1, y, C('madder' if red else ramp, 0))
            c.rect(x + 1, y - 5, x + w - 2, y - 4, C('ivory', 3)); c.dot(x + 1, y - 2, C(B, 2)); c.dot(x + 2, y - 2, C(B, 3))
            x += w; k += 1
    lay(c, lambda n: (n.rect(19, d - 3, 28, d, C('woad', 1)), n.rect(19, d - 3, 28, d - 3, C('woad', 3)), n.rect(20, d - 7, 27, d - 4, C('madder', 2)), n.rect(20, d - 7, 27, d - 7, C('madder', 3)), n.rect(27, d - 2, 28, d - 1, C('ivory', 4)), n.rect(26, d - 6, 27, d - 5, C('ivory', 4))), line=(OAK, 0))
    return stand(c, 2, 1)


def bed_berth():
    """A berth with a porthole at its head. It looks at the wall, but it is a porthole."""
    c, y1, x1 = bed_frame(16, 1, OAK)
    yy, xx = grid(c)
    d = np.hypot(xx - 9.5, yy - 10.5)
    c.fill(d <= 6.2, B, 2); c.fill((d <= 6.2) & (xx + yy < 19), B, 4); c.fill((d <= 6.2) & (xx + yy > 23), B, 1); c.fill(d <= 4, W_, 3); c.fill((d <= 4) & (yy < 10), 'blue', 3); c.fill((d <= 4) & (yy == 10), W_, 4); c.map(8, 8, ['w.', '.w'], {'w': C('mist', 5)})
    pillow(c, 4, 18, x1 - 2, 23)
    c.rect(3, 24, x1 - 1, 26, C('plaster', 3)); c.rect(3, 26, x1 - 1, 26, C('ivory', 1))
    blanket(c, 3, 27, x1 - 1, y1 - 6, 'woad', 1, 12, 3, ('ivory', 3))
    footboard(c, y1, x1, OAK)
    return stand(c, 1, 2)


def locker_flags():
    """Twelve flags, rolled, each in its hole; there is a flag to say that one has been lost."""
    c, yy, xx, cx, y1 = piece(2, 1, 20)
    c.rect(2, 2, 31, y1, C('woad', 2)); c.rect(2, 2, 2, y1, C('woad', 3)); c.rect(31, 2, 31, y1, C('woad', 0)); c.rect(1, 1, 32, 3, C(OAK, 3)); c.rect(1, 1, 32, 1, C(OAK, 4)); c.rect(1, 3, 32, 3, C(OAK, 1)); c.rect(2, y1, 31, y1, C('woad', 0))
    rolls = [('red', 'plaster'), ('blue', 'amber'), ('plaster', 'blue'), ('amber', 'red'), ('blue', 'plaster'), ('red', 'amber'), None, ('plaster', 'red'), ('amber', 'blue'), ('blue', 'red'), ('red', 'plaster'), ('plaster', 'blue')]
    for k, roll in enumerate(rolls):
        x, y = 4 + k % 4 * 7, 6 + k // 4 * 9
        c.rect(x, y, x + 5, y + 6, C('ink', 0)); c.rect(x, y + 7, x + 5, y + 7, C('woad', 3))
        if roll:
            for i, ramp in enumerate((roll[0], roll[1], roll[0])):
                t = 4 if ramp == 'plaster' else 3 if ramp == 'amber' else 2
                c.rect(x + 1 + (i == 0) * 0, y + 1 + i * 2, x + 4, y + 2 + i * 2, C(ramp, t)); c.rect(x + 4, y + 1 + i * 2, x + 4, y + 2 + i * 2, C(ramp, t - 1))
            c.dot(x + 1, y + 1, INK); c.dot(x + 4, y + 1, INK)
    return stand(c, 2, 1)


def barrel_charts():
    """Every rock for thirty miles, rolled up and upside down."""
    c, yy, xx, cx, y1 = piece(1, 1, 16, 1)
    for x0, x, y, t in ((8, 5, 4, 3), (10, 10, 1, 4), (12, 15, 5, 3), (11, 13, 3, 2)):
        rod(c, [(x0, 18), (x, y)], 1.5, 'ivory', t); c.rect(x - 1, y - 1, x + 1, y, C('ivory', 4)); c.dot(x, y, C('hide', 2))
    drum(c, 9.5, 16, y1, 6, 1.6, (19, 28), OAK, 0)
    c.rect(4, 15, 15, 16, C('ink', 0)); c.rect(4, 17, 15, 17, C(OAK, 4))
    return stand(c, 1, 1)


def rug_rope():
    """Old rope, plaited flat and sewn round and round by whoever was waiting for the weather."""
    c = Cel(150, 84)
    yy, xx = grid(c)
    r = np.hypot((xx - 74.5) / 73, (yy - 41.5) / 40)
    ring = (r * 13).astype(int)
    on = r <= 1
    tone = np.where(ring % 2 == 0, 4, 3)
    c.fill(on, 'hide', tone); c.fill(on & np.isin(ring, (3, 8, 9, 11)), 'woad', np.where(ring % 2 == 0, 2, 1)); c.fill(on & (ring == 10), 'ivory', 3)
    turn = np.arctan2((yy - 41.5) * 1.8, xx - 74.5) * (18 + ring * 7) / np.pi
    c.shade(on & ((turn + ring * .5) % 2 < .42), -1); c.fill(on & ~move(on, 0, -2), 'hide', 1)
    return stand(c, 9, 5, flat=True)


def harbour():
    tiles = [hearth_tiles(i) for i in range(6)]
    out = {'window_harbour': hang([window_harbour(i) for i in range(8)], 3, fps=3, reach=60), 'keys_boats': hang(keys_boats(), 3), 'tide_dial': hang(tide_dial(), 2),
           'desk_harbour': stand([desk_harbour(i) for i in range(4)], 4, 2, flame=[12, 11], reach=90), 'telescope_harbour': telescope_harbour(),
           'hearth_tiles': stand([c for c, _ in tiles], 2, 1, flame=[16, 50], candles=[tiles[0][1]], burns='hearth', smoke=[16, 4]), 'ledgers_fish': ledgers_fish(),
           'bed_berth': bed_berth(), 'locker_flags': locker_flags(), 'barrel_charts': barrel_charts(), 'rug_rope': rug_rope(), 'covers_berth': bedclothes(bed_berth, 5, 18, 27, 42, ('plaster', 3))}
    out['window_harbour'][1]['panes'] = [6, 6, 42, 19]
    return out


# ---- the net-mender's: tar and limewash, nets for curtains, sand on the boards


def mesh(xx, yy, by=4):
    return ((xx + yy) % by == 0) | ((xx - yy) % by == 0)


def nets_wall(c):
    yy, xx = grid(c)
    rooms.lime(c, 0, 17, 21, 3, .8)
    matchboard(c, 18, 31, 'tar', 1, 13, 6)
    sag = 5 + 8 * np.abs(np.sin(np.pi * (xx + 12) / 62)) + 1.5 * np.sin(xx / 9)   # nets, looped along under the beam
    net = (yy > 3) & (yy < sag + 3)
    c.fill(net & mesh(xx, yy), 'tide', 3); c.fill(net & (yy >= sag + 2), 'hide', 2)
    for x in range(4, c.w, 9):
        y = int(sag[0, min(x, c.w - 1)] + 2)
        c.rect(x, y, x + 2, y + 1, C('amber', 3)); c.rect(x, y + 1, x + 2, y + 1, C('amber', 2)); c.dot(x, y, C('amber', 4))
    rooms.plate(c, 17, 'drift', 2)
    c.rect(0, 17, c.w - 1, 17, C('drift', 4)); c.rect(0, 18, c.w - 1, 18, C('drift', 2)); c.rect(0, 19, c.w - 1, 19, C('tar', 0)); c.rect(0, 30, c.w - 1, 31, C('tar', 0))


def sanded(c, worn_, seed=23, much=1.0):
    """Boards, and what the sea and four feet bring in: it lies along the walls."""
    yy, xx = grid(c)
    rooms.boards(c, seed, [('drift', 3), ('drift', 3), ('canvas', 3), ('drift', 2)], (6, 9), (50, 116), worn_, .14)
    far = np.minimum(np.minimum(xx, c.w - 1 - xx) * .8, np.minimum(yy + 2, (c.h - 1 - yy) * .9))
    edge = 3 + noise(c.h, c.w, 17, seed + 1) * 13 * much
    sand = (far < edge) & (worn_ < .62)
    c.fill(sand, 'sand', 3); c.fill(sand & ~move(sand, 0, -1), 'sand', 2); c.fill(sand & ~move(sand, 1, 1), 'sand', 4)
    c.fill(sand & ((yy + (xx // 9) % 3 * 2) % 7 == 0) & (noise(c.h, c.w, 9, seed + 2, 4) > .62), 'sand', 2)


def paws(c, x, y, n, dx, dy, code):
    for i in range(n):
        a, b = round(x + dx * i), round(y + dy * i + i % 2 * 3)
        c.rect(a, b, a + 1, b, code); c.dot(a + 2, b - 1, code)


def net_great(frame):
    """The great net, up on its beam to be mended. Every hole has been closed in whatever twine there was; the last is still open."""
    c, yy, xx, cx, y1 = piece(4, 1, 30)
    low = 36 + 3.4 * np.sin(xx / 6.5) + (xx - 32) * .04
    net = (yy >= 5) & (yy <= low) & (xx >= 5) & (xx <= 60)
    fold = np.sin(xx / 5.2 + yy * .02)
    c.fill(net, 'tide', np.where(fold > .1, 1, 0)); c.fill(net & mesh(xx, yy), 'tide', np.where(fold > .1, 3, 2))
    c.fill(net & mesh(xx, yy) & (fold > .82), 'tide', 4)
    for x, y, rx, ry, ramp, t in ((16, 27, 6, 5, 'madder', 3), (50, 15, 5, 4, 'amber', 3), (27, 12, 4, 3.4, 'woad', 3), (53, 29, 4, 4, 'ivory', 3)):
        c.fill(net & mesh(xx, yy) & ellipse(c.h, c.w, x, y, rx, ry), ramp, t)
    hole = ellipse(c.h, c.w, 38, 22, 6.2, 6.6) & ((xx + yy) % 4 != 0)
    c.c = np.where(hole, -1, c.c)
    heap = ellipse(c.h, c.w, 46, y1 - 3, 13, 5) & (yy <= y1)
    c.fill(heap, 'tide', 1); c.fill(heap & mesh(xx + yy // 3, yy, 4), 'tide', 3); c.fill(heap & (yy >= y1 - 1), 'tide', 0)
    c.line(38, 17, 38, 25, C('madder', 3)); c.map(37, 25, ['.s.', 'srs', 'srs', 'srs', 'qrq', '.q.'], K)     # her needle, where she put it down
    for x in range(9, 60, 8):
        c.rect(x, 5, x + 3, 7, C('amber', 3)); c.rect(x, 5, x + 3, 5, C('amber', 4)); c.rect(x, 7, x + 3, 7, C('amber', 1))
        y = int(low[0, x + 2]); c.rect(x + 1, y, x + 2, y + 1, C(IRON, 3)); c.dot(x + 1, y, C(IRON, 4))
    for x in (2, 61):
        leg(c, x, 2, y1, 3, T, 3); c.rect(x - 1 if x > 9 else x - 2, y1 - 1, x + 4 if x < 9 else x + 3, y1, C(T, 2))
    c.rect(0, 1, 65, 4, C(T, 3)); c.rect(0, 1, 65, 1, C(T, 5)); c.rect(0, 4, 65, 4, C(T, 1)); worn(c, 0, 65, 1, 8)
    for x in (2, 61):
        c.rect(x, 0, x + 2, 5, C('hide', 4)); c.rect(x, 2, x + 2, 2, C('hide', 2)); c.rect(x, 4, x + 2, 4, C('hide', 2)); c.rect(x + 2, 0, x + 2, 5, C('hide', 2))
    lay(c, lambda n: lantern(n, 19, 5, frame % 3), line=('tide', 0))
    return c


def floats_glass():
    """Green glass, blown thick, out of the sea one winter at a time. What light there is gets in and stays."""
    c = Cel(34, 34)
    yy, xx = grid(c)
    c.rect(4, 1, 29, 2, C('drift', 3)); c.rect(4, 1, 29, 1, C('drift', 4))
    for x, y, r in ((8, 12, 5), (25, 10, 4.4), (16.5, 9, 3.6), (27, 22, 4.6), (7, 24, 4.2), (17, 21.5, 7.4)):
        c.line(x, 3, x, y - r, C('hide', 2))
        m = ball(c, x, y, r, r, W_, (5, 4, 3, 2))
        d = np.hypot((xx - x) / r, (yy - y) / r)
        lit(c, m, W_, np.where(d < .5, 5, np.where(d < .85, 4, 3))); c.glow = np.where(m & (d < .28), C('mist', 4), c.glow)
        for k in (-.45, .45):
            string = m & (np.abs((xx - x) - k * r * np.sqrt(np.clip(1 - ((yy - y) / r) ** 2, 0, 1)) * 1.1) < .5)
            c.fill(string, 'hide', 2)
        c.fill(m & (np.abs(yy - y - .4 * r) < .5), 'hide', 2)
        c.dot(x - r * .4, y - r * .45, C('mist', 5)); c.dot(x - r * .4 + 1, y - r * .45, C('mist', 5))
    return c


def hearth_drift(frame):
    """Stones off the beach, the mantel a trunk the sea had finished with, and a sock on it that has been drying since the weekend."""
    c, yy, xx, cx, y1 = piece(2, 1, 40)
    rubble(c, 7, 3, 26, 28, 33, 3, 6, (6, 10)); c.shade((xx >= 24) & (xx <= 26) & (yy < 29), -1)
    c.rect(5, 1, 28, 3, C(G, 3)); c.rect(5, 1, 28, 1, C(G, 5)); c.rect(5, 3, 28, 3, C(G, 1))
    rubble(c, 1, 31, 32, y1, 44, 3, 6, (6, 11)); c.shade((xx >= 30) & (yy > 30), -1)
    mouth = (xx >= 7) & (xx <= 26) & (yy >= 36) & (yy <= y1 - 2) & ~((yy < 40) & (np.hypot((xx - 16.5) / 10.5, (yy - 41) / 5.6) > 1))
    c.fill(grow(mouth) & ~mouth & (yy < y1 - 1), G, 1); c.fill(mouth, 'ink', 0)
    q = np.hypot((xx - 16.5) / 11, (yy - 54) / 17)
    for r, t in ((1.0, 0), (.7, 1), (.45, 2)):
        m = mouth & (q < r); c.fill(m, 'ember', t); c.glow = np.where(m, C('ember', t), c.glow)
    coals(c, 9, 25, 50, y1 - 2, frame, 25); fire(c, 16.5, y1 - 4, frame, .85, HEARTH if False else BLAZE)
    c.rect(16, 36, 17, 39, C(IRON, 3)); lay(c, lambda n: n.map(11, 39, POT, K), line=('ink', 0))
    c.rect(0, y1 - 1, 33, y1, C(G, 3)); c.rect(0, y1 - 1, 33, y1 - 1, C(G, 4)); c.rect(0, y1, 33, y1, C(G, 1))
    rod(c, [(1, 29), (10, 27.5), (22, 29), (33, 27.5)], 2.5, 'drift', 4)
    c.line(4, 30, 15, 29, C('drift', 2)); c.line(20, 30, 29, 29, C('drift', 3))
    for x, ramp in ((4, 'madder'), (24, 'woad')):
        c.map(x, 31, ['rrrr', 'wwww', 'rrrr', 'rrrr', 'rrrrr', '.rrrw'], {'r': C(ramp, 3), 'w': C('ivory', 3)}); c.rect(x, 31, x, 34, C(ramp, 2))
    c.map(7, 19, ['..ss..', '.srrq.', 'srqrrq', 'rrrqqq', '.pqqp.'], K); c.map(20, 21, ['.8..', '8778', '.77.'], K)
    return c, candle(c, 16, 25, 4, frame)


FISH_HUNG = ['.t..t.', '..tt..', '.bbs..', '.bbss.', 'bbbss.', 'bbbsw.', 'bbbsw.', 'bbbsw.', '.bbsw.', '.bksw.', '..bs..']


def fish_line():
    """Nine, and a place."""
    c = Cel(66, 34)
    ways = (('slate', 3), ('copper', 3), ('tar', 3), ('slate', 3), ('stone', 3), ('copper', 3), ('slate', 3), ('tar', 3), ('stone', 3))
    c.rect(1, 21, 64, 28, C('drift', 4)); c.rect(1, 21, 64, 21, C('drift', 5)); c.rect(1, 28, 64, 28, C('drift', 2)); c.rect(2, 24, 63, 24, C('drift', 3))
    for x in range(1, 65):
        c.dot(x, 3 + round(2.2 * np.sin(np.pi * x / 65)), C('hide', 3))
    for k in range(10):
        x = 2 + k * 6 + k // 3
        y = 4 + round(2.2 * np.sin(np.pi * (x + 3) / 65))
        for i in range(4):                                                       # whose they are
            c.rect(x + 3 - i // 2, 23 + i, x + 4 - i // 2, 23 + i, C('drift', 0))
        if k < 9:
            ramp, t = ways[k]
            lay(c, lambda n: n.map(x, y - 1, FISH_HUNG, {'t': C(ramp, t - 2), 'b': C(ramp, t - 1), 's': C(ramp, t + 1), 'w': C(ramp, t + 2), 'k': INK}), line=(ramp, 0))
        else:
            c.rect(x + 2, y - 1, x + 3, y + 2, C('hide', 4)); c.dot(x + 3, y + 2, C('hide', 2))
    return c


def window_slate(frame):
    """Six small panes with salt in their corners, red shutters, and a slate, for talking across the harbour without raising one's voice."""
    c = Cel(50, 34)
    yy, xx = grid(c)
    for a, b in ((1, 9), (40, 48)):
        c.rect(a, 2, b, 25, C('tile', 3)); c.rect(a, 2, b, 2, C('tile', 5)); c.rect(a, 2, a, 25, C('tile', 4)); c.rect(b, 3, b, 25, C('tile', 2)); c.rect(a, 25, b, 25, C('tile', 1))
        for y in range(6, 24, 3):
            c.rect(a + 2, y, b - 2, y, C('tile', 2))
        c.map(a + 3, 12, ['.w.', 'www', '.w.'], {'w': C('tile', 5)})
    c.rect(11, 1, 38, 25, C('plaster', 4)); c.rect(11, 1, 38, 1, C('plaster', 5)); c.rect(38, 2, 38, 25, C('plaster', 2))
    glass = (xx >= 13) & (xx <= 36) & (yy >= 3) & (yy <= 23)
    c.fill(glass, 'blue', 4); c.fill(glass & (yy < 8), 'blue', 3); c.fill(glass & (np.hypot((xx - 20) / 6, (yy - 9) / 2) < 1), 'snow', 4)
    sea = glass & (yy >= 13)
    c.fill(sea, W_, 3); c.fill(sea & (yy == 13), W_, 4); c.fill(sea & (yy > 18), W_, 2)
    c.map(26, 7, ['...kkkkk..', '..kkkkkkk.', '..wwwwwww.', '..wwbwwbw.', '..wwwwwww.', '.33333333.'], {'k': C('water', 1), 'w': C('plaster', 5), 'b': (C('slate', 2), C('flame', 3)), '3': C('timber', 1)})
    for x, y in ((15, 15), (24, 17), (18, 20), (30, 19)):
        a = x + (frame // 2 + y) % 3
        c.rect(a, y, a + 2, y, C(W_, 4))
    lit(c, glass, 'glacier', 1); lit(c, sea, 'water', 0); lit(c, sea & (yy == 13), 'water', 1)
    for x in (30, 33):
        c.glow[10, x] = C('flame', 3); c.glow[15 + frame // 4 % 2, x] = C('flame', 1)
    for x, y in ((15, 6), (23, 5), (19, 9), (35, 4)):
        c.glow[y, x] = C('mist', 3)
    for x in (20, 28):
        c.fill(glass & (xx == x), 'plaster', 4); c.fill(glass & (xx == x + 1), 'plaster', 2)
    c.fill(glass & (yy == 12), 'plaster', 4)
    for x, y in ((13, 11), (22, 11), (30, 11), (13, 23), (22, 23)):
        c.map(x, y - 1, ['w.', 'ww'], {'w': C('mist', 4)})
    c.rect(10, 24, 39, 26, C('plaster', 4)); c.rect(10, 24, 39, 24, C('plaster', 5)); c.rect(10, 27, 39, 27, C('plaster', 1))
    lay(c, lambda n: (n.rect(22, 13, 34, 23, C('timber', 3)), n.rect(22, 13, 34, 13, C('timber', 5)), n.rect(23, 14, 33, 22, C('slate', 0)), n.rect(25, 16, 30, 16, C('plaster', 4)), n.rect(25, 18, 31, 18, C('plaster', 3)), n.rect(25, 20, 28, 20, C('plaster', 4))), line=('timber', 0))
    return c


def bed_quilt():
    """Everything that was ever a sail, in squares."""
    c, y1, x1 = bed_frame(10, 1, 'drift')
    yy, xx = grid(c)
    c.map(3, 5, ['..44...44...4.', '.4433.4433.443', '443.4443.4443.', '33...33...33..'], {'4': C('drift', 5), '3': C('drift', 4)})
    pillow(c, 4, 12, x1 - 2, 17)
    c.rect(3, 18, x1 - 1, 20, C('plaster', 3)); c.rect(3, 20, x1 - 1, 20, C('ivory', 1))
    blanket(c, 3, 21, x1 - 1, y1 - 6, 'ivory', 3, 12, 3)
    for j in range(4):
        for i in range(4):
            ramp, t = (('madder', 3), ('woad', 2), ('amber', 3), None, ('tide', 3), ('madder', 2), None)[(i * 3 + j * 2) % 7] or (None, 0)
            if ramp:
                m = (xx >= 3 + i * 4) & (xx < 7 + i * 4) & (yy >= 21 + j * 4) & (yy < 25 + j * 4) & (xx <= x1 - 1) & (yy <= y1 - 7)
                c.fill(m, ramp, t); c.fill(m & (yy == 24 + j * 4), ramp, t - 1); c.fill(m & (xx == 3 + i * 4), ramp, t + 1)
    footboard(c, y1, x1, 'drift')
    return stand(c, 1, 2)


def bench_carver():
    """Birds, out of whatever the sea brings: those that are done, and one that is half out."""
    c, yy, xx, cx, y1 = piece(3, 1, 20)
    for x in (4, 43):
        leg(c, x, 21, y1, 3, T, 2)
    c.rect(6, y1 - 5, 44, y1 - 4, C(T, 1)); c.rect(6, y1 - 5, 44, y1 - 5, C(T, 3))
    top(c, 2, 14, 47, 20, 52, 3, T, 3)
    for x, y in ((8, y1), (13, y1 - 1), (24, y1), (31, y1 - 1), (37, y1)):       # shavings
        c.map(x, y - 1, ['.55', '5..'], {'5': C(T, 5)})
    lay(c, lambda n: n.map(18, 0, ['...........www...', '..........wwwww..', '..........wwkww..', '..........wwwww99', '4444444...wwww..9', '44444444.wwww....', '34444444wwwww....', '344444444wwwwww..', '344344444wwwwwww.', '3444444444wwwwwvv',
                                          '34443444444wwvvv.', '3444444434444....', '3444444444444....', '22222222222222...'],
                             {'w': C(T, 5), 'v': C(T, 4), 'k': INK, '9': C('amber', 3), '4': C(T, 4), '3': C(T, 3), '2': C(T, 1)}), line=(T, 0))
    lay(c, lambda n: n.map(4, 8, ['..bb.....', '.bkb9....', '.wwb.....', '.bwwbbb..', '.bbwwbbbb', '..bbbbb..', '...o.o...'], {'b': C('umber', 2), 'k': INK, 'w': C('ivory', 4), '9': C('amber', 2), 'o': C('amber', 1)}), line=(T, 0))
    lay(c, lambda n: n.map(12, 14, ['.dc4444.', '..bb333.'], K), line=(T, 1)); lay(c, lambda n: n.map(38, 8, ['.t.r.', '.t.r.', 'xxxxx', 'xwwxv', 'xwwxv', '.xvv.'], {**K, 't': C(T, 4), 'r': C('madder', 3)}), line=(T, 0))
    c.map(33, 17, ['.55.', '5..5', '..5.'], {'5': C(T, 5)})
    return stand(c, 3, 1)


def oars_corner():
    """Two oars and a boathook, asleep on their feet."""
    c, yy, xx, cx, y1 = piece(1, 1, 36)
    for x0, x, ramp in ((5, 3, 'madder'), (10, 11, 'woad')):
        rod(c, [(x0, y1 - 1), (x, 16)], .9, T, 4); c.map(x - 2, 2, ['.333.', '44432', '44432', '44432', '54432', '54432', '54432', '54432', '54432', '54432', '54432', '.443.', '.443.', '..4..'], {q: C(T, int(q)) for q in '2345'})
        c.rect(x - 2, 5, x + 2, 8, C(ramp, 3)); c.rect(x + 2, 5, x + 2, 8, C(ramp, 2)); c.rect(x - 2, 6, x + 1, 6, C('ivory', 4))
    rod(c, [(14, y1), (15, 12)], .7, OAK, 4); c.map(13, 6, ['.dd', 'd.d', '..d', '.dd', '.dc', '.dc'], K)
    return stand(c, 1, 1)


def basket_corks():
    """Corks, painted, so that nobody takes hers for theirs."""
    c, yy, xx, cx, y1 = piece(2, 1, 6)
    for x, y, ramp in ((8, 4, 'madder'), (14, 3, 'amber'), (20, 4, 'ivory'), (25, 5, 'woad'), (11, 7, 'ivory'), (17, 7, 'madder'), (23, 8, 'amber')):
        lay(c, lambda n: ball(n, x, y, 3.4, 2.8, ramp, (4, 3, 3, 2)), line=('hide', 0)); c.dot(x, y, C('hide', 1))
    m = (yy >= 9) & (yy <= y1) & (np.abs(xx - 16.5) <= 14 - (yy - 9) * .22)
    c.fill(m, 'hide', 3); c.fill(m & (((xx // 2 + yy // 2) % 2) == 0), 'hide', 2); c.fill(m & (xx > 25), 'hide', 1); c.fill(m & (yy <= 10), 'hide', 4); c.fill(m & (yy == 11), 'hide', 1); c.fill(m & (yy == y1), 'hide', 0)
    return stand(c, 2, 1)


def rug_sail():
    """A topsail, retired; the patches are older than the cloth."""
    c = Cel(102, 46)
    yy, xx = grid(c)
    m = poly(c.h, c.w, [(9, 2), (92, 3), (100, 43), (1, 41)])
    c.fill(m, 'canvas', 4); c.fill(m & (xx % 17 == 0), 'canvas', 3)
    c.fill(m & ~(move(m, 2, 0) & move(m, -2, 0) & move(m, 0, 2) & move(m, 0, -2)), 'hide', 4); c.fill(m & ~move(m, 0, -1), 'hide', 2)
    for x0, y0, x1, y1, ramp, t in ((72, 24, 85, 34, 'madder', 3), (14, 9, 24, 17, 'woad', 2)):
        c.rect(x0, y0, x1, y1, C(ramp, t)); c.rect(x0, y0, x1, y0, C(ramp, t + 1)); c.rect(x0, y1, x1, y1, C(ramp, t - 1))
        for k in range(x0 + 1, x1, 3):
            c.dot(k, y0, C('ivory', 4)); c.dot(k, y1, C('ivory', 3))
    for x, y in ((12, 6), (88, 7), (95, 38), (7, 36)):
        c.fill(np.hypot(xx - x, yy - y) < 2.4, B, 2); c.fill(np.hypot(xx - x, yy - y) < 1.2, 'ink', 0)
    return stand(c, 6, 3, flat=True)


def nets():
    burning = [hearth_drift(i) for i in range(6)]
    out = {'net_great': stand([net_great(i) for i in range(3)], 4, 1, flame=[22, 11], reach=96, fps=5), 'floats_glass': hang(floats_glass(), 2, flame=[17, 21], burns='brew'), 'fish_line': hang(fish_line(), 4),
           'hearth_drift': stand([c for c, _ in burning], 2, 1, flame=[16, 49], candles=[burning[0][1]], burns='hearth', smoke=[16, 4]), 'window_slate': hang([window_slate(i) for i in range(8)], 3, fps=3),
           'bed_quilt': bed_quilt(), 'bench_carver': bench_carver(), 'oars_corner': oars_corner(), 'basket_corks': basket_corks(), 'rug_sail': rug_sail(), 'covers_quilt': bedclothes(bed_quilt, 5, 18, 21, 36, ('plaster', 3))}
    out['window_slate'][1]['panes'] = [15, 5, 24, 21]
    return out


def nets_floor(c, worn_):
    sanded(c, worn_)
    paws(c, 128, 107, 6, 9, -.6, C('sand', 1))


# ---- the house that was a boat: her hull for a roof, her thwarts for shelves, and the beach for a floor


def hull_wall(c):
    """The inside of her, keel uppermost: strakes that rise at both ends, a rib every fathom."""
    yy, xx = grid(c)
    bend = ((xx - c.w / 2) / (c.w / 2)) ** 2 * 7
    strake = np.floor((yy + bend) / 6)
    g = rng(8)
    tones = g.choice([2, 2, 3], 12)
    c.fill(np.ones((c.h, c.w), bool), 'chestnut', tones[np.clip(strake, 0, 11).astype(int)])
    row = np.floor(yy + bend) - strake * 6
    c.fill(row < 1, 'chestnut', 0); c.fill((row >= 1) & (row < 2), 'chestnut', 3)
    c.fill((row >= 3) & (row < 4) & (noise(c.h, c.w, 11, 6, .2) > .66), 'chestnut', 1)
    for i in range(-4, 5):                                                       # ribs, leaning in as they do towards bow and stern
        x0 = c.w / 2 + i * 24 - .5
        mid = x0 - np.sign(i) * abs(i) * (1 - yy / 32) ** 1.6 * 2.6
        rib = np.abs(xx - mid) < 2.6
        c.fill(rib, 'timber', 3); c.fill(rib & (xx < mid - 1), 'timber', 4); c.fill(rib & (xx > mid + 1), 'timber', 1); c.fill((np.abs(xx - mid - 3) < .8), 'chestnut', 0)
        for y in (9, 20):
            c.dot(round(x0 - np.sign(i) * abs(i) * (1 - y / 32) ** 1.6 * 2.6), y, C(B, 2))
    c.rect(0, 0, c.w - 1, 4, C(OAK, 2)); c.rect(0, 0, c.w - 1, 0, C(OAK, 4)); c.rect(0, 4, c.w - 1, 4, C(OAK, 0)); c.rect(0, 5, c.w - 1, 5, C('chestnut', 0))
    c.rect(0, 28, c.w - 1, 31, C(OAK, 2)); c.rect(0, 28, c.w - 1, 28, C(OAK, 4)); c.rect(0, 31, c.w - 1, 31, C(OAK, 0))


def raked(c, worn_):
    """Sand, raked every morning; and the planks one is asked to keep to."""
    yy, xx = grid(c)
    c.fill(np.ones((c.h, c.w), bool), 'sand', 3)
    d = np.hypot((xx - c.w / 2) / 1.9, yy - 50)                                  # the rake goes round what stands in the middle
    line = d % 8
    c.fill(line < 1.1, 'sand', 2); c.fill((line >= 1.1) & (line < 2.2), 'sand', 4)
    for x, y in ((34, 62), (150, 72), (124, 100)):
        c.map(x, y, ['.ww.', 'wvwv', '.vv.'], {'w': C('plaster', 5), 'v': C('petal', 3)})
    way = 6.5 * 16 - 8
    for i, y in enumerate(range(c.h - 9, 70, -9)):                               # duckboards
        a = (i * 5) % 3 - 1
        c.rect(int(way) - 16 + a, y, int(way) + 33 + a, y + 7, C('drift', 3 + (i % 3 == 1))); c.rect(int(way) - 16 + a, y, int(way) + 33 + a, y, C('drift', 5)); c.rect(int(way) - 16 + a, y + 7, int(way) + 33 + a, y + 7, C('drift', 1)); c.rect(int(way) - 16 + a, y + 8, int(way) + 33 + a, y + 8, C('sand', 1))
        for x in (int(way) - 13 + a, int(way) + 30 + a):
            c.dot(x, y + 3, C(IRON, 2))
        c.rect(int(way) - 4 + i * 7 % 20, y + 4, int(way) + 10 + i * 7 % 20, y + 4, C('drift', 2))


def range_pot(frame):
    """The range, and the pot. The pot was a buoy; it feeds eleven."""
    c, yy, xx, cx, y1 = piece(3, 1, 42)
    c.rect(37, 3, 42, 30, C(IRON, 2)); c.rect(37, 3, 37, 30, C(IRON, 4)); c.rect(42, 3, 42, 30, C(IRON, 0)); c.rect(36, 1, 43, 3, C(IRON, 3)); c.rect(36, 1, 43, 1, C(IRON, 4))
    for y in (12, 23):
        c.rect(36, y, 43, y + 1, C(IRON, 3)); c.rect(36, y + 1, 43, y + 1, C(IRON, 0))
    c.rect(2, 34, 47, y1 - 3, C(IRON, 2)); c.rect(2, 34, 2, y1 - 3, C(IRON, 4)); c.rect(47, 34, 47, y1 - 3, C(IRON, 0))
    c.rect(1, 30, 48, 33, C(IRON, 3)); c.rect(1, 30, 48, 30, C(IRON, 4)); c.rect(1, 33, 48, 33, C(IRON, 0)); c.rect(1, 35, 48, 35, C(B, 3)); c.rect(1, 36, 48, 36, C(B, 1))
    for x in (4, 42):
        c.rect(x, y1 - 2, x + 3, y1, C(IRON, 1)); c.dot(x, y1, C(IRON, 3))
    mouth = (xx >= 6) & (xx <= 21) & (yy >= 40) & (yy <= y1 - 6) & ~((yy == 40) & ((xx < 8) | (xx > 19)))
    c.fill(grow(mouth), IRON, 1); c.fill(mouth, 'ink', 0)
    q = np.hypot((xx - 13.5) / 9, (yy - 52) / 10)
    for r, t in ((1.0, 1), (.7, 2)):
        m = mouth & (q < r); c.fill(m, 'ember', t); c.glow = np.where(m, C('ember', t), c.glow)
    coals(c, 7, 20, 47, y1 - 6, frame, 35, 1.2); fire(c, 13.5, y1 - 7, frame, .55)
    for x in (10, 14, 18):
        c.rect(x, 40, x, y1 - 6, C(IRON, 1))
    c.rect(26, 39, 44, y1 - 6, C(IRON, 1)); c.rect(26, 39, 44, 39, C(IRON, 4)); c.rect(26, 39, 26, y1 - 6, C(IRON, 3)); c.rect(33, 42, 38, 43, C(B, 3)); c.map(32, 47, ['.b.b.b.', 'b.b.b.b'], K)
    # the pot
    ball(c, 16.5, 21, 13, 10.6, 'copper', (4, 3, 2, 1), within=(yy > 14) & (yy < 30))
    lip = ellipse(c.h, c.w, 16.5, 14.5, 12.6, 3.6)
    c.fill(lip, 'copper', 4); c.fill(ellipse(c.h, c.w, 16.5, 14.9, 10.6, 2.5), 'umber', 1); c.fill(ellipse(c.h, c.w, 16.5, 15.3, 10, 1.9), 'tan', 2)
    x = (11, 19, 14, 22, 9, 17)[frame % 6]
    c.map(x, 14, ['.4.', '434'], {'4': C('tan', 4), '3': C('tan', 3)}); c.map((21, 12)[frame % 2], 15, ['oo'], {'o': C('madder', 3)})
    c.rect(4, 22, 29, 22, C('copper', 1)); c.map(1, 17, ['.b', 'b.', 'b.', '.b'], K); c.map(31, 17, ['b.', '.b', '.b', 'b.'], K); c.map(8, 24, ['55', '5.'], {'5': C('copper', 5)})
    lay(c, lambda n: rod(n, [(24, 15), (29, 5)], .8, 'hide', 4), line=('copper', 0))
    c.map(44, 25, ['.99.', '9987', '9877', '.77.'], K)
    return c


def shelf_thwart():
    """A thwart, moved up in the world: the plates for Sundays, a conch, and jars whose labels have gone."""
    c = Cel(34, 34)
    for y in (13, 26):
        c.rect(1, y, 32, y + 1, C('timber', 4)); c.rect(1, y, 32, y, C('timber', 5)); c.rect(1, y + 2, 32, y + 2, C('timber', 1))
    for x, t in ((2, 0), (11, 1)):
        c.map(x, 5, ['..www...', '.wwwwwv.', 'wwbbbwwv', 'wbbwbbwv', 'wwbbbwvv', 'wwwwwwvv', '.wwwvvv.', '..vvv...'], {'w': C('plaster', 5), 'v': C('plaster', 3), 'b': C('blue', 1 + t)})
    c.map(22, 6, ['...pp...', '..pwwp..', '.pwwwwp.', 'pwwpppwv', 'wwpEEpwv', '.wwppwv.', '..vvvv..'], {'p': C('petal', 3), 'w': C('plaster', 5), 'v': C('tan', 3), 'E': C('petal', 2)})
    for x, ramp, h in ((3, 'madder', 7), (10, 'amber', 6), (17, 'tide', 8)):
        jar_(c, x, 25, ramp, h - 3)
    c.map(24, 20, ['.wwww.', 'wbwbwv', 'wwwwwvv', 'wbwbwv.', '.wwvv.'], {'w': C('plaster', 5), 'v': C('plaster', 3), 'b': C('blue', 2)})
    return c


def jar_(c, x, y, ramp, h):
    c.rect(x, y - h, x + 4, y, C(ramp, 2)); c.rect(x, y - h, x, y, C(ramp, 4)); c.rect(x + 4, y - h, x + 4, y, C(ramp, 1)); c.rect(x + 1, y - h - 2, x + 3, y - h - 1, C('hide', 4)); c.rect(x + 1, y - h + 1, x + 1, y - h + 2, C('mist', 4))


def ladles_three():
    """One for soup, one for sons, one for best."""
    c = Cel(34, 34)
    c.rect(3, 4, 30, 6, C('timber', 4)); c.rect(3, 4, 30, 4, C('timber', 5)); c.rect(3, 6, 30, 6, C('timber', 1))
    c.map(4, 7, ['...c..', '...d..', '...d..', '...d..', '...d..', '...d..', '...d..', '...d..', '...d..', '.dddd.', 'dcccca', 'dccccb', '.cccb.'], K)
    c.map(13, 7, ['...T..', '...T..', '...tu.', '...t..', '..Tt..', '...t..', '...tu.', '...t..', '..tt..', '.TTTT.', 'TtuuuU', 'TtUUuU', '.tuuU.'], {'T': C('timber', 5), 't': C('timber', 4), 'u': C('timber', 3), 'U': C('timber', 1)})
    c.map(23, 7, ['...9..', '...9..', '...8..', '..999.', '...8..', '...8..', '...8..', '...8..', '...8..', '.9999.', '988887', '988877', '.8777.'], K)
    c.map(23, 3, ['..rr.rr', '...rrr.', '..r...r'], {'r': C('red', 2)})
    return c


def window_ports(frame):
    """Two ports in a pale green frame; the tide goes up and down in them like the level in a glass."""
    c = Cel(50, 34)
    yy, xx = grid(c)
    c.rect(1, 3, 48, 25, C('leaf', 5) if False else C('linen', 3)); c.rect(1, 3, 48, 3, C('linen', 5)); c.rect(1, 3, 1, 25, C('linen', 4)); c.rect(1, 25, 48, 25, C('linen', 1)); c.rect(48, 4, 48, 25, C('linen', 2)); c.rect(24, 4, 24, 24, C('linen', 2)); c.rect(25, 4, 25, 24, C('linen', 4))
    level = 14 + (0, 0, 1, 1, 1, 0, 0, -1)[frame % 8]
    for x in (13, 37):
        d = np.hypot(xx - x + .5, yy - 13.5)
        c.fill(d <= 10, B, 2); c.fill((d <= 10) & (xx + yy < x + 12), B, 4); c.fill((d <= 10) & (xx + yy > x + 18), B, 1); c.fill(d <= 7.8, 'blue', 4); c.fill((d <= 7.8) & (yy < 9), 'blue', 3)
        glass = d <= 7.8
        sea = glass & (yy >= level)
        c.fill(sea, W_, 3); c.fill(sea & (yy == level), W_, 5); c.fill(sea & (yy > 18), W_, 2)
        lit(c, glass, 'glacier', 1); lit(c, sea, 'water', 0); lit(c, sea & (yy == level), 'water', 2)
        c.glow[8, x - 3] = C('mist', 3); c.glow[10, x + 3] = C('mist', 3)
        for a in range(4):
            c.dot(round(x - .5 + np.cos(a * np.pi / 2 + .78) * 8.9), round(13.5 + np.sin(a * np.pi / 2 + .78) * 8.9), C(B, 0))
    c.map(8, 7, ['.w', 'w.'], {'w': C('mist', 5)}); c.map(32, 7, ['.w', 'w.'], {'w': C('mist', 5)})
    c.map(16, 12, ['b..', 'bb.', 'bb.', 'www', '.w.'], {'b': C('madder', 3), 'w': C('timber', 1)})
    return c


def table_bowls(frame):
    """A hatch cover on trestles. Six places; one has a plate over it."""
    c, yy, xx, cx, y1 = piece(4, 2, 8)
    for x in (8, 54):
        trestle(c, x, 27, y1)
    c.rect(10, y1 - 6, 56, y1 - 5, C(T, 1)); c.rect(10, y1 - 6, 56, y1 - 6, C(T, 2))
    top(c, 2, 8, 63, 25, 33, 3, 'drift', 4, (13, 19))
    for x in (2, 60):
        c.rect(x, 8, x + 3, 25, C('drift', 3)); c.rect(x, 8, x, 25, C('drift', 5)); c.dot(x + 1, 11, C(IRON, 2)); c.dot(x + 1, 22, C(IRON, 2))
    bowl_ = ['.wwwww.', 'wbbbbbv', 'wwbbbvv', '.wwvvv.', '..vvv..']
    for i, (x, y) in enumerate(((9, 9), (28, 8), (47, 9), (9, 18), (47, 18))):
        lay(c, lambda n: n.map(x, y, bowl_, {'w': C('plaster', 5), 'v': C('plaster', 3), 'b': C('tan', 2)}), line=('drift', 1)); c.rect(x + 9, y + 1, x + 9, y + 4, C('stone', 4)); c.dot(x + 9, y, C('stone', 5))
    lay(c, lambda n: n.map(28, 17, ['..wwww..', '.wbbbbw.', 'wwwwwwww', '.vvvvvv.', '.wwwwvv.', '..wvvv..'], {'w': C('plaster', 5), 'v': C('plaster', 3), 'b': C('blue', 2)}), line=('drift', 1))
    lay(c, lambda n: n.map(18, 13, LOAF, CRUST), line=('drift', 1))
    lay(c, lambda n: n.map(39, 12, JUG, K), line=('drift', 1))
    f = candle(c, 33, 15, 4, frame)
    return c, f


def bench_thwart(back=False):
    """What the rowers sat on. It has not forgotten."""
    c, yy, xx, cx, y1 = piece(4, 1, 0)
    for x in (8, 54):
        leg(c, x, 8, y1, 4, T, 2)
    top(c, 3, 3, 62, 8, 61, 3, T, 3)
    for x in (16, 32, 48):
        c.shade(ellipse(c.h, c.w, x, 5.5, 5, 1.8), 1)
    return stand(c, 4, 1)


def anchor_house():
    """The house is at anchor. The rope goes round it twice, and then into the wall."""
    c, yy, xx, cx, y1 = piece(2, 1, 32)
    iron = 'iron'
    rod(c, [(16.5, 9), (16.5, y1 - 4)], 2.2, iron, 2)
    pts = [(3, y1 - 14), (6, y1 - 7), (11, y1 - 3), (16.5, y1 - 2), (22, y1 - 3), (27, y1 - 7), (30, y1 - 14)]
    rod(c, pts, 2.0, iron, 2)
    for x, way in ((3, 1), (30, -1)):
        m = poly(c.h, c.w, [(x - way * 3, y1 - 13), (x, y1 - 20), (x + way * 6, y1 - 12)])
        c.fill(m, iron, 3); c.fill(m & (xx > x + 1), iron, 2)
    rod(c, [(6, 13), (27, 13)], 1.8, OAK, 3); c.rect(5, 11, 7, 15, C(IRON, 2)); c.rect(26, 11, 28, 15, C(IRON, 2))
    e = np.hypot(xx - 16.5, yy - 5.5)
    c.fill((e <= 4.6) & (e > 2.4), iron, 3); c.fill((e <= 4.6) & (e > 2.4) & (xx + yy > 23), iron, 1)
    for y in (18, 21, 24):                                                       # and what holds the house to it
        rod(c, [(12, y + 1), (21, y - 1)], 1.2, 'hide', 4 - (y == 24))
    rod(c, [(21, 24), (26, 29), (24, 36), (27, y1 - 1)], 1.2, 'hide', 3)
    return stand(c, 2, 1)


def bed_dinghy():
    """The boat's own boat. He has slept in it since he was six, and since he was six it has been this long."""
    c, yy, xx, cx, y1 = piece(1, 2, 10, 2)
    side = 9.4 * np.clip(((yy + 1) / 16.0), 0, 1) ** .55
    hull = (np.abs(xx - 10.5) <= side) & (yy >= 1) & (yy <= y1)
    c.fill(hull, 'woad', 2); c.fill(hull & (xx > 10.5 + side - 2.4), 'woad', 1); c.fill(hull & ~move(hull, 2, 0), 'ivory', 4); c.fill(hull & ~move(hull, -2, 0), 'ivory', 2); c.fill(hull & ~move(hull, 0, 2) & (yy < 9), 'ivory', 4)
    inside = (np.abs(xx - 10.5) <= side - 2.6) & (yy >= 5) & (yy <= y1 - 7)
    c.fill(inside, 'timber', 1); c.fill(inside & (yy < 11), 'timber', 2)
    c.rect(9, 1, 12, 3, C(T, 4)); c.dot(12, 3, C(T, 2))
    pillow(c, 5, 12, 16, 17)
    c.rect(4, 18, 17, 20, C('plaster', 3)); c.rect(4, 20, 17, 20, C('ivory', 1))
    blanket(c, 4, 21, 17, y1 - 7, 'moss', 3, 12, 3, ('ivory', 3))
    c.rect(2, y1 - 7, 19, y1 - 1, C('woad', 2)); c.rect(2, y1 - 7, 19, y1 - 6, C('ivory', 4)); c.rect(2, y1 - 6, 19, y1 - 6, C('ivory', 2)); c.rect(2, y1 - 3, 19, y1 - 3, C('madder', 3)); c.rect(17, y1 - 5, 19, y1 - 1, C('woad', 1)); c.rect(2, y1, 19, y1, C('woad', 0)); c.map(8, y1 - 7, ['5555', '.33.'], {'5': C(T, 5), '3': C(T, 3)})
    return stand(c, 1, 2)


def bed_shawl():
    """Hers: a cover crocheted out of the ends of everybody's jerseys, and a nail for the ladle."""
    c, y1, x1 = bed_frame(8, 1, T)
    c.map(5, 5, ['.4..44..4.', '4444444444', '.44.44.44.'], {'4': C(T, 4)})
    pillow(c, 4, 10, x1 - 2, 15)
    c.rect(3, 16, x1 - 1, 18, C('plaster', 3)); c.rect(3, 18, x1 - 1, 18, C('ivory', 1))
    blanket(c, 3, 19, x1 - 1, y1 - 6, 'madder', 2, 12, 3)
    yy, xx = grid(c)
    on = (xx >= 3) & (xx <= x1 - 1) & (yy >= 20) & (yy <= y1 - 7)
    for j, (ramp, t) in enumerate((('amber', 3), ('ivory', 3), ('tide', 3), ('amber', 3))):
        c.fill(on & (yy == 21 + j * 3 + (xx % 4 < 2)), ramp, t)
    footboard(c, y1, x1, T)
    return stand(c, 1, 2)


def creel_crab(frame):
    """Dinner, considering its position."""
    c, yy, xx, cx, y1 = piece(1, 1, 6, 2)
    m = (yy >= 8) & (yy <= y1) & (np.abs(xx - 10.5) <= 8.6 - (yy < 11) * (11 - yy) * 1.4)
    c.fill(m, 'ink', 0)
    c.map(5, 11, ['r.......r', 'rr..k.k.rr'[:9], '.r.rrrrr.', '..rrrrrrr', '.r.rrrr.r'], {'r': C('red', 2), 'k': C('red', 4)})
    for x in range(2, 20, 4):
        c.fill(m & (xx == x), 'hide', 3); c.fill(m & (xx == x + 1), 'hide', 1)
    for y in (8, 13, 18, y1):
        c.fill(m & (yy == y), 'hide', 4); c.fill(m & (yy == y + 1), 'hide', 2)
    up = (0, 1, 1, 0)[frame % 4]
    lay(c, lambda n: (n.map(12, 1 + up, ['r.r', 'rrr', '.r.'], {'r': C('red', 3)}), n.rect(13, 4 + up, 13, 8, C('red', 2))), line=('red', 0))
    return c


def rug_rag():
    """Rags, plaited: a year in each ring."""
    c = Cel(116, 62)
    yy, xx = grid(c)
    m = (np.abs(xx - 57.5) <= 56) & (np.abs(yy - 30.5) <= 29) & (np.hypot(np.maximum(np.abs(xx - 57.5) - 42, 0) / 14, np.maximum(np.abs(yy - 30.5) - 16, 0) / 13) <= 1)
    deep = np.minimum(np.minimum(56 - np.abs(xx - 57.5), 29 - np.abs(yy - 30.5)), 14 - np.hypot(np.maximum(np.abs(xx - 57.5) - 42, 0), np.maximum(np.abs(yy - 30.5) - 15, 0)) + 40 * ((np.abs(xx - 57.5) <= 42) | (np.abs(yy - 30.5) <= 15)))
    ring = np.clip(deep // 4, 0, 7).astype(int)
    for k, (ramp, t) in enumerate((('tide', 2), ('madder', 3), ('ivory', 3), ('tide', 3), ('amber', 2), ('ivory', 3), ('madder', 2), ('tide', 2))):
        c.fill(m & (ring == k), ramp, t)
    c.shade(m & ((xx + yy) % 5 == 0) & (ring != 0), -1); c.fill(m & ~move(m, 0, -2), 'tide', 0)
    return stand(c, 7, 4, flat=True)


def boat():
    laid_ = [table_bowls(i) for i in range(4)]
    out = {'range_pot': stand([range_pot(i) for i in range(6)], 3, 1, flame=[13, 48], burns='hearth', steam=[16, 11]), 'shelf_thwart': hang(shelf_thwart(), 2), 'ladles_three': hang(ladles_three(), 2),
           'window_ports': hang([window_ports(i) for i in range(8)], 3, fps=2), 'table_bowls': stand([c for c, _ in laid_], 4, 2, flame=laid_[0][1], reach=80), 'bench_thwart': bench_thwart(), 'anchor_house': anchor_house(),
           'bed_dinghy': bed_dinghy(), 'bed_shawl': bed_shawl(), 'creel_crab': stand([creel_crab(i) for i in range(4)], 1, 1, fps=2), 'rug_rag': rug_rag(),
           'covers_dinghy': bedclothes(bed_dinghy, 6, 19, 21, 35, ('plaster', 3)), 'covers_shawl': bedclothes(bed_shawl, 5, 18, 19, 34, ('plaster', 3))}
    out['window_ports'][1]['panes'] = [8, 8, 40, 16]
    return out


LOOKS = {'harbour': (harbour_wall, deck, OAK),
         'nets': (nets_wall, nets_floor, 'drift'),
         'boat': (hull_wall, raked, 'chestnut')}
SHELLS = {'harbour': ('harbour', 20, 12, [190], [(10, 6)], 10),
          'nets': ('nets', 18, 11, [24], [(5, 5), (11, 5), (4, 7)]),
          'boat': ('boat', 16, 11, [100], [(8, 5)])}


def everything():
    rooms.LOOKS.update(LOOKS)
    rooms.SHELLS.update(SHELLS)
    return {'light': tower(), **lighthouse(), **{name: rooms.shell(name) for name in SHELLS}, **harbour(), **nets(), **boat()}


if __name__ == '__main__':
    pack('indoors_saltmere', everything())
