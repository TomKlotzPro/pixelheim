"""The courier, in all they can wear: a sheet a layer, on the rig's cells. Run it, and every sheet and hero.json are drawn again."""
import json
import math
import os
import arms
import pail
import rig
from kit import *

HERE = os.path.join(WORLD, 'hero')
WORN = worn('tan', 'cocoa', 'chestnut', 'hair', 'jet', 'straw', 'silver', 'boot', 'stone')  # but what its palette swaps look for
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
    return p['action'] in ('walk', 'sword', 'slam', 'hurt')


def scarf(c, p, when):
    """Their red scarf, its ends in the wind."""
    x, y = p['chin']
    f, s = p['facing'], wave(p)
    if when == 'under' and f != 'back':
        d, x0 = (-1, x - 4) if f == 'side' else (1, x + 6)
        if streams(p):  # two ends, that the wind keeps apart
            far = 13 if f == 'side' else 11
            low = [(x0, y + 3), (x0 + 4 * d, y + 3), (x0 + 7 * d, y + 3 + s(5.6, 1)), (x0 + (far - 2) * d, y + 4 + s(4.4, 1.4))]
            top = [(x0, y + 1), (x0 + 4 * d, y + s(.4, .6)), (x0 + 8 * d, y - 1 + s(5.4, 1.2)), (x0 + far * d, y - 3 + s(4.2, 1.8))]
            ribbon(c, low, 'red', 2)
            ribbon(c, top, 'red', 3)
        else:
            ribbon(c, [(x0, y + 1), (x0 + 2 * d, y + 2), (x0 + 3 * d, y + 5), (x0 + 3 * d + s(1, 1), y + 7)], 'red', 2)
    if when == 'over' and f == 'back':
        a, b = s(0, 1), s(5.2, 1.5)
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
                'back': ['.RR........rx.', 'RRRr......rrrx', '.RRRRRRrrrrrx.', '..rRRrrrrrxx..']}[p['facing']]
        c.map(x - (4 if p['facing'] == 'side' else 6), y - (p['facing'] != 'side'), rows, KEY)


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
        a, b = {'front': ((27, 0), (19, 5)), 'side': ((25, 0), (20, 4)), 'back': ((20, 0), (28, 5))}[f]
        c.line(a[0] + lean, top + a[1], b[0], top + b[1], C('timber', 4))
    if when == 'hip':
        y = top + 4 + late
        letter = ['4444443', '4wwwwW3', '4wwrWv3', '4wWWvv2', '3333322', '.22221.']
        flap = ['4444443', '4333332', '4333332', '43g3322', '3333322', '.22221.']
        x = {'front': 14, 'side': 15 + swing, 'back': 27}[f]
        m = np.zeros((rig.CELL, rig.CELL), bool)
        m[y:y + 6, x:x + 7] = True
        c.shade(grow(m) & ~m, -2)
        c.map(x, y, flap if f == 'back' or p['action'] == 'give' else letter, KEY)
        if f == 'side' or 'm' in p['over']:  # round a hand that passes before the bag, leather: no paper, no clasp
            near = grow(rig.limb([p['shoulder'], p['hand']], 2)) & m
            near[y + 5] = False
            c.c[near & (c.c // 8 != RAMP['timber'])] = C('timber', 3)


def tones(ramp, tone, **more):
    """A matter's letters for a map: + its light, a lit, b itself, c shaded, d deep."""
    return dict({'+': C(ramp, tone + 2), 'a': C(ramp, tone + 1), 'b': C(ramp, tone), 'c': C(ramp, tone - 1), 'd': C(ramp, tone - 2)}, **more)


def on(c, p, y, maps, key, edge=False):
    """A map for each facing, {facing: (x, rows)}, `y` rows below the top of the chest; it leans with the shoulders."""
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
        c.outline()
    return c


def cloak(ramp, tone, ragged=False, lining=None, cape=False):
    """It hangs from the shoulders, open before, and flies when they run; a `cape`, from under the plates, the bag and the scarf over it."""
    k = tones(ramp, tone)

    def draw(c, p, when):
        f, t, l, s = p['facing'], p['top'], p['lean'], wave(p)
        base = min(t + 11, rig.GROUND - 2)
        n = rig.CELL
        if f == 'front' and when == 'under':
            a = s(0, 1.4)
            m = poly(n, n, [(18 + l, t), (29 + l, t), (32 + a, base), (15 + a, base)])
            c.fill(m, *(lining or (ramp, tone - 2)))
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

    def hang(c, m, folds):
        c.shade(grow(m) & ~m, -2)
        if ragged:
            low = m & ~move(m, 0, -1)
            for x in range(0, rig.CELL, 5):
                m[:, x:x + 2] &= ~(low | move(low, 0, -1))[:, x:x + 2]
        c.fill(m, ramp, tone + (m & ~move(m, 2, 0)).astype(int) - (m & ~move(m, -2, 0)).astype(int))
        for (x0, y0), (x1, y1) in folds:
            c.line(x0, y0, x1, y1, C(ramp, tone - 1))
        c.fill(m & ~move(m, 0, -1), ramp, tone - 1)
    return draw


def caps(k):
    """A cap on each shoulder, over the arm; `k` tells its rim as g."""
    both = (16, ['.aa..........ab.', 'a+ab........abbc', 'aabc........bbcc', 'gggg........gggg'])
    return part('over', 1, {'front': both, 'back': both, 'side': (20, ['.aabb.', 'a+aabc', 'aaabbc', 'gggggg'])}, k, edge=True)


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


def hem(clothes, stuff, rows=1):
    """A border at the foot of a skirt."""
    def draw(c, p, when):
        if when == 'chest':
            m = rig.gown(p, clothes)
            c.fill(m & ~move(m, 0, -rows), *stuff)
    return draw


def cuffs(stuff):
    """A border round each wrist that is on our side."""
    def draw(c, p, when):
        side = p['facing'] == 'side'
        for w, a, b in (('m', p['shoulder'], p['hand']), ('o', p['off_shoulder'], p['off_hand'])):
            near = side or w in p['over']  # drawn after what hangs at the hip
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
                             'back': (17, ['.aa........bb.', 'a+aaaabbabbbbc', '+a+aabbabbabbc', 'aabaabbabbabcc', '.b.bb.bc.bc.c.'])}, k, edge=True)


def wear(*parts):
    def draw(c, p, when):
        for d in parts:
            d(c, p, when)
    return draw


def look(ramp, tone, **more):
    return dict(dict(top=(ramp, tone), sleeves='long', legs=('earth', 1), boots=('boot', 3), belt=('timber', 1)), **more)


WAISTCOAT = part('chest', 1, {'front': (23, ['wW', 'wW', 'wv']), 'side': (27, ['W', 'W', 'v'])}, KEY)
RUNE = {'v': (C('lilac', 3), C('lilac', 3)), 'q': (C('lilac', 1), C('lilac', 1))}  # alight at any hour
EMBER = {n: (C('flame', t), C('flame', t)) for n, t in (('q', 0), ('e', 1), ('E', 2))}  # as hot by day as by night
GOLD = {'g': C('gilt', 3), 'G': C('gilt', 4), 'n': C('gilt', 2)}


def wardrobe():
    """Every outfit: what it is cut from, and what is laid on it."""
    bag = (satchel, scarf, in_hand)  # the courier's own, whatever they wear
    short = (satchel, collar, in_hand)  # the same with a robe on: the scarf is tucked in
    under = lambda c, p, when: satchel(c, p, when) if p['facing'] == 'front' else None  # a cloak hides the bag but from the front
    leather = look('timber', 3, sleeve=('plaster', 4), skirt='tunic', belt=('timber', 1))
    iron = look('stone', 3, sleeve=('stone', 1), skirt='tunic', belt=None, legs=('stone', 1))
    mage = look('blue', 1, skirt='robe', belt=('gilt', 2))
    scaled = look('pine', 3, skirt='tunic', sleeve=('timber', 2), belt=('hair', 1))
    runic = look('stone', 2, skirt='tunic', sleeve=('lilac', 0), belt=None, legs=('lilac', 0))
    city = look('silver', 2, skirt='tunic', sleeve=('blue', 1), belt=None, legs=('blue', 0))
    oil = look('woad', 2, skirt='coat', belt=None, legs=('earth', 1))
    black = look('blackiron', 2, skirt='tunic', sleeve=('blackiron', 1), belt=None, legs=('blackiron', 1))
    warden = look('silver', 2, skirt='tunic', belt=None, legs=('stone', 1))
    frost = look('ice', 4, skirt='robe', belt=('lilac', 2))
    knight = look('silver', 2, skirt='tunic', legs=('red', 0))
    ranger = look('moss', 2, sleeve=('timber', 3), skirt='tunic', belt=('timber', 1))
    silk = look('silver', 3, skirt='robe', belt=('lilac', 1))
    quit_ = look('blue', 1, skirt='tunic', legs=('stone', 1))
    return {
        'plain': (PLAIN, wear(WAISTCOAT, *bag)),
        'leather_armor': (leather, wear(  # laced; one patch of it was a cow's
            part('chest', 1, {'front': (19, ['....L.L...', '.....L....', '....L.L...', '..........', '......kwws', '......wwks', '......wkks']),
                              'side': (20, ['......L.', '.......L', '......L.', '........', '.....kws', '.....wks']),
                              'back': (19, ['....c.....', '....c.....', '....c.....', '..........', '....c.....', '....c.....', '....c.....'])},
                 tones('timber', 3, k=C('jet', 2), w=W['w'], s=C('timber', 5), L=C('thatch', 4))),
            caps(tones('timber', 4, g=C('timber', 2))), *bag)),
        'iron_armor': (iron, wear(plates('stone', 3), *bag)),
        'mage_robe': (mage, wear(hem(mage, ('gilt', 3)), cuffs(('gilt', 3)),
            part('chest', 1, {'front': (19, ['...G......', '..GnG...n.', '...G......', '..........', '......n...', '.n...nGn..', '......n...', '..n......n']),
                              'side': (20, ['....n...', '...nGn..', '....n...', '........', '..n.....', '.....n..', '.n......']),
                              'back': (19, ['......G...', '.n...GnG..', '......G...', '..........', '..n.......', '.nGn...n..', '..n.......', '......n...'])}, GOLD), *short)),
        'traveler_cloak': (look('timber', 2, sleeve=('plaster', 4)), wear(under, cloak('thatch', 3),
            part('over', 1, {'front': (23, ['gn'])}, GOLD),
            part('over', 6, {'back': (18, ['RrRr', 'rRrR', 'RrRr'])}, dict(R=C('water', 2), r=C('water', 1))), collar, in_hand)),
        'shadow_cloak': (look('jet', 1, sleeve=('jet', 2), legs=('jet', 1), belt=('lilac', 0)), wear(under, cloak('lilac', 0, ragged=True, lining=('jet', 0)),
            part('over', 1, {'front': (22, ['wW.', 'W..', 'Ww.'])}, KEY), collar, in_hand)),
        'scaled_mail': (scaled, wear(cloak('umber', 2, cape=True),
            part('chest', 1, {'front': (19, ['c..c..c..c', '+cc+cca.cc', 'c..c..c..c', '..........', 'c..c..c..c', 'a.ca.cb.cb', 'n..n..n..n']),
                              'side': (20, ['c..c..c.', '+cc+cca.', 'c..c..c.', '........', 'c..c..c.', 'a.ca.cb.', 'n..n..n.']),
                              'back': (19, ['c..c..c..c', '+cc+cca.cc', 'c..c..c..c', '..........', 'c..c..c..c', 'a.ca.cb.cb', 'n..n..n..n'])}, tones('pine', 3, n=C('hair', 2))),
            caps(tones('pine', 4, g=C('hair', 2))), *bag)),
        'runic_armor': (runic, wear(cloak('lilac', 1, cape=True), plates('stone', 2, RUNE['q'], RUNE['q']), *bag,
            part('chest', 2, {'front': (22, ['v.v.v', 'v.v.v', '.vvv.', '..v..', '..v..', '..v..']), 'side': (24, ['v.v', 'v.v', '.v.', '.v.', '.v.']),
                              'back': (24, ['v.v', 'v.v', '.v.', '.v.', '.v.'])}, RUNE),
            part('over', 2, {'front': (17, ['vv..........vv']), 'back': (17, ['vv..........vv']), 'side': (21, ['.vv.'])}, RUNE))),
        'city_plate': (city, wear(cloak('blue', 1, cape=True), plates('silver', 2, C('gilt', 3), C('gilt', 2)),
            part('chest', 2, {'front': (22, ['BBBq', 'BwBq', 'wwwq', '.Bq.'])}, {'q': C('blue', 1), 'B': C('blue', 2), 'w': C('plaster', 5)}), *bag)),
        'oilskin_coat': (oil, wear(
            part('chest', 0, {'front': (19, ['+a...c....', '.a.g.cg...', '.....c....', '.a.g.cg...', '.....c....', 'aa.g.cg.cc', '.....c....', '+a...c....', 'aa...c..cc']),
                              'side': (20, ['.......c', '......gc', '.......c', '......gc', '.......c', 'aa....gc', '.......c']),
                              'back': (19, ['...aa.....', '....c.....', '....c.....', '..........', '...gccg...', '....c.....', '....c.....', '....c.....'])}, tones('woad', 2, g=C('gilt', 3))),
            part('hip', 5, {'front': (26, ['v.v', 'Ss.', 'sS.'])}, {'v': C('silver', 3), 'S': C('silver', 2), 's': C('silver', 1)}), *bag)),
        'blackiron_plate': (black, wear(cloak('tile', 1, ragged=True, cape=True), plates('blackiron', 2, EMBER['e'], EMBER['q']),
            part('chest', 2, {'front': (22, ['.E..', 'eEe.', '.e..']), 'side': (24, ['.E', 'eE', '.e'])}, EMBER), *bag)),
        'warden_hauberk': (warden, wear(cuffs(('thatch', 3)), cloak('water', 2, cape=True), rings('silver', 2, warden), hem(warden, ('thatch', 3), 2), *bag,
            part('chest', 2, {'front': (22, ['w.w.w', 'wwwww', '.www.', '.w.w.', '.w.w.']), 'side': (24, ['w.w', 'www', 'www', 'w.w']),
                              'back': (24, ['w.w', 'www', 'www', 'w.w'])}, {'w': C('water', 1)}))),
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
                             'back': (16, ['..a+abbabbabbc..', '.a+abbabbabbbcc.', '.ab.bba.bbb.bcc.', '..b..b...b...c..'])}, tones('moss', 3, **{'+': C('leaf', 5)}), edge=True), *bag)),
        'silkweave_robe': (silk, wear(hem(silk, ('lilac', 1)), cuffs(('lilac', 1)),
            part('chest', 1, {'front': (19, ['....cc....', '....cL....', '....c.L...', '..........', '......LL..', '....LL..L.', '..LL......', '.L........']),
                              'side': (20, ['....L...', '.....L..', '........', '...LL...', '.LL..L..', 'L.....L.']),
                              'back': (19, ['..L.......', '...LL.....', '.....LL...', '..........', '......LL..', '....LL....', '..LL......', '.L........'])}, tones('silver', 3, L=C('lilac', 1))), *short)),
        'resignation_mail': (quit_, wear(cloak('blue', 1, cape=True), rings('blue', 1, quit_), *bag,
            part('chest', 2, {'front': (21, ['wwwwwww', 'vwwwwwv', 'wvwwwvw', 'wwvrvww', 'WWWWWWW']), 'side': (24, ['www', 'vwv', 'wrw', 'WWW']),
                              'back': (24, ['wrw', 'wvw', 'wvw', 'WWW'])}, dict(KEY, v=C('plaster', 2)), edge=True))),
        'nobodys_cloak': (look('water', 1, sleeve=('water', 2), belt=('timber', 1)), wear(under, cloak('water', 3, lining=('water', 0)),
            part('hip', 2, {'front': (26, ['.ss', '.sS', '.S.', '.S.']), 'side': (25, ['ss', 'sS', 'S.', 'S.'])}, {'s': C('silver', 4), 'S': C('silver', 2)}), collar, in_hand)),
    }


PLAIN = dict(top=('water', 2), sleeve=('plaster', 4), sleeves='rolled', legs=('earth', 1), boots=('boot', 3), belt=('timber', 1))

# Their hair, drawn with their face: for each facing the rows, and where the chin is in them. H h d D: the hair, light to
# dark; f F s S: the skin; e: an eye; p: a cheek; b B: a ribbon.
HAIR = {
    'tousled': {
        'front': (['.....HH..h....', '...HHHHhhh.d..', '..HHHHHhhhhhd.', '.HHHhhhhhhhhhd', '.HhhhhhhhhhhdD', 'HhhfhhhffhhfdD',
                   'hhffeffffefsdd', 'hhffeffffefsdD', '.dfpffffffpsd.', '...sffmmffs...', '....ffffss....'], (6, 10)),
        'side': (['.....HH.......', '...HHHHhhh.h...', '..HHHHhhhhhhh..', '.HHHhhhhhhhhhd.', '.HHhhhhhhhhhhh.', 'HHhhhhhhhfhhfh.',
                  'Hhhhhhdffffef..', 'hhhhhdsffffeff.', '.hhhdDsSffpfff.', '..dhdDDsffffm..', '...dDD.ssfffs..'], (6, 10)),
        'back': (['.....H...hh...', '...HHHHhhhh...', '..HHHhhhdhhhd.', '.HHHhhhhhdhhhd', '.HHhhhhhdhhhdD', 'HHhhhhhhhhhhdD',
                  'HHhhHhhhhdhhdD', 'HhhhHhhhhdhddD', '.hhdHhhhdhhdD.', '..dd.hhd.ddD..', '....sSsSSs....'], (6, 10))},
    'braid': {
        'front': (['....HHHhhh....', '..HHHHdHhhhd..', '.HHHHhdHhhhhd.', '.HHHhdffhhhhd.', 'HHHhdffffdhhhd', 'HHhdffffffdhdd',
                   'Hhffeffffefhdd', 'Hhffeffffefhdd', 'hhfpffffffphdD', 'hd.sffmmffshdD', '.d..ffffss.Hhd', '............Hhd', '...........Hhd.',
                   '............Hhd', '...........Hhd.', '...........bBB.', '............hd.'], (6, 10)),
        'side': (['....HHHHhh.....', '..HHHHhhhhhh...', '.HHHHhhhhhhhh..', '.HHHhhhhhhhhhd.', 'HHHhhhhhhhhhf..', 'HHhhhhhhhdfff..',
                  'Hhhhhhdsfffef..', 'hhhhhhdsfffeff.', '.hhhhdDsffpfff.', '.HhddDDsffffm..', '.Hhd...ssfffs..', '..Hhd..........', '.Hhd...........',
                  '..Hhd..........', '.Hhd...........', '..bBB..........', '...hd..........'], (6, 10)),
        'back': (['....HHHhhh....', '..HHHHdhhhhd..', '.HHHHhdhhhhhd.', '.HHHhhdhhhhhd.', 'HHHhhhdhhhdhdd', 'HHhhHhdhhhdhdD', 'HhhhHhhdhdhhdD',
                  'hhhhhHhhdhhddD', '.hhhhhHhhhddD.', '..dhhhHhhddD..', '....sHhhds....', '......Hhhd....', '.....Hhhd.....', '......Hhhd....',
                  '.....Hhhd.....', '......bBB.....', '......hhd.....'], (6, 10))},
    'curls': {
        'front': (['.....HHhhh......', '...HHHhhhhhhd...', '..HHhhHHhhhhhd..', '.HHhhHhhdhhHhhd.', '.HhhhhhddhHhhddd', 'HHhHHhhhhhhhhhdD',
                   'HhHhhfhhffhfhddD', 'hhhffeffffefshdD', 'hhdffeffffefsddD', '.hdfpffffffpsdD.', '..d.sffmmffs.d..', '.....ffffss.....'], (7, 11)),
        'side': (['.....HHhhh......', '...HHHhhhhhd....', '..HHhhHHhhhhhd..', '.HHhhHhhdhhHhhd.', '.HhhhhhddhHhhdd.', 'HHhHHhhhhhhhhhh.',
                  'HhHhhdhhhhfhhfh.', 'hhhhddhdffffef..', 'hhhhhhdsffffeff.', '.hdhhdDsSffpfff.', '..hdhdDDsffffm..', '...ddDD.ssfffs..'], (7, 11)),
        'back': (['.....HHhhh......', '...HHHhhhhhhd...', '..HHhhhHHhhhhd..', '.HHhhhHhhdhhhhd.', '.HhHHhhhddhhdhdd', 'HHHhhdhhhhhhhhdD',
                  'HhhhddhhHHhhhhdD', 'hhhhhhhHhhdhhddD', 'hhhHhhhhhddhhddD', '.hhhdhhhhhhhddD.', '..hhhdhhdhhddD..', '...d.sShSsdd....'], (7, 11))},
    'bun': {
        'front': (['....HHhh......', '...HHhhhd.....', '...Hhhhdd.....', '....bBBB......', '...HHHhhhh....', '..HHHhhhhhhd..', '.HHHhhhhhhhhd.',
                   '.HHhhdhhdhhhd.', '.HhffffffffhD.', '.hffeffffefsd.', '.sffeffffefsS.', '..fpffffffps..', '...sffmmffs...', '....ffffss....'], (6, 13)),
        'side': (['..HHhh.........', '.HHhhhd........', '.Hhhhdd........', '..bBBBHHhh.....', '...HHHhhhhhh...', '..HHHhhhhhhhh..', '.HHHhhhhhhhhhd.',
                  '.HHhhhhhhhhff..', '.Hhhhhhhdffff..', '.hhhhhdffffef..', '.dhhhdsffffeff.', '..ddDDsSffpfff.', '......Ssffffm..', '.......ssfffs..'], (6, 13)),
        'back': (['......HHhh....', '.....HHhhhd...', '.....Hhhhdd...', '......bBBB....', '....HHHhhhh...', '..HHHhhhhhhd..', '.HHHhhdhhhhhd.',
                  '.HHhhhdhhdhhd.', 'HHhhhdhhhdhhdD', 'HhhhhdhhdhhhdD', 'shhhdhhhdhhddS', '.dhhdhhdhhddD.', '..ddhhhhddDD..', '....ssssSS....'], (6, 13))},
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
        'front': (-5, -6, '''
            .wWw...................
            wWWWWv.................
            .vWvWWv..aab.bbc.......
            ...vWWWvaaabbbbc.......
            .....vWWva+abcbbbc.....
            ......vWWaabbbbbcc.....
            .......vWabbbbbbcc.....
            ......kkvkGgkkkkk......
            ...aaaaaaagnbbbbbbc....
            ..a++aaaaabbbbbbbbbcc..
            ..ccccddddddddddddccc..'''.split()),
        'side': (-7, -6, '''
            ..wWWW..................
            .wWWvWWWv...............
            WWv..vWWWWv..aab.bbc....
            ......vvWWWva+abbbbbc...
            .........vWWWabcbbbbc...
            ...........vWWbbbbbbc...
            ............vabbbbbcc...
            ...........kkvkkkGgkk...
            ......aaaaaaaabbgnbbb...
            ....a++aaaabbbbbbbbbbbbc
            ....cccddddddddddddccc..'''.split()),
        'back': (-3, -6, '''
            ...................wWw.
            .................vWWWWv
            .......aab.bbc..vWWvWv.
            .......aabbbbcvWWWv....
            .....a+abcbbbvWWv......
            .....aabbbbbbWWv.......
            .....aabbbbbbWv........
            .....kkkkkkkkkvkk......
            ...aaaaabbbbbbbbbc.....
            .a++aaaaabbbbbbbbbcc...
            .ccccddddddddddddccc...'''.split())}),
    'iron_helm': (tones('iron', 3, x=C('iron', 1), H=C('rust', 5), h=C('rust', 4), j=C('rust', 3), J=C('rust', 2)), {
        'front': (-3, -5, '''
            ....HHHHhhj.......
            ..HHHhhhjjjJ......
            .HHhhjjaabbbb.....
            HHhjJa++abbbbcc...
            HhjJa++aabbbbbcc..
            hhj.a+aabbbxxbcc..
            hjJa++aabbbbxbbcc.
            hj.a+aabbbbbbbbcc.
            j.++++++aaaabbbbcc
            ..cddddddddddddddc
            ...ab..........bc.
            ...ab..........bc.
            ...abb........bbc.
            ....abb......bbc..
            .....ab......bc...'''.split()),
        'side': (-6, -5, '''
            ......HHHHHhh........
            ...HHHHhhhhjjJ.......
            ..HHhhhjjaabbbb......
            .HHhhjjJa++abbbbc....
            HHhhjjJa++aabbbbbc...
            Hhhjj.a++aabbbxxbcc..
            hhjjJ.a+aabbbbbxbbcc.
            hjjJ..a+aabbbbbbbbcc.
            hj.j.++++++aaaabbbbbbc
            j.J..cdddddddddddddddd
            ......bbbbabbc.......
            ......dddddabbc......
            .....bbbbbdabbc......
            .....dddddddabbc.....
            .............abc.....'''.split()),
        'back': (-1, -5, '''
            .....HHHHhhj.....
            ....HHhhhhjjJ....
            ...aHHhhhjjjJb...
            ..aaHhhhhjjjJbc..
            .a+aHhhhjjjjJbbc.
            .a+aHhhhjjjjJbbc.
            a+aaHhhhjjjJJbbcc
            a+aaHhhhjjjJbbbcc
            ++aaHhhjjjjJabbbc
            cdddhhjhjjJdddddc
            .abbhhjajjJbbbbc.
            .dddhjdddjJddddd.
            .abbbjbbbJbbbbcc.
            ..ddddddddddddd..'''.split())}),
    'wyrm_visor': (tones('pine', 3, R=C('pine', 5), r=C('pine', 4), A=C('ivory', 4), B=C('ivory', 3), D=C('ivory', 2), E=C('ivory', 1), **SLIT), {
        'front': (-5, -5, '''
            .A....................B.
            AA....................BD
            AB......aaRrab........BD
            AB.....a+aRrbbb.......BD
            AAB...a+abRrbbbb.....ABD
            .AABBaaabcRrbbcbb.AABBD.
            ..ABBBabbbRrbbbbcAABBD..
            ...DDEabcbRrbcbbcBDDE...
            .....abbbbRrbbbbbcc.....
            ....a+aaaarraaabbbcc....
            ....aabbbbbbbbbbbccc....
            ....bakkkkkkkkkkkkcc....
            ....bakkkekkkkekkkcc....
            .....bbbbbarbbbbccc.....
            ......cccccbccccccd.....'''.split()),
        'side': (-4, -5, '''
            A...................B.
            AA..................BD
            AB.....aabRr.......ABD
            AAB...a+abbRrb....ABD.
            .AABBa+abbbbrrb..ABD..
            ..AABBBabcbbbrrbBBD...
            ...DBBBBbbbbbbrrbD....
            .....DDEbbcbbbbrrc....
            ....aabbbaaaaaaarrbc..
            ....abbba+aaabbbbrrbc.
            ....bbbcabbbbbbbbbrrbc
            ....bbccabkkkkkkkkbrrc
            ....bbccabkkkkkekkbbrd
            ....bbcc..bbbbbbbbccd.
            ...bbccd...cccc.......
            ...cc.d...............'''.split()),
        'back': (-5, -5, '''
            .A....................B.
            AA....................BD
            AB......aaRrab........BD
            AB.....a+aRrbbb.......BD
            AAB...a+abRrbbbb.....ABD
            .AABBaaabcRrbbcbb.AABBD.
            ..ABBBabbbRrbbbbcAABBD..
            ...DDEabcbrrbcbbcBDDE...
            .....abbbbrrbbbbbcc.....
            ....a+acbbrrbbcbbbcc....
            ....aabbbcbrcbbbcbcc....
            ....aabcbbbbbbcbbbcc....
            .....abbbcbbcbbbccc.....
            ......cbbbbbbbbccd......
            .......cc.cc.ccd........'''.split())}),
    'greymaw_hood': (tones('stone', 3, k=INK, P=C('petal', 1), w=C('plaster', 4), W=C('plaster', 3), t=C('plaster', 5)), {
        'front': (-1, -3, '''
            ..a..........b..
            .aab........bbc.
            .aPab.aabb.bPbc.
            .aabaaabbbbbbbc.
            .aa+kkabbbkkbcc.
            aa+aaawkkWbbbbcc
            aa+awwwkkWWWbbcc
            aaabtdtddtdtbccc
            aab..........bcc
            aab..........bcc
            abb..........bcc
            .abb........bcc.
            ..ab........cc..'''.split()),
        'side': (-1, -3, ['....ab.........', '....aab........', '...aaPbabb.....', '..aaaabbbbbb...', '.aa+aaabbbbbbbb.', '.a++aabbbbkkbbbb.', 'aaa+abbbbbbbbwwwkk', 'aaabbbbbbbbwwwwWk.', 'aabbbbbbb..w.w....', 'aabbbbbb.......', 'aabbbbb........', '.abbbbc........', '.aabbbcc.......', '..abbccc.......']),
        'back': (-1, -3, ['..a..........b..', '.aab........bbc.', '.aaab.aabb.bbbc.', '.aabaaabbbbbbbc.', '.aaa+aabccbbbcc.', 'aaa+aabbcdbbbbcc', 'aaa+abbbcdbbbbcc', 'aaabbbbbcdbbbccc', 'aabbbbbbcdbbbccc', 'aabbbbbbccbbbccc', 'aabbabbbccbbcbcc', 'abbbabbbbbbbcbcc', '.abb.bbb.bbb.cc.', '..b...b...c..c..'])}),
    'oilskin_hood': (tones('woad', 2, s=C('plaster', 3), **BRASS), {
        'front': (-3, -4, '''
            a.................
            aab...aaabb.......
            .aabbaa+abbbb.....
            ..cbbaa+aabbbbc...
            ...caa+aaabbbbcc..
            ...aa+aaabbbbbbcc.
            ..aa+aaaaGgabbbbc.
            ..aa+abssGgnssbbcc
            ..aaabsaaggbbcsbcc
            ..aabs........csbc
            ..aabs........csbc
            ..aabsa.......csbc
            ..aabs........csbc
            ..aabbs......csbcc
            .aabbbas....cscbccc
            .aabbcccssssccccbcc
            .bbcc...........ccd'''.split()),
        'side': (-6, -4, '''
            a....................
            aab.....aaabb........
            .aabbbaa++aabbbb.....
            ..cbbbaa+aabbbbbbb...
            ....caa++aabbbbbbbGg.
            ....aa++aabbbbbbbsggn
            ....aa+aabbbbbsssabc.
            ...aa++aabbbbsaac....
            ...aa+aabbbbbsac.....
            ...aa+aabbbbsac......
            ...aa+aabbbbsac......
            ...aaaabbbbbsac......
            ...aaabbbbbbsaac.....
            ...aabbbbbbccsaac....
            ..aabbbbbbcc.cssaac..
            ..aabbbbbccd...cccc..
            ..bbbcccd............'''.split()),
        'back': (-2, -4, '''
            ................ab..
            .......aabb..abbbc..
            .....aa+abbbabbbc...
            ....aa+abbbbbbbc....
            ...aa+aabbcbbbc.....
            ..aa+aabbbcbbbcc....
            ..aa+aabbbcbbbbcc...
            .aa+aabbbbcbbbbcc...
            .aa+aabbbbbcbbbcc...
            .aaaabbbbbbcbbbccc..
            .aaabbcbbbbcbbbbcc..
            .aabbbcbbbbcbbcbcc..
            .aabbbcbbbbbbbcbccc.
            aaabbbcbbbbbbbcbbcc.
            aabbbccbbbbbbbccbccc
            aabbcc.ccccccccd.ccd
            .bcc..............dd'''.split())}),
    'blackiron_helm': (tones('blackiron', 2, f=C('rust', 4), F=C('rust', 5), h=C('rust', 3), i=C('rust', 2), j=C('rust', 1), Y=(C('flame', 3), C('flame', 3)), O=(C('flame', 1), C('flame', 1)), o=(C('flame', 0), C('flame', 0)), **SLIT), {
        'front': (-5, -5, '''
            .Y....................Y.
            YO....................YO
            Oo......aabbbb........Oo
            oh.....a+a+bbbb.......oi
            hhi...a+aa+bbbcc.....hhi
            .hhhiaa+ab+bbbbcc.hhhii.
            ..hhhhiaab+bbbbbchhhij..
            ...iiijaab+bbbbbciijj...
            .....aaabb+bbbbbbcc.....
            ....Fffjffhffjffhihj....
            ....aaabbbbbbbbbbbcc....
            ....akkkkkkkkkkkkkkc....
            ....akkkkekkkkekkkkc....
            ....aaabbb+bbbbbbbcc....
            .....aabbb+bbbbbbcc.....
            ......aabb+bbbbcc.......
            ........bb+bbcc.........'''.split()),
        'side': (-4, -5, '''
            Y...................Y.
            YO..................OY
            Oo.....aabbb.......oO.
            ohh...a++aabbb....hho.
            .ohhia+aaabbbbcc.hhi..
            ..hhhhiaaabbbbbchii...
            ...hhhhhabbbbbbbcj....
            .....iiijbbbbbbbbcc...
            ....aaabbbbbbbbbbbcc..
            ....Fffjffhffjffhffij.
            ....aabbbbbaaabbbbbcc.
            ....aabbbcbkkkkkkkkkc.
            ....abbbbcbkkkkekkkkc.
            ....abbbbcaabbbbbbbcc.
            ....bbbbcccaabbbbbcc..
            .....bbccdddabbbccc...
            .............bbcc.....'''.split()),
        'back': (-5, -5, '''
            .Y....................Y.
            YO....................YO
            Oo......aabbbb........Oo
            oh.....a+a+bbbb.......oi
            hhi...a+aa+bbbcc.....hhi
            .hhhiaa+ab+bbbbcc.hhhii.
            ..hhhhiaab+bbbbbchhhij..
            ...iiijaab+bbbbbciijj...
            .....aaabb+bbbbbbcc.....
            ....Fffjffhffjffhihj....
            ....aaabbbbbbbbbbbcc....
            ....aabbbbcbbbbbbccc....
            ....aabbbbcbbbbbbccc....
            .....abbbbcbbbbbccc.....
            .....abbbbbbbbbbccc.....
            ......ccccccccccd.......'''.split())}),
    'warden_helm': (tones('slate', 3, T=C('tide', 5), t=C('tide', 4), u=C('tide', 3), U=C('tide', 2), p=C('mist', 4), P=C('tide', 4), **SLIT), {
        'front': (-3, -5, '''
            ....TTTTttu.......
            ..TTTtttuuuU......
            .TTttuuaabbbb.....
            TTtuUa++abbbbcc...
            TtuUa++aabbbbbcc..
            ttu.a+aabbbbbbcc..
            tuUa++aabbbbbbbcc.
            tu.a+aabbbbbbbbcc.
            u.++++++appabbbbcc
            ..cdddddpPPuddddddc
            ...aakkkkPukkkkbc.
            ...a+kkkkkkkkkkbc.
            ...aakkekkkkekkbc.
            ...aaabbbkkbbbbbc.
            ....aabbbkkbbbbcc.
            ....ccabbkkbbbccd.
            ......cbbkkbbcd...'''.split()),
        'side': (-6, -5, '''
            ......TTTTTtt........
            ...TTTTttttuuU.......
            ..TTtttuuaabbbb......
            .TTttuuUa++abbbbc....
            TTttuuUa++aabbbbbc...
            Tttuu.a++aabbbbbbcc..
            ttuuU.a+aabbbbbbbbcc.
            tuuU..a+aabbbbbbbbcc.
            tu.u.++++++aaaabppabbc
            u.U..cdddddddddddpPuddd
            ......bbbaabbbbbkkPkk.
            ......dddaabbkkkkkkkk.
            .....bbbbaabbkkkkkekk.
            .....dddddaabbbbbbbkb.
            ......bbbdaabbbbbbckb.
            ......dddddaabbbbcckc.
            ............cbbbcdkd..'''.split()),
        'back': (-1, -5, '''
            .....TTTTttu.....
            ....TTttttuuU....
            ...aTTtttuuuUb...
            ..aaTttttuuuUbc..
            .a+aTtttuuuuUbbc.
            .a+aTtttuuuuUbbc.
            a+aaTtttuuuUUbbcc
            a+aaTtttuuuUbbbcc
            ++aaTttuuuuUabbbc
            cdddttutuuUdddddc
            .abbttuauuUbbbbc.
            .dddtuddduUddddd.
            .abbbubbbUbbbbcc.
            ..ddddddddddddd..'''.split())}),
    'frost_hood': (dict(zip('54321', (C('frostfur', t) for t in (5, 4, 3, 2, 1))), l=C('blue', 1), L=C('blue', 2), i=C('ice', 3), I=C('ice', 5)), {
        'front': (-5, -4, '''
            ........55554.........
            .....5555554444.......
            ...55555555544443.....
            ..5555555555444443....
            .555..5555444444443...
            .54..555554444444433..
            .44..5555544445444433.
            .I..55554555554554443.
            .i..5554555lllll554433
            .i..5555l......lL54433
            ....555L........LL5443
            ....555L........LL4432
            ....555L........LL5432
            ....5555L.......LL4432
            ....55555L.....LL54433
            ....455555LLLLLL544332
            .....4554545555454433.
            ......54.445.445.43...'''.split()),
        'side': (-7, -4, '''
            ........55554.........
            ......5555554444......
            ....5555555444444.....
            ..5555555544444443....
            .555.55555444444443...
            .54..555544444444443..
            .44..5555544444444433.
            .I..555554444444554435
            .i..5555544445555555.5
            .i..55555444455lllL...
            ....555555444455L.....
            ....555455444455L.....
            ....555455444345L.....
            ....554555443445L.....
            ....554554434445LL....
            ....55455443444355L...
            .....544554434435555..
            ......54.44.443.44....'''.split()),
        'back': (-1, -4, '''
            ........5554.........
            ......555544444......
            ....5555544444444....
            ...55555544444444433.
            ..555555444444443.343
            .555554444444444433.3
            .55555444444444443..3
            .55554445444444433..I
            555554455444344433..i
            555544454443444433..i
            55554444444344433....
            55454444544444433....
            55455444554443433....
            554554444444434333...
            .544544444344343332..
            .5445444334443443.2..
            ..54.445.444.433.....'''.split())}),
    'brakemans_cap': (dict(R, o=C('red', 4), k=C('blackiron', 1), K=C('blackiron', 3), l=C('blackiron', 2), **BRASS), {
        'front': (-2, -5, '''
            .....oRRRrrr......
            ..oRRRGGgrrrrrx...
            .oRRRGxGxgrrrrrx..
            .RRRRGGGGgrrrrrxx.
            .RRrrgxgxnrrrrxxx.
            ..Rrrrggnrrrrrxx..
            ..GGGGGGGggggggn..
            ..kkkkkkkkkkkkkk..
            .lKKKKKKlllllllkk.
            .lllllllllllllllk.
            ...kkkkkkkkkkkk...'''.split()),
        'side': (-3, -5, '''
            .....oRRRRrr........
            ..oRRRRRrrrrGgr.....
            .oRRRRrrrrrGxgxgr...
            .RRRRrrrrrrGGggnrr..
            .RRrrrrrrrrgxgxnrrx.
            ..Rrrrrrrrrrggnrrxx.
            ...GGGGGGGGgggggggn.
            ...kkkkkkkkkkkkkkkk..
            ..............KKKKlll
            ...............llllllk
            ................kkkkk'''.split()),
        'back': (-2, -5, '''
            .....oRRRRrr......
            ..oRRRRRrrrrrrr...
            .oRRRRrrrrrrrrrx..
            .RRRRrrrrrrrrrrxx.
            .RRrrrrrrrrrrrxxx.
            ..Rrrrrrrrrrrrxx..
            ..GGGGGGGggggggn..
            ..kkkkkkkkkkkkkk..'''.split())}),
    'rolfs_nightcap': (tones('shroud', 3, w=C('lilac', 4), W=C('lilac', 3), v=C('lilac', 2)), {
        'front': (-5, -5, '''
            .......aaabbb......
            ....aa+aaabbbbb....
            ...a++aabbbbbbbb...
            ..a++abbcabbbbbbb..
            ..a+abb.aacbcbcbcc.
            .aaabb..aabbbbbbcc.
            .aabb..aabbbbbbbcc.
            .cbcb..aacbcbcbccc.
            .abb.wwwwwwWwWwWWWv
            .abb.wWwWwWWvWvWvWv
            ..bc.wWwWwWWvWvWvWv'''.split()),
        'side': (-7, -5, '''
            ........aaabbb.......
            .....aa+aaabbbbb.....
            ...aa++aabbbbbbbb....
            ..a++aabcabbbbbbbb...
            ..a+abb.aacbcbcbcbc..
            .aaabb..aabbbbbbbcc..
            .aabb..aabbbbbbbbbcc.
            .cbcb..aacbcbcbcbccc.
            .abb..wwwwwwwWwWwWWWv
            .abb..wWwWwWwWWvWvWvv
            ..bc..wWwWwWwWWvWvWv.'''.split()),
        'back': (-1, -5, '''
            ......aaabbb.......
            ....aa+aabbbbbb....
            ...a++aabbbbbbbbb..
            ..a++aabbbbbbcbbbb.
            ..a+acbcbcbbcc.bbb.
            .aa+abbbbbbbcc..bbb
            .aaabbbbbbbbbc..bbc
            .aacbcbcbcbccc..bcb
            wwwwwWwWwWwWWWv.bbc
            wWwWwWWvWvWvWvv.bbc
            wWwWwWWvWvWvWvv.cb.'''.split())}),
}


def helm(name):
    """The helm over the head they have, so that what hair shows below it is theirs."""
    key, maps = HELMS[name]

    def draw(p):
        dx, dy, rows = maps[p['facing']]
        x, y = p['chin'][0] - 6 + dx, p['chin'][1] - 10 + dy
        k = dict(key, e=key['k']) if p['shut'] and 'e' in key else key

        def over(c, *_):
            wide = [len(row.strip('.')) > 9 for row in rows]
            c.c[:max(y + wide.index(True), p['chin'][1] - 9)] = -1
            for j, row in enumerate(rows):  # where it goes round the head, no hair outside it
                if wide[j]:
                    c.c[y + j, :x + len(row) - len(row.lstrip('.'))] = -1
                    if p['facing'] != 'side' or y + j < p['chin'][1] - 4:  # in profile, the face is there
                        c.c[y + j, x + len(row.rstrip('.')):] = -1
            c.map(x, y, rows, k)
            if name == 'rolfs_nightcap':  # its bobble swings
                c.map(p['chin'][0] - 6 + {'front': -5, 'side': -6, 'back': 13}[p['facing']] + wave(p)(2, 1), p['chin'][1] - 4, ['.www.', 'wwwWv', 'wwWWv', '.Wvv.'], k)
        return over
    return draw


def body(name, clothes, extra):
    grid(os.path.join(HERE, 'body_' + name), arms.layer(lambda f, i: rig.body(f, i, clothes, extra=extra)), WORN)


def blown(p, rows):
    """Their hair in profile as they run: its ends fly back a pixel, all but as a foot lands."""
    if p['facing'] != 'side' or p['action'] != 'walk' or p['frame'] % 3 == 0:
        return rows
    long = lambda r: r.replace('.' + r.lstrip('.')[0], r.lstrip('.')[0] * 2, 1)
    return [long(r) if j >= len(rows) - 2 - p['frame'] % 3 and r[0] == '.' else r for j, r in enumerate(rows)]


def head(name, maps, worn=None):
    def draw(f, i):
        p = rig.pose(f, i)
        rows, key, chin = maps[p['facing']]
        return rig.seat(p, blown(p, rows), key, chin, over=worn(p) if worn else None)
    grid(os.path.join(HERE, 'head_' + name), arms.layer(draw), WORN)


def hung(p):
    """Where the lantern's ring goes: at the belt, on the side of the free hand. None once they are down, or head over heels."""
    if (p['action'] == 'death' and p['frame']) or p['action'] == 'roll':
        return None
    swing, late = dragged(p)
    return [{'front': 30, 'side': 31 + swing, 'back': 16}[p['facing']] + p['lean'], p['top'] + 4 + late]


def facts():
    """hero.json: how the layers are put together, and what may be dyed."""
    hexes = lambda *names: {n: ['#' + h for h in PAINTBOX[n]] for n in names}
    order = {'front': ['body', 'head', 'hand', 'weapon', 'shield'], 'side': ['shield', 'body', 'head', 'hand', 'weapon'],
             'back': ['shield', 'body', 'weapon', 'head', 'hand']}
    out = {
        'cell': rig.CELL, 'ground': rig.GROUND, 'facings': list(rig.FACINGS), 'table': rig.TABLE,
        'order': order,
        'weapon_first': {k: {f: arms.behind(k, f) for f in rig.FACINGS} for k in arms.BLOWS},
        'blow': arms.BLOWS,
        'lantern': {f: [hung(rig.pose(f, i)) for i in range(rig.COLUMNS)] for f in rig.FACINGS},
        'lantern_first': ['side'],
        'pail': {f: [pail.held(rig.pose(f, i)) for i in range(rig.COLUMNS)] for f in rig.FACINGS},
        'swap': {'skin': hexes('skin', 'tan', 'umber', 'cocoa'), 'hair': hexes('chestnut', 'hair', 'jet', 'straw', 'silver'),
                 'gloves': hexes('skin'), 'boots': hexes('boot'), 'metal': hexes('stone')},
        'bodies': ['body_' + n for n in wardrobe()],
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
    for style in ['tousled']:  # HAIR's three others once the game offers a choice of hair
        after = '' if style == 'tousled' else '_' + style
        head('bare' + after, bare(style=style))
        for name in HELMS:
            head(name + after, bare(style=style), helm(name))
    grid(os.path.join(HERE, 'hand'), arms.layer(sip))
    arms.draw_all(HERE)
    grid(os.path.join(HERE, 'pail'), pail.strip())
    facts()
