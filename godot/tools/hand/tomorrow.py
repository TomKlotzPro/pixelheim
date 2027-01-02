"""Tomorrow, Wren's old post horse, whom the hero rides (features/horse): grey going white, a dark mane, one ear that never agrees with the other, a
post rider's saddle on a red cloth. One horse in clay, turned in the five ways the hero goes (the others are mirrored), his gaits in numbers, his head
by hand. He stands 22 px at the withers beside a hero of 26. `python tomorrow.py` writes assets/world/mount/: tomorrow.png, tomorrow_before.png (what
passes before the rider) and mount.json; `python tomorrow.py OUT.png`: every frame on grass, three times as large."""
import json
import sys

import numpy as np

from clay import Clay, Joint, Skin
from kit import *

N, FOOT = 80, (40, 62)
ABOVE = .42
WAYS = {'side': 0, 'quarter': .8, 'front': np.pi / 2, 'away': -.8, 'back': -np.pi / 2}
# how many frames, how far the ground goes by in one (Gait: the foot that stands goes back by as much)
ACTS = {'idle': (6, 0), 'graze': (6, 0), 'walk': (8, 2.6), 'trot': (8, 7.), 'canter': (8, 10.)}

COAT = Skin('ash', 2, (-.2, .12, .55), group='coat', line=1)
FAR = Skin('ash', 1, (-.1, .3, .8), group='far', line=0)
LEG = COAT.like(base=1, steps=(-.25, .05, .4, .75))
MANE = Skin('soot', 0, (-.1, .3, .75), group='mane', line=0)
LEATHER = Skin('boot', 1, (-.1, .3, .75), line=0)
REIN = C('boot', 2)
HOOF = Skin('soot', 1, (.1, .6), line=0)


# ---------------------------------------------------------------- his gaits

def step(t, n, stands, d, high, off=0.):
    """A hoof `t` frames after it has come down, in a gait of `n` frames: (along, up, how far it is folded, 0 to 1). It stands for `stands` of them."""
    t %= n
    a = d * (stands - 1) / 2
    if t <= stands - 1:
        return a - d * t + off, 0, 0
    k = (t - stands + 1) / (n - stands + 1)
    ease = (1 - np.cos(np.pi * k)) / 2
    return -a + 2 * a * ease + off, high * np.sin(np.pi * k) ** .8, np.sin(np.pi * min(1, k * 1.15)) if k * 1.15 < 1 else 0


# when each hoof comes down, in parts of the whole: near hind, off hind, near fore, off fore. A walk is four beats, a trot two
# by two across, a canter three and then nothing at all
BEATS = {'walk': (0, .5, .25, .75), 'trot': (0, .5, .5, 0), 'canter': (0, .22, .22, .44)}


def pose(act, i):
    n, d = ACTS[act]
    p = dict(low=0., pitch=0., nod=0., poke=0., feet=[(0, 0, 0)] * 4, tail=(0, 0), blown=0., chew=0, ear=0, breath=0., act=act, i=i)
    turn = 2 * np.pi * i / n
    if act == 'idle':
        p.update(breath=(0, .3, .6, .6, .3, 0)[i], nod=(0, 0, -.5, -.5, 0, 0)[i], ear=i in (3, 4), tail=((0, 1.5, 3, 1, -1, -1)[i], 0))
        p['feet'] = [(1.5, 0, 0), (-1, 0, 0), (0, 0, 0), (1, 0, 0)]
    elif act == 'graze':
        p.update(chew=i % 2, nod=(0, 0, .6, .6, 0, 0)[i], ear=i == 4, tail=((0, 1, 2.5, 3, 1.5, 0)[i], 0), breath=(0, .2, .4, .4, .2, 0)[i])
        p['feet'] = [(1, 0, 0), (-1.5, 0, 0), (3, 0, 0), (-2, 0, 0)]
    elif act == 'walk':
        p['feet'] = [step(i - b * n, n, 5, d, 2.4) for b in BEATS[act]]
        p.update(nod=1.1 * np.sin(2 * turn + .6), poke=.8, low=.25 * np.cos(2 * turn), tail=(1.4 * np.sin(turn), 0))
    elif act == 'trot':
        p['feet'] = [step(i - b * n, n, 3, d, 4.2) for b in BEATS[act]]
        p.update(low=(-.8, -1, .2, .9)[i % 4], nod=(.4, 0, .2, .7)[i % 4], poke=1.2, tail=(2.5, (1.5, .5, 1.5, 2.5)[i % 4]), blown=(.6, .9, .5, .3)[i % 4])
    elif act == 'canter':
        p['feet'] = [step(i - b * n, n, 2, d, (3.6, 3.6, 5, 5)[j], (1, 1, 2.5, 2.5)[j]) for j, b in enumerate(BEATS[act])]
        rock = np.cos(turn - .6)  # he comes down behind, then before
        p.update(low=(-.6, -.8, -.6, -.2, .8, 1.8, 1.6, .4)[i], pitch=.10 * rock, nod=1.6 * np.sin(turn + .4), poke=3.2, tail=(6, 4 + 2 * np.sin(turn - 1.2)), blown=1.2 + .5 * np.sin(turn + .5))
    return p


# ---------------------------------------------------------------- the clay

def legs(c, trunk, p):
    """Near hind, off hind, near fore, off fore; each from its joint, which the body carries, to its hoof, which the ground does."""
    for j, (x, up, fold) in enumerate(p['feet']):
        s = -1 if j % 2 else 1  # his near side is the one towards us in profile
        skin = LEG if s > 0 or abs(c.yaw) > .3 else FAR
        if j < 2:
            hip = trunk(-7, -2.4, 2.5 * s)
            hoof = np.array((-9.2 + x, up, 2.7 * s))
            stifle = trunk(-5.4 + .15 * x, -6, 3 * s)
            hock = np.array((-10.6 + x * .62 - fold * 1.2, 6.4 + up * .8 + .1 * abs(x), 2.8 * s))
            shin = hoof + (-.3 - fold * 1.6, 2.2 + fold * .4, 0)
            c.limb([hip, stifle, hock, shin], (4.2, 3., 1.45, 1.15), skin)
        else:
            hip = trunk(6.4, -2.6, 2.3 * s)
            hoof = np.array((6.6 + x, up, 2.4 * s))
            knee = np.array((6.9 + x * .55 + fold * 3.2, 6.6 + up * .75, 2.4 * s))
            shin = hoof + (-.3 - fold * 2.2, 2.2 + fold * .6, 0)
            c.limb([hip, knee, shin], (3., 1.5, 1.15), skin)
        c.limb([shin, hoof + (0, 1.6, 0)], (1.2, 1.3), skin)
        c.limb([hoof + (-.9, 1, 0), hoof + (1.3, 1, 0)], (1.05, 1.05), HOOF, False)


def cloth(at):
    """The red cloth under his saddle, on the part of him whose middle is `at` along his trunk."""
    def over(clay, cel, m, v):
        q, _ = clay.own(m)
        f, u = q[..., 0], q[..., 1]
        f = f + at
        on = m & (f > -7.4) & (f < 4.6) & (u > -3)
        cel.fill(on, 'red', 1 + (v > -.1).astype(int) + (v > .62).astype(int))
        edge = on & ((f < -6.4) | (f > 3.6) | (u < -2))
        cel.fill(edge, 'amber', 2 + (v > .1).astype(int) + (v > .7).astype(int))
    return over


def graze(c, p):
    """He grazes side on: nobody has to draw him from above, eating."""
    return p['act'] == 'graze' and c.yaw == 0


def horse(c, p):
    """All of him but his head; gives his trunk and where his neck ends."""
    trunk = Joint((0, 16.6 + p['low'], 0)).to(0, 0, 0, pitch=p['pitch'])
    b = p['breath']
    c.ball(trunk.to(-7.2, .3, 0, pitch=.35), (6.6, 5.6, 4.9), COAT.like(over=cloth(-7.2)))
    c.ball(trunk.to(0, -.3, 0), (8.8, 5. + .3 * b, 4.8 + .3 * b), COAT.like(over=cloth(0)))
    c.ball(trunk.to(6.8, .2, 0), (5.5, 5.7, 4.5), COAT)
    legs(c, trunk, p)
    low = graze(c, p)
    # his tail, a beat behind the rest of him
    sway, lift = p['tail']
    dock = trunk(-12, 3, 0)
    if p['act'] in ('idle', 'graze', 'walk'):
        tail = [dock, dock + (-2, -1.2, sway * .3), dock + (-3 - abs(sway) * .3, -6.5, sway), dock + (-2.6 - abs(sway) * .6, -12, sway * 1.5)]
    else:
        tail = [dock, dock + (-3, .6 + lift * .2, 0), dock + (-6.5 - sway * .3, -2.6 + lift * .6, 0), dock + (-10 - sway * .5, -7.5 + lift * 1.3, 0)]
    c.limb(tail, (1.3, 1.9, 2.1, .8), MANE)
    # his neck
    was = c.z.copy()
    if low:
        neck = [trunk(6, 1.5, 0), trunk(12, -2, 0), np.array((16.6, 8.4 + p['nod'], 0))]
        crest = [trunk(6, 6.4, 0), trunk(12.4, 2.4, 0), neck[-1] + (1.2, 3, 0)]
    else:
        end = trunk(13.2 + p['poke'], 12.6 + p['nod'] - p['poke'] * .55, 0)
        neck = [trunk(5.4, 1.8, 0), trunk(9.4 + p['poke'] * .4, 7.4 + p['nod'] * .5 - p['poke'] * .3, 0), end]
        crest = [trunk(4, 6.2, 0), trunk(6.8 + p['poke'] * .3, 11.4 + p['nod'] * .5 - p['poke'] * .2, 0), end + (-2.2, 3.2, 0)]
    c.limb(neck, (5., 3.9, 3.1), COAT)
    # his mane, in locks; each flies a little later than the one before it
    for k in range(5):
        t = k / 4
        at = (crest[0] * (1 - t) ** 2 + 2 * crest[1] * t * (1 - t) + crest[2] * t ** 2) + (0, .2, 0)
        fly = p['blown'] * (1 + .3 * (k % 2))
        for s in (1, -1):
            c.limb([at, at + np.array((-.8 - fly * 1.1, -1.6 + fly * .5, 1.9 * s)), at + np.array((-.6 - fly * 2.6, -4.2 + fly * 1.5, 2.9 * s))], (1.5, 1.4, .7), MANE)
    c.before |= c.z != was
    # the saddle: its seat, and what one holds on to before and behind
    c.limb([trunk(-4.2, 5.2, 0), trunk(0, 4.6, 0), trunk(3.6, 5.4, 0)], (1.6, 1.3, 1.5), LEATHER)
    head(c, p, trunk, neck[-1])
    return trunk


# His head from each way, by hand: 0-5 his coat from dark to white, a-e his mane, q the bridle's leather, s its ring, K his eye under its lid (1), n a
# nostril; and the pixel where the neck comes in. One ear is up; the other has its own opinion, and now and then they change (`EARS`).
HEADS = {
    'side': ('''
......4.........
......45.3......
.....245433.....
.....2355dc.....
....445554cd....
...44555554ccd..
..444q5155554c..
..444q5K55554...
..3444q4555554..
..33444q455q544.
...33344qsq4444.
....2333.3q44443
.....22....q344n
...........33332
............2222''', (4, 7)),
    'quarter': ('''
.....4........
.....45..3....
....2454.33...
....235dd343..
...445dccd4...
..4455ddcd4...
..4551555c44..
..4q5K5555K4..
..44q5555544..
..334q555544..
...33sqq5544..
....33.4qqq4..
.......44444..
.......4n33n..
.......33332..
........222...''', (4, 7)),
    'front': ('''
..5........
..45.......
.245d...33.
.245dcd433.
..35dccd4..
..45ddcc3..
..455dc443.
.14K4d4K31.
.14K5554K1.
..1455541..
..3455543..
..3455543..
..3455543..
..qqqqqqq..
..3444433..
.344444332.
.3k3443k22.
..2333221..
...1111....''', (5, 8)),
    'away': ('''
....4......
...45..4...
...454d45..
...44ddc4..
..ddddc444.
.ddddcc444.
.dddcc1q44.
.ddcc44qK4.
.dcc4444q4.
..c33444q33
...333sqq33
....33..322
.........22''', (4, 6)),
    'back': ('''
.4.......
.45....33
.454ddd43
..4ddddc.
..dddddc.
.4ddddcc3
.4dddccc3
.3ddcccb2''', (4, 5)),
    'down': ('''
....4......
..4.45.....
..454d3....
.44555dc...
4445555cc..
444q51554..
3444qK5544.
33444q5554.
.3344q5555.
..334sqq54.
...33.q444.
......3q44.
......33n3.
......2223.
.......22..''', (3, 4)),
}
EARS = {  # the rows that change when they do
    'side': ('................', '.........4......', '....33..45......', '....23354dc.....'),
    'quarter': ('..........4...', '.........45...', '..33....45....', '...335dd45....'),
    'front': ('........3..', '.......43..', '.33...d432.', '.333dcd432.'),
    'away': ('.......4...', '......45...', '..33.d45...', '..344ddc4..'),
    'back': ('.......3.', '33....43.', '344ddd43.', '..4ddddc.'),
}
KEY = {**{str(t): C('ash', t) for t in range(6)}, **{'abcde'[t]: C('soot', t) for t in range(5)}, 'q': C('boot', 1), 's': C('gilt', 3), 'K': EYE, 'n': C('soot', 0), 'k': C('soot', 0)}


def head(c, p, trunk, at):
    way = 'down' if graze(c, p) else next(w for w, yaw in WAYS.items() if yaw == c.yaw)
    art, mid = HEADS[way]
    rows = art.strip('\n').split('\n')
    if p['ear'] and way in EARS:
        rows = list(EARS[way]) + rows[4:]
    if p['chew']:
        rows = rows[:-2] + ['.' + rows[-2][:-1], '.' + rows[-1][:-1]]
    was = c.hand.copy()
    c.face(at, rows, KEY, near=12 if way != 'back' else 2, mid=mid)
    c.head = c.hand != was
    c.before |= c.head
    if c.yaw > -1:  # his reins, over the saddle's bow
        bit = {'side': (6, 3), 'quarter': (1, 3), 'away': (2, 4)}.get(way)
        if bit:
            x, y, _ = c.see(at)
            c.reins.append(((round(x) + bit[0], round(y) + bit[1]), c.see(trunk(7.4, 6.6, 3.9)), c.see(trunk(3.2, 6.4, 1.2))))


def drawn(way, act, i):
    c = Clay(N, N, FOOT, WAYS[way], ABOVE)
    c.yaw, c.deep = WAYS[way], .22
    c.before, c.reins = np.zeros((N, N), bool), []
    trunk = horse(c, pose(act, i))
    whole = c.paint()
    whole.shade(grow(c.head) & ~c.head & (whole.c != INK), -2)
    for bit, neck, bow in c.reins:
        for (x0, y0, *_), (x1, y1, *_) in ((bit, neck), (neck, bow)):
            whole.line(round(x0), round(y0), round(x1), round(y1), REIN)
    solid = whole.a
    whole.c[(whole.c == INK) & ~(move(solid, 1, 0) | move(solid, -1, 0) | move(solid, 0, -1))] = -1  # he stands on flat hooves
    before = Cel(N, N)
    if 0 < c.yaw:  # his neck and his head, as he comes towards us
        m = c.before | (grow(c.before) & (c.part < 0) & (c.hand < 0) & whole.a)
        before.c = np.where(m, whole.c, -1)
    seat = c.see(trunk(.4, 5.4, 0))
    return whole, before, (round(seat[0]), round(seat[1]))


# which of the rig's riding columns the hero is in, frame by frame: sat through one of a trot's two beats and up for the other
RIDER = {'idle': (0, 0, 1, 1, 1, 0), 'graze': (0, 0, 1, 1, 1, 0), 'walk': (0, 0, 1, 1, 0, 0, 1, 1), 'trot': (0, 0, 2, 3, 3, 2, 0, 0), 'canter': (4, 4, 5, 5, 5, 6, 6, 4)}

# a hero's ways (FigureArt.HERO), a row each; his body's width on the ground, for his shadow
ROWS = ('front', 'side', 'back', 'quarter', 'away')
BODY = (28, 38, 24, 24)

if __name__ == '__main__':
    frames = [(act, i) for act, (n, _) in ACTS.items() for i in range(n)]
    whole_, before_ = (Image.new('RGBA', (len(frames) * N, len(ROWS) * N)) for _ in range(2))
    seats = {way: [] for way in ROWS}
    for y, way in enumerate(ROWS):
        for x, (act, i) in enumerate(frames):
            whole, before, seat = drawn(way, act, i)
            seats[way].append([seat[0] - FOOT[0], seat[1] - FOOT[1]])
            whole_.paste(whole.image(), (x * N, y * N))
            before_.paste(before.image(), (x * N, y * N))
    if len(sys.argv) > 1:
        out = Image.new('RGBA', whole_.size, (98, 163, 74, 255))
        out.alpha_composite(whole_)
        out.convert('RGB').resize((out.width * 3, out.height * 3), 0).save(sys.argv[1])
    else:
        folder = '../../assets/world/mount/'
        whole_.save(folder + 'tomorrow.png')
        before_.save(folder + 'tomorrow_before.png')
        columns, at = {}, 0
        for act, (n, ground) in ACTS.items():
            columns[act] = {'at': at, 'frames': n, 'fps': 10 if ground else 3, 'loop': True, **({'stride': ground} if ground else {})}
            at += n
        said = {'cell': [N, N], 'foot': FOOT, 'body': BODY, 'rows': ROWS, 'columns': columns}
        with open(folder + 'mount.json', 'w') as f:
            f.write('{\n\t"about": "Tomorrow, the courier\'s horse (tools/hand/tomorrow.py), as FigureArt cuts a hero: a row for each way, which columns are what, and how far the ground goes by in a frame (`stride`). `tomorrow_before` is what of him passes before his rider as he comes towards us. `rider`: which of the rig\'s riding columns the hero is in, column by column; `seats`: where their hips go, from the ground under his middle.",\n'
                    + f'\t"tomorrow": {json.dumps({**said, "rider": [c for act in ACTS for c in RIDER[act]]})},\n'
                    + f'\t"tomorrow_before": {json.dumps({"over": "tomorrow", **said})},\n'
                    + '\t"seats": {\n' + ',\n'.join(f'\t\t{json.dumps(k)}: {json.dumps(v)}' for k, v in seats.items()) + '\n\t}\n}\n')
