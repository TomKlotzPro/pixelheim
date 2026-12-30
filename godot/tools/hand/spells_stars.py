"""The cleric's two skies: the templar's dawn (warm gold, long rays, a choir of light that keeps to whoever sings it) and the
oracle's night (deep blue, a few gold stars, the lines that join them, an hourglass whose sand stops where it is).

A star has five points and a small one is a dot: no two arms ever cross. What goes round the hero passes behind them and
before: the place they stand in is left clear (`behind`).
"""
import numpy as np
from kit import C, Cel, grow, move, noise, poly
from spells_blows import DAWN, line, shard, stroke
from spells_fire import LIGHT, TAU, arc, ball, bands, clean, curve, deep, disc, ease, wave
from spells_holy import bell_at, GOLD, motes, nova, splash

NIGHT = [('glacier', 0), ('glacier', 1), ('glacier', 2), ('glacier', 3), ('glacier', 5)]
PALE = [('glacier', 2), ('glacier', 3), ('glacier', 4), ('glacier', 5)]


# ---- what they are both made of ----
def ring(x, y, rx, ry, a0=0., a1=360.):
    """A round of the ground seen from where we stand, from `a0` to `a1` (0 its right, 90 its near side)."""
    a = np.radians(np.linspace(a0, a1, 48))
    return np.stack([x + rx * np.cos(a), y + ry * np.sin(a)], 1)


def behind(cel, x, ground, wide=8, high=29):
    """What passes behind the hero there: nothing is drawn where they stand."""
    cel.c = np.where(disc(cel, x, ground - high / 2 + 1, wide, high / 2), -1, cel.c)


def dot(cel, x, y, size, tone=0):
    """A star too small for points: `size` px, `tone` steps further from white. Lit from the upper left, corner to corner:
    lit from its middle, one of three px would have four arms."""
    x, y = round(x - (size - 1) / 2), round(y - (size - 1) / 2)
    ramp = LIGHT[::-1]
    for down in range(size):
        for along in range(size):
            step = 0 if size < 3 else (0, 0, 1, 1, 2)[down + along]
            cel.dot(x + along, y + down, C(*ramp[min(tone + step, 4)]))


def paste(cel, other, dx, dy):
    """Another cel's drawing over this one's, its corner at (dx, dy)."""
    for v, u in zip(*np.nonzero(other.a)):
        cel.dot(u + dx, v + dy, other.c[v, u])


def five(cel, x, y, r, turn=0., hot=False, night=False):
    """A star of five points, lit from the upper left; `hot`, all of it white; `night`, a blue one."""
    a, far = np.radians(turn - 90 + np.arange(10) * 36), np.where(np.arange(10) % 2 == 0, r, r * .42)
    shape = poly(cel.h, cel.w, list(zip(x + far * np.cos(a), y + far * np.sin(a))))
    yy, xx = np.mgrid[0:cel.h, 0:cel.w]
    side = (xx - x + yy - y) / r
    tones = NIGHT[1:] + [NIGHT[4]] if night else LIGHT[2:] + [LIGHT[4]] * 2 if hot else LIGHT
    cel.fill(grow(shape), *tones[0])
    cel.fill(shape, *tones[1])
    cel.fill(shape & (side < .5), *tones[2])
    cel.fill(shape & (side < .05), *tones[3])
    cel.fill(ball(cel, x - r * .1, y - r * .1, r * .3) > 0, *tones[4])


def thread(cel, a, b, share, lit=1, head=None):
    """The line from one star to the next, `share` of it drawn: pale on a thread of night, so it reads by day too."""
    if share <= 0:
        return
    end = np.array(a) + (np.array(b) - a) * min(share, 1)
    cel.fill(deep(cel, np.linspace(a, end, 48), [1.7, 1.7]) > 0, *NIGHT[1])
    cel.fill(deep(cel, np.linspace(a, end, 48), [.72, .72]) > 0, *PALE[lit])
    if head is not None and share < 1:
        dot(cel, *end, 2, head)


# ---- the oracle's night ----
def falling_star():
    """A star on its way down, turning, and the sky it brings with it."""
    frames = []
    for i in range(6):
        t, cel = i / 6, Cel(40, 64)
        x, y, way, across = 29.5, 51.5, np.array([-.4, -.917]), np.array([.917, -.4])
        at = lambda along, side: tuple(np.array([x, y]) + way * along + across * side)
        for tones, limbs in ((NIGHT[1:], ((4.5, 38, 5.6, .1, 3.6), (-4.5, 31, -5.6, .6, 3.4))), (NIGHT[1:] + LIGHT[4:], ((0, 54, 0, 0, 5.2),))):
            for side, long, out, lag, thick in limbs:
                path = curve(at(0, side), at(long * .4, out + wave(t, lag, .9)), at(long, out * .7 + wave(t, lag + .35, 1.6)))
                bands(cel, deep(cel, path, [thick, thick * .72, thick * .4, .6]), tones, (0, 1, 1.9, 2.8, 3.6))
        for k in range(3):  # what it sheds
            u = (t + k / 3) % 1
            dot(cel, *at(12 + 34 * u, (7, -7.4, 3.4)[k] * (1 - .35 * u)), 2 if u < .55 else 1, 1 + int(u * 3))
        five(cel, x, y, 7.6, 12 * i)
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 16, 'loop': True, 'glow': False, 'at': [30, 52], 'from': [-62, -142]}


def star_lands():
    """Where it lands: the star whole and white for a breath, then its five points fly, and a round of night goes out over the ground."""
    n, frames, x, y, ground = 10, [], 27.5, 32, 48
    for i in range(n):
        cel, u = Cel(56, 60), i / n
        go = ease(i / 6)
        if 0 < i < 8:  # the night it lets out, over the ground
            rx, thick = 9 + 17 * go, (0, 4.4, 4, 3, 2.2, 1.7, 1.3, 1)[i]
            for a0 in range(0, 360, 45):
                part = 45 - max(0, i - 3) * 8
                bands(cel, deep(cel, ring(x, ground, rx, rx * .42, a0 + 9 * i, a0 + 9 * i + part), [thick * .5, thick * .72, thick * .5]), NIGHT[1:] if i < 4 else NIGHT[1:4], (0, .7, 1.4, 2))
        if i < 2:
            five(cel, x, y, (11, 14.5)[i], 8 * i, hot=True)
        else:
            k = (i - 2) / 7
            for j in range(10):  # its points, long and short in turn
                a, short = -90 + 36 * j + 8 + 20 * k, j % 2
                far = (13, 7)[short] + (13, 15)[short] * ease(k)
                if k < (.95, .6)[short]:
                    b = np.radians(a)
                    shard(cel, x + far * np.cos(b), y + far * np.sin(b), a, (15, 8)[short] * (1 - .75 * k), (4, 2.4)[short] * (1 - .7 * k), DAWN[:4] if k < .3 else DAWN[1:4], peak=.3)
            if i < 4:
                bands(cel, ball(cel, x, y, (5.4, 2.6)[i - 2]), LIGHT[2:], (0, 1, 2))
        motes(cel, i, 3, x, ground - 6, 13, 22, 5, 9)
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 18, 'glow': False, 'at': [28, 34], 'ground': 14}


# the Plough: seven stars, and the line from one to the next; the last goes back to the fourth
def star_strikes():
    """One falling star for all of them: it crosses the sky in a breath, and the ground it lands on rings."""
    tail, lands, frames, x, y, ground = falling_star()['frames'], star_lands()['frames'], [], 48, 110, 124
    for i in range(4 + len(lands)):
        cel = Cel(96, 144)
        if i < 4:
            to_go = (1, .68, .36, .08)[i]
            paste(cel, tail[i % len(tail)], round(x - 44 * to_go) - 30, round(y - 100 * to_go) - 52)
        else:
            k = i - 4
            if k < 8:  # wider than the star's own round: as far as it hurts
                rx, thick = (18, 30, 38, 42, 44.5, 46, 46.5, 47)[k], (5, 4.4, 3.4, 2.6, 2, 1.5, 1.1, .8)[k]
                for a0 in range(0, 360, 30):
                    bands(cel, deep(cel, ring(x, ground, rx, rx * .36, a0, a0 + 30 - (0, 0, 0, 2, 7, 13, 19, 24)[k]), [thick * .6, thick * .8, thick * .6]), NIGHT[1:] if k < 3 else NIGHT[1:4], (0, .8, 1.6, 2.4))
            paste(cel, lands[k], x - 28, y - 34)
        frames.append(cel)
    return {'frames': frames, 'fps': 18, 'glow': False, 'at': [x, y], 'ground': 14, 'strikes': 4}


PLOUGH = [(-41, -7), (-26, -17), (-12, -9), (3, -3), (9, 15), (35, 17), (40, -9)]


def constellation():
    """Seven stars come out over them, a line runs from one to the next until the figure is whole; it burns white, and comes down."""
    n, frames, x, ground, top = 10, [], 47.5, 118, 34
    lines = [*zip(range(6), range(1, 7)), (6, 3)]
    for i in range(n):
        cel = Cel(96, 136)
        # where the figure is: high over them, then flat on the ground round them
        down = (0, 0, 0, 0, 0, .55, 1, 1, 1, 1)[i]
        flat = 1 - .42 * down
        spots = [(x + sx, top + (ground - top) * down + sy * flat) for sx, sy in PLOUGH]
        drawn = (1.4, 3.2, 5.2, 7, 7, 7, 7, 7, 7, 7)[i]
        if i == 5:  # it falls, and the sky with it
            for sx, sy in spots:
                bands(cel, deep(cel, curve((sx, sy - 48), (sx, sy)), [.6, 1.4, 2.4]), NIGHT[1:], (0, .7, 1.3, 1.9))
        for k, (a, b) in enumerate(lines):
            if i < 6:
                thread(cel, spots[a], spots[b], drawn - k, 3 if i in (4, 5) else 1, 0)
            elif i < 9:
                thick = (4.6, 2.8, 1.6)[i - 6]
                bands(cel, deep(cel, np.linspace(spots[a], spots[b], 48), [thick * .8, thick, thick * .8]), [NIGHT[1], NIGHT[2], NIGHT[3], LIGHT[4]] if i < 7 else NIGHT[1:4], (0, .9, 1.8, 2.8))
        if i > 5:  # the night it lets out, over the ground
            rx, thick = (26, 38, 43.5, 46)[i - 6], (5, 3.4, 2, 1)[i - 6]
            for a0 in range(0, 360, 30):
                a1 = a0 + 30 - (0, 0, 9, 19)[i - 6]
                bands(cel, deep(cel, ring(x, ground, rx, rx * .36, a0 + 6 * i, a1 + 6 * i), [thick * .6, thick * .8, thick * .6]), NIGHT[:4] if i < 8 else NIGHT[1:3], (0, .8, 1.7, 2.7))
        if 5 < i < 9:  # seven stars land at once
            for k, (sx, sy) in enumerate(spots):
                high = (30, 20, 9)[i - 6] * (1.25 if k == 3 else 1)
                bands(cel, deep(cel, curve((sx, sy), (sx, sy - high)), [(3.4, 2.4, 1.4)[i - 6], (2.6, 1.7, 1)[i - 6], .6]), LIGHT[1:] if i < 8 else LIGHT[:3], (0, .8, 1.6, 2.3))
        for k, (sx, sy) in enumerate(spots):
            if k > drawn:
                continue
            size = 4.6 if k in (3, 6) else 3.6
            if i < 4:
                fresh = drawn - k < 1.6
                five(cel, sx, sy, size + (1.6 if fresh else 0), 8 * k, hot=fresh)
            elif i < 8:
                five(cel, sx, sy, size + (1.4, 1, 2.4, .6)[i - 4], 8 * k, hot=i != 7)
            elif i == 8:
                dot(cel, sx, sy, 3, 1)
            else:
                dot(cel, sx, sy, 2, 2)
        motes(cel, i, 6, x, ground, 42, 14, 8, 18)
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 14, 'glow': False, 'at': [48, 104], 'ground': 14, 'strikes': 6}


def glass(cel, x, y, size, turn=0., lines=False, sand=1.):
    """An hourglass `size` px from its waist to either end, `turn` degrees over. Its sand keeps to the glass, not to the
    ground: it has stopped. `lines`: its edges alone."""
    a = np.radians(turn)
    yy, xx = np.mgrid[0:cel.h, 0:cel.w]
    across, down = (xx - x) * np.cos(a) + (yy - y) * np.sin(a), (yy - y) * np.cos(a) - (xx - x) * np.sin(a)
    u, v = across / size, down / size
    far = np.abs(v)
    wide = .07 + .53 * np.clip(far / .7, 0, 1) ** 1.35 - .1 * np.clip((far - .7) / .3, 0, 1) ** 2  # its bulbs, drawn in to a waist
    inside = (np.abs(u) < wide) & (far < 1)
    lit = u * np.cos(a) - v * np.sin(a) + v * .3  # the side the light is on, whichever way it lies
    if lines:
        edge = inside & ~(move(inside, 1, 0) & move(inside, -1, 0) & move(inside, 0, 1) & move(inside, 0, -1))
        cel.fill(edge, *PALE[1])
    else:
        cel.fill(grow(inside), *NIGHT[2])
        cel.fill(inside, *NIGHT[1])
        cel.fill(inside & (lit > .12), *NIGHT[0])
        cel.fill(inside & (np.abs(u + wide * .62) < 1.1 / size) & (far > .28) & (far < .86), *PALE[2])
        top, heap = inside & (v < -.02) & (v > -.62 * sand), inside & (v > 1 - (.5 - .62 * np.abs(u)) * (.55 + .5 * (1 - sand)))
        for part in (top, heap):
            cel.fill(part, *LIGHT[1])
            cel.fill(part & (lit < .16), *LIGHT[2])
            cel.fill(part & (lit < -.1), *LIGHT[3])
        for k, at in enumerate((.12, .27, .44, .6)):  # the grains between, one under the other
            px, py = x - np.sin(a) * at * size, y + np.cos(a) * at * size
            if at < .5 + .4 * sand - .3:
                cel.rect(round(px), round(py), round(px) + (k % 2 == 0), round(py) + 1, C(*LIGHT[3]))
    for s in (-1, 1):
        cap = (np.abs(u) < .74) & (v * s > .98) & (v * s < 1.2)
        post = (np.abs(u - s * .68) < .055) & (far < 1)
        if lines:
            cap, post = cap & ~(move(cap, 1, 0) & move(cap, -1, 0) & move(cap, 0, 1) & move(cap, 0, -1)), post & (far > .4)
            cel.fill(cap | post, *LIGHT[1])
            continue
        cel.fill(grow(cap), *LIGHT[0])
        cel.fill(post, *LIGHT[1] if s < 0 else LIGHT[0])
        cel.fill(cap, *LIGHT[1])
        cel.fill(cap & (lit < .2), *LIGHT[2])
        cel.fill(cap & (lit < -.25), *LIGHT[3])


def hours(cel, x, y, rx, ry, tones, turn=0, long=3.4, every=1, thick=1.5):
    """The twelve hours of a dial that lies on the ground, the four greater ones longer."""
    for k in range(0, 12, every):
        a = np.radians(30 * k + turn)
        far = long * (1.7 if k % 3 == 0 else 1)
        way = np.array([np.cos(a) * rx, np.sin(a) * ry])
        out = way * (1 + far / rx)
        bands(cel, deep(cel, np.linspace((x, y) + way, (x, y) + out, 48), [thick * (1.25 if k % 3 == 0 else 1)] * 2), tones, (0, .8, 1.5))


def hour_stops():
    """An hourglass stands over the hero, running; it goes over onto its side, and the hour stops: its dial runs out over the ground."""
    n, frames, x, y, ground = 13, [], 47.5, 32, 112
    for i in range(n):
        cel = Cel(96, 128)
        size = (13, 21, 23, 23, 23.5, 25, 24)[min(i, 6)]
        turn = (0, 0, 0, 12, 48, 98, 88, 91, 90)[min(i, 8)]
        if i > 4:  # what it stops: a dial of night, out over the ground
            k = i - 5
            rx, thick = (17, 28, 35, 39, 41, 42, 42.5, 43)[k], (6, 5, 3.8, 2.8, 2, 1.6, 1.2, 1)[k]
            cut = (0, 0, 0, 0, 0, 8, 15, 23)[k]
            for a0 in range(0, 360, 30):
                bands(cel, deep(cel, ring(x, ground, rx, rx * .34, a0 + 2, a0 + 28 - cut), [thick * .6, thick * .8, thick * .6]), NIGHT[1:] if k < 3 else NIGHT[1:4] if k < 5 else NIGHT[1:3], (0, .8, 1.6, 2.4))
            if 0 < k < 7:
                hours(cel, x, ground, rx * .82, rx * .28, LIGHT[1:4] if k < 4 else LIGHT[:2], 0, -3.6, 1 if k < 5 else 3)
        if i < 10:
            glass(cel, x, y, size, turn, sand=1 - .06 * min(i, 5))
            if i == 5:  # the jolt
                for a in range(15, 360, 30):
                    b = np.radians(a)
                    shard(cel, x + 38 * np.cos(b), y + 27 * np.sin(b), a, 8, 2.4, DAWN[:3])
        elif i < 12:
            glass(cel, x, y, size, 90, lines=True)
            keep = noise(128, 96, 4, 9) > (.25, .6)[i - 10]
            cel.c = np.where(keep | (np.arange(128)[:, None] > 70), cel.c, -1)
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 14, 'glow': False, 'at': [48, 98], 'ground': 14, 'strikes': 5}


def hung_sand():
    """The sand of that hour, hanging where it was all round the hero: nothing of it falls, each grain only catches the light."""
    frames, x, ground = [], 47.5, 84
    dice = np.random.default_rng(12)
    grains = []
    while len(grains) < 30:
        gx, gy = 4 + 88 * dice.random(), 8 + 74 * dice.random()
        if abs(gx - x) > 11 and all(np.hypot(gx - a, gy - b) > 9 for a, b, *_ in grains):
            grains.append((gx, gy, dice.random(), dice.random()))
    for i in range(8):
        t, cel = i / 8, Cel(96, 104)
        for a0 in range(0, 360, 30):
            bands(cel, deep(cel, ring(x, ground, 42, 14, a0 + 5, a0 + 25), [.7, 1, .7]), NIGHT[1:3], (0, .6))
        hours(cel, x, ground, 35, 11.6, LIGHT[:3], 0, -3.4)
        for gx, gy, lag, big in grains:
            shine, tone = (t + lag) % 1, 2
            tone = 0 if shine < .14 else 1 if shine < .3 else 2
            wide, gx, gy = int(big > .45), round(gx), round(gy)
            cel.rect(gx, gy - 4 - wide, gx, gy - 1, C(*LIGHT[0]))  # the way it was falling
            cel.rect(gx, gy, gx + wide, gy + wide, C(*LIGHT[4 - tone]))
        behind(cel, x, ground)
        frames.append(cel)
    return {'frames': frames, 'fps': 7, 'loop': True, 'glow': False, 'at': [48, 70], 'ground': 14}


def held():
    """Whoever the stopped hour catches: a dial closes on them, and stands."""
    n, frames, x, y, ground = 16, [], 19.5, 28, 45
    for i in range(n):
        cel = Cel(40, 52)
        r = (19, 16.5, 15.4)[min(i, 2)]
        gone = max(0, i - 11) / 5
        for k in range(12):
            if (k * 5) % 12 < gone * 13:
                continue
            a = np.radians(30 * k)
            px, py, great = x + r * np.sin(a), y - r * 1.12 * np.cos(a), k % 3 == 0
            if i < 2:
                bands(cel, deep(cel, np.linspace((px, py), (px + 4 * np.sin(a), py - 4 * np.cos(a)), 48), [1.8, .7]), PALE[1:], (0, .7, 1.3))
            else:
                dot(cel, px, py + 4 * gone, 3 if great else 2, (1 if (i + k) % 12 < 2 else 2) if great else 3)
        if i < 11:
            for a0 in (8, 98, 188, 278):
                if i > 0:
                    a = np.radians(np.linspace(a0, a0 + 74, 48))
                    path = np.stack([x + (r - 3) * np.cos(a), y + (r - 3) * 1.12 * np.sin(a)], 1)
                    bands(cel, deep(cel, path, [.6, 1.7 if i < 3 else 1, .6]), PALE[1:] if i < 4 else NIGHT[1:3], (0, .6, 1.2))
        frames.append(cel)
    return {'frames': frames, 'fps': 9, 'glow': False, 'at': [20, 29]}


# ---- the templar's dawn ----
def ray(cel, x, foot, high, wide, tones=LIGHT, lean=0., root=1.):
    """A ray that stands on the ground at (x, foot): straight edges, widest and whitest low down (`root` of its width at the
    very foot), a hair at its top. `lean`: how far its top is to the left."""
    yy, xx = np.mgrid[0:cel.h, 0:cel.w]
    up = (foot - yy) / max(high, 1)
    half = wide * np.interp(up, (0, .12, .5, 1), (root, 1, .8, .3))
    off = np.abs(xx - x + lean * up)
    on = (up >= 0) & (up <= 1)
    for k, tone in enumerate(tones):  # hotter and hotter, each shorter than the one round it
        cel.fill(on & (off <= half - .72 * k) & (up < (1, .97, .86, .66, .42)[k]), *tone)


VOICES = 9


def choir_at(cel, x, ground, turn, height):
    """The choir round whoever sings: the far ones tall, the near ones low, so that the hero is seen over them."""
    spots = []
    for k in range(VOICES):
        a = np.radians(360 / VOICES * (k + turn) - 90)
        spots.append((ground + 16 * np.sin(a), x + 39 * np.cos(a), k, (1 - np.sin(a)) / 2))
    for foot, px, k, far in sorted(spots):
        high = height(k, far)
        if high > 4:
            cel.fill(disc(cel, px, foot, 3.4 + 1.6 * far, 1.3 + .5 * far), *LIGHT[1])  # the light it stands in
            cel.fill(disc(cel, px, foot, 2 + 1.2 * far, .8 + .3 * far), *LIGHT[3])
            ray(cel, px, foot, high, 1.7 + 1.5 * far)
        if foot < ground - 9:
            behind(cel, x, ground)


def choir():
    """The choir of dawn: nine shafts of light going slowly round the hero, each taking up the note as the last one lets it go."""
    n, frames, x, ground = 12, [], 47.5, 104
    for i in range(n):
        t, cel = i / n, Cel(96, 124)
        choir_at(cel, x, ground, t, lambda k, far: (13 + 60 * far) * (.66 + .34 * np.sin(TAU * (t * 2 - (k + t) * 2 / VOICES))))
        for k in range(7):  # what rises off it
            u = (t + k * .37) % 1
            a = np.radians(360 / 7 * k + 20)
            px, py = round(x + 39 * np.cos(a)), round(ground + 16 * np.sin(a) - 14 - 62 * u)
            cel.rect(px, py, px, py + (2 if u < .4 else 1 if u < .7 else 0), DAWN[min(1 + int(u * 4), 4)])
        behind(cel, x, ground)
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 10, 'loop': True, 'glow': False, 'at': [48, 90], 'ground': 14}


def choir_opens():
    """The first chord: the voices stand up one after the other from behind the hero, all the way to the sky, and the ground takes the light."""
    n, frames, x, ground = 12, [], 47.5, 124
    for i in range(n):
        cel = Cel(96, 144)
        for a0 in range(0, 360, 30):  # the light it throws over the ground
            k = i - 3
            if 0 <= k < 7:
                rx, thick = (17, 30, 38, 42, 44, 45, 45.5)[k], (6, 5.4, 4.2, 3, 2.2, 1.6, 1.1)[k]
                cut = (0, 0, 0, 3, 8, 15, 22)[k]
                bands(cel, deep(cel, ring(x, ground, rx, rx * .4, a0 + 4 * i, a0 + 30 - cut + 4 * i), [thick * .6, thick * .8, thick * .6]), LIGHT if k < 2 else LIGHT[:4] if k < 4 else LIGHT[:2], (0, .8, 1.6, 2.4, 3.2))

        def height(k, far):
            late = (1 - far) * 3.4  # the far ones first
            up = np.clip((i - late + 1) / 2.4, 0, 1)
            sinks = np.clip((i - 5) / 6, 0, 1)
            return ease(up) * ((26 + 92 * far) * (1 - sinks) ** 1.4 + (13 + 60 * far) * .7 * min(1, (n - 1 - i) / 3))
        choir_at(cel, x, ground, 0, height)
        motes(cel, i, 5, x, ground - 8, 40, 50, 31, 22)
        behind(cel, x, ground)
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 16, 'glow': False, 'at': [48, 110], 'ground': 14, 'strikes': 3}


def dawn_ray():
    """One ray come down between two clouds: it stands on the ground for a breath, and goes back up."""
    n, frames, x, ground = 10, [], 13.5, 66
    for i in range(n):
        cel = Cel(28, 72)
        wide = (.8, 2, 3.8, 3.4, 2.9, 2.4, 1.9, 1.4, 1, .7)[i]
        pool = (0, 5, 9, 10.5, 10, 8.4, 6.4, 4.4, 2.4, 0)[i]
        if pool:
            for k, tone in enumerate(LIGHT[1:] if i < 5 else LIGHT[:3]):
                if pool - 1.7 * k > 1:
                    cel.fill(disc(cel, x, ground, pool - 1.7 * k, (pool - 1.7 * k) * .34), *tone)
        ray(cel, x, ground, 66, wide, LIGHT if i < 5 else LIGHT[:4] if i < 7 else LIGHT[:2], 9)
        if i > 4:  # it lets go of the ground
            cel.c = np.where((np.arange(72)[:, None] > ground - (4, 12, 24, 38, 50)[i - 5]) & (np.arange(72)[:, None] < ground - 3), -1, cel.c)
        motes(cel, i, 3, x, ground - 2, 8, 12, 3, 6)
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 16, 'glow': False, 'at': [14, 58], 'ground': 8}


def dawn_touch():
    """What it leaves on a foe: a small crown of light that opens and is gone."""
    n, frames, x, y = 7, [], 19.5, 19.5
    for i in range(n):
        cel, k = Cel(40, 40), i / n
        for j in range(12):
            a, short = 30 * j + 9 * i, j % 2
            near = 3 + 11 * ease(k * 1.3)
            long = (9, 5)[short] * (1 - .7 * k)
            if short and i > 4:
                continue
            b = np.radians(a)
            shard(cel, x + (near + long / 2) * np.cos(b), y + (near + long / 2) * np.sin(b), a, long, (3, 2)[short] * (1.1 - k), DAWN[:4] if i < 3 else DAWN[1:4], peak=.3)
        if i < 3:
            bands(cel, ball(cel, x, y, (5, 5.6, 3)[i]), LIGHT[1:], (0, 1, 1.9, 2.8))
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 18, 'glow': False, 'at': [20, 20]}


def disk(cel, x, y, wide, high, hot=False):
    """A round shield of light, turned so that it shows `wide` of its half: a rim, a bright field, its boss; edge on, a bar."""
    rim, metal, field, shine = [LIGHT[1], LIGHT[3], LIGHT[4], LIGHT[4]] if hot else [('crown', 1), LIGHT[1], LIGHT[2], LIGHT[4]]
    if wide < 2:
        x, y, high = round(x), round(y), round(high)
        cel.rect(x, y - high, x + 1, y + high, C(*rim))
        cel.rect(x, y - high + 1, x, y + high - 1, C(*field))
        return
    cel.fill(grow(disc(cel, x, y, wide, high)), *rim)
    cel.fill(disc(cel, x, y, wide, high), *metal)
    inner = disc(cel, x, y, wide - 1.1, high - 1.1)
    yy, xx = np.mgrid[0:cel.h, 0:cel.w]
    side = (xx - x) / wide + (yy - y) / high
    cel.fill(inner, *field)
    cel.fill(inner & (side < -.25), *(LIGHT[3] if not hot else LIGHT[4]))
    if wide > 3:
        x, y = round(x), round(y)
        cel.rect(x - 1, y - 1, x, y + 1, C(*metal))
        cel.rect(x - 1, y - 1, x - 1, y, C(*shine))


def faith_round():
    """Three shields of light going round the hero, turned outwards, whoever comes."""
    n, frames, x, y, ground = 12, [], 27.5, 25, 38
    for i in range(n):
        cel = Cel(56, 48)
        three = sorted(((np.sin(np.radians(a)), np.cos(np.radians(a))) for a in (120 * k + 120 * i / n for k in range(3))))
        for near, side in three:
            px, py = x + 19.5 * side, y + 6.5 * near
            for back in (1, 2):  # the light it draws after it
                b = np.radians(np.degrees(np.arctan2(near, side)) - 17 * back)
                dot(cel, x + 19.5 * np.cos(b), y + 6.5 * np.sin(b), 3 - back, back + 1)
            disk(cel, px, py, 1 + 4.4 * abs(near), 6.4 + .6 * near)
            if near < 0:
                behind(cel, x, ground)
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 12, 'loop': True, 'glow': False, 'at': [28, 24], 'ground': 14}


def faith_rises():
    """Faith put up: a round of light climbs from the ground to over the hero's head, and three shields step out of it."""
    n, frames, x, ground = 12, [], 27.5, 48
    for i in range(n):
        cel = Cel(56, 60)
        if i < 7:
            y = ground - (0, 5, 13, 22, 29, 33, 35)[i]
            rx, thick = (12, 17, 19.5, 19.5, 18, 14, 9)[i], (2.4, 3.6, 4, 3.4, 2.6, 1.9, 1.2)[i]
            for a0, a1 in ((180, 360), (0, 180)):
                bands(cel, deep(cel, ring(x, y, rx, rx * .34, a0, a1), [thick * .45, thick * (.6 if a0 else 1), thick * .45]), LIGHT[1:] if i < 5 else LIGHT[:4], (0, .8, 1.6, 2.4))
                if a0:
                    behind(cel, x, ground)
            for k in range(10):  # what it leaves in the air under it
                a, u = np.radians(36 * k + 12), (.3, .8, .5)[k % 3]
                px, py = round(x + rx * np.cos(a)), round(y + rx * .34 * np.sin(a) + 4 + 8 * u)
                if abs(px - x) > 8 and i > 0 and py < ground + 2:
                    cel.rect(px, py, px, py + 1 + k % 2, C(*LIGHT[1 if k % 2 else 3]))
        if 2 < i < 10:
            k = (i - 3) / 6
            for a in (10, 130, 250):
                b = np.radians(a + 60 * k)
                near = np.sin(b)
                disk(cel, x + 19.5 * np.cos(b), ground - 13 + 6.5 * near, 1 + 4.4 * abs(near), 6.4 + .6 * near, hot=i < 6)
            behind(cel, x, ground - 0, 7, 28) if i < 5 else None
        motes(cel, i, 5, x, ground - 6, 20, 26, 14, 12)
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 16, 'glow': False, 'at': [28, 34], 'ground': 14}


def arms_burn():
    """Blessed arms: two licks of light run round at the height of the hands, one after the other, and shed sparks."""
    n, frames, x, y, ground = 10, [], 27.5, 24, 36
    for i in range(n):
        t, cel = i / n, Cel(56, 44)
        for ahead in (False, True):
            part = Cel(56, 44)
            for k in range(2):
                head = 360 * (t / 2 + k / 2) if False else 180 * t + 180 * k
                a = np.radians(np.linspace(head - 118, head, 48))
                path = np.stack([x + 17 * np.cos(a), y + 5.6 * np.sin(a) - 1.2 * np.sin(a * 2 + 1)], 1)
                near = np.sin(a) > -.05
                depth = np.full((44, 56), -9.)
                for j in range(48):
                    if near[j] == ahead:
                        depth = np.maximum(depth, ball(part, *path[j], .4 + 2.7 * (j / 47) ** 1.5))
                bands(part, depth, [LIGHT[0], LIGHT[1], LIGHT[3], LIGHT[4]], (0, .6, 1.1, 1.6))
            cel.c = np.where(part.a, part.c, cel.c)
            if not ahead:
                behind(cel, x, ground)
        for k in range(5):
            u = (t + k / 5) % 1
            a = np.radians(180 * (t - u) + 180 * (k % 2) - 20 + 14 * k)
            if np.sin(a) > -.3 or abs(np.cos(a)) > .5:
                dot(cel, x + 18 * np.cos(a), y + 5.6 * np.sin(a) - 11 * u, 2 if u < .4 else 1, 1 + int(u * 3))
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 12, 'loop': True, 'glow': False, 'at': [28, 22], 'ground': 14}


def arms_lit():
    """The blessing: rays come in from all round to the hero's hands, and take."""
    n, frames, x, y = 11, [], 27.5, 32
    for i in range(n):
        cel = Cel(56, 60)
        if i < 5:
            near = (24, 18, 12, 7, 3)[i]
            for k in range(10):
                a = 36 * k + 18
                b = np.radians(a)
                if np.sin(b) < .92:
                    shard(cel, x + (near + 5) * np.cos(b), y + (near + 5) * .9 * np.sin(b), a + 180, (9, 12, 12, 9, 6)[i], (2, 3, 3.4, 3.2, 2.6)[i], DAWN[:4], peak=.3)
        if i > 3:
            k = i - 4
            for s in (-1, 1):  # a flame at either hand
                high = (9, 17, 19, 16, 12, 7, 3)[k]
                path = np.stack([x + s * 9.5 + s * 1.6 * np.sin(np.linspace(0, 3, 48) + i), np.linspace(y + 5, y + 5 - high, 48)], 1)
                bands(cel, deep(cel, path, np.array([2.6, 3.4, 2.2, .6]) * (1 - .1 * k)), LIGHT[1:] if k < 4 else LIGHT[:3], (0, .8, 1.6, 2.4))
        if 3 < i < 8:
            nova(cel, x, y + 2, (9, 17, 22, 25)[i - 4], (5, 4, 2.6, 1.6)[i - 4], 10 * i, LIGHT[1:] if i < 6 else LIGHT[:3], rays=14, squash=.8, broken=(0, 0, .3, .6)[i - 4])
            behind(cel, x, y + 15, 7, 26)
        motes(cel, i, 5, x, y + 6, 14, 16, 41, 9)
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 16, 'glow': False, 'at': [28, 34]}


def wing(cel, x, y, side, spread, lift=0., keep=1.):
    """A wing of light from the shoulder at (x, y): `spread` from folded (0) to open (1), its feathers from the longest, at its
    tip, to the short ones by the back. `keep`: the share of them still there."""
    feathers = 11
    for k in range(feathers):
        u = k / (feathers - 1)  # 0 at the tip of the wing, 1 by the back
        if u > keep:
            continue
        # the arm: up and out, then along
        root = np.array([x, y]) + np.array([side * (3 + 17 * (1 - u) ** .8 * (.35 + .65 * spread)), -(15 * np.sin(np.pi * min(1, .15 + .62 * (1 - u))) * (.55 + .45 * spread))])
        a = np.radians(np.interp(u, (0, .35, 1), (68 - 62 * (1 - spread), 34 - 60 * (1 - spread), -34 + 0 * spread)))  # up from flat
        long = np.interp(u, (0, .25, .6, 1), (27, 29, 23, 13)) * (.62 + .38 * spread)
        tip = root + long * np.array([side * np.cos(a), -np.sin(a)]) + (0, lift * u)
        mid = (root + tip) / 2 + np.array([side * 1.5, -2.4 * spread])
        depth = deep(cel, curve(root, mid, tip), [2.2, 2.9, 2.6, .7])
        bands(cel, depth, [LIGHT[1], LIGHT[2], LIGHT[4]] if k % 2 else [LIGHT[1], LIGHT[3], LIGHT[4]], (0, .9, 1.7))
    arm = np.array([np.array([x, y]) + np.array([side * (1 + 19 * v ** .8 * (.35 + .65 * spread)), -(15 * np.sin(np.pi * min(1, .15 + .62 * v)) * (.55 + .45 * spread)) + 1]) for v in np.linspace(0, 1, 48)])
    bands(cel, deep(cel, arm, [2, 3, 2.6, 1.4]), [LIGHT[2], LIGHT[4]], (0, 1))


def angel_wings():
    """Someone who lifts the hero up again: two wings of light open behind them for a breath, and only their feathers are left."""
    n, frames, x, y, ground = 14, [], 47.5, 52, 70
    for i in range(n):
        cel = Cel(96, 84)
        spread = (0, .12, .5, .88, 1.04, 1, .97, .95, .97, 1, 1, 1, 1, 1)[i]
        if i < 11:
            for side in (-1, 1):
                wing(cel, x, y - (0, 1, 3, 4, 4, 3, 2, 2, 2, 3, 4)[i], side, spread, (0, 0, 2, 3, -3, -2, 0, 1, 1, 0, 0)[i])
        if i > 7:  # they go feather by feather, upwards
            cel.c = np.where(noise(84, 96, 5, 6) < (.18, .42, .7, 1, 1, 1)[i - 8], -1, cel.c)
            dice = np.random.default_rng(4)
            for k in range(16):
                u = (i - 7.4 - 2 * dice.random()) / 6
                fx, fy, turn = x + 84 * (dice.random() - .5), y - 34 * dice.random() + 6, 360 * dice.random()
                if 0 < u < 1 and abs(fx - x) > 9:
                    shard(cel, fx + 3 * np.sin(6 * u + turn), fy - 16 * u, -60 + 30 * np.sin(6 * u + turn), 7 * (1 - .6 * u), 2.6 * (1 - .6 * u), DAWN[:4] if u < .5 else DAWN[1:4])
        if 0 < i < 9:  # the light on the ground they stand up in
            rx, thick = (0, 9, 16, 22, 26, 28.5, 30, 31, 31.5)[i], (0, 3.4, 3.8, 3, 2.3, 1.8, 1.4, 1, .8)[i]
            for a0 in range(0, 360, 45):
                bands(cel, deep(cel, ring(x, ground, rx, rx * .34, a0, a0 + 45 - max(0, i - 4) * 7), [thick * .6, thick * .8, thick * .6]), LIGHT[1:] if i < 4 else LIGHT[:3], (0, .8, 1.6, 2.4))
        behind(cel, x, ground)
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 12, 'glow': False, 'at': [48, 56], 'ground': 14}


# ---- the oracle's care, and their last word ----
def renewal_rises():
    """A spring of small stars: they come up out of the ground round the hero, winding, and meet over their head."""
    n, frames, x, ground = 13, [], 23.5, 46
    for i in range(n):
        cel = Cel(48, 60)
        for ahead in (False, True):
            for strand in range(3):
                for k in range(9):  # a strand: its head, and what follows it
                    u = (i + 1.4) / 9 - k * .035
                    if not 0 < u < 1 or i - k * .4 > 9:
                        continue
                    a = np.radians(120 * strand + 430 * u + 20)
                    wide = 17 * (1 - u ** 2.2)
                    if (np.sin(a) > 0) == ahead:
                        px, py = x + wide * np.cos(a), ground - 38 * u + 5 * np.sin(a) * (1 - u)
                        size = 3 if k == 0 else 2 if k < 4 else 1
                        if k:
                            cel.rect(round(px), round(py), round(px) + size - 1, round(py) + size - 1, C(*(NIGHT[4] if k < 2 else NIGHT[3] if k < 4 else NIGHT[2] if k < 7 else NIGHT[1])))
                        else:
                            dot(cel, px, py, 3, 0)
            if not ahead:
                behind(cel, x, ground)
        if 7 < i < 12:
            five(cel, x, ground - 39, (4, 6.4, 5, 2.6)[i - 8], 9 * i, hot=i < 10)
        motes(cel, i, 8, x, ground - 18, 11, 6, 2, 7)
        frames.append(cel)
    return {'frames': frames, 'fps': 15, 'glow': False, 'at': [24, 32], 'ground': 14}


def renewal_round():
    """And back: one star after another comes up beside the hero as long as it lasts."""
    n, frames, x, ground = 14, [], 23.5, 42
    for i in range(n):
        t, cel = i / n, Cel(48, 52)
        for ahead in (False, True):
            for k in range(4):
                u = (t + k / 4) % 1
                a = np.radians(97 * k * 2 + 150 * u)
                if (np.sin(a) > 0) != ahead:
                    continue
                wide = 16.5 - 3 * u
                for back in range(5, -1, -1):
                    v = u - back * .035
                    if v < 0:
                        continue
                    b = a - np.radians(150 * .035 * back)
                    px, py = x + wide * np.cos(b), ground - 33 * v + 4.6 * np.sin(b)
                    if back:
                        cel.dot(round(px), round(py), C(*(NIGHT[3] if back < 3 else NIGHT[2] if back < 5 else NIGHT[1])))
                    elif u < .88:
                        dot(cel, px, py, 3 if .1 < u < .72 else 2, 0 if u < .6 else 1)
            if not ahead:
                behind(cel, x, ground)
        frames.append(cel)
    return {'frames': frames, 'fps': 10, 'loop': True, 'glow': False, 'at': [24, 28], 'ground': 14}


def slanted(x, y, rx, ry, tilt, a0, a1, n=48):
    """Part of a ring that hangs in the air at (x, y), `tilt` degrees over, from the angle a0 to a1; under 180 is the near side."""
    a, b = np.radians(np.linspace(a0, a1, n)), np.radians(tilt)
    u, v = rx * np.cos(a), ry * np.sin(a)
    return np.stack([x + u * np.cos(b) - v * np.sin(b), y + u * np.sin(b) + v * np.cos(b)], 1)


def sphere(cel, x, y, ground, size, turn, thick, far=True, near=True):
    """The heavens, small, round whoever reads them: two rings across each other, a star going round on each."""
    for front in (False, True):
        if not (near if front else far):
            continue
        for k, tilt in enumerate((24, -24)):
            a0, a1 = (0, 180) if front else (180, 360)
            path = slanted(x, y, 23 * size, 7.4 * size, tilt, a0, a1)
            cel.fill(deep(cel, path, [thick + .8] * 2) > 0, *NIGHT[1])
            bands(cel, deep(cel, path, [thick] * 2), (NIGHT[3:5] if front else NIGHT[2:4]), (0, .7))
            for back in range(3, -1, -1):
                a = (turn * (1, -1)[k] + 140 * k - 9 * back * (1, -1)[k]) % 360
                if (a < 180) == front:
                    px, py = slanted(x, y, 23 * size, 7.4 * size, tilt, a, a, 1)[0]
                    if back:
                        dot(cel, px, py, 2 if back < 3 else 1, back)
                    else:
                        five(cel, px, py, 4.2 * min(size, 1), turn, hot=front)
        if not front:
            behind(cel, x, ground, 8, 30)


def heavens_round():
    """Providence, as long as it guards: the heavens turn round the hero, small enough to be read."""
    n, frames = 12, []
    for i in range(n):
        cel = Cel(64, 56)
        sphere(cel, 31.5, 27, 43, 1, 360 * i / n, 1)
        frames.append(cel)
    return {'frames': frames, 'fps': 9, 'loop': True, 'glow': False, 'at': [32, 29], 'ground': 14}


def heavens_rise():
    """Someone looked ahead: a star comes down over the hero, opens, and the rings of the heavens swing out of it round them."""
    n, frames, x, ground = 14, [], 31.5, 66
    for i in range(n):
        cel = Cel(64, 80)
        if i < 4:
            y = (6, 14, 24, 34)[i]
            bands(cel, deep(cel, np.linspace((x, max(0, y - 22)), (x, y), 48), [.5, 1.4, 2.6]), NIGHT[1:], (0, .8, 1.4, 2))
            five(cel, x, y, (5, 6.4, 7.6, 9)[i], 12 * i, hot=True)
        else:
            k = i - 4
            size = (.36, .72, 1.02, 1.12, 1.06, 1, 1, 1, 1, 1)[k]
            y = 50 - 13 * (1 - min(1, k / 2.5)) ** 2
            if i < 11:
                sphere(cel, x, y, ground, size, 40 * i, (2.6, 2.4, 2, 1.6, 1.2, 1, 1)[k])
            if k < 5:
                rx, thick = (12, 21, 27, 30, 31)[k], (3.6, 3, 2.2, 1.5, 1)[k]
                for a0 in range(0, 360, 30):
                    bands(cel, deep(cel, ring(x, ground, rx, rx * .34, a0, a0 + 30 - (0, 0, 3, 10, 19)[k]), [thick * .6, thick * .8, thick * .6]), LIGHT[1:] if k < 2 else LIGHT[:3], (0, .8, 1.6, 2.4))
                behind(cel, x, ground, 8, 30)
            if k < 3:
                for a in range(0, 360, 30):
                    b, far = np.radians(a + 12), (10, 19, 27)[k]
                    shard(cel, x + far * np.cos(b), y - 6 + far * np.sin(b), a + 12, (11, 9, 6)[k], (3, 2.4, 1.6)[k], DAWN[:4], peak=.3)
        motes(cel, i, 6, x, ground - 18, 22, 18, 8, 14)
        frames.append(cel)
    return {'frames': frames, 'fps': 15, 'glow': False, 'at': [32, 52], 'ground': 14}


def script(x, y, rx, ry, a0, a1, n=96):
    """A line written round the hero, from the angle a0 to a1: it runs as a pen does, and says nothing."""
    a = np.radians(np.linspace(a0, a1, n))
    return np.stack([x + rx * np.cos(a), y + ry * np.sin(a) + 1.3 * np.sin(9 * a)], 1), np.sin(a)


def written(cel, x, y, rx, ry, a0, a1, ground, thick=1.1, tones=LIGHT, pen=True):
    """That line, behind the hero and before them."""
    path, near = script(x, y, rx, ry, a0, a1)
    for front in (False, True):
        depth, under = np.full((cel.h, cel.w), -9.), np.full((cel.h, cel.w), -9.)
        for j, (p, s) in enumerate(zip(path, near)):
            if (s > 0) == front:
                old = j / len(path)  # it dries as it goes
                t = thick * (.5 + .55 * old + .4 * np.sin(j * .5) ** 2)  # thick down, thin up
                depth, under = np.maximum(depth, ball(cel, *p, t)), np.maximum(under, ball(cel, *p, t + .7))
        cel.fill(under > 0, *LIGHT[0])
        bands(cel, depth, [tones[1], tones[3], tones[4]], (0, .5, .95))
        if pen and (near[-1] > 0) == front:
            five(cel, *path[-1], 4.6, a1 / 2, hot=True)
        if not front:
            behind(cel, x, ground, 8, 30)


def fate_round():
    """The better line, written round the hero for as long as it holds."""
    n, frames, x, ground = 12, [], 31.5, 40
    for i in range(n):
        cel = Cel(64, 52)
        turn = 360 * i / n
        written(cel, x, 27, 24, 8, turn - 285, turn, ground)
        frames.append(cel)
    return {'frames': frames, 'fps': 8, 'loop': True, 'glow': False, 'at': [32, 26], 'ground': 14}


def fate_rewritten():
    """The line that was written runs through the hero; it is struck out, and falls away in ash; and a better one is written,
    from the ground up and all the way round them, until it closes over their head."""
    n, frames, x, ground = 16, [], 47.5, 94
    dice = np.random.default_rng(5)
    ash = [(dice.random(), dice.random(), dice.random()) for _ in range(40)]
    y = 72
    for i in range(n):
        cel = Cel(96, 112)
        if i < 5:  # what was written, in night
            far = (.34, .8, 1, 1, 1)[i]
            us = np.linspace(0, far, 120)
            path = np.stack([2 + 92 * us, y + 2.4 * np.sin(us * 34) - 2 * np.abs(np.sin(us * 21)) + (us - .5) * 5], 1)
            if i > 2:  # cut, and the two ends drop
                gap = (0, 0, 0, 9, 20)[i]
                off = path[:, 0] - x
                path[:, 1] += (i - 2) ** 2 * 3 * np.clip(1 - np.abs(off) / 48, 0, 1)
                parts = [path[off < -gap], path[off > gap]]
            else:
                parts = [path]
            for part in parts:
                if len(part) > 3:
                    part = part[np.linspace(0, len(part) - 1, 48).astype(int)]
                    cel.fill(deep(cel, part, [2.6, 2.6]) > 0, *NIGHT[0])
                    bands(cel, deep(cel, part, [1.7, 1.7]), NIGHT[2:5] if i < 3 else NIGHT[1:3], (0, .7, 1.2))
            behind(cel, x, ground, 8, 30) if i < 2 else None
        if 2 <= i < 6:  # the stroke of the pen through it
            k = i - 2
            a, b = np.array([x + 34, y - 34]), np.array([x - 34, y + 26])
            head, tail = (.62, 1, 1, 1)[k], (0, 0, .4, .8)[k]
            bands(cel, deep(cel, np.linspace(a + (b - a) * tail, a + (b - a) * head, 48), [.6, (3.6, 4.4, 2.6, 1.2)[k], .6]), LIGHT, (0, .8, 1.6, 2.4, 3.1))
        if i > 3:  # ash of the old one
            for u0, lag, side in ash:
                u = (i - 3 - 1.5 * lag) / 6
                if 0 < u < 1:
                    px, py = round(4 + 88 * u0 + 4 * np.sin(5 * u + 9 * side)), round(y + 4 + 22 * u ** 1.5 + 5 * side)
                    cel.rect(px, py, px + (u < .4), py, C(*NIGHT[3 if u < .3 else 2 if u < .65 else 1]))
        if 4 < i < 15:  # the new one, turn after turn
            k = i - 5
            grow_, end = min(1, (k + 1) / 7), 640 * min(1, (k + 1) / 7) ** .8
            a = np.linspace(max(0, end - 560), end, 200)
            u = a / 640
            r = np.radians(a + 60)
            wide = 33 * (1 - .52 * u ** 1.6)
            path = np.stack([x + wide * np.cos(r), ground - 4 - 52 * u + wide * .33 * np.sin(r) + 1.2 * np.sin(9 * r)], 1)
            thin = 1 if k < 8 else .6
            for front in (False, True):
                depth, under = np.full((cel.h, cel.w), -9.), np.full((cel.h, cel.w), -9.)
                for j in range(len(path)):
                    if (np.sin(r[j]) > 0) == front and (k < 8 or (j * 7) % 10 < 5):
                        t = thin * (.6 + 1.1 * j / len(path) + .7 * np.sin(j * .22) ** 2)  # thick down, thin up
                        depth, under = np.maximum(depth, ball(cel, *path[j], t)), np.maximum(under, ball(cel, *path[j], t + .7))
                cel.fill(under > 0, *LIGHT[0])
                bands(cel, depth, [LIGHT[1], LIGHT[3], LIGHT[4]], (0, .5, 1))
                if not front:
                    behind(cel, x, ground, 8, 30)
            if k < 8:
                five(cel, *path[-1], 5.4, 30 * i, hot=True)
        if 10 < i < 15:  # it closes: the page is lit
            k = i - 11
            rx, thick = (18, 32, 41, 45)[k], (5, 3.8, 2.2, 1.1)[k]
            for a0 in range(0, 360, 30):
                bands(cel, deep(cel, ring(x, ground, rx, rx * .36, a0, a0 + 30 - (0, 0, 7, 17)[k]), [thick * .6, thick * .8, thick * .6]), LIGHT[1:] if k < 2 else LIGHT[:3], (0, .8, 1.6, 2.4))
            for a in range(0, 360, 30):
                b, far = np.radians(a + 15), (9, 17, 24, 29)[k]
                shard(cel, x + far * np.cos(b), 34 + far * np.sin(b), a + 15, (12, 11, 8, 4)[k], (3.4, 2.8, 2, 1.2)[k], DAWN[:4], peak=.3)
            behind(cel, x, ground, 8, 30)
        motes(cel, i, 11, x, ground - 20, 30, 24, 19, 20)
        frames.append(cel)
    return {'frames': frames, 'fps': 15, 'glow': False, 'at': [48, 80], 'ground': 14}


# ---- the dawn's great ones ----
def sun_at(cel, x, y, r, turn, long=1., hot=False, points=16):
    """A sun in the sky: a white heart, a crown of points long and short that turns."""
    for k in range(points):
        a, short = 360 / points * k + turn, k % 2
        b = np.radians(a)
        out = (13, 7)[short] * long
        shard(cel, x + (r + 1 + out / 2) * np.cos(b), y + (r + 1 + out / 2) * np.sin(b), a, out, (4.4, 3)[short], DAWN[:4] if hot else DAWN[1:4], peak=.22)
    bands(cel, ball(cel, x, y, r), LIGHT, (0, 1, 2.4, 4.6, 7))


def sun_stands():
    """The second sun, over the field for as long as it takes: its crown turns, and what it lights is drawn on the ground."""
    n, frames, x, y, ground = 8, [], 47.5, 30, 124
    for i in range(n):
        t, cel = i / n, Cel(96, 144)
        for side in (-1, 1):  # the edge of its light, down to the ground
            for k in range(3):
                a = np.array([x + side * (15 - 3 * k), y + 12 + k]), np.array([x + side * (45 - 13 * k), ground - 2 + 4 * k])
                for j in range(26):
                    u = j / 26
                    if (j - 2 * i) % 8 < 4 and u > .08:
                        p = a[0] + (a[1] - a[0]) * u
                        cel.rect(round(p[0]), round(p[1]), round(p[0]), round(p[1]) + 2, C(*LIGHT[2 if k == 0 else 1]))
        for a0 in range(0, 360, 24):
            bands(cel, deep(cel, ring(x, ground, 45, 15.5, a0 + 24 * t, a0 + 15 + 24 * t), [.8, 1.5, .8]), LIGHT[1:3], (0, .7))
        sun_at(cel, x, y, 14.5 + .5 * np.sin(TAU * t), 45 * t, .85 + .15 * np.sin(TAU * t))
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 9, 'loop': True, 'glow': False, 'at': [48, 110], 'ground': 14}


def second_sun():
    """Before it: light drawn in from the whole sky to one point; then it is noon, and the ground goes white out to its edge."""
    n, frames, x, y, ground = 13, [], 47.5, 30, 124
    for i in range(n):
        cel = Cel(96, 144)
        if i < 4:  # the beat before
            for k in range(14):
                a = 360 / 14 * k + 9
                b, far = np.radians(a), (40, 29, 18, 9)[i] + (k % 3) * 4
                px, py = x + far * np.cos(b), y + far * np.sin(b)
                shard(cel, px, py, a + 180, (12, 15, 13, 8)[i], (2, 2.8, 3.2, 3)[i], DAWN[:4], peak=.3)
        else:
            k = i - 4
            if k < 4:  # it is lit
                sun_at(cel, x, y, (20, 18, 16, 15)[k], 11 * k, (1.7, 1.45, 1.2, 1)[k], hot=True)
            rx, thick = (15, 30, 39, 43.5, 45.5, 46.5, 47, 47, 47)[k], (8, 7, 5.4, 4, 3, 2.2, 1.6, 1.1, .8)[k]
            cut = (0, 0, 0, 0, 3, 8, 13, 19, 25)[k]
            for a0 in range(0, 360, 30):
                bands(cel, deep(cel, ring(x, ground, rx - thick * .4, (rx - thick * .4) * .35, a0 + 5 * k, a0 + 30 - cut + 5 * k), [thick * .7, thick * .9, thick * .7]), LIGHT if k < 3 else LIGHT[:4] if k < 5 else LIGHT[:2], (0, .8, 1.7, 2.7, 3.8))
            if k < 6:  # what the ring throws up
                for a0 in range(12, 360, 24):
                    px, py = ring(x, ground, rx, rx * .35, a0 + 5 * k, a0 + 5 * k)[0]
                    high = (6, 12, 15, 12, 8, 4)[k] * (.6 + .4 * ((a0 // 24) % 2))
                    if py < ground - 6 or abs(px - x) > 12:
                        shard(cel, px, py - high / 2, -90, high, 2.4, DAWN[:4] if k < 3 else DAWN[1:4], peak=.8)
        behind(cel, x, ground)
        motes(cel, i, 6, x, ground - 6, 42, 24, 77, 26)
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 15, 'glow': False, 'at': [48, 110], 'ground': 14, 'strikes': 5}


CREST = [(3.5, 25, 2.6), (24.5, 27, 2.6), (9.5, 34, 3), (18.5, 40, 3.4), (28.5, 21, 2.3)]  # its rays: where, how high, how wide


def dawn_crest():
    """A stretch of the dawn that rolls over the ground: a low bank of light, and long rays standing in it."""
    n, frames, x, ground = 8, [], 15.5, 48
    for i in range(n):
        t, cel = i / n, Cel(32, 56)
        for k, (px, high, wide) in enumerate(CREST):
            a = TAU * (t + k * .37)
            ray(cel, px + .8 * np.sin(a), ground, high * (.86 + .14 * np.sin(a + k)), wide * (.9 + .1 * np.sin(a)), LIGHT[1:], (px - x) * -.3)
        cel.fill(disc(cel, x, ground, 15, 4.4), *LIGHT[1])
        cel.fill(disc(cel, x, ground - .6, 13, 3.4), *LIGHT[3])
        cel.fill(disc(cel, x - 1, ground - 1, 10, 2.2), *LIGHT[4])
        for k in range(4):
            u = (t + k / 4) % 1
            px, py = round(4 + 8 * k + 2 * np.sin(6 * u)), round(ground - 12 - 28 * u)
            cel.rect(px, py, px, py + (u < .5), DAWN[min(1 + int(u * 3), 3)])
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 14, 'loop': True, 'glow': False, 'at': [16, 38], 'ground': 13}


def dawn_crest_out():
    """Where it ends: the rays go up, and the bank with them."""
    n, frames, x, ground = 9, [], 15.5, 48
    for i in range(n):
        cel, k = Cel(32, 56), i / n
        for j, (px, high, wide) in enumerate(CREST):
            high, foot = high * (1 - k) ** .8, ground - 20 * k * (1 if j % 2 else .6)
            if high > 3:
                ray(cel, px + (px - x) * .3 * k, foot, high, wide * (1 - .6 * k), LIGHT[1:] if k < .5 else LIGHT[:3], (px - x) * -.3)
        if i < 5:
            cel.fill(disc(cel, x, ground, 15 - i, 4.4 - .8 * i), *LIGHT[1])
            cel.fill(disc(cel, x, ground - .4, 12 - 2 * i, 3 - .6 * i), *LIGHT[3])
        motes(cel, i, 2, x, ground - 4, 13, 14, 23, 9)
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 14, 'glow': False, 'at': [16, 38], 'ground': 13}


def bell_tolls():
    """One bell for all of them: it comes out of the light over the crowd, swings back, and tolls; its note goes out over the ground."""
    n, frames, x, foot, ground = 15, [], 47.5, 54, 124
    for i in range(n):
        cel = Cel(96, 144)
        big = Cel(48, 48)
        swing = (0, -5, -9, -4, 6, 9, 5, -3, -5, -2, 2, 1, 0, 0, 0)[i]
        if i > 3:  # the note: rings in the air off the bell, and one over the ground
            k = i - 4
            for lag in (0, 3):
                u = (k - lag) / 6
                if 0 <= u < 1:
                    r = 20 + 27 * ease(u)
                    for a0 in range(0, 360, 20):
                        arc_ = np.radians(np.linspace(a0 + 7 * k, a0 + 20 - 13 * u + 7 * k, 48))
                        path = np.stack([x + r * np.cos(arc_), foot - 17 + r * .92 * np.sin(arc_)], 1)
                        bands(cel, deep(cel, path, [2.2 * (1 - .7 * u)] * 2), LIGHT[1:] if u < .3 else LIGHT[:3], (0, .8, 1.5, 2.1))
            if k < 9:
                rx, thick = (14, 28, 37, 42, 44.5, 46, 47, 47, 47)[k], (7, 6, 4.6, 3.4, 2.5, 1.9, 1.4, 1, .8)[k]
                cut = (0, 0, 0, 0, 3, 8, 13, 19, 25)[k]
                for a0 in range(0, 360, 30):
                    bands(cel, deep(cel, ring(x, ground, rx - thick * .4, (rx - thick * .4) * .35, a0, a0 + 30 - cut), [thick * .6, thick * .8, thick * .6]), LIGHT if k < 2 else LIGHT[:4] if k < 4 else LIGHT[:2], (0, .8, 1.7, 2.7, 3.6))
            if k < 4:  # the light it lets fall
                for side in (-1, 1):
                    ray_ = np.linspace((x + side * 9, foot + 3), (x + side * (22 + 5 * k), ground - 4), 48)
                    bands(cel, deep(cel, ray_, [.6, (2.4, 1.8, 1.2, .7)[k]]), LIGHT[1:4], (0, .8, 1.5))
        if i < 12:
            part = Cel(96, 144)
            bell_at(part, x, foot + (-10, -4, 0, 0, 0, 0, 0, 0, 0, 0, -1, -3)[i], swing, hot=i in (0, 4, 5))
            if i < 1 or i > 9:  # out of light, and back into it
                keep = noise(144, 96, 4, 3) > (.4 if i < 1 else (.3, .6)[i - 10])
                part.c = np.where(keep, part.c, -1)
            cel.c = np.where(part.a, part.c, cel.c)
            if 3 < i < 10:  # its tongue
                cel.fill(disc(cel, round(x + swing * 1.25), foot + 3, 2.6, 2.6), *LIGHT[1])
                cel.fill(disc(cel, round(x + swing * 1.25) - .5, foot + 2.5, 1.5, 1.5), *LIGHT[3])
        motes(cel, i, 9, x, foot, 20, 26, 5, 16)
        frames.append(clean(cel))
    return {'frames': frames, 'fps': 14, 'glow': False, 'at': [48, 110], 'ground': 14, 'strikes': 4}


SPELLS = {f.__name__: f() for f in (star_strikes, constellation, hour_stops, hung_sand, held, choir, choir_opens, dawn_ray, dawn_touch, faith_round, faith_rises, arms_burn, arms_lit,
                                    angel_wings, renewal_rises, renewal_round, heavens_round, heavens_rise, fate_round, fate_rewritten, sun_stands, second_sun, dawn_crest, dawn_crest_out, bell_tolls)}
