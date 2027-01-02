"""The hand everyone who talks is drawn in: grown people in three quarters, looking right to where the words are, one light
from the upper left. A Sitter is a Pic (kit.py) with a skin and a skull of their own; README.md says how to draw one.
`python sitter.py out.png [names]` is the sheet to judge by: the bare heads, or those named, at 5x and as the game shows them."""
from kit import *

INK, SOFT = OUT, '57343f'  # the line round everything, and where the light eats it
WHITE, DIM, PUPIL = 'f2e6da', 'c2abac', '23121f'  # everyone's eyes, whatever the skin

T4 = str.split  # a matter: lit, plain, in the shade, deep
SKINS = {'pale': T4('ffe9d0 f5d2b0 d6a388 a06a62 5f3b46'), 'fair': T4('ffe2b8 efb988 cc8a64 94554c 5a3340'), 'tan': T4('efbf8a d29864 a66d4d 74463e 492a33'),
         'brown': T4('d09868 a76d49 7c4c3b 563233 38202b'), 'goblin': T4('c9d08c 98a862 6a7d4e 465740 2a3230'), 'orc': T4('bcc67c 86a052 5c7a48 3d5640 24302e'),
         'hollow': T4('dceff0 a8c9d0 7699ab 4d6883 2f3c58')}
LINEN, PAGE, SNOW = T4('fff6e0 e8dac6 bcabac 87798c'), T4('fffaea f3e4c0 d3b88c a88760'), T4('fffcf4 e4deea b8aeca 81769c')
ASH, IRON, COAL, JET = T4('dedadb aaa6ae 77738a 4a465e'), T4('eceaf0 b4b3c0 7f7d92 4c4862'), T4('8f8b9c 5b5769 3f3b4d 292536'), T4('7f7892 4b4559 332d41 211a2c')
SLATE, NAVY, BLUE, TEAL = T4('98a0b6 626a84 464a62 30304a'), T4('7485a8 46547e 323a5c 222442'), T4('9bb4cc 5a7ca4 41587f 2c3858'), T4('8abab4 47807f 2f5862 1f3a48')
GREEN, MOSS, OLIVE = T4('a2b878 66814e 47603e 2f4032'), T4('b7a56c 7d7049 585144 38333c'), T4('bfb27a 877d4c 5f5740 3c3738')
OCHRE, STRAW, BRASS = T4('e6c284 b98c4a 86613e 563f36'), T4('f8e6a8 dab866 a68048 6a4c3c'), T4('ffe6a0 d9a441 96663a 5a3a30')
EARTH, LEATHER, WOOD, BROWN = T4('a98f78 75604f 514142 352b36'), T4('d79c60 96603c 684036 41282f'), T4('d8a670 9c6c46 6e4838 452e30'), T4('c08a58 87553a 5e3934 3c2530')
RUST, COPPER, AUBURN = T4('dc9c6a b06640 7e4438 4c2a32'), T4('eaa868 c0703e 88463a 522a30'), T4('c07a58 8c4a3a 60303a 3c1f30')
RED, WINE, ROSE = T4('dd765e aa433e 762d3d 47203a'), T4('aa5a6c 7e3752 58283f 381b30'), T4('dcaca8 b47e84 825664 523748')
VIOLET, PLUM = T4('c9bee0 988abd 6a5f90 453c64'), T4('a27f9e 715176 4e3858 31243d')

def mix(a, b, k): return ''.join('%02x' % round(u * (1 - k) + v * k) for u, v in zip(rgba(a)[:3], rgba(b)[:3]))
def move(m, dx, dy): return {(x + dx, y + dy) for x, y in m}

# Eyes on whole pixels, the near one and the far one, the lid on the row over the eye line. k a lid, w and v the white and
# the white under the lid, i iris, p pupil, s and d the skin in the shade and deep.
EYES = {
    'calm': (['.kkkkk.', 'kvvippk', '.wwiiw.', '.dssdd.'], ['kkkk', 'vipk', 'wiiw', '.dd.']),
    'soft': (['.sdddd.', 'kkkkkk.', '.vvippk', '..sdds.'], ['dddd', 'kkkk', 'vipk', '.ds.']),
    'tired': (['.dssss.', '.kkkkkk', 'k.vipv.', '..dddd.', '.s...s.', '..sss..'], ['ssss', 'kkkk', 'vip.', '.dd.', 's..s', '.ss.']),
    'stern': (['kk.....', '.kkkkk.', '.vvippk', '..dddd.'], ['..kk', 'kkk.', 'vip.', '.dd.']),
    'smile': (['..ddd..', '.kkkkk.', 'k.vipvk', '.ddddd.'], ['.dd.', 'kkkk', 'vip.', '.ddd']),
    'side': (['.kkkk.', 'kvvipk', '.wwii.', '..dd..'],) * 2, 'low': (['.dddd.', 'kkkkk.', '.vvip.', '..dd..'],) * 2,
    'shut': (['.......', 's.....s', 'kk...kk', '.dkkkd.'], ['....', 's..s', 'k..k', '.kk.']),
    'glad': (['.......', '..kkk..', '.kd.dk.', 'k.....k'], ['....', '.kk.', 'k.dk', '....']),
    'up': (['.kkkkk.', 'kvippvk', '.wiiww.', '..dsd..'], ['kkkk', 'vipk', 'wiww', '.dd.'])}
# Mouths, closed: k the line, d its ends, m the cheek it moves, u and l the lips, s the shade under them.
MOUTHS = {
    'calm': ['..uu.uu.', 'dkkkkkkd', '..llll..', '...ss...'], 'smile': ['m......m', 'dkuuuukd', '.dkkkkd.', '..llll..', '...ss...'],
    'wry': ['m.......', 'dkuu.uu.', '.dkkkkkd', '...lll..', '...ss...'], 'set': ['........', '.kkkkkk.', '..ssss..'],
    'down': ['..uu.uu.', '.dkkkkd.', 'd.llll.d', '...ss...']}

# Hands, drawn once: a the light to e the line. grip holds a shaft, hold something flat from below, fist a cheek or a chin.
HANDS = {
    'grip': ['..eeeee...', '.eaabbbee.', 'eabbbbbcce', 'ebeeeeebce', 'eaabbbdcce', 'ebdddddbce', 'eaabbbdcce', 'ebdddddcce', '.eabbbdce.', '..edddcce.', '...eeeee..'],
    'hold': ['.....eeee...', '..eeeabbbe..', '.eabbabbcce.', 'eabbbbcceee.', 'eabbbbce....', 'eabbbcce....', '.ebbccde....', '..eeeee.....'],
    'fist': ['..eeeeeeee..', '.eabdabdabe.', 'eabbdabdabce', 'eabbbbbbbcce', 'ebbbbbbbccde', '.ebbbbbbccde', '.ebdddddcde.', '..ebbbbccde.']}

class Sitter(Pic):
    """at: where the bridge of the nose is; deg: the head's tilt; k: its size. jaw, chin, cheek, ridge, top: what makes this skull theirs, in pixels."""
    def __init__(s, skin='fair', at=(33, 22), deg=0, k=1, jaw=0, chin=0, cheek=0, ridge=0, top=0):
        super().__init__(); s.air = {}; s.S, s.at, s.deg, s.k, s.skull, s.f = SKINS[skin], at, deg, k, (jaw, chin, cheek, ridge, top), set()
    def T(s, pts): return turn([(q[0] * s.k, q[1] * s.k, *q[2:]) for q in pts], s.deg, s.at)
    def dot(s, x, y): q = s.T([(x, y)])[0]; return math.floor(q[0]), math.floor(q[1])

    def cel(s, m, R, shade=(), lit=(), lines=(), edge=(1, 2), ink=INK):
        """One matter: its plain tone, its edges away from the light and in it, planes of shade and light, then lines thin at both ends (tone, width, points)."""
        m = fill(m) if isinstance(m, list) else m; s.part(m, R[1], ink); a, b = edge
        if b: s.put({(x, y) for x, y in m if y + b < N and (x + b, y + b) not in m}, R[2])
        if a: s.put({(x, y) for x, y in m if (x - a, y - a) not in m}, R[0])
        for tone, planes in ((2, shade), (0, lit)):
            for q in planes: s.put(fill(q) if isinstance(q, list) else q, R[tone], m)
        for tone, w, *pts in lines: s.put(stroke(pts) if w <= 1 else brush(pts, 0, w, 0), R[tone], m)
        return m
    def stamp(s, x, y, rows, pal, on=None):
        """Rows of letters set down on whole pixels, their first letter at (x, y)."""
        for j, r in enumerate(rows):
            for i, ch in enumerate(r):
                if ch in pal and (on is None or (x + i, y + j) in on): s.put({(x + i, y + j)}, pal[ch])
    def cast(s, m, dy=1, tone=2):
        """What is over the face (hair, a brim) shades the skin under it."""
        s.put((move(m, 0, dy) | move(m, 1, dy)) & s.f - m, s.S[tone])

    def bust(s, R, wide=0, y=0, pts=None, lines=True):
        """Shoulders turned with the face: the near one in the light, the far side in the shade, long folds from the armpits."""
        m = s.cel(pts or [(23, 44 + y), (12 - wide, 47 + y), (4 - wide, 54 + y), (1.4 - wide, 66, 1), (62 + wide, 66, 1), (59 + wide, 56 + y), (50 + wide, 49 + y), (40, 45 + y)], R,
                  shade=[[(46, 45 + y), (54 + wide, 50 + y), (63, 58 + y), (63, 67), (48, 67), (44, 57 + y)], [(20, 42 + y), (44, 43 + y), (46, 50 + y), (36, 54 + y), (25, 51 + y)]],
                  lit=[[(9 - wide, 49.6 + y), (17 - wide, 46.6 + y), (20, 48 + y), (12 - wide, 51.6 + y), (6 - wide, 58 + y), (3 - wide, 63 + y), (3 - wide, 56 + y)]])
        if lines:
            for t, w, *q in ((2, 3.4, (18, 51 + y), (14.6, 57 + y), (15, 67)), (3, 1, (16.6, 54 + y), (14.4, 59 + y), (14.6, 64)), (2, 2.4, (27, 53 + y), (24, 59 + y), (24.6, 67)), (0, 2, (21, 52 + y), (19, 58 + y), (19.4, 66)), (3, 2.4, (48, 51 + y), (47, 58 + y), (49, 67)), (3, 1.8, (38, 55 + y), (36, 60 + y), (37, 67))):
                s.put(stroke(q) if w <= 1 else brush(q, 0, w, 0), R[t], m)
        return m
    def on(s, R, pts, shade=(), lit=(), lines=(), cast=True, **k):
        """cel, its points given round the face, as hair, beards and hats are; it throws its shade on the skin."""
        T = s.T; m = s.cel(T(pts), R, [T(q) for q in shade], [T(q) for q in lit], [(tone, w, *T(q)) for tone, w, *q in lines], **k)
        if cast: s.cast(m)
        return m
    def lock(s, w, R, *pts, ink=None):
        """A lock of hair, a tress, a whisker: thick at its root, its line soft, light along one side."""
        m = brush(pts, w * .8, w, .8); s.part(m, R[1], ink or R[3]); s.put({(x, y) for x, y in m if (x + 1, y + 1) not in m}, R[2]); s.put({(x, y) for x, y in m if (x - 1, y - 1) not in m and (x + 1, y + 1) in m}, R[0]); return m
    def curls(s, R, r, *at, ink=None):
        for x, y in at: m = oval(x, y, r, r * .92); s.part(m, R[1], ink or R[3]); s.put(move(m, 1, 1) & m - move(m, -1, -1), R[2]); s.put(stroke([(x - r * .6, y), (x - r * .1, y - r * .6), (x + r * .4, y - r * .5)]), R[0], m)
    def feather(s, R, a, b, c, w=6, cuts=()):
        """A quill from its nib a by b to its tip c; cuts are the gaps in its vane."""
        m = brush([a, b, c], .8, w, 1.2)
        for q in cuts: m -= fill(q)
        s.cel(m, R, edge=(1, 1)); s.put(stroke([a, b, c]), R[0] if R is RUST else R[3], m); s.put(stroke([a, ((a[0] * 3 + b[0]) / 4, (a[1] * 3 + b[1]) / 4)]), R[0]); return m
    def letter(s, at, deg, w=8.6, h=6):
        L = lambda *q: stroke(turn(q, deg, at)); m = s.cel(turn([(-w, -h, 1), (w, -h, 1), (w, h, 1), (-w, h, 1)], deg, at), PAGE, edge=(0, 1))
        s.put(L((-w, h), (-2, .4)) | L((w, h), (2, .4)), PAGE[2], m); s.put(L((-w, -h), (0, 1.4, 1), (w, -h)), PAGE[3], m)
        x, y = turn([(0, 1.4)], deg, at)[0]; s.put(oval(x, y, 2.2, 2.2), RED[2]); s.put(oval(x - .5, y - .5, 1.4, 1.4), RED[1]); return m
    def steam(s, *paths, c='cbb9a2'):
        for q in paths: s.air.update(dict.fromkeys(brush(q, .8, 2.2, .8) | stroke(q), c))
    def shaved(s, k=.4, R=COAL):
        """A beard shaved this morning, or yesterday. Before the mouth."""
        m = fill(s.T([(-14, 6.6), (-10.4, 9.4), (-6.4, 9.6), (-3, 10.6), (4, 10), (10, 9), (12, 16), (7, 21), (0, 22), (-7, 21), (-14.5, 15)])) & s.f
        for q in m: s.px[q] = mix(s.px[q], R[2], k) if s.px[q] in s.S[:4] else s.px[q]
    def hand(s, kind, x, y, flip=False, S=None): s.stamp(x, y, [r[::-1] if flip else r for r in HANDS[kind]], dict(zip('abcde', S or s.S)))
    def spread(s, x, y, tips, w=3, S=None):
        """An open hand: its palm at (x, y), each finger to its tip, given from the palm."""
        S = S or s.S
        for a, b in tips: s.lock(w, S, (x + a * .3, y + b * .3), (x + a * .7, y + b * .74), (x + a, y + b), ink=S[4])
        m = oval(x, y, 4.2, 4.4); s.put(m, S[1]); s.put({q for q in m if (q[0] + 2, q[1] + 1) not in m}, S[2]); s.put(stroke([(x - 2, y - .6), (x, y + 1), (x + 2, y + .6)]), S[2])
    def profile(s, side=1, age=1, nose=0, hook=0, chin=0):
        """The same skull from the side; side -1 looks left, away from the words."""
        S = s.S; T = lambda pts: s.T([(side * q[0], *q[1:]) for q in pts]); s.side = T; n, h, c = nose, hook, chin
        f = s.f = s.part(fill(T([(-10, -12), (0, -14), (5, -9), (6, -5), (7, -3.2), (5.4, -.6), (8 + h, 2.6), (11 + n, 6 + h * .6), (9.4 + n * .7, 7.8 + h * .4, 1), (6.6, 8.2), (7.2, 10.8), (6, 12, 1), (6.8, 13.4), (5.6, 15), (6.8 + c, 17.6), (4 + c, 19.8), (-2, 19), (-8, 14.6), (-11, 8), (-12, 0)])), S[1], S[4])
        lit = [(5.6, -8), (6.4, -3.4), (4.6, -1), (9 + h, 5), (6, 6.4), (3.4, 5), (3, -7)] if side < 0 else [(-7, 2.6), (0, 3), (2.6, 5.4), (0, 8), (-6, 7)]
        s.put(fill(T(lit)), S[0], f); s.put(fill(T([(-14, 9), (-8, 13), (-2, 17), (6, 17.6), (9, 22), (-14, 22)])), S[2], f)
        if side > 0: s.put(fill(T([(7, -9), (4.6, -5), (4, 1), (8, 6), (5, 9), (5, 16), (12, 18), (14, 6)])), S[2], f)
        s.put(fill(T([(-.6, -3), (5.6, -3), (4.8, 1.6), (.6, 2.4)])), S[2], f); s.put(stroke(T([(5.4, 5.6), (4.6, 7), (6.4, 7.6)])), S[3], f); s.put(stroke(T([(6.4, 11.8), (3.4, 12.2)])), S[4], f)
        if age: s.put(stroke(T([(4, 8.4), (2, 10.6), (1.6, 13)])), S[2 if age < 2 else 3], f)
        if age > 1: s.put(stroke(T([(1, -8), (5, -8.4)])), S[2], f); s.put(stroke(T([(-2.6, 0), (-4, 1.6)])), S[2], f)
        return f
    def neck(s, w=0, low=25, open=0):
        T, S = lambda pts: turn(pts, s.deg * .3, s.at), s.S
        m = s.part(fill(T([(-9.4 - w, 8), (-9 - w, 16), (-12 - w, low), (-4, low + 4 + open), (5 + w, low), (3 + w, 15), (3, 8)])), S[2], INK)
        s.put(fill(T([(-11 - w, 6), (6 + w, 8), (5 + w, 20), (-1, 21.4), (-7, 17)])), S[3], m); s.put(brush(T([(-8 - w, 17), (-7.6 - w, 21), (-6, low + 1)]), 0, 2.6, 0), S[1], m); return m
    def ear(s, x=-12.6, y=1, ring=None):
        T, S = s.T, s.S; m = s.part(fill(T([(x + 2, y - 2.6), (x - 1.2, y - 3.4), (x - 2.6, y), (x - 1.6, y + 4), (x + .6, y + 6.6), (x + 2.6, y + 5)])), S[1], S[4])
        s.put(stroke(T([(x + .8, y - 1.6), (x - 1, y - .6), (x + .4, y + 2.6)])), S[3], m)
        if ring: q = s.dot(x - .4, y + 6.6); s.put({q, (q[0], q[1] + 1)}, ring)
    def face(s, age=1):
        """The skull and its planes. age: 0 a child, 1 grown, 2 lined, 3 old."""
        T, S = s.T, s.S; j, c, k, b, t = s.skull
        f = s.f = s.part(fill(T([(6.4, -8), (7.4 + b, -3.4), (6.2, .4), (7.2 + k, 4.4), (6 + k * .6 + j * .3, 9.8), (5 + j * .4, 14.6 + c), (2.2, 18.2 + c), (-2.4, 18.4 + c), (-7.6 - j * .8, 15 + c * .7),
                                 (-11.4 - j, 9.4), (-12.4, 3.4), (-12, -4), (-9.6, -10.6 - t), (-1.6, -13 - t)])), S[1], S[4])
        s.put({(x, y) for x, y in f if (x + 1, y + 2) not in f and y > s.at[1] + 5}, S[2])  # under the jaw
        s.put(fill(T([(9, -10), (11, 20), (3.4, 20), (4.4, 14), (4.8, 10.4), (3.6, 8), (5.4, 4), (4.8, -1), (5.4, -10)])), S[2], f)  # the far side
        s.put(fill(T([(-9, -9), (-2, -11), (3, -9), (2, -5.6), (-4, -6), (-10.6, -5)])), S[0], f)
        s.put(fill(T([(-10.8, 3.4), (-6, 3.8), (-3, 5.2), (-4.6, 7.8), (-9, 7.6)])), S[0], f); s.put(brush(T([(-2.6, 16 + c), (.6, 16.4 + c), (3, 15.8 + c)]), 0, 2, 0), S[0], f)
        if age > 1: s.put(stroke(T([(-2.8, 8.8), (-4.8, 11), (-5.4, 14.4)])), S[3], f); s.put(stroke(T([(-9, -7.4), (-3, -8.4), (3, -7.6)])), S[2], f); s.put({s.dot(-10.6, .4), s.dot(-11.4, 1.6), s.dot(-10.8, 2.6)}, S[2])
        if age > 2: s.put(stroke(T([(-8, -9.8), (-3, -10.8), (2, -10)])), S[2], f); s.put(fill(T([(-9.4, 7.8), (-5.6, 9.4), (-6.6, 13.4), (-9.6, 11)])), S[2], f); s.put(stroke(T([(-7.4, 10), (-7.8, 13), (-6.8, 15)])), S[3], f)
        return f
    def nose(s, long=0, out=0, hump=0, wide=0):
        T, S = s.T, s.S; x, y = 4.4 + out, 6.4 + long
        m = fill(T([(1.4, -3), (3.4 + hump, 1.4), (x + .6, y - .4), (x, y + 1.8), (1.4, y + 2.4), (2.2 + hump * .8, y - 2)])); s.put(m - s.f, S[2]); s.put(near(m) - s.f - m, INK); s.put(m, S[2])
        s.put(fill(T([(-.4, -2), (1.8, -1.6), (2.8 + hump, 2), (x - 1, y - 1), (x - 1.4, y + 1), (-.6 - wide, y + 1.6), (-1.4 - wide, y - .4), (.6, y - 3)])), S[1])
        s.put(stroke(T([(1, -.6), (1.6 + hump * .9, 2), (x - 2.4, y - 1.4)])), S[0]); q = s.dot(x - 2.2, y - .2); s.put({q, (q[0] + 1, q[1])}, S[0])
        s.put({s.dot(-.6 - wide, y + 2), s.dot(.6, y + 2.6), s.dot(x - 1.4, y + 2.4), s.dot(x - .6, y + 2)}, S[3]); s.put(stroke(T([(.6, y + 2.4), (x - 1.6, y + 2.4)])), S[2]); s.put({s.dot(-1.8 - wide, y), s.dot(-1.8 - wide, y + 1)}, S[2])
    def eyes(s, kind='calm', iris='5a4030', far=None, near_=None):
        """In the brow's shadow, which is what makes them grown."""
        S = s.S; pal = dict(k=PUPIL, p=PUPIL, w=WHITE, v=DIM, i=iris, s=S[2], d=S[3])
        for pts in ([(-10, -3.4), (-6, -4.4), (-1.6, -3), (-1.4, 1), (-4, 2.4), (-9, 2)], [(1.8, -3), (4.6, -4), (7.4, -3), (6.4, 2), (2.4, 2)]): s.put(fill(s.T(pts)), S[2], s.f)
        for i, (x, k) in enumerate(((-9, near_ or kind), (2.2, far or kind))): s.stamp(*s.dot(x + .01, -.99), EYES[k][i], pal, s.f if i else None)
    def brows(s, R, near_=((-10.4, -3.6), (-6.4, -5.4), (-2, -3.8)), far=((1.8, -4), (4.4, -5.2), (7.2, -3.8)), w=2):
        for pts in (near_, far): m = brush(s.T(pts), 1, w, .8) | stroke(s.T(pts)); s.put(m, R[2]); s.put({q for q in m if (q[0], q[1] - 1) not in m}, R[1]) if w > 1.6 else None
    def mouth(s, kind='calm', lips=.35, x=-2.8, y=12):
        if kind in ('smile', 'wry'): y -= 1
        S = s.S; lip = mix(S[2], 'b04a50', lips); s.stamp(*s.dot(x, y), MOUTHS[kind], dict(k=S[4], m=S[2], d=S[3], u=mix(S[2], lip, .6) if lips > .4 else S[2], l=lip, s=S[2]), s.f)

    def image(s, silhouette=False):
        """One line round it all, which lets go where the light falls."""
        im = super().image(silhouette); whole = set(s.px)
        for x, y in near(whole):
            if not silhouette and 0 <= x < N and 0 <= y < N and ((x + 1, y) in whole or (x, y + 1) in whole) and (x - 1, y) not in whole and (x, y - 1) not in whole: im.putpixel((x, y), rgba(SOFT))
        for q, c in s.air.items():  # steam, smoke: no line round it
            if not silhouette and 0 <= q[0] < N and 0 <= q[1] < N and q not in whole and q not in near(whole): im.putpixel(q, rgba(c))
        return im

def bare():
    """What the helpers give alone, one head a skin and an age: a portrait starts from here, it never stops here."""
    for skin, own, age, nose, eyes, mouth, hair in (('fair', {}, 1, {}, 'calm', 'calm', AUBURN), ('pale', dict(jaw=-1, cheek=-.8), 3, dict(long=1, hump=.6), 'smile', 'smile', SNOW), ('brown', dict(jaw=1), 1, dict(wide=1), 'tired', 'wry', JET), ('goblin', dict(jaw=2, ridge=.6), 2, dict(long=1, out=1), 'stern', 'set', COAL)):
        s = Sitter(skin, **own); s.bust(TEAL); s.neck(); s.ear(); s.face(age); s.nose(**nose); s.eyes(eyes); s.brows(hair); s.mouth(mouth); yield s

if __name__ == '__main__':
    import sys
    out, *names = sys.argv[1:]
    if names: from draw import CAST
    faces = [p.image() for p in ([CAST[n]() for n in names] or bare())]; sheet = Image.new('RGB', (len(faces) * 340, 540), '#f3e6c4')
    for i, f in enumerate(faces):
        assert f.size == (N, N) and set(f.getchannel('A').getdata()) == {0, 255}
        for k, x, y in ((5, 10, 4), (3, 10, 336), (1, 220, 460)): b = f.resize((N * k, N * k), 0); sheet.paste(b, (i * 340 + x, y), b)
    sheet.save(out)
