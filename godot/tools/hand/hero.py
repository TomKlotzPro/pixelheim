"""The courier, in all they can wear: a sheet a layer, on the rig's cells. Run it, and every sheet and hero.json are drawn again."""
import json
import math
import os
import sys
import arms
import hero_wilds
import pail
import rig
from kit import *
from things_shapes import lay

HERE = os.path.join(WORLD, 'hero')
WORN = worn('tan', 'cocoa', 'chestnut', 'hair', 'jet', 'straw', 'silver', 'boot', 'stone')  # but what its palette swaps look for
for n in NAMES:
    for end, hair in (('_cloak', (0, 0, 1)), ('_hem', (1, 0, 0))):  # no eye tells them from the matter they are of
        if n + end in RAMP:
            WORN[RAMP[n + end] * 8:][:8] = WORN[RAMP[n] * 8:][:8] ^ np.array(hair, np.uint8)
R = {'R': C('red', 3), 'r': C('red', 2), 'x': C('red', 1), 'o': C('red', 4)}
W = {'w': C('plaster', 5), 'W': C('plaster', 4), 'v': C('plaster', 3)}
L = {'1': C('timber', 1), '2': C('timber', 2), '3': C('timber', 3), '4': C('timber', 4), '5': C('timber', 5), 'g': C('flame', 2)}
KEY = dict(R, **W, **L)


def ribbon(c, pts, ramp, tone, w=2):
    """Cloth in the wind: lit along its top, darker beneath."""
    m = rig.limb(pts, w)
    c.fill(m, ramp, tone - (m & ~move(m, 0, -1)).astype(int))


def wave(p):
    """How far the wind has got in what flies behind them: a whole turn a walk, a slow half when they stand."""
    n = p['frame'] / 2 if p['action'] == 'idle' else p['frame']
    return lambda at, much: int(round(much * math.sin(n * math.pi / 3 + at)))


def streams(p):
    """Whether they move fast enough for cloth to fly."""
    return p['action'] in ('walk', 'sword', 'slam', 'hurt') or (p['astride'] and p['frame'] > 1)


def falls(p, over):
    """How low a cloak hangs: `over` the ground by that much, or spread on the back of the horse under them."""
    return p['hip'] + 4 if p['astride'] else min(p['hip'] + p['build']['leg'] + 1 - over, rig.GROUND - over)


def scarf(c, p, when):
    """Their red scarf, its ends in the wind."""
    x, y = p['chin']
    f, s = p['facing'], wave(p)
    if when == 'under' and f == 'quarter' and streams(p):  # up and back, the way they come from
        ribbon(c, [(x - 5, y + 3), (x - 8, y + 2), (x - 11, y + 1 + s(5.6, 1)), (x - 14, y + s(4.4, 1.4))], 'red', 2)
        ribbon(c, [(x - 5, y + 1), (x - 8, y - 1 + s(.4, .6)), (x - 11, y - 4 + s(5.4, 1.2)), (x - 15, y - 7 + s(4.2, 1.8))], 'red', 3)
    elif when == 'under' and f not in ('back', 'away'):
        d, x0 = (1, x + 6) if f == 'front' else (-1, x - 4)
        if streams(p):  # two ends, that the wind keeps apart
            far = 13 if f == 'side' else 11
            low = [(x0, y + 3), (x0 + 4 * d, y + 3), (x0 + 7 * d, y + 3 + s(5.6, 1)), (x0 + (far - 2) * d, y + 4 + s(4.4, 1.4))]
            top = [(x0, y + 1), (x0 + 4 * d, y + s(.4, .6)), (x0 + 8 * d, y - 1 + s(5.4, 1.2)), (x0 + far * d, y - 3 + s(4.2, 1.8))]
            ribbon(c, low, 'red', 2)
            ribbon(c, top, 'red', 3)
        else:
            ribbon(c, [(x0, y + 1), (x0 + 2 * d, y + 2), (x0 + 3 * d, y + 5), (x0 + 3 * d + s(1, 1), y + 7)], 'red', 2)
    if when == 'over' and f == 'away' and streams(p):  # down and back, before their shoulder
        low = [(x - 3, y + 3), (x - 6, y + 5), (x - 9, y + 7 + s(5.6, 1)), (x - 11, y + 10 + s(4.4, 1.4))]
        top = [(x - 4, y + 2), (x - 8, y + 3 + s(.4, .6)), (x - 12, y + 4 + s(5.4, 1.2)), (x - 15, y + 5 + s(4.2, 1.8))]
        for pts, tone in ((low, 2), (top, 3)):
            m = rig.limb(pts, 2)
            c.shade(grow(m) & ~m, -2)
            ribbon(c, pts, 'red', tone)
    elif when == 'over' and f in ('back', 'away'):
        a, b = s(0, 1), s(5.2, 1.5)
        x -= f == 'away'
        tail = [(x - 2, y + 3), (x - 2 + a, y + 5), (x - 3 + b, y + 8)]
        m = rig.limb(tail, 3)
        c.shade(grow(m) & ~m, -2)
        c.fill(m, 'red', 3 - (m & ~move(m, -1, 0)).astype(int))
        c.dot(tail[-1][0] + 1, tail[-1][1] + 2, INK)  # its end is cut in two
    collar(c, p, when)


def collar(c, p, when):
    """The scarf round the neck."""
    x, y = p['chin']
    if when == 'over':
        rows = {'front': ['.RR........rx.', 'RRRr......rrrx', '.RRRRrrrrrrrx.', '..xrRRrrrrxx..'],
                'side': ['RRr.......', 'RRRrrrrrrx', '.RRRrrrrx.', '.xrrrrxx..'],
                'back': ['.RR........rx.', 'RRRr......rrrx', '.RRRRRRrrrrrx.', '..rRRrrrrrxx..'],
                'quarter': ['.RR......rx.', 'RRRr....rrrx', 'RRRRRrrrrrx.', '.xrRRrrrxx..'],
                'away': ['.RR......rx.', 'RRRr....rrrx', '.RRRRRrrrrrx', '..rRRrrrrxx.']}[p['facing']]
        c.map(x - {'side': 4, 'quarter': 5, 'away': 5}.get(p['facing'], 6), y - (p['facing'] != 'side'), rows, KEY)


def dragged(p):
    """What hangs at the belt of someone running moves a frame after them, (on, down): up and on as they land, then down, then off behind.
    One who rolls holds it against them."""
    return ((1, -1), (0, 1), (-1, 1))[p['frame'] % 3] if p['action'] == 'walk' else (4, -3) if p['tuck'] else (0, 0)


def satchel(c, p, when):
    """The bag, on the right hip, a sealed letter in its flap."""
    f = p['facing']
    lean, top = p['lean'], p['top']
    swing, late = dragged(p)
    if when == 'chest':
        a, b = {'front': ((27, 0), (20, 6)), 'side': ((25, 0), (20, 5)), 'back': ((20, 0), (27, 6)), 'quarter': ((27, 0), (20, 6)), 'away': ((20, 0), (26, 6))}[f]
        c.line(a[0] + lean, top + a[1], b[0], top + b[1], C('timber', 4))
    if when == 'hip':
        y = p['hip'] - 2 + late
        letter = ['4444443', '4wwwwW3', '4wwrWv3', '4wWWvv2', '3333322', '.22221.']
        flap = ['4444443', '4333332', '4333332', '43g3322', '3333322', '.22221.']
        x = {'front': 14, 'side': 15 + swing, 'back': 27, 'quarter': 13 + swing, 'away': 25 + swing}[f]
        m = np.zeros((rig.CELL, rig.CELL), bool)
        m[y:y + 6, x:x + 7] = True
        c.shade(grow(m) & ~m, -2)
        c.map(x, y, flap if f in ('back', 'away') or p['action'] == 'give' else letter, KEY)
        if f == 'side' or 'm' in p['over']:  # round a hand that passes before the bag, leather: no paper, no clasp
            near = grow(rig.limb([p['shoulder'], p['hand']], 2)) & m
            near[y + 5] = False
            c.c[near & (c.c // 8 != RAMP['timber'])] = C('timber', 3)


def tones(ramp, tone, **more):
    """A matter's letters for a map: + its light, a lit, b itself, c shaded, d deep."""
    return dict({'+': C(ramp, tone + 2), 'a': C(ramp, tone + 1), 'b': C(ramp, tone), 'c': C(ramp, tone - 1), 'd': C(ramp, tone - 2)}, **more)


# What is seen from the ways between when no map was drawn for them: for each column of the chest, the column of the front (or of
# the back) that has turned there, its middle gone towards where they head (or away from it), the far half drawn in.
TURN = {'quarter': ('front', 19, (19, 20, 20, 21, 22, 22, 23, 24, 28)), 'away': ('back', 20, (19, 23, 24, 25, 25, 26, 27, 27, 28))}


def between(maps, facing):
    seen, x0, columns = TURN[facing]
    if seen not in maps:
        return {}
    x, rows = maps[seen]
    return {facing: (x0, [''.join(r[i - x] if 0 <= i - x < len(r) else '.' for i in columns) for r in rows])}


def on(c, p, y, maps, key, edge=False):
    """A map for each facing, {facing: (x, rows)}, `y` rows below the top of the chest; it leans with the shoulders."""
    if p['facing'] in TURN and p['facing'] not in maps:
        maps = between(maps, p['facing'])
    if p['facing'] not in maps:
        return
    x, rows = maps[p['facing']]
    x, y = x + p['lean'], p['top'] + y
    if edge:
        m = np.zeros((rig.CELL, rig.CELL), bool)
        for j, r in enumerate(rows):
            for i, ch in enumerate(r):
                m[y + j, x + i] = ch != '.'
        c.shade(grow(m) & ~m, -2)
    c.map(x, y, rows, key)


def part(when, *args, **more):
    """`on` at one moment of the drawing."""
    return lambda c, p, w: on(c, p, *args, **more) if w == when else None


def in_hand(c, p, when):
    """What they hold out is a letter."""
    if when == 'over' and p['action'] == 'give':
        c.map(p['hand'][0] + (-5 if p['facing'] == 'front' else 2), p['hand'][1] - 2, ['wwwwW', 'WwwwW', 'wWrWv', 'WwWvv'], KEY)


SIP = {  # from the chin: a red draught before them, then at their lips, the head back; f: the hand that holds it
    ('front', 0): (-3, 1, ['...22.', '...vv.', '..vRrv', 'fFRRrv', 'ffRrxv', '..vxx.']),
    ('front', 1): (-3, -1, ['..vRrv', '..Rwrx', 'fFRrrx', 'ffvrxv', '.f.vv.']),
    ('side', 0): (5, 1, ['..22.', '..vv.', '.vRrv', 'fRRrx', 'ffrxv']),
    ('side', 1): (6, -5, ['...vv..', '..vRrv.', '..Rwrx.', '.vrrxv.', 'vvrxv..', '.fff...', '.ff....']),
}


def sip(facing, column):
    """What passes before the face, on a sheet of its own."""
    p = rig.pose(facing, column)
    c = Cel(rig.CELL, rig.CELL)
    if p['action'] == 'drink' and facing != 'back':
        x, y, rows = SIP[facing, p['frame']]
        c.map(p['chin'][0] + x, p['chin'][1] + y, rows, dict(KEY, f=C('skin', 3), F=C('skin', 4)))
        c.softly()
    return c


def cloak(ramp, tone, ragged=False, lining=None, cape=False, short=0, own=True):
    """It hangs from the shoulders, open before, and flies when they run; a `cape`, from under the plates, the bag and the scarf over it;
    `short`, by that much off the ground. One's own may take its place (hero.json's `capes`), but for one that isn't cloth (`own`)."""
    plain, hemmed = ramp, ramp
    if own:
        ramp, hemmed = plain + '_cloak', plain + '_hem'
        lining = (lining[0] + '_hem', lining[1]) if lining else (hemmed, tone - 2)
    k = tones(ramp, tone)

    def draw(c, p, when):
        f, t, l, s = p['facing'], p['top'], p['lean'], wave(p)
        base = falls(p, 2) - short * (not p['astride'])
        n = rig.CELL
        if f == 'front' and when == 'under':
            a = s(0, 1.4)
            m = poly(n, n, [(18 + l, t), (29 + l, t), (32 + short // 2 + a, base), (15 - short // 2 + a, base)])
            c.fill(m, *(lining or (ramp, tone - 2)))
            if short:
                c.fill(m & ~move(m, -2, 0), ramp, tone - 2)
        if f == 'quarter' and when == 'under':  # behind them, the far side of it hidden, blown up and back
            a, b = s(0, 1), s(1, 1.5)
            foot = [(24, base - 1), (13 + a, base - 1 + b), (10 + a, base - 5 + b)] if streams(p) else [(28, base), (14 + a, base)]
            m = poly(n, n, [(17 + l, t + 1), (27 + l, t), *foot, (15 + l, t + 5)])
            c.fill(m, *(lining or (ramp, tone - 2)))
            c.fill(m & ~move(m, 2, 0), ramp, tone)  # its outside, along the edge towards us
            c.fill(m & ~move(m, 1, 0), ramp, tone + 1)
        if f == 'quarter' and when == 'over' and not cape:
            on(c, p, 0, {'quarter': (16, ['..aaaab....bc.', '.a+aabbb..bbbc', 'a+aabbbb...bbc', 'aaabbbb.....bc', 'aabbbc.......c', 'abbc..........', 'abc...........'])}, k, True)
        if f == 'front' and when == 'over' and not cape:
            on(c, p, 0, {'front': (16, ['..aaaa....bbbc..', '.aaaabb..bbbbbc.', 'aaabbb....bbbbcc', 'aabbb......bbbcc', 'abb..........bcc', 'ab............cc'])}, k, True)
        if f == 'side' and when == 'hip':  # over the bag, under the arm: it is thrown back
            a, b = s(0, 1), s(1, 1.5)
            foot = [(20, base - 1), (11 + a, base - 1 + b), (9 + a, base - 4 + b)] if streams(p) else [(22, base), (14 + a, base)]
            m = poly(n, n, [(18 + l, t), (24 + l, t), (25 + l, t + 3), (23 + l, t + 7), *foot, (16 + l, t + 4)])
            hang(c, m, [((21 + l, t + 4), (foot[0][0] - 4, base - 2)), ((18 + l, t + 5), (foot[1][0] + 2, base - 2))])
        if f == 'side' and when == 'over' and not cape:
            on(c, p, 0, {'side': (19, ['.aabbb.', 'aabbbbc', 'aabbbc.', '.bbc...'])}, k, True)
        if f == 'back' and when == ('hip' if cape else 'over'):
            a = s(0, 1.4)
            m = poly(n, n, [(18 + l, t), (29 + l, t), (31 + l, t + 3), (33 + a, base), (14 + a, base), (16 + l, t + 3)])
            hang(c, m, [((22 + l, t + 4), (20 + a, base)), ((27 + l, t + 3), (28 + a, base))])
        if f == 'away' and when == ('hip' if cape else 'over'):
            a, b = s(0, 1), s(1, 1.5)
            foot = [(26, base - 1), (14 + a, base + b), (11 + a, base - 3 + b)] if streams(p) else [(31 + a, base), (15 + a, base)]
            m = poly(n, n, [(18 + l, t), (28 + l, t), (30 + l, t + 3), (29 + l, t + 6), *foot, (16 + l, t + 4)])
            hang(c, m, [((20 + l, t + 4), (foot[1][0] + 2, base - 2)), ((25 + l, t + 3), (foot[0][0] - 5, base - 1))])

    def hang(c, m, folds):
        c.shade(grow(m) & ~m, -2)
        if ragged:
            low = m & ~move(m, 0, -1)
            for x in range(0, rig.CELL, 5):
                m[:, x:x + 2] &= ~(low | move(low, 0, -1))[:, x:x + 2]
        c.fill(m, ramp, tone + (m & ~move(m, 2, 0)).astype(int) - (m & ~move(m, -2, 0)).astype(int))
        for (x0, y0), (x1, y1) in folds:
            c.line(x0, y0, x1, y1, C(ramp, tone - 1))
        c.fill(m & ~move(m, 0, -1), hemmed, tone - 1)
    draw.cut = (plain, tone, lining[0][:-4]) if own else None
    return draw


def caps(k):
    """A cap on each shoulder, over the arm; `k` tells its rim as g."""
    both = (16, ['.aa..........ab.', 'a+ab........abbc', 'aabc........bbcc', 'gggg........gggg'])
    return part('over', 1, {'front': both, 'back': both, 'side': (20, ['.aabb.', 'a+aabc', 'aaabbc', 'gggggg']),
                            'quarter': (16, ['...........ab.', '.aabb......bbc', 'a+aabc.....bbc', 'aaabbc.....ggg', 'gggggg........']),
                            'away': (18, ['.a............', 'aab......aabb.', 'aab.....a+abbc', 'ggg.....aabbbc', '........gggggg'])}, k, edge=True)


def plates(ramp, tone, rim=None, seam=None):
    """A breastplate, a dark waist, two tassets and the shoulders: one hard light on metal, one hard shade."""
    k = tones(ramp, tone, g=rim or C(ramp, tone + 1), e=C(ramp, tone - 3), m=seam or C(ramp, tone - 3), y=C('gilt', 3))
    breast = part('chest', 0, {
        'front': (19, ['bbbbbbbbcc', 'bbbbbbbbcc', 'bbaaabbbcc', 'bba++abbcd', 'bba+aabbcd', 'bbbaabbccd', 'mmmmyymmmm', 'cbbcebbccd', '.cccecccd.']),
        'side': (20, ['bbbbbbbc', 'bbbbbbbc', 'bbbbaabc', 'bbbba+ac', 'bbbba+ac', 'bbbbaabd', 'mmmmmmym', 'cbbecbbd', '.ccecccd']),
        'back': (19, ['bbbbbbbbcc', 'bbbbbbbbcc', 'bbabbebbcc', 'bbabbebbcd', 'bbabbebbcd', 'bbbbbebccd', 'mmmmmmmmmm', 'cbbcebbccd', '.cccecccd.'])}, k)
    return wear(breast, caps(k))


def rings(ramp, tone, clothes):
    """Mail: short dashes where its light turns into its shade, and a hem of points."""
    def draw(c, p, when):
        if when != 'chest':
            return
        m = rig.gown(p, clothes)
        t = p['top']
        for j, (y, x0) in enumerate(((1, 24), (2, 22), (3, 25), (5, 20), (6, 23), (7, 26))):
            for x in (x0, x0 + 4) if j % 2 else (x0,):
                if 0 <= t + y < rig.CELL and m[t + y, x] and m[t + y, x + 1]:
                    c.line(x, t + y, x + 1, t + y, C(ramp, tone - 1 - (x > 25)))
        for x in range(19, 30, 3):
            low = np.nonzero(m[:, x])[0]
            if len(low):
                c.dot(x, low.max(), C(ramp, tone - 2))
    return draw


def foot(m, rows=1):
    """The last rows of a skirt."""
    out = m.copy()
    out[:np.nonzero(m)[0].max() + 1 - rows] = False
    return out


def hem(clothes, stuff, rows=1):
    """A border at the foot of a skirt."""
    return lambda c, p, when: c.fill(foot(rig.gown(p, clothes), rows), *stuff) if when == 'chest' else None


def dusk(clothes):
    """A skirt that pales towards its foot, as the sky does."""
    def draw(c, p, when):
        if when == 'chest':
            m = rig.gown(p, clothes)
            wave = np.arange(rig.CELL) % 7 < 3
            for rows in (7, 4):
                c.shade(foot(m, rows) | (foot(m, rows + 1) & wave), 1)
    return draw


def cuffs(stuff, caped=False):
    """A border round each wrist that is on our side; from behind, a cape hides them (`caped`)."""
    def draw(c, p, when):
        side = p['facing'] in rig.ASIDE
        if caped and p['facing'] in ('back', 'away'):
            return
        for w, a, b in (('m', p['shoulder'], p['hand']), ('o', p['off_shoulder'], p['off_hand'])):
            near = p['facing'] == 'side' or w in p['over']  # drawn after what hangs at the hip
            if w in p['under'] or (side and w == 'o') or when != ('over' if near else 'hip'):
                continue
            dx, dy = a[0] - b[0], a[1] - b[1]
            step = (0, 1 if dy > 0 else -1) if abs(dy) >= abs(dx) else (1 if dx > 0 else -1, 0)
            c.fill(move(rig.limb([b, b], 2), *step) & ~rig.limb([b, b], 2), *stuff)
    return draw


def fur(ramp, tone):
    """A thick collar, its edge in tufts."""
    k = tones(ramp, tone)
    return part('over', -1, {'front': (17, ['.aa........bb.', 'a+aa......abbc', '+a+aaabbabbbbc', 'aabaabbabbabcc', '.b.bb.bc.bc.c.']),
                             'side': (18, ['.aa......', 'a+aabbbb.', '+aabbabbc', '.b.bb.bc.']),
                             'back': (17, ['.aa........bb.', 'a+aaaabbabbbbc', '+a+aabbabbabbc', 'aabaabbabbabcc', '.b.bb.bc.bc.c.']),
                             'quarter': (17, ['.aa.......b.', 'a+aaa....bbc', '+a+aaabbabbc', 'aabaababbacc', '.b.bb.bc.bc.']),
                             'away': (18, ['.aa......bb.', 'a+aaababbbbc', '+a+aabbabbbc', 'aabaabbabbcc', '.b.bb.bc.bc.'])}, k, edge=True)


def mantle(c, p, when):
    """The crown's own: red cloth to the heels, a gold hem, open before them, and flying when they run. All it leaves to be
    seen from behind is the bag, which goes over it: they still have letters to bring."""
    f, t, l, s, n = p['facing'], p['top'], p['lean'], wave(p), rig.CELL
    base, runs = falls(p, 2), streams(p)
    a, b = s(0, 1.4), s(1, 1.5)

    def cloth(pts, folds=(), edge=0):
        """`edge`: on which side it opens (1 right, -1 left), and has gold down it."""
        m = poly(n, n, pts)
        c.shade(grow(m) & ~m, -2)
        c.fill(m, 'red', 2 + (m & ~move(m, 1, 0)).astype(int) - (m & ~move(m, -3, 0)).astype(int))
        for (x0, y0), (x1, y1) in folds:  # each fold's shade, and the light on the next
            c.line(x0, y0, x1, y1, C('red', 1))
            c.line(x0 + 1, y0 + 1, (x0 + x1) // 2 + 1, (y0 + y1) // 2, C('red', 3))
        if edge:
            c.fill(m & ~move(m, -edge, 0), 'gilt', 3 if edge > 0 else 2)
        gold = m & ~move(m, 0, -2)
        c.fill(gold, 'gilt', 3 - (gold & ~move(m, 0, -1)).astype(int) + (gold & ~move(m, 4, 0) & move(m, 0, -1)).astype(int))

    if f == 'front' and when == 'under':
        c.fill(poly(n, n, [(18 + l, t + 1), (29 + l, t + 1), (32 + a, base), (15 + a, base)]), 'red', 0)
    if f == 'front' and when == 'hip':  # down over the arms at rest, their hands out of it
        cloth([(16 + l, t + 1), (21 + l, t + 1), (19 + a, base), (13 + a, base)], [((18 + l, t + 5), (15 + a, base - 2))], 1)
        cloth([(26 + l, t + 1), (31 + l, t + 1), (34 + a, base), (28 + a, base)], [((29 + l, t + 5), (31 + a, base - 2))], -1)
        for w, hand in (('m', p['hand']), ('o', p['off_hand'])):
            if w not in p['over'] + p['under']:
                rig.paint(c, rig.limb([hand, hand], 2), ('skin', 3))
    if f == 'side' and when == 'hip':
        foot = [(20, base - 1), (10 + a, base + b), (6 + a, base - 4 + b)] if runs else [(24, base), ((14 if p['lie'] else 12) + a, base)]
        cloth([(18 + l, t), (25 + l, t), (26 + l, t + 3), (24 + l, t + 8), *foot, (15 + l, t + 4)],
              [((20 + l, t + 5), (foot[0][0] - 6, base - 2)), ((23 + l, t + 5), (foot[0][0] - 2, base - 3))])
    if f == 'back' and when == 'over':
        cloth([(17 + l, t), (30 + l, t), (32 + l, t + 3), (34 + a, base), (13 + a, base), (15 + l, t + 3)],
              [((19 + l, t + 5), (17 + a, base - 2)), ((23 + l, t + 5), (22 + a, base - 2)), ((27 + l, t + 5), (28 + a, base - 2))])
    if f == 'quarter' and when == 'under':
        foot = [(25, base - 1), (12 + a, base + b), (8 + a, base - 4 + b)] if runs else [(30, base), (13 + a, base)]
        cloth([(17 + l, t + 1), (28 + l, t), *foot, (14 + l, t + 5)])
    if f == 'quarter' and when == 'hip':
        foot = [(20, base - 1), (13 + a, base + b), (9 + a, base - 4 + b)] if runs else [(20 + a, base), (13 + a, base)]
        cloth([(16 + l, t + 1), (22 + l, t + 1), *foot, (14 + l, t + 5)], [((18 + l, t + 5), (foot[1][0] + 3, base - 2))], 1)
        if 'm' not in p['over']:
            rig.paint(c, rig.limb([p['hand']] * 2, 2), ('skin', 3))
    if f == 'away' and when == 'over':
        foot = [(28, base - 1), (13 + a, base + b), (8 + a, base - 3 + b)] if runs else [(33 + a, base), (14 + a, base)]
        cloth([(17 + l, t), (29 + l, t), (31 + l, t + 3), (31 + l, t + 7), *foot, (15 + l, t + 4)],
              [((19 + l, t + 5), (foot[1][0] + 4, base - 2)), ((23 + l, t + 5), (foot[0][0] - 9, base - 2)), ((27 + l, t + 5), (foot[0][0] - 4, base - 2))])


def half_cape(c, p, when):
    """The crown's red, off the shoulder the bag leaves free; a line of gold at its foot."""
    f, t, l, s, n = p['facing'], p['top'], p['lean'], wave(p), rig.CELL
    base, runs = falls(p, 3), streams(p)
    a, b = s(0, 1.4), s(1, 1.5)

    def cloth(pts, folds=()):
        m = poly(n, n, pts)
        c.shade(grow(m) & ~m, -2)
        c.fill(m, 'red', 2 + (m & ~move(m, 2, 0)).astype(int) - (m & ~move(m, -2, 0)).astype(int))
        for (x0, y0), (x1, y1) in folds:
            c.line(x0, y0, x1, y1, C('red', 1))
            c.line(x0 + 1, y0 + 1, (x0 + x1) // 2 + 1, (y0 + y1) // 2, C('red', 3))
        low = m & ~move(m, 0, -1)
        c.fill(low, 'gilt', 3)

    if when == 'under':
        if f == 'front':
            cloth([(23 + l, t), (30 + l, t), (35 + a, base), (24 + a, base)], [((30 + l, t + 6), (31 + a, base - 1))])
        if f == 'side':
            cloth([(17 + l, t + 1), (24 + l, t), (20, base - 1), (11 + a, base - 1 + b), (9 + a, base - 5 + b), (15 + l, t + 5)] if runs else [(17 + l, t), (24 + l, t), (23, base), (13 + a, base), (15 + l, t + 4)], [((17 + l, t + 5), (15 + a, base - 2))])
        if f == 'quarter':
            if runs:
                cloth([(18 + l, t + 2), (26 + l, t + 1), (22, base - 2), (12 + a, base - 1 + b), (10 + a, base - 5 + b)])
            cloth([(24 + l, t), (30 + l, t + 1), (33 + a, base), (24 + a, base)], [((29 + l, t + 6), (30 + a, base - 1))])
    if when == 'hip':
        if f == 'back':
            cloth([(16 + l, t), (26 + l, t), (27 + l, t + 3), (25 + a, base), (12 + a, base), (14 + l, t + 4)], [((19 + l, t + 4), (17 + a, base - 1)), ((23 + l, t + 3), (22 + a, base - 1))])
        if f == 'away':
            foot = [(24, base - 1), (12 + a, base + b), (9 + a, base - 4 + b)] if runs else [(25 + a, base), (12 + a, base)]
            cloth([(17 + l, t), (26 + l, t), (27 + l, t + 4), *foot, (15 + l, t + 4)], [((19 + l, t + 4), (foot[1][0] + 4, base - 2)), ((24 + l, t + 3), (foot[0][0] - 4, base - 1))])
    if when == 'over':
        on(c, p, 0, {'front': (25, ['.HRr..', 'gRRrx.', 'nRRrrx', '.Rrrrx', '.RrrrX', '..rrrX', '..rrxX', '...rxX']),
                     'quarter': (26, ['.Rr.', 'gRrx', 'nRrx', '.rrx', '.rrX', '..rX', '..xX']),
                     'back': (15, ['..HRR', '.HRRr', 'HRRrr', 'HRrrr', 'Rrrrx', 'Rrrx.']),
                     'away': (16, ['..RR', '.RRr', 'RRrr', 'Rrrr', 'Rrrx'])}, dict(R, H=C('red', 4), X=C('red', 1), **GOLD), True)


def ermine(c, p, when):
    """The mantle's collar: winter fur, black tails hanging along its edge (higher up they make eyes of it), and its clasp."""
    key = dict(tones('plaster', 4), k=C('soot', 1), G=C('gilt', 4), g=C('gilt', 3), n=C('gilt', 1))
    if when == 'over':
        on(c, p, -1, {
            'front': (16, ['..aa........bb..', '.a+aaa....bbbbc.', 'a+a+aaaabbbbbbcc', '+a+aaaabbbbbbbcc', 'a+aakaabbbbkbbcc', 'bkaakaaGgbbkbkcd', '.kcc.cbgnbc.ck..']),
            'side': (18, ['.aa.......', 'a+aaabbbb.', '+a+aabbbbc', 'a+aabbbkcc', 'bkaakbbkcd', '.kccckbc..']),
            'back': (16, ['..aa........bb..', '.a+aaaaabbbbbbc.', 'a+a+aaaabbbbbbcc', '+a+aaaabbbbbbbcc', 'a+aakaabbbbkbbcc', 'bkaakabkbbbkbkcd', '.kcc.cbkbcc.ck..']),
            'quarter': (16, ['..aa.......b..', '.a+aaa....bbc.', 'a+a+aaabbbbbbc', '+a+aaaabbbbbcc', 'a+aakaabbbkbcc', 'bkaakaabGgkbkd', '.kcc.cbbgn.ck.']),
            'away': (17, ['..aa......bb..', '.a+aaaabbbbbc.', 'a+a+aaabbbbbcc', '+a+aaabbbbbbcc', 'a+akaabbbkbbcc', 'bkakabkbbkbkcd', '.kc.cbkbcc.ck.'])}, key, edge=True)


def over_all(c, p, when):
    """The bag, over a mantle that hides them from behind."""
    behind = p['facing'] in ('back', 'away')
    if when != 'hip' or not behind:
        satchel(c, p, 'hip' if behind and when == 'over' else when)


def muddy(c, p, when):
    """The road, on their boots."""
    if when == 'chest':
        boots = c.c // 8 == RAMP['boot']
        c.c[boots & ~move(boots, 0, -1)] = C('soil', 3)


def wear(*parts):
    def draw(c, p, when):
        for d in parts:
            d(c, p, when)
    draw.cut = next((d.cut for d in parts if getattr(d, 'cut', None)), None)
    return draw


def look(ramp, tone, **more):
    return dict(dict(top=(ramp, tone), sleeves='long', legs=('earth', 1), boots=('boot', 3), belt=('timber', 1)), **more)


WAISTCOAT = part('chest', 1, {'front': (23, ['wW', 'wW', 'wv']), 'side': (27, ['W', 'W', 'v'])}, KEY)
RUNE = {'v': (C('lilac', 3), C('lilac', 3)), 'q': (C('lilac', 1), C('lilac', 1))}  # alight at any hour
EMBER = {n: (C('flame', t), C('flame', t)) for n, t in (('q', 0), ('e', 1), ('E', 2))}  # as hot by day as by night
GOLD = {'g': C('gilt', 3), 'G': C('gilt', 4), 'n': C('gilt', 2)}
SUN = dict(n=C('gilt', 1), y=(C('amber', 4), C('flame', 2)), Y=(C('amber', 5), C('flame', 3)))  # it has not quite set
STARS = {'g': (C('gilt', 3), C('gilt', 3)), 'G': (C('gilt', 4), C('gilt', 4)), 'n': C('gilt', 2), 'm': C('midnight', 4)}  # they keep their light in the dark


def wardrobe():
    """Every outfit: what it is cut from, and what is laid on it."""
    bag = (satchel, scarf, in_hand)  # the courier's own, whatever they wear
    short = (satchel, collar, in_hand)  # the same with a robe on: the scarf is tucked in
    under = lambda c, p, when: satchel(c, p, when) if p['facing'] in ('front', 'quarter') else None  # a cloak hides the bag but from before
    leather = look('timber', 3, sleeve=('plaster', 4), skirt='tunic', belt=('timber', 1))
    iron = look('stone', 3, sleeve=('stone', 1), skirt='tunic', belt=None, legs=('stone', 1))
    mage = look('blue', 1, skirt='robe', belt=('gilt', 2))
    scaled = look('pine', 3, skirt='tunic', sleeve=('timber', 2), belt=('hair', 1))
    runic = look('stone', 2, skirt='tunic', sleeve=('lilac', 0), belt=None, legs=('lilac', 0))
    city = look('silver', 2, skirt='tunic', sleeve=('blue', 1), belt=None, legs=('blue', 0))
    oil = look('woad', 2, skirt='coat', belt=None, legs=('earth', 1))
    guard = look('silver', 3, skirt='tunic', sleeve=('red', 1), belt=None, legs=('stone', 1))
    dawn = look('plaster', 4, skirt='tunic', sleeve=('umber', 3), belt=None, legs=('umber', 2))
    black = look('blackiron', 2, skirt='tunic', sleeve=('blackiron', 1), belt=None, legs=('blackiron', 1))
    warden = look('silver', 2, skirt='tunic', belt=None, legs=('stone', 1))
    frost = look('ice', 4, skirt='robe', belt=('lilac', 2))
    knight = look('silver', 2, skirt='tunic', legs=('red', 0))
    ranger = look('moss', 2, sleeve=('timber', 3), skirt='tunic', belt=('timber', 1))
    silk = look('silver', 3, skirt='robe', belt=('lilac', 1))
    quit_ = look('blue', 1, skirt='tunic', legs=('stone', 1))
    royal = look('blue', 1, skirt='tunic', belt=('gilt', 2), legs=('earth', 1))
    gown_ = look('blue', 1, skirt='robe', belt=('gilt', 2))
    star = look('midnight', 1, skirt='robe', belt=('gilt', 2))
    return {
        'plain': (PLAIN, wear(WAISTCOAT, *bag)),
        'night': (look('plaster', 4, skirt='knee', belt=None, legs=('skin', 3), boots=('skin', 3)), wear(hem(PLAIN, ('plaster', 3)))),  # a long shirt, their feet bare
        'leather_armor': (leather, wear(  # laced; one patch of it was a cow's
            part('chest', 1, {'front': (19, ['....L.L...', '.....L....', '....L.L...', '..........', '......kwws', '......wwks', '......wkks']),
                              'side': (20, ['......L.', '.......L', '......L.', '........', '.....kws', '.....wks']),
                              'back': (19, ['....c.....', '....c.....', '....c.....', '..........', '....c.....', '....c.....', '....c.....']),
                              'quarter': (19, ['.....L.L.', '......L..', '.....L.L.', '.........', '......kww', '......wwk', '......wkk'])},
                 tones('timber', 3, k=C('jet', 2), w=W['w'], s=C('timber', 5), L=C('thatch', 4))),
            caps(tones('timber', 4, g=C('timber', 2))), *bag)),
        'iron_armor': (iron, wear(plates('stone', 3), *bag)),
        'mage_robe': (mage, wear(hem(mage, ('gilt', 3)), cuffs(('gilt', 3)),
            part('chest', 1, {'front': (19, ['...G......', '..GnG...n.', '...G......', '..........', '......n...', '.n...nGn..', '......n...', '..n......n']),
                              'side': (20, ['....n...', '...nGn..', '....n...', '........', '..n.....', '.....n..', '.n......']),
                              'back': (19, ['......G...', '.n...GnG..', '......G...', '..........', '..n.......', '.nGn...n..', '..n.......', '......n...']),
                              'quarter': (19, ['.....G...', '....GnG..', '.....G...', '.........', '.......n.', '..n...nGn', '.......n.', '...n.....']),
                              'away': (20, ['...G.....', '..GnG....', '...G.....', '.........', '......n..', '.n...nGn.', '......n..', '..n......'])}, GOLD), *short)),
        'starweave_robe': (star, wear(dusk(star), hem(star, ('gilt', 3)), cloak('midnight', 1, lining=('lilac', 1), cape=True), cuffs(('gilt', 3), caped=True),
            part('chest', 2, {'front': (19, ['......G...', '..........', '..........', '..........', '..........', '..g.......', '......g...', '.....gGg..', '......g...', '..G.......']),
                              'side': (20, ['.....G..', '........', '........', '........', '........', '..g.....', '.gGg....', '..g..G..', '........', '.G......']),
                              'quarter': (19, ['......G..', '.........', '.........', '.........', '.........', '..g......', '.....g...', '....gGg..', '.....g...', '..G......'])}, STARS),
            part('hip', 4, {'back': (17, ['....G.........', '..............', '..g...........', '.gGg....G.....', '..g...........', '..........g...', '......G..gGg..', '..........g...', '...G..........']),
                            'away': (18, ['...G........', '............', '.g..........', 'gGg....G....', '.g..........', '........g...', '....G..gGg..', '........g...', '..G.........'])}, STARS), *short)),
        'traveler_cloak': (look('timber', 2, sleeve=('plaster', 4)), wear(under, cloak('thatch', 3),
            part('over', 1, {'front': (23, ['gn'])}, GOLD),
            part('over', 6, {'back': (18, ['RrRr', 'rRrR', 'RrRr']), 'away': (20, ['RrR', 'rRr', 'RrR'])}, dict(R=C('water', 2), r=C('water', 1))), collar, in_hand)),
        'shadow_cloak': (look('jet', 1, sleeve=('jet', 2), legs=('jet', 1), belt=('lilac', 0)), wear(under, cloak('lilac', 0, ragged=True, lining=('jet', 0)),
            part('over', 1, {'front': (22, ['wW.', 'W..', 'Ww.'])}, KEY), collar, in_hand)),
        'scaled_mail': (scaled, wear(cloak('umber', 2, cape=True),
            part('chest', 1, {'front': (19, ['c..c..c..c', '+cc+cca.cc', 'c..c..c..c', '..........', 'c..c..c..c', 'a.ca.cb.cb', 'n..n..n..n']),
                              'side': (20, ['c..c..c.', '+cc+cca.', 'c..c..c.', '........', 'c..c..c.', 'a.ca.cb.', 'n..n..n.']),
                              'back': (19, ['c..c..c..c', '+cc+cca.cc', 'c..c..c..c', '..........', 'c..c..c..c', 'a.ca.cb.cb', 'n..n..n..n'])}, tones('pine', 3, n=C('hair', 2))),
            caps(tones('pine', 4, g=C('hair', 2))), *bag)),
        'runic_armor': (runic, wear(cloak('lilac', 1, cape=True), plates('stone', 2, RUNE['q'], RUNE['q']), *bag,
            part('chest', 2, {'front': (22, ['v.v.v', 'v.v.v', '.vvv.', '..v..', '..v..', '..v..']), 'side': (24, ['v.v', 'v.v', '.v.', '.v.', '.v.']),
                              'back': (24, ['v.v', 'v.v', '.v.', '.v.', '.v.']), 'quarter': (24, ['v.v', 'v.v', '.v.', '.v.', '.v.', '.v.'])}, RUNE),
            part('over', 2, {'front': (17, ['vv..........vv']), 'back': (17, ['vv..........vv']), 'side': (21, ['.vv.']),
                             'quarter': (17, ['...........v', '.vv.........']), 'away': (18, ['v...........', '..........vv'])}, RUNE))),
        'city_plate': (city, wear(cloak('blue', 1, cape=True), plates('silver', 2, C('gilt', 3), C('gilt', 2)),
            part('chest', 2, {'front': (22, ['BBBq', 'BwBq', 'wwwq', '.Bq.']), 'quarter': (24, ['BBq', 'Bwq', 'wwq', '.q.'])}, {'q': C('blue', 1), 'B': C('blue', 2), 'w': C('plaster', 5)}), *bag)),
        'crownsguard_plate': (guard, wear(plates('silver', 3, C('gilt', 3), C('gilt', 1)), half_cape, *bag,
            part('hip', 3, {'front': (20, ['G.G.g', 'GGggn', 'nnnnn', 'xxxxx']), 'quarter': (22, ['G.G.g', 'GGggn', 'nnnnn', 'xxxxx']), 'side': (24, ['G.g', 'Ggn', 'nnn', 'xxx'])},
                 dict(GOLD, x=C('silver', 1), **{'.': C('silver', 4)})))),
        'dawnwatch_mail': (dawn, wear(cloak('amber', 4, cape=True, lining=('amber', 3), short=5), plates('plaster', 4, C('gilt', 3), C('gilt', 2)), *short,
            part('hip', 2, {'front': (20, ['.nnn.', 'nYYyn', 'YYYyy', 'nnnnn']), 'quarter': (22, ['.nnn.', 'nYYyn', 'YYYyy', 'nnnnn']), 'side': (24, ['.nn', 'nYy', 'YYy', 'nnn'])}, SUN))),
        'oilskin_coat': (oil, wear(
            part('chest', 0, {'front': (19, ['+a...c....', '.a.g.cg...', '.....c....', '.a.g.cg...', '.....c....', 'aa.g.cg.cc', '.....c....', '+a...c....', 'aa...c..cc']),
                              'side': (20, ['.......c', '......gc', '.......c', '......gc', '.......c', 'aa....gc', '.......c']),
                              'back': (19, ['...aa.....', '....c.....', '....c.....', '..........', '...gccg...', '....c.....', '....c.....', '....c.....'])}, tones('woad', 2, g=C('gilt', 3))),
            part('hip', 5, {'front': (26, ['v.v', 'Ss.', 'sS.']), 'quarter': (25, ['v.v', 'Ss.', 'sS.'])}, {'v': C('silver', 3), 'S': C('silver', 2), 's': C('silver', 1)}), *bag)),
        'blackiron_plate': (black, wear(cloak('tile', 1, ragged=True, cape=True), plates('blackiron', 2, EMBER['e'], EMBER['q']),
            part('chest', 2, {'front': (22, ['.E..', 'eEe.', '.e..']), 'side': (24, ['.E', 'eE', '.e'])}, EMBER), *bag)),
        'warden_hauberk': (warden, wear(cuffs(('thatch', 3)), cloak('water', 2, cape=True), rings('silver', 2, warden), hem(warden, ('thatch', 3), 2), *bag,
            part('chest', 2, {'front': (22, ['w.w.w', 'wwwww', '.www.', '.w.w.', '.w.w.']), 'side': (24, ['w.w', 'www', 'www', 'w.w']),
                              'back': (24, ['w.w', 'www', 'www', 'w.w']), 'quarter': (24, ['w.w', 'www', 'www', 'w.w', 'w.w'])}, {'w': C('water', 1)}))),
        'frostweave_robe': (frost, wear(hem(frost, ('plaster', 5), 2), cuffs(('plaster', 5)), satchel, in_hand, fur('plaster', 4))),
        'knights_mail': (knight, wear(cloak('red', 1, cape=True), rings('silver', 2, knight),
            part('chest', 0, {'front': (21, ['RrrrrX', 'Rrgrrx', 'RggnrX', 'Rrgrrx', 'nnnnnn', 'Rrrrrx', 'Rrrrrx', 'rrrrxx', '.rrxx.']), 'side': (23, ['rrrx', 'rrrx', 'rrrx', 'rrrx', 'nnnn', 'rrrx', 'rrrx', 'rrxx']),
                              'back': (21, ['Rrrrrx', 'Rrrrrx', 'Rrrrrx', 'Rrrrrx', 'nnnnnn', 'Rrrrrx', 'Rrrrrx', 'rrrrxx', '.rrxx.'])}, dict(R, X=C('red', 1), g=C('gilt', 3), n=C('gilt', 2))), *bag)),
        'ranger_jerkin': (ranger, wear(cloak('moss', 2, cape=True),
            part('chest', 2, {'front': (19, ['.....nLn..', '...nnLnL..', '.....nLnbb', '..........', '..bbnn..bb', '.bb.nnnbbb', '..nn..n...']),
                              'side': (20, ['...bb.nL', '..bbnnLn', '........', '........', '.nn..bb.', 'nnnbbb..', '...bb.nn']),
                              'back': (19, ['..bb..bb..', '.bbb.bbbnn', '..nn...nn.', '..........', '.nnn.bbb..', '..n.bbb.nn', '.bb..n....'])},
                 {'b': C('moss', 3), 'n': C('timber', 2), 'L': C('thatch', 4)}),
            part('over', 0, {'front': (16, ['..a+ab....bbbc..', '.a+abbabbabbbcc.', '.ab.bba.bbb.bcc.', '..b..b...b...c..']), 'side': (18, ['..a+abb.', '.a+abbbc', '.ab.bb.c', '..b..b..']),
                             'back': (16, ['..a+abbabbabbc..', '.a+abbabbabbbcc.', '.ab.bba.bbb.bcc.', '..b..b...b...c..']),
                             'quarter': (16, ['...a+ab...bc.', '.a+abbabbbbcc', 'a+abbabbb.bcc', '.ab.bb.b...c.', '..b..b.......']),
                             'away': (18, ['.a+abbabbbc..', 'a+abbabbabbbc.', '.ab.bbabbabbcc', '..b..b.bb.bbc.', '.........b..c.'])}, tones('moss', 3, **{'+': C('leaf', 5)}), edge=True), *bag)),
        'silkweave_robe': (silk, wear(hem(silk, ('lilac', 1)), cuffs(('lilac', 1)),
            part('chest', 1, {'front': (19, ['....cc....', '....cL....', '....c.L...', '..........', '......LL..', '....LL..L.', '..LL......', '.L........']),
                              'side': (20, ['....L...', '.....L..', '........', '...LL...', '.LL..L..', 'L.....L.']),
                              'back': (19, ['..L.......', '...LL.....', '.....LL...', '..........', '......LL..', '....LL....', '..LL......', '.L........'])}, tones('silver', 3, L=C('lilac', 1))), *short)),
        'resignation_mail': (quit_, wear(cloak('blue', 1, cape=True), rings('blue', 1, quit_), *bag,
            part('chest', 2, {'front': (21, ['wwwwwww', 'vwwwwwv', 'wvwwwvw', 'wwvrvww', 'WWWWWWW']), 'side': (24, ['www', 'vwv', 'wrw', 'WWW']),
                              'back': (24, ['wrw', 'wvw', 'wvw', 'WWW']), 'quarter': (22, ['wwwwww', 'vwwwwv', 'wvwwvw', 'wwvrww', 'WWWWWW'])}, dict(KEY, v=C('plaster', 2)), edge=True))),
        'nobodys_cloak': (look('water', 1, sleeve=('water', 2), belt=('timber', 1)), wear(under, cloak('water', 3, lining=('water', 0)),
            part('hip', 2, {'front': (26, ['.ss', '.sS', '.S.', '.S.']), 'side': (25, ['ss', 'sS', 'S.', 'S.']), 'quarter': (25, ['ss', 'sS', 'S.', 'S.'])}, {'s': C('silver', 4), 'S': C('silver', 2)}), collar, in_hand)),
        'royal_mantle': (royal, wear(muddy, hem(royal, ('gilt', 3)), mantle, over_all, in_hand, ermine)),
        'royal_gown': (gown_, wear(muddy, hem(gown_, ('gilt', 3), 2), mantle, over_all, in_hand, ermine)),
        **hero_wilds.bodies(sys.modules[__name__]),
        **{'plain_' + n: worn for n, worn in classes().items()},
    }


def ragged(clothes, dark, deep=None):
    """The hem of a skirt worn away in bites; `deep`: what is left of its edge is that colour."""
    def draw(c, p, when):
        if when != 'chest':
            return
        two, x = foot(rig.gown(p, clothes), 2), np.arange(rig.CELL) % 5
        c.fill(foot(two) | (two & (x < 3)), *dark)
        if deep:
            c.fill(two & ~foot(two) & (x == 3), *deep)
    return draw


def one_cap(k):
    """A cap on their right shoulder alone, `k` as for `caps`."""
    return part('over', 1, {'front': (16, ['.aa.', 'a+ab', 'aabc', 'gggg']), 'side': (20, ['.aabb.', 'a+aabc', 'aaabbc', 'gggggg']), 'back': (28, ['.aa.', 'aabb', 'abbc', 'gggg']),
                             'quarter': (16, ['.....', '.aab.', 'a+abc', 'aabbc', 'ggggg']), 'away': (27, ['.....', '.aab.', 'a+bbc', 'aabbc', 'ggggg'])}, k, edge=True)


def classes():
    """What each of the seven left home in, under the courier's scarf and bag: as the book's figure wears it (tools/doll_art.py)."""
    bag = (satchel, scarf, in_hand)
    quilt = look('rust', 3, skirt='tunic', sleeve=('rust', 3), belt=('timber', 1), legs=('slate', 1))
    student = look('blue', 2, skirt='knee', sleeve=('blue', 2), belt=('lilac', 0), legs=('earth', 1))
    grey = look('soot', 2, sleeve=('stone', 3), sleeves='rolled', belt=('timber', 2), legs=('jet', 2))
    wool = look('plaster', 4, skirt='knee', sleeve=('plaster', 4), belt=('gilt', 2), legs=('earth', 2))
    green = look('pine', 2, skirt='tunic', sleeve=('plaster', 4), sleeves='rolled', belt=('timber', 1), legs=('timber', 2))
    arming = look('slate', 2, skirt='tunic', sleeve=('slate', 3), belt=('timber', 1), legs=('slate', 1))
    mourning = look('lilac', 0, skirt='knee', sleeve=('lilac', 0), belt=('jet', 1), legs=('jet', 1))
    shut = {'k': C('jet', 0), 'w': C('plaster', 5), 'W': C('plaster', 4), 'v': C('plaster', 2)}
    return {
        'warrior': (quilt, wear(  # quilted in long rolls, one shoulder of leather
            part('chest', 2, {'front': (19, ['aac.ac.bcd', 'a.c..c.bcd', 'a.c..c.bcd', '..........', 'a.c..c.bcd', '..c..c.bcd', '..c..c.bcd']),
                              'side': (20, ['a.c.ac.b', 'a.c..c.b', 'a.c..c.b', '........', 'a.c..c.b', '..c..c.b', '..c..c.b']),
                              'back': (19, ['aac.ac.bcd', 'a.c..c.bcd', 'a.c..c.bcd', '..........', 'a.c..c.bcd', '..c..c.bcd', '..c..c.bcd'])}, tones('rust', 3)),
            cuffs(('timber', 2)), one_cap(tones('timber', 3, g=C('timber', 1))), *bag)),
        'mage': (student, wear(  # a student's long coat, open; its hem has met their homework
            part('chest', 1, {'front': (22, ['WwwW', 'dwwd', 'dwWd', '....', '.kk.', '.kk.', '.kk.', '.kk.', '.kk.', '.kk.', '.kk.']),
                              'side': (26, ['wW', 'dw', 'dw'])}, dict(shut, d=C('blue', 0), k=C('earth', 0))),
            ragged(student, ('cinder', 1), ('flame', 1)), *bag)),
        'rogue': (grey, wear(
            part('chest', 1, {'front': (19, ['.t......t.', '..t....t..', '...t..t...', '....tt....', '..........', '.s.s..s.s.']), 'side': (20, ['.t......', '..tt....', '....tt..', '......t.', '........', '..s.s.s.']),
                              'back': (19, ['.t......t.', '..t....t..', '...t..t...', '....tt....', '..........', '.s.s..s.s.'])}, {'t': C('timber', 4), 's': C('silver', 3)}),
            cuffs(('plaster', 3)), *bag)),
        'cleric': (wool, wear(hem(wool, ('gilt', 3)), cuffs(('gilt', 3)),
            part('chest', 1, {'front': (19, ['bbbw..wbbb', 'bbbw..wbbc', 'bbcw..wbcc', '..........', 'bbcw..wbcc', '.ww....ww.']), 'side': (20, ['bbbbbbw.', 'bbbbbbw.', 'bbbbbcw.', '........', 'bbbbccw.', 'wwwwww..']),
                              'back': (19, ['bbbbbbbbbb', 'bbbbbbbbbc', 'bbbbbbbbcc', '..........', 'bbbbbbbbcc', 'wwwwwwwwww'])}, dict(tones('timber', 4), w=C('plaster', 5))),
            caps(tones('plaster', 4, g=C('plaster', 2))), *bag)),
        'ranger': (green, wear(
            part('chest', 2, {'front': (22, ['LwwL', '.LL.', 'L..L']), 'side': (26, ['L.', '.L', 'L.'])}, {'L': C('thatch', 4), 'w': C('plaster', 4)}), cuffs(('timber', 3)),
            part('over', 0, {'front': (16, ['..aaabbbbbbbbc..', '.a+abbbbbbbbbcc.', 'a+abbc....bbbbcc', '.bbc........bcc.']), 'side': (18, ['..aabbb.', '.a+abbbc', 'a+abbbbc', '.bbbbcc.']),
                             'back': (16, ['..aaabbbbbbbbc..', '.a+abbbbbbbbbcc.', 'a+abbbbbbbbbbbcc', '.bbc..cbbc..bcc.']),
                             'quarter': (16, ['..aaabbbbbbbc.', '.a+abbbbbbbbcc', 'a+abbbbc...bcc', 'aabbbcc....bc.', '.bbbc.........']),
                             'away': (18, ['.aaabbbbbbbc..', 'a+abbbbbbbbbc.', 'aabbbbbbbbbbcc', '.bbbbbbbbbbbcc', '..bc..cbbbbbc.'])}, tones('pine', 3), edge=True), *bag)),
        'paladin': (arming, wear(
            part('chest', 0, {'front': (21, ['abbbbc', 'abwwbc', 'abwwbc', 'abwwbc', 'abwwbc', 'tttttt', 'abwwbc', 'abwwbc', 'abwwbc', 'abwwbc', 'abwwbc', 'cccccc']), 'side': (23, ['abbc', 'abbc', 'abbc', 'abbc', 'abbc', 'tttt', 'abbc', 'abbc', 'abbc', 'abbc', 'cccc']),
                              'back': (21, ['abbbbc', 'abwwbc', 'abwwbc', 'abwwbc', 'abwwbc', 'tttttt', 'abwwbc', 'abwwbc', 'abwwbc', 'abwwbc', 'abwwbc', 'cccccc']),
                              'quarter': (22, ['abbbc', 'abwwc', 'abwwc', 'abwwc', 'abwwc', 'ttttt', 'abwwc', 'abwwc', 'abwwc', 'abwwc', 'abwwc', 'ccccc'])}, dict(tones('amber', 4), c=C('amber', 2), w=C('plaster', 5), t=C('timber', 2)), edge=True),
            cuffs(('timber', 2)), *bag)),
        'necromancer': (mourning, wear(cuffs(('lilac', 1)),
            part('chest', 1, {'front': (19, ['..d..wd...', '.....kd...', '.....wd...', '..........', '.....wd...', '.....kd...', '.....wd...', '.....kd...', '.....kd...', '.....kd...', '.....kd...']),
                              'side': (24, ['..w', '..k', '..w', '...', '..w', '..k', '..w'])}, dict(tones('lilac', 1), k=C('jet', 0), w=C('plaster', 4), d=C('lilac', 1))),
            ragged(mourning, ('jet', 0)), *bag)),
    }


PLAIN = dict(top=('water', 2), sleeve=('plaster', 4), sleeves='rolled', legs=('earth', 1), boots=('boot', 3), belt=('timber', 1))



# Their hair, drawn with their face: for each facing the rows, and where the chin is in them. H h d D: the hair, light to
# dark, * its gleam; f F s S: the skin, P a cheek; e over i: an eye; b B: a ribbon. No mouth and no brow: at this size a mouth is a
# dark bar and a brow is a frown. The eyes stand low and wide apart; the hair falls in few large locks, its gleam up and left.
HAIR = {
    'tousled': {
        'front': ('''
            ....HHh.h..
            ..HH*HHhhd.
            .HH*HHhhhhd
            .H*HHhhhhhD
            HHHhdhhhdhD
            Hhdffdhffhd
            hdffffffffd
            .sfefffefs.
            .sfifffifs.
            ..PfffffP..
            ...sfffs...'''.split(), (5, 10)),
        'side': ('''
            ...HHHh.h..
            ..H**HHhhh.
            .H**HHhhhhh
            .HHHHhhhhhd
            HHHhhhhhdh.
            HHhhhhdhdff
            Hhhhhdshfff
            .hhhdSsffef
            ..hhdssffiff
            ..dd.sfffP.
            .....ssff..'''.split(), (6, 10)),
        'back': ('''
            ....HHh.h..
            ..HH*HHhhd.
            .HH*HHhhhhd
            .H*HHhhhhhD
            HHHhhhhhhhD
            HHhhhhhhdhD
            HhhhhhhhdhD
            hhhhhhhhdhD
            .hhhdhhdhD.
            ..dhhdhdD..
            ...ssSSs...'''.split(), (5, 10)),
        'quarter': ('''
            ....HHHh.h.
            ..HH**Hhhh.
            .HH**HHhhhd
            .H*HHHhhhhD
            HHHHhhhdhhD
            HHhhhdfdhfd
            Hhhhdfffdff
            .hhhSffeffe
            ..hdssfiffi
            ..dd.sPfffP
            .....ssfff.'''.split(), (5, 10)),
        'away': ('''
            ....HHh.h..
            ..HH*HHhhh.
            .HH*HHhhhhd
            .H*HHhhhhhd
            HHHhhhhhhhD
            HHhhhhhhdhD
            Hhhhhhhhdhs
            hhhhhhhhdsf
            .hhhhdhhdsf
            ..dhhhdhDs.
            ....sSSs...'''.split(), (5, 10)),
    },
    'braid': {
        'front': ('''
            ....HHHhh....
            ..HH*HHhhhd..
            .HH*HHdhhhhd.
            .H*HHdhdhhhD.
            HHHhdfdhhhdD.
            HHhdfffdhhdD.
            HhdfffffdhdD.
            HhfefffefhdD.
            hhsifffishdD.
            .hdPfffPdhd..
            .d.sfffs..Hhd
            ..........Hhd
            .........Hhd.
            ..........Hhd
            .........Hhd.
            .........bBB.
            ..........hd.'''.split(), (5, 10)),
        'side': ('''
            ...HHHHh.....
            ..H**HHhhh...
            .H**HHhhhhh..
            .HHHHhhhhhd..
            HHHhhhhhdff..
            HHhhhhhdfff..
            Hhhhhhdsfff..
            hhhhhdsffef..
            .hhhDdsffiff.
            .HhdDsfffP...
            .Hhd.ssff....
            ..Hhd........
            .Hhd.........
            ..Hhd........
            .Hhd.........
            ..bBB........
            ...hd........'''.split(), (6, 10)),
        'back': ('''
            ...HHHhh...
            ..HH*Hdhhd.
            .HH*HHdhhhd
            .H*HHhdhhhD
            HHHHhhdhhhD
            HHhhhhdhhdD
            HhhdhHhdhhD
            hhhhdHhdhdD
            .hhhdHhdhD.
            ..dhdHhdD..
            ....sHhds..
            .....Hhd...
            ....Hhd....
            .....Hhd...
            ....Hhd....
            ....bBB....
            .....hd....'''.split(), (5, 10)),
        'quarter': ('''
            .....HHHhh..
            ...HH**hhhh.
            ..HH**HdhhhD
            .HH*HHdfdhhD
            .HHHhdfffdhd
            HHhhhdffffdd
            HHhhhdffffff
            HhhhSfffeffe
            hhhhdsffiffi
            .Hhhd.sPfffP
            .Hhd..ssfff.
            Hhd.........
            .Hhd........
            Hhd.........
            .Hhd........
            .bBB........
            ..hd........'''.split(), (6, 10)),
        'away': ('''
            ...HHHhhh..
            ..H*Hdhhhh.
            .H*HHdhhhhd
            .HHHhdhhhhd
            HHHhhdhhhhD
            HHhhdhhhhhD
            HhhhdhhhhdD
            hhHhdhhhhds
            .hHhdhhhdsf
            ..dHhdhdhsf
            ..HhdsSSSs.
            ..Hhd......
            .Hhd.......
            ..Hhd......
            .Hhd.......
            .bBB.......
            ..hd.......'''.split(), (5, 10)),
    },
    'curls': {
        'front': ('''
            ....HHhhhh...
            ..HH*HhHhhhd.
            .H**HhhdhHhhd
            .HHHhHHhdhhhd
            HH*Hhdhhhdhhd
            HHhhdhdhdhhdD
            HhhdfffffdhdD
            hhsfefffefshD
            hhdfifffifdhD
            .hdPfffffPdD.
            ..d.sfffs.d..'''.split(), (6, 10)),
        'side': ('''
            ....HHhhh....
            ..HH*Hhhhhd..
            .H**HhHhhdhd.
            .HHHhhhhHhhd.
            HH*HhdhhhhdH.
            HHhhhhhdhhhh.
            HhHhhhdhhdff.
            hhhhhhdhdfff.
            hhdhhdSsffef.
            .hhdhdssffiff
            ..hddDsfffP..
            ...d..ssff...'''.split(), (7, 11)),
        'back': ('''
            ...HHHhhhd...
            ..HH*HhHhhhd.
            .H**HhhhdHhhd
            .HHHhHhhhhhhd
            HHHhhhhdhHhdD
            HHhhdhHhhhhhD
            HhhHhhhhdhhdD
            hhdhhHhhhdhdD
            .hhhdhhhdhdD.
            ..hdhdhhdhD..
            ....dsSSsd...'''.split(), (6, 10)),
        'quarter': ('''
            ....HHhhhh...
            ..HH*HhHhhhd.
            .H**HhhhdHhhd
            .HHHhHHhhhhhd
            HHHhhhhdhhhdD
            HHhhdhhhdhdhD
            HhhhhhdfffdfD
            hhhhdSffeffe.
            .hhdhdsfiffi.
            ..hddDsPfffP.
            ...d..ssfff..'''.split(), (6, 10)),
        'away': ('''
            ....HHhhhh...
            ..HH*HhHhhhd.
            .H**HhhhdHhhd
            .HHHhHhhhhhhd
            HHHhhhhdhHhdD
            HHhhdhHhhhhhD
            HhhHhhhhdhhds
            hhhhhhdhhhdsf
            .hhdhhhhdhdsf
            ..hdhdhhdhDs.
            ....dsSSSs...'''.split(), (6, 10)),
    },
    'bun': {
        'front': ('''
            ....Hhh....
            ...H*hdd...
            ...HhhdD...
            ...hbBBd...
            ..HH*Hhhd..
            .HH*HHhhhd.
            HHHHhhhhhhD
            HHhhdfdhhhD
            Hhdfffffdhd
            .sfefffefs.
            .sfifffifs.
            ..PfffffP..
            ...sfffs...'''.split(), (5, 12)),
        'side': ('''
            ..Hhh......
            .H*hdd.....
            .HhhdD.....
            ..bBHHHhh..
            ...H**Hhhh.
            ..H**HHhhhh
            .HHHHhhhhhd
            .HHhhhhhdff
            .Hhhhhhdfff
            .dhhdSsffef
            ..ddDssffiff
            .....sfffP.
            .....ssff..'''.split(), (6, 12)),
        'back': ('''
            ....Hhh....
            ...H*Hdd...
            ...HhhdD...
            ....bBB....
            ...HH*hh...
            ..HH*Hhhhd.
            .HH*HHdhhhd
            HHHHhhdhhhD
            HHhhdhhdhhD
            Hhhdhhhhdhd
            shhhdhhdhdS
            .ddhhdhhdD.
            ....ssSs...'''.split(), (5, 12)),
        'quarter': ('''
            ...Hhh.....
            ..H*hdd....
            ..HhhdD....
            ..hbBBhhh..
            ..HH**Hhhh.
            .HH**HHhhhd
            .H*HHHhhhhD
            HHHhhhdfdhd
            Hhhhhdfffdf
            .hhhSffeffe
            ..ddssfiffi
            .....sPfffP
            .....ssfff.'''.split(), (5, 12)),
        'away': ('''
            ...Hhh.....
            ..H*hdd....
            ..HhhdD....
            ...bBB.....
            ..HH*hhhh..
            .HH*HHhhhd.
            .H*HHdhhhhD
            HHHhhdhhhhd
            HHhhdhhdhhD
            Hhhhdhhdhds
            .hdhhhdhdsf
            .dhhdhhdhsf
            ....ssSSSs.'''.split(), (5, 12)),
    },
}


def bare(skin='skin', hair='chestnut', style='tousled'):
    """A face: the skin's ramp, the hair's, and how they wear it."""
    key = dict(rig.face_key(skin, hair), b=C('water', 3), B=C('water', 2))
    return {f: (rows, key, chin) for f, (rows, chin) in HAIR[style].items()}


# --- what they wear on it: a key, and for each facing where it starts on the head's map, and its rows ------------------
# Each is what the book's figure (tools/doll_art.py) and its icon (icons_caps.py) wear, from the front, the side and behind.
QUILL = dict(w=C('plaster', 5), W=C('plaster', 4), v=C('plaster', 2))
BRASS = dict(G=C('gilt', 4), g=C('gilt', 3), n=C('gilt', 2))
SLIT = dict(k=C('jet', 0), e=C('plaster', 2))  # a closed helm's, and the eyes in it


HELMS = {
    'leather_cap': (tones('umber', 2, k=C('cocoa', 1), **QUILL, **BRASS), {
        'front': (-5, -5, '''
            wWWWv..............
            .vWvWv..aab.bbc....
            ...vWWvaaabbbbc....
            ....vWWva+abcbbbc..
            ......vWabbbbbbcc..
            .....kkvkGgkkkkk...
            ...aaaaaagnbbbbbbc.
            ..a+aaaaabbbbbbbbbc
            ..cccddddddddddddcc'''.split()),
        'side': (-6, -5, '''
            ..wWW...............
            .wWvWWv.............
            WWv.vWWWv..aab.bc...
            .....vWWWva+abbbbc..
            .......vWWWabcbbbc..
            .........kkvkkkGkk..
            .....aaaaaaabbgnbb..
            ...a++aaabbbbbbbbbbc
            ...cccddddddddddccc.'''.split()),
        'back': (-1, -5, '''
            ..............vWWWv
            ....aab.bbc..vWvWv.
            ....aabbbbcvWWW....
            ..a+abcbbbvWWv.....
            ..aabbbbbbWWv......
            ..kkkkkkkkkvkk.....
            .aaaabbbbbbbbbc....
            a+aaaabbbbbbbbbc...
            ccddddddddddddcc...'''.split()),
        'quarter': (-5, -5, '''
            .wWWv...............
            wWvWWv..............
            Wv..vWWv.aab.bbc....
            .....vWWva+abbbbc...
            ......vWWvabcbbbc...
            .......kkvkkkGgkk...
            ....aaaaaaabbgnbbb..
            ..a++aaaabbbbbbbbbbc
            ..cccdddddddddddddc.'''.split()),
        'away': (-5, -5, '''
            ....wWWv............
            ...wWvWWv...........
            ..WWv..vWWvaab.bc...
            ........vWWvabbbbc..
            .......a+avWWvbbbc..
            ......kkkkkkvkkkk...
            ....aaaaaabbbbbbbb..
            ..a++aaabbbbbbbbbbbc
            ..cccdddddddddddccc.'''.split())}),
    'iron_helm': (tones('iron', 3, x=C('iron', 1), H=C('rust', 5), h=C('rust', 4), j=C('rust', 3), J=C('rust', 2)), {
        'front': (-3, -4, '''
            ....HHHHh.......
            ..HHHhhhjJ......
            .HHhhjjabbb.....
            HHhjJa++abbcc...
            HhjJa+aabbbbcc..
            hhj.a+aabxxbcc..
            hjJa+aabbbxbbcc.
            hj.a+aabbbbbbcc.
            j.+++++++aabbbcc
            ..cdddddddddddcc
            ...abb......bcc.
            ...abb......bcc.
            ....abb....bcc..
            .....ab....bc...'''.split()),
        'side': (-6, -4, '''
            ......HHHHh........
            ...HHHHhhhjJ.......
            ..HHhhhjjabbb......
            .HHhhjjJa+abbbc....
            HHhhjjJa+aabbbbc...
            hhjjJ.a+abbbbxbbcc.
            hj.j.+++++aaabbbbbc
            j.J..cddddddddddddd
            ......bbbabc.......
            ......ddddabc......
            .....bbbbdabc......
            .....ddddddbbc.....
            ...........abc.....'''.split()),
        'back': (-1, -4, '''
            .....HHhj.....
            ...aHHhjjJb...
            ..aaHhhjjJbc..
            .a+aHhhjjJbbc.
            a+aaHhhjJJbbcc
            a+aaHhhjJbbbcc
            ++aaHhjjJabbbc
            cdddhhhjdddddc
            .abbhhajbbbbc.
            .dddhjdjddddd.
            .abbbjbJbbbcc.
            ..dddddddddd..'''.split()),
        'quarter': (-5, -4, '''
            .....HHHHh........
            ...HHHhhhjJ.......
            ..HHhhjjabbbb.....
            .HHhjjJa++abbbc...
            .HhjjJa+aabbbbcc..
            HhjJ.a+aabbxxbcc..
            hjj.a+aabbbbxbbcc.
            hj.Ja+aabbbbbbbcc.
            j..+++++++aaabbbcc
            ...ccdddddddddddcc
            ....bbabc......bc.
            ....ddabc......bc.
            .....bbabc....bc..
            ......dabb....bc..'''.split()),
        'away': (-2, -4, '''
            ...HHHhj........
            ..HHhhjjJab.....
            .HHhhjjJabbbc...
            .HhhjjJa+abbbc..
            HHhhjJJa+abbbcc.
            HhhjJJa+aabbbcc.
            HhhjjJ+++aabbbcc
            chhjjdddddddddcc
            .hhjjabbbbbbabc.
            .dhjdjdddddddabc
            ..bbjbbbbbbbbabc
            ...ddddddddddd..'''.split())}),
    'crownsguard_helm': (tones('silver', 3, H=C('red', 4), h=C('red', 3), j=C('red', 2), J=C('red', 1), **GOLD), {
        'front': (-3, -9, '''
            ........HHHh....
            ......HHHhhhj...
            .....HHhhhhjjJ..
            .....HhhhjjjjJ..
            .....HhhhjjJ.J..
            .....HhhhjjJ....
            .....ahhhjjb....
            ...a++ahhjabbc..
            ..a++aabhjbbbcc.
            ..a+aabbggbbbcc.
            .a++aabbgnbbbbcc
            .a+aabbbgnbbbbcc
            .a+aabbbgnbbbbcc
            .gGGGGGggggggggn
            ..cddddddddddddc
            ...abb......bcc.
            ...abb......bcc.
            ....abb....bcc..
            .....ab....bc...'''.split()),
        'side': (-9, -9, '''
            .......HHHHh..........
            .....HHHhhhhj.........
            ...HHHhhhhhjjJ........
            ..HHhhhhhjjjjJ........
            .HHhhhhjjJ.hjJ........
            .HhhhjjJ..ahhjb.......
            HHhhjjJ..a+ahjabbb....
            HhhhjJ..a++aagabbbbc..
            HhhjjJ.a++aabgbbbbbbc.
            hhhjJ..a+aabbgbbbbbbcc
            hhjjJ.a++aabbbgbbbbbcc
            hhjJ..gGGGGGgggggggggn
            .hjJ...cdddddddddddddd
            .hj......bbbabc.......
            ..j......ddddabc......
            ........bbbbdabc......
            ........ddddddbbc.....
            ..............abc.....'''.split()),
        'back': (-1, -9, '''
            ....HHHh......
            ...HHhhhjj....
            ..HHhhhhjjJ...
            ..HhhhhjjjJ...
            ..HhhhhjjjJ...
            ..HHhhhjjjJ...
            ..aHhhhjjJbb..
            .a+HhhhjjJbbc.
            a++HhhhjjJbbcc
            a+aHhhhjjJbbcc
            a+aHhhjjjJbbbc
            ++aaHhhjJabbbc
            gGGGHhhjJggggn
            .abbHhjjJbbbc.
            .ddddhhjddddd.
            .abbbbhjbbbcc.
            ..dddddddddd..'''.split()),
        'quarter': (-5, -9, '''
            .....HHHHh........
            ...HHHhhhhj.......
            ..HHhhhhhjjJ......
            .HHhhhhhjjjJ......
            .HhhhhjjJhjJ......
            .HhhhjjJ.hhjJ.....
            HHhhjJ..ahhjjb....
            Hhhhj..a++ahjabb..
            HhhjJ.a++aabgbbbc.
            hhhj..a+aabbgbbbc.
            hhjj.a++aabbbgbbcc
            hhjJ.a+aabbbbgbbcc
            .hj..a+aabbbbgbbcc
            .hj..gGGGGggggggnn
            ....ccdddddddddddc
            ....bbabc......bc.
            ....ddabc......bc.
            .....bbabc....bc..
            ......dabb....bc..'''.split()),
        'away': (-2, -9, '''
            ...HHHh.........
            .HHHhhhjj.......
            HHhhhhhjjJ......
            HhhhhhjjjJ......
            HhhhhhjjjJ......
            HHhhhhjjjJb.....
            .HHhhhjjJabbc...
            .aHhhhjjJabbbc..
            a+HhhhjjJabbbcc.
            a+aHhhjjJabbbbc.
            a+aHhhjjjJabbbcc
            ++aaHhhjJaabbbcc
            gGGGHhhjJgggggnn
            .abbHhjjJbbbbbc.
            .ddddhhjdddddddd
            .abbbbhjbbbbbcc.
            ..ddddddddddd...'''.split())}),
    'dawnwatch_circlet': (dict(BRASS, w=C('plaster', 5), W=C('plaster', 4), V=C('plaster', 3), v=C('plaster', 2), m=C('gilt', 1), **{k: v for k, v in SUN.items() if k in 'yY'}), {
        'front': (-5, -5, '''
            ww..................wW
            wwwW..............WWWV
            ..wwwW..........WWWV..
            .wwVwwW........WWVWWV.
            ...wwVwW......WWVWV...
            ..wwWVWv......vWVWVV..
            ....WWvG..YY..GvVv....
            .....vGGGGYyGGGgv.....
            ......mnnnyynnnm......'''.split()),
        'side': (-8, -5, '''
            ww................
            wwwwW.............
            ..wwwwwW..........
            .wwVVwwwWW........
            ...wwwVVwwW.......
            ..wwwWWWVVWv......
            .....wWWWWVvG...YY
            ........vvvGGGGGYy
            ........mnnnnnnnyy'''.split()),
        'back': (-5, -5, '''
            ww..................wW
            wwwW..............WWWV
            ..wwwW..........WWWV..
            .wwVwwW........WWVWWV.
            ...wwVwW......WWVWV...
            ..wwWVWv......vWVWVV..
            ....WWvG......GvVv....
            .....vGGGGGGGGGgv.....
            ......mnnnnnnnnm......'''.split()),
        'quarter': (-7, -5, '''
            ww...................
            wwwwW.............wW.
            ..wwwwwW.........WWV.
            .wwVVwwwWW......WWV..
            ...wwwVVwwW.....WVWV.
            ..wwwWWWVVWv....WVV..
            .....wWWWWVvGYY.gVv..
            .......vvGGGGYyGGgn..
            ........mnnnnyynnnm..'''.split()),
        'away': (-7, -5, '''
            ww...................
            wwwwW.............wW.
            ..wwwwwW.........WWV.
            .wwVVwwwWW......WWV..
            ...wwwVVwwW.....WVWV.
            ..wwwWWWVVWv....WVV..
            .....wWWWWVvG...gVv..
            .......vvGGGGGGGGgn..
            ........mnnnnnnnnnm..'''.split())}),
    'dragonscale_helm': (tones('pine', 3, A=C('ivory', 4), B=C('ivory', 3), D=C('ivory', 2), E=C('ivory', 1), H=C('hair', 4), h=C('hair', 3), j=C('hair', 1)), {
        'front': (-6, -6, '''
            A........................A
            AA..........+a..........BD
            .AA.......++aabb.......BB.
            .AAB....++aabbabbb....BBD.
            ..ABB..+aabcabbcabbb.BBD..
            ..AABB+abcaabbabcabbBBDD..
            ...ABBBcabbabcabbabBBDD...
            ....DBBBbcabbabbcabBDD....
            .....EDBabbabcabbabDE.....
            ......HHHHHHHHHhhhhj......
            ......jcbcbcbcbcbcbj......
            ......cab.......babd......
            ......dbb.......bacd......
            .......cb.......bcd.......
            ........c.......dd........'''.split()),
        'side': (-13, -6, '''
            A........................
            AA...........++aa........
            .AAA.......++aaabbb......
            ..AABB...++aabcabbcbb....
            ...AABBBBaaabbabbcabbb...
            ....DABBBBBBabcabbabcbbc.
            .....DDBBBBBBbabbcabbabbc
            .......EDDDBBBcabbabcabbc
            ..........EEDBHHHHHhhhhhj
            ...........abbcbcbcbcbcbj
            ...........cabbabb.......
            ...........dcabcab.......
            ............dcbbabb......
            .............ddcbbbc.....
            .................dcc.....'''.split()),
        'back': (-6, -6, '''
            A........................A
            AA..........+a..........BD
            .AA.......++aabb.......BB.
            .AAB....++aabbabbb....BBD.
            ..ABB..+aabcabbcabbb.BBD..
            ..AABB+abcaabbabcabbBBDD..
            ...ABBBcabbabcabbabBBDD...
            ....DBBBbcabbabbcabBDD....
            .....EDBHHHHHHhhhhjDE.....
            ......abcabbcabbcabbd.....
            ......dabbcabbcabbcbd.....
            .......dcabbcabbcabd......
            ........ddcddcddcdd.......'''.split()),
        'quarter': (-9, -6, '''
            A........................
            AA...........++aa.....A..
            .AAA.......++aaabbb...BD.
            ..AABB...++aabcabbcb.BBD.
            ...AABBB+aabbabbcabbbBD..
            ....DABBBBBabcabbabcbbD..
            .....DDBBBBBbabbcabbabbc.
            .......EDDBBBcabbabcabbc.
            .........EEDHHHHHHhhhhhj.
            ..........bcbcbcbcbcbcbcj
            ..........abbabb.....bbc.
            ..........dcabbc.....bcd.
            ...........dcabb.....cd..
            ............ddcbb...bd...'''.split()),
        'away': (-9, -6, '''
            A........................
            AA..........++aa......A..
            .AAA......++aaabbb....BD.
            ..AABB..++aabcabbcb..BBD.
            ...AABBBaaabbabbcabbbBD..
            ....DABBBBBabcabbabcbbD..
            .....DDBBBBBbabbcabbabb..
            .......EDDBBBcabbabcabbc.
            .........EEDHHHHHHhhhhhj.
            .........abcabbcabbcabbc.
            .........dabbcabbcabbcbd.
            ..........dcabbcabbcabd..
            ...........ddcddcddcdd...'''.split())}),
    'wyrm_visor': (tones('pine', 3, R=C('pine', 5), r=C('pine', 4), A=C('ivory', 4), B=C('ivory', 3), D=C('ivory', 2), E=C('ivory', 1), **SLIT), {
        'front': (-4, -4, '''
            AB....aaRrab......BD
            AB...a+aRrbbb.....BD
            AA..a+abRrbbbb...ABD
            .ABaaabcRrbbcbb.ABD.
            ..BBabbbRrbbbbcABD..
            ..DEabcbRrbcbbcBD...
            ...abbbbRrbbbbbc....
            ..a+aaaarraaabbbc...
            ..aabbbbbbbbbbbcc...
            ..bakkkkkkkkkkkkc...
            ..bakkkekkkkekkkc...
            ...bbbbbarbbbbcc....
            ....cccccbcccccc....'''.split()),
        'side': (-1, -4, '''
            AA..............BD
            AB...aRr.......ABD
            AA..a+bRrb....ABD.
            .ABB+abbrrb..ABD..
            ..ABBabbbrrbBBD...
            ..DBBBbbbbrrbD....
            ....DEcbbbbrrc....
            ...abbaaaaaarrbc..
            ...bbcbbbbbbbbrrbc
            ...bcckkkkkkkkbrrc
            ...bcckkkkkekkbbrd
            ...bccbbbbbbbbccd.
            ..bbcd.cccc.......
            ..ccd.............'''.split()),
        'back': (-5, -4, '''
            AA................BD
            AB.....aaRrab.....BD
            AB....a+aRrbbb....BD
            AAB..a+abRrbbb...ABD
            .AABaaabcRrbbcb.ABD.
            ..ABBabbbRrbbbcABD..
            ...DEabcbrrbcbcBD...
            ...a+acbbrrbbcbbc...
            ...aabbbcbrcbbcbc...
            ...aabcbbbbbbcbbc...
            ....abbbcbbcbbcc....
            .....cbbbbbbbbcd....
            ......cc.cc.cc......'''.split()),
        'quarter': (-3, -4, '''
            AB...............BD
            AB....aaRrb......BD
            AA...a+aRrbbb...ABD
            .AB.a+abbRrbbb.ABD.
            .AABaabcbRrbbcABD..
            ..ABBabbbRrbbbBD...
            ..DBBbcbbbRrbcc....
            ...DEaaaaarrabbc...
            ..abbcbbbbbbbbbbc..
            ..bbckkkkkkkkkkkc..
            ..bbckkkkekkekkkc..
            ...bbcbbbbarrbbcc..
            ....ccbccccbbccc...'''.split()),
        'away': (-5, -4, '''
            AA...............BD
            AB....aaRrab.....BD
            AB...a+aRrbbb....BD
            AAB..a+Rrbbbbb..ABD
            .AABaaabRrbbcbbABD.
            ..ABBabbbRrbbbbBD..
            ...DEabcbrrbcbcBD..
            ...a+accbbrrbbcbbr.
            ...aabbcbbbrcbbcbrr
            ...aabcbbbbbbcbbkbd
            ....abbcbbcbbcbbccd
            .....cbbbbbbbbbcd..
            ......cc.cc.cc.....'''.split())}),
    'greymaw_hood': (tones('stone', 3, k=INK, P=C('petal', 1), w=C('plaster', 4), W=C('plaster', 3), t=C('plaster', 5)), {
        'front': (-1, -2, '''
            ..a........b..
            .aab......bbc.
            .aPab.ab.bPbc.
            .aabaabbbbbbc.
            .aa+kkabkkbbc.
            aa+aaakkbbbbcc
            aa+awwkkWWbbcc
            aaabtdttdtbbcc
            aab........bcc
            aab........bcc
            .ab........cc.
            ..ab......cc..'''.split()),
        'side': (-2, -2, '''
            ....ab.........
            ....aab........
            ...aaPbab......
            ..aaaabbbbb....
            .aa+aaabbbbb...
            .a++aabbbkkbb..
            aaa+abbbbbbwwkk
            aaabbbbbbbwwWk.
            aabbbbbb.......
            aabbbbb........
            .aabbbcc.......
            ..abbccc.......'''.split()),
        'back': (-1, -2, '''
            ..a.......b..
            .aab.....bbc.
            .aaababbbbbc.
            .aabaabbbbbc.
            .aaa+accbbcc.
            aaa+abcdbbbcc
            aabbbbcdbbccc
            aabbbbccbbccc
            aabbabccbcbcc
            abbbabbbbcbcc
            .abb.b.bb.cc.
            ..b..b....c..'''.split()),
        'quarter': (-2, -2, '''
            ....ab.....b...
            ...aab....bbc..
            ...aPab.abPbc..
            ..aa+aabbbbbc..
            ..a++aabkkbkkc.
            .aa+aaabbbbbbc.
            .aa+aabbbwwkkWc
            .aaaabbbtdtkktc
            .aabbb........c
            .aabb.........c
            ..aabb.......cc
            ...abbc.....cc.'''.split()),
        'away': (-1, -2, '''
            .a......ab...
            .aab....aabc.
            .aaababbbPbc.
            .aabaabbbbbc.
            .aa+accbbbbc.
            aaa+acdbbbbcc
            aabbbbcdbbbcc
            aabbbbccbbbbc
            aabbabccbcbb.
            abbbabbbbcbb.
            .abb.b.bbbc..
            ..b..b....c..'''.split())}),
    'oilskin_hood': (tones('woad', 2, s=C('plaster', 3), **BRASS), {
        'front': (-2, -3, '''
            a...............
            aab..aabb.......
            .aabaa+bbb......
            ..cbaa+abbbc....
            ...aa+aabbbcc...
            ...a+aabbbbbcc..
            ..a+aaabbbbbbc..
            ..a+assGgssbbcc.
            ..aabs....sbbcc.
            ..abs......sbcc.
            ..abs......sbcc.
            ..abbs....sbbcc.
            .aabbbssssbbccc.
            .aabcccccccbbcc.
            .bbc........ccd.'''.split()),
        'side': (-4, -3, '''
            a.................
            aab....aab........
            .aabbba+abbbb.....
            ..cbbba+abbbbbb...
            ....caa+abbbbbbGg.
            ....aa+abbbbbbsggn
            ....aa+abbbsssabc.
            ...aa++abbsaac....
            ...aa+abbbsac.....
            ...aaaabbsac......
            ...aaabbbsaac.....
            ...aabbbbcsaac....
            ..aabbbbc.cssaac..
            ..aabbbbc...cccc..
            ..bbbccd..........'''.split()),
        'back': (-3, -3, '''
            .............ab..
            .......ab.abbbc..
            .....aa+bbbbbc...
            ....aa+abbbbc....
            ...aa+aacbbc.....
            ..aa+aabcbbcc....
            ..aa+aabcbbbcc...
            .aa+aabbcbbbcc...
            .aaaabbbbcbbccc..
            .aabbbcbbcbcbcc..
            .aabbbcbbbbcbccc.
            aaabbbcbbbbcbbcc.
            aabbbccbbbbccbccc
            aabbcc.cccccd.ccd
            .bcc...........dd'''.split()),
        'quarter': (-3, -3, '''
            a................
            aab...aabb.......
            .aabba+bbbb......
            ..cbba+abbbbc....
            ....aa+abbbbbc...
            ...aa+abbbbbbcc..
            ...a+aabbbbbbbc..
            ...a+aabbssGgsbc.
            ...aaabbs....sbc.
            ..aaabbs......sc.
            ..aaabbs......sc.
            ..aaabbbs....sbc.
            ..aabbbbbsssssbcc
            .aaabbbccccccccc.
            .bbbcc......cd...'''.split()),
        'away': (-4, -3, '''
            a................
            aab....aabb......
            .aabbaa+bbbb.....
            ..cbba+abbbbc....
            ....aa+abcbbbc...
            ...aa+abbcbbbcc..
            ...aa+abbcbbbbc..
            ..aa+aabbcbbbbcc.
            ..aaaabbcbbbbbsc.
            ..aaabbbcbbcbbsc.
            ..aaabbbcbbcbbsc.
            .aaabbbbcbbbcbbsc
            .aabbbbccbbbcbbcc
            .aabbbc.cccccd.cd
            ..bccd...........'''.split())}),
    'blackiron_helm': (tones('blackiron', 2, f=C('rust', 4), F=C('rust', 5), h=C('rust', 3), i=C('rust', 2), j=C('rust', 1), Y=(C('flame', 3), C('flame', 3)), O=(C('flame', 1), C('flame', 1)), o=(C('flame', 0), C('flame', 0)), **SLIT), {
        'front': (-4, -4, '''
            YO................YO
            Oo....aabbbb......Oo
            oh...a+a+bbbb.....oi
            hh..a+aa+bbbcc....hi
            .hiaa+ab+bbbbcc.hhi.
            ..hhiaab+bbbbbchhh..
            ..iijaab+bbbbbciij..
            ...aaabb+bbbbbbcc...
            ..Fffjffhffjffhihj..
            ..aaabbbbbbbbbbbcc..
            ..akkkkkkkkkkkkkkc..
            ..akkkkekkkkekkkkc..
            ...aabbb+bbbbbbcc...
            ....aabb+bbbbcc.....
            ......bb+bbcc.......'''.split()),
        'side': (-1, -4, '''
            YO..............OY
            Oo...abb.......oO.
            ohh.a+abbb....hho.
            .ohi+abbbbcc.hhi..
            ..hhiabbbbbchii...
            ...hhabbbbbbcj....
            ....ijbbbbbbbcc...
            ...aabbbbbbbbbcc..
            ...Fffhffjffhffij.
            ...abbbaaabbbbbcc.
            ...abbbkkkkkkkkkc.
            ...abbbkkkkekkkkc.
            ...abbaabbbbbbbcc.
            ....bcddabbbccc...
            .........bbcc.....'''.split()),
        'back': (-6, -4, '''
            .Y................Y.
            YO................YO
            Oo......aabb......Oo
            oh.....a+a+b......oi
            hhi...a+aa+bc....hhi
            .hhhiaa+ab+bcchhhii.
            ..hhhhiaab+bbchhij..
            ...iiijaab+bbcijj...
            .....aaabb+bbbc.....
            ....Fffjffhjfhhj....
            ....aaabbbbbbbcc....
            ....aabbbbcbbbcc....
            .....abbbbbbbcc.....
            ......cccccccd......'''.split()),
        'quarter': (-3, -4, '''
            YO...............YO
            Oo.....aabbb.....Oo
            oh....a+ab+bb...ohi
            hhi..a+aab+bbc..hi.
            .hhiaa+abb+bbcchhi.
            ..hhiaaabb+bbbchi..
            ...iijabbb+bbbcij..
            ...aaabbbb+bbbbcc..
            ..Fffhffjffhffjffj.
            ..aabbbbbbbbbbbbc..
            ..abbkkkkkkkkkkkc..
            ..abbkkkkekkekkkc..
            ...abbaabb+bbbbcc..
            ....bbcaab+bbbcc...
            .......bbb+bcc.....'''.split()),
        'away': (-5, -4, '''
            .Y...............Y.
            YO..............YO.
            Oo.....aabb.....Oo.
            oh....a+abbb....oi.
            hhi..a+a+bbbc..hhi.
            .hhhiaa+abbbcchhi..
            ..hhhiaa+abbbbhij..
            ...iijaa+abbbcjj...
            ....aaab+bbbbbc....
            ...Fffjffhjfhhjjj..
            ...aaabbbbbbbbbbkc.
            ...aabbbcbbbbbbbkc.
            ....abbbbbbbbbbcc..
            .....cccccccccd....'''.split())}),
    'warden_helm': (tones('slate', 3, T=C('tide', 5), t=C('tide', 4), u=C('tide', 3), U=C('tide', 2), p=C('mist', 4), P=C('tide', 4), **SLIT), {
        'front': (-4, -4, '''
            ....TTTTttu.....
            ..TTTtttuuuU....
            .TTttuuaabbbb...
            TTtuUa++abbbbcc.
            TtuUa++aabbbbbc.
            tu.a+aabbbbbbbbc
            u.++++++appabbbc
            ..cdddddpPPudddd
            ...aakkkkPukkkkc
            ...a+kkkkkkkkkkc
            ...aakkekkkkekkc
            ...aaabbbkkbbbbc
            ....aabbbkkbbbbc
            ....ccabbkkbbbcd
            ......cbbkkbbcd.'''.split()),
        'side': (-5, -4, '''
            ......TTTt..........
            ...TTTTttuU.........
            ..TTtttuabbb........
            .TTttuuU+abbbc......
            TTttuuUa+abbbbc.....
            ttuuU.a+abbbbbbcc...
            tu.u.++++aaabppabbc.
            u.U..cddddddddpPuddd
            ......bbabbbbkkPkk..
            ......ddabkkkkkkkk..
            .....bbbabkkkkkekk..
            .....ddddabbbbbbkb..
            ......bbdabbbbbckb..
            ......dddabbbbcckc..
            ..........bbbcdkd...'''.split()),
        'back': (-1, -4, '''
            .....TTtu.....
            ...aTTtuuUb...
            ..aaTttuuUbc..
            .a+aTttuuUbbc.
            a+aaTttuUUbbcc
            a+aaTttuUbbbcc
            ++aaTtuuUabbbc
            cdddtttudddddc
            .abbttaubbbbc.
            .dddtududdddd.
            .abbbubUbbbcc.
            ..dddddddddd..'''.split()),
        'quarter': (-4, -4, '''
            .....TTTTtu......
            ...TTTtttuuU.....
            ..TTttuuaabbbb...
            .TTtuuUa++abbbc..
            TTttuUa++aabbbcc.
            ttuU.a+aabbbbbbc.
            tu.u++++++appabcc
            u...cdddddddpPPudd
            ....bbakkkkkkPukc
            ....ddakkkkkkkkkc
            ....bbakkkekkekkc
            ....ddaabbbkkbbbc
            .....bbaabbkkbbbc
            .....ddcabbkkbbcd
            .......cbbbkkbcd.'''.split()),
        'away': (-2, -4, '''
            ...TTTtu........
            ..TTttuuUab.....
            .TTttuuUabbbc...
            .TttuuUa+abbbc..
            TTttuUUa+abbbcc.
            TttuUUa+aabbbcc.
            TttuuU+++aabbbcc
            cttuudddddddddcc
            .ttuuabbbbbbakk.
            .dtududddddddakk
            ..bbubbbbbbbbabk
            ...ddddddddddd..'''.split())}),
    'frost_hood': (dict(zip('54321', (C('frostfur', t) for t in (5, 4, 3, 2, 1))), l=C('blue', 1), L=C('blue', 2), i=C('ice', 3), I=C('ice', 5)), {
        'front': (-3, -3, '''
            ......5544.......
            ....55554444.....
            ..55555544444....
            .5555555444444...
            555.55555444443..
            44.5555455444443.
            I..5554554544433.
            i..555lllLLL4433.
            i..55l......L443.
            ...55l......L443.
            ...55l......L432.
            ...555l....L4432.
            ...5554LLLL44332.
            ...4555545444332.
            ....45455444433..
            .....4.4.45.43...'''.split()),
        'side': (-5, -3, '''
            .......554........
            .....5555444......
            ...5555544444.....
            .5555555444443....
            555.55554444443...
            54..555444444443..
            44..5555444444433.
            I..555544444554435
            i..55554445555554.
            i..5555444lL......
            ...5554454lL......
            ...5545543lLL.....
            ...5545434455L....
            ...55454344355L...
            ....544543435555..
            .....544.43.44....'''.split()),
        'back': (-1, -3, '''
            .......554.......
            ......554444.....
            ....555544444....
            ...5555544444433.
            ..55555444443.343
            .55555444444433.3
            .5555445444433..I
            55555455444433..i
            55554454434433..i
            5545444544443....
            5545544544343....
            55455444443433...
            .54454443434332..
            .544544344343.2..
            ..54.45.4443.....'''.split()),
        'quarter': (-4, -3, '''
            .......5544.......
            .....55554444.....
            ...555555444444...
            .5555555544444443.
            555.55555544444443
            54..5555545444443.
            44.55555554444443.
            I..55554555444433.
            i..5555455lllLL443
            i..555545l.....L43
            ...555455l.....L43
            ...555554l.....L43
            ...555545l...LL443
            ...55545544LLL443.
            ....4555455444433.
            .....45.44.4543...'''.split()),
        'away': (-5, -3, '''
            .......5544......
            .....55554444....
            ...5555554444....
            .55555554444443..
            555.5555444444433
            54..555544444443.
            44..5555444544443
            I..55554444444433
            i..5555445444443L
            i..5554544444443L
            ...5554544454443L
            ...5545444544434L
            ...54555444543443
            ...5445444443433.
            ....4454434443.3.
            .....45.4443.....'''.split())}),
    # cut from the night, stiffened with nothing at all: its tip has fallen over
    'starweave_hat': (tones('midnight', 2, L=C('lilac', 2), l=C('lilac', 1), **STARS), {
        'front': (-4, -9, '''
            .........aabb......
            .......a+aabbcc....
            ......a+aabbcc.c...
            ......aaabbc...bc..
            .....a+aabbbc..cc..
            .....a+aaGbbc..G...
            .....+aaabbbcc.....
            ....a+aabbbbbc.....
            ....a+aabbbbbcc....
            ....nggggGgggnn....
            ..aaaabbbbbbbbbcc..
            aa++aaaabbbbbbbbbcc
            .cccdddddddddddddc.'''.split()),
        'side': (-6, -9, '''
            ......aabb..........
            ....a+aabbcc........
            ...a+aaabbbcc.......
            ..aab.caabbbc.......
            ..bc..aaabbbcc......
            ..G...a+aaGbbc......
            .....a+aabbbbbc.....
            .....a+aabbbbbcc....
            ....a+aaabbbbbbc....
            ....nggggggggGgnn...
            ..aaaabbbbbbbbbbccc.
            aa++aaaabbbbbbbbbbcc
            .cccdddddddddddddcc.'''.split()),
        'back': (-4, -9, '''
            .......aabb........
            .....a+aabbcc......
            ....a+aabcbbc......
            ...aab.caabbbc.....
            ...bc.caaabbbc.....
            ...Gc.a+aabbbbc....
            .....a+aabbGbbc....
            .....a+aabbbbbcc...
            ....a+aaabbbbbbc...
            ....nggggggggggnn..
            ..aaaabbbbbbbbbbcc.
            aa++aaaabbbbbbbbbcc
            .cccdddddddddddddc.'''.split()),
        'quarter': (-5, -9, '''
            .......aabb.........
            .....a+aabbcc.......
            ....a+aaabbbcc......
            ...aab.caabbbc......
            ...bc..aaabbbcc.....
            ...G...a+aabGbc.....
            ......a+aabbbbbc....
            ......a+aabbbbbcc...
            .....a+aaabbbbbbc...
            .....nggggggGgggn...
            ...aaabbbbbbbbbbbcc.
            .aa++aaabbbbbbbbbbcc
            ..cccddddddddddddcc.'''.split()),
        'away': (-5, -9, '''
            ......aabb..........
            ....a+aabbcc........
            ...a+aaabbbcc.......
            ..aab.caabbbc.......
            ..bc..caabbbcc......
            ..G...a+aabbbbc.....
            .....a+aabGbbbbc....
            .....a+aabbbbbcc....
            ....a+aaabbbbbbc....
            ....ngggggggggggn...
            ..aaaabbbbbbbbbbccc.
            aa++aaaabbbbbbbbbbcc
            .cccdddddddddddddcc.'''.split())}),
    **hero_wilds.HELMS,
    'brakemans_cap': (dict(R, o=C('red', 4), k=C('blackiron', 1), K=C('blackiron', 3), l=C('blackiron', 2), **BRASS), {
        'front': (-1, -4, '''
            ...oRRRrrr.....
            oRRRGGgrrrrrx..
            RRRGGGGgrrrrrxx
            Rrrgxgxnrrrrxxx
            GGGGGGGggggggn.
            kkkkkkkkkkkkkk.
            KKKKKKlllllllkk
            llllllllllllllk
            .kkkkkkkkkkkk..'''.split()),
        'side': (-1, -4, '''
            ..oRRRRrr..........
            RRRRRrrrrGgr.......
            rrrrrrrrgxgxnrrx...
            rrrrrrrrrggnrrxx...
            GGGGGGGGgggggggn...
            kkkkkkkkkkkkkkkk...
            ...........KKKKlll.
            ............llllllk
            .............kkkkk.'''.split()),
        'back': (-2, -4, '''
            ....oRRRRrr....
            .oRRRRRrrrrrrr.
            oRRRRrrrrrrrrrx
            RRrrrrrrrrrrrxx
            .GGGGGGGggggggn
            .kkkkkkkkkkkkkk'''.split()),
        'quarter': (-1, -4, '''
            ...oRRRRrr.......
            oRRRRRrGGgrrr....
            RRRRrrGGGGgrrxx..
            Rrrrrrgxgxnrrxx..
            GGGGGGGGggggggn..
            kkkkkkkkkkkkkkk..
            ....KKKKKKlllllk.
            .....lllllllllllk
            ......kkkkkkkkkk.'''.split()),
        'away': (-2, -4, '''
            ....oRRRRrr......
            .oRRRRRrrrrrrr...
            oRRRRrrrrrrrrrx..
            RRrrrrrrrrrrrrxx.
            .GGGGGGGggggggnn.
            .kkkkkkkkkkkkkkKl
            ...............lk'''.split())}),
    'rolfs_nightcap': (tones('shroud', 3, k=INK, w=C('lilac', 4), W=C('lilac', 3), v=C('lilac', 2)), {
        'front': (-3, -4, '''
            ...aa+aabbb....
            ..a++aabbbbb...
            .a++abbcbbbbb..
            .a+abbkacbcbcc.
            aaabbkkabbbbcc.
            aabbkkaabbbbcc.
            cbcbkkaabcbccc.
            abb.wwwwwWwWWWv
            .bc.wWwWvWvWvWv'''.split()),
        'side': (-6, -4, '''
            ....a+aaabbb.....
            ..aa+aabbbbbb....
            .a++abcabbbbbb...
            .a+ab.aacbcbcbc..
            aaab..aabbbbbcc..
            aabb.aabbbbbbbcc.
            cbcb.aacbcbcbccc.
            abb.wwwwwwwWwWWWv
            .bc.wWwWwWwvWvWv.'''.split()),
        'back': (-2, -4, '''
            ......aaabb....
            ....aa+aabbb...
            ...a++aabbbbb..
            ..a++aabbbbcbb.
            ..a+acbcbcbcbb.
            .aaabbbbbbbcbbc
            .aacbcbcbcbcbcb
            wwwwwWwWwWwWbbc
            wWwWwWWvWvWvcb.'''.split()),
        'quarter': (-4, -4, '''
            ....a+aabbb.....
            ..aa+aabbbbbb...
            .a++abbcbbbbbb..
            .a+abkaacbcbcbc.
            aaabkkaabbbbbcc.
            aabbk.aabbbbbbcc
            cbcb.aabcbcbcccc
            abb.wwwwwwwWwWWWv
            .bc.wWwWwWvWvWvWv'''.split()),
        'away': (-4, -4, '''
            ....a+aabbb.....
            ..aa+aabbbbbb...
            .a++abbbbbbbbb..
            .a+abaacbcbcbbc.
            aaabaabbbbbbbcc.
            aabb.aabbbbbbbcc
            cbcb.acbcbcbcbcc
            abb.wwwwwWwWwWWWv
            .bc.wWwWwWWvWvWvv'''.split())}),
    # the huntsman's who had been bowing: it went in before and came out behind, and stayed. Aslant, or its two ends are ears
    'airy_hat': (dict(R, a=C('moss', 4), b=C('moss', 3), c=C('moss', 2), d=C('moss', 1), k=INK, t=C('timber', 5), w=C('plaster', 5), W=C('plaster', 3), H=C('silver', 5), h=C('iron', 3), i=C('iron', 2)), {
        'front': (-3, -5, '''
            ......aabbc......
            .....aabbbcc.....
            .....abbRbcc.....
            .....abbtkcc.....
            .....abwkwcc.....
            .....RRRRRrr.....
            ..aaabbbbbbbccc..
            aabbbbbbbbbbbcccd
            .ddccccccccccddd.'''.split()),
        'side': (-6, -6, '''
            ...................RR..
            ........aabbc.....RR...
            .......aabbbcc...tttttt
            .......abbbbkttttt.ww..
            ...i...abbbbcc......ww.
            .iHhtttkbbbbcc.........
            Hhh....RRRRRrr.........
            .h..aaabbbbbbbccc......
            ..aabbbbbbbbbbbbcccc...
            ...ddcccccccccccddd....'''.split()),
        'back': (-3, -5, '''
            ......aabbc......
            .....aabbbcc.....
            .....abbhbcc.....
            .....abkHikc.....
            .....abbhbcc.....
            .....RRRRRrr.....
            ..aaabbbbbbbccc..
            aabbbbbbbbbbbcccd
            .ddccccccccccddd.'''.split()),
        'quarter': (-5, -6, '''
            .................RR.
            .......aabbc....RR..
            ......aabbbcc.tttttt
            ......abbbbkttt.ww..
            ..i...abbbbcc....ww.
            iHhtttkbbbbcc.......
            Hh....RRRRRrr.......
            .h.aaabbbbbbbccc....
            .aabbbbbbbbbbbbcccd.
            ..ddcccccccccccddd..'''.split()),
        'away': (-5, -6, '''
            .................RR.
            .......aabbc....RR..
            ......aabbbcc.tttttt
            ......abbbbkttt.ww..
            ..i...abbbbcc....ww.
            iHhtttkbbbbcc.......
            Hh....RRRRRrr.......
            .h.aaabbbbbbbccc....
            .aabbbbbbbbbbbbcccd.
            ..ddcccccccccccddd..'''.split())}),
    # the village's: a hoop of brass, and on it a wax seal, a bit of Vex's green glass, Bram's blue button; its hair shows through
    'village_crown': (dict(BRASS, y=C('gilt', 5), m=C('gilt', 1), R=C('red', 4), r=C('red', 2), V=C('leaf', 5), v=C('leaf', 3), B=C('water', 4), b=C('water', 2), s=C('iron', 5), t=C('iron', 3)), {
        'front': (0, -3, '''
            s....y....g
            tG..yGg..gn
            yG..GRg..gn
            yVGgGrgGBgn
            nvnnnnnnbnm
            yGGGGggggnm'''.split()),
        'side': (-1, -3, '''
            .y...s....y.
            .Gn..t...yGg
            .Gg..Gg..GRg
            yGggGBggGGrn
            nnnnnbnnnnnm
            .GGGGgggggn.'''.split()),
        'back': (0, -3, '''
            y....y....s
            Gn..yGg..gt
            Gg..Ggn..gn
            yGGgGGggggn
            nnnnnnnnnnm
            .GGGGggggn.'''.split()),
        'quarter': (0, -3, '''
            .s....y...g
            .tG..yGg..n
            .yG..GRg.gn
            yGVGgGrgGBn
            nnvnnnnnnbm
            yGGGGGggggm'''.split()),
        'away': (0, -3, '''
            y...y.....s
            Gn.yGg...gt
            Gg.Ggn...gn
            yGgGGgggggn
            nnnnnnnnnnm
            .GGGGgggggn'''.split())}),
}


def helm(name):
    """The helm over the head they have, so that what hair shows below it is theirs."""
    key, maps = HELMS[name]

    def draw(p):
        dx, dy, rows = maps[p['facing']]
        x, y = p['chin'][0] - 5 + dx, p['chin'][1] - 9 + dy
        if name in ('starweave_hat', 'crownsguard_helm') and (y < 2 or (p['action'] == 'death' and p['frame'] > 1)):  # soft, it gives: its cell ends there
            rows, y = rows[:1] + rows[4:] if name == 'crownsguard_helm' else rows[:4] + rows[7:], y + 3
        if p['lie']:  # so do a plume's end and a horn's tip
            lost = {'crownsguard_helm': 2, 'dragonscale_helm': 5}.get(name, 0)
            rows = ['.' * lost + r[lost:] for r in rows]
        k = dict(key, e=key['k']) if p['shut'] and 'e' in key else key

        def over(c, *_):
            wide = [len(row.strip('.')) > 8 and name not in ('village_crown', 'dawnwatch_circlet') for row in rows]  # a crown has no top
            if any(wide):
                c.c[:max(y + wide.index(True), p['chin'][1] - 8)] = -1
            for j, row in enumerate(rows):  # where it goes round the head, no hair outside it
                if wide[j]:
                    c.c[y + j, :x + len(row) - len(row.lstrip('.'))] = -1
                    if p['facing'] != 'side' or y + j < p['chin'][1] - 4:  # in profile, the face is there
                        c.c[y + j, x + len(row.rstrip('.')):] = -1
            c.map(x, y, rows, k)
            if name == 'rolfs_nightcap':  # its bobble swings
                c.map(p['chin'][0] - 6 + {'front': -4, 'side': -6, 'back': 11, 'quarter': -5, 'away': -5}[p['facing']] + wave(p)(2, 1), p['chin'][1] - 4, ['.www.', 'wwwWv', 'wwWWv', '.Wvv.'], k)
        return over
    return draw


def body(name, clothes, extra):
    sheet = arms.layer(lambda f, i: rig.body(f, i, clothes, extra=extra))
    if name == 'night':  # where the ways between have no blow to strike
        sheet[3][10:12] = stretched(clothes, (6, 2)), stretched(clothes, (5, 11))
    grid(os.path.join(HERE, 'body_' + name), sheet, WORN)


def stretched(clothes, hands):
    """Waking, from the front: their arms up from their sides to `hands`, (out, up) from the shoulders, on their toes."""
    c = rig.body('front', 0, clothes)
    p = rig.pose('front', 0)
    yy, xx = np.mgrid[0:rig.CELL, 0:rig.CELL]
    c.c[(np.abs(xx - 23.5) > 5) & (yy < p['hip'] + 1) | (np.abs(xx - 23.5) > 6) & (yy < p['hip'] + 4)] = -1  # their arms as they hang
    for side in (-1, 1):
        shoulder = (23.5 + side * 4, p['top'] + 2)
        hand = (shoulder[0] + side * hands[0], shoulder[1] - hands[1])
        elbow = ((shoulder[0] + hand[0]) / 2 + side * 1.6, (shoulder[1] + hand[1]) / 2 + .6)
        lay(c, lambda n: (n.fill(rig.limb([shoulder, elbow, hand], 3), 'plaster', 4 if side < 0 else 3), n.fill(rig.limb([hand, hand], 3), 'skin', 3)))
    return c


def blown(p, rows):
    """Their hair as they run, seen from their side or half from it: its ends fly back a pixel, all but as a foot lands."""
    if p['facing'] not in rig.ASIDE or not (p['action'] == 'walk' and p['frame'] % 3 or p['astride'] and p['frame'] > 3):
        return rows
    long = lambda r: r.replace('.' + r.lstrip('.')[0], r.lstrip('.')[0] * 2, 1)
    return [long(r) if j >= len(rows) - 2 - p['frame'] % 3 and r[0] == '.' else r for j, r in enumerate(rows)]


def head(name, worn=None):
    """A sheet for each cut of their hair; under a hood nobody can tell, and the first does for all."""
    def draw(maps, f, i):
        p = rig.pose(f, i)
        rows, key, chin = maps[p['facing']]
        cel = rig.seat(p, blown(p, rows), key, chin, over=worn(p) if worn else None)
        cel.glow[:] = -1  # the map asks a figure's own sheet what shines of it, and theirs is put together in the game
        return cel
    first = None
    for style in HAIR:
        sheet = arms.layer(lambda f, i: draw(bare(style=style), f, i))
        drawn = [cel.c.tobytes() + cel.a.tobytes() for row in sheet for cel in row]
        if drawn != first:
            grid(os.path.join(HERE, 'head_' + name + ('_' + style if first else '')), sheet, WORN)
        first = first or drawn


def hung(p):
    """Where the lantern's ring goes: at the belt, on the side of the free hand. None once they are down, or head over heels."""
    if (p['action'] == 'death' and p['frame']) or p['action'] == 'roll':
        return None
    swing, late = dragged(p)
    return [{'front': 30, 'side': 30 + swing, 'back': 16, 'quarter': 30 + swing, 'away': 17 + swing}[p['facing']] + p['lean'], p['hip'] - 2 + late]


OWN = ('red', 2)  # as one's own cloak is drawn
# what hangs from their shoulders already, and is no cloth: one's own is not worn over it
OVER_ENOUGH = ('royal_mantle', 'royal_gown', 'greenwood_cloak', 'nightjar_leathers', 'fenlight_robe', 'emberforged_plate')


def own_cloak():
    """The cloak they made themselves, for an outfit that has none: behind them as they face us, and over the rest of the time, but
    for the arm before it, the bag and the scarf."""
    cloth = cloak(*OWN, cape=True)
    sleeve = look('timber', 2, sleeve=('timber', 2))

    def draw(f, i):
        p = rig.pose(f, i)
        c = Cel(rig.CELL, rig.CELL)
        facing = p['facing']
        cloth(c, p, 'under' if facing in ('front', 'quarter') else 'hip')
        if facing in ('back', 'away'):
            collar(c, p, 'over')
            satchel(c, p, 'hip')
        c.softly()
        if facing == 'side':
            arm = Cel(rig.CELL, rig.CELL)
            rig.arm(arm, p, 'm', sleeve, 'skin')
            c.c = np.where(grow(arm.a), -1, c.c)
        return rig.down(c, p)
    return arms.layer(draw)


# what one may have sewn on it (the country's devices, Realm), in thread, between the shoulders
EMBLEMS = {
    'letter': ['yYYYy', 'YyYyY', 'YYyYY', 'yyyyy'],
    'crown': ['Y.Y.Y', 'YYYYY', 'yYyYy', 'yyyyy'],
    'flame': ['..Y..', '.YY..', '.YYYy', 'YY.Yy', '.Yyy.'],
    'tower': ['Y.Y.y', 'YYYyy', '.YYy.', '.YYy.', 'YYYyy'],
    'feather': ['...YY', '..YYy', '.YYy.', '.yy..', 'y....'],
}


def emblem(name):
    thread = {'Y': C('amber', 4), 'y': C('amber', 2)}

    def draw(f, i):
        p = rig.pose(f, i)
        c = Cel(rig.CELL, rig.CELL)
        if p['facing'] in ('back', 'away'):
            c.map(21 + p['lean'] - (p['facing'] == 'away'), p['top'] + 5, EMBLEMS[name], thread)
        return rig.down(c, p)
    return arms.layer(draw)


def worn_cloaks():
    """What each sheet's cloak is drawn in, by its exact tones, and which tone of one's own cloth goes there (0 to 4), or of the
    other one it is lined and hemmed with (10 to 14)."""
    hx = lambda ramp, t: '#%02x%02x%02x' % tuple(WORN[C(ramp, t)])
    out = {}
    for name, cut in [('cloak', (*OWN, OWN[0]))] + [('body_' + n, getattr(extra, 'cut', None)) for n, (_, extra) in wardrobe().items()]:
        if cut:
            ramp, tone, lining = cut
            out[name] = {hx(ramp + '_cloak', t): int(np.clip(t - tone + 2, 0, 4)) for t in range(SIZE[RAMP[ramp]])}
            out[name].update({hx(n + '_hem', t): 13 if t and t >= tone - 1 and n == ramp else 10 + (n != ramp and t > 0) for n in dict.fromkeys((ramp, lining)) for t in range(SIZE[RAMP[n]])})
    return out


def facts():
    """hero.json: how the layers are put together, and what may be dyed."""
    hexes = lambda *names: {n: ['#' + h for h in PAINTBOX[n]] for n in names}
    # the red of their scarf and of their cloak, and the country's other cloths for it, as `worn` tones them
    cloths = {'red': [('red', t) for t in range(5)], **DYES}
    order = {'front': ['cloak', 'body', 'head', 'beard', 'hand', 'weapon', 'shield'], 'side': ['shield', 'body', 'cloak', 'head', 'beard', 'hand', 'weapon'],
             'back': ['shield', 'body', 'cloak', 'emblem', 'weapon', 'head', 'hand'], 'quarter': ['shield', 'cloak', 'body', 'head', 'beard', 'hand', 'weapon']}
    order.update(away=order['back'])
    every = lambda f, told: [told(rig.pose(f, i)) if rig.drawn(f, i) else None for i in range(rig.COLUMNS)]
    out = {
        'cell': rig.CELL, 'ground': rig.GROUND, 'facings': list(rig.EIGHT), 'table': rig.TABLE,
        'drawn': {f: [i for i in range(rig.COLUMNS) if rig.drawn(f, i)] for f in rig.EIGHT},  # which of a row's cells are
        'order': order,
        'weapon_first': {k: {f: arms.behind(k, f) for f in rig.EIGHT} for k in arms.BLOWS},
        'blow': arms.BLOWS,
        # in whose own blows the shield is put away: a staff takes both hands (a bow's sheet has none there)
        'both_hands': {k: [i for i in range(rig.COLUMNS) if rig.pose('front', i)['action'] == 'staff'] for k in ('staff', 'scythe')},
        'lantern': {f: every(f, hung) for f in rig.EIGHT},
        'lantern_first': ['side', 'quarter'],
        'pail': {f: every(f, pail.held) for f in rig.EIGHT},
        'swap': {'skin': hexes('skin', 'tan', 'umber', 'cocoa'), 'hair': hexes('chestnut', 'hair', 'jet', 'straw', 'silver'),
                 'cloth': {n: ['#%02x%02x%02x' % tuple(WORN[C(*stuff)]) for stuff in tones] for n, tones in cloths.items()},
                 'gloves': hexes('skin'), 'boots': hexes('boot'), 'metal': hexes('stone')},
        # one's own cloak: what a sheet's own one turns to (`worn_cloaks`), and the outfits it isn't worn over
        'capes': worn_cloaks(), 'over_enough': list(OVER_ENOUGH),
        'bodies': ['body_' + n for n in wardrobe()],
        # what each one's sleeve is, dark to light, for a picture that has their arm in it from close by (reaping.py)
        'sleeves': {'body_' + n: ['#' + PAINTBOX[ramp][max(0, min(SIZE[RAMP[ramp]] - 1, tone + k))] for k in range(-2, 3)] for n, (clothes, _) in wardrobe().items() for ramp, tone in [clothes.get('sleeve', clothes['top'])]},
        'heads': ['head_bare'] + ['head_' + n for n in HELMS],
        'hair': [''] + ['_' + n for n in HAIR if n != 'tousled'],
        'weapons': ['weapon_' + n for n in arms.BLOWS],
        'shields': ['shield_' + n for n in arms.SHIELDS],
    }
    with open(os.path.join(HERE, 'hero.json'), 'w') as f:
        f.write('{\n' + ',\n'.join('  %s: %s' % (json.dumps(k), json.dumps(v)) for k, v in out.items()) + '\n}\n')


if __name__ == '__main__':
    for name, (clothes, extra) in wardrobe().items():
        body(name, clothes, extra)
    head('bare')
    for name in HELMS:
        head(name, helm(name))
    grid(os.path.join(HERE, 'cloak'), own_cloak(), WORN)
    for name in EMBLEMS:
        grid(os.path.join(HERE, 'emblem_' + name), emblem(name))
    grid(os.path.join(HERE, 'hand'), arms.layer(sip))
    arms.draw_all(HERE)
    grid(os.path.join(HERE, 'pail'), pail.strip())
    facts()
