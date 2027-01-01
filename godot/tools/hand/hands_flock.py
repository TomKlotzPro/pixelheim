"""Bram's pen by the river (features/hands/jobs/flock.gd), what the village's own fence has not: its gate, open along the bank and
shut; the post its lantern hangs on; the straw; Clover's ribbon and bell; and Bram's crook as it waits, his lunch at its foot.

python -B hands_flock.py [folder]: draws it all again from nothing: assets/world/hands_flock.png and .json."""
import math
import os
import sys

import hands_forge                                                       # (first: it finds the painters' folders)
from brushes import *
from hands_forge import LINE, WORLD, pack

WOOD = 'ddc294 ba966e 967054 735046 52363e'.split()                       # the fence's own
AMBER = 'fff6cf ffe08a f6b04c c9703a'.split()
IRON = '8a86a0 5f5a78 40395a'.split()
STRAW = 'f6dd94 e0b866 b98a4a 8a6242'.split()


def timber(l, m):
    """A piece of wood: lit along its top and its left, dark under and on its right."""
    l.ink(m, WOOD[2], LINE); l.put(edge(m, -1, 0), WOOD[1]); l.put(edge(m, 0, -1), WOOD[0]); l.put(edge(m, 1, 0), WOOD[3]); l.put(edge(m, 0, 1), WOOD[4])


def lantern(l, x, y):
    """Lit, hanging from (x, y)."""
    l.put(stroke([(x, y), (x, y + 2)]), IRON[1]); b = box(x - 2, y + 2, 5, 7); l.ink(b, AMBER[1], LINE); l.put(box(x - 1, y + 4, 3, 4), AMBER[0]); l.put(box(x - 2, y + 3, 1, 5) | box(x + 2, y + 3, 1, 5), AMBER[2]); l.put(box(x - 2, y + 2, 5, 1), IRON[0]); l.put(box(x - 2, y + 8, 5, 1), IRON[2])


def leaf():
    """The gate swung back along the bank, seen from the front: five bars, its brace up to the latch."""
    l = Layer(36, 23)
    for m in (box(4, 6, 27, 2), box(4, 11, 27, 2), box(4, 16, 27, 2)): timber(l, m)
    b = set().union(*[box(5 + i, 17 - round(i * .42), 2, 2) for i in range(25)]); l.put(shift(b, 0, 1), WOOD[4]); l.put(b, WOOD[1])
    timber(l, box(2, 4, 4, 17)); timber(l, box(29, 2, 4, 19)); l.put(box(29, 7, 4, 1) | box(29, 15, 4, 1), IRON[1]); l.stamp(1, 9, 'a\na', {'a': IRON[0]})
    return l.image()


def shut():
    """Shut, seen along its top: the top bar going from post to post, and its near end."""
    l = Layer(10, 50); t = box(3, 3, 4, 31); l.ink(t, WOOD[1], LINE); l.put(box(3, 3, 1, 31), WOOD[0]); l.put(box(6, 3, 1, 31), WOOD[3]); l.put(box(3, 13, 4, 1) | box(3, 24, 4, 1), WOOD[3])
    timber(l, box(3, 34, 4, 14)); l.put(box(3, 38, 4, 1) | box(3, 43, 4, 1), WOOD[4]); l.stamp(1, 30, 'abba..ab\n.bbaabb.', {'a': STRAW[0], 'b': STRAW[2]})
    return l.image()


def post(lit=False):
    """What it hangs on, and what it shuts against: stouter than the fence, the lantern on the one you come by."""
    l = Layer(20, 34); timber(l, box(5, 7, 5, 25)); l.put(box(5, 6, 5, 1), LINE); l.put(box(6, 14, 1, 3) | box(8, 21, 1, 4), WOOD[3]); l.put(box(5, 7, 5, 2), WOOD[0])
    if lit: l.put(stroke([(10, 10), (14, 10)]), LINE); l.put(stroke([(10, 9), (14, 9)]), IRON[0]); lantern(l, 14, 11)
    return l.image()


def flame():
    """The lantern's glass by itself: it shines in the dark."""
    l = Layer(5, 6); l.stamp(0, 0, '.bbb.\nbaaab\nbaaab\nbaaab\n.bbb.', {'a': AMBER[0], 'b': AMBER[1]}); return l.image()


def straw():
    """Strewn in the pen, thick in the middle, and the grass showing through at its edges."""
    w, h = 96, 42; l = Layer(w, h)
    for i in range(330):
        a, d = rnd(i, 1, 5) * 6.283, math.sqrt(rnd(i, 2, 5)); x, y = w / 2 + math.cos(a) * d * (w / 2 - 6), h / 2 + math.sin(a) * d * (h / 2 - 4)
        q = stroke([(x, y), (x + 2 + 3 * rnd(i, 3, 5), y + (rnd(i, 4, 5) - .5) * 3)]); l.put(shift(q, 0, 1), STRAW[3] if d < .6 else STRAW[2]); l.put(q, STRAW[0 if rnd(i, 6, 5) < .3 else 1])
    return l.image()


def bell():
    """Clover's: a red ribbon about her neck, and what rings on it."""
    l = Layer(8, 10); l.stamp(1, 1, '.aab\n.aab\naab.\naab.\ncd..\nddl.\n.l..', {'a': 'c8383c', 'b': '8a2440', 'c': AMBER[0], 'd': AMBER[2], 'l': LINE}); return l.image()


def ready():
    """Bram's crook stood in the grass, the lantern on its hook, and a cheese he has made a start on."""
    l = Layer(30, 44); s = stroke([(13, 41), (13.6, 26), (13, 9)]); s |= shift(s, 1, 0); hook = stroke([(13, 10), (13.4, 5), (17, 2.4), (21, 3.6), (22, 7), (20.4, 9.4)]); hook |= shift(hook, 0, 1)
    l.ink(s | hook, WOOD[2], LINE); l.put(edge(s, -1, 0), WOOD[0]); l.put(edge(hook, 0, -1), WOOD[0]); lantern(l, 20, 11)
    c = oval(8, 36, 6.6, 3.4); body = c | shift(c, 0, 1) | shift(c, 0, 2) | shift(c, 0, 3); l.ink(body, 'd99a3c', LINE); l.put(c, 'f4cf6a'); l.put(edge(c, 0, -1), 'ffecaa'); cut = poly((8, 36), (16, 33), (16, 38)) & body; l.put(cut & c, 'fff0c0'); l.put(cut - c, 'e9b95a'); l.put({(5, 36), (8, 34), (4, 38)}, 'b9782e')
    for x, y in ((2, 42), (18, 42), (22, 41)): l.put(stroke([(x, y), (x + 1, y - 3)]), '5f9a48')
    return l.image()


def pieces():
    return {'gate_open': ([leaf()], (31, 21)), 'gate_shut': ([shut()], (5, 48)), 'post': ([post()], (7, 32)), 'post_lit': ([post(True)], (7, 32)), 'straw': ([straw()], (48, 0)), 'bell': ([bell()], (3, 3)), 'flame': ([flame()], (2, 3)), 'ready': ([ready()], (14, 42))}


if __name__ == '__main__':
    pack('hands_flock', pieces(), sys.argv[1] if len(sys.argv) > 1 else WORLD)
