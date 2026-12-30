"""The beasts one meets first, small and alive: a sheet each, `assets/world/beasts/<kind>.png` (and `_lit.png`), and their measures in beasts.json.
`python beasts.py [slime wolf ...]` draws them all, or only those named. Row 0 comes towards us, row 1 goes away; both go right.

A beast is a function (row, act, frame) -> Cel. What is soft (jellies, bodies, limbs, tails) is a shape with a weight,
posed by numbers; what one looks in the eye (heads, faces, what they carry) is placed by hand, a letter a pixel.
"""
import json
import os
import sys
from functools import partial
import numpy as np
from kit import *

HERE = os.path.join(WORLD, 'beasts')
FIGHT = (('idle', 4, 5, True), ('walk', 6, 10, True), ('windup', 2, 6, True), ('attack', 3, 12, False), ('hurt', 1, 8, False), ('death', 5, 9, False))
CAMP = FIGHT + (('sit', 4, 3, True), ('lie', 2, 1, True))  # what also rests by a camp's fire: its head up, then curled round itself
PET = (('idle', 4, 4, True), ('walk', 6, 9, True), ('sleep', 2, 1.5, True))
FARM = (('idle', 2, 2, True), ('walk', 4, 7, True), ('sleep', 2, 1.5, True))
GRAZE = (('idle', 2, 2, True), ('walk', 4, 4, True), ('sleep', 2, 1.5, True))  # on four legs: longer steps, taken slowly (Herd.SPEED)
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


# ---------------------------------------------------------------- the slimes: a clear, heavy jelly, and what it swallowed

def slump(s, cx, w, h, y0, lean=0., under=0., back=1.7, front=3.4, trail=.1):
    """Something heavy: it slopes behind, a foot trailing, and hangs over before, where it means to go. `under`: how round beneath (1: in the air)."""
    t = (y0 - s.y + .5) / h
    k = np.clip(t, 0, 1)
    back, front, trail = back + under * .9, front - under * .6, trail * (1 - under)
    low = .24 + .26 * under
    foot = lambda tuck: np.where(k < low, np.sqrt(np.clip(1 - ((low - k) / low) ** 2 * tuck, 0, 1)), 1)
    swell = w * .07 * np.sin(np.pi * k)  # its weight goes to the side it leans to
    left = w * (.5 - trail) * np.sqrt(np.clip(1 - k ** back, 0, 1)) * foot(.05 + .95 * under) + w * trail * np.clip(1 - k / .4, 0, 1) ** 1.8 + swell * (lean < -3)
    right = w * .5 * np.sqrt(np.clip(1 - k ** front, 0, 1)) * foot(.35 + .65 * under) + swell * (lean > 3) * (1 - under)
    x = s.x - cx - lean * k ** 1.4
    m = smooth((x >= -left) & (x <= right) & (t > 0) & (t <= 1), 2 if w > 14 else 1, under < .3) & (s.y <= y0)
    if under < .3:  # it lies on the ground unevenly
        m &= (s.y < y0) | move(m, 1, 0) & move(m, -1, 0) & (np.sin(s.x * .41 + 1.3) + np.sin(s.x * .87) > -.95)
    return m


def gel(s, m, ramp, thick=2, fire=(3, 2, 1)):
    """Dark where one looks through the most of it; the light that got in gathers low on the far side; a skin that shines where the sun is."""
    c, r, skin, deep = s.c, lit(m), m & ~shrink(m), shrink(m, thick)
    c.fill(m, ramp, 2)
    low = move(deep, thick, -2 * thick)  # one looks through less of it at the foot
    c.fill(deep & ~(~low & (r > .3)), ramp, 1)
    pool = deep & ~move(deep, -2 * thick - 1, -2 * thick) & (r > .46)
    heart = shrink(m, thick + 1) & ~move(deep, -thick - 1, -thick) & (r > .62)
    c.fill(pool, ramp, 3)
    c.fill(heart, ramp, 4)
    c.fill(skin & (r < .3), ramp, 3)
    c.fill(skin & (r > .72), ramp, 1)
    c.c = np.where(m, tidy(c.c, m, 2), c.c)
    # at night only what gathered in it shines, like marsh fire
    c.glow = np.where(m, np.where(heart, C(ramp, fire[0]), np.where(pool, C(ramp, fire[1]), C(ramp, fire[2]))), c.glow)


def sunk(s, m, x, y, rows, wet, dry=None):
    """What it swallowed: seen through the jelly, and as it is (`dry`) where it sticks out."""
    for key, where in ((wet, shrink(m)), (dry, ~m)):
        if key:
            own = Cel(s.n, s.n)
            own.map(round(x), round(y), rows, key)
            put = own.a & where
            s.c.c = np.where(put, own.c, s.c.c)
            s.c.glow = np.where(put, -1, s.c.glow)
            s.hand |= put


LETTER = {  # a letter, stamped, never delivered; flat, then tipped one way and the other
    0: ('wwwwwww', 'uwwwwwu', 'wuwwwuw', 'wwurruw', 'vvvvvvv'),
    1: ('....www', '.wwwwwu', 'wuwwwuw', 'wwurruw', 'wwwuuvv', 'vvv....'),
    -1: ('www....', 'uwwwww.', 'wuwwwuw', 'wurruww', 'vvuuwww', '....vvv'),
}
BACK = {  # and the side with the name on it
    0: ('wwwwwrr', 'wuuuwrr', 'wwwwwww', 'wwuuuuw', 'vvvvvvv'),
    1: ('....wrr', '.wwwwrr', 'wwuuuww', 'wwwuuuw', 'wwwwwvv', 'vvv....'),
    -1: ('rrw....', 'rrwwww.', 'wwuuuww', 'wuuuwww', 'vvwwwww', '....vvv'),
}
BONE = {0: ('bb....bb', '.bbbbbb.', 'bB....Bb'), 1: ('.....bb.', '....bbbb', '..bbbB..', 'bbbB....', '.bb.....'), -1: ('.bb.....', 'bbbb....', '..bbbB..', '....bbbB', '.....bb.')}
COIN = ('gG', 'qg')
LEAF = ('.lL', 'lLl', 'lm.')
WET = {'w': C('weed', 5), 'u': C('weed', 4), 'v': C('weed', 2), 'r': C('rust', 2), 'b': C('weed', 5), 'B': C('weed', 4), 'g': C('gilt', 2), 'G': C('gilt', 3), 'q': C('gilt', 1),
       'l': C('rust', 3), 'L': C('rust', 4), 'm': C('rust', 2)}
DRY = dict(WET, w=C('plaster', 5), u=C('plaster', 3), v=C('plaster', 2), r=C('wine', 2), b=C('ivory', 4), B=C('ivory', 3))
SLIME = {  # w, h, lean, up, under, dx, letter (across, up, tilt), bone (across, up, tilt)
    'idle': [(20, 15, 1.5, 0, 0, 0, (-5, 9, 0), (1, 5, 1)), (21, 14, 2, 0, 0, 0, (-5, 8, 0), (1, 5, 1)), (20, 15, 1.5, 0, 0, 0, (-5, 9, 0), (1, 5, 1)), (19, 16, 1, 0, 0, 0, (-5, 10, 0), (1, 6, 1))],
    'walk': [(24, 11, -1, 0, 0, -1, (-7, 7, 0), (1, 4, 0)), (16, 19, 4, 1, .4, 0, (-5, 10, 1), (-1, 15, 1)), (18, 16, 2, 7, 1, 1, (-6, 9, 1), (0, 12, 1)),
             (17, 17, -1, 5, 1, 1, (-5, 13, -1), (0, 7, -1)), (27, 9, 0, 0, 0, 0, (-9, 6, 0), (3, 4, 0)), (18, 17, .5, 0, 0, 0, (-5, 11, 0), (0, 6, 1))],
    'windup': [(23, 22, -7, 0, 0, 1, (-7, 13, -1), (0, 7, -1)), (22, 24, -8, 0, 0, 1, (-7, 14, -1), (0, 8, -1))],
    'attack': [(25, 15, 9, 4, .8, 1, (-6, 7, 1), (3, 10, 1)), (30, 9, 3, 0, 0, 3, (-9, 6, 0), (3, 4, 0)), (23, 13, 2, 0, 0, 3, (-6, 8, 0), (1, 5, 1))],
    'hurt': [(25, 13, -6, 0, 0, -1, (-4, 8, 1), (3, 5, 0))],
}
SPLASH = ((-16, 4, 1.2), (16, 9, 1.5), (18, 4, 1.), (11, 13, 1.))


def drops(s, cx, y0, ramp, where):
    for x, y, r in where:
        s.form(s.blob(cx + x, y0 - y, r, r), ramp, (4, 3, 2, 1))


def slime_like(row, act, i, k=1.):
    s, ramp = Stage(), 'gel'
    if act == 'death':
        return slime_end(s, row, i, ramp, k)
    w, h, lean, up, under, dx, (lx, ly, lt), (bx, by, bt) = SLIME[act][i]
    w, h, lean, up = w * k, h * k, lean * k, round(up * k)
    cx, y0 = s.mid + dx * k, s.floor - up
    m = slump(s, cx, w, h, y0, lean, under)
    gel(s, m, ramp, 2 if k > .7 else 1)
    at = lambda x, y, wide: (cx + lean * min(1, y / h) ** 1.4 + (-x - wide if row else x), y0 - y)  # from behind, all of it is the other way round
    if k > .7:
        if row:
            sunk(s, m, *at(bx, by, 7), BONE[-bt], WET); sunk(s, m, *at(lx, ly, 7), BACK[-lt], WET)
        else:
            sunk(s, m, *at(lx, ly, 7), LETTER[lt], WET); sunk(s, m, *at(bx, by, 7), BONE[bt], WET)
    else:
        sunk(s, m, *(at(-3, h * .45, 3) if row else at(0, h * .5, 2)), LEAF if row else COIN, WET)
    top = int(np.where(m.any(1))[0][0])
    if act != 'attack' or i != 1:  # a hard light on its skin
        j = top + max(2, round(h * .16))
        left = int(np.where(m[j])[0][0]) + 2
        for x, y in ((left, j + 1), (left, j + 2), (left + 1, j), (left + 1, j + 1), (left + 2, j - 1)) if k > .7 else ((left, top + 1), (left + 1, top)):
            if shrink(m)[y, x]:
                s.c.dot(x, y, C(ramp, 5)); s.hand[y, x] = True
    rising = .2 + .14 * i if act == 'idle' else .5  # a bubble goes up through one who sits
    if k > .7:
        x, y = round(at(6, 1, 1)[0]), round(y0 - h * rising)
        if shrink(m, 2)[y, x] and not s.hand[y, x]:
            s.c.dot(x, y, C(ramp, 5)); s.hand[y, x] = True
    if act == 'attack' and i == 1:
        drops(s, cx, y0, ramp, SPLASH)
    return s.done()


def slime_end(s, row, i, ramp, k):
    cx, y0, letter = s.mid, s.floor, (BACK if row else LETTER)
    if i < 2:
        m = slump(s, cx, 27 * k, 11 * k, y0, -3 * k) if i == 0 else slump(s, cx, 23 * k, 21 * k, y0, 0, .4, 2.6, 2.6)
    else:
        m = s.dome(cx, (27, 25, 19)[i - 2] * k, (6, 4, 3)[i - 2] * k, y0)
    gel(s, m, ramp, 2 if k > .7 and i < 2 else 1)
    if i == 2:
        drops(s, cx, y0 - 3, ramp, [(np.cos(a) * d * k * 1.1, -np.sin(a) * d * k, r) for a, d, r in ((-2.7, 14, 1.8), (-2.2, 17, 1.4), (-1.6, 13, 2), (-1.1, 18, 1.5), (-.5, 14, 1.9), (-1.9, 22, 1), (-.8, 21, 1))])
    if i == 3:
        drops(s, cx, y0, ramp, [(x * k, y * k, r) for x, y, r in ((-17, 1, 1.3), (17, 2, 1.5), (-13, 7, 1), (14, 9, 1))])
    if k < .7:
        sunk(s, m, cx - 1, y0 - (3, 5, 7, 3, 2)[i], LEAF if row else COIN, WET, DRY)
        return s.done()
    lx, ly, lt = ((-8, 7, 0), (-8, 12, 0), (-8, 17, 1), (-8, 7, -1), (-7, 5, 0))[i]
    bx, by, bt = ((3, 4, 0), (1, 7, 1), (3, 12, -1), (3, 4, 1), (3, 3, 0))[i]
    sunk(s, m, cx + lx, y0 - ly, letter[lt], WET, DRY)
    sunk(s, m, cx + bx, y0 - by, BONE[bt], WET, DRY)
    return s.done()


def slime(row, act, i):
    return slime_like(row, act, i)


def slime_small(row, act, i):
    return slime_like(row, act, i, .52)


# ---------------------------------------------------------------- what goes on four legs

class Pose:
    """Where a body on four legs is: hip, shoulder and head (across from the middle, up from the ground), its feet, its tail."""

    def __init__(self, hip, sho, head, feet, tail, face='calm', bristle=0, up=0, dx=0, flat=False):
        self.hip, self.sho, self.head, self.feet, self.tail = hip, sho, head, feet, tail
        self.face, self.bristle, self.up, self.dx, self.flat = face, bristle, up, dx, flat


STRIDE = {6: ((4, 0), (1.3, 0), (-1.6, 0), (-4, 1), (0, 3), (3.4, 2)), 4: ((3, 0), (0, 0), (-3, 1), (0, 2))}
STEPS = {'cat': 3, 'dog': 3, 'crab': 4, 'mimic': 4, **{kind + pack: 3 for kind in ('wolf', 'frost_wolf') for pack in ('', '_second', '_leader')}}  # the ground a frame covers (Gait): about what the foot that stands goes back


def stride(i, frames, reach=1.):
    """The four feet (near fore, far fore, near hind, far hind) `i` frames into a step: (forward, up)."""
    way = STRIDE[frames]
    half = frames // 2
    at = lambda k: (way[k % frames][0] * reach, way[k % frames][1])
    return at(i), at(i + half), at(i + half), at(i)


def trot(i, d, high):
    """A foot `i` frames into a trot that covers `d` a frame: three on the ground, three in the air."""
    return ((d, 0), (0, 0), (-d, 0), (-d * .9, high * .7), (0, high), (d * .95, high * .55))[i % 6]


def bound(i, d):
    """And of a little one's bounds."""
    return ((d * .5, 0), (-d * .5, 0), (-d * .8, 1), (-.4, 1.8), (d * .5, 1.8), (d * .8, .9))[i % 6]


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

def fur(ramp):
    """A wolf's letters: its coat's tones, a mouth of dark wine, eyes that burn low, and the scrap its leader carries."""
    k = {str(t): C(ramp, t) for t in range(6)}
    k.update({'k': INK, 'n': INK, 'o': C('hide', 2), 'O': C('hide', 1), 'y': (C('flame', 2), C('flame', 3)), 'w': C('ivory', 4),
              'r': C('madder', 2), 'R': C('wine', 1), 'b': C('woad', 2), 'B': C('woad', 1), 'g': C('gilt', 2), 's': C(ramp, 1 if ramp == 'hoar' else 5)})
    return k


WOLF = {  # rows, and where the neck enters
    'calm': ('''
...3....3........
..43...43........
..4o2..4o2.......
..3oO2.3oO2......
.43332333322.....
.44333333332.....
443kk33333kk2....
4443yk333ky332...
444333333433332nn
.44433333444334nn
.554443444444444.
.5555kkkkkkkkkk..
..555554444433...
...5555..........''', (5, 8)),
    'snarl': ('''
32...............
4332..32.........
.43322.4332......
..1433221332.....
.433333333332....
4kk3333333kk22...
443yk3333ky3222nn
4444332323233324n
.4443333233232344
.55444444444444w4
..55kwkkkkkkkwkw.
...5kkRRRRRkkkk..
....55k5w55555...
.....555544......''', (5, 8)),
    'bite': ('''
32...........nn..
4332..32...33nn..
.43322.4323333334
..14332213333344k
.433333333333kw..
4kk333kk333444kw.
444yk3ky444kkw...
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
.4333333333322...
4443333333333322.
444kkk333kkk33322
444333333333332nn
.55444444433333nn
..5555555555554..
...55kkkkkkkkkk..
....55kkkkk44....
......5554.......''', (5, 8)),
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
    'curl': ('''
...........4...3.
...........42..32
..........442.332
..........4423342
........444444333
.....444444444333
..4444444kk443332
nn444444k44443322
nnn44444444443322
.nk5554444444332.
...k555554444333.
....55555544333..''', (8, 11)),
}


def marked(heads, **marks):
    """The same heads with pixels of their own: {face: [(x, y, letters)]}, a ' ' for what is gone."""
    out = dict(heads)
    for face, own in marks.items():
        art = [list(r.ljust(17, '.')) for r in heads[face][0].strip('\n').split('\n')]
        for x, y, letters in own:
            art += [['.'] * 17 for _ in range(y + 1 - len(art))]
            art[y][x:x + len(letters)] = letters.replace(' ', '.')
        out[face] = ['\n'.join(map(''.join, art)), heads[face][1]]
    return out


def harks(heads):
    """And an ear laid back to hear what comes from behind."""
    return dict(heads, hark=marked(heads, calm=[(0, 0, '     '), (0, 1, ' 3    '), (0, 2, ' 443  '), (1, 3, ' 4432')])['calm'],
                back_hark=marked(heads, back=[(0, 0, '     '), (0, 1, ' 2    '), (0, 2, ' 221  '), (1, 3, ' 2211')])['back'])


def scar(x, y):
    """A claw's mark down over an eye, shut for good: `x`, `y` is where it looked from."""
    return [(x + 1, y - 2, 's'), (x - 2, y - 1, '33s'), (x - 1, y, 'ksk'), (x - 1, y + 1, 's'), (x - 1, y + 2, 's')]


# One of a pack leads it: an ear torn, an eye lost, and in its jaws what it had off the last courier.
LEADER = marked(dict(WOLF, scrap=('bBbbg.\nBbbBbb\n.Bbb.b', (2, 0))), calm=[(3, 0, ' '), (2, 1, '4 '), (2, 2, '4 2'), *scar(4, 7), (8, 12, 'bBbbgb'), (8, 13, 'BbbBbb'), (9, 14, 'Bbb.b'), (10, 15, 'b')],
                snarl=[(0, 0, '3 '), (0, 1, '4 '), *scar(3, 6)], bite=[(0, 0, '3 '), (0, 1, '4 '), *scar(3, 6)],
                back=[(3, 0, ' '), (2, 1, '2 '), (2, 2, '2 1')],
                curl=[(11, 0, '  '), (11, 1, ' 4'), (11, 5, 's'), (10, 7, 's'), (10, 8, 's')])
# The second coat: a dark one, its far ear lying down.
LOPPED = marked(WOLF, calm=[(8, 0, ' '), (7, 1, '  '), (7, 2, '   3'), (7, 3, '3322')], back=[(8, 0, ' '), (8, 1, '  '), (7, 2, '  2'), (7, 3, '2221')], curl=[(11, 0, ' '), (11, 1, '  '), (10, 2, '   '), (9, 3, '4443')])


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
    ramp = s.ramp
    if row == 0:  # the pale chest
        s.c.fill(m & s.poly((sx + 1, sy - 1), (sx + 6, sy - 2), (sx + 5, sy + 5), (sx + 2, sy + 3), (sx + 1, sy + 5), (sx - 1, sy + 2)), ramp, 4)
    under = m & ~move(m, 0, -2) & (s.x > hx + 3) & (s.x < sx + 2)
    s.c.fill(under, ramp, 4 if ramp == 'hoar' else 3)


def wolf_pose(act, i):
    tail = [(-10.5, 13.6, 1.3), (-13, 11.4, 2.2), (-14.6, 7, 1.2)]
    if act == 'sit':  # down, its head up: an ear hears something before it does
        b = (0, .4, .8, .4)[i]
        return Pose((-7.4, 4.6 + b * .5), (3, 5.8 + b), (7.4, 12.4 + b * .6), ((11.4, 0), (8.6, 0), (-1.4, 0), (-4.4, 0)), [(-10.4, 3.4, 1.4), (-13.4, 2, 2), (-16.4, 1.4, 1.2)],
                    'hark' if i in (2, 3) else 'calm', flat=True)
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


def curled(s, row, i, tones, heads):
    """Asleep in a ring, its nose under its tail; its side goes up, and down."""
    X, Y, ramp, key, cuts = lambda x: s.mid + x, lambda y: s.floor - y, s.ramp, fur(s.ramp), (.2, .55, .84)
    side = s.limb((X(-7.6), Y(5), 4.4), (X(-2), Y(8 + i), 5), (X(5), Y(7.4 + i), 4.6), (X(8.4), Y(5), 4)) | s.limb((X(-8), Y(2), 2.4), (X(9), Y(2), 2.4))
    side |= hackles(s, X(-7.6), Y(6), X(4), Y(8 + i), 4.4, 4.6, 0)
    face, (ax, ay) = heads['back' if row else 'curl']

    def tail(*at):
        t = s.limb(*[(X(x), Y(y), r) for x, y, r in at])
        s.form(t, ramp, tones, cuts)
        s.c.fill(t & s.blob(X(at[-1][0]), Y(at[-1][1]), 2.6, 2.6), ramp, 5 if ramp == 'hoar' else 4)

    if row:  # its back to us: two ears beyond it
        s.map(X(6) - ax, Y(9) - ay, face, key)
        tail((8, 6, 2), (12, 6.4, 1.8))
        s.form(side, ramp, tones, cuts)
        s.form(s.blob(X(-6), Y(4.6), 5, 4.4), ramp, tones, cuts)
        return
    s.form(side, ramp, tones, cuts)
    s.form(s.blob(X(-7), Y(5), 5, 4.4), ramp, tones, cuts)
    s.map(X(4) - ax, Y(1) - ay, face, key, 2)
    tail((-11, 3.6, 1.6), (-8, 1.6, 2.2), (0, .8, 1.9), (6, .8, 1.9), (9.4, 1.8, 1.4))
    if 'scrap' in heads:  # kept under its chin
        cloth, (ax, ay) = heads['scrap']
        s.map(X(0) - ax, Y(3) - ay, cloth, key, 1)


def wolf(row, act, i, ramp='pelt', heads=WOLF):
    s = Stage()
    s.ramp = ramp
    tones = (4, 3, 2, 1) if ramp == 'hoar' else (3, 2, 1, 0)
    if act == 'lie':
        curled(s, row, i, tones, heads)
        return s.done()
    heads = harks(heads)
    on_four(s, row, wolf_pose(act, i), {
        'ramp': ramp, 'round': (4., 3.3, 5.), 'leg': (2., 1.4, 1.2), 'paw': 1.7, 'paws': (4, 3, 2, 1), 'neck': (4.4, 3.6), 'heads': heads,
        'key': fur(ramp), 'tones': tones, 'tufts': hackles, 'coat': ruff, 'tip': (ramp, 5 if ramp == 'hoar' else 4)})
    return s.done()


# ---------------------------------------------------------------- the crab

SHELL = {str(t): C('rust', t) for t in range(6)}
SHELL.update({'k': INK, 'w': C('stone', 2), 'p': C('stone', 4), 'P': C('stone', 3), 'q': C('stone', 1), 't': C('straw', 2), 'T': C('straw', 1), 'u': C('straw', 0)})
CLAW = {  # the small one
    'open': ('.33....2.', '343...22.', '343...221', '3433.0221', '333302211', '.33322211', '..222111.', '...111...'),
    'shut': ('...33....', '..333.2..', '.3430.22.', '.3430.221', '33330.221', '.33322211', '..222111.', '...111...'),
}
CLAW['wide'] = CLAW['open']
CRUSHER = {  # the great one, chipped in some old quarrel
    'shut': ('......33......', '....3332.2....', '...3.330.22...', '..344330.221..', '.3443330.2211.', '.3433330.2221.', '33433330022211', '33333333022111', '33333332221111', '.333322221111.', '..22222111110.', '....111110....'),
    'wide': ('..33......2...', '.3.3.......22.', '3443.......222', '34433.....2221', '344330...02211', '3433330.022211', '33333330222111', '33333332221111', '.333322221111.', '..22222111110.', '....111110....'),
}
CRUSHER['open'] = CRUSHER['wide']
CRAB = {  # body (across, up), near claw, far claw, eyes, how far into a scuttle
    'idle': [(0, 7, (-13, 12, 'open'), (12, 13, 'shut'), 'up', 0), (0, 6.4, (-13, 11, 'open'), (12, 13, 'shut'), 'up', 0),
             (0, 6.4, (-13, 11, 'shut'), (12, 12, 'shut'), 'up', 0), (0, 7, (-13, 12, 'shut'), (12, 12, 'shut'), 'up', 0)],
    'walk': [(0, 7, (-13, 12, 'open'), (12, 12, 'shut'), 'up', 1), (0, 8, (-13, 13, 'open'), (12, 13, 'shut'), 'up', 2), (1, 7, (-13, 13, 'open'), (12, 14, 'shut'), 'up', 3),
             (0, 7, (-13, 12, 'open'), (12, 14, 'shut'), 'up', 4), (0, 8, (-13, 12, 'open'), (12, 14, 'shut'), 'up', 5), (-1, 7, (-13, 11, 'open'), (12, 13, 'shut'), 'up', 6)],
    'windup': [(-1, 9.4, (-14, 19, 'wide'), (12, 22, 'wide'), 'high', 0), (-2, 10, (-14, 21, 'wide'), (13, 24, 'wide'), 'high', 0)],
    'attack': [(-5, 11, (8, 17, 'wide'), (20, 15, 'wide'), 'up', 2), (-5, 9, (8, 5, 'shut'), (20, 5, 'shut'), 'up', 2), (-2, 7, (-12, 9, 'open'), (14, 8, 'shut'), 'up', 0)],
    'hurt': [(-1, 6, (-14, 8, 'wide'), (11, 16, 'wide'), 'in', 5)],
    'lie': [(0, 5, (-9, 5, 'shut'), (8, 6, 'shut'), 'in', 0), (0, 5.6, (-9, 5.4, 'shut'), (8, 6.4, 'shut'), 'in', 0)],
    'death': [(-1, 7, (-14, 13, 'wide'), (12, 14, 'wide'), 'in', 5), (0, 9, (-14, 9, 'open'), (12, 10, 'open'), 'in', 2), (0, 6, (-14, 5, 'open'), (13, 6, 'open'), None, 0),
              (0, 5, (-14, 4, 'shut'), (13, 5, 'shut'), None, 0), (0, 4.6, (-14, 4, 'shut'), (13, 5, 'shut'), None, 0)],
}
BARNACLE = ('.pp.', 'pqqP', 'pPPP')


def crab(row, act, i):
    s = Stage()
    dx, up, near, far, eyes, step = CRAB[act][i]
    over = eyes is None  # on its back
    cx, cy = s.mid + dx, s.floor - up
    tone = (4, 3, 2, 1)

    def claw(at, great):
        x, y, state = at
        x, y = cx + x, s.floor - y
        side = -1 if not great and x < cx else 1  # in the blow the small arm comes over too
        s.form(s.limb((cx + side * 7, cy + 1, 1.5), (cx + side * 9.6, cy + .6, 1.7), (x, y + 3, 1.3)), 'rust', tone)
        rows, half, top = (CRUSHER[state], 6.5, 8) if great else (CLAW[state], 4, 6)
        s.map(x - half, y - top, rows, SHELL, 9)
        if great and not over:  # the end of somebody's rope, still knotted there
            sway = np.sin((step + i) * np.pi / 3)
            s.map(x - 3, y + 2, ('tTtTtu', '.TuTuT'), SHELL)
            s.form(s.limb((x - 1, y + 4, .7), (x - 1.6 - sway * .6, y + 7, .7), (x - .6 - sway * 1.4, min(s.floor - 1, y + 10), .4)), 'straw', (2, 1, 1, 0))

    def legs():
        for side in (-1, 1):
            for k in (2, 1, 0):
                t = np.sin((step + k * 2 + (side > 0) * 3) * np.pi / 3) if step else 0
                bx, by = cx + side * (6 + k), cy + 2.4 - k
                reach = side * (7.2 + k * 3.4) + t * 1.6
                foot = s.floor + (row == 0) * -k * .7 - max(0, np.cos((step + k * 2 + (side > 0) * 3) * np.pi / 3)) * 2 * bool(step)
                if over:
                    s.form(s.limb((bx, cy - 2, 1), (bx + side * 3, cy - 6 - k, .9), (bx + side * 1, cy - 9 + i, .5)), 'rust', (3, 2, 2, 1))
                else:
                    s.form(s.limb((bx, by, 1.1), (cx + reach * .84 + side * 1.6, by - 1.2 + k * .5, .9), (cx + reach, foot, .4)), 'rust', (3, 2, 2, 1), (.2, .5, .8))

    def stalks():
        for x in (-4, 3):
            tall = {'up': 9, 'high': 10, 'in': 7}[eyes]
            x, y = round(cx) + x + (row == 0), round(cy) - tall
            s.c.line(x, y + 1, x, round(cy) - 4, C('rust', 3)); s.c.line(x + 1, y + 1, x + 1, round(cy) - 4, C('rust', 2))
            s.map(x, y, ('33', '32') if row else ('wk', 'kk') if eyes != 'in' else ('kk',), SHELL)

    shell = s.blob(cx, cy + .4, 9.4, 4.6) | s.poly((cx - 9, cy), (cx - 7, cy - 4), (cx - 3, cy - 6), (cx + 4, cy - 6), (cx + 8, cy - 4), (cx + 9.4, cy))  # broad, and flat on top
    order = (lambda: claw(far, True)), (lambda: claw(near, False))
    if row:
        [c() for c in order]
        if not over:
            stalks()
        legs()
    else:
        legs()
        if not over:
            stalks()
    s.form(shell, 'rust', tone if not over else (5, 4, 4, 3), (.18, .6, .86))
    if over:
        for a in (1, -2):
            s.c.fill(shrink(shell) & (np.abs(s.y - cy - a) < .6), 'rust', 3)
        s.c.fill(shrink(shell) & (np.abs(s.x - cx) < .6), 'rust', 3)
    else:
        groove = shrink(shell) & (np.abs(s.y - cy + 2.6 - ((s.x - cx) / 5.4) ** 2) < .55) & (np.abs(s.x - cx) < 6)
        s.c.fill(groove, 'rust', 2)
        for x in (-6, 6):  # its edge is all small points
            s.c.shade(shell & (np.abs(s.x - cx - x) < 1.2) & (np.abs(s.y - cy - .6) < .6), -1)
        s.map(cx + (2 if row else 3), cy - 5, BARNACLE, SHELL)
        s.map(cx - (5 if row else 7), cy - 3, ('.p.', 'pqP'), SHELL)
        s.map(cx + (-1 if row else 6), cy - 1, ('.p.', 'pqP'), SHELL)
        moss = shell & ~move(shell, 0, 2) & (np.abs(s.x - cx + 1) < 2.4)
        s.c.fill(moss, 'moss', 2); s.hand |= moss
        if row == 0:  # under the brow of its shell, what it chews with
            s.map(cx - 3, cy + 2, ('1kkkkk1', '.2k1k2.', '.1...1.'), SHELL)
    if not row:
        [c() for c in order]
    return s.done()


# ---------------------------------------------------------------- the ghost, whom the marsh kept

DROWNED = {str(t): C('linen', t) for t in range(6)}
DROWNED.update({'k': INK, 'K': C('linen', 0), 'h': (C('linen', 5), C('wraith', 2)), 'H': (C('linen', 3), C('wraith', 1)), 'f': (C('linen', 2), C('wraith', 1)), 'F': (C('linen', 1), C('wraith', 0)), 'o': (C('mist', 4), C('mist', 4)), 'm': C('mire', 3), 'n': C('mire', 2)})
COWL = {  # rows, and where the neck enters
    'calm': ('''
.....455.......
...4555544.....
..455555443....
..4555544433...
.45555444433322
.4555444332221.
45554433KKKK11.
4554433KKffFKK.
4554433KffffFK.
4544433KkkfkkK.
4544332KkkfkkK.
3544332KFfffFK.
3443322KKfFfK..
34433222KFFFK..
.34332221KKK...
.3334322211....''', (6, 13)),
    'wail': ('''
.....455.......
...4555544.....
..455555443....
..4555544433...
.45555444433322
.4555444332221.
45554433KKKK11.
4554433KffffKK.
4544433KkkfkkK.
4544332KkofokK.
3544332KFfffFK.
3443322KFkkkFK.
34433222FkkkF..
.3433322FkkkF..
.33432222FkF...
..3333222.F....''', (6, 13)),
    'back': ('''
.....455.......
...4555544.....
..455555444....
..4555544433...
.455554444333..
.455545444333..
4555355443332..
4554355443332..
4554355443332..
4544344433322..
4544344433322..
3543344333322..
3443334333221..
3443334333221..
.342233322211..
.331232221211..''', (6, 13)),
}
COWL['ow'] = (COWL['wail'][0].replace('o', 'k'), (6, 13))
COWL['empty'] = (COWL['calm'][0].translate(str.maketrans('fF', 'KK')), (6, 13))
FINGERS = {'hang': ('.hH.', 'hhHH', 'hHhH', 'h.hH', 'h.H.', '..H.'), 'hook': ('.hhhh..', 'hhHhhh.', 'hH.h.hh', '...h.h.', '...H.H.', '.....H.'), 'reach': ('..hhh.', 'hhh..h', 'hhhhHH', 'hHH...', '.H.HHH')}
GHOST = {  # up, lean, head (across), face, near hand, far hand, how the shroud drifts
    'idle': [(5, 1, 0, 'calm', (-7, 13, 'hang'), (9, 14, 'hang'), 0), (6, 1, 0, 'calm', (-7, 14, 'hang'), (9, 15, 'hang'), 1), (7, 1, 0, 'calm', (-7, 15, 'hang'), (9, 15, 'hang'), 2), (6, 1, 0, 'calm', (-7, 14, 'hang'), (9, 14, 'hang'), 3)],
    'walk': [(5, 3, 1, 'calm', (-5, 13, 'hang'), (11, 14, 'hang'), 0), (6, 3, 1, 'calm', (-5, 14, 'hang'), (11, 15, 'hang'), 1), (7, 4, 1, 'calm', (-5, 14, 'hang'), (12, 16, 'hang'), 2),
             (7, 4, 1, 'calm', (-5, 14, 'hang'), (12, 15, 'hang'), 3), (6, 3, 1, 'calm', (-5, 13, 'hang'), (11, 14, 'hang'), 4), (5, 3, 1, 'calm', (-5, 12, 'hang'), (11, 13, 'hang'), 5)],
    'windup': [(4, -3, 1, 'wail', (-14, 22, 'hook'), (12, 17, 'hook'), 1), (5, -4, 1, 'wail', (-15, 25, 'hook'), (13, 20, 'hook'), 2)],
    'attack': [(3, 6, 2, 'wail', (12, 11, 'reach'), (17, 18, 'reach'), 3), (2, 7, 2, 'wail', (14, 9, 'reach'), (18, 16, 'reach'), 4), (4, 3, 1, 'calm', (-4, 12, 'hang'), (11, 13, 'hang'), 5)],
    'hurt': [(4, -5, -1, 'ow', (-12, 15, 'hang'), (9, 20, 'hook'), 2)],
}


def ghost(row, act, i):
    s = Stage()
    if act == 'death':
        return ghost_end(s, row, i)
    up, lean, hx, face, near, far, sway = GHOST[act][i]
    x0, y0 = s.mid + lean * .6, s.floor - up
    ny = y0 - 15

    def arm(at, side):
        x, y = s.mid + at[0], s.floor - at[1]
        a = np.array([x0 + side * 4.6, ny + 3.])
        b = np.array([(a[0] + x) / 2 + side * (1.2 if at[2] == 'hang' else 2), (a[1] + y) / 2 + (0 if at[2] == 'hang' else 2.5)])
        cuff = b + (np.array([x, y]) - b) * .4
        s.form(s.limb((*b, .9), (x, y, .8)), 'linen', (4, 3, 2, 1))
        s.form(s.limb((*a, 2.1), (*b, 1.7), (*cuff, 1.9)) | s.limb((*cuff, 1.3), (cuff[0] - 1.6 - max(0, lean) * .3, cuff[1] + 4, .5)), 'linen', (4, 3, 2, 1), (.15, .5, .8))
        s.map(x - 2, y - {'hang': 0, 'hook': 1}.get(at[2], 4), FINGERS[at[2]], DROWNED, 1)

    def head():
        rows, (ax, ay) = COWL['back' if row else face]
        s.map(x0 + hx + lean * .4 - ax, ny + 1 - ay, rows, DROWNED, 1)

    if row:
        arm(far, 1); arm(near, -1)
        shroud(s, x0, y0, lean, sway); head()
    else:
        arm(far, 1)
        shroud(s, x0, y0, lean, sway); head()
        arm(near, -1)
    pale(s, y0)
    return s.done()


def pale(s, y0):
    """By night they have a cold light of their own, that dies down the shroud."""
    c = s.c
    tone = c.c % 8 - 3 - (s.y > y0 - 12) - (s.y > y0 - 7)
    c.glow = np.where((c.c // 8 == RAMP['linen']) & (c.glow < 0) & (tone >= 0), C('wraith', 0) + tone, c.glow)


def shroud(s, x0, y0, lean, sway):
    """What they were wrapped in: whole at the shoulders, torn below, and under that there is nothing."""
    drift = lambda k, j: np.sin(sway * np.pi / 3 + k * 2.6 + j) * 1.3
    back = 2.2 + abs(lean) * .55
    for j, (x, to, low, r) in enumerate(((-3.6, -7, -1, 1.7), (3.6, 4, -6, 1.7), (-2, -4.4, 2, 1.7), (2, 1.6, -2.5, 1.7), (0, -1.4, .5, 1.8))):  # the tatters, the nearest last
        t = s.limb((x0 + x, y0 - 9, r + .6), (x0 + (x + to) / 2 - back * .3 + drift(.4, j) * .5, y0 - 5, r * .8), (x0 + to - back + drift(1, j), min(s.floor - 1, y0 + low), .3))
        s.form(t, 'linen', (3, 3, 2, 1), (.2, .5, .8))
    trunk = s.limb((x0 - 3.6, y0 - 12.4, 2.6), (x0 + 3.4, y0 - 12.4, 2.6)) | s.limb((x0, y0 - 12, 5.2), (x0 - .4, y0 - 7, 4.4))
    s.form(trunk, 'linen', (4, 3, 2, 1), (.16, .55, .82), 0)
    for a, b in ((-2.4, -3.4), (1.6, 1.)):  # it hangs in folds
        s.c.shade(s.limb((x0 + a, y0 - 10, .4), (x0 + b, y0 - 5, .4)) & s.c.a, -1)
    s.c.shade(s.c.a & (s.y > y0 - 4.5), -1)  # wet below
    weed = s.limb((x0 + 4.4, y0 - 14, .7), (x0 + 1, y0 - 10, .7), (x0 + 2, y0 - 6, .7), (x0 + .4 + drift(.5, 1) * .5, y0 - 2, .5)) & s.c.a
    s.c.fill(weed, 'mire', 3)
    s.c.fill(weed & move(weed, 0, 1) & move(weed, 1, 0), 'mire', 2)
    s.hand |= weed


def ghost_end(s, row, i):
    x0 = s.mid
    if i < 2:  # it lets go of the cloth
        shroud(s, x0 - 1 + i, s.floor - 3 + i, -2 * (1 - i), i * 2)
        rows, (ax, ay) = COWL['back' if row else ('ow', 'empty')[i]]
        s.map(x0 - ax - 2 * (1 - i), s.floor - 17 - ay + i * 2, rows, DROWNED, 1)
        if i == 0:
            s.map(x0 - 10, s.floor - 12, FINGERS['hang'], DROWNED, 1); s.map(x0 + 5, s.floor - 13, FINGERS['hang'], DROWNED, 1)
        return s.done()
    wide, high = ((8, 13), (10, 7), (11, 4))[i - 2]
    heap = s.poly((x0 - wide, s.floor), (x0 - wide + 2, s.floor - high * .5), (x0 - 2, s.floor - high), (x0 + 3, s.floor - high * .85), (x0 + wide - 2, s.floor - high * .3), (x0 + wide + 1, s.floor))
    s.form(heap, 'linen', (4, 3, 2, 1), (.18, .5, .8))
    for a, b in ((-4, -7), (0, -1), (4, 6)):
        s.c.shade(s.limb((x0 + a * .5, s.floor - high * .8, .4), (x0 + b, s.floor - 1, .5)) & heap, -1)
    if i == 2:
        rows, (ax, ay) = COWL['back' if row else 'empty']
        s.map(x0 - ax, s.floor - 10 - ay + 2, '\n'.join(rows.strip('\n').split('\n')[:14]), DROWNED, 1)
    weed = s.limb((x0 - 3, s.floor - high * .7, .7), (x0 + 2, s.floor - high * .5, .7), (x0 + 5, s.floor - 1, .6), (x0 + 9, s.floor, .5)) & s.c.a
    s.c.fill(weed, 'mire', 3); s.hand |= weed
    for x, y, r in (((-9, 22, 1.4), (10, 25, 1.2), (7, 19, 1.)), ((-6, 17, 1.2), (5, 21, 1.)), ())[i - 2]:  # what was in it goes up
        s.form(s.limb((x0 + x, s.floor - y, r), (x0 + x + 1, s.floor - y - 3, .4)), 'wraith', (4, 3, 3, 2))
    return s.done()


# ---------------------------------------------------------------- the shade: a tall piece of night

HORN = {
    'near': ('3...........', '2...........', '22...3......', '.2...2......', '.22..2....3.', '..2..2....2.', '3.22.2...22.', '2..222...22.', '22..22.22...', '.22.222.....', '..22222.....', '.....222....', '.......22...'),
    'far': ('...........3', '...........2', '.....3....22', '.....2....2.', '.3...22..22.', '.2....2..2..', '.22...2.22..', '..22..222..3', '...22.22...2', '....222..22.', '....22222...', '...222......', '..22........'),
}
SHED = {'near': ('3...3......', '32..32..3..', '.32.22.32.3', '..22222.322', '....222222.'), 'far': ('..3...3..3.', '3.32.32.32.', '22.222.22..', '.222222....')}  # its antlers, when that is all there is
DARK = {str(t): C('tar', t) for t in range(6)}
DARK.update({'e': (C('slate', 3), C('slate', 4)), 'E': (C('ice', 3), C('ice', 4))})
SLIT = {'calm': ('.....', 'ee.e.'), 'blink': ('.....', '11.1.'), 'glare': ('e....', '.EE.E'), 'wide': ('ee.e.', 'EE.E.'), 'shut': ('.....', '.1..1')}
HOOK = {'down': ('.12.', '1122', '1.21', '1.2.', '..2.'), 'up': ('2...2.', '2.2.2.', '.2.2.2', '.1222.', '..11..'), 'reach': ('..222.', '122..2', '112222', '.11...', '...222')}
STARS = ((-3, 9), (3, 13), (-5, 14), (1, 6), (-1, 17), (5, 8), (-7, 5), (1, 21), (7, 12))  # they keep their places: it passes before them
SHADE = {  # up, lean, height, eyes, near hand, far hand, how its hem and its smoke drift
    'idle': [(3, 0, 24, 'calm', (-9, 9, 'down'), (9, 9, 'down'), 0), (4, 0, 23, 'calm', (-9, 10, 'down'), (9, 10, 'down'), 1), (4, 0, 23, 'calm', (-9, 11, 'down'), (9, 11, 'down'), 2), (3, 0, 24, 'blink', (-9, 10, 'down'), (9, 10, 'down'), 3)],
    'walk': [(3, 3, 23, 'calm', (-7, 9, 'down'), (10, 10, 'down'), 0), (4, 3, 23, 'calm', (-7, 10, 'down'), (10, 11, 'down'), 1), (5, 4, 22, 'calm', (-6, 11, 'down'), (11, 11, 'down'), 2),
             (5, 4, 22, 'calm', (-6, 10, 'down'), (11, 10, 'down'), 3), (4, 3, 23, 'calm', (-7, 9, 'down'), (10, 9, 'down'), 4), (3, 3, 23, 'calm', (-7, 9, 'down'), (10, 9, 'down'), 5)],
    'windup': [(4, -4, 24, 'glare', (-14, 24, 'up'), (11, 25, 'up'), 1), (4, -5, 24, 'glare', (-15, 26, 'up'), (11, 27, 'up'), 2)],
    'attack': [(3, 6, 20, 'glare', (6, 13, 'reach'), (13, 17, 'reach'), 3), (2, 7, 18, 'glare', (11, 5, 'reach'), (15, 9, 'reach'), 4), (3, 3, 23, 'calm', (-4, 9, 'down'), (11, 10, 'down'), 5)],
    'hurt': [(3, -6, 21, 'shut', (-12, 14, 'up'), (5, 18, 'up'), 2)],
    'death': [(3, -5, 21, 'wide', (-12, 14, 'up'), (5, 18, 'up'), 2), (2, 0, 16, 'wide', (-10, 12, 'up'), (9, 12, 'up'), 3), (1, 0, 11, 'calm', (-10, 7, 'up'), (9, 7, 'up'), 4), (0, 0, 6, None, None, None, 5), (0, 0, 2, None, None, None, 0)],
}


def shade(row, act, i):
    s = Stage()
    up, lean, h, eyes, near, far, sway = SHADE[act][i]
    y0, x0, going = s.floor - up, s.mid, i if act == 'death' else 0
    middle = lambda k: x0 + lean * k ** 1.2 + np.sin(sway * np.pi / 3 + k * 4) * 1.2 * (1 - k) + (k > .72) * (lean < 3)
    girth = lambda k: np.interp(k, (0, .1, .35, .6, .68, .74, .8, .92, 1), (7.4, 8.2, 6.6, 5.8, 5.2, 3.4, 3.2, 3, 1.6)) + going * 1.1 * (k < .7)
    k = np.clip((y0 - s.y + .5) / h, 0, 1)
    u = (s.x - middle(k) + 9) / 18 * 4 + sway * .17
    m = (np.abs(s.x - middle(k)) <= girth(k)) & (s.y <= y0) & (s.y > y0 - h) & ((y0 - s.y) >= np.abs(u % 1 - .5) * (11 if h > 9 else 2))

    def hand(at):
        if at:
            x, y, side = x0 + at[0], s.floor - at[1], -1 if at is near else 1
            s.form(s.limb((middle(.6) + side * 5, y0 - h * .62, 1.7), ((middle(.6) + side * 8 + x) / 2, (y0 - h * .56 + y) / 2 + 1.5, 1.1), (x, y, .8)), 'tar', (2, 1, 1, 0))
            s.map(x - 2, y - (4 if at[2] == 'up' else 0), HOOK[at[2]], DARK)

    def smoke():  # its edge goes up in smoke, all along
        for j, (at, side) in enumerate(((.7, -1), (.52, -1), (.34, -1), (.16, -1), (.64, 1), (.42, 1), (.2, 1))):
            q = ((sway + j * 2.3) % 6) / 6
            x, y = middle(at) + side * girth(at), y0 - h * at
            back = max(0, lean) * .45 + 1.2 + q * 1.6
            s.form(s.poly((x - side * 2, y + 2), (x + side * .4, y + 1), (x + side * (1.2 - q) - back * .4, y - 2), (x - back, y - 4 - q * 3), (x - side * 2, y - 2)), 'tar', (2, 1, 1, 0))

    def horns():
        if going > 2:
            s.map(x0 - 13, s.floor - 4, SHED['near'], DARK); s.map(x0 + 2, s.floor - 3, SHED['far'], DARK)
            return
        y = y0 - h - 8
        s.map(middle(1) - 12, y, HORN['near'], DARK)
        s.map(middle(1) - 1, y, HORN['far'], DARK)

    def cloak():
        s.form(m, 'tar', (2, 1, 0, 0), (.07, .3, .8))
        s.c.fill(shrink(m, 2) & (k < .5) & (np.abs(u % 1 - .5) < .14), 'tar', 1)
        inside = shrink(m, 2)
        for j, (x, y) in enumerate(STARS):
            x, y = round(x0 + x), s.floor - y
            if inside[y, x] and (j + sway) % 4:
                s.map(x, y, ('*',), {'*': (C('tar', 3 + (j % 3 == 0)), C('slate', 3 + (j % 3 == 0)))})

    if row or going > 2:
        smoke(); hand(near); hand(far); cloak(); horns()
        return s.done()
    horns(); smoke(); hand(far); cloak()
    if eyes:
        s.map(middle(.86) - 1, y0 - h * .88, SLIT[eyes], DARK)
    hand(near)
    return s.done()


# ---------------------------------------------------------------- the mimic: a good old chest, until it opens

HOLD = {'y': C('gilt', 3), 'Y': C('gilt', 2), 'o': C('gilt', 1), 'O': C('gilt', 0), 'k': INK, 'W': C('pale', 4), 'w': C('pale', 3), 'v': C('pale', 2), 'u': C('pale', 1),
        'e': (C('amber', 3), C('amber', 3)), 'E': (C('amber', 5), C('amber', 5)), 'c': C('gilt', 3), 'C': C('gilt', 4)}
LOCK = ('.YYY.', 'yYYYo', 'YYkYo', 'YYkoo', '.ooO.')
FANGS = {  # where the planks gave: long splinters, no two alike
    'above': ('WwvWwWwwvWwwWwvWwv', 'Ww.Wv.wwv.Ww.wv.Ww', 'W..v..Ww...w..v..W', '......W.......... ', '......v...........'),
    'below': ('...........W......', '..W....W...Ww...W.', '.Ww..w.Wv..Wv..wWv', 'wWwvwWwWwvwWwvwWwv'),
}
MIMIC = {  # up (its belly above the ground), how far its lid gapes, lean, tongue, how far into a step
    'idle': [(3, 1, 0, None, 0), (3, 2, 0, None, 0), (3, 1, 0, None, 0), (3, 0, 0, None, 0)],
    'walk': [(5, 2, 0, None, 1), (6, 3, 0, None, 2), (5, 2, 0, None, 3), (5, 2, 0, None, 4), (6, 3, 0, None, 5), (5, 2, 0, None, 6)],
    'windup': [(5, 9, -3, None, 0), (6, 11, -4, None, 0)],
    'attack': [(6, 9, 2, 'lash', 2), (3, 3, 4, 'bite', 2), (4, 3, 1, None, 0)],
    'hurt': [(3, 5, -4, None, 5)],
    'death': [(3, 6, -3, None, 5), (2, 8, -2, 'out', 0), (0, 6, 0, 'out', 0), (0, 2, 0, None, 0), (0, 0, 0, None, 0)],
}


def mimic(row, act, i):
    s = Stage()
    up, gape, lean, tongue, step = MIMIC[act][i]
    dead = act == 'death' and i > 1
    x0, y0 = round(s.mid + (lean if act == 'attack' else lean * .4)), s.floor - up
    w, h, dome = 20, 9, 7  # the trunk itself, and its lid
    left = x0 - w // 2

    for k in (2, 1, 0):  # its legs, thin and dark: folded close while it is a chest, three on either hand
        for side in (-1, 1):
            turn = (step + k * 2 + (side > 0) * 3) * np.pi / 3
            t, lift = (np.sin(turn) * 1.5, max(0, np.cos(turn)) * 2.4) if step else (0, 0)
            foot = s.floor - lift
            if dead:
                leg = s.limb((x0 + side * 8, y0 - 2, .8), (x0 + side * (11 + k * 1.6), y0 - 5 + k * 1.4, .8), (x0 + side * (12 + k * 2), y0, .5))
            elif act == 'idle':
                leg = s.limb((x0 + side * (4 + k * 2), y0, .8), (x0 + side * (6 + k * 3), y0 + .4 - k * .9, .8), (x0 + side * (5.4 + k * 3.2), foot, .5))
            elif k == 0:
                leg = s.limb((x0 + side * 5, y0 - 1, .8), (x0 + side * 5.4 + t, foot, .5))
            else:
                fx = x0 + side * (7.4 + k * 4.8) + t
                leg = s.limb((x0 + side * 8, y0 - 2, .9), (fx - side * .8, y0 - 3 - k * 2 - (gape > 6) * k, .9), (fx + side * .4, foot, .5))
            s.form(leg, 'cocoa', (3, 2, 1, 0), (.2, .5, .8))

    def boards(x, y, tall, lid=False):
        m = np.zeros((s.n, s.n), bool)
        m[max(0, y):y + tall, x:x + w] = True
        if lid:
            for j, cut in enumerate((3, 1)):
                m[y + j, x:x + cut] = m[y + j, x + w - cut:x + w] = False
            tone = np.where(s.y < y + 2, 4, np.where(s.y < y + 5, 3, 2)) - (s.x > x + w - 4)
            seams = (s.y == y + 2) | (s.y == y + 5)
        else:
            tone = np.where(s.x < x + 9, 3, 2) - (s.x > x + w - 3)
            seams = (s.y == y + 3) | (s.y == y + 6) | (s.y == y + tall - 1)
        s.c.fill(m, 'cocoa', tone)
        s.c.fill(m & seams, 'cocoa', 1)
        for a, b in ((x + 7, y + 1), (x + 12, y + 4), (x + 6, y + 6)):  # a board ends here, there it has split
            s.c.fill(m & (s.x == a) & (np.abs(s.y - b) < 1), 'cocoa', 1)
        for bx in (x + 1, x + w - 4):
            band = m & (s.x >= bx) & (s.x < bx + 3)
            s.c.fill(band, 'gilt', np.where(s.x == bx, 2, 1) - (s.x == bx + 2))
            s.c.fill(band & (s.x == bx + 1) & ((s.y - y) % 4 == 1), 'gilt', 3)
        s.c.fill(m & (s.x == x + w - 1) & (s.y == y + (4 if lid else 0)), 'cocoa', 0)  # a corner gone
        s.hand |= m
        return m

    rim, lid_y = y0 - h + 1, y0 - h + 1 - gape - dome
    slip = round(-lean * .4) if gape > 4 else 1 if dead and i == 4 else 0
    if row:
        boards(left, rim, h)
        boards(left + slip, lid_y, dome + gape, True)
        s.c.fill((s.y == rim - 1) & (s.x >= left) & (s.x < left + w), 'cocoa', 0)
        for hx in (left + 2, left + w - 4):
            s.map(hx, rim - 2, ('yY', 'Yo', 'oO'), HOLD)
    else:
        if gape:
            maw = np.zeros((s.n, s.n), bool)
            maw[lid_y + dome - 1:rim + 1, left + 1:left + w - 1] = True
            s.c.fill(maw, 'ink', 0); s.hand |= maw
            if gape > 4:  # a throat
                s.c.fill(maw & (((s.x - x0 + .5) / 6.5) ** 2 + ((s.y - rim) / (gape * .6)) ** 2 < 1), 'wine', 0)
            if act not in ('hurt', 'death'):  # and something wet that looks out, deep in
                deep = lid_y + dome + max(0, gape // 2 - 1)
                for ex, ey, what in (((3, 0, 'E'), (5, 0, 'e'), (15, 0, 'E')) if gape < 5 else ((5, 0, 'Ee'), (9, -2, 'E'), (12, 1, 'Ee'))):
                    s.map(left + ex, deep + ey, (what,), HOLD)
        boards(left, rim, h)
        boards(left + slip, lid_y, dome, True)
        if gape > 1:
            keep = min(5, gape - 1 if gape < 5 else 5)
            s.map(left + 1 + slip, lid_y + dome, FANGS['above'][:keep], HOLD)
            if gape > 4:
                s.map(left + 1, rim - 4, FANGS['below'], HOLD)
        s.map(x0 - 3, rim - 1 if gape < 5 else rim, LOCK, HOLD)
    whip = {'lash': [(0, 1, 1.9), (5, -1.6, 1.7), (10, -1, 1.5), (13, 2, 1.2), (15.4, 1, .7)], 'bite': [(0, 1, 1.5), (5, 3, 1.3), (8, 2, .8)], 'out': [(0, 1, 1.6), (5, 4, 1.6), (9, up + 8, 1.2)]}.get(tongue)
    if whip and not row:
        t = s.limb(*[(x0 + 2 + x, rim - 1 + y, r) for x, y, r in whip])
        s.form(t, 'wine', (4, 3, 2, 1), (.2, .55, .85))
    if dead and i > 2:  # it ate well
        for x, y in ((-13, 1), (-9, 0), (12, 0), (15, 1), (9, 1))[:3 + (i > 3) * 2]:
            s.map(x0 + x, s.floor - y, ('cC', 'Yy')[:1 + (y > 0)], HOLD)
    return s.done()


# ---------------------------------------------------------------- the king of the slimes: the bog itself, and a drowned crown

CROWN = ('.G.........', '.GG........', '.GQg.GG....', '.gGQgGQg..G', '.ggGGGGG.GG', '..qgGrGGGQg', '...qqggGrGg', '.....qqqggq', '........qq.')  # askew
FALLEN = ('g...G...g', 'Gg.GQg.gG', 'gGgGQGgGg', 'qgGGrGGgq', '.qqgggqq.')
SIGN = ('...44...........', '...434..........', '..444444444.....', '.4434433434444..', '44433333333333..', '.33323332332....', '..2222434.......', '......434.......', '.......434......', '.......434......', '........434.....', '........434.....', '.........434....', '.........434....', '..........434...', '..........434...', '...........33...')
SKULL = ('..bbbb......', '.bbbbbbb....', 'bbbkkbbbbb..', 'bBBkkkBbbbbb', 'BBB.kBBbbkkb', '.BB..BBBBBB.', '......B.B.B.')  # a horse's, long in the jaw
MIRE = {'4': C('bog', 3), '3': C('bog', 0), '2': C('bog', 0), 'b': C('weed', 4), 'B': C('weed', 3), 'k': C('bog', 0), 'g': C('gilt', 2), 'G': C('gilt', 2), 'Q': C('gilt', 3), 'q': C('gilt', 1), 'r': C('wine', 2),
        'm': C('moss', 3), 'M': C('moss', 4), 'n': C('moss', 2)}
BARE = dict(MIRE, **{'4': C('timber', 3), '3': C('timber', 2), '2': C('timber', 1), 'b': C('ivory', 3), 'B': C('ivory', 2), 'k': INK, 'g': C('gilt', 2), 'G': C('gilt', 3), 'Q': C('gilt', 4)})
SEDGE = ('....M...', '.M..m...', '.mm.mm.M', '..mMmm.m', '..mMmmmm', '.nmmmnmn')
KING = {  # w, h, lean, up, under, dx, crown (across, sunk by)
    'idle': [(44, 31, 3, 0, 0, 0, 0, 4), (45, 30, 4, 0, 0, 0, 0, 4), (44, 31, 3, 0, 0, 0, 0, 4), (43, 32, 2, 0, 0, 0, 0, 5)],
    'walk': [(49, 25, -1, 0, 0, 0, 0, 5), (39, 36, 5, 1, .4, 0, 0, 5), (41, 33, 4, 7, .9, 0, -1, 4), (41, 33, 0, 5, .9, 0, -1, 1), (54, 21, 1, 0, 0, 0, 0, 1), (42, 34, 2, 0, 0, 0, 0, 5)],
    'windup': [(46, 40, -11, 0, 0, 2, 1, 5), (45, 43, -13, 0, 0, 2, 1, 5)],
    'attack': [(48, 30, 13, 6, .8, -1, -3, 3), (60, 16, 3, 0, 0, 2, 0, 0), (48, 27, 3, 0, 0, 2, 0, 4)],
    'hurt': [(49, 26, -7, 0, 0, -1, -2, 2)],
    'death': [(50, 25, -4, 0, 0, 0, -1, 2), (46, 39, 0, 0, .3, 0, 0, 5)],
}


def king_slime(row, act, i):
    s, ramp, cx, y0 = Stage(72, 61), 'bog', 35.5, 60
    if act == 'death' and i > 1:
        m = s.dome(cx, (56, 50, 40)[i - 2], (9, 6, 4)[i - 2], y0)
        gel(s, m, ramp, 2 if i < 4 else 1)
        if i == 2:
            drops(s, cx, y0 - 5, ramp, [(np.cos(a) * d, -np.sin(a) * d, r) for a, d, r in ((-2.8, 24, 3), (-2.4, 30, 2.2), (-2.0, 26, 3.4), (-1.5, 33, 2.4), (-1.1, 27, 3.2), (-.7, 31, 2.4), (-.35, 25, 3), (-1.75, 40, 1.5))])
        if i == 3:
            drops(s, cx, y0, ramp, ((-30, 1, 2), (29, 1, 2.4), (-26, 9, 1.4), (24, 12, 1.6)))
        for x, y, rows in ((-20, (22, 13, 12)[i - 2], SIGN), (6, (15, 8, 7)[i - 2], SKULL), (-4, (32, 8, 6)[i - 2], CROWN if i == 2 else FALLEN)):
            sunk(s, m, cx + x, y0 - y, rows, BARE, BARE)
        return s.done()
    w, h, lean, up, under, dx, kx, into = KING[act][i]
    cx, y0 = cx + dx, y0 - up
    m = slump(s, cx, w * .8, h, y0, lean, under, 1.9, 4.4) | slump(s, cx, w, h * .4, y0, lean * .3, under, 2., 2.8)
    gel(s, m, ramp, 3, (4, 3, 1))
    tilted = lambda y: cx + lean * max(0., min(1., y / h)) ** 1.4
    for x, wide in ((-3, 2.2), (4, .8)):  # light goes through it aslant
        s.c.fill(shrink(m, 4) & (s.c.c == C(ramp, 1)) & (np.abs(s.x - tilted(h * .5) - x - (s.y - y0 + h * .5) * .55) < wide), ramp, 2)
    silt = shrink(m, 2) & (s.y > y0 - h * .15 + 1.2 * np.sin(s.x * .33)) & (up == 0)  # what the bog lies on, it carries about
    s.c.fill(silt, 'peat', 1)
    s.c.fill(silt & ~move(silt, 0, 1), 'peat', 2)
    wet = dict(MIRE, b=C('weed', 3), B=C('bog', 3)) if row else MIRE  # from behind, its bones lie deeper in it
    put = lambda x, y, rows: sunk(s, m, tilted(y) + x - len(rows[0]) / 2, y0 - y, rows, wet, BARE)
    put(8, h * .36, SKULL)
    ribs = np.zeros((s.n, s.n), bool)  # and the ribs of whatever drank there
    rx, ry = tilted(h * .4) - 13, y0 - h * .42
    for j, long in enumerate((.2, .27, .25, .16)):  # a spine that sags, and what hangs from it curves under
        a = rx + j * 4
        ribs |= s.limb((a, ry + j * .7, .5), (a + 2.4, ry + h * long * .5 + j * .7, .5), (a + 1.6, ry + h * long * .85 + j * .7, .5), (a - .4, ry + h * long + j * .7, .4))
    ribs |= s.limb((rx - 3, ry + .6, .6), (rx + 4, ry - .4, .7), (rx + 14, ry + 2.6, .6))
    ribs &= shrink(m, 2) & ~s.hand
    s.c.fill(ribs, 'weed', 3 - row)
    s.c.fill(ribs & ~move(ribs, 0, 1), 'weed', 4 - row)
    s.hand |= ribs
    s.c.glow = np.where(shrink(m) & (s.c.c // 8 == RAMP['weed']), C('bog', 3), s.c.glow)  # one sees its bones by its own light
    if act != 'attack' or i != 1:
        put(-12, h * .98, SIGN)
    top = int(np.where(m.any(1))[0][0])
    peak = np.where(m[top + 1])[0].mean()
    crust = m & ~move(m, 0, 2) & (s.y < y0 - h * .22)  # what grows on still water grows on it
    grown = crust & (np.sin((s.x - cx + 3 - 6 * row) * .55) + .6 * np.sin((s.x - cx) * .23 + 1) > .35)
    s.c.fill(grown, 'moss', 3)
    s.c.fill(grown & ~move(m, 0, 1), 'moss', 4)
    s.hand |= grown
    px = round(cx - w * .27)
    s.map(px - 4, np.where(m[:, px])[0][0] - 5, [r[::-1] for r in SEDGE] if row else SEDGE, MIRE)
    for x, long in ((.2, 6), (.27, 9), (.34, 5)):  # and hangs over its brow
        px = round(tilted(h * .8) + w * (x - .3 * row))
        col = np.where(m[:, px])[0]
        if len(col):
            strand = s.limb((px, col[0], .6), (px + .8 * np.sin(px), col[0] + long, .5)) & m
            s.c.fill(strand, 'moss', 3); s.hand |= strand
    j = top + 4  # a hard light on its skin
    left = int(np.where(m[j])[0][0]) + 3
    for x, y in ((left, 2), (left, 3), (left, 4), (left + 1, 1), (left + 1, 2), (left + 2, 0), (left + 2, 1), (left + 3, 0), (left - 1, 6), (left - 1, 7)):
        if shrink(m)[j + y, x]:
            s.c.dot(x, j + y, C(ramp, 5)); s.hand[j + y, x] = True
    rising = .12 + .12 * i if act == 'idle' else .2
    for x, y in ((17, .3), (2, rising), (-6, .1)):
        px, py = round(cx + x * w / 44), round(y0 - h * y)
        if shrink(m, 3)[py, px] and not s.hand[py, px]:
            s.map(px, py, ('hl', 'l.'), dict(h=C(ramp, 5), l=C(ramp, 4)))
    sunk(s, m, peak - 5 + kx + 1 - 2 * row, top - 7 + into, [r[::-1] for r in CROWN] if row else CROWN, MIRE, BARE)
    if act == 'attack' and i == 1:
        drops(s, s.mid, y0, ramp, ((-29, 8, 2), (30, 11, 2.2), (26, 18, 1.6), (-24, 15, 1.4), (31, 4, 1.4)))
    return s.done()


# ---------------------------------------------------------------- who there is

CAST = {  # draw, columns, what a sword hits, where it leaves the ground
    'slime': (slime, FIGHT, [13, 23, 22, 17], HOP),
    'slime_small': (slime_small, FIGHT, [18, 30, 12, 10], HOP),
    **{kind + pack: (partial(wolf, ramp=ramp, heads=heads), CAMP, [9, 19, 31, 21], ('attack',))  # a pack's first, every other one, its leader
       for kind, coat, other in (('wolf', 'pelt', 'oldwolf'), ('frost_wolf', 'hoar', 'slate'))
       for pack, ramp, heads in (('', coat, WOLF), ('_second', other, LOPPED), ('_leader', coat, LEADER))},
    'crab': (crab, FIGHT + CAMP[-1:], [11, 24, 26, 16], ()),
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
    import deer
    import farm
    import fowl
    import fox
    cast, facts = dict(CAST, **farm.CAST, **fowl.CAST, **deer.CAST, **fox.CAST), {}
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
        if kind in STEPS:
            facts[kind]['stride'] = STEPS[kind]
    with open(os.path.join(folder, 'beasts.json'), 'w', encoding='utf-8') as out:
        out.write('{\n' + ',\n'.join('  %s: %s' % (json.dumps(k), json.dumps(facts[k])) for k in sorted(facts)) + '\n}\n')


if __name__ == '__main__':
    draw(sys.argv[1:])
