"""Fafnyr on the evening nobody strikes a blow (features/sit/sit_beast.gd): bosses.py's own dragon, but slow. He walks any way he likes (nine ways round, the other
seven are these turned over), and close to whoever sits still he has a pose between every two poses: he looks down, smells a lamp, a hat, eats a cheese, lies down.
`python3 godot/tools/hand/fafnyr_sit.py` draws assets/sit/fafnyr.png, its light at night fafnyr_lit.png and fafnyr.json (where each play begins, and where his collar is).
`fafnyr_sit.py look OUT.png [play...]` only lays the plays out to look at."""
import json
import os
import sys
from multiprocessing import Pool

import numpy as np
from PIL import Image

from bosses import FOLDED, HALF, TUCKED, Clay, between, dragon, fafnyr_pose
from kit import Cel

HERE = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'assets', 'sit')
W, H, FOOT = 224, 160, (100, 136)
WAYS = [12, 13, 14, 15, 0, 1, 2, 3, 4]  # of sixteen: away from us, by the right, towards us
NEAR = 1  # the way he stands before whoever sits there
STILL = ((0, 0),) * 4
TAIL = ((0, 0), (0, 2))

# what he holds still in: every play below goes from one of these to the next
STAND = dict(low=0, pitch=0., neck=((8, 6, 0), (20, 20, 0), (28, 35, 0), (36, 42, 0)), nod=.1, look=0., tail=TAIL, feet=STILL, wings=0., eye='open', jaw=0., puff=.5)
DOWN = dict(STAND, neck=((8, 6, 0), (21, 19, 0), (33, 28, 0), (43, 29, 0)), nod=.5, look=-.1)
LAMP = dict(STAND, low=-3, pitch=-.07, neck=((9, 3, 0), (25, 3, 0), (39, -8, 1), (49, -18, 2)), nod=.22, feet=((5, 0), (0, 0), (0, 0), (0, 0)))
HAT = dict(LAMP, neck=((9, 4, 0), (24, 8, 0), (38, 5, 0), (49, 0, 0)), nod=.36, eye='half')
GAZE = dict(STAND, low=-2, pitch=-.03, neck=((8, 4, 0), (21, 12, 0), (33, 11, -2), (43, 4, -4)), nod=.12, look=-.25, eye='wide', feet=((5, 0), (0, 0), (0, 0), (0, 0)))
BITE = dict(LAMP, low=-4, neck=((9, 2, 0), (26, 0, 0), (38, -10, 0), (46, -17, 0)), nod=.34, eye='half')
CHEW = dict(LAMP, neck=((9, 4, 0), (23, 9, 0), (35, 7, 0), (45, 1, 0)), nod=.1, eye='shut')
FOLD = dict(GAZE, low=-11, pitch=.05, flat=.45, curl=.3, neck=((9, 4, 0), (23, 11, 0), (35, 12, 0), (44, 8, 0)), nod=.2, look=-.1, eye='half', wings=-.5, feet=((6, 0), (4, 0), (2, 0), (2, 0)), side=-3)
LAIN = dict(FOLD, low=-18, pitch=-.02, flat=.7, curl=1., puff=1.6, neck=((9, 3, 0), (24, 4, 0), (37, -3, 1), (48, -9, 2)), nod=.02, look=-.08, eye='half', wings=-1., feet=((9, 0), (6, 0), (2, 0), (2, 0)), side=-6)
WAKES = dict(LAIN, neck=((9, 4, 0), (21, 15, 0), (30, 25, 0), (40, 28, 0)), nod=.22, look=-.15, eye='open')
STRETCH = dict(STAND, low=1, pitch=.1, neck=((8, 8, 0), (17, 27, 0), (21, 44, 0), (28, 54, 0)), nod=-.35, eye='shut', wings=.9, tail=((-3, 0), (-6, 9)))

SHOULDER = dict(STAND, low=-13, pitch=-.13, flat=.25, neck=((8, 6, 0), (19, 18, 3), (25, 28, 8), (31, 31, 14)), nod=.2, look=.75, eye='open', wings=.35, feet=((9, 0), (5, 0), (0, 0), (0, 0)))
ASKS = dict(WAKES, neck=((9, 4, 0), (23, 11, 0), (35, 16, 1), (45, 13, 2)), nod=.16, look=.1, eye='wide')


def blend(a, b, k):
    """The pose `k` of the way from `a` to `b`, eased."""
    k = k * k * (3 - 2 * k)
    out = {}
    for key in {**a, **b}:
        x, y = a.get(key, b.get(key)), b.get(key, a.get(key))
        if key not in a or key not in b:
            x, y = a.get(key, 0), b.get(key, 0)
        if isinstance(x, str):
            out[key] = x if k < .5 else y
        else:
            out[key] = (np.array(x, float) * (1 - k) + np.array(y, float) * k).tolist()
    return out


def go(a, b, n, last=True):
    """`n` pictures from `a` to `b`, `a` itself left out."""
    return [blend(a, b, (i + 1) / n) for i in range(n if last else n - 1)]


def breath(pose, n=6, deep=1.2, **more):
    """`n` pictures of him breathing in `pose`."""
    out = []
    for i in range(n):
        b = (1 - np.cos(2 * np.pi * i / n)) / 2
        neck = [(f, u + b * (.5 + .45 * j), s) for j, (f, u, s) in enumerate(pose['neck'])]
        t = np.sin(2 * np.pi * i / n)
        (s0, u0), (s1, u1) = pose.get('tail', TAIL)
        out.append(dict(pose, puff=pose.get('puff', 0) + deep * b, neck=neck, low=pose['low'] - .4 * b, tail=((s0 + t, u0), (s1 + 3 * t, u1 + b)), **more))
    return out


def eyed(poses, eyes):
    return [dict(p, eye=e) for p, e in zip(poses, eyes)]


def jawed(pose, *open_):
    return [dict(pose, jaw=j) for j in open_]


SNIFF = [dict(HAT, neck=[(f + d * j * .8, u + d * j * .3, s) for j, (f, u, s) in enumerate(HAT['neck'])], puff=p) for d, p in ((0, .5), (1, 1.4), (1, 2.2), (0, 2.8), (-.6, 1.4), (-.3, .6))]
PLAYS = {
    'stand': breath(STAND),
    'down': go(STAND, DOWN, 5),
    'lamp': go(DOWN, LAMP, 6) + [dict(LAMP, puff=1.6), dict(LAMP, puff=2.4, eye='half')],
    'hat': go(LAMP, HAT, 4),
    'sniff': SNIFF,
    'up': go(HAT, STAND, 7),
    'gaze': go(STAND, GAZE, 7),
    'wait': eyed(breath(GAZE, 8), ('wide', 'wide', 'wide', 'half', 'shut', 'half', 'wide', 'wide')),
    'bite': go(GAZE, dict(BITE, jaw=.55), 5) + jawed(BITE, .3, 0.),
    'chew': go(BITE, CHEW, 3) + [dict(CHEW, jaw=j, nod=.1 + n) for j, n in ((.22, .03), (.05, 0), (.25, .04), (0., 0))],
    'again': go(CHEW, dict(BITE, jaw=.55), 4),
    'full': go(CHEW, GAZE, 4),
    'lie': go(GAZE, FOLD, 7) + go(FOLD, LAIN, 7),
    'lain': eyed(breath(LAIN, 8, 1.6), ('half', 'half', 'half', 'shut', 'shut', 'shut', 'half', 'half')),
    'lain_free': eyed(breath(LAIN, 8, 1.6, free=True), ('half', 'half', 'half', 'shut', 'shut', 'shut', 'half', 'half')),
    'wakes_free': [dict(p, free=True) for p in go(LAIN, WAKES, 6)],
    'rises_free': [dict(p, free=True) for p in go(WAKES, dict(STAND, wings=.2), 7) + go(dict(STAND, wings=.2), STRETCH, 7)],
    'stretch_free': breath(STRETCH, 6, 1.6, free=True),
    'kneels_free': [dict(p, free=True) for p in go(STRETCH, SHOULDER, 8)],
    'offers_free': eyed(breath(SHOULDER, 8, 1.2, free=True), ('open', 'open', 'open', 'half', 'shut', 'half', 'open', 'open')),
    'settles_free': [dict(p, free=True) for p in go(dict(STAND, wings=1., low=-4), dict(STAND, wings=.2), 4) + go(dict(STAND, wings=.2), WAKES, 8)],
    'watches_free': eyed(breath(WAKES, 8, 1.3, free=True), ('open', 'open', 'open', 'half', 'shut', 'half', 'open', 'open')),
    'hears_free': [dict(p, free=True) for p in go(WAKES, ASKS, 5)],
    'puffs_free': [dict(ASKS, puff=p, jaw=j, eye=e, free=True) for p, j, e in ((2.2, 0., 'wide'), (3.2, 0., 'open'), (2.2, .3, 'half'), (1., .36, 'shut'), (.2, .2, 'shut'), (.4, 0., 'half'))] + [dict(p, free=True) for p in go(ASKS, WAKES, 4)],
}


def wings(k):
    """-1 tucked against him, 0 folded, 1 half open."""
    return [between(FOLDED, TUCKED, -k) if k < 0 else between(FOLDED, HALF, k)] * 2


def one(job):
    """A picture of him, and where his collar is on it."""
    way, pose = job
    yaw = way * 2 * np.pi / 16
    away = np.sin(yaw) < -.01
    clay = Clay(W, H, (FOOT[0] - 1, FOOT[1] - 2), yaw)
    pose = dict(pose)
    if not isinstance(pose['wings'], list):
        pose['wings'] = wings(pose['wings'])
    pose['free'] = bool(pose.get('free'))
    dragon(clay, away, **pose)
    at = clay.see(collar(pose))
    cel = clay.paint()
    if cel.a[0].any() or cel.a[-1].any() or cel.a[:, 0].any() or cel.a[:, -1].any():
        print('touches its border', way, pose['neck'])
    night = Cel(W, H)
    night.c = np.where(cel.a, cel.glow, -1)
    return cel.image(), night.image(), [round(at[0]) - FOOT[0], round(at[1]) - FOOT[1]]


def collar(pose):
    """Where the chain hangs from his collar, on him (bosses.py, dragon)."""
    from clay import Joint
    chest = Joint((pose.get('fwd', 0), 33 + pose['low'], pose.get('side', 0))).to(0, 0, 0, pitch=pose.get('pitch', 0), roll=pose.get('roll', 0)).to(9, 1, 0)
    a, b = chest(*pose['neck'][0]), chest.at + np.array(pose['neck'][1], float)
    up = (b - a) / np.linalg.norm(b - a)
    fore = np.cross(up, (0, 0, 1))
    return a + (b - a) * .72 + (fore * .8 + np.array((0, 0, .6))) * 13


def jobs(only=()):
    out, plays = [], {}
    if not only or 'walk' in only:
        plays['walk'] = {'at': 0, 'frames': 6, 'ways': len(WAYS)}
        out += [(way, dict(fafnyr_pose('walk', i, np.sin(way * np.pi / 8) < -.01))) for way in WAYS for i in range(6)]
    for name, poses in PLAYS.items():
        if not only or name in only:
            plays[name] = {'at': len(out), 'frames': len(poses)}
            out += [(NEAR, pose) for pose in poses]
    return out, plays


def laid(pictures, columns):
    sheet = Image.new('RGBA', (W * columns, H * ((len(pictures) + columns - 1) // columns)))
    for n, picture in enumerate(pictures):
        sheet.paste(picture, (n % columns * W, n // columns * H))
    return sheet


if __name__ == '__main__':
    look = sys.argv[1:2] == ['look']
    todo, plays = jobs(sys.argv[3:] if look else ())
    with Pool(5) as pool:
        drawn = pool.map(one, todo, 2)
    if look:
        sheet = laid([d[0] for d in drawn], 8)
        back = Image.new('RGBA', sheet.size, (38, 42, 74, 255))
        back.alpha_composite(sheet)
        back.save(sys.argv[2])
        print(len(drawn), plays)
    else:
        laid([d[0] for d in drawn], 16).save(os.path.join(HERE, 'fafnyr.png'), optimize=True)
        laid([d[1] for d in drawn], 16).save(os.path.join(HERE, 'fafnyr_lit.png'), optimize=True)
        with open(os.path.join(HERE, 'fafnyr.json'), 'w') as f:
            json.dump({'cell': [W, H], 'foot': list(FOOT), 'columns': 16, 'plays': plays, 'collar': [d[2] for d in drawn]}, f)
