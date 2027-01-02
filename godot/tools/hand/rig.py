"""The body everyone in the game shares: one set of poses, three facings, drawn from a short description.
The hero alone walks and stands in two more, the ways between: `quarter` (down and right) and `away` (up and right).

    import rig
    MAREN = dict(build='bent', skin='skin', clothes=dict(top=('lilac', 2), sleeves='long', skirt='robe'),
                 head={'front': (ROWS, KEY), 'side': (ROWS, KEY), 'back': (ROWS, KEY)})
    rig.grid(path, rig.sheet(MAREN, ('idle', 'walk', 'give')))

A cell is 48 x 48, the ground line y = 40, the body's middle between columns 23 and 24. Rows: front, side (to the right;
the game mirrors it), back. Columns: TABLE. The main hand (the right one) is on the left of the picture from the front,
nearest to us from the side, on the right from the back.

`pose(facing, column, build)` tells where everything is: 'chin' [x, y] (the column left of the middle, the chin's lowest
row), 'hand' and 'off_hand' [x, y] (the upper left pixel of a fist of 2 x 2), 'angle' (where what is held points: 0 right,
90 up). A head is a string map whose chin is the middle of its last row, unless its third value says [x, y] where.
"""
import json
import math
import os
from kit import *

CELL, GROUND = 48, 40
BOOTS = ('boot', 3) if 'boot' in RAMP else ('timber', 3)
FACINGS = ('front', 'side', 'back')
EIGHT = FACINGS + ('quarter', 'away')
TABLE, COLUMNS = {}, 0
for _name, _n, _fps, _loop in (('idle', 4, 4, True), ('walk', 6, 10, True), ('give', 2, 6, False), ('sword', 5, 14, False),
                               ('bow', 4, 10, False), ('staff', 4, 10, False), ('drink', 2, 5, False),
                               ('hurt', 2, 10, False), ('death', 4, 7, False), ('slam', 5, 14, False), ('roll', 4, 20, False), ('reach', 2, 6, False),
                               ('throw', 4, 10, False), ('ride', 7, 8, True)):
    TABLE[_name] = {'at': COLUMNS, 'frames': _n, 'fps': _fps, 'loop': _loop}
    COLUMNS += _n

# rows of leg and of chest, half the shoulders from the front, half the waist and hips, half the chest from the side, how thick an arm, how far they stoop,
# and how far they bend their knees to strike, throw or fall: what goes over their head then needs the room
BUILDS = {
    'medium': dict(leg=10, chest=8, half=5, waist=4, deep=4, arm=2, stoop=0, bend=1),
    'thin': dict(leg=6, chest=7, half=4, deep=3, arm=2, stoop=0),
    'stout': dict(leg=5, chest=8, half=7, deep=6, arm=3, stoop=0),
    'tall': dict(leg=7, chest=8, half=5, deep=4, arm=2, stoop=0),
    'bent': dict(leg=5, chest=6, half=5, deep=4, arm=2, stoop=2),
    'child': dict(leg=4, chest=4, half=4, deep=3, arm=2, stoop=0),
}


def _p(**k):
    return k


# What moves in each frame, from someone standing still. drop: the whole of them but the feet, down; lean: the shoulders
# (to the right); head: the head on top of that; main, off: each hand from its place at rest; feet: (along, up) for the
# main side's and the other's; over: the arms that pass before the chest; under: behind it.
FRONT = {
    'idle': [_p(), _p(drop=1), _p(drop=1), _p(shut=True)],
    'walk': [  # a run: a foot lands, takes the weight, and throws them off the ground; then the other
        _p(feet=((1, 0), (0, 4)), main=(-1, -2), off=(-2, -2), under='m', over='o'),
        _p(feet=((1, 0), (0, 3)), main=(0, 0), off=(-1, -1), drop=1, lean=-1, over='o'),
        _p(feet=((0, 3), (0, 1)), main=(1, -1), off=(0, -1), drop=-1),
        _p(feet=((0, 4), (-1, 0)), main=(3, -4), off=(1, -2), under='o', over='m'),
        _p(feet=((0, 3), (-1, 0)), main=(1, -2), off=(0, 0), drop=1, lean=1, over='m'),
        _p(feet=((0, 1), (0, 3)), main=(0, -1), off=(-1, -1), drop=-1)],
    'give': [_p(main=(-2, -3), angle=180), _p(main=(-4, -5), angle=180, lean=-1)],
    'sword': [
        _p(main=(-3, -12), off=(1, -2), lean=1, angle=100),
        _p(main=(-3, -5), off=(1, -3), angle=200, over='m'),
        _p(main=(7, 0), off=(1, -3), lean=-1, drop=1, angle=300, over='m', feet=((-1, 0), (1, 0))),
        _p(main=(5, -1), off=(0, -1), drop=1, angle=285, over='m'),
        _p(main=(1, 0), angle=260, over='m')],
    'bow': [  # let down again; half drawn, full drawn, let go
        _p(main=(3, -1), off=(-5, -2), over='mo', angle=270), _p(main=(6, -3), off=(-6, -1), over='mo', angle=270),
        _p(main=(6, -6), off=(-6, -1), over='mo', angle=270, feet=((-1, 0), (1, 0))),
        _p(main=(1, -7), off=(-6, 0), over='mo', angle=270, drop=1, feet=((-1, 0), (1, 0)))],
    'staff': [  # up, brought down on them, up again
        _p(main=(-3, -5), angle=90), _p(main=(-3, -11), off=(2, -9), angle=90, shut=True),
        _p(main=(-3, -3), off=(2, -4), lean=-1, drop=1, angle=268, over='m', feet=((-1, 0), (1, 0))), _p(main=(-2, -3), angle=112)],
    'drink': [_p(main=(5, -6), over='m', angle=70), _p(main=(5, -8), head=(0, -1), over='m', angle=40, shut=True)],
    'hurt': [_p(lean=1, head=(1, 1), main=(-3, -5), off=(2, -4), shut=True, feet=((-1, 0), (1, 0))),
             _p(main=(-1, -2), off=(1, -2), shut=True)],
    'death': [_p(drop=1, head=(1, 1), main=(-1, -2), off=(1, -2), shut=True),
              _p(drop=4, head=(0, 1), main=(1, -3), off=(-1, -3), shut=True, kneel=True),
              _p(lie=3, main=(0, -1), off=(0, -1), shut=True), _p(lie=1, main=(0, -1), off=(0, -1), shut=True)],
    # both hands on it: gathered low, off the ground with it overhead, down on the foe, held there, up again
    'slam': [
        _p(main=(-2, -9), off=(-9, -9), drop=2, lean=1, angle=75, over='o', feet=((-1, 0), (1, 0))),
        _p(main=(5, -17), off=(-5, -17), drop=-4, angle=90, over='mo', feet=((-1, 5), (1, 4))),
        _p(main=(5, -1), off=(-5, -1), drop=2, angle=270, over='mo', feet=((-2, 0), (2, 0))),
        _p(main=(5, 0), off=(-5, 0), drop=3, angle=270, over='mo', feet=((-2, 0), (2, 0))),
        _p(main=(3, -1), off=(-1, -1), drop=1, angle=262, over='m')],
    # head first, over (from the front it is their back we see, upside down), sat on the ground, up again
    'roll': [
        _p(main=(2, 3), off=(-2, 3), drop=4, head=(0, 4), over='mo', feet=((0, 3), (0, 3)), shut=True),
        _p(main=(3, -2), off=(-3, -2), drop=6, head=(0, 3), over='mo', feet=((1, 2), (-1, 2)), turn=2, shut=True),
        _p(main=(0, -1), off=(0, -1), drop=5, head=(0, 2), feet=((-1, 0), (1, 1)), shut=True, tuck=True),
        _p(main=(-2, -1), off=(2, -1), drop=3, head=(0, 1), feet=((-1, 0), (1, 0)))],
    'reach': [_p(main=(-2, 2), off=(1, 0), drop=4, lean=-1, head=(0, 2), feet=((-1, 0), (1, 0)), angle=180), _p(main=(-4, -5), angle=180, lean=-1)],  # down to a thing, then up with it
    # a full bucket: swung back, through, let go at the top of it, its last drops shaken out
    'throw': [
        _p(main=(-3, -2), off=(-4, -1), drop=2, lean=1, angle=180, over='o', feet=((-1, 0), (1, 0))),
        _p(main=(2, -5), off=(-6, -4), drop=1, angle=270, over='mo', feet=((-1, 0), (1, 0))),
        _p(main=(5, -3), off=(-5, -3), drop=1, angle=270, over='mo', feet=((-2, 0), (2, 0))),
        _p(main=(4, -1), off=(-2, -2), drop=1, angle=270, over='m', feet=((-1, 0), (1, 0)))],
    # astride, both hands on the reins: sat there, breathing; rising with a trot, by one and by two; bent over his neck as he canters
    'ride': [_p(main=(4, -3), off=(-4, -3), over='mo', astride=True, **k) for k in (
        {}, dict(head=(0, 1)), dict(drop=-1), dict(drop=-2), dict(drop=-1, head=(0, 1)), dict(drop=-2, head=(0, 1)), dict(drop=-1, head=(0, 2)))],
}
SIDE = {
    'idle': [_p(), _p(drop=1), _p(drop=1), _p(shut=True)],
    'walk': [  # the foot on the ground goes back by the 6 px the ground does a frame (Gait), so it never slides
        _p(feet=((4, 0), (-10, 3)), main=(-6, -4), off=(6, -3), lean=1),
        _p(feet=((-2, 0), (-1, 3)), main=(-4, -2), off=(4, -2), lean=2, drop=1),
        _p(feet=((-8, 1), (5, 3)), main=(1, -2), off=(-1, -2), lean=2, drop=-1),
        _p(feet=((-9, 3), (3, 0)), main=(6, -4), off=(-6, -4), lean=1),
        _p(feet=((0, 3), (-3, 0)), main=(4, -2), off=(-4, -2), lean=2, drop=1),
        _p(feet=((6, 3), (-9, 1)), main=(-1, -2), off=(1, -2), lean=2, drop=-1)],
    'give': [_p(main=(6, -4), angle=0), _p(main=(9, -5), angle=0, lean=1)],
    'sword': [
        _p(main=(-7, -11), off=(3, -3), lean=-1, angle=125, feet=((-2, 0), (2, 0))),
        _p(main=(9, -9), off=(-2, -2), lean=1, angle=50, feet=((-2, 0), (3, 0))),
        _p(main=(10, -1), off=(-4, -3), lean=2, drop=1, angle=-25, feet=((-4, 0), (5, 0))),
        _p(main=(8, 0), off=(-3, -2), lean=1, drop=1, angle=-50, feet=((-3, 0), (3, 0))),
        _p(main=(3, 0), angle=-60, feet=((-1, 0), (1, 0)))],
    'bow': [
        _p(main=(3, -1), off=(8, -2), angle=0), _p(main=(4, -5), off=(10, -4), angle=0, feet=((-2, 0), (2, 0))),
        _p(main=(-1, -6), off=(10, -4), lean=-1, angle=0, feet=((-3, 0), (3, 0))),
        _p(main=(-6, -6), off=(11, -4), angle=0, feet=((-3, 0), (3, 0)))],
    'staff': [
        _p(main=(8, -4), angle=90), _p(main=(6, -10), off=(5, -7), lean=-1, angle=108, shut=True, feet=((-1, 0), (2, 0))),
        _p(main=(11, -4), off=(-3, -3), lean=2, angle=22, feet=((-3, 0), (4, 0))), _p(main=(8, -3), lean=1, angle=66, feet=((-1, 0), (2, 0)))],
    'drink': [_p(main=(6, -6), angle=60), _p(main=(7, -8), head=(-1, 0), angle=20, shut=True)],
    'hurt': [_p(lean=-2, head=(-1, 1), main=(4, -5), off=(5, -5), shut=True, feet=((-1, 0), (2, 0))),
             _p(lean=-1, main=(2, -2), off=(2, -2), shut=True)],
    'death': [_p(drop=1, lean=-1, head=(-1, 1), main=(2, -2), off=(2, -2), shut=True),
              _p(drop=4, lean=1, head=(1, 1), main=(3, -2), off=(3, -2), shut=True, kneel=True),
              _p(lie=3, head=(3, 0), main=(3, -4), off=(2, -3), shut=True),
              _p(lie=1, head=(3, 0), main=(2, -1), off=(2, -1), shut=True)],
    'slam': [
        _p(main=(-6, -8), off=(-4, -9), lean=-2, drop=2, angle=150, feet=((-3, 0), (3, 0))),
        _p(main=(-1, -14), off=(1, -13), drop=-4, angle=112, feet=((-4, 5), (3, 4))),
        _p(main=(11, -1), off=(9, -2), lean=3, drop=2, angle=-28, feet=((-5, 0), (5, 0))),
        _p(main=(11, 0), off=(9, -1), lean=3, drop=3, angle=-36, feet=((-5, 0), (5, 0))),
        _p(main=(7, 0), off=(0, -1), lean=1, drop=1, angle=-50, feet=((-2, 0), (3, 0)))],
    # drawn standing, and turned (`turn`, in quarters): a dive with both hands ahead, a ball on its head, on its back, up again
    'roll': [
        _p(main=(3, -21), off=(6, -19), head=(1, 1), lean=2, feet=((-3, 1), (-1, 0)), turn=1),
        _p(main=(8, -3), off=(8, -3), drop=6, lean=3, head=(1, 2), feet=((6, 1), (7, 1)), turn=2, shut=True, tuck=True),
        _p(main=(8, -3), off=(8, -3), drop=6, lean=3, head=(1, 2), feet=((6, 1), (7, 1)), turn=3, shut=True, tuck=True),
        _p(main=(9, 2), off=(-5, -4), drop=4, lean=4, head=(1, 1), feet=((-5, 0), (4, 0)))],
    'reach': [_p(main=(9, 3), off=(-3, -1), drop=4, lean=3, head=(1, 2), feet=((-4, 0), (3, 0)), angle=0), _p(main=(9, -5), angle=0, lean=1)],
    'throw': [
        _p(main=(-7, -3), off=(-3, -3), drop=2, lean=-1, angle=215, feet=((-3, 0), (3, 0))),
        _p(main=(5, -1), off=(4, -2), drop=2, lean=1, angle=-40, feet=((-4, 0), (4, 0))),
        _p(main=(11, -8), off=(9, -7), lean=3, angle=15, feet=((-5, 0), (5, 0))),
        _p(main=(9, -4), off=(3, -2), lean=2, angle=-20, feet=((-3, 0), (4, 0)))],
    'ride': [_p(main=(7, -3), off=(7, -3), astride=True, **k) for k in (
        {}, dict(head=(0, 1)), dict(drop=-1, lean=1), dict(drop=-2, lean=1), dict(drop=-1, lean=2, head=(0, 1)), dict(drop=-2, lean=3), dict(drop=-1, lean=3, head=(1, 1)))],
}

# Between the front and the side, and between the side and the back: half seen from there, the far arm behind the chest. The foot
# on the ground goes back by the 4 px across that 6 along the diagonal are, and up the picture (down it, going away).
QUARTER = {
    'idle': [_p(feet=((-1, 0), (1, 0))), _p(feet=((-1, 0), (1, 0)), drop=1), _p(feet=((-1, 0), (1, 0)), drop=1), _p(feet=((-1, 0), (1, 0)), shut=True)],
    'walk': [
        _p(feet=((3, -1), (-10, 3)), main=(-4, -4), off=(4, -2), lean=1),
        _p(feet=((-1, 0), (0, 3)), main=(-2, -2), off=(3, -1), lean=1, drop=1),
        _p(feet=((-5, 2), (4, 2)), main=(1, -1), off=(0, -2), lean=1, drop=-1),
        _p(feet=((-8, 3), (3, -1)), main=(5, -3), off=(-4, -3), lean=1, over='m'),
        _p(feet=((0, 3), (-1, 0)), main=(3, -1), off=(-3, -2), lean=1, drop=1, over='m'),
        _p(feet=((4, 2), (-5, 2)), main=(-1, -1), off=(1, -2), lean=1, drop=-1)],
    'ride': [_p(main=(6, -2), off=(0, -3), over='m', astride=True, **k) for k in (
        {}, dict(head=(0, 1)), dict(drop=-1), dict(drop=-2, lean=1), dict(drop=-1, lean=1, head=(0, 1)), dict(drop=-2, lean=2, head=(0, 1)), dict(drop=-1, lean=2, head=(0, 1)))],
}
AWAY = {
    'idle': [_p(feet=((1, 0), (-1, 0))), _p(feet=((1, 0), (-1, 0)), drop=1), _p(feet=((1, 0), (-1, 0)), drop=1), _p(feet=((1, 0), (-1, 0)), shut=True)],
    'walk': [
        _p(feet=((3, 1), (-6, 3)), main=(-4, -2), off=(4, -4), lean=1, over='m'),
        _p(feet=((-1, 0), (0, 3)), main=(-3, -1), off=(3, -2), lean=1, drop=1, over='m'),
        _p(feet=((-5, 0), (4, 4)), main=(0, -1), off=(0, -2), lean=1, drop=-1),
        _p(feet=((-6, 3), (3, 1)), main=(3, -5), off=(-4, -2), lean=1),
        _p(feet=((0, 3), (-1, 0)), main=(2, -3), off=(-3, -1), lean=1, drop=1),
        _p(feet=((4, 4), (-5, 0)), main=(0, -1), off=(1, -2), lean=1, drop=-1)],
    'ride': [_p(main=(3, -4), off=(4, -4), astride=True, **k) for k in (
        {}, dict(head=(0, 1)), dict(drop=-1), dict(drop=-2, lean=1), dict(drop=-1, lean=1, head=(0, 1)), dict(drop=-2, lean=2), dict(drop=-1, lean=2, head=(0, 1)))],
}

# From behind, everything is the front turned round, but a blow goes away from us: up the picture. (Written as the front
# is, main hand on the left; `pose` turns it.)
BACK = dict(FRONT, sword=[
    _p(main=(-3, -10), off=(1, -2), lean=1, angle=125),
    _p(main=(6, -13), off=(1, -3), angle=75, over='m', feet=((-1, 0), (1, 0))),
    _p(main=(14, -8), off=(0, -1), lean=-1, angle=35, over='mo', feet=((-1, 0), (1, 0))),
    _p(main=(14, -6), off=(0, -1), angle=22, over='mo'),
    _p(main=(1, -2), angle=225, over='m')],
    bow=[
    _p(main=(1, -4), off=(-1, -5), angle=90), _p(main=(-1, -8), off=(-1, -11), angle=90),
    _p(main=(-3, -9), off=(-1, -11), angle=90, feet=((-1, 0), (1, 0))), _p(main=(-5, -7), off=(-1, -12), angle=90, feet=((-1, 0), (1, 0)))],
    staff=[
    _p(main=(-3, -5), angle=90), _p(main=(-3, -9), off=(2, -9), angle=100, shut=True),
    _p(main=(0, -13), off=(2, -3), drop=-1, angle=78, feet=((-1, 0), (1, 0))), _p(main=(-2, -4), angle=92)],
    slam=[
    _p(main=(-2, -9), off=(-9, -9), drop=2, lean=1, angle=105, over='o', feet=((-1, 0), (1, 0))),
    _p(main=(5, -17), off=(-5, -17), drop=-4, angle=90, over='mo', feet=((-1, 5), (1, 4))),
    _p(main=(5, -14), off=(-5, -14), drop=1, angle=90, over='mo', feet=((-2, 0), (2, 0))),
    _p(main=(5, -13), off=(-5, -13), drop=2, angle=90, over='mo', feet=((-2, 0), (2, 0))),
    _p(main=(2, -3), angle=222, over='m')],
    throw=[
    _p(main=(-3, -1), off=(-3, -1), drop=2, lean=1, angle=225, over='o', feet=((-1, 0), (1, 0))),
    _p(main=(1, -7), off=(-5, -6), drop=1, angle=90, over='mo', feet=((-1, 0), (1, 0))),
    _p(main=(-1, -16), off=(1, -16), drop=-1, angle=90, feet=((-2, 0), (2, 0))),
    _p(main=(-2, -7), off=(1, -4), angle=225, feet=((-1, 0), (1, 0)))])


def legw(b):
    """How thick a leg is, from the front: no daylight between the two."""
    return 4 if b.get('waist', b['half']) >= 4 else 3


def action(column):
    """The action a column belongs to, and which frame of it."""
    for name, t in TABLE.items():
        if t['at'] <= column < t['at'] + t['frames']:
            return name, column - t['at']
    raise IndexError(column)


def drawn(facing, column):
    """Whether that frame is ever seen from there: the ways between are walked and stood in, and all else turns to one of the four."""
    return facing in FACINGS or action(column)[0] in QUARTER


def pose(facing, column, build='medium'):
    """Where everything is in that frame, in the cell's pixels (as if standing, when `lie` is told)."""
    b = BUILDS[build]
    name, frame = action(column)
    m = dict(dict(drop=0, lean=0, head=(0, 0), main=(0, 0), off=(0, 0), feet=((0, 0), (0, 0)), over='', under='',
                  angle=-80, shut=False, lie=0, kneel=False, turn=0, tuck=False, astride=False), **{'side': SIDE, 'back': BACK, 'front': FRONT, 'quarter': QUARTER, 'away': AWAY}[facing][name][frame])
    if name not in ('idle', 'walk', 'give'):
        m['drop'] += b.get('bend', 0)
    if m['turn'] and facing != 'side':  # over their head: the other side of them is towards us
        facing = 'back' if facing == 'front' else 'front'
    k = min(1, (b['leg'] + b['chest']) / 13)  # a child's gestures are shorter
    s = lambda v: tuple(int(math.copysign(math.floor(abs(a) * k + .5), a)) for a in v)
    main, off, back = s(m['main']), s(m['off']), facing == 'back'
    hip = GROUND - 2 - b['leg'] + m['drop']
    top = hip - b['chest'] + 1
    lean, reach = m['lean'], max(5, b['chest'] - 1)
    p = dict(m, facing=facing, column=column, build=b, hip=hip, top=top, action=name, frame=frame)
    if facing == 'side':
        p['shoulder'], p['off_shoulder'] = [22 + lean, top + 1], [23 + lean, top + 1]
        p['hand'] = [22 + main[0], top + reach + main[1]]
        p['off_hand'] = [24 + off[0], top + reach - 1 + off[1]]
        p['feet'] = [[21 + s(m['feet'][0])[0], m['feet'][0][1]], [22 + s(m['feet'][1])[0], m['feet'][1][1]]]
        p['chin'] = [23 + lean + m['head'][0] + b['stoop'], top - 1 + m['head'][1] + b['stoop']]
        return p
    if facing in ('quarter', 'away'):  # the near shoulder lower than the far one, which the chest half hides
        near, far, h = (18, 27, 1) if facing == 'quarter' else (28, 19, -1)
        p['shoulder'], p['off_shoulder'] = [near + lean, top + 2], [far + lean, top + 1]
        p['hand'] = [near + main[0], top + reach + 1 + main[1]]
        p['off_hand'] = [far + off[0], top + reach - 1 + off[1]]
        p['feet'] = [[22 - h + m['feet'][0][0], m['feet'][0][1]], [22 + h + m['feet'][1][0], m['feet'][1][1] + 1]]
        p['chin'] = [23 + lean + m['head'][0], top - 1 + m['head'][1]]
        p['trail'] = [x < -4 for x, _ in m['feet']]
        return p
    a, h = b['arm'], b['half']
    left = [24 - h - a, top + reach]
    right = [24 + h, top + reach]
    p['shoulder'], p['off_shoulder'] = [left[0] + lean, top + 1], [right[0] + lean, top + 1]
    p['hand'], p['off_hand'] = [left[0] + a - 2 + main[0], left[1] + main[1]], [right[0] + off[0], right[1] + off[1]]
    f, h = m['feet'], b.get('waist', h)
    p['feet'] = [[24 - h + f[0][0], f[0][1]], [24 + h - legw(b) + f[1][0], f[1][1]]]
    p['chin'] = [23 + lean + m['head'][0], top - 1 + m['head'][1] + b['stoop']]
    if back:  # the same person turned round: their right hand is now on our right, and what was before them is behind
        flip = lambda q, w: [47 - q[0] - (w - 1), q[1]]
        for n in ('shoulder', 'off_shoulder'):
            p[n] = flip(p[n], a)
        for n in ('hand', 'off_hand'):
            p[n] = flip(p[n], 2)
        p['feet'] = [flip(q, legw(b)) for q in p['feet']]
        p['chin'] = [46 - p['chin'][0], p['chin'][1]]
        p['angle'] = 180 - m['angle']
        p['over'], p['under'] = m['under'], m['over']
        p['lean'] = -lean
    return p


# --- drawing -------------------------------------------------------------------------------------------------------
ASIDE = ('side', 'quarter', 'away')  # one arm and one leg nearer to us than the other


def limb(pts, w):
    """The mask of a limb `w` thick through `pts` (the upper left of its brush)."""
    m = np.zeros((CELL, CELL), bool)
    for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
        n = int(max(abs(x1 - x0), abs(y1 - y0), 1))
        for i in range(n + 1):
            x, y = round(x0 + (x1 - x0) * i / n), round(y0 + (y1 - y0) * i / n)
            m[max(0, y):y + w, max(0, x):x + w] = True
    return m


def paint(c, m, stuff, edge=True):
    """A form laid over what is there: lit on its left, a tone down on its right, and a dark line round it on what it covers."""
    ramp, tone = stuff
    if edge:
        c.shade(grow(m) & ~m, -2)
    c.fill(m, ramp, tone - (m & ~move(m, -1, 0)).astype(int))


def elbow(a, b, out, most):
    """Where the arm bends between shoulder and hand: `out` (-1 left, 1 right), and down, by `most` pixels."""
    dx, dy = b[0] - a[0], b[1] - a[1]
    d = math.hypot(dx, dy) or 1
    h = min(most, math.sqrt(max(0, 3.4 ** 2 - (d / 2) ** 2)))
    n = max(((-dy / d, dx / d), (dy / d, -dx / d)), key=lambda v: v[0] * out + v[1] * .4)
    return [round((a[0] + b[0]) / 2 + n[0] * h), round((a[1] + b[1]) / 2 + n[1] * h)]


def arm(c, p, which, clothes, skin):
    a, b = (p['shoulder'], p['hand']) if which == 'm' else (p['off_shoulder'], p['off_hand'])
    side, w = p['facing'] in ASIDE, p['build']['arm']
    out = -1 if side or a[0] < 23 else 1
    e = elbow(a, b, out, 2 if side or which in p['over'] else 1)
    sleeve = clothes.get('sleeve', clothes['top'])
    dim = 1 if side and which == 'o' else 0  # the far arm is in the shade of the body
    sleeve = (sleeve[0], sleeve[1] - dim)
    bare = (skin, 3 - dim)
    kind = clothes.get('sleeves', 'long')
    hand = limb([b, b], 2)
    if kind == 'none':
        paint(c, limb([a, e, b], 2), bare)
    else:
        fore = limb([e, b], 2 if kind == 'rolled' else w)
        paint(c, fore | hand, bare if kind == 'rolled' else sleeve)
        paint(c, limb([a, e], w), sleeve, edge=side or which in p['over'])
        if kind == 'rolled':  # the cuff
            c.shade(limb([e, e], w) & ~move(limb([e, e], w), 0, -1), 1)
    glove = clothes.get('gloves')
    paint(c, hand, (glove[0], glove[1] - dim) if glove else bare, edge=False)


# A leg over a horse's back, by what one sees of it: hip, knee, ankle (the upper left of the brush), and where its boot points. The far one is
# behind the horse, all but from before and from behind.
ASTRIDE = {'front': (((20, 32), (17, 35), (17, 38)), 0), 'back': (((20, 32), (17, 34), (16, 37)), 0), 'side': (((21, 32), (25, 35), (23, 38)), 1),
           'quarter': (((20, 32), (22, 36), (19, 39)), 1), 'away': (((25, 32), (29, 34), (27, 38)), 1)}


def astride(c, p, i, legs, boots):
    (hip, knee, ankle), toe = ASTRIDE[p['facing']]
    if p['facing'] in ASIDE and i:
        return
    flip = lambda q: (44 - q[0], q[1]) if p['facing'] not in ASIDE and p['feet'][i][0] > 23 else q  # his other flank
    pts = [(hip[0] + p['lean'] // 2, hip[1] + p['drop']), (knee[0], knee[1] + p['drop'] // 2), ankle]
    paint(c, limb([flip(q) for q in pts], 3) | limb([flip(q) for q in pts[:2]], 4 if p['facing'] in ASIDE else 3), legs)
    x, y = flip(ankle)
    s = np.zeros((CELL, CELL), bool)
    s[y:y + 3, x:x + 3] = True
    if toe:
        s[y + 1 + (p['facing'] != 'away'):y + 3, x + 3] = True
    paint(c, s, boots)
    c.shade(s & ~move(s, 0, 1), 1)


def leg(c, p, i, clothes):
    """A leg and its boot. i: 0 the main side's, 1 the other."""
    side, b = p['facing'] in ASIDE, p['build']
    x, up = p['feet'][i]
    legs, boots = clothes.get('legs', ('timber', 2)), clothes.get('boots', BOOTS)
    far = 1 if (side and i == 1) or (not side and up > 1) else 0
    hips, w = b.get('waist', b['half']), legw(b)
    if p['astride']:
        return astride(c, p, i, legs, boots)
    if p['tuck'] and side:  # the knee drawn up before the chest
        paint(c, limb([(x - 7, GROUND - 4), (x + 1, GROUND - 9), (x, GROUND - 4)], 3), (legs[0], legs[1] - i))
    if p['kneel']:
        m = np.zeros((CELL, CELL), bool)
        x0 = 18 if side else (24 - hips if x < 23 else 24 + hips - w)
        m[p['hip'] - 1:GROUND - 1, x0:x0 + (9 if side else w)] = True
        paint(c, m, (legs[0], legs[1] - (side and i == 1)))
        return
    foot = GROUND - 2 - up
    hx = (21 if side else (24 - hips if x < 23 else 24 + hips - w)) + (p['lean'] // 2 if side else 0)
    stands = p['action'] == 'idle' and p['facing'] != 'side'
    if side and p['facing'] != 'side':
        hx += -1 if (i == 0) == (p['facing'] == 'quarter') else 2 + stands
    m = np.zeros((CELL, CELL), bool)
    n = max(1, foot - 1 - p['hip'])
    for y in range(p['hip'], foot):
        t = (y - p['hip']) / n
        bend = (1.5 if up > 1 else .6) * math.sin(math.pi * min(1, t)) if side and not stands else 0
        q = round(hx + (x - hx) * t + bend)
        m[y, q:q + w] = True
    paint(c, m, (legs[0], legs[1] - far))
    s = np.zeros((CELL, CELL), bool)
    high = min(3, b['leg'] - 1)
    trails = p['trail'][i] if 'trail' in p else side and x < 19
    toe = trails and up < 3
    if toe:  # on its toe, the heel up
        s[foot - 2, x:x + 3] = s[foot - 1, x:x + 4] = s[foot, x + 2:x + 5] = True
    elif trails and p['action'] == 'walk' and ('trail' in p or x < 16):  # thrown up behind them, its toe hanging
        s[foot - 3:foot - 1, x:x + 3] = s[foot - 2:foot + 1, x + 1:x + 4] = True
    elif side:
        s[foot - high + 1:foot + 1, x:x + w] = True
        s[foot - (p['facing'] == 'away'), x + w] = True
        if p['facing'] == 'quarter':  # its toe towards us
            s[foot - 1, x + w], s[foot, x] = True, False
    else:
        s[foot - high + 1:foot + 1, x:x + w] = True
    paint(c, s, (boots[0], boots[1] - far), edge=False)
    if not toe:  # its cuff
        c.shade(s & ~move(s, 0, 1), 1)


def chest(p, extra=0, flare=0, sway=0):
    """The mask of the trunk: from the shoulders to `extra` rows below the hip, `flare` wider at its hem, which `sway`s."""
    m = np.zeros((CELL, CELL), bool)
    b, n = p['build'], p['build']['chest']
    side = p['facing'] == 'side'
    left, right = {'quarter': (0, 1), 'away': (1, 0)}.get(p['facing'], (0, 0))  # turned, it is a column narrower on its far side
    for i in range(n + extra):
        half = b['deep'] if side else b['half'] if i < n - 3 else b.get('waist', b['half'])
        y = p['top'] + i
        if y >= GROUND - 1:
            break
        x = p['lean'] * max(0, n - i) / n + sway * max(0, i - n + 2) / (extra + 1)
        wide = half - (i == 0) + (flare * (i - n + 2) / max(1, extra + 1) if i > n - 2 else 0)
        m[y, round(24 - wide + left + x):round(24 + wide - right + x)] = True
    return m


SKIRTS = {None: (0, 0), 'tunic': (2, 1), 'coat': (3, 1), 'knee': (6, 1.6), 'robe': (9, 2)}


def gown(p, clothes):
    """The mask of what covers the trunk, its skirt with it."""
    extra, flare = SKIRTS[clothes.get('skirt')]
    if p['kneel'] and extra:
        extra = 3
    if p['astride'] and extra:  # drawn up over their knees, as wide as the horse
        extra, flare = min(extra, 4), flare + (p['facing'] != 'side') + .6
    sway = 0
    if p['action'] == 'walk' and extra:
        if p['facing'] not in ASIDE:
            sway = 1.4 * math.sin((p['frame'] - .5) * math.pi / 3)
        else:  # the wind holds it back, and the legs open a robe as they part
            sway, flare = (-.6, -2, -1.4)[p['frame'] % 3], flare + (extra > 3 and p['frame'] % 3 != 1)
    return chest(p, min(extra, p['build']['leg'] - 1) if extra > 3 else extra, flare, sway)


BUCKLE = {'front': 23, 'quarter': 25, 'side': 26}


def trunk(c, p, clothes):
    """Round: its light on the left, its shade on the right, the head's own on the shoulders; a long skirt falls in one fold with the light beside it."""
    ramp, tone = clothes['top']
    m = gown(p, clothes)
    ys, xs = np.nonzero(m)
    t, top, low = np.full((CELL, CELL), tone), p['top'], ys.max()
    rows = {y: (xs[ys == y].min(), xs[ys == y].max()) for y in range(ys.min(), low + 1)}
    for y, (x0, x1) in rows.items():
        w = x1 - x0 + 1
        t[y, x0:x0 + (2 if w > 9 and y > top + 1 else 1)] += 1
        t[y, x1 + 1 - max(2, round(w * .3)):x1 + 1] -= 1
        if w > 9 and tone >= 2:
            t[y, x1] -= 1
    hip = top + p['build']['chest'] - 1
    if low - hip >= 3:
        for a, b, since, by in ((.45, .36, .1, -1), (.38, .27, .3, 1)):
            y0 = hip + round((low - hip) * since)
            for y in range(y0, low + 1):
                x0, x1 = rows[y]
                t[y, round(x0 + (a + (b - a) * (y - y0) / max(1, low - y0)) * (x1 - x0))] = tone + by
    t[top] = np.minimum(t[top], tone - 1)
    t[low] -= 1
    c.fill(m, ramp, t)
    if clothes.get('belt'):
        y = p['top'] + p['build']['chest'] - 3
        row = m[y] if y < CELL else m[-1]
        band = np.zeros((CELL, CELL), bool)
        band[y] = row
        paint(c, band, clothes['belt'], edge=False)
        c.shade(move(band, 0, 1) & m, -1)
        if p['facing'] in BUCKLE:
            c.dot(BUCKLE[p['facing']], y, C('flame', 2))
    return m


def body(facing, column, clothes, build='medium', skin='skin', extra=None):
    """The body alone, dressed, outlined, without its head. `extra(cel, pose, when)` adds to it as it is
    made: 'under' everything, on the 'chest', at the 'hip' (over an arm at rest), 'over' all."""
    p = pose(facing, column, build)
    c = Cel(CELL, CELL)
    add = extra or (lambda *_: None)
    add(c, p, 'under')
    side, back = p['facing'] in ASIDE, p['facing'] == 'back'
    behind = 'o' if side else p['under']
    for w in 'mo':
        if w in behind:
            arm(c, p, w, clothes, skin)
    order = (1, 0) if side else ((0, 1) if p['feet'][0][1] > p['feet'][1][1] else (1, 0))
    if p['tuck'] and not back:  # their legs are before them
        trunk(c, p, clothes)
    for i in order:
        leg(c, p, i, clothes)
    if not p['tuck'] or back:
        trunk(c, p, clothes)
    add(c, p, 'chest')
    near = 'm' if p['facing'] == 'side' else p['over']  # the arms before everything: what hangs at the hip goes under them
    for w in 'om':
        if w not in behind and w not in near:
            arm(c, p, w, clothes, skin)
    add(c, p, 'hip')
    for w in 'om':
        if w not in behind and w in near:
            arm(c, p, w, clothes, skin)
    add(c, p, 'over')
    c.softly()
    return down(c, p)


def turned(c, p):
    """Someone rolling, so many quarters over about their middle; towards us or away, half a turn is upside down."""
    if not p['turn']:
        return c
    out = Cel(CELL, CELL)
    ys, xs = np.nonzero(c.a)
    y0 = 26.5 if p['turn'] == 1 else 30.5  # their middle: stretched out, or in a ball
    x, y, to = xs - 23.5, ys - y0, {1: 28.5, 2: 32.5, 3: 30.5}[p['turn']]
    dx, dy = {1: (-y, x), 2: (x if p['facing'] != 'side' else -x, -y), 3: (y, -x)}[p['turn']]
    nx, ny = (23.5 + dx).astype(int), (to + dy).astype(int)
    ok = (nx > 0) & (nx < CELL - 1) & (ny > 0) & (ny < CELL - 1)
    out.c[ny[ok], nx[ok]], out.glow[ny[ok], nx[ok]] = c.c[ys[ok], xs[ok]], c.glow[ys[ok], xs[ok]]
    return out


def down(c, p):
    """Someone who fell lies along the ground: the whole cell a quarter turn (`lie`: how far above the ground it still is)."""
    if not p['lie']:
        return turned(c, p)
    out = Cel(CELL, CELL)
    ys, xs = np.nonzero(c.a)
    nx, ny = (ys - 3, 58 - xs) if p['facing'] == 'side' else (50 - ys, xs + 7)
    ny = ny - (p['lie'] - 1)
    ok = (nx >= 0) & (nx < CELL) & (ny >= 0) & (ny < CELL)
    out.c[ny[ok], nx[ok]] = c.c[ys[ok], xs[ok]]
    out.glow[ny[ok], nx[ok]] = c.glow[ys[ok], xs[ok]]
    return out


def seat(p, rows, key, chin=None, over=None):
    """A head on its own cell, where this frame wants it, outlined. `rows`: a string map; '\\n' text or a list.
    `over(cel, x, y)` adds what is worn on it; x, y: the map's upper left."""
    rows = [r for r in rows.split('\n') if r.strip()] if isinstance(rows, str) else rows
    w = max(map(len, rows))
    cx, cy = chin or (w // 2 - 1, len(rows) - 1)
    c = Cel(CELL, CELL)
    if p['shut'] and 'e' in key:
        key = dict(key, e=key.get('E', key['f']))
        rows = shut(rows)
    c.map(p['chin'][0] - cx, p['chin'][1] - cy, [r.ljust(w, '.') for r in rows], key)
    if over:
        over(c, p['chin'][0] - cx, p['chin'][1] - cy)
    c.softly()
    return down(c, p)


def shut(rows):
    """Closed eyes: each a line of two where its lowest pixel was, the second one away from the nose, where there is face for it."""
    out = [list(r) for r in rows]
    for j, r in enumerate(rows):
        eyes = [i for i, ch in enumerate(r) if ch in 'ei' and not (j + 1 < len(rows) and rows[j + 1][i:i + 1] in ('e', 'i'))]
        for n, i in enumerate(eyes):
            beside = i - 1 if n == 0 else i + 1
            out[j][i] = 'k'
            if beside < len(r) and r[beside] in 'FfsSpP':
                out[j][beside] = 'k'
    return [''.join(r) for r in out]


def person(who, facing, column):
    """One frame of somebody. who: build, skin, clothes, head {facing: (rows, key[, chin])}, extra (see `body`),
    hold(cel, pose): what they have in hand, drawn over them."""
    p = pose(facing, column, who.get('build', 'medium'))
    c = body(facing, column, who['clothes'], who.get('build', 'medium'), who.get('skin', 'skin'), who.get('extra'))
    if who.get('head'):
        c.put(seat(p, *who['head'][facing]), 0, 0)
    if who.get('hold'):
        h = Cel(CELL, CELL)
        who['hold'](h, p)
        h.softly()
        c.put(down(h, p), 0, 0)
    return c


def sheet(who, actions=tuple(TABLE)):
    """The rows of a sheet, front, side, back, for `kit.grid`: the columns of `actions`, one after another."""
    return [[person(who, f, TABLE[a]['at'] + i) for a in actions for i in range(TABLE[a]['frames'])] for f in FACINGS]


# --- a plain head, to begin with -------------------------------------------------------------------------------------
def face_key(skin='skin', hair='hair'):
    return {'k': INK, 'e': EYE, 'i': IRIS, 'P': C(skin, 2), 'f': C(skin, 3), 'F': C(skin, 4), 's': C(skin, 2), 'S': C(skin, 1), 'p': C(skin, 2),
            'm': C(skin, 0), 'H': C(hair, 3), 'h': C(hair, 2), 'd': C(hair, 1), 'D': C(hair, 0), '*': C(hair, 4)}


HEAD = {
    'front': '''
....HHHHhh....
..HHHHHhhhhd..
.HHHHhhhhhhhd.
.HHhhhhhhhhhdd
HHhhfhhffhhfdd
hhffeffffefsdd
hhffeffffefsd.
.hpffffffffpd.
..sfffmmffs...
...sffffss....''',
    'side': '''
....HHHHhh....
..HHHHhhhhhh..
.HHHhhhhhhhhh.
.HHhhhhhhhhhhh
HHhhhhhhhfhhf.
Hhhhhdhffffef.
hhhhdsSffffeff
.hhhdssffpfff.
..dddDsffffm..
.....DSsfff...''',
    'back': '''
....HHHHhh....
..HHHHHhhhhd..
.HHHHhhhhhhhd.
.HHhhhhhhhhhdd
HHhhhhhhhhhhdd
HhhhhhhhhhhhdD
hhhhhhhhhhhddD
.hhhdhhhdhhdD.
..hddhhddddD..
....ssssSS....''',
}


def plain_head(skin='skin', hair='hair'):
    return {f: (HEAD[f], face_key(skin, hair)) for f in FACINGS}


def write(folder):
    """rig.json: the table, and where the head sits and both hands are, for each build, facing and column."""
    where = {b: {n: {f: [pose(f, i, b)[k] for i in range(COLUMNS)] for f in FACINGS}
                 for n, k in (('head', 'chin'), ('hand', 'hand'), ('off_hand', 'off_hand'), ('angle', 'angle'))} for b in BUILDS}
    out = dict(TABLE)
    out.update(cell=CELL, ground=GROUND, columns=COLUMNS, facings=list(FACINGS), lying=[31, 32], builds=where)
    out.update(where['medium'])
    with open(os.path.join(folder, 'rig.json'), 'w') as f:
        f.write('{\n' + ',\n'.join('  %s: %s' % (json.dumps(k), json.dumps(v)) for k, v in out.items()) + '\n}\n')


if __name__ == '__main__':
    write(os.path.join(WORLD, 'hero'))
