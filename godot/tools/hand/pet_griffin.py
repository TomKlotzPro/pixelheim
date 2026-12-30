"""The chick Hortense sells, at its five ages: a ball of down whose beak means business, and a tail no chick has; one as tall as a goose, on
claws; a griffin's cub, half down and half feathers; a griffin; the crown's own, under its red cloth. Drawn with the beasts' forms (beasts.py), its
heads by hand. `python pet_griffin.py OUT.png [age ...] [coat]`: every frame, large."""
import numpy as np
from beasts import Stage, lit, trot
from pet_dog import beside, by, cloth, swung
from kit import *

CELLS, COATS = (32, 48, 72, 72, 96), ('gold', 'white', 'storm')
STRIDES = (4.75, 5, 5, 5.5, 6.25)  # none under 4.75: at the hero's own pace its feet would slide (Gait.MAX_FPS)
MORE = (('fly', 4, 10, True),)
FLOOR = {32: 27, 48: 39, 72: 61, 96: 83}

# What it is made of: a ramp and its tones, from where the light falls to where it leaves. `plume`: its head, its neck and its breast; `cover`,
# the small feathers of a wing; `quill`, the long ones; `fur`, all that is a lion's.
MATTER = {
    'gold': dict(down=('straw', (4, 3, 2, 1)), plume=('pale', (5, 4, 3, 2)), cover=('russet', (5, 4, 3, 2)), quill=('russet', (2, 2, 1, 0)), fur=('chestnut', (4, 4, 3, 2)), tuft=('russet', (2, 2, 1, 1))),
    'white': dict(down=('plaster', (5, 4, 3, 2)), plume=('pallor', (5, 4, 3, 2)), cover=('iron', (5, 4, 4, 3)), quill=('iron', (3, 3, 2, 1)), fur=('moult', (5, 4, 3, 2)), tuft=('iron', (3, 2, 2, 1))),
    'storm': dict(down=('iron', (4, 3, 2, 1)), plume=('iron', (4, 3, 2, 1)), cover=('tar', (4, 3, 2, 1)), quill=('tar', (2, 2, 1, 0)), fur=('tar', (4, 4, 3, 2)), tuft=('tar', (2, 1, 1, 0))),
}
LOW = {'straw': -1, 'iron': -1}  # a ramp whose first tone a head's letter 1 doesn't have for its own number


def dress(coat, age):
    """The letters of a head: 1-5 its down or its feathers, e E its eye, y Y o its beak, h H the hook of it, r R its mouth, q-Q a young quill."""
    ramp = MATTER[coat]['down' if age < 2 else 'plume'][0]
    k = {str(n): C(ramp, n + LOW.get(ramp, 0)) for n in range(1, 6)}
    quill, tones = MATTER[coat]['quill']
    return dict(k, k=INK, e=C('amber', 3), E=C('amber', 4), y=C('amber', 4), Y=C('amber', 3), o=C('amber', 2), O=C('amber', 1), h=C('jet', 2), H=C('jet', 1), r=C('red', 1), R=C('red', 0),
                q=C(quill, tones[1]), Q=C(quill, tones[3]))


def faced(calm, back, at, **marks):
    """A head, and its other faces: what each changes of it, (x, y, letters)."""
    rows = [r for r in calm.split('\n') if r.strip()]
    heads = {'calm': (rows, at), 'back': ([r for r in back.split('\n') if r.strip()], at)}
    for face, own in marks.items():
        art = [list(r) for r in rows]
        for x, y, letters in own:
            while len(art) <= y:
                art.append(['.'] * len(art[0]))
            for i, ch in enumerate(letters):
                while len(art[y]) <= x + i:
                    art[y].append('.')
                if ch != ' ':
                    art[y][x + i] = ch
        heads[face] = ([''.join(r) for r in art], at)
    return heads


# ---------------------------------------------------------------- its heads, and where the neck enters

CHICK = faced('''
....5..4........
.....4.45.......
...4555544......
..455555544.....
.4555555554.....
.45555kk544.....
4455555kkk4yyY..
44555555kk4yyYYo
.445555544yyYYYo
.3445554444oYYYo
..344444333.oohh
...3344433....h.''', '''
....5..4........
.....4.45.......
...4555544......
..455555544.....
.4555555554.....
.45555555444....
4455555554444y..
445555555443YYo.
.44555544433YYo.
.3445554444.ooo.
..344444333..hh.
...3344433....h.''', (5, 9),
              shut=[(6, 5, '55'), (7, 6, '554'), (7, 7, 'kkk')],
              meek=[(6, 5, '55'), (7, 6, '54')],
              cry=[(10, 8, '4YYYYo'), (10, 9, 'RRRooo'), (10, 10, 'RrR.hh'), (10, 11, 'YYo.h ')])

BIG = faced('''
...5...4.......
.4..54.44......
..4555544......
.455555544.....
.4555kk544.....
4555554kkkkyy..
45554 4kEk4yyYY.
.4455554kk4yYYYo
.344555444ooYYYo
..34445444.YYohh
...344443....h..
...34443........'''.replace('45554 4', '4555454'), '''
...5...4.......
.4..54.44......
..4555544......
.455555544.....
.4555555544....
45555555444....
455554554443yY.
.44555545443YYYo
.34455544433.YYo
..344454443..ohh
...3444433.....h
...34443........''', (5, 9),
            shut=[(5, 4, '55'), (7, 5, '5544'), (7, 6, '4kkk')],
            meek=[(5, 4, '55'), (7, 5, '544')],
            cry=[(10, 7, '4YYYYYo'), (10, 8, 'RRRooYo'), (10, 9, 'RrR..hh'), (9, 10, '4YYo..h')])

CUB = faced('''
.....5..4........
..5..54.45.......
...5455544544....
..44555555554....
..455555555444...
.4455555555kkk...
.455555554kkEkY..
44555555544kkyyY.
.455455554444yYYY.
4445545544433YYYYo
.34454444443ooYYYo
344.4444433.YYo.hH
.3.34444333......h
..3.33.333........
....3...3.........''', '''
.....5..4........
..5..54.45.......
...5455544544....
..44555555554....
..455545555544...
.4455455554554...
.4555554555444...
4455455555444y...
.445555455444.YY.
44454554544433.YYo
.344544544433...oh
344.3444433333...h
.3.334443333......
..3.33.333........
....3...3.........''', (7, 9),
            shut=[(11, 5, '554'), (10, 6, '54444'), (10, 7, '4kkk')],
            meek=[(11, 5, '554'), (10, 6, '4kkEk')],
            cry=[(12, 9, 'YYYYYo'), (12, 10, 'RRRooYo'), (12, 11, 'RrrR..hH'), (12, 12, 'YYYo...H'), (12, 13, 'oo')])

GRIFFIN = faced('''
...Qq................
QQ...q4.4555.........
.Qqq.q4455555554.....
...qq44455455555554....
..Qq4445554555555544...
QQqq44555455455554kkk..
..344455455455554kkEkyY.
.33444554554555544kkyyyY.
.3.34454554554444YYYYYYYo
..334444545444444oooYYYYo
.33.334445444433.YYYoohhH
...3.3344444333...oo...hH
..33.33344333..........H.
....3..333.3.............''', '''
...Qq................
QQ...q4.4555.........
.Qqq.q4455555554.....
...qq44455455555554....
..Qq44455545554555544...
QQqq445554554554555444..
..3444554554554554544y..
.334445545545545544433Y.
.3.344545545545444333.YYo
..33444454454444433...ooh
.33.33444544443333......h
...3.33444443333.........
..33.333443333...........
....3..333.3.............''', (10, 9),
                shut=[(18, 5, '554'), (17, 6, '5544'), (17, 7, '4kkk')],
                meek=[(18, 5, '554'), (17, 6, '4kkEk')],
                cry=[(16, 8, 'yYYYYYYYo'), (16, 9, 'oRRRRooYYo'), (16, 10, '3RrrrR..hhH'), (16, 11, '.YYYYo...hH'), (17, 12, 'oooo....H ')])

ROYAL = faced('''
...QQ.........................
....Qqq.......................
.QQ...qq4..4555...............
..Qqq..q44.555555554..........
....qqq4445555555555554.......
QQ...qq444555455555555544.....
.Qqqqq44455545545555555kkk....
...qq44445545545555544kkkk4...
.QQqq4445545545545544kkEEkyyY..
...344455455455455444kkkkyyyyYY.
.334444554554554555444kkyyyyYYYY.
.3.344455455455455444YYYYYYYYYYYo
3..3344454554554544444oooooYYYYYo
.33.3344454554544433.YYYYYoooohhH
...33334444544444333..YYoo...hhhH
.33.33.3344444433333..........hH.
..3..333.33443333.............H..
...33..33.333.33.................
......3...33.....................''', '''
...QQ.........................
....Qqq.......................
.QQ...qq4..4555...............
..Qqq..q44.555555554..........
....qqq4445555555555554.......
QQ...qq4445554555455555544....
.Qqqqq444555455455455455544...
...qq4444554554554554554554....
.QQqq44455455455455455455444...
...344455455455455455455444yy..
.33444455455455455455454443YYY..
.3.34445545545545545544433..YYYo
3..33444545545545455444333..oohh
.33.33444545545454444333......hH
...33334445445444433333.......h..
.33.33.33444444433333............
..3..333.33443333................
...33..33.333.33.................
......3...33.....................''', (13, 13),
              shut=[(23, 6, '554'), (21, 7, '55554'), (20, 8, '554444'), (20, 9, 'kkkkk'), (22, 10, '44')],
              meek=[(23, 6, '554'), (21, 7, '5554k'), (20, 8, '44kEEk')],
              cry=[(21, 11, 'yYYYYYYYYYYo'), (21, 12, 'oRRRRRRooYYYYo'), (20, 13, '3RRrrrrRRk.ohhH'), (20, 14, '3.RrrrRRk...hhH'), (21, 15, 'YYYYYYYo...hH'), (22, 16, 'oYYYYo.....H.'), (24, 17, 'ooo')])
HEADS = (CHICK, BIG, CUB, GRIFFIN, ROYAL)


# ---------------------------------------------------------------- its measures: across from the middle, up from the ground

class Age:
    """hip, sho, head: where they are; `round`: how thick at the hip, the waist, the breast; `neck`: at its root, at the head; `hind`: a hind leg
    at its top, its joint, its foot; `fore`: the feathers of a foreleg, its shank; `claw`: how long its toes are; `deep`: how much higher on the
    picture its far end stands; `side`: its far legs, across and up; `z`: its size, a griffin's being 1; `wing`: its wings', the same way; `tail`:
    root to tip; `tuft`: how big what ends it is; `lift`: how high it flies; `spring`: how high it leaps for joy."""
    mantle = False

    def __init__(self, **k):
        self.__dict__.update(k)


AGES = {
    2: Age(hip=(-7.8, 9.6), sho=(1.4, 11), head=(5, 17.4), round=(4.2, 3.8, 5.3), neck=(4.6, 3.9), hind=(2.4, 1.7, 1.8), fore=(2.3, 1.1), claw=2.9, deep=2, side=(2.6, 1.9), z=.8, wing=.68,
           tail=((-11, 10.4, 1.1), (-14.2, 7.2, 1), (-17.6, 6.6, .9), (-20.4, 9.6, .8)), tuft=1.8, lift=10, spring=4),
    3: Age(hip=(-10.4, 13), sho=(2.6, 14.4), head=(7, 22.4), round=(4.8, 4.3, 6.3), neck=(5.6, 4.6), hind=(3, 2, 1.8), fore=(2.7, 1.3), claw=3.6, deep=2, side=(3, 2.2), z=1, wing=1,
           tail=((-14.4, 14.6, 1.3), (-18.6, 10, 1.1), (-22.8, 7.4, 1), (-27, 9.4, .9)), tuft=2.2, lift=9, spring=4),
    4: Age(hip=(-14, 17), sho=(2.4, 19.8), head=(7.2, 33.4), round=(6.1, 5.4, 8.2), neck=(7.4, 6), hind=(3.8, 2.5, 2.2), fore=(3.4, 1.6), claw=4.6, deep=2.4, side=(3.8, 2.6), z=1.3, wing=1.36,
           tail=((-19, 19, 1.6), (-24.6, 13, 1.4), (-30.4, 10.6, 1.2), (-35.6, 14.4, 1.1)), tuft=2.9, lift=12, spring=4, mantle=True),
}

# A wing from its shoulder, in a griffin's pixels, forward and up: its wrist, its longest quill's end, two more along its edge, where it joins the back.
FOLDED = ((1.4, 8), (-21, 13), (-20.4, 7), (-13, .4), (-4.6, -3))
SHUT = ('shut', (5, 2.6), (-25, 7.4), 13)  # and one folded: its front, its longest quill's end, how deep it is
STIRS = ('shut', (5, 3.4), (-24.4, 10), 13.4)
HANGS = ('shut', (4.4, 4), (-21, -9.4), 12.6)  # it sits: down its back
LIES = ('shut', (6.4, 1.4), (-23, -.6), 12)
DROPS = ('shut', (4.4, 2.4), (-19, -9.4), 11)
LOOSE = ((.8, 10), (-20, 19), (-22, 11), (-15, 2), (-4.6, -3))
HIGH = ((3, 11), (-7, 29), (-19, 23), (-20, 10), (-8, -1))
SWEPT = ((-3, 13), (-26, 27), (-29, 16), (-22, 5), (-7, -2))
LEVEL = ((3.4, -3), (-3, -17.4), (-16, -15.4), (-20, -6), (-9, .6))
BEYOND = ((6, 5.6), (3, 16), (-10, 15), (-15, 7), (-8, 0))  # the far one, level: past its back
UNDER = ((2.6, -6.4), (-8, -24), (-19, -17), (-18, -7), (-9, 0))
PEEPS = ((8, -4), (5, -17), (-4, -15), (-6, -6), (-4, 0))  # the far one, low: past its breast
RISING = ((-1, 8.6), (-24, -1), (-23, -8), (-16, -8), (-8, -1))
SPREAD = ((3.6, 10.6), (-17, 25.4), (-26, 14.6), (-21.6, 3), (-7.4, -2.6))
DROOPS = ((3, 3), (-21, -7), (-23, -10), (-14, -9), (-5, -4))


def between(a, b, k):
    if a[0] == 'shut':
        return ('shut', *((a[j][0] + (b[j][0] - a[j][0]) * k, a[j][1] + (b[j][1] - a[j][1]) * k) for j in (1, 2)), a[3] + (b[3] - a[3]) * k)
    return tuple((p[0] + (q[0] - p[0]) * k, p[1] + (q[1] - p[1]) * k) for p, q in zip(a, b))


class Beast:
    """One frame of it: its stage, its matter, and where a point of the pose falls."""

    def __init__(self, s, row, k, coat, age):
        self.s, self.k, self.coat, self.age, self.away, self.of = s, k, coat, age, row == 1, MATTER[coat]
        self.dx, self.up, self.aloft = 0, 0, False
        if age < 2:  # all down yet
            self.of = dict(self.of, plume=self.of['down'], cover=self.of['down'])
        if k:
            self.deep, self.back = (k.deep + .6, 0) if self.away else (0, k.deep)  # its fore end, its hind end

    def x(self, x):
        return self.s.mid + x + self.dx

    def y(self, y):
        return self.s.floor - y - self.up

    def form(self, m, matter, cuts=(.18, .58, .86), low=0, before=1):
        ramp, tones = self.of[matter]
        self.s.form(m, ramp, [max(0, q - low) for q in tones], cuts, before)

    def ragged(self, m, dx, dy, step=3):
        """The edge of its feathers over what comes after them: points, not a line."""
        return m | (move(m, dx, dy) & (((self.s.x + self.s.y * .5) // 1 % step) < step - 1.4))

    # ---- a wing

    def wing(self, root, shape, far=False, lining=False):
        """`root`: its shoulder on the sheet; `lining`: we see the under side of it."""
        if shape[0] == 'shut':
            return self.shut_wing(root, shape[1:], far)
        return self.open_wing(root, shape, far, lining)

    def shut_wing(self, root, shape, far):
        """Folded along its back: `shape`: its front, the end of its longest quill, how deep it is. Two rows of small feathers, each with its
        scalloped end, then the long ones side by side, one shorter than the last."""
        s, w = self.s, self.k.wing
        (fx, fy), (tx, ty), deep = shape
        fx, fy, tx, ty, deep = root[0] + fx * w, root[1] - fy * w, root[0] + tx * w, root[1] - ty * w, deep * w
        long = np.hypot(tx - fx, ty - fy)
        ax, ay = (tx - fx) / long, (ty - fy) / long
        px, py = s.x - fx, s.y - fy
        u, v = (px * ax + py * ay) / long, px * -ay + py * ax
        if ax < 0:
            v = -v
        n = max(4, round(3 + 2.4 * w))
        steps = np.floor(np.clip((u - .34) / .66, 0, 1) * n) / n
        front = np.sqrt(np.clip(1 - np.clip((.2 - u) / .2, 0, 1) ** 2, 0, 1))
        top = -.42 * deep * front * (1 - np.clip((u - .2) / .8, 0, 1) ** 1.6 * .82)
        low = .58 * deep * front * (1 - np.where(u > .34, steps, 0) * .93)
        m = (u >= 0) & (u <= 1) & (v >= top) & (v <= low)
        m |= move(m, 1, 0) & move(m, -1, 0)
        s.c.shade(grow(m) & ~m, -1)
        (cr, ct), (qr, qt) = self.of['cover'], self.of['quill']
        f = np.clip((v - top) / np.maximum(.42 * deep + .58 * deep - (top + .42 * deep), 1), 0, .999)
        lane = f * max(3, round(2 + 1.7 * w))
        tone = np.where(u > .8, qt[2], qt[1]) - far
        s.c.fill(m, qr, np.maximum(0, tone))
        s.c.fill(m & (np.mod(lane, 1) < .38) & (lane > .5), qr, max(0, qt[2] - far))
        s.c.fill(m & (v < top + 1) & (u > .3), qr, qt[0] + (0 if far else 1))
        wave = np.abs(np.sin(v * np.pi / (3.1 * max(w, .8)))) * .035
        for edge, tone in ((.45, ct[2]), (.29, ct[1]), (.14, ct[0])):
            row = m & (u < edge + wave - .012 * v / max(w, .5))
            s.c.shade(grow(row) & ~row & m, -1)
            s.c.fill(row, cr, max(0, tone - far))
        s.c.shade(m & (u < .45) & ~move(m, 0, -2), -1)
        for q in (1, 2):  # its shadow on what it lies against
            s.c.shade(move(m, 0, q * 2 - 1) & ~m & (u > .05) & (q < 2 or w > .8), -1)
        s.hand |= m
        return m

    def open_wing(self, root, shape, far, lining):
        """Its quills one by one, the longest first, then the small feathers over their roots, then its arm."""
        s, w = self.s, self.k.wing
        at = lambda p: np.array((root[0] + p[0] * w, root[1] - p[1] * w))
        wrist, *ends = [at(p) for p in shape]
        base = np.array(root, float)
        n = max(6, round(5 + 4 * w))
        (cr, ct), (qr, qt) = self.of['cover'], self.of['quill']
        low = far + lining
        lay = []
        for i in range(n):
            t = i / (n - 1)
            j = min(int(t * 3), 2)
            f = t * 3 - j
            tip = ends[j] * (1 - f) + ends[j + 1] * f
            start = wrist if t < .4 else wrist + (base - wrist) * (t - .4) / .6 * .9
            lay.append((start, tip, t))
        whole = np.zeros((s.n, s.n), bool)
        for start, tip, t in lay:
            m = s.limb((*start, .9 * w), (*(start + (tip - start) * .74), 1.7 * w), (*tip, .7 * w))
            s.c.shade(grow(m) & ~m, -1)
            s.c.fill(m, qr, max(0, qt[1] - low))
            s.c.fill(m & s.blob(*tip, (6.5 - 3 * t) * w, (6.5 - 3 * t) * w), qr, max(0, qt[2] - low))
            whole |= m
        for reach, r, tone in ((.46, 2.1, ct[2]), (.28, 1.9, ct[1])):
            row = np.zeros_like(whole)
            for start, tip, t in lay:
                row |= s.limb((*start, r * w), (*(start + (tip - start) * reach), r * .8 * w))
            s.c.shade(grow(row) & ~row & whole, -1)
            s.c.fill(row, cr, max(0, tone - low))
            whole |= row
        arm = s.limb((*base, 1.7 * w), (*(base + (wrist - base) * .5 + (-.8 * w, 0)), 1.5 * w), (*wrist, 1.2 * w))
        s.c.fill(arm, cr, max(0, ct[0] - low))
        whole |= arm
        s.hand |= whole
        return whole

    # ---- its legs

    def talon(self, px, py, far, open_=0.):
        """Its toes: two before, one behind, a dark claw at the end of each. `open_`: 1 they are held out to seize."""
        s, k = self.s, self.k
        r, l, tone = k.fore[1], k.claw, 1 if far else 0
        toes = [((px, py), (px + l, py + .1)), ((px, py), (px + l * .72, py - (1.1 if self.age > 1 else 2.6) * k.z)), ((px, py), (px - l * .45, py + .1))]
        if open_:
            toes = [((px, py), (px + l * .95, py - l * .25)), ((px, py), (px + l * .9, py + l * .5)), ((px, py), (px + l * .1, py + l * .9))]
        for a, b in toes[1:] + toes[:1]:
            m = s.limb((*a, r * .95), (*b, r * .62))
            s.c.shade(grow(m) & ~m, -1)
            s.c.fill(m, 'amber', 3 - tone)
            s.c.fill(m & ~move(m, 0, 1), 'amber', 4 - tone)
        for a, b in toes:
            ux, uy = np.subtract(b, a) / max(.1, np.hypot(*np.subtract(b, a)))
            for q in range(1 + (k.z > .9 or self.age < 2)):
                x, y = round(b[0] + ux * (.7 + q)), round(b[1] + uy * (.7 + q) + (.4 * q if not open_ else .7 * q))
                if y <= s.floor:
                    s.c.dot(x, y, C('jet', 1))
                    s.hand[y, x] = True

    def foreleg(self, top, foot, far, open_=0.):
        """An eagle's: feathers to the middle of it, then a scaled shank and its claws."""
        s, k = self.s, self.k
        (jx, jy), (fx, fy) = top, foot
        a, r = k.fore
        ex, ey = jx * .55 + fx * .45 - 1.3 * k.z, jy * .52 + fy * .48
        shank = s.limb((ex, ey, r * 1.05), (fx, fy - .8 * k.z, r))
        s.c.shade(grow(shank) & ~shank, -1)
        s.c.fill(shank, 'amber', 2 if far else 3)
        s.c.fill(shank & ~move(shank, 1, 0), 'amber', 3 if far else 4)
        self.talon(fx, fy - r * .5, far, open_)
        thigh = s.limb((jx, jy, a * 1.35), (ex, ey, a * .85))
        low = s.limb((ex, ey, a * .85), (ex + (fx - ex) * .22, ey + (fy - ey) * .22, a * .4))
        self.form(thigh | low, 'plume', (.1, .4, .72), (self.age > 1) + far)

    def hindleg(self, top, foot, far):
        """A lion's: the thigh, the stifle before it, the hock behind, a broad paw."""
        s, k = self.s, self.k
        z = k.z
        (jx, jy), (fx, fy) = top, foot
        a, b, e = k.hind
        tall = max(4 * z, fy - jy)
        kx, ky = jx * .62 + fx * .38 + 2.4 * z, jy + tall * .42
        lean = np.clip((jx - fx) / tall, -.5, 1)
        ox, oy = fx - (1.8 - 2 * lean) * z, fy - tall * .32
        leg = s.limb((jx, jy, a * 1.5), (kx, ky, a), (ox, oy, b), (fx, fy - e, e))
        trails = jx - fx > 5 * z  # in the air: its paw hangs behind it
        paw = s.limb((fx, fy - .8 * z, e * .9), (fx - 1.8 * z, fy + .2 * z, e * .8)) if trails else s.limb((fx, fy - .8 * z, e * .9), (fx + 2.2 * z, fy - .7 * z, e * .85))
        s.c.shade(grow(leg | paw) & ~(leg | paw), -1)
        self.form(leg, 'fur', (.12, .5, .8), far, 0)
        self.form(paw, 'fur', (0, .62, 1), far, 0)
        if z > .9 and not trails:
            s.c.shade(paw & (abs(s.y - round(fy)) < .5) & (abs(s.x - round(fx + 1.6 * z)) < .5), -1)

    # ---- the rest of it

    def tail(self, pts):
        s, k = self.s, self.k
        pts = [(self.x(x), self.y(y), r) for x, y, r in pts]
        t = s.limb(*pts)
        self.form(t, 'fur', (.2, .6, .9))
        (x0, y0, _), (x1, y1, _) = pts[-2:]
        d = max(.1, np.hypot(x1 - x0, y1 - y0))
        ux, uy, r = (x1 - x0) / d, (y1 - y0) / d, k.tuft
        tuft = s.limb((x1 - ux * r * .5, y1 - uy * r * .5, r * .55), (x1 + ux * r * .7, y1 + uy * r * .7, r), (x1 + ux * r * 2.1, y1 + uy * r * 2.1, r * .35))
        self.form(tuft, 'tuft', (.2, .6, .9))

    def trunk(self, hip, mid, sho):
        """Its lion's back and flank, hip first; and the feathers of its breast, that end in points over the fur."""
        s, k = self.s, self.k
        pts = [(self.x(x), self.y(y), r) for x, y, r in (hip, mid, sho)]
        body = s.limb(*pts)
        self.form(body, 'fur')
        if self.age == 2:  # a lion's cub has spots
            for u, v in ((.05, -.3), (.3, .25), (.42, -.45), (.62, .1)):
                x, y = pts[0][0] + (pts[2][0] - pts[0][0]) * u, pts[1][1] + v * pts[1][2]
                s.c.shade(body & (abs(s.x - round(x) - .5) < 1) & (abs(s.y - round(y)) < .6), -1)
        self.body, self.line = body, pts
        return body

    def breast(self, sho, head, low=0):
        """From between its forelegs up its neck to the head."""
        s, k = self.s, self.k
        rc = k.round[2]
        a, b = k.neck
        sx, sy, hx, hy = self.x(sho[0]), self.y(sho[1]), self.x(head[0]), self.y(head[1])
        chest = s.blob(sx + .9 * k.z, sy + .2 * k.z, rc * .92, rc * 1.02)
        neck = s.limb((sx + .6 * k.z, sy - .8 * k.z, a), ((sx + hx) / 2 + .7 * k.z, (sy + hy) / 2, (a + b) / 2), (hx, hy, b))
        m = chest | neck
        m |= self.ragged(m, -1, 0, 4) & (s.y > hy) if not self.away else m
        self.form(m, 'plume', (-1, .5, .82), low)
        self.neck = m
        return m

    def ruff(self, sho, head):
        """The long feathers of its neck, over its shoulders: they end in points."""
        s, k = self.s, self.k
        a, b = k.neck
        sx, sy, hx, hy = self.x(sho[0]), self.y(sho[1]), self.x(head[0]), self.y(head[1])
        m = s.limb((sx + (hx - sx) * .42, sy + (hy - sy) * .42, a * .96), (hx, hy, b))
        d = np.hypot(hx - sx, hy - sy)
        along, off = ((s.x - sx) * (hx - sx) + (s.y - sy) * (hy - sy)) / d, ((s.x - sx) * (hy - sy) - (s.y - sy) * (hx - sx)) / d
        m &= along > d * .3 - a * .5 + (np.abs(np.mod(off + 40, 3.6) - 1.8)) * 1.5
        self.form(m, 'plume', (.2, .56, .84))
        self.neck |= m
        ramp, tones = self.of['plume']
        for r in range(int(d * .45), int(d + b), 3):  # and a few of them told, in the shade
            edge = m & (np.abs(along - r - np.abs(np.mod(off + 40 + (r // 3 % 2) * 1.8, 3.6) - 1.8) * 1.1) < .55) & (lit(m) > .4)
            s.c.shade(edge, -1)
        return m

    def hackles(self, at, tone, n=5):
        """Small points in the feathers of its neck, where light turns to shade."""
        ramp, tones = self.of['plume']
        s, k = self.s, self.k
        for i, (x, y) in enumerate(at):
            px, py = round(self.x(x)), round(self.y(y))
            for dx, dy in ((0, 0), (1, 1), (2, 0)) if k.z > .9 else ((0, 0), (1, 1)):
                if self.neck[py + dy, px + dx]:
                    s.c.dot(px + dx, py + dy, C(ramp, tones[tone]))

    def head(self, at, face):
        rows, (ax, ay) = HEADS[self.age]['back' if self.away else face]
        x, y = round(self.x(at[0]) - ax), round(self.y(at[1]) - ay)
        if self.aloft:  # its crest is lost before a wing held up
            rows = [''.join('.' if ch in 'qQ' and self.s.c.a[min(y + j, self.s.n - 1), min(x + i, self.s.n - 1)] else ch for i, ch in enumerate(r)) for j, r in enumerate(rows)]
        self.s.map(x, y, rows, dress(self.coat, self.age), 1)

    def torque(self, sho, head):
        """The crown's: gold round the foot of its neck, and hung from it a red cloth over its breast, hemmed with gold."""
        s, k = self.s, self.k
        z = k.z
        sx, sy, hx, hy = self.x(sho[0]), self.y(sho[1]), self.x(head[0]), self.y(head[1])
        d = np.hypot(hx - sx, hy - sy)
        ux, uy = (hx - sx) / d, (hy - sy) / d
        along, off = (s.x - sx) * ux + (s.y - sy) * uy, (s.x - sx) * uy - (s.y - sy) * ux
        bow = along + off * off * .03
        at, on = d * .3, s.c.a & (off < k.neck[0] * 1.15) & (off > -k.neck[0] * 1.15)
        if not self.away:
            tip = np.abs(off + 1.6 * z)
            red = on & (bow < at) & (bow > at - 9.4 * z + tip * 1.3) & (off < 4.4 * z)
            s.form(red, 'red', (3, 2, 2, 1), (.14, .6, .88))
            hem = red & ~(move(red, 0, -1) & move(red, 1, 0) & move(red, -1, 0))
            s.c.fill(hem & (bow < at - 1), 'amber', 3)
            s.c.fill(hem & (bow < at - 1) & ~move(red, 1, 0), 'amber', 4)
            s.hand |= red
        m = on & (bow >= at) & (bow < at + 2.6)
        s.c.shade(grow(m) & ~m & on & (bow > at), -1)
        s.c.fill(m, 'amber', 3)
        s.c.fill(m & (bow > at + 1.6), 'amber', 4)
        s.c.fill(m & (bow < at + .8), 'amber', 2)
        s.hand |= m

    def jess(self, foot):
        """A falconer's strap on its leg, for show: nobody holds the other end."""
        s, (x, y) = self.s, foot
        m = s.limb((x - 1.4, y - 4.4, .9), (x + 1.4, y - 4.6, .9)) & s.c.a
        s.c.fill(m, 'red', 2)
        s.c.fill(m & ~move(m, 0, 1), 'red', 3)
        s.hand |= m


# ---------------------------------------------------------------- what the great ones do

class Pose:
    """It standing; `move` shifts what an act shifts, in a griffin's pixels. feet: near fore, far fore, near hind, far hind."""

    def __init__(self, k):
        self.hip, self.sho, self.head, self.tail = k.hip, k.sho, k.head, k.tail
        (hx, _), (sx, _) = k.hip, k.sho
        self.feet = [(sx + 1.6 * k.z, 0), (sx + 2 * k.z, 0), (hx - 2.6 * k.z, 0), (hx + .8 * k.z, 0)]
        self.face, self.dx, self.up, self.wings, self.open = 'calm', 0, 0, (SHUT, SHUT), 0

    def move(self, k, hip=(0, 0), sho=(0, 0), head=(0, 0), tail=(0, 0), feet=None, face='calm', dx=0., up=0., wings=None, open=0):
        z = k.z
        self.hip, self.sho, self.head = by(k.hip, hip[0] * z, hip[1] * z), by(k.sho, sho[0] * z, sho[1] * z), by(k.head, head[0] * z, head[1] * z)
        self.tail = swung([(x + hip[0] * z, y + hip[1] * z, r) for x, y, r in k.tail], tail[0] * z, tail[1] * z)
        if feet:
            self.feet = [(x + a * z, b * z) for (x, _), (a, b) in zip(self.feet, feet)]
        self.face, self.dx, self.up, self.open = face, dx * z, up, open
        self.wings = wings or self.wings
        return self


TUCKED = ((-2.6, 7.6), (-4.6, 8.4), (-8.6, .6), (-9.4, .4))  # its feet as it flies: the claws under its breast, the paws trailing
SEIZES = ((8.4, 5.6), (9.6, 8.4), (-1, 5), (1.4, 6))


def pose(k, age, act, i):
    z, p = k.z, Pose(k)
    if act == 'walk':
        d, high = STRIDES[age] / z, (0, 0, 3, 3.4, 4)[age] / z
        feet = trot(i, d, high), trot(i + 3, d, high), trot(i + 3, d, high * .8), trot(i, d, high * .8)
        steps = [(x + under, y) for (x, y), under in zip(feet, (.2, -.2, 1.6, -1))]
        bob, lag = (0, 1, .4, 0, 1, .4)[i], (0, .6, 1, 0, .6, 1)[i]
        held = between(SHUT, STIRS, lag)
        return p.move(k, (0, bob * .4), (0, bob * .9), (.8 - .6 * lag, bob * .5 - .5), ((-1.6, .4, 1.6, 1, -.6, -1.8)[i], -lag), steps, wings=(held, held))
    if act == 'fly':
        near, far = ((HIGH, HIGH), (LEVEL, BEYOND), (UNDER, PEEPS), (RISING, FOLDED))[i]
        b = (0, 1.4, 3, 1.6)[i]
        return p.move(k, (-1, b * .7 - 1.6), (0, b), (3.4, b * .8 - 3.4), ((-1, 1, 1, -1)[i], (6, 8, 7, 5)[i]), TUCKED, up=k.lift, wings=(near, far))
    if act == 'windup':  # over them, up on its wings, its claws opening
        near, far = ((SPREAD, HIGH), (HIGH, SPREAD))[i]
        return p.move(k, (1.4, -2.6 - i), (-1.6, 2 + i), (-1.6, 2.4 + i * 1.4), (3 + i, -7), ((5 + 2 * i, 6 + i), (6.4 + 2 * i, 9 + i), (2, 1), (3.4, 2.4)), 'cry' if i else 'calm', up=k.lift - 4.6 + 3 * i, wings=(near, far), open=1)
    if act == 'attack':
        return p.move(k, *(((-1, 4), (0, .6), (1.4, -3), (-1, 8), ((8, 1.4), (9.6, 3.6), (-2.6, 4), (0, 5)), 'cry', 1, 0, (SWEPT, SWEPT), 1),
                           ((0, 1), (2, -3.4), (4.4, -7), (0, 6), ((7, 0), (8.4, 0), (-2, 0), (1, 0)), 'cry', 2, 0, (SPREAD, HIGH), 0),
                           ((0, .6), (.6, -1.6), (1.6, -2.6), (0, 3), ((3.4, 0), (3, 0), (-1, 0), (1, 0)), 'calm', 1, 0, (LOOSE, LOOSE), 0))[i])
    if act == 'joy':
        up = k.spring
        return p.move(k, *(((0, -.6), (0, -1), (0, -1.4), (2, 4), None, 'calm', 0, 0, (LOOSE, LOOSE)),
                           ((0, -1), (-1.4, 3), (-1.4, 5), (-1, 5), ((5, 6), (4, 8), (.6, 0), (1.6, 0)), 'cry', 0, 0, (HIGH, HIGH)),
                           ((0, .6), (0, 1.4), (0, 2.6), (2.6, 6), ((3, 3), (4, 4), (-2, 1), (-1, 2)), 'cry', 0, up, (LEVEL, BEYOND)),
                           ((0, 0), (0, -.6), (0, -.8), (-1, 4), None, 'calm', 0, 0, (LOOSE, LOOSE)))[i])
    b, wag = (0, .5, 1, .5)[i], (0, 1.6, 0, -1.6)[i]
    held = between(SHUT, STIRS, .5 * b)
    p.sho, p.head, p.tail, p.wings = by(k.sho, 0, b * .6), by(k.head, 0, b), swung(k.tail, wag, -abs(wag) * .4), (held, held)
    return p


def standing(d, p):
    """On its feet or in the air. Towards us its fore end is the nearer; going away, its hind end, and we see the back of its head."""
    s, k, z, away = d.s, d.k, d.k.z, d.away
    d.dx, d.up, d.aloft = p.dx, round(p.up), p.wings[0][0] != 'shut'
    rh, rw, rc = k.round
    hx, hy, sx, sy = p.hip[0], p.hip[1] + d.back * .6, p.sho[0], p.sho[1] + d.deep * .6
    nx, ny = p.head[0], p.head[1] + d.deep * .8
    root = d.x(sx - 1.6 * z), d.y(sy + rc * .42)
    far_root = root[0] + (-1.6 if away else 1.6) * z, root[1] - 1.4 * z

    def leg(front, far):
        n = (0 if front else 2) + far
        gx, gy = ((-k.side[0] if away else k.side[0]), k.side[1]) if far else (0, 0)
        fx, fy = p.feet[n][0] + gx, p.feet[n][1] + (d.deep if front else d.back) + gy
        if front:
            d.foreleg((d.x(sx + 1.4 * z + gx * .6), d.y(sy - rc * .38 + gy * .5)), (d.x(fx), d.y(fy)), far, p.open)
        else:
            d.hindleg((d.x(hx + .2 * z + gx * .7), d.y(hy - .2 * rh + gy * .5)), (d.x(fx), d.y(fy)), far)

    def trunk():
        d.trunk((hx, hy, rh), ((hx + sx) / 2 - .6 * z, (hy + sy) / 2 + .5 * z, rw), (sx, sy, rc * .94))

    def wing(far):
        d.wing(far_root if far else root, p.wings[1 if far else 0], far, act_lining(p, far))

    def fore():
        d.breast((sx, sy), (nx, ny))
        d.hackles([(sx + a * z, sy + b * z) for a, b in HACKLES], 2)

    def mantle():
        if k.mantle:
            cloth(s, d.line, False)

    tail = [(x, y + d.back * .6, r) for x, y, r in p.tail]
    if away:
        d.head((nx, ny), p.face), fore(), leg(True, True), leg(True, False), wing(True), leg(False, True), trunk(), leg(False, False), mantle(), wing(False), d.tail(tail)
    else:
        wing(True), d.tail(tail), leg(False, True), leg(True, True), trunk(), leg(False, False), mantle(), fore(), leg(True, False), wing(False), d.ruff((sx, sy), (nx, ny))
        if k.mantle:
            d.torque((sx, sy), (nx, ny))
        d.head((nx, ny), p.face)


def seated(d, i):
    """Down on its haunches, its breast up, its forelegs straight, as they are on a gate."""
    s, k, z, away = d.s, d.k, d.k.z, d.away
    rh, rw, rc = k.round
    b = (0, .5, 1, .5)[i] * z
    sx, sy = k.sho[0] - .4 * z, k.sho[1] + 1.4 * z + b * .5 + d.deep * .5
    hx, hy = sx - (k.sho[0] - k.hip[0]) * .66, rh * 1.02 + d.back * .3
    nx, ny = k.head[0] - 1.8 * z, k.head[1] + 1.8 * z + b + d.deep * .7
    e = k.hind[2]

    def foreleg(far):
        gx, gy = ((-k.side[0] if away else k.side[0]) * .8, k.side[1] * .6) if far else (0, 0)
        d.foreleg((d.x(sx + 1.6 * z + gx * .6), d.y(sy - rc * .4)), (d.x(sx + 2.4 * z + gx), d.y(gy + d.deep * .5)), far)

    def haunch(far):
        gx, gy = ((-1 if away else 1) * k.side[0] * 1.2, k.side[1] * .7) if far else (0, 0)
        x, y = d.x(hx + .8 * z + gx), d.y(d.back * .3 + gy)
        d.form(s.limb((x + rh * .3, y - .8 * z, e * .9), (x + rh * 1.35, y - .7 * z, e * .85)), 'fur', (0, .62, 1), far)
        d.form(s.blob(x, y - rh * .94, rh * 1.05, rh), 'fur', (.14, .6, .88), far)

    def trunk():
        d.trunk((hx, hy, rh * 1.04), ((hx + sx) / 2 - .6 * z, (hy + sy) / 2 + .6 * z, (rw + rc) * .48), (sx, sy, rc * .92))

    def mantle():
        if k.mantle:
            cloth(s, d.line, False)

    def tail():
        up = (0, .6, 1.2, .6)[i] * z
        r = k.tail[1][2]
        d.tail([(hx - rh * .8, 2 * z + d.back * .3, r), (hx - rh * 1.6, 1.4 * z, r), (hx - rh * 2.3, 1.4 * z, r * .9), (hx - rh * 2.9, 2.4 * z + up, r * .8)])

    root = d.x(sx - 1.6 * z), d.y(sy + rc * .42)
    far_root = root[0] + (-1.6 if away else 1.6) * z, root[1] - 1.2 * z
    breast = lambda: d.breast((sx, sy), (nx, ny))
    if away:
        d.head((nx, ny), 'calm'), breast(), foreleg(True), foreleg(False), d.wing(far_root, HANGS, True), trunk(), mantle(), haunch(False), d.wing(root, HANGS), tail()
    else:
        d.wing(far_root, HANGS, True), tail(), haunch(True), foreleg(True), trunk(), mantle(), haunch(False), breast(), foreleg(False), d.wing(root, HANGS), d.ruff((sx, sy), (nx, ny))
        if k.mantle:
            d.torque((sx, sy), (nx, ny))
        d.head((nx, ny), 'shut' if i == 3 else 'calm')


def asleep(d, i):
    """Lying as a lion does, its chin on its claws, its wing over it; its side goes up, and down."""
    s, k, z, away = d.s, d.k, d.k.z, d.away
    rh, rw, rc = k.round
    up, r, e = i * min(1.4, z), k.tail[1][2], k.hind[2]
    hx, sx = k.hip[0] + 2.6 * z, k.sho[0] - .6 * z
    rows, (ax, ay) = HEADS[d.age]['back' if away else 'shut']
    nx, ny = sx + rc * .72, len(rows) - 1 - ay + .8 * z

    def body():
        d.trunk((hx, rh * .92, rh), ((hx + sx) / 2, rw * 1.04 + up * .5, rw), (sx, rc * .84 + up * .5, rc * .92))
        d.form(s.limb((d.x(hx + rh * .4), d.y(.9 * z), e * .9), (d.x(hx + rh * 1.7), d.y(.9 * z), e * .85)), 'fur', (0, .62, 1))
        d.form(s.blob(d.x(hx + .3 * z), d.y(rh * .86), rh * 1.06, rh * .92), 'fur', (.14, .6, .88))
        if k.mantle:
            cloth(s, d.line, False)

    def breast():
        d.form(s.blob(d.x(sx + 1.4 * z), d.y(rc * .82 + up * .5), rc * .98, rc * .94), 'plume', (-1, .5, .82))

    def claws():
        for far in (True, False):
            x, y = d.x(nx + (6.4 - far) * z), d.y(1.2 * z * far)
            m = s.limb((x - 5 * z, y - k.fore[1], k.fore[1]), (x, y - k.fore[1], k.fore[1]))
            s.c.shade(grow(m) & ~m, -1)
            s.c.fill(m, 'amber', 3 - far)
            d.talon(x, y - k.fore[1] * .5, far)

    head = lambda: s.map(d.x(nx) - ax, d.y(ny) - ay, rows, dress(d.coat, d.age), 1)
    wing = lambda: d.wing((d.x(sx - 1.6 * z), d.y(rc * 1.1 + up * .6)), LIES)
    tail = lambda: d.tail([(hx - rh * .8, 1.6 * z, r), (hx - rh * 1.3, .9 * z, r), (hx - rh * .3, .7 * z, r * .9), (hx + rh * .9, .8 * z, r * .8)])
    if away:
        claws(), head(), breast(), body(), wing(), tail()
    else:
        body(), breast(), wing(), claws(), head(), tail()


def fallen(d):
    """Out of the fight: flat on its belly, its wings let go, looking up at one."""
    s, k, z, away = d.s, d.k, d.k.z, d.away
    rh, rw, rc = k.round
    hx, sx, r = k.hip[0] + 1 * z, k.sho[0] - 1 * z, k.tail[1][2]
    rows, (ax, ay) = HEADS[d.age]['back' if away else 'meek']
    below = len(rows) - 1 - ay
    nx, ny = k.head[0] + 1.6 * z, below - (1 if d.age > 2 else 0) + (1.4 * z if away else 0)
    root = d.x(sx - 1.4 * z), d.y(rc * .8 + rc * .5)

    def leg(far):
        gy = (k.side[1] * .7 if far else 0) + d.deep
        x, y = d.x(sx + 9.4 * z - far * 1.6), d.y(gy + .4)
        shank = s.limb((d.x(sx + 2 * z), d.y(1.6 * z + gy), k.fore[1]), (x, y - k.fore[1], k.fore[1]))
        s.c.shade(grow(shank) & ~shank, -1)
        s.c.fill(shank, 'amber', 3 - far)
        d.talon(x, y - k.fore[1] * .5, far)

    def trunk():
        d.trunk((hx, rh * .84 + d.back * .4, rh), ((hx + sx) / 2, rw * .92, rw), (sx, rc * .74 + d.deep * .4, rc * .9))

    def haunch():
        d.form(s.limb((d.x(hx + rh * .2), d.y(.9 * z + d.back * .3), k.hind[2] * .9), (d.x(hx + rh * 1.8), d.y(.8 * z + d.back * .3), k.hind[2] * .85)), 'fur', (0, .62, 1))
        d.form(s.blob(d.x(hx), d.y(rh * .8 + d.back * .3), rh * 1.05, rh * .86), 'fur', (.14, .6, .88))

    def tail():
        d.tail([(hx - rh * .8, 1.6 * z + d.back * .3, r), (hx - rh * 1.6, 1 * z, r), (hx - rh * 2.3, .9 * z, r * .9), (hx - rh * 2.9, 1 * z, r * .8)])

    def mantle():
        if k.mantle:
            cloth(s, d.line, False)

    breast = lambda: d.breast((sx + 1 * z, rc * .72 + d.deep * .4), (nx - 1 * z, max(ny, k.neck[1] * .8)))
    if away:
        d.head((nx, ny), 'calm'), breast(), trunk(), haunch(), mantle(), d.wing(root, DROPS), tail()
    else:
        d.aloft = True
        d.wing((root[0] + 2 * z, root[1] - .6 * z), LIES, True), tail(), leg(True), trunk(), haunch(), mantle(), breast(), leg(False), d.wing(root, DROPS)
        d.head((nx, ny), 'meek')


HACKLES = ((-1.6, 5.4), (1.4, 3), (4, 5), (-2, .6), (2.4, -1), (.4, -3.6))


def act_lining(p, far):
    """Whether a wing shows its under side: raised, the far one always, the near one when it is right up."""
    shape = p.wings[1 if far else 0]
    return far and shape in (HIGH, SWEPT, BEYOND)


def draw(row, act, i, age, coat):
    n = CELLS[age]
    s = Stage(n, FLOOR[n])
    if age < 2:
        return small(s, row, act, i, age, coat)
    k = AGES[age]
    d = Beast(s, row, k, coat, age)
    if act == 'sit':
        seated(d, i)
    elif act == 'sleep':
        asleep(d, i)
    elif act == 'fallen':
        fallen(d)
    else:
        standing(d, pose(k, age, act, i))
    return finished(s)


# ---------------------------------------------------------------- and what the little ones do: two legs, as far as anybody can see

STUB = {  # the chick's wings: letters of its down
    'shut': (('.4554.', '455443', '344433', '.23322', '..22..'), (4, 1)),
    'out': (('55.....', '4544...', '.344554', '..23443', '...2222'), (6, 2)),
    'up': (('.5....', '455...', '.4554.', '.34554', '..3443', '...222'), (5, 5))}
STEP = {'down': ('.Y.....', '.Yy....', 'oyyYyyH', '.YoyyH.'), 'up': ('.Y...', '.yy..', 'oYyy.', '..oHH')}
LITTLE = (Age(body=(-2, 6.4), size=(5.6, 4.6), head=(-.2, 8.4), feet=(-3.8, .4), side=(2.6, 1), z=.5, spring=3.4,
              tail=((-6.6, 7, .7), (-9, 6, .6), (-10.6, 8, .6)), tuft=1),
          Age(body=(-3, 10.4), size=(5.9, 5.2), head=(3.4, 14.6), feet=(-2.8, 1.2), side=(2.4, 1.6), z=.6, wing=.44, fore=(2.1, .9), claw=3.2, spring=5, deep=1.6,
              neck=(4, 3), tail=((-8, 9.4, .9), (-11.6, 7.2, .8), (-14.6, 8.4, .7), (-15.8, 11.8, .6)), tuft=1.3))


def little(age, act, i):
    """What an act moves: `body`, `head` (across, up), `feet`: near, far; `wing`: how it is held; `squash`; `low`: it sits."""
    d = STRIDES[age]
    if act == 'walk':
        near, far = trot(i, d, (2.4, 3.6)[age]), trot(i + 3, d, (2.4, 3.6)[age])
        bob = (0, 1.2, .5, 0, 1.2, .5)[i]
        nod = (-.8, .4, 1.4, -.8, .4, 1.4)[i] * (1, 1.5)[age]  # a hen's: its head waits, then catches up
        return dict(body=((0, .6, .4, 0, -.6, -.4)[i] * (1 - age), bob), head=(nod + .4, bob * .6 - .4 * (i % 3 == 2)), feet=(near, far), wing=('out', 'up', 'shut', 'out', 'up', 'shut')[i] if age == 0 else (SHUT, STIRS)[i % 3 > 0],
                    tail=((1, 0, -1, -1, 0, 1)[i], (0, 1.4, .6)[i % 3]))
    if act == 'windup':
        return dict(body=(-1 - i * .6, .4 + .4 * i), head=(-2 - i, 1.4 + i * (1, 1.4)[age]), feet=((-.6, 0), (.6, 0)), wing=('out', 'up')[i] if age == 0 else (LOOSE, HIGH)[i], tail=(1, 2 + i), face='cry')
    if act == 'attack':
        return [dict(body=(1, -.4), head=((2.6, 3.8)[age], (-3.4, -6.4)[age]), feet=((2, 0), (-1.6, 0)), wing='up' if age == 0 else HIGH, tail=(1, 3), face='cry'),
                dict(body=(1.4, -.8), head=((3.2, 4.8)[age], (-4.8, -9)[age]), feet=((2, 0), (-1.6, 0)), wing='out' if age == 0 else LOOSE, tail=(0, 3)),
                dict(body=(.8, 0), head=(1.6, (-1, -2.4)[age]), feet=((1, 0), (-.6, 0)), wing='shut' if age == 0 else STIRS, tail=(0, 1))][i]
    if act in ('joy', 'fly'):
        up = LITTLE[age].spring
        jump = (dict(body=(0, -1), head=(0, -1.8), wing='out' if age == 0 else LOOSE, tail=(1, 1)),
                dict(body=(0, .4), head=(0, 1.4), feet=((-.6, 1), (.8, .4)), up=up * .6, wing='up' if age == 0 else HIGH, tail=(-1, 2), face='cry'),
                dict(body=(0, .4), head=(0, .8), feet=((-1.4, 1.6), (1, 1)), up=up, wing='out' if age == 0 else LEVEL, tail=(1, 2), face='cry'),
                dict(body=(0, -.8), head=(0, -1.2), wing='shut' if age == 0 else LOOSE, tail=(0, 0)))
        return jump[i] if act == 'joy' else dict(jump[1 + i % 2], up=up + (0, 1, 1, 0)[i], face='calm')
    if act == 'sit':
        b = (0, .5, 1, .5)[i]
        return dict(body=(0, (-1.9, -5.2)[age] + b * .3), head=(-.4, (-1.4, -4.8)[age] + b * .7), low=True, wing='shut' if age == 0 else SHUT, tail=((0, .8, 0, -.8)[i], (-3, -7)[age]), face='shut' if i == 3 else 'calm')
    if act == 'sleep':
        return dict(body=(0, (-2.1, -5.4)[age] + i * .4), head=((-.8, -2.8)[age], (-2.6, -7.4)[age] + i * .6), low=True, wing='shut' if age == 0 else SHUT, tail=(0, (-4, -8)[age]), face='shut')
    if act == 'fallen':
        return dict(body=(-1, (-3, -6.6)[age]), head=((2.6, 4.6)[age], (-5, -11)[age]), low=True, flat=True, wing='out' if age == 0 else DROPS, tail=(0, (-5, -9)[age]), face='meek')
    b, wag = (0, .5, 1, .5)[i], (0, 1, 0, -1)[i]
    return dict(body=(0, b * .3), head=(0, b), wing='shut' if age == 0 else between(SHUT, STIRS, b * .6), tail=(wag * (.8, 1.4)[age], 0))


def small(s, row, act, i, age, coat):
    k, away = LITTLE[age], row == 1
    d = Beast(s, row, k if age else None, coat, age)
    d.k, key = k, dress(coat, age)
    how = dict(dict(body=(0, 0), head=(0, 0), feet=((0, 0), (0, 0)), tail=(0, 0), up=0, face='calm', low=False, flat=False), **little(age, act, i))
    d.up = round(how['up'])
    bx, by_ = k.body[0] + how['body'][0], k.body[1] + how['body'][1]
    hx, hy = k.head[0] + how['head'][0], k.head[1] + how['head'][1]
    rx, ry = k.size
    if how['flat']:
        rx, ry = rx * 1.12, ry * .72
    elif how['low']:
        rx, ry = rx * 1.06, ry * (.94 if age else .92)
    by_ = max(by_, ry - .5)
    if away:
        hx, hy = hx - .8, hy + (1, 1.6)[age]

    def leg(far):
        gx, gy = ((-k.side[0] if away else k.side[0]) * .5, k.side[1]) if far else (0, 0)
        fx, fy = how['feet'][far]
        x, y = d.x(k.feet[far] + fx + gx), d.y(fy + gy)
        if how['low']:
            if how['flat']:  # its feet out behind it
                x, y = d.x(bx - rx - .6 - far), d.y(.4 + far * 2)
                s.map(x - 3, y - 1, ('Hyy.', '.oyY') if age == 0 else ('Hyyy..', '..oyYY'), key)
            elif not far:
                s.map(d.x(k.feet[0] + 3.4), d.y(1), ('oyYyH',) if age == 0 else ('YyyyH.', '.oyYyH'), key)
            return
        if age == 0:
            rows = STEP['up' if fy > .8 or how['up'] else 'down']
            s.map(x - 1, y - len(rows) + 1, rows, dict(key, y=C('amber', 4 - far), Y=C('amber', 3 - far), o=C('amber', 2 - far)), 1)
        else:
            d.foreleg((d.x(bx + 1.6 + (k.feet[far] + gx) * .5), d.y(by_ - ry * .5)), (x, y), far)

    def body():
        m = s.blob(d.x(bx), d.y(by_), rx, ry)
        m |= s.limb((d.x(bx - rx * .5), d.y(by_ + ry * .1), ry * .62), (d.x(bx - rx * .98), d.y(by_ + ry * .42), .9))  # its rump, up
        if age:
            m |= s.limb((d.x(bx + rx * .45), d.y(by_ + ry * .3), k.neck[0]), (d.x((bx + rx * .5 + hx) / 2), d.y((by_ + hy) / 2 + .6), (k.neck[0] + k.neck[1]) / 2), (d.x(hx), d.y(hy - 1), k.neck[1]))
        fringe = np.mod(np.round(s.x + s.y * .6), 3) == 0
        m |= fringe & (move(m, 0, 1) | move(m, -1, 0)) & (s.y > d.y(by_ + ry * .4))  # down has no edge
        d.form(m, 'down', (.2, .66, .9))
        d.neck = m

    def wing():
        if age == 0:
            rows, (ax, ay) = STUB[how['wing']]
            s.map(d.x(bx - 1.2) - ax, d.y(by_ + .6) - ay, rows, key, 1)
        else:
            d.wing((d.x(bx + 1.4), d.y(by_ + 1.4)), how['wing'])

    def tail():
        d.tail(swung([(x + how['body'][0], max(.9, y + how['body'][1]), r) for x, y, r in k.tail], *how['tail']))

    if away:
        d.head((hx, hy), how['face']), leg(True), leg(False), body(), wing(), tail()
    else:
        if age and how['wing'][0] != 'shut':
            d.wing((d.x(bx + 2.6), d.y(by_ + 2.4)), HIGH if how['wing'] in (HIGH, LOOSE) else BEYOND, True)
        tail(), leg(True), leg(False) if not how['low'] else None, body(), leg(False) if how['low'] and not how['flat'] else None, wing(), d.head((hx, hy), how['face'])
        if how['flat']:
            leg(False)
    return finished(s)


def finished(s):
    c = s.c
    c.c = np.where(~c.a & (beside(c.a) > 3), move(c.c, 0, 1), c.c)  # no pinhole where two limbs meet
    return s.done()


if __name__ == '__main__':
    import sys
    from pets import ACTS
    ages = [int(a) for a in sys.argv[2:] if a.isdigit()] or range(5)
    coats = [a for a in sys.argv[2:] if a in COATS] or COATS[:1]
    only = [a for a in sys.argv[2:] if not a.isdigit() and a not in COATS]
    frames = [(act, i) for act, n, _, _ in ACTS + MORE for i in range(n) if not only or act in only]
    sheets = []
    for age in ages:
        for coat in coats:
            n = CELLS[age]
            wide = max(1, 1500 // (3 * n))
            sheet = Image.new('RGBA', (min(wide, len(frames)) * n, -(-len(frames) // wide) * 2 * n), (98, 163, 74, 255))
            for j, (act, i) in enumerate(frames):
                for row in (0, 1):
                    sheet.alpha_composite(draw(row, act, i, age, coat).image(), (j % wide * n, (j // wide * 2 + row) * n))
            sheets.append(sheet)
    out = Image.new('RGB', (max(q.width for q in sheets), sum(q.height for q in sheets)))
    y = 0
    for q in sheets:
        out.paste(q.convert('RGB'), (0, y))
        y += q.height
    big(out, 3).save(sys.argv[1])
