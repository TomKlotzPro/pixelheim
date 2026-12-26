"""Grandmother Gulp: the oldest mimic of the fen, a coffer the size of a cart. Black oak, forged iron, a lock that hangs open as if by chance;
between the lid and the box, the dark, and more eyes in it than there should be. She opens to the hinges and comes down with all her weight; dead, she is only a chest, and full."""
from clay import grit
from bosses_foundry import *

E = lambda a: (C('flame', a), C('flame', a))
KEY = {'k': INK, 'y': E(3), 'Y': E(4), 'o': E(1), 'i': C('blackiron', 4), 'I': C('blackiron', 3), 'j': C('blackiron', 2), 'J': C('blackiron', 1)}
GLINT = {1: ['.kk.', 'kyok', '.kk.'], 2: ['kkk..', 'kYok.', 'kkyok', '..kk.']}
LOCK = ['..iIj...', '.i...j..', '.i...j..', '.....j..', '.iIIIIj.', 'iIIIIIjj', 'iIkkIIjj', 'IIkkIjjJ', 'IIIkIjjJ', 'IIIIIjjJ', '.jjjjJJ.']


def grained(clay, cel, m, v):
    """The boards: their joints, and the wood's own dark lines."""
    cel.shade(m & ((np.mod(clay.ly, 6.2) < 1) | ((np.mod(clay.ly, 6.2) > 3) & (np.mod(clay.ly, 6.2) < 3.9) & (np.mod(clay.x + clay.ly * 2, 13) < 6))), -1)


def staves(clay, cel, m, v):
    cel.shade(m & (np.mod(clay.lx * 14, 7.2) < 1), -1)


def piled(clay, cel, m, v):
    """Coins one on the other: each has its own light, and a dark under it."""
    row = np.floor(clay.y / 3)
    col = np.floor((clay.x + 2 * row) / 5)
    cel.shade(m & (grit(col, row) > .7), 1)
    cel.shade(m & ((np.mod(clay.y, 3) == 2) | (grit(col, row) < .25)), -1)


OAK = Skin('cocoa', 0, (-.3, .16, .62, .94), over=stained('moss', .18, 4, grained))
LID = Skin('cocoa', 0, (-.3, .06, .5, .88), over=stained('moss', .16, 9, staves))
BAND = Skin('blackiron', 0, (-.35, .05, .5, .88), over=stained('rust', .2, 7))
MOUTH = Skin('wine', 0, (.9,), over=lambda clay, cel, m, v: cel.fill(m & (v < .35), 'jet', 0))
TONGUE = Skin('wine', 1, (-.2, .35, .88), over=lambda clay, cel, m, v: cel.shade(m & (np.abs(clay.lx) < .7), -1))
TOOTH = Skin('ivory', 0, (-.5, 0, .5))
COINS = Skin('gilt', 0, (-.3, .25, .85), over=piled)
D, S, H = 17, 26, 23
Q = 2 ** .5
FANGS = [(k, 3.4 + 4.6 * a * (.6 if n % 3 == 1 else 1)) for n, (k, a) in enumerate(zip(np.linspace(-.9, .9, 10), rng(3).random(10)))]  # none like the next
EYES = [(-7, 7, 2, 0), (1.5, 7.6, 2, 1), (-16, 5, 1, 0), (-12, 5.4, 1, 1), (9, 13, 1, 0), (13.4, 12.6, 1, 1), (-9, 16.4, 1, 0), (-4.6, 16.8, 1, 1)]  # by pairs: across, up, how big, which of the two


def gulp(clay, away, anim, i, up=0, fwd=0, tip=0, lean=0, tall=1, gape=.34, tongue=(), eyes=4, feet=(0, 0, 0, 0), gold=0, lock=0, sit=0, **_):
    root = Joint((fwd, up, 0)).to(0, 0, 0, pitch=tip, roll=lean)
    h, fat = H * tall, 1 / np.sqrt(tall)
    d, s = D * fat, S * fat
    box = root.to(0, 9 - sit, 0)
    for n, (f, w) in enumerate(((1, 1), (1, -1), (-1, 1), (-1, -1))):  # bowed legs, of the same iron
        hip, paw = box(f * (d - 4), 3, w * (s - 5)), Joint((fwd + f * (d + 1), 3 + max(0, feet[n]), w * (s - 1)))
        clay.limb([hip, mix(hip, paw.at, .5) + (f * 2, 2.5, w * 2.5), paw.at], (5.4, 5, 4), BAND)
        clay.rock(paw, (6, 3.4, 5), BAND.like(over=None), 5 + n, .86)
        for t in (-1, 0, 1):
            clay.limb([paw(4, -1, t * 3), paw(9, -2.6, t * 3.6)], (1.9, .5), TOOTH)
    clay.turn(box, [(0, Q), (h, Q)], OAK, squash=(d, s), sides=4)
    for u0, u1 in ((-1, 3), (h - 4, h)):
        clay.turn(box, [(u0, Q), (u0, Q * 1.05), (u1, Q * 1.05), (u1, Q * .9)], BAND, squash=(d, s), sides=4)
    for w in (-.62, .62):  # two straps down the front, two down the back
        for f in (d + .8, -d - .8):
            clay.limb([box(f, 1, s * w), box(f, h, s * w)], (2.2, 2.2), BAND)
    clay.plate([box(-d, h - 1, -s), box(d, h - 1, -s), box(d, h - 1, s), box(-d, h - 1, s)], root.r @ np.array((0, 1, 0)), MOUTH)
    hinge = box.to(-d, h, 0, pitch=gape)
    barrel = hinge.to(d, 0, 0, roll=np.pi / 2)
    top = -np.pi, 0
    clay.plate([hinge(0, 0, -s), hinge(2 * d, 0, -s), hinge(2 * d, 0, s), hinge(0, 0, s)], hinge.r @ np.array((0, -1, 0)), MOUTH)
    clay.turn(barrel, [(-s, 0), (-s, d), (s, d), (s, 0)], LID, arc=top, squash=(1, .8))
    for u in (-s + 2.4, -s * .62, s * .62, s - 2.4):
        w = 2.8 if abs(u) > s * .8 else 2
        clay.turn(barrel, [(u - w, d * .9), (u - w, d * 1.06), (u + w, d * 1.06), (u + w, d * .9)], BAND, arc=top, squash=(1, .8))
    clay.limb([hinge(2 * d, .8, -s), hinge(2 * d, .8, s)], (2.2, 2.2), BAND)
    for n, (k, long) in enumerate(FANGS):  # splinters and fangs, the long ones across from the short
        clay.limb([box(d - .4, h - 1, k * s), box(d + .8, h + long, k * s + (n % 3 - 1))], (2.2, .4), TOOTH)
        clay.limb([hinge(2 * d - .4, 0, (k + .1) * s), hinge(2 * d + .6, long * .7 - 9.6, (k + .1) * s)], (2.2, .4), TOOTH)
    if gold:
        clay.ball(box.to(1, h - 1, 0), (d * .86, 4 + gold * 3, s * .84), COINS)
        for n in range(int(gold * 9)):  # the topmost coins, one by one
            a, r = n * 2.4, .28 + .055 * n
            clay.ball(box.to(1 + np.cos(a) * r * d, h + 1 + (3 + gold * 3) * np.sqrt(1 - r * r), np.sin(a) * r * s, pitch=.3 * np.cos(a), roll=.4 * np.sin(n)), (3, 1.2, 3), COINS.like(base=1, over=None))
        for n in range(int(gold * 5)):
            clay.ball(Joint((d + 8 + (n * 7) % 9, 1.4, -14 + n * 7.5)), (3, 1.3, 2.6), COINS)
    if len(tongue):
        way = [box(-2, h - 2, 0), box(d - 3, h + 1, 0)] + [root(*t) for t in tongue]
        clay.limb(way, [5, 5.4] + [4.8, 4.2, 3.4, 2.4][-len(tongue):], TONGUE)
        for w in (-1, 1):  # it is forked
            clay.limb([way[-1], way[-1] + unit(way[-1] - way[-2]) * 5 + root.r @ np.array((0, 0, w * 3.4))], (1.9, .5), TONGUE)
    if not away:
        deep = gape > .6  # wide open, they are at the back of her
        for w, u, big, other in EYES[:eyes]:
            clay.face(box(2 if deep else d - 6, h - 1 + u * (.5 + min(gape, 1.2) * .7), w * s / 26), GLINT[big], KEY, near=1 if deep else 17, flip=other)
        clay.face(box(d + 1, h - 6, lock), LOCK, KEY, near=6, mid=(4, 3))
    return clay.paint()


def gulp_pose(anim, i):
    if anim == 'idle':  # the lid breathes; the eyes shut one after the other
        return dict(tall=(1, 1.02, 1.03, 1.01)[i], gape=(.3, .36, .4, .34)[i], eyes=(4, 4, 4, 2)[i])
    if anim == 'walk':  # she lumbers, two legs at a time
        side = 1 if i < 3 else -1
        beat = i % 3
        lift = (0, 6, 3)[beat]
        return dict(up=(-1, 1, .4)[beat], lean=.1 * side * (.4, 1, .7)[beat], gape=(.26, .42, .34)[beat], feet=(lift, 0, 0, lift) if side > 0 else (0, lift, lift, 0), tall=(.97, 1.02, 1)[beat], lock=side * beat * .8)
    if anim == 'windup':  # she sinks, then opens to the hinges
        return [dict(tall=.84, sit=3, gape=.12, eyes=0),
                dict(tall=1.02, gape=1.05, tip=.13, fwd=-4, tongue=((20, 38, 1), (28, 30, 4), (33, 17, 0)), feet=(3, 3, 0, 0), eyes=4, lock=2),
                dict(tall=1.05, gape=1.3, tip=.2, fwd=-6, tongue=((18, 42, 1), (28, 36, 6), (36, 25, 2), (40, 14, -5)), feet=(5, 5, 0, 0), eyes=8, lock=3)][i]
    if anim == 'attack':
        return [dict(up=12, fwd=2, tip=-.05, tall=1.08, gape=1.15, tongue=((24, 36, 2), (37, 34, 0)), feet=(9, 9, 10, 10), eyes=8),
                dict(fwd=4, tip=-.12, tall=.84, sit=3, gape=.04, eyes=0),
                dict(fwd=4, tip=-.08, tall=.9, sit=2, gape=.08, eyes=0),
                dict(fwd=3, tall=1, gape=.26, eyes=2)][i]
    if anim == 'hurt':
        return dict(fwd=-4, tip=.12, lean=-.08, gape=.66, feet=(4, 2, 0, 0), eyes=4, lock=3)
    if anim == 'roar':
        return [dict(tall=.86, sit=3, gape=.16, eyes=0),
                dict(tall=1.06, gape=1.15, tip=.1, tongue=((24, 32, 6), (33, 25, 13), (38, 27, 21)), feet=(2, 2, 0, 0), eyes=6),
                dict(tall=1.1, gape=1.3, tip=.14, tongue=((24, 34, 0), (34, 28, -9), (39, 31, -19)), feet=(3, 3, 0, 0), eyes=8, lock=2)][i]
    return [dict(fwd=-4, tip=.16, lean=-.1, gape=.7, feet=(5, 3, 0, 0), eyes=4, lock=3),
            dict(fwd=-2, tall=.92, sit=3, gape=1.05, tongue=((22, 30, 3), (29, 16, 7)), eyes=2),
            dict(fwd=-2, tall=.88, sit=7, gape=1.4, gold=.5, tongue=((22, 22, 6), (28, 8, 10), (35, 4, 14)), eyes=0),
            dict(fwd=-2, tall=.88, sit=9, gape=1.7, gold=.8, eyes=0),
            dict(fwd=-2, tall=.88, sit=9, gape=1.8, gold=1, eyes=0),
            dict(fwd=-2, tall=.88, sit=9, gape=1.8, gold=1, eyes=0)][i]


if __name__ == '__main__':
    sheet('gulp', gulp, gulp_pose)
