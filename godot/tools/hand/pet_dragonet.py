"""The dragonet out of the egg brought to the crowning (Brood): the village's cat in its colours, until its own five ages are drawn."""
import farm
from kit import *

CELLS, STRIDES = (48,) * 5, (3,) * 5
COATS = ('ember',)
LIKE = {'sit': 'idle', 'windup': 'idle', 'attack': 'walk', 'fallen': 'sleep', 'joy': 'walk'}


def draw(row, act, i, age, coat):
    c = farm.cat(row, LIKE.get(act, act), i)
    c.c = np.where((c.c >= 0) & (c.c != INK), C('ember', 0) + np.minimum(c.c % 8, 5), c.c)
    return c
