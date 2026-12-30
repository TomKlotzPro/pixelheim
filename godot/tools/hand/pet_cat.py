"""The cat beside the hero: the village's own until its five ages are drawn."""
import farm

CELLS, STRIDES = (48,) * 5, (3,) * 5
COATS = ('grey', 'ginger', 'black')
LIKE = {'sit': 'idle', 'windup': 'idle', 'attack': 'walk', 'fallen': 'sleep', 'joy': 'walk'}


def draw(row, act, i, age, coat):
    return farm.cat(row, LIKE.get(act, act), i)
