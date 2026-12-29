"""The great beasts: `python great.py [golem yeti ...]` draws their sheets (row 0 towards us, row 1 away; both go right), their _lit.png and great.json."""
import json
import os
import sys
from functools import partial

import numpy as np

from clay import Clay, Joint, Skin, fur, scales
from kit import C, INK, WORLD, grid, noise

HERE = os.path.join(WORLD, 'great')
COLUMNS = [('idle', 4, 5), ('walk', 6, 8), ('windup', 3, 6), ('attack', 3, 12), ('hurt', 1, 8), ('death', 5, 8)]
FLAME = {'1': (C('flame', 0), C('flame', 1)), '2': (C('flame', 1), C('flame', 2)), '3': (C('flame', 2), C('flame', 3)),
         '4': (C('flame', 3), C('flame', 4)), '5': (C('flame', 4), C('flame', 4))}


def mix(a, b, k):
    return tuple(np.asarray(a, float) * (1 - k) + np.asarray(b, float) * k)


# ---- golem: a piece of old wall that got up ------------------------------------------------------------------------------------------------
def chipped(clay, cel, m, v):
    """The ridge between two faces of a stone catches the light where the lower one falls into shade."""
    f = clay.facet
    for dx, dy in ((0, -1), (-1, 0)):
        there = np.roll(f, (dy, dx), (0, 1)) != f
        same = np.roll(clay.part, (dy, dx), (0, 1)) == clay.part
        drop = np.roll(v, (dy, dx), (0, 1)) < v - .22
        cel.shade(m & there & same & drop & (v > .1), 1)


def fissured(clay, cel, m, v):
    """One old crack down a great stone, its far lip in the light."""
    chipped(clay, cel, m, v)
    p, n = clay.own(m)
    along = np.where(np.abs(n[..., 0]) < np.abs(n[..., 2]), p[..., 0], p[..., 2])
    crack = m & (clay.n[..., 1] <= .62) & (np.abs(along - 1.6 - np.sin(p[..., 1] * 1.1) * 1.1 - p[..., 1] * .35) < .8) & (p[..., 1] > -1.5)
    cel.shade(crack, -2)
    cel.shade(m & np.roll(crack, 1, 1) & ~crack, 1)


def mossy(much=.5, seed=3):
    """Moss where rain rests: on what looks up, a tuft hanging over the edge."""
    def over(clay, cel, m, v):
        chipped(clay, cel, m, v)
        patch = noise(clay.h, clay.w, 5, seed)
        _, cx, cy, _ = clay.held[clay.part[m][0]]
        patch = np.roll(patch, (cy, cx), (0, 1))
        wet = m & (clay.n[..., 1] > .62) & (patch > 1 - much)
        wet = wet | (m & np.roll(wet, 1, 0) & (patch > .6 - much * .3)) | (m & np.roll(wet, 2, 0) & (patch > .72))
        cel.fill(wet, 'moss', 1 + (v > .3).astype(int) + (v > .7) + (np.roll(wet, 1, 0) < wet))
    return over


def walled(long=9.5, rise=6.2, seed=0, gone=(), split=None, light=0, moss=.42):
    """It was a wall: courses of squared stones, no two alike. `gone`: (course, stone) that fell out; `split`: the stone at which each course has
    cracked, a stair down the joints, and `light` what shows through it: 0 nothing, 1 a low cold light, 2 it wakes."""
    def over(clay, cel, m, v):
        p, n = clay.own(m)
        flank = np.abs(n[..., 0]) < np.abs(n[..., 2])
        course = np.floor((p[..., 1] + 60) / rise)
        along = np.where(flank, p[..., 0], p[..., 2]) + 60 + np.mod(course, 2) * long * .5 + np.sin(course * 5.1 + seed) * 1.6
        stone = np.floor(along / long)
        cell = np.where(m, course * 64 + stone * 2 + flank, -1)
        beside, above = np.roll(cell, 1, 1), np.roll(cell, 1, 0)
        joint = m & (((cell != beside) & (beside >= 0)) | ((cell != above) & (above >= 0)))
        pick = np.mod(np.sin(course * 12.9 + stone * 78.2 + flank * 3.7 + seed) * 437.5, 1)
        plain = m & (clay.n[..., 1] <= .62)
        cel.shade(plain & (pick > .7), 1)
        cel.shade(plain & (pick < .22), -1)
        cel.shade(plain & ~joint & np.roll(joint, 1, 0) & (pick > .35), 1)
        cel.c = np.where(plain & joint, C('stone', 0), cel.c)
        for c, s in gone:
            hole = plain & (course == c) & (stone == s) & ~flank
            cel.c = np.where(hole, C('ink', 1), cel.c)
            cel.c = np.where(hole & ~np.roll(hole, -1, 0), C('stone', 2), cel.c)
        if split:
            side = np.full(m.shape, -1)
            for c, s in split.items():
                side = np.where(plain & ~flank & (course == c), (stone >= s).astype(int), side)
            seam = np.zeros(m.shape, bool)
            for axis in (0, 1):
                by = np.roll(side, 1, axis)
                seam |= (side >= 0) & (by >= 0) & (side != by)
            deep = plain & np.roll(seam, 1, 1) & ~seam
            ends = np.isin(course, (min(split), max(split)))
            tone = light - (ends & (light > 0))
            cel.c = np.where(deep, C('ice', 0) if light else C('ink', 1), cel.c)
            cel.c = np.where(seam, C('ice', 0) + tone if light else INK, cel.c)
            if light:
                cel.glow = np.where(seam, C('ice', 1) + tone, np.where(deep & ~ends, C('ice', light - 1), cel.glow))
        if (up := m & (clay.n[..., 1] > .62)).any():
            mossy(moss, 8 + seed)(clay, cel, up, v)
    return over


STONE = Skin('stone', 0, (-.3, .06, .46, .86), over=chipped)
MOSS = STONE.like(over=mossy())
FISSURED = STONE.like(over=fissured)
OTHER = STONE.like(ramp='soot', base=1, steps=(-.3, .06, .46, .86))
HOLLOW = Skin('ink', 0, ())
ROOT = Skin('hide', 0, (-.2, .2, .75), group='root')
SPLIT = {8: 7, 9: 7, 10: 6, 11: 5}
RING = ['.dd..', '.dd..', '.rrd.', 'r...d', 'r...d', '.rrd.']  # some horse was tied to it once
RING_KEY = {'d': C('hide', 0), 'r': C('hide', 1)}
FERN = ['..l..l', 'l.ml.m', '.mmdm.', '..dm..']
GLINT = {0: ['kkk'], 1: ['cCC', '.c.'], 2: ['CWW', 'cCC']}  # the near eye; the far one is narrower
GLINT_KEY = {'k': INK, 'c': (C('ice', 1), C('ice', 2)), 'C': (C('ice', 2), C('ice', 3)), 'W': (C('ice', 4), C('ice', 5))}


def golem(clay, away, hip=(0, 0, 0), lean=0, roll=0, twist=0, feet=((0, 0), (0, 0)), fists=((5, 12, 22.5), (5, 12, -22.5)), nod=0, look=0, light=1, heap=0, chips=()):
    """`feet`: how far forward and how high each is, the right one first; `fists`: where they are; `light`: what burns in it, 0 out, 2 awake; `heap`: 0 it stands, 1 it lies in pieces."""
    root = Joint((hip[0], 0, hip[2]))
    hips = root.to(0, 13 + hip[1], 0, roll=roll * .5)
    belly = hips.to(0, 4.5, 0, pitch=-lean * .5, yaw=twist * .5, roll=roll * .3)
    chest = belly.to(0, 9, 0, pitch=-lean * .5, yaw=twist * .5, roll=roll * .4)
    head = chest.to(5.5, 12, 0, pitch=lean * .55 - nod, yaw=look)
    wall = STONE.like(steps=(-.3, -.02, .42, .82), over=walled(seed=1, gone=((9, 5),), split=None if away else SPLIT, light=light))
    stones = [('belly', belly, (8, 6.5, 10), 11, .9, STONE.like(over=walled(10, 7, 4))), ('chest', chest, (9.5, 9, 13.5), 5, .94, wall)]
    for side, k in (('right', 1), ('left', -1)):
        n = 0 if k > 0 else 1
        fwd, up = feet[n]
        foot = Joint((fwd, 3.6 + up, 7.5 * k), Joint().to(0, 0, 0, pitch=.05 * up, yaw=.12 * k).r)
        knee = Joint(mix(foot(-1, 4.5, 0), hips(0, 0, 6.5 * k), .45))
        shoulder = chest.to(-.5, 3.5, 16.5 * k, roll=.12 * k)
        fist = np.array(fists[n], float) + (hip[0], 0, hip[2])
        elbow = Joint(mix(shoulder.at, fist, .5) + np.array((-1.5, 0, 2.5 * k)))
        aim = fist - shoulder.at
        hand = Joint(fist, Joint().to(0, 0, 0, yaw=.2 * k, pitch=np.arctan2(aim[0], -aim[1]) * .8).r)
        stones += [('foot' + side, foot, (7, 3.8, 5.6), 31 + n, .9, STONE), ('knee' + side, knee, (5, 5, 5), 41 + n, .82, OTHER if n else STONE),
                   ('shoulder' + side, shoulder, (7.6, 7.4, 7.2), 53 + n, .9, MOSS), ('elbow' + side, elbow, (4.6, 5.6, 4.6), 61 + n, .82, STONE if n else OTHER),
                   ('fist' + side, hand, (6.4, 7.4, 6.2), 71 + n, .92, FISSURED)]
        if n:  # what is left of the battlement
            stones += [('merlon', shoulder.to(-.6, 9.2, -2.2), (6, 3, 5.4), 81, .95, MOSS), ('coping', shoulder.to(0, 15, -3.2), (5, 3.6, 3.8), 84, .97, MOSS), ('stump', shoulder.to(-1, 13, 1.8), (3, 1.6, 1.8), 85, .9, STONE)]
    stones += [('jaw', head.to(-2.5, -4.6, 0), (6, 2.4, 6), 23, .88, OTHER), ('hollow', head.to(-1.2, .2, 0), (6.4, 4.8, 7), 24, .9, HOLLOW), ('brow', head.to(0, 5.4, 0), (7.6, 3.2, 8.6), 22, .9, MOSS)]
    for name, j, size, seed, cut, skin in stones:
        if heap:
            to, spin = HEAP[name]
            k = heap ** 2 if name in ('chest', 'brow', 'hollow', 'jaw', 'coping') else min(1, heap * 1.25) ** 2
            j = Joint(mix(j.at, to, k), j.r @ Joint().to(0, 0, 0, roll=spin * k, pitch=-spin * .4 * k).r)
        clay.rock(j, size, skin, seed, cut)
        if name == 'hollow' and not away:
            clay.face(j(6, -.4, 3), GLINT[light], GLINT_KEY, near=3)
            clay.face(j(6, -.4, -3), [r[1:] for r in GLINT[light]], GLINT_KEY, near=3)
        if name == 'chest' and away:
            clay.face(j(-9.8, 2.5, 3.5), RING, RING_KEY)
        if name == 'coping':
            clay.face(j(0, 4.2, -.5), FERN, {'l': C('moss', 4), 'm': C('moss', 3), 'd': C('moss', 2)}, mid=(3, 3))
        if name == 'shoulderright':  # a root went in at the back of it a hundred years ago, and came out in front
            for bends, thick in (((-3, 5.5, -7), (0, 7.2, -3), (4.5, 6.6, 0), (7.4, 2.5, 1.5), (7.2, -4, 0), (6.6, -12, 1)), (2.6, 2.5, 2.2, 1.8, 1.3, .6)), (((2, 7, -1), (3.4, 6.2, 5), (2.6, 1, 7.2), (3.6, -6, 6.8)), (1.7, 1.5, 1.1, .5)), (((7.4, 3, 1.5), (7.8, -1, -3), (7.4, -7, -4.4)), (1.2, .9, .4)), (((-2, 6.5, -5), (-6.4, 5.4, -1), (-7.4, 0, 1), (-7, -7, 0)), (2, 1.6, 1.2, .5)):
                clay.limb([j(*b) for b in bends], thick, ROOT)
    for f, u, s, r in chips:
        clay.rock(Joint((f, u, s)), (r, r, r), STONE, int(f * 7 + u + 50), .76)


HEAP = {'belly': ((-4, 5, 3), .3), 'chest': ((0, 9, -4), -.35), 'brow': ((15, 7, 4), .2), 'hollow': ((4, 5, 2), 0), 'jaw': ((19, 2.6, -6), .5),
        'merlon': ((-9, 9, 8), .7), 'coping': ((8, 4, -24), .4), 'stump': ((20, 2, 11), .6),
        'footright': ((3, 3.5, 17), .1), 'footleft': ((4, 3.5, -16), -.1), 'kneeright': ((12, 4, 0), 1), 'kneeleft': ((11, 4, -12), -1),
        'shoulderright': ((-2, 6, 14), 1.1), 'shoulderleft': ((-2, 6, -15), -1.2), 'elbowright': ((9, 4, 21), 1), 'elbowleft': ((2, 4, -25), -1.4),
        'fistright': ((4, 6, 24), 1.3), 'fistleft': ((-6, 6, -22), -1.2)}


def golem_pose(anim, i):
    if anim == 'idle':  # its weight goes from one foot to the other
        s, u = (0, 1.6, 0, -1.6)[i], (0, -1, 0, -1)[i]
        return dict(hip=(0, u, s), roll=(0, .05, 0, -.05)[i], fists=((5, 12 + u * .5, 22.5 + s * .5), (5, 12 + u * .5, -22.5 + s * .5)), look=(0, 0, .12, 0)[i])
    if anim == 'walk':  # a foot falls, and all of it comes down on that foot
        go = i / 6 * 2 * np.pi
        c = np.cos(go)
        up = lambda a: max(0, np.sin(a)) * 5
        return dict(hip=(0, (0, -2, 1)[i % 3], (1.5 if i < 3 else -1.5) * (.4, 1.3, 1)[i % 3]), roll=(.06 if i < 3 else -.06), twist=-c * .16, lean=(.06, .16, .08)[i % 3],
                    feet=((7 * c, up(go + np.pi)), (-7 * c, up(go))), fists=((5 - 7 * c, 12 + abs(c), 22.5), (5 + 7 * c, 12 + abs(c), -22.5)), nod=(0, -.1, 0)[i % 3])
    if anim == 'windup':
        return [dict(hip=(1, -4, 0), lean=.3, fists=((9, 9, 18), (9, 9, -18))),
                dict(hip=(-1, 1, 0), lean=-.18, fists=((0, 44, 16), (0, 44, -16)), light=2, nod=.1),
                dict(hip=(-2, 2, 0), lean=-.3, fists=((-5, 51, 9), (-5, 51, -9)), light=2, nod=.15)][i]
    if anim == 'attack':
        return [dict(hip=(2, 0, 0), lean=.35, fists=((19, 34, 10), (19, 34, -10)), light=2),
                dict(hip=(4, -4, 0), lean=.8, fists=((22, 7, 8), (22, 7, -8)), light=2, feet=((-3, 0), (-3, 0)),
                     chips=((28, 4, 22, 1.8), (34, 3, -14, 1.6), (28, 16, -18, 1.5), (38, 2, 6, 1.5))),
                dict(hip=(3, -4, 0), lean=.7, fists=((21, 7, 9), (21, 7, -9)), feet=((-3, 0), (-3, 0)), chips=((24, 2, 27, 1.6), (36, 2, -16, 1.4), (30, 7, -22, 1.5)))][i]
    if anim == 'hurt':
        return dict(hip=(-3, -1, 0), lean=-.28, twist=.2, fists=((2, 17, 24), (4, 15, -23)), light=0, nod=.2, chips=((10, 46, 24, 1.7), (16, 30, -31, 1.4)))
    if anim == 'lie':  # folded on its fists: a boulder like another, but that it rises and falls
        return dict(hip=(-8, -10 + i, 0), lean=1.2, nod=-.3, light=0, fists=((14, 5, 12), (14, 5, -9)), feet=((-1, 0), (-3, 0)), heap=.18)
    return [dict(hip=(0, -4, 0), lean=.2, fists=((8, 8, 17), (8, 8, -17)), light=1), dict(hip=(0, -5, 0), lean=.3, heap=.45, light=0),
            dict(heap=.75, light=0, hip=(0, -5, 0), lean=.3), dict(heap=1, light=0, chips=((26, 3, 8, 1.6), (22, 2, -14, 1.4))), dict(heap=1, light=0)][i]


# ---- yeti: he waves before he strikes ------------------------------------------------------------------------------------------------------
FLEECE = Skin('frostfur', 1, (-.35, .02, .42, .82), rag=(2.8, 4.4), grain=fur(1.7, 6, .3), group='fleece', line=0)
MANE = FLEECE.like(rag=(3, 4), group='mane')
PAW = Skin('hide', 2, (-.2, .25, .8), group='paw')
SHORTS = Skin('water', 1, (-.1, .4, .85, 2), rag=(1.2, 3), group='shorts')


def striped(clay, cel, m, v):
    """The one sock he has left."""
    red = m & (np.mod(clay.ly, 4) < 2)
    cel.fill(red, 'red', 1 + (v > .1) + (v > .75))


SOCK = Skin('ivory', 1, (-.1, .4, 2), over=striped, group='sock')
YETI_KEY = {'W': C('frostfur', 5), 'b': C('frostfur', 2), 'F': C('hide', 4), 'f': C('hide', 3), 'd': C('hide', 2), 'k': C('hide', 0), 'L': C('hide', 5), 'o': (C('flame', 2), C('flame', 3)), 't': C('ivory', 4), 'm': C('wine', 0), 'r': C('madder', 1)}
YETI_TOP = ['...WWW...WWW...', '..WWWWW.WWWWW..', '.WWWWWWbWWWWWW.', 'WWbbbbbbbbbbbWW', 'WbddddddddddFbW']
YETI_NOSE = ['.FFdddFLFdddFF.', '.FLFFdddddFFLF.', '.FFFdkdddkdFFf.', '.FFFFdddddFFFf.']
YETI_JAW = ['.FFtFFFFFFFtFf.', '.FdtkkkkkkktdF.', '..FFFdddddFFf..', '...ffFFFFFff...']
YETI_FACE = {
    'calm': YETI_TOP + ['bFkkokdFdokkkFb'] + YETI_NOSE + YETI_JAW,
    'blink': YETI_TOP + ['bFFkkkFFFkkkFFb'] + YETI_NOSE + YETI_JAW,
    'asleep': YETI_TOP + ['bFFkkkFFFkkkFFb'] + YETI_NOSE[:3] + ['WWFdddddFWWWWWW', 'WWWWWWWWWWWWWbb', '.WWWWWWWWWWbbb.', '..WWWbbbbbbbb..'],  # his chin in the fur of his arm
    'roar': ['.WWW.......WWW.', '.WWWWW...WWWWW.', '.bWWWWWbWWWWWb.', 'WWFbbWWFWWbbFWW', 'WbddddbFbddddbW', 'bFkkokdFdokkkFb', '.FFdddFLFdddFF.', '.FLFddkdkddFLF.', '.FkkkkkkkkkkkF.',
             '.FktkmmmmmktkF.', '.FkmmmrrrmmmkF.', '.FkmmrrrrrmmkF.', '.FktkmrrrmktkF.', '..FkkkkkkkkkF..', '...ffFFFFFff...'],
    'ouch': YETI_TOP + ['bFFkkkFFFkkkFFb'] + YETI_NOSE + ['.FFFFkkkkkFFFf.', '.FFFkmmmmmkFFf.', '..FFkmrrrmkFf..', '...ffkkkkkff...']}
PLASTER = ['wwwww', 'wrbrw', 'wrrbw', 'wwwww']


def paw(clay, at, aim, spread):
    """A hand of four big fingers: `aim`, which way they point; `spread`: 0 a fist, 1 wide open."""
    aim = np.array(aim, float) / np.linalg.norm(aim)
    out = np.cross(aim, clay.view[2])
    out = out / max(.3, np.linalg.norm(out))
    clay.ball(Joint(at), (3.6, 3.6, 3.6), PAW)
    for k in (-1.5, -.5, .5, 1.5):
        way = aim + out * k * .38 * spread
        root = np.array(at) + aim * 2 + out * k * (1.5 + spread * .5)
        clay.limb([root, root + way * (2.2 + 1.9 * spread), root + way * (3 + 3.4 * spread) + np.array((.6, 0, 0))], (1.5, 1.45, 1.2), PAW.like(group=None))


def yeti(clay, away, hip=(0, 0, 0), lean=0, roll=0, twist=0, feet=((0, 0), (0, 0)), hands=((4, 10, 17), (4, 10, -17)), aims=((.3, -1, .1), (.3, -1, -.1)), spread=(.25, .25),
         nod=0, look=0, face='calm', puff=0, fall=0, sole=0):
    """`puff`: breath in the chest; `fall`: over he goes, on his back."""
    if away and hands[0][2] < 0:  # his back would hide a slap across the chest: it goes straight out
        hands, aims = [((a[0], a[1], -a[2]), b) for a, b in (hands, aims)]
    root = Joint((9 * min(1, fall / 1.4), 0, -3 * min(1, fall))).to(0, 0, 0, pitch=fall).to(5 * min(1, fall), 0, 0)
    root = root.to(hip[0], 0, hip[2])
    hips = root.to(0, 13 + hip[1], 0, roll=roll * .5)
    body = hips.to(0, 0, 0, pitch=-lean, yaw=twist, roll=roll)
    clay.ball(body.to(0, 7, 0), (9.6 + puff, 9.5, 11.8 + puff), FLEECE)
    clay.ball(body.to(-1, 14.5 + puff, 0), (9 + puff * .5, 7, 12.8 + puff * .5), FLEECE)
    clay.ball(hips.to(0, .5, 0), (8.8, 5.2, 9.8), SHORTS)
    head = body.to(5.5, 20 + puff * .6, 0, pitch=lean * .6 - nod, yaw=look)
    clay.ball(head, (8, 9, 9.4), MANE)
    if not away:
        clay.face(head(7.6 - 6 * min(1, fall / 1.4), -.5, 0), YETI_FACE[face], YETI_KEY, near=4 + 5 * min(1, fall))
        clay.face(hips(9, 1, 4), ['rrr', 'rRr', 'rrr'], {'r': C('red', 2), 'R': C('red', 3)}, near=3)
    for n, k in ((0, 1), (1, -1)):
        fwd, up = feet[n]
        ankle = root(fwd - hip[0], 5 + up, 6.6 * k - hip[2])
        clay.limb([hips(0, -2, 5.4 * k), mix(hips(1.5, -2, 5.8 * k), ankle, .5), ankle], (5, 4.9, 4.2), FLEECE.like(group=None, rag=(1.2, 4)) if n == 0 else SOCK)
        foot = root.to(fwd + 2.8 - hip[0], 2.8 + up, 6.8 * k - hip[2], pitch=.08 * up + sole)
        clay.ball(foot, (6.4, 2.9, 4.4), PAW if n == 0 else SOCK)
        for t in (-1.5, -.5, .5, 1.5) if n == 0 else ():
            clay.ball(foot.to(5.8, .2, t * 2), (1.7, 1.7, 1.2), PAW.like(group=None))
        if n == 0 and sole:
            clay.face(foot(0, -2.9, 0), PLASTER, {'w': C('ivory', 4), 'r': C('red', 2), 'b': C('blue', 2)}, near=3)
        shoulder = body(-1, 16.5, 11.5 * k)
        hand = root(*(np.array(hands[n], float)))
        elbow = np.array(mix(shoulder, hand, .5)) + root.r @ np.array((-3, 0, 3 * k))
        clay.limb([shoulder, elbow, hand], (5.4, 5, 4.2), FLEECE.like(group='arm%d' % n, rag=(1.5, 4)))
        paw(clay, hand + root.r @ np.array(aims[n], float) * 2.5, root.r @ np.array(aims[n], float), spread[n])


def yeti_pose(anim, i):
    if anim == 'idle':
        s = (0, 1.4, 0, -1.4)[i]
        return dict(hip=(0, (0, -1, 0, -1)[i], s), puff=(0, .9, 1, .2)[i], roll=(0, .05, 0, -.05)[i], hands=((4, 10 + (0, 0, 1, 1)[i], 17), (4, 10 + (0, 0, 1, 1)[i], -17)),
                    face=('calm', 'calm', 'calm', 'blink')[i])
    if anim == 'walk':
        go = i / 6 * 2 * np.pi
        c = np.cos(go)
        up = lambda a: max(0, np.sin(a)) * 5
        return dict(hip=(0, (0, -2, 1)[i % 3], (1.6 if i < 3 else -1.6) * (.4, 1.2, 1)[i % 3]), roll=(.09 if i < 3 else -.09), twist=-c * .25, lean=(.1, .2, .12)[i % 3],
                    feet=((7 * c, up(go + np.pi)), (-7 * c, up(go))), hands=((4 - 9 * c, 11 + 1.5 * abs(c), 17), (4 + 9 * c, 11 + 1.5 * abs(c), -17)),
                    aims=((.3 - c, -1, .1), (.3 + c, -1, -.1)))
    if anim == 'windup':  # one great open hand goes up, and stays there
        return [dict(hip=(0, -3, 1), lean=.2, twist=.25, hands=((-4, 16, 20), (10, 13, -15)), spread=(.3, .5), face='calm'),
                dict(hip=(-1, 1, 2), lean=-.15, twist=.45, hands=((-5, 43, 17), (13, 20, -14)), aims=((-.2, 1, .25), (1, -.1, -.3)), spread=(1, .8), face='roar', nod=.1),
                dict(hip=(-2, 2, 2), lean=-.25, twist=.55, hands=((-7, 47, 16), (14, 21, -14)), aims=((-.3, 1, .2), (1, 0, -.3)), spread=(1.1, 1), face='roar', nod=.15)][i]
    if anim == 'attack':
        return [dict(hip=(3, 0, 0), lean=.25, twist=-.1, hands=((13, 41, 17), (2, 14, -18)), aims=((1, .5, .1), (-.3, -1, -.1)), spread=(1.1, .4), face='roar'),
                dict(hip=(3, -4, 0), lean=.42, twist=-.5, hands=((21, 13, -11), (-10, 21, -17)), aims=((.8, -.75, -.5), (-1, .2, -.2)), spread=(1.2, .7), face='roar', feet=((-5, 0), (4, 0))),
                dict(hip=(3, -3, 0), lean=.36, twist=-.4, hands=((19, 12, -9), (-6, 16, -18)), aims=((.8, -.8, -.4), (-1, -.3, -.2)), spread=(.9, .4), face='calm', feet=((-5, 0), (4, 0)))][i]
    if anim == 'hurt':
        return dict(hip=(-3, -1, 0), lean=-.3, twist=.15, hands=((4, 27, 22), (6, 25, -21)), aims=((.4, 1, .4), (.4, 1, -.4)), spread=(1, 1), face='ouch', nod=.2)
    if anim == 'lie':  # down on his arms: a drift that breathes
        return dict(hip=(-7, -7, 0), puff=1.4 * i, lean=1.1, hands=((17, 4, 9), (17, 4, -10)), aims=((.4, -.1, -1), (.4, -.1, 1)), spread=(.2, .2), face='asleep', nod=.1, feet=((2, 0), (-1, 0)))
    up = ((.4, 1, .4), (.4, 1, -.4))
    return [dict(hip=(-3, -1, 0), lean=-.3, hands=((4, 27, 22), (6, 25, -21)), aims=up, spread=(1, 1), face='ouch', nod=.2, fall=.15),
            dict(fall=.7, lean=-.1, hands=((9, 34, 17), (10, 32, -17)), aims=((.8, .8, .3), (.8, .8, -.3)), spread=(1, 1), face='ouch', feet=((3, 2), (4, 1)), sole=.3),
            dict(fall=1.3, lean=.15, hands=((12, 30, 17), (12, 30, -17)), aims=((1, .5, .3), (1, .5, -.3)), spread=(1, 1), face='ouch', feet=((5, -1), (3, 1)), sole=.2),
            dict(fall=1.45, lean=.2, hands=((4, 24, 19), (4, 22, -19)), aims=((.2, .1, 1), (.2, .1, -1)), spread=(.8, .8), face='ouch', feet=((4, 0), (3, 0)), sole=.1),
            dict(fall=1.45, lean=.1, hands=((1, 21, 18), (1, 20, -18)), aims=((0, -.4, 1), (0, -.4, -1)), spread=(.7, .7), face='blink', feet=((1, 0), (0, 0)), sole=.1)][i]


# ---- frost mammoth: a hill that walks ------------------------------------------------------------------------------------------------------
COAT = Skin('hide', 1, (-.35, .08, .48, .86), rag=(2.6, 4.6), grain=fur(1.6, 11, .4), group='coat')
SKIRT = COAT.like(rag=(5, 5.5))
LOCK = Skin('hide', 3, (-.1, .55), grain=fur(1.4, 8, .3), group='lock', line=1)
SNOWCAP = Skin('frostfur', 2, (-.1, .35, .7), rag=(1.8, 4.5), group='cap', line=1)
TUSK = Skin('ivory', 1, (-.05, .4, .85), group='tusk')


def ringed(clay, cel, m, v):
    """The folds of a trunk."""
    cel.shade(m & (np.mod(clay.ly, 3.4) < 1) & (np.abs(clay.lx) < 9), -1)


TRUNK = Skin('hide', 1, (-.2, .3, .8), over=ringed, group='trunk')
HOOF = Skin('hide', 1, (-.2, .3, .85), group=None)
MAMMOTH_EYE = {'open': ['.dddd', 'dwopd', 'dwopd', '.ddd.'], 'shut': ['.fff.', 'fffff', '.ddd.'], 'fierce': ['dd...', 'dwddd', 'dwopd', '.ddd.']}
MAMMOTH_KEY = {'d': C('hide', 0), 'w': C('ivory', 4), 'o': (C('flame', 1), C('flame', 2)), 'p': INK, 'f': C('hide', 2)}
ICICLE = ['WB', 'WB', 'Wb', '.b', '.b']
ICE = {'W': C('frostfur', 5), 'b': C('frostfur', 3), 'B': C('frostfur', 2), 'w': C('frostfur', 4)}
HANG = ((7, -2, 0), (11, -10, 0), (10.5, -19, 0), (12, -26, 0), (16, -27, 0))


def bordered(clay, cel, m, v):
    """A woven rug: a pale band near each end, a dark stripe within it."""
    p, _ = clay.own(m)
    f = np.abs(p[..., 0])
    cel.fill(m & (f > 6.2) & (f < 8.2), 'thatch', 2 + (v > .1).astype(int) + (v > .6))
    cel.shade(m & (f > 3) & (f < 4.2), -1)


RUG = Skin('red', 0, (-.35, .1, .55, .92), group='rug', over=bordered)
SACK = Skin('plaster', 1, (-.3, .1, .5, .86), group='sack')
WOOD = Skin('timber', 1, (-.2, .25, .8), group='crate', line=0)
BATTEN = Skin('timber', 3, (-.2, .4), group='crate', line=0)
ROPE = Skin('timber', 0, (.1,), group='rope', line=0)
FELT = Skin('fen', 1, (-.3, .15, .6), group='roll')


def packs(clay, back):
    """What it hauls: a rug on its back, a sack on each flank, a crate and a roll of felt on top."""
    clay.ball(back.to(-6, 25, 0), (10, 12.4, 13), RUG)
    for k in (1, -1):
        clay.ball(back.to(-6, 21.5, 13.4 * k), (5.2, 5.6, 3.6), SACK.like(group='sack%d' % k))
        clay.limb([back(-6, 26.5, 13.6 * k), back(-6, 29, 13.4 * k)], (1.4, 2.4), SACK.like(group='sack%d' % k))
        clay.limb([back(-6, 37, 5 * k), back(-6, 33.5, 11.6 * k), back(-6, 27.6, 15 * k)], (.7, .7, .7), ROPE)
    a, b = (-11, 36.5, -5.5), (0, 46, 5.5)
    at = lambda f, u, s: back(b[0] if f else a[0], b[1] if u else a[1], b[2] if s else a[2])
    for side in (((0, 1, 0), (1, 1, 0), (1, 1, 1), (0, 1, 1)), ((0, 0, 1), (1, 0, 1), (1, 1, 1), (0, 1, 1)), ((0, 0, 0), (1, 0, 0), (1, 1, 0), (0, 1, 0)),
                 ((1, 0, 0), (1, 0, 1), (1, 1, 1), (1, 1, 0)), ((0, 0, 0), (0, 0, 1), (0, 1, 1), (0, 1, 0))):
        clay.sheet([at(*c) for c in side], WOOD)
        for one, two in zip(side, side[1:] + side[:1]):
            clay.limb([at(*one), at(*two)], (1.1, 1.1), BATTEN, smooth=False)
    clay.limb([back(-15.4, 37.4, -8), back(-15.4, 38, 0), back(-15.4, 37.4, 8)], (3.1, 3.1, 3.1), FELT)


def mammoth(clay, away, low=0, rear=0, side=0, roll=0, nod=0, look=0, feet=((0, 0), (0, 0), (0, 0), (0, 0)), trunk=HANG, eye='open', tail=0, puff=0, chips=(), folded=False, fwd=0, over=0, load=False):
    """`rear`: up on its hind legs; `over`: down on its side, its legs towards us or away; `feet`: how far forward and how high, fore right, fore left, hind right, hind left; `trunk`: its bends, held by the head; `load`: the traders' old one, under its packs and no snow."""
    root = Joint((-3 + fwd + 5 * over * away, 3.5 * over / 1.4, side + 13 * over / 1.4 - 7)).to(0, 0, 0, roll=-over).to(0, 0, 7)
    back = root.to(-14, 0, 0, pitch=rear).to(14, low, 0, roll=roll)
    for f, u, size, skin in ((-2, 25, (17, 11 + puff, 11 + puff), COAT), (7, 28, (11, 12 + puff, 11), COAT), (-14, 23, (9, 11.5, 10.5), COAT), (-3, 16.5, (17.5, 8, 11.8), SKIRT)):
        clay.ball(back.to(f, u, 0), size, skin)
    if load:
        packs(clay, back.to(0, puff, 0))
    else:
        clay.ball(back.to(6, 39 + puff, 0), (8.5, 2.8, 8), SNOWCAP)
        clay.ball(back.to(-6, 35.4 + puff, 0), (6, 2.2, 6), SNOWCAP)
    head = back.to(20, 33, 0, pitch=-nod - rear * .5, yaw=look)
    clay.ball(head, (8.5, 9.5, 8.5), COAT.like(group='head'))
    clay.ball(head.to(-2, 7.5, 0), (6.5, 6, 7), COAT.like(group='head'))
    if not load:
        clay.ball(head.to(-2.5, 12.4, 0), (6, 2.6, 6.2), SNOWCAP)
    for s, f, u, r in ((-6.4, .5, 0, 2), (-3.4, 3.6, -2.5, 2.2), (0, 4.6, 1, 2.3), (3.4, 3.8, -1, 2.2), (6.6, 1.2, 1.5, 1.9)):
        clay.limb([head(1.5, 12, s * .4), head(4 + f, 7, s * .9), head(4.6 + f, u, s * 1.1)], (1.8, r, .5), LOCK.like(group='lock%d' % (s * 10)))
    for k in (1, -1):
        clay.ball(head.to(-4.5, 1.5, 9.2 * k, yaw=-.5 * k, roll=.25 * k), (3.6, 5, 1.8), COAT.like(group='ear%d' % k, rag=(1.5, 3)))
        clay.limb([head(5, -6, 4.5 * k), head(9, -14, 8 * k), head(16, -18.5, 9.5 * k), head(23, -15, 8 * k), head(25.5, -8, 6 * k)], (2.7, 2.7, 2.4, 1.7, .6), TUSK)
    clay.limb([head(*p) for p in trunk], (5, 4.2, 3.4, 2.7, 1.9), TRUNK)
    if not away:
        clay.face(head(6, -1, 7.6), MAMMOTH_EYE[eye], MAMMOTH_KEY, near=3)
    for n, (f, s) in enumerate(((9, 7), (9, -7), (-15, 7), (-15, -7))):
        fwd, up = feet[n]
        hip = back(f, 15, s)
        foot = root(f + fwd, 2.6 + up, s)
        knee = np.array(mix(hip, foot, .55)) + ((2, 0, 0) if n < 2 else (-1, 0, 0))
        if folded:
            knee = np.array(mix(hip, foot, .5)) + (3, 1, 0)
        clay.limb([hip, knee, foot], (6, 5, 4.7), COAT.like(group='leg%d' % n, rag=(.8, 5)))
        base = Joint(foot)
        clay.ball(base.to(0, -.4, 0), (5.2, 2.6, 5), HOOF)
        for t in (-3, 0, 3):
            clay.ball(base.to(4.4 - abs(t) * .35, -1.3, t), (1.5, 1.5, 1.3), TUSK.like(group=None))
    clay.limb([back(-22, 27, 0), back(-26, 21, tail), back(-26, 13, tail * 2)], (1.8, 1.3, 2), COAT.like(group='tail'))
    for f, u, s in ((3, 8, 11), (-6, 8.5, 11.5), (-13, 9.5, 11), (-4, 8, -11), (5, 8, -11)) if over < .3 and not load else ():
        clay.face(back(f, u + abs(low) * .3, s), ICICLE if f % 2 else ICICLE[2:], ICE, near=5)
    for f, u, s, r in chips:
        clay.ball(Joint((f, u, s)), (r, r, r), SNOWCAP.like(rag=None, group=None))


def mammoth_pose(anim, i):
    if anim == 'idle':
        sway = (0, 1, 0, -1)[i]
        return dict(low=(0, -1, -1, 0)[i], puff=(.6, 0, 0, .4)[i], side=sway * .8, roll=sway * .025, nod=(0, .04, .05, .02)[i], tail=sway * 2, eye=('open', 'open', 'shut', 'open')[i],
                    trunk=((7, -2, 0), (11, -10, 0), (10.5 + sway * .5, -19, sway), (12 + sway, -25.5, sway * 2), (16 + sway * .6, -26 + (i == 2) * 2, sway * 2.5)))
    if anim == 'walk':
        go = i / 6 * 2 * np.pi
        step = lambda off: (6 * np.cos(go + off), max(0, np.sin(go + off + np.pi)) * 4.5)
        c = np.cos(go)
        return dict(low=(0, -2, 0)[i % 3], roll=.05 * np.sin(go), nod=(.03, .12, .05)[i % 3], tail=2 * c, feet=(step(0), step(np.pi), step(np.pi * 1.35), step(np.pi * .35)),
                    trunk=((7, -2, 0), (11, -10, c), (10.5 - c, -19, 2 * c), (12 - 2 * c, -25.5, 3 * c), (16 - 2 * c, -26, 3.5 * c)))
    lifted = ((7, -2, 0), (13, -4, 0), (18, 1, 0), (19, 7, 0), (15, 10.5, 0))
    if anim == 'windup':  # up it goes, whole, on two legs, and hangs there
        return [dict(low=-3, nod=.25, eye='fierce', trunk=((7, -2, 0), (11, -9, 0), (14, -15, 0), (18, -17, 0), (21, -14, 0)), feet=((3, 0), (3, 0), (1, 0), (1, 0))),
                dict(fwd=7, rear=.42, eye='fierce', nod=-.05, trunk=lifted, feet=((2, 14), (5, 9), (2, 0), (0, 0)), tail=3, folded=True),
                dict(fwd=11, rear=.5, eye='fierce', nod=-.05, trunk=lifted, feet=((0, 21), (3, 15), (2, 0), (0, 0)), tail=4, folded=True)][i]
    if anim == 'attack':
        flat = ((7, -2, 0), (13, -6, 0), (19, -6, 0), (24, -2, 0), (27, 3, 0))
        return [dict(fwd=6, rear=.24, eye='fierce', nod=.1, trunk=lifted, feet=((8, 9), (10, 6), (2, 0), (0, 0)), tail=3),
                dict(low=-5, rear=-.1, eye='fierce', nod=.3, trunk=flat, feet=((7, 0), (9, 0), (2, 0), (0, 0)), tail=-2,
                     chips=((24, 5, 17, 2.2), (29, 9, 13, 1.6), (13, 5, 22, 2), (28, 6, -17, 2), (8, 8, 21, 1.3))),
                dict(low=-4, rear=-.06, eye='fierce', nod=.22, trunk=flat, feet=((7, 0), (9, 0), (2, 0), (0, 0)), chips=((30, 2, 16, 1.8), (14, 2, 26, 1.7), (33, 3, -14, 1.5)))][i]
    if anim == 'hurt':
        return dict(low=-1, rear=.12, nod=-.28, roll=-.08, eye='shut', trunk=((7, -2, 0), (13, -4, 0), (17, -1, 2), (17, 5, 4), (13, 8, 5)), feet=((-3, 0), (0, 3), (0, 0), (0, 0)), tail=4)
    limp = ((7, -3, 0), (11, -10, 0), (13, -17, -2), (17, -22, -4), (22, -23, -5))
    return [dict(low=-3, rear=-.16, nod=.2, eye='shut', feet=((3, 0), (-2, 0), (0, 0), (0, 0)), folded=True, fwd=-3),
            dict(low=-5, rear=-.1, nod=.15, eye='shut', feet=((7, 0), (2, 0), (1, 0), (0, 0)), folded=True, over=.4, fwd=-4),
            dict(low=-2, nod=.1, eye='shut', trunk=limp, feet=((4, 0), (0, 3), (2, 0), (-3, 2)), over=.95, fwd=-4),
            dict(nod=.12, eye='shut', trunk=limp, feet=((3, 0), (-1, 2), (3, 0), (-3, 1)), over=1.42, fwd=-4, chips=((26, 3, 17, 2), (4, 3, 26, 1.7), (-24, 3, 14, 1.8))),
            dict(nod=.16, eye='shut', trunk=limp, feet=((3, 0), (-1, 0), (3, 0), (-3, 0)), over=1.34, fwd=-4)][i]


# ---- wendigo: a famine that found a deer's head --------------------------------------------------------------------------------------------
DRIFTS = noise(128, 128, 3, 12, 2.2)


def rimed(clay, cel, m, v, much=.6):
    """Frost lies along whatever looks up."""
    patch = DRIFTS[(clay.ly + 60).astype(int) % 128, (clay.lx + 60).astype(int) % 128]
    white = m & ((clay.n[..., 1] > .4) | (v > .74)) & (patch < much)
    cel.fill(white, 'rime', 3 + (v > .35).astype(int) + (v > .75))


def withered(clay, cel, m, v):
    """Skin dried on the sinews."""
    cel.shade(m & (np.mod(clay.lx + np.sin(clay.ly * .7) * .8, 3) < 1) & (v < .75), -1)
    rimed(clay, cel, m, v)


def ribbed(clay, cel, m, v):
    p, _ = clay.own(m)
    cel.shade(m & (np.mod(p[..., 1] + 20, 3) < 1.1) & (np.abs(p[..., 2]) > 1), -2)


def clawed(clay, cel, m, v):
    """A finger ends in more nail than finger."""
    nail = m & (clay.ly > clay.ly[m].max() * .5)
    cel.fill(nail, 'ivory', 1 + (v > .1).astype(int) + (v > .6))


def shining(clay, cel, m, v):
    """By night it gives a cold light of its own."""
    cel.glow = np.where(m, C('ice', 1) + (v > .2) + (v > .75), cel.glow)


HUSK = Skin('basalt', 1, (-.15, .35, .85), over=withered, group='husk')
RIBS = HUSK.like(over=ribbed)
RUFF = Skin('pelt', 0, (-.2, .2, .62), rag=(3, 4), grain=fur(1.7, 6, .3), group='mane', over=lambda clay, cel, m, v: rimed(clay, cel, m, v, .6))
HORN = Skin('ash', 1, (-.1, .4, .85), group='horn', line=0, over=lambda clay, cel, m, v: rimed(clay, cel, m, v, .55))
SKULL = Skin('ivory', 1, (-.1, .3, .75), group='head')
MIST = Skin('mist', 1, (.0, .5), group='mist', line=0, over=shining)
RAGS = Skin('pelt', 0, (-.1, .3, .8), group='rags')
WENDIGO_FACE = ['....fflhh....', '..fflLlhhhd..', '.flllLlhhhhd.', '.KKhhlLhhhKK.', '.KKKKhLlhKKK.', '.KKKKKLhKKKK.', '.KkcKKLhKckK.', '.dKKKhLhhKKd.', '..dddhLlhhd..', '....dhLlhd...', '....dhlLhd...', '.....hlLhdd..', '.....hlKKdd..', '.....dKKKKd..', '.....dKKKKd..', '......dKKd...', '......d..d...']
WENDIGO_FACES = {'open': {}, 'wide': {15: '.....thKKht..', 16: '.....tKKKKt..', 17: '.....KKKKKK..', 18: '......dKKd...', 19: '......hddd...', 20: '.......dd....'},
                 'shut': {6: '.KKKKKLhKKKK.'}}
WENDIGO_KEY = {'K': INK, 'k': (INK, C('ice', 0)), 'c': (C('ice', 0), C('ice', 4)), 'L': C('ivory', 4), 'l': C('ivory', 3), 'h': C('ivory', 2), 'd': C('ivory', 1), 'f': C('rime', 5), 't': C('ivory', 3)}
WENDIGO_LAID = ['...ffl..........', '..flLLlhh.......', '.flKKLLLlhhh....', '.hKKKKllLLLlhh..', '.hKKKKKhhlLLLlh.', '.dhKKKhhhhhhKKKK', '..dhhhhhhhhKKKKd', '...ddtdtdtdKKd..', '.....d.d.d......']


def wendigo(clay, away, hip=(0, 0, 0), lean=.15, roll=0, twist=0, hands=((8, 15, 12), (8, 15, -12)), claws=((.4, -1, 0), (.4, -1, 0)), spread=.5, nod=0, look=0, tilt=0, eyes='open', drift=0, trail=0, sink=0):
    """`trail`: how far behind the mist of its legs streams; `sink`: 1 its legs are gone."""
    root = Joint((hip[0], hip[1], hip[2]))
    hips = root.to(0, 19.5 - 15 * sink, 0, roll=roll)
    back = hips.to(0, 0, 0, pitch=-lean, yaw=twist, roll=roll)
    chest = back.to(1, 12, 0, pitch=-lean * .6)
    clay.limb([hips.at, back(-1.5, 5, 0), chest(0, 0, 0)], (2.6, 2.3, 3), HUSK)
    clay.ball(chest, (4.4, 5.6, 6.2), RIBS)
    clay.ball(chest.to(-2, 5.4, 0), (4.4, 3.4, 6.4), RUFF)
    clay.ball(hips.to(0, .6, 0), (2.9, 1.7, 3.9), RAGS)
    for f, s, long in ((2.4, 3, 8), (2.8, -.2, 11), (2.2, -3.4, 7), (-2.4, 3, 6), (-2.8, -.6, 10), (-2.2, -3.2, 7)):  # what is left of a pelt, or of a coat
        clay.limb([hips(f * .7, 0, s), hips(f, -long * .5, s * 1.1), hips(f * .8 - trail * .2, -long, s * 1.2)], (1.3, 1, .4), RAGS)
    head = chest.to(5, 8.5, 0, pitch=lean * 1.2 - .45 - nod, yaw=look, roll=tilt)
    clay.limb([chest(1.5, 3, 0), head(-1, -1, 0)], (2.8, 2.4), RUFF.like(rag=(1.6, 3)))
    clay.limb([head(-1.5, .5, 0), head(3, 0, 0), head(8.5, -1.5, 0)] if away else [head(-1.5, 1, 0), head(1, .5, 0)], (3.6, 3.2, 2) if away else (3.4, 3.2), SKULL)
    crown = Joint(head.at, root.r).to(0, 0, 0, pitch=-lean * .35 - nod * .5, yaw=look, roll=tilt)
    if not away:
        if eyes == 'laid':  # on its cheek
            clay.face(head.at, WENDIGO_LAID, WENDIGO_KEY, near=8, mid=(3, 3))
        else:
            rows = {**dict(enumerate(WENDIGO_FACE)), **WENDIGO_FACES[eyes]}
            clay.face(head(2.5, -2.5, 0), [rows[i] for i in sorted(rows)], WENDIGO_KEY, near=6, mid=(6, 6))
    for n, k in ((0, 1), (1, -1)):
        beam = [crown(-1, 3, 1.6 * k), crown(-2, 6, 7 * k), crown(-1.5, 7.5, 13 * k), crown(-1, 12.5, 18 * k)]
        clay.limb(beam, (1.5, 1.35, 1.1, .6), HORN)
        for a, b, r in (((-2, 6, 7), (-1, 12, 7.5), .6), ((-1.8, 7.3, 11), (-2, 14, 12.5), .6), ((-1.5, 8.5, 14), (-1, 8, 19.5), .55)):
            clay.limb([crown(a[0], a[1], a[2] * k), crown(b[0], b[1], b[2] * k)], (.95, r), HORN)
        shoulder = chest(0, 4, 6.2 * k)
        hand = root(*hands[n])
        elbow = np.array(mix(shoulder, hand, .5)) + np.array((-3.5, -.5, 3.5 * k))
        clay.limb([shoulder, elbow, hand], (2.1, 1.6, 1.4), HUSK.like(group='arm%d' % n))
        aim = np.array(claws[n], float) / np.linalg.norm(claws[n])
        out = np.cross(aim, clay.view[2])
        for t in (-1, 0, 1):
            way = aim + out * t * .55 * spread * 2
            clay.limb([hand, hand + way * 3.2 + out * t * .8, hand + way * 6.5 + np.array((1.2, 0, 0))], (1.05, .9, .5), HUSK.like(group=None, over=clawed, base=2))
        if sink < .9:
            knee = hips(2, -8 + 5 * sink, 3.6 * k)
            for t, (a, b) in enumerate(((0, 0), (1.5, 1), (-1.5, -1))):
                wave = np.sin(drift + t * 2 + n) * 1.2
                end = [root(-1 + a - trail * .5 + wave * .5, 5.5, (3.8 + b) * k), root(-2 + a - trail + wave * 1.4, 1.5 + abs(b) * 1.8, (4.2 + b * 1.6) * k)]
                if t:
                    clay.limb([mix(knee, end[0], .35)] + end, (1.1, 1, .4), MIST.like(group=None))
                else:
                    clay.limb([hips(0, -1, 2.6 * k), knee] + end, (2, 1.6, 1.2, .5), HUSK.like(group='leg%d' % n, over=fading))


def fading(clay, cel, m, v):
    """Flesh turns to mist below the knee."""
    end = clay.ly[m].max()
    cel.fill(m & (clay.ly > end * .5), 'mist', (v > .1).astype(int) + (clay.ly > end * .75) + (v > .7))


def wendigo_pose(anim, i):
    if anim == 'idle':
        return dict(hip=(0, (0, 1, 2, 1)[i], 0), drift=i * np.pi / 2, tilt=(0, 0, .16, .16)[i], hands=((7, 17 + (0, 0, 1, 1)[i], 13.5), (7, 17 + (0, 0, 1, 1)[i], -13.5)), spread=(.4, .5, .6, .5)[i])
    if anim == 'walk':  # it does not step: it comes, swaying
        s, c = np.sin(i / 6 * 2 * np.pi), np.cos(i / 6 * 2 * np.pi)
        return dict(hip=(0, 1.5 + 2.4 * s, 1.5 * c), lean=.4 + .1 * s, twist=.28 * c, tilt=.16 * c, drift=i / 6 * 2 * np.pi, trail=7 + 3 * c, nod=.12 * s,
                    hands=((6 - 9 * c, 15 + 4 * abs(c), 12), (6 + 9 * c, 15 + 4 * abs(c), -12)), claws=((-.6 * c, -1, .1), (.6 * c, -1, -.1)), spread=.55)
    if anim == 'windup':  # it opens like a tree in winter
        return [dict(hip=(0, -2, 0), lean=.4, hands=((8, 22, 17), (8, 22, -17)), claws=((.3, .3, .8), (.3, .3, -.8)), spread=.7, eyes='wide'),
                dict(hip=(-1, 2, 0), lean=-.1, hands=((4, 37, 23), (4, 37, -23)), claws=((.2, 1, .35), (.2, 1, -.35)), spread=1, eyes='wide', nod=-.1, drift=1),
                dict(hip=(-2, 3, 0), lean=-.2, hands=((3, 41, 25), (3, 41, -25)), claws=((.2, 1, .45), (.2, 1, -.45)), spread=1.15, eyes='wide', nod=-.1, drift=2)][i]
    if anim == 'attack':
        return [dict(hip=(4, 2, 0), lean=.3, hands=((15, 31, 21), (17, 31, -19)), claws=((.8, -.3, .3), (.8, -.3, -.3)), spread=1, eyes='wide', nod=-.1, trail=3),
                dict(hip=(7, -1, 0), lean=.55, hands=((19, 11, 15), (14, 11, -21)), claws=((.6, -.9, -.4), (.6, -.9, .4)), spread=1.1, eyes='wide', nod=-.15, trail=8),
                dict(hip=(6, -1, 0), lean=.5, hands=((16, 10, 12), (12, 10, -18)), claws=((.3, -1, -.3), (.3, -1, .3)), spread=.8, eyes='open', nod=-.1, trail=6)][i]
    if anim == 'hurt':
        return dict(hip=(-4, 0, 0), lean=-.35, tilt=-.25, hands=((6, 30, 15), (8, 27, -14)), claws=((1, .5, .3), (1, .4, -.3)), spread=.8, eyes='shut', trail=-3)
    return [dict(hip=(-3, 0, 0), lean=-.3, tilt=-.2, hands=((5, 28, 14), (7, 25, -13)), claws=((1, .4, .3), (1, .4, -.3)), spread=.8, eyes='shut', trail=-2),
            dict(hip=(-1, 0, 0), sink=.45, lean=.35, hands=((9, 12, 12), (9, 12, -12)), eyes='open', trail=2),
            dict(hip=(-5, 0, 0), sink=.85, lean=.7, hands=((9, 4, 11), (9, 4, -11)), claws=((1, -.3, .3), (1, -.3, -.3)), eyes='shut', trail=4),
            dict(hip=(-9, 1, 0), sink=1, lean=.98, nod=-.1, hands=((8, 3, 13), (7, 3, -12)), claws=((1, -.1, .4), (1, -.1, -.4)), eyes='laid'),
            dict(hip=(-9, 0, 0), sink=1, lean=1.12, nod=-.25, hands=((7, 2, 14), (6, 2, -13)), claws=((.6, -.1, .8), (.6, -.1, -.8)), spread=.8, eyes='laid')][i]


# ---- wings and heads, for the three that have them --------------------------------------------------------------------------------------------
def folded(clay, lx, ly):
    """A wing's skin between two of its fingers: light just behind one, dark before the next."""
    return .42 - .84 * lx


def between(a, b, k):
    """Wings on their way from one shape to another."""
    return [np.asarray(p, float) * (1 - k) + np.asarray(q, float) * k for p, q in zip(a, b)]


FOUR, THREE = ((38, -3), (35, 14), (26, 23), (14, 25)), ((38, -3), (33, 18), (18, 26))
SHUT = ((0, 0, 0), (-7, 4, 6), (1, 2, 11), (-19, -2, 15), (-22, -4, 11), (-21, -5, 7), (-16, -6, 3), (-13, -3, 1))  # what `spread` gives, laid along its back


def spread(flap, tip, size=1.0, sweep=0.0, reach=1.0, hang=1.1, fingers=THREE):
    """A wing held open. `flap`: how high its arm goes, `tip`: its hand, in radians; `sweep`: how far back; `reach`: 1 as wide as it can;
    `hang`: how its skin falls from the arm, 0 flat behind it, pi/2 straight down."""
    out = []
    for a, b in ((0, 0), (10, -4), (20, -9)) + fingers + ((1, 14),):
        a, b = a * size * reach, b * size
        arm, hand = min(a, 20 * size * reach), max(0, a - 20 * size * reach)
        out.append((-b * np.cos(hang) - sweep * a, arm * np.sin(flap) + hand * np.sin(tip) - b * np.sin(hang), arm * np.cos(flap) + hand * np.cos(tip)))
    return out


def facing(clay, away, w):
    """How far a pair of wings turns on the back so that both are seen whole: `w` 1, flat to us."""
    f = clay.view @ (1, 0, 0)
    return w * (np.arctan2(abs(f[0]), abs(f[2]))) * (-1 if away else 1)


def wing(clay, j, k, pts, skin, bone, claw=None):
    """`pts`: elbow after shoulder, wrist, the tips of its fingers, then where it joins the flank, all from the shoulder `j`; `k`: 1 right, -1 left."""
    s, e, w, *tips, end = [j(f, u, side * k) for f, u, side in pts]
    for a, b in zip(tips, tips[1:]):
        clay.sheet([w, a, mix(mix(a, b, .5), w, .2), b], skin, fan=True)
    clay.sheet([w, tips[-1], mix(mix(tips[-1], end, .5), w, .16), end, s, e], skin, fan=True)
    clay.limb([s, e, w], (2.4, 1.9, 1.6), bone, smooth=False)
    for t in tips:
        clay.limb([w, mix(mix(w, t, .5), j(0, 40, 0), .04), t], (1.25, 1, .6), bone)
    if claw:
        clay.limb([w, np.array(w) + (1.5, 3.5, 0)], (1.3, .4), claw)


def skull(clay, j, size, skin, belly, horn, jaw=0, away=False, eye=None, key=None, breath=None, horns=((-1, 3.2, 2), (-6, 6.5, 4), (-11, 11, 4.5)), nose=None, old=None):
    """A dragon's head on the joint `j`; `jaw`: how far open, in radians; `breath`: what burns inside."""
    z = size
    clay.ball(j, (4.6 * z, 3.9 * z, 3.9 * z), skin)
    clay.limb([j(1 * z, .3 * z, 0), j(6 * z, .2 * z, 0), j(10 * z, -.4 * z, 0)], (3.4 * z, 2.9 * z, 2.5 * z), skin)
    if nose:
        clay.ball(j.to(10 * z, -.3 * z, 0), (2.7 * z, 2.5 * z, 2.5 * z), nose)
    for k in (1, -1):
        clay.ball(j.to(10.3 * z, 1.5 * z, 1.3 * z * k), (1.2 * z, 1 * z, 1 * z), nose or skin)
        clay.ball(j.to(2.6 * z, 2.7 * z, 2.5 * z * k, pitch=-.3), (2.6 * z, 1.2 * z, 1.4 * z), skin)
        clay.limb([j(*(np.array(p) * z * (1, 1, k))) for p in horns], (1.8 * z, 1.4 * z, .9 * z, .3 * z)[:3 if len(horns) == 3 else 4], horn)
    low = j.to(-.5 * z, -1.6 * z, 0, pitch=-jaw)
    clay.limb([low(0, 0, 0), low(5 * z, -.7 * z, 0), low(9.3 * z, -.3 * z, 0)], (2.8 * z, 2.1 * z, 1.7 * z), belly)
    if jaw > .15 and breath:
        inner = j.to(0, -1.5 * z, 0, pitch=-jaw * .5)
        clay.limb([inner(1 * z, 0, 0), inner(5 * z, 0, 0), inner(7.5 * z, 0, 0)], (2 * z, 2.2 * z, 1.4 * z), breath)
    if jaw > .15:
        for f in (4.5, 7, 9.3):
            for s in (1, -1):
                clay.limb([j(f * z, -1.8 * z, 1.9 * z * s), j(f * z, -3.6 * z, 1.9 * z * s)], (.8, .3), TUSK.like(base=3, group=None))
    for k in (1, -1) if old else ():  # cheek spines, white brows, a beard of soft thorns
        for n, (f, u, long) in enumerate(((-2, -.4, 5.5), (-1.6, -2.4, 5), (-.6, -4, 3.8))):
            root = j(f * z, u * z, 3 * z * k)
            clay.limb([root, j((f - long) * z, (u + .9 - n) * z, 4.2 * z * k)], (1.5 * z, .4), old.like(ramp='ember', base=1, group=None))
        clay.limb([j(5 * z, 3 * z, 2.5 * z * k), j(2 * z, 4.3 * z, 3.1 * z * k), j(-.6 * z, 4.1 * z, 3.6 * z * k)], (.8 * z, 1.1 * z, .5 * z), old)
    for f in (8.2, 6, 3.8) if old else ():
        clay.limb([low(f * z, -1.4 * z, 0), low((f - 1.2) * z, -4 * z, 0), low((f - 3.4) * z, -6.2 * z, 0)], (1 * z, .8 * z, .3), old)
    if eye and not away:
        clay.face(j(3 * z, 1.1 * z, 3.6 * z), eye, key, near=3)


# ---- wyvern --------------------------------------------------------------------------------------------------------------------------------------
def spotted(clay, cel, m, v):
    """Red freckles along the back."""
    p, n = clay.own(m)
    cel.fill(m & (n[..., 1] > .35) & (np.mod(p[..., 0] + 40, 4.2) < 1.6) & (np.mod(p[..., 2] + 40 + 1.5 * np.mod(np.floor((p[..., 0] + 40) / 4.2), 2), 3.6) < 1.5), 'gilt', 1)


GOLD = Skin('gilt', 0, (-.3, .08, .5, .86), grain=scales(4, 3, .22), group='gold')
SAIL = Skin('ember', 0, (-.45, -.02, .42, .85), grain=folded, group=None, line=0)
SAILBONE = Skin('gilt', 0, (-.3, .1, .6), group='bone')
WHITEHORN = Skin('ivory', 1, (-.2, .25, .7), group='horn')
PALE = Skin('ivory', 1, (-.35, .0, .45), group='pale')
MAW = Skin('red', 0, (.1, .7), group='maw')
WYVERN_EYE = {'open': ['pppp.', '.kwpp', '..kk.'], 'glare': ['pp...', '.pppp', '.kwwp', '..kk.'], 'shut': ['.....', 'ppppp', '.kkk.']}
WYVERN_KEY = {'k': C('gilt', 0), 'w': (C('flame', 4), C('flame', 4)), 'p': INK}


def wyvern(clay, away, up=0, fwd=0, pitch=0, flap=.6, tip=.6, reach=1, sweep=.1, neck=((6, 3, 0), (12, 8, 0), (16, 13, 0)), nod=0, jaw=0, eye='open', tail=0, legs=0, roll=0, down=0, hang=1.1, show=.75, look=0, rest=False, puff=0):
    """`flap`, `tip`, `hang`, `show`: its wings; `legs`: 0 they trail, 1 its claws reach out; `down`: how far it has fallen;
    `rest`: its wings shut, its tail round it; `puff`: breath in its side."""
    # at rest its side is to us: from before, its neck would hide all of it
    body = Joint((fwd - 1, 34 + up - down, 0)).to(0, 0, 0, pitch=pitch, roll=roll, yaw=-.8 * (rest and not away))
    clay.ball(body, (8.5, 6.2 + puff, 5.8 + puff), GOLD.like(over=spotted))
    clay.ball(body.to(-8, -1, 0, pitch=.1), (7, 5, 4.7), GOLD.like(over=spotted))
    clay.ball(body.to(3, -2.4, 0), (7.5, 4.6, 4.4), PALE)
    ends = [body(-12, -.5, 0), body(-21, -2.5, tail * .5), body(-29, -1, tail * 1.6), body(-36, 4, tail * 2.6)]
    if rest:
        ends[1:] = body(-19, -3.5, 7), body(-13, -4.5, 16), body(0, -4.5, 20)
    clay.limb(ends, (4, 2.8, 1.9, 1.1), GOLD.like(group='tail'))
    back = np.array(ends[3]) - ends[2]
    back = back / np.linalg.norm(back)
    out = np.cross(back, clay.view[2])
    clay.sheet([ends[3] - back * 1.5, ends[3] + back * 1 + out * 4, ends[3] + back * 8, ends[3] + back * 1 - out * 4], SAIL.like(base=2, grain=None, group='dart'))
    clay.limb([body(*neck[0]), body(*neck[1]), body(*neck[2])], (5, 3.8, 3.2), GOLD.like(group='gold'))
    head = Joint(body(*neck[2]), body.r).to(1.5, .5, 0, pitch=-pitch * .7 - .25 - nod, yaw=look * (-1 if away else 1))
    skull(clay, head, 1.06, GOLD.like(group='head'), PALE.like(group='jaw'), WHITEHORN, 0 if away else jaw, away, WYVERN_EYE[eye], WYVERN_KEY, MAW)
    for k in (1, -1):
        wing(clay, body.to(2.5, 4 + puff, 3.6 * k, yaw=facing(clay, away, show)), k, SHUT if rest else spread(flap, tip, .92, sweep, reach, hang, FOUR), SAIL, SAILBONE, WHITEHORN)
        long = 1 - .8 * max(0, down - 17) / 12
        hip = body(-7, -3.5 * long, 3.8 * k)
        knee = body(-8 + legs * 7, -9 * long, 5 * k)
        foot = body(-13 + legs * 19, (-12 + legs * 1.5) * long, 5 * k)
        clay.limb([hip, knee, foot], (3, 2.1, 1.5), GOLD.like(group='leg%d' % k))
        for t in (-1, 0, 1):
            clay.limb([foot, np.array(foot) + (body(2.5 * legs - 1, -2.6 * long, t * 1.6) - body.at), np.array(foot) + (body(4 * legs - 1, -5 * long, t * 2) - body.at)], (1.2, 1, .4), WHITEHORN)


BEAT = [(.95, .75, 1, -1), (.35, .95, 1, 1), (-.45, -.1, 1, 2), (.2, -.75, .8, 0)]  # its arm, its hand, its reach, and how the body rides on it


def wyvern_pose(anim, i):
    if anim == 'idle':
        a, b, r, u = BEAT[i]
        return dict(flap=a, tip=b, reach=r, up=u, tail=(1, 2, 0, -2)[i], legs=.15, nod=(0, .06, .1, .04)[i], pitch=.12)
    if anim == 'walk':
        a, b, r, u = [(.95, .8, 1, -1), (.55, 1.05, 1, 0), (.0, .5, 1, 2), (-.5, -.25, 1, 2), (-.1, -.8, .85, 1), (.5, -.35, .75, -1)][i]
        return dict(flap=a, tip=b, reach=r, up=u, tail=(0, 1.5, 2, 0, -1.5, -2)[i], sweep=.2, neck=((6, 2, 0), (13, 4, 0), (18, 7, 0)), nod=-.1, pitch=-.06)
    if anim == 'windup':  # it stands up on its own wings, claws out
        coil = ((5, 4, 0), (7, 10, 0), (9, 15, 0))
        return [dict(up=-1, pitch=.25, flap=.1, tip=.5, legs=.4, eye='glare', nod=.1, neck=((6, 3, 0), (10, 9, 0), (13, 14, 0))),
                dict(up=4, pitch=.6, flap=.5, tip=.9, legs=.9, eye='glare', nod=-.05, jaw=.45, neck=coil, fwd=-2, tail=2, show=1, look=-.35),
                dict(up=6, pitch=.7, flap=.65, tip=1.0, legs=1.05, eye='glare', nod=-.15, jaw=.8, neck=coil, fwd=-3, tail=-2, show=1, look=-.55)][i]
    if anim == 'attack':
        long = ((7, 1, 0), (15, 1, 0), (22, 1, 0))
        return [dict(up=-2, fwd=3, pitch=-.1, flap=.55, tip=.95, sweep=.15, hang=1.25, legs=.8, eye='glare', jaw=.7, neck=long),
                dict(up=-11, fwd=5, pitch=-.3, flap=.6, tip=.75, sweep=.3, hang=1.35, legs=1, eye='glare', jaw=.75, neck=long, nod=-.1, tail=1),
                dict(up=-9, fwd=5, pitch=-.12, flap=-.2, tip=.2, sweep=.3, legs=.7, eye='glare', jaw=.1, neck=long, nod=.05)][i]
    if anim == 'hurt':
        return dict(up=2, fwd=-3, pitch=.45, flap=.1, tip=-.6, legs=.5, eye='shut', jaw=.5, nod=-.4, tail=4, roll=.2, neck=((5, 4, 0), (8, 10, 0), (8, 16, 0)))
    if anim == 'lie':  # it has come down, and lies round what warmth there is
        return dict(rest=True, down=25, puff=1.2 * i, show=0, eye='shut', neck=((8, 1, 1), (15, -1, 6), (14, -3.5, 13)), nod=-.25)
    limp = ((7, 0, 0), (14, -2, 0), (20, -4, 0))
    return [dict(down=2, pitch=.35, flap=.3, tip=-.9, reach=.8, eye='shut', jaw=.4, nod=-.3, tail=3, roll=.25, neck=((5, 4, 0), (9, 9, 0), (11, 14, 0))),
            dict(down=11, pitch=-.2, flap=.95, tip=1.15, reach=.85, eye='shut', roll=.25, neck=limp, tail=-2),
            dict(down=21, pitch=-.25, flap=.7, tip=.95, reach=.95, eye='shut', roll=.12, neck=limp, tail=-3, nod=-.2),
            dict(down=26, flap=.42, tip=-.02, hang=1.0, reach=1, eye='shut', neck=((7, 0, 0), (15, -1, 2), (21, -2.5, 4)), tail=3, nod=-.25, sweep=.2),
            dict(down=27, flap=.36, tip=-.2, hang=.95, reach=1, eye='shut', neck=((7, 0, 0), (15, -2, 2), (21, -3.5, 4)), tail=3, nod=-.3, sweep=.2)][i]


# ---- the frost drake, and Fafnyr -----------------------------------------------------------------------------------------------------------------
def plated(ramp, lo, glow=None, hot='flame'):
    """The broad scales of a belly, from the throat to between the legs. `glow`: how strong the fire behind them is by night, `hot` its ramp."""
    def over(clay, cel, m, v):
        p, n = clay.own(m)
        front = m & (np.abs(n[..., 2]) < .62) & (n[..., 0] * .75 - n[..., 1] > .42)
        seam = np.mod(p[..., 1] - p[..., 0] * .6 + 60, 3.2) < 1
        tone = lo + (v > .0) + (v > .45) + (v > .8) - seam
        cel.fill(front, ramp, tone)
        if glow:
            cel.glow = np.where(front, C(hot, 0) + np.clip(tone + glow - 2, 0, 4), cel.glow)
    return over




def aged(clay, cel, m, v):
    """A ring for every winter of a horn."""
    cel.shade(m & (np.mod(clay.ly, 3.5) < 1), -1)


MUZZLE = Skin('ash', 1, (-.2, .3, .8), group='muzzle', line=0)
WHITEHIDE = Skin('plaster', 0, (-.35, .02, .42, .82), grain=scales(5, 4, .22), group='hide')
LILAC = Skin('lilac', 0, (-.2, .3, .85), grain=folded, group='sail', line=0)
LILACBONE = Skin('lilac', 1, (-.3, .3), group='sail', line=0)
FIRE = Skin('flame', 2, (0, .5), group='fire')
FROST = Skin('frostfur', 3, (0, .5), group='fire')
FOLD = [(0, 0, 0), (-6, 7, 4), (3, 14, 5), (-33, 3, 7), (-25, -7, 9), (-11, -9, 9.5), (-8, 0, 5)]
LOW = ((8, 5, 0), (17, 9, 0), (24, 8, 0))
STYLE = {
    'frost_drake': dict(k=.76, hide=WHITEHIDE, belly=('frostfur', 2), sail=LILAC, bone=LILACBONE, horn=Skin('gilt', 0, (-.3, .2, .7), group='horn'), spike=Skin('frostfur', 2, (0, .6), group=None),
                        jaw=Skin('plaster', 2, (-.1, .5), group='jaw'), breath=FROST, head=1.25,
                        eye={'open': ['kkkkk.', '.bbwpk', '..bbb.'], 'wide': ['kk....', '.kkkkk', '.bwwpk', '..bbb.'], 'shut': ['......', 'hhhhhh', 'kkkkkk', '......']},
                        key={'k': C('plaster', 0), 'h': C('plaster', 4), 'b': (C('blue', 2), C('blue', 3)), 'w': (C('blue', 4), C('blue', 4)), 'p': INK})}


def great_wyrm(kind):
    st = STYLE[kind]
    z = st['k']

    def draw(clay, away, low=0, rear=0, side=0, roll=0, fwd=0, puff=0, neck=LOW, nod=0, look=0, jaw=0, eye='open', wings=None, show=0, tail=0, feet=((0, 0), (0, 0), (0, 0), (0, 0)), blaze=0, rest=0):
        """`neck`: its bends from the chest; `wings`: shapes as `spread` gives them, folded when None; `rest`: 1 it lies on its belly."""
        root = Joint((fwd * z, 0, side * z))
        P_ = lambda f, u, s: (f * z, u * z, s * z)
        back = root.to(-14 * z, 0, 0, pitch=rear).to(14 * z, low * z, 0, roll=roll)
        hide = st['hide']
        fire = blaze and blaze + 1 if kind == 'frost_drake' else blaze + 1
        bright = plated(st['belly'][0], st['belly'][1] + (blaze > 0), fire, st['breath'].ramp)
        shown = not (away and rest)  # from behind, a belly it lies on is not seen
        front = hide.like(over=bright) if shown else hide
        clay.ball(back.to(*P_(9, 21, 0)), P_(11, 11.5 + puff, 9.8 + puff), front)
        clay.ball(back.to(*P_(-4, 19.5, 0)), P_(13, 10, 10.3 + puff * .5), front)
        clay.ball(back.to(*P_(-16, 19, 0)), P_(10, 10.5, 9.8), hide)
        chest = back.to(*P_(12, 26, 0))
        spine = [chest(*P_(0, 0, 0))] + [chest(*P_(*p)) for p in neck]
        clay.limb(spine, tuple(np.array((9, 7, 5.6, 5)) * z), hide.like(over=throat(st, blaze, fire)) if shown else hide)
        head = Joint(spine[-1], root.r).to(2 * z, 1 * z, 0, pitch=-nod, yaw=look)
        skull(clay, head, st['head'] * z, hide.like(group='head'), st['jaw'], st['horn'], jaw, away, st['eye'][eye], st['key'], st['breath'], nose=MUZZLE)
        clay.face(head(12.5, -3.4, 1), ['bB', 'bB', '.b', '.B'], ICE, near=4)
        ends = [back(*P_(-21, 19, 0)), root(*P_(-32, 9 - rest, 2 + tail * .4)), root(*P_(-39, 4.2 - rest * 1.5, 10 + tail)), root(*P_(-38, 6 - rest * 3, 20 + tail * 1.6))]
        clay.limb(ends, tuple(np.array((8, 5, 3, 1.3)) * z), hide.like(group='tail'))
        way = np.array(ends[3]) - ends[2]
        way = way / np.linalg.norm(way)
        out = np.cross(way, clay.view[2])
        clay.sheet([ends[3] - way * z, ends[3] + way * z + out * 4.5 * z, ends[3] + way * 9 * z, ends[3] + way * z - out * 4.5 * z], st['spike'].like(base=2))
        for f in range(-20, 12, 5):  # the crest of its back
            u = 19 + 11.5 * np.sqrt(max(0, 1 - ((f + 3) / 27) ** 2))
            clay.limb([back(*P_(f + 1.5, u - 1, 0)), back(*P_(f - 1.5, u + 4, 0))], (2 * z, .4), st['spike'])
        for a, b in ((0, 1), (1, 2), (2, 3)):
            mid = np.array(mix(spine[a], spine[b], .6)) + np.array((-4, 5.2 - a * .5, 0)) * z
            clay.limb([mid, mid + np.array((-2.5, 3.2, 0)) * z], (1.7 * z, .4), st['spike'])
        shape = wings or FOLD
        for k in (1, -1):
            wing(clay, back.to(*P_(6, 27, 6.5 * k), yaw=facing(clay, away, show)), k, [np.array(p) * z for p in shape], st['sail'], st['bone'], st['horn'])
        for n, (f, s) in enumerate(((10, 8), (10, -8), (-15, 8.5), (-15, -8.5))):
            go, up = feet[n]
            foot = root(*P_(f + go + (3 if n < 2 else 4), 2 + up, s * 1.12))
            hip = back(*P_(f, 15, s))
            if n < 2:
                bend = np.array(mix(hip, foot, .5)) + np.array((-2.5 - rest * 4, rest * 3, 0)) * z
                clay.limb([hip, bend, foot], tuple(np.array((6, 4.2, 3.4)) * z), hide.like(group='leg%d' % n))
            else:
                clay.ball(back.to(*P_(f + 1, 14 + rest * 2, s), pitch=.3), P_(7.8, 8.6, 4.8), hide.like(group='leg%d' % n))
                heel = np.array(foot) + np.array((-6, 4, 0)) * z
                clay.limb([back(*P_(f + 3, 10, s * 1.05)), heel, foot], tuple(np.array((4.5, 3.2, 3)) * z), hide.like(group='leg%d' % n))
            for t in (-2.4, 0, 2.4):
                toe = np.array(foot) + np.array((2.6, -.4, t)) * z
                clay.limb([toe, toe + np.array((2.4, -1, t * .2)) * z], (1.6 * z, .5), st['horn'].like(group=None))
    return draw


def throat(st, blaze, fire):
    """The same scales up the underside of the neck."""
    def over(clay, cel, m, v):
        under = m & (clay.lx < -2.2 * st['k'])
        ramp, lo = st['belly']
        tone = lo + (blaze > 0) + (v > -.1) + (v > .4) - (np.mod(clay.ly, 3) < 1)
        cel.fill(under, ramp, tone)
        if fire:
            cel.glow = np.where(under, C(st['breath'].ramp, 0) + np.clip(tone + fire - 2, 0, 4), cel.glow)
    return over


def wyrm_pose(kind):
    def pose(anim, i):
        if anim == 'idle':
            s = (0, 1, 0, -1)[i]
            n = (0, -.6, -1, -.4)[i]
            return dict(low=(0, -.6, -1, -.4)[i], side=s, roll=.02 * s, puff=(.7, .2, 0, .4)[i], neck=((8, 5 + n * .3, 0), (17, 9 + n * .8, s * .6), (24, 8 + n * 1.4, s)), eye=('open', 'open', 'shut', 'open')[i],
                        tail=(0, 2.5, 4, 2)[i], nod=(.05, .08, .12, .08)[i])
        if anim == 'walk':
            go = i / 6 * 2 * np.pi
            step = lambda off: (6.5 * np.cos(go + off), max(0, np.sin(go + off + np.pi)) * 4.5)
            c = np.cos(go)
            return dict(low=(0, -2, .4)[i % 3], roll=.05 * np.sin(go), nod=(.05, .16, .08)[i % 3], tail=6 * c, neck=((8, 5, 0), (17, 9 - (0, 1.5, 0)[i % 3], c), (24, 8 - (0, 2.5, .5)[i % 3], 1.5 * c)),
                        feet=(step(0), step(np.pi), step(np.pi * 1.35), step(np.pi * .35)))
        coil = ((1, 9, 0), (-1, 17, 0), (3, 23, 0))
        size = 1.1
        if anim == 'windup':
            return [dict(low=-2, neck=((6, 8, 0), (11, 14, 0), (18, 16, 0)), wings=between(FOLD, spread(.9, 1.1, size), .45), show=.3, puff=.8, eye='wide', tail=3, blaze=0),
                    dict(rear=.12, neck=coil, wings=spread(.6, .95, size), show=.85, puff=1.8, eye='wide', tail=5, nod=-.05, jaw=.3, blaze=1, feet=((-1, 0), (-1, 0), (1, 0), (1, 0)), fwd=-3),
                    dict(rear=.17, neck=((0, 9, 0), (-3, 17, 0), (0, 24, 0)), wings=spread(.75, 1.05, size), show=.9, puff=2.4, eye='wide', tail=6, nod=-.1, jaw=.5, blaze=2, feet=((-1, 0), (-1, 0), (1, 0), (1, 0)), fwd=-4)][i]
        if anim == 'attack':
            return [dict(low=-1, fwd=2, neck=((9, 4, 0), (18, 8, 0), (26, 8, 0)), wings=spread(.6, 1.0, size, .1), show=.7, eye='wide', jaw=.5, blaze=2, nod=.05, tail=2, puff=1),
                    dict(low=-4, fwd=1, rear=-.05, neck=((9, 0, 0), (19, -2, 0), (28, -5, 0)), wings=spread(.3, .5, size, .25), show=.5, eye='wide', jaw=.6, blaze=2, nod=.05, tail=-2),
                    dict(low=-3, fwd=3, neck=((9, 1, 0), (19, 0, 0), (27, -2, 0)), wings=spread(.35, .3, size, .4, .85), show=.4, eye='open', jaw=.5, blaze=1, nod=.1, tail=-3)][i]
        if anim == 'hurt':
            return dict(fwd=-3, low=-1, rear=.06, neck=((5, 8, 0), (8, 15, -2), (12, 18, -4)), eye='shut', nod=-.35, jaw=.45, wings=between(FOLD, spread(.7, .3, size), .4), tail=7, roll=-.06)
        down = ((8, -1, -1), (15, -8, -4), (20, -13, -9))
        return [dict(low=-3, neck=((8, 6, 0), (16, 10, 0), (23, 8, 0)), eye='shut', nod=.15, wings=between(FOLD, spread(.6, 0, size), .35), tail=5, jaw=.2),
                dict(low=-6, neck=((8, 2, 0), (16, 2, -1), (23, -1, -3)), eye='shut', nod=.2, wings=between(FOLD, spread(.3, -.3, size), .3), tail=4, rest=.5),
                dict(low=-11, neck=((8, 0, -1), (16, -4, -3), (22, -8, -7)), eye='shut', nod=.15, tail=3, rest=1, wings=between(FOLD, spread(.2, -.2, size), .2)),
                dict(low=-9.5, neck=down, eye='shut', nod=.05, tail=2, rest=1), dict(low=-10.5, neck=down, eye='shut', nod=.05, tail=2, rest=1)][i]
    return pose


# name: painter, poses, cell, where its own origin stands on it, yaw towards us and away, what a sword hits
KINDS = {'golem': (golem, golem_pose, (80, 80), (39, 66), (.98, -.9), [18, 24, 46, 46]),
         'yeti': (yeti, yeti_pose, (80, 80), (38, 66), (.95, -.9), [18, 30, 42, 40]),
         'frost_mammoth': (mammoth, mammoth_pose, (80, 80), (37, 63), (.62, -.6), [11, 23, 54, 46]),
         'pack_mammoth': (partial(mammoth, load=True), mammoth_pose, (80, 80), (37, 63), (.62, -.6), [11, 23, 54, 46]),
         'wendigo': (wendigo, wendigo_pose, (80, 80), (39, 66), (1.12, -1.05), [27, 28, 28, 38]),
         'wyvern': (wyvern, wyvern_pose, (96, 96), (50, 82), (.85, -.8), [32, 38, 36, 28]),
         'frost_drake': (great_wyrm('frost_drake'), wyrm_pose('frost_drake'), (96, 80), (50, 63), (.62, -.6), [28, 32, 50, 37])}


HAULS = {'pack_mammoth': 2}  # stands and walks, and never fights: how many of COLUMNS it has
CAMPS = dict.fromkeys(('golem', 'yeti', 'wyvern'), [('lie', 2, 1)])  # what those that camp do there, after all the rest


def columns(kind):
    return COLUMNS[:HAULS.get(kind)] + CAMPS.get(kind, [])


def sheet(kind):
    paint, pose, (w, h), foot, yaws, _ = KINDS[kind]
    rows = []
    for away, yaw in enumerate(yaws):
        row = []
        for anim, n, _ in columns(kind):
            for i in range(n):
                clay = Clay(w, h, foot, yaw)
                paint(clay, away, **pose(anim, i))
                cel = clay.paint()
                assert not (cel.a[0].any() or cel.a[-1].any() or cel.a[:, 0].any() or cel.a[:, -1].any()), (kind, anim, i, away, 'touches its border')
                row.append(cel)
        rows.append(row)
    grid(os.path.join(HERE, kind), rows)


def told():
    """great.json: what the game needs to know of each."""
    about = {}
    for name, (_, pose, cell, _, _, body) in KINDS.items():
        cols, at = {}, 0
        for anim, n, fps in columns(name):
            cols[anim] = {'at': at, 'frames': n, 'fps': fps, 'loop': anim in ('idle', 'walk', 'lie')}
            at += n
        ground = [cell[0] // 2, 68 if cell[1] == 80 else 84]
        about[name] = {'cell': cell, 'foot': ground, 'rows': ['towards', 'away'], 'columns': cols, 'body': body, 'lift': 0, 'lit': True,
                       'stride': round(cell[0] / (8 if name == 'wyvern' else 12), 1)}  # about what the foot that stands goes back in a frame
        if name == 'wyvern':  # how high its claws are over its shadow, a frame at a time
            high = lambda p: max(0, round(.94 * (17 + p.get('up', 0) - p.get('down', 0))))
            about[name]['lift'] = {anim: [high(pose(anim, i)) for i in range(n)] for anim, n, _ in columns(name)}
    with open(os.path.join(HERE, 'great.json'), 'w', encoding='utf-8') as out:
        json.dump(about, out, indent=1)


if __name__ == '__main__':
    for name in sys.argv[1:] or KINDS:
        sheet(name)
    told()
