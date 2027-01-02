"""The crown's guard (tools/hand/folk_guard.py has their figures): mail, the village's red with the letter on it, and a kettle hat over
somebody it was not made for."""
from mines import fenwick
from sitter import *

def mail(s, m):
    """Its rings, a row and a row between."""
    s.put({(x, y) for x, y in m if y % 2 == 0 and (x + y) % 4 == 0}, IRON[2], m); s.put({(x, y) for x, y in m if y % 2 == 0 and (x + y) % 4 == 2}, IRON[0], m)

def dressed(s, wide=0, y=0, letter=(31, 60)):
    mail(s, s.bust(IRON, wide, y, lines=False)); s.neck(wide * .5)
    mail(s, s.cel([(17 - wide, 44 + y, 1), (24, 48 + y), (32, 50 + y), (39, 47 + y), (43 + wide, 44 + y, 1), (45 + wide, 49 + y), (38, 55 + y), (31, 57 + y), (23, 55 + y), (15 - wide, 50 + y)], IRON, edge=(1, 1)))
    s.cel([(15 - wide, 51 + y), (23, 55 + y), (31, 57 + y), (39, 55 + y), (46 + wide, 50 + y), (49 + wide, 56 + y), (49 + wide, 67, 1), (12 - wide, 67, 1), (12 - wide, 56 + y)], RED, [[(41, 54 + y), (50 + wide, 51 + y), (50 + wide, 67), (43, 67)]], lines=[(2, 2, (18, 56 + y), (16, 61 + y), (17, 67))])
    if letter: s.letter(letter, 0, 8.6, 5.4)

def hat(s, k=1, y=0):
    """The kettle hat: a dome, a ridge, and a brim that shades the brow."""
    P = lambda *pts: [(q[0] * k, q[1] * k + y, *q[2:]) for q in pts]
    s.on(IRON, P((-12.4, -7), (-12, -13), (-7.6, -18), (-.8, -19.6), (6, -17.4), (9.4, -12.4), (9.8, -7)), [P((3, -20), (11, -14), (11, -6), (5, -6), (6, -13))], [], [(0, 2.4, *P((-9.6, -10), (-7.6, -14.4), (-3.4, -16.8))), (3, 1, *P((.4, -19), (2, -13), (1.6, -8))), (0, 1, *P((-.8, -19), (.8, -13), (.4, -8)))], cast=False)
    b = s.on(IRON, P((-18, -4.6, 1), (-12, -8.2), (-1, -9.4), (9, -8), (14, -4.4, 1), (8, -5), (-1, -6), (-11, -4.4)), edge=(1, 1)); s.cast(b, 1); s.cast(b, 2)

def spear(s, x, wool=False):
    s.cel(brush([(x, 14), (x - .4, 40), (x, 67)], 2.6, 2.6, 2.6), WOOD, edge=(1, 1)); s.cel([(x, 1.4, 1), (x + 3.4, 7.6), (x + 1.6, 13.4, 1), (x - 1.6, 13.4, 1), (x - 3.4, 7.6)], IRON, [[(x, 1), (x + 4, 7), (x + 2, 14), (x, 14)]], edge=(1, 0))
    if not wool: s.cel([(x + 1.6, 15, 1), (x + 9, 17, 1), (x + 6.4, 19), (x + 8.4, 22, 1), (x + 1.6, 21, 1)], RED, edge=(1, 1))

def twin(first):
    """Two for the price of two. The first has begun a sentence; the second is making sure it is his turn."""
    s = Sitter('tan', (30, 28), 2 if first else -2, jaw=.8, chin=.4, cheek=.4); H = STRAW
    dressed(s, 1, 3); s.on(H, [(-11, -7), (-14.6, -2), (-14.6, 6), (-12, 9.6, 1), (-9, 6), (-9, -4)], lines=[(3, 1, (-12.4, -3), (-12.8, 6)), (3, 1, (-10.6, -3), (-10.6, 5))], cast=False)
    s.face(1); s.shaved(.14, LEATHER); s.eyes('stern' if first else 'side', '5f7a52'); s.nose(.2, .4, .3, .6)
    s.brows(H, *([((-10.4, -4.6), (-6.4, -4.4), (-2, -2.4)), ((1.8, -2.6), (4.4, -4.4), (7.2, -4.4))] if first else [((-10.4, -3.6), (-6.4, -6.2), (-2, -5.6)), ((1.8, -5), (4.4, -5.4), (7.2, -3.4))]), w=2)
    s.mouth('calm' if first else 'set', .4)
    if first: s.put(brush(s.T([(-1.6, 12.6), (.6, 13.2), (2.8, 12.6)]), .6, 2, .6), INK, s.f)  # mid-sentence
    s.on(H, [(-12, -7), (-13.6, 0), (-12.6, 5.6, 1), (-10.8, 0), (-9, -3.6, 1), (-6, -6)], cast=False); hat(s)
    x = 55 if first else 8; spear(s, x); s.cel(brush([(62, 67), (61, 59), (57, 54)] if first else [(2, 67), (3, 59), (7, 54)], 7, 7, 6), IRON, edge=(1, 1)); s.hand('grip', x - 5, 47, not first); return s

def nan():
    """Nine children, eleven geese. The point of a spear is a good place for a ball of wool."""
    s = Sitter('pale', (32, 28), 3, .98, jaw=-.2, chin=-.6, cheek=.8); H = SNOW
    spear(s, 9, True); dressed(s, -1, 3, None)
    W = oval(9, 11.6, 6.6, 6); s.cel(W, RED, edge=(1, 1))
    for q in ([(4, 9), (8, 12), (14, 12)], [(4, 13), (9, 15), (13, 15)], [(7, 6), (11, 9), (14, 14)]): s.put(stroke(q), RED[2], W)
    s.put(stroke([(5, 8), (8, 7), (12, 9)]), RED[0], W)
    s.on(H, [(-10, -8), (-16, -6), (-18, 0), (-17.4, 7), (-13, 11), (-9, 7), (-8.6, -4)], lines=[(3, 1, (-14.6, -4), (-15.4, 2), (-13, 8)), (2, 2, (-12, -3), (-12, 3), (-11, 7))], cast=False)
    s.face(3); s.eyes('stern', '5a7a94'); s.nose(.4, .8, .4); s.brows(H, ((-10.6, -4.8), (-6.4, -4.8), (-2, -2.4)), ((1.8, -2.6), (4.6, -4.8), (7.4, -4.6)), 2.4); s.mouth('set', .4, y=11.4)
    s.on(H, [(-12.4, -7), (-15, -1), (-13.8, 5.4), (-11, 2), (-9.4, -3), (-4, -6.4, 1)], lines=[(3, 1, (-12.6, -4), (-13, 2))], cast=False); s.on(H, [(7, -7), (11, -5), (12.4, 0), (10.6, 5), (8.4, 1)], lines=[(3, 1, (9, -4), (10.4, 1))], cast=False); hat(s)
    k = s.cel([(25, 55, 1), (53, 53, 1), (55, 60), (52, 67, 1), (27, 67, 1), (26, 61)], RED, edge=(1, 1))
    for y in range(56, 67, 3):
        for x in range(27 + y % 2, 54, 4): s.put({(x, y), (x + 1, y + 1), (x + 2, y)}, RED[2], k)
    s.put(stroke([(14, 14), (18, 30), (15, 46), (27, 57)]), RED[2])
    for a, b in (((20, 47), (47, 56)), ((59, 45), (33, 56))): s.cel(brush([a, ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2), b], 1.8, 1.8, 1.8), IRON, edge=(1, 0))
    s.hand('hold', 23, 51, True); s.hand('hold', 46, 50); return s

def john():
    """Told to hold the gate. It was heavier with the hinges on."""
    s = Sitter('brown', (27, 26), -2, 1.12, jaw=1.6, chin=.4, cheek=.8, ridge=.4); H, S = JET, s.S; T = s.T
    dressed(s, 3, 1, None); s.ear(); s.face(1); s.eyes('soft', '4a2f28'); s.nose(.2, .4, 0, 1.2); s.brows(H, ((-10.4, -4), (-6.4, -5.4), (-2, -4.6)), ((1.8, -4.8), (4.4, -5.6), (7.2, -4)), 2.6)
    s.on(H, [(-12.6, -1), (-13.8, 8), (-12, 17), (-6, 23), (1, 24.6), (6, 21), (8, 14), (7, 9.4), (4.6, 10.4), (1, 10.4), (-3, 11), (-6, 12.4), (-9, 9.4), (-10.6, 3)], lit=[[(-11, 11), (-8, 16), (-4, 20), (-8, 19)]], lines=[(3, 2, (-11, 15), (-5, 21), (3, 21.6)), (2, 2, (-6, 14), (-3, 18), (1, 20)), (3, 1, (3, 14), (3.4, 18), (2, 22))], cast=False, ink=S[4])
    s.mouth('calm', .55); s.put(brush(T([(-4.6, 11.4), (.6, 10), (5.6, 11)]), 1, 2.2, 1), H[1], s.f)
    s.on(H, [(-11.6, 3, 1), (-14, -2), (-13.6, -9), (-9, -13), (0, -14), (7, -11), (8.6, -5, 1), (5, -8), (-3, -8.6), (-9, -6), (-10.6, -1, 1)], lines=[(3, 1, (-12, -3), (-10.4, -8), (-6, -10))]); hat(s, .62, -5)
    W = T4('eab878 bb8450 82553c 4e3236'); g = s.cel([(39, 26, 1), (63, 24, 1), (63, 67, 1), (39, 67, 1)], W, edge=(1, 1))
    for x in (45, 51, 57): s.put(stroke([(x, 25), (x, 66)]), W[3], g); s.put(stroke([(x + 1, 25), (x + 1, 66)]), W[0], g)
    for y in (32, 57): b = s.cel([(39, y + .4, 1), (63, y - .6, 1), (63, y + 3, 1), (39, y + 4, 1)], IRON, edge=(1, 1)); s.put({(42, y + 2), (48, y + 2), (54, y + 1), (60, y + 1)}, IRON[3], b)
    s.cel(oval(58, 46, 2.6, 2.8) - oval(58, 46, 1.2, 1.4), IRON, edge=(1, 0)); s.hand('grip', 35, 41); return s

def wick():
    """Never on time of a morning, so they gave him the night. He has dressed for it."""
    s = Sitter('pale', (30, 28), -5, .96, jaw=-.6, chin=-.4, cheek=.4); H = COPPER; B = BLUE
    dressed(s, -1, 3); s.on(H, [(-10, -7), (-14.4, -3), (-14.4, 5), (-12, 9, 1), (-9, 5), (-9, -4)], lines=[(3, 1, (-12.4, -3), (-12.6, 5))], cast=False)
    s.ear(); s.face(0); s.eyes('low', '5a7a64'); s.nose(-.4, .2, 0, .4); s.brows(H, ((-10.4, -4.4), (-6.4, -6.8), (-2, -5.8)), ((1.8, -5.8), (4.4, -6.6), (7.2, -4.4)), 1.6); s.mouth('calm', .45)
    s.put({s.dot(*q) for q in ((-8, 5), (-6, 6.4), (-4.4, 4.8), (-7, 7.6), (3.6, 5.4))}, s.S[2], s.f)
    s.on(H, [(-11.6, -6), (-13, 1, 1), (-10.4, -1), (-9, 2.4, 1), (-7.4, -3), (-4, -1, 1), (-3, -5.6), (3, -3, 1), (6, -6.6)]); s.on(B, [(-12.4, -5.4), (-4, -7.4), (4, -7), (9.4, -5), (9.6, -9), (-12.4, -9)], edge=(1, 1)); hat(s, 1, -1.6)
    c = s.cel(brush([(17, 21), (11, 27), (8, 38)], 8, 6.6, 4), B, lines=[(2, 2, (15, 25), (11, 30), (9, 37)), (0, 1.6, (13, 22), (8.6, 28), (6.8, 36))]); s.cel(oval(7.6, 42, 4, 4), SNOW, edge=(1, 1))
    s.cel(brush([(58, 67), (61, 44), (57, 21)], 9, 8, 6), IRON, edge=(1, 1)); s.cel(oval(53, 21, 3, 3.4) - oval(53, 21, 1.8, 2.2), IRON, edge=(1, 0)); s.hand('fist', 49, 13)
    s.cel([(47.6, 27, 1), (53, 23.4), (58.4, 27, 1)], IRON, edge=(1, 1)); s.cel([(47.6, 27.6, 1), (58.4, 27.6, 1), (60, 41, 1), (46, 41, 1)], T4('fff6c8 ffd878 e89a48 a0603a'), edge=(1, 1)); s.put(oval(53, 35, 2.6, 4), 'fffbe4'); s.put(stroke([(53, 28), (53, 31)]), IRON[2])
    s.cel([(45, 41, 1), (61, 41, 1), (61, 45, 1), (45, 45, 1)], IRON, edge=(1, 1)); return s

def captain():
    """Fenwick again, and this time the pay goes where it should: he has the book, and reads it out."""
    s = fenwick(False); s.cel([(15, 49, 1), (23, 54), (31, 57), (39, 54), (47, 49, 1), (52, 56), (52, 67, 1), (10, 67, 1), (10, 56)], RED, [[(42, 52), (53, 55), (53, 67), (44, 67)]], lines=[(2, 2, (17, 55), (15, 60), (16, 67))])
    mail(s, s.cel([(17, 46, 1), (24, 51), (31, 53), (38, 51), (44, 46, 1), (46, 51), (39, 57), (31, 59), (23, 57), (15, 51)], IRON, edge=(1, 1)))
    for x, y in ((14, 50), (47, 50)): s.cel(oval(x, y, 2.4, 2.4), BRASS, edge=(1, 0))
    b = s.cel([(33, 52, 1), (47, 49, 1), (62, 52, 1), (62, 64, 1), (47, 61, 1), (33, 64, 1)], PAGE, [[(47, 49), (51, 50), (51, 62), (47, 61)]], edge=(1, 1)); s.put(stroke([(47, 49), (47, 61)]), PAGE[3], b)
    for y in (54, 57, 60): s.put(stroke([(36, y + .4), (44, y - 1.4)]), PAGE[3], b); s.put(stroke([(51, y - 2), (56, y - 1)]), PAGE[3], b); s.put({(59, y), (60, y)}, BRASS[2], b)
    s.cel([(33, 64, 1), (47, 61, 1), (62, 64, 1), (62, 67, 1), (33, 67, 1)], LEATHER, edge=(1, 0)); s.hand('hold', 28, 58); return s

def crowned(s, x, y):
    """The crown, in gold, where the guard has the letter."""
    m = s.cel([(x - 8, y + 6, 1), (x - 9, y - 4, 1), (x - 4.6, y, 1), (x, y - 6, 1), (x + 4.6, y, 1), (x + 9, y - 4, 1), (x + 8, y + 6, 1)], BRASS, edge=(1, 1)); s.put(stroke([(x - 7, y + 3), (x + 7, y + 3)]), BRASS[2], m)

def ned():
    """The hat was made for somebody else. He can see the spear, the road, and as far up as where his eyebrows were."""
    s = Sitter('pale', (29, 29), 1, .98, jaw=-.6, chin=-.2, cheek=.4); H = STRAW
    dressed(s, -1, 3, None); crowned(s, 30, 62)
    s.on(H, [(-10, -7), (-14.4, -2), (-15, 5), (-12.6, 9.6, 1), (-11.6, 7), (-9.6, 8.4, 1), (-9, -4)], lines=[(3, 1, (-12.4, -3), (-13, 6)), (3, 1, (-10.6, -3), (-10.8, 5))], cast=False)
    s.face(1); s.eyes('up', '5a7a94'); s.nose(-.4, .2, 0, .4); s.mouth('calm', .4)
    s.on(H, [(-12.4, -6), (-13.8, 0), (-12.8, 5, 1), (-11, 0), (-9.6, 2, 1), (-8.6, -3), (-5, -1.4, 1), (-4, -5)], cast=False); hat(s, 1.14, 2.6)
    spear(s, 56); s.cel(brush([(62, 67), (62, 59), (58, 54)], 7, 7, 6), IRON, edge=(1, 1)); s.hand('grip', 51, 47); return s

def bess():
    """The one hat of the nine that fits. She has not said whose turn it is."""
    s = Sitter('brown', (29, 27), 2, 1, jaw=.2, cheek=.8); H = JET
    dressed(s, 0, 2, None); s.on(H, [(-9, -8), (-15, -4), (-16.6, 3), (-15, 11), (-11, 14), (-8, 8), (-8.6, -4)], lines=[(3, 1, (-13.6, -3), (-14, 4), (-12, 11)), (0, 1, (-15, -2), (-15.6, 4))], cast=False)
    s.face(1); s.eyes('calm', '4a2f28'); s.nose(0, .2, 0, 1); s.brows(H, ((-10.4, -3.8), (-6.4, -5.6), (-2, -4.4)), ((1.8, -4.6), (4.4, -5.6), (7.2, -4)), 2); s.mouth('wry', .5)
    s.on(H, [(-12.4, -7), (-15, -1), (-14.4, 6), (-11.6, 4), (-9.8, -2), (-5, -4.6), (0, -7, 1)], lines=[(3, 1, (-13, -4), (-12.8, 3)), (0, 1, (-10, -5), (-12, 0))], cast=False); s.on(H, [(0, -7, 1), (5, -4.6), (8.6, 1), (10.4, 5), (12, 0), (10, -7)], lines=[(3, 1, (6, -6), (10, 0))], cast=False)
    for x, y in ((13.6, 41), (13, 46), (13.4, 51), (14.4, 56)): b = s.cel(oval(x, y, 4, 3.6), H, edge=(1, 1)); s.put(stroke([(x - 2, y - 1.6), (x + 1.6, y + 1.6)]), H[3], b)
    s.cel([(11, 58.6, 1), (18, 58, 1), (18, 60.6, 1), (11, 61.4, 1)], RED, edge=(1, 1)); s.cel([(12, 61, 1), (17.4, 60.6, 1), (17, 66), (12.6, 66)], H, edge=(1, 1)); hat(s)
    r = s.cel(oval(48, 52, 14.6, 14.6), BRASS, edge=(1, 1)); f = s.cel(oval(48, 52, 11.8, 11.8), RED, [oval(52, 57, 9.4, 9) - oval(47, 51, 10, 10)], edge=(1, 1)); s.put(near(oval(48, 52, 7.4, 7.4)) & f, RED[2])
    s.cel(oval(48, 52, 4.4, 4.4), IRON, edge=(2, 1)); return s

def jem():
    """His turn for the helmet is Thursday. Till then he has a hood, and nobody stands in front of him, or beside him."""
    s = Sitter('fair', (28, 27), -2, .98, jaw=-.6, chin=0, cheek=.2); H, K = BROWN, WINE
    for x, y, c in ((4, 23, SNOW), (11, 21, SNOW), (7.6, 18, RED)):
        s.cel([(x - .4, y + 8), (x + .6, y + 8), (x + 1.6, 44), (x + .4, 44)], WOOD, edge=(0, 1)); s.cel([(x - 2, y + 2, 1), (x, y, 1), (x + 2, y + 2, 1), (x + 2.2, y + 10, 1), (x + .2, y + 12, 1), (x - 1.8, y + 10, 1)], c, edge=(1, 1)); s.put(stroke([(x, y + 1), (x + .2, y + 11)]), c[3])
    s.cel([(1.6, 38, 1), (13, 35.6, 1), (18, 52), (6, 56)], LEATHER, edge=(1, 1)); s.cel([(1.6, 38, 1), (13, 35.6, 1), (13.8, 38.6, 1), (2.4, 41, 1)], LEATHER, edge=(2, 0))
    dressed(s, -1, 3, None); crowned(s, 30, 62)
    s.on(K, [(2, -17.6), (-7, -18.6), (-14.4, -13), (-18, -4), (-17.4, 7), (-19, 18), (-10, 24), (0, 25), (10, 21), (12.6, 12), (11.6, 0), (10, -10)], [[(4, -18), (13, -12), (14, 20), (8, 24), (9, 6)]], lines=[(2, 2.4, (-10, -13), (-14, -4), (-13.6, 8)), (0, 2, (-13, -11), (-16.4, -3), (-16, 6))], cast=False)
    s.face(1); s.eyes('side', '6a7a4a'); s.nose(.2, .2, 0, .2); s.brows(H, ((-10.4, -3.8), (-6.4, -5.8), (-2, -4.6)), ((1.8, -4.8), (4.4, -5.8), (7.2, -4)), 1.8); s.mouth('calm', .4)
    s.on(H, [(-11, -4), (-11.6, 1, 1), (-8.4, -3), (-7, -.6, 1), (-4, -5), (-1, -3, 1), (2, -6), (6, -4.4, 1), (8, -9), (0, -13), (-9, -10)], lines=[(3, 1, (-8, -8), (-10, -3)), (0, 1, (-3, -10), (-6, -6))])
    hood = fill(s.T([(1, -17), (-7, -17.4), (-13.6, -11), (-16, -2), (-14.6, 9), (-9, 19), (-1, 23), (6, 20), (10.6, 11), (10.8, 0), (9, -10)])) - fill(s.T([(1, -10.6), (-5, -10.4), (-10, -6), (-11.6, 1), (-10.6, 9), (-6.6, 15.6), (-1.6, 18.6), (3, 17.6), (7, 10), (7.8, 1), (6.4, -7)]))
    k = s.cel(hood, K, [s.T([(3, -18), (13, -10), (13, 14), (6, 22), (7, 12), (8, 0)])], lines=[(0, 1.6, *s.T([(-8, -14), (-12.6, -8), (-14, 0)])), (3, 1, *s.T([(-11, 10), (-7, 17), (-1, 21)]))], edge=(1, 1)); s.cast(k, 1)
    s.put({(47, y) for y in range(5, 63)}, LINEN[1]); s.cel(brush([(47, 3), (56.4, 14), (57.4, 33), (56.4, 51), (47, 64)], 2, 3.8, 2), WOOD, edge=(1, 1))
    s.cel(brush([(56, 67), (61, 54), (58, 41)], 8, 7.6, 6), IRON, edge=(1, 1)); s.hand('grip', 52, 28)
    return s

def nasal(s, k=1, y=0):
    """A plain iron cap, and the bar that comes down it to the end of the nose."""
    P = lambda *pts: [(q[0] * k, q[1] * k + y, *q[2:]) for q in pts]
    s.on(IRON, P((-13, -6, 1), (-12.6, -12), (-8, -17.4), (-1, -19.6), (6, -17), (10, -12), (10.4, -6, 1)), [P((3, -20), (11, -14), (11, -6), (5, -6), (6, -13))], [], [(0, 2.4, *P((-10, -10), (-7.6, -14), (-3.4, -16.6)))])
    b = s.on(IRON, P((-13.8, -8, 1), (-6, -9.6), (1, -9.8), (10.8, -8, 1), (10.8, -4.6, 1), (1, -6.2), (-6, -6), (-13.8, -4.4, 1)), edge=(1, 1)); s.cast(b, 1)
    for x in (-10, -5, 4, 8.4): s.put({s.dot(x * k, -7 * k + y)}, IRON[0], b)
    s.cast(s.on(IRON, P((-1.8, -7, 1), (1.8, -7, 1), (1.6, 6, 1), (0, 7.4), (-1.6, 6, 1)), edge=(1, 1)), 1)

def round_shield(s, x=48, y=52):
    s.cel(oval(x, y, 14.6, 14.6), BRASS, edge=(1, 1)); f = s.cel(oval(x, y, 11.8, 11.8), RED, [oval(x + 4, y + 5, 9.4, 9) - oval(x - 1, y - 1, 10, 10)], edge=(1, 1)); s.put(near(oval(x, y, 7.4, 7.4)) & f, RED[2]); s.cel(oval(x, y, 4.4, 4.4), IRON, edge=(2, 1))

def bow(s):
    s.put({(47, y) for y in range(5, 63)}, LINEN[1]); s.cel(brush([(47, 3), (56.4, 14), (57.4, 33), (56.4, 51), (47, 64)], 2, 3.8, 2), WOOD, edge=(1, 1))
    s.cel(brush([(56, 67), (61, 54), (58, 41)], 8, 7.6, 6), IRON, edge=(1, 1)); s.hand('grip', 52, 28)

def beard(s, H, low=22, wide=0):
    """Cut square, from ear to ear, the mouth left in it."""
    s.on(H, [(-12.6 - wide, 0), (-13.4 - wide, 8), (-11, low - 5), (-5, low), (1, low + 1), (6, low - 2), (8.6, 14), (8, 8.6), (4.8, 10), (1, 9.8), (-3, 10.4), (-6.4, 11.6), (-9, 8.6), (-10.6, 2)], lit=[[(-11, 10), (-8, 15), (-4, low - 3), (-8, low - 4)]], lines=[(3, 1.6, (-10, 14), (-4, low - 2), (3, low - 1.6))], cast=False)

def spearman(draw, skin, deg, H, **own):
    s = Sitter(skin, (29, 28), deg, **own); dressed(s, 0, 3, None); crowned(s, 30, 62); draw(s, H); hat(s)
    spear(s, 56); s.cel(brush([(62, 67), (62, 59), (58, 54)], 7, 7, 6), IRON, edge=(1, 1)); s.hand('grip', 51, 47); return s

def side_locks(s, H, low=9):
    s.on(H, [(-10, -7), (-14.4, -2), (-15, low - 4), (-12.6, low, 1), (-9.6, low - 2, 1), (-9, -4)], lines=[(3, 1, (-12.4, -3), (-13, low - 3)), (3, 1, (-10.6, -3), (-10.8, low - 4))], cast=False)

def cob(s, H):
    """He has one story, about a pike, and the beard to tell it with."""
    side_locks(s, H, 6); s.face(2); s.eyes('soft', '5a7a64'); s.nose(.2, .4, .2, .8); s.brows(H, ((-10.4, -4), (-6.4, -5.4), (-2, -4.4)), ((1.8, -4.6), (4.4, -5.6), (7.2, -4)), 2.4); beard(s, H)
    s.mouth('calm', .5); s.put(brush(s.T([(-5, 11), (.6, 9.8), (6, 10.8)]), 1, 2.2, 1), H[1], s.f)

def ida(s, H):
    """Nobody crosses without a good morning."""
    s.on(H, [(-9, -8), (-15, -4), (-16.6, 3), (-16, 12), (-12.6, 16, 1), (-9, 13), (-8.6, -4)], lines=[(3, 1, (-13.6, -3), (-14, 4), (-13, 13)), (0, 1, (-15, -2), (-15.4, 6))], cast=False)
    s.face(1); s.eyes('side', '4a2f28'); s.nose(0, .2, 0, .8); s.brows(H, ((-10.4, -4), (-6.4, -6), (-2, -4.8)), ((1.8, -3.8), (4.4, -4.6), (7.2, -3.4)), 2); s.mouth('wry', .55)
    s.on(H, [(-12.4, -7), (-15, -1), (-14.4, 8), (-11.6, 12, 1), (-10, 4), (-8, -3.6), (-3, -6.4, 1)], lines=[(3, 1, (-13, -4), (-12.6, 6))], cast=False); s.on(H, [(6, -7), (10.6, -4), (12.6, 3), (12, 11, 1), (9.6, 8), (8.6, -1)], lines=[(3, 1, (9.4, -4), (10.8, 5))], cast=False)

def wat(s, H):
    """Third. He says the first half of it was luck."""
    side_locks(s, H, 5); s.ear(); s.face(0); s.eyes('up', '5a7a94'); s.nose(-.4, .2, 0, .6); s.brows(H, ((-10.4, -4.4), (-6.4, -6.6), (-2, -5.6)), ((1.8, -5.6), (4.4, -6.4), (7.2, -4.4)), 1.6); s.mouth('smile', .4)
    s.put({s.dot(*q) for q in ((-8, 5), (-6, 6.4), (-4.4, 4.8), (3.6, 5.4), (5.6, 4.6))}, s.S[2], s.f); s.on(H, [(-12.4, -6), (-13.8, 0), (-12.8, 5, 1), (-11, 0), (-9.6, 2, 1), (-8.6, -3), (-5, -1.4, 1), (-4, -5)], cast=False)

def shielded(draw, skin, deg, H, at=(29, 27), **own):
    s = Sitter(skin, at, deg, **own); dressed(s, 1, 2, None); draw(s, H); nasal(s); round_shield(s); return s

def hild(s, H):
    """She came for the soup. She stayed for the wall."""
    s.on(H, [(-9, -8), (-14.6, -4), (-15.4, 3), (-13.6, 8), (-9, 6), (-8.6, -4)], lines=[(3, 1, (-13, -3), (-13.4, 4))], cast=False); s.face(1); s.eyes('calm', '5a7a94'); s.nose(.2, .2, 0, .4); s.brows(H, w=2); s.mouth('set', .5)
    s.on(H, [(-12.4, -5), (-14.4, 0), (-13, 5), (-10.6, 1), (-9.6, -4)], cast=False)
    for x, y in ((14, 37), (13.2, 42), (13, 47), (13.4, 52), (14.4, 57)): b = s.cel(oval(x, y, 4, 3.6), H, edge=(1, 1)); s.put(stroke([(x - 2, y - 1.6), (x + 1.6, y + 1.6)]), H[2], b)
    s.cel([(11, 59.6, 1), (18, 59, 1), (18, 61.6, 1), (11, 62.4, 1)], RED, edge=(1, 1)); s.cel([(12, 62, 1), (17.4, 61.6, 1), (17, 67), (12.6, 67)], H, edge=(1, 1))

def brun(s, H):
    """He can't be moved. It has been tried, with a cow."""
    s.ear(); s.face(2); s.eyes('stern', '4a2f28'); s.nose(.2, .6, .2, 1.4); s.brows(H, ((-10.4, -3.6), (-6.4, -4.6), (-2, -2.6)), ((1.8, -2.8), (4.4, -4.6), (7.2, -3.8)), 2.6); beard(s, H, 20, .6); s.mouth('set', .45)

def tuck(s, H):
    """The smallest of the three. He stands in the middle."""
    s.face(0); s.eyes('side', '5f7a52'); s.nose(-.4, .2, 0, .6); s.brows(H, ((-10.4, -4.4), (-6.4, -6.4), (-2, -5.4)), ((1.8, -5.4), (4.4, -6.2), (7.2, -4.2)), 1.8); s.mouth('wry', .45)
    s.put({s.dot(*q) for q in ((-8, 5), (-6, 6.4), (-4.4, 4.8), (-7, 7.6), (3.6, 5.4), (5.4, 6.2))}, s.S[2], s.f)
    s.curls(H, 3.2, *[s.T([q])[0] for q in ((-13, -3), (-14.6, 2), (-13.8, 7), (-11.6, 11), (10.8, -3), (12, 2), (11, 7))])

def archer(draw, skin, deg, H, hood=True, **own):
    s = Sitter(skin, (28, 27), deg, **own)
    for x, y, c in ((4, 23, SNOW), (11, 21, SNOW), (7.6, 18, GREEN)):
        s.cel([(x - .4, y + 8), (x + .6, y + 8), (x + 1.6, 44), (x + .4, 44)], WOOD, edge=(0, 1)); s.cel([(x - 2, y + 2, 1), (x, y, 1), (x + 2, y + 2, 1), (x + 2.2, y + 10, 1), (x + .2, y + 12, 1), (x - 1.8, y + 10, 1)], c, edge=(1, 1))
    s.cel([(1.6, 38, 1), (13, 35.6, 1), (18, 52), (6, 56)], LEATHER, edge=(1, 1)); s.cel([(1.6, 38, 1), (13, 35.6, 1), (13.8, 38.6, 1), (2.4, 41, 1)], LEATHER, edge=(2, 0))
    dressed(s, -1, 3, None); crowned(s, 30, 62); K = GREEN
    if hood: s.on(K, [(2, -17.6), (-7, -18.6), (-14.4, -13), (-18, -4), (-17.4, 7), (-19, 18), (-10, 24), (0, 25), (10, 21), (12.6, 12), (11.6, 0), (10, -10)], [[(4, -18), (13, -12), (14, 20), (8, 24), (9, 6)]], cast=False)
    draw(s, H)
    if hood:
        ring = fill(s.T([(1, -17), (-7, -17.4), (-13.6, -11), (-16, -2), (-14.6, 9), (-9, 19), (-1, 23), (6, 20), (10.6, 11), (10.8, 0), (9, -10)])) - fill(s.T([(1, -10.6), (-5, -10.4), (-10, -6), (-11.6, 1), (-10.6, 9), (-6.6, 15.6), (-1.6, 18.6), (3, 17.6), (7, 11.4), (8, 3), (7.4, -6)]))
        s.cast(s.cel(ring, K, [s.T([(3, -18), (13, -10), (13, 14), (6, 22), (7, 12), (8, 0)])], lines=[(0, 1.6, *s.T([(-8, -14), (-12.6, -8), (-14, 0)])), (3, 1, *s.T([(-11, 10), (-7, 17), (-1, 21)]))], edge=(1, 1)), 1)
    bow(s); return s

def moss(s, H):
    """He shot an apple off a fence once. They still talk about the fence."""
    s.face(3); s.eyes('smile', '5a7a94'); s.nose(.8, .8, .5); s.brows(H, ((-10.4, -3.8), (-6.4, -5.6), (-2, -4.4)), ((1.8, -4.6), (4.4, -5.6), (7.2, -3.8)), 2.6); beard(s, H, 20, -1.6); s.mouth('smile', .4)

def lark(s, H):
    """She hits what she looks at. So she is careful what she looks at."""
    s.on(H, [(-9, -8), (-14, -4), (-14.6, 2), (-12.6, 6), (-9, 4)], cast=False); s.ear(); s.face(1); s.eyes('stern', '6a7a4a'); s.nose(0, .3, 0, .2); s.brows(H, ((-10.4, -4), (-6.4, -5), (-2, -3)), ((1.8, -3.2), (4.4, -5), (7.2, -4.2)), 1.8); s.mouth('calm', .5)
    s.on(H, [(-12, -2, 1), (-14, -8), (-11, -14.6), (-4, -18), (3, -17.4), (8.6, -13), (10.4, -6), (9.4, -2, 1), (6, -7), (0, -8.6), (-7, -7)], lit=[[(-10, -12), (-5, -15.6), (-1, -15), (-7, -11)]], lines=[(3, 1, (-9, -7), (-4, -12), (3, -12.6))])
    s.on(RED, [(-13.2, -8.6, 1), (-6, -11), (1, -11.4), (10, -9, 1), (10.2, -6.4, 1), (1, -8.6), (-6, -8.2), (-13.4, -5.8, 1)], edge=(1, 1)); s.cel([(13, 24, 1), (8, 26), (5, 33), (8, 36), (12, 31), (15, 27, 1)], H, edge=(1, 1))

def fen(s, H):
    """Nobody has ever seen him arrive."""
    s.face(1); s.shaved(.3); s.eyes('low', '4a2f28'); s.nose(.2, .4, .2, 1); s.brows(H, ((-10.4, -3.8), (-6.4, -5), (-2, -4)), ((1.8, -4.2), (4.4, -5.2), (7.2, -3.8)), 2.2); s.mouth('calm', .45)

def dyed(draw, cloth):
    """The same one of them in the country's cloth, when it isn't red (Realm.flag)."""
    s, other = draw(), dict(zip(RED, cloth)); s.px = {q: other.get(c, c) for q, c in s.px.items()}; return s

CAST = {'captain': captain, 'guard_odd': lambda: twin(True), 'guard_even': lambda: twin(False), 'guard_nan': nan, 'guard_john': john, 'guard_wick': wick, 'recruit_spear': ned, 'recruit_shield': bess, 'recruit_bow': jem}
CAST.update({'squad_cob': lambda: spearman(cob, 'tan', -2, COPPER, jaw=.8, cheek=.6), 'squad_ida': lambda: spearman(ida, 'brown', 2, JET, k=.98, cheek=.6), 'squad_wat': lambda: spearman(wat, 'fair', -3, BROWN, k=.96, jaw=-.4),
             'squad_hild': lambda: shielded(hild, 'pale', 2, STRAW, jaw=.4, cheek=.4), 'squad_brun': lambda: shielded(brun, 'brown', -2, JET, k=1.06, jaw=1.4, chin=.4), 'squad_tuck': lambda: shielded(tuck, 'fair', 3, AUBURN, (29, 29), k=.92, jaw=-.6),
             'squad_moss': lambda: archer(moss, 'pale', 2, SNOW, jaw=-.6, cheek=-.4), 'squad_lark': lambda: archer(lark, 'tan', -2, AUBURN, False, k=.98, jaw=-.4), 'squad_fen': lambda: archer(fen, 'brown', 3, JET, jaw=.2)})
CAST.update({'%s_%s' % (name, dye): lambda draw=CAST[name], cloth=cloth: dyed(draw, cloth) for name in tuple(CAST) for dye, cloth in (('blue', BLUE), ('green', GREEN), ('plum', PLUM))})
