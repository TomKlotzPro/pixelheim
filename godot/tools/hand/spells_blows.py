"""What a blade, a fist and a claw leave on a foe, by our own hand (spells.py's word on a family; needs numpy and Pillow).

Every mark is made of strokes: a curve with a belly, hottest on its leading edge, cooling behind it. A blow's first frame is
already the hit, its second the biggest, then it breaks into slivers that travel, thin and go out.
"""
import numpy as np
from kit import C, INK, Cel, move


def arc(cx, cy, rx, ry, a0, a1):
    """A path along an ellipse, in degrees clockwise from the right. `out`: px further out."""
    def path(u, out=0):
        a = np.radians(a0 + (a1 - a0) * u)
        return cx + (rx + out) * np.cos(a), cy + (ry + out) * np.sin(a)
    return path


def line(x0, y0, x1, y1, bow=0):
    """A path from a point to another, bowed by `bow` px to its left. `out`: px further to that side."""
    long = max(np.hypot(x1 - x0, y1 - y0), .01)
    nx, ny = (y1 - y0) / long, (x0 - x1) / long
    def path(u, out=0):
        b = bow * 4 * u * (1 - u) + out
        return x0 + (x1 - x0) * u + nx * b, y0 + (y1 - y0) * u + ny * b
    return path


def stroke(cel, path, u0, u1, wide, codes, peak=.6, out=0, both=False, cool=.3, bands=(.5, .74, .9), blunt=.8, notches=()):
    """One stroke along `path` from `u0` (its tail) to `u1` (its head), `wide` px at its belly, which is `peak` of the way.
    It thickens to the inside of the path (`both`: to either side), `codes` from the hottest: across it, and `cool` of them
    down its tail. `blunt`: under 1 it keeps its body long, over 1 it is all point. `notches`: (where, how long, how deep) it
    is chipped, all shares of it."""
    if u1 <= u0:
        return np.zeros((cel.h, cel.w), bool)
    u = np.linspace(u0, u1, 260)
    x, y = path(u, out)
    tx, ty = np.gradient(x), np.gradient(y)
    n = np.maximum(np.hypot(tx, ty), 1e-6)
    yy, xx = np.mgrid[0:cel.h, 0:cel.w]
    far = (xx[..., None] - x) ** 2 + (yy[..., None] - y) ** 2
    k = far.argmin(-1)
    d = np.sqrt(far.min(-1))
    side = ((xx - x[k]) * -ty[k] + (yy - y[k]) * tx[k]) / n[k]
    way = k / 259
    belly = wide * np.sin(np.pi / 2 * np.where(way < peak, way / peak, (1 - way) / (1 - peak)).clip(0, 1)) ** blunt
    for where, span, deep in notches:
        belly = belly * (1 - deep * (1 - np.abs(way - where) / span).clip(0, 1))
    if both:
        body, q = np.abs(side) <= belly / 2, np.abs(side) / np.maximum(belly / 2, .5)
    else:
        body, q = (side >= -.5) & (side <= belly - .5), (side + .5) / np.maximum(belly, 1)
    mask = (body & (np.abs(d - np.abs(side)) < .5)) | hair(cel, x, y, tx, ty)
    tone = np.digitize(np.where(belly < 1.5, 1.4 * cool * (1 - way), q.clip(0, 1)) + cool * (1 - way), bands).clip(0, len(codes) - 1)
    for j, code in reversed(list(enumerate(codes))):  # one light: where two strokes meet the hotter stays
        tone = np.where(cel.c == code, np.minimum(tone, j), tone)
    cel.c = np.where(mask, np.asarray(codes)[tone], cel.c)
    return mask


def hair(cel, x, y, tx, ty):
    """A curve one pixel thin: a pixel a column where it lies flat, a pixel a row where it stands."""
    best = {}
    for px, py, flat in zip(x, y, np.abs(tx) >= np.abs(ty)):
        i, j = int(np.floor(px + .5)), int(np.floor(py + .5))
        key, off = ((flat, i, j // 3), abs(px - i)) if flat else ((flat, j, i // 3), abs(py - j))
        if key not in best or off < best[key][0]:
            best[key] = (off, i, j)
    m = np.zeros((cel.h, cel.w), bool)
    for _, i, j in best.values():
        if 0 <= i < cel.w and 0 <= j < cel.h:
            m[j, i] = True
    return m


def shard(cel, x, y, angle, long, wide, codes, peak=.35):
    """A sliver flying out along `angle`: its blunt end first, its tail towards where it comes from."""
    a = np.radians(angle)
    return stroke(cel, line(x - np.cos(a) * long / 2, y - np.sin(a) * long / 2, x + np.cos(a) * long / 2, y + np.sin(a) * long / 2),
                  0, 1, wide, codes, 1 - peak, both=True)


def deepen(cel, codes, code):
    """The edge away from the light, where it is one of `codes`, goes deeper: a pale blow still reads on snow."""
    air = ~cel.a
    cel.c = np.where(np.isin(cel.c, codes) & (move(air, -1, 0, True) | move(air, 0, -1, True)), code, cel.c)


def flip(cel):
    cel.c = cel.c[:, ::-1].copy()


def at(i, *values):
    """The value a hand gave frame `i` (the last one holds)."""
    return values[min(i, len(values) - 1)]


def reel(n, w, h, draw):
    """`n` frames of `draw(cel, i)`, no pixel left alone."""
    out = []
    for i in range(n):
        cel = Cel(w, h)
        draw(cel, i)
        near = sum(move(cel.a, dx, dy).astype(int) for dx in (-1, 0, 1) for dy in (-1, 0, 1))
        cel.c = np.where(near > 1, cel.c, -1)
        out.append(cel)
    return out


def tones(*names):
    """Codes from words: 'flame4 gold2'."""
    return [C(n[:-1], int(n[-1])) for n in ' '.join(names).split()]


def slivers(cel, path, k, bits, codes, travel=.12, away=3):
    """What a cut breaks into, `k` from 0 to 1: (where, half its length, its width) along `path`, sliding on and out as they
    thin. What the blade left first goes first."""
    for where, half, wide in bits:
        old = k * (1 + 1.2 * max(0, .7 - where))
        if old < 1.05:
            mid, half = where + travel * k, half * (1 - min(old, 1) * .7)
            stroke(cel, path, mid - half, mid + half, max(wide * (1 - old), 1), codes, out=away * k, cool=0)


def sparks(cel, x, y, k, thrown, codes, falls=0):
    """Thrown from a point: (angle, how far, how long), fast then slow, `falls` px pulled down by the end."""
    for angle, far, long in thrown:
        a, go = np.radians(angle), far * (1 - (1 - k) ** 2)
        shard(cel, x + np.cos(a) * go, y + np.sin(a) * go + falls * k * k, angle + falls * k * (2 if np.cos(a) > 0 else -2),
              max(long * (1 - k * .7), 1.5), 1.6, codes)


def lick(cel, x0, x1, ground, high, wide, codes):
    """A tongue that runs along the ground from `x0`, flat under it, and lifts its point at `x1`, cooler there."""
    left = x1 < x0
    def path(u, out=0):
        v = u if left else 1 - u
        return x0 + (x1 - x0) * v, ground - high * v ** 2.2 - out
    return stroke(cel, path, 0, 1, wide, codes, .3 if left else .7, cool=-.3 if left else .3, bands=(.3, .55, .75, .9))


def spilt(cel, age, lasts, tongues, ground, codes):
    """What is spilt along the ground: (from, to, how high, how wide, how late), running out, thinning, cooling."""
    for x0, x1, high, wide, late in tongues:
        if 0 <= age - late < lasts:
            k = (age - late) / lasts
            root, tip = x0 + (x1 - x0) * .8 * k, x0 + (x1 - x0) * min(1, .7 + .3 * (age - late))
            lick(cel, root, tip, ground, high * (1 - k * .6), max(wide * (1 - k), 1), codes[min(int(k * len(codes)), len(codes) - 2):])


# ---- a landed blow ----
LIGHT = tones('flame4 flame3 gold3 gold2')


def impact(cel, i):
    """The point struck, white hot, and what flies from it the way the blow went (to the right, a little up): one long streak,
    three short. Every landed blow of the game plays it, so its pixels are placed by hand."""
    cel.map(0, (4, 3, 2)[i], (('......................cc',
                               '....................cbb.',
                               '...................bab..',
                               '.................baab...',
                               '..........c....cbaab....',
                               '.........cb...baaab.....',
                               '.........bb.cbaaab......',
                               '........babbaaaab.......',
                               '.......baaaaaaab........',
                               '......baaaaaaabbbbcc....',
                               '.....baaaaaaaaabbc......',
                               '.....baaaaaabc..........',
                               '......baaaabbbc.........',
                               '.......bbbc.cbbc........',
                               '..............cc........'),
                              ('......................bb',
                               '....................bab.',
                               '..........c.......baab..',
                               '.........cb.....baaab...',
                               '.........bc...cbaaab....',
                               '.........c....baab......',
                               '..............bb........',
                               '........................',
                               '........................',
                               '.........cbb..cbaabbcc..',
                               '.......cbaac...cccc.....',
                               '......baabc.............',
                               '....cbabc...............',
                               '....cbc......c..........',
                               '.............cbc........',
                               '..............cbbc......',
                               '................cc......'),
                              ('......................cc',
                               '..........d.........cbc.',
                               '.........dc........cbc..',
                               '.........d........cc....',
                               '........................',
                               '........................',
                               '........................',
                               '........................',
                               '........................',
                               '...................cccd.',
                               '........................',
                               '........................',
                               '........................',
                               '........................',
                               '........................',
                               '........................',
                               '................cc......',
                               '.................dc.....',
                               '..................d.....'))[i], dict(zip('abcd', LIGHT)))
    deepen(cel, LIGHT[1:], LIGHT[3])


# What a great blow throws: the angle, how far, how long, how broad.
THROWN = ((-30, 22, 16, 5), (150, 13, 11, 4), (62, 16, 10, 3.4), (-112, 17, 11, 3.6), (12, 18, 9, 2.8), (-68, 19, 8, 2.4), (196, 14, 8, 2.6), (100, 14, 7, 2.2))


def great_impact(cel, i):
    """A finisher's, a crit's or the one that fells: a glint across the point struck, longest the way the blow went, that opens
    and throws its slivers, a bow of force ahead of it."""
    x, y, k = 20, 26, (i - 1) / 4
    if i < 2:
        for angle, long, wide in ((60, (15, 10), (4.6, 2.6)), (-30, (24, 27), (7, 4.6))):  # across, then along; each a spindle
            for side, share in ((0, 1.15), (180, .75)):
                a = np.radians(angle + side)
                shard(cel, x + np.cos(a) * long[i] * share / 2, y + np.sin(a) * long[i] * share / 2, angle + side, long[i] * share, wide[i], LIGHT, .88)
        cel.fill(np.hypot(*(np.mgrid[0:48, 0:48] - np.array([y, x])[:, None, None])) < (4.2, 2.8)[i], 'flame', 4)
    if i:
        for angle, far, long, wide in THROWN[4:] if i == 1 else THROWN:
            a, go = np.radians(angle), 6 + far * (1 - (1 - k) ** 2)
            shard(cel, x + np.cos(a) * (go + 5 * (i == 1)), y + np.sin(a) * (go + 5 * (i == 1)), angle, max(long * (1.1 - k), 1.6), max(wide * (1 - k), 1), LIGHT[at(i, 0, 0, 0, 1, 2):], .5)
    if 0 < i < 4:
        stroke(cel, arc(x, y, 14 + 4 * i, 14 + 4 * i, -82 + 6 * i, 22 - 6 * i), 0, 1, (0, 3.2, 2.2, 1)[i], LIGHT[at(i, 0, 1, 1, 2):], .5, cool=0)
    deepen(cel, LIGHT[1:], LIGHT[3])


# ---- blades ----
STEEL = tones('plaster5 flame3 copper3 chest1')
COLD = tones('plaster5 hoar3 hoar1 hoar0')
RAW = tones('plaster5 flame3 ember4 ember2 ember0')


def slash(cel, i):
    """A sword's skill: one crescent from the shoulder down across the body."""
    path = arc(9.5, 9.5, 16, 16, -28, 118)
    if i < 4:
        for out, a, b, code in ((-7.6, .2, .74, 1), (-10.4, .36, .66, 2)):  # its wake
            stroke(cel, path, a + .13 * i, b + .08 * i, 1, [STEEL[min(code + i // 2, 3)]], out=out)
        tail, head, wide = at(i, (.04, .86, 5.4), (0, 1, 6.6), (.26, 1.02, 4.6), (.46, 1.05, 3.2))
        stroke(cel, path, tail, head, wide, STEEL)
    else:
        slivers(cel, path, (i - 3) / 4, ((.4, .09, 2.4), (.66, .15, 3.4), (.88, .08, 3)), at(i - 4, STEEL[1:], STEEL[2:3]))


def cleave(cel, i):
    """A sweep at the height of the belt, right to left, seen a little from above: thick where it passes before the foe."""
    path = arc(23.5, 6, 22.5, 20, 2, 178)
    if i < 4:
        for out, a, b, code in ((-9.6, .2, .78, 1), (-12.6, .34, .68, 2)):
            stroke(cel, path, a + .11 * i, b + .06 * i, 1, [COLD[min(code + i // 2, 3)]], out=out)
        tail, head, wide = at(i, (.02, .82, 6), (0, 1, 7.6), (.28, 1, 5.2), (.5, 1, 3.4))
        stroke(cel, path, tail, head, wide, COLD, peak=.54)
    else:
        slivers(cel, path, (i - 3) / 4, ((.38, .1, 2.6), (.6, .13, 3.8), (.84, .08, 3)), at(i - 4, COLD[1:], COLD[2:3]), away=2, travel=.08)


def crude_slash(cel, i):
    """An axe's: short, thick, chipped all along its back. It bites the ground, which spits fire and sparks the way it fell."""
    path = arc(10, 20, 21, 24, -56, 64)
    if i < 3:
        tail, head, wide = at(i, (.08, 1, 9), (0, 1, 12), (.22, 1, 9))
        chipped = ((.3, .06, .7), (.52, .09, .5), (.72, .05, .7))
        stroke(cel, path, tail, head, wide, RAW, peak=.7, notches=chipped, blunt=.62, bands=(.42, .56, .74, .9))
    elif i < 7:
        k = (i - 2) / 5
        for where, half, w in ((.14, .1, 4), (.4, .1, 7), (.62, .08, 6), (.87, .11, 8)):  # it breaks where it was chipped
            where, half = where + .1 * k, half * (1 - .6 * k)
            stroke(cel, path, where - half, where + half, w * (1 - k) ** 1.4, at(i - 3, RAW[1:], RAW[2:], RAW[2:], RAW[3:]), out=2 * k, cool=0, blunt=.6)
    spilt(cel, i - 1, 6, ((22, 1, 6, 6, 0), (22, 34, 2.4, 3.6, 1)), 47, RAW[1:])
    spilt(cel, i - 1, 3, ((19, 6, 14, 5, 0), (12, 3, 9, 3, 1)), 47, RAW[1:4])
    if i > 1:
        sparks(cel, 18, 42, (i - 1) / 7, ((-164, 18, 5), (-138, 20, 4), (-112, 15, 4), (-30, 15, 4)), at(i - 2, RAW[:3], RAW[1:3], RAW[1:3], RAW[2:]), falls=8)


def quad_slash(cel, i):
    """Four cuts one after the other, no two swung the same way; each is gone soon after the next lands. The last, flat, is the
    heaviest, and the only one that is seen to break."""
    for j, (ends, bow, wide) in enumerate((((26, 2, 2, 19), 5, 4.8), ((3, 5, 28, 29), 3, 5.2), ((4, 30, 28, 3), 3, 5.4), ((31, 21, 0, 14), 7, 7))):
        age, path = i - j * 2, line(*ends, bow)
        if 0 <= age < 3:
            tail, head, w = at(age, (0, .92, .8), (0, 1, 1), (.34, 1.02, .6))
            stroke(cel, path, tail, head, wide * w, at(age, COLD, COLD, COLD[1:]), peak=.56)
        elif age == 3 or j == 3 < age:
            bits = ((.3, .09, 2.2), (.58, .15, 3), (.92, .08, 2.4))[0 if j == 3 else 1:]  # none where the next cut crosses
            slivers(cel, path, (age - 2) / 4, bits, at(age - 3, COLD[1:], COLD[2:3]), travel=.14, away=1)


# ---- a fist ----
KNOCK = tones('plaster5 amber5 amber4 amber2')


def punch(cel, i):
    """The knock itself, no fist: the air it squeezed, a heavy cap at first with three uneven streaks behind it, then two bows
    that go on through the body to the right."""
    x, y, way = 8, 16, -8
    for row, x0, x1 in ((9, 4, 9), (14, -2, 8), (20, 1, 8)):
        if x0 + 6 * i < x1 + i:  # they go out from behind
            stroke(cel, line(x0 + 6 * i, row, x1 + i, row - .8), 0, 1, 2.4 - .8 * i, KNOCK[i:3], peak=.8, both=True, cool=4, bands=(1.8, 3.2))
    for late, turned, bows in ((0, 0, ((11.4, 64, 8.8), (15, 62, 7.4), (18, 48, 5.4), (20.8, 38, 3), (22, 28, 1.4), (22.6, 12, 1))),
                               (1, 13, ((7, 66, 4.4), (11.6, 46, 4), (14.6, 34, 2.4), (16.4, 24, 1.2), (17, 10, 1)))):
        if 0 <= i - late < len(bows):
            far, half, wide = bows[i - late]
            stroke(cel, arc(x, y, far, far, way + turned - half, way + turned + half), 0, 1, wide, KNOCK[at(i, 0, 0, 0, 1, 2):], peak=.44, cool=0, blunt=.6)


# ---- the back alley ----
NIGHTSHADE = tones('plaster5 lilac3 umbra2 umbra0')


def backstab(cel, i):
    """In under the ribs and out: a needle of steel, and the gleam that runs up it and leaves by the point. It goes up by one
    for one along, so its edges are clean: lit on the left, deep on the right."""
    path = line(2, 30, 26, 6)
    white, lit, violet, deep = NIGHTSHADE
    if i < 5:
        for out, a, b in ((4.3, .06, .42), (-4.3, .2, .62)):
            stroke(cel, path, a + .15 * i, b + .09 * i, 1, [at(i, lit, violet, violet, deep)], out=out)
    if i < 4:
        tail, wide, peak = at(i, (0, 4.2, .78), (0, 5.6, .78), (.3, 4.6, .7), (.5, 3.8, .5))
        needle = stroke(cel, path, tail, 1.02, wide, [at(i, white, white, lit)], peak=peak, both=True, blunt=1)
        cel.c = np.where(needle & ~move(needle, 1, 0), at(i, lit, lit, violet), cel.c)
        cel.c = np.where(needle & ~move(needle, -1, 0), violet, cel.c)
        cel.c = np.where(move(needle, 1, 0) & ~needle, deep, cel.c)
    if i < 3:
        for n in range(3):  # its point
            cel.dot(26 + n, 6 - n, at(i, lit, white, lit))
    if i > 1:
        where, half, w = at(i - 2, (.54, .12, 2.8), (.76, .12, 2.6), (.94, .19, 2), (1.05, .14, 1.6), (1.14, .08, 1))
        gleam = stroke(cel, path, where - half, where + half, w, [white], peak=.5, both=True)
        if i > 3:
            cel.c = np.where(move(gleam, 1, 0) & ~gleam, violet, cel.c)


VENOM = tones('plaster5 fel3 fel2 fel1 fel0')
DROP = (('bb.', '.c.'),  # it swells under the wet edge, stretches its thread...
        ('bb.', 'ab.', 'abb', 'bbc', '.c.'),
        ('.b.', '.b.', '.b.', '.a.', 'abb', 'bbc', '.c.'),
        ('.a.', 'abb', 'bbc', '.c.'),  # ...lets go...
        ('b..a..', '.bbbbc'),  # ...and flattens on the ground
        ('.bbc..',))
GROUND = 29


def drip(cel, x, y, age):
    key = {'a': VENOM[1], 'b': VENOM[2], 'c': VENOM[4]}
    if age < 3:
        cel.map(x - 1, y, DROP[age], key)
        return
    fall, splash = y + 4 * (age - 1), (GROUND - 4 - y) // 4 + 2  # the frame it is down
    if age < splash:
        cel.map(x - 1, min(fall, GROUND - 4), DROP[3], key)
        if age == 3:
            cel.map(x - 1, y, ('.b.', '.c.'), key)
    elif age - splash < 2:
        rows = DROP[4 + age - splash]
        cel.map(x - 2, GROUND - len(rows), rows, key)


def poison_slash(cel, i):
    """A cut the other way, and what the blade carried gathers under it, hangs and drops."""
    path = arc(11, 5, 16, 16, -20, 116)
    if i < 5:
        tail, head, wide = at(i, (.04, .88, 5), (0, 1, 6.2), (.1, 1, 4.8), (.16, .98, 3.8), (.24, .95, 2.6))
        stroke(cel, path, tail, head, wide, at(i, VENOM, VENOM, VENOM[1:]), bands=(.36, .6, .82, .94))
    elif i < 8:  # the wet line it left, drying from where it began
        stroke(cel, path, *at(i - 5, (.3, .94), (.42, .9), (.56, .82)), 1, VENOM[at(i - 5, 2, 3):][:1])
    wet = Cel(cel.w, cel.h)
    for u, late in ((.32, 3), (.5, 2), (.7, 4), (.89, 2)):
        if i >= late:
            x, y = (round(float(v[0])) for v in path(np.array([u])))
            drip(wet, x, y + 1, i - late)
    wet.outline(VENOM[4])  # green on grass, it shows by its dark rim
    cel.put(wet, 0, 0)
    flip(cel)


# ---- claws ----
GASH = tones('plaster5 flame3 flame1 red2 red0')
PAW = (((13, 4, 4, 19), 1, 3.4), ((20, 2, 8, 26), 0, 4.8), ((26, 5, 15, 29), 0, 4.8), ((30, 13, 23, 28), 1, 3.4))


def claw(cel, i):
    """A paw's four gashes, the outer ones shorter."""
    for ends, lag, w in PAW:
        tail, head, wide = at(i, (0, .84 - .16 * lag, .85), (0, 1, 1), (.06, 1, .8), (.16, 1, .55), (.34, .98, .4), (.56, .94, .3), (.7, .9, .2))
        stroke(cel, line(*ends, -2.5), tail, head, w * wide, at(i, GASH, GASH, GASH[1:], GASH[2:], GASH[3:]), peak=.55, both=True, cool=.12)
    if i < 3:
        cel.outline()
        round_ = sum(move(cel.c == INK, *d).astype(int) for d in ((1, 0), (-1, 0), (0, 1), (0, -1)))
        cel.c = np.where(~cel.a & (round_ > 2), INK, cel.c)  # no pinhole where two lines meet


SHADE = tones('votive4 votive3 umbra2 votive1 gloom0')


def dark_claws(cel, i):
    """The same from the dark: slits that open on nothing, lit down one side, and take their time to close."""
    pale, lit, violet, deep, dark = SHADE
    for ends, lag, w in PAW:
        tail, head, wide = at(i, (0, .86 - .16 * lag, .8), (0, 1, 1.05), (.02, .98, 1.05), (.05, .95, .95), (.1, .9, .8), (.16, .84, .64), (.24, .76, .48), (.32, .68, .3), (.4, .6, .2))
        slit = stroke(cel, line(*ends, -2.5), tail, head, w * wide + .6, [at(i, pale, dark, dark, dark, dark, dark, deep)], peak=.5, both=True)
        cel.c = np.where(slit & ~move(slit, -1, 0), at(i, violet, lit, violet, violet, violet, deep), cel.c)
        cel.c = np.where(slit & ~move(slit, 1, 0), at(i, lit, pale, lit, lit, lit, violet), cel.c)
    flip(cel)


# ---- the light's own ----
DAWN = tones('flame4 crown4 crown3 crown2 crown1')


def sword(cel, x, lit):
    """The great sword, its point down at row 45: a blade with a ridge, a guard that droops, a grip, a pommel."""
    key = dict(zip('abcde', lit))
    cel.map(x - 9, 0, ('........bbb........',
                       '.......babcd.......',
                       '.......bbccd.......',
                       '........ccd........',
                       '.........c.........',
                       '........bcd........',
                       '........bcd........',
                       '........ddd........',
                       '........bcd........',
                       '........bcd........',
                       '.bb....aaaaa....bb.',
                       'babbbaaaabbbbbbbbcd',
                       'cccccccbbbcccccccdd',
                       '.dd...ddcccdd...dd.'), key)
    for y in range(14, 46):  # it narrows by steps to its point
        cel.map(x - 3, y, ('dbbaccd' if y < 31 else '.dbacd.' if y < 40 else '..bad..' if y < 44 else '...a...',), key)


def divine_sword(cel, i):
    """A great sword of light, planted in the foe: it stands an instant, a gleam runs down it, it flares, then thins to a line and
    goes back up the way it came."""
    x, a, b, c, d, _ = 24, *DAWN
    dx, rows = np.arange(48)[None] - x, np.arange(48)[:, None]
    if i < 8:
        sword(cel, x, at(i, [a, a, a, c], [a, a, b, c], DAWN, DAWN, DAWN, DAWN, DAWN, [a, a, a, c]))
    if 2 < i < 7:
        gleam = (rows + dx - 14 - 9 * (i - 3)).clip(-1, 9)
        cel.c = np.where((gleam >= 0) & (gleam < 4) & (np.abs(dx) < 3) & cel.a, a, cel.c)
    spilt(cel, i, 4, ((22, 0, 1.6, 4, 0), (28, 44, 1, 2.8, 1)), 45, DAWN[:3])
    if i > 7:
        k = i - 8
        top, foot, wide = ((2, 40, 4.4), (0, 31, 3.2), (0, 21, 2.2), (1, 11, 1))[k]  # the blade, drawn up into its hilt
        stroke(cel, line(x, foot, x, top), 0, 1, wide, [DAWN[:4], DAWN[:4], DAWN[1:4], DAWN[2:4]][k], peak=.45, both=True, cool=.5, blunt=.7)
        if k < 2:  # its guard, parted
            for near, far in ((-4 - 3 * k, -9 - k), (4 + 2 * k, 8 + k)):
                stroke(cel, line(x + near, 11, x + far, 11), 0, 1, 2 - k, DAWN[k:k + 3], peak=.3, both=True)


SPELLS = {
    'impact': {'frames': reel(3, 24, 24, impact), 'fps': 16, 'glow': False, 'at': [8, 14], 'way': 'turn'},
    'great_impact': {'frames': reel(5, 48, 48, great_impact), 'fps': 18, 'glow': False, 'at': [20, 26], 'way': 'turn'},
    'slash': {'frames': reel(8, 32, 32, slash), 'fps': 18, 'glow': False, 'at': [17, 17], 'way': 'side'},
    'cleave': {'frames': reel(8, 48, 32, cleave), 'fps': 18, 'glow': False, 'at': [24, 19], 'way': 'side'},
    'crude_slash': {'frames': reel(8, 40, 48, crude_slash), 'fps': 17, 'glow': False, 'at': [21, 33], 'way': 'side', 'ground': 13},
    'quad_slash': {'frames': reel(11, 32, 32, quad_slash), 'fps': 20, 'glow': False, 'way': 'side'},
    'punch': {'frames': reel(6, 32, 32, punch), 'fps': 18, 'glow': False, 'at': [15, 16], 'way': 'turn'},
    'backstab': {'frames': reel(7, 32, 32, backstab), 'fps': 18, 'glow': False, 'way': 'side'},
    'poison_slash': {'frames': reel(10, 32, 32, poison_slash), 'fps': 18, 'glow': False, 'way': 'side'},
    'claw': {'frames': reel(7, 32, 32, claw), 'fps': 18, 'glow': False, 'way': 'side'},
    'dark_claws': {'frames': reel(9, 32, 32, dark_claws), 'fps': 14, 'glow': False, 'way': 'side'},
    'divine_sword': {'frames': reel(12, 48, 48, divine_sword), 'fps': 16, 'glow': False, 'at': [24, 32], 'ground': 14},
}
