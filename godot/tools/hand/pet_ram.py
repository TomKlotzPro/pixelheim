"""The goat beside the hero, at its five ages: a kid all legs, a young one with two stubs and the post's bags, a billy with his beard and a small cloud
that has taken to following him, a great goat whose fleece is mist and whose horns are stone, moss and two flowers on them, and a thundercloud with
golden horns. Drawn with the beasts' forms (beasts.py), its faces by hand; its horns are paths, so they turn with its head, and its weather is puffs."""
import numpy as np
from beasts import Stage, trot
from kit import *
from pet_dog import beside, by, swung
from pets import ACTS

CELLS, COATS = (48, 72, 72, 96, 96), ('white', 'brown', 'black')
STRIDES = (4.75, 5, 5.25, 5.75, 6.25)  # none under 4.75: at the hero's own pace its feet would slide (Gait.MAX_FPS)
BODY = {3: (28, 42)}  # without its mist (pets.py)
FACE = {3: (45, 46), 4: (48, 45)}  # where its face is on the first frame, by its horn (pets.py)
MORE = (('charge', 4, 14, True), ('skid', 2, 6, True))  # what it does beside what they all do (pets.ACTS)
FLOOR = {48: 39, 72: 61, 96: 83}  # its ground line, a pixel above the sheet's (pets.GROUND)

# A coat: its ramp and its tones from light to dark; its weather's, mist, cloud and the little one's drizzle; its legs' matter below the knee, its hooves; then its face, letter by letter: 1-5 its hair from
# dark to light, f E e its ears and P p the pink in them, q the blaze down its brow, a A its muzzle, b under it, N n its nose, G g its beard.
COAT = {
    'white': dict(ramp='plaster', tone=(5, 4, 3, 2), mist=('mist', (5, 4, 3, 2)), moon=3, cloud=('mist', (5, 3, 2, 1)), drizzle=('mist', (4, 3, 2, 1)), leg=('plaster', (5, 4, 3, 2)), hoof=('cocoa', 2),
                  face={'12345': ('plaster', 1, 2, 3, 4, 5), 'fEe': ('plaster', 2, 3, 4), 'Pp': ('tan', 2, 3), 'q': ('plaster', 5), 'aAb': ('plaster', 3, 4, 2), 'nN': ('copper', 1, 2), 'Gg': ('plaster', 3, 4)}),
    'brown': dict(ramp='chestnut', tone=(4, 3, 2, 1), mist=('thaw', (5, 4, 3, 2)), moon=4, cloud=('rust', (4, 3, 2, 1)), drizzle=('rime', (5, 4, 3, 2)), leg=('cocoa', (3, 2, 1, 0)), hoof=('jet', 1),
                  face={'12345': ('chestnut', 0, 1, 2, 3, 4), 'fEe': ('chestnut', 1, 2, 3), 'Pp': ('tan', 1, 2), 'q': ('sand', 3), 'aAb': ('cocoa', 1, 2, 0), 'nN': ('jet', 0, 2), 'Gg': ('cocoa', 1, 2)}),
    'black': dict(ramp='jet', tone=(3, 2, 1, 0), mist=('tar', (4, 3, 2, 1)), moon=4, cloud=('tar', (3, 2, 1, 0)), drizzle=('tar', (4, 3, 2, 1)), leg=('jet', (3, 2, 1, 0)), hoof=('pelt', 3),
                  face={'12345': ('jet', 0, 0, 1, 2, 3), 'fEe': ('jet', 0, 1, 2), 'Pp': ('wine', 1, 2), 'q': ('pelt', 5), 'aAb': ('pelt', 3, 4, 2), 'nN': ('jet', 0, 2), 'Gg': ('pelt', 2, 3)}),
}


def dress(coat):
    k = {letter: C(ramp, tone) for letters, (ramp, *tones) in COAT[coat]['face'].items() for letter, tone in zip(letters, tones)}
    return dict(k, k=INK, o=C('amber', 3), w=C('jet', 4), r=C('wine', 3), R=C('wine', 1))


def faced(calm, back, at, low, lat):
    """Its faces: `calm`, and from it `shut` (asleep), `meek` (no frown), `bleat`, `chew`; `back`, the back of its head; `low`, its head brought down
    for a charge, `lowback` the same seen from behind."""
    calm, back, low = [[row for row in rows.split('\n') if row.strip()] for rows in (calm, back, low)]
    eyes = next(j for j, row in enumerate(calm) if 'o' in row or 'w' in row)
    lip = next(j for j, row in enumerate(calm) if 'bb' in row)
    bare = lambda row: ''.join(ch if ch != 'k' else '4' if n < len(row) / 2 else '3' for n, ch in enumerate(row))
    meek = calm[:eyes - 1] + [bare(calm[eyes - 1])] + calm[eyes:]
    shut = meek[:eyes] + [meek[eyes].replace('o', 'k').replace('w', 'k')] + meek[eyes + 1:]
    open_ = calm[lip].index('b')
    wide = [calm[lip][:open_ + 1] + 'RRRR'[:calm[lip].count('b') - 2] + calm[lip][open_ + 1 + calm[lip].count('b') - 2:], calm[lip]]
    return {'calm': (calm, at), 'meek': (meek, at), 'shut': (shut, at), 'bleat': (calm[:lip] + wide + calm[lip + 1:], at), 'chew': (calm[:lip] + [row[1:] + '.' for row in calm[lip:]], at),
            'back': (back, at), 'low': (low, lat), 'lowback': ([row.translate(str.maketrans('koaAbnNgGqw', '33322221143')) for row in low], lat)}


# Its calm face, the back of its head, and its head brought low, its brow before it: rows, and where the neck enters.
KID = faced('''
.....4554.......
....455443......
ee..4544443..ee.
eepe4554q443epPe
.epp455qq433pPE.
..Ee5kk4q3kkPE..
....4kw4q3kw....
....45444q33....
.....4544aa3....
......344aaNn...
.......3abnn....
........bbb.....''', '''
.....4554.......
....455443......
ee..4544443..ee.
eeee45544433eEEf
.eEE44544433EEf.
..Ef34444333.f..
....34443333....
....33443323....
.....333332.....
......2222......''', (6, 8), '''
.......4554...
.ee...455443..
eepe.4544444..
.epp4554q443ee
..Ee455qq433pP
....5kk4q3kkE.
....4kw4q3kw..
....45444q33..
...45444q33...
...344aa33....
..Nn4aaa......
..nnbab.......
...bbb........''', (6, 5))
YOUNG = faced('''
.....45544.......
....4554443......
ee..45444433..ee.
eepe4554q4433epPe
.eppE455qq433pPE.
..EE.5kk4q3kk.E..
.....4ok4q3ok....
.....4544q333....
.....34544q33....
......3454aa3....
......3344aaNn...
.......334aann...
........3bbbb....
.........bbb.....''', '''
.....45544.......
....4554443......
ee..45444433..ee.
eeeE455444433eEEf
.eEEE44544433EEf.
..EE.34444333.f..
.....34443333....
.....33443323....
.....33343322....
......333322.....
.......2222......''', (6, 9), '''
........45544..
.ee...4554443..
eepe.455444443.
.eppE4554q4433e
..EE4554qq433pP
....4kk4qq3kkE.
....44ok4q3ok..
....4544qq33...
...45444q333...
...34544q33....
...344aa33.....
..Nn4aaa3......
..nnaaab.......
...bbbb........''', (7, 5))
BILLY = faced('''
.....45544.......
....4554443......
ee..45444433..ee.
eeeE4554q4433eeEe
.eppE455qq433pPE.
..EE4kkk4q3kkkE..
....44ok4q3ok....
....4544qq333....
....34544q333....
.....34544q33....
.....33454aaa....
......3344aaNn...
......3334aann...
.......gbbbbb....
.......gGgbb.....
.......gGGg......
........gGg......
........gG.......
.........G.......''', '''
.....45544.......
....4554443......
ee..45444433..ee.
eeeE455444433eEEf
.eEEE44544433EEf.
..EE344444333.f..
....334443333....
....333443323....
.....33343322....
.....33333322....
......333322.....
.......2222......''', (6, 9), '''
........45544...
.ee...45544433..
eeeE.455544433..
.eppE4554q44333e
..EE4554qq4333pP
....kkkk4qq3kkkE
....444ok4q3ok..
....4544qqq33...
...45444qq333...
...34544q333....
...33444aa3.....
..Nn444aaa......
..nn4aaaab......
...bbbbb........
..gGgbb.........
..gGGg..........
.gGg............''', (7, 6))
GREAT = faced('''
.....455544.......
....45554443......
....45544443......
ee..454444433..ee.
eeeE4554q444433eEe
.eppE4554qq44333E.
..E4kkkk4qq3kkkk..
...4444ok4q33ok...
...45444qqq3333...
....4544qqq333....
....34544qq333....
....334544q33a....
.....33454aaaa....
.....33344aaaNn...
......3334aannn...
......ggbbbbbb....
......gGggbbb.....
......gGGgg.......
.......gGGg.......
.......gGGg.......
........gG........
........G.........''', '''
.....455544.......
....45554443......
....45544443......
ee..454444433..ee.
eeeE4554444433eEEf
.eEEE45544443EEEf.
..E344444433333...
...334444433332...
...333444333322...
....33344433322...
....3333333322....
.....333333322....
......3333222.....
.......2222.......''', (7, 10), '''
........455544....
.ee...455544433...
eeeE.45554444333..
.eppE45554q44333ee
..EE45544qq44333pP
....kkkkk4qq3kkkkE
....4444ok4qq3ok..
....45444qqq333...
...454444qqq333...
...345444qq333....
...3345444q33.....
...33344aaa3......
..Nnn44aaaa.......
..nnn4aaaab.......
...bbbbbbb........
..gGggbb..........
..gGGg............
..gGGg............
...gg.............''', (8, 7))
ROYAL = faced('''
......455544.......
.....45555443......
.....455544443.....
ee...455444443..ee.
eeeE.4554q4444.eeEe
.eppE45554qq44333E.
..EE4kkkk44qq3kkkk.
....4444ok4qq33ok..
....454444qqq3333..
.....45444qqq333...
.....345444qq333...
.....334544qq33a...
......334544aaaa...
......333444aaaNn..
.......3334aaannn..
.......ggbbbbbbb...
.......gGggbbbb....
.......gGGGgg......
.......ggGGGg......
........gGGGg......
........ggGGg......
.........gGg.......
.........G.........''', '''
......455544.......
.....45555443......
.....455544443.....
ee...455444443..ee.
eeeE.455444444.eEEf
.eEEE4555444433EEf.
..EE344444443333...
....334444443333...
....333444433332...
....333344433322...
.....33333333222...
.....33333333222...
......333333222....
.......3332222.....
........2222.......''', (7, 10), '''
.........455544....
.ee....4555444433..
eeeE..455554444333.
.eppE455554q444333e
..EE.4555qqq444333p
....kkkkk4qqq3kkkkE
....4444ok4qqq3ok..
....454444qqq3333..
...4544444qqq333...
...3454444qq333....
...33454444q33.....
...333444aaa3......
..Nnn444aaaa.......
..nnn44aaaab.......
...bbbbbbbb........
..gGggbbb..........
..gGGGgg...........
..ggGGg............
...gGg.............''', (8, 7))
HEADS = (KID, YOUNG, BILLY, GREAT, ROYAL)


# ---------------------------------------------------------------- its horns: a path from the brow, forward and up, then how thick; the far one's is set off

class Horn:
    def __init__(self, path, far, ramp='boulder', tones=(5, 4, 3, 2), ring=3, shines=False, stone=False):
        self.path, self.far, self.ramp, self.tones, self.ring, self.shines, self.stone = path, far, ramp, tones, ring, shines, stone


def curl(r, thick, turns, wide=.9, start=.35, end=.0):
    """Up from the brow, back, down, and forward again beside the cheek, `turns` times round, closer as it goes."""
    out = []
    for k in np.linspace(0, 1, int(26 * turns)):
        a, far = start + k * turns * 2 * np.pi, r * (1 - k) + end * k
        out.append((far * np.cos(a) * wide - r * np.cos(start) * wide, far * np.sin(a) - r * np.sin(start), thick[0] * (1 - k) + thick[1] * k))
    return out


HORNS = (
    None,
    Horn(((0, 0, 1.2), (-.5, 2, 1), (-1.3, 3.8, .6)), (4, .2, 1)),
    Horn(((0, 0, 1.9), (-1, 3.6, 1.8), (-3.6, 6.6, 1.5), (-7, 8, 1.1), (-10.4, 7.4, .6)), (4.4, .6, .9)),
    Horn(curl(6.8, (3.9, 1.3), 1.12, end=3.8), (7, .4, .8), 'stone', (4, 3, 2, 1), 5, stone=True),
    Horn(curl(9.2, (3.5, 1), 1.5, end=3.4), (8, .4, .8), 'crown', (5, 4, 3, 2), 3, True),
)


def horn(d, at, h, far=False, turn=0.):
    """One horn from `at` on the sheet, turned forward by `turn` (radians)."""
    s = d.s
    k = h.far[2] if far else 1
    c, n = np.cos(turn), np.sin(turn)
    pts = [((x * c + y * n) * k * (.7 if far and len(h.path) > 6 else 1), (y * c - x * n) * k, w * k) for x, y, w in h.path]
    dense = []
    for (x0, y0, w0), (x1, y1, w1) in zip(pts, pts[1:]):
        m = max(1, int(np.hypot(x1 - x0, y1 - y0) / .35))
        dense += [(x0 + (x1 - x0) * i / m, y0 + (y1 - y0) * i / m, w0 + (w1 - w0) * i / m) for i in range(m)]
    dense.append(pts[-1])
    run, last, off, near = np.zeros((s.n, s.n)), None, np.zeros((s.n, s.n)), np.full((s.n, s.n), 99.)
    m, tone, along = np.zeros((s.n, s.n), bool), np.zeros((s.n, s.n), int), np.zeros((s.n, s.n))
    long = 0.
    for x, y, w in dense:
        ux, uy = (1, 0) if last is None else (x - last[0], y - last[1])
        long += 0 if last is None else np.hypot(ux, uy)
        last = (x, y)
        dx, dy = s.x - (at[0] + x), s.y - (at[1] - y)
        on = dx * dx + dy * dy <= w * w
        light = -(dx * .6 + dy * .8) / w
        t = np.where(light > .3, h.tones[0], np.where(light > -.25, h.tones[1], np.where(light > -.65, h.tones[2], h.tones[3])))
        m |= on
        tone, run = np.where(on, t, tone), np.where(on, long, run)
        closer = on & ((np.hypot(dx, dy) < near) | (long - along > 6))
        near, along = np.where(closer, np.hypot(dx, dy), near), np.where(closer, long, along)
        off = np.where(closer, (dx * uy + dy * ux) / max(.01, np.hypot(ux, uy)) / w, off)
    if far:
        tone = np.maximum(tone - 1, 1)
    ridge = m & (run % h.ring < 1) & (run > 1) & (run < long - 1.5)
    tone = np.where(ridge, np.maximum(tone - 1, 1), tone)
    apart = np.zeros_like(m)
    for dx, dy in ((1, 0), (0, 1), (-1, 0), (0, -1)):
        apart |= m & move(m, dx, dy) & (move(run, dx, dy, 0) - run > 5)  # one turn of it over the last
    s.c.shade(grow(m) & ~m, -2)
    s.c.fill(m, h.ramp, np.where(apart, 0, tone))
    if h.shines:
        s.c.glow = np.where(m & ~apart & (tone > 2), C(h.ramp, 0) + tone - 1, s.c.glow)
    if h.stone:  # a vein of light in it, moss where the rain stays, and what the birds sowed there
        vein = np.zeros_like(m)
        for at_, deep in ((5, .2), (10.6, .9), (15.4, -.2), (21, .7), (26.4, .1), (31.6, .8)):  # cracks, from its inner edge outward
            vein |= m & ~apart & (np.abs(along - at_ - 2.4 * off - .9 * np.sin(off * 5)) < .62) & (off < deep)
        s.c.fill(vein, 'ice', 3 - far)
        s.c.glow = np.where(vein, C('ice', 3 - far), s.c.glow)
        top = m & ~move(m, 0, 1)
        moss = (top | (move(top, 0, 1) & (np.sin(s.x * 1.9) > -.3)) | (move(top, 0, 2) & (np.sin(s.x * 1.3) > .5))) & m & (run < 17)
        s.c.fill(moss, 'moss', np.where(top, 4, 3))
        if not far:
            for k, petals in ((5, 'plaster'), (13, 'petal')):
                y, x = np.argwhere(top & (np.abs(run - k) < 1.6)).mean(0).round().astype(int) if (top & (np.abs(run - k) < 1.6)).any() else (0, 0)
                if y:
                    s.map(x - 1, y - 2, ('.p.', 'pap', '.p.'), {'p': C(petals, 5 if petals == 'plaster' else 3), 'a': C('amber', 4)})
    s.hand |= m


# ---------------------------------------------------------------- its weather

def heap(s, puffs, ramp, tones, before=1):
    """A cloud: puffs (across, down, radius), the back ones first, each lit from the upper left and all of it darker below."""
    whole, tone = np.zeros((s.n, s.n), bool), np.zeros((s.n, s.n), int)
    top, foot = min(y - r for _, y, r in puffs), max(y + r for _, y, r in puffs)
    for x, y, r in puffs:
        dx, dy = s.x - x, s.y - y
        on = dx * dx + dy * dy <= r * r
        light = (-.5 * dx - .68 * dy + .54 * np.sqrt(np.maximum(0, r * r - dx * dx - dy * dy))) / r + .22 - .6 * (s.y - top) / (foot - top)
        t = np.select([light > .68, light > .3, light > -.16], tones[:3], tones[3])
        rim = on & ~move(on, 0, 1) & (light > .2)
        whole, tone = whole | on, np.where(on, np.where(rim, np.minimum(t + 1, tones[0] + 1), t), tone)
    s.c.shade(grow(whole) & ~whole, -before)
    s.c.fill(whole, ramp, tone)
    s.hand |= whole
    return whole


def bank(s, x0, x1, y, high, ramp, tones):
    """A bank of mist from `x0` to `x1`, `high` at its thickest, thin at both its ends and lit along its top."""
    x0, x1 = max(3, x0), min(s.n - 4, x1)
    k = (s.x - (x0 + x1) / 2) / max(1, (x1 - x0) / 2)
    up = s.y - y - .7 * np.sin(s.x * .32 + y)
    m = (x1 > x0 + 2) & (np.abs(k) < 1) & (np.abs(up) <= np.maximum(.5, high * np.sqrt(np.clip(1 - np.abs(k) ** 2.4, 0, 1))))
    s.c.fill(m, ramp, np.where(~move(m, 0, 1), tones[0], np.where(~move(m, 0, -1) & (high > 1.2), tones[2], tones[1])))
    s.hand |= m
    return m


# ---------------------------------------------------------------- the bodies: across from the middle, up from the ground

class Age:
    """A goat's measures. hip, sho, head: where they are; `round`: how thick at the hip, the belly, the chest; `neck`: at its root, at the head; `leg`:
    at its top, its knee, its foot; `deep`: how much higher on the picture its far end stands; `side`: its far legs, across and up; `z`: its size,
    a grown billy's being 1; `spring`: how high it leaps for joy; `tail`: root to tip; `shag`: how long the hair under it hangs; `brow`: where its near
    horn grows, from its neck's end; `low`: the same, its head brought low; `bags`: what it carries; `weather`: what it is made of by then."""
    shag, bags, weather = 0, 0, None

    def __init__(self, **k):
        self.__dict__.update(k)


AGES = (
    Age(hip=(-3.8, 10.8), sho=(1.2, 11.1), head=(3.4, 15.2), round=(2.3, 2.1, 2.5), neck=(1.7, 1.5), leg=(1.2, .75, .7), deep=1, side=(1.7, 1), z=.72, spring=6,
        tail=((-5.8, 12, 1), (-7, 14, .7)), brow=(0, 0), low=(0, 0)),
    Age(hip=(-6.4, 12.8), sho=(2.4, 13.2), head=(6.2, 18.4), round=(3.3, 3.3, 3.5), neck=(2.5, 2.1), leg=(1.7, 1, .85), deep=1.6, side=(2.2, 1.6), z=.9, spring=6,
        tail=((-9.2, 14.6, 1.2), (-11.2, 16.6, .8)), brow=(-1, 8), low=(2, 6), bags=1),
    Age(hip=(-7.6, 13.6), sho=(3, 14.2), head=(7.2, 19.4), round=(4, 4.4, 4.7), neck=(3.4, 2.8), leg=(2.1, 1.2, 1), deep=2, side=(2.4, 2), z=1, spring=4,
        tail=((-10.8, 15.6, 1.4), (-13, 17.8, .9)), brow=(-1, 8), low=(2, 6), bags=2, shag=2.4),
    Age(hip=(-10, 16.2), sho=(3.6, 17), head=(9.4, 23.4), round=(5, 5.6, 6.2), neck=(4.8, 4), leg=(2.7, 1.5, 1.25), deep=2.2, side=(2.8, 2.2), z=1.2, spring=3,
        tail=((-14, 18.4, 1.7), (-16.4, 20.8, 1.1)), brow=(-2, 8), low=(3, 6), bags=3, weather='mist'),
    Age(hip=(-11.4, 18.4), sho=(4.4, 19.4), head=(11, 27), round=(5.7, 6.3, 7), neck=(5.6, 4.7), leg=(3, 1.7, 1.4), deep=2.6, side=(3.2, 2.4), z=1.36, spring=2.4,
        tail=((-16, 21, 2), (-18.6, 23.6, 1.3)), brow=(-2, 9), low=(3, 7), bags=4, weather='storm'),
)


class Pose:
    """The goat standing; `move` moves what an act moves. feet: near fore, far fore, near hind, far hind."""

    def __init__(self, k):
        self.hip, self.sho, self.head, self.tail = k.hip, k.sho, k.head, k.tail
        (hx, _), (sx, _) = k.hip, k.sho
        self.feet = [(sx + .4, 0), (sx + 1 * k.z, 0), (hx - 1.8 * k.z, 0), (hx + .6 * k.z, 0)]
        self.face, self.dx, self.up, self.turn, self.sway = 'calm', 0, 0, 0., 0

    def move(self, k, hip=(0, 0), sho=(0, 0), head=(0, 0), tail=(0, 0), feet=None, face='calm', dx=0., up=0., turn=0., sway=0):
        """All of it in the billy's measures, scaled to this one's size."""
        z = k.z
        self.hip, self.sho, self.head = by(k.hip, hip[0] * z, hip[1] * z), by(k.sho, sho[0] * z, sho[1] * z), by(k.head, head[0] * z, head[1] * z)
        self.tail = swung([(x + hip[0] * z, y + hip[1] * z, r) for x, y, r in k.tail], tail[0] * z, tail[1] * z)
        if feet:
            self.feet = [(x + a * z, b * z) for (x, _), (a, b) in zip(self.feet, feet)]
        self.face, self.dx, self.up, self.turn, self.sway = face, dx * z, up, turn, sway
        return self


LOW = (5, -9.4)  # where its head goes for a charge, from where it holds it


def pose(k, age, act, i):
    z, p = k.z, Pose(k)
    if act == 'walk':
        d = STRIDES[age] / z
        high = (3, 3.4, 3, 3.4, 3.6)[age] / z
        feet = trot(i, d, high), trot(i + 3, d, high), trot(i + 3, d, high * .8), trot(i, d, high * .8)
        steps = [(x + under, y) for (x, y), under in zip(feet, (.6, 0, 1.2, -1.2))]  # each foot swings about its own hip or shoulder
        bob, lag = (0, 1, .4, 0, 1, .4)[i], (0, .6, 1, 0, .6, 1)[i]
        return p.move(k, (0, bob * .5), (0, bob), (.5 + lag * .5, bob * .7 - .6), (0, lag * .5), steps, sway=round(lag))
    if act == 'windup':
        return p.move(k, (-1.4, .4), (-1.8, -1.4), (LOW[0] - 2.4, LOW[1] + 1.6 - i * .6), (1, 1 + i), (((4.6, 3.4), (.6, 0), (-2, 0), (.4, 0)), ((-2.6, 0), (.6, 0), (-2, 0), (.4, 0)))[i], 'low', turn=1.)
    if act == 'charge':
        return p.move(k, *(((0, .6), (.6, -.6), LOW, (-1, 1), ((5.6, 3), (3.6, 4), (-5.6, .6), (-6.4, 0))),
                           ((.4, 1.4), (.6, -.8), (LOW[0], LOW[1] - .6), (-1, 2), ((3.6, 0), (5.6, .8), (-4, 3.6), (-6.6, 2.4))),
                           ((.8, 1.6), (.2, .2), (LOW[0], LOW[1] + .4), (-1, 3), ((-1.4, 0), (1.2, 0), (2.4, 3), (.4, 4))),
                           ((.4, .4), (0, .8), (LOW[0], LOW[1] + .8), (-1, 2), ((-2.6, 3.4), (-1.6, 2.6), (3.6, 0), (2.2, .6))))[i], 'low', up=(1, 0, 0, 0)[i], turn=1., sway=i % 2)
    if act == 'skid':
        return p.move(k, (-1, -3.4 + i * .8), (-2, .6), (-2.6, 1 - i * .4), (0, 3), ((6.4, 0), (5, 0), (4.6, 0), (3.6, 0)), 'calm', turn=-.2)
    if act == 'attack':
        return p.move(k, *(((.6, .8), (2, -1.6), LOW, (-1, 2), ((3.4, 0), (2, 0), (-4.6, 0), (-3.4, 0)), 'low', 2 if age < 4 else 1, 0, 1.),
                           ((0, -.8), (1.6, 2.8), (3, 1.6), (0, 3), ((6.4, 5), (5, 3.4), (-3.4, 0), (-1.8, 0)), 'calm', 3, 0, -.25),
                           ((0, 0), (.6, .4), (1, -.6), (0, 1), ((1.4, 0), (.6, 0), (-1, 0), (.4, 0)), 'calm', 1.4))[i])
    if act == 'joy':
        up = k.spring
        return p.move(k, *(((0, -1.6), (0, -2), (0, -2.4), (0, 2), ((1, 0), (.4, 0), (-1, 0), (.4, 0)), 'meek'),
                           ((0, 1.4), (-.6, 1.8), (-1, 2.8), (0, 3), ((2, -.2), (3, 1), (-3, 0), (-1.6, 1)), 'bleat', 0, up),
                           ((0, 2.4), (0, .6), (.6, .6), (0, 4), ((1, .6), (2.4, 1.6), (-4.4, 2.6), (-3, 3.4)), 'bleat', 0, up * .8),
                           ((0, -1), (0, -1.6), (.4, -2), (0, 1), ((1, 0), (.4, 0), (-.6, 0), (.4, 0)), 'meek'))[i])
    b = (0, .5, 1, .5)[i] * min(1, z)
    p.sho, p.head, p.tail = by(k.sho, 0, b * .6), by(k.head, 0, b), swung(k.tail, (0, .8, 0, -.6)[i], (0, .4, 0, .2)[i])
    return p


# A bag of the post's, its flap over it and its buckle; the corner of a letter.
BAGS = (
    (('.ww..', '34443', '33332', '2bB21', '22211', '.111.'), 'boot'),
    (('.wwW...', '3444443', '3433332', '2333321', '22bB221', '2211211', '.11111.'), 'boot'),
    (('.wwWw....', '344444443', '343333332', '333333322', '222bB2221', '221111211', '222112111', '.1111111.'), 'boot'),
    (('.wwWw....', '344444443', '343333332', '333333322', '222bB2221', '221111211', '222112111', '.1111111.'), 'oxblood'),
)
FRAMES = {act: n for act, n, _, _ in ACTS + MORE}
STREAMS = {'walk': (1.3, 1), 'charge': (1.9, 3), 'attack': (1.7, 2), 'windup': (.7, -2), 'skid': (.5, -3), 'sit': (.8, 1), 'sleep': (.7, 1), 'fallen': (.8, 1)}  # how far its mist goes behind it, and how much it lifts
LIGHTNING = {'mist': ('soul', 3), 'rust': ('amber', 3), 'tar': ('umbra', 3)}  # what is inside each cloud: its ramp, its first tone
STRUCK = (('windup', 1), ('attack', 0))  # when its own lightning runs down to its horn
LOCKS = ((4, .8), (3, 1.1), (5, .85), (4, 1.05), (3, .75), (5, 1.1), (4, .9))  # its hair's: how wide, how long


class Goat:
    """One frame of it: its stage, its matter, and where a point of the pose falls."""

    def __init__(self, s, row, age, p, coat, act, i):
        self.s, self.age, self.k, self.p, self.away, self.act, self.i = s, age, AGES[age], p, row == 1, act, i
        self.coat = COAT[coat]
        self.letters = dress(coat)
        self.air = np.zeros((s.n, s.n), bool)  # what of it is mist or cloud: the line round that is its own darker tone
        self.fore, self.hind = (self.k.deep + .6, 0) if self.away else (0, self.k.deep)

    def x(self, x):
        return self.s.mid + x + self.p.dx

    def y(self, y):
        return self.s.floor - y - self.p.up

    def form(self, m, cuts=(.16, .58, .86), low=0, before=1):
        self.s.form(m, self.coat['ramp'], [max(0, q - low) for q in self.coat['tone']], cuts, before)

    def leg(self, pts, foot, far, front):
        """A leg: hair to the knee, thin and dark below on some; its hoof."""
        s, z, (px, py) = self.s, self.k.z, foot
        whole = s.limb(*pts)
        s.c.shade(grow(whole) & ~whole, -1)
        self.form(whole, (.12, .5, .8), far, 0)
        ramp, tones = self.coat['leg']
        shank = whole & (s.y > pts[2][1] - .6)
        s.form(shank, ramp, [max(0, q - far) for q in tones], (.12, .5, .8), 0)
        e = self.k.leg[2]
        hoof = s.limb((px + .1, py - e * .6, e), (px + .8 * z, py - e * .4, e)) & (s.y > py - (1.6 if z < 1 else 2.4)) & (s.y <= py + .5)
        ramp, tone = self.coat['hoof']
        s.c.fill(hoof, ramp, max(0, tone - far))
        s.hand |= hoof

    def tail(self, pts=None):
        pts = pts or [(x, y + self.hind * .6, r) for x, y, r in self.p.tail]
        self.form(self.s.limb(*[(self.x(x), self.y(y), r) for x, y, r in pts]), (.3, .7, .9))

    def trunk(self, *pts):
        """Its back and its flank, through the points (hip first, chest last), and the hair that hangs under it."""
        s = self.s
        pts = [(self.x(x), self.y(y), r) for x, y, r in pts]
        self.body, self.back = s.limb(*pts), pts
        if self.k.weather:
            self.body = (self.mist if self.k.weather == 'mist' else self.storm)(*pts)
            return
        self.form(self.body)
        if self.k.shag:
            self.fringe(self.body, pts[0][0] + 1, pts[-1][0] + pts[-1][2] * .5, self.k.shag)

    def mist(self, hip, mid, chest):
        """Its fleece lies about it in banks, as the morning does on a hill, and goes off behind it."""
        s, z, (ramp, tones) = self.s, self.k.z, self.coat['mist']
        (hx, hy, rh), (mx, my, rw), (sx, sy, rc) = hip, mid, chest
        t, (long, lift) = self.i * 2 * np.pi / FRAMES.get(self.act, 1), STREAMS.get(self.act, (.78, 0))
        m = heap(s, [(hx + 1, hy, rh * .7), (mx, my, rw * .9), (sx, sy, rc * .96)], ramp, tones[1:] + (max(0, tones[3] - 1),))
        for n, (up, back, on, high) in enumerate(((12.6, 2, 3, 1.3), (7.8, 12, 2, 2.6), (2, 19, 5.2, 3.3), (-3.6, 9, 5.6, 2.7), (-8.4, 15, 1, 1.7))):
            drift, k = 1.6 * np.sin(t + n * 2.1), np.clip((up + 8) / 20, 0, 1)
            y = my - up - lift * .4 * (n % 3)
            one = bank(s, hx - back * long + drift, sx + on + drift * .5, y, high, ramp, [max(0, q - (up < 0) - (up < -6)) for q in tones])
            m |= one
            if n in (1, 2, 4):  # its end has come away
                m |= bank(s, hx - (back + 7.4) * long + 2 * drift, hx - (back + 2.4) * long + 2 * drift, y - .4 * drift, (1.5 if n == 2 else .9), ramp, [max(0, q - 1 - (up < -6)) for q in tones])
            s.c.glow = np.where(one, np.where(~move(one, 0, 1) & (up > -7), C(ramp, self.coat['moon'] - (up < 0)), -1), s.c.glow)
        self.air |= m
        return m

    def storm(self, hip, mid, chest):
        """A cloud with a goat in it."""
        s, z, (ramp, tones) = self.s, self.k.z, self.coat['cloud']
        (hx, hy, rh), (mx, my, rw), (sx, sy, rc) = hip, mid, chest
        t, (_, lift) = self.i * 2 * np.pi / FRAMES.get(self.act, 1), STREAMS.get(self.act, (1, 0))
        b = lambda n, much=.6: much * np.sin(t + n * 1.7)
        lean = -lift * .8
        m = heap(s, [(x + mx + (lean * (up - 20) / 9 if up > 20 else 0), self.s.floor - self.p.up - up + (my - self.y(self.k.hip[1])) + b(n, .5), r) for n, (x, up, r) in enumerate((
            (-9, 56, 4), (-17, 52, 3), (-3, 52, 4.6), (-12, 49, 6.6), (-21, 46, 3.4), (4, 45, 3.6), (-4, 43, 7), (-15, 40, 5.4), (-21, 37, 2.6), (5, 36, 5), (-7, 33, 9), (-17, 29, 4.4), (3, 28, 8), (-14, 23, 6),
            (10, 23, 4), (-6, 20, 8.6), (-16, 16, 3.6), (5, 17, 7.4), (11, 15, 3), (-12, 12, 4), (-5, 10.6, 4.4), (2, 10, 3.6), (7, 11.6, 3)))], ramp, tones)
        ramp, first = LIGHTNING[ramp]
        far = np.hypot(s.x - mx + 5, (s.y - my + 11) * .8)
        depth = np.searchsorted(-np.array(tones), -(s.c.c % 8))  # 0 on the brow of a puff, 3 in a gap
        burns = first + 2 - (far > 7) - (far > 12) - (far > 16) - (3 - depth)
        inside = m & ~grow(~m) & (burns >= first - 1)
        self.air |= m
        self.cloud = mx, my
        s.c.glow = np.where(inside, C(ramp, 0) + np.clip(burns, 0, first + 1), s.c.glow)
        return m

    def bolt(self, *pts):
        """Its lightning, from point to point."""
        s, (ramp, first) = self.s, LIGHTNING[self.coat['cloud'][0]]
        jag = []
        for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
            n = max(2, round(np.hypot(x1 - x0, y1 - y0) / 4))
            jag += [(x0 + (x1 - x0) * f / n + (1.8 if f % 2 else -1.8) * (0 < f) * (y1 - y0) / np.hypot(x1 - x0, y1 - y0), y0 + (y1 - y0) * f / n - (1.8 if f % 2 else -1.8) * (0 < f) * (x1 - x0) / np.hypot(x1 - x0, y1 - y0), .5) for f in range(n)]
        m = s.limb(*jag, (*pts[-1], .5))
        side = grow(m) & ~m & (self.air | s.c.a)
        for on, tone in ((side, first - 1), (m, first + 1)):
            s.c.fill(on, ramp, tone)
            s.c.glow = np.where(on, C(ramp, tone), s.c.glow)
        s.hand |= m | side

    def follower(self):
        """The small cloud that has taken to following it: it hurries when the goat does, hops when it does, and minds when somebody strikes it."""
        s, p, (ramp, tones) = self.s, self.p, self.coat['drizzle']
        late, up, r = {'walk': (3, 0, 0), 'charge': (7, -1, -.3), 'skid': (-4, 1, .2), 'attack': (4, 0, .2), 'windup': (0, 2, .5), 'joy': (0, 4, .2), 'sleep': (0, -3, -.2), 'sit': (1, -1, 0)}.get(self.act, (1, 0, 0))
        t = self.i * 2 * np.pi / FRAMES[self.act]
        x, y = self.x(p.hip[0] + 1 - late + .8 * np.sin(t)), self.y(p.hip[1] + 14.6 + up + .5 * np.cos(t))
        lean = .5 * late
        self.cloud = x, y
        self.air |= heap(s, [(x + 1 - lean, y - 2.6, 3 + r), (x - 3.4 - lean, y - .8, 2.5 + r), (x + 4.4 - lean * .5, y - .6, 2.4 + r), (x - 6, y + 1.2, 1.7), (x - 2, y + .8, 2.6), (x + 2.4, y + .8, 2.7), (x + 6.4, y + 1.4, 1.5)], ramp, tones, 0)

    def rain(self, c, x0, x1, y0, y1):
        """What its cloud lets fall, where there is nothing else on the frame that is done: each drop three rows lower a frame."""
        n = FRAMES[self.act]
        for j, x in enumerate(range(round(x0), round(x1) + 1, 3)):
            long = max(4, y1 - y0)
            y = round(y0 + (j * 5 + self.i * long / n * (1 + (n > 4))) % long)
            if y < y1 and not c.a[y:y + 2, x].any():
                c.c[y:y + 2, x] = C('blue', 2 + (j % 2)), C('blue', 2)

    def fringe(self, m, x0, x1, long):
        """Hair hanging from the lower edge of `m`, between two places, in broad uneven locks."""
        s, tones, x, j = self.s, self.coat['tone'], x0, 0
        hang, part = np.zeros_like(m), np.zeros_like(m)
        while x < x1:
            wide, deep = LOCKS[j % len(LOCKS)]
            ys = np.nonzero(m[:, min(s.n - 1, max(0, round(x + wide / 2)))])[0]
            if len(ys):
                y, sway = ys[-1], self.p.sway * .6
                lock = s.poly((x - 1, y - 2), (x + wide, y - 2), (x + wide - .6 - sway, y + deep * long * .74), (x + wide * .4 - sway, y + deep * long), (x - 1 - sway * .5, y + deep * long * .7))
                part |= lock & ~move(lock, -1, 0) & (s.y >= y - 1)
                hang |= lock
            x, j = x + wide, j + 1
        s.c.shade(grow(hang) & ~hang & ~m, -1)
        s.c.fill(hang, self.coat['ramp'], tones[2])
        s.c.fill(part, self.coat['ramp'], tones[3])
        s.hand |= hang

    def head(self):
        s, k, z, p = self.s, self.k, self.k.z, self.p
        nx, ny = self.x(p.head[0]), self.y(p.head[1] + self.fore * .8)
        sx, sy = self.x(p.sho[0]), self.y(p.sho[1] + self.fore * .6)
        n = s.limb((sx + .8 * z, sy - .8 * z, k.neck[0]), (nx, ny, k.neck[1]))
        a, b, c, e = self.coat['tone']
        s.form(n, self.coat['ramp'], (a, b, b, c), (.2, .55, .85), 0)
        low = p.face == 'low'
        if k.weather:  # his ruff
            ramp, tones = self.coat['mist' if k.weather == 'mist' else 'cloud']
            heap(s, [(sx + (nx - sx) * f, sy + (ny - sy) * f + up, r * z) for f, up, r in ((.9, 2, 3), (.55, -1, 3.4), (.3, 3, 3.6), (.7, 5, 2.8))], ramp, tones)
        if not self.away and not low:
            self.bell(n, (sx, sy), (nx, ny))
        rows, (ax, ay) = HEADS[self.age][('low' if low else '') + 'back' if self.away else p.face]
        h, (bx, up) = HORNS[self.age], k.low if low else k.brow
        if h:
            horn(self, (nx + bx + h.far[0], ny - up - h.far[1]), h, True, p.turn)
        s.map(nx - ax, ny - ay, rows, self.letters, 1 + (self.coat['ramp'] == 'plaster'))
        if h:
            horn(self, (nx + bx, ny - up), h, False, p.turn)
            self.horned = nx + bx - 5 * z, ny - up - 3 * z

    def bell(self, neck, low, high):
        """A strap round its neck, half way up, and the bell that says where it is."""
        s, k, (x0, y0), (x1, y1) = self.s, self.k, low, high
        long = np.hypot(x1 - x0, y1 - y0)
        ux, uy = (x1 - x0) / long, (y1 - y0) / long
        along = (s.x - x0) * ux + (s.y - y0) * uy - long * .5
        ramp, tones = 'boot' if self.age == 1 else 'red', (3, 2, 1)
        band = neck & (np.abs(along) < (.6, .8, 1.1, 1.3, 1.5)[self.age])
        if not band.any():
            return
        s.form(band, ramp, (*tones, tones[2]), (.2, .6, .9), 1)
        s.hand |= band
        y, x = max(map(tuple, np.argwhere(band)), key=lambda q: (q[0], q[1]))
        s.map(x - (1 if self.age > 1 else 0), y, (('g', 'o'), ('gG', 'og'), ('gGg', 'gGo', 'oqo'), ('gGg', 'gGo', 'ogo', '.q.'), ('gGg', 'gGo', 'ogo', '.q.'))[self.age],
              {'g': C('amber', 3), 'G': C('amber', 4), 'o': C('amber', 2), 'q': C('amber', 1)}, 1)

    def load(self):
        """What it carries: the post, a bag on each flank and a letter that didn't quite fit."""
        s, k, z = self.s, self.k, self.k.z
        if not k.bags:
            return
        (hx, hy, rh), (mx, my, rw), (sx, sy, rc) = self.back
        ux, uy = (sx - hx) / np.hypot(sx - hx, sy - hy), (sy - hy) / np.hypot(sx - hx, sy - hy)
        cx, cy = hx + (sx - hx) * .46, hy + (sy - hy) * .46
        along, off = (s.x - cx) * ux + (s.y - cy) * uy, (s.x - cx) * uy - (s.y - cy) * ux  # how far off along its back, and up from its middle
        strap = self.body & (np.abs(along) < .6 + .5 * (k.bags > 1)) & (off > -.5)
        if k.weather == 'storm':  # no strap goes round that
            strap &= False
        s.c.shade(grow(strap) & ~strap & self.body, -1)
        s.c.fill(strap, 'boot', np.where(off > rw * .6, 3, 2))
        (bag, hide), dark = BAGS[1 if k.weather else self.age - 1], 0
        if hide == 'boot' and self.coat['ramp'] == 'chestnut':  # leather would be lost on the brown one
            hide, dark = 'woad', 1
        s.map(cx - len(bag[0]) / 2 + .5 - uy * z, cy - .6 * z, bag, {**{str(t): C(hide, t - dark) for t in range(5)}, 'b': C('amber', 4), 'B': C('amber', 2), 'w': C('ivory', 4), 'W': C('ivory', 2)}, 1)
        s.hand |= strap


# ---------------------------------------------------------------- what it does

def standing(d):
    """On its feet. Towards us its fore end is the nearer; going away, its hind end, and we see the back of its head."""
    k, p, z, away = d.k, d.p, d.k.z, d.away
    rh, rw, rc = k.round
    hx, hy, sx, sy = p.hip[0], p.hip[1] + d.hind * .6, p.sho[0], p.sho[1] + d.fore * .6
    a, b, e = k.leg

    def lay(front, far):
        n = (0 if front else 2) + (far != away)  # from behind, the two sides change places
        gx, gy = ((-k.side[0] if away else k.side[0]), k.side[1]) if far else (0, 0)
        fx, fy = p.feet[n][0] + gx, p.feet[n][1] + (d.fore if front else d.hind) + gy
        if front:  # the shoulder, the elbow, the knee, which gives forward, the foot
            jx, jy = sx + .2 * z + gx * .6, sy - rc * .2 + gy * .5
            tall = max(3 * z, jy - fy)
            wx, wy = jx * .4 + fx * .6 + (.2 + p.feet[n][1] * .5) * z, fy + tall * .46
            pts = (jx, jy, a * 1.2), (jx * .75 + wx * .25, jy * .55 + wy * .45, a * .9), (wx, wy, b), (fx, fy + e, e)
        else:  # the thigh, the stifle before it, the hock behind, the foot
            jx, jy = hx + .4 * z + gx * .7, hy - .2 * rh + gy * .5
            tall = max(3 * z, jy - fy)
            kx, ky = jx * .6 + fx * .4 + 1.6 * z, fy + tall * .62
            ox, oy = fx - (1.2 - 1.2 * np.clip((jx - fx) / tall, -.5, 1)) * z, fy + tall * .4
            pts = (jx, jy, a * 1.6), (kx, ky, a), (ox, oy, b), (fx, fy + e, e)
        d.leg([(d.x(x), d.y(y), r) for x, y, r in pts], (d.x(fx), d.y(fy)), far, front)

    def trunk():
        d.trunk((hx, hy, rh), ((hx + sx) / 2, (hy + sy) / 2 - .4 * z, rw), (sx, sy, rc))

    if k.weather:  # its legs come out from under it
        sides = ((True, True), (True, False), (False, True), (False, False))
        (d.head() if away else None), [lay(*one) for one in sides], trunk(), d.load(), (None if away else d.head())
    elif away:
        d.head(), lay(True, True), lay(True, False), lay(False, True), trunk(), lay(False, False), d.load(), d.tail()
    else:
        d.tail(), lay(False, True), lay(True, True), trunk(), lay(False, False), d.load(), lay(True, False), d.head()


def lying(d, i):
    """Down on its folded legs: chewing with its head up (`sit`), its chin on the ground and asleep (`sleep`); out of the fight (`fallen`) it has let
    all four go where they would."""
    s, k, p, z, away = d.s, d.k, d.p, d.k.z, d.away
    rh, rw, rc = k.round
    a, b, e = k.leg
    done = d.act == 'fallen'
    up = (0, .4, .8, .4)[i] * min(1, z) if d.act == 'sit' else i * min(1, z)
    hx, sx, drop = k.hip[0] + .8 * z, k.sho[0] - .2 * z, k.sho[1] - rc * .95
    low = .8 if done else .95
    p.sho = (sx, rc * low + up * .6)
    X, Y, far_x, far_y = d.x, d.y, -k.side[0] if away else k.side[0], k.side[1]
    p.face = {'sit': 'chew' if i % 2 else 'calm', 'sleep': 'shut', 'fallen': 'meek'}[d.act]
    if d.act == 'sit':
        p.head = (k.head[0] - .8 * z, k.head[1] - drop + up)
    else:
        rows, (_, ay) = HEADS[d.age]['back' if away else 'calm']
        chin = next((j for j, row in enumerate(rows) if 'bb' in row), len(rows) - 2)
        p.head = (sx + (4.6 + 1.4 * done) * z, chin - ay + up * .4)
        p.turn = -.25

    def fore(far):
        gx, gy = (far_x, far_y * .7) if far else (0, 0)
        if done or far:  # stretched out before it
            x = sx + (13 if done else 6) * z + gx - 1.6 * z * (done and far)
            d.leg([(X(sx + gx), Y(rc * .5 + gy), a), (X(sx + 2 * z + gx), Y(1.6 * z + gy), a * .8), (X(sx + 3.6 * z + gx), Y(.9 * z + gy), b), (X(x), Y(gy + e), e)], (X(x), Y(gy)), far, True)
        else:  # folded under it
            d.leg([(X(sx), Y(rc * .6), a), (X(sx + 2 * z), Y(rc * .45), a * .9), (X(sx + 4 * z), Y(1.3 * z), b * 1.1), (X(sx + .6 * z), Y(e), e)], (X(sx + .4 * z), Y(0)), far, True)

    def hind(far):
        gx, gy = (far_x, far_y * .8) if far else (0, d.hind * .3)
        if done:  # out behind it
            x = hx - rh * 2.1 + gx + 1.4 * z * far
            d.leg([(X(hx + gx), Y(rh * .6 + gy), a), (X(hx - rh * .7 + gx), Y(1.2 * z + gy), b), (X(hx - rh * 1.2 + gx), Y(.9 * z + gy), b), (X(x), Y(e + gy), e)], (X(x - .8 * z), Y(gy)), far, False)
        elif not far:
            x = hx + rh * 1.5
            d.leg([(X(hx), Y(rh * .6 + gy), a), (X(hx + rh * .5), Y(1 * z + gy), b), (X(hx + rh * .8), Y(.8 * z + gy), b), (X(x), Y(e + gy), e)], (X(x), Y(gy)), False, False)
        if not far:
            d.form(s.blob(X(hx + .2 * z), Y(rh * .86 * low / .95 + gy), rh * 1.06, rh * .92), (.14, .6, .88))

    def trunk():
        d.trunk((hx, rh * low + d.hind * .4, rh), ((hx + sx) / 2, rw * (low - .03) + up * .8, rw), (sx, rc * low + d.fore * .4 + up * .6, rc))

    def tail():
        t = k.tail[0][2]
        d.tail([(hx - rh * .7, rh * 1.4 + d.hind * .4, t), (hx - rh * 1.05, rh * 1.4 + d.hind * .4 + (.6 if done else 2) * z, t * .7)])

    if k.weather:
        (d.head() if away else None), fore(True), hind(True), fore(False), (hind(False) if done else None), trunk(), d.load(), (None if away else d.head())
    elif away:
        d.head(), fore(True), fore(False), hind(True), trunk(), hind(False), d.load(), tail()
    else:
        tail(), hind(True), fore(True), trunk(), hind(False), d.load(), fore(False), d.head()


def draw(row, act, i, age, coat):
    n, k = CELLS[age], AGES[age]
    lies = act in ('sit', 'sleep', 'fallen')
    s = Stage(n, FLOOR[n])
    d = Goat(s, row, age, Pose(k) if lies else pose(k, age, act, i), coat, act, i)
    lying(d, i) if lies else standing(d)
    if age == 2:
        d.follower()
    if age == 4 and row == 0 and (act, i) in STRUCK:
        x, y = d.cloud
        d.bolt((x - 4, y - 31), (x - 7, y - 14), d.horned)
    c = s.c
    c.c = np.where(~c.a & (beside(c.a) > 3), move(c.c, 0, 1), c.c)  # no pinhole where two limbs meet
    if coat == 'black':  # a line of light on whatever of it looks up: it must be seen by night too
        c.c = np.where(c.a & ~move(c.a, 0, 1) & (c.c // 8 == RAMP['jet']) & (c.c % 8 > 0), C('jet', 4), c.c)
    c = s.done()
    if d.air.any():
        ramp, tones = d.coat[{2: 'drizzle', 3: 'mist'}.get(age, 'cloud')]
        speck = c.a & ~d.air & (beside(d.air) > 2)  # a leg seen through a hole of one pixel
        c.c, d.air = np.where(speck, move(c.c, 0, 1), c.c), d.air | speck
        if age == 2:
            d.rain(c, d.cloud[0] - 5, d.cloud[0] + 5, d.cloud[1] + 4, d.y(d.p.hip[1]))
        elif age == 4 and not lies:
            d.rain(c, d.x(d.k.hip[0]) - 7, d.x(d.k.sho[0]) + 2, d.y(d.k.hip[1] - 9), s.floor)
        ground = c.a & (c.c != INK) & ~d.air
        c.c = np.where((c.c == INK) & grow(d.air) & ~grow(ground) & ~d.air, C(ramp, max(0, tones[3] - (age != 3))), c.c)
    return c
