"""Beasts modelled in clay, then painted in the paintbox's flat tones: eggs, rocks, limbs and sheets of skin hung on joints, turned as one
likes and seen from a little above. A pose is numbers, so a beast breathes, walks and falls without being drawn again; its face is laid on by hand."""
from itertools import product

import numpy as np

from kit import Cel, RAMP, move, poly, rng, tidy

LIGHT = np.array([-.50, .68, .54]) / np.linalg.norm([-.50, .68, .54])
FAR = -1e6


def turned(yaw=0, pitch=0, roll=0):
    """A beast's own axes are forward, up, right. yaw: it turns to its right; pitch: nose up; roll: it leans on its right side."""
    cy, sy, cp, sp, cr, sr = np.cos(yaw), np.sin(yaw), np.cos(pitch), np.sin(pitch), np.cos(roll), np.sin(roll)
    return (np.array([[cy, 0, -sy], [0, 1, 0], [sy, 0, cy]]) @ np.array([[cp, -sp, 0], [sp, cp, 0], [0, 0, 1]])
            @ np.array([[1, 0, 0], [0, cr, -sr], [0, sr, cr]]))


class Joint:
    """A place on the beast and the way it is turned. `j(f, u, s)`: a point held by it; `j.to(...)`: a joint held by it."""

    def __init__(self, at=(0, 0, 0), r=None):
        self.at, self.r = np.array(at, float), np.eye(3) if r is None else r

    def __call__(self, f, u, s):
        return self.at + self.r @ np.array((f, u, s), float)

    def to(self, f, u, s, yaw=0, pitch=0, roll=0):
        return Joint(self(f, u, s), self.r @ turned(yaw, pitch, roll))


class Skin:
    """A matter and how light falls on it: `steps`, where one tone gives way to the next, from `base` up; `rag` (px, period): tufts on its edge;
    `grain(clay, lx, ly)`: what is added to the light where two tones meet; `group`: parts that melt into one another share it."""

    def __init__(self, ramp, base=1, steps=(-.25, .12, .5, .86), rag=None, grain=None, group=None, line=0, over=None):
        self.ramp, self.base, self.steps, self.rag, self.grain, self.group, self.line, self.over = ramp, base, steps, rag, grain, group, line, over

    def like(self, **new):
        return Skin(**dict(self.__dict__, **new))


def grit(x, y):
    """A number in 0..1 for every whole x, y."""
    return np.mod(np.sin(np.floor(x) * 127.1 + np.floor(y) * 311.7) * 43758.5453, 1)


def fur(wide=1.6, tall=9, much=.3, lock=5):
    """Hair that hangs: tones meet along its strands, and a lock now and then ends in a point."""
    def grain(clay, lx, ly):
        x, y = (lx + 60) / wide, (ly + 60) / tall + 3 * grit((lx + 60) / wide, 0 * ly)
        f = np.mod(y, 1)
        strand = grit(x, y) * (1 - f) + grit(x, y + 1) * f - .5
        col = np.floor((lx + 60) / lock)
        down = np.mod(ly + 60 + tall * 1.5 * grit(col, 0 * ly + 7), tall * 1.5) / (tall * 1.5)
        off = np.abs(np.mod(lx + 60, lock) - lock / 2) / (lock / 2)
        point = np.where(off < 1.15 - down, .35 * (1 - down), -.55) * (down > .25)
        return much * (strand + point * .8)
    return grain


def scales(size=5, tall=4, much=.3):
    """Rounded scales in rows, seen only where light turns to shade."""
    def grain(clay, lx, ly):
        row = np.floor(ly / tall)
        fx, fy = np.mod(lx + (row % 2) * size * .5, size) - size / 2, np.mod(ly, tall)
        edge = np.abs(fy - tall * np.sqrt(np.maximum(0, 1 - (2 * fx / size) ** 2))) < .8
        return np.where(edge, -much, much * .25)
    return grain


class Clay:
    def __init__(self, w, h, foot, yaw, above=.36):
        """`foot`: where the beast's own origin stands on the sheet; `yaw`: 0 it goes right in profile, pi/2 it faces us, below 0 it goes away."""
        c, s, ca, sa = np.cos(yaw), np.sin(yaw), np.cos(above), np.sin(above)
        self.view = np.array([[1, 0, 0], [0, ca, -sa], [0, sa, ca]]) @ np.array([[c, 0, -s], [0, 1, 0], [s, 0, c]])
        self.w, self.h, self.foot = w, h, foot
        self.y, self.x = np.mgrid[0:h, 0:w]
        self.z = np.full((h, w), FAR, float)
        self.n = np.zeros((h, w, 3))
        self.part = np.full((h, w), -1)
        self.lx, self.ly, self.facet = np.zeros((h, w)), np.zeros((h, w)), np.zeros((h, w), int)
        self.hand, self.shine = np.full((h, w), -1), np.full((h, w), -1)
        self.skins, self.held = [], []
        self.deep = .3  # how much darker its feet are than its back

    def see(self, p):
        v = self.view @ np.asarray(p, float)
        return self.foot[0] + v[0], self.foot[1] - v[1], v[2]

    def lay(self, m, z, n, lx, ly, skin, facet=0):
        near = m & (z > self.z)
        self.z[near], self.n[near], self.part[near] = z[near], n[near], len(self.skins)
        self.lx[near], self.ly[near] = np.broadcast_to(lx, m.shape)[near], np.broadcast_to(ly, m.shape)[near]
        self.facet[near] = np.broadcast_to(facet, m.shape)[near]
        self.hand[near] = self.shine[near] = -1
        self.skins.append(skin)
        self.held.append(None)

    def ball(self, j, size, skin):
        """An egg on the joint `j`, `size` its half-axes (forward, up, right)."""
        cx, cy, cz = self.see(j.at)
        dx, dy = self.x - round(cx), round(cy) - self.y
        m = self.view @ j.r @ np.diag(size)
        m = m @ m.T
        b, i = np.linalg.inv(m[:2, :2]), np.linalg.inv(m)
        q = np.maximum(1e-6, np.sqrt(np.maximum(0, b[0, 0] * dx * dx + 2 * b[0, 1] * dx * dy + b[1, 1] * dy * dy)))
        rim = 1.0
        if skin.rag:
            long, period = skin.rag
            r = np.hypot(dx, dy) / q
            ang = np.arctan2(dy, dx)
            t = np.mod(ang * np.sqrt(size[1] * max(size[0], size[2])) / period + .3 * np.sign(dx), 1)
            rim = 1 + long * (1 - np.abs(2 * t - 1)) * np.clip(.75 - .6 * np.sin(ang), .2, 1.3) / np.maximum(r, 1)
        k = np.minimum(1, .97 / q)
        ex, ey = dx * k, dy * k
        bb = i[0, 2] * ex + i[1, 2] * ey
        cc = i[0, 0] * ex * ex + 2 * i[0, 1] * ex * ey + i[1, 1] * ey * ey - 1
        z = (-bb + np.sqrt(np.maximum(0, bb * bb - i[2, 2] * cc))) / i[2, 2]
        n = np.stack([ex, ey, z], -1) @ i
        self.lay(q <= rim, cz + z, n / np.linalg.norm(n, axis=-1, keepdims=True), dx, -dy, skin)
        self.held[-1] = (j, round(cx), round(cy), cz)

    def rock(self, j, size, skin, seed, cut=.74):
        """A stone with flat faces. `cut`: .72 a boulder, .92 a squared block."""
        g = rng(seed)
        cx, cy, cz = self.see(j.at)
        dx, dy = self.x - round(cx), round(cy) - self.y
        top, low = np.full(dx.shape, 1e6), np.full(dx.shape, FAR)
        face, inside = np.zeros(dx.shape, int), np.ones(dx.shape, bool)
        normals = []
        for d in product((-1, 0, 1), repeat=3):
            k = sum(map(abs, d))
            if not k:
                continue
            u = np.array(d) + g.uniform(-.16, .16, 3)
            off = (1 - g.uniform(0, .07)) if k == 1 else k * (cut - .06 * (k - 2) + g.uniform(-.05, .05))
            n = self.view @ j.r @ (u / np.array(size))
            normals.append(n / np.linalg.norm(n))
            rest = off - n[0] * dx - n[1] * dy
            if n[2] > 1e-4:
                z = rest / n[2]
                face = np.where(z < top, len(normals) - 1, face)
                top = np.minimum(top, z)
            elif n[2] < -1e-4:
                low = np.maximum(low, rest / n[2])
            else:
                inside &= rest >= 0
        self.lay(inside & (top >= low), cz + top, np.array(normals)[face], dx, -dy, skin, face + 1)
        self.held[-1] = (j, round(cx), round(cy), cz)

    def limb(self, pts, radii, skin, smooth=True):
        """A soft tube through the points, as thick as `radii` at each. lx: across it, ly: along it, in pixels."""
        v = np.array([self.see(p) for p in pts])
        v[0, :2], v[-1, :2] = np.round(v[0, :2]), np.round(v[-1, :2])
        n = max(3, int(np.linalg.norm(v[1:] - v[:-1], axis=1).sum() / .7))
        t = np.linspace(0, len(pts) - 1, n)
        i = np.minimum(t.astype(int), len(pts) - 2)
        f = (t - i)[:, None]
        p1, p2 = v[i], v[i + 1]
        if smooth and len(pts) > 2:
            p0, p3 = np.where(i[:, None] > 0, v[np.maximum(i - 1, 0)], 2 * p1 - p2), np.where(i[:, None] < len(pts) - 2, v[np.minimum(i + 2, len(pts) - 1)], 2 * p2 - p1)
            c = .5 * (2 * p1 + (p2 - p0) * f + (2 * p0 - 5 * p1 + 4 * p2 - p3) * f ** 2 + (3 * p1 - p0 - 3 * p2 + p3) * f ** 3)
        else:
            c = p1 + (p2 - p1) * f
        r = np.interp(t, np.arange(len(pts)), radii)
        run = np.concatenate([[0], np.cumsum(np.hypot(*(c[1:, :2] - c[:-1, :2]).T))])
        if skin.rag:
            r = r + skin.rag[0] * (1 - np.abs(2 * np.mod(run / skin.rag[1], 1) - 1))
        dx, dy = self.x[None] - c[:, 0, None, None], c[:, 1, None, None] - self.y[None]
        rr = r[:, None, None]
        deep = rr * rr - dx * dx - dy * dy
        z = np.where(deep >= 0, c[:, 2, None, None] + np.sqrt(np.maximum(0, deep)), FAR)
        best = np.argmax(z, axis=0)
        take = lambda a: np.take_along_axis(a, best[None], 0)[0]
        zz, bx, by = take(z), take(dx), take(dy)
        nz = np.sqrt(np.maximum(0, r[best] ** 2 - bx ** 2 - by ** 2))
        norm = np.stack([bx, by, nz], -1) / np.maximum(1e-6, r[best])[..., None]
        way = np.gradient(c[:, :2], axis=0)
        way = way / np.maximum(1e-6, np.hypot(way[:, 0], way[:, 1]))[:, None]
        across = way[best][..., 0] * by + way[best][..., 1] * bx
        self.lay(zz > FAR, zz, norm, across, run[best], skin)

    def sheet(self, pts, skin, fan=None):
        """A flat piece of skin, a polygon. `fan`: its folds spread from the first point; lx runs 0..1 from the second point to the last."""
        v = np.array([self.see(p) for p in pts])
        x, y = np.round(v[:, 0]), np.round(v[:, 1])
        a = np.stack([x, y, np.ones(len(x))], 1)
        plane = np.linalg.lstsq(a, v[:, 2], rcond=None)[0]
        z = plane[0] * self.x + plane[1] * self.y + plane[2]
        n = np.array([-plane[0], plane[1], 1.0])
        n = n / np.linalg.norm(n)
        lx = 0
        if fan:
            ang = lambda px, py: np.arctan2(py - y[0], px - x[0])
            wrap = lambda d: np.mod(d + np.pi, 2 * np.pi) - np.pi
            whole = wrap(ang(x[-1], y[-1]) - ang(x[1], y[1]))
            lx = np.clip(wrap(ang(self.x, self.y) - ang(x[1], y[1])) / (whole if abs(whole) > .02 else .02), 0, 1)
        self.lay(poly(self.h, self.w, list(zip(x, y))), z, np.broadcast_to(n, (self.h, self.w, 3)), lx, np.hypot(self.x - x[0], self.y - y[0]), skin)

    def face(self, p, rows, key, near=6, flip=False, mid=None):
        """Pixels placed by hand, their middle (or `mid`) on the point `p`, `near` px in front of it."""
        cx, cy, cz = self.see(p)
        mx, my = mid or (len(rows[0]) // 2, len(rows) // 2)
        for j, row in enumerate(rows):
            for i, ch in enumerate(row[::-1] if flip else row):
                x, y = round(cx) - mx + i, round(cy) - my + j
                if ch in '. ' or not (0 <= x < self.w and 0 <= y < self.h) or cz + near < self.z[y, x]:
                    continue
                v = key[ch]
                self.hand[y, x], self.shine[y, x] = v if isinstance(v, tuple) else (v, -1)
                self.z[y, x] = cz + near

    def own(self, m):
        """The pixels of the part under the mask `m`, in that part's own forward, up, right (and their slope, the same way)."""
        j, cx, cy, cz = self.held[self.part[m][0]]
        back = self.view @ j.r
        return np.stack([self.x - cx, cy - self.y, np.where(m, self.z - cz, 0)], -1) @ back, self.n @ back

    def light(self):
        """How much light falls on each pixel, -1..1: its slope, then what stands between it and the light."""
        n, solid = self.n.copy(), self.part >= 0
        groups = {}
        for i, s in enumerate(self.skins):
            if s.group:
                groups.setdefault(s.group, []).append(i)
        for ids in groups.values():
            m = np.isin(self.part, ids)
            for _ in range(2):
                total, count = np.zeros_like(n), np.zeros(m.shape)
                for dx, dy in product((-1, 0, 1), repeat=2):
                    on = move(m, dx, dy)
                    total += np.stack([move(n[..., k], dx, dy, 0) for k in range(3)], -1) * on[..., None]
                    count += on
                n = np.where(m[..., None], total / np.maximum(1, count)[..., None], n)
        v = n @ LIGHT / np.maximum(1e-6, np.linalg.norm(n, axis=-1))
        v = v - self.deep * np.clip((self.y - self.foot[1]) / 22 + 1, 0, 1)
        for k in (2, 3, 4):
            hides = move(self.z, k, round(1.3 * k), FAR) > self.z + 1.1 * k + 2.5
            v = np.where(hides & solid, np.minimum(v - .1, .3), v)
        return v

    def paint(self):
        v = self.light()
        cel = Cel(self.w, self.h)
        for i, s in enumerate(self.skins):
            m = self.part == i
            if not m.any():
                continue
            lit = v + (s.grain(self, self.lx, self.ly) if s.grain else 0)
            tone = s.base + sum((lit > b).astype(int) for b in s.steps)
            cel.fill(m, s.ramp, tone)
            if s.over:
                s.over(self, cel, m, v)
        solid = self.part >= 0
        cel.c = np.where(solid, tidy(cel.c, solid, 2), -1)
        names = {}
        group = np.array([names.setdefault(s.group or i, len(names)) for i, s in enumerate(self.skins)] + [-1])[self.part]
        line = np.zeros(solid.shape, bool)
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            step = move(self.z, dx, dy, FAR) - self.z
            line |= solid & (step > np.where(move(group, dx, dy, -1) != group, 1.0, 5))
        low = np.array([RAMP[s.ramp] * 8 + s.line for s in self.skins] + [0])[self.part]
        cel.c = np.where(line, low, cel.c)
        cel.c, cel.glow = np.where(self.hand >= 0, self.hand, cel.c), np.where(self.hand >= 0, self.shine, cel.glow)
        cel.outline()
        return cel
