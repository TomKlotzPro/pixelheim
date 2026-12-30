"""The pennon each of the crown's company carries on their back at a great camp (features/realm_battle/soldier.gd): a pole over their
head and a swallow-tail in the cloth the country flies, gold where it is sewn on, so that ours are told from theirs over any heap."""
import math
import sys

from kit import *
from places_walls import CLOTHS

W, H, POLE, TOP = 20, 28, 4, 3  # a frame, the pole's column, and the row the cloth begins at
FRAMES = 4
CLOTH = ['gRRRRRrrrrrr', 'gRRRRRrrrrr.', 'gRRRrrrrrr..', 'grrrrrrrr...', 'grrrrrrdddd.', 'gddddddddddd']


def pennon(cloth, frame):
    """Its cloth running out to the right in a wave, more at the tails than where it is held."""
    key = {'g': C('amber', 3), **{k: C(*tone) for k, tone in zip('Rrd', CLOTHS[cloth])}}
    c = Cel(W, H)
    for x in range(len(CLOTH[0])):
        up = round(1.5 * x / 11 * math.sin(math.tau * (frame / FRAMES - x / 13)))
        c.map(POLE + 1 + x, TOP + 1 + up, [row[x] for row in CLOTH], key)
    c.rect(POLE, TOP, POLE, H - 3, C('timber', 3))
    c.dot(POLE, TOP - 1, C('amber', 4))
    c.outline()
    return c


if __name__ == '__main__':
    pack('pennon', {cloth: ([pennon(cloth, i) for i in range(FRAMES)], dict(foot=[POLE, H - 3])) for cloth in CLOTHS}, sys.argv[1] if len(sys.argv) > 1 else WORLD)
