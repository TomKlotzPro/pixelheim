"""What a blade, a fist and a claw leave on a foe, by our own hand (spells.py's word on a family; needs numpy and Pillow).

Every mark is made of strokes: a curve with a belly, hottest on its leading edge, cooling behind it. A blow's first frame is
already the hit, its second the biggest, then it breaks into slivers that travel, thin and go out.
"""
import numpy as np
from kit import C, Cel, move, poly


def arc(cx, cy, rx, ry, a0, a1, lean=0):
    """A path along an ellipse, in degrees clockwise from the right, the whole of it turned by `lean`. `out`: px further out."""
    def at(u, out=0):
        a, k = np.radians(a0 + (a1 - a0) * u), np.radians(lean)
        x, y = (rx + out) * np.cos(a), (ry + out) * np.sin(a)
        return cx + x * np.cos(k) - y * np.sin(k), cy + x * np.sin(k) + y * np.cos(k)
    return at


def line(x0, y0, x1, y1, bow=0):
    """A path from a point to another, bowed by `bow` px to its left. `out`: px further to that side."""
    long = max(np.hypot(x1 - x0, y1 - y0), .01)
    nx, ny = (y1 - y0) / long, (x0 - x1) / long
    def at(u, out=0):
        b = bow * 4 * u * (1 - u) + out
        return x0 + (x1 - x0) * u + nx * b, y0 + (y1 - y0) * u + ny * b
    return at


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
    tone = np.digitize(q.clip(0, 1) + cool * (1 - way), bands).clip(0, len(codes) - 1)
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


def ray(cel, cx, cy, angle, r0, r1, wide, codes, peak=.2, bow=0):
    """A tongue out of a burst, from `r0` to `r1` of its heart, broad at its root and fine at its end."""
    a = np.radians(angle)
    return stroke(cel, line(cx + np.cos(a) * r0, cy + np.sin(a) * r0, cx + np.cos(a) * r1, cy + np.sin(a) * r1, bow), 0, 1, wide, codes, peak,
                  both=True, cool=0)


def disc(cel, x, y, rx, ry, code):
    yy, xx = np.mgrid[0:cel.h, 0:cel.w]
    m = ((xx - x) / max(rx, .1)) ** 2 + ((yy - y) / max(ry, .1)) ** 2 <= 1
    cel.c = np.where(m, code, cel.c)
    return m


def ring(cel, cx, cy, rx, ry, wide, codes, a0=0, a1=360, lean=0, peak=.5, blunt=.5):
    """An arc of a shock going out, thick in its middle."""
    return stroke(cel, arc(cx, cy, rx, ry, a0, a1, lean), 0, 1, wide, codes, peak, cool=0, blunt=blunt)


def chip(cel, x, y, r, turn, codes):
    """A splinter: four uneven corners, turned, its upper left side lit."""
    a = np.radians(turn + np.array([0, 75, 170, 250]))
    k = np.array([1, .7, 1.1, .8]) * r
    m = poly(cel.h, cel.w, list(zip(x + np.cos(a) * k, y + np.sin(a) * k)))
    cel.c = np.where(m, np.where(m & ~move(m, 1, 1), codes[0], codes[1]), cel.c)


def puff(cel, x, y, r, codes):
    """A ball of dust, lit from the upper left."""
    disc(cel, x, y, r, r * .9, codes[1])
    disc(cel, x - r * .28, y - r * .3, r * .62, r * .55, codes[0])


def flip(cel):
    cel.c = cel.c[:, ::-1].copy()


def at(i, *values):
    """The value a hand gave frame `i` (the last one holds)."""
    return values[min(i, len(values) - 1)]


def reel(n, w, h, draw):
    """`n` frames of `draw(cel, t, i)`, t from 0 to 1."""
    out = []
    for i in range(n):
        cel = Cel(w, h)
        draw(cel, i / (n - 1), i)
        out.append(cel)
    return out


def tones(*names):
    """Codes from words: 'flame4 gold2'."""
    return [C(n[:-1], int(n[-1])) for n in ' '.join(names).split()]


def slivers(cel, path, k, bits, codes, travel=.12, away=3):
    """What a cut breaks into, `k` from 0 to 1: (where, half its length, its width) along `path`, sliding on and out as they thin."""
    for where, half, wide in bits:
        mid = where + travel * k
        half *= 1 - k * .7
        stroke(cel, path, mid - half, mid + half, max(wide * (1 - k), 1), codes, out=away * k, cool=0)


def sparks(cel, x, y, k, thrown, codes, falls=0):
    """Thrown from a point: (angle, how far, how long), fast then slow, `falls` px pulled down by the end."""
    for angle, far, long in thrown:
        a, go = np.radians(angle), far * (1 - (1 - k) ** 2)
        shard(cel, x + np.cos(a) * go, y + np.sin(a) * go + falls * k * k, angle + falls * k * (2 if np.cos(a) > 0 else -2),
              max(long * (1 - k * .7), 1.5), 1.6, codes)


def lick(cel, x0, x1, ground, high, wide, codes):
    """A tongue that runs along the ground from `x0`, flat under it, and lifts its point at `x1`."""
    left = x1 < x0
    def path(u, out=0):
        v = u if left else 1 - u
        return x0 + (x1 - x0) * v, ground - high * v ** 2.2 - out
    return stroke(cel, path, 0, 1, wide, codes, .3 if left else .7, cool=0)


def spilt(cel, age, lasts, tongues, ground, codes):
    """What is spilt along the ground: (from, to, how high, how wide, how late), running out, thinning, cooling."""
    for x0, x1, high, wide, late in tongues:
        if 0 <= age - late < lasts:
            k = (age - late) / lasts
            root, tip = x0 + (x1 - x0) * .8 * k, x0 + (x1 - x0) * min(1, .7 + .3 * (age - late))
            lick(cel, root, tip, ground, high * (1 - k * .6), max(wide * (1 - k), 1), codes[min(int(k * len(codes)), len(codes) - 2):])


# ---- a landed blow ----
LIGHT = tones('flame4 flame3 gold3 gold2')


def impact(cel, t, i):
    """The point struck, white hot, and what flies from it the way the blow went (to the right, a little up): one long needle,
    three short. Every landed blow of the game plays it, so its pixels are placed by hand."""
    cel.map(0, (6, 3, 2)[i], (('...................cc...',
                               '.................cbb....',
                               '...............cbab.....',
                               '......cc.....cbaab......',
                               '.....cbbc..cbaaab.......',
                               '....cbaabbbaaaab........',
                               '...cbaaaaaaaaab.........',
                               '...baaaaaaaaab..........',
                               '...baaaaaaaabbbbcc......',
                               '...cbaaaaaabbcc.........',
                               '....baaaaaab............',
                               '....cbaaabbbc...........',
                               '.....cbbcc.cbc..........'),
                              ('......................bb',
                               '.........c..........bab.',
                               '........cb........baab..',
                               '........bc......baaab...',
                               '........c.....cbaaab....',
                               '..............baab......',
                               '......cc......bb........',
                               '....cbbbc...............',
                               '....baaab...............',
                               '...cbaaabc....cbaabbcc..',
                               '...cbaaab......cccc.....',
                               '....baabc...............',
                               '....cbbc...c............',
                               '.....cc....cbc..........',
                               '............cbbc........',
                               '..............cc........'),
                              ('......................cc',
                               '....................cbc.',
                               '...................cbc..',
                               '.........d........cc....',
                               '........dc..............',
                               '........................',
                               '........................',
                               '........................',
                               '........................',
                               '...................cccd.',
                               '........................',
                               '........................',
                               '........................',
                               '........................',
                               '..............cc........',
                               '...............dc.......',
                               '................d.......'))[i], dict(zip('abcd', LIGHT)))


# ---- blades ----
STEEL = tones('plaster5 flame3 copper3 chest1')
COLD = tones('plaster5 hoar3 hoar1 hoar0')
RAW = tones('plaster5 flame3 ember4 ember2 ember0')


def slash(cel, t, i):
    """A sword's skill: one crescent from the shoulder down across the body."""
    path = arc(9.5, 9.5, 16, 16, -28, 118)
    if i < 4:
        for out, a, b in ((-9.5, .3, .66), (-7, .16, .78)):
            stroke(cel, path, a + .12 * i, b + .07 * i, 1.8, at(i, STEEL[1:], STEEL[2:]), out=out)
        tail, head, wide = at(i, (.04, .86, 5.4), (0, 1, 6.6), (.26, 1.02, 4.6), (.5, 1.05, 3.2))
        stroke(cel, path, tail, head, wide, STEEL)
        if i == 3:
            slivers(cel, path, 0, ((.24, .1, 2.2),), STEEL[1:])
    else:
        slivers(cel, path, (i - 3) / 4, ((.24, .08, 2.2), (.58, .17, 3.4), (.92, .1, 3)), at(i - 4, STEEL[1:], STEEL[2:]))
    if 1 < i < 7:
        sparks(cel, 4, 23, (i - 1) / 5, ((166, 5, 4), (128, 8, 4)), at(i - 2, STEEL[:2], STEEL[1:], STEEL[1:], STEEL[2:]))


def cleave(cel, t, i):
    """A sweep at the height of the belt, right to left, seen a little from above: thick where it passes before the foe."""
    path = arc(23.5, 6, 22.5, 20, 2, 178)
    if i < 4:
        for out, a, b in ((-12, .36, .66), (-9.4, .2, .8)):
            stroke(cel, path, a + .1 * i, b + .06 * i, 2, at(i, COLD[1:], COLD[1:], COLD[2:]), out=out)
        tail, head, wide = at(i, (.02, .82, 6), (0, 1, 7.6), (.28, 1, 5.2), (.54, 1, 3.4))
        stroke(cel, path, tail, head, wide, COLD, peak=.54)
        if i == 3:
            slivers(cel, path, 0, ((.28, .12, 2.6),), COLD[1:])
    else:
        slivers(cel, path, (i - 3) / 4, ((.28, .1, 2.6), (.6, .16, 3.8), (.9, .07, 2.6)), at(i - 4, COLD[1:], COLD[2:]), away=2)


def crude_slash(cel, t, i):
    """An axe's: short, thick, chipped all along its back. It bites the ground, which spits fire and sparks the way it fell."""
    path = arc(10, 16, 21, 24, -56, 64)
    chipped = ((.3, .06, .7), (.52, .09, .5), (.72, .05, .7))
    if i < 3:
        tail, head, wide = at(i, (.08, 1, 9), (0, 1, 12), (.22, 1, 9))
        stroke(cel, path, tail, head, wide, RAW, peak=.7, notches=chipped, blunt=.62, bands=(.42, .56, .74, .9))
    elif i < 7:
        k = (i - 2) / 5
        for where, half, w in ((.2, .08, 5), (.41, .1, 8), (.62, .09, 9), (.86, .1, 9)):
            stroke(cel, path, where - half * (1 - k) + .05 * k, where + half * (1 - k) + .05 * k, w * (1 - k),
                   at(i - 3, RAW[1:], RAW[2:], RAW[2:], RAW[3:]), out=2 * k, blunt=.5)
    spilt(cel, i - 1, 6, ((21, 1, 7, 6, 0), (22, 33, 2.4, 3.6, 1)), 43, RAW)
    spilt(cel, i - 1, 3, ((18, 9, 13, 4, 0),), 43, RAW[:4])
    if i > 1:
        sparks(cel, 18, 38, (i - 1) / 7, ((-164, 18, 5), (-138, 20, 4), (-112, 15, 4), (-30, 15, 4)), at(i - 2, RAW[:3], RAW[1:3], RAW[1:3], RAW[2:]), falls=8)


def quad_slash(cel, t, i):
    """Four cuts one after the other, each where the last was not; the fourth, the heaviest, lies flat."""
    for j, (ends, bow, w) in enumerate((((22, 1, 2, 19), 2.6, 5.4), ((4, 7, 25, 30), 2.8, 5.8), ((30, 3, 13, 28), 3, 5.8), ((31, 22, 0, 13), -3, 7.6))):
        age, path = i - j * 2, line(*ends, bow)
        if 0 <= age < 4:
            tail, head, wide = at(age, (0, .9, .7), (0, 1, 1), (.14, 1, .66), (.34, 1, .4))
            stroke(cel, path, tail, head, w * wide, at(age, COLD, COLD, COLD, COLD[1:]), both=True, cool=.2)
        elif 4 <= age < 7:
            slivers(cel, path, (age - 4) / 3, ((.44, .1, 1.8), (.82, .15, 2.6)), at(age - 4, COLD[1:], COLD[2:]), travel=.16, away=0)


# ---- a fist ----
KNOCK = tones('plaster5 amber5 amber4 amber2')
DUST = tones('sand4 sand2 sand1')


def punch(cel, t, i):
    """The knock itself, no fist: a heavy bow of squeezed air that goes on through the body to the right, a second in its wake,
    and a small one thrown back."""
    x, y, way = 9, 17, -18
    for late, turned, bows in ((0, 0, ((9.6, 84, 9.8), (14, 64, 8), (18, 50, 5.4), (20.8, 40, 3), (22, 30, 1.4), (22.6, 12, 1))),
                               (1, 13, ((7.6, 62, 5), (11.6, 48, 4), (14.6, 36, 2.4), (16.4, 26, 1.2), (17, 10, 1))),
                               (1, 188, ((5, 50, 3), (7.4, 38, 2.2), (9, 24, 1.2)))):
        if 0 <= i - late < len(bows):
            far, half, wide = bows[i - late]
            ring(cel, x, y, far, far, wide, KNOCK[at(i, 0, 0, 0, 1, 2):], way + turned - half, way + turned + half, peak=.44, blunt=.6)


# ---- the back alley ----
NIGHTSHADE = tones('plaster5 lilac3 umbra2 umbra0')


def backstab(cel, t, i):
    """In under the ribs and out: a needle of steel, and the gleam that runs up it and leaves by the point."""
    path = line(2, 29, 29, 5)
    if i < 5:
        for out, a, b in ((3.4, .02, .46), (-3.4, .16, .6)):
            stroke(cel, path, a + .15 * i, b + .08 * i, 1.6, NIGHTSHADE[2:], out=out, both=True)
        tail, wide = at(i, (0, 4.4), (.04, 5.6), (.34, 4.8), (.54, 3.8), (.74, 2.6))
        stroke(cel, path, tail, .97, wide, at(i, NIGHTSHADE, NIGHTSHADE, NIGHTSHADE[1:]), peak=.7, both=True, cool=at(i, .3, .2, 0))
    if i > 1:
        where, half, w = at(i - 2, (.56, .12, 4), (.76, .12, 3.4), (.94, .1, 3), (1.0, .07, 2.4), (1.03, .04, 1.4))
        stroke(cel, path, where - half, where + half, w, NIGHTSHADE[:2], peak=.5, both=True, cool=0)


VENOM = tones('plaster5 fel3 fel2 fel1 fel0')
DROP = ('.a.', 'abb', 'bbc', '.c.')
DRIP = ('a.', 'bc', 'bc')


def poison_slash(cel, t, i):
    """A cut the other way, and what the blade carried gathers under it and drips."""
    path = arc(11, 7, 16, 16, -20, 116)
    if i < 5:
        tail, head, wide = at(i, (.04, .88, 5), (0, 1, 6.2), (.1, 1, 4.6), (.16, .98, 3.4), (.22, .94, 2.4))
        stroke(cel, path, tail, head, wide, at(i, VENOM, VENOM, VENOM[1:], VENOM[2:]), bands=(.36, .6, .82, .94))
    elif i < 8:
        slivers(cel, path, (i - 5) / 4, ((.34, .1, 2), (.62, .12, 2.2), (.86, .07, 2)), VENOM[3:], away=0, travel=0)
    if i > 1:
        key = dict(zip('abc', VENOM[1:4]))
        for u, late, big_one in ((.3, 1, False), (.48, 0, True), (.68, 1.5, True), (.86, .5, False)):
            age = i - 2 - late
            if age < 0:
                continue
            x, y = (round(float(v[0])) for v in path(np.array([u])))
            fall = round(.5 * age ** 1.9)
            if age < 4:
                cel.line(x, y + 1, x, y + fall, VENOM[2])
            if age < 5.5:
                cel.map(x - 1, min(y + fall, 27), DROP if big_one and age < 5 else DRIP, key)
    flip(cel)


# ---- claws ----
GASH = tones('plaster5 flame3 flame1 red2 red0')
PAW = (((13, 4, 4, 19), 1, 3.4), ((20, 2, 8, 26), 0, 4.8), ((26, 5, 15, 29), 0, 4.8), ((30, 13, 23, 28), 1, 3.4))


def claw(cel, t, i):
    """A paw's four gashes, the outer ones shorter."""
    for ends, lag, w in PAW:
        tail, head, wide = at(i, (0, .84 - .16 * lag, .85), (0, 1, 1), (.06, 1, .8), (.16, 1, .55), (.34, .98, .4), (.56, .94, .3), (.7, .9, .2))
        stroke(cel, line(*ends, -2.5), tail, head, w * wide, at(i, GASH, GASH, GASH[1:], GASH[2:], GASH[3:]), peak=.55, both=True, cool=.12)
    if i < 3:
        cel.outline()


SHADE = tones('votive4 votive3 umbra2 umbra1 gloom0')


def dark_claws(cel, t, i):
    """The same from the dark: slits that open on nothing, and take their time to close."""
    for ends, lag, w in PAW:
        path = line(*ends, -2.5)
        tail, head, wide = at(i, (0, .86 - .16 * lag, .8), (0, 1, 1.05), (.02, .98, 1.05), (.05, .95, .95), (.1, .9, .8), (.16, .84, .64), (.24, .76, .48), (.32, .68, .3), (.4, .6, .2))
        stroke(cel, path, tail, head, w * wide + .6, SHADE[at(i, 0, 0, 1, 1, 1, 2):4][:2], peak=.5, both=True, cool=0, bands=(.8,))
        if 0 < i < 7:
            stroke(cel, path, tail + .1, head - .1, w * wide - 1.4, SHADE[4:], peak=.5, both=True)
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
    for y in range(14, 38):
        cel.map(x - 3, y, ('dbbaccd',), key)
    cel.map(x - 3, 38, ('dbbaccd', '.dbaccd', '.dbacd.', '.dbacd.', '..bacd.', '..bad..', '...a...', '...a...'), key)


def divine_sword(cel, t, i):
    """A great sword of light, planted in the foe: it stands an instant, a gleam runs down it, it flares and goes up in splinters."""
    x, a, b, c = 24, *DAWN[:3]
    if i < 8:
        sword(cel, x, at(i, [a] * 5, [a, a, a, b, b], DAWN, DAWN, DAWN, DAWN, DAWN, [a, a, a, b, c]))
        if 2 < i < 7:
            for dx in range(-2, 3):
                for dy in range(4 if abs(dx) < 2 else 3):
                    if cel.c[14 + 9 * (i - 3) + dy - dx, x + dx] >= 0:
                        cel.dot(x + dx, 14 + 9 * (i - 3) + dy - dx, a)
    spilt(cel, i, 6, ((22, 2, 5, 5.4, 0), (27, 37, 10, 4, 0), (28, 46, 2, 3.6, 1)), 45, DAWN)
    if i > 7:
        k = (i - 7) / 4
        for px, y0, y1, w, rise in ((24, 13, 28, 6, 5), (22, 27, 39, 4.6, 9), (26, 35, 46, 4, 6), (17, 5, 14, 2, 9), (31, 8, 15, 2, 5)):
            mid, half = (y0 + y1) / 2 - rise * k, (y1 - y0) / 2 * (1 - k * .55)
            stroke(cel, line(px, mid + half, px, mid - half), 0, 1, w * (1 - k * .8), DAWN[at(i - 8, 0, 1, 2, 3):], both=True, cool=0)


SPELLS = {
    'impact': {'frames': reel(3, 24, 24, impact), 'fps': 16, 'glow': False, 'at': [8, 14]},
    'slash': {'frames': reel(8, 32, 32, slash), 'fps': 18, 'glow': False, 'at': [17, 17]},
    'cleave': {'frames': reel(8, 48, 32, cleave), 'fps': 18, 'glow': False, 'at': [24, 19]},
    'crude_slash': {'frames': reel(9, 40, 48, crude_slash), 'fps': 16, 'glow': False, 'at': [21, 29]},
    'quad_slash': {'frames': reel(13, 32, 32, quad_slash), 'fps': 20, 'glow': False},
    'punch': {'frames': reel(6, 32, 32, punch), 'fps': 18, 'glow': False, 'at': [14, 16]},
    'backstab': {'frames': reel(7, 32, 32, backstab), 'fps': 18, 'glow': False},
    'poison_slash': {'frames': reel(9, 32, 32, poison_slash), 'fps': 16, 'glow': False},
    'claw': {'frames': reel(7, 32, 32, claw), 'fps': 18, 'glow': False},
    'dark_claws': {'frames': reel(9, 32, 32, dark_claws), 'fps': 14, 'glow': False},
    'divine_sword': {'frames': reel(12, 48, 48, divine_sword), 'fps': 16, 'glow': False, 'at': [24, 32]},
}
