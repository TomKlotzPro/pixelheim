"""The way down the glass mountain: `python sledge.py` draws Aske's old sledge at every turn, Rimefang coming down behind it, and what
stands along the slope: assets/world/sledge.png, its _lit.png and sledge.json (SledgeSlope draws them)."""
from multiprocessing import Pool

import numpy as np

from bosses import rimefang
from clay import Clay
from kit import C, Cel, ellipse, move, noise, pack, poly

# ---- Rimefang, seen from below as it comes -------------------------------------------------------------------------------------------------
CELL, STANDS, FACES = (168, 150), (84, 116), 1.3
RUNS = ((9, 5, 0), (20, 11, 0), (31, 12, 0))
STREAM = ((-14, 2, 0), (-30, 0, 3), (-45, 4, -2), (-56, 9, 3))
BEAST = {
    'run': [dict(hip=(-17, 27, 0), pitch=.1, paws=((44, 10, 12), (40, 14, -13)), hind=((-38, 0, 10), (-34, 0, -12)), swing=1),
            dict(hip=(-14, 33, 0), pitch=.0, paws=((42, 6, 12), (46, 9, -13)), hind=((-42, 10, 10), (-40, 13, -12)), swing=2, jaw=.2),
            dict(hip=(-15, 30, 0), pitch=-.12, paws=((30, 0, 12), (38, 0, -13)), hind=((-30, 14, 10), (-27, 12, -12)), swing=0, jaw=.3),
            dict(hip=(-17, 27, 0), pitch=-.16, paws=((12, 0, 12), (20, 0, -13)), hind=((-10, 9, 11), (-6, 12, -11)), swing=-2, jaw=.2),
            dict(hip=(-17, 28, 0), pitch=-.05, paws=((2, 6, 12), (8, 2, -13)), hind=((6, 3, 14), (10, 6, -14)), swing=-1),
            dict(hip=(-18, 26, 0), pitch=.08, paws=((16, 12, 12), (20, 15, -13)), hind=((0, 0, 14), (6, 0, -14)), swing=0)],
    'leap': [dict(hip=(-20, 19, 0), pitch=-.05, paws=((17, 0, 15), (20, 0, -15)), hind=((-12, 0, 13), (-10, 0, -13)), eye='wide', swing=-1),
             dict(hip=(-16, 34, 0), pitch=.36, paws=((42, 36, 21), (42, 40, -21)), hind=((-36, 6, 11), (-32, 2, -12)), jaw=.6, eye='wide', swing=3),
             dict(hip=(-16, 31, 0), pitch=-.2, paws=((42, 12, 22), (44, 14, -22)), hind=((-38, 24, 11), (-36, 21, -12)), jaw=.7, eye='wide', swing=-2),
             dict(hip=(-20, 22, 0), pitch=-.1, paws=((33, 0, 18), (36, 0, -18)), hind=((-20, 0, 12), (-16, 0, -12)), jaw=.4, eye='wide', swing=2)],
    'breath': [dict(hip=(-18, 26, 0), pitch=.1, neck=((7, 9, 0), (15, 18, 0), (25, 20, 0)), nod=.1, jaw=.7, eye='wide', breath=16, puff=1.4, swing=-1),
               dict(hip=(-18, 26, 0), pitch=.1, neck=((7, 9, 0), (15, 18, 0), (26, 19, 0)), nod=.14, jaw=.85, eye='wide', breath=26, puff=1.8, swing=1)],
    'pant': [dict(hip=(-17, 26, 0), pitch=.06, neck=((8, 8, 0), (18, 16, 0), (28, 18, 0)), nod=.3, jaw=(.35, .5, .35, .2)[i], eye=('half', 'half', 'open', 'half')[i],
                  puff=(0, 1.2, 2, 1)[i], swing=(0, .6, 0, -.6)[i], tail=((-14, -4, 0), (-31, -15, 0), (-46, -17, 3), (-57, -7, 6))) for i in range(4)],
    'look': [dict(hip=(-17, 26, 0), pitch=.04, neck=((9, 5, 0), (19, 10, 0), (30, 9, 0)), nod=.34 + .05 * i, jaw=0, eye=('open', 'half')[i], puff=i,
                  tail=((-14, -4, 0), (-31, -15, 0), (-46, -17, 3), (-57, -7, 6))) for i in range(2)]}
# Lying round its light: two breaths of its sleep, its ears up, an eye, both. With Liane's lantern, then (`rests`) round whatever is there.
LIES = [dict(curl=0, eye='shut'), dict(curl=1, eye='shut'), dict(curl=.6, eye='shut', ears=1), dict(curl=.8, eye='half', ears=1), dict(curl=1, eye='open', ears=1)]


def lies(job):
    name, i = job
    clay = Clay(*CELL, (STANDS[0] - 1, STANDS[1] - 2), -.6)
    rimefang(clay, False, free=name == 'rests', **LIES[i])
    return clay.paint()


def snowed(cel):
    """What has settled on its back by the lake, between the spines."""
    out = Cel(cel.h, cel.w)
    solid = cel.c >= 0
    first = np.where(solid.any(0), solid.argmax(0), cel.h)
    for x in range(cel.w):
        near = first[max(0, x - 8):x + 9]
        if first[x] == cel.h or (near == cel.h).any():
            continue
        top = int(np.sort(near)[len(near) * 3 // 4]) + 1
        deep = 4 + round(1.6 * np.sin(x * .5) + 1.1 * np.sin(x * .23 + 2))
        for y in range(top, top + max(2, deep)):
            if y < cel.h and solid[y, x]:
                out.dot(x, y, C('snow', 5 if y < top + deep - 2 else 3))
    return out


def beast(job):
    """The lantern has gone: it hangs far under the picture, and warms nothing of it."""
    name, i = job
    if name in ('sleeps', 'rests'):
        return lies(job)
    clay = Clay(*CELL, (STANDS[0] - 1, STANDS[1] - 2), FACES)
    rimefang(clay, False, lamp=(0, -999, 0), **dict({'neck': RUNS, 'nod': .24, 'eye': 'open', 'tail': STREAM}, **BEAST[name][i]))
    cel = clay.paint()
    # what leaves the picture (its breath, a claw) is let go at the edge, not cut by the sheet
    for edge in (np.s_[0], np.s_[-1], np.s_[:, 0], np.s_[:, -1]):
        cel.c[edge] = cel.glow[edge] = -1
    return cel


# ---- the sledge, coming at us --------------------------------------------------------------------------------------------------------------
LONG, SEAT = 18, 7
SLEDGE, SITS = (62, 54), (31, 36)


class Tilt:
    """The sledge's own axes (right, up, forward) as they stand on the sheet, turned by `k` steps and leaning into it."""

    def __init__(self, k):
        self.yaw, self.roll = k * .2, k * .085

    def __call__(self, x, u, f):
        x, u = x * np.cos(self.roll) + u * np.sin(self.roll), u * np.cos(self.roll) - x * np.sin(self.roll) + abs(np.sin(self.roll)) * 11
        x, f = x * np.cos(self.yaw) + f * np.sin(self.yaw), f * np.cos(self.yaw) - x * np.sin(self.yaw)
        return SITS[0] + x, SITS[1] - .92 * u + .56 * f


def rod(cel, at, pts, wide, tones, ramp='timber'):
    """A bar of wood through the points: its light side up."""
    pts = [at(*p) for p in pts]
    for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
        n = int(max(abs(x1 - x0), abs(y1 - y0)) * 2) + 1
        for t in np.linspace(0, 1, n):
            x, y = x0 + (x1 - x0) * t, y0 + (y1 - y0) * t
            for w in range(wide):
                cel.dot(int(round(x)) + (w if abs(y1 - y0) > abs(x1 - x0) else 0), int(round(y)) + (0 if abs(y1 - y0) > abs(x1 - x0) else w), C(ramp, tones[min(w, len(tones) - 1)]))


def curl(side):
    return [(side, 3 + 7 * (1 - np.cos(a)), LONG - 2 + 6 * np.sin(a)) for a in np.linspace(0, 2.6, 9)]


def sledge_back(k):
    cel, at = Cel(*SLEDGE), Tilt(k)
    far = 1 if k > 0 else -1
    for side in (11 * far, -11 * far):
        rod(cel, at, [(side, 0, -LONG), (side, 0, LONG - 2)], 2, (2, 1), 'iron')
        rod(cel, at, [(side, 2, -LONG), (side, 2, LONG - 2)], 2, (4, 2))
        for f in (-13, 0, 12):
            rod(cel, at, [(side, 2, f), (side * .9, SEAT, f)], 2, (3, 1))
    for f in (-15, 11):
        rod(cel, at, [(-11, SEAT - 1, f), (11, SEAT - 1, f)], 2, (3, 1))
    for n, x in enumerate((-9, -4.5, 0, 4.5, 9)):                        # five slats, the light on each one's near edge
        a, b = at(x - 1.8, SEAT, -LONG + 1), at(x + 1.8, SEAT, -LONG + 1)
        c, d = at(x + 1.8, SEAT, LONG - 5), at(x - 1.8, SEAT, LONG - 5)
        m = poly(cel.h, cel.w, [a, b, c, d])
        cel.fill(m, 'timber', np.where(move(m, 1, 0) & m, 3, 4) + (n == 1))
        cel.fill(m & ~move(m, 0, -1), 'timber', 2)
    for side in (-9, 9):                                                 # where the brakes were
        x, y = at(side, SEAT, -LONG + 3)
        cel.dot(int(round(x)), int(round(y)), C('iron', 0))
    cel.outline()
    return cel


def sledge_front(k):
    cel, at = Cel(*SLEDGE), Tilt(k)
    far = 1 if k > 0 else -1
    for side in (11 * far, -11 * far):
        rod(cel, at, curl(side), 2, (5, 3))
        x, y = at(*curl(side)[-1])
        cel.dot(int(round(x)), int(round(y)), C('amber', 4))
    rod(cel, at, [(-11, 13, LONG + 2), (11, 13, LONG + 2)], 2, (4, 2))
    cel.outline()
    for side in (-1, 1):                                                 # the rope, to the hands
        rod(cel, at, [(8 * side, 13, LONG + 2), (7 * side, 13, LONG - 8), (5 * side, 17, 2)], 1, (4,), 'pale')
    return cel


# ---- what stands along the slope -----------------------------------------------------------------------------------------------------------
def pole(i):
    """One of a gate's two: a red pennant that has seen fifty winters, and a lamp for who comes down with a light."""
    cel = Cel(30, 58)
    x, g = 9, 51
    cel.rect(x, 9, x + 1, g, C('timber', 4)); cel.rect(x + 1, 9, x + 1, g, C('timber', 2))
    for y in (16, 30, 44):
        cel.rect(x, y, x + 1, y + 2, C('red', 2)); cel.dot(x + 1, y + 2, C('red', 1))
    for n in range(15):
        top = 10 + round((1.6 if i else 1.1) * np.sin(n * .55 + i * 2.1)) + n // 5
        low = top + 8 - round(n * .5)
        for y in range(top, low + 1):
            cel.dot(x + 2 + n, y, C('red', 3 if y == top or (n + i * 3) % 7 < 3 else 2) if y < low else C('red', 1))
    cel.outline()
    drift = ellipse(cel.h, cel.w, x + .5, g + 1, 6, 2.4)
    cel.fill(drift, 'snow', np.where(np.mgrid[0:cel.h, 0:cel.w][0] > g + 1, 3, 5))
    return cel


def ramp():
    """A lip of packed snow with a plank under it: whoever built it had gone down before."""
    cel = Cel(58, 30)
    yy, xx = np.mgrid[0:30, 0:58]
    top = 9 + np.round(1.5 * np.cos((xx - 29) / 9.))
    m = (xx > 2) & (xx < 55) & (yy >= top) & (yy < 22)
    cel.fill(m, 'snow', np.select([yy < top + 2, yy < 15, yy < 18], [5, 4, 4], 3))
    face = (xx > 3) & (xx < 54) & (yy >= 21) & (yy < 26)
    cel.fill(face, 'timber', np.select([yy == 21, yy < 24], [4, 3], 2))
    for x in range(8, 54, 9):
        cel.rect(x, 21, x, 25, C('timber', 1))
    for x in (12, 28, 44):                                               # which way: three strokes of red on the snow
        for n in range(4):
            cel.dot(x - 3 + n, 13 + n, C('red', 3)); cel.dot(x + 3 - n, 13 + n, C('red', 3))
            cel.dot(x - 3 + n, 14 + n, C('red', 2)); cel.dot(x + 3 - n, 14 + n, C('red', 2))
    cel.outline()
    return cel


def stub(seed):
    """What is left of a column of ice when a sledge has gone through it."""
    cel = Cel(30, 20)
    yy, xx = np.mgrid[0:20, 0:30]
    n = noise(20, 30, 3, seed)
    m = (np.abs(xx - 14.5) < 9 - np.abs(yy - 13) * .3) & (yy > 9 + 5 * n) & (yy < 17)
    cel.fill(m, 'ice', np.where(move(m, 0, 1) & m, np.where(xx < 14, 3, 2), 5))
    cel.outline()
    return cel


def drift():
    """The snow a sledge has pushed up before it, and stopped in."""
    cel = Cel(84, 30)
    yy, xx = np.mgrid[0:30, 0:84]
    top = 25 - 14 * np.exp(-((xx - 34) / 17.) ** 2) - 9 * np.exp(-((xx - 60) / 12.) ** 2) + 1.2 * np.sin(xx * .33)
    m = (yy >= top) & (yy < 27 - 3 * ((xx - 42) / 42.) ** 4)
    cel.fill(m, 'snow', np.select([yy < top + 2.4, yy < top + 7, yy < top + 12], [5, 4, 3], 2))
    return cel


def medal(i):
    """Gunnar's: a tin's lid, a spoon's bowl, a tooth, each on its bit of red ribbon."""
    cel = Cel(11, 16)
    ramp, tones = (('iron', (3, 2, 1)), ('iron', (5, 4, 3)), ('gilt', (5, 4, 2)))[i]
    cel.rect(3, 2, 7, 6, C('red', 2)); cel.rect(3, 2, 4, 6, C('red', 3))
    for y in range(16):
        for x in range(11):
            far = (x - 5) ** 2 + (y - 9) ** 2
            if far <= 13:
                cel.dot(x, y, C(ramp, tones[0] if x + y < 12 else tones[1] if x + y < 16 else tones[2]))
    cel.outline()
    return cel


if __name__ == '__main__':
    BEAST.update(sleeps=LIES, rests=LIES)
    jobs = [(name, i) for name, poses in BEAST.items() for i in range(len(poses))]
    with Pool(4) as pool:
        drawn = dict(zip(jobs, pool.map(beast, jobs)))
    pieces = {'rimefang_' + name: ([drawn[(name, i)] for i in range(len(poses))], {'foot': list(STANDS)}) for name, poses in BEAST.items()}
    pieces['rimefang_snow'] = snowed(drawn[('rests', 0)]), {'foot': list(STANDS)}
    pieces['medal'] = [medal(i) for i in range(3)], {'foot': [5, 1]}
    pieces['drift'] = drift(), {'foot': [42, 26]}
    pieces['sledge_back'] = [sledge_back(k) for k in range(-3, 4)], {'foot': list(SITS)}
    pieces['sledge_front'] = [sledge_front(k) for k in range(-3, 4)], {'foot': list(SITS)}
    pieces['pole'] = [pole(0), pole(1)], {'foot': [10, 52], 'lamp': [10, 7]}
    pieces['ramp'] = ramp(), {'foot': [29, 23]}
    pieces['stub'] = [stub(s) for s in (3, 8, 12)], {'foot': [15, 16]}
    pack('sledge', pieces, wide=1176)
