"""What doesn't fit in the satchel: what a courier is paid to carry, `python loads.py` packs it as `loads`. Each thing as it stands
on the ground, by its name; on the hero's back as `<name>_back`, five pictures, one a way of the rig (EIGHT), on the same small
frame of ash wood; and `straps`, what of that frame passes over the hero's own shoulders. A thing that breaks has both again, hurt;
one that is alive, looking the other way, then gone from its basket; one that is shut, opened. `straps` says too how the back they hang on moves, a place a
column of the hero's sheet (`bob`: along, down, quarters turned)."""
import sys

import rig
from things_village import *

WIDE, HIGH, MID, GROUND = 96, 84, 48, 74          # a cell on the back: the hero's middle lies left of MID, their feet on GROUND
WAYS = rig.EIGHT
# Where the frame's shelf is, a way: what hangs behind them is further off and higher up the picture, what is towards us lower.
SHELF = {'front': (0, 17), 'side': (-4, 12), 'back': (0, 8), 'quarter': (-3, 15), 'away': (-3, 9)}
OVER = ('back', 'away')                          # the ways the load is nearer to us than they are
ROPE = ('pale', 3, 1)


def rope(c, *pts, t=3):
    """Hemp, its shadow under it."""
    for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
        flat = abs(x1 - x0) >= abs(y1 - y0)
        c.line(x0 + (not flat), y0 + flat, x1 + (not flat), y1 + flat, C('pale', 0))
    for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
        c.line(x0, y0, x1, y1, C('pale', t))


def slab(c, x0, y0, x1, y1, ramp, tones=(4, 3, 2, 1)):
    """A face of something square: its light edge, its flat, its dark edges."""
    a, b, d, e = tones
    c.rect(x0, y0, x1, y1, C(ramp, b)); c.rect(x0, y0, x1, y0, C(ramp, a)); c.rect(x0, y0, x0, y1, C(ramp, a))
    c.rect(x1, y0 + 1, x1, y1, C(ramp, d)); c.rect(x0, y1, x1, y1, C(ramp, e))


def tier(c, cx, foot, half, high, ramp='plaster', top=5):
    """A round of a cake: its side in four steps of light, its top seen a little."""
    for x in range(cx - half, cx + half):
        f = (x - cx + .5) / half
        dip = int(round(1.4 * np.sqrt(max(0, 1 - f * f))))
        t = 4 if f < -.45 else 3 if f < .35 else 2 if f < .8 else 1
        c.rect(x, foot - high + dip - 1, x, foot + dip - 1, C(ramp, t))
    m = ellipse(c.h, c.w, cx - .5, foot - high, half - .4, 1.6)
    c.fill(m, ramp, top)


# --- the things: (c, cx, foot, side, look): the middle column's right half begins at cx, foot is its lowest row, `side` is
# 'out' (as one sees it from behind them, or on the ground), 'in' (its back) or 'edge' (its flank)

def cake(c, cx, g, side, look):
    hurt = look == 1
    c.rect(cx - 11, g, cx + 10, g, C('silver', 3)); c.rect(cx - 11, g, cx - 5, g, C('silver', 4)); c.rect(cx + 6, g, cx + 10, g, C('silver', 1))
    tier(c, cx, g - 1, 10, 7)
    if hurt:                                                        # a corner of it has stayed on somebody's coat
        m = ellipse(c.h, c.w, cx + 7, g - 7, 3.6, 3.2); c.fill(m & c.a, 'hide', 4); c.fill(m & c.a & ~move(m, 1, 1), 'hide', 2)
        c.rect(cx + 5, g - 5, cx + 8, g - 5, C('petal', 2))
    for i, x in enumerate(range(cx - 9, cx + 9, 3)):                 # piped along its foot
        c.rect(x, g - 1, x + 1, g - 1, C('petal', 3 if x < cx + 3 else 2)); c.dot(x, g - 2, C('petal', 3))
    lean = 1 if hurt else 0
    def second(n):
        tier(n, cx + lean, g - 8, 7, 6)
        n.rect(cx - 7 + lean, g - 9, cx + 6 + lean, g - 9, C('madder', 3)); n.rect(cx - 7 + lean, g - 9, cx - 4 + lean, g - 9, C('madder', 4)); n.rect(cx + 3 + lean, g - 9, cx + 6 + lean, g - 9, C('madder', 2))
    lay(c, second, line=('plaster', 0))
    lay(c, lambda n: tier(n, cx + lean * 3, g - 14 + lean, 4, 5), line=('plaster', 0))
    for x, y, s in ((cx - 7, g - 7, 1), (cx - 1, g - 6, 1), (cx + 4 + lean, g - 14, 0), (cx - 5, g - 14, 0)):       # sugar roses
        if hurt and x > cx:
            continue
        c.map(x, y, ['ab', 'bc'], {'a': C('petal', 3), 'b': C('petal', 2), 'c': C('petal', 1)})
        c.dot(x + 2, y + 1, C('grass', 2))
    def napkin(n):                                                  # a clean cloth over its head: it isn't to be looked at yet
        x = cx + lean * 3
        rows = ['.....uu.....', '...uuuUUv...', '..uuuuUUUv..', '.uuuUuUUvUv.', '.uuUUuUvUUv.', 'uuUvuuUvvUUv', 'uUv.uuUV.uUv', 'uV..uUUV..Uv', 'V...uUV....v', '.....UV.....']
        n.map(x - 6, g - 22 + lean, rows, {'u': C('snow', 5), 'U': C('snow', 4), 'v': C('snow', 3), 'V': C('snow', 2)})
    lay(c, napkin, line=('snow', 1))


HEN = {
    'head': ['.rR..', '.rRr.', 'wwwr.', 'wkWyo', 'wwWr.', 'wwWr.', 'wwW..'],
    'breast': ['....wwWW..', '..wwwwwWW.', '.wwwwwwWWv', 'wwwwWwwWvv', 'wwwwwWWWvv', '.wwwWWWvv.'],
}


def wicker(c, cx, y0, g, half, flare=1):
    """A basket, woven: over two, under two, and the next row the other way."""
    for y in range(y0, g + 1):
        w = half - (flare if y > g - 2 else 0)
        for x in range(cx - w, cx + w):
            f = (x - cx + .5) / w
            t = (4 if f < -.4 else 3 if f < .45 else 2) - (((x - cx) // 2 + (y - y0) // 2) % 2)
            c.dot(x, y, C('hide', t))
    c.rect(cx - half, y0, cx + half - 1, y0, C('hide', 5)); c.rect(cx + half - 4, y0, cx + half - 1, y0, C('hide', 4)); c.rect(cx - half, y0 + 1, cx + half - 1, y0 + 1, C('hide', 1))


def hen(c, cx, g, side, look):
    key = {'w': C('plaster', 5), 'W': C('plaster', 4), 'v': C('plaster', 2), 'r': C('red', 3), 'R': C('red', 2), 'k': INK, 'y': C('amber', 4), 'o': C('amber', 3)}
    left = look == 1
    def bird(n):
        n.map(cx - 5, g - 14, HEN['breast'], key)
        n.map(cx - 1 if not left else cx - 4, g - 20, HEN['head'], key, flip=left)
        n.map(cx - 7 if not left else cx + 5, g - 15, ['Wv', 'wW', 'vW'] if not left else ['vW', 'Wv', 'Wv'], key)   # its tail
    if look < 2:
        lay(c, bird)
    lay(c, lambda n: wicker(n, cx, g - 9, g, 9))
    c.map(cx - 6, g - 10, ['.a..b.a', 'a.ba.b.'], {'a': C('straw', 3), 'b': C('straw', 2)})


def clock(c, cx, g, side, look):
    wood, hurt = 'russet', look == 1
    half = {'out': 7, 'in': 7, 'edge': 4}[side]
    slab(c, cx - half, g - 7, cx + half - 1, g, wood, (4, 3, 2, 1))                       # its plinth
    c.rect(cx - half, g, cx - half + 1, g + 1, C(wood, 1)); c.rect(cx + half - 2, g, cx + half - 1, g + 1, C(wood, 0))
    w = half - 2
    slab(c, cx - w, g - 24, cx + w - 1, g - 8, wood, (4, 3, 2, 2))                        # its waist
    c.rect(cx - w - 1, g - 8, cx + w, g - 8, C(wood, 4)); c.rect(cx - w - 1, g - 25, cx + w, g - 25, C(wood, 4)); c.rect(cx - w, g - 24, cx + w - 1, g - 24, C(wood, 1))
    slab(c, cx - half, g - 37, cx + half - 1, g - 26, wood, (4, 3, 2, 1))                  # its hood
    for i, (k, t) in enumerate(((half, 4), (half - 2, 4), (half - 4, 3))):
        if k > 0:
            c.rect(cx - k, g - 38 - i, cx + k - 1, g - 38 - i, C(wood, t))
    c.rect(cx - half - 1, g - 38, cx + half, g - 38, C(wood, 5)); c.rect(cx + half - 3, g - 38, cx + half, g - 38, C(wood, 3))
    if side == 'out':
        c.rect(cx - 1, g - 43, cx, g - 42, C('gilt', 3)); c.dot(cx - 1, g - 43, C('gilt', 4))
        for x in ((cx - 7, cx + 6) if not hurt else (cx - 7,)):
            c.rect(x, g - 41, x, g - 39, C('gilt', 3 if x < cx else 2))
        m = ellipse(c.h, c.w, cx - .5, g - 31.5, 5.2, 5.2)
        c.fill(m, 'gilt', 2); c.fill(m & ~move(m, 1, 1), 'gilt', 4)
        m = ellipse(c.h, c.w, cx - .5, g - 31.5, 4.2, 4.2)
        c.fill(m, 'plaster', 4); c.fill(m & ~move(m, -1, -1), 'plaster', 3)
        for dx, dy in ((0, -4), (-1, -4), (0, 3), (-1, 3), (-4, 0), (3, 0), (-4, -1), (3, -1)):
            c.dot(cx + dx, g - 31 + dy, C('timber', 2))
        c.line(cx - 1, g - 32, cx - 1, g - 34, INK); c.line(cx, g - 31, *((cx + 2, g - 30) if not hurt else (cx + 1, g - 28)), INK)
        c.rect(cx - 3, g - 21, cx + 2, g - 11, C('midnight', 1)); c.rect(cx - 3, g - 21, cx + 2, g - 21, C(wood, 1)); c.line(cx - 3, g - 15, cx - 1, g - 20, C('midnight', 3))
        c.rect(cx, g - 20, cx, g - 15, C('gilt', 2)); c.map(cx - 1, g - 15, ['gg.', 'GgJ', '.J.'], {'g': C('gilt', 4), 'G': C('gilt', 3), 'J': C('gilt', 2)})
        if hurt:
            c.line(cx + 1, g - 20, cx - 2, g - 12, C('mist', 4)); c.line(cx, g - 16, cx + 2, g - 13, C('mist', 4))
    else:
        grain(c, box(c, cx - w + 1, g - 22, cx + w - 2, g - 10), 4, 2, True); grain(c, box(c, cx - half + 1, g - 35, cx + half - 2, g - 28), 5, 2, True)


def stove(c, cx, g, side, look):
    iron = 'blackiron'
    half = {'out': 10, 'in': 10, 'edge': 8}[side]
    for x in (cx - half + 1, cx + half - 3):
        c.rect(x, g - 2, x + 1, g, C(iron, 1)); c.dot(x, g - 2, C(iron, 3))
    for y in range(g - 20, g - 2):                                 # a belly
        w = half - (1 if y < g - 17 or y > g - 5 else 0)
        for x in range(cx - w, cx + w):
            f = (x - cx + .5) / w
            c.dot(x, y, C(iron, 3 if f < -.62 else 2 if f < .25 else 1 if f < .8 else 0))
    c.rect(cx - half + 2, g - 18, cx - half + 2, g - 6, C(iron, 4))
    for y in (g - 20, g - 3):
        c.rect(cx - half, y, cx + half - 1, y, C(iron, 3)); c.rect(cx - half, y, cx - 2, y, C(iron, 4)); c.rect(cx - half + 1, y + 1, cx + half - 2, y + 1, C(iron, 0))
    def pipe(n):
        n.rect(cx - 3, g - 33, cx + 2, g - 21, C(iron, 2)); n.rect(cx - 3, g - 33, cx - 3, g - 21, C(iron, 4)); n.rect(cx + 1, g - 33, cx + 2, g - 21, C(iron, 1))
        n.rect(cx - 4, g - 34, cx + 3, g - 33, C(iron, 3)); n.rect(cx - 4, g - 34, cx, g - 34, C(iron, 4)); n.rect(cx - 2, g - 34, cx + 1, g - 34, C(iron, 0)); n.rect(cx - 3, g - 27, cx + 2, g - 27, C(iron, 0))
    lay(c, pipe)
    if side == 'out':
        slab(c, cx - 5, g - 15, cx + 4, g - 8, iron, (3, 1, 0, 0))
        for x in range(cx - 3, cx + 3, 2):
            c.rect(x, g - 13, x, g - 11, C('ember', 1))
        c.rect(cx + 4, g - 12, cx + 5, g - 11, C('gilt', 3)); c.dot(cx + 4, g - 12, C('gilt', 4)); c.rect(cx - 6, g - 14, cx - 6, g - 13, C('rust', 3)); c.rect(cx - 6, g - 10, cx - 6, g - 9, C('rust', 3))


def mattress(c, cx, g, side, look):
    """Ticking: cream with a blue stripe, tied twice round, and it has no bones."""
    if side == 'edge':                                              # it bends over them as they walk
        pts = [(cx - 1, g - 4), (cx - 3, g - 15), (cx - 2, g - 25), (cx + 2, g - 32), (cx + 9, g - 36), (cx + 15, g - 35)]
        thick = lambda r: np.any([ellipse(c.h, c.w, x0 + (x1 - x0) * i / 24, y0 + (y1 - y0) * i / 24, r, r) for (x0, y0), (x1, y1) in zip(pts, pts[1:]) for i in range(25)], axis=0)
        solid(c, thick(4.5), 'plaster', 4, 2)
        c.fill(thick(1.1), 'woad', 2); c.fill(thick(.4), 'woad', 3)
        rope(c, (cx - 7, g - 13), (cx + 1, g - 12)); rope(c, (cx - 6, g - 27), (cx + 1, g - 23))
        return
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    half = 13
    m = (np.abs(xx - cx + .5) < half) & (yy <= g) & (yy > g - 32) | ellipse(c.h, c.w, cx - .5, g - 32, half, 6)
    for y, by in ((g - 9, 1), (g - 23, 1)):                        # where the ropes bite
        for k in range(-1, 2):
            m[y + k, :cx - half + by] = False; m[y + k, cx + half - by:] = False
    solid(c, m, 'plaster', 4, 2)
    for x in range(cx - 10, cx + 11, 5):
        s = m & (xx >= x - 1) & (xx <= x) & ~(~move(m, 0, 2) & m)
        c.fill(s, 'woad', 2 if x < cx + 6 else 1)
    c.shade(m & (xx > cx + half - 4), -1)
    for x in (cx - 8, cx + 2):
        for y in (g - 16, g - 30):
            c.rect(x + 2, y, x + 3, y, C('plaster', 2)); c.dot(x + 2, y + 1, C('madder', 2))
    c.rect(cx - half + 1, g, cx + half - 2, g, C('plaster', 1))
    for y in (g - 9, g - 23):
        rope(c, (cx - half + 1, y), (cx - 4, y + 1), (cx + 4, y + 1), (cx + half - 2, y))
    c.rect(cx - 1, g - 10, cx, g - 7, C('pale', 2)); c.dot(cx - 1, g - 10, C('pale', 4))


def mirror(c, cx, g, side, look):
    if side == 'edge':
        slab(c, cx - 2, g - 33, cx + 1, g, 'gilt', (4, 3, 1, 1)); c.rect(cx + 1, g - 32, cx + 1, g - 1, C('timber', 1))
        return
    outer, inner = ellipse(c.h, c.w, cx - .5, g - 16, 11, 16.4), ellipse(c.h, c.w, cx - .5, g - 16, 8, 13.2)
    if side == 'in':
        solid(c, outer, 'gilt', 2, 1)
        boards = ellipse(c.h, c.w, cx - .5, g - 16, 9.2, 14.6)
        c.fill(boards, 'oak', 2)
        for x in (cx - 5, cx - 1, cx + 4):
            c.fill(boards & box(c, x, 0, x, c.h), 'oak', 1)
        grain(c, boards, 3, 4, True)
        for y in (g - 25, g - 8):
            c.fill(boards & box(c, 0, y, c.w, y + 2), 'oak', 3); c.fill(boards & box(c, 0, y, c.w, y), 'oak', 4); c.fill(boards & box(c, 0, y + 2, c.w, y + 2), 'oak', 1)
        rope(c, (cx - 7, g - 24), (cx, g - 20), (cx + 7, g - 24), t=2)
        return
    solid(c, outer, 'gilt', 3, 2)
    c.fill(inner | (grow(inner) & ~inner), 'gilt', 1)
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    sky = np.clip(4 - (yy - (g - 30)) // 8, 1, 4)
    c.fill(inner, 'blue', sky)
    c.fill(inner & ellipse(c.h, c.w, cx + 2, g - 20, 6, 2.2), 'snow', 4); c.fill(inner & ellipse(c.h, c.w, cx, g - 21.6, 3.2, 2.4), 'snow', 5)   # a cloud of today's
    c.fill(inner & (yy > g - 8), 'grass', 2); c.fill(inner & (yy == g - 8), 'grass', 4)
    for k in (0, 1, 4):
        c.fill(inner & (xx + yy == cx + g - 22 + k) & (yy < g - 10) & (yy > g - 27), 'mist', 5)
    c.map(cx - 4, g - 35, ['..gg....', '.gJJg.g.', 'gGggGgGg', '.JGGGGJ.'], {'g': C('gilt', 4), 'G': C('gilt', 3), 'J': C('gilt', 1)})       # a shell on its top
    if look == 1:
        for a, b in (((cx - 2, g - 14), (cx + 6, g - 24)), ((cx - 2, g - 14), (cx + 5, g - 8)), ((cx - 2, g - 14), (cx - 7, g - 21)), ((cx + 2, g - 19), (cx - 1, g - 27)), ((cx - 2, g - 14), (cx - 5, g - 7))):
            c.line(*a, *b, C('mist', 5)); c.line(a[0] + 1, a[1], b[0] + 1, b[1], C('blue', 1))


def bell(c, cx, g, side, look):
    for y in range(g - 19, g - 1):
        k = (y - (g - 19)) / 17
        w = int(round(5 + 2.2 * k + 4.6 * max(0, k - .55) ** 1.4 * 3))
        for x in range(cx - w, cx + w):
            f = (x - cx + .5) / w
            c.dot(x, y, C('oldgold', 4 if f < -.55 else 3 if f < .1 else 2 if f < .72 else 1))
    c.rect(cx - 4, g - 20, cx + 3, g - 20, C('oldgold', 4)); c.rect(cx - 3, g - 21, cx + 2, g - 21, C('oldgold', 3))
    for y in (g - 15, g - 6):
        for x in range(c.w):
            if c.c[y, x] >= 0:
                c.dot(x, y, shift(c.c[y, x], -1)); c.dot(x, y + 1, shift(c.c[y + 1, x], 1))
    c.rect(cx - 4, g - 17, cx - 4, g - 8, C('oldgold', 5))
    c.fill(ellipse(c.h, c.w, cx - .5, g - 1.4, 11, 1.8) & ~c.a, 'oldgold', 1)
    lay(c, lambda n: (n.rect(cx - 2, g - 1, cx + 1, g + 1, C('blackiron', 3)), n.dot(cx - 2, g - 1, C('blackiron', 4)), n.rect(cx - 1, g + 1, cx + 1, g + 1, C('blackiron', 1))))
    lay(c, lambda n: n.map(cx - 3, g - 25, ['.ooOO.', 'oo..OD', 'oO..OD', 'oO..DD'], {'o': C('oldgold', 4), 'O': C('oldgold', 3), 'D': C('oldgold', 1)}))


def cello(c, cx, g, side, look):
    v = 'russet'
    if side == 'edge':
        slab(c, cx - 4, g - 23, cx + 3, g, v, (4, 2, 1, 1)); c.rect(cx - 4, g - 12, cx - 4, g - 10, C(v, 1))
        c.rect(cx, g - 38, cx + 1, g - 24, C('timber', 1)); c.rect(cx, g - 38, cx, g - 24, C('timber', 3))
        c.map(cx - 1, g - 43, ['.tt.', 'tDTt', 'tTDt', '.tt.'], {'t': C(v, 4), 'T': C(v, 3), 'D': C(v, 1)})
        return
    m = ellipse(c.h, c.w, cx - .5, g - 6.5, 9.4, 7.2) | ellipse(c.h, c.w, cx - .5, g - 19, 7.4, 6) | box(c, cx - 5, g - 17, cx + 4, g - 9)
    solid(c, m, v, 3, 2)
    c.fill(m & ~grow(~m & move(m, 1, 1)) & ellipse(c.h, c.w, cx - 4, g - 7, 3, 4), v, 4)
    c.fill(m & ellipse(c.h, c.w, cx - 3.5, g - 20, 2.2, 2.6), v, 4)
    if side == 'out':
        for s in (-1, 1):                                          # its two long holes
            x = cx - 5 if s < 0 else cx + 4
            c.rect(x, g - 13, x, g - 8, C(v, 0)); c.dot(x - s, g - 14, C(v, 0)); c.dot(x + s, g - 7, C(v, 0))
        c.rect(cx - 2, g - 27, cx + 1, g - 14, C('timber', 0)); c.rect(cx - 2, g - 27, cx - 2, g - 14, C('timber', 1))
        c.rect(cx - 2, g - 4, cx + 1, g - 1, C('timber', 0)); c.rect(cx - 3, g - 9, cx + 2, g - 9, C('pale', 3))
        c.rect(cx - 1, g - 38, cx - 1, g - 4, C('silver', 3)); c.rect(cx + 1, g - 37, cx + 1, g - 4, C('silver', 2))
        if look == 1:
            c.rect(cx + 1, g - 30, cx + 1, g - 6, C('timber', 0)); c.map(cx + 2, g - 31, ['..s.', '.s.s', 's...', 's...'], {'s': C('silver', 3)})
    c.rect(cx - 2, g - 38, cx + 1, g - 27, C('timber', 1)); c.rect(cx - 2, g - 38, cx - 2, g - 27, C('timber', 3))
    if side == 'out':
        c.rect(cx - 1, g - 38, cx - 1, g - 27, C('silver', 2))
    c.map(cx - 4, g - 44, ['..tttt..', '.tDTTDt.', 'ptTTTTtp', '..tTTt..', 'p.tTTt.p', '..tTTt..'], {'t': C(v, 4), 'T': C(v, 3), 'D': C(v, 1), 'p': C('timber', 1)})


def pies(c, cx, g, side, look):
    half = {'out': 11, 'in': 11, 'edge': 8}[side]
    ups = (cx - half, cx + half - 2)
    c.rect(cx - half + 1, g - 22, cx + half - 2, g, C('oak', 0))
    for y in (g, g - 8, g - 16):
        for i, x in enumerate((cx - half + 2, cx)) if side != 'edge' else ((0, cx - 5),):
            row = (i + y) % 3
            def pie(n):
                n.map(x, y - 6, ['..eeee..', '.eEkEEe.', 'eEEkEkEo', 'oEkEEEoO', 'ttttttTT', '.tttTTT.'],
                      {'e': C('thatch', 5), 'E': C('thatch', 4), 'o': C('thatch', 3), 'O': C('thatch', 2), 'k': C('wine' if row else 'umber', 2), 't': C('iron', 3), 'T': C('iron', 2)})
            lay(c, pie, line=('oak', 0))
        level(c, cx - half, y, cx + half - 1, y + 1, 4, y)
    for i, x in enumerate(ups):
        upright(c, x, g - 24, x + 1, g + 1, 4 - i, x)
    level(c, cx - half - 1, g - 25, cx + half, g - 24, 4, 3)
    if side == 'in':
        c.rect(cx - half + 2, g - 22, cx + half - 3, g - 1, C('oak', 2)); grain(c, box(c, cx - half + 2, g - 20, cx + half - 3, g - 2), 3, 6)


def locked(c, cx, g, side, look):
    half = {'out': 9, 'in': 9, 'edge': 6}[side]
    slab(c, cx - half, g - 13, cx + half - 1, g, 'timber', (4, 2, 1, 0))
    for y in (g - 9, g - 5):
        c.rect(cx - half + 1, y, cx + half - 2, y, C('timber', 1))
    def lid(n):
        up = 3 if look == 1 else 0
        n.rect(cx - half, g - 18 - up, cx + half - 1, g - 14 - up, C('timber', 3)); n.rect(cx - half, g - 18 - up, cx + half - 1, g - 18 - up, C('timber', 5)); n.rect(cx - half, g - 14 - up, cx + half - 1, g - 14 - up, C('timber', 1))
    if look == 1:
        c.rect(cx - half + 1, g - 16, cx + half - 2, g - 14, C('ink', 0)); c.rect(cx - half + 2, g - 15, cx + half - 4, g - 14, C('flame', 3))
    lid(c)
    for x in (cx - half + 2, cx + half - 4):
        c.rect(x, g - 13, x + 1, g, C('blackiron', 2)); c.rect(x, g - 13, x, g, C('blackiron', 3)); c.rect(x, g - 18 - 3 * look, x + 1, g - 14 - 3 * look, C('blackiron', 3))
        c.dot(x, g - 11, C('blackiron', 4)); c.dot(x, g - 3, C('blackiron', 4))
    if side == 'out':
        def lock(n):
            y = g - 15 if look == 0 else g - 11
            n.map(cx - 3, y, ['.sSSs.', '.s..s.', 'GGGGgg', 'GgkkgJ', 'GgkkgJ', 'GggggJ', '.JJJJ.'] if look == 0 else ['.sSS..', '.s....', 'GGGGgg', 'GgkkgJ', 'GgkkgJ', 'GggggJ', '.JJJJ.'],
                  {'s': C('iron', 4), 'S': C('iron', 3), 'G': C('gilt', 4), 'g': C('gilt', 3), 'J': C('gilt', 1), 'k': INK})
        lay(c, lock)
        lay(c, lambda n: n.map(cx + 3, g - 8, ['ppPP', 'pPrP', 'pprP', 'pPPq'], {'p': C('plaster', 5), 'P': C('plaster', 4), 'q': C('plaster', 2), 'r': C('red', 2)}), line=('timber', 0))


PIG = {
    'shut': ['.22.....22.', '2332333322.', '.333333332.', '.3333333322', '.kk3333kk22', '..333344442', '..33334P4P4', '...33344442', '....333222.'],
    'up': ['22.......22', '232.....232', '.233333332.', '.333333332.', '.3k3333k322', '.3k3333k322', '..333344442', '..33334P4P4', '...33344442', '....3qq222.'],
}


def piglet(c, cx, g, side, look):
    """Asleep in somebody's best shawl, tied as one ties a child."""
    m = ellipse(c.h, c.w, cx - .5, g - 6, 9.4, 6.6)
    solid(c, m, 'madder', 2, 1)
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    c.fill(m & ((xx + yy) % 7 == 0), 'pale', 2); c.fill(m & ((xx - yy) % 7 == 0), 'madder', 1)
    c.fill(m & ~move(m, 1, 1), 'madder', 3)
    key = {'2': C('petal', 1), '3': C('petal', 2), '4': C('petal', 3), 'P': C('petal', 0), 'q': C('petal', 0), 'k': INK}
    rows = PIG['up' if look == 1 else 'shut']
    if look < 2:
        lay(c, lambda n: n.map(cx - 6, g - 9 - len(rows) + 1, rows, key))
    lay(c, lambda n: n.map(cx - 10, g - 9, ['wwW............wwW.', 'wWWwwwW....wwwwWWWv', '.wWWWWWwwwwWWWWWWv.', '...vWWWvvvvvvWWv...'], {'w': C('madder', 4), 'W': C('madder', 3), 'v': C('madder', 1)}), line=('madder', 0))
    c.map(cx + 5, g - 7, ['aB', 'Bb', '.b'], {'a': C('gilt', 4), 'B': C('gilt', 3), 'b': C('gilt', 1)})      # the brooch that holds it


def goose(c, cx, g, side, look):
    """She has been told it is for her own good."""
    left = look == 1
    key = {'w': C('plaster', 5), 'W': C('plaster', 4), 'v': C('plaster', 2), 'k': INK, 'o': C('hair', 2), 'O': C('hair', 1)}
    def bird(n):
        n.map(cx - 7, g - 14, ['.....wwWW.....', '..wwwwwwWWWv..', '.wwwwwWWWWWWv.', 'wwwWWwwwWWWWvv', 'wwwwwWWWWWWvvv', '.wwwWWWWWWvvv.'], key)
        neck = ['..wwW...', '.wwwwW..', '.wkwWoo.', '.wwwWOOo', '.wwW....', '.wwW....', '..wwW...', '..wwW...', '..wwW...', '.wwwW...', '.wwWW...', 'wwwWWv..']
        n.map(cx - 2 if not left else cx - 6, g - 25, neck, key, flip=left)
    if look < 2:
        lay(c, bird)
    lay(c, lambda n: wicker(n, cx, g - 9, g, 10))
    def lidded(n):                                                  # a lid would have been a good idea
        n.rect(cx - 10, g - 10, cx + 9, g - 9, C('hide', 4)); n.rect(cx - 10, g - 10, cx - 3, g - 10, C('hide', 5)); n.rect(cx + 4, g - 9, cx + 9, g - 9, C('hide', 2))
    lidded(c)
    c.map(cx - 8, g - 8, ['ww.ww', '.wWw.', '.w.w.'], {'w': C('woad', 3), 'W': C('woad', 1)})            # a bow, for the occasion


def pot(c, cx, g, side, look):
    for x in (cx - 6, cx + 4):
        c.rect(x, g - 1, x + 1, g, C('soot', 1))
    ball(c, cx - .5, g - 7.5, 9.6, 7.4, 'soot', (3, 2, 2, 1))
    c.rect(cx - 9, g - 13, cx + 8, g - 12, C('soot', 3)); c.rect(cx - 9, g - 13, cx - 2, g - 13, C('soot', 4)); c.rect(cx + 4, g - 12, cx + 8, g - 12, C('soot', 1))
    c.map(cx - 7, g - 9, ['e', 'e', 'e', 'd'], {'e': C('soot', 4), 'd': C('soot', 3)})
    def lid(n):
        n.fill(ellipse(c.h, c.w, cx - .5, g - 14, 8.6, 3.2) & box(c, 0, 0, c.w, g - 14), 'soot', 2); n.rect(cx - 5, g - 16, cx - 1, g - 16, C('soot', 4)); n.rect(cx - 8, g - 14, cx + 7, g - 14, C('soot', 1))
        n.rect(cx - 1, g - 19, cx, g - 17, C('oak', 3)); n.rect(cx - 2, g - 19, cx + 1, g - 19, C('oak', 4))
    lay(c, lid)
    def cloth(n):                                                   # a rag through its ears, so that it stays shut
        n.rect(cx - 10, g - 12, cx + 9, g - 11, C('madder', 3)); n.rect(cx - 10, g - 12, cx - 4, g - 12, C('madder', 4)); n.rect(cx + 4, g - 11, cx + 9, g - 11, C('madder', 1))
        n.map(cx + 5, g - 14, ['.aA', 'aAb', '.Ab', 'A.b', '...'], {'a': C('madder', 4), 'A': C('madder', 3), 'b': C('madder', 1)})
    lay(c, cloth, line=('soot', 0))
    c.rect(cx - 7, g - 3, cx - 4, g - 3, C('rust', 2)); c.rect(cx - 2, g - 2, cx + 1, g - 2, C('rust', 1))


def hive(c, cx, g, side, look):
    for y in range(g - 18, g + 1):
        half = 9.4 * np.sqrt(max(0, 1 - ((g - 7 - y) / 12.5) ** 2)) if y < g - 7 else 9.4
        for x in range(int(round(cx - half)), int(round(cx + half))):
            f = (x - cx + .5) / max(half, 1)
            t = 4 if f < -.35 else 3 if f < .45 else 2
            c.dot(x, y, C('thatch', t - (y % 3 == 0) + (y % 3 == 1 and f < .2 and x % 3 != 1)))
    c.rect(cx - 1, g - 21, cx, g - 18, C('thatch', 4)); c.rect(cx, g - 21, cx, g - 18, C('thatch', 2))
    if side != 'in':
        c.map(cx - 3, g - 6, ['.kkkk.', 'kkkkkk', 'kkkkkk'], {'k': C('ink', 0)}); c.rect(cx - 4, g - 3, cx + 3, g - 3, C('thatch', 2))
    for x, y in ((cx - 6, g - 11), (cx + 3, g - 14), (cx + 5, g - 4)) if look == 0 else ((cx - 4, g - 15), (cx + 6, g - 9), (cx - 7, g - 5)):
        c.map(x, y, ['w.', 'yk'], {'w': C('snow', 5), 'y': C('gilt', 3), 'k': INK})


def bottles(c, cx, g, side, look):
    half = 9 if side != 'edge' else 7
    def rows(n):
        for i, (x, glass, t) in enumerate(((cx - half + 1, 'moss', 2), (cx - 3, 'wine', 2), (cx + 2, 'copper', 1)) if side != 'edge' else ((cx - 5, 'moss', 2), (cx, 'copper', 1))):
            if look == 1 and i == 1:                                # this one has been drunk by the road
                n.map(x, g - 11, ['l..d', 'ln.d', 'lnnd', 'lnnd'], {'l': C(glass, t + 2), 'n': C(glass, t), 'd': C(glass, t - 1)})
                continue
            bottle(n, x, g - 7 - (i == 1), glass, t)
    lay(c, rows)
    lay(c, lambda n: straw(n, cx - half + 1, cx + half - 2, g - 8), line=('hide', 1))
    for i, y in enumerate((g - 7, g - 3)):
        level(c, cx - half, y, cx + half - 1, y + 3, 3 + (i == 0), y, (cx - half + 2, cx + half - 3))
    if look == 1:
        c.map(cx - 2, g - 3, ['ww.', '.w.', '.ww', '..w'], {'w': C('wine', 2)})


def tub(c, cx, g, side, look):
    """A copper bath, mouth to their back: from behind they are a tortoise."""
    m = ellipse(c.h, c.w, cx - .5, g - 15, 12.4, 16) if side != 'edge' else (ellipse(c.h, c.w, cx + 4, g - 15, 11.5, 16) & box(c, 0, 0, cx + 4, c.h))
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    if side == 'in':
        solid(c, m, 'copper', 3, 2); c.fill(ellipse(c.h, c.w, cx - .5, g - 15, 10.4, 13.8), 'copper', 1); c.fill(ellipse(c.h, c.w, cx + 1, g - 13, 8.6, 11.6), 'copper', 0)
        return
    q = np.hypot((xx - cx) / 12.4 + .36, (yy - g + 15) / 16 + .42)
    c.fill(m, 'oldcopper', np.select([q < .4, q < .8, q < 1.15], (5, 4, 3), 2))
    c.fill(m & ~move(m, 1, 1), 'oldcopper', 4); c.fill(m & ~move(m, -1, -1), 'oldcopper', 1)
    c.fill(m & ((yy == g - 15) | (yy == g - 24) & False), 'oldcopper', 1); c.fill(m & (yy == g - 14), 'oldcopper', 4)
    for x in range(cx - 9, cx + 10, 4):
        if m[g - 15, x]:
            c.dot(x, g - 15, C('oldcopper', 5))
    if side == 'edge':
        c.rect(cx + 3, g - 31, cx + 5, g + 1, C('oldcopper', 4)); c.rect(cx + 5, g - 31, cx + 5, g + 1, C('oldcopper', 1)); c.rect(cx + 3, g - 31, cx + 3, g - 12, C('oldcopper', 5))
        return
    for x in (cx - 10, cx + 7):                                     # two of its feet
        c.map(x, g - 30, ['aAb', 'Ab.'] if x < cx else ['aAb', '.Ab'], {'a': C('oldcopper', 5), 'A': C('oldcopper', 3), 'b': C('oldcopper', 1)})


def door(c, cx, g, side, look):
    """Somebody's front door, and no house to it yet."""
    if side == 'edge':
        slab(c, cx - 2, g - 34, cx + 1, g, 'madder', (3, 2, 1, 1)); c.rect(cx - 3, g - 16, cx - 3, g - 15, C('gilt', 3))
        return
    slab(c, cx - 9, g - 34, cx + 8, g, 'madder', (3, 2, 1, 0))
    for x in (cx - 5, cx - 1, cx + 3):
        c.rect(x, g - 33, x, g - 1, C('madder', 1)); c.rect(x + 1, g - 33, x + 1, g - 2, C('madder', 3 if x < cx + 2 else 2))
    grain(c, box(c, cx - 8, g - 32, cx + 7, g - 2), 9, 6, True)
    for y in (g - 29, g - 6):
        c.rect(cx - 8, y, cx + 3, y + 1, C('blackiron', 2)); c.rect(cx - 8, y, cx + 3, y, C('blackiron', 3)); c.dot(cx + 4, y, C('blackiron', 3)); c.dot(cx - 6, y, C('blackiron', 4)); c.dot(cx, y, C('blackiron', 4))
    if side == 'out':
        lay(c, lambda n: n.map(cx - 3, g - 24, ['.gGG.', 'GGGGJ', 'g...J', 'g...J', '.gGJ.'], {'g': C('gilt', 4), 'G': C('gilt', 3), 'J': C('gilt', 1)}), line=('madder', 0))   # its knocker
        lay(c, lambda n: n.map(cx + 4, g - 17, ['gG', 'GJ'], {'g': C('gilt', 4), 'G': C('gilt', 3), 'J': C('gilt', 1)}), line=('madder', 0))


def bust(c, cx, g, side, look):
    """The mayor, in marble, from his better side; the nose is the first thing to go."""
    m = 'ivory'
    slab(c, cx - 6, g - 5, cx + 5, g, 'boulder', (5, 4, 3, 2)); c.rect(cx - 5, g - 3, cx + 4, g - 3, C('boulder', 2)); c.rect(cx - 3, g - 2, cx + 2, g - 2, C('gilt', 2))
    def body(n):
        n.map(cx - 8, g - 13, ['....444433......', '..4443333322....', '.444333333222...', '44433333332222..', '44333333332222..', '.433333322221...', '...33322211.....', '....3322........'], key(ivory='01234'))
    lay(c, body)
    rows = ['..44433...', '.4444333..', '4444333322', '4433333322', '.4k433k32.', '.44443332.', '.44n4332..', '.3222223..', '.43kk332..', '..43322...', '...332....']
    if side == 'in':
        rows = ['..33322...', '.3333222..', '3333222211', '3332222211', '.333222211', '.33322221.', '.3332222..', '.3332221..', '.3322221..', '..32221...', '...221....']
    k = dict(key(ivory='01234'), k=C(m, 0), n=C(m, 1 if look == 0 else 2))
    lay(c, lambda n: n.map(cx - 5, g - 23, rows, k))
    if side != 'in':
        if look == 0:
            c.rect(cx - 2, g - 19, cx - 2, g - 17, C(m, 4)); c.rect(cx - 1, g - 18, cx - 1, g - 17, C(m, 1))
        else:
            c.rect(cx - 2, g - 18, cx - 1, g - 17, C('boulder', 2)); c.dot(cx - 2, g - 18, C('boulder', 1))


AUNT = {
    'head': ['....bbbbB...', '...bbbbBBrR.', '..bbbbbbBBB.', '...hsssSSH..', '...hksskSH..', '...ssssSS...', '....sPPS....'],
    'down': ['..wwwwWWWv..', '.wwwwwWWWWv.', '.wwWWWWWWWv.', 'wwWsyyyosWvv', 'wwWnyyyonWvv', '.wWWyyyoWWv.', '..WWyyyoWv..', '....yyyo....', '....YYYO....', '....yyyo....', '....YYYO....', '....yyyo....', '....yy.o....'],
    'aside': ['..bbbb....', '.bbbbbBr..', 'bbbbbbBBB.', '.ssssShH..', '.kssssHH..', 'sssssSH...', '.PssSS....', '..wwwWW...', '.wwwwWWv..', '.wwwWWWWv.', 'nswwWWWWv.', 'yyswwWWWv.', 'yyo.wWWWv.', 'YYO..WWv..', 'yyo.......', 'YYO.......', 'yyo.......', 'YYO.......', 'y.o.......'],
}


def aunt(c, cx, g, side, look):
    """Somebody's aunt in her own armchair, going backwards, with her knitting. She'd rather see where she has been."""
    cloth = 'moss'
    key = {'b': C('midnight', 3), 'B': C('midnight', 2), 'r': C('red', 4), 'R': C('red', 2), 'h': C('silver', 4), 'H': C('silver', 3), 's': C('skin', 4), 'S': C('skin', 3), 'P': C('skin', 2), 'k': INK,
           'w': C('wine', 4), 'W': C('wine', 3), 'v': C('wine', 2), 'y': C('amber', 4), 'o': C('amber', 3), 'Y': C('amber', 3), 'O': C('amber', 2), 'n': C('silver', 4)}
    if side == 'edge':
        for x in (cx - 6, cx + 4):
            c.rect(x, g - 1, x + 1, g, C('timber', 2))
        slab(c, cx - 7, g - 8, cx + 6, g - 2, cloth, (4, 3, 2, 1))
        solid(c, box(c, cx + 2, g - 26, cx + 7, g - 4) | ellipse(c.h, c.w, cx + 4.5, g - 26, 3, 2.4), cloth, 3, 2)
        lay(c, lambda n: n.map(cx - 6, g - 26, AUNT['aside'][:14], key))
        lay(c, lambda n: (n.rect(cx - 5, g - 13, cx + 4, g - 11, C(cloth, 3)), n.rect(cx - 5, g - 13, cx + 4, g - 13, C(cloth, 5)), n.rect(cx - 5, g - 11, cx + 4, g - 11, C(cloth, 1))), line=(cloth, 0))
        lay(c, lambda n: n.map(cx - 7, g - 14, AUNT['aside'][12:], key))
        return
    if side == 'in':
        lay(c, lambda n: n.map(cx - 6, g - 31, AUNT['head'][:3], key, flip=look == 1))
    for x in (cx - 9, cx + 7):
        c.rect(x, g - 1, x + 1, g, C('timber', 2))
    m = box(c, cx - 9, g - 24, cx + 8, g - 2) | ellipse(c.h, c.w, cx - .5, g - 24, 9, 4)
    lay(c, lambda n: solid(n, m, cloth, 3, 2))
    if side == 'in':
        for x, y in ((cx - 5, g - 21), (cx, g - 21), (cx + 4, g - 21), (cx - 3, g - 15), (cx + 2, g - 15)):
            c.rect(x, y, x + 1, y, C(cloth, 1)); c.dot(x, y + 1, C(cloth, 5))
        return
    c.fill(box(c, cx - 6, g - 22, cx + 5, g - 9), cloth, 2)
    for x, t in ((cx - 11, 4), (cx + 7, 2)):
        lay(c, lambda n: (n.rect(x, g - 12, x + 3, g - 3, C(cloth, t - 1)), n.rect(x, g - 12, x + 3, g - 11, C(cloth, t + 1)), n.rect(x, g - 3, x + 3, g - 3, C(cloth, 1))), line=(cloth, 0))
    lay(c, lambda n: (n.map(cx - 6, g - 21, AUNT['down'], key, flip=look == 1), n.map(cx - 6, g - 28, AUNT['head'], key, flip=look == 1)), line=(cloth, 0))


# --- what is longer than they are goes over a shoulder, along the way they walk: (x, y) of its two ends, a way, from MID and GROUND
ALONG = {'front': ((8, -46), (9, -6)), 'side': (((-34, -17), (26, -19))), 'back': ((-9, -2), (-8, -42)), 'quarter': ((-20, -40), (22, -5)), 'away': ((-22, -6), (20, -41))}


def ladder_along(c, way):
    (x0, y0), (x1, y1) = ((MID + x, GROUND + y) for x, y in ALONG[way])
    up = way in ('front', 'back')
    dx, dy = (6, 0) if up else (0, 6)
    if up:
        x0, x1 = x0 - 3, x1 - 3
    n = 7
    for i in range(n):                                              # its rungs, then its rails
        k = (i + .5) / n
        x, y = round(x0 + (x1 - x0) * k), round(y0 + (y1 - y0) * k)
        c.line(x, y, x + dx, y + dy, C('oak', 4)); c.line(x + (not up), y + up, x + dx + (not up), y + dy + up, C('oak', 2))
    for ox, oy, t in ((0, 0, 4), (dx, dy, 3)):
        c.line(x0 + ox, y0 + oy, x1 + ox, y1 + oy, C('oak', t)); c.line(x0 + ox + up, y0 + oy + (not up), x1 + ox + up, y1 + oy + (not up), C('oak', t - 2))


def carpet_along(c, way):
    (x0, y0), (x1, y1) = ((MID + x, GROUND + y) for x, y in ALONG[way])
    n = 60
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    flat = way in ('side',)
    for i in range(n + 1):
        x, y = x0 + (x1 - x0) * i / n, y0 + 3 + (y1 - y0) * i / n + 2.2 * np.sin(np.pi * i / n) * (way != 'front' and way != 'back')
        band = (i // 4) % 5
        ramp, t = ('madder', 2) if band in (0, 1, 3) else ('gilt', 2) if band == 2 else ('woad', 1)
        m = ellipse(c.h, c.w, x, y, 4.4, 4.4)
        q = (yy - y) + (0 if flat else (xx - x) * .6)
        c.fill(m, ramp, t); c.fill(m & (q < -1.6), ramp, t + 1); c.fill(m & (q > 2), ramp, max(0, t - 1))
    for x, y, end in ((x0, y0 + 3, -1), (x1, y1 + 3, 1)):
        if (end > 0) == (way != 'back' and way != 'away'):          # the end that comes at us, rolled
            lay(c, lambda n: (n.fill(ellipse(c.h, c.w, x, y, 4.6, 4.6), 'pale', 3), n.fill(ellipse(c.h, c.w, x, y, 3.2, 3.2), 'madder', 1), n.fill(ellipse(c.h, c.w, x, y, 2, 2), 'pale', 2), n.fill(ellipse(c.h, c.w, x, y, .8, .8), 'madder', 0)))
    for k in (.3, .74):                                             # tied twice round
        x, y = round(x0 + (x1 - x0) * k), round(y0 + 3 + (y1 - y0) * k + 2 * (way not in ('front', 'back')))
        a, b = {'side': (0, 4), 'quarter': (3, -3), 'away': (-3, -3)}.get(way, (4, 0))
        rope(c, (x - a, y - b), (x + a, y + b))


def ladder_out(c, cx, g, side, look):
    n = Cel(c.w, c.h)
    for i, y in enumerate(range(g - 36, g - 1, 6)):
        n.rect(cx - 4, y, cx + 3, y, C('oak', 4)); n.rect(cx - 4, y + 1, cx + 3, y + 1, C('oak', 2))
    for x, t in ((cx - 6, 4), (cx + 4, 3)):
        n.rect(x, g - 40, x, g, C('oak', t)); n.rect(x + 1, g - 40, x + 1, g, C('oak', t - 2))
    c.put(n, 0, 0)


def carpet_out(c, cx, g, side, look):
    """Stood on its end, and it would rather lie down."""
    for y in range(g - 38, g - 1):
        lean = int(round(1.6 * np.sin((g - y) / 13)))
        band = ((g - y) // 3) % 5
        ramp, t = ('madder', 2) if band in (0, 1, 3) else ('gilt', 2) if band == 2 else ('woad', 1)
        for x in range(-5, 5):
            c.dot(cx + x + lean, y, C(ramp, t + (x < -2) - (x > 1) - (x > 3 and t > 1)))
    for y, x in ((g - 12, 1), (g - 28, 1)):
        rope(c, (cx - 5 + x, y), (cx + 4 + x, y))
    lay(c, lambda n: (n.fill(ellipse(c.h, c.w, cx - .5, g - 38, 5, 2.4), 'pale', 3), n.fill(ellipse(c.h, c.w, cx - .5, g - 38, 3.4, 1.5), 'madder', 1), n.fill(ellipse(c.h, c.w, cx - .5, g - 38, 1.6, .7), 'pale', 2)))
    for x in range(cx - 5, cx + 5, 2):
        c.rect(x, g - 1, x, g, C('pale', 3))


THINGS = {  # what it is, how many looks it has, how deep it is from the side where it is square
    'cake': (cake, 2, 0), 'hen': (hen, 3, 0), 'clock': (clock, 2, 4), 'stove': (stove, 1, 0), 'mattress': (mattress, 1, 5), 'mirror': (mirror, 2, 2), 'bell': (bell, 1, 0),
    'cello': (cello, 2, 3), 'pies': (pies, 1, 4), 'locked': (locked, 2, 4), 'piglet': (piglet, 3, 0), 'goose': (goose, 3, 0), 'aunt': (aunt, 2, 0), 'pot': (pot, 1, 0), 'hive': (hive, 2, 0),
    'bottles': (bottles, 2, 0), 'tub': (tub, 1, 0), 'door': (door, 1, 2), 'bust': (bust, 2, 0), 'ladder': (ladder_out, 1, 0), 'carpet': (carpet_out, 1, 0),
}
LONG = {'ladder': ladder_along, 'carpet': carpet_along}
TIED = {'clock': (5, 7, 21), 'stove': (10, 8, 17), 'mirror': (11, 9, 22), 'cello': (8, 5, 20), 'door': (9, 12, 24), 'tub': (12, 9, 22), 'bell': (7, 9, 9), 'locked': (9, 7, 7)}   # roped: half its width there, and how high


def deep(c, by, right):
    """What is square shows its flank too, going back from its face: as its own edge goes, two tones down."""
    face, out = c.c.copy(), c.c.copy()
    for k in range(1, by + 1):
        sx, sy = (k if right else -k), -((k + 1) // 2)
        gone = move(face, sx, sy, -1)
        out = np.where((out < 0) & (gone >= 0), shift(gone, -1 if not right else -2), out)
    c.c = np.where(face >= 0, face, out)


def shelf(c, cx, g, way):
    """The courier's frame: two poles of ash and a shelf, worn by other backs before theirs."""
    half = {'side': 4, 'quarter': 6, 'away': 6}.get(way, 8)
    if way == 'side':
        c.rect(cx + 5, g - 20, cx + 6, g + 1, C('oak', 3)); c.rect(cx + 5, g - 20, cx + 5, g + 1, C('oak', 4))
    elif way in OVER:
        for x in (cx - half + 1, cx + half - 3):
            c.rect(x, g - 18, x + 1, g + 1, C('oak', 3)); c.rect(x, g - 18, x, g + 1, C('oak', 4))
        c.rect(cx - half + 1, g - 16, cx + half - 2, g - 15, C('oak', 3))
    c.rect(cx - half, g + 1, cx + half - 1, g + 2, C('oak', 3)); c.rect(cx - half, g + 1, cx + half - 1, g + 1, C('oak', 5)); c.rect(cx - half, g + 2, cx + half - 1, g + 2, C('oak', 1))


def carried(name, way, look):
    c = Cel(WIDE, HIGH)
    if name in LONG:
        LONG[name](c, way)
        ink(c)
        return c
    draw, _, depth = THINGS[name]
    dx, up = SHELF[way]
    g, cx = GROUND - up, MID + (-11 if way == 'side' else dx)
    side = {'front': 'in', 'quarter': 'in', 'side': 'edge'}.get(way, 'out')
    shelf(c, cx, g, way)
    n = Cel(WIDE, HIGH)
    draw(n, cx, g, side, look)
    if name in TIED and way != 'side':
        half, low, high = TIED[name]
        for y in {low, high}:
            rope(n, (cx - half, g - y), (cx - half // 2, g - y + 1), (cx + half // 2, g - y + 1), (cx + half - 1, g - y))
        if way in OVER:
            n.rect(cx - 1, g - low, cx, g - low + 3, C('pale', 2)); n.dot(cx - 1, g - low, C('pale', 4))
    if depth and way in ('quarter', 'away'):
        deep(n, depth, way == 'away')
    ink(n)
    c.put(n, 0, 0)
    ink(c)
    return c


def trimmed(cels):
    """All of them to one box, the hero's feet in it."""
    a = np.any([c.a for c in cels], axis=0)
    a[GROUND, MID] = True
    ys, xs = np.nonzero(a)
    x0, x1, y0, y1 = (int(v) for v in (xs.min() - 1, xs.max() + 1, ys.min() - 1, ys.max() + 1))
    out = []
    for c in cels:
        n = Cel(x1 - x0 + 1, y1 - y0 + 1)
        n.c, n.glow = c.c[y0:y1 + 1, x0:x1 + 1].copy(), c.glow[y0:y1 + 1, x0:x1 + 1].copy()
        out.append(n)
    return out, dict(foot=[int(MID - x0), int(GROUND - y0)], frames=len(out))


def standing(name, look):
    c = Cel(64, 64)
    THINGS[name][0](c, 32, 56, 'out', look)
    ink(c)
    return c


def straps(way):
    """Two bands of leather over the shoulders; from behind, the load hides them."""
    c = Cel(WIDE, HIGH)
    x, y = MID, GROUND - 40
    leather = lambda a, b, r, t: c.rect(x - 24 + a, y + b, x - 24 + a + 1, y + b + r, C('boot', t))
    if way == 'front':
        for a, t in ((19, 3), (27, 2)):
            leather(a, 24, 6, t); c.rect(x - 24 + a, y + 24, x - 23 + a, y + 24, C('boot', 4))
    elif way == 'side':
        for i, (a, b) in enumerate(((22, 24), (23, 25), (23, 26), (23, 27), (22, 28), (21, 29), (20, 30))):
            c.rect(x - 24 + a, y + b, x - 23 + a, y + b, C('boot', 4 if i == 0 else 3 if i < 4 else 2))
    elif way == 'quarter':
        for a, t in ((21, 3), (27, 2)):
            leather(a, 24, 6, t); c.rect(x - 24 + a, y + 24, x - 23 + a, y + 24, C('boot', 4))
    return c


def bob():
    """How the back moves, a place a column of the hero's sheet: [along, down, quarters turned], from how they stand."""
    out = {}
    for way in WAYS:
        rest = rig.pose(way, 0, 'medium')
        out[way] = []
        for column in range(rig.COLUMNS):
            p = rig.pose(way, column, 'medium') if rig.drawn(way, column) else rest
            out[way].append([int(p['lean']), int(p['top'] - rest['top']), int(p['turn'])])
    return out


# The three that get down, on their own feet and seen from the side: standing, its nose to what it likes, and two of running.
ON_FOOT = {
    'hen': (['.........rr..', '........rwwr.', '........wkwoo', 'Wv......wwrr.', 'wWv..wwwwwr..', '.wWwwwwwwwW..', '.WwwwWWwwWW..', '..WWWWWwWWv..', '...vWWWWvv...', '....vvvvv....', '.....o..o....', '.....o..o....', '....oO.oO....'],
            ['.............', '.............', 'Wv...........', 'wWv..www.....', '.wWwwwwwww...', '.WwwwWWwwwW..', '..WWWWWwWWwr.', '...vWWWWvvwwr', '....vvvvv.wkw', '.....o..o..wo', '.....o..o...o', '....oO.oO....', '.............'],
            ['.........rr..', 'Wv......rwwr.', 'wWv.....wkwoo', '.wW..www.wrr.', '..Wwwwwwwwr..', '..wwWWwwwwW..', '..WWWWWwWWW..', '...vWWWWWvv..', '....vvvvv....', '....o...oo...', '...oo.....o..', '..oO......oO.', '.............'],
            ['.............', '.........rr..', 'Wv..ww..rwwr.', 'wWv.wwW.wkwoo', '.wWwwwwwwwrr.', '.WwwwWWwwwr..', '..WWWWWwWWW..', '...vWWWWWvv..', '....vvvvv....', '......oo.....', '......oo.....', '.....oOoO....', '.............']),
    'piglet': (['............2.2.', '...........2332.', '.2..33333333332.', '2.233333333k33P4', '.2333333333334P4', '..33333333334444', '..3333333333222.', '..222333322222..', '..22.22..22.22..', '..2P.2P..2P.2P..'],
               ['................', '................', '.2..33333333....', '2.2333333333322.', '.23333333333332.', '..3333333333332.', '..33333333333k3.', '..22233332223334', '..22.22..22.2P4P', '..2P.2P..2P.2P..'],
               ['............2.2.', '.2.........2332.', '2...33333333332.', '.233333333333k3.', '..333333333334P4', '..33333333334P4.', '.2333333333222..', '.22.222222..222.', '22..........2P..', 'P...............'],
               ['................', '............2.2.', '2..........2332.', '.2..33333333332.', '..2333333333k34.', '..333333333334P4', '..33333333334P4.', '...33333332222..', '...222222222....', '....2P2P2P......']),
    'goose': (['............wwW.', '...........wwwWW', '...........wkwoO', '...........wwooO', '............wW..', '............wW..', '...........wwW..', '..........wwWW..', 'WW...wwwwwwwW...', '.WwwwwwwWWWWWv..', '..wwwWWWwwwWWv..', '..WwwwwwWWWWv...', '...vWWWWWWvv....', '.....vvvvv......', '......o..o......', '......o..o......', '.....oO.oO......'],
              ['................', '................', '................', '................', '................', '................', 'WW...wwwww......', '.Wwwwwwwwwwww...', '..wwwWWWwwwwwwW.', '..WwwwwwWWWWWwwW', '...vWWWWWWvv.wwW', '.....vvvvv....wW', '......o..o....wW', '......o..o...wkw', '.....oO.oO...woo', '..............OO', '................'],
              ['................', '................', '...........wwW..', '..........wwwkwo', '..........wwwoOO', '.........wwW....', '.WW.....wwW.....', '..Wwwwwwww......', '.wwwwWWWWWwv....', 'wwwwwwwwWWWv....', '.wwwWWWWWWv.....', '..vWWWWWvv......', '....vvvvo.......', '....o....oo.....', '...oo.....o.....', '..oO......oO....', '................'],
              ['................', '...........wwW..', '..........wwwkwo', '..........wwwoOO', '..w......wwW....', '.www....wwW.....', '.wwwww.wwW......', '..wwwwwwww......', '..WwwwwwWWwv....', '.WWwWWWWWWWv....', '..WWWWWWWWv.....', '...vvWWWvv......', '.....vvoo.......', '......oo........', '......oo........', '.....oOoO.......', '................']),
}
FEATHERS = {'w': C('plaster', 5), 'W': C('plaster', 4), 'v': C('plaster', 2), 'r': C('red', 3), 'k': INK}
COATS = {'hen': dict(FEATHERS, o=C('amber', 3), O=C('amber', 2)), 'goose': dict(FEATHERS, o=C('hair', 2), O=C('hair', 1)),
         'piglet': {'2': C('petal', 1), '3': C('petal', 2), '4': C('petal', 3), 'P': C('petal', 0), 'k': INK}}


def cart():
    """What the day's three stand on, on the square: the carrier's own, low, its shaft in the grass, a pane of the harness left over the end."""
    c = Cel(92, 34)
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    x0, x1, g = 18, 80, 28
    c.line(x0 + 2, g - 6, x0 - 11, g - 1, C(O, 3)); c.line(x0 + 2, g - 5, x0 - 11, g, C(O, 1))      # the shaft
    c.rect(x0 - 13, g - 2, x0 - 11, g, C('boot', 2))
    c.rect(x0, g - 14, x1, g - 8, C(O, 3))                                                               # its boards, across
    for i, x in enumerate(range(x0, x1, 7)):
        c.rect(x, g - 14, x, g - 8, C(O, 1)); c.rect(x + 1, g - 14, x + 6, g - 14, C(O, 5 if i % 3 else 4))
        c.fill((xx > x) & (xx < x + 7) & (yy > g - 14) & (yy <= g - 8), O, 4 if i % 3 == 1 else 3)
        c.rect(x + 3, g - 9, x + 3, g - 9, C(IRON, 2))
    for x, y, n in ((x0 + 9, g - 11, 3), (x0 + 30, g - 12, 4), (x0 + 47, g - 10, 3)):
        c.rect(x, y, x + n, y, C(O, 2))
    c.rect(x0 - 1, g - 7, x1 + 1, g - 5, C(O, 2)); c.rect(x0 - 1, g - 7, x1 + 1, g - 7, C(O, 5)); c.rect(x0 - 1, g - 5, x1 + 1, g - 5, C(O, 1))
    for x in (x0 - 1, x0 + 30, x1):                                                                           # straps of iron
        c.rect(x, g - 7, x + 1, g - 5, C(IRON, 3)); c.dot(x, g - 7, C(IRON, 5))
    for x in (x0 + 11, x1 - 11):
        wheel(c, x, g - 4, 4.6, 4)
    ink(c)
    return done(c, (x0 + x1) / 2)


def on_foot(name, rows):
    c = Cel(24, 24)
    c.map(4, 22 - len(rows), rows, COATS[name])
    ink(c)
    return c


def pieces():
    out = {}
    for name, (_, looks, _) in THINGS.items():
        out[name] = done([standing(name, look) for look in range(looks)], 31.5)
        cels, facts = trimmed([carried(name, way, look) for look in range(looks) for way in WAYS])
        out[name + '_back'] = cels, dict(facts, **({'shoulder': True} if name in LONG else {}))
    for name, each in ON_FOOT.items():
        out[name + '_runs'] = [on_foot(name, rows) for rows in each], dict(foot=[12, 22], frames=len(each))
    cels, facts = trimmed([straps(way) for way in WAYS])
    for c in cels:
        if not c.a.any():
            c.dot(1, 1, INK)
    out['cart'] = cart()
    out['straps'] = cels, dict(facts, ways=list(WAYS), over=list(OVER), bob=bob())
    return out


if __name__ == '__main__':
    pack('loads', pieces(), sys.argv[1] if len(sys.argv) > 1 else WORLD)
