"""The beasts one meets first, small and alive: a sheet each, `assets/world/beasts/<kind>.png` (and `_lit.png`), and their measures in beasts.json.
`python beasts.py [slime wolf ...]` draws them all, or only those named. Row 0 comes towards us, row 1 goes away; both go right.

A beast is a function (row, act, frame) -> Cel. What is soft (jellies, bodies, limbs, tails) is a shape with a weight,
posed by numbers; what one looks in the eye (heads, faces, what they carry) is placed by hand, a letter a pixel.
"""
import json
import os
import sys
import numpy as np
from kit import *

HERE = os.path.join(WORLD, 'beasts')
FIGHT = (('idle', 4, 5, True), ('walk', 6, 10, True), ('windup', 2, 6, True), ('attack', 3, 12, False), ('hurt', 1, 8, False), ('death', 5, 9, False))
PET = (('idle', 4, 4, True), ('walk', 6, 9, True), ('sleep', 2, 1.5, True))
FARM = (('idle', 2, 2, True), ('walk', 4, 7, True), ('sleep', 2, 1.5, True))
BIRD = FARM + (('fly', 4, 14, True),)
HOP, FLOAT = ('walk', 'attack'), ('idle', 'walk', 'windup', 'attack', 'hurt')


# ---------------------------------------------------------------- forms

class Stage:
    """One frame: a cell, its middle and its ground."""

    def __init__(self, n=48, ground=39):
        self.n, self.mid, self.floor = n, n / 2 - .5, ground - 1  # floor: the last row of the body, the outline lies under it
        self.c = Cel(n, n)
        self.hand = np.zeros((n, n), bool)  # the pixels placed one by one
        self.y, self.x = np.mgrid[0:n, 0:n].astype(float)

    def limb(self, *pts):
        """A shape round a path of (x, y, thickness)."""
        m = np.zeros((self.n, self.n), bool)
        if len(pts) == 1:
            pts = pts * 2
        for (x0, y0, r0), (x1, y1, r1) in zip(pts, pts[1:]):
            steps = max(1, int(np.hypot(x1 - x0, y1 - y0) * 2))
            for i in range(steps + 1):
                k = i / steps
                m |= (self.x - x0 - (x1 - x0) * k) ** 2 + (self.y - y0 - (y1 - y0) * k) ** 2 <= (r0 + (r1 - r0) * k) ** 2
        return m

    def blob(self, cx, cy, rx, ry):
        return ellipse(self.n, self.n, cx, cy, rx, ry)

    def poly(self, *pts):
        return poly(self.n, self.n, pts)

    def dome(self, cx, w, h, y0, lean=0., under=0., peak=2.9, sway=0.):
        """Something soft that sits: `w` wide, `h` high, its last row `y0`; `under`: how round it is beneath (1: in the air)."""
        t = (y0 - self.y + .5) / h
        k = np.clip(t, 0, 1)
        half = w / 2 * np.sqrt(np.clip(1 - k ** peak, 0, 1))
        low = .22 + .28 * under
        half = half * np.where(k < low, np.sqrt(np.clip(1 - ((low - k) / low) ** 2 * (.3 + .7 * under), 0, 1)), 1)
        mid = cx + lean * k ** 1.4 + sway * np.sin(k * 5)
        m = (np.abs(self.x - mid) <= half) & (t > 0) & (t <= 1)
        m = smooth(m, 2 if w > 14 else 1, under < .3) & (self.y <= y0)
        return m & ((self.y < y0) | move(m, 1, 0) & move(m, -1, 0)) if under < .3 else m

    def form(self, m, ramp, tones=(4, 3, 2, 1), cuts=(.18, .6, .86), before=1):
        """A shape in flat tones, lit from the upper left. `before`: by how much it darkens what it stands before."""
        self.c.shade(grow(m) & ~m, -before)
        r = lit(m)
        t = np.select([r < cuts[0], r < cuts[1], r < cuts[2]], tones[:3], tones[3])
        code = tidy(np.where(m, t, -1), m, 2)
        self.c.fill(m, ramp, np.clip(code, 0, None))
        self.hand &= ~m

    def map(self, x, y, rows, key, before=0):
        """Pixels placed by hand. `before`: by how much it darkens what it stands before."""
        rows = [r for r in rows.split('\n') if r.strip()] if isinstance(rows, str) else rows
        own = Cel(self.n, self.n)
        own.map(round(x), round(y), rows, key)
        self.c.shade(grow(own.a) & ~own.a, -before)
        self.c.map(round(x), round(y), rows, key)
        self.hand |= own.a

    def done(self):
        c = self.c
        soft = c.a & ~self.hand & (c.glow < 0)
        c.c = np.where(soft, tidy(c.c, soft), c.c)
        c.c[self.floor + 1:] = -1  # nothing goes under the ground
        c.outline()
        assert not (c.a[0].any() or c.a[-1].any() or c.a[:, 0].any() or c.a[:, -1].any()), 'a frame touches the border of its cell'
        return c


def lit(m, reach=26):
    """0 where a shape meets the light, 1 where it leaves it."""
    near, far, a, b = np.zeros(m.shape), np.zeros(m.shape), m, m
    for k in range(1, reach):
        a, b = a & move(m, k, k), b & move(m, -k, -k)
        near, far = near + a, far + b
        if not a.any() and not b.any():
            break
    return (near + .5) / (near + far + 1)


def smooth(m, r, sits):
    """The edge of something soft: no spur, no notch. What `sits` is flat below."""
    for _ in range((r + 1) * sits):
        m = m | move(m, 0, 1)
    disc = [(x, y) for x in range(-r, r + 1) for y in range(-r, r + 1) if x * x + y * y <= r * r + 1]
    core = np.all([move(m, x, y) for x, y in disc], axis=0)
    return np.any([move(core, x, y) for x, y in disc], axis=0)


def shrink(m, by=1):
    for _ in range(by):
        m = ~grow(~m)
    return m


# ---------------------------------------------------------------- the slime

LETTER = {  # what it ate: a letter, stamped, never delivered; flat, then tipped one way and the other
    0: ('wwwwwwrrw', 'wvvvwwrrw', 'wwwwwwwww', 'wvvvvwwwu', 'uuuuuuuuu'),
    1: ('......wrr', '...wwwwrr', 'wwwvvwwww', 'wvvwwvwww', 'wwvvwwwuu', 'wwwuuuu..', 'uu.......'),
    -1: ('www......', 'wvvwww...', 'wwwvwwwrr', 'wvvwwwwrr', 'uuwvvwwww', '..uuuwwww', '.......uu'),
}
BACK = {  # and its other side, sealed
    0: ('wwwwwwwww', 'wvwwwwwvw', 'wwvrrrvww', 'wwwvrvwwu', 'uuuuuuuuu'),
    1: ('......www', '...wwwwvw', 'wwwwwwvww', 'wvvrrvwww', 'wwwvrwwuu', 'wwwuuuu..', 'uu.......'),
    -1: ('www......', 'wvwwww...', 'wwvwwwwww', 'wwwvrrvvw', 'uuwwrvwww', '..uuuwwww', '.......uu'),
}
GOO = {'w': C('plaster', 5), 'v': C('plaster', 2), 'u': C('plaster', 3), 'r': C('red', 2), 'k': INK, 'W': C('plaster', 5),
       'd': C('jelly', 0), 'l': C('jelly', 4), 'm': C('red', 1), 'M': C('red', 3)}
EYES = {  # the near one, the far one
    'sly': (('dddd', 'WWkk', 'WWkk', '.WW.'), ('ddd', 'Wkk', 'Wkk', '.W.')),
    'open': (('.WW.', 'WWkk', 'WWkk', '.WW.'), ('.W.', 'Wkk', 'Wkk', '.W.')),
    'wide': (('.WWW.', 'WWWWW', 'WWkWW', 'WWWWW', '.WWW.'), ('.WW.', 'WWWW', 'WkWW', 'WWWW', '.WW.')),
    'cross': (('kk...', 'WWkk.', 'WWkkk', '.WWW.'), ('..kk', 'kkkW', 'WkkW', '.WW.')),
    'shut': (('kkll', 'llkk', 'kkll'), ('llk', 'kkl', 'llk')),
    'ouch': (('kll.', 'lkkl', '.llk', 'lkkl', 'kll.'), ('.llk', 'lkkl', 'kll.', 'lkkl', '.llk')),
    'glad': (('.kk.', 'kllk'), ('.k.', 'klk')),
}
SPECKS = {'open': ('WW.WW', 'Wk.Wk'), 'cross': ('kW.Wk', 'Wk.kW'), 'shut': ('.....', 'kk.kk'), 'wide': ('WW.WW', 'kW.kW')}  # the eyes of a small one
MOUTH = {
    'smile': ('k..k', '.kk.'),
    'smirk': ('...k', 'kkk.'),
    'oh': ('.kk.', 'kmmk', 'kmmk', '.kk.'),
    'maw': ('.kkkkkkkk.', 'kWkWkkWkWk', 'kkkkkkkkkk', 'kkmmmmmmkk', 'kmMMMMMMmk', '.kmMMMMmk.', '..kkkkkk..'),
    'roar': ('..kkkkkkk..', '.kWkkkkkWk.', 'kkkkkkkkkkk', 'kkkkkkkkkkk', 'kkmmmmmmmkk', 'kmMMMMMMMmk', '.kmMMMMMmk.', '..kkkkkkk..'),
    'wave': ('......', '.kk.kk', 'k..k..'),
}


def jelly(s, m, ramp, heart, r=(4.2, 7.5)):
    """Light goes in at the upper left, gathers in the heart of the thing and comes out below."""
    c, skin, deep = s.c, m & ~shrink(m), shrink(m, 2)
    c.fill(m, ramp, 2)
    d = np.hypot(s.x - heart[0], (s.y - heart[1]) * 1.25)
    c.fill(deep & (lit(m) > .12) & (d > r[1] + 1.5) & (s.y < heart[1]), ramp, 1)
    c.fill(deep & (d < r[1]), ramp, 3)
    c.fill(deep & (d < r[0]), ramp, 4)
    c.fill(skin, ramp, 3)
    low = skin | (m & ~move(m, 0, -2 if r[0] > 3 else -1))
    c.fill(low & (lit(m) > .62), ramp, 4)
    c.fill(skin & (lit(m) < .1), ramp, 4)
    tone = np.where(m, c.c - C(ramp, 0), 0)  # at night the heart shines, and the rest only as much as it lets through
    c.glow = np.where(m, C(ramp, 0) + np.where(deep & (d < r[0]), 4, np.where(d < r[1], np.minimum(tone, 3), np.maximum(tone - 1, 0))), c.glow)


SLIME = {  # w, h, lean, up, under, dx, eyes, mouth, letter (across, up, tilt)
    'idle': [(20, 15, 0, 0, 0, 0, 'sly', 'smile', (-3, 6, 0)), (21, 14, .8, 0, 0, 0, 'sly', 'smile', (-3, 5, 0)),
             (20, 15, 0, 0, 0, 0, 'sly', 'smile', (-3, 6, 0)), (19, 16, -.8, 0, 0, 0, 'sly', 'smile', (-3, 7, 0))],
    'walk': [(24, 11, -1, 0, 0, -1, 'open', 'smirk', (-5, 6, 0)), (16, 19, 4, 1, .4, 0, 'open', 'smile', (-3, 8, 1)),
             (18, 16, 2, 7, 1, 1, 'open', 'oh', (-4, 6, 1)), (17, 17, -1, 5, 1, 1, 'open', 'oh', (-4, 7, -1)),
             (27, 9, 0, 0, 0, 0, 'glad', 'smile', (-8, 6, 0)), (18, 17, 0, 0, 0, 0, 'open', 'smile', (-2, 7, 0))],
    'windup': [(23, 22, -7, 0, 0, 1, 'cross', 'maw', (3, 7, -1)), (22, 24, -8, 0, 0, 1, 'cross', 'roar', (3, 7, -1))],
    'attack': [(25, 15, 9, 4, .8, 1, 'cross', 'roar', (-8, 7, 1)), (30, 9, 3, 0, 0, 3, 'shut', 'wave', (-10, 6, 0)), (23, 13, 2, 0, 0, 3, 'sly', 'smile', (-4, 6, 0))],
    'hurt': [(25, 13, -6, 0, 0, -1, 'ouch', 'wave', (8, 6, -1))],
}


def slime_like(row, act, i, ramp='jelly', k=1., letter=True):
    s = Stage()
    if act == 'death':
        return slime_end(s, row, i, ramp, k, letter)
    w, h, lean, up, under, dx, eyes, mouth, (lx, ly, tilt) = SLIME[act][i]
    w, h, lean, up = w * k, h * k, lean * k, round(up * k)
    cx, y0 = s.mid + dx * k, s.floor - up
    m = s.dome(cx, w, h, y0, lean, under)
    tilted = lambda y: cx + lean * max(0., min(1., (y0 - y) / h)) ** 1.4
    jelly(s, m, ramp, (tilted(y0 - h * .3) + 1, y0 - h * .3), (4.2, 7.5) if k > .7 else (1.3, 3.4))
    top = int(np.where(m.any(1))[0][0])
    if letter:
        rows = (BACK if row else LETTER)[tilt]
        x, y = round(tilted(y0 - ly + 2) + lx - 4), y0 - ly
        keep = Cel(48, 48)
        keep.map(x, y, rows, GOO)
        inside = keep.a & shrink(m)
        s.c.c = np.where(inside, keep.c, s.c.c)
        s.c.glow = np.where(inside, -1, s.c.glow)
        s.hand |= inside
    if act != 'attack' or i != 1:  # the light on its skin
        j = top + max(2, round(h * .16))
        left = int(np.where(m[j])[0][0]) + 2
        for x, y in ((left, j + 1), (left, j + 2), (left + 1, j), (left + 1, j + 1)) if k > .7 else ((left, top + 1), (left + 1, top)):
            s.c.dot(x, y, C(ramp, 5))
    rising = .2 + .14 * i if act == 'idle' else .5  # a bubble goes up through one who sits
    for x, y in ((-7, .28), (7, rising), (6, .22))[:3 if act != 'idle' else 2] if k > .7 else ():
        bx, by = round(tilted(y0 - h * y) + x * w / 20), round(y0 - h * y)
        if shrink(m, 1)[by, min(47, bx)] and s.c.c[by, bx] // 8 == RAMP[ramp]:
            s.c.dot(bx, by, C(ramp, 5)); s.c.dot(bx, by + 1, C(ramp, 4))
    if row == 0:
        slime_face(s, m, tilted, top, h, eyes, mouth, k)
    if act == 'attack' and i == 1:
        for x, y, r in ((-16, 4, 1.2), (16, 9, 1.5), (18, 4, 1.), (11, 13, 1.)):
            s.form(s.blob(cx + x, y0 - y, r, r), ramp, (5, 4, 3, 2))
    return s.done()


def slime_face(s, m, tilted, top, h, eyes, mouth, k):
    y = top + max(2, round(h * .2))
    edge = int(np.where(m[y + 1])[0][-1])
    if k > .7:
        near, far = EYES[eyes]
        x = min(round(tilted(y + 2) + 2.5), edge - 2 - len(far[0]))
        s.map(x - len(near[0]), y, near, GOO)
        s.map(x + 2, y, far, GOO)
        lips = MOUTH[mouth]
        s.map(x + 1 - len(lips[0]) // 2, y + len(near), lips, GOO)
    else:
        x, y = min(round(tilted(y + 1)) + 1, edge - 3), y - (h < 6)
        s.map(x - 3, y, SPECKS['shut' if eyes in ('ouch', 'glad') else eyes if eyes in SPECKS else 'open'], GOO)
        s.map(x - 1, y + 2 + (h > 6), {'oh': ('kk', 'kk'), 'maw': ('kkk', 'kMk'), 'roar': ('kkk', 'kMk', '.k.')}.get(mouth, ('kk',)), GOO)


def slime_end(s, row, i, ramp, k, letter):
    cx, y0 = s.mid, s.floor
    paper = lambda x, y, tilt: s.map(cx + x, y0 - y, (BACK if row else LETTER)[tilt], GOO) if letter else None
    if i == 0:
        m = s.dome(cx, 27 * k, 11 * k, y0, -3 * k)
    elif i == 1:
        m = s.dome(cx, 23 * k, 21 * k, y0, 0, .4)
    elif i == 2:
        m = s.dome(cx, 27 * k, 6 * k, y0)
    else:
        m = s.dome(cx, (25 if i == 3 else 19) * k, (4 if i == 3 else 3) * k, y0)
    jelly(s, m, ramp, (cx + 1, y0 - 4 * k), (4.2 * k, 8 * k))
    top = int(np.where(m.any(1))[0][0])
    if i < 2:
        paper(-8 if i else 3, 6, 0)
        if row == 0:
            slime_face(s, m, lambda y: cx - (2 if i == 0 else 0), top, 14, 'shut' if i == 0 else 'wide', 'wave' if i == 0 else 'oh', k)
    if i == 2:
        for a, d, r in ((-2.7, 14, 1.8), (-2.2, 17, 1.4), (-1.6, 13, 2), (-1.1, 18, 1.5), (-.5, 14, 1.9), (-1.9, 22, 1), (-.8, 21, 1)):
            s.form(s.blob(cx + np.cos(a) * d * k * 1.1, y0 - 3 + np.sin(a) * d * k, r, r), ramp, (5, 4, 3, 2))
        paper(-4, 17, 1)
    if i == 3:
        for x, y, r in ((-17, 1, 1.3), (17, 2, 1.5), (-13, 7, 1), (14, 9, 1)):
            s.form(s.blob(cx + x * k, y0 - y * k, r, r), ramp, (5, 4, 3, 2))
        paper(-4, 8, -1)
    if i == 4:
        paper(-4, 5, 0)
    return s.done()


def slime(row, act, i):
    return slime_like(row, act, i)


def slime_small(row, act, i):
    return slime_like(row, act, i, k=.52, letter=False)


# ---------------------------------------------------------------- what goes on four legs

class Pose:
    """Where a body on four legs is: hip, shoulder and head (across from the middle, up from the ground), its feet, its tail."""

    def __init__(self, hip, sho, head, feet, tail, face='calm', bristle=0, up=0, dx=0, flat=False):
        self.hip, self.sho, self.head, self.feet, self.tail = hip, sho, head, feet, tail
        self.face, self.bristle, self.up, self.dx, self.flat = face, bristle, up, dx, flat


STRIDE = {6: ((4, 0), (1.3, 0), (-1.6, 0), (-4, 1), (0, 3), (3.4, 2)), 4: ((3, 0), (0, 0), (-3, 1), (0, 2))}


def stride(i, frames, reach=1.):
    """The four feet (near fore, far fore, near hind, far hind) `i` frames into a step: (forward, up)."""
    way = STRIDE[frames]
    half = frames // 2
    at = lambda k: (way[k % frames][0] * reach, way[k % frames][1])
    return at(i), at(i + half), at(i + half), at(i)


def on_four(s, row, p, skin):
    """Draws the pose. Coming towards us its fore end is the nearer; going away, its hind end, and we see the back of its head."""
    ramp, back = skin['ramp'], row == 1
    fore, hind = (3, 0) if back else (0, 2)
    if p.flat:
        fore = hind = 0
    X = lambda x: s.mid + x + p.dx
    Y = lambda y: s.floor - y - p.up
    hx, hy, sx, sy = X(p.hip[0]), Y(p.hip[1] + hind * .6), X(p.sho[0]), Y(p.sho[1] + fore * .6)
    rh, rw, rc = skin['round']
    if back:
        rh, rc = rh + .4, rc - .4
    far = (-2 if back else 2, 2)
    legs = []
    for k in range(4):
        fx, fy = p.feet[k ^ 1 if back else k]  # from behind, the two sides change places
        front, away = k < 2, k % 2 == 1
        ox, oy = far if away and not p.flat else (0, 0)
        px, py = X(fx + ox), Y(fy + (fore if front else hind) + oy) if not (p.up and fy == 0) else Y(fy)
        a, b, e = skin['leg']
        if front:
            jx, jy = sx + 1 + ox * .6, sy + rc * .35 - oy * .5 + skin.get('belly', 0)
            kx, ky = (jx + px) / 2 + skin.get('knee', .6), (jy + py) / 2
        else:
            jx, jy = hx - .5 + ox * .6, hy + rh * .2 - oy * .5 + skin.get('belly', 0)
            kx, ky = px * .72 + jx * .28 - skin.get('hock', 1.6), py * .55 + jy * .45
            a = a * skin.get('thigh', 1.35)
        leg = s.limb((jx, jy, a), (kx, ky, b), (px, py - e, e))
        paw = s.limb((px, py - .6, 1.), (px + skin['paw'], py - .6, 1.))
        legs.append((away, front, leg, paw))

    def lay(away, front):
        for aw, fr, leg, paw in legs:
            if aw == away and fr == front:
                t = skin.get('tones', (4, 3, 2, 1))
                low = 1 if aw else 0
                s.form(leg, skin.get('stocking', ramp), [q - low for q in skin.get('legtones', t)], (.12, .5, .8))
                s.form(paw, skin.get('hoof', ramp), [q - low for q in skin.get('paws', t)], (0, .62, 1))  # so small: two tones

    def tail():
        t = s.limb(*[(X(x), Y(y + hind * .6), r) for x, y, r in p.tail])
        s.form(t, skin.get('tail', ramp), skin.get('tones', (4, 3, 2, 1)), (.2, .55, .85))
        if 'tip' in skin:
            x, y, r = p.tail[-1]
            m = s.blob(X(x), Y(y + hind * .6), r + 1.3, r + 1.3) & t
            s.c.fill(m, *skin['tip'])

    def trunk():
        m = s.limb((hx, hy, rh), ((hx + sx) / 2, (hy + sy) / 2 + skin.get('sag', -.4), rw), (sx, sy, rc))
        if skin.get('tufts'):
            m |= skin['tufts'](s, hx, hy, sx, sy, rh, rc, p.bristle)
        s.form(m, ramp, skin.get('tones', (4, 3, 2, 1)), skin.get('cuts', (.2, .55, .84)))
        if skin.get('coat'):
            skin['coat'](s, m, hx, hy, sx, sy, row)
        return m

    def head():
        face = p.face if not back else ('back' if 'back_' + p.face not in skin['heads'] else 'back_' + p.face)
        rows, (ax, ay) = skin['heads'][face]
        nx, ny = X(p.head[0]), Y(p.head[1] + fore * .8)
        if skin.get('neck'):
            a, b = skin['neck']
            n = s.limb((sx + 1, sy - 1, a), (nx, ny, b))
            t = skin.get('tones', (4, 3, 2, 1))
            s.form(n, ramp, (t[1], t[1], t[2], t[3]), (.25, .55, .85), 0)
        s.map(nx - ax, ny - ay, rows, skin['key'], 1)

    if back:
        head(); lay(True, True); lay(False, True); lay(True, False); trunk(); lay(False, False); tail()
    else:
        tail(); lay(True, False); lay(True, True); lay(False, False); trunk(); lay(False, True); head()


# ---------------------------------------------------------------- the wolves

def fur(ramp, **more):
    k = {str(t): C(ramp, t) for t in range(6)}
    k.update({'k': INK, 'n': INK, 'o': C('hair', 1), 'O': C('hair', 0), 'y': (C('flame', 2), C('flame', 3)), 'Y': (C('flame', 3), C('flame', 4)),
              'w': C('plaster', 5), 'r': C('red', 3), 'R': C('red', 1), 'b': C('blue', 2), 'B': C('blue', 1), 'g': C('flame', 2)})
    k.update(more)
    return k


WOLF = {  # rows, and where the neck enters
    'calm': ('''
...3....3........
..43...43........
..4o2..4o2.......
..3oo2.3oo2......
.43332333322.....
.43333333332.....
443kk333kk322....
443yyk33yyk332...
444333333333332nn
.44433333333334nn
.554k44444444444.
.5555kkkkkkkkkk..
..55555wbbbwbb...
...5555bBgbbBb...
.......bBbbb.b...
........b.bBb....
...........b.....''', (5, 8)),
    'snarl': ('''
32...............
4332..32.........
.43322.4332......
..1433221332.....
.433333333332....
4kk333333k2222...
44kkk33kkk3222nn.
44yyk33yyk3322nn.
4443333323233334.
.4443332323344444
.5544wkwkwkwkwkw4
..55RRRRRRRRRRRR.
...5wkwkwkwkwkw..
....55544444444..''', (5, 8)),
    'bite': ('''
32...........nn..
4332..32...33nn..
.43322.4323333334
..14332213333344k
.433333333333kw..
4kk333kk333444kw.
44yk333yk44kkw...
4433333344kRR....
.443333kkRRRR....
.5544kkwRRRrr....
..55kkRRrrrrr.w..
...55kRrrrrk.wk..
....55kkkkkkkkk..
.....5555554444..''', (5, 8)),
    'shut': ('''
32...............
4332..32.........
.43322.4332......
..1433221332.....
.433333333332....
.4333333333322...
433333333333332..
44kkk333kkk33322.
444333333333332nn
.55444444433333nn
..5555555555554..
...55kkkkkkkkkk..
....5555rr444....
.........rr......''', (5, 8)),
    'ow': ('''
32...............
4332..32.........
.43322.4332......
..1433221332.....
.433333333332....
4k3333333k322....
44kk333kk33322...
4k333333kk333322.
444333333333332nn
.55444444433333nn
..5555555555554..
...55kkkkkkkkkk..
....5555rr444....
.........rr......''', (5, 8)),
    'back': ('''
...2....2........
..21....21.......
..211..211.......
..2111.2111......
.32221222211.....
.3322112222211...
33222112222222nn.
33322112222221n..
3333221122221....
.333322122211....
..3333222221.....
...33332222......''', (5, 8)),
}


def hackles(s, hx, hy, sx, sy, rh, rc, bristle):
    """Fur that stands: a few tufts at the nape and the thigh, all along the back before it springs."""
    m = s.poly((hx - rh + .5, hy - 1), (hx - rh - 1.6, hy + 3), (hx - rh + 3, hy + 3))
    m |= s.poly((sx - 1, sy + rc - 2), (sx + 1, sy + rc + 1.6), (sx + 3.5, sy + rc - 2))
    along = np.array([hx - sx, hy - sy]) / np.hypot(hx - sx, hy - sy)
    out = np.array([-along[1], along[0]])  # straight off the back
    tufts = 3 if bristle else 2
    for k in range(tufts):
        a = (k + .25) / (tufts if bristle else 4)
        foot = np.array([sx - 1, sy]) + (np.array([hx, hy]) - (sx, sy)) * a + out * ((rc + (rh - rc) * a) - 1)
        tip = foot - (.6 + bristle * .2, 2.4 + bristle * (1 - a * .3))  # up, however the back slopes
        m |= s.poly(foot - along * 1.6, tip, foot + along * 2.2)
    return m


def ruff(s, m, hx, hy, sx, sy, row):
    ramp = 'pelt' if s.kind == 'wolf' else 'hoar'
    if row == 0:  # the pale chest
        s.c.fill(m & s.poly((sx + 1, sy - 1), (sx + 6, sy - 2), (sx + 5, sy + 5), (sx + 2, sy + 3), (sx + 1, sy + 5), (sx - 1, sy + 2)), ramp, 4)
    under = m & ~move(m, 0, -2) & (s.x > hx + 3) & (s.x < sx + 2)
    s.c.fill(under, ramp, 3 if ramp == 'pelt' else 4)


def wolf_pose(act, i):
    tail = [(-10.5, 13.6, 1.3), (-13, 11.4, 2.2), (-14.6, 7, 1.2)]
    if act == 'idle':
        b = (0, .5, 1, .5)[i]
        wag = (0, 0, .8, .4)[i]
        return Pose((-7.4, 12), (3.6, 11.4 + b * .8), (7, 15 + b), ((3.6, 0), (6.6, 0), (-8.6, 0), (-5.4, 0)), [(x - wag * j * .4, y + wag * j * .6, r) for j, (x, y, r) in enumerate(tail)])
    if act == 'walk':
        a, b, c, d = stride(i, 6, 1.1)
        bob = (0, 1, .4, 0, 1, .4)[i]
        lag = (0, .6, 1, 0, .6, 1)[i]
        return Pose((-7.4, 11.6 + bob * .6), (3.6, 11.4 + bob), (8, 13.4 + bob * .7 - (i % 3 == 0) * .6), ((4.4 + a[0], a[1]), (4.6 + b[0], b[1]), (-8 + c[0], c[1]), (-7 + d[0], d[1])),
                    [(-10.5, 13.4 + bob * .5, 1.3), (-13.6, 12.4 - lag, 2.2), (-16.4, 9.6 + lag * 1.4, 1.2)])
    if act == 'windup':
        return Pose((-8.6 - i * .6, 13.6), (2 - i, 7.4 - i * .5), (6 - i, 9 - i * .6), ((8, 0), (9, 0), (-10, 0), (-6, 0)), [(-11.4, 16, 1.4), (-13.4, 20, 2.2), (-12.4, 25 + i, 1.3)], 'snarl', 3.6 + i * 1.8)
    if act == 'attack':
        if i == 0:
            return Pose((-10, 9), (3, 13.4), (6.6, 17), ((13, 7), (10, 5), (-16, 1), (-12, 0)), [(-13, 10, 1.3), (-16, 9, 2.1), (-19, 8, 1.2)], 'bite', 2.5, up=3)
        if i == 1:
            return Pose((-7, 11.4), (5.4, 10), (8.4, 10.5), ((11, 0), (8, 1), (-10, 0), (-6, 2)), [(-10, 14, 1.3), (-13, 17, 2.1), (-15.5, 19, 1.2)], 'snarl', 1.5, dx=1)
        return Pose((-7.4, 11.4), (3.6, 10), (7.6, 11.6), ((6, 0), (7, 0), (-9, 0), (-5, 0)), [(-10.5, 13.4, 1.3), (-13.5, 13.4, 2.1), (-16.5, 11, 1.2)], 'calm', 0, dx=1)
    if act == 'hurt':
        return Pose((-8.4, 10), (2, 13), (4, 18), ((7, 3), (6, 1), (-8, 0), (-4, 0)), [(-11.4, 10, 1.4), (-13.4, 6, 2.1), (-12.4, 2, 1.2)], 'ow', 2.4, dx=-1)
    fall = [Pose((-7.6, 11), (2, 11), (5, 15), ((6, 1), (5, 0), (-8, 0), (-4, 0)), [(-10.6, 11, 1.4), (-13, 7, 2.1), (-13.4, 3, 1.2)], 'ow', 1),
            Pose((-7.6, 10), (3, 7), (7, 9), ((8, 0), (4, 0), (-8, 0), (-4, 0)), [(-10.6, 10, 1.4), (-13.4, 6, 2.1), (-14.4, 2, 1.2)], 'shut'),
            Pose((-7.6, 6), (3, 5.4), (8, 7), ((11, 0), (7, 0), (-3, 0), (-12, 0)), [(-10.6, 5, 1.4), (-13.4, 3, 2.1), (-16.4, 2, 1.2)], 'shut', flat=True),
            Pose((-7.6, 4.4), (3, 5), (8, 5.8), ((12, 0), (9, 0), (-1, 0), (-4, 0)), [(-10.6, 3, 1.4), (-14, 2, 1.8), (-17.4, 1.4, 1.2)], 'shut', flat=True),
            Pose((-7.6, 4), (3, 4.8), (8, 5.2), ((12, 0), (9, 0), (-1, 0), (-4, 0)), [(-10.6, 2.6, 1.4), (-14, 1.8, 1.7), (-17.4, 1.2, 1.1)], 'shut', flat=True)]
    return fall[i]


def wolf(row, act, i, ramp='pelt'):
    s = Stage()
    s.kind = 'wolf' if ramp == 'pelt' else 'frost_wolf'
    tones = (3, 2, 1, 0) if ramp == 'pelt' else (4, 3, 2, 1)
    on_four(s, row, wolf_pose(act, i), {
        'ramp': ramp, 'round': (4., 3.3, 5.), 'leg': (2., 1.4, 1.2), 'paw': 1.7, 'paws': (4, 3, 2, 1), 'neck': (4.4, 3.6), 'heads': WOLF if ramp == 'pelt' else FROST,
        'key': fur(ramp), 'tones': tones, 'tufts': hackles, 'coat': ruff, 'tip': (ramp, 4 if ramp == 'pelt' else 5)})
    return s.done()


TONGUE = '''..5555555rr555...
.........rrr.....
..........rr.....'''
FROST = dict(WOLF, calm=('\n'.join(WOLF['calm'][0].split('\n')[:13]) + '\n' + TONGUE, WOLF['calm'][1]))  # no breeches, but its tongue


def frost_wolf(row, act, i):
    return wolf(row, act, i, 'hoar')


# ---------------------------------------------------------------- the crab

SHELL = {str(t): C('tile', t) for t in range(7)}
SHELL.update({'k': INK, 'W': C('plaster', 5), 'w': C('plaster', 4), 'v': C('plaster', 2), 'b': C('blue', 2), 'B': C('blue', 1), 'n': C('blue', 0), 'g': C('flame', 2), 'r': C('red', 2)})
CLAW = {
    'open': ('...55....44.', '..5554...443', '.55544...443', '.55444..4433', '555444444433', '554444444333', '.5444444333.', '..44443333..', '....3333....'),
    'wide': ('.555......44', '5554......43', '5554.....443', '55444...4433', '554444444433', '554444444333', '.5444444333.', '..44443333..', '....3333....'),
    'cap': ('....444444..', '..55444444..', '.55444444443', '554444444433', '554444444433', '554444444333', '.5444444333.', '..44443333..', '....3333....'),
    'shut': ('....555443..', '..55554.443.', '.555444.4433', '555444..4433', '554444.44433', '554444444333', '.5444444333.', '..44443333..', '....3333....'),
}
CAP = ('..bbbb.', '.bbbbbB', 'bbbgbBB', 'BBggBBn', 'rrrrrrr', '.nnnn..')
CRAB = {  # body (across, up), near claw, far claw, eyes, how far into a scuttle
    'idle': [(0, 7, (-13, 13, 'open'), (13, 13, 'shut'), 'lid', 0), (0, 6.4, (-13, 12, 'open'), (13, 13, 'shut'), 'lid', 0),
             (0, 6.4, (-13, 12, 'shut'), (13, 12, 'shut'), 'lid', 0), (0, 7, (-13, 13, 'shut'), (13, 12, 'shut'), 'lid', 0)],
    'walk': [(0, 7, (-13, 13, 'open'), (13, 12, 'shut'), 'lid', 1), (0, 8, (-13, 14, 'open'), (13, 13, 'shut'), 'lid', 2), (1, 7, (-13, 14, 'open'), (13, 14, 'shut'), 'lid', 3),
             (0, 7, (-13, 13, 'open'), (13, 14, 'shut'), 'lid', 4), (0, 8, (-13, 13, 'open'), (13, 14, 'shut'), 'lid', 5), (-1, 7, (-13, 12, 'open'), (13, 13, 'shut'), 'lid', 6)],
    'windup': [(-1, 9.4, (-14, 21, 'wide'), (13, 22, 'wide'), 'wide', 0), (-2, 10, (-14, 23, 'wide'), (14, 24, 'wide'), 'wide', 0)],
    'attack': [(-5, 11, (10, 18, 'wide'), (21, 15, 'wide'), 'angry', 2), (-5, 9, (10, 4, 'shut'), (21, 4, 'shut'), 'angry', 2), (-2, 7, (-12, 9, 'open'), (15, 8, 'shut'), 'angry', 0)],
    'hurt': [(-1, 6, (-14, 8, 'wide'), (11, 16, 'wide'), 'shut', 5)],
    'death': [(-1, 7, (-14, 13, 'wide'), (13, 14, 'wide'), 'shut', 5), (0, 9, (-14, 9, 'open'), (13, 10, 'open'), 'shut', 2), (0, 6, (-14, 5, 'open'), (14, 5, 'open'), 'shut', 0),
              (0, 5, (-14, 4, 'shut'), (14, 4, 'shut'), 'shut', 0), (0, 4.6, (-14, 4, 'shut'), (14, 4, 'shut'), 'shut', 0)],
}


def crab(row, act, i):
    s = Stage()
    dx, up, near, far, eyes, step = CRAB[act][i]
    over = act == 'death' and i > 1  # on its back
    cx, cy = s.mid + dx, s.floor - up
    tone = (5, 4, 3, 2)

    def claw(at, left):
        x, y, state = at
        x, y = cx + x, s.floor - y
        side = -1 if left and x < cx else 1  # in the blow the near arm comes over too
        s.form(s.limb((cx + side * 7, cy + 1, 1.6), (cx + side * 9, cy, 1.6), (x, y + 3, 1.3)), 'tile', tone)
        if not over:
            s.map(x - 2, y + 2, ('wwwww', 'vvvvv'), SHELL)
        rows = CLAW[state] if left else CLAW['cap'] if not over else [r[::-1].translate(str.maketrans('5', '4')) for r in CLAW[state]]
        s.map(x - 5.5, y - 7, rows, SHELL, 9)
        if not left and not over:
            s.map(x - 4, y - 11, CAP, SHELL, 1)

    def claws():  # the nearer last: in the blow both come over to one side
        for at, left in ((far, False), (near, True)):
            claw(at, left)

    def legs():
        for side in (-1, 1):
            for k in range(3):
                t = np.sin((step + k * 2 + (side > 0) * 3) * np.pi / 3) if step else 0
                bx, by = cx + side * (5 + k * 1.4), cy + 3 - k
                reach = side * (7.6 + k * 3.1) + t * 1.6
                foot = s.floor + (row == 0) * -k * .7 - max(0, np.cos((step + k * 2 + (side > 0) * 3) * np.pi / 3)) * 2 * bool(step)
                if over:
                    s.form(s.limb((bx, cy - 2, 1), (bx + side * 3, cy - 6 - k, .9), (bx + side * 1, cy - 9 + i, .7)), 'tile', (4, 3, 3, 2))
                else:
                    s.form(s.limb((bx, by, 1.1), (cx + reach * .86, by + (0 if up < 9 else 1), 1.1), (cx + reach, foot, .8)), 'tile', (4, 3, 3, 2), (.2, .5, .8))

    def stalks():
        for x, w in ((-4, 1), (3, 0)):
            y = round(cy) - (10 if eyes != 'shut' else 8)
            x = round(cx) + x + (1 if row == 0 else 0)
            s.form(s.limb((x + 1, y + 3, .8), (x + 1, cy - 4, .8)), 'tile', (3, 3, 3, 3))
            if row:
                s.map(x - 1, y, ('.55.', '5544', '4433', '.33.'), SHELL)
            elif eyes == 'shut':
                s.map(x - 1, y, ('.55.', '5544', 'kkkk', '.33.'), SHELL)
            else:
                s.map(x - 1, y, {'lid': ('5554', 'kkkk', 'WWkk', '.Ww.'), 'wide': ('.WW.', 'WWWW', 'WkkW', '.WW.'), 'angry': (('54..', 'kk54', 'WWkk', '.Wk.') if w else ('..55', '55kk', 'kkWW', 'kkW.'))}[eyes], SHELL)

    shell = s.blob(cx, cy, 9, 5.4) | s.blob(cx, cy - 1.4, 7.4, 4.8)
    if row:
        claws(); stalks(); legs()
    else:
        legs()
        if not over:
            stalks()
    s.form(shell, 'tile', tone if not over else (6, 5, 5, 4), (.16, .62, .86))
    if over:
        s.c.fill(shell & (np.abs((s.y - cy) - 1) < .6), 'tile', 4)
        s.c.fill(shell & (np.abs((s.y - cy) + 2) < .6), 'tile', 4)
    elif row:
        s.c.fill(shrink(shell) & (np.abs(s.y - cy + 1 - ((s.x - cx) / 6) ** 2) < .6), 'tile', 3)
        s.map(cx + 3, cy - 4, ('.ww', 'wvw', 'ww.'), SHELL)
    else:
        rim = shell & (np.abs(s.y - (cy + .5) - 2.2 * np.cos((s.x - cx) / 6.5)) < .55) & (np.abs(s.x - cx) < 9)
        s.c.fill(rim, 'tile', 3)
        s.map(cx + 5, cy - 4, ('.w.', 'wvw'), SHELL)
        s.map(cx - 2 + (dx > 2), cy + 2, ('kkkkkkk', 'kWWkWWk', '.kkkkk.') if act in ('windup', 'attack') else ('kkkkkk', 'WWkWWk'), SHELL)
    if not row:
        claws()
        if over:
            for x in (-3, 2):
                s.map(cx + x, cy - 1, ('k.k', '.k.', 'k.k'), SHELL)
    if over:  # the postman's cap comes down after it
        s.map(cx - 3, cy - (17, 12, 10)[i - 2], CAP, SHELL, 1)
    return s.done()


# ---------------------------------------------------------------- the ghost, out of its bath

VEIL = {str(t): C('mist', t) for t in range(6)}
VEIL.update({'k': INK, 'W': (C('plaster', 5), C('mist', 4)), 'p': C('petal', 2), 'm': C('red', 0)})
SPOOK = {
    'calm': ('''
....5.....5......
....55...55...4..
.5..555.555..44..
.555555555555444.
..55555555555544.
5555552222554444.
.55552222222244..
..5WWW222WWW2444.
.55WWkk2WWkk244..
55.WWkk2WWkk2.44.
...2WW222WW21....
...p22222222p....
....222kk221.....
.....222211......''', (8, 13)),
    'boo': ('''
..5...5...5...4..
..5..55..55..44..
.55.555.555.444..
.55555555555544..
5555555555555444.
.55552222225544..
5.WWWW222WWWW244.
..WWWWW2WWWWW24..
..WWkWW2WWkWW2...
..WWWWW2WWWWW1...
...WWW222WWW21...
...22kkkkkk211...
...2kkmmmmkk1....
...2kmmmmmmk1....
....kkmmmmkk.....
.....222221......''', (8, 15)),
    'ow': ('''
.....55..55......
.5.5555555544.4..
..555555555544...
.55555555555444..
5555552222554444.
.55552222222244..
..5kk22222kk2444.
.55.2kk2kk2.244..
55.2kk222kk22.44.
...22222222221...
...p22222222p....
....22kkkk21.....
.....222211......''', (8, 12)),
    'back': ('''
....5.....5......
....55...55...4..
.5..555.555..44..
.555555555555444.
..55555555555544.
5555555555554444.
.555555555544444.
.55555554555444..
5555455555454444.
.555545554444444.
..55554455444.4..
...5.5444444.....
.....5.444.4.....
......2221.......''', (8, 13)),
}
PALM = {'wave': ('3.3.3.', '3.3.33', '333333', '.33322', '..322.'), 'claw': ('3...3', '3.3.3', '33333', '.3332', '..22.'), 'hold': ('3332', '3322', '222.'), 'reach': ('..3333', '333...', '333333', '332...', '..2222')}
GHOST = {  # up, lean, head (across, up), face, near hand, far hand, how the towel swings
    'idle': [(5, 0, 0, 'calm', None, (11, 19, 'wave'), 0), (6, 0, 0, 'calm', None, (12, 20, 'wave'), 1), (7, 0, 0, 'calm', None, (11, 21, 'wave'), 2), (6, 0, 0, 'calm', None, (10, 20, 'wave'), 3)],
    'walk': [(5, 2, 1, 'calm', None, (11, 15, 'wave'), 0), (6, 2, 1, 'calm', None, (11, 16, 'wave'), 1), (7, 3, 1, 'calm', None, (12, 17, 'wave'), 2),
             (7, 3, 1, 'calm', None, (12, 16, 'wave'), 3), (6, 2, 1, 'calm', None, (12, 15, 'wave'), 4), (5, 2, 1, 'calm', None, (11, 14, 'wave'), 5)],
    'windup': [(4, -3, 0, 'boo', (-13, 24, 'claw'), (11, 25, 'claw'), 1), (5, -4, 0, 'boo', (-14, 26, 'claw'), (11, 27, 'claw'), 2)],
    'attack': [(3, 5, 1, 'boo', (12, 12, 'reach'), (17, 20, 'reach'), 3), (2, 6, 1, 'boo', (14, 10, 'reach'), (18, 18, 'reach'), 4), (4, 2, 0, 'calm', None, (11, 15, 'wave'), 5)],
    'hurt': [(4, -5, -1, 'ow', (-13, 15, 'claw'), (8, 22, 'claw'), 2)],
}


def ghost(row, act, i):
    s = Stage()
    if act == 'death':
        return ghost_end(s, row, i)
    up, lean, hx, face, near, far, sway = GHOST[act][i]
    towel(s, up, lean, sway)
    x0, y0 = s.mid + lean * .6, s.floor - up
    ny = y0 - 15
    skin = (3, 2, 2, 1)
    shoulder = s.limb((x0 - 4, ny + 2.6, 1.9), (x0 + 4, ny + 2.6, 1.9))

    def arm(at, side):
        if at is None:  # the hand that holds the towel up
            s.form(s.limb((x0 + side * 5.4, ny + 3, 1.5), (x0 + side * 6, ny + 6.4, 1.2), (x0 + side * 3, ny + 7, 1.)), 'mist', skin)
            s.map(x0 + side * 2 - 1, ny + 5, PALM['hold'], VEIL, 1)
        else:
            hx_, hy_ = s.mid + at[0], s.floor - at[1]
            s.form(s.limb((x0 + side * 5, ny + 3, 1.6), ((x0 + side * 8 + hx_) / 2 + side, (ny + 5 + hy_) / 2 + 2, 1.3), (hx_, hy_ + 1, 1.1)), 'mist', skin)
            s.map(hx_ - 2, hy_ - 4, PALM[at[2]], VEIL, 1)

    if row == 0:
        arm(far, 1)
        s.form(shoulder, 'mist', skin)
        rows, (ax, ay) = SPOOK[face]
        s.map(x0 + hx + lean * .4 - ax, ny + 1 - ay + (act == 'idle' and i == 2), rows, VEIL, 1)
        arm(near, -1)
    else:
        arm(far, 1)
        if near:
            arm(near, -1)
        s.form(shoulder, 'mist', skin)
        rows, (ax, ay) = SPOOK['back']
        s.map(x0 + hx + lean * .4 - ax, ny + 1 - ay, rows, VEIL, 1)
    return s.done()


def towel(s, up, lean, sway):
    """The bath towel: it swings behind what it covers, and its hem is torn."""
    y0, x0 = s.floor - up, s.mid
    k = np.clip((y0 - s.y) / 15, 0, 1)  # 1 at its top
    mid = x0 + lean * (k - .4) + np.sin(sway * np.pi / 3 + k * 3.5) * 1.3 * (1 - k)
    half = 5.6 + (1 - k) * 1.6
    m = (np.abs(s.x - mid) <= half) & (s.y <= y0) & (s.y > y0 - 15)
    u = (s.x - mid + 8) / 16 * 3 + sway * .17
    teeth = (np.abs(u % 1 - .5) * 2) * 5.4
    m &= (y0 - s.y) >= teeth
    s.form(m, 'water', (5, 4, 3, 2), (.1, .5, .82))
    folds = m & (np.abs((u * 1.5) % 1 - .5) < .13) & (s.y > y0 - 11)
    s.c.fill(folds, 'water', 3)
    s.c.fill(m & (s.y <= y0 - 13.2), 'water', 5)
    s.c.fill(m & (np.abs(s.y - (y0 - 11)) < .6), 'water', 3)
    return m


def ghost_end(s, row, i):
    if i < 2:
        s.form(s.limb((s.mid - 4, s.floor - 17, 1.9), (s.mid + 4, s.floor - 17, 1.9)), 'mist', (3, 2, 2, 1))
        towel(s, 3, -2 if i == 0 else 0, i * 2)
        rows, (ax, ay) = SPOOK['back' if row else ('ow' if i == 0 else 'boo')]
        s.map(s.mid - ax + (-2 if i == 0 else 0), s.floor - 18 - ay - i * 3, rows, VEIL)
        if i == 1:  # it lets go
            for x in (-11, 7):
                s.map(s.mid + x, s.floor - 27, PALM['claw'], VEIL)
        return s.done()
    if i == 2:  # gone, all but the hair
        s.map(s.mid - 7, s.floor - 33, SPOOK['back'][0].replace('4', '5').split('\n')[1:5], VEIL)
        for x, y, r in ((-9, 21, 1.6), (8, 23, 1.4), (-4, 17, 1.2), (5, 18, 1.8), (11, 16, 1)):
            s.form(s.blob(s.mid + x, s.floor - y, r, r), 'mist', (5, 5, 4, 3))
        m = s.poly((s.mid - 7, s.floor - 11), (s.mid + 5, s.floor - 12), (s.mid + 8, s.floor - 2), (s.mid + 3, s.floor), (s.mid - 9, s.floor - 1))
    elif i == 3:
        for x, y, r in ((-8, 27, 1.2), (7, 29, 1), (1, 24, 1.2)):
            s.form(s.blob(s.mid + x, s.floor - y, r, r), 'mist', (5, 5, 4, 3))
        m = s.poly((s.mid - 8, s.floor - 5), (s.mid + 2, s.floor - 7), (s.mid + 10, s.floor - 2), (s.mid + 9, s.floor), (s.mid - 11, s.floor))
    else:  # a towel on the ground
        m = s.poly((s.mid - 9, s.floor - 3), (s.mid - 2, s.floor - 4), (s.mid + 4, s.floor - 2), (s.mid + 10, s.floor - 2), (s.mid + 10, s.floor), (s.mid - 11, s.floor))
    s.form(m, 'water', (5, 4, 3, 2), (.2, .55, .85))
    s.c.fill(m & (np.abs(s.y - s.floor + 1 + (s.x - s.mid) * .12) < .5), 'water', 5)
    return s.done()


# ---------------------------------------------------------------- the shade

HORN = {
    'near': ('3........', '32...3...', '.3..32...', '.32.3..3.', '3.322..32', '32.32.32.', '.3222322.', '..33222..', '....322..', '.....32..'),
    'far': ('.......3.', '..3...32.', '..32..2..', '3..2.32..', '32.32..2.', '.2.32.22.', '.223222..', '..2222...', '..22.....', '..2......'),
}
DARK = {'2': C('blue', 1), '3': C('blue', 2)}
DARK.update({'k': INK, 'G': C('gloom', 1), 'h': C('gloom', 2), 'H': C('gloom', 3), 'i': C('gloom', 4)})
DARK['E'] = (C('plaster', 5), C('plaster', 5))
LOOK = {
    'calm': (('.EEE.', 'EEEEE', 'EEkkE', 'EEkkE', '.EEE.'), ('.EE.', 'EEEE', 'EkkE', 'EkkE', '.EE.')),
    'blink': (('.....', '.....', 'EEEEE', '.....', '.....'), ('....', '....', 'EEEE', '....', '....')),
    'glare': (('G....', 'EGG..', 'EEEGG', 'EEkEE', '.EEE.'), ('...G', '.GGE', 'GEEE', 'EkEE', '.EE.')),
    'wide': (('.EEE.', 'EEEEE', 'EEkEE', 'EEEEE', '.EEE.'), ('.EE.', 'EEEE', 'EkEE', 'EEEE', '.EE.')),
    'shut': (('E....', '.EE..', '...EE', '.EE..', 'E....'), ('...E', '.EE.', 'E...', '.EE.', '...E')),
}
HOOK = {'down': ('HHH.', 'hHhH', 'h.h.', 'i.i.'), 'up': ('i.i.i', 'h.h.h', 'hHhHh', '.hhh.'), 'reach': ('.HHHi', 'HHh..', 'HHHHi', '.hh..', '..hhi')}
SHADE = {  # up, lean, height, eyes, near hand, far hand, sway
    'idle': [(3, 0, 20, 'calm', (-9, 10, 'down'), (9, 10, 'down'), 0), (4, 0, 20, 'calm', (-9, 11, 'down'), (9, 11, 'down'), 1), (4, 0, 21, 'calm', (-9, 12, 'down'), (9, 12, 'down'), 2), (3, 0, 20, 'blink', (-9, 11, 'down'), (9, 11, 'down'), 3)],
    'walk': [(3, 3, 19, 'calm', (-6, 10, 'down'), (10, 11, 'down'), 0), (4, 3, 19, 'calm', (-6, 11, 'down'), (10, 12, 'down'), 1), (5, 4, 19, 'calm', (-5, 12, 'down'), (11, 12, 'down'), 2),
             (5, 4, 19, 'calm', (-5, 11, 'down'), (11, 11, 'down'), 3), (4, 3, 19, 'calm', (-6, 10, 'down'), (10, 10, 'down'), 4), (3, 3, 19, 'calm', (-6, 10, 'down'), (10, 10, 'down'), 5)],
    'windup': [(4, -4, 22, 'glare', (-14, 24, 'up'), (11, 25, 'up'), 1), (5, -5, 23, 'glare', (-15, 26, 'up'), (11, 27, 'up'), 2)],
    'attack': [(3, 6, 18, 'glare', (6, 13, 'reach'), (13, 17, 'reach'), 3), (2, 7, 16, 'glare', (11, 5, 'reach'), (15, 9, 'reach'), 4), (3, 3, 19, 'calm', (-4, 9, 'down'), (11, 10, 'down'), 5)],
    'hurt': [(3, -6, 18, 'shut', (-12, 14, 'up'), (4, 18, 'up'), 2)],
    'death': [(3, -5, 18, 'wide', (-12, 14, 'up'), (4, 18, 'up'), 2), (2, 0, 14, 'wide', (-10, 12, 'up'), (9, 12, 'up'), 3), (1, 0, 9, 'wide', (-10, 7, 'up'), (9, 7, 'up'), 4), (0, 0, 5, 'blink', None, None, 5), (0, 0, 2, None, None, None, 0)],
}


def shade(row, act, i):
    s = Stage()
    up, lean, h, eyes, near, far, sway = SHADE[act][i]
    y0, x0 = s.floor - up, s.mid
    k = np.clip((y0 - s.y + .5) / h, 0, 1)
    mid = x0 + lean * k ** 1.2 + np.sin(sway * np.pi / 3 + k * 4) * 1.2 * (1 - k)
    half = 8.4 * np.sqrt(np.clip(1 - k ** 3.2, 0, 1)) * (.86 + .14 * np.cos(k * 6))
    half = half + (act == 'death') * i * 1.1
    u = (s.x - mid + 9) / 18 * 4 + sway * .17
    m = (np.abs(s.x - mid) <= half) & (s.y <= y0) & (s.y > y0 - h) & ((y0 - s.y) >= np.abs(u % 1 - .5) * (11 if h > 9 else 2))
    top = lambda q: x0 + lean * q ** 1.2

    def hand(at):
        if at:
            hx, hy = x0 + at[0], s.floor - at[1]
            side = -1 if at is near else 1
            s.form(s.limb((top(.6) + side * 6, y0 - h * .6, 1.8), ((top(.6) + side * 9 + hx) / 2, (y0 - h * .55 + hy) / 2 + 1.5, 1.4), (hx, hy, 1.1)), 'gloom', (3, 2, 1, 0))
            s.map(hx - 2, hy - (3 if at[2] == 'up' else 1), HOOK[at[2]], DARK)

    def horns():
        if act == 'death' and i > 2:
            if i == 3:
                s.map(x0 - 12, s.floor - 9, HORN['near'], DARK); s.map(x0 + 2, s.floor - 8, HORN['far'][1:], DARK)
            else:
                s.map(x0 - 11, s.floor - 5, ('3...3....', '32..32..3', '.3.32..32', '.332233..', '..3222...'), DARK); s.map(x0 + 2, s.floor - 4, ('3..3.....', '32.32..3.', '.2322233.', '..2222...'), DARK)
            return
        y = y0 - h - 8
        s.map(top(1) - 10, y, HORN['near'], DARK)
        s.map(top(1) + 1, y, HORN['far'], DARK)

    def cloak():
        s.form(m, 'gloom', (3, 1, 0, 0), (.13, .5, .8))
        s.c.fill(shrink(m, 2) & (k < .5) & (np.abs(u % 1 - .5) < .14), 'gloom', 2)

    if row:
        hand(near); hand(far); cloak(); horns()
        return s.done()
    horns(); hand(far); cloak()
    if eyes:
        a, b = LOOK[eyes]
        x, y = round(top(.75)) + 1, round(y0 - h * .82)
        s.map(x - 6, y, a, DARK)
        s.map(x + 1, y, b, DARK)
    hand(near)
    return s.done()


# ---------------------------------------------------------------- the mimic

BOX = {str(t): C('chest', t) for t in range(5)}
BOX.update({'k': INK, 'W': C('plaster', 5), 'w': C('plaster', 4), 'v': C('plaster', 2), 'g': C('thatch', 3), 'G': C('thatch', 4), 'q': C('thatch', 2), 'R': C('red', 2),
            'e': (C('hex', 1), C('hex', 2)), 'E': (C('hex', 2), C('hex', 3)), 'F': (C('hex', 3), C('hex', 4))})
MIMIC = {  # up (its belly above the ground), how far its lid gapes, lean, tongue, how far into a step
    'idle': [(4, 5, 0, 'lick', 0), (4, 6, 0, 'lick', 0), (4, 5, 0, 'curl', 0), (3, 4, 0, 'curl', 0)],
    'walk': [(5, 5, 0, 'lick', 1), (6, 6, 0, 'curl', 2), (5, 4, 0, 'curl', 3), (5, 5, 0, 'lick', 4), (6, 6, 0, 'curl', 5), (5, 4, 0, 'curl', 6)],
    'windup': [(5, 10, -3, 'up', 0), (6, 12, -4, 'up', 0)],
    'attack': [(6, 9, 2, 'lash', 2), (3, 3, 4, 'bite', 2), (4, 4, 1, 'lick', 0)],
    'hurt': [(3, 6, -4, None, 5)],
    'death': [(3, 6, -3, None, 5), (2, 8, -2, 'out', 0), (0, 7, 0, 'out', 0), (0, 3, 0, 'out', 0), (0, 2, 0, 'out', 0)],
}


def mimic(row, act, i):
    s = Stage()
    up, gape, lean, tongue, step = MIMIC[act][i]
    dead = act == 'death' and i > 1
    x0, y0 = round(s.mid + (lean if act == 'attack' else lean * .4)), s.floor - up
    w, h = 20, 8  # the trunk itself
    left = x0 - w // 2

    for side in (-1, 1):  # its legs: one under it and two beside it, on either hand
        for k in range(3):
            turn = (step + k * 2 + (side > 0) * 3) * np.pi / 3
            t, lift = (np.sin(turn) * 1.5, max(0, np.cos(turn)) * 2.4) if step else (0, 0)
            foot = s.floor - lift - (0, 1, 0)[k]
            if dead:
                leg = s.limb((x0 + side * 9, y0 - 2, .8), (x0 + side * (12 + k * 1.6), y0 - 6 + k * 2, .8), (x0 + side * (13 + k * 2), y0 - 1, .7))
            elif k == 0:
                leg = s.limb((x0 + side * 5, y0 - 1, .8), (x0 + side * 5.4 + t, foot, .6))
            else:
                fx = x0 + side * (7.4 + k * 4.8) + t
                leg = s.limb((x0 + side * 8, y0 - 2, .9), (fx - side * .6, y0 - 4 - k * 2 - (gape > 6) * k, .9), (fx + side * .4, foot, .6))
            s.form(leg, 'thatch', (3, 2, 1, 0), (.2, .5, .8))

    def planks(x, y, wide, tall, lid=False):
        m = np.zeros((s.n, s.n), bool)
        m[max(0, y):y + tall, x:x + wide] = True
        if lid:
            m[y, x:x + 2] = m[y, x + wide - 2:x + wide] = False
            m[y + 1, x] = m[y + 1, x + wide - 1] = False
        s.c.fill(m, 'chest', 2)
        s.c.fill(m & (s.y < y + 1 + lid), 'chest', 3 + lid * 0)
        if lid:
            s.c.fill(m & (s.y < y + 1) & (s.x < x + wide * .6), 'chest', 4)
            s.c.fill(m & (np.abs(s.y - y - 3.5) < .6) & (tall > 5), 'chest', 1)
        else:
            s.c.fill(m & (s.y > y + tall - 2), 'chest', 1)
            s.c.fill(m & (np.abs(s.y - y - 3) < .6), 'chest', 1)
        for bx in (x + 1, x + wide - 3):  # its bands
            s.c.fill(m & (s.x >= bx) & (s.x < bx + 2), 'thatch', 3)
            s.c.fill(m & (s.x == bx), 'thatch', 4)
        return m

    lid_y = y0 - h - gape - 6 + 1
    slip = round(-lean * .4) if gape > 5 else 0
    if not row:
        maw = np.zeros((s.n, s.n), bool)
        maw[lid_y + 4:y0 - h + 3, left + 1:left + w - 1] = True
        s.c.fill(maw, 'ink', 0)
        if gape > 5:
            s.c.fill(maw & (s.y > y0 - h - 2) & (s.x > left + 3) & (s.x < left + w - 4), 'red', 0)
        y = lid_y + 7 + (gape > 6) * 2
        for ex, big in ((1, False), (4, True), (11, True), (17, False)):  # four eyes, no two alike
            if act in ('hurt', 'death'):
                s.map(left + ex, y + 1, ('eeee' if big else 'ee',), BOX)
            elif big:
                s.map(left + ex, y, ('.FE.', 'FkEE', 'EkEe', '.Ee.') if gape > 4 else ('FkEE', 'EkEe', '.Ee.'), BOX)
            else:
                s.map(left + ex, y + 1, ('FE', 'Ee'), BOX)
    planks(left, y0 - h + 1, w, h)
    if row:
        planks(left + slip, lid_y, w, 6 + gape, True)
        s.c.fill((s.y == y0 - h) & (s.x >= left) & (s.x < left + w), 'chest', 0)
        for hx in (left + 4, left + w - 6):
            s.map(hx, y0 - h - 1, ('gG', 'gg', 'qq'), BOX)
        s.map(left - 2, y0 - h, ('ww.', 'wwR', 'Rwv', '.RR'), BOX, 1)
        return s.done()
    planks(left + slip, lid_y, w, 6, True)
    for x in range(left + 1 + slip, left + w - 1 + slip, 4):  # its teeth, above and below
        s.map(x, lid_y + 6, ('WW', 'W.') if gape > 6 else ('WW',), BOX)
    for x in range(left + 3, left + w - 2, 4) if gape > 6 else ():
        s.map(x, y0 - h - 1, ('.W', 'WW'), BOX)
    s.c.fill((s.y == lid_y + 5) & (s.x >= left + slip) & (s.x < left + w + slip), 'thatch', 3)
    s.c.fill((s.y == y0 - h + 1) & (s.x >= left) & (s.x < left + w), 'thatch', 3)
    s.map(left + 5, y0 - h + 1, ('wwwwwwwwww', 'Rwwwwwwwwv', '.RwwwwwwvR', '..RRwwvRR.', '....RRR...'), BOX)  # a napkin, for it eats with manners
    s.map(left - 3, y0 - h, ('.ww', 'wwR', 'Rwv', '.RR'), BOX, 1)
    lick = {'lick': [(0, 1, 1.4), (4, 2, 1.6), (7, 5, 1.5)], 'curl': [(0, 1, 1.4), (4, 2, 1.6), (8, 2, 1.5), (9, 0, 1.2)], 'up': [(2, -1, 1.9), (6, -5, 1.8), (10, -8, 1.6), (12, -4, 1.3)], 'lash': [(0, 1, 2.2), (6, -1, 2), (10, 3, 1.8), (14, 0, 1.4)],
            'bite': [(0, 2, 1.6), (4, 4, 1.5)], 'out': [(0, 2, 1.8), (6, 4, 1.8), (11, up + 7, 1.6)]}.get(tongue)
    if lick:
        tx, ty = left + 12, y0 - h - 1
        t = s.limb(*[(tx + x, ty + y, r) for x, y, r in lick])
        s.form(t, 'red', (4, 3, 2, 1), (.25, .65, .88))
    return s.done()


# ---------------------------------------------------------------- the king of the slimes

REGALIA = dict(GOO, **{str(t): C('timber', t) for t in range(6)})
REGALIA.update({'g': C('flame', 1), 'G': C('flame', 2), 'Q': C('flame', 3), 'R': C('red', 2), 'q': C('flame', 0), 'd': C('water', 0), 'D': C('water', 1), 's': C('earth', 2), 'S': C('earth', 3), 'z': C('earth', 1), 'L': C('water', 4)})
CROWN = ('Q....G.....', 'QG..QG....g', 'QGG.QGg..Gg', 'QGGGQGGg.Gg', '.QGGRRGGGGg', '.QGGRRGGGgq', '.ggGGGGGGgq', '...gggggggq', '......qqqq.')
SIGN = ('.....44.......', '.....43.......', '444444444433..', '4334334333333.', '43333333333332', '.222222222222.', '.....32.......', '..44444444444.', '.4333433343332', '43333333333332', '.222222222222.', '.....32.......', '.....32.......', '.....32.......', '.....32.......')
BOOT = ('SSSSs...', 'zzzzz...', 'SSssz...', 'SSssz...', 'SSsssss.', 'SSSssssz', 'zzzzzzzz')
LORD = {
    'bored': (('dddddd', 'WWWkkW', 'WWWkkW', '.WWWW.'), ('ddddd', 'WWkkW', 'WWkkW', '.WWW.')),
    'cross': (('dd....', 'WWdd..', 'WWkkdd', 'WWkkWW', '.WWWW.'), ('...dd', '.ddWW', 'dkkWW', 'WkkWW', '.WWW.')),
    'wide': (('.WWWW.', 'WWWWWW', 'WWkkWW', 'WWkkWW', '.WWWW.'), ('.WWW.', 'WWWWW', 'WkkWW', 'WkkWW', '.WWW.')),
    'shut': (('kkLL..', 'LkkkL.', 'LLLkkk', 'LkkkL.', 'kkLL..'), ('..LLkk', '.LkkkL', 'kkkLLL', '.LkkkL', '..LLkk')),
}
LIPS = {
    'tache': ('...kk..kk...', 'k.kkkkkkkk.k', 'kkkk.kk.kkkk', '.kk......kk.'),
    'maw': ('....kk..kk....', '.k.kkkkkkkk.k.', '.kkkkkkkkkkkk.', 'kkWWkWWkWWkWkk', 'kkkkkkkkkkkkkk', 'kkmmmmmmmmmmkk', 'kmMMMMMMMMMMmk', 'kmMMMMMMMMMMmk', '.kmMMMMMMMMmk.', '..kkkkkkkkkk..'),
    'oh': ('...kk..kk...', 'k.kkkkkkkk.k', 'kkkkkmmkkkkk', '.kkkmmmmkkk.', '....kmmk....', '.....kk.....'),
}
KING = {  # w, h, lean, up, under, dx, eyes, mouth, crown (across, up)
    'idle': [(44, 31, 0, 0, 0, 0, 'bored', 'tache', (0, 0)), (45, 30, 0, 0, 0, 0, 'bored', 'tache', (0, 0)), (44, 31, 0, 0, 0, 0, 'bored', 'tache', (0, 0)), (43, 32, 0, 0, 0, 0, 'bored', 'tache', (0, 1))],
    'walk': [(49, 25, -1, 0, 0, 0, 'bored', 'tache', (0, 0)), (39, 36, 4, 1, .4, 0, 'bored', 'tache', (0, 0)), (41, 33, 3, 7, .9, 0, 'wide', 'oh', (-1, 2)), (41, 33, 0, 5, .9, 0, 'wide', 'oh', (-1, 6)), (54, 21, 0, 0, 0, 0, 'shut', 'tache', (0, 5)), (42, 34, 0, 0, 0, 0, 'bored', 'tache', (0, -1))],
    'windup': [(46, 40, -11, 0, 0, 2, 'cross', 'maw', (-2, -1)), (45, 43, -13, 0, 0, 2, 'cross', 'maw', (-2, 0))],
    'attack': [(48, 30, 13, 6, .8, -1, 'cross', 'maw', (-3, 2)), (60, 16, 3, 0, 0, 2, 'shut', 'tache', (1, 9)), (48, 27, 2, 0, 0, 2, 'bored', 'tache', (0, 0))],
    'hurt': [(49, 26, -7, 0, 0, -1, 'shut', 'tache', (-3, 4))],
    'death': [(50, 25, -4, 0, 0, 0, 'shut', 'tache', (-2, 5)), (46, 39, 0, 0, .3, 0, 'wide', 'oh', (0, 3)), None, None, None],
}


def king_slime(row, act, i):
    s = Stage(72, 61)
    key, cx, y0 = REGALIA, s.mid, s.floor
    pose = KING[act][i]
    if pose is None:
        m = s.dome(cx, (56, 50, 40)[i - 2], (9, 6, 4)[i - 2], y0)
        jelly(s, m, 'water', (cx + 2, y0 - 3), (8, 16))
        if i == 2:
            for a, d, r in ((-2.8, 24, 3), (-2.4, 30, 2.2), (-2.0, 26, 3.4), (-1.5, 33, 2.4), (-1.1, 27, 3.2), (-.7, 31, 2.4), (-.35, 25, 3), (-1.75, 40, 1.5)):
                s.form(s.blob(cx + np.cos(a) * d, y0 - 5 + np.sin(a) * d, r, r), 'water', (5, 4, 3, 2))
            s.map(cx - 6, y0 - 30, CROWN, key); s.map(cx - 17, y0 - 20, SIGN, key); s.map(cx + 8, y0 - 14, BOOT, key)
        elif i == 3:
            for x, y, r in ((-30, 1, 2), (29, 1, 2.4), (-26, 9, 1.4), (24, 12, 1.6)):
                s.form(s.blob(cx + x, y0 - y, r, r), 'water', (5, 4, 3, 2))
            s.map(cx - 14, y0 - 16, SIGN, key); s.map(cx + 8, y0 - 8, BOOT, key); s.map(cx - 3, y0 - 9, CROWN, key)
        else:
            s.map(cx - 16, y0 - 15, SIGN, key); s.map(cx + 9, y0 - 6, BOOT, key); s.map(cx - 3, y0 - 7, CROWN, key)
        return s.done()
    w, h, lean, up, under, dx, eyes, lips, (kx, ky) = pose
    cx, y0 = cx + dx, y0 - up
    m = s.dome(cx, w * .78, h, y0, lean, under, 3.4) | s.dome(cx, w, h * .42, y0, lean * .3, under, 2.6)
    tilted = lambda y: cx + lean * max(0., min(1., (y0 - y) / h)) ** 1.4
    jelly(s, m, 'water', (tilted(y0 - h * .3) + 3, y0 - h * .28), (7, 14))
    top = int(np.where(m.any(1))[0][0])
    inside = Cel(72, 72)
    sy = round(y0 - max(15, h * .52)) + 1
    if h > 22:
        inside.map(round(tilted(sy + 8)) - 17, sy, SIGN, key)
    by = round(y0 - h * .1) - 7
    inside.map(round(tilted(by)) + 7, by, BOOT, key)
    put = inside.a & shrink(m, 1)
    s.c.c = np.where(put, inside.c, s.c.c); s.c.glow = np.where(put, -1, s.c.glow)
    rising = .1 + .11 * i if act == 'idle' else .2
    for x, y in ((-15, .12), (17, .3), (5, rising), (1, .1), (18, .14)):
        px, py = round(cx + x * w / 44), round(y0 - h * y)
        if shrink(m, 2)[py, px] and s.c.c[py, px] // 8 == RAMP['water']:
            s.map(px - 1, py - 1, ('hl', 'l.'), dict(h=C('water', 5), l=C('water', 4)))
    j = top + 4  # the light on its skin
    left = int(np.where(m[j])[0][0]) + 2
    for x, y in ((left, 2), (left, 3), (left + 1, 1), (left + 1, 2), (left + 2, 0), (left + 3, 0), (left + 2, 1), (left - 1, 5), (left - 1, 6)):
        s.c.dot(x, j + y, C('water', 5))
    if row == 0:
        y = top + round(h * .2)
        x = round(tilted(y + 2)) + 3
        near, far = LORD[eyes]
        s.map(x - 9, y, near, key); s.map(x + 2, y, far, key)
        s.map(x - 1 - len(LIPS[lips][0]) // 2, y + len(near) + 1, LIPS[lips], key)
    s.map(tilted(top) - 4 + kx, top - 6 - ky, CROWN, key)
    if act == 'attack' and i == 1:
        for x, y, r in ((-29, 8, 2), (30, 11, 2.2), (26, 18, 1.6), (-24, 15, 1.4), (31, 4, 1.4)):
            s.form(s.blob(s.mid + x, y0 - y, r, r), 'water', (5, 4, 3, 2))
    return s.done()


# ---------------------------------------------------------------- who there is

CAST = {  # draw, columns, what a sword hits, where it leaves the ground
    'slime': (slime, FIGHT, [13, 23, 22, 17], HOP),
    'slime_small': (slime_small, FIGHT, [18, 30, 12, 10], HOP),
    'wolf': (wolf, FIGHT, [9, 19, 31, 21], ('attack',)),
    'frost_wolf': (frost_wolf, FIGHT, [9, 19, 31, 21], ('attack',)),
    'crab': (crab, FIGHT, [11, 24, 26, 16], ()),
    'ghost': (ghost, FIGHT, [15, 9, 18, 26], FLOAT),
    'shade': (shade, FIGHT, [14, 9, 20, 28], FLOAT),
    'mimic': (mimic, FIGHT, [12, 20, 24, 20], ()),
    'king_slime': (king_slime, FIGHT, [13, 24, 46, 38], HOP),
}


def table(columns):
    at, out = 0, {}
    for name, frames, fps, loop in columns:
        out[name] = {'at': at, 'frames': frames, 'fps': fps, 'loop': loop}
        at += frames
    return out


def draw(names=(), folder=HERE):
    import farm
    cast, facts = dict(CAST, **farm.CAST), {}
    for kind, (make, columns, body, aloft) in cast.items():
        path = os.path.join(folder, kind)
        if not names or kind in names:
            grid(path, [[make(row, act, i) for act, frames, _, _ in columns for i in range(frames)] for row in (0, 1)])
        sheet = Image.open(path + '.png')
        n = sheet.height // 2
        ground = {72: 62, 48: 40, 32: 28}[n]
        over = lambda k: ground - sheet.crop((k * n, 0, k * n + n, n)).getchannel('A').getbbox()[3]
        cols = table(columns)
        facts[kind] = {'cell': [n, n], 'foot': [n // 2, ground], 'rows': ['towards', 'away'], 'columns': cols, 'body': body, 'lit': os.path.exists(path + '_lit.png'),
                       'lift': {act: [over(cols[act]['at'] + i) for i in range(cols[act]['frames'])] for act in aloft}}  # read off the drawing
    with open(os.path.join(folder, 'beasts.json'), 'w', encoding='utf-8') as out:
        out.write('{\n' + ',\n'.join('  %s: %s' % (json.dumps(k), json.dumps(facts[k])) for k in sorted(facts)) + '\n}\n')


if __name__ == '__main__':
    draw(sys.argv[1:])
