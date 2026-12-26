"""What a blade, a fist and a claw leave on a foe, by our own hand (spells.py's word on a family; needs numpy and Pillow).

Every mark is made of strokes: a curve with a belly, hottest on its leading edge, cooling behind it. A blow's first frame is
already the hit, its second the biggest, then it breaks into slivers that travel, thin and go out.
"""
import numpy as np
from kit import C, INK, Cel, move, poly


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
                               '....................bab.',
                               '.........c........baab..',
                               '........cb......baaab...',
                               '........bc....cbaaab....',
                               '........c.....baab......',
                               '..............bb........',
                               '.......cbbc.............',
                               '.....cbaaab.............',
                               '...cbaaaaab...cbaabbcc..',
                               '...baaaaabc....cccc.....',
                               '...baaabc...............',
                               '...cbbc....c............',
                               '....c......cbc..........',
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
        for out, a, b, code in ((-7.6, .2, .74, 1), (-10.4, .36, .66, 2)):  # its wake
            stroke(cel, path, a + .13 * i, b + .08 * i, 1, [STEEL[min(code + i // 2, 3)]], out=out)
        tail, head, wide = at(i, (.04, .86, 5.4), (0, 1, 6.6), (.26, 1.02, 4.6), (.46, 1.05, 3.2))
        stroke(cel, path, tail, head, wide, STEEL)
    else:
        slivers(cel, path, (i - 3) / 4, ((.4, .09, 2.4), (.66, .15, 3.4), (.93, .08, 3)), at(i - 4, STEEL[1:], STEEL[2:3]))


def cleave(cel, t, i):
    """A sweep at the height of the belt, right to left, seen a little from above: thick where it passes before the foe."""
    path = arc(23.5, 6, 22.5, 20, 2, 178)
    if i < 4:
        for out, a, b, code in ((-9.6, .2, .78, 1), (-12.6, .34, .68, 2)):
            stroke(cel, path, a + .11 * i, b + .06 * i, 1, [COLD[min(code + i // 2, 3)]], out=out)
        tail, head, wide = at(i, (.02, .82, 6), (0, 1, 7.6), (.28, 1, 5.2), (.5, 1, 3.4))
        stroke(cel, path, tail, head, wide, COLD, peak=.54)
    else:
        slivers(cel, path, (i - 3) / 4, ((.38, .1, 2.6), (.6, .13, 3.8), (.84, .08, 3)), at(i - 4, COLD[1:], COLD[2:3]), away=2, travel=.08)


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
    spilt(cel, i - 1, 6, ((22, 1, 6, 6, 0), (22, 34, 2.4, 3.6, 1)), 43, RAW)
    spilt(cel, i - 1, 3, ((19, 6, 14, 5, 0), (12, 3, 9, 3, 1)), 43, RAW[:4])
    if i > 1:
        sparks(cel, 18, 38, (i - 1) / 7, ((-164, 18, 5), (-138, 20, 4), (-112, 15, 4), (-30, 15, 4)), at(i - 2, RAW[:3], RAW[1:3], RAW[1:3], RAW[2:]), falls=8)


def quad_slash(cel, t, i):
    """Four cuts one after the other, no two swung the same way; each is going out when the next lands. The last, flat, is the
    heaviest."""
    for j, (ends, bow, wide) in enumerate((((26, 2, 2, 19), 5, 4.8), ((4, 3, 28, 28), 6, 5.2), ((9, 30, 29, 3), 6, 5.4), ((31, 21, 0, 14), 7, 7))):
        age, path = i - j * 2, line(*ends, bow)
        if 0 <= age < 3:
            tail, head, w = at(age, (0, .92, .8), (0, 1, 1), (.34, 1.02, .6))
            stroke(cel, path, tail, head, wide * w, at(age, COLD, COLD, COLD[1:]), peak=.56)
        elif 3 <= age < 6:
            slivers(cel, path, (age - 2) / 4, ((.5, .15, 2.6), (.9, .1, 2.2)), at(age - 3, COLD[1:], COLD[2:]), travel=.14, away=1)


# ---- a fist ----
KNOCK = tones('plaster5 amber5 amber4 amber2')
DUST = tones('sand4 sand2 sand1')


def punch(cel, t, i):
    """The knock itself, no fist: a blunt head with four streaks behind it, a knuckle each, and the air it squeezed, that goes
    on through the body to the right in two heavy bows."""
    x, y, way = 8, 16, -8
    if i == 0:
        cel.map(1, 8, ('................cbb...',
                       '.........ccbbbaaaaab..',
                       '......cbbaaaaaaaaaaab.',
                       '..........ccbaaaaaaaab',
                       '................baaaab',
                       '......ccbbaaaaaaaaaaaa',
                       '..ccbbaaaaaaaaaaaaaaaa',
                       '........cbbaaaaaaaaaaa',
                       '...............caaaaaa',
                       '....cccbbaaaaaaaaaaaaa',
                       'ccbbaaaaaaaaaaaaaaaaab',
                       '.......ccbbaaaaaaaaaab',
                       '...............caaaab.',
                       '.......ccbbbaaaaaaaab.',
                       '...........ccbbaaaab..',
                       '.................bc...'), dict(zip('abc', KNOCK)))
        return
    for row, x0, x1 in ((10, 3, 9), (14, 0, 7), (18, 1, 6), (21, 6, 11)):  # the streaks, going out from behind
        if i == 1:
            stroke(cel, line(x0 + 3, row, x1 + 3, row - .8), 0, 1, 1.8, KNOCK[1:3], peak=.8, both=True, bands=(.8,))
    for late, turned, bows in ((0, 0, ((0, 0, 0), (14, 62, 8.4), (18, 48, 5.4), (20.8, 38, 3), (22, 28, 1.4), (22.6, 12, 1))),
                               (1, 13, ((8, 58, 6), (11.6, 46, 4), (14.6, 34, 2.4), (16.4, 24, 1.2), (17, 10, 1)))):
        if 0 <= i - late < len(bows):
            far, half, wide = bows[i - late]
            ring(cel, x, y, far, far, wide, KNOCK[at(i, 0, 0, 0, 1, 2):], way + turned - half, way + turned + half, peak=.44, blunt=.6)


# ---- the back alley ----
NIGHTSHADE = tones('plaster5 lilac3 umbra2 umbra0')


def backstab(cel, t, i):
    """In under the ribs and out: a needle of steel, and the gleam that runs up it and leaves by the point. It goes up by one
    for one along, so its edges are clean: lit on the left, deep on the right."""
    path = line(2, 30, 26, 6)
    white, lit, violet, deep = NIGHTSHADE
    if i < 5:
        for out, a, b in ((4.3, .06, .42), (-4.3, .2, .62)):
            stroke(cel, path, a + .15 * i, b + .09 * i, 1, [at(i, lit, violet, violet, deep)], out=out)
        tail, wide = at(i, (0, 4.2), (0, 5.6), (.3, 4.6), (.52, 3.8), (.72, 2.8))
        needle = stroke(cel, path, tail, 1.02, wide, [at(i, white, white, lit)], peak=.78, both=True, blunt=1)
        cel.c = np.where(needle & ~move(needle, 1, 0), at(i, lit, lit, violet), cel.c)
        cel.c = np.where(needle & ~move(needle, -1, 0), at(i, violet, violet, violet, deep), cel.c)
        cel.c = np.where(move(needle, 1, 0) & ~needle, at(i, deep, deep, deep, deep, violet), cel.c)
        if i < 3:
            for n in range(3):  # its point
                cel.dot(26 + n, 6 - n, at(i, lit, white, lit))
    if i > 1:
        where, half, w = at(i - 2, (.54, .12, 2.8), (.76, .12, 2.6), (.98, .11, 2.4), (1.1, .08, 1.8), (1.17, .04, 1))
        stroke(cel, path, where - half, where + half, w, [white], peak=.5, both=True)


VENOM = tones('plaster5 fel3 fel2 fel1 fel0')
DROP = ('.a.', 'abb', 'bbc', '.c.')
DRIP = ('a.', 'bc', 'bc')


def poison_slash(cel, t, i):
    """A cut the other way, and what the blade carried gathers under it and drips."""
    path = arc(11, 7, 16, 16, -20, 116)
    if i < 5:
        tail, head, wide = at(i, (.04, .88, 5), (0, 1, 6.2), (.1, 1, 4.6), (.16, .98, 3.4), (.22, .94, 2.4))
        stroke(cel, path, tail, head, wide, at(i, VENOM, VENOM, VENOM[1:], VENOM[2:]), bands=(.36, .6, .82, .94))
    elif i < 8:  # the wet line it left, drying from where it began
        stroke(cel, path, *at(i - 5, (.27, .95), (.36, .92), (.5, .8)), 1, VENOM[3:4])
    if i > 1:
        key = {'a': VENOM[1], 'b': VENOM[2], 'c': VENOM[4]}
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
        round_ = sum(move(cel.c == INK, *d).astype(int) for d in ((1, 0), (-1, 0), (0, 1), (0, -1)))
        cel.c = np.where(~cel.a & (round_ > 2), INK, cel.c)  # no pinhole where two lines meet


SHADE = tones('votive4 votive3 umbra2 votive1 gloom0')


def dark_claws(cel, t, i):
    """The same from the dark: slits that open on nothing, lit down one side, and take their time to close."""
    pale, lit, violet, deep, dark = SHADE
    for ends, lag, w in PAW:
        tail, head, wide = at(i, (0, .86 - .16 * lag, .8), (0, 1, 1.05), (.02, .98, 1.05), (.05, .95, .95), (.1, .9, .8), (.16, .84, .64), (.24, .76, .48), (.32, .68, .3), (.4, .6, .2))
        slit = stroke(cel, line(*ends, -2.5), tail, head, w * wide + .6, [at(i, pale, dark, dark, dark, dark, dark, deep)], peak=.5, both=True)
        cel.c = np.where(slit & ~move(slit, -1, 0), at(i, pale, lit, violet, violet, violet, deep), cel.c)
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


def divine_sword(cel, t, i):
    """A great sword of light, planted in the foe: it stands an instant, a gleam runs down it, it flares, parts in three and rises."""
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
        sword(cel, x, [[a, a, b, c], [a, b, c, d], [b, b, c, d], [c, c, d, d]][k])
        part = (rows + dx - 13) % 11  # three slanted bars of the blade, each shorter and thinner
        cel.c = np.where((part < (8, 6, 4, 3)[k]) & (np.abs(dx) <= (3, 2, 1, 0)[k]) & (rows > 12) & (rows < 46), cel.c, -1)
        cel.c = move(cel.c, 0, -(1, 3, 6, 10)[k], -1)


SPELLS = {
    'impact': {'frames': reel(3, 24, 24, impact), 'fps': 16, 'glow': False, 'at': [8, 14]},
    'slash': {'frames': reel(8, 32, 32, slash), 'fps': 18, 'glow': False, 'at': [17, 17]},
    'cleave': {'frames': reel(8, 48, 32, cleave), 'fps': 18, 'glow': False, 'at': [24, 19]},
    'crude_slash': {'frames': reel(8, 40, 48, crude_slash), 'fps': 17, 'glow': False, 'at': [21, 29]},
    'quad_slash': {'frames': reel(12, 32, 32, quad_slash), 'fps': 20, 'glow': False},
    'punch': {'frames': reel(6, 32, 32, punch), 'fps': 18, 'glow': False, 'at': [15, 16]},
    'backstab': {'frames': reel(7, 32, 32, backstab), 'fps': 18, 'glow': False},
    'poison_slash': {'frames': reel(9, 32, 32, poison_slash), 'fps': 18, 'glow': False},
    'claw': {'frames': reel(7, 32, 32, claw), 'fps': 18, 'glow': False},
    'dark_claws': {'frames': reel(9, 32, 32, dark_claws), 'fps': 14, 'glow': False},
    'divine_sword': {'frames': reel(12, 48, 48, divine_sword), 'fps': 16, 'glow': False, 'at': [24, 32]},
}
