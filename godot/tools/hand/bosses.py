"""The great foes: `python bosses.py [hollow_king fafnyr ...]` draws their sheets (row 0 towards us, row 1 away; both go right), their _lit.png and bosses.json."""
import json
import os
import sys
from functools import partial
from multiprocessing import Pool

import numpy as np

from clay import Clay, Joint, Skin, fur, scales, turned
from kit import C, INK, RAMP, WORLD, grid, rng, write

HERE = os.path.join(WORLD, 'bosses')
COLUMNS = [('idle', 4, 5), ('walk', 6, 7), ('windup', 3, 6), ('attack', 4, 12), ('hurt', 1, 8), ('roar', 3, 5), ('death', 6, 6)]


def mix(a, b, k):
    return tuple(np.asarray(a, float) * (1 - k) + np.asarray(b, float) * k)


def surface(clay, p, skin, lx=0, ly=0):
    """A sheet of cloth, hide or water: `p`, its points (rows, columns, 3), close enough together to leave no hole. Its wrong side has `facet` 1."""
    with np.errstate(all='ignore'):  # Accelerate cries wolf over a big sheet
        v = p @ clay.view.T
    du, dv = np.gradient(v, axis=0), np.gradient(v, axis=1)
    n = np.cross(dv, du)
    n = n / np.maximum(1e-6, np.linalg.norm(n, axis=-1, keepdims=True))
    wrong = n[..., 2] < 0
    n = np.where(wrong[..., None], -n, n)
    there = np.isfinite(v).all(-1) & np.isfinite(n).all(-1)
    v = np.where(there[..., None], v, -1e4)
    x, y = np.round(clay.foot[0] + v[..., 0]).astype(int), np.round(clay.foot[1] - v[..., 1]).astype(int)
    on = there & (x >= 0) & (x < clay.w) & (y >= 0) & (y < clay.h)
    o = np.argsort(v[..., 2][on], kind='stable')
    at = (y[on][o], x[on][o])
    def grid_of(a, empty=0.):
        a = np.broadcast_to(a, x.shape)[on][o]
        out = np.full((clay.h, clay.w), empty)
        out[at] = a
        return out
    z = grid_of(v[..., 2], -1e6)
    clay.lay(z > -1e6, z, np.stack([grid_of(n[..., k]) for k in range(3)], -1), grid_of(lx), grid_of(ly), skin, grid_of(wrong).astype(int))


def bell(clay, top, low, r0, r1, skin, folds=8, deep=.1, a0=0., a1=2 * np.pi, curve=1.3, phase=0., torn=0., cloth=(80, 460)):
    """A skirt hung from the point `top` to the point `low`: its half-axes (forward, right) `r0` there, `r1` here. The angles `a0`..`a1`, 0 in front. `torn`: how deep the years have bitten its hem. lx: the angle, ly: 0..1 down it."""
    t, a = np.linspace(0, 1, cloth[0])[:, None], np.linspace(a0, a1, cloth[1])[None]
    bite = 1 - torn * np.maximum(0, np.sin(5.3 * a + 1) * np.sin(3.1 * a) + .5 * np.abs(np.sin(11 * a)) - .2)
    k = t ** curve
    wave = 1 + deep * t * (np.sin(folds * a + phase) + .45 * np.sin(folds * 1.7 * a + 2 + phase))
    f = (r0[0] + (r1[0] - r0[0]) * k) * wave * np.cos(a)
    s = (r0[1] + (r1[1] - r0[1]) * k) * wave * np.sin(a)
    fall = (t * bite)[..., None]
    mid = np.asarray(top, float) * (1 - fall) + np.asarray(low, float) * fall
    surface(clay, mid + np.stack(np.broadcast_arrays(f, 0 * f, s), -1), skin, np.broadcast_to(a, f.shape), np.broadcast_to(t, f.shape))


def tilted(rows, slope):
    """A map by hand leaning: its columns slip down by `slope` px a column."""
    w, h = len(rows[0]), len(rows)
    slip = [round((x - w / 2) * slope) for x in range(w)]
    low = min(slip)
    out = [['.'] * w for _ in range(h + max(slip) - low)]
    for y, row in enumerate(rows):
        for x, ch in enumerate(row):
            out[y + slip[x] - low][x] = ch
    return [''.join(r) for r in out]


# ---- the Hollow King: the last of them, with the first lamp he ever took -----------------------------------------------------------------------
def trimmed(front=False, hem=.9):
    """A robe's fur hem (and its two front edges), a thread of old gold above it; its lining is a tone down."""
    def over(clay, cel, m, v):
        a, t = clay.lx, clay.ly
        cel.shade(m & (clay.facet == 1), -2)
        edge = t > hem + .02 * np.sin(23 * a)
        thread = t > hem - .04
        if front:
            edge |= np.minimum(np.abs(a - front[0]), np.abs(a - front[1])) < .09 + .03 * np.sin(31 * t)
        cel.fill(m & thread & ~edge, 'tarnish', 1 + (v > .3))
        cel.fill(m & edge, 'moult', 0 + (v > -.1) + (v > .25) + (v > .7))
    return over


ERMINE = Skin('moult', 0, (-.4, .0, .42, .86), rag=(2.6, 4.2), grain=fur(1.6, 7, .4, 4), group='ermine', line=0)
ROBE = Skin('robe', 1, (-.3, .12, .5, .86))
CAPE = ROBE.like(over=trimmed((1.15, 2 * np.pi - 1.15)))
GOWN = Skin('shroud', 0, (.0, .5, .9, 2), over=trimmed(hem=.975))
SLEEVE = ROBE.like(group='sleeve')
BONE = Skin('pallor', 1, (-.25, .15, .5, .85), group='bone')
BEARD = Skin('moult', 1, (-.3, .1, .5, .86), rag=(1.2, 5), grain=fur(1.5, 12, .4, 4), group='beard')
def cold(clay, cel, m, v):
    """The blow's trail: bright where the lantern is, going out behind it; it shines at night."""
    tone = 1 + (clay.lx > .3).astype(int) + (clay.lx > .62) + (clay.lx > .86)
    cel.fill(m, 'soul', tone)
    cel.glow = np.where(m, C('soul', 0) + np.clip(tone + 1, 0, 4), cel.glow)


TRAIL = Skin('soul', 2, over=cold)
BRASS = Skin('tarnish', 0, (-.2, .25, .65, .92))
POST = Skin('iron', 0, (-.1, .35, .8, 2))

KEY = {'k': INK, 'K': C('ink', 1), 'p': C('pallor', 1), 'P': C('pallor', 2), 'b': C('pallor', 3), 'B': C('pallor', 4), 'W': C('pallor', 5), 'd': C('pallor', 0),
       'x': C('ink', 0), 'e': (C('soul', 2), C('soul', 3)), 'E': (C('soul', 3), C('soul', 4)), 'f': (C('soul', 1), C('soul', 1)),
       'h': C('frostfur', 5), 'H': C('frostfur', 4), 'i': C('frostfur', 3), 'I': C('frostfur', 2), 'j': C('frostfur', 1),
       'g': C('tarnish', 3), 'G': C('tarnish', 4), 'Y': C('tarnish', 5), 'o': C('tarnish', 2), 'O': C('tarnish', 1), 'Q': C('tarnish', 0),
       'r': C('red', 2), 'R': C('red', 3), 'q': C('red', 1), 'v': C('leaf', 4), 'V': C('leaf', 3), 'm': C('red', 0), 't': C('plaster', 5), 'u': C('plaster', 3), '#': C('timber', 1)}
CROWN = [
    '..............YG..............',
    '....YG........Go..............',
    '....Go.......kGGk.............',
    'Y....GG......YGgo............G',
    'Go...GGk....YGGggo.....g....Go',
    '.Gg..YGgk...YGrrgo...kGGgo.Go.',
    '.YGg.YGGgk.YGGRrqgo.kGGggogGo.',
    '.YGGgYGGGgkYGGGrggokGGGggogGo.',
    '..YGGGGGGGgGGGGgggggGGgggogo..',
    '..YGGGGGGGGGGGgggggggggggooo..',
    '..YYGGGGGGGGGGggggggggggooOo..',
    '..OooooooooooooooooooooooOOQ..',
    '..GrGGGGrGGGGRrgggggrggggroO..',
    '..GqGGGGqGGGGrqgggggqggggqoO..',
    '...OOOoooooooooooooooooOOOQ...',
    '.....QQQOOOOOOOOOOOOOQQQQ.....']
CROWN_BACK = [
    '..............YG..............',
    '..............Go........YG....',
    '.............kGgk.......Go....',
    'Y............YGgo......YG....G',
    'Go...g......YGGggo....kGgo..Go',
    '.Gg..YGgk...YGGggo...kGGgo.Go.',
    '.YGg.YGGgk.YGGGgggo.kGGggogGo.',
    '.YGGgYGGGgkYGGGgggokGGGggogGo.',
    '..YGGGGGGGgGGGGgggggGGgggogo..',
    '..YGGGGGGGGGGGgkkggggggggooo..',
    '..YYGGGGGGGGGGgOkgggggggooOo..',
    '..OooooooooooooOooooooooooOQ..',
    '..GGGGGrGGGGGGGggggggrggggoO..',
    '...OOOoooooooooooooooooOOOQ...',
    '.....QQQOOOOOOOOOOOOOQQQQ.....']
KING_FACE = {  # skin on a skull, and a cold light a long way in
    'calm': [
        '...dddddddddd...',
        '..ddpPPPPPPpdd..',
        '.ddPPbbbPPbPPdd.',
        '.dpPbbbbbPbbbPd.',
        '.dpxxxbbbPbbxxd.',
        '.dpxxxxxbPxxxxd.',
        '.dpdxxEebPxEedd.',
        '.dPPdxxxbPxxdPd.',
        '.dbPdddPbxxddPd.',
        '..dbPdPPPxxPdd..',
        '..ddPdxxxxxxdd..',
        '...ddPxPxPxPdd..',
        '...ddxPxPxPxd...',
        '....dpPPPPpd....',
        '.....dddddd.....'],
    'roar': [
        '...dddddddddd...',
        '..ddpPPPPPPpdd..',
        '.ddPPbbbPPbPPdd.',
        '.dpPbbbbbPbbbPd.',
        '.dpxxxbbbPbbxxd.',
        '.dpxEexxbPxxEed.',
        '.dpdxEEebPeEedd.',
        '.dPPdxxxbPxxdPd.',
        '.dbPdddPbxxddPd.',
        '..dPdxxxxxxxdd..',
        '..dPxPxPxPxPxd..',
        '..dpxxxxxxxxxd..',
        '...dxxxxxxxxxd..',
        '...dxPxPxPxPd...',
        '....dpPPPPpd....',
        '.....dddddd.....'],
    'ouch': [
        '...dddddddddd...',
        '..ddpPPPPPPpdd..',
        '.ddPPbbbPPbPPdd.',
        '.dpPbbbbbPbbbPd.',
        '.dpxxxbbbPbbxxd.',
        '.dpxxxxxbPxxxxd.',
        '.dpdxxffbPxffdd.',
        '.dPPdxxxbPxxdPd.',
        '.dbPdddPbxxddPd.',
        '..dbPdPPPxxPdd..',
        '..ddPdxxxxxxdd..',
        '...ddPxPxPxPdd..',
        '...ddxxxxxxxd...',
        '...ddxPxPxPxd...',
        '....dpPPPPpd....',
        '.....dddddd.....'],
    'shut': [
        '...dddddddddd...',
        '..ddpPPPPPPpdd..',
        '.ddPPbbbPPbPPdd.',
        '.dpPbbbbbPbbbPd.',
        '.dpxxxbbbPbbxxd.',
        '.dpxxxxxbPxxxxd.',
        '.dpdxxxxbPxxxdd.',
        '.dPPdxxxbPxxdPd.',
        '.dbPdddPbxxddPd.',
        '..dbPdPPPxxPdd..',
        '..ddPdxxxxxxdd..',
        '...ddPxPxPxPdd..',
        '...ddxPxPxPxd...',
        '....dpPPPPpd....',
        '.....dddddd.....']}
LAMP = [  # the first lamp off Pixelheim's gate: it has a house on it
    '.....QQQ.....',
    '....Q...Q....',
    '.....OgO.....',
    '....OYGgO....',
    '...OYGGggO...',
    '..OYGGGgggO..',
    '.OOOOOOOOOOO.',
    '..G1223221o..',
    '..G1233321o..',
    '..G2334332o..',
    '..G23OOO32o..',
    '..G2OOOOO2o..',
    '..G23O4O32o..',
    '..G12O4O21o..',
    '.OYGGGGgggoO.',
    '..OOOOOOOOO..']
LAMPS = {'dead': {'1': C('ink', 0), '2': C('ink', 1), '3': C('stone', 0), '4': C('stone', 1)},
         'cold': {'1': (C('soul', 0), C('soul', 1)), '2': (C('soul', 1), C('soul', 2)), '3': (C('soul', 2), C('soul', 3)), '4': (C('soul', 4), C('soul', 4))},
         'warm': {'1': (C('flame', 1), C('flame', 2)), '2': (C('flame', 2), C('flame', 3)), '3': (C('flame', 3), C('flame', 4)), '4': (C('flame', 4), C('flame', 4))}}
EMBLEM = [
    '.....Y.....',
    '....Y.G....',
    '...YGGgo...',
    '..YGGGggo..',
    '..OOOOOOO..',
    '..G..Y..o..',
    '..G.YYG.o..',
    '..G.YGg.o..',
    '..G..g..o..',
    '..OOOOOOO..',
    '...YGggo...',
    'G.........o',
    '.G..G.g..o.',
    '..GG...go..']


FULL_HAND = [  # what he has counted so far
    '.....YGg......',
    '...YGgoYGg....',
    '..YGgoGgoYGgo.',
    'pbGgooooooooBB',
    '.pBBbBbbBbPbbB',
    '..pPbPbbPbPbP.',
    '....pPPPPPp...']
def fire(size, seed=0, low=.6):
    """A flame `size` px across at its heart, its tongues leaning as they like: a map of '3' (its edge) to '5' (its heart)."""
    g, w, h = rng(seed), int(size * 2.2), int(size * 2.5)
    y, x = np.mgrid[0:h, 0:w]
    x, y = x - w / 2 + .5, h - size * low - y
    rows = np.zeros((h, w), int)
    tongues = [(k * size * .23 + g.uniform(-.5, .5), size * (1.45 - .33 * abs(k)) * g.uniform(.8, 1.12), .16 * k + g.uniform(-.12, .12)) for k in (-2, -1, 0, 1, 2)]
    for tone, k in ((3, 1.), (4, .74), (5, .5)):
        m = (x / size) ** 2 + ((y if low > .3 else y * 1.6) / size) ** 2 < (.62 * k) ** 2
        for at, tall, bend in tongues:
            t = np.clip(y / (tall * k), 0, 1)
            m |= (y >= 0) & (y < tall * k) & (np.abs(x - at * k - bend * y - np.sin(y * .5 + at) * .8) < size * .19 * k * (1 - t) ** .8 + .3)
        rows[m & (y > -size * low)] = tone
    return [''.join('.345'[max(0, t - 2)] for t in row) for row in rows]


COLD_FIRE = {'3': (C('soul', 1), C('soul', 2)), '4': (C('soul', 2), C('soul', 3)), '5': (C('soul', 3), C('soul', 4))}
MOTH = ['tt...tt', 'tut.tut', '.tu#ut.', '..t#t..', '..t.t..']
def hand(clay, at, aim, skin=BONE, spread=0., size=1.):
    """A bony hand shut on something that runs along `aim`; or open, its fingers along `aim`, `spread` 1."""
    at, aim = np.array(at, float), np.array(aim, float) / np.linalg.norm(aim)
    clay.ball(Joint(at), (3.3 * size,) * 3, skin)
    out = np.cross(aim, clay.view[2])
    out = out / max(1e-6, np.linalg.norm(out))
    for k in (-1.5, -.5, .5, 1.5):
        if spread:
            way = aim + out * k * .42 * spread
            root = at + aim * 2 * size + out * k * 1.7 * size
            clay.limb([root, root + way * 3.6 * size, root + way * 6.6 * size + clay.view[2]], (1.5, 1.4, 1), skin.like(group=None))
        else:
            root = at + aim * k * 2.1 * size + clay.view[2] * 2.2
            clay.limb([root - out * 2.4 * size, root + out * 2.4 * size], (1.4, 1.3), skin.like(group=None))


def king(clay, away, hip=(0, 0, 0), lean=.2, roll=0, twist=0, right=(10, 44, 30), left=(22, 36, -17), post=((8, 0, 34), (4, 89, 33)), arm=(0, 0, 1), lamp='dead', swing=0,
         nod=0, look=0, face='calm', puff=0, trail=(0, 0), phase=0, coins=(), sink=0, crown=None, beard=(0, 0), gather=1., palm='full', rake=.1, up=(0, 0), flare=0, feet=(), burns=(), sweep=None, moth=None):
    """`post`: its foot and its head; `arm`: which way the lantern hangs out from it; `trail`: how far the hem lags; `sink`: 0 he stands, 1 the robe lies empty;
    `crown`: where it goes once it has slipped, `rake` how it leans; `palm`: his left hand is 'full' of coins, shut on the 'post', or open that way; `up`: how high the elbows go;
    `flare`: how big a cold fire is about the lantern; `burns`: where more of it does; `sweep`: the path the lantern has just flown."""
    root = Joint((hip[0], 0, hip[2]))
    tall = 1 - .86 * sink
    hips = root.to(0, (33 + hip[1]) * tall, 0, roll=roll * .4)
    chest = hips.to(0, 17 * tall + puff, 0, pitch=-lean, yaw=twist, roll=roll * .6)
    wide = 1 + .22 * sink
    low = np.array((trail[0] + hip[0] * .35, 1.5, trail[1] + hip[2] * .35), float)
    bell(clay, chest(1, 3, 0), low + (2, 0, 0), (12, 15), (18 * wide * gather, 20 * wide * gather), GOWN, 7, .1, phase=phase, torn=.1)
    bell(clay, chest(-2, 8, 0), low + (-5, 0, 0), (14, 20), (27 * wide * gather, 28 * wide * gather), CAPE, 8, .12, 1.0, 2 * np.pi - 1.0, 1.15, phase + 1, .3)
    clay.ball(chest.to(-1, 7 * tall + 2 * sink, 0), (14.5, 7.5 * (1 - .4 * sink), 24), ERMINE)
    for side in (1, -1):
        clay.ball(chest.to(-1, 5.5 * tall, 17 * side), (9, 7 * tall, 9), ERMINE)
    if away:
        clay.face(chest(-22 - 5 * sink, -15 * tall, 0), EMBLEM, KEY, near=9)
    elif sink < .6:
        for a in np.linspace(-1.05, 1.05, 11):
            clay.ball(chest.to(14.5 * np.cos(a * .8), 3 - 8 * np.cos(a * 1.35) * tall, 16 * np.sin(a)), (1.7, 1.7, 1.7), BRASS)
    if sink < .55:
        for side, at, n in ((1, right, 0), (-1, left, 1)):
            shoulder, wrist = chest(0, 5, 19 * side), np.array(at, float) + (hip[0], 0, hip[2])
            elbow = np.array(mix(shoulder, wrist, .5)) + np.array((-4, -6 + up[n], 5 * side))
            clay.limb([shoulder, elbow, mix(elbow, wrist, .4)], (7.4, 7.4, 6.8), SLEEVE.like(group='sleeve%d' % n))
            clay.limb([mix(elbow, wrist, .3), mix(elbow, wrist, .42)], (7.4, 6.4), ERMINE.like(group='cuff%d' % n, rag=(1, 3)))
            clay.limb([mix(elbow, wrist, .4), wrist], (2.9, 2.4), BONE)
            if side > 0 or palm == 'post':
                hand(clay, wrist + clay.view[2] * 2, np.subtract(post[1], post[0]), size=1.25)
            elif palm == 'full':
                clay.face(wrist, FULL_HAND, KEY, near=9, mid=(6, 4), flip=away)
            else:
                hand(clay, wrist, palm, spread=1, size=1.25)
    if sink < .8:
        neck = chest.to(5 - 3 * sink, 9 * tall, 0)
        head = neck.to(8, 7, 0, pitch=lean - nod, yaw=look)
        clay.limb([neck(-2, 0, 0), head(-1, -4, 0)], (5, 5), BONE)
        clay.ball(head, (7.5, 9, 7.8), BONE)
        for side in (1, -1):
            clay.limb([head(-1, 3, 6.5 * side), head(-2, -7, 8.6 * side), head(-2 + beard[0] * .5, -19, 8 * side)], (2.6, 2.6, .7), BEARD.like(group='hair%d' % side))
        clay.limb([head(-5, 4, 0), head(-7, -6, 0), head(-9 + beard[0] * .5, -19, 0)], (6, 6.6, 3), BEARD.like(group='hair'))
        if not away:
            for s, long, r in ((0, 1, 3.4), (3.4, .66, 2.4), (-3.2, .78, 2.5)):  # what is left of a beard
                clay.limb([head(6, -8, s), head(8, -14, s * 1.2), head(8 + beard[0], -14 - 10 * long, s + beard[1]), head(6 + beard[0] * 1.8, -14 - 20 * long, s * .8 + beard[1] * 2)], (r, r + .4, r * .7, .5), BEARD)
            clay.face(head(8, -1.5, 0), KING_FACE[face], KEY, near=7)
        if crown is None:
            clay.face(head(-1 if away else 1, 11, 0), tilted(CROWN_BACK if away else CROWN, rake if not away else -rake), KEY, near=12, mid=(15, 12))
    a, b = np.array(post[0], float), np.array(post[1], float)
    along = (b - a) / np.linalg.norm(b - a)
    out = np.array(arm, float)
    tip = b + out * 12
    clay.limb([a, b], (2, 1.8), POST)
    clay.limb([b - along * 1, b + along * 4.5 + out * 3, b + along * 5 + out * 8, tip], (1.8, 1.7, 1.6, 1.4), POST)
    clay.limb([b - along * 9, b + out * 6 + along * 3], (1.2, 1.2), POST)
    for k in (.05, .4, .72):
        clay.ball(Joint(mix(a, b, k)), (2.7, 2, 2.7), BRASS)
    if flare:
        rows = fire(flare, int(flare * 7 + swing))
        clay.face(tip, rows, COLD_FIRE, near=13, mid=(len(rows[0]) // 2 - round(swing), len(rows) - round(flare * .55) - 9))
    clay.lamp = [round(k) for k in clay.see(tip)[:2]] + [lamp]
    clay.lamp[1] += 10
    clay.face(tip, LAMP, dict(KEY, **LAMPS[lamp]), near=14, mid=(6 - round(swing), 0))
    if moth:
        clay.face(moth, MOTH, KEY, near=40)
    for n, p in enumerate(burns):
        rows = fire(11 - 2 * n, n + 3, .15)
        clay.face(p, rows, COLD_FIRE, near=6, mid=(len(rows[0]) // 2, len(rows) - 2))
    if sweep is not None:
        surface(clay, sweep, TRAIL, np.linspace(0, 1, sweep.shape[1])[None])
    for f, k in feet:
        clay.ball(Joint((f + hip[0], 2.2, 7 * k)), (5, 2.6, 3.6), BONE)
    if crown is not None:
        clay.face(crown, tilted(CROWN_BACK if away else CROWN, rake), KEY, near=30, mid=(15, 11))
    for f, u, s in coins:
        clay.face((f, u, s), ['.GG.', 'YGgo', 'Ggoo', '.oO.'], KEY, near=30)


def swing_of(a, b, by=(0, 0, 0), wide=(5, 17), n=(50, 260)):
    """The sheet the lantern sweeps, flying from `a` to `b` round the point `by`: thin where it began, `wide` where it is."""
    a, b, by = (np.asarray(p, float) for p in (a, b, by))
    t = np.linspace(0, 1, n[1])[None, :, None]
    ra, rb = np.linalg.norm(a - by), np.linalg.norm(b - by)
    way = (a - by) / ra * (1 - t) + (b - by) / rb * t
    way = way / np.linalg.norm(way, axis=-1, keepdims=True)
    k = np.linspace(-.5, .5, n[0])[:, None, None]
    return by + way * (ra + (rb - ra) * t - wide[0] + k * wide[1] * t ** .8)


def king_pose(anim, i, away):
    o, dip = (1, 10) if away else (-1, 0)  # the side of the screen he goes to; what is far away stands higher on it
    if anim == 'idle':  # he counts, he loses count, he begins again
        b = (0, -1, -1.6, -.8)[i]
        return dict(hip=(0, b * .6, 0), puff=(0, -.4, -.8, -.3)[i], swing=(0, 1, 0, -1)[i], beard=((0, .6, 1, .5)[i], 0), nod=(0, .03, .05, 0)[i], phase=(0, .1, .2, .1)[i],
                    coins=[(27, (48, 53, 58, 52)[i], -17)] if i else [])
    if anim == 'walk':  # the lamp-post goes first, then all of him comes after it
        go = i / 6 * 2 * np.pi
        c, up = np.cos(go), max(0, np.sin(go + np.pi)) * 7
        b = (-2.2, 0, 1.2, -2.6, 0, 1.2)[i]
        return dict(hip=(0, b, (1.6, 1, 0, -1.6, -1, 0)[i]), roll=(.07, .04, 0, -.07, -.04, 0)[i], twist=-c * .12, lean=(.26, .22, .2, .26, .22, .2)[i],
                    right=(9 + 7 * c, 45 + up * .5, 30), post=((9 + 9 * c, up, 34), (3 + 5 * c, 89 + up * .9, 33)), swing=(-1.5, 0, 1.5, 2, 0, -1.5)[i],
                    left=(21 - 3 * c, 36 + b, -17), beard=((1.5, .5, -.5, 1.5, .5, -.5)[i], (1, .5, 0, -1, -.5, 0)[i]), trail=((-5, -3, -4, -5, -3, -4)[i], 0), phase=go * .35,
                    feet=((16 + 5 * c, 1),) if c > 0 else ((16 - 5 * c, -1),), nod=(.05, 0, -.04, .05, 0, -.04)[i], rake=(.12, .1, .06, .02, .04, .1)[i])
    if anim == 'windup':  # the whole post goes up behind him, and the dead lantern burns cold
        return [dict(hip=(-3, -7, 3), lean=.42, twist=.2 * -o, right=(4, 38, 30), left=(13, 36, 8), palm='post', post=((22, 30, -20 * -o), (-24, 48, 50 * -o)), arm=(-.2, .3, -.6 * o), face='calm', nod=.15, gather=1.03),
                dict(hip=(-4, 2, 0), lean=-.05, right=(-8, 84, 14 * -o), left=(-2, 76, 0), palm='post', post=((4, 70, 14 * o), (-15, 100 - dip, -39 * o)), arm=(0, 0, -.7 * o), up=(9, 9), lamp='cold', flare=15, face='roar',
                     swing=-2 * o, trail=(3, 0), beard=(3, 0), gather=1.05, nod=.1),
                dict(hip=(-5, 4, 0), lean=-.14, right=(-10, 87, 14 * -o), left=(-4, 79, 0), palm='post', post=((4, 71, 14 * o), (-16, 102 - dip, -38 * o)), arm=(0, 0, -.7 * o), up=(10, 10), lamp='cold', flare=18, face='roar',
                     swing=-3 * o, trail=(5, 0), beard=(4, 0), gather=1.08, nod=.14, coins=[(4, 6, 30 * o), (10, 4, 22 * o)])][i]
    if anim == 'attack':
        top, hit = (-16, 102 - dip, -40 * o), (36, 19, 28 * o)
        return [dict(hip=(3, 1, 0), lean=.25, right=(16, 66, 8 * -o), left=(20, 60, 6 * o), palm='post', post=((6, 58, -10 * o), (38, 84 - dip, 30 * o)), arm=(.5, 0, .5 * o), up=(4, 4), lamp='cold', flare=17, face='roar',
                     sweep=swing_of(top, (44, 78 - 2.2 * dip, 34 * o), (0, 58, 0)), trail=(-3, 0), beard=(-3, 0), gather=1.04),
                dict(hip=(8, -9, 0), lean=.72, right=(18, 34, 6 * -o), left=(24, 28, 8 * o), palm='post', post=((4, 38, -12 * o), hit), arm=(.4, .1, .4 * o), lamp='cold', flare=17, face='roar', nod=.35,
                     sweep=swing_of((36, 92 - dip, 28 * o), (46, 14, 36 * o), (6, 40, 0)), trail=(-9, 0), beard=(6, 0), gather=1.1, burns=((40, 3, 14 * o), (22, 3, 40 * o)),
                     coins=[(30, 40, 34 * o), (44, 34, 14 * o), (20, 52, 30 * o)]),
                dict(hip=(8, -11, 0), lean=.78, right=(18, 32, 6 * -o), left=(24, 27, 8 * o), palm='post', post=((4, 36, -12 * o), (38, 15, 30 * o)), arm=(.4, .1, .4 * o), lamp='cold', face='calm', nod=.4,
                     trail=(-7, 0), beard=(3, 0), gather=1.08, coins=[(32, 26, 40 * o), (48, 14, 12 * o), (22, 30, 38 * o)]),
                dict(hip=(4, -5, 0), lean=.5, right=(14, 40, 10 * -o), left=(20, 35, 2 * o), palm='post', post=((8, 24, -14 * o), (24, 56, 38 * o)), arm=(.3, .1, .6 * o), lamp='dead', face='calm', nod=.2,
                     trail=(-3, 0), beard=(1, 0), gather=1.04, coins=[(34, 1, 42 * o), (46, 1, 10 * o)])][i]
    if anim == 'hurt':
        return dict(hip=(-5, -2, 2), lean=-.16, roll=.08, twist=.12, nod=.12, face='ouch', rake=.34, beard=(4, 3), trail=(4, 0), right=(6, 48, 32), post=((14, 0, 34), (-2, 88, 38)), swing=-3, left=(20, 50, -26), palm=(.3, 1, -.4),
                    coins=[(28, 56, -20), (30, 66, -26), (24, 62, -32)])
    if anim == 'roar':  # "Thieves. Every one of you."
        return [dict(hip=(0, -8, 0), lean=.5, nod=-.1, face='calm', left=(18, 34, -10), palm=(.6, -.3, .4), gather=.96, beard=(1, 0), post=((8, 0, 32), (8, 84, 33)), right=(12, 38, 29)),
                dict(hip=(-2, 4, 0), lean=-.16, nod=.22, face='roar', lamp='cold', flare=15, right=(0, 74, 36), post=((6, 30, 38), (-6, 104, 34)), arm=(.3, 0, .8), left=(6, 72, -38), palm=(.1, 1, -.5), up=(4, 4), gather=1.12,
                     beard=(5, 2), swing=2, trail=(3, 0), rake=.02, coins=[(20, 66, -40), (12, 88, -44), (24, 84, -28), (30, 58, -52)]),
                dict(hip=(-2, 5, 0), lean=-.2, nod=.26, face='roar', lamp='cold', flare=17, right=(0, 76, 37), post=((5, 32, 39), (-7, 104, 35)), arm=(.3, 0, .8), left=(6, 74, -39), palm=(.05, 1, -.6), up=(5, 5), gather=1.14,
                     beard=(6, -2), swing=-2, trail=(5, 0), rake=.05, phase=.5, coins=[(22, 48, -46), (12, 80, -52), (26, 72, -24), (34, 40, -58)])][i]
    stand = dict(post=((6, 0, 34), (4, 89, 34)), right=(8, 40, 31))  # he plants the lamp first; then he lets go
    return [dict(stand, hip=(-3, -4, 1), lean=.1, face='ouch', rake=.3, nod=.05, beard=(3, 2), left=(12, 42, -4), palm=(.2, .3, 1), swing=3),
            dict(stand, hip=(1, -14, 2), lean=.36, face='ouch', rake=.24, nod=-.05, right=(9, 44, 30), left=(16, 42, 20), palm='post', gather=1.06, swing=-3),
            dict(stand, sink=.3, hip=(2, -4, 3), lean=.32, face='shut', rake=.2, nod=.1, right=(8, 40, 29), left=(16, 20, -12), palm=(.6, -.4, 0), gather=1.08, swing=2),
            dict(stand, sink=.66, hip=(1, 0, 2), lean=.25, face='shut', crown=(9, 38, 1), rake=.16, nod=.05, gather=1.1, swing=-1),
            dict(stand, sink=.93, hip=(0, 0, 0), lean=.06, crown=(5, 22, 0), rake=.12, gather=1.1),
            dict(stand, sink=.97, hip=(0, 0, 0), lean=.06, crown=(5, 20, 0), rake=.14, gather=1.12, lamp='warm', moth=(6, 78, 24 if not away else 22))][i]


# ---- dragons: Fafnyr, and Rimefang ---------------------------------------------------------------------------------------------------------------
def plated(every=4.4):
    """Belly plates, each lit on its upper lip. `clay.blaze`: how far up them the fire in him has climbed, in pixels; what burns shines at night."""
    def over(clay, cel, m, v):
        k = np.mod(clay.ly, every)
        cel.shade(m & (k < 1.1), -1)
        cel.shade(m & (k > every - 1.4) & (v > .1), 1)
        hot = m & (clay.ly < clay.blaze)
        if hot.any():
            heart = np.abs(clay.lx) < 3.4
            tone = 2 + heart.astype(int) + (heart & (k > 1.6)) - (k < 1.1)
            cel.fill(hot, 'flame', tone)
            cel.glow = np.where(hot, C('flame', 0) + np.clip(tone + 1, 0, 4), cel.glow)
    return over


def ringed(clay, cel, m, v):
    """A horn grows a ring a year."""
    cel.shade(m & (np.mod(clay.ly, 4) < 1) & (v < .75), -1)


HIDE = Skin('oxblood', 1, (-.26, .2, .64, .94), grain=scales(6, 5, .16), group='hide')
WYRM = {
    'fafnyr': dict(hide=HIDE, limb=HIDE.like(group=None), plate=Skin('slag', 0, (-.3, .1, .5, .85), over=plated(), group='plate'), horn=Skin('slag', 1, (-.3, .15, .6, .92), over=ringed),
                   claw=Skin('ivory', 0, (-.3, .2, .75)), skin=Skin('membrane', 1, (-.15, .3, .72, 2)), bone=HIDE.like(grain=None, group=None), spike=Skin('oxblood', 0, (-.1, .35, .75, 2)), tip=Skin('slag', 0, (-.1, .4, .8, 2)))}
EYES = {  # small, and a long way under the brow
    'open': ['ddd....', '.ddddd.', '..kyYdd', '...kk..'],
    'wide': ['ddd....', '.dddddd', '..kyYkd', '..kkkk.'],
    'half': ['.......', '.ddddd.', '..kyydd', '...kk..'],
    'shut': ['.......', '.ddddd.', '..ddddd', '...kk..'],
    'asleep': ['.......', '.hhhhh.', 'khhhhk.', '.kkkk..'],
    'ouch': ['.dd....', '..ddd..', '...kkdd', '..ddd..']}
EYE_KEY = {'d': C('oxblood', 0), 'h': C('oxblood', 2), 'k': INK, 'y': (C('flame', 2), C('flame', 2)), 'Y': (C('flame', 4), C('flame', 4))}


def between(a, b, k):
    """A wing's pose on its way to another."""
    return [tuple(np.array(p) * (1 - k) + np.array(q) * k) for p, q in zip(a, b)]


# a wing: its elbow, its wrist, the tips of its four fingers, from the shoulder: forward, up, out
FOLDED = [(-10, 15, 6), (1, 37, 11), (-37, 41, 9), (-49, 28, 11), (-47, 12, 14), (-32, 0, 14)]
HALF = [(-10, 17, 9), (-5, 42, 17), (-40, 54, 19), (-54, 36, 21), (-50, 16, 21), (-34, 1, 17)]
BACK = [(-9, 19, 13), (-13, 46, 22), (-36, 66, 26), (-58, 46, 28), (-58, 24, 27), (-40, 6, 20)]
FORE = [(0, 20, 12), (7, 46, 20), (30, 62, 28), (44, 42, 34), (38, 20, 32), (20, 4, 22)]
OUT = [(-3, 14, 13), (4, 27, 30), (27, 31, 46), (40, 15, 50), (34, -3, 44), (15, -12, 28)]
TUCKED = [(-8, 8, 8), (4, 12, 14), (-26, 12, 13), (-38, 4, 14), (-37, -5, 14), (-26, -9, 13)]
DRAPED = [(-8, 6, 10), (0, 10, 20), (-30, -6, 30), (-38, -14, 30), (-34, -18, 26), (-22, -18, 20)]


def wing(clay, j, k, pose, st, torn=()):
    """`j`: its shoulder; `k`: 1 the right one, -1 the left; its skin hangs between its fingers and sags; `torn`: the panes that have a hole."""
    at = lambda p: j(p[0], p[1], p[2] * k)
    elbow, wrist, *tips = [at(p) for p in pose]
    root = j(-14, -4, 3 * k)
    ends = tips + [root]
    t, u = np.linspace(0, 1, 90)[:, None, None], np.linspace(0, 1, 70)[None, :, None]
    for n in range(4):
        a, b = ends[n], ends[n + 1]
        origin = wrist if n < 3 else elbow * .5 + wrist * .5
        p0, p1 = wrist + (a - wrist) * t, origin + (b - origin) * t
        sag = 1 - .2 * np.sin(np.pi * u) * t
        mid = wrist * (1 - u) + origin * u
        p = mid + ((p0 * (1 - u) + p1 * u) - mid) * sag
        p = p + j.r @ np.array((-1.5, -2, 3. * k)) * np.sin(np.pi * u) * t
        if n in torn:
            y, x = t[..., 0], u[..., 0]
            hole = ((x - .5) / .27) ** 2 + ((y - .7) / .12) ** 2 < 1
            edge = (y > .9) & (np.abs(x - .45) < (y - .9) * 1.6)
            p = np.where((hole | edge)[..., None], np.nan, p)
        surface(clay, p, st['skin'].like(group='wing%d%d' % (k, n), base=st['skin'].base - (n % 2 == 1)), u[..., 0] * 10, t[..., 0] * 40)
    for tip in tips:
        clay.limb([wrist, (wrist + tip) * .5 + j.r @ np.array((0, 2.5, 1 * k)), tip], (1.7, 1.4, .7), st['bone'])
    clay.limb([j(0, 0, 0), elbow, wrist], (4.6, 3.6, 2.6), st['bone'])
    clay.limb([wrist, wrist + j.r @ np.array((3, 5, 1 * k))], (1.9, .6), st['claw'])


def dragon_head(clay, h, st, jaw=0., eye='open', breath=0.):
    """His old head: a long snout, a heavy brow, horns swept back, barbs on his chin."""
    hide, bone = st['hide'].like(group='head'), st['bone'].like(group='head')
    clay.ball(h.to(-1, 0, 0), (10, 8.4, 8.6), hide)
    clay.limb([h(2, .5, 0), h(14, -.6, 0), h(26, -2.6, 0)], (7.8, 6.1, 4.9), hide)
    clay.ball(h.to(26.5, -.6, 0), (4.6, 4.2, 5.4), bone)
    clay.ball(h.to(-3, -4, 0), (8, 7, 9), hide)
    j = h.to(-1, -6, 0, pitch=-jaw)
    clay.limb([j(0, 0, 0), j(11, -2.4, 0), j(23, -1.8, 0)], (5.2, 4.4, 3), st['hide'].like(group='jaw'))
    if jaw > .2:
        inside = Skin('flame', 2, (-.2, .4), group='mouth', over=burning) if breath else Skin('red', 0, (.2, .9), group='mouth')
        clay.limb([h(2, -4.5, 0), h(11, -5.4 - jaw * 2.4, 0), h(20, -5.6 - jaw * 5, 0)], (4.6, 4.2 + jaw * 2.4, 2.4 + jaw * 2.6), inside)
        clay.limb([j(8, 2, 0), j(15, 3.4, 0), j(22, 4.4, 0)], (2.3, 2.1, 1.3), Skin('red', 2, (.3,)))
    for side in (1, -1):
        clay.limb([h(-3, 5, 5.4 * side), h(5, 7.6, 5.4 * side), h(12, 5.4, 4.4 * side)], (2.6, 2.5, 1.4), bone.like(group='brow%d' % side))
        clay.limb([h(-3, 7, 4.6 * side), h(-12, 12, 8 * side), h(-23, 18, 10.5 * side), h(-29, 28, 10 * side), h(-27, 36, 9 * side)], (4.2, 3.8, 3, 1.8, .6), st['horn'])
        for n, (f, u) in enumerate(((-19, 1), (-18, -7), (-13, -13))):
            clay.limb([h(-7, u * .5 - 1, 7.4 * side), h(f, u, 11 * side)], (2.6, .5), st['spike'])
        for n, f in enumerate((10, 15, 20, 24.5) if jaw > .2 else (22,)):
            clay.limb([h(f, -5 + f * .02, 4.2 * side), h(f + .3, -9.4 + 1.6 * (n % 2), 4.5 * side)], (1.25, .5), st['claw'])
        for f in (13, 18):
            if jaw > .2:
                clay.limb([j(f, 1.4, 3.4 * side), j(f, 5.2, 3.7 * side)], (1.2, .5), st['claw'])
    for f in (4, 9, 14):
        clay.limb([j(f, -5.6, 0), j(f - 3.5, -11, 0)], (1.5, .5), st['claw'])
    clay.face(h(8, 1.8, 8), EYES[eye], EYE_KEY, near=6)
    clay.face(h(28, .6, 4.4), ['.kk', 'kk.'], KEY, near=5)
    return h(29, -7 - 2.4 * jaw, 0)


def burning(clay, cel, m, v):
    tone = 2 + (v > -.1) + (v > .45)
    cel.fill(m, 'flame', tone)
    cel.glow = np.where(m, C('flame', 0) + np.clip(tone + 1, 0, 4), cel.glow)


STAND = ((8, 6, 0), (18, 20, 0), (28, 36, 0), (38, 44, 0))


LINKS = [['.II.', 'IjjI', 'Ij.I', 'Ii.j', 'jj.J', '.JJ.'], ['.I.', 'Iij', 'IiJ', 'IiJ', '.J.']]
IRON = {'I': C('iron', 3), 'i': C('iron', 2), 'j': C('iron', 1), 'J': C('iron', 0)}


def chain(clay, at, links=4, sway=0., lies=False):
    """What is left of it: each link hangs from the last, or `lies` beside it on the ground."""
    y = 0
    for n in range(links):
        rows = LINKS[n % 2]
        if lies:
            clay.face(at, [''.join(k) for k in zip(*rows)], IRON, near=30 + n % 2, mid=(y + 4, 2 - n % 3))
        else:
            clay.face(at, rows, IRON, near=5 + n % 2, mid=(2 - round(sway * n), -y))
        y += len(rows) - 2


def dragon(clay, away, st='fafnyr', low=0, pitch=0, roll=0, side=0, fwd=0, puff=0, neck=STAND, nod=0, look=0, jaw=0., eye='open', wings=(FOLDED, FOLDED), tail=((0, 0), (0, 0)), feet=((0, 0),) * 4,
           blaze=0, breath=None, coins=(), sway=0., flat=0, free=False, curl=0.):
    """`feet`: right fore, left fore, right hind, left hind: how far on and how high. `wings`: the one that spreads behind him, the one before him. `tail`: how far its middle and its end swing (side, up).
    `blaze`: how high the fire has climbed in him; `breath`: how long a flame he blows, and which way; `flat`: 1 he lies down; `curl`: 1 his tail comes round before him, a cat's; `free`: the collar is off him."""
    st = WYRM[st]
    clay.blaze = blaze
    trunk = Joint((fwd, 33 + low, side)).to(0, 0, 0, pitch=pitch, roll=roll)
    hip = Joint((fwd * .6 - 20, 28 + low * .8, side))
    chest = trunk.to(9, 1, 0)
    clay.ball(chest, (17 + puff, 15.5 + puff * .6, 13.5 + puff), st['hide'])
    clay.ball(trunk.to(-7, -1, 0), (17, 13, 12.5), st['hide'])
    clay.ball(hip, (14.5, 13, 12), st['hide'])
    for k in (1, -1):  # the bones of him, under the hide
        clay.limb([chest(-8, 13, 7 * k), chest(2, 5, 13 * k)], (4.6, 3.6), st['hide'])
        clay.limb([hip(-6, 10, 6 * k), hip(6, 8, 9 * k)], (4, 3.2), st['hide'])
    # the neck, its plates before it, the collar about it
    pts = [chest(*neck[0])] + [chest.at + np.array(p, float) for p in neck[1:]]
    clay.limb([chest(-2, 2, 0)] + pts, (13, 12, 9.4, 7.8, 7), st['hide'])
    way = [np.subtract(pts[n + 1], pts[n]) for n in range(3)]
    under = [np.array((w[1], -w[0], 0)) / max(1e-6, np.hypot(w[0], w[1])) for w in way]
    clay.limb([trunk(-22, -8, 0), trunk(-6, -11, 0), chest(8, -9.5, 0), chest(13.5, -1, 0) + under[0] * 1.5, pts[1] + under[0] * 4.2, pts[2] + under[1] * 3.4, pts[3] + under[2] * 2.6],
              (6, 8, 9.5 + puff, 8.6 + puff * .5, 6.8, 5.7, 5), st['plate'])
    c, up = mix(pts[0], pts[1], .72), way[0] / np.linalg.norm(way[0])
    fore = np.cross(up, (0, 0, 1))
    ring = [c + (fore * np.cos(a) + np.array((0, 0, 1)) * np.sin(a)) * 11.6 for a in np.linspace(0, 2 * np.pi, 15)]
    if not free:
        clay.limb(ring, [2.5] * 15, Skin('iron', 0, (-.1, .3, .7, .95), group='collar'))
        for a in (.4, 1.3, 2.2, 3.4, 4.4, 5.6):
            clay.ball(Joint(c + (fore * np.cos(a) + np.array((0, 0, 1)) * np.sin(a)) * 13.6), (1.5, 1.5, 1.5), Skin('iron', 2, (.3,)))
    if free:
        pass
    elif flat > .5:
        chain(clay, (c[0], 3, c[2] + (13 if away else 9)), 5, lies=True)
    else:
        chain(clay, c + (fore * .8 + np.array((0, 0, .6))) * 13.4, 4, sway)
    # his back's spikes, the tail
    ground = 4.5
    t0, t1 = tail
    spine = [hip(-6, 2, 0), hip(-20, -4 + t0[1], t0[0] * .5), hip(-34, -12 + t0[1], t0[0]), hip(-46, -14 + t1[1] * .6, t0[0] * .4 + t1[0] * .7), hip(-54, -10 + t1[1], t1[0])]
    spine = [np.array((p[0], max(p[1], ground + .8 * (4 - n)), p[2])) for n, p in enumerate(spine)]
    if curl:
        round_ = [hip.at + p for p in ((-8, 0, 4), (-20, -8, 16), (-12, -11, 32), (8, -12, 40), (28, -12, 38))]
        spine = [np.array(mix(p, np.array((q[0], max(q[1], ground + .8 * (4 - n)), q[2])), curl)) for n, (p, q) in enumerate(zip(spine, round_))]
    clay.limb(spine, (10.5, 7.4, 5, 3.3, 2), st['hide'])
    a, b = spine[-1], spine[-1] - spine[-2]
    b = b / np.linalg.norm(b)
    flat_ = np.cross(b, clay.view[2])
    flat_ = flat_ / np.linalg.norm(flat_)
    clay.sheet([a + b * 14, a + b * 3 + flat_ * 3.4, a - b * 2, a + b * 3 - flat_ * 3.4], st['tip'])
    back = [chest.at + np.array(neck[2], float) + (-6, 3, 0), pts[1] + (-7, 5, 0), mix(pts[0], pts[1], .4) + np.array((-9, 9, 0)), chest(-2, 14.5, 0), trunk(-6, 12, 0), mix(trunk(-14, 11, 0), hip(-2, 12, 0), .6), hip(-10, 9, 0), spine[1] + (0, 6.5, 0), mix(spine[1], spine[2], .6) + np.array((0, 5.4, 0)), spine[2] + (-4, 4, 0)]
    for n, p in enumerate(back):
        big = (3, 3.4, 3.8, 4.2, 4.4, 4.2, 3.8, 3.2, 2.6, 2)[n]
        clay.limb([p, np.array(p) + (-big * .9, big * 1.7, 0)], (big * .75, .5), st['spike'])
    # legs
    for n, (f, u) in enumerate(feet):
        k, front = 1 if n % 2 == 0 else -1, n < 2
        top = chest(4, -5, 10 * k) if front else hip(-1, -2, 9 * k)
        foot = np.array(((15 if front else -17) + f, 3.4 + u, side * .5 + (12.5 if front else 12) * k), float) + (0, 0, 5 * k * flat)
        knee = np.array(mix(top, foot, .52)) + ((-4, 1, 2.5 * k) if front else (6, 2, 3 * k)) + np.array((0, 6 * flat, 5 * k * flat))
        heel = foot + ((-2, 5, 0) if front else (-5, 6, 0))
        clay.limb([top, knee, heel, foot], (8.6, 6.6, 4.6, 4.4) if front else (10.4, 8, 4.8, 4.2), st['limb'].like(group='leg%d' % n))
        for t in (-1, 0, 1):
            toe = foot + np.array((4.5, -.6, 3 * t))
            clay.ball(Joint(toe), (3.6, 2.6, 1.9), st['limb'].like(group='foot%d' % n, grain=None))
            clay.limb([toe + (2.4, 0, .3 * t), toe + (6, -1.8, .8 * t)], (1.5, .5), st['claw'])
    b = 1 if not away else -1  # the wing that goes behind him on the screen
    wing(clay, trunk.to(6, 11, 8 * b), b, wings[0], st, (1,))
    wing(clay, trunk.to(6, 11, -8 * b), -b, wings[1], st, (2,))
    for f, u, s in ((-14, 5, 1), (-19, -3, 1), (-8, 1, 1), (-24, 3, 1), (-3, -5, 1)):  # a hundred years on a heap of gold: some of it stuck
        q = trunk(f, u, 13 * s) if f > -12 else hip(f + 20, u, 12.5 * s)
        clay.face(q, ['.QQ.', 'QYGQ', 'QGoQ', '.QQ.'], KEY, near=2)
    h = Joint(pts[3], turned(yaw=look, pitch=-nod)).to(3, 2, 0)
    mouth = dragon_head(clay, h, st, jaw, eye, breath)
    if breath:
        long, aim = breath
        aim = np.array(aim, float) / np.linalg.norm(aim)
        jet(clay, mouth - aim * 6, aim, long)
    for p in coins:
        clay.face(p, ['.GG.', 'YGgo', 'Ggoo', '.oO.'], KEY, near=30)


def jet(clay, at, aim, long, ramp='flame', wide=13):
    """What one of them breathes: it opens as it goes, and ends in tongues."""
    x, y, _ = clay.see(at)
    a = clay.view @ aim
    a = np.array((a[0], -a[1])) / max(1e-6, np.hypot(a[0], a[1]))
    u, v = (clay.x - x) * a[0] + (clay.y - y) * a[1], -(clay.x - x) * a[1] + (clay.y - y) * a[0]
    t = np.clip(u / long, 0, 1)
    wave = np.sin(u * .42 + long) * 1.6 * t + np.sin(v * .9 + long * .7) * 3
    for tone, k in ((1, 1.), (2, .8), (3, .56), (4, .3)):
        broad = (2 + wide * t ** .8) * k
        m = (u > 0) & (np.abs(v + wave * .3) < broad) & (u + wave * 1.6 < long * (.5 + .5 * k) - (np.abs(v) / np.maximum(1, broad)) ** 2 * 9)
        m &= sum(np.roll(m, d, ax).astype(int) for d in (1, -1) for ax in (0, 1)) > 1
        clay.hand, clay.shine = np.where(m, C(ramp, tone - 1 if tone < 4 else 4), clay.hand), np.where(m, C(ramp, tone), clay.shine)
        clay.z = np.where(m, 400, clay.z)
        clay.part = np.where(m & (clay.part < 0), 0, clay.part)


def fafnyr_pose(anim, i, away):
    o, near = (1, OUT) if away else (-1, FORE)  # what lies to the right on the screen, seen from him; the wing on that side
    if anim == 'idle':
        b = (0, .6, 1, .5)[i]
        return dict(puff=b, low=-.6 * b, neck=((8, 6, 0), (20, 20, 0), (28, 35 + b, 0), (36, 42 + 1.6 * b, 0)), nod=.1, look=.12 * o, eye=('half', 'open', 'open', 'half')[i], sway=(0, .4, 0, -.4)[i],
                    tail=((0, 0), ((0, 3, 5, 3)[i], (0, 2, 4, 1)[i])), wings=[between(FOLDED, HALF, .15 * b)] * 2)
    if anim == 'walk':  # each foot lands with all of him on it
        step = lambda n: tread(i + n, 0, 0)[:2]
        b = (0, -2.6, .8)[i % 3]
        return dict(low=b, pitch=(.03, 0, -.03, -.03, 0, .03)[i], roll=(.05, .06, .02, -.05, -.06, -.02)[i], side=(1, 1.4, .5, -1, -1.4, -.5)[i], feet=(step(0), step(3), step(3.45), step(.45)),
                    neck=((8, 6, 0), (21, 17, 0), (32, 28 - b, 0), (42, 34 - b * 1.4, 0)), nod=(.16, .22, .12)[i % 3], look=.1 * o, sway=(.6, 0, -.5)[i % 3], eye='open',
                    tail=(((3, 2, 0, -3, -2, 0)[i], 0), ((-6, -2, 4, 6, 2, -4)[i], 2)), wings=[between(FOLDED, HALF, (.1, .3, .15)[i % 3])] * 2)
    if anim == 'windup':  # he draws back, his wings go up, and the fire climbs his throat
        return [dict(low=-4, pitch=.04, neck=((8, 5, 0), (19, 15, 0), (24, 28, 0), (33, 32, 0)), nod=.35, look=.2 * o, blaze=22, puff=1, eye='wide', wings=(HALF, HALF), tail=((4, 0), (8, 6))),
                dict(low=2, pitch=.2, fwd=-5, neck=((7, 7, 0), (13, 24, 0), (13, 39, 0), (22, 46, 0)), nod=.1, look=.25 * o, jaw=.25, blaze=52, puff=2, eye='wide', wings=(between(HALF, BACK, .8), between(HALF, near, .8)), tail=((-4, 0), (-8, 8)), sway=.6, feet=((0, 1), (0, 1), (0, 0), (0, 0))),
                dict(low=1 if away else 3, pitch=.26, fwd=-7, neck=((6, 8, 0), (11, 26, 0), (9, 42, 0), (18, 49, 0)), nod=.02, look=.3 * o, jaw=.5, blaze=99, puff=2.6, eye='wide', wings=(BACK, near), tail=((-6, 0), (-10, 12)), sway=.8, feet=((1, 2), (1, 2), (0, 0), (0, 0)))][i]
    if anim == 'attack':
        out = ((9, 4, 0), (24, 13, 4 * o), (33, 19, 9 * o), (40, 18, 14 * o))
        aim = (1, -.3, .75 * o)
        return [dict(low=-1, pitch=.02, fwd=-6, neck=((9, 6, 0), (21, 20, 3 * o), (27, 31, 6 * o), (35, 34, 9 * o)), nod=.35, look=.4 * o, jaw=.7, blaze=99, breath=(18, aim), puff=1, eye='wide', wings=(between(BACK, HALF, .4), between(near, HALF, .5)), tail=((0, 0), (0, 10)), sway=-.8),
                dict(low=-6, pitch=-.08, fwd=-17, neck=out, nod=.22, look=.6 * o, jaw=.85, blaze=99, breath=(33, aim), eye='wide', wings=(HALF, HALF), tail=((0, 2), (0, 16)), sway=-1.2),
                dict(low=-6, pitch=-.08, fwd=-18, neck=out, nod=.18, look=.6 * o, jaw=.85, blaze=99, breath=(36, aim), eye='wide', wings=(between(HALF, BACK, .25), between(HALF, near, .2)), tail=((0, 2), (4, 14)), sway=-.6),
                dict(low=-3, fwd=-5, neck=((8, 5, 0), (22, 14, 2 * o), (31, 23, 4 * o), (40, 25, 7 * o)), nod=.3, look=.3 * o, jaw=.3, blaze=30, eye='open', wings=(HALF, HALF), tail=((0, 0), (4, 6)))][i]
    if anim == 'hurt':
        return dict(low=-2, pitch=.1, fwd=-5, roll=.06, neck=((7, 7, 0), (14, 22, 0), (16, 37, 0), (25, 43, 0)), nod=-.15, look=.3 * o, jaw=.3, eye='ouch', wings=(between(FOLDED, BACK, .35), between(FOLDED, near, .35)), tail=((5, 0), (10, 8)), sway=1.2)
    if anim == 'roar':
        return [dict(low=-6, neck=((9, 4, 0), (22, 12, 0), (30, 22, 0), (38, 24, 0)), nod=.5, eye='shut', wings=(between(FOLDED, HALF, .7),) * 2, tail=((3, 0), (6, 2)), puff=1),
                dict(low=1, pitch=.12, fwd=-6, neck=((8, 8, 0), (15, 26, 0), (18, 41, 0), (26, 48, 0)), nod=-.42, look=.3 * o, jaw=.75, eye='wide', puff=1.5, wings=(between(HALF, BACK, .9), between(HALF, near, .9)), tail=((-4, 0), (-8, 12)), sway=1),
                dict(low=2, pitch=.14, fwd=-7, neck=((8, 8, 0), (14, 27, 0), (16, 42, 0), (24, 50, 0)), nod=-.5, look=.3 * o, jaw=.85, eye='wide', puff=1.8, wings=(between(HALF, BACK, 1.1), between(HALF, near, 1.05)), tail=((-5, 0), (-10, 15)), sway=-1)][i]
    down = [dict(low=-3, pitch=.05, roll=.05, fwd=-3, neck=((8, 6, 0), (18, 20, 0), (25, 32, 0), (34, 36, 0)), nod=.1, look=.2 * o, jaw=.4, eye='ouch', wings=(HALF, HALF), tail=((4, 0), (8, 4)), sway=1),
            dict(low=-9, pitch=-.14, neck=((9, 3, 0), (24, 9, 3 * o), (34, 14, 8 * o), (42, 14, 14 * o)), nod=.3, look=.4 * o, eye='half', wings=(between(FOLDED, HALF, .5),) * 2, tail=((2, 0), (4, 0)), feet=((5, 0), (3, 0), (0, 0), (0, 0)), sway=-.8, flat=.3)]
    if away:
        lie = ((10, -2, 0), (26, -9, 5.5), (35, -14, 12.5), (39, -17, 18.5))  # he lays his head down beside him, where one can see it
        return (down + [dict(low=-15, pitch=-.1, neck=((10, 0, 0), (26, -1, 6 * o), (37, -3, 15 * o), (44, -7, 22 * o)), nod=.2, look=.6 * o, eye='half', wings=(between(FOLDED, DRAPED, .4),) * 2, feet=((9, 0), (7, 0), (2, 0), (2, 0)), flat=.7),
                        dict(low=-19, fwd=-4, neck=mixed(lie, 4), nod=.06, look=.75 * o, eye='half', wings=(between(FOLDED, DRAPED, .75),) * 2, feet=((9, 0), (7, 0), (2, 0), (2, 0)), flat=1),
                        dict(low=-20, fwd=-5, neck=lie, nod=.02, look=.8 * o, eye='half', wings=(DRAPED, DRAPED), feet=((10, 0), (8, 0), (3, 0), (3, 0)), flat=1),
                        dict(low=-20, fwd=-5, neck=lie, nod=.02, look=.8 * o, eye='shut', wings=(DRAPED, DRAPED), feet=((10, 0), (8, 0), (3, 0), (3, 0)), flat=1, puff=.8)])[i]
    # He turns round once and lies as an old cat lies: his tail about him, his chin on the ground by his paws.
    curled = dict(low=-18, fwd=-4, side=-9, pitch=-.02, flat=.6, curl=1., puff=2.2, wings=(TUCKED, TUCKED), neck=((9, 2, 0), (23, 3, 0), (33, -2, 3), (38, -7, 6)), look=.3, feet=((3, 0), (1, 0), (2, 0), (2, 0)))
    return (down + [dict(curled, low=-13, side=-3, flat=.55, curl=.35, puff=1, wings=(between(FOLDED, TUCKED, .5),) * 2, neck=((9, 3, 0), (24, 9, 0), (34, 11, 1), (41, 9, 3)), nod=.2, look=.1, eye='half'),
                    dict(curled, low=-17, side=-7, curl=.75, puff=1.6, wings=(between(FOLDED, TUCKED, .85),) * 2, neck=((9, 3, 0), (24, 6, 0), (34, 4, 2), (40, 0, 5)), nod=.1, look=.2, eye='half'),
                    dict(curled, eye='half'), dict(curled, eye='asleep', puff=2.8, low=-17.6)])[i]


def mixed(neck, up):
    """The same neck, its head end held `up` px higher."""
    return tuple((f, u + up * n / 3, s) for n, (f, u, s) in enumerate(neck))


# ---- the Tidecaller: a tide that stood up, under Tam's stewpot ------------------------------------------------------------------------------------
def deep(clay, cel, m, v):
    """Clear water: dark above, the light that went through it gathered low on the far side, one gloss. Its swells shine at night."""
    a, t, n, ph = clay.lx, clay.ly, clay.n, clay.phase
    wide, tall = clay.water
    cx, cy, _ = clay.see((0, tall * .3, 0))
    x, y = (clay.x - cx - .2 * wide) / (.66 * wide), (clay.y - cy) / (.36 * tall + 2)
    q = np.hypot(x, y) + .06 * np.sin(5 * np.arctan2(y, x) + ph)
    tone = 2 - (t > .6 + .03 * np.sin(4 * a + ph)).astype(int) - (t > .68) + (q < 1) + (q < .55) + (v > .6) - (v < -.2)
    swell = np.zeros(m.shape, bool)
    for k, at in enumerate((.2, .36, .52, .7)):  # a swell or two going round it
        swell |= (np.abs(t - at - .025 * np.sin(4 * a + ph + 2 * k)) < .014) & (np.sin(2.2 * a + 1.9 * k + ph * .5) > .1)
    tone = np.maximum(0, tone + swell - (n[..., 2] < .35))
    tone = np.where((v > .9) & (t > .5) & (t < .74) & (n[..., 2] > .45) & (np.sin(a * 9) < .6), 4, tone)
    cel.fill(m, 'tide', tone)
    cel.glow = np.where(m & swell, C('tide', 3), cel.glow)


SEA = Skin('tide', 1, over=deep, line=0)
ARM = Skin('tide', 1, (-.3, .15, .55, .88))
FOAM = Skin('frostfur', 1, (-.1, .35, .8), group='foam')
SHELL = Skin('moult', 1, (-.2, .3, .8))
CORAL = Skin('coral', 0, (-.3, .1, .55, .9))
KELP = Skin('pine', 0, (-.1, .45, .95), rag=(1.8, 4))


def tarnished(clay, cel, m, v):
    """Old copper: black where it sat on Tam's fire, green where the sea has run down it."""
    a, t = clay.lx, clay.ly
    cel.fill(m & (clay.facet == 0), 'oldcopper', 0 + (v > .3))
    out = m & (clay.facet == 1)
    cel.shade(out & (t > .97), -1)
    green = (t < .2 + .16 * np.sin(5 * a + 1) * np.sin(2 * a)) | (np.sin(5 * a + .7) + .7 * np.sin(9 * a + 2) > .7 + 1.3 * np.abs(t - .55))
    cel.fill(out & green, 'tide', 1 + (v > -.05) + (v > .4) + (v > .85))


POT = Skin('oldcopper', 0, (-.25, .15, .55, .9), over=tarnished, group='pot')
TIDE_KEY = dict(KEY, a=C('oldcopper', 0), b=C('oldcopper', 1), e=C('oldcopper', 2), h=C('oldcopper', 3), L=(C('soul', 3), C('soul', 4)), l=(C('soul', 2), C('soul', 3)), D=C('tide', 0), g=C('tide', 3), c=C('tide', 4), w=(C('frostfur', 5), C('soul', 4)), m=C('red', 0), t=C('ivory', 4),
                f=C('hair', 1), F=C('hair', 2), y=C('hair', 3), z=C('hair', 0), i=C('ivory', 2), I=C('ivory', 3), j=C('ivory', 1), J=C('ivory', 0), p=C('coral', 3), P=C('coral', 2), q=C('coral', 1), Q=C('coral', 0))
LADLE = ['hhggcche', 'hggccDe.', 'heeeeba.', '.ebbba..', '..aaa...']
TIDE_FACE = {  # two lights in the dark under the rim
    'calm': ['..k........k..', '.kkk......kkk.', '.kLLk....kLLk.', '..kk......kk..'],
    'roar': ['.kkk......kkk.', '.kLLk....kLLk.', '.kkllk..kllkk.', '..kk......kk..', '....kkkkkk....', '...kkkkkkkk...', '...kDkkkkDk...', '...kkkkkkkk...', '....kDkkDk....', '.....kkkk.....'],
    'blow': ['..............', '.kkk......kkk.', '.kllk....kllk.', '..kk......kk..'],
    'ouch': ['.k..........k.', '..kk......kk..', '...lk....kl...', '..kk......kk..'],
    'sad': ['..............', '.kkk......kkk.', '..lk......kl..', '..k........k..']}
FISH = ['z...ffff..', 'zz.fFyFFf.', '.zffFFFkFf', '.zzfFyFFff', 'zz..zfff..', 'z.........']
CONCH = [
    '.........JJ......',
    '.......JJIIJ.....',
    '.....JJIIjIIJppp.',
    '...JJIIjIIIjIpPPp',
    '.JJIIjIIIjIIpPqqP',
    'JIIjIIIjIIIjpPqQP',
    'JjIIIjIIIjIIpPqqP',
    '.JJjjIIjIIjjIpPPp',
    '...JJJjjIjjjJppp.',
    '......JJJJJJ.....']


def turning(clay, j, prof, skin, dent=0., n=320, wave=None):
    """A body of revolution about the joint's own up: `prof`, (r, u) from the ground up. lx: the angle, ly: 0..1 up it."""
    prof = np.array(prof, float)
    run = np.concatenate([[0], np.cumsum(np.hypot(*np.diff(prof, axis=0).T))])
    k = np.linspace(0, run[-1], int(run[-1] * 1.7) + 8)
    r, u = np.interp(k, run, prof[:, 0])[:, None], np.interp(k, run, prof[:, 1])[:, None]
    a = np.linspace(0, 2 * np.pi, n)[None]
    t = np.broadcast_to((u - prof[:, 1].min()) / max(1e-6, np.ptp(prof[:, 1])), (len(k), n))
    r = r * (1 - dent * np.exp(-((a - 5.4) / .4) ** 2 - ((t - .55) / .3) ** 2))
    lean = 0 * r
    if wave:
        r, lean = wave(r, t, a)
    p = np.stack(np.broadcast_arrays(r * np.cos(a) + lean, u, r * np.sin(a)), -1) @ j.r.T + j.at
    surface(clay, p, skin, np.broadcast_to(a, t.shape), t)


def stewpot(clay, j, upright=False):
    """Tam's: two ears, one dent, straight sides. On a head it is a helm, and dead coral has grown on it; `upright` it is a pot again, and somebody has moved in."""
    c, s = clay.view[0, 0], -clay.view[0, 2]
    on = lambda x, z, u: j(c * x + s * z, u, -s * x + c * z)  # right on the screen, towards us, up
    turning(clay, j, [(15.4, 0), (15.6, 2), (15.2, 12), (14.2, 14.4), (12.4, 15.2), (0, 15.2)] if not upright else [(0, 0), (11, .5), (14.5, 3.5), (15.4, 8), (14.8, 14)], POT, .2)
    lip = 0 if not upright else 14
    clay.limb([on(16 * np.cos(a), 16 * np.sin(a), lip) for a in np.linspace(0, 2 * np.pi, 17)], [1.8] * 17, POT.like(over=None, group='lip', base=1))
    for k in (1, -1):
        clay.limb([on(15 * k, 2.5, 10), on(20.5 * k, 2.5, 10.6), on(21 * k, 2.5, 5.4), on(15.4 * k, 2.5, 5)], (1.5, 1.7, 1.7, 1.5), POT.like(over=None, group='ear%d' % k, base=1))
    if upright:
        turning(clay, j, [(14, 11.4), (0, 11.5)], Skin('tide', 3, (.5, .97)))
        clay.face(j(2, 12, 0), FISH, TIDE_KEY, near=20)
        return
    for k in (1, -1):  # two branches of dead coral, like a stag's
        beam = [on(9 * k, -4, 13), on(17 * k, -5, 19), on(20 * k, -5, 27), on(16 * k, -5, 35)]
        clay.limb(beam, (2.6, 2.3, 1.9, .8), CORAL)
        for t, x, u in ((1, 27, 23), (1.6, 28, 31), (2.3, 12, 33)):
            clay.limb([mix(beam[int(t)], beam[int(t) + 1], t % 1), on(x * k, -5, u)], (1.7, .7), CORAL)
    q = np.array(on(-20.5, 3, 4))  # Tam's ladle still hangs from its ear
    clay.limb([q, q - (0, 12, 0)], (1.1, 1.1), POT.like(over=None, group='ladle'))
    clay.face(q - (0, 13, 0), LADLE, TIDE_KEY, near=4, mid=(4, 1))


def breaker(clay, line, wide, phase, edge=.86):
    """A wave about to fall: `line`, its middle from its foot to its lip (forward, up); foam where it breaks, streaks all the way up its inside."""
    line = np.array(line, float)
    n = len(line)
    t, a = np.linspace(0, 1, 170)[:, None], np.linspace(-1, 1, 170)[None]
    i = np.minimum((t[:, 0] * (n - 1)).astype(int), n - 2)
    f = (t[:, 0] * (n - 1) - i)[:, None]
    pad = np.vstack([2 * line[0] - line[1], line, 2 * line[-1] - line[-2]])
    p0, p1, p2, p3 = (pad[i + k] for k in range(4))
    c = .5 * (2 * p1 + (p2 - p0) * f + (2 * p0 - 5 * p1 + 4 * p2 - p3) * f ** 2 + (3 * p1 - p0 - 3 * p2 + p3) * f ** 3)
    w = np.interp(t, np.linspace(0, 1, len(wide)), wide)
    p = np.stack(np.broadcast_arrays(c[:, :1] + 9 * a ** 2 * np.sin(np.pi * np.minimum(1, t * 1.1)), c[:, 1:] - 9 * a ** 2 * t, a * w), -1)

    def over(clay, cel, m, v):
        x, y = clay.lx, clay.ly
        streak = np.sin(x * 13 + np.sin(y * 7 + phase) * 1.6) + .3 * np.sin(x * 31)
        tone = 1 + (streak > .35).astype(int) + (streak > .86) + (clay.facet == 0) * (v > .2) + (y > .6)
        cel.fill(m, 'tide', tone)
        foam = (y > edge + .05 * np.sin(x * 9 + phase) + .04 * np.sin(x * 17)) | (np.abs(x) > .9 + .06 * np.sin(y * 16 + phase))
        cel.fill(m & foam, 'frostfur', 2 + (v > 0) + (y > .93))
        cel.fill(m & ~foam & np.roll(foam, -1, 0), 'tide', 0)
    surface(clay, p, SEA.like(over=over, group=None), a, t)
    for k, (x, big) in enumerate(((4, .8), (26, 1.2), (45, .7), (66, 1.3), (92, .8), (112, 1.35), (135, .75), (160, 1.1))):  # it reaches with its fingers
        q = p[-1, x]
        d = (q - p[-12, x]) / max(1e-6, np.linalg.norm(q - p[-12, x]))
        clay.limb([q - d * 2, q + d * 3 * big + (1, -1, 0), q + d * 4 * big + (.5, -7 * big, (k % 3 - 1) * 1.5)], (3.6 * big, 2.6 * big, .8), FOAM.like(group='claws'))


def splash(clay, r, high, phase, teeth=9):
    """What it leaves where it falls: a crown of water, white at its points."""
    t, a = np.linspace(0, 1, int(high * 1.7) + 8)[:, None], np.linspace(0, 2 * np.pi, 640)[None]
    tall = high * (.35 + .65 * np.abs(np.sin(teeth * .5 * a + phase)) ** 1.6 * (.75 + .25 * np.sin(3 * a + phase)))
    to_us = np.arctan2(clay.view[2, 2], clay.view[2, 0])
    tall = tall * (1 - .5 * np.maximum(0, np.cos(a - to_us)))  # low before us: one sees what fell
    rr = r * (.86 + .24 * t ** 1.4)

    def over(clay, cel, m, v):
        cel.fill(m, 'tide', 2 + (clay.ly > .45).astype(int) + (clay.facet == 0))
        cel.fill(m & (clay.ly > .72), 'frostfur', 4 + (v > .3))
    surface(clay, np.stack(np.broadcast_arrays(rr * np.cos(a), tall * t, rr * np.sin(a)), -1), SEA.like(over=over, group=None), np.broadcast_to(a, tall.shape[:0] + (t.shape[0], a.shape[1])), np.broadcast_to(t, (t.shape[0], a.shape[1])))


def puddle(clay, wide, phase):
    """What is left when the tide has gone out."""
    t, a = np.linspace(0, 1, 90)[:, None], np.linspace(0, 2 * np.pi, 560)[None]
    r = wide * t * (1 + .07 * np.sin(3 * a + 1) + .05 * np.sin(5 * a + 2))

    def over(clay, cel, m, v):
        a, t = clay.lx, clay.ly
        rings = np.sin(t * 17 - phase * 2.1) > .62
        tone = 3 - (t < .5) + (rings & (np.sin(3 * a + 5 * np.round(t * 2.7) + 1) > -.2)) + (t > .9)
        cel.fill(m, 'tide', tone)
        cel.fill(m & (t > .93) & (np.sin(4 * a + np.sin(3 * a)) > .1), 'frostfur', 5)
    surface(clay, np.stack(np.broadcast_arrays(r * np.cos(a), 0 * r + .8, r * np.sin(a)), -1), SEA.like(over=over), np.broadcast_to(a, r.shape), np.broadcast_to(t, r.shape))


def tidecaller(clay, away, tall=54, wide=26, lean=0., phase=0., right=(14, 30, 27), left=(22, 21, -25), conch='held', face='calm', pot=(0, 0, 0), nod=0, fish=(6, 20, 8, 0),
               surf=1., wave=None, crown=None, hop=0, arms=True, landed=None, drops=()):
    """`tall`, `wide`: its water; `pot`: how far the pot has slipped (forward, up) and tipped; `fish`: where the small one swims, and if it has turned round; `wave`: the breaker that stands behind it;
    `crown`: the splash (radius, height); `landed`: where the pot came down."""
    clay.phase, clay.water = phase, (wide, tall)
    here = Joint((0, hop, 0))
    bend = lambda t: lean * tall * t ** 1.6

    def swell(r, t, a):
        return r * (1 + .035 * np.sin(3 * a + phase) * (1 - t) + .02 * np.sin(5 * a - phase * 2)), bend(t)
    prof = [(1.16, 0), (1., .05), (.86, .15), (.78, .3), (.8, .45), (.88, .58), (.84, .68), (.66, .78), (.5, .86), (.42, .93), (0, 1)]  # shoulders of water, and a neck
    about = lambda t: wide * np.interp(t, [u for _, u in prof], [r for r, _ in prof])
    at = lambda t, a, k=1.: np.array(here(about(t) * k * np.cos(a) + bend(t), t * tall, about(t) * k * np.sin(a)))
    puddle(clay, wide * (1.3 if tall >= 8 else 1), phase)
    if tall >= 8:
        turning(clay, here, [(r * wide, u * tall) for r, u in prof], SEA, wave=swell, n=460)
    g = rng(7)
    for n in range(15 if surf else 0):  # the surf it stands in, no two lumps alike
        a, big = (n + g.uniform(-.35, .35)) / 15 * 2 * np.pi + phase * .1, g.uniform(.5, 1.5) * surf * (1 + .2 * np.sin(phase + 2 * n))
        q = at(.03, a, g.uniform(1., 1.12))
        clay.ball(Joint((q[0], .8 + hop * .3 + .5 * big, q[2])), (2.9 * big, 1.5 * big, 3.3 * big), FOAM)
    x, u, s, back = fish
    if tall > 20:
        for n, (a, long) in enumerate(((-.5, .5), (-.1, .66), (.85, .42), (1.15, .68), (1.6, .56), (2.1, .7), (2.7, .6), (3.2, .7), (3.8, .5), (4.4, .66), (5., .7), (5.5, .52))):  # weed for a cloak
            clay.limb([at(.74 - long * q, a + .2 * q * np.sin(phase + n * 2 + 3 * q), 1.05) for q in (0, .3, .65, 1)], (.9, 1.5, 1.3, .5), KELP.like(group='kelp%d' % n))
        clay.face(at(u / tall if u > 1 else u, s / 20, 1.0), FISH, TIDE_KEY, near=3, flip=bool(back))
        for t, a in ((.62, 1.25), (.55, 1.5), (.66, 2.6), (.5, 3.6)):
            clay.ball(Joint(at(t, a)), (2.4, 2.4, 2.4), SHELL)
            clay.face(at(t, a, 1.06), ['Q'], TIDE_KEY, near=4)
    if arms:
        for k, hand_, n in ((1, right, 0), (-1, left, 1)):
            arm = ARM.like(group='arm%d' % n)
            root, h = at(.64, 1.35 * k, .8), np.array(hand_, float) + (0, hop, 0)
            clay.limb([root, np.array(mix(root, h, .55)) + (-2, -4, 4 * k), h], (6.8, 5.2, 3.8), arm)
            clay.ball(Joint(h), (4.8, 4.4, 4.8), arm)
            if k < 0 and conch == 'held':
                clay.face(h + (3, 3, 0), CONCH, TIDE_KEY, near=8)
                continue
            way = (h - root) / np.linalg.norm(h - root)
            out = np.cross(way, clay.view[2])
            out = out / max(1e-6, np.linalg.norm(out))
            for q in (-1, 0, 1):  # its fingers run
                clay.limb([h + out * 2.6 * q, h + way * 7 + out * 4.6 * q, h + way * 13 + out * 5 * q - (0, 2, 0)], (2.4, 1.8, .5), arm)
    if not away and tall > 10:
        clay.face(at(.75 if tall > 30 else .7, .3, 1.) + (0, nod, 0), TIDE_FACE[face], TIDE_KEY, near=7)
        if conch == 'blown':
            clay.face(at(.76, .35, 1.3), CONCH, TIDE_KEY, near=16, mid=(3, 5))
    if landed is None:
        top = here(bend(1) + pot[0], tall - 5 + pot[1], 0)
        stewpot(clay, Joint(top, turned(pitch=-lean * .8 - pot[2], roll=.12)))
    else:
        stewpot(clay, Joint(landed, turned(roll=.1)), True)
    if wave:
        breaker(clay, wave, (24, 27, 27, 23, 18), phase)
    if crown:
        splash(clay, crown[0], crown[1], phase)
    for f, u, s, size in drops:
        clay.ball(Joint((f, u, s)), (size, size * 1.15, size), Skin('tide', 3, (.3, .75), group='drop%d%d' % (f, u)))


def tide_pose(anim, i, away):
    if anim == 'idle':  # it goes out, it comes in
        b = (0, 1, 2, 1)[i]
        return dict(tall=(54, 52.5, 51.5, 53)[i], wide=(26, 26.6, 27.2, 26.4)[i], phase=i / 4 * 2 * np.pi, nod=-.3 * b, right=(14, 30 - b * .7, 27), left=(22, 21 - b * .7, -25), pot=(0, (0, .5, 0, -.3)[i], (0, .03, .04, .02)[i]),
                    fish=(0, (17, 19, 18, 16)[i], (10, 4, -3, 3)[i], i in (1, 2)))
    if anim == 'walk':  # it does not walk: it comes in, wave after wave
        k = i % 3
        return dict(tall=(48, 57, 53)[k], wide=(29, 25, 26.5)[k], lean=(.02, .2, .14)[k], hop=(0, 3, 0)[k], phase=i / 6 * 2 * np.pi, surf=(1.35, .8, 1)[k], pot=(0, (-1.5, 2.5, 0)[k], (0, -.08, .06)[k]),
                    right=(14, (27, 33, 31)[k], 27), left=(23, (18, 25, 22)[k], -25), fish=(0, (17, 21, 19)[k], (8, 2, 5)[k], i > 2), crown=((33, 7),)[0] if k == 0 else None)
    if anim == 'windup':  # all the sea in the cave stands up behind it, and leans over
        return [dict(tall=42, wide=30, lean=-.05, phase=0, surf=1.4, face='calm', pot=(0, -1, 0), right=(8, 20, 30), left=(16, 17, -24), wave=[(-16, 4), (-30, 26), (-36, 44), (-31, 57), (-20, 61)], fish=(0, 14, 0, 0)),
                dict(tall=60, wide=24, lean=-.12, phase=1, face='roar', pot=(-1, 0, -.1), right=(2, 62, 27), left=(4, 60, -27), wave=[(-14, 6), (-34, 36), (-38, 66), (-24, 90), (0, 95)], fish=(0, 18, 4, 0)),
                dict(tall=63, wide=23, lean=-.14, phase=2, face='roar', pot=(-1, 0, -.12), right=(1, 66, 27), left=(3, 64, -27), wave=[(-12, 6), (-32, 38), (-35, 71), (-17, 96), (15, 98)], fish=(0, 20, -3, 1), surf=1.2)][i]
    if anim == 'attack':
        return [dict(tall=58, wide=25, lean=.22, phase=3, face='roar', pot=(2, 1, .1), right=(26, 46, 22), left=(28, 44, -22), wave=[(-14, 8), (-31, 46), (-20, 86), (22, 98), (52, 72)], fish=(0, 20, 6, 0)),
                dict(tall=25, wide=38, lean=.1, phase=4, face='roar', pot=(3, 3, .18), right=(30, 9, 26) if away else (18, 10, 36), left=(40, 9, -26), conch=None, surf=1.35, crown=(40, 27), fish=(0, 9, 4, 0), drops=((30, 40, 30, 2.4), (44, 34, -12, 2), (-10, 42, 30, 2), (8, 52, -30, 2.4))),
                dict(tall=36, wide=33, lean=.05, phase=5, face='calm', pot=(2, 2, .1), right=(28, 15, 27), left=(30, 14, -24), surf=1.35, crown=(44, 13), fish=(0, 13, 2, 1), drops=((38, 22, 34, 2), (52, 16, -8, 1.8), (-22, 24, 34, 1.8))),
                dict(tall=59, wide=24.5, phase=6, face='calm', pot=(0, 3, -.06), right=(16, 33, 27), left=(23, 24, -25), fish=(0, 20, 0, 1), surf=1.2)][i]
    if anim == 'hurt':
        return dict(tall=50, wide=28, lean=-.16, phase=1.6, face='ouch', pot=(-2, 2, -.2), right=(6, 40, 32), left=(12, 40, -30), conch=None, fish=(0, 16, -6, 1), drops=((30, 40, 6, 2.2), (28, 26, -24, 1.8), (22, 54, 20, 1.8)))
    if anim == 'roar':  # it blows the conch, and the pools answer
        return [dict(tall=47, wide=29, phase=0, face='blow', lean=-.06, left=(31, 18, 0), conch='blown', right=(12, 26, 28), pot=(0, 0, -.05), fish=(0, 15, 5, 0)),
                dict(tall=60, wide=25.5, phase=1.5, face='blow', lean=.06, left=(33, 21, 2), conch='blown', right=(8, 52, 30), pot=(0, 2, .05), fish=(0, 22, 0, 0), surf=1.3, crown=(35, 8)),
                dict(tall=58, wide=26.5, phase=3, face='blow', lean=.08, left=(33, 20, 2), conch='blown', right=(8, 54, 30), pot=(0, 1, .02), fish=(0, 20, -5, 1), surf=1.5, crown=(41, 6))][i]
    return [dict(tall=52, wide=27, lean=-.1, phase=1, face='ouch', pot=(-2, 2, -.2), right=(8, 40, 32), left=(12, 38, -30), conch=None, fish=(0, 18, 0, 0), drops=((26, 44, 14, 2.2), (30, 30, -20, 1.8))),
            dict(tall=42, wide=30, lean=.04, phase=2, face='sad', pot=(0, 0, .12), right=(20, 16, 30), left=(26, 14, -22), conch=None, fish=(0, 14, 4, 0), surf=1.2),
            dict(tall=27, wide=35, phase=3, face='sad', pot=(3, 0, .25), arms=False, fish=(0, 10, -3, 1), surf=1.3),
            dict(tall=13, wide=40, phase=4, face='sad', pot=(8, 9, .9), arms=False, surf=1.1, nod=3, drops=((-6, 14, 20, 2),)),
            dict(tall=4, wide=46, phase=5, arms=False, surf=0, landed=(4, 5, 0), drops=((-14, 9, 16, 1.8),)),
            dict(tall=3, wide=48, phase=6.6, arms=False, surf=0, landed=(4, 2, 0))][i]


# ---- Rimefang: it was never guarding the lantern, it was only ever cold ------------------------------------------------------------------------------
PELT = Skin('frost', 1, (-.22, .2, .6, .93), grain=fur(1.8, 7, .2, 6), group='pelt')
RUFF = PELT.like(rag=(3.4, 5), grain=fur(1.8, 9, .34, 5), group='ruff', line=1)
ICE = Skin('frostfur', 0, (-.4, .0, .45, .85))
BURST = Skin('frostfur', 1, (-.45, .0, .5), line=0)
RAM = Skin('cinder', 1, (-.3, .2, .72, .95), over=ringed)
SWEEP = np.array(((1, 5, 4.6), (-3, 13, 7), (-11, 20, 9.4), (-21, 23.5, 11.4), (-31, 22, 13), (-39, 17, 14))), (5.2, 5, 4.4, 3.6, 2.4, .7)  # a horn, from the brow back over the neck, and how thick


def horns(clay, h, whole):
    """Swept back like an ibex's, a hand's breadth of ice in the crook of each; the one on the other side from `whole` is broken short. Gives back where."""
    at, thick = SWEEP
    for k in (1, -1):
        long = len(at) if k == whole else 3
        clay.limb([h(*(p * (1, 1, k))) for p in at[:long]], thick[:long], RAM)
    stump = h(*(at[2] * (1, 1, -whole)))
    clay.ball(Joint(stump), (3.6, 3.6, 3.2), Skin('cinder', 4, (.2,)))
    return stump
NAIL = Skin('frost', 0, (.3, .8))
COLD_EYE = dict(EYE_KEY, d=C('frost', 1), y=(C('soul', 3), C('soul', 3)), Y=(C('soul', 4), C('soul', 4)))
LANTERN = [  # Liane's, brass, and lit
    '...QQ...',
    '..Q..Q..',
    '..YGgo..',
    '.YGGggo.',
    '.Q1221Q.',
    '.Q2332Q.',
    '.Q2442Q.',
    '.Q2332Q.',
    '.Q1221Q.',
    '.YGggoo.',
    '..OOOO..']


def icicle(clay, at, long, wide=1.5):
    at = np.array(at, float)
    clay.limb([at, at - (0, long, 0)], (wide, .4), ICE.like(base=1))


def crystal(clay, at, way, wide=2.8, skin=None):
    """A splinter of ice, thick at its foot, the light in its edge."""
    at, way = np.array(at, float), np.array(way, float)
    clay.limb([at, at + way * .5, at + way], (wide, wide * .7, .3), skin or ICE)


def rime_head(clay, h, jaw=0., eye='half', lamp=True, swing=0.):
    """A blunt old muzzle, a beard of icicles, two great horns: one is whole, the other broke, and that is where the lantern hangs."""
    pelt = PELT.like(group='rimehead')
    clay.ball(h, (9.5, 8.2, 8.6), pelt)
    clay.limb([h(2, 0, 0), h(11, -1.4, 0), h(19, -2.6, 0)], (7.4, 6, 5), pelt)
    clay.ball(h.to(19.5, -1, 0), (4.2, 3.6, 5), pelt)
    clay.ball(h.to(-3, -4, 0), (8, 7, 9), RUFF)
    j = h.to(-1, -5.6, 0, pitch=-jaw)
    clay.limb([j(0, 0, 0), j(9, -2, 0), j(17.5, -1.4, 0)], (5, 4.2, 3), pelt.like(group='rimejaw'))
    clay.gullet = h(4, -5 - jaw * 2, 0)
    if jaw > .2:
        clay.limb([h(2, -4, 0), h(9, -5 - jaw * 2, 0), h(16, -5 - jaw * 4, 0)], (4.4, 4 + jaw * 2, 2.4 + jaw * 2.2), Skin('soul', 0, (.3, .8), group='maw', over=chilled))
    for k in (1, -1):
        clay.limb([h(-1, 7.4, 5.6 * k), h(5, 6.8, 6 * k), h(11.5, 3.6, 4.6 * k)], (2.8, 2.4, 1.2), pelt.like(group='rimebrow%d' % k))
        for f in (9, 13.5, 17.5):
            clay.limb([h(f, -4.6, 4 * k), h(f + .2, -9.5 + (f % 2), 4.2 * k)], (1.3, .5), ICE.like(base=2))
        for f, long in ((2, 8), (7, 11), (12, 7)):
            icicle(clay, j(f, -5, 3 * k), long)
    stump = horns(clay, h, -1)
    clay.face(h(7, 1.2, 8), WOLF_EYES[eye], COLD_EYE, near=6)
    clay.face(h(21, .4, 4), ['.kk', 'kk.'], KEY, near=5)
    if lamp:
        hang_lantern(clay, stump + (0, -2, 1.5), swing)


def hang_lantern(clay, at, swing=0., near=16):
    x, y, _ = clay.see(at)
    clay.warm = (x - swing, y + 7)
    clay.face(at, LANTERN, dict(KEY, **LAMPS['warm']), near=near, mid=(4 + round(swing), 0))


def chilled(clay, cel, m, v):
    """The cold in its throat shows, in the dark most of all: far down, not at its lips."""
    x, y, _ = clay.see(clay.gullet)
    d = np.hypot(clay.x - x, clay.y - y)
    cel.fill(m, 'ink', 0)
    for tone, r in enumerate((10, 7.5, 5, 2.6)):
        cel.fill(m & (d < r), 'soul', tone)
    cel.glow = np.where(m & (d < 7.5), cel.c, cel.glow)


def thawed(clay, cel, wide):
    """The lantern's light on the beast that carries it: warm where it reaches, in two flat steps."""
    x, y = clay.x - clay.warm[0], clay.y - clay.warm[1]
    d = np.hypot(x, y) + 1.4 * np.sin(np.arctan2(y, x) * 7)
    white = (cel.c // 8 == RAMP['frost']) & cel.a
    tone = cel.c % 8
    cel.c = np.where(white & (d < wide), RAMP['thaw'] * 8 + np.clip(tone + (d < wide * .55), 0, 5), cel.c)


def ribbed(clay, cel, m, v):
    """It has had long winters: its ribs show where the light leaves its flank."""
    cel.shade(m & (np.mod(clay.ly, 6) < 1.2) & (v < .62) & (v > -.35), -1)


def prowler(clay, skin, ruff, nail, hip, pitch, roll, puff, neck, tail, paws, hind, long=33, girth=1., leg=1., brush=(11, 8.4, 6, 4.2, 2.8), hock=(-4, 5), shaggy=False):
    """What walks on four legs, hung on its hips so that it can stand up: gives back its joints for what each one wears."""
    hips = Joint(hip)
    trunk = hips.to(0, 0, 0, pitch=pitch, roll=roll)
    chest = trunk.to(long, 1, 0)
    clay.ball(hips.to(0, 0, 0, pitch=pitch * .6), (15 * girth, 13.5 * girth, 12.5 * girth), skin)
    clay.limb([trunk(2, -1, 0), trunk(long * .5, -2.5, 0), chest(0, 0, 0)], (12 * girth, 11 * girth + puff, 13), skin.like(over=ribbed))
    for k in (1, -1):  # its shoulder blades, its hip bones
        clay.limb([chest(-7, 12.5, 7 * k), chest(1, 4, 12 * k)], (4.4, 3.4), skin)
        clay.limb([hips(-7, 9, 6 * k), hips(4, 7, 8.5 * k)], (3.8, 3), skin)
    clay.ball(chest, (14.5 + puff, 15 + puff, 13.5 + puff), skin)
    pts = [chest(0, 3, 0)] + [chest.at + np.array(p, float) for p in neck]
    clay.limb(pts, (13, 11.5, 9, 8), skin)
    clay.ball(Joint(mix(pts[0], pts[1], .75), chest.r), (12.5 + puff, 13.5 + puff, 13 + puff), ruff)
    clay.ball(Joint(mix(pts[0], pts[1], .2)).to(6, -4, 0), (9.5 + puff, 12.5 + puff, 10.5), ruff)
    spine = [np.array(hip, float) + (-5, 1, 0)] + [np.array(hip, float) + np.array(p, float) for p in tail]
    spine = [np.array((p[0], max(p[1], 4), p[2])) for p in spine]
    clay.limb(spine, brush, skin if hock[0] > -5 else ruff.like(group='brush'))
    elbows = []
    for n, k in enumerate((1, -1)):
        paw = np.array(paws[n] if paws else (hip[0] + long + 4 - 5 * shaggy, 0, 12 * k), float) + (0, 3.6, 0)
        shoulder = chest(-1, -4, 10.5 * k)
        up = paw[1] > shoulder[1] + 9
        elbow = np.array(mix(shoulder, paw, .5)) + trunk.r @ np.array((-5 - 5 * up, 0, 3 * k))
        if shaggy:  # its long coat hides where a leg begins
            clay.limb([shoulder, elbow], (8, 5.4 + up), skin)
            clay.limb([mix(shoulder, elbow, .7), elbow, mix(elbow, paw, .8)], (5.4, 5.4 + up, 4.6 + up), skin.like(group='fore%d' % n))
            if up:
                fringe(clay, np.array([mix(shoulder, elbow, .4), elbow, mix(elbow, paw, .55), paw]) + (0, 0, 4.5), 15, np.array((-.15, -1, 0)), np.array((0, 0, 1)), skin.like(group='fore%d' % n))
        else:
            clay.limb([shoulder, elbow, mix(elbow, paw, .8)], tuple(np.multiply((9, 7.4 + up, 5.4 + 1.4 * up), leg)), skin.like(group='fore%d' % n))
        elbows.append(elbow + (-3, -4, 2 * k))
        foot(clay, paw, paw - elbow, n, skin, nail, shaggy)
        paw = np.array(hind[n], float) + (0, 3.6, 0)
        top = hips(0, -3, 9.5 * k)
        knee = np.array(mix(top, paw, .5)) + (7, 1, 3 * k)
        if shaggy:
            heel = paw + (*hock, 0)
            clay.limb([hips(-1, 1, 5 * k), mix(hips(1, -2, 7.5 * k), knee, .5), knee], (9.6, 7.6, 4.6), skin)
            clay.limb([knee, mix(knee, heel, .5), heel, paw], (4.6, 3.8, 2.9, 3.6), skin.like(group='back%d' % n))
            fringe(clay, [hips(-13, -1, 5 * k), hips(-11, -4, 9.5 * k), hips(-4, -5, 13 * k), hips(5, -5, 13 * k), trunk(13, -5, 10.5 * k), trunk(23, -5, 10 * k), chest(0, -6, 11 * k), chest(9, -6, 8 * k)], 15,
                   trunk.r @ np.array((-.1, -.4, 0)) + (0, -.6, 0), trunk.r @ np.array((0, 0, k)), skin.like(group='fringe%d' % n, steps=(-.05, .42, .8, 2), line=1))
        else:
            clay.limb([top, knee, paw + (*hock, 0), paw], tuple(np.multiply((10.5, 8, 5, 4.6), leg)), skin.like(group='back%d' % n))
        foot(clay, paw, (0, -1, 0), n + 2, skin, nail, shaggy)
    return hips, trunk, chest, pts, spine, elbows


def fringe(clay, rail, long, way, out, skin):
    """The edge of a long coat: locks that hang from the line `rail`, falling `way`, standing a little `out` from the body."""
    rail = np.array(rail, float)
    run = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(rail, axis=0), axis=1))])
    a, t = np.linspace(0, run[-1], int(run[-1] * 2.2)), np.linspace(0, 1, 60)[:, None]
    at = (a + 1.7 * np.sin(a * .37)) / 5.4
    tip = 1 - np.abs(2 * np.mod(at, 1) - 1)  # 0 between two locks, 1 down the middle of one
    fall = t * long * (.8 + .2 * np.sin(np.floor(at) * 2.4)) * (.4 + .6 * tip)
    top = np.stack([np.interp(a, run, rail[:, k]) for k in range(3)], -1)
    surface(clay, top[None] + fall[..., None] * way + (2 * np.sin(np.pi * t) + 1.5 * tip * t)[..., None] * out, skin, np.broadcast_to(a, fall.shape), fall)


def foot(clay, at, way, n, skin, nail, shaggy=False):
    """A paw as wide as a plate, its claws out; `shaggy`: the coat falls over it, and held high it hangs from the wrist."""
    down = np.array(way, float) / np.linalg.norm(way)
    up = down[1] > .1  # held high, it opens
    on = np.array((1., 0, 0)) - down * down[0] * .8 + down * up * .9
    hung = shaggy and up
    if hung:
        on, up = np.array((.96, -.2, 0)), False
    on = on / np.linalg.norm(on)
    fan = np.array((-.5, -.7, .5) if hung and clay.view[2][0] < 0 else (0., 0, 1))  # the wrist turns, so that one counts the claws
    if shaggy and not hung:
        for k in (1, -1):
            fringe(clay, [at + (-4.6, 9, k), at + (-2, 9, 4.2 * k), at + (2, 9, 4.2 * k), at + (4, 9, 2.4 * k), at + (4.4, 9, 0)], 9.6, np.array((.2, -1, .3 * k)), np.array((.3, 0, k)), skin.like(group=('fore%d' if n < 2 else 'back%d') % (n % 2)))
    clay.ball(Joint(at + on * 2.5), np.multiply((7, 4, 6.2), 1 + .2 * (up or hung)), skin.like(group='paw%d' % n))
    for t in (-1, 0, 1):
        toe = at + on * 7.5 + (0, -.8, 0) + fan * (3.6 + .8 * shaggy + hung) * t + down * 4 * up * t
        clay.ball(Joint(toe), np.multiply((3, 2.6, 2.1), 1 + .3 * up), skin.like(group='paw%d' % n))
        clay.limb([toe + on * 2, toe + on * (6 + 3 * (up or hung) + shaggy) + (0, -1.4 - 2 * hung, .5 * t) + down * 2.5 * up * t], (1.6 + .4 * up - .3 * shaggy, .5), nail)


def rimefang(clay, away, hip=(-17, 27, 0), pitch=.08, roll=0., puff=0., neck=((8, 9, 0), (17, 20, 0), (27, 25, 0)), nod=.12, look=0., jaw=0., eye='half', tail=((-14, -4, 0), (-31, -15, 0), (-46, -17, 3), (-57, -7, 6)),
             paws=None, hind=((-19, 0, 11), (-15, 0, -11)), swing=0., shards=(), breath=0, bits=(), curl=None, thaw=10, lamp=None, free=False, ears=0.):
    """`hip`: where it stands from; `pitch`: how far it has reared; `paws`: the right fore and the left, on the ground unless told; `shards`: the ice that breaks out where it lands (forward, side, height);
    `curl`: it has lain down round its lantern, breathing (0..1)."""
    clay.warm_wide = thaw
    if curl is not None:
        return curled(clay, curl, eye, free, ears)
    hips, trunk, chest, pts, spine, elbows = prowler(clay, PELT, RUFF, NAIL, hip, pitch, roll, puff, neck, tail, paws, hind, 33, .9, .84, (7.4, 5.2, 3.4, 2.2, 1.2), (-7, 8), True)
    way = spine[-1] - spine[-2]
    way = way / np.linalg.norm(way)
    for k, (f, u, s) in enumerate(((1, 0, 0), (.75, .7, .2), (.7, -.6, .3), (.4, .5, -.7))):
        crystal(clay, spine[-1], (way * f + np.array((0, u, s))) * (11 if not k else 8), 2.6)
    for q, w in ((mix(pts[2], pts[3], .5), 7), (mix(pts[1], pts[2], .5), 10), (pts[1], 13), (chest(-3, 9, 3), 17), (chest(-6, 11, -5), 15), (trunk(20, 9, 1), 14), (trunk(11, 9, -2), 12), (trunk(2, 10, 2), 12), (hips(-8, 9, 0), 10), (mix(spine[1], spine[2], .3), 9), (spine[2], 7), (spine[3], 6)):
        q = np.array(q, float)
        lift = 7 if w < 12 and q[1] > chest.at[1] else 3
        crystal(clay, q + trunk.r @ np.array((-3, lift, 0)), trunk.r @ np.array((-.62, .8, 0)) * w, 1.6 + w * .13)
    for f, u, long in ((24, -11, 8), (17, -13, 11), (10, -12, 7), (4, -12, 9)):
        icicle(clay, trunk(f, u, 6), long, 1.7)
    for q in elbows:
        icicle(clay, q, 8, 1.6)
    h = Joint(pts[3], 1.12 * turned(yaw=look, pitch=-nod)).to(4, 3, 0)
    rime_head(clay, h, jaw, eye, lamp is None, swing)
    if lamp is not None:
        hang_lantern(clay, lamp, near=30)
    for f, s, tall in shards:
        for k, (df, ds, big) in enumerate(((0, 0, 1), (4, 5, .62), (-3, -5, .7), (6, -3, .5))):
            crystal(clay, (f + df, 0, s + ds), (tall * big * .32, tall * big, (ds * .16 + s * .012) * tall * big * .12), 1.6 + tall * big * .16, BURST)
    if breath:  # it freezes as it leaves
        jet(clay, h(13, -8, 0), h.r @ np.array((1, -.3, 0)), breath + 7, 'frostfur', 10)
    for f, u, s, way in bits:
        crystal(clay, (f, u, s), way, 1.8)


def curled(clay, b, eye, free=False, ears=0.):
    """Round the lantern, with its back to the cold: drawn as it lies on the screen, the same from both sides."""
    c, s = clay.view[0, 0], -clay.view[0, 2]
    on = lambda x, z, u: np.array((c * x + s * z, u, -s * x + c * z))  # right on the screen, towards us, up
    body = [on(-37, 14, 4), on(-40, 2, 6), on(-30, -10, 11), on(-10, -17, 15 + b), on(13, -15, 15 + b), on(32, -5, 12), on(37, 8, 9), on(30, 17, 8)]
    clay.limb([on(-20, 20, 3.4), on(-31, 19, 3.6)] + body, (1.8, 3, 4.4, 6, 9, 11.6 + b, 12.2 + b, 9.6, 8, 7), PELT.like(rag=(2.2, 6.5), grain=fur(1.8, 9, .34, 5)))
    clay.ball(Joint(on(30, -3, 12)), (13, 12.5, 13), RUFF)
    fringe(clay, [on(-36, 9, 6), on(-31, 1, 9), on(-20, -4, 11), on(-6, -5, 12 + b), on(10, -3, 12 + b), on(22, 2, 11)], 12, np.array((0, -1, 0)), on(0, 1, 0), PELT.like(group='fringe', line=1))
    for x, z, u, w, lean in ((-37, 1, 10, 7, -.5), (-29, -12, 18, 10, -.4), (-18, -17, 24, 13, -.25), (-6, -19, 28, 15, -.1), (6, -19, 28, 16, .1), (17, -16, 27, 15, .25), (27, -10, 24, 12, .4), (36, -2, 19, 9, .6)):
        crystal(clay, on(x, z, u + b), on(lean * w, -.2 * w, .9 * w), 1.6 + w * .13)
    for k in (-.8, 0, .8):
        crystal(clay, on(-20, 20, 3.4), on(8, 3 * k, 5 * k + 1.5), 2.2)
    clay.ball(Joint(on(12, 1, 4)), (8, 4.6, 6), PELT.like(group='paw0'))  # a paw on either side of it
    clay.ball(Joint(on(-13, 0, 4)), (8, 4.6, 6), PELT.like(group='paw1'))
    h = Joint(on(24, 19, 12 + b * .5), turned(yaw=np.pi - np.arctan2(s, c) + .15, pitch=-.12))  # its nose to the light
    pelt = PELT.like(group='rimehead')
    clay.ball(h, (9.5, 8.2, 8.6), pelt)
    clay.limb([h(2, 0, 0), h(11, -1.4, 0), h(19, -2.6, 0)], (7.4, 6, 5), pelt)
    clay.limb([h(0, -5.5, 0), h(9, -6, 0), h(17, -5.6, 0)], (4.4, 3.6, 2.6), pelt.like(group='rimejaw'))
    for k in (1, -1):
        clay.limb([h(-2, 5.6, 5 * k), h(5, 7, 5 * k), h(11, 4.6, 4.2 * k)], (2.6, 2.4, 1.2), pelt.like(group='rimebrow%d' % k))
    if ears:  # it has heard something
        for k in (1, -1):
            clay.limb([h(-1, 6, 6 * k), h(-3, 8 + 5 * ears, 9 * k), h(-4, 9 + 9 * ears, 10 * k)], (2.8, 2.6, .8), pelt.like(group='rimeear%d' % k))
    for f, long in ((4, 5), (9, 6), (14, 5), (18, 3)):  # its beard
        icicle(clay, h(f, -6, -4.4), long)
    horns(clay, h, 1)
    clay.face(h(8.5, .6, -8), WOLF_EYES[eye], COLD_EYE, near=9, flip=True)
    clay.face(h(21, .2, -4), ['kk.', '.kk'], KEY, near=5)
    if not free:
        hang_lantern(clay, on(-3, 19, 11.5), near=30)


def rime_pose(anim, i, away):
    o = 1 if away else -1
    if anim == 'idle':  # it shivers; its teeth chatter
        b = (0, .7, 1, .4)[i]
        x = (0, .7, 0, -.7)[i]
        return dict(hip=(-17 + x, 27 - .6 * b, 0), puff=b * .8, neck=((8, 9, 0), (17 + x, 20 + .5 * b, 0), (27 - x, 24 + b, 0)), nod=.16, look=.1 * o, jaw=(0, .13, 0, .13)[i], eye=('open', 'half', 'half', 'open')[i], swing=(0, 1, 0, -1)[i],
                    tail=((-14, -4, 0), (-31, -15, 0), (-46, -17, 3), (-57 + b, -7 + 2 * b, 6)))
    if anim == 'walk':
        b = (0, -2.4, .6)[i % 3]
        side = (1, 1.4, .4, -1, -1.4, -.4)[i]
        return dict(hip=(-17, 26 + b, side), pitch=(.06, .02, .08)[i % 3], roll=side * .035, paws=(tread(i + 4.5, 18, 12), tread(i + 1.5, 18, -12)), hind=(tread(i, -19, 11), tread(i + 3, -19, -11)),
                    neck=((9, 6, 0), (20, 13 - b * .4, 0), (31, 15 - b, 0)), nod=(.2, .26, .16)[i % 3], look=.1 * o, eye='open', swing=(-1, 0, 1, 1, 0, -1)[i],
                    tail=((-14, -4, side * 2), (-31, -14, side * 4), (-46, -16, -side * 2), (-57, -9 + 2 * b, -side * 6)))
    if anim == 'windup':  # it stands up on its hind legs, and up, and up
        return [dict(hip=(-20, 20, 0), pitch=-.06, neck=((9, 3, 0), (20, 7, 0), (30, 8, 0)), nod=.3, look=.15 * o, eye='open', paws=((8, 0, 13), (12, 0, -13)), tail=((-13, 0, 0), (-29, -6, 0), (-44, -8, 0), (-54, 2, 0)), swing=1),
                dict(hip=(-16, 27, 0), pitch=.8, neck=((0, 12, 0), (0, 23, 0), (6, 29, 0)), nod=.1, look=.3 * o, jaw=.45, eye='wide', paws=pawed(o, (38, 54, 20), (25, 46, 19)), swing=-2, puff=1),
                dict(hip=(-15, 27, 0), pitch=1.02, neck=((-1, 13, 0), (-3, 23, 0), (3, 29, 0)), nod=.24, look=.35 * o, jaw=.7, eye='wide', paws=pawed(o, (38, 71, 23), (27, 60, 20)), swing=-3, puff=1.6, tail=((-14, -8, 0), (-31, -20, 0), (-47, -19, 4), (-58, -6, 8)))][i]
    if anim == 'attack':  # it comes down with all its weight on its two paws, and the floor breaks out in ice behind them
        down = dict(paws=pawed(o, (46, 0, 14), (35, 0, 13)), eye='wide', tail=((-12, -4, 0), (-27, -14, 0), (-40, -16, 2), (-48, -6, 4)))
        ice = lambda *tall: tuple((f, s, t) for (f, s), t in zip(((63, 3), (70, 10), (56, -8), (74, -4)) if away else ((51, -21), (60, -11), (41, -34), (63, -25)), tall))
        return [dict(hip=(-17, 27, 0), pitch=.45, neck=((8, 8, 0), (16, 14, 2 * o), (25, 15, 4 * o)), nod=.25, look=.35 * o, jaw=.6, eye='wide', paws=pawed(o, (48, 36, 16), (34, 50, 20)), swing=3),
                dict(down, hip=(-24, 25, 0), pitch=-.16, neck=((9, 9, 0), (16, 17, 2 * o), (24, 20, 4 * o)), nod=.28, look=.3 * o, jaw=.7, swing=-2, puff=1, shards=ice(18, 12, 15, 9)),
                dict(down, hip=(-24, 23, 0), pitch=-.16, neck=((9, 10, 0), (15, 20, 2 * o), (23, 25, 4 * o)), nod=.16, look=.3 * o, jaw=.5, swing=2, shards=ice(30, 22, 26, 17)),
                dict(hip=(-21, 25, 0), pitch=-.04, neck=((8, 8, 0), (17, 17, 0), (26, 21, 0)), nod=.2, look=.2 * o, jaw=.13, eye='open', swing=-1, paws=pawed(o, (30, 0, 13), (24, 0, 13)), shards=ice(15, 11, 13, 8))][i]
    if anim == 'hurt':
        return dict(hip=(-20, 25, 0), pitch=.24, roll=.08, neck=((4, 11, 0), (9, 22, 0), (18, 28, 0)), nod=-.25, look=.25 * o, jaw=.35, eye='ouch', swing=-3, paws=((14, 4, 15), (17, 0, -13)), bits=((8, 66, 10, (-4, 5, 2)), (-6, 60, 14, (-5, 3, 3)), (24, 58, 18, (3, 6, 3))))
    if anim == 'roar':
        return [dict(hip=(-18, 21, 0), pitch=-.04, neck=((9, 2, 0), (18, 4, 3 * o), (27, 2, 7 * o)), nod=.45, look=.2 * o, eye='shut', puff=1.6, swing=1),
                dict(hip=(-18, 27, 0), pitch=.3, neck=((5, 11, 0), (10, 23, 0), (19, 30, 0)), nod=-.42, look=.3 * o, jaw=.7, eye='wide', puff=1.4, breath=22, swing=-2, paws=((21, 0, 15), (22, 0, -15)), shards=((40, 20, 9), (44, -10, 11)), tail=((-14, 0, 0), (-29, 0, 0), (-42, 8, 3), (-48, 22, 6))),
                dict(hip=(-19, 27, 0), pitch=.33, neck=((4, 11, 0), (8, 24, 0), (17, 31, 0)), nod=-.48, look=.3 * o, jaw=.8, eye='wide', puff=1.8, breath=30, swing=2, paws=((21, 0, 15), (22, 0, -15)), shards=((40, 20, 15), (44, -10, 18), (20, 34, 12)), tail=((-14, 0, 0), (-29, 1, 0), (-41, 11, -2), (-45, 26, -4)))][i]
    return [dict(hip=(-19, 25, 0), pitch=.14, roll=.07, neck=((5, 9, 0), (11, 19, 0), (20, 23, 0)), nod=.05, look=.2 * o, jaw=.3, eye='ouch', swing=-2, bits=((6, 62, 12, (-4, 4, 2)), (-10, 52, 14, (-5, 1, 3)))),
            dict(hip=(-19, 22, 0), pitch=-.26, neck=((9, 5, 0), (18, 8, 2 * o), (27, 7, 5 * o)), nod=.35, look=.3 * o, jaw=.13, eye='half', swing=1, paws=((23, 0, 15), (25, 0, -13)), thaw=15),
            dict(hip=(-16, 14, 0), pitch=-.12, neck=((9, 3, 0), (17, 4, 4 * o), (24, 2, 9 * o)), nod=.3, look=.45 * o, eye='half', paws=((28, 0, 15), (31, 0, -11)), hind=((-9, 0, 14), (-9, 0, -14)), thaw=17),
            dict(curl=0, eye='open', thaw=18), dict(curl=1, eye='half', thaw=24), dict(curl=.4, eye='shut', thaw=28)][i]


# ---- Old Greymaw: a wolf the size of a cart, and the arrow somebody left in him so long ago that it has put out leaves ------------------------------
COAT = Skin('oldwolf', 1, (-.34, .06, .46, .84), grain=fur(1.7, 9, .34, 5), group='coat')
SHAG = COAT.like(rag=(3.6, 5.4), grain=fur(1.7, 11, .5, 5), group='shag', line=0)
MANE = COAT.like(base=0, steps=(-.3, .3, .74, .97), grain=fur(1.7, 11, .5, 5), group='mane', line=0)
GRIZZLED = COAT.like(base=1, grain=fur(1.7, 6, .2, 4), group='wolfhead')
WHITE = GRIZZLED.like(base=2)
CLAW = Skin('ivory', 0, (-.3, .2, .75))
FANG = Skin('ivory', 2, (.0, .5))
WOLF_EYES = {
    'open': ['kkk....', '.kkkkk.', '...kyYk', '....kk.'],
    'wide': ['kkk....', '.kkkkk.', '..kyyYk', '...kkk.'],
    'half': ['.......', '.kkkkk.', '...kyyk', '....kk.'],
    'shut': ['.......', 'k.....k', '.kk.kk.', '..kkk..'],
    'ouch': ['.kk....', '...kk..', '....kkk', '..kkk..']}
WOLF_EYE = {'k': INK, 'o': INK, 'y': (C('flame', 3), C('flame', 3)), 'Y': (C('flame', 4), C('flame', 4))}
LEAVES = ['.vv....', 'vVVv.t.', '.vVVtyt', '...V.t.', '.v.V...', 'vVvV...', '.vVV...', '...2...']
ROBIN = ['..22..', '.2k22.', 'orr222', '.rr22.', '..r22.', '..k.k.']


def raked(clay, cel, m, v):
    """What claws leave in the air."""
    cel.fill(m, 'frostfur', 3 + (clay.lx > .4).astype(int) + (clay.lx > .75))


RAKE = Skin('frostfur', 4, over=raked)


def rake(clay, a, b, by, skin=RAKE):
    """Three claws, three marks side by side, from `a` to `b` round `by`."""
    a, b, by = (np.array(p, float) for p in (a, b, by))
    for k in (-1, 0, 1):
        wider = lambda p: p + (p - by) / np.linalg.norm(p - by) * 6.5 * k
        path = swing_of(wider(a), wider(b), by, (0, 3.8 - abs(k)), (12, 200))
        surface(clay, path, skin, np.linspace(0, 1, path.shape[1])[None])


def greymaw(clay, away, hip=(-18, 33, 0), pitch=.08, roll=0., puff=0., neck=((11, 3, 0), (21, 5, 0), (30, 3, 0)), nod=.1, look=0., jaw=0., eye='open', ears=0., tail=((-9, 1, 0), (-18, -6, 0), (-26, -15, 2), (-32, -22, 3)),
            paws=None, hind=((-22, 0, 10), (-17, 0, -10)), hackles=1., rakes=(), robin=False):
    """`hackles`: how far his back stands on end; `ears`: laid back (1) or pricked (0); `rakes`: the air his claws have just gone through, from, to and round what."""
    hips, trunk, chest, pts, spine, _ = prowler(clay, COAT, SHAG, CLAW, hip, pitch, roll, puff, neck, tail, paws, hind, 32, .82, .76, (6.5, 4.4, 5, 3.6, .8), (-8, 10))
    clay.ball(chest.to(-3, 4, 0), (15 + puff, 12.5 + puff, 13.5 + puff), SHAG)
    top = trunk.r @ np.array((-.35, .94, 0))
    ridge = [mix(pts[2], pts[3], .7), np.array(pts[1]) + (-3, 1, 0), chest(-4, 9, 0), trunk(12, 7, 0), hips(-4, 5, 0)]
    thick = np.add((4, 8, 8.5, 6, 2), hackles)
    clay.limb([np.array(p, float) + top * (1 + hackles) for p in ridge], tuple(thick), MANE)
    for n, x in enumerate(np.linspace(.1, 3.8, 13)):  # his hair, lock by lock, no two of a length
        q, f = min(int(x), 3), x % 1
        long = (11, 16, 12, 18, 13, 17, 12, 15, 11, 14, 10, 12, 8)[n] * (.45 + .45 * hackles)
        way = trunk.r @ np.array((-1 + .4 * hackles, .3 + .4 * hackles, 0)) * long
        p = mix(ridge[q], ridge[q + 1], f) + top * (thick[q] * (1 - f) + thick[q + 1] * f - 3 + hackles) + (0, 0, 3 - 6 * (n % 2))
        clay.limb([p - way * .3, p + way * .4, p + way], (6, 4.2, .6), MANE.like(base=n % 2))
    for x, k, long in ((1.3, -1, 9), (1.7, 1, 9), (2.1, -1, 11), (2.4, 1, 10), (2.8, -1, 12), (3, 1, 11), (3.6, 0, 14)):  # and his brush, that ends in a point
        q, f = int(x), x % 1
        way = np.array(spine[q + 1] - spine[q])
        way = way / np.linalg.norm(way)
        out = np.array((-way[1], way[0], 0)) * k
        p, off = mix(spine[q], spine[q + 1], f) + out * 3, max(0, 2.7 - x) * .5
        clay.limb([p, p + (way + out * off) * long * .5, p + (way + out * (off - .15)) * long], (4.4, 3, .6), SHAG.like(rag=None, group='brush'))
    h = Joint(pts[3], 1.16 * turned(yaw=look, pitch=-nod)).to(5, 3, 0)  # a head too big for any wolf there is
    clay.ball(h.to(-5, -2, 0), (9, 11, 11.5), SHAG)
    clay.ball(h, (9.4, 8.4, 8.8), GRIZZLED)
    clay.limb([h(3, -1, 0), h(10, -3, 0), h(16.5, -3.6, 0)], (7.4, 5.6, 4.4), WHITE.like(group='muzzle'))
    clay.limb([h(17.5, .4, 0), h(19, -.8, 0), h(19.4, -2.4, 0)], (1.5, 2.3, 1.7), Skin('ink', 0, (.72,)))
    j = h.to(1, -5.6, 0, pitch=-jaw)
    clay.limb([j(0, 0, 0), j(8, -1.6, 0), j(14, -1.4, 0)], (6, 5, 3.8), WHITE.like(group='wolfjaw', base=2))
    if jaw > .2:
        clay.limb([h(3, -4, 0), h(10, -4.8 - jaw * 2.2, 0), h(16, -5.2 - jaw * 4.2, 0)], (4.8, 4.2 + jaw * 2.2, 2.3 + jaw * 2.2), Skin('wine', 0, (.5,), group='wolfmaw'))
        clay.limb([j(5, 1.4, 0), j(10, 2.6, 0), j(14.5, 2.2, 0)], (2.2, 2, 1.2), Skin('wine', 2, (.4,)))
    for k in (1, -1):
        base = h(-3, 6, 5.4 * k)
        tip = h(-3 - 11 * ears, 18 - 9 * ears, 8 * k) if k < 0 else h(-3 - 10 * ears, 15 - 8 * ears, 8 * k)  # the near one is torn: half of it is somewhere in the forest
        clay.limb([base, mix(base, tip, .55), tip], (4.2, 3.2, .7) if k < 0 else (4.2, 3.4, 2.2), COAT.like(base=1, group='ear%d' % k))
        clay.limb([mix(base, tip, .2) + h.r @ np.array((2.4, 0, .6 * k)), mix(base, tip, .72) + h.r @ np.array((1.6, 0, .3 * k))], (2, .8), Skin('oldwolf', 0, (.5,), group='inear%d' % k))
        if k > 0:
            clay.limb([tip + h.r @ np.array((-1.6, .4, 0)), tip + h.r @ np.array((-3.4, 3.2, 0))], (1.2, .5), COAT.like(base=1, group='ear1'))
        clay.limb([h(-1, 5.4, 6 * k), h(5, 6, 5 * k), h(9, 3.4, 3.6 * k)], (2.4, 2.4, 1), GRIZZLED.like(base=1, group='wolfbrow%d' % k))
        for f, long in ((14, 4 if k > 0 else 3.2), (10, 2.2)):
            clay.limb([h(f, -5.4, 3.2 * k), h(f + .4, -5.4 - long, 3.4 * k)], (1.3 if long > 3 else 1.1, .45), FANG)
        if jaw > .2:
            clay.limb([j(12.6, .8, 2.6 * k), j(12.9, 5, 2.7 * k)], (1.2, .45), FANG)
    clay.face(h(7, .8, 8), WOLF_EYES[eye], WOLF_EYE, near=6)
    if look > .3 and not away:  # he looks straight at you
        clay.face(h(8.4, .8, -5.2), WOLF_EYES[eye], WOLF_EYE, near=5, flip=True)
    root = trunk(17, 10, 9)
    way = trunk.r @ np.array((-.62, 1, .3))
    end = root + way / np.linalg.norm(way) * 19
    clay.limb([root, end], (1.2, 1.2), Skin('timber', 2, (-.1, .4), group='arrow'))
    clay.face(end, LEAVES, dict(KEY, v=C('leaf', 3), V=C('leaf', 2), y=C('flame', 1), t=C('plaster', 3), **{'2': C('timber', 3)}), near=14, mid=(3, 6))
    if robin:
        clay.face(end + (0, 7, 0), ROBIN, dict(KEY, **{'2': C('timber', 2), 'r': C('hair', 2), 'o': C('flame', 1)}), near=16, mid=(3, 6))
    for blow in rakes:
        rake(clay, *blow)


GROUND = 7 / np.cos(.6)  # what a beast's stride of 7 px on the screen is along its own body


def tread(u, at, side, high=7.):
    """A paw of a beast that walks, at `u` of the walk's six: three pictures on the ground, going back just as fast as the beast goes on, then three in the air."""
    u = u % 6
    if u <= 3:
        return at + GROUND * (1.5 - u), 0, side
    return at + GROUND * (u - 4.5), np.sin(np.pi * (u - 3) / 3) * high, side


def pawed(o, up, down):
    """Which paw is lifted: the one on the side of the screen he goes to, where nothing hides it."""
    return tuple((p[0], p[1], p[2] * k) for k, p in ((1, up if o > 0 else down), (-1, down if o > 0 else up)))


def wolf_pose(anim, i, away):
    o = 1 if away else -1
    if anim == 'idle':  # he breathes like a bellows and does not take his eyes off you
        b = (0, .8, 1.2, .6)[i]
        return dict(hip=(-18, 33 - .5 * b, 0), puff=b, neck=((11, 3, 0), (21, 4 + .4 * b, 0), (30, 1 + b, 0)), nod=.14, look=.26 * o, jaw=(0, 0, .12, .08)[i], ears=(.1, 0, 0, .25)[i], hackles=1 + .14 * b,
                    paws=((21, 0, 12), (14, 0, -12)), hind=((-25, 0, 11), (-17, 0, -11)), tail=((-9, 1, 0), (-18, -6, 0), (-26, -15, 2 + b), (-32, -22 + b, 3 + 2 * b)))
    if anim == 'walk':  # head low, one shoulder after the other: hind right, fore right, hind left, fore left
        b, side = (0, -1.6, .8)[i % 3], (1, 1.6, .4, -1, -1.6, -.4)[i]
        return dict(hip=(-18, 32 + b, side), pitch=(.02, -.03, .05)[i % 3], roll=side * .05, paws=(tread(i + 4.5, 17, 11), tread(i + 1.5, 17, -11)), hind=(tread(i, -21, 10), tread(i + 3, -21, -10)), hackles=(.7, .9, .6)[i % 3], ears=.35,
                    neck=((11, 2, 0), (21, 2 - b * .5, 0), (31, -2 - b, 0)), nod=(.16, .22, .12)[i % 3], look=.12 * o, tail=((-9, 1, side), (-19, -4, side * 3), (-28, -11 + b, -side), (-35, -16 - b, -side * 3)))
    if anim == 'windup':  # he gathers: his chest goes to the ground, his weight on his haunches, bristling from nose to tail
        back = dict(ears=1, look=.12 * o, hind=((-31, 0, 12), (-25, 0, -12)))
        return [dict(back, hip=(-22, 31, 0), pitch=-.14, neck=((10, 2, 0), (19, 2, 0), (28, 0, 0)), nod=.16, jaw=.12, hackles=1.3, paws=((17, 0, 14), (16, 0, -14)), tail=((-9, 5, 0), (-19, 7, 0), (-28, 5, 0), (-34, 0, 0))),
                dict(back, hip=(-29, 32, 0), pitch=-.34, neck=((8, 4, 0), (15, 6, 0), (23, 6, 0)), nod=.02, jaw=.42, eye='wide', hackles=1.8, paws=((17, 0, 15), (17, 0, -15)), puff=1, tail=((-9, 7, 0), (-19, 12, 0), (-27, 18, 0), (-32, 26, 0))),
                dict(back, hip=(-32, 33, 0), pitch=-.42, neck=((7, 5, 0), (13, 8, 0), (21, 9, 0)), nod=-.04, jaw=.62, eye='wide', hackles=2.3, paws=((16, 0, 15), (16, 0, -15)), puff=1.8, tail=((-9, 8, 0), (-18, 15, 0), (-25, 23, 0), (-29, 33, 0)))][i]
    if anim == 'attack':  # and lets go: all of him, behind his teeth and one paw
        a, b, c, by = (14, 84, 20 * o), (56, 60, 18 * o), (64, 4, 18 * o), (16, 36, 12 * o)
        return [dict(hip=(-11, 36, 0), pitch=.1, neck=((12, 3, 0), (23, 4, 0), (33, 2, 0)), nod=.16, look=.1 * o, jaw=.8, eye='wide', ears=1, hackles=1.8, paws=pawed(o, (43, 63, 18), (36, 22, 13)), hind=((-38, 3, 11), (-33, 0, -11)), rakes=((a, b, by),), tail=((-10, 4, 0), (-21, 7, 0), (-31, 10, 0), (-40, 14, 0))),
                dict(hip=(-9, 29, 0), pitch=-.24, neck=((12, 1, 0), (22, -1, 0), (30, -5, 0)), nod=.2, look=.1 * o, jaw=.7, eye='wide', ears=1, hackles=1.5, paws=pawed(o, (47, 0, 18), (31, 0, 13)), hind=((-28, 0, 11), (-33, 0, -11)), rakes=((b, c, by),), tail=((-9, 7, 0), (-18, 14, 0), (-27, 21, 0), (-34, 28, 0))),
                dict(hip=(-10, 27, 0), pitch=-.27, neck=((12, 0, 0), (21, -2, 0), (29, -6, 0)), nod=.3, look=.1 * o, jaw=.08, ears=1, hackles=1.2, paws=pawed(o, (45, 0, 18), (31, 0, 13)), hind=((-28, 0, 11), (-33, 0, -11)), tail=((-9, 4, 0), (-20, 6, 0), (-30, 7, 0), (-39, 7, 0))),
                dict(hip=(-14, 31, 0), pitch=-.06, neck=((11, 2, 0), (21, 3, 0), (30, 1, 0)), nod=.2, look=.2 * o, jaw=.12, ears=.6, hackles=1, paws=((23, 0, 12), (20, 0, -12)), hind=((-26, 0, 11), (-24, 0, -11)))][i]
    if anim == 'hurt':
        return dict(hip=(-25, 31, 0), pitch=.24, roll=.16, neck=((5, 9, 0), (8, 18, 0), (15, 22, 0)), nod=-.3, look=.5 * o, jaw=.45, eye='ouch', ears=1, hackles=1.6, paws=((12, 9, 15), (13, 0, -12)), hind=((-29, 0, 12), (-22, 0, -12)), tail=((-8, -4, 0), (-15, -13, 0), (-21, -21, 2), (-24, -25, 4)))
    if anim == 'roar':  # he howls, and the forest answers
        up = dict(look=.1 * o, eye='shut', paws=((12, 0, 12), (13, 0, -12)), hind=((-16, 0, 13), (-14, 0, -13)))
        return [dict(hip=(-19, 24, 0), pitch=.04, neck=((9, 3, 0), (15, 4, 0), (22, 0, 0)), nod=.5, look=.1 * o, eye='shut', ears=1, hackles=1.1, puff=1.5),
                dict(up, hip=(-20, 21, 0), pitch=.5, neck=((3, 12, 0), (6, 24, 0), (9, 34, 0)), nod=-1.0, jaw=.42, ears=1.1, hackles=1.4, puff=1.6, tail=((-9, -2, 0), (-19, -7, 0), (-28, -8, 3), (-35, -3, 5))),
                dict(up, hip=(-20, 20, 0), pitch=.54, neck=((2, 12, 0), (5, 25, 0), (7, 36, 0)), nod=-1.12, jaw=.5, ears=1.2, hackles=1.7, puff=2, tail=((-9, -2, 0), (-19, -7, 0), (-28, -6, 3), (-34, 2, 5)))][i]
    k = .5 if away else -1
    rest = dict(ears=.9, hackles=.2, paws=((30, 0, 13), (30, 0, -8)), hind=((-4, 0, 17), (-8, 0, -15)))
    return [dict(hip=(-20, 27, 0), pitch=.12, roll=.1, neck=((7, 8, 0), (13, 15, 0), (21, 17, 0)), nod=.1, look=.3 * o, jaw=.35, eye='ouch', ears=1, hackles=1.2, paws=((16, 0, 14), (15, 0, -12))),
            dict(hip=(-19, 25, 0), pitch=-.3, neck=((10, 2, 0), (18, 3, 3 * k), (26, 1, 7 * k)), nod=.3, look=.3 * o, jaw=.12, eye='half', ears=.8, hackles=.7, paws=((24, 0, 14), (26, 0, -12))),
            dict(rest, hip=(-17, 15, 0), pitch=-.06, neck=((10, 1, 0), (18, 0, 6 * k), (25, -3, 14 * k)), nod=.2, look=.5 * o, eye='half', tail=((-8, -2, 2), (-16, -8, 5), (-23, -11, 10), (-28, -11, 16))),
            dict(rest, hip=(-17, 13, 0), neck=((10, -1, 0), (18, -4, 7 * k), (24, -7, 17 * k)), nod=.1, look=.6 * o, eye='half', tail=((-8, -2, 3), (-15, -7, 7), (-21, -9, 13), (-24, -9, 20))),
            dict(rest, hip=(-17, 12.5, 0), neck=((10, -1, 0), (18, -5, 7 * k), (24, -8, 18 * k)), nod=.06, look=.6 * o, eye='shut', puff=.6, tail=((-8, -2, 3), (-15, -7, 7), (-20, -8, 14), (-21, -8, 22))),
            dict(rest, hip=(-17, 12, 0), neck=((10, -1, 0), (18, -5, 7 * k), (24, -8, 18 * k)), nod=.06, look=.6 * o, eye='shut', robin=True, tail=((-8, -2, 3), (-15, -7, 7), (-20, -8, 14), (-21, -8, 22)))][i]


# ---- Hollowmother: all limbs and hunger. On her arm she rocks a swaddling cloth; there is nothing in it -------------------------------------------
HAG = Skin('hagash', 1, (-.3, .12, .5, .86), grain=fur(1.5, 8, .22, 4), group='hag')
RIB = Skin('hagash', 2, (-.2, .4, .85), group='rib')
SKULL = Skin('moult', 1, (-.45, -.05, .35, .78), group='skull')
TINE = Skin('moult', 0, (-.3, .15, .6, .92), group='tine', over=lambda clay, cel, m, v: cel.fill(m & (v > .62) & (clay.ly > 7), 'frost', 4))
LANK = Skin('hagash', 1, (.05, .55, .92), grain=fur(1.3, 14, .3, 4), group='lank', line=0)
SHAWL = Skin('shroud', 0, (.1, .62, 2), over=lambda clay, cel, m, v: cel.shade(m & (clay.facet == 1), -1))
LINEN = Skin('moult', 0, (-.3, .15, .6, .95), group='linen', over=lambda clay, cel, m, v: cel.shade(m & (np.mod(clay.ly + .6 * clay.lx, 5) < 1), -1))
HOOF = Skin('hagash', 0, (.45, 2))
WOVEN = (260, 1000)  # points enough for an edge without a notch
SOCKET = {'open': ['kk...', 'kkkk.', '.kkkk', '..kk.'], 'wide': ['kk...', 'kkkk.', '.kkEk', '..kk.']}
MOON = ['.YYG.', 'YG...', 'YG...', 'GG..g', '.Ggg.']


def scored(clay, cel, m, v):
    """What her claws leave in the air: the cold that is in her."""
    tone = 1 + (clay.lx > .4).astype(int) + (clay.lx > .75)
    cel.fill(m, 'soul', tone)
    cel.glow = np.where(m, C('soul', 0) + tone, cel.glow)


def hollow(clay, cel, m, v):
    """There is nothing in her but a cold light."""
    x, y, _ = clay.see(clay.heart)
    d = np.hypot(clay.x - x, (clay.y - y) * .8)
    cel.fill(m, 'hagash', 0)
    for tone, r in enumerate((1.7, 1.2, .8, .42)):
        ring = m & (d < clay.cold * r)
        cel.fill(ring, 'soul', tone)
        cel.glow = np.where(ring, C('soul', tone + 1), cel.glow)


def reach(a, b, l1, l2, way):
    """Two bones, `l1` and `l2` long, from `a` towards `b`, bent the way `way`: where their joint is, and where they end."""
    a, b, way = (np.array(p, float) for p in (a, b, way))
    d = b - a
    n = np.linalg.norm(d)
    d, n = d / n, min(n, (l1 + l2) * .995)
    x = (l1 * l1 - l2 * l2 + n * n) / (2 * n)
    out = way - d * (way @ d)
    return a + d * x + out / np.linalg.norm(out) * np.sqrt(max(0, l1 * l1 - x * x)), a + d * n


def talon(clay, at, aim, spread):
    """Her hand: four long fingers the frost has blackened, and what they end in."""
    at, aim, to_us = np.array(at, float), np.array(aim, float) / np.linalg.norm(aim), clay.view[2]
    out = np.cross(aim, to_us)
    out = out / max(1e-6, np.linalg.norm(out))
    skin = HAG.like(group='talon', base=0, grain=None)
    clay.ball(Joint(at + aim * 1.5), (3, 3, 3), skin)
    for n, k in enumerate((-1.5, -.5, .5, 1.5)):
        way = aim + out * k * .5 * spread
        a = at + aim * 2.4 + out * k * 1.6
        b = a + way * (4.4 + (n % 3 > 0)) + to_us * 1.6
        c = b + way * 4.4 - to_us
        clay.limb([a, b, c], (1.6, 1.5, 1.1), skin.like(group=None))
        clay.limb([c + way * .6, c + way * 2.4 - to_us, c + way * 4 - to_us * 2 - (0, .8, 0)], (1.1, .8, .3), CLAW)


def deer(clay, h, jaw, eye, sway):
    """A doe's skull with a stag's horns, one of them broken; a moon hangs from the other, as over a cradle."""
    clay.ball(h.to(-1, 1, 0), (6, 5.2, 4.8), SKULL)
    clay.limb([h(2, 1, 0), h(9, .2, 0), h(16, -1.4, 0), h(20.5, -2.8, 0)], (4.3, 3.1, 2.2, 1.6), SKULL)
    j = h.to(-1, -4.2, 0, pitch=-jaw)
    clay.gullet = h(4, -3 - jaw * 2, 0)
    if jaw > .2:
        clay.limb([h(2, -2.6, 0), h(8, -3 - jaw * 3, 0)], (3, 2 + jaw * 2), Skin('soul', 0, (.75,), group='throat', over=chilled))
    for k in (1, -1):
        clay.limb([h(0, -1.8, 4.6 * k), h(6, -1.8, 4.2 * k), h(12, -2.4, 2.4 * k)], (1.3, 1.4, .8), SKULL)
        clay.limb([j(0, 0, 3.6 * k), j(9, -1.2, 2.4 * k), j(19, -.8, .7 * k)], (1.8, 1.3, .9), SKULL.like(group='shank', base=0))
        for f in (9, 11.5, 14, 16.5):
            clay.limb([h(f, -3.2, 2.1 * k), h(f, -5.6, 2.2 * k)], (.9, .5), SKULL.like(group=None, base=2))
        clay.face(h(4.4, 1.6, 4.4 * k), SOCKET[eye], KEY, near=5 if k > 0 else 2, flip=k < 0)
        beam = [h(-4, 4.4, 3 * k), h(-10, 10, 11 * k), h(-15, 15, 20 * k), h(-18, 23, 27 * k), h(-22, 34, 28 * k)]
        tines = [(h(-5, 6, 5 * k), h(2, 14, 7 * k)), (beam[1], h(-21, 23, 12 * k)), (beam[2], h(-28, 27, 20 * k)), (beam[3], h(-20, 30, 37 * k))]
        if k > 0:  # the one that broke
            beam, tines = beam[:2] + [mix(beam[1], beam[2], .75)], tines[:2]
        clay.limb(beam, (2.1, 1.9, 1.6, 1.3, .4) if k < 0 else (2.1, 1.9, 1.8), TINE)
        for a, b in tines:
            clay.limb([a, mix(a, b, .5) - clay.view[1] * 1.5, b], (1.5, 1.2, .4), TINE)
        if k < 0:
            slip = [round(sway * y / 8) for y in range(9)]
            side = max(abs(s) for s in slip) + 1
            clay.face(mix(beam[2], beam[3], .4), [''.join('s' if x == side + 1 + s else '.' for x in range(2 * side + 3)) for s in slip] + ['.' * (side - 1 + slip[-1]) + r + '.' * (side - 1 - slip[-1]) for r in MOON],
                      dict(KEY, s=C('moult', 0)), near=9, mid=(side + 1, 0))
    clay.face(h(19.6, -.6, 0), ['.k', 'kk', 'k.'], KEY, near=4)


def sling(clay, chest, a, b):
    """The cloth she wears across her for a child, from `a` to `b`: it is empty, and one sees it at the end where a face should be."""
    band = LINEN.like(group='band', over=None, base=0)
    clay.limb([chest(-4, 14, 7), chest(5, 13, 8), mix(chest(11.5, 5, 6), a, .4), a], (1.4, 1.5, 1.6, 2), band)
    clay.limb([b, mix(chest(6, -2, -13), b, .5), chest(-5, 6, -12)], (1.8, 1.5, 1.4), band)
    clay.limb([a, mix(a, b, .3), mix(a, b, .7), b], (4.2, 5, 4.4, 2.2), LINEN)
    clay.face(mix(a, b, .02), ['.WWWW.', 'WkkkkW', 'BkkKkB', 'BkKKkB', '.BkkB.'], dict(KEY, W=C('moult', 3), B=C('moult', 1)), near=8)


def hollowmother(clay, away, hip=(0, 42, 0), lean=.5, arch=None, twist=0., roll=0., neck=(9, 9, 0), nod=.8, look=0., jaw=.06, eye='open', right=(10, 23, 32), left=(24, 47, 2), aims=(None, None), spread=(.6, .8),
                 elbows=((-1, .1, .6), (-.2, -.8, -1)), feet=((9, 0, 9), (-7, 0, -9)), knees=(1, .3, .14), light=4., rakes=(), sway=0., cloth=None, hair=0.):
    """`lean`: how far her back bends, `arch` how far her ribs go on from there; `right`, `left`: her wrists, `aims` where the fingers point, `elbows` and `knees` which way they bend; `light`: how big the cold in her ribs is;
    `cloth`: the two ends of what she carries, if it doesn't hang; 'held' along her arm; `hair`: how far it swings; None, it has fallen forward and one sees her back."""
    clay.cold = light
    pelvis = Joint(hip)
    trunk = pelvis.to(0, 0, 0, pitch=-lean * .6, yaw=twist, roll=roll)
    chest = trunk.to(0, 25, 0, pitch=-(lean * .5 if arch is None else arch))
    clay.heart = chest(2, -1, 0)
    clay.lamp = [round(k) for k in clay.see(clay.heart)[:2]] + ['cold' if light > 2 else 'dead']
    clay.ball(pelvis, (6.6, 5.6, 8.4), HAG)
    clay.limb([chest(-1, -8, 0), trunk(-1, 10, 0), pelvis(0, 1, 0)], (5, 3.8, 6), HAG.like(base=0))
    back = [pelvis(-4, 1, 0), trunk(-4.4, 10, 0), chest(-7.4, -5, 0), chest(-7.6, 5, 0), chest(-4, 13, 0)]
    clay.limb(back, (3, 2.6, 2.6, 2.6, 2.6), HAG)
    for x in np.linspace(.1, 3.9, 11):  # one can count them
        p, q = np.array(mix(back[int(x)], back[min(4, int(x) + 1)], x % 1)), (trunk if x < 2 else chest).r @ np.array((-2.6, .4, 0))
        clay.ball(Joint(p + q), (2, 1.6, 1.8), RIB.like(group='spine'))
    clay.ball(chest.to(.6, .5, 0), (7, 12, 8.8), Skin('hagash', 0, over=hollow, group='void'))
    for n in range(4):
        u, w, d = -9 + 6 * n, (9, 11, 11.4, 9.6)[n], (7.6, 9.4, 9.6, 8)[n]
        for k in (1, -1):
            clay.limb([chest(-d, u + 2.8, 1.2 * k), chest(-d * .4, u + 2.8, w * .9 * k), chest(d * .4, u + .4, w * k), chest(d * .95, u - 2, w * .5 * k), chest(d, u - 1.8, 1.4 * k)], (1.2, 1.3, 1.2, 1.1, .9), RIB)
    clay.limb([chest(8, -10, 0), chest(10, 1, 0), chest(7.6, 11, 0)], (1, 1.2, 1.5), RIB)
    low = max(2., hip[1] - 31)
    bell(clay, pelvis(0, 4, 0), (hip[0] - 1, low, hip[2]), (7, 9), (12, 13), SHAWL, 7, .2, torn=.9, phase=sway * .3, cloth=WOVEN)
    bell(clay, chest(-3, 15, 0), chest(-6, -12, 0), (5, 7), (9, 16), SHAWL, 9, .16, .95, 2 * np.pi - .95, .8, sway * .3, .8, WOVEN)
    for n, (k, at, way) in enumerate(((1, right, elbows[0]), (-1, left, elbows[1]))):
        skin = HAG.like(group='arm%d' % n)
        shoulder = chest(1, 9.5, 13.5 * k)
        clay.limb([chest(4, 11, 2 * k), chest(2, 12, 8 * k), shoulder], (1.8, 2, 3.4), HAG)
        elbow, wrist = reach(shoulder, at, 27, 28, way)
        clay.limb([shoulder, mix(shoulder, elbow, .3), mix(shoulder, elbow, .7), elbow], (3.4, 2.9, 1.9, 2.2), skin)
        clay.ball(Joint(elbow), (2.6, 2.6, 2.6), skin)
        clay.limb([elbow, mix(elbow, wrist, .25), mix(elbow, wrist, .75), wrist], (2.2, 2.5, 1.4, 1.7), skin)
        for long, q in ((7, 0.), (6, .12)):  # hair at her elbows
            p, w = np.array(mix(elbow, wrist, q)), np.array(elbow - mix(shoulder, wrist, .5)) + (0, -3, 0)
            clay.limb([p, p + w / np.linalg.norm(w) * long], (2.2, .4), skin)
        talon(clay, wrist, aims[n] or np.array(wrist - elbow) / 28 + (.15, -.25, 0), spread[n])
    if cloth == 'held':
        cloth = np.array(mix(elbow, wrist, .28)) + (2, 5, 0), np.array(mix(elbow, wrist, .98)) + (2, 4, 0)
    sling(clay, chest, *(cloth or (chest(11, -6, -8) + (0, -4, 0), chest(11, -8, 5) + (0, -6 + sway * .5, 0))))
    for n, (k, (f, u, s)) in enumerate(zip((1, -1), feet)):
        skin = HAG.like(group='leg%d' % n)
        sole, top = np.array((f, 2 + u, s), float), pelvis(0, -1, 6 * k)
        knee, hock = reach(top, sole + (-7, 12, 0), 21, 20, (knees[0], knees[1], knees[2] * k))
        clay.limb([top, mix(top, knee, .35), knee], (4.4, 3.8, 2.3), skin)
        clay.ball(Joint(knee), (2.7, 2.7, 2.7), skin)
        clay.limb([knee, mix(knee, hock, .3), hock], (2.3, 2.5, 1.6), skin)
        clay.limb([hock, mix(hock, sole, .5), sole + (0, 2, 0)], (2.3, 1.5, 2), skin)
        for t in (-1, 1):
            clay.limb([sole + (0, 1.6, 1.3 * t), sole + (4, -1, 1.7 * t)], (2, 1.6), HOOF)
    base = chest(1, 13, 0)
    top = base + np.array(neck, float)
    clay.limb([chest(-2, 9, 0), mix(base, top, .5) + np.array((-.5, -1, 0)), top], (3.6, 2.8, 2.6), HAG.like(group='neck'))
    h = Joint(top, turned(yaw=look, pitch=-nod)).to(3, 1, 0)
    for s, long in ((-5, 13), (-3.4, 8), (-1.6, 15), (0, 10), (1.6, 16), (3.4, 9), (5, 14)) if hair is not None else ():
        fall = chest(-11, 3, s * 1.9)
        clay.limb([h(-4, 3 - .12 * s * s, s), mix(h(-7, 0, s), chest(-6, 16, s * 1.4), .6), chest(-9, 11, s * 1.7), fall, fall + (-1 - hair * 3, -long, 0)], (2.1, 2, 2, 1.8, .4), LANK)
    deer(clay, h, jaw, eye, sway)
    for blow in rakes:
        rake(clay, *blow, RAKE.like(over=scored))


CUP = (.3, .5, 1)  # her hand round what it carries


def mother_pose(anim, i, away):
    o = 1 if away else -1
    if anim == 'idle':  # one arm hangs; the other rocks, and she looks at what it holds
        b = (0, .7, 1, .5)[i]
        return dict(hip=(0, 42 - b, 0), lean=.5 + .02 * b, nod=.8 - .04 * b, light=(3.6, 4.4, 5.2, 4.4)[i], right=(10, 23 - b, 32), left=(24 + (0, 1, 0, -1)[i], 47 - b, 2 + (0, 2, 0, -2)[i]), aims=(None, CUP), sway=(0, 1.4, 0, -1.4)[i], cloth='held')
    if anim == 'walk':  # carrying it
        go = i / 6 * 2 * np.pi
        step = lambda p, s: (2 + 15 * np.cos(go + p), max(0, -np.sin(go + p)) * 9, s)
        b, side = (0, -2.5, .8)[i % 3], (1, 1.5, .4, -1, -1.5, -.4)[i]
        return dict(hip=(0, 40 + b, side), lean=.64, roll=.04 * side, twist=.12 * np.sin(go), neck=(11, 7, 0), nod=.72, feet=(step(0, 8), step(np.pi, -8)), right=(18 - 17 * np.cos(go), 20 + b, 25), left=(27, 43 + b, 3), aims=(None, CUP), sway=2 * np.sin(go), light=4, cloth='held', hair=1)
    if anim == 'windup':  # she unfolds, all of her, bends over you, and her claws hang where they will fall
        over = dict(neck=(10, 7, 0), aims=((.6, -1, .1), (.6, -1, -.1)), elbows=((-.5, 1, .7), (-.5, 1, -.7)), spread=(1.3, 1.3))
        return [dict(hip=(-4, 31, 0), lean=.95, neck=(11, 4, 0), nod=.95, right=(22, 30, 14), left=(25, 32, -10), aims=(None, CUP), light=3, cloth='held'),
                dict(over, hip=(-5, 42, 0), lean=.2, arch=.5, nod=.7, jaw=.3, right=(10, 70, 46), left=(32, 72, -26), light=7, sway=2, hair=-1),
                dict(over, hip=(-7, 48, 0), lean=-.2, arch=.56, nod=.6, jaw=.6, eye='wide', right=(4, 90, 50), left=(41, 92, -26), light=11, sway=1, hair=.5)][i]
    if anim == 'attack':
        marks = lambda *p: (tuple((f, u, s * o) for f, u, s in p),)
        return [dict(hip=(2, 43, 0), lean=.42, neck=(10, 8, 0), nod=.6, jaw=.7, eye='wide', right=(42, 66, 20), left=(42, 66, -20), light=9, spread=(1.2, 1.2), rakes=marks((16, 112, 30), (46, 62, 21), (10, 62, 17)), sway=3, hair=2),
                dict(hip=(4, 34, 0), lean=.85, neck=(12, 4, 0), nod=.55, jaw=.75, eye='wide', right=(39, 15, 14), left=(41, 15, -14), light=8, spread=(1.2, 1.2), rakes=marks((44, 74, 21), (45, 12, 14), (8, 48, 16)), sway=3, hair=2),
                dict(hip=(4, 33, 0), lean=.88, neck=(12, 3, 0), nod=.6, jaw=.35, right=(36, 15, 14), left=(38, 15, -15), light=6, spread=(1.2, 1.2), sway=-1),
                dict(hip=(1, 38, 0), lean=.64, neck=(10, 7, 0), nod=.75, right=(22, 20, 24), left=(28, 32, -14), light=5, sway=-1)][i]
    if anim == 'hurt':
        return dict(hip=(-4, 41, 0), lean=-.02, roll=.12, twist=.3, neck=(2, 11, -3), nod=.1, look=.4 * o, jaw=.5, eye='open', right=(0, 52, 42), left=(16, 72, -34), light=2, sway=-2, spread=(1, 1), hair=-2)
    if anim == 'roar':  # folded on the floor; then on all fours, her elbows over her back; then she screams
        four = dict(hip=(-24, 25, 0), right=(19, 7, 28), left=(20, 7, -30), elbows=((-.4, 1, .5), (-.4, 1, -.5)), feet=((-24, 0, 15), (-32, 0, -15)), aims=((1, -.3, .3), (1, -.3, -.3)), spread=(1.3, 1.3))
        return [dict(hip=(-10, 17, 0), lean=1.35, neck=(9, -2, 0), nod=.7, right=(14, 8, 16), left=(16, 8, -14), feet=((0, 0, 12), (-4, 0, -12)), light=2.4, eye='open'),
                dict(four, lean=1.6, neck=(11, 4, 0), nod=.4, jaw=.3, light=6, sway=2),
                dict(four, hip=(-24, 27, 0), lean=1.4, neck=(9, 9, 0), nod=-.05, jaw=.85, eye='wide', light=10, sway=-2, hair=1)][i]
    lies = dict(hip=(-18, 9, 0), lean=2.1, arch=.15, neck=(10, -3, 3), nod=.2, look=.75, right=(25, 3, 26), left=(38, 3, -8), elbows=((-1, .1, .6), (-1, .3, -.3)), aims=((1, 0, -.4), (1, 0, .5)), feet=((-4, 0, 16), (-12, 0, -13)), knees=(1, .6, .5), hair=None,
                cloth=((22, 6, 18), (7, 5, 20)))
    return [dict(hip=(-4, 40, 0), lean=.05, roll=.1, neck=(4, 11, 0), nod=.2, look=.3 * o, jaw=.6, eye='open', right=(4, 46, 40), left=(18, 60, -30), light=3, sway=-2),
            dict(hip=(-2, 23, 0), lean=.5, neck=(9, 5, 0), nod=1., right=(12, 16, 25), left=(24, 30, 2), aims=(None, CUP), feet=((-16, 0, 9), (-18, 0, -9)), knees=(.4, -1, .2), light=4.4, sway=1.4, cloth='held'),
            dict(hip=(-8, 13, 0), lean=1., neck=(10, 1, 0), nod=1., right=(18, 7, 18), left=(24, 15, 0), aims=(None, CUP), feet=((-14, 0, 12), (-18, 0, -11)), knees=(.6, -.6, .5), light=3.4, cloth='held'),
            dict(lies, light=2.8, sway=1.4), dict(lies, light=1.6, sway=-1), dict(lies, light=0, eye='open')][i]


# ---- the Bone Abbot: he has said the office for the kings so long that the wax stands on his shoulders, and they have begun to answer ------------
def bordered(front, hem=.92):
    """A cope's bands of dull gold, the cross on its back; its lining is a tone down."""
    def over(clay, cel, m, v):
        a, t = clay.lx, clay.ly
        cel.shade(m & (clay.facet == 1), -1)
        off, back = np.minimum(np.abs(a - front), np.abs(2 * np.pi - a - front)), np.abs(a - np.pi)
        gold = (t > hem) & (t < hem + .035) | (off < .1) | (back < .1) & (t > .2) & (t < .62) | (back < .36) & (np.abs(t - .33) < .025)
        cel.fill(m & gold, 'tarnish', 1 + (v > -.15) + (v > .35) + (v > .85))
    return over


def mitred(clay, cel, m, v):
    """lx: -1..1 across it, ly: 0..1 up it: its edges, its bands and the flame worked on them."""
    s, u = clay.lx, clay.ly
    gold = (np.abs(s) > .84) | (u < .17) | (np.abs(s) < .13) | (np.abs(s) < .42 * np.clip((.8 - u) / .3, 0, 1) * np.clip((u - .28) / .1, 0, 1))
    cel.shade(m & (clay.facet == 1), -2)
    cel.fill(m & gold & (clay.facet == 0), 'tarnish', 1 + (v > -.3) + (v > .25) + (v > .75))
    cel.fill(m & (np.abs(u - .1) < .035) & (np.mod(s * 4, 1) < .45), 'tarnish', 0)


COPE = Skin('shroud', 0, (-.2, .22, .66, .94), group='cope')
COWL = Skin('shroud', 0, (.12, .7), over=lambda clay, cel, m, v: cel.fill(m & (clay.facet == 1), 'ink', 0))
ALB = Skin('moult', 0, (-.1, .4, .82))
AMICE = Skin('shroud', 0, (.3, .8, 2), group='amice')
IVORY = Skin('moult', 1, (-.3, .1, .5, .85), group='ivory')
MITRE = Skin('shroud', 1, (.0, .5, .9), over=mitred)
WAX = Skin('moult', 3, (.05, .6), group='wax', line=2)
DARK = Skin('shroud', 0, (2,))
BRONZE = Skin('tarnish', 1, (-.1, .3, .65, .9), group='bell')
VOTIVE = {'3': (C('votive', 1), C('votive', 2)), '4': (C('votive', 3), C('votive', 3)), '5': (C('votive', 4), C('votive', 4))}
WICKS = [['.3.', '.4.', '343', '454', '.5.'], ['..3', '.34', '344', '454', '.5.'], ['3..', '43.', '443', '454', '.5.']]
ABBEY = dict(KEY, z=C('ink', 1), e=(C('votive', 2), C('votive', 3)), E=(C('votive', 3), C('votive', 4)), **{c: C('moult', n) for n, c in enumerate('012345')})
BROW = ['..z0000z..', '.z011110z.', '.012222210', '0x133332x0', '0xxx33xxx0']
FACES = {'dark': ['1xxxx3xxx1', '.2xxx3xx2.'], 'lit': ['1xxEx3Exx1', '.2xxx3xx2.']}  # the light comes only when he lifts his hand
CHEEK = ['.143232x3.', '..1322x2z.', '..013321z.']
SHUT = ['..z0x1x0z.', '..z01110z.', '...z010z..', '....zzz...']
AGAPE = ['..z1x1x1z.', '..zxxxxxz.', '..zxxxxxz.', '..zxxxxxz.', '..z0x1x0z.', '...01110..', '....zzz...']
ABBOT_FACE = {'pray': BROW + FACES['dark'] + CHEEK + SHUT, 'wake': BROW + FACES['lit'] + CHEEK + SHUT, 'chant': BROW + FACES['lit'] + CHEEK + AGAPE, 'gasp': BROW + FACES['dark'] + CHEEK + AGAPE}
BLESSING, OPEN, DOOM = ((-2.4, 3), (-.8, 9), (.8, 8.5), (2.4, 3.5)), ((-4.2, 6), (-2, 9.5), (0, 10.5), (2, 9.5), (3.8, 7.5)), ((-2.2, 3), (-.6, 12.5), (1, 4), (2.4, 3.4))
PECTORAL = ['.Y.', 'Y.g', '.g.', '.Gg', '.o.', '.og']  # the key of the crypt


def finger(clay, at, aim, fingers):
    """His free hand: `fingers`, how far across it each one stands and how long it is."""
    aim = np.array(aim, float) / np.linalg.norm(aim)
    out = np.cross(clay.view[2], aim)
    out = out / np.linalg.norm(out)
    clay.ball(Joint(at), (2.5, 2.9, 2.5), IVORY)
    for x, long in fingers:
        root, way = at + aim * 1.5 + out * x * .8, aim + out * x * .15
        clay.limb([root, root + way * long * .55, root + way * long], (1.3, 1.3, .8), IVORY.like(group=None))


def mitre(clay, j, flame, seed, worn=True):
    """Two horns of silk with a flame between them; two bands hang behind while it is `worn`."""
    s, u = np.linspace(1, -1, 90)[None], np.linspace(0, 1, 100)[:, None]
    wide = 7.4 + 1.4 * np.minimum(u, .45) - 8 * np.maximum(0, (u - .45) / .55) ** 1.5
    for k in (1, -1):
        p = np.stack(np.broadcast_arrays(k * (6.4 * np.sqrt(1 - (.86 * s) ** 2) * (1 - .62 * u)), 23 * u, s * wide * k), -1) @ j.r.T + j.at
        surface(clay, p, MITRE, np.broadcast_to(s, p.shape[:2]), np.broadcast_to(u, p.shape[:2]))
    for k in (1, -1) if worn else ():
        clay.limb([j(-6.5, 2, 3 * k), j(-8.5, -6, 3.6 * k), j(-9.5, -17, 4.4 * k)], (1.3, 1.6, 1.9), BRASS.like(group='lappet%d' % k))
    if flame:
        rows = fire(flame, seed)
        clay.face(j(0, 20, 0), rows, VOTIVE, near=1, mid=(len(rows[0]) // 2, len(rows) - 3))
        clay.lamp = [round(k) for k in clay.see(j(0, 24, 0))[:2]] + ['votive']


def candle(clay, at, tall, lit, seed):
    """A stub on his shoulder, in the wax of all the others."""
    at = np.array(at, float)
    clay.ball(Joint(at), (3.4, 1.6, 3.4), WAX)
    clay.limb([at, at + (0, tall, 0)], (1.8, 1.6), WAX)
    for k, long in ((-1, 5), (1, 8)):
        clay.limb([at + (0, 0, 2 * k), at + (1.5, -long * .4, 3.4 * k), at + (2, -long, 3.8 * k)], (1.4, 1.1, .9), WAX)
    if lit:
        clay.face(at + (0, tall + 1.4, 0), WICKS[seed % 3], VOTIVE, near=5, mid=(1, 4))


def crozier(clay, a, b, swing):
    """A staff whose crook was somebody's spine, a bell hanging in it."""
    a, b, up = np.array(a, float), np.array(b, float), np.array((0, 1., 0))
    along = (b - a) / np.linalg.norm(b - a)
    out = np.array((1., 0, 0)) - along * along[0]
    out = out / np.linalg.norm(out)
    clay.limb([a, b], (1.7, 1.6), Skin('timber', 0, (-.1, .45, .85)))
    for k in (.03, .6, .98):
        clay.ball(Joint(mix(a, b, k)), (2.7, 2.1, 2.7), BRASS)
    mid = b + out * 9.5 + along * 6
    crook = [mid + (along * np.sin(t) - out * np.cos(t)) * (10.8 - .5 * t) for t in np.linspace(-.35, 4, 10)]
    clay.limb([b] + crook, np.linspace(1.4, .8, 11), IVORY.like(group='crook', base=0))
    for n, p in enumerate(crook[1:]):
        away = (p - mid) / np.linalg.norm(p - mid)
        clay.ball(Joint(p), (2.5 - .11 * n,) * 3, IVORY.like(group='vertebra%d' % n))
        clay.limb([p + away * 1.5, p + away * (5 - .25 * n)], (.9, .4), IVORY.like(group='vertebra%d' % n))
    flat = np.cross(out, along)
    top = up - flat * (up @ flat)
    j = Joint(mid + top / np.linalg.norm(top) * 7.4, turned(pitch=swing * .5)) if abs(up @ flat) < .8 else Joint(mid + (4, 5, 0), turned(pitch=-1.3 * np.sign(clay.view[2][0])))  # it hangs, or it lies there with its mouth from us
    turning(clay, j.to(0, -10.5, 0), [(5.6, 0), (4.6, 1.2), (3.6, 4), (3.1, 7), (1.6, 8.8), (0, 9.4)], BRONZE)
    clay.ball(j.to(swing * 2, -11.4, 0), (1.5, 1.6, 1.5), POST)


def abbot(clay, away, hip=(0, 0, 0), lean=.14, roll=0., twist=0., right=.66, left=(21, 54, -15), palm='bless', post=((9, 0, 29), (9, 70, 28)), face='pray', nod=.12, look=0., flame=5, lit=4, seed=0, swing=0., trail=(0, 0), sink=0.,
          askew=0., sweep=None, skull=None, fallen=None):
    """`right`, `left`: a hand, or how far up the staff it holds it; `palm`: the left one gives a blessing, is 'open', points at who is to be struck ('doom'), or they are 'joined'; `flame`: how tall the fire between the horns; `lit`: how many candles burn;
    `sink`: 0 he stands, 1 the cope lies empty; `askew`: how the mitre sits; `skull`, `fallen`: where that and the mitre lie in the end."""
    tall = 1 - .86 * sink
    base = np.array((trail[0] + hip[0] * .4, 1.5, trail[1] + hip[2] * .4), float)
    chest = Joint((hip[0], (52 + hip[1]) * tall, hip[2])).to(0, 0, 0, pitch=-lean, yaw=twist, roll=roll)
    wide = 1 + .3 * sink
    bell(clay, chest(2, 3 * tall, 0), base + (4, 0, 0), (6, 8), (13 * wide, 13 * wide), ALB, 9, .13, phase=trail[0], cloth=WOVEN)
    bell(clay, chest(-1, 9 * tall, 0), base + (-3, 0, 0), (6, 8), (19 * wide, 20 * wide), COPE.like(over=bordered(.64)), 7, .14, .54, 2 * np.pi - .54, .42, trail[0] * .5 + 1, .22, WOVEN)
    shafts = [np.array(p, float) for p in post]
    ends = []
    for n, (k, at) in enumerate(((1, right), (-1, left))):
        shoulder, wrist = chest(0, 4 * tall, 11 * k), np.array(mix(*shafts, at) if np.isscalar(at) else at, float)
        ends.append(wrist)
        if sink > .8:
            continue
        elbow = np.array(mix(shoulder, wrist, .5)) + (-3, -7, 5 * k)
        lifted = np.clip((wrist[1] - elbow[1]) / 25, 0, 1)
        cuff = np.array(mix(elbow, wrist, .74 - .3 * lifted))
        skin = COPE.like(group='sleeve%d' % n, over=lambda clay, cel, m, v: cel.shade(m & (clay.facet == 1), -1))
        clay.limb([shoulder, elbow, cuff], (6.4, 5.8, 6.2), skin)
        t, a = np.linspace(0, 1, 90)[:, None], np.linspace(0, 1, 110)[None]
        rail = np.where((a < .4)[..., None], shoulder + (elbow - shoulder) * (a / .4)[..., None], elbow + (cuff - elbow) * ((a - .4) / .6)[..., None])
        drop = t * (5 + (1 - lifted) * 17 * a ** 1.4 + lifted * 25 * np.exp(-((a - .5) / .3) ** 2)) * (1 - .1 * np.abs(np.sin(8 * a)))
        fold = 2.2 * np.sin(9 * a + 2.5 * t) * t
        surface(clay, rail + np.stack(np.broadcast_arrays(fold - 3 * t * a, -drop, .6 * fold), -1), skin, np.broadcast_to(a, drop.shape), np.broadcast_to(t, drop.shape))
        way = (wrist - elbow) / np.linalg.norm(wrist - elbow)
        side = np.cross(way, (0, 1., .01))
        side = side / np.linalg.norm(side)
        turn = np.stack([way, np.cross(side, way), side], 1)
        clay.ball(Joint(cuff, turn), (2.6, 6.9, 6.9), BRASS)
        clay.ball(Joint(cuff + way * 2, turn), (1.4, 5, 5), DARK)
        for x in (-1.3, 1.3):
            clay.limb([mix(elbow, wrist, .3) + clay.view[0] * x, wrist + clay.view[0] * x * .6], (1.5, 1.4), IVORY.like(group='bone%d%d' % (n, x)))
        if np.isscalar(at) or palm == 'joined':
            hand(clay, wrist + clay.view[2] * 2, (0, 1, 0) if palm == 'joined' else shafts[1] - shafts[0], IVORY, .1 * (palm == 'joined'), 1.1)
        else:
            finger(clay, wrist, *{'open': (wrist - elbow + (0, 6, 0), OPEN), 'doom': (wrist - elbow + (0, -9, 0), DOOM), 'bless': ((0, 1, 0), BLESSING)}[palm])
    if sink < .8:
        clay.ball(chest.to(-1, 4 * tall, 0), (8.6, 5.5, 12.5), COPE)
        bell(clay, chest(2, 14, 0), chest(0, 7, 0), (6.5, 7), (8.5, 11), AMICE, 5, .1)
        clay.ball(Joint(chest(9.5, 4.5, 0)), (2.4, 2.6, 2.6), BRASS)
        clay.face(chest(12, -8 * tall, 0), PECTORAL, KEY, near=3)
    for n, (f, s, high) in enumerate(((1, 11, 6), (-3, -11, 7), (4, 7, 3.5), (-5, 6, 4))):
        candle(clay, chest(f, 8.5 * tall + 1, s), high, n < lit, seed + n)
    head = Joint(chest(4, 13, 0), turned(yaw=look, pitch=-nod - lean * .5)).to(3, 8, 0) if skull is None else Joint(skull, turned(pitch=-.5, roll=.5))
    if skull is None:
        clay.limb([chest(1, 8, 0), head(-1, -5, 0)], (2.6, 2.4), IVORY)
    clay.ball(head.to(-1, 1.5, 0), (5.2, 6.2, 4.6), IVORY.like(base=0))
    clay.ball(head.to(1.4, -5, 0), (3.4, 4.4, 3), IVORY.like(base=0))
    if skull is None:  # his cowl, and the dark it keeps round his face
        bell(clay, head(-1.5, 8, 0), head(-3, -10, 0), (5, 6), (8.4, 10), COWL, 6, .08, .8, 2 * np.pi - .8, .5, cloth=WOVEN)
    if not away or skull is not None:
        clay.face(head(6, 0, 0), ABBOT_FACE[face], ABBEY, near=8, mid=(5, 6))
    mitre(clay, head.to(-1, 6, 0, pitch=askew, roll=askew * .7) if fallen is None else Joint(fallen, turned(yaw=.5, pitch=-1.45, roll=.2)), flame, seed, fallen is None)
    crozier(clay, *shafts, swing)
    if sweep:
        path = swing_of(*sweep, wide=(4, 15))
        surface(clay, path, TRAIL.like(ramp='votive', over=tolled), np.linspace(0, 1, path.shape[1])[None])


def tolled(clay, cel, m, v):
    """The blow's trail, in the colour of his candles."""
    tone = (clay.lx > .3).astype(int) + (clay.lx > .6) + (clay.lx > .85) + 1
    cel.fill(m, 'votive', tone)
    cel.glow = np.where(m, C('votive', 0) + tone, cel.glow)


def abbot_pose(anim, i, away):
    o = 1 if away else -1
    if anim == 'idle':  # his eyes shut, he blesses the tombs: up, down, left, right
        f, u, s = ((0, 2.5, 0), (0, -2, 0), (0, .5, -3), (0, .5, 3))[i]
        b = (0, -.5, -1, -.5)[i]
        return dict(hip=(0, b, 0), left=(21 + f, 54 + u, -15 + s), seed=i, swing=(0, .3, 0, -.3)[i], nod=.12 - b * .03)
    if anim == 'walk':  # in procession
        go = i / 6 * 2 * np.pi
        c, up = np.cos(go), max(0, np.sin(go + np.pi)) * 7
        b = (-1.6, 0, 1, -1.6, 0, 1)[i]
        return dict(hip=(0, b, (1.4, .8, 0, -1.4, -.8, 0)[i]), roll=(.05, .03, 0, -.05, -.03, 0)[i], lean=.18, twist=-.1 * c, post=((10 + 9 * c, up, 29), (9 + 4 * c, 70 + up * .9, 28)), left=(19, 50 + b, -11), face='wake', seed=i,
                    swing=(-.6, 0, .6, .8, 0, -.6)[i], trail=(-3 - 2 * abs(np.sin(go)), (-1, -.6, 0, 1, .6, 0)[i]))
    if anim == 'windup':  # the bell goes back behind his head, the flame stands tall, and one finger says where
        you = (54, 30, 4) if away else (36, 42, -20)
        return [dict(hip=(-1, -3, 0), lean=.26, nod=.3, post=((8, 5, 30), (8, 75, 28)), left=(24, 40, -15), flame=3, swing=-.4),
                dict(hip=(-2, 0, 0), lean=.06, nod=.1, post=((-2, 42, 38), (-10, 104, 44)) if away else ((-6, 32, 34), (-12, 100, 26)), right=.45, left=mix((24, 40, -15), you, .7), palm='doom', face='wake', flame=6, seed=1, swing=.6),
                dict(hip=(-4, 2, 0), lean=-.06, nod=.16, post=((-4, 62, 40), (-24, 122, 52)) if away else ((-14, 52, 32), (-30, 113, 16)), right=.3, left=you, palm='doom', face='chant', flame=10, seed=2, swing=-.5)][i]
    if anim == 'attack':
        return [dict(hip=(3, 0, 0), lean=.2, nod=0, post=((-4, 62, 20), (44, 100, 10)), right=.25, left=.52, face='chant', flame=8, seed=3, swing=-1.4, sweep=((-2, 122, 32), (56, 106, 8), (4, 56, 14))),
                dict(hip=(6, -5, 0), lean=.55, nod=.1, post=((2, 44, 14), (52, 12, 4)), right=.14, left=.42, face='chant', flame=7, seed=4, swing=1.2, trail=(-3, 0), sweep=((46, 104, 12), (64, 12, 4), (4, 46, 8))),
                dict(hip=(6, -6, 0), lean=.56, nod=.2, post=((2, 43, 14), (52, 11, 4)), right=.14, left=.42, face='chant', flame=5, seed=5, swing=-1, trail=(-3, 0)),
                dict(hip=(3, -2, 0), lean=.3, nod=.2, post=((4, 12, 27), (20, 79, 28)), right=.5, left=(23, 46, -15), face='wake', flame=4, seed=6, swing=.5)][i]
    if anim == 'hurt':
        return dict(hip=(-4, -1, 0), lean=-.24, roll=.08, nod=-.25, look=.3 * o, post=((12, 0, 35), (22, 64, 42)), left=(8, 62, -35), palm='open', face='gasp', flame=3, seed=1, swing=1, askew=.28)
    if anim == 'roar':  # his hand goes to the floor, and the floor comes up with it
        return [dict(hip=(2, -12, 0), lean=.72, nod=.35, left=(33, 8, -13), palm='open', flame=3, seed=0, post=((12, 0, 30), (14, 69, 29))),
                dict(hip=(1, -3, 0), lean=.3, nod=.1, left=(32, 44, -20), palm='open', face='wake', flame=6, seed=1, post=((12, 0, 31), (13, 70, 30)), swing=.5),
                dict(hip=(0, 2, 0), lean=-.1, nod=-.22, left=(14, 98, -31), palm='open', face='chant', flame=12, seed=2, post=((13, 0, 33), (12, 71, 32)), swing=1.2)][i]
    ends = dict(sink=.86, post=((-36, 2, 26), (22, 3, 30)), skull=(17, 13, 5), fallen=(26, 7, -18), flame=0, lit=1, swing=0)
    return [dict(hip=(-4, -1, 0), lean=-.2, nod=-.1, look=.2 * o, post=((14, 0, 36), (28, 62, 44)), left=(10, 56, -33), palm='open', face='gasp', flame=3, seed=1, swing=1, askew=.2),
            dict(sink=.3, lean=.3, nod=.5, post=((25, 0, 17), (23, 68, 17)), right=.5, left=.62, flame=3, lit=3, seed=2, swing=-.4),
            dict(sink=.42, lean=.3, nod=.6, right=(18, 32, 3), left=(18, 32, -3), palm='joined', post=((-16, 2, 34), (18, 42, 44)), flame=2.6, lit=2, seed=0, swing=1),
            dict(sink=.66, lean=.3, nod=.45, right=(17, 20, 3), left=(17, 20, -3), palm='joined', post=((-36, 2, 26), (22, 3, 30)), flame=2.2, lit=1, seed=1, askew=-.1, trail=(2, 0)),
            dict(ends, seed=2), dict(ends, seed=0)][i]


# Over the roofs: his wings beat, up as he is hurt and before he roars, out as he roars.
FLY = {'at': 17, 'frames': 4, 'fps': 9, 'loop': True, 'played': [[1, 1], [0, 1], [2, 1], [3, 2], [2, 1], [0, 1]]}
# name: painter, poses, cell, foot, yaw towards us and away, body, lift
KINDS = {'hollow_king': (king, king_pose, (144, 128), (72, 112), (.95, -.9), [48, 36, 48, 76], 0),
         'fafnyr': (dragon, fafnyr_pose, (208, 144), (104, 126), (.6, -.6), [60, 60, 90, 66], 0),
         'fafnyr_free': (partial(dragon, free=True), fafnyr_pose, (208, 144), (104, 126), (.6, -.6), [60, 60, 90, 66], 0),
         'tidecaller': (tidecaller, tide_pose, (148, 128), (64, 106), (.95, -.9), [32, 48, 64, 62], 0),
         'rimefang': (rimefang, rime_pose, (208, 148), (84, 126), (.6, -.6), [42, 66, 84, 58], 0),
         'rimefang_free': (partial(rimefang, free=True), rime_pose, (208, 148), (84, 126), (.6, -.6), [42, 66, 84, 58], 0),  # asleep: the lantern has gone home
         'greymaw': (greymaw, wolf_pose, (208, 128), (60, 108), (.6, -.6), [20, 46, 76, 60], 0),
         'hollowmother': (hollowmother, mother_pose, (160, 160), (80, 138), (.95, -.9), [54, 60, 52, 78], 0),
         'bone_abbot': (abbot, abbot_pose, (160, 160), (80, 138), (.95, -.9), [58, 50, 44, 88], 0)}


def one(job):
    kind, away, anim, i = job
    paint, pose, (w, h), foot, yaws, _, _ = KINDS[kind]
    clay = Clay(w, h, (foot[0] - 1, foot[1] - 2), yaws[away])
    paint(clay, away, **pose(anim, i, away))
    cel = clay.paint()
    if hasattr(clay, 'warm'):
        thawed(clay, cel, clay.warm_wide)
    if cel.a[0].any() or cel.a[-1].any() or cel.a[:, 0].any() or cel.a[:, -1].any():
        print(kind, anim, i, ('towards', 'away')[away], 'touches its border')
    return cel, getattr(clay, 'lamp', None)


def sheets(names, pool):
    """Draws them; tells how each sheet is folded, and where each frame's lamp is: a row a facing, [x, y, 'dead', 'cold' or 'warm'] a frame."""
    jobs = [(k, a, n, i) for k in names for a in (0, 1) for n, f, _ in COLUMNS for i in range(f)]
    drawn = dict(zip(jobs, pool.map(one, jobs, 4)))
    lines, lamps = {}, {}
    for k in names:
        rows = [[drawn[j] for j in jobs if j[0] == k and j[1] == a] for a in (0, 1)]
        lines[k] = grid(os.path.join(HERE, k), [[c for c, _ in row] for row in rows])
        if rows[0][0][1]:
            lamps[k] = [[lamp for _, lamp in row] for row in rows]
    return lines, lamps


def facts(lines, lamps):
    """bosses.json: what the game needs to know of each drawn, beside those bosses_foundry.py's scripts tell."""
    path = os.path.join(HERE, 'bosses.json')
    about = json.load(open(path, encoding='utf-8')) if os.path.exists(path) else {}
    at, columns = 0, {}
    for anim, n, fps in COLUMNS:
        columns[anim] = {'at': at, 'frames': n, 'fps': fps, 'loop': anim in ('idle', 'walk')}
        at += n
    for name, line in lines.items():
        _, _, cell, foot, _, body, lift = KINDS[name]
        about[name] = {'cell': cell, 'foot': foot, 'rows': ['towards', 'away'], 'columns': dict(columns, fly=FLY) if 'fafnyr' in name else columns, 'body': body, 'lift': lift, 'stride': 7}
        if line:
            about[name]['line'] = line
        if name in lamps:
            about[name]['lamp'] = lamps[name]
    write(path, about)


if __name__ == '__main__':
    with Pool(5) as pool:
        facts(*sheets(sys.argv[1:] or list(KINDS), pool))
