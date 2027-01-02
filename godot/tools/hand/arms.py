"""What the courier fights with, what they hold before them, and the lantern: a sheet a kind, on the rig's cells.

A weapon's sheet has it in hand in its own blows and on the back the rest of the time. The fist's four pixels are left
clear in it, so that the hand below shows, gloved or not. `behind` tells the columns where it passes behind everything.
"""
import math
import os
import rig
from kit import *

HERE = os.path.join(WORLD, 'hero')
BLOWS = {'sword': 'sword', 'axe': 'sword', 'hammer': 'sword', 'dagger': 'sword', 'bow': 'bow', 'staff': 'staff', 'wand': 'staff',
         'greatsword': 'sword', 'spear': 'sword', 'mace': 'sword', 'rapier': 'sword', 'scythe': 'staff', 'crossbow': 'bow'}
SHOT = ('bow', 'crossbow')
BEFORE = ('greatsword', 'spear', 'rapier')  # carried on the shoulder, in the hand or at the hip, and not across the back


# What is as long as they are strikes more on the slant: level, its cell cuts it down to a knife.
SLANT = {('front', 'sword', 1): 228, ('side', 'sword', 2): -38, ('back', 'sword', 2): 130, ('back', 'sword', 3): 138, ('side', 'slam', 2): -40, ('side', 'slam', 3): -46}


def swung(kind, act):
    """Whether it is in hand in that action: in its own blows, and what is swung in the leaping one too."""
    return act == BLOWS[kind] or (act == 'slam' and BLOWS[kind] == 'sword')


def way(angle):
    a = math.radians(angle)
    return math.cos(a), -math.sin(a)


def at(h, d, along, aside=0):
    """The point `along` a held thing from the fist `h`, and `aside` to the left of the way it points."""
    return round(h[0] + d[0] * along + d[1] * aside), round(h[1] + d[1] * along - d[0] * aside)


def rod(c, a, b, w, ramp, tone, light=1):
    """A straight thing: its upper edge catches the light."""
    m = rig.limb([a, b], w)
    top = m & ~move(m, 0, 1) if abs(a[0] - b[0]) >= abs(a[1] - b[1]) else m & ~move(m, 1, 0)
    c.fill(m, ramp, tone + light * top)


def blade(c, h, d, start, long, sheathed):
    """The steel, or, on their back, its scabbard with a metal throat and tip."""
    if sheathed:
        rod(c, at(h, d, start), at(h, d, long - 1), 2, 'timber', 1, 2)
        rod(c, at(h, d, start), at(h, d, start), 2, 'stone', 3)
        rod(c, at(h, d, long - 1), at(h, d, long - 1), 2, 'stone', 3)
    else:
        rod(c, at(h, d, start), at(h, d, long), 2, 'stone', 3, 2)
        c.dot(*at((h[0] + .5, h[1] + .5), d, long + 1.6), C('stone', 5))


def sword(c, h, d, lead, long, sheathed):
    blade(c, h, d, 3, long - sheathed, sheathed)
    a, b = at(h, d, 2, -3), at(h, d, 2, 3)
    c.line(*a, *b, C('gilt', 3))
    c.dot(*b, C('gilt', 2))
    rod(c, at(h, d, -1), at(h, d, 1), 2, 'timber', 2)
    rod(c, at(h, d, -2), at(h, d, -2), 2, 'gilt', 2)


def dagger(c, h, d, lead, long, sheathed):
    blade(c, h, d, 2, long, sheathed)
    c.line(*at(h, d, 2, -2), *at(h, d, 2, 2), C('gilt', 3))
    rod(c, at(h, d, -1), at(h, d, 1), 2, 'red', 0)
    rod(c, at(h, d, -2), at(h, d, -2), 2, 'stone', 4)


def axe(c, h, d, lead, long, _):
    rod(c, at(h, d, -4), at(h, d, long), 2, 'timber', 3)
    heel, belly, toe = at(h, d, long - 7, 5 * lead), at(h, d, long - 4, 6 * lead), at(h, d, long, 5 * lead)
    c.fill(poly(rig.CELL, rig.CELL, [at(h, d, long - 5, lead), heel, belly, toe, at(h, d, long - 2, lead)]), 'stone', 3)
    c.line(*heel, *belly, C('stone', 5))
    c.line(*belly, *toe, C('stone', 5))


def hammer(c, h, d, lead, long, _):
    rod(c, at(h, d, -4), at(h, d, long - 4), 2, 'timber', 3)
    m = poly(rig.CELL, rig.CELL, [at(h, d, long - 5, -5), at(h, d, long - 5, 5), at(h, d, long, 5), at(h, d, long, -5)])
    c.fill(m, 'stone', 3)
    c.shade(m & ~move(m, 0, 1), 1)
    c.shade(m & ~move(m, -1, 0), -1)
    c.line(*at(h, d, long - 5, -1), *at(h, d, long, -1), C('gilt', 2))


GEM = {'b': (C('blue', 3), C('blue', 4)), 'B': (C('blue', 4), C('flame', 4)), 'n': (C('blue', 2), C('blue', 3)), 't': C('timber', 2), 'T': C('timber', 4)}
STAR = {'y': (C('flame', 3), C('flame', 4)), 'Y': (C('flame', 4), C('flame', 4)), 'o': (C('flame', 2), C('flame', 3))}


def staff(c, h, d, lead, long, _):
    rod(c, at(h, d, -10), at(h, d, long), 2, 'timber', 3)
    x, y = at(h, d, long + 3)
    c.map(x - 2, y - 2, ['..bb..', 'T.Bbn.', 'TbBbnt', '.Tnnt.', '..Tt..'], GEM)


def wand(c, h, d, lead, long, _):
    c.line(*at(h, d, -1), *at(h, d, long + 1), C('timber', 2))  # thin and dark: as thick as a staff it read as an arm held up
    x, y = at(h, d, long + 3)
    c.map(x - 1, y - 2, ['.y..', 'yYYo', '.Yyo', '.o..'], STAR)


def spot(h, d, along, aside=0):
    """`at`, from the middle of the fist and not rounded: what a slanted form needs to keep its breadth."""
    return h[0] + .5 + d[0] * along + d[1] * aside, h[1] + .5 + d[1] * along - d[0] * aside


def forged(c, h, d, pts, ramp, tone, light=1, dark=1):
    """A form by its corners (along, aside): the edge that looks up and left takes the light, the other is in its own shade."""
    m = poly(rig.CELL, rig.CELL, [spot(h, d, *q) for q in pts])
    x, y = (round(v) for v in ((d[1], -d[0]) if d[1] - d[0] < 0 else (-d[1], d[0])))
    c.fill(m, ramp, tone + light * (m & ~move(m, -x, -y)).astype(int) - dark * (m & ~move(m, x, y) & move(m, -x, -y)).astype(int))


def tail(h, d, most, low=rig.CELL - 5):
    """How far behind the fist a long haft can go, keep off the edge of its cell and above the row `low`."""
    return next(n for n in range(most, 1, -1) if all(3 <= v <= rig.CELL - 5 for v in at(h, d, -n)) and at(h, d, -n)[1] <= low)


def greatsword(c, h, d, lead, long, _):
    rod(c, at(h, d, -tail(h, d, 5)), at(h, d, 1), 2, 'timber', 2)
    rod(c, at(h, d, -tail(h, d, 6)), at(h, d, -tail(h, d, 6)), 2, 'gilt', 3)
    forged(c, h, d, [(3, -1.9), (3, 1.9), (long - 3, 1.6), (long + .6, 0), (long - 3, -1.6)], 'stone', 3, 2)
    c.line(*at(h, d, 5), *at(h, d, long * .62), C('stone', 2))
    forged(c, h, d, [(2, -4.6), (2, 4.6), (3, 4.6), (3, -4.6)], 'gilt', 3)


def spear(c, h, d, lead, long, rests):
    # Planted, its foot is on the ground with theirs; carried, well off it; and no shaft across their face as they strike.
    back = tail(h, d, 12, 39 if abs(d[0]) < .1 else 37) if rests else tail(h, d, 7)
    rod(c, at(h, d, -back), at(h, d, long - 6), 2, 'timber', 3)
    x, y = at(h, d, long - 9)  # its tassel, which hangs however the shaft is held
    c.map(x - 1, y, ['rRRx', '.rRx', '.r.x'], S)
    rod(c, at(h, d, long - 8), at(h, d, long - 7), 2, 'gilt', 3)
    forged(c, h, d, [(long - 7, -.6), (long - 4.4, -2.3), (long, 0), (long - 4.4, 2.3), (long - 7, .6)], 'stone', 4)


def mace(c, h, d, lead, long, _):
    rod(c, at(h, d, -3), at(h, d, long - 3), 2, 'timber', 2)
    rod(c, at(h, d, -4), at(h, d, -4), 2, 'gilt', 2)
    yy, xx = np.mgrid[0:rig.CELL, 0:rig.CELL]
    x, y, lit = xx - h[0] - .5, yy - h[1] - .5, 1 if d[1] < d[0] else -1
    on, by = x * d[0] + y * d[1] - long, (x * d[1] - y * d[0]) * lit
    m = (on > -4) & (np.abs(by) <= np.interp(on, [-4, -2.5, -.6, .8, 2, 4.3], [1, 2.6, 4.5, 4.3, 1.8, 0]))
    c.fill(m, 'stone', np.select([(np.abs(by) > 1.2) & (np.abs(by) < 2.2) & (on < 1.4), by < -2, np.abs(by) <= 1.2], [1, 2, 4], 5))  # its flanges, and the dark between them
    rod(c, at(h, d, long - 4), at(h, d, long - 4), 2, 'gilt', 3)


def rapier(c, h, d, lead, long, sheathed):
    c.line(*at(h, d, 3), *at(h, d, long), C('stone', 5))
    c.line(*at(h, d, 3), *at(h, d, 6), C('stone', 3))
    for a, b in ((2, 3.4), (2, -2.6)):  # the hilt: a bar across, and the basket round the knuckles
        c.line(*at(h, d, 2), *at(h, d, a, b * lead), C('gilt', 3))
    hoop = [(2, 3.4), (0, 3.8), (-2, 2.6), (-3, 0)]
    for a, b in zip(hoop, hoop[1:]):
        c.line(*at(h, d, a[0], a[1] * lead), *at(h, d, b[0], b[1] * lead), C('gilt', 3 - (a[0] < 1)))
    rod(c, at(h, d, -3), at(h, d, -3), 2, 'gilt', 2)
    rod(c, at(h, d, -1), at(h, d, 1), 2, 'red', 0)


def scythe(c, h, d, lead, long, _):
    rod(c, at(h, d, -tail(h, d, 11)), at(h, d, long), 2, 'timber', 3)
    rod(c, at(h, d, 5), at(h, d, 5, -2 * lead), 2, 'timber', 2)
    k = lead * min(1, .55 + long / 40)
    forged(c, h, d, [(long - 2.4, 0), (long + 1.6, -.6 * k), (long + 2.6, 4 * k), (long + 1.4, 8.4 * k), (long - 2, 11.6 * k), (long - 5.4, 13.4 * k), (long - 3.4, 10 * k),
                     (long - 1.4, 7 * k), (long - 1, 3.6 * k)], 'stone', 4, 1, 2)
    rod(c, at(h, d, long - 2), at(h, d, long - 1), 2, 'gilt', 2)


KINDS = {'sword': (sword, 14), 'axe': (axe, 13), 'hammer': (hammer, 13), 'dagger': (dagger, 7), 'staff': (staff, 11), 'wand': (wand, 6),
         'greatsword': (greatsword, 24), 'spear': (spear, 25), 'mace': (mace, 12), 'rapier': (rapier, 20), 'scythe': (scythe, 21)}


def inside(c):
    return not (c.a[0].any() or c.a[-1].any() or c.a[:, 0].any() or c.a[:, -1].any())


def held(kind, h, angle, lead, sheathed=False):
    """A weapon from the fist `h`, outlined. One that comes at us is seen shorter: none leaves the cell."""
    draw, long = KINDS[kind]
    while True:
        c = Cel(rig.CELL, rig.CELL)
        draw(c, h, way(angle), lead, long, sheathed)
        c.softly()
        if inside(c):
            return c
        long -= 1
        assert long > 2, '%s does not fit in its cell at %s, %d' % (kind, h, angle)


def bow(c, p):
    """Its belly away from the archer, the string drawn to the main hand; level when they shoot towards us or away. Its limbs
    close as it is drawn and spring open as it is let go, the string with them; the arrow leaves then."""
    (ox, oy), (mx, my) = p['off_hand'], p['hand']
    drawn = p['frame'] in (1, 2)
    give = (0, 1, 2, -1)[p['frame']]  # how far the limbs' ends come to the archer
    if p['facing'] == 'side':
        x, high = ox - 3 - give, 9 - (give == 2)
        arc = [(x, oy - high), (ox, oy - 7), (ox + 1, oy - 3), (ox + 1, oy + 3), (ox, oy + 7), (x, oy + high)]
        string = [(x, oy - high), (mx + 2, my + 1) if drawn else (x + (give < 0), oy), (x, oy + high + 1)]
        arrow = ((mx + 2, my), (mx + 17, my))
    elif p['facing'] == 'front':
        y = oy + 1
        w, end = 9 - (give == 2), y - 4 - max(give, 0)
        arc = [(23 - w, end), (16, y - 2), (21, y), (25, y), (30, y - 2), (23 + w, end)]
        string = [(23 - w, end), (23, my + 1 if drawn else end + (give < 0)), (24 + w, end)]
        arrow = ((23, my + 2), (23, my + 14))
    else:  # beyond their head, a limb on each side of it
        y = p['chin'][1] - 13 + 3 * (p['frame'] == 0)
        w, end = 12 - max(give, 0), y + 7 + max(give, 0)
        arc = [(23 - w, end), (13, y + 3), (18, y), (28, y), (33, y + 3), (23 + w, end)]
        string = [(23 - w, end), (23, y + 12 if drawn else end), (24 + w, end)]
        arrow = ((23, y + 6), (23, y - 9 + 3 * give))
    for a, b in zip(string, string[1:]):
        c.line(*a, *b, C('plaster', 4))
    m = rig.limb(arc, 2)
    c.fill(m, 'timber', 3 + (m & ~move(m, 1, 0) & ~move(m, 0, 1)).astype(int))
    if drawn:
        c.line(*arrow[0], *arrow[1], C('timber', 5))
        (x0, y0), (x, y) = arrow
        dx, dy = (1, 0) if x > x0 else (0, 1 if y > y0 else -1)
        for q in ((x, y), (x - dx + dy, y - dy + dx), (x - dx - dy, y - dy - dx)):
            c.dot(*q, C('stone', 5))


def crossbow(c, p):
    """Its stock against their shoulder, its limbs laid flat across the end of it, so that from the side they are seen short. The
    string is spanned to the nut under the main hand, and gone home as the bolt leaves."""
    (x, y), drawn, give = p['off_hand'], p['frame'] in (1, 2), (0, 1, 2, -1)[p['frame']]
    if p['facing'] == 'side':
        stock, nut, bolt = [(x - 17, y + 2), (x - 10, y + 1), (x + 4, y)], (x - 5, y), ((x - 4, y - 1), (x + 9, y - 1))
        arc = [(x - give, y - 7), (x + 3, y - 4), (x + 4, y), (x + 3, y + 4), (x - give, y + 7)]
    elif p['facing'] == 'front':
        stock, nut, bolt = [(23, y - 5), (23, y + 5)], (24, y - 2), ((23, y), (23, y + 11))
        arc = [(14 + max(give, 0), y + 2 - give), (18, y + 5), (23, y + 6), (28, y + 5), (32 - max(give, 0), y + 2 - give)]
    else:
        y = p['chin'][1] - 14 + 2 * (p['frame'] == 0)
        stock, nut, bolt = [(23, y), (23, y + 12)], (24, y + 9), ((23, y + 2), (23, y - 4))
        arc = [(12 + max(give, 0), y + 6 + give), (17, y + 2), (23, y), (29, y + 2), (34 - max(give, 0), y + 6 + give)]
    for end, side in ((arc[0], 0), (arc[-1], 1)):
        c.line(end[0] + side, end[1] + side, *(nut if drawn else (arc[0 if side else -1][0] + 1 - side, arc[0 if side else -1][1] + 1 - side)), C('plaster', 4))
    lay_stock(c, stock, arc)
    if drawn:
        c.line(*bolt[0], *bolt[1], C('timber', 5))
        c.dot(*bolt[1], C('stone', 5))


def lay_stock(c, stock, arc):
    m = rig.limb(stock, 2)
    c.fill(m, 'timber', 2 + (m & ~move(m, 0, 1)).astype(int))
    m = rig.limb(arc, 2)
    c.fill(m, 'stone', 3 + (m & ~move(m, 1, 0) & ~move(m, 0, 1)).astype(int) * 2)


SLUNG = {'front': ((25, 33), 140), 'side': ((17, 36), 113), 'back': ((17, 36), 44), 'quarter': ((24, 35), 134), 'away': ((17, 36), 54)}


def slung_crossbow(c, p):
    """Across the back, its limbs over the shoulder."""
    (x, y), angle = SLUNG[p['facing']]
    h, d = (x + p['lean'], y + p['top'] - 26), way(angle)
    wide = 5 if p['facing'] == 'side' else 8
    arc = [at(h, d, 14, -wide), at(h, d, 18, -wide * .55), at(h, d, 19), at(h, d, 18, wide * .55), at(h, d, 14, wide)]
    c.line(*arc[0], *arc[-1], C('plaster', 4))
    lay_stock(c, [at(h, d, 0), at(h, d, 19)], arc)


def at_rest(kind, p):
    """(fist, angle) of those that are carried before them: a greatsword on the shoulder, a spear planted by them as they stand and
    on the shoulder as they go, a rapier at the hip."""
    f, x, y = p['facing'], p['lean'], min(p['top'] - 26, 1)
    if kind == 'rapier':
        return {'side': ((29 + x, 33 + y), 201), 'front': ((27 + x, 32 + y), 322), 'back': ((19 + x, 32 + y), 218),
                'quarter': ((29 + x, 33 + y), 204), 'away': ((21 + x, 32 + y), 212)}[f]
    if kind == 'spear' and p['action'] == 'idle' and f != 'side':  # from the side it would stand before their face
        return p['hand'], 88 if f in ('back', 'away') else 92
    lean = 6 if kind == 'spear' else 0  # steeper: it is the longer one
    return {'side': ((23 + x, 34 + y), 133 - 2 * lean), 'front': ((17 + x, 34 + y), 110 - lean), 'back': ((29 + x, 34 + y), 70 + lean),
            'quarter': ((19 + x, 34 + y), 122 - 2 * lean), 'away': ((27 + x, 33 + y), 62 + lean)}[f]


def on_back(kind, p):
    """Where a weapon rides when it isn't in hand: (fist, angle), as if somebody held it there."""
    if kind in BEFORE:
        return at_rest(kind, p)
    f, y = p['facing'], min(p['top'] - 26, 1)  # crouched, its foot keeps out of the ground
    x = p['lean']
    if kind == 'wand':  # its star over their shoulder, where a mage is told by it
        return {'side': ((14 + x, 27 + y), 112), 'front': ((17 + x, 24 + y), 122), 'back': ((29 + x, 24 + y), 58),
                'quarter': ((15 + x, 26 + y), 118), 'away': ((27 + x, 25 + y), 68)}[f]
    if kind == 'dagger':  # hilt up as a sword's, and shorter
        return {'side': ((14 + x, 23 + y), 287), 'front': ((13 + x, 22 + y), 303), 'back': ((33 + x, 22 + y), 237),
                'quarter': ((13 + x, 23 + y), 295), 'away': ((31 + x, 21 + y), 230)}[f]
    up = kind in ('axe', 'hammer', 'staff', 'mace', 'scythe')  # carried head up; a sword hilt up
    if f == 'side':
        return ((18 + x, 28 + y), 108) if up else ((14 + x, 22 + y), 287)
    if f == 'front':
        return ((21 + x, 27 + y), 128) if up else ((13 + x, 21 + y), 303)
    if f == 'quarter':
        return ((19 + x, 28 + y), 118) if up else ((13 + x, 22 + y), 295)
    if f == 'away':
        return ((23 + x, 27 + y), 62) if up else ((31 + x, 20 + y), 230)
    return ((25 + x, 27 + y), 52) if up else ((33 + x, 21 + y), 237)


def slung(p):
    """A bow across the back."""
    y, x = p['top'] - 26, p['lean']
    pts = {'front': [(14, 17), (13, 23), (17, 30), (24, 35), (31, 35)], 'side': [(15, 18), (12, 23), (12, 29), (15, 34)],
           'back': [(33, 17), (34, 23), (30, 30), (23, 35), (16, 35)],
           'quarter': [(14, 17), (12, 23), (14, 30), (19, 35), (24, 36)], 'away': [(31, 17), (31, 23), (27, 30), (21, 34), (15, 35)]}[p['facing']]
    return [(a + x, b + y) for a, b in pts]


def inward(facing, angle):
    """The side of its haft a scythe's blade is on: over their head, or before them from the side."""
    return (1 if math.sin(math.radians(angle)) > 0 else -1) * (1 if facing in ('back', 'away') else -1)


def weapon(kind, facing, column):
    p = rig.pose(facing, column)
    act, frame = p['action'], p['frame']
    if act == 'roll' and frame in (1, 2):  # they are rolled up over it
        return Cel(rig.CELL, rig.CELL)
    lead = 1 if facing in ('front', 'quarter') else -1
    if act == 'death' and frame > 0:  # it has slipped from their hand, and lies before them
        (x, y), angle = {1: ((33, 38), 195), 2: ((33, 41), 182), 3: ((33, 42), 180)}[frame]
        if kind not in SHOT:
            return held(kind, (x, y - 3 * (kind in ('hammer', 'mace', 'scythe', 'greatsword', 'rapier'))), angle, -1)
        pts = [(14, y - 2), (18, y), (28, y), (32, y - 2)]
        if kind == 'crossbow':
            c = Cel(rig.CELL, rig.CELL)
            lay_stock(c, [(12, y), (30, y)], [(26, y - 5), (29, y - 3), (30, y), (29, y + 1)])
            c.softly()
            return c
    elif swung(kind, act):
        if kind in SHOT:
            c = Cel(rig.CELL, rig.CELL)
            (bow if kind == 'bow' else crossbow)(c, p)
            c.softly()
        else:
            angle = SLANT.get((facing, act, frame), p['angle']) if kind in ('greatsword', 'spear') else p['angle']
            c = held(kind, p['hand'], angle, lead if kind != 'scythe' else inward(facing, angle))
        for x, y in (p['hand'], p['off_hand']) if kind in SHOT else (p['hand'],):
            c.c[y:y + 2, x:x + 2] = c.glow[y:y + 2, x:x + 2] = -1
        return c
    elif kind not in SHOT:
        h, angle = on_back(kind, p)
        c = held(kind, h, angle, lead if kind != 'scythe' else inward(facing, angle), True)
        if kind == 'spear' and act == 'idle' and facing != 'side':
            c.c[h[1]:h[1] + 2, h[0]:h[0] + 2] = -1
        return rig.turned(c, p)
    elif kind == 'crossbow':
        c = Cel(rig.CELL, rig.CELL)
        slung_crossbow(c, p)
        c.softly()
        return rig.turned(c, p)
    else:
        pts = slung(p)
    c = Cel(rig.CELL, rig.CELL)
    c.line(*pts[0], *pts[-1], C('plaster', 4))
    m = rig.limb(pts, 2)
    c.fill(m, 'timber', 3 + (m & ~move(m, 1, 0)).astype(int))
    c.softly()
    return rig.turned(c, p)


def behind(kind, facing):
    """The columns where the weapon is drawn before all the rest."""
    out = []
    for i in range(rig.COLUMNS):
        act, frame = rig.action(i)
        if (act == 'death' and frame > 0) or not rig.drawn(facing, i):
            continue
        if swung(kind, act):
            if facing == 'back' or (act in ('sword', 'slam') and frame == 0 and facing == 'side'):
                out.append(i)
        elif facing in ('side', 'quarter') and kind == 'rapier' or facing not in ('back', 'away') and kind not in BEFORE:
            out.append(i)
    return out


# --- shields: the front, the edge seen from the side, the inside -------------------------------------------------------
S = {'l': C('stone', 5), 's': C('stone', 4), 'm': C('stone', 3), 'd': C('stone', 2), 'D': C('stone', 1),
     'u': C('moss', 4), 'U': C('moss', 3), 'v': C('moss', 2),
     'p': C('plaster', 5), 'P': C('plaster', 4), 'h': C('plaster', 2), 'H': C('plaster', 1), 'r': C('red', 2), 'x': C('red', 1), 'R': C('red', 3),  # the book's crest: a sealed letter, or its wax
     'k': C('jet', 0), 'y': (C('flame', 2), C('flame', 3)), 'Y': (C('flame', 3), C('flame', 4)), 'o': (C('flame', 1), C('flame', 1)),  # fire behind iron
     'g': C('gilt', 3), 'G': C('gilt', 4), 'n': C('gilt', 2), '1': C('timber', 1), '2': C('timber', 2), '3': C('timber', 3), '4': C('timber', 4),
     'w': C('khaki', 4), 'W': C('khaki', 3), 'z': C('khaki', 1), 'e': C('umber', 4), 'f': C('umber', 3), 'E': C('umber', 1),  # reeds, and the hoop they are bound on
     'b': (C('blue', 3), C('blue', 4)), 'B': (C('blue', 4), C('plaster', 5)), 'q': (C('blue', 2), C('blue', 3))}
SHIELDS = {
    'buckler': {
        'front': ['..lsss..', '.lsmmmd.', 'lsmmmmmd', 'ssmrxmmd', 'ssmxxmmd', 'smmmmmdd', '.smmmdd.', '..dddD..'],
        'side': ['.ls.', 'lsmd', 'lsmd', 'srxd', 'smxd', 'smmd', 'smdd', '.dd.'],
        'back': ['..1222..', '.123321.', '12333321', '1gggggg1', '12333321', '12333321', '.123321.', '..1111..']},
    'reed': {  # the hero's own, woven: as icons_shields.py has it in the pack
        'front': ['..effE..', '.ewwwWE.', 'eWWWwWzE', 'fzzzwWzE', 'fwWzwwwE', 'fwWzWWWE', '.EWzzzE.', '..EEEE..'],
        'side': ['.ef.', 'ewzE', 'eWzE', 'fzwE', 'fwWE', 'fWzE', 'fzWE', '.EE.'],
        'back': ['..Efff..', '.EWWzWf.', 'EzzzWzWf', 'E222222f', 'EWzWzzzf', 'EWzWWWWf', '.EzWzzE.', '..EEEE..']},
    'kite': {
        'front': ['lssssssd', 'lsmmmmmd', 'ssmmmmmd', 'ssppppmd', 'ssPrrPmd', 'ssPPPhmd', 'ssmmmmdd', '.smmmmd.', '.ssmmdd.', '..smmd..', '...dd...'],
        'side': ['lssd', 'lsmd', 'lsmd', 'sppd', 'sPrd', 'sPPd', 'ssmd', 'ssmd', '.smd', '.sdd', '..d.'],
        'back': ['12222221', '12333321', '12333321', '1gggggg1', '12333321', '12333321', '12333321', '.123321.', '.123321.', '..1221..', '...11...']},
    'tower': {
        'front': ['.lssssss.', 'lssmmmmmd', 'lssssssdd', 'ssmmmmmmd', 'ssmmmmmmd', 'ssppppmmd', 'ssPrrPmmd', 'ssPPPhmmd', 'smmmmmmdd', 'ssssssddd', 'smmmmmddd', 'smmmmdddD', '.ddddddD.'],
        'side': ['.lss.', 'lsmmd', 'lssdd', 'lsmmd', 'ssmmd', 'spppd', 'sPrPd', 'sPPhd', 'smmmd', 'sssdd', 'smmdd', 'smddD', '.ddD.'],
        'back': ['.1222221.', '122333321', '123333321', '123333321', '1ggggggg1', '123333321', '123333321', '123333321', '1ggggggg1', '123333321', '123333321', '122333321', '.1111111.']},
    'round': {  # planks in an iron hoop, a boss on them
        'front': ['...lsssm...', '..l14313m..', '.l3143132d.', 'l431431322d', 'l431lsm322d', 's431smd322d', 's331mdD322d', 's331431322d', '.m3143122d.', '..m13213d..', '...mdddD...'],
        'side': ['.lsd.', 'l431d', 'l431d', 'l431d', 's4lsm', 's3smd', 's3mdd', 'm321d', 'm321d', 'm321d', '.ddD.'],
        'back': ['...12221...', '..1323321..', '.123323321.', '12332332331', '12332332331', '1ggggggggg1', '12332332331', '12332332331', '.123323321.', '..1323321..', '...11111...']},
    'heater': {  # a knight's: its field takes its item's colour, its chief is painted
        'front': ['lssssssss', 'lRRrrrrrd', 'lRrrrrrxd', 'lrrrrrxxd', 'lGgggggnd', 'lsmmmmmmd', 'lsmmmmmdd', 'ssmmmmmdd', 'ssmmmmmdd', '.smmmmdd.', '.ssmmmdd.', '..smmdd..', '...sdd...', '....d....'],
        'side': ['lsss', 'lRrd', 'lrrd', 'lrxd', 'lggd', 'lsmd', 'lsmd', 'ssmd', 'ssmd', 'ssmd', '.smd', '.smd', '.sdd', '..d.'],
        'back': ['122222221', '123333321', '123333321', '123333321', '1ggggggg1', '123333321', '123333321', '1ggggggg1', '123333321', '.1233321.', '.1233321.', '..12321..', '...121...', '....1....']},
    'tome': {  # held open: two pages, what is written on them, the boards under them and a red ribbon
        'front': ['..ppp.ppp..', 'mpPPPhPPPPd', 'mPPPPHPPPPd', 'mPhhPHPhhhd', 'mPPPPHPPPPd', 'mPhhhHPhhPd', 'mPPPPHPPPPd', 'mhHHhHhHHhd', 'mmmddDdmddd', '.dd..r..dd.', '.....x.....'],
        'side': ['.ppp.', 'mPPPp', 'mPPPP', 'mPhhP', 'mPPPP', 'mPhhP', 'mPPPP', 'mhHhh', 'mmddd', '..r..', '..x..'],
        'back': ['.pppp.pppp.', 'mmmmmDmmddd', 'mssmmDmmmdd', 'msmmmDmmmdd', 'msmmmDmmmdd', 'msmmmDmmmdd', 'mmmmmDmmddd', 'mmmmdDmdddd', '.ddd...ddd.']},
    'door': {  # a furnace's: two slits with the fire behind them, a latch
        'front': ['lssssssmm', 'lsmmmmmmd', 'lkkkkkkkd', 'skYyyyokd', 'skkkkkkkd', 'smmmmmmmd', 'skkkkkkkd', 'skyYyyokd', 'skkkkkkkd', 'smmmmmddd', 'smmGgkddd', 'smmmmdddD', 'dddddddDD'],
        'side': ['lssmm', 'lsmmd', 'lkkkd', 'skYod', 'skkkd', 'smmmd', 'skkkd', 'skyod', 'skkkd', 'smmdd', 'smGkd', 'smddD', 'dddDD'],
        'back': ['mmmmmmmmd', 'mddddddDd', 'mdgdddgDd', 'mddddddDd', 'mddddddDd', 'mdnnnnnDd', 'mddddddDd', 'mddddddDd', 'mddddddDd', 'mdgdddgDd', 'mddddddDd', 'mdDDDDDDd', 'ddddddddD']},
    'mantle': {  # moss and scale, thrown over the arm
        'front': ['..uUuUu..', '.uUvuUvu.', 'lUvsUvsmv', 'lssmsmmmd', 'lsmdsmmdd', 'lsmssmdsd', 'lsmdsmmdd', 'ssmssmdsD', 'smmdmmddD', 'smdDmmdD.', 'sm.Dmd.D.', '.d..d....'],
        'side': ['.uUu..', 'uUvUu.', 'lUsvsv', 'lsmsmd', 'lsdsmd', 'lsmdmd', 'smmdmd', 'smdsmD', 'smdDmD', 'sm.DdD', '.d..D.'],
        'back': ['..uUuUu..', '.uUvuUvu.', 'lUvsUvsmv', 'lssmsmmmd', 'lsmdsmmdd', 'lsmssmdsd', 'lsmdsmmdd', 'ssmssmdsD', 'smmdmmddD', 'smdDmmdD.', 'sm.Dmd.D.', '.d..d....']},
    'orb': {
        'front': ['..bb..', '.BBbq.', 'BBbbbq', 'bbbbqq', '.bbqq.', '..qq..'], 'side': ['..bb..', '.BBbq.', 'BBbbbq', 'bbbbqq', '.bbqq.', '..qq..'],
        'back': ['..bb..', '.BBbq.', 'BBbbbq', 'bbbbqq', '.bbqq.', '..qq..']},
}


# Half turned: its face from before, the crest gone to its far side, and its inside from behind.
HALF = {
    'round': ['..lssm..', '.l1431d.', 'l314312d', 'l431432d', 'l43lsm2d', 's43smd2d', 's33mdD2d', 's331432d', 'm313122d', '.m1321d.', '..mddD..'],
    'heater': ['lssssss', 'lRrrrrd', 'lRrrrxd', 'lrrrxxd', 'lGgggnd', 'lsmmmmd', 'lsmmmdd', 'ssmmmdd', 'ssmmmdd', '.smmmd.', '.ssmdd.', '..smd..', '..sdd..', '...d...'],
    'tome': ['..pp.pp.', 'mpPPhPPd', 'mPPPHPPd', 'mPhhHhhd', 'mPPPHPPd', 'mPhhHhPd', 'mPPPHPPd', 'mhHhHHhd', 'mmmdDddd', '.dd.r.d.', '....x...'],
    'reed': ['..eff.', '.ewWzE', 'eWWwzE', 'fzzwzE', 'fwWzwE', 'fwzWWE', '.EWzE.', '..EEE.'],
    'buckler': ['..lss.', '.lsmmd', 'lsmmmd', 'ssmrxd', 'ssmxxd', 'smmmdd', '.smmd.', '..ddD.'],
    'kite': ['lssssd', 'lsmmmd', 'ssmmmd', 'sspppd', 'ssPrrd', 'ssPPhd', 'ssmmdd', '.smmmd', '.ssmdd', '..smd.', '...d..'],
    'tower': ['.lssss.', 'lssmmmd', 'lssssdd', 'ssmmmmd', 'ssmmmmd', 'ssspppd', 'sssPrPd', 'sssPPhd', 'smmmmdd', 'ssssddd', 'smmmddd', 'smmmddD', '.ddddD.'],
    'door': ['lssssmm', 'lsmmmmd', 'lkkkkkd', 'skYyyod', 'skkkkkd', 'smmmmmd', 'skkkkkd', 'skyYyod', 'skkkkkd', 'smmmddd', 'smGgkdd', 'smmmddD', 'ddddDDD'],
    'mantle': ['.uUuUu.', 'uUvuUvu', 'lUvUsvv', 'lssmsmd', 'lsmdsmd', 'lsmsmdd', 'lsmdsmd', 'ssmsmdD', 'smmdmdD', 'smdDmdD', 'sm.Dmd.', '.d..d..'],
    'orb': SHIELDS['orb']['front'],
}
for _shape, _rows in SHIELDS.items():
    _w = max(map(len, _rows['back']))
    _rows.update(quarter=HALF[_shape], away=_rows['back'] if _shape == 'orb' else [r[:1] + r[2:_w // 2] + r[_w // 2 + 1:] for r in _rows['back']])
SHIELDS.update(lamp={}, jar={})  # hung from the fist (HUNG)


def shield(shape, facing, column):
    """On the off hand; put away while a bow or the ground takes both hands (a staff too, and a wand not: HeroArt); it lies by them when they fall."""
    p = rig.pose(facing, column)
    c = Cel(rig.CELL, rig.CELL)
    if p['action'] == 'bow' or (p['action'] == 'roll' and p['frame'] < 3):
        return c
    fallen = p['action'] == 'death' and p['frame'] > 0
    if shape in HUNG:
        x, y = p['off_hand']
        if p['action'] in ('slam', 'staff'):
            x, y = p['off_shoulder'][0], p['off_shoulder'][1] + 5
        if facing == 'side' and p['action'] in ('idle', 'walk', 'staff'):
            x = max(x, p['off_shoulder'][0] + 7)
        rows, k = HUNG[shape]
        c.map(*((4, 35) if fallen else (x - 4, min(y, rig.GROUND - 9))), rows[column % 3], k)
        return c
    rows = SHIELDS[shape]['front' if fallen else facing]
    w, h = max(map(len, rows)), len(rows)
    if fallen:
        x, y = 8, 43 - h + h // 2
    else:
        x, y = p['off_hand']
        if p['action'] in ('slam', 'staff'):  # the hand is on the hilt, or up in the spell: it hangs on the arm
            x, y = p['off_shoulder'][0] + (facing == 'front'), p['off_shoulder'][1] + 5
        if p['action'] in ('idle', 'walk', 'staff') and facing == 'side':  # held before them: at the arm's end it was lost behind their body
            x = max(x, p['off_shoulder'][0] + 4)
        if facing == 'quarter':
            x = max(x, p['off_shoulder'][0] + 2)
        if facing == 'away':
            x = min(x, p['off_shoulder'][0] - 1)
        x += {'front': 2, 'side': 3, 'back': -1, 'quarter': 2, 'away': -1}[facing]
        if shape == 'tome':  # held up to be read, never before their face
            y = max(y - 3, p['off_shoulder'][1] + 5)
        if shape == 'orb':
            x, y = x + {'front': 4, 'side': 5, 'back': -4, 'quarter': 4, 'away': -4}[facing], y - 9 + int(round(math.sin(column * math.pi / 2)))
    if p['action'] in ('roll', 'reach'):  # crouched, it stands on the ground
        y = min(y, rig.GROUND - 2 - h + h // 2)
    c.map(x - w // 2, max(2, y + 1 - h // 2), rows, S)
    c.softly()
    return c


LANTERN = [  # the ring at the top hangs from the belt; the flame leans, stands, leans
    ['...kk...', '..kttk..', '.kttTTk.', '.kYyokk.', '.kFYyok.', '.kYyyok.', '.kssjjk.', '..kkkk..'],
    ['...kk...', '..kttk..', '.kttTTk.', '.kyYokk.', '.kyFYok.', '.kYYyok.', '.kssjjk.', '..kkkk..'],
    ['...kk...', '..kttk..', '.kttTTk.', '.koyYkk.', '.kyYFok.', '.kyYYok.', '.kssjjk.', '..kkkk..'],
]
TIN = {'k': INK, 't': C('stone', 5), 'T': C('stone', 3), 's': C('stone', 4), 'j': C('stone', 2),
       'o': (C('flame', 1), C('flame', 2)), 'y': (C('flame', 2), C('flame', 3)), 'Y': (C('flame', 3), C('flame', 4)), 'F': (C('flame', 4), C('flame', 4))}

GRAVE = {'k': INK, 't': C('blackiron', 4), 'T': C('blackiron', 2), 's': C('blackiron', 3), 'j': C('blackiron', 1),
         'o': (C('wraith', 1), C('wraith', 2)), 'y': (C('wraith', 2), C('wraith', 3)), 'Y': (C('wraith', 3), C('wraith', 4)), 'F': (C('wraith', 4), C('wraith', 4))}

JAR = [  # a pickling jar by a loop of string, cloth over its mouth; what is in it goes round
    ['...jj...', '.kwwWWk.', '.kWWvvk.', 'kGg..hHk', 'kg.oo.hk', 'koYFo.hk', 'k.oYo.hk', 'k..o..Hk', '.kkkkkk.'],
    ['...jj...', '.kwwWWk.', '.kWWvvk.', 'kGgo.hHk', 'kgoYo.hk', 'k.oFYohk', 'k..oo.hk', 'k.....Hk', '.kkkkkk.'],
    ['...jj...', '.kwwWWk.', '.kWWvvk.', 'kGg..hHk', 'kg..oohk', 'k.oYFohk', 'k.oYYohk', 'k..o..Hk', '.kkkkkk.'],
]
JAR = [[row.replace('.', '_') if row[0] == 'k' else row for row in rows] for rows in JAR]
WISP = {'k': INK, 'j': C('khaki', 4), 'w': C('linen', 4), 'W': C('linen', 3), 'v': C('linen', 2), 'G': C('water', 5), 'g': C('water', 4), 'h': C('water', 3), 'H': C('water', 2),
        '_': (C('bog', 1), C('gel', 1)), 'o': (C('gel', 3), C('gel', 3)), 'Y': (C('gel', 4), C('gel', 4)), 'F': (C('gel', 5), C('gel', 5))}
HUNG = {'lamp': (LANTERN, GRAVE), 'jar': (JAR, WISP)}  # the belt's lantern in black iron, by its ring; a wisp


def lantern():
    out = []
    for rows in LANTERN:
        c = Cel(10, 10)
        c.map(1, 1, rows, TIN)
        out.append(c)
    return [out]


def layer(draw):
    """A sheet's rows: `draw(facing, column)`, none of them cut by its cell."""
    rows = [[draw(f, i) if rig.drawn(f, i) else Cel(rig.CELL, rig.CELL) for i in range(rig.COLUMNS)] for f in rig.EIGHT]
    for f, row in zip(rig.EIGHT, rows):
        for i, c in enumerate(row):
            assert inside(c), '%s, column %d: it touches the edge of its cell' % (f, i)
    return rows


def draw_all(folder=HERE):
    for kind in BLOWS:
        grid(os.path.join(folder, 'weapon_' + kind), layer(lambda f, i: weapon(kind, f, i)))
    for shape in SHIELDS:
        grid(os.path.join(folder, 'shield_' + shape), layer(lambda f, i: shield(shape, f, i)))
    grid(os.path.join(folder, 'lantern'), lantern())
