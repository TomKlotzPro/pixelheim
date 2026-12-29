"""The Deepwood's foxfire: slim bonnets that grow in its moss and at the foot of its trees, by day and as they shine at night, their gills
brightest, and the threads that run from one clump to the next. python -B foxfire.py [folder] packs assets/world/foxfire.png and .json.
The game sows them: scripts/features/foxfire/foxfire_floor.gd."""
import math
import sys
from kit import *

WIDE, HIGH, FOOT = 40, 24, (20, 17)
# Its matter by day, and lit: the cap's edge, the cap, where the light falls on it, its gills, its stem.
DAY_ = dict(b=C('ivory', 1), c=C('ivory', 2), d=C('ivory', 3), g=C('ivory', 1), s=C('ivory', 2))
LIT_ = dict(b=C('water', 3), c=C('water', 4), d=C('water', 5), g=C('mist', 4), s=C('water', 3))
CAPS = {1: ['dc.', 'cgb'], 2: ['.dc.', 'dccb', '.gg.'], 3: ['..d..', '.dcc.', 'dcccb', '.ggg.']}
# A clump: its bonnets (x, foot's y off the ground line, how tall, how it leans, cap's size), back ones first.
CLUMPS = {
    'trio': [(4, -1, 5, 1, 1), (-1, 0, 7, -1, 3), (3, 1, 4, 1, 2)],
    'pair': [(0, 0, 6, 1, 2), (-3, 1, 3, -1, 1)],
    'five': [(-5, -2, 5, -1, 1), (1, -2, 8, 1, 3), (6, -1, 5, 1, 2), (-2, 1, 5, -1, 2), (3, 2, 3, 0, 1)],
    'file': [(-8, -1, 3, 0, 1), (-4, 0, 4, -1, 1), (0, 0, 5, 1, 2), (5, 1, 3, 1, 1), (9, 0, 3, 0, 1)],
    'lone': [(0, 0, 5, 1, 2)],
    'ring': [(x, y, h, 0, s) for x, y, h, s in ((-4, -8, 3, 1), (3, -8, 3, 1), (-10, -5, 3, 1), (9, -6, 4, 1), (-13, -1, 4, 2), (12, -1, 3, 1), (-10, 3, 4, 1), (10, 3, 5, 2), (-4, 5, 4, 2), (3, 5, 3, 1))],
}


def bonnet(c, x, y, tall, lean, size, key):
    for i in range(tall):
        c.dot(x + (lean if i > tall * .55 else 0), y - i, key['s'])
    rows = CAPS[size]
    c.map(x + lean - len(rows[0]) // 2, y - tall - len(rows) + 2, rows, key)


def threads(seed, arms, reach, lift=0):
    """What runs under the moss from one clump to the next: threads that wander off and fork, seen in dots, brightest at a knot."""
    c, dice = Cel(WIDE, HIGH), rng(seed)
    ways = [(FOOT[0], FOOT[1] - 1 - lift, 6.283 * (k + dice.random() * .6) / arms, reach) for k in range(arms)]
    while ways:
        x, y, turn, left = ways.pop()
        for i in range(left):
            turn += dice.normal() * .28
            x, y = x + math.cos(turn), y + math.sin(turn) * .62
            if not (1 <= x < WIDE - 1 and 1 <= y < HIGH - 1):
                break
            if i > 2 and (i % 2 or dice.random() < .3):
                c.dot(x, y, C('water', 4 if dice.random() < .3 else 3))
            if left > 6 and dice.random() < .09:
                ways.append((x, y, turn + (.9 if dice.random() < .5 else -.9), left - i - 3))
                c.dot(x, y, C('water', 5))
    return c


def clump(name, key):
    c = Cel(WIDE, HIGH)
    for x, y, tall, lean, size in CLUMPS[name]:
        bonnet(c, FOOT[0] + x, FOOT[1] + y - (3 if name == 'ring' else 0), tall, lean, size, key)
    return c


def pieces():
    """The clumps, two frames each: by day, and their bonnets lit. Then the threads: one lot under each clump, and four that run alone."""
    out = {name: [clump(name, DAY_), clump(name, LIT_)] for name in CLUMPS}
    under = [threads(k + 3, 5 if name == 'ring' else 4, 14, 4 if name == 'ring' else 0) for k, name in enumerate(CLUMPS)]
    out.update({'threads_%d' % k: [c] for k, c in enumerate(under + [threads(k + 20, 3 + k % 2, 19) for k in range(4)])})
    return {name: (cels, dict(foot=list(FOOT))) for name, cels in out.items()}


if __name__ == '__main__':
    pack('foxfire', pieces(), sys.argv[1] if len(sys.argv) > 1 else WORLD)
