"""The water's own: shaders/paintbox.gdshaderinc, the ramps the ground's shaders draw water, banks, sand and rock in.
Written from kit.PAINTBOX, so a colour is changed there and nowhere else: `python -B water.py`, and test_paintbox holds it.
With them the codes of the ground's plan (ground.PLAN)."""
import os
from kit import DAY, PAINTBOX
from ground import PLAN

HERE = os.path.dirname(os.path.abspath(__file__))
RAMPS = ['water', 'fen', 'ice', 'earth', 'grass', 'stone', 'plaster', 'petal', 'flame', 'sand']


def shader():
    out = ['// The world\'s paintbox (tools/hand/kit.py) for the ground\'s shaders: written by tools/hand/water.py, never by hand.',
           '// Each ramp from dark to light, display colours.', '#ifndef PAINTBOX', '#define PAINTBOX']
    for name in RAMPS:
        ramp = PAINTBOX[name]
        inks = ['vec3(%s)' % ', '.join('%.3f' % (int(h[i:i + 2], 16) / 255) for i in (0, 2, 4)) for h in ramp]
        out += ['const vec3 INK_%s[%d] = vec3[%d](' % (name.upper(), len(ramp), len(ramp)), '\t' + ',\n\t'.join(inks) + ');']
    out += ['// What the ground\'s plan (assets/world/ground.png) tells each ground by.']
    out += ['const vec3 PLAN_%s = vec3(%s);' % (ground.upper(), ', '.join('%.3f' % (v / 255) for v in DAY[c])) for ground, c in PLAN.items() if ground != 'water']
    return '\n'.join(out + ['#endif', ''])


if __name__ == '__main__':
    with open(os.path.join(HERE, '../../shaders/paintbox.gdshaderinc'), 'w') as f:
        f.write(shader())
