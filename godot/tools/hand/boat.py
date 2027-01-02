"""The courier's own boat, Return to Sender (features/boat): a small clinker boat with one mast, built once in numbers and drawn from all round,
so that she turns without a jump. Sixteen ways she heads, clockwise from the right, and for each her sail slack, drawing and let right out, three
pictures each of her ride on the swell; and bare, as she is before her story (TaleBoat): no mast, no sail. The wind is the game's own, always out of the west: her sail and her pennant lie to it.

A picture has four sheets of rows: all of her; what passes before whoever sits at her tiller; what passes before whoever lies in her bow; and the
shade she throws on the water. Her sail's patch is one of three (PATCHES), hers the blue, and Constance may have stamped it: patch_<id>.png and late.png
have what each changes of the first three, and boat_cloth.png the pale of her sail alone, for a dye. furled.png is her at her moorings, the sail
rolled under its yard and the yard laid along her, so that whoever stands behind her is seen; and hoisted and let fall by the third (FALLS);
furled_cloth.png its pale. `python boat.py` writes them all in
assets/world/boat, with boat.png, _lit.png (her lantern) and boat.json;
`python boat.py OUT.png [way ...]`: some of them, large."""
import json
import sys

import numpy as np

from clay import LIGHT, turned
from kit import *

N, H, FOOT = 128, 112, (62, 80)  # a picture, and where the middle of her waterline is on it
ABOVE = .68  # how far from above one sees her
WAYS, BOBS, SAILS = 16, 3, ('slack', 'draws', 'full', 'bare')
FALLS = (0., .26, .52, .78)  # how much of her sail is down: rolled up, and the three pictures of its fall
PATCHES = ('blue', 'yellow', 'check')
STERN, BOW = -28., 32.
MAST = (7., 0.)
TOP = 74.
LAID = 11.  # how high her yard lies when it is down
SEAT, LIES = (-18., 6.), (19.5, 5.6)  # along her and up: who steers, who lies in her bow
FAR = -1e6
# which way her sail lies from the mast for each way she heads, in degrees on the sea's plane (0 right, 90 towards us): nearly as the
# wind would have it, and never long on edge to the eye, for it is what one knows her by from afar
LIES_TO = (188, 206, 230, 308, 330, 343, 352, 0, 6, 10, 16, 24, 34, 50, 130, 158)


def beam(s):
    """Half as wide as she is at her rail, `s` of the way from her stern to her bow."""
    fore = np.clip((s - .4) / .6, 0, 1)
    return np.where(s > .4, 11.4 * np.sqrt(np.maximum(0, 1 - fore ** 2.3)), 11.4 - 3.8 * np.clip((.4 - s) / .4, 0, 1) ** 1.7)


def rail(s):
    """How high it is over the water."""
    return 8.2 + 7.6 * np.clip((s - .42) / .58, 0, 1) ** 2.1 + 2.6 * np.clip((.42 - s) / .42, 0, 1) ** 2


def side(s, k, out=0.):
    """A point of her side, `k` of the way up it, `out` to its right (1) or its left (-1)."""
    wide = beam(s) * (.70 + .30 * k ** .8)
    rake = 5.4 * s ** 7 * (1 - k)
    return np.stack([STERN + (BOW - STERN) * s - rake, rail(s) * k, out * wide], -1)


class Model:
    def __init__(self, yaw, roll, pitch, heave):
        c, s, ca, sa = np.cos(yaw), np.sin(yaw), np.cos(ABOVE), np.sin(ABOVE)
        self.view = np.array([[1, 0, 0], [0, ca, -sa], [0, sa, ca]]) @ np.array([[c, 0, -s], [0, 1, 0], [s, 0, c]])
        self.ride, self.heave = turned(0, pitch, roll), heave
        self.z = np.full((H, N), FAR)
        self.code, self.glow, self.group = (np.full((H, N), -1) for _ in range(3))
        self.shade = np.zeros((H, N), bool)

    def at(self, p):
        """A point of hers on the picture, and how near it is."""
        v = (np.asarray(p, float) @ self.ride.T + (0, self.heave, 0)) @ self.view.T
        return FOOT[0] + v[..., 0], FOOT[1] - v[..., 1], v[..., 2]

    def lay(self, p, code, group, glow=-1, near=0.):
        """Points of a surface, dense enough to leave no hole, each in its colour."""
        x, y, z = self.at(p)
        shape = z.shape
        x, y, z = np.floor(x).astype(int).ravel(), np.floor(y).astype(int).ravel(), (z + near).ravel()
        code, glow = np.broadcast_to(code, shape).ravel(), np.broadcast_to(glow, shape).ravel()
        order = np.argsort(z, kind='stable')
        order = order[(x[order] >= 0) & (x[order] < N) & (y[order] >= 0) & (y[order] < H) & (code[order] >= 0)]
        x, y, z, code, glow = x[order], y[order], z[order], code[order], glow[order]
        top = np.full((H, N), FAR)
        top[y, x] = z  # the nearest of them is laid last
        its = np.full((H, N), -1)
        its[y, x] = np.arange(len(z))
        wins = top > self.z
        self.z[wins] = top[wins]
        self.code[wins], self.glow[wins], self.group[wins] = code[its[wins]], glow[its[wins]], group

    def lit(self, p):
        """How much light falls on each point of the sheet of points `p` (rows, columns, 3), whichever side of it one sees."""
        v = p @ self.ride.T @ self.view.T
        n = np.cross(np.gradient(v, axis=1), np.gradient(v, axis=0))
        n = n / np.maximum(1e-6, np.linalg.norm(n, axis=-1, keepdims=True))
        return (n * np.where(n[..., 2:] < 0, -1, 1)) @ LIGHT

    def throws(self, p):
        """The shade of a sheet of points on the water, away from the light."""
        q = np.asarray(p, float) @ self.ride.T
        flat = np.stack([q[..., 0], np.zeros(q.shape[:-1]), q[..., 2]], -1) @ self.view.T
        x, y = FOOT[0] + flat[..., 0] + q[..., 1] * .34, FOOT[1] - flat[..., 1] + q[..., 1] * .20
        x, y = np.floor(x).astype(int).ravel(), np.floor(y).astype(int).ravel()
        inside = (x >= 0) & (x < N) & (y >= 0) & (y < H)
        self.shade[y[inside], x[inside]] = True

    def rod(self, a, b, wide, ramp, tone, group, near=0.):
        """A spar or a rope from `a` to `b`, `wide` pixels thick, lit along its upper left."""
        a, b = np.array(a, float), np.array(b, float)
        t = np.linspace(0, 1, 200)[:, None]
        line = a + (b - a) * t
        x, y, z = self.at(line)
        for i in range(int(round(wide))):
            for j in range(int(round(wide)) if wide > 1 else 1):
                o = i - (wide - 1) / 2.
                q = j - (wide - 1) / 2.
                self._dots(x + o, y + q, z + near, C(ramp, tone + (1 if o + q < 0 else -1 if o + q > 0 and wide > 2 else 0)), group)

    def _dots(self, x, y, z, code, group):
        for i, j, k in zip(np.floor(x).astype(int), np.floor(y).astype(int), z):
            if 0 <= i < N and 0 <= j < H and k > self.z[j, i]:
                self.z[j, i], self.code[j, i], self.group[j, i], self.glow[j, i] = k, code, group, -1

    def cel(self, keep=None):
        """All of her, or what `keep` has of her; where one part of her stands before another, a line."""
        solid = self.code >= 0
        code = np.where(solid, tidy(self.code, solid, 1), -1)
        line = np.zeros(solid.shape, bool)
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            step = move(self.z, dx, dy, FAR) - self.z
            line |= solid & (step > 2.2) & (move(self.group, dx, dy, -1) != self.group) & (move(self.group, dx, dy, -1) >= 0)
        code = np.where(line & (self.group < 20), shift(code, -2), code)
        out = Cel(N, H)
        out.c, out.glow = code, np.where(solid, self.glow, -1)
        # the sun along whatever of her hull and her sail stands against the sky or the sea on its side
        against = solid & np.isin(self.group, (1, 2, 11)) & (~move(solid, 1, 0, False) | ~move(solid, 0, 1, False))
        out.c = np.where(against, np.where(self.group == 11, C('amber', 5), C('amber', 4)), out.c)
        out.outline()
        if keep is not None:
            held = grow(keep & solid) & (keep | ~solid)
            out.c, out.glow = np.where(held, out.c, -1), np.where(held, out.glow, -1)
        return out

    def pale(self, cel):
        """The undyed cloth of her sail in `cel`, and nothing else: what a dye takes to (features/isle_lanterns/boat_dress.gd)."""
        out = Cel(N, H)
        out.c = np.where((self.group == 11) & (cel.c // 8 == RAMP['plaster']), cel.c, -1)
        return out


def hull(m, wet=0.):
    s, k = np.meshgrid(np.linspace(0, 1, 320), np.linspace(0, 1, 60))
    planks = np.floor(k * 4).astype(int)
    lap = np.mod(k * 4, 1) < .30
    for out in (-1, 1):
        p = side(s, k, out)
        v = m.lit(p)
        tone = 2 + (v > .35) + (v > .72) - (v < .02) - lap
        code = np.where(planks == 3, C('red', 0) + np.clip(tone - 1, 1, 3), C('timber', 0) + np.clip(tone, 1, 5))
        code = np.where(planks == 0, C('tar', 0) + np.clip(tone - 1, 0, 2), code)
        # what one sees of her far side is its inside, ribbed
        x, y, z = m.at(p)
        n = np.cross(np.gradient(np.stack([x, y, z], -1), axis=1), np.gradient(np.stack([x, y, z], -1), axis=0))
        inner = n[..., 2] * out < 0
        ribs = np.mod(s * 9.2, 1) < .13
        within = C('timber', 0) + np.clip(1 + (v > .3) + ribs, 0, 5)
        m.lay(p, np.where(inner, within, code), 1)
        m.throws(p)
    # her stern board, with a name on it nobody can read from here: two pale strokes
    a, k = np.meshgrid(np.linspace(-1, 1, 60), np.linspace(0, 1, 40))
    p = np.stack([np.full(a.shape, STERN - .2) + .8 * (1 - k), rail(0.) * k, a * beam(np.array(0.)) * (.70 + .30 * k ** .8)], -1)
    v = m.lit(p)
    board = np.where(k > .75, C('red', 1) + (v > .4), np.where(k < .25, C('tar', 1), C('timber', 2) + (v > .4)))
    named = (np.abs(k - .52) < .10) & (np.abs(a) < .62) & (np.mod(a * 4.2 + .5, 1) > .24)
    m.lay(p, np.where(named, C('plaster', 3), board), 2)
    # her floor, and three thwarts across her
    s, a = np.meshgrid(np.linspace(.02, .93, 200), np.linspace(-1, 1, 60))
    p = np.stack([STERN + (BOW - STERN) * s, np.full(s.shape, 1.6), a * beam(s) * .86], -1)
    m.lay(p, np.where(np.mod(a * beam(s) * .5, 1) < .22, C('timber', 1), C('timber', 2)), 3)
    for at, deep in ((.13, 7.), (.47, 4.4), (.72, 4.)):
        s, a = np.meshgrid(np.linspace(at - deep / 90, at + deep / 90, 40), np.linspace(-.97, .97, 60))
        p = np.stack([STERN + (BOW - STERN) * s, np.full(s.shape, 5.6), a * beam(s)], -1)
        m.lay(p, np.where(s > at + deep / 90 - .012, C('timber', 2), C('timber', 4)), 4)
    # her rail: a pale strip all round, over everything of her
    s = np.linspace(0, 1, 400)
    for out in (-1, 1):
        for i, wide in enumerate((0., .9)):
            p = side(s, np.ones(s.shape), out)
            p[:, 1] += .5
            p[:, 2] -= out * wide
            m.lay(p, np.where(s > -1, C('amber', 5) if not i else C('timber', 5), -1), 5, near=.6)
    m.rod((STERN - .2, rail(0.) + .5, -beam(np.array(0.))), (STERN - .2, rail(0.) + .5, beam(np.array(0.))), 1, 'oak', 4, 5, .6)
    # her stem, standing a little over the rail
    m.rod((BOW - 4.8, 0, 0), (BOW + .4, rail(1.) + 2.6, 0), 2, 'oak', 3, 6, .5)
    # what a courier never sails without: a bag of post under the middle thwart, a coil of rope
    ball(m, (-2., 5.2, 4.4), (4.4, 3.5, 3.5), 'plaster', 3, 7)
    ball(m, (25., 6.4, 0), (3., 1.6, 3.), 'straw', 2, 8)


def ball(m, at, size, ramp, tone, group):
    u, w = np.meshgrid(np.linspace(0, 2 * np.pi, 70), np.linspace(-np.pi / 2, np.pi / 2, 40))
    p = np.stack([np.cos(w) * np.cos(u), np.sin(w), np.cos(w) * np.sin(u)], -1)
    v = (p @ m.ride.T @ m.view.T) @ LIGHT
    m.lay(p * size + at, C(ramp, 0) + np.clip(tone - 1 + (v > .1) + (v > .7), 0, 5), group)


def rigging(m, way, yaw, set_, flutter, patch='blue', late=False, down=1.):
    """Mast, yard, sail and pennant, on the wind; `down` of the sail let fall, the rest of it in a roll."""
    of = np.radians(LIES_TO[way] + {'slack': -8, 'draws': 0, 'full': 6}[set_] * np.sign(np.sin(yaw) + .001)) - yaw
    # rolled up, its yard lies over her thwarts, straight aft; hoisted, it swings out to the wind
    up = min(1., down / FALLS[-1])
    if up < 1:
        of = np.pi + (np.mod(of, 2 * np.pi) - np.pi) * up
    aft = np.array([np.cos(of), 0, np.sin(of)])
    m.rod((MAST[0], 1, 0), (MAST[0], TOP, 0), 3, 'timber', 4, 10)
    foot, head, low, high = 17., TOP - 13., 34., 25.
    u, v = np.meshgrid(np.linspace(0, 1, 230), np.linspace(1 - down, 1, 260))
    chord = low + (high - low) * v
    # its belly goes with the wind, square to the way it lies
    across = np.array([-np.sin(of), 0, np.cos(of)])
    wind = np.array([np.cos(yaw), 0, -np.sin(yaw)])
    turn = 1. if across @ wind >= -.02 else -1.
    much = {'slack': 2.4, 'draws': 9., 'full': 12.5}[set_]
    belly = much * np.sin(np.pi * np.clip(u, 0, 1) ** .8) * (.40 + .60 * np.sin(np.pi * (.12 + .76 * (1 - v))))
    ripple = (2. if set_ == 'slack' else .25) * np.sin(u * 7 - flutter + v * 3) * u
    p = np.array([MAST[0], 0, 0]) + aft * (chord * u - 2.)[..., None] + across * turn * (belly + ripple)[..., None]
    p[..., 1] = foot + (head - foot) * v + 9.5 * up * u * v - 3. * np.sin(np.pi * u) * (1 - v) * (.4 if set_ == 'slack' else 1)  # its yard climbs aft
    p[..., 1] -= (head - LAID) * (1 - up)
    if down < 1:
        rolled(m, p[0], across, down)
    light = m.lit(p) + .25 * (v - .5)
    dark, mid, bright = np.quantile(light, (.20, .42, .90))
    tone = 2 + (light > dark) + (light > mid) + (light > bright)
    tone = np.where(np.ptp(light) < .12, 4, tone)
    code = C('plaster', 0) + tone
    seam = np.abs(np.mod(u * 4., 1) - .5) < .02
    code = np.where(seam, code - 1, code)
    code = np.where((v > .12) & (v < .14) & (np.mod(u * 11, 1) < .4), C('plaster', 2), code)  # where it is reefed
    # a patch of an older sail, sewn on by somebody in a hurry; whose it is isn't told before the sail is down
    sewn = (down == 1) & (u > .66) & (u < .90) & (v > .17) & (v < .32)
    hem = sewn & ((u < .695) | (u > .87) | (v < .19) | (v > .30))
    lit = 1 + (light > mid) + (light > bright)
    check = np.mod(np.floor((u - .66) * 8.4) + np.floor((v - .17) * 13.4), 2) > 0
    code = np.where(sewn, {'blue': C('blue', 0) + lit, 'yellow': C('amber', 1) + lit, 'check': np.where(check, C('red', 0) + lit, C('plaster', 5))}[patch], code)
    code = np.where(hem & (np.mod(u * 36 + v * 50, 1) < .5), C('tar', 1) if patch == 'yellow' else C('plaster', 5), code)
    # the post's seal: a disc of wax pressed once, its rim run out
    du, dv = (u - .48) * chord, (v - .60) * (head - foot)
    far, round_ = np.hypot(du, dv), np.arctan2(dv, du)
    edge = 9.2 + .7 * np.sin(round_ * 5 + 1) + .4 * np.sin(round_ * 3)
    code = np.where(far < edge, C('red', 2), code)
    code = np.where((far < edge) & (far > edge - 2.) & (dv - du < -2), C('red', 1), code)
    code = np.where((far < edge) & (far > edge - 1.8) & (dv - du > 5), C('red', 3), code)
    code = np.where((far < 6.) & (far > 4.7), C('red', 1), code)
    code = np.where(far < 2.4, C('red', 3), code)
    if late:  # Constance's postmark under it (the Isle of Lost Letters): a ring pressed once, and the bar the date goes in
        du, dv = (u - .33) * chord, (v - .24) * (head - foot)
        far = np.hypot(du, dv)
        code = np.where(((far < 6.8) & (far > 5.2)) | ((far < 3.6) & (np.abs(dv - du * .25) < 1.1)), C('woad', 1), code)
    if down:
        m.lay(p, code, 11)
        m.throws(p)
    # yard and sheet
    peak, throat, clew = p[-1, -1], p[-1, 0], p[0, -1]
    m.rod(throat - (peak - throat) * .10, peak + (peak - throat) * .06, 2, 'timber', 3, 12, .4)
    if down:
        m.rod(clew, (STERN + 8, 8., 0), 1, 'plaster', 2, 21)
    m.rod((MAST[0], TOP - 4, 0), (BOW, rail(1.) + 1.5, 0), 1, 'plaster', 2, 21)
    # the red pennant at her masthead, always down the wind
    t, h = np.meshgrid(np.linspace(0, 1, 90), np.linspace(-1, 1, 30))
    long = {'slack': 13., 'draws': 18., 'full': 21.}[set_]
    p = np.array([MAST[0], TOP - 3., 0]) + wind * (t * long)[..., None]
    p[..., 1] += h * 3.8 * (1 - t) + 2.2 * np.sin(t * 6 - flutter) * t - {'slack': 8., 'draws': 1.6, 'full': 0.}[set_] * t * t
    m.lay(p, C('red', 2) + (np.sin(t * 6 - flutter + 1) > .2), 13)
    ball(m, (MAST[0], TOP + 1., 0), (1.9, 1.9, 1.9), 'amber', 4, 14)


def rolled(m, hem, across, down):
    """What isn't let fall, rolled along `hem` (the cloth's lowest row), thinner as it goes; lashed to the yard until it does."""
    thick = 1.4 + 3. * (1 - down)
    u, a = np.meshgrid(np.linspace(-.02, 1.02, len(hem)), np.linspace(0, 2 * np.pi, 60))
    plump = thick * (1 - .35 * np.abs(2 * u - 1) ** 4)
    p = hem[None] - np.array([0, 1, 0]) * (thick * .8) + (np.cos(a) * plump)[..., None] * across + (np.sin(a) * plump)[..., None] * np.array([0, 1, 0])
    light = m.lit(p)
    code = C('plaster', 1) + (light > .05) + (light > .4) + (light > .75)
    code = np.where(np.abs(np.mod(u * 2.5 + a / (2 * np.pi), 1) - .5) < .05, C('plaster', 1), code)
    if not down:
        code = np.where(np.abs(np.mod(u * 4.4 + .3, 1) - .5) < .075, C('timber', 2) + (light > .3), code)
    m.lay(p, code, 11)
    m.throws(p)


LAMP = ['.b.', 'bbb', 'bgb', 'bgb', 'bbb']


def boat(way, set_, bob, **sewn):
    yaw = way * 2 * np.pi / WAYS
    turn = bob * 2 * np.pi / BOBS
    heel = {'bare': 0., 'slack': 0., 'draws': .07, 'full': .13}[set_] * np.sin(yaw)
    m = Model(yaw, heel + .045 * np.cos(turn), .035 * np.sin(turn), 0.)
    hull(m)
    # her rudder and the tiller, in the hand of whoever sits there
    m.rod((STERN - 1.2, -.5, 0), (STERN - 1.2, rail(0.) + 1.6, 0), 2, 'oak', 2, 9)
    m.rod((STERN - .6, rail(0.) + 1.6, 0), (-17.6, 11., -2. * np.sign(np.sin(yaw) + .01)), 1, 'oak', 4, 9, .4)
    if set_ != 'bare':
        rigging(m, way, yaw, set_, turn, **sewn)
    # nothing of her is seen under the water
    lamp = m.at((MAST[0] + 2.4, 30., 0))
    said = {'lamp': [int(np.floor(lamp[0])), int(np.floor(lamp[1])) + 3]}
    for j, row in enumerate(LAMP):
        for i, ch in enumerate(row):
            x, y = int(np.floor(lamp[0])) - 1 + i, int(np.floor(lamp[1])) + j
            if set_ != 'bare' and ch != '.' and lamp[2] + 1.5 > m.z[y, x]:
                m.z[y, x], m.group[y, x] = lamp[2] + 1.5, 15
                m.code[y, x], m.glow[y, x] = (C('copper', 2), -1) if ch == 'b' else (C('amber', 4), C('flame', 3))
    keeps = []
    for (f, u), aside in ((SEAT, -2.2 * np.sin(yaw)), (LIES, 0.)):
        x, y, z = m.at((f, u, aside))
        said.setdefault('places', []).append([int(np.round(x)), int(np.round(y))])
        # whoever is there stands up from it, a flat figure square to the eye
        rows = np.mgrid[0:H, 0:N][0]
        keeps.append(m.z > z + (y - rows) * np.tan(ABOVE) + 1.2)
        said.setdefault('near', []).append(round(float(z), 1))
    shade = Cel(N, H)
    under = tidy(m.shade.astype(int), np.ones(m.shade.shape, bool), 2) > 0
    shade.c = np.where(under, C('ink', 0), -1)
    parts = [m.cel()] + [m.cel(keep) for keep in keeps]
    return parts + [shade] + [m.pale(part) for part in parts], said


def falls(f):
    """A picture of the sail coming down, `f` of furled.png's rows: three of her ride with it rolled up, then its fall."""
    return {'set_': 'slack', 'bob': f if f < BOBS else 0, 'down': FALLS[max(0, f - BOBS + 1)]}


def lights(whole, lines, path):
    """Saved; what shines of her, in all of her alone: nothing reads it in the parts below."""
    save(whole, path)
    with Image.open(path + '_lit.png') as lit:
        lit = lit.crop((0, 0, whole.w, lines * H))
    lit.save(path + '_lit.png')


def main():
    out = [a for a in sys.argv[1:] if a.endswith('.png')]
    if out:
        ways = [int(a) for a in sys.argv[1:] if a.isdigit()] or list(range(WAYS))
        if 'furled' in sys.argv:
            sheet = Cel(N * 4, H * len(ways))
            for j, way in enumerate(ways):
                for i, f in enumerate((0, *range(BOBS, BOBS + len(FALLS) - 1))):
                    sheet.put(boat(way, **falls(f))[0][0], i * N, j * H)
            back = Image.new('RGBA', (sheet.w, sheet.h), (42, 122, 146, 255))
            back.alpha_composite(sheet.image())
            big(back, 2).save(out[0])
            return
        sheet = Cel(N * 8, H * -(-len(ways) * 3 // 8))
        i = 0
        for way in ways:
            for set_ in SAILS if len(ways) < 9 else ('draws',):
                sheet.put(boat(way, set_, 0)[0][0], i % 8 * N, i // 8 * H)
                i += 1
        im = sheet.image()
        back = Image.new('RGBA', im.size, (42, 122, 146, 255))
        back.alpha_composite(im)
        big(back, 1 if len(ways) > 9 else 2).save(out[0])
        return
    folder = os.path.join(WORLD, 'boat')
    os.makedirs(folder, exist_ok=True)
    cols = 24
    frames = [(w, s, b) for s in range(len(SAILS)) for b in range(BOBS) for w in range(WAYS)]
    lines = -(-len(frames) // cols)
    whole, cloth = Cel(N * cols, H * lines * 4), Cel(N * cols, H * lines * 3)
    sewn = {**{'patch_' + patch: {'patch': patch} for patch in PATCHES[1:]}, 'late': {'late': True}}
    over = {name: Cel(N * cols, H * lines * 3) for name in sewn}
    about = {'cell': [N, H], 'foot': FOOT, 'ways': WAYS, 'sails': SAILS, 'bobs': BOBS, 'columns': cols, 'lines': lines, 'seats': [], 'lies': [], 'lamps': [], 'near': []}
    for i, (w, s, b) in enumerate(frames):
        cels, said = boat(w, SAILS[s], b)
        for layer, cel in enumerate(cels):
            (whole if layer < 4 else cloth).put(cel, i % cols * N, (i // cols + layer % 4 * lines) * H)
        for name, sheet in over.items() if SAILS[s] != 'bare' else ():
            for layer, cel in enumerate(boat(w, SAILS[s], b, **sewn[name])[0][:3]):
                cel.c = np.where(cel.c != cels[layer].c, cel.c, -1)
                cel.glow[:] = -1
                sheet.put(cel, i % cols * N, (i // cols + layer * lines) * H)
        about['seats'].append(said['places'][0])
        about['lies'].append(said['places'][1])
        about['lamps'].append(said['lamp'])
        about['near'].append(int(said['near'][0] > said['near'][1]))
    lights(whole, lines, os.path.join(folder, 'boat'))
    save(cloth, os.path.join(folder, 'boat_cloth'))
    for name, sheet in over.items():
        save(sheet, os.path.join(folder, name))
    rows = BOBS + len(FALLS) - 1
    lines = about['furled_lines'] = -(-WAYS * rows // cols)
    whole, cloth = Cel(N * cols, H * lines * 4), Cel(N * cols, H * lines * 3)
    for i in range(WAYS * rows):
        for layer, cel in enumerate(boat(i % WAYS, **falls(i // WAYS))[0]):
            (whole if layer < 4 else cloth).put(cel, i % cols * N, (i // cols + layer % 4 * lines) * H)
    lights(whole, lines, os.path.join(folder, 'furled'))
    save(cloth, os.path.join(folder, 'furled_cloth'))
    with open(os.path.join(folder, 'boat.json'), 'w') as f:
        f.write('{\n' + ',\n'.join('  %s: %s' % (json.dumps(k), json.dumps(v)) for k, v in about.items()) + '\n}\n')


main()
