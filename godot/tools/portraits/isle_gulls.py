"""Who keeps the school on the Puffin Stacks: Signe."""
from sitter import *


def signe():
    """Ten thousand and six. She holds the slate; the one she's missing is looking over it."""
    s = Sitter('fair', (26, 27), -3, jaw=-.2, chin=.2, cheek=.4, ridge=.2); H, S = ASH, s.S
    s.cel(brush([(9, 11), (24, 6.6), (39, 1.8)], 2, 2, 2), BRASS, edge=(1, 1)); s.put(stroke([(38.6, 1.8), (40, 1.4)]), INK)
    K = s.cel(oval(24, 8, 8, 6.4), H, edge=(1, 2)); s.put(stroke([(18, 9), (22, 4), (29, 4.4)]) | stroke([(20, 11), (24, 7), (30, 8)]), H[3], K)
    s.bust(BRASS, 0, 3); s.neck(-.6, 23)
    s.cel([(16, 45, 1), (21, 51), (27, 55, 1), (33, 51), (38, 46, 1), (41, 51), (34, 59), (27, 63, 1), (20, 60), (12, 50)], NAVY, edge=(1, 1), lines=[(3, 1, (16, 50), (21, 56), (26, 59))])
    s.ear(); s.face(3); s.eyes('calm', '4f6f7c', far='calm'); s.nose(.4, .6, 0, 0); s.brows(H, ((-10.4, -4.4), (-6.4, -6.4), (-2, -4.6)), ((1.8, -5), (4.4, -6.6), (7.2, -4.8)), 1.4); s.mouth('wry', .3)
    s.on(H, [(-12, 5, 1), (-14.4, -2), (-13.6, -10), (-8, -16), (0, -18), (6, -15.6), (9.2, -9), (8.8, -2, 1), (6.6, -7), (2, -11), (-3, -11.6), (-8, -7), (-10.8, 0)], [[(2, -16), (9, -9), (8.6, -2), (5, -8)]], lines=[(3, 1, (-12.6, -2), (-9, -10), (-2, -16)), (3, 1, (-8.6, -6.6), (-5, -12), (0, -16.6)), (0, 1.8, (-11, -7), (-7, -13), (-2, -15.6)), (3, 1, (5.4, -8), (4, -13), (1, -16.6))])
    s.lock(1.6, H, *s.T([(-11.4, 4), (-12.8, 9), (-10.6, 13)]))
    # the one behind the slate: black cap, white cheek, a beak in three colours
    P = s.cel([(45, 46, 1), (44, 33), (46, 25), (51, 21.4), (57, 23), (60, 29), (61, 46, 1)], COAL, edge=(1, 2)); s.put(oval(51, 29.4, 4.6, 4.8) & P, LINEN[0]); s.put(oval(51, 31.6, 4, 2.4) & P, LINEN[1])
    s.cel([(47.6, 27, 1), (43, 27.4), (39.4, 31.4, 1), (42, 33.6), (47.6, 33.4, 1)], RED, edge=(1, 1)); s.put(stroke([(46.4, 27.6), (46.4, 33)]), BRASS[1]); s.put(stroke([(41, 31.6), (46, 31)]), RED[3])
    s.put({(50, 28), (51, 28), (50, 29), (51, 29)}, INK); s.put({(50, 28)}, 'fff6e0'); s.put({(49, 26), (50, 26), (51, 26)}, COAL[2])
    # the slate, in its wooden frame, and the count as it stands
    s.cel([(37, 40, 1), (62, 37.6, 1), (62.6, 60, 1), (39, 62.4, 1)], EARTH, edge=(1, 2)); B = s.cel([(40, 42.8, 1), (59.6, 41, 1), (60, 57.6, 1), (41.6, 59.4, 1)], COAL, edge=(0, 1))
    for i in range(3):
        x = 42.6 + i * 6; y = 46 - i * .5
        for k in range(4): s.put(stroke([(x + k * 1.2, y), (x + k * 1.2, y + 4)]) if k % 2 == 0 else set(), LINEN[1], B)
        s.put(stroke([(x - .6, y + 3.4), (x + 4, y + .6)]), LINEN[0], B)
    s.put(stroke([(43, 55.6), (51, 54.8)]), LINEN[2], B)
    s.hand('hold', 34, 53); return s


CAST = {'signe': signe}
