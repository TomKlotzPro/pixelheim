"""The people of the game: a body to breathe and walk with, for heads and clothes of their own (folk_looks.py).
`python folk.py [names]` draws <look>.png (and _lit), abed.png (their heads on a pillow) and folk.json in assets/world/folk/: 48 x 48 cells, the ground line at y 40,
a row a facing (front, side to the right, back); idle 0-3, walk 4-9, give 10-11, the task 12-15 (the front's, or all three rows'),
glad 16-19 and grave 20-21 (the breath again, with another face), for whoever has a `sit`, seated 22-25, and for whoever has a `lies`, on the ground, two more.

A head, as it is typed (the same quiet face for all, whatever the hair): eyes one wide and two high, `^` the dark of the lash over `e` the
iris, low, three pixels apart: columns 4 and 8 of a head 13 wide, its middle on 6. No mouth, no brows but the bushy white ones of the old;
one `p` of cheek under each eye; a chin five wide. In profile the eye is a column behind the face's edge and the nose one pixel on the eye's
lower row. The hair in few large locks with one gleam (`*`) up-left, no thin strand on the nape; some skin (an ear, a cheek) between hair
and beard, or it reads as a hood. The chin is the last row in all three facings: rows that hang lower (a beard, a plait) are counted in
`drop`, or in bed the covers come up over the eyes.
"""
import json, os, sys
from kit import *

HERE = os.path.join(WORLD, 'folk')
CELL, MID, FOOT = 48, 24, 38  # a cell, its middle, the lowest row of a shoe
# Clothes, arms and tools are typed on one plain figure, its shoulders on row NECK and its hips on row HIP; a build says how many rows of
# trunk and of leg it has (`rows`; a person may have their own), and `set_on` puts what is typed on them.
NECK, HIP = 28, 34

SKIN = {'pale': [('skin', 4), ('skin', 4), ('skin', 3), ('skin', 2), ('skin', 3)],
        'fair': [('skin', 4), ('skin', 3), ('skin', 2), ('skin', 1), ('skin', 2)],
        'tan': [('skin', 3), ('skin', 2), ('skin', 1), ('skin', 0), ('skin', 1)],
        'brown': [('umber', 4), ('umber', 3), ('umber', 2), ('umber', 1), ('umber', 2)],
        'goblin': [('leaf', 5), ('leaf', 4), ('leaf', 3), ('leaf', 2), ('leaf', 3)]}
# What the letters of every map stand for; a person's own dyes give H (hair), A (what they wear), C (skirt, trousers, apron) and X (one thing more).
KEY = {'k': INK, 'e': IRIS,
       **{str(i): C('stone', i) for i in range(6)},
       'W': C('plaster', 5), 'w': C('plaster', 4), 'v': C('plaster', 3), 'V': C('plaster', 2),
       'T': C('timber', 5), 't': C('timber', 4), 'u': C('timber', 3), 'U': C('timber', 2), 'M': C('timber', 2), 'K': C('timber', 1),
       'R': C('red', 3), 'r': C('red', 2), 'q': C('red', 1), 'Q': C('red', 0),
       'G': C('leaf', 5), 'g': C('leaf', 4), 'n': C('leaf', 3), 'N': C('leaf', 2),
       'L': C('blue', 4), 'l': C('blue', 3), 'i': C('blue', 2), 'I': C('blue', 1),
       'Y': C('flame', 3), 'y': C('flame', 2), 'o': C('thatch', 3), 'O': C('hair', 2),
       'P': C('petal', 3), 'E': C('petal', 2)}
GROUPS = {'H': 'HhjJ', 'A': 'AabB', 'C': 'CcdD', 'X': 'XxzZ'}


def key(who):
    k = dict(KEY)
    k.update(zip('FfsSp', (C(*s) for s in SKIN[who['skin']])))
    for g, letters in GROUPS.items():
        ramp, top = who.get(g, who['A'])
        k.update((ch, C(ramp, top - i)) for i, ch in enumerate(letters))
    ramp, top = who.get('H', who['A'])
    k['*'] = C(ramp, top + 1)  # the gleam on their hair
    k['^'] = EYE  # over an `e`: an eye is two pixels high, dark over soft
    k['m'] = k['S']  # a mouth is a breath of shade: in the dark of an ink it was a bar
    k.update(who.get('key', {}))
    return k


def part(c, p, line=INK):
    """A shape in front of what is drawn: its line falls only on what is behind it."""
    edge = grow(p.a) & ~p.a & c.a
    c.c = np.where(edge, line, c.c)
    c.glow = np.where(edge, -1, c.glow)
    c.put(p, 0, 0)


def shape(rows, x, y, k):
    p = Cel(CELL, CELL)
    p.map(x, y, rows, k)
    return p


def wide(rows):
    return max(map(len, rows))


# ---------------------------------------------------------------- bodies: the trunk moves with the breath, what is below stands
MAN = ['.AAaaaaab.', 'AAaaaaaabb', 'AAaaaaaabb', 'AaaaaaaabB', '.AaaaaabB.', '.uuuuuuuU.']
OLD = ['.AAaaab.', 'AAaaaabb', 'AAaaaabb', 'AaaaaabB', 'uuuuuuuU']
MAN_S = ['.AAaab.', 'AAaaaab', 'AAaaaab', 'AaaaabB', 'AaaaabB', 'uuuuuuU']
WOMAN = ['.AAaaab.', 'AAaaaabb', 'AAaaaabb', '.AaaaaB.', '.uuuuuU.']
WOMAN_S = ['.AAaab.', 'AAaaaab', 'AAaaabb', '.AaaaB.', '.uuuuU.']
SKIRT = ['....CCcccddD....', '...CCcccccddD...', '..CCccccccdddD..', '..CCccdcccdddD..', '.CCcccdccccdddD.', '.CCccddccccddDD.', '.CdccdddcdddDDD.']
SKIRT_S = ['...CCccd....', '...CCcccd...', '..CCccccdD..', '..CCcdccdD..', '.CCccdcccdD.', '.CCcddcccdD.', '.CdcdddcDDD.']
STOUT = ['..AAaaaaab..', '.AAaaaaaaab.', 'AAAaaaaaaabb', 'AAaaaaaaaabB', 'AAaaaaaaaabB', '.uuuuuuuuuU.']
STOUT_S = ['..AAaaab..', '.AAaaaaab.', 'AAAaaaaabb', 'AAaaaaaabB', 'AAaaaaaabB', '.uuuuuuuU.']
ROBE = [r.translate(str.maketrans('CcdD', 'AabB')) for r in SKIRT]
ROBE_S = [r.translate(str.maketrans('CcdD', 'AabB')) for r in SKIRT_S]
CHILD = ['.AAaab.', 'AAaaaab', 'AaaaabB', 'AaaaabB']
CHILD_S = ['.AAab.', 'AAaaab', 'AaaabB', 'AaaabB']
HUGE = ['...AAaaaaaab...', '.AAAaaaaaaaabb.', 'AAAaaaaaaaaabbB', 'AAAaaaaaaaaabbB', 'AAaaaaaaaaaabbB', 'AAaaaaaaaaaabbB', '.AaaaaaaaaaabB.', '.uuuuuuuuuuuuU.']
HUGE_S = ['...AAaaaab..', '.AAAaaaaaab.', 'AAAaaaaaaabB', 'AAAaaaaaaabB', 'AAaaaaaaaabB', 'AAaaaaaaaabB', '.AaaaaaaaaB.', '.uuuuuuuuuU.']

# rows: how many of trunk and of leg; neck: how far the shoulders are typed from NECK (a child's are lower, a giant's higher); arm: front shoulders and hands, side shoulder and hand
BUILDS = {
    'man': dict(rows=(8, 8), up=(MAN, MAN_S, MAN), legs=(8, 34), neck=0, arms=((18, 29), (17, 33), (28, 29), (29, 33)), side=((21, 29), (21, 33))),
    'woman': dict(rows=(7, 9), up=(WOMAN, WOMAN_S, WOMAN), skirt=(SKIRT, SKIRT_S, SKIRT), neck=0, arms=((19, 29), (18, 33), (27, 29), (28, 33)), side=((21, 29), (21, 33))),
    'lass': dict(rows=(7, 8), up=(WOMAN + ['CCccccdd'], WOMAN_S + ['.CCccd.'], WOMAN + ['CCccccdd']), legs=(8, 34), neck=0, arms=((19, 29), (18, 33), (27, 29), (28, 33)), side=((21, 29), (21, 33))),
    'robe': dict(rows=(7, 9), up=(WOMAN, WOMAN_S, WOMAN), skirt=(ROBE, ROBE_S, ROBE), neck=0, arms=((19, 29), (18, 33), (27, 29), (28, 33)), side=((21, 29), (21, 33))),
    'stout': dict(rows=(8, 7), up=(STOUT, STOUT_S, STOUT), legs=(10, 34), neck=0, arms=((17, 30), (16, 34), (29, 30), (30, 34)), side=((21, 29), (21, 33))),
    'stout_robe': dict(rows=(8, 7), up=(STOUT, STOUT_S, STOUT), skirt=(ROBE, ROBE_S, ROBE), neck=0, arms=((17, 30), (16, 34), (29, 30), (30, 34)), side=((21, 29), (21, 33))),
    'bent': dict(rows=(7, 7), up=(OLD, MAN_S[1:], OLD), legs=(8, 34), neck=1, lean=2, arms=((19, 30), (18, 34), (27, 30), (28, 34)), side=((22, 30), (22, 34))),
    'bent_robe': dict(rows=(7, 7), up=(WOMAN[1:], WOMAN_S[1:], WOMAN[1:]), skirt=(ROBE, ROBE_S, ROBE), neck=1, lean=2, arms=((19, 30), (18, 33), (27, 30), (28, 33)), side=((22, 30), (22, 33))),
    'child': dict(rows=(5, 6), up=(CHILD, CHILD_S, CHILD), legs=(6, 35), neck=3, arms=((19, 32), (18, 35), (26, 32), (27, 35)), side=((21, 32), (21, 35))),
    'girl': dict(rows=(5, 6), up=(CHILD[:3], CHILD_S[:3], CHILD[:3]), skirt=(['..CcccD..', '.CCcccdD.', '.CCcccdD.', 'CCccccddD', 'CddddddDD'], ['..CccD..', '.CCccdD.', '.CCccdD.', 'CCcccddD', 'CdddddDD'], ['..CcccD..', '.CCcccdD.', '.CCcccdD.', 'CCccccddD', 'CddddddDD']),
                 neck=3, short=1, arms=((19, 32), (18, 35), (26, 32), (27, 35)), side=((21, 32), (21, 35))),
    'huge': dict(rows=(10, 9), up=(HUGE, HUGE_S, HUGE), legs=(12, 33), neck=-3, arms=((16, 28), (15, 33), (30, 28), (31, 33)), side=((20, 27), (20, 33))),
}


def set_on(who):
    """A row of the plain figure, on this person's own lengths of trunk and leg."""
    b = BUILDS[who['build']]
    trunk, leg = who.get('rows', b['rows'])
    neck, hip = NECK + b['neck'], b['legs'][1] if 'legs' in b else HIP + (b['neck'] == 3)
    hips = FOOT + 1 - leg
    top = hips - trunk

    def row(y):
        if y <= neck:
            return y + top - neck
        if y <= hip:
            return top + int((y - neck) * trunk / (hip - neck) + .5)
        return hips + int((y - hip) * (FOOT - hips) / (FOOT - hip) + .5) if y < FOOT else y
    return row


def stretch(rows, n):
    """The same cloth in `n` rows: some of them twice over, the first and the last once."""
    return [rows[int(i * (len(rows) - 1) / max(1, n - 1) + .5)] for i in range(n)]


def limb(c, k, points, sleeve, line, bare=0., hand=True, dark=False):
    """An arm two pixels thick through its points (a shoulder, an elbow or none, a hand): sleeve, forearm if it is `bare`, hand."""
    path = [points[0]]
    for a, b in zip(points, points[1:]):
        n = max(abs(b[0] - a[0]), abs(b[1] - a[1]), 1)
        path += [(round(a[0] + (b[0] - a[0]) * i / n), round(a[1] + (b[1] - a[1]) * i / n)) for i in range(1, n + 1)]
    p, last = Cel(CELL, CELL), len(path) - 1
    for i, (x, y) in enumerate(path):
        skin = i > last * (1 - bare) if bare else i == last
        t = [k[ch] for ch in ('ffsS' if dark else 'FffS')] if skin and hand else sleeve
        p.dot(x, y, t[0]); p.dot(x + 1, y, t[1]); p.dot(x, y + 1, t[1]); p.dot(x + 1, y + 1, t[2])
    part(c, p, line)


def shoe(p, k, x, y, back, side=0, wide=3):
    """A shoe two rows high, its sole on row `y`; `side`: its toe to the right."""
    a, b = (k['K'], k['K']) if back else (k['M'], k['K'])
    p.rect(x, y - 1, x + wide - 1, y, a)
    p.dot(x + wide - 1, y - 1, b)
    if wide > 3 and not back:
        p.dot(x, y - 1, k['u']); p.dot(x + wide - 1, y, b)
    if side:
        p.dot(x + wide, y, b)


def legs_front(c, k, width, top, step, back):
    """Two legs side by side, seen from the front or the back, the one on our left lit. `step` is None to stand, or 0 to 5 of a walk."""
    w = width // 2
    x0, x1 = MID - width // 2, MID + width // 2 - w
    lift = {None: (0, 0), 0: (0, 1), 1: (0, 1), 2: (0, 2), 3: (1, 0), 4: (1, 0), 5: (2, 0)}[step]
    for x, up, right in sorted(((x0, lift[0], 0), (x1, lift[1], 1)), key=lambda leg: -leg[1]):  # the one that stands before the one that swings
        p = Cel(CELL, CELL)
        foot = FOOT - up
        for y in range(top, foot - 1):
            thin = w > 4 and y >= foot - 3  # drawn in at the ankle
            a, b = x + (thin and not right), x + w - 1 - (thin and right)
            p.rect(a, y, b, y, k['c'])
            p.rect(b - right, y, b, y, k['d'])
            if not right:
                p.dot(a, y, k['C'])
        if up:
            p.c = np.where(p.a, k['d'], p.c)
        p.rect(x, foot - 1, x + w - 1, foot, k['K'] if back or up else k['M'])
        if not (back or up):
            p.rect(x, foot - 1, x + 1, foot - 1, k['u'])
        p.rect(x + w - 1, foot - 1, x + w - 1, foot, k['K'])
        part(c, p, k['D'])
    c.rect(x0, top, x0 + width - 1, top, k['c'])
    c.rect(x0 + width - 2, top, x0 + width - 1, top, k['d'])


# The stride seen from the side, in the three moments of a step (rows from the hip, their first column): the leg that stands, its foot going back
# by the 4 px the ground does (`stride` in the json), heel first; then the one that swings, off its toe, under them, its knee before the other.
FORE = [(['ccc......', 'cccc.....', '.ccc.....', '..ccc....', '..ccc....', '...ccc...', '....MMMK.', '....MMM..'], -1),
        (['ccc..', 'cccc.', '.ccc.', '.ccc.', '.ccc.', '.ccc.', '.MMM.', '.MMMK'], -2),
        (['..ccc', '..ccc', '.cccc', '.ccc.', '.ccc.', 'ccc..', 'MMM..', 'MMMK.'], -4)]
HIND = [(['....ccc', '....ccc', '...ccc.', '..cccc.', '.cccc..', '.ccc...', 'MMM....', '.MM....'], -7),
        (['...ccc.', '...cccc', '...cccc', '..cccc.', 'MMccc..', 'MMK....'], -6),
        (['ccc...', 'cccc..', '.cccc.', '..ccc.', '..ccc.', '..ccc.', '.MMMK.'], -2)]


def legs_side(c, k, width, top, step):
    near = {ch: k[ch] for ch in 'cMK'}
    far = {'c': k['d'], 'M': k['K'], 'K': k['K']}
    if step is None:
        still = ['ccc.'] * 6 + ['MMK.', 'MMMK']
        order = [((still, 0), far), ((still, -3), near)]
    else:
        order = [(HIND[step % 3], far), (FORE[step % 3], near)] if step < 3 else [(FORE[step % 3], far), (HIND[step % 3], near)]
    longer = FOOT + 1 - top - 8  # than the legs above, which have eight rows
    for (rows, dx), tones in order:
        rows = rows[:1] * (longer + 1) + rows[1:] if longer >= 0 else rows[:1] + rows[1 - longer:]
        part(c, shape(rows, MID + dx, top, tones), k['D'])
    c.rect(MID - width // 2 + 1, top, MID + width // 2 - 2, top, k['c'])


# Seated, by facing: the lap towards us and the shins under it; the thighs along and the shins down; the hips on the seat, from behind.
# A skirt falls over it all. The hips are SEAT rows higher than a standing person's: whoever seats them puts row 31 on the seat.
SEAT, LAP = 3, 31
SAT = [['.CCccc.cccdd.', 'CCccccDccccdd', 'CcccddDccccdD', '.dddd...dddD.', '.cccd...cccd.', '.MMMM...MMMK.', '.MMMK...MMKK.'],
       ['CccccccccC..', 'cccccccccccc', 'ddddddddcccc', '........dccc', '........dccc', '........MMMK', '........MMMMK'],
       ['.CccccccccdD.', '.cccccccccdD.', '..ddddddddD..']]
SAT_SKIRT = [['.CCCccccccdd.', 'CCcccccccccdd', 'CCccccccccddD', '.CcccdccccdD.', '.CccddcccddD.', '.dcddccccdDD.', '..MMM...MMK..'],
             ['CCcccccccC..', 'Cccccccccccc', 'dcccccccccccd', '.ddddddccccd', '......dcccdD', '......dccddD', '.......MMMMK'],
             ['.CccccccccdD.', 'CccccccccccdD', '.ddddddddddD.']]
MUG = (['.WWw.', '.Tttu', '.Ttuu', '..uU.'], (1, 2))


def seated(who, facing, f):
    """The four frames of somebody seated: at rest, a breath, then their `sit`: 'mug' (lifted, savoured) or 'talk' (a hand opened)."""
    b, kind = BUILDS[who['build']], who['sit']
    d, up = (0, 1, 0, 0)[f], f > 1
    ls, _, rs, _ = b['arms']
    ss = (b['side'][0][0] + b.get('lean', 0), b['side'][0][1])
    y = ls[1] - SEAT
    if facing == 1:
        near = [ss, (24, y + 4), (30, y + 3)]
        if up:
            near = [ss, (25, y + 3), (30, y - 4)] if kind == 'mug' else [ss, (26, y + 2), (32, y - 1 - (f == 3))]
        pose = {'l': [(ss[0] + 2, ss[1]), (26, y + 4 + SEAT), (31, y + 4 + SEAT)], 'r': [(x, q + SEAT) for x, q in near]}
    elif facing == 0:
        l, r = [ls, (ls[0], y + 4 + SEAT), (21, y + 5 + SEAT)], [rs, (rs[0] + 1, y + 4 + SEAT), (26, y + 5 + SEAT)]
        if up:
            r = [rs, (rs[0] + 2, y + 3 + SEAT), (27, y - 3 + SEAT)] if kind == 'mug' else [rs, (rs[0] + 3, y + 3 + SEAT), (rs[0] + 5, y - 1 + SEAT - (f == 3))]
        pose = {'l': l, 'r': r}
    else:
        l, r = [ls, (ls[0] - 1, y + 3 + SEAT), (ls[0], y + 5 + SEAT)], [rs, (rs[0] + 1, y + 3 + SEAT), (rs[0], y + 5 + SEAT)]
        if up:
            r = [rs, (rs[0] + 2, y + 2 + SEAT), (rs[0] + (1 if kind == 'mug' else 4), y - 2 + SEAT - (f == 3))]
        pose = {'l': l, 'r': r}
    low = lambda pts: [(x, q + d - SEAT) for x, q in pts]
    return {'sit': True, 'down': d, 'l': low(pose['l']), 'r': low(pose['r']), 'glad': up and kind == 'talk', 'face': 'shut' if kind == 'mug' and f == 3 else None,
            'things': [('mug', 'r', 1)] if kind == 'mug' and facing != 2 else [], 'front': 'r' if up and facing == 0 else None}


def chat(who, facing, f):
    """What somebody with no `task` of their own does with their hands: a breath, then one opened in talk (from behind, to the chin)."""
    still, ss = poses(who)[facing][f % 2], BUILDS[who['build']]['side'][0]
    if f < 2:
        return still
    _, _, rs, _ = BUILDS[who['build']]['arms']
    hand = {0: [rs, (rs[0] + 3, rs[1] + 2), (rs[0] + 4, rs[1] + 1 - f)], 1: [ss, (ss[0] + 5, ss[1] + 3), (ss[0] + 10, ss[1] + 3 - f)],
            2: [rs, (rs[0] + 2, rs[1] + 1), (rs[0] + 1, rs[1] - f)]}[facing]
    kept = [t for t in who.get('held', {}).get(facing, ()) if t[1] != 'r']
    return {**still, 'down': 0, 'l': poses(who)[facing][0]['l'], 'r': hand, 'things': kept, 'glad': f == 3, 'face': None}


def sway(rows, by):
    """A hem a pixel to one side: the last three rows lean, the fold with them."""
    if not by:
        return rows
    return [r if i < len(rows) - 3 else ('.' + r[:-1] if by > 0 and r[-1] == '.' else r[1:] + '.' if by < 0 and r[0] == '.' else r) for i, r in enumerate(rows)]


def stride(rows):
    """A hem pulled wide by a step: its last rows a pixel longer before and behind."""
    out = []
    for i, r in enumerate(rows):
        cloth, half = r.strip('.'), len(r.strip('.')) // 2
        out.append((cloth if i < len(rows) - 3 else cloth[:half] + cloth[half - 1:half + 1] + cloth[half:]).center(len(r) + 2, '.'))
    return out


def draw(who, facing, pose):
    """One frame. `pose`: down (the breath, in rows), step (of a walk or None), l and r (each arm's points), face, head [dx, dy], and what is held."""
    b, k = BUILDS[who['build']], key(who)
    c = Cel(CELL, CELL)
    down, step, sit = pose.get('down', 0), pose.get('step'), pose.get('sit')
    row, neck = set_on(who), NECK + b['neck']
    if sit:  # typed SEAT rows higher than somebody who stands; the hips on the seat
        stand = row
        row = lambda y: stand(y + SEAT) + LAP - stand(HIP)
        neck -= SEAT
    top = row(neck) + down
    ups = b['up'][facing]
    ups = stretch(ups, row(neck + len(ups) - 1) - row(neck) + 1)
    pose = {**pose, **{h: [(x, row(y - down) + down) for x, y in pose[h]] for h in 'lr' if pose.get(h)}}

    def cloth(rows, y):
        """Something worn, typed from row `y` on: its rows, and where they begin."""
        return stretch(rows, row(y + len(rows) - 1) - row(y) + 1), row(y)
    sleeve = [k[ch] for ch in who.get('sleeve', 'Aab')]
    line = k[who.get('line', 'B')]
    bare = who.get('bare', 0)
    draw_arm = lambda pts, dark=False: limb(c, k, pts, [k[ch] for ch in who.get('sleeve', 'Aab')[1:] + who.get('line', 'B')] if dark else sleeve, line, bare, True, dark)
    held = who.get('held', {})

    def thing(hand, over):
        """What a hand holds, its grip on the hand's own pixel."""
        for name, at, front in pose.get('things', held.get(facing, ())):
            if at == hand and front == over:
                rows, (gx, gy) = MUG if name == 'mug' else who['props'][name][:2]
                x, y = (pose[hand][-1] if hand in 'lr' else (MID, top))
                part(c, shape(rows, x - gx, y - gy, k), INK)

    # behind the body
    if facing == 1:
        thing('l', 0)
        if pose.get('l'):
            draw_arm(pose['l'], True)
        thing('l', 1)
    if facing == 2:
        for h in 'lr':
            thing(h, 0)
    behind = pose.get('behind', who.get('behind', {}).get(facing))
    if behind:
        rows, y = cloth(behind[2], neck + behind[1])
        part(c, shape(rows, MID + behind[0], y + down, k), INK)
    # what stands, or sits
    if sit:
        rows = (SAT_SKIRT if 'skirt' in b else SAT)[facing]
        if b.get('skirt') and b['skirt'][facing] in (ROBE, ROBE_S):
            rows = [r.translate(str.maketrans('CcdD', 'AabB')) for r in rows]
        part(c, shape(rows, MID - 6 + 2 * (facing == 1), LAP, k), k['D'])
    elif 'skirt' in b:
        rows, going = b['skirt'][facing], step in (0, 1, 3, 4)
        rows = stretch(rows, FOOT - row(FOOT - len(rows)))
        bottom = FOOT - 1 - b.get('short', 0) - going  # a step lifts the hem off the shoes
        lift = {None: (0, 0), 0: (0, 1), 1: (0, 1), 2: (0, 0), 3: (1, 0), 4: (1, 0), 5: (0, 0)}[step]
        if facing == 1:
            for i, f in enumerate(((-6, 3), (-5, 0), (-1, -4), (-2, -1))[3 if step is None else step % 3]):
                shoe(c, k, MID + f, FOOT - (step is not None and i == 0), i == 0, 1)
            rows = stride(rows) if going else rows
        else:
            feet = ((MID - 4, lift[0]), (MID + 1, lift[1]))
            for x, up in feet:
                shoe(c, k, x, FOOT - up, up)
                if b.get('short'):
                    c.rect(x, bottom, x + 2, FOOT - 2 - up, k['f'])
            rows = sway(rows, {0: -1, 1: -1, 3: 1, 4: 1}.get(step, 0))
        part(c, shape(rows, MID - wide(rows) // 2, bottom + 1 - len(rows), k), k['D'])
    else:
        width, y = b['legs'][0], row(b['legs'][1])
        if facing == 1:
            legs_side(c, k, width, y, step)
        else:
            legs_front(c, k, width, y, step, facing == 2)
    low = who.get('low', {}).get(facing)
    if low and not sit:
        rows, y = cloth(low[2], NECK + low[1])
        c.map(MID + low[0], y, rows, k)
    # what breathes
    part(c, shape(ups, MID - (wide(ups) + (facing == 1)) // 2, top, k), k['D'])
    over = who.get('over', {}).get(facing)
    if over:
        rows, y = cloth(over[2], neck + over[1])
        c.map(MID + over[0], y + down, rows, k)
    raised = []
    thing('c', 0)
    if facing != 1:
        for h in 'lr':
            if pose.get(h) is None:
                continue
            if min(p[1] for p in pose[h]) < top or pose.get('front') == h:
                raised.append(h)
                continue
            if facing == 0:
                thing(h, 0)
            draw_arm(pose[h])
            if facing == 0:
                thing(h, 1)
    # the head
    dx, rows = who['head'][facing] if isinstance(who['head'][facing], tuple) else (0, who['head'][facing])
    if facing == 0:
        rows = patched(who.get('heads', {}).get(pose.get('face'), rows), who.get('faces', {}).get(pose.get('face'), ()))
    if pose.get('glad') and facing != 2:
        rows = patched(rows, who['grin']) if 'grin' in who and facing == 0 else glad(rows, facing)
    hx, hy = pose.get('head', (0, 0))
    lean = who.get('lean', b.get('lean', 0)) if facing == 1 else 0
    x = MID - (wide(rows) + 1) // 2 + dx + hx + lean
    y = top - len(rows) + hy + who.get('drop', 0)
    h = shape(shut(rows) if pose.get('face') == 'shut' and facing != 2 else rows, x, y, k)
    h.c = tidy(h.c, h.a & (h.c // 8 == k['h'] // 8))
    part(c, h, INK)
    for h in raised:
        thing(h, 0)
        draw_arm(pose[h])
        thing(h, 1)
    if facing == 1 and pose.get('r'):
        thing('r', 0)
        draw_arm(pose['r'])
        thing('r', 1)
    for x, y, rows in pose.get('more', ()):
        c.map(x, row(y + len(rows) - 1) - len(rows) + 1, rows, k)
    mend = who.get('mend', {}).get(facing)
    if mend:  # a patch: what they wear (`A`) is another cloth there, tone for tone, whatever the arm does
        x, y, w, h, ramp = mend
        was, yy, xx = C(who['A'][0], 0), *np.mgrid[0:c.h, 0:c.w]
        m = (xx >= MID + x) & (xx < MID + x + w) & (yy >= neck + y + down) & (yy < neck + y + down + h) & (c.c // 8 == was // 8)
        c.c = np.where(m, c.c - was + C(ramp, 0), c.c)
    c.c[FOOT + 1:] = -1
    c.softly()
    for x, y, rows in pose.get('air', ()):  # steam, a word, a note: no line round it
        c.map(x, row(y), rows, k)
    return c


def patched(rows, patches):
    """The same face with some of its rows drawn anew: (x, y, rows) each."""
    out = [list(r) for r in rows]
    for x, y, new in patches:
        for j, r in enumerate(new):
            for i, ch in enumerate(r):
                if ch != '.':
                    out[y + j][x + i] = ch
    return [''.join(r) for r in out]


def shut(rows):
    """The same face with its eyes closed: the brow comes down on the lid, the lower pixel stays."""
    out = [list(r) for r in rows]
    for j, r in enumerate(rows):
        for i, ch in enumerate(r):
            if ch in 'e^' and j + 1 < len(rows) and i < len(rows[j + 1]) and rows[j + 1][i] == 'e':
                out[j][i] = 'f'
    return [''.join(r) for r in out]


def glad(rows, side=0):
    """Most are typed without a mouth: glad, a smile comes, in the breath of shade a mouth is. Where one is typed its corners go
    up (in profile the one we see); with a beard round it, it is left to the eyes. Who has a `grin` of their own shows that."""
    j = max((j for j, r in enumerate(rows) if 'm' in r), default=0)
    eyes = max((j for j, r in enumerate(rows) if 'e' in r), default=0)
    if not j and eyes and len(rows) > eyes + 2:
        l, r = rows[eyes].find('e'), rows[eyes].rfind('e')
        smile = [(l - 1, eyes + 1, ['m']), (l, eyes + 2, ['m'])] if side else [(l + 1, eyes + 1, ['m']), (r - 1, eyes + 1, ['m']), (l + 2, eyes + 2, ['m' * (r - l - 3)])]
        return patched(rows, smile) if all(rows[y][x + i] in 'FfsSpP' for x, y, m in smile for i in range(len(m[0]))) else rows
    ends = [rows[j].find('m') - 1, rows[j].rfind('m') + 1][:1 if side else 2]
    return patched(rows, [(x, j - 1, ['m']) for x in ends]) if j and all(rows[j - 1][x] in 'FfsSpP' for x in ends) else rows


def moved(points, dx, dy):
    """The hand (the last point) moved, the shoulder left."""
    return [*points[:-1], (points[-1][0] + dx, points[-1][1] + dy)]


def poses(who):
    """The twelve poses all share, by facing. A person's `rest` says where their hands are when they hold something."""
    b, out = BUILDS[who['build']], []
    ls, lh, rs, rh = b['arms']
    ss, sh = b['side']
    for facing in range(3):
        rest = who.get('rest', {}).get(facing, {})
        if facing == 1:
            l, r = rest.get('l', [(ss[0] + 2, ss[1]), (sh[0] + 3, sh[1])]), rest.get('r', [ss, sh])
        else:
            l, r = rest.get('l', [ls, lh]), rest.get('r', [rs, rh])
        still = {h for h in 'lr' if h in rest}
        row = []
        for f in range(4):
            d = (0, 1, 1, 0)[f]
            low = lambda p: p and [(x, y + d) for x, y in p]
            row.append({'down': d, 'l': low(l), 'r': low(r), 'face': 'shut' if f == 3 else None})
        for f in range(6):
            d, s = (0, 1, 0, 0, 1, 0)[f], (1, 1, 0, -1, -1, 0)[f]
            low = lambda p: p and [(x, y + d) for x, y in p]
            if facing == 1:
                nl = low(l) if 'l' in still else moved(low(l), 4 * s, -abs(s))
                nr = low(r) if 'r' in still else moved(low(r), -3 * s, -abs(s))
            else:
                nl = low(l) if 'l' in still else moved(low(l), (0, 0, -1)[s], (0, 0, -2)[s])
                nr = low(r) if 'r' in still else moved(low(r), (0, 0, 1)[-s], (0, 0, -2)[-s])
            row.append({'down': d, 'step': f, 'l': nl, 'r': nr, 'head': (0, who.get('bowed', 0))})
            if f % 2 and 'rolls' in who:  # a wheel turns as it goes
                row[-1]['things'] = [(who['rolls'][name], h, over) for name, h, over in who['held'].get(facing, ())]
        hand, held = giving(who, facing), list(who.get('held', {}).get(facing, ()))
        for f in range(2):
            if hand == 'near' and any(t[1] == 'r' for t in held):  # what they hold goes out with the hand
                row.append({'l': l, 'r': moved(r, 1 + f, -f)})
                continue
            nr = [ss, (ss[0] + 6 + 3 * f, ss[1] + 3 - f)] if hand == 'near' else [ls, (ls[0] - 2 - 2 * f, ls[1] + 1 - f)] if hand == 'l' else [rs, (rs[0] + 2 + 2 * f, rs[1] + 1 - f)]
            h = 'r' if hand == 'near' else hand
            kept = [t for t in held if t[1] != h] + ([(who['gives'], h, 0)] if 'gives' in who and facing != 2 else [])
            row.append({'l': l, 'r': r, h: nr, 'things': kept})
        out.append(row)
    return out


def giving(who, facing):
    """The hand that gives: the right one as the hero's (on the left of the picture from the front), unless it holds something."""
    if facing == 1:
        return 'near'
    first = 'lr' if facing == 0 else 'rl'
    busy = {h for _, h, _ in who.get('held', {}).get(facing, ())}
    return who.get('give', first[1] if first[0] in busy else first[0]) if facing == 0 else (first[1] if first[0] in busy else first[0])


PILLOW = 24, 18  # a head on a pillow (abed.png): its cell, the middle of it MID's, its chin on the last row
ABED = 8         # how many of them a line, their eyes open, then shut


def asleep(rows):
    """Their eyes shut, each lid a line: a dot would still look at you."""
    out = [list(r) for r in shut(rows)]
    for j, r in enumerate(out):
        eyes = [i for i, ch in enumerate(r) if ch == 'e']
        for i in eyes:
            for side in (-1, 1):
                if r[i + side] == 'W' and out[j - 1][i + side] in 'Wf':  # a goblin's, with their whites
                    r[i + side], out[j - 1][i + side] = 'e', 'f'
            side = -1 if i < sum(eyes) / len(eyes) else 1
            if r[i + side] in 'FfsSpP' and r[i - side] != 'e':
                r[i + side] = 'e'
    return [''.join(r) for r in out]


NIGHTCAP = ['....cc3cd.....', '..cc33cd2dd...', '.cc33cd22ddv..', '.c33cd22ddvvv.', 'c33cd22ddv1vv.', '3333222222.1vv', '.222211111..1v', '............33']  # striped, its end hanging, a tuft on it


def pillowed(who, eyes=None):
    """Their head by itself, from the front; what of a beard hangs under the chin goes under the covers. What they take off for
    the night is patched out (`abed`), and who wears a hat has a `nightcap`: the row its band is on, the hat gone from there up."""
    k, c = key(who), Cel(*PILLOW)
    dx, rows = who['head'][0] if isinstance(who['head'][0], tuple) else (0, who['head'][0])
    rows = patched(patched(who.get('heads', {}).get(eyes, rows), who.get('faces', {}).get(eyes, ())), who.get('abed', ()))
    band, ramp = who.get('nightcap', (-1, 'ivory'))
    head = shape(['.' * wide(rows) if j <= band else r for j, r in enumerate(asleep(rows) if eyes == 'shut' else rows)], MID - (wide(rows) + 1) // 2 + dx, 0, k)
    head.c = tidy(head.c, head.a & (head.c // 8 == k['h'] // 8))
    x, y = PILLOW[0] // 2 - MID, PILLOW[1] - len(rows) + who.get('drop', 0)
    c.put(head, x, y)
    if band >= 0:
        under = np.nonzero(head.a[band + 1])[0]
        cap = Cel(*PILLOW)
        cap.map((under.min() + under.max()) // 2 - 5 + x, band - 6 + y, NIGHTCAP, {'c': C('ivory', 4), 'd': C('ivory', 3), 'v': C('ivory', 2), **{str(t): C(ramp, t) for t in range(1, 4)}})
        part(c, cap, C(ramp, 0))
    c.softly()
    return c


def laid(who, f):
    """Flat on the ground under what fell on them, their head up (a look's `lies`): the far arm out, the body, the head, the arm they lean on."""
    k, c = key(who), Cel(CELL, CELL)
    for name, (x, y, rows) in who['lies'].items():
        if name == 'head':
            y, rows = y + f, shut(rows) if f else rows
        part(c, shape(rows, x, y, k), INK)
    c.softly()
    return c


def person(who):
    rows = [[draw(who, facing, p) for p in row] for facing, row in enumerate(poses(who))]
    if 'task' in who:
        still = poses(who)[0][0]
        for p in who['task']:
            d = p.get('down', 0)
            rows[0].append(draw(who, 0, {**still, **{h: still[h] and [(x, y + d) for x, y in still[h]] for h in 'lr'}, **p}))
    for facing, breath in enumerate(poses(who)):
        if 'turns' in who and facing == 1:  # a well's crank, once round
            rows[1] += [draw(who, 1, {**breath[f % 2], 'things': [], 'head': (f // 2, 0), 'l': None, 'r': [breath[0]['r'][0], (26, 31), at]}) for f, at in enumerate(who['turns'])]
        elif 'task' not in who:
            rows[facing] += [draw(who, facing, chat(who, facing, f)) for f in range(4)]
        rows[facing] += [Cel(CELL, CELL)] * (16 - len(rows[facing]))
        rows[facing] += [draw(who, facing, {**p, 'glad': True}) for p in breath[:4]]
        rows[facing] += [draw(who, facing, {**p, 'face': 'shut', 'head': (0, 1)}) for p in breath[:2]]
        if 'sit' in who:
            rows[facing] += [draw(who, facing, seated(who, facing, f)) for f in range(4)]
        if 'salute' in who:  # one of the crown's, to the crown
            rows[facing].append(draw(who, facing, {**breath[0], **who['salute'][facing]}))
    if 'lies' in who:
        rows[0] += [laid(who, f) for f in range(2)]
    if 'blow' in who:  # one who leads the company into a camp
        rows[0] += [draw(who, 0, {**poses(who)[0][0], **p}) for p in who['blow']]
    if 'dye' in who:  # the crown's cloth, when it isn't red
        for cel in sum(rows, []):
            dyed(cel, 'red', who['dye'])
    return rows


if __name__ == '__main__':
    from folk_guard import GUARD
    from folk_looks import WHO
    from folk_quarter import QUARTER
    WHO.update(GUARD)
    WHO.update(QUARTER)
    for name in sorted(n[:-3] for n in os.listdir(os.path.dirname(os.path.abspath(__file__))) if n.startswith('folk_home_')):  # those of the homes, a file a group of houses
        WHO.update(__import__(name).HOMES)
    named = [n for n in sys.argv[1:] if n in WHO] or list(WHO)
    for name in named:
        cels = person(WHO[name])
        for cel in sum(cels, []):
            a = cel.a
            assert not (a[0].any() or a[-1].any() or a[:, 0].any() or a[:, -1].any()), name + ' touches the border of its cell'
        grid(os.path.join(HERE, name), cels, worn())
    heads = [[pillowed(w), pillowed(w, 'shut')] for w in WHO.values()]
    heads += [[Cel(*PILLOW)] * 2] * (-len(heads) % ABED)
    grid(os.path.join(HERE, 'abed'), [sum(heads[i:i + ABED], []) for i in range(0, len(heads), ABED)], worn())
    facts = {n: {'build': w['build'], 'task': 4, 'fps': 4, 'stride': 4, **({'sit': 4} if 'sit' in w else {}), **({'lies': 2} if 'lies' in w else {}), **({'salute': 1} if 'salute' in w else {}), **({'blow': 2} if 'blow' in w else {}), **({'chat': True} if 'task' not in w else {})} for n, w in WHO.items()}
    with open(os.path.join(HERE, 'folk.json'), 'w', encoding='utf-8') as out:
        out.write('{\n' + ',\n'.join('  %s: %s' % (json.dumps(n), json.dumps(facts[n])) for n in facts) + '\n}\n')
    print(len(named), 'people')
