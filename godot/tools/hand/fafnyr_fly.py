"""Fafnyr in the air with nothing round his neck (features/sit/sit_flight.gd): bosses.py's own dragon seen from above as he goes any way he likes (nine ways round,
the other seven are these turned over), a beat of his wings in six pictures, `python3 godot/tools/hand/fafnyr_fly.py` draws
assets/sit/fafnyr_fly.png and fafnyr_fly.json (where whoever he carries sits); `fafnyr_fly.py OUT.png`: every picture, to look at."""
import json
import os
import sys
from multiprocessing import Pool

import numpy as np
from PIL import Image

from bosses import Clay, Joint, dragon
from fafnyr_sit import WAYS

HERE = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'assets', 'sit')
W, H, FOOT = 232, 208, (116, 124)  # where the middle of him is
ABOVE = .78
# a wing, from the shoulder (forward, up, out): its elbow, its wrist, the tips of its four fingers
HIGH = ((-3, 17, 13), (3, 42, 27), (2, 74, 44), (-26, 72, 46), (-46, 54, 40), (-46, 24, 26))
DOWN = ((0, 11, 20), (11, 25, 44), (10, 34, 86), (-22, 32, 82), (-44, 22, 62), (-46, 8, 32))
LEVEL = ((2, 4, 22), (14, 6, 49), (14, 0, 94), (-18, 0, 90), (-42, 0, 68), (-46, -2, 34))
LOW = ((3, -3, 20), (15, -12, 42), (16, -38, 74), (-14, -40, 70), (-38, -26, 54), (-45, -8, 30))
IN = ((-2, 2, 17), (8, 2, 32), (-8, -24, 52), (-32, -24, 48), (-44, -14, 38), (-44, -6, 26))
RISING = ((-6, 11, 14), (0, 28, 25), (-26, 30, 46), (-46, 20, 42), (-50, 10, 32), (-44, 0, 24))
GLIDE = ((1, 7, 22), (13, 14, 49), (10, 12, 96), (-22, 10, 92), (-45, 5, 70), (-47, -1, 34))
BEAT = [(HIGH, -4), (DOWN, -2), (LEVEL, 1), (LOW, 3), (IN, 2), (RISING, -1)]  # and how far it lifts him
GLIDES = 6


def pose(i):
    wing, up = (GLIDE, 0) if i == GLIDES else BEAT[i]
    return dict(low=up, pitch=.04, neck=((9, 3, 0), (26, 4 - up * .3, 0), (42, 4 - up * .5, 0), (57, 3 - up * .4, 0)), nod=.02, eye='open', wings=(list(wing), list(wing)),
                tail=((0, 12), (0, 16 + up)), feet=((-16, 15), (-16, 15), (-14, 15), (-14, 15)), free=True)


def one(job):
    way, i = job
    yaw = way * 2 * np.pi / 16
    clay = Clay(W, H, FOOT, yaw, ABOVE)
    clay.foot = (FOOT[0], FOOT[1] + round(33 * np.cos(ABOVE)))
    clay.deep = 0
    said = pose(i)
    dragon(clay, np.sin(yaw) < -.01, **said)
    seat = clay.see(Joint((0, 33 + said['low'], 0)).to(0, 0, 0, pitch=said['pitch'])(5, 15, 0))
    cel = clay.paint()
    if cel.a[0].any() or cel.a[-1].any() or cel.a[:, 0].any() or cel.a[:, -1].any():
        print('touches its border', way, i)
    return cel.image(), [round(seat[0]) - FOOT[0], round(seat[1]) - FOOT[1]]


if __name__ == '__main__':
    todo = [(way, i) for i in range(7) for way in WAYS]
    with Pool(5) as pool:
        drawn = pool.map(one, todo, 2)
    sheet = Image.new('RGBA', (W * 9, H * 7))
    for n, (im, _) in enumerate(drawn):
        sheet.paste(im, (n % 9 * W, n // 9 * H))
    if len(sys.argv) > 1:
        back = Image.new('RGBA', sheet.size, (96, 120, 84, 255))
        back.alpha_composite(sheet)
        back.save(sys.argv[1])
    else:
        sheet.save(os.path.join(HERE, 'fafnyr_fly.png'), optimize=True)
        with open(os.path.join(HERE, 'fafnyr_fly.json'), 'w') as f:
            json.dump({'cell': [W, H], 'foot': list(FOOT), 'ways': WAYS, 'beat': 6, 'glide': GLIDES, 'seat': [s for _, s in drawn]}, f)
