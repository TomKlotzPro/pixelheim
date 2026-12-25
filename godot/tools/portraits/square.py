"""The nine who trade, keep and grumble round Pixelheim's square. draw.py draws them."""
from collections import Counter
from itertools import combinations
from kit import *
PLN, WHI, GRY, BLK = SKIN['plain'], HAIR['white'], HAIR['grey'], HAIR['black']

def skin(p, T, o, pts, S=PLN, c=(-1, 1), r=(14, 21), cuts=(.965, .56, .02, -.45)):
    """A face's base: the shape, its bands of light."""
    f = p.part(fill(T(pts)), S[1], S[4]); p.ball(f, o(*c), r, S, cuts); p.tidy(f); return f

def trim(p):
    """The first and last column and the top row stay free for the outline."""
    p.px = {q: c for q, c in p.px.items() if 0 < q[0] < 63 and 0 < q[1]}
    while len(n := Counter(p.px.values())) > 36:  # and no more tones than the first four have: the two nearest are one
        a, b = min(combinations(n, 2), key=lambda ab: sum((x - y) ** 2 for x, y in zip(rgba(ab[0]), rgba(ab[1])))); a, b = sorted((a, b), key=n.get)
        for q in [q for q, c in p.px.items() if c == a]: p.px[q] = b
    return p

# ---------------------------------------------------------------- Old Tomas: brows like hedges, his chin on his hands on his stick
def tomas():
    p = Pic(); S, W, B = PLN, WHI, ramp('8e5634'); T, o, dot = head(-5, (31, 26))
    # a back that carried water forty years: the shoulders come up past his jaw
    body = p.part(fill([(22, 37), (12, 38), (5, 43), (1.6, 51), (1, 68, 1), (63, 68, 1), (62, 53), (58, 44), (51, 39), (42, 37)]), B[2], B[4])
    p.put(brush([(18, 39.5), (8, 44), (4, 56)], 2, 5, 4), B[1], body); p.put(brush([(14, 40), (8, 43.6), (5, 49)], 0, 2, 0), B[0], body)
    p.put(fill([(46, 39), (54, 42), (62, 51), (63, 68, 1), (50, 68, 1), (52, 53)]), B[3], body)
    for s in (-1, 1): ear(p, T, s, S, 1.45, 4)
    f = skin(p, T, o, [(-11, -9), (-12.4, -1), (-11.4, 5), (-13.2, 11), (-11.6, 17), (-5, 20), (5, 20), (11.6, 17), (13.2, 11), (11.4, 5), (12.4, -1), (11, -9), (6, -13.4), (-6, -13.4)], cuts=(.965, .46, -.2, -.85))
    # his hair lies flat; what grew went to the brows
    h = p.part(fill(T([(-12.4, -5, 1), (-15, -6, 1), (-15.8, -11), (-14.4, -16), (-10, -19.8), (-3, -21), (5, -21), (11.4, -19.4), (15, -15.6), (16, -10.6), (15, -5, 1), (12.4, -4, 1), (11.4, -10), (7, -13.6), (5, -11, 1), (2, -14), (-1, -11, 1), (-4, -14), (-6, -11.6, 1), (-8, -13), (-11.6, -9.6)])), W[1], W[4])
    p.put(fill(T([(3, -21.6), (12, -19.4), (16, -15), (17, -10), (16, -4, 1), (12, -3, 1), (11, -10), (8, -13.4), (6, -16)])), W[2], h)
    for w in ([(-1, -18.6), (-9, -17), (-14, -11)],): p.put(brush(T(w), 1, 3.4, 0), W[0], h)
    for w in ([(-1, -11), (-2, -15), (0, -20.4)], [(-6, -11), (-8, -14), (-6, -18)], [(-10.6, -11), (-13.4, -13), (-14, -16)]): p.put(brush(T(w), 1.2, 1.4, 0), W[2], h)
    for w in ([(4.6, -11), (4, -15), (4, -20)], [(8, -11), (9, -14), (7, -18.6)], [(12, -8.6), (14, -11), (12, -16)]): p.put(brush(T(w), 1.4, 1.6, 0), W[3], h)
    # a forehead that has been surprised for eighty years
    p.put(stroke(T([(-6, -8.8), (-1, -9.4), (6, -8.8)])), S[2], f)
    # small eyes under the hedges: one asks, one knows
    E = {'k': DRK, 'w': WHT, 'h': 'ffffff', 'i': '7a93b0', 'd': S[3]}
    p.rows(19, 25, ['...kkkkk.', '..kwwhkwk', '.k.wwikw.', '...wwikw.', '.d..ddd..', '..d....d.', '...dddd..'], E)
    p.rows(35, 26, ['..kkkkkk', 'kkwhkwk.', '..wikw..', '..dddd.d', '.d....d.', '..dddd..'], E)
    # the nose
    n = p.part(fill(T([(-1.8, 0), (-3, 5), (-5.6, 9), (-4.2, 12.4), (0, 13.6), (4.6, 12.2), (6, 8.8), (3.4, 5), (1.8, 0)])), S[1], S[3])
    p.put(fill(T([(1.4, 0), (3.4, 5.4), (6.2, 9), (4.2, 13), (-1.4, 14), (2, 9.6)])), S[2], n); p.put(fill(T([(-3.4, 10.6), (-1, 9), (2.4, 9.2), (4.2, 10.6), (2.6, 12.2), (-2, 12.4)])), 'e0805a', n); p.put(brush(T([(-1.6, 3), (-2.4, 6), (-3.2, 8.4)]), .8, 1.8, 2.2), S[0], n)
    p.put({dot(-3.6, 12.4), dot(3.6, 12.2)}, S[4])
    # no teeth, plenty to say
    p.put(stroke(T([(-6, 10.6), (-9, 13), (-9.4, 16)])) | stroke(T([(6.4, 10.4), (9.4, 12.6), (10, 15)])), S[3], f)
    p.put(stroke(T([(-6.6, 16.6), (-3, 15.2), (2, 15.6), (5, 15.2), (8, 13)])), DRK, f)
    # the hedges, nobody has clipped them since the wedding
    L = {'a': W[0], 'b': W[1], 'c': W[2], 'd': W[3], 'e': S[4]}
    lb = ['.a........................', '.ab.......................', '..ab......................', '..bab.....................', '...bab.a..................', '....babbabb...............', '....cbabbabba....aa.aa....', '.....cbabbabbaaaabaaabba..',
          '......cbabbaabaabbabbabbb.', 'aa....bcbaaabbabbbabbbabbb', '.bba.bbbcbbabbbcbbabbbcbbb', '..cbbabbbcabbbcbbcbbcbbcbc', '....ccbbcbcbcbbcbbc.cbccb.', '......c.cbbcbcbc.c...c.c..', '.........c.c.c............']
    rb = ['...........................a..', '..........................ab..', '.........................ab...', '...................a....bab...', '....aa.ab..a......ba.a.bab....', '..abaabbaabbabbaabbabbabbc....', '.abbabbabbbabbbbbabbabbabc....', 'bbbabbbcbbabbbcbabbabbabc.....', 'bcbbbcbbbcbbbcbbbbabbabbb.....',
          'cbbcbbcbbcbbcbbcbbcbbcbbbb.aa.', '.cbcbccbccbcbbcbcbbcbbcbbbbb..', '..c.c..c..c.cbc.cbccbcbcc.....', '.............c.c.c..c.c.......']
    for x, y, a in ((2, 10, lb), (33, 14, rb)):
        m = {(x + i, y + j) for j, t in enumerate(a) for i, ch in enumerate(t) if ch != '.'}; e = near(m); g = near(m | e); g |= near(g | m | e)
        p.put({q for q in g if p.px.get(q) in W[:2]}, W[2]); p.put({q for q in e if p.px.get(q) in W}, W[4]); p.put({q for q in e if (q[0], q[1] - 1) in m and p.px.get(q) in S}, S[3]); p.rows(x, y, a, L)
    # the stick, then his hands on it, one on the other
    st = p.part(fill([(28.6, 55, 1), (34.6, 55, 1), (34, 68, 1), (29.6, 68, 1)]), 'a5764c', B[4]); p.put({(30, y) for y in range(57, 64)}, 'd2a066', st); p.put({(33, y) for y in range(57, 64)}, '74492f', st)
    sl = p.part(brush([(63, 68), (57, 59), (46, 54)], 12, 12, 9), B[3], B[4]); p.put(brush([(60, 60), (54, 55), (47, 52)], 1, 3, 2), B[2], sl)
    sl = p.part(brush([(0, 70), (6, 58), (16, 51)], 12, 12, 9), B[1], B[4]); p.put(brush([(3, 61), (8, 53.6), (15, 48.6)], 1, 2.6, 1), B[0], sl); p.put(brush([(8, 64), (12, 58), (18, 54)], 3, 3, 1), B[2], sl)
    # his elbow, mended with what there was
    q = fill([(4.4, 56, 1), (11, 50.6, 1), (15, 55.4, 1), (8.6, 61.4, 1)]); p.part(q, '66744a', B[4]); p.put(fill([(4.4, 56, 1), (11, 50.6, 1), (12.4, 52.4, 1), (6, 58, 1)]), '86935c', q); p.put({k for k in q if near({k}) - q and sum(k) % 2}, 'cdbb86', q)
    p.rows(18, 43, ['....eeeeeeeeeeeeee.......', '..eebbbbbbbbbbbbbcee.....', '.ebbaabbbabbbbabbbcce....', 'ebbaabbbaabbbaabbabccde..', 'ebbbbbbbbbbbbbbbbbbcccde.', 'ebbbdbbbbdbbbbdbbbbdccde.', 'ebbbdbbbbdbbbbdbbbbdccde.', '.ebcdbbbcdbbbcdbbbcdcde..',
        '.ebcdbbbcdbbbcdbbbcdcdeee', '..eeebbcdbbbcdebccdeeccde', '...ebeeeeebceeceeeebcccde', '...ebbcdbbbcdbbbcdbbcccde', '...ebbcdbbbcdbbbcdbbccde.', '....eecddbccddbccddccde..', '......eeeeeeeeeeeeeeee...'], dict(zip('abcde', S)))
    return trim(p)

# ---------------------------------------------------------------- Smith Hilda: her breakfast on the hammer, and not a word
STL = ['d9d5cd', 'a5a09b', '75716f', '4c484c', '2b2630']
def smith():
    p = Pic(); S = PLN; T, o, dot = head(3, (40, 31)); L = ramp('6b4028'); R = ['f0604a', 'd0282a', '9c1626', '5e1026']; K = ['8b8791', '625e69', '46424c', '322d38', '231c29']; H = ['dc9460', 'a85c38', '7a3a2c', '54242c']
    # arms like a door, sleeves rolled; a leather apron
    body = p.part(fill([(30, 47), (18, 48.6), (9, 52), (3.6, 59), (2, 68, 1), (63, 68, 1), (63, 57), (58, 51), (50, 47)]), K[2], K[4])
    p.put(brush([(22, 50.6), (12, 54), (6, 66)], 2, 5, 4), K[1], body); p.put(brush([(18, 51), (10, 54.4), (7, 60)], 0, 2, 0), K[0], body); p.put(fill([(52, 49), (59, 52), (63, 59), (63, 68, 1), (56, 68, 1), (56, 57)]), K[3], body)
    neck = p.part(fill([(32, 42), (31, 50), (39, 57), (47, 50), (47, 42)]), S[2], K[4]); p.put(fill([(30, 42, 1), (49, 42, 1), (49, 50), (41, 54), (39, 51), (31, 47)]), S[3], neck); p.put(stroke([(34, 50), (37, 55)]) | stroke([(43, 51), (41, 55)]), S[3], neck)
    ap = p.part(fill([(29, 57, 1), (50, 57, 1), (52, 68, 1), (27, 68, 1)]), L[2], L[4]); p.put(brush([(29, 58), (38, 58.4), (50, 58)], 2, 2, 2), L[1], ap); p.put(fill([(46, 58, 1), (50, 58, 1), (52, 68, 1), (47, 68, 1)]), L[3], ap)
    for a in ([(27, 47), (29, 52), (31, 58)], [(52, 48), (50, 53), (48, 58)]): q = p.part(brush(a, 3.4, 3.4, 3.4), L[2], L[4]); p.put(brush([(x - .6, y) for x, y in a], 1, 1, 1), L[1], q)
    # the plume: a brush that has met the ceiling
    pl = p.part(fill([(37, 9), (34, 5), (36, 2.4, 1), (39, 3), (42, 1, 1), (45, 2), (49, 1.4, 1), (51, 4), (55.6, 5, 1), (55, 9), (58, 13, 1), (55, 14), (56, 19, 1), (52, 15), (48, 10), (43, 9)]), R[1], R[3])
    for w in ([(39, 8), (40, 5), (42, 2.6)], [(43, 8), (46, 5), (48, 2.6)]): p.put(brush(w, 1.6, 2, 0), R[0], pl)
    for w in ([(47, 9), (51, 7), (54, 6)], [(50, 11), (54, 11), (57, 13)], [(41, 8), (43, 5), (44, 3)]): p.put(brush(w, 1.6, 1.8, 0), R[2], pl)
    # her braid, over the shoulder
    q = p.part(fill([(53.4, 57, 1), (58.4, 57, 1), (60.4, 61), (59, 63.6, 1), (57, 61.8, 1), (55.4, 64.6, 1), (52.6, 61)]), H[1], H[3]); p.put(brush([(54.6, 58), (54, 61)], 1, 1.8, 0), H[0], q); p.put(brush([(58, 58), (59, 61.6)], 1, 1.8, 0), H[2], q)
    V = ['aaabdbbbc', 'daaabbbcd', 'adaabbcdb', 'aadabcdbb', 'aaadddbbc']; B = [(49 + (k + 3) // 5, 41 + k, V[k % 5]) for k in range(15)]
    p.part({(x + i, y) for x, y, t in B for i in range(9)}, H[1], H[3])
    for x, y, t in B: p.rows(x, y, [t], dict(zip('abcd', H)))
    q = p.part(fill([(52.6, 56, 1), (59, 56, 1), (59, 58, 1), (52.6, 58, 1)]), R[1], H[3]); p.put({k for k in q if k[0] > 56}, R[2], q); p.put({(53, 56), (54, 56)}, R[0], q)
    # the face
    f = skin(p, T, o, [(-11.4, -8), (-11.6, 1), (-10.6, 6.6), (-7.2, 12.2), (-3, 16.8), (0, 17.8), (3, 16.8), (7.2, 12.2), (10.6, 6.6), (11.6, 1), (11.4, -8), (0, -12)], cuts=(.965, .46, -.3, -.95))
    p.put(fill(T([(-12, -8, 1), (12, -8, 1), (12, -4.4), (0, -5.4), (-12, -4.4)])), S[3], f)
    # eyes that have already said no
    E = {'k': DRK, 'w': WHT, 'i': '5a6f86', 'h': 'ffffff', 'd': S[3], 'c': S[2]}
    p.rows(29, 29, ['.kkkkkkk.', 'k.whikwkk', '..wwikw..', '.d.ddd...'], E); p.rows(42, 30, ['.kkkkkkk', 'kkwhikwk', '..wwikw.', '..dddd..'], E)
    p.put(brush(T([(-10, -2.8), (-6, -3.2), (-2.8, -1.4)]), .8, 1.5, 1.4), H[3], f); p.put(brush(T([(2.8, -1.6), (6, -4), (10, -4)]), 1.4, 1.5, .8), H[3], f)
    # a nose that was broken once; the other fellow's was too
    n = p.part(fill(T([(-1.6, 1), (-1.4, 4), (-3.8, 7.6), (-2.6, 9.8), (0, 10.4), (2.8, 9.6), (4, 7.4), (3, 4.4), (1.8, 1)])), S[1], S[3])
    p.put(fill(T([(1.4, 1), (2.8, 4.6), (4.4, 7.6), (2.8, 10.2), (-1, 10.6), (1.4, 7.6)])), S[2], n); p.put(brush(T([(-.2, 2), (-.6, 5), (-1.6, 7.6)]), 1, 1.4, 1.6), S[0], n); p.put({dot(-2, 9.6), dot(2.6, 9.4)}, S[4])
    # the mouth: shut; its right corner has other ideas
    p.put(brush(T([(-3.4, 14.4), (0, 15.2), (3.6, 13.8)]), 1.2, 2.4, 1.2), 'bf5646', f); p.put(stroke(T([(-2.4, 12.4), (2, 12)])), 'b05a44', f); p.put(stroke(T([(-5.6, 14), (-2, 13.2), (1.6, 13.4), (4.4, 12.4), (7, 9.8)])), DRK, f); p.put(stroke(T([(7, 8.4), (8.6, 10), (8.4, 12)])), S[4], f); p.put(brush(T([(-2, 17), (1, 17)]), 0, 1.2, 0), S[3], f)
    # soot
    p.put(brush(T([(-10.4, 7), (-7.6, 6.6), (-5.6, 8)]), 1.6, 2.4, 1), '8a5240', f); p.put(brush(T([(5.6, 6.4), (8.4, 5.6)]), 1, 1.6, 1), '7a4238', f); p.put({dot(-8.6, 9.6), dot(-5, 5.4)}, '8a5240', f)
    # the helm: a dome, a crest, a band, two cheek pieces
    for s in (-1, 1):
        c = p.part(fill(T([(s * 9.6, -7), (s * 17, -7), (s * 17.6, 3), (s * 16, 11), (s * 12, 15.4), (s * 10.4, 10), (s * 11, 3)])), STL[1 if s < 0 else 3], STL[4])
        if s < 0: p.put(brush(T([(-15.6, -4), (-15.8, 3), (-14, 10)]), 1, 2.4, 0), STL[0], c); p.put(brush(T([(-11.6, -3), (-12, 4), (-11.6, 12)]), 1.6, 2, 1), STL[2], c)
        else: p.put(brush(T([(11.6, -3), (12, 3), (12, 11)]), 1, 1.6, 0), STL[2], c)
        q = dot(s * 13.8, 8); p.put({q}, STL[0 if s < 0 else 1], c); p.put({(q[0] + 1, q[1]), (q[0], q[1] + 1)}, STL[4], c)
    dome = p.part(fill(T([(-16.4, -7), (-15.4, -15), (-10, -21), (0, -23.4), (10, -21), (15.4, -15), (16.4, -7)])), STL[2], STL[4]); p.ball(dome, o(-1, -8), (18, 17), STL, (.96, .62, .12, -.35)); p.tidy(dome)
    cr = p.part(brush(T([(1, -23), (1.6, -16), (1.6, -10)]), 4, 4, 4.4), STL[1], STL[3]); p.put(brush(T([(.4, -22), (.8, -16), (.8, -10)]), 1, 1.2, 1), STL[0], cr)
    p.put(stroke(T([(-12, -15), (-10, -12.4), (-7, -13)])), STL[3], dome); p.put(brush(T([(7, -18), (10, -14), (9, -10)]), 1, 2.6, 1), STL[4], dome)  # a dent; soot
    band = p.part(fill(T([(-18, -9), (0, -11), (18, -9), (18, -4), (9, -5.4), (0, -6), (-9, -5.4), (-18, -4)])), STL[1], STL[4])
    p.put(brush(T([(-16, -8), (-6, -9.6), (0, -9.8)]), 1.4, 1.4, 0), STL[0], band); p.put(fill(T([(7, -10.6), (18, -9), (18, -4), (7, -5)])), STL[2], band)
    for x, y in ((-14, -6.4), (-7, -7.4), (0, -7.8), (7.6, -7.4), (14.4, -6.4)): q = dot(x, y); p.put({q}, STL[4], band); p.put({(q[0], q[1] - 1)}, STL[0], band)
    # the hammer, and breakfast
    sh = p.part(fill([(8.4, 34, 1), (13, 34, 1), (20, 68, 1), (15, 68, 1)]), L[1], L[4]); p.put(fill([(11.6, 34, 1), (13, 34, 1), (20, 68, 1), (18, 68, 1)]), L[2], sh); p.put(stroke([(9.6, 36), (14, 56)]), L[0], sh)
    hd = p.part(fill([(1.4, 24, 1), (19.6, 24, 1), (20, 35.6, 1), (1.4, 35.6, 1)]), STL[2], STL[4]); p.put({q for q in hd if q[0] < 5}, STL[1], hd); p.put({q for q in hd if q[0] > 15}, STL[3], hd); p.put({q for q in hd if q[1] > 33}, STL[3], hd); p.put(stroke([(5, 27), (5, 35)]) | stroke([(15, 26), (15, 35)]), STL[4], hd); p.put({(2, y) for y in range(27, 33)}, STL[0], hd)
    eg = p.part(fill([(1.4, 23), (3, 20), (7, 18.4), (13, 18.6), (18.4, 20.4), (20.4, 23.4), (18.6, 26), (16, 25), (14.8, 29), (11.8, 28.4), (11, 25.4), (6.4, 26), (4.6, 28), (2, 26)]), 'fffaf0', STL[4])
    p.put(fill([(12, 22), (20.6, 21), (20.6, 25), (17, 26), (15, 29.4), (12, 28.6), (12, 25), (7, 25.6), (4, 28), (3, 26), (7, 23.6)]), 'dcd2d8', eg); p.put(brush([(5, 21), (9, 20), (15, 20.6)], 1, 1.4, 1), 'ffffff', eg)
    yk = p.part(oval(10.4, 19, 4.8, 4), 'f8b52c', 'c9b6b4'); p.put(oval(9, 17.8, 2.4, 1.6), 'ffe27a', yk); p.put(yk - oval(9.6, 18.2, 4.6, 3.8), 'd98420', yk)
    # her fist round the haft
    p.rows(11, 52, ['..eeeeeeee...', '.ebabbabbcee.', 'ebbabbabbcbce', 'ebbbbbbbbccde', 'ebeeeeeeeccde', 'eabbbbbceccde', 'ebbbbbcceccde', '.eeeeeeecccde', '..ebccecccde.', '...eeeeeeee..'], dict(zip('abcde', S)))
    return trim(p)

# ---------------------------------------------------------------- Old Hessa: a broom for a pillow, a sparrow asleep on her hat
SLK = ['dad4f4', 'b3aad8', '8d86b3', '5e5880', '3a3550']
def keeper():
    p = Pic(); S = PLN; T, o, dot = head(11, (27, 36)); K = SLK; Y = ['ffe9a4', 'efc25c', 'c98f38', '8f5a2a', '55302a']; D = ['d2a066', 'a5764c', '74492f']
    body = p.part(fill([(16, 47), (8, 50), (2.6, 57), (1, 68, 1), (62, 68, 1), (59, 57), (51, 50), (38, 46)]), K[2], K[4])
    p.put(brush([(13, 50), (6, 55), (4, 66)], 2, 5, 4), K[1], body); p.put(brush([(10, 51), (6, 55), (4.6, 61)], 0, 2, 0), K[0], body)
    p.put(fill([(44, 49), (54, 53), (62, 61), (62, 68, 1), (46, 68, 1)]), K[3], body)
    # her hair, gone soft
    L = p.part(oval(*o(-14, 3), 4.6, 5) | oval(*o(-14.4, 9), 4, 4), WHI[1], WHI[4]); p.put(brush(T([(-16, 0), (-16.6, 4), (-15.6, 9)]), 1, 2, 0), WHI[0], L); p.put(brush(T([(-12, 3), (-12, 8), (-13.6, 11.6)]), 1, 1.6, 0), WHI[3], L)
    f = skin(p, T, o, [(-12, -9), (-13.2, 0), (-14, 6), (-11.6, 12), (-5.6, 15.6), (0, 16.4), (5.6, 15.6), (11.6, 12), (14, 6), (13.2, 0), (12, -9)], r=(16, 20), cuts=(.965, .5, -.12, -.62))
    p.put(fill(T([(-14, -9, 1), (14, -9, 1), (14.4, -1), (6, -2.6), (-6, -2.6), (-14, -.6)])), S[3], f)
    # apples in her cheeks
    for x, y, r in ((-8.4, 7.4, 3.6), (8.6, 7, 3.2)): c = fill(T([(x - r, y), (x, y - r * .8), (x + r, y), (x, y + r * .8)])); p.put(c, 'ec9066' if x < 0 else 'c8663f', f)
    p.put(brush(T([(-10, 5.8), (-8, 5.2)]), 1, 1.4, 0), S[0], f)
    # shut, and staying shut
    for x, s in ((-6, 1), (6, 1)):
        p.put(brush(T([(x - 3, 1), (x, 1.4), (x + 3, 1)]), 1, 2.6, 1), S[1 if x < 0 else 2], f); p.put(stroke(T([(x - 3.8, 1.8), (x - 2, 3.4), (x + 1, 3.8), (x + 3.8, 2)])), DRK, f)
    p.put(stroke(T([(-10.4, 1), (-12, 0)])) | stroke(T([(-10.6, 3), (-12.4, 3.4)])) | stroke(T([(10.6, 1.4), (12, 1)])) | stroke(T([(10.6, 3.2), (12.4, 4)])), S[3], f)
    p.put(stroke(T([(-9, 5), (-6.4, 6), (-4.6, 5.4)])) | stroke(T([(4.6, 5.4), (6.6, 6), (9, 5.2)])), S[2], f); p.put(brush(T([(-9, -2.2), (-6, -3.6), (-2.8, -2)]), .8, 1.8, 1), WHI[2], f); p.put(brush(T([(2.8, -2.2), (6, -3.6), (9, -2)]), 1, 1.8, .8), WHI[2], f)
    n = p.part(fill(T([(-1.6, 3), (-3.2, 6.4), (-2.2, 8.8), (.6, 9.4), (3, 8.4), (3.4, 6), (1.6, 3)])), S[1], S[3]); p.put(fill(T([(1.4, 3), (3.6, 6), (3, 9), (0, 9.8), (1.4, 7.4)])), S[2], n); p.put({dot(-1.2, 5.6), dot(-1.4, 6.6), dot(-.4, 5.6)}, S[0], n)
    # hmm-hm-hmm
    p.put(stroke(T([(-3.4, 8.8), (-5, 11.4), (-4, 13.6)])) | stroke(T([(3.6, 8.8), (5.2, 11), (4.6, 13)])), S[3], f)
    p.put(stroke(T([(-3, 11), (-1, 12.2), (1.4, 12.2), (3.6, 10.6)])), DRK, f); p.put(brush(T([(-1.6, 13.8), (.4, 14), (2.4, 13.4)]), 0, 1.4, 0), S[3], f)
    # the hat: a crown with a will of its own, then the brim
    crown = p.part(fill(T([(-13, -12), (-12, -21), (-6, -29), (2, -33), (10, -33.6), (17, -30), (20, -25), (15, -27), (11, -26), (12, -19), (13, -12)])), K[1], K[4])
    p.put(fill(T([(4, -33), (10, -33.6), (17, -30), (20, -25), (15, -27), (11, -26), (12, -19), (14, -12), (5, -12), (7, -20), (6, -27)])), K[2], crown); p.put(brush(T([(12, -14), (10.6, -20), (9.6, -26)]), 3, 2, 0), K[3], crown)
    p.put(brush(T([(-9, -15), (-7, -23), (0, -30)]), 1, 4, 0), K[0], crown); p.put(brush(T([(-2, -27), (3, -25.6), (9, -27)]), 0, 1.4, 0), K[3], crown); p.put(brush(T([(-6, -21), (0, -20), (4, -21.6)]), 0, 1.2, 0), K[2], crown)
    brim = p.part(fill(T([(-28, -10), (-23, -13.6), (-12, -16), (0, -16.8), (12, -16), (22, -13), (27, -8), (22, -5), (12, -3.4), (0, -2.8), (-12, -3.6), (-23, -6)])), K[2], K[4])
    p.put(fill(T([(-28, -10), (-23, -13.6), (-12, -16), (0, -16.8), (4, -16.6), (2, -13), (-12, -12), (-22, -9.6)])), K[1], brim); p.put(brush(T([(-24, -11.4), (-14, -14), (-4, -14.8)]), 0, 1.8, 0), K[0], brim)
    p.put(fill(T([(8, -17), (27, -12), (27, -6), (20, -4), (8, -3), (12, -9)])), K[3], brim); p.put(brush(T([(-25, -7.4), (-12, -4.8), (0, -4), (12, -4.6), (22, -6.4)]), 1, 1.6, 1), K[0 if 0 else 1], brim)
    # its band and buckle
    bd = p.part(fill(T([(-13, -17.4), (0, -19.4), (12.6, -17.4), (12.8, -13.4), (0, -15), (-13.2, -13.4)])), '6a4a24', K[4]); p.put(brush(T([(-12, -16.6), (-6, -17.8), (0, -18.2)]), 1.2, 1.2, 1), 'c98f38', bd)
    q = p.part(fill(T([(-4, -21, 1), (4, -21, 1), (4, -13, 1), (-4, -13, 1)])), 'd9d5cd', K[4]); p.put({(x, y) for x in (29, 30, 31) for y in (17, 18, 19, 20)}, '433416', q); p.put(fill(T([(2, -21, 1), (4, -21, 1), (4, -13, 1), (-3, -13, 1), (-3, -14.8, 1), (2, -14.8, 1)])), 'a5a09b', q)
    # the sparrow, a ball with a beak
    p.part(fill([(7, 16, 1), (1, 9.6, 1), (3.4, 8, 1), (10, 11, 1)]), '5c3a28', '2e1c20')
    bird = ['......nnnnn.....', '....nnnnggggg...', '...nnnnggggggg..', '..rnnnwwwwwwgb..', '.srrnnwkwwkwbyy.', '.rsrrnwwkkwwbyyy', 'srrsrrwwwwwbboo.', 'rsrrsrrewwbbb...', '.rsrrsrreebbe...', '.rrsrrsreeeeee..', '..rrsrrreeeeee..', '...srrreeeeee...', '....rreeeeee....']
    m = {(3 + i, 6 + j) for j, t in enumerate(bird) for i, ch in enumerate(t) if ch != '.'}; p.part(m, 'a8743c', '2e1c20')
    p.rows(3, 6, bird, {'n': '8a4a30', 'g': 'a5a09b', 'w': 'f4ead8', 'k': DRK, 'b': '3a2a30', 'y': 'e0a038', 'o': '9a5a28', 'r': 'a8743c', 's': '5c3a28', 'e': 'd9c2a0'})
    # the broom, stood on its head: the straw is her pillow
    br = p.part(fill([(45, 48), (42, 40), (40, 30), (39, 21, 1), (43, 23), (45, 17, 1), (48, 21), (51.6, 15.6, 1), (54, 21), (58, 17, 1), (58.6, 23), (62.4, 22, 1), (61, 33), (58, 42), (54, 48)]), Y[2], Y[4])
    for w in ([(47, 45), (45, 33), (43, 24)], [(49, 45), (48.6, 32), (48, 22)], [(51, 44), (52, 30), (52, 18)]): p.put(brush(w, 1, 2.4, .6), Y[1], br)
    for w in ([(48, 42), (47, 32), (46, 22)], [(50.6, 40), (51, 28), (51.4, 19)]): p.put(brush(w, 0, 1.3, 0), Y[0], br)
    for w in ([(54, 46), (57, 34), (59.6, 24)], [(52, 46), (54, 34), (55.4, 23)], [(56, 45), (60, 34), (61.6, 25)], [(46, 46), (42.6, 36), (41, 25)]): p.put(brush(w, 1.4, 1.8, .6), Y[3], br)
    for y in (43, 46): q = brush([(43.6, y - .6), (50, y + .6), (57, y - .6)], 1.6, 1.6, 1.6) & br; p.put(q, 'b8342e'); p.put({a for a in q if a[0] > 52}, '7c1f2c')
    st = p.part(fill([(47.6, 48, 1), (52.6, 48, 1), (52.6, 68, 1), (47.6, 68, 1)]), D[1], K[4]); p.put({(x, y) for x in (48,) for y in range(48, 64)}, D[0], st); p.put({(52, y) for y in range(48, 64)}, D[2], st)
    p.put({(x, y) for x in (40, 41, 42) for y in range(40, 48)} - set(p.px), K[4])
    # her arms round it: one hand on the straw, one on the stick
    for y, w in ((36.4, 3), (39.6, 3.2), (42.8, 3)):
        g = p.part(brush([(60.4, y + .4), (57.6, y), (55, y + .4)], w, w, w - .6), S[2], S[4]); p.put(brush([(58.6, y - .8), (56, y - .6)], .8, .8, .6), S[1], g)
    a = p.part(fill([(4, 58), (12, 52.6), (24, 53.4), (34, 55), (42, 53), (44, 58), (43, 66), (34, 68, 1), (3, 68, 1)]), K[1], K[4])
    p.put(fill([(8, 64), (20, 61), (32, 61.6), (44, 60), (43, 68, 1), (4, 68, 1)]), K[2], a); p.put(brush([(9, 57), (16, 54.6), (26, 55.8)], 1, 2.2, 0), K[0], a); p.put(brush([(24, 54), (27, 58), (26, 63)], 0, 1.6, 0), K[3], a); p.put(brush([(33, 56), (34, 60), (31, 65)], 0, 1.8, 0), K[3], a)
    cf = p.part(brush([(41.6, 53.4), (43, 58), (42, 64.4)], 3.4, 3.8, 3.4), K[0], K[4]); p.put(brush([(42.6, 58), (42.4, 64)], 2, 3, 2), K[1], cf)
    p.rows(44, 53, ['.eeeeeeee..', 'ebabbabbce.', 'ebbbbbbbcde', 'ebeeeeeecde', 'eabbbbbccde', 'ebeeeeeccde', 'ebbbbbcccde', '.eeeeeccde.', '.ebbcccde..', '..eeeeee...'], dict(zip('abcde', S)))
    return trim(p)

# ---------------------------------------------------------------- Ana: the dragon came over at breakfast
def ana():
    p = Pic(); S = PLN; T, o, dot = head(-14, (31, 27)); G = ramp('4f8f3a'); H = ['fff0ac', 'f4d26f', 'd8a845', 'a46f34', '6e3a30']; R = ['ef7a5a', 'c23a32', '7c1f2c', '3a1222']; C = ['fff0b8', 'f6d28a', 'dca050', 'a8652c', '6a3a24']
    # her tail of hair, which has already turned to run
    tail = p.part(fill([(20, 14), (14, 9), (8, 7.4), (1.6, 10, 1), (6, 12.6), (2, 17.6, 1), (7.6, 17.4), (4.6, 24.6, 1), (10, 22), (9.6, 29, 1), (15, 24.6), (20, 23)]), H[2], H[4])
    p.put(brush([(18, 14.6), (12, 10.6), (4, 10.2)], 2, 3.4, 0), H[1], tail); p.put(brush([(15, 11.6), (10, 9.6), (6, 9.4)], 0, 1.5, 0), H[0], tail)
    for w in ([(18, 18), (12, 15), (4, 17.2)], [(18, 20), (12, 19.4), (6, 23.6)], [(17, 22), (13, 23), (10.4, 28)]): p.put(brush(w, 1.6, 1.9, 0), H[3], tail)
    body = p.part(fill([(25, 48), (15, 51), (8, 57), (5.6, 68, 1), (61, 68, 1), (59, 58), (50, 51.4), (39, 48)]), G[2], G[4])
    p.put(brush([(20, 51), (12, 55), (8.6, 66)], 2, 5, 4), G[1], body); p.put(brush([(17, 51.6), (12, 55), (10, 60)], 0, 2, 0), G[0], body); p.put(fill([(43, 50), (53, 54), (62, 62), (62, 68, 1), (45, 68, 1)]), G[3], body)
    p.put(brush([(18, 66), (20, 60), (24, 57)], 2, 1.4, 0), G[3], body)
    neck = p.part(fill([(24, 36), (24, 48), (31, 55), (38.6, 49), (39, 36)]), S[2], G[4]); p.put(fill([(23, 36, 1), (41, 36, 1), (40, 44), (33, 45), (25, 40)]), S[3], neck); p.put(brush([(25, 44), (26, 48), (30, 52)], 1, 2, 0), S[1], neck); p.put(stroke([(35, 47), (33, 53)]), S[3], neck)
    co = p.part(brush([(23, 46), (24.6, 51), (31, 57), (37.6, 52), (40.4, 47)], 2, 2.6, 2), G[1], G[4]); p.put({q for q in co if q[0] > 32}, G[2], co)
    p.part(fill(T([(-8, 0), (-12.4, -1.4), (-14, 3), (-12, 7.4), (-8, 8)])), S[1], S[4]); p.put(fill(T([(-9.4, 1.6), (-12, 1.4), (-12, 4.6), (-9.6, 6)])), S[3])
    q = dot(-12, 9); er = {(q[0] + i, q[1] + j) for i in (0, 1) for j in (0, 1)}; p.part(er, H[2], H[4]); p.put({q}, H[0])
    f = skin(p, T, o, [(-9.6, -8), (-10.4, 0), (-9.2, 6), (-5.4, 11), (0, 14.8), (4.4, 15.6), (7.4, 13.4), (9.6, 9.6), (11.2, 5), (10.4, 0), (11.2, -4), (9.6, -10), (0, -14)], c=(1, 3), r=(15, 22), cuts=(.965, .4, -.4, -.9))
    p.put(brush(T([(-6.6, 7), (-4, 8.4), (-1.6, 8)]), 1.6, 3, 1.4), 'ee9a68', f); p.put({dot(-7, 5.6), dot(-4.8, 6.2), dot(-3, 5.4), dot(1, 5.4)}, S[2], f)
    # eyes all the way up: whatever that is, it's still going over
    E = {'k': DRK, 'w': WHT, 'h': 'ffffff', 'i': G[2], 'd': S[3]}
    p.rows(23, 24, ['...kkkkk..', '.kkwwhikk.', 'k.wwwiikwk', '..wwwwiww.', '..wwwwwww.', '...wwwww..', '....ddd...'], E)
    p.rows(35, 21, ['..kkkk', '.kwhik', '.wwiik', '.wwwiw', '.wwwww', '..www.', '...dd.'], E)
    p.put(brush(T([(4.4, -8.4), (7, -9.8), (9.6, -8.6)]), 1.4, 1.8, 1), H[3], f)
    # a nose that points at it too
    n = fill(T([(3.6, -1), (4, 3), (3.4, 6), (5, 7.8), (8, 7), (8.8, 4.8), (6.8, 2.6), (5.4, -1)])); p.put(n, S[1], f); p.put(brush(T([(3.4, 5.4), (4.8, 7.8), (8, 7.4)]), 1, 1.2, 1), S[3], f); p.put({dot(5, 6.8), dot(7.4, 6.4)}, S[4]); p.put({dot(6.4, 3.8), dot(6, 2.8), dot(7, 4.2)}, S[0], f)
    # toast first
    t = lambda pts: turn(pts, -12, (50, 38.6))
    b = p.part(fill(t([(-7, -3.6), (-7.8, -6), (-4.4, -8), (0, -7), (4.4, -8), (7.8, -6), (7, -3.6), (6.8, 6.8, 1), (-6.8, 6.8, 1)])), C[3], C[4]); m = fill(t([(-5.4, -3.4), (-6, -5.4), (-3.8, -6.4), (0, -5.6), (3.8, -6.4), (6, -5.4), (5.4, -3.4), (5.2, 5.2, 1), (-5.2, 5.2, 1)]))
    p.put(m, C[1], b); p.put(brush(t([(-3.6, -4), (0, -3.6), (3, -4.4)]), 1, 1.8, 1), C[0], b); p.put({(math.floor(x), math.floor(y)) for x, y in t([(-2, 1), (2, 3), (3.6, 0), (-3, 3.6), (0, -1)])}, C[2], m)
    bt = p.part(fill(t([(-1.4, -1.6, 1), (2.6, -2, 1), (3, 1.6, 1), (-1, 2, 1)])), 'fff7c8', C[2]); p.put(brush(t([(1, 2), (1.4, 4)]), 1.4, 1.4, .6), 'fff7c8', m)
    # her teeth in it
    p.put(stroke(T([(-1.6, 10.6), (2, 11.4), (6.4, 10), (9.4, 8.6)])), DRK); q = dot(4.6, 11.4); p.rows(q[0], q[1], ['wwwww', '.wkwk'], {'w': WHT, 'k': DRK}); p.put(stroke(T([(-2.4, 9.4), (-2.6, 11.4)])), S[3], f); p.put(brush(T([(2, 13.4), (4.4, 13.4)]), .6, 1.2, 0), S[2], f)
    # hair tied back in a hurry, a lock that got away
    fr = p.part(fill(T([(9.4, -9.4, 1), (9.6, -14), (4, -19), (-4, -20.4), (-12, -17), (-15.4, -9), (-14.6, -1), (-10.6, 1.6), (-9, -4), (-5.6, -9), (0, -11.4), (4.6, -11.6)])), H[1], H[4])
    p.put(fill(T([(5, -19), (10, -15), (10, -8), (4, -11), (6, -15)])), H[2], fr); p.put(brush(T([(3, -16.6), (-5, -17), (-11.6, -10)]), 1, 3.6, 0), H[0], fr)
    for w in ([(4, -13), (-4, -13), (-10, -7), (-13.4, -4)], [(-2, -19.4), (-10, -15.6), (-14, -7)], [(6, -16), (1, -16.4)]): p.put(brush(T(w), 0, 1.5, 0), H[2] if w[0][0] > 3 else H[3], fr)
    lk = p.part(brush(T([(7, -13), (1, -13.6), (-5, -10.6), (-9, -6.6)]), 2.4, 2.4, .8), H[1], H[4]); p.put(brush(T([(5, -13.6), (0, -13.8), (-4, -11.8)]), .6, .9, 0), H[0], lk)
    p.put(brush(T([(-7.8, -3.8), (-4.4, -7), (.4, -7)]), 1, 2.2, 1.4), H[3], f)
    for w in ([(16.6, 20), (13, 23), (11, 27.6), (7.6, 29)], [(17.6, 21), (16.4, 25.6), (14, 30.4)]): q = p.part(brush(w, 1.2, 2, 1.2), G[1], G[4])
    kn = p.part(oval(17.4, 18.6, 2, 2.8), G[1], G[4]); p.put({(16, 17)}, G[0], kn); p.put({(18, 20), (17, 20)}, G[3], kn)
    # the leash, her fist, and at the end of it nobody
    sl = p.part(fill([(50, 68, 1), (50, 59), (55, 55), (61, 57), (62, 68, 1)]), G[3], G[4]); p.put(brush([(52, 66), (53, 60), (56, 57)], 1, 2, 0), G[2], sl)
    ls = p.part(brush([(50, 52.6), (46.6, 53.6), (44, 55)], 2.4, 2.4, 2.4), R[1], R[3])
    c = oval(37.6, 56.6, 8, 3.8) - oval(37.6, 56, 5.8, 1.9); c = p.part(c, R[1], R[3]); p.put({q for q in c if q[1] < 55}, R[2], c); p.put({q for q in c if q[0] < 34 and q[1] > 56}, R[0], c)
    tg = p.part(oval(36.6, 61.8, 2.6, 2.4), H[1], R[3]); p.put({(35, 61), (36, 60)}, H[0], tg); p.put({(37, 63), (38, 62), (38, 61)}, H[3], tg)
    p.rows(47, 46, FIST, dict(zip('abcde', S)))
    return trim(p)

# ---------------------------------------------------------------- Merchant Odo: the widest grin in the Reach
def odo():
    p = Pic(); S = PLN; T, o, dot = head(5, (27, 24)); G = ramp('7d7a35'); H = GRY; A = ['ffe99a', 'e9b63c', 'a8701f', '5f3a20']; K = ['59555c', '3d3a40', '2a2730']
    body = p.part(fill([(16, 42), (7, 45), (1.4, 53), (1, 68, 1), (63, 68, 1), (62, 55), (54, 46), (42, 42)]), G[2], G[4])
    p.put(brush([(14, 45), (6, 50), (3.6, 62)], 2, 5, 4), G[1], body); p.put(brush([(11, 46), (6, 50), (4.6, 56)], 0, 2, 0), G[0], body); p.put(fill([(48, 45), (56, 49), (62, 57), (63, 68, 1), (50, 68, 1)]), G[3], body)
    # a waistcoat that has eaten well, a collar
    vs = p.part(fill([(17, 47), (28, 52), (40, 46), (44, 56), (44, 68, 1), (14, 68, 1), (14, 56)]), K[0], G[4]); p.put(fill([(30, 52), (40, 47), (44, 56), (44, 68, 1), (32, 68, 1)]), K[1], vs)
    for a, c in (([(14, 44), (11, 52), (13, 60), (14, 68)], 1), ([(43, 44), (46, 52), (45, 60), (45, 68)], 2)): q = p.part(brush(a, 4, 5.4, 4.4), G[c], G[4]); p.put(brush([(x - 1, y) for x, y in a], 1, 1.6, 0), G[c - 1], q)
    back = p.part(fill(T([(0, -18), (-11, -17), (-16, -10), (-18, -3), (-17, 3), (-14, 6), (14, 6), (17, 3), (18, -3), (16, -10), (11, -17)])), H[2], H[4])
    for s in (-1, 1): ear(p, T, s, S, 1, 3)
    f = skin(p, T, o, [(-10, -9), (-11.6, -2), (-14, 5), (-15.8, 11), (-13, 17.6), (-5.6, 21), (5.6, 21), (13, 17.6), (15.8, 11), (14, 5), (11.6, -2), (10, -9), (0, -14)], c=(-1, 3), r=(18, 23), cuts=(.965, .5, -.14, -.66))
    p.put(brush(T([(-6, 19), (0, 20.4), (7, 18.6)]), 0, 1.6, 0), S[3], f)
    # cheeks the grin has pushed up
    for s in (-1, 1): p.put(brush(T([(s * 13, 7), (s * 10.4, 5), (s * 6.4, 6.6)]), 3, 3.6, 1), 'e0805a' if s < 0 else S[2], f)
    p.put(brush(T([(-12, 4.6), (-10, 3.8), (-8, 4.4)]), .6, 1.4, 0), S[0], f)
    # eyes: he has seen your purse, and he likes the rest of you too
    E = {'k': DRK, 'w': WHT, 'h': 'ffffff', 'i': '6a4a2a', 'd': S[3], 'l': S[1], 'c': S[2]}
    p.rows(17, 21, ['..kkkkkk.', '.kwwhikwk', 'k.wwikkw.', '..dddddd.'], E); p.rows(30, 22, ['.kkkkkk..', 'kwwhikwk.', '.wwikkw.k', '.dddddd..'], E)
    p.put(stroke(T([(-11.4, 2.4), (-13, 1.4)])) | stroke(T([(11.4, 2.4), (13, 1.6)])), S[3], f)
    p.put(brush(T([(-10, -4.4), (-6, -7.4), (-1.8, -5.4)]), 1, 2.6, 1.6), H[3], f); p.put(brush(T([(2, -4.8), (6, -6.4), (10, -3.8)]), 1.6, 2.6, 1), H[3], f)
    # the widest grin in the Reach
    g = p.part(fill(T([(-13, 6.6, 1), (-6, 9.6), (0, 10.2), (6, 9.4), (13, 6, 1), (11, 12.4), (6, 16.2), (0, 17), (-6, 16.4), (-11, 13)])), WHT, DRK)
    p.put(fill(T([(2, 9), (13, 6, 1), (11, 12.6), (5, 16.8), (0, 17.4), (5, 14)])), 'dccdb4', g); 
    for x in (-9.4, -5.6, -1.6, 2.4, 6.4, 10): p.put(stroke(T([(x, 8), (x * .92, 17)])), 'c9b49e', g)
    q = dot(3, 10.8); p.put({(q[0] + i, q[1] + j) for i in (0, 1, 2) for j in (0, 1, 2)} & g, A[1]); p.put({q}, A[0])
    p.put(stroke(T([(-14.4, 4.6), (-13.8, 6.6)])) | stroke(T([(14.2, 4), (14, 6)])), S[4], f)
    # a waxed moustache, and a round nose
    for s in (-1, 1): p.put(brush(T([(s * 1.4, 8.8), (s * 5, 8.6), (s * 8.4, 6.8), (s * 9.4, 4.6)]), 2, 1.8, .9), H[3 if s < 0 else 4], f)
    n = p.part(fill(T([(-1.6, 0), (-3.8, 4.4), (-4, 6.8), (-2, 8.6), (2, 8.6), (4.2, 6.8), (3.8, 4.4), (1.6, 0)])), S[1], S[3]); p.put(fill(T([(1.4, 0), (4.2, 5), (4, 8), (0, 9), (2, 6)])), S[2], n); p.put(fill(T([(-2.6, 6.6), (0, 5.6), (2.8, 6.6), (1.6, 8.4), (-1.6, 8.4)])), 'e0805a', n); p.put({dot(-1.6, 4.4), dot(-1.8, 5.4), dot(-.8, 4.6)}, S[0], n)
    # combed, oiled, and still winning at the sides
    h = p.part(fill(T([(-11.6, 1, 1), (-17, -2), (-17, -9), (-12, -16), (-4, -19.6), (3, -19.4), (11, -17), (16.6, -10), (16.6, -3), (11.6, 1, 1), (11.2, -7), (6, -12), (-1, -13.4, 1), (-7, -11), (-11, -6)])), H[1], H[4])
    p.put(fill(T([(2, -20), (11, -17), (17, -10), (17, -2), (11.6, 1, 1), (11.2, -7), (6, -12), (1, -13)])), H[2], h); p.put(brush(T([(-14.6, -5), (-11.6, -12), (-5, -16.6)]), 1, 4, 1), H[0], h)
    for w in ([(-1, -13.4), (-1.4, -16), (-1, -19.4)], [(-3, -13.6), (-9, -13), (-13.4, -7), (-14, -1)], [(1, -13.6), (8, -13), (13, -7), (13.6, -1)], [(2, -16), (9, -15.6), (14.4, -9)]): p.put(brush(T(w), 1, 1.4, 0), H[3], h)
    # eleven lucky charms, not one of them working
    c = [(math.floor(x), math.floor(y)) for x, y in curve([(14, 46), (18, 53), (28, 57.4), (38, 53), (43, 45)], False, 6)]
    p.put(stroke([(14, 46), (18, 53), (28, 57.4), (38, 53), (43, 45)]), A[2])
    gl = {'y': A[1], 'l': A[0], 'o': A[2], 'k': A[3], 'g': '5aa84a', 'n': '2c6a3a', 'w': WHT, 's': 'c9b49e', 'r': 'd8463a', 'm': '8a2430', 'b': '4a86d8', 'v': '26397e', 't': S[2], 'u': S[3], 'f': WHT}
    for x, y, a in ((11, 46, ['.yy.', 'ylyo', 'yyyo', '.oo.']), (13, 51, ['gg.', 'ggn', '.n.']), (16, 53, ['.www', '.wws', '.ws.', '.s..']), (20, 55, ['.rr.', 'rfrm', 'rrrm', '.mm.']), (24, 57, ['.oo.', '.yy.', 'ylyo', 'yyyo', '.oo.']), (28, 57, ['.bbb.', 'bfffb', 'bfvfb', 'bfffv', '.bvv.']), (33, 55, ['.gg.', 'ggnn', 'tttu', 'ttuu', '.uu.']), (37, 53, ['.y.', 'ylo', '.o.', '.yo', '.o.']), (40, 49, ['tt.', 'ttu', 'ttu', '.uu']), (42, 45, ['.r.', 'rrm', '.m.'])):
        m = {(x + i, y + j) for j, r in enumerate(a) for i, ch in enumerate(r) if ch != '.'}; p.put(near(m) & set(p.px), K[2]); p.rows(x, y, a, gl)
    # and one held out to you
    sl = p.part(fill([(48, 68, 1), (49, 58), (54, 55), (61, 56), (62, 68, 1)]), G[2], G[4]); p.put(fill([(56, 56), (62, 56), (62, 68, 1), (56, 68, 1)]), G[3], sl); p.put(brush([(49, 59), (55, 57), (61, 58)], 2, 2.4, 2), G[1], sl)
    U = {'o': A[3], 'y': A[1], 'l': A[0], 'k': A[2], 'n': K[2]}
    p.rows(47, 31, ['....ooooo.....', '..oolllyyoo...', '.ollyynyyyyo..', '.olyyookyyyko.', 'olnyo...oynyo.', 'olyo.....oyyko', 'olyo.....oyyko', 'olno......onko', 'olyo......oyko', 'olyo......oyko', 'olnyo....onyko', '.olyo....oyyko', '.olyyo..oyyko.', '.ooooo..ooooo.'], U)
    h = p.part(fill([(51.6, 52), (54, 48), (58, 46.6), (61.4, 48), (61.6, 55), (58, 59), (54, 59), (51.6, 56)]), S[1], S[4]); p.put(fill([(58, 47), (62, 49), (61.6, 56), (58, 59.6), (56, 59), (59, 53)]), S[2], h)
    for y in (49.6, 52.6, 55.6): g = p.part(brush([(58, y), (54.6, y), (52, y + .6)], 3.4, 3.6, 3.2), S[1], S[4]); p.put(brush([(55.6, y - 1), (52.4, y - .4)], .8, 1.2, .8), S[0], g)
    th = p.part(brush([(60, 51), (60, 47), (57.4, 43.6)], 4.4, 4.2, 3.6), S[1], S[4]); p.put(brush([(59.4, 47.6), (58.6, 45), (57, 43)], 0, 1.6, 1), S[0], th); p.put(brush([(61.4, 50.6), (61.4, 47)], 1.2, 1, 0), S[2], th)
    return trim(p)

# ---------------------------------------------------------------- Alchemist Vex: it was only the one eyebrow
def alchemist():
    p = Pic(); S = PLN; T, o, dot = head(-8, (27, 34)); V = ['7fe0bd', '22a98a', '0f7a68', '0a4f4c', '08303a']; H = ['b48cac', '80587a', '583a58', '3c2742', '281a2e']; Q = ['ffc0dc', 'f2689e', 'c83478', '7c1f58']; M = ['fff4fa', 'ecd0e8', 'c79cce', '8f66a4']; E1 = ['ffb04a', 'e0602a']
    # the great hat, pushed back; it was near something when it happened
    crown = p.part(fill([(12, 17), (13, 10), (10.6, 6.6), (6.4, 7.6), (3.4, 12, 1), (3, 6.6), (6.6, 2.6), (13, 1.4), (21, 2.4), (28, 5), (35, 11), (38, 16)]), V[2], V[4])
    p.put(fill([(22, 2), (28, 5), (35, 11), (38, 17), (26, 17), (27, 10)]), V[3], crown); p.put(brush([(16, 12), (17, 7), (12, 4), (6, 6)], 4, 2.6, .8), V[1], crown); p.put(brush([(14, 4), (18, 4.6)], .6, 1.4, 0), V[0], crown); p.put(brush([(13, 9), (18, 8.6), (22, 10)], 0, 1.3, 0), V[4], crown)
    bd = p.part(fill([(12, 13.4), (24, 9.6), (36.6, 11), (38, 15.4), (24, 14.4), (12, 18)]), '7a4a20', V[4]); p.put(brush([(14, 14), (22, 11.4), (28, 11.4)], 1, 1.4, 1), 'c98f38', bd)
    brim = p.part(fill([(1.4, 27), (3, 21), (10, 16.6), (20, 14), (31, 12.8), (41, 13), (47.6, 14, 1), (45, 16.4, 1), (47, 18.6, 1), (43.6, 20, 1), (44.6, 23, 1), (41, 23.4, 1), (41, 27, 1), (30, 29), (14, 31), (5, 31)]), V[3], V[4])
    p.put(brush([(2.4, 26), (6, 20.4), (16, 16.4), (28, 14.4), (42, 14)], 2, 2.6, 1.6), V[1], brim); p.put(brush([(5, 22), (10, 18.6), (18, 16)], 0, 1.4, 0), V[0], brim); p.put(brush([(4, 29), (8, 24), (18, 20), (32, 18), (42, 19)], 0, 1.4, 0), V[2], brim)
    p.put({(x, y) for x, y in brim if x > 38 and any((x + a, y + b) not in p.px for a, b in ((1, 0), (2, 0), (1, 1), (0, 1)))}, '1c1420'); p.put({(43, 17), (44, 18), (42, 21), (41, 22), (39, 25), (44, 15)}, E1[1], brim); p.put({(42, 18), (40, 22)}, E1[0], brim)
    q = p.part(fill([(20.4, 8.4, 1), (27, 7.4, 1), (28, 14, 1), (21.4, 15, 1)]), 'd9d5cd', V[4]); p.put({(27, y) for y in range(8, 15)} | {(x, 14) for x in range(22, 28)}, 'a5a09b', q); p.put({(x, y) for x in (23, 24, 25) for y in (10, 11, 12)}, '433416', q)
    body = p.part(fill([(18, 50), (10, 52), (4, 58), (2, 68, 1), (60, 68, 1), (56, 59), (47, 52), (38, 50)]), V[2], V[4]); p.put(brush([(15, 53), (8, 57), (5, 67)], 2, 5, 4), V[1], body); p.put(brush([(12, 54), (8, 57), (6.6, 61)], 0, 1.6, 0), V[0], body); p.put(fill([(38, 52), (50, 56), (60, 64), (60, 68, 1), (38, 68, 1)]), V[3], body)
    neck = p.part(fill([(22, 46), (21, 54), (27, 61), (33.6, 55), (34, 46)]), S[3], V[4]); p.put(fill([(22, 44, 1), (34, 44, 1), (34, 52), (28, 54), (22, 50)]), S[4], neck); p.put(brush([(22.6, 52), (24.6, 56), (27, 58)], 1, 1.6, 0), S[2], neck)
    # hair that has been told the same thing the brow was
    hair = p.part(fill(T([(-8, -11), (-14, -9), (-20, -8, 1), (-17, -4), (-23, -1, 1), (-17.6, 1), (-22, 6, 1), (-16.4, 6), (-19, 12, 1), (-13, 10), (-13, 15.6, 1), (-8, 11), (8, 11), (12.4, 15, 1), (12.6, 9.6), (17.6, 11, 1), (15.4, 5.4), (20, 4.6, 1), (16, 0), (20, -4, 1), (15, -5), (13, -10)])), H[2], H[4])
    for w in ([(-10, -7), (-15, -5), (-21, -1.6)], [(-10, 0), (-15, 3), (-20, 5.4)], [(-10, -9), (-14, -7.6), (-18, -7.4)]): p.put(brush(T(w), 1.6, 2.4, 0), H[1], hair)
    for w in ([(-11, -3), (-16, -2), (-18, -2.4)], [(-10, 4), (-14, 8), (-17.4, 10.6)], [(-10, 8), (-12, 12), (-12.6, 14.4)], [(12, 1), (15, 3), (18, 4.4)], [(11, 6), (14, 8.4), (16, 10)], [(12, -5), (16, -3.4), (19, -3.6)]): p.put(brush(T(w), 1.4, 1.8, 0), H[3], hair)
    for w in ([(-10, 2), (-16, 1.4), (-20, 2)], [(-11, 5), (-12.4, 9)]): p.put(brush(T(w), .8, 1.1, .4), H[0], hair)
    f = skin(p, T, o, [(-9.6, -10), (-10.8, -2), (-11.2, 3), (-8.4, 9), (-4, 15), (0, 19.4), (3.4, 16.6), (7.6, 10), (11, 4), (11, -2), (9.6, -10), (0, -12.4)], cuts=(.965, .5, -.14, -.66))
    p.put(fill(T([(-11, -11, 1), (11, -11, 1), (11, -8), (0, -9.4), (-11, -8)])), S[3], f)
    # one brow for two
    b = p.part(brush(T([(-9.6, -3), (-6, -6.6), (-1.2, -4.8)]), 2.2, 3.4, 1.8), H[1], S[4]); p.put(brush(T([(-8.6, -4.2), (-6, -7.2), (-3, -6.2)]), 0, 1.5, 0), H[0], b)
    c = brush(T([(2.4, -4.6), (6, -6), (9.8, -4)]), 1.6, 2.8, 1.4); p.put(c, 'ec8f74', f); p.put({dot(3.6, -5), dot(6, -6.4), dot(8, -4.8)}, '6d3530', f); p.put({dot(5, -4.6), dot(9.4, -3.4), dot(1.6, -4)}, 'c9705a', f)
    # and both eyes on the flask
    E = {'k': DRK, 'w': WHT, 'h': 'ffffff', 'i': '3a8a5a', 'd': S[3], 'c': S[2]}
    p.rows(16, 34, ['...kkkk..', '.kkwwwwkk', 'k.wwwhik.', '..wwwikw.', '..wwwwww.', '...dddd..'], E); p.rows(30, 32, ['..kkkk..', '.kwwwwkk', '..wwhikw', '..wwikw.', '..wwwww.', '...ddd..'], E)
    p.put(stroke(T([(-10.4, 5.6), (-8, 7.6)])) | stroke(T([(10.6, 3.6), (9, 6)])), S[3], f)
    # a long nose, first to know about any smell
    n = p.part(fill(T([(-1.4, 0), (-2.4, 4.4), (-3.4, 7.4), (-1.6, 9.4), (1, 9.8), (3.4, 12.6, 1), (4.2, 8.6), (3, 4.4), (1.6, 0)])), S[1], S[3]); p.put(fill(T([(1.2, 0), (3, 4.4), (4.4, 8.6), (3.4, 12.6, 1), (1, 10), (1.8, 6)])), S[2], n); p.put(brush(T([(-.4, 1), (-1, 5), (-1.6, 7.6)]), .8, 1.4, 1.6), S[0], n); p.put({dot(-1.6, 9)}, S[4]); p.put({dot(3, 10.6), dot(2.8, 11.6)}, 'e0805a')
    # delighted
    p.rows(*dot(-7, 9.4), ['k...........k', '.k........kk.', '.kwwwwwwwwwk.', '..kwwwwwwwk..', '...krrrrkk...', '....kkkk.....'], {'k': DRK, 'w': WHT, 'r': 'a83a48'})
    p.put(stroke(T([(-8.6, 6.8), (-9, 8.6)])), S[3], f); p.put(brush(T([(-1.4, 17), (.6, 17.4)]), 0, 1.6, 0), S[1], f)
    p.put(brush(T([(-9, 8), (-7.6, 10)]), 1, 1.8, 0), 'a8705a', f)
    # what's left of the recipe
    sm = [(52.4, 27, 2.6), (54.6, 23, 3.6), (52, 18.4, 4), (56, 14, 4.6), (52.6, 9, 4), (56.4, 5.6, 3.4)]
    for x, y, r in sm: q = p.part(oval(x, y, r, r * .92), M[1], M[3]); p.put(q - oval(x - 1, y - 1.2, r, r), M[2], q); p.put(oval(x - r * .34, y - r * .4, r * .45, r * .36), M[0], q)
    fl = p.part(oval(51.6, 44, 8.6, 8.4), 'd6ece6', V[4]); lq = {q for q in fl if q[1] > 41}; p.put(lq, Q[1]); p.put(lq - oval(49.6, 42.4, 8.4, 8), Q[2]); p.put({(x, 41) for x in range(43, 61)} & fl, Q[0]); p.put({(47, 45), (50, 48), (54, 44), (55, 47), (51, 44)}, Q[0], lq); p.put(stroke([(45, 43), (45, 46), (47, 49)]), 'fff4fa', fl); p.put(stroke([(46, 39), (48, 37.4)]), 'ffffff', fl)
    nk = p.part(fill([(49.4, 29, 1), (53.8, 29, 1), (53.8, 37, 1), (49.4, 37, 1)]), 'd6ece6', V[4]); p.put({(50, y) for y in range(29, 37)}, 'ffffff', nk); p.put({(53, y) for y in range(29, 37)}, '9cc4c0', nk); lp = p.part(fill([(48, 28, 1), (55.2, 28, 1), (55.2, 30, 1), (48, 30, 1)]), 'd6ece6', V[4]); p.put({(48, 28), (49, 28), (50, 28)}, 'ffffff', lp)
    # her hand under it
    sl = p.part(fill([(47, 68, 1), (48, 60), (54, 57), (60, 58), (62, 68, 1)]), V[2], V[4]); p.put(brush([(48.6, 61), (54, 59), (60, 60)], 2, 2.6, 2), V[1], sl); p.put(fill([(56, 60), (62, 60), (62, 68, 1), (55, 68, 1)]), V[3], sl)
    h = p.part(fill([(46, 53), (50, 55), (57, 54.6), (60, 51.6), (61, 55), (58, 59), (51, 60), (47, 57)]), S[2], S[4]); p.put(brush([(47, 54), (51, 57), (56, 57)], 1, 2, 0), S[1], h)
    for a, b2, c2 in (((48, 55.6), (45.6, 51.6), (45.2, 48)), ((51.4, 56.4), (49, 52.6), (48.4, 49.4)), ((59, 55), (61, 50.6), (59.8, 46.6))): g = p.part(brush([a, b2, c2], 3.4, 3.2, 2.6), S[1], S[4]); p.put(brush([(b2[0] - .4, b2[1] + 1), (c2[0] - .2, c2[1])], .8, 1.2, .8), S[0], g)
    return trim(p)

# ---------------------------------------------------------------- Innkeeper Sela: you will eat it
def sela():
    p = Pic(); S = PLN; T, o, dot = head(6, (26, 29)); H = ['ffc890', 'ec8c4a', 'c4602a', '8e3a20', '5a2024']; W = WHI; O = ['e2b27a', 'b87a44', '8a5230', '5c3226', '3a1e22']; Z = ['f4b04a', 'c4702c', '8e4424', 'e8682c', '8cb04a']
    body = p.part(fill([(16, 46), (7, 49), (2, 56), (1, 68, 1), (62, 68, 1), (61, 57), (53, 49), (38, 46)]), W[1], W[4]); p.put(brush([(14, 49), (6, 54), (4, 66)], 2, 5, 4), W[0], body); p.put(fill([(40, 48), (54, 51), (61, 60), (62, 68, 1), (24, 68, 1), (22, 58)]), W[2], body); p.put(fill([(50, 50), (62, 56), (62, 68, 1), (54, 68, 1)]), W[3], body)
    p.put(brush([(10, 66), (11, 60), (15, 55)], 2, 1.6, 0), W[2], body)
    # the ladle, where another would keep a pencil
    ld = p.part(brush([(44, 34), (47, 24), (49, 12)], 2.6, 2.4, 2.4), 'a5a09b', '2b2630'); p.put(brush([(43.6, 33), (46.4, 24), (48.4, 13)], .8, .8, .8), 'd9d5cd', ld)
    cp = p.part(fill([(43, 6), (47, 4), (56, 5), (59.6, 8), (58, 14), (53, 17), (47, 15), (43.4, 10)]), '75716f', '2b2630'); p.put(oval(51.4, 7.6, 7.4, 3), '4c484c', cp); p.put(brush([(45, 11), (49, 14), (54, 15)], 1, 2.4, 1), 'a5a09b', cp); p.put(brush([(45.6, 11), (48, 13)], .6, 1.2, 0), 'd9d5cd', cp); p.put({q for q in near(oval(51.4, 7.6, 7.4, 3)) if q[1] > 7}, 'd9d5cd', cp)
    # hair up, more or less
    bun = p.part(fill(T([(-10, -17), (-11, -23), (-6, -27.4), (1, -28), (8, -26), (11, -21), (9, -16)])), H[2], H[4])
    p.put(brush(T([(-8, -19), (-6, -24), (1, -26)]), 1, 4, 1), H[1], bun); p.put(brush(T([(-6, -23), (-2, -25.4), (2, -26)]), 0, 1.6, 0), H[0], bun)
    for w in ([(-4, -17), (-2, -21), (4, -24), (9, -21)], [(1, -17), (4, -20), (8, -18)], [(-9, -19), (-8, -22)]): p.put(brush(T(w), .8, 1.5, 0), H[3], bun)
    back = p.part(fill(T([(0, -19), (-12, -16), (-17, -7), (-18, 3), (-15.4, 9), (-18, 14, 1), (-13, 13), (13, 13), (17, 15, 1), (16, 9), (18, 3), (17, -7), (12, -16)])), H[2], H[4])
    p.part(fill(T([(-10, 12), (-9.6, 19), (0, 23), (10, 19), (10, 12)])), S[3], W[4]); p.put(brush(T([(-8, 17.6), (-3, 21), (2, 21.4)]), 1, 2, 0), S[2])
    for s in (-1, 1): ear(p, T, s, S, .95, 2)
    f = skin(p, T, o, [(-11, -9), (-12.8, 0), (-13.4, 6), (-11, 13), (-5.6, 17.4), (0, 18.4), (5.6, 17.4), (11, 13), (13.4, 6), (12.8, 0), (11, -9), (0, -13)], r=(16, 21), cuts=(.965, .48, -.18, -.72))
    p.put(brush(T([(-11, 5.6), (-8, 6.6), (-4.6, 6)]), 2, 3.6, 1), 'ee9562', f); p.put(brush(T([(5.6, 6.4), (8.6, 7), (11.4, 6)]), 1, 3, 1), 'cd6f42', f)
    for x, y in ((-9, 4.6), (-7, 7.4), (-5, 5), (-3.4, 6.8), (5, 5.4), (7.4, 4.8), (9, 7)): p.put({dot(x, y)}, S[2] if x < 0 else S[3], f)
    # you will eat it
    E = {'k': DRK, 'w': WHT, 'h': 'ffffff', 'i': '4f8f3a', 'd': S[3], 'c': S[2], 'l': S[1]}
    p.rows(15, 27, ['..kkkkkk..', 'kkwwhikwkk', '..wwiikw..', '..wwiiww..', '...dddd...'], E); p.rows(29, 28, ['.kkkkkk..', 'kwwhikwkk', '.wwiikw..', '.wwiiww..', '..dddd...'], E)
    p.put(brush(T([(-10.4, -3.6), (-6.4, -5.2), (-2, -3)]), 1, 2.4, 1.8), H[3], f); p.put(brush(T([(2, -4.6), (6, -8.4), (10.4, -6)]), 1.8, 2.6, 1), H[3], f); p.put(stroke(T([(3.4, -9.6), (6, -10.8), (8.6, -10)])), S[2], f)
    n = p.part(fill(T([(-1.4, 2), (-2.4, 5), (-3.4, 7.2), (-1.4, 9), (1.6, 9), (3.6, 7.2), (2.6, 5), (1.4, 2)])), S[1], S[3]); p.put(fill(T([(1.2, 2), (3, 5), (3.8, 7.4), (1.6, 9.4), (-1, 9.4), (1.4, 7)])), S[2], n); p.put({dot(-1.4, 5.8), dot(-1.6, 6.8), dot(-.6, 6)}, S[0], n)
    p.put(stroke(T([(-7.4, 10), (-5, 12.6), (-1, 13.6), (3, 13.2), (6.6, 11), (7.8, 9)])), DRK, f); p.put(brush(T([(-3, 14.8), (0, 15.4), (3.4, 14.8)]), .6, 1.8, .6), 'c4624a', f); p.put(stroke(T([(-8.6, 8.8), (-8.4, 10.6)])) | stroke(T([(8.6, 7.6), (9, 9.4)])), S[3], f)
    p.put(brush(T([(-3, 17), (0, 17.4), (3, 17)]), 0, 1.2, 0), S[1], f)
    # the front, parted, one curl out
    k = p.part(fill(T([(-13, 1, 1), (-16, -4), (-14.6, -12), (-8, -18), (0, -19.4), (8, -18), (14.6, -12), (16, -4), (13, 1, 1), (11.6, -5), (8, -10.4), (2, -12.6), (-3.6, -14.6, 1), (-6, -10.6), (-10.6, -6)])), H[1], H[4])
    p.put(fill(T([(-1, -19), (8, -18), (15, -12), (16, -4), (13, 1, 1), (11.6, -5), (8, -10.4), (2, -12.6), (-3.6, -14.6)])), H[2], k); p.put(brush(T([(-13.4, -4), (-11, -11), (-5.6, -16)]), 1, 3.4, .6), H[0], k)
    for w in ([(-4, -14.6), (-3, -17), (-1, -19)], [(-7, -12), (-11, -9), (-13, -3)], [(0, -14), (7, -12.6), (12.4, -6), (13.6, -1)], [(1, -17), (9, -15), (14, -8)]): p.put(brush(T(w), .8, 1.4, 0), H[3], k)
    cu = p.part(brush(T([(-4, -14), (-7, -10.6), (-5.4, -8), (-3.4, -9.6)]), 2, 1.8, .8), H[1], H[4])
    # the bowl, the size of the question
    bw = p.part(fill([(26, 51), (28, 58), (33, 68, 1), (54, 68, 1), (59, 58), (61, 51)]), O[2], O[4]); p.put(brush([(29, 55), (33, 63), (36, 68)], 1, 3, 3), O[1], bw); p.put(fill([(50, 54), (61, 52), (59, 60), (54, 68, 1), (47, 68, 1)]), O[3], bw); p.put(brush([(30, 59.6), (43, 62), (57, 59.6)], .6, 1.4, .6), O[3], bw)
    rm = p.part(oval(43.4, 50.4, 18, 5.6), O[1], O[4]); p.put({q for q in rm if q[0] < 36}, O[0], rm); p.put({q for q in rm if q[0] > 54}, O[2], rm)
    st = p.part(oval(43.4, 50.2, 15.4, 3.8), Z[1], O[4]); p.put(st - oval(43.4, 51.2, 15, 3.6), Z[2], st); p.put(brush([(31, 51.6), (36, 53), (44, 53.4)], .6, 1.4, 0), Z[0], st)
    for x, y, a in ((33, 49, ['.oo.', 'oooq', '.qq.']), (39, 48, ['.gg', 'ggG', '.G.']), (45, 49, ['.tt..', 'ttttu', '.uuu.']), (50, 48, ['.oo.', 'oooq', '.qq.']), (42, 52, ['oo.', 'oqq']), (54, 51, ['gg', 'GG'])): p.rows(x, y, a, {'o': 'f79a3c', 'q': 'b84e20', 'g': 'a4c85a', 'G': '4f8034', 't': 'f0d09a', 'u': 'b08050'})
    # both hands on it: there's no way round
    ar = p.part(brush([(6, 70), (13, 63), (24, 58)], 9.6, 9, 7), S[1], S[4]); p.put(brush([(6, 65), (13, 60), (22, 55.6)], 1, 2, .6), S[0], ar); p.put(brush([(12, 68), (18, 63.6), (26, 60.6)], 2, 2.4, 1.4), S[2], ar)
    cf = p.part(brush([(4.6, 58), (9, 62), (12.6, 68)], 4, 4.6, 4.6), W[1], W[4]); p.put(brush([(5, 57.6), (8.6, 60.6)], 1, 1.8, 0), W[0], cf)
    for y in (57.4, 60.4, 63.2): g = p.part(brush([(26, y - .6), (30, y), (34, y - .2)], 3, 3.2, 2.8), S[1], S[4]); p.put(brush([(28, y - 1), (32, y - .8)], .8, .9, .6), S[0], g)
    th = p.part(brush([(23.6, 57), (25, 52.6), (29.6, 50.6)], 5, 4.4, 3.4), S[1], S[4]); p.put(brush([(24, 54), (26.6, 51.4), (29.6, 49.8)], .6, 1.6, .8), S[0], th)
    for y in (54.4, 57.4): g = p.part(brush([(62, y - .4), (59.6, y), (57.4, y + .4)], 3, 3, 2.6), S[2], S[4])
    for w in ([(54, 45), (57.4, 40), (53, 34.6), (56.4, 28.6), (54.4, 23)],): v = p.part(brush(w, 2.2, 4.4, 1), W[1], W[3]); p.put(brush([(x - .8, y) for x, y in w], .6, 1.6, .4), W[0], v)
    return trim(p)

# ---------------------------------------------------------------- Mayor Aldric: worried to death, and proud
def mayor():
    p = Pic(); S = PLN; T, o, dot = head(-4, (32, 29)); Q = ['9af0d8', '2fc0a4', '12847a', '0d4f58']; L = ['e08a5a', 'b04a34', '84302c', '561e28', '34141f']; K = ['f4f1e8', 'c9c5bf', '94908f', '615d62', '332e3a']; W = WHI; H = ['c9a27c', '94694c', '64422f', '3c2624']; A = ['ffe99a', 'e0a83a', '96621f']
    # shoulders up to the ears; they came down once, in spring
    body = p.part(fill([(20, 42), (11, 42), (5, 46), (2, 54), (1.4, 68, 1), (62, 68, 1), (61, 54), (57, 46), (51, 42), (44, 42)]), STL[2], STL[4])
    p.put(brush([(15, 45), (7, 50), (4.6, 62)], 2, 5, 4), STL[1], body); p.put(brush([(12, 45), (7, 48.6), (5, 55)], 0, 2, 0), STL[0], body); p.put(fill([(50, 43), (58, 47), (62, 56), (62, 68, 1), (52, 68, 1)]), STL[3], body)
    # the plume, and the pen he has been looking for
    pl = p.part(fill([(30, 6), (27, 2.6), (34, 1.4), (42, 1.6), (50, 5), (55, 11), (57.6, 19), (59, 25, 1), (54.6, 22), (53.4, 25.6, 1), (50, 19), (46, 12), (40, 8)]), Q[1], Q[3])
    p.put(fill([(40, 7), (47, 10), (52, 16), (55, 23), (59, 25), (53, 27), (48, 18), (42, 11), (34, 8)]), Q[2], pl); p.put(brush([(31, 4), (39, 3.2), (47, 6), (53, 13)], 1, 2, 0), Q[0], pl)
    for w in ([(36, 7), (41, 4), (43, 2)], [(43, 9), (49, 8), (52, 7)], [(48, 14), (53, 13.6), (56, 15)]): p.put(brush(w, 0, 1.3, 0), Q[3], pl)
    v = p.part(fill([(49, 13.6), (51, 7.6), (55, 3), (61.6, 1, 1), (61, 6), (58, 11), (52, 15)]), W[1], W[4]); p.put(fill([(52, 15), (56, 9), (61.6, 1, 1), (61.4, 6), (58, 11)]), W[2], v); p.put(stroke([(49, 15), (54, 8.6), (60, 2.6)]), W[3], v); p.put(stroke([(48.6, 14), (45.6, 17.4)]), W[0]); p.put(stroke([(45, 17.6), (43.6, 19.4)]), '2a1f4a')
    # ears bent by the helm, a ruff
    for s in (-1, 1): ear(p, T, s, S, .8, 3)
    f = skin(p, T, o, [(-9, -9), (-9.8, -1), (-9.6, 4), (-7.6, 9), (-6, 13.6), (-3, 17), (0, 18), (3, 17), (6, 13.6), (7.6, 9), (9.6, 4), (9.8, -1), (9, -9), (0, -12)], r=(12, 21), cuts=(.965, .5, -.12, -.62))
    p.put(fill(T([(-10, -9, 1), (10, -9, 1), (10, -5.6), (0, -7), (-10, -5.4)])), S[3], f); p.put(brush(T([(-8.6, 5), (-6.6, 9), (-6, 13)]), .8, 2, 0), S[2], f); p.put(brush(T([(8.6, 4), (6.4, 8), (5.6, 13)]), 1, 2.6, 0), S[3], f)
    # eyes that have counted the roofs twice tonight
    E = {'k': DRK, 'w': WHT, 'h': 'ffffff', 'i': '5a7a8c', 'd': S[3], 'c': S[2]}
    p.rows(22, 28, ['...kkkk', '.kkwwwk', 'k.whikw', '..wiikw', '..ddddd', '.d....d', '..dddd.'], E); p.rows(34, 27, ['kkkk...', 'kwwwkk.', 'whikw.k', 'wiikw..', 'ddddd..', 'd....d.', '.dddd..'], E)
    p.put(brush(T([(-9, -.8), (-5.6, -2.8), (-2, -5.6)]), 1.2, 2.4, 2.2), H[3], f); p.put(brush(T([(2, -5.8), (5.6, -3.6), (9, -1.6)]), 2.2, 2.4, 1.2), H[3], f); p.put(stroke(T([(-1, -4.6), (-.8, -2.6)])) | stroke(T([(1.2, -4.6), (1, -2.8)])), S[3], f)
    # a long nose to look down, when he dares
    n = p.part(fill(T([(-1.4, -1), (-1.8, 4), (-2.8, 7.4), (-1.8, 9.6), (.4, 10.4), (2.6, 9.4), (3.2, 7.2), (2.2, 4), (1.6, -1)])), S[1], S[3]); p.put(fill(T([(1, -1), (2.4, 4), (3.6, 7.4), (2.4, 10), (0, 10.6), (1.2, 7)])), S[2], n); p.put(brush(T([(-.4, 0), (-.6, 4), (-1.2, 7)]), .8, 1.2, 1.6), S[0], n)
    # a ruff
    rf = p.part(fill([(17, 43), (22, 41), (27, 44), (32, 45), (38, 43.6), (43, 40), (48, 42), (49, 47), (42, 51), (32, 52), (22, 51), (16, 48)]), W[1], W[4])
    for i, (x, y) in enumerate(((18, 45), (21.6, 47), (25.6, 48.4), (30, 49), (34.6, 49), (39, 48), (43, 46), (46.6, 44))): p.put(brush([(x, y - 3), (x - .6, y), (x, y + 3)], .6, 1.4, .6), W[3 if i > 3 else 2], rf); p.put(brush([(x + 1.6, y - 2), (x + 1.4, y + 1)], .6, 1, .6), W[0 if i < 5 else 1], rf)
    # moustache, beard; both combed, one trembling
    b = p.part(fill(T([(-3.4, 14.4), (0, 13.8), (3.4, 14.2), (3, 18), (1, 21), (.4, 23.6, 1), (-1.4, 21), (-3, 18)])), H[1], H[3]); p.put(brush(T([(-1.4, 15.6), (-1.2, 19)]), 1, 1.6, 0), H[0], b); p.put(brush(T([(2, 15), (1.6, 19), (.6, 22)]), 1, 1.6, 0), H[2], b)
    p.put(stroke(T([(-4, 13), (-1.4, 12.4), (1, 13), (4.6, 11.6)])), DRK, f)
    for s in (-1, 1): m = p.part(brush(T([(s * .4, 10.8), (s * 3.4, 11), (s * 6, 12.8), (s * 7.4, 15.4)]), 2, 2.4, .8), H[1 if s < 0 else 2], H[3]); p.put(brush(T([(s * 1, 10.4), (s * 3.4, 10.4)]), .8, .8, 0), H[0 if s < 0 else 1], m)
    # a drop of worry
    dr = p.part(fill([(18.6, 25, 1), (20.6, 28.6), (18.6, 30.6), (16.6, 28.6)]), 'bfe6f2', '4a7a9c') if 0 else None
    # the helm: a size up, for dignity
    dome = p.part(fill(T([(-14, -8), (-14, -14), (-9, -19.8), (0, -22.2), (9, -19.8), (14, -14), (14, -8)])), K[1], K[4]); p.ball(dome, o(-1, -9), (15, 17), K, (.95, .5, .02, -.42)); p.tidy(dome)
    cr = p.part(brush(T([(1.6, -22.2), (2.2, -16), (2.2, -11)]), 3, 3.6, 4), K[1], K[3]); p.put(brush(T([(.8, -21), (1.4, -16), (1.4, -11)]), 1, 1.2, 1), K[0], cr)
    bm = p.part(fill(T([(-24, -13, 1), (-17, -11.6), (-9, -11), (0, -10.6), (9, -11), (17, -11.6), (24, -13, 1), (19, -7.4), (10, -5.8), (0, -7.6), (-10, -5.8), (-19, -7.4)])), K[1], K[4])
    p.put(fill(T([(4, -11), (17, -11.6), (24, -13, 1), (19, -7.4), (10, -5.8), (3, -7)])), K[2], bm); p.put(brush(T([(-21, -11.4), (-12, -9.4), (-2, -9)]), .6, 1.8, .6), K[0], bm); p.put(brush(T([(-19, -8.2), (-10, -6.8), (0, -8.6), (10, -6.8), (19, -8.2)]), .8, 1.2, .8), K[3], bm)
    for x, y in ((-14, -10), (-7, -9.2), (.6, -9.6), (8, -9.2)): q = dot(x, y); p.put({q}, A[1], bm); p.put({(q[0] + 1, q[1])}, A[2], bm)
    p.put({(46, y) for y in range(13, 19)} | {(45, 18), (46, 19), (45, 14), (47, 13)}, '2a2f6a', bm | dome); p.put({(x, y) for x in range(44, 49) for y in range(12, 16)} - set(p.px), K[4])
    # the ledger, held as one holds a baby that has already been dropped once
    bk = p.part(fill([(13.4, 47.6, 1), (50, 45, 1), (51.6, 68, 1), (14.6, 68, 1)]), L[1], L[4]); pg = fill([(14.4, 47.6, 1), (49.4, 45, 1), (49.6, 48.4, 1), (14.6, 51, 1)]); p.put(pg, 'f0dfb8', bk); p.put(stroke([(14, 49.4), (32, 48), (50, 46.8)]), 'c4a678', pg); p.put(stroke([(13.6, 51.4), (32, 50), (50.4, 48.8)]), L[4], bk)
    p.put(fill([(40, 50, 1), (51, 49, 1), (52, 68, 1), (42, 68, 1)]), L[2], bk); p.put(brush([(17, 53), (25, 52.4), (33, 51.8)], .6, 1.4, .6), L[0], bk)
    for pts in ([(14, 52, 1), (19.6, 51.6, 1), (14.4, 57.6, 1)], [(50.6, 49.4, 1), (45, 49.8, 1), (51, 55.4, 1)]): q = p.part(fill(pts), A[1], L[4])
    sq = p.part(oval(32.4, 54.6, 3.4, 3), A[1], L[4]); p.put({(31, 53), (32, 53), (31, 54)}, A[0], sq); p.put({(33, 55), (33, 56), (34, 55)}, A[2], sq)
    b = p.part(fill(T([(-2.6, 16), (0, 15), (2.6, 16), (2.2, 19), (.6, 22.4, 1), (-1.6, 20)])), H[1], H[3]); p.put(brush(T([(-1.2, 16), (-1, 19)]), 1, 1.4, 0), H[0], b); p.put(brush(T([(1.6, 16), (1, 20)]), 1, 1.2, 0), H[2], b)
    # both arms round it
    for a, c in (([(63, 74), (59, 64), (48, 61.6)], 3), ([(1, 74), (6, 63), (18, 60.6)], 1)):
        sl = p.part(brush(a, 9, 9.6, 8), STL[c], STL[4])
        if c == 1: p.put(brush([(4, 64), (9, 59.4), (18, 57.8)], 1, 2, 1), STL[0], sl); p.put(brush([(8, 68), (12, 64), (19, 63.4)], 1, 2, 1), STL[2], sl)
        else: p.put(brush([(56, 61.6), (50, 59.4)], 1, 2, 1), STL[2], sl)
    for x, c in ((18.6, 1), (47.6, 2)): cf = p.part(brush([(x, 56.6), (x + .4, 61), (x, 65.4)], 3, 3.4, 3), W[c], W[4])
    p.rows(34, 57, ['...eeeeeeee..', '.eebbbcccccee', 'ebbbbcccccccd', 'eeeebcccccccd', 'ebbbbccccccdd', 'eeeeebccccddd', '.ebbbbcccddd.'], dict(zip('abcde', S)))
    p.rows(20, 58, ['..eeeeeeeee....', 'eebaaabbbbbee..', 'bbaabbbbbbbbbe.', 'bbbbbbbbbbeeee.', 'bbbbbbbbbbbbbbe', 'bbbbbbbbbbeeeee'], dict(zip('abcde', S)))
    return trim(p)

# ---------------------------------------------------------------- Mira the Weaver: blue to the elbows, and one red ear
def mira():
    p = Pic(); S = PLN; T, o, dot = head(7, (24, 29)); H = ['9a90a4', '645d6b', '463e4b', '322833', '1e1320']; V = ramp('7b4aa8'); I = ['9ac0f1', '5b85d2', '3a58b0', '26397e', '171c50']; Y = ['fff0a0', 'f6d24e', 'd9a42e', 'a06a28', '6a3c28']; X = ['f08a70', 'd8403a', 'a82434', '6e1430']
    body = p.part(fill([(17, 49), (9, 51.6), (3.6, 57), (2, 68, 1), (54, 68, 1), (50, 57), (42, 51.6), (33, 49)]), V[2], V[4]); p.put(brush([(14, 52), (7, 56), (4.6, 67)], 2, 5, 4), V[1], body); p.put(brush([(11, 53), (7, 56), (6, 61)], 0, 1.8, 0), V[0], body); p.put(fill([(37, 51), (46, 54), (54, 64), (54, 68, 1), (38, 68, 1)]), V[3], body)
    # black hair, up in a knot with her shuttle through it, down behind
    back = p.part(fill(T([(0, -18), (-11, -15), (-15.6, -6), (-16, 6), (-17, 16), (-14, 25), (-8, 28), (8, 27), (14, 22), (15, 10), (16, -4), (11, -15)])), H[3], H[4])
    for w in ([(-13, 8), (-14, 16), (-11, 24)], [(-10, 12), (-10.6, 19), (-8, 26)], [(13, 6), (12.6, 15), (11, 23)]): p.put(brush(T(w), .8, 1.8, 0), H[2], back)
    for a, c in (([(30, 9), (37, 5.6), (45, 1.6)], 1),): sh = p.part(fill([(29, 11.6), (34, 5.6), (41, 2.6), (47.6, 1.2, 1), (44.6, 5.6), (38, 9.6), (31, 13)]), 'b87a44', '3a1e22'); p.put(brush([(32, 9), (37, 5.4), (44, 2.6)], .8, 1.4, .4), 'e2b27a', sh); p.put(brush([(36, 8.4), (40, 6.2)], 1, 1.8, 1), '5c3226', sh); p.put(stroke([(36, 7.6), (39, 6)]), X[1], sh)
    bun = p.part(fill(T([(-13, -17), (-15, -22), (-11, -26.6), (-4, -28), (3, -26), (6, -21), (4, -16), (-4, -14)])), H[2], H[4])
    p.put(brush(T([(-12, -19), (-10.6, -23.6), (-4, -26)]), 1, 3.6, 1), H[1], bun); p.put(brush(T([(-10.6, -22), (-8, -24.4)]), 0, 1.6, 0), H[0], bun)
    for w in ([(-8, -16), (-7, -21), (-1, -24), (4, -21)], [(-3, -15.6), (0, -19), (4, -18.6)], [(-13, -19), (-11, -17)]): p.put(brush(T(w), .8, 1.5, 0), H[4], bun)
    neck = p.part(fill([(17.6, 40), (18, 50), (24, 57), (30, 51), (31, 40)]), S[2], V[4]); p.put(fill([(18, 40, 1), (31, 40, 1), (30.6, 49), (25, 50), (19, 46)]), S[3], neck)
    # the red ear; don't ask
    e = p.part(fill(T([(-10, -3.6), (-14.4, -5.4), (-17.6, -2), (-16.6, 3.4), (-14, 7), (-10, 6.4)])), X[1], X[3]); p.put(brush(T([(-14, -4), (-16.4, -1), (-15.6, 2.6)]), .8, 1.6, 0), X[0], e); p.put(fill(T([(-11, -1.6), (-14.4, -2.4), (-14, 2), (-11, 4)])), X[2], e)
    p.rows(8, 35, ['..b..', '.b.c.', 'b...c', 'a...c', '.b.c.', '..c..'], dict(zip('abc', Y)))
    f = skin(p, T, o, [(-9.6, -9), (-11, -1), (-11.4, 3.6), (-9, 9), (-4.6, 15), (0, 18), (4.4, 15.4), (8.8, 9.6), (11.4, 4), (11, -1), (9.6, -9), (0, -13)], cuts=(.965, .48, -.18, -.72))
    p.put(brush(T([(-10.4, 5.6), (-7.6, 8.6), (-5.6, 12)]), .8, 2, 0), S[2], f); p.put(brush(T([(10.4, 5), (7.6, 8.6), (5.6, 12.6)]), 1, 2.6, 0), S[3], f)
    # an eye for colour, and she's using it
    E = {'k': DRK, 'w': WHT, 'h': 'ffffff', 'i': '7b4aa8', 'd': S[3], 'c': S[2], 'l': S[1]}
    p.rows(14, 28, ['.kkkkkkk.', 'kk.whikwk', '...wwik..', '..ddddd..'], E); p.rows(26, 28, ['..kkkkk..', '.kwwhikkk', '.wwwiik.k', '..wwwww..', '...dddd..'], E)
    p.put(brush(T([(-9.6, -1.8), (-6, -3), (-2, -1.4)]), 1, 2, 1.6), H[3], f); p.put(brush(T([(1.6, -4), (5.6, -7.6), (9.6, -5.8)]), 1.6, 2.2, 1), H[3], f)
    # a straight nose; blue where she rubbed it
    n = fill(T([(-1.2, 0), (-1.6, 4), (-2.8, 7), (-1.6, 8.8), (1, 9.2), (3, 8.4), (3, 6.6), (1.6, 3), (1.2, 0)])); p.put(n, S[1], f); p.put(brush(T([(1.4, 0), (1.8, 4), (2.6, 7.6)]), 1, 1.4, 1.8), S[3], f); p.put(brush(T([(-.4, 1), (-.4, 5), (-.8, 7)]), .8, 1.2, 1.4), S[0], f); p.put(stroke(T([(-2, 8.8), (.6, 9.4), (2.6, 8.6)])), S[4], f)
    p.put(brush(T([(-8, 7), (-6, 8)]), 1.4, 2.2, 1), I[1], f); p.put({dot(-8, 9.4), dot(-4.4, 7.4)}, I[1], f)
    # her lips; the needle comes after the hair, threaded from her own hand
    p.put(brush(T([(-3, 13.4), (.6, 14), (3.6, 12.8)]), 1, 2, 1), 'b8503f', f); p.put(stroke(T([(-4.4, 12.6), (-1, 12), (2, 12.4), (5.4, 11)])), DRK, f)
        # the front
    fr = p.part(fill(T([(-9.6, -4, 1), (-13.6, -6), (-14.6, -11), (-8, -17), (0, -18.6), (8, -16.6), (14, -9), (15, 2), (14, 13), (11.6, 17, 1), (11.4, 4), (9, -5), (3, -11), (-1, -12.6, 1), (-5, -9)])), H[2], H[4])
    p.put(brush(T([(-11.6, -8), (-7, -14), (0, -16.4)]), 1, 3.4, .8), H[1], fr); p.put(brush(T([(-9.6, -11), (-5, -14.6)]), 0, 1.8, 0), H[0], fr); p.put(brush(T([(11, -8), (13.4, 1), (13, 11)]), 1, 2, 0), H[3], fr); p.put(brush(T([(4, -15), (10, -10), (12.4, -2)]), 0, 1.6, 0), H[1], fr)
    for w in ([(-1, -12.4), (-1, -15), (1, -18)], [(-4, -11), (-9, -9), (-11, -5.6)], [(3, -12.4), (9, -8), (11.6, 1)]): p.put(brush(T(w), .8, 1.4, 0), H[4], fr)
    # the skein round her neck, a yellow you don't get from an onion
    sk = p.part(brush([(10, 47), (14.6, 55.4), (24, 59.4), (34, 56), (39.4, 47)], 5, 8, 5), Y[1], Y[4]); p.put(fill([(26, 53), (36, 48), (43, 45), (40, 56), (30, 64), (24, 64)]), Y[2], sk)
    for w in ([(9, 48), (13, 55.6), (22, 60.6), (28, 60.6)], [(12, 48), (17, 55), (25, 57.4), (32, 55.4)], [(38, 47), (35, 53.6), (28, 58.6)], [(40.6, 49), (37, 56), (31, 60)]): p.put(brush(w, .5, 1.2, .5), Y[3], sk)
    for w in ([(10, 46), (15.6, 53.6), (22, 57)], [(8.6, 50), (13, 57.6), (19, 60.6)]): p.put(brush(w, .4, 1.2, 0), Y[0], sk)
    # her arm, blue to the elbow, and the thread held to the light
    arm = p.part(fill([(45.6, 68, 1), (47, 56), (47.6, 44), (48.4, 35), (57, 35), (58.4, 45), (60, 57), (61.6, 68, 1)]), I[2], I[4]); p.put(brush([(49.6, 38), (49, 50), (48, 66)], 1.6, 2.4, 2), I[1], arm); p.put(brush([(56.4, 38), (57.6, 50), (59.6, 66)], 1.6, 3, 4), I[3], arm)
    cu = p.part(fill([(43.6, 61), (52, 58.6), (61.6, 60), (62.4, 68, 1), (43, 68, 1)]), V[2], V[4]); p.put(brush([(44.6, 62), (51, 60.4), (57, 60.6)], 1, 2, 1), V[1], cu); p.put(fill([(56, 60), (62.4, 60), (62.4, 68, 1), (56, 68, 1)]), V[3], cu)
    pm = p.part(fill([(47.6, 36), (46.6, 30), (49, 26), (55, 25), (59, 28), (59, 33), (57.6, 37)]), I[2], I[4])
    for y, w in ((33.6, 3), (30.2, 3.4), (26.8, 3.4)): g = p.part(brush([(59.4, y), (56, y - .4), (53, y + .4)], w, w, w - .6), I[2], I[4]); p.put(brush([(57, y - 1), (54, y - .6)], .8, .8, .4), I[1], g)
    ix = p.part(brush([(56.6, 25.4), (54.6, 19.6), (50.4, 17)], 4, 3.8, 3), I[1], I[4]); p.put(brush([(54.6, 20.6), (53, 18), (50.6, 16.4)], 0, 1.4, .8), I[0], ix)
    th = p.part(brush([(49.6, 33), (47.4, 26), (48.6, 19.4)], 4.6, 4, 3), I[1], I[4]); p.put(brush([(48.6, 31), (46.8, 26), (47.8, 20.4)], 0, 1.4, .8), I[0], th)
    p.rows(28, 33, ['...........n.', '.........nno.', '........nkon.', '.......nkkn..', '......nnnn...', '....nn...o...', '..nn.....o...', 'nn......oo...', '........o....'], {'n': 'dfe7f0', 'k': H[4], 'o': Y[1]}); ys = stroke([(48.6, 17), (45.4, 22), (43.6, 28), (39.6, 34)]); p.put(ys, Y[1]); p.put({(48, 16), (47, 15), (48, 14)}, Y[1])
    return trim(p)

CAST = dict(keeper=keeper, ana=ana, odo=odo, smith=smith, alchemist=alchemist, sela=sela, mayor=mayor, mira=mira, tomas=tomas)
