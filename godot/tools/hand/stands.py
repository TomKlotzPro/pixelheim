"""The armour stands at home: a post of dark oak on a turned foot, a tailor's bust of linen, a knob for a hat; and all that hangs on
one, with nobody in it: every outfit, hat and helm of the courier's (hero.py), their gloves over the belt, their boots on the foot,
their shield leant on it and their weapon upright beside it, in an iron holder.

python -B stands.py, once hero.py or arms.py has something new: assets/world/hero/stands.png, stands_arms.png and stands.json."""
import json
import os
import arms
import hero
import rig
from kit import *

OAK = 'cocoa'
DARK = C('jet', 0)  # the inside of what nobody wears
P = rig.pose('front', 0)
EMPTY = dict(P, shut=True)  # nobody looks out of a visor
NECK = P['chin'][1]
LOW, POST = 32, ['3321', '.32.', '3321', '.32.', '.32.']  # of the post, under the bust
# what one looks into: the matter of its inside, and whether the post is seen there, where it is open below too
HOLLOW = {'iron_helm': ('iron', True), 'crownsguard_helm': ('iron', True), 'dragonscale_helm': ('pine', True), 'greymaw_hood': ('stone', True), 'warden_helm': ('slate', True),
          'oilskin_hood': ('woad', False), 'frost_hood': ('blue', False), 'nightjar_hood': ('slate', False), 'greenwood_hood': ('underwood', False)}
PLATED = ('iron_armor', 'crownsguard_plate', 'dawnwatch_mail', 'emberforged_plate')  # mail falls under the plates, down to the foot of the stand


def bust():
    """The stand with nothing on it."""
    c = Cel(rig.CELL, rig.CELL)
    yy, xx = np.mgrid[0:rig.CELL, 0:rig.CELL]
    for y, wide, deep, tall in ((39, 8.6, 2.6, 2), (37, 4.4, 1.4, 1)):  # its foot, turned in two steps
        top = ((xx - 23.5) / wide) ** 2 + ((yy - y) / deep) ** 2 <= 1
        side = np.any([move(top, 0, i) for i in range(tall + 1)], axis=0)
        c.fill(side, OAK, np.where(xx < 20, 2, np.where(xx > 27, 0, 1)))
        c.fill(top, OAK, 2); c.fill(top & ~move(top, 0, 1), OAK, 3)
        c.fill(top & ~move(top, 0, -1), OAK, 3 - (xx > 26))
    c.map(20, 13, ['.344332.', '.222111.', '...32...', '...32...', '...32...', '...32...', '..3321..', '.433221.'], TURNED)
    c.map(22, LOW, POST, TURNED)
    c.map(17, 21, ['...abbbbbbb...', '.aabbbdbbbbbc.', 'aabbbbdbbbbbcc', 'aabbbbdbbbbbcc', 'aabbbbdbbbbbcc', '.abbbbdbbbbcc.', '.abbbbdbbbbcc.', '..bbbbdbbbcc..',
                   '..tTtttttttt..', '..abbbdbbbcc..', '.aabbbdbbbbcc.', '.333333222211.'], CLOTH)
    c.outline()
    return c


TURNED = {str(t): C(OAK, t) for t in range(5)}
CLOTH = dict(TURNED, a=C('moult', 4), b=C('moult', 3), c=C('moult', 2), d=C('moult', 2), t=C('timber', 1), T=C('gilt', 3))


def sleeve(c, p, which, clothes, _):
    """An arm with nobody's in it: straight down from the shoulder, and a little open at the wrist."""
    (x, y), end = p['shoulder'] if which == 'm' else p['off_shoulder'], p['hand'][1]
    ramp, tone = clothes.get('sleeve', clothes['top'])
    out = -1 if which == 'm' else 1
    m = rig.limb([(x, y), (x, end - 2)], 2)
    m[end - 2:end, min(x, x + out):max(x, x + out) + 2] = True
    rig.paint(c, m, (ramp, tone), edge=False)
    c.rect(x + (which == 'o'), end, x + (which == 'o'), end, DARK)


class Unworn:
    """hero.py's own drawing with the courier taken out of it: no legs, no hands, no bag, no scarf."""

    def __enter__(self):
        self.was = rig.leg, rig.arm, rig.paint, rig.pose
        self.own = {n: getattr(hero, n) for n in ('satchel', 'scarf', 'collar', 'in_hand')}
        paint, pose = rig.paint, rig.pose

        def longer(*which):
            p = pose(*which)
            for n in ('hand', 'off_hand'):  # a sleeve ends where a hand would
                p[n] = [p[n][0], p[n][1] + 2]
            return p
        rig.leg, rig.arm, rig.pose = lambda *_: None, sleeve, longer
        rig.paint = lambda c, m, stuff, edge=True: None if stuff[0] == 'skin' else paint(c, m, stuff, edge)
        for n in self.own:
            setattr(hero, n, lambda *_: None)

    def __exit__(self, *_):
        rig.leg, rig.arm, rig.paint, rig.pose = self.was
        for n, was in self.own.items():
            setattr(hero, n, was)


def hung(name, clothes, extra):
    """An outfit on the bust: one sees into its collar, and the post goes down through it."""
    ramp, tone = clothes['top']

    def on_it(c, p, when):
        extra(c, p, when)
        if when == 'under':  # what falls behind: its folds, and the post before it
            back, x = c.a, np.arange(rig.CELL)
            c.shade(back & np.isin(x, (17, 21, 26, 30)), 1)
            c.shade(back & np.isin(x, (19, 28, 32)), -1)
            c.map(22, LOW - 2, ['.32.'] * 7, TURNED)
            if name in PLATED:
                m, (mail, t) = poly(rig.CELL, rig.CELL, [(19, LOW - 4), (28, LOW - 4), (29, LOW + 4), (18, LOW + 4)]), clothes['legs']
                yy, xx = np.mgrid[0:rig.CELL, 0:rig.CELL]
                m &= (yy < LOW + 4) | (xx % 3 > 0)
                c.fill(m, mail, t + (xx < 21) - (xx > 26) - ((yy + xx // 2 % 2 * 2) % 4 == 0))
        if when == 'hip':
            c.map(20, NECK, ['.ssssss.', '.kk32kk.'], dict(TURNED, s=C(ramp, tone - 1), k=C(ramp, 0)))
            c.map(23, NECK, ['32'], TURNED)
    return rig.body('front', 0, clothes, extra=on_it)


def hat(name):
    """A hat on the knob; a helm or a hood is empty, and one sees the far side of it."""
    c = rig.seat(EMPTY, ['.'], {}, (0, 0), over=hero.helm(name)(EMPTY))
    if name in HOLLOW:
        ramp, post = HOLLOW[name]
        body, inside = c.a & (c.c != INK), np.zeros_like(c.a)
        for y in range(NECK - 6, NECK + 1):
            xs = np.nonzero(body[y])[0]
            if len(xs):
                inside[y, xs.min():xs.max() + 1] = True
        inside &= ~body
        c.fill(inside, ramp, 0)
        c.fill(inside & move(inside, 0, 1) & ~move(inside, -1, 0), ramp, 1)  # the light that comes in falls low, on the right
        c.fill(inside & move(inside, 0, 1) & ~move(inside, 0, -1), ramp, 1)
        if post:
            low = inside & move(inside, 0, 1)
            for x, tone in ((23, 2), (24, 1)):
                c.c[low[:, x], x] = C(OAK, tone)
    return c


BOOTS = {  # side by side on the foot, nobody in them; in the tones the game dyes
    18: ['.4kk2', '.4332', '.4332', '44332', '33221'], 25: ['3kk1.', '3321.', '3321.', '43321', '32211']}
GLOVES = ['.443.', '43332', '33221', '44321', '33321', '3.321', '..2.1']  # a pair through the belt, the fingers down


def pair(kind):
    """Their gloves or their boots, by themselves."""
    c = Cel(rig.CELL, rig.CELL)
    key = dict({str(t): C('skin' if kind == 'hands' else 'boot', t) for t in range(5)}, k=DARK)
    for x, rows in ({27: GLOVES} if kind == 'hands' else BOOTS).items():
        n = Cel(rig.CELL, rig.CELL)
        n.map(x, 28 if kind == 'hands' else 40 - len(rows), rows, key)
        n.outline()
        c.put(n, 0, 0)
    return c


BESIDE = 7  # the column of the weapon's middle
HELD = dict(sword=270, dagger=270, rapier=270, greatsword=270)  # blade down; the others stand head up


def upright(kind):
    """A weapon straight up beside the stand, its foot in an iron holder on the floor."""
    c, floor = Cel(rig.CELL, rig.CELL), rig.GROUND + 1
    if kind == 'bow':
        c.line(BESIDE + 3, floor - 24, BESIDE + 3, floor - 3, C('plaster', 4))
        arms_ = rig.limb([(BESIDE + 3, floor - 25), (BESIDE, floor - 21), (BESIDE - 2, floor - 14), (BESIDE, floor - 7), (BESIDE + 3, floor - 3)], 2)
        c.fill(arms_, 'timber', 3 + (arms_ & ~move(arms_, 1, 0)).astype(int))
        c.outline()
    elif kind == 'crossbow':
        arms.lay_stock(c, [(BESIDE, floor - 20), (BESIDE, floor - 3)], [(BESIDE - 5, floor - 15), (BESIDE - 3, floor - 18), (BESIDE, floor - 19), (BESIDE + 4, floor - 18), (BESIDE + 6, floor - 15)])
        c.outline()
    else:
        (draw, long), high, y = arms.KINDS[kind], {'dagger': 9, 'wand': 6}.get(kind, 0), {'spear': 30, 'scythe': 31}.get(kind, 40)
        while not c.a.any() or np.nonzero(c.a)[0].max() > floor - high:  # as low as its foot is on the floor
            c, y = Cel(rig.CELL, rig.CELL), y - 1
            draw(c, (BESIDE, y), arms.way(HELD.get(kind, 90)), 1 if kind != 'scythe' else -1, long, kind == 'spear')
        c.outline()
    n = Cel(rig.CELL, rig.CELL)
    foot = floor - {'dagger': 9, 'wand': 6}.get(kind, 0)
    n.map(BESIDE - 2, floor - 1, ['.3332.', '322211'], IRON)
    n.map(BESIDE - 1, foot - 5, ['3332', '2111'], IRON)
    n.map(BESIDE + 2, foot - 3, ['3'] * (floor - foot + 2), IRON)
    n.outline()
    c.put(n, 0, 0)
    return c


IRON = {str(t): C('blackiron', t) for t in range(5)}


def leant(shape):
    """A shield on the floor against the stand, on its right."""
    c = Cel(rig.CELL, rig.CELL)
    rows, key = (arms.HUNG[shape][0][0], arms.HUNG[shape][1]) if shape in arms.HUNG else (arms.SHIELDS[shape]['front'], arms.S)
    c.map(36 - max(map(len, rows)) // 2, rig.GROUND + 2 - len(rows), rows, key)
    c.outline()
    return c


if __name__ == '__main__':
    with Unworn():
        bodies = {n: hung(n, *worn) for n, worn in hero.wardrobe().items() if n != 'night' and not n.startswith('plain')}
    sheets = {'stands': ({'body': bodies, 'head': {n: hat(n) for n in hero.HELMS}}, hero.WORN),
              # as arms.py has them, tone for tone: the game dyes them
              'stands_gear': ({'weapon': {n: upright(n) for n in arms.BLOWS}, 'shield': {n: leant(n) for n in arms.SHIELDS}, 'pair': {n: pair(n) for n in ('hands', 'feet')}}, None)}
    told = {'at': {}}  # the sheet and the row of each, then what is in it, column by column
    for sheet, (rows, colours) in sheets.items():
        wide = max(map(len, rows.values()))
        cels = [list(row.values()) + [Cel(rig.CELL, rig.CELL)] * (wide - len(row)) for row in rows.values()]
        for cel in sum(cels, []):
            cel.glow[:] = -1  # nothing shines of a stand
        grid(os.path.join(hero.HERE, sheet), cels, colours)
        told['at'].update({n: [sheet, j] for j, n in enumerate(rows)})
        told.update({n: list(row) for n, row in rows.items()})
    with open(os.path.join(hero.HERE, 'stands.json'), 'w') as f:
        f.write('{\n' + ',\n'.join('  %s: %s' % (json.dumps(k), json.dumps(v)) for k, v in told.items()) + '\n}\n')
