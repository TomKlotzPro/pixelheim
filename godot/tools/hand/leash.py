"""Fafnyr with the old kings' collar back on him (features/collar/collar_dragon.gd), drawn by fafnyr_sit.py's own hand: on the square as it closes, then lying by the old
tower with his back to us, looking at the mountain, until somebody comes of an evening with their hands free.
`python3 godot/tools/hand/leash.py` draws assets/collar/fafnyr.png, its light at night fafnyr_lit.png and fafnyr.json (where each play begins, and where his collar is), and
ring.png, the one in the wall.
`leash.py look OUT.png [play...]` only lays the plays out to look at."""
import json
import os
import sys
from multiprocessing import Pool

from fafnyr_sit import ASKS, FOOT, H, LAIN, NEAR, STAND, STRETCH, W, WAKES, Image, breath, eyed, go, laid, one

HERE = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'assets', 'collar')
AWAY = 14  # his back half to us, the mountain before him
BLINKS = ('open', 'open', 'open', 'open', 'open', 'half', 'shut', 'half')

FAR = dict(WAKES, neck=((9, 4, 0), (19, 17, 0), (24, 32, 0), (31, 41, 0)), nod=-.12, look=0.)
ROUND = dict(WAKES, neck=((9, 4, 0), (20, 14, 4), (27, 24, 12), (30, 26, 22)), nod=.16, look=1.1)
LOW = dict(ROUND, neck=((9, 4, 0), (23, 8, 5), (32, 8, 14), (36, 3, 24)), nod=.34, eye='half')

RING = (15, 18)  # the old kings' ring, in its staple


def free(poses):
    return [dict(pose, free=True) for pose in poses]


def ring():
    """Iron, as thick as his chain, rusted where the rain runs off it."""
    out = Image.new('RGBA', RING)
    for y in range(RING[1]):
        for x in range(RING[0]):
            r = ((x - 7) ** 2 + (y - 10.5) ** 2) ** .5
            ink = None
            if 2.6 <= r <= 6.6:
                ink = '2e2036' if r > 5.7 or r < 3.4 else 'c3cbdc' if x + y < 14 else '8a93ad' if x + y < 20 else '8a4b36' if x < 7 else '5a5f7e'
            if 5 <= x <= 9 and 1 <= y <= 6:
                ink = '2e2036' if x in (5, 9) or y in (1, 6) else 'a5adc3' if x == 6 else '6d7593'
            if ink:
                out.putpixel((x, y), (*bytes.fromhex(ink), 255))
    return out


PLAYS = {
    # before whoever holds it, on the square
    'worn': (NEAR, eyed(breath(ASKS, 8, 1.2), ('half', 'half', 'half', 'shut', 'shut', 'shut', 'half', 'half'))),
    'gets_up': (NEAR, go(ASKS, STAND, 9)),
    # by the tower
    'looks_far': (AWAY, eyed(breath(FAR, 8, 1.3), BLINKS)),
    'sleeps': (AWAY, eyed(breath(LAIN, 8, 1.6), ('shut',) * 8)),
    'wakes': (AWAY, go(dict(LAIN, eye='shut'), FAR, 7)),
    'turns': (AWAY, go(FAR, ROUND, 7)),
    'waits': (AWAY, eyed(breath(ROUND, 8, 1.2), BLINKS)),
    'turns_back': (AWAY, go(ROUND, FAR, 7)),
    'bows': (AWAY, go(ROUND, LOW, 6)),
    'bare': (AWAY, free(eyed(breath(LOW, 8, 1.4), ('half', 'shut', 'shut', 'shut', 'half', 'open', 'wide', 'wide')))),
    'rises': (AWAY, free(go(LOW, dict(STAND, wings=.2), 8) + go(dict(STAND, wings=.2), STRETCH, 7))),
    'stretches': (AWAY, free(breath(STRETCH, 6, 1.6))),
}


if __name__ == '__main__':
    look = sys.argv[1:2] == ['look']
    todo, plays = [], {}
    for name, (way, poses) in PLAYS.items():
        if not look or name in sys.argv[3:] or not sys.argv[3:]:
            plays[name] = {'at': len(todo), 'frames': len(poses)}
            todo += [(way, pose) for pose in poses]
    with Pool(5) as pool:
        drawn = pool.map(one, todo, 2)
    if look:
        sheet = laid([d[0] for d in drawn], 8)
        back = Image.new('RGBA', sheet.size, (94, 128, 72, 255))
        back.alpha_composite(sheet)
        back.save(sys.argv[2])
        print(len(drawn), plays)
    else:
        os.makedirs(HERE, exist_ok=True)
        laid([d[0] for d in drawn], 16).save(os.path.join(HERE, 'fafnyr.png'), optimize=True)
        laid([d[1] for d in drawn], 16).save(os.path.join(HERE, 'fafnyr_lit.png'), optimize=True)
        ring().save(os.path.join(HERE, 'ring.png'), optimize=True)
        with open(os.path.join(HERE, 'fafnyr.json'), 'w') as f:
            json.dump({'cell': [W, H], 'foot': list(FOOT), 'columns': 16, 'plays': plays, 'collar': [d[2] for d in drawn]}, f)
