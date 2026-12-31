"""The crown's dragon in the air, under its saddle (features/ride): pet_dragonet.py's own, grown, its neck and tail stretched out and its wings
twice as wide, in the five ways one sees it go (the others are mirrored). A frame is two pictures, what the rider sits before and what passes before
the rider, and a third is the shadow it all throws on the ground. `python dragon_flight.py` writes assets/world/pets/flight.png and its json;
`python dragon_flight.py OUT.png`: every frame, large."""
import json
import sys

import numpy as np

from clay import Clay, Joint, Skin
from kit import *
from pet_dragonet import BEFORE, BEHIND, CLAW, GOLD, HIDE, KEY, LEG, PLATE, SPIKE, between, head, mix, wing

N, K = 160, .56
FOOT = (78, 94)  # where the middle of its trunk is drawn
MOUTH = {'side': (11, 2), 'quarter': (11, 3), 'front': (0, 6), 'away': (11, 1), 'back': (0, -6)}  # from the end of its neck
LYING = 10  # how far under that the ground is, once it lies on it
ABOVE = .52
WAYS = {'side': .1, 'quarter': .72, 'front': 1.28, 'away': -.72, 'back': -1.06}
WING = 1.34

# a wing, from the shoulder (forward, up, out): its elbow, its wrist, the tips of its three fingers, where its skin comes back to its side
HIGH = ((-5, 17, 13), (0, 42, 24), (-12, 74, 34), (-42, 62, 36), (-50, 34, 26), (-28, -2, 8))
DOWN = ((0, 10, 20), (10, 25, 42), (4, 36, 78), (-34, 30, 70), (-48, 13, 44), (-28, -3, 8))
LEVEL = ((2, 4, 22), (14, 6, 47), (10, 1, 88), (-32, 0, 77), (-48, -2, 47), (-28, -3, 8))
LOW = ((3, -3, 20), (15, -12, 40), (14, -38, 66), (-24, -36, 60), (-44, -18, 39), (-28, -4, 8))
IN = ((-2, 2, 17), (8, 2, 30), (-12, -24, 46), (-38, -21, 42), (-48, -10, 30), (-28, -4, 8))
RISING = ((-6, 11, 14), (0, 28, 23), (-32, 26, 40), (-54, 15, 34), (-50, 5, 25), (-28, -3, 8))
GLIDE = ((1, 7, 22), (13, 14, 47), (6, 12, 90), (-35, 8, 79), (-50, 3, 48), (-28, -3, 8))
RAMP_ = ((6, -4, 20), (18, -15, 38), (22, -26, 70), (-12, -27, 66), (-36, -20, 42), (-26, -5, 9))  # held down for one to climb
SHUT = ((-10, 9, 6), (0, 22, 8), (-40, 20, 9), (-50, 8, 10), (-42, -2, 10), (-26, -4, 8))
BEATS = (HIGH, DOWN, LEVEL, LOW, IN, RISING)

FRONT = '''
.J...............J.
.JI.............IJ.
..JI...........IJ..
..iJI.........IJi..
...iJI..444..IJi...
....iJ4455544Ji....
.22..444555444..22.
..2223445554432 2..
...22334555433 2...
....3kkk454kkk3....
....3kEEk4kEEk3....
....33kkk4kkk33....
.....3344544 3.....
.....2344544 2.....
......3454543......
......3n444n3......
......2344432......
......12kkk21......
.......tbbbt.......
........bbb........'''
BACK = '''
......34443......
....334455433....
...33445554433...
.J.33445554433.J.
.JI2334454433 IJ.
.JIi23344433 iIJ.
..JIi2333332iIJ..
..JIi.23332.iIJ..
...JIi.222.iIJ...
...JI.......IJ...
....J.......J....'''


def rows(art):
    return [r for r in art.replace(' ', '.').split('\n') if r]


def covered(at):
    """The cloth on its back, red and hemmed with gold, on the part whose middle is `at` along its trunk."""
    def over(clay, cel, m, v):
        q, _ = clay.own(m)
        f, u = q[..., 0] / K ** 2 + at, q[..., 1] / K ** 2
        on = m & (f > -19) & (f < 15) & (u > 1)
        for t, low in ((1, -9), (2, .2), (3, .8)):
            cel.fill(on & (v > low), 'red', t)
        hem = on & ((f < -19 + 2.2) | (f > 15 - 2.2))
        cel.fill(hem, 'amber', 3)
        cel.fill(hem & (v > .45), 'amber', 4)
    return over


def hanging(clay, a, b, d):
    """The cloth's fall over its side, a flat piece from its corner `a`, `b` the way along it and `d` the way down: gold round it, a gold lozenge on it."""
    a, b, d = [np.array(clay.see(p)[:2]) for p in (a, b, d)]
    along, down = b - a, d - a
    back = np.linalg.pinv(np.stack([along, down], 1))

    def over(clay, cel, m, v):
        x, y = clay.x - a[0], clay.y - a[1]
        p, q = back[0, 0] * x + back[0, 1] * y, back[1, 0] * x + back[1, 1] * y
        wide, tall = max(1, np.linalg.norm(along)), max(1, np.linalg.norm(down))
        cel.fill(m, 'red', 2)
        cel.fill(m & (p * wide < 3.4), 'red', 3)
        cel.fill(m & ((q * tall > tall - 3.2) | (np.abs(np.mod(p * 3, 1) - .5) < .12)), 'red', 1)
        cel.fill(m & (np.abs(p - .5) * wide + np.abs(q - .46) * tall < 2.7), 'amber', 4)
        cel.fill(m & ((p * wide < 1.1) | (p * wide > wide - 1.1) | (q * tall > tall - 1.3)), 'amber', 3)
    return Skin('red', 2, (), over=over, line=0)


def flying(clay, wings, low=0., pitch=0., roll=0., sway=(0, 0), drift=(0, 0), nod=0., lies=False):
    """All of it. `sway`, `drift`: how far its tail's middle and end swing (side, up); `nod`: how far its head is up. It gives where the rider sits, and
    where its fire comes out."""
    trunk = Joint((0, low, 0)).to(0, 0, 0, pitch=pitch, roll=roll)
    clay.ball(trunk.to(-25, -1, 0), (15, 12, 11.5), HIDE)
    clay.ball(trunk.to(-8, 0, 0), (19, 13.5, 12.5), HIDE.like(over=covered(-8)))
    clay.ball(trunk.to(10, 1, 0), (18, 16, 14.5), HIDE.like(over=covered(10)))
    # its tail
    spine = [trunk(-32, 1, 0), trunk(-47, -1 + sway[1] * .5, sway[0] * .5), trunk(-64, -3 + sway[1], sway[0]), trunk(-81, -2 + drift[1] * .6, sway[0] * .4 + drift[0] * .7), trunk(-97, 2 + drift[1], drift[0])]
    clay.limb(spine, (9.6, 7.6, 5.4, 3.6, 2.2), HIDE)
    on = spine[-1] - spine[-2]
    on = on / np.linalg.norm(on)
    across = np.cross(on, clay.view[2])
    across = across / np.linalg.norm(across)
    clay.sheet([spine[-1] + on * 17, spine[-1] + on * 3 + across * 6.4, spine[-1] - on * 3, spine[-1] + on * 3 - across * 6.4], SPIKE)
    # its legs, drawn back under it; or folded beside it
    for s in (1, -1):
        for hips, path in (((13, -7, 9.5 * s), ((6, -17, 13 * s), (-3, -16, 13.5 * s), (-11, -13.5, 12.5 * s))), ((-27, -4, 9 * s), ((-21, -14, 13 * s), (-33, -15.5, 13 * s), (-45, -12, 12 * s)))):
            fore = hips[0] > 0
            if lies:
                path = ((17, -13, 14 * s), (12, -17, 15 * s), (21, -18, 15 * s)) if fore else ((-15, -11, 16 * s), (-25, -17, 16 * s), (-15, -18, 17 * s))
            pts = [trunk(*hips)] + [trunk(*p) for p in path]
            clay.limb(pts, [r * 1.05 for r in ((8, 5.8, 4.2, 4) if fore else (10, 7.2, 4.4, 4))], LEG)
            way = 1 if lies else -1
            for t in (-1, 1):
                clay.limb([pts[-1] + trunk.r @ np.array((way * 4., -.6, 2.4 * t)), pts[-1] + trunk.r @ np.array((way * 8., -1.4, 3 * t))], (1.6, 1.1), CLAW)
    # its wings: the one that goes behind it on the screen, then the other
    yaw = clay.yaw
    order = (-1, 1) if yaw >= 0 else (1, -1)
    apart = abs(np.cos(yaw)) < .5  # seen from its two ends, neither is behind it
    for s, held in zip(order, wings):
        root = trunk.to(-5, 9, 8.5 * s)
        root.r = root.r * WING
        far = s == order[0] and not apart
        was = clay.z.copy()
        wing(clay, root, s, held, far)
        clay.before |= (clay.z != was) & (not far) & (not apart)
    # its neck, its plates, its collar
    was = clay.z.copy()
    neck = [trunk(18, 6, 0), trunk(32, 13 + nod * .3, 0), trunk(45, 17 + nod * .7, 0), trunk(56, 16 + nod, 0)]
    clay.limb([trunk(8, 3, 0)] + neck, (14, 13.4, 11.4, 9.6, 8.2), HIDE)
    clay.limb([trunk(-26, -8, 0), trunk(-8, -10, 0), trunk(10, -9.4, 0), trunk(24, -1, 0), trunk(37, 7 + nod * .4, 0), trunk(52, 11 + nod, 0)], (6, 8, 9, 8, 6.6, 5), PLATE)
    way = (neck[1] - neck[0]) / np.linalg.norm(neck[1] - neck[0])
    round_ = np.cross(way, trunk.r[:, 2])
    clay.limb([mix(neck[0], neck[1], .55) + (round_ * np.cos(t) + trunk.r[:, 2] * np.sin(t)) * 12.4 for t in np.linspace(0, 2 * np.pi, 15)], [3.2] * 15, GOLD)
    for p, size in ((mix(neck[2], neck[3], .5), 3.4), (mix(neck[1], neck[2], .6), 4.), (mix(neck[1], neck[2], 0), 4.4)):
        up = trunk.r @ np.array((-.2, 1., 0))
        clay.limb([p + up * 9, p + up * 9 + trunk.r @ np.array((-size * .9, size * 1.6, 0))], (size * .8, .6), SPIKE)
    if yaw > .3:
        clay.before |= clay.z != was
    for f, size in ((-22, 4.6), (-32, 4.2)):
        clay.limb([trunk(f, 11 if f > -30 else 9, 0), trunk(f - size * .8, 11 + size * 1.5, 0)], (size * .8, .6), SPIKE)
    for j, size in ((1, 3.6), (2, 3), (3, 2.4)):
        clay.limb([spine[j] + (0, 5.4 - j, 0), spine[j] + (-size * .8, 5.4 - j + size * 1.6, 0)], (size * .8, .6), SPIKE)
    # its cloth's two falls, and the seat's two ends
    for s in (1, -1):
        side = [trunk(f, u, o * s) for f, u, o in ((10, 5, 15.5), (-15, 5, 14), (-16.5, -11.5, 15.5), (11, -11.5, 17))]
        clay.sheet(side, hanging(clay, side[0], side[1], side[3]))
    clay.limb([trunk(-6, 14, -7), trunk(-7, 19, 0), trunk(-6, 14, 7)], (2.6, 3.2, 2.6), Skin('boot', 1, (-.1, .3, .7), line=0))
    clay.limb([trunk(16, 14, -5), trunk(16.5, 18.4, 0), trunk(16, 14, 5)], (2, 2.6, 2), GOLD)
    return trunk, neck[-1]


def looks(clay, at, jaw):
    """Its head, by hand: in profile, from the front, from behind."""
    was = clay.z.copy()
    if clay.yaw > 1:
        art = rows(FRONT)
        clay.face(at, art, KEY, near=8, mid=(9, 8))
        clay.before |= clay.z != was
    elif clay.yaw < -1:
        clay.face(at, rows(BACK), KEY, near=8, mid=(8, 7))
    else:
        art = head(4, 'calm', jaw)
        clay.face(at, art, KEY, near=7 if clay.yaw > 0 else 3, mid=(9, 13))
        if clay.yaw > .3:
            clay.before |= clay.z != was


def pose(act, i):
    if act == 'beat':
        turn = 2 * np.pi * i / 6
        return dict(wings=(BEATS[i],) * 2, low=(-3, -1, 3, 6, 3, -1)[i], pitch=(.06, .02, -.03, -.05, 0, .05)[i], nod=(2, 0, -3, -4, -1, 2)[i], sway=(3 * np.sin(turn), -3 * np.cos(turn)), drift=(6 * np.sin(turn - 1), -7 * np.cos(turn - 1)))
    if act == 'glide':
        return dict(wings=(between(GLIDE, DOWN, .1 * i),) * 2, pitch=-.03, low=i, nod=-3 + i, sway=((3, -1)[i], 1), drift=((5, -4)[i], 2 + 2 * i))
    if act in ('leans_right', 'leans_left'):  # to its own right, its own left
        by = .5 if act == 'leans_right' else -.42
        return dict(wings=(between(GLIDE, DOWN, .2),) * 2, roll=by, pitch=.02, nod=-1, sway=(-8 * by, 2), drift=(-20 * by, 3))
    near = (between(SHUT, RAMP_, .5), RAMP_)[i]
    return dict(wings=(SHUT, near), low=0, lies=True, nod=(6, 2)[i], sway=(6, -7), drift=(14, -9))


ACTS = (('beat', 6, 9, True), ('glide', 2, 2, True), ('leans_right', 1, 1, True), ('leans_left', 1, 1, True), ('kneel', 2, 5, False))


def modelled(way, act, i, above=ABOVE, jaw='shut'):
    clay = Clay(N, N, FOOT, WAYS[way], above)
    clay.view, clay.yaw, clay.k, clay.deep, clay.blaze = clay.view * K, WAYS[way], K, 0, (0, 0)
    clay.before = np.zeros((N, N), bool)
    limb = clay.limb
    clay.limb = lambda pts, radii, skin, smooth=True: limb(pts, [max(.55, r * K) for r in radii], skin, smooth)
    trunk, end = flying(clay, **pose(act, i))
    looks(clay, end, jaw)
    return clay, trunk, end


def drawn(way, act, i):
    """What the rider sits before, what passes before the rider, the shadow; and where the rider sits."""
    clay, trunk, end = modelled(way, act, i)
    whole = clay.paint()
    far = clay.z == BEHIND
    whole.c = np.where(far & grow(whole.a & ~far & (whole.c != INK)), C('membrane', 0), whole.c)
    before = Cel(N, N)
    m = clay.before | (grow(clay.before) & (clay.part < 0) & (clay.hand < 0) & whole.a)
    before.c, before.glow = np.where(m, whole.c, -1), np.where(m, whole.glow, -1)
    low, _, _ = modelled(way, act, i, .98)
    dark = (low.part >= 0) | (low.hand >= 0)
    seat = clay.see(trunk(5, 15, 0))
    mouth = np.array(clay.see(end))[:2] + MOUTH[way]
    return whole, before, dark, (round(seat[0]), round(seat[1])), (round(mouth[0]), round(mouth[1]))


if __name__ == '__main__':
    frames = [(act, i) for act, n, _, _ in ACTS for i in range(n)]
    sheet = Image.new('RGBA', (len(frames) * N, 3 * len(WAYS) * N))
    seats, mouths = {}, {}
    for y, way in enumerate(WAYS):
        seats[way] = []
        for x, (act, i) in enumerate(frames):
            whole, before, dark, seat, mouth = drawn(way, act, i)
            seats[way].append(seat)
            mouths.setdefault(way, mouth)
            sheet.paste(whole.image(), (x * N, y * N))
            sheet.paste(before.image(), (x * N, (len(WAYS) + y) * N))
            sheet.paste(Image.fromarray(np.dstack([np.zeros((N, N, 3), np.uint8), dark.astype(np.uint8) * 185])), (x * N, (2 * len(WAYS) + y) * N))
    if len(sys.argv) > 1:
        out = Image.new('RGBA', sheet.size, (98, 163, 74, 255))
        out.alpha_composite(sheet)
        out.convert('RGB').save(sys.argv[1])
    else:
        sheet.save('../../assets/world/pets/flight.png')
        columns, at = {}, 0
        for act, n, fps, loop in ACTS:
            columns[act] = {'at': at, 'frames': n, 'fps': fps, 'loop': loop}
            at += n
        with open('../../assets/world/pets/flight.json', 'w') as f:
            f.write('{\n\t"about": "The crown\'s dragon in the air (tools/hand/dragon_flight.py): the cell\'s side, the ground under its middle once it is down; a way a row, first what the rider sits before, then what passes before them, then the shadow; which columns are what; where the rider sits in each; where its mouth is.",\n'
                    + ''.join(f'\t{json.dumps(k)}: {json.dumps(v)},\n' for k, v in (('cell', N), ('foot', [FOOT[0], FOOT[1] + LYING]), ('ways', list(WAYS)), ('columns', columns), ('mouths', mouths)))
                    + '\t"seats": {\n' + ',\n'.join(f'\t\t{json.dumps(k)}: {json.dumps(v)}' for k, v in seats.items()) + '\n\t}\n}\n')
