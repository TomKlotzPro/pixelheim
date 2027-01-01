"""The hero's animals, each in five ages and a few coats: `python pets.py [dog cat ...]` draws them (all, or only those named) into
`assets/world/pets/<kind>_<age>_<coat>.png`, and writes every one's measures in pets.json.

A kind is a module `pet_<kind>.py`: CELLS, the side of its cell at each age (32, 48, 72, 96 or 128); COATS, the names of its coats
(the ids of pets.json's `coats`); STRIDES, the ground a frame of its walk covers at each age, in pixels; MORE, if it does more than ACTS (`fly`); FPS, those of
its acts that go at another pace; BODY, how far what is solid of it goes either side of its middle and up from the ground, at an age where smoke, flames or
wings go further; and draw(row, act, i, age, coat) -> Cel. Row 0 comes towards us, row 1 goes away; both go right (the game mirrors them)."""
import glob
import importlib
import os
import sys
from beasts import table
from kit import *

HERE = os.path.join(WORLD, 'pets')
AGES = 5
ACTS = (('idle', 4, 4, True), ('walk', 6, 10, True), ('sit', 4, 3, True), ('sleep', 2, 1.5, True), ('windup', 2, 6, True), ('attack', 3, 12, False),
        ('fallen', 1, 1, True), ('joy', 4, 9, False))
GROUND = {32: 28, 48: 40, 72: 62, 96: 84, 128: 112}


def draw(names=()):
    os.makedirs(HERE, exist_ok=True)
    facts = {}
    for path in sorted(glob.glob(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'pet_*.py'))):
        kind = os.path.basename(path)[4:-3]
        of = importlib.import_module('pet_' + kind)
        acts = [(act, frames, getattr(of, 'FPS', {}).get(act, fps), loop) for act, frames, fps, loop in ACTS + getattr(of, 'MORE', ())]
        for age in range(AGES):
            n = of.CELLS[age]
            # YEAR: the seasons an age has a look for, a sheet more each (bear_4_brown_winter), drawn with the season's name.
            # FACE: where the head it has on a page begins (PetsScreen), at an age where something stands over it.
            for coat, *season in [(coat, *season) for coat in of.COATS for season in ((), *((s,) for s in getattr(of, 'YEAR', {}).get(age, ())))]:
                name = '_'.join((kind, str(age), coat, *season))
                file = os.path.join(HERE, name)
                if not names or kind in names:
                    grid(file, [[of.draw(row, act, i, age, coat, *season) for act, frames, _, _ in acts for i in range(frames)] for row in (0, 1)])
                box = Image.open(file + '.png').crop((0, 0, n, n)).getchannel('A').getbbox()
                if age in getattr(of, 'BODY', {}):
                    half, tall = of.BODY[age]
                    box = (n // 2 - half, GROUND[n] - tall, n // 2 + half, box[3])
                facts[name] = {'cell': [n, n], 'foot': [n // 2, GROUND[n]], 'rows': ['towards', 'away'], 'columns': table(acts),
                               'body': [box[0], box[1], box[2] - box[0], box[3] - box[1]], 'lit': os.path.exists(file + '_lit.png'), 'stride': of.STRIDES[age],
                               **({'face': of.FACE[age]} if age in getattr(of, 'FACE', {}) else {})}
    write(os.path.join(HERE, 'pets.json'), facts)


if __name__ == '__main__':
    draw(sys.argv[1:])
