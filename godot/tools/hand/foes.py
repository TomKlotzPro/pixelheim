"""The foes on two legs: one body with joints, a gait and a blow for each, and the sheets they make (who they are: foes_who.py).

    python foes.py              every sheet and foes.json, in assets/world/foes
    python foes.py goblin orc   only those

A place on the body is told from between the feet, y down: (0, -5) is five pixels above the ground."""
import json
import math
import os
import sys
from types import SimpleNamespace
import numpy as np
from kit import *

HERE = os.path.join(WORLD, 'foes')
FRONT, SIDE, BACK = 0, 1, 2
COLUMNS = {'idle': 4, 'walk': 6, 'windup': 2, 'attack': 3, 'hurt': 1, 'death': 4}
FPS = {'idle': 4, 'walk': 10, 'windup': 6, 'attack': 12, 'hurt': 8, 'death': 8, 'sit': 3, 'lie': 1, 'yields': 7}
# What those that camp do there, after all the rest: by the fire, and asleep on one side; and those that can speak, beaten: their hands up, what they held on the ground.
CAMP = {'sit': 4, 'lie': 2, 'yields': 2}

# A foot's way through a step: how far ahead, how high. The other foot is three frames behind.
STEP = [(1, 0), (.35, 0), (-.35, 0), (-1, 0), (-.4, 1), (.5, .8)]

# Letters of the maps. Digits are the tones of the foe's own skin.
KEY = {'k': INK, 'K': C('ink', 1), 'D': C('ink', 2)}
for _ramp, _letters in {'timber': 'abcdef', 'stone': 'lJjiIL', 'plaster': 'uUVvWw', 'red': 'XxrRP', 'flame': 'qygGY',
                        'lilac': 'oOmMN', 'skin': 'StsF', 'wraith': '~=%&@'}.items():
    for _i, _l in enumerate(_letters):
        KEY[_l] = C(_ramp, _i)
KEY['z'] = (C('fel', 2), C('fel', 3))
KEY['Z'] = (C('fel', 3), C('fel', 3))
KEY['*'] = (C('flame', 2), C('flame', 3))
KEY['+'] = (C('flame', 3), C('flame', 4))
KEY['-'] = (C('flame', 1), C('flame', 2))


def rows(text):
    return [r.strip() for r in text.strip().split('\n')]


def tilted(art, turn, mid=(0, 0)):
    """A map laid over by `turn` degrees (above 0: its top goes left), and where its place `mid` went. It is doubled twice along its own lines
    first and sampled from that, so a line stays a line."""
    wide = max(map(len, art))
    a = np.array([list(r.ljust(wide, '.')) for r in art])
    h, w = a.shape
    for _ in range(2):
        p = np.pad(a, 1, constant_values='.')
        up, left, right, down = p[:-2, 1:-1], p[1:-1, :-2], p[1:-1, 2:], p[2:, 1:-1]
        big = a.repeat(2, 0).repeat(2, 1)
        big[::2, ::2] = np.where((left == up) & (up != right) & (left != down), left, a)
        big[::2, 1::2] = np.where((up == right) & (up != left) & (right != down), right, a)
        big[1::2, ::2] = np.where((left == down) & (left != up) & (down != right), left, a)
        big[1::2, 1::2] = np.where((down == right) & (left != down) & (up != right), right, a)
        a = big
    n = math.ceil(math.hypot(h, w)) | 1
    c, s = math.cos(math.radians(turn)), math.sin(math.radians(turn))
    v, u = np.mgrid[0:n, 0:n] - n // 2
    x, y = np.floor((u * c - v * s + w / 2) * 4).astype(int), np.floor((u * s + v * c + h / 2) * 4).astype(int)
    on = (x >= 0) & (y >= 0) & (x < 4 * w) & (y < 4 * h)
    out = np.where(on, a[np.clip(y, 0, 4 * h - 1), np.clip(x, 0, 4 * w - 1)], '.')
    mx, my = mid[0] + .5 - w / 2, mid[1] + .5 - h / 2
    return [''.join(r) for r in out], (round(mx * c + my * s) + n // 2, round(my * c - mx * s) + n // 2)


def stroke(n, pts, w):
    """A line `w` pixels thick; from three up its ends are round."""
    m = np.zeros((n, n), bool)
    dabs = [(i, j) for i in range(w) for j in range(w) if w < 3 or not (i in (0, w - 1) and j in (0, w - 1))]
    for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
        k = math.ceil(max(abs(x1 - x0), abs(y1 - y0))) or 1
        for s in range(k + 1):
            x = math.floor(x0 + (x1 - x0) * s / k - (w - 1) / 2 + .5)
            y = math.floor(y0 + (y1 - y0) * s / k - (w - 1) / 2 + .5)
            for i, j in dabs:
                if 0 <= x + i < n and 0 <= y + j < n:
                    m[y + j, x + i] = True
    return m


def lit(m, tone, up=1, down=1):
    """Tones for a shape with the light at its upper left: the edge that looks there is lighter, the far one darker."""
    out = lambda dx, dy: (~move(m, dx, dy)).astype(int)
    s = out(1, 0) + out(0, 1) - out(-1, 0) - out(0, -1)
    return tone + (s > 0) * up - (s < 0) * down


def elbow(a, b, half, way):
    """The joint between two places, each half of the limb `half` long; `way` is the side it folds to."""
    dx, dy = b[0] - a[0], b[1] - a[1]
    d = math.hypot(dx, dy) or .01
    h = math.sqrt(max(0, half * half - d * d / 4)) * way
    return a[0] + dx / 2 - dy / d * h, a[1] + dy / 2 + dx / d * h


def crescent(n, x0, y0, r, a0, a1, thick):
    """The way a blade went, from a0 round to a1 (degrees, 90 is up), thickest where it is now. Returns the mask and 0..1 along it."""
    y, x = np.mgrid[0:n, 0:n]
    sign = 1 if a1 > a0 else -1
    t = ((np.degrees(np.arctan2(y0 - y, x - x0)) - a0) * sign % 360) / abs(a1 - a0)
    d = np.hypot(x - x0, y - y0)
    return (t <= 1) & (d <= r) & (d >= r - thick * t ** .7), t


# The blows, five poses each: two that threaten (the second is held), three that strike. Hands are in arm's lengths from between the
# shoulders; `turn` is where the thing held points (0 ahead, 90 up); `level`: 0 behind the body, 1 behind the head, 2 before all.
BLOWS = {
    'overhead': {
        SIDE: [dict(chest=(-1, 0), head=(-1, 0), hand=(-.2, -.9), turn=105, level=1),
               dict(hip=(-1, 1), chest=(-2, 0), head=(-2, 1), feet=((-2, 0), (3, -2)), hand=(-.6, -.95), turn=138, level=1, face='roar'),
               dict(hip=(1, 0), chest=(2, 0), head=(2, 0), feet=((-3, 0), (3, 0)), hand=(.85, -.55), turn=30, arc=(150, 30), face='roar'),
               dict(hip=(2, 1), chest=(3, 1), head=(3, 1), feet=((-4, 0), (4, 0)), hand=(1., .45), turn=-35, arc=(60, -35), hit=1, face='roar'),
               dict(hip=(1, 1), chest=(2, 1), head=(2, 1), feet=((-3, 0), (3, 0)), hand=(.95, .5), turn=-40)],
        FRONT: [dict(chest=(0, -1), hand=(-.5, -.8), turn=115, level=1, offlevel=1),
                dict(hip=(0, -1), chest=(0, -1), head=(0, 1), hand=(-.3, -1.2), turn=125, off=(.95, -.7), level=1, offlevel=1, face='roar'),
                dict(hip=(0, 1), chest=(0, 1), head=(0, 1), hand=(-.15, .15), turn=-80, short=.85, face='roar', arc=(125, 262)),
                dict(hip=(0, 1), chest=(0, 1), head=(0, 2), hand=(0, .6), turn=-88, short=.85, hit=1, face='roar', arc=(200, 268)),
                dict(hip=(0, 1), chest=(0, 1), head=(0, 1), hand=(-.1, .6), turn=-85, short=.85)],
        BACK: [dict(chest=(0, -1), hand=(.5, -.8), turn=65, level=1, offlevel=1),
               dict(hip=(0, 1), chest=(0, 0), head=(0, 1), hand=(.3, -1.2), turn=55, off=(-.95, -.7), level=1, offlevel=1),
               dict(hip=(0, -1), chest=(0, -1), head=(0, 0), hand=(.2, -1.), turn=88, short=.8, level=0, offlevel=0, arc=(20, 100)),
               dict(hip=(0, -1), chest=(0, -1), head=(0, 1), hand=(.1, -.75), turn=92, short=.7, level=0, offlevel=0, hit=1),
               dict(hip=(0, 0), chest=(0, -1), head=(0, 1), hand=(.2, -.6), turn=88, short=.7, level=0, offlevel=0)]},
    'slash': {
        SIDE: [dict(chest=(-1, 0), head=(0, 0), hand=(-.7, -.5), turn=120, off=(.8, .1), level=1),
               dict(hip=(-1, 1), chest=(-2, 0), head=(-1, 1), feet=((-3, 0), (3, -1)), hand=(-.85, -.75), turn=118, off=(1., -.1), level=1, face='roar'),
               dict(hip=(1, 0), chest=(2, 0), head=(2, 0), feet=((-3, 0), (4, 0)), hand=(.95, -.2), turn=20, off=(-.7, .3), arc=(150, 20), face='roar'),
               dict(hip=(2, 1), chest=(2, 0), head=(3, 1), feet=((-4, 0), (4, 0)), hand=(.9, .45), turn=-38, off=(-.8, .2), arc=(70, -38), hit=1, face='roar'),
               dict(hip=(1, 1), chest=(1, 0), head=(2, 0), feet=((-3, 0), (3, 0)), hand=(.6, .7), turn=-50, off=(-.5, .5))],
        FRONT: [dict(chest=(1, 0), hand=(-1., -.4), turn=115, offlevel=1, off=(.7, .3), level=1),
                dict(hip=(1, 1), chest=(1, 0), head=(1, 0), hand=(-1.15, -.75), turn=112, offlevel=1, off=(.95, -.1), level=1, face='roar'),
                dict(hip=(0, 0), chest=(0, 1), head=(0, 1), hand=(-.1, .45), turn=-75, offlevel=1, off=(.9, .2), arc=(165, 290), face='roar'),
                dict(hip=(-1, 1), chest=(0, 1), head=(0, 1), hand=(.55, .5), turn=-25, offlevel=1, off=(1., .1), arc=(230, 335), hit=1, face='roar'),
                dict(hip=(0, 1), chest=(0, 0), head=(0, 1), hand=(.3, .7), turn=-40, offlevel=1, off=(.8, .5))],
        BACK: [dict(chest=(-1, 0), hand=(1., -.4), turn=65, off=(-.7, .3)),
               dict(hip=(-1, 1), chest=(-1, 0), head=(-1, 1), hand=(1.15, -.7), turn=52, off=(-.9, 0)),
               dict(hip=(0, -1), chest=(0, 0), head=(0, 0), hand=(.45, -.9), turn=95, off=(-.9, .1), level=0, arc=(0, 100)),
               dict(hip=(1, -1), chest=(0, 0), head=(0, 0), hand=(-.6, -.75), turn=135, off=(-.9, .3), level=0, arc=(50, 140), hit=1),
               dict(hip=(0, 0), chest=(0, 0), head=(0, 0), hand=(-.3, -.5), turn=130, off=(-.8, .5), level=0)]},
    'thrust': {
        SIDE: [dict(chest=(-1, 0), head=(-1, 0), hand=(-.2, .1), turn=8),
               dict(hip=(-2, 2), chest=(-2, 0), head=(-1, 1), feet=((-3, 0), (3, -2)), hand=(-.75, .05), turn=6, face='roar'),
               dict(hip=(2, 1), chest=(3, 0), head=(3, 0), feet=((-4, 0), (4, 0)), hand=(.8, .2), turn=0, dash=1, face='roar'),
               dict(hip=(3, 2), chest=(3, 0), head=(3, 1), feet=((-5, 0), (5, 0)), hand=(1.1, .2), turn=-2, dash=1, hit=1, face='roar'),
               dict(hip=(1, 1), chest=(2, 0), head=(2, 0), feet=((-3, 0), (3, 0)), hand=(.5, .3), turn=0)],
        FRONT: [dict(hand=(-.7, -.2), turn=-80, off=(-.4, .2)),
                dict(hip=(0, 1), chest=(0, -1), head=(1, 1), hand=(-.8, -.9), turn=-78, level=2, face='roar'),
                dict(hip=(0, 1), chest=(0, 1), head=(0, 1), hand=(-.45, 0), turn=-88, short=.85, dash=1, face='roar'),
                dict(hip=(0, 2), chest=(0, 1), head=(0, 2), hand=(-.35, .3), turn=-88, short=.85, dash=1, hit=1, face='roar'),
                dict(hip=(0, 1), chest=(0, 0), head=(0, 1), hand=(-.5, 0), turn=-86, short=.85)],
        BACK: [dict(hand=(.7, .3), turn=82),
               dict(hip=(0, 2), chest=(0, 0), head=(-1, 1), hand=(.75, .8), turn=84, level=2),
               dict(hip=(0, 0), chest=(0, -1), head=(0, 0), hand=(.5, -.5), turn=90, level=0, offlevel=0, dash=1),
               dict(hip=(0, -1), chest=(0, -1), head=(0, 0), hand=(.45, -1.), turn=90, level=0, offlevel=0, dash=1, hit=1),
               dict(hip=(0, 0), chest=(0, 0), head=(0, 0), hand=(.55, -.3), turn=88, level=0, offlevel=0)]},
    'aim': {
        SIDE: [dict(chest=(-1, 0), head=(0, 0), hand=(.35, -.1), turn=-10),
               dict(hip=(-1, 0), chest=(-1, 0), head=(0, 1), feet=((-3, 0), (3, 0)), hand=(.4, -.25), turn=2, pull=1, face='aim'),
               dict(hip=(-2, 0), chest=(-2, 0), head=(-2, 0), feet=((-3, 0), (3, 0)), hand=(.2, -.45), turn=14, loose=1, face='roar'),
               dict(hip=(-2, 1), chest=(-3, 0), head=(-3, -1), feet=((-3, 0), (3, -1)), hand=(.1, -.6), turn=30, loose=2, face='roar'),
               dict(hip=(-1, 0), chest=(-1, 0), head=(-1, 0), feet=((-2, 0), (2, 0)), hand=(.35, -.1), turn=5, loose=3)],
        FRONT: [dict(hand=(-.35, .3), turn=-60, off=(.3, .3)),
                dict(hip=(0, 0), chest=(0, 0), head=(0, 1), hand=(-.1, .1), turn=-90, off=(.35, .2), pull=1, face='aim'),
                dict(hip=(0, -1), chest=(0, -1), head=(0, -1), hand=(-.1, -.1), turn=-90, off=(.35, .1), loose=1, face='roar'),
                dict(hip=(0, -1), chest=(0, 0), head=(0, -1), hand=(-.2, 0), turn=-70, off=(.35, .2), loose=2, face='roar'),
                dict(hip=(0, 0), hand=(-.3, .3), turn=-65, off=(.3, .4), loose=3)],
        BACK: [dict(hand=(.4, 0), turn=60, off=(-.2, 0), level=0, offlevel=0),
               dict(hip=(0, 0), chest=(0, 0), head=(0, 1), hand=(.45, -.45), turn=88, off=(.2, -.3), level=0, offlevel=0, pull=1),
               dict(hip=(0, 1), chest=(0, 1), head=(0, 1), hand=(.45, -.3), turn=86, off=(.2, -.2), level=0, offlevel=0, loose=1),
               dict(hip=(0, 1), chest=(0, 1), head=(0, 1), hand=(.5, -.2), turn=75, off=(.2, -.1), level=0, offlevel=0, loose=2),
               dict(hip=(0, 0), hand=(.45, 0), turn=70, off=(-.1, 0), level=0, offlevel=0, loose=3)]},
    'twin': {
        SIDE: [dict(hip=(-1, 1), chest=(0, 0), head=(0, 1), hand=(-.6, -.3), turn=70, off=(.3, -.6), offturn=80),
               dict(hip=(-2, 2), chest=(0, 0), head=(1, 1), feet=((-3, 0), (3, 0)), hand=(-.75, -.75), turn=125, off=(.55, -.95), offturn=100, face='roar'),
               dict(hip=(2, 1), chest=(3, 0), head=(3, 1), feet=((-5, 0), (4, 0)), hand=(1., .1), turn=-20, off=(.6, .5), offturn=-60, arc=(140, -20), face='roar'),
               dict(hip=(3, 1), chest=(3, 1), head=(3, 1), feet=((-5, 0), (5, 0)), hand=(.6, .7), turn=-70, off=(1.1, -.2), offturn=25, arc=(-80, 30), hit=1, face='roar'),
               dict(hip=(1, 1), chest=(2, 0), head=(2, 1), feet=((-3, 0), (3, 0)), hand=(.4, .5), turn=-20, off=(.8, .3), offturn=10)],
        FRONT: [dict(hip=(0, 1), hand=(-.95, -.3), turn=100, off=(.95, -.3), offturn=80),
                dict(hip=(0, 2), head=(0, 1), hand=(-1.1, -.85), turn=70, off=(1.1, -.85), offturn=110, feet=((-1, 0), (1, 0)), face='roar'),
                dict(hip=(0, 1), chest=(0, 1), head=(0, 1), hand=(.25, .4), turn=-45, off=(-.25, .55), offturn=225, arc=(160, 300), face='roar'),
                dict(hip=(0, 1), chest=(0, 1), head=(0, 2), hand=(.7, .5), turn=-30, off=(-.7, .5), offturn=210, arc=(380, 240), hit=1, face='roar'),
                dict(hip=(0, 1), head=(0, 1), hand=(-.2, .6), turn=-60, off=(.2, .6), offturn=240)],
        BACK: [dict(hip=(0, 1), hand=(.95, -.3), turn=80, off=(-.95, -.3), offturn=100),
               dict(hip=(0, 2), head=(0, 1), hand=(1.1, -.8), turn=110, off=(-1.1, -.8), offturn=70, feet=((1, 0), (-1, 0))),
               dict(hip=(0, 0), chest=(0, -1), head=(0, 0), hand=(.1, -1.), turn=120, off=(-.1, -.9), offturn=60, level=0, offlevel=0, arc=(10, 150)),
               dict(hip=(0, -1), chest=(0, -1), head=(0, 0), hand=(-.5, -.9), turn=150, off=(.5, -.9), offturn=30, level=0, offlevel=0, arc=(170, 30), hit=1),
               dict(hip=(0, 0), hand=(.5, -.5), turn=90, off=(-.5, -.5), offturn=90, level=0, offlevel=0)]},
}


class Foe:
    """What a body is unless its owner says otherwise. Measures are in pixels, the outline not counted."""
    cell, ground = 48, 40
    skin = 'leaf'
    leg, chest, neck = 6, 7, 1            # foot to hip, hip to shoulder, how far the head sinks into the chest
    stance, wide = 2, 3.5                 # half the way between the feet, between the shoulders
    low = 1.5                             # how far below the top of the chest the shoulders are
    legw, armw, arm = 2, 2, 3.6           # how thick; half an arm's length
    trousers, sleeve, fore, fist = ('timber', 2), ('timber', 3), ('skin', 2), ('skin', 2)  # matter and tone
    drop = 1                              # rows of the coat that hang below the hip
    reach = 12                            # hand to the end of what it holds
    blow = 'slash'
    both = 0                              # the other hand holds the shaft too, that far along it
    gait = dict(stride=3, lift=2, bob=1, hop=0, stamp=0, sway=0, lean=1, swing=2.5)
    hover = 0                             # how high above its shadow it flies
    fps = {}
    key = {}
    carry = {FRONT: (-1., .75, -70), SIDE: (0, .85, -35), BACK: (1., .75, -70)}
    planted = None                        # its weapon once it has fallen: the hand's x, y, and where it points
    tweak = {}                            # (facing, 0..4): what this foe does its own way in a blow
    chin = False                          # seen from the front, it stands before the shoulders
    neckx = 1                             # the head leans out over the chest, seen from the side
    near = -.5                            # where the near shoulder is, seen from the side
    faces = {}
    ring = -2
    camps = ()                            # which of CAMP it does

    # ---- drawing
    def px(self, x, y):
        return self.cell / 2 - .5 + x, self.ground - 2 + y

    def lay(self, part, ring=None):
        """A part on the rest. What it covers darkens along its edge, so the part stands off it."""
        a = part.a
        edge = grow(a) & ~a & self.cel.a
        self.cel.c = np.where(edge, shift(self.cel.c, self.ring if ring is None else ring), self.cel.c)
        self.cel.put(part, 0, 0)

    def new(self):
        return Cel(self.cell, self.cell)

    def limb(self, pts, w, matter, ring=None):
        ramp, tone = matter
        part = self.new()
        m = stroke(self.cell, [self.px(*q) for q in pts], w)
        part.fill(m, ramp, lit(m, tone, 1 if w > 2 else 0, 1))
        self.lay(part, ring)

    def ball(self, x, y, rx, ry, ramp, tones, ring=None, into=None):
        """A round thing: light, middle and shade in flat tones."""
        cx, cy = self.px(x, y)
        n = self.cell
        part = self.new()
        m = ellipse(n, n, cx, cy, rx, ry)
        part.fill(m, ramp, tones[1])
        part.fill(m & ~ellipse(n, n, cx - rx * .35, cy - ry * .35, rx, ry), ramp, tones[2])
        part.fill(m & ellipse(n, n, cx - rx * .4, cy - ry * .45, rx * .55, ry * .5), ramp, tones[0])
        if into is not None:
            into.put(part, 0, 0)
        else:
            self.lay(part, ring)

    def keyed(self):
        return {**KEY, **{str(t): C(self.skin, t) for t in range(7)}, **self.key}

    def paste(self, art, x, y, flip=False, by=0, ring=None, lay=True):
        """A map with its middle at x and its last row at y."""
        art = rows(art) if isinstance(art, str) else art
        w = max(map(len, art))
        px, py = self.px(x, y)
        part = self.new()
        part.map(math.floor(px - (w - 1) / 2 + .5), math.floor(py + .5) - len(art) + 1, [r.ljust(w, '.') for r in art], self.keyed(), flip)
        if by:
            part.shade(part.a, by)
        if lay:
            self.lay(part, ring)
        return part

    def tool(self, x, y, turn, shapes, ring=None):
        """A thing held at x, y and pointing to `turn`. Its shapes are told along it (u) and across (v, to the side the light likes):
        ('line', u0, u1, v, w, ramp, tone), ('poly', [(u, v), ...], ramp, tone), ('ball', u, v, r, ramp, tones)."""
        a = math.radians(turn)
        s, c = math.sin(a), math.cos(a)
        k = self.p.short  # seen end on, it is shorter
        to = lambda u, v: (x + u * k * c - v * s, y - u * k * s - v * c)
        part = self.new()
        for shape in shapes:
            if shape[0] == 'line':
                _, u0, u1, v, w, ramp, tone = shape
                m = stroke(self.cell, [self.px(*to(u0, v)), self.px(*to(u1, v))], w)
                part.fill(m, ramp, lit(m, tone, 1 if w > 2 else 0, 1))
            elif shape[0] == 'poly':
                _, pts, ramp, tone = shape
                m = poly(self.cell, self.cell, [self.px(*to(*q)) for q in pts])
                part.fill(m, ramp, lit(m, tone))
            else:
                _, u, v, r, ramp, tones = shape
                self.ball(*to(u, v), r, r, ramp, tones, into=part)
        self.lay(part, ring)
        return part

    # ---- the parts a foe may change
    def held(self, x, y, turn, p):
        """What the hand holds."""

    def second(self, x, y, turn, p):
        """What the other hand holds."""

    def under(self, f, p):
        """What hangs behind them all (a tail, a cloak seen from the front)."""

    def mid(self, f, p):
        """Over the coat, under the head."""

    def over(self, f, p):
        """Before everything."""

    def foot(self, f, x, y, near):
        """A boot: brown, its toe ahead."""
        if f == SIDE:
            self.paste('ddd.\ncccd' if near else 'ccc.\nbbbc', x + .5, y)
        else:
            self.paste('dd\ncb', x, y)

    def head(self, f, p, x, y):
        art = self.heads[f]
        cel = self.paste(art, x, y, lay=False)
        w = max(map(len, art))
        left, top = math.floor(self.px(x, 0)[0] - (w - 1) / 2 + .5), math.floor(self.px(0, y)[1] + .5) - len(art) + 1
        for dx, dy, patch in self.faces.get(f, {}).get(p.face, []):
            cel.map(left + dx, top + dy, patch.split('/'), self.keyed())
        self.lay(cel)

    # ---- one frame
    def figure(self, f, p):
        self.cel = self.new()
        self.f, self.p = f, p
        leg, hx, hy = self.leg, p.hip[0], p.hip[1]
        hip = (hx, hy - leg)
        top = self.top = (hx + p.chest[0], hip[1] - self.chest + p.chest[1])
        A = 2 * self.arm
        out = {FRONT: -1, BACK: 1, SIDE: 0}[f]
        R = (top[0] + out * self.wide, top[1] + self.low) if out else (top[0] + self.near, top[1] + self.low)
        L = (top[0] - out * self.wide, top[1] + self.low) if out else (top[0] + self.near + 2, top[1] + self.low)
        hand = self.hand = (top[0] + p.hand[0] * A, top[1] + p.hand[1] * A)
        off = (top[0] + p.off[0] * A, top[1] + p.off[1] * A)
        if self.both and not p.free:
            a = math.radians(p.turn)
            off = (hand[0] + self.both * math.cos(a), hand[1] - self.both * math.sin(a))
            offlevel = p.level if p.offlevel is None else p.offlevel
        else:
            offlevel = (0 if f == SIDE else 2) if p.offlevel is None else p.offlevel
        self.off = off

        def right():
            j = elbow(R, hand, self.arm, {FRONT: 1, SIDE: -1, BACK: -1}[f] * (1 if hand[1] > R[1] - 2 else -1))
            self.arms(R, j, hand, True)
            if not p.down:
                self.held(*hand, p.turn, p)
            self.fistat(*hand, True)

        def left():
            j = elbow(L, off, self.arm, {FRONT: -1, SIDE: -1, BACK: 1}[f] * (1 if off[1] > L[1] - 2 else -1))
            self.arms(L, j, off, False)
            if not p.put:
                self.second(*off, p.offturn, p)
            self.fistat(*off, False)

        self.under(f, p)
        if p.down:
            self.held(*p.down, p)
        if p.put:
            self.second(*p.put, p)
        if offlevel == 0:
            left()
        if p.level == 0:
            right()
        ahead = p.knees and f != BACK         # seated, its knees stand before its coat
        if not ahead:
            self.legs(f, p, hip)
        self.trunk(f, p, hip)
        self.mid(f, p)
        if ahead:
            self.legs(f, p, hip)
        if offlevel == 1:
            left()
        if p.level == 1:
            right()
        self.head(f, p, top[0] + p.head[0] + (self.neckx if f == SIDE else 0), top[1] + self.neck + p.head[1])
        if offlevel == 2:
            left()
        if p.level == 2:
            right()
        self.over(f, p)
        self.cel.outline()
        self.flourish(f, p)
        return self.cel

    def arms(self, a, j, b, right):
        dark = self.f == SIDE and not right
        sh = lambda m: (m[0], m[1] - 1) if dark else m
        self.limb([a, j], self.armw, sh(self.sleeve))
        self.limb([j, b], self.armw, sh(self.fore), 0)

    def fistat(self, x, y, right):
        if self.fist:
            self.limb([(x, y), (x, y)], max(2, self.armw), (self.fist[0], self.fist[1] - (self.f == SIDE and not right)), -1)

    def legs(self, f, p, hip):
        """The far leg first. A knee folds ahead."""
        order = [1, 0] if f == SIDE else ([0, 1] if p.feet[0][1] < p.feet[1][1] else [1, 0])
        for k in order:
            side = (1 if k else -1) * (1 if f != BACK else -1)
            if f == SIDE:
                a = (hip[0] + side * .5, hip[1])
                b = (side * 1 + p.feet[k][0], p.feet[k][1] - k)
            else:
                a = (hip[0] + side * self.stance * .9, hip[1])
                b = (side * self.stance + p.feet[k][0], p.feet[k][1])
            j = p.knees[k] if p.knees else elbow(a, (b[0], b[1] - 1), self.leg * .5, -1 if f == SIDE else side * .4)
            self.limb([a, j, (b[0], b[1] - 1)], self.legw, (self.trousers[0], self.trousers[1] - (f == SIDE and k)))
            self.foot(f, b[0], b[1], k == 0)

    def trunk(self, f, p, hip):
        """The coat, leaning row by row with the chest."""
        art = rows(self.torso[f])
        h, w = len(art), max(map(len, art))
        part = self.new()
        up = h - self.drop
        for j in range(h - 1, -1, -1):
            share = min(1, max(0, (up - 1 - j) / max(1, up - 1)))
            x, y = self.px(hip[0] + p.chest[0] * share, hip[1] + self.drop - (h - 1 - j) + (p.chest[1] if j < up / 2 else 0))
            row = art[j].ljust(w, '.')
            for extra in range(1 + max(0, -p.chest[1]) * (j == int((up - 1) / 2))):
                part.map(math.floor(x - (w - 1) / 2 + .5), math.floor(y + .5) + extra, [row], self.keyed())
        self.lay(part)

    def flourish(self, f, p):
        """What a blow leaves in the air."""
        n = self.cell
        cx, cy = self.px(self.top[0], self.top[1] + 1)
        a = math.radians(p.turn)
        reach = self.reach * p.short
        tip = self.px(self.hand[0] + reach * math.cos(a), self.hand[1] - reach * math.sin(a))
        light, pale = self.trail
        if p.arc:
            r = math.hypot(tip[0] - cx, tip[1] - cy) + 1
            way = [math.radians(p.arc[0] + (p.arc[1] - p.arc[0]) * t / 8) for t in range(9)]
            while any(not 1 < cx + r * math.cos(w) < n - 2 or not 1 < cy - r * math.sin(w) < n - 2 for w in way):
                r -= 1
            m, t = crescent(n, cx, cy, r, p.arc[0], p.arc[1], self.sweep)
            free = m & ~self.cel.a
            self.cel.c = np.where(free, np.where(t > .55, light, pale), self.cel.c)
            if self.burns:
                self.cel.glow = np.where(free, self.cel.c, self.cel.glow)
        if p.dash:
            for s in (-5, 5):
                a0 = [self.px(self.hand[0] + u * math.cos(a) + s * math.sin(a), self.hand[1] - u * math.sin(a) + s * math.cos(a)) for u in (self.reach * .3, self.reach * .8)]
                m = stroke(n, a0, 1)
                self.cel.c = np.where(m & ~self.cel.a, light, self.cel.c)

    trail = (C('plaster', 5), C('plaster', 3))  # what a blow leaves in the air: now, and a moment ago
    sweep = 4                             # how thick
    burns = False

    # ---- the poses
    def ease(self, f, anim, i):
        x, y, turn = self.carry[f][:3]
        level = self.carry[f][3] if len(self.carry[f]) > 3 else 2
        off = self.rest_off[f]
        offlevel = None
        if self.chin and f == FRONT:
            level = offlevel = 1
        return SimpleNamespace(hip=(0, 0), chest=(0, 0), head=(0, 0), feet=((0, 0), (0, 0)), hand=(x, y), off=off, turn=turn, offturn=-60,
                               level=level, offlevel=offlevel, face='', arc=None, dash=0, hit=0, pull=0, loose=0, free=0, short=1, knees=None, down=None, put=None, anim=anim, i=i)

    rest_off = {FRONT: (1., .75), SIDE: (.35, .8), BACK: (-1., .75)}

    def pose(self, f, anim, i):
        p = self.ease(f, anim, i)
        getattr(self, anim)(f, p, i)
        return p

    def idle(self, f, p, i):
        """A breath, and a blink."""
        p.chest = (0, [0, 1, 1, 0][i])
        p.face = 'shut' if i == 3 else ''
        p.hand = (p.hand[0], p.hand[1] + [0, 0, .08, .08][i])

    def walk(self, f, p, i):
        g = dict(Foe.gait, **self.gait)
        near, far = STEP[i], STEP[(i + 3) % 6]
        A = 2 * self.arm
        down = (0, g['bob'], -g['hop'])[i % 3]
        squash = g['stamp'] * (i % 3 == 1)
        rock = [0, 1, 1, 0, -1, -1][i] * g['sway']
        p.hip = (0, down)
        p.head = (0, [0, 0, -1][i % 3] * (g['bob'] > 0))
        if f == SIDE:
            p.feet = ((near[0] * g['stride'], -near[1] * g['lift']), (far[0] * g['stride'], -far[1] * g['lift']))
            p.chest = (g['lean'] + rock * .5, squash)
            p.hand = (p.hand[0] - near[0] * g['swing'] / A, p.hand[1] - abs(near[0]) * .06)
            p.off = (p.off[0] + near[0] * g['swing'] / A, p.off[1] - abs(near[0]) * .06)
        else:
            z = 1 if f == FRONT else -1
            y = lambda s: round((s[0] * z - 1) * .8 - s[1] * g['lift'])
            p.feet = ((0, y(near)), (0, y(far)))
            tilt = rock * (-1 if f == FRONT else 1)
            p.hip = (tilt, down)
            p.chest = (0, squash)
            p.head = (tilt * .5, p.head[1])
            p.hand = (p.hand[0], p.hand[1] - (near[0] * z) * g['swing'] * .3 / A)
            p.off = (p.off[0], p.off[1] + (near[0] * z) * g['swing'] * .3 / A)

    def strike(self, f, p, k):
        """One of a blow's five poses, then what this foe does its own way."""
        for key, v in dict(BLOWS[self.blow][f][k], **self.tweak.get((f, k), {})).items():
            setattr(p, key, v)

    def windup(self, f, p, i):
        self.strike(f, p, i)

    def attack(self, f, p, i):
        self.strike(f, p, 2 + i)

    def hurt(self, f, p, i):
        """Thrown back, eyes shut, arms flung."""
        p.free = 1
        p.face = 'ouch'
        if f == SIDE:
            p.hip, p.chest, p.head = (-2, 0), (-2, 0), (-2, -1)
            p.feet = ((-2, 0), (2, -2))
            p.hand, p.off, p.turn = (.55, -.6), (.95, -.3), 66
            p.level = p.offlevel = 1
        else:
            s = -1 if f == FRONT else 1
            p.hip, p.head = (0, -1), (-s, -1)
            p.feet = ((s, 0), (-s, -2))
            p.hand, p.off, p.turn = (s * 1.1, -.4), (-s * 1.1, -.5), 90 - s * 45

    def death(self, f, p, i):
        self.hurt(f, p, 0)
        if i == 0:  # off its feet
            p.hip = (p.hip[0], p.hip[1] - 3)
            p.feet = [(x, y - 3) for x, y in p.feet]
        else:  # the knees go
            p.hip = (p.hip[0] - (f == SIDE), 3)
            p.chest = (p.chest[0] - (f == SIDE), 1)
            p.head = (p.head[0] - (f == SIDE), 1)

    def sit(self, f, p, i):
        """On the ground, its back a little round, a slow breath: knees up from the side, legs crossed from before and behind.
        What each does there is its own (`rests`)."""
        b = [0, 0, 1, 1][i]
        p.hip = (-3 * (f == SIDE), self.leg - 3)
        p.chest, p.head = (f == SIDE, b), (f == SIDE, 1)
        if f == SIDE:
            p.feet, p.knees = ((4, 0), (7.5, 0)), ((1.8, -6.6), (4.2, -7))
            p.hand, p.off, p.level, p.offlevel = (.62, .6), (.9, .55), 2, 0
        else:
            k = 1 if f == FRONT else -1
            p.feet, p.knees = (((self.stance + 1.6) * k, 0), (-(self.stance + 2) * k, 1)), ((-7 * k, -2.6), (7 * k, -2.6))
            p.hand, p.off = (-.8 * k, 1), (.8 * k, 1)
            p.level = p.offlevel = 2 if f == FRONT else 0
        self.rests(f, p, i)

    def rests(self, f, p, i):
        """Its own small thing to do by a fire."""

    def yields(self, f, p, i):
        """Beaten: what it held is at its feet, its hands are as high as they go, and they shake."""
        k = 1 if f != BACK else -1
        p.free, p.head = bool(self.both), (i, 1)
        p.chest = (-(f == SIDE), i)
        p.down, p.put = self.dropped[f]
        if f == SIDE:
            p.hand, p.off, p.level, p.offlevel = (-.6 + .1 * i, -.95), (.95 + .1 * i, -.8), 1, 0
        else:
            p.hand, p.off, p.level, p.offlevel = ((-1.02 + .1 * i) * k, -.8), ((1.02 + .1 * i) * k, -.8), 2 - 2 * (f == BACK), 2 - 2 * (f == BACK)

    dropped = {FRONT: ((8, 2, -6), None), SIDE: ((9, 1, 4), None), BACK: ((-8, 0, 186), None)}  # where what it held lies once it yields, either hand

    def frame(self, f, anim, i):
        if anim == 'death' and i > 1:
            return self.fallen(i)
        if anim == 'lie':
            return self.asleep(f, i)
        return self.figure(f, self.pose(f, anim, i))

    def fallen(self, i):
        """On the ground: first the bounce, what it held still turning in the air; then rest, and that stuck in the ground beside it."""
        self.f, self.p, self.cel = SIDE, self.pose(SIDE, 'death', 1), self.new()
        if self.planted:
            x, y, turn = self.planted
            self.held(*((x - 4, y - 9, turn - 130) if i == 2 else (x, y, turn)), self.p)
            self.cel.c[self.ground - 1:] = -1
        self.paste(self.lies, 0, -3 * (i == 2))
        self.cel.outline()
        return self.cel

    def columns(self):
        return dict(COLUMNS, **{anim: CAMP[anim] for anim in self.camps})

    # ---- asleep
    cloth = ('timber', 2)                 # what it has over it: matter and tone
    girth = 1, 1                          # how long and how high it is under that, a grown man's 1
    pillow = 0                            # how much higher its head lies than on its arm alone
    laid = {FRONT: 60, SIDE: -30, BACK: 60}  # how far its head is laid over

    def asleep(self, f, i):
        """On one side by the fire, knees drawn up, its head on an arm: to the left if it faces us or turns its back, else to the right."""
        self.f, self.p, self.cel = f, self.ease(f, 'lie', i), self.new()
        self.p.face, s = 'sleep', 1 if f == SIDE else -1
        self.beside(f, s)
        self.soles(f, s)
        self.limb([(5 * s, -3), (8 * s, -1), (12.5 * s, -1)], self.armw + 1, self.sleeve)
        self.fistat(12.5 * s, -1, True)
        if f != BACK:
            self.laidhead(f, s, i)
        back = [(-11, -1), (-12, -4), (-9, -8), (-5, -9.8 - i), (2, -9.8 - i), (6, -8 - i), (7.5, -4), (6, 0), (2, .8), (-6, .8)]
        knees = [(-12, -1), (-12.4, -4), (-9, -7.6), (-6.4, -9.4 - i), (-2.6, -9.4 - i), (4, -8 - i), (6.4, -5.6), (6, -2), (3, -1), (0, 1), (-4, 1), (-7, 0)]
        self.cover(s, back if f == BACK else knees, [[(4, -8 - i), (2, -3)]] if f == BACK else [[(-4, -8 - i), (-1, -4), (-1, 0)], [(3, -7 - i), (4, -3)]])
        if f == BACK:
            self.laidhead(f, s, i)
        self.atop(f, s, i)
        xs = np.nonzero(self.cel.a.any(0))[0]  # the whole of it lies over its foot
        self.cel.c = np.roll(self.cel.c, self.cell // 2 - (xs[0] + xs[-1] + 1) // 2, 1)
        self.cel.outline()
        return self.cel

    def cover(self, s, pts, folds):
        """Cloth over a body: light where it turns up to the left, its folds, its hem in the dark. Told from its neck, where the head begins."""
        ramp, tone = self.cloth
        to = lambda way: [self.px(6.5 * s + (x - 6.5) * s * self.girth[0], y * self.girth[1]) for x, y in way]
        m = poly(self.cell, self.cell, to(pts))
        part = self.new()
        part.fill(m, ramp, tone)
        part.fill(m & ~move(m, 1, 3), ramp, tone + 1)
        part.fill(m & ~move(m, -1, -2), ramp, tone - 1)
        for way in folds:
            part.fill(m & stroke(self.cell, to(way), 1), ramp, tone - 1)
        self.sewn(part, m, s)
        self.lay(part)

    def sewn(self, part, m, s):
        """What is on that cloth."""

    def dozing(self, f):
        """Its head with its eyes shut, a map."""
        art = [list(r.ljust(max(map(len, self.heads[f])), '.')) for r in self.heads[f]]
        faces = self.faces.get(f, {})
        for dx, dy, patch in faces.get('sleep', faces.get('shut', [])):
            for y, r in enumerate(patch.split('/')):
                for x, c in enumerate(r):
                    if c != '.':
                        art[dy + y][dx + x] = c
        return [''.join(r) for r in art]

    def laidhead(self, f, s, i):
        art, _ = tilted(self.dozing(f), self.laid[f])
        self.paste(art, 9.6 * s, -6 - self.pillow + len(art) // 2)

    def beside(self, f, s):
        """What lies by it, within reach."""

    def soles(self, f, s):
        for x, y in ((-12, -3), (-13, -1)):
            self.paste('dd\ncd\ncc', self.toe(x, s), y)

    def toe(self, x, s):
        """Where on the ground that place of a grown man's body is on this one."""
        return (6.5 + (x - 6.5) * self.girth[0]) * s

    def atop(self, f, s, i):
        """Over the cloth."""

    def sheet(self):
        out = [[self.frame(f, anim, i) for anim, n in self.columns().items() for i in range(n)] for f in (FRONT, SIDE, BACK)]
        edge = np.ones((self.cell, self.cell), bool)
        edge[1:-1, 1:-1] = False
        cut = [(f, k) for f, row in enumerate(out) for k, cel in enumerate(row) if (cel.a & edge).any()]
        assert not cut, '%s leaves its cell (facing, column): %s' % (type(self).__name__, cut)
        return out

    def facts(self, sheet):
        """What the game asks: the cell, the foot, the columns, how high it hovers, whether it has a _lit picture, and what a sword hits
        (the standing figure from its hat to its feet, its arms left out)."""
        half = max(5, round(self.wide + self.armw))
        mid = self.cell // 2
        top = int(np.nonzero(sheet[0][0].a[:, mid - 3:mid + 3].any(1))[0][0])
        at, cols = 0, {}
        for anim, n in self.columns().items():
            cols[anim] = {'at': at, 'frames': n, 'fps': self.fps.get(anim, FPS[anim]), 'loop': anim in ('idle', 'walk', *CAMP)}
            at += n
        return {'cell': self.cell, 'foot': [mid, self.ground], 'columns': cols, 'rows': ['front', 'side', 'back'],
                'stride': round(self.cell / (8 if self.hover else 12), 1),  # about what the foot that stands goes back in a frame
                'body': [mid - half, top, 2 * half, self.ground - self.hover - top], 'lift': self.hover,
                'lit': any((cel.glow >= 0).any() for row in sheet for cel in row)}


if __name__ == '__main__':
    from foes_who import WHO
    foes = {name: who() for name, who in WHO.items()}
    sheets = {name: foe.sheet() for name, foe in foes.items()}
    for name in [n for n in sys.argv[1:] if n in WHO] or foes:
        grid(os.path.join(HERE, name), sheets[name], worn())
    with open(os.path.join(HERE, 'foes.json'), 'w', encoding='utf-8') as out:
        out.write('{\n' + ',\n'.join('  %s: %s' % (json.dumps(n), json.dumps(foe.facts(sheets[n]))) for n, foe in foes.items()) + '\n}\n')
