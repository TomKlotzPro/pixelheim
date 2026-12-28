"""The great foes' workshop, on the great beasts' clay.py: iron turned on a lathe, plates, cloth, blades, and a giant who stands on two legs.
A pose is numbers: where the hips, the hands and the feet are; knees and elbows find their own place."""
import json
import os
from types import SimpleNamespace

import numpy as np

from clay import FAR, LIGHT, Clay, Joint, Skin
from kit import C, INK, RAMP, SIZE, WORLD, grid, move, noise, poly, rng, write

np.seterr(all='ignore')  # the Mac's own matmul cries wolf

HERE = os.path.join(WORLD, 'bosses')
COLUMNS = [('idle', 4, 5), ('walk', 6, 8), ('windup', 3, 6), ('attack', 4, 12), ('hurt', 1, 8), ('roar', 3, 6), ('death', 6, 7)]
CELL, FOOT, YAWS = (144, 128), (71, 110), (.84, -.84)
STEP = .42
LIGHTS = [RAMP['flame'], RAMP['umbra']]  # these shine at night wherever they are


def unit(v):
    v = np.asarray(v, float)
    return v / max(1e-6, np.linalg.norm(v))


def mix(a, b, k):
    return np.asarray(a, float) * (1 - k) + np.asarray(b, float) * k


def along(a, b, front=(1, 0, 0)):
    """A joint at `a` whose up goes to `b`; its forward stays as near `front` as it can."""
    u = unit(np.asarray(b, float) - a)
    s = np.cross(front, u)
    s = unit(s if np.linalg.norm(s) > .05 else np.cross((0, .3, 1), u))
    return Joint(a, np.stack([np.cross(u, s), u, s], 1))


def bend(a, b, la, lb, pole):
    """Between `a` and `b`: the elbow, pushed out towards `pole`, and how far the hand really gets."""
    a, d = np.asarray(a, float), np.asarray(b, float) - a
    far = min(la + lb - .05, max(abs(la - lb) + .05, np.linalg.norm(d)))
    u = unit(d)
    x = (la * la - lb * lb + far * far) / (2 * far)
    p = np.asarray(pole, float)
    p = unit(p - u * (p @ u))
    return a + u * x + p * np.sqrt(max(0, la * la - x * x)), a + u * far


class Foundry(Clay):
    def __init__(self, *a, **k):
        super().__init__(*a, **k)
        self.after = []  # laid once the outline is drawn: (where, how near, colour)

    def surf(self, j, p, n, lx, ly, skin, both=False):
        """Any surface, as points `p` and slopes `n` (own axes), laid from the joint `j`, whose place falls on a whole pixel."""
        sx, sy, sz = self.see(j.at)
        to = self.view @ j.r
        p, n = p.reshape(-1, 3) @ to.T, n.reshape(-1, 3) @ to.T
        n = n / np.maximum(1e-6, np.linalg.norm(n, axis=1))[:, None]
        if both:
            n = np.where(n[:, 2:] < 0, -n, n)
        x, y = np.round(round(sx) + p[:, 0]).astype(int), np.round(round(sy) - p[:, 1]).astype(int)
        on = (x >= 0) & (x < self.w) & (y >= 0) & (y < self.h) & (n[:, 2] > 1e-3)
        z = p[on, 2] + sz
        order = np.argsort(z)
        at = (y * self.w + x)[on][order]

        def flat(v, start=0):
            out = np.full((self.h * self.w,) + v.shape[1:], start, float)
            out[at] = v[order]
            return out.reshape((self.h, self.w) + v.shape[1:])
        zz = flat(z, FAR)
        self.lay(zz > FAR, zz, flat(n[on]), flat(np.asarray(lx, float).reshape(-1)[on]), flat(np.asarray(ly, float).reshape(-1)[on]), skin)
        self.held[-1] = (j, round(sx), round(sy), sz)

    def turn(self, j, prof, skin, squash=(1, 1), sides=0, arc=(-np.pi, np.pi)):
        """Turned on a lathe about the joint's up: `prof`, its (height, radius) from the foot up. `squash`: forward, sideways. lx: the angle, ly: the height."""
        ps, ns, xs, ys = [], [], [], []
        for (u0, r0), (u1, r1) in zip(prof, prof[1:]):
            long = np.hypot(u1 - u0, r1 - r0)
            if long < 1e-6:
                continue
            t = np.linspace(0, 1, int(long / STEP) + 2)[:, None]
            a = np.linspace(arc[0], arc[1], int((arc[1] - arc[0]) * max(r0, r1) * max(squash) / STEP) + 8)[None]
            u, r = u0 + (u1 - u0) * t, r0 + (r1 - r0) * t
            b, k = a, 1
            if sides:
                b = np.round(a / (2 * np.pi / sides)) * 2 * np.pi / sides
                k = np.cos(np.pi / sides) / np.cos(a - b)
            u, r, a, b, k = np.broadcast_arrays(u, r, a, b, k)
            nr, nu = (u1 - u0) / long, -(r1 - r0) / long
            ps.append(np.stack([r * k * np.cos(a) * squash[0], u, r * k * np.sin(a) * squash[1]], -1).reshape(-1, 3))
            ns.append(np.stack([nr * np.cos(b) / squash[0], np.full(a.shape, nu), nr * np.sin(b) / squash[1]], -1).reshape(-1, 3))
            xs.append(a.reshape(-1)), ys.append(u.reshape(-1))
        self.surf(j, np.concatenate(ps), np.concatenate(ns), np.concatenate(xs), np.concatenate(ys), skin, both=arc != (-np.pi, np.pi))

    def cloth(self, f, skin, n=150, lining=None):
        """A sheet of cloth: `f(a, t)` gives its points, `a` 0..1 across, `t` 0..1 down, and where it is whole. lx: a, ly: t.
        `lining`: what its inside is made of, if `a` goes from its left to its right by the back."""
        t, a = np.mgrid[0:1:n * 1j, 0:1:n * 1j]
        p, whole = f(a, t)
        nor = np.cross(np.gradient(p, axis=0), np.gradient(p, axis=1))
        self.surf(Joint(), p[whole], nor[whole], a[whole], t[whole], skin, both=not lining)
        if lining:
            self.surf(Joint(), p[whole], -nor[whole], a[whole], t[whole], lining)

    def plate(self, pts, n, skin):
        """A flat piece with `n` for its slope, whatever its plane is."""
        v = np.array([self.see(p) for p in pts])
        x, y = np.round(v[:, 0]), np.round(v[:, 1])
        plane = np.linalg.lstsq(np.stack([x, y, np.ones(len(x))], 1), v[:, 2], rcond=None)[0]
        n = self.view @ unit(n)
        n = n if n[2] > 0 else -n
        self.lay(poly(self.h, self.w, list(zip(x, y))), plane[0] * self.x + plane[1] * self.y + plane[2] + .6,
                 np.broadcast_to(n, (self.h, self.w, 3)), self.x - x[0], self.y - y[0], skin)

    def blade(self, at, tip, edge, wide, skin, blunt=3, ground=False):
        """A sword's blade from `at` to `tip`, never thinner than half its width however it is turned. `ground`: it goes into the ground there."""
        at, tip = np.asarray(at, float), np.asarray(tip, float)
        if ground and tip[1] < 0:  # planted, it is cut square; at a slant its point only touches
            tip, blunt = at + (tip - at) * at[1] / (at[1] - tip[1]), 0 if unit(tip - at)[1] < -.96 else blunt
        a, b, e = self.see(at), self.see(tip), self.view @ unit(edge)
        a, b = np.array([round(a[0]), round(a[1]), a[2]]), np.array([round(b[0]), round(b[1]), b[2]])
        d = b[:2] - a[:2]
        long = max(1e-6, np.hypot(*d))
        way, q = d / long, np.array([d[1], -d[0]]) / long
        q = -q if q @ (.5, .68) > 0 else q  # q: the side the light falls on
        w = wide * max(.62, abs(e[0] * q[0] - e[1] * q[1]))
        back = b[:2] - way * min(blunt * 1.6, long * .4)
        t = ((self.x - a[0]) * d[0] + (self.y - a[1]) * d[1]) / long ** 2
        for k, n in ((1, LIGHT), (-1, (.55, -.45, .6))):
            m = poly(self.h, self.w, [a[:2], a[:2] + q * w * k, back + q * w * k * .85, b[:2]])
            self.lay(m, a[2] + (b[2] - a[2]) * t + .6, np.broadcast_to(np.array(n, float), (self.h, self.w, 3)), self.x - a[0], self.y - a[1], skin)

    def swoosh(self, at0, aim0, at1, aim1, long, ramp='plaster', tones=(2, 5), wide=6, over=.6):
        """What the eye keeps of a blade that has passed: a thin arc without a line round it, dim where it began, bright where the blade is. `over`: how high it swings."""
        a = np.linspace(0, 1, 41)[:, None]
        aims = mix(aim0, aim1, a) + np.sin(np.pi * a) * (0, over, 0)
        hands = mix(at0, at1, a)
        h, t = (np.array([self.see(p) for p in q]) for q in (hands, hands + aims / np.linalg.norm(aims, axis=1, keepdims=True) * long))
        way = np.gradient(t[:, :2], axis=0)
        n = np.stack([-way[:, 1], way[:, 0]], 1) / np.maximum(1e-6, np.linalg.norm(way, axis=1))[:, None]
        n = n * np.sign(((h - t)[:, :2] * n).sum()) * wide * a ** .8 * np.minimum(1, (1 - a) / .2)
        for cut, tone in ((slice(0, 23), tones[0]), (slice(20, 41), tones[1])):
            self.after.append((poly(self.h, self.w, list(t[cut, :2]) + list((t[cut, :2] + n[cut])[::-1])), t[cut, 2].mean(), C(ramp, tone)))

    def crumble(self, share, seed, keep=()):
        """`share` of what stands so far has gone to dust, from the ground up, but for the parts `keep`."""
        low = np.clip((self.y - self.foot[1] + 60) / 60, 0, 1)
        gone = (noise(self.h, self.w, 3.4, seed, 2.6) * .75 + low * .4 < share * 1.15) & ~np.isin(self.part, keep)
        self.z[gone], self.part[gone], self.hand[gone] = FAR, -1, -1

    def pauldron(self, j, r, skin, trim=None, lames=2, sides=0):
        """A shoulder plate: a cap over `lames` that slide under one another, and its hem."""
        prof, u = [], -.72 * r
        for k in range(lames):
            prof += [(u, r * (1.02 - .05 * k)), (u + .5 * r / lames, r * (1.0 - .1 * k)), (u + .5 * r / lames, r * (.9 - .1 * k))]
            u += .5 * r / lames
        self.turn(j, [(-.72 * r, r * .8)] + prof + [(r * .3, r * .66), (r * .56, r * .36), (r * .66, 0)], skin, sides=sides)
        if trim:
            self.turn(j, [(-.86 * r, r * .9), (-.86 * r, r * 1.1), (-.66 * r, r * 1.1), (-.66 * r, r * .9)], trim)

    def paint(self):
        cel = super().paint()
        for i, s in enumerate(self.skins):
            if getattr(s, 'shines', False):
                cel.glow = np.where((self.part == i) & (self.hand < 0), cel.c, cel.glow)
        cel.glow = np.where(cel.a & (self.hand < 0) & np.isin(cel.c // 8, LIGHTS), cel.c, cel.glow)
        for m, z, c in self.after:
            m = m & ((cel.c < 0) | (z > self.z))
            cel.c[m], cel.glow[m] = c, c if c // 8 in LIGHTS else -1
        return cel


class Lit(Skin):
    """A matter that shines by itself, day and night."""
    shines = True

    def like(self, **new):
        return Lit(**dict(self.__dict__, **new))


def chipped(clay, cel, m, v):
    """The ridge between two faces of a rock catches the light where the lower one falls into shade."""
    for dx, dy in ((0, -1), (-1, 0)):
        there = np.roll(clay.facet, (dy, dx), (0, 1)) != clay.facet
        same = np.roll(clay.part, (dy, dx), (0, 1)) == clay.part
        cel.shade(m & there & same & (np.roll(v, (dy, dx), (0, 1)) < v - .2) & (v > .1), 1)


def rivets(every, *rows):
    """Rivets round a turned piece: one every `every` of a turn, at these heights; each a light with a dark under it."""
    def over(clay, cel, m, v):
        a = np.abs(np.mod(clay.lx / every + .5, 1) - .5)
        for u in rows:
            near = m & (np.abs(clay.ly - u) < .75)
            best = near & (a * every <= np.minimum(move(np.where(near, a, 9), 1, 0, 9), move(np.where(near, a, 9), -1, 0, 9)) * every) & (a < .3)
            best &= ~move(best, 0, 1)
            cel.shade(m & move(best, 0, 1), -1)
            cel.shade(best, 1)
    return over


def stained(ramp, much, seed, then=None):
    """Another matter has taken `much` of it, in patches that run down: rust, verdigris, moss, soot."""
    def over(clay, cel, m, v):
        if then:
            then(clay, cel, m, v)
        held = clay.held[clay.part[m][0]]
        cx, cy = held[1:3] if held else (int((clay.x - clay.lx)[m][0]), int((clay.y - clay.ly)[m][0]))
        patch = np.roll(noise(clay.h, clay.w, 7, seed, 5), (cy, cx), (0, 1)) > 1 - much
        patch |= np.roll(patch, 2, 0) & (np.mod(clay.x - cx, 5) == seed % 5)
        cel.fill(m & patch, ramp, np.clip(cel.c % 8, 0, SIZE[RAMP[ramp]] - 3))
    return over


def flame(i, size, high):
    """A drop of fire, `size` across and `high` tall, as rows for `face`: lighter towards its heart, its tip blown about by the frame `i`."""
    w, h = 2 * int(np.ceil(size)) + 3, high + 2
    y, x = np.mgrid[0:h, 0:w].astype(float)
    t = np.clip((h - 1 - y) / high, 0, 1)  # 0 at its foot, 1 at its tip
    sway = np.sin(i * 1.9 + t * 3.2) * 2 * t ** 1.6
    half = size * np.where(t < .3, np.sqrt(np.clip(1 - ((.3 - t) / .34) ** 2, 0, 1)), np.clip((1 - t) / .7, 0, 1) ** .72)
    deep = half + np.where(t > .45, np.sin(x * 1.7 + i * 2.1) * size * .16, 0) - np.abs(x - (w - 1) / 2 - sway)
    return [''.join('.12345'[k] for k in r) for r in np.where(deep < 0, 0, 1 + np.digitize(deep, [size * k for k in (.16, .3, .5, .74)]))]


FIRE = dict({n: (C('flame', int(n) - 1),) * 2 for n in '12345'}, k=INK, K=(INK, INK), j=C('jet', 1), J=C('jet', 0), x=(C('tile', 1), C('tile', 1)))


def giant(m, hip=(0, 0, 0), lean=0, roll=0, twist=0, feet=((0, 0), (0, 0)), hands=None, poles=((-1, -.2, .8), (-1, -.2, -.8)), nod=0, look=0, tilt=0, fall=0, side=0, turn=0,
          sink=0, knees=((1, 0, .25), (1, 0, -.25)), **_):
    """Where everything is on a figure of the measures `m`. Right first, then left. `fall`: it tips on its back (or, below 0, on its face)."""
    g = SimpleNamespace()
    g.root = Joint((0, -sink, 0)).to(0, 0, 0, yaw=turn, pitch=fall, roll=side)
    g.hips = g.root.to(hip[0], m['hip'] + hip[1], hip[2], roll=roll * .4)
    g.waist = g.hips.to(0, m['spine'] * .3, 0, pitch=-lean * .6, yaw=twist * .5, roll=roll * .3)
    g.chest = g.waist.to(0, m['spine'] * .7, 0, pitch=-lean * .4, yaw=twist * .5, roll=roll * .3)
    g.head = g.chest.to(*m['neck'], pitch=lean * .7 - nod, yaw=look, roll=tilt)
    g.legs, g.arms = [], []
    for n, k in ((0, 1), (1, -1)):
        fwd, up = feet[n][:2]
        wide = feet[n][2] if len(feet[n]) > 2 else 0
        foot = g.root.to(fwd, up + m['ankle'], (m['stance'] + wide) * k, yaw=.16 * k, pitch=feet[n][3] if len(feet[n]) > 3 else 0)
        top = g.hips(0, 0, m['hips'] * k)
        knee, _ = bend(top, foot.at, m['leg'][0], m['leg'][1], g.root.r @ np.array(knees[n], float))
        g.legs.append(SimpleNamespace(top=top, knee=knee, foot=foot))
        f, u, s = m['shoulder']
        shoulder = g.chest(f, u, s * k)
        elbow, hand = bend(shoulder, g.root(*hands[n]), m['arm'][0], m['arm'][1], g.root.r @ np.array(poles[n], float))
        g.arms.append(SimpleNamespace(at=shoulder, elbow=elbow, hand=hand))
    return g


def shoulder(g, n, k):
    """Where a shoulder plate sits: it follows the arm up, so that a lifted arm shows its cap."""
    arm, r = g.arms[n], g.chest.r
    return along(arm.at, arm.at + unit(r[:, 1] * .95 + r[:, 2] * k * .5 - unit(arm.elbow - arm.at) * .8), front=r[:, 0])


def step(i, long, high):
    """The walk's `i` of six: how far each foot is, how it is lifted, the body's fall on the leg that lands."""
    go = i / 6 * 2 * np.pi
    c = np.cos(go)
    return SimpleNamespace(c=c, feet=((long * c, max(0, np.sin(go + np.pi)) * high), (-long * c, max(0, np.sin(go)) * high)), side=1 if i < 3 else -1, beat=i % 3)


def planted(i, pace, high):
    """The feet at the walk's `i` of six, each set down `pace` before the hips, going back as fast as the giant goes on, and lifted as far behind them."""
    foot = lambda u: (pace - u * pace / 1.5, 0) if u <= 3 else ((u - 4.5) * pace / 1.5, np.sin(np.pi * (u - 3) / 3) * high)
    return foot(i), foot((i + 3) % 6)


def sheet(name, draw, pose, cell=CELL, foot=FOOT, only=None, head=None, lamp=None, pace=None):
    """`draw(clay, away, anim, i, **pose(anim, i))` gives its cel. `head`: the row its head begins on, where something grows higher.
    `lamp`: where a frame holds a light, a row a facing, {column: [x, y, 'warm']}. `pace`: that of a walk whose feet are `planted`."""
    rows = []
    for away, yaw in enumerate(YAWS):
        row = []
        for anim, n, _ in COLUMNS:
            for i in range(n):
                if only and anim not in only:
                    continue
                cel = draw(Foundry(cell[0], cell[1], foot, yaw), away, anim, i, **pose(anim, i))
                if cel.a[0].any() or cel.a[-1].any() or cel.a[:, 0].any() or cel.a[:, -1].any():
                    print(name, anim, i, ('towards', 'away')[away], 'touches its border')
                row.append(cel)
        rows.append(row)
    if not only:
        facts(name, rows, grid(os.path.join(HERE, name), rows), head, lamp, pace * 2 * np.cos(YAWS[0]) / 3 if pace else 7, foot)
    return rows


def facts(name, rows, line, head=None, lamp=None, stride=7, foot=FOOT):
    """bosses.json: the cell, the foot on the ground line, each movement's columns and pace, what a sword hits, how high it flies (none does)."""
    path = os.path.join(HERE, 'bosses.json')
    about = json.load(open(path, encoding='utf-8')) if os.path.exists(path) else {}
    at, columns = 0, {}
    for anim, n, fps in COLUMNS:
        columns[anim] = {'at': at, 'frames': n, 'fps': fps, 'loop': anim in ('idle', 'walk')}
        at += n
    stands = rows[0][0].a
    high, across = np.nonzero(stands.any(1))[0], np.nonzero(stands[40:].any(0))[0]
    wide = min(56, across[-1] - across[0] + 1)
    top = int(high[0]) if head is None else head
    about[name] = {'cell': CELL, 'foot': [foot[0] + 1, foot[1] + 2], 'rows': ['towards', 'away'], 'columns': columns,
                   'body': [int(foot[0] + 1 - wide // 2), top + 8, int(wide), foot[1] - top - 8], 'lift': 0, 'stride': round(stride, 1)}
    if head is not None:
        about[name]['head'] = head
    if lamp is not None:
        about[name]['lamp'] = [[row.get(n) for n in range(at)] for row in lamp]
    if line:
        about[name]['line'] = line
    write(path, about)
