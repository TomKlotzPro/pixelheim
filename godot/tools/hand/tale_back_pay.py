"""Seven envelopes, fifty years late: `python tale_back_pay.py` draws them and packs them as `tale_back_pay`. What each of
Greyhold's seven left at home, as it hangs there dusty and as it is kept once the pay has come (two frames); the envelope,
the quartermaster's list and the captain's slip, as the hero holds them; Dunn's four coppers; and the stone in the yard."""
import sys

from things_village import *

PAPERS = {'a': C('canvas', 1), 'b': C('canvas', 2), 'c': C('canvas', 3), 'd': C('canvas', 4), 'e': C('canvas', 5), 'r': C('red', 1), 'R': C('red', 2), 'Q': C('red', 3)}
# The pay's envelope put up beside the thing, as small as it is there.
NOTE = ['ddddddddd', 'decccccde', 'dcecccecd', 'dccereccd', 'dccRQcccb', 'dcccccccb', 'bbbbbbbbb']


def note(c, x, y):
    lay(c, lambda n: n.map(x, y, NOTE, PAPERS))


def ladle(after):
    """Iron, eighty rations to the scoop; the number is stamped in the bowl."""
    c, yy, xx = canvas(30, 40)
    up = 1 if after else 0
    c.rect(13, 5, 14, 24, C('iron', 2 + up)); c.rect(13, 5, 13, 24, C('iron', 3 + up))
    c.map(12, 2, ['.ii.', 'i..i', '...i', '..ii'], {'i': C('iron', 3 + up)})
    m = ellipse(40, 30, 13.5, 28, 6.2, 5.2)
    solid(c, m, 'iron', 2 + up)
    c.fill(ellipse(40, 30, 13.5, 27, 4.2, 2.8), 'iron', 1)
    for x in (11, 13, 15):  # eight, nought: a row of strokes, as a regiment counts
        c.rect(x, 26, x, 28, C('iron', 4 + up))
    if after:
        c.dot(10, 25, C('iron', 5)); c.dot(9, 27, C('iron', 5))
    ink(c)
    if after:
        note(c, 17, 9)
    return c


def cosy(after):
    """A stout teapot in a left-handed glove: the thumb is where the spout would like to be."""
    c, yy, xx = canvas(30, 30)
    def pot(n):
        ball(n, 14, 21, 7, 5.4, 'woad', (4, 3, 2, 1))
        rod(n, [(20, 21), (23, 18), (24, 16)], .8, 'woad', 3)
        for x, y in arc(6.5, 20.5, 3, 70, 290):
            n.dot(int(round(x)), int(round(y)), C('woad', 2))
    lay(c, pot)
    def glove(n):
        m = ellipse(30, 30, 14, 15, 6.4, 5) | (np.abs(xx - 14) < 6.5) & (yy >= 14) & (yy <= 19)
        solid(n, m, 'hide', 3)
        for i, x in enumerate((9, 12, 15, 18)):  # four fingers, standing
            tall = (9, 6, 6, 8)[i]
            n.rect(x, tall, x + 1, 13, C('hide', 4)); n.rect(x + 1, tall + 1, x + 1, 13, C('hide', 2)); n.dot(x, tall, C('hide', 5))
        n.rect(8, 18, 20, 19, C('madder', 3 if after else 2)); n.rect(8, 18, 12, 18, C('madder', 4 if after else 3))
    lay(c, glove)
    lay(c, lambda n: (n.rect(4, 12, 7, 13, C('hide', 4)), n.rect(4, 14, 8, 14, C('hide', 2)), n.dot(3, 11, C('hide', 5)), n.dot(4, 11, C('hide', 4))))
    return c


def curtain(after):
    """One man's spare cloak: a whole window's worth, and the hem still sweeps the sill."""
    c, yy, xx = canvas(56, 40)
    c.rect(3, 4, 50, 5, C('oak', 3)); c.rect(3, 4, 50, 4, C('oak', 4))
    c.rect(2, 3, 3, 6, C('oak', 4)); c.rect(51, 3, 52, 6, C('oak', 4))
    for x0, x1, foot in ((4, 15, 33), (38, 49, 35)):
        for x in range(x0, x1 + 1):
            t = (3, 4, 3, 2)[(x - x0) % 4] - (0 if after else 1)
            c.rect(x, 6, x, foot - (x - x0) % 4 // 2, C('madder', t))
        c.rect(x0, foot - 4, x1, foot - 4, C('amber', 3 if after else 2))  # the braid of the regiment
        for x in range(x0 + 1, x1, 4):
            c.rect(x, 3, x, 6, C('amber', 2))
    c.rect(4, 22, 15, 23, C('amber', 3 if after else 2)); c.rect(38, 22, 49, 23, C('amber', 3 if after else 2))
    # Mended once, in miner's blue.
    c.rect(42, 27, 45, 29, C('woad', 1)); c.dot(42, 27, C('woad', 2)); c.dot(45, 29, C('woad', 2))
    ink(c)
    if after:
        note(c, 22, 9)
    return c


def boot(after):
    """A right boot, never worn: two sticks live in it."""
    c, yy, xx = canvas(26, 42)
    lay(c, lambda n: rod(n, [(11, 30), (9, 12), (8, 8), (5, 6)], .9, 'oak', 3))
    lay(c, lambda n: rod(n, [(14, 30), (17, 9)], .9, 'hide', 3))
    lay(c, lambda n: ball(n, 17, 8, 2, 2, 'amber', (4, 3, 2, 1)))
    def leather(n):
        shaft = (xx >= 8) & (xx <= 16) & (yy >= 21) & (yy <= 35)
        foot = ellipse(42, 26, 15, 35.5, 7, 3.6) & (yy <= 37) & (xx >= 8)
        solid(n, shaft | foot, 'cocoa', 3 + after, 1)
        n.rect(8, 21, 16, 22, C('cocoa', 4)); n.rect(8, 23, 16, 23, C('cocoa', 1))
        n.rect(8, 38, 21, 38, C('soot', 2)); n.rect(8, 38, 10, 39, C('soot', 1))
        for y in (26, 29, 32):
            n.rect(13, y, 15, y, C('canvas', 3))
        if after:
            n.rect(10, 24, 10, 31, C('cocoa', 5)); n.rect(17, 34, 19, 34, C('cocoa', 5))
    lay(c, leather)
    return c


def bow(after):
    """A fiddle's bow on its nail, and no fiddle."""
    c, yy, xx = canvas(24, 42)
    c.rect(8, 3, 9, 4, C('iron', 3))
    rod(c, [(9, 5), (11, 14), (11, 24), (9, 34)], .7, 'umber', 4 if after else 3)
    c.line(8, 6, 7, 33, C('canvas', 4 if after else 3))
    c.rect(6, 31, 9, 34, C('soot', 2)); c.dot(7, 32, C('canvas', 5)); c.rect(8, 35, 9, 36, C('iron', 4))
    ink(c)
    if after:  # its four strings, coiled on the same nail
        for r in (3.4, 2.4):
            for x, y in arc(9, 9, r, 0, 360, 26):
                c.dot(int(round(x)), int(round(y)), C('amber', 4 if r > 3 else 2))
    return c


def whistle(after):
    """On its nail, on a red cord."""
    c, yy, xx = canvas(18, 26)
    c.rect(8, 2, 9, 3, C('iron', 4))
    c.line(8, 4, 5, 12, C('red', 3)); c.line(9, 4, 11, 12, C('red', 2))
    up = 1 if after else 0
    c.rect(4, 13, 12, 14, C('iron', 3 + up)); c.rect(4, 13, 12, 13, C('iron', 4 + up)); c.rect(3, 13, 3, 14, C('iron', 2))
    m = ellipse(26, 18, 10.5, 16, 3, 2.8)
    solid(c, m, 'iron', 3 + up); c.dot(10, 16, INK); c.dot(7, 14, INK)
    ink(c)
    return c


def mugs(after):
    """A small shelf and two mugs on it. One is worn; the other has never been used, until it is."""
    c, yy, xx = canvas(34, 34)
    plank(c, 3, 25, 30, 27, 3, O)
    for x in (6, 26):
        c.rect(x, 28, x + 1, 30, C(O, 2))
    def mug(n, x, ramp, t):
        n.rect(x, 16, x + 7, 24, C(ramp, t)); n.rect(x, 16, x + 1, 24, C(ramp, t + 1)); n.rect(x + 6, 17, x + 7, 24, C(ramp, t - 1))
        n.rect(x, 15, x + 7, 15, C(ramp, t + 1)); n.rect(x + 1, 16, x + 6, 16, C('cocoa', 1))
        n.rect(x + 8, 18, x + 9, 18, C(ramp, t)); n.rect(x + 9, 19, x + 9, 21, C(ramp, t - 1)); n.rect(x + 8, 22, x + 9, 22, C(ramp, t - 1))
    lay(c, mug, 5, 'hide', 2)
    lay(c, mug, 18, 'woad', 3)
    c.rect(5, 20, 12, 20, C('hide', 4)); c.rect(18, 19, 25, 20, C('canvas', 5))
    c.dot(9, 15, C('hide', 1)); c.dot(10, 15, C('hide', 1))  # the chip of the one that is used
    ink(c)
    if after:
        c.rect(19, 16, 24, 16, C('ember', 4))
        for x, y in ((21, 13), (21, 12), (22, 11), (22, 10), (21, 9), (21, 8), (23, 12), (24, 10), (24, 9), (23, 7)):
            c.dot(x, y, C('canvas', 5))
    return c


def coppers():
    c, _, _ = canvas(16, 10)
    for x, y in ((2, 4), (6, 5), (9, 3), (6, 2)):
        lay(c, lambda n: (n.rect(x, y, x + 2, y + 1, C('ember', 4)), n.dot(x, y, C('ember', 5)), n.rect(x + 1, y + 1, x + 2, y + 1, C('ember', 2))))
    return c


def envelope():
    """As the hero holds it: old paper, its flap down, the quartermaster's seal. The nickname is written by the game."""
    w, h = 78, 50
    c, yy, xx = canvas(w + 4, h + 4)
    m = (xx >= 2) & (xx < w + 2) & (yy >= 2) & (yy < h + 2)
    c.fill(m, 'canvas', 4)
    flap = m & (yy - 2 < 19 - np.abs(xx - 2 - w / 2) * 19 / (w / 2))
    c.fill(m & (yy > h - 1), 'canvas', 3); c.fill(m & (xx > w - 1), 'canvas', 3)
    c.fill(move(flap, 0, 1) & ~flap & m, 'canvas', 2)
    c.fill(flap, 'canvas', 5); c.fill(flap & (yy < 4), 'canvas', 4)
    # Fifty years behind a bench: a corner gone soft, a ring of damp.
    c.rect(2, 2, 3, 2, -1); c.dot(2, 3, -1); c.rect(w, h + 1, w + 1, h + 1, -1)
    for x, y in arc(69, 41, 8, 95, 250, 30):
        if m[int(round(y)), int(round(x))]:
            c.dot(int(round(x)), int(round(y)), C('canvas', 3))
    lay(c, ball, 2 + w / 2 - .5, 20, 6, 5.6, 'red', (4, 3, 2, 1), line=('red', 0))
    # A tower, pressed in the wax.
    c.map(38, 17, ['r.r.r', 'rrrrr', '.rrr.', '.rrr.', 'rrrrr'], {'r': C('red', 1)})
    ink(c)
    return c


def sheet(w, h, seed):
    """A torn slip of the same paper."""
    c, yy, xx = canvas(w + 4, h + 4)
    g = rng(seed)
    m = (xx >= 2) & (xx < w + 2) & (yy >= 2) & (yy < h + 2)
    for x in range(2, w + 2, 3):
        m[h + 1, x:x + int(g.integers(1, 4))] = False
    c.fill(m, 'canvas', 5)
    c.fill(m & ~move(m, -1, -1), 'canvas', 3); c.fill(m & (yy == 2 + h // 2), 'canvas', 4)
    ink(c)
    return c


def stone():
    """Seven names, and under each what they were called: a slab of the keep's own stone on a step for seven lamps."""
    c, yy, xx = canvas(74, 60)
    mid = 36.5
    slab = (np.abs(xx - mid) < 26) & (yy >= 12) & (yy <= 48) | ellipse(60, 74, mid, 13, 26, 9.5) & (yy <= 13)
    solid(c, slab, 'keep', 3, 1)
    # As it came out of the quarry: a lighter bed across it, a corner knocked off on the cart.
    c.fill(slab & (np.abs(yy - 33 + xx * .18) < 2.2), 'keep', 4)
    for x, y in ((61, 12), (62, 13), (61, 13), (62, 14), (62, 12), (60, 11), (61, 11)):
        c.dot(x, y, -1)
    c.line(60, 12, 61, 15, C('keep', 5))
    # The keep's tower over them, in what gilt there was.
    c.map(33, 7, ['t.t.t.t', 'ttttttt', '.ttTtt.', '.ttTtt.', 'ttttttt'], {'t': C('amber', 3), 'T': C('amber', 1)})
    # Two columns and a last one alone: a name cut deep, its lower edge in the light, and the smaller one under it.
    names = ((15, 17, 'dunn'), (40, 17, 'hask'), (15, 25, 'cobb'), (40, 25, 'ness'), (15, 33, 'orrin'), (40, 33, 'fitch'), (28, 41, 'tully'))
    g = rng(8)
    for x, y, name in names:
        at = x
        for _ in name:
            c.rect(at, y, at + 2, y + 1, C('keep', 1)); c.rect(at, y + 2, at + 2, y + 2, C('keep', 5))
            at += 4
        at, end = x, x + int(g.integers(13, 19))
        while at < end:
            run = int(g.integers(2, 5))
            c.rect(at, y + 4, min(at + run - 1, end), y + 4, C('keep', 1))
            at += run + 1
    def step(n):
        n.rect(5, 47, 68, 50, C('keep', 4)); n.rect(5, 47, 68, 47, C('keep', 5)); n.rect(5, 51, 68, 56, C('keep', 2)); n.rect(5, 56, 68, 56, C('keep', 1))
        for x in (24, 47):
            n.rect(x, 51, x, 56, C('keep', 1))
        n.map(5, 54, ['..g', 'ggGg', 'GGGgg'], {'g': C('moss', 3), 'G': C('moss', 2)})
    lay(c, step)
    ink(c)
    for x in (3, 64):
        tuft(c, x, 57, 3, 1)
    return c, dict(foot=[37, 57])


def two(draw, foot):
    return [draw(False), draw(True)], dict(foot=list(foot), frames=2)


if __name__ == '__main__':
    pieces = {
        'ladle': two(ladle, (13, 33)), 'cosy': two(cosy, (14, 26)), 'curtain': two(curtain, (27, 36)), 'boot': two(boot, (14, 39)),
        'bow': two(bow, (9, 37)), 'whistle': two(whistle, (9, 19)), 'mugs': two(mugs, (17, 31)),
        'coppers': (coppers(), dict(foot=[7, 8])), 'envelope': (envelope(), dict(foot=[41, 52])),
        'list': (sheet(88, 118, 3), dict(foot=[46, 120])), 'slip': (sheet(186, 64, 5), dict(foot=[95, 66])), 'stone': stone(),
    }
    pack('tale_back_pay', pieces, sys.argv[1] if len(sys.argv) > 1 else WORLD)
