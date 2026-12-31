"""The courier's own boat, Return to Sender (features/boat): a small clinker boat with one mast, built once in numbers and drawn from all round,
so that she turns without a jump. Sixteen ways she heads, clockwise from the right, and for each her sail slack, drawing and let right out, three
pictures each of her ride on the swell. The wind is the game's own, always out of the west: her sail and her pennant lie to it.

A picture has four sheets of rows: all of her; what passes before whoever sits at her tiller; what passes before whoever lies in her bow; and the
shade she throws on the water. `python boat.py` writes assets/world/boat/boat.png, _lit.png (her lantern) and boat.json;
`python boat.py OUT.png [way ...]`: some of them, large."""
import json
import sys

import numpy as np

from clay import LIGHT, turned
from kit import *

N, FOOT = 96, (48, 70)  # a picture, and where the middle of her waterline is on it
ABOVE = .68  # how far from above one sees her
WAYS, BOBS, SAILS = 16, 3, ('slack', 'draws', 'full')
STERN, BOW = -21., 24.
MAST = (6., 0.)
TOP = 49.
SEAT, LIES = (-13.5, 4.6), (14.5, 4.4)  # along her and up: who steers, who lies in her bow
FAR = -1e6


def beam(s):
    """Half as wide as she is at her rail, `s` of the way from her stern to her bow."""
    fore = np.clip((s - .4) / .6, 0, 1)
    return np.where(s > .4, 8.6 * np.sqrt(np.maximum(0, 1 - fore ** 2.3)), 8.6 - 2.9 * np.clip((.4 - s) / .4, 0, 1) ** 1.7)


def rail(s):
    """How high it is over the water."""
    return 6.4 + 6.2 * np.clip((s - .42) / .58, 0, 1) ** 2.1 + 2.0 * np.clip((.42 - s) / .42, 0, 1) ** 2


def side(s, k, out=0.):
    """A point of her side, `k` of the way up it, `out` to its right (1) or its left (-1)."""
    wide = beam(s) * (.70 + .30 * k ** .8)
    rake = 4.0 * s ** 7 * (1 - k)
    return np.stack([STERN + (BOW - STERN) * s - rake, rail(s) * k, out * wide], -1)


class Model:
    def __init__(self, yaw, roll, pitch, heave):
        c, s, ca, sa = np.cos(yaw), np.sin(yaw), np.cos(ABOVE), np.sin(ABOVE)
        self.view = np.array([[1, 0, 0], [0, ca, -sa], [0, sa, ca]]) @ np.array([[c, 0, -s], [0, 1, 0], [s, 0, c]])
        self.ride, self.heave = turned(0, pitch, roll), heave
        self.z = np.full((N, N), FAR)
        self.code, self.glow, self.group = (np.full((N, N), -1) for _ in range(3))
        self.shade = np.zeros((N, N), bool)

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
        order = order[(x[order] >= 0) & (x[order] < N) & (y[order] >= 0) & (y[order] < N) & (code[order] >= 0)]
        x, y, z, code, glow = x[order], y[order], z[order], code[order], glow[order]
        top = np.full((N, N), FAR)
        top[y, x] = z  # the nearest of them is laid last
        its = np.full((N, N), -1)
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
        inside = (x >= 0) & (x < N) & (y >= 0) & (y < N)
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
            if 0 <= i < N and 0 <= j < N and k > self.z[j, i]:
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
        out = Cel(N, N)
        out.c, out.glow = code, np.where(solid, self.glow, -1)
        out.outline()
        if keep is not None:
            held = grow(keep & solid) & (keep | ~solid)
            out.c, out.glow = np.where(held, out.c, -1), np.where(held, out.glow, -1)
        return out


def hull(m, wet=0.):
    s, k = np.meshgrid(np.linspace(0, 1, 230), np.linspace(0, 1, 44))
    planks = np.floor(k * 4).astype(int)
    lap = np.mod(k * 4, 1) < .30
    for out in (-1, 1):
        p = side(s, k, out)
        v = m.lit(p)
        tone = 2 + (v > .35) + (v > .72) - (v < .02) - lap
        code = np.where(planks == 3, C('madder', 0) + np.clip(tone, 1, 4), C('oak', 0) + np.clip(tone, 1, 5))
        code = np.where(planks == 0, C('tar', 0) + np.clip(tone - 1, 0, 2), code)
        # what one sees of her far side is its inside, ribbed
        x, y, z = m.at(p)
        n = np.cross(np.gradient(np.stack([x, y, z], -1), axis=1), np.gradient(np.stack([x, y, z], -1), axis=0))
        inner = n[..., 2] * out < 0
        ribs = np.mod(s * 9.2, 1) < .13
        within = C('oak', 0) + np.clip(1 + (v > .3) + ribs, 0, 5)
        m.lay(p, np.where(inner, within, code), 1)
        m.throws(p)
    # her stern board, with a name on it nobody can read from here: two pale strokes
    a, k = np.meshgrid(np.linspace(-1, 1, 60), np.linspace(0, 1, 40))
    p = np.stack([np.full(a.shape, STERN - .2) + .8 * (1 - k), rail(0.) * k, a * beam(np.array(0.)) * (.70 + .30 * k ** .8)], -1)
    v = m.lit(p)
    board = np.where(k > .75, C('madder', 2) + (v > .4), np.where(k < .25, C('tar', 1), C('oak', 2) + (v > .4)))
    named = (np.abs(k - .52) < .10) & (np.abs(a) < .62) & (np.mod(a * 4.2 + .5, 1) > .24)
    m.lay(p, np.where(named, C('plaster', 3), board), 2)
    # her floor, and three thwarts across her
    s, a = np.meshgrid(np.linspace(.02, .93, 200), np.linspace(-1, 1, 60))
    p = np.stack([STERN + (BOW - STERN) * s, np.full(s.shape, 1.6), a * beam(s) * .86], -1)
    m.lay(p, np.where(np.mod(a * beam(s) * .5, 1) < .22, C('oak', 1), C('oak', 2)), 3)
    for at, deep in ((.13, 5.5), (.47, 3.4), (.72, 3.0)):
        s, a = np.meshgrid(np.linspace(at - deep / 90, at + deep / 90, 40), np.linspace(-.97, .97, 60))
        p = np.stack([STERN + (BOW - STERN) * s, np.full(s.shape, 4.4), a * beam(s)], -1)
        m.lay(p, np.where(s > at + deep / 90 - .012, C('oak', 2), C('oak', 4)), 4)
    # her rail: a pale strip all round, over everything of her
    s = np.linspace(0, 1, 400)
    for out in (-1, 1):
        for i, wide in enumerate((0., .9)):
            p = side(s, np.ones(s.shape), out)
            p[:, 1] += .5
            p[:, 2] -= out * wide
            m.lay(p, C('oak', 5 - i), 5, near=.6)
    m.rod((STERN - .2, rail(0.) + .5, -beam(np.array(0.))), (STERN - .2, rail(0.) + .5, beam(np.array(0.))), 1, 'oak', 4, 5, .6)
    # her stem, standing a little over the rail
    m.rod((BOW - 3.6, 0, 0), (BOW + .4, rail(1.) + 2.6, 0), 2, 'oak', 3, 6, .5)
    # what a courier never sails without: a bag of post under the middle thwart, a coil of rope
    ball(m, (-1.5, 3.9, 3.4), (3.4, 2.7, 2.7), 'canvas', 3, 7)
    ball(m, (18.4, 4.6, 0), (2.4, 1.3, 2.4), 'canvas', 2, 8)


def ball(m, at, size, ramp, tone, group):
    u, w = np.meshgrid(np.linspace(0, 2 * np.pi, 70), np.linspace(-np.pi / 2, np.pi / 2, 40))
    p = np.stack([np.cos(w) * np.cos(u), np.sin(w), np.cos(w) * np.sin(u)], -1)
    v = (p @ m.ride.T @ m.view.T) @ LIGHT
    m.lay(p * size + at, C(ramp, 0) + np.clip(tone - 1 + (v > .1) + (v > .7), 0, 5), group)


def rigging(m, yaw, set_, flutter):
    """Mast, yard, sail and pennant, on the wind."""
    lee = np.sin(yaw)
    # which way her sail lies from the mast, on the picture's ground, then on her own
    lies = yaw + np.pi + np.radians({'slack': 34, 'draws': 50, 'full': 62}[set_]) * lee
    of = lies - yaw
    aft = np.array([np.cos(of), 0, np.sin(of)])
    m.rod((MAST[0], 1, 0), (MAST[0], TOP, 0), 2, 'oak', 3, 10)
    foot, head, low, high = 13.5, TOP - 4.5, 21.5, 15.5
    u, v = np.meshgrid(np.linspace(0, 1, 150), np.linspace(0, 1, 170))
    chord = low + (high - low) * v
    # its belly goes with the wind, square to the way it lies
    across = np.array([-np.sin(of), 0, np.cos(of)])
    wind = np.array([np.cos(yaw), 0, -np.sin(yaw)])
    turn = 1. if across @ wind >= -.02 else -1.
    much = {'slack': 1.6, 'draws': 5.0, 'full': 7.4}[set_]
    belly = much * np.sin(np.pi * np.clip(u, 0, 1) ** .8) * (.45 + .55 * np.sin(np.pi * (.12 + .76 * (1 - v))))
    ripple = (1.5 if set_ == 'slack' else .35) * np.sin(u * 7 - flutter * 2.1 + v * 3) * u
    slant = 7.5 * (1 - u) ** 0 * u * v  # its yard climbs aft
    p = np.array([MAST[0], 0, 0]) + aft * (chord * u - 1.5)[..., None] + across * turn * (belly + ripple)[..., None]
    p[..., 1] = foot + (head - foot - 7.5) * v + slant - 2.2 * np.sin(np.pi * u) * (1 - v) * (.4 if set_ == 'slack' else 1)
    light = m.lit(p)
    fold = np.gradient(belly + ripple, axis=1) * 22
    tone = 3 + (light > .42) + (light > .80) - (light < -.02) - ((set_ == 'slack') & (np.abs(np.mod(u * 4 + v * .7, 1) - .5) < .1))
    code = C('canvas', 0) + np.clip(tone, 1, 5)
    code = np.where(np.abs(np.mod(u * 4.0, 1) - .5) < .035, C('canvas', 0) + np.clip(tone - 1, 1, 4), code)  # its seams
    code = np.where((v > .10) & (v < .135) & (np.mod(u * 11, 1) < .5), C('canvas', 1), code)  # where it is reefed
    # a patch of an older sail, sewn on by somebody in a hurry
    patch = (u > .60) & (u < .88) & (v > .19) & (v < .37)
    hem = patch & ((u < .635) | (u > .85) | (v < .21) | (v > .35))
    code = np.where(patch, C('woad', 0) + np.clip(tone - 1, 1, 4), code)
    code = np.where(hem & (np.mod(u * 40 + v * 46, 1) < .55), C('canvas', 5), code)
    # the post's seal
    r = np.hypot((u - .46) * chord, (v - .63) * (head - foot))
    wax = r + .5 * np.sin(np.arctan2(v - .63, u - .46) * 5 + 1)
    code = np.where(wax < 5.4, C('red', 1) + (light > .25), code)
    code = np.where((r < 3.6) & (r > 2.5), C('red', 1), code)
    code = np.where(r < 1.5, C('red', 3), code)
    m.lay(p, code, 11)
    m.throws(p)
    # yard and sheet
    peak, throat, clew = p[-1, -1], p[-1, 0], p[0, -1]
    m.rod(throat - (peak - throat) * .10, peak + (peak - throat) * .06, 2, 'oak', 2, 12, .4)
    m.rod(clew, (STERN + 6, 6.4, 0), 1, 'canvas', 2, 21)
    m.rod((MAST[0], TOP - 3, 0), (BOW, rail(1.) + 1.5, 0), 1, 'canvas', 1, 21)
    # the red pennant at her masthead, always down the wind
    t, h = np.meshgrid(np.linspace(0, 1, 60), np.linspace(-1, 1, 24))
    long = {'slack': 9., 'draws': 12., 'full': 14.}[set_]
    p = np.array([MAST[0], TOP - 1.5, 0]) + wind * (t * long)[..., None]
    p[..., 1] += h * 2.6 * (1 - t) + 1.7 * np.sin(t * 6 - flutter * 2.1) * t - {'slack': 5., 'draws': 1.2, 'full': 0.}[set_] * t * t
    m.lay(p, C('red', 2) + (np.sin(t * 6 - flutter * 2.1 + 1) > .2), 13)
    ball(m, (MAST[0], TOP + .6, 0), (1.3, 1.3, 1.3), 'amber', 3, 14)


LAMP = ['.b.', 'bbb', 'bgb', 'bgb', 'bbb']


def boat(way, set_, bob):
    yaw = way * 2 * np.pi / WAYS
    turn = bob * 2 * np.pi / BOBS
    heel = {'slack': 0., 'draws': .07, 'full': .13}[set_] * np.sin(yaw)
    m = Model(yaw, heel + .045 * np.cos(turn), .035 * np.sin(turn), 0.)
    hull(m)
    # her rudder and the tiller, in the hand of whoever sits there
    m.rod((STERN - 1.2, -.5, 0), (STERN - 1.2, rail(0.) + 1.6, 0), 2, 'oak', 2, 9)
    m.rod((STERN - .6, rail(0.) + 1.6, 0), (-13.2, 8.6, -1.6 * np.sign(np.sin(yaw) + .01)), 1, 'oak', 4, 9, .4)
    rigging(m, yaw, set_, turn)
    # nothing of her is seen under the water
    lamp = m.at((MAST[0] + 1.6, 27., 0))
    said = {'lamp': [int(np.floor(lamp[0])), int(np.floor(lamp[1])) + 3]}
    for j, row in enumerate(LAMP):
        for i, ch in enumerate(row):
            x, y = int(np.floor(lamp[0])) - 1 + i, int(np.floor(lamp[1])) + j
            if ch != '.' and lamp[2] + 1.5 > m.z[y, x]:
                m.z[y, x], m.group[y, x] = lamp[2] + 1.5, 15
                m.code[y, x], m.glow[y, x] = (C('copper', 2), -1) if ch == 'b' else (C('amber', 4), C('flame', 3))
    keeps = []
    for (f, u), aside in ((SEAT, -2.2 * np.sin(yaw)), (LIES, 0.)):
        x, y, z = m.at((f, u, aside))
        said.setdefault('places', []).append([int(np.round(x)), int(np.round(y))])
        # whoever is there stands up from it, a flat figure square to the eye
        rows = np.mgrid[0:N, 0:N][0]
        keeps.append(m.z > z + (y - rows) * np.tan(ABOVE) + 1.2)
        said.setdefault('near', []).append(round(float(z), 1))
    shade = Cel(N, N)
    under = tidy(m.shade.astype(int), np.ones(m.shade.shape, bool), 2) > 0
    shade.c = np.where(under, C('ink', 0), -1)
    return [m.cel()] + [m.cel(keep) for keep in keeps] + [shade], said


def main():
    out = [a for a in sys.argv[1:] if a.endswith('.png')]
    if out:
        ways = [int(a) for a in sys.argv[1:] if a.isdigit()] or list(range(WAYS))
        sheet = Cel(N * 8, N * -(-len(ways) * 3 // 8))
        i = 0
        for way in ways:
            for set_ in SAILS if len(ways) < 9 else ('draws',):
                sheet.put(boat(way, set_, 0)[0][0], i % 8 * N, i // 8 * N)
                i += 1
        im = sheet.image()
        back = Image.new('RGBA', im.size, (42, 122, 146, 255))
        back.alpha_composite(im)
        big(back, 2).save(out[0])
        return
    folder = os.path.join(WORLD, 'boat')
    os.makedirs(folder, exist_ok=True)
    cols = WAYS * 2
    frames = [(w, s, b) for s in range(len(SAILS)) for b in range(BOBS) for w in range(WAYS)]
    lines = -(-len(frames) // cols)
    whole = Cel(N * cols, N * lines * 4)
    about = {'cell': N, 'foot': FOOT, 'ways': WAYS, 'sails': SAILS, 'bobs': BOBS, 'columns': cols, 'lines': lines, 'seats': [], 'lies': [], 'lamps': [], 'near': []}
    for i, (w, s, b) in enumerate(frames):
        cels, said = boat(w, SAILS[s], b)
        for layer, cel in enumerate(cels):
            whole.put(cel, i % cols * N, (i // cols + layer * lines) * N)
        about['seats'].append(said['places'][0])
        about['lies'].append(said['places'][1])
        about['lamps'].append(said['lamp'])
        about['near'].append(int(said['near'][0] > said['near'][1]))
    save(whole, os.path.join(folder, 'boat'))
    with open(os.path.join(folder, 'boat.json'), 'w') as f:
        f.write('{\n' + ',\n'.join('  %s: %s' % (json.dumps(k), json.dumps(v)) for k, v in about.items()) + '\n}\n')


main()
