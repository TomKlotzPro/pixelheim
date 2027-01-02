"""Who blows glass on the Smoking Isle: Vesna."""
from sitter import *

GLASS, HOT = T4('dcf6f0 86c6cc 4f8fa6 2f5a76'), T4('ffeeb0 f0b048 cc6c30 86392c')


def vesna():
    """Forty years at the mountain's mouth took her eyebrows; the goggles are for what remains. This one came out crooked: it's the one she likes."""
    s = Sitter('tan', (26, 27), -3, jaw=.3, chin=.1, cheek=.6, ridge=.1); H, S = ASH, s.S
    K = s.cel(oval(20, 8.4, 7.6, 6.2), H, edge=(1, 2)); s.put(stroke([(14, 9), (18, 4.6), (25, 5)]) | stroke([(16, 11.6), (20, 7.6), (26.4, 8.6)]), H[3], K)
    s.bust(WINE, 0, 2); s.neck(-.4, 23)
    s.cel([(17, 50, 1), (21, 54), (29, 57), (37, 54.6), (42, 50.6, 1), (46, 66, 1), (13, 66, 1)], LEATHER, edge=(1, 1), lines=[(3, 1, (19, 55), (28, 59.6), (40, 55.6)), (3, 1.6, (27, 61), (26, 66))])
    for a, b in (((13, 45.4), (18.6, 52)), ((46, 47), (41, 52))): s.put(brush([a, b], 2, 2.6, 2), LEATHER[2]); s.put(stroke([a, b]), LEATHER[1])
    s.ear(); s.face(3); s.eyes('smile', '7a6238'); s.nose(.2, .5, 0, .3); s.mouth('smile', .25)
    s.put(stroke(s.T([(-10, -4.6), (-6.4, -5.8), (-2.4, -4.8)])) | stroke(s.T([(2.2, -5), (4.4, -5.8), (6.8, -4.8)])), S[2], s.f)  # where they were
    s.on(H, [(-12, 5, 1), (-14.6, -2), (-13.8, -10), (-8.6, -16), (0, -18), (6, -15.6), (9.4, -9), (9, -2, 1), (7, -7.6), (2, -10), (-4, -10.4), (-9, -6.4), (-10.8, 0)], [[(2, -16), (9, -9), (8.6, -2), (5, -8)]], lines=[(3, 1, (-12.6, -2), (-9.4, -10), (-2, -16)), (3, 1, (-9, -6), (-5.6, -12), (0, -16.6)), (3, 1, (5.4, -9), (4, -13), (1, -16.6))])
    s.lock(1.6, H, *s.T([(-11.4, 4), (-13.2, 9), (-11, 13.4)]))
    # the goggles, pushed up
    G = s.cel(s.T([(-14.8, -6.4, 1), (-6, -11.6), (4, -11.6), (9.6, -8, 1), (9.6, -11.4, 1), (4, -15), (-6, -15), (-14.4, -10.4, 1)]), LEATHER, edge=(1, 1)); s.cast(G)
    for x, r in ((-4.6, 5), (5.4, 4)):
        q = s.T([(x, -12.6)])[0]; rim = s.cel(oval(*q, r, 4.7), COPPER, edge=(1, 1)); lens = oval(*q, r - 1.9, 2.9); s.put(lens, GLASS[2]); s.put({(a, b) for a, b in lens if (a + 1, b + 1) not in lens}, GLASS[3]); s.put(stroke([(q[0] - r * .3, q[1] - 1.4), (q[0] + r * .2, q[1] - 2)]), GLASS[0], lens); s.cast(rim)
    # the pipe, and what is on the end of it, still hot: its neck leaned and she let it
    s.cel(brush([(31, 63), (42, 48.6), (46, 43)], 1.7, 1.7, 1.4), IRON, edge=(1, 1))
    s.cel(brush([(45.6, 43.6), (47.4, 39.6), (46.6, 35), (48.6, 31)], 1.5, 2.4, 3.2), HOT, edge=(1, 1)); m = oval(52.6, 22.6, 8.6, 8.8); B = s.cel(m, HOT, edge=(0, 0))
    s.put({(x, y) for x, y in m if (x - 2, y - 3) not in m}, HOT[2]); s.put({(x, y) for x, y in m if (x + 2, y + 2) not in m}, HOT[2]); s.put(stroke([(50, 28.6), (55, 28.4), (58.6, 24.6)]), HOT[0], B)
    s.put(oval(49.4, 18.6, 1.8, 2.2), 'fffdf2', B); s.put({(48, 22), (48, 23)}, HOT[0], B); s.put(oval(50, 30, 2.6, 1.4) & m, HOT[1])
    s.hand('grip', 34, 49); return s


CAST = {'vesna': vesna}
