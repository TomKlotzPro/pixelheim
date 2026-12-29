"""The picture on the title: the courier on the hill at the end of the day. 560 x 320 art pixels in layers, the five hours their colours go through, and the valley again at each age the place had before (`valley_0` the ashes to `valley_3`), for the hill in the world (HillPicture).
`python3 godot/tools/title/title.py [layer ...]` paints them into `out/`. Needs Pillow and the portraits' kit."""
import json, os, pickle, sys
import cast, far, fore, sky, valley
from paint import *
OUT = HERE + '/out/'; KEYS = HERE + '/work/'
LAYERS = {'sky': sky.sky, 'clouds_far': sky.clouds_far, 'clouds_near': sky.clouds_near, 'range': far.range_, 'lands': far.lands, 'valley': valley.valley, 'hill': fore.hill, 'grass': fore.grass,
          'courier': cast.courier, 'cat': cast.cat, 'dragon': cast.dragon, 'letter': cast.letter}
PLACES = {'parallax': {'sky': 0, 'clouds_far': .06, 'clouds_near': .12, 'range': .1, 'lands': .22, 'valley': .42, 'hill': .8, 'grass': 1},
          'crater': [424, 70], 'breath': [341, 113], 'courier': [402, 239], 'cat': [430, 239], 'stars': [0, 0, 560, 128],
          'dragon': [[-40, 98], [60, 68], [150, 48], [280, 45], [400, 47], [600, 62]], 'letter': [[600, 170], [500, 196], [410, 168], [300, 150], [190, 104], [-30, 60]], 'wind': -1,
          'frames': {'courier': 6, 'cat': 4, 'dragon': 6, 'letter': 6}}

def perch():
    """The range with nobody asleep on it, for while he is out."""
    who, far.sleeper = far.sleeper, lambda p, rock: None
    p = far.range_(); far.sleeper = who
    return p
LAYERS['perch'] = perch
AGES = [f'valley_{age}' for age in range(4)] + ['valley']
for age, n in enumerate(AGES[:4]): LAYERS[n] = lambda age=age: valley.valley(age)

def lights(n):
    """An age's lamps and chimneys: they come on from the square outwards, the lighthouse among the first."""
    v = json.load(open(KEYS + n + '.json')); ls = sorted(v['lamps'], key=lambda l: math.hypot(l[0] - 281, (l[1] - 204) * 1.6) * (.5 if l[2] == 'l' else 1) + 26 * rnd(l[0], l[1], 9)); ls.insert(4, [243, 131, 'h'])
    return {'lamps': [[*l[:3], i] for i, l in enumerate(ls)], 'smoke': v['smoke']}

if __name__ == '__main__':
    os.makedirs(OUT, exist_ok=True); os.makedirs(KEYS, exist_ok=True)
    first = {}
    for k, v in PAL.items(): assert v[0] not in first, (k, first[v[0]], v[0]); first[v[0]] = k
    assert len(PAL) <= 200, len(PAL)
    for n in sys.argv[1:] or LAYERS:
        pickle.dump(LAYERS[n](), open(KEYS + n + '.pkl', 'wb'))
        if n in AGES: json.dump({'lamps': [list(l) for l in valley.LAMPS], 'smoke': [list(q) for q in valley.SMOKE]}, open(KEYS + n + '.json', 'w'))
    # every layer goes out with the same palette, even those not painted again: a colour changed is a key changed
    for n in LAYERS: pickle.load(open(KEYS + n + '.pkl', 'rb')).image().save(OUT + n + '.png')
    h = Image.new('RGB', (len(PAL), len(HOURS)))
    for i, v in enumerate(PAL.values()):
        for j in range(len(HOURS)): h.putpixel((i, j), rgb(v[j]))
    h.save(OUT + 'hours.png')
    ages = [lights(n) for n in AGES]
    json.dump({**PLACES, **ages[4], 'ages': ages[:4]}, open(OUT + 'title.json', 'w'), indent=1); print(len(PAL), 'colours,', len(ages[4]['lamps']), 'lamps')
