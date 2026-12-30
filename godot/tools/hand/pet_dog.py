"""The dog beside the hero: the village's own until its five ages are drawn."""
import farm

CELLS, STRIDES = (48,) * 5, (3,) * 5
COATS = ('fawn', 'black', 'russet')
LIKE = {'sit': 'idle', 'windup': 'idle', 'attack': 'walk', 'fallen': 'sleep', 'joy': 'walk'}


def draw(row, act, i, age, coat):
    return farm.dog(row, LIKE.get(act, act), i)
