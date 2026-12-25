"""The first four, whose hand the rest follow: Maren, Bram, Pell. draw.py draws them."""
from kit import *

# ---------------------------------------------------------------- Bram: cheek on his fist, elbow on a cheese
BSK = ['dc9f66', 'b87547', '94593a', '74402f', '4a242b']
BLU = ['8db4ec', '5b85d2', '3e62b4', '2d4588', '20295a']
INK = ['8a8494', '645d6b', '463e4b', '322833', '26182a']
CHZ = ['fff0a6', 'fbd255', 'eda92f', 'c47822', '8a4a20']

def bram(face='lazy'):
    p = Pic(); K = .92; T = lambda pts: turn([(q[0] * K, q[1] * K, *q[2:]) for q in pts], 20, (32.5, 22.8)); o = lambda x, y: T([(x, y)])[0][:2]
    dot = lambda x, y: tuple(map(math.floor, o(x, y)))
    # the body: slumped, its weight on the right elbow
    U = lambda pts: [(q[0], q[1] - 2.4, *q[2:]) for q in pts]
    body = p.part(fill(U([(20, 42), (13, 47), (6, 53.6), (2.4, 60), (1, 72, 1), (56, 72, 1), (50, 56), (44, 49), (35, 44)])), BLU[2], BLU[4])
    p.put(fill(U([(24, 49), (26, 55), (33, 56), (43, 52), (56, 58), (56, 72, 1), (25, 72, 1), (23, 59)])), BLU[3], body)
    p.put(brush(U([(18, 45), (8, 53), (4, 69)]), 3, 6, 4), BLU[1], body); p.put(brush(U([(15, 47.4), (8, 53.4), (5, 60)]), 1, 2.4, 0), BLU[0], body)
    p.put(brush([(11, 66), (11, 58), (15, 51)], 2.4, 1.8, 0), BLU[3], body); p.put(brush([(17, 67), (18, 60), (21, 55)], 0, 1.6, 0), BLU[4], body)
    neck = p.part(fill(U([(18, 34), (18.4, 46), (24, 53), (32, 51), (40, 43)])), BSK[3], BLU[4]); p.put(fill(U([(16, 33, 1), (43, 33, 1), (43, 45), (35, 48), (27, 48), (21, 43)])), BSK[4], neck); p.put(brush(U([(18.6, 42), (20.6, 48), (25, 51.4)]), 1, 2, 0), BSK[2], neck)
    p.put(brush(U([(17, 43.4), (19.4, 50), (25, 54.6), (33, 53), (40, 47)]), 2, 2.4, 2), BLU[1], body); p.put(brush(U([(17, 43.4), (19, 49.4), (23.4, 53.4)]), 1, 1.2, 1), BLU[0], body); p.put(stroke(U([(16, 46), (18.6, 52), (24.6, 56), (32, 54.8)])), BLU[4], body)
    # ear
    ear = p.part(fill(T([(-13, 1), (-17, .5), (-18.8, 5), (-16.5, 10), (-12.5, 10.4)])), BSK[1], BSK[4]); p.put(fill(T([(-13.5, 3), (-16.4, 3.2), (-15.8, 7.4), (-13, 8.4)])), BSK[3], ear)
    # the face
    fm = p.part(fill(T([(-13, -8), (-14.5, 0), (-14.6, 8), (-12, 14.4), (-6, 18.4), (0, 19.2), (7, 17.5), (12, 13), (14.5, 6), (14, 0), (12, -8), (0, -14)])), BSK[2], BSK[4])
    p.ball(fm, o(-1, 2), (17, 22), BSK, (.975, .64, .06, -.42)); p.tidy(fm)
    p.put(fill(T([(-14, -9, 1), (14, -9, 1), (14.4, -2), (8, -3), (0, -2.4), (-7, -3), (-13.5, -1.4)])), BSK[3], fm)
    beard = fill(T([(-14, 9), (-10, 11.6), (-6, 10.8), (0, 12.2), (6, 10.4), (10, 10.6), (14, 8), (12, 14), (7, 18.5), (0, 20), (-7, 19.4), (-12.5, 15)]))
    p.put(beard & {q for q in fm if p.px[q] in BSK[:3]}, '7f4c38', fm); p.put(beard & {q for q in fm if p.px[q] == BSK[3]}, '623429', fm)
    p.put(brush(T([(-12.4, 8.4), (-9.4, 9.6), (-7, 8.6)]), 1, 2.6, 1), 'bf6a45', fm)
    # nose
    nose = p.part(fill(T([(-1.5, 2), (-3.4, 6), (-4.8, 8.6), (-3, 11), (.5, 11.8), (4.2, 11), (5.6, 8.4), (3.8, 5.6), (2, 2)])), BSK[1], BSK[3])
    p.put(fill(T([(1.5, 4), (4, 6), (5.8, 8.5), (4, 12), (0, 12.4), (-3, 11.4), (1.8, 9.4)])), BSK[2], nose); p.put({dot(-2.2, 7), dot(-1.2, 7), dot(-2.2, 8)}, BSK[0], nose); p.put({dot(-2, 11.6), dot(3.2, 11.4)}, BSK[4])
    if face == 'lazy':
        for ex, w in ((-7.6, 3.8),):
            shut = ex > 0  # the eye his fist pushes shut
            p.put(fill(T([(ex - w, 2), (ex, .2), (ex + w, 2), (ex + w, 4), (ex, 4.6), (ex - w, 4)])), BSK[1 if not shut else 2], fm)
            p.put(brush(T([(ex - w + .6, 4), (ex, 4.6), (ex + w - .6, 4)]), 1.6, 2.6 if not shut else 1.6, 1.4), WHT, fm)
            q = dot(ex + 1, 4.1); p.put({(q[0] + i, q[1] + j) for i in (0, 1) for j in ((0, 1) if not shut else (0,))}, DRK, fm)
            p.put(stroke(T([(ex - w - .4, 3.4), (ex, 2.6), (ex + w + .4, 3.3)])), DRK, fm); p.put(stroke(T([(ex - w + 1, 6.6), (ex, 7.2), (ex + w - 1, 6.4)])), BSK[3], fm)
        p.put(brush(T([(-11.8, -1.8), (-8, -3.4), (-3.6, -2)]), 1, 2, 1.6), INK[3], fm); p.put(brush(T([(3.8, -1.2), (7.5, -1.8), (11.8, -.4)]), 1.6, 2, 1), INK[3], fm)
        p.rows(*dot(2.6, 2.4), ['kk......', 'wwkkkk..', '.wwkkwkk', '..sssss.'], {'k': DRK, 'w': WHT, 's': BSK[3]})
        p.put(stroke(T([(-7.5, 13), (-3.4, 14.9), (2, 15), (7, 12.8), (9.4, 10.4)])), DRK, fm); p.put(stroke(T([(-8.6, 11.8), (-8, 13)])) | stroke(T([(9.8, 9), (11, 10.4)])), BSK[4], fm)
        p.put(brush(T([(-2, 16.9), (1, 17.2), (4, 16.4)]), 0, 1.6, 0), BSK[2], fm)
    else:
        E = {'k': DRK, 'w': 'ead8ba', 'i': 'fff6e2', 'n': '6b3a26', 's': BSK[3], 'l': BSK[1]}  # awake: warm whites, brown eyes, his lids still there
        p.rows(21, 20, ['.lllll..', '.kkkkkk.', 'kwwikkwk', '.wwkkkw.', '..wnnw..', 's.....s.', '.sssss..'], E)
        p.rows(33, 24, ['..lllll..', '.kkkkkk..', 'k.wikkwkk', '..wkkkww.', '...nnww..', '.s.....s.', '..sssss..'], E)
        p.put(brush(T([(-11.6, -2.2), (-8, -3.8), (-4, -2.6)]), 1, 2, 1.6), INK[3], fm); p.put(brush(T([(3.8, -2.4), (7.6, -3.6), (11.6, -1.8)]), 1.6, 2, 1), INK[3], fm)
        p.put(brush(T([(-3, 15), (0.6, 15.7), (6, 13.6)]), 1.4, 2.8, 1.6), 'ead8ba', fm); p.put(stroke(T([(-4, 16), (1, 17), (5.4, 15.4)])), BSK[4], fm)
        p.put(stroke(T([(-8, 11.8), (-4, 13.8), (1.4, 14.2), (6.4, 12.4), (9.4, 10)])), DRK, fm); p.put(stroke(T([(-9, 10.6), (-8.4, 11.8)])) | stroke(T([(9.8, 8.6), (11, 10)])), BSK[4], fm)
        p.put(brush(T([(-2, 18.4), (1, 18.8), (4, 18)]), 0, 1.4, 0), BSK[2], fm)
    # the bowl cut: a mushroom, its brim over his ears
    hair = p.part(smooth(fill(T([(-20, 5.5, 1), (-19.4, -3), (-17, -13), (-9, -20.5), (1, -22), (11, -20.5), (17.5, -13), (19.8, -3), (20, 5, 1), (15, 4.2, 1), (13.4, -3.6, 1), (10, -2.4, 1), (8, -4.8, 1), (4, -3.4, 1), (1.4, -5, 1), (-3, -3.6, 1), (-6, -5, 1), (-9, -3, 1), (-12.6, -3.6, 1), (-14.6, 4.6, 1)]))), INK[2], BSK[4])
    p.put(fill(T([(4, -23), (12, -20.5), (18.5, -13), (20.4, -3), (21, 6, 1), (15, 4.5, 1), (13, -4, 1), (12, -10), (9, -16)])), INK[3], hair)
    p.put(brush(T([(-16, 0), (-14, -9), (-7.4, -16), (2, -18.6)]), 1, 7, 2), INK[1], hair); p.put(brush(T([(-14.6, -6), (-11.6, -12.4), (-5, -17)]), 0, 2.8, 0), INK[0], hair)
    for a, b, c in (((-10.6, -4), (-10.8, -6.6), (-9.4, -9.6)), ((-4, -4), (-4.6, -7.6), (-3, -11.6)), ((3, -4), (3.8, -9), (3.4, -14)), ((9.6, -3), (11, -8), (9, -14)), ((15.6, 3), (16.8, -4), (14.6, -12)), ((-17, 4), (-17, 0), (-16, -3))):
        p.put(brush(T([a, b, c]), 1.6, 1.2, 0), INK[3 if a[0] < 5 else 4], hair)
    # the wheel, a slice gone
    side = p.part(fill([(26, 53, 1), (62, 53, 1), (62, 70, 1), (26, 70, 1)]), CHZ[2], BLU[4])
    p.put({q for q in side if q[0] > 54}, CHZ[3], side); p.put({q for q in side if q[0] > 59}, CHZ[4], side)
    top = p.part(oval(44, 52, 18, 5.6), CHZ[1], CHZ[3]); p.put(fill([(47, 53, 1), (62, 50), (63, 52), (58, 57), (52, 58), (47, 55)]), CHZ[2], top)
    p.put({(x, y + 2) for x, y in near(top) if y > 52 and x < 55}, CHZ[1], side)  # the edge of the rind, lit
    cut = fill([(43, 51, 1), (31, 56, 1), (31, 70, 1), (43, 70, 1)]); p.put(cut, CHZ[0])
    p.put(stroke([(43, 51.4), (31, 56)]) | {(43, y) for y in range(51, 64)}, CHZ[3]); p.put({(30, y) for y in range(57, 64)}, CHZ[4])
    p.rows(33, 57, ['..ddd....', '.dccccc..', '.cccccc..', '..cccc...'], {'c': CHZ[2], 'd': CHZ[3]}); p.rows(40, 55, ['dd.', 'cc.'], {'c': CHZ[2], 'd': CHZ[3]}); p.rows(39, 62, ['.dd', 'ccc'], {'c': CHZ[2], 'd': CHZ[3]})
    # upper arm and its rolled sleeve, the forearm, the fist; the daylight between arm and neck
    for q in fill([(37, 42, 1), (52, 42, 1), (55, 50.6, 1), (46, 49.8), (36.6, 47.4, 1)]): p.px.pop(q, None)
    p.put(fill([(36, 36, 1), (42, 34, 1), (42, 42, 1), (38, 42, 1)]) - set(p.px), BSK[4])
    sl = p.part(fill([(24, 50), (30, 47.4), (38, 46.8), (46, 48.4), (54, 49.6), (54, 52.6, 1), (40, 52.8), (31, 54), (25, 56)]), BLU[2], BLU[4])
    p.put(fill([(20, 49, 1), (27.6, 49.4), (28.4, 52), (26.4, 57, 1), (20, 57, 1)]), BLU[3], body); p.put(stroke([(26, 57), (28, 54), (28.6, 51.6)]), BLU[4], body | sl)
    p.put(brush([(30, 49), (39, 48.4), (48, 50)], 1, 2.4, 1), BLU[1], sl); p.put(brush([(31, 53), (40, 52), (47, 52.4)], 1, 1.6, 0), BLU[3], sl)
    cf = p.part(fill([(47, 47.6), (51, 48.2), (53, 51), (52.4, 54.4), (47.6, 53.8), (48.4, 51)]), BLU[1], BLU[4]); p.put(brush([(48.6, 48.6), (50, 51), (49.4, 53.6)], .8, 1.4, .8), BLU[0], cf)
    arm = p.part(fill([(47, 43, 1), (54, 42, 1), (58, 48), (61, 53), (58.4, 56.6), (53, 55.4)]), BSK[2], BSK[4])
    p.put(brush([(48, 43), (51.6, 49), (56, 55)], 2, 2.6, 1), BSK[1], arm); p.put(brush([(54, 42), (57.4, 48), (60.4, 55)], 1, 2.4, 3), BSK[3], arm)
    p.rows(39, 32, FIST, dict(zip('abcde', BSK)))
    return p

# ---------------------------------------------------------------- Pell: his canary nests in his hair
PSK = ['fbdfb4', 'f4b872', 'd98c50', 'a75c3a', '6d3530']
GRY = ['e6e2dc', 'bdb9b6', '918d92', '656069', '443c4a']
SOT = ['8b8791', '625e69', '46424c', '322d38', '231c29']
CAN = ['fff3a0', 'ffdb45', 'f0ae2a', 'c0761f', '7c4420']
RST = ['d07a4a', 'a84a34', '742c30']

def pell(bird=True):
    """Without her he feels about in the empty nest; she left a feather."""
    p = Pic(); T = lambda pts: turn(pts, -6, (31, 35)); o = lambda x, y: T([(x, y)])[0][:2]
    body = p.part(fill([(20, 50), (10, 51), (4, 56), (1, 68, 1), (63, 68, 1), (61, 57), (54, 51), (42, 50)]), SOT[2], SOT[4])
    p.put(brush([(17, 51), (7, 55), (4, 66)], 2, 5, 4), SOT[1], body); p.put(brush([(14, 51.6), (8, 54), (5, 59)], 0, 2, 0), SOT[0], body)
    p.put(fill([(46, 52), (56, 52), (62, 58), (63, 68, 1), (50, 68, 1), (52, 58)]), SOT[3], body)
    p.put(brush([(12, 66), (13, 60), (17, 56)], 2, 1.4, 0), SOT[3], body)
    neck = p.part(fill([(24, 45), (25, 54), (31, 60), (38, 54), (39, 45)]), PSK[4], SOT[4]); p.put(brush([(26, 50), (27, 56)], 2, 2, 1), PSK[3], neck)
    # the turned-up collar and the kerchief
    ker = p.part(fill([(20, 53), (26, 55), (32, 56.5), (38, 55), (43, 52), (43, 57), (36, 61), (32, 66), (28, 61), (21, 58)]), RST[1], SOT[4])
    p.put(brush([(21, 55), (27, 57.6), (32, 58.6)], 1, 1.8, 0), RST[0], ker); p.put(brush([(36, 59), (42, 55)], 3, 2, 1), RST[2], ker)
    for s, pts in ((1, [(20, 48), (14, 51), (17, 60), (25, 68, 1), (30, 68, 1), (24, 59)]), (2, [(43, 48), (50, 51), (47, 60), (39, 68, 1), (33, 68, 1), (40, 59)])):
        c = p.part(fill(pts), SOT[s], SOT[4])
        if s == 1: p.put(brush([(19, 49), (16, 52), (19, 60)], 1, 1.6, 0), SOT[0], c)
    pt = p.part(fill([(8, 56, 1), (14, 55, 1), (15, 61, 1), (9, 62, 1)]), 'a5764c', SOT[4]); p.put({(9, 57), (12, 56), (14, 58), (13, 61), (10, 61)}, 'e2bd84', pt)
    st = p.part(fill([(51, 51.4, 1), (55.6, 53, 1), (47, 68, 1), (42, 68, 1)]), '7a4c30', SOT[4]); p.put(stroke([(51, 52), (43, 67)]), 'ad7446', st); p.put({(50, 57), (47, 62)}, 'e2bd84', st)
    for s in (-1, 1):
        ear = p.part(fill(T([(s * 11, -3), (s * 16, -4.5), (s * 18.4, 0), (s * 16.4, 5), (s * 14, 8), (s * 11, 7)])), PSK[1 if s < 0 else 2], PSK[4])
        p.put(fill(T([(s * 12, -1), (s * 15.8, -2), (s * 15.6, 2), (s * 12, 5)])), PSK[3], ear); p.put(brush(T([(s * 13.5, 0), (s * 13, 4)]), 1.4, 1.4, 1), 'c9705a', ear)
    f = p.part(fill(T([(-11, -8), (-12, 0), (-11.5, 5), (-9.6, 9), (-8.6, 14), (-5, 18.4), (0, 19.6), (5.4, 18.4), (9, 14), (10, 9), (12, 5), (12, 0), (11, -8), (0, -13)])), PSK[2], PSK[4])
    p.ball(f, o(-1, 1), (14, 22), PSK, (.97, .56, .02, -.45)); p.tidy(f)
    p.put(fill(T([(-12, -9, 1), (12, -9, 1), (12.4, -1), (7, -3), (0, -3.4), (-7, -3), (-12.4, -1)])), PSK[3], f)
    # stubble, hollow cheeks, creases
    p.put(fill(T([(-9.4, 11), (-6, 10), (0, 11), (6, 9.6), (9.8, 10.4), (9, 14.6), (5, 19), (0, 20), (-5.4, 19), (-9, 14.6)])) & {q for q in f if (q[0] + 2 * q[1]) % 5 == 0}, 'd6bba6', f)
    p.put(brush(T([(9.6, 5), (8, 10), (8.4, 15)]), 1, 2.4, 0), PSK[3], f)
    p.put(brush(T([(-4.6, 7.6), (-7.6, 10.4), (-8, 14)]), 0, 1.3, 0), PSK[3], f); p.put(brush(T([(4.8, 7.6), (7.6, 10), (8, 13)]), 0, 1.3, 0), PSK[3], f)
    # soot on him
    p.put(brush(T([(-10, 5.6), (-7, 7)]), 1.4, 2.4, 1), 'a8745a', f)
    if bird:
        # eyes: one bright, one screwed up
        p.put(brush(T([(-9.2, 2.4), (-6.4, 2.6), (-3.6, 2.6)]), 2, 3.4, 2), WHT, f); q = tuple(map(math.floor, o(-5.6, 2.6)))
        p.put({(q[0] + i, q[1] + j) for i in (0, 1) for j in (-1, 0, 1)}, DRK); p.put({(q[0], q[1] - 1)}, 'ffffff')
        p.put(stroke(T([(-10, 2), (-6.4, .6), (-3, 1.8)])), DRK, f); p.put(stroke(T([(-9, 5), (-6, 5.6), (-3.6, 4.8)])), PSK[3], f)
        p.put(stroke(T([(3.2, 3.4), (6.4, 2), (10, 3.6)])), DRK, f); p.put(stroke(T([(4, 5.2), (7, 5), (9.6, 6)])), PSK[3], f); p.put(stroke(T([(10, 1.6), (11.6, .8)])), PSK[4], f)
        # brows
        for pts in ([(-11.6, -1), (-7.6, -3.4), (-2.6, -1.8)], [(2.4, -.6), (6.6, -1.6), (11.8, .4)]):
            b = p.part(brush(T(pts), 2, 3.4, 2.4), GRY[1], PSK[4]); p.put(brush(T([(x, y - .8) for x, y in pts]), 0, 1.4, 0), GRY[0], b)
        # the grin, a tooth gone
        p.rows(25, 45, ['............kk', 'k.......kkkkwk', 'kwwwwwwwkkwwwk', '.kwwwwwwkkwwk.', '..kkkkkkkkkk..'], {'k': DRK, 'w': WHT})
        p.put(brush(T([(-3, 17.6), (0, 18), (3, 17.4)]), 0, 1.4, 0), PSK[1], f)
    else:
        E = {'k': DRK, 'w': WHT, 'i': 'ffffff', 's': PSK[3]}  # both eyes up, white under them
        p.rows(21, 35, ['...kkkk.', '.kkwikkk', 'k.wwkkkw', '..wwwww.', '...sss..'], E); p.rows(34, 34, ['.kkkk...', 'kwikkkk.', '.wkkkw.k', '.wwwww..', '..sss...'], E)
        for pts in ([(-12, -.6), (-7.4, -2.8), (-2.2, -5.2)], [(2.2, -4.6), (7, -2.6), (12, 0)]):
            b = p.part(brush(T(pts), 2, 3.2, 2.6), GRY[1], PSK[4]); p.put(brush(T([(x, y - .8) for x, y in pts]), 0, 1.4, 0), GRY[0], b)
        p.put(stroke(T([(-.8, -3), (-1, -1.4)])) | stroke(T([(1.4, -3), (1.4, -1.4)])), PSK[4], f)
        p.put(stroke(T([(-6, 15), (-3.4, 13), (.4, 12.6), (4, 13.2), (6.8, 14.8)])), DRK, f); p.put(brush(T([(-2.4, 14.2), (.2, 14)]), 1.5, 1.6, 1.5), WHT, f)  # a tooth on his lip
        p.put(brush(T([(-2.4, 16.6), (1, 16.8), (4, 16)]), 0, 1.6, 0), PSK[1], f)
    # the nose
    n = p.part(fill(T([(-1.8, 0), (-3.4, 4.6), (-4.8, 7.4), (-3.2, 10), (0, 10.8), (3.6, 10), (5, 7.4), (3.6, 4.4), (1.8, 0)])), PSK[1], PSK[3])
    p.put(fill(T([(1.4, 0), (4, 5), (5.4, 7.6), (3.4, 10.6), (-1, 11), (1.6, 8)])), PSK[2], n); p.put(brush(T([(-2.6, 8.4), (1, 9)]), 2, 3, 2), 'e0805a', n)
    p.put(brush(T([(-1.6, 4.4), (-2, 6.6)]), 1.2, 1.8, 1), PSK[0], n)
    # the canary, then the nest in front of her
    if bird:
        t = p.part(fill([(26, 9.6, 1), (15.6, 4.4, 1), (16.4, 7, 1), (13.6, 7.6, 1), (24, 15, 1)]), CAN[2], CAN[4]); p.put(stroke([(16, 7), (24, 11.4)]), CAN[3], t); p.put(stroke([(17, 5), (25, 9)]), CAN[1], t)
        b = p.part(oval(31.6, 10.6, 8.6, 8.2), CAN[1], CAN[4]); p.ball(b, (31.6, 10.6), (8.6, 8.2), CAN, (.93, .3, -.2, -.65)); p.tidy(b)
        w = p.part(fill([(21.6, 11.4, 1), (27, 9.6), (32, 11), (32.6, 14.4), (28, 16), (23.6, 14.4)]), CAN[2], CAN[3]); p.put(stroke([(23, 12), (28, 13)]) | stroke([(25, 14.4), (29, 14.6)]), CAN[3], w); p.put(stroke([(27, 10), (31, 11)]), CAN[1], w)
        p.rows(38, 8, ['oo...', 'ooooo', 'dddd.', '.dd..'], {'o': 'f79a4a', 'd': 'b4502a'})
        p.rows(33, 5, ['bb...', '.bbb.', '.kkkb', '.wkk.', '..kk.'], {'k': OUT, 'w': 'ffffff', 'b': CAN[4]})
    hair = p.part(fill(T([(-11, 2, 1), (-17, 1.4, 1), (-14.8, -3), (-22, -5, 1), (-17, -8.4), (-20.6, -14, 1), (-13.6, -13.6), (-12.6, -20, 1), (-7.4, -16.2), (-3, -18.4, 1), (0, -16.4), (3.4, -18.2, 1), (6, -15.6), (11, -14.6), (14, -12), (21, -12.6, 1), (16.4, -8.4), (22, -6, 1), (15, -3), (17, 1.4, 1), (11, 2, 1), (11.4, -5, 1), (8, -7.6, 1), (5.6, -4, 1), (2, -8.4, 1), (-2.6, -4.4, 1), (-5, -7.4, 1), (-10.6, -3, 1)])) | brush([(38, 23), (42, 19), (46.6, 14)], 5, 3, 0), GRY[2], PSK[4])
    p.put(fill(T([(6, -17), (12, -22, 1), (21, -15, 1), (23, -6, 1), (17, 2, 1), (11, 2, 1), (12, -6), (9, -11)])), GRY[3], hair)
    for pts in ([(-12, -6), (-16, -5), (-21, -4.8)], [(-10, -10), (-15, -11), (-20, -13.6)], [(-6, -11), (-10, -14), (-12.4, -19)], [(-9.6, -4), (-8, -9), (-4, -13.4)], [(-3, -5.4), (-2, -10), (-3, -17)], [(-12, 1), (-14.4, 0), (-16.4, 1.2)]):
        p.put(brush(T(pts), 2, 3, 0), GRY[1], hair)
    for pts in ([(-11, -11), (-15, -12), (-19, -13.6)], [(-7, -12.4), (-10.4, -15), (-12, -18.4)], [(-9, -6), (-7.4, -10), (-4, -13)], [(-13, -6.4), (-17, -6)]): p.put(brush(T(pts), 0, 1.6, 0), GRY[0], hair)
    for pts in ([(5.6, -5), (5, -9), (3, -13)], [(11, -5), (11, -9), (8, -14)], [(12, -9), (16, -10), (20, -14)], [(13, -4), (17, -5), (21, -6)], [(-10.6, -5), (-11, -8), (-8, -12)], [(-3, -5.4), (-4, -9), (-5.6, -11)]): p.put(brush(T(pts), 1.6, 1.2, 0), GRY[4 if pts[0][0] > 8 else 3], hair)
    if not bird:
        t = p.part(fill([(27.4, 20), (23.6, 17), (21, 12.4), (21.4, 8.4, 1), (25.4, 11.6), (27.6, 15.6)]), CAN[1], PSK[4]); p.put(stroke([(21.6, 9), (24.6, 14), (27.6, 20)]), CAN[3], t); p.put(brush([(22, 11), (23.6, 15.6)], 0, 1.4, 0), CAN[0], t); p.put(brush([(25, 12), (27, 16)], 0, 1.4, 0), CAN[2], t)
        # the arm goes up beside his head, daylight between them
        sl = p.part(fill([(49, 57), (53.6, 50), (55.4, 42), (55, 34), (50.6, 27.6), (55.6, 22), (60.6, 28), (62.6, 36), (62.6, 48), (62.4, 60), (52, 62)]), SOT[2], SOT[4])
        p.put(brush([(56.6, 25), (57.6, 34), (57, 46), (53, 56)], 2, 2.6, 1), SOT[1], sl); p.put(brush([(61.6, 32), (62.4, 42), (61.6, 58)], 1, 3, 3), SOT[3], sl); p.put(stroke([(55.4, 36), (58, 35)]) | stroke([(55.6, 39), (59, 38.4)]), SOT[3], sl)
        p.put({q for q in st - sl if q[1] < 57}, SOT[2])
        cf = p.part(fill([(49, 27), (54, 21), (57, 23.4), (52, 29.6)]), SOT[1], SOT[4]); p.put(stroke([(50, 27), (54, 22)]), SOT[0], cf)
        a = p.part(fill([(43, 11, 1), (47.6, 12.6), (54.6, 21.6, 1), (49.6, 27, 1), (42, 20, 1)]), PSK[2], PSK[4]); p.put(brush([(44, 14), (49, 19), (51, 25)], 2, 2.6, 1), PSK[1], a)
        for i, (tip, w) in enumerate((((32.6, 12.8), 2.8), ((32.4, 16.2), 2.9), ((34.4, 19.4), 2.9), ((38.4, 21.4), 2.7))):
            y = 10.6 + i * 2.5; g = p.part(brush([(45, y), (39.4, y - .4 + i * .5), tip], 3.2, 3, w), PSK[1], PSK[3]); p.put(brush([(44, y + .8), (39, y + .8 + i * .5)], 1, 1, 0), PSK[2], g)
        for pts, c in (([(29, 21), (31.6, 17.6), (31.4, 13.4)], 2), ([(32.6, 23), (34.6, 19.6), (34, 15.6)], 1), ([(37, 25), (38.4, 22), (37.6, 18.6)], 2)):  # his hair closes over them
            t = brush(pts, 4, 3, 0); p.put({q for q in near(t) if p.px.get(q) in PSK}, GRY[4]); p.put(t, GRY[c])
    return p

# ---------------------------------------------------------------- Maren: a quill behind her ear, a letter in her hand
MSK = ['ffecd4', 'f8d3ac', 'e2a884', 'b67868', '7c4656']
WHI = ['fffdf4', 'e9e3e6', 'c2b8cf', '9385ad', '5e4f7c']
LIL = ['d9c8f4', 'b9a4e2', '9a84ca', '6f59a0', '483871']
GLD = ['ffe08a', 'c98527', '85501f']

def maren(face='wry'):
    laugh = face == 'laugh'; deg, mid = (-9, (32, 28)) if laugh else (-4, (30, 27)); J = 1.4 if laugh else 0
    def fall(pts):  # her hair hangs: below the ears it falls the same, whatever the head does
        up, down = turn([(x, min(y, 8)) for x, y, *_ in pts], deg, mid), turn([(0, max(0, q[1] - 8)) for q in pts], -4, (0, 0))
        return [(a[0] + b[0], a[1] + b[1], *q[2:]) for a, b, q in zip(up, down, pts)]
    Q = lambda pts: turn([(q[0] - 30, q[1] - 27, *q[2:]) for q in pts], deg + 4, mid)
    p = Pic(); T = lambda pts: turn(pts, deg, mid); o = lambda x, y: T([(x, y)])[0][:2]; dot = lambda x, y: tuple(map(math.floor, o(x, y)))
    back = p.part(fill(fall([(0, -21), (-12, -17), (-17.5, -6), (-18, 8), (-21, 20), (-20, 33), (20, 33), (21, 20), (18, 8), (17.5, -6), (12, -17)])), WHI[3], WHI[4])
    # a blouse, and the lilac shawl crossed over it
    body = p.part(fill([(24, 45), (13, 49), (6, 55), (3, 68, 1), (60, 68, 1), (57, 55), (50, 49), (40, 45)]), WHI[1], LIL[4]); p.put(fill([(32, 56), (40, 47), (44, 54), (36, 68, 1), (30, 68, 1)]), WHI[2], body)
    for y in (58, 62): p.put({(31, y), (32, y)}, LIL[3], body)
    neck = p.part(fill([(25 + J, 40), (24.6 + J, 48), (31, 56), (37.4 + J, 48), (37 + J, 40)]), MSK[2], WHI[3])
    p.put(fill([(31, 40, 1), (37.4, 40, 1), (37.4, 49), (31, 56, 1), (32, 48)]), MSK[3], neck); p.put(fill([(24, 38, 1), (38, 38, 1), (38, 46), (31, 44.6), (24, 42)]), MSK[4], neck)
    p.put(stroke([(28, 45), (30, 52)]) | stroke([(34, 46), (32, 52)]), MSK[4], neck)
    sh = p.part(fill([(24, 44), (13, 48.6), (5.6, 55), (2.6, 68, 1), (27, 68, 1), (27, 60), (22, 52)]), LIL[2], LIL[4])
    p.put(brush([(20, 47), (9.6, 53.6), (6, 66)], 2, 6, 5), LIL[1], sh); p.put(brush([(14, 50), (8.6, 55), (6, 62)], 0, 2, 0), LIL[0], sh); p.put(brush([(23, 47), (24.6, 54), (28, 60), (28, 68)], 2.6, 2.6, 2.6), LIL[3], sh)
    sr = p.part(fill([(38, 44), (50, 48.6), (57.4, 55), (60, 68, 1), (30, 68, 1), (38, 60), (41, 52)]), LIL[3], LIL[4]); p.put(brush([(41, 47), (50, 51), (55, 57)], 2, 3, 0), LIL[2], sr)
    p.put(brush([(39.6, 47), (40.6, 53), (36, 61), (29, 67)], 2, 2.4, 2.4), LIL[4], sr)
    # the face: seventy-odd years, hollow cheeks, a chin that settles arguments
    f = p.part(fill(T([(-10, -8), (-11.6, -1), (-11.2, 4), (-9, 8), (-8, 11.4), (-5, 15.4 + J / 2), (-1.4, 18 + J), (2, 18 + J), (5.6, 15.4 + J / 2), (8.4, 11.4), (9.2, 8), (11.2, 4), (11.6, -1), (10, -8), (0, -13)])), MSK[1], MSK[4])
    p.ball(f, o(-1, 1), (14, 21), MSK, (.945, .3, -.1, -.6)); p.tidy(f)
    p.put(brush(T([(-9.6, 6), (-7.6, 9.4), (-6.8, 13)]), 1, 2, 0), MSK[2], f); p.put(brush(T([(9.6, 5), (6.8, 9), (6.4, 14)]), 2, 3, 0), MSK[3], f)
    p.put(brush(T([(-9, 5.6), (-7, 6.6)]), 1, 2, 1), 'f0a994', f)
    p.put(stroke(T([(-5, -7.6), (0, -8.4), (4, -7.8)])) | stroke(T([(-3, -5.8), (0, -6.2)])), MSK[2], f)  # a brow that has been raised for fifty years
    if not laugh:
        # the eyes, looking over the glasses
        for ex in (-5.7, 5.5):
            p.put(fill(T([(ex - 3.8, .4), (ex - 1, -2), (ex + 3.4, -1), (ex + 3.4, 1.4), (ex - 3.4, 1.4)])), MSK[2], f); p.put(brush(T([(ex - 2.4, -.6), (ex + 1.6, -1)]), 0, 1.4, 0), MSK[1], f)
            p.put(brush(T([(ex - 2.6, 1.9), (ex, 2.2), (ex + 2.6, 1.9)]), 1.6, 2.4, 1.6), 'fbf4ec', f); q = dot(ex + 1, 1.8)
            p.put({(q[0] + i, q[1] + j) for i in (0, 1) for j in (0, 1)}, '5a3f8c'); p.put({(q[0] + 1, q[1])}, DRK)
            p.put(stroke(T([(ex - 3.8, 1.6), (ex, .9), (ex + 3.6, 1.3)])), DRK, f); p.put(stroke(T([(ex - 2.4, 4.2), (ex, 4.6), (ex + 2.4, 4)])), MSK[3 if ex > 0 else 2], f)
        p.put(stroke(T([(-10.6, .4), (-9.8, 1.4)])) | stroke(T([(-10.8, 3.4), (-9.8, 2.8)])) | stroke(T([(9.6, 2.4), (10.8, 3)])), MSK[3], f)
        p.put(brush(T([(-10, -3), (-6.4, -5.8), (-2.2, -3.6)]), 1, 2.2, 1.6), WHI[3], f); p.put(brush(T([(-8.6, -4.6), (-6, -5.8), (-4, -5)]), 0, 1, 0), WHI[1], f)
        p.put(brush(T([(2.2, -2), (6, -3), (9.8, -1.8)]), 1.6, 1.8, .8), WHI[3], f)
    else:  # one eye shut with laughing, the other still on you
        p.put(brush(T([(-9, .8), (-5.7, -1), (-2.4, .4)]), 1, 2.4, 1), MSK[2], f); p.put(brush(T([(2, .4), (5.4, -1.6), (9, -.2)]), 1, 2.4, 1), MSK[2], f)
        E = {'k': DRK, 'w': 'fbf4ec', 'v': '5a3f8c', 'i': 'ffffff', 's': MSK[3]}
        p.rows(*dot(-9.4, .6), ['..kkkk..', '.kk..kk.', 'kk....kk'], E); p.rows(*dot(1.9, .4), ['..kkkkk.', '.kwwivkk', 'k.wwvkw.', '...sss..'], E)
        p.put(stroke(T([(-11, .6), (-10, 1.8)])) | stroke(T([(-11, 4), (-10, 3.4)])) | stroke(T([(9.8, 1.4), (11, .4)])) | stroke(T([(10, 3), (11, 3.4)])), MSK[3], f)
        p.put(brush(T([(-10, -3.4), (-6.4, -6.2), (-2.2, -4.2)]), 1, 2.2, 1.6), WHI[3], f); p.put(brush(T([(-8.6, -5), (-6, -6.2), (-4, -5.4)]), 0, 1, 0), WHI[1], f); p.put(brush(T([(2.2, -3.8), (6, -5.4), (9.8, -3.4)]), 1.6, 2, .8), WHI[3], f)
    # the nose, long, and the mouth, not saying it
    n = fill(T([(-1.4, 0), (-1.8, 4), (-3, 7.4), (-2, 9.4), (.6, 10), (2.8, 9.2), (3.2, 7.4), (1.8, 4), (1.6, 0)])); p.put(n, MSK[1], f); p.put(brush(T([(1.6, -.6), (2, 4), (2.6, 8)]), 1.4, 1.8, 2.4), MSK[3], f); p.put(brush(T([(-.6, 1), (-.6, 5), (-.8, 8)]), 1, 1.4, 2), MSK[0], f)
    p.put(stroke(T([(-2.6, 9.6), (.4, 10.4), (2.8, 9.6)])), MSK[4], f)
    p.put(stroke(T([(-3.8, 9.4), (-5.8, 11.6), (-6, 13.4)])) | stroke(T([(4, 9.4), (6.6, 11)])), MSK[3], f)
    if not laugh:
        p.put(stroke(T([(-4.4, 13.4), (-1, 13), (2.4, 13), (6, 11.4)])), DRK, f); p.put(brush(T([(-2.4, 15), (.4, 15.2), (3, 14.6)]), 0, 1.4, 0), MSK[2], f); p.put({dot(-1, 11.8), dot(1.6, 11.8)}, MSK[2], f)
    else:
        p.rows(29, 37, ['..........kk', 'k.......kkwk', 'kkk...kkwwwk', 'kwwkkkwwwwk.', '.kwwwwwwwkk.', '..kkttttkk..', '....kkkk....'], {'k': DRK, 'w': WHT, 't': 'b8655e'}); p.put(stroke([(33, 45), (36, 45)]), MSK[1], f)
        p.put(stroke(T([(-6.6, 9.6), (-7.6, 11.6), (-7, 14)])) | stroke(T([(7.4, 8.8), (8.6, 10.4), (8, 13)])), MSK[3], f)
    # half-moon glasses, low on her nose
    if not laugh:
        for s in (-1, 1):
            c = o(s * 5.2, 6.9); lens = oval(*c, 3.4, 2.3); p.put(lens, 'fbe6cf' if s < 0 else 'e9bfa2', f); p.put({(math.floor(c[0]) - 1, math.floor(c[1])), (math.floor(c[0]) - 2, math.floor(c[1]) + 1)}, 'ffffff', lens)
            p.put(near(lens), GLD[2], f | near(f)); p.put({q for q in near(lens) if q[1] < c[1] - 1.6}, GLD[1], f)
        p.put(stroke(T([(-1.8, 6.2), (0, 5.4), (1.8, 6.2)])), GLD[1]); p.put(stroke(T([(-8.6, 5.8), (-11, 4.4)])) | stroke(T([(8.6, 5.8), (11, 4.4)])), GLD[2], f)
    else:
        for x, y, l in ((24, 33, 'fbe6cf'), (34, 31, 'e9bfa2')): p.rows(x, y, ['.gggggg.', 'dllillld', 'dlilllld', '.dlllld.', '..dddd..'], {'g': GLD[1], 'd': GLD[2], 'l': l, 'i': 'ffffff'})
        p.put({(32, 33), (33, 32)}, GLD[1]); p.put({(23, 33), (42, 31)}, GLD[2], f)
    # the hair
    for s in (-1, 1):
        L = p.part(fill(fall([(s * -2, -21), (s * 7, -20.5), (s * 14, -14), (s * 17.5, -4), (s * 17, 8), (s * 20, 18), (s * 18, 28), (s * 12, 35, 1), (s * 9, 26), (s * 11.6, 15), (s * 10.4, 5), (s * 10.8, -3), (s * 7, -9), (s * -1, -13)])), WHI[1 if s < 0 else 2], WHI[4])
        if s < 0:
            for w in ([(0, -18), (-9, -15), (-14, -5), (-14, 8)], [(-15, 10), (-17.6, 19), (-14, 30)]): p.put(brush(fall(w), 1, 4, 1), WHI[0], L)
            for w in ([(-1, -14.6), (-8, -11), (-11.6, -2), (-12, 8), (-14, 18), (-12, 31)], [(-2, -19.4), (-12, -13), (-16, -2), (-15.6, 9)], [(-17, 13), (-18.6, 20), (-15.6, 28)]): p.put(brush(fall(w), 0, 1.4, 0), WHI[2], L)
            p.put(brush(fall([(-11.4, 4), (-12.6, 14), (-10.4, 24), (-12, 33)]), 0, 2, 1), WHI[3], L)
        else:
            for w in ([(1, -18), (9, -15), (13, -7)], [(13, 3), (15, 14), (15, 22)]): p.put(brush(fall(w), 1, 3.4, 0), WHI[1], L)
            for w in ([(0, -14.6), (8, -11), (12, -3), (12.4, 7), (14, 17), (12.4, 31)], [(3, -19.6), (12, -14), (16.6, -3), (16, 9), (18.6, 19), (16.6, 28)]): p.put(brush(fall(w), 0, 2, 0), WHI[3], L)
    # the quill, tucked in behind her ear
    v = p.part(fill(Q([(15, 21), (10.6, 18), (6, 12), (3, 6), (2, .6, 1), (7.4, 2), (12, 6), (15.4, 11.4), (16.6, 17), (16, 21)])), 'b8743c', '4c2430')
    p.put(fill(Q([(15, 21), (10.6, 18), (6, 12), (3, 6), (2, .6, 1), (8, 8), (13, 15)])), 'e0ab66', v)
    for a, b in (((4, 8), (7, 8)), ((8, 14), (11, 13)), ((10, 4), (9, 7)), ((14, 9), (12, 12)), ((16, 15), (14, 17))): p.put(stroke(Q([a, b])), '6d3a26', v)
    p.put(stroke(Q([(3, 2), (8, 8), (13, 15), (17, 22)])), 'fff0c8', v); p.put(stroke(Q([(15, 20), (17, 26)])), 'fff0c8'); p.put(stroke(Q([(16, 20), (18, 26)])), '6d3a26')
    # the letter, held like a winning card
    env = p.part(fill([(41, 46, 1), (59, 42, 1), (61.6, 53.4, 1), (43.6, 57.4, 1)]), 'f7e7c4', OUT); p.put(fill([(43, 54, 1), (61, 50, 1), (62, 53.4, 1), (43.6, 57.6, 1)]), 'dcc08c', env)
    p.put(stroke([(41.6, 46.4), (52, 50.6), (58.6, 42.6)]), 'b08a56', env); w = p.part(oval(52, 50, 2.9, 2.8), 'c8362f', 'dcc08c'); p.put({(50, 48), (51, 48), (50, 49)}, 'f07a5a', w); p.put({(53, 51), (53, 50), (52, 52), (54, 50)}, '8a1f2a', w); p.put({(52, 50), (51, 50)}, 'e85a48', w)
    palm = p.part(fill([(50, 60), (54, 57), (59, 59), (61, 64), (60, 68, 1), (50, 68, 1)]), MSK[2], MSK[4])
    for y in (62.6, 59.4):  # two fingers behind the letter, the thumb over its edge
        g = p.part(brush([(44.6, y), (48, y + .2), (53, y + .8)], 2.8, 3.2, 3.4), MSK[1], MSK[4]); p.put(brush([(45, y - .6), (48, y - .6)], 1, 1, .6), MSK[0], g)
    p.put({q for q in env if q[1] >= 55} - {q for q in palm}, 'dcc08c'); p.put({q for q in near(env) if q[1] > 54 and q[0] < 54}, OUT)
    th = p.part(brush([(58, 61.6), (55.6, 57), (51.6, 55)], 4.4, 4.2, 3.6), MSK[1], MSK[4]); p.put(brush([(57, 59), (55, 56.2), (52, 54.4)], 0, 1.4, 1), MSK[0], th); p.put(brush([(59.4, 62), (57.6, 58)], 1.6, 1, 0), MSK[2], th)
    return p

CAST = {'maren': maren, 'maren-2': lambda: maren('laugh'), 'bram': bram, 'bram-2': lambda: bram('wide'), 'pell': pell, 'pell-alone': lambda: pell(bird=False)}
