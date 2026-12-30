"""What hangs on the armour stands at home: every outfit and every hat of the courier's (hero.py) on a figure of turned wood
in place of them, with no face, no bag and no scarf: a cell each, standing, seen from the front.

python -B stands.py, once hero.py has a new outfit or a new hat: assets/world/hero/stands.png and stands.json."""
import json
import os
import hero
import rig
from kit import *

BALL = ['...3443...', '..344433..', '.34444332.', '.34443332.', '.34433332.', '.33333322.', '..333322..', '...3222...', '....11....', '...3322...']
TURNED = {str(t): C('timber', t) for t in range(1, 5)}
EMPTY = dict(rig.pose('front', 0), shut=True)  # nobody looks out of a visor


def joints(c, p, when):
    """Turned pins at the elbows, the waist and the knees."""
    if when == 'over':
        for x in (17, 30):
            c.dot(x, p['top'] + 4, C('timber', 1))
        c.rect(20, p['hip'] - 3, 27, p['hip'] - 3, C('timber', 1))
        for x, _ in p['feet']:
            c.rect(x, p['hip'] + 3, x + 1, p['hip'] + 3, C('timber', 1))


def figure(hands=('skin', 3), feet=('boot', 3)):
    """The wood alone; its `hands` and its `feet` as the game dyes them, or of wood too."""
    return rig.body('front', 0, dict(top=('timber', 3), sleeves='none', legs=('timber', 3), gloves=hands, boots=feet), skin='timber', extra=joints)


def outfit(clothes, extra, **other):
    return rig.body('front', 0, dict(clothes, **other), extra=extra)


def hat(name=''):
    return rig.seat(EMPTY, BALL, dict(TURNED, f=C('timber', 3)), (4, 9), over=hero.helm(name)(EMPTY) if name else None)


def wardrobe():
    """The courier's, without what goes with them whatever they wear."""
    for own in ('satchel', 'scarf', 'collar', 'in_hand'):
        setattr(hero, own, lambda *_: None)
    return {n: worn for n, worn in hero.wardrobe().items() if n != 'night' and not n.startswith('plain')}


if __name__ == '__main__':
    rows = {'body': dict({'': figure()}, **{n: outfit(*worn) for n, worn in wardrobe().items()}), 'head': {n: hat(n) for n in ['', *hero.HELMS]}}
    wide = max(map(len, rows.values()))
    cels = [list(row.values()) + [Cel(rig.CELL, rig.CELL)] * (wide - len(row)) for row in rows.values()]
    for cel in sum(cels, []):
        cel.glow[:] = -1  # nothing shines of a stand
    grid(os.path.join(hero.HERE, 'stands'), cels, hero.WORN)
    # `wood`: what bare hands and bare feet are dyed, light to dark
    told = dict({n: list(row) for n, row in rows.items()}, wood=['%02x%02x%02x' % tuple(hero.WORN[C('timber', t)]) for t in (4, 3, 3, 2, 1)])
    with open(os.path.join(hero.HERE, 'stands.json'), 'w') as f:
        f.write('{\n' + ',\n'.join('  %s: %s' % (json.dumps(k), json.dumps(v)) for k, v in told.items()) + '\n}\n')
