"""Maren, Bram and Pell: the three to look at before drawing another. README.md goes with them."""
from sitter import *

def maren(second=False, grave=False):
    """The one who kept the letters: a quill behind her ear, the last one still in her hand. `grave`: what she has to say isn't in a letter."""
    s = Sitter('pale', (32, 24 if grave else 23), 9 if grave else 5, jaw=-1.2, chin=.2, cheek=-.5); H = SNOW
    s.cel([(38, 8), (43.6, 13), (45, 24), (45, 34), (48, 44), (44, 49, 1), (38, 44), (38, 20)], H, lines=[(3, 1, (43, 28), (43, 37), (45, 45)), (2, 3, (41, 30), (41, 38), (43, 46))])
    s.bust(VIOLET, y=1); s.neck(-1.6)
    s.cel([(20, 43, 1), (25, 49), (31, 53, 1), (38, 48), (42, 44, 1), (44, 47), (39, 55), (32, 60, 1), (24, 56), (17, 47)], VIOLET, lines=[(2, 2, (22, 49), (27, 54), (31, 57))])
    s.face(2); s.eyes('glad' if second else 'low' if grave else 'calm', '6a78a0'); s.nose(.6, .2, .5); s.brows(SNOW[1:] + [SNOW[3]], *([((-10.4, -2.6), (-6.4, -4.8), (-2, -5.4)), ((1.8, -5.6), (4.4, -4.8), (7.2, -2.8))] if grave else []), w=1.8); s.mouth('down' if grave else 'smile', .5); s.put(fill(s.T([(-9.6, 8.4), (-6.4, 10), (-7.4, 13.4), (-9.6, 11.6)])), s.S[2], s.f)
    for lens in ([(-9.6, 3.2), (-8.8, 5.6), (-5.6, 6.8), (-2.4, 5.6), (-1.6, 3.2)], [(2.4, 3.2), (2.8, 5.4), (4.6, 6.4), (6.6, 5.2), (7.2, 3.2)]):  # half-moons, low on the nose
        s.put(fill(s.T(lens)), mix(s.S[0], 'd8eef4', .6), s.f); s.put(stroke(s.T(lens)), BRASS[2], s.f); s.put(stroke(s.T([lens[0], lens[-1]])), BRASS[1], s.f)
    s.put(stroke(s.T([(-1.6, 3.2), (.4, 2.4), (2.4, 3.2)])) | stroke(s.T([(-9.6, 3.2), (-13, 1.4)])), BRASS[2], s.f)
    s.feather(RUST, (21, 27), (15, 15), (7, 2.6), 5.4, [[(5, 11, 1), (12, 11.6, 1), (8, 14, 1)], [(16, 6, 1), (11, 9.6, 1), (17, 10, 1)]])
    l = s.cel([(33, 6), (25, 5.4), (17, 10), (14.4, 19), (13.6, 31), (9.6, 44), (5, 55), (5.6, 66, 1), (15, 66, 1), (19, 55), (22, 44), (21, 33), (21.4, 25), (24, 17), (29, 12), (34, 10.4, 1)], H,
              [[(21, 26), (19, 36), (19, 48), (13, 62), (16, 66), (24, 48), (23, 30)]], lines=[(3, 1.6, (17.6, 24), (17, 36), (13, 50), (11, 62)), (0, 2.4, (23, 11), (17.6, 20), (16, 32), (11, 47)), (2, 2, (28, 9), (21, 15), (18.6, 24)), (3, 1, (31, 8), (24, 12), (20.6, 20)), (2, 2, (14, 38), (10, 48), (8, 58))])
    r = s.cel([(33, 6), (40, 8), (44, 14), (45, 23), (44.6, 32, 1), (42.6, 25), (40.6, 17), (37.6, 12), (34, 10.4, 1)], H, [[(41, 12), (46, 20), (45, 32), (42, 24)]], lines=[(3, 1, (36, 9), (40.6, 13), (43, 21))]); s.cast(l | r)
    if grave: return s
    s.letter((51, 52), -9); s.cel([(62, 66, 1), (45, 66, 1), (42, 63), (45, 60.6), (55, 61), (63, 58, 1)], VIOLET, edge=(1, 1)); s.hand('hold', 36, 54); return s

def cheese(s):
    """A wheel somebody has already been at."""
    c = s.cel([(31.6, 58), (36, 53.6), (45, 51.6), (56, 52), (64, 55, 1), (64, 67, 1), (31.6, 67, 1)], T4('ffeaa0 eec25a c08a3a 7e5434'), edge=(0, 0)); s.put(fill([(30, 58), (38, 57.6), (47, 57), (64, 58.4), (64, 67), (30, 67)]), 'd9a044', c)
    s.put(stroke([(33, 57.6), (40, 57), (48, 56.4), (57, 56.6), (63, 57.6)]), 'fff0b4', c)
    for x, y, a, b in ((37, 60.6, 2.6, 1.9), (45, 62, 1.7, 1.4), (41, 55, 1.8, .9), (60, 61.4, 2.4, 1.8)): m = oval(x, y, a, b); s.put(m, 'a8692e', c); s.put({(p, q) for p, q in m if (p - 1, q - 1) not in m}, '6f4028', c); s.put({(p, q) for p, q in move(m, 1, 1) - m if (p + 1, q) not in m}, 'f3c964', c)

def bram(second=False, hurt=False):
    """Somebody has to lean on things round here. `hurt`: the night the beam leaned on him."""
    s = Sitter('brown', (30, 27) if hurt else (28, 25), -10 if hurt else 8, jaw=1.2, chin=.6); H, S = JET, s.S; T = s.T
    s.bust(BLUE, 1, 1); s.neck(1); s.cel([(16, 45, 1), (21, 50), (27, 55, 1), (34, 50), (38, 47, 1), (40, 50), (34, 56), (28, 62, 1), (20, 57), (13, 49)], BLUE, lines=[(2, 2, (17, 50), (23, 56), (27, 59))])
    s.ear(); s.face(2 if hurt else 1); s.eyes('glad' if second else 'up' if hurt else 'tired', '4a2f28'); s.nose(.2, .2, 0, 1.2); s.brows(H, *([((-10.4, -5), (-6.4, -7.4), (-2, -5.6)), ((1.8, -5.6), (4.4, -7.2), (7.2, -5.2))] if second else [((-10.6, -2.6), (-6.4, -5), (-2, -7)), ((1.8, -7), (4.4, -5.6), (7.2, -2.8))] if hurt else []), w=2.4)
    s.on(H, [(-12.4, 1.6), (-12.6, 8), (-9.4, 16), (-3, 20), (3, 19.6), (6, 15.6), (6.6, 10), (4.6, 10.6), (1, 10.6), (-3, 11.4), (-5.6, 13.4), (-8.4, 10.6), (-10, 5), (-10.8, 1.6)], lit=[[(-10, 11), (-7, 14.4), (-4, 17), (-7, 16.4)]], lines=[(3, 2, (-10, 14), (-4, 18.6), (3, 18)), (0, 1, (-11.4, 5), (-11, 9), (-9.4, 12))], cast=False, ink=S[4])
    s.mouth('smile' if second else 'down' if hurt else 'wry', .55); s.put(brush(T([(-4.4, 12.2), (.6, 10.6), (5.4, 11.8)]), 1, 2, 1), H[1], s.f); s.put(stroke(T([(-3, 11.4), (.4, 10.4)])), H[0], s.f)
    s.on(H, [(-11.8, 4, 1), (-13.8, 0), (-14.4, -7), (-10.6, -13.4), (-3, -16.4), (4, -14.8), (8.6, -9.6), (8.4, -4, 1), (6.4, -7.4), (1, -8.6), (-5, -8), (-9.4, -5.4), (-10.6, 0, 1)], [[(4, -13), (9, -8), (8, -4), (4, -8)]], [[(-10, -11), (-4, -14.4), (0, -14), (-6, -11.4), (-10.6, -7)]], [(3, 1, (-8, -7), (-4, -9.4), (1, -10)), (3, 1, (-12, -4), (-10.4, -8), (-7, -10.6))])
    if hurt:  # soot where the smoke went by, ash in his hair, and a hand to his ribs
        for m, k in ((fill(T([(-11.6, 4), (-7, 2.8), (-4.4, 5.4), (-6, 8.4), (-10, 9)])), .5), (fill(T([(-5, -8.4), (1, -9.4), (4, -7), (0, -5.4)])), .45), (fill(T([(3.4, 4.6), (6.4, 4), (6.4, 8), (4, 9)])), .5)):
            for q in m & s.f: s.px[q] = mix(s.px[q], COAL[2], k) if s.px[q] in S[:4] else s.px[q]
        s.px.update({q: DIM for q, c in s.px.items() if c == WHITE})  # smoke in his eyes
        s.put(stroke(T([(-9.8, .8), (-8.6, 2.6), (-8.2, 4.4)])), RED[1], s.f)
        s.lock(2.6, H, T([(-3, -12)])[0], T([(-1.4, -8.6)])[0], T([(1.6, -5.4)])[0])
        for x, y in ((-8, -11), (-3, -14), (3, -12), (-11, -4), (6, -9), (-6, 15), (1, 17.6), (-10, 10)): s.put({s.dot(x, y)}, ASH[1])
        s.cel(brush([(3, 58), (14, 63), (26, 61)], 8, 8, 6), BLUE, lines=[(2, 2, (8, 57), (13, 60), (14, 65))]); s.hand('fist', 26, 53, True); return s
    cheese(s); s.cel(brush([(56, 57), (50, 48), (43.6, 40)], 10, 8, 6.6), S, lit=[brush([(50, 53), (46, 47), (43, 42)], 0, 2.4, 1)], edge=(0, 2))
    s.cel([(63, 48), (55, 45.6), (48, 50, 1), (49.6, 57, 1), (63, 58, 1)], BLUE, lines=[(2, 2, (59, 48), (54, 51), (53, 56))]); s.hand('fist', 33, 33); return s

def canary(s, x, y):
    Y = T4('fff2a0 f2c74e c08a38 7e5434')
    s.put({(x + 3, y + 17), (x + 3, y + 18), (x + 6, y + 17), (x + 6, y + 18)}, RUST[2]); s.cel(brush([(x + 6, y + 12), (x + 12, y + 18)], 4, 3, 2.4), Y)
    s.cel([(x, y + 9), (x + .6, y + 4), (x + 4, y), (x + 8.4, y + 1), (x + 10, y + 5), (x + 10, y + 11), (x + 6, y + 17), (x + 2, y + 15)], Y)
    s.cel([(x + 1, y + 8), (x + 6, y + 8), (x + 10, y + 14), (x + 11, y + 18, 1), (x + 4, y + 14)], Y, [[(x + 3, y + 11), (x + 8, y + 12), (x + 11, y + 18), (x + 4, y + 14)]], edge=(1, 1), ink=Y[3])
    s.cel([(x + 9, y + 3.4), (x + 13, y + 5.4, 1), (x + 9, y + 6.6)], RUST, edge=(0, 1)); s.put({(x + 7, y + 4), (x + 7, y + 5)}, PUPIL); s.put(stroke([(x + 5, y + 2.4), (x + 8.6, y + 3.6)]), Y[3])

def pell(bird=True):
    """Fifty years down the mine and one friend, who has opinions. Without her there is only the feather."""
    s = Sitter('fair', (27, 24), 3 if bird else 7, jaw=.6, chin=-.2, cheek=-.6); H, S = ASH, s.S
    s.bust(COAL, 1, 1); s.neck(.4); s.cel([(15, 44, 1), (20, 49), (27, 52), (34, 49), (38, 45.4, 1), (40, 50), (33, 56), (30, 61, 1), (26, 57), (18, 54), (12.6, 48)], RUST, [[(28, 54), (40, 47), (40, 52), (31, 60)]], lines=[(2, 2, (15, 48), (21, 53), (27, 55)), (3, 1, (27, 56), (29, 53))])
    s.cel(brush([(6, 50), (16, 58), (24, 67)], 3.6, 3.6, 3.6), LEATHER, edge=(1, 1))
    s.ear(); s.face(3); s.shaved(.22, ASH); s.eyes('tired', '6a88a4', near_='tired' if bird else 'low'); s.nose(1, 1.2, .4, 1); s.mouth('wry' if bird else 'down', .2)
    s.brows(H, *([((-10.6, -3.4), (-6.4, -5.6), (-2, -3.6)), ((2, -4.4), (4.8, -6.4), (7.8, -4.6))] if bird else [((-10.4, -2.4), (-6.4, -5.4), (-1.6, -5.4)), ((1.6, -5.8), (4.6, -5.6), (7.6, -3))]), w=3)
    s.on(H, [(-12, 5, 1), (-15.6, 3, 1), (-14.4, -1), (-17, -5, 1), (-14, -8), (-14, -13, 1), (-9.6, -13), (-7, -17.4, 1), (-3, -15), (1.6, -17.6, 1), (4, -14), (8.6, -14, 1), (8, -9), (9.4, -5, 1), (5.6, -8), (3, -11), (-1, -9.6), (-4, -11), (-7.6, -7.6), (-9.6, -8), (-10.8, -2), (-10.6, 3, 1)], [[(4, -15), (10, -13), (9, -4), (4, -10)]],
         lines=[(0, 2, (-12.6, -6), (-10, -11), (-6, -14)), (3, 1, (-9, -8), (-8, -12), (-6.6, -15)), (3, 1, (0, -10), (1, -13), (1.6, -16)), (3, 1, (-12, 2), (-13, -3), (-12, -7)), (2, 1.6, (-4, -11), (-4, -14))])
    s.put({s.dot(*q) for q in ((-8, 6), (-7, 6), (-7, 7), (3.4, -9), (-3, 17))}, S[3], s.f)
    if bird: canary(s, 45, 32)
    else:  # caught in the wool of his coat: no line round it
        Y = T4('fff2a0 f2c74e c08a38 7e5434')
        for y, row in enumerate(('........aab', '.....aaabb.', '...aaabcb..', '..aabcbb...', '.abcbb.....', '..c........', 'c..........')):
            s.put({(43 + x, 51 + y) for x, ch in enumerate(row) if ch == 'a'}, Y[0]); s.put({(43 + x, 51 + y) for x, ch in enumerate(row) if ch == 'b'}, Y[1]); s.put({(43 + x, 51 + y) for x, ch in enumerate(row) if ch == 'c'}, Y[2])
    return s

CAST = {'maren': maren, 'maren-2': lambda: maren(True), 'maren-3': lambda: maren(grave=True), 'bram': bram, 'bram-2': lambda: bram(True), 'bram-3': lambda: bram(hurt=True), 'pell': pell, 'pell-alone': lambda: pell(False)}
