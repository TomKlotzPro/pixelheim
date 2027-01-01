"""The owl that goes with the hero, at its five ages: a ball of down with feet; a young one, half its down gone; a slim horned one, a few of whose
speckles are stars; one with the constellations on its long feathers; the night itself, in a cloak of it, with the moon's ring in its tail. The wild one (owl.py) grown solid: a body in clay (clay.py), its heads
placed by hand, and wings worked out feather by feather, so that it can be turned as one likes. It never walks: what the others walk, it flies, low.
`python pet_owl.py OUT.png brown [age ...]`: every frame in that coat, large."""
from functools import lru_cache

import numpy as np
from clay import Clay, Joint, Skin
from kit import *

CELLS = (32, 48, 48, 72, 96)
STRIDES = (5, 6, 7, 8, 9)  # its feet are off the ground: this only says how fast its wings beat
COATS = ('brown', 'snowy', 'ash')
MORE = (('fly', 6, 10, True),)  # what it does beside what they all do (pets.ACTS)
FPS = {'sit': .8}  # its head turns, and stays there a while
FLOOR = {32: 26, 48: 38, 72: 60, 96: 82}
NIGHT = 'midnight'
BODY = {2: (9, 28), 3: (14, 35), 4: (21, 49)}  # without what its tail holds (pets.py)
YAW, STANDS = .62, .98  # towards us, in the air and on its feet; away it is turned as much the other way

# Its matter, coat by coat: the ramp of its back and its first tone, that of its breast and its first tone, and what its bars, its face and its feet are.
BACK = {'brown': ('chestnut', 0), 'snowy': ('pallor', 1), 'ash': ('pelt', 0)}
BREAST = {'brown': ('pale', 1), 'snowy': ('pallor', 2), 'ash': ('ash', 2)}
DOWN = {'brown': ('canvas', 1), 'snowy': ('pallor', 1), 'ash': ('ash', 1)}  # what it wears before its feathers
CHICK = {'brown': (('canvas', 3), ('canvas', 5)), 'snowy': (('pallor', 3), ('snow', 5)), 'ash': (('ash', 3), ('pallor', 5))}  # and its face then
BAR = {'brown': C('cocoa', 1), 'snowy': C('pallor', 1), 'ash': C('soot', 0)}
FACE = {'brown': (('hide', 2), ('hide', 3), ('pale', 2), ('pale', 3), ('pale', 4)), 'snowy': (('pallor', 2), ('pallor', 3), ('pallor', 4), ('pallor', 5), ('snow', 5)),
        'ash': (('pelt', 2), ('ash', 3), ('ash', 4), ('ash', 5), ('pallor', 5))}


@lru_cache(None)
def dress(coat, down=0):
    """The letters of its heads: 1-5 its feathers from dark to light (`down`: still all down, or its crown), a-e its face, x a bar, y Y o its eyes,
    k their middle, n N its beak."""
    ramp, first = BACK[coat]
    k = {str(t + 1): C(ramp, first + t) if down < .5 or down < 1 and t < 4 else C(DOWN[coat][0], DOWN[coat][1] + t - (down < 1)) for t in range(5)}
    k.update({c: C(*FACE[coat][n]) for n, c in enumerate('abcde')})
    if down == 1:
        k.update({str(t + 1): C(DOWN[coat][0], DOWN[coat][1] + t - (coat == 'brown')) for t in range(5)})
        k.update({c: C(*CHICK[coat][n]) for n, c in enumerate('cd')})
        k.update(n=C('hide', 2), N=C('hide', 3))
    k.update({c: (C('amber', t), C('amber', t)) for c, t in zip('oyYL', (2, 3, 4, 5))})
    return dict(dict(n=C('jet', 2), N=C('soot', 3)), **k, k=INK, x=BAR[coat], s=C('tar', 2), t=C('ivory', 2), T=C('ivory', 3))


def shut(rows, by):
    """Its eyes closed (`by` 1) or half closed: a lid of its face's own colour comes down over them, dark where it ends."""
    art = [list(r) for r in rows]
    for x in range(max(map(len, rows))):
        eye = [y for y, r in enumerate(art) if x < len(r) and r[x] in 'kyYosL']
        for n, y in enumerate(eye):
            if by == 1 or n < len(eye) - 1 - (len(eye) > 2):
                art[y][x] = 'k' if by == 1 and n == len(eye) - 1 else 'b'
    if by == 1:  # nothing to frown at
        art = [[{'x': '3'}.get(ch, ch) if y > 3 else ch for ch in r] for y, r in enumerate(art)]
    return [''.join(r) for r in art]


# Its heads: going right and turned to us, full face, and from behind; then where its neck enters.
HEADS = (
    dict(quarter='''
....44554....
..445555544..
.4455555dd44.
.445ddddddddd
4455dskddskdd
4445dkkddkkdd
.4444dddNdddc
.3444cddndddc
..3344cdddc..
...3333333...''', front='''
....44554....
..445555544..
.445dd5dd544.
.4ddddddddd4.
44dskdddskd43
44dkkdddkkd43
.44dddNddd43.
.344ddnddc33.
..334cddc33..
...3333333...''', back='''
....44554....
..445555544..
.44555555544.
.44555555444.
4455555554443
4445555544443
.44444444433.
.34444444333.
..333433333..
...3333333...''', at=(6, 9)),
    dict(quarter='''
...5...5..5..
...45.555.5..
..34455554444
.344455544443
.3444dddcdddd
3444dyYyxyYyd
3444dykyNykyd
.344ddyyNyydc
.3334cddNddc.
..23333cnc3..
...22333322..''', front='''
..5...5..5...
..45.555.54..
..3444554443.
.34445544443.
.34dddcdddc3.
34dyYyxyYyd33
34dykyNykyd33
.3ddyyNyydd3.
.33cddNddc33.
..233cnc332..
...22333322..''', back='''
..5...5..5...
..45.555.54..
..3445555443.
.34445554443.
.34445554433.
3444455444433
3444444444333
.34443444333.
.33344433332.
..233333322..
...22222222..''', at=(6, 10)),
    dict(quarter='''
...xx.....xx.
...x4.....4x.
...xx4...4xx.
...3x4...4x3.
..34x44444x3.
.3344xx4xxee3
.334dexxxedd3
3334dyYxYydb3
3333dYkeNkYb3
3333bdyeNydb2
.3333bbenbb2.
..3323bbnb2..
...22333322..''', front='''
..xx.....xx..
..x4.....4x..
..xx4...4xx..
..3x4...4x3..
..3x44444x3..
.3eexx4xxee3.
.3ddexxxedd3.
3bdyYxxYydb32
3bdYkeNekYb32
3bbdyeNeydb22
.3bbbeNebbb2.
..33bbnbb32..
...22333322..''', back='''
..xx.....xx..
..x4.....4x..
..xx4...4xx..
..3x4...4x3..
..3x44544x3..
.33444544433.
.34434454443.
3344444544333
3343454434333
3334444443432
.33343443332.
..333333322..
...22222222..''', at=(6, 12)),
    dict(quarter='''
.xx...........xx.
.xx4.........4xx.
..xx4.......4xx..
..3xx44444444xx..
..34xx44544xxx3..
.3344xxx4xxxeee3.
.3344eexxxxeedd3.
33344dyYYxxyYYdb3
33343dyYkeNyYkdb3
33343dyykeNyykdb3
33333bdooeNeoobx2
.3333xbbbennebbx2
.32233xxbbnbbxx2.
..32222xxxxxx22..
...222223332222..''', front='''
xx...........xx..
xx4.........4xx..
.xx4.......4xx...
..xx44444444xx...
..3xxx4454xxx33..
.3eeexx4xxeee33..
.3ddeexxxeedd33..
3bdYYyxxxYYydb33.
3bdYkyeNeYkydb33.
3bdykyeNeykydb33.
3xbdooeNeoodbx32.
.3xbbbeNebbbx32..
.32xxbbnbbxx322..
..322xxxxxx222...
...22223332222...''', back='''
xx...........xx..
xx4.........4xx..
.xx4.......4xx...
..xx44444444xx...
..3444555444433..
.33444554444333..
.334445544443333.
3344344544434333.
3344444434444333.
3334344444434432.
.333344444333322.
.33334344433322..
..333333333222...
...2222222222....''', at=(8, 13)),
    dict(quarter='''
.xx................xx...
.xxx..............xxx...
..xx4............4xx....
..xxx4..........4xxx....
...xxx44..44...4xxx.....
...34xxx44444444xxx.....
..3444xxx444544xxx3.....
.33444exxxx444xxxxee3...
.3344eeddxxxx4xxxdddd3..
33344eedddddxxxxxddddd3.
33344eedoooodxxxoooodd3.
33334edoYYYYoxxoYYYYod3.
33343ddoYLkkYoNoYLkkob3.
33334bdoYYkkYoNoYYkkob3.
33343bddoYYYYNeNYYYodb2.
33333bbddooooNeNooodbb2.
.3333bbbdddbbNNnbddbx2..
.33233xbbbbbbbNnbbbx2...
..322332xxbbbbbbbxx2....
...22232222xxxxxx22.....
.....222223333322.......
.......22222222.........''', front='''
xx.........|.
xxx........|.
.xx4.......|.
.xxx4......|.
..xxx44....|4
..3xxx44444|4
..34xxx4445|4
.334eexxx44|5
.33eddxxxx4|4
33eeddddxxx|4
3bedoooodxx|x
3bdoYYYYoxx|x
3bdoYLkkYox|N
3bdoYYkkYoe|N
3bddoYYYYoN|e
33bbdoooobN|e
.3bbddddbbn|N
.3xbbbbbbbb|n
.32xxbbbbbx|b
..322xxxxxx|x
...22222333|3
.....222222|2''', back='''
xx.........|.
xxx........|.
.xx4.......|.
.xxx4......|.
..xxx44....|4
..3xxx44444|4
..344444444|4
.3344454444|4
.3344444444|4
33444444544|4
33444444444|4
33445444444|4
33444444444|4
33344444444|4
33344445444|4
33334444444|4
.3333344444|4
.3333333333|3
.3323333333|3
..322233333|2
...22222222|2
.....222222|2''', at=(11, 18)))
HEADS = tuple({name: rows if name == 'at' else [r[:12].replace('|', '') + r[12:] + r[10::-1] if '|' in r else r for r in rows.split('\n') if r.strip()] for name, rows in one.items()} for one in HEADS)


class Age:
    """Its measures, in pixels of its own sheet. `egg`: its body's half-axes (through, along, across); `stands`: how high its middle is on its feet,
    `lean`: how far it leans forward there; `neck`: how far up the body its head sits; `wing`: how far one reaches, `deep`: how broad one is;
    `tail`: how long; `leg`: how thick; `foot`: how wide apart; `down`: how much of its down it has left; `night`: how far over its long feathers the
    sky has come; `moon`: what its tail holds, the radius of its edge, that of what is cut out of it, and how far aside that lies."""
    night, moon = 0, None

    def __init__(self, **k):
        self.__dict__.update(k)


AGES = (
    Age(egg=(5.4, 5, 5.8), stands=5.8, lean=.12, neck=.42, wing=9, deep=6, tail=1.5, leg=1.1, foot=2.4, down=1),
    Age(egg=(4.6, 6, 5), stands=8, lean=.22, neck=.62, wing=14, deep=7.5, tail=4, leg=1.4, foot=2.2, down=.5),
    Age(egg=(4.8, 7.4, 5), stands=10, lean=.24, neck=.7, wing=17, deep=8.5, tail=5.5, leg=1.5, foot=2.3, down=0),
    Age(egg=(6.8, 10, 7.6), stands=13, lean=.24, neck=.72, wing=28, deep=13.5, tail=7, leg=2.3, foot=3.5, down=0, night=.6, moon=(9.5, 8.9, 3.8)),
    Age(egg=(9.8, 14.4, 10.8), stands=18.6, lean=.24, neck=.72, wing=42, deep=20, tail=9, leg=3, foot=5, down=0, night=.8, moon=(15, 12.6, 1.9)),
)

# A wing held open, in wings' lengths from the shoulder (forward, up, out): its wrist, its tip, and which way its feathers trail from it.
WIDE = ((.12, .12, .44), (-.10, .10, 1.), (-1, .05, 0))
HIGH = ((.04, .46, .26), (-.10, 1.02, .42), (-1, -.12, .12))
LOW = ((.18, -.12, .40), (.16, -.62, .70), (-1, .28, 0))
RISING = ((-.02, .34, .26), (-.46, .22, .58), (-.9, -.42, 0))
BACKED = ((-.06, .36, .20), (-.62, .62, .38), (-.9, -.40, .05))
FLUNG = ((.10, .42, .34), (.04, .72, .86), (-.86, -.52, 0))
LOWERED = ((.10, -.02, .40), (-.30, -.06, .92), (-1, 0, 0))


class Bird(Clay):
    def __init__(self, n, away, yaw=YAW):
        super().__init__(n, n, (n // 2 - 1, FLOOR[n]), -yaw if away else yaw)
        self.deep = .16
        self.spread = np.zeros((n, n), bool)  # what a wing held open covers of what stands behind it
        self.sky = np.zeros((n, n), bool)  # where its feathers are the night
        self.spots = np.zeros((n, n), bool)  # the pale speckles on its wings

    def limb(self, pts, radii, skin, smooth=True):
        super().limb(pts, [max(.55, r) for r in radii], skin, smooth)


def feathers(coat, a):
    """The matters of its clay: its back, its breast laid over the front of the same egg, a wing folded along its side, its tail, its legs."""
    (back, first), (breast, pale), bar = BACK[coat] if a.down < 1 else DOWN[coat], BREAST[coat] if a.down == 0 else (DOWN[coat][0], DOWN[coat][1] + 1), BAR[coat]

    def bib(clay, cel, m, v):
        """Its breast, on whatever of the egg looks forward: streaks down it, as many as there is room for."""
        at, n = clay.own(m)
        front = m & (n[..., 0] > (.05 if a.down < 1 else 9))
        tone = pale + sum((v > b).astype(int) for b in (-.3, .12, .6))
        cel.fill(front, breast, tone)
        if a.down:
            return
        col = np.floor((clay.lx + 60) / 3)
        streak = (np.mod(clay.lx + 60, 3) < 1) & (np.mod(clay.ly + 60 + 2 * np.mod(col, 2), 4) < 2)
        cel.c = np.where(front & streak & (n[..., 0] > .2), np.where(v > .1, C(breast, pale), bar), cel.c)
        cel.fill(front & (at[..., 1] > a.egg[1] * (.36 + .5 * (at[..., 2] / a.egg[2]) ** 2)) & (n[..., 0] > .3), FACE[coat][4][0], FACE[coat][4][1])  # its white bib

    def quills(clay, cel, m, v):
        """A folded wing: a row of pale spots over its shoulder, dark bars on its long feathers."""
        if a.down == 1:
            return
        long = clay.ly
        if a.night:
            dark = m & (long > a.egg[1] * (1.5 - 1.5 * a.night) + 2.2 * (np.mod(clay.lx + 60, 4) < 2))
            cel.fill(dark, NIGHT, (v > -.1).astype(int) + (v > .45))
            clay.sky |= dark & (clay.hand < 0)
            m = m & ~dark
        clay.spots |= m & (clay.hand < 0) & (np.mod(long, 4) < 1) & (long <= a.egg[1] * .55) & (np.mod(clay.lx + 40, 3) < 1)
        cel.shade(m & (np.mod(long, 4) < 1) & (long > a.egg[1] * .55), -1)
        cel.c = np.where(m & (np.mod(long, 4) < 1) & (long <= a.egg[1] * .55) & (np.mod(clay.lx + 40, 3) < 1), C(breast, pale + 2), cel.c)

    def bars(clay, cel, m, v):
        cel.shade(m & (np.mod(clay.ly, 3) < 1), -1)

    fluff, hem = (.9, 2.6) if a.down else None, (1.8, 4) if a.night > .7 else None
    return dict(body=Skin(back, first + 1, (-.2, .3, .74), rag=fluff, over=bib, line=1), wing=Skin(back, first + 1, (-.1, .42, .8), rag=hem, over=quills, line=0),
                tail=Skin(back, first, (-.1, .4), over=bars, line=0), leg=Skin(breast, pale, (.1, .72), line=0))


def wing(clay, root, side, pose, a, coat):
    """One held open, `pose` as WIDE: its skin sampled along it and across it, the nearest sample of a pixel telling which feather it is of."""
    (back, first), (breast, pale), bar = BACK[coat] if a.down < 1 else DOWN[coat], BREAST[coat] if a.down < 1 else DOWN[coat], BAR[coat]
    wrist, tip, trail = [np.array(p, float) * (1, 1, side) for p in pose]
    trail = trail / np.linalg.norm(trail)
    r, t = [q.ravel() for q in np.meshgrid(np.linspace(0, 1, int(a.wing * 6)), np.linspace(0, 1, int(a.deep * 6)), indexing='ij')]
    k = r[:, None]
    fore = 2 * k * (1 - k) * (2 * wrist - tip * .5) + k * k * tip  # through the wrist, half way
    end = np.sqrt(np.clip(1 - (np.clip(r - .55, 0, 1) / .45) ** 2, 0, 1))
    chord = (.80 + .28 * np.sin(np.pi * np.clip(r / .8, 0, 1))) * a.deep  # broad, and round at its end
    droop = .10 * a.deep * np.sin(np.pi * t)  # it is hollow beneath
    at = fore * a.wing + trail * ((.42 + (t - .42) * end) * chord)[:, None] + np.array((0, 1, 0)) * droop[:, None]
    v = (root.at + at @ root.r.T) @ clay.view.T
    x, y, z = np.round(clay.foot[0] + v[:, 0]).astype(int), np.round(clay.foot[1] - v[:, 1]).astype(int), v[:, 2]
    n = clay.w
    keep = (x > 0) & (y > 0) & (x < n - 1) & (y < n - 1)
    if a.deep > 7:  # its quills end apart at the tip
        keep &= ~((r + t * .25 > .98) & (t > .3) & (np.mod(t * chord + r * 3, 3.4) < 1.1))
    x, y, z, r, t = [q[keep] for q in (x, y, z, r, t)]
    order = np.argsort(z)
    own = np.full((n, n), -1)
    own[y[order], x[order]] = order
    m = own >= 0
    hole = ~m & (move(m, 1, 0) & move(m, -1, 0) | move(m, 0, 1) & move(m, 0, -1))  # a pixel no sample fell in, between two that were
    own = np.where(hole, np.maximum(move(own, 1, 0, -1), move(own, 0, 1, -1)), own)
    m, idx = own >= 0, np.clip(own, 0, None)
    deep, R, T = np.where(m, z[idx], -1e6), r[idx], t[idx]
    above = (np.cross(tip, trail) @ (clay.view[2] @ root.r)) * side < 0  # whether one sees it from above
    if above:
        tone = np.select([T < .16, T < .44], [3, 2], 1)
        bars = ((T > .6) & (T < .72) | (T > .9)) & (R < .66) | (np.mod(R * a.wing, 5) < 1.7) & (R >= .62) & (T > .3)
        code = np.array([C(back, first + q) for q in range(-1, 6)])[np.clip(tone - bars, -1, 4) + 1]
        spots = (np.abs(T - .40) < .05) & (np.mod(np.round(R * a.wing), 3) < 1) & (a.down == 0)
        code = np.where(spots, C(breast, pale + 2), code)
    else:
        tone = np.select([T < .2, T < .5], [3, 2], 2)
        bars = (T > .86) | (np.mod(R * a.wing, 5) < 1.5) & (R > .55) & (T > .35)
        code = np.array([C(breast, pale + q) for q in range(-1, 5)])[np.clip(tone - bars, -1, 3) + 1]
        code = np.where((np.abs(R - .5) < .06) & (T < .3) & (T > .08), bar, code)  # the dark comma at its wrist
    dark = (T > 1 - a.night + .07 * np.sin(R * a.wing * 1.3)) & (R > .24 - .3 * (T - .5))
    dark &= a.night > 0
    quill = np.mod(R * a.wing, 5) < 1.2
    code = np.where(dark, np.array([C(NIGHT, t) for t in range(4)])[np.clip((1 if above else 0) + (T < .6) - quill, 0, 3)], code)
    see = m & (deep > clay.z)
    clay.hand[see], clay.shine[see], clay.z[see] = code[see], -1, deep[see]
    clay.sky[see], clay.spots[see] = (dark & ~quill)[see], (above & (np.abs(T - .40) < .05) & (np.mod(np.round(R * a.wing), 3) < 1) & ~dark)[see]
    clay.spread |= see


TOES = {'small': ('TtT',), 'stand': ('TtT', 't.t'), 'reach': ('T.T.T', 'tTtTt', 'k.k.k')}


def body(clay, a, age, coat, away, lean=None, up=0., fwd=0., low=0., puff=0., head='quarter', eyes=0, nod=(0, 0), flip=False, wings=None, tail=0., feet=None, tuck=False):
    """All of it. `lean`: how far it leans forward (1.4: flat in the air); `up`: how high off the ground; `low`: how far it has settled on its feet;
    `head`: which of its faces, `flip`: turned the other way, `nod`: moved so far; `wings`: None folded, else how each is held, its right one
    first; `tail`: how far it is fanned; `feet`: where each is from the middle of its body (forward, up, out), None on the ground."""
    lean = a.lean if lean is None else lean
    f, u, s = a.egg
    trunk = Joint((fwd, a.stands + up - low, 0)).to(0, 0, 0, pitch=-lean)
    skins = feathers(coat, a)
    clay.ball(trunk, (f + puff, u - low * .3, s + puff), skins['body'])
    # Its tail, then its legs.
    root, end = trunk(-f * .55, -u * .72, 0), trunk(-f * .5, -u * .72 - a.tail, 0)
    if feet is None:
        end[1] = max(end[1], 1.)
    if a.tail > 2:
        for out in (-1, 0, 1):
            clay.limb([root, end + (0, .5 * abs(out), out * a.tail * (.14 + .4 * tail))], (s * .28, .7 + a.tail * .11), skins['tail'])
    for n, out in enumerate((1, -1)):
        hip = trunk(f * .05, -u * .62, s * .42 * out)
        if feet is None:
            foot = np.array((fwd * .4 + f * .22, .8, a.foot * out))
        else:
            ahead, below, wide = feet[n]
            foot = trunk.at + np.array((ahead, below, wide * out))
        if not tuck:
            clay.limb([hip, foot + (0, a.leg * .6, 0)], (a.leg * 1.25, a.leg), skins['leg'])
            rows = TOES['small' if a.egg[1] < 9 else 'stand' if feet is None else 'reach']
            clay.face(foot, rows, dress(coat), near=3, mid=(1 if len(rows[0]) == 3 else 2, 0))
    if wings is None:
        for out in (1, -1):
            if a.night:  # the long ones to the ground, or nearly
                last = age == 4
                meet = (.42 if last else .6) if away else 1  # from behind they meet, one over the other
                hem = trunk.at * (1, 0, 1) + (-f * (.95 if last else .5), 2.8 if last else 5, s * (1.42 if last else 1.1) * meet * out)
                clay.limb([trunk(f * .1, u * .52, s * .8 * out), trunk(-f * .15, -u * .05, s * (.95 if away else 1.1) * out), trunk(-f * .4, -u * .75, s * (.62 if away else 1.2) * out), hem],
                          (u * .26, u * .38, u * .39, u * (.25 if last else .2)), skins['wing'])
                continue
            clay.limb([trunk(f * .1, u * .5, s * .82 * out), trunk(-f * .3, -u * .1, s * .98 * out), trunk(-f * .72, -u * .74, s * .62 * out), trunk(-f * .82, -u * 1.12, s * .3 * out)],
                      (u * .24, u * .34, u * .2, .8), skins['wing'])
    neck = trunk(f * .12, u * a.neck, 0) + np.array((nod[0], nod[1], 0))
    if age == 4:
        clay.face(trunk(f * 1.1, u * .34, 0), CLASP, dress(coat), near=4, mid=(1, 1))
    clay.tail = clay.see(root)[:2], 'lies' if eyes == 2 else 'stands' if feet is None else 'flies'
    rows, (ax, ay) = HEADS[age][head], HEADS[age]['at']
    if eyes:
        rows = shut(rows, eyes)
    clay.face(neck, rows, dress(coat, a.down), near=30, flip=flip, mid=(max(map(len, rows)) - 1 - ax if flip else ax, ay))
    for out, held in zip((1, -1), wings or ()):
        wing(clay, trunk.to(f * .1, u * .42, s * .6 * out, pitch=lean * .85), out, held, a, coat)


CLASP = ('.YY', 'Yo.', 'Yo.', '.YY')  # what holds its cloak: a small gold moon


@lru_cache(None)
def heaven(n):
    """The stars of a cell, each with how it shines, and the lines of their constellations. They stay where they are: it is the bird that goes over them."""
    g, at, way = rng(5), [], np.zeros((n, n), bool)
    while len(at) < n * n // 62:
        x, y = (int(v) for v in g.integers(2, n - 2, 2))
        if all((x - p) ** 2 + (y - q) ** 2 > 26 for p, q in at):
            at.append((x, y))
    for k, (x, y) in enumerate(at):
        p, q = min(at[k + 1:] or at[:1], key=lambda o: (o[0] - x) ** 2 + (o[1] - y) ** 2)
        far = int(np.hypot(p - x, q - y))
        for t in range(2, far - 1) if far < 15 else ():
            way[round(y + (q - y) * t / far), round(x + (p - x) * t / far)] = t % 2 == 0
    return at, way


def skies(c, clay, i, out):
    """The night on its feathers, and by what stars: one in four out of breath at any moment, and all of them once it is down (`out`)."""
    at, way = heaven(clay.w)
    sky = clay.sky & (c.c != INK)
    c.c[way & sky] = C(NIGHT, 2 if out else 4)
    for k, (x, y) in enumerate(at):
        if not sky[y, x]:
            continue
        low = out or (k + i) % 4 == 0
        c.c[y, x] = C('amber', 3 if low else 5)
        if k % 3 == 0 and not low:
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                if sky[y + dy, x + dx]:
                    c.c[y + dy, x + dx] = C('amber', 3)
    shines = sky & ((c.c // 8 == RAMP['amber']) | way)
    c.glow[shines] = -1 if out else c.c[shines]


def behind(c, clay, a, coat):
    """What its tail has come to, behind it: two long feathers, a star in the end of each; or held between them the moon, a crescent, then the whole
    ring. When it stands that stands over its back, in the air it goes after it, and when it falls it goes out."""
    (x0, y0), how = clay.tail
    (back, first), free, n = BACK[coat], c.c < 0, clay.w
    if a.moon and how == 'lies':
        return
    if not a.moon:
        there = np.zeros_like(free)
        for up in (1, -1):  # together, then apart
            for t in np.linspace(0, 1, 30):
                x, y = round(x0 - 12.5 * t), round(y0 + (2 * t if how == 'flies' else 1 - t) + up * (.5 + 5 * max(0, t - .4) ** 1.2))
                for q in (0, up) if t < .9 else (0,):
                    if free[y + q, x]:
                        c.c[y + q, x], there[y + q, x] = C(back, first + (2 if up < 0 else 1)), True
            if free[y, x]:
                c.c[y, x] = c.glow[y, x] = C('amber', 5)
        edge = there
    else:
        big, less, aside = a.moon
        cx, cy = (clay.foot[0] - a.egg[2] * 1.05 - big * .45, clay.foot[1] - a.stands - big * .7) if how == 'stands' else (x0 - big * 1.05, y0 + big * .2)
        cx = max(cx, big + 3.5)
        dx, dy = clay.x - cx, clay.y - cy
        d = np.hypot(dx, dy)
        lit = free & (d <= big) & ((np.hypot(dx - .78 * aside, dy + .62 * aside) > less) | (a.night > .7) & (d > big - 1))
        off = np.abs(np.mod(np.arctan2(dy, dx) - np.arctan2(y0 - cy, x0 - cx) + np.pi, 2 * np.pi) - np.pi)
        held = free & ~lit & (d > big - 1) & (d <= big + 2.8 * (1 - off / (1.5 if a.night < .7 else 1.8)))
        c.fill(held, back, first + 1 + (np.mod(np.degrees(off), 20) < 13))
        c.c[lit] = c.glow[lit] = C('pale', 5)
        inner = lit & ~(move(lit, 1, 0) & move(lit, -1, 0) & move(lit, 0, 1) & move(lit, 0, -1))
        c.c[inner] = c.glow[inner] = C('amber', 5)
        rim = lit & (d > big - 1)
        c.c[rim] = c.glow[rim] = C('amber', 4)
        there, edge = held | lit, (held | lit) & (d > big - 1.5)
    line = ~there & (c.c < 0) & (move(edge, 1, 0) | move(edge, -1, 0) | move(edge, 0, 1) | move(edge, 0, -1))
    c.c[line & (np.hypot(clay.x - cx, clay.y - cy) > big - 1 if a.moon else True)] = INK


BEAT = ((HIGH, 0), (FLUNG, 1), (WIDE, 2.2), (LOW, 3), (RISING, 1.6), (BACKED, .4))  # how its wings are held, and how high that has thrown it


def pose(age, act, i):
    a = AGES[age]
    f, u, s = a.egg
    if act in ('walk', 'fly'):
        held, lift = BEAT[i]
        lift *= .35 + .16 * age
        if age == 0:  # it hasn't the wings for it yet, and goes all the same
            return dict(lean=.35 if act == 'walk' else .2, up=(1, 2.2, 3, 2.4, 1.2, .4)[i], wings=((FLUNG, LOWERED, FLUNG, LOWERED, FLUNG, LOWERED)[i],) * 2, feet=((-1, -5.4, 2.4), (.4, -5 - i % 2, 2.4)))
        if act == 'walk':
            return dict(lean=1.12, up=lift, fwd=-1, wings=(held, held), tail=.35, tuck=True, nod=(1.4, -u * .16), feet=((-f, -u * .4, 1.5),) * 2)
        return dict(lean=.62, up=lift, wings=(held, held), tail=.8, nod=(.6, -1), feet=((f * .1, -u * 1.02, a.foot * .8), (f * .3, -u * .94, a.foot * .8)))
    if act == 'windup':
        held = (HIGH, BACKED)[i]
        return dict(lean=(.5, .8)[i], up=(1, 2.4)[i], wings=(held, held), tail=.9, nod=(.8, -1), feet=((f * .6, -u * .95, a.foot * .8), (f * .9, -u * .86, a.foot * .8)))
    if act == 'attack':
        return [dict(lean=-.15, up=1, fwd=1, wings=(BACKED, BACKED), tail=.8, nod=(-1, -1), feet=((f * 1.5, -u * .72, a.foot * .9), (f * 1.8, -u * .6, a.foot * .9))),
                dict(lean=-.3, up=0, fwd=2, wings=(FLUNG, FLUNG), tail=1, nod=(-.6, -1), feet=((f * 1.6, -u * .62, a.foot), (f * 2, -u * .5, a.foot))),
                dict(lean=.3, up=1.4, fwd=1, wings=(LOW, LOW), tail=.7, nod=(.4, -.6), feet=((f * .5, -u * .98, a.foot), (f * .8, -u * .9, a.foot)))][i]
    if act == 'sit':
        b = (0, .4, .7, .4)[i]
        look = (dict(head='quarter'), dict(head='front'), dict(head='front', flip=True), dict(head='front'))[i]
        return dict(low=u * .16, puff=.5 + b * .4, nod=(0, -b * .4), **look)
    if act == 'sleep':
        return dict(low=u * .18, puff=.8 + i * .5, lean=.1, head='front', eyes=1, nod=(-.4, -1.4 - i * .6))
    if act == 'fallen':
        return dict(lean=1.05, low=a.stands - f * 1.02, eyes=2, nod=(.8, -u * .42), wings=(LOWERED, LOWERED), tail=.5, tuck=True)
    if act == 'joy':
        return [dict(low=1, puff=.8, eyes=1, nod=(0, -1)), dict(up=1.4, wings=(HIGH, HIGH), eyes=1, nod=(0, .6)), dict(up=2.6 + age * .3, wings=(FLUNG, FLUNG), eyes=1, nod=(0, .8)),
                dict(low=.6, puff=.6, eyes=1)][i]
    b = (0, .5, 1, .5)[i]
    return dict(puff=b * .5, nod=(0, b * .5))


def draw(row, act, i, age, coat):
    a, away = AGES[age], row == 1
    how = pose(age, act, i)
    clay = Bird(CELLS[age], away, YAW if away or how.get('wings') else STANDS)
    if away and act != 'sit':  # in the hero's company it looks round at them, as only an owl can
        how.update(head='back', flip=False)
    body(clay, a, age, coat, away, **how)
    c = clay.paint()
    if a.night:
        skies(c, clay, i, act == 'fallen')
    if age == 2:
        stars = clay.spots & ((clay.x * 3 + clay.y) % 5 == 0) & (c.c != INK)
        c.glow[stars] = c.c[stars]
    if age > 1:
        behind(c, clay, a, coat)
    return c


if __name__ == '__main__':
    import sys
    from pets import ACTS
    coat = sys.argv[2]
    ages = [int(a) for a in sys.argv[3:]] or range(5)
    frames = [(act, i) for act, n, _, _ in ACTS + MORE for i in range(n)]
    sheets = []
    for age in ages:
        n = CELLS[age]
        wide = 1536 // (3 * n)
        sheet = Image.new('RGBA', (min(wide, len(frames)) * n, -(-len(frames) // wide) * 2 * n), (98, 163, 74, 255))
        for j, (act, i) in enumerate(frames):
            for row in (0, 1):
                sheet.alpha_composite(draw(row, act, i, age, coat).image(), (j % wide * n, (j // wide * 2 + row) * n))
        sheets.append(sheet)
    out = Image.new('RGB', (max(s.width for s in sheets), sum(s.height for s in sheets)))
    y = 0
    for s in sheets:
        out.paste(s.convert('RGB'), (0, y))
        y += s.height
    big(out, 3).save(sys.argv[1])
